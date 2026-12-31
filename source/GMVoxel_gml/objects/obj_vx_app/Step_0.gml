/// @desc Pages and the autotest
if (!voxel_is_ready()) exit; // a browser that loads the WebAssembly part late
if (!autotest)
{
    for (var _i = 0; _i < array_length(names); _i++) if (keyboard_check_pressed(vk_f1 + _i)) open_page(_i);
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 44) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / array_length(names)), 0, array_length(names) - 1));
}
else
{
    frames++;
    if (turn < 0 && frames < 30) exit; // let the window appear
    var _over = turn < 0 || (page == 1 && global.vt_state.done && frames > 5) || (page == 2 && bench.done);
    if (page == 0)
    {
        // one picture after the other, when everything around is made
        if (frames == 1) demo_place(scene, shots);
        scene.land.around(scene.player.x, scene.player.y, scene.radius, 200);
        if (frames == 3) voxel_world_finish(scene.world, 60000);
        var _when = shots == 5 ? 150 : 12; // once a while longer, for the frames per second
        if (frames == _when) shot = $"world{shots + 1}";
        if (frames == _when + 2) { shots++; frames = 0; _over = shots >= 7; }
    }
    if (page == 3) // the castle half built, finished, at dusk and at night
    {
        if (frames == 1) scene.time = [4, 9, 17.5, 28][shots];
        if (frames == 2) voxel_world_finish(scene.world, 60000);
        if (frames == 12) shot = $"castle{shots + 1}";
        if (frames == 14) { shots++; frames = 0; _over = shots >= 4; }
    }
    if (page == 4 && shots >= 4) _over = scene.measure(); // what a frame costs
    else if (page == 4) // things fall, all is there, dusk, night
    {
        if (frames == 1) shot_time = [3.6, 7.5, 15, 22][shots];
        if (frames == 1) scene.time = shot_time - 0.2;
        if (frames == 6) voxel_world_finish(scene.world, 60000);
        if (frames == 16) shot = $"harbour{shots + 1}";
        if (frames == 18) { shots++; frames = 0; }
    }
    if (page >= 5) // the pages of scr_vx_story play by themselves
    {
        if (frames == 1) scene.time = [8.5, 5.8, 0, 0][page - 5];
        if (frames == 2 || frames == 80) voxel_world_finish(scene.world, 60000);
        if (frames == 90) shot = ["dig", "hall", "far", "save"][page - 5];
        if (frames == 92) _over = true;
    }
    if (_over)
    {
        shots = 0;
        if (page == 4) harbour_cost = scene.cost.lines;
        if (page == 1 || page == 2)
        {
            if (!hold) { hold = true; shot = page == 1 ? "tests" : "benchmark"; exit; } // one more frame for the picture
            hold = false;
        }
        turn++;
        frames = 0;
        if (turn < array_length(order)) open_page(order[turn]);
        else
        {
            var _t = global.vt_state, _text = $"{voxel_get_version()} on os {os_type}, browser {os_browser}\n", _result = _t.failed == 0 ? "PASS" : "FAIL";
            for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
            for (var _i = 0; _i < array_length(bench.lines); _i++) _text += "BENCH " + bench.lines[_i] + "\n";
            for (var _i = 0; _i < array_length(harbour_cost); _i++) _text += "COST " + harbour_cost[_i] + "\n";
            _text += $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
            show_debug_message($"VX: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
            autotest = false;
            if (os_browser == browser_not_a_browser)
            {
                var _f = file_text_open_write("gmvoxel_autotest_log.txt");
                file_text_write_string(_f, _text);
                file_text_close(_f);
                game_end();
            }
            exit;
        }
    }
}
if (filming && (film_name == "" || film_frames >= films[$ film_name][1] * 60)) { next_film(); if (scene == undefined || film_frames > 0) exit; }
if (scene != undefined) scene.step();
if (filming) film_frames++;
else if (show && ++film_frames > 60 * (page == 4 ? 21 : 15)) game_end();
if (page == 1) vt_step();
if (page == 2 && !bench.done) bench.step();
