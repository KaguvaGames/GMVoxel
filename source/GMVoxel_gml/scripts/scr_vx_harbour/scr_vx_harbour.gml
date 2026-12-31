// The showcase for .vox files: one file of MagicaVoxel's kind, harbour.vox, with 86 named things in it. They fall from the sky one by one; what
// has landed becomes blocks of a living world, whose lamps then light it. Boats, sails, people and the gull stay models that move.

#macro HARBOUR_SEA 8 // z of the water in the file

function DemoHarbour(_auto, _film = false) constructor
{
    auto = _auto;
    film = _film;
    small = os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios;
    vox = voxel_vox_load("harbour.vox");
    if (vox == undefined) show_error("harbour.vox: " + voxel_vox_last_error(), true);
    world = voxel_world_create(32, 32);
    vox.define_types(world);
    voxel_world_set_option(world, VoxelOption.OpenSides, 1);
    renderer = new VoxelRenderer(world, vox.get_sprite(), 16, 16);
    models = array_create(array_length(vox.models), undefined);
    things = [];      // what falls and lands
    movers = [];      // what goes on moving
    time = 0;
    yaw = 0;
    high = 0.3;
    far = 200;
    evening = 0;
    landed = 0;
    slow = 0;
    mouse_was = 0;
    ring = 0;
    mirror_part = small ? 2 : 1; // the mirror has half the size on phones: the waves hide it
    passes = [1, 1, 1]; // how often the shadows, the mirror and the scene are drawn: more than once only to measure them
    cost = undefined;
    cost_draw = 0;
    ring_power = 0;
    pictures = [-1, -1, -1, -1]; // the mirror, the shadows, two for the glow
    camera = camera_create();
    shadow_size = small ? 1024 : 4096;
    shadow_wait = 0;
    light = array_create(16, 0);
    sun = [0, 0, -1];
    eye = [0, 0, 0];
    target = [0, 0, 24];
    beam = [1, 0, 0];
    beacon = [0, 0, 0];
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    format = vertex_format_end();
    // the sea around the camera, in pieces: one large piece that also reaches behind the camera loses parts in the iOS simulator
    sea = vertex_create_buffer();
    vertex_begin(sea, format);
    for (var _i = 0; _i < 576; _i++) for (var _k = 0; _k < 6; _k++)
    {
        vertex_position_3d(sea, ((_i mod 24 + [0, 1, 1, 0, 1, 0][_k]) / 12 - 1) * 1300, ((_i div 24 + [0, 0, 1, 0, 1, 1][_k]) / 12 - 1) * 1300, 0);
        vertex_colour(sea, c_white, 1);
        vertex_texcoord(sea, 0, 0);
    }
    vertex_end(sea);
    vertex_freeze(sea);

    static model = function(_i)
    {
        if (models[_i] == undefined) models[_i] = new VoxelVoxModel(vox, _i);
        return models[_i];
    };

    /// Who comes when: the land first, then house by house, then what stands between them
    static plan = function()
    {
        var _list = vox.objects(), _houses = 0, _trees = 0, _other = 0;
        for (var _i = 0; _i < array_length(_list); _i++)
        {
            var _o = _list[_i], _t = { object: _o, start: 0, long: 0.9, how: 0, state: 0, wait: 0, name: _o.name };
            if (_o.layer == 3)
            {
                array_push(movers, _t);
                _t.start = _o.name == "sails" ? 3.5 : (string_pos("boat", _o.name) == 1 ? 4.6 : 6.2);
                continue;
            }
            if (_o.name == "island") { _t.start = 0.15; _t.long = 1.7; _t.how = 1; }
            else if (_o.layer == 0) { _t.start = 1.8; _t.how = 1; }
            else if (_o.layer == 1) { _t.start = 1.7 + _houses * 0.24; _houses++; }
            else if (string_pos("tree", _o.name) == 1) { _t.start = 2.6 + _trees * 0.065; _t.long = 0.7; _t.how = 2; _trees++; }
            else { _t.start = 3.9 + _other * 0.07; _t.long = 0.75; _other++; }
            array_push(things, _t);
        }
        var _light = vox.find("lighthouse");
        beacon = [_light.x + 0.5, _light.y + 0.5, _light.z - 38 + 62];
    };
    plan();
    total = array_length(things);

    static bounce = function(_t) // 0 to 1, with two small hops at the end
    {
        if (_t < 0.62) return _t * _t / 0.3844;
        if (_t < 0.86) { _t = (_t - 0.74) / 0.12; return 0.955 + 0.045 * _t * _t; }
        _t = (_t - 0.93) / 0.07;
        return 0.988 + 0.012 * min(1, _t * _t);
    };

    static step = function()
    {
        var _dt = film ? 1 / 60 : min(delta_time / 1000000, 0.05);
        time += _dt;
        if (film)
        {
            var _t = clamp(time / 21, 0, 1), _s = _t * _t * (3 - 2 * _t);
            yaw = lerp(-52, 14, _s);
            high = lerp(0.42, 0.13, clamp((time - 4) / 10, 0, 1) * clamp((time - 4) / 10, 0, 1) * (3 - 2 * clamp((time - 4) / 10, 0, 1)));
            far = lerp(226, 176, clamp(time / 15, 0, 1));
            evening = clamp((time - 7.5) / 7, 0, 1);
        }
        else
        {
            if (auto || !mouse_check_button(mb_left)) yaw += _dt * 3;
            else yaw -= (device_mouse_x_to_gui(0) - mouse_was) * 0.2;
            mouse_was = device_mouse_x_to_gui(0);
            if (keyboard_check(vk_up)) high = min(1.3, high + _dt * 0.5);
            if (keyboard_check(vk_down)) high = max(0.05, high - _dt * 0.5);
            if (keyboard_check(ord("Q"))) far = max(70, far - _dt * 60);
            if (keyboard_check(ord("E"))) far = min(320, far + _dt * 60);
            if (keyboard_check_pressed(vk_space) && time > 8) again();
            evening = 0.5 - 0.5 * cos(max(0, time - 8) * 0.2);
        }
        target = [lerp(0, 6, clamp(time / 14, 0, 1)), -4, 28];
        if (film) target = [lerp(0, 16, clamp((time - 6) / 9, 0, 1)), -4, lerp(28, 36, clamp((time - 6) / 9, 0, 1))]; // the lighthouse stays in the picture
        eye = [target[0] + dsin(yaw) * far * cos(high), target[1] + dcos(yaw) * far * cos(high), max(HARBOUR_SEA + 5, target[2] - 6 + far * sin(high))];
        beam = [dcos(time * 50) * 0.985, dsin(time * 50) * 0.985, -0.17];

        // what has landed becomes blocks; it stays a model for a few frames more, until the world has its meshes
        for (var _i = 0; _i < total; _i++)
        {
            var _t = things[_i];
            if (_t.state == 0 && time >= _t.start + _t.long) { vox.place_object(world, 0, _t.object); _t.state = 1; landed++; }
            else if (_t.state == 1) { _t.wait++; if (_t.wait > 3 && renderer.waiting == 0) _t.state = 2; }
        }
        ring = 60 + max(0, time - 0.6) * 46;
        ring_power = clamp(time * 1.5, 0, 1) * clamp(1 - (time - 1.2) / 2.6, 0, 1);
        var _start = get_timer();
        renderer.update(eye[0], eye[1], eye[2]);
        slow += ((get_timer() - _start) / 1000 - slow) * 0.05;
        if (film) voxel_world_finish(world, 60000);
    };

    static again = function()
    {
        voxel_world_clear(world);
        for (var _i = 0; _i < total; _i++) { things[_i].state = 0; things[_i].wait = 0; }
        landed = 0;
        time = 0;
    };

    /// Where a falling thing is now, undefined = not to be seen
    static falling = function(_t)
    {
        var _o = _t.object, _p = clamp((time - _t.start) / _t.long, 0, 1);
        if (time < _t.start || _t.state == 2) return undefined;
        if (_t.how == 1) return vox.object_matrix(_o, 0, 0, -58 * power(1 - _p, 2.2)); // up from the sea
        if (_t.how == 2) // grows out of the ground
        {
            var _s = _p < 1 ? 1 + (power(2, -9 * _p) * dsin((_p * 9 - 0.75) * 120)) : 1, _h = vox.models[_o.model].height div 2;
            _s = max(0.02, _s);
            return matrix_multiply(matrix_build(0, 0, _h, 0, 0, 0, _s, _s, _s), matrix_multiply(matrix_build(0, 0, -_h, 0, 0, 0, 1, 1, 1), vox.object_matrix(_o)));
        }
        return vox.object_matrix(_o, 0, 0, 150 * (1 - bounce(_p)));
    };

    /// Everything that isn't in the world: calls _draw(model number, matrix)
    static each_model = function(_draw)
    {
        for (var _i = 0; _i < total; _i++)
        {
            var _m = falling(things[_i]);
            if (_m != undefined) _draw(things[_i].object.model, _m);
        }
        for (var _i = 0; _i < array_length(movers); _i++)
        {
            var _t = movers[_i], _o = _t.object, _p = clamp((time - _t.start) / 0.9, 0, 1), _index = _o.model;
            if (_p <= 0) continue;
            if (_t.name == "sails")
                _draw(_index, matrix_multiply(matrix_build(0, 0, 0, 0, time * 42, 0, 1, 1, 1), vox.object_matrix(_o, 0, 0, 150 * (1 - bounce(_p)))));
            else if (string_pos("boat", _t.name) == 1)
            {
                var _w = time * 1.3 + _i * 2.1, _in = power(1 - clamp((time - _t.start) / 2.4, 0, 1), 2);
                _draw(_index, matrix_multiply(matrix_build(0, 0, 0, dsin(_w * 57) * 3.2, dsin(_w * 41 + 60) * 1.8, 0, 1, 1, 1), vox.object_matrix(_o, (_i mod 2 ? 160 : -160) * _in, 170 * _in, sin(_w) * 0.7)));
            }
            else if (_t.name == "gull")
            {
                for (var _k = 0; _k < 4; _k++)
                {
                    var _a = time * (38 + _k * 5) + _k * 100, _r = 62 + _k * 13, _flap = floor(time * 9 + _k) mod 4;
                    var _shape = nodes_of(_t)[[0, 2, 1, 2][_flap]];
                    var _place = matrix_multiply(matrix_build(0, 0, 0, 18, 0, 0, 1, 1, 1), at(dcos(_a) * _r, dsin(_a) * _r - 10, 74 + _k * 6 + dsin(_a * 2) * 5, _a + 90));
                    _draw(_shape, _place);
                }
            }
            else // people walk up and down the quay
            {
                var _way = _o.x, _wide = [26, 34, 22][_i mod 3], _u = (time * 9 + _i * 31) mod (_wide * 4), _x = _u < _wide * 2 ? _u - _wide : _wide * 3 - _u, _shape = nodes_of(_t)[floor(time * 7) mod 4];
                var _hop = floor(time * 7) mod 2 ? 0 : 0.35;
                _draw(_shape, at(clamp(_way + _x, -70, 62), _o.y, _o.z + _hop + 60 * (1 - bounce(_p)), _u < _wide * 2 ? 0 : 180));
            }
        }
    };

    static at = function(_x, _y, _z, _turn) { return matrix_build(_x, _y, _z, 0, 0, _turn, 1, 1, 1); };

    /// The numbers of the models that a thing's animation has
    static nodes_of = function(_t)
    {
        if (_t[$ "shapes"] != undefined) return _t.shapes;
        _t.shapes = [];
        for (var _f = 0; _f < 4; _f++) array_push(_t.shapes, vox.find(_t.name, _f).model);
        return _t.shapes;
    };

    static picture = function(_i, _w, _h)
    {
        if (surface_exists(pictures[_i]) && (surface_get_width(pictures[_i]) != _w || surface_get_height(pictures[_i]) != _h)) surface_free(pictures[_i]);
        if (!surface_exists(pictures[_i])) pictures[_i] = surface_create(_w, _h);
        return pictures[_i];
    };

    static colors = function()
    {
        var _e = evening, _mix = function(_a, _b, _c, _t) { return _t < 0.5 ? lerp(_a, _b, _t * 2) : lerp(_b, _c, _t * 2 - 1); };
        var _k = 1 - clamp((_e - 0.45) / 0.35, 0, 1);
        glow = [2.5 * _k, _mix(2.05, 1.05, 0.8, _e) * _k, _mix(1.50, 0.38, 0.3, _e) * _k];
        low = [_mix(0.13, 0.52, 0.060, _e), _mix(0.36, 0.24, 0.092, _e), _mix(0.78, 0.24, 0.215, _e)];
        high_sky = [_mix(0.03, 0.09, 0.012, _e), _mix(0.15, 0.13, 0.024, _e), _mix(0.56, 0.34, 0.080, _e)];
        lamps = 0.06 + 0.94 * clamp((_e - 0.30) / 0.4, 0, 1);
        night = clamp((_e - 0.6) / 0.4, 0, 1);
        var _up = lerp(42, 2, min(1, _e * 1.35)), _way = lerp(58, 208, min(1, _e * 1.35)); // from in front, round to the left and behind the houses
        sun = [dcos(_way) * dcos(_up) * -1, dsin(_way) * dcos(_up) * -1, -dsin(_up)];
    };

    static uniform_f = function(_s, _name, _a, _b, _c, _d)
    {
        var _u = shader_get_uniform(_s, _name);
        if (_d == undefined) shader_set_uniform_f(_u, _a, _b, _c); else shader_set_uniform_f(_u, _a, _b, _c, _d);
    };

    /// What both shaders of the scene need
    static prepare_common = function(_s)
    {
        uniform_f(_s, "u_eye", from[0], from[1], from[2], undefined);
        uniform_f(_s, "u_day", sun[0], sun[1], sun[2], undefined);
        uniform_f(_s, "u_gold", glow[0], glow[1], glow[2], undefined);
        uniform_f(_s, "u_low", low[0], low[1], low[2], undefined);
        uniform_f(_s, "u_high", high_sky[0], high_sky[1], high_sky[2], undefined);
        shader_set_uniform_f_array(shader_get_uniform(_s, "u_light"), light);
        var _map = shader_get_sampler_index(_s, "u_map");
        texture_set_stage(_map, surface_get_texture(pictures[1]));
        gpu_set_texfilter_ext(_map, false);
    };

    static prepare = function()
    {
        var _s = shd_vx_harbour;
        prepare_common(_s);
        uniform_f(_s, "u_more", lamps, 0, 1 / shadow_size, 1 / lerp(1150, 620, evening));
        uniform_f(_s, "u_beacon", beacon[0], beacon[1], beacon[2], night);
        uniform_f(_s, "u_beam", beam[0], beam[1], beam[2], undefined);
        shader_set_uniform_f(shader_get_uniform(_s, "u_sharp"), small ? 0 : 1);
        shader_set_uniform_f(shader_get_uniform(_s, "u_floor"), above);
    };

    /// The world, then the models with the same shader
    static everything = function(_shader, _prepare, _x, _y, _z)
    {
        renderer.use_shader(_shader, _prepare);
        renderer.draw(_x, _y, _z);
        shader_set(_shader);
        var _uvs = sprite_get_uvs(vox.get_sprite(), 0);
        uniform_f(_shader, "u_atlas", 16, 16, 0, 0);
        uniform_f(_shader, "u_tiles", 16, 16, 0.03, 0);
        uniform_f(_shader, "u_uvs", _uvs[0], _uvs[1], _uvs[2] - _uvs[0], _uvs[3] - _uvs[1]);
        _prepare();
        each_model(function(_i, _m) { model(_i).submit(_m); });
        shader_reset();
    };

    static shadows = function()
    {
        var _radius = 150, _mx = 0, _my = -14, _mz = 24;
        var _view = matrix_build_lookat(0, 0, 0, sun[0], sun[1], sun[2], 0, 0, 1), _p = matrix_transform_vertex(_view, _mx, _my, _mz);
        _view[12] -= _p[0];
        _view[13] -= _p[1];
        _view[14] -= _p[2] - _radius * 2;
        var _s = 0.5 / _radius, _d = 0.25 / _radius; // GameMaker turns a surface the same way in Direct3D and OpenGL
        for (var _i = 0; _i < 4; _i++)
        {
            light[_i * 4] = _view[_i * 4] * _s + (_i == 3 ? 0.5 : 0);
            light[_i * 4 + 1] = _view[_i * 4 + 1] * _s + (_i == 3 ? 0.5 : 0);
            light[_i * 4 + 2] = _view[_i * 4 + 2] * _d;
            light[_i * 4 + 3] = _i == 3;
        }
        surface_set_target(picture(1, shadow_size, shadow_size));
        draw_clear_alpha(c_white, 1);
        camera_set_view_mat(camera, _view);
        camera_set_proj_mat(camera, matrix_build_projection_ortho(_radius * 2, _radius * 2, 0.1, _radius * 4));
        camera_apply(camera);
        gpu_set_cullmode(cull_noculling);
        everything(shd_vx_depth, method(self, function() { shader_set_uniform_f_array(shader_get_uniform(shd_vx_depth, "u_light"), light); }), _mx, _my, _mz);
        surface_reset_target();
    };

    /// A flat piece of four corners
    static quad = function(_points, _color, _alpha)
    {
        var _v = vertex_create_buffer();
        vertex_begin(_v, format);
        for (var _i = 0; _i < 6; _i++)
        {
            var _k = [0, 1, 2, 0, 2, 3][_i], _p = _points[_k];
            vertex_position_3d(_v, _p[0], _p[1], _p[2]);
            vertex_colour(_v, _color, _alpha);
            vertex_texcoord(_v, _k == 1 || _k == 2, _k >= 2);
        }
        vertex_end(_v);
        vertex_submit(_v, pr_trianglelist, -1);
        vertex_delete_buffer(_v);
    };

    static scene = function(_mirror)
    {
        var _view = matrix_build_lookat(eye[0], eye[1], eye[2], target[0], target[1], target[2], 0, 0, 1), _fov = 46, _wide = wide / tall;
        from = [eye[0], eye[1], _mirror ? 2 * HARBOUR_SEA - eye[2] : eye[2]];
        if (_mirror) _view = matrix_multiply(matrix_build(0, 0, 2 * HARBOUR_SEA, 0, 0, 0, 1, 1, -1), _view);
        above = _mirror ? HARBOUR_SEA - 0.4 : -1000;
        camera_set_view_mat(camera, _view);
        camera_set_proj_mat(camera, matrix_build_projection_perspective_fov(-_fov, -_wide, 1, 1600));
        camera_apply(camera);
        gpu_set_blendenable(false);
        // the sky: a wall far away that fills the picture
        var _ax = target[0] - eye[0], _ay = target[1] - eye[1], _az = target[2] - eye[2], _l = point_distance_3d(0, 0, 0, _ax, _ay, _az);
        _ax /= _l; _ay /= _l; _az /= _l;
        var _rl = point_distance(0, 0, _ax, _ay), _rx = -_ay / _rl, _ry = _ax / _rl, _ux = -_az * _ry, _uy = _az * _rx, _uz = _ax * _ry - _ay * _rx;
        var _h = 1400 * dtan(_fov / 2) * 1.1, _w = _h * _wide, _flip = _mirror ? -1 : 1, _corners = [];
        for (var _i = 0; _i < 4; _i++)
        {
            var _a = [-1, 1, 1, -1][_i], _b = [-1, -1, 1, 1][_i];
            array_push(_corners, [from[0] + _ax * 1400 + _rx * _a * _w + _ux * _b * _h, from[1] + _ay * 1400 + _ry * _a * _w + _uy * _b * _h, from[2] + (_az * 1400 + _uz * _b * _h) * _flip]);
        }
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(cull_noculling);
        var _s = shd_vx_sky;
        shader_set(_s);
        uniform_f(_s, "u_from", from[0], from[1], from[2], undefined);
        uniform_f(_s, "u_sun", sun[0], sun[1], sun[2], undefined);
        uniform_f(_s, "u_glow", glow[0], glow[1], glow[2], undefined);
        uniform_f(_s, "u_low", low[0], low[1], low[2], undefined);
        uniform_f(_s, "u_high", high_sky[0], high_sky[1], high_sky[2], undefined);
        uniform_f(_s, "u_more", night, time, 0, 0);
        quad(_corners, c_white, 1);
        shader_reset();
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(_mirror ? cull_clockwise : cull_counterclockwise);
        gpu_set_texfilter(false);
        everything(shd_vx_harbour, method(self, prepare), from[0], from[1], from[2]);
        gpu_set_cullmode(cull_noculling);
        if (!_mirror)
        {
            _s = shd_vx_sea;
            shader_set(_s);
            prepare_common(_s);
            uniform_f(_s, "u_more", 0, time, 1 / shadow_size, 1 / lerp(620, 520, evening));
            uniform_f(_s, "u_view", 1 / wide, 1 / tall, ring, ring_power);
            var _t = shader_get_sampler_index(_s, "u_mirror");
            texture_set_stage(_t, surface_get_texture(pictures[0]));
            gpu_set_texfilter_ext(_t, true);
            matrix_set(matrix_world, matrix_build(eye[0], eye[1], HARBOUR_SEA, 0, 0, 0, 1, 1, 1));
            vertex_submit(sea, pr_trianglelist, -1);
            matrix_set(matrix_world, matrix_build_identity());
            shader_reset();
        }
        // glass, and the light in the mist
        gpu_set_blendenable(true);
        gpu_set_zwriteenable(false);
        renderer.draw_transparent();
        if (night > 0)
        {
            gpu_set_blendmode_ext(bm_one, bm_one);
            shader_set(shd_vx_beam);
            for (var _i = 0; _i < 2; _i++)
            {
                var _b = _i ? -1 : 1, _dx = beam[0] * _b, _dy = beam[1] * _b, _dz = beam[2] * 0.25;
                var _ex = from[0] - beacon[0], _ey = from[1] - beacon[1], _ez = from[2] - beacon[2];
                var _nx = _dy * _ez - _dz * _ey, _ny = _dz * _ex - _dx * _ez, _nz = _dx * _ey - _dy * _ex, _n = max(0.001, point_distance_3d(0, 0, 0, _nx, _ny, _nz));
                _nx /= _n; _ny /= _n; _nz /= _n;
                var _long = 230, _a = 2.2, _c = 26, _qx = beacon[0] + _dx * _long, _qy = beacon[1] + _dy * _long, _qz = beacon[2] + _dz * _long;
                quad([[beacon[0] - _nx * _a, beacon[1] - _ny * _a, beacon[2] - _nz * _a], [_qx - _nx * _c, _qy - _ny * _c, _qz - _nz * _c], [_qx + _nx * _c, _qy + _ny * _c, _qz + _nz * _c], [beacon[0] + _nx * _a, beacon[1] + _ny * _a, beacon[2] + _nz * _a]], #ffe9b8, night * 0.62);
            }
            shader_reset();
            gpu_set_blendmode(bm_normal);
        }
        gpu_set_blendenable(false);
        gpu_set_zwriteenable(true);
    };

    static draw_world = function()
    {
        wide = surface_get_width(application_surface);
        tall = surface_get_height(application_surface);
        colors();
        gpu_set_blendenable(false);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_texfilter(false);
        var _start = get_timer();
        if (shadow_wait-- <= 0 || passes[0] > 1)
        {
            repeat (passes[0]) shadows();
            shadow_wait = small ? 3 : (film ? 0 : 1); // the sun is slow: not in every frame
        }
        repeat (passes[1])
        {
            surface_set_target(picture(0, wide div mirror_part, tall div mirror_part));
            draw_clear(c_black);
            scene(true);
            surface_reset_target();
        }
        repeat (passes[2])
        {
            draw_clear(c_black);
            scene(false);
        }
        cost_draw += get_timer() - _start;
        renderer.use_shader();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(cull_noculling);
        gpu_set_blendenable(true);
    };

    /// For the autotest: what each part of a frame costs. A part is drawn five times instead of once; the longer frame shows its price, also
    /// on a screen that waits for the next picture. Call it each frame, true = finished, the answers are in cost.lines
    static measure = function()
    {
        static _tries = [["one frame", 1, 1, 1, 0], ["the shadows five times", 5, 1, 1, 0], ["the mirror five times", 1, 5, 1, 0], ["the mirror in full size five times", 1, 5, 1, 1], ["the scene five times", 1, 1, 5, 0], ["one frame again", 1, 1, 1, 0]];
        if (cost == undefined) cost = { at: 0, frames: 0, start: 0, lines: [], part: mirror_part };
        if (cost.at >= array_length(_tries)) return true;
        var _t = _tries[cost.at];
        time = 15; // everything stands, the sun is low
        passes = [_t[1], _t[2], _t[3]];
        mirror_part = _t[4] ? 1 : cost.part;
        cost.frames++;
        var _first = os_browser == browser_not_a_browser ? 20 : 4, _count = os_browser == browser_not_a_browser ? 60 : 8; // a browser without a graphics card needs a second for each
        if (cost.frames == _first) { cost.start = get_timer(); cost_draw = 0; }
        if (cost.frames == _first + _count)
        {
            array_push(cost.lines, $"harbour, {_t[0]}: {string_format((get_timer() - cost.start) / 1000 / _count, 1, 2)} ms, of these {string_format(cost_draw / 1000 / _count, 1, 2)} ms of GML and submitting; {wide} x {tall}, {renderer.triangles_drawn} triangles, {renderer.chunks_drawn} chunks");
            show_debug_message("VX: " + array_last(cost.lines));
            cost.at++;
            cost.frames = 0;
            passes = [1, 1, 1];
            mirror_part = cost.part;
        }
        return false;
    };

    static bloom = function()
    {
        if (small) return;
        var _w = wide div 4, _h = tall div 4, _step = shader_get_uniform(shd_vx_glow, "u_step");
        gpu_set_texfilter(true);
        gpu_set_blendenable(false);
        for (var _i = 0; _i < 2; _i++)
        {
            surface_set_target(picture(2 + _i, _w, _h));
            shader_set(shd_vx_glow);
            shader_set_uniform_f(_step, _i ? 0 : 1 / _w, _i ? 1 / _h : 0, _i ? 0 : 1);
            draw_surface_stretched(_i ? pictures[2] : application_surface, 0, 0, _w, _h);
            shader_reset();
            surface_reset_target();
        }
        gpu_set_blendenable(true);
        surface_set_target(application_surface);
        matrix_set(matrix_view, matrix_build_lookat(wide / 2, tall / 2, -100, wide / 2, tall / 2, 0, 0, 1, 0));
        matrix_set(matrix_projection, matrix_build_projection_ortho(wide, os_browser == browser_not_a_browser && (os_type == os_windows || os_type == os_gdk || os_type == os_xboxseriesxs) ? -tall : tall, 1, 200)); // Direct3D: upwards
        gpu_set_blendmode(bm_add);
        draw_surface_stretched_ext(pictures[3], 0, 0, wide, tall, c_white, lerp(0.06, 0.55, evening));
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        gpu_set_texfilter(false);
    };

    static draw = function()
    {
        if (film) return;
        demo_text(16, 52, $"harbour.vox: {array_length(vox.models)} models, {total + array_length(movers)} things. {landed} have become blocks of the world, {renderer.triangles_drawn} triangles, {string_format(slow, 1, 2)} ms for an update");
        demo_text(16, 74, "drag: turn   up, down: higher, lower   Q, E: nearer, farther   space: once more", #dfe8f2);
    };

    static clean = function()
    {
        for (var _i = 0; _i < 4; _i++) if (surface_exists(pictures[_i])) surface_free(pictures[_i]);
        for (var _i = 0; _i < array_length(models); _i++) if (models[_i] != undefined) models[_i].destroy();
        renderer.destroy();
        voxel_world_destroy(world);
        vox.destroy();
        camera_destroy(camera);
    };
}
