#extension GL_OES_standard_derivatives : enable

#ifdef GL_ES
precision highp float;
#endif

varying vec4 v_position;
varying vec4 v_normal;
varying vec2 v_texcoord;
varying vec4 v_color;

uniform mat4 u_projectionMatrix;
uniform mat4 u_modelViewMatrix;
uniform mat4 u_normalMatrix;
uniform vec2 u_resolution;
uniform float u_time;

#if defined(VERTEX)

attribute vec4 a_position;
attribute vec4 a_normal;
attribute vec2 a_texcoord;
attribute vec4 a_color;

void main(void) {
    v_position = u_projectionMatrix * u_modelViewMatrix * a_position;
    v_normal = u_normalMatrix * a_normal;
    v_texcoord = a_texcoord;
    v_color = a_color;
    gl_Position = v_position;
}

#else

uniform vec2 u_mouse;
uniform vec2 u_pos;

#define PI 3.14159265359

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec3 getColor5(float t) {
    t = fract(t);

    vec3 c0 = vec3(0.20, 0.55, 1.00);
    vec3 c1 = vec3(0.55, 0.25, 1.00);
    vec3 c2 = vec3(0.10, 0.95, 0.85);
    vec3 c3 = vec3(1.00, 0.35, 0.75);
    vec3 c4 = vec3(1.00, 0.82, 0.25);

    float x = t * 5.0;
    float i = floor(x);
    float f = fract(x);
    f = f * f * (3.0 - 2.0 * f);

    if (i < 1.0) return mix(c0, c1, f);
    if (i < 2.0) return mix(c1, c2, f);
    if (i < 3.0) return mix(c2, c3, f);
    if (i < 4.0) return mix(c3, c4, f);
    return mix(c4, c0, f);
}

void main() {
    vec2 p = v_texcoord - 0.5;

    vec2 boxSize = vec2(0.46, 0.36);
    float corner = 0.10;

    float sdf = sdRoundedBox(p, boxSize, corner);
    float aa = max(fwidth(sdf) * 1.5, 0.0005);

    // 색상 회전
    float baseT = fract(atan(p.y, p.x) / (2.0 * PI) + 0.5);
    float speed = 0.25;
    float colorT = fract(baseT - u_time * speed);

    vec3 glowColor  = getColor5(colorT);
    vec3 glowColor2 = getColor5(colorT + 0.16);
    glowColor = mix(glowColor, glowColor2, 0.30);

    // -----------------------------
    // 테두리만 렌더링
    // -----------------------------
    float lineWidth = 0.025;

    float line = 1.0 - smoothstep(
        lineWidth,
        lineWidth + aa,
        abs(sdf)
    );

    // 내부 채움 제거용: sdf가 너무 안쪽이면 제거
    float hollow = smoothstep(
        lineWidth - aa,
        lineWidth,
        abs(sdf)
    );

    line *= hollow;

    vec3 col = glowColor * line * 1.2;

    float alpha = line * 0.9;
    alpha = clamp(alpha, 0.0, 1.0);

    if (alpha <= 0.001) discard;

    gl_FragColor = vec4(col, alpha);
}

#endif