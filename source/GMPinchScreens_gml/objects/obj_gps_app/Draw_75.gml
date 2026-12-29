/// @desc Pictures for the autotest: after the GUI is drawn
if (shot != "")
{
    show_debug_message($"GPS: shot {shot} .");
    if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmpinchscreens_autotest_{shot}.png");
    shot = "";
}
if (film != "")
{
    if (film == "1" || film_frame mod 50 == 25) screen_save($"show/{string_replace_all(string_format(film_frame, 4, 0), " ", "0")}.png");
    if (++film_frame >= 900) game_end();
}
