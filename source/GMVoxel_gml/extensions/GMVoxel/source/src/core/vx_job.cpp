// Light and meshes in the background.
//
// A world has one job at a time: light for everything that changed, then the meshes that need it, all from one picture of the
// blocks. So the meshes on both sides of a chunk border always change together. The game's blocks go first; new and distant
// chunks fill what is left, and how many fit follows the speed of the machine. The steps run on GMJobs' threads, or in slices
// inside voxel_update() when GMJobs isn't there (gmjobs_local.h), as on HTML5.
#include "vx_core.h"

#include "gmjobs.h"
#include "gmjobs_local.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <thread>

namespace gmvoxel
{

namespace
{
bool gUseThreads = true;

const gmjobs_table* table()
{
    const gmjobs_table* t = gUseThreads ? gmjobs_api() : nullptr;
    return t ? t : gmjobs_local_api();
}

double nowMs()
{
    using namespace std::chrono;
    return duration<double, std::milli>(steady_clock::now().time_since_epoch()).count();
}
} // namespace

int threadCount()
{
    const gmjobs_table* t = gUseThreads ? gmjobs_api() : nullptr;
    return t ? t->worker_count() : 0;
}
void useThreads(bool on) { gUseThreads = on; }
void localFrame(double milliseconds) { gmjobs_local_frame(milliseconds); }

// ---------------------------------------------------------------------------------------------------------------------

struct Job
{
    struct Target
    {
        u32 snap = 0, want = 0;
        int lod = 0;
        bool had = false; // it has a mesh on the screen
        bool made = false;
        DataPtr mesh;
    };

    explicit Job(World& w) : world(w), dims(w.dims), types(w.types_), options(w.mesh_) {}

    World& world;
    const Dims dims;
    const std::shared_ptr<Types> types;
    const MeshOptions options;
    const gmjobs_table* api = nullptr;
    gmjobs_id id = 0;
    std::vector<Snap> snaps;
    std::vector<u8> has; // per snap: a mesh is on the screen
    std::vector<int> lods;
    std::vector<u32> wants;
    std::vector<Target> targets;
    std::unique_ptr<Lighter> lighter;
    bool extra = false;   // also the meshes that the changed light touches
    bool full = false;    // it has all the meshes that its share allows
    int phase = 0;
    double begun = 0, ms = 0;
    std::atomic<int> ended{0};
    int status = 0;

    u32 add(Chunk* c)
    {
        if (c->snap >= 0)
            return static_cast<u32>(c->snap);
        c->snap = static_cast<i32>(snaps.size());
        Snap s;
        s.cx = c->cx;
        s.cy = c->cy;
        s.cz = c->cz;
        s.chunk = c;
        s.blocks = c->blocks;
        s.uniform = c->uniform;
        s.light = c->light;
        s.uniformLight = c->uniformLight;
        s.unlit = c->state == Chunk::Unlit;
        world.pin(c->blocks);
        snaps.push_back(std::move(s));
        has.push_back(c->hasMesh);
        lods.push_back(c->lod);
        wants.push_back(c->want);
        return static_cast<u32>(c->snap);
    }

    void around(const Chunk* c)
    {
        for (Chunk* n : c->nb)
            if (n)
                add(n);
    }

    // Everything that light from this chunk can reach: 14 cells to the sides, and all the way down
    void reach(const Chunk* c, int more)
    {
        const int r = (14 + dims.S) / dims.S + more, up = (14 + dims.H) / dims.H + more;
        for (int y = -r; y <= r; y++)
            for (int x = -r; x <= r; x++)
                for (int z = std::min(c->cz + up, world.highest_); z >= world.lowest_; z--)
                    if (Chunk* n = world.chunk(c->cx + x, c->cy + y, z))
                        add(n);
    }

    void target(u32 snap)
    {
        Target t;
        t.snap = snap;
        t.want = wants[snap];
        t.lod = lods[snap];
        t.had = has[snap] != 0;
        targets.push_back(std::move(t));
    }

    void link()
    {
        for (Snap& s : snaps)
            for (int n = 0; n < 27; n++)
                s.nb[n] = !s.chunk->nb[n] ? -1 : s.chunk->nb[n]->snap >= 0 ? s.chunk->nb[n]->snap : -2;
        for (const Snap& s : snaps)
            s.chunk->snap = -1;
    }

