# 김정은과 두 동상 만들기 (1.117.0)

스테이지 8-1 「주석궁」의 김정은(`godot/scripts/leaderart.gd`의 `LeaderArt`)과 광장의 김일성·김정은 동상을 이 판의 주인이 준 사진 열 장으로 만듭니다. 실제 사람을 닮은 풍자 캐릭터이고, 게임의 이야기는 모두 지어낸 것입니다.

## 돌리기

사진은 저장소에 없습니다(이 판의 주인의 것). 열 장 가운데 여섯 장을 씁니다: 온몸의 뒤·앞·오른쪽 옆(`back.png`, `front.png`, `side.png`)과 상반신의 뒤·옆·앞(`hback.png`, `hside.png`, `hfront.png`). 숫자들은 그 사진의 픽셀에서 잰 것이라 다른 사진으로는 다시 재야 합니다.

```bash
PY=python3 GODOT=godot ./tools/leader/build.sh <사진 폴더>
```

파이썬의 numpy, pillow, scipy가 있어야 합니다.

## 차례

| 파일 | 하는 일 |
| --- | --- |
| `sculpt.py` | 높이마다 앞 사진에서 너비를, 옆 사진에서 깊이를 읽어 몸과 머리를 빚고, 앞·옆·뒤 사진을 펼친 그림(2048)에 입힙니다. 주인공(`hero.gd`)과 같은 뼈 23개의 몫을 매기고, 거리마다의 메시 셋을 냅니다. 동상 둘도 여기서 나옵니다: 김정은은 손을 든 자세, 김일성은 긴 외투와 안경에 팔을 뻗은 자세 |
| `pack.gd` | 메시를 Godot의 `.res`로, 그림을 `.webp`로 |

결과: `leader_0`~`leader_2`(거리마다), `statue_il`, `statue_un`, `leader_skin`(색), `leader_bump`(기울기와 그늘). `.import`는 저장소에 함께 있습니다.

눈으로 볼 때는 `godot/tests/palace_show.tscn`(쓰는 법은 그 스크립트의 첫머리), 시험은 `run.tscn -- --only=palace`입니다.
