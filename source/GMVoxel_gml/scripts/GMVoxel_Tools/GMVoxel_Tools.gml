// GMVoxel helpers written in GML. Part of the extension: copy this script with GMVoxel_API, ExtensionCore_api and, for
// VoxelRenderer, the shader shd_voxel.

/// What voxel_top returns when there is no block
#macro VOXEL_NOTHING -1000000

// Runs the extension's housekeeping every frame, also while the game is paused
global.__voxel_ticker = time_source_create(time_source_global, 1, time_source_units_frames, function() { __voxel_frame(); }, [], -1);
time_source_start(global.__voxel_ticker);

/// @func voxel_type_define(world, type, look)
/// @desc Describes a block type. Everything in the struct may be left out:
///       tile (all sides), tile_top, tile_bottom, tile_side, tiles ([+x, -x, +y, -y, top, bottom]),
///       render (VoxelRender.Opaque), shape (0 = cube), mask (1), filter (15 for opaque cubes, 2 for transparent ones, else 0),
///       light (0), cull_same (true), corner_shade (true for opaque cubes), extra (0), color (c_white), alpha (1), drop (0)
/// @param {Real} world
/// @param {Real} type 1 to 65534
/// @param {Struct} look
/// @returns {Bool} false: voxel_last_error() says what is wrong
function voxel_type_define(_world, _type, _look)
{
    var _render = _look[$ "render"] ?? VoxelRender.Opaque, _shape = _look[$ "shape"] ?? 0;
    var _solid = _render == VoxelRender.Opaque && _shape == 0;
    var _all = _look[$ "tile"] ?? _type, _side = _look[$ "tile_side"] ?? _all, _tiles = _look[$ "tiles"];
    if (!is_array(_tiles)) _tiles = [_side, _side, _side, _side, _look[$ "tile_top"] ?? _all, _look[$ "tile_bottom"] ?? _all];
    var _values = [
        VoxelTypeField.Render, _render,
        VoxelTypeField.Shape, _shape,
        VoxelTypeField.Mask, _look[$ "mask"] ?? 1,
        VoxelTypeField.Filter, _look[$ "filter"] ?? (_solid ? 15 : (_render == VoxelRender.Transparent ? 2 : 0)),
        VoxelTypeField.Light, _look[$ "light"] ?? 0,
        VoxelTypeField.CullSame, _look[$ "cull_same"] ?? true,
        VoxelTypeField.CornerShade, _look[$ "corner_shade"] ?? _solid,
        VoxelTypeField.Extra, _look[$ "extra"] ?? 0,
        VoxelTypeField.Color, _look[$ "color"] ?? c_white,
        VoxelTypeField.Alpha, _look[$ "alpha"] ?? 1,
        VoxelTypeField.Drop, _look[$ "drop"] ?? 0
    ];
    for (var _i = 0; _i < 6; _i++) array_push(_values, VoxelTypeField.TileRight + _i, _tiles[_i]);
    for (var _i = 0; _i < array_length(_values); _i += 2)
        if (voxel_type_set(_world, _type, _values[_i], _values[_i + 1]) < 0) return false;
    return true;
}

/// @func voxel_data_buffer(data, [type], [free])
/// @desc A new buffer with the bytes of a mesh, of packed data or of a flood. Delete it with buffer_delete.
/// @param {Real} data
/// @param {Constant.BufferType} [type] buffer_fixed if left out
/// @param {Bool} [free] also does voxel_data_destroy(data). false if left out
/// @returns {Id.Buffer} -1 if there is no such data (voxel_last_error says why)
function voxel_data_buffer(_data, _type = buffer_fixed, _free = false)
{
    var _size = voxel_data_size(_data);
    if (_size < 0) return -1;
    var _buffer = buffer_create(max(1, _size), _type, 1);
    if (_size > 0) voxel_data_to_buffer(_data, 0, _size, _buffer, 0);
    buffer_set_used_size(_buffer, _size); // the extension's writes don't move it
    if (_free) voxel_data_destroy(_data);
    return _buffer;
}

