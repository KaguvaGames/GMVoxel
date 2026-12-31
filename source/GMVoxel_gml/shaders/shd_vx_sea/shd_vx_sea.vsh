// The harbour's sea: one flat piece that follows the camera
attribute vec3 in_Position;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
uniform vec4 u_light[4];
varying vec3 v_world;
varying vec3 v_light;
void main()
{
    vec3 w = (gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0)).xyz + (in_Colour.rgb + in_TextureCoord.xyx) * 0.0;
    v_world = w;
    v_light = (w.x * u_light[0] + w.y * u_light[1] + w.z * u_light[2] + u_light[3]).xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}