    void addTouched()
    {
        std::vector<bool> in(snaps.size());
        for (const Target& t : targets)
            in[t.snap] = true;
        for (const Snap& s : snaps)
            for (int n = 0; s.lightChanged && n < 27; n++)
            {
                if (!(s.touched >> n & 1) || s.nb[n] < 0)
                    continue;
                const auto i = static_cast<u32>(s.nb[n]);
                if (in[i] || !has[i] || targets.size() >= 64)
                    continue;
                bool whole = true;
                for (const i32 k : snaps[i].nb)
                    whole = whole && k != -2;
                if (!whole)
                    continue; // it comes in the next job
                in[i] = true;
                target(i);
            }
    }

    static gmjobs_step GMJOBS_CALL step(gmjobs_ctx* ctx, void* user)
    {
        auto& j = *static_cast<Job*>(user);
        if (j.begun == 0)
            j.begun = nowMs();
        if (j.phase == 0)
        {
            if (j.lighter && !j.lighter->step([&] { return j.api->should_yield(ctx) != 0; }))
                return GMJOBS_MORE;
            if (j.extra)
                j.addTouched();
            j.phase = 1;
            if (!j.targets.empty())
            {
                j.api->parallel(ctx, static_cast<u32>(j.targets.size()), part);
                return GMJOBS_PARALLEL;
            }
        }
        return GMJOBS_DONE;
    }

    static void GMJOBS_CALL part(gmjobs_ctx*, uint32_t index, void* user)
    {
        auto& j = *static_cast<Job*>(user);
        Target& t = j.targets[index];
        auto d = std::make_shared<Data>();
        if (buildMesh(j.snaps, t.snap, j.dims, *j.types, j.options, t.lod, *d))
            t.mesh = std::move(d);
        t.made = true;
    }

    // On any thread. The game hears of the meshes before it looks at the rest
    static void GMJOBS_CALL finish(gmjobs_id, int status, void* user)
    {
        auto& j = *static_cast<Job*>(user);
        if (status == GMJOBS_STATUS_DONE)
        {
            const std::lock_guard<std::mutex> lock(j.world.mutex_);
            for (Target& t : j.targets)
            {
                const Snap& s = j.snaps[t.snap];
                if (!s.chunk->alive || !j.world.sink_ || (!t.mesh && !t.had))
                    continue;
                MeshEvent e;
                e.world = j.world.id;
                e.slot = s.chunk->slot;
                e.cx = s.cx;
                e.cy = s.cy;
                e.cz = s.cz;
                e.lod = t.lod;
                if (t.mesh)
                {
                    for (int i = 0; i < kLayers; i++)
                        e.counts[i] = t.mesh->counts[i];
                    e.mesh = addData(t.mesh);
                }
                j.world.sink_(e);
            }
        }
        j.status = status;
        j.ms = j.begun > 0 ? nowMs() - j.begun : 0;
        j.ended.store(1, std::memory_order_release); // the game's thread may delete the job from here on
    }
};

// ---------------------------------------------------------------------------------------------------------------------

void World::tell(const MeshEvent& e)
{
    const std::lock_guard<std::mutex> lock(mutex_);
    if (sink_)
        sink_(e);
}

void World::onMesh(MeshSink sink)
{
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        sink_ = std::move(sink);
    }
    for (Chunk* c : dirty_)
        c->inDirty = false;
    dirty_.clear();
    if (!sink_)
        return;
    for (auto& i : chunks_)
        i.second->hasMesh = false;
    remeshAll();
}

double World::distanceTo(const Chunk* c) const
{
    const double x = (c->cx + 0.5) * dims.S - vx_, y = (c->cy + 0.5) * dims.S - vy_, z = (c->cz + 0.5) * dims.H - vz_;
    return std::sqrt(x * x + y * y + z * z);
}

int World::lodFor(const Chunk* c) const
{
    const double d = distanceTo(c);
    int want = 0;
    for (int k = 1; k <= mesh_.maxLod; k++)
        if (lod_[k - 1] > 0 && d > lod_[k - 1] + (c->lod >= k ? -dims.S / 2.0 : 0.0)) // back to a finer one a little later
            want = k;
    return want;
}

