// The autotest: calls every function of GMVoxel and checks what it did against plain GML that does the same the slow and
// simple way. Parts that need several frames return a function, which is called every frame until it returns true.

function vt_start()
{
    global.vt_state = { passed: 0, failed: 0, lines: [], part: "", index: -1, frames: 0, done: false, before: 0, bad: 0, time: 0, seed: 1, wait: undefined, parts: [], shared: {} };
    var _p = global.vt_state.parts;
    array_push(_p, ["general", vt_general], ["options", vt_options], ["chunks", vt_chunks], ["blocks", vt_blocks], ["clips", vt_clips], ["change lists", vt_changes]);
    array_push(_p, ["packing", vt_packing], ["saving a world", vt_saving], ["types and shapes", vt_types], ["light", vt_light], ["meshes", vt_meshes], ["layouts", vt_layouts]);
    array_push(_p, ["rays and boxes", vt_rays], ["walking", vt_walking], ["floods", vt_floods], ["what a camera sees", vt_camera], ["checksums", vt_checksums]);
    array_push(_p, ["live", vt_live], ["live without threads", vt_live_slices], ["one column at a time", vt_stream], ["MagicaVoxel files", vt_vox], ["shutdown", vt_shutdown]);
}

/// Call every frame until global.vt_state.done
function vt_step()
{
    var _t = global.vt_state;
    if (_t.done) return;
    _t.frames++;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (_t.frames < 1800) return;
            vt_ok(false, "this never ended");
        }
        _t.wait = undefined;
    }
    if (_t.index >= 0) vt_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms");
    _t.index++;
    _t.frames = 0;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "memory";
        var _i = voxel_get_info();
        vt_ok(_i.worlds == 0 && _i.data == 0 && _i.data_bytes == 0, $"everything was freed: {_i.worlds} worlds, {_i.data} pieces of data left");
        vt_log($"{_i.threads} threads");
        _t.done = true;
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.seed = 1 + _t.index * 100;
    var _f = _t.parts[_t.index][1];
    _t.wait = _f();
}

function vt_log(_line) { array_push(global.vt_state.lines, _line); show_debug_message("VX: " + _line); }

