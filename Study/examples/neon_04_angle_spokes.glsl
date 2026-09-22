// Study example 04: angle and radial spokes
// Paste into ShaderToy.

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    float r = length(uv);
    float a = atan(uv.y, uv.x);

    float spokes = sin(a * 16.0 + iTime);
    float spokeLine = smoothstep(0.88, 1.0, spokes);

    float fade = smoothstep(0.02, 0.6, r) * smoothstep(0.9, 0.2, r);
    vec3 color = vec3(0.0, 0.8, 1.0) * spokeLine * fade;

    fragColor = vec4(color, 1.0);
}

