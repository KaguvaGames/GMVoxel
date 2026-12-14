// GMVoxel's engine. No GameMaker code here: src/native has the functions GML calls, tests/core_test.cpp runs it alone.
//
// Who touches what:
//  - The game's thread owns World: blocks are read and changed there, at once.
//  - Light and meshes are made by one job at a time per world (vx_job.cpp), on GMJobs' threads or in slices on the game's
//    thread. A job works on arrays it shares with the world. A shared array is never changed: the world copies it before the
//    next write (Blocks::pins), and the job writes light into copies that the world takes over when the job has ended.
//
// All results are the same on every processor: whole numbers wherever possible, floats only with + - * / and sqrt, and the
// library is compiled with -ffp-contract=off.
#pragma once

#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace gmvoxel
{

using u8 = std::uint8_t;
using u16 = std::uint16_t;
using u32 = std::uint32_t;
using u64 = std::uint64_t;
using i32 = std::int32_t;
using i64 = std::int64_t;

enum Error : i32
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    OutOfRange = -4,
    NoChunk = -5,
    BadData = -6,
    BufferTooSmall = -7,
    Busy = -8,
    WrongKind = -9
};

// The last error of the game's thread
i32 fail(i32 code, std::string message);
void succeed();
i32 lastErrorCode();
const std::string& lastError();

// ---------------------------------------------------------------------------------------------------------------------
// Sides: +x, -x, +y, -y, +z (top), -z (bottom). The opposite of side s is s ^ 1
// ---------------------------------------------------------------------------------------------------------------------

constexpr int kDx[6] = {1, -1, 0, 0, 0, 0};
constexpr int kDy[6] = {0, 0, 1, -1, 0, 0};
constexpr int kDz[6] = {0, 0, 0, 0, 1, -1};
constexpr int kTop = 4, kBottom = 5;

// Neighbours of a chunk: (dx + 1) + (dy + 1) * 3 + (dz + 1) * 9; 13 is the chunk itself
constexpr int nbIndex(int dx, int dy, int dz) { return (dx + 1) + (dy + 1) * 3 + (dz + 1) * 9; }
constexpr int kSideNb[6] = {nbIndex(1, 0, 0), nbIndex(-1, 0, 0), nbIndex(0, 1, 0), nbIndex(0, -1, 0), nbIndex(0, 0, 1), nbIndex(0, 0, -1)};

// ---------------------------------------------------------------------------------------------------------------------
// Block types and shapes
// ---------------------------------------------------------------------------------------------------------------------

enum Render : u8 { RenderNone = 0, RenderOpaque = 1, RenderCutout = 2, RenderTransparent = 3 };
constexpr int kLayers = 3; // opaque, cutout, transparent

enum TypeField : i32
{
    FieldRender = 0,
    FieldShape = 1,
    FieldTileRight = 2, // +x; then -x, +y, -y, +z, -z
    FieldTileTop = 6,
    FieldTileBottom = 7,
    FieldMask = 8,
    FieldFilter = 9,
    FieldLight = 10,
    FieldCullSame = 11,
    FieldAo = 12,
    FieldExtra = 13,
    FieldColor = 14,
    FieldAlpha = 15,
    FieldDrop = 16,
    FieldCount = 17
};

struct TypeInfo
{
    u8 render = RenderOpaque;
    i32 shape = 0;                // 0 = the whole cube
    std::array<u16, 6> tile{};
    u32 mask = 1;                 // for ray casts, boxes and floods
    u8 filter = 15;               // light lost on the way through; 15 = no light comes through
    u8 light = 0;                 // light it gives
    bool cullSame = true;         // no faces between two of the same type
    bool ao = true;               // darkens corners beside it
    u8 extra = 0;                 // for the game's shader
    u8 r = 255, g = 255, b = 255, a = 255;
    u8 drop = 0;                  // sixteenths of a block that the top is lower when nothing of the same type is above
};

