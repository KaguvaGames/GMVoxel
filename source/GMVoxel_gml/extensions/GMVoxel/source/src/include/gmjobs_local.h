/* gmjobs_local.h: the functions of gmjobs.h without GMJobs and without threads.
 *
 * For HTML5, where every extension has its own memory and can't call another one, and for games that don't have GMJobs.
 * Jobs run in slices on the thread that calls gmjobs_local_frame(), so write them once:
 *
 *     const gmjobs_table* jobs = gmjobs_api();
 *     if (!jobs) jobs = gmjobs_local_api();      // and once per frame, always: gmjobs_local_frame(4);
 *
 * Include it in ONE .c or .cpp file. Only call it from the game's thread. Job and data numbers are its own: GML's jobs_*
 * functions don't know them. Plain C99, zlib licensed. */
#ifndef GMJOBS_LOCAL_H
#define GMJOBS_LOCAL_H

#include "gmjobs.h"

#include <stdlib.h>
#include <string.h>
#include <time.h>

typedef struct gmjobs_local_data_
{
    struct gmjobs_local_data_* next;
    gmjobs_data id;
    size_t size;
    int refs;
    int named; /* the number is still valid */
    double bytes[1]; /* aligned */
} gmjobs_local_data_;

struct gmjobs_ctx
{
    struct gmjobs_ctx* next;
    gmjobs_id id;
    gmjobs_desc d;
    gmjobs_id* after;
    int status, cancel, failed, inside, frames;
    uint32_t count, index;
    gmjobs_parallel_fn fn;
    double progress;
    gmjobs_local_data_* result;
};

static struct gmjobs_ctx* gmjobs_local_first_;
static gmjobs_local_data_* gmjobs_local_blocks_;
static uint64_t gmjobs_local_last_;
static clock_t gmjobs_local_end_;
static int gmjobs_local_busy_;

static struct gmjobs_ctx* gmjobs_local_find_(gmjobs_id id)
{
    struct gmjobs_ctx* j = gmjobs_local_first_;
    while (j && j->id != id) j = j->next;
    return j;
}
static gmjobs_local_data_* gmjobs_local_block_(gmjobs_data id)
{
    gmjobs_local_data_* b = gmjobs_local_blocks_;
    while (b && !(b->id == id && b->named)) b = b->next;
    return b;
}
static void gmjobs_local_unref_(gmjobs_local_data_* b)
{
    gmjobs_local_data_** p = &gmjobs_local_blocks_;
    if (!b || --b->refs > 0) return;
    while (*p != b) p = &(*p)->next;
    *p = b->next;
    free(b);
}
static void gmjobs_local_finish_(struct gmjobs_ctx* j, int status)
{
    if (j->status >= GMJOBS_STATUS_DONE) return;
    j->status = status;
    if (status == GMJOBS_STATUS_DONE) j->progress = 1;
    else { gmjobs_local_unref_(j->result); j->result = NULL; }
    if (j->d.finish) j->d.finish(j->id, status, j->d.user);
}
static void gmjobs_local_free_(struct gmjobs_ctx* j)
{
    struct gmjobs_ctx** p = &gmjobs_local_first_;
    while (*p != j) p = &(*p)->next;
    *p = j->next;
    gmjobs_local_unref_(j->result);
    free(j->after);
    free(j);
}
/* One call into the job's code. 0 = it can't run yet */
static int gmjobs_local_step_(struct gmjobs_ctx* j)
{
    uint32_t i;
    int r;
    if (j->inside || j->status >= GMJOBS_STATUS_DONE) return 0;
    if (j->cancel) { gmjobs_local_finish_(j, GMJOBS_STATUS_CANCELLED); return 1; }
    for (i = 0; i < j->d.after_count; i++)
    {
        struct gmjobs_ctx* a = gmjobs_local_find_(j->after[i]);
        if (!a || a->status == GMJOBS_STATUS_DONE) continue;
        if (a->status >= GMJOBS_STATUS_DONE) { gmjobs_local_finish_(j, a->status); return 1; }
        return 0;
    }
    j->status = GMJOBS_STATUS_RUNNING;
    j->inside = 1;
    gmjobs_local_busy_++;
    if (j->fn)
    {
        j->fn(j, j->index++, j->d.user);
        if (j->index >= j->count || j->failed) j->fn = NULL;
        r = j->failed ? GMJOBS_FAILED : GMJOBS_MORE;
    }
    else
    {
        r = j->d.step(j, j->d.user);
        if (r == GMJOBS_PARALLEL && (j->count == 0 || !j->fn)) j->fn = NULL;
        if (r != GMJOBS_PARALLEL) j->fn = NULL;
    }
    gmjobs_local_busy_--;
    j->inside = 0;
    if (j->cancel) gmjobs_local_finish_(j, GMJOBS_STATUS_CANCELLED);
    else if (r == GMJOBS_FAILED || j->failed) gmjobs_local_finish_(j, GMJOBS_STATUS_FAILED);
    else if (r == GMJOBS_DONE) gmjobs_local_finish_(j, GMJOBS_STATUS_DONE);
    return 1;
}
static struct gmjobs_ctx* gmjobs_local_best_(int after_priority_only)
{
    struct gmjobs_ctx *j, *best = NULL;
    (void)after_priority_only;
    for (j = gmjobs_local_first_; j; j = j->next)
    {
        uint32_t i;
        int ready = j->status < GMJOBS_STATUS_DONE && !j->inside;
        for (i = 0; ready && !j->cancel && i < j->d.after_count; i++)
        {
            struct gmjobs_ctx* a = gmjobs_local_find_(j->after[i]);
            if (a && a->status < GMJOBS_STATUS_DONE) ready = 0;
        }
        if (ready && (!best || j->d.priority > best->d.priority)) best = j;
    }
    return best;
}

