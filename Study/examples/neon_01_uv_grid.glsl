// Study example 01: UV and aspect ratio
// Paste into ShaderToy.

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv01 = fragCoord / iResolution.xy;
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    vec2 grid = abs(fract(uv * 10.0) - 0.5);
    float line = 1.0 - smoothstep(0.01, 0.02, min(grid.x, grid.y));

    float xAxis = 1.0 - smoothstep(0.005, 0.01, abs(uv.y));
    float yAxis = 1.0 - smoothstep(0.005, 0.01, abs(uv.x));

    vec3 color = vec3(uv01, 0.25);
    color *= 0.35;
    color += line * vec3(0.15);
    color += xAxis * vec3(1.0, 0.2, 0.2);
    color += yAxis * vec3(0.2, 0.7, 1.0);

    fragColor = vec4(color, 1.0);
}

