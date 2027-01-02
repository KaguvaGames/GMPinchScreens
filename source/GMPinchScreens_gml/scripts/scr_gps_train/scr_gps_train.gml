// A toy railway under the glass of two tablets and six phones. The rails grow into each device that joins, and the trains go there.
function gps_page_train(story = 0) {
    var t = 20, h = 15, a = 14, b = 6.5, R = PinchScreensEdge.Right, L = PinchScreensEdge.Left, T = PinchScreensEdge.Top, B = PinchScreensEdge.Bottom;
    return new GpsTrain([[t, h], [t, h], [a, b], [a, b], [a, b], [a, b], [a, b], [a, b]],
        [[0.9, 0, R, 0.5, 1, L, 0.5], [2.5, 0, T, 0.5, 2, B, 0.5], [3.9, 1, T, 0.5, 3, B, 0.5], [5.3, 1, R, 0.5, 5, L, 0.5], [6.7, 1, B, 0.5, 7, T, 0.5], [8.1, 0, B, 0.5, 6, T, 0.5], [9.5, 0, L, 0.5, 4, R, 0.5]],
        [[0, 0, 0], [5, 3, -9], [-4, -6, 11], [5, -6, -8], [-7, 5, 14], [8, -5, -12], [-5, 7, -10], [6, 7, 9]], story > 0, story);
}
function GpsTrain(sizes_, pinches_, apart_, joined, story_) : GpsTable(sizes_, pinches_, apart_, joined) constructor {
    story = story_;
    hint = "Click a phone to take it away, and again to pinch it back: the rails follow.";
    glow = [0.16, 0.26, 0.10];
    room_.sun = [1.9, 1.6, 1.25];
    world.sun = [2.5, 2.25, 1.8];
    world.to_sun = [-0.55, -0.42, 0.75];
    bright = 0.92;

    // ---- the rails: parts that lead into a device (on), or past it (off)
    static mirror = function(list, mx, my, back) {
        var out = [], i, n = array_length(list);
        for (i = 0; i < n; i++) { var q = list[back ? n - 1 - i : i]; out[i] = [q[0] * mx, q[1] * my]; }
        return out;
    };
    var left_on = [[-21, 2.1], [-26, 2.0], [-31.5, 1.9], [-33.4, 0], [-31.5, -1.9], [-26, -2.0], [-21, -2.1]], left_off = [[-18.3, 0]];
    var up_on = [[-15.9, -9.4], [-13.8, -12.6], [-10.4, -13.1], [-7.0, -12.6], [-4.9, -9.4]], up_off = [[-10.4, -6.2]];
    parts = [
        { on: left_on, off_: left_off, device: 4 }, { fixed: [[-17.4, -3.4], [-16.2, -6]] }, { on: up_on, off_: up_off, device: 2 }, { fixed: [[-4.5, -6], [-2.6, -4], [0, -3.4], [2.6, -4], [4.5, -6]] },
        { on: mirror(up_on, -1, 1, true), off_: mirror(up_off, -1, 1, true), device: 3 }, { fixed: [[16.2, -6], [17.4, -3.4]] }, { on: mirror(left_on, -1, 1, true), off_: mirror(left_off, -1, 1, true), device: 5 }, { fixed: [[17.4, 3.4], [16.2, 6]] },
        { on: mirror(up_on, -1, -1, false), off_: mirror(up_off, -1, -1, false), device: 7 }, { fixed: [[4.5, 6], [2.6, 4], [0, 3.4], [-2.6, 4], [-4.5, 6]] }, { on: mirror(up_on, 1, -1, true), off_: mirror(up_off, 1, -1, true), device: 6 }, { fixed: [[-16.2, 6], [-17.4, 3.4]] }
    ];
    for (var i = 0; i < array_length(parts); i++) { parts[i].open = false; parts[i].from = 0; parts[i].to = 0; }
    way_ = [];                      // [x, y, length so far], every half cm or less
    long = 1;
    rails = -1;
    trains = [];
    static lay_rails = function() {
        var p = [], whose = [], i, j, k, q, n, a, b, c, d, t, xx, yy, px, py;
        for (i = 0; i < array_length(parts); i++) {
            q = parts[i][$ "fixed"];
            q ??= parts[i].open ? parts[i].on : parts[i].off_;
            for (j = 0; j < array_length(q); j++) { array_push(p, q[j]); array_push(whose, i); }
        }
        n = array_length(p);
        way_ = [];
        long = 0;
        for (i = 0; i < n; i++) {
            a = p[(i + n - 1) mod n]; b = p[i]; c = p[(i + 1) mod n]; d = p[(i + 2) mod n];
            if (i == 0 || whose[i] != whose[i - 1]) parts[whose[i]].from = long;
            k = max(3, ceil(point_distance(b[0], b[1], c[0], c[1]) * 3));
            for (j = 0; j < k; j++) {
                t = j / k;
                xx = 0.5 * (2 * b[0] + (c[0] - a[0]) * t + (2 * a[0] - 5 * b[0] + 4 * c[0] - d[0]) * t * t + (3 * b[0] - a[0] - 3 * c[0] + d[0]) * t * t * t);
                yy = 0.5 * (2 * b[1] + (c[1] - a[1]) * t + (2 * a[1] - 5 * b[1] + 4 * c[1] - d[1]) * t * t + (3 * b[1] - a[1] - 3 * c[1] + d[1]) * t * t * t);
                if (array_length(way_) > 0) long += point_distance(px, py, xx, yy);
                array_push(way_, [xx, yy, long]);
                px = xx; py = yy;
            }
            parts[whose[i]].to = long;
        }
        long += point_distance(px, py, way_[0][0], way_[0][1]);
        // the bed, the sleepers and two rails
        var s = new gps_shape(), z = ground, e, f, g;
        n = array_length(way_);
        for (i = 0; i < n; i++) {
            a = way_[i]; b = way_[(i + 1) mod n]; c = way_[(i + 2) mod n];
            var d0 = point_direction(a[0], a[1], b[0], b[1]), d1 = point_direction(b[0], b[1], c[0], c[1]), x0 = dsin(d0), y0 = dcos(d0), x1 = dsin(d1), y1 = dcos(d1);
            s.flat([a[0] - x0 * 0.95, a[1] - y0 * 0.95, z + 0.02], [a[0] - x0 * 0.7, a[1] - y0 * 0.7, z + 0.16], [b[0] - x1 * 0.95, b[1] - y1 * 0.95, z + 0.02], [b[0] - x1 * 0.7, b[1] - y1 * 0.7, z + 0.16], [-x0 * 0.5, -y0 * 0.5, 0.86], #a79a88, GPS_GRAVEL);
            s.flat([a[0] + x0 * 0.95, a[1] + y0 * 0.95, z + 0.02], [a[0] + x0 * 0.7, a[1] + y0 * 0.7, z + 0.16], [b[0] + x1 * 0.95, b[1] + y1 * 0.95, z + 0.02], [b[0] + x1 * 0.7, b[1] + y1 * 0.7, z + 0.16], [x0 * 0.5, y0 * 0.5, 0.86], #a79a88, GPS_GRAVEL);
            s.flat([a[0] - x0 * 0.7, a[1] - y0 * 0.7, z + 0.16], [a[0] + x0 * 0.7, a[1] + y0 * 0.7, z + 0.16], [b[0] - x1 * 0.7, b[1] - y1 * 0.7, z + 0.16], [b[0] + x1 * 0.7, b[1] + y1 * 0.7, z + 0.16], [0, 0, 1], #a79a88, GPS_GRAVEL);
            for (k = -1; k <= 1; k += 2) {
                e = 0.37 * k; f = 0.045;
                s.flat([a[0] + x0 * (e - f), a[1] + y0 * (e - f), z + 0.30], [a[0] + x0 * (e + f), a[1] + y0 * (e + f), z + 0.30], [b[0] + x1 * (e - f), b[1] + y1 * (e - f), z + 0.30], [b[0] + x1 * (e + f), b[1] + y1 * (e + f), z + 0.30], [0, 0, 1], #c8ccd4, GPS_METAL);
                for (g = -1; g <= 1; g += 2) s.flat([a[0] + x0 * (e + f * g), a[1] + y0 * (e + f * g), z + 0.30], [b[0] + x1 * (e + f * g), b[1] + y1 * (e + f * g), z + 0.30], [a[0] + x0 * (e + f * g), a[1] + y0 * (e + f * g), z + 0.16], [b[0] + x1 * (e + f * g), b[1] + y1 * (e + f * g), z + 0.16], [x0 * g, y0 * g, 0], #77706c, GPS_PLAIN);
            }
        }
        for (e = 0; e < long - 0.2; e += 0.42) {
            a = where(e);
            s.at(a[0], a[1], z + 0.16, a[2]).box(0, 0, 0, 0.19, 1.16, 0.07, #6b4428);
        }
        if (rails >= 0) vertex_delete_buffer(rails);
        rails = s.done();
    };
    /// A place on the rails: x, y, degrees
    static where = function(s) {
        s = s - floor(s / long) * long;
        var lo = 0, hi = array_length(way_) - 1, m, a, b, k;
        repeat (12) { if (lo >= hi) break; m = (lo + hi + 1) div 2; if (way_[m][2] <= s) lo = m; else hi = m - 1; }
        a = way_[lo];
        b = way_[(lo + 1) mod array_length(way_)];
        k = (s - a[2]) / max(0.0001, point_distance(a[0], a[1], b[0], b[1]));
        return [lerp(a[0], b[0], k), lerp(a[1], b[1], k), point_direction(a[0], a[1], b[0], b[1])];
    };
    /// Opens or closes a way into a device as soon as no train is there
    static switches = function() {
        var i, j, p, want, t, s, free, old;
        for (i = 0; i < array_length(parts); i++) {
            p = parts[i];
            if (p[$ "fixed"] != undefined) continue;
            want = is_joined(p.device);
            if (want == p.open) continue;
            free = true;
            for (j = 0; j < array_length(trains); j++) {
                t = trains[j];
                for (var k = -1.5; k < t.cars * 3 + 1; k += 1) { s = t.at - k; s -= floor(s / long) * long; if (s > p.from - 1.5 && s < p.to + 1.5) free = false; }
            }
            if (!free && want) continue;
            old = [];
            for (j = 0; j < array_length(trains); j++) { s = trains[j].at; trains[j].at = s - floor(s / long) * long; old[j] = trains[j].at > p.to - 0.01; }
            var l = long;
            p.open = want;
            lay_rails();
            for (j = 0; j < array_length(trains); j++) if (old[j]) trains[j].at += long - l;
        }
    };
    for (var i = 0; i < array_length(parts); i++) if (parts[i][$ "fixed"] == undefined) parts[i].open = is_joined(parts[i].device);
    lay_rails();

    // ---- the trains
    wheel = function(s, xx, yy, r) { s.tube(xx, yy - 0.05, r, r, xx, yy + 0.05, r, r, #2a2c34, GPS_METAL, 14); };
    var e, c, k, paint;
    engines = [];
    for (c = 0; c < 2; c++) {
        e = new gps_shape();
        paint = c == 0 ? #c8281e : #1f5cc0;
        for (k = 0; k < 3; k++) { wheel(e, -0.75 + k * 0.62, -0.40, 0.29); wheel(e, -0.75 + k * 0.62, 0.40, 0.29); }
        wheel(e, 1.15, -0.40, 0.18); wheel(e, 1.15, 0.40, 0.18);
        e.box(0, 0, 0.30, 3.0, 0.74, 0.16, #24262e).tube(-0.5, 0, 0.90, 0.42, 1.25, 0, 0.90, 0.42, paint, GPS_METAL, 22).tube(1.2, 0, 0.90, 0.44, 1.42, 0, 0.90, 0.44, #24262e, GPS_METAL, 22).ball(1.42, 0, 0.90, 0.10, 0.36, 0.36, #3a3e48, GPS_METAL);
        e.tube(0.05, 0, 0.90, 0.435, 0.12, 0, 0.90, 0.435, #f0c040, GPS_METAL, 22).tube(0.75, 0, 0.90, 0.435, 0.82, 0, 0.90, 0.435, #f0c040, GPS_METAL, 22);
        e.tube(1.05, 0, 1.25, 0.13, 1.05, 0, 1.62, 0.15, #24262e, GPS_METAL).tube(1.05, 0, 1.60, 0.22, 1.05, 0, 1.72, 0.22, #f0c040, GPS_METAL).ball(0.42, 0, 1.30, 0.18, 0.18, 0.18, #f0c040, GPS_METAL);
        e.box(-0.95, 0, 0.42, 0.95, 0.88, 0.96, paint).box(-0.95, 0, 1.38, 1.2, 1.04, 0.12, #24262e, GPS_PLAIN, 0.15).box(-0.95, 0, 0.92, 0.6, 0.90, 0.30, #ffe9a8, GPS_LIGHT);
        e.ball(1.52, 0, 0.98, 0.07, 0.13, 0.13, #fff0b8, GPS_LIGHT).box(1.56, 0, 0.16, 0.24, 0.84, 0.20, paint);
        engines[c] = keep(e);
    }
    wagons = [];
    var col = [ #e8a020, #2f8f5a, #2f6fc0, #e0603a, #8a4fb0, #20a0a8];
    for (c = 0; c < 6; c++) {
        e = new gps_shape();
        for (k = -1; k <= 1; k += 2) { wheel(e, k * 0.75, -0.38, 0.22); wheel(e, k * 0.75, 0.38, 0.22); }
        e.box(0, 0, 0.32, 2.45, 0.80, 0.12, #2c2a30).box(1.33, 0, 0.36, 0.3, 0.12, 0.08, #2c2a30);
        if (c == 1) {       // logs
            for (k = 0; k < 3; k++) e.tube(-1.05, -0.26 + k * 0.26, 0.58, 0.14, 1.05, -0.26 + k * 0.26, 0.58, 0.14, #8a5a34).tube(1.05, -0.26 + k * 0.26, 0.58, 0.125, 1.06, -0.26 + k * 0.26, 0.58, 0.125, #e2b880);
            for (k = 0; k < 2; k++) e.tube(-1.0, -0.13 + k * 0.26, 0.80, 0.14, 1.0, -0.13 + k * 0.26, 0.80, 0.14, #94623a).tube(1.0, -0.13 + k * 0.26, 0.80, 0.125, 1.01, -0.13 + k * 0.26, 0.80, 0.125, #e2b880);
        } else if (c == 4) { // fruit
            e.box(0, 0, 0.44, 2.3, 0.86, 0.50, col[c]);
            for (k = 0; k < 30; k++) e.ball(-1 + (k mod 10) * 0.222, -0.27 + (k div 10) * 0.27, 0.98 + 0.05 * sin(k * 7), 0.15, 0.15, 0.15, [ #e03a2a, #f09a20, #d8d040][k mod 3], GPS_METAL, 8);
        } else {
            e.box(0, 0, 0.44, 2.3, 0.86, 0.92, col[c]).box(0, 0, 1.36, 2.42, 0.98, 0.10, #f0ead8, GPS_PLAIN, 0.3);
            for (k = -2; k <= 2; k++) e.box(k * 0.43, 0, 0.84, 0.27, 0.89, 0.30, #ffe9b0, GPS_LIGHT);
        }
        wagons[c] = keep(e);
    }
    trains = [{ at: story == 1 ? 46 : 33, cars: 5, speed: 13.5, puff: 0 }, { at: story == 1 ? 116 : 76, cars: 3, speed: 13.5, puff: 0 }];

    // ---- the land
    land = keep(new gps_shape().flat([-70, -50, ground], [70, -50, ground], [-70, 50, ground], [70, 50, ground], [0, 0, 1], #7cac46, GPS_GRASS));
    blocks = [];
    static far_from_rails = function(xx, yy, r) {
        // from both ways of every part
        for (var i = 0; i < array_length(guide); i++) if (point_distance(guide[i][0], guide[i][1], xx, yy) < r) return false;
        for (var i = 0; i < array_length(blocks); i++) if (point_distance(blocks[i][0], blocks[i][1], xx, yy) < r - 0.5 + blocks[i][2]) return false;
        return true;
    };
    static noise_ = function(xx, yy) { return 0.5 + 0.25 * sin(xx * 0.55 + 1.3 * sin(yy * 0.4)) + 0.25 * cos(yy * 0.7 + 1.1 * sin(xx * 0.37)); };
    guide = [];
    var was = [];
    for (var i = 0; i < array_length(parts); i++) was[i] = parts[i].open;
    for (k = 0; k < 2; k++) {
        for (var i = 0; i < array_length(parts); i++) parts[i].open = k == 1;
        lay_rails();
        for (var i = 0; i < array_length(way_); i += 2) array_push(guide, way_[i]);
    }
    for (var i = 0; i < array_length(parts); i++) parts[i].open = was[i];
    lay_rails();
    scenery = [];
    for (var i = 0; i <= count; i++) scenery[i] = new gps_shape();
    static spot = function(xx, yy) { var i = screen_at(xx, yy, 0.4); return scenery[i < 0 ? count : i]; };
    static tree = function(xx, yy, size) {
        var s = spot(xx, yy).at(xx, yy, ground, dice(360), size), c = merge_colour(#3f8f3a, #8ab83a, dice());
        s.tube(0, 0, 0, 0.11, 0, 0, 0.6, 0.08, #7a5232, GPS_PLAIN, 7, false);
        if (dice() < 0.45) { c = merge_colour(#1f6a48, #3a8a4a, dice()); s.tube(0, 0, 0.35, 0.62, 0, 0, 1.05, 0.16, c, GPS_LEAF, 10).tube(0, 0, 0.8, 0.48, 0, 0, 1.45, 0.10, c, GPS_LEAF, 10).tube(0, 0, 1.2, 0.32, 0, 0, 1.85, 0.01, c, GPS_LEAF, 10); }
        else s.ball(0, 0, 0.95, 0.56, 0.56, 0.52, c, GPS_LEAF, 10).ball(0.25, 0.15, 1.25, 0.36, 0.36, 0.34, merge_colour(c, #c8d860, 0.25), GPS_LEAF, 8).ball(-0.25, -0.1, 1.15, 0.34, 0.34, 0.3, c, GPS_LEAF, 8);
    };
    static house = function(xx, yy, turned, size, wall, roof) {
        var s = spot(xx, yy).at(xx, yy, ground, turned, size), w = 1.0, d = 0.75, h = 0.95, r = 0.75, i;
        array_push(blocks, [xx, yy, 1.35 * size]);
        s.box(0, 0, 0, 2 * w, 2 * d, h, wall);
        for (i = -1; i <= 1; i += 2) {
            s.flat([-w - 0.14, 0, h + r], [w + 0.14, 0, h + r], [-w - 0.14, i * (d + 0.18), h - 0.12], [w + 0.14, i * (d + 0.18), h - 0.12], [0, i * 0.68, 0.73], roof, GPS_ROOF);
            s.facet([i * w, -d, h], [i * w, d, h], [i * w, 0, h + r], wall);
            s.box(i * 0.5, 0, 0.35, 0.34, 2 * d + 0.03, 0.36, #ffe6a0, GPS_LIGHT);
        }
        s.box(0, 0, 0, 0.36, 2 * d + 0.05, 0.62, #6a4028).box(0.5, 0.3, h + 0.2, 0.26, 0.26, 0.75, #9a6a58);
    };
    // the village in the first tablet
    house(-13.2, -2.2, 12, 1.0, #f4e6cc, #c8482e);
    house(-10.6, -3.6, -6, 1.05, #f7efe0, #a83a2e);
    house(-7.7, -2.4, -24, 1.0, #e8d2b0, #3f6fb0);
    house(-13.0, 2.0, -16, 1.0, #f2dcc0, #5a8a4a);
    house(-8.0, 2.6, 20, 1.0, #f7ead0, #c8682e);
    spot(-10.5, 0.4).at(-10.5, 0.2, ground, 0, 1.05).box(0, 0, 0, 1.1, 1.1, 1.75, #efe6d6).tube(0, 0, 1.75, 0.82, 0, 0, 2.7, 0.02, #3f6fb0, GPS_ROOF, 4).box(0, 0, 1.15, 0.4, 1.14, 0.4, #ffe6a0, GPS_LIGHT).box(0, 0, 1.15, 1.14, 0.4, 0.4, #ffe6a0, GPS_LIGHT);
    array_push(blocks, [-10.5, 0.2, 1.4]);
    // the lake in the second one
    lake = [10.6, 0.1, 4.6, 2.7];
    var w = spot(lake[0], lake[1]).at(lake[0], lake[1], ground), x0, x1;
    for (k = 0; k < 40; k++) {
        x0 = 1 + 0.10 * sin(k * 9 * pi / 180 * 3) + 0.05 * sin(k * 9 * pi / 180 * 5); x1 = 1 + 0.10 * sin((k + 1) * 9 * pi / 180 * 3) + 0.05 * sin((k + 1) * 9 * pi / 180 * 5);
        w.facet([0, 0, 0.05], [dcos(k * 9) * lake[2] * x0, dsin(k * 9) * lake[3] * x0, 0.05], [dcos(k * 9 + 9) * lake[2] * x1, dsin(k * 9 + 9) * lake[3] * x1, 0.05], #3f9fc8, GPS_WATER);
        w.facet([0, 0, 0.03], [dcos(k * 9) * (lake[2] * x0 + 0.35), dsin(k * 9) * (lake[3] * x0 + 0.35), 0.03], [dcos(k * 9 + 9) * (lake[2] * x1 + 0.35), dsin(k * 9 + 9) * (lake[3] * x1 + 0.35), 0.03], #e8d4a0);
    }
    array_push(blocks, [lake[0] - 2, lake[1], 3.1], [lake[0] + 2, lake[1], 3.1]);
    boat = keep(new gps_shape().ball(0, 0, 0.12, 0.62, 0.26, 0.2, #c8482e).box(0, 0, 0.2, 0.9, 0.36, 0.05, #e2b880).tube(0.05, 0, 0.2, 0.03, 0.05, 0, 1.25, 0.03, #7a5232).facet([0.1, 0, 1.2], [0.1, 0, 0.35], [-0.6, 0.06, 0.38], c_white).facet([0.0, 0, 1.1], [0.0, 0, 0.35], [0.5, -0.05, 0.38], #f4d8c0));
    // the windmill, in the phone above the second tablet
    spot(10.4, -11).at(10.4, -10.6, ground, 0, 1).tube(0, 0, 0, 0.72, 0, 0, 1.7, 0.50, #f4ecdc, GPS_PLAIN, 16).ball(0, 0, 1.72, 0.54, 0.54, 0.40, #a83a2e, GPS_PLAIN, 14).box(0, 0.62, 0, 0.3, 0.2, 0.55, #6a4028);
    array_push(blocks, [10.4, -10.6, 1.0]);
    var q = new gps_shape().ball(0, 0, 0, 0.14, 0.14, 0.14, #5a3a24);
    for (k = 0; k < 4; k++) { var cx = dcos(k * 90), cz = dsin(k * 90); q.flat([cx * 0.2 - cz * 0.05, 0, cz * 0.2 + cx * 0.05], [cx * 1.75 - cz * 0.05, 0, cz * 1.75 + cx * 0.05], [cx * 0.2 + cz * 0.36, 0.06, cz * 0.2 - cx * 0.36], [cx * 1.75 + cz * 0.36, 0.06, cz * 1.75 - cx * 0.36], [0, 1, 0], #fff6e4); }
    sails = keep(q);
    // a mountain with a tunnel at the far right, one with snow at the far left
    static mountain = function(xx, yy, r, high, seed) {
        var s = spot(xx, yy).at(xx, yy, ground), rows = 5, n = 11, i, j, p = [], a, k, w, c;
        for (j = 0; j <= rows; j++) for (i = 0; i <= n; i++) {
            a = (i mod n) * 360 / n + j * 13;
            k = j / rows;
            w = r * (1 - power(k, 0.8)) * (0.84 + 0.32 * frac(abs(sin((i mod n) * 12.9 + j * 78.2 + seed)) * 437.5));
            p[j * (n + 1) + i] = [dcos(a) * w, dsin(a) * w, high * k * (j == rows ? 1 : 0.9 + 0.2 * frac(abs(sin((i mod n) * 3.1 + j * 7.7 + seed)) * 91.7))];
        }
        for (j = 0; j < rows; j++) for (i = 0; i < n; i++) {
            k = j * (n + 1) + i;
            c = j >= 3 ? #f4f8ff : (j == 2 ? (i mod 2 == 0 ? #e8eef8 : #8f8f9a) : (j == 0 ? #6f9a4a : #86848c));
            s.facet(p[k], p[k + 1], p[k + n + 1], c);
            s.facet(p[k + n + 1], p[k + 1], p[k + n + 2], c);
        }
        array_push(blocks, [xx, yy, r * 0.9]);
    };
    mountain(33.2, 0, 2.6, 2.75, 3);
    mountain(-29.4, 0.0, 1.25, 1.7, 8);
    mountain(-26.3, 0.1, 0.95, 1.2, 5);
    house(-10.4, 10.6, 0, 1.0, #f4e6cc, #c8482e);
    house(-10.4, -10.4, 180, 1.0, #f0e0d0, #3f8f8a);
    house(10.6, 10.7, 8, 1.0, #fff0d8, #b84a6a);
    house(26.5, 0, 90, 0.8, #f4e6cc, #c88a2e);
    // hills, trees, flowers, hay and sheep wherever there is room
    var n = 0, tries = 0, xx, yy;
    while (n < 26 && tries < 900) { tries++; xx = between(-38, 38); yy = between(-17, 17); w = between(1.3, 2.6); if (!far_from_rails(xx, yy, w + 1.1)) continue; spot(xx, yy).at(xx, yy, ground - 0.2, dice(360)).ball(0, 0, 0, w, w * 0.8, between(0.6, 1.0), #86b74a, GPS_GRASS, 20); n++; }
    n = 0; tries = 0;
    while (n < 300 && tries < 6000) { tries++; xx = between(-39, 39); yy = between(-18, 18); if (noise_(xx, yy) < 0.42 || !far_from_rails(xx, yy, 1.45)) continue; tree(xx, yy, between(0.65, 1.05)); n++; }
    n = 0; tries = 0;
    while (n < 420 && tries < 3000) { tries++; xx = between(-37, 37); yy = between(-16, 16); if (!far_from_rails(xx, yy, 1.1)) continue; spot(xx, yy).at(xx, yy, ground).ball(0, 0, 0.10, 0.075, 0.075, 0.06, [ #fff4f0, #ffd23a, #ff6a8a, #b080ff][n mod 4], GPS_PLAIN, 6); n++; }
    n = 0; tries = 0;
    while (n < 34 && tries < 2000) { tries++; xx = between(-35, 35); yy = between(-15, 15); if (screen_at(xx, yy, -0.6) < 0 || !far_from_rails(xx, yy, 1.5)) continue; spot(xx, yy).at(xx, yy, ground, dice(360), 1.15).ball(0, 0, 0.27, 0.27, 0.19, 0.19, #f8f4ec, GPS_PLAIN, 9).ball(0.27, 0, 0.34, 0.11, 0.09, 0.10, #3a3238, GPS_PLAIN, 7).box(0.12, 0, 0, 0.05, 0.2, 0.15, #3a3238).box(-0.12, 0, 0, 0.05, 0.2, 0.15, #3a3238); n++; }
    for (var i = 0; i <= count; i++) scenery[i] = keep(scenery[i]);
    // balloons
    balloons = [];
    var tones = [[ #e8402e, #fff2dc], [ #2f7fd0, #ffe080], [ #f0a020, #e8503a], [ #7a4fc0, #ffd0e0]];
    for (k = 0; k < 4; k++) {
        q = new gps_shape();
        for (var j = 0; j < 12; j++) for (var i = 0; i < 8; i++) {
            var pt = function(a, e) { var r = dcos(e) * (e < 0 ? 1 - 0.25 * sqr(e / 90) : 1); return [dcos(a) * r, dsin(a) * r, dsin(e) * (e < 0 ? 1.2 : 1), dcos(a) * dcos(e), dsin(a) * dcos(e), dsin(e)]; };
            var e0 = -72 + i * 20.25, e1 = e0 + 20.25;
            q.net(pt(j * 30, e0), pt(j * 30 + 30, e0), pt(j * 30, e1), pt(j * 30 + 30, e1), tones[k][j mod 2], GPS_RUBBER);
        }
        q.box(0, 0, -1.75, 0.34, 0.34, 0.26, #8a5a34);
        for (var i = 0; i < 4; i++) q.tube(0.15 * (i < 2 ? 1 : -1), 0.15 * (i mod 2 == 0 ? 1 : -1), -1.5, 0.015, 0.28 * (i < 2 ? 1 : -1), 0.28 * (i mod 2 == 0 ? 1 : -1), -1.1, 0.015, #5a4030, GPS_PLAIN, 4, false);
        array_push(balloons, { mesh: keep(q), x: [-24, 4, 20, -6][k], y: [-5, 9, -9, -10][k], size: 0.95 + 0.1 * (k mod 2), seed: k * 2.1 });
    }
    table_props = [cup(41, -22), pencil(-46, 21, 24, #e8b020), pencil(-44, 24, 14, #3f8f5a)];
    table_things = function() { for (var i = 0; i < array_length(table_props); i++) put(table_props[i], matrix_build_identity()); };

    world_things = function() {
        var i, j, k, t, p, a, b, m = matrix_build_identity(), d;
        put(land, m);
        put(rails, m);
        for (i = 0; i <= count; i++) {
            d = i < count ? devices[i].woke : 1;
            grow(min(1.12, d <= 0 ? 1 : gps_soft((d - 0.15) / 0.6) * (1 + 0.18 * sin(clamp((d - 0.15) / 0.85, 0, 1) * pi))));
            put(scenery[i], m);
        }
        grow(1);
        put(sails, matrix_multiply(matrix_build(0, 0, 0, 0, clock * 70, 0, 1, 1, 1), gps_at(10.4, -9.98, ground + 1.72)));
        for (i = 0; i < 2; i++) { a = clock * (9 + i * 3) + i * 170; put(boat, gps_at(lake[0] + dcos(a) * lake[2] * 0.55, lake[1] + dsin(a) * lake[3] * 0.5, ground + 0.06, -dsin(a), dcos(a))); }
        for (i = 0; i < 4; i++) { b = balloons[i]; if (near_screen(b.x, b.y, 2)) put(b.mesh, gps_at(b.x, b.y, -1.2 + 0.25 * sin(clock * 0.9 + b.seed), dcos(clock * 9), dsin(clock * 9), b.size)); }
        for (j = 0; j < array_length(trains); j++) {
            t = trains[j];
            for (k = 0; k <= t.cars; k++) {
                // two axles on the rails: so a car turns as a real one
                p = where(t.at - k * 2.85 + 0.8);
                a = where(t.at - k * 2.85 - 0.8);
                if (!near_screen(p[0], p[1], 2)) continue;
                d = point_distance(a[0], a[1], p[0], p[1]);
                put(k == 0 ? engines[j] : wagons[(k - 1 + j * 3) mod 6], gps_at((p[0] + a[0]) / 2, (p[1] + a[1]) / 2, ground + 0.29, (p[0] - a[0]) / d, (p[1] - a[1]) / d));
            }
        }
    };
    step_ = function() {
        var i, t, p, b;
        switches();
        for (i = 0; i < array_length(trains); i++) {
            t = trains[i];
            t.at += t.speed / 60;
            t.puff -= 1 / 60;
            if (t.puff <= 0) {
                t.puff = 0.055;
                p = where(t.at + 1.05);
                puff(p[0], p[1], ground + 2.05, between(-0.3, 0.3) + 0.5, between(-0.3, 0.3) - 0.3, 1.0, between(1.0, 1.7), 0.22, 0.95, #fbfbff, 0.62);
            }
        }
        for (i = 0; i < 4; i++) { b = balloons[i]; b.x += (0.55 + i * 0.12) / 60; if (b.x > 37) b.x = -37; }
        tap_devices(2);
        if (story == 0) fly([[0, -8, 27, 37, -4, 0.5, 0, 34], [3, -12, 31, 42, -3, -1.5, 0, 36], [7, 6, 36, 50, 2, 0, 0, 38], [10.5, 3, 40, 54, 0, 0.5, 0, 39], [16, -6, 41, 52, 0, 0.5, 0, 39], [24, 8, 40, 52, 0, 0.5, 0, 39], [34, 0, 41, 54, 0, 0.5, 0, 39]]);
        else if (story == 1) fly([[0, -30, 17, 13, -20, 1, -2, 36], [3, -14, 20, 17, -4, -1, -2, 36], [6.5, 10, 22, 20, 14, -2, -2, 37], [10, 20, 30, 34, 8, 0, 0, 38], [13, 16, 38, 48, 2, 0, 0, 38]]);
        else fly([[0, 14, 30, 34, 10, -1, 0, 36], [6, 8, 31, 37, 8, -1, 0, 36], [12, -2, 33, 40, 4, 0, 0, 37]]);
        if (story == 2) { if (abs(clock - 1.2) < 0.005) take(3); if (abs(clock - 2.2) < 0.005) take(5); if (abs(clock - 5.2) < 0.005) bring(5); if (abs(clock - 7) < 0.005) bring(3); }
    };
    clean_more = function() { vertex_delete_buffer(rails); };
    step_();
}
