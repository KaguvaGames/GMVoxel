// Tests of the engine alone, without GameMaker: tests/run.sh builds and runs it.
//
// Light and meshes are compared with a second calculation that is slow and simple, and that shares no code with the engine:
// light by going over all cells until nothing changes, meshes by looking at every side of every block.
#include "vx_core.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <set>
#include <thread>
#include <tuple>
#if defined(__linux__)
#include <dlfcn.h>
#endif

using namespace gmvoxel;

static int gPassed = 0, gFailed = 0;
#define CHECK(x, ...)                                        \
    do                                                       \
    {                                                        \
        if (x)                                               \
            gPassed++;                                       \
        else if (gFailed++ < 40)                             \
        {                                                    \
            std::printf("FAILED line %d: %s  ", __LINE__, #x); \
            std::printf("" __VA_ARGS__);                     \
            std::printf("\n");                               \
        }                                                    \
    } while (0)

struct Random
{
    u64 s;
    u32 next()
    {
        s ^= s << 13;
        s ^= s >> 7;
        s ^= s << 17;
        return static_cast<u32>(s >> 16);
    }
    int range(int a, int b) { return a + static_cast<int>(next() % static_cast<u32>(b - a + 1)); }
    bool chance(int in) { return next() % static_cast<u32>(in) == 0; }
    double real() { return next() / 4294967296.0; }
};

// --- slow light ------------------------------------------------------------------------------------------------------

struct Slow
{
    const World& w;
    int x0, y0, z0, x1, y1, z1; // box around everything that is loaded
    std::vector<int> filter, glow, sky, block;
    std::vector<char> there;

    std::size_t at(int x, int y, int z) const { return std::size_t(x - x0) + std::size_t(y - y0) * std::size_t(x1 - x0 + 1) + std::size_t(z - z0) * std::size_t(x1 - x0 + 1) * std::size_t(y1 - y0 + 1); }
    bool in(int x, int y, int z) const { return x >= x0 && x <= x1 && y >= y0 && y <= y1 && z >= z0 && z <= z1; }

    explicit Slow(const World& world) : w(world)
    {
        x0 = y0 = z0 = 1 << 30;
        x1 = y1 = z1 = -(1 << 30);
        for (const Chunk* c : w.sorted())
        {
            x0 = std::min(x0, c->cx * w.dims.S); x1 = std::max(x1, c->cx * w.dims.S + w.dims.S - 1);
            y0 = std::min(y0, c->cy * w.dims.S); y1 = std::max(y1, c->cy * w.dims.S + w.dims.S - 1);
            z0 = std::min(z0, c->cz * w.dims.H); z1 = std::max(z1, c->cz * w.dims.H + w.dims.H - 1);
        }
        if (x1 < x0)
            return;
        const std::size_t n = at(x1, y1, z1) + 1;
        filter.resize(n);
        glow.resize(n);
        sky.assign(n, 0);
        block.assign(n, 0);
        there.resize(n);
        for (int z = z0; z <= z1; z++)
            for (int y = y0; y <= y1; y++)
                for (int x = x0; x <= x1; x++)
                {
                    const std::size_t i = at(x, y, z);
                    there[i] = w.chunkAt(x, y, z) != nullptr;
                    const TypeInfo t = w.types().get(w.get(x, y, z));
                    filter[i] = t.filter;
                    glow[i] = t.light;
                }
        const bool useSky = w.option(OptSkyLight) > 0;
        for (bool again = true; again;)
        {
            again = false;
            for (int z = z1; z >= z0; z--)
                for (int y = y0; y <= y1; y++)
                    for (int x = x0; x <= x1; x++)
                    {
                        const std::size_t i = at(x, y, z);
                        if (!there[i])
                            continue;
                        const int lost = std::max(1, filter[i]);
                        int s = 0, b = glow[i];
                        if (filter[i] < 15)
                            for (int k = 0; k < 6; k++)
                            {
                                const int nx = x + (k == 0) - (k == 1), ny = y + (k == 2) - (k == 3), nz = z + (k == 4) - (k == 5);
                                const bool has = in(nx, ny, nz) && there[at(nx, ny, nz)];
                                const int ls = has ? sky[at(nx, ny, nz)] : k == 4 && useSky ? 15 : 0, lb = has ? block[at(nx, ny, nz)] : 0;
                                s = std::max(s, k == 4 && ls == 15 && filter[i] == 0 ? 15 : ls - lost);
                                b = std::max(b, lb - lost);
                            }
                        if (s > sky[i] || b > block[i])
                        {
                            sky[i] = std::max(sky[i], s);
                            block[i] = std::max(block[i], b);
                            again = true;
                        }
                    }
        }
    }
    int skyAt(int x, int y, int z) const { return in(x, y, z) ? sky[at(x, y, z)] : 0; }
    int blockAt(int x, int y, int z) const { return in(x, y, z) ? block[at(x, y, z)] : 0; }
};

static bool sameLight(const World& w, const char* when)
{
    const Slow slow(w);
    if (slow.x1 < slow.x0)
        return true;
    int wrong = 0;
    for (int z = slow.z0; z <= slow.z1; z++)
        for (int y = slow.y0; y <= slow.y1; y++)
            for (int x = slow.x0; x <= slow.x1; x++)
            {
                if (!w.chunkAt(x, y, z))
                    continue;
                const int l = w.light(x, y, z), e = slow.skyAt(x, y, z) << 4 | slow.blockAt(x, y, z);
                if (l != e && wrong++ == 0)
                    std::printf("  light %s: %d %d %d is %d/%d, should be %d/%d\n", when, x, y, z, l >> 4, l & 15, e >> 4, e & 15);
            }
    CHECK(wrong == 0, "%d cells, %s", wrong, when);
    return wrong == 0;
}

// --- slow meshes -----------------------------------------------------------------------------------------------------

static const char* const kAll = "x y z nx ny nz u v tile type face ao sky block light shade r extra lod look";
struct V { float x, y, z, nx, ny, nz, u, v, tile, type, face, ao, sky, block, light, shade, r, extra, lod, look; };

struct Unit // one side of one block
{
    int x, y, z, side, type;
    bool operator<(const Unit& o) const { return std::tie(x, y, z, side, type) < std::tie(o.x, o.y, o.z, o.side, o.type); }
    bool operator==(const Unit& o) const { return !(*this < o) && !(o < *this); }
};
struct Look
{
    int layer = 0, tile = 0;
    int ao[4], sky[4], block[4]; // low p low q, high p, high q, both
    double drop = 0;
    bool operator==(const Look& o) const { return layer == o.layer && tile == o.tile && !std::memcmp(ao, o.ao, sizeof ao) && !std::memcmp(sky, o.sky, sizeof sky) && !std::memcmp(block, o.block, sizeof block) && drop == o.drop; }
};
using Faces = std::map<Unit, Look>;

static bool isSolid(const World& w, int x, int y, int z) // hides what is beside it
{
    if (!w.chunkAt(x, y, z))
        return false;
    const TypeInfo t = w.types().get(w.get(x, y, z));
    return t.render == RenderOpaque && t.shape == 0 && t.drop == 0;
}

static Faces slowFaces(const World& w, const Chunk* c)
{
    Faces all;
    const Dims& d = w.dims;
    const int ox = c->cx * d.S, oy = c->cy * d.S, oz = c->cz * d.H;
    const MeshOptions& o = w.mesh();
    const auto chunkOpen = [&](int x, int y, int z) { // only for places without a chunk
        const int dx = (x >> d.sb) - c->cx, dy = (y >> d.sb) - c->cy, dz = (z >> d.hb) - c->cz;
        if (dz > 0) // the sky, unless it is the edge for the chunk above, which must look the same from there
            return (!dx && !dy) || o.openSides || w.chunk(c->cx + dx, c->cy + dy, c->cz) || !w.chunk(c->cx, c->cy, c->cz + 1);
        return dx || dy ? o.openSides : o.openBottom;
    };
    const auto solid = [&](int x, int y, int z) { return w.chunkAt(x, y, z) ? isSolid(w, x, y, z) : !chunkOpen(x, y, z); };
    const auto dark = [&](int x, int y, int z) {
        if (!w.chunkAt(x, y, z))
            return false;
        const TypeInfo t = w.types().get(w.get(x, y, z));
        return t.render != RenderNone && t.ao && t.shape == 0;
    };
    const auto light = [&](int x, int y, int z) -> int {
        if (w.chunkAt(x, y, z))
            return w.light(x, y, z);
        const int dz = (z >> d.hb) - c->cz;
        return chunkOpen(x, y, z) && dz >= 0 && o.sky ? 0xF0 : 0;
    };
    for (int z = oz; z < oz + d.H; z++)
        for (int y = oy; y < oy + d.S; y++)
            for (int x = ox; x < ox + d.S; x++)
            {
                const int id = w.get(x, y, z);
                const TypeInfo t = w.types().get(static_cast<u32>(id));
                if (t.render == RenderNone || t.shape)
                    continue;
                for (int side = 0; side < 6; side++)
                {
                    const int f[3] = {x + kDx[side], y + kDy[side], z + kDz[side]};
                    const int other = w.get(f[0], f[1], f[2]);
                    const bool mine = t.render == RenderOpaque && t.drop == 0;
                    const bool lowered = t.drop > 0 && w.get(x, y, z + 1) != id;
                    const bool same = w.chunkAt(f[0], f[1], f[2]) && other == id;
                    bool seen = !solid(f[0], f[1], f[2]);
                    if (w.chunkAt(f[0], f[1], f[2]) && seen)
                    {
                        const TypeInfo n = w.types().get(static_cast<u32>(other));
                        if (n.shape && n.render == RenderOpaque)
                        {
                            const Shape* s = w.types().shapeOf(static_cast<u32>(other));
                            seen = !(s->covers >> (side ^ 1) & 1);
                        }
                    }
                    if (!mine && same && t.cullSame)
                        seen = false;
                    if (side == kTop && lowered)
                        seen = true;
                    if (!seen)
                        continue;
                    Look k;
                    k.layer = t.render - 1;
                    k.tile = t.tile[static_cast<std::size_t>(side)];
                    k.drop = lowered && side != kBottom ? t.drop / 16.0 : 0;
                    int from[3] = {f[0], f[1], f[2]};
                    if (solid(f[0], f[1], f[2])) // a lowered top under a solid block
                    {
                        from[0] = x;
                        from[1] = y;
                        from[2] = z;
                    }
                    const int axis = side / 2, p = axis == 0 ? 1 : 0, q = axis == 2 ? 1 : 2;
                    for (int corner = 0; corner < 4; corner++)
                    {
                        int a[3] = {from[0], from[1], from[2]}, b[3] = {from[0], from[1], from[2]}, e[3] = {from[0], from[1], from[2]};
                        a[p] += corner & 1 ? 1 : -1;
                        b[q] += corner & 2 ? 1 : -1;
                        e[p] = a[p];
                        e[q] = b[q];
                        const int da = dark(a[0], a[1], a[2]), db = dark(b[0], b[1], b[2]), de = dark(e[0], e[1], e[2]);
                        k.ao[corner] = t.render == RenderTransparent || o.ao <= 0 ? 3 : da && db ? 0 : 3 - da - db - de;
                        const int own = light(from[0], from[1], from[2]);
                        const bool sa = solid(a[0], a[1], a[2]), sb = solid(b[0], b[1], b[2]), se = solid(e[0], e[1], e[2]) || (sa && sb);
                        const int l[4] = {own, sa ? own : light(a[0], a[1], a[2]), sb ? own : light(b[0], b[1], b[2]), se ? own : light(e[0], e[1], e[2])};
                        k.sky[corner] = k.block[corner] = 0;
                        for (const int v : l)
                        {
                            k.sky[corner] += o.smooth ? v >> 4 : own >> 4;
                            k.block[corner] += o.smooth ? v & 15 : own & 15;
                        }
                        if (!o.lighting)
                        {
                            k.sky[corner] = 60;
                            k.block[corner] = 0;
                        }
                    }
                    all.emplace(Unit{x - ox, y - oy, z - oz, side, id}, k);
                }
            }
    return all;
}

// Takes a mesh apart again. Also checks the order of the corners, normals, u and v
static Faces takeApart(const World& w, const Data& m, int& quads, bool rightHanded)
{
    Faces all;
    const V* v = reinterpret_cast<const V*>(m.bytes.data());
    std::size_t at = 0;
    quads = 0;
    for (int layer = 0; layer < kLayers; layer++)
        for (u32 i = 0; i < m.counts[layer]; i += 6, at += 6)
        {
            const V* t = v + at;
            if (w.types().get(static_cast<u32>(t->type)).shape)
                continue;
            quads++;
            V c[4]; // by u and v: left top, right top, right bottom, left bottom
            int n = 0;
            for (int k = 0; k < 6; k++)
            {
                bool known = false;
                for (int j = 0; j < n; j++)
                    known = known || (c[j].x == t[k].x && c[j].y == t[k].y && c[j].z == t[k].z);
                if (!known && n < 4)
                    c[n++] = t[k];
                else if (!known)
                    n = 5;
            }
            CHECK(n == 4, "%d corners", n);
            if (n != 4)
                return all;
            for (int tri = 0; tri < 2; tri++)
            {
                const V &a = t[tri * 3], &b = t[tri * 3 + 1], &e = t[tri * 3 + 2];
                const float ax = b.x - a.x, ay = b.y - a.y, az = b.z - a.z, bx = e.x - a.x, by = e.y - a.y, bz = e.z - a.z;
                const float dot = (ay * bz - az * by) * a.nx + (az * bx - ax * bz) * a.ny + (ax * by - ay * bx) * a.nz;
                CHECK(rightHanded ? dot < 0 : dot > 0, "the corners go round the wrong way, side %g", double(a.face));
            }
            const int side = static_cast<int>(t->face), axis = side / 2, pa = axis == 0 ? 1 : 0, qa = axis == 2 ? 1 : 2;
            CHECK(t->nx == kDx[side] && t->ny == kDy[side] && t->nz == kDz[side]);
            float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f}, mu = 1e9f, mv = 1e9f, Mu = -1e9f, Mv = -1e9f;
            for (const V& k : c)
            {
                const float p[3] = {k.x, k.y, k.z};
                for (int a = 0; a < 3; a++)
                {
                    lo[a] = std::min(lo[a], p[a]);
                    hi[a] = std::max(hi[a], p[a]);
                }
                mu = std::min(mu, k.u);
                Mu = std::max(Mu, k.u);
                mv = std::min(mv, k.v);
                Mv = std::max(Mv, k.v);
            }
            const double top = axis == 2 ? lo[2] : hi[2], drop = side == kBottom ? 0 : std::ceil(top) - top;
            if (axis != 2)
            {
                hi[2] = std::ceil(hi[2]);
                CHECK(mu == 0 && double(mv) == drop && Mu == hi[pa] - lo[pa] && Mv == hi[2] - lo[2], "u %g %g v %g %g", double(mu), double(Mu), double(mv), double(Mv));
                for (const V& k : c)
                    CHECK(k.v == hi[2] - k.z, "a side's picture stands on its head");
            }
            else
                CHECK(mu == 0 && mv == 0 && Mu == hi[0] - lo[0] && Mv == hi[1] - lo[1]);
            Look k;
            k.layer = layer;
            k.tile = static_cast<int>(t->tile);
            k.drop = drop;
            for (int corner = 0; corner < 4; corner++)
                for (const V& e : c)
                {
                    const float p[3] = {e.x, e.y, e.z};
                    const bool hp = p[pa] == hi[pa], hq = qa == 2 ? p[2] > lo[2] : p[qa] == hi[qa];
                    if (hp == ((corner & 1) != 0) && hq == ((corner & 2) != 0))
                    {
                        k.ao[corner] = static_cast<int>(std::lround(e.ao * 3));
                        k.sky[corner] = static_cast<int>(std::lround(e.sky * 60));
                        k.block[corner] = static_cast<int>(std::lround(e.block * 60));
                        CHECK(std::lround(e.look) == k.ao[corner] + side * 4);
                        CHECK(std::lround(e.light * 60) == std::max(k.sky[corner], k.block[corner]));
                    }
                }
            const int np = static_cast<int>(hi[pa] - lo[pa]), nq = static_cast<int>(hi[qa] - lo[qa]);
            for (int b = 0; b < nq; b++)
                for (int a = 0; a < np; a++)
                {
                    int cell[3];
                    cell[axis] = static_cast<int>(std::ceil(axis == 2 && side == kTop ? hi[2] : lo[axis])) - (side & 1 ? 0 : 1);
                    cell[pa] = static_cast<int>(lo[pa]) + a;
                    cell[qa] = static_cast<int>(lo[qa]) + b;
                    const bool fresh = all.emplace(Unit{cell[0], cell[1], cell[2], side, static_cast<int>(t->type)}, k).second;
                    CHECK(fresh, "two faces in the same place");
                }
        }
    return all;
}

