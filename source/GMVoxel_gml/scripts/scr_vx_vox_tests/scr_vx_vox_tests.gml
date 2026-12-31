// The self-test's part for .vox files. pieces.vox, old.vox and harbour.vox are made by tools/make_vox.py; the cells below were worked out by
// another program, not by GMVoxel_Vox.

/// Where every voxel of pieces.vox has to be at frame 0: name, then x, y, z, palette number of each
function vt_vox_cells()
{
    return [
        ["axes", [-1, -3, 0, 2, -1, -2, 0, 2, -1, -1, 0, 2, -1, 0, 0, 2, -1, 1, 0, 1, -1, 1, 1, 3, -1, 1, 2, 3, -1, 1, 3, 3, -1, 1, 4, 3, -1, 1, 5, 3, -1, 1, 6, 3, 0, 1, 0, 1, 1, 1, 0, 1]],
        ["turned", [17, 0, 0, 2, 18, 0, 0, 2, 19, 0, 0, 2, 20, 0, 0, 2, 21, -2, 0, 1, 21, -1, 0, 1, 21, 0, 0, 1, 21, 0, 1, 3, 21, 0, 2, 3, 21, 0, 3, 3, 21, 0, 4, 3, 21, 0, 5, 3, 21, 0, 6, 3]],
        ["fallen", [-1, -23, 1, 1, -1, -23, 2, 2, -1, -23, 3, 2, -1, -23, 4, 2, -1, -23, 5, 2, -1, -22, 1, 3, -1, -21, 1, 3, -1, -20, 1, 3, -1, -19, 1, 3, -1, -18, 1, 3, -1, -17, 1, 3, 0, -23, 1, 1, 1, -23, 1, 1]],
        ["upside", [16, -22, 3, 3, 17, -22, 3, 3, 18, -22, 3, 3, 19, -22, 3, 3, 20, -22, 3, 3, 21, -22, 3, 3, 22, -22, 1, 1, 22, -22, 2, 1, 22, -22, 3, 1, 22, -21, 3, 2, 22, -20, 3, 2, 22, -19, 3, 2, 22, -18, 3, 2]],
        ["even", [-21, -2, 0, 2, -21, -1, 0, 2, -21, 0, 0, 2, -21, 1, 0, 1, -21, 1, 1, 3, -21, 1, 2, 3, -21, 1, 3, 3, -21, 1, 4, 3, -21, 1, 5, 3, -20, 1, 0, 1]],
        ["even turned", [-22, -20, 0, 2, -21, -20, 0, 2, -20, -20, 0, 2, -19, -21, 0, 1, -19, -20, 0, 1, -19, -20, 1, 3, -19, -20, 2, 3, -19, -20, 3, 3, -19, -20, 4, 3, -19, -20, 5, 3]],
        ["blink", [-22, 21, 0, 4]],
        ["secret", [39, -2, 0, 2, 39, -1, 0, 2, 39, 0, 0, 2, 39, 1, 0, 1, 39, 1, 1, 3, 39, 1, 2, 3, 39, 1, 3, 3, 39, 1, 4, 3, 39, 1, 5, 3, 40, 1, 0, 1]],
        ["hidden", [39, -22, 0, 2, 39, -21, 0, 2, 39, -20, 0, 2, 39, -19, 0, 1, 39, -19, 1, 3, 39, -19, 2, 3, 39, -19, 3, 3, 39, -19, 4, 3, 39, -19, 5, 3, 40, -19, 0, 1]],
        ["inner", [1, 32, 3, 2, 1, 33, 3, 2, 1, 34, 3, 2, 1, 35, 3, 2, 1, 36, 3, 1, 1, 36, 4, 3, 1, 36, 5, 3, 1, 36, 6, 3, 1, 36, 7, 3, 1, 36, 8, 3, 1, 36, 9, 3, 2, 36, 3, 1, 3, 36, 3, 1]],
        ["moving", [-2, 29, 12, 1, -2, 29, 13, 3, -2, 29, 14, 3, -2, 29, 15, 3, -2, 29, 16, 3, -2, 29, 17, 3, -2, 30, 12, 1, -1, 29, 12, 2, 0, 29, 12, 2, 1, 29, 12, 2]]
    ];
}