struct Box
{
    double x0 = 0, y0 = 0, z0 = 0, x1 = 1, y1 = 1, z1 = 1;
};

struct ShapeQuad
{
    float x[4], y[4], z[4], u[4], v[4]; // clockwise seen from its front
    i32 slot = 0;                       // which of the type's six tiles
    i32 cull = -1;                      // hidden when the neighbour on this side covers it; -1 = never
};

struct Shape
{
    std::vector<ShapeQuad> quads;
    std::vector<Box> boxes; // what boxes and rays hit
    u8 covers = 0;          // bit per side that it fills completely
    u8 matches = 0;         // bit per side that looks the same as the opposite one: hidden between two of the same type
};

// Bits in Types::props
enum Prop : u8
{
    PropSolidCube = 1, // hides the faces against it and stops smooth light
    PropAo = 2,
    PropVisible = 4,
    PropShape = 8,     // drawn from its shape's quads
    PropCovers = 16,   // a shape that fills at least one side
    PropHidden = 32    // beyond the edge of what is loaded: hides faces, darkens nothing
};

constexpr u32 kMaxTypes = 65535;      // ids 0 to 65534
constexpr u16 kHiddenId = 65535;      // only inside the mesher

// Jobs keep the Types they started with; the world makes a copy before it changes shared ones
struct Types
{
    int pins = 0;
    std::vector<TypeInfo> info;                  // ids past the end look like defaultType()
    std::vector<std::shared_ptr<const Shape>> shapes; // [0] is the cube, without quads
    std::vector<u8> props, filter, light;        // [65536] each
    bool anyLight = false;

    Types();
    TypeInfo get(u32 id) const;
    void set(u32 id, const TypeInfo& t);
    void refresh(u32 id);
    const Shape* shapeOf(u32 id) const; // nullptr = cube
    u32 maskOf(u32 id) const { return id == 0 ? 0 : id < info.size() ? info[id].mask : 1; }
};

TypeInfo defaultType(u32 id);

// ---------------------------------------------------------------------------------------------------------------------
// Chunks
// ---------------------------------------------------------------------------------------------------------------------

struct Dims
{
    int sb = 5, hb = 5; // log2 of size and height
    int S = 32, H = 32;
    u32 cells = 32768;

    Dims() = default;
    Dims(int size, int height);
    u32 at(int x, int y, int z) const { return static_cast<u32>(x | y << sb | z << (2 * sb)); }
    int x(u32 c) const { return static_cast<int>(c & static_cast<u32>(S - 1)); }
    int y(u32 c) const { return static_cast<int>(c >> sb & static_cast<u32>(S - 1)); }
    int z(u32 c) const { return static_cast<int>(c >> (2 * sb)); }
};

struct Blocks
{
    int pins = 0; // jobs that read it. Only the game's thread looks at this
    std::vector<u16> v;
};
using BlocksPtr = std::shared_ptr<Blocks>;

using Light = std::vector<u8>; // sky << 4 | block
using LightPtr = std::shared_ptr<Light>;

struct Chunk
{
    int cx = 0, cy = 0, cz = 0;
    u32 slot = 0;
    u64 key = 0;
    Chunk* nb[27] = {};

    BlocksPtr blocks; // nullptr: every block is `uniform`
    u16 uniform = 0;
    LightPtr light;   // nullptr: every cell is `uniformLight`
    u8 uniformLight = 0;

    enum State : u8 { Unlit, Lighting, Lit };
    State state = Unlit;          // Unlit: for the light around it, it isn't there yet. Lighting: a job is at it
    std::vector<u32> relight;     // cells whose light must be worked out again
    u8 relightSides = 0;          // the same for all cells along a side
    bool inLightQueue = false;

    u32 want = 1, have = 0;       // mesh versions
    bool urgent = false;          // changed by the game: before anything else
    bool inDirty = false;
    bool hasMesh = false;
    i32 lod = 0;                  // the one it should have
    bool used = false;            // a block was put in it
    bool filler = false;          // only air, made by World::beside
    i32 snap = -1;                // index in the job that is being prepared
    std::atomic<bool> alive{true};

