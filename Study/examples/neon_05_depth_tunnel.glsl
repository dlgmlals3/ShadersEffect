// Study example 05: fake depth with inverse distance
// Paste into ShaderToy.

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    float r = length(uv);
    float a = atan(uv.y, uv.x);
    float depth = 1.0 / (r + 0.08);

    float rings = sin(depth * 8.0 + iTime * 4.0);
    float spokes = sin(a * 14.0 + depth * 0.8 - iTime);

    float pattern = smoothstep(0.78, 1.0, rings);
    pattern += smoothstep(0.9, 1.0, spokes) * 0.45;

    float vignette = smoothstep(1.1, 0.1, r);
    vec3 color = vec3(0.0, 0.8, 1.0) * pattern * vignette;

    fragColor = vec4(color, 1.0);
}