/// The blocks of a box as text: "x,y,z,type " of all that aren't air
function vt_vox_text(_w, _b)
{
    var _nx = _b.x2 - _b.x1 + 1, _ny = _b.y2 - _b.y1 + 1, _nz = _b.z2 - _b.z1 + 1, _buffer = buffer_create(_nx * _ny * _nz * 2, buffer_fixed, 2), _i = 0, _s = "";
    voxel_read_box(_w, _b.x1, _b.y1, _b.z1, _b.x2, _b.y2, _b.z2, _buffer, 0, buffer_u16);
    for (var _x = 0; _x < _nx; _x++) for (var _y = 0; _y < _ny; _y++) for (var _z = 0; _z < _nz; _z++)
    {
        var _t = buffer_peek(_buffer, ((_z * _ny + _y) * _nx + _x) * 2, buffer_u16);
        if (_t != 0) _s += $"{_b.x1 + _x},{_b.y1 + _y},{_b.z1 + _z},{_t} ";
    }
    buffer_delete(_buffer);
    return _s;
}

/// The same text from a list of cells, after quarter turns
function vt_vox_list(_cells, _turns, _dx, _dy, _dz)
{
    var _keys = [], _s = "";
    for (var _i = 0; _i < array_length(_cells); _i += 4)
    {
        var _x = _cells[_i], _y = _cells[_i + 1];
        repeat (_turns) { var _old = _x; _x = 0 - _y - 1; _y = _old; }
        array_push(_keys, [_x + _dx, _y + _dy, _cells[_i + 2] + _dz, _cells[_i + 3]]);
    }
    array_sort(_keys, function(_a, _b) { return _a[0] != _b[0] ? _a[0] - _b[0] : (_a[1] != _b[1] ? _a[1] - _b[1] : _a[2] - _b[2]); });
    for (var _i = 0; _i < array_length(_keys); _i++) _s += $"{_keys[_i][0]},{_keys[_i][1]},{_keys[_i][2]},{_keys[_i][3]} ";
    return _s;
}

