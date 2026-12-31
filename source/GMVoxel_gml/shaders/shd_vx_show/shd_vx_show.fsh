// The showcase: a low sun with soft shadows, a blue sky, warm lamps, haze, and water that mirrors the world
precision highp float;
uniform vec4 u_tiles;
uniform vec4 u_uvs;
uniform vec3 u_eye;
uniform vec3 u_sun;       // where its light goes
uniform vec3 u_glow;      // the sun's colour
uniform vec3 u_low;       // the sky at the horizon
uniform vec3 u_high;      // the sky above
uniform vec4 u_more;      // lamps, time, one pixel of the shadow map, 1 / length of the haze
uniform vec4 u_view;      // 1 / size of the picture, height below which nothing is drawn, 1: this is water
uniform vec4 u_beam;      // the place of the eye in the shadow map, how strong the beams of light in the air are
uniform sampler2D u_map;
uniform sampler2D u_mirror;
varying vec2 v_uv;
varying vec2 v_tile;
varying vec4 v_lit;
varying vec3 v_world;
varying vec3 v_light;

float depth_of(vec4 c) { return dot(c.rgb, vec3(1.0, 1.0 / 255.0, 1.0 / 65025.0)); }
vec3 heaven(vec3 d) // the sky and its haze, without the sun itself
{
    float up = max(d.z, 0.0), warm = pow(0.5 + 0.5 * dot(normalize(vec3(d.xy, 0.001)), normalize(vec3(-u_sun.xy, 0.001))), 2.0);
    vec3 low = mix(u_low, u_low * vec3(1.7, 1.05, 0.75), warm);
    vec3 c = mix(low, u_high, 1.0 - exp(-up * 4.5));
    float s = max(0.0, dot(d, -u_sun));
    return c + u_glow * (pow(s, 7.0) * 0.07 + pow(s, 70.0) * 0.22);
}
vec3 film(vec3 c)
{
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    return pow(c, vec3(1.0 / 2.2));
}

void main()
{
    if (v_world.z < u_view.z) discard;
    vec2 at = (floor(v_tile + 0.5) + clamp(fract(v_uv), u_tiles.z, 1.0 - u_tiles.z)) / u_tiles.xy;
    vec4 t = texture2D(gm_BaseTexture, u_uvs.xy + at * u_uvs.zw);
    if (t.a < u_tiles.w) discard;
    vec3 base = pow(t.rgb, vec3(2.2)), to = u_eye - v_world, eye = normalize(to);

    float s = floor(v_lit.w + 0.5);
    vec3 n = s < 0.5 ? vec3(-1.0, 0.0, 0.0) : s < 1.5 ? vec3(1.0, 0.0, 0.0) : s < 2.5 ? vec3(0.0, -1.0, 0.0) : s < 3.5 ? vec3(0.0, 1.0, 0.0) : s < 4.5 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 0.0, -1.0);
    float diffuse = max(0.0, -dot(n, u_sun)), shade = 0.0;
    vec2 place = v_light.xy / u_more.z - 0.5, part = fract(place), start = (floor(place) - 0.5) * u_more.z;
    float depth = v_light.z - 0.0009 - 0.0016 * (1.0 - diffuse);
    for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++)
    {
        float w = (x == 0 ? 1.0 - part.x : x == 3 ? part.x : 1.0) * (y == 0 ? 1.0 - part.y : y == 3 ? part.y : 1.0);
        shade += w * step(depth, depth_of(texture2D(u_map, start + vec2(float(x), float(y)) * u_more.z)));
    }
    shade /= 9.0;
    if (any(greaterThan(abs(v_light.xy - 0.5), vec2(0.495)))) shade = 1.0;

    vec3 c;
    if (u_view.w > 0.5)
    {
        // small waves: the sum of a few slopes
        vec2 q = v_world.xy, m = vec2(0.0);
        float time = u_more.y;
        m += vec2(0.8, 0.6) * cos(dot(q, vec2(0.8, 0.6)) * 1.1 + time * 1.3);
        m += vec2(-0.5, 0.86) * cos(dot(q, vec2(-0.5, 0.86)) * 1.9 + time * 1.7) * 0.7;
        m += vec2(0.95, -0.3) * cos(dot(q, vec2(0.95, -0.3)) * 3.3 + time * 2.3) * 0.5;
        m += vec2(0.2, 0.98) * cos(dot(q, vec2(0.2, 0.98)) * 5.7 - time * 2.9) * 0.35;
        m *= 0.028;
        vec3 wn = normalize(vec3(m, 1.0));
        float face = max(0.0, dot(wn, eye)), f = 0.03 + 0.97 * pow(1.0 - face, 5.0);
        vec3 seen = texture2D(u_mirror, clamp(gl_FragCoord.xy * u_view.xy + m * 0.35, 0.002, 0.998)).rgb;
        seen = seen * seen / (1.02 - seen * 0.9);
        vec3 deep = vec3(0.006, 0.045, 0.060) * (u_high * 1.5 + u_glow * 0.25 * shade) * 3.0;
        c = mix(deep, seen, clamp(f * 1.15 + 0.06, 0.0, 1.0));
        vec3 h = normalize(eye - u_sun);
        c += u_glow * pow(max(0.0, dot(wn, h)), 420.0) * 3.0 * shade;
    }
    else
    {
        vec3 sky = (u_high * (0.75 + 0.45 * n.z) + u_low * (0.38 - 0.12 * n.z)) * v_lit.x;
        c = base * ((sky * 1.25 + vec3(0.0035, 0.004, 0.007)) * v_lit.z + u_glow * diffuse * shade * 1.5);
        float lamp = v_lit.y * u_more.x;
        c += base * vec3(1.0, 0.52, 0.18) * lamp * 2.2 * v_lit.z;
        if (abs(v_tile.x - 4.0) < 0.5 && abs(v_tile.y - 1.0) < 0.5) c += base * vec3(1.0, 0.62, 0.25) * 3.5 * u_more.x; // the lamps themselves
    }
    float far = length(to), haze = 1.0 - exp(-pow(far * u_more.w, u_more.w > 0.004 ? 4.0 : 1.6)); // a short view stays clear near the camera
    c = mix(c, heaven(-eye), haze);
    if (u_beam.w > 0.0) // beams: how much of the way to the eye is in the sun
    {
        vec3 here = u_beam.xyz, way = (v_light - here) * min(1.0, 110.0 / far) / 32.0;
        here += way * fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
        float seen = 0.0;
        for (int i = 0; i < 32; i++)
        {
            seen += step(here.z - 0.0015, depth_of(texture2D(u_map, here.xy)));
            here += way;
        }
        c += u_glow * seen / 32.0 * min(far, 110.0) * u_beam.w * (0.2 + 1.6 * pow(max(0.0, dot(eye, u_sun)), 6.0));
    }
    gl_FragColor = vec4(film(c), 1.0);
}
