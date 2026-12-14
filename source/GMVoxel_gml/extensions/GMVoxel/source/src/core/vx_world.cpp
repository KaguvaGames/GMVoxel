// Blocks: types, chunks, changing them, change lists. Everything here runs on the game's thread.
#include "vx_core.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace gmvoxel
{

// ---------------------------------------------------------------------------------------------------------------------
// Errors, data
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
i32 gCode = Ok;
std::string gMessage;

std::mutex gDataMutex;
std::unordered_map<u64, DataPtr> gData;
u64 gNext = 0;

std::unordered_map<u64, std::unique_ptr<World>> gWorlds;

std::size_t sizeOf(const Data& d)
{
    std::size_t n = d.bytes.capacity() + d.clip.v.capacity() * 2;
    for (const ChangePart& p : d.changes.parts)
        n += p.cell.capacity() * 4 + (p.before.capacity() + p.after.capacity()) * 2;
    return n;
}
} // namespace

i32 fail(i32 code, std::string message)
{
    gCode = code;
    gMessage = std::move(message);
    return code;
}
void succeed()
{
    gCode = Ok;
    gMessage.clear();
}
i32 lastErrorCode() { return gCode; }
const std::string& lastError() { return gMessage; }

u64 nextHandle()
{
    const std::lock_guard<std::mutex> lock(gDataMutex);
    return ++gNext;
}

u64 addData(DataPtr d)
{
    const std::lock_guard<std::mutex> lock(gDataMutex);
    const u64 id = ++gNext;
    gData.emplace(id, std::move(d));
    return id;
}

DataPtr findData(u64 id)
{
    const std::lock_guard<std::mutex> lock(gDataMutex);
    const auto i = gData.find(id);
    return i == gData.end() ? nullptr : i->second;
}

bool removeData(u64 id)
{
    DataPtr d; // freed after the lock
    const std::lock_guard<std::mutex> lock(gDataMutex);
    const auto i = gData.find(id);
    if (i == gData.end())
        return false;
    d = std::move(i->second);
    gData.erase(i);
    return true;
}

std::size_t dataCount()
{
    const std::lock_guard<std::mutex> lock(gDataMutex);
    return gData.size();
}

std::size_t dataBytes()
{
    const std::lock_guard<std::mutex> lock(gDataMutex);
    std::size_t n = 0;
    for (const auto& d : gData)
        n += sizeOf(*d.second);
    return n;
}

u64 addWorld(std::unique_ptr<World> w)
{
    const u64 id = nextHandle();
    w->id = id;
    gWorlds.emplace(id, std::move(w));
    return id;
}
World* findWorld(u64 id)
{
    const auto i = gWorlds.find(id);
    return i == gWorlds.end() ? nullptr : i->second.get();
}
bool removeWorld(u64 id)
{
    World* w = findWorld(id);
    if (!w)
        return false;
    savesWait(w);
    w->stop();
    gWorlds.erase(id);
    return true;
}
std::size_t worldCount() { return gWorlds.size(); }
void shutdownAll()
{
    savesWait(nullptr);
    for (auto& w : gWorlds)
        w.second->stop();
    gWorlds.clear();
    const std::lock_guard<std::mutex> lock(gDataMutex);
    gData.clear();
}

// ---------------------------------------------------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------------------------------------------------

TypeInfo defaultType(u32 id)
{
    TypeInfo t;
    t.tile.fill(static_cast<u16>(id));
    if (id == 0)
    {
        t.render = RenderNone;
        t.mask = 0;
        t.filter = 0;
        t.ao = false;
    }
    return t;
}

Types::Types()
{
    info.push_back(defaultType(0));
    shapes.push_back(std::make_shared<Shape>());
    props.assign(65536, PropSolidCube | PropAo | PropVisible);
    filter.assign(65536, 15);
    light.assign(65536, 0);
    props[0] = 0;
    filter[0] = 0;
    props[kHiddenId] = PropSolidCube | PropHidden;
}

