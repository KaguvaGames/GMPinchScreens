// The last touch of the 3D scenes: glow, a little blur before and behind like a photo of a model, the light's range, a darker edge
precision highp float;
varying vec2 v_at;
uniform sampler2D u_soft;       // the picture, blurred
uniform vec4 u_set;             // glow, blur, where it is sharp (from the top), darker edge
uniform vec4 u_add;             // a flash: colour, how much
void main()
{
    vec3 c = texture2D(gm_BaseTexture, v_at).rgb;
    vec3 s = texture2D(u_soft, v_at).rgb;
    c = mix(c, s, u_set.y * smoothstep(0.20, 0.60, abs(v_at.y - u_set.z)));
    c *= c;
    s *= s;
    c = c * 3.0 + max(s - 0.20, 0.0) * 3.0 * u_set.x;
    c += u_add.rgb * u_add.w;
    c = c / (1.0 + max(max(c.r, c.g), c.b) * 0.30);
    c = pow(max(c, 0.0), vec3(0.47));
    c = mix(c, c * c * (3.0 - 2.0 * c), 0.35);
    vec2 e = v_at - 0.5;
    c *= 1.0 - u_set.w * dot(e, e);
    float n = fract(sin(dot(gl_FragCoord.xy, vec2(12.9898, 78.233))) * 43758.5453);
    gl_FragColor = vec4(c + (n - 0.5) / 255.0, 1.0);
}