    u16 get(u32 cell) const { return blocks ? blocks->v[cell] : uniform; }
    u8 lightAt(u32 cell) const { return light ? (*light)[cell] : uniformLight; }
};

// ---------------------------------------------------------------------------------------------------------------------
// Vertex layouts
// ---------------------------------------------------------------------------------------------------------------------

enum Source : u8
{
    SrcZero, SrcX, SrcY, SrcZ, SrcWX, SrcWY, SrcWZ, SrcNX, SrcNY, SrcNZ, SrcU, SrcV, SrcTU, SrcTV, SrcTX, SrcTY, SrcCX, SrcCY, SrcTile, SrcType, SrcFace,
    SrcAo, SrcSky, SrcBlock, SrcLight, SrcShade, SrcR, SrcG, SrcB, SrcA, SrcLR, SrcLG, SrcLB, SrcLook, SrcExtra, SrcLod, SrcCount
};
enum FieldType : u8 { TypeF32, TypeU8, TypeU8N, TypeS8, TypeU16, TypeS16, TypeU32 };

struct LayoutField
{
    Source source = SrcZero;
    FieldType type = TypeF32;
    float scale = 1, add = 0;
    u32 offset = 0;
};

struct Layout
{
    std::string text;
    std::vector<LayoutField> fields;
    u32 stride = 0;
    bool atlasUv = false;                  // uses tu, tv, cx or cy: faces can't be joined
    float maxU = 1e9f;                     // blocks that u and v can count to
    bool parse(const std::string& s, std::string& error);
};

extern const char* const kLayoutStandard;
extern const char* const kLayoutCompact;

void finishShape(Shape& s); // works out covers and matches
double lightCurve(double level); // brightness, 0 to 1, of light 0 to 15

// ---------------------------------------------------------------------------------------------------------------------
// Options
// ---------------------------------------------------------------------------------------------------------------------

enum Option : i32
{
    OptGreedy = 0,
    OptAo = 1,             // strength of the dark corners in shade, 0 to 1
    OptSmoothLight = 2,
    OptLighting = 3,
    OptSkyLight = 4,
    OptOpenSides = 5,
    OptOpenBottom = 6,
    OptWaitNeighbours = 7,
    OptViewDistance = 8,   // blocks; 0 = everything
    OptLod1 = 9,           // blocks from where detail level 1 starts; 0 = never
    OptLod2 = 10,
    OptLod3 = 11,
    OptRightHanded = 12,
    OptAtlasColumns = 13,
    OptAtlasRows = 14,
    OptAtlasInset = 15,    // part of a tile
    OptMinLight = 16,      // shade in complete darkness
    OptFaceShade = 17,     // strength of the fixed difference between sides
    OptFrameBudget = 18,   // milliseconds per frame without threads
    OptCount = 19
};

struct MeshOptions
{
    Layout layout;
    bool greedy = false;
    double ao = 1;
    bool smooth = true;
    bool lighting = true;
    bool sky = true;
    bool openSides = false, openBottom = false;
    bool rightHanded = false;
    int columns = 16, rows = 16;
    double inset = 0;
    double minLight = 0.05;
    double faceShade = 1;
    int maxLod = 0;
};

// ---------------------------------------------------------------------------------------------------------------------
// Things with a number of their own that GML holds: meshes, packed bytes, clips, change lists, flood results
// ---------------------------------------------------------------------------------------------------------------------

enum class DataKind : u8 { Bytes, Mesh, Clip, Changes, Cells };

struct Clip
{
    int w = 0, h = 0, d = 0; // x, y, z
    std::vector<u16> v;      // x + y * w + z * w * h
};

