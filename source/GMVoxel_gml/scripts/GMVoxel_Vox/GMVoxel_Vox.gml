// MagicaVoxel files (.vox) for GMVoxel, in GML. Copy this script and the shader shd_voxel_vox beside GMVoxel_Tools when your game
// loads .vox files; nothing else needs them. docs/VOX.md explains everything.
//
// MagicaVoxel's y goes away from you when x goes to the right; GameMaker's comes towards you. Files are turned round when they are read and
// again when they are written, so nothing is mirrored: all numbers here are GMVoxel's, with z up.

#macro VOX_LIMIT_OBJECTS 65536
#macro VOX_LIMIT_DEPTH 64

global.__vox_error = "";

/// @func voxel_vox_load(filename)
/// @desc Reads a .vox file of MagicaVoxel. Free it with destroy() when its models and its sprite aren't used any more
/// @param {String} filename
/// @returns {Struct.VoxelVox} undefined: voxel_vox_last_error() says why
function voxel_vox_load(_filename)
{
    if (!is_string(_filename) || !file_exists(_filename)) { global.__vox_error = $"no file {_filename}"; return undefined; }
    var _buffer = buffer_load(_filename);
    if (_buffer < 0) { global.__vox_error = $"{_filename} can't be read"; return undefined; }
    var _vox = voxel_vox_load_buffer(_buffer);
    buffer_delete(_buffer);
    return _vox;
}

/// @func voxel_vox_load_buffer(buffer, [offset], [size])
/// @desc The same from bytes in a buffer: a download, or a file of an archive. The buffer isn't needed afterwards
/// @param {Id.Buffer} buffer
/// @param {Real} [offset]
/// @param {Real} [size] -1 = to the end
/// @returns {Struct.VoxelVox} undefined: voxel_vox_last_error() says why
function voxel_vox_load_buffer(_buffer, _offset = 0, _size = -1)
{
    global.__vox_error = "";
    if (!is_numeric(_buffer) && !is_handle(_buffer)) { global.__vox_error = "that is no buffer"; return undefined; }
    if (!buffer_exists(_buffer)) { global.__vox_error = "there is no such buffer"; return undefined; }
    var _all = buffer_get_size(_buffer);
    if (_size < 0) _size = _all - _offset;
    if (_offset < 0 || _offset + _size > _all) { global.__vox_error = "this place is outside the buffer"; return undefined; }
    if (buffer_get_used_size(_buffer) < _offset + _size) buffer_set_used_size(_buffer, _offset + _size); // an extension filled it: buffer_copy would copy nothing
    var _vox = new VoxelVox(), _tell = buffer_tell(_buffer);
    try { _vox.__read(_buffer, _offset, _offset + _size); }
    catch (_e) { global.__vox_error = is_string(_e) ? _e : $"the file is damaged: {_e.message}"; }
    buffer_seek(_buffer, buffer_seek_start, _tell);
    if (global.__vox_error == "") return _vox;
    _vox.destroy();
    return undefined;
}

/// @func voxel_vox_last_error()
/// @desc What was wrong with the last file ("" when it worked)
/// @returns {String}
function voxel_vox_last_error() { return global.__vox_error; }

