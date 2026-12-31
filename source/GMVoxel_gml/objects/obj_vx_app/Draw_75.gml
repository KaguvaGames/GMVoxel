/// @desc Pictures for the autotest: after the GUI is drawn
if (filming && film_name != "" && film_frames > 0)
{
    var _file = $"show/{film_name}_{string_replace_all(string_format(film_frames, 4, 0), " ", "0")}";
    if (film_quick) { if (film_frames mod 30 == 1) surface_save(application_surface, _file + ".png"); }
    else
    {
        var _raw = buffer_create(1920 * 1080 * 4, buffer_fixed, 1);
        buffer_get_surface(_raw, application_surface, 0);
        buffer_save(_raw, _file + ".raw");
        buffer_delete(_raw);
    }
}
else if (show && film_frames mod (environment_get_variable("GMVOXEL_SHOW") == "quick" ? 90 : 2) == 0 && film_frames > 0) surface_save(application_surface, "show/" + string_replace_all(string_format(film_frames div 2, 4, 0), " ", "0") + ".png");
if (shot != "")
{
    show_debug_message($"VX: shot {shot} .");
    if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmvoxel_autotest_{shot}.png");
    shot = "";
}
