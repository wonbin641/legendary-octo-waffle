# 야르 07 · 스테이지 1 「부두의 밤」 맵 코드

다른 AI가 이 파일 하나로 스테이지 1(밤의 컨테이너 부두)을 다시 만들고, 그 안을 돌아다니며 그래픽을 볼 수 있게 묶었어요. 게임의 진짜 코드에서 맵을 그리는 부분만 떼어 냈고, 게임과 같은 씨앗(seed 7)의 난수를 같은 순서로 쓰기 때문에 컨테이너·상자·가로등·방호벽이 게임과 같은 자리에 놓여요.

- 게임: 야르 07 (Yarr! 07) 1.81.0, 2026년 12월 17일. 저장소 https://github.com/wonbin641/legendary-octo-waffle
- 이 파일: https://wonbin641.github.io/legendary-octo-waffle/download/stage1-map.md
- 바로 보기(4절의 HTML을 올려 둔 것): https://wonbin641.github.io/legendary-octo-waffle/download/stage1-map-viewer.html
- Godot 프로젝트를 통째로 받기(5절의 파일 + 글꼴): https://wonbin641.github.io/legendary-octo-waffle/download/stage1-map-godot.zip

> **For an AI reading this (English quick start).** This file rebuilds stage 1 of the FPS game Yarr! 07: a 134 m square
> container yard at night by the sea, lit by 16 lamp towers and a moon. Section 4 is a complete single-file three.js r128
> HTML viewer (save it as `.html` and open it; it needs the internet for three.js). Section 5 is a standalone Godot 4.7
> project made of the game's own GDScript (create the files, put the two fonts in `fonts/`, open the project, press F5).
> The layout comes from a seeded mulberry32 generator (seed 7): keep every random call in the same order and add the
> collision boxes in the same order, because later pieces are placed where earlier boxes leave room. Check your build
> against section 1: 195 collision boxes (wood 40, metal 128, concrete 27), 16 lamps, 40 crates, 23 barriers,
> 196 containers in 16 batches, and the first batch's code `HWSU 936499 9`. Code comments are in English; prose is Korean.

## 차례

| 절 | 내용 | 크기 |
| --- | --- | --- |
| 0 | 받는 AI에게: 무엇을 하면 되는지 | |
| 1 | 한눈에 보기: 크기, 놓이는 규칙, 빛과 공기, 카메라, 화질 | |
| 2 | 위에서 본 지도(글자 그림)와 컨테이너 목록 | |
| 3 | 그림 | |
| 4 | HTML 보기 프로그램 (three.js r128, 파일 하나) | 약 53 KB |
| 5 | Godot 4 독립 프로젝트 (게임의 GDScript 그대로) | 약 136 KB |
| 6 | 진짜 게임과 견준 결과 | |
| 7 | 한계 | |

그래픽만 볼 거라면 0~4절만 읽어도 돼요. 5절은 Godot로 같은 그림을 내는 코드예요.

## 0. 받는 AI에게

1. **브라우저로 보기**: 4절의 코드를 `stage1-map-viewer.html`로 저장해 브라우저로 열어요. three.js r128을 cdnjs, jsDelivr, unpkg 차례로 받아 오니 인터넷이 필요해요. 글꼴(구글 폰트)은 받지 못해도 그림은 나와요.
2. **Godot로 보기**: 5절의 파일을 적힌 경로대로 만들고, 글꼴 두 개를 `fonts/`에 받아 둔 뒤 Godot 4.7로 프로젝트를 열고 F5를 눌러요. 위의 zip을 받으면 이 일이 다 되어 있어요.
3. **다른 엔진으로 옮기기**: 1절의 숫자와 2절의 지도, 4절의 `buildStage()`를 기준으로 삼아요. 꼭 지킬 것은 셋이에요.
   - **난수**: mulberry32, seed 7. `R()`을 부르는 횟수와 순서가 하나라도 바뀌면 그 뒤의 배치가 통째로 달라져요(더미 높이와 색, 비는 블록, 홑 컨테이너, 방호벽, 상자 차례).
   - **충돌 상자를 더하는 순서**도 배치의 일부예요. 가로등·홑 컨테이너·방호벽·나무 상자·차선은 `occupied()`로 앞서 놓인 상자를 피해서 놓여요.
   - **빛**은 three.js r128 방식이에요. 색 숫자를 선형 값으로 쓰고(물리 조명 아님), 재질마다 ACES 톤 매핑, 노출 1.15, 안개는 FogExp2.
4. **맞게 만들었는지 보기**:
   - 충돌 상자 195개: 나무 40, 쇠 128, 콘크리트 27. 첫 네 개는 북·남·서 벽과 동쪽 연석이에요.
   - 가로등 16개. 빛이 놓이는 자리(기둥에서 x로 0.6 m 옆): (−35.4, −33), (−35.4, −11), (−35.4, 11), (−35.4, 33), (−11.4, −33) …
   - 컨테이너 196개(16묶음), 홑 컨테이너 12개, 방호벽 23개, 나무 상자 40개.
   - 컨테이너 묶음의 번호(옆면에 쓰인 ISO 6346 번호): 첫 묶음 `HWSU 936499 9`, 마지막 묶음 `KJTU 515314 8`. 전체는 2절의 표.

## 1. 한눈에 보기

### 크기와 놓이는 규칙

좌표는 미터, y가 위, **북쪽이 −z**, 동쪽이 +x예요. 가운데가 (0, 0)이에요.

| 무엇 | 어떻게 |
| --- | --- |
| 마당 | 벽 안쪽 x, z 모두 −67 ~ 67 (134 m 정사각형). 바닥은 240 m 정사각형 아스팔트 |
| 벽 | 북(z −67.6)·남(z 67.6)·서(x −67.6)에 콘크리트 벽, 높이 4.2 m, 두께 1.2 m. 충돌 높이는 10 m |
| 부두 | 동쪽 x 67.2에 연석(높이 0.45 m), 그 위 x 66.9에 볼라드 12개(z −60부터 11 m 간격). 그 너머는 바다와 정박한 컨테이너선(배경) |
| 컨테이너 블록 | x −48, −24, 0, 24, 48 × z −44, −22, 0, 22, 44의 5×5 격자. 가운데 (0, 0)은 광장으로 비우고, 나머지도 10%는 비움. 블록마다 동서로 놓인 줄 4개(z 간격 2.44 m): 12%는 빈 줄, 22%는 20피트 두 개(x ±3.05, 각각 85%), 나머지는 40피트 하나 |
| 더미 높이 | 28% 1층, 46% 2층, 26% 3층. 한 층 2.59 m. 층마다 색을 따로 뽑음(8색) |
| 컨테이너 크기 | 40피트 12.19 × 2.59 × 2.44 m, 20피트 6.06 × 2.59 × 2.44 m |
| 갠트리 크레인 4대 | (−24, −22), (24, 22), (−48, 22), (48, −22). 다리 0.9 m 각 기둥 4개가 x ±8.5, z ±6.6, 높이 21 m. 노란색 c9a227. 꼭대기 들보 위에 트롤리(x는 난수 −5~5), 운전실, 빨간 깜빡이 |
| 가로등 16개 | 기둥 x −36, −12, 12, 36 × z −33, −11, 11, 33(그 자리가 비어 있을 때만; 스테이지 1에서는 16개 모두 섬). 기둥 16 m, 등머리는 x+0.6, 높이 15.9 m. 빛은 높이 15.2 m에서 ffa548, 세기 1.8, 30 m까지 (1 − d/30)². 실제 빛은 카메라에서 가까운 6개만 켜고 0.35초마다 다시 고름. 빛줄기 원뿔(반지름 6.5 m, 높이 15 m, 더하기 섞기 0.1)과 바닥의 빛 웅덩이(18 m) |
| 홑 컨테이너 | 12개. 20피트, 1층(60%) 또는 2층. 출발 자리 (0, 6)에서 14 m 안과 다른 상자 3 m 안에는 놓지 않음 |
| 저지 방호벽 | 23개. 광장 둘레에 고정 7개, 길 위에 난수로 16개. 길이 3 m, 높이 0.82 m. 색 d8d6cf |
| 나무 상자 | 40개. 1.2 m 정육면체, 출발 자리에서 5 m 밖 |
| 차선 | 노란 점선 c9962c, 2.2 × 0.16 m, 4 m 간격. z −33, −11, 11, 33 줄(동서)과 x −36, −12, 12, 36 줄(남북), 상자가 없는 곳에만 |
| 바닥 글씨 "07" | (0, 0.014, 1)에 10 × 5 m. Black Han Sans 96 px, 색 rgba(201, 150, 44, 0.9) |
| 하늘과 배경 | 반지름 380 m 하늘 공, 도시 실루엣과 불 켜진 창, 별, 달((−130, 160, −160)에 62 m 판). 동쪽에 바다(수면 y −2.4)와 정박한 컨테이너선: 선체 x 80~112, 남북 230 m, 갑판에 컨테이너 최대 360개, 창 불빛, 돛대의 빨간 깜빡이. 도시·창·별·달은 안개를 받지 않음 |
| 출발 자리 | (0, 6), 북쪽(−z)을 봄. 눈높이 1.62 m |

### 빛과 공기 (게임의 STAGE_STYLE[1])

| 이름 | 값 | 뜻 |
| --- | --- | --- |
| fog | (0.026, 0.033, 0.052) | 안개 색(선형). 하늘의 수평선 색도 이것 |
| density | 0.016 | FogExp2 밀도: 1 − exp(−(0.016 · 거리)²) |
| zenith | (0.006, 0.008, 0.017) | 하늘 꼭대기 색 |
| glow | (0.06, 0.036, 0.022) | 수평선 위 도시 불빛의 붉은 기운 |
| hemi | 하늘 5d6f96, 땅 2b2420, 0.62 | three.js HemisphereLight |
| moon | a8bcff, 0.42 | DirectionalLight. (−30, 50, −20) 쪽에서 가운데를 비춤. 그림자 있음 |
| lamp | ffa548, 1.8 | 가로등 PointLight(거리 30, decay 2) |
| exposure | 1.15 | ACESFilmic 톤 매핑의 노출 |
| 지우는 색 | 0b0f1a | 먼 평면 너머 |
| seed | 7 | 배치 난수 |
| crates, singles, empty | 40, 12, 0.1 | 나무 상자 수, 홑 컨테이너 수, 블록이 빌 확률 |

**그리는 방법.** 원래 브라우저판(three.js r128)이 그리는 그대로예요.
- 렌더러: antialias, sRGB 출력, ACESFilmic, PCFSoft 그림자.
- 그림자: 달 그림자 지도는 카메라(플레이어)를 따라다니는 80 m 상자이고, 한 텍셀 단위로 맞춰 움직여요.
- 후처리(높음 이상): 4배 멀티샘플 화면에서 밝은 부분만 뽑아 밉 사슬로 내렸다 올리는 블룸(문턱 0.76, 무릎 0.14, 세기 0.55), 비네트 0.6, 채도 1.07, 디더.
- 매우 높음 이상: 주변 가림(AO, 반지름 0.85, 세기 1.3)도 더해요.

Godot판(5절)은 같은 그림을 내려고 몇 가지를 직접 흉내 내요.
- 톤 매핑을 재질 안에서 해요(`Gfx.three_like`).
- 안개는 화면 전체에 한 장을 덮어요(`fog_layer`).
- 반구 빛은 주변광 + 위·아래 방향광 둘(하나는 음의 빛)로 나눠요.
- 달 그림자는 Compatibility에서는 따로 그린 그림자 지도(`MoonShadow`)를 쓰고, Forward+에서는 Godot의 그림자를 써요.
- AO는 `AoView`, 블룸과 색 보정은 `Grade`가 맡아요.

### 카메라

- 시야각(세로) 74°. 가로/세로 비가 1.25보다 좁으면 가로 시야를 지키려고 `clamp(2·atan(tan 33° / 비), 74°, 86°)`로 넓혀요.
- near 0.05, far 460. 회전 순서 YXZ, `rotation = (pitch, yaw, 0)`. yaw 0은 북쪽, 양수가 왼쪽으로 돌아요.

정해 둔 시점(두 보기 프로그램이 같아요):

| 번호 | 이름 | x | y | z | yaw | pitch |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 출발 자리 | 0 | 1.62 | 6 | 0 | 0 |
| 2 | 남쪽 길 | 12 | 1.62 | 58 | 0 | 0 |
| 3 | 부두와 배 | 58 | 1.62 | 40 | −0.9 | 0.02 |
| 4 | 크레인 | 24 | 1.62 | 38 | 0 | 0.32 |
| 5 | 위에서 | −30 | 26 | 52 | −0.55 | −0.42 |
| 6 | 지도(안개를 걷음) | 0 | 96 | 0 | 0 | −π/2 |

### 화질 단계

게임의 컴퓨터판은 8단계예요(Godot `World.GFX_LEVELS`). 브라우저판과 4절의 HTML은 그중 다섯(낮음, 보통, 높음, 매우 높음, 최고)을 써요.

| 단계 | 화면 배율 | 후처리 | 그림자 지도 | AO |
| --- | --- | --- | --- | --- |
| 낮음 | 0.85 | 끔 | 1024 | 끔 |
| 보통 | 1 | 끔 | 2048 | 끔 |
| 높음 | 1 | 켬 | 2048 | 끔 |
| 높음 +1 (Godot만) | 1 | 켬 | 2048 | 끔 |
| 높음 +2 (Godot만) | 1 | 켬 | 4096 | 끔 |
| 높음 +3 (Godot만) | 1 | 켬 | 4096 | 켬 |
| 매우 높음 | 1.5 | 켬 | 4096 | 켬 |
| 최고 | 2 | 켬 | 4096 | 켬 |

화면 배율은 브라우저에서 기기의 픽셀 비율을 넘지 않아요(보통 모니터에서는 최고도 1배). Godot 컴퓨터판은 창보다 크게 그려 줄여요(최고 = 가로세로 2배, 가로 3840 픽셀까지).

## 2. 위에서 본 지도

진짜 게임에서 뽑은 충돌 상자로 그렸어요. 위가 북쪽(−z), 오른쪽이 동쪽(+x)이에요. 한 글자는 동서 1.5 m, 남북 3 m예요(글자가 세로로 길어서 이렇게 하면 모양이 맞아요). 왼쪽 숫자는 z, 맨 위 숫자는 x예요.

````text
        -60          -40          -20            0           20           40            60            
 -68##########################################################################################|| ~~~~~~
    ##                                                                                        || ~~~~~~
    ##   s                s               s               s               s               s   || ~~~~~~
    ##                          11111  22                            x  11   11               || ~~~~~~
    ##          =               11111  22                               11   11          x    || ~~~~~~
 -52##          =                      22                               11   11               || ~~~~~~
    ##                       2222222222      3333333333      2222222222      3333333333       || ~~~~~~
    ##             x         2222222222      x222222222      2222222222      3333322222       || ~~~~~~
    ##        =     ==       3333333333      2222222222x     2222222222      1111133333       || ~~~~~~
    ##       x= ==  ==       2222222222  =   3333311111      333333333x      1111133333       || ~~~~~~
 -38##          ==                       =                                                    || ~~~~~~
    ##             ===                                                                        || ~~~~~~
    ##   s=               L               L               L               L               s   || ~~~~~~
    ##    =  22222   x      T  =       T                                    T          T      || ~~~~~~
    ##       22222             =             2222222222      3333333333      2222222222       || ~~~~~~
 -22##                       3333333333      2222222222  x                   2222222222       || ~~~~~~
    ##          22222        2222222222      2222222222   x  1111111111      2222222222       || ~~~~~~
    ##        x 22222    x  T2222222222T     2222222=22      1111111111     T2222222222T      || ~~~~~~
    ##        x222                             ==   =                 x      x                || ~~~~~~
    ##   s     222        L               L    ==         L  22222        L               s   || ~~~~~~
  -8##         222                                              x                             || ~~~~~~
    ##       2222222222      3333333333      x=      ==      2222222222      2222211111   x   || ~~~~~~
    ##       2222222222      2222222222     x==      ==      1111111111      2222222222       || ~~~~~~
    ##       2222222222      2222222222          07          3333333333      1111111111       || ~~~~~~
    ##       2222222222      2222222222    ==          ==                    1111111111 x     || ~~~~~~
   8##                x              x     ==     @    ==                        x            || ~~~~~~
    ##  x                xL    =       x  L               L               L               s   || ~~~~~~
    ##                         =             x   ==                                   x       || ~~~~~~
    ##      T3333333333T     3333333333      1111111111     T2222222222T     3333333333       || ~~~~~~
    ##       2222222222      3333333333      2222222222      3333322222      1111111111       || ~~~~~~
  22##       2222222222      1111111111      2222222222      3333322222 x    3333333333       || ~~~~~~
    ##       2222222222      2222222222           33333      2222222222      2222222222       || ~~~~~~
    ##      T          T           =                     x  T          T         x            || ~~~~~~
    ##         11111         11  ===         ===                 ===                      x   || ~~~~~~
    ##   s     11111      L  11           L   x           L               L              xs   || ~~~~~~
  38##                       11                                     x                         || ~~~~~~
    ##            33333                      3333333333                      1111111111       || ~~~~~~
    ##       1111111111      3333333333      1111111111       == 22222     = 2222222222       || ~~~~~~
    ##       3333333333      2222222222      1111111111       ==           = 333333333x       || ~~~~~~
    ##       3333333333      2222222222      1111111111                      3333333333       || ~~~~~~
  52##                                      x      x             x                            || ~~~~~~
    ##                        22                                        x                     || ~~~~~~
    ##                        22                              ==                              || ~~~~~~
    ##   s                s   22          s               s   ==          s               s   || ~~~~~~
    ##                                                                                        || ~~~~~~
  68##########################################################################################|| ~~~~~~
````

| 글자 | 뜻 |
| --- | --- |
| `#` | 콘크리트 벽(북·남·서) |
| `\|` | 동쪽 부두 연석 |
| `~` | 바다(배는 이 너머 x 80~112에 배경으로만 있음) |
| `1` `2` `3` | 컨테이너 더미와 그 층수 |
| `T` | 크레인 다리 |
| `L` | 가로등 기둥 |
| `=` | 저지 방호벽 |
| `x` | 나무 상자 |
| `07` | 바닥에 칠한 글씨 |
| `@` | 출발 자리 (0, 6) |
| `s` | 게임에서 적이 나오는 자리 19곳(그리기에는 쓰지 않음) |

컨테이너는 색과 길이가 같은 것끼리 한 묶음(MultiMesh, three.js InstancedMesh)으로 그려요. 묶음마다 옆면의 회사 글자와 번호가 하나예요. 번호는 `serial = 419314`에서 시작해 묶음마다 `serial = (serial · 7 + 1301) mod 1000000`으로 바꾸고, 회사는 `OWNERS[(색 번호 · 3 + 40피트면 1) mod 8]`, 마지막 숫자는 ISO 6346 검사 숫자예요.

| 차례 | 색 | 길이 | 수 | 옆면 번호 |
| --- | --- | --- | --- | --- |
| 1 | c4682a (주황) | 40피트 | 15 | `HWSU 936499 9` |
| 2 | 356b45 (초록) | 20피트 | 9 | `TRVU 556794 6` |
| 3 | 2c4f7c (파랑) | 20피트 | 8 | `SLVU 898859 3` |
| 4 | b8ab8a (베이지) | 20피트 | 6 | `DGNU 293314 7` |
| 5 | 6a2a35 (자주) | 20피트 | 12 | `HWSU 054499 0` |
| 6 | 8c3a2b (적갈색) | 20피트 | 7 | `YRDU 382794 4` |
| 7 | 7b8288 (회색) | 20피트 | 8 | `PRCU 680859 1` |
| 8 | 2f7a7a (청록) | 20피트 | 12 | `BNKU 767314 3` |
| 9 | 6a2a35 (자주) | 40피트 | 16 | `SLVU 372499 9` |
| 10 | 8c3a2b (적갈색) | 40피트 | 14 | `KJTU 608794 5` |
| 11 | 2c4f7c (파랑) | 40피트 | 14 | `PRCU 262859 1` |
| 12 | 2f7a7a (청록) | 40피트 | 17 | `YRDU 841314 5` |
| 13 | 356b45 (초록) | 40피트 | 14 | `BNKU 890499 3` |
| 14 | 7b8288 (회색) | 40피트 | 25 | `DGNU 234794 8` |
| 15 | b8ab8a (베이지) | 40피트 | 11 | `TRVU 644859 8` |
| 16 | c4682a (주황) | 20피트 | 8 | `KJTU 515314 8` |

## 3. 그림

그림은 저장소의 `download/stage1-map/`에 있어요. 그림을 볼 수 없는 AI를 위해 무엇이 보이는지 함께 적었어요.

**진짜 게임의 출발 자리**(1.81.0, PC판과 같은 Forward+, 최고 화질, 1280 × 720). 앞쪽 바닥에 노란 "07"이 있고, 그 너머에 광장을 둘러싼 콘크리트 방호벽 두 개와 나무 상자가 있어요. 양옆과 가운데에 회사 글자(BNK, TRV, YRD, SLV, PRC, KJT, DGN)가 쓰인 여러 색 컨테이너 더미가 있고, 위로는 노란 갠트리 크레인 두 대, 빛줄기를 내리는 가로등 여럿, 짙은 남색 하늘과 도시 실루엣이 보여요.

