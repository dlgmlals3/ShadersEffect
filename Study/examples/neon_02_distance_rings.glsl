// Study example 02: distance and concentric rings
// Paste into ShaderToy.

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    float r = length(uv);
    float waves = sin(r * 40.0);
    float rings = smoothstep(0.75, 1.0, waves);

    vec3 color = vec3(rings);
    color += vec3(0.0, 0.35, 0.8) * (1.0 - smoothstep(0.0, 0.8, r));

    fragColor = vec4(color, 1.0);
}