static gmjobs_id GMJOBS_CALL gmjobs_local_submit_(const gmjobs_desc* d)
{
    struct gmjobs_ctx *j, **p = &gmjobs_local_first_;
    if (!d || !d->step || (d->after_count && !d->after)) return 0;
    j = (struct gmjobs_ctx*)calloc(1, sizeof *j);
    if (!j) return 0;
    j->d = *d;
    if (d->after_count)
    {
        j->after = (gmjobs_id*)malloc(d->after_count * sizeof(gmjobs_id));
        if (!j->after) { free(j); return 0; }
        memcpy(j->after, d->after, d->after_count * sizeof(gmjobs_id));
    }
    j->id = ++gmjobs_local_last_;
    j->status = GMJOBS_STATUS_QUEUED;
    while (*p) p = &(*p)->next;
    *p = j;
    return j->id;
}
static int GMJOBS_CALL gmjobs_local_status_(gmjobs_id id) { struct gmjobs_ctx* j = gmjobs_local_find_(id); return j ? j->status : 0; }
static double GMJOBS_CALL gmjobs_local_progress_(gmjobs_id id) { struct gmjobs_ctx* j = gmjobs_local_find_(id); return j ? j->progress : 0; }
static int GMJOBS_CALL gmjobs_local_cancel_(gmjobs_id id)
{
    struct gmjobs_ctx* j = gmjobs_local_find_(id);
    if (!j || j->status >= GMJOBS_STATUS_DONE) return 0;
    j->cancel = 1;
    if (!j->inside) gmjobs_local_finish_(j, GMJOBS_STATUS_CANCELLED);
    return 1;
}
static int GMJOBS_CALL gmjobs_local_set_priority_(gmjobs_id id, int p) { struct gmjobs_ctx* j = gmjobs_local_find_(id); if (j) j->d.priority = p; return j != NULL; }
static int GMJOBS_CALL gmjobs_local_wait_(gmjobs_id id, int timeout_ms)
{
    const clock_t start = clock();
    struct gmjobs_ctx* j;
    while (!gmjobs_local_busy_ && (j = gmjobs_local_find_(id)) != NULL && j->status < GMJOBS_STATUS_DONE)
    {
        struct gmjobs_ctx* r = gmjobs_local_best_(0);
        if (timeout_ms >= 0 && (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC >= timeout_ms) break;
        gmjobs_local_end_ = clock() + CLOCKS_PER_SEC / 250;
        if (!r || !gmjobs_local_step_(r)) break;
    }
    return gmjobs_local_status_(id);
}
static void GMJOBS_CALL gmjobs_local_destroy_(gmjobs_id id)
{
    struct gmjobs_ctx* j = gmjobs_local_find_(id);
    if (!j) return;
    gmjobs_local_cancel_(id);
    j->d.flags &= ~GMJOBS_KEEP; /* the next frame forgets it */
    j->frames = 100;
}
static int GMJOBS_CALL gmjobs_local_workers_(void) { return 0; }
static void GMJOBS_CALL gmjobs_local_parallel_(gmjobs_ctx* c, uint32_t n, gmjobs_parallel_fn fn) { c->count = n; c->index = 0; c->fn = fn; }
static int GMJOBS_CALL gmjobs_local_cancelled_(gmjobs_ctx* c) { return c->cancel; }
static int GMJOBS_CALL gmjobs_local_should_yield_(gmjobs_ctx* c) { return c->cancel || clock() >= gmjobs_local_end_; }
static void GMJOBS_CALL gmjobs_local_set_progress_(gmjobs_ctx* c, double p) { c->progress = p; }
static void GMJOBS_CALL gmjobs_local_set_error_(gmjobs_ctx* c, const char* message) { (void)message; c->failed = 1; }
static void GMJOBS_CALL gmjobs_local_set_result_(gmjobs_ctx* c, gmjobs_data d)
{
    gmjobs_local_data_* b = gmjobs_local_block_(d);
    if (b) b->refs++;
    gmjobs_local_unref_(c->result);
    c->result = b;
}
static gmjobs_data GMJOBS_CALL gmjobs_local_data_create_(size_t size)
{
    gmjobs_local_data_* b = (gmjobs_local_data_*)calloc(1, sizeof *b + size);
    if (!b) return 0;
    b->id = ++gmjobs_local_last_;
    b->size = size;
    b->refs = b->named = 1;
    b->next = gmjobs_local_blocks_;
    gmjobs_local_blocks_ = b;
    return b->id;
}
static void GMJOBS_CALL gmjobs_local_data_release_(gmjobs_data d)
{
    gmjobs_local_data_* b = gmjobs_local_block_(d);
    if (!b) return;
    b->named = 0;
    gmjobs_local_unref_(b);
}
static void* GMJOBS_CALL gmjobs_local_data_pointer_(gmjobs_data d) { gmjobs_local_data_* b = gmjobs_local_block_(d); return b ? b->bytes : NULL; }
static size_t GMJOBS_CALL gmjobs_local_data_size_(gmjobs_data d) { gmjobs_local_data_* b = gmjobs_local_block_(d); return b ? b->size : 0; }
static gmjobs_data GMJOBS_CALL gmjobs_local_job_result_(gmjobs_id id)
{
    struct gmjobs_ctx* j = gmjobs_local_find_(id);
    gmjobs_data copy;
    if (!j || !j->result) return 0;
    if (!j->result->named) /* its maker released the number: it gets a new one */
    {
        j->result->named = 1;
        j->result->refs++;
        return j->result->id = ++gmjobs_local_last_;
    }
    copy = gmjobs_local_data_create_(j->result->size);
    if (copy) memcpy(gmjobs_local_data_pointer_(copy), j->result->bytes, j->result->size);
    return copy;
}

/* Once per frame on the game's thread: works for about budget_ms, calls game_finish, forgets finished jobs */
static void gmjobs_local_frame(double budget_ms)
{
    struct gmjobs_ctx *j, *next;
    const clock_t end = clock() + (clock_t)(budget_ms * CLOCKS_PER_SEC / 1000.0);
    if (gmjobs_local_busy_) return;
    while ((j = gmjobs_local_best_(0)) != NULL)
    {
        gmjobs_local_end_ = end;
        if (!gmjobs_local_step_(j) || clock() >= end) break;
    }
    for (j = gmjobs_local_first_; j; j = next)
    {
        next = j->next;
        if (j->status < GMJOBS_STATUS_DONE) continue;
        if (j->d.game_finish)
        {
            gmjobs_finish_fn f = j->d.game_finish;
            j->d.game_finish = NULL;
            f(j->id, j->status, j->d.user);
            next = j->next; /* it may have submitted more */
        }
        if (!(j->d.flags & GMJOBS_KEEP) && ++j->frames > 4) gmjobs_local_free_(j);
    }
}

static const gmjobs_table* gmjobs_local_api(void)
{
    static const gmjobs_table table = {
        GMJOBS_API_VERSION, sizeof(gmjobs_table), gmjobs_local_submit_, gmjobs_local_status_, gmjobs_local_progress_, gmjobs_local_cancel_, gmjobs_local_set_priority_,
        gmjobs_local_wait_, gmjobs_local_destroy_, gmjobs_local_workers_, gmjobs_local_parallel_, gmjobs_local_cancelled_, gmjobs_local_should_yield_, gmjobs_local_set_progress_,
        gmjobs_local_set_error_, gmjobs_local_set_result_, gmjobs_local_data_create_, gmjobs_local_data_release_, gmjobs_local_data_pointer_, gmjobs_local_data_size_, gmjobs_local_job_result_};
    return &table;
}

#endif /* GMJOBS_LOCAL_H */