![진짜 게임, 출발 자리](https://wonbin641.github.io/legendary-octo-waffle/download/stage1-map/start.jpg)

**여섯 시점.** 1~5는 진짜 게임이고, 6(지도)은 게임에 없는 시점이라 Godot 독립 프로젝트로 찍었어요. 지도에서는 5×5 블록 격자, 가운데 광장의 "07", 크레인 네 대(노란 사각 틀), 가로등 16개의 빛 웅덩이, 동쪽(오른쪽) 부두 너머 배의 컨테이너가 보여요.

![여섯 시점](https://wonbin641.github.io/legendary-octo-waffle/download/stage1-map/views.jpg)

**같은 자리를 세 가지로.** 왼쪽부터 진짜 게임, 5절의 Godot 독립 프로젝트, 4절의 HTML이에요. 컨테이너·상자·가로등·방호벽의 자리와 번호는 같고, 하늘의 건물 실루엣과 표면의 얼룩처럼 무작위로 꾸미는 것만 달라요(7절).

![진짜 게임, Godot 독립 프로젝트, HTML](https://wonbin641.github.io/legendary-octo-waffle/download/stage1-map/compare.jpg)

## 4. HTML 보기 프로그램 (three.js r128)

게임의 브라우저판 코드(`src/04a_world.js`, `src/04c_stage.js`, `src/03b_gfx.js`, `src/03_core.js`)에서 스테이지 1에 쓰는 부분을 그대로 옮겼어요. 바꾼 것은 다른 스테이지의 갈래를 지운 것, 무작위 꾸밈에 고정된 씨앗을 준 것(`FX = mulberry(20261217)`, 그래서 열 때마다 같은 그림), 그리고 플레이어 대신 자유 카메라를 단 것뿐이에요.

- **컴퓨터**: 끌어서 둘러보기, W A S D 움직이기, E/Space 위, Q/C 아래, Shift 빠르게, 휠 앞뒤, 1~6 시점, G 화질, H 글 접기, U 글과 단추 숨기기.
- **휴대폰**: 화면 왼쪽을 끌면 움직이고, 오른쪽을 끌면 둘러봐요. 아래 단추로 시점과 화질을 바꿔요.
- **주소 뒤에 붙이는 것**: `?q=0`~`4`(화질, 처음은 컴퓨터 4 최고, 휴대폰 1 보통), `?view=1`~`6`(시점), `?hud=0`(글과 단추 숨김).
- **다른 코드에서 부르기**: `window.viewer.view(n)`, `.cam(x, y, z, yaw, pitch)`, `.quality(0~4)`, `.freeze(t)`(시간을 멈춰 깜빡이 고정), `.info()`(그리기 호출·삼각형 수, 놓인 것의 수), `.layout()`(충돌 상자와 가로등 목록).

````html
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
<title>Yarr! 07 · 스테이지 1 부두 맵</title>
<!-- Yarr! 07, stage 1 (the container yard at night), rebuilt from the game's own three.js r128 code
     (src/04a_world.js, src/04c_stage.js, src/03b_gfx.js). The yard is laid out by the same seeded generator
     (mulberry32, seed 7) in the same order, so every container, crate, lamp and barrier stands where it stands in the game. -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Black+Han+Sans&family=IBM+Plex+Mono:wght@400;600&display=swap">
<style>
  html, body { margin: 0; height: 100%; overflow: hidden; background: #0b0f1a; color: #e8ecf4;
    font: 13px/1.45 system-ui, -apple-system, "Segoe UI", "Malgun Gothic", "Apple SD Gothic Neo", sans-serif; }
  canvas { display: block; touch-action: none; cursor: grab; }
  canvas.drag { cursor: grabbing; }
  #hud { position: fixed; left: 10px; top: 10px; max-width: min(440px, calc(100vw - 20px)); box-sizing: border-box; padding: 8px 11px;
    border-radius: 8px; background: rgba(8, 11, 20, 0.74); border: 1px solid rgba(255, 255, 255, 0.13); pointer-events: none; }
  #hud h1 { margin: 0 0 3px; font: 17px "Black Han Sans", system-ui, sans-serif; letter-spacing: 0.4px; color: #f2c14e; }
  #hud .mono { font-family: "IBM Plex Mono", ui-monospace, Menlo, Consolas, monospace; font-size: 12px; color: #b9c3d6; white-space: pre-wrap; }
  #hud .help { margin-top: 5px; font-size: 12px; color: #cfd6e4; }
  #hud.min .mono, #hud.min .help { display: none; }
  #bar { position: fixed; left: 50%; bottom: 10px; transform: translateX(-50%); display: flex; flex-wrap: wrap; gap: 6px;
    justify-content: center; width: max-content; max-width: calc(100vw - 20px); }
  #bar button { min-width: 44px; min-height: 44px; padding: 0 11px; border-radius: 8px; border: 1px solid rgba(255, 255, 255, 0.2);
    background: rgba(8, 11, 20, 0.8); color: #e8ecf4; font: inherit; font-size: 13px; cursor: pointer; transition: transform 0.08s; }
  #bar button:hover { border-color: #f2a33a; }
  #bar button:active { transform: scale(0.95); }
  #bar button.on { border-color: #f2a33a; color: #ffd28a; }
  #msg { position: fixed; inset: 0; display: flex; align-items: center; justify-content: center; padding: 24px;
    text-align: center; font-size: 15px; color: #cfd6e4; pointer-events: none; }
  body.lean #hud, body.lean #bar { display: none; }
</style>
</head>
<body>
<div id="msg">불러오는 중…</div>
<div id="hud" hidden>
  <h1>스테이지 1 · 부두의 밤</h1>
  <div class="mono" id="stats"></div>
  <div class="help" id="help"></div>
</div>
<div id="bar" hidden></div>
<script>
(function () {
'use strict';
const $ = (id) => document.getElementById(id);
const say = (t) => { const m = $('msg'); m.textContent = t; m.hidden = !t; };

/* ---- 1. three.js r128 (the game's own version), from the first CDN that answers ---- */
const THREE_URLS = [
  'https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js',
  'https://cdn.jsdelivr.net/npm/three@0.128.0/build/three.min.js',
  'https://unpkg.com/three@0.128.0/build/three.min.js',
];
let tried = 0;
function loadThree() {
  if (window.THREE && THREE.REVISION === '128') return waitFonts();
  if (tried >= THREE_URLS.length) return say('three.js r128을 불러오지 못했어요. 인터넷 연결이나 CDN 차단을 확인해 주세요.');
  const s = document.createElement('script'); s.src = THREE_URLS[tried++]; s.onload = loadThree; s.onerror = loadThree;
  document.head.appendChild(s);
}
/* the container sides and the "07" are painted with the game's two fonts: wait for them, but never more than 2.5 s
   (the game does the same; without them the canvas falls back to monospace and sans-serif) */
function waitFonts() {
  const want = ['34px "Black Han Sans"', '96px "Black Han Sans"', '600 14px "IBM Plex Mono"', '600 11px "IBM Plex Mono"'];
  const ready = document.fonts && document.fonts.load ? Promise.all(want.map((f) => document.fonts.load(f))) : Promise.resolve();
  Promise.race([ready, new Promise((r) => setTimeout(r, 2500))]).catch(() => {}).then(() => {
    try { main(); } catch (e) { console.error(e); say('그리다가 오류가 났어요: ' + (e && e.message ? e.message : e)); }
  });
}
loadThree();

function main() {
/* ---- 2. helpers, as in src/03_core.js ---- */
const clamp = (v, a, b) => (v < a ? a : v > b ? b : v);
const TAU = Math.PI * 2;
function mulberry(seed) { return function () { seed |= 0; seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
/* the game paints textures, the skyline, the stars and the ship's containers with Math.random(); this viewer uses its own
   fixed seed for them so every load looks the same. The yard itself always uses the stage's seed (7), as in the game */
const FX = mulberry(20261217);
const rand = (a, b) => a + FX() * (b - a);
const pick = (arr) => arr[Math.floor(FX() * arr.length)];
const isTouch = (window.matchMedia && matchMedia('(pointer: coarse)').matches) || ('ontouchstart' in window && navigator.maxTouchPoints > 0);
/* ISO 6346 container codes with real check digits */
const ISO_VAL = (() => { const m = {}; let v = 10;
  for (const ch of 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') { if (v % 11 === 0) v++; m[ch] = v; v++; }
  for (let d = 0; d < 10; d++) m[String(d)] = d; return m; })();
function isoCode(owner, serial) {
  const body = owner + 'U' + String(serial).padStart(6, '0');
  let sum = 0; for (let i = 0; i < 10; i++) sum += ISO_VAL[body[i]] * Math.pow(2, i);
  const check = (sum % 11) % 10;
  return { owner: owner + 'U', serial: body.slice(4), check, text: owner + 'U ' + body.slice(4) + ' ' + check };
}

/* ---- 3. renderer, scene and camera, as in src/03_core.js ---- */
let renderer;
try { renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' }); }
catch (e) { return say('이 브라우저에서는 WebGL을 쓸 수 없어요.'); }
const dpr = Math.max(1, window.devicePixelRatio || 1);
renderer.setPixelRatio(Math.min(dpr, 1.6));
renderer.setSize(innerWidth, innerHeight);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.shadowMap.autoUpdate = false; // updated once per frame, right before the world is drawn
renderer.outputEncoding = THREE.sRGBEncoding;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.15;
renderer.autoClear = false;
renderer.info.autoReset = false;
document.body.insertBefore(renderer.domElement, document.body.firstChild);
const scene = new THREE.Scene();
// fog colour is given in linear space; the sky dome runs the same tone mapping so the horizon matches it
renderer.setClearColor(0x0b0f1a);
scene.fog = new THREE.FogExp2(new THREE.Color(0.026, 0.033, 0.052), 0.021);
const BASE_FOV = 74;
const camera = new THREE.PerspectiveCamera(BASE_FOV, innerWidth / innerHeight, 0.05, 460);
camera.rotation.order = 'YXZ';
scene.add(camera);
function fovFor(aspect) {
  if (aspect >= 1.25) return BASE_FOV;
  const v = THREE.MathUtils.radToDeg(2 * Math.atan(Math.tan(THREE.MathUtils.degToRad(33)) / aspect));
  return clamp(v, BASE_FOV, 86);
}
function onResize() {
  renderer.setSize(innerWidth, innerHeight);
  const aspect = innerWidth / innerHeight;
  camera.aspect = aspect; camera.fov = fovFor(aspect); camera.updateProjectionMatrix();
}
addEventListener('resize', onResize);

/* ---- 4. the world: textures, lights and the harbour backdrop (src/04a_world.js) ---- */
const MAX_ANISO = Math.min(16, renderer.capabilities.getMaxAnisotropy ? renderer.capabilities.getMaxAnisotropy() : 1);
function canvasTex(w, h, draw, rx, ry) {
  const c = document.createElement('canvas'); c.width = w; c.height = h;
  draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.encoding = THREE.sRGBEncoding; t.anisotropy = MAX_ANISO;
  if (rx) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(rx, ry || rx); }
  return t;
}
function speckle(g, w, h, n, colors, size) {
  for (let i = 0; i < n; i++) { g.fillStyle = pick(colors); const s = rand(size * 0.5, size * 1.5); g.fillRect(FX() * w, FX() * h, s, s); }
}
function shade(hex, f) { const c = new THREE.Color(hex); c.multiplyScalar(f); return '#' + c.getHexString(); }
function glowTex(inner, outer) {
  return canvasTex(128, 128, (g) => { const gr = g.createRadialGradient(64, 64, 0, 64, 64, 64);
    gr.addColorStop(0, inner); gr.addColorStop(0.35, outer); gr.addColorStop(1, 'rgba(0,0,0,0)'); g.fillStyle = gr; g.fillRect(0, 0, 128, 128); });
}
/* the moon: a pale disk with darker seas and a soft halo around it */
function moonTex() {
  return canvasTex(256, 256, (g, w, h) => {
    const c = w / 2, R = w * 0.2;
    const halo = g.createRadialGradient(c, c, R * 0.9, c, c, c); halo.addColorStop(0, 'rgba(180,198,255,0.42)'); halo.addColorStop(0.35, 'rgba(140,160,230,0.12)'); halo.addColorStop(1, 'rgba(0,0,0,0)');
    g.fillStyle = halo; g.fillRect(0, 0, w, h);
    const disk = g.createRadialGradient(c - R * 0.25, c - R * 0.25, R * 0.1, c, c, R); disk.addColorStop(0, '#f6f8ff'); disk.addColorStop(0.85, '#dfe5f2'); disk.addColorStop(1, '#c4cbe0');
    g.fillStyle = disk; g.beginPath(); g.arc(c, c, R, 0, TAU); g.fill();
    g.save(); g.beginPath(); g.arc(c, c, R, 0, TAU); g.clip();
    [[-0.3, -0.2, 0.32, 0.22], [0.25, -0.35, 0.2, 0.15], [0.1, 0.25, 0.3, 0.2], [-0.35, 0.35, 0.18, 0.12], [0.42, 0.1, 0.14, 0.2]].forEach(([x, y, a, b]) => {
      g.fillStyle = 'rgba(150,160,188,0.38)'; g.beginPath(); g.ellipse(c + x * R, c + y * R, a * R, b * R, 0.4, 0, TAU); g.fill(); });
    for (let i = 0; i < 14; i++) { g.strokeStyle = 'rgba(160,170,195,0.35)'; g.lineWidth = 1; g.beginPath(); g.arc(c + rand(-0.8, 0.8) * R, c + rand(-0.8, 0.8) * R, rand(1.5, 4), 0, TAU); g.stroke(); }
    g.restore();
  });
}
function mergeBoxes(parts) {
  return mergeGeos(parts.map((p) => { const g = new THREE.BoxGeometry(p[0], p[1], p[2]); g.translate(p[3], p[4], p[5]); return g; }));
}
function mergeGeos(list) {
  const pos = [], nor = [], uv = [], idx = []; let off = 0;
  for (const g of list) {
    const a = g.attributes;
    for (let i = 0; i < a.position.array.length; i++) { pos.push(a.position.array[i]); nor.push(a.normal.array[i]); }
    for (let i = 0; i < a.uv.array.length; i++) uv.push(a.uv.array[i]);
    for (let i = 0; i < g.index.array.length; i++) idx.push(g.index.array[i] + off);
    off += a.position.count; g.dispose();
  }
  const m = new THREE.BufferGeometry();
  m.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); m.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3));
  m.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2)); m.setIndex(idx); return m;
}
const CONT_COLORS = ['#8c3a2b', '#2c4f7c', '#356b45', '#c4682a', '#7b8288', '#2f7a7a', '#6a2a35', '#b8ab8a'];
const OWNERS = ['YRD', 'KJT', 'HWS', 'SLV', 'PRC', 'DGN', 'TRV', 'BNK'];
/* stage 1's look (the game has one entry per stage; 1-1 and 1-2 are the same docks with other seeds and colours) */
const S = { fog: [0.026, 0.033, 0.052], density: 0.016, zenith: [0.006, 0.008, 0.017], glow: [0.06, 0.036, 0.022],
  hemi: [0x5d6f96, 0x2b2420, 0.62], moon: [0xa8bcff, 0.42], lamp: [0xffa548, 1.8], seed: 7, crates: 40, singles: 12, empty: 0.1 };

const hemi = new THREE.HemisphereLight(0x5d6f96, 0x2b2420, 0.62); scene.add(hemi);
const moon = new THREE.DirectionalLight(0xa8bcff, 0.42);
moon.castShadow = true; moon.shadow.mapSize.set(2048, 2048);
const sc = moon.shadow.camera; sc.left = -40; sc.right = 40; sc.top = 40; sc.bottom = -40; sc.near = 1; sc.far = 160;
moon.shadow.bias = -0.0006; moon.shadow.normalBias = 0.03; scene.add(moon); scene.add(moon.target);
const lights = []; // six real lamp lights: every 0.35 s they move to the six lamp posts nearest the player
for (let i = 0; i < 6; i++) { const L = new THREE.PointLight(0xffa548, 0, 30, 2); scene.add(L); lights.push(L); }
const lamps = [], blink = [];
let lampT = 0;

const night = new THREE.Group(); scene.add(night);
/* ---- sky, skyline, the ship at the quay ---- */
const sky = new THREE.Mesh(new THREE.SphereGeometry(380, 32, 16), new THREE.ShaderMaterial({
  side: THREE.BackSide, depthWrite: false,
  uniforms: { horizon: { value: scene.fog.color }, zenith: { value: new THREE.Color() }, glow: { value: new THREE.Color() } },
  vertexShader: 'varying vec3 vP; void main(){ vP = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
  fragmentShader: 'uniform vec3 horizon; uniform vec3 zenith; uniform vec3 glow; varying vec3 vP;\nvoid main(){ float h = normalize(vP).y; vec3 c = mix(horizon, zenith, smoothstep(0.0, 0.6, h));' +
    ' c += glow * exp(-max(h, 0.0) * 12.0) * smoothstep(-0.08, 0.0, h); gl_FragColor = vec4(c, 1.0);\n#include <tonemapping_fragment>\n#include <encodings_fragment>\n}',
}));
sky.renderOrder = -10; sky.frustumCulled = false; scene.add(sky);
(function backdrop() {
  const sil = new THREE.MeshBasicMaterial({ color: new THREE.Color(0.007, 0.009, 0.017), fog: false });
  const sil2 = new THREE.MeshBasicMaterial({ color: new THREE.Color(0.011, 0.014, 0.026), fog: false });
  const win = [], skyA = [], skyB = [], b = new THREE.Object3D();
  for (let i = 0; i < 52; i++) {
    const a = (i / 52) * TAU, r = rand(200, 235), h = rand(10, 50), w = rand(10, 24);
    if (Math.cos(a) > 0.55) continue; // the sea side (east) stays open
    const geo = new THREE.BoxGeometry(w, h, rand(10, 20));
    b.position.set(Math.cos(a) * r, h / 2 - 2, Math.sin(a) * r); b.lookAt(0, h / 2, 0); b.updateMatrix(); geo.applyMatrix4(b.matrix);
    (i % 3 ? skyB : skyA).push(geo);
    for (let k = 0; k < h / 4; k++) if (FX() < 0.3) win.push(b.position.x + rand(-w / 2, w / 2) * 0.8, rand(1, h - 2), b.position.z + rand(-3, 3));
  }
  night.add(new THREE.Mesh(mergeGeos(skyA), sil), new THREE.Mesh(mergeGeos(skyB), sil2));
  const wg = new THREE.BufferGeometry(); wg.setAttribute('position', new THREE.Float32BufferAttribute(win, 3));
  night.add(new THREE.Points(wg, new THREE.PointsMaterial({ color: 0xffc27a, size: 2, sizeAttenuation: false, fog: false })));
  const st = [];
  for (let i = 0; i < 600; i++) { const a = rand(0, TAU), e = rand(0.12, 1.4), r = 300; st.push(Math.cos(a) * Math.cos(e) * r, Math.sin(e) * r, Math.sin(a) * Math.cos(e) * r); }
  const sg = new THREE.BufferGeometry(); sg.setAttribute('position', new THREE.Float32BufferAttribute(st, 3));
  night.add(new THREE.Points(sg, new THREE.PointsMaterial({ color: 0x8090b8, size: 1.3, sizeAttenuation: false, fog: false, transparent: true, opacity: 0.7 })));
  const moonSpr = new THREE.Sprite(new THREE.SpriteMaterial({ map: moonTex(), fog: false, depthWrite: false }));
  moonSpr.position.set(-130, 160, -160); moonSpr.scale.set(62, 62, 1); night.add(moonSpr);
  // water and a container ship moored beyond the quay (east side)
  const water = new THREE.Mesh(new THREE.PlaneGeometry(260, 420), new THREE.MeshStandardMaterial({ color: 0x0a1626, roughness: 0.25, metalness: 0.2 }));
  water.rotation.x = -Math.PI / 2; water.position.set(67 + 130, -2.4, 0); night.add(water);
  const hullMat = new THREE.MeshStandardMaterial({ color: 0x2a1f22, roughness: 0.8, metalness: 0.3 });
  const hull = new THREE.Mesh(mergeBoxes([[32, 15, 230, 0, 5, 0], [26, 4, 20, 0, 4, 118], [24, 26, 18, 0, 25, 88], [18, 8, 12, 0, 42, 88]]), hullMat);
  hull.position.set(96, 0, 0); night.add(hull);
  const boxMat = new THREE.MeshStandardMaterial({ color: 0x5a3a34, roughness: 0.7 });
  const deck = new THREE.InstancedMesh(new THREE.BoxGeometry(2.44, 2.59, 12.19), boxMat, 360);
  const o = new THREE.Object3D(), cc = new THREE.Color(); let n = 0;
  for (let z = -100; z < 75 && n < 360; z += 12.6) for (let x = -13; x <= 13 && n < 360; x += 2.5) {
    const hgt = 2 + Math.floor(FX() * 4);
    for (let k = 0; k < hgt && n < 360; k++) { o.position.set(96 + x, 13.8 + k * 2.6, z); o.updateMatrix(); deck.setMatrixAt(n, o.matrix);
      cc.set(pick(CONT_COLORS)).multiplyScalar(0.7); deck.setColorAt(n, cc); n++; }
  }
  deck.count = n; deck.frustumCulled = false; night.add(deck);
  const bridgeWin = [];
  for (let i = 0; i < 80; i++) bridgeWin.push(96 + rand(-12, 12), rand(14, 36), 79 - rand(0, 0.5));
  const bw = new THREE.BufferGeometry(); bw.setAttribute('position', new THREE.Float32BufferAttribute(bridgeWin, 3));
  night.add(new THREE.Points(bw, new THREE.PointsMaterial({ color: 0xfff0c8, size: 2.2, sizeAttenuation: false })));
  const mast = new THREE.Mesh(new THREE.SphereGeometry(0.7, 8, 6), new THREE.MeshBasicMaterial({ color: 0xff3a3a, fog: false }));
  mast.position.set(96, 47, 88); night.add(mast); blink.push(mast);
})();

/* ---- textures ---- */
const asphalt = canvasTex(512, 512, (g, w, h) => {
  g.fillStyle = '#2a2e35'; g.fillRect(0, 0, w, h);
  speckle(g, w, h, 9000, ['#33373f', '#24272d', '#3a3e46', '#1f2227'], 2);
  for (let i = 0; i < 14; i++) { g.fillStyle = 'rgba(10,12,16,' + rand(0.08, 0.2) + ')'; g.beginPath(); g.ellipse(rand(0, w), rand(0, h), rand(20, 90), rand(10, 50), rand(0, 3), 0, TAU); g.fill(); }
  g.strokeStyle = 'rgba(12,13,16,0.7)'; g.lineWidth = 1.2;
  for (let i = 0; i < 8; i++) { g.beginPath(); let x = rand(0, w), y = rand(0, h); g.moveTo(x, y); for (let k = 0; k < 8; k++) { x += rand(-25, 25); y += rand(-25, 25); g.lineTo(x, y); } g.stroke(); }
}, 22, 22);
const concreteTex = canvasTex(256, 256, (g, w, h) => {
  g.fillStyle = '#7d8088'; g.fillRect(0, 0, w, h);
  speckle(g, w, h, 5000, ['#868991', '#73767e', '#8e9199', '#6b6e75'], 2);
  for (let i = 0; i < 10; i++) { const x = rand(0, w), gr = g.createLinearGradient(0, 0, 0, h); gr.addColorStop(0, 'rgba(40,40,45,0.35)'); gr.addColorStop(1, 'rgba(40,40,45,0)'); g.fillStyle = gr; g.fillRect(x, 0, rand(3, 14), h); }
});
const crateTex = canvasTex(128, 128, (g, w, h) => {
  g.fillStyle = '#7a5a36'; g.fillRect(0, 0, w, h);
  for (let y = 0; y < h; y += 16) { g.fillStyle = y % 32 ? '#6d5030' : '#82603a'; g.fillRect(0, y, w, 15); g.fillStyle = 'rgba(0,0,0,0.35)'; g.fillRect(0, y + 15, w, 1); }
  g.fillStyle = '#5a4026'; g.fillRect(0, 0, w, 10); g.fillRect(0, h - 10, w, 10); g.fillRect(0, 0, 10, h); g.fillRect(w - 10, 0, 10, h);
  g.save(); g.translate(w / 2, h / 2); g.rotate(Math.PI / 4); g.fillRect(-90, -5, 180, 10); g.restore();
  speckle(g, w, h, 300, ['rgba(0,0,0,0.2)', 'rgba(255,220,160,0.08)'], 2);
});
const crateMat = new THREE.MeshStandardMaterial({ map: crateTex, roughness: 0.9 });
const crateGeo = new THREE.BoxGeometry(1.2, 1.2, 1.2);
/* a jersey barrier: this profile pushed 3 m along z */
const prof = new THREE.Shape();
prof.moveTo(-0.32, 0); prof.lineTo(0.32, 0); prof.lineTo(0.3, 0.08); prof.lineTo(0.12, 0.3); prof.lineTo(0.1, 0.82); prof.lineTo(-0.1, 0.82); prof.lineTo(-0.12, 0.3); prof.lineTo(-0.3, 0.08); prof.closePath();
const jerseyGeo = new THREE.ExtrudeGeometry(prof, { depth: 3, bevelEnabled: false }); jerseyGeo.translate(0, 0, -1.5);
const jerseyMat = new THREE.MeshStandardMaterial({ map: concreteTex, color: 0xd8d6cf, roughness: 0.95 });
const poolTex = glowTex('rgba(255,200,140,0.5)', 'rgba(255,160,80,0.16)');
const coneTex = canvasTex(4, 64, (g, w, h) => { const gr = g.createLinearGradient(0, 0, 0, h); gr.addColorStop(0, '#ffffff'); gr.addColorStop(0.5, '#555555'); gr.addColorStop(1, '#000000'); g.fillStyle = gr; g.fillRect(0, 0, w, h); });
/* a container's long side: corrugation, rails, rust running down, grime, the ISO code, the size-type code and the owner's mark */
function sideTex(color, code, long) {
  const w = long ? 512 : 256, h = 128;
  return canvasTex(w, h, (g) => {
    g.fillStyle = color; g.fillRect(0, 0, w, h);
    for (let x = 0, k = 0; x < w; x += 7, k++) { g.fillStyle = k % 2 ? shade(color, 0.76) : shade(color, 1.14); g.fillRect(x, 6, 3.5, h - 12); }
    g.fillStyle = shade(color, 0.55); g.fillRect(0, 0, w, 6); g.fillRect(0, h - 7, w, 7); g.fillRect(0, 0, 5, h); g.fillRect(w - 5, 0, 5, h);
    for (let i = 0; i < (long ? 14 : 7); i++) { const x = rand(5, w - 5), gr = g.createLinearGradient(0, 6, 0, rand(40, 120));
      gr.addColorStop(0, 'rgba(90,40,20,0.55)'); gr.addColorStop(1, 'rgba(90,40,20,0)'); g.fillStyle = gr; g.fillRect(x, 6, rand(2, 6), 116); }
    speckle(g, w, h, long ? 700 : 350, ['rgba(0,0,0,0.18)', 'rgba(255,255,255,0.06)', 'rgba(80,40,20,0.25)'], 2);
    g.fillStyle = 'rgba(240,236,226,0.92)'; g.textAlign = 'right'; g.font = '600 14px "IBM Plex Mono", monospace';
    g.fillText(code.text, w - 14, 26); g.font = '600 11px "IBM Plex Mono", monospace'; g.fillText(long ? '42G1' : '22G1', w - 14, 41);
    g.textAlign = 'left'; g.font = '34px "Black Han Sans", sans-serif'; g.fillStyle = 'rgba(240,236,226,0.7)'; g.fillText(code.owner.slice(0, 3), 18, 86);
  });
}
function doorTex(color) {
  return canvasTex(128, 128, (g, w, h) => {
    g.fillStyle = color; g.fillRect(0, 0, w, h);
    g.fillStyle = shade(color, 0.6); g.fillRect(0, 0, w, 6); g.fillRect(0, h - 6, w, 6); g.fillRect(0, 0, 6, h); g.fillRect(w - 6, 0, 6, h); g.fillRect(w / 2 - 1.5, 6, 3, h - 12);
    [20, 46, 82, 108].forEach((x) => { g.fillStyle = '#8f949a'; g.fillRect(x - 2, 8, 4, h - 16); g.fillStyle = '#5c6167'; g.fillRect(x - 5, 42, 10, 6); g.fillRect(x - 5, 84, 10, 6); });
    speckle(g, w, h, 220, ['rgba(0,0,0,0.2)', 'rgba(80,40,20,0.3)'], 2);
  });
}

/* ---- 5. the yard: buildStage(1) from src/04c_stage.js, stage-1 branches only ---- */
const colliders = []; // the game's physics boxes; here they only steer the layout (nothing may stand on anything else)
function addCollider(minx, miny, minz, maxx, maxy, maxz, kind) { const b = { minx, miny, minz, maxx, maxy, maxz, kind }; colliders.push(b); return b; }
const occupied = (minx, minz, maxx, maxz, m) => {
  for (const b of colliders) if (maxx + m > b.minx && minx - m < b.maxx && maxz + m > b.minz && minz - m < b.maxz) return true;
  return false;
};
const crates = [];
function buildStage() {
  const stage = 1, R = mulberry(S.seed), r = (a, b) => a + R() * (b - a);
  const G = new THREE.Group(); scene.add(G);
  scene.fog.color.setRGB(S.fog[0], S.fog[1], S.fog[2]); scene.fog.density = S.density;
  sky.material.uniforms.zenith.value.setRGB(S.zenith[0], S.zenith[1], S.zenith[2]);
  sky.material.uniforms.glow.value.setRGB(S.glow[0], S.glow[1], S.glow[2]);
  hemi.color.setHex(S.hemi[0]); hemi.groundColor.setHex(S.hemi[1]); hemi.intensity = S.hemi[2];
  moon.color.setHex(S.moon[0]); moon.intensity = S.moon[1];
  lights.forEach((L) => { L.color.setHex(S.lamp[0]); L.intensity = 0; L.userData.on = false; });
  renderer.toneMappingExposure = 1.15;

  const ground = new THREE.Mesh(new THREE.PlaneGeometry(240, 240), new THREE.MeshStandardMaterial({ map: asphalt, roughness: 0.93, color: 0xffffff }));
  ground.rotation.x = -Math.PI / 2; ground.receiveShadow = true; G.add(ground);

  /* perimeter: concrete walls on three sides, the quay edge to the east */
  const E = 67;
  const wallTex = concreteTex.clone(); wallTex.needsUpdate = true; wallTex.wrapS = wallTex.wrapT = THREE.RepeatWrapping; wallTex.repeat.set(34, 1);
  const wallMat = new THREE.MeshStandardMaterial({ map: wallTex, roughness: 0.95 });
  [[0, -E - 0.6, 2 * E + 2, 1.2], [0, E + 0.6, 2 * E + 2, 1.2], [-E - 0.6, 0, 1.2, 2 * E + 2]].forEach(([x, z, sx, sz]) => {
    const m = new THREE.Mesh(new THREE.BoxGeometry(sx, 4.2, sz), wallMat); m.position.set(x, 2.1, z); m.receiveShadow = true; G.add(m);
    addCollider(x - sx / 2, 0, z - sz / 2, x + sx / 2, 10, z + sz / 2, 'concrete');
  });
  const curb = new THREE.Mesh(new THREE.BoxGeometry(1, 0.45, 2 * E + 2), new THREE.MeshStandardMaterial({ map: concreteTex, color: 0xc9c6bd, roughness: 0.95 }));
  curb.position.set(E + 0.2, 0.22, 0); curb.receiveShadow = true; G.add(curb);
  addCollider(E - 0.3, 0, -E - 1, E + 1.5, 10, E + 1, 'concrete');
  const bollards = new THREE.InstancedMesh(new THREE.CylinderGeometry(0.22, 0.28, 0.7, 10), new THREE.MeshStandardMaterial({ color: 0x23262b, roughness: 0.6, metalness: 0.5 }), 12);
  const o = new THREE.Object3D();
  for (let i = 0; i < 12; i++) { o.position.set(E - 0.1, 0.8, -60 + i * 11); o.rotation.set(0, 0, 0); o.updateMatrix(); bollards.setMatrixAt(i, o.matrix); }
  bollards.frustumCulled = false; G.add(bollards);

  /* blocks of container stacks: a 5 x 5 grid of blocks (the middle one is the open plaza), 4 rows in each block */
  const place = [];
  function stack(x, z, long, axis, h) {
    const L = long ? 12.19 : 6.06, hx = axis === 'x' ? L / 2 : 1.22, hz = axis === 'x' ? 1.22 : L / 2;
    if (!h) { const q = R(); h = q < 0.28 ? 1 : q < 0.74 ? 2 : 3; }
    for (let lv = 0; lv < h; lv++) place.push({ x, z, long, lv, ci: Math.floor(R() * 8), axis });
    addCollider(x - hx, 0, z - hz, x + hx, h * 2.59, z + hz, 'metal');
  }
  for (const bx of [-48, -24, 0, 24, 48]) for (const bz of [-44, -22, 0, 22, 44]) {
    if ((bx === 0 && bz === 0) || R() < S.empty) continue;
    for (let k = 0; k < 4; k++) {
      const z = bz - 3.66 + k * 2.44, p = R();
      if (p < 0.12) continue;
      if (p < 0.34) { if (R() > 0.15) stack(bx - 3.05, z, false, 'x'); if (R() > 0.15) stack(bx + 3.05, z, false, 'x'); }
      else stack(bx, z, true, 'x');
    }
  }

  /* rubber-tyred gantry cranes straddling four blocks */
  const craneMat = new THREE.MeshStandardMaterial({ color: 0xc9a227, roughness: 0.6, metalness: 0.3 });
  const blinkMat = new THREE.MeshBasicMaterial({ color: 0xff3a3a, fog: false });
  [[-24, -22], [24, 22], [-48, 22], [48, -22]].forEach(([cx, cz]) => {
    const parts = [];
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) { parts.push([0.9, 21, 0.9, sx * 8.5, 10.5, sz * 6.6]); addCollider(cx + sx * 8.5 - 0.45, 0, cz + sz * 6.6 - 0.45, cx + sx * 8.5 + 0.45, 21, cz + sz * 6.6 + 0.45, 'metal'); }
    parts.push([18.8, 1.3, 1.3, 0, 21, -6.6], [18.8, 1.3, 1.3, 0, 21, 6.6], [1.3, 1.3, 14.5, -8.5, 21, 0], [1.3, 1.3, 14.5, 8.5, 21, 0]);
    parts.push([4, 2, 4, r(-5, 5), 22.6, 0], [2.2, 2.2, 2.2, 8.5, 17.5, -4.8], [1.6, 0.6, 3.6, -8.5, 0.6, 0], [1.6, 0.6, 3.6, 8.5, 0.6, 0]);
    const m = new THREE.Mesh(mergeBoxes(parts), craneMat); m.position.set(cx, 0, cz); m.castShadow = true; m.receiveShadow = true; G.add(m);
    const bl = new THREE.Mesh(new THREE.SphereGeometry(0.4, 8, 6), blinkMat); bl.position.set(cx, 22.3, cz - 6.6); G.add(bl); blink.push(bl);
  });

  /* lamp towers on a 4 x 4 grid where the ground is free; the six nearest the player get real lights */
  const lampSpots = [];
  for (const x of [-36, -12, 12, 36]) for (const z of [-33, -11, 11, 33]) if (!occupied(x - 0.3, z - 0.3, x + 0.3, z + 0.3, 0.5)) lampSpots.push([x, z]);
  const lit = lampSpots; // on the docks every post is lit (other stages leave some dark)
  const poles = new THREE.InstancedMesh(new THREE.CylinderGeometry(0.16, 0.22, 16, 8), new THREE.MeshStandardMaterial({ color: 0x3a3f48, roughness: 0.6, metalness: 0.6 }), lampSpots.length);
  const heads = new THREE.InstancedMesh(new THREE.BoxGeometry(1.4, 0.3, 0.7), new THREE.MeshBasicMaterial({ color: 0xffd08a }), Math.max(1, lit.length));
  const cones = new THREE.InstancedMesh(new THREE.ConeGeometry(6.5, 15, 24, 1, true), new THREE.MeshBasicMaterial({ color: S.lamp[0], map: coneTex, transparent: true, opacity: 0.1,
    blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide, fog: false }), Math.max(1, lit.length));
  const pools = new THREE.InstancedMesh(new THREE.PlaneGeometry(18, 18), new THREE.MeshBasicMaterial({ map: poolTex, color: S.lamp[0], transparent: true, blending: THREE.AdditiveBlending, depthWrite: false }), Math.max(1, lit.length));
  lampSpots.forEach(([x, z], i) => { o.position.set(x, 8, z); o.rotation.set(0, 0, 0); o.updateMatrix(); poles.setMatrixAt(i, o.matrix); addCollider(x - 0.25, 0, z - 0.25, x + 0.25, 16, z + 0.25, 'metal'); });
  lit.forEach(([x, z], i) => {
    o.position.set(x + 0.6, 15.9, z); o.rotation.set(0, 0, 0); o.updateMatrix(); heads.setMatrixAt(i, o.matrix);
    o.position.set(x + 0.6, 8.2, z); o.updateMatrix(); cones.setMatrixAt(i, o.matrix);
    o.position.set(x + 0.6, 0.03, z); o.rotation.set(-Math.PI / 2, 0, 0); o.updateMatrix(); pools.setMatrixAt(i, o.matrix);
    lamps.push({ x: x + 0.6, y: 15.2, z, d: 0 });
  });
  heads.count = cones.count = pools.count = lit.length;
  [poles, heads, cones, pools].forEach((m) => { m.frustumCulled = false; G.add(m); }); poles.castShadow = true;

  /* single containers dropped across the lanes */
  for (let i = 0, tries = 0; i < S.singles && tries < 300; tries++) {
    const x = r(-58, 58), z = r(-58, 58), axis = R() < 0.5 ? 'z' : 'x';
    const hx = axis === 'x' ? 3.05 : 1.22, hz = axis === 'x' ? 1.22 : 3.05;
    if (Math.hypot(x, z - 6) < 14 || occupied(x - hx, z - hz, x + hx, z + hz, 3)) continue;
    stack(x, z, false, axis, R() < 0.6 ? 1 : 2); i++;
  }
  /* jersey barriers: a ring around the plaza plus 16 in the lanes */
  const bar = [[-6, -3, 'x'], [6, -3, 'x'], [-9, 6, 'z'], [9, 6, 'z'], [0, 13, 'x'], [-3, -12, 'x'], [4, -14, 'z']];
  for (let i = 0, tries = 0; i < 16 && tries < 300; tries++) {
    const x = r(-60, 60), z = r(-60, 60), a = R() < 0.5 ? 'x' : 'z';
    if (occupied(x - 1.6, z - 1.6, x + 1.6, z + 1.6, 1.2)) continue;
    bar.push([x, z, a]); i++;
  }
  const bars = new THREE.InstancedMesh(jerseyGeo, jerseyMat, bar.length);
  bar.forEach(([x, z, a], i) => {
    o.position.set(x, 0, z); o.rotation.set(0, a === 'x' ? Math.PI / 2 : 0, 0); o.updateMatrix(); bars.setMatrixAt(i, o.matrix);
    if (a === 'x') addCollider(x - 1.5, 0, z - 0.3, x + 1.5, 0.82, z + 0.3, 'concrete'); else addCollider(x - 0.3, 0, z - 1.5, x + 0.3, 0.82, z + 1.5, 'concrete');
  });
  bars.castShadow = bars.receiveShadow = true; bars.frustumCulled = false; G.add(bars);

  /* 40 wooden crates all over the yard (in the game, shooting one open drops a potion) */
  placeCrates(G, S.crates, () => [r(-62, 62), r(-62, 62)], (x, z) => Math.hypot(x, z - 6) >= 5 && !occupied(x - 0.6, z - 0.6, x + 0.6, z + 0.6, 0.35));

  /* lane paint: dashes down the eight lanes, and a big "07" painted on the plaza */
  const paint = new THREE.MeshStandardMaterial({ color: 0xc9962c, roughness: 0.85 });
  const dash = [];
  for (const z of [-33, -11, 11, 33]) for (let t = -64; t <= 64; t += 4) dash.push([t, z, 0]);
  for (const x of [-36, -12, 12, 36]) for (let t = -64; t <= 64; t += 4) dash.push([x, t, 1]);
  const dashes = new THREE.InstancedMesh(new THREE.PlaneGeometry(2.2, 0.16), paint, dash.length);
  let nd = 0;
  dash.forEach(([x, z, rot]) => { if (occupied(x - 0.1, z - 0.1, x + 0.1, z + 0.1, 0)) return;
    o.position.set(x, 0.012, z); o.rotation.set(-Math.PI / 2, 0, rot ? Math.PI / 2 : 0); o.updateMatrix(); dashes.setMatrixAt(nd++, o.matrix); });
  dashes.count = nd; dashes.receiveShadow = true; dashes.frustumCulled = false; G.add(dashes);
  const t07 = canvasTex(256, 128, (g, w, h) => { g.fillStyle = 'rgba(201,150,44,0.9)'; g.font = '96px "Black Han Sans", sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('07', w / 2, h / 2 + 4); });
  const lbl = new THREE.Mesh(new THREE.PlaneGeometry(10, 5), new THREE.MeshStandardMaterial({ map: t07, transparent: true, roughness: 0.85, depthWrite: false, opacity: 1 }));
  lbl.rotation.x = -Math.PI / 2; lbl.position.set(0, 0.014, 1); lbl.receiveShadow = true; G.add(lbl);

  /* containers, instanced per colour and length: ends get the door picture, the long sides their own code */
  const groups = {};
  place.forEach((p) => { const k = p.ci + '_' + (p.long ? 1 : 0); (groups[k] = groups[k] || []).push(p); });
  const doorM = {}, topM = {};
  let serial = 418203 + stage * 1111;
  Object.keys(groups).forEach((k) => {
    const list = groups[k], ci = list[0].ci, long = list[0].long, color = CONT_COLORS[ci];
    serial = (serial * 7 + 1301) % 1000000;
    const code = isoCode(OWNERS[(ci * 3 + (long ? 1 : 0)) % OWNERS.length], serial);
    const side = new THREE.MeshStandardMaterial({ map: sideTex(color, code, long), roughness: 0.62, metalness: 0.3 });
    const door = doorM[ci] || (doorM[ci] = new THREE.MeshStandardMaterial({ map: doorTex(color), roughness: 0.62, metalness: 0.3 }));
    const top = topM[ci] || (topM[ci] = new THREE.MeshStandardMaterial({ color: shade(color, 0.75), roughness: 0.75, metalness: 0.25 }));
    const im = new THREE.InstancedMesh(new THREE.BoxGeometry(long ? 12.19 : 6.06, 2.59, 2.44), [door, door, top, top, side, side], list.length);
    list.forEach((p, i) => { o.position.set(p.x, 1.295 + p.lv * 2.59, p.z); o.rotation.set(0, p.axis === 'z' ? Math.PI / 2 : 0, 0); o.updateMatrix(); im.setMatrixAt(i, o.matrix); });
    im.castShadow = im.receiveShadow = true; im.frustumCulled = false; G.add(im);
  });
  return { boxes: place.length, groups: Object.keys(groups).length, lamps: lamps.length, barriers: bar.length, crates: crates.length };
}
/* crates share one instanced mesh */
function placeCrates(G, count, cand, fits) {
  const o = new THREE.Object3D(), im = new THREE.InstancedMesh(crateGeo, crateMat, Math.max(1, count));
  for (let i = 0, tries = 0; i < count && tries < count * 40; tries++) {
    const [x, z, y0] = cand(), y = y0 || 0; if (!fits(x, z, y)) continue;
    o.position.set(x, y + 0.6, z); o.rotation.set(0, rand(-0.2, 0.2), 0); o.updateMatrix(); im.setMatrixAt(i, o.matrix);
    const c = { idx: i, hp: 45, x, z, y, dead: false };
    c.b = addCollider(x - 0.6, y, z - 0.6, x + 0.6, y + 1.2, z + 0.6, 'wood'); crates.push(c); i++;
  }
  im.count = crates.length; im.castShadow = im.receiveShadow = true; im.frustumCulled = false; G.add(im);
}
/* every frame: lamps follow the player, the moon's shadow box follows in whole shadow texels, red lights blink */
function updateWorld(dt, t, px, pz) {
  lampT -= dt;
  if (lampT <= 0) {
    lampT = 0.35;
    lamps.forEach((l) => { l.d = (l.x - px) * (l.x - px) + (l.z - pz) * (l.z - pz); });
    const near = lamps.slice().sort((a, b) => a.d - b.d);
    lights.forEach((light, i) => { const s = near[i]; light.userData.on = !!s; if (s) light.position.set(s.x, s.y, s.z); });
  }
  lights.forEach((light) => { light.intensity = light.userData.on ? S.lamp[1] : 0; });
  const texel = 80 / moon.shadow.mapSize.x, sx = Math.round(px / texel) * texel, sz = Math.round(pz / texel) * texel;
  const off = [-30, 50, -20]; // where the moonlight comes from (north-west, high)
  moon.position.set(sx + off[0], off[1], sz + off[2]); moon.target.position.set(sx, 0, sz);
  blink.forEach((b, i) => { b.visible = ((t + i * 0.3) % 1.8) < 0.25; });
}

/* ---- 6. post (src/03b_gfx.js): 4x multisampled frame, bloom down and up a mip chain, vignette, saturation, dither;
   ambient occlusion from a half-size depth pass at the top levels ---- */
const Post = (() => {
  const can = renderer.capabilities.isWebGL2 && !!THREE.WebGLMultisampleRenderTarget;
  const N_MIP = 5, _v = new THREE.Vector2();
  let rt = null, mips = [], w = 0, h = 0;
  const cam = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1), pscene = new THREE.Scene();
  const tri = new THREE.BufferGeometry();
  tri.setAttribute('position', new THREE.Float32BufferAttribute([-1, -1, 0, 3, -1, 0, -1, 3, 0], 3));
  tri.setAttribute('uv', new THREE.Float32BufferAttribute([0, 0, 2, 0, 0, 2], 2));
  const quad = new THREE.Mesh(tri); quad.frustumCulled = false; pscene.add(quad);
  const VS = 'varying vec2 vUv; void main() { vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }';
  const mk = (fs, uniforms, blending) => new THREE.ShaderMaterial({ vertexShader: VS, fragmentShader: fs, uniforms, depthTest: false, depthWrite: false,
    blending: blending || THREE.NoBlending, transparent: !!blending, toneMapped: false });
  const texel = () => ({ value: new THREE.Vector2() });
  const bright = mk(`uniform sampler2D tex; uniform vec2 texel; uniform float threshold, knee; varying vec2 vUv;
    vec3 tap(vec2 o) { return texture2D(tex, vUv + o * texel).rgb; }
    void main() {
      vec3 c = (tap(vec2(-1.0, -1.0)) + tap(vec2(1.0, -1.0)) + tap(vec2(-1.0, 1.0)) + tap(vec2(1.0, 1.0))) * 0.25;
      float br = max(c.r, max(c.g, c.b));
      float s = clamp(br - threshold + knee, 0.0, 2.0 * knee); s = s * s / (4.0 * knee + 1e-4);
      gl_FragColor = vec4(c * max(s, br - threshold) / max(br, 1e-4), 1.0);
    }`, { tex: { value: null }, texel: texel(), threshold: { value: 0.76 }, knee: { value: 0.14 } });
  const down = mk(`uniform sampler2D tex; uniform vec2 texel; varying vec2 vUv;
    void main() {
      vec3 s = texture2D(tex, vUv).rgb * 4.0;
      s += texture2D(tex, vUv - texel).rgb + texture2D(tex, vUv + texel).rgb;
      s += texture2D(tex, vUv + vec2(texel.x, -texel.y)).rgb + texture2D(tex, vUv + vec2(-texel.x, texel.y)).rgb;
      gl_FragColor = vec4(s * 0.125, 1.0);
    }`, { tex: { value: null }, texel: texel() });
  const up = mk(`uniform sampler2D tex; uniform vec2 texel; varying vec2 vUv;
    void main() {
      vec3 s = texture2D(tex, vUv + vec2(-2.0 * texel.x, 0.0)).rgb + texture2D(tex, vUv + vec2(2.0 * texel.x, 0.0)).rgb
             + texture2D(tex, vUv + vec2(0.0, -2.0 * texel.y)).rgb + texture2D(tex, vUv + vec2(0.0, 2.0 * texel.y)).rgb;
      s += (texture2D(tex, vUv - texel).rgb + texture2D(tex, vUv + texel).rgb
          + texture2D(tex, vUv + vec2(texel.x, -texel.y)).rgb + texture2D(tex, vUv + vec2(-texel.x, texel.y)).rgb) * 2.0;
      gl_FragColor = vec4(s / 12.0, 1.0);
    }`, { tex: { value: null }, texel: texel() }, THREE.AdditiveBlending);
  const final = mk(`uniform sampler2D scene, bloom; uniform float strength, vig, sat; varying vec2 vUv;
    void main() {
      vec3 c = texture2D(scene, vUv).rgb + texture2D(bloom, vUv).rgb * strength;
      float l = dot(c, vec3(0.299, 0.587, 0.114)); c = mix(vec3(l), c, sat);
      vec2 q = vUv - 0.5; c *= clamp(1.0 - dot(q, q) * vig, 0.0, 1.0);
      c += (fract(sin(dot(gl_FragCoord.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0;
      gl_FragColor = vec4(c, 1.0);
    }`, { scene: { value: null }, bloom: { value: null }, strength: { value: 0.55 }, vig: { value: 0.6 }, sat: { value: 1.07 } });
  let dRT = null, aoA = null, aoB = null, aoW = 0, aoH = 0;
  const depthMats = {}, solid = [], _cc = new THREE.Color();
  const depthFor = (o) => {
    const k = (o.isInstancedMesh ? (o.instanceColor ? 'c' : 'i') : 'p') + ((Array.isArray(o.material) ? o.material[0] : o.material).side || 0);
    return depthMats[k] || (depthMats[k] = new THREE.MeshBasicMaterial({ color: 0x000000, fog: false, toneMapped: false, side: (Array.isArray(o.material) ? o.material[0] : o.material).side }));
  };
  const LIN = `uniform float cNear, cFar; uniform sampler2D tDepth;
    float viewZ(vec2 uv) { float d = texture2D(tDepth, uv).x; return (cNear * cFar) / ((cFar - cNear) * d - cFar); }`;
  const aoMat = mk(LIN + `
    uniform sampler2D tMask; uniform mat4 projInv; uniform vec2 texel; uniform float radius, intensity, bias, maxDist, pxPerM, maxPx; varying vec2 vUv;
    vec3 vpos(vec2 uv) { float d = texture2D(tDepth, uv).x; vec4 c = projInv * vec4(uv * 2.0 - 1.0, d * 2.0 - 1.0, 1.0); return c.xyz / c.w; }
    void main() {
      float d0 = texture2D(tDepth, vUv).x;
      if (d0 >= 0.99999 || texture2D(tMask, vUv).r > 0.02) { gl_FragColor = vec4(1.0); return; }
      vec3 P = vpos(vUv); float dist = -P.z;
      if (dist > maxDist) { gl_FragColor = vec4(1.0); return; }
      vec3 pr = vpos(vUv + vec2(texel.x, 0.0)) - P, pl = P - vpos(vUv - vec2(texel.x, 0.0));
      vec3 pu = vpos(vUv + vec2(0.0, texel.y)) - P, pd = P - vpos(vUv - vec2(0.0, texel.y));
      vec3 N = normalize(cross(abs(pr.z) < abs(pl.z) ? pr : pl, abs(pu.z) < abs(pd.z) ? pu : pd));
      float rpx = min(maxPx, radius * pxPerM / dist), r2 = radius * radius, sum = 0.0;
      float phi = 6.2831853 * fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
      for (int i = 0; i < 12; i++) {
        float a = (float(i) + 0.5) / 12.0, ang = a * 6.2831853 * 7.0 + phi;
        vec2 uv = vUv + vec2(cos(ang), sin(ang)) * (a * rpx) * texel;
        if (texture2D(tDepth, uv).x >= 0.99999) continue;
        vec3 v = vpos(uv) - P; float vv = dot(v, v), vn = dot(v, N);
        float f = max(r2 - vv, 0.0), g = texture2D(tMask, uv).r > 0.02 ? 0.3 : 1.0;
        sum += g * f * f * f * max((vn - bias) / (0.01 + vv), 0.0);
      }
      float A = max(0.0, 1.0 - sum * intensity / pow(radius, 6.0) * (5.0 / 12.0));
      gl_FragColor = vec4(mix(1.0, A, smoothstep(maxDist, maxDist * 0.6, dist)), 1.0, 1.0, 1.0);
    }`, { tMask: { value: null }, tDepth: { value: null }, cNear: { value: 0.05 }, cFar: { value: 460 }, projInv: { value: new THREE.Matrix4() }, texel: texel(),
    radius: { value: 0.85 }, intensity: { value: 1.3 }, bias: { value: 0.012 }, maxDist: { value: 42 }, pxPerM: { value: 300 }, maxPx: { value: 48 } });
  const aoBlur = mk(LIN + `
    uniform sampler2D tAO; uniform vec2 dir; varying vec2 vUv;
    void main() {
      float zc = viewZ(vUv), sum = 0.0, wsum = 0.0;
      for (int i = -3; i <= 3; i++) {
        vec2 uv = vUv + dir * float(i); float z = viewZ(uv);
        float w = exp(-float(i * i) / 8.0) * max(0.0, 1.0 - abs(z - zc) / (0.04 * abs(zc) + 0.08));
        sum += texture2D(tAO, uv).r * w; wsum += w;
      }
      gl_FragColor = vec4(wsum > 0.0 ? sum / wsum : 1.0, 1.0, 1.0, 1.0);
    }`, { tDepth: { value: null }, tAO: { value: null }, cNear: { value: 0.05 }, cFar: { value: 460 }, dir: { value: new THREE.Vector2() } });
  const aoMul = new THREE.ShaderMaterial({ vertexShader: VS, fragmentShader: `uniform sampler2D tAO; uniform float strength; varying vec2 vUv;
      void main() { gl_FragColor = vec4(vec3(mix(1.0, texture2D(tAO, vUv).r, strength)), 1.0); }`,
    uniforms: { tAO: { value: null }, strength: { value: 0.9 } }, depthTest: false, depthWrite: false, transparent: true, toneMapped: false,
    blending: THREE.CustomBlending, blendEquation: THREE.AddEquation, blendSrc: THREE.ZeroFactor, blendDst: THREE.SrcColorFactor });
  function aoTargets() {
    const hw = Math.max(1, w >> 1), hh = Math.max(1, h >> 1);
    if (dRT && hw === aoW && hh === aoH) return;
    aoW = hw; aoH = hh;
    if (dRT) { dRT.depthTexture.dispose(); dRT.dispose(); aoA.dispose(); aoB.dispose(); }
    dRT = new THREE.WebGLRenderTarget(hw, hh, { depthBuffer: true, stencilBuffer: false });
    dRT.depthTexture = new THREE.DepthTexture(hw, hh); dRT.depthTexture.type = THREE.UnsignedIntType;
    const o = { depthBuffer: false, stencilBuffer: false, minFilter: THREE.LinearFilter, magFilter: THREE.LinearFilter };
    aoA = new THREE.WebGLRenderTarget(hw, hh, o); aoB = new THREE.WebGLRenderTarget(hw, hh, o);
  }
  function occlusion() {
    aoTargets();
    // the solid world only: sky, light cones, pools, points and sprites live on layer 1
    camera.layers.set(0);
    for (const s of solid) { s.m = s.o.material; s.o.material = s.d; }
    renderer.getClearColor(_cc); const ca = renderer.getClearAlpha();
    renderer.setClearColor(0x000000, 1); renderer.setRenderTarget(dRT); renderer.clear(); renderer.render(scene, camera);
    renderer.setClearColor(_cc, ca);
    for (const s of solid) s.o.material = s.m;
    camera.layers.enable(1);
    const U = aoMat.uniforms, dt = dRT.depthTexture;
    U.tMask.value = dRT.texture; U.tDepth.value = dt; U.cNear.value = camera.near; U.cFar.value = camera.far; U.projInv.value.copy(camera.projectionMatrixInverse);
    U.texel.value.set(1 / aoW, 1 / aoH); U.pxPerM.value = camera.projectionMatrix.elements[5] * 0.5 * aoH;
    pass(aoMat, aoA);
    const B = aoBlur.uniforms; B.tDepth.value = dt; B.cNear.value = camera.near; B.cFar.value = camera.far;
    B.tAO.value = aoA.texture; B.dir.value.set(1 / aoW, 0); pass(aoBlur, aoB);
    B.tAO.value = aoB.texture; B.dir.value.set(0, 1 / aoH); pass(aoBlur, aoA);
    aoMul.uniforms.tAO.value = aoA.texture; pass(aoMul, rt);
  }
  function size() {
    rt.setSize(w, h);
    let mw = w, mh = h;
    for (const m of mips) { mw = Math.max(1, mw >> 1); mh = Math.max(1, mh >> 1); m.setSize(mw, mh); }
  }
  function ensure() {
    renderer.getDrawingBufferSize(_v);
    if (!rt) {
      w = _v.x; h = _v.y;
      rt = new THREE.WebGLMultisampleRenderTarget(w, h, { format: THREE.RGBAFormat, encoding: THREE.sRGBEncoding, stencilBuffer: false });
      rt.samples = 4;
      for (let i = 0; i < N_MIP; i++) mips.push(new THREE.WebGLRenderTarget(1, 1, { format: THREE.RGBAFormat, depthBuffer: false, stencilBuffer: false, minFilter: THREE.LinearFilter, magFilter: THREE.LinearFilter }));
      size();
    } else if (_v.x !== w || _v.y !== h) { w = _v.x; h = _v.y; size(); }
  }
  function pass(mat, target) { quad.material = mat; renderer.setRenderTarget(target); renderer.render(pscene, cam); }
  return {
    can,
    begin() { ensure(); renderer.setRenderTarget(rt); },
    afterScene(useAO) { if (useAO) { occlusion(); renderer.setRenderTarget(rt); } },
    /* keep see-through things out of the AO depth pass */
    tag(root) {
      camera.layers.enable(1); solid.length = 0;
      root.traverse((o) => {
        const m = o.material;
        const see = o.isSprite || o.isPoints || o.isLine || (m && (Array.isArray(m) ? m.some((x) => x.transparent || x.alphaTest > 0) : (m.transparent || m.isShaderMaterial)));
        if (see) o.layers.set(1);
        else if (o.isMesh && m) solid.push({ o, m: null, d: depthFor(o) });
      });
    },
    end() {
      bright.uniforms.tex.value = rt.texture; bright.uniforms.texel.value.set(1 / w, 1 / h); pass(bright, mips[0]);
      for (let i = 1; i < N_MIP; i++) { const s = mips[i - 1]; down.uniforms.tex.value = s.texture; down.uniforms.texel.value.set(1 / s.width, 1 / s.height); pass(down, mips[i]); }
      for (let i = N_MIP - 1; i > 0; i--) { const s = mips[i]; up.uniforms.tex.value = s.texture; up.uniforms.texel.value.set(0.5 / s.width, 0.5 / s.height); pass(up, mips[i - 1]); }
      final.uniforms.scene.value = rt.texture; final.uniforms.bloom.value = mips[0].texture; pass(final, null);
    },
    release() {
      if (rt) { rt.dispose(); mips.forEach((m) => m.dispose()); rt = null; mips = []; }
      if (dRT) { dRT.depthTexture.dispose(); dRT.dispose(); aoA.dispose(); aoB.dispose(); dRT = null; aoW = aoH = 0; }
    },
  };
})();

/* ---- 7. the game's quality ladder for computers (phones in the game draw without post at their own resolution) ---- */
const LEVELS = [
  { name: '낮음', pr: 0.85, post: false, shadow: 1024 },
  { name: '보통', pr: 1, post: false, shadow: 2048 },
  { name: '높음', pr: 1, post: true, shadow: 2048 },
  { name: '매우 높음', pr: 1.5, post: true, shadow: 4096, ao: true },
  { name: '최고', pr: 2, post: true, shadow: 4096, ao: true },
];
let level = 4, Lq = LEVELS[4];
function setLevel(l) {
  level = clamp(l, 0, LEVELS.length - 1); Lq = LEVELS[level];
  renderer.setPixelRatio(Math.min(Lq.pr, dpr));
  onResize();
  const sh = moon.shadow;
  if (sh.mapSize.x !== Lq.shadow) { sh.mapSize.set(Lq.shadow, Lq.shadow); if (sh.map) { sh.map.dispose(); sh.map = null; } }
  if (!(Lq.post && Post.can)) Post.release();
  showBar();
}

/* ---- 8. build, then look around ---- */
/* the five views the reference pictures in the .md were taken from, and a map view from straight above */
const VIEWS = [
  ['출발 자리', 0, 1.62, 6, 0, 0],
  ['남쪽 길', 12, 1.62, 58, 0, 0],
  ['부두와 배', 58, 1.62, 40, -0.9, 0.02],
  ['크레인', 24, 1.62, 38, 0, 0.32],
  ['위에서', -30, 26, 52, -0.55, -0.42],
  ['지도', 0, 96, 0, 0, -Math.PI / 2],
];
let yaw = 0, pitch = 0, mapMode = false, frozen = false, time = 0;
/* the buttons along the bottom: the six views and the quality */
let viewOn = 0;
function showBar(on) {
  if (on !== undefined) viewOn = on;
  const bar = $('bar'); bar.textContent = '';
  VIEWS.forEach((v, i) => { const b = document.createElement('button'); b.textContent = (i + 1) + ' ' + v[0]; if (i === viewOn) b.className = 'on';
    b.onclick = () => setView(i); bar.appendChild(b); });
  const q = document.createElement('button'); q.textContent = '화질: ' + Lq.name; q.onclick = () => setLevel((level + 1) % LEVELS.length); bar.appendChild(q);
}
const built = buildStage();
Post.tag(scene);
const params = new URLSearchParams(location.search);
setLevel(params.has('q') ? +params.get('q') : isTouch ? 1 : 4);

function setCam(x, y, z, yw, pt) { camera.position.set(x, y, z); yaw = yw; pitch = pt; lampT = 0; }
function setView(i) {
  const v = VIEWS[clamp(i, 0, VIEWS.length - 1)];
  mapMode = v[0] === '지도';
  scene.fog.density = mapMode ? 0 : S.density; // the map view clears the fog away, or it would be all fog from up there
  setCam(v[1], v[2], v[3], v[4], v[5]); showBar(i);
}
setView(params.has('view') ? +params.get('view') - 1 : 0);

/* keys: physical positions (WASD works on any keyboard layout) */
const keys = new Set();
addEventListener('keydown', (e) => {
  keys.add(e.code);
  const d = /^Digit([1-6])$/.exec(e.code); if (d) setView(+d[1] - 1);
  if (e.code === 'KeyG') setLevel((level + 1) % LEVELS.length);
  if (e.code === 'KeyH') $('hud').classList.toggle('min');
  if (e.code === 'KeyU') document.body.classList.toggle('lean');
});
addEventListener('keyup', (e) => keys.delete(e.code));
addEventListener('blur', () => keys.clear());
/* mouse: drag to look. touch: drag on the left of the screen to move, on the right to look */
const cv = renderer.domElement, ptrs = new Map();
cv.addEventListener('pointerdown', (e) => {
  try { cv.setPointerCapture(e.pointerId); } catch (err) {}
  const kind = e.pointerType === 'touch' && e.clientX < innerWidth * 0.45 ? 'move' : 'look';
  ptrs.set(e.pointerId, { x0: e.clientX, y0: e.clientY, x: e.clientX, y: e.clientY, kind }); cv.classList.add('drag');
});
cv.addEventListener('pointermove', (e) => {
  const p = ptrs.get(e.pointerId); if (!p) return;
  if (p.kind === 'look') { yaw -= (e.clientX - p.x) * 0.0042; pitch = clamp(pitch - (e.clientY - p.y) * 0.0042, -Math.PI / 2, 1.5); }
  p.x = e.clientX; p.y = e.clientY;
});
const ptrEnd = (e) => { ptrs.delete(e.pointerId); if (!ptrs.size) cv.classList.remove('drag'); };
cv.addEventListener('pointerup', ptrEnd); cv.addEventListener('pointercancel', ptrEnd);
cv.addEventListener('wheel', (e) => { e.preventDefault(); const f = new THREE.Vector3(); camera.getWorldDirection(f); camera.position.addScaledVector(f, -e.deltaY * 0.02); }, { passive: false });
function moveCamera(dt) {
  let fx = 0, fz = 0, fy = 0;
  if (keys.has('KeyW') || keys.has('ArrowUp')) fz -= 1;
  if (keys.has('KeyS') || keys.has('ArrowDown')) fz += 1;
  if (keys.has('KeyA') || keys.has('ArrowLeft')) fx -= 1;
  if (keys.has('KeyD') || keys.has('ArrowRight')) fx += 1;
  if (keys.has('KeyE') || keys.has('Space')) fy += 1;
  if (keys.has('KeyQ') || keys.has('KeyC')) fy -= 1;
  for (const p of ptrs.values()) if (p.kind === 'move') { fx += clamp((p.x - p.x0) / 70, -1, 1); fz += clamp((p.y - p.y0) / 70, -1, 1); }
  const sp = (keys.has('ShiftLeft') || keys.has('ShiftRight') ? 3 : 1) * (mapMode ? 30 : 7) * dt;
  const s = Math.sin(yaw), c = Math.cos(yaw);
  camera.position.x = clamp(camera.position.x + (fx * c + fz * s) * sp, -300, 300);
  camera.position.z = clamp(camera.position.z + (-fx * s + fz * c) * sp, -300, 300);
  camera.position.y = clamp(camera.position.y + fy * sp, 0.3, 200);
  camera.rotation.set(pitch, yaw, 0);
}

$('help').innerHTML = (isTouch
  ? ['왼쪽 끌기: 움직이기', '오른쪽 끌기: 둘러보기', '아래 단추: 시점과 화질']
  : ['드래그: 둘러보기', 'W A S D: 움직이기', 'Q / E: 아래 / 위', 'Shift: 빠르게', '휠: 앞뒤', '1–6: 시점', 'G: 화질', 'H: 글 접기', 'U: 글과 단추 숨기기'])
  .map((t) => '<span style="white-space:nowrap">' + t + '</span>').join(' · ');
if (params.get('hud') === '0') document.body.classList.add('lean');
say(''); $('hud').hidden = false; $('bar').hidden = false;

/* ---- 9. the frame, in the game's order ---- */
let last = performance.now(), ms = 16.7, statT = 0;
function frame(now) {
  requestAnimationFrame(frame);
  const dt = Math.min(0.1, Math.max(0, (now - last) / 1000)); last = now;
  if (!frozen) time += dt;
  moveCamera(dt);
  updateWorld(dt, time, camera.position.x, camera.position.z);
  sky.position.copy(camera.position);
  renderer.info.reset();
  const post = Lq.post && Post.can, ao = post && !!Lq.ao && !mapMode;
  if (post) Post.begin();
  renderer.shadowMap.needsUpdate = true;
  renderer.clear(); renderer.render(scene, camera);
  if (post) Post.afterScene(ao);
  if (post) Post.end();
  ms += (dt * 1000 - ms) * 0.05; statT -= dt;
  if (statT <= 0) {
    statT = 0.25;
    const p = camera.position, deg = ((-yaw * 180 / Math.PI) % 360 + 360) % 360;
    $('stats').textContent = '화질 ' + Lq.name + ' · 후처리 ' + (post ? '켬' : '끔') + ' · AO ' + (ao ? '켬' : '끔') + ' · 그림자 ' + moon.shadow.mapSize.x + '\n'
      + Math.round(1000 / ms) + ' fps · ' + ms.toFixed(1) + ' ms · 그리기 ' + renderer.info.render.calls + ' · 삼각형 ' + Math.round(renderer.info.render.triangles / 1000) + 'k\n'
      + 'x ' + p.x.toFixed(1) + '  y ' + p.y.toFixed(1) + '  z ' + p.z.toFixed(1) + ' · 방향 ' + Math.round(deg) + '° (0° = 북쪽, -z)'
      + (mapMode ? '\n지도 보기: 안개를 걷어 냄' : '');
  }
}
requestAnimationFrame(frame);

/* for scripts and screenshots: viewer.view(1..6), viewer.cam(x, y, z, yaw, pitch), viewer.quality(0..4), viewer.freeze(t) */
window.viewer = {
  view: (n) => setView(n - 1), cam: setCam, quality: setLevel,
  freeze: (t) => { frozen = t !== undefined && t !== null; if (frozen) time = t; },
  info: () => Object.assign({ level: Lq.name, post: Lq.post && Post.can, calls: renderer.info.render.calls, triangles: renderer.info.render.triangles,
    lampSpots: lamps.length, colliders: colliders.length }, built),
  layout: () => ({ boxes: colliders.map((b) => [b.minx, b.miny, b.minz, b.maxx, b.maxy, b.maxz, b.kind]), lamps: lamps.map((l) => [l.x, l.z]) }),
};
}
})();
</script>
</body>
</html>
````

