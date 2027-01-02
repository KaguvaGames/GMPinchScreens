precision highp float;
varying vec3 v_world;
varying vec2 v_own;
uniform vec4 u_eye;
uniform vec4 u_half;            // half its width and height, how long ago it woke (0: alone, 1: a part of the field), a flash
uniform vec4 u_time;            // seconds, a number of its own, how bright the picture is, how much of the window it mirrors
uniform vec4 u_edge;            // where the finger left: on the glass
void main()
{
    vec2 e = abs(v_own) - u_half.xy + 0.35;
    float d = length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - 0.35;
    if (d > 0.0) discard;
    vec2 uv = v_own / u_half.xy * 0.5 + 0.5;
    vec3 c = texture2D(gm_BaseTexture, uv).rgb;
    c = c * c * 3.0 * u_time.z;
    // alone: dark, and a soft ring that waits for a finger
    float r = length(v_own);
    float t = fract(u_time.x * 0.45 + u_time.y);
    float ring = exp(-pow((r - t * 4.2) * 3.0, 2.0)) * (1.0 - t);
    vec3 alone = mix(vec3(0.010, 0.022, 0.050), vec3(0.020, 0.060, 0.110), uv.y) + vec3(0.10, 0.45, 0.70) * ring * 0.55 + vec3(0.05, 0.25, 0.40) * smoothstep(0.9, 0.0, -d) * 0.5;
    // the picture spreads from where the finger left
    float far = length(v_own - u_edge.xy) / (length(u_half.xy) * 2.0);
    float k = smoothstep(far, far + 0.12, u_half.z * 1.15);
    c = mix(alone, c, k);
    c += vec3(0.45, 1.0, 1.25) * smoothstep(0.0, 0.07, u_half.z) * exp(-pow((far + 0.05 - u_half.z * 1.15) * 13.0, 2.0)) * 1.6 * step(u_half.z, 0.995);
    c += vec3(0.5, 0.95, 1.1) * u_half.w * smoothstep(0.7, 0.0, -d) * 1.5;
    vec3 dir = normalize(v_world - u_eye.xyz);
    float fresnel = 0.018 + 0.5 * pow(1.0 - max(-dir.z, 0.0), 4.5);
    vec2 sky = dir.xy / max(-dir.z, 0.15);
    float pane = smoothstep(0.56, 0.44, abs(sky.x + 0.95)) * smoothstep(0.62, 0.5, abs(sky.y + 1.15)) * smoothstep(0.02, 0.05, abs(sky.x + 0.95)) * smoothstep(0.02, 0.05, abs(sky.y + 1.15));
    c += (vec3(0.16, 0.19, 0.23) + pane * u_time.w * vec3(1.5, 1.35, 1.1)) * fresnel;
    c *= smoothstep(0.0, -0.03, d);
    gl_FragColor = vec4(sqrt(clamp(c * 0.33, 0.0, 1.0)), 1.0);
}
