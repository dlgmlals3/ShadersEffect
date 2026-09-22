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

// 파라미터 (0~1)
uniform float u_progress;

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

#else // fragment

// -----------------------------
// SDF
// -----------------------------
float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void main() {
    vec2 p = v_texcoord - 0.5;    
    vec2 boxSize = vec2(0.16, 0.16);
    float corner = 0.045;
    float sdf = sdRoundedBox(p, boxSize, corner);

    float progress = abs(sin(u_time * 0.5)) * 1.0;
    progress = clamp(progress, 0.0, 1.0);

    vec3 glowColor = vec3(0.6902, 0.651, 0.549);

    float outerDist = max(sdf, 0.0);
    float outsideMask = step(0.0, sdf);

    float outerThickness = mix(0.001, 0.1, progress);

    float d = clamp(outerDist / outerThickness, 0.0, 1.0);

    // 1 -> 0 으로 천천히 빠지는 그라데이션
    float glow = 1.0 - d;

    // 0.75 이하일수록 멀리까지 색이 더 오래 남음
    glow = pow(glow, 1.5);

    // 끝부분 자연스럽게 컷
    float renderMask = 1.0 - step(0.1, outerDist);
    glow *= outsideMask * renderMask;

    vec3 col = glowColor * glow * 1.0;

    float alpha = glow * 0.85;
    alpha = clamp(alpha, 0.0, 1.0);

    gl_FragColor = vec4(col, alpha);
}
#endif