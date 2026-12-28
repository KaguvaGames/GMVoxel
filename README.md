# GMVoxel

![A castle that is built block by block, in the demo](docs/castle.jpg)

Worlds of blocks for GameMaker. The blocks live in native memory; light, dark corners and triangles are made in C++, in the background. Your game says
`voxel_set(world, x, y, z, type)`, and the block is there, lit, a frame or two later. Every function starts with `voxel_`.

- **Blocks:** get, set, fill, spheres, replace, ground from heights, copy and paste with quarter turns. 65,534 types.
- **Looks:** a tile per side, cutout (leaves, glass), transparent (water), your own shapes (slabs, stairs, plants), dark corners, smooth light.
- **Light:** sky and lamps, apart, spreading over chunks and through water; day and night without new meshes.
- **Meshes:** plain or with joined faces, no seams, four levels of detail, in the vertex format you choose.
- **Moving about:** rays, boxes that slide along walls and climb steps, sweeps, floods, what a camera sees.
- **Undo, saving, sending:** change lists, packed chunks and worlds in a [documented format](docs/FORMAT.md), checked against damage.
- **On all cores** when the game also has the GMJobs extension, else in slices of a few milliseconds per frame. The results are the same.

```gml
// Create
world = voxel_world_create(32, 32);                             // chunks of 32 x 32 x 32 blocks
voxel_type_define(world, 1, { tile_top: 0, tile_side: 1, tile_bottom: 2 });
voxel_type_define(world, 2, { tile: 12, light: 15 });
voxel_fill(world, -64, -64, 0, 63, 63, 9, 1);
voxel_set(world, 4, 4, 10, 2);
renderer = new VoxelRenderer(world, spr_tiles, 8, 8);           // 8 x 8 tiles in one sprite

// Step: where the camera is
renderer.update(x, y, z);

// Draw, with a 3D camera applied
renderer.draw(x, y, z);
renderer.draw_transparent();
```

## When to use it

**A good choice for:**

- 3D worlds of blocks that players dig and build, with light, water and saving included.
- Big block worlds: the mesh of a 32 x 32 x 32 piece took 0.7 ms on a Mac mini, against 22 ms in plain GML.
- Online building games: a player's changes pack into a few bytes for each block.

**Better with something else:**

- 2D digging games seen from the side or above: GameMaker's own tilemap is simpler and needs no extension.
- Smooth hills and mountains: GMTerrain draws land without blocks.
- Android code that reads blocks one by one: a plain GML array or buffer is far faster there, or read a whole box in one call.

## Status

Each autotest has 688 checks (689 on HTML5): light and meshes of a small world against a slow, simple version in GML, and four checksums of worlds and meshes
that must be the same everywhere. They are. Verified 2026-12-12, runtime 2024.14.4.268.

| Platform | Built | Verified |
|---|---|---|
| Windows x64 | yes (MSVC, no warnings) | autotest **PASS**, without and with GMJobs |
| macOS (arm64 + x86_64) | yes | autotest **PASS** on an M1, without and with GMJobs; x86_64 not run |
| Linux x64 | yes (clang; Ubuntu 22.04 or newer) | autotest **PASS** in an Ubuntu 24.04 virtual machine, without and with GMJobs |
| HTML5 | yes (WebAssembly, 112 KB gzipped) | autotest **PASS** in headless Edge, and the demo played with key presses and clicks; Firefox, Safari and phone browsers not tried |
| Android (arm64-v8a, armeabi-v7a, x86_64) | yes (NDK r27, 16 KB pages) | autotest **PASS** on the Android 15 emulator (arm64), without and with GMJobs, and on a real **Pixel 9** (Android 17, arm64, 688/0, 2026-12-22); armeabi-v7a and x86_64 not tried |
| iOS (device + simulator) | yes (xcframework) | autotest **PASS** in the iOS 27 simulator (arm64) and on a real **iPhone 13** (688/0), without GMJobs; beside GMJobs only linking was tested |

The C++ engine alone passes 13.8 million checks on Linux, without and with threads, under the address, undefined behaviour and thread sanitizers.

Not measured or tried: YYC, phones other than the Pixel 9 and the iPhone 13, play on a slow graphics card (the demo draws 200,000 to 500,000 triangles; lower its `radius`).

## Coordinates

One block is 1 wide. x and y are GameMaker's, **z goes up**. Numbers with decimals are rounded down to the block. Chunks are made by the first block in them;
there is no edge, worlds reach 30,000,000 blocks to the sides. A block is a type from 0 (air) to 65534. A type nobody described is a solid cube with the tile of its
own number.

`VoxelRenderer` takes a scale and an origin, for a game whose blocks are 16 units wide or that starts elsewhere.
Its `use_shader(shader, [prepare])` draws the world with a shader of your own: see [docs/MESHES.md](docs/MESHES.md).

## What happens when

- `voxel_set` and its kind change the blocks **at once**: the next `voxel_get`, ray or box sees it.
- `voxel_world_update` (in `renderer.update`) starts the work for what changed. Light and meshes are there in the next frame or two. Changes of the game go before
  new chunks, and all meshes around a change come together, so there is no seam for a frame.
- Want it now? `voxel_world_finish(world, -1)` waits for everything, `voxel_mesh_chunk` for one chunk.
- On a Mac mini (M1) the light and meshes of 242 new chunks took 115 ms with 7 threads of GMJobs, and 201 ms without threads.
- Without threads (no GMJobs, or HTML5) an update takes at most `VoxelOption.FrameBudget` milliseconds (4), up to 12 when the game has just changed something.

## Loading as one walks

Fill chunks that come near, `voxel_chunk_remove_far` for the others, and these options: `WaitNeighbours` (no mesh before the chunks around are there),
`ViewDistance`, `Lod1` to `Lod3`. The demo does it in `DemoWorld`.

