// GMVoxel extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
// They check what they are given and change nothing when it is wrong.
#include "GMVoxel_native.h"

#include "core/GMExtUtils.h"
#include "vx_core.h"
#include "web.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <optional>

using namespace gmvoxel;
using gm::wire::GMBuffer;
using gm::wire::GMFunction;

#define GMVOXEL_VERSION "1.0.0"

namespace
{

constexpr double kNothing = -1000000;
constexpr double kMostCells = 268435456; // 2^28 blocks in one call

u64 idOf(double v) { return v >= 1 && v < 9007199254740992.0 ? static_cast<u64>(v) : 0; }

World* worldOf(double v)
{
    succeed();
    World* w = findWorld(idOf(v));
    if (!w)
        fail(InvalidHandle, findData(idOf(v)) ? "this is data, not a world" : "no such world");
    return w;
}

const char* nameOf(DataKind k)
{
    static const char* const names[] = {"packed bytes", "a mesh", "a clip", "a change list", "a flood"};
    return names[static_cast<int>(k)];
}

DataPtr dataOf(double v)
{
    succeed();
    DataPtr d = findData(idOf(v));
    if (!d)
        fail(InvalidHandle, findWorld(idOf(v)) ? "this is a world, not data" : "no such data: it was freed already, or never made");
    return d;
}
DataPtr dataOf(double v, DataKind kind)
{
    DataPtr d = dataOf(v);
    if (d && d->kind != kind)
    {
        fail(WrongKind, std::string("this is ") + nameOf(d->kind) + ", not " + nameOf(kind));
        return nullptr;
    }
    return d;
}
double give(DataPtr d) { return static_cast<double>(addData(std::move(d))); }

bool cellOf(double x, double y, double z, Ivec& out)
{
    if (!(x >= -kLimitXY && x <= kLimitXY && y >= -kLimitXY && y <= kLimitXY && z >= -kLimitZ && z <= kLimitZ))
    {
        fail(OutOfRange, "x and y go from -30000000 to 30000000, z from -100000 to 100000");
        return false;
    }
    out = {static_cast<int>(std::floor(x)), static_cast<int>(std::floor(y)), static_cast<int>(std::floor(z))};
    return true;
}

struct Region
{
    Ivec a, b;
    double cells() const { return (double(b.x) - a.x + 1) * (double(b.y) - a.y + 1) * (double(b.z) - a.z + 1); }
    int w() const { return b.x - a.x + 1; }
    int h() const { return b.y - a.y + 1; }
    int d() const { return b.z - a.z + 1; }
};

// The corners in any order
bool regionOf(double x1, double y1, double z1, double x2, double y2, double z2, Region& r, double most = kMostCells)
{
    if (!cellOf(std::min(x1, x2), std::min(y1, y2), std::min(z1, z2), r.a) || !cellOf(std::max(x1, x2), std::max(y1, y2), std::max(z1, z2), r.b))
        return false;
    if (r.cells() <= most)
        return true;
    fail(OutOfRange, "too many blocks at once: 268435456 at most");
    return false;
}

bool typeOf(double v, u16& out)
{
    if (!(v >= 0 && v < kMaxTypes))
    {
        fail(InvalidArgument, "a block type is a number from 0 to 65534");
        return false;
    }
    out = static_cast<u16>(v);
    return true;
}

u32 maskOf(double v) { return v >= 0 && v < 4294967296.0 ? static_cast<u32>(v) : v == -1 ? ~0u : 0u; }
bool finite(std::initializer_list<double> all)
{
    for (const double v : all)
        if (!std::isfinite(v))
        {
            fail(InvalidArgument, "a number is infinite or NaN");
            return false;
        }
    return true;
}

bool chunkOk(const World& w, i32 cx, i32 cy, i32 cz)
{
    const i32 xy = kLimitXY >> w.dims.sb, z = kLimitZ >> w.dims.hb;
    if (cx >= -xy && cx <= xy && cy >= -xy && cy <= xy && cz >= -z && cz <= z)
        return true;
    fail(OutOfRange, "this chunk is too far away");
    return false;
}

// `need` bytes from offset on
u8* bytesAt(const GMBuffer& b, double offset, double need)
{
    const double total = static_cast<double>(b.length());
    if (!(offset >= 0) || offset != std::floor(offset))
    {
        fail(InvalidArgument, "the offset must be a whole number from 0 on");
        return nullptr;
    }
    if (offset + need > total)
    {
        fail(BufferTooSmall, "the buffer has " + std::to_string(static_cast<i64>(total)) + " bytes, " + std::to_string(static_cast<i64>(offset + need)) + " are needed");
        return nullptr;
    }
    return const_cast<u8*>(reinterpret_cast<const u8*>(b.data())) + static_cast<std::size_t>(offset);
}

// Bytes of packed data that the game gives; size < 0 = to the end
const u8* packedAt(const GMBuffer& b, double offset, double size, std::size_t& n)
{
    if (size < 0)
        size = std::max(0.0, static_cast<double>(b.length()) - offset);
    const u8* p = bytesAt(b, offset, size);
    if (!p)
        return nullptr;
    n = static_cast<std::size_t>(size);
    webReading(p, n);
    return p;
}

// As many whole records as fit, and how many there are
template <class T>
double recordsOut(const std::vector<T>& all, std::size_t perRecord, const GMBuffer& b, double offset)
{
    const std::size_t count = all.size() / perRecord, bytes = perRecord * sizeof(T);
    u8* p = bytesAt(b, offset, 0);
    if (!p)
        return lastErrorCode();
    const std::size_t n = std::min(count, static_cast<std::size_t>(static_cast<double>(b.length()) - offset) / bytes) * bytes;
    if (n)
        std::memcpy(p, all.data(), n);
    webWritten(p, n);
    return static_cast<double>(count);
}

enum { BufferU8 = 1, BufferS8 = 2, BufferU16 = 3, BufferS16 = 4, BufferU32 = 5, BufferS32 = 6, BufferF32 = 8, BufferF64 = 9 };

bool blockData(i32 type, int& bytes)
{
    bytes = type == BufferU8 ? 1 : type == BufferU16 ? 2 : 0;
    if (!bytes)
        fail(InvalidArgument, "block types are stored as buffer_u8 or buffer_u16");
    return bytes > 0;
}
u16 blockFrom(const u8* p, std::size_t i, int bytes)
{
    const u16 v = bytes == 1 ? p[i] : static_cast<u16>(p[i * 2] | p[i * 2 + 1] << 8);
    return v < kMaxTypes ? v : u16(0);
}

// fn(x, y, z, type) for every block, x fastest
template <class F>
void scan(const World& w, const Region& r, F&& fn)
{
    const Dims& d = w.dims;
    for (int z = r.a.z; z <= r.b.z; z++)
        for (int y = r.a.y; y <= r.b.y; y++)
            for (int x = r.a.x; x <= r.b.x;)
            {
                const Chunk* c = w.chunkAt(x, y, z);
                const int end = std::min(r.b.x, x | (d.S - 1));
                const u32 row = d.at(0, y & (d.S - 1), z & (d.H - 1));
                for (; x <= end; x++)
                    fn(x, y, z, c ? c->get(row + static_cast<u32>(x & (d.S - 1))) : u16(0));
            }
}

std::string hex(u64 v)
{
    static const char digits[] = "0123456789abcdef";
    std::string s(16, '0');
    for (int i = 15; i >= 0; i--, v >>= 4)
        s[static_cast<std::size_t>(i)] = digits[v & 15];
    return s;
}

void shapeChanged(World& w, i32 shape, std::shared_ptr<Shape> s)
{
    finishShape(*s);
    Types& t = w.changeTypes();
    t.shapes[static_cast<std::size_t>(shape)] = std::move(s);
    for (u32 id = 0; id < t.info.size(); id++)
        if (t.info[id].shape == shape)
            t.refresh(id);
    w.remeshAll();
}

// A copy to change: jobs may read the old one
std::shared_ptr<Shape> shapeCopy(const World& w, i32 shape)
{
    if (shape < 1 || static_cast<std::size_t>(shape) >= w.types().shapes.size())
    {
        fail(InvalidArgument, "no such shape: voxel_shape_create makes one");
        return nullptr;
    }
    return std::make_shared<Shape>(*w.types().shapes[static_cast<std::size_t>(shape)]);
}

bool boxOk(double x1, double y1, double z1, double x2, double y2, double z2, Box& b)
{
    b = {std::min(x1, x2), std::min(y1, y2), std::min(z1, z2), std::max(x1, x2), std::max(y1, y2), std::max(z1, z2)};
    if (b.x0 >= 0 && b.y0 >= 0 && b.z0 >= 0 && b.x1 <= 1 && b.y1 <= 1 && b.z1 <= 1 && b.x0 < b.x1 && b.y0 < b.y1 && b.z0 < b.z1)
        return true;
    fail(InvalidArgument, "a box must lie inside the block: 0 to 1 in x, y and z");
    return false;
}

void turn(const Shape& from, int turns, Shape& to)
{
    static const i32 kNext[6] = {2, 3, 1, 0, 4, 5}; // +x becomes +y, +y becomes -x
    to = from;
    for (int t = 0; t < turns; t++)
    {
        for (ShapeQuad& q : to.quads)
        {
            for (int i = 0; i < 4; i++)
            {
                const float x = q.x[i];
                q.x[i] = 1 - q.y[i];
                q.y[i] = x;
            }
            if (q.cull >= 0)
                q.cull = kNext[q.cull];
        }
        for (Box& b : to.boxes)
            b = {1 - b.y1, b.x0, b.z0, 1 - b.y0, b.x1, b.z1};
    }
}

bool moverOk(double x, double y, double z, double sx, double sy, double sz, double dx, double dy, double dz, double farthest)
{
    Ivec unused;
    if (!cellOf(x, y, z, unused) || !finite({sx, sy, sz, dx, dy, dz}))
        return false;
    if (!(sx > 0 && sy > 0 && sz > 0 && sx <= 64 && sy <= 64 && sz <= 64))
    {
        fail(InvalidArgument, "the size of the box must be above 0 and at most 64 blocks");
        return false;
    }
    if (std::fabs(dx) > farthest || std::fabs(dy) > farthest || std::fabs(dz) > farthest)
    {
        fail(OutOfRange, "a box can't move that far at once: " + std::to_string(static_cast<int>(farthest)) + " blocks at most");
        return false;
    }
    return true;
}

gm_structs::VoxelHit hitOut(const Hit& h)
{
    gm_structs::VoxelHit o;
    o.x = h.x;
    o.y = h.y;
    o.z = h.z;
    o.type = h.type;
    o.side = h.side;
    o.distance = h.distance;
    o.hit_x = h.px;
    o.hit_y = h.py;
    o.hit_z = h.pz;
    o.next_x = h.side >= 0 ? h.x + kDx[h.side] : h.x;
    o.next_y = h.side >= 0 ? h.y + kDy[h.side] : h.y;
    o.next_z = h.side >= 0 ? h.z + kDz[h.side] : h.z;
    return o;
}

} // namespace