static int gQuads = 0;
static bool sameMesh(World& w, Chunk* c, const Data* mesh, const char* when)
{
    const Faces want = slowFaces(w, c);
    int quads = 0;
    const Faces got = mesh ? takeApart(w, *mesh, quads, w.mesh().rightHanded) : Faces();
    gQuads += quads;
    if (want == got)
    {
        gPassed++;
        return true;
    }
    for (const auto& i : want)
    {
        const auto j = got.find(i.first);
        if (j == got.end() || !(j->second == i.second))
        {
            const Look &a = i.second, b = j == got.end() ? Look() : j->second;
            std::printf("  %s chunk %d %d %d: block %d at %d %d %d side %d %s\n", when, c->cx, c->cy, c->cz, i.first.type, i.first.x, i.first.y, i.first.z, i.first.side, j == got.end() ? "has no face" : "looks different");
            if (j != got.end())
                for (int k = 0; k < 4; k++)
                    std::printf("    corner %d: ao %d/%d sky %d/%d block %d/%d drop %g/%g\n", k, b.ao[k], a.ao[k], b.sky[k], a.sky[k], b.block[k], a.block[k], b.drop, a.drop);
            break;
        }
    }
    CHECK(want == got, "%s: %zu faces, should be %zu", when, got.size(), want.size());
    return false;
}

