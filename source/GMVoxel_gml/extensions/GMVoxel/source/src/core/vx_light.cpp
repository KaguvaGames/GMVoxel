// Light that spreads: two levels from 0 to 15 per cell, from the sky and from blocks that give light.
//
// A cell that light enters loses max(1, filter of its block); sky light of 15 going straight down through clear blocks loses
// nothing. The light of a world is the largest solution of these rules, so it doesn't depend on the order in which blocks and
// chunks came: the tests compare it with a slow calculation that only knows the rules.
//
// Changed cells: first everything that may have got its light through them goes dark, then the light around the dark part
// flows back in. New chunks: the sky comes down their columns, then light crosses their sides in both directions.
#include "vx_core.h"

#include <algorithm>
#include <cstring>

namespace gmvoxel
{

void Lighter::own(Snap& s) const
{
    if (!s.cloned)
    {
        s.lightBefore = s.light;
        s.uniformBefore = s.uniformLight;
        s.cloned = true;
        s.light = s.lightBefore ? std::make_shared<Light>(*s.lightBefore) : std::make_shared<Light>(d_.cells, s.uniformLight);
    }
    else if (!s.light)
        s.light = std::make_shared<Light>(d_.cells, s.uniformLight);
}

template <int C>
void Lighter::put(u32 s, u32 c, int level)
{
    Snap& n = s_[s];
    own(n);
    u8& v = (*n.light)[c];
    v = static_cast<u8>(C ? (v & 15) | level << 4 : (v & 0xF0) | level);
}

bool Lighter::next(u32& s, u32& c, int side)
{
    const int S = d_.S, H = d_.H;
    int x = d_.x(c), y = d_.y(c), z = d_.z(c);
    x += kDx[side];
    y += kDy[side];
    z += kDz[side];
    if (x >= 0 && x < S && y >= 0 && y < S && z >= 0 && z < H)
    {
        c = d_.at(x, y, z);
        return true;
    }
    const i32 n = s_[s].nb[kSideNb[side]];
    if (n < 0)
    {
        escaped += n == -2;
        return false;
    }
    if (s_[static_cast<u32>(n)].unlit)
        return false;
    s = static_cast<u32>(n);
    c = d_.at(x & (S - 1), y & (S - 1), z & (H - 1));
    return true;
}

template <int C>
int Lighter::flow(int level, int side, int filter) const
{
    if (filter >= 15)
        return 0;
    if constexpr (C != 0)
        if (level == 15 && side == kBottom && filter == 0)
            return 15;
    const int lost = filter > 1 ? filter : 1;
    return level > lost ? level - lost : 0;
}

bool Lighter::openTop(u32 s, u32 c) const
{
    if (!sky_ || d_.z(c) != d_.H - 1)
        return false;
    const i32 n = s_[s].nb[kSideNb[kTop]];
    return n == -1 || (n >= 0 && s_[static_cast<u32>(n)].unlit);
}

template <int C>
void Lighter::takeOut(u32 s, u32 c)
{
    const int l = level<C>(s, c);
    if (l > 0)
    {
        put<C>(s, c, 0);
        remove_.push_back({s, c, static_cast<u32>(l)});
    }
    again_.push_back({s, c, 0});
}

template <int C>
void Lighter::seedEdits()
{
    const int S = d_.S, H = d_.H;
    for (u32 s = 0; s < s_.size(); s++)
    {
        const Snap& n = s_[s];
        if (n.unlit || n.fresh)
            continue;
        for (const u32 c : n.relight)
            takeOut<C>(s, c);
        for (int side = 0; side < 6; side++)
        {
            if (!(n.relightSides >> side & 1))
                continue;
            const int x0 = side == 0 ? S - 1 : 0, x1 = side == 1 ? 0 : S - 1;
            const int y0 = side == 2 ? S - 1 : 0, y1 = side == 3 ? 0 : S - 1;
            const int z0 = side == 4 ? H - 1 : 0, z1 = side == 5 ? 0 : H - 1;
            for (int z = z0; z <= z1; z++)
                for (int y = y0; y <= y1; y++)
                    for (int x = x0; x <= x1; x++)
                        takeOut<C>(s, d_.at(x, y, z));
        }
    }
}

template <int C>
bool Lighter::runRemove(const std::function<bool()>& yield)
{
    while (removeAt_ < remove_.size())
    {
        const Entry e = remove_[removeAt_++];
        for (int side = 0; side < 6; side++)
        {
            u32 s = e.snap, c = e.cell;
            if (!next(s, c, side))
                continue;
            const int l = level<C>(s, c);
            if (l == 0)
                continue;
            if (l <= flow<C>(static_cast<int>(e.level), side, filterAt(s, c)))
            {
                put<C>(s, c, 0);
                remove_.push_back({s, c, static_cast<u32>(l)});
                if (C ? openTop(s, c) : t_.light[s_[s].get(c)] > 0)
                    again_.push_back({s, c, 0});
            }
            else
                add_.push_back({s, c, 0});
        }
        if ((removeAt_ & 1023) == 0 && yield())
            return false;
    }
    remove_.clear();
    removeAt_ = 0;
    return true;
}

template <int C>
void Lighter::refill()
{
    for (const Entry& e : again_)
    {
        const int f = filterAt(e.snap, e.cell);
        int best = C ? (openTop(e.snap, e.cell) ? flow<C>(15, kBottom, f) : 0) : t_.light[s_[e.snap].get(e.cell)];
        for (int side = 0; side < 6; side++)
        {
            u32 s = e.snap, c = e.cell;
            if (next(s, c, side))
                best = std::max(best, flow<C>(level<C>(s, c), side ^ 1, f));
        }
        if (best > level<C>(e.snap, e.cell))
            put<C>(e.snap, e.cell, best);
        if (best > 0)
            add_.push_back({e.snap, e.cell, 0});
    }
    again_.clear();
}

template <int C>
bool Lighter::runAdd(const std::function<bool()>& yield)
{
    while (addAt_ < add_.size())
    {
        const Entry e = add_[addAt_++];
        const int l = level<C>(e.snap, e.cell);
        if (l > 0)
            for (int side = 0; side < 6; side++)
            {
                u32 s = e.snap, c = e.cell;
                if (!next(s, c, side))
                    continue;
                const int to = flow<C>(l, side, filterAt(s, c));
                if (to > level<C>(s, c))
                {
                    put<C>(s, c, to);
                    add_.push_back({s, c, 0});
                }
            }
        if ((addAt_ & 1023) == 0 && yield())
            return false;
    }
    add_.clear();
    addAt_ = 0;
    return true;
}

void Lighter::freshSky(u32 s)
{
    Snap& n = s_[s];
    const int S = d_.S, H = d_.H;
    const i32 up = n.nb[kSideNb[kTop]];
    const Snap* above = up >= 0 && !s_[static_cast<u32>(up)].unlit ? &s_[static_cast<u32>(up)] : nullptr;
    const bool clear = !n.blocks && t_.filter[n.uniform] == 0;
    if (clear && !n.cloned && (!above || (!above->light && above->uniformLight >> 4 == 15)))
    {
        own(n);
        n.light.reset();
        n.uniformLight = static_cast<u8>(0xF0 | n.uniformBefore);
        return;
    }
    if (!n.blocks && t_.filter[n.uniform] >= 15)
        return;
    own(n);
    std::vector<u8>& light = *n.light;
    std::vector<int> low(static_cast<std::size_t>(S * S), H);
    for (int y = 0; y < S; y++)
        for (int x = 0; x < S; x++)
        {
            const int from = above ? above->lightAt(d_.at(x, y, 0)) >> 4 : 15;
            int z = H - 1;
            if (from == 15)
                for (; z >= 0; z--)
                {
                    const u32 c = d_.at(x, y, z);
                    if (filterAt(s, c))
                        break;
                    light[c] = static_cast<u8>(light[c] | 0xF0);
                }
            low[static_cast<std::size_t>(y * S + x)] = z + 1;
            if (z < 0)
                continue;
            const u32 c = d_.at(x, y, z);
            const int l = flow<1>(from, kBottom, filterAt(s, c));
            if (l > light[c] >> 4)
            {
                put<1>(s, c, l);
                add_.push_back({s, c, 0});
            }
        }
    // only the cells beside a lower level have something to give
    for (int y = 0; y < S; y++)
        for (int x = 0; x < S; x++)
        {
            const int mine = low[static_cast<std::size_t>(y * S + x)];
            int most = mine;
            if (x > 0) most = std::max(most, low[static_cast<std::size_t>(y * S + x - 1)]);
            if (x < S - 1) most = std::max(most, low[static_cast<std::size_t>(y * S + x + 1)]);
            if (y > 0) most = std::max(most, low[static_cast<std::size_t>((y - 1) * S + x)]);
            if (y < S - 1) most = std::max(most, low[static_cast<std::size_t>((y + 1) * S + x)]);
            for (int z = mine; z < most; z++)
                add_.push_back({s, d_.at(x, y, z), 0});
        }
}

void Lighter::freshBlock(u32 s)
{
    const Snap& n = s_[s];
    if (!t_.anyLight || (!n.blocks && !t_.light[n.uniform]))
        return;
    for (u32 c = 0; c < d_.cells; c++)
    {
        const int l = t_.light[n.get(c)];
        if (l > level<0>(s, c))
        {
            put<0>(s, c, l);
            add_.push_back({s, c, 0});
        }
    }
}

template <int C>
void Lighter::borders(u32 s)
{
    const int S = d_.S, H = d_.H;
    for (int side = 0; side < 6; side++)
    {
        const int x0 = side == 0 ? S - 1 : 0, x1 = side == 1 ? 0 : S - 1;
        const int y0 = side == 2 ? S - 1 : 0, y1 = side == 3 ? 0 : S - 1;
        const int z0 = side == 4 ? H - 1 : 0, z1 = side == 5 ? 0 : H - 1;
        for (int z = z0; z <= z1; z++)
            for (int y = y0; y <= y1; y++)
                for (int x = x0; x <= x1; x++)
                {
                    const u32 mine = d_.at(x, y, z);
                    u32 o = s, c = mine;
                    if (!next(o, c, side))
                        goto nextSide;
                    const int a = level<C>(s, mine), b = level<C>(o, c);
                    if (flow<C>(a, side, filterAt(o, c)) > b)
                        add_.push_back({s, mine, 0});
                    else if (flow<C>(b, side ^ 1, filterAt(s, mine)) > a)
                        add_.push_back({o, c, 0});
                }
    nextSide:;
    }
}

void Lighter::compare(Snap& s) const
{
    if (!s.cloned)
        return;
    const Light* now = s.light.get();
    const Light* old = s.lightBefore.get();
    u64 places = 0; // bit (x + y * 4 + z * 16), each 1 = near the low side, 2 = near the high side, 3 = both
    const int S = d_.S, H = d_.H;
    for (int z = 0; z < H; z++)
    {
        const u32 row = d_.at(0, 0, z), n = static_cast<u32>(S * S);
        if (now && old && std::memcmp(now->data() + row, old->data() + row, n) == 0)
            continue;
        const int pz = (z < margin_ ? 1 : 0) | (z >= H - margin_ ? 2 : 0);
        for (u32 i = 0; i < n; i++)
        {
            if ((now ? (*now)[row + i] : s.uniformLight) == (old ? (*old)[row + i] : s.uniformBefore))
                continue;
            const int x = d_.x(i), y = d_.y(i);
            const int px = (x < margin_ ? 1 : 0) | (x >= S - margin_ ? 2 : 0), py = (y < margin_ ? 1 : 0) | (y >= S - margin_ ? 2 : 0);
            places |= u64(1) << (px + py * 4 + pz * 16);
        }
    }
    if (!places)
    {
        s.light = s.lightBefore;
        s.uniformLight = s.uniformBefore;
        s.cloned = false;
        return;
    }
    s.lightChanged = true;
    for (int p = 0; p < 64; p++)
        if (places >> p & 1)
            for (int z = -1; z <= 1; z++)
                for (int y = -1; y <= 1; y++)
                    for (int x = -1; x <= 1; x++)
                    {
                        const auto in = [](int d, int bits) { return d == 0 || (d < 0 ? (bits & 1) : (bits & 2)) != 0; };
                        if (in(x, p & 3) && in(y, p >> 2 & 3) && in(z, p >> 4))
                            s.touched |= 1u << nbIndex(x, y, z);
                    }
    // a chunk in full daylight, or in the dark, needs no array
    if (s.light)
    {
        const Light& v = *s.light;
        if (std::memcmp(v.data(), v.data() + 1, v.size() - 1) == 0)
        {
            s.uniformLight = v[0];
            s.light.reset();
        }
    }
}

bool Lighter::step(const std::function<bool()>& yield)
{
    for (;;)
    {
        switch (phase_)
        {
        case 0:
            for (u32 i = 0; i < s_.size(); i++)
                if (s_[i].fresh)
                    fresh_.push_back(i);
            std::stable_sort(fresh_.begin(), fresh_.end(), [this](u32 a, u32 b) { return s_[a].cz > s_[b].cz; });
            if (sky_)
                seedEdits<1>();
            phase_++;
            break;
        case 1:
            if (!runRemove<1>(yield))
                return false;
            refill<1>();
            phase_++;
            break;
        case 2:
            if (!runAdd<1>(yield))
                return false;
            seedEdits<0>();
            phase_++;
            break;
        case 3:
            if (!runRemove<0>(yield))
                return false;
            refill<0>();
            phase_++;
            break;
        case 4:
            if (!runAdd<0>(yield))
                return false;
            at_ = 0;
            phase_++;
            break;
        case 5:
            while (sky_ && at_ < fresh_.size())
            {
                freshSky(fresh_[at_++]);
                if (yield())
                    return false;
            }
            at_ = 0;
            phase_++;
            break;
        case 6:
            while (sky_ && at_ < fresh_.size())
            {
                borders<1>(fresh_[at_++]);
                if (yield())
                    return false;
            }
            phase_++;
            break;
        case 7:
            if (!runAdd<1>(yield))
                return false;
            for (const u32 f : fresh_)
                freshBlock(f);
            if (t_.anyLight)
                for (const u32 f : fresh_)
                    borders<0>(f);
            phase_++;
            break;
        case 8:
            if (!runAdd<0>(yield))
                return false;
            at_ = 0;
            phase_++;
            break;
        case 9:
            while (at_ < s_.size())
            {
                compare(s_[at_++]);
                if ((at_ & 15) == 0 && yield())
                    return false;
            }
            phase_++;
            break;
        default:
            return true;
        }
    }
}

} // namespace gmvoxel