## 5. Godot 4 독립 프로젝트

게임의 Godot판(`godot/scripts/`)에서 그림을 그리는 스크립트를 그대로 가져와, 플레이어 대신 자유 카메라를 단 프로젝트예요. Godot 4.7로 만들고 확인했어요(게임과 같은 판). 더 낮은 판은 해 보지 않았어요.

````text
stage1-map-godot/
├── project.godot          설정: Forward+(컴퓨터), 웹·휴대폰은 Compatibility, 셰이더 전역 값 yard_*
├── viewer.tscn            시작 장면
├── viewer.gd              보기 프로그램: main.gd처럼 화면을 짜고 자유 카메라를 담
├── scripts/
│   ├── world.gd           스테이지 1의 맵: 게임의 world.gd에서 스테이지 1에 쓰는 줄만 그대로 (494줄)
│   ├── phys.gd            게임의 Phys 가운데 배치에 쓰는 것만 (충돌 상자 목록, occupied)
│   ├── gfx.gd             게임 그대로: three.js r128처럼 그리는 재질·셰이더·텍스처
│   ├── moonshadow.gd      게임 그대로: 달 그림자 지도 (Compatibility)
│   ├── aoview.gd          게임 그대로: 주변 가림 (AO)
│   ├── grade.gd           게임 그대로: 블룸·색 보정·비네트
│   └── picture.gd         게임 그대로: 3D 그림을 따로 그려(4배 멀티샘플) 창에 보임
└── fonts/                 OFL 글꼴 둘 (받아서 넣기)
    ├── blackhansans_BlackHanSans-Regular.ttf
    └── ibmplexmono_IBMPlexMono-SemiBold.ttf
````

**글꼴 받기** (둘 다 SIL Open Font License; 라이선스 글은 같은 폴더의 `*_OFL.txt`):
- https://raw.githubusercontent.com/wonbin641/legendary-octo-waffle/main/godot/fonts/blackhansans_BlackHanSans-Regular.ttf
- https://raw.githubusercontent.com/wonbin641/legendary-octo-waffle/main/godot/fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf

Black Han Sans는 바닥의 "07"과 컨테이너 옆면의 큰 회사 글자, IBM Plex Mono는 컨테이너 번호와 형식 기호(42G1, 22G1)에 써요.

**열기와 조작.**
- 편집기로 열면 글꼴을 알아서 들여와요. 명령줄로만 돌릴 때는 먼저 `godot --headless --import --path .`를 한 번 해요.
- 조작은 HTML과 같아요: W A S D, E/Space, Q/C, Shift, 마우스 단추를 누른 채 끌기, 휠, 1~6, G(8단계를 돌아가며), H.

**명령줄.**
- `godot --path . -- --level 3 --view 4`: 화질 단계 0~7(처음 7 최고), 처음 시점 1~6.
- `godot --path . --resolution 1280x720 -- --shots 폴더`: 여섯 시점을 PNG로 저장하고 끝나요(6절의 그림을 이렇게 찍었어요).
- 웹·휴대폰과 같은 그림을 보려면 `--rendering-method gl_compatibility`를 더해요.

**게임에서 뺀 것.** world.gd에서 `(standalone)`이라 적은 곳이에요.
- 다른 스테이지(마을, 연구소, 배, 사바나, 장난감 방, 엘프 숲 등)의 갈래.
- 적·아이템·손에 든 총, 효과(Fx)와 소리, 저장(Store).
- 화질 사다리의 자동 조절, 적의 길 찾기 격자와 출현 자리 계산.

남은 줄은 게임과 글자 하나 다르지 않고 순서도 같아요. `iso_code()`는 게임에서 `store.gd`에 있던 것을 그대로 옮겼어요.

### project.godot

