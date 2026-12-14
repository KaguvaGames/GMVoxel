// The benchmark: the same work in plain GML and with GMVoxel. Every number is the median of several runs, on the game's own
// thread: what the frame gets longer by. The meshes also say how long the game really waits when they are made in the background.

function VoxelBench() constructor
{
    rows = [];
    lines = [];
    done = false;
    task = 0;
    side = 32;
    // hills in one chunk of 32 x 32 x 32, once as a GML array, once as a world with its neighbours
    types = array_create(side * side * side, 0);
    world = voxel_world_create(32, 32);
    demo_define_types(world);
    for (var _y = -32; _y < 64; _y++) for (var _x = -32; _x < 64; _x++)
    {
        var _h = floor(14 + 6 * dsin(_x * 9) + 5 * dcos(_y * 11));
        voxel_fill(world, _x, _y, 0, _x, _y, _h - 1, Block.Stone);
        voxel_set(world, _x, _y, _h, Block.Grass);
        if (_x < 0 || _y < 0 || _x >= 32 || _y >= 32) continue;
        for (var _z = 0; _z < _h; _z++) types[_x + _y * side + _z * side * side] = Block.Stone;
        types[_x + _y * side + _h * side * side] = Block.Grass;
    }
    voxel_world_finish(world, -1);
    format = voxel_layout_format("standard");
    bytes = buffer_create(4000000, buffer_fixed, 4);
    spot = 0;
    light = undefined;
    copy = buffer_create(side * side * side, buffer_fixed, 1);

    tasks = [
        { title: "read 10,000 blocks one by one", count: 10000, gml: function()
        {
            var _a = types, _sum = 0;
            for (var _i = 0; _i < 10000; _i++) _sum += _a[(_i & 31) + ((_i >> 5) & 31) * 32 + (_i >> 10) * 1024];
            return _sum;
        }, mine: function()
        {
            var _w = world, _sum = 0;
            for (var _i = 0; _i < 10000; _i++) _sum += voxel_get(_w, _i & 31, (_i >> 5) & 31, _i >> 10);
            return _sum;
        } },
        { title: "change 10,000 blocks one by one", count: 10000, gml: function()
        {
            spot = !spot;
            var _a = types, _t = spot ? Block.Dirt : Block.Stone;
            for (var _i = 0; _i < 10000; _i++) _a[@ (_i & 31) + ((_i >> 5) & 31) * 32 + (_i >> 10) * 1024] = _t;
        }, mine: function()
        {
            spot = !spot;
            var _w = world, _t = spot ? Block.Dirt : Block.Stone;
            for (var _i = 0; _i < 10000; _i++) voxel_set(_w, _i & 31, (_i >> 5) & 31, _i >> 10, _t);
        } },
        { title: "fill a box of 32 x 32 x 8", count: 8192, gml: function()
        {
            spot = !spot;
            var _a = types, _t = spot ? Block.Dirt : Block.Stone;
            for (var _i = 0; _i < 8192; _i++) _a[@ _i] = _t;
        }, mine: function() { spot = !spot; voxel_fill(world, 0, 0, 0, 31, 31, 7, spot ? Block.Dirt : Block.Stone); } },
        { title: "mesh of a chunk, 32 x 32 x 32 (GML: without light and dark corners)", count: 32768, gml: function()
        {
            var _v = bench_gml_mesh(types, side, format);
            vertex_delete_buffer(_v);
        }, mine: function()
        {
            var _mesh = voxel_mesh_chunk(world, 0, 0, 0, 0), _n = voxel_mesh_vertices(_mesh, -1);
            voxel_data_to_buffer(_mesh, 0, -1, bytes, 0);
            var _v = vertex_create_buffer_from_buffer_ext(bytes, format, 0, _n);
            voxel_data_destroy(_mesh);
            vertex_delete_buffer(_v);
        } },
        { title: "light of a chunk, 32 x 32 x 32", count: 32768, gml: function() { light = bench_gml_light(types, side); }, mine: function()
        {
            var _w = voxel_world_create(32, 32);
            voxel_write_box(_w, 0, 0, 0, 31, 31, 31, copy, 0, buffer_u8);
            voxel_world_finish(_w, -1);
            voxel_world_destroy(_w);
        } },
        { title: "100 rays, up to 40 blocks", count: 100, gml: function() { for (var _i = 0; _i < 100; _i++) bench_gml_ray(types, side, 16.3, 16.4, 30.2, dcos(_i * 3.6 + 0.1), dsin(_i * 3.6 + 0.1), -0.9, 40); },
            mine: function() { for (var _i = 0; _i < 100; _i++) voxel_raycast(world, 16.3, 16.4, 30.2, dcos(_i * 3.6 + 0.1), dsin(_i * 3.6 + 0.1), -0.9, 40, 1); } },
        { title: "flood through the air of a chunk", count: 1, gml: function() { bench_gml_flood(types, side); }, mine: function() { voxel_data_destroy(voxel_flood(alone, 16, 16, 31, VoxelFlood.NotMatching, 1, 100, 100000)); } },
        { title: "pack a chunk (GML: buffer_compress)", count: 1, gml: function() { buffer_delete(buffer_compress(copy, 0, 32768)); }, mine: function() { voxel_data_destroy(voxel_chunk_pack(world, 0, 0, 0)); } },
    ];

    for (var _i = 0; _i < array_length(tasks); _i++) { tasks[_i].gml = method(self, tasks[_i].gml); tasks[_i].mine = method(self, tasks[_i].mine); }
    voxel_read_box(world, 0, 0, 0, 31, 31, 31, copy, 0, buffer_u8);
    buffer_set_used_size(copy, 32768);
    // one chunk alone, as the GML side has it
    alone = voxel_world_create(32, 32);
    voxel_write_box(alone, 0, 0, 0, 31, 31, 31, copy, 0, buffer_u8);
    // the last task: changes in a world that is drawn, over some frames
    live = undefined;

    /// One task per frame
    static step = function()
    {
        if (done) return;
        if (task < array_length(tasks))
        {
            var _t = tasks[task], _gml = bench_median_of(_t.gml), _mine = bench_median_of(_t.mine);
            array_push(rows, { title: _t.title, gml: _gml, mine: _mine });
            array_push(lines, $"{_t.title}: GML {bench_number(_gml)} ms, GMVoxel {bench_number(_mine)} ms, {string_format(_gml / max(0.001, _mine), 1, 1)} times");
            show_debug_message("VX: BENCH " + lines[array_length(lines) - 1]);
            task++;
            return;
        }
        if (live == undefined)
        {
            live = { frames: 0, longest: [], changed: 0, total: 0 };
            land_world = voxel_world_create(32, 32);
            demo_define_types(land_world);
            land = new DemoLand(land_world, 12345);
            renderer = new VoxelRenderer(land_world, spr_vx_tiles, 8, 8);
            var _a = get_timer();
            land.around(0, 0, 3, 100);
            made = get_timer() - _a;
            began = get_timer();
            ready = 0;
            most = 0;
            return;
        }
        var _a = get_timer(), _changed = false;
        if (ready > 0 && live.frames mod 6 == 0) { voxel_fill_sphere(land_world, live.frames / 6 - 20, 5, voxel_top(land_world, live.frames / 6 - 20, 5, 1, 200), 3, 0); _changed = true; }
        var _waiting = renderer.update(0, 0, 40), _ms = get_timer() - _a;
        if (ready == 0)
        {
            most = max(most, _ms);
            if (_waiting > 0) return;
            ready = get_timer() - began;
            var _i = voxel_world_get_info(land_world);
            bench_line($"land of 224 x 224 blocks, {_i.chunks} chunks: light and meshes ready after {bench_number(ready)} ms, longest update {bench_number(most)} ms, {string_format(_i.memory / 1048576, 1, 1)} MB");
            return;
        }
        array_push(live.longest, _ms);
        live.frames++;
        if (live.frames < 180) return;
        array_sort(live.longest, true);
        bench_line($"a hole of 113 blocks every 6 frames: an update takes {bench_number(live.longest[90])} ms, 95 of 100 at most {bench_number(live.longest[171])} ms, the longest {bench_number(live.longest[179])} ms");
        bench_line($"{voxel_get_info().threads} threads");
        renderer.destroy();
        land.clean();
        voxel_world_destroy(land_world);
        voxel_world_destroy(world);
        voxel_world_destroy(alone);
        vertex_format_delete(format);
        buffer_delete(bytes);
        buffer_delete(copy);
        done = true;
    };

    static bench_line = function(_text) { array_push(lines, _text); show_debug_message("VX: BENCH " + _text); };

    static draw = function()
    {
        demo_text(24, 92, "milliseconds that the game stands still", #9fb3c8);
        demo_text(760, 92, "GML", #9fb3c8);
        demo_text(900, 92, "GMVoxel", #9fb3c8);
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i], _y = 124 + _i * 34;
            demo_text(24, _y, _r.title);
            demo_text(760, _y, bench_number(_r.gml), #f2cc8f);
            demo_text(900, _y, bench_number(_r.mine), #81b29a);
            demo_text(1040, _y, _r.gml >= _r.mine ? $"{string_format(_r.gml / max(0.001, _r.mine), 1, 1)} times faster" : $"{string_format(_r.mine / max(0.001, _r.gml), 1, 1)} times slower", _r.gml >= _r.mine ? #81b29a : #e07a5f);
        }
        for (var _i = array_length(rows); _i < array_length(lines); _i++) demo_text(24, 140 + _i * 34, lines[_i], #c9d6e2);
        if (!done) demo_text(24, 680, "working...", #9fb3c8);
    };
}

function bench_median_of(_f)
{
    var _times = [], _until = get_timer() + 400000;
    _f();
    repeat (25)
    {
        var _a = get_timer();
        _f();
        array_push(_times, get_timer() - _a);
        if (get_timer() > _until && array_length(_times) >= 3) break;
    }
    array_sort(_times, true);
    return _times[array_length(_times) div 2];
}
function bench_number(_us) { return string_replace_all(string_format(_us / 1000, 1, _us < 1000 ? 3 : (_us < 100000 ? 2 : 0)), " ", ""); }

// --- how one would write it in GML, with care --------------------------------------------------------------------------------

/// Faces between blocks and air, as position, colour and texture
function bench_gml_mesh(_a, _side, _format)
{
    var _v = vertex_create_buffer(), _layer = _side * _side, _i = 0, _last = _side - 1, _u = 1 / 8;
    vertex_begin(_v, _format);
    for (var _z = 0; _z < _side; _z++) for (var _y = 0; _y < _side; _y++) for (var _x = 0; _x < _side; _x++)
    {
        var _t = _a[_i];
        if (_t != 0)
        {
            var _u0 = (_t mod 8) * _u, _v0 = (_t div 8) * _u, _u1 = _u0 + _u, _v1 = _v0 + _u;
            if (_x < _last && _a[_i + 1] == 0) bench_gml_face(_v, _x + 1, _y + 1, _z + 1, 0, -1, 0, 0, 0, -1, $cccccc, _u0, _v0, _u1, _v1);
            if (_x > 0 && _a[_i - 1] == 0) bench_gml_face(_v, _x, _y, _z + 1, 0, 1, 0, 0, 0, -1, $cccccc, _u0, _v0, _u1, _v1);
            if (_y < _last && _a[_i + _side] == 0) bench_gml_face(_v, _x, _y + 1, _z + 1, 1, 0, 0, 0, 0, -1, $a6a6a6, _u0, _v0, _u1, _v1);
            if (_y > 0 && _a[_i - _side] == 0) bench_gml_face(_v, _x + 1, _y, _z + 1, -1, 0, 0, 0, 0, -1, $a6a6a6, _u0, _v0, _u1, _v1);
            if (_z == _last || _a[_i + _layer] == 0) bench_gml_face(_v, _x, _y, _z + 1, 1, 0, 0, 0, 1, 0, c_white, _u0, _v0, _u1, _v1);
            if (_z > 0 && _a[_i - _layer] == 0) bench_gml_face(_v, _x + 1, _y, _z, -1, 0, 0, 0, 1, 0, $808080, _u0, _v0, _u1, _v1);
        }
        _i++;
    }
    vertex_end(_v);
    return _v;
}
function bench_gml_face(_v, _x, _y, _z, _ax, _ay, _az, _bx, _by, _bz, _c, _u0, _v0, _u1, _v1)
{
    vertex_position_3d(_v, _x, _y, _z); vertex_colour(_v, _c, 1); vertex_texcoord(_v, _u0, _v0);
    vertex_position_3d(_v, _x + _ax, _y + _ay, _z + _az); vertex_colour(_v, _c, 1); vertex_texcoord(_v, _u1, _v0);
    vertex_position_3d(_v, _x + _ax + _bx, _y + _ay + _by, _z + _az + _bz); vertex_colour(_v, _c, 1); vertex_texcoord(_v, _u1, _v1);
    vertex_position_3d(_v, _x, _y, _z); vertex_colour(_v, _c, 1); vertex_texcoord(_v, _u0, _v0);
    vertex_position_3d(_v, _x + _ax + _bx, _y + _ay + _by, _z + _az + _bz); vertex_colour(_v, _c, 1); vertex_texcoord(_v, _u1, _v1);
    vertex_position_3d(_v, _x + _bx, _y + _by, _z + _bz); vertex_colour(_v, _c, 1); vertex_texcoord(_v, _u0, _v1);
}

/// Light from the sky: columns first, then a queue
function bench_gml_light(_a, _side)
{
    var _layer = _side * _side, _n = _layer * _side, _l = array_create(_n, 0), _queue = [], _last = _side - 1;
    for (var _c = 0; _c < _layer; _c++) for (var _i = _n - _layer + _c; _i >= 0 && _a[_i] == 0; _i -= _layer) { _l[_i] = 15; array_push(_queue, _i); }
    for (var _k = 0; _k < array_length(_queue); _k++)
    {
        var _i = _queue[_k], _v = _l[_i] - 1, _x = _i mod _side, _y = (_i div _side) mod _side;
        if (_v <= 0) continue;
        if (_x > 0 && _a[_i - 1] == 0 && _l[_i - 1] < _v) { _l[_i - 1] = _v; array_push(_queue, _i - 1); }
        if (_x < _last && _a[_i + 1] == 0 && _l[_i + 1] < _v) { _l[_i + 1] = _v; array_push(_queue, _i + 1); }
        if (_y > 0 && _a[_i - _side] == 0 && _l[_i - _side] < _v) { _l[_i - _side] = _v; array_push(_queue, _i - _side); }
        if (_y < _last && _a[_i + _side] == 0 && _l[_i + _side] < _v) { _l[_i + _side] = _v; array_push(_queue, _i + _side); }
        if (_i >= _layer && _a[_i - _layer] == 0 && _l[_i - _layer] < _v) { _l[_i - _layer] = _v; array_push(_queue, _i - _layer); }
        if (_i < _n - _layer && _a[_i + _layer] == 0 && _l[_i + _layer] < _v) { _l[_i + _layer] = _v; array_push(_queue, _i + _layer); }
    }
    return _l;
}

/// From block to block along a ray
function bench_gml_ray(_a, _side, _x, _y, _z, _dx, _dy, _dz, _far)
{
    var _bx = floor(_x), _by = floor(_y), _bz = floor(_z), _sx = sign(_dx), _sy = sign(_dy), _sz = sign(_dz), _length = point_distance_3d(0, 0, 0, _dx, _dy, _dz);
    var _ix = _length / max(0.000001, abs(_dx)), _iy = _length / max(0.000001, abs(_dy)), _iz = _length / max(0.000001, abs(_dz));
    var _tx = (_sx > 0 ? _bx + 1 - _x : _x - _bx) * _ix, _ty = (_sy > 0 ? _by + 1 - _y : _y - _by) * _iy, _tz = (_sz > 0 ? _bz + 1 - _z : _z - _bz) * _iz, _t = 0;
    repeat (200)
    {
        if (_bx < 0 || _by < 0 || _bz < 0 || _bx >= _side || _by >= _side || _bz >= _side) return -1;
        if (_a[_bx + (_by + _bz * _side) * _side] != 0) return _t;
        if (_tx < _ty && _tx < _tz) { _t = _tx; _tx += _ix; _bx += _sx; }
        else if (_ty < _tz) { _t = _ty; _ty += _iy; _by += _sy; }
        else { _t = _tz; _tz += _iz; _bz += _sz; }
        if (_t > _far) return -1;
    }
    return -1;
}

function bench_gml_flood(_a, _side)
{
    var _layer = _side * _side, _n = _layer * _side, _d = array_create(_n, -1), _queue = [16 + 16 * _side + 31 * _layer], _last = _side - 1;
    _d[_queue[0]] = 0;
    for (var _k = 0; _k < array_length(_queue); _k++)
    {
        var _i = _queue[_k], _v = _d[_i] + 1, _x = _i mod _side, _y = (_i div _side) mod _side;
        if (_x > 0 && _a[_i - 1] == 0 && _d[_i - 1] < 0) { _d[_i - 1] = _v; array_push(_queue, _i - 1); }
        if (_x < _last && _a[_i + 1] == 0 && _d[_i + 1] < 0) { _d[_i + 1] = _v; array_push(_queue, _i + 1); }
        if (_y > 0 && _a[_i - _side] == 0 && _d[_i - _side] < 0) { _d[_i - _side] = _v; array_push(_queue, _i - _side); }
        if (_y < _last && _a[_i + _side] == 0 && _d[_i + _side] < 0) { _d[_i + _side] = _v; array_push(_queue, _i + _side); }
        if (_i >= _layer && _a[_i - _layer] == 0 && _d[_i - _layer] < 0) { _d[_i - _layer] = _v; array_push(_queue, _i - _layer); }
        if (_i < _n - _layer && _a[_i + _layer] == 0 && _d[_i + _layer] < 0) { _d[_i + _layer] = _v; array_push(_queue, _i + _layer); }
    }
    return _d;
}
