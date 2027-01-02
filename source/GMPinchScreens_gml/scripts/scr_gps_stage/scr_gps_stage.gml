// The demo's tables: several made-up devices that the extension joins, and a small 3D world that runs on all of them. Used by the pages
// Train, Dragon and Air hockey (scr_gps_train, scr_gps_dragon, scr_gps_hockey). Everything is made here in code.
// One unit is 1 cm: x to the right, y towards the viewer, z up; the glass of the devices lies at z = 0.
//
// What is real: the joining. Each made-up device has its own copy of the extension's engine, and draws the world with the place that
// its own pinch_screens field gives it, by its own clock. What is made up: the devices, their network and the fingers, by
// pinch_screens_test_...; and each screen draws the world for the eye of the page's camera, so that it looks like a deep box under the glass.

// what a thing is made of: the alpha of its colour (shd_gps_stage)
#macro GPS_PLAIN 255
#macro GPS_LIGHT 250
#macro GPS_GRASS 245
#macro GPS_GRAVEL 240
#macro GPS_TABLE 235
#macro GPS_ROOF 230
#macro GPS_WATER 225
#macro GPS_CLOUD 220
#macro GPS_SCALES 215
#macro GPS_LEAF 210
#macro GPS_METAL 205
#macro GPS_RINK 200
#macro GPS_RUBBER 195
#macro GPS_BEZEL 0.35           // the frame around a screen, cm

/// A shape made of boxes, balls and tubes
function gps_shape() constructor {
    static format = undefined;
    if (is_undefined(format)) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        format = vertex_format_end();
    }
    b = vertex_create_buffer();
    vertex_begin(b, format);

    px_ = 0; py_ = 0; pz_ = 0; c_ = 1; s_ = 0; k_ = 1;
    /// Where the next pieces stand, how they are turned (degrees) and how big they are
    static at = function(xx = 0, yy = 0, zz = 0, turned = 0, size = 1) {
        px_ = xx; py_ = yy; pz_ = zz; c_ = dcos(turned); s_ = -dsin(turned); k_ = size;
        return self;
    };
    static dot_ = function(px, py, pz, nx, ny, nz, colour, mat) {
        vertex_position_3d(b, px_ + (px * c_ - py * s_) * k_, py_ + (px * s_ + py * c_) * k_, pz_ + pz * k_);
        vertex_normal(b, nx * c_ - ny * s_, nx * s_ + ny * c_, nz);
        vertex_colour(b, colour, mat / 255);
    };
    /// Four corners, in the order of a Z
    static flat = function(a, c, d, e, n, colour, mat = GPS_PLAIN) {
        dot_(a[0], a[1], a[2], n[0], n[1], n[2], colour, mat); dot_(c[0], c[1], c[2], n[0], n[1], n[2], colour, mat); dot_(d[0], d[1], d[2], n[0], n[1], n[2], colour, mat);
        dot_(d[0], d[1], d[2], n[0], n[1], n[2], colour, mat); dot_(c[0], c[1], c[2], n[0], n[1], n[2], colour, mat); dot_(e[0], e[1], e[2], n[0], n[1], n[2], colour, mat);
        return self;
    };
    /// A box from its middle on the floor. thin: how much smaller its top is
    static box = function(xx, yy, z0, w, d, h, colour, mat = GPS_PLAIN, thin = 0) {
        var x0 = xx - w / 2, x1 = xx + w / 2, y0 = yy - d / 2, y1 = yy + d / 2, z1 = z0 + h, t = thin * min(w, d) / 2, u0 = x0 + t, u1 = x1 - t, v0 = y0 + t, v1 = y1 - t;
        flat([u0, v0, z1], [u1, v0, z1], [u0, v1, z1], [u1, v1, z1], [0, 0, 1], colour, mat);
        flat([u0, v1, z1], [u1, v1, z1], [x0, y1, z0], [x1, y1, z0], [0, 1, 0], colour, mat);
        flat([u0, v0, z1], [u1, v0, z1], [x0, y0, z0], [x1, y0, z0], [0, -1, 0], colour, mat);
        flat([u1, v0, z1], [u1, v1, z1], [x1, y0, z0], [x1, y1, z0], [1, 0, 0], colour, mat);
        flat([u0, v0, z1], [u0, v1, z1], [x0, y0, z0], [x0, y1, z0], [-1, 0, 0], colour, mat);
        return self;
    };
    static ball = function(xx, yy, zz, rx, ry, rz, colour, mat = GPS_PLAIN, sides = 14) {
        var rows = max(4, sides div 2), i, j, k, p = [];
        for (j = 0; j <= rows; j++) for (i = 0; i <= sides; i++) {
            var a = i * 360 / sides, e = -90 + j * 180 / rows, cx = dcos(a) * dcos(e), cy = dsin(a) * dcos(e), cz = dsin(e), nx = cx / rx, ny = cy / ry, nz = cz / rz, l = sqrt(nx * nx + ny * ny + nz * nz);
            p[j * (sides + 1) + i] = [xx + cx * rx, yy + cy * ry, zz + cz * rz, nx / l, ny / l, nz / l];
        }
        for (j = 0; j < rows; j++) for (i = 0; i < sides; i++) {
            k = j * (sides + 1) + i;
            net(p[k], p[k + 1], p[k + sides + 1], p[k + sides + 2], colour, mat);
        }
        return self;
    };
    static net = function(a, c, d, e, colour, mat) {
        dot_(a[0], a[1], a[2], a[3], a[4], a[5], colour, mat); dot_(c[0], c[1], c[2], c[3], c[4], c[5], colour, mat); dot_(d[0], d[1], d[2], d[3], d[4], d[5], colour, mat);
        dot_(d[0], d[1], d[2], d[3], d[4], d[5], colour, mat); dot_(c[0], c[1], c[2], c[3], c[4], c[5], colour, mat); dot_(e[0], e[1], e[2], e[3], e[4], e[5], colour, mat);
    };
    /// From one point to another, with a radius at each end
    static tube = function(x0, y0, z0, r0, x1, y1, z1, r1, colour, mat = GPS_PLAIN, sides = 12, closed = true) {
        var dx = x1 - x0, dy = y1 - y0, dz = z1 - z0, l = max(0.0001, sqrt(dx * dx + dy * dy + dz * dz)), ux, uy, uz, vx, vy, vz, i, q = [], s = (r0 - r1) / l;
        dx /= l; dy /= l; dz /= l;
        if (abs(dz) < 0.9) { ux = -dy; uy = dx; uz = 0; } else { ux = 1; uy = 0; uz = -dx / dz; }
        l = sqrt(ux * ux + uy * uy + uz * uz);
        ux /= l; uy /= l; uz /= l;
        vx = dy * uz - dz * uy; vy = dz * ux - dx * uz; vz = dx * uy - dy * ux;
        for (i = 0; i <= sides; i++) {
            var c = dcos(i * 360 / sides), n = dsin(i * 360 / sides), ox = ux * c + vx * n, oy = uy * c + vy * n, oz = uz * c + vz * n, k = 1 / sqrt(1 + s * s);
            q[i * 2] = [x0 + ox * r0, y0 + oy * r0, z0 + oz * r0, (ox + dx * s) * k, (oy + dy * s) * k, (oz + dz * s) * k];
            q[i * 2 + 1] = [x1 + ox * r1, y1 + oy * r1, z1 + oz * r1, (ox + dx * s) * k, (oy + dy * s) * k, (oz + dz * s) * k];
        }
        for (i = 0; i < sides; i++) {
            net(q[i * 2], q[i * 2 + 2], q[i * 2 + 1], q[i * 2 + 3], colour, mat);
            if (!closed) continue;
            var a = q[i * 2 + 1], e = q[i * 2 + 3], w = q[i * 2], y_ = q[i * 2 + 2];
            dot_(x1, y1, z1, dx, dy, dz, colour, mat); dot_(a[0], a[1], a[2], dx, dy, dz, colour, mat); dot_(e[0], e[1], e[2], dx, dy, dz, colour, mat);
            dot_(x0, y0, z0, -dx, -dy, -dz, colour, mat); dot_(w[0], w[1], w[2], -dx, -dy, -dz, colour, mat); dot_(y_[0], y_[1], y_[2], -dx, -dy, -dz, colour, mat);
        }
        return self;
    };
    /// A rough stone
    static rock = function(xx, yy, zz, r, tall, colour, seed, mat = GPS_PLAIN) {
        var i, j, k, sides = 7, p = [];
        for (j = 0; j <= 4; j++) for (i = 0; i <= sides; i++) {
            var a = (i mod sides) * 360 / sides + j * 20, e = -90 + j * 45, w = 0.78 + 0.34 * frac(abs(sin((i mod sides) * 12.9 + j * 78.2 + seed * 3.7)) * 437.5);
            p[j * (sides + 1) + i] = [xx + dcos(a) * dcos(e) * r * w, yy + dsin(a) * dcos(e) * r * w, zz + dsin(e) * r * tall * (j == 4 ? 0.9 : w)];
        }
        for (j = 0; j < 4; j++) for (i = 0; i < sides; i++) {
            k = j * (sides + 1) + i;
            facet(p[k], p[k + 1], p[k + sides + 1], colour, mat);
            facet(p[k + sides + 1], p[k + 1], p[k + sides + 2], colour, mat);
        }
        return self;
    };
    static facet = function(a, c, d, colour, mat = GPS_PLAIN) {
        var ax = c[0] - a[0], ay = c[1] - a[1], az = c[2] - a[2], bx = d[0] - a[0], by = d[1] - a[1], bz = d[2] - a[2], nx = ay * bz - az * by, ny = az * bx - ax * bz, nz = ax * by - ay * bx, l = sqrt(nx * nx + ny * ny + nz * nz);
        if (l < 0.000001) return self;
        nx /= l; ny /= l; nz /= l;
        dot_(a[0], a[1], a[2], nx, ny, nz, colour, mat); dot_(c[0], c[1], c[2], nx, ny, nz, colour, mat); dot_(d[0], d[1], d[2], nx, ny, nz, colour, mat);
        return self;
    };
    static done = function() {
        vertex_end(b);
        vertex_freeze(b);
        return b;
    };
}

