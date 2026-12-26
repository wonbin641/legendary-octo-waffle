# 드론 A 만들기 (1.100.0)

스테이지 4의 드론 A(`godot/scripts/droneart.gd`의 `DroneArt`)가 쓰는 메시 네 벌과 그림 세 장을 만듭니다. 이 판의 주인이 준 사진(네 방향 한 장), 도는 그림(GIF), 영상에서 잰 치수로 부품을 하나씩 짓습니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/drone/`에 들어 있습니다. 모양이나 칠을 고칠 때만 씁니다.

사진과 영상은 저장소에 없습니다(이 판의 주인의 것). 코뿔소(`tools/rhino/`)와 달리 만들 때도 필요 없습니다: 잰 치수와 색이 `model.py`와 `paint.py`에 숫자로 들어 있습니다.

## 돌리기

```bash
uv venv build/drone/venv && uv pip install --python build/drone/venv/bin/python numpy==1.26.4 scipy opencv-python-headless pillow numba embreex meshoptimizer==0.2.30a0 bpy==4.5.18
```

```bash
PY=$PWD/build/drone/venv/bin/python GODOT=godot ./tools/drone/build.sh
```

1분 40초쯤 걸리고, 언제나 같은 파일이 나옵니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 칠만 고쳤으면 `./tools/drone/build.sh paint`). 중간 파일의 자리는 `DRONE_WORK`로 바꿉니다.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| unwrap | `kit.py` `model.py` `unwrap.py` | 부품을 짓고(블렌더, `bpy`) 한 장의 그림에 펼쳐 앉힙니다. 같은 부품(팔 넷, 모터 여덟, 날개 여덟, 나사 백여 개)은 한 번만 짓고 펼쳐 여러 자리에 놓습니다. 어디서도 안 보이는 면은 버립니다 |
| paint | `paint.py` | 그림의 점마다 부품의 어디인지 알아내 색, 결(파인 줄, 나사, 탄소섬유 무늬, 긁힘), 재질(거칠기, 쇠붙이, 빛나는 렌즈)을 계산합니다. 글자는 게임의 글꼴로 씁니다 |
| pack | `pack.py` | 거리마다의 메시 네 벌로 줄입니다(허용하는 어긋남 0 · 1.6 · 5 · 15 mm). 점마다 23개 부분 가운데 어느 것인지 적습니다 |
| game | `pack.gd` `pictures.py` | 메시를 Godot의 `.res`로(부분마다 가장 바깥 점들도 함께: 부서진 조각이 바닥에 닿을 자리), 그림을 webp로. 그림이 바뀌면 저장소 맨 위에서 `python3 tools/half_pictures.py godot/art/drone/drone_{col,nrm,mat}.webp`도 돌림(웹판·앱·낮음이 쓰는 절반 크기, 1.107.0) |

그림 셋의 `.import`(밉맵, 무손실)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌). 새로 받은 저장소에서도 같은 설정으로 들어가야 하기 때문입니다.

눈으로 볼 때: `views.py <나갈 폴더>`가 지은 모양을 사진과 같은 네 방향에서 찍습니다(블렌더의 Cycles).

## 틀

+z가 앞, +x가 드론의 왼쪽, y가 위(m). 날개 끝에서 끝까지 1.12 m(예전 상자 드론과 같음), 앞뒤 0.83 m, 높이 0.43 m. 스스로 움직이거나 떨어져 나가는 부분은 23개입니다: 몸통, 팔 넷, 프로펠러 여덟, 렌즈 통, 배터리, 다리 둘, 카메라 걸이와 공, 안테나, 상자 셋. 그 번호와 자리는 `model.py`와 `droneart.gd`(`HUB`, `MID`, `HALF`)가 같아야 합니다.
