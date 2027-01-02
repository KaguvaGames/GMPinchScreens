// The autotest. Made-up devices with made-up fingers, a made-up network and a clock of their own: the same on every platform.
// The last parts use the real engine, but only on this computer: nothing is called into the network around it.

// the made-up screens: 100 x 60 mm
#macro GT_W 1000
#macro GT_H 600
#macro GT_PPM 10
#macro GT_GAP 8 // both bezels

function gt_start(_two = false)
{
    global.gt_state = { passed: 0, failed: 0, lines: [], part: "", index: -1, frames: 0, done: false, before: 0, bad: 0, time: 0, wait: undefined, parts: [], s: {}, events: [] };
    if (_two)
    {
        array_push(global.gt_state.parts, ["two windows", gt_two]);
        return;
    }
    array_push(global.gt_state.parts, ["words and arguments", gt_arguments], ["this screen", gt_screen], ["finding", gt_finding], ["a pinch", gt_pinch_one], ["all edges", gt_edges],
        ["different screens", gt_sizes], ["GML helpers", gt_helpers], ["a row and a square", gt_square], ["sixteen", gt_sixteen], ["false alarms", gt_false], ["swipes that are none", gt_not_swipes],
        ["who fits best", gt_best], ["two pairs at once", gt_pairs], ["the window", gt_window], ["a bad network", gt_bad_network], ["clocks", gt_clocks], ["host", gt_host], ["leaving", gt_leaving],
        ["cut off", gt_cut], ["pinched again", gt_again], ["can't both be true", gt_crash], ["turned", gt_turned], ["messages", gt_messages], ["messages, bad network", gt_messages_bad],
        ["the game's connection", gt_transport], ["damaged packets", gt_noise], ["names", gt_names], ["by chance", gt_chance], ["callbacks", gt_callbacks], ["real engine", gt_real], ["real fingers", gt_real_touch], ["join by a button", gt_join_side], ["after the end", gt_end]);
}
function gt_wants(_word)
{
    if (os_browser == browser_not_a_browser && environment_get_variable("GMPINCHSCREENS_" + string_upper(_word)) != "") return true;
    for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos(_word, parameter_string(_i)) > 0) return true;
    return false;
}