// =====================================================================================================================
// General
// =====================================================================================================================

std::string voxel_get_version() { return "GMVoxel " GMVOXEL_VERSION; }
bool voxel_is_ready() { return true; }
std::int32_t voxel_last_error_code() { return lastErrorCode(); }
std::string voxel_last_error() { return lastError(); }

std::optional<gm_structs::VoxelInfo> voxel_get_info()
{
    succeed();
    gm_structs::VoxelInfo o;
    o.threads = threadCount();
    o.worlds = static_cast<double>(worldCount());
    o.data = static_cast<double>(dataCount());
    o.data_bytes = static_cast<double>(dataBytes());
    return o;
}

std::int32_t voxel_use_threads(bool use)
{
    succeed();
    useThreads(use);
    return threadCount();
}

void voxel_shutdown()
{
    shutdownAll();
    succeed();
}

std::int32_t __voxel_frame()
{
    savesFrame();
    return Ok;
}

// =====================================================================================================================
// Worlds
// =====================================================================================================================

double voxel_world_create(std::int32_t size, std::int32_t height)
{
    succeed();
    if (size != 8 && size != 16 && size != 32)
        return fail(InvalidArgument, "the size of a chunk must be 8, 16 or 32 blocks"), 0;
    if (height < 8 || height > 256 || (height & (height - 1)))
        return fail(InvalidArgument, "the height of a chunk must be 8, 16, 32, 64, 128 or 256 blocks"), 0;
    return static_cast<double>(addWorld(std::make_unique<World>(size, height)));
}

std::int32_t voxel_world_destroy(double world)
{
    if (!worldOf(world))
        return lastErrorCode();
    removeWorld(idOf(world));
    return Ok;
}

std::int32_t voxel_world_clear(double world)
{
    World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    if (w->recording())
        return fail(Busy, "changes are being recorded: voxel_changes_end first");
    w->clear();
    return Ok;
}

std::int32_t voxel_world_set_option(double world, std::int32_t option, double value)
{
    World* w = worldOf(world);
    return w && w->setOption(option, value) ? static_cast<std::int32_t>(Ok) : lastErrorCode();
}

double voxel_world_get_option(double world, std::int32_t option)
{
    const World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    if (option < 0 || option >= OptCount)
        return fail(InvalidArgument, "no such option: use VoxelOption");
    return w->option(option);
}