TypeInfo Types::get(u32 id) const { return id < info.size() ? info[id] : defaultType(id); }

const Shape* Types::shapeOf(u32 id) const
{
    if (id >= info.size())
        return nullptr;
    const auto s = static_cast<std::size_t>(info[id].shape);
    return s > 0 && s < shapes.size() ? shapes[s].get() : nullptr;
}

void Types::set(u32 id, const TypeInfo& t)
{
    while (info.size() <= id)
        info.push_back(defaultType(static_cast<u32>(info.size())));
    info[id] = t;
    refresh(id);
}

void Types::refresh(u32 id)
{
    const TypeInfo t = get(id);
    const Shape* s = shapeOf(id);
    u8 p = 0;
    if (t.render != RenderNone)
    {
        p |= PropVisible;
        if (s)
        {
            p |= PropShape;
            if (s->covers && t.render == RenderOpaque)
                p |= PropCovers;
        }
        else if (t.render == RenderOpaque && t.drop == 0)
            p |= PropSolidCube;
        if (t.ao && !s)
            p |= PropAo;
    }
    props[id] = p;
    filter[id] = t.filter;
    light[id] = t.light;
    if (t.light)
        anyLight = true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Chunks
// ---------------------------------------------------------------------------------------------------------------------

Dims::Dims(int size, int height)
{
    sb = hb = 0;
    while (1 << sb < size)
        sb++;
    while (1 << hb < height)
        hb++;
    S = 1 << sb;
    H = 1 << hb;
    cells = static_cast<u32>(S) * static_cast<u32>(S) * static_cast<u32>(H);
}

u64 chunkKey(int cx, int cy, int cz) { return (static_cast<u64>(cx) & 0xFFFFFF) << 40 | (static_cast<u64>(cy) & 0xFFFFFF) << 16 | (static_cast<u64>(cz) & 0xFFFF); }
bool inLimits(int x, int y, int z) { return x >= -kLimitXY && x <= kLimitXY && y >= -kLimitXY && y <= kLimitXY && z >= -kLimitZ && z <= kLimitZ; }

World::World(int size, int height) : dims(size, height), types_(std::make_shared<Types>())
{
    std::string error;
    mesh_.layout.parse(kLayoutStandard, error);
}

World::~World() { stop(); }

Chunk* World::chunk(int cx, int cy, int cz) const
{
    const u64 key = chunkKey(cx, cy, cz);
    if (key == lastKey_)
        return last_;
    const auto i = chunks_.find(key);
    lastKey_ = key;
    last_ = i == chunks_.end() ? nullptr : i->second.get();
    return last_;
}

Chunk* World::need(int cx, int cy, int cz)
{
    if (Chunk* c = chunk(cx, cy, cz))
        return c;
    auto made = std::make_unique<Chunk>();
    Chunk* c = made.get();
    c->cx = cx;
    c->cy = cy;
    c->cz = cz;
    c->key = chunkKey(cx, cy, cz);
    if (freeSlots_.empty())
        c->slot = slots_++;
    else
    {
        c->slot = freeSlots_.back();
        freeSlots_.pop_back();
    }
    if (chunks_.empty())
        lowest_ = highest_ = cz;
    lowest_ = std::min(lowest_, cz);
    highest_ = std::max(highest_, cz);
    chunks_.emplace(c->key, std::move(made));
    lastKey_ = c->key;
    last_ = c;
    for (int z = -1; z <= 1; z++)
        for (int y = -1; y <= 1; y++)
            for (int x = -1; x <= 1; x++)
            {
                const int n = nbIndex(x, y, z);
                Chunk* o = n == 13 ? c : chunk(cx + x, cy + y, cz + z);
                c->nb[n] = o;
                if (o)
                    o->nb[26 - n] = c;
            }
    if (mesh_.lighting)
        queueLight(c);
    else
    {
        c->state = Chunk::Lit;
        c->uniformLight = 0xF0;
    }
    c->lod = lodFor(c);
    for (Chunk* o : c->nb)
        if (o)
            dirty(o, false); // what was an edge is an edge no more
    std::vector<Chunk*>& column = columns_[chunkKey(cx, cy, 0)];
    const bool lowest = std::all_of(column.begin(), column.end(), [cz](const Chunk* o) { return o->cz > cz; });
    column.push_back(c);
    if (lowest)
        for (int n = 0; n < 9; n++)
        {
            const auto i = n == 4 ? columns_.end() : columns_.find(chunkKey(cx + n % 3 - 1, cy + n / 3 - 1, 0));
            if (i == columns_.end())
                continue;
            for (const Chunk* o : std::vector<Chunk*>(i->second))
                if (o->used && o->cz > cz)
                    air(cx, cy, o->cz);
        }
    return c;
}

// Where land is a whole chunk higher than the land beside it, what is beside its upper chunks is open air, not the edge of what is
// loaded. So there are chunks of air beside every chunk with blocks, as far as something is loaded below. They cost next to nothing.
void World::beside(const Chunk* c)
{
    for (int n = 0; n < 9; n++)
    {
        const int x = c->cx + n % 3 - 1, y = c->cy + n / 3 - 1;
        const auto i = n == 4 ? columns_.end() : columns_.find(chunkKey(x, y, 0));
        if (i != columns_.end() && std::any_of(i->second.begin(), i->second.end(), [c](const Chunk* o) { return o->cz < c->cz; }))
            air(x, y, c->cz);
    }
}

void World::air(int cx, int cy, int cz)
{
    if (!chunk(cx, cy, cz))
        need(cx, cy, cz)->filler = true;
}

bool World::remove(int cx, int cy, int cz)
{
    const auto i = chunks_.find(chunkKey(cx, cy, cz));
    if (i == chunks_.end())
        return false;
    Chunk* c = i->second.get();
    for (int n = 0; n < 27; n++)
        if (c->nb[n] && n != 13)
            c->nb[n]->nb[26 - n] = nullptr;
    if (c->state != Chunk::Unlit && mesh_.lighting)
        for (int s = 0; s < 6; s++)
            if (Chunk* o = c->nb[kSideNb[s]])
                if (o->state != Chunk::Unlit)
                {
                    o->relightSides |= static_cast<u8>(1 << (s ^ 1));
                    queueLight(o);
                }
    if (c->inLightQueue)
        lightQueue_.erase(std::find(lightQueue_.begin(), lightQueue_.end(), c));
    if (c->inDirty)
        dirty_.erase(std::find(dirty_.begin(), dirty_.end(), c));
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        c->alive = false;
    }
    if (c->hasMesh || job_)
    {
        MeshEvent e;
        e.world = id;
        e.slot = c->slot;
        e.cx = c->cx;
        e.cy = c->cy;
        e.cz = c->cz;
        tell(e);
    }
    freeSlots_.push_back(c->slot);
    const auto column = columns_.find(chunkKey(cx, cy, 0));
    column->second.erase(std::find(column->second.begin(), column->second.end(), c));
    if (column->second.empty())
        columns_.erase(column);
    lastKey_ = c->key;
    last_ = nullptr;
    if (job_)
        removed_.push_back(std::move(i->second));
    chunks_.erase(i);
    return true;
}