/// @func voxel_layout_format(layout)
/// @desc The vertex format for a vertex layout. Every part between "|" becomes one attribute: 4 bytes a colour, "nx ny nz" a
///       normal, 3 numbers of buffer_f32 a position (the first time, then texture coordinates), 2 of them texture coordinates.
/// @param {String} layout "standard", "compact" or your own, as for voxel_world_set_layout
/// @returns {Id.VertexFormat} undefined if a part is none of these
function voxel_layout_format(_layout)
{
    if (_layout == "standard") _layout = "x y z | lr:u8n lg:u8n lb:u8n a:u8n | tu tv";
    if (_layout == "compact") _layout = "x:u16 y:u16 | z:u16 tile:u16 | sky:u8n block:u8n look:u8 extra:u8 | u:u16 v:u16";
    var _parts = string_split(_layout, "|", true), _position = false;
    vertex_format_begin();
    for (var _i = 0; _i < array_length(_parts); _i++)
    {
        var _words = string_split(string_trim(_parts[_i]), " ", true), _bytes = 0, _floats = 0, _n = array_length(_words);
        for (var _k = 0; _k < _n; _k++)
        {
            var _at = string_pos(":", _words[_k]), _type = _at > 0 ? string_copy(_words[_k], _at + 1, 3) : "f32";
            if (_type == "f32") { _floats++; _bytes += 4; }
            else if (_type == "u32") _bytes += 4;
            else if (_type == "u16" || _type == "s16") _bytes += 2;
            else _bytes += 1;
        }
        if (_floats == 0 && _bytes == 4) vertex_format_add_colour();
        else if (_floats == 3 && _n == 3 && string_copy(_words[0], 1, 2) == "nx") vertex_format_add_normal();
        else if (_floats == 3 && _n == 3 && !_position) { vertex_format_add_position_3d(); _position = true; }
        else if (_floats == _n && _n == 1) vertex_format_add_custom(vertex_type_float1, vertex_usage_texcoord);
        else if (_floats == _n && _n == 2) vertex_format_add_texcoord();
        else if (_floats == _n && _n == 3) vertex_format_add_custom(vertex_type_float3, vertex_usage_texcoord);
        else if (_floats == _n && _n == 4) vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
        else
        {
            var _wrong = vertex_format_end();
            if (os_browser == browser_not_a_browser) vertex_format_delete(_wrong);
            return undefined;
        }
    }
    return vertex_format_end();
}

/// @func voxel_world_save(world, filename, [callback])
/// @desc Saves all blocks to a file. Packing them goes on in the background; the blocks are saved as they are now.
/// @param {Real} world
/// @param {String} filename
/// @param {Function} [callback] function(ok)
function voxel_world_save(_world, _filename, _callback = undefined)
{
    voxel_world_pack(_world, method({ filename: _filename, callback: _callback }, function(_data)
    {
        var _buffer = _data > 0 ? voxel_data_buffer(_data, buffer_fixed, true) : -1;
        if (_buffer >= 0)
        {
            buffer_save(_buffer, filename);
            buffer_delete(_buffer);
        }
        if (callback != undefined) callback(_buffer >= 0);
    }));
}

/// @func voxel_world_load(world, filename)
/// @desc Puts the blocks of a saved file into a world, over what is there.
/// @param {Real} world
/// @param {String} filename
/// @returns {Real} how many chunks, or a negative VoxelError
function voxel_world_load(_world, _filename)
{
    if (!file_exists(_filename)) return VoxelError.BadData;
    var _buffer = buffer_load(_filename);
    if (_buffer < 0) return VoxelError.BadData;
    var _chunks = voxel_world_unpack(_world, _buffer, 0, -1);
    buffer_delete(_buffer);
    return _chunks;
}

