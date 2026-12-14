// Packed chunks, worlds, clips and change lists: docs/FORMAT.md describes every byte. Nothing that is read is trusted: the
// data may come from another player.
#include "vx_core.h"

#include "gmvoxel_miniz.h"

#include <algorithm>
#include <cstring>

namespace gmvoxel
{

namespace
{

constexpr u8 kVersion = 1;

void u32le(std::vector<u8>& o, u32 v)
{
    for (int i = 0; i < 4; i++)
        o.push_back(static_cast<u8>(v >> (8 * i)));
}
void varint(std::vector<u8>& o, u32 v)
{
    for (; v > 127; v >>= 7)
        o.push_back(static_cast<u8>(v | 128));
    o.push_back(static_cast<u8>(v));
}
u32 zigzag(i32 v) { return static_cast<u32>(v) << 1 ^ static_cast<u32>(v >> 31); }
i32 unzigzag(u32 v) { return static_cast<i32>(v >> 1 ^ (0u - (v & 1))); }

struct Reader
{
    const u8* p;
    std::size_t n, at = 0;
    bool bad = false;

    u8 byte()
    {
        if (at >= n)
        {
            bad = true;
            return 0;
        }
        return p[at++];
    }
    u32 u32le()
    {
        u32 v = 0;
        for (int i = 0; i < 4; i++)
            v |= static_cast<u32>(byte()) << (8 * i);
        return v;
    }
    u32 varint()
    {
        u32 v = 0;
        for (int shift = 0; shift < 35; shift += 7)
        {
            const u8 b = byte();
            v |= static_cast<u32>(b & 127) << shift;
            if (b < 128)
                return v;
        }
        bad = true;
        return 0;
    }
};

bool damaged(const char* what)
{
    fail(BadData, what);
    return false;
}

// method (0 = as it is, 1 = zlib), 3 zeros, size, packed size, bytes
void squeeze(const std::vector<u8>& raw, std::vector<u8>& out)
{
    std::vector<u8> packed(raw.size() + 64);
    const int flags = TDEFL_WRITE_ZLIB_HEADER | 128; // 128 = how long it searches, zlib's level 6
    const std::size_t n = raw.size() < 24 ? 0 : tdefl_compress_mem_to_mem(packed.data(), packed.size(), raw.data(), raw.size(), flags);
    const bool zlib = n > 0 && n < raw.size();
    out.push_back(zlib ? 1 : 0);
    out.insert(out.end(), 3, u8(0));
    u32le(out, static_cast<u32>(raw.size()));
    u32le(out, static_cast<u32>(zlib ? n : raw.size()));
    const std::vector<u8>& from = zlib ? packed : raw;
    out.insert(out.end(), from.begin(), from.begin() + static_cast<std::ptrdiff_t>(zlib ? n : raw.size()));
}

bool expand(Reader& r, std::size_t most, std::vector<u8>& raw)
{
    const u8 method = r.byte();
    r.byte();
    r.byte();
    r.byte();
    const u32 size = r.u32le(), packed = r.u32le();
    if (r.bad || method > 1 || packed > r.n - r.at || size > most || (!method && size != packed) || size > packed * u64(1040) + 64) // deflate can't do more: no large memory for a few false bytes
        return damaged("damaged: the sizes don't fit");
    raw.resize(size);
    if (!method)
        raw.assign(r.p + r.at, r.p + r.at + packed);
    else if (tinfl_decompress_mem_to_mem(raw.data(), size, r.p + r.at, packed, TINFL_FLAG_PARSE_ZLIB_HEADER) != size)
        return damaged("damaged: the compressed part can't be read");
    r.at += packed;
    return true;
}

// Block types: how many different ones, the ones, and for every cell which of them, in 1, 2, 4, 8 or 16 bits
template <class Get>
void blocksOut(u32 count, Get&& get, std::vector<u8>& raw)
{
    std::vector<i32> place(65536, -1);
    std::vector<u16> ids;
    for (u32 i = 0; i < count; i++)
    {
        const u16 id = get(i);
        if (place[id] < 0)
        {
            place[id] = static_cast<i32>(ids.size());
            ids.push_back(id);
        }
    }
    varint(raw, static_cast<u32>(ids.size()));
    for (const u16 id : ids)
        varint(raw, id);
    if (ids.size() == 1)
        return;
    const u32 bits = ids.size() <= 2 ? 1 : ids.size() <= 4 ? 2 : ids.size() <= 16 ? 4 : ids.size() <= 256 ? 8 : 16;
    const std::size_t at = raw.size();
    raw.resize(at + (static_cast<std::size_t>(count) * bits + 7) / 8, 0);
    u8* p = raw.data() + at;
    for (u32 i = 0; i < count; i++)
    {
        const auto v = static_cast<u32>(place[get(i)]);
        if (bits == 16)
        {
            p[i * 2] = static_cast<u8>(v);
            p[i * 2 + 1] = static_cast<u8>(v >> 8);
        }
        else
            p[static_cast<std::size_t>(i) * bits / 8] |= static_cast<u8>(v << (i * bits & 7));
    }
}

bool blocksIn(const std::vector<u8>& raw, u32 count, bool& uniform, u16& id, std::vector<u16>& v)
{
    Reader r{raw.data(), raw.size()};
    const u32 kinds = r.varint();
    if (r.bad || kinds == 0 || kinds > kMaxTypes || kinds > count)
        return damaged("damaged: the list of block types");
    std::vector<u16> ids(kinds);
    for (u16& k : ids)
    {
        const u32 x = r.varint();
        if (r.bad || x >= kMaxTypes)
            return damaged("damaged: a block type that can't be");
        k = static_cast<u16>(x);
    }
    uniform = kinds == 1;
    id = ids[0];
    if (uniform)
        return true;
    const u32 bits = kinds <= 2 ? 1 : kinds <= 4 ? 2 : kinds <= 16 ? 4 : kinds <= 256 ? 8 : 16;
    if (raw.size() - r.at != (static_cast<std::size_t>(count) * bits + 7) / 8)
        return damaged("damaged: blocks are missing");
    const u8* p = raw.data() + r.at;
    v.resize(count);
    for (u32 i = 0; i < count; i++)
    {
        const u32 k = bits == 16 ? static_cast<u32>(p[i * 2] | p[i * 2 + 1] << 8) : static_cast<u32>(p[static_cast<std::size_t>(i) * bits / 8] >> (i * bits & 7)) & ((1u << bits) - 1);
        if (k >= kinds)
            return damaged("damaged: a block that isn't in the list of types");
        v[i] = ids[k];
    }
    return true;
}

std::size_t mostBytes(std::size_t cells) { return cells * 2 + 5 + 3 * std::min<std::size_t>(cells, 65536); }
u8 dimsByte(int sb, int hb) { return static_cast<u8>(sb | hb << 4); }

bool head(Reader& r, const char* magic, const char* what)
{
    for (int i = 0; i < 4; i++)
        if (r.byte() != static_cast<u8>(magic[i]))
        {
            fail(BadData, std::string("this is not ") + what);
            return false;
        }
    const u8 version = r.byte();
    if (r.bad || version != kVersion)
    {
        fail(BadData, std::string(what) + " of a version this GMVoxel doesn't know");
        return false;
    }
    return true;
}

} // namespace

void packChunk(const Dims& d, int cx, int cy, int cz, const Blocks* b, u16 uniform, std::vector<u8>& out)
{
    for (const char m : {'G', 'M', 'V', 'C'})
        out.push_back(static_cast<u8>(m));
    out.push_back(kVersion);
    out.push_back(dimsByte(d.sb, d.hb));
    out.insert(out.end(), 2, u8(0));
    u32le(out, static_cast<u32>(cx));
    u32le(out, static_cast<u32>(cy));
    u32le(out, static_cast<u32>(cz));
    std::vector<u8> raw;
    if (b)
        blocksOut(d.cells, [b](u32 i) { return b->v[i]; }, raw);
    else
        blocksOut(1, [uniform](u32) { return uniform; }, raw);
    squeeze(raw, out);
}

std::size_t unpackChunk(const Dims& d, const u8* p, std::size_t n, PackedChunk& out)
{
    Reader r{p, n};
    if (!head(r, "GMVC", "a packed chunk"))
        return 0;
    const u8 dims = r.byte();
    r.byte();
    r.byte();
    out.cx = static_cast<i32>(r.u32le());
    out.cy = static_cast<i32>(r.u32le());
    out.cz = static_cast<i32>(r.u32le());
    if (r.bad)
        return damaged("damaged: the chunk is cut off"), 0;
    if (dims != dimsByte(d.sb, d.hb))
        return fail(BadData, "this chunk is of " + std::to_string(1 << (dims & 15)) + " x " + std::to_string(1 << (dims >> 4)) + " blocks, the world has other chunks"), 0;
    const int mostXY = kLimitXY >> d.sb, mostZ = kLimitZ >> d.hb;
    if (out.cx < -mostXY || out.cx > mostXY || out.cy < -mostXY || out.cy > mostXY || out.cz < -mostZ || out.cz > mostZ)
        return damaged("damaged: a chunk outside the world"), 0;
    std::vector<u8> raw;
    if (!expand(r, mostBytes(d.cells), raw) || !blocksIn(raw, d.cells, out.uniform, out.id, out.v))
        return 0;
    return r.at;
}

void packWorldHeader(const Dims& d, u32 count, std::vector<u8>& out)
{
    for (const char m : {'G', 'M', 'V', 'W'})
        out.push_back(static_cast<u8>(m));
    out.push_back(kVersion);
    out.push_back(dimsByte(d.sb, d.hb));
    out.insert(out.end(), 2, u8(0));
    u32le(out, count);
}

bool unpackWorld(const Dims& d, const u8* p, std::size_t n, const std::function<void(PackedChunk&&)>& put, std::size_t& count)
{
    for (int pass = 0; pass < 2; pass++) // first only look: a damaged world changes nothing
    {
        Reader r{p, n};
        if (!head(r, "GMVW", "a packed world"))
            return false;
        r.byte();
        r.byte();
        r.byte();
        const u32 chunks = r.u32le();
        if (r.bad)
            return damaged("damaged: the world is cut off");
        for (u32 i = 0; i < chunks; i++)
        {
            PackedChunk c;
            const std::size_t used = unpackChunk(d, p + r.at, n - r.at, c);
            if (!used)
                return false;
            r.at += used;
            if (pass)
                put(std::move(c));
        }
        count = chunks;
    }
    return true;
}

void packClip(const Clip& c, std::vector<u8>& out)
{
    for (const char m : {'G', 'M', 'V', 'K'})
        out.push_back(static_cast<u8>(m));
    out.push_back(kVersion);
    out.insert(out.end(), 3, u8(0));
    u32le(out, static_cast<u32>(c.w));
    u32le(out, static_cast<u32>(c.h));
    u32le(out, static_cast<u32>(c.d));
    std::vector<u8> raw;
    blocksOut(static_cast<u32>(c.v.size()), [&c](u32 i) { return c.v[i]; }, raw);
    squeeze(raw, out);
}

bool unpackClip(const u8* p, std::size_t n, Clip& out)
{
    Reader r{p, n};
    if (!head(r, "GMVK", "a packed clip"))
        return false;
    r.byte();
    r.byte();
    r.byte();
    const u32 w = r.u32le(), h = r.u32le(), d = r.u32le();
    if (r.bad || !w || !h || !d || w > 4096 || h > 4096 || d > 4096 || static_cast<u64>(w) * h * d > 64u << 20)
        return damaged("damaged: the size of the clip");
    out.w = static_cast<int>(w);
    out.h = static_cast<int>(h);
    out.d = static_cast<int>(d);
    const u32 cells = w * h * d;
    std::vector<u8> raw;
    bool uniform = false;
    u16 id = 0;
    if (!expand(r, mostBytes(cells), raw) || !blocksIn(raw, cells, uniform, id, out.v))
        return false;
    if (uniform)
        out.v.assign(cells, id);
    return true;
}

void packChanges(const Changes& c, std::vector<u8>& out)
{
    const Dims d(c.S, c.H);
    for (const char m : {'G', 'M', 'V', 'D'})
        out.push_back(static_cast<u8>(m));
    out.push_back(kVersion);
    out.push_back(dimsByte(d.sb, d.hb));
    out.insert(out.end(), 2, u8(0));
    std::vector<u8> raw;
    varint(raw, static_cast<u32>(c.parts.size()));
    for (const ChangePart& p : c.parts)
    {
        varint(raw, zigzag(p.cx));
        varint(raw, zigzag(p.cy));
        varint(raw, zigzag(p.cz));
        varint(raw, static_cast<u32>(p.cell.size()));
        u32 last = 0;
        for (const u32 k : p.cell)
        {
            varint(raw, k - last);
            last = k;
        }
        for (const u16 v : p.before)
            varint(raw, v);
        for (const u16 v : p.after)
            varint(raw, v);
    }
    squeeze(raw, out);
}

bool unpackChanges(const u8* p, std::size_t n, Changes& out)
{
    Reader r{p, n};
    if (!head(r, "GMVD", "a packed change list"))
        return false;
    const u8 dims = r.byte();
    r.byte();
    r.byte();
    if (r.bad || (dims & 15) > 5 || (dims & 15) < 3 || dims >> 4 > 8 || dims >> 4 < 3)
        return damaged("damaged: the size of the chunks");
    const Dims d(1 << (dims & 15), 1 << (dims >> 4));
    out.S = d.S;
    out.H = d.H;
    std::vector<u8> raw;
    if (!expand(r, 256u << 20, raw))
        return false;
    Reader q{raw.data(), raw.size()};
    const u32 parts = q.varint();
    const int mostXY = kLimitXY >> d.sb, mostZ = kLimitZ >> d.hb;
    for (u32 i = 0; i < parts && !q.bad; i++)
    {
        ChangePart c;
        c.cx = unzigzag(q.varint());
        c.cy = unzigzag(q.varint());
        c.cz = unzigzag(q.varint());
        const u32 cells = q.varint();
        if (q.bad || cells > d.cells || cells > raw.size() || c.cx < -mostXY || c.cx > mostXY || c.cy < -mostXY || c.cy > mostXY || c.cz < -mostZ || c.cz > mostZ)
            return damaged("damaged: a changed chunk that can't be");
        u32 at = 0;
        for (u32 k = 0; k < cells; k++)
        {
            const u32 by = q.varint();
            if (q.bad || by >= d.cells || (at += by) >= d.cells || (k && !by))
                return damaged("damaged: a changed block that can't be");
            c.cell.push_back(at);
        }
        for (std::vector<u16>* to : {&c.before, &c.after})
            for (u32 k = 0; k < cells; k++)
            {
                const u32 v = q.varint();
                if (q.bad || v >= kMaxTypes)
                    return damaged("damaged: a block type that can't be");
                to->push_back(static_cast<u16>(v));
            }
        out.count += cells;
        out.parts.push_back(std::move(c));
    }
    return q.bad ? damaged("damaged: the change list is cut off") : true;
}

u64 hash64(const void* p, std::size_t n, u64 seed)
{
    const auto* b = static_cast<const u8*>(p);
    u64 h = 0xcbf29ce484222325ull ^ seed; // FNV-1a
    for (std::size_t i = 0; i < n; i++)
        h = (h ^ b[i]) * 0x100000001b3ull;
    return h;
}

} // namespace gmvoxel