// --- worlds ----------------------------------------------------------------------------------------------------------

enum { Air, Stone, Dirt, Grass, Glass, Water, Leaves, Lamp, Torch, Slab, Stairs, Plant, Ice, kKinds };

static std::shared_ptr<Shape> boxShape(std::vector<Box> boxes)
{
    auto s = std::make_shared<Shape>();
    for (const Box& b : boxes)
    {
        const float x0 = float(b.x0), y0 = float(b.y0), z0 = float(b.z0), x1 = float(b.x1), y1 = float(b.y1), z1 = float(b.z1);
        const auto quad = [&](int side, std::array<std::array<float, 3>, 4> p) {
            ShapeQuad q;
            for (std::size_t i = 0; i < 4; i++)
            {
                q.x[i] = p[i][0];
                q.y[i] = p[i][1];
                q.z[i] = p[i][2];
                q.u[i] = i == 1 || i == 2;
                q.v[i] = i >= 2;
            }
            q.slot = side;
            const float edge[6] = {x1, x0, y1, y0, z1, z0};
            q.cull = edge[side] == (side & 1 ? 0.f : 1.f) ? side : -1;
            s->quads.push_back(q);
        };
        quad(0, {{{x1, y1, z1}, {x1, y0, z1}, {x1, y0, z0}, {x1, y1, z0}}});
        quad(1, {{{x0, y0, z1}, {x0, y1, z1}, {x0, y1, z0}, {x0, y0, z0}}});
        quad(2, {{{x0, y1, z1}, {x1, y1, z1}, {x1, y1, z0}, {x0, y1, z0}}});
        quad(3, {{{x1, y0, z1}, {x0, y0, z1}, {x0, y0, z0}, {x1, y0, z0}}});
        quad(4, {{{x0, y0, z1}, {x1, y0, z1}, {x1, y1, z1}, {x0, y1, z1}}});
        quad(5, {{{x1, y0, z0}, {x0, y0, z0}, {x0, y1, z0}, {x1, y1, z0}}});
        s->boxes.push_back(b);
    }
    finishShape(*s);
    return s;
}

