# 코뿔소 만들기 (1.98.0)

스테이지 3·3-1·3-2의 코뿔소(`godot/scripts/rhinoart.gd`의 `RhinoArt`)가 쓰는 메시 셋과 그림 둘을 이 판의 주인이 준 사진 다섯 장(옆, 앞, 뒤, 위, 아래)에서 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/rhino/`에 들어 있습니다. 모양이나 피부를 고칠 때만 씁니다.

## 돌리기

사진은 저장소에 없습니다(이 판의 주인의 것). `build/rhino/photos/`에 `side.png`, `front.png`, `back.png`, `top.png`, `underside.png`로 넣습니다. 숫자들은 그 사진들의 픽셀에서 잰 것이라 다른 사진으로는 안 됩니다.

```bash
uv venv build/rhino/venv && uv pip install --python build/rhino/venv/bin/python numpy==1.26.4 scipy opencv-python-headless numba scikit-image embreex meshoptimizer==0.2.30a0 bpy==4.5.18
```

```bash
PY=$PWD/build/rhino/venv/bin/python GODOT=godot ./tools/rhino/build.sh
```

3분 반쯤 걸리고, 같은 사진이면 같은 파일이 나옵니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 피부의 색만 고쳤으면 `./tools/rhino/build.sh blend`). 자리는 환경 변수로 바꿉니다: `RHINO_PHOTOS`, `RHINO_WORK`.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| masks | `masks.py` | 사진마다 동물만 오려냅니다 |
| body | `shape.py` `relief.py` `mouth.py` `body.py` | 옆 사진의 윤곽을 앞·뒤·위에서 잰 폭으로 부풀리고(겹조화 보간), 사진 위에 곡선으로 그린 주름과 근육을 얹고, 다리·뿔·귀·꼬리·입을 거리함수로 합쳐 4 mm 격자에서 겉면을 뽑습니다 |
| half | `half.py` | 왼쪽 반만 남겨 거리함수의 겉면에 정확히 붙입니다(오른쪽은 끝에서 거울로) |
| weights | `bones.py` `weights.py` | 뼈 42개의 자리와, 겉면을 따라 번지게 한 뼈의 몫. `pose.py`로 굽혀 봅니다 |
| low | `low.py` | 가까이서 볼 메시: 머리와 발은 촘촘하게, 배는 성기게 |
| uv | `uv.py` | 눈에 덜 띄는 곳에 솔기를 두고 펼칩니다(블렌더의 펼치기, `bpy`) |
| texel | `texel.py` | 그림의 칸마다 몸의 어디인지 |
| bake | `views.py` `bake.py` | 사진의 카메라를 맞추고(고개 각도 같은 자세의 차이까지), 칸마다 가장 바로 보이는 사진을 고릅니다 |
| blend | `blend.py` | 사진 속 빛을 지우고 이어 붙여 색을 만듭니다. 사진에 없는 곳(입안, 다리 안쪽)은 둘레의 살로 |
| maps | `maps.py` | 마지막 색 그림과 결 그림(기울기 둘과 그늘) |
| final | `final.py` | 거울로 붙이고 눈알·눈꺼풀·귀와 꼬리의 털을 더해, 거리마다의 메시 셋을 `rhino.bin`으로 |
| game | `pictures.py` `pack.gd` | 그림을 webp로, 메시를 Godot의 `.res`로. 그림이 바뀌면 저장소 맨 위에서 `python3 tools/half_pictures.py godot/art/rhino/rhino_bump.webp`도 돌림(웹판·앱·낮음이 쓰는 절반 크기, 1.107.0) |

그림 둘의 `.import`(손실 압축, 밉맵)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌). 새로 받은 저장소에서도 같은 설정으로 들어가야 하기 때문입니다.

눈으로 볼 때: `show.py`(구운 그림을 입힌 모델), `zoom.py`(얼굴·어깨 같은 곳을 가까이서), `which.py`(어느 사진이 어디를 칠했는지), `pose.py`(뼈를 굽힌 모습). 그림은 `build/rhino/out/`에 남습니다. `rast.py`는 이들이 함께 쓰는 작은 그리기, `head.py`는 메시 읽기와 눈알, `place.py`는 자리입니다.

## 틀

+z가 앞, +x가 동물의 왼쪽, y가 위(m). 몸길이 3.4 m(뿔까지 3.9 m), 어깨 혹 1.75 m, 폭 1.26 m. 뼈의 차례와 자리는 `bones.py`와 `rhinoart.gd`의 `REST`가 같아야 합니다(왼쪽 것 열다섯, 그다음 오른쪽 열다섯).
