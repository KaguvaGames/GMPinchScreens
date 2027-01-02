fit();
if (film != "") { scene.step(1 / 30); exit; }
if ((autotest || two) && turn < 0) // let the window appear
{
    if (++frames > 30)
    {
        turn = 0;
        frames = 0;
        open_page(order[0]);
    }
    exit;
}
if (page == 3) gt_step();
else if (scene != undefined && (global.gps_film == undefined || page != 1)) scene.step();

if (!autotest && !two)
{
    if (!DEMO_HAND && mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 60)
        open_page(clamp(device_mouse_x_to_gui(0) div (display_get_gui_width() / array_length(names)), 0, array_length(names) - 1));
    exit;
}

// the autotest: each page for a while, and a picture of it
if (page == 3 && !global.gt_state.done) exit;
frames++;
if (frames == 2 && page >= 4) gt_page(scene, names[page]);
if (frames == 150) shot = ["comet", "table", "size", "tests", "train", "dragon", "hockey"][page];
if (frames < 153 + (os_browser == browser_not_a_browser ? 0 : 90)) exit; // in a browser the picture is taken from outside, a little later
frames = 0;
if (!two && ++turn < array_length(order))
{
    open_page(order[turn]);
    exit;
}
var _t = global.gt_state, _text = $"GMPinchScreens {pinch_screens_get_version()}, on os {os_type}, browser {os_browser}\n", _result = _t.failed == 0 && _t.passed > (two ? 20 : 200) ? "PASS" : "FAIL";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
write_log(_text + $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n");
show_debug_message($"GPS: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
autotest = false; // the last page stays: "Comet" would search the real network now
two = false;
if (os_browser == browser_not_a_browser) game_end();
