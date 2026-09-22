# 01. Neon Tunnel

목표: 화면 중심으로 빨려 들어가는 듯한 네온 터널을 만든다.

이 작품에서 중요한 것은 복잡한 3D가 아니라, 2D 화면 좌표를 극좌표처럼 다루면서 깊이감과 전진감을 만들어내는 것이다.

## 최종 이미지 목표

- 화면 중앙으로 이어지는 터널 느낌
- 반복되는 원형 또는 방사형 패턴
- 시간이 지나면서 앞으로 이동하는 애니메이션
- 네온처럼 밝게 번지는 선
- 중심부로 빨려 들어가는 듯한 속도감

## 핵심 개념

### UV 좌표

화면의 픽셀 위치를 0에서 1 사이의 좌표로 바꿔서 다룬다.

보통 셰이더에서는 화면 중심을 원점으로 쓰기 위해 이런 형태를 만든다.

```glsl
vec2 uv = v_texcoord - 0.5;
```

화면 비율이 찌그러지지 않게 하려면 x축에 aspect를 곱한다.

```glsl
uv.x *= u_resolution.x / u_resolution.y;
```

### 거리

중심에서 얼마나 떨어졌는지 구한다.

```glsl
float r = length(uv);
```

이 값으로 동심원, 밝기 감쇠, 중심부 glow를 만들 수 있다.

### 각도

중심을 기준으로 현재 픽셀이 어느 방향에 있는지 구한다.

```glsl
float a = atan(uv.y, uv.x);
```

이 값으로 방사형 줄무늬, 회전, 나선형 왜곡을 만들 수 있다.

### 반복

패턴을 반복하려면 `sin`, `fract`, `mod`를 쓴다.

```glsl
float rings = sin(r * 40.0);
```

시간을 더하면 움직인다.

```glsl
float rings = sin(r * 40.0 - u_time * 4.0);
```

### 부드러운 선

`smoothstep`으로 선의 경계를 부드럽게 만든다.

```glsl
float line = smoothstep(0.95, 1.0, rings);
```

### Glow

밝은 선 주변에 빛 번짐을 만들려면 작은 값으로 나누거나, 마스크를 여러 겹 쌓는다.

```glsl
float glow = 0.02 / abs(rings);
```

이 방식은 값이 너무 커질 수 있으니 마지막에 `clamp`나 톤 조절을 한다.

## 구현 단계

### Step 1. 화면 중심 UV 만들기

목표:

- 화면 중앙이 `(0, 0)`이 되게 만든다.
- 화면 비율을 보정한다.

체크:

- 중심 기준으로 원이 찌그러지지 않아야 한다.

예상 코드:

```glsl
vec2 uv = v_texcoord - 0.5;
uv.x *= u_resolution.x / u_resolution.y;
```

### Step 2. 중심 거리로 동심원 만들기

목표:

- `length(uv)`로 중심에서 멀어지는 값을 만든다.
- `sin`으로 원형 줄무늬를 만든다.

체크:

- 화면에 여러 개의 동심원이 보여야 한다.

예상 코드:

```glsl
float r = length(uv);
float rings = sin(r * 40.0);
float line = smoothstep(0.8, 1.0, rings);
```

### Step 3. 시간 애니메이션 넣기

목표:

- 줄무늬가 중심으로 빨려 들어가거나 바깥으로 퍼져나가게 만든다.

체크:

- `u_time` 값을 바꾸면 패턴이 움직여야 한다.

예상 코드:

```glsl
float rings = sin(r * 40.0 - u_time * 4.0);
```

### Step 4. 각도 기반 방사형 패턴 추가

목표:

- `atan`으로 방향값을 구한다.
- 터널 안쪽의 기둥이나 레일 같은 느낌을 만든다.

체크:

- 중심에서 바깥으로 뻗는 선들이 보여야 한다.

예상 코드:

```glsl
float a = atan(uv.y, uv.x);
float spokes = sin(a * 12.0 + u_time);
float spokeLine = smoothstep(0.85, 1.0, spokes);
```

### Step 5. 터널 깊이감 만들기

목표:

- 중심으로 갈수록 밝거나 어둡게 조절한다.
- 거리값을 뒤집거나 나눠서 원근감 비슷한 효과를 만든다.

아이디어:

```glsl
float depth = 1.0 / (r + 0.1);
float pattern = sin(depth * 8.0 + u_time * 3.0);
```

체크:

- 단순한 동심원보다 중심 쪽으로 빨려 들어가는 느낌이 나야 한다.

### Step 6. 네온 색 입히기

목표:

- 검은 배경 위에 선명한 색을 얹는다.
- 한 가지 색만 쓰지 말고 두 색을 섞는다.

