# 할아버지 만들기 (1.100.0)

스테이지 1의 할아버지 조직원(`godot/scripts/elderart.gd`의 `ElderArt`)이 쓰는 메시 셋과 안경알, 그림 둘을 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/elder/`에 들어 있습니다. 모양이나 칠을 고칠 때만 씁니다.

- 몸 비율, 옷과 무늬, 총은 이 판의 주인이 준 그림 넷(앞, 옆, 뒤, 위)과 영상에서 쟀습니다. 옷의 색과 무늬는 앞·옆·뒤 그림을 몸에 비춰 칠했습니다.
- **얼굴은 그림에서 가져오지 않았습니다.** 그림의 할아버지가 축제 사진에 찍힌 실제 사람을 닮은 듯해서, 얼굴은 MakeHuman의 값들을 섞은 지어낸 노인입니다(`fit.py`). 그림의 얼굴은 칠에도 쓰지 않습니다(`bake.py`의 `face`).
- 바탕이 되는 사람 메시, 그 모양을 바꾸는 값(target), 뼈의 몫은 MakeHuman의 자료이고 CC0(누구나 자유롭게)입니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다.

## 돌리기

그림은 저장소에 없습니다(이 판의 주인의 것). `build/elder/photos/`에 `front.png`, `side.jpg`, `back.jpg`로 넣습니다. 숫자들은 그 그림들의 픽셀에서 잰 것이라 다른 그림으로는 안 됩니다. MakeHuman의 자료는 `build/elder/mh/`에 받습니다(그 저장소의 a8bc2d5에서 `makehuman/data`의 `3dobjs`, `targets`, `rigs`만 있으면 됩니다).

```bash
git clone --filter=blob:none --no-checkout https://github.com/makehumancommunity/makehuman build/elder/mh && git -C build/elder/mh sparse-checkout set --no-cone /LICENSE.ASSETS.md /makehuman/data/3dobjs /makehuman/data/targets /makehuman/data/rigs && git -C build/elder/mh checkout a8bc2d5
```

```bash
uv venv build/elder/venv && uv pip install --python build/elder/venv/bin/python numpy==1.26.4 scipy opencv-python-headless numba xatlas trimesh embreex meshoptimizer==0.2.30a0 bpy==4.5.18
```

```bash
PY=$PWD/build/elder/venv/bin/python GODOT=godot ./tools/elder/build.sh
```

3분쯤 걸립니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 칠만 고쳤으면 `./tools/elder/build.sh paint`). 자리는 환경 변수로 바꿉니다: `ELDER_PHOTOS`, `ELDER_MH`, `ELDER_WORK`.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| drape | `human.py` `fit.py` `masks.py` `garment.py` `drape.py` | 바탕 메시를 그림의 키와 살집으로 맞추고, 한텐과 반바지의 옷본을 떠서 블렌더의 천 시뮬레이션으로 입힙니다. 옷본이나 어깨·팔 관절을 고쳤을 때만 다시 합니다 |
| build | `bones.py` `cloth.py` `gear.py` `build.py` | 뼈 43개의 자리와 몫, 머리카락·머리띠·안경·권총·지카타비, 그림의 윤곽에 맞춘 머리와 종아리. 모든 조각을 모아 펼치고 그림 한 장에 놓습니다 |
| paint | `rast_e.py` `bake.py` | 그림 셋을 몸에 비춰 옷을 칠하고(그림 속 그늘은 반으로), 그림에 없는 곳과 얼굴·살갗·머리카락·신발은 그려서 칠합니다. 어깨로 넘어가는 흰 줄 둘은 곧게 다시 그립니다. 결 그림(기울기 둘과 그늘)도 여기서 나옵니다 |
| paint | `lods.py` | 거리마다의 메시 셋과 안경알(`elder.bin`) |
| game | `pictures.py` `pack.gd` | 그림을 webp로, 메시를 Godot의 `.res`로. 뼈의 자리는 `godot/scripts/elderbones.gd`로 |

손이나 권총을 고쳤으면 `hold.py`를 돌립니다(이 폴더에서, build와 paint 뒤에). 왼손이 오른손과 총을 감싸는 자리를 찾아 `elderart.gd`의 `HOLD_` 상수 일곱을 찍어 줍니다.

그림 둘의 `.import`(손실 압축, 밉맵)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌). 새로 받은 저장소에서도 같은 설정으로 들어가야 하기 때문입니다.

눈으로 볼 때: `look.py`(칠한 모델을 여러 쪽에서; 블렌더의 Cycles라 창이 없어도 됨). 그림은 `build/elder/out/`에 남습니다. `view.py`는 그것이 쓰는 카메라와 재질, `place.py`는 자리입니다.

## 틀

+z가 앞, +x가 할아버지의 왼쪽, y가 위(m). 키 1.84 m(머리카락까지)이고, 권총은 진짜 오른손(−x)에 있습니다. 뼈의 차례와 자리(`godot/scripts/elderbones.gd`)는 `lods.py`가 만드는 파일이라 손으로 고치지 않습니다.