std::int32_t voxel_world_set_layout(double world, std::string_view layout)
{
    World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    const std::string text = layout == "standard" ? kLayoutStandard : layout == "compact" ? kLayoutCompact : std::string(layout);
    return w->setLayout(text) ? static_cast<std::int32_t>(Ok) : lastErrorCode();
}

std::string voxel_world_get_layout(double world)
{
    const World* w = worldOf(world);
    return w ? w->mesh().layout.text : "";
}

std::int32_t voxel_world_on_mesh(double world, const std::optional<GMFunction>& callback)
{
    World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    if (!callback)
    {
        w->onMesh(nullptr);
        return Ok;
    }
    w->onMesh([f = *callback](const MeshEvent& e) {
        f.call(double(e.slot), double(e.cx), double(e.cy), double(e.cz), static_cast<double>(e.mesh), double(e.counts[0]), double(e.counts[1]), double(e.counts[2]), double(e.lod));
    });
    return Ok;
}

double voxel_world_update(double world, double x, double y, double z)
{
    World* w = worldOf(world);
    if (!w || !finite({x, y, z}))
        return lastErrorCode();
    return static_cast<double>(w->update(x, y, z));
}

bool voxel_world_finish(double world, double milliseconds)
{
    World* w = worldOf(world);
    return w && w->finish(milliseconds != milliseconds ? 0 : milliseconds);
}

std::int32_t voxel_world_remesh(double world)
{
    World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    w->remeshAll();
    return Ok;
}

std::optional<gm_structs::VoxelWorldInfo> voxel_world_get_info(double world)
{
    const World* w = worldOf(world);
    if (!w)
        return std::nullopt;
    gm_structs::VoxelWorldInfo o;
    o.chunk_size = w->dims.S;
    o.chunk_height = w->dims.H;
    o.chunks = static_cast<double>(w->count());
    o.memory = static_cast<double>(w->memory());
    o.waiting = static_cast<double>(w->waiting());
    o.jobs = static_cast<double>(w->jobsDone);
    o.job_time = w->lastJobMs;
    o.vertex_size = w->mesh().layout.stride;
    return o;
}

std::string voxel_world_hash(double world)
{
    const World* w = worldOf(world);
    if (!w)
        return "";
    u64 h = hash64(nullptr, 0);
    for (const Chunk* c : w->sorted())
    {
        bool flat = true;
        const u16 first = c->get(0);
        if (c->blocks)
            for (const u16 v : c->blocks->v)
                if (v != first)
                {
                    flat = false;
                    break;
                }
        if (flat && first == 0)
            continue; // an empty chunk is the same as none
        const i32 head[4] = {c->cx, c->cy, c->cz, flat ? first : -1};
        h = hash64(head, sizeof head, h);
        if (!flat)
            h = hash64(c->blocks->v.data(), c->blocks->v.size() * 2, h);
    }
    return hex(h);
}

// =====================================================================================================================
// Chunks
// =====================================================================================================================

std::int32_t voxel_chunk_create(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz)
{
    World* w = worldOf(world);
    if (!w || !chunkOk(*w, cx, cy, cz))
        return lastErrorCode();
    w->need(cx, cy, cz)->filler = false;
    return Ok;
}

bool voxel_chunk_exists(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz)
{
    const World* w = worldOf(world);
    return w && chunkOk(*w, cx, cy, cz) && w->chunk(cx, cy, cz);
}

std::int32_t voxel_chunk_remove(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz)
{
    World* w = worldOf(world);
    if (!w || !chunkOk(*w, cx, cy, cz))
        return lastErrorCode();
    return w->remove(cx, cy, cz) ? static_cast<std::int32_t>(Ok) : fail(NoChunk, "there is no chunk");
}

double voxel_chunk_remove_far(double world, double x, double y, double distance)
{
    World* w = worldOf(world);
    if (!w || !finite({x, y, distance}))
        return lastErrorCode();
    int n = 0;
    for (const Chunk* c : w->sorted())
    {
        const double dx = (c->cx + 0.5) * w->dims.S - x, dy = (c->cy + 0.5) * w->dims.S - y;
        if (dx * dx + dy * dy > distance * distance)
            n += w->remove(c->cx, c->cy, c->cz);
    }
    return n;
}

double voxel_chunk_count(double world)
{
    const World* w = worldOf(world);
    return w ? static_cast<double>(w->count()) : lastErrorCode();
}

double voxel_chunk_list(double world, GMBuffer buffer, double offset)
{
    const World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    std::vector<i32> all;
    for (const Chunk* c : w->sorted())
        all.insert(all.end(), {c->cx, c->cy, c->cz, static_cast<i32>(c->slot)});
    return recordsOut(all, 4, buffer, offset);
}

double voxel_chunk_slot(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz)
{
    const World* w = worldOf(world);
    const Chunk* c = w && chunkOk(*w, cx, cy, cz) ? w->chunk(cx, cy, cz) : nullptr;
    return c ? static_cast<double>(c->slot) : -1.0;
}

// =====================================================================================================================
// Blocks
// =====================================================================================================================

double voxel_get(double world, double x, double y, double z)
{
    const World* w = worldOf(world);
    Ivec c;
    return w && cellOf(x, y, z, c) ? w->get(c.x, c.y, c.z) : 0;
}

std::int32_t voxel_set(double world, double x, double y, double z, double type)
{
    World* w = worldOf(world);
    Ivec c;
    u16 t;
    if (!w || !cellOf(x, y, z, c) || !typeOf(type, t))
        return lastErrorCode();
    return w->set(c.x, c.y, c.z, t);
}

double voxel_fill(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type)
{
    World* w = worldOf(world);
    Region r;
    u16 t;
    if (!w || !regionOf(x1, y1, z1, x2, y2, z2, r) || !typeOf(type, t))
        return lastErrorCode();
    return static_cast<double>(w->fill(r.a, r.b, t));
}

double voxel_fill_sphere(double world, double x, double y, double z, double radius, double type)
{
    World* w = worldOf(world);
    Region r;
    u16 t;
    if (!w || !typeOf(type, t) || !finite({x, y, z, radius}))
        return lastErrorCode();
    if (radius < 0)
        return 0;
    if (!regionOf(x - radius, y - radius, z - radius, x + radius, y + radius, z + radius, r))
        return lastErrorCode();
    const double most = radius * radius;
    return static_cast<double>(w->change(r.a, r.b, [&](int a, int b, int c, u16 was) {
        const double dx = a + 0.5 - x, dy = b + 0.5 - y, dz = c + 0.5 - z;
        return dx * dx + dy * dy + dz * dz <= most ? t : was;
    }));
}

