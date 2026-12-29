// A table with five devices on it, drawn for every pixel by following its ray. All lengths are mm: x to the right, y towards the
// viewer, z up. The glass lies at z = 0, the wood at z = -8. The glass of a device that has joined is a window into one sea.
varying vec2 v_uv;
uniform vec3 u_eye;
uniform vec3 u_right;
uniform vec3 u_up;
uniform vec3 u_ahead;
uniform vec4 u_place[5];    // middle of a device, cos and sin of how it is turned
uniform vec4 u_size[5];     // half its width and height, how far it has joined (0 to 1), a flash
uniform vec4 u_ring[4];     // waves on the water: x, y, age in seconds, strength
uniform vec3 u_whale;       // its middle
uniform vec4 u_pose;        // yaw as cos and sin, how the body bends up, half its length
uniform vec2 u_pitch;       // cos and sin
uniform vec2 u_time;        // seconds, and how much of the sea's life is there

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float noise(vec2 p)
{
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float smin(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }

// the nearest device: distance to its outline; which.xy the place on it, .z joined, .w flash
float devices(vec2 p, out vec4 which, out vec2 half_size)
{
    float best = 1000.0;
    which = vec4(0.0);
    half_size = vec2(1.0);
    for (int i = 0; i < 5; i++)
    {
        vec2 q = p - u_place[i].xy;
        q = vec2(q.x * u_place[i].z + q.y * u_place[i].w, q.y * u_place[i].z - q.x * u_place[i].w);
        vec2 e = abs(q) - u_size[i].xy + 5.0;
        float d = length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - 8.0;      // the edge of the case is 3 mm wide
        if (d < best) { best = d; which = vec4(q, u_size[i].zw); half_size = u_size[i].xy; }
    }
    return best;
}

// ---- the whale, in its own space: nose at x = 1, tail at x = -1, z up
vec3 to_whale(vec3 p)
{
    p -= u_whale;
    p.xy = vec2(p.x * u_pose.x + p.y * u_pose.y, p.y * u_pose.x - p.x * u_pose.y);
    p.xz = vec2(p.x * u_pitch.x + p.z * u_pitch.y, p.z * u_pitch.x - p.x * u_pitch.y);
    p /= u_pose.w;
    p.z += u_pose.z * p.x * p.x;
    float back = clamp(0.45 - p.x, 0.0, 1.6);
    p.z -= 0.075 * back * back * sin(u_time.x * 2.6 + p.x * 2.2);
    return p;
}
float whale(vec3 p)
{
    float s = clamp(p.x * 0.5 + 0.5, 0.002, 0.998);
    float r = 0.40 * pow(s, 0.85) * pow(1.0 - s, 0.40);
    float over = max(abs(p.x) - 1.0, 0.0);
    vec2 c = vec2(p.y, p.z + 0.05 * s * s) / vec2(1.06, p.z < 0.0 ? 1.0 : 0.88);
    float d = length(vec2(max(length(c) - r, 0.0), over)) + min(length(c) - r, 0.0);
    d *= 0.75;
    float y = abs(p.y);
    // the fluke
    float v = y / 0.40;
    float w = 0.15 * sqrt(max(1.0 - v, 0.0)) + 0.012;
    vec3 f = vec3(p.x + 0.93 + 0.34 * v * v + 0.05 * v, max(y - 0.38, 0.0), p.z);
    float fl = length(vec3(max(abs(f.x) - w * 0.8, 0.0), f.y, max(abs(f.z) - 0.010, 0.0))) - 0.012;
    d = smin(d, fl * 0.7, 0.05);
    // the long side fins
    float out_ = y - 0.13;
    float beat = 0.16 * sin(u_time.x * 1.3) - 0.10;
    v = clamp(out_ / 0.46, 0.0, 1.0);
    vec3 g = vec3(p.x - 0.30 + 0.34 * v + 0.10 * v * v, max(max(-out_, out_ - 0.46), 0.0), p.z + 0.09 - beat * v * 0.8);
    w = 0.085 * (1.0 - 0.72 * v * v) + 0.008 * sin(v * 34.0) * v;
    float fi = length(vec3(max(abs(g.x) - w, 0.0), g.y, max(abs(g.z) - 0.010, 0.0))) - 0.012;
    d = smin(d, fi * 0.7, 0.04);
    // the small one on its back
    vec3 b = vec3(p.x + 0.36 + 0.9 * (p.z - 0.10), y, max(p.z - 0.13, 0.0));
    float bk = length(vec3(max(abs(b.x) - max(0.07 - b.z * 1.2, 0.0), 0.0), b.y, max(b.z - 0.045, 0.0))) - 0.010;
    return smin(d, bk * 0.6, 0.06);
}
float march_whale(vec3 o, vec3 dir)
{
    vec3 c = o - u_whale;
    float R = u_pose.w * 1.32, b = dot(c, dir), h = b * b - dot(c, c) + R * R;
    if (h < 0.0) return -1.0;
    h = sqrt(h);
    float t = max(-b - h, 0.0), end = -b + h;
    for (int i = 0; i < 72; i++)
    {
        float d = whale(to_whale(o + dir * t)) * u_pose.w;
        if (d < 0.10) return t;
        t += d * 0.82;
        if (t > end) break;
    }
    return -1.0;
}
vec3 whale_normal(vec3 p)
{
    vec2 e = vec2(0.35, -0.35);
    return normalize(e.xyy * whale(to_whale(p + e.xyy)) + e.yyx * whale(to_whale(p + e.yyx)) + e.yxy * whale(to_whale(p + e.yxy)) + e.xxx * whale(to_whale(p + e.xxx)));
}

float net(vec2 p, float t)      // the bright net that waves throw on things under water
{
    vec2 q = p;
    float s = 0.0;
    for (int i = 0; i < 3; i++)
    {
        q += vec2(sin(q.y * 1.3 + t * 0.9), cos(q.x * 1.2 - t * 0.7)) * 0.7;
        s += abs(sin(q.x + q.y * 0.6 + t * 0.4) * cos(q.y - q.x * 0.4));
        q = q * 1.55 + 2.3;
    }
    return pow(clamp(1.0 - s * 0.52, 0.0, 1.0), 2.5) * 1.6;
}
vec3 whale_colour(vec3 p, vec3 dir, vec3 sun, float deep)
{
    vec3 n = whale_normal(p), q = to_whale(p);
    float belly = smoothstep(0.02, -0.07, q.z + 0.03 * sin(q.x * 9.0));
    vec3 c = mix(vec3(0.075, 0.15, 0.25), vec3(0.16, 0.30, 0.42), noise(q.xy * 14.0) * 0.5 + 0.2);
    vec3 pale = vec3(0.86, 0.90, 0.88);
    float grooves = smoothstep(0.35, 0.9, abs(sin(q.y * 95.0))) * smoothstep(0.0, 0.2, q.x);
    pale *= 1.0 - 0.38 * grooves;
    c = mix(c, pale, belly);
    float spots = smoothstep(0.76, 0.84, noise(q.xy * 30.0 + 7.0)) * smoothstep(0.35, 0.8, q.x);
    c = mix(c, vec3(0.75, 0.80, 0.78), spots * 0.7 * (1.0 - belly));
    float eye = length(vec2(q.x - 0.60, q.z + 0.045));
    if (abs(q.y) > 0.08) { c = mix(c, vec3(0.80, 0.84, 0.84), smoothstep(0.034, 0.028, eye)); c = mix(c, vec3(0.01), smoothstep(0.024, 0.019, eye)); c += smoothstep(0.008, 0.005, length(vec2(q.x - 0.607, q.z + 0.037))); }
    float mouth = abs(q.z + 0.075 - 0.10 * (q.x - 0.6) * (q.x - 0.6) - 0.03 * (q.x - 0.6));
    c *= 1.0 - 0.6 * smoothstep(0.010, 0.004, mouth) * smoothstep(0.50, 0.56, q.x);
    float lit = max(dot(n, sun), 0.0), sky = 0.5 + 0.5 * n.z;
    if (deep > 0.0)
    {
        vec3 l = vec3(0.30, 0.85, 1.0) * (0.30 + 0.75 * sky) + vec3(0.8, 1.0, 0.95) * net(p.xy * 0.055, u_time.x) * max(n.z, 0.0) * 1.3;
        c *= l * 1.35;
        c += vec3(0.10, 0.5, 0.7) * pow(1.0 - max(-dot(n, dir), 0.0), 3.0) * 0.7;
        return c;
    }
    c *= vec3(1.0, 0.92, 0.80) * lit * 2.3 + vec3(0.50, 0.62, 0.78) * sky * 1.15 + vec3(0.10, 0.42, 0.50) * (1.0 - sky);
    vec3 half_ = normalize(sun - dir);
    c += vec3(1.0, 0.95, 0.85) * (pow(max(dot(n, half_), 0.0), 60.0) * 1.1 + pow(max(dot(n, half_), 0.0), 12.0) * 0.16);
    return c + vec3(0.35, 0.5, 0.65) * pow(1.0 - max(-dot(n, dir), 0.0), 4.0) * 0.6;
}

// little fish, all of one layer swim the same way
float fish(vec2 p, float size, float t, float seed)
{
    p.x -= t * 14.0;
    p.y += 5.0 * sin(p.x * 0.02 + seed + t * 0.3);
    vec2 c = floor(p / size), q = p - (c + 0.5) * size;
    float h = hash(c + seed);
    if (h < 0.76) return 0.0;
    q += (vec2(hash(c + seed + 3.1), hash(c + seed + 5.7)) - 0.5) * size * 0.5;
    q.y += 0.6 * sin(q.x * 0.8 - t * 9.0 + h * 40.0) * smoothstep(2.0, -5.0, q.x);
    float body = length(q * vec2(0.30, 1.05)) - 1.0;
    vec2 k = q + vec2(4.4, 0.0);
    float tail = max(abs(k.y) + k.x * 0.9 - 0.6, -k.x - 1.7);
    return smoothstep(0.45, -0.1, min(body, tail));
}
vec3 sea(vec3 o, vec3 dir)      // o on the glass
{
    float t = u_time.x;
    float ground = -118.0, far = (ground - o.z) / dir.z;
    vec3 p = o + dir * far;
    float dune = noise(p.xy * 0.022) * 0.7 + noise(p.xy * 0.06 + 4.0) * 0.3;
    vec3 c = mix(vec3(0.02, 0.16, 0.30), vec3(0.16, 0.50, 0.56), dune);
    c *= 0.62 + 0.5 * smoothstep(-0.7, 0.9, sin(p.y * 0.5 + 9.0 * dune + 2.0 * noise(p.xy * 0.05))) * 0.35;
    c += vec3(0.35, 0.85, 0.80) * net(p.xy * 0.035, t) * 0.42;
    // coral: bright cushions here and there
    vec2 cell = floor(p.xy / 34.0), in_cell = p.xy - (cell + 0.5) * 34.0;
    float h = hash(cell + 2.7);
    if (h > 0.66)
    {
        in_cell += (vec2(hash(cell + 8.1), hash(cell + 1.9)) - 0.5) * 14.0;
        float a = atan(in_cell.y, in_cell.x), r = length(in_cell) / (7.0 + 7.0 * h) + 0.10 * sin(a * 7.0 + h * 30.0) + 0.05 * sin(a * 17.0);
        vec3 k = mix(vec3(1.0, 0.42, 0.42), vec3(0.95, 0.62, 0.30), fract(h * 23.0));
        if (fract(h * 51.0) > 0.6) k = vec3(0.70, 0.45, 0.95);
        k *= 0.55 + 0.7 * (1.0 - r) + 0.10 * sin(r * 22.0);
        c = mix(c, k * vec3(0.75, 0.9, 1.0), smoothstep(1.0, 0.9, r) * 0.85);
    }
    c = mix(c, vec3(0.015, 0.16, 0.34), 0.42);
    float shade = 0.0;
    // fish at three depths
    for (int i = 0; i < 3; i++)
    {
        float z = -84.0 + 27.0 * float(i);
        vec2 q = (o + dir * ((z - o.z) / dir.z)).xy;
        float f = fish(q * (1.0 - 0.13 * float(i)), 27.0, t + float(i) * 11.0, float(i) * 13.0) * u_time.y;
        vec3 k = i == 0 ? vec3(0.95, 0.55, 0.25) : (i == 1 ? vec3(1.0, 0.82, 0.30) : vec3(0.55, 0.95, 1.0));
        c = mix(c, k * (0.55 + 0.2 * float(i)) , f * 0.9);
    }
    // light from above
    float shaft = noise(vec2(o.x * 0.035 + dir.x * 2.0 + t * 0.12, 3.0)) * noise(vec2(o.x * 0.09 - o.y * 0.03 - t * 0.1, 8.0));
    c += vec3(0.25, 0.75, 0.85) * shaft * 0.34;
    return c;
}

vec3 wood(vec2 p)
{
    float plank = floor(p.y / 92.0 + 0.35), in_ = fract(p.y / 92.0 + 0.35);
    vec2 q = vec2(p.x + plank * 371.0, p.y);
    float wave = noise(vec2(q.x * 0.006, q.y * 0.03 + plank * 9.0)) * 7.0 + noise(vec2(q.x * 0.02, q.y * 0.11)) * 1.2;
    float grain = 0.5 + 0.5 * sin(q.y * 0.30 + wave * 4.2);
    float fine = noise(vec2(q.x * 0.05, q.y * 2.3));
    vec3 c = mix(vec3(0.33, 0.20, 0.125), vec3(0.58, 0.385, 0.25), grain * 0.55 + fine * 0.35);
    c *= 0.86 + 0.22 * hash(vec2(plank, 4.0));
    return c * (1.0 - 0.75 * smoothstep(0.012, 0.0, min(in_, 1.0 - in_)));
}
float window_light(vec2 p)      // the sun through a window with bars, on the table
{
    p = vec2(p.x * 0.94 + p.y * 0.34, p.y * 0.94 - p.x * 0.34) - vec2(-10.0, -20.0);
    vec2 a = abs(p) / vec2(255.0, 178.0);
    float in_ = smoothstep(1.06, 0.90, a.x) * smoothstep(1.08, 0.88, a.y);
    vec2 b = abs(vec2(mod(p.x, 170.0) - 85.0, p.y));
    return in_ * (0.25 + 0.75 * smoothstep(3.0, 15.0, b.x) * smoothstep(3.0, 15.0, b.y));
}

void main()
{
    vec2 s = v_uv * 2.0 - 1.0;
    vec3 dir = normalize(u_ahead + u_right * s.x - u_up * s.y), o = u_eye, sun = normalize(vec3(-0.45, -0.40, 0.80));
    float t0 = -o.z / dir.z;
    vec3 g = o + dir * t0;      // on the glass
    vec4 w;
    vec2 size;
    float d = devices(g.xy, w, size);
    vec3 c;
    float seen = 100000.0, water = 0.0;
    if (d < 0.0)
    {
        vec2 e = abs(w.xy) - size + 3.0;
        float glass = length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - 3.0;
        // waves bend the view
        vec2 bend = vec2(0.0);
        float crest = 0.0;
        for (int i = 0; i < 4; i++)
        {
            vec2 q = g.xy - u_ring[i].xy;
            float r = length(q) + 0.01, x = (r - u_ring[i].z * 105.0) / 13.0;
            float k = u_ring[i].w * exp(-x * x) * exp(-u_ring[i].z * 0.75);
            bend += q / r * k * cos(x * 3.0);
            crest += k * (0.5 + 0.5 * cos(x * 3.0));
        }
        vec3 n = normalize(vec3(bend * 0.42 + 0.018 * vec2(sin(g.x * 0.12 + u_time.x * 1.7) + sin(g.y * 0.19 - u_time.x), cos(g.y * 0.14 + u_time.x * 1.3)), 1.0));
        vec3 in_dir = normalize(dir + vec3(-n.xy * 0.32, 0.0));
        water = smoothstep(0.35, -0.35, glass);
        vec3 sea_ = vec3(0.0);
        if (water > 0.0 && w.z > 0.003)
        {
            sea_ = sea(g, in_dir);
            float tw = march_whale(g, in_dir);
            if (tw >= 0.0)
            {
                vec3 p = g + in_dir * tw;
                float deep = clamp(-p.z / 125.0, 0.0, 1.0);
                sea_ = mix(whale_colour(p, in_dir, sun, 1.0), vec3(0.015, 0.20, 0.38), deep * 0.72);
            }
            else
            {
                float shade = whale(to_whale(g + in_dir * ((-118.0 - g.z) / in_dir.z) + vec3(0.0, 0.0, u_whale.z + 118.0))) * u_pose.w;
                if (u_whale.z < 0.0) sea_ *= 0.55 + 0.45 * smoothstep(-2.0, 14.0, shade);
            }
            sea_ += vec3(0.45, 0.95, 1.0) * crest * 0.85;
        }
        // a device alone: dark water, and a hint of light
        float pulse = 0.5 + 0.5 * sin(u_time.x * 2.4 + w.x * 0.03);
        vec3 alone = mix(vec3(0.012, 0.045, 0.085), vec3(0.03, 0.16, 0.25), noise(w.xy * 0.03 + u_time.x * 0.25)) * (0.75 + 0.4 * pulse);
        alone += vec3(0.05, 0.28, 0.38) * smoothstep(16.0, 0.0, -glass) * 0.45;
        c = mix(alone, sea_, smoothstep(0.0, 1.0, w.z));
        c += vec3(0.55, 0.95, 1.0) * w.w * (0.12 + 0.9 * smoothstep(13.0, 0.0, -glass));
        // the glass mirrors the window
        vec3 m = reflect(dir, n);
        vec2 sky = m.xy / max(m.z, 0.15);
        float fresnel = 0.03 + 0.55 * pow(1.0 - max(-dot(dir, n), 0.0), 4.0);
        float pane = smoothstep(0.55, 0.45, abs(sky.x + 0.75)) * smoothstep(0.62, 0.5, abs(sky.y + 0.95)) * smoothstep(0.015, 0.05, abs(sky.x + 0.75)) * smoothstep(0.015, 0.05, abs(sky.y + 0.95));
        c += (vec3(0.30, 0.36, 0.42) + pane * vec3(1.7, 1.5, 1.2)) * fresnel;
        // around it: a black edge, then metal
        vec3 rim = mix(vec3(0.014, 0.016, 0.02), vec3(0.50, 0.52, 0.56) * (0.75 + 0.5 * noise(w.xy * 0.05)), smoothstep(-0.95, -0.55, d));
        c = mix(rim, c, water);
        seen = t0;
    }
    else
    {
        // down the last 8 mm: the side of a device, or the wood
        float t = t0, t1 = (-8.0 - o.z) / dir.z, hit = 0.0;
        for (int i = 0; i < 14; i++)
        {
            float e = devices((o + dir * t).xy, w, size);
            if (e < 0.12) { hit = 1.0; break; }
            t += e / max(length(dir.xy), 0.05);
            if (t > t1) break;
        }
        if (hit > 0.5 && t < t1)
        {
            float z = (o + dir * t).z;
            c = mix(vec3(0.20, 0.21, 0.23), vec3(0.62, 0.64, 0.68), smoothstep(-8.0, -0.5, z)) * (0.6 + 0.4 * smoothstep(0.3, 0.8, abs(sin(z * 0.8))));
            seen = t;
        }
        else
        {
            vec3 p = o + dir * t1;
            float near_ = devices(p.xy, w, size), sh = devices(p.xy - sun.xy / sun.z * 7.0, w, size);
            float light = window_light(p.xy), dark = smoothstep(-2.0, 5.0, sh);
            // the whale's shadow while it flies
            if (u_whale.z > -60.0)
            {
                vec3 q = p;
                float close = 1.0;
                for (int i = 0; i < 10; i++)
                {
                    float e = whale(to_whale(q)) * u_pose.w;
                    if (q.z > -2.0) close = min(close, clamp(e * 0.16 + 0.05, 0.0, 1.0));
                    q += sun * max(e * 0.9, 4.0);
                }
                dark *= close;
            }
            c = wood(p.xy);
            c *= vec3(0.42, 0.45, 0.54) * (0.35 + 0.65 * smoothstep(0.0, 15.0, near_)) + vec3(1.55, 1.34, 1.05) * light * dark;
            // screens shine on the wood
            c += vec3(0.05, 0.22, 0.27) * exp(-max(near_, 0.0) * 0.09) * (0.25 + w.z + w.w * 3.0) * 0.55;
            vec3 half_ = normalize(sun - dir);
            c += vec3(0.6, 0.5, 0.4) * pow(max(half_.z, 0.0), 40.0) * 0.12 * light * dark;
            seen = t1;
        }
    }
    // the whale above the glass
    if (u_whale.z > -1.35 * u_pose.w)
    {
        float tw = march_whale(o, dir);
        if (tw >= 0.0 && tw < t0) c = whale_colour(o + dir * tw, dir, sun, 0.0);
    }
    c *= 1.0 - 0.33 * dot(s, s) * 0.5;
    c = c * (1.0 + c * 0.12) / (1.0 + c * 0.42) * 1.22;
    gl_FragColor = vec4(pow(max(c, 0.0), vec3(0.88)), 1.0);
}
