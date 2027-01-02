// Four more pages with the look of the castle: digging and building with everything taken back, light, a big world, and saving

function story_ease(_from, _to, _t) { _t = clamp((_t - _from) / (_to - _from), 0, 1); return _t * _t * (3 - 2 * _t); }

/// What the pages share: the camera looks from eye to target, a finger or the mouse points at a block
function DemoStory(_auto, _film) : DemoShow(_auto, _film, false) constructor
{
    help = "";
    length = 12;     // seconds of the film
    from = [0, 0, 0];
    wide = DEMO_W;
    tall = DEMO_H;
    no_trees = undefined; // a function: true where make_land plants nothing

    static seconds = function() { return film ? 1 / 60 : min(delta_time / 1000000, 0.05); };

    static ready = function()
    {
        renderer.update(eye[0], eye[1], eye[2]);
        if (film) demo_finish(world);
    };

    /// The block under the mouse or the finger
    static pointed = function()
    {
        var _ax = target[0] - eye[0], _ay = target[1] - eye[1], _az = target[2] - eye[2], _l = point_distance_3d(0, 0, 0, _ax, _ay, _az);
        _ax /= _l; _ay /= _l; _az /= _l;
        var _rl = point_distance(0, 0, _ax, _ay), _rx = -_ay / _rl, _ry = _ax / _rl, _ux = -_az * _ry, _uy = _az * _rx, _uz = _ax * _ry - _ay * _rx;
        var _t = dtan(field / 2), _x = (device_mouse_x_to_gui(0) / DEMO_W * 2 - 1) * _t * DEMO_W / DEMO_H, _y = (1 - device_mouse_y_to_gui(0) / DEMO_H * 2) * _t;
        return voxel_raycast(world, eye[0], eye[1], eye[2], _ax + _rx * _x + _ux * _y, _ay + _ry * _x + _uy * _y, _az + _uz * _y, 300, 1);
    };
    static pressed = function() { return !film && !auto && mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 100; };

    /// Land from a function that gives the height of a column
    static make_land = function(_from_x, _from_y, _to_x, _to_y, _height, _trees)
    {
        var _b = [buffer_create(2048, buffer_fixed, 2), buffer_create(2048, buffer_fixed, 2), buffer_create(2048, buffer_fixed, 2), buffer_create(2048, buffer_fixed, 2)];
        for (var _oy = _from_y; _oy < _to_y; _oy += 32) for (var _ox = _from_x; _ox < _to_x; _ox += 32)
        {
            for (var _i = 0; _i < 4; _i++) buffer_seek(_b[_i], buffer_seek_start, 0);
            for (var _y = _oy; _y < _oy + 32; _y++) for (var _x = _ox; _x < _ox + 32; _x++)
            {
                var _z = floor(_height(_x, _y));
                buffer_write(_b[0], buffer_s16, _z);
                buffer_write(_b[1], buffer_s16, _z - 1);
                buffer_write(_b[2], buffer_s16, _z - 4 - (land.noise(_x / 7, _y / 7) > 0.5));
                buffer_write(_b[3], buffer_s16, _z <= DEMO_SEA + 1 ? _z : 0);
            }
            voxel_fill_heights(world, _ox, _oy, 32, 32, 0, _b[0], 0, buffer_s16, Block.Grass);
            voxel_fill_heights(world, _ox, _oy, 32, 32, 0, _b[1], 0, buffer_s16, Block.Dirt);
            voxel_fill_heights(world, _ox, _oy, 32, 32, 0, _b[2], 0, buffer_s16, Block.Stone);
            voxel_fill_heights(world, _ox, _oy, 32, 32, 0, _b[3], 0, buffer_s16, Block.Sand);
            voxel_replace(world, _ox, _oy, 0, _ox + 31, _oy + 31, DEMO_SEA - 1, Block.Air, Block.Water);
            land.seed = real(((_ox + 9000) * 79 + (_oy + 9000) * 1047) & 65535);
            repeat (_trees)
            {
                var _tx = _ox + 3 + land.next() mod 26, _ty = _oy + 3 + land.next() mod 26, _kind = land.next() mod 10, _top = voxel_top(world, _tx, _ty, -1, 200);
                if (_top < 0 || voxel_get(world, _tx, _ty, _top) != Block.Grass || (no_trees != undefined && no_trees(_tx, _ty))) continue;
                if (_kind < 4) voxel_paste(world, land.tree, _tx - 2, _ty - 2, _top + 1, 0, true);
                else voxel_set(world, _tx, _ty, _top + 1, _kind < 7 ? Block.Flower : Block.Weed);
            }
        }
        for (var _i = 0; _i < 4; _i++) buffer_delete(_b[_i]);
    };

    static draw = function()
    {
        if (film) return;
        demo_text(16, 52, help);
        demo_text(16, 74, $"{renderer.chunks_drawn} chunks, {renderer.triangles_drawn} triangles", #dfe8f2);
    };
}

/// A tunnel is dug through a cliff towards the evening sun, a bridge and a house are built, and then every change is taken back (voxel_changes_*)
function DemoDig(_auto, _film) : DemoStory(_auto, _film) constructor
{
    help = "Tap or click: dig    Right button or B: build a house    Z (hold): take everything back    Left, right: turn";
    length = 14;
    undo = [];
    sun_way = 95;
    sun_high = 13;
    air = [2.1, 1.35, 1.0];
    lamps_always = true;
    lamp_power = 1.25;
    beams = 0.0022;
    haze = small ? 235 : 330;
    field = 50;
    turned = 0;
    level = DEMO_SEA + 9; // the first free block above the meadow, the bridge and the floor of the tunnel
    no_trees = function(_x, _y) { return _y > -110 && _y < -4 && _x > -46 && _x < 32; };
    make_land(-160, -128, 160, 192, method(self, function(_x, _y)
    {
        var _n = land.noise(_x / 19 + 9, _y / 19 + 4), _m = land.noise(_x / 7 + 3, _y / 7 + 9), _low = DEMO_SEA - 6 + _n * 3;
        // the meadow, level where the bridge ends and where the house stands
        var _flat = min(1, max(abs(_x) - 5, 0) / 9, max(9 - _x, _x - 27, -47 - _y, _y + 31, 0) / 9), _meadow = level - 1 + max(0, _flat * (_n * 5 + _m * 2 - 1.5));
        var _shore = -29.5 + _m * 3 * min(1, max(abs(_x) - 5, 0) / 6);
        if (_y < _shore) return _meadow;
        // the cliff: a wall with a ledge, and the sea behind it. To the right it ends, and the sun comes in
        var _face = -3 + ((land.noise(_x / 11 + 30, 5) - 0.5) * 13 + (land.noise(_x / 3.5 + 10, 9) - 0.5) * 5) * clamp((abs(_x) - 5) / 7, 0, 1), _back = 25 + _m * 5, _wall = clamp((25 - _x + _m * 8) / 13, 0, 1);
        if (_y > _back) return max(lerp(DEMO_SEA + 3, _low - 4, clamp((_y - _back) / 9, 0, 1)), (_y > 110 && abs(_x - 12) > 34) * (DEMO_SEA + (_n - 0.42) * 46));
        if (_y < _face) return _low;
        var _ledge = 3 + 5 * land.noise(_x / 11 + 60, 2), _top = DEMO_SEA + 27 + _n * 10 + _m * 3;
        // two ledges, one above the other
        if (_y < _face + _ledge && abs(_x) > 8) _top = DEMO_SEA + 6 + 13 * land.noise(_x / 8 + 80, 7) + _m * 2;
        else if (_y < _face + _ledge + 5) _top = min(_top, DEMO_SEA + 23 + 7 * land.noise(_x / 9 + 20, 3) + _m);
        return lerp(DEMO_SEA + 2 + _m * 2, _top, _wall);
    }), 16);
    // flowers, high grass and rocks on the meadow
    for (var _i = 0; _i < 900; _i++)
    {
        var _x = -50 + land.next() mod 96, _y = -84 + land.next() mod 56, _z = voxel_top(world, _x, _y, -1, 200), _kind = land.next() mod 7;
        if (abs(_x) < 4 || voxel_get(world, _x, _y, _z) != Block.Grass) continue;
        voxel_set(world, _x, _y, _z + 1, _kind < 3 ? Block.Flower : Block.Weed);
    }
    var _rocks = [-9, -33, 2.3, -14, -37, 1.6, 6, -33, 1.4, 31, -34, 2.6, -20, -46, 2.4, 29, -50, 1.7];
    for (var _i = 0; _i < array_length(_rocks); _i += 3) voxel_fill_sphere(world, _rocks[_i], _rocks[_i + 1], voxel_top(world, _rocks[_i], _rocks[_i + 1], -1, 200) + 0.5, _rocks[_i + 2], Block.Cobble);
    for (var _i = 0; _i < 260; _i++) // coal and gold in the cliff
    {
        var _x = -44 + land.next() mod 66, _y = -8 + land.next() mod 34, _z = DEMO_SEA + land.next() mod 34;
        voxel_replace(world, _x, _y, _z, _x + 1, _y + 1, _z + 1, Block.Stone, _i mod 5 == 0 ? Block.Gold : (_i mod 5 < 3 ? Block.Coal : Block.Cobble));
    }
    for (var _i = 0; _i < 420; _i++) // green that hangs from the cliff
    {
        var _x = -46 + land.next() mod 70, _z = DEMO_SEA + 5 + land.next() mod 32, _y = -14, _long = 2 + land.next() mod 6;
        while (_y < 24 && voxel_get(world, _x, _y, _z) == Block.Air) _y++;
        if (_y > 22 || _y == -14 || (abs(_x) < 9 && _z < level + 13)) continue;
        for (var _k = 0; _k < _long && _z - _k > DEMO_SEA; _k++) if (voxel_get(world, _x, _y - 1, _z - _k) == Block.Air && voxel_get(world, _x, _y, _z - _k) != Block.Air) voxel_set(world, _x, _y - 1, _z - _k, Block.Leaves);
    }
    // the bridge and the house, as lists of blocks in the order they are built
    bridge = [];
    for (var _y = 1; _y >= -32; _y--)
    {
        for (var _x = -3; _x <= 3; _x++) array_push(bridge, [_x, _y, level - 1, abs(_x) == 3 ? Block.Wood : Block.Planks]);
        var _down = floor(sqr((_y + 15.5) / 15.5) * 9);
        for (var _x = -2; _x <= 2; _x += 4) for (var _z = 0; _z <= 1; _z++) array_push(bridge, [_x, _y, level - 2 - max(0, _down - _z), Block.Cobble]);
        if (_y mod 4 == 0) for (var _z = level - 2; _z > level - 2 - _down; _z--) { array_push(bridge, [-2, _y, _z, Block.Cobble]); array_push(bridge, [2, _y, _z, Block.Cobble]); }
        for (var _s = -1; _s <= 1; _s += 2)
        {
            array_push(bridge, [_s * 3, _y, level, Block.Wood]);
            if (_y mod 8 == 0) { array_push(bridge, [_s * 3, _y, level + 1, Block.Wood]); array_push(bridge, [_s * 3, _y, level + 2, Block.Lamp]); }
        }
    }
    house = [];
    house_at = [11, -45, level];
    var _w = voxel_world_create(32, 32);
    demo_define_types(_w);
    demo_house(_w, 2, 2, 2);
    var _windows = [4, 3, 8, 3, 3, 5, 9, 5, 3, 6, 9, 6];
    for (var _i = 0; _i < 12; _i += 2) voxel_set(_w, _windows[_i], _windows[_i + 1], 3 + (_i > 6), Block.Lamp); // light behind the windows
    for (var _z = 0; _z < 12; _z++)
    {
        var _row = [];
        for (var _y = 0; _y < 14; _y++) for (var _x = 0; _x < 14; _x++) { var _t = voxel_get(_w, _x, _y, _z); if (_t != Block.Air) array_push(_row, [_x, _y, _z, _t]); }
        array_shuffle_ext(_row);
        house = array_concat(house, _row);
    }
    voxel_world_destroy(_w);
    middle = [0, -14, 34];
    around = small ? 90 : 100;
    dug = -8;
    put_bridge = 0;
    put_house = 0;

    static keep = function(_change)
    {
        voxel_changes_begin(world);
        _change();
        var _list = voxel_changes_end(world);
        if (voxel_changes_count(_list) == 0) voxel_data_destroy(_list); else array_push(undo, _list);
    };
    static back = function(_n)
    {
        repeat (_n)
        {
            if (array_length(undo) == 0) return;
            var _list = array_pop(undo);
            voxel_changes_apply(world, _list, true);
            voxel_data_destroy(_list);
        }
    };
    static put_list = function(_list, _from, _to, _x, _y, _z) { for (var _i = _from; _i < _to; _i++) { var _b = _list[_i]; voxel_set(world, _x + _b[0], _y + _b[1], _z + _b[2], _b[3]); } };

    static step = function()
    {
        time += seconds();
        if (film || auto)
        {
            var _undo_at = 10;
            if (time < _undo_at) keep(function()
            {
                var _to = floor(lerp(-8, 37, clamp((time - 0.1) / 2.4, 0, 1)));
                for (; dug < _to; dug++) for (var _x = -7; _x <= 7; _x++) // a round tunnel with a level floor and rough walls
                {
                    var _r = 6.6 + ((dug * 7 + _x * 5) mod 4) * 0.22;
                    if (abs(_x) < _r) voxel_fill(world, _x, dug, level, _x, dug, level + 3 + floor(sqrt(_r * _r - _x * _x)), Block.Air);
                }
                var _n = floor(array_length(bridge) * clamp((time - 3.4) / 2.6, 0, 1));
                put_list(bridge, put_bridge, _n, 0, 0, 0);
                put_bridge = _n;
                _n = floor(array_length(house) * clamp((time - 6.2) / 2.6, 0, 1));
                put_list(house, put_house, _n, house_at[0], house_at[1], house_at[2] - 2);
                put_house = _n;
            });
            else back(max(1, ceil(array_length(undo) / max(1, (13 - time) * 60))));
        }
        else
        {
            turned += (keyboard_check(vk_right) - keyboard_check(vk_left)) * seconds() * 40;
            var _hit = pressed() || mouse_check_button_pressed(mb_right) || keyboard_check_pressed(ord("B")) ? pointed() : undefined;
            if (_hit != undefined)
            {
                spot = _hit;
                if (mouse_check_button_pressed(mb_left)) keep(function() { voxel_fill_sphere(world, spot.hit_x, spot.hit_y, spot.hit_z, 5, Block.Air); });
                else keep(function() { demo_house(world, spot.x - 4, spot.y - 4, spot.z + 1); });
            }
            if (keyboard_check(ord("Z"))) back(1);
        }
        evening = film ? lerp(0.33, 0.42, time / length) : 0.36;
        if (film)
        {
            // close to the cliff, then back over the bridge to the house, and in again
            var _a = story_ease(2.6, 6.6, time), _b = story_ease(6, 9.4, time), _c = story_ease(10, 14, time);
            eye = [1 - 9 * _a - 3 * _b + 5 * _c + time * 0.12, -29 - 21 * _a - 11 * _b + 14 * _c, level + 3.5 + 3.5 * _a + 1.5 * _b];
            target = [4 * _a + 4 * _b - 6 * _c, 10 - 20 * _a - 6 * _b + 8 * _c, level + 6 - 2.5 * _a + 2 * _c];
        }
        else
        {
            target = [4, -20, level + 4];
            eye = [target[0] + dsin(turned - 14) * 42, target[1] - dcos(turned - 14) * 42, level + 9];
        }
        ready();
    };
    static clean_more = function() { while (array_length(undo) > 0) voxel_data_destroy(array_pop(undo)); };
}

/// A dark hall: lamps go on row by row, then its roof opens and the sun comes in. All of it is voxel_set; the light follows by itself
function DemoHall(_auto, _film) : DemoStory(_auto, _film) constructor
{
    help = "Tap or click: a lamp, or take one away    Space: open the roof    Left, right: look    Up, down: walk";
    length = 12;
    sun_high = 103; // at this time of the evening that is 54 degrees
    sun_way = 86;
    field = 62;
    air = [0.9, 0.5, 0.3];
    voxel_world_set_option(world, VoxelOption.WaitNeighbours, 0); // nothing comes around it
    haze = small ? 235 : 700;
    walk = 0;
    turned = 0;
    open = false;
    opened = 0;
    lit = 0;
    lamps_always = true;
    lamp_power = 0.75;
    beams = 0.017;
    voxel_fill(world, -17, -70, 30, 17, 74, 56, Block.Castle); // a thin roof: the sun has to come through
    voxel_fill(world, -13, -68, 34, 13, 70, 47, Block.Air);
    for (var _y = -68; _y <= 70; _y++) for (var _x = -13; _x <= 13; _x++) // the floor, and a round roof
    {
        voxel_set(world, _x, _y, 33, abs(_x) < 3 ? (abs(_x) == 2 ? Block.Gold : Block.Banner) : ((_x + _y) & 2 ? Block.Planks : Block.Cobble));
        var _high = 47 + floor(sqrt(max(0, 13.5 * 13.5 - _x * _x)) * 0.62);
        voxel_fill(world, _x, _y, 47, _x, _y, _high, Block.Air);
        if (abs(_x) == 13) voxel_fill(world, _x, _y, 34, _x, _y, 36, Block.Bricks);
    }
    rows = [];
    for (var _y = -60; _y <= 64; _y += 12)
    {
        for (var _s = -1; _s <= 1; _s += 2)
        {
            voxel_fill(world, _s * 9 - 1, _y - 1, 34, _s * 9 + 1, _y + 1, 46, Block.Castle);
            voxel_fill(world, _s * 9 - 2, _y - 2, 34, _s * 9 + 2, _y + 2, 34, Block.Bricks);
            voxel_fill(world, _s * 9 - 2, _y - 2, 45, _s * 9 + 2, _y + 2, 45, Block.Bricks);
            voxel_fill(world, _s * 13, _y + 4, 38, _s * 13, _y + 8, 45, Block.Banner);
        }
        for (var _x = -8; _x <= 8; _x++) voxel_fill(world, _x, _y - 1, 46 + floor(sqrt(81 - _x * _x) * 0.75), _x, _y + 1, 56, Block.Castle); // an arch
        array_push(rows, _y);
    }
    // a statue at the end
    voxel_fill(world, -4, 62, 34, 4, 69, 36, Block.Cobble);
    voxel_fill(world, -2, 64, 37, 2, 67, 45, Block.Gold);
    voxel_fill(world, -4, 65, 42, 4, 66, 44, Block.Gold);
    voxel_fill(world, -1, 64, 46, 1, 66, 49, Block.Gold);
    middle = [0, 0, 45];
    around = small ? 90 : 84;

    static lamps_on = function(_row)
    {
        var _y = rows[_row];
        for (var _s = -1; _s <= 1; _s += 2)
        {
            voxel_set(world, _s * 7, _y, 40, Block.Lamp); // on the pillars
            voxel_set(world, _s * 4, _y + 6, 34, Block.Lamp); // along the carpet
            voxel_set(world, _s * 12, _y + 6, 46, Block.Lamp); // under the roof
            for (var _i = -1; _i <= 1; _i++) voxel_set(world, _s * 2, _y + _i, 47, Block.Lamp); // a ring that hangs from the arch
        }
        voxel_fill(world, -1, _y - 1, 47, 1, _y + 1, 47, Block.Wood);
        voxel_fill(world, 0, _y, 48, 0, _y, 52, Block.Wood);
    };
    static step = function()
    {
        time += seconds();
        evening = 0.36;
        var _dir = 0;
        if (film || auto)
        {
            var _n = clamp(floor((time + 0.9) / 0.42), 0, array_length(rows));
            for (; lit < _n; lit++) lamps_on(lit);
            open = time > 5.4;
            _dir = 7 * dsin(time * 22);
            walk = lerp(-64, -14, story_ease(-2, length + 1, time));
        }
        else
        {
            turned -= (keyboard_check(vk_right) - keyboard_check(vk_left)) * seconds() * 60;
            walk = clamp(walk + (keyboard_check(vk_up) - keyboard_check(vk_down)) * seconds() * 12, -64, 50);
            if (keyboard_check_pressed(vk_space)) open = true;
            if (pressed())
            {
                var _hit = pointed();
                if (_hit != undefined) { if (voxel_get(world, _hit.x, _hit.y, _hit.z) == Block.Lamp) voxel_set(world, _hit.x, _hit.y, _hit.z, Block.Air); else if (_hit.side >= 0) voxel_set(world, _hit.next_x, _hit.next_y, _hit.next_z, Block.Lamp); }
            }
        }
        if (open && opened < 140)
        {
            var _to = min(140, opened + seconds() * 46);
            for (var _i = floor(opened); _i < floor(_to); _i++) if ((_i mod 12) < 9) voxel_fill(world, -9, _i - 58, 50, 9, _i - 58, 60, Block.Air); // between the arches
            opened = _to;
            lamp_power = lerp(0.75, 0.4, clamp(opened / 90, 0, 1)); // the eye gets used to the sun
        }
        eye = [2.5 * dsin(time * 20) * film, walk, 39.5];
        target = [eye[0] + 40 * dsin(turned + _dir * 0.4), walk + 40 * dcos(turned), 45.5];
        ready();
    };
}

/// A flight over a world of kilometres. The land is made on the way, far chunks have fewer triangles (VoxelOption.Lod1, Lod2)
function DemoFar(_auto, _film) : DemoStory(_auto, _film) constructor
{
    help = "Arrow keys: fly left, right, higher, lower    Tap or hold a side of the screen: turn";
    length = 12;
    land.clean();
    land = new DemoLand(world, 4242);
    land.height_at = method(land, function(_x, _y) // higher than the page World: valleys, lakes and mountains with snow
    {
        var _far = clamp((noise(_x / 118 + 3, _y / 118 + 40) - 0.40) * 1.9, 0, 1), _rough = noise(_x / 13 + 20, _y / 13 + 7);
        return floor(11 + noise(_x / 46, _y / 46) * 15 + _rough * 4 + _far * sqrt(_far) * (44 + _rough * 12));
    });
    voxel_world_set_option(world, VoxelOption.Lod1, 160);
    voxel_world_set_option(world, VoxelOption.Lod2, 320);
    columns = small ? 7 : (_film ? 20 : 11);
    haze = small ? 215 : (_film ? 640 : 280);
    around = small ? 90 : 230;
    sun_high = 20;
    heading = 58;
    px = 0;
    py = 0;
    pz = 74;
    bank = 0;
    land.around(0, 0, _film ? columns + 1 : (small ? 4 : 3), _film ? 5000 : 81);

    static step = function()
    {
        var _dt = seconds();
        time += _dt;
        var _side = film || auto ? 0.5 * dsin(time * 26) : keyboard_check(vk_right) - keyboard_check(vk_left);
        if (!film && !auto && mouse_check_button(mb_left) && device_mouse_y_to_gui(0) > 100) _side = device_mouse_x_to_gui(0) > DEMO_W / 2 ? 1 : -1;
        bank = lerp(bank, _side, 1 - power(0.1, _dt));
        heading += bank * 30 * _dt;
        if (!film) pz = clamp(pz + (keyboard_check(vk_up) - keyboard_check(vk_down)) * 25 * _dt, 30, 150);
        px += dcos(heading) * (small ? 20 : 62) * _dt; // small: the land has to be made in time
        py += dsin(heading) * (small ? 20 : 62) * _dt;
        // not into a mountain
        var _ground = 0;
        for (var _i = 0; _i < 5; _i++) _ground = max(_ground, land.height_at(px + dcos(heading) * _i * 22, py + dsin(heading) * _i * 22));
        pz = lerp(pz, max(film ? 66 : pz, _ground + 18), 1 - power(0.35, _dt));
        eye = [px, py, pz];
        target = [px + dcos(heading) * 100, py + dsin(heading) * 100, pz - 30];
        middle = [px + dcos(heading) * around * 0.8, py + dsin(heading) * around * 0.8, 30];
        evening = film ? 0.35 * story_ease(4, length, time) : 0;
        land.around(px, py, columns, film ? 400 : 1);
        if (floor(time) != floor(time - _dt)) // once a second: what is far behind goes
        {
            voxel_chunk_remove_far(world, px, py, (columns + 4) * 32);
            var _names = ds_map_keys_to_array(land.made);
            for (var _i = 0; _i < array_length(_names); _i++)
            {
                var _c = string_split(_names[_i], ",");
                if (point_distance(px, py, real(_c[0]) * 32 + 16, real(_c[1]) * 32 + 16) > (columns + 3) * 32) ds_map_delete(land.made, _names[_i]);
            }
        }
        ready();
    };
}

/// The castle is packed chunk by chunk, taken away, and put back from the bytes (voxel_chunk_pack, voxel_chunk_unpack)
function DemoSave(_auto, _film) : DemoShow(_auto, _film, true) constructor
{
    length = 12;
    build(total);
    voxel_world_finish(world, 60000);
    packed = [];
    bytes = 0;
    state = 0; // 0 all there, 1 going, 2 coming back
    done = 0;
    wait = 0;
    var _n = voxel_chunk_count(world), _b = buffer_create(max(16, _n * 16), buffer_fixed, 4), _order = [];
    voxel_chunk_list(world, _b, 0);
    for (var _i = 0; _i < _n; _i++)
    {
        // one after the other: inside { } GameMaker works the values out from the last to the first
        var _cx = buffer_read(_b, buffer_s32), _cy = buffer_read(_b, buffer_s32), _cz = buffer_read(_b, buffer_s32), _c = { x: _cx, y: _cy, z: _cz, data: -1 };
        buffer_read(_b, buffer_s32);
        _c.far = point_distance(0, 0, _c.x + 0.5, _c.y + 0.5) - _c.z * 0.4 + random(1.2);
        array_push(packed, _c);
    }
    buffer_delete(_b);
    array_sort(packed, function(_a, _c) { return sign(_a.far - _c.far); }); // from the middle outwards

    /// Everything as bytes, one buffer for each chunk
    static pack = function()
    {
        bytes = 0;
        for (var _i = 0; _i < array_length(packed); _i++)
        {
            var _c = packed[_i], _d = voxel_chunk_pack(world, _c.x, _c.y, _c.z);
            if (_c.data != -1) buffer_delete(_c.data);
            _c.data = _d > 0 ? voxel_data_buffer(_d, buffer_fixed, true) : -1;
            if (_c.data != -1) bytes += buffer_get_size(_c.data);
        }
    };
    static step = function()
    {
        var _dt = film ? 1 / 60 : min(delta_time / 1000000, 0.05), _n = array_length(packed);
        time += _dt;
        wait += _dt;
        if (state == 0 && (film || auto ? wait > 1.2 : keyboard_check_pressed(vk_space) || (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 100))) { pack(); state = 1; done = 0; wait = 0; }
        if (state == 1) // the outermost first
        {
            var _k = clamp(wait / 3.4, 0, 1), _to = floor(_n * (1 - power(1 - _k, 2.6))); // the castle, in the middle, goes slower
            for (; done < _to; done++) { var _c = packed[_n - 1 - done]; voxel_chunk_remove(world, _c.x, _c.y, _c.z); }
            if (wait > 3.9) { state = 2; done = 0; wait = 0; }
        }
        if (state == 2)
        {
            var _to = floor(_n * power(clamp(wait / 4.2, 0, 1), 2.2));
            for (; done < _to; done++) { var _c = packed[done]; if (_c.data != -1) voxel_chunk_unpack(world, _c.data, 0, -1); }
            if (wait > 4.5) { state = film ? 3 : 0; wait = 0; }
        }
        evening = film || auto ? 0.52 : 0.5;
        yaw = film ? lerp(-60, 10, story_ease(-1, length + 1, time)) : yaw + _dt * 5;
        far = 122;
        high = 0.32;
        target = [0, 0, 60];
        eye = [dsin(yaw) * far * cos(high), -dcos(yaw) * far * cos(high), 56 + far * 1.1 * sin(high)];
        renderer.update(eye[0], eye[1], eye[2]);
        if (film) demo_finish(world);
    };
    static draw = function()
    {
        if (film) return;
        demo_text(16, 52, "Space or a tap: save, take away, and load");
        demo_text(16, 74, string(array_length(packed)) + " chunks" + (bytes > 0 ? $", {ceil(bytes / 1024)} KB saved" : ""), #dfe8f2);
    };
    static clean_more = function() { for (var _i = 0; _i < array_length(packed); _i++) if (packed[_i].data != -1) buffer_delete(packed[_i].data); };
}