````ini
; Yarr! 07, stage 1 alone (the container yard at night): the game's own drawing code (scripts/gfx.gd, world.gd, picture.gd,
; grade.gd, aoview.gd, moonshadow.gd) with a free camera (viewer.gd). Made and tried with Godot 4.7 (the game's own version).

config_version=5

[application]

config/name="Yarr! 07 - stage 1 (yard)"
run/main_scene="res://viewer.tscn"
config/features=PackedStringArray("4.7", "Forward Plus")
boot_splash/bg_color=Color(0.043, 0.059, 0.102, 1)
boot_splash/show_image=false

[autoload]

Phys="*res://scripts/phys.gd"

[display]

window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="disabled"

[rendering]

renderer/rendering_method="forward_plus"
renderer/rendering_method.mobile="gl_compatibility"
renderer/rendering_method.web="gl_compatibility"
anti_aliasing/quality/msaa_3d=1
textures/default_filters/anisotropic_filtering_level=4
lights_and_shadows/directional_shadow/size=2048

[shader_globals]

yard_exposure={
"type": "float",
"value": 1.0
}
yard_tone_k={
"type": "float",
"value": 1.0
}
yard_fog_density={
"type": "float",
"value": 0.0
}
yard_fog_disp={
"type": "vec3",
"value": Vector3(0, 0, 0)
}
yard_fog_scene={
"type": "vec3",
"value": Vector3(0, 0, 0)
}
yard_fog_end={
"type": "float",
"value": 100.0
}
````

### viewer.tscn

````text
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://viewer.gd" id="1"]

[node name="Viewer" type="Node"]
script = ExtResource("1")
````

### viewer.gd

````gdscript
extends Node
## Yarr! 07, stage 1 (the container yard at night) on its own, with a free camera instead of the player. The picture is set
## up as the game's main.gd sets it up: the world drawn into a picture of its own (Picture, four times multisampled), the
## finishing pass (Grade: bloom, grading, vignette) from that picture, the window itself drawing no 3D, and the quality
## ladder's levels (World.GFX_LEVELS) for the picture's size, the finishing pass, the moon's shadow and the occlusion.
##
## Keys: W A S D or the arrows move, E or Space up, Q or C down, Shift three times faster; drag with a mouse button to look;
## the wheel moves along the view; 1 to 6 the fixed views; G the next quality level; H hides this text.
## Command line (after "--"): --level N (0-7, default 7 = 최고), --view N (1-6), --shots DIR (saves every view as a PNG into
## DIR and quits). The window's size is Godot's own --resolution WxH (before "--"); the project's is 1280x720.

const BASE_FOV := 74.0
## [name, x, y, z, yaw, pitch]: the eye at 1.62 m (the game's Player.EYE); yaw 0 looks north (-z), positive turns left
const VIEWS := [
	["start", 0.0, 1.62, 6.0, 0.0, 0.0],
	["south lane", 12.0, 1.62, 58.0, 0.0, 0.0],
	["quay and ship", 58.0, 1.62, 40.0, -0.9, 0.02],
	["crane", 24.0, 1.62, 38.0, 0.0, 0.32],
	["from above", -30.0, 26.0, 52.0, -0.55, -0.42],
	["map", 0.0, 96.0, 0.0, 0.0, -PI / 2],
]

var world: World
var picture: Picture
var grade: Grade
var cam: Camera3D
var label: Label
var yaw := 0.0
var pitch := 0.0
var view := 0
var map_mode := false
var time := 0.0
var dragging := false
var _stat_t := 0.0
var _frames := 0
var _acc := 0.0
var _fps := 0.0

func _ready() -> void:
	var args := _args()
	seed(20261217)   # (the game's textures and skyline windows take Godot's own random numbers: the same picture on every run here)
	# as main.gd: Forward+ on a computer, the compatibility renderer on the web and phones (Gfx draws a little differently there)
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	World.shadow_map_size = 2048   # (the browser game's computer setting; 1024 on phones)
	world = World.new(); add_child(world)
	picture = Picture.new(); add_child(picture); world.picture = picture
	picture.set_msaa(Viewport.MSAA_4X)
	get_viewport().disable_3d = true
	grade = Grade.new(); add_child(grade); grade.attach(picture.scene_vp); world.grade = grade
	cam = Camera3D.new(); cam.near = 0.05; cam.far = 460.0; cam.fov = BASE_FOV; cam.rotation_order = EULER_ORDER_YXZ; add_child(cam); cam.make_current()
	picture.follow = cam
	cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false)   # those quads are for their own cameras only
	world.use_ao = true
	world.on_level = _on_level
	world.gfx_apply(int(args.get("level", World.TOP)))
	world.build_stage(1)
	_make_label()
	get_viewport().size_changed.connect(_on_resize); _on_resize()
	set_view(clampi(int(args.get("view", 1)) - 1, 0, VIEWS.size() - 1))
	print("stage 1: %d boxes (wood %d, metal %d, concrete %d), %d lamps, %d crates; renderer %s, level %d %s" % [Phys.colliders.size(),
		_kind("wood"), _kind("metal"), _kind("concrete"), world.lamps.size(), world.crates.size(), RenderingServer.get_current_rendering_method(),
		world.gfx_level, World.GFX_LEVELS[world.gfx_level].name])
	if args.has("shots"): _shots(str(args["shots"]))

## "--key value" pairs and "--flag" after the "--" on the command line
func _args() -> Dictionary:
	var out := {}; var a := OS.get_cmdline_user_args(); var i := 0
	while i < a.size():
		if a[i].begins_with("--"):
			var k := a[i].substr(2)
			if i + 1 < a.size() and not a[i + 1].begins_with("--"): out[k] = a[i + 1]; i += 1
			else: out[k] = true
		i += 1
	return out

func _kind(k: String) -> int:
	var n := 0
	for b in Phys.colliders:
		if b.kind == k: n += 1
	return n

## what a quality level asks of the picture (main.gd's _on_level on a computer): its pixel ratio and the finishing pass
func _on_level(L: Dictionary) -> void:
	picture.share = float(L.pr)   # (the computer's game draws its top levels finer than the window: Picture keeps it within 3840 wide)
	picture.set_msaa(Viewport.MSAA_4X)
	grade.level_post = L.post; grade.visible = grade.allowed and grade.level_post

## a narrow window keeps the same width of view by opening the lens (up to 86 degrees), as main.gd
func _on_resize() -> void:
	var s := get_viewport().get_visible_rect().size; var aspect := s.x / maxf(1.0, s.y)
	cam.fov = BASE_FOV if aspect >= 1.25 else clampf(rad_to_deg(2.0 * atan(tan(deg_to_rad(33.0)) / aspect)), BASE_FOV, 86.0)

func set_view(i: int) -> void:
	view = i; var v: Array = VIEWS[i]
	var was := map_mode; map_mode = v[0] == "map"
	if map_mode != was:   # the map clears the fog away (from 96 m up it would be all fog) and leaves the occlusion out
		var S := world.style; var fogc := Vector3(S.fog[0], S.fog[1], S.fog[2])
		world._set_fog(fogc, 0.00001 if map_mode else float(S.density))
		world.set_ao(world.use_ao and not map_mode)
	cam.position = Vector3(v[1], v[2], v[3]); yaw = v[4]; pitch = v[5]; cam.rotation = Vector3(pitch, yaw, 0)
	world._lamp_t = 0.0

func _make_label() -> void:
	var layer := CanvasLayer.new(); layer.layer = 1; add_child(layer)
	var mono: FontFile = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); mono.fallbacks = [load("res://fonts/blackhansans_BlackHanSans-Regular.ttf")]
	label = Label.new(); label.position = Vector2(12, 10); label.add_theme_font_override("font", mono); label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color(0.93, 0.9, 0.82)); label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8)); layer.add_child(label)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]: dragging = mb.pressed
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			cam.position += -cam.global_transform.basis.z * (2.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -2.0)
	elif e is InputEventMouseMotion and dragging:
		var mm := e as InputEventMouseMotion
		yaw -= mm.relative.x * 0.0042; pitch = clampf(pitch - mm.relative.y * 0.0042, -PI / 2, 1.5)
	elif e is InputEventKey and e.pressed and not e.echo:
		var k := (e as InputEventKey).physical_keycode
		if k >= KEY_1 and k <= KEY_6: set_view(k - KEY_1)
		elif k == KEY_G:
			world.gfx_apply((world.gfx_level + 1) % World.GFX_LEVELS.size()); world.set_ao(world.use_ao and not map_mode)
		elif k == KEY_H: label.visible = not label.visible

func _process(dt: float) -> void:
	time += dt
	var f := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): f.z -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): f.z += 1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): f.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): f.x += 1
	if Input.is_physical_key_pressed(KEY_E) or Input.is_physical_key_pressed(KEY_SPACE): f.y += 1
	if Input.is_physical_key_pressed(KEY_Q) or Input.is_physical_key_pressed(KEY_C): f.y -= 1
	var sp := (3.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0) * (30.0 if map_mode else 7.0) * dt
	var s := sin(yaw); var c := cos(yaw)
	cam.position.x = clampf(cam.position.x + (f.x * c + f.z * s) * sp, -300, 300)
	cam.position.z = clampf(cam.position.z + (-f.x * s + f.z * c) * sp, -300, 300)
	cam.position.y = clampf(cam.position.y + f.y * sp, 0.3, 200)
	cam.rotation = Vector3(pitch, yaw, 0)
	# the world's own frame: the moon's shadow box and the six lamp lights go with the camera, as they go with the player
	world.update_world(dt, time, cam.position.x, cam.position.z)
	_frames += 1; _acc += dt; _stat_t -= dt
	if _stat_t <= 0.0 and label:
		_stat_t = 0.25; _fps = _frames / maxf(_acc, 0.001); _frames = 0; _acc = 0.0
		var L: Dictionary = World.GFX_LEVELS[world.gfx_level]; var p := cam.position
		label.text = "Yarr! 07 - stage 1, the yard   [1-6] view: %d %s   [G] quality: %s (%d)\n" % [view + 1, VIEWS[view][0], L.name, world.gfx_level] \
			+ "post %s  ao %s  shadow %d  picture %s  %s\n" % ["on" if grade.visible else "off", "on" if world.ao_layer.visible else "off", world.moon_shadow.size.x,
				str(picture.render_size()), RenderingServer.get_current_rendering_method()] \
			+ "%.0f fps  %d draw calls  x %.1f y %.1f z %.1f  heading %.0f°\n" % [_fps, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				p.x, p.y, p.z, fposmod(-rad_to_deg(yaw), 360.0)] \
			+ "WASD move · E/Q up/down · Shift fast · drag to look · wheel forward · H hide"

## every view saved as a PNG of the window (what the md's pictures came from), then quit
func _shots(dir: String) -> void:
	label.visible = false
	DirAccess.make_dir_recursive_absolute(dir)
	for i in VIEWS.size():
		set_view(i)
		for f in 30: await get_tree().process_frame
		if i == 0: print("picture %s, finishing pass %s, occlusion %s, moon shadow %d" % [picture.render_size(), grade.visible, world.ao_layer.visible, world.moon_shadow.size.x])
		var img := get_viewport().get_texture().get_image()
		var path := dir.path_join("%d_%s.png" % [i + 1, str(VIEWS[i][0]).replace(" ", "_")])
		img.save_png(path); print("saved ", path, " ", img.get_size())
	get_tree().quit(0)
````

### scripts/phys.gd

````gdscript
extends Node
## (standalone) the part of the game's Phys (scripts/phys.gd, autoload "Phys") that building stage 1 uses: the list of
## collision boxes, adding one, and "is this spot taken" (the layout asks it before placing lamps, single containers,
## barriers, crates and lane paint, so the boxes must be added in the game's order for the same layout). The game's version
## also keeps a spatial grid, rays, movement and the enemies' flow-field navigation; none of that changes what is drawn.

class Box:
	var minx: float; var miny: float; var minz: float
	var maxx: float; var maxy: float; var maxz: float
	var kind: String = "concrete"
	var ref = null

var colliders: Array[Box] = []

func clear() -> void:
	colliders.clear()

func add_collider(minx: float, miny: float, minz: float, maxx: float, maxy: float, maxz: float, kind := "concrete", ref = null) -> Box:
	var b := Box.new()
	b.minx = minx; b.miny = miny; b.minz = minz; b.maxx = maxx; b.maxy = maxy; b.maxz = maxz; b.kind = kind; b.ref = ref
	colliders.push_back(b)
	return b

func occupied(minx: float, minz: float, maxx: float, maxz: float, m: float) -> bool:
	for b in colliders:
		if maxx + m > b.minx and minx - m < b.maxx and maxz + m > b.minz and minz - m < b.maxz: return true
	return false
````

### scripts/world.gd

````gdscript
class_name World
extends Node3D
## Yarr! 07, stage 1 alone: the yard (the docks at night) from the game's godot/scripts/world.gd, cut down to what stage 1
## draws. The lines are the game's own, in the game's order; "(standalone)" marks where something was left out or stood in
## for: the other stages, enemies and the gun in hand, the quality ladder's governor and settings, the game's physics and
## navigation (scripts/phys.gd here keeps only the boxes the layout looks at). Ported from src/04a_world.js and
## src/04c_stage.js: the same seeded random numbers in the same order, so every container, crate and lamp stands where it
## does in the browser game.

const CONT_COLORS := ["8c3a2b", "2c4f7c", "356b45", "c4682a", "7b8288", "2f7a7a", "6a2a35", "b8ab8a"]
const OWNERS := ["YRD", "KJT", "HWS", "SLV", "PRC", "DGN", "TRV", "BNK"]
const STAGE_STYLE := {
	# (standalone) stage 1 only; the game has one entry for each stage
	1: {"fog": [0.026, 0.033, 0.052], "density": 0.016, "zenith": [0.006, 0.008, 0.017], "glow": [0.06, 0.036, 0.022], "hemi": ["5d6f96", "2b2420", 0.62],
		"moon": ["a8bcff", 0.42], "lamp": ["ffa548", 1.8], "seed": 7, "crates": 40, "singles": 12, "empty": 0.1},
}

## the browser game's seeded generator (mulberry32), bit for bit
class Rng:
	var s: int
	func _init(seed_: int) -> void: s = seed_ & 0xFFFFFFFF
	func next() -> float:
		s = (s + 0x6D2B79F5) & 0xFFFFFFFF
		var t := ((s ^ (s >> 15)) * (1 | s)) & 0xFFFFFFFF
		t = ((t + (((t ^ (t >> 7)) * (61 | t)) & 0xFFFFFFFF)) & 0xFFFFFFFF) ^ t
		return float((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0
	func rng(a: float, b: float) -> float: return a + next() * (b - a)

var style: Dictionary = STAGE_STYLE[1]
var group: Node3D = null
var crates: Array = []      # {idx, hp, x, z, y, dead, b}
var crate_mm: MultiMesh = null
var crate_mmi: MultiMeshInstance3D = null; var crate_xf: Array = []   # the crates' node and where each one stands
var lamps: Array = []       # {x, y, z}
var blink: Array = []
var lights: Array[OmniLight3D] = []
var moon: DirectionalLight3D
var env: Environment
var sky_mat: ShaderMaterial
var fog_mat: ShaderMaterial
var grade: Grade = null   # the computer's finishing pass, tuned per stage
var picture: Picture = null   # the 3D picture of its own (main makes it)
var moon_shadow: MoonShadow          # the moon's shadow picture (see MoonShadow)
var shadow_mat: ShaderMaterial       # and the layer that lays it over the frame
var shadow_layer: MeshInstance3D
var ao: AoView                       # the computer's ambient occlusion (see AoView), and its layer
var ao_mat: ShaderMaterial
var ao_layer: MeshInstance3D
var use_ao := true                   # phones go without, as the browser game's
static var shadow_map_size := 2048   # as the browser game's computer setting; phones use 1024 there and here
var fog_layer: MeshInstance3D
var hemi_up: DirectionalLight3D
var hemi_dn: DirectionalLight3D
var _shadow_off: Array = [-30, 50, -20]
var lamp_scale := 1.0   # 0 puts the lamp lights out (pictures that compare light by light)
var _fresh: Array = []   # drawn things added since the last frame, to be given three.js's material rules (Gfx.three_like)
const LAMP_K := 2.944        # Godot energy per unit of three.js intensity, with this range and falloff
const LAMP_RANGE := 26.75
const LAMP_ATTEN := 0.82
var start := {"x": 0.0, "z": 6.0, "yaw": 0.0}
var _lamp_t := 0.0
var built := 0        # the stage last built (build_stage)
var hooks: Array = []   # the gantry cranes' trolleys' undersides, where their ropes hang from (the 초기화면's crane: title_hook)
var _backdrop_blink: Array = []
var _tex := {}

func _ready() -> void:
	# the picture as three.js r128 drew it (see Gfx): tone mapped inside each material, fog laid over the finished colours
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color("0b0f1a")   # the browser game's clear colour: only past the far plane
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = Gfx.TONE_WHITE; env.tonemap_exposure = Gfx.exposure(1.15)
	# Godot's own fog, for see-through things only: the browser game's FogExp2 is 1 - exp(-(d z)^2), which smoothstep(0, sqrt(3)/d)
	# follows within 0.05
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 0.0; env.fog_depth_curve = 1.0; env.fog_density = 1.0; env.fog_sky_affect = 0.0
	env.glow_enabled = false   # glow moves tone mapping into a pass after the fog layer has blended; the browser game's bloom is Grade's
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	# the sky dome: a sphere 380 m round the middle of the map, as the browser game's, drawn after the fog layer (it takes none)
	sky_mat = ShaderMaterial.new(); sky_mat.shader = Gfx.sky_shader(); sky_mat.render_priority = Gfx.PRIO_SKY
	var sm := SphereMesh.new(); sm.radius = 380.0; sm.height = 760.0; sm.radial_segments = 32; sm.rings = 16
	var dome := MeshInstance3D.new(); dome.name = "Sky"; dome.mesh = sm; dome.material_override = sky_mat; dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dome.custom_aabb = AABB(Vector3(-400, -400, -400), Vector3(800, 800, 800)); add_child(dome)
	# the fog layer over everything solid
	fog_mat = ShaderMaterial.new(); fog_mat.shader = Gfx.fog_shader(); fog_mat.render_priority = Gfx.PRIO_FOG
	var fq := QuadMesh.new(); fq.size = Vector2(2, 2)
	fog_layer = MeshInstance3D.new(); fog_layer.name = "FogLayer"; fog_layer.mesh = fq; fog_layer.material_override = fog_mat
	fog_layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fog_layer.extra_cull_margin = 16384.0; add_child(fog_layer)
	# three.js's hemisphere light, sky colour from above and ground colour from below, mixed by the surface's slope:
	# the middle of the two as ambient light, and half their difference as a light straight down and a negative one straight up
	hemi_up = DirectionalLight3D.new(); hemi_up.rotation = Vector3(-PI / 2, 0, 0); hemi_up.light_specular = 0.0; hemi_up.shadow_enabled = false; add_child(hemi_up)
	hemi_dn = DirectionalLight3D.new(); hemi_dn.rotation = Vector3(PI / 2, 0, 0); hemi_dn.light_specular = 0.0; hemi_dn.shadow_enabled = false; hemi_dn.light_negative = true; add_child(hemi_dn)
	# the moon lights in the main pass; its shadow comes from MoonShadow (only stage 5, this port's own room, keeps Godot's)
	moon = DirectionalLight3D.new(); moon.shadow_enabled = false; moon.light_specular = 1.0; moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = 80.0; moon.shadow_bias = 0.06; moon.shadow_normal_bias = 1.5; add_child(moon)
	moon_shadow = MoonShadow.new(); add_child(moon_shadow); moon_shadow.setup(shadow_map_size)
	shadow_mat = ShaderMaterial.new(); var ssh := Shader.new(); ssh.code = MoonShadow.LAYER_SHADER % [Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL]; shadow_mat.shader = ssh; shadow_mat.render_priority = Gfx.PRIO_SHADOW
	shadow_mat.set_shader_parameter("shadow_map", moon_shadow.get_texture()); shadow_mat.set_shader_parameter("map_size", float(shadow_map_size)); shadow_mat.set_shader_parameter("flip", 1.0)
	shadow_mat.set_shader_parameter("lamp_range", LAMP_RANGE); shadow_mat.set_shader_parameter("lamp_atten", LAMP_ATTEN)
	var sq := QuadMesh.new(); sq.size = Vector2(2, 2)
	shadow_layer = MeshInstance3D.new(); shadow_layer.name = "ShadowLayer"; shadow_layer.mesh = sq; shadow_layer.material_override = shadow_mat
	shadow_layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; shadow_layer.extra_cull_margin = 16384.0; add_child(shadow_layer)
	ao = AoView.new(); add_child(ao); ao.setup(); ao.make_blur(self)
	ao_mat = ShaderMaterial.new(); var ash := Shader.new(); ash.code = AoView.APPLY_SHADER % [Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL]; ao_mat.shader = ash; ao_mat.render_priority = Gfx.PRIO_AO
	ao_mat.set_shader_parameter("ao_tex", ao.blur_v.get_texture())
	var aq := QuadMesh.new(); aq.size = Vector2(2, 2)
	ao_layer = MeshInstance3D.new(); ao_layer.name = "AoLayer"; ao_layer.mesh = aq; ao_layer.material_override = ao_mat
	ao_layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ao_layer.extra_cull_margin = 16384.0; add_child(ao_layer)
	# the full-screen layers and the sky are for the main camera only (the shadow and occlusion cameras would run them too)
	for n: VisualInstance3D in [shadow_layer, fog_layer, ao_layer, dome]: n.layers = 1 << (Gfx.MAIN_ONLY - 1)
	# the lamps: three.js point lights reaching 30 m with (1 - d/30)^2; Godot's falloff fitted to it from 6 to 30 m (within 0.035, 0.012 past 8 m)
	for i in 6:
		var l := OmniLight3D.new(); l.omni_range = LAMP_RANGE; l.omni_attenuation = LAMP_ATTEN; l.light_energy = 0.0; l.shadow_enabled = false; l.light_specular = 0.5; add_child(l); lights.push_back(l)   # (gloss 0.5 is the physical amount for a point light, doubled inside; 1.0 for the moon)
	get_tree().node_added.connect(_on_node_added)
	_tex.asphalt = Gfx.asphalt_tex(); _tex.concrete = Gfx.concrete_tex(); _tex.crate = Gfx.crate_tex()
	_tex.pool = Gfx.glow_tex(Color(1, 0.784, 0.549, 0.5), Color(1, 0.627, 0.314, 0.16))
	_build_backdrop()

func _process(_dt: float) -> void:
	if ao_layer.visible:
		var c := get_viewport().get_camera_3d()
		if c: ao.follow(c, picture.render_size() if picture else Vector2i(Vector2(get_viewport().size) * get_viewport().scaling_3d_scale))   # (half the picture's own size, as there)
	if not shadow_layer.visible: return
	shadow_mat.set_shader_parameter("shadow_clip", moon_shadow.world_to_clip())
	var lp := PackedVector4Array()
	for l: OmniLight3D in lights: lp.push_back(Vector4(l.position.x, l.position.y, l.position.z, l.light_energy if l.visible else 0.0))
	while lp.size() < 6: lp.push_back(Vector4.ZERO)   # the shader's six, always all sent: none left over from a stage with more lamps
	shadow_mat.set_shader_parameter("lamp_pos", lp)

## the browser game's quality ladder on a computer (src/03b_gfx.js Gfx), in the game's eight steps: each sets the picture's
## pixel ratio (main.gd: its share of the window), whether the finishing pass (bloom, grading) runs, the moon's shadow
## picture, the occlusion and how finely Forward+ filters the moon's own shadow. (standalone: no 자동 ladder, no settings)
const GFX_LEVELS := [
	{"name": "낮음", "pr": 0.85, "post": false, "shadow": 1024, "esh": 0.0, "ao": false, "filter": 0},
	{"name": "보통", "pr": 1.0, "post": false, "shadow": 2048, "esh": 28.0, "ao": false, "filter": 0},
	{"name": "높음", "pr": 1.0, "post": true, "shadow": 2048, "esh": 28.0, "ao": false, "filter": 1},
	{"name": "높음 +1", "pr": 1.0, "post": true, "shadow": 2048, "esh": 45.0, "ao": false, "filter": 1},
	{"name": "높음 +2", "pr": 1.0, "post": true, "shadow": 4096, "esh": 45.0, "ao": false, "filter": 2},
	{"name": "높음 +3", "pr": 1.0, "post": true, "shadow": 4096, "esh": 45.0, "ao": true, "filter": 2},
	{"name": "매우 높음", "pr": 1.5, "post": true, "shadow": 4096, "esh": 45.0, "ao": true, "filter": 2},
	{"name": "최고", "pr": 2.0, "post": true, "shadow": 4096, "esh": 45.0, "ao": true, "filter": 3},
]
const TOP := 7   # (the ladder's last step)
var gfx_level := TOP
var on_level: Callable = Callable()   # main: what a level asks of the picture itself (pixel ratio, finishing pass)
var filter_q := -1
## (standalone) the game's gfx_apply without the settings, the save and the ladder's bookkeeping
func gfx_apply(l: int) -> void:
	gfx_level = clampi(l, 0, TOP); var L: Dictionary = GFX_LEVELS[gfx_level]
	set_shadow_size(int(L.shadow)); use_ao = L.ao; set_ao(use_ao)
	if int(L.filter) != filter_q:
		filter_q = int(L.filter)
		if Gfx.fplus:   # (Forward+: the moon's own shadow, filtered more finely up the ladder)
			var q: int = [RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH, RenderingServer.SHADOW_QUALITY_SOFT_ULTRA][filter_q]
			RenderingServer.directional_soft_shadow_filter_set_quality(q)
	if on_level.is_valid(): on_level.call(L)

## the moon's shadow picture at this many texels a side (the browser game's shadowSize)
func set_shadow_size(n: int) -> void:
	if Gfx.fplus: RenderingServer.directional_shadow_atlas_set_size(n, true)   # (Forward+: the moon's own shadow map)
	if moon_shadow.size.x == n: return
	moon_shadow.size = Vector2i(n, n); shadow_mat.set_shader_parameter("map_size", float(n))

## the computer's ambient occlusion on or off (phones, stage 5's own room, or a frame rate that cannot carry it)
func set_ao(on: bool) -> void:
	ao_layer.visible = on; ao.blur_on(on)

func _on_node_added(n: Node) -> void:
	if n is GeometryInstance3D:
		if not RenderingServer.frame_pre_draw.is_connected(_flush_fresh): RenderingServer.frame_pre_draw.connect(_flush_fresh, CONNECT_ONE_SHOT)
		_fresh.push_back(n)
## right before each frame is drawn, everything added since gets three.js's material rules (its materials are set by then)
func _flush_fresh() -> void:
	for n in _fresh:   # (standalone: the game also marks enemies and loot as shadow casters here, and the gun in hand)
		if is_instance_valid(n): Gfx.three_like(n)
	_fresh.clear()

static func lin(c) -> Color:  # a colour as three.js r128 used it (linear numbers), for Godot's sRGB colour properties
	return (c if c is Color else Color(c)).linear_to_srgb()
static func rgb(a: Array) -> Color:
	return Color(a[0], a[1], a[2])

# ---- sky, skyline, the ship at the quay: built once ----
var _port: Array[Node3D] = []   # the harbour backdrop: skyline, its windows, water, the ship (only at the docks)
var moon_spr: MeshInstance3D

static func is_yard(n: int) -> bool: return n == 1 or n == 5 or n == 6

func _build_backdrop() -> void:
	var night := Node3D.new(); night.name = "Night"; add_child(night)
	# the skyline, its lit windows, the stars and the moon take no fog in the browser game: drawn after the fog layer
	var sil_a := Gfx.backdrop(Gfx.unlit(lin(Color(0.007, 0.009, 0.017)), false)); var sil_b := Gfx.backdrop(Gfx.unlit(lin(Color(0.011, 0.014, 0.026)), false))
	var st_a := SurfaceTool.new(); st_a.begin(Mesh.PRIMITIVE_TRIANGLES); var st_b := SurfaceTool.new(); st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var win := PackedVector3Array()
	for i in 52:
		var a := (i / 52.0) * TAU; var r := randf_range(200, 235); var h := randf_range(10, 50); var w := randf_range(10, 24)
		if cos(a) > 0.55: continue  # the sea side stays open
		var pos := Vector3(cos(a) * r, h / 2 - 2, sin(a) * r)
		var bm := BoxMesh.new(); bm.size = Vector3(w, h, randf_range(10, 20))
		var xf := Transform3D(Basis.IDENTITY, pos).looking_at(Vector3(0, h / 2, 0), Vector3.UP)
		(st_b if i % 3 else st_a).append_from(bm, 0, xf)
		for k in int(h / 4):
			if randf() < 0.3: win.push_back(Vector3(pos.x + randf_range(-w / 2, w / 2) * 0.8, randf_range(1, h - 2), pos.z + randf_range(-3, 3)))
	for pair in [[st_a, sil_a], [st_b, sil_b]]:
		var mi := MeshInstance3D.new(); mi.mesh = pair[0].commit(); mi.material_override = pair[1]; night.add_child(mi); _port.push_back(mi)
	var wins := Gfx.points(win, lin("ffc27a"), 2.0); night.add_child(wins); _port.push_back(wins)
	var stars := PackedVector3Array()
	for i in 600:
		var a := randf() * TAU; var e := randf_range(0.12, 1.4)
		stars.push_back(Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e)) * 300.0)
	night.add_child(Gfx.points(stars, lin("8090b8"), 1.3, 0.7))
	var mq := QuadMesh.new(); mq.size = Vector2(62, 62)
	var mm := StandardMaterial3D.new(); mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.albedo_texture = Gfx.moon_tex(); mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mm.disable_fog = true; mm.no_depth_test = false
	var ms := MeshInstance3D.new(); ms.mesh = mq; ms.material_override = Gfx.see_through(mm); ms.position = Vector3(-130, 160, -160); night.add_child(ms); moon_spr = ms
	# water and a container ship moored beyond the quay (east side)
	var wp := PlaneMesh.new(); wp.size = Vector2(260, 420)
	var water := MeshInstance3D.new(); water.mesh = wp; water.material_override = Gfx.std(lin("0a1626"), 0.25, 0.2); water.position = Vector3(197, -2.4, 0); night.add_child(water); _port.push_back(water)
	var hull := MeshInstance3D.new(); hull.mesh = Gfx.merge_boxes([[32, 15, 230, 0, 5, 0], [26, 4, 20, 0, 4, 118], [24, 26, 18, 0, 25, 88], [18, 8, 12, 0, 42, 88]])
	hull.material_override = Gfx.std(lin("2a1f22"), 0.8, 0.3); hull.position = Vector3(96, 0, 0); night.add_child(hull); _port.push_back(hull)
	var xf := []; var cols := []
	var z := -100.0
	while z < 75 and xf.size() < 360:
		var x := -13.0
		while x <= 13 and xf.size() < 360:
			for k in 2 + randi() % 4:
				if xf.size() >= 360: break
				xf.push_back(Transform3D(Basis.IDENTITY, Vector3(96 + x, 13.8 + k * 2.6, z)))
				var c := Color(CONT_COLORS[randi() % 8]); cols.push_back(lin(Color(c.r * 0.7, c.g * 0.7, c.b * 0.7)))   # (an instance colour is read as a screen colour)
			x += 2.5
		z += 12.6
	var bm2 := BoxMesh.new(); bm2.size = Vector3(2.44, 2.59, 12.19)
	var deck := Gfx.multimesh(bm2, xf, cols); var dm := Gfx.std(lin("5a3a34"), 0.7); dm.vertex_color_use_as_albedo = true; dm.vertex_color_is_srgb = true; deck.material_override = dm; night.add_child(deck); _port.push_back(deck)
	var bw := PackedVector3Array()
	for i in 80: bw.push_back(Vector3(96 + randf_range(-12, 12), randf_range(14, 36), 79 - randf_range(0, 0.5)))
	var bwp := Gfx.points(bw, lin("fff0c8"), 2.2, 1.0, true); night.add_child(bwp); _port.push_back(bwp)   # the ship's windows do take fog
	var mast := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.7; sm.height = 1.4; sm.radial_segments = 8; sm.rings = 6
	mast.mesh = sm; mast.material_override = Gfx.backdrop(Gfx.unlit(lin("ff3a3a"), false)); mast.position = Vector3(96, 47, 88); night.add_child(mast); _backdrop_blink.push_back(mast); _port.push_back(mast)

