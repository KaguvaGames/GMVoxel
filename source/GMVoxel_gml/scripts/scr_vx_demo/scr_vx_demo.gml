// The demo: a world of blocks to walk in, dig and build. DemoWorld makes the land as one walks, DemoPlayer is the one who
// walks; GMVoxel does the rest.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // tools/windows/vx_apk.ps1 -Autotest turns it on: Android has no environment variables
#macro DEMO_SEA 20         // z of the water's surface

enum Block
{
    Air, Grass, Dirt, Stone, Cobble, Sand, Wood, Leaves, Planks, Glass, Water, Lamp, Bricks, Snow, Coal, Gold, Flower, Weed, Slab, Stairs, StairsY, StairsBack, StairsYBack, Ice, Letter, Castle, Roof, Banner
}

function demo_text(_x, _y, _text, _color = c_white, _scale = 1)
{
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
}

/// For a film: waits until everything is made, and takes all of it at once. In the game the meshes come during the next frames
function demo_finish(_world)
{
    voxel_world_finish(_world, 60000);
    var _calls = __GMVoxel_get_dispatcher();
    repeat (60) __ext_core_function_dispatch_calls(_calls.handler, _calls.decoders);
}

/// What the block types look like. Also used by the tests
function demo_define_types(_world)
{
    var _slab = voxel_shape_create(_world), _stairs = voxel_shape_create(_world), _plant = voxel_shape_create(_world);
    voxel_shape_add_box(_world, _slab, 0, 0, 0, 1, 1, 0.5);
    voxel_shape_add_box(_world, _stairs, 0, 0, 0, 1, 1, 0.5); // up towards +x
    voxel_shape_add_box(_world, _stairs, 0.5, 0, 0.5, 1, 1, 1);
    voxel_shape_add_cross(_world, _plant);
    var _cutout = VoxelRender.Cutout, _clear = VoxelRender.Transparent;
    voxel_type_define(_world, Block.Grass, { tile_top: 0, tile_side: 1, tile_bottom: 2 });
    voxel_type_define(_world, Block.Dirt, { tile: 2 });
    voxel_type_define(_world, Block.Stone, { tile: 3 });
    voxel_type_define(_world, Block.Cobble, { tile: 4 });
    voxel_type_define(_world, Block.Sand, { tile: 5 });
    voxel_type_define(_world, Block.Wood, { tile: 7, tile_side: 6 });
    voxel_type_define(_world, Block.Leaves, { tile: 8, render: _cutout, filter: 1, cull_same: false, corner_shade: true });
    voxel_type_define(_world, Block.Planks, { tile: 9 });
    voxel_type_define(_world, Block.Glass, { tile: 10, render: _cutout });
    voxel_type_define(_world, Block.Water, { tile: 11, render: _clear, mask: 2, drop: 2 }); // mask 2: one walks and looks through it
    voxel_type_define(_world, Block.Lamp, { tile: 12, light: 15 });
    voxel_type_define(_world, Block.Bricks, { tile: 13 });
    voxel_type_define(_world, Block.Snow, { tile_top: 14, tile_side: 15, tile_bottom: 2 });
    voxel_type_define(_world, Block.Coal, { tile: 16 });
    voxel_type_define(_world, Block.Gold, { tile: 17 });
    voxel_type_define(_world, Block.Flower, { tile: 18, render: _cutout, shape: _plant, mask: 4 });
    voxel_type_define(_world, Block.Weed, { tile: 19, render: _cutout, shape: _plant, mask: 4 });
    voxel_type_define(_world, Block.Slab, { tile: 4, shape: _slab });
    for (var _i = 0; _i < 4; _i++)
        voxel_type_define(_world, Block.Stairs + _i, { tile: 9, shape: _i == 0 ? _stairs : voxel_shape_rotated(_world, _stairs, _i) });
    voxel_type_define(_world, Block.Ice, { tile: 20, render: _clear, filter: 3 });
    voxel_type_define(_world, Block.Letter, { tile: 21 }); // an F, to see whether pictures are the right way round
    voxel_type_define(_world, Block.Castle, { tile: 22 });
    voxel_type_define(_world, Block.Roof, { tile: 23 });
    voxel_type_define(_world, Block.Banner, { tile: 24 });
}

