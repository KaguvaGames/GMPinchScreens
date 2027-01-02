// Fire, smoke, dust and rain: squares that look at the camera
attribute vec3 in_Position;
attribute vec4 in_Colour;
attribute vec3 in_TextureCoord;
varying vec3 v_at;
varying vec4 v_colour;
void main()
{
    v_at = in_TextureCoord;
    v_colour = in_Colour;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * gm_Matrices[MATRIX_VIEW] * vec4(in_Position, 1.0);
}