void World::chooseLods()
{
    const i64 key = (static_cast<i64>(std::floor(vx_)) >> (dims.sb - 1)) * 73856093 ^ (static_cast<i64>(std::floor(vy_)) >> (dims.sb - 1)) * 19349663 ^ (static_cast<i64>(std::floor(vz_)) >> (dims.hb - 1)) * 83492791;
    if (key == lodKey_ && !lodsChanged_)
        return;
    lodKey_ = key;
    lodsChanged_ = false;
    if (!sink_)
        return;
    for (auto& i : chunks_)
    {
        Chunk* c = i.second.get();
        const int lod = lodFor(c);
        if (lod != c->lod)
        {
            c->lod = lod;
            dirty(c, false);
        }
        if (viewDistance_ > 0 && c->hasMesh && distanceTo(c) > viewDistance_ + dims.S * 1.5)
        {
            MeshEvent e;
            e.world = id;
            e.slot = c->slot;
            e.cx = c->cx;
            e.cy = c->cy;
            e.cz = c->cz;
            tell(e);
            c->hasMesh = false;
            dirty(c, false);
        }
    }
}

bool World::readyToMesh(const Chunk* c) const
{
    if (c->state != Chunk::Lit && !(c->urgent && c->state == Chunk::Lighting))
        return false;
    if (viewDistance_ > 0 && distanceTo(c) > viewDistance_)
        return false;
    if (c->urgent)
        return true;
    for (int n = 0; n < 27; n++)
    {
        const Chunk* o = c->nb[n];
        if (o && o->state != Chunk::Lit)
            return false; // soon
        if (!o && waitNeighbours_ && n >= 9 && n < 18)
            return false;
    }
    return true;
}