double voxel_replace(double world, double x1, double y1, double z1, double x2, double y2, double z2, double from, double to)
{
    World* w = worldOf(world);
    Region r;
    u16 a, b;
    if (!w || !regionOf(x1, y1, z1, x2, y2, z2, r) || !typeOf(from, a) || !typeOf(to, b))
        return lastErrorCode();
    return static_cast<double>(w->change(r.a, r.b, [a, b](int, int, int, u16 was) { return was == a ? b : was; }));
}

double voxel_count(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type)
{
    const World* w = worldOf(world);
    Region r;
    u16 t;
    if (!w || !regionOf(x1, y1, z1, x2, y2, z2, r) || !typeOf(type, t))
        return lastErrorCode();
    std::size_t n = 0;
    scan(*w, r, [&n, t](int, int, int, u16 id) { n += id == t; });
    return static_cast<double>(n);
}

double voxel_read_box(double world, double x1, double y1, double z1, double x2, double y2, double z2, GMBuffer buffer, double offset, std::int32_t data_type)
{
    const World* w = worldOf(world);
    Region r;
    int bytes;
    if (!w || !regionOf(x1, y1, z1, x2, y2, z2, r) || !blockData(data_type, bytes))
        return lastErrorCode();
    u8* p = bytesAt(buffer, offset, r.cells() * bytes);
    if (!p)
        return lastErrorCode();
    u8* q = p;
    if (bytes == 1)
        scan(*w, r, [&q](int, int, int, u16 id) { *q++ = static_cast<u8>(id < 255 ? id : 255); });
    else
        scan(*w, r, [&q](int, int, int, u16 id) {
            *q++ = static_cast<u8>(id);
            *q++ = static_cast<u8>(id >> 8);
        });
    webWritten(p, static_cast<std::size_t>(q - p));
    return static_cast<double>(q - p);
}

double voxel_write_box(double world, double x1, double y1, double z1, double x2, double y2, double z2, GMBuffer buffer, double offset, std::int32_t data_type)
{
    World* w = worldOf(world);
    Region r;
    int bytes;
    if (!w || !regionOf(x1, y1, z1, x2, y2, z2, r) || !blockData(data_type, bytes))
        return lastErrorCode();
    const u8* p = bytesAt(buffer, offset, r.cells() * bytes);
    if (!p)
        return lastErrorCode();
    webReading(p, static_cast<std::size_t>(r.cells()) * static_cast<std::size_t>(bytes));
    const auto row = static_cast<std::size_t>(r.w()), slab = row * static_cast<std::size_t>(r.h());
    return static_cast<double>(w->change(r.a, r.b, [&](int x, int y, int z, u16) {
        return blockFrom(p, static_cast<std::size_t>(x - r.a.x) + static_cast<std::size_t>(y - r.a.y) * row + static_cast<std::size_t>(z - r.a.z) * slab, bytes);
    }));
}

double voxel_fill_heights(double world, double x, double y, std::int32_t width, std::int32_t length, double bottom, GMBuffer buffer, double offset, std::int32_t data_type, double type)
{
    World* w = worldOf(world);
    Ivec a, b;
    u16 t;
    if (!w || !typeOf(type, t) || !cellOf(x, y, bottom, a))
        return lastErrorCode();
    if (width < 1 || length < 1 || width > 16384 || length > 16384)
        return fail(InvalidArgument, "width and length must be 1 to 16384");
    static const int kSize[10] = {0, 1, 1, 2, 2, 4, 4, 0, 4, 8};
    const int each = data_type >= 1 && data_type <= 9 ? kSize[data_type] : 0;
    if (!each)
        return fail(InvalidArgument, "the type of the heights must be buffer_u8, s8, u16, s16, u32, s32, f32 or f64");
    const std::size_t columns = static_cast<std::size_t>(width) * static_cast<std::size_t>(length);
    const u8* p = bytesAt(buffer, offset, static_cast<double>(columns) * each);
    if (!p || !cellOf(a.x + width - 1.0, a.y + length - 1.0, bottom, b))
        return lastErrorCode();
    webReading(p, columns * static_cast<std::size_t>(each));
    std::vector<int> top(columns); // the first block that stays
    int highest = a.z;
    for (std::size_t i = 0; i < columns; i++)
    {
        const u8* q = p + i * static_cast<std::size_t>(each);
        const auto as = [q](auto v) {
            std::memcpy(&v, q, sizeof v);
            return static_cast<double>(v);
        };
        double v = 0;
        switch (data_type)
        {
        case BufferU8: v = as(u8()); break;
        case BufferS8: v = as(std::int8_t()); break;
        case BufferU16: v = as(u16()); break;
        case BufferS16: v = as(std::int16_t()); break;
        case BufferU32: v = as(u32()); break;
        case BufferS32: v = as(i32()); break;
        case BufferF32: v = as(float()); break;
        default: v = as(double()); break;
        }
        top[i] = v > a.z ? static_cast<int>(std::floor(std::min(v, static_cast<double>(kLimitZ)))) : a.z;
        highest = std::max(highest, top[i]);
    }
    if (highest <= a.z)
        return 0;
    b.z = highest - 1;
    if (Region{a, b}.cells() > kMostCells)
        return fail(OutOfRange, "too many blocks at once: 268435456 at most");
    return static_cast<double>(w->change(a, b, [&](int cx, int cy, int cz, u16 was) {
        return cz < top[static_cast<std::size_t>(cx - a.x) + static_cast<std::size_t>(cy - a.y) * static_cast<std::size_t>(width)] ? t : was;
    }));
}

double voxel_top(double world, double x, double y, double mask, double below)
{
    const World* w = worldOf(world);
    Ivec c;
    if (!w || !cellOf(x, y, below >= kLimitZ ? static_cast<double>(kLimitZ) : below, c))
        return kNothing;
    bool found = false;
    const int z = w->top(c.x, c.y, maskOf(mask), c.z, found);
    return found ? z : kNothing;
}

// =====================================================================================================================
// Clips
// =====================================================================================================================

double voxel_copy(double world, double x1, double y1, double z1, double x2, double y2, double z2)
{
    const World* w = worldOf(world);
    Region r;
    if (!w || !regionOf(x1, y1, z1, x2, y2, z2, r, 67108864))
        return 0;
    auto d = std::make_shared<Data>();
    d->kind = DataKind::Clip;
    d->clip.w = r.w();
    d->clip.h = r.h();
    d->clip.d = r.d();
    if (d->clip.w > 4096 || d->clip.h > 4096 || d->clip.d > 4096)
        return fail(OutOfRange, "a clip can be 4096 blocks long at most"), 0;
    d->clip.v.reserve(static_cast<std::size_t>(r.cells()));
    scan(*w, r, [&d](int, int, int, u16 id) { d->clip.v.push_back(id); });
    return give(std::move(d));
}

