// v_at.z: 0 a soft ball, 1 to 2 torn like a flame or smoke (the part after the point makes each one different)
precision highp float;
varying vec3 v_at;
varying vec4 v_colour;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void main()
{
    vec2 p = v_at.xy * 2.0 - 1.0;
    float a = max(1.0 - dot(p, p), 0.0);
    a *= a;
    if (v_at.z > 0.5)
    {
        vec2 q = p * 1.8 + fract(v_at.z) * 91.0;
        float n = noise(q) * 0.6 + noise(q * 2.3) * 0.4;
        a = smoothstep(0.10, 0.75, a * (0.45 + 1.1 * n));
    }
    gl_FragColor = vec4(v_colour.rgb * mix(0.85, 1.3, a), v_colour.a * a);
}