/// Call every frame until global.gt_state.done
function gt_step()
{
    var _t = global.gt_state;
    if (_t.done) return;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (get_timer() - _t.time < 60000000) return;
            gt_ok(false, "this never ended");
        }
        _t.wait = undefined;
    }
    if (_t.index >= 0) gt_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms");
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "";
        _t.done = true;
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.s = {};
    var _f = _t.parts[_t.index][1];
    _t.wait = _f();
}
function gt_log(_line)
{
    array_push(global.gt_state.lines, _line);
    show_debug_message("GPS: " + _line);
}
function gt_ok(_good, _what)
{
    if (_good)
    {
        global.gt_state.passed++;
        return true;
    }
    global.gt_state.failed++;
    if (global.gt_state.failed - global.gt_state.bad <= 12) gt_log($"  FAILED {global.gt_state.part}: {_what}   [{pinch_screens_last_error()}]");
    return false;
}
function gt_same(_value, _expected, _what) { return gt_ok(_value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function gt_near(_value, _expected, _by, _what) { return gt_ok(abs(_value - _expected) <= _by, $"{_what}: {_value}, expected {_expected}"); }
/// A PinchScreensError, with words in pinch_screens_last_error when it isn't Ok
function gt_code(_code, _expected, _what) { return gt_ok(_code == _expected && (pinch_screens_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}"); }

/// A new made-up table: this device and _count others, known to each other
function gt_world(_count, _loss = 0, _delay = 5, _jitter = 0, _clocks = 0)
{
    gt_code(pinch_screens_test_start(_count, GT_W, GT_H, GT_PPM), PinchScreensError.Ok, "test_start");
    gt_listen();
    gt_code(pinch_screens_test_network(_loss, _delay, _jitter, _clocks), PinchScreensError.Ok, "test_network");
    pinch_screens_test_advance(2000);
}
/// The events go into a new list: late ones of the part before don't get in
function gt_listen()
{
    global.gt_state.events = [];
    pinch_screens_set_callback(method({ list: global.gt_state.events }, function(_e) { array_push(list, _e); }));
}
/// A finger on device _i swipes off an edge, _part (0-1) of the way along it
function gt_swipe(_i, _edge, _part = 0.5, _ms = 180, _wait = 0, _w = GT_W, _h = GT_H)
{
    var _x = _w * _part, _y = _h * _part;
    switch (_edge)
    {
        case PinchScreensEdge.Right: pinch_screens_test_swipe(_i, _w * 0.6, _y, _w - 5, _y, _ms, _wait); break;
        case PinchScreensEdge.Left: pinch_screens_test_swipe(_i, _w * 0.4, _y, 5, _y, _ms, _wait); break;
        case PinchScreensEdge.Top: pinch_screens_test_swipe(_i, _x, _h * 0.6, _x, 5, _ms, _wait); break;
        case PinchScreensEdge.Bottom: pinch_screens_test_swipe(_i, _x, _h * 0.4, _x, _h - 5, _ms, _wait); break;
    }
}
/// A pinch of two devices, and time until everybody knows
function gt_pinch(_a, _edge_a, _b, _edge_b, _part_a = 0.5, _part_b = 0.5)
{
    gt_swipe(_a, _edge_a, _part_a);
    gt_swipe(_b, _edge_b, _part_b, 200, 40);
    pinch_screens_test_advance(2500);
}
/// How many screens device _i sees
function gt_count(_i) { return array_length(pinch_screens_test_get_field(_i).screens); }
function gt_find(_field, _device)
{
    for (var _i = 0; _i < array_length(_field.screens); _i++) if (_field.screens[_i].device == _device) return _field.screens[_i];
    return undefined;
}
/// A field in words, without what differs from device to device
function gt_words(_field)
{
    var _text = $"{round(_field.width * 10)}x{round(_field.height * 10)} {_field.host}";
    for (var _i = 0; _i < array_length(_field.screens); _i++)
    {
        var _s = _field.screens[_i];
        _text += $" {_s.device}:{round(_s.x * 10)},{round(_s.y * 10)},{round(_s.width * 10)},{round(_s.height * 10)},{_s.angle}";
    }
    return _text;
}
/// Devices 0 to _last all see the same field
function gt_all_same(_last, _what)
{
    var _words = gt_words(pinch_screens_test_get_field(0)), _good = true;
    for (var _i = 1; _i <= _last; _i++) if (gt_words(pinch_screens_test_get_field(_i)) != _words) _good = false;
    return gt_ok(_good, $"{_what}: everybody sees {_words}");
}
/// The types of the events so far, as letters: F found, L lost, S swipe, J joined, P parted, R refused, M message
function gt_types(_skip = "")
{
    var _text = "", _e = global.gt_state.events;
    for (var _i = 0; _i < array_length(_e); _i++)
    {
        var _c = string_char_at("FLSJPRM", _e[_i].type + 1);
        if (string_pos(_c, _skip) == 0) _text += _c;
    }
    return _text;
}
/// The last event of a type, or an empty one
function gt_event(_type)
{
    var _e = global.gt_state.events;
    for (var _i = array_length(_e) - 1; _i >= 0; _i--) if (_e[_i].type == _type) return _e[_i];
    return { type: -1, device: -1, edge: -9, position: -1, reason: -1, text: "no such event" };
}
/// Events come at the start of a later frame: each function runs a few frames after the one before
function gt_steps(_list)
{
    var _s = global.gt_state.s;
    _s.list = _list;
    _s.at = 0;
    _s.frames = 0;
    return function()
    {
        var _s = global.gt_state.s;
        if (++_s.frames < 4) return false;
        _s.frames = 0;
        var _f = _s.list[_s.at];
        _s.at++;
        _f();
        return _s.at >= array_length(_s.list);
    };
}

// ------------------------------------------------------------------------------------------------ the parts

function gt_arguments()
{
    var _v = pinch_screens_get_version(), _ok = PinchScreensError.Ok, _bad = PinchScreensError.InvalidArgument, _not = PinchScreensError.NotStarted;
    gt_log($"  GMPinchScreens {_v}");
    gt_ok(string_count(".", _v) == 2, "version");
    pinch_screens_stop();
    gt_same(pinch_screens_is_started(), false, "is_started");
    gt_same(pinch_screens_get_device(), 0, "no device");
    gt_same(pinch_screens_get_count(), 1, "alone");
    gt_same(pinch_screens_is_host(), true, "its own host");
    gt_same(array_length(pinch_screens_get_devices()), 0, "nobody");
    gt_same(array_length(pinch_screens_get_field().screens), 0, "no field");
    gt_ok(pinch_screens_get_time() >= 0, "a time");
    gt_code(pinch_screens_touch(0, 5, 5, true), _not, "touch before start");
    gt_code(pinch_screens_leave(), _not, "leave before start");
    gt_code(pinch_screens_send("x", 0), _not, "send before start");
    gt_code(pinch_screens_receive("AAAA"), _not, "receive before start");
    gt_code(pinch_screens_test_advance(10), _not, "test before start");
    gt_code(pinch_screens_start("", "a", PinchScreensNetwork.Game), _bad, "no game");
    gt_code(pinch_screens_start("g", "a", 7), _bad, "no such network");
    gt_code(pinch_screens_set_size(0, 100, 0), _bad, "size 0");
    gt_code(pinch_screens_set_size(100, NaN, 0), _bad, "size NaN");
    gt_code(pinch_screens_set_size(100, 100, -5), _bad, "window width");
    gt_code(pinch_screens_set_pixels_per_mm(0.1), _bad, "0.1 pixels per mm");
    gt_code(pinch_screens_set_pixels_per_mm(-3), _bad, "-3 pixels per mm");
    gt_code(pinch_screens_set_bezel(-1), _bad, "bezel -1");
    gt_code(pinch_screens_set_bezel(NaN), _bad, "bezel NaN");
    gt_code(pinch_screens_set_bezel(4), _ok, "bezel 4");
    gt_code(pinch_screens_set_window(10), _bad, "window 10");
    gt_code(pinch_screens_set_window(400), _ok, "window 400");
    gt_code(pinch_screens_receive("not base64!"), _bad, "receive words");
    gt_code(pinch_screens_receive(""), _bad, "receive nothing");
    gt_code(pinch_screens_test_start(0, 10, 10, 1), _bad, "test of 0");
    gt_code(pinch_screens_test_start(16, 10, 10, 1), _bad, "test of 16");
    gt_code(pinch_screens_test_start(1, GT_W, GT_H, GT_PPM), _ok, "test of 1");
    gt_code(pinch_screens_test_swipe(2, 0, 0, 1, 1, 10, 0), _bad, "swipe on device 2");
    gt_code(pinch_screens_test_swipe(1, 0, 0, 1, 1, 0, 0), _bad, "swipe of 0 ms");
    gt_code(pinch_screens_test_network(2, 0, 0, 0), _bad, "loss 2");
    gt_code(pinch_screens_test_do(1, 9), _bad, "do 9");
    gt_code(pinch_screens_touch(10, 0, 0, true), _bad, "finger 10");
    gt_code(pinch_screens_touch(0, NaN, 0, true), _bad, "touch at NaN");
    gt_code(pinch_screens_touch(0, 5, 5, false), _ok, "lift without touch");
    gt_same(array_length(pinch_screens_test_get_field(5).screens), 0, "field of device 5");
    return undefined;
}

function gt_screen()
{
    pinch_screens_stop();
    gt_code(pinch_screens_set_size(1280, 720, 0), PinchScreensError.Ok, "set_size");
    var _i = pinch_screens_get_screen();
    gt_log($"  this screen: {_i.pixels_per_mm} pixels per mm from {_i.source}, exact {_i.exact}");
    gt_same(_i.width, 1280, "width");
    gt_same(_i.height, 720, "height");
    gt_ok(_i.pixels_per_mm > 1 && _i.pixels_per_mm < 60, $"{_i.pixels_per_mm} pixels per mm");
    gt_ok(_i.source != "", "where from");
    // the GUI is half as large as the window: half the pixels per mm (phones and browsers: the same screen, so twice the pixels are twice as many per mm)
    pinch_screens_set_size(1280, 720, 1280);
    var _one = pinch_screens_get_screen().pixels_per_mm;
    pinch_screens_set_size(2560, 1440, 1280);
    gt_near(pinch_screens_get_screen().pixels_per_mm, _one * 2, 0.001, "twice the pixels");
    gt_code(pinch_screens_set_pixels_per_mm(6.5), PinchScreensError.Ok, "set_pixels_per_mm");
    _i = pinch_screens_get_screen();
    gt_same(_i.pixels_per_mm, 6.5, "the game's number");
    gt_same(_i.exact, true, "exact");
    gt_same(_i.source, "the game", "source");
    gt_code(pinch_screens_set_pixels_per_mm(0), PinchScreensError.Ok, "back to the system's");
    gt_near(pinch_screens_get_screen().pixels_per_mm, _one * 2, 0.001, "the system's again");
    pinch_screens_set_size(1280, 720, 0);
    return undefined;
}

function gt_finding()
{
    gt_code(pinch_screens_test_start(3, GT_W, GT_H, GT_PPM), PinchScreensError.Ok, "test_start");
    gt_listen();
    pinch_screens_test_advance(1500);
    var _d = pinch_screens_get_devices();
    gt_same(array_length(_d), 3, "devices");
    for (var _i = 0; _i < array_length(_d); _i++)
    {
        gt_same(_d[_i].device, pinch_screens_test_get_device(_i + 1), "number");
        gt_same(_d[_i].name, $"Device {_i + 1}", "name");
        gt_same(_d[_i].joined, false, "not joined");
        gt_near(_d[_i].ping, 10, 9, "ping");
        gt_near(_d[_i].clock, 7777 * (_i + 1), 6, "clock");
    }
    gt_same(pinch_screens_is_started(), true, "is_started");
    gt_same(pinch_screens_get_device(), pinch_screens_test_get_device(0), "my number");
    var _f = pinch_screens_get_field();
    gt_same(array_length(_f.screens), 1, "alone");
    gt_same(_f.width, 100, "width");
    gt_same(_f.height, 60, "height");
    gt_same(_f.host, pinch_screens_get_device(), "my own host");
    gt_same(_f.screens[0].is_me, true, "me");
    gt_same(_f.screens[0].angle, 0, "upright");
    return gt_steps([function()
    {
        gt_same(gt_types(), "FFF", "events");
        gt_same(gt_event(PinchScreensEventType.DeviceFound).text, "Device 3", "the name in the event");
    }]);
}

function gt_pinch_one()
{
    gt_world(1);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left, 0.25, 0.75);
    gt_same(pinch_screens_get_count(), 2, "count");
    var _f = pinch_screens_get_field(), _a = gt_find(_f, pinch_screens_get_device()), _b = gt_find(_f, pinch_screens_test_get_device(1));
    if (!gt_ok(_a != undefined && _b != undefined, "both are there")) return undefined;
    // 0.25 of mine lies beside 0.75 of the other: it lies 30 mm higher
    gt_near(_f.width, 200 + GT_GAP, 0.1, "width");
    gt_near(_f.height, 90, 0.1, "height");
    gt_near(_a.x, 0, 0.1, "my x");
    gt_near(_a.y, 30, 0.1, "my y");
    gt_near(_b.x, 100 + GT_GAP, 0.1, "its x");
    gt_near(_b.y, 0, 0.1, "its y");
    gt_same(_b.angle, 0, "its angle");
    gt_same(_a.is_host, true, "I am the host");
    gt_same(pinch_screens_is_host(), true, "is_host");
    gt_same(_b.name, "Device 1", "its name");
    gt_same(_a.beside[0], _b.device, "beside me");
    gt_same(_b.beside[0], _a.device, "beside it");
    gt_same(pinch_screens_get_devices()[0].joined, true, "joined");
    gt_all_same(1, "one field");
    gt_same(pinch_screens_test_get_field(1).screens[1].is_me, true, "is_me is the other one's own");
    return gt_steps([function()
    {
        gt_same(gt_types(), "FSJ", "events");
        var _j = gt_event(PinchScreensEventType.Joined), _s = gt_event(PinchScreensEventType.Swipe);
        gt_same(_j.device, pinch_screens_test_get_device(1), "who");
        gt_same(_j.text, "Device 1", "its name");
        gt_same(_j.edge, PinchScreensEdge.Right, "my edge");
        gt_near(_j.position, 150, 1, "where on it");
        gt_same(_s.edge, PinchScreensEdge.Right, "swipe: edge");
        gt_near(_s.position, 150, 1, "swipe: where");
        // its answer: nothing more happens
        pinch_screens_test_advance(20000);
        gt_same(gt_count(0), 2, "still together after 20 s");
    }, function() { gt_same(gt_types(), "FSJ", "no more events"); }]);
}

/// Every edge to every edge: the two fingers were at the same place on the table, and the other phone lies turned as it must
function gt_edges()
{
    for (var _a = 0; _a < 4; _a++) for (var _b = 0; _b < 4; _b++)
    {
        gt_world(1);
        gt_pinch(0, _a, 1, _b, 0.3, 0.8);
        var _f = pinch_screens_get_field(), _me = gt_find(_f, pinch_screens_get_device()), _it = gt_find(_f, pinch_screens_test_get_device(1)), _what = $"edge {_a} to edge {_b}";
        if (!gt_ok(_it != undefined, _what)) continue;
        gt_same(_it.angle, ((_a - _b + 2 + 4) mod 4) * 90, _what + ": angle");
        // the two places on the edges, in the field
        var _p = gt_edge_point(_a, 0.3), _q = gt_edge_point(_b, 0.8);
        _p = pinch_screens_to_field(_p.x, _p.y, _me, GT_PPM);
        _q = pinch_screens_to_field(_q.x, _q.y, _it, GT_PPM);
        gt_near(_q.x - _p.x, [GT_GAP, 0, -GT_GAP, 0][_a], 0.2, _what + ": x");
        gt_near(_q.y - _p.y, [0, -GT_GAP, 0, GT_GAP][_a], 0.2, _what + ": y");
        gt_all_same(1, _what);
    }
    return undefined;
}
function gt_edge_point(_edge, _part)
{
    switch (_edge)
    {
        case PinchScreensEdge.Right: return { x: GT_W, y: GT_H * _part };
        case PinchScreensEdge.Left: return { x: 0, y: GT_H * _part };
        case PinchScreensEdge.Top: return { x: GT_W * _part, y: 0 };
    }
    return { x: GT_W * _part, y: GT_H };
}

/// A phone beside a tablet with other pixels: millimetres decide
function gt_sizes()
{
    gt_world(1);
    gt_code(pinch_screens_test_screen(1, 2732, 2048, 10.4), PinchScreensError.Ok, "test_screen"); // a tablet of 263 x 197 mm
    pinch_screens_test_advance(1000);
    gt_swipe(0, PinchScreensEdge.Right, 0.5);
    gt_swipe(1, PinchScreensEdge.Left, 0.5, 300, 0, 2732, 2048);
    pinch_screens_test_advance(2500);
    var _f = pinch_screens_get_field(), _me = gt_find(_f, pinch_screens_get_device()), _it = gt_find(_f, pinch_screens_test_get_device(1));
    if (!gt_ok(_it != undefined, "joined")) return undefined;
    gt_near(_it.width, 262.7, 0.1, "tablet: width");
    gt_near(_it.height, 196.9, 0.1, "tablet: height");
    gt_near(_f.height, 196.9, 0.1, "field: height");
    gt_near(_f.width, 100 + GT_GAP + 262.7, 0.1, "field: width");
    gt_near(_me.y, 196.9 / 2 - 30, 0.2, "the phone is at the tablet's middle");
    gt_all_same(1, "tablet");
    return undefined;
}

function gt_helpers()
{
    gt_world(1);
    for (var _b = 0; _b < 4; _b++)
    {
        gt_pinch(0, PinchScreensEdge.Right, 1, _b, 0.5, 0.4);
        var _f = pinch_screens_get_field(), _it = gt_find(_f, pinch_screens_test_get_device(1));
        if (!gt_ok(_it != undefined, $"joined at edge {_b}")) continue;
        // there and back, and the matrix does the same
        var _m = pinch_screens_matrix(_it, GT_PPM), _p = pinch_screens_to_field(120, 340, _it, GT_PPM), _q = pinch_screens_to_screen(_p.x, _p.y, _it, GT_PPM), _v = matrix_transform_vertex(_m, _p.x, _p.y, 0);
        gt_ok(abs(_q.x - 120) < 0.01 && abs(_q.y - 340) < 0.01, $"there and back: {_q}");
        gt_ok(abs(_v[0] - 120) < 0.01 && abs(_v[1] - 340) < 0.01, $"matrix: {_v}");
        var _at = pinch_screens_at(_p.x, _p.y, _f);
        gt_ok(_at != undefined && _at.device == _it.device, "pinch_screens_at");
        gt_ok(pinch_screens_at(-5, -5, _f) == undefined, "nobody is there");
    }
    return undefined;
}

function gt_square()
{
    // 0 1
    // 2 3, pinched 0-1, 1-3, 3-2
    gt_world(3);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_same(gt_count(2), 1, "the third one is alone");
    gt_pinch(1, PinchScreensEdge.Bottom, 3, PinchScreensEdge.Top);
    gt_same(pinch_screens_get_count(), 3, "three");
    gt_pinch(3, PinchScreensEdge.Left, 2, PinchScreensEdge.Right);
    gt_same(pinch_screens_get_count(), 4, "four");
    var _f = pinch_screens_get_field(), _c = gt_find(_f, pinch_screens_test_get_device(2));
    gt_near(_f.width, 200 + GT_GAP, 0.1, "width");
    gt_near(_f.height, 120 + GT_GAP, 0.1, "height");
    if (gt_ok(_c != undefined, "the third one is there"))
    {
        gt_near(_c.x, 0, 0.1, "its x");
        gt_near(_c.y, 60 + GT_GAP, 0.1, "its y");
        gt_same(array_length(_c.beside), 2, "it touches two, though it was pinched to one");
    }
    gt_all_same(3, "square");
    // the one that held it all together goes: the ones that still hold together stay
    pinch_screens_test_do(1, 0);
    pinch_screens_test_advance(1500);
    gt_same(gt_count(0), 1, "0 is alone now");
    gt_same(gt_count(1), 1, "1 is alone");
    gt_same(gt_count(2), 2, "2 and 3 stay together");
    gt_same(gt_words(pinch_screens_test_get_field(2)), gt_words(pinch_screens_test_get_field(3)), "and see the same");
    return gt_steps([function() { gt_same(gt_types("FS"), "JJJPPP", "events"); }]);
}

/// 16 devices: a row of 8, and another row below it
function gt_sixteen()
{
    gt_world(15);
    gt_same(array_length(pinch_screens_get_devices()), 15, "devices");
    for (var _i = 1; _i < 8; _i++) gt_pinch(_i - 1, PinchScreensEdge.Right, _i, PinchScreensEdge.Left);
    gt_pinch(0, PinchScreensEdge.Bottom, 8, PinchScreensEdge.Top);
    for (var _i = 9; _i < 16; _i++) gt_pinch(_i - 1, PinchScreensEdge.Right, _i, PinchScreensEdge.Left);
    var _f = pinch_screens_get_field();
    gt_same(array_length(_f.screens), 16, "screens");
    gt_near(_f.width, 800 + 7 * GT_GAP, 1, "width");
    gt_near(_f.height, 120 + GT_GAP, 1, "height");
    gt_same(_f.host, pinch_screens_get_device(), "host");
    gt_same(gt_find(_f, pinch_screens_test_get_device(15)).name, "Device 15", "a name at the end");
    gt_all_same(15, "sixteen");
    return undefined;
}

/// Nothing may join here
function gt_false()
{
    gt_world(3);
    var _s = global.gt_state.s;
    _s.cases = [
        ["only one finger", PinchScreensReason.NoPartner, function() { gt_swipe(0, 0); }],
        ["two seconds apart", PinchScreensReason.NoPartner, function() { gt_swipe(0, 0); gt_swipe(1, 2, 0.5, 180, 2000); }],
        ["600 ms later", PinchScreensReason.NoPartner, function() { gt_swipe(0, 0); gt_swipe(1, 2, 0.5, 180, 600); }],
        ["600 ms earlier", PinchScreensReason.NotAlike, function() { gt_swipe(1, 2); gt_swipe(0, 0, 0.5, 180, 600); }],
        ["one much faster", PinchScreensReason.NotAlike, function() { gt_swipe(0, 0, 0.5, 60, 300); gt_swipe(1, 2, 0.5, 480, 0); }],
        ["three at once", PinchScreensReason.Ambiguous, function() { gt_swipe(0, 0); gt_swipe(1, 2, 0.5, 185, 10); gt_swipe(2, 2, 0.5, 190, 20); }],
        ["four at once", PinchScreensReason.Ambiguous, function() { gt_swipe(0, 0); gt_swipe(1, 2); gt_swipe(2, 0); gt_swipe(3, 2); }]];
    _s.case_at = 0;
    return function()
    {
        var _s = global.gt_state.s;
        if (++global.gt_state.frames < 4) return false;
        global.gt_state.frames = 0;
        if (_s.case_at > 0)
        {
            var _c = _s.cases[_s.case_at - 1];
            for (var _i = 0; _i < 4; _i++) gt_same(gt_count(_i), 1, $"{_c[0]}: device {_i} stays alone");
            gt_same(gt_types("F"), "SR", $"{_c[0]}: events");
            gt_same(gt_event(PinchScreensEventType.Refused).reason, _c[1], $"{_c[0]}: reason");
        }
        if (_s.case_at >= array_length(_s.cases)) return true;
        gt_listen();
        var _f = _s.cases[_s.case_at][2];
        _s.case_at++; // not in the index: HTML5 counts it twice there
        _f();
        pinch_screens_test_advance(6000);
        return false;
    };
}

/// Fingers that do something else: not even a Swipe event
function gt_not_swipes()
{
    gt_world(1);
    var _tries = [
        ["a tap", 900, 300, 905, 300, 60], ["too short", 960, 300, 995, 300, 100], ["it ends far from the edge", 200, 300, 700, 300, 180], ["slow dragging", 600, 300, 990, 300, 4000],
        ["away from the edge", 990, 300, 600, 300, 180], ["diagonal", 700, 100, 990, 380, 180], ["nothing moves", 990, 300, 990, 300, 300]];
    for (var _i = 0; _i < array_length(_tries); _i++)
    {
        var _t = _tries[_i];
        gt_swipe(1, 2, 0.5, max(150, _t[5]));
        pinch_screens_test_swipe(0, _t[1], _t[2], _t[3], _t[4], _t[5], 0);
        pinch_screens_test_advance(6000);
        gt_same(gt_count(0), 1, _t[0]);
    }
    // two fingers on one screen are the game's own zoom
    gt_swipe(1, 2, 0.5, 180);
    pinch_screens_test_swipe(0, 600, 300, 990, 300, 180, 0);
    pinch_screens_test_swipe(0, 400, 300, 10, 300, 180, 10);
    pinch_screens_test_advance(6000);
    gt_same(gt_count(0), 1, "two fingers");
    // off
    pinch_screens_set_pinching(false);
    gt_pinch(0, 0, 1, 2);
    gt_same(gt_count(0), 1, "pinching is off");
    pinch_screens_set_pinching(true);
    return gt_steps([function()
    {
        gt_same(gt_types("F"), "", "no events");
        gt_pinch(0, 0, 1, 2);
        gt_same(gt_count(0), 2, "pinching is on again");
    }]);
}

/// Somebody else swiped nearly at the same time, but the fingers of the pair fit much better
function gt_best()
{
    gt_world(3);
    gt_swipe(0, PinchScreensEdge.Right, 0.5, 180, 0);
    gt_swipe(1, PinchScreensEdge.Left, 0.5, 190, 5);
    gt_swipe(2, PinchScreensEdge.Right, 0.5, 250, 250); // alone in the room, 320 ms later
    pinch_screens_test_advance(4000);
    gt_same(gt_count(0), 2, "the right two are together");
    gt_same(gt_count(1), 2, "and the other one");
    gt_same(gt_count(2), 1, "the third one stays alone");
    gt_ok(gt_find(pinch_screens_get_field(), pinch_screens_test_get_device(1)) != undefined, "it is device 1");
    return undefined;
}
function gt_pairs()
{
    gt_world(3);
    gt_swipe(0, PinchScreensEdge.Right, 0.5, 180, 0);
    gt_swipe(1, PinchScreensEdge.Left, 0.5, 200, 10);
    gt_swipe(2, PinchScreensEdge.Top, 0.5, 180, 300);
    gt_swipe(3, PinchScreensEdge.Bottom, 0.5, 190, 310);
    pinch_screens_test_advance(4000);
    gt_ok(gt_count(0) == 2 && gt_find(pinch_screens_get_field(), pinch_screens_test_get_device(1)) != undefined, "0 and 1");
    gt_ok(gt_count(2) == 2 && gt_find(pinch_screens_test_get_field(2), pinch_screens_test_get_device(3)) != undefined, "2 and 3");
    // and then the two pairs: the older field keeps its host
    gt_pinch(1, PinchScreensEdge.Bottom, 2, PinchScreensEdge.Right);
    gt_same(gt_count(0), 4, "all four");
    gt_all_same(3, "two pairs");
    return undefined;
}
function gt_window()
{
    gt_world(1);
    pinch_screens_set_window(1500);
    pinch_screens_test_advance(100);
    // only this device was told: both must agree, so the other one still says no
    gt_swipe(0, 0);
    gt_swipe(1, 2, 0.5, 180, 900);
    pinch_screens_test_advance(6000);
    gt_same(gt_count(0), 1, "only one of them waits that long");
    pinch_screens_set_window(50);
    gt_swipe(0, 0);
    gt_swipe(1, 2, 0.5, 180, 250);
    pinch_screens_test_advance(6000);
    gt_same(gt_count(0), 1, "250 ms are too much now");
    pinch_screens_set_window(400);
    gt_swipe(0, 0);
    gt_swipe(1, 2, 0.5, 180, 250);
    pinch_screens_test_advance(6000);
    gt_same(gt_count(0), 2, "250 ms are fine with 400");
    return undefined;
}

function gt_bad_network()
{
    gt_world(2, 0.3, 40, 60, 1000000);
    pinch_screens_test_advance(3000);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    pinch_screens_test_advance(2000);
    gt_same(gt_count(0), 2, "a third is lost, 40 to 100 ms, and clocks 1000 s apart");
    gt_pinch(1, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    pinch_screens_test_advance(2000);
    gt_same(gt_count(0), 3, "the third one too");
    gt_all_same(2, "bad network");
    pinch_screens_test_advance(60000);
    gt_same(gt_count(0), 3, "nobody is lost in a minute");
    return undefined;
}

/// The same time on every screen
function gt_clocks()
{
    gt_world(2, 0.1, 15, 20, -54321);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_pinch(1, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    var _worst = 0, _back = 0, _last = [0, 0, 0], _first = true;
    repeat (600)
    {
        pinch_screens_test_advance(16);
        var _t = pinch_screens_get_time();
        for (var _i = 0; _i < 3; _i++)
        {
            var _v = pinch_screens_test_get_time(_i);
            _worst = max(_worst, abs(_v - _t));
            if (!_first) _back = min(_back, _v - _last[_i]);
            _last[_i] = _v;
        }
        _first = false;
    }
    gt_log($"  the times are at most {_worst} ms apart");
    gt_ok(_worst < 10, $"apart: {_worst} ms");
    gt_ok(_back >= 0, "time never goes back");
    return undefined;
}

function gt_host()
{
    gt_world(3);
    // 2 and 3 first: their field is older, so one of them is the host when 0 and 1 come
    gt_pinch(2, PinchScreensEdge.Right, 3, PinchScreensEdge.Left);
    gt_same(pinch_screens_test_get_field(2).host, pinch_screens_test_get_device(2), "2 is the host");
    gt_pinch(0, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    gt_same(pinch_screens_get_field().host, pinch_screens_test_get_device(2), "and stays it when 0 comes");
    gt_same(pinch_screens_is_host(), false, "0 is not the host");
    gt_pinch(3, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_same(pinch_screens_get_field().host, pinch_screens_test_get_device(2), "and when 1 comes");
    gt_same(pinch_screens_get_field().screens[0].device, pinch_screens_test_get_device(2), "the host is the first screen");
    gt_all_same(3, "host");
    // the host goes: 3 was there as long as it
    pinch_screens_test_do(2, 0);
    pinch_screens_test_advance(1500);
    gt_same(pinch_screens_test_get_field(3).host, pinch_screens_test_get_device(3), "3 is the next one");
    gt_same(pinch_screens_test_get_field(1).host, pinch_screens_test_get_device(3), "for 1 too");
    gt_same(pinch_screens_is_host(), true, "0 lost its neighbour: alone, its own host");
    // up is up on the host's screen, so a phone that joins upside down is the one that is turned
    gt_pinch(3, PinchScreensEdge.Left, 0, PinchScreensEdge.Left);
    gt_same(gt_find(pinch_screens_get_field(), pinch_screens_get_device()).angle, 180, "0 lies upside down");
    gt_same(gt_find(pinch_screens_get_field(), pinch_screens_test_get_device(3)).angle, 0, "the host is upright");
    return undefined;
}

function gt_leaving()
{
    gt_world(2);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_pinch(1, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    gt_same(gt_count(0), 3, "three");
    return gt_steps([function()
    {
        gt_listen();
        gt_code(pinch_screens_leave(), PinchScreensError.Ok, "leave");
        gt_same(pinch_screens_get_count(), 1, "alone at once");
        pinch_screens_test_advance(1000);
        gt_same(gt_count(1), 2, "the others stay together");
        gt_same(gt_count(2), 2, "both of them");
        pinch_screens_test_advance(5000);
        gt_same(gt_count(0), 1, "and it stays so");
        gt_same(array_length(pinch_screens_get_devices()), 2, "they are still near");
    }, function()
    {
        gt_same(gt_types(), "PP", "events");
        gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
        gt_same(gt_count(0), 3, "and together again");
        gt_all_same(2, "again");
    }]);
}

function gt_cut()
{
    gt_world(1);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    pinch_screens_test_do(1, 1);
    pinch_screens_test_advance(4000);
    gt_same(gt_count(0), 2, "4 s of silence are nothing");
    pinch_screens_test_advance(2000);
    gt_same(gt_count(0), 1, "6 s: it is gone");
    gt_same(array_length(pinch_screens_get_devices()), 0, "not near any more");
    return gt_steps([function()
    {
        gt_same(gt_types(), "FSJPL", "events");
        gt_same(gt_event(PinchScreensEventType.Parted).text, "Device 1", "who left");
        gt_same(gt_event(PinchScreensEventType.DeviceLost).text, "Device 1", "who was lost");
        pinch_screens_test_do(1, 2);
        pinch_screens_test_advance(4000);
        gt_same(array_length(pinch_screens_get_devices()), 1, "it is back");
        gt_same(gt_count(0), 1, "but not in the field");
        gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
        gt_same(gt_count(0), 2, "a new pinch works");
        gt_all_same(1, "back");
        // a short silence in the middle: nothing happens
        pinch_screens_test_do(0, 1);
        pinch_screens_test_advance(3000);
        pinch_screens_test_do(0, 2);
        pinch_screens_test_advance(3000);
        gt_same(gt_count(0), 2, "3 s without a network");
        gt_same(gt_count(1), 2, "for the other one too");
    }]);
}

/// The same two again at another edge: it moved
function gt_again()
{
    gt_world(2);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_pinch(1, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    gt_pinch(0, PinchScreensEdge.Bottom, 1, PinchScreensEdge.Top);
    var _f = pinch_screens_get_field(), _b = gt_find(_f, pinch_screens_test_get_device(1));
    gt_same(array_length(_f.screens), 3, "still three");
    gt_near(_b.x, 0, 0.1, "below now: x");
    gt_near(_b.y, 60 + GT_GAP, 0.1, "below now: y");
    gt_all_same(2, "moved");
    return gt_steps([function() { gt_same(gt_types("FS"), "JJJ", "events"); }]);
}

/// 1 lies right of 0. Then 2 is pinched to the same place: the new pinch is true, 1 must have gone
function gt_crash()
{
    gt_world(2);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_pinch(0, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    pinch_screens_test_advance(4000);
    var _f = pinch_screens_get_field();
    gt_same(array_length(_f.screens), 2, "two");
    gt_ok(gt_find(_f, pinch_screens_test_get_device(2)) != undefined, "the new one");
    gt_same(gt_count(1), 1, "1 is alone");
    gt_same(gt_words(_f), gt_words(pinch_screens_test_get_field(2)), "2 sees the same");
    // 2 goes: 1 doesn't come back by itself
    pinch_screens_test_do(2, 0);
    pinch_screens_test_advance(4000);
    gt_same(gt_count(0), 1, "the old pinch is forgotten");
    return undefined;
}

/// A phone that is turned has another shape: it leaves
function gt_turned()
{
    gt_world(1);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    pinch_screens_test_screen(1, GT_W, GT_H, GT_PPM);
    pinch_screens_test_advance(500);
    gt_same(gt_count(0), 2, "the same size changes nothing");
    pinch_screens_test_screen(1, GT_H, GT_W, GT_PPM);
    pinch_screens_test_advance(1000);
    gt_same(gt_count(0), 1, "turned: gone");
    gt_swipe(0, PinchScreensEdge.Right);
    gt_swipe(1, PinchScreensEdge.Left, 0.5, 180, 0, GT_H, GT_W);
    pinch_screens_test_advance(2500);
    gt_same(gt_count(0), 2, "and back");
    gt_near(pinch_screens_get_field().height, 100, 0.1, "the field is as high as the tall phone");
    return undefined;
}

function gt_messages()
{
    gt_world(3);
    var _bad = PinchScreensError.InvalidArgument, _d1 = pinch_screens_test_get_device(1), _d2 = pinch_screens_test_get_device(2), _d3 = pinch_screens_test_get_device(3);
    gt_code(pinch_screens_send("nobody hears this", 0), PinchScreensError.Ok, "alone: nobody to tell");
    gt_code(pinch_screens_send("x", _d1), _bad, "not in the field");
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_pinch(1, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    gt_code(pinch_screens_send("x", pinch_screens_get_device()), _bad, "to myself");
    gt_code(pinch_screens_send("x", _d3), _bad, "3 is not in the field");
    gt_code(pinch_screens_send(string_repeat("x", 901), 0), _bad, "901 bytes");
    gt_code(pinch_screens_send("to all", 0), PinchScreensError.Ok, "to all");
    gt_code(pinch_screens_send("only 2 😀 ñ", _d2), PinchScreensError.Ok, "to 2");
    gt_code(pinch_screens_send("", _d2), PinchScreensError.Ok, "nothing is a message too");
    gt_code(pinch_screens_send(string_repeat("y", 900), _d1), PinchScreensError.Ok, "900 bytes");
    pinch_screens_test_advance(1000);
    gt_same(pinch_screens_test_heard(1), "to all\n" + string_repeat("y", 900) + "\n", "1 heard");
    gt_same(pinch_screens_test_heard(2), "to all\nonly 2 😀 ñ\n\n", "2 heard");
    gt_same(pinch_screens_test_heard(3), "", "3 heard nothing");
    gt_code(pinch_screens_test_send(2, "hello 0 😀", pinch_screens_get_device()), PinchScreensError.Ok, "2 to me");
    pinch_screens_test_advance(500);
    return gt_steps([function()
    {
        var _m = gt_event(PinchScreensEventType.Message);
        gt_same(_m.text, "hello 0 😀", "I heard");
        gt_same(_m.device, pinch_screens_test_get_device(2), "from 2");
        gt_same(gt_types("FSJ"), "M", "once");
    }]);
}
function gt_messages_bad()
{
    gt_world(2, 0.35, 20, 40);
    pinch_screens_test_advance(3000);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_pinch(1, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    pinch_screens_test_advance(3000);
    if (!gt_same(gt_count(0), 3, "three")) return undefined;
    var _all = "", _all2 = "";
    for (var _i = 0; _i < 60; _i++)
    {
        pinch_screens_send($"n{_i}", 0);
        _all += $"n{_i}\n";
        _all2 += $"n{_i}\n";
        if (_i mod 5 == 0)
        {
            pinch_screens_send($"two{_i}", pinch_screens_test_get_device(2));
            _all2 += $"two{_i}\n";
        }
        pinch_screens_test_send(1, $"m{_i}", pinch_screens_get_device());
        if (_i mod 3 == 0) pinch_screens_test_advance(30);
    }
    pinch_screens_test_advance(30000);
    gt_same(pinch_screens_test_heard(1), _all, "1 heard all, once and in order");
    gt_same(pinch_screens_test_heard(2), _all2, "2 too");
    var _code = 0;
    for (var _i = 0; _i < 300 && _code == 0; _i++) _code = pinch_screens_send("flood", 0);
    gt_code(_code, PinchScreensError.Failed, "300 at once are too many");
    return gt_steps([function()
    {
        var _e = global.gt_state.events, _n = 0, _good = true;
        for (var _i = 0; _i < array_length(_e); _i++) if (_e[_i].type == PinchScreensEventType.Message && _e[_i].text != $"m{_n++}") _good = false;
        gt_same(_n, 60, "I heard 60");
        gt_ok(_good, "in order");
    }]);
}

/// The packets go out to GML and come back from it
function gt_transport()
{
    var _s = global.gt_state.s;
    _s.packets = [];
    _s.seen = 0;
    _s.longest = 0;
    _s.rounds = 0;
    pinch_screens_stop();
    pinch_screens_set_transport(method(_s, function(_packet)
    {
        seen++;
        longest = max(longest, string_length(_packet));
        if (seen mod 7 != 0) array_push(packets, _packet); // one of seven is lost
    }));
    gt_code(pinch_screens_test_start(2, GT_W, GT_H, GT_PPM), PinchScreensError.Ok, "test_start");
    gt_listen();
    return function()
    {
        var _s = global.gt_state.s;
        for (var _i = 0; _i < array_length(_s.packets); _i++) pinch_screens_receive(_s.packets[_i]);
        _s.packets = [];
        _s.rounds++;
        if (_s.rounds == 100)
        {
            gt_same(array_length(pinch_screens_get_devices()), 2, "they found each other");
            gt_swipe(0, PinchScreensEdge.Right);
            gt_swipe(1, PinchScreensEdge.Left, 0.5, 200, 20);
        }
        if (_s.rounds == 300) pinch_screens_send("over the game's connection", 0);
        pinch_screens_test_advance(16);
        if (_s.rounds < 400) return false;
        gt_same(pinch_screens_get_count(), 2, "joined");
        gt_same(gt_words(pinch_screens_get_field()), gt_words(pinch_screens_test_get_field(1)), "the same field");
        gt_same(pinch_screens_test_heard(1), "over the game's connection\n", "message");
        gt_ok(_s.seen > 40, $"{_s.seen} packets");
        gt_ok(_s.longest > 50 && _s.longest <= 1800, $"the longest has {_s.longest} letters");
        pinch_screens_stop();
        pinch_screens_clear_transport();
        return true;
    };
}

function gt_noise()
{
    gt_world(2);
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    repeat (40)
    {
        pinch_screens_test_noise(250);
        pinch_screens_test_advance(40);
    }
    gt_ok(array_length(pinch_screens_get_devices()) <= 15, "never more than 15 devices");
    pinch_screens_leave();
    pinch_screens_test_advance(12000);
    gt_same(array_length(pinch_screens_get_devices()), 2, "only the real ones are left");
    gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    gt_pinch(1, PinchScreensEdge.Right, 2, PinchScreensEdge.Left);
    gt_same(gt_count(0), 3, "and it all still works");
    gt_all_same(2, "after the noise");
    return undefined;
}

function gt_names()
{
    // the real engine with the game's own connection: no network is touched
    pinch_screens_set_transport(function(_packet) { });
    gt_code(pinch_screens_start("names", string_repeat("😀", 60), PinchScreensNetwork.Game), PinchScreensError.Ok, "start");
    var _n = pinch_screens_get_field().screens[0].name;
    gt_same(_n, string_repeat("😀", 30), "a long name is cut between two letters");
    gt_code(pinch_screens_start("names", "", PinchScreensNetwork.Game), PinchScreensError.Ok, "no name");
    gt_same(pinch_screens_get_field().screens[0].name, "", "no name");
    var _a = pinch_screens_get_device();
    pinch_screens_start("names", "", PinchScreensNetwork.Game);
    gt_ok(_a > 0 && _a != pinch_screens_get_device(), "a new number with every start");
    pinch_screens_stop();
    pinch_screens_clear_transport();
    return undefined;
}

/// 40 pinches, leaves and turns by chance. Whatever happens, everybody sees the same, and it is the same on every platform
function gt_chance()
{
    gt_world(5, 0.1, 10, 15);
    var _s = global.gt_state.s;
    _s.seed = 20261213;
    _s.round = 0;
    _s.sum = 0;
    _s.joined = 0;
    return function()
    {
        var _s = global.gt_state.s;
        repeat (5)
        {
            // one after the other: browsers and the others disagree about which argument of a function comes first
            var _a = gt_dice(_s, 6), _b = (_a + 1 + gt_dice(_s, 5)) mod 6, _what = gt_dice(_s, 10);
            var _edge_a = gt_dice(_s, 4), _edge_b = gt_dice(_s, 4), _part_a = (2 + gt_dice(_s, 7)) / 10, _part_b = (2 + gt_dice(_s, 7)) / 10;
            if (_what == 0) pinch_screens_test_do(_a, 0);
            else gt_pinch(_a, _edge_a, _b, _edge_b, _part_a, _part_b);
            pinch_screens_test_advance(6000);
            // each field's devices agree on it
            var _good = true, _words = "";
            for (var _i = 0; _i < 6; _i++)
            {
                var _f = pinch_screens_test_get_field(_i), _w = gt_words(_f);
                _words += _w;
                _s.joined += array_length(_f.screens) > 1;
                for (var _k = 0; _k < 6; _k++) if (gt_find(_f, pinch_screens_test_get_device(_k)) != undefined && gt_words(pinch_screens_test_get_field(_k)) != _w) _good = false;
            }
            gt_ok(_good, $"round {_s.round}: {_words}");
            for (var _i = 1; _i <= string_length(_words); _i++) _s.sum = (_s.sum * 31 + string_ord_at(_words, _i)) mod 1000003;
            _s.round++;
        }
        if (_s.round < 40) return false;
        gt_ok(_s.joined > 60, $"{_s.joined} of 240 were in a field");
        gt_same(_s.sum, 486387, "checksum");
        return true;
    };
}
function gt_dice(_s, _n)
{
    _s.seed = (_s.seed * 1103 + 12345) mod 1000003;
    return (_s.seed div 7) mod _n;
}

function gt_callbacks()
{
    gt_world(1);
    return gt_steps([function()
    {
        pinch_screens_clear_callback();
        global.gt_state.events = [];
        gt_pinch(0, PinchScreensEdge.Right, 1, PinchScreensEdge.Left);
    }, function()
    {
        gt_same(array_length(global.gt_state.events), 0, "no callback, no events");
        gt_listen();
        pinch_screens_leave();
    }, function() { gt_same(gt_types(), "P", "a new callback"); }]);
}

/// This device with a real clock and a real network, which never leaves the computer
function gt_real()
{
    var _web = os_browser != browser_not_a_browser, _not = PinchScreensError.NotSupported;
    gt_code(pinch_screens_set_size(1280, 720, 0), PinchScreensError.Ok, "size");
    if (_web)
    {
        gt_code(pinch_screens_start("real", "me", PinchScreensNetwork.Local), _not, "a browser has no local network");
        gt_code(pinch_screens_start("real", "me", PinchScreensNetwork.ThisComputer), _not, "nor the computer's");
        gt_same(pinch_screens_is_started(), false, "not started");
        gt_code(pinch_screens_start("real", "me", PinchScreensNetwork.Game), PinchScreensError.Ok, "but the game's connection");
    }
    else
    {
        repeat (3) gt_code(pinch_screens_start("real", "me", PinchScreensNetwork.ThisComputer), PinchScreensError.Ok, "start, and start again");
    }
    gt_same(pinch_screens_is_started(), true, "started");
    var _f = pinch_screens_get_field(), _i = pinch_screens_get_screen();
    gt_same(array_length(_f.screens), 1, "one screen");
    gt_near(_f.width, 1280 / _i.pixels_per_mm, 0.1, "its width in mm");
    global.gt_state.s.time = pinch_screens_get_time();
    global.gt_state.s.real = current_time;
    return function()
    {
        var _s = global.gt_state.s;
        if (current_time - _s.real < 500) return false;
        gt_near(pinch_screens_get_time() - _s.time, current_time - _s.real, 60, "the clock runs");
        return true;
    };
}

/// pinch_screens_touch in real time: a swipe nobody answers, then the same with two fingers
function gt_real_touch()
{
    var _s = global.gt_state.s;
    gt_listen();
    _s.from = current_time;
    _s.phase = 0;
    pinch_screens_touch(0, 700, 360, true);
    return function()
    {
        var _s = global.gt_state.s, _t = current_time - _s.from;
        if (_s.phase == 0)
        {
            if (_t < 200) { pinch_screens_touch(0, 700 + 570 * _t / 200, 360, true); return false; }
            pinch_screens_touch(0, 1270, 360, true);
            pinch_screens_touch(0, 1270, 360, false);
            _s.phase = 1;
        }
        if (_t < 1400) return false;
        gt_same(gt_types(), "SR", "a swipe, and nobody was there");
        gt_same(gt_event(PinchScreensEventType.Swipe).edge, PinchScreensEdge.Right, "edge");
        gt_near(gt_event(PinchScreensEventType.Swipe).position, 360, 2, "position");
        gt_same(gt_event(PinchScreensEventType.Refused).reason, PinchScreensReason.NoPartner, "reason");
        return true;
    };
}

/// pinch_screens_join_side: a button instead of a swipe is a swipe to the middle of that edge
function gt_join_side()
{
    var _s = global.gt_state.s;
    gt_listen();
    _s.from = current_time;
    gt_code(pinch_screens_join_side(PinchScreensEdge.Left, 1280, 720), PinchScreensError.Ok, "join left");
    gt_same(pinch_screens_join_side(7, 1280, 720), PinchScreensError.InvalidArgument, "edge 7"); // a GML helper: no error text of the extension
    return function()
    {
        var _s = global.gt_state.s;
        if (current_time - _s.from < 1400) return false;
        gt_same(gt_types(), "SR", "a swipe, and nobody was there");
        gt_same(gt_event(PinchScreensEventType.Swipe).edge, PinchScreensEdge.Left, "edge");
        gt_near(gt_event(PinchScreensEventType.Swipe).position, 360, 2, "the middle of the edge");
        gt_same(gt_event(PinchScreensEventType.Refused).reason, PinchScreensReason.NoPartner, "reason");
        return true;
    };
}

function gt_end()
{
    pinch_screens_stop();
    pinch_screens_stop();
    gt_same(pinch_screens_is_started(), false, "stopped");
    gt_same(pinch_screens_get_count(), 1, "alone");
    gt_listen();
    return gt_steps([function() { gt_same(gt_types(), "", "no events after the end"); pinch_screens_clear_callback(); }]);
}

/// The pages Train, Dragon and Air hockey: the real engine joins all their devices, and there is a picture
function gt_page(_s, _name)
{
    var _t = global.gt_state, _n = 0, _from = get_timer(), _all = {}, _last, _far = 0;
    _t.part = "page " + _name;
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    while (_s.joined_count() < _s.count && _n++ < 1500) _s.play();
    gt_same(_s.joined_count(), _s.count, "devices of the page that joined");
    gt_same(gt_count(0), _s.count, "screens of the first one's field");
    gt_same(gt_count(_s.count - 1), _s.count, "screens of the last one's field");
    if (_name == "Train")
    {
        _last = _s.count - 1;
        _s.take(_last);
        repeat (90) _s.play();
        gt_same(_s.is_joined(_last), false, "taken away");
        gt_same(_s.joined_count(), _s.count - 1, "the others stay together");
        _s.bring(_last);
        for (_n = 0; _n < 400 && !_s.is_joined(_last); _n++) _s.play();
        gt_same(_s.joined_count(), _s.count, "pinched again");
    }
    else repeat (600)
    {
        _s.play();
        if (_name == "Air hockey") for (var _i = 0; _i < 3; _i++) _far = max(_far, abs(_s.pucks[_i].x) - _s.W, abs(_s.pucks[_i].y) - _s.H);
    }
    if (_name == "Air hockey")
    {
        gt_ok(_far <= 0, $"a puck left the field by {_far}");
        gt_ok(_s.goals[0] + _s.goals[1] > 0, "no goal in ten seconds");
    }
    _s.fine = 20;
    _s.draw(640, 360);
    for (var _y = 20; _y < 360; _y += 40) for (var _x = 20; _x < 640; _x += 40) _all[$ "c" + string(surface_getpixel(_s.surfaces[5], _x, _y))] = 1;
    gt_ok(variable_struct_names_count(_all) > 30, $"only {variable_struct_names_count(_all)} colours in the picture");
    gt_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _from) div 1000} ms");
    _t.part = "";
}

// ------------------------------------------------------------------------------------------------ two windows test each other

/// GMPINCHSCREENS_TWO = A or B (or the argument -two=A). With GMPINCHSCREENS_NET = lan the packets go over the network (only in a closed
/// one!), with = game over the game's own UDP connection; otherwise over the extension's, on this computer
function gt_word(_name)
{
    var _v = environment_get_variable("GMPINCHSCREENS_" + string_upper(_name));
    for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos($"-{_name}=", parameter_string(_i)) == 1) _v = string_delete(parameter_string(_i), 1, string_length(_name) + 2);
    return _v;
}
function gt_role() { return gt_word("two"); }
function gt_two()
{
    var _s = global.gt_state.s, _net = gt_word("net");
    _s.a = gt_role() == "A";
    _s.began = current_time;
    _s.phase = 0;
    _s.swipe = -1;
    _s.heard = 0;
    _s.worst = 0;
    _s.best = 9999;
    _s.frames = 0;
    _s.late = 0;
    _s.last = get_timer();
    global.gt_packets = 0;
    global.gt_packets_most = 0;
    _s.order = true;
    _s.at = 0;
    _s.places = 0;
    _s.where = 0;
    _s.seen = 0;
    _s.socket = -1;
    pinch_screens_set_size(1000, 600, 0);
    pinch_screens_set_pixels_per_mm(10);
    if (_net == "game")
    {
        _s.socket = network_create_socket_ext(network_socket_udp, _s.a ? 41990 : 41991);
        _s.buffer = buffer_create(2048, buffer_grow, 1);
        pinch_screens_set_transport(method(_s, function(_packet)
        {
            buffer_seek(buffer, buffer_seek_start, 0);
            buffer_write(buffer, buffer_string, _packet);
            network_send_udp_raw(socket, "127.0.0.1", a ? 41991 : 41990, buffer, buffer_tell(buffer));
        }));
    }
    gt_code(pinch_screens_start("two windows", gt_role(), _net == "game" ? PinchScreensNetwork.Game : (_net == "lan" ? PinchScreensNetwork.Local : PinchScreensNetwork.ThisComputer)), PinchScreensError.Ok, $"start ({_net})");
    gt_listen();
    return function()
    {
        var _s = global.gt_state.s, _d = pinch_screens_get_devices(), _n = pinch_screens_get_count();
        // how fast this window runs: a slow computer must not look like a slow connection
        var _frame = (get_timer() - _s.last) / 1000;
        _s.last = get_timer();
        _s.frames++;
        _s.late = max(_s.late, _frame);
        global.gt_packets_most = max(global.gt_packets_most, global.gt_packets);
        global.gt_packets = 0;
        if (_s.phase < 5 && current_time - _s.began > 40000)
        {
            gt_ok(false, $"phase {_s.phase} never ended: {_d}");
            pinch_screens_stop();
            return true;
        }
        // what came in
        var _e = global.gt_state.events;
        for (; _s.at < array_length(_e); _s.at++)
        {
            if (_e[_s.at].type != PinchScreensEventType.Message) continue;
            var _m = json_parse(_e[_s.at].text);
            if (_m[0] != _s.heard++) _s.order = false;
            // the same moment by both clocks, and where a thing that moves by the clock is. The message needs a moment too
            var _apart = abs(pinch_screens_get_time() - _m[1]);
            _s.worst = max(_s.worst, _apart);
            _s.best = min(_s.best, _apart);
        }
        switch (_s.phase)
        {
            case 0: // the other window is there, and the clocks are known
                if (array_length(_d) == 0 || _d[0].ping <= 0) break;
                gt_same(array_length(_d), 1, "one other window");
                gt_same(_d[0].name, _s.a ? "B" : "A", "its name");
                _s.phase = 1;
                break;
            case 1: // both begin at the same moment of the lower one's clock
                if (_n == 2) { _s.phase = 2; _s.ms = current_time; break; }
                var _lead = pinch_screens_get_time() + (_d[0].device < pinch_screens_get_device() ? _d[0].clock : 0), _t = _lead mod 3000, _k = _lead div 3000;
                if (_t < 200 && _s.seen != _k) { _s.swipe = _k; _s.seen = _k; }
                if (_s.swipe != _k) break;
                var _part = min(1, _t / 200), _x = _s.a ? 600 + 390 * _part : 400 - 390 * _part;
                pinch_screens_touch(0, _x, _s.a ? 200 : 400, true);
                if (_t >= 200) { pinch_screens_touch(0, _x, _s.a ? 200 : 400, false); _s.swipe = -1; }
                break;
            case 2:
                if (current_time - _s.ms < 300) break;
                var _f = pinch_screens_get_field(), _me = pinch_screens_my_screen(_f);
                gt_near(_f.width, 208, 0.2, "width");
                gt_near(_f.height, 80, 1, "height");
                gt_near(_me.x, _s.a ? 0 : 108, 0.2, "my x");
                gt_near(_me.y, _s.a ? 20 : 0, 1, "my y");
                gt_same(_f.host, min(pinch_screens_get_device(), _d[0].device), "host");
                for (var _i = 0; _i < 50; _i++) gt_code(pinch_screens_send($"[{_i},{pinch_screens_get_time()}]", 0), PinchScreensError.Ok, "send");
                _s.phase = 3;
                break;
            case 3:
                if (_s.heard < 50) break;
                gt_ok(_s.order, "50 messages in order");
                // Messages are read once a frame, and 50 at once need 4 trips there and back. At 60 frames a second: 82 and 1000 ms
                var _average = (current_time - _s.began) / _s.frames;
                gt_log($"  frames: {_average} ms on average, the longest {_s.late} ms. Most packets in one frame: {global.gt_packets_most}");
                gt_log($"  a message, and the difference of the clocks: {_s.best} to {_s.worst} ms for 50 at once. Ping {_d[0].ping} ms, clock {_d[0].clock} ms");
                gt_ok(_s.best < 40 + _average * 2.5, $"the quickest took {_s.best} ms");
                gt_ok(_s.worst < 800 + _average * 12, $"the slowest {_s.worst} ms");
                _s.phase = 4;
                _s.ms = current_time;
                break;
            case 4: // A leaves, B sees it
                if (current_time - _s.ms < 1500) break;
                if (_s.a) pinch_screens_leave();
                if (_n > 1) break;
                gt_ok(gt_event(PinchScreensEventType.Parted).device == _d[0].device, "parted");
                gt_same(gt_event(PinchScreensEventType.Joined).edge, _s.a ? PinchScreensEdge.Right : PinchScreensEdge.Left, "my edge");
                _s.phase = 5;
                _s.ms = current_time;
                break;
            case 5: // B ends first, and A is told at once
                if (current_time - _s.ms < 1500) break;
                if (!_s.a) { pinch_screens_stop(); return true; }
                if (array_length(_d) > 0 && current_time - _s.ms < 6000) break;
                gt_same(array_length(_d), 0, "the other window closed");
                gt_ok(current_time - _s.ms < 4500, "and said so");
                pinch_screens_stop();
                return true;
        }
        return false;
    };
}
