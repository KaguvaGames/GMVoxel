// MagicaVoxel models: one colour of the palette for each face, with what the material says
uniform vec4 u_tiles;
uniform vec4 u_uvs;
uniform vec3 u_fog_color;
uniform float u_glow;      // how bright shining colours are; 0 counts as 1.6

varying vec2 v_uv;
varying vec2 v_tile;
varying vec4 v_light;
varying vec3 v_normal;
varying vec3 v_view;
varying vec3 v_to_sun;
varying float v_extra;

void main()
{
    vec2 at = (floor(v_tile + 0.5) + clamp(fract(v_uv), u_tiles.z, 1.0 - u_tiles.z)) / u_tiles.xy;
    vec4 c = texture2D(gm_BaseTexture, u_uvs.xy + at * u_uvs.zw);
    if (c.a < u_tiles.w) discard;
    float extra = floor(v_extra + 0.5);
    vec3 color = c.rgb * v_light.rgb;
    if (extra > 127.5)
    {
        // metal: the sun and a made-up horizon mirror in it
        float metal = floor((extra - 127.5) / 8.0) / 15.0;
        float smooth_part = (extra - 128.0 - floor((extra - 127.5) / 8.0) * 8.0) / 7.0;
        vec3 n = normalize(v_normal);
        vec3 eye = normalize(-v_view);
        vec3 back = reflect(-eye, n);
        float shine = pow(max(0.0, dot(back, normalize(v_to_sun))), 4.0 + 60.0 * smooth_part);
        float edge = pow(1.0 - max(0.0, dot(n, eye)), 3.0);
        color = mix(color, color * 0.6 + c.rgb * v_light.rgb * (shine * (0.6 + 1.8 * smooth_part) + 0.55 * edge), metal);
    }
    else if (extra > 0.5)
    {
        float glow = (extra - 1.0) / 126.0;
        color = mix(color, c.rgb * (u_glow > 0.0 ? u_glow : 1.6), clamp(0.35 + 0.65 * glow, 0.0, 1.0));
    }
    gl_FragColor = vec4(mix(color, u_fog_color, v_light.a), c.a);
}
