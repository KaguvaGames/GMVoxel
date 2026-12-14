# What the packed bytes mean

`voxel_chunk_pack`, `voxel_world_pack`, `voxel_clip_pack` and `voxel_changes_pack` make these, the `unpack` functions read them. They are the
same on every platform, so a server on Linux can send them to a browser. Every number is little-endian.

Whatever is read is checked first. Damaged or false data gives `VoxelError.BadData` and changes nothing, also when a player sends it.

The fifth byte is the version, 1 today. A later GMVoxel will go on reading version 1.

## Parts that come again and again

**size byte**: the chunk size of the world. Low 4 bits: log2 of the size (3, 4, 5 = 8, 16, 32). High 4 bits: log2 of the height (3 to 8 = 8 to 256).

**varint**: 7 bits per byte, the lowest first; the highest bit says that another byte follows. 300 = `AC 02`.

**zigzag**: a signed number as a varint: 0, -1, 1, -2... become 0, 1, 2, 3...

**section**

| Bytes | |
|---|---|
| 1 | method: 0 = as it is, 1 = zlib |
| 3 | 0 |
| 4 | size when unpacked |
| 4 | size here |
| ... | the bytes |

**blocks**, the inside of a section:

1. varint: how many different types there are, `n`
2. `n` varints: the types. A type's place in this list is its index, starting at 0
3. if `n` is above 1, the index of every block: x first, then y, then z. 1 bit each for 2 types, 2 bits for up to 4, 4 bits for up to 16, 8 bits for up
   to 256, else 16. The first block has the lowest bits of the first byte

A chunk of one type only has no third part and needs about 34 bytes in all.

## A chunk: `GMVC`

| Bytes | |
|---|---|
| 4 | `GMVC` |
| 1 | version |
| 1 | size byte |
| 2 | 0 |
| 4, 4, 4 | cx, cy, cz, signed |
| ... | section with blocks |

## A world: `GMVW`

| Bytes | |
|---|---|
| 4 | `GMVW` |
| 1 | version |
| 1 | size byte |
| 2 | 0 |
| 4 | number of chunks |
| ... | the chunks, each as above, sorted by cz, cy, cx |

## A clip: `GMVK`

| Bytes | |
|---|---|
| 4 | `GMVK` |
| 1 | version |
| 3 | 0 |
| 4, 4, 4 | width (x), length (y), height (z) |
| ... | section with blocks |

## A change list: `GMVD`

| Bytes | |
|---|---|
| 4 | `GMVD` |
| 1 | version |
| 1 | size byte |
| 2 | 0 |
| ... | section, see below |

Inside the section: a varint with the number of chunks, then for every chunk:

1. cx, cy, cz, zigzag
2. varint: how many blocks changed
3. their places in the chunk, rising, each as the difference to the one before (the first one to 0). A place is `x + y * size + z * size * size`
4. their types before, varints
5. their types afterwards, varints

## What isn't in there

Light and meshes are worked out again after loading. Block types and shapes belong to the game: describe them before you load. A world saved
by a game with 20 types can be loaded by one with 30, as long as the numbers keep their meaning.
