# 광선검 조직원 만들기 ((다음 버전))

스테이지 1-2의 광선검 조직원 둘(한 자루 `saber`, 두 자루 `saber2`; `godot/scripts/saberart.gd`의 `SaberArt`)이 함께 쓰는 메시 넷과 칼자루 둘, 그림 둘, 몸짓 하나를 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/saber/`에 들어 있습니다. 모양이나 칠이나 몸짓을 고칠 때만 씁니다.

- 몸 비율, 옷과 무늬, 칼, 서는 자세는 이 판의 주인이 준 그림 셋(앞, 뒤, 오른쪽 옆)과 영상 둘에서 쟀습니다.
- **그림에서 가져온 것은 옷에 찍힌 글자의 모양뿐입니다**(검은가 아닌가만; `prints.py`). 네모 무늬, 검은 줄, 허리띠의 짜임, 옷감의 결과 주름은 식으로 그립니다.
- **얼굴은 그림에서 가져오지 않았습니다.** 그림의 남자가 실제 사람을 본뜬 것인지 알 수 없어서, 얼굴은 MakeHuman의 값들을 섞은 지어낸 사람입니다(`fit.py`의 `FACE`).
- 바탕 메시, 모양 값(target), 뼈의 몫과 살갗 그림(`middleage_asian_male`)은 MakeHuman의 자료이고 CC0입니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다.
- 베기 다섯과 달리기 둘은 사람의 움직임을 기록한 것에서 왔습니다. The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217. (연구와 상업에 자유롭게 쓸 수 있음; BVH 파일은 Bruce Hahne가 바꾼 것)

## 돌리기

그림은 저장소에 없습니다(이 판의 주인의 것). `build/saber/photos/`에 `front.png`, `back.png`, `side.png`로 넣습니다. 숫자들은 그 그림들의 픽셀에서 잰 것이라 다른 그림으로는 안 됩니다. 나머지 자료:

| 자리(환경 변수) | 무엇 | 어디서 |
| --- | --- | --- |
| `SABER_MH` (기본 `build/saber/mh`) | MakeHuman의 메시·값·뼈 | `tools/elder/README.md`의 명령 그대로(a8bc2d5) |
| `SABER_MHX` (기본 `build/saber/mhx`) | MakeHuman의 살갗·눈 그림(CC0) | `files.makehumancommunity.org`의 `makehuman_system_assets_cc0.zip`을 풂 |
| `SABER_MOCAP` (기본 `build/saber/mocap`) | 움직임 기록 `02_07`, `78_06`, `35_17`의 `.bvh` | `github.com/una-dinosauria/cmu-mocap`(09a07f5)의 `data/002`, `data/078`, `data/035` |

```bash
uv venv build/saber/venv && uv pip install --python build/saber/venv/bin/python numpy==1.26.4 scipy opencv-python-headless numba xatlas trimesh embreex meshoptimizer==0.2.30a0 bpy==4.5.18
```

```bash
PY=$PWD/build/saber/venv/bin/python GODOT=godot ./tools/saber/build.sh
```

뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 칠만 고쳤으면 `./tools/saber/build.sh paint`).

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| drape | `fit.py` `masks.py` `garment.py` `drape.py` | 바탕 메시를 그림의 키와 살집으로 맞추고, 한텐의 옷본을 떠서 블렌더의 천 시뮬레이션으로 입힙니다 |
| learn | `learn.py` | 게임이 정한 21가지 자세(서기, 겨눔, 달리기, 베기)로 팔을 두고 옷을 다시 떨어뜨려 본 뒤, 옷의 점마다 어느 뼈를 얼마나 따라가면 그 모양이 되는지 풉니다. 자세는 게임에서 뽑습니다(아래) |
| build | `bones.py` `cloth.py` `gear.py` `build.py` | 뼈 60개의 자리와 몫, 옷깃·허리띠·반바지·지카타비·머리카락·눈. 모든 조각을 모아 펼치고 그림 한 장(4096 × 2048)에 놓습니다 |
| paint | `prints.py` `folds.py` `bake.py` | 옷감·무늬·주름·살갗을 칠하고, 결 그림(기울기 둘과 그늘)을 냅니다 |
| paint | `lods.py` `hilt.py` | 거리마다의 메시 넷과 칼자루 둘(`saber.bin`), 뼈의 자리(`saberbones.gd`) |
| moves | `mocap.py` `moves.py` | 기록에서 베기 다섯과 달리기 둘을 떼어 그의 뼈로 옮기고, 영상에서 본 자세 여섯을 더합니다 |
| game | `pictures.py` `pack.gd` | 그림을 webp로, 메시와 몸짓을 Godot의 `.res`로 |

`masks.py`는 그림에서 사람을 오려 내고 관절을 재는 것이라(MediaPipe, 따로 둔 환경) 그림이 바뀔 때만 돌립니다. 옛 할아버지의 도구(`tools/elder`)와 같은 일은 거기 것을 불러 씁니다.
