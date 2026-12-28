/// @desc Pictures for the autotest: after the GUI is drawn
if (show && film_frames mod (environment_get_variable("GMVOXEL_SHOW") == "quick" ? 90 : 2) == 0 && film_frames > 0) surface_save(application_surface, "show/" + string_replace_all(string_format(film_frames div 2, 4, 0), " ", "0") + ".png");
if (shot != "")
{
    show_debug_message($"VX: shot {shot} .");
    if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmvoxel_autotest_{shot}.png");
    shot = "";
}