// ---- where things are: x axis = where it looks ---------------------------------------------------------------------

/// At a place, looking along (fx, fy), this big
function gps_at(xx, yy, zz, fx = 1, fy = 0, size = 1, sy = undefined, sz = undefined) {
    if (is_undefined(sy)) sy = size;
    if (is_undefined(sz)) sz = size;
    return [fx * size, fy * size, 0, 0, -fy * sy, fx * sy, 0, 0, 0, 0, sz, 0, xx, yy, zz, 1];
}
/// A joint at a place: turned in its own up-and-forward plane (pitch, up is more), then sideways (yaw) and around itself (roll)
function gps_joint(xx, yy, zz, pitch, yaw = 0, roll = 0, size = 1) {
    var cp = dcos(pitch), sp = dsin(pitch), cy = dcos(yaw), sy = dsin(yaw), cr = dcos(roll), sr = dsin(roll);
    var ax = cp * cy, ay = cp * sy, az = sp, bx = -sy, by = cy, bz = 0, ux = -sp * cy, uy = -sp * sy, uz = cp;
    return [ax * size, ay * size, az * size, 0, (bx * cr + ux * sr) * size, (by * cr + uy * sr) * size, (bz * cr + uz * sr) * size, 0,
        (ux * cr - bx * sr) * size, (uy * cr - by * sr) * size, (uz * cr - bz * sr) * size, 0, xx, yy, zz, 1];
}
/// The x axis from one point to another, as long as the way
function gps_between(x0, y0, z0, x1, y1, z1, thick = 1) {
    var dx = x1 - x0, dy = y1 - y0, dz = z1 - z0, l = max(0.0001, sqrt(dx * dx + dy * dy + dz * dz)), h = max(0.0001, sqrt(dx * dx + dy * dy)), sx = -dy / h, sy = dx / h;
    var ux = -dz * dx / (l * h), uy = -dz * dy / (l * h), uz = h / l;
    return [dx, dy, dz, 0, sx * thick, sy * thick, 0, 0, ux * thick, uy * thick, uz * thick, 0, x0, y0, z0, 1];
}
function gps_mix(a, b, k) { return [lerp(a[0], b[0], k), lerp(a[1], b[1], k), lerp(a[2], b[2], k)]; }
function gps_soft(k) { k = clamp(k, 0, 1); return k * k * (3 - 2 * k); }

// ---- a table with devices ---------------------------------------------------------------------------------------------

