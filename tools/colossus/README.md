# 시체 거인 만들기 ((다음 버전))

스테이지 2-2의 보스(`godot/scripts/colossusart.gd`의 `ColossusArt`)가 쓰는 메시와 그림을 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/colossus/colossus.res` 한 파일에 들어 있습니다. 모양이나 칠을 고칠 때만 씁니다.

- 몸의 비율, 붙은 좀비들의 자리, 살의 결은 이 판의 주인이 준 그림 일곱 장(앞, 옆, 뒤, 팔 벌린 자세, 도시 속의 모습)을 보고 쟀습니다. **그림은 재기만 했고, 칠은 모두 지어낸 것**입니다(`paint.py`). 그래서 그림이 없어도 다시 만들 수 있습니다.
- **얼굴은 누구의 얼굴도 아닙니다.** 붙은 좀비 여덟 얼굴과 거인의 머리는 MakeHuman의 값들을 섞어 지어냈습니다(`folk.py`).
- 바탕이 되는 사람 메시와 그 모양을 바꾸는 값(target), 뼈는 MakeHuman의 자료이고 CC0(누구나 자유롭게)입니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다.

## 돌리기

MakeHuman의 자료를 `build/colossus/mh/`에 받습니다(그 저장소의 a8bc2d5에서 `makehuman/data`의 `3dobjs`, `targets`, `rigs`만 있으면 됩니다. `tools/elder`의 것과 같아서 이미 받았으면 `COLOSSUS_MH`로 그 자리를 적어도 됩니다).

```bash
git clone --filter=blob:none --no-checkout https://github.com/makehumancommunity/makehuman build/colossus/mh && git -C build/colossus/mh sparse-checkout set --no-cone /LICENSE.ASSETS.md /makehuman/data/3dobjs /makehuman/data/targets /makehuman/data/rigs && git -C build/colossus/mh checkout a8bc2d5
```

```bash
uv venv --python 3.11 build/colossus/venv311 && uv pip install --python build/colossus/venv311/bin/python numpy==1.26.4 scipy opencv-python-headless==4.11.0.86 numba xatlas trimesh embreex meshoptimizer==0.2.30a0 zstandard pillow
```

```bash
PY=$PWD/build/colossus/venv311/bin/python GODOT=godot ./tools/colossus/build.sh
```

6분쯤 걸리고 메모리를 8 GB쯤, 디스크를 3 GB쯤 씁니다. 뒤의 것만 다시 하려면 어디부터인지 적고, 어디까지인지도 적을 수 있습니다(예: 칠만 고쳤으면 `./tools/colossus/build.sh paint`, 피부 메시만 다시 뜨면 `./tools/colossus/build.sh low unfold`). 자리는 환경 변수로 바꿉니다: `COLOSSUS_WORK`, `COLOSSUS_MH`, `COLOSSUS_PHOTOS`.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| form | `human.py` `giant.py` `clay.py` `form.py` | 근육질 사람의 뼈를 그림의 비율로 옮긴 몸(T자세에서 12 m)에 혹, 어깨, 술통 같은 가슴, 머리의 둥근 지붕과 입을 찰흙(거리장)으로 붙입니다 |
| grow | `folk.py` `grow.py` | 누가 어디에 돋아 있는지: 몸 101개, 머리 200개, 팔 362개의 자리와 방향. 손으로 놓은 것과 씨앗으로 뿌린 것(늘 같음) |
| sinew | `sinew.py` | 근육의 결을 따라 온몸을 감는 힘줄 다발과 그 사이의 구멍, 손으로 놓은 목과 뺨과 등뼈의 다발 |
| sculpt | `sculpt.py` | 위의 것을 모두 한 피부로 깎습니다(조각: 삼각형 1천만 개, 1.2 cm 격자) |
| low | `low.py` | 게임이 입는 피부: 구멍으로 들어가지 않는 천을 씌워 삼각형 12만 9,754개로 줄이고, 점마다 뼈 43개의 몫을 정합니다 |
| unfold | `unfold.py` | 피부를 잘라 펼칩니다(얼굴은 크게) |
| fine, texels | `bake.py` | 조각의 우묵함과 볼록함, 그림의 점마다 조각의 어느 자리인지(4096 × 4096) |
| paint | `paint.py` | 색(죽은 살, 창백하고 푸르고 멍든 얼룩, 구멍 속의 날고기, 핏줄, 피, 때)과 잔결(기울기 둘과 그늘) |
| pieces | `pieces.py` | 움직이는 머리 여덟과 팔 여섯, 거리마다 셋씩(그림 2048 × 2048 하나를 나눠 씀) |
| pack | `threads.py` `pack.py` | 겨드랑이·턱·배에 늘어진 살과 침, 거리마다의 피부 셋, 뼈의 자리. 모두 한 덩어리로 |
| game | `pictures.py` `pack.gd` | 그림을 webp로, 모두를 Godot의 `colossus.res`로. 뼈의 자리는 `godot/scripts/colossusbones.gd`로(손으로 고치지 않음) |

눈으로 볼 때: `look.py`의 함수(조각이나 피부를 스튜디오 빛으로 그림; 창이 없어도 됨). 그림은 `build/colossus/out/`에 남습니다.

## 게임 안에서

- 피부는 메시 하나(가까이 143,614개, 45 m부터 5만 개, 75 m부터 2만 개)이고, 머리 200개와 돋은 팔 가운데 움직이는 171개는 따로 두 메시입니다. 셰이더가 머리와 팔을 하나하나 제 목과 어깨에서 돌립니다. 그래서 `roar`라는 수 하나로 온몸의 입이 벌어지고 팔이 솟습니다. 가까이에서 모두 339,839개입니다.
- 그림 다섯을 webp 그대로 담아(가져오기 사본 없음) 저장소와 내려받는 크기를 줄였습니다. 휴대폰은 절반 크기로 씁니다.
- 소리는 `tools/make_colossus_sounds.py`가 만듭니다.

## 틀

+z가 앞, +x가 거인의 왼쪽, y가 위(m). 모델은 팔을 반쯤 내린 자세로 만들고, 게임에서 1.3배로 키웁니다(`Colossus.SIZE`, 키 16 m쯤).
