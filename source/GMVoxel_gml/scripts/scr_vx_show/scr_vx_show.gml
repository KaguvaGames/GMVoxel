// The showcase: a castle that builds itself on an island, block by block, while the sun goes down. Every block is a voxel_set into the
// living world: light, corners and triangles follow by themselves. The look is shd_vx_show, given to VoxelRenderer.use_shader.

#macro SHOW_TOP 41 // the ground of the castle

/// The land: an island with a flat top in the middle of a sea, and mountains far away
function show_land(_world, _land, _columns)
{
    var _h = buffer_create(32 * 32 * 2, buffer_fixed, 2), _low = buffer_create(32 * 32 * 2, buffer_fixed, 2), _sand = buffer_create(32 * 32 * 2, buffer_fixed, 2);
    for (var _cy = -_columns; _cy < _columns; _cy++) for (var _cx = -_columns; _cx < _columns; _cx++)
    {
        var _ox = _cx * 32, _oy = _cy * 32, _high = 0;
        buffer_seek(_h, buffer_seek_start, 0);
        buffer_seek(_low, buffer_seek_start, 0);
        buffer_seek(_sand, buffer_seek_start, 0);
        for (var _y = _oy; _y < _oy + 32; _y++) for (var _x = _ox; _x < _ox + 32; _x++)
        {
            var _r = point_distance(0, 0, _x, _y), _n = _land.noise(_x / 24 + 9, _y / 24 + 4), _m = _land.noise(_x / 9 + 31, _y / 9 + 17);
            var _edge = _r + (_n - 0.5) * 34, _z;
            if (_edge < 36) _z = SHOW_TOP - 1;
            else
            {
                var _t = clamp((_edge - 36) / 62, 0, 1);
                _z = lerp(SHOW_TOP - 1, 12, _t * _t * (3 - 2 * _t)) + (_m - 0.5) * 5 * min(1, (_edge - 36) / 14);
                _z = min(_z, SHOW_TOP - 1);
            }
            if (_r < 33) _z = SHOW_TOP - 1;
            if (_r > 150) // far mountains
            {
                var _far = _land.noise(_x / 52 + 21, _y / 52 + 33);
                _z = max(_z, 10 + clamp((_r - 150) / 60, 0, 1) * (_far * _far * 78 + _m * 6 - 8));
            }
            _z = floor(_z);
            _high = max(_high, _z);
            buffer_write(_h, buffer_s16, _z);
            buffer_write(_low, buffer_s16, _z - 1 - (_n > 0.5));
            buffer_write(_sand, buffer_s16, _z <= DEMO_SEA + 1 ? _z : 0);
        }
        voxel_fill_heights(_world, _ox, _oy, 32, 32, 0, _h, 0, buffer_s16, Block.Grass);
        voxel_fill_heights(_world, _ox, _oy, 32, 32, 0, _low, 0, buffer_s16, Block.Stone);
        voxel_fill_heights(_world, _ox, _oy, 32, 32, 0, _sand, 0, buffer_s16, Block.Sand);
        if (_high > 58) voxel_replace(_world, _ox, _oy, 58, _ox + 31, _oy + 31, 110, Block.Grass, Block.Snow);
        voxel_replace(_world, _ox, _oy, 0, _ox + 31, _oy + 31, DEMO_SEA - 1, Block.Air, Block.Water);
        _land.seed = real(((_cx + 1000) * 7919 + (_cy + 1000) * 104729) & 65535);
        repeat (_high > DEMO_SEA + 2 ? 34 : 0)
        {
            var _tx = _ox + 3 + _land.next() mod 26, _ty = _oy + 3 + _land.next() mod 26, _kind = _land.next() mod 10, _r2 = point_distance(0, 0, _tx, _ty);
            if (_r2 < 31 || (abs(_tx) < 6 && _ty < 0 && _ty > -90)) continue;
            var _top = voxel_top(_world, _tx, _ty, -1, 200);
            if (_top < 0 || voxel_get(_world, _tx, _ty, _top) != Block.Grass) continue;
            if (_kind < 6) voxel_paste(_world, _land.tree, _tx - 2, _ty - 2, _top + 1, 0, true);
            else voxel_set(_world, _tx, _ty, _top + 1, _kind < 8 ? Block.Flower : Block.Weed);
        }
    }
    buffer_delete(_h);
    buffer_delete(_low);
    buffer_delete(_sand);
}

