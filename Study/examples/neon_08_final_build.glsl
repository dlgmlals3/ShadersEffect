// Study example 08: final neon tunnel build
// Paste into ShaderToy.

vec3 palette(float x)
{
    vec3 a = vec3(0.42, 0.28, 0.55);
    vec3 b = vec3(0.48, 0.42, 0.45);
    vec3 c = vec3(1.00, 1.00, 1.00);
    vec3 d = vec3(0.02, 0.28, 0.58);
    return a + b * cos(6.28318 * (c * x + d));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    float r = length(uv);
    float a = atan(uv.y, uv.x);
    float depth = 1.0 / (r + 0.08);

    float rings = sin(depth * 8.0 + iTime * 4.0);
    float spokes = sin(a * 14.0 + depth * 0.8 - iTime * 1.5);
    float spiral = sin(depth * 5.0 + a * 6.0 + iTime * 2.0);

    float ringLine = smoothstep(0.78, 1.0, rings);
    float spokeLine = smoothstep(0.88, 1.0, spokes);
    float spiralLine = smoothstep(0.86, 1.0, spiral);

    float glow = 0.025 / (abs(rings) + 0.035);
    glow += 0.018 / (abs(spokes) + 0.045);
    glow += 0.012 / (abs(spiral) + 0.04);

    float mask = ringLine * 0.9 + spokeLine * 0.45 + spiralLine * 0.65 + glow;
    float vignette = smoothstep(1.1, 0.12, r);
    float centerGlow = 0.025 / (r + 0.04);

    vec3 color = palette(a * 0.18 + depth * 0.035 + iTime * 0.08);
    color *= mask * vignette;
    color += vec3(0.06, 0.02, 0.12) * centerGlow;
    color = 1.0 - exp(-color * 1.2);

    fragColor = vec4(color, 1.0);
}

