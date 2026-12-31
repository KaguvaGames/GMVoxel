precision highp float;
uniform vec4 u_tiles;
uniform vec4 u_uvs;
uniform vec3 u_eye;
uniform vec3 u_day;       // where the sun's light goes
uniform vec3 u_gold;      // the sun's colour
uniform vec3 u_low;       // the sky at the horizon
uniform vec3 u_high;      // the sky above
uniform vec4 u_more;      // lamps, -, one pixel of the shadow map, 1 / length of the haze
uniform vec4 u_beacon;    // the lighthouse: its place, and how strong it is
uniform vec3 u_beam;      // where its light goes
uniform float u_sharp;    // 1: smooth shadows
uniform sampler2D u_map;
varying vec2 v_uv;
varying vec2 v_tile;
varying vec4 v_lit;
varying vec3 v_world;
varying vec3 v_light;
varying vec3 v_normal;

float depth_of(vec4 c) { return dot(c.rgb, vec3(1.0, 1.0 / 255.0, 1.0 / 65025.0)); }
vec3 heaven(vec3 d)
{
    float up = max(d.z, 0.0);
    float warm = pow(0.5 + 0.5 * dot(normalize(vec3(d.xy, 0.001)), normalize(vec3(-u_day.xy, 0.001))), 2.0);
    vec3 low = mix(u_low, u_low * vec3(1.7, 1.05, 0.75), warm);
    vec3 c = mix(low, u_high, 1.0 - exp(-up * 4.5));
    float s = max(0.0, dot(d, -u_day));
    return c + u_gold * (pow(s, 7.0) * 0.07 + pow(s, 70.0) * 0.22);
}
vec3 film(vec3 c)
{
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    return pow(c, vec3(1.0 / 2.2));
}

void main()
{
    vec2 at = (floor(v_tile + 0.5) + clamp(fract(v_uv), u_tiles.z, 1.0 - u_tiles.z)) / u_tiles.xy;
    vec4 t = texture2D(gm_BaseTexture, u_uvs.xy + at * u_uvs.zw);
    vec3 base = pow(t.rgb, vec3(2.2));
    vec3 to = u_eye - v_world;
    vec3 eye = normalize(to);
    vec3 n = normalize(v_normal);
    float extra = floor(v_lit.w + 0.5);

    float diffuse = max(0.0, -dot(n, u_day));
    float shade = 0.0;
    vec2 place = v_light.xy / u_more.z - 0.5;
    vec2 part = fract(place);
    vec2 start = (floor(place) - 0.5) * u_more.z;
    float depth = v_light.z - 0.0009 - 0.0016 * (1.0 - diffuse);
    if (u_sharp > 0.5)
    {
        for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++)
        {
            float w = (x == 0 ? 1.0 - part.x : (x == 3 ? part.x : 1.0)) * (y == 0 ? 1.0 - part.y : (y == 3 ? part.y : 1.0));
            shade += w * step(depth, depth_of(texture2D(u_map, start + vec2(float(x), float(y)) * u_more.z)));
        }
        shade /= 9.0;
    }
    else shade = step(depth, depth_of(texture2D(u_map, v_light.xy)));
    if (any(greaterThan(abs(v_light.xy - 0.5), vec2(0.495)))) shade = 1.0;

    vec3 sky = (u_high * (0.75 + 0.45 * n.z) + u_low * (0.38 - 0.12 * n.z)) * v_lit.x;
    // a round wall is made of steps, and the sides of half of them look away from the sun: rows of dark specks. Where the air just outside
    // such a side is sunny, the wall as a whole is lit, and the side gets a part of it
    vec3 sun = u_gold * max(diffuse, 0.3) * shade * 1.5;
    vec3 c = base * ((sky * 1.25 + vec3(0.0035, 0.004, 0.007)) * v_lit.z + sun);
    c += base * vec3(1.0, 0.50, 0.17) * v_lit.y * u_more.x * 2.6 * v_lit.z;
    // the lighthouse's light sweeps over everything
    vec3 way = v_world - u_beacon.xyz;
    float len = length(way);
    float spot = smoothstep(0.955, 0.995, dot(way / len, u_beam)) * u_beacon.w;
    c += base * vec3(1.0, 0.92, 0.70) * spot * max(0.12, -dot(n, way / len)) * 2.2 * exp(-len / 190.0) * smoothstep(6.0, 16.0, len);

    if (extra > 127.5) // metal
    {
        float metal = floor((extra - 127.5) / 8.0) / 15.0;
        float fine = (extra - 128.0 - floor((extra - 127.5) / 8.0) * 8.0) / 7.0;
        vec3 back = reflect(-eye, n);
        c = mix(c, c * 0.35 + base * heaven(vec3(back.xy, abs(back.z))) * (0.7 + 0.5 * fine) * v_lit.x + base * sun * pow(max(0.0, dot(back, -u_day)), 24.0) * 5.0, metal);
    }
    else if (extra > 0.5) c += base * ((extra - 1.0) / 126.0) * (0.35 + 3.6 * u_more.x); // colours that shine

    float far = length(to);
    float haze = 1.0 - exp(-pow(far * u_more.w, 1.6));
    c = mix(c, heaven(-eye), haze);
    gl_FragColor = vec4(film(c), t.a);
}