/// A list of blocks in the order they are built
function ShowPlan() constructor
{
    blocks = ds_map_create(); // place -> type. What comes later wins

    static put = function(_x, _y, _z, _type) { blocks[? (_z * 256 + _y + 128) * 256 + _x + 128] = _type; };
    static box = function(_x1, _y1, _z1, _x2, _y2, _z2, _type)
    {
        for (var _z = _z1; _z <= _z2; _z++) for (var _y = _y1; _y <= _y2; _y++) for (var _x = _x1; _x <= _x2; _x++) put(_x, _y, _z, _type);
    };
    /// Four walls with teeth on top
    static walls = function(_x1, _y1, _z1, _x2, _y2, _z2, _thick)
    {
        for (var _y = _y1; _y <= _y2; _y++) for (var _x = _x1; _x <= _x2; _x++)
        {
            var _in = min(_x - _x1, _x2 - _x, _y - _y1, _y2 - _y);
            if (_in >= _thick) continue;
            for (var _z = _z1; _z <= _z2; _z++) put(_x, _y, _z, _z == _z1 || _z == _z2 - 1 ? Block.Cobble : Block.Castle);
            if (_in == 0 && ((_x + _y) & 3) < 2) put(_x, _y, _z2 + 1, Block.Castle);
        }
    };
    /// A round tower with windows, a wider top and a pointed roof
    static tower = function(_cx, _cy, _r, _z1, _z2, _roof)
    {
        for (var _y = -_r - 1; _y <= _r + 1; _y++) for (var _x = -_r - 1; _x <= _r + 1; _x++)
        {
            var _d = point_distance(0, 0, _x, _y);
            if (_d <= _r + 0.35 && _d > _r - 1.1) for (var _z = _z1; _z <= _z2; _z++) put(_cx + _x, _cy + _y, _z, _z == _z1 || (_z - _z1) mod 11 == 10 ? Block.Cobble : Block.Castle);
            if (_d <= _r + 0.35) put(_cx + _x, _cy + _y, _z2, Block.Planks);
            if (_d <= _r + 1.35 && _d > _r - 0.6) for (var _z = _z2 - 1; _z <= _z2 + 1; _z++) put(_cx + _x, _cy + _y, _z, Block.Castle);
            if (_d <= _r + 1.35 && _d > _r + 0.3 && ((_x + _y) & 1)) put(_cx + _x, _cy + _y, _z2 + 2, Block.Castle);
        }
        for (var _z = _z1 + 6; _z < _z2 - 4; _z += 7) for (var _i = 0; _i < 4; _i++) // windows: a lamp behind glass
        {
            var _wx = _cx + [_r, -_r, 0, 0][_i], _wy = _cy + [0, 0, _r, -_r][_i], _ix = sign(_cx - _wx), _iy = sign(_cy - _wy);
            for (var _k = 0; _k < 2; _k++)
            {
                put(_wx, _wy, _z + _k, Block.Glass);
                put(_wx + _ix, _wy + _iy, _z + _k, Block.Lamp);
            }
        }
        for (var _i = 0; _i < 4; _i++) put(_cx + [_r + 2, -_r - 2, 0, 0][_i], _cy + [0, 0, _r + 2, -_r - 2][_i], _z2, Block.Lamp);
        for (var _z = 0; _z <= _roof; _z++)
        {
            var _w = (_r + 0.9) * (1 - _z / _roof), _from = ceil(_w);
            for (var _y = -_from; _y <= _from; _y++) for (var _x = -_from; _x <= _from; _x++)
            {
                var _d = point_distance(0, 0, _x, _y);
                if (_d <= _w + 0.3 && _d > _w - 1.6) put(_cx + _x, _cy + _y, _z2 + 2 + _z, Block.Roof);
            }
        }
        put(_cx, _cy, _z2 + 3 + _roof, Block.Gold);
        put(_cx, _cy, _z2 + 4 + _roof, Block.Gold);
        for (var _i = 1; _i < 5; _i++) for (var _k = 0; _k < 2; _k++) if (_i < 4 || _k == 0) put(_cx + _i, _cy, _z2 + 5 + _roof + _k, Block.Banner);
        for (var _k = 0; _k < 2; _k++) put(_cx, _cy, _z2 + 5 + _roof + _k, Block.Wood);
    };
    static castle = function()
    {
        var _g = SHOW_TOP;
        box(-24, -24, _g - 1, 24, 24, _g - 1, Block.Cobble);
        walls(-25, -25, _g, 25, 25, _g + 9, 2);
        for (var _i = -20; _i <= 20; _i += 8) for (var _s = -1; _s <= 1; _s += 2) { put(_i, _s * 26, _g + 6, Block.Lamp); put(_s * 26, _i, _g + 6, Block.Lamp); }
        tower(-25, -25, 5, _g, _g + 17, 11);
        tower(25, -25, 5, _g, _g + 17, 11);
        tower(-25, 25, 5, _g, _g + 21, 12);
        tower(25, 25, 5, _g, _g + 21, 12);
        // the gate, towards -y
        walls(-7, -29, _g, 7, -20, _g + 13, 2);
        box(-7, -29, _g + 11, 7, -20, _g + 11, Block.Planks);
        for (var _x = -3; _x <= 3; _x++) for (var _z = 0; _z < 8 - max(0, abs(_x) - 1); _z++) for (var _y = -29; _y <= -20; _y++) put(_x, _y, _g + _z, Block.Air);
        for (var _z = 1; _z < 8; _z++) for (var _s = -1; _s <= 1; _s += 2) { put(_s * 5, -30, _g + _z + 2, Block.Banner); if (_z < 7) put(_s * 6, -30, _g + _z + 2, Block.Banner); }
        put(-4, -30, _g + 5, Block.Lamp);
        put(4, -30, _g + 5, Block.Lamp);
        // the keep
        walls(-13, -8, _g, 13, 14, _g + 22, 2);
        box(-12, -7, _g + 20, 12, 13, _g + 20, Block.Planks);
        for (var _i = -9; _i <= 9; _i += 6) for (var _z = _g + 5; _z < _g + 20; _z += 7) for (var _k = 0; _k < 3; _k++) for (var _s = 0; _s < 2; _s++)
        {
            put(_i, _s ? 14 : -8, _z + _k, Block.Glass);
            put(_i, _s ? 13 : -7, _z + _k, Block.Lamp);
            put(_s ? 13 : -13, _i + 3, _z + _k, Block.Glass);
            put(_s ? 12 : -12, _i + 3, _z + _k, Block.Lamp);
        }
        for (var _x = -2; _x <= 2; _x++) for (var _z = 3; _z < 17; _z++) if (_z > 3 || (_x & 1)) put(_x, -9, _g + _z, Block.Banner);
        tower(-13, -8, 3, _g, _g + 28, 9);
        tower(13, -8, 3, _g, _g + 28, 9);
        tower(-13, 14, 3, _g, _g + 31, 9);
        tower(13, 14, 3, _g, _g + 31, 9);
        tower(0, 4, 7, _g + 20, _g + 50, 19);
        for (var _y = -88; _y < -29; _y++) for (var _x = -2; _x <= 2; _x++) // the way up
        {
            put(_x, _y, -1, Block.Cobble); // -1: on the ground, wherever that is
            if (abs(_x) == 2 && _y mod 8 == 0) { put(_x * 2, _y, -2, Block.Lamp); }
        }
    };
    /// The blocks in building order: from the ground up, with some disorder
    static finish = function()
    {
        var _keys = ds_map_keys_to_array(blocks), _n = array_length(_keys), _order = array_create(_n), _list = array_create(_n);
        for (var _i = 0; _i < _n; _i++)
        {
            var _place = _keys[_i], _x = _place mod 256 - 128, _y = (_place div 256) mod 256 - 128, _z = _place div 65536;
            if (_place < 0) { _place += 65536 * 4; _x = _place mod 256 - 128; _y = (_place div 256) mod 256 - 128; _z = _place div 65536 - 4; }
            var _type = blocks[? _keys[_i]], _when = _z < 0 ? random(12) + 20 : (_z - SHOW_TOP + 1) + random(5) + point_distance(0, 0, _x, _y) * 0.12;
            _list[_i] = [_x, _y, _z, _type];
            _order[_i] = floor(_when * 64) * 1048576 + _i;
        }
        array_sort(_order, true);
        var _sorted = array_create(_n);
        for (var _i = 0; _i < _n; _i++) _sorted[_i] = _list[_order[_i] mod 1048576];
        ds_map_destroy(blocks);
        return _sorted;
    };
}

