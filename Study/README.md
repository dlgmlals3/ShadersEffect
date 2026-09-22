# Shader Study Roadmap

목표: 한 달 동안 GLSL 셰이더를 매일 직접 만지면서, 작은 완성작을 계속 쌓는다.

핵심 방식:

> 이론을 먼저 완주하지 않는다. 만들고 싶은 장면을 고르고, 그 장면에 필요한 개념만 바로 공부해서 적용한다.

## 공부 원칙

1. 매일 최소 30분은 셰이더를 직접 실행한다.
2. 하루에 새 개념은 1개에서 2개까지만 잡는다.
3. 작품은 항상 `형태 -> 움직임 -> 색 -> 디테일 -> 연출` 순서로 만든다.
4. 처음부터 완성도를 욕심내지 않는다. 먼저 보이게 만들고, 그다음 예쁘게 만든다.
5. 매 작품마다 배운 점, 막힌 점, 다음 개선점을 기록한다.

## 한 달 커리큘럼

### 1주차: 2D 좌표와 움직임

목표: 화면 좌표, 거리, 각도, 반복, 시간 애니메이션에 익숙해진다.

작품:

- Neon Tunnel
- Ripple

배울 개념:

- UV coordinate
- `vec2`, `vec3`, `float`
- `length`
- `atan`
- `sin`, `cos`
- `fract`
- `smoothstep`
- `mix`
- 시간 기반 애니메이션

완성 기준:

- 화면 중심을 기준으로 패턴을 만들 수 있다.
- 시간이 흐르면서 패턴을 움직일 수 있다.
- 색과 밝기를 직접 조절할 수 있다.

### 2주차: 파동과 노이즈

목표: 수식적인 패턴에서 유기적인 움직임으로 넘어간다.

작품:

- Water Ripple
- Energy Ball 또는 Flame

배울 개념:

- 거리 기반 파동
- 여러 파동의 합성
- hash
- value noise
- fbm
- 마스크와 그라데이션

완성 기준:

- 한 점에서 퍼지는 파동을 만들 수 있다.
- 여러 파동을 섞어서 복잡한 움직임을 만들 수 있다.
- noise로 불규칙한 흔들림을 만들 수 있다.

### 3주차: 절차적 텍스처

목표: 단순한 패턴을 재질처럼 보이게 만든다.

작품:

- Nebula
- Lava 또는 Marble

배울 개념:

- fbm 심화
- domain warp
- color palette
- contrast shaping
- vignette
- glow

완성 기준:

- noise를 여러 겹 쌓아 깊이감을 만들 수 있다.
- 색상 팔레트로 분위기를 제어할 수 있다.
- 정적인 텍스처에 흐름과 생동감을 넣을 수 있다.

### 4주차: Ray Marching 입문

목표: 2D fragment shader에서 3D scene shader로 넘어간다.

작품:

- Sphere + Box + Floor
- Infinite Corridor 또는 Chrome Sphere

배울 개념:

- ray origin
- ray direction
- SDF
- sphere tracing
- normal estimation
- diffuse lighting
- specular
- reflection
- fog

완성 기준:

- 카메라에서 광선을 쏘는 구조를 이해한다.
- SDF로 기본 도형을 만들 수 있다.
- 간단한 조명과 재질을 적용할 수 있다.

## 추천 파일 구조

```text
Study/
  README.md
  01-neon-tunnel.md
  logs/
    2026-09-21.md
```

셰이더 파일은 루트에 두거나, 작품별로 폴더를 나눠도 된다.

```text
01_neon_tunnel.glsl
02_ripple.glsl
03_energy_ball.glsl
```

## 매일 기록 템플릿

```text
날짜:
작품:
오늘 목표:

배운 것:
-

막힌 점:
-

해결한 것:
-

다음에 할 것:
-
```

## 첫 시작

첫 작품은 `01-neon-tunnel.md`를 따라간다.