void World::startJob(bool lightOnly)
{
    auto j = std::make_shared<Job>(*this);
    const bool threads = threadCount() > 0;
    if (threads)
        share_ = std::max(share_, double(threadCount())); // less leaves threads idle

    // light
    std::vector<Chunk*> fresh, later;
    for (Chunk* c : lightQueue_)
        (c->state == Chunk::Unlit ? fresh : later).push_back(c);
    const bool edits = !later.empty();
    for (Chunk* c : later)
        j->reach(c, 1);
    const auto order = [this](const Chunk* a, const Chunk* b) {
        const auto gap = [this](const Chunk* c) {
            const double x = (c->cx + 0.5) * dims.S - vx_, y = (c->cy + 0.5) * dims.S - vy_;
            return x * x + y * y;
        };
        const double fa = gap(a), fb = gap(b);
        return fa != fb ? fa < fb : a->cx != b->cx ? a->cx < b->cx : a->cy != b->cy ? a->cy < b->cy : a->cz > b->cz; // a column from the top down
    };
    const bool meshes = sink_ && !lightOnly;
    std::size_t room = meshes ? static_cast<std::size_t>(std::max(1.0, share_)) : 64;
    if (edits && meshes)
        room = threads ? 2 : 0; // the game's own changes should show soon
    const bool muchLight = meshes && !edits && room < fresh.size();
    room = std::min(room, fresh.size());
    if (room < fresh.size())
        std::partial_sort(fresh.begin(), fresh.begin() + static_cast<std::ptrdiff_t>(room), fresh.end(), order);
    for (std::size_t i = 0; i < room; i++)
        j->reach(fresh[i], 0);

    // meshes
    std::vector<std::pair<double, Chunk*>> want;
    std::size_t urgent = 0;
    if (meshes)
    {
        std::size_t kept = 0;
        for (Chunk* c : dirty_)
        {
            if (c->want == c->have)
            {
                c->inDirty = false;
                c->urgent = false;
                continue;
            }
            dirty_[kept++] = c;
            if (!readyToMesh(c))
                continue;
            urgent += c->urgent;
            want.emplace_back(distanceTo(c) - (c->urgent ? 1e9 : 0), c);
        }
        dirty_.resize(kept);
        const std::size_t most = std::max(std::min<std::size_t>(urgent, 48), urgent ? std::size_t(1) : static_cast<std::size_t>(std::max(1.0, share_)));
        j->full = want.size() > most || muchLight;
        if (want.size() > most)
        {
            std::nth_element(want.begin(), want.begin() + static_cast<std::ptrdiff_t>(most), want.end(),
                             [](const auto& a, const auto& b) { return a.first != b.first ? a.first < b.first : a.second->slot < b.second->slot; });
            want.resize(most);
        }
        for (const auto& w : want)
            j->around(w.second);
    }
    if (j->snaps.empty())
        return;

    for (const auto& w : want)
        j->target(static_cast<u32>(w.second->snap));
    for (Chunk* c : later)
    {
        Snap& s = j->snaps[static_cast<std::size_t>(c->snap)];
        s.relight = std::move(c->relight);
        s.relightSides = c->relightSides;
        c->relight.clear();
        c->relightSides = 0;
        c->inLightQueue = false;
    }
    for (std::size_t i = 0; i < room; i++)
    {
        Chunk* c = fresh[i];
        Snap& s = j->snaps[static_cast<std::size_t>(c->snap)];
        s.fresh = true;
        s.unlit = false;
        s.light.reset();
        s.uniformLight = 0;
        c->state = Chunk::Lighting;
        c->inLightQueue = false;
    }
    for (std::size_t i = 0; i < room; i++) // what lies under a new chunk had the open sky above it until now
        if (Chunk* below = fresh[i]->nb[kSideNb[kBottom]])
            if (below->state == Chunk::Lit)
                j->snaps[static_cast<std::size_t>(below->snap)].relightSides |= 1 << kTop;
    lightQueue_.erase(std::remove_if(lightQueue_.begin(), lightQueue_.end(), [](const Chunk* c) { return !c->inLightQueue; }), lightQueue_.end());
    j->link();
    if (edits || room)
        j->lighter = std::make_unique<Lighter>(j->snaps, dims, *types_, mesh_.sky, 1 << mesh_.maxLod);
    j->extra = edits && meshes;
    types_->pins++;

    j->api = table();
    gmjobs_desc d = GMJOBS_DESC_INIT;
    d.name = "GMVoxel";
    d.priority = edits || urgent ? GMJOBS_HIGH : GMJOBS_NORMAL;
    d.user = j.get();
    d.step = Job::step;
    d.finish = Job::finish;
    job_ = j;
    j->id = j->api->submit(&d);
    if (!j->id) // no memory for it: as if it had been cancelled
        Job::finish(0, GMJOBS_STATUS_CANCELLED, j.get());
}

bool World::takeJob()
{
    if (!job_ || !job_->ended.load(std::memory_order_acquire))
        return false;
    const std::shared_ptr<Job> j = std::move(job_);
    job_.reset();
    const bool good = j->status == GMJOBS_STATUS_DONE;
    if (j->lighter)
        escaped += j->lighter->escaped;
    for (const Snap& s : j->snaps)
    {
        unpin(s.blocks);
        Chunk* c = s.chunk;
        if (!c->alive)
            continue;
        if (good)
        {
            if (s.fresh)
                c->state = Chunk::Lit;
            if (s.fresh || s.lightChanged)
            {
                c->light = s.light;
                c->uniformLight = s.uniformLight;
            }
            continue;
        }
        if (s.fresh)
        {
            c->state = Chunk::Unlit;
            c->relight.clear();
            c->relightSides = 0;
            queueLight(c);
        }
        else if (!s.relight.empty() || s.relightSides)
        {
            c->relight.insert(c->relight.end(), s.relight.begin(), s.relight.end());
            c->relightSides |= s.relightSides;
            queueLight(c);
        }
    }
    if (good)
    {
        std::unordered_set<const Chunk*> made;
        for (const Job::Target& t : j->targets)
        {
            Chunk* c = j->snaps[t.snap].chunk;
            made.insert(c);
            if (!c->alive)
                continue;
            c->have = t.want;
            c->hasMesh = t.mesh != nullptr;
            if (c->have == c->want)
                c->urgent = false;
        }
        // A chunk changed by the game doesn't wait for the light around it. Its mesh took a chunk without light for darkness of
        // no account, so it is made again now, also when that chunk turned out to be dark
        for (const Snap& s : j->snaps)
            if (s.fresh && s.chunk->alive)
                for (Chunk* o : s.chunk->nb)
                    if (o && o->hasMesh && !made.count(o))
                        dirty(o, false);
        for (const Snap& s : j->snaps)
            if (s.lightChanged && s.chunk->alive)
                for (int n = 0; n < 27; n++)
                    if (Chunk* o = s.touched >> n & 1 ? s.chunk->nb[n] : nullptr)
                        if (!made.count(o))
                            dirty(o, j->extra && o->hasMesh);
        if (j->full && j->ms > 0)
        {
            const double goal = threadCount() > 0 ? 12 : budget_; // with threads: most of a frame, and an edit still waits less than one
            share_ = std::min(256.0, std::max(1.0, share_ * std::min(2.0, std::max(0.5, goal / j->ms))));
        }
    }
    j->types->pins--;
    removed_.clear();
    jobsDone++;
    lastJobMs = j->ms;
    return true;
}

