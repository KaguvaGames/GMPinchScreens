// The demo's pages. obj_gps_app shows one at a time.

#macro DEMO_AUTOTEST false // the build scripts turn it on for phones, which have no environment variables
#macro Autotest:DEMO_AUTOTEST true
#macro DEMO_BACK #101821
#macro DEMO_TEXT #dce6f0
#macro DEMO_SOFT #8fa3b8
#macro DEMO_HOT #ffd166
#macro DEMO_GOOD #81c995
#macro DEMO_BAD #e07a5f

function demo_text(_x, _y, _text, _color = DEMO_TEXT, _scale = 1, _align = fa_left)
{
    draw_set_halign(_align);
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_box(_x, _y, _w, _h, _color)
{
    draw_set_color(_color);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 14, 14, false);
    draw_set_color(c_white);
}

// ------------------------------------------------------------------------------------------------ the comet

/// A comet that flies through a field and bounces off its outer edges. The host plans its way ahead, and every screen draws it by the
/// shared clock: so it crosses an edge in one piece, however slow the network is.
/// A leg is [time, x, y, speed x, speed y]: straight on from there
function Comet(_send) constructor
{
    send = _send; // function(text): to all the others
    legs = [];
    star = { x: 0, y: 0 };
    stars = 0; // ("score" is one of GameMaker's own names)
    version = -1;
    ways = [];
    static r = 5;

    /// Where the middle of the comet may be: the screens, and the gaps between neighbours
    static measure = function(_field)
    {
        ways = [];
        var _n = array_length(_field.screens);
        for (var _i = 0; _i < _n; _i++)
        {
            var _a = _field.screens[_i];
            array_push(ways, [_a.x + r, _a.y + r, _a.x + _a.width - r, _a.y + _a.height - r]);
            for (var _k = _i + 1; _k < _n; _k++)
            {
                var _b = _field.screens[_k];
                if (!array_contains(_a.beside, _b.device)) continue;
                var _x1 = max(_a.x, _b.x), _x2 = min(_a.x + _a.width, _b.x + _b.width), _y1 = max(_a.y, _b.y), _y2 = min(_a.y + _a.height, _b.y + _b.height);
                if (_y2 - _y1 > 2 * r) array_push(ways, [min(_x1, _x2) - r, _y1 + r, max(_x1, _x2) + r, _y2 - r]);
                else if (_x2 - _x1 > 2 * r) array_push(ways, [_x1 + r, min(_y1, _y2) - r, _x2 - r, max(_y1, _y2) + r]);
            }
        }
    };
    static free = function(_x, _y)
    {
        for (var _i = 0; _i < array_length(ways); _i++)
        {
            var _w = ways[_i];
            if (_x >= _w[0] && _y >= _w[1] && _x <= _w[2] && _y <= _w[3]) return true;
        }
        return false;
    };
    static at = function(_time)
    {
        var _n = array_length(legs);
        if (_n == 0) return { x: -100, y: -100, vx: 0, vy: 0 };
        var _l = legs[0];
        for (var _i = 1; _i < _n && legs[_i][0] <= _time; _i++) _l = legs[_i];
        var _t = max(0, _time - _l[0]) / 1000;
        return { x: _l[1] + _l[3] * _t, y: _l[2] + _l[4] * _t, vx: _l[3], vy: _l[4] };
    };
    static tell = function(_from) { send("L" + json_stringify([_from, star.x, star.y, stars, legs])); };
    static hear = function(_text)
    {
        if (string_char_at(_text, 1) != "L") return;
        var _d = json_parse(string_delete(_text, 1, 1));
        // the old legs until the new ones begin
        while (array_length(legs) > 0 && legs[array_length(legs) - 1][0] >= _d[0]) array_pop(legs);
        for (var _i = 0; _i < array_length(_d[4]); _i++) if (_d[4][_i][0] >= _d[0] || array_length(legs) == 0) array_push(legs, _d[4][_i]);
        star = { x: _d[1], y: _d[2] };
        stars = _d[3];
    };
    static new_star = function(_field)
    {
        var _s = _field.screens[irandom(array_length(_field.screens) - 1)];
        star = { x: round(random_range(_s.x + 10, _s.x + _s.width - 10)), y: round(random_range(_s.y + 14, _s.y + _s.height - 10)) };
    };
    /// The host, every step
    static run = function(_field, _time)
    {
        if (_field.version != version)
        {
            version = _field.version;
            measure(_field);
            var _p = at(_time), _s = _field.screens[0];
            if (!free(_p.x, _p.y)) _p = { x: _s.x + _s.width / 2, y: _s.y + _s.height / 2, vx: _p.vx, vy: _p.vy };
            if (_p.vx == 0 && _p.vy == 0) { _p.vx = 70; _p.vy = 43; }
            legs = [[_time, _p.x, _p.y, _p.vx, _p.vy]];
            new_star(_field);
            plan(_time);
            tell(_time);
            return;
        }
        while (array_length(legs) > 1 && legs[1][0] <= _time) array_delete(legs, 0, 1);
        var _p = at(_time), _last = legs[array_length(legs) - 1][0];
        if (point_distance(_p.x, _p.y, star.x, star.y) < r + 5)
        {
            stars++;
            new_star(_field);
            plan(_time);
            tell(_last + 1);
        }
        else if (_last < _time + 1000 && plan(_time)) tell(_last + 1);
    };
    /// Legs for the next two seconds
    static plan = function(_time)
    {
        var _l = legs[array_length(legs) - 1], _t = _l[0], _x = _l[1], _y = _l[2], _vx = _l[3], _vy = _l[4], _new = false;
        for (var _i = 0; _i < 600 && _t < _time + 2000; _i++)
        {
            _t += 4;
            var _nx = _x + _vx * 0.004, _ny = _y + _vy * 0.004;
            if (free(_nx, _ny)) { _x = _nx; _y = _ny; continue; }
            if (!free(_nx, _y)) _vx = -_vx;
            if (!free(_x, _ny)) _vy = -_vy;
            if (_vx == _l[3] && _vy == _l[4]) { _vx = -_vx; _vy = -_vy; } // exactly into a corner
            _l = [_t, _x, _y, _vx, _vy];
            array_push(legs, _l);
            _new = true;
        }
        return _new;
    };
    /// Somebody tapped: the comet flies away from the finger
    static push = function(_x, _y, _time)
    {
        var _p = at(_time);
        if (point_distance(_x, _y, _p.x, _p.y) > 25) return;
        var _d = point_direction(_x, _y, _p.x, _p.y), _v = min(160, point_distance(0, 0, _p.vx, _p.vy) * 1.15);
        legs = [[_time, _p.x, _p.y, lengthdir_x(_v, _d), lengthdir_y(_v, _d)]];
        plan(_time);
        tell(_time);
    };
    /// In mm of the field
    static draw = function(_time)
    {
        draw_circle_color(star.x, star.y, 3 + sin(_time / 200), DEMO_HOT, #b07020, false);
        draw_circle_color(star.x, star.y, 5.5, DEMO_HOT, DEMO_HOT, true);
        for (var _i = 14; _i >= 0; _i--)
        {
            var _p = at(_time - _i * 22), _c = merge_color(#7fd6ff, DEMO_BACK, _i / 15);
            draw_circle_color(_p.x, _p.y, r * (1 - _i / 18), _c, _c, false);
        }
    };
}
/// The same stars in the sky of every screen: they come from their place in the field
function demo_sky(_field)
{
    for (var _i = 0; _i < 90; _i++)
    {
        var _x = frac(_i * 0.754877666) * max(_field.width, 100), _y = frac(_i * 0.569840291) * max(_field.height, 60), _c = merge_color(DEMO_BACK, c_white, 0.2 + frac(_i * 0.37) * 0.5);
        if (pinch_screens_at(_x, _y, _field) != undefined) draw_circle_color(_x, _y, 0.25 + frac(_i * 0.61) * 0.35, _c, _c, false);
    }
}

// ------------------------------------------------------------------------------------------------ page: the real thing

function DemoComet(_test) constructor
{
    note = "";
    note_time = 0;
    flash = undefined;
    comet = new Comet(function(_text) { if (pinch_screens_get_count() > 1) pinch_screens_send(_text, 0); });
    // the tests never call into the network around this computer, and a browser has none: there this screen plays alone
    web = os_browser != browser_not_a_browser;
    error = pinch_screens_start("gmpinchscreens demo", os_type == os_android ? "Android" : (os_type == os_ios ? "iPhone" : "Computer"), web ? PinchScreensNetwork.Game : (_test ? PinchScreensNetwork.ThisComputer : PinchScreensNetwork.Local));
    if (error != PinchScreensError.Ok) note = pinch_screens_last_error();
    static say = function(_text) { note = _text; note_time = 180; };
    pinch_screens_set_callback(function(_e)
    {
        switch (_e.type)
        {
            case PinchScreensEventType.DeviceFound: say($"{_e.text} is near"); break;
            case PinchScreensEventType.Swipe: flash = { edge: _e.edge, position: _e.position, life: 1 }; break;
            case PinchScreensEventType.Joined:
                say($"Together with {_e.text}");
                comet.version = -1; // the host tells it all again
                break;
            case PinchScreensEventType.Parted: say($"{_e.text} left"); break;
            case PinchScreensEventType.Refused:
                if (_e.reason == PinchScreensReason.Ambiguous) say("One pair at a time, please");
                else if (_e.reason != PinchScreensReason.NoPartner) say("Almost: both fingers at the same time and speed");
                break;
            case PinchScreensEventType.Message:
                if (string_char_at(_e.text, 1) == "T")
                {
                    var _d = json_parse(string_delete(_e.text, 1, 1));
                    if (pinch_screens_is_host()) comet.push(_d[0], _d[1], pinch_screens_get_time());
                }
                else comet.hear(_e.text);
                break;
        }
    });
    static step = function()
    {
        pinch_screens_update();
        note_time = max(0, note_time - 1);
        if (flash != undefined) { flash.life -= 0.03; if (flash.life <= 0) flash = undefined; }
        if (error != PinchScreensError.Ok) return;
        var _f = pinch_screens_field(), _time = pinch_screens_get_time();
        if (pinch_screens_is_host()) comet.run(_f, _time);
        if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) >= 60)
        {
            var _p = pinch_screens_to_field(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0));
            if (pinch_screens_is_host()) comet.push(_p.x, _p.y, _time);
            else pinch_screens_send($"T[{_p.x},{_p.y}]", _f.host);
        }
    };
    static draw = function()
    {
        var _f = pinch_screens_field(), _w = display_get_gui_width();
        if (error == PinchScreensError.Ok)
        {
            pinch_screens_draw_begin();
            demo_sky(_f);
            comet.draw(pinch_screens_get_time());
            pinch_screens_draw_end();
        }
        if (flash != undefined)
        {
            var _x = flash.edge == PinchScreensEdge.Left ? 0 : (flash.edge == PinchScreensEdge.Right ? _w : flash.position), _y = flash.edge == PinchScreensEdge.Top ? 0 : (flash.edge == PinchScreensEdge.Bottom ? 720 : flash.position);
            draw_set_alpha(flash.life);
            draw_circle_color(_x, _y, 40 + (1 - flash.life) * 160, DEMO_HOT, DEMO_HOT, true);
            draw_set_alpha(1);
        }
        demo_text(_w / 2, 70, note_time > 0 || error != PinchScreensError.Ok ? note : (array_length(_f.screens) < 2 ? (web ? "In a browser your game's own connection finds the others. This one plays alone" : "Lay two phones side by side. A finger on each: swipe both to the edge between them") : $"{comet.stars} stars. Tap beside the comet to push it"),
            DEMO_SOFT, 1.3, fa_center);
        demo_text(_w / 2, 680, $"{array_length(_f.screens)} of {array_length(pinch_screens_get_devices()) + 1} screens here", DEMO_SOFT, 1.2, fa_center);
    };
    static clean = function()
    {
        pinch_screens_clear_callback();
        pinch_screens_stop();
    };
}

