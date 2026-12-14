/// @desc Pictures for the autotest: after the GUI is drawn
if (shot != "")
{
    show_debug_message($"VX: shot {shot} .");
    if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmvoxel_autotest_{shot}.png");
    shot = "";
}