std::size_t World::waiting() const
{
    std::size_t n = lightQueue_.size(); // a chunk that waits for the light around it: that light is counted here
    for (const Chunk* c : dirty_)
        n += c->want != c->have && readyToMesh(c);
    return n + (job_ ? 1 : 0);
}

std::size_t World::update(double x, double y, double z)
{
    vx_ = x;
    vy_ = y;
    vz_ = z;
    takeJob();
    chooseLods();
    if (!job_)
        startJob();
    if (job_ && job_->api != gmjobs_api())
    {
        // no threads: a few milliseconds here, more when the game's own changes are in it
        const double end = nowMs() + (job_->extra ? std::max(budget_, 12.0) : budget_);
        while (job_ && nowMs() < end)
        {
            gmjobs_local_frame(std::max(0.5, end - nowMs()));
            if (!takeJob())
                break;
            startJob();
        }
    }
    return waiting();
}

void World::finishLight()
{
    for (;;)
    {
        if (job_)
        {
            while (!job_->ended.load(std::memory_order_acquire))
            {
                job_->api->wait(job_->id, 1000);
                std::this_thread::yield();
            }
            takeJob();
        }
        if (lightQueue_.empty())
            return;
        startJob(true);
    }
}

bool World::finish(double milliseconds)
{
    const double end = nowMs() + milliseconds;
    chooseLods();
    for (;;)
    {
        takeJob();
        if (!job_)
        {
            startJob();
            if (!job_)
                return true;
        }
        while (!job_->ended.load(std::memory_order_acquire))
        {
            const double left = milliseconds < 0 ? 1000 : end - nowMs();
            if (left <= 0)
                return false;
            const int status = job_->api->wait(job_->id, static_cast<int>(std::max(1.0, left)));
            if (status == GMJOBS_STATUS_NONE || status >= GMJOBS_STATUS_DONE)
                std::this_thread::yield(); // its last words are being written
        }
    }
}

void World::stop()
{
    if (!job_)
        return;
    job_->api->cancel(job_->id);
    while (!job_->ended.load(std::memory_order_acquire))
    {
        job_->api->wait(job_->id, 100);
        std::this_thread::yield();
    }
    takeJob();
}

DataPtr World::meshNow(Chunk* c, int lod)
{
    std::unordered_map<const Chunk*, i32> at;
    std::vector<Snap> snaps;
    for (Chunk* n : c->nb)
        if (n)
        {
            Snap s;
            s.cx = n->cx;
            s.cy = n->cy;
            s.cz = n->cz;
            s.blocks = n->blocks;
            s.uniform = n->uniform;
            s.light = n->light;
            s.uniformLight = n->uniformLight;
            s.unlit = n->state == Chunk::Unlit;
            std::fill(std::begin(s.nb), std::end(s.nb), -2);
            at[n] = static_cast<i32>(snaps.size());
            snaps.push_back(std::move(s));
        }
    const auto me = static_cast<u32>(at[c]);
    for (int n = 0; n < 27; n++)
        snaps[me].nb[n] = c->nb[n] ? at[c->nb[n]] : -1;
    auto d = std::make_shared<Data>();
    buildMesh(snaps, me, dims, *types_, mesh_, lod, *d);
    return d;
}

