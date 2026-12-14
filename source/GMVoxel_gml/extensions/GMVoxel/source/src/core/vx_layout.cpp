// The text that describes a vertex: "x y z | lr:u8n lg:u8n lb:u8n a:u8n | tu tv". docs/MESHES.md lists the names.
#include "vx_core.h"

#include <cstring>

namespace gmvoxel
{

const char* const kLayoutStandard = "x y z | lr:u8n lg:u8n lb:u8n a:u8n | tu tv";
const char* const kLayoutCompact = "x:u16*256+256 y:u16*256+256 | z:u16*128+128 tile:u16 | sky:u8n block:u8n look:u8 extra:u8 | u:u16*1024 v:u16*1024";

namespace
{
const char* const kNames[SrcCount] = {"zero", "x", "y", "z", "wx", "wy", "wz", "nx", "ny", "nz", "u", "v", "tu", "tv", "tx", "ty", "cx", "cy", "tile", "type", "face",
                                      "ao", "sky", "block", "light", "shade", "r", "g", "b", "a", "lr", "lg", "lb", "look", "extra", "lod"};
struct TypeName { const char* name; FieldType type; u32 size; };
const TypeName kTypes[] = {{"f32", TypeF32, 4}, {"u8", TypeU8, 1}, {"u8n", TypeU8N, 1}, {"s8", TypeS8, 1}, {"u16", TypeU16, 2}, {"s16", TypeS16, 2}, {"u32", TypeU32, 4}};
const char* const kBetween = " |,\n\t\r";

// A plain decimal number: the C library's strtod follows the system's language
bool number(const std::string& s, std::size_t& i, float& out)
{
    double v = 0, unit = 1;
    bool any = false, minus = false;
    if (i < s.size() && (s[i] == '-' || s[i] == '+'))
        minus = s[i++] == '-';
    for (; i < s.size() && s[i] >= '0' && s[i] <= '9'; i++, any = true)
        v = v * 10 + (s[i] - '0');
    if (i < s.size() && s[i] == '.')
        for (i++; i < s.size() && s[i] >= '0' && s[i] <= '9'; i++, any = true)
            v += (s[i] - '0') * (unit /= 10);
    out = static_cast<float>(minus ? -v : v);
    return any && v < 1e9;
}
} // namespace

bool Layout::parse(const std::string& s, std::string& error)
{
    text = s;
    fields.clear();
    stride = 0;
    atlasUv = false;
    maxU = 1e9f;
    std::size_t i = 0;
    while (i < s.size())
    {
        if (std::strchr(kBetween, s[i]))
        {
            i++;
            continue;
        }
        const std::size_t start = i;
        while (i < s.size() && !std::strchr(kBetween, s[i]))
            i++;
        const std::string word = s.substr(start, i - start);
        const auto wrong = [&](const std::string& why) {
            error = "vertex layout, \"" + word + "\": " + why;
            return false;
        };
        std::size_t k = word.find_first_of(":*+-");
        const std::string name = word.substr(0, k);
        LayoutField f;
        int source = 0;
        while (source < SrcCount && name != kNames[source])
            source++;
        if (source == SrcCount)
            return wrong("there is no value with the name " + name);
        f.source = static_cast<Source>(source);
        u32 size = 4;
        if (k != std::string::npos && word[k] == ':')
        {
            const std::size_t e = word.find_first_of("*+-", k);
            const std::string type = word.substr(k + 1, e == std::string::npos ? e : e - k - 1);
            const TypeName* t = nullptr;
            for (const TypeName& n : kTypes)
                if (type == n.name)
                    t = &n;
            if (!t)
                return wrong("the types are f32, u8, u8n, s8, u16, s16 and u32");
            f.type = t->type;
            size = t->size;
            k = e;
        }
        if (k != std::string::npos && word[k] == '*')
        {
            k++;
            if (!number(word, k, f.scale))
                return wrong("a number is missing after *");
        }
        if (k != std::string::npos && k < word.size() && !number(word, k, f.add))
            return wrong("a number is missing after +");
        if (k != std::string::npos && k < word.size())
            return wrong("write name:type*number+number");
        if (stride % size)
            return wrong("a value of " + std::to_string(size) + " bytes has to start at a multiple of " + std::to_string(size) + ": put the small ones together");
        f.offset = stride;
        stride += size;
        if (f.source == SrcTU || f.source == SrcTV || f.source == SrcCX || f.source == SrcCY)
            atlasUv = true;
        if (f.source == SrcU || f.source == SrcV)
        {
            const float most = f.type == TypeU8 ? 255.f : f.type == TypeU8N ? 1.f : f.type == TypeS8 ? 127.f : f.type == TypeU16 ? 65535.f : f.type == TypeS16 ? 32767.f : 1e9f;
            if (f.scale > 0 && (most - f.add) / f.scale < maxU)
                maxU = (most - f.add) / f.scale;
        }
        fields.push_back(f);
        if (stride > 256)
            return wrong("a vertex can have 256 bytes at most");
    }
    if (fields.empty())
    {
        error = "the vertex layout is empty";
        return false;
    }
    if (stride % 4)
    {
        error = "a vertex needs a multiple of 4 bytes, this one has " + std::to_string(stride) + ": fill up with zero:u8";
        return false;
    }
    return true;
}

} // namespace gmvoxel