/// @func VoxelVox()
/// @desc What a .vox file has in it. voxel_vox_load makes one; `new VoxelVox()` is an empty one, to fill and to save.
///       models: array of { width, length, height, count }. colors, alphas (0 to 255), materials: arrays of 256, by palette number;
///       number 0 is "no block". layers: array of { id, name, hidden }. notes: names of the palette's rows. warnings: array of texts.
function VoxelVox() constructor
{
    version = 150;
    models = [];
    colors = array_create(256, c_white);
    alphas = array_create(256, 255);
    materials = array_create(256, undefined);
    layers = [];
    notes = [];
    warnings = [];
    nodes = {};          // the scene as the file has it: transforms, groups and shapes, by "n" + number
    next_node = 0;
    __sprite = -1;
    __world = 0;         // makes the meshes of VoxelVoxModel

    // --- reading ---------------------------------------------------------------------------------------------------------

    /// @ignore the palette of files without one
    static __palette = function()
    {
        var _steps = [255, 204, 153, 102, 51, 0], _at = 1, _ramp = [238, 221, 187, 170, 136, 119, 85, 68, 34, 17];
        for (var _r = 0; _r < 6; _r++) for (var _g = 0; _g < 6; _g++) for (var _b = 0; _b < 6; _b++)
            if (_at < 216) { colors[_at] = make_color_rgb(_steps[_r], _steps[_g], _steps[_b]); _at++; }
        for (var _k = 0; _k < 4; _k++) for (var _i = 0; _i < 10; _i++)
        {
            var _v = _ramp[_i];
            colors[_at] = make_color_rgb(_k == 0 || _k == 3 ? _v : 0, _k == 1 || _k == 3 ? _v : 0, _k >= 2 ? _v : 0);
            _at++;
        }
    };

    /// @ignore
    static __int = function(_b, _end)
    {
        if (buffer_tell(_b) + 4 > _end) throw "the file ends too early";
        return buffer_read(_b, buffer_s32);
    };

    /// @ignore a text: its length, then its bytes
    static __text = function(_b, _end)
    {
        var _n = __int(_b, _end), _at = buffer_tell(_b);
        if (_n < 0 || _at + _n > _end) throw "a text in the file is too long";
        if (_n == 0) return "";
        var _copy = buffer_create(_n + 1, buffer_fixed, 1);
        buffer_copy(_b, _at, _n, _copy, 0);
        buffer_poke(_copy, _n, buffer_u8, 0);
        var _text = buffer_read(_copy, buffer_string);
        buffer_delete(_copy);
        buffer_seek(_b, buffer_seek_start, _at + _n);
        return _text;
    };

    /// @ignore names and values, one after the other. Not a struct: some names can't be fields on HTML5
    static __dict = function(_b, _end)
    {
        var _n = __int(_b, _end), _list = [];
        if (_n < 0 || _n * 8 > _end - buffer_tell(_b)) throw "a list in the file is too long";
        repeat (_n)
        {
            var _key = __text(_b, _end), _value = __text(_b, _end);
            array_push(_list, _key, _value);
        }
        return _list;
    };

    /// @ignore
    static __find = function(_dict, _key, _else = "")
    {
        for (var _i = 0; _i < array_length(_dict); _i += 2) if (_dict[_i] == _key) return _dict[_i + 1];
        return _else;
    };

    /// @ignore a number from a text, whatever is in it
    static __number = function(_text, _else)
    {
        if (_text == "") return _else;
        var _v = _else;
        try { _v = real(_text); } catch (_e) { _v = _else; }
        return is_nan(_v) || is_infinity(_v) ? _else : _v;
    };

    /// @ignore
    static __value = function(_dict, _key, _else) { return __number(__find(_dict, _key), _else); };

    /// @ignore what the words of a material mean
    static __material = function(_dict)
    {
        var _kind = __find(_dict, "_type", "_diffuse"), _weight = __value(_dict, "_weight", 1), _m = { kind: "diffuse", emit: 0, flux: 0, metal: 0, rough: 0.1, clear: 0, ior: 0.3, words: _dict };
        _m.rough = clamp(__value(_dict, "_rough", 0.1), 0, 1);
        _m.ior = __value(_dict, "_ior", 0.3);
        if (_kind == "_emit")
        {
            _m.kind = "emit";
            _m.emit = clamp(__value(_dict, "_emit", _weight), 0, 1);
            _m.flux = clamp(__value(_dict, "_flux", 0), 0, 8);
        }
        else if (_kind == "_metal")
        {
            _m.kind = "metal";
            _m.metal = clamp(__value(_dict, "_metal", _weight), 0, 1);
        }
        else if (_kind == "_glass" || _kind == "_blend" || _kind == "_media" || _kind == "_cloud")
        {
            _m.kind = "glass";
            _m.clear = clamp(__value(_dict, "_trans", __value(_dict, "_alpha", _weight)), 0, 1);
        }
        return _m;
    };

    /// @ignore a rotation from its byte: three rows of three numbers, turned round for GMVoxel's y
    static __turn = function(_byte)
    {
        var _a = real(_byte & 3), _b = real((_byte >> 2) & 3), _m = [1, 0, 0, 0, 1, 0, 0, 0, 1];
        if (_byte < 0 || _a == 3 || _b == 3 || _a == _b)
        {
            array_push(warnings, $"{_byte} is no rotation");
            return _m;
        }
        var _c = 3 - _a - _b;
        _m = array_create(9, 0);
        _m[_a] = (_byte & 16) != 0 ? -1 : 1;
        _m[3 + _b] = (_byte & 32) != 0 ? -1 : 1;
        _m[6 + _c] = (_byte & 64) != 0 ? -1 : 1;
        return __mirror(_m);
    };

    /// @ignore the same rotation when y goes the other way
    static __mirror = function(_m)
    {
        return [_m[0], 0 - _m[1], _m[2], 0 - _m[3], _m[4], 0 - _m[5], _m[6], 0 - _m[7], _m[8]];
    };

    /// @ignore
    static __read = function(_b, _from, _end)
    {
        if (_end - _from < 20) throw "this is no .vox file: too short";
        buffer_seek(_b, buffer_seek_start, _from);
        if (buffer_read(_b, buffer_u32) != 0x20584f56) throw "this is no .vox file of MagicaVoxel";
        version = buffer_read(_b, buffer_s32);
        if (buffer_read(_b, buffer_u32) != 0x4e49414d) throw "the file is damaged: MAIN isn't there";
        var _own = __int(_b, _end);
        __int(_b, _end);
        if (_own < 0 || buffer_tell(_b) + _own > _end) throw "the file is damaged: MAIN is too long";
        buffer_seek(_b, buffer_seek_relative, _own);
        var _size = undefined, _other = 0;
        while (buffer_tell(_b) + 12 <= _end)
        {
            var _id = buffer_read(_b, buffer_u32), _bytes = buffer_read(_b, buffer_s32), _children = buffer_read(_b, buffer_s32), _at = buffer_tell(_b), _stop = _at + _bytes;
            if (_bytes < 0 || _children < 0 || _stop + _children > _end) throw "the file is damaged: a part is longer than the file";
            switch (_id)
            {
                case 0x455a4953: // SIZE
                    _size = [0, 0, 0]; // one by one: calls inside [ ] have no certain order
                    for (var _i = 0; _i < 3; _i++) _size[_i] = __int(_b, _stop);
                    if (min(_size[0], _size[1], _size[2]) < 1 || max(_size[0], _size[1], _size[2]) > 256) throw $"a model of {_size[0]} x {_size[1]} x {_size[2]} is not possible";
                    break;
                case 0x495a5958: // XYZI
                    if (_size == undefined) throw "the file is damaged: a model without a size";
                    var _n = __int(_b, _stop);
                    if (_n < 0 || _n * 4 > _stop - buffer_tell(_b)) throw "the file is damaged: a model has too few voxels";
                    var _data = buffer_create(max(4, _n * 4), buffer_fixed, 1);
                    if (_n > 0) buffer_copy(_b, buffer_tell(_b), _n * 4, _data, 0);
                    array_push(models, { width: _size[0], length: _size[1], height: _size[2], count: _n, __data: _data });
                    _size = undefined;
                    break;
                case 0x41424752: // RGBA
                    if (_bytes < 1024) throw "the file is damaged: the palette is too short";
                    for (var _i = 1; _i < 256; _i++)
                    {
                        var _cr = buffer_read(_b, buffer_u8), _cg = buffer_read(_b, buffer_u8), _cb = buffer_read(_b, buffer_u8);
                        colors[_i] = make_color_rgb(_cr, _cg, _cb);
                        alphas[_i] = buffer_read(_b, buffer_u8);
                    }
                    break;
                case 0x4c54414d: // MATL
                    var _which = __int(_b, _stop);
                    materials[real(_which & 255)] = __material(__dict(_b, _stop));
                    break;
                case 0x5454414d: // MATT, before version 0.99
                    var _old = __int(_b, _stop), _type = __int(_b, _stop);
                    if (buffer_tell(_b) + 4 > _stop) throw "the file is damaged: a material is too short";
                    materials[real(_old & 255)] = __material(["_type", ["_diffuse", "_metal", "_glass", "_emit"][clamp(_type, 0, 3)], "_weight", string_format(buffer_read(_b, buffer_f32), 1, 6)]);
                    break;
                case 0x4e52546e: // nTRN
                    var _node = __int(_b, _stop), _words = __dict(_b, _stop), _t = { kind: "transform", name: __find(_words, "_name"), hidden: __find(_words, "_hidden") == "1", repeats: __find(_words, "_loop") == "1", child: 0, layer: -1, frames: [] };
                    _t.child = __int(_b, _stop);
                    __int(_b, _stop);
                    _t.layer = __int(_b, _stop);
                    var _frames = __int(_b, _stop);
                    if (_frames < 0 || _frames * 4 > _stop - buffer_tell(_b)) throw "the file is damaged: too many frames";
                    repeat (_frames)
                    {
                        var _f = __dict(_b, _stop), _way = string_split(__find(_f, "_t", "0 0 0"), " ", true), _three = array_length(_way) >= 3;
                        array_push(_t.frames, {
                            frame: __value(_f, "_f", 0),
                            turn: __turn(__value(_f, "_r", 4)),
                            x: _three ? floor(__number(_way[0], 0)) : 0,
                            y: _three ? 0 - floor(__number(_way[1], 0)) : 0,
                            z: _three ? floor(__number(_way[2], 0)) : 0
                        });
                    }
                    __put(_node, _t);
                    break;
                case 0x5052476e: // nGRP
                    _node = __int(_b, _stop);
                    _words = __dict(_b, _stop);
                    var _g = { kind: "group", name: __find(_words, "_name"), hidden: __find(_words, "_hidden") == "1", children: [] }, _count = __int(_b, _stop);
                    if (_count < 0 || _count * 4 > _stop - buffer_tell(_b)) throw "the file is damaged: too many children";
                    repeat (_count) array_push(_g.children, __int(_b, _stop));
                    __put(_node, _g);
                    break;
                case 0x5048536e: // nSHP
                    _node = __int(_b, _stop);
                    _words = __dict(_b, _stop);
                    var _s = { kind: "shape", name: __find(_words, "_name"), hidden: __find(_words, "_hidden") == "1", repeats: __find(_words, "_loop") == "1", models: [] };
                    _count = __int(_b, _stop);
                    if (_count < 0 || _count * 8 > _stop - buffer_tell(_b)) throw "the file is damaged: too many models";
                    repeat (_count)
                    {
                        var _model = __int(_b, _stop), _mw = __dict(_b, _stop);
                        array_push(_s.models, { model: _model, frame: __value(_mw, "_f", 0) });
                    }
                    __put(_node, _s);
                    break;
                case 0x5259414c: // LAYR
                    var _lid = __int(_b, _stop);
                    _words = __dict(_b, _stop);
                    array_push(layers, { id: _lid, name: __find(_words, "_name"), hidden: __find(_words, "_hidden") == "1" });
                    break;
                case 0x45544f4e: // NOTE
                    _count = __int(_b, _stop);
                    if (_count < 0 || _count * 4 > _stop - buffer_tell(_b)) throw "the file is damaged: too many notes";
                    repeat (_count) array_push(notes, __text(_b, _stop));
                    break;
                default: // PACK, IMAP (how the editor sorts its palette), rOBJ and rCAM (its renderer), and what comes later
                    _other++;
            }
            buffer_seek(_b, buffer_seek_start, _stop + _children);
        }
        if (array_length(models) == 0) throw "there is no model in this file";
    };

    /// @ignore
    static __put = function(_id, _node)
    {
        if (_id < 0) throw "the file is damaged: a node with a wrong number";
        nodes[$ "n" + string(_id)] = _node;
        next_node = max(next_node, _id + 1);
    };

    // --- the scene -------------------------------------------------------------------------------------------------------

    /// @desc Everything that stands in the scene, as an array of { model, name, layer, hidden, turn, x, y, z }. x, y, z is where the model's
    ///       middle is and turn how it is turned (3 rows of 3 numbers). Files without a scene give their models one over the other.
    ///       frame: of the animation of the file, 0 = the first
    static objects = function(_frame = 0)
    {
        var _list = [];
        if (nodes[$ "n0"] == undefined)
        {
            var _n = array_length(models);
            if (_n > 0)
            {
                var _which = real(floor(abs(_frame)) mod _n);
                array_push(_list, { model: _which, name: "", layer: -1, hidden: false, turn: [1, 0, 0, 0, 1, 0, 0, 0, 1], x: 0, y: 0, z: models[_which].height div 2 });
            }
            return _list;
        }
        __walk("n0", [1, 0, 0, 0, 1, 0, 0, 0, 1], 0, 0, 0, "", -1, false, _frame, 0, _list, { left: VOX_LIMIT_OBJECTS });
        return _list;
    };

    /// @ignore which of the frames counts: the last one that isn't later
    static __at_frame = function(_list, _frame, _repeats)
    {
        var _n = array_length(_list), _best = 0;
        if (_n == 0) return -1;
        var _last = _list[_n - 1].frame;
        if (_repeats && _last > 0) _frame = _frame mod (_last + 1);
        for (var _i = 0; _i < _n; _i++) if (_list[_i].frame <= _frame && _list[_i].frame >= _list[_best].frame) _best = _i;
        return _best;
    };

    /// @ignore
    static __walk = function(_key, _m, _x, _y, _z, _name, _layer, _hidden, _frame, _depth, _list, _limit)
    {
        var _node = nodes[$ _key];
        _limit.left--;
        if (_node == undefined || _depth > VOX_LIMIT_DEPTH || _limit.left < 0) return;
        _hidden = _hidden || _node.hidden;
        if (_node.name != "") _name = _node.name;
        if (_node.kind == "transform")
        {
            if (_node.layer >= 0) _layer = _node.layer;
            for (var _i = 0; _i < array_length(layers); _i++) if (layers[_i].id == _node.layer && layers[_i].hidden) _hidden = true;
            var _i = __at_frame(_node.frames, _frame, _node.repeats);
            if (_i >= 0)
            {
                var _f = _node.frames[_i];
                _x += _m[0] * _f.x + _m[1] * _f.y + _m[2] * _f.z;
                _y += _m[3] * _f.x + _m[4] * _f.y + _m[5] * _f.z;
                _z += _m[6] * _f.x + _m[7] * _f.y + _m[8] * _f.z;
                _m = __times(_m, _f.turn);
            }
            __walk("n" + string(_node.child), _m, _x, _y, _z, _name, _layer, _hidden, _frame, _depth + 1, _list, _limit);
        }
        else if (_node.kind == "group")
        {
            for (var _i = 0; _i < array_length(_node.children); _i++)
                __walk("n" + string(_node.children[_i]), _m, _x, _y, _z, _name, _layer, _hidden, _frame, _depth + 1, _list, _limit);
        }
        else
        {
            var _i = __at_frame(_node.models, _frame, _node.repeats), _model = _i < 0 ? -1 : _node.models[_i].model;
            if (_model >= 0 && _model < array_length(models)) array_push(_list, { model: _model, name: _name, layer: _layer, hidden: _hidden, turn: _m, x: _x, y: _y, z: _z });
        }
    };

    /// @ignore
    static __times = function(_a, _b)
    {
        var _m = array_create(9, 0);
        for (var _r = 0; _r < 3; _r++) for (var _c = 0; _c < 3; _c++)
        {
            var _v = 0;
            for (var _k = 0; _k < 3; _k++) _v += _a[_r * 3 + _k] * _b[_k * 3 + _c];
            _m[_r * 3 + _c] = _v;
        }
        return _m;
    };

    /// @desc The first object with this name, undefined = none
    static find = function(_name, _frame = 0)
    {
        var _list = objects(_frame);
        for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i].name == _name) return _list[_i];
        return undefined;
    };

    /// @ignore a quarter turn from +x to +y, `turns` times
    static __quarter = function(_turns)
    {
        _turns = real(floor(_turns) & 3);
        var _c = [1, 0, -1, 0][_turns], _s = [0, 1, 0, -1][_turns];
        return [_c, 0 - _s, 0, _s, _c, 0, 0, 0, 1];
    };

    /// @ignore an object after turning and moving the whole scene
    static __moved = function(_o, _q, _x, _y, _z)
    {
        return { model: _o.model, name: _o.name, layer: _o.layer, hidden: _o.hidden, turn: __times(_q, _o.turn), x: _q[0] * _o.x + _q[1] * _o.y + _x, y: _q[3] * _o.x + _q[4] * _o.y + _y, z: _o.z + _z };
    };

    /// @ignore for each of a model's three directions in the file: the one it has in the world, sign and start; then the box it fills
    static __axes = function(_o)
    {
        var _model = models[_o.model], _size = [_model.width, _model.length, _model.height], _middle = [_size[0] div 2, _size[1] - _size[1] div 2, _size[2] div 2];
        var _place = [_o.x, _o.y, _o.z], _low = [0, 0, 0], _high = [0, 0, 0], _axis = [0, 0, 0], _sign = [1, 1, 1], _start = [0, 0, 0];
        for (var _a = 0; _a < 3; _a++)
        {
            var _r = _o.turn[_a] != 0 ? 0 : (_o.turn[3 + _a] != 0 ? 1 : 2), _s = _o.turn[_r * 3 + _a] < 0 ? -1 : 1;
            var _zero = _s > 0 ? _place[_r] - _middle[_a] : _place[_r] + _middle[_a] - 1, _end = _zero + _s * (_size[_a] - 1);
            _axis[_a] = _r;
            _sign[_a] = _s;
            _start[_a] = _zero;
            if (_a == 1) { _start[_a] = _end; _sign[_a] = 0 - _s; } // the file's y goes the other way
            _low[_r] = min(_zero, _end);
            _high[_r] = max(_zero, _end);
        }
        return { axis: _axis, sign: _sign, start: _start, low: _low, high: _high, size: _size };
    };

    /// @ignore
    static __chosen = function(_options)
    {
        var _all = objects(_options[$ "frame"] ?? 0), _q = __quarter(_options[$ "turns"] ?? 0), _list = [];
        var _hidden = _options[$ "hidden"] ?? false, _only = _options[$ "only"], _layer = _options[$ "layer"];
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _o = _all[_i];
            if (_o.hidden && !_hidden) continue;
            if (_only != undefined && (is_array(_only) ? !array_contains(_only, _o.name) : _o.name != _only)) continue;
            if (_layer != undefined && _o.layer != _layer) continue;
            array_push(_list, __moved(_o, _q, 0, 0, 0));
        }
        return _list;
    };

    /// @ignore
    static __box = function(_list)
    {
        if (array_length(_list) == 0) return undefined;
        var _b = [infinity, infinity, infinity, -infinity, -infinity, -infinity];
        for (var _i = 0; _i < array_length(_list); _i++)
        {
            var _a = __axes(_list[_i]);
            for (var _k = 0; _k < 3; _k++) { _b[_k] = min(_b[_k], _a.low[_k]); _b[3 + _k] = max(_b[3 + _k], _a.high[_k]); }
        }
        return { x1: _b[0], y1: _b[1], z1: _b[2], x2: _b[3], y2: _b[4], z2: _b[5] };
    };

    /// @desc The box of blocks that the scene fills: { x1, y1, z1, x2, y2, z2 }, both ends included. undefined = nothing is there.
    ///       options as for place()
    static bounds = function(_options = {}) { return __box(__chosen(_options)); };

    // --- into a world ----------------------------------------------------------------------------------------------------

    /// @desc Describes the palette's 255 colours as block types: palette number n becomes type base + n, with tile first_tile + n.
    ///       Shining colours give light, glass is see-through. Draw the world with get_sprite() as its tiles, 16 x 16
    static define_types = function(_world, _base = 0, _first_tile = 0)
    {
        for (var _i = 1; _i < 256; _i++)
        {
            var _m = materials[_i], _look = { tile: _first_tile + _i };
            if (_m.kind == "emit") { _look.light = clamp(ceil(15 * _m.emit * (0.6 + 0.2 * _m.flux)), 1, 15); _look.extra = 1 + round(_m.emit * 126); }
            else if (_m.kind == "metal") _look.extra = 128 + round(_m.metal * 15) * 8 + round((1 - _m.rough) * 7);
            else if (_m.kind == "glass") { _look.render = VoxelRender.Transparent; _look.filter = 0; _look.corner_shade = false; }
            if (!voxel_type_define(_world, _base + _i, _look)) return false;
        }
        return true;
    };

    /// @desc A sprite with the palette, 16 x 16 tiles of one colour, for VoxelRenderer. It belongs to this struct: destroy() deletes it
    static get_sprite = function()
    {
        if (sprite_exists(__sprite)) return __sprite;
        var _surface = surface_create(128, 128), _world = matrix_get(matrix_world);
        surface_set_target(_surface);
        matrix_set(matrix_world, matrix_build_identity());
        draw_clear_alpha(c_black, 0);
        gpu_push_state();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(cull_noculling);
        gpu_set_colorwriteenable(true, true, true, true);
        draw_palette(0, 0, 8);
        gpu_pop_state();
        matrix_set(matrix_world, _world);
        surface_reset_target();
        __sprite = sprite_create_from_surface(_surface, 0, 0, 128, 128, false, false, 0, 0);
        surface_free(_surface);
        return __sprite;
    };

    /// @desc Draws the 16 x 16 colours with their transparency at x, y, each `size` pixels wide: to add them to a tile sheet of your own
    static draw_palette = function(_x, _y, _size, _columns = 16)
    {
        gpu_push_state();
        gpu_set_blendenable(false);
        gpu_set_alphatestenable(false);
        draw_primitive_begin(pr_trianglelist);
        for (var _i = 1; _i < 256; _i++)
        {
            var _x1 = _x + (_i mod _columns) * _size, _y1 = _y + (_i div _columns) * _size, _x2 = _x1 + _size, _y2 = _y1 + _size, _c = colors[_i], _a = opacity(_i);
            draw_vertex_color(_x1, _y1, _c, _a);
            draw_vertex_color(_x2, _y1, _c, _a);
            draw_vertex_color(_x2, _y2, _c, _a);
            draw_vertex_color(_x1, _y1, _c, _a);
            draw_vertex_color(_x2, _y2, _c, _a);
            draw_vertex_color(_x1, _y2, _c, _a);
        }
        draw_primitive_end();
        gpu_pop_state();
    };

    /// @desc 0 to 1: how much a palette number hides. Only glass is less than 1
    static opacity = function(_color) { var _m = materials[_color]; return _m.kind == "glass" ? clamp(1 - _m.clear * 0.85, 0.15, 0.95) : 1; };

    /// @desc Puts the scene into a world. x, y, z: where the scene's 0, 0, 0 goes, or see anchor. Air in it changes nothing.
    ///       options: turns (quarter turns from +x to +y), frame, only (a name or an array of names), layer (its number), hidden (true: hidden
    ///       things too), anchor ("origin", "corner": the lowest corner, "ground": the middle of the bottom).
    ///       Returns how many blocks changed, or a negative VoxelError
    static place = function(_world, _base, _x, _y, _z, _options = {})
    {
        var _list = __chosen(_options), _anchor = _options[$ "anchor"] ?? "origin", _changed = 0;
        _x = floor(_x);
        _y = floor(_y);
        _z = floor(_z);
        if (_anchor != "origin" && array_length(_list) > 0)
        {
            var _b = __box(_list);
            _x -= _anchor == "corner" ? _b.x1 : floor((_b.x1 + _b.x2 + 1) / 2);
            _y -= _anchor == "corner" ? _b.y1 : floor((_b.y1 + _b.y2 + 1) / 2);
            _z -= _b.z1;
        }
        for (var _i = 0; _i < array_length(_list); _i++)
        {
            var _o = _list[_i];
            _o.x += _x;
            _o.y += _y;
            _o.z += _z;
            var _n = __paste(_world, _base, _o);
            if (_n < 0) return _n;
            _changed += _n;
        }
        return _changed;
    };

    /// @desc One object of objects(), at its own place moved by x, y, z. To put things into the world one by one
    static place_object = function(_world, _base, _object, _x = 0, _y = 0, _z = 0)
    {
        return __paste(_world, _base, __moved(_object, __quarter(0), floor(_x), floor(_y), floor(_z)));
    };

    /// @ignore
    static __paste = function(_world, _base, _o)
    {
        var _a = __axes(_o), _w = _a.high[0] - _a.low[0] + 1, _l = _a.high[1] - _a.low[1] + 1, _h = _a.high[2] - _a.low[2] + 1;
        var _model = models[_o.model];
        if (_model.count == 0) return 0;
        var _b = buffer_create(_w * _l * _h * 2, buffer_fixed, 2);
        buffer_fill(_b, 0, buffer_u16, 0, _w * _l * _h * 2);
        __voxels(_model, _a, _b, buffer_u16, _base, [2, _w * 2, _w * _l * 2]);
        var _clip = voxel_clip_from_buffer(_w, _l, _h, _b, 0, buffer_u16);
        buffer_delete(_b);
        if (_clip <= 0) return voxel_last_error_code();
        var _n = voxel_paste(_world, _clip, _a.low[0], _a.low[1], _a.low[2], 0, true);
        voxel_data_destroy(_clip);
        return _n;
    };

    /// @ignore writes a model's voxels into a buffer with every block of its box. steps: bytes to the next block in x, y and z
    static __voxels = function(_model, _a, _to, _type, _base, _steps)
    {
        // where a voxel goes is a sum of three numbers: one for its x, one for its y, one for its z
        var _tables = [array_create(256, -1), array_create(256, -1), array_create(256, -1)];
        for (var _k = 0; _k < 3; _k++)
        {
            var _r = _a.axis[_k], _t = _tables[_k];
            for (var _i = 0; _i < _a.size[_k]; _i++) _t[_i] = (_a.start[_k] + _a.sign[_k] * _i - _a.low[_r]) * _steps[_r];
            _tables[_k] = _t;
        }
        var _tx = _tables[0], _ty = _tables[1], _tz = _tables[2], _from = _model.__data;
        buffer_seek(_from, buffer_seek_start, 0);
        repeat (_model.count)
        {
            var _x = _tx[buffer_read(_from, buffer_u8)], _y = _ty[buffer_read(_from, buffer_u8)], _z = _tz[buffer_read(_from, buffer_u8)], _c = buffer_read(_from, buffer_u8);
            if (_c != 0 && _x >= 0 && _y >= 0 && _z >= 0) buffer_poke(_to, _x + _y + _z, _type, _base + _c);
        }
    };

    /// @desc A new buffer with every block of a model, one palette number each (buffer_u8): x fastest, then y, then z. 0 = nothing. Delete it yourself
    static model_buffer = function(_index)
    {
        if (!is_numeric(_index) || _index < 0 || _index >= array_length(models)) return -1;
        var _m = models[_index], _size = _m.width * _m.length * _m.height, _b = buffer_create(_size, buffer_fixed, 1);
        buffer_fill(_b, 0, buffer_u8, 0, _size);
        __voxels(_m, __axes({ model: _index, turn: [1, 0, 0, 0, 1, 0, 0, 0, 1], x: 0, y: 0, z: 0 }), _b, buffer_u8, 0, [1, _m.width, _m.width * _m.length]);
        return _b;
    };

    /// @desc An object's place as a matrix for VoxelVoxModel.draw: x, y, z and scale of the whole scene in the room
    static object_matrix = function(_object, _x = 0, _y = 0, _z = 0, _scale = 1)
    {
        var _t = _object.turn, _s = _scale;
        return [_t[0] * _s, _t[3] * _s, _t[6] * _s, 0, _t[1] * _s, _t[4] * _s, _t[7] * _s, 0, _t[2] * _s, _t[5] * _s, _t[8] * _s, 0, _x + _object.x * _s, _y + _object.y * _s, _z + _object.z * _s, 1];
    };

    // --- making and saving -----------------------------------------------------------------------------------------------

    /// @desc Changes a colour of the palette, 1 to 255
    static set_color = function(_index, _color)
    {
        if (_index < 1 || _index > 255) return false;
        colors[_index] = _color;
        __forget();
        return true;
    };

    /// @desc Changes what a colour is made of. kind: "diffuse", "metal" (amount = how much, extra = roughness, 0 to 1), "glass" (amount = how
    ///       clear, 0 to 1) or "emit" (amount = how much it shines, 0 to 1, extra = power, 0 to 4)
    static set_material = function(_index, _kind, _amount = 1, _extra = 0)
    {
        if (_index < 1 || _index > 255) return false;
        var _v = string_format(_amount, 1, 4), _e = string_format(_extra, 1, 4), _w;
        if (_kind == "metal") _w = ["_type", "_metal", "_weight", _v, "_metal", _v, "_rough", _e];
        else if (_kind == "glass") _w = ["_type", "_glass", "_weight", _v, "_trans", _v, "_alpha", _v];
        else if (_kind == "emit") _w = ["_type", "_emit", "_weight", _v, "_emit", _v, "_flux", _e];
        else if (_kind == "diffuse") _w = ["_type", "_diffuse"];
        else return false;
        materials[_index] = __material(_w);
        __forget();
        return true;
    };

    /// @ignore
    static __forget = function()
    {
        if (sprite_exists(__sprite)) sprite_delete(__sprite);
        __sprite = -1;
        if (__world > 0) voxel_world_destroy(__world);
        __world = 0;
    };

    /// @desc Adds a model from a buffer with every block, one palette number each (buffer_u8): x fastest, then y, then z. At most 256 blocks
    ///       to each side. Returns its number, -1 = not possible
    static add_model = function(_width, _length, _height, _buffer, _offset = 0)
    {
        if (min(_width, _length, _height) < 1 || max(_width, _length, _height) > 256 || !buffer_exists(_buffer)) return -1;
        if (_offset < 0 || _offset + _width * _length * _height > buffer_get_size(_buffer)) return -1;
        var _data = buffer_create(1024, buffer_grow, 1), _at = _offset, _n = 0;
        for (var _z = 0; _z < _height; _z++) for (var _y = _length - 1; _y >= 0; _y--) for (var _x = 0; _x < _width; _x++)
        {
            var _c = buffer_peek(_buffer, _at, buffer_u8);
            _at++;
            if (_c == 0) continue;
            buffer_write(_data, buffer_u8, _x);
            buffer_write(_data, buffer_u8, _y);
            buffer_write(_data, buffer_u8, _z);
            buffer_write(_data, buffer_u8, _c);
            _n++;
        }
        array_push(models, { width: _width, length: _length, height: _height, count: _n, __data: _data });
        return array_length(models) - 1;
    };

    /// @desc Puts a model into the scene, its middle at x, y, z. model: its number, or an array of numbers, one for each frame of an animation.
    ///       options: name, layer, hidden, turns (quarter turns from +x to +y) or turn (3 rows of 3 numbers)
    static add_object = function(_model, _x, _y, _z, _options = {})
    {
        if (nodes[$ "n0"] == undefined)
        {
            __put(0, { kind: "transform", name: "", hidden: false, repeats: false, child: 1, layer: -1, frames: [__frame(0, 0, 0, __quarter(0))] });
            __put(1, { kind: "group", name: "", hidden: false, children: [] });
        }
        var _root = nodes[$ "n" + string(nodes[$ "n0"].child)], _list = [];
        if (_root == undefined || _root.kind != "group") return false;
        if (!is_array(_model)) _model = [_model];
        for (var _i = 0; _i < array_length(_model); _i++)
        {
            if (_model[_i] < 0 || _model[_i] >= array_length(models)) return false;
            array_push(_list, { model: _model[_i], frame: _i });
        }
        var _id = next_node, _turn = _options[$ "turn"] ?? __quarter(_options[$ "turns"] ?? 0);
        __put(_id, { kind: "transform", name: _options[$ "name"] ?? "", hidden: _options[$ "hidden"] ?? false, repeats: false, child: _id + 1, layer: _options[$ "layer"] ?? -1, frames: [__frame(floor(_x), floor(_y), floor(_z), _turn)] });
        __put(_id + 1, { kind: "shape", name: "", hidden: false, repeats: array_length(_list) > 1, models: _list });
        array_push(_root.children, _id);
        return true;
    };

    /// @ignore
    static __frame = function(_x, _y, _z, _turn) { return { frame: 0, turn: _turn, x: _x, y: _y, z: _z }; };

    /// @desc Adds the blocks of a box of a world, at their places. base: type base + n is palette number n, as for define_types; or an array with a
    ///       palette number for every type. Other types are left out. A box of more than 256 blocks becomes several models.
    ///       Returns how many blocks, or a negative VoxelError
    static add_world = function(_world, _x1, _y1, _z1, _x2, _y2, _z2, _base = 0, _options = {})
    {
        var _map = is_array(_base) ? _base : undefined, _total = 0;
        for (var _z = _z1; _z <= _z2; _z += 256) for (var _y = _y1; _y <= _y2; _y += 256) for (var _x = _x1; _x <= _x2; _x += 256)
        {
            var _w = min(256, _x2 - _x + 1), _l = min(256, _y2 - _y + 1), _h = min(256, _z2 - _z + 1), _n = _w * _l * _h;
            var _types = buffer_create(_n * 2, buffer_fixed, 2), _got = voxel_read_box(_world, _x, _y, _z, _x + _w - 1, _y + _l - 1, _z + _h - 1, _types, 0, buffer_u16);
            if (_got < 0) { buffer_delete(_types); return _got; }
            var _b = buffer_create(_n, buffer_fixed, 1), _any = 0;
            buffer_fill(_b, 0, buffer_u8, 0, _n);
            for (var _i = 0; _i < _n; _i++)
            {
                var _t = buffer_peek(_types, _i * 2, buffer_u16);
                if (_t == 0) continue;
                _t = _map == undefined ? _t - _base : (_t < array_length(_map) ? _map[_t] : 0);
                if (_t < 1 || _t > 255) continue;
                buffer_poke(_b, _i, buffer_u8, _t);
                _any++;
            }
            buffer_delete(_types);
            if (_any > 0)
            {
                var _m = add_model(_w, _l, _h, _b);
                add_object(_m, _x + _w div 2, _y + _l - _l div 2, _z + _h div 2, _options);
            }
            buffer_delete(_b);
            _total += _any;
        }
        return _total;
    };

    /// @ignore
    static __write_text = function(_b, _text)
    {
        buffer_write(_b, buffer_s32, string_byte_length(_text));
        buffer_write(_b, buffer_text, _text);
    };

    /// @ignore
    static __write_dict = function(_b, _list)
    {
        buffer_write(_b, buffer_s32, array_length(_list) div 2);
        for (var _i = 0; _i < array_length(_list); _i++) __write_text(_b, _list[_i]);
    };

    /// @ignore the start of a part; its length comes with __close
    static __open = function(_b, _id)
    {
        buffer_write(_b, buffer_text, _id);
        buffer_write(_b, buffer_s32, 0);
        buffer_write(_b, buffer_s32, 0);
        return buffer_tell(_b);
    };

    /// @ignore
    static __close = function(_b, _at) { buffer_poke(_b, _at - 8, buffer_s32, buffer_tell(_b) - _at); };

    /// @ignore
    static __words = function(_node)
    {
        var _w = [];
        if (_node.name != "") array_push(_w, "_name", _node.name);
        if (_node.hidden) array_push(_w, "_hidden", "1");
        if (_node[$ "repeats"] ?? false) array_push(_w, "_loop", "1");
        return _w;
    };

    /// @ignore
    static __turn_byte = function(_m)
    {
        _m = __mirror(_m);
        var _byte = 0, _a = _m[0] != 0 ? 0 : (_m[1] != 0 ? 1 : 2), _b = _m[3] != 0 ? 0 : (_m[4] != 0 ? 1 : 2), _c = 3 - _a - _b;
        _byte = _a + _b * 4;
        if (_m[_a] < 0) _byte += 16;
        if (_m[3 + _b] < 0) _byte += 32;
        if (_m[6 + _c] < 0) _byte += 64;
        return _byte;
    };

    /// @desc The .vox file in a new buffer. Delete it yourself. -1 = there is no model
    static to_buffer = function()
    {
        if (array_length(models) == 0) { global.__vox_error = "there is no model to save"; return -1; }
        var _b = buffer_create(4096, buffer_grow, 1), _at;
        buffer_write(_b, buffer_text, "VOX ");
        buffer_write(_b, buffer_s32, version);
        var _main = __open(_b, "MAIN");
        for (var _i = 0; _i < array_length(models); _i++)
        {
            var _m = models[_i];
            _at = __open(_b, "SIZE");
            buffer_write(_b, buffer_s32, _m.width);
            buffer_write(_b, buffer_s32, _m.length);
            buffer_write(_b, buffer_s32, _m.height);
            __close(_b, _at);
            _at = __open(_b, "XYZI");
            buffer_write(_b, buffer_s32, _m.count);
            for (var _k = 0; _k < _m.count; _k++) buffer_write(_b, buffer_u32, buffer_peek(_m.__data, _k * 4, buffer_u32));
            __close(_b, _at);
        }
        for (var _i = 0; _i < next_node; _i++)
        {
            var _n = nodes[$ "n" + string(_i)];
            if (_n == undefined) continue;
            if (_n.kind == "transform")
            {
                _at = __open(_b, "nTRN");
                buffer_write(_b, buffer_s32, _i);
                __write_dict(_b, __words(_n));
                buffer_write(_b, buffer_s32, _n.child);
                buffer_write(_b, buffer_s32, -1);
                buffer_write(_b, buffer_s32, _n.layer);
                var _frames = array_length(_n.frames);
                buffer_write(_b, buffer_s32, max(1, _frames));
                if (_frames == 0) __write_dict(_b, []);
                for (var _k = 0; _k < _frames; _k++)
                {
                    var _f = _n.frames[_k], _w = [], _byte = __turn_byte(_f.turn);
                    if (_byte != 4) array_push(_w, "_r", string(_byte));
                    if (_f.x != 0 || _f.y != 0 || _f.z != 0) array_push(_w, "_t", $"{floor(_f.x)} {floor(0 - _f.y)} {floor(_f.z)}");
                    if (_frames > 1) array_push(_w, "_f", string(floor(_f.frame)));
                    __write_dict(_b, _w);
                }
            }
            else if (_n.kind == "group")
            {
                _at = __open(_b, "nGRP");
                buffer_write(_b, buffer_s32, _i);
                __write_dict(_b, __words(_n));
                buffer_write(_b, buffer_s32, array_length(_n.children));
                for (var _k = 0; _k < array_length(_n.children); _k++) buffer_write(_b, buffer_s32, _n.children[_k]);
            }
            else
            {
                _at = __open(_b, "nSHP");
                buffer_write(_b, buffer_s32, _i);
                __write_dict(_b, __words(_n));
                var _count = array_length(_n.models);
                buffer_write(_b, buffer_s32, _count);
                for (var _k = 0; _k < _count; _k++)
                {
                    buffer_write(_b, buffer_s32, _n.models[_k].model);
                    __write_dict(_b, _count > 1 ? ["_f", string(floor(_n.models[_k].frame))] : []);
                }
            }
            __close(_b, _at);
        }
        for (var _i = 0; _i < array_length(layers); _i++)
        {
            _at = __open(_b, "LAYR");
            buffer_write(_b, buffer_s32, layers[_i].id);
            __write_dict(_b, __words(layers[_i]));
            buffer_write(_b, buffer_s32, -1);
            __close(_b, _at);
        }
        _at = __open(_b, "RGBA");
        for (var _i = 1; _i <= 256; _i++)
        {
            var _c = _i < 256 ? colors[_i] : c_black;
            buffer_write(_b, buffer_u8, color_get_red(_c));
            buffer_write(_b, buffer_u8, color_get_green(_c));
            buffer_write(_b, buffer_u8, color_get_blue(_c));
            buffer_write(_b, buffer_u8, _i < 256 ? alphas[_i] : 0);
        }
        __close(_b, _at);
        for (var _i = 1; _i < 256; _i++)
        {
            if (array_length(materials[_i].words) == 0) continue;
            _at = __open(_b, "MATL");
            buffer_write(_b, buffer_s32, _i);
            __write_dict(_b, materials[_i].words);
            __close(_b, _at);
        }
        if (array_length(notes) > 0)
        {
            _at = __open(_b, "NOTE");
            buffer_write(_b, buffer_s32, array_length(notes));
            for (var _i = 0; _i < array_length(notes); _i++) __write_text(_b, notes[_i]);
            __close(_b, _at);
        }
        buffer_poke(_b, _main - 4, buffer_s32, buffer_tell(_b) - _main); // everything is a child of MAIN
        buffer_resize(_b, buffer_tell(_b));
        return _b;
    };

    /// @desc Saves everything as a .vox file that MagicaVoxel opens
    static save = function(_filename)
    {
        var _b = to_buffer();
        if (_b < 0) return false;
        buffer_save(_b, _filename);
        buffer_delete(_b);
        return true;
    };

    /// @desc Frees the voxels and the palette's sprite. Models made of it can't be drawn afterwards
    static destroy = function()
    {
        for (var _i = 0; _i < array_length(models); _i++) if (buffer_exists(models[_i].__data)) buffer_delete(models[_i].__data);
        models = [];
        nodes = {};
        __forget();
    };

    __palette();
    for (var _i = 0; _i < 256; _i++) materials[_i] = __material([]);
}