void World::clear()
{
    stop();
    for (Chunk* c : sorted())
        remove(c->cx, c->cy, c->cz);
}

std::vector<Chunk*> World::sorted() const
{
    std::vector<Chunk*> all;
    all.reserve(chunks_.size());
    for (const auto& c : chunks_)
        all.push_back(c.second.get());
    std::sort(all.begin(), all.end(), [](const Chunk* a, const Chunk* b) { return a->cz != b->cz ? a->cz < b->cz : a->cy != b->cy ? a->cy < b->cy : a->cx < b->cx; });
    return all;
}

std::size_t World::memory() const
{
    std::size_t n = 0;
    for (const auto& i : chunks_)
    {
        const Chunk& c = *i.second;
        n += sizeof(Chunk) + (c.blocks ? c.blocks->v.capacity() * 2 : 0) + (c.light ? c.light->capacity() : 0) + c.relight.capacity() * 4;
    }
    return n;
}

// ---------------------------------------------------------------------------------------------------------------------
// Blocks
// ---------------------------------------------------------------------------------------------------------------------

u16 World::get(int x, int y, int z) const
{
    const Chunk* c = chunkAt(x, y, z);
    return c ? c->get(dims.at(x & (dims.S - 1), y & (dims.S - 1), z & (dims.H - 1))) : u16(0);
}

