# Meshes

GMVoxel makes a buffer of triangles per chunk (`pr_trianglelist`). You choose what a vertex has in it. `VoxelRenderer` in `GMVoxel_Tools` does all of
this for you; read on if you want your own shader or your own vertex format.

## The two ready layouts

| | `"standard"` | `"compact"` |
|---|---|---|
| Bytes per vertex | 24 | 16 |
| Shader | GameMaker's own, or any | `shd_voxel` |
| Light | baked into the colour | sky and lamps apart: day and night without new meshes |
| Faces joined (`VoxelOption.Greedy`) | no | yes |

## Your own

`voxel_world_set_layout(world, "x y z | lr:u8n lg:u8n lb:u8n a:u8n | tu tv")`

One word per number, in the order of the bytes: `name:type*factor+offset`. Type, factor and offset may be left out. `|` only separates attributes, for
`voxel_layout_format`, which makes the vertex format for the same text.

| Type | Bytes | |
|---|---|---|
| `f32` | 4 | the default |
| `u8`, `s8` | 1 | rounded, kept inside the type's range |
| `u8n` | 1 | 0 to 1 becomes 0 to 255 |
| `u16`, `s16` | 2 | |
| `u32` | 4 | |

A vertex must be a multiple of 4 bytes long, and numbers of 2 or 4 bytes start at a multiple of their size.

| Name | |
|---|---|
| `x y z` | place, from the corner of the chunk |
| `wx wy wz` | place in the world |
| `nx ny nz` | where the face looks |
| `u v` | place on the face in blocks: 0 to 1, more on joined faces |
| `tu tv` | place in the atlas, 0 to 1, with `VoxelOption.AtlasInset` |
| `tx ty` | column and row of the tile |
| `cx cy` | column and row of this corner of the tile: whole numbers for whole blocks |
| `tile` | number of the tile |
| `type` | block type |
| `face` | 0 to 5: +x, -x, +y, -y, top, bottom |
| `ao` | dark corner: 0 is darkest, 1 is none. Steps of 1/3 |
| `sky block` | light of the sky and of lamps, 0 to 1 |
| `light` | the larger of both |
| `shade` | brightness, 0 to 1: light on a curve, times corner, times side. `MinLight`, `CornerShade`, `SideShade` change it |
| `r g b a` | the type's colour |
| `lr lg lb` | the colour times `shade` |
| `look` | `ao * 3 + face * 4`, 0 to 23, for one byte |
| `extra` | the type's `Extra` |
| `lod` | level of detail, 0 to 3 |
| `zero` | 0 |

GameMaker has no attribute for small whole numbers. Four bytes read as a colour do the job: a vertex format with `vertex_format_add_colour()`, and in the
shader `floor(in_Colour0.r * 255.0 + 0.5)`. `shd_voxel` puts 16-bit numbers together from two of them.

Joined faces (`Greedy`) repeat a tile, which a place in the atlas can't say, so a layout with `tu`, `tv`, `cx` or `cy` doesn't allow them. Use `u`, `v` and
`tile`, and let the shader find the pixel, as `shd_voxel` does.

## Rules

- **Which faces are there.** A face is left out when an opaque cube is in front of it, or a shape that fills that side, or, with `cull_same`, the same
  type. At the edge of the loaded world there are none on the sides and at the bottom unless `OpenSides` and `OpenBottom` say so.
- **No seams.** A mesh looks into the chunks around it, for faces, corners and light. When a block at a border changes, the meshes on both sides
  are made from the same state of the world and reach the game together.
- **Dark corners** depend on the three blocks around a corner, in front of the face. The two triangles are split along the diagonal that doesn't show.
- **Order.** Clockwise from the front, for `cull_counterclockwise` with GameMaker's usual cameras. `RightHanded` turns it round.
- **Three layers.** Opaque first, then cutout, then transparent, in one buffer. `on_mesh` gives the number of vertices of each. Transparent faces
  aren't sorted inside a chunk: draw them without writing depth, the farthest chunks first.
- **Levels of detail** join 2, 4 or 8 blocks into one. A coarse block is there if any of its blocks is solid, so that no hole opens between two levels. Shapes
  that aren't cubes disappear.

## Custom shapes

```gml
var _slab = voxel_shape_create(world);
voxel_shape_add_box(world, _slab, 0, 0, 0, 1, 1, 0.5);
voxel_type_define(world, 18, { tile: 4, shape: _slab });
```

Boxes are drawn and hit. `voxel_shape_add_cross` makes plants. `voxel_shape_add_quad` takes any flat face, `voxel_shape_add_collision` a box that only
collides. `voxel_shape_rotated` turns a shape. A side that a shape fills completely hides the face behind it, like a cube does.

## Your own shader

`renderer.use_shader(shd_mine, prepare)` draws the world with your shader from now on. `prepare` is a function that is called right after the shader
is set, each time: set your own uniforms and textures there. Start from a copy of `shd_voxel`, which gets the same vertices; uniforms of `shd_voxel`
that your shader doesn't have are skipped. `renderer.use_shader()` goes back to `shd_voxel`.

```gml
renderer.use_shader(shd_mine, function() { shader_set_uniform_f(shader_get_uniform(shd_mine, "u_time"), current_time / 1000); });
```

The demo's castle (`scr_vx_show`) uses it for sun shadows, the sunset and the lamps.

## Your own loop instead of VoxelRenderer

```gml
format = voxel_layout_format("standard");
parts = [];
voxel_world_on_mesh(world, function(_slot, _cx, _cy, _cz, _mesh, _opaque, _cutout, _transparent, _lod)
{
    if (_slot < array_length(parts) && is_struct(parts[_slot])) vertex_delete_buffer(parts[_slot].buffer);
    parts[_slot] = undefined;
    if (_mesh == 0) return; // nothing to draw there any more
    var _b = voxel_data_buffer(_mesh, buffer_fixed, true);
    parts[_slot] = { x: _cx * 16, y: _cy * 16, z: _cz * 16, buffer: vertex_create_buffer_from_buffer(_b, format) };
    buffer_delete(_b);
});
// every frame
voxel_world_update(world, x, y, z);
```