struct ChangePart
{
    int cx = 0, cy = 0, cz = 0;
    std::vector<u32> cell;
    std::vector<u16> before, after;
};
struct Changes
{
    int S = 0, H = 0;
    std::size_t count = 0;
    std::vector<ChangePart> parts; // sorted by chunk, cells ascending
};

struct Data
{
    DataKind kind = DataKind::Bytes;
    std::vector<u8> bytes;       // Bytes, Mesh; Cells: x, y, z, distance, s32 each
    u32 counts[kLayers] = {};    // Mesh: vertices of each layer, one after the other
    i32 lod = 0;
    bool complete = true;        // Cells: nothing was cut off
    Clip clip;
    Changes changes;
};
using DataPtr = std::shared_ptr<Data>;

u64 nextHandle();
u64 addData(DataPtr d);
DataPtr findData(u64 id);
bool removeData(u64 id);
std::size_t dataCount();
std::size_t dataBytes();

// ---------------------------------------------------------------------------------------------------------------------
// World
// ---------------------------------------------------------------------------------------------------------------------

struct Ivec
{
    int x = 0, y = 0, z = 0;
};

constexpr int kLimitXY = 30000000; // blocks from 0
constexpr int kLimitZ = 100000;

struct MeshEvent
{
    u64 world = 0, mesh = 0; // mesh 0: nothing to draw there any more
    u32 slot = 0;
    int cx = 0, cy = 0, cz = 0, lod = 0;
    u32 counts[kLayers] = {};
};
using MeshSink = std::function<void(const MeshEvent&)>;

struct Hit
{
    bool hit = false;
    int x = 0, y = 0, z = 0;
    u16 type = 0;
    int side = -1;           // of the block, -1 = it started inside
    double distance = 0;     // in blocks; for sweeps the part of the way, 0 to 1
    double px = 0, py = 0, pz = 0;
};

struct Move
{
    double x = 0, y = 0, z = 0;
    bool hitX = false, hitY = false, hitZ = false, ground = false, stepped = false;
    u16 groundType = 0;
};

enum class FloodMode : i32 { SameType = 0, Matching = 1, NotMatching = 2 };

struct Job;

class World
{
public:
    World(int size, int height);
    ~World();

    const Dims dims;
    u64 id = 0;

    // --- options and types
    double option(i32 o) const;
    bool setOption(i32 o, double v);
    bool setLayout(const std::string& text);
    const MeshOptions& mesh() const { return mesh_; }
    const Types& types() const { return *types_; }
    Types& changeTypes(); // copies them if a job reads them
    void remeshAll();
    void relightAll();

    // --- chunks
    Chunk* chunk(int cx, int cy, int cz) const;
    Chunk* chunkAt(int x, int y, int z) const { return chunk(x >> dims.sb, y >> dims.sb, z >> dims.hb); }
    Chunk* need(int cx, int cy, int cz);          // makes it, full of air, if it isn't there
    bool remove(int cx, int cy, int cz);
    void clear();
    std::size_t count() const { return chunks_.size(); }
    std::vector<Chunk*> sorted() const;           // always in the same order
    std::size_t memory() const;

    // --- blocks
    u16 get(int x, int y, int z) const;
    u8 light(int x, int y, int z) const;
    bool set(int x, int y, int z, u16 id);        // false = it was that already
    // Every block of the box gets fn(x, y, z, old). Returns how many changed
    template <class F> std::size_t change(Ivec a, Ivec b, F&& fn);
    std::size_t fill(Ivec a, Ivec b, u16 id);
    void fillChunk(Chunk* c, u16 id);             // light and meshes are told
    void putChunk(Chunk* c, std::vector<u16>&& v);
    int top(int x, int y, u32 mask, int below, bool& found) const;

    // --- change lists
    bool recordBegin();
    DataPtr recordEnd();
    bool recording() const { return recording_; }
    std::size_t apply(const Changes& c, bool undo);

