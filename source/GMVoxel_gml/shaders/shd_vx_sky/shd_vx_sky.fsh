precision highp float;
uniform vec3 u_sun;
uniform vec3 u_glow;
uniform vec3 u_low;
uniform vec3 u_high;
uniform vec4 u_more;  // night: how many stars, time
varying vec3 v_to;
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

float chance(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void main()
{
    vec3 d = normalize(v_to);
    vec3 c = heaven(d);
    float s = dot(d, -u_sun);
    c += u_glow * 14.0 * smoothstep(0.99935, 0.99960, s) * step(0.0, d.z + 0.01);
    vec3 g = d * 190.0, cell = floor(g);
    float star = chance(cell);
    if (star > 0.9965) c += vec3(0.9, 0.95, 1.1) * u_more.x * smoothstep(0.42, 0.0, length(g - cell - 0.5)) * (0.4 + 400.0 * (star - 0.9965)) * smoothstep(0.02, 0.25, d.z);
    gl_FragColor = vec4(film(c), 1.0);
}