double voxel_paste(double world, double clip, double x, double y, double z, std::int32_t turns, bool skip_air)
{
    World* w = worldOf(world);
    const DataPtr d = w ? dataOf(clip, DataKind::Clip) : nullptr;
    Ivec a, b;
    if (!d || !cellOf(x, y, z, a))
        return lastErrorCode();
    const Clip& c = d->clip;
    const int t = turns & 3, W = t & 1 ? c.h : c.w, L = t & 1 ? c.w : c.h;
    if (!cellOf(a.x + W - 1.0, a.y + L - 1.0, a.z + c.d - 1.0, b))
        return lastErrorCode();
    return static_cast<double>(w->change(a, b, [&](int gx, int gy, int gz, u16 was) {
        const int px = gx - a.x, py = gy - a.y;
        const int sx = t == 0 ? px : t == 1 ? py : t == 2 ? c.w - 1 - px : c.w - 1 - py;
        const int sy = t == 0 ? py : t == 1 ? c.h - 1 - px : t == 2 ? c.h - 1 - py : px;
        const u16 id = c.v[static_cast<std::size_t>(sx) + static_cast<std::size_t>(c.w) * (static_cast<std::size_t>(sy) + static_cast<std::size_t>(c.h) * static_cast<std::size_t>(gz - a.z))];
        return id || !skip_air ? id : was;
    }));
}

double voxel_clip_from_buffer(std::int32_t width, std::int32_t length, std::int32_t height, GMBuffer buffer, double offset, std::int32_t data_type)
{
    succeed();
    int bytes;
    if (!blockData(data_type, bytes))
        return 0;
    if (width < 1 || length < 1 || height < 1 || width > 4096 || length > 4096 || height > 4096 || double(width) * length * height > 67108864)
        return fail(OutOfRange, "a clip can be 4096 blocks long and have 67108864 blocks at most"), 0;
    const std::size_t n = static_cast<std::size_t>(width) * static_cast<std::size_t>(length) * static_cast<std::size_t>(height);
    const u8* p = bytesAt(buffer, offset, static_cast<double>(n) * bytes);
    if (!p)
        return 0;
    webReading(p, n * static_cast<std::size_t>(bytes));
    auto d = std::make_shared<Data>();
    d->kind = DataKind::Clip;
    d->clip.w = width;
    d->clip.h = length;
    d->clip.d = height;
    d->clip.v.resize(n);
    for (std::size_t i = 0; i < n; i++)
        d->clip.v[i] = blockFrom(p, i, bytes);
    return give(std::move(d));
}

double voxel_clip_get(double clip, double x, double y, double z)
{
    const DataPtr d = dataOf(clip, DataKind::Clip);
    if (!d)
        return lastErrorCode();
    const Clip& c = d->clip;
    if (!(x >= 0 && y >= 0 && z >= 0 && x < c.w && y < c.h && z < c.d))
        return 0;
    return c.v[static_cast<std::size_t>(x) + static_cast<std::size_t>(c.w) * (static_cast<std::size_t>(y) + static_cast<std::size_t>(c.h) * static_cast<std::size_t>(z))];
}

double voxel_clip_size(double clip, std::int32_t axis)
{
    const DataPtr d = dataOf(clip, DataKind::Clip);
    if (!d)
        return lastErrorCode();
    if (axis < 0 || axis > 2)
        return fail(InvalidArgument, "the axis is 0, 1 or 2");
    return axis == 0 ? d->clip.w : axis == 1 ? d->clip.h : d->clip.d;
}

double voxel_clip_pack(double clip)
{
    const DataPtr d = dataOf(clip, DataKind::Clip);
    if (!d)
        return 0;
    auto o = std::make_shared<Data>();
    packClip(d->clip, o->bytes);
    return give(std::move(o));
}

double voxel_clip_unpack(GMBuffer buffer, double offset, double size)
{
    succeed();
    std::size_t n = 0;
    const u8* p = packedAt(buffer, offset, size, n);
    auto d = std::make_shared<Data>();
    d->kind = DataKind::Clip;
    return p && unpackClip(p, n, d->clip) ? give(std::move(d)) : 0;
}

// =====================================================================================================================
// Change lists
// =====================================================================================================================

std::int32_t voxel_changes_begin(double world)
{
    World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    return w->recordBegin() ? static_cast<std::int32_t>(Ok) : fail(Busy, "changes are being recorded already");
}

double voxel_changes_end(double world)
{
    World* w = worldOf(world);
    if (!w)
        return 0;
    if (!w->recording())
        return fail(InvalidArgument, "voxel_changes_begin was not called"), 0;
    return give(w->recordEnd());
}

double voxel_changes_count(double changes)
{
    const DataPtr d = dataOf(changes, DataKind::Changes);
    return d ? static_cast<double>(d->changes.count) : lastErrorCode();
}

double voxel_changes_apply(double world, double changes, bool undo)
{
    World* w = worldOf(world);
    const DataPtr d = w ? dataOf(changes, DataKind::Changes) : nullptr;
    if (!d)
        return lastErrorCode();
    if (d->changes.S != w->dims.S || d->changes.H != w->dims.H)
        return fail(BadData, "this change list is of a world with chunks of " + std::to_string(d->changes.S) + " x " + std::to_string(d->changes.H) + " blocks");
    return static_cast<double>(w->apply(d->changes, undo));
}

double voxel_changes_read(double changes, GMBuffer buffer, double offset)
{
    const DataPtr d = dataOf(changes, DataKind::Changes);
    if (!d)
        return lastErrorCode();
    const Dims dims(d->changes.S, d->changes.H);
    std::vector<i32> all;
    all.reserve(d->changes.count * 5);
    for (const ChangePart& p : d->changes.parts)
        for (std::size_t i = 0; i < p.cell.size(); i++)
            all.insert(all.end(), {p.cx * dims.S + dims.x(p.cell[i]), p.cy * dims.S + dims.y(p.cell[i]), p.cz * dims.H + dims.z(p.cell[i]), p.before[i], p.after[i]});
    return recordsOut(all, 5, buffer, offset);
}

double voxel_changes_pack(double changes)
{
    const DataPtr d = dataOf(changes, DataKind::Changes);
    if (!d)
        return 0;
    auto o = std::make_shared<Data>();
    packChanges(d->changes, o->bytes);
    return give(std::move(o));
}

double voxel_changes_unpack(GMBuffer buffer, double offset, double size)
{
    succeed();
    std::size_t n = 0;
    const u8* p = packedAt(buffer, offset, size, n);
    auto d = std::make_shared<Data>();
    d->kind = DataKind::Changes;
    return p && unpackChanges(p, n, d->changes) ? give(std::move(d)) : 0;
}