    // --- queries (vx_query.cpp)
    Hit raycast(double x, double y, double z, double dx, double dy, double dz, double distance, u32 mask) const;
    Hit sweep(double x, double y, double z, double sx, double sy, double sz, double dx, double dy, double dz, u32 mask) const;
    Move move(double x, double y, double z, double sx, double sy, double sz, double dx, double dy, double dz, double step, u32 mask) const;
    bool isFree(double x, double y, double z, double sx, double sy, double sz, u32 mask) const;
    DataPtr flood(int x, int y, int z, FloodMode mode, u32 mask, int distance, std::size_t limit) const;
    // Slots of the chunks with a mesh that the camera sees, nearest first. m = view * projection, as GameMaker stores it
    void visible(const double m[16], double x, double y, double z, double distance, std::vector<u32>& slots) const;

    // --- light and meshes (vx_job.cpp)
    void onMesh(MeshSink sink);
    bool hasSink() const { return static_cast<bool>(sink_); }
    std::size_t update(double x, double y, double z); // once per frame; returns how many chunks wait
    bool finish(double milliseconds);                 // works until nothing waits. < 0 = as long as it takes
    void finishLight();                               // only light, however long it takes
    void stop();                                      // cancels what is running
    std::size_t waiting() const;
    DataPtr meshNow(Chunk* c, int lod);               // light must be finished
    int escaped = 0;                                  // tests: light that wanted to go where the job had no chunk. Must stay 0
    u64 jobsDone = 0;
    double lastJobMs = 0;

    void pin(const BlocksPtr& b) { if (b) b->pins++; }
    void unpin(const BlocksPtr& b) { if (b) b->pins--; }

private:
    friend struct Job;
    using Map = std::unordered_map<u64, std::unique_ptr<Chunk>>;

    void beside(const Chunk* c);
    void air(int cx, int cy, int cz);
    void write(Chunk* c);                                   // before changing c->blocks: unshares them and keeps the old ones for a recording
    void remember(Chunk* c);
    template <class F> void relightWhere(Chunk* c, F&& now);
    void changed(Chunk* c, int x0, int y0, int z0, int x1, int y1, int z1); // blocks in this box of the chunk are different now
    void relight(Chunk* c, u32 cell);
    void queueLight(Chunk* c);
    void dirty(Chunk* c, bool urgent);
    void dirtyMask(Chunk* c, u32 mask, bool urgent);
    u32 touchMask(int x0, int y0, int z0, int x1, int y1, int z1, int margin) const;
    void tell(const MeshEvent& e);
    void chooseLods();
    int lodFor(const Chunk* c) const;
    double distanceTo(const Chunk* c) const;
    bool readyToMesh(const Chunk* c) const;
    void startJob(bool lightOnly = false);
    bool takeJob();

    Map chunks_;
    std::unordered_map<u64, std::vector<Chunk*>> columns_; // by chunkKey(cx, cy, 0)
    std::vector<u32> freeSlots_;
    u32 slots_ = 0;
    mutable u64 lastKey_ = 0; // the last answer of chunk(), nullptr too. Every number is the key of some chunk
    mutable Chunk* last_ = nullptr;

    std::shared_ptr<Types> types_;
    MeshOptions mesh_;
    double viewDistance_ = 0, lod_[3] = {0, 0, 0}, budget_ = 4;
    bool waitNeighbours_ = false;

    bool recording_ = false;
    struct Old { int cx, cy, cz; BlocksPtr blocks; u16 uniform; };
    std::unordered_map<u64, Old> old_;
    std::vector<std::unique_ptr<Chunk>> removed_; // a job still points at them
    int lowest_ = 0, highest_ = 0;                // chunk layers, only for top()

    std::vector<Chunk*> lightQueue_, dirty_;
    double vx_ = 0, vy_ = 0, vz_ = 0;
    i64 lodKey_ = -1;
    bool lodsChanged_ = true;

