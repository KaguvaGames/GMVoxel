precision highp float;
uniform vec3 u_eye;
uniform vec3 u_day;
uniform vec3 u_gold;
uniform vec3 u_low;
uniform vec3 u_high;
uniform vec4 u_more;      // -, time, one pixel of the shadow map, 1 / length of the haze
uniform vec4 u_view;      // 1 / size of the picture, ring of the island that comes up, its strength
uniform sampler2D u_map;
uniform sampler2D u_mirror;
varying vec3 v_world;
varying vec3 v_light;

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
    vec3 to = u_eye - v_world;
    vec3 eye = normalize(to);
    float far = length(to);
    float shade = step(v_light.z - 0.002, depth_of(texture2D(u_map, v_light.xy)));
    if (any(greaterThan(abs(v_light.xy - 0.5), vec2(0.495)))) shade = 1.0;
    // small waves: the sum of a few slopes, flatter far away
    vec2 q = v_world.xy;
    vec2 m = vec2(0.0);
    float time = u_more.y;
    m += vec2(0.8, 0.6) * cos(dot(q, vec2(0.8, 0.6)) * 0.34 + time * 1.1);
    m += vec2(-0.5, 0.86) * cos(dot(q, vec2(-0.5, 0.86)) * 0.61 + time * 1.5) * 0.7;
    m += vec2(0.95, -0.3) * cos(dot(q, vec2(0.95, -0.3)) * 1.13 + time * 2.0) * 0.5;
    m += vec2(0.2, 0.98) * cos(dot(q, vec2(0.2, 0.98)) * 1.97 - time * 2.6) * 0.4;
    m += vec2(-0.9, 0.4) * cos(dot(q, vec2(-0.9, 0.4)) * 2.9 - time * 3.1) * 0.25;
    float r = length(q - vec2(0.0, -20.0));
    float ring = u_view.w * exp(-pow((r - u_view.z) / 26.0, 2.0));
    m += normalize(q + vec2(0.0, 20.0)) * cos(r * 0.32 - time * 7.0) * ring * 5.0;
    m *= 0.026 / (1.0 + far * 0.004);
    vec3 wn = normalize(vec3(m, 1.0));
    float face = max(0.0, dot(wn, eye));
    float f = 0.03 + 0.97 * pow(1.0 - face, 5.0);
    vec3 seen = texture2D(u_mirror, clamp(gl_FragCoord.xy * u_view.xy + m * vec2(0.22, 0.42), 0.002, 0.998)).rgb;
    seen = seen * seen / (1.02 - seen * 0.9);
    vec3 deep = vec3(0.010, 0.075, 0.090) * (u_high * 1.5 + u_gold * 0.25 * shade) * 3.0;
    vec3 c = mix(deep, seen, clamp(f * 1.15 + 0.10, 0.0, 1.0));
    vec3 h = normalize(eye - u_day);
    c += u_gold * pow(max(0.0, dot(wn, h)), 380.0) * 2.5 * shade;
    c += (u_high + u_gold * 0.3) * ring * smoothstep(0.55, 1.0, cos(r * 0.32 - time * 7.0)) * 0.5;
    float haze = 1.0 - exp(-pow(far * u_more.w, 1.6));
    c = mix(c, heaven(-eye), haze);
    gl_FragColor = vec4(film(c), 1.0);
}