static void setTypes(World& w)
{
    Types& t = w.changeTypes();
    t.shapes.resize(1);
    t.shapes.push_back(boxShape({{0, 0, 0, 1, 1, 0.5}}));
    t.shapes.push_back(boxShape({{0, 0, 0, 1, 1, 0.5}, {0.5, 0, 0.5, 1, 1, 1}}));
    auto plant = std::make_shared<Shape>();
    plant->quads.push_back({{0, 1, 1, 0}, {0, 1, 1, 0}, {1, 1, 0, 0}, {0, 1, 1, 0}, {0, 0, 1, 1}, 0, -1});
    finishShape(*plant);
    t.shapes.push_back(plant);
    const auto set = [&t](u32 id, u8 render, int filter, int light, int shape = 0, int drop = 0) {
        TypeInfo k = defaultType(id);
        k.render = render;
        k.filter = static_cast<u8>(filter);
        k.light = static_cast<u8>(light);
        k.shape = shape;
        k.drop = static_cast<u8>(drop);
        for (std::size_t i = 0; i < 6; i++)
            k.tile[i] = static_cast<u16>(id * 10 + i);
        t.set(id, k);
    };
    set(Stone, RenderOpaque, 15, 0);
    set(Dirt, RenderOpaque, 15, 0);
    set(Grass, RenderOpaque, 15, 0);
    set(Glass, RenderCutout, 0, 0);
    set(Water, RenderTransparent, 2, 0, 0, 2);
    set(Leaves, RenderCutout, 1, 0);
    set(Lamp, RenderOpaque, 15, 15);
    set(Torch, RenderCutout, 0, 13, 3);
    set(Slab, RenderOpaque, 15, 0, 1);
    set(Stairs, RenderOpaque, 3, 0, 2);
    set(Plant, RenderCutout, 0, 0, 3);
    set(Ice, RenderTransparent, 4, 3);
    TypeInfo leaves = t.get(Leaves);
    leaves.cullSame = false;
    t.set(Leaves, leaves);
    TypeInfo water = t.get(Water);
    water.ao = false;
    water.mask = 2;
    t.set(Water, water);
}

// Hills with caves, water and lamps
static void land(World& w, int cx, int cy, int cz, Random& r)
{
    const Dims& d = w.dims;
    std::vector<u16> v(d.cells, Air);
    for (int y = 0; y < d.S; y++)
        for (int x = 0; x < d.S; x++)
        {
            const double gx = cx * d.S + x, gy = cy * d.S + y;
            const int height = static_cast<int>(6 + 4 * std::sin(gx * 0.21) + 3 * std::cos(gy * 0.17 + gx * 0.05));
            for (int z = 0; z < d.H; z++)
            {
                const int gz = cz * d.H + z;
                u16 id = gz < height - 3 ? Stone : gz < height ? Dirt : gz == height ? Grass : gz < 5 ? Water : Air;
                if (gz < height && std::sin(gx * 0.5) + std::sin(gy * 0.45) + std::sin(gz * 0.6) > 1.3)
                    id = Air;
                if (r.chance(90))
                    id = static_cast<u16>(r.range(Air, kKinds - 1));
                v[d.at(x, y, z)] = id;
            }
        }
    w.putChunk(w.need(cx, cy, cz), std::move(v));
}

static void checkAll(World& w, const char* when)
{
    sameLight(w, when);
    CHECK(w.escaped == 0, "%s: light left the job %d times", when, w.escaped);
    for (Chunk* c : w.sorted())
    {
        const DataPtr m = w.meshNow(c, 0);
        if (!sameMesh(w, c, m && !m->bytes.empty() ? m.get() : nullptr, when))
            return;
    }
}

// What the game has on the screen, from the mesh events
struct Screen
{
    struct Shown { u64 mesh; int cx, cy, cz, lod; };
    std::mutex m;
    std::map<u32, Shown> slot;
    int events = 0;
    MeshSink sink()
    {
        return [this](const MeshEvent& e) {
            const std::lock_guard<std::mutex> lock(m);
            events++;
            const auto i = slot.find(e.slot);
            if (i != slot.end())
                removeData(i->second.mesh);
            if (e.mesh)
                slot[e.slot] = {e.mesh, e.cx, e.cy, e.cz, e.lod};
            else
                slot.erase(e.slot);
        };
    }
    ~Screen()
    {
        for (const auto& i : slot)
            removeData(i.second.mesh);
    }
    // everything on the screen is what would be made now
    void check(World& w, const char* when)
    {
        std::set<u32> seen;
        int wrong = 0;
        for (Chunk* c : w.sorted())
        {
            const auto i = slot.find(c->slot);
            const DataPtr now = w.meshNow(c, c->lod);
            const bool some = now && !now->bytes.empty();
            if (some != (i != slot.end()))
            {
                if (wrong++ == 0)
                    std::printf("  %s: chunk %d %d %d %s\n", when, c->cx, c->cy, c->cz, some ? "is missing" : "should be gone");
                continue;
            }
            if (!some)
                continue;
            seen.insert(c->slot);
            const DataPtr shown = findData(i->second.mesh);
            if (!shown || shown->bytes != now->bytes || i->second.cx != c->cx || i->second.cy != c->cy || i->second.cz != c->cz)
                if (wrong++ == 0)
                    std::printf("  %s: chunk %d %d %d is out of date\n", when, c->cx, c->cy, c->cz);
        }
        CHECK(wrong == 0 && seen.size() == slot.size(), "%s: %d wrong, %zu shown of %zu", when, wrong, slot.size(), seen.size());
    }
};

// --- tests -----------------------------------------------------------------------------------------------------------

static void testLightAndMesh(int size, int height, u64 seed)
{
    Random r{seed};
    World w(size, height);
    setTypes(w);
    CHECK(w.setLayout(kAll), "%s", lastError().c_str());
    const int top = std::max(0, 15 / height);
    for (int cz = top; cz >= -1; cz--)
        for (int cy = 0; cy < 3; cy++)
            for (int cx = 0; cx < 3; cx++)
                if (!r.chance(12))
                    land(w, cx - 1, cy - 1, cz, r);
    CHECK(w.finish(-1));
    char name[64];
    std::snprintf(name, sizeof name, "new %d x %d", size, height);
    checkAll(w, name);
    for (int pass = 0; pass < 6; pass++)
    {
        std::snprintf(name, sizeof name, "%d x %d, change %d", size, height, pass);
        w.setOption(OptGreedy, pass & 1);
        w.setOption(OptSmoothLight, pass != 3);
        w.setOption(OptAo, pass == 4 ? 0 : 1);
        w.setOption(OptOpenSides, pass == 2);
        w.setOption(OptOpenBottom, pass == 2 || pass == 3);
        w.setOption(OptRightHanded, pass == 5);
        for (int i = 0; i < 30; i++)
            w.set(r.range(-size, size * 2 - 1), r.range(-size, size * 2 - 1), r.range(-height, (top + 1) * height - 1), static_cast<u16>(r.range(0, kKinds - 1)));
        if (pass == 1)
            w.fill({-3, -3, -3}, {5, 5, 9}, Air);
        if (pass == 2)
            w.fill({-size, -size, 0}, {size - 1, size - 1, height - 1}, Stone);
        if (pass == 3)
            w.remove(0, 0, 0);
        if (pass == 4)
            land(w, 0, 0, 0, r);
        CHECK(w.finish(-1));
        checkAll(w, name);
    }
    w.setOption(OptSkyLight, 0);
    w.finish(-1);
    checkAll(w, "no sky");
    w.setOption(OptLighting, 0);
    w.finish(-1);
    for (Chunk* c : w.sorted())
        sameMesh(w, c, w.meshNow(c, 0)->bytes.empty() ? nullptr : w.meshNow(c, 0).get(), "no lighting");
}

