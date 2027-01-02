// A dragon at night, far too long for one screen: sixteen phones, four in each row, are one sky.
function gps_page_dragon(story = 0) {
    var sizes = [], pinches = [], apart = [], i, x_, y_;
    for (i = 0; i < 16; i++) { sizes[i] = [14, 6.5]; apart[i] = [0, 0, 0]; }
    for (y_ = 0; y_ < 4; y_++) for (x_ = 0; x_ < 4; x_++) {
        i = y_ * 4 + x_;
        if (x_ > 0) array_push(pinches, [0, i - 1, PinchScreensEdge.Right, 0.5, i, PinchScreensEdge.Left, 0.5]);
        else if (y_ > 0) array_push(pinches, [0, i - 4, PinchScreensEdge.Bottom, 0.5, i, PinchScreensEdge.Top, 0.5]);
    }
    return new GpsDragon(sizes, pinches, apart, story);
}
function GpsDragon(sizes_, pinches_, apart_, story_) : GpsTable(sizes_, pinches_, apart_, true) constructor {
    story = story_;
    hint = "Hold a finger on the phones: the dragon comes, and breathes fire.";
    ground = -10;
    deep = 34;
    bright = 1.05;
    glow = [0.20, 0.20, 0.42];
    world.to_sun = [0.45, -0.55, 0.70];
    world.sun = [0.95, 1.10, 1.55];
    world.sky = [0.16, 0.20, 0.46];
    world.low = [0.16, 0.08, 0.20];
    world.far = [0.03, 0.04, 0.12];
    world.middle = [0, 0, -5];
    world.wide = 40;
    room_.sun = [0.30, 0.38, 0.66];
    room_.sky = [0.075, 0.085, 0.14];
    room_.low = [0.03, 0.03, 0.04];
    room_.far = [0.012, 0.014, 0.03];
    look.glow = 1.3;
    look.edge = 0.75;

    // ---- the sky: water far below, clouds, lanterns
    water = keep(new gps_shape().flat([-80, -60, -17], [80, -60, -17], [-80, 60, -17], [80, 60, -17], [0, 0, 1], #1c2f7c, GPS_CLOUD));
    clouds = [];
    var i, j, k, s, a, c;
    for (i = 0; i < 6; i++) {
        s = new gps_shape();
        for (j = 0; j < 15; j++) { a = dice(360); k = sqrt(dice()) * 1; c = between(1.2, 2.2) * (1.2 - k * 0.55); s.ball(dcos(a) * k * 4.4, dsin(a) * k * 2.2, between(-0.2, 0.3), c * 1.15, c, c * 0.62, merge_colour(#5f74cc, #9a8fe0, dice()), GPS_CLOUD, 14); }
        clouds[i] = keep(s);
    }
    drift = [];
    for (i = 0; i < 46; i++) array_push(drift, [between(-48, 48), between(-26, 26), between(-13, -8.5), i mod 6, between(0.7, 1.35), between(0.5, 1.5)]);
    s = new gps_shape();
    for (i = 0; i < 6; i++) { k = -0.55 + i * 0.16; a = 0.40 + 0.17 * sin((i + 0.3) / 6 * pi); c = 0.40 + 0.17 * sin((i + 1.3) / 6 * pi); s.tube(0, 0, k, a, 0, 0, k + 0.13, c, merge_colour(#e88a24, #a8340c, i / 6), GPS_LIGHT, 16, false).tube(0, 0, k + 0.13, c + 0.02, 0, 0, k + 0.16, c + 0.02, #5a1808, GPS_PLAIN, 16, false); }
    lantern = keep(s.tube(0, 0, 0.40, 0.48, 0, 0, 0.5, 0.24, #c8501a, GPS_PLAIN, 16).tube(0, 0, 0.5, 0.25, 0, 0, 0.56, 0.25, #ffd070, GPS_LIGHT, 12));
    lanterns = [];
    for (i = 0; i < 44; i++) array_push(lanterns, [between(-36, 36), between(-19, 19), between(-9, -1.2), between(1.0, 1.55), dice(6)]);

    // ---- the dragon
    scale_piece = keep(new gps_shape().tube(-0.12, 0, 0, 1, 1.12, 0, 0, 1, #d8281c, GPS_SCALES, 26, false));
    fin = keep(new gps_shape().facet([0.05, 0, 0.9], [1.0, 0, 0.9], [-0.55, 0, 1.75], #ffb52e, GPS_RUBBER).facet([0.0, -0.10, 0.85], [0.9, 0.10, 0.85], [-0.5, 0, 1.7], #ff8a1e, GPS_RUBBER));
    s = new gps_shape();        // a leg with four golden claws
    s.ball(0, 0, 0, 0.75, 0.55, 0.55, #c8241a, GPS_RUBBER, 14).tube(0, 0, 0, 0.5, 0.55, 1.5, -0.3, 0.34, #c8241a, GPS_RUBBER, 12).ball(0.55, 1.5, -0.3, 0.38, 0.38, 0.38, #c8241a, GPS_RUBBER, 12).tube(0.55, 1.5, -0.3, 0.32, -0.25, 2.3, -0.5, 0.26, #b82018, GPS_RUBBER, 12).ball(-0.25, 2.3, -0.5, 0.36, 0.32, 0.26, #e0902a, GPS_RUBBER, 12);
    for (i = 0; i < 4; i++) { a = -50 + i * 40; s.tube(-0.25, 2.3, -0.5, 0.16, -0.25 + dcos(a + 60) * 0.75, 2.3 + dsin(a + 60) * 0.75, -0.55, 0.12, #e0902a, GPS_RUBBER, 9, false).tube(-0.25 + dcos(a + 60) * 0.75, 2.3 + dsin(a + 60) * 0.75, -0.55, 0.13, -0.25 + dcos(a + 60) * 1.15, 2.3 + dsin(a + 60) * 1.15, -0.8, 0.01, #fff0c8, GPS_METAL, 8); }
    leg = keep(s);
    s = new gps_shape();        // the head, looking along x
    s.ball(0.2, 0, 0.1, 1.55, 1.25, 0.95, #e0301f, GPS_SCALES, 24).ball(1.9, 0, 0.05, 1.45, 0.82, 0.52, #e0301f, GPS_SCALES, 22).ball(3.0, 0, 0.14, 0.62, 0.70, 0.46, #e8402a, GPS_RUBBER, 18);
    for (k = -1; k <= 1; k += 2) {
        s.ball(3.25, k * 0.36, 0.46, 0.26, 0.22, 0.20, #ffb040, GPS_RUBBER, 12).ball(3.42, k * 0.36, 0.50, 0.10, 0.10, 0.10, #2a0806, GPS_PLAIN, 8);
        s.ball(1.05, k * 0.82, 0.62, 0.40, 0.34, 0.34, #c89a20, GPS_LIGHT, 14).ball(1.22, k * 0.98, 0.72, 0.17, 0.15, 0.20, #160804, GPS_METAL, 10);
        s.tube(0.5, k * 0.75, 0.95, 0.30, 1.75, k * 0.66, 0.88, 0.14, #ffb52e, GPS_RUBBER, 10).ball(0.5, k * 0.75, 0.95, 0.32, 0.30, 0.28, #ffb52e, GPS_RUBBER, 10);
        // antlers
        s.tube(-0.3, k * 0.55, 0.85, 0.26, -1.7, k * 1.15, 1.75, 0.20, #f4dca0, GPS_RUBBER, 10).tube(-1.7, k * 1.15, 1.75, 0.20, -3.3, k * 1.25, 2.0, 0.05, #f4dca0, GPS_RUBBER, 10).tube(-1.5, k * 1.05, 1.65, 0.17, -2.1, k * 2.0, 2.1, 0.04, #f4dca0, GPS_RUBBER, 9).ball(-1.7, k * 1.15, 1.75, 0.2, 0.2, 0.2, #f4dca0, GPS_RUBBER, 9);
        // the mane, like flames
        for (i = 0; i < 7; i++) { a = 12 + i * 26; c = merge_colour(#ffc23a, #ff6a1a, (i mod 3) / 2); s.tube(-0.55, k * dsin(a) * 1.05, dcos(a) * 0.85, 0.42, -2.3 - 0.5 * (i mod 2), k * dsin(a) * (1.9 + 0.25 * (i mod 2)), dcos(a) * 1.25, 0.03, c, GPS_RUBBER, 9); }
        s.tube(0.2, k * 1.0, 0.0, 0.34, -0.9, k * 2.15, 0.3, 0.02, #ff8a1e, GPS_RUBBER, 9);
        // whiskers
        var wx = 3.0, wy = k * 0.62, wz = 0.1;
        for (i = 0; i < 9; i++) { var nx = wx - 0.12 - i * 0.10, ny = wy + k * (0.62 - i * 0.055), nz = wz + 0.05 * sin(i); s.tube(wx, wy, wz, 0.10 - i * 0.009, nx, ny, nz, 0.10 - (i + 1) * 0.009, #ffd060, GPS_RUBBER, 7, false); wx = nx; wy = ny; wz = nz; }
        for (i = 0; i < 4; i++) s.tube(1.7 + i * 0.45, k * (0.68 - i * 0.06), -0.25, 0.11, 1.74 + i * 0.45, k * (0.68 - i * 0.06), -0.62, 0.01, #fffbe8, GPS_METAL, 7);
    }
    head = keep(s);
    jaw = keep(new gps_shape().ball(1.5, 0, 0, 1.55, 0.72, 0.26, #b82018, GPS_RUBBER, 18).ball(1.6, 0, 0.14, 1.25, 0.48, 0.16, #ff6a70, GPS_RUBBER, 14).tube(2.4, 0, -0.1, 0.2, 2.2, 0, -1.1, 0.02, #ffb52e, GPS_RUBBER, 8).tube(1.9, 0, -0.1, 0.2, 1.5, 0, -1.0, 0.02, #ff8a1e, GPS_RUBBER, 8));
    s = new gps_shape();
    for (i = 0; i < 7; i++) { a = -60 + i * 20; s.tube(0, 0, 0, 0.5, -3.4 - 1.4 * dcos(a * 1.5), dsin(a) * 3.0, 0.3 * (i mod 2), 0.02, merge_colour(#ffc23a, #ff5a1a, (i mod 3) / 2), GPS_RUBBER, 9); }
    tuft = keep(s);
    hx = -30; hy = 6; hz = -3; turn = 20; dive = 0; fire = 0; phase = 0;
    trail = [];                     // where the head was: the newest first
    fire_at = 2.2;
    /// The head flies on for one step, towards a finger or on its own way
    static glide = function(fx, fy) {
        phase += 1 / 60;
        var tx = 25 * sin(phase * 0.47 + 0.4), ty = 10 * sin(phase * 0.94 + 1.1), d;
        if (fx != undefined) { tx = fx; ty = fy; }
        d = angle_difference(point_direction(hx, hy, tx, ty), turn);
        turn += clamp(d * 0.09, -2.6, 2.6);
        hx += dcos(turn) * 17.5 / 60;
        hy -= dsin(turn) * 17.5 / 60;
        hz = -3.6 + 1.9 * sin(phase * 1.15);
        array_insert(trail, 0, [hx, hy, hz]);
        if (array_length(trail) > 460) array_pop(trail);
    };
    repeat (story == 1 ? 2384 : 1300) glide(undefined, undefined);
    spine = [];
    static bones = function() {
        // one every cm, back along the way it came
        var n = 90, i, j = 0, gone = 0, want, a, b, d, k;
        spine = [];
        for (i = 0; i < n; i++) {
            want = i * 1.0;
            while (j < array_length(trail) - 2) {
                a = trail[j]; b = trail[j + 1];
                d = point_distance_3d(a[0], a[1], a[2], b[0], b[1], b[2]);
                if (gone + d >= want) break;
                gone += d; j++;
            }
            a = trail[j]; b = trail[j + 1];
            d = max(0.0001, point_distance_3d(a[0], a[1], a[2], b[0], b[1], b[2]));
            k = clamp((want - gone) / d, 0, 1);
            var w = 0.55 * sin(clock * 4.2 - i * 0.16) * min(1, i / 14), px = (a[1] - b[1]) / d, py = -(a[0] - b[0]) / d;
            spine[i] = [lerp(a[0], b[0], k) + px * w, lerp(a[1], b[1], k) + py * w, lerp(a[2], b[2], k)];
        }
    };
    static thick = function(i) { return i < 12 ? lerp(1.0, 1.25, i / 12) : (i < 40 ? lerp(1.25, 1.75, sin((i - 12) / 28 * pi / 2)) : lerp(1.75, 0.22, power((i - 40) / 49, 1.15))); };
    bones();

    world_things = function() {
        var i, a, b, q, r, m = matrix_build_identity(), n = array_length(spine);
        put(water, m);
        for (i = 0; i < array_length(drift); i++) { q = drift[i]; if (near_screen(q[0], q[1], 9)) put(clouds[q[3]], gps_at(q[0], q[1], q[2], 1, 0, q[4])); }
        for (i = 0; i < array_length(lanterns); i++) { q = lanterns[i]; if (!shadow_pass && near_screen(q[0], q[1], 2)) put(lantern, gps_at(q[0] + 0.4 * sin(clock * 0.7 + q[4]), q[1], q[2], 1, 0, q[3])); }
        for (i = 1; i < n - 1; i++) {
            a = spine[i]; b = spine[i - 1];
            if (!near_screen(a[0], a[1], 4)) continue;
            r = thick(i);
            q = gps_between(a[0], a[1], a[2], b[0], b[1], b[2], r);
            put(scale_piece, q);
            if (i > 2 && i mod 2 == 0) put(fin, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, 2.2, 1, 1), q));
        }
        q = [14, 46];
        for (i = 0; i < 4; i++) {
            r = q[i div 2] + (i mod 2) * 3;
            a = spine[r]; b = spine[r - 1];
            if (!near_screen(a[0], a[1], 5)) continue;
            m = gps_between(a[0], a[1], a[2], b[0], b[1], b[2], 1);
            put(leg, matrix_multiply(matrix_multiply(matrix_build(0, 0, 0, 0, 0, 14 * sin(clock * 3 + i * 1.7), 1.15, (i mod 2) * 2 - 1, 1.15), gps_at(0, ((i mod 2) * 2 - 1) * thick(r) * 0.8, -0.2)), m));
        }
        a = spine[0]; b = spine[3];
        if (near_screen(a[0], a[1], 7)) {
            r = point_distance(a[0], a[1], b[0], b[1]);
            m = matrix_multiply(gps_joint(0, 0, 0, darctan2(a[2] - b[2], r), 0, 6 * sin(clock * 2)), gps_at(a[0], a[1], a[2], (a[0] - b[0]) / r, (a[1] - b[1]) / r, 1.28));
            put(head, m);
            put(jaw, matrix_multiply(gps_joint(0.5, 0, -0.42, -6 - 30 * min(1, fire * 3)), m));
        }
        a = spine[n - 1]; b = spine[n - 2];
        put(tuft, gps_between(a[0], a[1], a[2], b[0], b[1], b[2], 1));
    };
    step_ = function() {
        var i, q, f = finger(), a, b, r, fx, fy;
        glide(f == undefined ? undefined : f[0], f == undefined ? undefined : f[1]);
        bones();
        for (i = 0; i < array_length(drift); i++) { q = drift[i]; q[0] += q[5] / 60; if (q[0] > 50) q[0] = -50; }
        for (i = 0; i < array_length(lanterns); i++) { q = lanterns[i]; q[2] += 0.28 / 60; q[1] -= 0.25 / 60; q[0] += 0.3 / 60; if (q[2] > -0.9) { q[2] = -9.5; q[0] = between(-36, 36); q[1] = between(-19, 19); } }
        // it breathes fire for a while, and then it waits
        if (f != undefined && fire_at > clock + 0.3 && fire <= 0) fire_at = clock + 0.3;
        fire = clock > fire_at && clock < fire_at + 1.7 ? min(1, fire + 0.1) : max(0, fire - 0.08);
        if (clock > fire_at + 4.4) fire_at = clock;
        a = spine[0]; b = spine[3];
        r = point_distance(a[0], a[1], b[0], b[1]);
        fx = (a[0] - b[0]) / r; fy = (a[1] - b[1]) / r;
        var mx = a[0] + fx * 4.2, my = a[1] + fy * 4.2;
        if (fire > 0.3) repeat (5) {
            var v = between(15, 30), w = between(-0.20, 0.20), x_ = fx - fy * w, y_ = fy + fx * w;
            spark(mx + between(-0.3, 0.3), my + between(-0.3, 0.3), a[2] - 0.2, x_ * v + fx * 17, y_ * v + fy * 17, between(-2.5, 1.5), between(0.35, 0.75), 0.55, between(2.0, 3.6), #ff6a14, 0.36, 1 + dice(0.99));
        }
        // golden dust where it flew
        q = spine[floor(dice(88))];
        spark(q[0] + between(-1.5, 1.5), q[1] + between(-1.5, 1.5), q[2] + 1, between(-1, 1), between(-1, 1), between(-0.5, 0.5), between(0.8, 1.8), 0.14, 0.05, #ffc850, 1, 0);
        lamps = [];
        if (fire > 0) array_push(lamps, [mx + fx * 5, my + fy * 5, a[2] + 1.5, 17, 4.5 * fire, 1.9 * fire, 0.4 * fire]);
        array_push(lamps, [a[0], a[1], a[2] + 3.5, 11, 0.9, 0.55, 0.3]);
        for (i = 0; i < 6; i++) { q = lanterns[i * 7]; array_push(lamps, [q[0], q[1], q[2] + 0.5, 9, 1.9, 0.85, 0.25]); }
        if (story == 1) {
            // close to its head first, then back until all sixteen are seen
            fly([[0, 0, 15, 13, 0, 0, -2, 38], [2.2, 0, 16, 15, 0, 0, -2, 38], [4.6, 1, 28, 32, 4, 0.5, 0, 38], [7.5, 6, 31, 42, 0, 0.5, 0, 36], [11.5, -4, 30, 44, 0, 0.5, 0, 36]]);
            i = 1 - gps_soft((clock - 1.4) / 3);
            at = [lerp(at[0], a[0] - 1, i), lerp(at[1], a[1] * 0.8, i), at[2]];
            eye[0] += (a[0] * 0.9 + 2) * i;
            eye[1] += a[1] * 0.5 * i;
        } else fly([[0, 0, 33, 46, 0, 0.5, 0, 36], [9, 9, 31, 44, 0, 0.5, 0, 36], [18, -8, 32, 45, 0, 0.5, 0, 36], [30, 0, 33, 46, 0, 0.5, 0, 36]]);
    };
    step_();
}