/// @func VoxelVoxModel(vox, [which], [frame])
/// @desc Meshes of a .vox file to draw anywhere, turned and scaled as you like: things that move. draw() uses the shader shd_voxel_vox.
///       which: the number of a model, whose 0, 0, 0 is its middle, as objects() has it; -1 = the whole scene as one.
///       Keep the VoxelVox while this is drawn: it has the palette
/// @param {Struct.VoxelVox} vox
/// @param {Real} [which]
/// @param {Real} [frame] of the file's animation, for the whole scene
function VoxelVoxModel(_vox, _which = -1, _frame = 0) constructor
{
    vox = _vox;
    sky_color = c_white;     // light from everywhere
    sun_color = c_black;     // light from one side: black = none, then sides differ a little instead
    sun_x = 0.4;             // where the sun's light goes
    sun_y = 0.5;
    sun_z = -0.77;
    minimum_light = 0.05;
    glow = 1.6;              // how bright shining colours are
    fog_color = #a8c8e8;
    fog_start = 0;           // fog_end 0 = no fog
    fog_end = 0;
    triangles = 0;
    x1 = 0; y1 = 0; z1 = 0; x2 = -1; y2 = -1; z2 = -1; // the box of its blocks

    __parts = [];
    __format = voxel_layout_format("compact");
    var _list = _which < 0 ? _vox.__chosen({ frame: _frame }) : (_which < array_length(_vox.models) ? [{ model: _which, name: "", layer: -1, hidden: false, turn: [1, 0, 0, 0, 1, 0, 0, 0, 1], x: 0, y: 0, z: 0 }] : []);
    var _box = _vox.__box(_list);
    if (_box != undefined)
    {
        x1 = _box.x1; y1 = _box.y1; z1 = _box.z1; x2 = _box.x2; y2 = _box.y2; z2 = _box.z2;
        if (_vox.__world <= 0)
        {
            _vox.__world = voxel_world_create(32, 32);
            _vox.define_types(_vox.__world, 0);
            var _options = [VoxelOption.Lighting, 0, VoxelOption.OpenSides, 1, VoxelOption.OpenBottom, 1, VoxelOption.AtlasColumns, 16, VoxelOption.AtlasRows, 16];
            for (var _i = 0; _i < array_length(_options); _i += 2) voxel_world_set_option(_vox.__world, _options[_i], _options[_i + 1]);
            voxel_world_set_layout(_vox.__world, "compact");
            voxel_world_set_option(_vox.__world, VoxelOption.Greedy, 1);
        }
        var _w = _vox.__world;
        voxel_world_clear(_w);
        for (var _i = 0; _i < array_length(_list); _i++) _vox.__paste(_w, 0, _list[_i]);
        for (var _cz = floor(z1 / 32); _cz <= floor(z2 / 32); _cz++) for (var _cy = floor(y1 / 32); _cy <= floor(y2 / 32); _cy++) for (var _cx = floor(x1 / 32); _cx <= floor(x2 / 32); _cx++)
        {
            if (!voxel_chunk_exists(_w, _cx, _cy, _cz)) continue;
            var _mesh = voxel_mesh_chunk(_w, _cx, _cy, _cz, 0);
            if (_mesh <= 0) continue;
            var _solid = voxel_mesh_vertices(_mesh, VoxelRender.Opaque), _clear = voxel_mesh_vertices(_mesh, VoxelRender.Transparent), _b = voxel_data_buffer(_mesh, buffer_fixed, true);
            if (_b < 0) continue;
            var _part = { place: matrix_build(_cx * 32, _cy * 32, _cz * 32, 0, 0, 0, 1, 1, 1), solid: -1, clear: -1 };
            if (_solid > 0) { _part.solid = vertex_create_buffer_from_buffer_ext(_b, __format, 0, _solid); vertex_freeze(_part.solid); }
            if (_clear > 0) { _part.clear = vertex_create_buffer_from_buffer_ext(_b, __format, _solid * 16, _clear); vertex_freeze(_part.clear); }
            buffer_delete(_b);
            triangles += (_solid + _clear) / 3;
            array_push(__parts, _part);
        }
        voxel_world_clear(_w);
    }

    /// @desc A matrix from a place, a turn around z in degrees (from +x to +y) and a scale. For other turns use matrix_build and matrix_multiply
    static matrix_at = function(_x, _y, _z, _turn = 0, _scale = 1)
    {
        var _c = dcos(_turn) * _scale, _s = dsin(_turn) * _scale;
        return [_c, _s, 0, 0, 0 - _s, _c, 0, 0, 0, 0, _scale, 0, _x, _y, _z, 1];
    };

    /// @desc Draws what isn't see-through, with the camera applied
    static draw = function(_matrix) { __submit(_matrix, false); };

    /// @desc Draws glass. After everything that stands behind it
    static draw_transparent = function(_matrix)
    {
        var _write = gpu_get_zwriteenable();
        gpu_set_zwriteenable(false);
        __submit(_matrix, true);
        gpu_set_zwriteenable(_write);
    };

    /// @desc Only the triangles, with the shader that is set now: it gets the vertices of shd_voxel. For shadows and looks of your own.
    ///       Set its u_atlas (16, 16, 0, 0), u_tiles (16, 16, 0.03, 0) and u_uvs as VoxelRenderer does
    static submit = function(_matrix, _transparent = false)
    {
        var _before = matrix_get(matrix_world), _texture = sprite_get_texture(vox.get_sprite(), 0);
        for (var _i = 0; _i < array_length(__parts); _i++)
        {
            var _b = _transparent ? __parts[_i].clear : __parts[_i].solid;
            if (_b == -1) continue;
            matrix_set(matrix_world, matrix_multiply(__parts[_i].place, _matrix));
            vertex_submit(_b, pr_trianglelist, _texture);
        }
        matrix_set(matrix_world, _before);
    };

    /// @ignore
    static __submit = function(_matrix, _transparent)
    {
        if (array_length(__parts) == 0) return;
        static __u = undefined;
        if (__u == undefined)
        {
            var _s = shd_voxel_vox;
            __u = { atlas: shader_get_uniform(_s, "u_atlas"), tiles: shader_get_uniform(_s, "u_tiles"), uvs: shader_get_uniform(_s, "u_uvs"), sky: shader_get_uniform(_s, "u_sky"), lamp: shader_get_uniform(_s, "u_lamp"), shade: shader_get_uniform(_s, "u_shade"), fog: shader_get_uniform(_s, "u_fog"), fog_color: shader_get_uniform(_s, "u_fog_color"), sun: shader_get_uniform(_s, "u_sun"), sun_color: shader_get_uniform(_s, "u_sun_color"), glow: shader_get_uniform(_s, "u_glow") };
        }
        var _uvs = sprite_get_uvs(vox.get_sprite(), 0), _length = max(0.0001, point_distance_3d(0, 0, 0, sun_x, sun_y, sun_z));
        shader_set(shd_voxel_vox);
        shader_set_uniform_f(__u.atlas, 16, 16, 0, 0);
        shader_set_uniform_f(__u.tiles, 16, 16, 0.03, 0);
        shader_set_uniform_f(__u.uvs, _uvs[0], _uvs[1], _uvs[2] - _uvs[0], _uvs[3] - _uvs[1]);
        shader_set_uniform_f(__u.sky, color_get_red(sky_color) / 255, color_get_green(sky_color) / 255, color_get_blue(sky_color) / 255);
        shader_set_uniform_f(__u.lamp, 0, 0, 0);
        shader_set_uniform_f(__u.shade, minimum_light, 1, 1, 0);
        shader_set_uniform_f(__u.fog, fog_start, fog_end > fog_start ? 1 / (fog_end - fog_start) : 0);
        shader_set_uniform_f(__u.fog_color, color_get_red(fog_color) / 255, color_get_green(fog_color) / 255, color_get_blue(fog_color) / 255);
        shader_set_uniform_f(__u.sun, sun_x / _length, sun_y / _length, sun_z / _length);
        shader_set_uniform_f(__u.sun_color, color_get_red(sun_color) / 255, color_get_green(sun_color) / 255, color_get_blue(sun_color) / 255);
        shader_set_uniform_f(__u.glow, glow);
        submit(_matrix, _transparent);
        shader_reset();
    };

    static destroy = function()
    {
        for (var _i = 0; _i < array_length(__parts); _i++)
        {
            if (__parts[_i].solid != -1) vertex_delete_buffer(__parts[_i].solid);
            if (__parts[_i].clear != -1) vertex_delete_buffer(__parts[_i].clear);
        }
        __parts = [];
        if (os_browser == browser_not_a_browser && __format != -1) vertex_format_delete(__format);
        __format = -1;
    };
}