// =====================================================================================================================
// Saving and sending
// =====================================================================================================================

double voxel_chunk_pack(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz)
{
    const World* w = worldOf(world);
    if (!w || !chunkOk(*w, cx, cy, cz))
        return 0;
    const Chunk* c = w->chunk(cx, cy, cz);
    if (!c)
        return fail(NoChunk, "there is no chunk"), 0;
    auto d = std::make_shared<Data>();
    packChunk(w->dims, cx, cy, cz, c->blocks.get(), c->uniform, d->bytes);
    return give(std::move(d));
}

static void place(World& w, PackedChunk&& p)
{
    Chunk* c = w.need(p.cx, p.cy, p.cz);
    if (p.uniform)
        w.fillChunk(c, p.id);
    else
        w.putChunk(c, std::move(p.v));
}

double voxel_chunk_unpack(double world, GMBuffer buffer, double offset, double size)
{
    World* w = worldOf(world);
    std::size_t n = 0;
    const u8* p = w ? packedAt(buffer, offset, size, n) : nullptr;
    if (!p)
        return lastErrorCode();
    PackedChunk c;
    const std::size_t used = unpackChunk(w->dims, p, n, c);
    if (!used)
        return lastErrorCode();
    place(*w, std::move(c));
    return static_cast<double>(used);
}

std::int32_t voxel_world_pack(double world, const GMFunction& callback)
{
    World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    const bool ok = savePacked(*w, [f = callback](DataPtr d) { f.call(d ? static_cast<double>(addData(std::move(d))) : 0.0); });
    return ok ? static_cast<std::int32_t>(Ok) : fail(OutOfMemory, "not enough memory");
}

double voxel_world_unpack(double world, GMBuffer buffer, double offset, double size)
{
    World* w = worldOf(world);
    std::size_t n = 0, count = 0;
    const u8* p = w ? packedAt(buffer, offset, size, n) : nullptr;
    if (!p || !unpackWorld(w->dims, p, n, [w](PackedChunk&& c) { place(*w, std::move(c)); }, count))
        return lastErrorCode();
    return static_cast<double>(count);
}

// =====================================================================================================================
// Data
// =====================================================================================================================

static bool hasBytes(const Data& d)
{
    if (d.kind != DataKind::Clip && d.kind != DataKind::Changes)
        return true;
    fail(WrongKind, std::string("this is ") + nameOf(d.kind) + ": voxel_clip_pack and voxel_changes_pack make bytes of it");
    return false;
}

double voxel_data_size(double data)
{
    const DataPtr d = dataOf(data);
    return d && hasBytes(*d) ? static_cast<double>(d->bytes.size()) : lastErrorCode();
}

double voxel_data_to_buffer(double data, double data_offset, double size, GMBuffer buffer, double offset)
{
    const DataPtr d = dataOf(data);
    if (!d || !hasBytes(*d))
        return lastErrorCode();
    const double total = static_cast<double>(d->bytes.size());
    if (!(data_offset >= 0 && data_offset <= total))
        return fail(InvalidArgument, "the data has only " + std::to_string(d->bytes.size()) + " bytes");
    if (size < 0)
        size = total - data_offset;
    if (!(data_offset + size <= total))
        return fail(InvalidArgument, "the data has only " + std::to_string(d->bytes.size()) + " bytes");
    u8* p = bytesAt(buffer, offset, size);
    if (!p)
        return lastErrorCode();
    const auto n = static_cast<std::size_t>(size);
    if (n)
        std::memcpy(p, d->bytes.data() + static_cast<std::size_t>(data_offset), n);
    webWritten(p, n);
    return size;
}

std::int32_t voxel_data_destroy(double data)
{
    succeed();
    return removeData(idOf(data)) ? static_cast<std::int32_t>(Ok) : fail(InvalidHandle, "no such data: it was freed already, or never made");
}

std::string voxel_data_hash(double data)
{
    const DataPtr d = dataOf(data);
    if (!d)
        return "";
    if (d->kind != DataKind::Clip && d->kind != DataKind::Changes)
        return hex(hash64(d->bytes.data(), d->bytes.size()));
    std::vector<u8> bytes;
    if (d->kind == DataKind::Clip)
        packClip(d->clip, bytes);
    else
        packChanges(d->changes, bytes);
    return hex(hash64(bytes.data(), bytes.size()));
}

// =====================================================================================================================
// Meshes
// =====================================================================================================================

double voxel_mesh_chunk(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz, std::int32_t lod)
{
    World* w = worldOf(world);
    if (!w || !chunkOk(*w, cx, cy, cz))
        return 0;
    if (lod < 0 || lod > 3)
        return fail(InvalidArgument, "lod is 0 to 3"), 0;
    Chunk* c = w->chunk(cx, cy, cz);
    if (!c)
        return fail(NoChunk, "there is no chunk"), 0;
    w->finishLight();
    DataPtr d = w->meshNow(c, lod);
    return d && !d->bytes.empty() ? give(std::move(d)) : 0;
}

double voxel_mesh_vertices(double mesh, std::int32_t layer)
{
    const DataPtr d = dataOf(mesh, DataKind::Mesh);
    if (!d)
        return lastErrorCode();
    if (layer == -1)
        return double(d->counts[0]) + d->counts[1] + d->counts[2];
    if (layer < 1 || layer > kLayers)
        return fail(InvalidArgument, "the layer is VoxelRender.Opaque, Cutout or Transparent, or -1");
    return d->counts[layer - 1];
}

// =====================================================================================================================
// Block types and shapes
// =====================================================================================================================