function vt_ok(_good, _what)
{
    if (_good) { global.vt_state.passed++; return true; }
    global.vt_state.failed++;
    if (global.vt_state.failed - global.vt_state.bad <= 12) vt_log($"  FAILED {global.vt_state.part}: {_what}   [{voxel_last_error()}]");
    return false;
}
function vt_near(_value, _expected, _error, _what) { return vt_ok(is_numeric(_value) && abs(_value - _expected) <= _error, $"{_what}: {_value}, expected {_expected}"); }
/// Expects a VoxelError as the return value, and the same from voxel_last_error_code, with a text
function vt_code(_code, _expected, _what) { return vt_ok(_code == _expected && voxel_last_error_code() == _expected && (voxel_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}"); }
/// Expects the number 0 and this error
function vt_none(_value, _expected, _what) { return vt_ok(_value == 0 && voxel_last_error_code() == _expected && voxel_last_error() != "", $"{_what}: {_value}, {voxel_last_error_code()}, expected {_expected}"); }

/// 0 to count - 1, the same on every platform
function vt_random(_count)
{
    global.vt_state.seed = (global.vt_state.seed * 75 + 74) mod 65537;
    return global.vt_state.seed mod _count;
}

// --- a small world with a copy of it in an array: 16 x 16 x 16 blocks, 8 chunks of 8 x 8 x 8 --------------------------------

#macro VT_SIDE 16

/// An array with the types of a random piece of land
function vt_land(_types)
{
    var _m = array_create(VT_SIDE * VT_SIDE * VT_SIDE, 0), _n = array_length(_types), _i = 0;
    for (var _z = 0; _z < VT_SIDE; _z++) for (var _y = 0; _y < VT_SIDE; _y++) for (var _x = 0; _x < VT_SIDE; _x++)
    {
        var _ground = 5 + ((_x * 3 + _y * 5) mod 7) / 2;
        _m[_i++] = vt_random(12) == 0 ? _types[vt_random(_n)] : (_z < _ground ? (vt_random(7) == 0 ? 0 : Block.Stone) : 0);
    }
    return _m;
}

function vt_at(_x, _y, _z) { return _x + _y * VT_SIDE + _z * VT_SIDE * VT_SIDE; }
function vt_inside(_x, _y, _z) { return _x >= 0 && _y >= 0 && _z >= 0 && _x < VT_SIDE && _y < VT_SIDE && _z < VT_SIDE; }

/// A world with the blocks of the array
function vt_world(_m)
{
    var _w = voxel_world_create(8, 8), _b = buffer_create(array_length(_m) * 2, buffer_fixed, 2);
    demo_define_types(_w);
    for (var _i = 0; _i < array_length(_m); _i++) buffer_write(_b, buffer_u16, _m[_i]);
    voxel_write_box(_w, 0, 0, 0, VT_SIDE - 1, VT_SIDE - 1, VT_SIDE - 1, _b, 0, buffer_u16);
    for (var _i = 0; _i < 8; _i++) voxel_chunk_create(_w, _i mod 2, (_i div 2) mod 2, _i div 4);
    buffer_delete(_b);
    return _w;
}

/// The whole world is what the array says
function vt_same(_w, _m, _what)
{
    var _b = buffer_create(array_length(_m) * 2, buffer_fixed, 2), _wrong = 0;
    voxel_read_box(_w, 0, 0, 0, VT_SIDE - 1, VT_SIDE - 1, VT_SIDE - 1, _b, 0, buffer_u16);
    for (var _i = 0; _i < array_length(_m); _i++) if (buffer_peek(_b, _i * 2, buffer_u16) != _m[_i]) _wrong++;
    buffer_delete(_b);
    return vt_ok(_wrong == 0, $"{_what}: {_wrong} blocks are wrong");
}

/// What the types are like, by number, read back from the world
function vt_looks(_w)
{
    var _list = [];
    for (var _i = 0; _i <= Block.Letter; _i++)
    {
        var _l = { render: voxel_type_get(_w, _i, VoxelTypeField.Render), filter: voxel_type_get(_w, _i, VoxelTypeField.Filter), glow: voxel_type_get(_w, _i, VoxelTypeField.Light), drop: voxel_type_get(_w, _i, VoxelTypeField.Drop) };
        _l.same = voxel_type_get(_w, _i, VoxelTypeField.CullSame) != 0;
        _l.corner = voxel_type_get(_w, _i, VoxelTypeField.CornerShade) != 0;
        _l.mask = voxel_type_get(_w, _i, VoxelTypeField.Mask);
        _l.solid = _l.render == VoxelRender.Opaque && voxel_type_get(_w, _i, VoxelTypeField.Shape) == 0 && _l.drop == 0;
        _l.tiles = [];
        for (var _k = 0; _k < 6; _k++) array_push(_l.tiles, voxel_type_get(_w, _i, VoxelTypeField.TileRight + _k));
        array_push(_list, _l);
    }
    return _list;
}

// --- parts ---------------------------------------------------------------------------------------------------------------

function vt_general()
{
    vt_ok(voxel_is_ready(), "ready");
    vt_ok(voxel_get_version() == "GMVoxel 1.0.0", "version " + voxel_get_version());
    var _i = voxel_get_info();
    vt_ok(_i.worlds == 0 && _i.data == 0 && _i.data_bytes == 0, "info at the start");
    vt_log($"  {_i.threads} threads of GMJobs");
    if (os_browser != browser_not_a_browser) vt_ok(_i.threads == 0, "no threads in a browser");
    var _none = [0, -1, 999999, 1.5, infinity, NaN], _b = buffer_create(64, buffer_fixed, 1);
    for (var _k = 0; _k < array_length(_none); _k++)
    {
        var _n = _none[_k], _bad = VoxelError.InvalidHandle;
        vt_code(voxel_world_destroy(_n), _bad, $"world_destroy {_n}");
        vt_code(voxel_world_clear(_n), _bad, $"world_clear {_n}");
        vt_code(voxel_world_set_option(_n, VoxelOption.Greedy, 1), _bad, $"set_option {_n}");
        vt_code(voxel_world_update(_n, 0, 0, 0), _bad, $"update {_n}");
        vt_code(voxel_set(_n, 0, 0, 0, 1), _bad, $"set {_n}");
        vt_ok(voxel_get(_n, 0, 0, 0) == 0 && voxel_last_error_code() == _bad, $"get {_n}");
        vt_code(voxel_fill(_n, 0, 0, 0, 1, 1, 1, 1), _bad, $"fill {_n}");
        vt_code(voxel_chunk_create(_n, 0, 0, 0), _bad, $"chunk_create {_n}");
        vt_code(voxel_read_box(_n, 0, 0, 0, 1, 1, 1, _b, 0, buffer_u8), _bad, $"read_box {_n}");
        vt_code(voxel_data_destroy(_n), _bad, $"data_destroy {_n}");
        vt_code(voxel_data_size(_n), _bad, $"data_size {_n}");
        vt_code(voxel_changes_count(_n), _bad, $"changes_count {_n}");
        vt_none(voxel_mesh_chunk(_n, 0, 0, 0, 0), _bad, $"mesh_chunk {_n}");
        vt_none(voxel_copy(_n, 0, 0, 0, 1, 1, 1), _bad, $"copy {_n}");
        vt_none(voxel_clip_pack(_n), _bad, $"clip_pack {_n}");
        vt_ok(voxel_raycast(_n, 0, 0, 0, 1, 0, 0, 5, 1) == undefined && voxel_last_error_code() == _bad, $"raycast {_n}");
        vt_ok(voxel_world_get_info(_n) == undefined && voxel_world_get_layout(_n) == "" && voxel_world_hash(_n) == "" && voxel_data_hash(_n) == "", $"texts of {_n}");
        vt_ok(!voxel_chunk_exists(_n, 0, 0, 0) && !voxel_world_finish(_n, 0), $"answers of {_n}");
        vt_ok(voxel_data_buffer(_n) == -1, $"data_buffer {_n}");
    }
    buffer_delete(_b);
    var _sizes = [[7, 16], [0, 0], [64, 16], [16, 4], [16, 512], [16, 24], [-8, -8]];
    for (var _k = 0; _k < array_length(_sizes); _k++) vt_none(voxel_world_create(_sizes[_k][0], _sizes[_k][1]), VoxelError.InvalidArgument, $"a world of {_sizes[_k]}");
    var _w = voxel_world_create(16, 64);
    vt_ok(_w > 0 && voxel_last_error_code() == VoxelError.Ok && voxel_last_error() == "", "a good call leaves no error");
    _i = voxel_world_get_info(_w);
    vt_ok(_i.chunk_size == 16 && _i.chunk_height == 64 && _i.chunks == 0 && _i.waiting == 0 && _i.vertex_size == 24, "an empty world");
    vt_ok(voxel_get_info().worlds == 1, "one world");
    vt_code(voxel_world_destroy(_w), VoxelError.Ok, "destroy");
    vt_code(voxel_world_destroy(_w), VoxelError.InvalidHandle, "destroy it again");
    vt_ok(voxel_get_info().worlds == 0, "no world");
}

function vt_options()
{
    var _w = voxel_world_create(16, 16);
    var _all = [[VoxelOption.Greedy, 0, 1], [VoxelOption.CornerShade, 1, 0.5], [VoxelOption.SmoothLight, 1, 0], [VoxelOption.Lighting, 1, 0], [VoxelOption.SkyLight, 1, 0], [VoxelOption.OpenSides, 0, 1],
        [VoxelOption.OpenBottom, 0, 1], [VoxelOption.WaitNeighbours, 0, 1], [VoxelOption.ViewDistance, 0, 200], [VoxelOption.Lod1, 0, 64], [VoxelOption.Lod2, 0, 128], [VoxelOption.Lod3, 0, 256],
        [VoxelOption.RightHanded, 0, 1], [VoxelOption.AtlasColumns, 16, 8], [VoxelOption.AtlasRows, 16, 4], [VoxelOption.AtlasInset, 0, 0.1], [VoxelOption.MinLight, 0.05, 0.2], [VoxelOption.SideShade, 1, 0.25], [VoxelOption.FrameBudget, 4, 2]];
    voxel_world_set_layout(_w, "compact"); // Greedy needs one without atlas places
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _o = _all[_i];
        vt_near(voxel_world_get_option(_w, _o[0]), _o[1], 0.000001, $"option {_o[0]} at first");
        vt_code(voxel_world_set_option(_w, _o[0], _o[2]), VoxelError.Ok, $"option {_o[0]}");
        vt_near(voxel_world_get_option(_w, _o[0]), _o[2], 0.000001, $"option {_o[0]} afterwards");
        vt_code(voxel_world_set_option(_w, _o[0], NaN), VoxelError.InvalidArgument, $"option {_o[0]} not a number");
    }
    vt_code(voxel_world_set_option(_w, 99, 1), VoxelError.InvalidArgument, "option 99");
    vt_code(voxel_world_set_option(_w, -1, 1), VoxelError.InvalidArgument, "option -1");
    voxel_world_destroy(_w);
}

function vt_chunks()
{
    var _w = voxel_world_create(8, 16), _b = buffer_create(4096, buffer_fixed, 4);
    vt_code(voxel_chunk_create(_w, -2, 3, 1), VoxelError.Ok, "create");
    vt_ok(voxel_chunk_exists(_w, -2, 3, 1) && !voxel_chunk_exists(_w, -2, 3, 0) && !voxel_chunk_exists(_w, -1, -1, -1), "exists");
    vt_ok(voxel_chunk_count(_w) == 1, "count");
    vt_ok(voxel_chunk_slot(_w, -2, 3, 1) == 0 && voxel_chunk_slot(_w, 0, 0, 0) == -1, "slot");
    vt_ok(voxel_set(_w, -0.5, -8.01, 15.9, 7) == 1, "a block makes a chunk");
    vt_ok(voxel_chunk_exists(_w, -1, -2, 0) && voxel_get(_w, -1, -9, 15) == 7, "coordinates are rounded down");
    vt_ok(voxel_chunk_list(_w, _b, 0) == 2, "list");
    var _seen = 0;
    for (var _i = 0; _i < 2; _i++)
    {
        var _cx = buffer_peek(_b, _i * 16, buffer_s32), _cy = buffer_peek(_b, _i * 16 + 4, buffer_s32), _cz = buffer_peek(_b, _i * 16 + 8, buffer_s32);
        if (voxel_chunk_slot(_w, _cx, _cy, _cz) == buffer_peek(_b, _i * 16 + 12, buffer_s32)) _seen++;
    }
    vt_ok(_seen == 2, "the list has places and slots");
    var _small = buffer_create(16, buffer_fixed, 4);
    vt_ok(voxel_chunk_list(_w, _small, 0) == 2, "a list that doesn't fit");
    buffer_delete(_small);
    vt_code(voxel_chunk_remove(_w, 5, 5, 5), VoxelError.NoChunk, "remove nothing");
    vt_code(voxel_chunk_remove(_w, -1, -2, 0), VoxelError.Ok, "remove");
    vt_ok(voxel_get(_w, -1, -9, 15) == 0 && voxel_chunk_count(_w) == 1, "it is gone");
    for (var _y = -5; _y <= 5; _y++) for (var _x = -5; _x <= 5; _x++) voxel_chunk_create(_w, _x, _y, 0);
    var _far = 0, _gone = voxel_chunk_remove_far(_w, 4, 4, 24); // the middle of the chunk 0, 0
    for (var _y = -5; _y <= 5; _y++) for (var _x = -5; _x <= 5; _x++) if (point_distance(0, 0, _x * 8, _y * 8) > 24) _far++;
    if (point_distance(0, 0, -16, 24) > 24) _far++;
    vt_ok(_gone == _far, $"remove_far: {_gone}, expected {_far}");
    // high land beside low land: air beside it, so that its side is drawn
    voxel_world_clear(_w);
    voxel_fill(_w, 0, 0, 0, 7, 7, 40, 1);
    voxel_fill(_w, 8, 0, 0, 15, 7, 3, 1);
    vt_ok(voxel_chunk_count(_w) == 6 && voxel_chunk_exists(_w, 1, 0, 2) && !voxel_chunk_exists(_w, -1, 0, 2), $"chunks of air beside a mountain: {voxel_chunk_count(_w)}");
    var _mesh = voxel_mesh_chunk(_w, 0, 0, 1, 0);
    vt_ok(voxel_mesh_vertices(_mesh, -1) == 8 * 16 * 6, $"the mountain's side: {voxel_mesh_vertices(_mesh, -1)}");
    voxel_data_destroy(_mesh);
    vt_code(voxel_chunk_create(_w, 100000000, 0, 0), VoxelError.OutOfRange, "too far away");
    vt_code(voxel_set(_w, 40000000, 0, 0, 1), VoxelError.OutOfRange, "a block too far away");
    vt_code(voxel_set(_w, 0, 0, 0, 65535), VoxelError.InvalidArgument, "type 65535");
    vt_code(voxel_set(_w, NaN, 0, 0, 1), VoxelError.OutOfRange, "not a number");
    vt_code(voxel_world_clear(_w), VoxelError.Ok, "clear");
    vt_ok(voxel_chunk_count(_w) == 0, "nothing left");
    buffer_delete(_b);
    voxel_world_destroy(_w);
}

function vt_blocks()
{
    var _m = vt_land([Block.Dirt, Block.Glass, Block.Water, 300, 65534]), _w = vt_world(_m);
    vt_same(_w, _m, "write_box");
    var _wrong = 0;
    for (var _i = 0; _i < 300; _i++)
    {
        var _x = vt_random(VT_SIDE), _y = vt_random(VT_SIDE), _z = vt_random(VT_SIDE), _at = vt_at(_x, _y, _z), _type = vt_random(20);
        if (voxel_get(_w, _x, _y, _z) != _m[_at]) _wrong++;
        if (voxel_set(_w, _x + 0.9, _y + 0.4, _z, _type) != (_m[_at] != _type ? 1 : 0)) _wrong++;
        _m[_at] = _type;
    }
    vt_ok(_wrong == 0, $"set and get: {_wrong} wrong answers");
    vt_same(_w, _m, "set");
    for (var _i = 0; _i < 12; _i++)
    {
        var _x1 = vt_random(12), _y1 = vt_random(12), _z1 = vt_random(12), _x2 = _x1 + vt_random(5), _y2 = _y1 + vt_random(5), _z2 = _z1 + vt_random(5), _a = vt_random(4), _b = vt_random(20), _changed = 0, _count = 0, _kind = _i mod 3;
        for (var _z = _z1; _z <= _z2; _z++) for (var _y = _y1; _y <= _y2; _y++) for (var _x = _x1; _x <= _x2; _x++)
        {
            var _at = vt_at(_x, _y, _z), _now = _m[_at];
            if (_now == _a) _count++;
            if (_kind == 0) _now = _b; else if (_kind == 1 && _now == _a) _now = _b;
            if (_kind == 2 && point_distance_3d(_x + 0.5, _y + 0.5, _z + 0.5, (_x1 + _x2 + 1) / 2, (_y1 + _y2 + 1) / 2, (_z1 + _z2 + 1) / 2) <= 1.9) _now = _b;
            if (_kind == 2) continue;
            if (_now != _m[_at]) { _m[_at] = _now; _changed++; }
        }
        vt_ok(voxel_count(_w, _x2, _y2, _z2, _x1, _y1, _z1, _a) == _count, "count, with the corners swapped");
        if (_kind == 0) vt_ok(voxel_fill(_w, _x1, _y1, _z1, _x2, _y2, _z2, _b) == _changed, "fill says how many");
        if (_kind == 1) vt_ok(voxel_replace(_w, _x1, _y1, _z1, _x2, _y2, _z2, _a, _b) == _changed, "replace says how many");
        if (_kind == 2)
        {
            var _cx = 6 + vt_random(4) + 0.25, _cy = 6 + vt_random(4) + 0.5, _cz = 6 + vt_random(4), _r = 1 + vt_random(40) / 10;
            for (var _z = 0; _z < VT_SIDE; _z++) for (var _y = 0; _y < VT_SIDE; _y++) for (var _x = 0; _x < VT_SIDE; _x++)
                if (sqr(_x + 0.5 - _cx) + sqr(_y + 0.5 - _cy) + sqr(_z + 0.5 - _cz) <= _r * _r && _m[vt_at(_x, _y, _z)] != _b) { _m[vt_at(_x, _y, _z)] = _b; _changed++; }
            var _got = voxel_fill_sphere(_w, _cx, _cy, _cz, _r, _b);
            vt_ok(_got == _changed, $"fill_sphere says how many: {_got}, expected {_changed}");
        }
    }
    vt_same(_w, _m, "fill, replace, fill_sphere");
    // boxes in buffers
    var _buffer = buffer_create(4096, buffer_fixed, 1), _bad = 0;
    vt_ok(voxel_read_box(_w, 3, 2, 1, 9, 5, 8, _buffer, 10, buffer_u8) == 7 * 4 * 8, "read_box says how many bytes");
    for (var _z = 1; _z <= 8; _z++) for (var _y = 2; _y <= 5; _y++) for (var _x = 3; _x <= 9; _x++)
        if (buffer_peek(_buffer, 10 + (_x - 3) + (_y - 2) * 7 + (_z - 1) * 28, buffer_u8) != min(255, _m[vt_at(_x, _y, _z)])) _bad++;
    vt_ok(_bad == 0, $"read_box in bytes: {_bad} wrong");
    vt_code(voxel_read_box(_w, 0, 0, 0, 15, 15, 15, _buffer, 1, buffer_u8), VoxelError.BufferTooSmall, "a buffer that is too small");
    vt_code(voxel_write_box(_w, 0, 0, 0, 15, 15, 15, _buffer, 0, buffer_u16), VoxelError.BufferTooSmall, "writing from a buffer that is too small");
    vt_code(voxel_read_box(_w, 0, 0, 0, 1, 1, 1, _buffer, 0, buffer_string), VoxelError.InvalidArgument, "a type that doesn't work");
    vt_ok(voxel_fill(_w, 0, 0, 0, 100000, 100000, 1000, 1) == VoxelError.OutOfRange, "too many blocks at once");
    // ground
    var _types = [buffer_f32, buffer_s16, buffer_u8, buffer_s32];
    for (var _t = 0; _t < 4; _t++)
    {
        var _h = [], _changed = 0;
        buffer_seek(_buffer, buffer_seek_start, 0);
        for (var _i = 0; _i < 5 * 6; _i++) { _h[_i] = vt_random(14); buffer_write(_buffer, _types[_t], _h[_i]); }
        for (var _i = 0; _i < 30; _i++) for (var _z = 2; _z < _h[_i]; _z++)
        {
            var _at = vt_at(7 + _i mod 5, 4 + _i div 5, _z);
            if (_m[_at] != _t + 1) { _m[_at] = _t + 1; _changed++; }
        }
        vt_ok(voxel_fill_heights(_w, 7, 4, 5, 6, 2, _buffer, 0, _types[_t], _t + 1) == _changed, $"fill_heights {_t} says how many");
    }
    vt_same(_w, _m, "fill_heights");
    // the highest block
    var _look = vt_looks(_w);
    _wrong = 0;
    for (var _i = 0; _i < 40; _i++)
    {
        var _x = vt_random(VT_SIDE), _y = vt_random(VT_SIDE), _mask = _i mod 2 ? 1 : 2, _below = _i mod 3 == 0 ? 6 : 1000, _top = VOXEL_NOTHING;
        for (var _z = 0; _z < VT_SIDE && _z <= _below; _z++)
        {
            var _type = _m[vt_at(_x, _y, _z)], _bits = _type == 0 ? 0 : (_type <= Block.Letter ? _look[_type].mask : 1);
            if ((_bits & _mask) != 0) _top = _z;
        }
        if (voxel_top(_w, _x, _y, _mask, _below) != _top) _wrong++;
    }
    vt_ok(_wrong == 0, $"top: {_wrong} wrong");
    buffer_delete(_buffer);
    voxel_world_destroy(_w);
}

function vt_clips()
{
    var _m = vt_land([Block.Dirt, Block.Glass, Block.Lamp]), _w = vt_world(_m);
    var _clip = voxel_copy(_w, 2, 3, 1, 6, 5, 4); // 5 x 3 x 4
    vt_ok(_clip > 0 && voxel_clip_size(_clip, 0) == 5 && voxel_clip_size(_clip, 1) == 3 && voxel_clip_size(_clip, 2) == 4, "size of a clip");
    vt_ok(voxel_clip_get(_clip, 2, 1, 3) == _m[vt_at(4, 4, 4)], "a block of a clip");
    vt_ok(voxel_clip_get(_clip, 9, 0, 0) == 0 && voxel_clip_size(_clip, 5) == VoxelError.InvalidArgument, "outside a clip");
    for (var _turns = -1; _turns < 5; _turns++)
    {
        var _skip = _turns mod 2 == 0, _cells = [], _k = ((_turns mod 4) + 4) mod 4, _changed = 0;
        for (var _z = 0; _z < 4; _z++) for (var _y = 0; _y < 3; _y++) for (var _x = 0; _x < 5; _x++)
        {
            var _type = voxel_clip_get(_clip, _x, _y, _z), _px = _x, _py = _y, _lx = 5, _ly = 3;
            repeat (_k) { var _t = _px; _px = _ly - 1 - _py; _py = _t; _t = _lx; _lx = _ly; _ly = _t; } // +x becomes +y
            if (_skip && _type == 0) continue;
            array_push(_cells, vt_at(7 + _px, 6 + _py, 8 + _z), _type);
        }
        for (var _i = 0; _i < array_length(_cells); _i += 2) if (_m[_cells[_i]] != _cells[_i + 1]) { _m[_cells[_i]] = _cells[_i + 1]; _changed++; }
        var _got = voxel_paste(_w, _clip, 7, 6, 8, _turns, _skip);
        vt_ok(_got == _changed, $"paste {_turns} says how many: {_got}, expected {_changed}");
        vt_same(_w, _m, $"paste with {_turns} turns");
    }
    var _bytes = voxel_clip_pack(_clip), _b = voxel_data_buffer(_bytes), _again = voxel_clip_unpack(_b, 0, -1), _wrong = 0;
    for (var _i = 0; _i < 60; _i++) if (voxel_clip_get(_again, _i mod 5, (_i div 5) mod 3, _i div 15) != voxel_clip_get(_clip, _i mod 5, (_i div 5) mod 3, _i div 15)) _wrong++;
    vt_ok(_again > 0 && _wrong == 0, "pack and unpack a clip");
    buffer_poke(_b, 0, buffer_u8, 0);
    vt_none(voxel_clip_unpack(_b, 0, -1), VoxelError.BadData, "a damaged clip");
    buffer_delete(_b);
    _b = buffer_create(8, buffer_fixed, 1);
    for (var _i = 0; _i < 8; _i++) buffer_write(_b, buffer_u8, _i + 1);
    var _made = voxel_clip_from_buffer(2, 2, 2, _b, 0, buffer_u8);
    vt_ok(voxel_clip_get(_made, 1, 0, 0) == 2 && voxel_clip_get(_made, 0, 1, 0) == 3 && voxel_clip_get(_made, 0, 0, 1) == 5, "a clip from a buffer");
    vt_none(voxel_clip_from_buffer(3, 2, 2, _b, 0, buffer_u8), VoxelError.BufferTooSmall, "a clip from too few bytes");
    vt_code(voxel_changes_count(_made), VoxelError.WrongKind, "a clip is no change list");
    vt_code(voxel_mesh_vertices(_made, -1), VoxelError.WrongKind, "nor a mesh");
    buffer_delete(_b);
    var _all = [_clip, _bytes, _again, _made];
    for (var _i = 0; _i < 4; _i++) vt_code(voxel_data_destroy(_all[_i]), VoxelError.Ok, "destroy");
    voxel_world_destroy(_w);
}

function vt_changes()
{
    var _m = vt_land([Block.Dirt, Block.Glass]), _w = vt_world(_m), _other = vt_world(_m);
    vt_none(voxel_changes_end(_w), VoxelError.InvalidArgument, "end without begin");
    vt_code(voxel_changes_begin(_w), VoxelError.Ok, "begin");
    vt_code(voxel_changes_begin(_w), VoxelError.Busy, "begin twice");
    var _empty = voxel_changes_end(_w);
    vt_ok(_empty > 0 && voxel_changes_count(_empty) == 0, "an empty list");
    voxel_data_destroy(_empty);
    voxel_changes_begin(_w);
    var _now = variable_clone(_m), _count = 0;
    for (var _i = 0; _i < 60; _i++)
    {
        var _x = vt_random(VT_SIDE), _y = vt_random(VT_SIDE), _z = vt_random(VT_SIDE), _type = vt_random(6);
        voxel_set(_w, _x, _y, _z, _type);
        _now[vt_at(_x, _y, _z)] = _type;
    }
    voxel_fill(_w, 6, 6, 6, 9, 9, 9, Block.Lamp);
    for (var _i = 0; _i < 64; _i++) _now[vt_at(6 + _i mod 4, 6 + (_i div 4) mod 4, 6 + _i div 16)] = Block.Lamp;
    var _list = voxel_changes_end(_w);
    for (var _i = 0; _i < array_length(_m); _i++) if (_m[_i] != _now[_i]) _count++;
    vt_ok(voxel_changes_count(_list) == _count, $"a list has what is different: {voxel_changes_count(_list)}, expected {_count}");
    var _b = buffer_create(_count * 20, buffer_fixed, 4), _wrong = 0;
    vt_ok(voxel_changes_read(_list, _b, 0) == _count, "read says how many");
    for (var _i = 0; _i < _count; _i++)
    {
        var _at = vt_at(buffer_peek(_b, _i * 20, buffer_s32), buffer_peek(_b, _i * 20 + 4, buffer_s32), buffer_peek(_b, _i * 20 + 8, buffer_s32));
        if (_m[_at] != buffer_peek(_b, _i * 20 + 12, buffer_s32) || _now[_at] != buffer_peek(_b, _i * 20 + 16, buffer_s32)) _wrong++;
    }
    vt_ok(_wrong == 0, "read");
    buffer_delete(_b);
    vt_same(_w, _now, "after the changes");
    vt_ok(voxel_changes_apply(_w, _list, true) == _count, "undo says how many");
    vt_same(_w, _m, "undo");
    vt_ok(voxel_changes_apply(_w, _list, false) == _count, "redo says how many");
    vt_same(_w, _now, "redo");
    // to another player
    var _bytes = voxel_changes_pack(_list);
    _b = voxel_data_buffer(_bytes, buffer_fixed, true);
    var _got = voxel_changes_unpack(_b, 0, -1);
    vt_ok(voxel_changes_apply(_other, _got, false) == _count && voxel_world_hash(_other) == voxel_world_hash(_w), "the same changes in another world");
    vt_log($"  {_count} changes take {buffer_get_size(_b)} bytes");
    vt_none(voxel_changes_unpack(_b, 0, buffer_get_size(_b) - 3), VoxelError.BadData, "a list that was cut off");
    buffer_delete(_b);
    voxel_data_destroy(_list);
    voxel_data_destroy(_got);
    voxel_world_destroy(_w);
    voxel_world_destroy(_other);
}

function vt_packing()
{
    var _m = vt_land([Block.Dirt, Block.Glass, 5000, 65534]), _w = vt_world(_m), _other = voxel_world_create(8, 8);
    vt_none(voxel_chunk_pack(_w, 9, 9, 9), VoxelError.NoChunk, "no such chunk");
    for (var _i = 0; _i < 8; _i++)
    {
        var _data = voxel_chunk_pack(_w, _i mod 2, (_i div 2) mod 2, _i div 4), _b = voxel_data_buffer(_data);
        vt_ok(voxel_chunk_unpack(_other, _b, 0, -1) == voxel_data_size(_data), "unpack says how many bytes");
        if (_i == 3)
        {
            // every damaged byte either says so, or gives a world that can be used
            var _before = voxel_world_hash(_other), _bad = 0;
            for (var _k = 0; _k < buffer_get_size(_b); _k += 3)
            {
                var _was = buffer_peek(_b, _k, buffer_u8);
                buffer_poke(_b, _k, buffer_u8, (_was + 1 + vt_random(255)) mod 256);
                var _r = voxel_chunk_unpack(_other, _b, 0, -1);
                if (_r < 0) { _bad++; if (voxel_last_error() == "") vt_ok(false, "no reason given"); }
                buffer_poke(_b, _k, buffer_u8, _was);
            }
            vt_ok(_bad > 10, $"{_bad} damaged chunks were refused");
            vt_code(voxel_chunk_unpack(_other, _b, 0, 5), VoxelError.BadData, "a chunk that was cut off");
            vt_code(voxel_chunk_unpack(_other, _b, 100000, -1), VoxelError.BufferTooSmall, "outside the buffer");
            voxel_world_clear(_other);
            for (var _k = 0; _k <= 3; _k++)
            {
                var _d = voxel_chunk_pack(_w, _k mod 2, (_k div 2) mod 2, 0), _c = voxel_data_buffer(_d, buffer_grow, true);
                voxel_chunk_unpack(_other, _c, 0, -1);
                buffer_delete(_c);
            }
            vt_ok(_before == voxel_world_hash(_other), "the hash is of the blocks");
        }
        buffer_delete(_b);
        voxel_data_destroy(_data);
    }
    vt_same(_other, _m, "chunks packed and unpacked");
    vt_ok(voxel_world_hash(_w) == voxel_world_hash(_other), "the same hash");
    voxel_set(_other, 3, 3, 3, 77);
    vt_ok(voxel_world_hash(_w) != voxel_world_hash(_other), "another hash");
    var _big = voxel_world_create(16, 16), _data = voxel_chunk_pack(_w, 0, 0, 0), _b = voxel_data_buffer(_data, buffer_fixed, true);
    vt_code(voxel_chunk_unpack(_big, _b, 0, -1), VoxelError.BadData, "chunks of another size");
    buffer_delete(_b);
    voxel_world_destroy(_big);
    voxel_world_destroy(_w);
    voxel_world_destroy(_other);
}

function vt_saving()
{
    var _s = global.vt_state.shared;
    _s.m = vt_land([Block.Dirt, Block.Lamp]);
    _s.w = vt_world(_s.m);
    _s.digest = voxel_world_hash(_s.w);
    _s.answers = 0;
    vt_code(voxel_world_pack(_s.w, function(_data)
    {
        var _s = global.vt_state.shared, _other = voxel_world_create(8, 8), _b = voxel_data_buffer(_data, buffer_fixed, true);
        _s.answers++;
        vt_ok(_b >= 0 && voxel_world_unpack(_other, _b, 0, -1) == 8 && voxel_world_hash(_other) == _s.digest, "a packed world has the blocks of when it was asked for");
        vt_code(voxel_world_unpack(_other, _b, 0, buffer_get_size(_b) - 1), VoxelError.BadData, "a world that was cut off");
        buffer_delete(_b);
        voxel_world_destroy(_other);
    }), VoxelError.Ok, "pack");
    voxel_world_save(_s.w, "gmvoxel_autotest_world.vox", function(_ok) { global.vt_state.shared.answers++; vt_ok(_ok, "save"); });
    voxel_fill(_s.w, 0, 0, 0, 15, 15, 3, Block.Glass); // must not be in the file
    return function()
    {
        var _s = global.vt_state.shared;
        if (_s.answers < 2) return false;
        vt_ok(voxel_world_load(_s.w, "gmvoxel_autotest_world.vox") == 8, "load says how many chunks");
        vt_ok(voxel_world_hash(_s.w) == _s.digest, "load");
        vt_ok(voxel_world_load(_s.w, "gmvoxel_autotest_nothing.vox") < 0, "a file that isn't there");
        voxel_world_destroy(_s.w);
        file_delete("gmvoxel_autotest_world.vox");
        return true;
    };
}

function vt_types()
{
    var _w = voxel_world_create(8, 8);
    vt_ok(voxel_type_get(_w, 500, VoxelTypeField.Render) == VoxelRender.Opaque && voxel_type_get(_w, 500, VoxelTypeField.TileTop) == 500 && voxel_type_get(_w, 500, VoxelTypeField.Filter) == 15, "a type nobody described");
    var _values = [[VoxelTypeField.Render, 2], [VoxelTypeField.TileRight, 11], [VoxelTypeField.TileLeft, 12], [VoxelTypeField.TileFront, 13], [VoxelTypeField.TileBack, 14], [VoxelTypeField.TileTop, 15], [VoxelTypeField.TileBottom, 16],
        [VoxelTypeField.Mask, 4], [VoxelTypeField.Filter, 3], [VoxelTypeField.Light, 9], [VoxelTypeField.CullSame, 0], [VoxelTypeField.CornerShade, 0], [VoxelTypeField.Extra, 200], [VoxelTypeField.Color, #123456], [VoxelTypeField.Drop, 5]];
    for (var _i = 0; _i < array_length(_values); _i++)
    {
        vt_code(voxel_type_set(_w, 9, _values[_i][0], _values[_i][1]), VoxelError.Ok, $"field {_values[_i][0]}");
        vt_ok(voxel_type_get(_w, 9, _values[_i][0]) == _values[_i][1], $"field {_values[_i][0]} is {voxel_type_get(_w, 9, _values[_i][0])}");
    }
    vt_ok(voxel_type_set(_w, 9, VoxelTypeField.Alpha, 0.5) == 0, "alpha");
    vt_near(voxel_type_get(_w, 9, VoxelTypeField.Alpha), 0.5, 0.003, "alpha");
    var _bad = [[9, VoxelTypeField.Render, 7], [9, VoxelTypeField.Light, 16], [9, VoxelTypeField.Filter, -1], [9, VoxelTypeField.Shape, 3], [9, 40, 1], [0, VoxelTypeField.Light, 3], [65535, VoxelTypeField.Light, 3], [9, VoxelTypeField.Extra, NaN]];
    for (var _i = 0; _i < array_length(_bad); _i++) vt_code(voxel_type_set(_w, _bad[_i][0], _bad[_i][1], _bad[_i][2]), VoxelError.InvalidArgument, $"type_set {_bad[_i]}");
    vt_ok(voxel_type_define(_w, 10, { tiles: [1, 2, 3, 4, 5, 6], render: VoxelRender.Transparent, color: c_red }) && voxel_type_get(_w, 10, VoxelTypeField.TileBottom) == 6 && voxel_type_get(_w, 10, VoxelTypeField.Filter) == 2, "type_define");
    vt_ok(!voxel_type_define(_w, 10, { light: 99 }), "type_define with a wrong value");
    // shapes
    var _a = voxel_shape_create(_w), _b = voxel_shape_create(_w);
    vt_ok(_a == 1 && _b == 2, "numbers of shapes");
    vt_code(voxel_shape_add_box(_w, _a, 0, 0, 0, 1, 1, 0.5), VoxelError.Ok, "add_box");
    vt_code(voxel_shape_add_box(_w, _a, 0, 0, 0, 2, 1, 0.5), VoxelError.InvalidArgument, "a box that is too large");
    vt_code(voxel_shape_add_box(_w, 7, 0, 0, 0, 1, 1, 0.5), VoxelError.InvalidArgument, "no such shape");
    vt_code(voxel_shape_add_quad(_w, _b, [0, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 0, 0, 1], 4, -1), VoxelError.Ok, "add_quad");
    vt_code(voxel_shape_add_quad(_w, _b, [0, 0, 1], 4, -1), VoxelError.InvalidArgument, "a quad with too few numbers");
    vt_code(voxel_shape_add_collision(_w, _b, 0, 0, 0, 1, 1, 0.25), VoxelError.Ok, "add_collision");
    var _c = voxel_shape_rotated(_w, _b, 1);
    vt_ok(_c == 3, "a turned shape");
    voxel_type_define(_w, 1, { shape: _a, tile: 1 });
    voxel_type_define(_w, 2, { shape: _b, tile: 2 });
    voxel_type_define(_w, 3, { shape: _c, tile: 3 });
    var _cross = voxel_shape_create(_w);
    voxel_shape_add_cross(_w, _cross);
    voxel_type_define(_w, 4, { shape: _cross, tile: 4, render: VoxelRender.Cutout });
    voxel_world_set_option(_w, VoxelOption.OpenSides, 1);
    voxel_world_set_option(_w, VoxelOption.OpenBottom, 1);
    var _quads = [0, 6, 1, 1, 4], _heights = [0, 0.5, 0.25, 0.25, VOXEL_NOTHING];
    for (var _i = 1; _i < 5; _i++)
    {
        voxel_set(_w, 4, 4, 4, _i);
        var _mesh = voxel_mesh_chunk(_w, 0, 0, 0, 0), _n = voxel_mesh_vertices(_mesh, -1), _hit = voxel_raycast(_w, 4.2, 4.3, 9, 0, 0, -1, 10, 1);
        vt_ok(_n == _quads[_i] * 6, $"shape {_i} has {_n / 6} faces");
        vt_ok(voxel_mesh_vertices(_mesh, _i == 4 ? VoxelRender.Cutout : VoxelRender.Opaque) == _n, $"layer of shape {_i}");
        if (_heights[_i] < 0) vt_ok(_hit == undefined, "nothing hits a plant");
        else vt_ok(_hit != undefined && abs(_hit.hit_z - 4 - _heights[_i]) < 0.0001 && _hit.type == _i && _hit.side == 4, $"a ray hits shape {_i}");
        voxel_data_destroy(_mesh);
    }
    voxel_set(_w, 4, 4, 4, 0);
    vt_ok(voxel_mesh_chunk(_w, 0, 0, 0, 0) == 0, "nothing to draw");
    voxel_world_destroy(_w);
}

/// Light the slow way: sweeps over all cells until nothing changes
function vt_slow_light(_m, _look)
{
    var _n = array_length(_m), _sky = array_create(_n, 0), _lamp = array_create(_n, 0), _again = true, _layer = VT_SIDE * VT_SIDE, _last = VT_SIDE - 1;
    for (var _i = 0; _i < _n; _i++) _lamp[_i] = _look[_m[_i]].glow;
    for (var _pass = 0; _pass < 200 && _again; _pass++)
    {
        _again = false;
        for (var _i = _n - 1; _i >= 0; _i--)
        {
            var _filter = _look[_m[_i]].filter;
            if (_filter >= 15) continue;
            var _lost = max(1, _filter), _x = _i mod VT_SIDE, _y = (_i div VT_SIDE) mod VT_SIDE, _z = _i div _layer;
            var _above = _z == _last ? 15 : _sky[_i + _layer], _s = _above == 15 && _filter == 0 ? 15 : _above - _lost, _b = _z == _last ? 0 : _lamp[_i + _layer];
            if (_z > 0) { _s = max(_s, _sky[_i - _layer] - _lost); _b = max(_b, _lamp[_i - _layer]); }
            if (_x > 0) { _s = max(_s, _sky[_i - 1] - _lost); _b = max(_b, _lamp[_i - 1]); }
            if (_x < _last) { _s = max(_s, _sky[_i + 1] - _lost); _b = max(_b, _lamp[_i + 1]); }
            if (_y > 0) { _s = max(_s, _sky[_i - VT_SIDE] - _lost); _b = max(_b, _lamp[_i - VT_SIDE]); }
            if (_y < _last) { _s = max(_s, _sky[_i + VT_SIDE] - _lost); _b = max(_b, _lamp[_i + VT_SIDE]); }
            _b -= _lost;
            if (_s > _sky[_i]) { _sky[_i] = _s; _again = true; }
            if (_b > _lamp[_i]) { _lamp[_i] = _b; _again = true; }
        }
    }
    return { sky: _sky, lamp: _lamp };
}

function vt_same_light(_w, _m, _look, _what)
{
    var _slow = vt_slow_light(_m, _look), _wrong = 0, _first = "";
    for (var _i = 0; _i < array_length(_m); _i++)
    {
        var _x = _i mod VT_SIDE, _y = (_i div VT_SIDE) mod VT_SIDE, _z = _i div (VT_SIDE * VT_SIDE), _s = voxel_get_sky_light(_w, _x, _y, _z), _b = voxel_get_block_light(_w, _x, _y, _z);
        if (_s == _slow.sky[_i] && _b == _slow.lamp[_i]) continue;
        if (_wrong++ == 0) _first = $"at {_x}, {_y}, {_z}: {_s} and {_b}, expected {_slow.sky[_i]} and {_slow.lamp[_i]}";
    }
    vt_ok(_wrong == 0, $"{_what}: {_wrong} cells, {_first}");
    return _slow;
}

function vt_light()
{
    var _m = vt_land([Block.Glass, Block.Water, Block.Leaves, Block.Lamp, Block.Ice]), _w = vt_world(_m), _look = vt_looks(_w);
    vt_ok(voxel_world_finish(_w, -1), "finish");
    vt_same_light(_w, _m, _look, "light of a new world");
    for (var _pass = 0; _pass < 3; _pass++)
    {
        for (var _i = 0; _i < 25; _i++)
        {
            var _x = vt_random(VT_SIDE), _y = vt_random(VT_SIDE), _z = vt_random(VT_SIDE), _type = [0, Block.Stone, Block.Lamp, Block.Water, Block.Leaves][vt_random(5)];
            voxel_set(_w, _x, _y, _z, _type);
            _m[vt_at(_x, _y, _z)] = _type;
        }
        if (_pass == 1) for (var _i = 0; _i < 256; _i++) _m[vt_at(_i mod 16, _i div 16, 13)] = Block.Stone; // a roof: the sky is gone
        if (_pass == 1) voxel_fill(_w, 0, 0, 13, 15, 15, 13, Block.Stone);
        voxel_world_finish(_w, -1);
        vt_same_light(_w, _m, _look, $"light after changes {_pass}");
    }
    voxel_world_clear(_w);
    voxel_chunk_create(_w, 0, 0, 0);
    voxel_world_finish(_w, -1);
    vt_near(voxel_get_brightness(_w, 2, 2, 2, 1), 1, 0.0001, "brightness by day");
    vt_near(voxel_get_brightness(_w, 2, 2, 2, 0), 0.05, 0.0001, "brightness at night");
    voxel_set(_w, 2, 2, 2, Block.Lamp);
    voxel_world_finish(_w, -1);
    vt_ok(voxel_get_block_light(_w, 2, 2, 4) == 13 && voxel_get_brightness(_w, 2, 2, 4, 0) > 0.5, "a lamp");
    voxel_world_set_option(_w, VoxelOption.Lighting, 0);
    vt_near(voxel_get_brightness(_w, 2, 2, 2, 1), 1, 0.0001, "brightness without light");
    voxel_world_destroy(_w);
}

/// Whether side `_side` of the block at x, y, z is drawn
function vt_seen(_m, _look, _x, _y, _z, _side)
{
    var _type = _m[vt_at(_x, _y, _z)], _l = _look[_type];
    if (_l.drop > 0 && _side == 4 && (_z == VT_SIDE - 1 || _m[vt_at(_x, _y, _z + 1)] != _type)) return true;
    var _fx = _x + (_side == 0) - (_side == 1), _fy = _y + (_side == 2) - (_side == 3), _fz = _z + (_side == 4) - (_side == 5);
    if (!vt_inside(_fx, _fy, _fz)) return _fz >= VT_SIDE; // sides and bottom of the world are closed
    var _other = _m[vt_at(_fx, _fy, _fz)];
    if (_look[_other].solid) return false;
    return !(_other == _type && _l.same);
}

/// Compares the mesh of a chunk with the slow rules, vertex by vertex. Returns how many faces it has
function vt_check_mesh(_w, _m, _look, _light, _cx, _cy, _cz, _what)
{
    static stride = 9 * 4;
    var _mesh = voxel_mesh_chunk(_w, _cx, _cy, _cz, 0), _total = _mesh > 0 ? voxel_mesh_vertices(_mesh, -1) : 0, _b = _mesh > 0 ? voxel_data_buffer(_mesh, buffer_fixed, true) : -1, _expected = 0, _covered = 0, _marks = array_create(8 * 8 * 8 * 6, false), _errors = 0, _first = "";
    var _ox = _cx * 8, _oy = _cy * 8, _oz = _cz * 8;
    for (var _z = 0; _z < 8; _z++) for (var _y = 0; _y < 8; _y++) for (var _x = 0; _x < 8; _x++)
        if (_look[_m[vt_at(_ox + _x, _oy + _y, _oz + _z)]].render != VoxelRender.None)
            for (var _s = 0; _s < 6; _s++) if (vt_seen(_m, _look, _ox + _x, _oy + _y, _oz + _z, _s)) _expected++;
    for (var _q = 0; _q < _total; _q += 6)
    {
        var _o = _q * stride, _side = buffer_peek(_b, _o + 12, buffer_f32), _tile = buffer_peek(_b, _o + 16, buffer_f32), _type = buffer_peek(_b, _o + 20, buffer_f32), _lo = [99, 99, 99], _hi = [-99, -99, -99];
        for (var _k = 0; _k < 6; _k++) for (var _a = 0; _a < 3; _a++)
        {
            var _v = buffer_peek(_b, _o + _k * stride + _a * 4, buffer_f32);
            _lo[_a] = min(_lo[_a], _v);
            _hi[_a] = max(_hi[_a], _v);
        }
        var _axis = _side div 2, _pa = _axis == 0 ? 1 : 0, _qa = _axis == 2 ? 1 : 2, _cell = [0, 0, 0], _l = _look[_type];
        _cell[_axis] = _side mod 2 == 0 ? ceil(_hi[_axis]) - 1 : floor(_lo[_axis]);
        // the cells it covers
        for (var _j = floor(_lo[_qa]); _j < ceil(_hi[_qa]); _j++) for (var _i = floor(_lo[_pa]); _i < ceil(_hi[_pa]); _i++)
        {
            _cell[_pa] = _i;
            _cell[_qa] = _j;
            var _mark = (_cell[0] + _cell[1] * 8 + _cell[2] * 64) * 6 + _side;
            _covered++;
            if (_marks[_mark] || _m[vt_at(_ox + _cell[0], _oy + _cell[1], _oz + _cell[2])] != _type || !vt_seen(_m, _look, _ox + _cell[0], _oy + _cell[1], _oz + _cell[2], _side) || _l.tiles[_side] != _tile)
            {
                if (_errors++ == 0) _first = $"a face of type {_type}, side {_side} at {_cell} in the chunk";
            }
            _marks[_mark] = true;
        }
        // its corners
        for (var _k = 0; _k < 6; _k++)
        {
            var _at = _o + _k * stride, _place = [buffer_peek(_b, _at, buffer_f32), buffer_peek(_b, _at + 4, buffer_f32), buffer_peek(_b, _at + 8, buffer_f32)];
            var _p = _place[_pa] > (_lo[_pa] + _hi[_pa]) / 2 ? 1 : -1, _r = _place[_qa] > (_lo[_qa] + _hi[_qa]) / 2 ? 1 : -1;
            _cell[_pa] = _p > 0 ? ceil(_hi[_pa]) - 1 : floor(_lo[_pa]);
            _cell[_qa] = _r > 0 ? ceil(_hi[_qa]) - 1 : floor(_lo[_qa]);
            var _f = [_ox + _cell[0], _oy + _cell[1], _oz + _cell[2]];
            _f[_axis] += _side mod 2 == 0 ? 1 : -1;
            if (vt_is(_m, _look, _f, "solid")) _f[_axis] -= _side mod 2 == 0 ? 1 : -1; // the lower top of water under a block
            var _ca = [_f[0], _f[1], _f[2]], _cb = [_f[0], _f[1], _f[2]], _cc = [_f[0], _f[1], _f[2]];
            _ca[_pa] += _p;
            _cb[_qa] += _r;
            _cc[_pa] += _p;
            _cc[_qa] += _r;
            var _da = vt_is(_m, _look, _ca, "corner"), _db = vt_is(_m, _look, _cb, "corner"), _dc = vt_is(_m, _look, _cc, "corner"), _corner = _l.render == VoxelRender.Transparent ? 3 : (_da && _db ? 0 : 3 - _da - _db - _dc);
            var _own = vt_lit(_light, _f), _sa = vt_is(_m, _look, _ca, "solid"), _sb = vt_is(_m, _look, _cb, "solid"), _sc = vt_is(_m, _look, _cc, "solid") || (_sa && _sb);
            var _la = _sa ? _own : vt_lit(_light, _ca), _lb = _sb ? _own : vt_lit(_light, _cb), _lc = _sc ? _own : vt_lit(_light, _cc);
            var _sky = (_own[0] + _la[0] + _lb[0] + _lc[0]) / 60, _lamp = (_own[1] + _la[1] + _lb[1] + _lc[1]) / 60;
            if (abs(buffer_peek(_b, _at + 24, buffer_f32) - _corner / 3) > 0.001 || abs(buffer_peek(_b, _at + 28, buffer_f32) - _sky) > 0.001 || abs(buffer_peek(_b, _at + 32, buffer_f32) - _lamp) > 0.001)
            {
                if (_errors++ == 0) _first = $"a corner of type {_type}, side {_side} at {_cell}: {buffer_peek(_b, _at + 24, buffer_f32) * 3} {buffer_peek(_b, _at + 28, buffer_f32) * 60} {buffer_peek(_b, _at + 32, buffer_f32) * 60}, expected {_corner} {_sky * 60} {_lamp * 60}";
            }
        }
    }
    if (_b >= 0) buffer_delete(_b);
    vt_ok(_errors == 0 && _covered == _expected, $"{_what}, chunk {_cx} {_cy} {_cz}: {_covered} faces, expected {_expected}, {_errors} errors: {_first}");
    return _total / 6;
}
/// solid or corner of a cell; what lies beside or under the world counts as solid, without darkening corners
function vt_is(_m, _look, _c, _what)
{
    if (!vt_inside(_c[0], _c[1], _c[2])) return _what == "solid" && _c[2] < VT_SIDE;
    var _l = _look[_m[vt_at(_c[0], _c[1], _c[2])]];
    return _what == "solid" ? _l.solid : (_l.corner && _l.render != VoxelRender.None);
}
function vt_lit(_light, _c)
{
    if (vt_inside(_c[0], _c[1], _c[2])) { var _i = vt_at(_c[0], _c[1], _c[2]); return [_light.sky[_i], _light.lamp[_i]]; }
    return [_c[2] >= VT_SIDE ? 15 : 0, 0];
}

function vt_meshes()
{
    var _m = vt_land([Block.Grass, Block.Glass, Block.Water, Block.Leaves, Block.Lamp, Block.Ice, Block.Wood]), _w = vt_world(_m), _look = vt_looks(_w), _plain = 0, _joined = 0;
    vt_code(voxel_world_set_layout(_w, "x y z face tile type ao sky block"), VoxelError.Ok, "layout");
    voxel_world_finish(_w, -1);
    var _light = vt_same_light(_w, _m, _look, "light");
    for (var _i = 0; _i < 8; _i++) _plain += vt_check_mesh(_w, _m, _look, _light, _i mod 2, (_i div 2) mod 2, _i div 4, "plain");
    voxel_world_set_option(_w, VoxelOption.Greedy, 1);
    // also after changes right at the borders of the chunks
    for (var _i = 0; _i < 20; _i++)
    {
        var _x = 6 + vt_random(4), _y = 6 + vt_random(4), _z = 6 + vt_random(4), _type = [0, Block.Stone, Block.Water][vt_random(3)];
        voxel_set(_w, _x, _y, _z, _type);
        _m[vt_at(_x, _y, _z)] = _type;
    }
    voxel_fill(_w, 0, 0, 10, 15, 12, 10, Block.Stone);
    for (var _i = 0; _i < 16 * 13; _i++) _m[vt_at(_i mod 16, _i div 16, 10)] = Block.Stone;
    voxel_world_finish(_w, -1);
    _light = vt_same_light(_w, _m, _look, "light after changes");
    for (var _i = 0; _i < 8; _i++) _joined += vt_check_mesh(_w, _m, _look, _light, _i mod 2, (_i div 2) mod 2, _i div 4, "joined");
    vt_log($"  {_plain} faces in the plain mesh, {_joined} in those of the changed land that the joined ones cover");
    vt_none(voxel_mesh_chunk(_w, 7, 7, 7, 0), VoxelError.NoChunk, "no such chunk");
    vt_none(voxel_mesh_chunk(_w, 0, 0, 0, 4), VoxelError.InvalidArgument, "level of detail 4");
    var _a = voxel_mesh_chunk(_w, 0, 0, 0, 0), _b = voxel_mesh_chunk(_w, 0, 0, 0, 2);
    vt_ok(_b > 0 && voxel_mesh_vertices(_b, -1) < voxel_mesh_vertices(_a, -1), "fewer triangles far away");
    vt_ok(voxel_mesh_vertices(_a, VoxelRender.Opaque) + voxel_mesh_vertices(_a, VoxelRender.Cutout) + voxel_mesh_vertices(_a, VoxelRender.Transparent) == voxel_mesh_vertices(_a, -1), "layers");
    vt_ok(voxel_data_size(_a) == voxel_mesh_vertices(_a, -1) * 36, "bytes of a mesh");
    voxel_data_destroy(_a);
    voxel_data_destroy(_b);
    voxel_world_destroy(_w);
}

function vt_layouts()
{
    var _w = voxel_world_create(8, 8), _bad = ["", "x y huh", "x:u9", "x:u8*", "x:u8 y:u8 z:u8", "x y z |"];
    for (var _i = 0; _i < 5; _i++) vt_code(voxel_world_set_layout(_w, _bad[_i]), VoxelError.InvalidArgument, $"the layout \"{_bad[_i]}\"");
    vt_code(voxel_world_set_layout(_w, _bad[5]), VoxelError.Ok, "a line at the end");
    var _all = [["standard", 24], ["compact", 16], ["x y z | nx ny nz | r:u8n g:u8n b:u8n a:u8n | u v", 36], ["x:u8 y:u8 z:u8 extra:u8 | cx:u8 cy:u8 ao:u8n face:u8", 8], ["wx wy wz type", 16]];
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        vt_code(voxel_world_set_layout(_w, _all[_i][0]), VoxelError.Ok, _all[_i][0]);
        var _format = voxel_layout_format(_all[_i][0]);
        vt_ok(voxel_world_get_info(_w).vertex_size == _all[_i][1] && voxel_world_get_layout(_w) != "", $"size of {_all[_i][0]}");
        if (_i == 4) { vt_ok(_format != undefined, "four numbers in one"); }
        if (_format != undefined && os_browser == browser_not_a_browser) vertex_format_delete(_format);
    }
    vt_ok(voxel_layout_format("x y z nx ny nz") == undefined, "no attribute of six numbers");
    // a lone block, PO_1's way: 8 bytes a vertex
    voxel_world_set_option(_w, VoxelOption.OpenSides, 1);
    voxel_world_set_option(_w, VoxelOption.OpenBottom, 1);
    voxel_world_set_option(_w, VoxelOption.AtlasColumns, 8);
    voxel_type_define(_w, 1, { tile: 10, extra: 7 });
    voxel_set(_w, 3, 4, 5, 1);
    voxel_world_set_layout(_w, "x:u8 y:u8 z:u8 extra:u8 | cx:u8 cy:u8 ao:u8n face:u8");
    var _mesh = voxel_mesh_chunk(_w, 0, 0, 0, 0), _b = voxel_data_buffer(_mesh, buffer_fixed, true), _good = buffer_get_size(_b) == 36 * 8, _sides = array_create(6, 0);
    for (var _i = 0; _i < 36 && _good; _i++)
    {
        var _x = buffer_peek(_b, _i * 8, buffer_u8), _y = buffer_peek(_b, _i * 8 + 1, buffer_u8), _z = buffer_peek(_b, _i * 8 + 2, buffer_u8), _cx = buffer_peek(_b, _i * 8 + 4, buffer_u8), _cy = buffer_peek(_b, _i * 8 + 5, buffer_u8);
        _good = (_x == 3 || _x == 4) && (_y == 4 || _y == 5) && (_z == 5 || _z == 6) && buffer_peek(_b, _i * 8 + 3, buffer_u8) == 7 && (_cx == 2 || _cx == 3) && (_cy == 1 || _cy == 2) && buffer_peek(_b, _i * 8 + 6, buffer_u8) == 255;
        _sides[buffer_peek(_b, _i * 8 + 7, buffer_u8)]++;
    }
    vt_ok(_good && array_equals(_sides, [6, 6, 6, 6, 6, 6]), "bytes of a vertex");
    buffer_delete(_b);
    voxel_world_destroy(_w);
}

/// The nearest block that a box hits on its way, tried with every block. A ray is a box without size. Returns the part of the way, 2 = none
function vt_slow_sweep(_m, _look, _x, _y, _z, _wide, _long, _high, _dx, _dy, _dz, _mask)
{
    var _best = 2;
    for (var _i = 0; _i < array_length(_m); _i++)
    {
        var _type = _m[_i];
        if (_type == 0 || (_look[_type].mask & _mask) == 0) continue;
        var _bx = _i mod VT_SIDE, _by = (_i div VT_SIDE) mod VT_SIDE, _bz = _i div (VT_SIDE * VT_SIDE), _in = 0, _out = 1, _t1, _t2;
        _t1 = (_bx - _wide / 2 - _x) / _dx; _t2 = (_bx + 1 + _wide / 2 - _x) / _dx;
        _in = max(_in, min(_t1, _t2)); _out = min(_out, max(_t1, _t2));
        if (_in >= _out) continue;
        _t1 = (_by - _long / 2 - _y) / _dy; _t2 = (_by + 1 + _long / 2 - _y) / _dy;
        _in = max(_in, min(_t1, _t2)); _out = min(_out, max(_t1, _t2));
        if (_in >= _out) continue;
        _t1 = (_bz - _high - _z) / _dz; _t2 = (_bz + 1 - _z) / _dz;
        _in = max(_in, min(_t1, _t2)); _out = min(_out, max(_t1, _t2));
        if (_in < _out) _best = min(_best, _in);
    }
    return _best;
}

function vt_rays()
{
    var _m = vt_land([Block.Glass, Block.Water, Block.Leaves]), _w = vt_world(_m), _look = vt_looks(_w), _hits = 0, _swept = 0;
    for (var _i = 0; _i < 40; _i++)
    {
        var _x = vt_random(1600) / 100 + 0.0031, _y = vt_random(1600) / 100 + 0.0047, _z = 9 + vt_random(700) / 100 + 0.0059, _dx = vt_random(200) / 10 - 9.97, _dy = vt_random(200) / 10 - 9.93, _dz = vt_random(150) / -10 - 0.51, _mask = _i mod 4 == 0 ? 3 : 1;
        var _far = point_distance_3d(0, 0, 0, _dx, _dy, _dz), _hit = voxel_raycast(_w, _x, _y, _z, _dx, _dy, _dz, _far, _mask), _slow = vt_slow_sweep(_m, _look, _x, _y, _z, 0, 0, 0, _dx, _dy, _dz, _mask);
        if (_slow > 1) vt_ok(_hit == undefined, "a ray hits nothing");
        else if (vt_ok(_hit != undefined, $"a ray hits something after {_slow}"))
        {
            _hits++;
            vt_near(_hit.distance, _slow * _far, 0.0001, "distance of a ray");
            vt_ok(_hit.type == _m[vt_at(_hit.x, _hit.y, _hit.z)], "type of the block");
            vt_near(_hit.hit_x, _x + _dx * _slow, 0.0001, "place it hit");
            if (_hit.side >= 0)
            {
                var _s = _hit.side;
                vt_ok(_hit.next_x == _hit.x + (_s == 0) - (_s == 1) && _hit.next_y == _hit.y + (_s == 2) - (_s == 3) && _hit.next_z == _hit.z + (_s == 4) - (_s == 5), "the block in front");
            }
        }
        // a box
        var _wide = 0.3 + vt_random(20) / 10, _long = 0.3 + vt_random(20) / 10, _high = 0.5 + vt_random(20) / 10;
        if (!voxel_box_free(_w, _x, _y, _z, _wide, _long, _high, _mask)) continue;
        _hit = voxel_sweep_box(_w, _x, _y, _z, _wide, _long, _high, _dx, _dy, _dz, _mask);
        _slow = vt_slow_sweep(_m, _look, _x, _y, _z, _wide, _long, _high, _dx, _dy, _dz, _mask);
        if (_slow > 1) vt_ok(_hit == undefined, "a box hits nothing");
        else if (vt_ok(_hit != undefined, $"a box hits something after {_slow}")) { _swept++; vt_near(_hit.distance, _slow, 0.0001, "part of the way of a box"); }
    }
    vt_ok(_hits > 10 && _swept > 10, $"{_hits} rays and {_swept} boxes hit something");
    // is a box free?
    var _wrong = 0, _free = 0;
    for (var _i = 0; _i < 200; _i++)
    {
        var _x = vt_random(160) / 10 + 0.03, _y = vt_random(160) / 10 + 0.03, _z = vt_random(160) / 10 + 0.03, _hit = false;
        for (var _bz = floor(_z); _bz <= floor(_z + 1.8); _bz++) for (var _by = floor(_y - 0.3); _by <= floor(_y + 0.3); _by++) for (var _bx = floor(_x - 0.3); _bx <= floor(_x + 0.3); _bx++)
            if (vt_inside(_bx, _by, _bz) && _m[vt_at(_bx, _by, _bz)] != 0 && (_look[_m[vt_at(_bx, _by, _bz)]].mask & 1) != 0) _hit = true;
        if (voxel_box_free(_w, _x, _y, _z, 0.6, 0.6, 1.8, 1) == _hit) _wrong++;
        _free += !_hit;
    }
    vt_ok(_wrong == 0 && _free > 10, $"box_free: {_wrong} wrong, {_free} free");
    vt_code(voxel_box_free(_w, 1, 1, 1, -1, 1, 1, 1) ? 1 : voxel_last_error_code(), VoxelError.InvalidArgument, "a box of negative size");
    vt_ok(voxel_raycast(_w, 1, 1, 1, 0, 0, 0, 5, 1) == undefined, "a ray without direction");
    voxel_world_destroy(_w);
}

function vt_walking()
{
    var _w = voxel_world_create(16, 16);
    demo_define_types(_w);
    voxel_fill(_w, -20, -20, 0, 20, 20, 0, Block.Stone);
    voxel_fill(_w, 5, -20, 1, 5, 20, 1, Block.Slab);
    voxel_fill(_w, 6, -20, 1, 20, 20, 1, Block.Stone);
    voxel_fill(_w, 10, -20, 2, 10, 20, 4, Block.Stone);
    var _x = 0.5, _y = 0.5, _z = 3, _m = undefined, _steps = 0;
    for (var _i = 0; _i < 50; _i++)
    {
        _m = voxel_move_box(_w, _x, _y, _z, 0.6, 0.6, 1.8, 0, 0, -0.1, 0, 1);
        _z = _m.z;
        if (_m.on_ground) break;
    }
    vt_near(_z, 1, 0.001, "it falls onto the ground");
    vt_ok(_m.blocked_z && _m.ground_type == Block.Stone, "and knows what it stands on");
    for (var _i = 0; _i < 120; _i++)
    {
        _m = voxel_move_box(_w, _x, _y, _z, 0.6, 0.6, 1.8, 0.1, 0.02, -0.05, 0.6, 1);
        _x = _m.x; _y = _m.y; _z = _m.z;
        _steps += _m.stepped;
    }
    vt_near(_z, 2, 0.001, "up the slab and up the next half");
    vt_ok(_steps == 2, $"{_steps} steps");
    vt_near(_x, 9.7, 0.002, "until the wall");
    vt_ok(_m.blocked_x && !_m.blocked_y, "along the wall it goes on");
    vt_near(_y, 0.5 + 120 * 0.02, 0.01, "as far as it should");
    _m = voxel_move_box(_w, 4, 0.5, 1, 0.6, 0.6, 1.8, 2, 0, 0, 0, 1);
    vt_near(_m.x, 4.7, 0.001, "a slab stops who can't step up");
    _m = voxel_move_box(_w, 0.5, 0.5, 30, 0.6, 0.6, 1.8, 0, 0, -200, 0, 1);
    vt_near(_m.z, 1, 0.001, "nothing falls through, however fast");
    vt_ok(voxel_move_box(_w, 0.5, 0.5, 30, 0.6, 0.6, 1.8, 0, 0, -500, 0, 1) == undefined && voxel_last_error_code() == VoxelError.OutOfRange, "too far at once");
    _m = voxel_move_box(_w, 0, 0, 1, 0.6, 0.6, 1.8, NaN, 0, 0, 0, 1);
    vt_ok(_m == undefined && voxel_last_error_code() == VoxelError.InvalidArgument, "not a number");
    voxel_world_destroy(_w);
}

function vt_floods()
{
    var _m = vt_land([Block.Glass, Block.Dirt]), _w = vt_world(_m), _look = vt_looks(_w);
    for (var _i = 0; _i < 9; _i++)
    {
        var _mode = _i mod 3, _x = vt_random(VT_SIDE), _y = vt_random(VT_SIDE), _z = vt_random(VT_SIDE), _start = _m[vt_at(_x, _y, _z)], _max = _i < 3 ? 5 : 100;
        // the same with a list in GML
        var _d = array_create(array_length(_m), -1), _list = [], _sum = 0;
        var _fits = method({ mode: _mode, start: _start, look: _look }, function(_type) { return mode == VoxelFlood.SameType ? _type == start : ((_type != 0 && (look[_type].mask & 1) != 0) == (mode == VoxelFlood.Matching)); });
        if (_fits(_start)) { array_push(_list, vt_at(_x, _y, _z)); _d[_list[0]] = 0; }
        for (var _k = 0; _k < array_length(_list); _k++)
        {
            var _at = _list[_k], _cx = _at mod VT_SIDE, _cy = (_at div VT_SIDE) mod VT_SIDE, _cz = _at div (VT_SIDE * VT_SIDE), _far = _d[_at];
            _sum += _far;
            if (_far >= _max) continue;
            for (var _s = 0; _s < 6; _s++)
            {
                var _nx = _cx + (_s == 0) - (_s == 1), _ny = _cy + (_s == 2) - (_s == 3), _nz = _cz + (_s == 4) - (_s == 5);
                if (!vt_inside(_nx, _ny, _nz)) continue;
                var _n = vt_at(_nx, _ny, _nz);
                if (_d[_n] >= 0 || !_fits(_m[_n])) continue;
                _d[_n] = _far + 1;
                array_push(_list, _n);
            }
        }
        var _flood = voxel_flood(_w, _x, _y, _z, _mode, 1, _max, 100000), _count = voxel_data_size(_flood) / 16, _wrong = 0, _got = 0, _last = 0;
        if (_count > 0)
        {
            var _b = voxel_data_buffer(_flood);
            for (var _k = 0; _k < _count; _k++)
            {
                var _far = buffer_peek(_b, _k * 16 + 12, buffer_s32);
                if (_d[vt_at(buffer_peek(_b, _k * 16, buffer_s32), buffer_peek(_b, _k * 16 + 4, buffer_s32), buffer_peek(_b, _k * 16 + 8, buffer_s32))] != _far || _far < _last) _wrong++;
                _got += _far;
                _last = _far;
            }
            buffer_delete(_b);
        }
        vt_ok(_count == array_length(_list) && _wrong == 0 && _got == _sum, $"flood {_mode}: {_count} blocks, expected {array_length(_list)}, {_wrong} wrong");
        if (_flood > 0) voxel_data_destroy(_flood);
    }
    voxel_fill(_w, 4, 4, 4, 8, 8, 8, Block.Bricks);
    voxel_fill(_w, 5, 5, 5, 7, 7, 7, 0);
    var _room = voxel_flood(_w, 6, 6, 6, VoxelFlood.NotMatching, 1, 100, 1000);
    vt_ok(voxel_data_size(_room) == 27 * 16 && voxel_flood_complete(_room), "a closed room");
    voxel_data_destroy(_room);
    _room = voxel_flood(_w, 6, 6, 6, VoxelFlood.NotMatching, 1, 100, 10);
    vt_ok(voxel_data_size(_room) == 10 * 16 && !voxel_flood_complete(_room), "a limit");
    voxel_data_destroy(_room);
    voxel_world_destroy(_w);
}

function vt_camera()
{
    var _w = voxel_world_create(16, 16), _b = buffer_create(4096, buffer_fixed, 4);
    for (var _y = -4; _y <= 4; _y++) for (var _x = -4; _x <= 4; _x++) voxel_fill(_w, _x * 16 + 4, _y * 16 + 4, 4, _x * 16 + 8, _y * 16 + 8, 8, Block.Stone);
    voxel_world_set_option(_w, VoxelOption.OpenSides, 1);
    voxel_world_on_mesh(_w, function(_slot, _cx, _cy, _cz, _mesh, _opaque, _cutout, _transparent, _lod) { if (_mesh > 0) voxel_data_destroy(_mesh); });
    voxel_world_finish(_w, -1);
    var _proj = matrix_build_projection_perspective_fov(60, 16 / 9, 0.1, 1000);
    for (var _turn = 0; _turn < 360; _turn += 45)
    {
        var _view = matrix_build_lookat(8, 8, 12, 8 + dcos(_turn) * 10, 8 + dsin(_turn) * 10, 12, 0, 0, 1);
        var _n = voxel_visible(_w, matrix_multiply(_view, _proj), 8, 8, 12, 0, _b, 0), _seen = {}, _missing = 0, _behind = 0, _last = -1, _sorted = true;
        for (var _i = 0; _i < _n; _i++) _seen[$ string(buffer_peek(_b, _i * 4, buffer_u32))] = true;
        for (var _y = -4; _y <= 4; _y++) for (var _x = -4; _x <= 4; _x++)
        {
            var _dx = _x * 16, _dy = _y * 16, _front = _dx * dcos(_turn) + _dy * dsin(_turn), _side = abs(_dy * dcos(_turn) - _dx * dsin(_turn)), _in = variable_struct_exists(_seen, string(voxel_chunk_slot(_w, _x, _y, 0)));
            if (_front > 1 && _side < _front && !_in) _missing++;
            if (_front < -20 && _in) _behind++;
        }
        vt_ok(_missing == 0 && _behind == 0, $"looking to {_turn}: {_missing} chunks are missing, {_behind} are behind");
    }
    var _matrix = matrix_multiply(matrix_build_lookat(8, 8, 12, 20, 8, 12, 0, 0, 1), _proj), _all = voxel_visible(_w, _matrix, 8, 8, 12, 0, _b, 0), _close = voxel_visible(_w, _matrix, 8, 8, 12, 30, _b, 0);
    vt_ok(_close > 0 && _close < _all, $"a distance: {_close} of {_all}");
    vt_code(voxel_visible(_w, [1, 2, 3], 0, 0, 0, 0, _b, 0), VoxelError.InvalidArgument, "a matrix of 3 numbers");
    buffer_delete(_b);
    voxel_world_on_mesh(_w, undefined);
    voxel_world_destroy(_w);
}

/// A world made of whole numbers only, and the checksums of its blocks and meshes
function vt_sums(_threads)
{
    voxel_use_threads(_threads);
    global.vt_state.seed = 4711;
    var _w = voxel_world_create(16, 32), _out = [];
    demo_define_types(_w);
    var _h = buffer_create(48 * 48 * 2, buffer_fixed, 2);
    for (var _y = 0; _y < 48; _y++) for (var _x = 0; _x < 48; _x++) buffer_write(_h, buffer_s16, 12 + (_x * _x + _y * 3) mod 11 + (_x div 5 + _y div 7) mod 6);
    voxel_fill_heights(_w, 0, 0, 48, 48, 0, _h, 0, buffer_s16, Block.Stone);
    buffer_delete(_h);
    voxel_replace(_w, 0, 0, 0, 47, 47, 16, Block.Air, Block.Water);
    for (var _i = 0; _i < 30; _i++)
    {
        // one by one: browsers work out the arguments of a call in another order
        var _x = vt_random(48), _y = vt_random(48), _z = vt_random(24), _r = 1 + vt_random(30) / 10, _t = vt_random(4);
        voxel_fill_sphere(_w, _x, _y, _z, _r, [Block.Air, Block.Dirt, Block.Lamp, Block.Leaves][_t]);
    }
    for (var _i = 0; _i < 60; _i++)
    {
        var _x = vt_random(48), _y = vt_random(48), _z = 10 + vt_random(20), _t = vt_random(5);
        voxel_set(_w, _x, _y, _z, [Block.Stairs, Block.Slab, Block.Flower, Block.Glass, Block.StairsYBack][_t]);
    }
    array_push(_out, voxel_world_hash(_w));
    var _layouts = ["standard", "compact", "x y z nx ny nz u v tu tv ao sky block light shade"];
    for (var _l = 0; _l < 3; _l++)
    {
        voxel_world_set_option(_w, VoxelOption.Greedy, 0);
        voxel_world_set_layout(_w, _layouts[_l]);
        voxel_world_set_option(_w, VoxelOption.Greedy, _l == 1);
        voxel_world_finish(_w, -1);
        var _text = "", _bytes = 0;
        for (var _y = 0; _y < 3; _y++) for (var _x = 0; _x < 3; _x++) for (var _lod = 0; _lod < 4; _lod++)
        {
            var _mesh = voxel_mesh_chunk(_w, _x, _y, 0, _lod);
            if (_mesh <= 0) continue;
            _text += voxel_data_hash(_mesh);
            _bytes += voxel_data_size(_mesh);
            voxel_data_destroy(_mesh);
        }
        array_push(_out, $"{md5_string_utf8(_text)} {_bytes}");
    }
    voxel_world_destroy(_w);
    voxel_use_threads(true);
    return _out;
}

#macro VT_SUMS ["7bcb97cdde6d7a2e", "3b80a6786e1d6273cb9762b8561480ac 3971952", "ebefe3014c02d07f05005be17fad5072 2306112", "d4f9eb2241ee6c2840b9f84b1de43701 9929880"]

function vt_checksums()
{
    var _a = vt_sums(true), _b = vt_sums(false), _expected = VT_SUMS;
    vt_ok(array_equals(_a, _b), "the same with and without threads");
    for (var _i = 0; _i < 4; _i++)
    {
        vt_log($"  checksum {_i}: {_a[_i]}");
        vt_ok(_a[_i] == _expected[_i], $"checksum {_i} is the same on every platform");
    }
}

/// Changes a world that is being drawn, and looks after how many frames each change is there
function vt_live()
{
    var _s = global.vt_state.shared;
    _s.w = voxel_world_create(16, 16);
    demo_define_types(_s.w);
    _s.renderer = new VoxelRenderer(_s.w, spr_vx_tiles, 8, 8);
    voxel_fill(_s.w, -48, -48, -16, 47, 47, 5, Block.Stone);
    voxel_fill(_s.w, -48, -48, 6, 47, 47, 6, Block.Grass);
    _s.turn = 0;
    _s.at = 0;
    _s.worst = 0;
    _s.told = undefined;
    _s.calm = 0;
    _s.seen = false;
    _s.stage = 0;
    // a second pair of ears behind the renderer's
    _s.renderer.__mesh_before = _s.renderer.__mesh;
    voxel_world_on_mesh(_s.w, method(_s.renderer, function(_slot, _cx, _cy, _cz, _mesh, _opaque, _cutout, _transparent, _lod)
    {
        global.vt_state.shared.told = [_cx, _cy, _cz];
        __mesh(_slot, _cx, _cy, _cz, _mesh, _opaque, _cutout, _transparent, _lod);
    }));
    return function()
    {
        var _s = global.vt_state.shared, _waiting = _s.renderer.update(0, 0, 8);
        _s.at++;
        // nothing is waiting: the last meshes come with the events of this frame or the next
        _s.calm = _waiting > 0 ? 0 : _s.calm + 1;
        _waiting = _s.calm < 3;
        if (_s.stage == 0)
        {
            if (_waiting > 0 || _s.at < 10) return false;
            vt_log($"  72 chunks were ready after {_s.at} frames");
            var _have = 0;
            for (var _i = 0; _i < array_length(_s.renderer.__chunks); _i++) if (is_struct(_s.renderer.__chunks[_i])) _have++;
            vt_ok(_have == 36, $"{_have} chunks have something to draw");
            _s.stage = 1;
        }
        else if (_s.stage == 1 && _s.told == undefined) { if (_s.at > 60) { vt_ok(false, "a change never showed"); _s.told = [0, 0, 0]; } return false; }
        else if (_s.stage == 1)
        {
            if (!_s.seen) _s.worst = max(_s.worst, _s.at);
            _s.seen = true;
            if (_waiting > 0) return false;
            _s.turn++;
        }
        if (_s.turn < 20)
        {
            voxel_set(_s.w, -30 + _s.turn * 3, 20 - _s.turn * 2, 7 - (_s.turn mod 3), _s.turn mod 2 ? Block.Lamp : 0);
            if (_s.turn mod 2 == 0) voxel_set(_s.w, -30 + _s.turn * 3, 20 - _s.turn * 2, 6, 0);
            _s.told = undefined;
            _s.seen = false;
            _s.at = 0;
            return false;
        }
        vt_log($"  a change is there after at most {_s.worst} frames");
        vt_ok(_s.worst <= 3, $"{_s.worst} frames");
        // what the renderer has is what the world would make now
        var _wrong = 0;
        for (var _i = 0; _i < array_length(_s.renderer.__chunks); _i++)
        {
            var _c = _s.renderer.__chunks[_i];
            if (!is_struct(_c)) continue;
            var _mesh = voxel_mesh_chunk(_s.w, _c.cx, _c.cy, _c.cz, 0);
            if (voxel_mesh_vertices(_mesh, -1) != _c.counts[0] + _c.counts[1] + _c.counts[2]) _wrong++;
            voxel_data_destroy(_mesh);
        }
        vt_ok(_wrong == 0, $"{_wrong} chunks on the screen are old");
        _s.renderer.destroy();
        voxel_world_destroy(_s.w);
        return true;
    };
}

function vt_live_slices()
{
    vt_ok(voxel_use_threads(false) == 0, "no threads");
    var _next = vt_live();
    global.vt_state.shared.next = _next;
    return function()
    {
        var _f = global.vt_state.shared.next;
        if (!_f()) return false;
        voxel_use_threads(true);
        return true;
    };
}

/// Chunks that come and go around a walker, with WaitNeighbours, a view distance and levels of detail
function vt_stream()
{
    var _s = global.vt_state.shared;
    _s.w = voxel_world_create(16, 16);
    demo_define_types(_s.w);
    voxel_world_set_option(_s.w, VoxelOption.WaitNeighbours, 1);
    voxel_world_set_option(_s.w, VoxelOption.ViewDistance, 60);
    voxel_world_set_option(_s.w, VoxelOption.Lod1, 40);
    _s.renderer = new VoxelRenderer(_s.w, spr_vx_tiles, 8, 8);
    _s.x = 0;
    _s.calm = 0;
    return function()
    {
        var _s = global.vt_state.shared, _cx = floor(_s.x / 16);
        for (var _y = -4; _y <= 4; _y++) for (var _x = _cx - 4; _x <= _cx + 4; _x++)
            if (!voxel_chunk_exists(_s.w, _x, _y, 0)) voxel_fill(_s.w, _x * 16, _y * 16, 0, _x * 16 + 15, _y * 16 + 15, 3 + real((_x * 3 + _y) & 7), Block.Grass);
        voxel_chunk_remove_far(_s.w, _s.x, 8, 100);
        var _waiting = _s.renderer.update(_s.x, 8, 10);
        if (_s.x < 400) { _s.x += 8; return false; }
        _s.calm = _waiting > 0 ? 0 : _s.calm + 1;
        if (_s.calm < 3) return false;
        var _near = 0, _far = 0, _wrong = 0;
        for (var _i = 0; _i < array_length(_s.renderer.__chunks); _i++)
        {
            var _c = _s.renderer.__chunks[_i];
            if (!is_struct(_c)) continue;
            if (!voxel_chunk_exists(_s.w, _c.cx, _c.cy, _c.cz)) _wrong++;
            if (_c.lod == 0) _near++; else _far++;
        }
        vt_ok(_near > 10 && _far > 5 && _wrong == 0, $"{_near} chunks in full, {_far} coarser, {_wrong} that are gone");
        vt_ok(voxel_world_get_info(_s.w).chunks < 160, $"{voxel_world_get_info(_s.w).chunks} chunks are left");
        _s.renderer.destroy();
        voxel_world_destroy(_s.w);
        return true;
    };
}

function vt_shutdown()
{
    var _w = vt_world(vt_land([Block.Glass])), _clip = voxel_copy(_w, 0, 0, 0, 3, 3, 3);
    voxel_world_on_mesh(_w, function(_slot, _cx, _cy, _cz, _mesh) { if (voxel_data_size(_mesh) > 0) vt_ok(false, "a mesh after the end"); });
    voxel_world_update(_w, 0, 0, 0);
    voxel_shutdown();
    var _i = voxel_get_info();
    vt_ok(_i.worlds == 0 && _i.data == 0, "shutdown frees everything");
    vt_code(voxel_data_size(_clip), VoxelError.InvalidHandle, "a clip afterwards");
    _w = voxel_world_create(8, 8);
    vt_ok(_w > 0 && voxel_set(_w, 1, 1, 1, 1) == 1, "it can start again");
    voxel_world_destroy(_w);
    global.vt_state.shared = {};
}
