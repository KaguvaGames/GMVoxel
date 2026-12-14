// GMVoxel: one tile of the atlas, repeated over faces that are larger than a block
// Names of their own: on Windows a uniform that both shaders declare reaches only the vertex shader
uniform vec4 u_tiles;      // tiles side by side, tiles one above the other, inset, alpha below which nothing is drawn
uniform vec4 u_uvs;        // place of the sprite on its texture page
uniform vec3 u_fog_color;

varying vec2 v_uv;
varying vec2 v_tile;
varying vec4 v_light;

void main()
{
    vec2 at = (floor(v_tile + 0.5) + clamp(fract(v_uv), u_tiles.z, 1.0 - u_tiles.z)) / u_tiles.xy;
    vec4 c = texture2D(gm_BaseTexture, u_uvs.xy + at * u_uvs.zw);
    if (c.a < u_tiles.w) discard;
    gl_FragColor = vec4(mix(c.rgb * v_light.rgb, u_fog_color, v_light.a), c.a);
}