/// @func VoxelRenderer(world, sprite, columns, rows, [scale], [standard])
/// @desc Draws a world: it receives the meshes, keeps vertex buffers of them and draws those the camera sees.
///       Each frame: renderer.update(x, y, z) in a Step event after changing blocks, then in the Draw event, after the camera
///       was applied, renderer.draw(x, y, z) and, when everything else that isn't see-through is drawn,
///       renderer.draw_transparent(). x, y, z is the camera's place in the room.
/// @param {Real} world
/// @param {Asset.GMSprite} sprite all tiles in one picture. Turn off "automatically crop" of its texture group, or tick "Separate Texture Page"
/// @param {Real} columns tiles side by side
/// @param {Real} rows
/// @param {Real} [scale] size of a block in the room. 1 if left out
/// @param {Bool} [standard] true: no shader of its own, for drawing with GameMaker's or yours. Uses more memory
function VoxelRenderer(_world, _sprite, _columns, _rows, _scale = 1, _standard = false) constructor
{
    world = _world;
    sprite = _sprite;
    columns = _columns;
    rows = _rows;
    scale = _scale;
    standard = _standard;
    origin_x = 0;             // where the block 0, 0, 0 is in the room
    origin_y = 0;
    origin_z = 0;

    sky_color = c_white;      // light of the sky: darker at night
    lamp_color = #ffe0b0;     // light of blocks
    minimum_light = 0.05;
    corner_shade = 1;         // 0 to 1
    side_shade = 1;           // 0 to 1
    fog_color = #a8c8e8;
    fog_start = 0;            // in the room's units. fog_end 0 = no fog
    fog_end = 0;
    view_distance = 0;        // in blocks; 0 = all chunks
    tile_inset = 0.5 / 16;    // part of a tile: keeps the neighbour tile out at its edges

    chunks_drawn = 0;         // of the last frame
    triangles_drawn = 0;
    waiting = 0;              // chunks that are still being made

    __chunks = [];            // by slot
    __size = voxel_world_get_info(_world).chunk_size;
    __height = voxel_world_get_info(_world).chunk_height;
    __bytes = buffer_create(65536, buffer_fixed, 4);
    __seen = buffer_create(4096, buffer_fixed, 4);
    __seen_count = 0;
    __alive = true;
    voxel_world_set_option(_world, VoxelOption.AtlasColumns, _columns);
    voxel_world_set_option(_world, VoxelOption.AtlasRows, _rows);
    if (_standard)
    {
        voxel_world_set_option(_world, VoxelOption.Greedy, 0);
        voxel_world_set_layout(_world, "standard");
        voxel_world_set_option(_world, VoxelOption.AtlasInset, 0.5 / 16);
        __format = voxel_layout_format("standard");
    }
    else
    {
        voxel_world_set_layout(_world, "compact");
        voxel_world_set_option(_world, VoxelOption.Greedy, 1);
        __format = voxel_layout_format("compact");
    }
    __stride = voxel_world_get_info(_world).vertex_size;

    /// @desc Draws with a shader of yours: it gets the compact vertices of shd_voxel, and every uniform of shd_voxel that it declares.
    /// _prepare is called right after shader_set, for uniforms and textures of its own (a function in a struct: give method(self, name)). Without arguments: shd_voxel again
    static use_shader = function(_shader = shd_voxel, _prepare = undefined)
    {
        shader = _shader;
        prepare = _prepare;
        if (_shader == __u_shader) return;
        __u_shader = _shader;
        __u_atlas = shader_get_uniform(_shader, "u_atlas");
        __u_tiles = shader_get_uniform(_shader, "u_tiles");
        __u_uvs = shader_get_uniform(_shader, "u_uvs");
        __u_sky = shader_get_uniform(_shader, "u_sky");
        __u_lamp = shader_get_uniform(_shader, "u_lamp");
        __u_shade = shader_get_uniform(_shader, "u_shade");
        __u_fog = shader_get_uniform(_shader, "u_fog");
        __u_fog_color = shader_get_uniform(_shader, "u_fog_color");
    }
    __u_shader = -1;
    if (!_standard) use_shader();

    /// @ignore
    static __free = function(_slot)
    {
        if (_slot >= array_length(__chunks)) return;
        var _c = __chunks[_slot];
        if (!is_struct(_c)) return;
        for (var _i = 0; _i < 3; _i++) if (_c.buffers[_i] != -1) vertex_delete_buffer(_c.buffers[_i]);
        __chunks[_slot] = undefined;
    }

    /// @ignore
    static __mesh = function(_slot, _cx, _cy, _cz, _mesh, _opaque, _cutout, _transparent, _lod)
    {
        if (!__alive)
        {
            if (_mesh > 0) voxel_data_destroy(_mesh);
            return;
        }
        __free(_slot);
        if (_mesh <= 0) return;
        var _size = voxel_data_size(_mesh);
        if (_size <= 0) return; // after voxel_shutdown
        if (buffer_get_size(__bytes) < _size)
        {
            buffer_delete(__bytes);
            __bytes = buffer_create(_size + (_size >> 1), buffer_fixed, 4);
        }
        voxel_data_to_buffer(_mesh, 0, -1, __bytes, 0);
        voxel_data_destroy(_mesh);
        buffer_set_used_size(__bytes, _size);
        var _counts = [_opaque, _cutout, _transparent], _buffers = [-1, -1, -1], _at = 0;
        for (var _i = 0; _i < 3; _i++)
        {
            if (_counts[_i] == 0) continue;
            var _v = vertex_create_buffer_from_buffer_ext(__bytes, __format, _at, _counts[_i]);
            vertex_freeze(_v);
            _buffers[_i] = _v;
            _at += _counts[_i] * __stride;
        }
        __chunks[_slot] = { cx: _cx, cy: _cy, cz: _cz, lod: _lod, counts: _counts, buffers: _buffers, place: undefined };
    }
    voxel_world_on_mesh(_world, method(self, __mesh));

    /// @desc Once per frame, after the blocks were changed. x, y, z: the camera or the player, in the room
    static update = function(_x, _y, _z)
    {
        waiting = voxel_world_update(world, (_x - origin_x) / scale, (_y - origin_y) / scale, (_z - origin_z) / scale);
        return waiting;
    }

    /// @desc Where a chunk stands in the room. Cached: call moved() after changing scale or origin
    static __place = function(_c)
    {
        if (_c.place == undefined)
            _c.place = matrix_build(origin_x + _c.cx * __size * scale, origin_y + _c.cy * __size * scale, origin_z + _c.cz * __height * scale, 0, 0, 0, scale, scale, scale);
        return _c.place;
    }

    static moved = function()
    {
        for (var _i = 0; _i < array_length(__chunks); _i++) if (is_struct(__chunks[_i])) __chunks[_i].place = undefined;
    }

    /// @ignore
    static __begin = function()
    {
        if (standard) return;
        shader_set(shader);
        var _uvs = sprite_get_uvs(sprite, 0);
        shader_set_uniform_f(__u_atlas, columns, rows, 0, 0);
        shader_set_uniform_f(__u_shade, minimum_light, corner_shade, side_shade, 0);
        shader_set_uniform_f(__u_uvs, _uvs[0], _uvs[1], _uvs[2] - _uvs[0], _uvs[3] - _uvs[1]);
        shader_set_uniform_f(__u_sky, color_get_red(sky_color) / 255, color_get_green(sky_color) / 255, color_get_blue(sky_color) / 255);
        shader_set_uniform_f(__u_lamp, color_get_red(lamp_color) / 255, color_get_green(lamp_color) / 255, color_get_blue(lamp_color) / 255);
        shader_set_uniform_f(__u_fog, fog_start, fog_end > fog_start ? 1 / (fog_end - fog_start) : 0);
        shader_set_uniform_f(__u_fog_color, color_get_red(fog_color) / 255, color_get_green(fog_color) / 255, color_get_blue(fog_color) / 255);
        if (prepare != undefined) prepare();
    }

    /// @ignore
    static __layer = function(_layer, _cut)
    {
        if (!standard) shader_set_uniform_f(__u_tiles, columns, rows, tile_inset, _cut);
        var _texture = sprite_get_texture(sprite, 0), _far_first = _layer == 2;
        for (var _i = 0; _i < __seen_count; _i++)
        {
            var _slot = buffer_peek(__seen, (_far_first ? __seen_count - 1 - _i : _i) * 4, buffer_u32);
            var _c = _slot < array_length(__chunks) ? __chunks[_slot] : undefined;
            if (!is_struct(_c) || _c.buffers[_layer] == -1) continue;
            matrix_set(matrix_world, __place(_c));
            vertex_submit(_c.buffers[_layer], pr_trianglelist, _texture);
            triangles_drawn += _c.counts[_layer] / 3;
        }
    }

    /// @desc Draws everything that isn't see-through. x, y, z: the camera, in the room. Call it with the camera applied
    static draw = function(_x, _y, _z)
    {
        // the camera's matrices, in blocks
        var _m = matrix_multiply(matrix_multiply(matrix_build(origin_x, origin_y, origin_z, 0, 0, 0, scale, scale, scale), matrix_get(matrix_view)), matrix_get(matrix_projection));
        var _n = array_length(__chunks);
        if (buffer_get_size(__seen) < _n * 4)
        {
            buffer_delete(__seen);
            __seen = buffer_create(_n * 8, buffer_fixed, 4);
        }
        __seen_count = max(0, voxel_visible(world, _m, (_x - origin_x) / scale, (_y - origin_y) / scale, (_z - origin_z) / scale, view_distance, __seen, 0));
        __seen_count = min(__seen_count, buffer_get_size(__seen) div 4);
        buffer_set_used_size(__seen, __seen_count * 4);
        chunks_drawn = __seen_count;
        triangles_drawn = 0;
        var _before = matrix_get(matrix_world);
        __begin();
        __layer(0, 0);
        __layer(1, 0.5);
        if (!standard) shader_reset();
        matrix_set(matrix_world, _before);
    }

    /// @desc Draws water and the like, the farthest chunks first. After draw(), and after everything that stands behind it
    static draw_transparent = function()
    {
        var _before = matrix_get(matrix_world), _write = gpu_get_zwriteenable();
        gpu_set_zwriteenable(false);
        __begin();
        __layer(2, 0);
        if (!standard) shader_reset();
        gpu_set_zwriteenable(_write);
        matrix_set(matrix_world, _before);
    }

    /// @desc Frees the vertex buffers. The world stays
    static destroy = function()
    {
        if (!__alive) return;
        voxel_world_on_mesh(world, undefined);
        __alive = false;
        for (var _i = 0; _i < array_length(__chunks); _i++) __free(_i);
        __chunks = [];
        if (os_browser == browser_not_a_browser) vertex_format_delete(__format); // HTML5 has no such function, and complains
        buffer_delete(__bytes);
        buffer_delete(__seen);
    }
}