    std::mutex mutex_; // sink_ and Chunk::alive against the end of a job on another thread
    MeshSink sink_;
    std::shared_ptr<Job> job_;
    double share_ = 1; // meshes and chunks to light per job, follows the speed of the machine
};

u64 chunkKey(int cx, int cy, int cz);
bool inLimits(int x, int y, int z);

// ---------------------------------------------------------------------------------------------------------------------
// Work on a fixed picture of some chunks: used by the jobs and by the tests
// ---------------------------------------------------------------------------------------------------------------------

struct Snap
{
    int cx = 0, cy = 0, cz = 0;
    Chunk* chunk = nullptr;   // only the game's thread may look inside
    BlocksPtr blocks;
    u16 uniform = 0;
    LightPtr light;
    u8 uniformLight = 0;
    i32 nb[27];               // index of the neighbour, -1 = there is none, -2 = there is one, but not here
    bool unlit = false;       // has no light yet
    bool fresh = false;       // gets its light in this job
    bool cloned = false;      // `light` is a new array
    LightPtr lightBefore;
    u8 uniformBefore = 0;
    bool lightChanged = false;
    u32 touched = 0;          // neighbours whose meshes see the changed light
    std::vector<u32> relight;
    u8 relightSides = 0;

    u16 get(u32 c) const { return blocks ? blocks->v[c] : uniform; }
    u8 lightAt(u32 c) const { return light ? (*light)[c] : uniformLight; }
};

// Spreads light in slices. step() returns false while there is more to do
class Lighter
{
public:
    // margin: how many blocks into a chunk its neighbours' meshes look
    Lighter(std::vector<Snap>& snaps, const Dims& dims, const Types& types, bool sky, int margin) : s_(snaps), d_(dims), t_(types), sky_(sky), margin_(margin) {}
    bool step(const std::function<bool()>& yield);
    int escaped = 0;

private:
    struct Entry { u32 snap; u32 cell : 24; u32 level : 8; };
    template <int C> int level(u32 s, u32 c) const { const u8 v = s_[s].lightAt(c); return C ? v >> 4 : v & 15; }
    template <int C> void put(u32 s, u32 c, int level);
    bool next(u32& s, u32& c, int side); // moves one cell, over the border too; false = nothing there
    template <int C> int flow(int level, int side, int filter) const;
    bool openTop(u32 s, u32 c) const;
    template <int C> void takeOut(u32 s, u32 c);
    template <int C> void seedEdits();
    template <int C> bool runRemove(const std::function<bool()>& yield);
    template <int C> void refill();
    template <int C> bool runAdd(const std::function<bool()>& yield);
    void freshSky(u32 s);
    void freshBlock(u32 s);
    template <int C> void borders(u32 s);
    void compare(Snap& s) const;
    void own(Snap& s) const;
    int filterAt(u32 s, u32 c) const { return t_.filter[s_[s].get(c)]; }

    std::vector<Snap>& s_;
    const Dims d_;
    const Types& t_;
    bool sky_;
    int margin_;
    int phase_ = 0;
    std::size_t at_ = 0;
    std::vector<Entry> remove_, add_, again_;
    std::size_t removeAt_ = 0, addAt_ = 0;
    std::vector<u32> fresh_;
};

// The mesh of chunk `s`. False = there is nothing to draw
bool buildMesh(const std::vector<Snap>& snaps, u32 s, const Dims& dims, const Types& types, const MeshOptions& o, int lod, Data& out);

// ---------------------------------------------------------------------------------------------------------------------
// Packed formats (docs/FORMAT.md), vx_pack.cpp
// ---------------------------------------------------------------------------------------------------------------------

