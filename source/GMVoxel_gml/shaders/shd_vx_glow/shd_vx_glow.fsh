// The showcase: keeps what shines, and blurs
precision highp float;
uniform vec3 u_step; // a pixel along the blur; 1: only what shines
varying vec2 v_uv;
varying vec4 v_color;
void main()
{
    vec3 c = vec3(0.0);
    float all = 0.0;
    for (int i = -6; i <= 6; i++)
    {
        float w = exp(-float(i * i) / 14.0);
        vec3 t = texture2D(gm_BaseTexture, v_uv + u_step.xy * float(i)).rgb;
        if (u_step.z > 0.5) t *= smoothstep(0.80, 1.0, max(t.r, max(t.g, t.b)));
        c += t * w;
        all += w;
    }
    gl_FragColor = vec4(c / all, 1.0) * v_color;
}