u8 World::light(int x, int y, int z) const
{
    const Chunk* c = chunkAt(x, y, z);
    return c ? c->lightAt(dims.at(x & (dims.S - 1), y & (dims.S - 1), z & (dims.H - 1))) : u8(0);
}

void World::remember(Chunk* c)
{
    if (!recording_ || old_.count(c->key))
        return;
    old_.emplace(c->key, Old{c->cx, c->cy, c->cz, c->blocks, c->uniform});
    pin(c->blocks);
}

void World::write(Chunk* c)
{
    remember(c);
    if (!c->blocks)
    {
        c->blocks = std::make_shared<Blocks>();
        c->blocks->v.assign(dims.cells, c->uniform);
    }
    else if (c->blocks->pins > 0)
    {
        auto copy = std::make_shared<Blocks>();
        copy->v = c->blocks->v;
        c->blocks = std::move(copy); // whoever pinned the old ones keeps them alive
    }
}

void World::relight(Chunk* c, u32 cell)
{
    c->relight.push_back(cell);
    queueLight(c);
}

template <class F>
void World::relightWhere(Chunk* c, F&& now)
{
    if (c->state == Chunk::Unlit)
        return;
    const Types& t = *types_;
    if (!mesh_.lighting)
        return;
    for (u32 i = 0; i < dims.cells; i++)
    {
        const u16 a = c->get(i), b = now(i);
        if (a != b && (t.filter[a] != t.filter[b] || t.light[a] != t.light[b]))
            c->relight.push_back(i);
    }
    if (!c->relight.empty())
        queueLight(c);
}

bool World::set(int x, int y, int z, u16 id_)
{
    Chunk* c = chunkAt(x, y, z);
    const int lx = x & (dims.S - 1), ly = y & (dims.S - 1), lz = z & (dims.H - 1);
    const u32 cell = dims.at(lx, ly, lz);
    const u16 was = c ? c->get(cell) : u16(0);
    if (was == id_)
        return false;
    if (!c)
        c = need(x >> dims.sb, y >> dims.sb, z >> dims.hb);
    write(c);
    c->blocks->v[cell] = id_;
    if (c->state != Chunk::Unlit && mesh_.lighting && (types_->filter[was] != types_->filter[id_] || types_->light[was] != types_->light[id_]))
        relight(c, cell);
    changed(c, lx, ly, lz, lx, ly, lz);
    return true;
}

u32 World::touchMask(int x0, int y0, int z0, int x1, int y1, int z1, int margin) const
{
    u32 m = 0;
    const int ax = x0 < margin ? -1 : 0, bx = x1 >= dims.S - margin ? 1 : 0;
    const int ay = y0 < margin ? -1 : 0, by = y1 >= dims.S - margin ? 1 : 0;
    const int az = z0 < margin ? -1 : 0, bz = z1 >= dims.H - margin ? 1 : 0;
    for (int z = az; z <= bz; z++)
        for (int y = ay; y <= by; y++)
            for (int x = ax; x <= bx; x++)
                m |= 1u << nbIndex(x, y, z);
    return m;
}

void World::changed(Chunk* c, int x0, int y0, int z0, int x1, int y1, int z1)
{
    c->filler = false;
    if (!c->used)
    {
        c->used = true;
        beside(c);
    }
    dirtyMask(c, touchMask(x0, y0, z0, x1, y1, z1, 1 << mesh_.maxLod), c->state != Chunk::Unlit);
}