void packChunk(const Dims& d, int cx, int cy, int cz, const Blocks* b, u16 uniform, std::vector<u8>& out);
struct PackedChunk { int cx = 0, cy = 0, cz = 0; bool uniform = false; u16 id = 0; std::vector<u16> v; };
std::size_t unpackChunk(const Dims& d, const u8* p, std::size_t n, PackedChunk& out); // bytes used, 0 = damaged (lastError)
void packWorldHeader(const Dims& d, u32 count, std::vector<u8>& out);
// Calls put for each chunk after ALL of them have been checked
bool unpackWorld(const Dims& d, const u8* p, std::size_t n, const std::function<void(PackedChunk&&)>& put, std::size_t& count);
void packClip(const Clip& c, std::vector<u8>& out);
bool unpackClip(const u8* p, std::size_t n, Clip& out);
void packChanges(const Changes& c, std::vector<u8>& out);
bool unpackChanges(const u8* p, std::size_t n, Changes& out);
u64 hash64(const void* p, std::size_t n, u64 seed = 0);

// ---------------------------------------------------------------------------------------------------------------------
// All worlds
// ---------------------------------------------------------------------------------------------------------------------

u64 addWorld(std::unique_ptr<World> w);
World* findWorld(u64 id);
bool removeWorld(u64 id);
std::size_t worldCount();
void shutdownAll();

// Saves a world in the background; done(data or nullptr) comes on any thread, once
bool savePacked(World& w, std::function<void(DataPtr)> done);
void savesFrame();      // on the game's thread: gives back what finished saves had borrowed
void savesWait(World* w); // nullptr = all

int threadCount();      // of GMJobs; 0 = everything runs on the game's thread
void useThreads(bool on);
void localFrame(double milliseconds); // the slices, when GMJobs isn't there

// ---------------------------------------------------------------------------------------------------------------------

template <class F>
std::size_t World::change(Ivec a, Ivec b, F&& fn)
{
    std::size_t total = 0;
    const int S = dims.S, H = dims.H;
    for (int cz = a.z >> dims.hb; cz <= b.z >> dims.hb; cz++)
        for (int cy = a.y >> dims.sb; cy <= b.y >> dims.sb; cy++)
            for (int cx = a.x >> dims.sb; cx <= b.x >> dims.sb; cx++)
            {
                const int ox = cx * S, oy = cy * S, oz = cz * H;
                const int x0 = a.x > ox ? a.x - ox : 0, y0 = a.y > oy ? a.y - oy : 0, z0 = a.z > oz ? a.z - oz : 0;
                const int x1 = b.x - ox < S - 1 ? b.x - ox : S - 1, y1 = b.y - oy < S - 1 ? b.y - oy : S - 1, z1 = b.z - oz < H - 1 ? b.z - oz : H - 1;
                Chunk* c = chunk(cx, cy, cz);
                int bx0 = S, by0 = S, bz0 = H, bx1 = -1, by1 = -1, bz1 = -1;
                u16* v = nullptr;
                for (int z = z0; z <= z1; z++)
                    for (int y = y0; y <= y1; y++)
                        for (int x = x0; x <= x1; x++)
                        {
                            const u32 cell = dims.at(x, y, z);
                            const u16 was = v ? v[cell] : c ? c->get(cell) : u16(0);
                            const u16 now = fn(ox + x, oy + y, oz + z, was);
                            if (now == was)
                                continue;
                            if (!v)
                            {
                                if (!c)
                                    c = need(cx, cy, cz);
                                write(c);
                                v = c->blocks->v.data();
                            }
                            if (c->state != Chunk::Unlit && mesh_.lighting && (types_->filter[was] != types_->filter[now] || types_->light[was] != types_->light[now]))
                                relight(c, cell);
                            v[cell] = now;
                            total++;
                            bx0 = x < bx0 ? x : bx0; bx1 = x > bx1 ? x : bx1;
                            by0 = y < by0 ? y : by0; by1 = y > by1 ? y : by1;
                            bz0 = z < bz0 ? z : bz0; bz1 = z > bz1 ? z : bz1;
                        }
                if (v)
                    changed(c, bx0, by0, bz0, bx1, by1, bz1);
            }
    return total;
}

} // namespace gmvoxel
