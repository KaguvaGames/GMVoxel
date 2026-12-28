precision highp float;
uniform vec4 u_tiles;
uniform vec4 u_uvs;
varying float v_depth;
varying vec2 v_uv;
varying float v_tile;
void main()
{
    float row = floor((v_tile + 0.5) / u_tiles.x);
    vec2 at = (vec2(floor(v_tile + 0.5) - row * u_tiles.x, row) + clamp(fract(v_uv), u_tiles.z, 1.0 - u_tiles.z)) / u_tiles.xy;
    if (texture2D(gm_BaseTexture, u_uvs.xy + at * u_uvs.zw).a < u_tiles.w) discard;
    vec3 depth = fract(clamp(v_depth, 0.0, 0.9999) * vec3(1.0, 255.0, 65025.0)); // in three bytes
    gl_FragColor = vec4(depth - depth.yzz * vec3(1.0 / 255.0, 1.0 / 255.0, 0.0), 1.0);
}
