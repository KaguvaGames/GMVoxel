# MagicaVoxel files (.vox)

`GMVoxel_Vox` reads and writes the files of [MagicaVoxel](https://ephtracy.github.io), a free editor for small block models. Copy the script
`GMVoxel_Vox` and the shader `shd_voxel_vox` into your game, beside the other files of GMVoxel. It is written in GML on top of GMVoxel, from the
[published description](https://github.com/ephtracy/voxel-model) of the format (MIT licence).

```gml
house = voxel_vox_load("house.vox");
if (house == undefined) show_debug_message(voxel_vox_last_error());
```

## Two ways to use a file

**As blocks of a world.** Players can walk on them, dig into them, and its lamps light the rooms.

```gml
house.define_types(world);                                       // palette number n becomes block type n
house.place(world, 0, x, y, z, { anchor: "ground", turns: 1 });  // turned by a quarter
renderer = new VoxelRenderer(world, house.get_sprite(), 16, 16); // the palette is the tile sheet
```

**As a model** that moves, turns and has any size.

```gml
boat = new VoxelVoxModel(house, 3);        // model 3 of the file; without a number the whole scene as one
boat.draw(boat.matrix_at(x, y, z, turn));  // a matrix of your own works too
boat.draw_transparent(boat.matrix_at(x, y, z, turn)); // only when it has glass
```

`boat.sky_color`, `sun_color`, `sun_x`, `sun_y`, `sun_z`, `minimum_light`, `glow` and `fog_start`, `fog_end`, `fog_color` set the light.

## Beside your own blocks

`define_types(world, base, first_tile)` makes palette number n block type `base + n` with tile `first_tile + n`. For one tile sheet with your tiles and
the palette, draw the palette into your sheet with `draw_palette(x, y, size)` before you make a sprite of it, and give `place` the same `base`.

## Options of `place`, `bounds` and `place_object`

| | |
|---|---|
| `turns` | quarter turns from +x to +y |
| `anchor` | `"origin"`: the scene's 0, 0, 0 goes to x, y, z. `"corner"`: its lowest corner. `"ground"`: the middle of its bottom |
| `only` | a name, or an array of names: only these objects |
| `layer` | only this layer |
| `hidden` | `true`: hidden objects and layers too |
| `frame` | of the file's animation, 0 = the first |

Air in a file changes nothing. `place` returns how many blocks it changed.

`objects(frame)` lists everything that stands in the scene, with name, layer, place and turn. A file can be a whole level: name an object "door" or "enemy" in
MagicaVoxel and find it with `find("door")`.

## What is read

| In the file | In GMVoxel |
|---|---|
| models, also many of them, up to 256 blocks to a side | yes |
| the scene: groups, places, turns and mirrored parts, names, hidden | yes |
| layers and their names | yes |
| palette, the names of its rows (`notes`) | yes |
| animation: keys of places and of models | yes, by `frame`; as in MagicaVoxel nothing slides between two keys |
| emission | shines, and as a block it gives light: 1 to 15, more for more power |
| metal, roughness | the shader mirrors a simple sky; `materials` has the numbers for a shader of your own |
| glass | see-through by its transparency; no refraction |
| clouds (fog), blend and other see-through materials | drawn like glass |
| cameras, render settings, objects of the render panel | skipped |
| files of the older versions without a scene | yes, each model is a frame |

A voxel file has z up and is right-handed, GMVoxel is left-handed: y is turned round while reading, so nothing is mirrored.

## Making files

```gml
var _vox = new VoxelVox();
_vox.set_color(1, #c04030);
_vox.set_material(1, "emit", 1, 2);
_vox.add_world(world, x1, y1, z1, x2, y2, z2);  // what the player has built
_vox.save("my_castle.vox");
```

MagicaVoxel's format has at most 255 colours: `add_world` leaves out types that aren't palette numbers, or takes an array with a palette number for each type.
`add_model` and `add_object` build a file from buffers. A box of more than 256 blocks becomes several models.

What was loaded can be saved again. Models, scene, frames, palette, materials, layers and notes come back; cameras and render settings don't.

## Good to know

- `voxel_world_save` writes GMVoxel's own format, not this one, even when a file's name ends in `.vox`. The loader says so.
- A damaged file gives `undefined` and a reason, never a crash.
- Files are checked against MagicaVoxel's description, not by opening them in MagicaVoxel.
- Free a file with `destroy()` after everything that uses its sprite.
