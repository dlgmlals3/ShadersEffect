// Study example 07: glow from distance to a bright line
// Paste into ShaderToy.

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    float r = length(uv);
    float depth = 1.0 / (r + 0.08);

    float waves = sin(depth * 8.0 + iTime * 4.0);
    float hardLine = smoothstep(0.88, 1.0, waves);
    float glow = 0.025 / (abs(waves) + 0.035);
    float centerGlow = 0.02 / (r + 0.04);

    vec3 neon = vec3(0.0, 0.85, 1.0);
    vec3 color = neon * (hardLine + glow * 0.65);
    color += vec3(0.8, 0.1, 0.9) * centerGlow * 0.25;
    color = 1.0 - exp(-color);

    fragColor = vec4(color, 1.0);
}

