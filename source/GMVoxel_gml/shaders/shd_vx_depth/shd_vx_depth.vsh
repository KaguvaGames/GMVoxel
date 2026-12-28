// The showcase: how far everything is from the sun
attribute vec4 in_Colour0; // x, y
attribute vec4 in_Colour1; // z, tile
attribute vec4 in_Colour2; // sky light, block light, corner and side, extra
attribute vec4 in_Colour3; // u, v in blocks
uniform vec4 u_light[4];
varying float v_depth;
varying vec2 v_uv;
varying float v_tile;
float word(vec2 c) { return floor(c.x * 255.0 + 0.5) + floor(c.y * 255.0 + 0.5) * 256.0; }
void main()
{
    vec4 p = vec4(word(in_Colour0.rg) / 256.0 - 1.0, word(in_Colour0.ba) / 256.0 - 1.0, word(in_Colour1.rg) / 128.0 - 1.0, 1.0);
    vec3 w = (gm_Matrices[MATRIX_WORLD] * p).xyz;
    v_depth = w.x * u_light[0].z + w.y * u_light[1].z + w.z * u_light[2].z + u_light[3].z;
    v_tile = word(in_Colour1.ba);
    v_uv = vec2(word(in_Colour3.rg), word(in_Colour3.ba)) / 1024.0 + in_Colour2.rg * 0.0;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * p;
}