func dispose() -> void:
	if group: group.queue_free(); group = null
	Phys.clear(); crates.clear(); lamps.clear(); blink = _backdrop_blink.duplicate(); crate_mm = null; crate_mmi = null; crate_xf = []

## the stage's fog, its colour as shown (`fogc`) and its density: the fog layer over everything solid, Godot's own for what is
## see-through, and the globals Forward+'s see-through layers read
func _set_fog(fogc: Vector3, density: float) -> void:
	var e: float = style.get("exposure", 1.15); var fog_scene := Gfx.scene_for(fogc, e)   # (three.js mixed the fog colour into the finished picture; this scene colour tone maps to it)
	fog_mat.set_shader_parameter("col", Gfx.albedo_of(fog_scene)); fog_mat.set_shader_parameter("density", density)
	fog_mat.set_shader_parameter("disp", fogc); fog_mat.set_shader_parameter("exposure", Gfx.exposure(e))   # (Forward+: mixed as shown)
	env.fog_light_color = Color(fog_scene.x, fog_scene.y, fog_scene.z).linear_to_srgb(); env.fog_depth_end = sqrt(3.0) / density
	Gfx.set_view_globals(Gfx.exposure(e), Gfx.TONE_WHITE, density, fogc, fog_scene, env.fog_depth_end)   # (Forward+'s see-through layers)

func build_stage(stage: int) -> void:
	dispose(); built = stage; hooks.clear()
	var S: Dictionary = STAGE_STYLE[stage]; style = S
	if grade: grade.tune(S)
	var R := Rng.new(S.seed)
	var G := Node3D.new(); G.name = "Stage"; add_child(G); group = G
	# light and air, as the browser game sets them for the stage
	var e: float = S.get("exposure", 1.15); var fogc := Vector3(S.fog[0], S.fog[1], S.fog[2])
	env.tonemap_exposure = Gfx.exposure(e); env.tonemap_white = Gfx.TONE_WHITE
	sky_mat.set_shader_parameter("horizon", fogc)
	sky_mat.set_shader_parameter("zenith", Vector3(S.zenith[0], S.zenith[1], S.zenith[2]))
	sky_mat.set_shader_parameter("glow", Vector3(S.glow[0], S.glow[1], S.glow[2]))
	_set_fog(fogc, float(S.density))
	var hs := Color(S.hemi[0]); var hg := Color(S.hemi[1]); var hi: float = S.hemi[2]
	moon.directional_shadow_max_distance = float(S.get("shadowFar", 80.0))
	env.ambient_light_color = lin(Color((hs.r + hg.r) / 2, (hs.g + hg.g) / 2, (hs.b + hg.b) / 2)); env.ambient_light_energy = hi
	var half := lin(Color((hs.r - hg.r) / 2, (hs.g - hg.g) / 2, (hs.b - hg.b) / 2))
	hemi_up.light_color = half; hemi_dn.light_color = half; hemi_up.light_energy = hi; hemi_dn.light_energy = hi
	moon.light_color = lin(S.moon[0]); moon.light_energy = S.moon[1]
	var off: Array = S.get("sunOff", [-30, 50, -20])
	moon.look_at_from_position(Vector3(off[0], off[1], off[2]), Vector3.ZERO, Vector3.UP)
	# the shadow layer works the light out as the browser game does: colour numbers as linear, times the intensity
	var mc := Color(S.moon[0]); shadow_mat.set_shader_parameter("moon_col", Vector3(mc.r, mc.g, mc.b) * float(S.moon[1]))
	shadow_mat.set_shader_parameter("moon_dir", Vector3(off[0], off[1], off[2]).normalized())
	shadow_mat.set_shader_parameter("hemi_sky", Vector3(hs.r, hs.g, hs.b) * hi); shadow_mat.set_shader_parameter("hemi_ground", Vector3(hg.r, hg.g, hg.b) * hi)
	var lamp_c := Color(S.lamp[0]); shadow_mat.set_shader_parameter("lamp_col", Vector3(lamp_c.r, lamp_c.g, lamp_c.b)); shadow_mat.set_shader_parameter("exposure", Gfx.exposure(e))
	_shadow_off = off; moon_shadow.place(start.x, start.z, off)
	if Gfx.fplus:   # Forward+ lights a shadowed moon in the main pass, as three.js does: its own shadow, cast only by what casts there
		moon.shadow_enabled = true; moon.shadow_caster_mask = 1 << (MoonShadow.CASTER - 1); shadow_layer.visible = false; moon_shadow.render_target_update_mode = SubViewport.UPDATE_DISABLED
	else: moon.shadow_enabled = false; shadow_layer.visible = true; moon_shadow.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	ao_mat.set_shader_parameter("strength", ao.tune(S)); ao_mat.set_shader_parameter("exposure", Gfx.exposure(e)); set_ao(use_ao)
	for l in lights: l.light_color = lin(S.lamp[0]); l.light_energy = 0.0; l.set_meta("on", false)
	_lamp_t = 0.0
	(get_node("Night") as Node3D).visible = not S.get("day", false) and not S.get("indoor", false)
	# the harbour skyline and ship only belong to the docks; the village gets the stars and a bigger moon
	for p in _port: p.visible = is_yard(stage)
	(moon_spr.mesh as QuadMesh).size = Vector2.ONE * (92.0 if stage == 2 else 62.0)   # (a billboard keeps no node scale)
	if not is_yard(stage): blink.clear()
	# (standalone) the game builds its other stages here; stage 1 goes on to the docks below

	var gm := PlaneMesh.new(); gm.size = Vector2(240, 240)
	var gmat := Gfx.std(Color.WHITE, 0.93, 0.0, _tex.asphalt); gmat.uv1_scale = Vector3(22, 22, 1)
	var ground := MeshInstance3D.new(); ground.mesh = gm; ground.material_override = gmat; G.add_child(ground)

	# perimeter: concrete walls on three sides, the quay edge to the east
	var E := 67.0
	var wall_mat := Gfx.std(Color.WHITE, 0.95, 0.0, _tex.concrete); wall_mat.uv1_scale = Vector3(34, 1, 1)
	for w: Array in [[0.0, -E - 0.6, 2 * E + 2, 1.2], [0.0, E + 0.6, 2 * E + 2, 1.2], [-E - 0.6, 0.0, 1.2, 2 * E + 2]]:
		var wx: float = w[0]; var wz: float = w[1]; var wsx: float = w[2]; var wsz: float = w[3]
		var m := MeshInstance3D.new(); m.mesh = Gfx.box(Vector3(wsx, 4.2, wsz)); m.material_override = wall_mat; m.position = Vector3(wx, 2.1, wz); G.add_child(m)
		Phys.add_collider(wx - wsx / 2, 0, wz - wsz / 2, wx + wsx / 2, 10, wz + wsz / 2, "concrete")
	var curb := MeshInstance3D.new(); curb.mesh = Gfx.box(Vector3(1, 0.45, 2 * E + 2)); curb.material_override = Gfx.std(lin("c9c6bd"), 0.95, 0.0, _tex.concrete); curb.position = Vector3(E + 0.2, 0.22, 0); G.add_child(curb)
	Phys.add_collider(E - 0.3, 0, -E - 1, E + 1.5, 10, E + 1, "concrete")
	var bol := CylinderMesh.new(); bol.top_radius = 0.22; bol.bottom_radius = 0.28; bol.height = 0.7; bol.radial_segments = 10
	var bx := []
	for i in 12: bx.push_back(Transform3D(Basis.IDENTITY, Vector3(E - 0.1, 0.8, -60 + i * 11)))
	var bolm := Gfx.multimesh(bol, bx); bolm.material_override = Gfx.std(lin("23262b"), 0.6, 0.5); G.add_child(bolm)

	# blocks of container stacks with lanes between them
	var place := []
	var stack := func(x: float, z: float, long: bool, axis: String, h: int) -> void:
		var L := 12.19 if long else 6.06
		var hx := L / 2 if axis == "x" else 1.22; var hz := 1.22 if axis == "x" else L / 2
		if h == 0:
			var q := R.next(); h = 1 if q < 0.28 else (2 if q < 0.74 else 3)
		for lv in h: place.push_back({"x": x, "z": z, "long": long, "lv": lv, "ci": int(floor(R.next() * 8)), "axis": axis})
		Phys.add_collider(x - hx, 0, z - hz, x + hx, h * 2.59, z + hz, "metal")
	for bx_: float in [-48.0, -24.0, 0.0, 24.0, 48.0]:
		for bz: float in [-44.0, -22.0, 0.0, 22.0, 44.0]:
			if (bx_ == 0.0 and bz == 0.0) or R.next() < S.empty: continue
			for k in 4:
				var z := bz - 3.66 + k * 2.44; var p := R.next()
				if p < 0.12: continue
				if p < 0.34:
					if R.next() > 0.15: stack.call(bx_ - 3.05, z, false, "x", 0)
					if R.next() > 0.15: stack.call(bx_ + 3.05, z, false, "x", 0)
				else: stack.call(bx_, z, true, "x", 0)

	# rubber-tyred gantry cranes straddling some blocks
	var crane_mat := Gfx.std(lin("c9a227"), 0.6, 0.3); var blink_mat := Gfx.backdrop(Gfx.unlit(lin("ff3a3a"), false))
	for c: Array in ([[-24.0, -22.0], [24.0, 22.0], [-48.0, 22.0], [48.0, -22.0]] if stage == 1 else [[24.0, 22.0], [-24.0, -22.0], [48.0, 22.0]]):
		var cx: float = c[0]; var cz: float = c[1]; var parts := []
		for sx: int in [-1, 1]:
			for sz: int in [-1, 1]:
				parts.push_back([0.9, 21, 0.9, sx * 8.5, 10.5, sz * 6.6])
				Phys.add_collider(cx + sx * 8.5 - 0.45, 0, cz + sz * 6.6 - 0.45, cx + sx * 8.5 + 0.45, 21, cz + sz * 6.6 + 0.45, "metal")
		parts.append_array([[18.8, 1.3, 1.3, 0, 21, -6.6], [18.8, 1.3, 1.3, 0, 21, 6.6], [1.3, 1.3, 14.5, -8.5, 21, 0], [1.3, 1.3, 14.5, 8.5, 21, 0]])
		var tx := R.rng(-5, 5)   # (where the trolley is along the beam: drawn from the stage's numbers as it always was)
		parts.append_array([[4, 2, 4, tx, 22.6, 0], [2.2, 2.2, 2.2, 8.5, 17.5, -4.8], [1.6, 0.6, 3.6, -8.5, 0.6, 0], [1.6, 0.6, 3.6, 8.5, 0.6, 0]])
		hooks.push_back(Vector3(cx + tx, 21.6, cz - 2.0))   # (its underside's near edge: what a camera before it and below sees)
		var m := MeshInstance3D.new(); m.mesh = Gfx.merge_boxes(parts); m.material_override = crane_mat; m.position = Vector3(cx, 0, cz); G.add_child(m); MoonShadow.caster(m)
		var bl := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.4; sm.height = 0.8; sm.radial_segments = 8; sm.rings = 6
		bl.mesh = sm; bl.material_override = blink_mat; bl.position = Vector3(cx, 22.3, cz - 6.6); G.add_child(bl); blink.push_back(bl)

	# lamp towers: many posts, the six nearest the player get real lights
	var lamp_spots := []
	for x: float in [-36.0, -12.0, 12.0, 36.0]:
		for z: float in [-33.0, -11.0, 11.0, 33.0]:
			if not Phys.occupied(x - 0.3, z - 0.3, x + 0.3, z + 0.3, 0.5): lamp_spots.push_back([x, z])
	var pole_x := []; var head_x := []; var cone_x := []; var pool_x := []
	for s: Array in lamp_spots:
		var lx: float = s[0]; var lz: float = s[1]
		pole_x.push_back(Transform3D(Basis.IDENTITY, Vector3(lx, 8, lz))); Phys.add_collider(lx - 0.25, 0, lz - 0.25, lx + 0.25, 16, lz + 0.25, "metal")
		head_x.push_back(Transform3D(Basis.IDENTITY, Vector3(lx + 0.6, 15.9, lz)))
		cone_x.push_back(Transform3D(Basis.IDENTITY, Vector3(lx + 0.6, 8.2, lz)))
		pool_x.push_back(Transform3D(Basis.IDENTITY, Vector3(lx + 0.6, 0.03, lz)))
		lamps.push_back({"x": lx + 0.6, "y": 15.2, "z": lz})
	var pm := CylinderMesh.new(); pm.top_radius = 0.16; pm.bottom_radius = 0.22; pm.height = 16; pm.radial_segments = 8
	var poles := Gfx.multimesh(pm, pole_x); poles.material_override = Gfx.std(lin("3a3f48"), 0.6, 0.6); G.add_child(poles); MoonShadow.caster(poles)
	var hm := BoxMesh.new(); hm.size = Vector3(1.4, 0.3, 0.7)
	var heads := Gfx.multimesh(hm, head_x); heads.material_override = Gfx.unlit(lin("ffd08a")); G.add_child(heads)
	var cm := CylinderMesh.new(); cm.top_radius = 0.0; cm.bottom_radius = 6.5; cm.height = 15; cm.radial_segments = 24; cm.cap_top = false; cm.cap_bottom = false
	var csh := Shader.new()
	csh.code = "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled; uniform vec3 col; uniform float op; varying float h;\n#define SHOWN_ADD\n" + Gfx.ALBEDO_GLSL + Gfx.SHOWN_GLSL \
		+ "void vertex(){ h = (VERTEX.y + 7.5) / 15.0; }\nvoid fragment(){ float t = 1.0 - h; float s = t < 0.5 ? mix(1.0, 0.33333, t * 2.0) : mix(0.33333, 0.0, t * 2.0 - 1.0);\n" \
		+ "\tfloat g = s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4);\n#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\n\tALBEDO = albedo_of(col * g); ALPHA = op;\n" \
		+ "#else\n\tALBEDO = shown(sh_show(col * g), op, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX).rgb; ALPHA = 1.0;   // (added as shown: Gfx.SHOWN_GLSL)\n#endif\n}"
	var cmat := ShaderMaterial.new(); cmat.shader = csh; var lc := Color(S.lamp[0]); cmat.set_shader_parameter("col", Vector3(lc.r, lc.g, lc.b)); cmat.set_shader_parameter("op", 0.1)
	var cones := Gfx.multimesh(cm, cone_x); cones.material_override = cmat; cones.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(cones)
	var plm := PlaneMesh.new(); plm.size = Vector2(18, 18)
	var pmat := StandardMaterial3D.new(); pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pmat.albedo_texture = _tex.pool; pmat.albedo_color = lin(S.lamp[0])
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; pmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; pmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var pools := Gfx.multimesh(plm, pool_x); pools.material_override = Gfx.see_through(pmat); pools.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(pools)

	# single containers dropped across lanes
	var i := 0; var tries := 0
	while i < S.singles and tries < 300:
		tries += 1
		var x := R.rng(-58, 58); var z := R.rng(-58, 58); var axis := "z" if R.next() < 0.5 else "x"
		var hx := 3.05 if axis == "x" else 1.22; var hz := 1.22 if axis == "x" else 3.05
		if Vector2(x, z - 6).length() < 14 or Phys.occupied(x - hx, z - hz, x + hx, z + hz, 3): continue
		stack.call(x, z, false, axis, 1 if R.next() < 0.6 else 2); i += 1
	# jersey barriers: a ring around the plaza plus some in the lanes
	var bar := [[-6.0, -3.0, "x"], [6.0, -3.0, "x"], [-9.0, 6.0, "z"], [9.0, 6.0, "z"], [0.0, 13.0, "x"], [-3.0, -12.0, "x"], [4.0, -14.0, "z"]]
	i = 0; tries = 0
	while i < 16 and tries < 300:
		tries += 1
		var x := R.rng(-60, 60); var z := R.rng(-60, 60); var a := "x" if R.next() < 0.5 else "z"
		if Phys.occupied(x - 1.6, z - 1.6, x + 1.6, z + 1.6, 1.2): continue
		bar.push_back([x, z, a]); i += 1
	var bar_x := []
	for b: Array in bar:
		var bx0: float = b[0]; var bz0: float = b[1]
		bar_x.push_back(Transform3D(Basis(Vector3.UP, PI / 2 if b[2] == "x" else 0.0), Vector3(bx0, 0, bz0)))
		if b[2] == "x": Phys.add_collider(bx0 - 1.5, 0, bz0 - 0.3, bx0 + 1.5, 0.82, bz0 + 0.3, "concrete")
		else: Phys.add_collider(bx0 - 0.3, 0, bz0 - 1.5, bx0 + 0.3, 0.82, bz0 + 1.5, "concrete")
	var bars := Gfx.multimesh(_jersey_mesh(), bar_x); var jm := Gfx.std(lin("d8d6cf"), 0.95, 0.0, _tex.concrete); jm.cull_mode = BaseMaterial3D.CULL_DISABLED; bars.material_override = jm; G.add_child(bars); MoonShadow.caster(bars)

	# wooden crates all over the yard
	_place_crates(G, S.crates, func() -> Array: return [R.rng(-62, 62), R.rng(-62, 62)],
		func(x: float, z: float) -> bool: return Vector2(x, z - 6).length() >= 5 and not Phys.occupied(x - 0.6, z - 0.6, x + 0.6, z + 0.6, 0.35))

	# lane paint
	var dash_x := []
	for z: float in [-33.0, -11.0, 11.0, 33.0]:
		for t in range(-64, 65, 4):
			if not Phys.occupied(t - 0.1, z - 0.1, t + 0.1, z + 0.1, 0): dash_x.push_back(Transform3D(Basis.IDENTITY, Vector3(t, 0.012, z)))
	for x: float in [-36.0, -12.0, 12.0, 36.0]:
		for t in range(-64, 65, 4):
			if not Phys.occupied(x - 0.1, t - 0.1, x + 0.1, t + 0.1, 0): dash_x.push_back(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(x, 0.012, t)))
	var dmesh := PlaneMesh.new(); dmesh.size = Vector2(2.2, 0.16)
	var dashes := Gfx.multimesh(dmesh, dash_x); dashes.material_override = Gfx.std(lin("c9962c"), 0.85); dashes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(dashes)
	# the yard number painted on the ground: the browser game's canvas "07", lit like the asphalt it lies on
	var img := Image.create(256, 128, false, Image.FORMAT_RGBA8); img.fill(Color(0, 0, 0, 0))
	Gfx.text(img, "07", load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"), 96, 128, 68, "center", "middle", Color8(201, 150, 44, 230))
	var lm := Gfx.std(Color(1, 1, 1, 0.6 if stage == 2 else 1.0), 0.85, 0.0, Gfx.tex(img)); lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; lm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var lp := PlaneMesh.new(); lp.size = Vector2(10, 5)
	var lbl := MeshInstance3D.new(); lbl.mesh = lp; lbl.material_override = lm; lbl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lbl.position = Vector3(0, 0.014, 1); G.add_child(lbl)

	# containers, one batch per colour and length
	var groups := {}
	for p: Dictionary in place:
		var k: String = "%d_%d" % [p.ci, 1 if p.long else 0]
		if not groups.has(k): groups[k] = []
		groups[k].push_back(p)
	var door_m := {}; var top_m := {}
	var serial := 418203 + stage * 1111
	for k: String in groups:
		var list: Array = groups[k]; var ci: int = list[0].ci; var long: bool = list[0].long; var color := Color(CONT_COLORS[ci])
		serial = (serial * 7 + 1301) % 1000000
		var owner: String = OWNERS[(ci * 3 + (1 if long else 0)) % OWNERS.size()]
		var mesh := Gfx.box3(12.19 if long else 6.06, 2.59, 2.44)
		if not door_m.has(ci): door_m[ci] = Gfx.std(Color.WHITE, 0.62, 0.3, Gfx.door_tex(color)); top_m[ci] = Gfx.std(lin(Gfx.shade(color, 0.75)), 0.75, 0.25)
		mesh.surface_set_material(0, door_m[ci]); mesh.surface_set_material(1, top_m[ci]); mesh.surface_set_material(2, Gfx.std(Color.WHITE, 0.62, 0.3, Gfx.side_tex(color, iso_code(owner, serial), owner, long)))
		var xs := []
		for p: Dictionary in list: xs.push_back(Transform3D(Basis(Vector3.UP, PI / 2 if p.axis == "z" else 0.0), Vector3(p.x, 1.295 + p.lv * 2.59, p.z)))
		var cmm := Gfx.multimesh(mesh, xs); G.add_child(cmm); MoonShadow.caster(cmm)

	# (standalone) the game indexes the boxes and lays its navigation grid here, then picks the enemies' spawn points
	start = {"x": 0.0, "z": 6.0, "yaw": 0.0}

func _jersey_mesh() -> ArrayMesh:
	var prof := PackedVector2Array([Vector2(-0.32, 0), Vector2(0.32, 0), Vector2(0.3, 0.08), Vector2(0.12, 0.3), Vector2(0.1, 0.82), Vector2(-0.1, 0.82), Vector2(-0.12, 0.3), Vector2(-0.3, 0.08)])
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := prof.size()
	for i in n:
		var a := prof[i]; var b := prof[(i + 1) % n]; var u0 := float(i) / n; var u1 := float(i + 1) / n
		var v := [Vector3(a.x, a.y, -1.5), Vector3(b.x, b.y, -1.5), Vector3(b.x, b.y, 1.5), Vector3(a.x, a.y, 1.5)]; var uv := [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 3), Vector2(u0, 3)]
		for t: int in [0, 1, 2, 0, 2, 3]: st.set_uv(uv[t]); st.add_vertex(v[t])
	var tri := Geometry2D.triangulate_polygon(prof)
	for zc: float in [-1.5, 1.5]:
		for t in tri: st.set_uv(prof[t]); st.add_vertex(Vector3(prof[t].x, prof[t].y, zc))
	st.generate_normals()
	return st.commit()

func _place_crates(G: Node3D, count: int, cand: Callable, fits: Callable, with_y := false) -> void:
	var xs := []; var i := 0; var tries := 0
	while i < count and tries < count * 40:
		tries += 1
		var c: Array = cand.call(); var x: float = c[0]; var z: float = c[1]
		var y: float = c[2] if with_y else 0.0
		if not (fits.call(x, z, y) if with_y else fits.call(x, z)): continue
		var cr := {"idx": xs.size(), "hp": 45.0, "x": x, "z": z, "y": y, "dead": false}
		xs.push_back(Transform3D(Basis(Vector3.UP, randf_range(-0.2, 0.2)), Vector3(x, y + 0.6, z)))
		cr.b = Phys.add_collider(x - 0.6, y, z - 0.6, x + 0.6, y + 1.2, z + 0.6, "wood", cr); crates.push_back(cr); i += 1
	var mmi := Gfx.multimesh(Gfx.box(Vector3(1.2, 1.2, 1.2)), xs); mmi.material_override = Gfx.std(Color.WHITE, 0.9, 0.0, _tex.crate); G.add_child(mmi); MoonShadow.caster(mmi); crate_mm = mmi.multimesh; crate_mmi = mmi; crate_xf = xs.duplicate()

func update_world(dt: float, t: float, px: float, pz: float) -> void:
	moon_shadow.place(px, pz, _shadow_off)   # the shadow box goes with the player, as the browser game's
	_lamp_t -= dt
	if _lamp_t <= 0.0:   # the six lights go to the six nearest lamps
		_lamp_t = 0.35
		var near := lamps.duplicate()
		near.sort_custom(func(a, b): return (a.x - px) * (a.x - px) + (a.z - pz) * (a.z - pz) < (b.x - px) * (b.x - px) + (b.z - pz) * (b.z - pz))
		for i in lights.size():
			lights[i].set_meta("on", i < near.size())
			if i < near.size(): lights[i].position = Vector3(near[i].x, near[i].y, near[i].z)
	for i in lights.size():
		var k: float = style.lamp[1] if lights[i].get_meta("on", false) else 0.0   # (standalone: the game flickers other stages' lamps here)
		lights[i].light_energy = k * LAMP_K * lamp_scale
	for i in blink.size(): blink[i].visible = fmod(t + i * 0.3, 1.8) < 0.25

## (standalone) the game keeps this in scripts/store.gd
## the ISO 6346 container code with its real check digit, as on the result sheet
static func iso_code(owner: String, serial: int) -> String:
	var val := {}; var v := 10
	for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZ":
		if v % 11 == 0: v += 1
		val[ch] = v; v += 1
	for d in 10: val[str(d)] = d
	var body := owner + "U" + ("%06d" % serial); var sum := 0
	for i in 10: sum += val[body[i]] * (1 << i)
	return owner + "U " + body.substr(4) + " " + str((sum % 11) % 10)
````

### scripts/gfx.gd

````gdscript
class_name Gfx
## Drawing helpers: textures made in code (the game ships no picture files) and meshes put together from boxes.

static func hex(c: String) -> Color:
	return Color(c)

static func shade(c: Color, f: float) -> Color:
	return Color(clampf(c.r * f, 0, 1), clampf(c.g * f, 0, 1), clampf(c.b * f, 0, 1))

static func blend_rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var x1 := mini(img.get_width(), x + w); var y1 := mini(img.get_height(), y + h)
	for py in range(maxi(0, y), y1):
		for px in range(maxi(0, x), x1):
			img.set_pixel(px, py, img.get_pixel(px, py).lerp(Color(c.r, c.g, c.b, 1), c.a))

## the browser game's speckle: n squares of a random colour, size*0.5..size*1.5 across, anywhere; a canvas draws them at
## fractional places with soft edges (each pixel takes the share of it the square covers), so these do too
static func speckle(img: Image, n: int, colors: Array, size: float) -> void:
	var w := img.get_width(); var h := img.get_height()
	for i in n:
		var c: Color = colors[randi() % colors.size()]
		var s := randf_range(size * 0.5, size * 1.5)
		frect(img, randf() * w, randf() * h, s, s, c)

## a rectangle at fractional coordinates, edges blended by coverage as a canvas fillRect is (clipped at the picture's edge)
static func frect(img: Image, x0: float, y0: float, rw: float, rh: float, c: Color) -> void:
	var w := img.get_width(); var h := img.get_height(); var x1 := x0 + rw; var y1 := y0 + rh
	for py in range(maxi(0, int(floor(y0))), mini(h, int(ceil(y1)))):
		var cy := minf(y1, py + 1.0) - maxf(y0, float(py))
		for px in range(maxi(0, int(floor(x0))), mini(w, int(ceil(x1)))):
			var a := c.a * cy * (minf(x1, px + 1.0) - maxf(x0, float(px)))
			if a <= 0.0: continue
			img.set_pixel(px, py, Color(c.r, c.g, c.b, 1) if a >= 0.999 else img.get_pixel(px, py).lerp(Color(c.r, c.g, c.b, 1), a))

## a filled ellipse turned by rot (a canvas ellipse() and fill()), its edge blended over about a pixel
static func fellipse(img: Image, cx: float, cy: float, rx: float, ry: float, rot: float, c: Color) -> void:
	var w := img.get_width(); var h := img.get_height(); var co := cos(rot); var si := sin(rot)
	var ex := sqrt(rx * rx * co * co + ry * ry * si * si) + 1.0; var ey := sqrt(rx * rx * si * si + ry * ry * co * co) + 1.0
	var m := minf(rx, ry)
	for py in range(maxi(0, int(floor(cy - ey))), mini(h, int(ceil(cy + ey)))):
		for px in range(maxi(0, int(floor(cx - ex))), mini(w, int(ceil(cx + ex)))):
			var dx := px + 0.5 - cx; var dy := py + 0.5 - cy
			var u := (dx * co + dy * si) / rx; var v := (-dx * si + dy * co) / ry
			var a := c.a * clampf((1.0 - sqrt(u * u + v * v)) * m + 0.5, 0.0, 1.0)
			if a > 0.0: img.set_pixel(px, py, img.get_pixel(px, py).lerp(Color(c.r, c.g, c.b, 1), a))

## a line from a to b (a canvas stroke() with that lineWidth), each pixel taking the share of it the line covers
static func fline(img: Image, a: Vector2, b: Vector2, c: Color, width := 1.0) -> void:
	var w := img.get_width(); var h := img.get_height(); var ab := b - a; var L2 := maxf(ab.length_squared(), 1e-6); var m := width / 2.0 + 1.0
	for py in range(maxi(0, int(floor(minf(a.y, b.y) - m))), mini(h, int(ceil(maxf(a.y, b.y) + m)))):
		for px in range(maxi(0, int(floor(minf(a.x, b.x) - m))), mini(w, int(ceil(maxf(a.x, b.x) + m)))):
			var q := Vector2(px + 0.5, py + 0.5); var t := clampf((q - a).dot(ab) / L2, 0.0, 1.0)
			var cov := clampf(width / 2.0 + 0.5 - q.distance_to(a + ab * t), 0.0, 1.0) * c.a
			if cov > 0.0: img.set_pixel(px, py, img.get_pixel(px, py).lerp(Color(c.r, c.g, c.b, 1), cov))

## a filled polygon (a canvas path and fill()), its edges blended by coverage (four by four samples a pixel)
static func fpoly(img: Image, pts: PackedVector2Array, c: Color) -> void:
	var w := img.get_width(); var h := img.get_height(); var lo := pts[0]; var hi := pts[0]
	for p in pts: lo = lo.min(p); hi = hi.max(p)
	for py in range(maxi(0, int(floor(lo.y))), mini(h, int(ceil(hi.y)))):
		for px in range(maxi(0, int(floor(lo.x))), mini(w, int(ceil(hi.x)))):
			var n := 0
			for sy in 4:
				for sx in 4:
					if Geometry2D.is_point_in_polygon(Vector2(px + (sx + 0.5) / 4.0, py + (sy + 0.5) / 4.0), pts): n += 1
			if n > 0: img.set_pixel(px, py, img.get_pixel(px, py).lerp(Color(c.r, c.g, c.b, 1), c.a * n / 16.0))

