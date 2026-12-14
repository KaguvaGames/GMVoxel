/* gmjobs.h: run your own C or C++ code on the worker threads of the GMJobs extension for GameMaker.
 *
 * Copy this one file into your extension. It links to nothing: gmjobs_api() finds the GMJobs library that the game has
 * already loaded and returns its table of functions, or NULL when the game doesn't have GMJobs (then do the work yourself,
 * or include gmjobs_local.h, which runs the same jobs without GMJobs). docs/NATIVE_API.md explains everything with examples.
 *
 *     static gmjobs_step mesh_step(gmjobs_ctx* ctx, void* user)
 *     {
 *         struct mesh* m = user;
 *         while (m->row < m->rows) { mesh_row(m, m->row++); if (gmjobs_api()->should_yield(ctx)) return GMJOBS_MORE; }
 *         return GMJOBS_DONE;
 *     }
 *     gmjobs_desc d = GMJOBS_DESC_INIT;
 *     d.name = "mesh"; d.step = mesh_step; d.user = m; d.finish = mesh_finish;
 *     gmjobs_id job = gmjobs_api()->submit(&d);
 *
 * A job is a step function that is called again and again, always by one thread at a time, until it returns GMJOBS_DONE.
 * Keep a step short (0.1 to 1 ms): between steps GMJobs looks at cancelling and priorities. A step may also ask for a
 * parallel part with ctx->parallel: your function then runs for every index on as many threads as are free, and
 * step is called again when all have finished. Nothing ever blocks a thread.
 *
 * This header is plain C99. GMJobs is zlib licensed. */
#ifndef GMJOBS_H
#define GMJOBS_H

#include <stddef.h>
#include <stdint.h>

#define GMJOBS_API_VERSION 1

#if defined(_WIN32)
#define GMJOBS_CALL __cdecl
#else
#define GMJOBS_CALL
#endif

#ifdef __cplusplus
extern "C" {
#endif

/* The same number GML sees: a job you submit can be given to jobs_get_status, jobs_cancel, jobs_wait, or be the source of
 * another job in GML. 0 = no job. Numbers are never used twice. */
typedef uint64_t gmjobs_id;
/* Native memory block shared by jobs and GML (jobs_data_* there). 0 = none. */
typedef uint64_t gmjobs_data;

typedef struct gmjobs_ctx gmjobs_ctx; /* only valid inside the call that got it */

typedef enum gmjobs_step
{
    GMJOBS_FAILED = -1,  /* stop; set_error says why */
    GMJOBS_DONE = 0,     /* finished */
    GMJOBS_MORE = 1,     /* call step again (now, or later when something more urgent waits) */
    GMJOBS_PARALLEL = 2  /* run the parallel part given to ctx parallel(), then call step again */
} gmjobs_step;

typedef enum gmjobs_status
{
    GMJOBS_STATUS_NONE = 0, /* no such job (any more) */
    GMJOBS_STATUS_WAITING = 1,
    GMJOBS_STATUS_QUEUED = 2,
    GMJOBS_STATUS_RUNNING = 3,
    GMJOBS_STATUS_DONE = 4,
    GMJOBS_STATUS_FAILED = 5,
    GMJOBS_STATUS_CANCELLED = 6
} gmjobs_status;

typedef enum gmjobs_priority { GMJOBS_LOW = 0, GMJOBS_NORMAL = 1, GMJOBS_HIGH = 2 } gmjobs_priority;

typedef gmjobs_step(GMJOBS_CALL* gmjobs_step_fn)(gmjobs_ctx* ctx, void* user);
typedef void(GMJOBS_CALL* gmjobs_parallel_fn)(gmjobs_ctx* ctx, uint32_t index, void* user);
typedef void(GMJOBS_CALL* gmjobs_finish_fn)(gmjobs_id job, int status, void* user);

typedef struct gmjobs_desc
{
    uint32_t struct_size;      /* sizeof(gmjobs_desc): GMJOBS_DESC_INIT sets it */
    int32_t priority;          /* gmjobs_priority */
    const char* name;          /* for error messages; copied; may be NULL */
    void* user;                /* yours; given to every function below */
    gmjobs_step_fn step;       /* required */
    /* Called exactly once when the job has ended for any reason (status says which), also when it never started. On a
     * worker thread or on the game thread: free `user` here unless game_finish is set. May be NULL. */
    gmjobs_finish_fn finish;
    /* Called exactly once on the game thread, in a later frame, after finish (not any more when the game is ending). May be NULL. The code of your library must
     * still be loaded: cancel and wait for your jobs when your extension shuts down. */
    gmjobs_finish_fn game_finish;
    const gmjobs_id* after;    /* jobs that must be done before this one starts; copied. If one fails, this one fails too */
    uint32_t after_count;
    uint32_t flags;            /* GMJOBS_KEEP */
} gmjobs_desc;

/* Keep the job (its status and result) until destroy(). Without it the job number stops being valid a few frames after it ended. */
#define GMJOBS_KEEP 1u

#ifdef __cplusplus
#define GMJOBS_DESC_INIT {sizeof(gmjobs_desc), GMJOBS_NORMAL, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, 0, 0}
#else
#define GMJOBS_DESC_INIT {sizeof(gmjobs_desc), GMJOBS_NORMAL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0}
#endif

typedef struct gmjobs_table
{
    uint32_t version;     /* GMJOBS_API_VERSION of the library */
    uint32_t struct_size; /* later versions only add functions at the end */

    /* --- from any thread --------------------------------------------------------------------------------------------- */
    gmjobs_id(GMJOBS_CALL* submit)(const gmjobs_desc* desc); /* 0 = failed (no step, out of memory) */
    int(GMJOBS_CALL* status)(gmjobs_id job);                  /* gmjobs_status */
    double(GMJOBS_CALL* progress)(gmjobs_id job);             /* 0 .. 1 */
    int(GMJOBS_CALL* cancel)(gmjobs_id job);                  /* 1 = it will end as cancelled, 0 = too late or no such job */
    int(GMJOBS_CALL* set_priority)(gmjobs_id job, int priority);
    /* Waits until the job has ended, helping with it. Never from inside a step. Returns the gmjobs_status. timeout_ms < 0 = for ever */
    int(GMJOBS_CALL* wait)(gmjobs_id job, int timeout_ms);
    void(GMJOBS_CALL* destroy)(gmjobs_id job);                /* cancels it if needed and forgets it; finish is still called */
    int(GMJOBS_CALL* worker_count)(void);                     /* 0 = no threads: steps run on the game thread, a few ms a frame */

    /* --- only inside step (and where noted the parallel function) ------------------------------------------------------ */
    /* Then return GMJOBS_PARALLEL. fn runs once for every index below count, in any order, on any threads */
    void(GMJOBS_CALL* parallel)(gmjobs_ctx* ctx, uint32_t count, gmjobs_parallel_fn fn);
    int(GMJOBS_CALL* cancelled)(gmjobs_ctx* ctx);             /* also in fn: nonzero = your result is not wanted any more */
    int(GMJOBS_CALL* should_yield)(gmjobs_ctx* ctx);          /* nonzero = return GMJOBS_MORE now */
    void(GMJOBS_CALL* set_progress)(gmjobs_ctx* ctx, double progress);
    void(GMJOBS_CALL* set_error)(gmjobs_ctx* ctx, const char* message); /* also in fn: the job then fails after the part */
    void(GMJOBS_CALL* set_result)(gmjobs_ctx* ctx, gmjobs_data data);   /* what GML reads with jobs_data_to_buffer(job, ...) */

    /* --- memory blocks, from any thread -------------------------------------------------------------------------------- */
    gmjobs_data(GMJOBS_CALL* data_create)(size_t size);       /* zeroed. 0 = out of memory. Release it when you are done */
    void(GMJOBS_CALL* data_release)(gmjobs_data data);        /* jobs and results that use it keep it alive */
    void*(GMJOBS_CALL* data_pointer)(gmjobs_data data);       /* aligned for doubles; NULL = no such block */
    size_t(GMJOBS_CALL* data_size)(gmjobs_data data);
    gmjobs_data(GMJOBS_CALL* job_result)(gmjobs_id job);      /* the result of a finished job (release it), 0 = none */
} gmjobs_table;

typedef const gmjobs_table*(GMJOBS_CALL* gmjobs_get_table_fn)(uint32_t version);

#ifdef __cplusplus
}
#endif