function vt_vox()
{
    // what isn't a file
    vt_ok(voxel_vox_load("nothing.vox") == undefined && voxel_vox_last_error() != "", "a file that isn't there");
    vt_ok(voxel_vox_load(undefined) == undefined && voxel_vox_load_buffer(undefined) == undefined && voxel_vox_load_buffer(-1) == undefined, "no name, no buffer");
    var _b = buffer_create(64, buffer_fixed, 1);
    vt_ok(voxel_vox_load_buffer(_b) == undefined && voxel_vox_last_error() != "", "zeros");
    vt_ok(voxel_vox_load_buffer(_b, 60) == undefined && voxel_vox_load_buffer(_b, 0, 100) == undefined && voxel_vox_load_buffer(_b, -4) == undefined, "places outside");
    buffer_delete(_b);

    // everything in pieces.vox
    var _v = voxel_vox_load("pieces.vox");
    if (!vt_ok(_v != undefined, "pieces.vox: " + voxel_vox_last_error())) return undefined;
    vt_ok(voxel_vox_last_error() == "" && array_length(_v.warnings) == 0, "no warnings");
    vt_ok(array_length(_v.models) == 6 && _v.models[0].width == 3 && _v.models[0].length == 5 && _v.models[0].height == 7 && _v.models[0].count == 13 && _v.models[5].count == 0, "models");
    vt_ok(_v.colors[1] == make_color_rgb(255, 0, 0) && _v.colors[3] == make_color_rgb(0, 0, 255) && _v.colors[4] == make_color_rgb(255, 220, 120), "colours");
    vt_ok(_v.materials[4].kind == "emit" && _v.materials[5].kind == "glass" && _v.materials[6].kind == "metal" && _v.materials[1].kind == "diffuse" && _v.materials[200].kind == "diffuse", "kinds");
    vt_near(_v.materials[4].emit, 0.8, 0.0001, "emit");
    vt_near(_v.materials[4].flux, 2, 0.0001, "flux");
    vt_near(_v.materials[5].clear, 0.6, 0.0001, "clear");
    vt_near(_v.materials[6].rough, 0.2, 0.0001, "rough");
    vt_ok(_v.opacity(1) == 1 && _v.opacity(5) < 0.6 && _v.opacity(5) > 0.3, "opacity");
    vt_ok(array_length(_v.layers) == 2 && _v.layers[1].name == "secret" && _v.layers[1].hidden && !_v.layers[0].hidden, "layers");
    vt_ok(array_length(_v.notes) == 3 && _v.notes[0] == "skin" && _v.notes[2] == "Gr" + chr(252) + "n " + chr(32209), "notes");

    var _all = _v.objects(), _cells = vt_vox_cells();
    vt_ok(array_length(_all) == array_length(_cells), $"{array_length(_all)} objects");
    var _w = voxel_world_create(16, 16);
    vt_ok(_v.define_types(_w), "types");
    vt_ok(voxel_type_get(_w, 4, VoxelTypeField.Light) == 12 && voxel_type_get(_w, 4, VoxelTypeField.Extra) == 102, $"light {voxel_type_get(_w, 4, VoxelTypeField.Light)} {voxel_type_get(_w, 4, VoxelTypeField.Extra)}");
    vt_ok(voxel_type_get(_w, 5, VoxelTypeField.Render) == VoxelRender.Transparent && voxel_type_get(_w, 1, VoxelTypeField.Render) == VoxelRender.Opaque && voxel_type_get(_w, 1, VoxelTypeField.TileTop) == 1, "looks");
    vt_ok(voxel_type_get(_w, 6, VoxelTypeField.Extra) == 254, $"metal {voxel_type_get(_w, 6, VoxelTypeField.Extra)}");
    var _good = 0;
    for (var _i = 0; _i < array_length(_cells); _i++)
    {
        var _name = _cells[_i][0], _list = _cells[_i][1], _o = _v.find(_name);
        if (!vt_ok(_o != undefined && _all[_i].name == _name, $"object {_name}")) continue;
        vt_ok(_o.hidden == (_name == "secret" || _name == "hidden"), $"{_name} hidden");
        for (var _turns = 0; _turns < 4; _turns++)
        {
            voxel_world_clear(_w);
            var _options = { only: _name, hidden: true, turns: _turns }, _n = _v.place(_w, 0, 7, -9, 3, _options), _box = _v.bounds(_options);
            _box.x1 += 7; _box.x2 += 7; _box.y1 -= 9; _box.y2 -= 9; _box.z1 += 3; _box.z2 += 3;
            var _is = vt_vox_text(_w, _box), _should = vt_vox_list(_list, _turns, 7, -9, 3);
            vt_ok(_n == array_length(_list) div 4 && _is == _should, $"{_name}, {_turns} turns: {_n} blocks at {_is}, expected {_should}");
        }
    }
    // the whole scene, without what is hidden
    voxel_world_clear(_w);
    var _sum = 0;
    for (var _i = 0; _i < array_length(_cells); _i++) if (!_all[_i].hidden) _sum += array_length(_cells[_i][1]) div 4;
    vt_near(_v.place(_w, 0, 0, 0, 0), _sum, 0, "the whole scene");
    vt_ok(_v.place(_w, 0, 0, 0, 0) == 0, "once more changes nothing");
    vt_ok(voxel_get(_w, 40, -1, 0) == 0, "hidden things stay out");
    vt_ok(_v.place(_w, 0, 0, 0, 0, { only: ["axes", "even"] }) == 0 && _v.place(_w, 300, 0, 0, 0, { only: ["axes", "even"] }) == 23, "types from 300 on");
    vt_ok(_v.place(_w, 0, 0, 0, 0, { layer: 7 }) == 0 && _v.bounds({ layer: 7 }) == undefined && _v.bounds({ only: "nobody" }) == undefined, "a layer that isn't there");
    // where it is put
    voxel_world_clear(_w);
    _v.place(_w, 0, 100, 50, 20, { only: "axes", anchor: "corner" });
    vt_ok(voxel_get(_w, 100, 54, 20) == 1 && voxel_get(_w, 102, 54, 20) == 1 && voxel_get(_w, 100, 50, 20) == 2 && voxel_get(_w, 100, 54, 26) == 3, "by its corner");
    voxel_world_clear(_w);
    _v.place(_w, 0, 0, 0, 5, { only: "axes", anchor: "ground" });
    vt_ok(voxel_get(_w, -1, 2, 5) == 1 && voxel_get(_w, 1, 2, 5) == 1 && voxel_get(_w, -1, 2, 11) == 3, "by its ground");
    voxel_world_clear(_w);
    vt_ok(_v.place(_w, 0, 0.7, 0.2, 0.9, { only: "axes" }) == 13 && voxel_get(_w, -1, 1, 0) == 1, "a place between blocks");
    vt_ok(_v.place(999999, 0, 0, 0, 0) < 0 && _v.place(_w, 0, 1000000000, 0, 0) < 0, "no world, too far");

    // frames
    var _ids = "";
    for (var _f = 0; _f < 7; _f++) _ids += string(_v.find("blink", _f).model);
    vt_ok(_ids == "2342342", $"pictures of the animation {_ids}");
    var _m0 = _v.find("moving", 0), _m2 = _v.find("moving", 2), _m3 = _v.find("moving", 3), _m9 = _v.find("moving", 9);
    vt_ok(_m0.x == _m2.x && _m0.y == _m2.y && (_m3.x != _m0.x || _m3.y != _m0.y) && (_m9.x != _m3.x || _m9.y != _m3.y) && _m9.turn[8] == 1 && _m9.turn[0] == 0 - _m0.turn[0], "keys of the animation");

    // a buffer with every block
    _b = _v.model_buffer(0);
    vt_ok(buffer_get_size(_b) == 105 && buffer_peek(_b, 4 * 3 + 1, buffer_u8) == 1 && buffer_peek(_b, 0, buffer_u8) == 2 && buffer_peek(_b, 6 * 15 + 12, buffer_u8) == 3, "model_buffer");
    buffer_delete(_b);
    vt_ok(_v.model_buffer(6) == -1 && _v.model_buffer(-1) == -1 && _v.model_buffer(undefined) == -1, "no such model");

    // the palette as a picture
    var _spr = _v.get_sprite(), _surf = surface_create(128, 128), _off = "";
    vt_ok(sprite_exists(_spr) && sprite_get_width(_spr) == 128 && _spr == _v.get_sprite(), "sprite");
    surface_set_target(_surf);
    draw_clear(c_black);
    gpu_set_blendenable(false);
    draw_sprite(_spr, 0, 0, 0);
    gpu_set_blendenable(true);
    surface_reset_target();
    for (var _i = 1; _i < 8; _i++) for (var _k = 0; _k < 3; _k++)
    {
        var _c = surface_getpixel(_surf, (_i mod 16) * 8 + [1, 4, 6][_k], (_i div 16) * 8 + 4), _d = _v.colors[_i];
        if (abs(color_get_red(_c) - color_get_red(_d)) > 2 || abs(color_get_green(_c) - color_get_green(_d)) > 2 || abs(color_get_blue(_c) - color_get_blue(_d)) > 2) _off += $" {_i}";
    }
    vt_ok(_off == "", $"colours of the sprite:{_off}");
    surface_free(_surf);

    // meshes: which way a side looks, then models to draw
    var _u = voxel_world_create(8, 8);
    voxel_world_set_option(_u, VoxelOption.OpenSides, 1);
    voxel_world_set_option(_u, VoxelOption.OpenBottom, 1);
    voxel_world_set_layout(_u, "wx wy wz face");
    voxel_set(_u, 3, 4, 5, 1);
    var _mesh = voxel_mesh_chunk(_u, 0, 0, 0, 0), _wrong = 0;
    _b = voxel_data_buffer(_mesh, buffer_fixed, true);
    for (var _i = 0; _i < 36; _i++)
    {
        var _side = buffer_peek(_b, _i * 16 + 12, buffer_f32), _axis = _side div 2, _at = buffer_peek(_b, _i * 16 + _axis * 4, buffer_f32);
        if (_at != [3, 4, 5][_axis] + (_side mod 2 == 0 ? 1 : 0)) _wrong++;
    }
    vt_ok(_wrong == 0, $"side 0 is +x, 1 is -x and so on: {_wrong}");
    buffer_delete(_b);
    voxel_world_destroy(_u);
    var _model = new VoxelVoxModel(_v, 2);
    vt_ok(_model.triangles == 12 && _model.x1 == -2 && _model.x2 == 1 && _model.y1 == -2 && _model.z1 == -2, $"a model of one block: {_model.triangles} triangles, {_model.x1} to {_model.x2}");
    _model.destroy();
    _model = new VoxelVoxModel(_v, 3);
    vt_ok(array_length(_model.__parts) == 1 && _model.__parts[0].clear != -1, "glass is drawn apart");
    _model.draw(matrix_build_identity());
    _model.draw_transparent(_model.matrix_at(1, 2, 3, 45, 2));
    _model.destroy();
    _model = new VoxelVoxModel(_v, 0); // three bars, joined faces: 5 + 5 + 5 sides, less what the joint splits
    var _one = _model.triangles;
    _model.destroy();
    _model = new VoxelVoxModel(_v);
    var _bounds = _v.bounds();
    vt_ok(_one >= 28 && _one <= 60 && _model.triangles > _one * 5 && _model.x1 == _bounds.x1 && _model.y2 == _bounds.y2 && _model.z2 == _bounds.z2, $"the scene as one model: {_one}, {_model.triangles} triangles");
    _model.destroy();
    _model = new VoxelVoxModel(_v, 99);
    vt_ok(_model.triangles == 0, "a model that isn't there");
    _model.draw(matrix_build_identity());
    _model.destroy();
    var _mat = _v.object_matrix(_v.find("turned"), 100, 0, 0, 2), _p = matrix_transform_vertex(_mat, 1, 0, 0), _q = matrix_transform_vertex(_mat, 0, 0, 0);
    vt_ok(_q[0] == 140 && _p[0] == 140 && abs(_p[1] - _q[1]) == 2, "object_matrix");

    // saved and read again it is the same
    voxel_world_clear(_w);
    _v.place(_w, 0, 0, 0, 0, { hidden: true });
    var _hash = voxel_world_hash(_w);
    _b = _v.to_buffer();
    var _again = voxel_vox_load_buffer(_b), _size = buffer_get_size(_b);
    if (vt_ok(_again != undefined, "saved and loaded: " + voxel_vox_last_error()))
    {
        voxel_world_clear(_w);
        _again.place(_w, 0, 0, 0, 0, { hidden: true });
        vt_ok(voxel_world_hash(_w) == _hash, "the same blocks");
        var _b2 = _again.to_buffer(), _same = buffer_get_size(_b2) == _size;
        for (var _i = 0; _same && _i < _size; _i++) if (buffer_peek(_b, _i, buffer_u8) != buffer_peek(_b2, _i, buffer_u8)) _same = false;
        vt_ok(_same, "the same bytes the second time");
        vt_ok(_again.notes[2] == _v.notes[2] && _again.materials[4].flux == 2 && _again.layers[1].hidden && _again.find("moving", 9).turn[0] == _m9.turn[0], "names, materials, layers and frames too");
        buffer_delete(_b2);
        _again.destroy();
    }

    // damaged files: cut short, then with wrong bytes. They load or they don't, but nothing breaks
    var _loaded = 0, _refused = 0, _step = os_browser == browser_not_a_browser ? 7 : 31;
    for (var _i = 0; _i < _size; _i += _step)
    {
        var _bad = voxel_vox_load_buffer(_b, 0, _i);
        if (_bad == undefined) { _refused++; continue; }
        _loaded++;
        _bad.objects();
        _bad.destroy();
    }
    vt_ok(_refused > 10, $"cut short: {_loaded} loaded, {_refused} refused");
    _loaded = 0;
    _refused = 0;
    repeat (os_browser == browser_not_a_browser ? 1500 : 300)
    {
        var _at = vt_random(_size), _old = buffer_peek(_b, _at, buffer_u8), _new = vt_random(256);
        buffer_poke(_b, _at, buffer_u8, _new);
        var _bad = voxel_vox_load_buffer(_b);
        buffer_poke(_b, _at, buffer_u8, _old);
        if (_bad == undefined) { _refused++; continue; }
        _loaded++;
        _bad.objects(3);
        voxel_world_clear(_w);
        if (_loaded mod 8 == 0) _bad.place(_w, 0, 0, 0, 0);
        _bad.destroy();
    }
    vt_ok(_loaded + _refused > 0, "wrong bytes");
    vt_log($"  wrong bytes: {_loaded} loaded, {_refused} refused");
    buffer_delete(_b);
    // a scene that goes round in a circle
    _v.nodes[$ "n1"].children = [0, 0, 0];
    vt_ok(is_array(_v.objects()), "a circle in the scene ends");
    _v.destroy();

    // an old file: no scene
    _v = voxel_vox_load("old.vox");
    voxel_world_clear(_w);
    vt_ok(_v != undefined && _v.place(_w, 0, 0, 0, 0) == 2 && voxel_get(_w, -2, 0, 0) == 1 && voxel_get(_w, 1, -2, 4) == 2 && _v.colors[1] == make_color_rgb(10, 20, 30), "old.vox");
    _v.destroy();

    // made by the game: a file from nothing
    _v = new VoxelVox();
    vt_ok(_v.colors[1] == c_white && _v.colors[2] == make_color_rgb(255, 255, 204) && _v.colors[215] == make_color_rgb(0, 0, 51) && _v.colors[216] == make_color_rgb(238, 0, 0) && _v.colors[255] == make_color_rgb(17, 17, 17), "the palette without a palette");
    vt_ok(_v.to_buffer() == -1 && !_v.save("nothing.vox") && !file_exists("nothing.vox"), "nothing to save");
    _b = buffer_create(4 * 3 * 2, buffer_fixed, 1);
    for (var _i = 0; _i < 24; _i++) buffer_poke(_b, _i, buffer_u8, _i mod 5 == 0 ? 0 : _i);
    vt_ok(_v.add_model(4, 3, 2, _b) == 0 && _v.add_model(4, 3, 3, _b) == -1 && _v.add_model(0, 3, 2, _b) == -1 && _v.add_model(300, 1, 1, _b) == -1 && _v.models[0].count == 19, "add_model");
    vt_ok(_v.add_object(0, 2, 2, 1, { name: "box" }) && _v.add_object(0, 10, 2, 1, { name: "box turned", turns: 1, layer: 3 }) && !_v.add_object(5, 0, 0, 0) && !_v.add_object(-1, 0, 0, 0), "add_object");
    vt_ok(_v.set_color(7, c_red) && _v.set_material(7, "emit", 1, 3) && _v.set_material(8, "glass", 0.5) && _v.set_material(9, "metal", 1, 0.3) && !_v.set_material(9, "cheese") && !_v.set_color(0, c_red) && !_v.set_color(256, c_red), "colours and materials");
    vt_ok(_v.save("vt_made.vox"), "save");
    _again = voxel_vox_load("vt_made.vox");
    if (vt_ok(_again != undefined, "vt_made.vox: " + voxel_vox_last_error()))
    {
        voxel_world_clear(_w);
        _again.place(_w, 0, 0, 0, 0, { only: "box" });
        var _bad = 0;
        for (var _z = 0; _z < 2; _z++) for (var _y = 0; _y < 3; _y++) for (var _x = 0; _x < 4; _x++) if (voxel_get(_w, _x, _y, _z) != buffer_peek(_b, _x + _y * 4 + _z * 12, buffer_u8)) _bad++;
        vt_ok(_bad == 0, $"{_bad} blocks of my own model are wrong");
        vt_ok(_again.colors[7] == c_red && _again.materials[7].flux == 3 && _again.materials[8].kind == "glass" && abs(_again.materials[9].rough - 0.3) < 0.001 && _again.find("box turned").layer == 3, "its materials");
        _again.destroy();
    }
    file_delete("vt_made.vox");
    buffer_delete(_b);
    _v.destroy();

    // a world to a file and back
    var _w2 = voxel_world_create(16, 16), _n = 0;
    for (var _i = 0; _i < 3000; _i++) { var _x = vt_random(60) - 20, _y = vt_random(40) - 25, _z = vt_random(30) - 7, _t = 1 + vt_random(255); voxel_set(_w2, _x, _y, _z, _t); }
    voxel_set(_w2, 290, 3, 2, 77); // so far away that it takes a second model
    voxel_chunk_remove(_w2, 9, 9, 9);
    _v = new VoxelVox();
    _n = _v.add_world(_w2, -20, -25, -7, 290, 14, 22);
    vt_ok(_n > 2500 && array_length(_v.models) == 2, $"add_world: {_n} blocks, {array_length(_v.models)} models");
    _b = _v.to_buffer();
    _again = voxel_vox_load_buffer(_b);
    voxel_world_clear(_w);
    vt_near(_again.place(_w, 0, 0, 0, 0), _n, 0, "all of them came back");
    vt_ok(voxel_world_hash(_w) == voxel_world_hash(_w2), "the same world");
    _again.destroy();
    _v.destroy();
    _v = new VoxelVox();
    var _map = array_create(256, 0);
    _map[77] = 5;
    vt_ok(_v.add_world(_w2, 280, 0, 0, 290, 9, 9, _map) == 1 && _v.add_world(999999, 0, 0, 0, 1, 1, 1) < 0, "with a list of types");
    _v.destroy();
    buffer_delete(_b);
    voxel_world_destroy(_w2);

    // the large one
    var _time = get_timer();
    _v = voxel_vox_load("harbour.vox");
    var _load = (get_timer() - _time) / 1000;
    vt_ok(_v != undefined && array_length(_v.models) == 46 && array_length(_v.objects()) == 85, "harbour.vox: " + voxel_vox_last_error());
    voxel_world_clear(_w);
    _time = get_timer();
    _n = _v.place(_w, 0, 0, 0, 0);
    vt_log($"  harbour.vox: loaded in {string_format(_load, 1, 1)} ms, {_n} blocks placed in {string_format((get_timer() - _time) / 1000, 1, 1)} ms, {voxel_world_hash(_w)}");
    vt_ok(voxel_world_hash(_w) == VT_HARBOUR, "its checksum: " + voxel_world_hash(_w));
    _v.destroy();
    voxel_world_destroy(_w);
    return undefined;
}

#macro VT_HARBOUR "37e8df86e52958a3"