예상 코드:

```glsl
vec3 colorA = vec3(0.0, 0.8, 1.0);
vec3 colorB = vec3(1.0, 0.1, 0.8);
vec3 color = mix(colorA, colorB, sin(u_time + r * 8.0) * 0.5 + 0.5);
```

### Step 7. Glow와 중심부 연출

목표:

- 선이 그냥 하얗게 보이는 것이 아니라 빛나는 느낌을 만든다.
- 중심부에 약한 bloom 같은 밝기를 더한다.

예상 코드:

```glsl
float centerGlow = 0.02 / (r + 0.02);
```

체크:

- 너무 하얗게 날아가지 않게 조절한다.

### Step 8. 마무리 연출

추가할 수 있는 것:

- 천천히 회전
- 화면 가장자리 어둡게 하기
- 색상 변화
- 속도감 증가
- 중심 흔들림

예상 코드:

```glsl
float vignette = smoothstep(0.8, 0.2, r);
```

## 5일 학습 계획

### Day 1. 좌표와 동심원

목표:

- UV를 중심 기준으로 바꾼다.
- `length`와 `sin`으로 동심원을 만든다.

완료 조건:

- 정지된 동심원 패턴이 보인다.

기록할 것:

- `v_texcoord - 0.5`가 어떤 의미인지
- `r * 40.0`에서 숫자를 바꾸면 무엇이 달라지는지

### Day 2. 움직임

목표:

- `u_time`으로 동심원을 움직인다.
- 안쪽으로 빨려 들어가는 느낌과 바깥으로 퍼지는 느낌을 비교한다.

완료 조건:

- 시간에 따라 패턴이 계속 움직인다.

기록할 것:

- `+ u_time`과 `- u_time`의 차이
- 속도값을 바꿨을 때 느낌

### Day 3. 각도와 방사형 구조

목표:

- `atan`으로 방향값을 만든다.
- 방사형 선을 추가한다.

완료 조건:

- 동심원과 방사형 선이 함께 보인다.

기록할 것:

- `atan(uv.y, uv.x)` 값이 어떤 패턴을 만드는지
- `a * 12.0`에서 숫자를 바꾸면 무엇이 달라지는지

### Day 4. 색과 Glow

목표:

- 네온 색상을 만든다.
- 밝은 선 주변에 glow를 더한다.

완료 조건:

- 단색 선이 아니라 빛나는 네온 느낌이 난다.

기록할 것:

- 마음에 드는 색 조합
- glow가 과하거나 부족했던 이유

### Day 5. 최종 연출

목표:

- 회전, vignette, 중심 glow를 추가한다.
- 보기 좋은 최종 버전으로 정리한다.

완료 조건:

- 10초 이상 봐도 괜찮은 루프처럼 보인다.
- 코드에서 주요 블록의 역할을 설명할 수 있다.

기록할 것:

- 최종 코드에서 가장 중요한 3줄
- 다음 작품에서 재사용하고 싶은 함수

## 실험 과제

1. 터널 줄무늬 개수를 2배로 늘려보기
2. 애니메이션 방향을 반대로 바꿔보기
3. 파랑/분홍 대신 초록/노랑 계열로 바꿔보기
4. 중심부 glow를 강하게 만들어보기
5. `atan`에 시간값을 더해서 회전시키기
6. `sin(r * 40.0 + a * 8.0)`처럼 거리와 각도를 섞어 나선 만들기

## 오늘 바로 시작할 최소 코드 구조

아래 구조를 기존 셰이더 포맷의 fragment 영역에 넣어서 시작한다.

```glsl
void main() {
    vec2 uv = v_texcoord - 0.5;
    uv.x *= u_resolution.x / u_resolution.y;

    float r = length(uv);
    float a = atan(uv.y, uv.x);

    float rings = sin(r * 40.0 - u_time * 4.0);
    float ringLine = smoothstep(0.85, 1.0, rings);

    float spokes = sin(a * 12.0 + u_time);
    float spokeLine = smoothstep(0.9, 1.0, spokes);

    float glow = 0.02 / (abs(rings) + 0.02);
    float centerGlow = 0.015 / (r + 0.02);

    vec3 colorA = vec3(0.0, 0.8, 1.0);
    vec3 colorB = vec3(1.0, 0.1, 0.8);
    vec3 neon = mix(colorA, colorB, sin(a * 3.0 + u_time) * 0.5 + 0.5);

    float mask = ringLine + spokeLine * 0.5 + glow * 0.35 + centerGlow;
    float vignette = smoothstep(0.9, 0.2, r);

    vec3 finalColor = neon * mask * vignette;
    gl_FragColor = vec4(finalColor, 1.0);
}
```