/* ---------------------------------------------------------------------------------------------------------------------
 * Finding the library
 * ------------------------------------------------------------------------------------------------------------------- */
#if !defined(GMJOBS_NO_LOADER)

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
static gmjobs_get_table_fn gmjobs_find_(void)
{
    HMODULE m = GetModuleHandleA("GMJobs.dll");
    return m ? (gmjobs_get_table_fn)(void*)GetProcAddress(m, "gmjobs_get_table") : NULL;
}
#elif defined(__APPLE__) && (TARGET_OS_IOS || TARGET_OS_TV)
/* iOS links every extension into the app itself. GMVoxel's change to this header: a weak function that says "not there", which GMJobs' own
   replaces. With weak_import alone a game without GMJobs doesn't link ("Undefined symbols: _gmjobs_get_table") */
#ifdef __cplusplus
extern "C"
#endif
__attribute__((weak)) const gmjobs_table* gmjobs_get_table(uint32_t version) { (void)version; return 0; }
static gmjobs_get_table_fn gmjobs_find_(void) { return gmjobs_get_table; }
#elif defined(__APPLE__)
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <string.h>
static gmjobs_get_table_fn gmjobs_find_(void)
{
    uint32_t i, n = _dyld_image_count();
    for (i = 0; i < n; i++)
    {
        const char* name = _dyld_get_image_name(i);
        const char* base = name ? strrchr(name, '/') : NULL;
        if (base && strcasecmp(base + 1, "libGMJobs.dylib") == 0) /* the runner lower-cases file names */
        {
            void* lib = dlopen(name, RTLD_LAZY | RTLD_NOLOAD);
            gmjobs_get_table_fn f = lib ? (gmjobs_get_table_fn)dlsym(lib, "gmjobs_get_table") : NULL;
            if (lib) dlclose(lib);
            return f;
        }
    }
    return NULL;
}
#elif defined(__linux__) || defined(__ANDROID__)
#include <dlfcn.h>
static gmjobs_get_table_fn gmjobs_find_(void)
{
    /* found by the library's own name (SONAME), wherever the game loaded it from */
    void* lib = dlopen("libGMJobs.so", RTLD_LAZY | RTLD_NOLOAD);
    gmjobs_get_table_fn f = lib ? (gmjobs_get_table_fn)dlsym(lib, "gmjobs_get_table") : NULL;
    if (lib) dlclose(lib);
    return f;
}
#else
static gmjobs_get_table_fn gmjobs_find_(void) { return NULL; } /* HTML5: every extension has its own memory, see docs */
#endif

/* The table, or NULL. Looks again as long as it is NULL, because GameMaker may load GMJobs after your extension. */
static inline const gmjobs_table* gmjobs_api(void)
{
    static const gmjobs_table* table = NULL;
    if (!table)
    {
        gmjobs_get_table_fn get = gmjobs_find_();
        if (get) table = get(GMJOBS_API_VERSION);
    }
    return table;
}
#endif /* GMJOBS_NO_LOADER */

#endif /* GMJOBS_H */
