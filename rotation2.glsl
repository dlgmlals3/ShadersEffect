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

// attribute vec4 a_position; // myfolder/myfile.obj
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
#else // fragment shader

uniform vec2 u_mouse;
uniform vec2 u_pos;

#define PI 3.14159265359

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// 5개 고정 컬러
vec3 getColor5(float t) {
    t = fract(t);

    vec3 c0 = vec3(0.20, 0.55, 1.00); // blue
    vec3 c1 = vec3(0.55, 0.25, 1.00); // purple
    vec3 c2 = vec3(0.10, 0.95, 0.85); // cyan-green
    vec3 c3 = vec3(1.00, 0.35, 0.75); // pink
    vec3 c4 = vec3(1.00, 0.82, 0.25); // yellow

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

    // 도형은 고정

    vec2 boxSize = vec2(0.46, 0.36);
    float corner = 0.00;
    vec2 innerThickness = vec2(0.125, 0.105);
    float speed = 0.25;

    vec2 d = boxSize - abs(p);
    float bandX = 1.0 - smoothstep(0.0, innerThickness.x, d.x);
    float bandY = 1.0 - smoothstep(0.0, innerThickness.y, d.y);
    float innerBand = bandX + bandY - bandX * bandY;

    
    float sdf = sdRoundedBox(p, boxSize, corner);

    // -----------------------------
    // 색상만 회전
    // -----------------------------
    //float baseT = fract(atan(p.y, p.x) / (2.0 * PI) + 0.5);
    //baseT = pow(baseT, 1.1);
    float baseT = fract(atan(p.y, p.x) / (2.0 * PI) + 0.5);
    vec2 n = abs(p) / boxSize;
    float cornerMask = smoothstep(0., .8, min(n.x, n.y));    
    float easedT = baseT * baseT * (3.0 - 2.0 * baseT);

    // 너무 세게 섞으면 어색하니 약하게
    baseT = mix(baseT, easedT, cornerMask * 1.);

    float colorT = fract(baseT - u_time * speed);
    
    vec3 glowColor  = getColor5(colorT);
    vec3 glowColor2 = getColor5(colorT + 0.16);
    glowColor = mix(glowColor, glowColor2, 0.30);

        
    float innerDist = max(-sdf, 0.0);


    // 가장자리 가까운 코어
    float rim = 1.0 - smoothstep(.5, 0.010, abs(sdf));

    // -----------------------------
    // 안쪽 그라데이션 강화
    // -----------------------------
    float gradWide = pow(innerBand, 0.8);   // 넓고 부드러운 퍼짐
    float gradCore = pow(innerBand, 0.5);   // 선 근처 조금 더 진하게

    vec3 col = vec3(0.0);

    // 부드럽게 안쪽으로 퍼지는 기본층
    col += glowColor * gradWide * 0.75;

    // 선 가까운 쪽 강조
    col += glowColor * gradCore * 0.65;

    // 가장자리 얇은 하이라이트
    col += glowColor * rim * .2;

    
    float alpha = 0.0;
    alpha += gradWide * 0.7;
    //alpha += gradCore * 0.20;
    
    // 도형 바깥은 완전히 제거
    alpha *= step(sdf, 0.0);

 //   alpha = clamp(alpha, 0.0, 1.0);

    gl_FragColor = vec4(col, alpha);
}

#endif