// ---------------------------------------------------------------------------------------------------------------------
// Land: hills, beaches, caves and trees, made 32 x 32 columns at a time. The same on every machine
// ---------------------------------------------------------------------------------------------------------------------
function DemoLand(_world, _seed) constructor
{
    world = _world;
    made = ds_map_create();
    seed = _seed;
    grid = array_create(4096); // random numbers for the hills
    for (var _i = 0; _i < 4096; _i++) grid[_i] = next() / 65536;
    heights = array_create(4);
    for (var _i = 0; _i < 4; _i++) heights[_i] = buffer_create(32 * 32 * 2, buffer_fixed, 2);

    // a tree as a clip: 5 x 5 x 8
    var _b = buffer_create(5 * 5 * 8, buffer_fixed, 1);
    for (var _z = 0; _z < 8; _z++) for (var _y = 0; _y < 5; _y++) for (var _x = 0; _x < 5; _x++)
    {
        var _d = max(abs(_x - 2), abs(_y - 2)), _corner = abs(_x - 2) == 2 && abs(_y - 2) == 2, _wide = _z == 3 || _z == 4 ? 2 : 1;
        var _leaf = _z >= 3 && _d <= _wide && !(_corner && _z == 4) && !(_z == 7 && _x != 2 && _y != 2);
        buffer_write(_b, buffer_u8, _x == 2 && _y == 2 && _z < 6 ? Block.Wood : (_leaf && _z < 8 ? Block.Leaves : Block.Air));
    }
    tree = voxel_clip_from_buffer(5, 5, 8, _b, 0, buffer_u8);
    buffer_delete(_b);

    static next = function() // 0 to 65535, the same on every platform
    {
        seed = (seed * 75 + 74) mod 65537;
        return seed & 65535;
    };

    static noise = function(_x, _y) // 0 to 1, smooth
    {
        var _ix = floor(_x), _iy = floor(_y), _fx = _x - _ix, _fy = _y - _iy;
        _fx = _fx * _fx * (3 - 2 * _fx);
        _fy = _fy * _fy * (3 - 2 * _fy);
        _ix = real(_ix & 63);
        _iy = real(_iy & 63);
        var _jx = (_ix + 1) mod 64, _jy = (_iy + 1) mod 64;
        var _a = grid[_iy * 64 + _ix], _b = grid[_iy * 64 + _jx], _c = grid[_jy * 64 + _ix], _d = grid[_jy * 64 + _jx];
        return (_a + (_b - _a) * _fx) + ((_c + (_d - _c) * _fx) - (_a + (_b - _a) * _fx)) * _fy;
    };

    static height_at = function(_x, _y)
    {
        var _hills = noise(_x / 46, _y / 46), _rough = noise(_x / 13 + 20, _y / 13 + 7), _far = noise(_x / 130 + 3, _y / 130 + 40);
        return floor(10 + _hills * 16 + _rough * 5 + _far * _far * 34);
    };

    /// Makes the land of one column of chunks
    static make = function(_cx, _cy)
    {
        ds_map_set(made, $"{_cx},{_cy}", true);
        seed = real(((_cx + 1000) * 7919 + (_cy + 1000) * 104729) & 65535);
        var _ox = _cx * 32, _oy = _cy * 32, _land = heights[0], _soil = heights[1], _rock = heights[2], _beach = heights[3];
        for (var _i = 0; _i < 4; _i++) buffer_seek(heights[_i], buffer_seek_start, 0);
        for (var _y = 0; _y < 32; _y++) for (var _x = 0; _x < 32; _x++)
        {
            var _h = height_at(_ox + _x, _oy + _y);
            buffer_write(_land, buffer_s16, _h);
            buffer_write(_soil, buffer_s16, _h - 1);
            buffer_write(_rock, buffer_s16, _h - 4);
            buffer_write(_beach, buffer_s16, _h <= DEMO_SEA + 2 ? _h : 0);
        }
        // from the surface down: what comes later lies deeper
        voxel_fill_heights(world, _ox, _oy, 32, 32, 0, _land, 0, buffer_s16, Block.Grass);
        voxel_fill_heights(world, _ox, _oy, 32, 32, 0, _soil, 0, buffer_s16, Block.Dirt);
        voxel_fill_heights(world, _ox, _oy, 32, 32, 0, _beach, 0, buffer_s16, Block.Sand);
        voxel_fill_heights(world, _ox, _oy, 32, 32, 0, _rock, 0, buffer_s16, Block.Stone);
        voxel_replace(world, _ox, _oy, 44, _ox + 31, _oy + 31, 80, Block.Grass, Block.Snow);
        voxel_replace(world, _ox, _oy, 0, _ox + 31, _oy + 31, DEMO_SEA - 1, Block.Air, Block.Water);
        for (var _i = 0; _i < 14; _i++) // ore
        {
            var _x = _ox + 2 + next() mod 28, _y = _oy + 2 + next() mod 28, _z = 2 + next() mod 16, _gold = next() mod 3 == 0;
            voxel_replace(world, _x, _y, _z, _x + 1, _y + 1, _z + 1, Block.Stone, _gold ? Block.Gold : Block.Coal);
        }
        var _x = _ox + 8 + next() mod 16, _y = _oy + 8 + next() mod 16, _z = 5 + next() mod 8, _angle = next() mod 360; // a cave
        for (var _i = 0; _i < 22; _i++)
        {
            var _wide = 1.6 + (next() mod 100) / 70, _low = min(height_at(_x - 3, _y - 3), height_at(_x + 3, _y - 3), height_at(_x - 3, _y + 3), height_at(_x + 3, _y + 3), height_at(_x, _y));
            if (_low > DEMO_SEA + 2 || _z + 5 < _low) voxel_fill_sphere(world, _x, _y, _z, _wide, Block.Air); // not through the ground of a lake
            _angle += next() mod 80 - 40;
            _x = clamp(_x + lengthdir_x(1.8, _angle), _ox + 4, _ox + 28);
            _y = clamp(_y + lengthdir_y(1.8, _angle), _oy + 4, _oy + 28);
            _z = clamp(_z + (next() mod 100) / 60 - 0.6, 4, 40);
        }
        for (var _i = 0; _i < 26; _i++)
        {
            var _tx = _ox + 3 + next() mod 26, _ty = _oy + 3 + next() mod 26, _kind = next() mod 10, _top = voxel_top(world, _tx, _ty, -1, 200);
            if (_top < 0 || voxel_get(world, _tx, _ty, _top) != Block.Grass) continue;
            if (_kind < 3) voxel_paste(world, tree, _tx - 2, _ty - 2, _top + 1, 0, true);
            else voxel_set(world, _tx, _ty, _top + 1, _kind < 5 ? Block.Flower : Block.Weed);
        }
    };

    /// Makes at most `count` missing columns around a place, the nearest first. Returns how many
    static around = function(_x, _y, _radius, _count)
    {
        var _cx = floor(_x / 32), _cy = floor(_y / 32), _done = 0;
        for (var _r = 0; _r <= _radius; _r++)
            for (var _dy = -_r; _dy <= _r; _dy++)
                for (var _dx = -_r; _dx <= _r; _dx++)
                {
                    if (max(abs(_dx), abs(_dy)) != _r || ds_map_exists(made, $"{_cx + _dx},{_cy + _dy}")) continue;
                    if (_done >= _count) return _done;
                    make(_cx + _dx, _cy + _dy);
                    _done++;
                }
        return _done;
    };

    static clean = function()
    {
        for (var _i = 0; _i < 4; _i++) buffer_delete(heights[_i]);
        voxel_data_destroy(tree);
        ds_map_destroy(made);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// Who walks: a box of 0.6 x 0.6 x 1.8 blocks, its eyes at 1.62. x and y are its middle, z is under its feet
// ---------------------------------------------------------------------------------------------------------------------
function DemoPlayer(_x, _y, _z) constructor
{
    x = _x;
    y = _y;
    z = _z;
    turn = 0;        // where it looks, in degrees: 0 = +x, 90 = +y
    tilt = 0;        // up is positive
    fall = 0;
    flying = false;
    on_ground = false;
    swimming = false;
    lift = 0;        // the eyes follow steps smoothly

    /// along, across: -1 to 1. up: jump, swim or fly up; down: fly down
    static walk = function(_world, _along, _across, _up, _down, _seconds)
    {
        var _length = max(1, point_distance(0, 0, _along, _across)), _speed = (flying ? 16 : (swimming ? 3 : 5)) * _seconds / _length;
        var _dx = (dcos(turn) * _along - dsin(turn) * _across) * _speed, _dy = (dsin(turn) * _along + dcos(turn) * _across) * _speed, _dz;
        swimming = voxel_get(_world, x, y, z + 0.8) == Block.Water;
        if (flying) { _dz = (_up - _down) * 12 * _seconds; fall = 0; }
        else if (swimming)
        {
            fall = lerp(fall, _up ? 4 : -2, 1 - power(0.01, _seconds));
            _dz = fall * _seconds;
        }
        else
        {
            if (_up && on_ground) fall = 8.4;
            _dz = fall * _seconds - 13 * _seconds * _seconds;
            fall = max(fall - 26 * _seconds, -50);
        }
        var _m = voxel_move_box(_world, x, y, z, 0.6, 0.6, 1.8, _dx, _dy, clamp(_dz, -8, 8), on_ground && !flying ? 0.6 : 0, 1);
        if (_m == undefined) return;
        if (_m.stepped) lift -= _m.z - z;
        lift *= power(0.00001, _seconds);
        x = _m.x;
        y = _m.y;
        z = _m.z;
        on_ground = _m.on_ground;
        if (_m.blocked_z) fall = 0;
    };

    static eye = function() { return z + 1.62 + lift; };
    static look = function() { return [dcos(turn) * dcos(tilt), dsin(turn) * dcos(tilt), dsin(tilt)]; };
}

// ---------------------------------------------------------------------------------------------------------------------
// Page 1
// ---------------------------------------------------------------------------------------------------------------------
function DemoWorld(_auto) constructor
{
    auto = _auto;
    touch = os_type == os_android || os_type == os_ios;
    web = os_browser != browser_not_a_browser;
    radius = web || touch ? 5 : 6; // columns of 32 blocks around the player
    world = voxel_world_create(32, 32);
    demo_define_types(world);
    voxel_world_set_option(world, VoxelOption.WaitNeighbours, 1);
    renderer = new VoxelRenderer(world, spr_vx_tiles, 8, 8);
    land = new DemoLand(world, 12345);
    camera = camera_create();
    fov = 70;

    land.around(16, 16, 1, 9);
    player = new DemoPlayer(16.5, 16.5, max(0, voxel_top(world, 16, 16, 1, 200)) + 1);
    blocks = [Block.Grass, Block.Cobble, Block.Planks, Block.Bricks, Block.Glass, Block.Lamp, Block.Slab, Block.Stairs, Block.Flower];
    chosen = 2;
    undo = [];
    hit = undefined;
    day = 1;           // 1 = noon, 0 = night
    wanted_day = 1;
    lods = false;
    locked = false;
    lock_seen = false;
    mouse_x0 = 0;
    mouse_y0 = 0;
    message = "";
    message_time = 0;
    slow = 0;          // longest update of the last second, in ms
    slow_now = 0;
    slow_timer = 0;
    frame_time = 0;
    // touch
    stick = -1;
    stick_x = 0;
    stick_y = 0;
    finger = -1;
    finger_x = 0;
    finger_y = 0;
    finger_moved = 0;
    finger_time = 0;

    static say = function(_text) { message = _text; message_time = 3; };

    /// Runs a change of the world so that it can be taken back
    static edit = function(_change)
    {
        voxel_changes_begin(world);
        _change();
        var _list = voxel_changes_end(world);
        if (voxel_changes_count(_list) == 0) { voxel_data_destroy(_list); return; }
        array_push(undo, _list);
        if (array_length(undo) > 100) { voxel_data_destroy(undo[0]); array_delete(undo, 0, 1); }
    };

    static take_back = function()
    {
        if (array_length(undo) == 0) return;
        var _list = array_pop(undo);
        voxel_changes_apply(world, _list, true);
        voxel_data_destroy(_list);
    };

    static dig = function() { if (hit != undefined) edit(function() { voxel_set(world, hit.x, hit.y, hit.z, Block.Air); }); };

    static build = function()
    {
        if (hit == undefined || hit.side < 0) return;
        var _type = blocks[chosen];
        if (_type == Block.Stairs) _type += [0, 1, 2, 3][real(round(player.turn / 90) & 3)]; // upwards, away from the player
        // not where the player stands
        var _solid = (voxel_type_get(world, _type, VoxelTypeField.Mask) & 1) != 0;
        if (_solid && abs(hit.next_x + 0.5 - player.x) < 0.8 && abs(hit.next_y + 0.5 - player.y) < 0.8 && hit.next_z + 1 > player.z && hit.next_z < player.z + 1.8) return;
        place_type = _type;
        edit(function() { voxel_set(world, hit.next_x, hit.next_y, hit.next_z, place_type); });
    };

    static blast = function() { if (hit != undefined) edit(function() { voxel_fill_sphere(world, hit.hit_x, hit.hit_y, hit.hit_z, 4.5, Block.Air); }); };

    /// A small house on the block one looks at
    static house = function()
    {
        if (hit == undefined) return;
        edit(function() { demo_house(world, hit.x - 4, hit.y - 4, hit.z + 1); });
    };

    static save = function()
    {
        say("saving...");
        voxel_world_save(world, "gmvoxel_demo.vox", function(_ok) { say(_ok ? "saved: O loads it" : "not saved: " + voxel_last_error()); });
    };
    static load = function()
    {
        var _n = voxel_world_load(world, "gmvoxel_demo.vox");
        say(_n >= 0 ? $"{_n} chunks loaded" : "nothing to load");
    };

    static use_lods = function(_on)
    {
        lods = _on;
        voxel_world_set_option(world, VoxelOption.Lod1, _on ? 96 : 0);
        voxel_world_set_option(world, VoxelOption.Lod2, _on ? 192 : 0);
    };

    static step = function()
    {
        var _seconds = min(delta_time / 1000000, 0.1);
        frame_time = lerp(frame_time, delta_time / 1000, 0.05);
        message_time = max(0, message_time - _seconds);
        if (!auto) { if (touch) control_touch(_seconds); else control_keys(_seconds); }
        day = lerp(day, wanted_day, auto ? 1 : 1 - power(0.2, _seconds));
        var _look = player.look();
        hit = voxel_raycast(world, player.x, player.y, player.eye(), _look[0], _look[1], _look[2], 6, 5);

        var _t = get_timer();
        land.around(player.x, player.y, radius, 1);
        renderer.update(player.x, player.y, player.eye());
        slow_now = max(slow_now, (get_timer() - _t) / 1000);
        slow_timer += _seconds;
        if (slow_timer > 1) { slow = slow_now; slow_now = 0; slow_timer = 0; }
    };

    static control_keys = function(_seconds)
    {
        if (!locked)
        {
            if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 44) { locked = true; lock_seen = false; mouse_x0 = device_mouse_x_to_gui(0); mouse_y0 = device_mouse_y_to_gui(0); window_mouse_set_locked(true); window_set_cursor(cr_none); }
        }
        else
        {
            // a browser locks the mouse a little later, or not at all: until then the pointer's own way counts
            if (window_mouse_get_locked()) lock_seen = true;
            var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
            player.turn += (lock_seen || !web ? window_mouse_get_delta_x() : _mx - mouse_x0) * 0.15;
            player.tilt = clamp(player.tilt - (lock_seen || !web ? window_mouse_get_delta_y() : _my - mouse_y0) * 0.15, -89, 89);
            mouse_x0 = _mx;
            mouse_y0 = _my;
            if (mouse_check_button_pressed(mb_left)) dig();
            if (mouse_check_button_pressed(mb_right)) build();
            if (keyboard_check_pressed(vk_escape) || (web && lock_seen && !window_mouse_get_locked())) release();
        }
        var _along = keyboard_check(ord("W")) - keyboard_check(ord("S")) + keyboard_check(vk_up) - keyboard_check(vk_down);
        var _across = keyboard_check(ord("D")) - keyboard_check(ord("A")) + keyboard_check(vk_right) - keyboard_check(vk_left);
        var _parts = ceil(_seconds / 0.02);
        repeat (_parts) player.walk(world, _along, _across, keyboard_check(vk_space), keyboard_check(vk_shift), _seconds / _parts);
        for (var _i = 0; _i < 9; _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) chosen = _i;
        if (mouse_wheel_up()) chosen = (chosen + 8) mod 9;
        if (mouse_wheel_down()) chosen = (chosen + 1) mod 9;
        if (keyboard_check_pressed(ord("Z"))) take_back();
        if (keyboard_check_pressed(ord("B"))) blast();
        if (keyboard_check_pressed(ord("H"))) house();
        if (keyboard_check_pressed(ord("F"))) player.flying = !player.flying;
        if (keyboard_check_pressed(ord("N"))) wanted_day = wanted_day > 0.5 ? 0 : 1;
        if (keyboard_check_pressed(ord("L"))) use_lods(!lods);
        if (keyboard_check_pressed(ord("K"))) save();
        if (keyboard_check_pressed(ord("O"))) load();
    };

    /// Left thumb walks, the other side looks; a tap digs, a long press builds; the hotbar can be touched, buttons jump and undo
    static control_touch = function(_seconds)
    {
        var _along = 0, _across = 0, _jump = false;
        for (var _d = 0; _d < 5; _d++)
        {
            var _x = device_mouse_x_to_gui(_d), _y = device_mouse_y_to_gui(_d);
            if (device_mouse_check_button_pressed(_d, mb_left) && _y > 44)
            {
                if (_y > DEMO_H - 84 && abs(_x - DEMO_W / 2) < 290) chosen = clamp(floor((_x - DEMO_W / 2 + 288) / 64), 0, 8);
                else if (_x > DEMO_W - 130 && _y > DEMO_H - 130) { }
                else if (_x > DEMO_W - 130 && _y < 170) take_back();
                else if (_x < DEMO_W * 0.4 && stick < 0) { stick = _d; stick_x = _x; stick_y = _y; }
                else if (_x >= DEMO_W * 0.4 && finger < 0) { finger = _d; finger_x = _x; finger_y = _y; finger_moved = 0; finger_time = 0; }
            }
            var _held = device_mouse_check_button(_d, mb_left);
            if (_held && _x > DEMO_W - 130 && _y > DEMO_H - 130) _jump = true;
            if (_d == stick)
            {
                if (!_held) stick = -1;
                else { _across = clamp((_x - stick_x) / 70, -1, 1); _along = clamp((stick_y - _y) / 70, -1, 1); }
            }
            if (_d == finger)
            {
                finger_time += _seconds;
                finger_moved += point_distance(finger_x, finger_y, _x, _y);
                player.turn += (_x - finger_x) * 0.25;
                player.tilt = clamp(player.tilt - (_y - finger_y) * 0.25, -89, 89);
                finger_x = _x;
                finger_y = _y;
                if (!_held)
                {
                    finger = -1;
                    if (finger_moved < 14) { if (finger_time < 0.3) dig(); else build(); }
                }
            }
        }
        var _parts = ceil(_seconds / 0.02);
        repeat (_parts) player.walk(world, _along, _across, _jump, false, _seconds / _parts);
    };

    static release = function()
    {
        locked = false;
        window_mouse_set_locked(false);
        window_set_cursor(cr_default);
    };

    /// The 3D part, in the Draw event
    static draw_world = function()
    {
        var _x = player.x, _y = player.y, _z = player.eye(), _look = player.look(), _far = (radius + 0.5) * 32 * 1.2;
        var _sky = merge_colour(#070b18, #8fc3ee, day);
        renderer.sky_color = merge_colour(#141c38, c_white, day);
        renderer.minimum_light = 0.03;
        renderer.fog_color = _sky;
        renderer.fog_end = (radius - 0.5) * 32;
        renderer.fog_start = renderer.fog_end * 0.6;
        draw_clear(_sky);
        // GameMaker's surfaces are upside down: negative angles turn the picture round again. z is up, +y is right of +x
        camera_set_view_mat(camera, matrix_build_lookat(_x, _y, _z, _x + _look[0], _y + _look[1], _z + _look[2], 0, 0, 1));
        camera_set_proj_mat(camera, matrix_build_projection_perspective_fov(-fov, -DEMO_W / DEMO_H, 0.05, _far));
        camera_apply(camera);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(cull_counterclockwise);
        gpu_set_texfilter(false);
        renderer.draw(_x, _y, _z);
        if (hit != undefined && !auto) draw_frame(hit.x, hit.y, hit.z);
        gpu_set_cullmode(cull_noculling); // water is also seen from below
        renderer.draw_transparent();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
    };

    /// Lines around the block one looks at
    static draw_frame = function(_x, _y, _z)
    {
        static format = undefined;
        if (format == undefined)
        {
            vertex_format_begin();
            vertex_format_add_position_3d();
            vertex_format_add_colour();
            format = vertex_format_end();
        }
        var _v = vertex_create_buffer(), _a = -0.004, _b = 1.004;
        vertex_begin(_v, format);
        for (var _i = 0; _i < 4; _i++)
        {
            var _p = _i & 1 ? _b : _a, _q = _i & 2 ? _b : _a;
            vertex_position_3d(_v, _x + _a, _y + _p, _z + _q); vertex_colour(_v, c_black, 1); vertex_position_3d(_v, _x + _b, _y + _p, _z + _q); vertex_colour(_v, c_black, 1);
            vertex_position_3d(_v, _x + _p, _y + _a, _z + _q); vertex_colour(_v, c_black, 1); vertex_position_3d(_v, _x + _p, _y + _b, _z + _q); vertex_colour(_v, c_black, 1);
            vertex_position_3d(_v, _x + _p, _y + _q, _z + _a); vertex_colour(_v, c_black, 1); vertex_position_3d(_v, _x + _p, _y + _q, _z + _b); vertex_colour(_v, c_black, 1);
        }
        vertex_end(_v);
        vertex_submit(_v, pr_linelist, -1);
        vertex_delete_buffer(_v);
    };

    static draw = function()
    {
        if (voxel_get(world, player.x, player.y, player.eye()) == Block.Water) { draw_set_alpha(0.35); draw_set_color(#1f5fa8); draw_rectangle(0, 0, DEMO_W, DEMO_H, false); draw_set_alpha(1); }
        draw_set_color(c_white);
        var _cx = DEMO_W / 2, _cy = DEMO_H / 2;
        draw_rectangle(_cx - 9, _cy - 1, _cx + 9, _cy + 1, false);
        draw_rectangle(_cx - 1, _cy - 9, _cx + 1, _cy + 9, false);
        for (var _i = 0; _i < 9; _i++)
        {
            var _x = _cx - 288 + _i * 64, _y = DEMO_H - 76, _tile = voxel_type_get(world, blocks[_i], VoxelTypeField.TileRight);
            draw_set_color(_i == chosen ? #f2cc8f : #1b2430);
            draw_rectangle(_x + 2, _y, _x + 61, _y + 59, false);
            draw_set_color(#39485a);
            draw_rectangle(_x + 6, _y + 4, _x + 57, _y + 55, false);
            draw_sprite_part_ext(spr_vx_tiles, 0, (_tile mod 8) * 16, (_tile div 8) * 16, 16, blocks[_i] == Block.Slab ? 8 : 16, _x + 8, _y + (blocks[_i] == Block.Slab ? 30 : 6), 3, 3, c_white, 1);
        }
        if (touch)
        {
            draw_set_alpha(0.4);
            draw_set_color(c_black);
            draw_circle(DEMO_W - 70, DEMO_H - 70, 52, false);
            draw_circle(DEMO_W - 70, 110, 44, false);
            if (stick >= 0) draw_circle(stick_x, stick_y, 70, true);
            draw_set_alpha(1);
            demo_text(DEMO_W - 94, DEMO_H - 80, "jump", c_white, 1.2);
            demo_text(DEMO_W - 92, 100, "undo", c_white, 1.2);
        }
        var _info = (obj_vx_app.autotest ? "" : $"{fps} fps   ") + $"{renderer.chunks_drawn} chunks, {renderer.triangles_drawn} triangles   longest update {string_format(slow, 1, 2)} ms   {renderer.waiting} waiting";
        demo_text(17, 53, _info, c_black);
        demo_text(16, 52, _info);
        if (!touch)
        {
            var _help = locked || auto ? "WASD walk  space jump  left dig  right build  1-9 block  Z undo  H house  B blast  F fly  N night  L coarser  K save  O load" : "click to play";
            demo_text(17, 75, _help, c_black);
            demo_text(16, 74, _help, locked || auto ? #dfe8f2 : #f2cc8f);
        }
        if (message_time > 0) demo_text(16, 100, message, #f2cc8f, 1.4);
    };

    static clean = function()
    {
        if (locked) release();
        for (var _i = 0; _i < array_length(undo); _i++) voxel_data_destroy(undo[_i]);
        land.clean();
        renderer.destroy();
        voxel_world_destroy(world);
        camera_destroy(camera);
    };
}

/// A house of 9 x 8 blocks with a door, windows, stairs, a roof and lamps
function demo_house(_world, _x, _y, _z)
{
    voxel_fill(_world, _x, _y, _z, _x + 8, _y + 7, _z + 7, Block.Air);
    voxel_fill(_world, _x, _y, _z - 1, _x + 8, _y + 7, _z - 1, Block.Cobble);
    voxel_fill(_world, _x, _y, _z, _x + 8, _y + 7, _z + 3, Block.Planks);
    voxel_fill(_world, _x + 1, _y + 1, _z, _x + 7, _y + 6, _z + 3, Block.Air);
    voxel_fill(_world, _x + 4, _y, _z, _x + 4, _y, _z + 1, Block.Air);
    for (var _i = 0; _i < 2; _i++)
    {
        voxel_fill(_world, _x + 2 + _i * 4, _y, _z + 1, _x + 2 + _i * 4, _y, _z + 2, Block.Glass);
        voxel_fill(_world, _x + _i * 8, _y + 3, _z + 1, _x + _i * 8, _y + 4, _z + 2, Block.Glass);
        for (var _k = 0; _k < 2; _k++) voxel_fill(_world, _x + _i * 8, _y + _k * 7, _z, _x + _i * 8, _y + _k * 7, _z + 3, Block.Wood);
    }
    for (var _i = 0; _i < 4; _i++) // the roof: stairs from both sides
    {
        voxel_fill(_world, _x, _y + _i, _z + 4 + _i, _x + 8, _y + _i, _z + 4 + _i, Block.StairsY);
        voxel_fill(_world, _x, _y + 7 - _i, _z + 4 + _i, _x + 8, _y + 7 - _i, _z + 4 + _i, Block.StairsYBack);
        if (_i < 3) for (var _k = 0; _k < 2; _k++) voxel_fill(_world, _x + _k * 8, _y + _i + 1, _z + 4 + _i, _x + _k * 8, _y + 6 - _i, _z + 4 + _i, Block.Bricks);
    }
    voxel_set(_world, _x + 4, _y + 5, _z + 3, Block.Lamp);
    voxel_set(_world, _x + 4, _y - 1, _z + 3, Block.Lamp);
    for (var _i = 0; _i < 3; _i++) voxel_set(_world, _x + 1 + _i, _y + 6, _z, Block.Slab);
}

// ---------------------------------------------------------------------------------------------------------------------
// Pictures for the autotest
// ---------------------------------------------------------------------------------------------------------------------

/// Puts the camera at a place, looking at another one
function demo_look(_scene, _x, _y, _z, _tx, _ty, _tz)
{
    var _p = _scene.player, _dx = _tx - _x, _dy = _ty - _y, _dz = _tz - _z;
    _p.x = _x;
    _p.y = _y;
    _p.z = _z - 1.62;
    _p.lift = 0;
    _p.turn = darctan2(_dy, _dx);
    _p.tilt = darctan2(_dz, point_distance(0, 0, _dx, _dy));
}

function demo_place(_scene, _shot)
{
    var _w = _scene.world;
    _scene.wanted_day = 1;
    switch (_shot)
    {
        case 0: // the land
            demo_look(_scene, -20, -20, voxel_top(_w, -20, -20, -1, 200) + 16, 40, 40, 22);
            break;
        case 1: // a house by day
        case 2: // and at night
            var _h = voxel_top(_w, 16, 16, 1, 200) + 1;
            if (_shot == 1)
            {
                voxel_fill(_w, 2, -2, _h - 4, 30, 26, _h - 1, Block.Grass);
                voxel_fill(_w, 2, -2, _h, 30, 26, _h + 24, 0);
                demo_house(_w, 12, 12, _h);
                global.vt_house = _h;
            }
            _h = global.vt_house;
            if (_shot == 2) _scene.wanted_day = 0;
            demo_look(_scene, 8, 3, _h + 5, 16, 15, _h + 3);
            break;
        case 3: // in a cave
            voxel_fill_sphere(_w, 60, 60, 8, 7, Block.Air);
            voxel_fill(_w, 50, 50, 1, 70, 70, 3, Block.Stone);
            voxel_replace(_w, 50, 50, 4, 70, 70, 4, Block.Air, Block.Water);
            voxel_set(_w, 63, 62, 4, Block.Lamp);
            voxel_set(_w, 64, 57, 10, Block.Lamp);
            demo_look(_scene, 55, 58, 8, 63, 61, 6);
            break;
        case 4: // every block
            var _base = 90;
            voxel_fill(_w, 0, 0, _base - 1, 31, 12, _base - 1, Block.Planks);
            for (var _i = 1; _i <= Block.Letter; _i++) voxel_set(_w, 2 + ((_i - 1) mod 12) * 2, 3 + ((_i - 1) div 12) * 4, _base, _i);
            for (var _i = 0; _i < 3; _i++) voxel_set(_w, 2 + ((Block.Letter - 1) mod 12) * 2 + 2 + _i, 7, _base + _i, Block.Letter);
            demo_look(_scene, 13, -7, _base + 8, 13.5, 6, _base);
            break;
        case 5: // water
            var _best = [0, 0];
            for (var _i = 0; _i < 400; _i++)
            {
                var _x = (_i mod 20) * 16 - 160, _y = (_i div 20) * 16 - 160;
                if (voxel_get(_w, _x, _y, DEMO_SEA - 1) == Block.Water) { _best = [_x, _y]; break; }
            }
            demo_look(_scene, _best[0], _best[1], DEMO_SEA + 5, _best[0] + 30, _best[1] + 22, DEMO_SEA);
            break;
        case 6: // far away, coarser
            _scene.use_lods(true);
            demo_look(_scene, 16, -60, 100, 40, 60, 20);
            break;
    }
}