## a filled triangle, its edges blended by how far each pixel's middle is inside them (a canvas path of three points and fill())
static func ftri(img: Image, a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	if (b - a).cross(c - a) < 0.0: var t := b; b = c; c = t   # (one winding, so inside is the same side of every edge)
	var w := img.get_width(); var h := img.get_height(); var lo := a.min(b).min(c); var hi := a.max(b).max(c)
	var e := [[a, b], [b, c], [c, a]]; var nrm := []
	for q in e: var d: Vector2 = q[1] - q[0]; nrm.push_back(Vector2(-d.y, d.x).normalized())
	for py in range(maxi(0, int(floor(lo.y))), mini(h, int(ceil(hi.y)) + 1)):
		for px in range(maxi(0, int(floor(lo.x))), mini(w, int(ceil(hi.x)) + 1)):
			var p := Vector2(px + 0.5, py + 0.5); var m := 1e9
			for k in 3: m = minf(m, (p - (e[k][0] as Vector2)).dot(nrm[k]))
			var cov := clampf(m + 0.5, 0.0, 1.0) * col.a
			if cov > 0.0: img.set_pixel(px, py, img.get_pixel(px, py).lerp(Color(col.r, col.g, col.b, 1), cov))
## a canvas strokeRect: four bands lw wide centred on the rectangle's edges, square at the corners
static func srect(img: Image, x: float, y: float, w: float, h: float, col: Color, lw: float) -> void:
	frect(img, x - lw / 2, y - lw / 2, w + lw, lw, col); frect(img, x - lw / 2, y + h - lw / 2, w + lw, lw, col)
	frect(img, x - lw / 2, y + lw / 2, lw, h - lw, col); frect(img, x + w - lw / 2, y + lw / 2, lw, h - lw, col)

## three.js's Color.setHSL (hue, saturation and lightness, 0 to 1)
static func hsl(hh: float, ss: float, ll: float) -> Color:
	hh = fposmod(hh, 1.0); ss = clampf(ss, 0.0, 1.0); ll = clampf(ll, 0.0, 1.0)
	if ss == 0.0: return Color(ll, ll, ll)
	var p := ll * (1.0 + ss) if ll <= 0.5 else ll + ss - ll * ss
	var q := 2.0 * ll - p
	return Color(_hue2rgb(q, p, hh + 1.0 / 3.0), _hue2rgb(q, p, hh), _hue2rgb(q, p, hh - 1.0 / 3.0))
static func _hue2rgb(p: float, q: float, t: float) -> float:
	if t < 0.0: t += 1.0
	if t > 1.0: t -= 1.0
	if t < 1.0 / 6.0: return p + (q - p) * 6.0 * t
	if t < 0.5: return q
	if t < 2.0 / 3.0: return p + (q - p) * 6.0 * (2.0 / 3.0 - t)
	return p

static func tex(img: Image, mips := true) -> ImageTexture:
	if mips: img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## a soft round glow: inner colour at the centre, outer at 35%, nothing at the edge
static func glow_tex(inner: Color, outer: Color) -> ImageTexture:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var d := Vector2(x - 63.5, y - 63.5).length() / 64.0
			var c: Color
			if d < 0.35: c = inner.lerp(outer, d / 0.35)
			elif d < 1.0: c = outer.lerp(Color(0, 0, 0, 0), (d - 0.35) / 0.65)   # as a canvas gradient to rgba(0,0,0,0)
			else: c = Color(0, 0, 0, 0)
			img.set_pixel(x, y, c)
	return tex(img)

static func moon_tex() -> ImageTexture:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8); var R := 256 * 0.2
	var seas := [[-0.3, -0.2, 0.32, 0.22], [0.25, -0.35, 0.2, 0.15], [0.1, 0.25, 0.3, 0.2], [-0.35, 0.35, 0.18, 0.12], [0.42, 0.1, 0.14, 0.2]]
	for y in 256:
		for x in 256:
			var p := Vector2(x - 128, y - 128); var d := p.length(); var c := Color(0, 0, 0, 0)
			if d <= R:
				var k := clampf((p + Vector2(R, R) * 0.25).length() / R, 0, 1)
				c = Color("f6f8ff").lerp(Color("dfe5f2"), minf(k / 0.85, 1.0)) if k < 0.85 else Color("dfe5f2").lerp(Color("c4cbe0"), (k - 0.85) / 0.15)
				for s in seas:
					var q := (p / R - Vector2(s[0], s[1])).rotated(-0.4)
					if (q.x / s[2]) * (q.x / s[2]) + (q.y / s[3]) * (q.y / s[3]) < 1.0: c = c.lerp(Color(0.59, 0.63, 0.74), 0.38)
			else:
				var t := (d - R * 0.9) / (128 - R * 0.9)
				var a := lerpf(0.42, 0.12, t / 0.35) if t < 0.35 else lerpf(0.12, 0.0, (t - 0.35) / 0.65)
				c = Color(0.66, 0.75, 1.0, clampf(a, 0, 1))
			img.set_pixel(x, y, c)
	return tex(img)

## the painted textures made once and kept, by what they were made from (a stage built again reuses its containers' sides
## instead of painting them again; World.forget_textures lets the docks' and the village's go once another kind is built)
static var _tex_cache := {}
static func _cached(key: String, make: Callable) -> ImageTexture:
	if not _tex_cache.has(key): _tex_cache[key] = make.call()
	return _tex_cache[key]
static func forget_cached(prefixes: Array) -> void:
	for k: String in _tex_cache.keys():
		for p: String in prefixes:
			if k.begins_with(p): _tex_cache.erase(k); break

static func asphalt_tex() -> ImageTexture: return _cached("asphalt", func() -> ImageTexture: return _asphalt())
static func _asphalt() -> ImageTexture:
	var img := Image.create(512, 512, false, Image.FORMAT_RGBA8); img.fill(Color("2a2e35"))
	speckle(img, 9000, [Color("33373f"), Color("24272d"), Color("3a3e46"), Color("1f2227")], 2)
	for i in 14:  # oil stains
		var cx := randf() * 512; var cy := randf() * 512; var rx := randf_range(20, 90); var ry := randf_range(10, 50); var a := randf_range(0.08, 0.2)
		for y in range(int(cy - ry), int(cy + ry)):
			for x in range(int(cx - rx), int(cx + rx)):
				if x < 0 or y < 0 or x >= 512 or y >= 512: continue
				if ((x - cx) / rx) * ((x - cx) / rx) + ((y - cy) / ry) * ((y - cy) / ry) < 1.0: img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color(0.04, 0.047, 0.063), a))
	for i in 8:  # cracks
		var p := Vector2(randf() * 512, randf() * 512)
		for k in 8:
			var q := p + Vector2(randf_range(-25, 25), randf_range(-25, 25))
			for s in 26:
				var v := p.lerp(q, s / 25.0)
				if v.x >= 0 and v.y >= 0 and v.x < 512 and v.y < 512: img.set_pixel(int(v.x), int(v.y), img.get_pixel(int(v.x), int(v.y)).lerp(Color(0.047, 0.05, 0.063), 0.7))
			p = q
	return tex(img)

## stage 2's ground, the browser game's canvas: trampled earth, patches greener and browner, short strokes of grass
static func dirt_tex() -> ImageTexture: return _cached("dirt", func() -> ImageTexture: return _dirt())
static func _dirt() -> ImageTexture:
	var img := Image.create(512, 512, false, Image.FORMAT_RGBA8); img.fill(Color("25261b"))
	speckle(img, 9000, [Color("2e2d21"), Color("201f16"), Color("2a3121"), Color("1c2317"), Color("33301f")], 2.2)
	for i in 18:
		var pc := Color8(38, 52, 30) if i % 2 else Color8(60, 48, 32)
		fellipse(img, randf() * 512, randf() * 512, randf_range(20, 80), randf_range(10, 50), randf_range(0, 3), Color(pc, randf_range(0.15, 0.35)))
	var blades := [Color(45 / 255.0, 64 / 255.0, 32 / 255.0, 0.55), Color(72 / 255.0, 82 / 255.0, 46 / 255.0, 0.4), Color(28 / 255.0, 38 / 255.0, 20 / 255.0, 0.6)]
	for i in 1600:
		var x := randf() * 512; var y := randf() * 512
		fline(img, Vector2(x, y), Vector2(x + randf_range(-2, 2), y - randf_range(3, 7)), blades[randi() % 3])
	return tex(img)

static func concrete_tex() -> ImageTexture: return _cached("concrete", func() -> ImageTexture: return _concrete())
static func _concrete() -> ImageTexture:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8); img.fill(Color("7d8088"))
	speckle(img, 5000, [Color("868991"), Color("73767e"), Color("8e9199"), Color("6b6e75")], 2)
	for i in 10:
		var x := randi() % 256; var w := randi_range(3, 14)
		for y in 256: blend_rect(img, x, y, w, 1, Color(0.157, 0.157, 0.176, 0.35 * (1.0 - y / 256.0)))
	return tex(img)

static func crate_tex() -> ImageTexture: return _cached("crate", func() -> ImageTexture: return _crate())
static func _crate() -> ImageTexture:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8); img.fill(Color("7a5a36"))
	for y in range(0, 128, 16):
		img.fill_rect(Rect2i(0, y, 128, 15), Color("6d5030") if y % 32 != 0 else Color("82603a"))
		blend_rect(img, 0, y + 15, 128, 1, Color(0, 0, 0, 0.35))
	var f := Color("5a4026")
	img.fill_rect(Rect2i(0, 0, 128, 10), f); img.fill_rect(Rect2i(0, 118, 128, 10), f); img.fill_rect(Rect2i(0, 0, 10, 128), f); img.fill_rect(Rect2i(118, 0, 10, 128), f)
	for i in 128:  # the diagonal brace
		img.fill_rect(Rect2i(i - 4, i - 3, 8, 7), f)
	speckle(img, 300, [Color(0, 0, 0, 0.2), Color(1, 0.86, 0.63, 0.08)], 2)
	return tex(img)

## a container's long side as the browser game paints it (World.sideTex): corrugation, rails, rust running down, grime,
## and the ISO code, the size-type code and the owner's mark in the same type
static func side_tex(color: Color, code: String, owner: String, long: bool) -> ImageTexture:
	return _cached("side:%s:%s:%s:%s" % [color.to_html(), code, owner, long], func() -> ImageTexture: return _side(color, code, owner, long))
static func _side(color: Color, code: String, owner: String, long: bool) -> ImageTexture:
	var w := 512 if long else 256; var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(color)
	var k := 0; var x := 0.0
	while x < w:
		frect(img, x, 6, 3.5, h - 12, shade(color, 0.76) if k % 2 else shade(color, 1.14)); x += 7.0; k += 1
	var d := shade(color, 0.55)
	img.fill_rect(Rect2i(0, 0, w, 6), d); img.fill_rect(Rect2i(0, h - 7, w, 7), d); img.fill_rect(Rect2i(0, 0, 5, h), d); img.fill_rect(Rect2i(w - 5, 0, 5, h), d)
	for i in (14 if long else 7):  # rust running down from the top rail
		var rx := randf_range(5, w - 5); var rl := randf_range(40, 120); var rw := randf_range(2, 6)
		for y in range(6, 122): frect(img, rx, y, rw, 1, Color(0.353, 0.157, 0.078, 0.55 * clampf(1.0 - (y + 0.5 - 6.0) / (rl - 6.0), 0.0, 1.0)))
	speckle(img, 700 if long else 350, [Color(0, 0, 0, 0.18), Color(1, 1, 1, 0.06), Color(0.31, 0.157, 0.078, 0.25)], 2)
	var mono: FontFile = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); var title: FontFile = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf")
	var ink := Color8(240, 236, 226, 235)
	text(img, code, mono, 14, w - 14, 26, "right", "alphabetic", ink)
	text(img, "42G1" if long else "22G1", mono, 11, w - 14, 41, "right", "alphabetic", ink)
	text(img, owner.substr(0, 3), title, 34, 18, 86, "left", "alphabetic", Color8(240, 236, 226, 179))
	return tex(img)

static func door_tex(color: Color) -> ImageTexture: return _cached("door:" + color.to_html(), func() -> ImageTexture: return _door(color))
static func _door(color: Color) -> ImageTexture:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8); img.fill(color)
	var d := shade(color, 0.6)
	img.fill_rect(Rect2i(0, 0, 128, 6), d); img.fill_rect(Rect2i(0, 122, 128, 6), d); img.fill_rect(Rect2i(0, 0, 6, 128), d); img.fill_rect(Rect2i(122, 0, 6, 128), d); img.fill_rect(Rect2i(62, 6, 3, 116), d)
	for x in [20, 46, 82, 108]:
		img.fill_rect(Rect2i(x - 2, 8, 4, 112), Color("8f949a")); img.fill_rect(Rect2i(x - 5, 42, 10, 6), Color("5c6167")); img.fill_rect(Rect2i(x - 5, 84, 10, 6), Color("5c6167"))
	speckle(img, 220, [Color(0, 0, 0, 0.2), Color(0.31, 0.157, 0.078, 0.3)], 2)
	return tex(img)

## one mesh from many boxes, each [sx, sy, sz, x, y, z] and, if wanted, a colour (hex) as a seventh item (used with vertex colours)
## boxes merged into one mesh, each with a colour (sRGB, as the browser game's AnimalKit.geoBox decodes its colours)
static func merge_boxes(parts: Array, _srgb := false) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uvs := PackedVector2Array(); var cols := PackedColorArray(); var idx := PackedInt32Array()
	for p in parts:
		var b := BoxMesh.new(); b.size = Vector3(p[0], p[1], p[2]); var a := b.get_mesh_arrays(); var off := vs.size()
		var col := Color(str(p[6])) if p.size() > 6 else Color.WHITE   # (the renderer reads vertex colours as screen colours already)
		# an eighth item turns the box (three.js order x, y, z); a ninth turns it once more about the upright axis (a hut's facing)
		var bas := Basis.IDENTITY
		if p.size() > 7 and not (p[7] is String): var e: Array = p[7]; bas = Basis(Vector3.BACK, e[2]) * Basis(Vector3.UP, e[1]) * Basis(Vector3.RIGHT, e[0])   # (rotateX, then Y, then Z)
		if p.size() > 8: bas = Basis(Vector3.UP, p[8]) * bas
		for v: Vector3 in a[Mesh.ARRAY_VERTEX]: vs.push_back(bas * v + Vector3(p[3], p[4], p[5])); cols.push_back(col)
		for nrm: Vector3 in a[Mesh.ARRAY_NORMAL]: ns.push_back(bas * nrm)
		uvs.append_array(a[Mesh.ARRAY_TEX_UV])
		for i: int in a[Mesh.ARRAY_INDEX]: idx.push_back(i + off)
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_COLOR] = cols; arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

## a box with three surfaces, as the containers need: 0 = the two ends (x), 1 = top and bottom, 2 = the two long sides (z)
## parts merged as the browser game's AnimalKit makes them (geoBox and merge): a unit box, or three.js's SphereGeometry(0.5,
## 10, 7), scaled, turned (x, then y, then z) and moved; its colour per vertex (a screen colour, decoded by the renderer); its
## texture coordinates as three.js lays them, or all on the picture's white corner when the part is plain.
## part: [sx, sy, sz, x, y, z, colour, rotation or null, plain, sphere]
static func kit_mesh(parts: Array) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uvs := PackedVector2Array(); var cs := PackedColorArray(); var idx := PackedInt32Array()
	for p in parts:
		var sphere: bool = p.size() > 9 and p[9]; var plain: bool = p.size() > 8 and p[8]
		var src: Array = _unit_sphere() if sphere else _unit_box()
		var R := Basis.IDENTITY
		if p.size() > 7 and p[7] != null: var r: Array = p[7]; R = Basis(Vector3.BACK, r[2]) * Basis(Vector3.UP, r[1]) * Basis(Vector3.RIGHT, r[0])
		var M := R * Basis.from_scale(Vector3(p[0], p[1], p[2])); var N := R * Basis.from_scale(Vector3(1.0 / p[0], 1.0 / p[1], 1.0 / p[2]))   # (normals: the inverse transpose)
		var t := Vector3(p[3], p[4], p[5]); var col := Color(str(p[6])); var off := vs.size()
		var sv: PackedVector3Array = src[0]; var sn: PackedVector3Array = src[1]; var su: PackedVector2Array = src[2]
		for i in sv.size():
			vs.push_back(M * sv[i] + t); ns.push_back((N * sn[i]).normalized()); uvs.push_back(Vector2(0.98, 0.02) if plain else su[i]); cs.push_back(col)
		for i: int in src[3]: idx.push_back(i + off)
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
static var _ubox: Array = []
static func _unit_box() -> Array:
	if _ubox.is_empty():
		var a := box(Vector3.ONE).surface_get_arrays(0); _ubox = [a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_TEX_UV], a[Mesh.ARRAY_INDEX]]
	return _ubox
static func _unit_sphere() -> Array: return three_sphere(10, 7)
static var _spheres := {}
## three.js's SphereGeometry(0.5, w, h): its vertices, normals, texture coordinates (v counted from the top here) and faces
static func three_sphere(W: int, H: int) -> Array:
	var key := Vector2i(W, H)
	if not _spheres.has(key):
		var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uvs := PackedVector2Array(); var idx := PackedInt32Array()
		for iy in H + 1:
			var v := float(iy) / H; var uo := 0.5 / W if iy == 0 else (-0.5 / W if iy == H else 0.0)
			for ix in W + 1:
				var u := float(ix) / W
				var p := Vector3(-0.5 * cos(u * TAU) * sin(v * PI), 0.5 * cos(v * PI), 0.5 * sin(u * TAU) * sin(v * PI))
				vs.push_back(p); ns.push_back(p.normalized() if p.length() > 1e-6 else Vector3(0, signf(p.y), 0)); uvs.push_back(Vector2(u + uo, v))
		for iy in H:
			for ix in W:
				var a := iy * (W + 1) + ix + 1; var b := iy * (W + 1) + ix; var c := (iy + 1) * (W + 1) + ix; var d := (iy + 1) * (W + 1) + ix + 1
				if iy != 0: idx.append_array([a, d, b])        # (three.js winds these the other way round)
				if iy != H - 1: idx.append_array([b, d, c])
		_spheres[key] = [vs, ns, uvs, idx]
	return _spheres[key]
## a mesh from [vertices, normals, uvs, indices], each vertex scaled by k
static func arrays_mesh(a: Array, k := 1.0) -> ArrayMesh:
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	var vs: PackedVector3Array = a[0]
	if k != 1.0: vs = Transform3D(Basis.from_scale(Vector3.ONE * k), Vector3.ZERO) * vs
	arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = a[1]; arr[Mesh.ARRAY_TEX_UV] = a[2]; arr[Mesh.ARRAY_INDEX] = a[3]
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

## triangles (three points each) turned so that their front faces point away from an inner point (Godot winds front faces clockwise)
static func _outward(tris: PackedVector3Array, inner: Vector3) -> PackedVector3Array:
	for i in range(0, tris.size(), 3):
		var c := (tris[i] + tris[i + 1] + tris[i + 2]) / 3.0
		if (tris[i + 2] - tris[i]).cross(tris[i + 1] - tris[i]).dot(c - inner) < 0.0: var t := tris[i + 1]; tris[i + 1] = tris[i + 2]; tris[i + 2] = t
	return tris
## three.js's DodecahedronGeometry(1, 0) as triangles: twelve flat pentagons
static func dodeca_tris() -> PackedVector3Array:
	var t := (1.0 + sqrt(5.0)) / 2.0; var r := 1.0 / t; var V: Array[Vector3] = []
	for q in [[-1, -1, -1], [-1, -1, 1], [-1, 1, -1], [-1, 1, 1], [1, -1, -1], [1, -1, 1], [1, 1, -1], [1, 1, 1], [0, -r, -t], [0, -r, t], [0, r, -t], [0, r, t],
			[-r, -t, 0], [-r, t, 0], [r, -t, 0], [r, t, 0], [-t, 0, -r], [t, 0, -r], [-t, 0, r], [t, 0, r]]: V.push_back(Vector3(q[0], q[1], q[2]).normalized())
	var out := PackedVector3Array()
	for q in [[0, 1, t], [0, 1, -t], [0, -1, t], [0, -1, -t], [1, t, 0], [1, -t, 0], [-1, t, 0], [-1, -t, 0], [t, 0, 1], [t, 0, -1], [-t, 0, 1], [-t, 0, -1]]:
		var n := Vector3(q[0], q[1], q[2]).normalized(); var face := V.duplicate(); face.sort_custom(func(a, b): return a.dot(n) > b.dot(n)); face = face.slice(0, 5)
		var c := Vector3.ZERO
		for p in face: c += p / 5.0
		var u: Vector3 = (face[0] - c).normalized(); var w: Vector3 = n.cross(u)
		face.sort_custom(func(a, b): return atan2((a - c).dot(w), (a - c).dot(u)) < atan2((b - c).dot(w), (b - c).dot(u)))
		for k in 3: out.append_array([face[0], face[k + 1], face[k + 2]])
	return _outward(out, Vector3.ZERO)
## three.js's ConeGeometry(r, h, seg) as triangles, its foot at y0 (a bottom cap, no top)
static func cone_tris(seg: int, r: float, h: float, y0: float) -> PackedVector3Array:
	var out := PackedVector3Array(); var apex := Vector3(0, y0 + h, 0); var foot := Vector3(0, y0, 0)
	for i in seg:
		var a0 := float(i) / seg * TAU; var a1 := float(i + 1) / seg * TAU
		var p0 := Vector3(r * sin(a0), y0, r * cos(a0)); var p1 := Vector3(r * sin(a1), y0, r * cos(a1))
		out.append_array([apex, p0, p1, foot, p1, p0])
	return _outward(out, Vector3(0, y0 + h * 0.25, 0))
## flat-shaded copies baked into one mesh: triangles moved by each transform, every face its own normal (three.js's flatShading)
static func bake_flat(tris: PackedVector3Array, xforms: Array) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array()
	for xf: Transform3D in xforms:
		var tv: PackedVector3Array = xf * tris
		for i in range(0, tv.size(), 3):
			var n := (tv[i + 2] - tv[i]).cross(tv[i + 1] - tv[i]).normalized()
			vs.append_array([tv[i], tv[i + 1], tv[i + 2]]); ns.append_array([n, n, n])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

static func box3(sx: float, sy: float, sz: float) -> ArrayMesh:
	var m := ArrayMesh.new()
	var faces := [
		[[Basis(Vector3.UP, PI / 2), Vector3(sx / 2, 0, 0), Vector2(sz, sy)], [Basis(Vector3.UP, -PI / 2), Vector3(-sx / 2, 0, 0), Vector2(sz, sy)]],
		[[Basis(Vector3.RIGHT, -PI / 2), Vector3(0, sy / 2, 0), Vector2(sx, sz)], [Basis(Vector3.RIGHT, PI / 2), Vector3(0, -sy / 2, 0), Vector2(sx, sz)]],
		[[Basis.IDENTITY, Vector3(0, 0, sz / 2), Vector2(sx, sy)], [Basis(Vector3.UP, PI), Vector3(0, 0, -sz / 2), Vector2(sx, sy)]],
	]
	for pair in faces:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for f in pair:
			var q := QuadMesh.new(); q.size = f[2]
			st.append_from(q, 0, Transform3D(f[0], f[1]))
		st.commit(m)
	return m

static func std(color: Color, rough: float, metal := 0.0, map: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = color; m.roughness = rough; m.metallic = metal
	if map: m.albedo_texture = map; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

static func unlit(color: Color, fog := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = color; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.disable_fog = not fog
	# three.js's MeshBasicMaterial takes no shadow (it takes no light to lose): marked, so the moon's shadow layer passes it by
	m.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM; m.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
	m.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS; m.stencil_reference = MoonShadow.UNSHADOWED
	return m

static func multimesh(mesh: Mesh, xforms: Array, colors := []) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = not colors.is_empty(); mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
		if mm.use_colors: mm.set_instance_color(i, colors[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm
	n.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 500, 800))  # never culled as a whole, as in the browser game
	return n

## copies of one mesh baked into a single mesh (one draw, like a multimesh), each with its own transform and, if given,
## its own colour (as merge_boxes stores them: screen colours). A multimesh would draw the same, but Godot turns an
## instance's normals by its plain matrix, so a cone stretched tall (a pine, a stake) would light as if it faced the sky;
## three.js turns them by the inverse transpose, and so do these
static func bake(mesh: Mesh, xforms: Array, colors := []) -> ArrayMesh:
	var src := mesh.surface_get_arrays(0)
	var sv: PackedVector3Array = src[Mesh.ARRAY_VERTEX]; var sn: PackedVector3Array = src[Mesh.ARRAY_NORMAL]; var si: PackedInt32Array = src[Mesh.ARRAY_INDEX]
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var idx := PackedInt32Array()
	for k in xforms.size():
		var xf: Transform3D = xforms[k]; var off := vs.size()
		vs.append_array(xf * sv)
		var nb: PackedVector3Array = Transform3D(xf.basis.inverse().transposed(), Vector3.ZERO) * sn
		for i in nb.size(): nb[i] = nb[i].normalized()
		ns.append_array(nb)
		if not colors.is_empty():
			var ca := PackedColorArray(); ca.resize(sv.size()); ca.fill(colors[k]); cs.append_array(ca)
		var ia := si.duplicate()
		for i in ia.size(): ia[i] += off
		idx.append_array(ia)
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_INDEX] = idx
	if not colors.is_empty(): arr[Mesh.ARRAY_COLOR] = cs
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

static func points(list: PackedVector3Array, color: Color, size: float, alpha := 1.0, fog := false) -> MeshInstance3D:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = list
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, a)
	var sh := Shader.new()   # (Forward+: mixed in as shown, SHOWN_GLSL)
	sh.code = "shader_type spatial;\n" + ("#define FOG\n" if fog else "") + "#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\nrender_mode unshaded, " + ("" if fog else "fog_disabled, ") + "blend_mix, depth_draw_never;\n" \
		+ "#else\nrender_mode unshaded, fog_disabled, blend_mix, depth_draw_never;\n#endif\nuniform vec4 col : source_color; uniform float size; varying float dist;\n" + SHOWN_GLSL \
		+ "void vertex(){ POINT_SIZE = size; dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }\nvoid fragment(){\n#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\n\tALBEDO = col.rgb; ALPHA = col.a;\n#else\n" \
		+ "\tvec3 l = col.rgb;\n#ifdef FOG\n\tl = sh_fog(l, dist);\n#endif\n\tvec4 s = shown(sh_show(l), col.a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;\n#endif\n}"
	var mat := ShaderMaterial.new(); mat.shader = sh; mat.set_shader_parameter("col", Color(color.r, color.g, color.b, alpha)); mat.set_shader_parameter("size", size)
	var n := MeshInstance3D.new(); n.mesh = m; n.material_override = mat; n.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 500, 800))
	return n

# ---------------- the browser game's picture: three.js r128 as it drew it ----------------
# three.js r128 tone maps and sRGB-encodes inside each material and then mixes the fog colour in, as it stands, over that
# finished colour; its ACES scales by exposure/0.6 and has no white point. Godot's compatibility renderer, with no glow,
# also tone maps inside each material and writes sRGB, so the same curve comes out with the exposure below and a white
# that makes Godot's divide-by-white 1. Its own fog mixes before tone mapping, though, so solid things take no Godot fog
# and World draws the fog over them from the depth buffer instead (the fog layer); see-through things keep Godot's fog,
# set to the colour that tone maps to the browser game's.
const TONE_WHITE := 14.26
## the computer's game draws with Forward+ (Vulkan or D3D12) and the web's with the compatibility renderer, which the
## colour work above was fitted to. Forward+ blends everything in linear light and tone maps once at the end: what this
## file and the layers do differently there hangs on this (set by main at start from the renderer in use; false in tests)
static var fplus := false
const PRIO_SHADOW := -128    # the moon's shadow layer (MoonShadow), first in the see-through pass, straight after the solid world
const PRIO_FOG := -127       # then the fog layer
const PRIO_AO := 126         # the computer's ambient occlusion (AoView): multiplied over everything drawn, see-through things too, as the
                             # browser game multiplies its whole picture after the world (only the gun in hand, PRIO_HAND, comes after)
const PRIO_HAND := 127       # what is see-through on the gun in hand (the muzzle flash, a scope's glass, a laser): after the occlusion
const PRIO_SKY := -125       # then the sky dome and what stands in front of it without fog (skyline, red mast lights)
const PRIO_BACKDROP := -124
const MAIN_ONLY := 19        # render layer of the full-screen layers: drawn for the main camera alone
const IN_HAND := 18          # render layer of the gun in hand: not in the occlusion's depth picture

static func exposure(e: float) -> float:
	return e / 0.6 / 1.8

## what the browser game shows for a scene colour (three.js r128 ACESFilmic, then sRGB), 0..1 per channel
static func display(c: Vector3, e: float) -> Vector3:
	var x := c * (e / 0.6)
	var a := Vector3(0.59719 * x.x + 0.35458 * x.y + 0.04823 * x.z, 0.07600 * x.x + 0.90834 * x.y + 0.01566 * x.z, 0.02840 * x.x + 0.13383 * x.y + 0.83777 * x.z)
	var f := Vector3(_rrt(a.x), _rrt(a.y), _rrt(a.z))
	var o := Vector3(1.60475 * f.x - 0.53108 * f.y - 0.07367 * f.z, -0.10208 * f.x + 1.10813 * f.y - 0.00605 * f.z, -0.00327 * f.x - 0.07276 * f.y + 1.07602 * f.z)
	return Vector3(_srgb(clampf(o.x, 0, 1)), _srgb(clampf(o.y, 0, 1)), _srgb(clampf(o.z, 0, 1)))
static func _rrt(v: float) -> float:
	return (v * (v + 0.0245786) - 0.000090537) / (v * (0.983729 * v + 0.4329510) + 0.238081)
static func _srgb(c: float) -> float:
	return 12.92 * c if c <= 0.0031308 else 1.055 * pow(c, 1.0 / 2.4) - 0.055

## the scene colour the browser game shows as F (sRGB): its fog colour, which three.js mixed in after tone mapping, as a
## colour Godot can mix in before. Newton's method on three channels
static func scene_for(F: Vector3, e: float) -> Vector3:
	var L := Vector3(0.02, 0.02, 0.02)
	for it in 60:
		var y := display(L, e); var r := y - F
		if maxf(absf(r.x), maxf(absf(r.y), absf(r.z))) < 1e-7: break
		var cols: Array[Vector3] = []
		for k in 3:
			var d := maxf(L[k] * 1e-4, 1e-7); var L2 := L; L2[k] += d
			cols.push_back((display(L2, e) - y) / d)
		var J := Basis(cols[0], cols[1], cols[2])   # columns: d(display)/d(channel)
		var dx := Vector3.ZERO
		if absf(J.determinant()) > 1e-12: dx = J.inverse() * (-r)
		else:   # a channel pinned at black or white (a colour past what the screen shows): step each channel on its own
			for k in 3: dx[k] = -r[k] / J[k][k] if absf(J[k][k]) > 1e-9 else 0.0
		L = Vector3(maxf(1e-6, L.x + dx.x), maxf(1e-6, L.y + dx.y), maxf(1e-6, L.z + dx.z))
	return L

## the ALBEDO a compatibility-renderer shader turns into the linear colour L: it decodes sRGB with a cubic, not the true curve
static func albedo_of(L: Vector3) -> Vector3:
	if fplus: return L   # (Forward+ takes ALBEDO as it is)
	return Vector3(_poly_inv(L.x), _poly_inv(L.y), _poly_inv(L.z))
## the vertex colour a see-through speck's material decodes into the linear colour L: Forward+'s SEE_SHADER decodes its
## vertex colours with the true sRGB curve (so they are encoded with it here; given L as it is, it was decoded twice and the
## specks came out darker), the compatibility renderer's own material with the cubic albedo_of inverts
static func vcol_of(L: Vector3) -> Vector3:
	if fplus: return Vector3(_srgb(maxf(L.x, 0.0)), _srgb(maxf(L.y, 0.0)), _srgb(maxf(L.z, 0.0)))
	return albedo_of(L)
static func _poly_inv(v: float) -> float:
	var s := pow(maxf(v, 0.0), 1.0 / 2.2)
	for i in 8:
		var f := s * (s * (s * 0.305306011 + 0.682171111) + 0.012522878) - v
		s -= f / (s * (s * 0.915918033 + 1.364342222) + 0.012522878)
	return maxf(s, 0.0)