// Edits, new chunks and removed chunks while jobs run
static void testLive(int size, int height, u64 seed, int frames)
{
    Random r{seed};
    Screen screen;
    auto holder = std::make_unique<World>(size, height);
    World& w = *holder;
    w.id = 1;
    setTypes(w);
    w.setLayout(kAll);
    w.setOption(OptGreedy, 1);
    w.setOption(OptFrameBudget, 0.5);
    w.onMesh(screen.sink());
    for (int f = 0; f < frames; f++)
    {
        const int cx = r.range(-2, 2), cy = r.range(-2, 2), cz = r.range(-1, 1);
        switch (r.range(0, 9))
        {
        case 0: case 1: case 2: land(w, cx, cy, cz, r); break;
        case 3: // the chunks around a removed one keep their meshes, so those stages need a remesh before the look at them
            if (f / 40 % 2) w.remove(cx, cy, cz);
            break;
        case 4: w.fill({cx * size, cy * size, cz * height}, {cx * size + r.range(0, size * 2), cy * size + 5, cz * height + r.range(0, height)}, static_cast<u16>(r.range(0, kKinds - 1))); break;
        case 5: if (r.chance(10)) w.setOption(OptLod1, r.chance(2) ? size * 1.5 : 0); break;
        case 6: if (r.chance(30)) { w.changeTypes(); w.relightAll(); } break;
        default:
            for (int i = 0; i < 3; i++)
                w.set(r.range(-2 * size, 3 * size - 1), r.range(-2 * size, 3 * size - 1), r.range(-height, 2 * height - 1), static_cast<u16>(r.range(0, kKinds - 1)));
        }
        w.update(r.range(-size, size), r.range(-size, size), 5);
        if (r.chance(3))
            std::this_thread::sleep_for(std::chrono::microseconds(r.range(0, 1500)));
        if (f % 40 == 39)
        {
            if (f / 40 % 2)
                w.remeshAll();
            CHECK(w.finish(-1));
            CHECK(w.waiting() == 0, "%zu wait", w.waiting());
            const std::lock_guard<std::mutex> lock(screen.m);
            screen.check(w, "live");
            sameLight(w, "live");
            CHECK(w.escaped == 0, "light left the job %d times", w.escaped);
        }
    }
    w.stop();
    holder.reset();
}

// A mountain two chunks higher than the land beside it: its sides are there, whatever came first
static void testSteep()
{
    std::string first;
    for (int order = 0; order < 2; order++)
    {
        World w(16, 16);
        setTypes(w);
        w.setLayout(kAll);
        const auto high = [&] { w.fill({0, 0, 0}, {15, 15, 40}, Stone); w.fill({12, 4, 20}, {15, 7, 23}, Air); };
        const auto low = [&] { w.fill({16, 0, 0}, {31, 15, 5}, Dirt); };
        if (order)
            low();
        high();
        if (!order)
            low();
        w.finish(-1);
        CHECK(w.chunk(1, 0, 2) && w.chunk(1, 0, 1) && !w.chunk(-1, 0, 1) && w.count() == 6, "%zu chunks", w.count());
        CHECK(w.light(15, 5, 20) >> 4 == 14 && w.light(12, 5, 20) >> 4 == 11, "light comes in from the side: %d", w.light(15, 5, 20) >> 4);
        checkAll(w, "steep");
        std::string sum;
        for (Chunk* c : w.sorted())
            if (const DataPtr m = w.meshNow(c, 0))
                sum += std::to_string(hash64(m->bytes.data(), m->bytes.size())) + " ";
        CHECK(first.empty() || first == sum, "the order of loading shows");
        first = sum;
        w.remove(1, 0, 0);
        w.remove(1, 0, 1);
        w.remove(1, 0, 2);
        CHECK(w.count() == 3);
        w.set(20, 3, 1, Stone);
        CHECK(w.count() == 6, "%zu chunks", w.count());
    }
}

// A change must be on the screen in the next frame or two
static void testQuick()
{
    Screen screen;
    World w(16, 16);
    setTypes(w);
    Random r{77};
    w.onMesh(screen.sink());
    for (int cy = -3; cy <= 3; cy++)
        for (int cx = -3; cx <= 3; cx++)
            for (int cz = 2; cz >= -1; cz--)
                land(w, cx, cy, cz, r);
    w.finish(-1);
    int worst = 0;
    for (int k = 0; k < 50; k++)
    {
        w.set(r.range(-20, 20), r.range(-20, 20), r.range(0, 12), static_cast<u16>(r.range(0, kKinds - 1)));
        int frames = 0;
        while (w.update(0, 0, 10) > 0 && frames < 100)
        {
            frames++;
            std::this_thread::sleep_for(std::chrono::milliseconds(16));
        }
        worst = std::max(worst, frames);
    }
    std::printf("  a change is done after at most %d frames\n", worst);
#if defined(__has_feature)
    const int most = __has_feature(thread_sanitizer) || __has_feature(address_sanitizer) ? 20 : 3; // the sanitizers make it many times slower
#else
    const int most = 3;
#endif
    CHECK(worst <= most, "%d frames", worst);
    screen.check(w, "quick");
}