## Saving and sending

```gml
voxel_world_save(world, "world.vox", function(_ok) { });   // packed in the background
voxel_world_load(world, "world.vox");

// server -> client: a chunk
var _b = voxel_data_buffer(voxel_chunk_pack(world, cx, cy, cz), buffer_fixed, true);
// client
voxel_chunk_unpack(world, _b, 0, -1);

// what a player did, for undo and for the others
voxel_changes_begin(world);
voxel_fill_sphere(world, x, y, z, 4, 0);
changes = voxel_changes_end(world);
voxel_changes_apply(world, changes, true);                 // undo
var _bytes = voxel_changes_pack(changes);                  // a few bytes per block
```

`voxel_world_hash` gives the same text for the same blocks on every platform: compare it to find out whether two players see the same world.

Meshes, clips, change lists, floods and packed bytes are yours: free them with `voxel_data_destroy`. `voxel_get_info().data` says how many there are.

## Speed

Mac mini M1, GameMaker's VM, against plain GML that does less:

| | GML | GMVoxel |
|---|---|---|
| mesh of a chunk of 32 x 32 x 32 | 22 ms | 0.7 ms |
| light of a chunk | 28 ms | 0.4 ms |
| fill a box of 32 x 32 x 8 | 0.9 ms | 0.02 ms |
| read 10,000 blocks one by one | 2.3 ms | 2.5 ms |

224 x 224 blocks of hills have their light and meshes after 0.3 s, or 0.1 s with GMJobs. Digging a hole of 113 blocks every 6 frames, 95 of 100 updates took at most
1.3 ms, or 0.03 ms with GMJobs.

More, and how it was measured: [docs/BENCHMARK.md](docs/BENCHMARK.md).

`voxel_get` and `voxel_set` are calls into an extension: one costs a little more than reading a GML buffer, and **on Android about 200 times as much**
(0.05 ms each). For many blocks use the functions that take a box, or `voxel_read_box` and `voxel_write_box` with a buffer.

## Files to copy

The extensions `GMVoxel` and `ExtensionCore`, the scripts `GMVoxel_API`, `GMVoxel_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`, and the shader
`shd_voxel`. `GMVoxel_Tools` is needed: it runs the callbacks. For threads add GMJobs; nothing has to be set.

The tiles are one sprite. Give it its own texture page, and turn off "automatically crop" for its texture group, or the tiles move.

## Things to know

- Transparent faces aren't sorted inside a chunk: water looks right, stacked coloured glass may not. Use cutout for glass.
- Levels of detail leave out shapes that aren't cubes: far away, stairs and plants are gone.
- Light goes 15 blocks far. Sky light goes straight down without loss.
- Describe the types before filling the world: a change afterwards makes all light and meshes again.
- HTML5 needs a browser of 2023 or later (WebAssembly with SIMD). Everything runs on the game's thread there. Only Edge was tested.

[What a vertex can have in it, and the rules for meshes](docs/MESHES.md). Every function is described in
[spec.gmidl](source/GMVoxel_gml/extensions/GMVoxel/source/spec.gmidl) and [docs/extgen_docs.js](docs/extgen_docs.js).

## Demo

[source/GMVoxel_gml/GMVoxel.yyp](source/GMVoxel_gml/GMVoxel.yyp): F1 a world to walk, dig and build in, F2 the self-test, F3 the benchmark, F4 the showcase, which opens
first: a castle of 25,324 blocks that is built block by block until the sun sets and its lamps go on. On a phone the left thumb walks,
the right one looks, a tap digs, a longer press builds.

On a Mac mini M1 the castle page has 917,000 triangles, sun shadows and a mirror in the water, and runs at 35 fps; the world's own work is 0.3 ms a frame.
Its look is the shader `shd_vx_show` with `renderer.use_shader(...)`, part of the demo: copy it if you like it. `GMVOXEL_SHOW=1` saves the page as pictures,
30 for each second, in the folder `show` of the save folder.

`GMVOXEL_AUTOTEST=1`, the argument `-autotest`, or `?autotest=1` in a browser runs everything, writes `gmvoxel_autotest_log.txt` and pictures to the save folder, and quits.
The log ends with `RESULT=PASS` or `RESULT=FAIL`.

- Windows: `tools/windows/vx_task.ps1`. macOS: `bash tools/mac/vx_run_mac.sh`. HTML5: `bash tools/web/run_web.sh`. Android: `tools/windows/vx_apk.ps1 -Autotest`.
- C++ alone, with the address and thread sanitizers: `tests/run.sh`.

## Building

extgen makes the glue code. Edit `spec.gmidl` and `source/src`, then run `bash tools/mac/extgen.sh`, which also puts the HTML5 fixes back.

- Windows `tools/windows/vx_build.ps1`, Linux `tools/linux/vx_build.sh` (in Ubuntu 22.04), macOS preset `macos-release`.
- Android `tools/windows/vx_android.ps1 -Root <repo> -Ndk <NDK r27+>`, iOS `tools/mac/vx_ios_build.sh` (with `AUTOTEST=1`, then `tools/mac/vx_ios_sim.sh`, it tests itself in the simulator), HTML5 `tools/web/build_wasm.sh`.
- The demo's tiles are drawn by `tools/make_tiles.py`, its project files by `tools/gen_demo_yy.py`.

## Support

GMVoxel is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMVoxel: free to use, also in games you sell. Your game's credits must say "Uses GMVoxel by Kaguva Games". See [LICENSE](LICENSE). [miniz](https://github.com/richgel999/miniz) 3.0.2: MIT. See [LICENSE](LICENSE): a game that ships the extension must include miniz's notice.
