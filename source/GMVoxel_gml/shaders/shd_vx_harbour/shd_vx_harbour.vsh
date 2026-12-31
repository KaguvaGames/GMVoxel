// The harbour: the vertices of shd_voxel, with what a .vox material says, and the light of a sun, of lamps and of the lighthouse
attribute vec4 in_Colour0; // x, y
attribute vec4 in_Colour1; // z, tile
attribute vec4 in_Colour2; // sky light, block light, corner and side, extra
attribute vec4 in_Colour3; // u, v in blocks
uniform vec4 u_atlas;
uniform vec4 u_light[4]; // the world -> place in the shadow map and depth
uniform float u_floor;   // the mirror: what is lower becomes flat here. Cheaper than discard, which makes phones shade hidden pixels too
varying vec2 v_uv;
varying vec2 v_tile;
varying vec4 v_lit;     // sky, lamps, corner, extra
varying vec3 v_world;
varying vec3 v_light;
varying vec3 v_normal;
float word(vec2 c) { return floor(c.x * 255.0 + 0.5) + floor(c.y * 255.0 + 0.5) * 256.0; }
float curve(float l) { return (pow(0.8, 15.0 - 15.0 * l) - 0.0351844) / 0.9648156; }
void main()
{
    vec4 p = vec4(word(in_Colour0.rg) / 256.0 - 1.0, word(in_Colour0.ba) / 256.0 - 1.0, word(in_Colour1.rg) / 128.0 - 1.0, 1.0);
    vec3 w = (gm_Matrices[MATRIX_WORLD] * p).xyz;
    float tile = word(in_Colour1.ba);
    float row = floor((tile + 0.5) / u_atlas.x);
    v_tile = vec2(tile - row * u_atlas.x, row);
    v_uv = vec2(word(in_Colour3.rg), word(in_Colour3.ba)) / 1024.0;
    float look = floor(in_Colour2.b * 255.0 + 0.5);
    float side = floor((look + 0.5) / 4.0);
    float corner = look - side * 4.0;
    v_lit = vec4(curve(in_Colour2.r), curve(in_Colour2.g), corner < 0.5 ? 0.38 : corner < 1.5 ? 0.60 : corner < 2.5 ? 0.81 : 1.0, floor(in_Colour2.a * 255.0 + 0.5));
    vec3 n = side < 0.5 ? vec3(1.0, 0.0, 0.0) : side < 1.5 ? vec3(-1.0, 0.0, 0.0) : side < 2.5 ? vec3(0.0, 1.0, 0.0) : side < 3.5 ? vec3(0.0, -1.0, 0.0) : side < 4.5 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 0.0, -1.0);
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(n, 0.0)).xyz;
    float sunk = v_normal.z < -0.5 && w.z < u_floor ? 0.0 : 1.0; // undersides below the water: gone, all their corners in one place
    w.z = max(w.z, u_floor);
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * vec4(w, 1.0)) * sunk + vec4(0.0, 0.0, 0.0, 1.0 - sunk);
    v_world = w;
    // The shadow is looked up a little outside: round walls are small steps, which would shade each other. The sides that look away from the
    // sun stay nearer, see the other half of the shader
    float away = dot(v_normal, vec3(u_light[0].z, u_light[1].z, u_light[2].z));
    w += v_normal * (away > 0.0 ? 0.9 : 1.9);
    v_light = (w.x * u_light[0] + w.y * u_light[1] + w.z * u_light[2] + u_light[3]).xyz;
}