// From a place that no chunk covers, one never looks at the back of a face: there are no holes between levels of detail
static void testLod(int size, int height, u64 seed)
{
    Random r{seed};
    World w(size, height);
    setTypes(w);
    Types& t = w.changeTypes(); // no shapes and no lowered tops: those aren't drawn from afar, or not as high
    for (u32 id : {Torch, Slab, Stairs, Plant})
    {
        TypeInfo k = t.get(id);
        k.shape = 0;
        k.render = RenderOpaque;
        t.set(id, k);
    }
    for (u32 id : {Glass, Water, Leaves, Ice})
    {
        TypeInfo k = defaultType(id);
        t.set(id, k);
    }
    w.setLayout(kAll);
    w.setOption(OptGreedy, 1);
    w.setOption(OptOpenSides, 1);
    w.setOption(OptOpenBottom, 1);
    for (int cz = 1; cz >= 0; cz--)
        for (int cy = 0; cy < 3; cy++)
            for (int cx = 0; cx < 3; cx++)
                land(w, cx, cy, cz, r);
    w.finish(-1);
    const int X = 3 * size, Z = 2 * height;
    std::vector<char> solid(static_cast<std::size_t>(X * X * Z));
    std::vector<u8> front(static_cast<std::size_t>(X * X * Z)); // faces of the cell, by side
    const auto at = [&](int x, int y, int z) { return static_cast<std::size_t>(x + X * (y + X * z)); };
    const auto in = [&](int x, int y, int z) { return x >= 0 && x < X && y >= 0 && y < X && z >= 0 && z < Z; };
    for (Chunk* c : w.sorted())
    {
        const int lod = std::min(r.range(0, 3), size == 8 ? 2 : 3), k = 1 << lod;
        for (int z = 0; z < height; z++)
            for (int y = 0; y < size; y++)
                for (int x = 0; x < size; x++)
                {
                    bool any = false;
                    for (int i = 0; i < k * k * k && !any; i++)
                        any = w.get(c->cx * size + (x / k) * k + i % k, c->cy * size + (y / k) * k + i / k % k, c->cz * height + (z / k) * k + i / k / k) != Air;
                    solid[at(c->cx * size + x, c->cy * size + y, c->cz * height + z)] = any;
                }
        const DataPtr m = w.meshNow(c, lod);
        CHECK(m->lod == lod);
        const V* v = reinterpret_cast<const V*>(m->bytes.data());
        for (std::size_t q = 0; q + 6 <= m->bytes.size() / sizeof(V); q += 6)
        {
            float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f};
            for (int i = 0; i < 6; i++)
            {
                const float p[3] = {v[q + std::size_t(i)].x, v[q + std::size_t(i)].y, v[q + std::size_t(i)].z};
                for (int a = 0; a < 3; a++)
                {
                    lo[a] = std::min(lo[a], p[a]);
                    hi[a] = std::max(hi[a], p[a]);
                }
            }
            const int side = static_cast<int>(v[q].face);
            (side & 1 ? hi[side / 2] : lo[side / 2]) += side & 1 ? 1.f : -1.f;
            for (int z = int(lo[2]); z < int(hi[2]); z++)
                for (int y = int(lo[1]); y < int(hi[1]); y++)
                    for (int x = int(lo[0]); x < int(hi[0]); x++)
                        front[at(c->cx * size + x, c->cy * size + y, c->cz * height + z)] |= static_cast<u8>(1 << side);
        }
    }
    int holes = 0;
    for (int z = 0; z < Z; z++)
        for (int y = 0; y < X; y++)
            for (int x = 0; x < X; x++)
            {
                if (solid[at(x, y, z)])
                    continue;
                for (int d = 0; d < 6; d++)
                    for (int a = x, b = y, e = z;;)
                    {
                        const int na = a + kDx[d], nb = b + kDy[d], ne = e + kDz[d];
                        if (in(na, nb, ne) && front[at(na, nb, ne)] >> (d ^ 1) & 1)
                            break; // its front
                        if (front[at(a, b, e)] >> d & 1)
                        {
                            holes++;
                            break;
                        }
                        if (!in(na, nb, ne))
                            break;
                        a = na;
                        b = nb;
                        e = ne;
                    }
            }
    CHECK(holes == 0, "%d holes", holes);
}

static void testRecords()
{
    Random r{5};
    World w(16, 32);
    setTypes(w);
    w.setLayout(kAll);
    for (int i = 0; i < 4; i++)
        land(w, i & 1, i >> 1, 0, r);
    w.finish(-1);
    const auto all = [&w] {
        std::vector<u16> v;
        for (int z = -40; z < 70; z++)
            for (int y = -20; y < 40; y++)
                for (int x = -20; x < 40; x++)
                    v.push_back(w.get(x, y, z));
        return v;
    };
    for (int round = 0; round < 10; round++)
    {
        const std::vector<u16> before = all();
        CHECK(w.recordBegin());
        CHECK(!w.recordBegin());
        for (int i = 0; i < 50; i++)
            w.set(r.range(-18, 38), r.range(-18, 38), r.range(-38, 68), static_cast<u16>(r.range(0, kKinds - 1)));
        w.update(0, 0, 0); // a job reads the arrays meanwhile
        w.fill({0, 0, 0}, {r.range(0, 31), r.range(0, 31), r.range(0, 40)}, static_cast<u16>(round));
        const DataPtr d = w.recordEnd();
        const std::vector<u16> after = all();
        std::size_t different = 0;
        for (std::size_t i = 0; i < before.size(); i++)
            different += before[i] != after[i];
        CHECK(d->changes.count == different, "%zu recorded, %zu changed", d->changes.count, different);
        CHECK(w.apply(d->changes, true) == different);
        CHECK(all() == before);
        std::vector<u8> bytes;
        packChanges(d->changes, bytes);
        Changes back;
        CHECK(unpackChanges(bytes.data(), bytes.size(), back), "%s", lastError().c_str());
        CHECK(back.count == different && w.apply(back, false) == different);
        CHECK(all() == after);
        CHECK(w.apply(back, false) == 0);
    }
    w.finish(-1);
    checkAll(w, "after undo");
}