## ShaderToy에서 바로 보기

ShaderToy는 이 프로젝트의 `v_texcoord`, `u_time`, `u_resolution` 대신 아래 값을 쓴다.

- `fragCoord`: 현재 픽셀 좌표
- `iResolution`: 화면 크기
- `iTime`: 흐른 시간

바로 복사해서 붙여 넣을 수 있는 예시는 `01_neon_tunnel_shadertoy.glsl`에 있다.

핵심 좌표 변환은 이 한 줄이다.

```glsl
vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
```

이 코드는 화면 중심을 `(0, 0)`으로 만들고, 세로 길이를 기준으로 나누기 때문에 원이 찌그러지지 않는다.

## 세부 요소 공부 목록

아래 항목을 순서대로 이해하면 네온 터널 코드를 거의 직접 만들 수 있다.

### 1. 픽셀 좌표를 셰이더 좌표로 바꾸기

공부할 것:

- `fragCoord`는 픽셀 단위 좌표다.
- `iResolution.xy`는 화면의 가로/세로 크기다.
- `fragCoord / iResolution.xy`는 0부터 1까지의 좌표를 만든다.
- `fragCoord - 0.5 * iResolution.xy`는 화면 중심을 원점으로 옮긴다.
- `/ iResolution.y`는 화면 비율을 보정한다.

이해해야 할 질문:

- 왜 `iResolution.x`가 아니라 `iResolution.y`로 나누는가?
- `uv`의 중심은 어디인가?
- 화면 오른쪽, 왼쪽, 위, 아래에서 `uv` 값은 대략 어떻게 달라지는가?

예제:

- `examples/neon_01_uv_grid.glsl`

### 2. 거리값으로 원형 구조 만들기

공부할 것:

- `length(uv)`는 중심에서 현재 픽셀까지의 거리를 구한다.
- 같은 거리값을 가진 픽셀들은 원을 이룬다.
- `sin(r * count)`는 거리 방향으로 반복되는 동심원을 만든다.
- `count`가 커질수록 원이 촘촘해진다.

이해해야 할 질문:

- `r`은 중심에서 얼마일 때 0인가?
- `r * 10.0`과 `r * 80.0`은 무엇이 다른가?
- `sin` 결과는 왜 -1부터 1 사이인가?

예제:

- `examples/neon_02_distance_rings.glsl`

### 3. 시간으로 패턴 움직이기

공부할 것:

- `iTime`은 시간이 지날수록 계속 증가하는 값이다.
- `sin(r * 40.0 - iTime * speed)`처럼 시간값을 더하거나 빼면 패턴이 움직인다.
- `+ iTime`과 `- iTime`은 움직이는 방향을 바꾼다.
- `speed` 숫자가 커질수록 빠르게 움직인다.

이해해야 할 질문:

- 왜 패턴 자체가 움직이는 것처럼 보이는가?
- `iTime * 1.0`과 `iTime * 8.0`은 체감이 어떻게 다른가?
- 방향을 바꾸려면 어디의 부호를 바꾸면 되는가?

예제:

- `examples/neon_03_time_motion.glsl`

### 4. 각도값으로 방사형 선 만들기

공부할 것:

- `atan(uv.y, uv.x)`는 중심 기준 방향 각도를 만든다.
- `sin(a * count)`는 방향을 기준으로 반복되는 방사형 선을 만든다.
- `count`는 화면을 몇 조각으로 나눌지 결정한다.
- `a + iTime` 또는 `a - iTime`으로 회전 효과를 만들 수 있다.

이해해야 할 질문:

- `length`가 거리라면 `atan`은 무엇인가?
- `a * 8.0`과 `a * 32.0`은 어떤 차이가 나는가?
- 왜 `atan`을 쓰면 원형이 아니라 중심에서 뻗는 선이 나오는가?

예제:

- `examples/neon_04_angle_spokes.glsl`

### 5. 가짜 깊이감 만들기

공부할 것:

- `1.0 / (r + offset)`은 중심에 가까울수록 큰 값을 만든다.
- 이 값을 `sin`에 넣으면 중심으로 빨려 들어가는 듯한 패턴이 생긴다.
- `offset`은 중심에서 값이 너무 커지는 것을 막는다.
- 거리값과 각도값을 섞으면 터널 벽 같은 구조가 된다.

이해해야 할 질문:

- 왜 `r`을 그대로 쓰는 것보다 `1.0 / r`이 깊이감 있어 보이는가?
- `offset`이 너무 작으면 어떤 문제가 생기는가?
- 중심에 가까울수록 패턴이 빨라 보이는 이유는 무엇인가?