// ------------------------------------------------------------------------------------------------ page: made-up phones

/// Without any other phone: four made-up ones on a table, pinched together one after the other. What you see is the whole field
function DemoTable() constructor
{
    comet = new Comet(function(_text) { });
    frames = 0;
    turn = 0;
    pinch_screens_test_start(4, 1400, 650, 10);
    pinch_screens_test_screen(2, 2000, 1500, 10);
    pinch_screens_test_advance(1500);
    static clean = function() { pinch_screens_stop(); };
    static swipe = function(_i, _edge, _part)
    {
        var _w = _i == 2 ? 2000 : 1400, _h = _i == 2 ? 1500 : 650, _x = _w * _part, _y = _h * _part;
        switch (_edge)
        {
            case PinchScreensEdge.Right: pinch_screens_test_swipe(_i, _w - 400, _y, _w - 10, _y, 180, 0); break;
            case PinchScreensEdge.Left: pinch_screens_test_swipe(_i, 400, _y, 10, _y, 180, 0); break;
            case PinchScreensEdge.Top: pinch_screens_test_swipe(_i, _x, 400, _x, 10, 180, 0); break;
            case PinchScreensEdge.Bottom: pinch_screens_test_swipe(_i, _x, _h - 400, _x, _h - 10, 180, 0); break;
        }
    };
    static step = function()
    {
        if (frames mod 60 == 20)
        {
            switch (turn++ mod 7)
            {
                case 0: swipe(0, PinchScreensEdge.Right, 0.5); swipe(1, PinchScreensEdge.Left, 0.4); break;
                case 1: swipe(1, PinchScreensEdge.Bottom, 0.5); swipe(2, PinchScreensEdge.Top, 0.5); break;
                case 2: swipe(0, PinchScreensEdge.Bottom, 0.3); swipe(3, PinchScreensEdge.Left, 0.5); break; // a phone that lies turned
                case 3: swipe(2, PinchScreensEdge.Right, 0.3); swipe(4, PinchScreensEdge.Bottom, 0.5); break;
                case 6: for (var _i = 1; _i < 5; _i++) pinch_screens_test_do(_i, 0); break;
            }
        }
        frames++;
        pinch_screens_test_advance(17);
        comet.run(pinch_screens_get_field(), pinch_screens_get_time());
    };
    static draw = function()
    {
        var _f = pinch_screens_get_field(), _w = display_get_gui_width(), _scale = min((_w - 60) / _f.width, 560 / _f.height, 4);
        matrix_set(matrix_world, matrix_build(_w / 2 - _f.width * _scale / 2, 390 - _f.height * _scale / 2, 0, 0, 0, 0, _scale, _scale, 1));
        for (var _i = 0; _i < array_length(_f.screens); _i++)
        {
            var _s = _f.screens[_i];
            draw_set_color(#2a3644);
            draw_rectangle(_s.x - 3, _s.y - 3, _s.x + _s.width + 3, _s.y + _s.height + 3, false);
            draw_set_color(_s.is_host ? #16324a : #141f2b);
            draw_rectangle(_s.x, _s.y, _s.x + _s.width, _s.y + _s.height, false);
            draw_set_color(c_white);
        }
        demo_sky(_f);
        for (var _i = 0; _i < array_length(_f.screens); _i++)
        {
            var _s = _f.screens[_i], _c = pinch_screens_to_field(50, 40, _s, 10);
            draw_text_transformed_color(_c.x, _c.y, $"{_s.name}{_s.is_host ? " (host)" : ""}", 0.45, 0.45, _s.angle, DEMO_SOFT, DEMO_SOFT, DEMO_SOFT, DEMO_SOFT, 1);
        }
        comet.draw(pinch_screens_get_time());
        matrix_set(matrix_world, matrix_build_identity());
        demo_text(_w / 2, 70, $"Four made-up phones and a tablet: {array_length(_f.screens)} make a field of {round(_f.width)} x {round(_f.height)} mm. {comet.stars} stars", DEMO_SOFT, 1.3, fa_center);
    };
}

// ------------------------------------------------------------------------------------------------ page: how large is this screen

/// Nothing fits together when a millimetre is wrong: compare with a bank card, 85.6 mm wide everywhere in the world
function DemoSize() constructor
{
    own = 0;
    static clean = function() { };
    static step = function()
    {
        pinch_screens_update();
        if (!mouse_check_button_pressed(mb_left)) return;
        var _x = device_mouse_x_to_gui(0), _w = display_get_gui_width();
        if (device_mouse_y_to_gui(0) < 600) return;
        var _v = pinch_screens_get_screen().pixels_per_mm;
        own = _x < _w / 3 ? _v * 0.99 : (_x > _w * 2 / 3 ? _v * 1.01 : 0);
        pinch_screens_set_pixels_per_mm(own);
    };
    static draw = function()
    {
        var _i = pinch_screens_get_screen(), _w = display_get_gui_width(), _cw = 85.6 * _i.pixels_per_mm, _ch = 53.98 * _i.pixels_per_mm;
        demo_text(_w / 2, 80, $"{string_format(_i.width / _i.pixels_per_mm, 0, 1)} x {string_format(_i.height / _i.pixels_per_mm, 0, 1)} mm, from: {_i.source}{_i.exact ? "" : " (not sure)"}", DEMO_TEXT, 1.5, fa_center);
        demo_text(_w / 2, 115, "Hold a bank card against the glass: it must be as large as this one", DEMO_SOFT, 1.2, fa_center);
        draw_roundrect_color_ext(_w / 2 - _cw / 2, 370 - _ch / 2, _w / 2 + _cw / 2, 370 + _ch / 2, 3.5 * _i.pixels_per_mm, 3.5 * _i.pixels_per_mm, #2f6f8f, #1d3f55, false);
        for (var _k = 0; _k < 3; _k++)
        {
            demo_box(_k * _w / 3 + 6, 610, _w / 3 - 12, 70, #26313d);
            demo_text((_k + 0.5) * _w / 3, 632, ["Smaller", "The system's", "Larger"][_k], c_white, 1.5, fa_center);
        }
    };
}
