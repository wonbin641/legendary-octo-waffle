# 여왕벌 만들기 (1.102.0)

스테이지 4-2의 여왕벌드론(`godot/scripts/queenart.gd`의 `QueenArt`)이 쓰는 메시 열네 벌과 털 그림 한 장을 만듭니다. 이 판의 주인이 준 사진 네 장에서 잰 치수와 색으로 짓습니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/queen/`에 들어 있습니다. 모양을 고칠 때만 씁니다.

사진과 영상은 저장소에 없습니다(이 판의 주인의 것). 만들 때도 필요 없습니다: 잰 치수가 `model.py`, `glove.py`, `wing.py`에 숫자로 들어 있고, 색과 결은 `queenart.gd`의 셰이더가 식으로 그립니다.

## 돌리기

```bash
uv venv build/queen/venv && uv pip install --python build/queen/venv/bin/python numpy==1.26.4 scipy opencv-python-headless scikit-image embreex
```

```bash
PY=$PWD/build/queen/venv/bin/python GODOT=godot ./tools/queen/build.sh
```

1분쯤 걸리고, 언제나 같은 파일이 나옵니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 모양만 고쳤으면 `./tools/queen/build.sh pack`). 중간 파일의 자리는 `QUEEN_WORK`로 바꿉니다.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| fur | `fur.py` | 털 사천여 올을 심은 이어 붙는 그림(512 × 512): 그 자리의 털이 어디까지 올라오는지, 올마다의 색 차이, 뭉친 정도 |
| pack | `kit.py` `model.py` `glove.py` `wing.py` `pack.py` | 몸(머리, 얼굴, 왕관, 더듬이, 몸통, 배, 침, 팔, 장갑, 창, 벌집 단지)과 날개 넷을 짓고, 점마다 그늘을 구워 거리마다의 메시로: 몸은 세 벌씩(매끈한 것 `skin`, 털이 나는 것 `fur`), 날개는 두 벌씩 |
| game | `pack.gd` | 메시를 Godot의 `.res`로 |

털 그림의 `.import`(밉맵, 무손실)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌). 새로 받은 저장소에서도 같은 설정으로 들어가야 하기 때문입니다.

## 틀

+z가 앞, +x가 여왕벌의 왼쪽, y가 위. 몸통의 가운데가 (0, 0, 0)이고 머리의 가운데가 (0, 0.62, 0.02)입니다(싸움이 맞히는 공의 자리: `bees.gd`). 게임에서는 1.25배로 섭니다. 창과 벌집은 몸에서 떨어진 자리(`SPEAR_AT`, `HIVE_AT`)에 따로 짓고 뼈가 손으로 옮깁니다.

- 뼈 58개의 번호와 자리는 `model.py`의 `bones()`와 `queenart.gd`의 상수가 같아야 합니다.
- 점의 색 첫 칸은 재질 번호의 열 배입니다. 그 번호도 `model.py`와 `queenart.gd`의 셰이더가 같아야 합니다.
- 입은 메시가 아니라 식입니다: `model.py`의 `lips_at`과 셰이더의 `lips`가 같은 셈이고, 표정이 바뀌면 셰이더가 입술의 점을 옮깁니다.
