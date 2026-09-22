// ShaderToy example: Neon Tunnel
// Paste this whole file into https://www.shadertoy.com/new

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    float r = length(uv);
    float a = atan(uv.y, uv.x);
    float t = iTime;

    float tunnel = 1.0 / (r + 0.08);
    float rings = sin(tunnel * 8.0 + t * 4.0);
    float ringLine = smoothstep(0.78, 1.0, rings);

    float spokes = sin(a * 14.0 + tunnel * 0.8 - t * 1.5);
    float spokeLine = smoothstep(0.88, 1.0, spokes);

    float spiral = sin(tunnel * 5.0 + a * 6.0 + t * 2.0);
    float spiralLine = smoothstep(0.86, 1.0, spiral);

    vec3 cyan = vec3(0.00, 0.85, 1.00);
    vec3 magenta = vec3(1.00, 0.12, 0.75);
    vec3 violet = vec3(0.35, 0.10, 1.00);

    float colorMix = sin(a * 2.0 + t + tunnel * 0.2) * 0.5 + 0.5;
    vec3 neon = mix(cyan, magenta, colorMix);
    neon = mix(neon, violet, spiralLine * 0.35);

    float glow = 0.025 / (abs(rings) + 0.035);
    glow += 0.018 / (abs(spokes) + 0.045);
    glow += 0.012 / (abs(spiral) + 0.04);

    float centerGlow = 0.025 / (r + 0.04);
    float vignette = smoothstep(1.1, 0.12, r);

    float mask = ringLine * 0.9 + spokeLine * 0.45 + spiralLine * 0.65 + glow;
    vec3 color = neon * mask * vignette;

    color += vec3(0.06, 0.02, 0.12) * centerGlow;
    color = 1.0 - exp(-color * 1.2);

    fragColor = vec4(color, 1.0);
}

