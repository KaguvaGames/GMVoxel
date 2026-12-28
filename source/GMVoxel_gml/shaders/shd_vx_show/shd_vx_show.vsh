// The showcase: the vertices of shd_voxel, with the light of its sky and lamps kept apart, and the place in the world
attribute vec4 in_Colour0; // x, y
attribute vec4 in_Colour1; // z, tile
attribute vec4 in_Colour2; // sky light, block light, corner and side, extra
attribute vec4 in_Colour3; // u, v in blocks
uniform vec4 u_atlas;
uniform vec4 u_light[4]; // the world -> place in the shadow map and depth
varying vec2 v_uv;
varying vec2 v_tile;
varying vec4 v_lit;     // sky, lamps, corner, side
varying vec3 v_world;
varying vec3 v_light;
float word(vec2 c) { return floor(c.x * 255.0 + 0.5) + floor(c.y * 255.0 + 0.5) * 256.0; }
float curve(float l) { return (pow(0.8, 15.0 - 15.0 * l) - 0.0351844) / 0.9648156; }
void main()
{
    vec4 p = vec4(word(in_Colour0.rg) / 256.0 - 1.0, word(in_Colour0.ba) / 256.0 - 1.0, word(in_Colour1.rg) / 128.0 - 1.0, 1.0);
    vec3 w = (gm_Matrices[MATRIX_WORLD] * p).xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * p;
    float tile = word(in_Colour1.ba), row = floor((tile + 0.5) / u_atlas.x);
    v_tile = vec2(tile - row * u_atlas.x, row);
    v_uv = vec2(word(in_Colour3.rg), word(in_Colour3.ba)) / 1024.0;
    float look = floor(in_Colour2.b * 255.0 + 0.5), side = floor((look + 0.5) / 4.0), corner = look - side * 4.0;
    v_lit = vec4(curve(in_Colour2.r), curve(in_Colour2.g), corner < 0.5 ? 0.35 : corner < 1.5 ? 0.58 : corner < 2.5 ? 0.80 : 1.0, side);
    v_world = w;
    v_light = (w.x * u_light[0] + w.y * u_light[1] + w.z * u_light[2] + u_light[3]).xyz;
}
