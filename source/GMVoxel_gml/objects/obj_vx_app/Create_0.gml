/// The demo's controller: shows one page at a time, and runs the autotest
names = ["F1 World", "F2 Tests", "F3 Benchmark", "F4 Castle", "F5 Harbour", "F6 Dig", "F7 Light", "F8 Far", "F9 Save"];
page = -1;
film_frames = 0;
show = os_browser == browser_not_a_browser && environment_get_variable("GMVOXEL_SHOW") != ""; // a film as pictures in the folder show: 1 = the castle, harbour = the harbour
// GMVOXEL_FILM=castle+dig: these pages play by themselves, 60 raw pictures (1920x1080, four bytes a pixel) for each second in the folder show; -q after a name: every 30th as PNG
films = { castle: [3, 15], harbour: [4, 21], dig: [5, 14], hall: [6, 12], far: [7, 12], save: [8, 12] };
film_list = os_browser == browser_not_a_browser && environment_get_variable("GMVOXEL_FILM") != "" ? string_split(environment_get_variable("GMVOXEL_FILM"), "+") : [];
filming = array_length(film_list) > 0;
film_name = "";
film_quick = false;
show = show || filming;
scene = undefined;
bench = undefined;
draw_set_font(-1);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);
surface_resize(application_surface, show ? 1920 : DEMO_W, show ? 1080 : DEMO_H);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    if (_page == 0) scene = new DemoWorld(autotest);
    else if (_page == 3) scene = new DemoShow(autotest, show);
    else if (_page == 4) scene = new DemoHarbour(autotest, show);
    else if (_page >= 5) { var _make = [DemoDig, DemoHall, DemoFar, DemoSave][_page - 5]; scene = new _make(autotest, show); }
    else if (_page == 1) { if (!variable_global_exists("vt_state") || global.vt_state.done) vt_start(); }
    else if (bench == undefined || bench.done) bench = new VoxelBench();
};

// Unattended run: GMVOXEL_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, pictures of the world, the
// benchmark, then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMVOXEL_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = [1, 0, 3, 4, 5, 6, 7, 8, 2];
next_film = function()
{
    if (array_length(film_list) == 0) { game_end(); return; }
    film_name = array_shift(film_list);
    film_quick = string_ends_with(film_name, "-q");
    film_name = string_replace(film_name, "-q", "");
    film_frames = 0;
    open_page(films[$ film_name][0]);
};
turn = -1;
shots = 0;
harbour_cost = [];
shot = "";
hold = false;
frames = 0;
if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"VX: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmvoxel_autotest_log.txt");
        if (variable_global_exists("vt_state")) for (var _i = 0; _i < array_length(global.vt_state.lines); _i++) file_text_write_string(_f, global.vt_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
else if (!filming) open_page(show && environment_get_variable("GMVOXEL_SHOW") == "harbour" ? 4 : 3);
