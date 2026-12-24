// GMPinchScreens: the everyday functions in GML. Free to change.
//
//     Step:      pinch_screens_update();
//     Draw GUI:  pinch_screens_draw_begin();
//                draw_circle(ball_x, ball_y, 6, false);     // mm in the field: each phone shows its own part
//                pinch_screens_draw_end();

/// Once a step: tells the extension the size of the screen and the fingers, and reads the field.
/// The GUI layer must cover the whole window without stretching: display_set_gui_maximise(), or a GUI size of the window's shape
function pinch_screens_update()
{
    var _s = __pinch_screens_state(), _w = display_get_gui_width(), _h = display_get_gui_height(), _window = window_get_width();
    if (_w != _s.w || _h != _s.h || _window != _s.window)
    {
        if (pinch_screens_set_size(_w, _h, _window) == PinchScreensError.Ok)
        {
            _s.w = _w;
            _s.h = _h;
            _s.window = _window;
        }
    }
    _s.scale = pinch_screens_get_screen().pixels_per_mm;
    if (!pinch_screens_is_started()) return;
    for (var _i = 0; _i < 5; _i++)
    {
        var _down = device_mouse_check_button(_i, mb_left);
        if (!_down && !_s.fingers[_i]) continue;
        _s.fingers[_i] = _down;
        pinch_screens_touch(_i, device_mouse_x_to_gui(_i), device_mouse_y_to_gui(_i), _down);
    }
    _s.field = pinch_screens_get_field();
}
/// The easy join, without a swipe: the player presses a button for the edge that touches the other device (on the left phone
/// the right edge, on the right phone the left edge), on both within the pinch window (pinch_screens_set_window). The two
/// devices are then joined side by side, centred on each other. It is an instant straight swipe from the middle of the
/// screen to that edge, made with finger 9 (GameMaker's own fingers are 0 to 4), so it is matched like any swipe.
/// Call it when no finger is down, e.g. when the button is released. _w, _h: the GUI size given to pinch_screens_update
function pinch_screens_join_side(_edge, _w = display_get_gui_width(), _h = display_get_gui_height())
{
    var _x0 = _w / 2, _y0 = _h / 2, _x1 = _x0, _y1 = _y0;
    switch (_edge)
    {
        case PinchScreensEdge.Right: _x1 = _w; break;
        case PinchScreensEdge.Left: _x1 = 0; break;
        case PinchScreensEdge.Top: _y1 = 0; break;
        case PinchScreensEdge.Bottom: _y1 = _h; break;
        default: return PinchScreensError.InvalidArgument;
    }
    for (var _i = 0; _i <= 8; _i++)
    {
        var _r = pinch_screens_touch(9, lerp(_x0, _x1, _i / 8), lerp(_y0, _y1, _i / 8), true);
        if (_r != PinchScreensError.Ok) return _r;
    }
    return pinch_screens_touch(9, _x1, _y1, false);
}
/// What pinch_screens_update read: the PinchScreensField, without asking again
function pinch_screens_field() { return __pinch_screens_state().field; }
/// This device's PinchScreensScreen in it, or undefined
function pinch_screens_my_screen(_field = undefined)
{
    _field ??= pinch_screens_field();
    for (var _i = 0; _i < array_length(_field.screens); _i++) if (_field.screens[_i].is_me) return _field.screens[_i];
    return undefined;
}

/// From here on x and y are mm in the field
function pinch_screens_draw_begin()
{
    var _s = __pinch_screens_state(), _me = pinch_screens_my_screen();
    _s.matrix = matrix_get(matrix_world);
    if (_me != undefined) matrix_set(matrix_world, matrix_multiply(pinch_screens_matrix(_me, _s.scale), _s.matrix));
}
function pinch_screens_draw_end() { matrix_set(matrix_world, __pinch_screens_state().matrix); }
/// The matrix that brings mm of the field to the pixels of a screen
function pinch_screens_matrix(_screen, _scale)
{
    var _c = __pinch_screens_corner(_screen);
    return [_c.ux * _scale, _c.vx * _scale, 0, 0,
            _c.uy * _scale, _c.vy * _scale, 0, 0,
            0, 0, 1, 0,
            -(_c.x * _c.ux + _c.y * _c.uy) * _scale, -(_c.x * _c.vx + _c.y * _c.vy) * _scale, 0, 1];
}

/// A point on this screen (GUI pixels) as { x, y } in the field
function pinch_screens_to_field(_x, _y, _screen = pinch_screens_my_screen(), _scale = __pinch_screens_state().scale)
{
    if (_screen == undefined || _scale <= 0) return { x: 0, y: 0 };
    var _c = __pinch_screens_corner(_screen);
    return { x: _c.x + (_x * _c.ux + _y * _c.vx) / _scale, y: _c.y + (_x * _c.uy + _y * _c.vy) / _scale };
}
/// A point of the field as { x, y } on this screen (GUI pixels). It can lie outside: then another screen shows it
function pinch_screens_to_screen(_x, _y, _screen = pinch_screens_my_screen(), _scale = __pinch_screens_state().scale)
{
    if (_screen == undefined) return { x: 0, y: 0 };
    var _c = __pinch_screens_corner(_screen), _a = _x - _c.x, _b = _y - _c.y;
    return { x: (_a * _c.ux + _b * _c.uy) * _scale, y: (_a * _c.vx + _b * _c.vy) * _scale };
}
/// The PinchScreensScreen that shows this point of the field, or undefined (between two screens, or outside)
function pinch_screens_at(_x, _y, _field = pinch_screens_field())
{
    for (var _i = 0; _i < array_length(_field.screens); _i++)
    {
        var _s = _field.screens[_i];
        if (_x >= _s.x && _y >= _s.y && _x < _s.x + _s.width && _y < _s.y + _s.height) return _s;
    }
    return undefined;
}

function __pinch_screens_state()
{
    static _state = { w: 0, h: 0, window: 0, scale: 1, fingers: array_create(5, false), matrix: matrix_build_identity(), field: { width: 0, height: 0, host: 0, version: -1, screens: [] } };
    return _state;
}
/// Where the screen's own left top corner lies in the field, and where its x (u) and y (v) point
function __pinch_screens_corner(_s)
{
    switch (_s.angle)
    {
        case 90: return { x: _s.x, y: _s.y + _s.height, ux: 0, uy: -1, vx: 1, vy: 0 };
        case 180: return { x: _s.x + _s.width, y: _s.y + _s.height, ux: -1, uy: 0, vx: 0, vy: -1 };
        case 270: return { x: _s.x + _s.width, y: _s.y, ux: 0, uy: 1, vx: -1, vy: 0 };
    }
    return { x: _s.x, y: _s.y, ux: 1, uy: 0, vx: 0, vy: 1 };
}
