// GMVoxel's "compact" vertices for MagicaVoxel models: shd_voxel with a sun, colours that shine, and metal. Works for VoxelVoxModel,
// and for worlds with VoxelRenderer.use_shader(shd_voxel_vox, prepare)
attribute vec4 in_Colour0; // x, y
attribute vec4 in_Colour1; // z, tile
attribute vec4 in_Colour2; // sky light, block light, corner and side, extra
attribute vec4 in_Colour3; // u, v in blocks

uniform vec4 u_atlas;
uniform vec3 u_sky;
uniform vec3 u_lamp;
uniform vec4 u_shade;      // minimum light, strength of corners, strength of sides
uniform vec2 u_fog;        // start, 1 / length
uniform vec3 u_sun;        // where the sun's light goes, in the room
uniform vec3 u_sun_color;  // black = no sun

varying vec2 v_uv;
varying vec2 v_tile;
varying vec4 v_light;      // red, green, blue, fog
varying vec3 v_normal;     // in the camera's view
varying vec3 v_view;
varying vec3 v_to_sun;
varying float v_extra;

float word(vec2 c) { return floor(c.x * 255.0 + 0.5) + floor(c.y * 255.0 + 0.5) * 256.0; }
float curve(float l) { return (pow(0.8, 15.0 - 15.0 * l) - 0.0351844) / 0.9648156; }

void main()
{
    vec4 p = vec4(word(in_Colour0.rg) / 256.0 - 1.0, word(in_Colour0.ba) / 256.0 - 1.0, word(in_Colour1.rg) / 128.0 - 1.0, 1.0);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * p;

    float tile = word(in_Colour1.ba);
    float row = floor((tile + 0.5) / u_atlas.x);
    v_tile = vec2(tile - row * u_atlas.x, row);
    v_uv = vec2(word(in_Colour3.rg), word(in_Colour3.ba)) / 1024.0;
    v_extra = floor(in_Colour2.a * 255.0 + 0.5);

    float look = floor(in_Colour2.b * 255.0 + 0.5);
    float side = floor((look + 0.5) / 4.0);
    float corner = look - side * 4.0;
    float dark = corner < 0.5 ? 0.45 : corner < 1.5 ? 0.65 : corner < 2.5 ? 0.82 : 1.0;
    dark = mix(1.0, dark, u_shade.y);
    vec3 n = side < 0.5 ? vec3(1.0, 0.0, 0.0) : side < 1.5 ? vec3(-1.0, 0.0, 0.0) : side < 2.5 ? vec3(0.0, 1.0, 0.0) : side < 3.5 ? vec3(0.0, -1.0, 0.0) : side < 4.5 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 0.0, -1.0);
    vec3 world = normalize((gm_Matrices[MATRIX_WORLD] * vec4(n, 0.0)).xyz);
    // without a sun, sides differ as in shd_voxel, by where they look now
    float turned = world.z > 0.0 ? mix(0.725, 1.0, world.z) : mix(0.725, 0.5, -world.z);
    turned += 0.075 * (world.x * world.x - world.y * world.y);
    float sun = max(0.0, -dot(world, u_sun));
    vec3 light = max(u_sky * curve(in_Colour2.r), u_lamp * curve(in_Colour2.g));
    light = u_shade.x + (1.0 - u_shade.x) * light;
    v_light.rgb = light * mix(1.0, turned, u_shade.z) * dark + u_sun_color * sun * curve(in_Colour2.r) * (0.5 + 0.5 * dark);
    vec4 eye = gm_Matrices[MATRIX_WORLD_VIEW] * p;
    v_light.a = clamp((length(eye.xyz) - u_fog.x) * u_fog.y, 0.0, 1.0);
    v_view = eye.xyz;
    v_normal = (gm_Matrices[MATRIX_VIEW] * vec4(world, 0.0)).xyz;
    v_to_sun = (gm_Matrices[MATRIX_VIEW] * vec4(-u_sun, 0.0)).xyz;
}