## the scene colour Godot's tone mapping and encoding turn into the screen colour s (needs a uniform float exposure): for
## shaders that write what a three.js ShaderMaterial writes, untoned. (AoView's layer carries its own copy.)
const UNSHOW_GLSL := """
const float FA = 0.0245786; const float FB = 0.000090537; const float FC = 0.983729; const float FD = 0.432951; const float FE = 0.238081;
const mat3 RRT = mat3(vec3(0.59719 * 1.8, 0.35458 * 1.8, 0.04823 * 1.8), vec3(0.07600 * 1.8, 0.90834 * 1.8, 0.01566 * 1.8), vec3(0.02840 * 1.8, 0.13383 * 1.8, 0.83777 * 1.8));
const mat3 ODT = mat3(vec3(1.60475, -0.53108, -0.07367), vec3(-0.10208, 1.10813, -0.00605), vec3(-0.00327, -0.07276, 1.07602));
vec3 unshow(vec3 s) {
	vec3 t = pow((max(s, vec3(0.0)) + 0.055) / 1.055, vec3(2.4)) * inverse(ODT);
	t = min(t, vec3(1.0));
	vec3 a = FC * t - 1.0, b = FD * t - FA, c = FE * t + FB;
	vec3 v = (-b - sqrt(max(b * b - 4.0 * a * c, vec3(0.0)))) / (2.0 * a);
	return max(v * inverse(RRT), vec3(0.0)) / exposure;
}
"""
## what a three.js MeshBasicMaterial with toneMapped: false puts on the screen: its map (decoded) times its colour, untoned.
## Godot tone maps every material here, so the colour is taken back through the tone mapping first. Solid ones mark the
## stencil so the moon's shadow layer leaves them be (they take no light, so they lose none in shadow)
const UNTONED := """
shader_type spatial;
%s
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, %s cull_back, fog_disabled, shadows_disabled;
#else
render_mode unshaded, %s cull_back, fog_disabled, shadows_disabled;
#endif
%s
uniform sampler2D tex : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec3 mul = vec3(1.0); uniform float opacity = 1.0; uniform float exposure = 1.0; uniform vec2 uv_scale = vec2(1.0);
%s
%s
%s
vec3 dec(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec3 enc(vec3 l) { l = clamp(l, 0.0, 1.0); return mix(l * 12.92, 1.055 * pow(l, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), l)); }
void fragment() {
	vec4 t = texture(tex, UV * uv_scale);
#ifdef SEE_FPLUS
	vec4 s = shown(enc(dec(t.rgb) * mul), clamp(t.a * opacity, 0.0, 1.0), SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#else
	ALBEDO = albedo_of(unshow(enc(dec(t.rgb) * mul)));
	%s
#endif
}
"""
static var _untoned := {}
static func untoned(mul: Color, map: Texture2D = null, exposure := 1.0, opacity := 1.0, add := false, two_sided := false) -> ShaderMaterial:
	var see := opacity < 1.0 or add
	var key := "%s%s%s" % [see, add, two_sided]
	if not _untoned.has(key):
		var sh := Shader.new()
		var modes := ("blend_add, " if add else "blend_mix, ") + ("depth_draw_never, " if see else "") + ("cull_disabled, " if two_sided else "")
		# (Forward+: a see-through one adds the light that shows it, or is mixed in, as three.js mixes it: SHOWN_GLSL)
		var fmodes := ((("blend_add, " if add else "blend_mix, ") + "depth_draw_never, ") if see else "blend_mix, ") + ("cull_disabled, " if two_sided else "")
		var defs := ("#define SEE\n#if CURRENT_RENDERER != RENDERER_COMPATIBILITY\n#define SEE_FPLUS\n#endif\n" + ("#define SHOWN_ADD\n" if add else "")) if see else ""
		sh.code = (UNTONED % [defs, modes, fmodes, "" if see else "stencil_mode write, compare_always, 2;", ALBEDO_GLSL, UNSHOW_GLSL, SHOWN_GLSL if see else "", "ALPHA = t.a * opacity;" if see else ""]).replace("cull_disabled,  cull_back", "cull_disabled")
		_untoned[key] = sh
	var m := ShaderMaterial.new(); m.shader = _untoned[key]
	m.set_shader_parameter("mul", Vector3(mul.r, mul.g, mul.b)); m.set_shader_parameter("exposure", exposure); m.set_shader_parameter("opacity", opacity)
	if map: m.set_shader_parameter("tex", map)
	return m

const ALBEDO_GLSL := """
vec3 albedo_of(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 s = pow(max(c, vec3(0.0)), vec3(0.4545));
	for (int i = 0; i < 4; i++) {
		vec3 f = s * (s * (s * 0.305306011 + 0.682171111) + 0.012522878) - c;
		s -= f / (s * (s * 0.915918033 + 1.364342222) + 0.012522878);
	}
	return max(s, vec3(0.0));
#else
	return max(c, vec3(0.0));   // (Forward+ takes ALBEDO as it is)
#endif
}
// a depth buffer value as the z of normalized device coordinates: -1..1 in OpenGL, 0..1 in Vulkan and D3D12
float ndc_z(float d) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return d * 2.0 - 1.0;
#else
	return d;
#endif
}
"""

## the browser game's sky dome (a sphere 380 m round the middle, no fog), in scene colours like the original's shader.
## On Forward+ it is solid, drawn with the world, so the picture the see-through layers read (SHOWN_GLSL) has the sky in it;
## the fog layer knows it by its distance from the middle (SKY_R) and leaves it be
const SKY_R := 370.0
static func sky_shader() -> Shader:
	var sh := Shader.new()
	sh.code = "shader_type spatial;\n#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\nrender_mode unshaded, fog_disabled, cull_front, depth_draw_never, shadows_disabled;\n" \
		+ "#else\nrender_mode unshaded, fog_disabled, cull_front, shadows_disabled;\n#endif\n" \
		+ "uniform vec3 horizon; uniform vec3 zenith; uniform vec3 glow;\nvarying vec3 dir;\n" + ALBEDO_GLSL \
		+ "void vertex() { dir = VERTEX; }\nvoid fragment() {\n\tfloat h = normalize(dir).y; vec3 c = mix(horizon, zenith, smoothstep(0.0, 0.6, h));\n" \
		+ "\tc += glow * exp(-max(h, 0.0) * 12.0) * smoothstep(-0.08, 0.0, h);\n\tALBEDO = albedo_of(c);\n#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\n\tALPHA = 1.0;\n#endif\n}\n"
	return sh

## the fog over solid things, from the depth buffer: three.js r128's FogExp2 on the view depth, mixed over the finished
## picture. The colour given is the scene colour that tone maps to the fog colour, so the blend lands on it exactly
static func fog_shader() -> Shader:
	var sh := Shader.new()
	sh.code = FOG_SHADER % UNSHOW_GLSL
	return sh
## (compatibility: col, the scene colour that tone maps to the fog colour, blended over the finished picture. Forward+ blends
## before its tone mapping, so there the layer reads the picture, mixes the fog colour into it as shown on the screen, as
## three.js did, and hands back the light that shows the mix: disp is the fog colour on the screen)
const FOG_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 col; uniform float density; uniform vec3 disp; uniform float exposure = 1.0;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
%s
vec3 show(vec3 l) {
	vec3 x = max(l * exposure, vec3(0.0)) * RRT;
	vec3 y = clamp(((x * (x + FA) - FB) / (x * (FC * x + FD) + FE)) * ODT, 0.0, 1.0);
	return mix(y * 12.92, 1.055 * pow(y, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), y));
}
#endif
void vertex() { POSITION = vec4(VERTEX.xy, 0.0, 1.0); }
void fragment() {
	float d = texture(depth_tex, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d * 2.0 - 1.0, 1.0);
#else
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
#endif
	float z = -v.z / v.w;
	float f = d <= 0.000001 ? 0.0 : 1.0 - exp(-density * density * z * z);   // (depth is reversed: 0 is nothing drawn)
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = col; ALPHA = f;
#else
	if (length((INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz) > 370.0) f = 0.0;   // the sky dome, solid here (Gfx.SKY_R): no fog
	if (f <= 0.0) discard;
	ALBEDO = unshow(mix(show(texture(screen_tex, SCREEN_UV).rgb), disp, f)); ALPHA = 1.0;
#endif
}
"""

# ---------------- Forward+: see-through things mixed as shown ----------------
## Forward+ (the computer's game) blends see-through things into the picture in linear light, before its tone mapping;
## three.js, and the compatibility renderer with it, blends the colours as shown, after it: a glow added to the night sky
## stays a glow there, where linear light makes it a wide lit haze. So on Forward+ a see-through layer reads the picture
## under it (the solid world and the sky, copied before the see-through pass, with the fog layer's fog laid over the world
## as that layer lays it) and adds the light that makes the picture show what three.js shows: the colour shown underneath
## plus this layer's colour as shown (SHOWN_ADD), or mixed with it. Blended this way on top of what is really there, so
## layers over layers still add up. The compatibility renderer compiles none of it. World sets the globals for each stage
## (set_view_globals); they are declared in project.godot
const SHOWN_GLSL := """
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
uniform sampler2D sh_screen : hint_screen_texture, filter_nearest;
uniform sampler2D sh_depth : hint_depth_texture, filter_nearest;
global uniform float yard_exposure;
global uniform float yard_tone_k;
global uniform float yard_fog_density;
global uniform vec3 yard_fog_disp;
global uniform vec3 yard_fog_scene;
global uniform float yard_fog_end;
const mat3 SH_RRT = mat3(vec3(0.59719 * 1.8, 0.35458 * 1.8, 0.04823 * 1.8), vec3(0.07600 * 1.8, 0.90834 * 1.8, 0.01566 * 1.8), vec3(0.02840 * 1.8, 0.13383 * 1.8, 0.83777 * 1.8));
const mat3 SH_ODT = mat3(vec3(1.60475, -0.53108, -0.07367), vec3(-0.10208, 1.10813, -0.00605), vec3(-0.00327, -0.07276, 1.07602));
// (their inverses, worked out once)
const mat3 SH_RRT_INV = mat3(vec3(0.980411651, -0.375432043, -0.0494240521), vec3(-0.08168214, 0.644584173, -0.0073464776), vec3(-0.0201871278, -0.090242465, 0.665985148));
const mat3 SH_ODT_INV = mat3(vec3(0.643038249, 0.311186752, 0.0457754574), vec3(0.0592686904, 0.931436487, 0.00929491568), vec3(0.00596190125, 0.0639290157, 0.930118384));
// a scene colour as the screen shows it (Godot's ACES, divided by its white, then sRGB), and back
vec3 sh_show(vec3 l) {
	vec3 x = max(l * yard_exposure, vec3(0.0)) * SH_RRT;
	vec3 y = clamp(((x * (x + 0.0245786) - 0.000090537) / (x * (0.983729 * x + 0.432951) + 0.238081)) * SH_ODT * yard_tone_k, 0.0, 1.0);
	return mix(y * 12.92, 1.055 * pow(y, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), y));
}
vec3 sh_unshow(vec3 s) {
	s = clamp(s, 0.0, 1.0);
	vec3 t = clamp(mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)) / yard_tone_k * SH_ODT_INV, 0.0, 1.0);
	vec3 a = 0.983729 * t - 1.0, b = 0.432951 * t - 0.0245786, c = 0.238081 * t + 0.000090537;
	return max(((-b - sqrt(max(b * b - 4.0 * a * c, vec3(0.0)))) / (2.0 * a)) * SH_RRT_INV, vec3(0.0)) / yard_exposure;
}
// Godot's own fog on a see-through thing at this distance, as the compatibility renderer lays it (World sets it to the
// colour that tone maps to the browser game's fog)
vec3 sh_fog(vec3 l, float far_m) { return mix(l, yard_fog_scene, smoothstep(0.0, yard_fog_end, far_m)); }
// what the screen shows under this pixel when the see-through things come: the solid world and the sky, and the fog layer's
// fog over the world (not the sky dome, past Gfx.SKY_R from the middle)
vec3 sh_under(vec2 suv, mat4 ipm, mat4 iv) {
	vec3 b = sh_show(texture(sh_screen, suv).rgb);
	float d = texture(sh_depth, suv).r;
	if (d > 0.000001) {
		vec4 v = ipm * vec4(suv * 2.0 - 1.0, d, 1.0); vec3 p = v.xyz / v.w;
		if (length((iv * vec4(p, 1.0)).xyz) < 370.0) b = mix(b, yard_fog_disp, 1.0 - exp(-yard_fog_density * yard_fog_density * p.z * p.z));
	}
	return b;
}
// what a layer of screen colour c at alpha a writes (ALBEDO .rgb, ALPHA .a). Added on the screen (SHOWN_ADD, blend_add):
// the light that makes the picture under it show plus c * a, at alpha 1. Mixed over it (blend_mix, 1.78.0): a colour and
// how much of it. The colour is the point of the line from the light under it through the light that shows the mix
// nearest the layer's own colour as light (cs), kept within 15% of cs; the alpha is the one that lands nearest the mix
// (least squares, each channel weighed by the light there). Over the picture under it that shows what three.js shows, or
// close (the colour leaves the line only where the line passes far from cs); and a layer over layers only mixes toward
// a colour near its own, as three.js's do. Until 1.77.1 a mixed layer added the difference as well, worked out from the
// picture under all of them: over a picture lit far past white (a wall lit by the muzzle), a few overlapping puffs took
// away more red and green than there was, and left blue and black blotches (the owner's report, 1.78.0)
vec4 shown(vec3 c, float a, vec2 suv, mat4 ipm, mat4 iv) {
	vec3 B = sh_under(suv, ipm, iv);
#ifdef SHOWN_ADD
	return vec4(sh_unshow(min(B + c * a, vec3(1.0))) - sh_unshow(B), 1.0);
#else
	vec3 lb = sh_unshow(B);
	vec3 ld = sh_unshow(mix(B, c, a));
	vec3 cs = sh_unshow(c);
	vec3 d = ld - lb;
	float dd = dot(d, d);
	float u = dd > 1e-10 ? max(dot(cs - lb, d) / dd, 1.0) : 1.0 / max(a, 0.001);
	vec3 t = clamp(lb + u * d, cs * 0.85, cs * 1.15 + 0.004);
	vec3 w = 1.0 / (lb + ld + 0.02); w *= w;
	vec3 e = lb - t;
	float den = dot(w, e * e);
	return vec4(t, den > 1e-12 ? clamp(dot(w, (lb - ld) * e) / den, 0.0, 1.0) : a);
#endif
}
#endif
"""
## the globals SHOWN_GLSL reads, for the stage being built: the tone mapping's exposure and white (k = 1 / Godot's ACES of the
## white), the fog layer's density and colour as shown, and Godot's fog on see-through things (colour, end)
static func set_view_globals(exposure_v: float, white: float, fog_density: float, fog_disp: Vector3, fog_scene: Vector3, fog_end: float) -> void:
	for kv: Array in [["yard_exposure", exposure_v], ["yard_tone_k", tone_k(white)], ["yard_fog_density", fog_density], ["yard_fog_disp", fog_disp], ["yard_fog_scene", fog_scene], ["yard_fog_end", fog_end]]:
		RenderingServer.global_shader_parameter_set(kv[0], kv[1])
## what Godot's ACES multiplies by after its curve for this white (1 / the curve at the white): 1.0 at TONE_WHITE
static func tone_k(white: float) -> float:
	var w := white * 1.8
	return (w * (0.983729 * w + 0.432951) + 0.238081) / (w * (w + 0.0245786) - 0.000090537)

## a see-through unshaded material (a three.js MeshBasicMaterial with transparent or additive blending) for the renderer
## in use: the material itself on the compatibility renderer; on Forward+ a shader with the same colour, picture, vertex
## colours, billboard and fog that mixes it in as shown (SHOWN_GLSL). Call it once the material is set up; change its
## colour later with tint() and set_alpha(), which take either kind
const SEE_SHADER := """
shader_type spatial;
render_mode unshaded, %s, depth_draw_never, %s, fog_disabled, shadows_disabled%s;
%s
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec3 uv_scale = vec3(1.0); uniform vec3 uv_offset = vec3(0.0);
%s
varying float dist;
void vertex() {
	UV = UV * uv_scale.xy + uv_offset.xy;
#ifdef BILLBOARD
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(MAIN_CAM_INV_VIEW_MATRIX[0], MAIN_CAM_INV_VIEW_MATRIX[1], MAIN_CAM_INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
#ifdef KEEP_SCALE
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
#endif
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
#endif
	dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}
void fragment() {
	vec4 c = albedo;
#ifdef TEX
	c *= texture(tex, UV);
#endif
#ifdef VCOL
	c *= vec4(mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), COLOR.rgb)), COLOR.a);
#endif
	if (c.a <= 0.0) discard;
	vec3 l = c.rgb;
#ifdef FOG
	l = sh_fog(l, dist);
#endif
	vec4 s = shown(sh_show(l), min(c.a, 1.0), SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
}
"""
static var _see := {}
static func see_through(m: BaseMaterial3D) -> Material:
	if not fplus: return m
	var add := m.blend_mode == BaseMaterial3D.BLEND_MODE_ADD; var tex := m.albedo_texture != null; var vc := m.vertex_color_use_as_albedo
	var bb := m.billboard_mode == BaseMaterial3D.BILLBOARD_ENABLED; var keep := bb and m.billboard_keep_scale; var fog := not m.disable_fog
	var cull: String = ["cull_back", "cull_front", "cull_disabled"][m.cull_mode]; var notest := m.no_depth_test
	var key := "%s%s%s%s%s%s%s%s" % [add, tex, vc, bb, keep, fog, cull, notest]
	if not _see.has(key):
		var defs := ""
		for d: Array in [[add, "SHOWN_ADD"], [tex, "TEX"], [vc, "VCOL"], [bb, "BILLBOARD"], [keep, "KEEP_SCALE"], [fog, "FOG"]]:
			if d[0]: defs += "#define %s\n" % d[1]
		var sh := Shader.new(); sh.code = SEE_SHADER % ["blend_add" if add else "blend_mix", cull, ", depth_test_disabled" if notest else "", defs, SHOWN_GLSL]
		_see[key] = sh
	var s := ShaderMaterial.new(); s.shader = _see[key]; s.render_priority = m.render_priority
	s.set_shader_parameter("albedo", m.albedo_color); s.set_shader_parameter("uv_scale", m.uv1_scale); s.set_shader_parameter("uv_offset", m.uv1_offset)
	if tex: s.set_shader_parameter("tex", m.albedo_texture)
	return s
## a see-through material's colour, or its alpha alone, whichever kind see_through() gave
static func tint(m: Material, c: Color) -> void:
	if m is BaseMaterial3D: (m as BaseMaterial3D).albedo_color = c
	elif m is ShaderMaterial: (m as ShaderMaterial).set_shader_parameter("albedo", c)
static func get_tint(m: Material) -> Color:
	if m is BaseMaterial3D: return (m as BaseMaterial3D).albedo_color
	if m is ShaderMaterial: return (m as ShaderMaterial).get_shader_parameter("albedo")
	return Color.WHITE
static func set_alpha(m: Material, a: float) -> void:
	var c := get_tint(m); c.a = a; tint(m, c)

## three.js's MeshStandardMaterial lights with Lambert's diffuse; and solid things take their fog from World's fog layer
static func three_like(n: GeometryInstance3D) -> void:
	if n.material_override: _three_mat(n.material_override)
	var mesh: Mesh = null
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D; mesh = mi.mesh
		for i in mi.get_surface_override_material_count():
			var m := mi.get_surface_override_material(i)
			if m: _three_mat(m)
	elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh: mesh = (n as MultiMeshInstance3D).multimesh.mesh
	if mesh:
		for i in mesh.get_surface_count():
			var m := mesh.surface_get_material(i)
			if m: _three_mat(m)
static func _three_mat(m: Material) -> void:
	if m is BaseMaterial3D and not m.has_meta("three"):
		var b := m as BaseMaterial3D; b.set_meta("three", true)
		b.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
		# a vertex colour here is a screen colour: the compatibility renderer reads every one so, Forward+ only with the flag
		# (set where the materials are made; this catches the rest, the toy room's among them)
		if b.vertex_color_use_as_albedo: b.vertex_color_is_srgb = true
		if b.transparency in [BaseMaterial3D.TRANSPARENCY_DISABLED, BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR, BaseMaterial3D.TRANSPARENCY_ALPHA_HASH] \
				and b.blend_mode == BaseMaterial3D.BLEND_MODE_MIX:
			b.disable_fog = true
	if m.next_pass: _three_mat(m.next_pass)

## something the browser game drew with fog: false that is solid: it goes in after the fog layer, still hidden by the world
static func backdrop(m: BaseMaterial3D, prio := PRIO_BACKDROP) -> BaseMaterial3D:
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS; m.render_priority = prio; m.disable_fog = true
	return m

## a box textured as three.js's BoxGeometry is: the whole picture on every face, upright seen from outside (Godot's BoxMesh
## spreads one picture over all six faces, a sixth each)
static func box(size: Vector3) -> ArrayMesh:
	var h := size / 2.0
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uvs := PackedVector2Array(); var idx := PackedInt32Array()
	# normal, right (u), up (image top), as three.js lays them out
	for f: Array in [[Vector3.RIGHT, Vector3.FORWARD, Vector3.UP], [Vector3.LEFT, Vector3.BACK, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.FORWARD],
			[Vector3.DOWN, Vector3.RIGHT, Vector3.BACK], [Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.FORWARD, Vector3.LEFT, Vector3.UP]]:
		var n: Vector3 = f[0]; var r: Vector3 = f[1]; var t: Vector3 = f[2]
		var c := n * h; var rr := r * h; var tt := t * h
		var o := vs.size()
		vs.append_array([c - rr + tt, c + rr + tt, c - rr - tt, c + rr - tt])
		for k in 4: ns.push_back(n)
		uvs.append_array([Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)])
		idx.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_TEX_UV] = uvs; a[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

## text drawn into a picture as a canvas fillText draws it: the font at px pixels, aligned "left", "center" or "right" on x,
## y the baseline ("alphabetic") or the middle of the em box ("middle"); glyphs come from the font's own glyph cache
static func text(img: Image, s: String, font: FontFile, px: int, x: float, y: float, align := "left", baseline := "alphabetic", col := Color.WHITE, outline := 0, outline_col := Color.BLACK) -> void:
	if outline > 0: _text(img, s, font, px, x, y, align, baseline, outline_col, outline)   # (stroked first, as a strokeText then fillText)
	_text(img, s, font, px, x, y, align, baseline, col, 0)
static func _text(img: Image, s: String, font: FontFile, px: int, x: float, y: float, align: String, baseline: String, col: Color, outline: int) -> void:
	var size := Vector2i(px, outline)
	var glyphs := []; var width := 0.0
	for i in s.length():
		var gi := font.get_glyph_index(px, s.unicode_at(i), 0)
		font.render_glyph(0, size, gi)
		glyphs.push_back([gi, width]); width += font.get_glyph_advance(0, px, gi).x   # (an outline does not move the pen)
	var x0 := x - (width if align == "right" else (width / 2.0 if align == "center" else 0.0))
	var by := y + ((font.get_ascent(px) - font.get_descent(px)) / 2.0 if baseline == "middle" else 0.0)
	var atlases := {}
	for g: Array in glyphs:
		var gi: int = g[0]; var ti := font.get_glyph_texture_idx(0, size, gi)
		if ti < 0: continue
		if not atlases.has(ti): atlases[ti] = font.get_texture_image(0, size, ti)
		var atlas: Image = atlases[ti]
		if atlas == null: continue
		var r := font.get_glyph_uv_rect(0, size, gi); var off := font.get_glyph_offset(0, size, gi)
		var gx := int(round(x0 + float(g[1]) + off.x)); var gy := int(round(by + off.y))
		for yy in int(r.size.y):
			var py := gy + yy
			if py < 0 or py >= img.get_height(): continue
			for xx in int(r.size.x):
				var pxx := gx + xx
				if pxx < 0 or pxx >= img.get_width(): continue
				var a := atlas.get_pixel(int(r.position.x) + xx, int(r.position.y) + yy).a * col.a
				if a <= 0.0: continue
				var under := img.get_pixel(pxx, py)
				# source-over, as a canvas composites: colour and coverage both
				var oa := a + under.a * (1.0 - a)
				var oc := (Color(col.r, col.g, col.b) * a + Color(under.r, under.g, under.b) * under.a * (1.0 - a)) / maxf(oa, 1e-6)
				img.set_pixel(pxx, py, Color(oc.r, oc.g, oc.b, oa))
````

### scripts/moonshadow.gd

````gdscript
class_name MoonShadow
extends SubViewport
## The browser game's moon shadow: a three.js directional light with a soft (PCF-soft) shadow map over a box 80 m across
## that follows the player, cast only by what it marks castShadow and taken only by what it marks receiveShadow.
## Godot's compatibility renderer draws a shadowed light in a pass of its own, tone maps that pass alone and adds it in
## sRGB, which brightens what the moon lights and darkens what it barely lights. So the moon here is an ordinary light in
## the main pass, and its shadow is made from this picture: the depth of every caster seen from the moon, packed into
## colour; World's shadow layer then takes the moon's share of the light back out wherever the picture says it is blocked.

const CASTER := 11      # render layer of what casts a moon shadow
const ENCODE := 20      # render layer of the quad that packs this picture's depth into colour (seen by no other camera)
const BOX := 80.0       # the shadow box, as the browser game's (left -40 .. right 40, near 1, far 160)

var cam: Camera3D
var _quad: MeshInstance3D

const ENCODE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
%s
void vertex() { POSITION = vec4(VERTEX.xy, 0.0, 1.0); }
void fragment() {
	// the compatibility renderer keeps depth reversed (1 at the near plane, 0 behind everything): stored as 0 near, 1 far
	float d = min(1.0 - texture(depth_tex, SCREEN_UV).r, 0.99999);
	vec3 enc = fract(d * vec3(1.0, 255.0, 65025.0));
	enc -= enc.yzz * vec3(1.0 / 255.0, 1.0 / 255.0, 0.0);
	// the bytes pass through the tone mapper (linear here) and Godot's sRGB encode on the way out: send what comes back as them
	ALBEDO = albedo_of(pow((enc + 0.055) / 1.055, vec3(2.4))); ALPHA = 1.0;
}
"""

func setup(map_size: int) -> void:
	size = Vector2i(map_size, map_size); render_target_update_mode = SubViewport.UPDATE_ALWAYS
	msaa_3d = Viewport.MSAA_DISABLED; debug_draw = Viewport.DEBUG_DRAW_UNSHADED; transparent_bg = false; positional_shadow_atlas_size = 0
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.WHITE
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; env.tonemap_exposure = 1.0
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = BOX; cam.near = 1.0; cam.far = 160.0
	cam.cull_mask = (1 << (CASTER - 1)) | (1 << (ENCODE - 1)); cam.environment = env; add_child(cam); cam.current = true
	var sh := Shader.new(); sh.code = ENCODE_SHADER % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = sh
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	_quad = MeshInstance3D.new(); _quad.mesh = q; _quad.material_override = m; _quad.layers = 1 << (ENCODE - 1)
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _quad.extra_cull_margin = 16384.0; cam.add_child(_quad); _quad.position = Vector3(0, 0, -2)

## as the browser game's updateWorld: the box centred on the player, snapped to its texels, the moon sunOff away
func place(px: float, pz: float, off: Array) -> void:
	var texel := BOX / size.x; var sx := roundf(px / texel) * texel; var sz := roundf(pz / texel) * texel
	var from := Vector3(sx + off[0], off[1], sz + off[2]); var to := Vector3(sx, 0, sz)
	cam.look_at_from_position(from, to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.FORWARD)

## world to the picture's clip space
func world_to_clip() -> Projection:
	return cam.get_camera_projection() * Projection(cam.global_transform.affine_inverse())

