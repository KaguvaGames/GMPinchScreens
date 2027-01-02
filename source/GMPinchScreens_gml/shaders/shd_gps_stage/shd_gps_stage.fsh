// Light, shadows and materials. gm_BaseTexture: how far the first thing under the sun is
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec3 v_sun;
varying vec3 v_own;
uniform vec4 u_what;            // 1: for the shadows, time, points of the shadow picture, the ground's height
uniform vec4 u_eye;             // w: how far it is clear
uniform vec4 u_dir;             // to the sun; how soft the light is
uniform vec4 u_sun;             // its colour; w: 1 when it comes through a window
uniform vec4 u_sky;             // light from above; w: how much fog
uniform vec4 u_low;             // light from below
uniform vec4 u_far;             // the colour of the distance
uniform vec4 u_tint;            // a colour for the whole thing; w: how much
uniform vec4 u_lamp[8];         // place, how far it reaches
uniform vec4 u_shine[8];        // colour
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float depth_at(vec2 p) { return dot(texture2D(gm_BaseTexture, p).rgb, vec3(1.0, 0.00392157, 0.0000153787)); }
float shadow(vec3 n)
{
    vec2 p = vec2(v_sun.x, -v_sun.y) * 0.5 + 0.5;
    if (p.x < 0.01 || p.y < 0.01 || p.x > 0.99 || p.y > 0.99) return 1.0;
    float z = v_sun.z - 0.0007 - 0.0016 * (1.0 - max(dot(n, u_dir.xyz), 0.0));
    float s = 0.0;
    float a = hash(gl_FragCoord.xy) * 6.283;
    vec2 r = vec2(cos(a), sin(a)) * u_dir.w / u_what.z;
    for (int i = 0; i < 12; i++)
    {
        float k = sqrt((float(i) + 0.5) / 12.0);
        r = vec2(r.x * -0.7374 - r.y * 0.6755, r.x * 0.6755 + r.y * -0.7374);
        s += step(z, depth_at(p + r * k));
    }
    return s / 12.0;
}
float window_light(vec2 p)      // the sun through a window with bars
{
    p = vec2(p.x * 0.94 + p.y * 0.34, p.y * 0.94 - p.x * 0.34) - vec2(-3.0, -1.0);
    vec2 a = abs(p) / vec2(36.0, 21.0);
    float in_ = smoothstep(1.05, 0.94, a.x) * smoothstep(1.06, 0.92, a.y);
    vec2 b = abs(vec2(mod(p.x, 24.0) - 12.0, p.y));
    return in_ * smoothstep(0.5, 1.7, b.x) * smoothstep(0.5, 1.7, b.y);
}
void main()
{
    if (u_what.x > 0.5)
    {
        float d = clamp(v_sun.z, 0.0, 0.9999);
        vec3 e = fract(d * vec3(1.0, 255.0, 65025.0));
        gl_FragColor = vec4(e.x - e.y / 255.0, e.y - e.z / 255.0, e.z, 1.0);
        return;
    }
    vec3 p = v_world;
    vec3 n = normalize(v_normal);
    vec3 to = normalize(u_eye.xyz - p);
    if (dot(n, to) < 0.0) n = -n;
    vec3 c = v_colour.rgb * v_colour.rgb;
    vec3 own = vec3(0.0);
    float m = floor(v_colour.a * 255.0 + 0.5);
    float gloss = 0.10;
    float hard = 18.0;
    float thin = 0.0;
    float rim = 0.9;
    if (m > 252.5) { }
    else if (m > 247.5) own = c * 2.6;                          // light
    else if (m > 242.5)                                         // grass
    {
        float a = noise(p.xy * 0.22) * 0.6 + noise(p.xy * 0.9 + 4.0) * 0.4;
        float b = noise(p.xy * vec2(7.0, 6.0)) * 0.6 + noise(p.xy * 17.0) * 0.4;
        c *= mix(vec3(0.66, 0.84, 0.50), vec3(1.32, 1.14, 0.78), smoothstep(0.25, 0.75, a)) * (0.76 + 0.44 * b);
        gloss = 0.02;
    }
    else if (m > 237.5)                                         // small stones: the bed of the rails
    {
        c *= 0.55 + 0.9 * hash(floor(p.xy * 9.0)) * noise(p.xy * 11.0) + 0.2;
    }
    else if (m > 232.5)                                         // the table: planks
    {
        float plank = floor(p.y / 9.2 + 0.35);
        float in_ = fract(p.y / 9.2 + 0.35);
        vec2 q = vec2(p.x + plank * 37.1, p.y);
        float wave = noise(vec2(q.x * 0.06, q.y * 0.3 + plank * 9.0)) * 7.0 + noise(vec2(q.x * 0.2, q.y * 1.1)) * 1.2;
        float grain = 0.5 + 0.5 * sin(q.y * 3.0 + wave * 4.2);
        float fine = noise(vec2(q.x * 0.5, q.y * 23.0));
        c *= mix(vec3(0.60, 0.53, 0.47), vec3(1.10, 1.05, 1.0), grain * 0.5 + fine * 0.4) * (0.84 + 0.26 * hash(vec2(plank, 4.0)));
        c *= 1.0 - 0.8 * smoothstep(0.011, 0.0, min(in_, 1.0 - in_));
        gloss = 0.16 + 0.16 * fine;
        hard = 22.0;
    }
    else if (m > 227.5)                                         // a roof
    {
        vec2 q = vec2(v_own.x + v_own.y, v_own.z) * vec2(5.0, 7.0);
        q.x += 0.5 * mod(floor(q.y), 2.0);
        vec2 f = fract(q);
        c *= (0.76 + 0.4 * hash(floor(q))) * (0.62 + 0.5 * smoothstep(0.0, 0.5, f.y));
    }
    else if (m > 222.5)                                         // water
    {
        float t = u_what.y;
        vec2 q = p.xy * 1.3;
        float a = noise(q + vec2(t * 0.5, t * 0.3)) + noise(q * 1.9 - vec2(t * 0.6, -t * 0.4));
        float b = noise(q + vec2(0.1, 0.0) + vec2(t * 0.5, t * 0.3)) + noise(q * 1.9 + vec2(0.19, 0.0) - vec2(t * 0.6, -t * 0.4));
        float d = noise(q + vec2(0.0, 0.1) + vec2(t * 0.5, t * 0.3)) + noise(q * 1.9 + vec2(0.0, 0.19) - vec2(t * 0.6, -t * 0.4));
        n = normalize(vec3((a - b) * 1.3, (a - d) * 1.3, 1.0));
        gloss = 1.3;
        hard = 120.0;
        c *= 0.7 + 0.3 * a;
        c += u_far.rgb * pow(1.0 - max(dot(n, to), 0.0), 3.0) * 0.8;
    }
    else if (m > 217.5)                                         // clouds
    {
        float a = noise(p.xy * 0.9 + u_what.y * 0.10) * 0.6 + noise(p.xy * 2.3 - u_what.y * 0.14) * 0.4;
        n = normalize(n + vec3((a - 0.5) * 0.9, (0.5 - a) * 0.9, 0.55));
        thin = 0.7;
        c *= 0.78 + 0.44 * a;
        gloss = 0.0;
        rim = 2.0;
    }
    else if (m > 212.5)                                         // the dragon's scales: along its body, around it
    {
        float side = atan(v_own.y, v_own.z) / 6.2832 + 0.5;
        vec2 q = vec2(v_own.x * 5.0, side * 26.0);
        q.y += 0.5 * mod(floor(q.x), 2.0);
        vec2 f = fract(q) - vec2(0.15, 0.5);
        float d = length(f * vec2(0.9, 1.25));
        c *= (0.60 + 0.5 * hash(floor(q))) * (0.45 + 0.75 * smoothstep(0.75, 0.25, d)) * 1.25;
        c = mix(c, vec3(1.0, 0.62, 0.16), smoothstep(0.50, 0.58, d) * smoothstep(0.72, 0.60, d) * 0.8);
        c = mix(c, vec3(0.90, 0.62, 0.28) * (0.7 + 0.3 * step(0.25, fract(v_own.x * 3.0))), smoothstep(-0.45, -0.75, v_own.z));
        gloss = 0.55;
        hard = 40.0;
    }
    else if (m > 207.5) { thin = 0.75; c *= 0.80 + 0.35 * noise(v_own.xy * 7.0 + v_own.z * 5.0); }      // leaves
    else if (m > 202.5) { gloss = 1.4; hard = 60.0; }           // metal
    else if (m > 197.5)                                         // the rink: shiny, with a fine grid
    {
        vec2 g = abs(fract(p.xy / 1.0) - 0.5);
        c *= 1.0 + 1.3 * smoothstep(0.465, 0.49, max(g.x, g.y));
        gloss = 0.22;
        hard = 60.0;
    }
    else { thin = 0.35; gloss = 0.22; hard = 14.0; }            // rubber
    c = mix(c, u_tint.rgb, u_tint.w);
    float ndl = dot(n, u_dir.xyz);
    float lit = max(ndl * (1.0 - thin * 0.5) + thin * 0.5, 0.0);
    if (lit > 0.0) lit *= shadow(n);
    if (u_sun.w > 0.5) lit *= 0.10 + 0.90 * window_light(p.xy + u_dir.xy / u_dir.z * -p.z);
    float up = 0.5 + 0.5 * n.z;
    float low = 0.60 + 0.40 * smoothstep(-0.05, 1.1, p.z - u_what.w);
    vec3 light = u_sun.rgb * lit + mix(u_low.rgb, u_sky.rgb, up) * low;
    vec3 half_ = normalize(u_dir.xyz + to);
    vec3 shine = u_sun.rgb * pow(max(dot(n, half_), 0.0), hard) * gloss * step(0.0, ndl) * min(lit * 2.0, 1.0);
    for (int i = 0; i < 8; i++)
    {
        if (u_lamp[i].w < 0.01) continue;
        vec3 l = u_lamp[i].xyz - p;
        float d = length(l);
        float k = max(1.0 - d / u_lamp[i].w, 0.0);
        k *= k;
        l /= max(d, 0.01);
        light += u_shine[i].rgb * k * (max(dot(n, l), 0.0) * 0.85 + 0.15);
        shine += u_shine[i].rgb * k * pow(max(dot(n, normalize(l + to)), 0.0), hard) * gloss;
    }
    float edge = pow(1.0 - max(dot(n, to), 0.0), 3.0);
    vec3 x = c * light + shine + own + (c + 0.03) * u_sky.rgb * edge * rim;
    float far = length(u_eye.xyz - p);
    x = mix(x, u_far.rgb, clamp(1.0 - exp(-max(far - u_eye.w, 0.0) * u_sky.w), 0.0, 1.0));
    gl_FragColor = vec4(sqrt(clamp(x * 0.33, 0.0, 1.0)), 1.0);      // room for bright light: shd_gps_post gives it back
}