void World::dirtyMask(Chunk* c, u32 mask, bool urgent)
{
    for (int n = 0; n < 27; n++)
        if (mask >> n & 1 && c->nb[n])
            dirty(c->nb[n], urgent);
}

void World::dirty(Chunk* c, bool urgent)
{
    c->want++;
    if (urgent)
        c->urgent = true;
    if (!c->inDirty && sink_)
    {
        c->inDirty = true;
        dirty_.push_back(c);
    }
}

void World::queueLight(Chunk* c)
{
    if (c->inLightQueue || !mesh_.lighting)
        return;
    c->inLightQueue = true;
    lightQueue_.push_back(c);
}

void World::fillChunk(Chunk* c, u16 id_)
{
    if (!c->blocks && c->uniform == id_)
        return;
    remember(c);
    relightWhere(c, [id_](u32) { return id_; });
    c->blocks.reset();
    c->uniform = id_;
    changed(c, 0, 0, 0, dims.S - 1, dims.S - 1, dims.H - 1);
}

void World::putChunk(Chunk* c, std::vector<u16>&& v)
{
    bool same = true, flat = true;
    for (u32 i = 0; i < dims.cells; i++)
    {
        same = same && v[i] == c->get(i);
        flat = flat && v[i] == v[0];
    }
    if (same)
        return;
    if (flat)
    {
        fillChunk(c, v[0]);
        return;
    }
    remember(c);
    relightWhere(c, [&v](u32 i) { return v[i]; });
    c->blocks = std::make_shared<Blocks>();
    c->blocks->v = std::move(v);
    changed(c, 0, 0, 0, dims.S - 1, dims.S - 1, dims.H - 1);
}

std::size_t World::fill(Ivec a, Ivec b, u16 id_)
{
    const int S = dims.S, H = dims.H;
    std::size_t total = 0;
    for (int cz = a.z >> dims.hb; cz <= b.z >> dims.hb; cz++)
        for (int cy = a.y >> dims.sb; cy <= b.y >> dims.sb; cy++)
            for (int cx = a.x >> dims.sb; cx <= b.x >> dims.sb; cx++)
            {
                const Ivec lo{std::max(a.x, cx * S), std::max(a.y, cy * S), std::max(a.z, cz * H)};
                const Ivec hi{std::min(b.x, cx * S + S - 1), std::min(b.y, cy * S + S - 1), std::min(b.z, cz * H + H - 1)};
                Chunk* c = chunk(cx, cy, cz);
                if (!c && id_ == 0)
                    continue;
                if (hi.x - lo.x < S - 1 || hi.y - lo.y < S - 1 || hi.z - lo.z < H - 1)
                {
                    total += change(lo, hi, [id_](int, int, int, u16) { return id_; });
                    continue;
                }
                if (!c)
                    c = need(cx, cy, cz);
                if (!c->blocks)
                    total += c->uniform == id_ ? 0 : dims.cells;
                else
                    for (const u16 v : c->blocks->v)
                        total += v != id_;
                fillChunk(c, id_);
            }
    return total;
}

