/// The demo's controller: shows one page at a time, and runs the autotest
names = ["Comet", "Made-up phones", "Screen size", "Tests"];
page = -1;
scene = undefined;
draw_set_font(-1);
draw_set_circle_precision(48);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(960, 540);

// Unattended run: GMPINCHSCREENS_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every page,
// then the log file, and the game ends
autotest = DEMO_AUTOTEST || gt_wants("autotest");
two = os_browser == browser_not_a_browser && gt_role() != ""; // this window and another one test each other: see TESTING.md
order = [3, 0, 1, 2];
turn = -1;
frames = 0;
shot = "";
// The film of the made-up phones: GMPINCHSCREENS_FILM=1, or quick for a few pictures of it
film = "";
if (os_browser == browser_not_a_browser && !autotest && !two) film = environment_get_variable("GMPINCHSCREENS_FILM");
if (film != "") window_set_size(1280, 720);
film_frame = 0;
table_from = 0;
if (autotest) table_from = 21; // its picture: the whale in the air

/// GUI pixels stay square: 720 high, and as wide as the window's shape wants
fit = function()
{
    var _w = window_get_width(), _h = window_get_height();
    if (_w <= 0 || _h <= 0) return;
    var _gui = round(720 * _w / _h);
    if (display_get_gui_width() != _gui || display_get_gui_height() != 720) display_set_gui_size(_gui, 720);
};
open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    switch (_page)
    {
        case 0: scene = new DemoComet(autotest || two); break;
        case 1: scene = new DemoTable(table_from, film != ""); break;
        case 2: scene = new DemoSize(); break;
        case 3: gt_start(two); break;
    }
};
write_log = function(_text)
{
    if (os_browser != browser_not_a_browser) return;
    var _f = file_text_open_write($"gmpinchscreens_autotest_log{two ? string_lower(gt_role()) : ""}.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
};
fit();
if (autotest || two)
{
    exception_unhandled_handler(function(_e)
    {
        show_debug_message($"GPS: exception {_e.longMessage}");
        var _text = "";
        if (variable_global_exists("gt_state")) for (var _i = 0; _i < array_length(global.gt_state.lines); _i++) _text += global.gt_state.lines[_i] + "\n";
        write_log($"{_text}{_e.longMessage}\nRESULT=FAIL\n");
        return 1;
    });
}
else if (film != "") open_page(1);
else open_page(0);
