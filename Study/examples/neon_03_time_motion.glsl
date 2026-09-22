// Study example 03: time motion
// Paste into ShaderToy.

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    float r = length(uv);

    float outward = sin(r * 40.0 - iTime * 4.0);
    float inward = sin(r * 40.0 + iTime * 4.0);

    float pattern = mix(outward, inward, step(0.0, uv.x));
    float line = smoothstep(0.82, 1.0, pattern);

    vec3 leftColor = vec3(0.1, 0.8, 1.0);
    vec3 rightColor = vec3(1.0, 0.2, 0.75);
    vec3 color = mix(leftColor, rightColor, step(0.0, uv.x)) * line;

    fragColor = vec4(color, 1.0);
}