/// sizes: [width, height] of each screen in cm. pinches: [second, device, edge, part of the edge, device, edge, part], one after the other.
/// The first device is this one; the others are made up. joined: begin with all of them together
function GpsTable(sizes_, pinches_, apart_, joined) constructor {
    sizes = sizes_;
    pinches = pinches_;
    apart = apart_;                 // how a device lies before it is pinched: x, y, degrees, from its place
    count = array_length(sizes);
    clock = 0;                      // seconds of the scene
    left = 0;
    film = false;
    hint = "";
    eye = [0, 34, 40];
    at = [0, 0, 0];
    fov = 34;
    roll = 0;
    rng = 4711;
    sparks = [];
    smoke = [];
    lamps = [];                     // in the world: [x, y, z, how far, red, green, blue]
    meshes = [];
    surfaces = array_create(7, -1);
    fine = 110;                     // points of a screen's picture for each cm
    used = 99;                      // seconds since somebody played
    ground = -3;                    // how deep the world's ground lies under the glass
    deep = 26;
    world = { to_sun: [-0.5, -0.35, 0.8], soft: 2.5, sun: [2.2, 2.0, 1.7], sky: [0.42, 0.52, 0.70], low: [0.22, 0.20, 0.16], far: [0.5, 0.6, 0.7], clear_: 900, fog: 0, middle: [0, 0, -2], wide: 38, window: 0 };
    room_ = { to_sun: [-0.62, -0.50, 0.80], soft: 4.5, sun: [2.1, 1.75, 1.35], sky: [0.27, 0.31, 0.40], low: [0.14, 0.11, 0.09], far: [0.05, 0.045, 0.05], clear_: 75, fog: 0.02, middle: [0, 0, 0], wide: 60, window: 1 };
    glow = [0.10, 0.20, 0.10];      // the light of the screens on the table
    look = { glow: 0.9, blur: 0.75, sharp: 0.52, edge: 0.55, pane: 1, flash: [1, 1, 1, 0] };
    bright = 1;
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_custom(vertex_type_float3, vertex_usage_texcoord);
    spark_format = vertex_format_end();
    spark_buffer = vertex_create_buffer();

    static keep = function(shape) {
        var b = shape.done();
        array_push(meshes, b);
        return b;
    };
    static dice = function(n = 1) {
        rng = (rng * 16807) mod 2147483647;
        return rng / 2147483647 * n;
    };
    static between = function(a, b) { return a + dice(b - a); };

    // ---- the devices: the extension's own work
    static begin_ = function() {
        pinch_screens_test_start(count - 1, sizes[0][0] * 100, sizes[0][1] * 100, 10);
        for (var i = 1; i < count; i++) pinch_screens_test_screen(i, sizes[i][0] * 100, sizes[i][1] * 100, 10);
        pinch_screens_test_advance(1500);
    };
    /// Where the finger of a pinch begins and ends, in cm from the left top corner of its screen
    static way = function(i, edge, part) {
        var w = sizes[i][0], h = sizes[i][1];
        switch (edge) {
            case PinchScreensEdge.Right: return [w - 4.2, h * part, w - 0.05, h * part];
            case PinchScreensEdge.Left: return [4.2, h * part, 0.05, h * part];
            case PinchScreensEdge.Top: return [w * part, 4.2, w * part, 0.05];
        }
        return [w * part, h - 4.2, w * part, h - 0.05];
    };
    static pinch = function(p) {
        for (var k = 1; k < 7; k += 3) {
            var v = way(p[k], p[k + 1], p[k + 2]);
            pinch_screens_test_swipe(p[k], v[0] * 100, v[1] * 100, v[2] * 100, v[3] * 100, 300, 0);
        }
    };
    /// A device in its own field and the first one in the same field; undefined while it is alone
    static ask = function(i) {
        var f = pinch_screens_test_get_field(i), k, me = undefined, first = undefined, n = pinch_screens_test_get_device(0);
        for (k = 0; k < array_length(f.screens); k++) {
            if (f.screens[k].is_me) me = f.screens[k];
            if (f.screens[k].device == n) first = f.screens[k];
        }
        if (me == undefined || first == undefined) return undefined;
        // measured from the first device, so that nothing moves when the field grows to the left
        return { x: (me.x - first.x) / 10, y: (me.y - first.y) / 10, w: me.width / 10, h: me.height / 10 };
    };
    // one after the other at once, to learn where everything will lie
    begin_();
    for (var i = 0; i < array_length(pinches); i++) { pinch(pinches[i]); pinch_screens_test_advance(1500); }
    places = [];
    box = [1000, 1000, -1000, -1000];
    for (var i = 0; i < count; i++) {
        var q = ask(i);
        q ??= { x: 0, y: 0, w: sizes[i][0], h: sizes[i][1] };
        places[i] = q;
        box = [min(box[0], q.x), min(box[1], q.y), max(box[2], q.x + q.w), max(box[3], q.y + q.h)];
    }
    home = [(box[0] + box[2]) / 2, (box[1] + box[3]) / 2];      // the middle of it all: 0, 0 of the world
    next = array_length(pinches);
    if (joined) for (var i = 0; i < next; i++) pinches[i][0] = -10;      // long done
    else {
        pinch_screens_stop();
        begin_();
        next = 0;
    }
    devices = [];
    for (var i = 0; i < count; i++) {
        var q = places[i];
        devices[i] = { at: [q.x + q.w / 2 - home[0], q.y + q.h / 2 - home[1]], off: joined || i == 0 ? 0 : 1, place: joined ? q : undefined, woke: joined ? 1 : 0, flash: 0, edge: [0, 0], picture: -1, w: q.w, h: q.h, body: undefined, glass: undefined, lay: 0 };
    }
    if (!joined) for (var i = array_length(pinches) - 1; i >= 0; i--) { devices[pinches[i][1]].lay = pinches[i][0] - 1.5; devices[pinches[i][4]].lay = pinches[i][0] - 1.5; }
    asked = 0;
    fingers = [];                   // [x, y, height, degrees it points to]

    static is_joined = function(i) { return devices[i].place != undefined; };
    static joined_count = function() { var n = 0; for (var i = 0; i < count; i++) if (is_joined(i)) n++; return n; };
    /// Where the middle of a device lies on the table now, and how it is turned
    static lies = function(i) {
        var d = devices[i], k = d.off;
        return [d.at[0] + apart[i][0] * k, d.at[1] + apart[i][1] * k, apart[i][2] * k];
    };
    /// The screen that shows a point of the world, -1: none
    static screen_at = function(xx, yy, more = 0) {
        for (var i = 0; i < count; i++) {
            var d = devices[i];
            if (abs(xx - d.at[0]) < d.w / 2 + more && abs(yy - d.at[1]) < d.h / 2 + more) return i;
        }
        return -1;
    };
    /// Takes a device away from the others
    static take = function(i) {
        pinch_screens_test_do(i, 0);
        devices[i].lay = undefined;
    };
    /// Lays it back and pinches it again
    static bring = function(i) {
        for (var k = 0; k < array_length(pinches); k++) if (pinches[k][4] == i) {
            var p = variable_clone(pinches[k]);
            p[0] = clock + 1.6;
            array_push(pinches, p);
            devices[i].lay = clock;
            return;
        }
    };
    /// A tap on one of the outer devices takes it away, another one brings it back
    static tap_devices = function(from) {
        if (film || !mouse_check_button_pressed(mb_left) || next < array_length(pinches)) return;
        var f = finger();
        if (f == undefined) return;
        for (var i = from; i < count; i++) {
            var q = lies(i);
            if (abs(f[0] - q[0]) > devices[i].w / 2 || abs(f[1] - q[1]) > devices[i].h / 2) continue;
            if (is_joined(i)) take(i); else bring(i);
            return;
        }
    };
    /// A camera that follows keys: [second, eye x, y, z, looks at x, y, z, lens]
    static fly = function(keys) {
        var n = array_length(keys), i = 0, k, a, b, c, d, j, v = [];
        while (i < n - 2 && clock > keys[i + 1][0]) i++;
        b = keys[i]; c = keys[min(i + 1, n - 1)]; a = keys[max(i - 1, 0)]; d = keys[min(i + 2, n - 1)];
        k = clamp((clock - b[0]) / max(0.001, c[0] - b[0]), 0, 1);
        for (j = 1; j < 8; j++) {
            // smooth through all of them, also when the times between them differ
            var h = c[0] - b[0], m0 = c[0] == a[0] ? 0 : (c[j] - a[j]) / (c[0] - a[0]) * h, m1 = d[0] == b[0] ? 0 : (d[j] - b[j]) / (d[0] - b[0]) * h;
            v[j] = (2 * k * k * k - 3 * k * k + 1) * b[j] + (k * k * k - 2 * k * k + k) * m0 + (3 * k * k - 2 * k * k * k) * c[j] + (k * k * k - k * k) * m1;
        }
        eye = [v[1], v[2], v[3]];
        at = [v[4], v[5], v[6]];
        fov = v[7];
    };
    /// Called when a device has joined or left
    changed = function(i) {};

    static step_devices = function(dt) {
        pinch_screens_test_advance(dt * 1000);
        var i, d, q, p, v, k, t;
        fingers = [];
        // the next pinch
        for (i = 0; i < array_length(pinches); i++) {
            p = pinches[i];
            t = clock - p[0];
            if (i == next && t >= 0) { pinch(p); next++; }
            if (t < -0.55 || t > 0.95) continue;
            for (k = 1; k < 7; k += 3) {
                v = way(p[k], p[k + 1], p[k + 2]);
                q = lies(p[k]);
                d = devices[p[k]];
                var u = clamp(t / 0.3, 0, 1), up_ = max(0, -t / 0.55) * 3.5 + power(clamp((t - 0.3) / 0.65, 0, 1), 1.5) * 6, xx = q[0] - d.w / 2 + lerp(v[0], v[2], u), yy = q[1] - d.h / 2 + lerp(v[1], v[3], u);
                array_push(fingers, [xx, yy, up_, point_direction(v[0], v[1], v[2], v[3]) + ((p[k + 1] == PinchScreensEdge.Top || p[k + 1] == PinchScreensEdge.Bottom) ? (p[k + 1] == PinchScreensEdge.Top ? 38 : -38) : 0)]);
                d.edge = p[k] == 0 && i > 0 ? d.edge : [v[2] - d.w / 2, v[3] - d.h / 2];
            }
        }
        // what each device knows about its own field: a few are asked each step
        repeat (min(count, 3)) {
            asked = (asked + 1) mod count;
            d = devices[asked];
            q = ask(asked);
            if (asked == 0 && array_length(pinch_screens_get_field().screens) < 2) q = undefined;
            if (q != undefined && d.place == undefined) { d.place = q; d.woke = 0.001; d.flash = 1; d.off = 0; changed(asked); }
            else if (q == undefined && d.place != undefined) { d.place = undefined; changed(asked); }
            else d.place = q;
        }
        for (i = 0; i < count; i++) {
            d = devices[i];
            // somebody lays it down beside the others, or takes it away
            if (d.lay == undefined) d.off = min(1, d.off + dt / 0.8);
            else if (d.off > 0) d.off = clamp(1 - gps_soft((clock - d.lay) / 0.9), 0, d.off);
            d.flash = max(0, d.flash - dt * 1.4);
            d.woke = d.place != undefined ? min(1, d.woke + dt / 1.1) : max(0, d.woke - dt / 0.35);
        }
    };

    // ---- particles: [x, y, z, speed x, y, z, seconds to live, size, grows to, colour, strength, kind, falls, age]
    static spark = function(xx, yy, zz, vx, vy, vz, life, size, grow, colour, strength = 1, kind = 0, falls = 0) {
        if (array_length(sparks) > 1400) return;
        array_push(sparks, [xx, yy, zz, vx, vy, vz, life, size, grow, colour, strength, kind, falls, 0]);
    };
    static puff = function(xx, yy, zz, vx, vy, vz, life, size, grow, colour, strength = 0.5) {
        if (array_length(smoke) > 500) return;
        array_push(smoke, [xx, yy, zz, vx, vy, vz, life, size, grow, colour, strength, 1 + dice(0.99), 0, 0]);
    };
    static move_sparks = function(list, dt) {
        var i, s, n = 0;
        for (i = 0; i < array_length(list); i++) {
            s = list[i];
            s[13] += dt;
            if (s[13] >= s[6]) continue;
            s[5] -= s[12] * dt;
            s[0] += s[3] * dt; s[1] += s[4] * dt; s[2] += s[5] * dt;
            if (s[2] < 0.03 && s[12] > 0) { s[2] = 0.03; s[5] *= -0.35; s[3] *= 0.6; s[4] *= 0.6; }
            list[n] = s;
            n++;
        }
        array_resize(list, n);
    };
    static draw_sparks = function(list, fire) {
        var n = array_length(list), i, s, k, r, a, c, rx, ry, rz, ux, uy, uz, st;
        if (n == 0) return;
        vertex_begin(spark_buffer, spark_format);
        for (i = 0; i < n; i++) {
            s = list[i];
            k = s[13] / s[6];
            r = lerp(s[7], s[8], sqrt(k));
            a = s[10] * min(1, k * 8) * (1 - k);
            c = s[9];
            if (fire && s[11] >= 1) c = k < 0.3 ? merge_colour(#fff0b0, c, k / 0.3) : merge_colour(c, #a01c04, (k - 0.3) / 0.7);
            st = 0;
            if (s[11] == -1) {
                // a streak along its way
                var l = 0.05;
                rx = vx_[0] * r * 0.5; ry = vx_[1] * r * 0.5; rz = vx_[2] * r * 0.5;
                ux = s[3] * l; uy = s[4] * l; uz = s[5] * l;
            } else {
                rx = vx_[0] * r; ry = vx_[1] * r; rz = vx_[2] * r;
                ux = vy_[0] * r; uy = vy_[1] * r; uz = vy_[2] * r;
                st = s[11];
            }
            corner(s[0] - rx + ux, s[1] - ry + uy, s[2] - rz + uz, c, a, 0, 0, st); corner(s[0] + rx + ux, s[1] + ry + uy, s[2] + rz + uz, c, a, 1, 0, st); corner(s[0] - rx - ux, s[1] - ry - uy, s[2] - rz - uz, c, a, 0, 1, st);
            corner(s[0] - rx - ux, s[1] - ry - uy, s[2] - rz - uz, c, a, 0, 1, st); corner(s[0] + rx + ux, s[1] + ry + uy, s[2] + rz + uz, c, a, 1, 0, st); corner(s[0] + rx - ux, s[1] + ry - uy, s[2] + rz - uz, c, a, 1, 1, st);
        }
        vertex_end(spark_buffer);
        shader_set(shd_gps_spark);
        if (fire) gpu_set_blendmode_ext(bm_src_alpha, bm_one); else gpu_set_blendmode(bm_normal);
        vertex_submit(spark_buffer, pr_trianglelist, -1);
        shader_reset();
        gpu_set_blendmode(bm_normal);
    };
    static corner = function(xx, yy, zz, c, a, u, v, kind) {
        vertex_position_3d(spark_buffer, xx, yy, zz);
        vertex_colour(spark_buffer, c, a);
        vertex_float3(spark_buffer, u, v, kind);
    };

    // ---- drawing
    vx_ = [1, 0, 0];        // the camera's right and up
    vy_ = [0, 0, 1];
    vf_ = [0, -1, 0];
    shadow_pass = false;
    texture = -1;
    u_ = {};
    up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1;     // Direct3D and OpenGL draw surfaces the other way round
    drawn = -1;                     // the device whose screen is drawn now, -1: all (for the shadows)
    world_things = function() {};   // the world: once for the shadows, then once for each screen
    table_things = function() {};   // what lies on the table
    static put = function(mesh, where) {
        matrix_set(matrix_world, where);
        vertex_submit(mesh, pr_trianglelist, texture);
    };
    /// Whether something of this size can be seen on the screen that is drawn now
    static near_screen = function(xx, yy, r) {
        if (drawn < 0) return true;
        var d = devices[drawn];
        return abs(xx - d.at[0]) < d.w / 2 + r + 3 && abs(yy - d.at[1]) < d.h / 2 + r + 3;
    };
    static tint = function(colour, k) {
        if (!shadow_pass) shader_set_uniform_f(u_.tint, sqr(colour_get_red(colour) / 255), sqr(colour_get_green(colour) / 255), sqr(colour_get_blue(colour) / 255), k);
    };
    static sway = function(k) { shader_set_uniform_f(u_.mode, shadow_pass ? 1 : 0, up, clock, k); };
    static grow = function(k) { shader_set_uniform_f(u_.grow, ground, k, 0, 0); };
    static canvas = function(i, w, h) {
        if (surface_exists(surfaces[i]) && (surface_get_width(surfaces[i]) != w || surface_get_height(surfaces[i]) != h)) surface_free(surfaces[i]);
        if (!surface_exists(surfaces[i])) surfaces[i] = surface_create(w, h);
        return surfaces[i];
    };
    static colour_of = function(c) { return make_colour_rgb(255 * sqrt(clamp(c[0] * 0.33, 0, 1)), 255 * sqrt(clamp(c[1] * 0.33, 0, 1)), 255 * sqrt(clamp(c[2] * 0.33, 0, 1))); };
    /// One pass. L: the light. shade: the shadow picture. view, projection: undefined for the shadows
    static pass = function(things, L, shade, target, size, eye_, view, projection, lights) {
        var s = shd_gps_stage, d = L.to_sun, l = sqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]), lx, i, lamp = array_create(32, 0), shine = array_create(32, 0);
        d = [d[0] / l, d[1] / l, d[2] / l];
        lx = sqrt(d[0] * d[0] + d[1] * d[1]);
        var side = lx < 0.001 ? [1, 0, 0] : [-d[1] / lx, d[0] / lx, 0], top = [d[1] * side[2] - d[2] * side[1], d[2] * side[0] - d[0] * side[2], d[0] * side[1] - d[1] * side[0]];
        shadow_pass = view == undefined;
        u_ = { mode: shader_get_uniform(s, "u_mode"), what: shader_get_uniform(s, "u_what"), tint: shader_get_uniform(s, "u_tint"), grow: shader_get_uniform(s, "u_grow") };
        for (i = 0; i < min(8, array_length(lights)); i++) {
            l = lights[i];
            lamp[i * 4] = l[0]; lamp[i * 4 + 1] = l[1]; lamp[i * 4 + 2] = l[2]; lamp[i * 4 + 3] = l[3];
            shine[i * 4] = l[4]; shine[i * 4 + 1] = l[5]; shine[i * 4 + 2] = l[6];
        }
        gpu_set_blendenable(false);
        gpu_set_tex_filter(false);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        surface_set_target(target);
        draw_clear(shadow_pass ? c_white : colour_of(L.far));
        if (!shadow_pass) { matrix_set(matrix_projection, projection); matrix_set(matrix_view, view); }
        shader_set(s);
        texture = shadow_pass ? -1 : surface_get_texture(shade);
        shader_set_uniform_f(u_.what, shadow_pass ? 1 : 0, clock, size, L == world ? ground : -0.8);
        sway(0);
        shader_set_uniform_f(u_.grow, 0, 1, 0, 0);
        shader_set_uniform_f(shader_get_uniform(s, "u_side"), side[0], side[1], side[2], 0);
        shader_set_uniform_f(shader_get_uniform(s, "u_top"), top[0], top[1], top[2], 0);
        shader_set_uniform_f(shader_get_uniform(s, "u_away"), -d[0], -d[1], -d[2], 0);
        shader_set_uniform_f(shader_get_uniform(s, "u_middle"), L.middle[0], L.middle[1], L.middle[2], L.wide);
        shader_set_uniform_f(shader_get_uniform(s, "u_eye"), eye_[0], eye_[1], eye_[2], L.clear_);
        shader_set_uniform_f(shader_get_uniform(s, "u_dir"), d[0], d[1], d[2], L.soft * size / 2048);
        shader_set_uniform_f(shader_get_uniform(s, "u_sun"), L.sun[0], L.sun[1], L.sun[2], L.window);
        shader_set_uniform_f(shader_get_uniform(s, "u_sky"), L.sky[0], L.sky[1], L.sky[2], L.fog);
        shader_set_uniform_f(shader_get_uniform(s, "u_low"), L.low[0], L.low[1], L.low[2], 0);
        shader_set_uniform_f(shader_get_uniform(s, "u_far"), L.far[0], L.far[1], L.far[2], 0);
        shader_set_uniform_f(u_.tint, 0, 0, 0, 0);
        shader_set_uniform_f_array(shader_get_uniform(s, "u_lamp"), lamp);
        shader_set_uniform_f_array(shader_get_uniform(s, "u_shine"), shine);
        things();
        shader_reset();
    };
    /// What a device shows: the world, seen from the camera's eye through the window that its screen is
    static draw_screen = function(i) {
        var d = devices[i], w = round(d.w * fine), h = round(d.h * fine), place = lies(i), e = [eye[0] - place[0] + d.at[0], eye[1] - place[1] + d.at[1], eye[2]], q = d.place, n, f = e[2] + deep, xx, yy;
        q ??= places[i];
        xx = q.x - home[0];
        yy = q.y - home[1];
        n = e[2] * 0.45;
        if (surface_exists(d.picture) && surface_get_width(d.picture) != w) surface_free(d.picture);
        if (!surface_exists(d.picture)) d.picture = surface_create(w, h);
        // the edges of the screen, seen from the eye, on the near plane
        var k = n / e[2], l = (xx - e[0]) * k, r = (xx + q.w - e[0]) * k, t = (e[1] - yy) * k, b = (e[1] - yy - q.h) * k;
        var proj = [2 * n / (r - l), 0, 0, 0, 0, 2 * n / (t - b) * up, 0, 0, -(l + r) / (r - l), -(t + b) / (t - b) * up, f / (f - n), 1, 0, 0, -n * f / (f - n), 0];
        var view = [1, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1, 0, -e[0], e[1], e[2], 1];
        vx_ = [1, 0, 0]; vy_ = [0, -1, 0]; vf_ = [0, 0, -1];
        drawn = i;
        pass(world_things, world, surfaces[0], d.picture, surface_get_width(surfaces[0]), e, view, proj, lamps);
        gpu_set_blendenable(true);
        gpu_set_zwriteenable(false);
        gpu_set_colorwriteenable(true, true, true, false);
        matrix_set(matrix_world, matrix_build_identity());
        draw_sparks(smoke, false);
        draw_sparks(sparks, true);
        gpu_set_colorwriteenable(true, true, true, true);
        surface_reset_target();
        drawn = -1;
    };
    static camera = function(w, h) {
        var fx = at[0] - eye[0], fy = at[1] - eye[1], fz = at[2] - eye[2], l = sqrt(fx * fx + fy * fy + fz * fz), rl;
        fx /= l; fy /= l; fz /= l;
        rl = sqrt(fx * fx + fy * fy);
        vf_ = [fx, fy, fz];
        vx_ = [-fy / rl, fx / rl, 0];
        vy_ = [-fz * fx / rl, -fz * fy / rl, rl];
        wide_by_high = w / h;
    };
    wide_by_high = 16 / 9;
    /// The point of the glass under a point of the picture, 0 to 1
    static glass_at = function(px, py) {
        camera(16, 9);
        var t = dtan(fov / 2), sx = (px * 2 - 1) * t * wide_by_high, sy = (1 - py * 2) * t;
        var dx = vf_[0] + vx_[0] * sx + vy_[0] * sy, dy = vf_[1] + vx_[1] * sx + vy_[1] * sy, dz = vf_[2] + vx_[2] * sx + vy_[2] * sy;
        if (dz > -0.02) return undefined;
        return [eye[0] - dx / dz * eye[2], eye[1] - dy / dz * eye[2]];
    };
    /// A finger of the player on the glass, undefined: none
    static finger = function() {
        if (film || !mouse_check_button(mb_left) || device_mouse_y_to_gui(0) < 60) return undefined;
        used = 0;
        return glass_at(device_mouse_x_to_gui(0) / display_get_gui_width(), device_mouse_y_to_gui(0) / display_get_gui_height());
    };
    static devices_things = function() {
        var i, q, f;
        put(table_mesh, matrix_build_identity());
        table_things();
        for (i = 0; i < count; i++) {
            q = lies(i);
            put(devices[i].body, gps_at(q[0], q[1], 0, dcos(q[2]), dsin(q[2])));
        }
        for (i = 0; i < array_length(fingers); i++) {
            f = fingers[i];
            put(finger_mesh, matrix_multiply(gps_joint(0, 0, 0, -34, 0, 0, 0.9), gps_at(f[0], f[1], f[2] + 0.62, dcos(f[3]), -dsin(f[3]))));
        }
    };
    static draw = function(w, h) {
        var i, d, q, big = film ? 4096 : ((os_type == os_windows || os_type == os_macosx || os_type == os_linux) ? 2048 : 1024), lights = [], u = {};
        var old = [matrix_get(matrix_view), matrix_get(matrix_projection), matrix_get(matrix_world)];
        gpu_push_state();
        gpu_set_cullmode(cull_noculling);
        canvas(0, big, big);
        canvas(1, big, big);
        pass(world_things, world, -1, surfaces[0], big, eye, undefined, undefined, []);
        surface_reset_target();
        for (i = 0; i < count; i++) if (devices[i].woke > 0) draw_screen(i);
        // the table
        pass(devices_things, room_, -1, surfaces[1], big, eye, undefined, undefined, []);
        surface_reset_target();
        for (i = 0; i < count; i++) {
            d = devices[i];
            if (array_length(lights) >= 8 || (count > 8 && (i mod 2) == 1)) continue;
            q = lies(i);
            var k = (0.10 + d.woke * 0.9 + d.flash * 1.5) * (count > 8 ? 1.7 : 1);
            array_push(lights, [q[0], q[1], 1.5, max(d.w, d.h) * 0.5 + 9, glow[0] * k, glow[1] * k, glow[2] * k]);
        }
        camera(w, h);
        var proj = matrix_build_projection_perspective_fov(up * fov, up * w / h, 1, 400), view = matrix_build_lookat(eye[0], eye[1], eye[2], at[0], at[1], at[2], 0, 0, 1);
        pass(devices_things, room_, surfaces[1], canvas(2, w, h), big, eye, view, proj, lights);
        gpu_set_tex_filter(true);
        shader_set(shd_gps_glass);
        u = { half_: shader_get_uniform(shd_gps_glass, "u_half"), time: shader_get_uniform(shd_gps_glass, "u_time"), edge: shader_get_uniform(shd_gps_glass, "u_edge") };
        shader_set_uniform_f(shader_get_uniform(shd_gps_glass, "u_eye"), eye[0], eye[1], eye[2], 0);
        for (i = 0; i < count; i++) {
            d = devices[i];
            q = lies(i);
            shader_set_uniform_f(u.half_, d.w / 2, d.h / 2, d.woke, d.flash);
            shader_set_uniform_f(u.time, clock, i * 0.37, bright, look.pane);
            shader_set_uniform_f(u.edge, d.edge[0], d.edge[1], 0, 0);
            matrix_set(matrix_world, gps_at(q[0], q[1], 0.012, dcos(q[2]), dsin(q[2])));
            vertex_submit(d.glass, pr_trianglelist, surface_exists(d.picture) ? surface_get_texture(d.picture) : surface_get_texture(surfaces[0]));
        }
        shader_reset();
        matrix_set(matrix_world, matrix_build_identity());
        surface_reset_target();
        gpu_set_ztestenable(false);
        gpu_set_blendenable(false);
        // the picture blurred: for the glow and for what is not sharp
        var gw = w div 4, gh = h div 4, way_ = shader_get_uniform(shd_gps_blur, "u_way");
        canvas(3, gw, gh);
        canvas(4, gw, gh);
        for (i = 0; i < 3; i++) {
            surface_set_target(surfaces[i == 1 ? 4 : 3]);
            if (i > 0) { shader_set(shd_gps_blur); shader_set_uniform_f(way_, i == 1 ? 1.25 / gw : 0, i == 1 ? 0 : 1.25 / gh, 0); }
            draw_surface_stretched(surfaces[i == 0 ? 2 : (i == 1 ? 3 : 4)], 0, 0, gw, gh);
            if (i > 0) shader_reset();
            surface_reset_target();
        }
        surface_set_target(canvas(5, w, h));
        draw_clear(c_black);
        shader_set(shd_gps_post);
        texture_set_stage(shader_get_sampler_index(shd_gps_post, "u_soft"), surface_get_texture(surfaces[3]));
        shader_set_uniform_f(shader_get_uniform(shd_gps_post, "u_set"), look.glow, look.blur, look.sharp, look.edge);
        shader_set_uniform_f(shader_get_uniform(shd_gps_post, "u_add"), look.flash[0], look.flash[1], look.flash[2], look.flash[3]);
        draw_surface(surfaces[2], 0, 0);
        shader_reset();
        surface_reset_target();
        matrix_set(matrix_view, old[0]);
        matrix_set(matrix_projection, old[1]);
        matrix_set(matrix_world, old[2]);
        gpu_pop_state();
    };

    // ---- the table, the devices and a finger
    table_mesh = keep(new gps_shape().flat([-160, -160, -0.8], [160, -160, -0.8], [-160, 120, -0.8], [160, 120, -0.8], [0, 0, 1], #a5714a, GPS_TABLE));
    for (var i = 0; i < count; i++) {
        devices[i].body = keep(gps_device_shape(devices[i].w, devices[i].h));
        var w_ = devices[i].w / 2, h_ = devices[i].h / 2;
        devices[i].glass = keep(new gps_shape().flat([-w_, -h_, 0], [w_, -h_, 0], [-w_, h_, 0], [w_, h_, 0], [0, 0, 1], c_white));
    }
    // a white glove that points with one finger: its tip at 0, 0, 0
    var g = new gps_shape(), white = #f6f1e8;
    g.ball(0, 0, 0, 0.62, 0.60, 0.58, white, GPS_RUBBER, 22).tube(0, 0, 0, 0.59, -1.7, 0, 0, 0.66, white, GPS_RUBBER, 22, false).ball(-1.7, 0, 0, 0.68, 0.67, 0.67, white, GPS_RUBBER, 22).tube(-1.7, 0, 0, 0.66, -3.6, 0.1, 0.25, 0.78, white, GPS_RUBBER, 22, false);
    g.ball(-4.6, 0.75, 0.45, 1.75, 1.75, 1.15, white, GPS_RUBBER, 26);
    for (var i = 0; i < 3; i++) g.ball(-3.25 - i * 0.22, 1.05 + i * 0.78, 0.15 - i * 0.05, 0.85, 0.52, 0.68, white, GPS_RUBBER, 18).ball(-4.0 - i * 0.2, 1.05 + i * 0.74, -0.55, 0.7, 0.44, 0.45, white, GPS_RUBBER, 16);
    g.tube(-4.6, -0.5, 0.0, 0.62, -3.0, -0.95, -0.35, 0.52, white, GPS_RUBBER, 18, false).ball(-3.0, -0.95, -0.35, 0.53, 0.53, 0.53, white, GPS_RUBBER, 18);
    g.tube(-5.7, 0.8, 0.6, 1.12, -6.5, 0.85, 0.75, 1.32, white, GPS_RUBBER, 26).tube(-6.3, 0.85, 0.7, 1.42, -6.9, 0.87, 0.8, 1.46, #e8503a, GPS_RUBBER, 26);
    finger_mesh = keep(g);
    // things beside the devices, for the size of it all
    static cup = function(xx, yy) {
        var s = new gps_shape().at(xx, yy, -0.8), i;
        s.tube(0, 0, 0, 3.2, 0, 0, 0.8, 4.0, #e9e4da, GPS_METAL, 40).tube(0, 0, 0.5, 6.6, 0, 0, 0.9, 7.2, #e9e4da, GPS_PLAIN, 48);
        s.tube(0, 0, 0.8, 3.4, 0, 0, 7.6, 4.3, #2f6f86, GPS_PLAIN, 40, false).tube(0, 0, 0.9, 3.2, 0, 0, 7.6, 4.1, #f2ece0, GPS_PLAIN, 40, false).tube(0, 0, 6.6, 4.0, 0, 0, 6.7, 4.0, #3a1e10, GPS_METAL, 40);
        for (i = 0; i < 12; i++) s.tube(4 + 2.3 * dsin(i * 15), 0, 6.3 - i * 0.36, 0.42, 4 + 2.3 * dsin(i * 15 + 15), 0, 5.94 - i * 0.36, 0.42, #2f6f86, GPS_PLAIN, 10);
        return keep(s);
    };
    static pencil = function(xx, yy, turned, colour) {
        return keep(new gps_shape().at(xx, yy, -0.42, turned).tube(0, 0, 0, 0.36, 14, 0, 0, 0.36, colour, GPS_PLAIN, 6).tube(14, 0, 0, 0.36, 15.4, 0, 0, 0.08, #e6c08c, GPS_PLAIN, 12).tube(15.1, 0, 0, 0.13, 15.5, 0, 0, 0.02, #30303a, GPS_PLAIN, 8).tube(0, 0, 0, 0.38, -0.8, 0, 0, 0.38, #c8ccd0, GPS_METAL, 12).tube(-0.8, 0, 0, 0.36, -1.6, 0, 0, 0.33, #e88a8a, GPS_PLAIN, 12));
    };

    step_ = function() {};
    /// One step of 1/60 s. The scene's own part is step_()
    static play = function() {
        clock += 1 / 60;
        used += 1 / 60;
        step_devices(1 / 60);
        step_();
        move_sparks(sparks, 1 / 60);
        move_sparks(smoke, 1 / 60);
    };
    clean_more = function() {};
    static clean = function() {
        var i;
        pinch_screens_stop();
        clean_more();
        for (i = 0; i < array_length(meshes); i++) vertex_delete_buffer(meshes[i]);
        vertex_delete_buffer(spark_buffer);
        vertex_format_delete(spark_format);
        for (i = 0; i < 7; i++) if (surface_exists(surfaces[i])) surface_free(surfaces[i]);
        for (i = 0; i < count; i++) if (surface_exists(devices[i].picture)) surface_free(devices[i].picture);
    };

    // ---- as a page of the demo
    static step = function() {
        if (film) return;
        left = min(left + delta_time / 1000000, 4 / 60);
        for (var n = 0; left >= 1 / 60 - 0.0005 && n < 4; n++) { left -= 1 / 60; play(); }
    };
    static show = function() {
        var w = display_get_gui_width(), desk = os_type == os_windows || os_type == os_macosx || os_type == os_linux;
        if (film) { gps_film_frame(); return; }
        fine = desk ? 55 : 30;
        draw(round(1280 * (desk ? 1.25 : 1)), round(720 * (desk ? 1.25 : 1)));
        gpu_set_blendenable(false);
        // as large as fits below the buttons
        draw_surface_stretched(surfaces[5], 0, 0, w, 720);
        gpu_set_blendenable(true);
        demo_text(w / 2, 684, hint, c_white, 1.3, fa_center);
    };
}
/// A phone or a tablet: a rounded case with the black frame of its screen on top
function gps_device_shape(w, h) {
    var s = new gps_shape(), r = 0.95, x0 = w / 2 + GPS_BEZEL - r, y0 = h / 2 + GPS_BEZEL - r, i, k, p, rows = [[-0.8, -0.22], [-0.68, -0.05], [-0.5, 0], [-0.22, 0], [-0.06, -0.05], [-0.01, -0.14]], a, q, c;
    var outline = [];
    for (k = 0; k < 4; k++) for (i = 0; i <= 10; i++) {
        a = k * 90 + i * 9;
        array_push(outline, [(k == 0 || k == 3) ? x0 : -x0, k < 2 ? y0 : -y0, dcos(a), dsin(a)]);
    }
    array_push(outline, outline[0]);
    for (i = 0; i < array_length(outline) - 1; i++) {
        p = outline[i];
        q = outline[i + 1];
        for (k = 0; k < array_length(rows) - 1; k++) {
            a = rows[k];
            c = rows[k + 1];
            var nz = k < 2 ? -0.5 : (k == 2 ? 0 : 0.6), l = sqrt(1 + nz * nz);
            s.net([p[0] + p[2] * (r + a[1]), p[1] + p[3] * (r + a[1]), a[0], p[2] / l, p[3] / l, nz / l], [q[0] + q[2] * (r + a[1]), q[1] + q[3] * (r + a[1]), a[0], q[2] / l, q[3] / l, nz / l],
                [p[0] + p[2] * (r + c[1]), p[1] + p[3] * (r + c[1]), c[0], p[2] / l, p[3] / l, nz / l], [q[0] + q[2] * (r + c[1]), q[1] + q[3] * (r + c[1]), c[0], q[2] / l, q[3] / l, nz / l], #aeb4bf, GPS_METAL);
        }
        // the frame
        s.facet([0, 0, 0], [p[0] + p[2] * (r - 0.13), p[1] + p[3] * (r - 0.13), 0], [q[0] + q[2] * (r - 0.13), q[1] + q[3] * (r - 0.13), 0], #08090c, GPS_PLAIN);
    }
    return s;
}

// ---- films ------------------------------------------------------------------------------------------------------------

// GMPINCHSCREENS_STAGE=train|dragon|hockey saves the page as pictures, 60 for each second, in the save folder (gmpinchscreens_show_<name>);
// _STORY: which part (a number), _FROM and _LONG: seconds, _STILLS: only these seconds ("1,2.5"), _WIDE: points it is drawn with
function gps_film_init() {
    global.gps_film = undefined;
    if (os_browser != browser_not_a_browser) return undefined;
    var get = function(name, usual) { var v = environment_get_variable("GMPINCHSCREENS_" + name); return v == "" ? usual : v; }, what = get("STAGE", ""), F;
    if (what == "") return undefined;
    F = { what: what, story: real(get("STORY", "0")), from: real(get("FROM", "0")), long: real(get("LONG", "10")), wide: real(get("WIDE", "2880")), stills: get("STILLS", "") == "" ? [] : string_split(get("STILLS", ""), ","), folder: "gmpinchscreens_show_" + what, n: 0, t: 0, small: -1 };
    if (directory_exists(F.folder)) directory_destroy(F.folder);
    directory_create(F.folder);
    global.gps_film = F;
    return F;
}
function gps_film_wants() {
    var F = global.gps_film, i;
    if (array_length(F.stills) == 0) return F.t >= F.from - 0.001;
    for (i = 0; i < array_length(F.stills); i++) if (abs(F.t - real(F.stills[i])) < 1 / 120) return true;
    return false;
}
/// Several steps a frame until the next picture that is wanted
function gps_film_frame() {
    var F = global.gps_film, S = obj_gps_app.scene, n, ready;
    for (n = 0; n < 120; n++) {
        ready = gps_film_wants();
        if (ready) {
            if (!surface_exists(F.small)) F.small = surface_create(1920, 1080);
            if (F.what == "whale") {
                surface_set_target(F.small);
                S.draw();
                surface_reset_target();
            } else {
                S.fine = F.wide / 1920 * 75;
                S.draw(F.wide, F.wide * 9 / 16);
            }
            gpu_push_state();
            gpu_set_blendenable(false);
            gpu_set_tex_filter(true);
            if (F.what != "whale") {
                surface_set_target(F.small);
                draw_surface_stretched(S.surfaces[5], 0, 0, 1920, 1080);
                surface_reset_target();
            }
            surface_save(F.small, F.folder + "/" + string_replace_all(string_format(F.n, 5, 0), " ", "0") + ".png");
            draw_surface_stretched(F.small, 0, 0, display_get_gui_width(), 720);
            gpu_pop_state();
            F.n++;
        }
        if (F.what == "whale") S.step(1 / 60); else S.play();
        F.t += 1 / 60;
        if (F.t >= F.from + F.long - 0.001) { show_debug_message("GMPINCHSCREENS film " + string(F.n) + " pictures"); game_end(); return; }
        if (ready) return;
    }
}
