// Study example 06: animated color palette
// Paste into ShaderToy.

vec3 palette(float x)
{
    vec3 a = vec3(0.45, 0.25, 0.65);
    vec3 b = vec3(0.45, 0.45, 0.35);
    vec3 c = vec3(1.00, 1.00, 1.00);
    vec3 d = vec3(0.00, 0.25, 0.55);
    return a + b * cos(6.28318 * (c * x + d));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    float r = length(uv);
    float a = atan(uv.y, uv.x);
    float depth = 1.0 / (r + 0.08);

    float rings = sin(depth * 8.0 + iTime * 4.0);
    float line = smoothstep(0.78, 1.0, rings);

    vec3 color = palette(a * 0.2 + depth * 0.04 + iTime * 0.1);
    color *= line;

    fragColor = vec4(color, 1.0);
}

