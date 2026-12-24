// The demo's pages. obj_gps_app shows one at a time.

#macro DEMO_AUTOTEST false // the build scripts turn it on for phones, which have no environment variables
#macro Autotest:DEMO_AUTOTEST true
#macro DEMO_HAND false // by hand on two real devices (the build scripts turn it on): the Comet page logs, pings and gives a result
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
    // by hand (DEMO_HAND): every event in the log, a ping every 2 s, and a result: together 20 s with 5 pings heard from the other
    hand = DEMO_HAND && !_test;
    if (hand) pinch_screens_set_window(2000); // two people never swipe within the default 0.4 s of each other
    hand_since = current_time;
    hand_joined = -1;
    hand_pings = 0;
    hand_sent = 0;
    hand_result = "";
    hand_found = "";
    hand_found_at = -1;
    hand_swipes = 0;
    // every finger as the game sees it (not the extension): its trail on the screen, and on lift what it was and why it was no swipe
    hand_fingers = array_create(5, undefined);
    hand_trails = [];      // [points, lifted at] to draw for a moment
    hand_lift = undefined; // the last lift, waiting a moment for the extension's Swipe
    hand_msg = "";
    hand_msg_good = true;
    hand_msg_at = -10000;
    hand_swiped_at = -10000;
    hand_pressed = -1;
    hand_pressed_at = -10000;
    static hand_button = function(_b, _w) { return _b == 0 ? [40, 170, 360, 440] : [_w - 360, 170, _w - 40, 440]; }; // left, top, right, bottom
    static hand_edge = function(_edge) { return _edge == 0 ? "right" : (_edge == 1 ? "top" : (_edge == 2 ? "left" : "bottom")); };
    static hand_reason = function(_r)
    {
        switch (_r)
        {
            case PinchScreensReason.NoPartner: return "no swipe of the other phone at that moment (NoPartner)";
            case PinchScreensReason.NotAlike: return "the two swipes don't match in time, speed or place (NotAlike)";
            case PinchScreensReason.Ambiguous: return "more than one phone could fit (Ambiguous)";
            case PinchScreensReason.NoAnswer: return "the other phone didn't answer in time (NoAnswer)";
        }
        return $"reason {_r}";
    };
    static hand_log = function(_text) { if (hand) show_debug_message($"GPS: {round((current_time - hand_since) / 1000)} s: {_text}"); };
    hand_log($"by hand, {os_type == os_ios ? "iPhone" : (os_type == os_android ? "Android" : "a computer")}, start: {error == PinchScreensError.Ok ? "ok" : pinch_screens_last_error()}");
    static say = function(_text) { note = _text; note_time = 180; hand_log(_text); };
    pinch_screens_set_callback(function(_e)
    {
        switch (_e.type)
        {
            case PinchScreensEventType.DeviceFound:
                hand_found = _e.text;
                if (hand_found_at < 0) hand_found_at = current_time; // the 6 minutes start here
                say($"{_e.text} is near");
                break;
            case PinchScreensEventType.DeviceLost: hand_log($"{_e.text} lost"); break;
            case PinchScreensEventType.Swipe:
                flash = { edge: _e.edge, position: _e.position, life: 1 };
                hand_swipes++;
                hand_swiped_at = current_time;
                if (current_time - hand_pressed_at > 300) hand_tell("Swipe seen: waiting for the other phone...", true);
                hand_log($"swipe {hand_swipes} off the {hand_edge(_e.edge)} edge at {round(_e.position)} px, shared clock {pinch_screens_get_time()} ms");
                break;
            case PinchScreensEventType.Joined:
                say($"Together with {_e.text}");
                hand_joined = current_time;
                hand_pings = 0;
                hand_log($"host {pinch_screens_is_host() ? "this one" : "the other"}");
                comet.version = -1; // the host tells it all again
                break;
            case PinchScreensEventType.Parted: hand_joined = -1; say($"{_e.text} left"); break;
            case PinchScreensEventType.Refused:
                if (_e.reason == PinchScreensReason.Ambiguous) say("One pair at a time, please");
                else if (_e.reason != PinchScreensReason.NoPartner) say("Almost: both fingers at the same time and speed");
                hand_tell(_e.reason == PinchScreensReason.NoPartner ? "Nothing from the other phone at that moment: tap both arrows within 2 s" : (_e.reason == PinchScreensReason.NotAlike ? "The two swipes were too different: same moment, same speed, toward each other" : (_e.reason == PinchScreensReason.NoAnswer ? "The other phone didn't answer: try again" : "Try again, one pair of phones at a time")), false);
                hand_log($"pinch compared and refused: {hand_reason(_e.reason)}{is_string(_e.text) && _e.text != "" ? ", " + _e.text : ""}");
                break;
            case PinchScreensEventType.Message:
                if (string_char_at(_e.text, 1) == "P") { hand_pings++; break; }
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
        if (hand) hand_touches();
        // the easy join: an arrow button for the edge that touches the other phone, pressed on both (released: no finger is down then)
        if (hand && hand_found != "" && hand_joined < 0 && hand_result == "" && mouse_check_button_released(mb_left))
        {
            var _bw = display_get_gui_width(), _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
            for (var _b = 0; _b < 2; _b++)
            {
                var _r = hand_button(_b, _bw);
                if (_mx < _r[0] || _mx > _r[2] || _my < _r[1] || _my > _r[3]) continue;
                var _edge = _b == 0 ? PinchScreensEdge.Left : PinchScreensEdge.Right;
                hand_pressed = _b;
                hand_lift = undefined; // the tap on the button is no failed swipe
                hand_pressed_at = current_time;
                hand_log($"button {_b == 0 ? "left" : "right"} pressed: {pinch_screens_join_side(_edge)}");
                hand_tell(_b == 0 ? "<- pressed: now -> on the other phone, at once" : "-> pressed: now <- on the other phone, at once", true);
            }
        }
        if (hand && hand_result == "")
        {
            if (pinch_screens_get_count() > 1 && current_time - hand_sent > 2000) { hand_sent = current_time; pinch_screens_send("P", 0); }
            var _hf = pinch_screens_field();
            if (hand_joined >= 0 && !variable_struct_exists(self, "hand_told") && is_array(_hf.screens) && array_length(_hf.screens) > 1 && is_numeric(_hf.width))
            {
                hand_told = true;
                hand_log($"field {round(_hf.width)} x {round(_hf.height)} mm, {array_length(_hf.screens)} screens");
            }
            if (hand_joined >= 0 && current_time - hand_joined > 20000 && hand_pings >= 5) hand_end("PASS", $"together {round((current_time - hand_joined) / 1000)} s, {hand_pings} pings heard");
            else if ((hand_found_at >= 0 && current_time - hand_found_at > 360000) || current_time - hand_since > 600000) hand_end("FAIL", hand_joined >= 0 ? $"together, but only {hand_pings} pings heard" : (hand_found != "" ? $"found {hand_found}, never joined ({hand_swipes} swipes seen here)" : "never found the other device"));
        }
        if (error != PinchScreensError.Ok) return;
        var _f = pinch_screens_field(), _time = pinch_screens_get_time();
        if (pinch_screens_is_host()) comet.run(_f, _time);
        if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) >= 60 && (!hand || hand_joined >= 0))
        {
            var _p = pinch_screens_to_field(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0));
            if (pinch_screens_is_host()) comet.push(_p.x, _p.y, _time);
            else pinch_screens_send($"T[{_p.x},{_p.y}]", _f.host);
        }
    };
    static hand_tell = function(_text, _good) { hand_msg = _text; hand_msg_good = _good; hand_msg_at = current_time; };
    // the fingers, read straight from GameMaker: device 0 to 4 in GUI pixels
    static hand_touches = function()
    {
        var _ppm = max(0.1, pinch_screens_get_screen().pixels_per_mm), _gw = display_get_gui_width(), _gh = display_get_gui_height(), _others = 0;
        for (var _i = 0; _i < 5; _i++) if (device_mouse_check_button(_i, mb_left)) _others++;
        for (var _i = 0; _i < 5; _i++)
        {
            var _down = device_mouse_check_button(_i, mb_left), _x = device_mouse_x_to_gui(_i), _y = device_mouse_y_to_gui(_i), _f = hand_fingers[_i];
            if (_down)
            {
                if (_f == undefined) { _f = { pts: [], moved: current_time, crowd: 1 }; hand_fingers[_i] = _f; }
                var _n = array_length(_f.pts);
                if (_n == 0 || abs(_x - _f.pts[_n - 1][0]) + abs(_y - _f.pts[_n - 1][1]) > 0.5) { array_push(_f.pts, [_x, _y, current_time]); _f.moved = current_time; }
                _f.crowd = max(_f.crowd, _others);
                continue;
            }
            if (_f == undefined) continue;
            hand_fingers[_i] = undefined;
            var _p = _f.pts, _n = array_length(_p);
            if (_n < 1) continue;
            array_push(hand_trails, [_p, current_time]);
            // the straight piece at the end, as the extension measures it (gps_node.cpp lift), roughly
            var _e = _p[_n - 1], _b = _p[0];
            for (var _k = _n - 1; _k > 0; _k--) if (_e[2] - _p[_k - 1][2] > 600) { _b = _p[_k]; break; }
            var _dx = (_e[0] - _b[0]) / _ppm, _dy = (_e[1] - _b[1]) / _ppm, _flat = abs(_dx) > abs(_dy), _len = _flat ? abs(_dx) : abs(_dy), _side = _flat ? abs(_dy) : abs(_dx);
            var _ms = max(1, _e[2] - _b[2]), _speed = _len / _ms * 1000, _rest = current_time - _f.moved;
            var _edge = _flat ? (_dx > 0 ? "right" : "left") : (_dy > 0 ? "bottom" : "top");
            var _to_edge = (_flat ? (_dx > 0 ? _gw - _e[0] : _e[0]) : (_dy > 0 ? _gh - _e[1] : _e[1])) / _ppm;
            var _size = (_flat ? _gw : _gh) / _ppm;
            var _why = _f.crowd > 1 ? "another finger was on this screen too: only one finger per phone"
                : (_n < 2 || _len < 8 ? $"slide your finger from the middle all the way off this edge (you moved {round(_len)} mm)"
                : (_rest > 100 && _to_edge > 5 ? "the finger stopped before it left: keep moving off the edge"
                : (_to_edge > min(25, _size * 0.4) ? $"keep going: slide all the way off the edge (you stopped {round(max(0, _to_edge))} mm before it)"
                : (_side > _len * 0.6 ? "not straight: swipe straight toward the other phone"
                : (_speed < 40 ? "too slow: a quick swipe" : "")))));
            hand_log($"finger {_i}: {round(_len)} mm toward the {_edge} edge in {_ms} ms ({round(_speed)} mm/s), {round(_side)} mm sideways, ended {round(max(0, _to_edge))} mm from it, still {_rest} ms before lifting, {_f.crowd} fingers on the screen, {_n} points; {_why == "" ? "looks like a swipe" : "no swipe: " + _why}");
            hand_lift = { at: current_time, why: _why };
        }
        // no Swipe from the extension within 0.4 s: say why
        if (hand_lift != undefined && hand_swiped_at >= hand_lift.at - 100) hand_lift = undefined; // the extension took it (its event may come first)
        else if (hand_lift != undefined && current_time - hand_lift.at > 400)
        {
            if (hand_lift.why != "") hand_tell(string_upper(string_char_at(hand_lift.why, 1)) + string_delete(hand_lift.why, 1, 1), false);
            else { hand_tell("The game didn't take that as a swipe: try a quick straight swipe off the edge", false); hand_log("the extension took no swipe, though the game's own check found one"); }
            hand_lift = undefined;
        }
    };
    static hand_end = function(_result, _why)
    {
        hand_result = _result;
        hand_log($"{_why}");
        show_debug_message($"GPS: by hand RESULT={_result}");
        var _fl = file_text_open_write("gmpinchscreens_hand_log.txt");
        file_text_write_string(_fl, $"by hand: {_why}\nRESULT={_result}\n");
        file_text_close(_fl);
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
        if (hand)
        {
            var _big = hand_result == "PASS" ? "It works: one playfield. Thank you!" : (hand_result == "FAIL" ? "Time is up" : (hand_joined >= 0 ? $"Together! Keep them side by side ({max(0, 20 - (current_time - hand_joined) div 1000)} s), tap to push the comet"
                     : (hand_found != "" ? "Left phone: tap ->   Right phone: tap <-   (both within 2 s)" : "Looking for the other phone on this Wi-Fi...")));
            demo_box(40, 540, _w - 80, 120, hand_joined >= 0 || hand_result == "PASS" ? #2e6b4a : #18324a);
            var _sc = min(1.8, (_w - 120) / max(1, string_width(_big))); // one line, as big as fits
            demo_text(_w / 2, 600 - string_height(_big) * _sc / 2, _big, c_white, _sc, fa_center);
            if (hand_found != "" && hand_joined < 0 && hand_result == "")
            {
                // two big arrow buttons: the one toward the other phone
                for (var _b = 0; _b < 2; _b++)
                {
                    var _r = hand_button(_b, _w), _lit = hand_pressed == _b && current_time - hand_pressed_at < 2000;
                    demo_box(_r[0], _r[1], _r[2] - _r[0], _r[3] - _r[1], _lit ? #2e8b57 : #2f6f8f);
                    var _cx = (_r[0] + _r[2]) / 2, _cy = (_r[1] + _r[3]) / 2, _d = _b == 0 ? -1 : 1;
                    draw_set_color(c_white);
                    draw_triangle(_cx + _d * 110, _cy, _cx + _d * 10, _cy - 80, _cx + _d * 10, _cy + 80, false);
                    draw_rectangle(min(_cx + _d * 10, _cx - _d * 100), _cy - 30, max(_cx + _d * 10, _cx - _d * 100), _cy + 30, false);
                }
                demo_text(_w / 2, 300, "tap the arrow that points to the other phone", DEMO_HOT, 1.6, fa_center);
                demo_text(_w / 2, 345, "(or slide a finger off the touching edge)", DEMO_SOFT, 1.2, fa_center);
            }
            // where the fingers went: a trail that fades in 1.5 s
            for (var _i = array_length(hand_trails) - 1; _i >= 0; _i--) if (current_time - hand_trails[_i][1] > 1500) array_delete(hand_trails, _i, 1);
            var _all = [];
            for (var _i = 0; _i < array_length(hand_trails); _i++) array_push(_all, [hand_trails[_i][0], 1 - (current_time - hand_trails[_i][1]) / 1500]);
            for (var _i = 0; _i < 5; _i++) if (hand_fingers[_i] != undefined) array_push(_all, [hand_fingers[_i].pts, 1]);
            for (var _i = 0; _i < array_length(_all); _i++)
            {
                var _pts = _all[_i][0];
                draw_set_alpha(_all[_i][1]);
                draw_set_color(c_white);
                for (var _k = 1; _k < array_length(_pts); _k++) draw_line_width(_pts[_k - 1][0], _pts[_k - 1][1], _pts[_k][0], _pts[_k][1], 18);
                if (array_length(_pts) > 0) draw_circle(_pts[array_length(_pts) - 1][0], _pts[array_length(_pts) - 1][1], 22, false);
            }
            draw_set_alpha(1);
            draw_set_color(c_white);
            if (current_time - hand_msg_at < 4000 && hand_result == "")
            {
                demo_box(40, 455, _w - 80, 70, hand_msg_good ? #2e6b4a : #6b3a2e);
                var _ms2 = min(1.6, (_w - 120) / max(1, string_width(hand_msg)));
                demo_text(_w / 2, 490 - string_height(hand_msg) * _ms2 / 2, hand_msg, c_white, _ms2, fa_center);
            }
        }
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
