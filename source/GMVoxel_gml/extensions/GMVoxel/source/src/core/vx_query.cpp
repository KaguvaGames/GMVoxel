// Questions about the blocks: rays, moving boxes, connected blocks, what the camera sees.
#include "vx_core.h"

#include <algorithm>
#include <cmath>

namespace gmvoxel
{

namespace
{
constexpr double kEps = 1e-7; // boxes that overlap less than this only touch

const std::vector<Box>& boxesOf(const Types& t, u32 id)
{
    static const std::vector<Box> cube = {Box()};
    const Shape* s = t.shapeOf(id);
    return s ? s->boxes : cube;
}

int cellOf(double v) { return static_cast<int>(std::floor(v)); }

// Calls fn(box in world coordinates, type) for everything that could touch the region
template <class F>
void eachBox(const World& w, const double lo[3], const double hi[3], u32 mask, F&& fn)
{
    const int x0 = cellOf(lo[0] - kEps), y0 = cellOf(lo[1] - kEps), z0 = cellOf(lo[2] - kEps), x1 = cellOf(hi[0] + kEps), y1 = cellOf(hi[1] + kEps), z1 = cellOf(hi[2] + kEps);
    const Types& t = w.types();
    for (int z = z0; z <= z1; z++)
        for (int y = y0; y <= y1; y++)
            for (int x = x0; x <= x1; x++)
            {
                const u16 id = w.get(x, y, z);
                if (!(t.maskOf(id) & mask))
                    continue;
                for (const Box& b : boxesOf(t, id))
                {
                    const double l[3] = {x + b.x0, y + b.y0, z + b.z0}, h[3] = {x + b.x1, y + b.y1, z + b.z1};
                    fn(l, h, id, Ivec{x, y, z});
                }
            }
}

// Moves the box along one axis until something is in the way. Returns how far it got
double slide(const World& w, double lo[3], double hi[3], int axis, double by, u32 mask, bool& stopped, u16* type = nullptr)
{
    stopped = false;
    if (by == 0)
        return 0;
    double a[3] = {lo[0] + kEps, lo[1] + kEps, lo[2] + kEps}, b[3] = {hi[0] - kEps, hi[1] - kEps, hi[2] - kEps};
    a[axis] = by > 0 ? hi[axis] - kEps : lo[axis] + by;
    b[axis] = by > 0 ? hi[axis] + by : lo[axis] + kEps;
    const int p = (axis + 1) % 3, q = (axis + 2) % 3;
    double best = by;
    u16 found = 0;
    eachBox(w, a, b, mask, [&](const double l[3], const double h[3], u16 id, Ivec) {
        if (l[p] >= hi[p] - kEps || h[p] <= lo[p] + kEps || l[q] >= hi[q] - kEps || h[q] <= lo[q] + kEps)
            return;
        if (by > 0 ? l[axis] < hi[axis] - kEps : h[axis] > lo[axis] + kEps)
            return; // behind it, or it is inside already: it may move out
        const double room = by > 0 ? std::max(0.0, l[axis] - hi[axis]) : std::min(0.0, h[axis] - lo[axis]);
        if (by > 0 ? room < best : room > best)
        {
            best = room;
            found = id;
        }
    });
    stopped = best != by;
    if (type)
        *type = found;
    lo[axis] += best;
    hi[axis] += best;
    return best;
}

} // namespace

Hit World::raycast(double x, double y, double z, double dx, double dy, double dz, double distance, u32 mask) const
{
    Hit hit;
    const double length = std::sqrt(dx * dx + dy * dy + dz * dz);
    if (!(length > 0))
        return hit;
    const double p[3] = {x, y, z}, d[3] = {dx / length, dy / length, dz / length};
    int cell[3] = {cellOf(x), cellOf(y), cellOf(z)}, step[3];
    double next[3], each[3];
    for (int i = 0; i < 3; i++)
    {
        step[i] = d[i] > 0 ? 1 : d[i] < 0 ? -1 : 0;
        each[i] = d[i] != 0 ? std::fabs(1 / d[i]) : 1e300;
        next[i] = d[i] > 0 ? (cell[i] + 1 - p[i]) / d[i] : d[i] < 0 ? (cell[i] - p[i]) / d[i] : 1e300;
    }
    double at = 0;
    int side = -1;
    while (at <= distance)
    {
        const u16 type = get(cell[0], cell[1], cell[2]);
        if (types_->maskOf(type) & mask)
        {
            const Shape* s = types_->shapeOf(type);
            double best = 1e300;
            int bestSide = -1;
            if (!s)
            {
                best = at;
                bestSide = side;
            }
            else
                for (const Box& b : s->boxes)
                {
                    const double lo[3] = {cell[0] + b.x0, cell[1] + b.y0, cell[2] + b.z0}, hi[3] = {cell[0] + b.x1, cell[1] + b.y1, cell[2] + b.z1};
                    double in = 0, out = distance;
                    int inSide = -1;
                    for (int i = 0; i < 3; i++)
                    {
                        if (d[i] == 0)
                        {
                            if (p[i] < lo[i] || p[i] > hi[i])
                                out = -1;
                            continue;
                        }
                        const double a = ((d[i] > 0 ? lo[i] : hi[i]) - p[i]) / d[i], c = ((d[i] > 0 ? hi[i] : lo[i]) - p[i]) / d[i];
                        if (a > in)
                        {
                            in = a;
                            inSide = i * 2 + (d[i] > 0 ? 1 : 0);
                        }
                        out = std::min(out, c);
                    }
                    if (in <= out && in < best)
                    {
                        best = in;
                        bestSide = inSide;
                    }
                }
            if (best <= distance)
            {
                hit.hit = true;
                hit.x = cell[0];
                hit.y = cell[1];
                hit.z = cell[2];
                hit.type = type;
                hit.side = bestSide;
                hit.distance = best;
                hit.px = x + d[0] * best;
                hit.py = y + d[1] * best;
                hit.pz = z + d[2] * best;
                return hit;
            }
        }
        const int i = next[0] <= next[1] && next[0] <= next[2] ? 0 : next[1] <= next[2] ? 1 : 2;
        at = next[i];
        next[i] += each[i];
        cell[i] += step[i];
        side = i * 2 + (step[i] > 0 ? 1 : 0);
        if (step[i] == 0)
            break;
    }
    return hit;
}

Hit World::sweep(double x, double y, double z, double sx, double sy, double sz, double dx, double dy, double dz, u32 mask) const
{
    Hit hit;
    const double lo[3] = {x - sx / 2, y - sy / 2, z}, hi[3] = {x + sx / 2, y + sy / 2, z + sz}, d[3] = {dx, dy, dz};
    const int parts = std::max(1, static_cast<int>(std::ceil(std::max({std::fabs(dx), std::fabs(dy), std::fabs(dz)}))));
    double best = 2;
    for (int k = 0; k < parts && best > 1; k++)
    {
        double a[3], b[3];
        for (int i = 0; i < 3; i++)
        {
            const double from = d[i] * k / parts, to = d[i] * (k + 1) / parts;
            a[i] = lo[i] + std::min(from, to);
            b[i] = hi[i] + std::max(from, to);
        }
        eachBox(*this, a, b, mask, [&](const double l[3], const double h[3], u16 id, Ivec c) {
            double in = -1e300, out = 1e300;
            int side = -1;
            for (int i = 0; i < 3; i++)
            {
                if (d[i] == 0)
                {
                    if (hi[i] <= l[i] + kEps || lo[i] >= h[i] - kEps)
                        return;
                    continue;
                }
                double enter = (d[i] > 0 ? l[i] - hi[i] : h[i] - lo[i]) / d[i];
                const double leave = (d[i] > 0 ? h[i] - lo[i] : l[i] - hi[i]) / d[i];
                if (enter < 0 && enter * std::fabs(d[i]) > -kEps)
                    enter = 0; // it touches already
                if (enter > in)
                {
                    in = enter;
                    side = i * 2 + (d[i] > 0 ? 1 : 0);
                }
                out = std::min(out, leave);
            }
            if (in < 0 || in > 1 || in >= out - kEps || in >= best)
                return;
            best = in;
            hit.hit = true;
            hit.x = c.x;
            hit.y = c.y;
            hit.z = c.z;
            hit.type = id;
            hit.side = side;
        });
    }
    hit.distance = hit.hit ? best : 1;
    hit.px = x + dx * hit.distance;
    hit.py = y + dy * hit.distance;
    hit.pz = z + dz * hit.distance;
    return hit;
}

Move World::move(double x, double y, double z, double sx, double sy, double sz, double dx, double dy, double dz, double step, u32 mask) const
{
    Move m;
    const auto start = [&](double lo[3], double hi[3]) {
        lo[0] = x - sx / 2;
        lo[1] = y - sy / 2;
        lo[2] = z;
        hi[0] = x + sx / 2;
        hi[1] = y + sy / 2;
        hi[2] = z + sz;
    };
    const int first = std::fabs(dx) >= std::fabs(dy) ? 0 : 1;
    const double d[2] = {dx, dy};
    double lo[3], hi[3], gone[3];
    bool stopped[3];
    start(lo, hi);
    gone[2] = slide(*this, lo, hi, 2, dz, mask, stopped[2]);
    gone[first] = slide(*this, lo, hi, first, d[first], mask, stopped[first]);
    gone[1 - first] = slide(*this, lo, hi, 1 - first, d[1 - first], mask, stopped[1 - first]);
    if (step > 0 && dz <= 0 && (stopped[0] || stopped[1]))
    {
        // over a low edge: up, along, and down again
        double lo2[3], hi2[3], gone2[3];
        bool stopped2[3], ground, unused;
        double under[3], over[3];
        start(under, over);
        slide(*this, under, over, 2, -0.01, mask, ground);
        if (ground || (dz < 0 && stopped[2]))
        {
            start(lo2, hi2);
            const double up = slide(*this, lo2, hi2, 2, step, mask, unused);
            gone2[first] = slide(*this, lo2, hi2, first, d[first], mask, stopped2[first]);
            gone2[1 - first] = slide(*this, lo2, hi2, 1 - first, d[1 - first], mask, stopped2[1 - first]);
            gone2[2] = up + slide(*this, lo2, hi2, 2, dz - up, mask, stopped2[2]);
            if (stopped2[2] && gone2[0] * gone2[0] + gone2[1] * gone2[1] > gone[0] * gone[0] + gone[1] * gone[1] + kEps)
            {
                m.stepped = gone2[2] > kEps;
                for (int i = 0; i < 3; i++)
                {
                    gone[i] = gone2[i];
                    stopped[i] = stopped2[i];
                    lo[i] = lo2[i];
                    hi[i] = hi2[i];
                }
            }
        }
    }
    m.x = x + gone[0];
    m.y = y + gone[1];
    m.z = z + gone[2];
    m.hitX = stopped[0];
    m.hitY = stopped[1];
    m.hitZ = stopped[2];
    if (dz <= 0)
    {
        bool on;
        slide(*this, lo, hi, 2, -0.001, mask, on, &m.groundType);
        m.ground = on;
    }
    return m;
}

bool World::isFree(double x, double y, double z, double sx, double sy, double sz, u32 mask) const
{
    const double lo[3] = {x - sx / 2, y - sy / 2, z}, hi[3] = {x + sx / 2, y + sy / 2, z + sz};
    bool free = true;
    eachBox(*this, lo, hi, mask, [&](const double l[3], const double h[3], u16, Ivec) {
        if (l[0] < hi[0] - kEps && h[0] > lo[0] + kEps && l[1] < hi[1] - kEps && h[1] > lo[1] + kEps && l[2] < hi[2] - kEps && h[2] > lo[2] + kEps)
            free = false;
    });
    return free;
}

DataPtr World::flood(int x, int y, int z, FloodMode mode, u32 mask, int distance, std::size_t limit) const
{
    auto d = std::make_shared<Data>();
    d->kind = DataKind::Cells;
    const u16 same = get(x, y, z);
    const auto fits = [&](u16 id) { return mode == FloodMode::SameType ? id == same : ((types_->maskOf(id) & mask) != 0) == (mode == FloodMode::Matching); };
    struct Cell { i32 x, y, z, distance; };
    std::vector<Cell> found;
    std::unordered_map<u64, std::vector<bool>> seen;
    const auto visit = [&](int a, int b, int c, int away) {
        const Chunk* k = inLimits(a, b, c) ? chunkAt(a, b, c) : nullptr;
        if (!k)
        {
            d->complete = false; // it goes on where nothing is loaded
            return;
        }
        const u32 cell = dims.at(a & (dims.S - 1), b & (dims.S - 1), c & (dims.H - 1));
        std::vector<bool>& s = seen[k->key];
        if (s.empty())
            s.resize(dims.cells);
        if (s[cell] || !fits(k->get(cell)))
            return;
        s[cell] = true;
        if (found.size() >= limit || away > distance)
        {
            d->complete = false;
            return;
        }
        found.push_back({a, b, c, away});
    };
    visit(x, y, z, 0);
    for (std::size_t i = 0; i < found.size(); i++)
    {
        const Cell c = found[i];
        for (int s = 0; s < 6; s++)
            visit(c.x + kDx[s], c.y + kDy[s], c.z + kDz[s], c.distance + 1);
    }
    d->bytes.resize(found.size() * sizeof(Cell));
    if (!found.empty())
        std::copy_n(reinterpret_cast<const u8*>(found.data()), d->bytes.size(), d->bytes.data());
    return d;
}

void World::visible(const double m[16], double x, double y, double z, double distance, std::vector<u32>& slots) const
{
    // a point is inside when w + x, w - x, w + y, w - y and w + z are not negative. The far side is left to `distance`
    double plane[5][4];
    for (int i = 0; i < 4; i++)
    {
        const double cx = m[i * 4], cy = m[i * 4 + 1], cz = m[i * 4 + 2], cw = m[i * 4 + 3];
        plane[0][i] = cw + cx;
        plane[1][i] = cw - cx;
        plane[2][i] = cw + cy;
        plane[3][i] = cw - cy;
        plane[4][i] = cw + cz;
    }
    struct Seen { double away; u32 slot; };
    std::vector<Seen> seen;
    for (const auto& i : chunks_)
    {
        const Chunk& c = *i.second;
        if (!c.hasMesh)
            continue;
        const double lo[3] = {double(c.cx) * dims.S, double(c.cy) * dims.S, double(c.cz) * dims.H};
        const double hi[3] = {lo[0] + dims.S, lo[1] + dims.S, lo[2] + dims.H}, eye[3] = {x, y, z};
        double away = 0;
        for (int k = 0; k < 3; k++)
        {
            const double gap = std::max({lo[k] - eye[k], eye[k] - hi[k], 0.0});
            away += gap * gap;
        }
        if (distance > 0 && away > distance * distance)
            continue;
        bool in = true;
        for (int k = 0; k < 5 && in; k++)
        {
            const double* p = plane[k];
            in = (p[0] > 0 ? hi[0] : lo[0]) * p[0] + (p[1] > 0 ? hi[1] : lo[1]) * p[1] + (p[2] > 0 ? hi[2] : lo[2]) * p[2] + p[3] >= 0;
        }
        if (in)
        {
            double mid = 0;
            for (int k = 0; k < 3; k++)
                mid += ((lo[k] + hi[k]) / 2 - eye[k]) * ((lo[k] + hi[k]) / 2 - eye[k]);
            seen.push_back({mid, c.slot});
        }
    }
    std::sort(seen.begin(), seen.end(), [](const Seen& a, const Seen& b) { return a.away != b.away ? a.away < b.away : a.slot < b.slot; });
    slots.clear();
    for (const Seen& s : seen)
        slots.push_back(s.slot);
}

} // namespace gmvoxel
