# 1인칭의 두 팔 만들기 (1.106.0)

진짜 총 여덟을 든 1인칭의 두 팔(`godot/scripts/armart.gd`의 `ArmArt`)이 쓰는 메시와 그림을 만듭니다: 총마다 그 총을 쥔 두 손(전술 장갑), 두 소매, 함께 쓰는 그림 둘(색과 결). 게임을 고치거나 내보낼 때는 필요 없습니다. 결과가 `godot/art/arms/`에 들어 있습니다. 손의 자세나 장갑·소매의 모양, 칠을 고칠 때만 씁니다.

- 손과 아래팔의 바탕은 MakeHuman의 사람 메시와 뼈, 뼈의 몫입니다. 그 자료는 CC0(누구나 자유롭게)입니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다.
- 장갑(손등 보호대, 손목 띠, 솔기)과 소매(블렌더의 천 시뮬레이션으로 만든 주름), 칠은 모두 여기 코드가 만듭니다. 사진이나 남의 그림은 쓰지 않습니다.
- 손가락은 총의 진짜 모양에 닿게 풉니다: 게임이 만든 총의 면을 그대로 받아(`guns.gd`), 손가락마다 마디의 각도를 모두 대 보고 가장 잘 닿으면서 파고들지 않는 것을 고릅니다.

## 돌리기

MakeHuman의 자료는 `build/arms/mh/`에 받습니다(`tools/elder`와 같은 자료: 이미 받았으면 `ARMS_MH`로 그 폴더를 가리킵니다).

```bash
git clone --filter=blob:none --no-checkout https://github.com/makehumancommunity/makehuman build/arms/mh && git -C build/arms/mh sparse-checkout set --no-cone /LICENSE.ASSETS.md /makehuman/data/3dobjs /makehuman/data/targets /makehuman/data/rigs && git -C build/arms/mh checkout a8bc2d5
```

```bash
uv venv build/arms/venv && uv pip install --python build/arms/venv/bin/python numpy==1.26.4 scipy opencv-python-headless numba xatlas trimesh embreex meshoptimizer==0.2.30a0 bpy==4.5.18
```

```bash
PY=$PWD/build/arms/venv/bin/python GODOT=godot ./tools/arms/build.sh
```

처음부터 하면 10분쯤이고 거의 모두 `grip`(총마다 손가락 열 개를 대 봄)입니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 칠만 고쳤으면 `./tools/arms/build.sh paint`). 총 하나의 자세만 다시 풀 때는 `build/arms`에서 `poses.py rifle RL`처럼 돌리고 `game`부터 합니다. 자리는 환경 변수로 바꿉니다: `ARMS_MH`, `ARMS_WORK`.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| hand | `hum.py` `base.py` `guns.gd` | 사람 메시에서 오른손과 아래팔을 떼어 내고(손목이 원점, +z가 손가락, 미터), 총 여덟의 면과 손이 있던 자리를 적습니다 |
| grip | `ray.py` `pose.py` `clay.py` `fit.py` `hold.py` `poses.py` | 총마다 두 손의 자리와 자세. 손잡이를 쥐는 것과 아래에서 받치는 것이 있고, 권총의 왼손은 오른손을 감쌉니다. 왼손은 총을 좌우로 뒤집어 오른손으로 풉니다 |
| cloth | `sleeve.py` | 아래팔에 천을 씌우고 길이를 조금 눌러 소매의 주름을 만듭니다 |
| paint | `glove.py` `extra.py` `unfold.py` `rast.py` `paint.py` | 맨손에 장갑을 입히고(두께, 솔기, 손등 보호대, 손목 띠), 펼쳐서 색과 결(기울기 둘과 그늘)을 그립니다 |
| game | `show.py` `arms.py` `game.py` `pack.gd` | 총마다 자세를 입힌 손과 소매를 게임의 좌표로 옮기고, 가까운 것과 가벼운 것(`_low`)으로 줄여 `.res`로, 그림은 webp로 적습니다 |

그림 넷의 `.import`(손실 압축, 밉맵)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌). 새로 받은 저장소에서도 같은 설정으로 들어가야 하기 때문입니다.

## 메시에 든 것

- 손의 메시(`<총>_<r|l>.res`)에는 그 손의 소매가 놓일 자리가 메타 `sleeve`로 있습니다. 소매의 메시는 둘뿐(`sleeve_r`, `sleeve_l`)이고 총마다 그 자리에 놓입니다.
- 꼭짓점의 색: R은 얼마나 트인 자리인지(그늘), G는 손목이 꺾일 때 아래팔을 얼마나 따라가는지입니다(장갑의 끝이 소매 속에 머물게).
- 좌표는 총의 것입니다(총구가 −z, y가 위). 게임의 손 네 개(`GunModels`의 `M.hands`)는 있던 자리에서 그대로 움직이고, 새 메시는 그 아래에 달립니다.
