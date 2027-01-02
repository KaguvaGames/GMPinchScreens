// The glass of a device: its own picture, and what the room mirrors in it
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
varying vec3 v_world;
varying vec2 v_own;
void main()
{
    vec4 w = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    v_world = w.xyz;
    v_own = in_Position.xy;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * gm_Matrices[MATRIX_VIEW] * w;
}
