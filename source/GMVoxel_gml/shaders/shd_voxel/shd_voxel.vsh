// GMVoxel's "compact" vertices: 16 bytes, read as four colours. docs/MESHES.md explains them
attribute vec4 in_Colour0; // x, y
attribute vec4 in_Colour1; // z, tile
attribute vec4 in_Colour2; // sky light, block light, corner and side, extra
attribute vec4 in_Colour3; // u, v in blocks

uniform vec4 u_atlas;      // tiles side by side
uniform vec3 u_sky;
uniform vec3 u_lamp;
uniform vec4 u_shade;      // minimum light, strength of corners, strength of sides
uniform vec2 u_fog;        // start, 1 / length

varying vec2 v_uv;
varying vec2 v_tile;
varying vec4 v_light;      // red, green, blue, fog

float word(vec2 c) { return floor(c.x * 255.0 + 0.5) + floor(c.y * 255.0 + 0.5) * 256.0; }
float curve(float l) { return (pow(0.8, 15.0 - 15.0 * l) - 0.0351844) / 0.9648156; } // light 0 to 1 -> brightness

void main()
{
    vec4 p = vec4(word(in_Colour0.rg) / 256.0 - 1.0, word(in_Colour0.ba) / 256.0 - 1.0, word(in_Colour1.rg) / 128.0 - 1.0, 1.0);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * p;

    float tile = word(in_Colour1.ba);
    float row = floor((tile + 0.5) / u_atlas.x);
    v_tile = vec2(tile - row * u_atlas.x, row);
    v_uv = vec2(word(in_Colour3.rg), word(in_Colour3.ba)) / 1024.0;

    float look = floor(in_Colour2.b * 255.0 + 0.5), side = floor((look + 0.5) / 4.0), corner = look - side * 4.0;
    float dark = corner < 0.5 ? 0.45 : corner < 1.5 ? 0.65 : corner < 2.5 ? 0.82 : 1.0;
    float turned = side < 1.5 ? 0.8 : side < 3.5 ? 0.65 : side < 4.5 ? 1.0 : 0.5;
    vec3 light = max(u_sky * curve(in_Colour2.r), u_lamp * curve(in_Colour2.g));
    light = u_shade.x + (1.0 - u_shade.x) * light;
    v_light.rgb = light * mix(1.0, dark, u_shade.y) * mix(1.0, turned, u_shade.z);
    v_light.a = clamp((length((gm_Matrices[MATRIX_WORLD_VIEW] * p).xyz) - u_fog.x) * u_fog.y, 0.0, 1.0);
}