static void testPack()
{
    Random r{9};
    for (int kinds : {1, 2, 3, 4, 5, 16, 17, 256, 257, 5000})
    {
        World a(16, 64);
        const int S = 16;
        for (int cz = -1; cz <= 1; cz++)
        {
            std::vector<u16> v(a.dims.cells);
            for (u16& i : v)
                i = static_cast<u16>(r.range(0, kinds - 1) * (kinds > 300 ? 13 : 1));
            a.putChunk(a.need(cz * 1000, -cz * 77777, cz), std::move(v));
        }
        std::vector<u8> bytes;
        const Chunk* c = a.chunk(0, 0, 0);
        CHECK(c != nullptr);
        packChunk(a.dims, 0, 0, 0, c->blocks.get(), c->uniform, bytes);
        PackedChunk p;
        bytes.push_back(1);
        CHECK(unpackChunk(a.dims, bytes.data(), bytes.size(), p) == bytes.size() - 1, "%s", lastError().c_str());
        bool same = true;
        for (u32 i = 0; i < a.dims.cells; i++)
            same = same && (p.uniform ? p.id : p.v[i]) == c->get(i);
        CHECK(same, "%d kinds", kinds);
        PackedChunk q;
        CHECK(!unpackChunk(Dims(32, 64), bytes.data(), bytes.size(), q));

        bool done = false;
        DataPtr saved;
        std::mutex m;
        CHECK(savePacked(a, [&](DataPtr d) {
            const std::lock_guard<std::mutex> lock(m);
            saved = std::move(d);
            done = true;
        }));
        a.set(0, 0, 0, 99); // must not be in it
        localFrame(1000);
        savesWait(&a);
        CHECK(done && saved);
        World b(16, 64);
        std::size_t count = 0;
        CHECK(unpackWorld(b.dims, saved->bytes.data(), saved->bytes.size(), [&b](PackedChunk&& k) {
            Chunk* to = b.need(k.cx, k.cy, k.cz);
            if (k.uniform)
                b.fillChunk(to, k.id);
            else
                b.putChunk(to, std::move(k.v));
        }, count), "%s", lastError().c_str());
        CHECK(count == 3 && b.count() == 3);
        a.set(0, 0, 0, p.uniform ? p.id : p.v[0]);
        same = true;
        for (const Chunk* k : a.sorted())
            for (u32 i = 0; i < a.dims.cells; i++)
                same = same && b.chunk(k->cx, k->cy, k->cz)->get(i) == k->get(i);
        CHECK(same);
        (void)S;

        // damaged data: an error, never a crash. The sanitizers watch
        for (int k = 0; k < 300; k++)
        {
            std::vector<u8> bad = saved->bytes;
            if (k % 3 == 0)
                bad.resize(static_cast<std::size_t>(r.range(0, static_cast<int>(bad.size()) - 1)));
            else
                for (int j = r.range(1, 4); j; j--)
                    bad[static_cast<std::size_t>(r.range(0, k % 3 == 1 ? std::min<int>(80, static_cast<int>(bad.size()) - 1) : static_cast<int>(bad.size()) - 1))] ^= static_cast<u8>(1 << r.range(0, 7));
            unpackWorld(b.dims, bad.data(), bad.size(), [](PackedChunk&&) {}, count);
        }
    }
    Clip c;
    c.w = 5;
    c.h = 4;
    c.d = 3;
    for (int i = 0; i < 60; i++)
        c.v.push_back(static_cast<u16>(i % 7));
    std::vector<u8> bytes;
    packClip(c, bytes);
    Clip e;
    CHECK(unpackClip(bytes.data(), bytes.size(), e) && e.v == c.v && e.w == 5 && e.h == 4 && e.d == 3);
    for (int k = 0; k < 3000; k++)
    {
        std::vector<u8> bad = bytes;
        bad[static_cast<std::size_t>(r.range(0, static_cast<int>(bad.size()) - 1))] = static_cast<u8>(r.next());
        Clip f;
        unpackClip(bad.data(), bad.size(), f);
        std::vector<u8> noise(static_cast<std::size_t>(r.range(0, 60)));
        for (u8& b : noise)
            b = static_cast<u8>(r.next());
        Changes g;
        unpackChanges(noise.data(), noise.size(), g);
    }
}

static void testQueries()
{
    Random r{31};
    World w(16, 16);
    setTypes(w);
    for (int cz = 1; cz >= -1; cz--)
        for (int cy = -2; cy < 2; cy++)
            for (int cx = -2; cx < 2; cx++)
                land(w, cx, cy, cz, r);
    const auto inside = [&w](double x, double y, double z, u32 mask) {
        const int cx = int(std::floor(x)), cy = int(std::floor(y)), cz = int(std::floor(z));
        const u16 id = w.get(cx, cy, cz);
        if (!(w.types().maskOf(id) & mask))
            return false;
        const Shape* s = w.types().shapeOf(id);
        if (!s)
            return true;
        for (const Box& b : s->boxes)
            if (x - cx >= b.x0 && x - cx <= b.x1 && y - cy >= b.y0 && y - cy <= b.y1 && z - cz >= b.z0 && z - cz <= b.z1)
                return true;
        return false;
    };
    for (int k = 0; k < 4000; k++)
    {
        const double x = r.real() * 60 - 30, y = r.real() * 60 - 30, z = r.real() * 40 - 12, a = r.real() * 2 - 1, b = r.real() * 2 - 1, c = r.real() * 2 - 1, l = std::sqrt(a * a + b * b + c * c);
        if (l < 0.01)
            continue;
        const u32 mask = r.chance(3) ? 3 : 1;
        const Hit h = w.raycast(x, y, z, a, b, c, 25, mask);
        // step along it in small steps: nothing before the hit, something right after it
        bool clear = true;
        const double end = h.hit ? h.distance : 25;
        for (double d = 0; d < end - 0.002; d += 0.013)
            clear = clear && !inside(x + a / l * d, y + b / l * d, z + c / l * d, mask);
        CHECK(clear, "a ray went through a block");
        if (h.hit)
        {
            CHECK(inside(x + a / l * (h.distance + 1e-7), y + b / l * (h.distance + 1e-7), z + c / l * (h.distance + 1e-7), mask), "the ray ends at %g of 25 where nothing is, block %d", h.distance, h.type);
            CHECK(h.type == w.get(h.x, h.y, h.z));
            CHECK(h.side >= 0 || h.distance == 0);
        }
    }
    int grounds = 0, steps = 0;
    for (int k = 0; k < 4000; k++)
    {
        double x = r.real() * 40 - 20, y = r.real() * 40 - 20, z = r.real() * 20;
        const double sx = 0.6, sy = 0.8, sz = 1.8;
        if (!w.isFree(x, y, z, sx, sy, sz, 1))
            continue;
        const double dx = r.real() * 6 - 3, dy = r.real() * 6 - 3, dz = r.real() * 4 - 3;
        const Hit h = w.sweep(x, y, z, sx, sy, sz, dx, dy, dz, 1);
        bool clear = true;
        for (int i = 0; i <= 60; i++)
        {
            const double t = h.distance * i / 60 * 0.99999;
            clear = clear && w.isFree(x + dx * t, y + dy * t, z + dz * t, sx - 1e-6, sy - 1e-6, sz - 1e-6, 1);
        }
        CHECK(clear, "a box went through a block");
        if (h.hit)
            CHECK(!w.isFree(x + dx * (h.distance + 1e-5), y + dy * (h.distance + 1e-5), z + dz * (h.distance + 1e-5), sx, sy, sz, 1), "the box stopped for nothing");
        const double stepUp = r.chance(2) ? 0.6 : 1.1;
        for (int i = 0; i < 12; i++)
        {
            const Move m = w.move(x, y, z, sx, sy, sz, dx / 4, dy / 4, -0.2, stepUp, 1);
            CHECK(w.isFree(m.x, m.y, m.z, sx, sy, sz, 1), "the box is in a block");
            CHECK(std::fabs(m.x - x) <= std::fabs(dx / 4) + 1e-9 && std::fabs(m.y - y) <= std::fabs(dy / 4) + 1e-9 && m.z - z <= stepUp + 1e-9);
            if (m.ground)
                CHECK(!w.isFree(m.x, m.y, m.z - 0.002, sx, sy, sz, 1));
            grounds += m.ground;
            steps += m.stepped;
            x = m.x;
            y = m.y;
            z = m.z;
        }
    }
    CHECK(grounds > 1000 && steps > 10, "%d on the ground, %d steps", grounds, steps);

    for (int k = 0; k < 30; k++)
    {
        const int x = r.range(-20, 20), y = r.range(-20, 20), z = r.range(-10, 20), far = r.range(1, 12);
        const FloodMode mode = static_cast<FloodMode>(k % 3);
        const DataPtr d = w.flood(x, y, z, mode, 1, far, 1 << 20);
        const u16 same = w.get(x, y, z);
        const auto fits = [&](int a, int b, int c) {
            const u16 id = w.get(a, b, c);
            return w.chunkAt(a, b, c) && (mode == FloodMode::SameType ? id == same : ((w.types().maskOf(id) & 1) != 0) == (mode == FloodMode::Matching));
        };
        std::map<std::tuple<int, int, int>, int> want;
        if (fits(x, y, z))
            want[{x, y, z}] = 0;
        for (int s = 1; s <= far; s++)
        {
            const auto now = want;
            for (const auto& i : now)
                if (i.second == s - 1)
                    for (int n = 0; n < 6; n++)
                    {
                        const int a = std::get<0>(i.first) + kDx[n], b = std::get<1>(i.first) + kDy[n], c = std::get<2>(i.first) + kDz[n];
                        if (fits(a, b, c))
                            want.emplace(std::make_tuple(a, b, c), s);
                    }
        }
        std::map<std::tuple<int, int, int>, int> got;
        const i32* p = reinterpret_cast<const i32*>(d->bytes.data());
        for (std::size_t i = 0; i < d->bytes.size() / 16; i++)
            got[std::make_tuple(p[i * 4], p[i * 4 + 1], p[i * 4 + 2])] = p[i * 4 + 3];
        CHECK(got == want, "flood %zu, should be %zu", got.size(), want.size());
    }
    bool found = false;
    w.set(3, 3, 25, Stone);
    CHECK(w.top(3, 3, 1, 1000, found) == 25 && found);
    CHECK(w.top(3, 3, 1, 24, found) < 25);
    w.top(500, 3, 1, 1000, found);
    CHECK(!found);
}