## mark a drawn thing (and everything under it) as casting the moon's shadow, or not
## what takes no moon shadow marks its pixels (the stencil), and the shadow layer passes them by: people, animals, robots
## and loot, which in the browser game cast shadows but do not receive them. Solid materials only
const UNSHADOWED := 2   # (the shadow layer's shader names the same number)
const GRASS := 3        # the savanna's tall grass cards: no shadow on them either, and the occlusion leaves their blades be (AoView names it too)
const HAND := 4         # the gun in your hands (GunModels): the occlusion leaves it be, as the browser game draws it after that (AoView names it too)
static func no_receive(n: Node) -> void:
	if not (n is GeometryInstance3D): return
	var g := n as GeometryInstance3D; var mats: Array = [g.material_override]
	if g is MeshInstance3D:
		var mi := g as MeshInstance3D
		for i in mi.get_surface_override_material_count(): mats.push_back(mi.get_surface_override_material(i))
		if mi.mesh:
			for i in mi.mesh.get_surface_count(): mats.push_back(mi.mesh.surface_get_material(i))
	for m in mats:
		if m is BaseMaterial3D and (m as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			var b := m as BaseMaterial3D
			b.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM; b.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
			b.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS; b.stencil_reference = UNSHADOWED
			if Gfx.fplus: b.disable_receive_shadows = true   # (Forward+ draws the moon's own shadow: the same rule, said to it)

## the browser game's grass tufts take no shadow, and its occlusion pass marks their blades (src/03b_gfx.js tag): both from this mark
static func grass(m: BaseMaterial3D) -> void:
	m.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM; m.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
	m.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS; m.stencil_reference = GRASS
	if Gfx.fplus: m.disable_receive_shadows = true

## a solid material of the gun in your hands: marked, so the occlusion passes it by wherever it is (not only nearer than a
## set distance, which also left a wall you stood against without its occlusion); the moon's shadow layer passes it by too
static func hand(m: BaseMaterial3D) -> void:
	if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: return
	m.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM; m.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
	m.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS; m.stencil_reference = HAND

static func caster(n: Node, on := true) -> void:
	if n is VisualInstance3D: (n as VisualInstance3D).set_layer_mask_value(CASTER, on)
	for c in n.get_children(): caster(c, on)

## the shadow layer, over the main picture: where the picture above says the moon is blocked, the moon's share of the
## light comes back out of the colour. The light a surface took is worked out as the browser game lights it (hemisphere,
## moon, the six lamps), from its place and slope read off the depth buffer; the colour is undone through Godot's ACES to
## the light it was lit with, scaled, and tone mapped again on the way out
const LAYER_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
stencil_mode read, compare_greater, 2;   // (passes where 2 is greater than the mark: neither no-shadow (2), grass (3) nor the gun in hand (4))
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform sampler2D shadow_map : filter_nearest;
uniform mat4 shadow_clip;
uniform float map_size = 2048.0;
uniform float flip = 0.0;
uniform vec3 moon_dir; uniform vec3 moon_col;
uniform vec3 hemi_sky; uniform vec3 hemi_ground;
uniform vec4 lamp_pos[6]; uniform vec3 lamp_col;
uniform float lamp_range = 26.75; uniform float lamp_atten = 0.82;
uniform float exposure = 1.0;
uniform float bias = 0.0006; uniform float normal_bias = 0.03;
%s
%s
vec3 view_at(vec2 uv, mat4 ipm) {
	float d = texture(depth_tex, uv).r;
	vec4 v = ipm * vec4(uv * 2.0 - 1.0, ndc_z(d), 1.0);
	return v.xyz / v.w;
}
float stored(vec2 uv) { return dot(texture(shadow_map, vec2(uv.x, mix(uv.y, 1.0 - uv.y, flip))).rgb, vec3(1.0, 1.0 / 255.0, 1.0 / 65025.0)); }
float lit(vec2 uv, float z) { return step(z, stored(uv)); }
void vertex() { POSITION = vec4(VERTEX.xy, 0.0, 1.0); }
// the colour to lay over this pixel, or alpha 0 to leave it (the fragment function cannot return early)
vec4 shade(vec2 suv, vec2 vsize, mat4 ipm, mat4 iv) {
	float d0 = texture(depth_tex, suv).r;
	if (d0 <= 0.000001) return vec4(0.0);   // nothing drawn here (depth is reversed: 0 is behind everything)
	vec2 px = 1.0 / vsize;
	vec3 P = view_at(suv, ipm);
	if (-P.z < 0.9) return vec4(0.0);   // the gun in hand: lit apart in the browser game, never in the moon's shadow
	// the surface's slope from its neighbours' depth, the nearer of the two on each side (as the browser game's AO)
	vec3 pr = view_at(suv + vec2(px.x, 0.0), ipm) - P, pl = P - view_at(suv - vec2(px.x, 0.0), ipm);
	vec3 pu = view_at(suv + vec2(0.0, px.y), ipm) - P, pd = P - view_at(suv - vec2(0.0, px.y), ipm);
	vec3 nv = normalize(cross(abs(pr.z) < abs(pl.z) ? pr : pl, abs(pu.z) < abs(pd.z) ? pu : pd));
	if (dot(nv, -P) < 0.0) nv = -nv;
	vec3 n = normalize(mat3(iv) * nv);
	vec3 p = (iv * vec4(P, 1.0)).xyz;
	float nl = max(dot(n, moon_dir), 0.0);
	if (nl <= 0.0) return vec4(0.0);
	vec4 sc = shadow_clip * vec4(p + n * normal_bias, 1.0); sc.xyz /= sc.w;
	vec2 uv = sc.xy * 0.5 + 0.5; float z = sc.z * 0.5 + 0.5 - bias;
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 || z > 1.0) return vec4(0.0);
	// three.js r128's PCF-soft: sixteen taps over three texels, the outer ones weighted by where the point falls
	float t = 1.0 / map_size; vec2 f = fract(uv * map_size + 0.5); uv -= f * t;
	float v = (lit(uv, z) + lit(uv + vec2(t, 0.0), z) + lit(uv + vec2(0.0, t), z) + lit(uv + vec2(t), z)
		+ mix(lit(uv + vec2(-t, 0.0), z), lit(uv + vec2(2.0 * t, 0.0), z), f.x) + mix(lit(uv + vec2(-t, t), z), lit(uv + vec2(2.0 * t, t), z), f.x)
		+ mix(lit(uv + vec2(0.0, -t), z), lit(uv + vec2(0.0, 2.0 * t), z), f.y) + mix(lit(uv + vec2(t, -t), z), lit(uv + vec2(t, 2.0 * t), z), f.y)
		+ mix(mix(lit(uv + vec2(-t, -t), z), lit(uv + vec2(2.0 * t, -t), z), f.x), mix(lit(uv + vec2(-t, 2.0 * t), z), lit(uv + vec2(2.0 * t, 2.0 * t), z), f.x), f.y)) / 9.0;
	if (v >= 0.999) return vec4(0.0);
	vec3 H = mix(hemi_ground, hemi_sky, 0.5 * n.y + 0.5);
	vec3 Li = vec3(0.0);
	for (int i = 0; i < 6; i++) {
		vec3 l = lamp_pos[i].xyz - p; float dl = length(l);
		float nd = dl / lamp_range; nd *= nd; nd *= nd; nd = max(1.0 - nd, 0.0); nd *= nd;
		Li += lamp_col * lamp_pos[i].w * nd * pow(max(dl, 0.0001), -lamp_atten) * max(dot(n, l / max(dl, 0.0001)), 0.0);
	}
	vec3 M = moon_col * nl;
	vec3 base = H + Li;
	// the moon's gloss (three.js GGX, as Godot's directional light at gloss 1.0), reckoned for a rough dielectric
	// (roughness 0.9, as most of what lies in the yard) and taken at half, which is what matches the browser game's shadows
	// on its asphalt seen low along the ground: it goes out whole in the shadow, the diffuse light only by the moon's share
	vec3 V = normalize(iv[3].xyz - p); vec3 Hh = normalize(moon_dir + V);
	float nvw = max(dot(n, V), 1e-4), nh = max(dot(n, Hh), 0.0), lh = max(dot(moon_dir, Hh), 0.0);
	float a2 = 0.6561; float dd = nh * nh * (a2 - 1.0) + 1.0; float Dg = a2 / (3.14159265 * dd * dd);
	float Vg = 0.5 / max(nl * sqrt(a2 + (1.0 - a2) * nvw * nvw) + nvw * sqrt(a2 + (1.0 - a2) * nl * nl), 1e-5);
	float Fr = 0.04 + 0.96 * exp2((-5.55473 * lh - 6.98316) * lh);
	vec3 X = unshow(texture(screen_tex, suv).rgb);
	vec3 S = min(0.5 * moon_col * 3.14159265 * nl * Fr * Vg * Dg, X * 0.8);
	return vec4((X - S) * (base + v * M) / max(base + M, vec3(1e-5)) + v * S, 1.0);
}
void fragment() {
	vec4 r = shade(SCREEN_UV, VIEWPORT_SIZE, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	if (r.a <= 0.0) discard;
	ALBEDO = albedo_of(r.rgb); ALPHA = 1.0;
}
"""
````

### scripts/aoview.gd

````gdscript
class_name AoView
extends SubViewport
## The browser game's ambient occlusion on a computer at its two top quality levels (src/03b_gfx.js occlusion; here from
## the ladder's 높음 +3 up, since 1.71.1 split the step to 매우 높음): a
## half-size depth picture of the solid world, twelve taps round each point in a spiral turned by a per-pixel noise,
## then blurred along depth and multiplied into the finished picture before the gun is drawn. Here the half-size
## picture is this viewport's, seen by a camera that follows the main one, and the occlusion it works out (with its
## depth, packed beside it) is blurred and multiplied in by World's AO layer. Phones go without, as there.

const LAYER := 17       # the quad that works the occlusion out, seen by this viewport's camera only (render layers run 1 to 20)
const SOLID := (1 << 0) | (1 << (MoonShadow.CASTER - 1))   # what it sees besides: the world (not the gun in hand)

var cam: Camera3D
var mat: ShaderMaterial
var _quad: MeshInstance3D

const SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float radius = 0.85; uniform float intensity = 1.3; uniform float bias = 0.012;
uniform float max_dist = 42.0; uniform float max_px = 48.0;
%s
vec3 vpos(vec2 uv, mat4 ipm) { float d = texture(depth_tex, uv).r; vec4 c = ipm * vec4(uv * 2.0 - 1.0, ndc_z(d), 1.0); return c.xyz / c.w; }
// the occlusion and the distance, as the browser game's aoMat (depth is reversed here: 0 is nothing drawn)
vec2 occl(vec2 suv, vec2 vsize, vec2 fc, mat4 ipm, mat4 pm) {
	if (texture(depth_tex, suv).r <= 0.000001) return vec2(1.0, 499.0);
	vec3 P = vpos(suv, ipm); float dist = -P.z;
	if (dist > max_dist) return vec2(1.0, dist);
	vec2 tx = 1.0 / vsize;
	vec3 pr = vpos(suv + vec2(tx.x, 0.0), ipm) - P, pl = P - vpos(suv - vec2(tx.x, 0.0), ipm);
	vec3 pu = vpos(suv + vec2(0.0, tx.y), ipm) - P, pd = P - vpos(suv - vec2(0.0, tx.y), ipm);
	vec3 N = normalize(cross(abs(pr.z) < abs(pl.z) ? pr : pl, abs(pu.z) < abs(pd.z) ? pu : pd));
	if (dot(N, -P) < 0.0) N = -N;
	float rpx = min(max_px, radius * pm[1][1] * 0.5 * vsize.y / dist), r2 = radius * radius, sum = 0.0;
	float phi = 6.2831853 * fract(52.9829189 * fract(dot(fc, vec2(0.06711056, 0.00583715))));
	for (int i = 0; i < 12; i++) {
		float a = (float(i) + 0.5) / 12.0, ang = a * 6.2831853 * 7.0 + phi;
		vec2 uv = suv + vec2(cos(ang), sin(ang)) * (a * rpx) * tx;
		if (texture(depth_tex, uv).r <= 0.000001) continue;
		vec3 v = vpos(uv, ipm) - P; float vv = dot(v, v), vn = dot(v, N);
		float f = max(r2 - vv, 0.0);
		sum += f * f * f * max((vn - bias) / (0.01 + vv), 0.0);
	}
	float A = max(0.0, 1.0 - sum * intensity / pow(radius, 6.0) * (5.0 / 12.0));
	return vec2(mix(1.0, A, smoothstep(max_dist, max_dist * 0.6, dist)), dist);
}
void vertex() { POSITION = vec4(VERTEX.xy, 0.0, 1.0); }
void fragment() {
	vec2 o = occl(SCREEN_UV, VIEWPORT_SIZE, FRAGCOORD.xy, INV_PROJECTION_MATRIX, PROJECTION_MATRIX);
	// the occlusion in red, the distance (to 500 m) in green and blue; sent so that the bytes come back as these
	float d = clamp(o.y / 500.0, 0.0, 0.99998); float hi = floor(d * 255.0) / 255.0;
	vec3 enc = vec3(o.x, hi, (d - hi) * 255.0);
	ALBEDO = albedo_of(pow((clamp(enc, 0.0, 1.0) + 0.055) / 1.055, vec3(2.4))); ALPHA = 1.0;
}
"""

func setup() -> void:
	render_target_update_mode = SubViewport.UPDATE_ALWAYS; msaa_3d = Viewport.MSAA_DISABLED; debug_draw = Viewport.DEBUG_DRAW_UNSHADED
	transparent_bg = false; positional_shadow_atlas_size = 0
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.WHITE
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; env.tonemap_exposure = 1.0
	cam = Camera3D.new(); cam.cull_mask = SOLID | (1 << (LAYER - 1)); cam.environment = env; add_child(cam); cam.current = true
	mat = ShaderMaterial.new(); var sh := Shader.new(); sh.code = SHADER % Gfx.ALBEDO_GLSL; mat.shader = sh
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	_quad = MeshInstance3D.new(); _quad.mesh = q; _quad.material_override = mat; _quad.layers = 1 << (LAYER - 1)
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _quad.extra_cull_margin = 16384.0; cam.add_child(_quad); _quad.position = Vector3(0, 0, -1)

## the browser game's aoBlur: seven taps along a line, weighed by distance from the middle and by how near in depth each
## is; run across (into blur_h) and then down (into blur_v), each a half-size picture of its own drawn after this one
const BLUR_SHADER := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D src : filter_nearest, repeat_disable;
uniform vec2 dir;
float dist_of(vec3 e) { return (e.g + e.b / 255.0) * 500.0; }
void fragment() {
	vec3 c0 = texture(src, UV).rgb; float zc = dist_of(c0); float sum = 0.0; float ws = 0.0;
	for (int i = -3; i <= 3; i++) {
		vec3 c = texture(src, UV + dir * float(i)).rgb; float z = dist_of(c);
		float w = exp(-float(i * i) / 8.0) * max(0.0, 1.0 - abs(z - zc) / (0.04 * zc + 0.08));
		sum += c.r * w; ws += w;
	}
	COLOR = vec4(ws > 0.0 ? sum / ws : 1.0, c0.g, c0.b, 1.0);   // (the depth goes on beside it for the next pass)
}
"""
var blur_h: SubViewport; var blur_v: SubViewport
var _bh: ShaderMaterial; var _bv: ShaderMaterial
## the two blur pictures, put beside this one (after it, so they are drawn after it each frame)
func make_blur(parent: Node) -> void:
	var sh := Shader.new(); sh.code = BLUR_SHADER
	for k in 2:
		var vp := SubViewport.new(); vp.transparent_bg = false; vp.disable_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.size = Vector2i(2, 2)
		var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("src", get_texture() if k == 0 else blur_h.get_texture())
		var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = m; vp.add_child(r); parent.add_child(vp)
		if k == 0: blur_h = vp; _bh = m
		else: blur_v = vp; _bv = m
func blur_on(on: bool) -> void:
	var mode := SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	render_target_update_mode = mode
	if blur_h: blur_h.render_target_update_mode = mode; blur_v.render_target_update_mode = mode

## follow the main camera, at half the window's size, as the browser game's half-size depth pass
func follow(main_cam: Camera3D, window: Vector2i) -> void:
	var s := Vector2i(maxi(1, window.x / 2), maxi(1, window.y / 2))
	if size != s:
		size = s
		if blur_h:
			blur_h.size = s; blur_v.size = s; _bh.set_shader_parameter("dir", Vector2(1.0 / s.x, 0.0)); _bv.set_shader_parameter("dir", Vector2(0.0, 1.0 / s.y))
	cam.global_transform = main_cam.global_transform; cam.fov = main_cam.fov; cam.near = main_cam.near; cam.far = main_cam.far; cam.keep_aspect = main_cam.keep_aspect

## the browser game's Post.tune for the occlusion: daylight and the white lab reach a little further and press less
func tune(style: Dictionary) -> float:
	var day: bool = style.get("day", false) or style.get("lab", false)
	mat.set_shader_parameter("radius", 1.0 if day else 0.85); mat.set_shader_parameter("intensity", 1.2 if day else 1.3)
	return 0.85 if day else 0.9   # how strongly it is multiplied in

## the layer that lays it over the main picture, as the browser game's aoMul: the blurred occlusion, enlarged smoothly from
## its half size, multiplied into the finished colours
const APPLY_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
stencil_mode read, compare_greater, 3;   // (passes where 3 is greater than the mark: the savanna's grass blades, MoonShadow.GRASS, are left unshaded as there, and the gun in hand, MoonShadow.HAND)
uniform sampler2D ao_tex : filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float strength = 0.9; uniform float flip = 0.0; uniform float exposure = 1.0;   // (screen to screen: the same way up)
uniform float ao_gamma = 2.2;
%s
%s
float apply(vec2 suv, mat4 ipm, mat4 iv) {
	float d0 = texture(depth_tex, suv).r;
	if (d0 <= 0.000001) return 1.0;
	vec4 v = ipm * vec4(suv * 2.0 - 1.0, ndc_z(d0), 1.0);
	if (length((iv * vec4(v.xyz / v.w, 1.0)).xyz) > 370.0) return 1.0;   // the sky dome (solid on Forward+, Gfx.SKY_R)
	vec2 uv = vec2(suv.x, mix(suv.y, 1.0 - suv.y, flip));
	return mix(1.0, texture(ao_tex, uv).r, strength);
}
void vertex() { POSITION = vec4(VERTEX.xy, 0.0, 1.0); }
void fragment() {
	float m = apply(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	if (m >= 0.999) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(unshow(vec3(m))); ALPHA = 1.0;   // tone mapped on the way out, it comes to m itself: the multiplier
#else
	ALBEDO = vec3(pow(m, ao_gamma)); ALPHA = 1.0;   // (Forward+ multiplies the light before tone mapping: m on the screen is about m^gamma of the light)
#endif
}
"""
````

### scripts/grade.gd

````gdscript
class_name Grade
extends CanvasLayer
## The browser game's finishing pass on a computer (src/03b_gfx.js Post), worked as it works it: from the 3D picture
## (Picture) the bright parts are picked (a soft knee), blurred down five halvings and added back up, one picture each
## (each drawn after the one it reads, so all in the same frame), then over the picture: the bloom, a touch more
## saturation, a vignette and a little dither, at the picture's own size, and shown on the window over the bare picture.
## Phones and the two lowest quality levels go without, as there.

const BRIGHT := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D tex : filter_linear, repeat_disable;
uniform vec2 texel; uniform float threshold = 0.76; uniform float knee = 0.14;
vec3 tap(vec2 uv, vec2 o) { return texture(tex, uv + o * texel).rgb; }
void fragment() {
	vec3 c = (tap(UV, vec2(-1.0, -1.0)) + tap(UV, vec2(1.0, -1.0)) + tap(UV, vec2(-1.0, 1.0)) + tap(UV, vec2(1.0, 1.0))) * 0.25;
	float br = max(c.r, max(c.g, c.b));
	float s = clamp(br - threshold + knee, 0.0, 2.0 * knee); s = s * s / (4.0 * knee + 1e-4);
	COLOR = vec4(c * max(s, br - threshold) / max(br, 1e-4), 1.0);
}
"""
const DOWN := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D tex : filter_linear, repeat_disable;
uniform vec2 texel;
void fragment() {
	vec3 s = texture(tex, UV).rgb * 4.0;
	s += texture(tex, UV - texel).rgb + texture(tex, UV + texel).rgb;
	s += texture(tex, UV + vec2(texel.x, -texel.y)).rgb + texture(tex, UV + vec2(-texel.x, texel.y)).rgb;
	COLOR = vec4(s * 0.125, 1.0);
}
"""
## the way back up: the smaller picture spread over this one's texels and added to what this level already holds (the
## browser game draws it with additive blending into the same picture)
const UP := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D tex : filter_linear, repeat_disable;
uniform sampler2D base : filter_linear, repeat_disable;
uniform vec2 texel;
void fragment() {
	vec3 s = texture(tex, UV + vec2(-2.0 * texel.x, 0.0)).rgb + texture(tex, UV + vec2(2.0 * texel.x, 0.0)).rgb
	       + texture(tex, UV + vec2(0.0, -2.0 * texel.y)).rgb + texture(tex, UV + vec2(0.0, 2.0 * texel.y)).rgb;
	s += (texture(tex, UV - texel).rgb + texture(tex, UV + texel).rgb
	    + texture(tex, UV + vec2(texel.x, -texel.y)).rgb + texture(tex, UV + vec2(-texel.x, texel.y)).rgb) * 2.0;
	COLOR = vec4(texture(base, UV).rgb + s / 12.0, 1.0);
}
"""
const FINAL := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : filter_linear, repeat_disable;
uniform sampler2D bloom : filter_linear, repeat_disable;
uniform float strength = 0.55; uniform float vig = 0.6; uniform float sat = 1.07;
void fragment() {
	vec3 c = texture(scene, UV).rgb + texture(bloom, UV).rgb * strength;
	float l = dot(c, vec3(0.299, 0.587, 0.114)); c = mix(vec3(l), c, sat);
	vec2 q = UV - 0.5; c *= clamp(1.0 - dot(q, q) * vig, 0.0, 1.0);
	c += (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0;
	COLOR = vec4(c, 1.0);
}
"""
const N_MIP := 5

var source: SubViewport = null   # the 3D picture (Picture.scene_vp)
var mips: Array[SubViewport] = []   # the bright pass, then four halvings
var ups: Array[SubViewport] = []    # back up: ups[i] is level i with everything below added in (ups[0] is the bloom)
var final_vp: SubViewport
var mat_bright: ShaderMaterial; var mat_final: ShaderMaterial
var _mats_down: Array[ShaderMaterial] = []; var _mats_up: Array[ShaderMaterial] = []
var show: TextureRect
var _size := Vector2i.ZERO

var allowed := true   # phones go without (main sets this)
var level_post := true   # the computer's quality ladder runs it from level 2 up (main sets this)

func _ready() -> void:
	layer = -1   # over the bare 3D picture, under every screen and the HUD
	visibility_changed.connect(_on_visible)

func _pass(code: String, src: Texture2D) -> Array:
	var vp := SubViewport.new(); vp.disable_3d = true; vp.transparent_bg = false; vp.size = Vector2i(2, 2)
	var m := ShaderMaterial.new(); var sh := Shader.new(); sh.code = code; m.shader = sh
	if src != null: m.set_shader_parameter("tex", src)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = m; vp.add_child(r); add_child(vp)
	return [vp, m]

## the passes, each made after the one it reads (so it is drawn after it): bright, four downs, four ups, the final
func attach(src: SubViewport) -> void:
	source = src
	var q := _pass(BRIGHT, src.get_texture()); mips.push_back(q[0]); mat_bright = q[1]
	for i in range(1, N_MIP):
		q = _pass(DOWN, mips[i - 1].get_texture()); mips.push_back(q[0]); _mats_down.push_back(q[1])
	ups.resize(N_MIP); ups[N_MIP - 1] = mips[N_MIP - 1]
	_mats_up.resize(N_MIP)
	for i in range(N_MIP - 1, 0, -1):   # level i-1 gets level i (already brought up) added in
		q = _pass(UP, ups[i].get_texture()); (q[1] as ShaderMaterial).set_shader_parameter("base", mips[i - 1].get_texture())
		ups[i - 1] = q[0]; _mats_up[i - 1] = q[1]
	q = _pass(FINAL, null); final_vp = q[0]; mat_final = q[1]
	mat_final.set_shader_parameter("scene", src.get_texture()); mat_final.set_shader_parameter("bloom", ups[0].get_texture())
	show = TextureRect.new(); show.set_anchors_preset(Control.PRESET_FULL_RECT); show.mouse_filter = Control.MOUSE_FILTER_IGNORE
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; show.stretch_mode = TextureRect.STRETCH_SCALE; show.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	show.texture = final_vp.get_texture(); add_child(show)
	RenderingServer.frame_pre_draw.connect(_sync); _on_visible()

func _exit_tree() -> void:   # (the server's signal outlives this node: let go of it)
	if RenderingServer.frame_pre_draw.is_connected(_sync): RenderingServer.frame_pre_draw.disconnect(_sync)

## the browser game's Post size(): the bright pass at half the picture's size, each next level half that
func _sync() -> void:
	if source == null or not visible: return
	var w := source.size
	if w == _size: return
	_size = w; final_vp.size = w
	mat_bright.set_shader_parameter("texel", Vector2(1.0 / w.x, 1.0 / w.y))
	var m := w
	for i in N_MIP:
		m = Vector2i(maxi(1, m.x >> 1), maxi(1, m.y >> 1)); mips[i].size = m
		if i > 0: ups[i - 1].size = mips[i - 1].size
	for i in range(1, N_MIP): _mats_down[i - 1].set_shader_parameter("texel", Vector2(1.0 / mips[i - 1].size.x, 1.0 / mips[i - 1].size.y))
	for i in range(1, N_MIP): _mats_up[i - 1].set_shader_parameter("texel", Vector2(0.5 / mips[i].size.x, 0.5 / mips[i].size.y))

## off, the passes stop too
func _on_visible() -> void:
	var mode := SubViewport.UPDATE_ALWAYS if visible else SubViewport.UPDATE_DISABLED
	for vp: SubViewport in mips + ups + ([final_vp] if final_vp else []):
		if vp != null: vp.render_target_update_mode = mode
	if visible: _size = Vector2i.ZERO; _sync()

## the browser game's Post.tune: daylight and the white lab bloom less and darken the corners less. Stage 5, this port's
## own room, keeps the light it was made with: no finishing pass
func tune(style: Dictionary) -> void:
	visible = allowed and level_post and not style.get("toy", false)
	var day: bool = style.get("day", false) or style.get("lab", false)
	if mat_bright:
		mat_bright.set_shader_parameter("threshold", 0.9 if day else 0.76); mat_bright.set_shader_parameter("knee", 0.08 if day else 0.14)
	if mat_final:
		mat_final.set_shader_parameter("strength", 0.3 if day else 0.55); mat_final.set_shader_parameter("vig", 0.4 if day else 0.6)
		mat_final.set_shader_parameter("sat", 1.04 if day else 1.07)
	_tuned = {"threshold": 0.9 if day else 0.76, "knee": 0.08 if day else 0.14, "strength": 0.3 if day else 0.55, "vig": 0.4 if day else 0.6, "sat": 1.04 if day else 1.07}
var _tuned := {}
````

### scripts/picture.gd

````gdscript
class_name Picture
extends CanvasLayer
## The 3D picture. The browser game draws its world into a picture of its own (a four times multisampled render target
## on a computer), works its finishing pass from that picture, and only then shows it on the page. So here the world is
## drawn into this SubViewport (sharing the window's world, by a camera that follows the main one right before each
## frame is drawn), at the size the quality ladder asks (its pixel ratio of the page), and shown under everything on the
## window, smoothly enlarged as a browser enlarges its canvas. The finishing pass (Grade) reads the same picture.
## The window itself draws no 3D: the occlusion and the moon's shadow pictures, made before this one, feed it.

var scene_vp: SubViewport
var scene_cam: Camera3D
var follow: Camera3D           # the main camera
var share := 1.0               # the picture's size as a share of the window's (pixel ratio over the screen's)
const MAX_W := 3840.0          # a picture drawn finer than the window (the computer's top levels) is at most this wide
var show: TextureRect

func _ready() -> void:
	layer = -2   # under the finishing pass (-1) and every screen
	scene_vp = SubViewport.new(); scene_vp.name = "Scene"; scene_vp.own_world_3d = false; scene_vp.transparent_bg = false
	scene_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; scene_vp.size = Vector2i(2, 2)
	scene_vp.world_3d = get_viewport().find_world_3d()
	scene_cam = Camera3D.new(); scene_cam.name = "Camera"; scene_vp.add_child(scene_cam); add_child(scene_vp)
	scene_cam.current = true
	show = TextureRect.new(); show.set_anchors_preset(Control.PRESET_FULL_RECT); show.mouse_filter = Control.MOUSE_FILTER_IGNORE
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; show.stretch_mode = TextureRect.STRETCH_SCALE; show.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	show.texture = scene_vp.get_texture(); add_child(show)
	RenderingServer.frame_pre_draw.connect(_sync)

func _exit_tree() -> void:   # (the server's signal outlives this node: let go of it)
	if RenderingServer.frame_pre_draw.is_connected(_sync): RenderingServer.frame_pre_draw.disconnect(_sync)

## multisampling: four times on a computer, none on a phone (the browser game's antialias: !isTouch)
func set_msaa(m: Viewport.MSAA) -> void:
	scene_vp.msaa_3d = m

## a share above 1 (finer than the window) only as far as MAX_W pixels wide, and never below the window's own size for it
static func fine_share(s: float, width: float) -> float:
	return minf(s, maxf(1.0, MAX_W / maxf(width, 1.0))) if s > 1.0 else s
## the picture's size in pixels
func render_size() -> Vector2i:
	return scene_vp.size

## right before the frame is drawn: the camera where the main one is (after everything has moved it), the size the window
## and the ladder ask
func _sync() -> void:
	if follow == null or not is_instance_valid(follow): return
	var win := Vector2(get_viewport().size); var s := fine_share(share, win.x)
	var want := Vector2i(maxi(1, roundi(win.x * s)), maxi(1, roundi(win.y * s)))
	if scene_vp.size != want: scene_vp.size = want
	scene_cam.global_transform = follow.global_transform; scene_cam.fov = follow.fov; scene_cam.near = follow.near; scene_cam.far = follow.far
	scene_cam.cull_mask = follow.cull_mask; scene_cam.keep_aspect = follow.keep_aspect; scene_cam.projection = follow.projection
	scene_cam.h_offset = follow.h_offset; scene_cam.v_offset = follow.v_offset; scene_cam.environment = follow.environment; scene_cam.attributes = follow.attributes
````

## 6. 진짜 게임과 견준 결과

같은 다섯 시점을 1280 × 720으로 찍어 견줬어요. 진짜 게임은 1.81.0을 HUD·적·아이템·효과를 숨기고 같은 카메라 자리에 둔 것이고, 화질은 모두 최고예요. 컴퓨터에 그래픽 카드가 없어 CPU로 그렸어요(Mesa llvmpipe/lavapipe).

**배치.** 충돌 상자 195개의 자리·크기·종류와 더해지는 순서가 셋(진짜 게임, Godot 독립 프로젝트, HTML)에서 모두 같아요(나무 40, 쇠 128, 콘크리트 27). 가로등 16개와 컨테이너 번호도 같아요.

**밝기**(0~255, 화면 평균)와 **차이**(3 px로 흐리게 한 뒤 밝기 차이의 평균; 0이면 똑같음):

| 시점 | 게임 Compat. | 독립 Compat. | 차이 | 게임 Forward+ | 독립 Forward+ | 차이 | HTML | HTML과 게임 Compat.의 차이 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 출발 자리 | 34.4 | 34.1 | 2.52 | 35.9 | 35.4 | 2.38 | 35.2 | 3.95 |
| 남쪽 길 | 25.5 | 25.4 | 1.04 | 26.6 | 26.6 | 1.09 | 26.7 | 2.77 |
| 부두와 배 | 23.1 | 23.0 | 1.69 | 23.4 | 23.5 | 1.51 | 22.5 | 3.43 |
| 크레인 | 41.6 | 41.8 | 0.86 | 42.7 | 42.8 | 0.77 | 40.3 | 4.27 |
| 위에서 | 36.2 | 35.6 | 1.65 | 35.6 | 35.4 | 1.54 | 34.0 | 7.60 |

- Godot 독립 프로젝트는 진짜 게임과 0.8~2.5만큼 달라요. 남는 차이는 게임 코드가 씨앗 없이 뽑는 꾸밈(아스팔트 얼룩, 녹, 하늘의 건물, 창, 별, 상자의 기울기) 때문이에요.
- 참고로 진짜 게임끼리도 Forward+와 Compatibility는 2.0~3.2만큼 달라요.
- HTML은 2.8~7.6만큼 달라요. 그만큼 더 다른 까닭은 둘이에요.
  - 하늘의 건물 실루엣이 무작위예요. "위에서" 시점은 이것이 화면을 많이 차지해서 차이가 가장 커요.
  - 보통 모니터에서는 최고도 1배로 그려요. 게임 컴퓨터판은 2배로 그려 줄여요.

**HTML 보기 프로그램 시험 23개**(헤드리스 Chromium, 모두 통과):
- 컴퓨터: W로 북쪽 이동, 끌어서 돌기, 단추로 시점 바꾸기, G로 화질 한 바퀴, 6번 지도에서 안개 걷힘, 오류 없음.
- 600 × 400, 420 × 640, 휴대폰 915 × 412: 글과 단추가 창 안, 단추 7개 모두 44 px 이상, 서로 겹치지 않음.
- 휴대폰 터치: 보통으로 시작, 왼쪽 끌기로 앞으로, 오른쪽 끌기로 돌기.
- cdnjs가 막혀도 다음 CDN에서 r128을 받고, 글꼴이 막혀도 그려짐.

**md에서 꺼낸 코드.** 이 파일의 4절과 5절에서 코드를 그대로 꺼내 만든 HTML과 Godot 프로젝트는 원본 파일과 바이트까지 같고, Godot 프로젝트는 여섯 시점을 원본과 픽셀 차이 0으로 그렸어요.

**그리는 양**(HTML, 출발 자리, 최고): 그리기 호출 272번, 삼각형 26,902개.

## 7. 한계

- **무작위 꾸밈**: 게임 코드는 바닥·벽·컨테이너 텍스처의 얼룩, 하늘의 건물과 창, 별, 상자의 기울기를 씨앗 없는 난수로 뽑아요. 그래서 게임을 켤 때마다 조금씩 달라요. 배치(무엇이 어디에)는 씨앗이 있어 늘 같아요. 두 보기 프로그램은 꾸밈에도 고정 씨앗(20261217)을 줘서 열 때마다 같은 그림이지만, 게임의 그림과 꾸밈까지 같지는 않아요.
- **게임플레이 없음**: 적, 플레이어의 몸(벽에 부딪히기, 점프), 총, 소리, 음악, HUD는 넣지 않았어요. 충돌 상자 목록(`Phys.colliders`, HTML의 `viewer.layout()`)은 있어서 걷기를 더할 수는 있어요.
- **HTML의 화면 배율**: 브라우저판처럼 기기의 픽셀 비율을 넘지 않아요. 보통 모니터에서는 최고 화질도 1배로 그려서, 2배로 그리는 Godot 컴퓨터판보다 가는 선과 점(별, 창)이 조금 거칠고 밝아 보여요.
- **두 렌더러**: Godot의 Forward+(컴퓨터)와 Compatibility(웹·휴대폰)는 게임에서도 조금 다르게 그려요. 달 그림자를 만드는 방법이 달라서 그림자 가장자리가 가장 많이 달라요.
- **확인한 환경**: 그래픽 카드 없는 리눅스(Mesa llvmpipe/lavapipe), Godot 4.7, Chromium. 실제 그래픽 카드나 휴대폰에서는 직접 돌려 보지 않았어요.
- **만든 때의 코드**: 게임 1.81.0의 코드로 만들었어요. 게임 코드가 바뀌어도 이 파일은 저절로 따라 바뀌지 않아요.