// ---------------------------------------------------------------------------------------------------------------------
// Saving a world without stopping the game
// ---------------------------------------------------------------------------------------------------------------------

namespace
{

struct Save
{
    struct Part { int cx, cy, cz; BlocksPtr blocks; u16 uniform; std::vector<u8> out; };
    World* world = nullptr;
    Dims dims;
    std::vector<Part> parts;
    std::function<void(DataPtr)> done;
    const gmjobs_table* api = nullptr;
    gmjobs_id id = 0;
    int phase = 0;
    std::atomic<int> ended{0};

    static constexpr u32 kEach = 4; // chunks per piece of work

    static gmjobs_step GMJOBS_CALL step(gmjobs_ctx* ctx, void* user)
    {
        auto& s = *static_cast<Save*>(user);
        if (s.phase++ == 0 && !s.parts.empty())
        {
            s.api->parallel(ctx, (static_cast<u32>(s.parts.size()) + kEach - 1) / kEach, part);
            return GMJOBS_PARALLEL;
        }
        return GMJOBS_DONE;
    }
    static void GMJOBS_CALL part(gmjobs_ctx*, uint32_t index, void* user)
    {
        auto& s = *static_cast<Save*>(user);
        for (std::size_t i = index * kEach; i < s.parts.size() && i < (index + 1) * kEach; i++)
        {
            Part& p = s.parts[i];
            packChunk(s.dims, p.cx, p.cy, p.cz, p.blocks.get(), p.uniform, p.out);
        }
    }
    static void GMJOBS_CALL finish(gmjobs_id, int status, void* user)
    {
        auto& s = *static_cast<Save*>(user);
        DataPtr d;
        if (status == GMJOBS_STATUS_DONE)
        {
            d = std::make_shared<Data>();
            std::size_t n = 12;
            for (const Part& p : s.parts)
                n += p.out.size();
            d->bytes.reserve(n);
            packWorldHeader(s.dims, static_cast<u32>(s.parts.size()), d->bytes);
            for (const Part& p : s.parts)
                d->bytes.insert(d->bytes.end(), p.out.begin(), p.out.end());
        }
        if (s.done)
            s.done(d);
        s.ended.store(1, std::memory_order_release);
    }
};

std::vector<std::unique_ptr<Save>> gSaves;

void release(Save& s)
{
    for (Save::Part& p : s.parts)
        if (p.blocks)
            p.blocks->pins--;
}

} // namespace

bool savePacked(World& w, std::function<void(DataPtr)> done)
{
    auto s = std::make_unique<Save>();
    s->world = &w;
    s->dims = w.dims;
    s->done = std::move(done);
    for (const Chunk* c : w.sorted())
    {
        if (c->filler)
            continue; // they come again by themselves
        w.pin(c->blocks);
        s->parts.push_back({c->cx, c->cy, c->cz, c->blocks, c->uniform, {}});
    }
    s->api = table();
    gmjobs_desc d = GMJOBS_DESC_INIT;
    d.name = "GMVoxel save";
    d.priority = GMJOBS_LOW;
    d.user = s.get();
    d.step = Save::step;
    d.finish = Save::finish;
    s->id = s->api->submit(&d);
    if (!s->id)
    {
        release(*s);
        return false;
    }
    gSaves.push_back(std::move(s));
    return true;
}

void savesFrame()
{
    for (const auto& s : gSaves)
        if (s->api != gmjobs_api()) // no threads: a little of it every frame
        {
            gmjobs_local_frame(3);
            break;
        }
    for (std::size_t i = 0; i < gSaves.size();)
    {
        if (!gSaves[i]->ended.load(std::memory_order_acquire))
        {
            i++;
            continue;
        }
        release(*gSaves[i]);
        gSaves.erase(gSaves.begin() + static_cast<std::ptrdiff_t>(i));
    }
}

void savesWait(World* w)
{
    for (const auto& s : gSaves)
        while ((!w || s->world == w) && !s->ended.load(std::memory_order_acquire))
        {
            s->api->wait(s->id, 100);
            std::this_thread::yield();
        }
    savesFrame();
}

} // namespace gmvoxel
