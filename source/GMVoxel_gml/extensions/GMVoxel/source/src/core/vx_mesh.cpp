// Triangles for one chunk.
//
// The blocks of the chunk and one cell around it are copied into a small box first, together with their light. At a lower
// level of detail the cells of that box are 2, 4 or 8 blocks wide. Faces are found with bit masks, one mask per row of
// blocks. A face knows its type and, for each of its four corners, how dark the corner is (0 to 3) and the light of the four
// cells that meet there. Faces are joined only where the joined one looks exactly the same: the corners must be equal along
// the direction in which it grows.
#include "vx_core.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace gmvoxel
{

namespace
{

enum : u8 { FlagSolid = 1, FlagAo = 2 };

// Brightness for light 0 to 15: powers of 0.8, moved so that 0 is dark and 15 is 1
const double kCurve[16] = {0, 0.0091, 0.0205, 0.0348, 0.0526, 0.0748, 0.1026, 0.1374, 0.1809, 0.2352, 0.3032, 0.3881, 0.4942, 0.6269, 0.7927, 1};
const double kAo[4] = {0.45, 0.65, 0.82, 1};
const double kFace[6] = {0.8, 0.8, 0.65, 0.65, 1, 0.5};

struct Box3 // the copy, with one cell more on every side
{
    int s = 0, h = 0, row = 0, slab = 0;
    std::vector<u16> id;
    std::vector<u8> light, flag;
    std::vector<u64> solid; // bit x + 1 for x from -1 to s; index (y + 1) + (z + 1) * row
    bool covers = false, special = false, any = false;

    void size(int s_, int h_)
    {
        s = s_;
        h = h_;
        row = s + 2;
        slab = row * row;
        const std::size_t n = static_cast<std::size_t>(slab) * static_cast<std::size_t>(h + 2);
        id.resize(n);
        light.resize(n);
        flag.resize(n);
        solid.assign(static_cast<std::size_t>(row) * static_cast<std::size_t>(h + 2), 0);
    }
    int at(int x, int y, int z) const { return (x + 1) + (y + 1) * row + (z + 1) * slab; }
};

struct Vertex
{
    double x, y, z, u, v, cu, cv;
    int ao, sky, block; // sky and block: sums of four cells, 0 to 60
};

struct Face // what all vertices of a quad share
{
    int side = 0;
    double nx = 0, ny = 0, nz = 0;
    u32 type = 0;
    u16 tile = 0;
    const TypeInfo* info = nullptr;
};

class Writer
{
public:
    Writer(const MeshOptions& o, const Snap& s, const Dims& d, int lod) : o_(o), lod_(lod), wx_(double(s.cx) * d.S), wy_(double(s.cy) * d.S), wz_(double(s.cz) * d.H) {}

    void quad(const Face& f, const Vertex v[4])
    {
        std::vector<u8>& out = layer[f.info->render - 1];
        const u32 n = o_.layout.stride;
        const std::size_t at = out.size();
        out.resize(at + n * 6);
        u8* p = out.data() + at;
        // the diagonal joins the two brighter corners, so a dark corner stays in one triangle
        const auto bright = [](const Vertex& c) { return c.ao * 20 + c.sky + c.block; };
        const bool turn = bright(v[0]) + bright(v[2]) < bright(v[1]) + bright(v[3]);
        static const int kPlain[6] = {0, 1, 2, 0, 2, 3}, kTurned[6] = {1, 2, 3, 1, 3, 0};
        const int* order = turn ? kTurned : kPlain;
        u32 where[4] = {};
        int seen = 0;
        for (u32 k = 0; k < 6; k++)
        {
            const int c = order[k];
            if (seen >> c & 1)
                std::memcpy(p + n * k, p + where[c], n);
            else
            {
                seen |= 1 << c;
                where[c] = n * k;
                vertex(p + n * k, f, v[c]);
            }
        }
    }

    std::vector<u8> layer[kLayers];

private:
    double value(Source s, const Face& f, const Vertex& v) const
    {
        const auto shade = [&] {
            return (1 - o_.ao * (1 - kAo[v.ao])) * (o_.minLight + (1 - o_.minLight) * lightCurve(std::max(v.sky, v.block) / 4.0)) * (1 - o_.faceShade * (1 - kFace[f.side]));
        };
        switch (s)
        {
        case SrcX: return v.x;
        case SrcY: return v.y;
        case SrcZ: return v.z;
        case SrcWX: return wx_ + v.x;
        case SrcWY: return wy_ + v.y;
        case SrcWZ: return wz_ + v.z;
        case SrcNX: return f.nx;
        case SrcNY: return f.ny;
        case SrcNZ: return f.nz;
        case SrcU: return v.u;
        case SrcV: return v.v;
        case SrcTU: return (f.tile % o_.columns + o_.inset + v.cu * (1 - 2 * o_.inset)) / o_.columns;
        case SrcTV: return (f.tile / o_.columns + o_.inset + v.cv * (1 - 2 * o_.inset)) / o_.rows;
        case SrcTX: return f.tile % o_.columns;
        case SrcTY: return f.tile / o_.columns;
        case SrcCX: return f.tile % o_.columns + v.cu;
        case SrcCY: return f.tile / o_.columns + v.cv;
        case SrcTile: return f.tile;
        case SrcType: return f.type;
        case SrcFace: return f.side;
        case SrcAo: return v.ao / 3.0;
        case SrcSky: return v.sky / 60.0;
        case SrcBlock: return v.block / 60.0;
        case SrcLight: return std::max(v.sky, v.block) / 60.0;
        case SrcShade: return shade();
        case SrcR: return f.info->r / 255.0;
        case SrcG: return f.info->g / 255.0;
        case SrcB: return f.info->b / 255.0;
        case SrcA: return f.info->a / 255.0;
        case SrcLR: return shade() * f.info->r / 255.0;
        case SrcLG: return shade() * f.info->g / 255.0;
        case SrcLB: return shade() * f.info->b / 255.0;
        case SrcLook: return v.ao + f.side * 4;
        case SrcExtra: return f.info->extra;
        case SrcLod: return lod_;
        default: return 0;
        }
    }

    void vertex(u8* p, const Face& f, const Vertex& v) const
    {
        for (const LayoutField& l : o_.layout.fields)
        {
            double x = value(l.source, f, v) * static_cast<double>(l.scale) + static_cast<double>(l.add);
            u8* q = p + l.offset;
            const auto whole = [&x](double lo, double hi) { return std::floor(std::min(hi, std::max(lo, x)) + 0.5); };
            switch (l.type)
            {
            case TypeF32: { const auto y = static_cast<float>(x); std::memcpy(q, &y, 4); break; }
            case TypeU8N: x *= 255; *q = static_cast<u8>(whole(0, 255)); break;
            case TypeU8: *q = static_cast<u8>(whole(0, 255)); break;
            case TypeS8: { const auto y = static_cast<std::int8_t>(whole(-128, 127)); std::memcpy(q, &y, 1); break; }
            case TypeU16: { const auto y = static_cast<u16>(whole(0, 65535)); std::memcpy(q, &y, 2); break; }
            case TypeS16: { const auto y = static_cast<std::int16_t>(whole(-32768, 32767)); std::memcpy(q, &y, 2); break; }
            case TypeU32: { const auto y = static_cast<u32>(whole(0, 4294967295.0)); std::memcpy(q, &y, 4); break; }
            }
        }
    }

    const MeshOptions& o_;
    const int lod_;
    const double wx_, wy_, wz_;
};

// A cell of 2, 4 or 8 blocks: solid when any of its blocks is, so a coarse chunk covers at least what the fine one beside it
// covers and no gap opens between them. It looks like most of its topmost solid blocks do.
void coarse(const Snap& n, const Dims& d, const Types& t, int x0, int y0, int z0, int k, u16& id, u8& light, bool& full)
{
    const int w = 1 << k;
    if (!n.blocks && !n.light)
    {
        id = n.uniform;
        light = n.uniformLight;
        full = (t.props[id] & PropSolidCube) != 0;
        if (t.props[id] & PropShape)
            id = 0;
        return;
    }
    int sky = 0, block = 0, found = 0; // found: 3 opaque, 2 cutout, 1 transparent
    full = true;
    u16 seen[64];
    int count[64];
    id = 0;
    for (int z = w - 1; z >= 0; z--)
    {
        int kinds = 0, here = 0;
        for (int y = 0; y < w; y++)
            for (int x = 0; x < w; x++)
            {
                const u32 c = d.at(x0 + x, y0 + y, z0 + z);
                const u16 b = n.get(c);
                const u8 p = t.props[b];
                if (!(p & PropSolidCube))
                {
                    full = false;
                    const u8 l = n.lightAt(c);
                    sky = std::max(sky, l >> 4);
                    block = std::max(block, l & 15);
                }
                if (!(p & PropVisible) || p & PropShape)
                    continue;
                const u8 render = b < t.info.size() ? t.info[b].render : static_cast<u8>(RenderOpaque);
                const int rank = render == RenderOpaque ? 3 : render == RenderCutout ? 2 : 1;
                if (rank <= found || rank < here)
                    continue;
                if (rank > here)
                {
                    here = rank;
                    kinds = 0;
                }
                int i = 0;
                while (i < kinds && seen[i] != b)
                    i++;
                if (i == kinds)
                {
                    seen[kinds] = b;
                    count[kinds++] = 0;
                }
                count[i]++;
            }
        if (here > found)
        {
            found = here;
            int best = 0;
            for (int i = 1; i < kinds; i++)
                if (count[i] > count[best] || (count[i] == count[best] && seen[i] < seen[best]))
                    best = i;
            id = seen[best];
        }
    }
    light = static_cast<u8>(sky << 4 | block);
}

void copyBlocks(const std::vector<Snap>& snaps, u32 index, const Dims& d, const Types& t, const MeshOptions& o, int lod, Box3& b)
{
    const Snap& me = snaps[index];
    const int s = d.S >> lod, h = d.H >> lod;
    b.size(s, h);
    std::vector<u8> full;
    if (lod)
        full.assign(b.id.size(), 0);
    for (int dz = -1; dz <= 1; dz++)
        for (int dy = -1; dy <= 1; dy++)
            for (int dx = -1; dx <= 1; dx++)
            {
                const int x0 = dx < 0 ? -1 : dx > 0 ? s : 0, x1 = dx < 0 ? -1 : dx > 0 ? s : s - 1;
                const int y0 = dy < 0 ? -1 : dy > 0 ? s : 0, y1 = dy < 0 ? -1 : dy > 0 ? s : s - 1;
                const int z0 = dz < 0 ? -1 : dz > 0 ? h : 0, z1 = dz < 0 ? -1 : dz > 0 ? h : h - 1;
                const i32 j = me.nb[nbIndex(dx, dy, dz)];
                const Snap* n = j >= 0 ? &snaps[static_cast<u32>(j)] : nullptr;
                if (n && n->unlit && n != &me)
                    n = nullptr;
                if (!n || (!lod && !n->blocks && !n->light))
                {
                    // The same everywhere. Beyond what is loaded: above is the sky, elsewhere whatever the options say. Above and to the
                    // side is the sky too, unless the chunk above is there and that is the edge for it: both must see the same
                    const bool side = dx || dy, sky = !side || o.openSides || me.nb[nbIndex(dx, dy, 0)] != -1 || me.nb[nbIndex(0, 0, 1)] == -1;
                    const bool open = dz > 0 ? sky : side ? o.openSides : o.openBottom;
                    const u16 id = n ? n->uniform : open ? u16(0) : kHiddenId;
                    const u8 l = n ? n->uniformLight : open && (!o.lighting || (o.sky && dz >= 0)) ? u8(0xF0) : u8(0);
                    for (int z = z0; z <= z1; z++)
                        for (int y = y0; y <= y1; y++)
                            for (int x = x0; x <= x1; x++)
                            {
                                const auto i = static_cast<std::size_t>(b.at(x, y, z));
                                b.id[i] = id;
                                b.light[i] = l;
                                if (lod)
                                    full[i] = !open;
                            }
                    continue;
                }
                for (int z = z0; z <= z1; z++)
                    for (int y = y0; y <= y1; y++)
                        for (int x = x0; x <= x1; x++)
                        {
                            const auto i = static_cast<std::size_t>(b.at(x, y, z));
                            if (lod)
                            {
                                bool all = false;
                                coarse(*n, d, t, (x & (s - 1)) << lod, (y & (s - 1)) << lod, (z & (h - 1)) << lod, lod, b.id[i], b.light[i], all);
                                full[i] = all;
                            }
                            else
                            {
                                const u32 c = d.at(x & (s - 1), y & (s - 1), z & (h - 1));
                                b.id[i] = n->get(c);
                                b.light[i] = n->lightAt(c);
                            }
                        }
            }
    for (int z = -1; z <= h; z++)
        for (int y = -1; y <= s; y++)
        {
            const bool edge = z < 0 || z == h || y < 0 || y == s;
            u64 bits = 0;
            for (int x = -1; x <= s; x++)
            {
                const auto i = static_cast<std::size_t>(b.at(x, y, z));
                const u8 p = t.props[b.id[i]];
                bool solid = (p & PropSolidCube) != 0;
                // the neighbour may be drawn finer than this: only what is solid all through hides a face there
                const bool inside = !edge && x >= 0 && x < s;
                if (lod && !inside)
                    solid = full[i] != 0;
                b.flag[i] = static_cast<u8>((solid ? FlagSolid : 0) | (p & PropAo ? FlagAo : 0));
                bits |= static_cast<u64>(solid) << (x + 1);
                b.covers = b.covers || (p & PropCovers);
                if (inside && p & PropVisible)
                {
                    b.any = true;
                    b.special = b.special || !(p & PropSolidCube);
                }
            }
            b.solid[static_cast<std::size_t>((y + 1) + (z + 1) * b.row)] = bits;
        }
}

struct Key
{
    u32 type = 0; // type + 1, and kLowered when its top is lower; 0 = no face
    u64 corners = 0;
    bool operator==(const Key& o) const { return type == o.type && corners == o.corners; }
};
constexpr u32 kLowered = 1u << 20;
u64 cornerOf(u64 corners, int i) { return corners >> (14 * i) & 0x3FFF; } // 0 = low p, low q; 1 = high p; 2 = high q; 3 = both

class Mesher
{
public:
    Mesher(const Box3& b, const Types& t, const MeshOptions& o, int lod, Writer& w) : b_(b), t_(t), o_(o), lod_(lod), w_(w) {}

    void run()
    {
        const int s = b_.s, h = b_.h;
        const std::size_t rows = static_cast<std::size_t>(s) * static_cast<std::size_t>(h);
        for (auto& v : seen_)
            v.assign(rows, 0);
        const u64 inner = ((u64(1) << s) - 1) << 1;
        const auto rowAt = [this](int y, int z) { return static_cast<std::size_t>((y + 1) + (z + 1) * b_.row); };
        for (int z = 0; z < h; z++)
            for (int y = 0; y < s; y++)
            {
                const u64 me = b_.solid[rowAt(y, z)], mine = me & inner;
                const auto r = static_cast<std::size_t>(y + z * s);
                if (!mine)
                    continue;
                seen_[0][r] = mine & ~(me >> 1);
                seen_[1][r] = mine & ~(me << 1);
                seen_[2][r] = mine & ~b_.solid[rowAt(y + 1, z)];
                seen_[3][r] = mine & ~b_.solid[rowAt(y - 1, z)];
                seen_[4][r] = mine & ~b_.solid[rowAt(y, z + 1)];
                seen_[5][r] = mine & ~b_.solid[rowAt(y, z - 1)];
            }
        const int step[6] = {1, -1, b_.row, -b_.row, b_.slab, -b_.slab};
        if (b_.covers)
            for (int side = 0; side < 6; side++)
                for (int z = 0; z < h; z++)
                    for (int y = 0; y < s; y++)
                    {
                        u64& r = seen_[side][static_cast<std::size_t>(y + z * s)];
                        for (int x = 0; r && x < s; x++)
                            if (r >> (x + 1) & 1 && covered(b_.id[static_cast<std::size_t>(b_.at(x, y, z) + step[side])], side))
                                r &= ~(u64(1) << (x + 1));
                    }
        if (b_.special)
            for (int z = 0; z < h; z++)
                for (int y = 0; y < s; y++)
                    for (int x = 0; x < s; x++)
                    {
                        const int i = b_.at(x, y, z);
                        const u16 id = b_.id[static_cast<std::size_t>(i)];
                        const u8 p = t_.props[id];
                        if (!(p & PropVisible) || p & PropSolidCube)
                            continue;
                        if (p & PropShape)
                        {
                            shape(x, y, z, id, step);
                            continue;
                        }
                        for (int side = 0; side < 6; side++)
                        {
                            const auto n = static_cast<std::size_t>(i + step[side]);
                            const bool lower = side == kTop && t_.info[id].drop > 0 && b_.id[n] != id;
                            if (!lower && (b_.flag[n] & FlagSolid || (b_.id[n] == id && t_.info[id].cullSame) || covered(b_.id[n], side)))
                                continue;
                            seen_[side][static_cast<std::size_t>(y + z * s)] |= u64(1) << (x + 1);
                        }
                    }
        for (int side = 0; side < 6; side++)
            faces(side, step[side]);
    }

private:
    bool covered(u16 neighbour, int side) const
    {
        if (!(t_.props[neighbour] & PropCovers))
            return false;
        const Shape* s = t_.shapeOf(neighbour);
        return s && s->covers >> (side ^ 1) & 1;
    }

    u64 corners(int front, int p, int q, bool dark) const
    {
        const auto flag = [this](int i) { return static_cast<int>(b_.flag[static_cast<std::size_t>(i)]); };
        const auto light = [this](int i) { return static_cast<int>(b_.light[static_cast<std::size_t>(i)]); };
        const int own = light(front), sky = own >> 4, block = own & 15;
        const bool useAo = dark && o_.ao > 0;
        u64 all = 0;
        for (int k = 0; k < 4; k++)
        {
            const int a = front + (k & 1 ? p : -p), b = front + (k & 2 ? q : -q), c = a + (b - front);
            const int fa = flag(a), fb = flag(b), fc = flag(c);
            int ao = 3;
            if (useAo)
                ao = fa & fb & FlagAo ? 0 : 3 - ((fa & FlagAo) + (fb & FlagAo) + (fc & FlagAo)) / FlagAo;
            int sumSky = sky * 4, sumBlock = block * 4;
            if (!o_.lighting)
            {
                sumSky = 60;
                sumBlock = 0;
            }
            else if (o_.smooth)
            {
                const bool sa = fa & FlagSolid, sb = fb & FlagSolid, sc = (sa && sb) || (fc & FlagSolid);
                const int la = sa ? own : light(a), lb = sb ? own : light(b), lc = sc ? own : light(c);
                sumSky = sky + (la >> 4) + (lb >> 4) + (lc >> 4);
                sumBlock = block + (la & 15) + (lb & 15) + (lc & 15);
            }
            all |= static_cast<u64>(ao | sumSky << 2 | sumBlock << 8) << (14 * k);
        }
        return all;
    }

    void faces(int side, int front)
    {
        const int s = b_.s, h = b_.h;
        const int axis = side / 2;                                                           // of the normal
        const int layers = axis == 2 ? h : s, width = s, height = axis == 2 ? s : h;         // p and q: y z, x z, x y
        const int stepP = axis == 0 ? b_.row : 1, stepQ = axis == 2 ? b_.row : b_.slab;
        const std::vector<u64>& seen = seen_[side];
        mask_.assign(static_cast<std::size_t>(width) * static_cast<std::size_t>(height), Key());
        const int most = std::max(1, static_cast<int>(std::min(32.0f, o_.layout.maxU)) >> lod_);
        for (int n = 0; n < layers; n++)
        {
            bool any = false;
            for (int q = 0; q < height; q++)
            {
                u64 bits = 0;
                if (axis == 0)
                    for (int p = 0; p < width; p++)
                        bits |= (seen[static_cast<std::size_t>(p + q * s)] >> (n + 1) & 1) << p;
                else
                    bits = seen[static_cast<std::size_t>(axis == 1 ? n + q * s : q + n * s)] >> 1;
                for (int p = 0; bits; p++, bits >>= 1)
                {
                    if (!(bits & 1))
                        continue;
                    const int i = axis == 0 ? b_.at(n, p, q) : axis == 1 ? b_.at(p, n, q) : b_.at(p, q, n);
                    const u16 id = b_.id[static_cast<std::size_t>(i)];
                    const bool known = id < t_.info.size();
                    Key& k = mask_[static_cast<std::size_t>(p + q * width)];
                    k.type = id + 1u;
                    if (known && t_.info[id].drop && side != kBottom && b_.id[static_cast<std::size_t>(i + b_.slab)] != id)
                        k.type |= kLowered;
                    // a lowered top under a solid block is lit by its own cell
                    const int lit = b_.flag[static_cast<std::size_t>(i + front)] & FlagSolid ? i : i + front;
                    k.corners = corners(lit, stepP, stepQ, !known || t_.info[id].render != RenderTransparent);
                    any = true;
                }
            }
            if (any)
                join(side, n, width, height, most);
        }
    }

    void join(int side, int n, int width, int height, int most)
    {
        for (int q = 0; q < height; q++)
            for (int p = 0; p < width; p++)
            {
                const Key k = mask_[static_cast<std::size_t>(p + q * width)];
                if (!k.type)
                    continue;
                int w = 1, hh = 1;
                if (o_.greedy)
                {
                    const u64 c0 = cornerOf(k.corners, 0), c1 = cornerOf(k.corners, 1), c2 = cornerOf(k.corners, 2), c3 = cornerOf(k.corners, 3);
                    if (c0 == c1 && c2 == c3)
                        while (w < most && p + w < width && mask_[static_cast<std::size_t>(p + w + q * width)] == k)
                            w++;
                    if (c0 == c2 && c1 == c3)
                        for (; hh < most && q + hh < height; hh++)
                        {
                            const Key* r = &mask_[static_cast<std::size_t>(p + (q + hh) * width)];
                            int i = 0;
                            while (i < w && r[i] == k)
                                i++;
                            if (i < w)
                                break;
                        }
                }
                for (int y = 0; y < hh; y++)
                    for (int x = 0; x < w; x++)
                        mask_[static_cast<std::size_t>(p + x + (q + y) * width)].type = 0;
                cubeFace(side, n, p, q, w, hh, k);
                p += w - 1;
            }
    }

    const TypeInfo& info(u32 id)
    {
        if (id < t_.info.size())
            return t_.info[id];
        unknown_ = defaultType(id);
        return unknown_;
    }

    void cubeFace(int side, int n, int p, int q, int w, int hh, const Key& k)
    {
        const u32 id = (k.type & (kLowered - 1)) - 1;
        Face f;
        f.side = side;
        f.nx = kDx[side];
        f.ny = kDy[side];
        f.nz = kDz[side];
        f.type = id;
        f.info = &info(id);
        f.tile = f.info->tile[static_cast<std::size_t>(side)];
        const int axis = side / 2;
        const double size = 1 << lod_, drop = k.type & kLowered ? f.info->drop / 16.0 * size : 0;
        // the corners in the order they are seen from the front: left top, right top, right bottom, left bottom. For someone
        // who looks along +x with z up, +y is to the right (GameMaker's left-handed view); VoxelOption.RightHanded turns it
        const bool right = (side == 1 || side == 2 || side == 4) != o_.rightHanded; // does p grow to the right?
        Vertex v[4];
        for (int c = 0; c < 4; c++)
        {
            const int cu = c == 1 || c == 2, cv = c >= 2;
            const int highP = right ? cu : !cu, highQ = axis == 2 ? cv : !cv;
            const double pp = (p + highP * w) * size, qq = (q + highQ * hh) * size, nn = (n + (side & 1 ? 0 : 1)) * size;
            Vertex& o = v[c];
            o.x = axis == 0 ? nn : pp;
            o.y = axis == 0 ? pp : axis == 1 ? nn : qq;
            o.z = axis == 2 ? nn : qq;
            o.u = cu * w * size;
            o.v = cv * hh * size;
            o.cu = cu;
            o.cv = cv;
            if (drop > 0 && (side == kTop || (axis != 2 && highQ)))
            {
                o.z -= drop;
                if (side != kTop)
                {
                    o.v += drop;
                    o.cv += drop / size;
                }
            }
            const u64 l = cornerOf(k.corners, highP + highQ * 2);
            o.ao = static_cast<int>(l & 3);
            o.sky = static_cast<int>(l >> 2 & 63);
            o.block = static_cast<int>(l >> 8 & 63);
        }
        w_.quad(f, v);
    }

    void shape(int x, int y, int z, u16 id, const int step[6])
    {
        const Shape* s = t_.shapeOf(id);
        const TypeInfo& t = t_.info[id];
        const int i = b_.at(x, y, z);
        int sky = b_.light[static_cast<std::size_t>(i)] >> 4, block = b_.light[static_cast<std::size_t>(i)] & 15;
        if (t.filter >= 15) // no light inside: the brightest around it
            for (int side = 0; side < 6; side++)
            {
                const u8 l = b_.light[static_cast<std::size_t>(i + step[side])];
                sky = std::max(sky, l >> 4);
                block = std::max(block, l & 15);
            }
        if (!o_.lighting)
        {
            sky = 15;
            block = 0;
        }
        for (const ShapeQuad& q : s->quads)
        {
            if (q.cull >= 0)
            {
                const auto n = static_cast<std::size_t>(i + step[q.cull]);
                if (b_.flag[n] & FlagSolid || covered(b_.id[n], q.cull) || (b_.id[n] == id && t.cullSame && s->matches >> q.cull & 1))
                    continue;
            }
            Face f;
            f.type = id;
            f.info = &t;
            f.tile = t.tile[static_cast<std::size_t>(q.slot)];
            const double ax = double(q.x[1]) - double(q.x[0]), ay = double(q.y[1]) - double(q.y[0]), az = double(q.z[1]) - double(q.z[0]);
            const double bx = double(q.x[3]) - double(q.x[0]), by = double(q.y[3]) - double(q.y[0]), bz = double(q.z[3]) - double(q.z[0]);
            f.nx = ay * bz - az * by; // right x down points at the viewer in a left-handed world
            f.ny = az * bx - ax * bz;
            f.nz = ax * by - ay * bx;
            const double l = std::sqrt(f.nx * f.nx + f.ny * f.ny + f.nz * f.nz);
            if (l > 0)
            {
                f.nx /= l;
                f.ny /= l;
                f.nz /= l;
            }
            const double px = std::fabs(f.nx), py = std::fabs(f.ny), pz = std::fabs(f.nz);
            f.side = pz >= px && pz >= py ? (f.nz >= 0 ? 4 : 5) : px >= py ? (f.nx >= 0 ? 0 : 1) : (f.ny >= 0 ? 2 : 3);
            Vertex v[4];
            for (int c = 0; c < 4; c++)
            {
                const int e = o_.rightHanded ? c ^ 1 : c; // mirrored: the other way round, and the picture turned back
                const double pu = o_.rightHanded ? 1 - double(q.u[e]) : double(q.u[e]), pv = double(q.v[e]);
                v[c] = {x + double(q.x[e]), y + double(q.y[e]), z + double(q.z[e]), pu, pv, pu, pv, 3, sky * 4, block * 4};
            }
            w_.quad(f, v);
        }
    }

    const Box3& b_;
    const Types& t_;
    const MeshOptions& o_;
    const int lod_;
    Writer& w_;
    std::vector<u64> seen_[6]; // bit x + 1, index y + z * s
    std::vector<Key> mask_;
    TypeInfo unknown_;
};

} // namespace

double lightCurve(double level)
{
    const int l = static_cast<int>(level);
    return l >= 15 ? 1 : kCurve[l] + (kCurve[l + 1] - kCurve[l]) * (level - l);
}

void finishShape(Shape& s)
{
    s.covers = s.matches = 0;
    struct Rect { float a0, b0, a1, b1; };
    std::vector<Rect> rects[6];
    for (const ShapeQuad& q : s.quads)
    {
        if (q.cull < 0)
            continue;
        const float* a = q.cull < 2 ? q.y : q.x;
        const float* b = q.cull < 4 ? q.z : q.y;
        const Rect r = {std::min({a[0], a[1], a[2], a[3]}), std::min({b[0], b[1], b[2], b[3]}), std::max({a[0], a[1], a[2], a[3]}), std::max({b[0], b[1], b[2], b[3]})};
        rects[q.cull].push_back(r);
        if (r.a0 <= 0 && r.b0 <= 0 && r.a1 >= 1 && r.b1 >= 1)
            s.covers |= static_cast<u8>(1 << q.cull);
    }
    for (int side = 0; side < 6; side++)
    {
        const std::vector<Rect>&a = rects[side], &b = rects[side ^ 1];
        bool same = !a.empty() && a.size() == b.size();
        for (std::size_t i = 0; same && i < a.size(); i++)
        {
            bool found = false;
            for (const Rect& r : b)
                found = found || std::memcmp(&r, &a[i], sizeof r) == 0;
            same = found;
        }
        if (same)
            s.matches |= static_cast<u8>(1 << side);
    }
}

bool buildMesh(const std::vector<Snap>& snaps, u32 index, const Dims& d, const Types& t, const MeshOptions& o, int lod, Data& out)
{
    const Snap& me = snaps[index];
    out.kind = DataKind::Mesh;
    if (!me.blocks && !(t.props[me.uniform] & PropVisible))
        return false;
    while (lod > 0 && (d.S >> lod < 2 || d.H >> lod < 2))
        lod--;
    out.lod = lod;
    if (!me.blocks && t.props[me.uniform] & PropSolidCube)
    {
        bool closed = true; // solid all round: nothing to see, and that is most of what lies under the ground
        for (int side = 0; side < 6 && closed; side++)
        {
            const i32 j = me.nb[kSideNb[side]];
            const Snap* n = j >= 0 && !snaps[static_cast<u32>(j)].unlit ? &snaps[static_cast<u32>(j)] : nullptr;
            closed = n ? !n->blocks && t.props[n->uniform] & PropSolidCube : side == kTop ? false : side == kBottom ? !o.openBottom : !o.openSides;
        }
        if (closed)
            return false;
    }
    Box3 box;
    copyBlocks(snaps, index, d, t, o, lod, box);
    if (!box.any)
        return false;
    Writer w(o, me, d, lod);
    Mesher(box, t, o, lod, w).run();
    std::size_t total = 0;
    for (const auto& l : w.layer)
        total += l.size();
    if (!total)
        return false;
    out.bytes.reserve(total);
    for (int i = 0; i < kLayers; i++)
    {
        out.counts[i] = static_cast<u32>(w.layer[i].size() / o.layout.stride);
        out.bytes.insert(out.bytes.end(), w.layer[i].begin(), w.layer[i].end());
    }
    return true;
}

} // namespace gmvoxel