std::int32_t voxel_type_set(double world, double type, std::int32_t field, double value)
{
    World* w = worldOf(world);
    u16 id;
    if (!w || !typeOf(type, id))
        return lastErrorCode();
    if (id == 0)
        return fail(InvalidArgument, "type 0 is air and stays air");
    const auto within = [value](double lo, double hi, const char* what) {
        if (value >= lo && value <= hi)
            return true;
        fail(InvalidArgument, std::string(what) + " goes from " + std::to_string(static_cast<i64>(lo)) + " to " + std::to_string(static_cast<i64>(hi)));
        return false;
    };
    TypeInfo t = w->types().get(id);
    const TypeInfo was = t;
    bool ok = false;
    switch (field)
    {
    case FieldRender: if ((ok = within(0, 3, "Render"))) t.render = static_cast<u8>(value); break;
    case FieldShape:
        if ((ok = value >= 0 && value < static_cast<double>(w->types().shapes.size())))
            t.shape = static_cast<i32>(value);
        else
            fail(InvalidArgument, "no such shape: voxel_shape_create makes one");
        break;
    case FieldMask: if ((ok = within(0, 4294967295.0, "Mask"))) t.mask = static_cast<u32>(value); break;
    case FieldFilter: if ((ok = within(0, 15, "Filter"))) t.filter = static_cast<u8>(value); break;
    case FieldLight: if ((ok = within(0, 15, "Light"))) t.light = static_cast<u8>(value); break;
    case FieldCullSame: ok = true; t.cullSame = value >= 0.5; break;
    case FieldAo: ok = true; t.ao = value >= 0.5; break;
    case FieldExtra: if ((ok = within(0, 255, "Extra"))) t.extra = static_cast<u8>(value); break;
    case FieldColor:
        if ((ok = within(0, 16777215, "Color")))
        {
            const auto c = static_cast<u32>(value); // GameMaker: blue, green, red
            t.r = static_cast<u8>(c);
            t.g = static_cast<u8>(c >> 8);
            t.b = static_cast<u8>(c >> 16);
        }
        break;
    case FieldAlpha: if ((ok = within(0, 1, "Alpha"))) t.a = static_cast<u8>(std::floor(value * 255 + 0.5)); break;
    case FieldDrop: if ((ok = within(0, 15, "Drop"))) t.drop = static_cast<u8>(value); break;
    default:
        if (field >= FieldTileRight && field <= FieldTileBottom)
        {
            if ((ok = within(0, 65535, "A tile")))
                t.tile[static_cast<std::size_t>(field - FieldTileRight)] = static_cast<u16>(value);
        }
        else
            fail(InvalidArgument, "no such field: use VoxelTypeField");
    }
    if (!ok)
        return lastErrorCode();
    if (t.render == was.render && t.shape == was.shape && t.mask == was.mask && t.filter == was.filter && t.light == was.light && t.cullSame == was.cullSame && t.ao == was.ao &&
        t.extra == was.extra && t.r == was.r && t.g == was.g && t.b == was.b && t.a == was.a && t.drop == was.drop && t.tile == was.tile)
        return Ok;
    w->changeTypes().set(id, t);
    if (t.filter != was.filter || t.light != was.light)
        w->relightAll();
    else if (t.mask == was.mask)
        w->remeshAll();
    return Ok;
}

double voxel_type_get(double world, double type, std::int32_t field)
{
    const World* w = worldOf(world);
    u16 id;
    if (!w || !typeOf(type, id))
        return lastErrorCode();
    const TypeInfo t = w->types().get(id);
    switch (field)
    {
    case FieldRender: return t.render;
    case FieldShape: return t.shape;
    case FieldMask: return t.mask;
    case FieldFilter: return t.filter;
    case FieldLight: return t.light;
    case FieldCullSame: return t.cullSame;
    case FieldAo: return t.ao;
    case FieldExtra: return t.extra;
    case FieldColor: return t.r | t.g << 8 | t.b << 16;
    case FieldAlpha: return t.a / 255.0;
    case FieldDrop: return t.drop;
    default:
        if (field >= FieldTileRight && field <= FieldTileBottom)
            return t.tile[static_cast<std::size_t>(field - FieldTileRight)];
        return fail(InvalidArgument, "no such field: use VoxelTypeField");
    }
}

std::int32_t voxel_shape_create(double world)
{
    World* w = worldOf(world);
    if (!w)
        return lastErrorCode();
    Types& t = w->changeTypes();
    if (t.shapes.size() >= 65536)
        return fail(OutOfRange, "65535 shapes at most");
    t.shapes.push_back(std::make_shared<Shape>());
    return static_cast<std::int32_t>(t.shapes.size() - 1);
}

std::int32_t voxel_shape_add_box(double world, std::int32_t shape, double x1, double y1, double z1, double x2, double y2, double z2)
{
    World* w = worldOf(world);
    auto s = w ? shapeCopy(*w, shape) : nullptr;
    Box b;
    if (!s || !boxOk(x1, y1, z1, x2, y2, z2, b))
        return lastErrorCode();
    const auto f = [](double v) { return static_cast<float>(v); };
    const float lx = f(b.x0), ly = f(b.y0), lz = f(b.z0), hx = f(b.x1), hy = f(b.y1), hz = f(b.z1);
    for (int side = 0; side < 6; side++)
    {
        // left top, right top, right bottom, left bottom, as the mesher has them for cubes; the picture is cut, not squeezed
        ShapeQuad q;
        static const bool kRight[6] = {false, true, true, false, true, false}; // does the axis along the top grow to the right?
        for (int c = 0; c < 4; c++)
        {
            const bool right = c == 1 || c == 2, down = c >= 2, high = kRight[side] ? right : !right;
            const int axis = side / 2;
            q.x[c] = axis == 0 ? (side & 1 ? lx : hx) : high ? hx : lx;
            q.y[c] = axis == 1 ? (side & 1 ? ly : hy) : axis == 0 ? (high ? hy : ly) : (down ? hy : ly);
            q.z[c] = axis == 2 ? (side & 1 ? lz : hz) : down ? lz : hz;
            const float p = axis == 0 ? q.y[c] : q.x[c];
            q.u[c] = kRight[side] ? p : 1 - p;
            q.v[c] = axis == 2 ? q.y[c] : 1 - q.z[c];
        }
        const float edge[6] = {1 - hx, lx, 1 - hy, ly, 1 - hz, lz};
        q.slot = side;
        q.cull = edge[side] <= 0 ? side : -1;
        s->quads.push_back(q);
    }
    s->boxes.push_back(b);
    shapeChanged(*w, shape, std::move(s));
    return Ok;
}

std::int32_t voxel_shape_add_collision(double world, std::int32_t shape, double x1, double y1, double z1, double x2, double y2, double z2)
{
    World* w = worldOf(world);
    auto s = w ? shapeCopy(*w, shape) : nullptr;
    Box b;
    if (!s || !boxOk(x1, y1, z1, x2, y2, z2, b))
        return lastErrorCode();
    s->boxes.push_back(b);
    shapeChanged(*w, shape, std::move(s));
    return Ok;
}

std::int32_t voxel_shape_add_cross(double world, std::int32_t shape)
{
    World* w = worldOf(world);
    auto s = w ? shapeCopy(*w, shape) : nullptr;
    if (!s)
        return lastErrorCode();
    const float a = 0.1464466f, b = 1 - a; // as wide as a block
    const float ends[4][4] = {{a, a, b, b}, {b, b, a, a}, {a, b, b, a}, {b, a, a, b}};
    for (const auto& e : ends)
        s->quads.push_back({{e[0], e[2], e[2], e[0]}, {e[1], e[3], e[3], e[1]}, {1, 1, 0, 0}, {0, 1, 1, 0}, {0, 0, 1, 1}, 0, -1});
    shapeChanged(*w, shape, std::move(s));
    return Ok;
}

