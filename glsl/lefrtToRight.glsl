#extension GL_OES_standard_derivatives : enable

#ifdef GL_ES
precision highp float;
#endif

varying vec2 v_texcoord;
uniform float u_time;

#if defined(VERTEX)

attribute vec4 a_position;
attribute vec2 a_texcoord;

void main(void) {
    v_texcoord = a_texcoord;
    gl_Position = a_position;
}

#else

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec3 gradientColor(float t) {
    vec3 c0 = vec3(0.4353, 0.5843, 0.7804);
    vec3 c1 = vec3(0.30,   0.75,   1.00);
    vec3 c2 = vec3(0.72,   0.45,   1.00);

    if (t < 0.5) {
        return mix(c0, c1, smoothstep(0.0, 0.5, t));
    }
    return mix(c1, c2, smoothstep(0.5, 1.0, t));
}

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void main() {
    vec2 p = v_texcoord - 0.5;

    float halfW = 0.26;

    // 기본 좌 -> 우 위치값
    float x01 = smoothstep(-halfW, halfW, p.x);

    // 우측으로 갈수록 살짝 높아짐
    float halfH = mix(0.10, 0.12, x01);
    float corner = 0.035;

    float sdf = sdRoundedBox(p, vec2(halfW, halfH), corner);

    // 우측으로 갈수록 경계가 퍼짐
    float feather = mix(0.002, 0.04, x01);
    float shape = 1.0 - smoothstep(-feather, feather, sdf);

    vec3 col = gradientColor(x01);

    // 우측으로 갈수록 반투명
    float alphaFade = mix(0.95, 0.08, x01);

    // -----------------------------
    // 좌 -> 우 알파 reveal 반복
    // -----------------------------
    float progress = fract(u_time * 0.35);

    // 도형보다 더 바깥에서 시작/끝나게 해서 짤림 방지
    float startX = -halfW - 0.25;
    float endX   =  halfW + 0.25;

    float revealEdge = mix(startX, endX, progress);
    float revealSoft = 0.16;

    // revealEdge 왼쪽은 보이고, 오른쪽은 안 보임
    float reveal = 1.0 - smoothstep(
        revealEdge - revealSoft,
        revealEdge,
        p.x
    );

    float alpha = shape * alphaFade * reveal;

    // dithering
    float noise = hash12(gl_FragCoord.xy);
    alpha += (noise - 0.5) * 0.025 * reveal;
    alpha += (noise - 0.5) * feather * 0.35 * reveal;

    alpha = clamp(alpha, 0.0, 1.0);

    if (alpha <= 0.001) discard;

    gl_FragColor = vec4(col, alpha);
}

#endif