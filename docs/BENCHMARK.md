# Benchmark: GMVoxel and plain GML

Made by page 3 of the demo (`scr_vx_bench`), in GameMaker's VM, runtime 2024.14.4.268, 2026-12-12. YYC was not measured: its GML is faster, so the differences are
smaller there. Milliseconds that the game stands still, the median of several runs. The machines had other work at the same time: trust the sizes, not the digits.

The GML side reads and writes a `buffer_u8` (blocks one by one) or arrays, and does **less**: its mesher knows no light, no dark corners and no neighbour chunks.

| | Mac mini M1: GML | GMVoxel | with GMJobs | | Windows PC: GML | GMVoxel | | HTML5, Edge: GML | GMVoxel |
|---|---|---|---|---|---|---|---|---|---|
| read 10,000 blocks one by one | 2.3 | 2.5 | 2.3 | | 5.0 | 6.0 | | 24 | 30 |
| change 10,000 blocks one by one | 2.1 | 2.5 | 2.3 | | 4.4 | 5.4 | | 23 | 41 |
| fill a box of 32 x 32 x 8 | 0.88 | 0.022 | 0.021 | | 1.6 | 0.053 | | 1.3 | 0.2 |
| mesh of a chunk, 32 x 32 x 32 | 22 | 0.70 | 0.69 | | 47 | 2.1 | | 50 | 5.1 |
| light of a chunk, 32 x 32 x 32 | 28 | 0.40 | 0.16 | | 57 | 0.55 | | 59 | 1.6 |
| 100 rays, up to 40 blocks | 2.0 | 0.46 | 0.42 | | 3.6 | 1.4 | | 3.8 | 1.1 |
| flood through the air of a chunk | 26 | 0.77 | 0.71 | | 61 | 2.0 | | 48 | 5.6 |
| pack a chunk (GML: `buffer_compress`) | 0.12 | 0.15 | 0.14 | | 0.32 | 0.23 | | 34 | 0.8 |

What this says:

- **One block at a time is not faster than GML**, it is a little slower: each is a call into an extension. Use the functions for boxes, or
  `voxel_read_box` and `voxel_write_box`.
- Packing costs about what `buffer_compress` costs. It makes a chunk with a checksum that can be read again into a world of any platform.
- The others save the milliseconds that make block worlds hard in GML.

## Android: single calls are expensive

In the Android 15 emulator (on the Mac mini M1) everything above is close to the Mac's numbers, but for one thing: **each call into an extension takes about
0.046 ms**, some 200 times as much as elsewhere. GameMaker goes through Java for every one. So there:

| | GML | GMVoxel |
|---|---|---|
| read 10,000 blocks one by one | 2.8 | **458** |
| change 10,000 blocks one by one | 2.7 | **456** |
| 100 rays, up to 40 blocks | 2.2 | 4.7 |
| fill a box of 32 x 32 x 8 | 1.3 | 0.06 |
| mesh of a chunk | 26 | 0.86 |
| light of a chunk | 33 | 0.52 |

Ten or twenty calls per frame are nothing. Hundreds are. For many blocks: `voxel_fill`, `voxel_fill_heights`, `voxel_write_box`, `voxel_read_box` and
`voxel_paste` need one call each. On a real Pixel 9 it is the same: 10,000 single reads took 505 ms (GML 2.3 ms), a mesh 0.96 ms, light 0.77 ms. In the iOS simulator a call takes 0.006 ms.

## A whole piece of land, and a player who digs

97 chunks of 32 x 32 x 32 (224 x 224 blocks of hills) from nothing to light and meshes, and then a hole of 113 blocks every 6 frames:

| | Land ready after | Longest update meanwhile | Update with a hole: 95 of 100 at most | Longest |
|---|---|---|---|---|
| Mac mini M1, no threads | 311 ms | 5.2 ms | 1.3 ms | 2.0 ms |
| Mac mini M1, GMJobs, 7 threads | **103 ms** | **0.06 ms** | 0.03 ms | 0.09 ms |
| Windows PC, busy with other work, no threads | 1.2 to 2.9 s | 8 to 42 ms | 6 ms | 14 ms |
| Windows PC, GMJobs, 7 threads | 251 ms | 1.1 ms | 0.09 ms | 0.13 ms |
| Android 15 emulator, no threads | 419 ms | 5.9 ms | 1.9 ms | 2.6 ms |
| Android 15 emulator, GMJobs, 3 threads | 250 ms | 0.43 ms | 0.27 ms | 0.38 ms |
| HTML5, laptop, headless Edge without a graphics card | 5.8 s | 28 ms | 12 ms | 18 ms |

A changed block was on the screen after at most 2 frames in these runs, 3 on machines that were very busy.
Without threads an update works for `VoxelOption.FrameBudget` milliseconds (4), and up to 12 when the game has changed something. It can pass that by the one
chunk it is at. The browser drew only about 10 frames per second here, so its land took as many frames, not as much work, as elsewhere.

The land in memory: 7.8 MB for blocks, light and the list of chunks; the meshes are the game's vertex buffers.