static void testLayouts()
{
    Layout l;
    std::string e;
    CHECK(l.parse(kLayoutStandard, e) && l.stride == 24 && l.atlasUv);
    CHECK(l.parse(kLayoutCompact, e) && l.stride == 16 && !l.atlasUv, "%s", e.c_str());
    CHECK(l.maxU >= 32, "%g", double(l.maxU));
    for (const char* bad : {"", "x y q", "x:u9", "x:u8 y", "x:u8", "x*", "x:f32*2+", "x:f32*2+3z", "x:u8*1e5 y:u8 z:u8 a:u8"})
        CHECK(!l.parse(bad, e) && !e.empty(), "\"%s\"", bad);
}

// The same numbers on every machine: the autotest in GameMaker prints them too
static void testHashes()
{
    Random r{123456789};
    World w(16, 16);
    setTypes(w);
    for (int cz = 1; cz >= -1; cz--)
        for (int cy = -2; cy < 2; cy++)
            for (int cx = -2; cx < 2; cx++)
                land(w, cx, cy, cz, r);
    w.finish(-1);
    for (int greedy = 0; greedy < 2; greedy++)
    {
        if (greedy)
            w.setLayout(kLayoutCompact);
        w.setOption(OptGreedy, greedy);
        u64 h = 0;
        std::size_t bytes = 0;
        for (int lod = 0; lod < 4; lod++)
            for (Chunk* c : w.sorted())
            {
                const DataPtr m = w.meshNow(c, lod);
                h = hash64(m->bytes.data(), m->bytes.size(), h);
                bytes += m->bytes.size();
            }
        std::printf("  %s meshes: %zu bytes, hash %016llx\n", greedy ? "greedy" : "plain", bytes, static_cast<unsigned long long>(h));
    }
}

static void bench()
{
    using clock = std::chrono::steady_clock;
    const auto ms = [](clock::time_point a) { return std::chrono::duration<double, std::milli>(clock::now() - a).count(); };
    for (int lightOnly = 0; lightOnly < 2; lightOnly++)
    {
        World w(32, 32);
        setTypes(w);
        Screen screen;
        if (!lightOnly)
        {
            w.setLayout(kLayoutCompact);
            w.setOption(OptGreedy, 1);
            w.onMesh(screen.sink());
        }
        Random r{1};
        auto t = clock::now();
        for (int cy = -8; cy < 8; cy++)
            for (int cx = -8; cx < 8; cx++)
                for (int cz = 2; cz >= -1; cz--)
                    land(w, cx, cy, cz, r);
        const double make = ms(t);
        t = clock::now();
        w.finish(-1);
        std::printf("  1024 chunks of 32^3 on %d threads: made %.0f ms, light%s %.0f ms\n", threadCount(), make, lightOnly ? "" : " and meshes", ms(t));
        t = clock::now();
        for (int i = 0; i < 200; i++)
        {
            w.set(r.range(-100, 100), r.range(-100, 100), r.range(0, 12), static_cast<u16>(r.range(0, 7)));
            w.finish(-1);
        }
        std::printf("  one block, light%s: %.2f ms\n", lightOnly ? "" : " and meshes", ms(t) / 200);
    }
}

int main(int argc, char** argv)
{
    const bool threads = argc > 1 && !std::strcmp(argv[1], "threads");
    const int scale = argc > 2 ? std::atoi(argv[2]) : 1;
#if defined(__linux__)
    if (threads && !dlopen("libGMJobs.so", RTLD_NOW | RTLD_GLOBAL))
    {
        std::printf("no libGMJobs.so: %s\n", dlerror());
        return 2;
    }
#endif
    useThreads(threads);
    std::printf("%d worker threads\n", threadCount());
    if (argc > 1 && !std::strcmp(argv[1], "bench"))
    {
        useThreads(true);
        bench();
        return 0;
    }
    const auto run = [](const char* name, auto&& f) {
        const int failed = gFailed;
        f();
        std::printf("%s %s\n", gFailed == failed ? "ok    " : "FAILED", name);
        std::fflush(stdout);
    };
    run("vertex layouts", testLayouts);
    run("queries", testQueries);
    run("packing", testPack);
    run("change lists", testRecords);
    for (int i = 0; i < scale; i++)
    {
        const u64 s = static_cast<u64>(i) * 1000;
        run("light and meshes 8 x 8", [s] { testLightAndMesh(8, 8, 11 + s); });
        run("light and meshes 16 x 16", [s] { testLightAndMesh(16, 16, 12 + s); });
        run("light and meshes 8 x 64", [s] { testLightAndMesh(8, 64, 13 + s); });
        run("light and meshes 32 x 16", [s] { testLightAndMesh(32, 16, 14 + s); });
        run("levels of detail 16", [s] { testLod(16, 16, 15 + s); });
        run("levels of detail 8 x 32", [s] { testLod(8, 32, 16 + s); });
        run("steep land", [] { testSteep(); });
        run("live 8 x 8", [s] { testLive(8, 8, 17 + s, 600); });
        run("live 16 x 16", [s] { testLive(16, 16, 18 + s, 400); });
        run("live 8 x 32", [s] { testLive(8, 32, 19 + s, 400); });
    }
    run("a change shows at once", testQuick);
    run("hashes", testHashes);
    shutdownAll();
    CHECK(dataCount() == 0);
    std::printf("%d passed, %d failed\n", gPassed, gFailed);
    return gFailed ? 1 : 0;
}