int World::top(int x, int y, u32 mask, int below, bool& found) const
{
    found = false;
    if (chunks_.empty())
        return 0;
    const int lx = x & (dims.S - 1), ly = y & (dims.S - 1);
    below = std::min(below, (highest_ + 1) * dims.H - 1);
    for (int cz = below >> dims.hb; cz >= lowest_; cz--)
    {
        const Chunk* c = chunk(x >> dims.sb, y >> dims.sb, cz);
        if (!c || (!c->blocks && !(types_->maskOf(c->uniform) & mask)))
            continue;
        for (int z = std::min(below - cz * dims.H, dims.H - 1); z >= 0; z--)
            if (types_->maskOf(c->get(dims.at(lx, ly, z))) & mask)
            {
                found = true;
                return cz * dims.H + z;
            }
    }
    return 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Change lists: the old arrays of every chunk that was written to are kept, and compared at the end
// ---------------------------------------------------------------------------------------------------------------------

bool World::recordBegin()
{
    if (recording_)
        return false;
    recording_ = true;
    return true;
}

DataPtr World::recordEnd()
{
    recording_ = false;
    auto d = std::make_shared<Data>();
    d->kind = DataKind::Changes;
    Changes& out = d->changes;
    out.S = dims.S;
    out.H = dims.H;
    for (auto& i : old_)
    {
        const Old& o = i.second;
        if (const Chunk* c = chunk(o.cx, o.cy, o.cz))
        {
            ChangePart p;
            p.cx = o.cx;
            p.cy = o.cy;
            p.cz = o.cz;
            for (u32 k = 0; k < dims.cells; k++)
            {
                const u16 was = o.blocks ? o.blocks->v[k] : o.uniform, now = c->get(k);
                if (was == now)
                    continue;
                p.cell.push_back(k);
                p.before.push_back(was);
                p.after.push_back(now);
            }
            if (!p.cell.empty())
            {
                out.count += p.cell.size();
                out.parts.push_back(std::move(p));
            }
        }
        unpin(o.blocks);
    }
    old_.clear();
    std::sort(out.parts.begin(), out.parts.end(),
              [](const ChangePart& a, const ChangePart& b) { return a.cz != b.cz ? a.cz < b.cz : a.cy != b.cy ? a.cy < b.cy : a.cx < b.cx; });
    return d;
}

std::size_t World::apply(const Changes& list, bool undo)
{
    std::size_t total = 0;
    for (const ChangePart& p : list.parts)
    {
        const std::vector<u16>& to = undo ? p.before : p.after;
        const int ox = p.cx * dims.S, oy = p.cy * dims.S, oz = p.cz * dims.H;
        if (p.cell.size() < 64)
        {
            for (std::size_t i = 0; i < p.cell.size(); i++)
                total += set(ox + dims.x(p.cell[i]), oy + dims.y(p.cell[i]), oz + dims.z(p.cell[i]), to[i]);
            continue;
        }
        std::vector<u16> v(dims.cells);
        Chunk* c = need(p.cx, p.cy, p.cz);
        for (u32 i = 0; i < dims.cells; i++)
            v[i] = c->get(i);
        for (std::size_t i = 0; i < p.cell.size(); i++)
        {
            total += v[p.cell[i]] != to[i];
            v[p.cell[i]] = to[i];
        }
        putChunk(c, std::move(v));
    }
    return total;
}

// ---------------------------------------------------------------------------------------------------------------------
// Options
// ---------------------------------------------------------------------------------------------------------------------

Types& World::changeTypes()
{
    if (types_->pins > 0)
    {
        types_ = std::make_shared<Types>(*types_);
        types_->pins = 0;
    }
    return *types_;
}

void World::remeshAll()
{
    for (auto& c : chunks_)
        dirty(c.second.get(), false);
}

void World::relightAll()
{
    stop();
    lightQueue_.clear();
    for (auto& i : chunks_)
    {
        Chunk* c = i.second.get();
        c->relight.clear();
        c->relightSides = 0;
        c->inLightQueue = false;
        c->light.reset();
        c->uniformLight = mesh_.lighting ? 0 : 0xF0;
        c->state = mesh_.lighting ? Chunk::Unlit : Chunk::Lit;
        queueLight(c);
    }
    remeshAll();
}

double World::option(i32 o) const
{
    switch (o)
    {
    case OptGreedy: return mesh_.greedy;
    case OptAo: return mesh_.ao;
    case OptSmoothLight: return mesh_.smooth;
    case OptLighting: return mesh_.lighting;
    case OptSkyLight: return mesh_.sky;
    case OptOpenSides: return mesh_.openSides;
    case OptOpenBottom: return mesh_.openBottom;
    case OptWaitNeighbours: return waitNeighbours_;
    case OptViewDistance: return viewDistance_;
    case OptLod1: return lod_[0];
    case OptLod2: return lod_[1];
    case OptLod3: return lod_[2];
    case OptRightHanded: return mesh_.rightHanded;
    case OptAtlasColumns: return mesh_.columns;
    case OptAtlasRows: return mesh_.rows;
    case OptAtlasInset: return mesh_.inset;
    case OptMinLight: return mesh_.minLight;
    case OptFaceShade: return mesh_.faceShade;
    case OptFrameBudget: return budget_;
    default: return 0;
    }
}

bool World::setOption(i32 o, double v)
{
    if (o < 0 || o >= OptCount)
    {
        fail(InvalidArgument, "no such option: use VoxelOption");
        return false;
    }
    if (!(v >= -1e9 && v <= 1e9))
    {
        fail(InvalidArgument, "this isn't a number an option can have");
        return false;
    }
    const bool flag = v >= 0.5;
    const auto within = [&](double lo, double hi) {
        if (v >= lo && v <= hi)
            return true;
        fail(InvalidArgument, "this option goes from " + std::to_string(lo) + " to " + std::to_string(hi));
        return false;
    };
    if (option(o) == v)
        return true;
    switch (o)
    {
    case OptGreedy:
        if (flag && mesh_.layout.atlasUv)
        {
            fail(InvalidArgument, "joined faces repeat a tile, which tu, tv, cx and cy in the vertex layout can't do: use tile with u and v, and a shader");
            return false;
        }
        mesh_.greedy = flag;
        break;
    case OptAo: if (!within(0, 1)) return false; mesh_.ao = v; break;
    case OptSmoothLight: mesh_.smooth = flag; break;
    case OptLighting: mesh_.lighting = flag; relightAll(); return true;
    case OptSkyLight: mesh_.sky = flag; relightAll(); return true;
    case OptOpenSides: mesh_.openSides = flag; break;
    case OptOpenBottom: mesh_.openBottom = flag; break;
    case OptWaitNeighbours: waitNeighbours_ = flag; return true;
    case OptViewDistance: if (!within(0, 1e6)) return false; viewDistance_ = v; lodsChanged_ = true; return true;
    case OptLod1:
    case OptLod2:
    case OptLod3:
        if (!within(0, 1e6))
            return false;
        lod_[o - OptLod1] = v;
        mesh_.maxLod = 0;
        for (int k = 1; k <= 3; k++)
            if (lod_[k - 1] > 0 && dims.S >> k >= 2 && dims.H >> k >= 2)
                mesh_.maxLod = k;
        lodsChanged_ = true;
        return true;
    case OptRightHanded: mesh_.rightHanded = flag; break;
    case OptAtlasColumns: if (!within(1, 65535)) return false; mesh_.columns = static_cast<int>(v); break;
    case OptAtlasRows: if (!within(1, 65535)) return false; mesh_.rows = static_cast<int>(v); break;
    case OptAtlasInset: if (!within(0, 0.49)) return false; mesh_.inset = v; break;
    case OptMinLight: if (!within(0, 1)) return false; mesh_.minLight = v; break;
    case OptFaceShade: if (!within(0, 1)) return false; mesh_.faceShade = v; break;
    case OptFrameBudget: if (!within(0.5, 1000)) return false; budget_ = v; return true;
    default: break;
    }
    remeshAll();
    return true;
}

bool World::setLayout(const std::string& text)
{
    Layout l;
    std::string error;
    if (!l.parse(text, error))
    {
        fail(InvalidArgument, error);
        return false;
    }
    if (l.atlasUv && mesh_.greedy)
    {
        fail(InvalidArgument, "tu, tv, cx and cy can't be used while VoxelOption.Greedy is on: a joined face repeats its tile");
        return false;
    }
    mesh_.layout = std::move(l);
    remeshAll();
    return true;
}

} // namespace gmvoxel
