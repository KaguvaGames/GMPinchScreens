draw_clear(DEMO_BACK);
if (scene != undefined) { if (global.gps_film != undefined && page == 1) gps_film_frame(); else if (page >= 4) scene.show(); else scene.draw(); }
if (film != "" || global.gps_film != undefined) exit;
var _w = display_get_gui_width() / array_length(names);
for (var _i = 0; _i < array_length(names) && !DEMO_HAND; _i++) // by hand: no tabs, a touch up there must not leave the page
{
    demo_box(_i * _w + 3, 4, _w - 6, 50, _i == page ? #2f6f8f : #26313d);
    demo_text((_i + 0.5) * _w, 15, names[_i], c_white, 1.6, fa_center);
}
if (page == 3)
{
    var _t = global.gt_state, _n = array_length(_t.lines), _from = max(0, _n - 26);
    demo_text(24, 70, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? DEMO_GOOD : DEMO_BAD, 1.6);
    for (var _i = _from; _i < _n; _i++) demo_text(24, 110 + (_i - _from) * 22, _t.lines[_i]);
}
