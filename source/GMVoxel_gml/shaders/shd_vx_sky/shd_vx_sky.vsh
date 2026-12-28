// The showcase's sky: one large picture far behind everything
attribute vec3 in_Position;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
uniform vec3 u_from; // the eye
varying vec3 v_to;
void main()
{
    v_to = in_Position - u_from + (in_Colour.rgb + in_TextureCoord.xyx) * 0.0;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}
