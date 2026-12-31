// The lighthouse's light in the mist: bright in the middle, gone at the edges and far away
varying vec2 v_uv;
varying vec4 v_color;
void main()
{
    float side = 1.0 - abs(v_uv.y * 2.0 - 1.0);
    float a = side * side * pow(1.0 - v_uv.x, 1.6) * smoothstep(0.0, 0.03, v_uv.x);
    gl_FragColor = vec4(v_color.rgb * a * v_color.a, 0.0);
}
