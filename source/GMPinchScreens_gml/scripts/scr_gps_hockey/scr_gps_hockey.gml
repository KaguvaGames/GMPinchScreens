// Air hockey for two on four phones: every puck crosses the edges, and is as large on each screen.
function gps_page_hockey(story = 0) {
    return new GpsHockey([[14, 6.5], [14, 6.5], [14, 6.5], [14, 6.5]],
        [[0, 0, PinchScreensEdge.Right, 0.5, 1, PinchScreensEdge.Left, 0.5], [0, 0, PinchScreensEdge.Bottom, 0.5, 2, PinchScreensEdge.Top, 0.5], [0, 2, PinchScreensEdge.Right, 0.5, 3, PinchScreensEdge.Left, 0.5]],
        [[0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0]], story);
}
function GpsHockey(sizes_, pinches_, apart_, story_) : GpsTable(sizes_, pinches_, apart_, true) constructor {
    story = story_;
    hint = "Hold a finger on the left half: you play the blue side.";
    ground = -1.5;
    deep = 8;
    bright = 1.0;
    glow = [0.16, 0.30, 0.46];
    world.to_sun = [-0.35, -0.45, 0.85];
    world.sun = [0.85, 0.95, 1.15];
    world.sky = [0.20, 0.26, 0.40];
    world.low = [0.08, 0.10, 0.18];
    world.far = [0.02, 0.03, 0.06];
    world.wide = 19;
    room_.sun = [0.85, 0.62, 0.42];
    room_.sky = [0.12, 0.13, 0.19];
    room_.low = [0.05, 0.05, 0.06];
    room_.far = [0.02, 0.02, 0.03];
    room_.wide = 34;
    look.glow = 1.2;
    look.pane = 0.3;
    W = (box[2] - box[0]) / 2;
    H = (box[3] - box[1]) / 2;
    goal = 3.0;                     // half its width
    var blue = #2a9cff, red = #ff3d5a, s, i, k, a, b;

    // ---- the rink
    s = new gps_shape().flat([-30, -20, ground], [30, -20, ground], [-30, 20, ground], [30, 20, ground], [0, 0, 1], #2b3a5c, GPS_RINK);
    static line_ = function(s, x0, y0, x1, y1, w, colour) { var z = ground + 0.02, d = point_direction(x0, y0, x1, y1), px = dsin(d) * w, py = dcos(d) * w; s.flat([x0 - px, y0 - py, z], [x0 + px, y0 + py, z], [x1 - px, y1 - py, z], [x1 + px, y1 + py, z], [0, 0, 1], colour, GPS_LIGHT); };
    static ring_ = function(s, xx, yy, r, from, to, w, colour) { for (var i = from; i < to; i += 6) line_(s, xx + dcos(i) * r, yy - dsin(i) * r, xx + dcos(i + 6.4) * r, yy - dsin(i + 6.4) * r, w, colour); };
    line_(s, 0, -H, 0, H, 0.07, #e8f0ff);
    ring_(s, 0, 0, 2.9, 0, 360, 0.07, #e8f0ff);
    ring_(s, 0, 0, 0.3, 0, 360, 0.16, #e8f0ff);
    line_(s, -W * 0.5, -H, -W * 0.5, H, 0.05, #1c6cb8);
    line_(s, W * 0.5, -H, W * 0.5, H, 0.05, #b82a44);
    ring_(s, -W, 0, 4.1, -90, 90, 0.07, blue);
    ring_(s, W, 0, 4.1, 90, 270, 0.07, red);
    for (i = -1; i <= 1; i += 2) for (k = -1; k <= 1; k += 2) ring_(s, i * W * 0.55, k * H * 0.58, 1.1, 0, 360, 0.05, i < 0 ? #1c6cb8 : #b82a44);
    // the cushions around it, with a tube of light
    for (k = -1; k <= 1; k += 2) {
        b = k < 0 ? blue : red;
        for (i = -1; i <= 1; i += 2) {
            s.box(k * W / 2, i * (H - 0.16), ground, W, 0.5, 0.75, #141a2c, GPS_METAL, 0.3).tube(k * 0.02, i * (H - 0.42), ground + 0.55, 0.07, k * (W - 0.3), i * (H - 0.42), ground + 0.55, 0.07, b, GPS_LIGHT, 8);
            s.box(k * (W - 0.16), i * (H + goal) / 2, ground, 0.5, H - goal, 0.75, #141a2c, GPS_METAL, 0.3).tube(k * (W - 0.42), i * (H - 0.42), ground + 0.55, 0.07, k * (W - 0.42), i * goal, ground + 0.55, 0.07, b, GPS_LIGHT, 8).ball(k * (W - 0.3), i * goal, ground + 0.45, 0.36, 0.36, 0.5, b, GPS_LIGHT, 14);
        }
        s.flat([k * (W - 0.55), -goal, ground + 0.03], [k * (W - 0.55), goal, ground + 0.03], [k * (W + 0.5), -goal, ground + 0.03], [k * (W + 0.5), goal, ground + 0.03], [0, 0, 1], #05070c);
    }
    rink = keep(s);
    mallets = [];
    for (i = 0; i < 2; i++) {
        b = i == 0 ? blue : red;
        s = new gps_shape().tube(0, 0, 0, 1.35, 0, 0, 0.42, 1.25, b, GPS_METAL, 40).tube(0, 0, 0.42, 1.25, 0, 0, 0.5, 1.05, b, GPS_METAL, 40).tube(0, 0, 0.44, 0.55, 0, 0, 1.15, 0.45, #f2f5fa, GPS_METAL, 30).ball(0, 0, 1.15, 0.52, 0.52, 0.24, #f2f5fa, GPS_METAL, 24);
        for (k = 0; k < 40; k++) s.tube(dcos(k * 9) * 1.1, dsin(k * 9) * 1.1, 0.5, 0.05, dcos(k * 9 + 9) * 1.1, dsin(k * 9 + 9) * 1.1, 0.5, 0.05, i == 0 ? #9fdcff : #ffc0c8, GPS_LIGHT, 6, false);
        array_push(mallets, { mesh: keep(s), x: i == 0 ? -9 : 9, y: 0, vx: 0, vy: 0, side: i == 0 ? -1 : 1, hit: 0, aim: 0 });
    }
    pucks = [];
    var starts = [[0, 0, 24, 9], [-3, 4, -18, -14], [4, -4, 15, 17]];
    var tones = [ #ffd23a, #5cff9a, #ff8af0];
    for (i = 0; i < 3; i++) {
        s = new gps_shape().tube(0, 0, 0, 0.82, 0, 0, 0.30, 0.82, #20242e, GPS_METAL, 36).tube(0, 0, 0.30, 0.66, 0, 0, 0.33, 0.66, tones[i], GPS_LIGHT, 32).tube(0, 0, 0.33, 0.44, 0, 0, 0.35, 0.44, #20242e, GPS_METAL, 28);
        for (k = 0; k < 30; k++) s.tube(dcos(k * 12) * 0.83, dsin(k * 12) * 0.83, 0.15, 0.06, dcos(k * 12 + 12) * 0.83, dsin(k * 12 + 12) * 0.83, 0.15, 0.06, tones[i], GPS_LIGHT, 6, false);
        array_push(pucks, { mesh: keep(s), tone: tones[i], x: starts[i][0], y: starts[i][1], vx: starts[i][2], vy: starts[i][3], turn: 0, wait: 0 });
    }
    goals = [0, 0];
    cheer = [0, 0];
    lamp_ = keep(new gps_shape().ball(0, 0, 0, 0.2, 0.2, 0.12, c_white, GPS_LIGHT, 12));
    dim = keep(new gps_shape().ball(0, 0, 0, 0.2, 0.2, 0.12, #2a3144, GPS_METAL, 12));
    cup_ = cup(-24, -15);
    pencil_ = pencil(17, 14.5, 12, #e8b020);
    table_things = function() { put(cup_, matrix_build_identity()); put(pencil_, matrix_build_identity()); };
    world_things = function() {
        var i, k, q;
        put(rink, matrix_build_identity());
        for (i = 0; i < 2; i++) { q = mallets[i]; put(q.mesh, gps_at(q.x, q.y, ground + 0.04)); }
        for (i = 0; i < 3; i++) { q = pucks[i]; if (q.wait <= 0) put(q.mesh, gps_at(q.x, q.y, ground + 0.05, dcos(q.turn), dsin(q.turn))); }
        // the goals so far, as lights on the cushion
        for (k = 0; k < 2; k++) for (i = 0; i < 7; i++) put(i < goals[k] ? (k == 0 ? lamp_ : lamp_) : dim, gps_at((k == 0 ? -1 : 1) * (1.2 + i * 0.62), -H + 0.12, ground + 0.78));
    };
    static burst = function(xx, yy, n, colour, speed) { repeat (n) { var a = dice(360), v = between(0.3, 1) * speed; spark(xx, yy, ground + 0.4, dcos(a) * v, dsin(a) * v, between(0, 5), between(0.25, 0.7), between(0.08, 0.2), 0.02, colour, 1, 0, 9); } };
    // a good stroke goes a little more towards the other goal than it was meant to
    static help = function(q, side) {
        var v = sqrt(q.vx * q.vx + q.vy * q.vy), t = point_direction(q.x, q.y, -side * W, between(-goal, goal) * 0.6);
        if (q.vx * side > 0) return;
        q.vx = lerp(q.vx, dcos(t) * v, 0.7);
        q.vy = lerp(q.vy, -dsin(t) * v, 0.7);
    };
    static think = function(m) {
        // the puck that comes closest to this side
        var i, q, best = undefined, far = 1000, t, tx, ty;
        for (i = 0; i < 3; i++) { q = pucks[i]; if (q.wait > 0) continue; t = (W - q.x * m.side) + (q.vx * m.side < 0 ? 9 : 0); if (t < far) { far = t; best = q; } }
        if (best == undefined) return [m.side * 10, 0];
        q = best;
        if (q.x * m.side > 1.5 && (q.vx * m.side < 12 || q.x * m.side < 9)) {
            // strike: from behind it, towards the other goal
            t = point_direction(q.x, q.y, -m.side * W, clamp(3.5 * sin(clock * 2.1 + m.side), -goal, goal));
            tx = q.x + q.vx * 0.05 - dcos(t) * (m.hit > 0 ? 3 : 1.2); ty = q.y + q.vy * 0.05 + dsin(t) * (m.hit > 0 ? 3 : 1.2);
            return [tx, ty];
        }
        return [m.side * 11, clamp(q.y * 0.4 + 1.6 * sin(clock * 1.7 + m.side), -goal, goal)];
    };
    step_ = function() {
        var i, j, k, m, q, t, d, nx, ny, v, f = finger(), dt = 1 / 60;
        fingers = [];
        for (i = 0; i < 2; i++) {
            m = mallets[i];
            m.hit = max(0, m.hit - dt);
            t = i == 0 && f != undefined ? f : think(m);
            t = [clamp(t[0], m.side < 0 ? -W + 3.5 : 1.5, m.side < 0 ? -1.5 : W - 3.5), clamp(t[1], -H + 3.5, H - 3.5)];
            // a hand does not jump
            var ax = (t[0] - m.x) * 15, ay = (t[1] - m.y) * 15, l = sqrt(ax * ax + ay * ay);
            if (l > 62) { ax *= 62 / l; ay *= 62 / l; }
            m.vx = lerp(m.vx, ax, 0.28); m.vy = lerp(m.vy, ay, 0.28);
            m.x += m.vx * dt; m.y += m.vy * dt;
            array_push(fingers, [m.x + m.side * 0.1, m.y, 0, i == 0 ? 20 : 160]);
        }
        for (var n = 0; n < 3; n++) for (i = 0; i < 3; i++) {
            q = pucks[i];
            if (q.wait > 0) { q.wait -= dt / 3; continue; }
            q.x += q.vx * dt / 3; q.y += q.vy * dt / 3;
            q.turn += q.vy * 0.15;
            if (abs(q.y) > H - 1.3) { q.y = sign(q.y) * (H - 1.3); q.vy *= -0.94; burst(q.x, sign(q.y) * (H - 0.5), 9, q.tone, 9); }
            if (abs(q.x) > W - 1.3) {
                if (abs(q.y) < goal - 0.5) {
                    if (abs(q.x) > W - 0.5) {
                        // a goal
                        k = q.x > 0 ? 0 : 1;
                        goals[k] = goals[k] >= 7 ? 1 : goals[k] + 1;
                        cheer[k] = 1;
                        burst(sign(q.x) * (W - 1.2), q.y, 70, q.tone, 26); burst(sign(q.x) * (W - 1.2), q.y, 50, k == 0 ? #6cc4ff : #ff8a9a, 20);
                        q.x = 0; q.y = between(-3, 3); q.vx = (k == 0 ? 1 : -1) * between(9, 14); q.vy = between(-9, 9); q.wait = 0.7;
                    }
                } else { q.x = sign(q.x) * (W - 1.3); q.vx *= -0.94; burst(sign(q.x) * (W - 0.5), q.y, 9, q.tone, 9); }
            }
            for (j = i + 1; j < 3; j++) {
                m = pucks[j];
                d = max(0.01, point_distance(q.x, q.y, m.x, m.y));
                if (d > 1.64 || m.wait > 0) continue;
                nx = (m.x - q.x) / d; ny = (m.y - q.y) / d;
                v = (q.vx - m.vx) * nx + (q.vy - m.vy) * ny;
                q.x -= nx * (1.65 - d) / 2; q.y -= ny * (1.65 - d) / 2; m.x += nx * (1.65 - d) / 2; m.y += ny * (1.65 - d) / 2;
                if (v > 0) { q.vx -= v * nx; q.vy -= v * ny; m.vx += v * nx; m.vy += v * ny; burst((q.x + m.x) / 2, (q.y + m.y) / 2, 14, c_white, 14); }
            }
            for (j = 0; j < 2; j++) {
                m = mallets[j];
                d = max(0.01, point_distance(q.x, q.y, m.x, m.y));
                if (d > 2.17) continue;
                nx = (q.x - m.x) / d; ny = (q.y - m.y) / d;
                v = (q.vx - m.vx) * nx + (q.vy - m.vy) * ny;
                q.x = m.x + nx * 2.18; q.y = m.y + ny * 2.18;
                if (v < 0) { q.vx -= 1.85 * v * nx; q.vy -= 1.85 * v * ny; m.hit = 0.22; if (v < -6) help(q, m.side); if (v < -6) burst(q.x - nx * 0.8, q.y - ny * 0.8, 20, j == 0 ? #7cd0ff : #ff9aa8, 20); }
            }
            v = max(0.01, sqrt(q.vx * q.vx + q.vy * q.vy));
            d = v > 46 ? 46 / v : (v < 12 ? 1.01 : 0.9994);
            q.vx *= d; q.vy *= d;
        }
        lamps = [];
        for (i = 0; i < 3; i++) {
            q = pucks[i];
            if (q.wait > 0) continue;
            for (k = 0; k < 3; k++) spark(q.x - q.vx * k / 180, q.y - q.vy * k / 180, ground + 0.15, q.vx * 0.04, q.vy * 0.04, 0, 0.42, 0.75, 0.1, q.tone, 0.16, 0);
            array_push(lamps, [q.x, q.y, ground + 1.0, 4.6, colour_get_red(q.tone) / 110, colour_get_green(q.tone) / 110, colour_get_blue(q.tone) / 110]);
        }
        for (i = 0; i < 2; i++) { cheer[i] = max(0, cheer[i] - dt * 1.1); m = mallets[i]; k = 1.3 + m.hit * 6; array_push(lamps, [m.x, m.y, ground + 1.5, 5, i == 0 ? 0.3 * k : 1.6 * k, 0.5 * k, i == 0 ? 1.7 * k : 0.5 * k]); }
        for (i = 0; i < 2; i++) if (cheer[i] > 0) array_push(lamps, [i == 0 ? W - 2 : 2 - W, 0, 2.5, 15, 5 * cheer[i] * (i == 0 ? 0.4 : 1), 2.4 * cheer[i], 5 * cheer[i] * (i == 0 ? 1 : 0.5)]);
        if (story == 1) fly([[0, -13, 15, 11, -2, 0.5, 0, 34], [3.2, -2, 20, 16, -0.5, 0.6, 0, 34], [6.5, 9, 19, 17, -0.6, 0.5, 0, 34], [10, 5, 22, 22, 0, 0.4, 0, 34], [14, 0, 22, 24, 0, 0.4, 0, 34]]);
        else fly([[0, 0, 22, 25, 0, 0.6, 0, 34], [12, 4, 21, 25, 0, 0.6, 0, 34], [24, -4, 21, 25, 0, 0.6, 0, 34], [36, 0, 22, 25, 0, 0.6, 0, 34]]);
    };
    step_();
}