/// film: every frame is a 60th of a second, and the camera flies by itself. castle: false for a page that makes its own world (scr_vx_story)
function DemoShow(_auto, _film = false, _castle = true) constructor
{
    auto = _auto;
    film = _film;
    small = os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios;
    random_set_seed(5);
    world = voxel_world_create(32, 32);
    demo_define_types(world);
    voxel_world_set_option(world, VoxelOption.WaitNeighbours, 1);
    renderer = new VoxelRenderer(world, spr_vx_tiles, 8, 8);
    land = new DemoLand(world, 777);
    plan = [];
    if (_castle)
    {
        show_land(world, land, small ? 5 : 9);
        var _plan = new ShowPlan();
        _plan.castle();
        plan = _plan.finish();
    }
    total = array_length(plan);
    sun_high = 24;     // where the sun starts, in degrees, and from which side it comes
    sun_way = 62;
    middle = [0, 0, 45]; // what the shadows are made for, and how far around it
    around = small ? 90 : 112;
    haze = small ? 235 : 520;
    field = 52;
    lamps_always = false;
    lamp_power = 1;
    beams = 0;           // light that is seen in the air, where the sun comes through a hole
    air = [1, 1, 1];     // a tint of the light from the sky: warmer shade
    built = 0;
    time = 0;
    yaw = 0;
    high = 0.4;
    far = 105;
    evening = 0;
    slow = 0;
    pictures = [-1, -1, -1, -1]; // the mirror, the shadows, two for the glow
    camera = camera_create();
    shadow_size = small ? 1024 : 4096;
    shadow_wait = 0;
    light = array_create(16, 0);
    sun = [0, 0, -1];
    eye = [0, 0, 0];
    target = [0, 0, 60];
    mouse_was = 0;
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    format = vertex_format_end();

    static build = function(_until)
    {
        for (var _i = built; _i < _until; _i++)
        {
            var _p = plan[_i], _z = _p[2];
            if (_z < 0) // something on the ground: the way, and lamps on posts beside it
            {
                var _top = voxel_top(world, _p[0], _p[1], -1, 200);
                if (_top < DEMO_SEA) continue;
                if (_z == -1) voxel_set(world, _p[0], _p[1], _top, _p[3]);
                else { voxel_set(world, _p[0], _p[1], _top + 1, Block.Wood); voxel_set(world, _p[0], _p[1], _top + 2, _p[3]); }
            }
            else voxel_set(world, _p[0], _p[1], _z, _p[3]);
        }
        built = _until;
    };

    static step = function()
    {
        var _dt = film ? 1 / 60 : min(delta_time / 1000000, 0.05);
        time += _dt;
        var _grow = clamp((time - 0.4) / 8, 0, 1);
        if (built < total) build(floor(total * _grow));
        if (film)
        {
            var _t = clamp(time / 15, 0, 1), _s = _t * _t * (3 - 2 * _t);
            yaw = lerp(-128, 12, _s);
            high = lerp(0.05, 0.30, clamp(time / 7, 0, 1)) - 0.17 * power(clamp((time - 9) / 6, 0, 1), 1.5);
            far = lerp(118, 116, _s);
            evening = clamp((time - 6.5) / 6.5, 0, 1);
        }
        else
        {
            if (auto || !mouse_check_button(mb_left)) yaw += _dt * 4;
            else yaw -= (device_mouse_x_to_gui(0) - mouse_was) * 0.2;
            mouse_was = device_mouse_x_to_gui(0);
            if (keyboard_check(vk_up)) high = min(1.3, high + _dt * 0.5);
            if (keyboard_check(vk_down)) high = max(0.02, high - _dt * 0.5);
            if (keyboard_check(ord("Q"))) far = max(40, far - _dt * 40);
            if (keyboard_check(ord("E"))) far = min(170, far + _dt * 40);
            evening = 0.5 - 0.5 * cos(max(0, time - 9) * 0.16);
        }
        target = [0, 0, 56 + 10 * _grow];
        eye = [dsin(yaw) * far * cos(high), -dcos(yaw) * far * cos(high), max(DEMO_SEA + 3, target[2] - 16 + far * 1.1 * sin(high) - 12 * (1 - _grow))];
        var _start = get_timer();
        renderer.update(eye[0], eye[1], eye[2]);
        slow += ((get_timer() - _start) / 1000 - slow) * 0.05;
        if (film) demo_finish(world);
    };

    static picture = function(_i, _w, _h)
    {
        if (surface_exists(pictures[_i]) && (surface_get_width(pictures[_i]) != _w || surface_get_height(pictures[_i]) != _h)) surface_free(pictures[_i]);
        if (!surface_exists(pictures[_i])) pictures[_i] = surface_create(_w, _h);
        return pictures[_i];
    };

    static colors = function()
    {
        // by the height of the sun: gold, then red, then the blue of the night
        var _e = evening, _mix = function(_a, _b, _c, _t) { return _t < 0.5 ? lerp(_a, _b, _t * 2) : lerp(_b, _c, _t * 2 - 1); };
        var _k = 1 - clamp((_e - 0.45) / 0.35, 0, 1);
        glow = [3.2 * _k, _mix(2.35, 1.25, 0.8, _e) * _k, _mix(1.45, 0.45, 0.3, _e) * _k];
        low = [_mix(0.26, 0.46, 0.030, _e), _mix(0.38, 0.22, 0.045, _e), _mix(0.56, 0.21, 0.110, _e)];
        high_sky = [_mix(0.13, 0.085, 0.004, _e), _mix(0.27, 0.12, 0.008, _e), _mix(0.58, 0.30, 0.030, _e)];
        lamps = clamp((_e - 0.30) / 0.4, 0, 1);
        lamps = lamps_always ? lamp_power : 0.12 + 0.88 * lamps;
        night = clamp((_e - 0.6) / 0.4, 0, 1);
        var _up = lerp(sun_high, 2, min(1, _e * 1.35)), _way = sun_way - 12 * _e;
        sun = [dcos(_way) * dcos(_up) * -1, dsin(_way) * dcos(_up) * -1, -dsin(_up)];
    };

    /// Uniforms of shd_vx_show, right after shader_set
    static prepare = function()
    {
        var _s = shd_vx_show;
        shader_set_uniform_f(shader_get_uniform(_s, "u_eye"), from[0], from[1], from[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_sun"), sun[0], sun[1], sun[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_glow"), glow[0], glow[1], glow[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_low"), low[0], low[1], low[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_high"), high_sky[0] * air[0], high_sky[1] * air[1], high_sky[2] * air[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_more"), lamps, time, 1 / shadow_size, 1 / lerp(haze, haze * 0.65, evening));
        shader_set_uniform_f(shader_get_uniform(_s, "u_view"), 1 / wide, 1 / tall, above, water);
        shader_set_uniform_f_array(shader_get_uniform(_s, "u_light"), light);
        var _at = [0, 0, 0];
        for (var _i = 0; _i < 3; _i++) _at[_i] = from[0] * light[_i] + from[1] * light[4 + _i] + from[2] * light[8 + _i] + light[12 + _i];
        shader_set_uniform_f(shader_get_uniform(_s, "u_beam"), _at[0], _at[1], _at[2], small ? 0 : beams);
        var _map = shader_get_sampler_index(_s, "u_map"), _mirror = shader_get_sampler_index(_s, "u_mirror");
        texture_set_stage(_map, surface_get_texture(pictures[1]));
        gpu_set_texfilter_ext(_map, false);
        if (water) texture_set_stage(_mirror, surface_get_texture(pictures[0]));
        else texture_set_stage(_mirror, sprite_get_texture(spr_vx_tiles, 0)); // the picture that is being drawn may not be read
        gpu_set_texfilter_ext(_mirror, true);
    };

    static shadows = function()
    {
        var _radius = around, _m = middle, _dot = _radius * 2 / shadow_size;
        var _side = abs(sun[2]) > 0.99, _view = matrix_build_lookat(0, 0, 0, sun[0], sun[1], sun[2], _side, 0, !_side), _p = matrix_transform_vertex(_view, _m[0], _m[1], _m[2]);
        _view[12] -= round(_p[0] / _dot) * _dot; // whole dots: the shadows stand still when the middle moves
        _view[13] -= round(_p[1] / _dot) * _dot;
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
        camera_set_proj_mat(camera, matrix_build_projection_ortho(_radius * 2, _radius * 2, -_radius * 4, _radius * 4)); // from far behind: Direct3D cuts off what is nearer, OpenGL doesn't
        camera_apply(camera);
        gpu_set_cullmode(cull_noculling);
        renderer.use_shader(shd_vx_depth, function() { shader_set_uniform_f_array(shader_get_uniform(shd_vx_depth, "u_light"), light); });
        renderer.draw(_m[0], _m[1], _m[2]);
        surface_reset_target();
    };

    /// The world and the sky, with the camera or its mirror image
    static scene = function(_mirror)
    {
        var _view = matrix_build_lookat(eye[0], eye[1], eye[2], target[0], target[1], target[2], 0, 0, 1), _fov = field, _wide = wide / tall;
        from = [eye[0], eye[1], _mirror ? 2 * DEMO_SEA - eye[2] : eye[2]];
        if (_mirror) _view = matrix_multiply(matrix_build(0, 0, 2 * DEMO_SEA, 0, 0, 0, 1, 1, -1), _view);
        above = _mirror ? DEMO_SEA + 0.01 : -10;
        water = 0;
        camera_set_view_mat(camera, _view);
        camera_set_proj_mat(camera, matrix_build_projection_perspective_fov(-_fov, -_wide, 0.3, 900));
        camera_apply(camera);
        gpu_set_blendenable(false);
        // the sky: a wall far away that fills the picture
        var _ax = target[0] - eye[0], _ay = target[1] - eye[1], _az = target[2] - eye[2], _l = point_distance_3d(0, 0, 0, _ax, _ay, _az);
        _ax /= _l; _ay /= _l; _az /= _l;
        var _rl = point_distance(0, 0, _ax, _ay), _rx = -_ay / _rl, _ry = _ax / _rl, _ux = -_az * _ry, _uy = _az * _rx, _uz = _ax * _ry - _ay * _rx;
        var _h = 800 * dtan(_fov / 2) * 1.1, _w = _h * _wide, _v = vertex_create_buffer(), _flip = _mirror ? -1 : 1;
        vertex_begin(_v, format);
        for (var _i = 0; _i < 6; _i++)
        {
            var _a = [-1, 1, 1, -1, 1, -1][_i], _b = [-1, -1, 1, -1, 1, 1][_i];
            vertex_position_3d(_v, from[0] + _ax * 800 + _rx * _a * _w + _ux * _b * _h, from[1] + _ay * 800 + _ry * _a * _w + _uy * _b * _h, from[2] + (_az * 800 + _uz * _b * _h) * _flip);
            vertex_colour(_v, c_white, 1);
            vertex_texcoord(_v, 0, 0);
        }
        vertex_end(_v);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(cull_noculling);
        var _s = shd_vx_sky;
        shader_set(_s);
        shader_set_uniform_f(shader_get_uniform(_s, "u_from"), from[0], from[1], from[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_sun"), sun[0], sun[1], sun[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_glow"), glow[0], glow[1], glow[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_low"), low[0], low[1], low[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_high"), high_sky[0], high_sky[1], high_sky[2]);
        shader_set_uniform_f(shader_get_uniform(_s, "u_more"), night, time, 0, 0);
        vertex_submit(_v, pr_trianglelist, -1);
        shader_reset();
        vertex_delete_buffer(_v);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(_mirror ? cull_clockwise : cull_counterclockwise);
        gpu_set_texfilter(false);
        renderer.use_shader(shd_vx_show, method(self, prepare));
        renderer.draw(from[0], from[1], from[2]);
        if (!_mirror)
        {
            water = 1;
            gpu_set_cullmode(cull_noculling);
            renderer.draw_transparent();
        }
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
        if (shadow_wait-- <= 0) { shadows(); shadow_wait = small ? 6 : 0; }
        var _w = wide, _h = tall;
        surface_set_target(picture(0, _w, _h));
        draw_clear(c_black);
        scene(true);
        surface_reset_target();
        draw_clear(c_black);
        scene(false);
        renderer.use_shader();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(cull_noculling);
        gpu_set_blendenable(true);
    };

    /// What shines gets a glow around it. In Draw End or later: it reads the finished picture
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
        // the 3D camera is still on for this one
        matrix_set(matrix_view, matrix_build_lookat(wide / 2, tall / 2, -100, wide / 2, tall / 2, 0, 0, 1, 0));
        matrix_set(matrix_projection, matrix_build_projection_ortho(wide, os_browser == browser_not_a_browser && (os_type == os_windows || os_type == os_gdk || os_type == os_xboxseriesxs) ? -tall : tall, 1, 200)); // Direct3D: upwards
        gpu_set_blendmode(bm_add);
        draw_surface_stretched_ext(pictures[3], 0, 0, wide, tall, c_white, lerp(0.16, 0.55, evening));
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        gpu_set_texfilter(false);
    };

    static draw = function()
    {
        if (film) return;
        demo_text(16, 52, $"{built} blocks set one by one, {renderer.chunks_drawn} chunks, {renderer.triangles_drawn} triangles, {string_format(slow, 1, 2)} ms for an update");
        demo_text(16, 74, "drag: turn   up, down: higher, lower   Q, E: nearer, farther", #dfe8f2);
    };

    static clean_more = function() {};
    static clean = function()
    {
        clean_more();
        for (var _i = 0; _i < 4; _i++) if (surface_exists(pictures[_i])) surface_free(pictures[_i]);
        land.clean();
        renderer.destroy();
        voxel_world_destroy(world);
        camera_destroy(camera);
    };
}