예제:

- `examples/neon_05_depth_tunnel.glsl`

### 6. 색상 팔레트 만들기

공부할 것:

- `vec3`는 RGB 색상을 표현할 수 있다.
- `mix(colorA, colorB, t)`는 두 색을 섞는다.
- `sin` 또는 `cos`로 `t` 값을 만들면 색이 부드럽게 변한다.
- palette 함수는 숫자 하나를 색상으로 바꾸는 함수다.

이해해야 할 질문:

- `mix`의 세 번째 값이 0, 0.5, 1일 때 결과는 무엇인가?
- 왜 색을 패턴값에 곱하면 선만 색이 보이는가?
- 색상 변화가 너무 산만하면 어떤 값을 줄이면 되는가?

예제:

- `examples/neon_06_color_palette.glsl`

### 7. Glow 만들기

공부할 것:

- 선 주변의 밝기를 만들 때 `1.0 / distance` 형태를 자주 쓴다.
- `abs(waves)`는 밝은 선에 가까운 정도처럼 쓸 수 있다.
- `0.025 / (abs(waves) + 0.035)`에서 앞 숫자는 세기, 뒤 숫자는 번짐을 조절한다.
- 값이 너무 밝아지면 `exp` 톤매핑이나 `clamp`로 정리한다.

이해해야 할 질문:

- 왜 `abs`를 쓰는가?
- 분모에 작은 값을 더하지 않으면 어떤 일이 생기는가?
- glow와 hard line은 역할이 어떻게 다른가?

예제:

- `examples/neon_07_glow.glsl`

### 8. 최종 조립

공부할 것:

- 동심원, 방사형 선, 나선형 선을 각각 만든다.
- 각 요소에 가중치를 다르게 준다.
- `vignette`로 화면 가장자리를 정리한다.
- 마지막에 톤매핑으로 너무 날아간 색을 눌러준다.

이해해야 할 질문:

- 어떤 요소가 터널의 뼈대인가?
- 어떤 요소가 장식인가?
- 어떤 값을 바꾸면 속도감이 가장 많이 달라지는가?

예제:

- `examples/neon_08_final_build.glsl`

## 예제 코드 공부 순서

1. `examples/neon_01_uv_grid.glsl`: 좌표와 화면 중심
2. `examples/neon_02_distance_rings.glsl`: 거리와 동심원
3. `examples/neon_03_time_motion.glsl`: 시간 애니메이션
4. `examples/neon_04_angle_spokes.glsl`: 각도와 방사형 선
5. `examples/neon_05_depth_tunnel.glsl`: 깊이감
6. `examples/neon_06_color_palette.glsl`: 색상 팔레트
7. `examples/neon_07_glow.glsl`: glow
8. `examples/neon_08_final_build.glsl`: 최종 조립

각 예제는 한 번에 이해하려고 하지 말고, 숫자를 하나씩 바꾸면서 본다. 특히 `40.0`, `8.0`, `14.0`, `0.08`, `0.025`, `0.035` 같은 숫자는 전부 조절용 손잡이다.

## 직접 구현 연습 순서

아래 순서로 빈 ShaderToy에서 직접 작성해본다.

1. `uv`를 만든다.
2. `r = length(uv)`를 만든다.
3. `sin(r * 40.0)`으로 정지된 동심원을 만든다.
4. `iTime`을 더해서 움직인다.
5. `a = atan(uv.y, uv.x)`를 만든다.
6. `sin(a * 14.0)`로 방사형 선을 만든다.
7. `depth = 1.0 / (r + 0.08)`을 만든다.
8. `r` 대신 `depth`를 넣어서 터널 느낌을 만든다.
9. `mix` 또는 `palette`로 색을 입힌다.
10. `glow`, `centerGlow`, `vignette`를 더한다.

각 단계마다 화면에 보이는 것이 없으면 다음 단계로 넘어가지 않는다.

## 복습 질문

1. 왜 UV에서 `0.5`를 빼는가?
2. `length(uv)`는 어떤 모양의 값을 만드는가?
3. `atan`은 왜 터널이나 회전 패턴에 유용한가?
4. `sin(r * 40.0)`에서 `40.0`은 무엇을 조절하는가?
5. `smoothstep`을 쓰면 왜 선이 더 보기 좋아지는가?
6. glow를 만들 때 왜 작은 값으로 나누는 방식이 자주 쓰이는가?

## 완료 로그 템플릿

```text
작품: Neon Tunnel
날짜:

오늘 만든 것:
-

배운 개념:
-

막힌 점:
-

해결 방법:
-

마음에 드는 부분:
-

다음 개선:
-
```