std::int32_t voxel_shape_add_quad(double world, std::int32_t shape, const std::vector<double>& points, std::int32_t tile_side, std::int32_t cull_side)
{
    World* w = worldOf(world);
    auto s = w ? shapeCopy(*w, shape) : nullptr;
    if (!s)
        return lastErrorCode();
    if (points.size() != 20)
        return fail(InvalidArgument, "points has x, y, z, u, v of 4 corners: 20 numbers");
    if (tile_side < 0 || tile_side > 5 || cull_side < -1 || cull_side > 5)
        return fail(InvalidArgument, "tile_side is 0 to 5, cull_side -1 to 5");
    ShapeQuad q;
    for (std::size_t c = 0; c < 4; c++)
    {
        float* to[5] = {&q.x[c], &q.y[c], &q.z[c], &q.u[c], &q.v[c]};
        for (std::size_t k = 0; k < 5; k++)
        {
            const double v = points[c * 5 + k];
            if (!(v >= -16 && v <= 16))
                return fail(InvalidArgument, "a corner is too far from the block");
            *to[k] = static_cast<float>(v);
        }
    }
    q.slot = tile_side;
    q.cull = cull_side;
    s->quads.push_back(q);
    shapeChanged(*w, shape, std::move(s));
    return Ok;
}

std::int32_t voxel_shape_rotated(double world, std::int32_t shape, std::int32_t turns)
{
    World* w = worldOf(world);
    const auto s = w ? shapeCopy(*w, shape) : nullptr;
    if (!s)
        return lastErrorCode();
    const std::int32_t made = voxel_shape_create(world);
    if (made < 0)
        return made;
    auto to = std::make_shared<Shape>();
    turn(*s, turns & 3, *to);
    shapeChanged(*w, made, std::move(to));
    return made;
}

// =====================================================================================================================
// Light
// =====================================================================================================================

double voxel_get_sky_light(double world, double x, double y, double z)
{
    const World* w = worldOf(world);
    Ivec c;
    return w && cellOf(x, y, z, c) ? w->light(c.x, c.y, c.z) >> 4 : 0;
}

double voxel_get_block_light(double world, double x, double y, double z)
{
    const World* w = worldOf(world);
    Ivec c;
    return w && cellOf(x, y, z, c) ? w->light(c.x, c.y, c.z) & 15 : 0;
}

double voxel_get_brightness(double world, double x, double y, double z, double sky)
{
    const World* w = worldOf(world);
    Ivec c;
    if (!w || !cellOf(x, y, z, c))
        return 0;
    const u8 l = w->light(c.x, c.y, c.z);
    const double least = w->mesh().minLight, light = std::max(lightCurve(l >> 4) * std::min(1.0, std::max(0.0, sky)), lightCurve(l & 15));
    return least + (1 - least) * light;
}

// =====================================================================================================================
// Questions
// =====================================================================================================================

std::optional<gm_structs::VoxelHit> voxel_raycast(double world, double x, double y, double z, double dx, double dy, double dz, double distance, double mask)
{
    const World* w = worldOf(world);
    Ivec c;
    if (!w || !cellOf(x, y, z, c) || !finite({dx, dy, dz, distance}))
        return std::nullopt;
    if (dx == 0 && dy == 0 && dz == 0)
        return fail(InvalidArgument, "the ray has no direction"), std::nullopt;
    const Hit h = w->raycast(x, y, z, dx, dy, dz, std::min(distance, 100000.0), maskOf(mask));
    if (!h.hit)
        return std::nullopt;
    return hitOut(h);
}

std::optional<gm_structs::VoxelHit> voxel_sweep_box(double world, double x, double y, double z, double width, double length, double height, double dx, double dy, double dz, double mask)
{
    const World* w = worldOf(world);
    if (!w || !moverOk(x, y, z, width, length, height, dx, dy, dz, 10000))
        return std::nullopt;
    const Hit h = w->sweep(x, y, z, width, length, height, dx, dy, dz, maskOf(mask));
    if (!h.hit)
        return std::nullopt;
    return hitOut(h);
}

std::optional<gm_structs::VoxelMove> voxel_move_box(double world, double x, double y, double z, double width, double length, double height, double dx, double dy, double dz, double step_height, double mask)
{
    const World* w = worldOf(world);
    if (!w || !moverOk(x, y, z, width, length, height, dx, dy, dz, 256))
        return std::nullopt;
    const Move m = w->move(x, y, z, width, length, height, dx, dy, dz, step_height > 0 ? std::min(step_height, 16.0) : 0, maskOf(mask));
    gm_structs::VoxelMove o;
    o.x = m.x;
    o.y = m.y;
    o.z = m.z;
    o.blocked_x = m.hitX;
    o.blocked_y = m.hitY;
    o.blocked_z = m.hitZ;
    o.on_ground = m.ground;
    o.stepped = m.stepped;
    o.ground_type = m.groundType;
    return o;
}

bool voxel_box_free(double world, double x, double y, double z, double width, double length, double height, double mask)
{
    const World* w = worldOf(world);
    return w && moverOk(x, y, z, width, length, height, 0, 0, 0, 0) && w->isFree(x, y, z, width, length, height, maskOf(mask));
}

double voxel_flood(double world, double x, double y, double z, std::int32_t mode, double mask, double distance, double limit)
{
    const World* w = worldOf(world);
    Ivec c;
    if (!w || !cellOf(x, y, z, c))
        return 0;
    if (mode < 0 || mode > 2)
        return fail(InvalidArgument, "the mode is a VoxelFlood"), 0;
    if (!(distance >= 0) || !(limit >= 1))
        return fail(InvalidArgument, "the distance must be 0 or more and the limit 1 or more"), 0;
    return give(w->flood(c.x, c.y, c.z, static_cast<FloodMode>(mode), maskOf(mask), static_cast<int>(std::min(distance, 1e9)), static_cast<std::size_t>(std::min(limit, 16777216.0))));
}

bool voxel_flood_complete(double flood)
{
    const DataPtr d = dataOf(flood, DataKind::Cells);
    return d && d->complete;
}

double voxel_visible(double world, const std::vector<double>& matrix, double x, double y, double z, double distance, GMBuffer buffer, double offset)
{
    const World* w = worldOf(world);
    if (!w || !finite({x, y, z, distance}))
        return lastErrorCode();
    if (matrix.size() != 16)
        return fail(InvalidArgument, "the matrix has 16 numbers: matrix_multiply(view, projection)");
    std::vector<u32> slots;
    w->visible(matrix.data(), x, y, z, distance, slots);
    return recordsOut(slots, 1, buffer, offset);
}
