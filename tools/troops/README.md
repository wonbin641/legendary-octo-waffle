# 최종장의 병사 둘 만들기 (1.110.0)

최종장1에서 고용한 발칸 사수와 장전병(우리 공군 병사), 북한 공수부대원이 쓰는 메시와 그림을 만드는 도구입니다. 공수부대원은 1.119.0까지의 최종장2(지상전)의 적이었고, 1.121.0부터는 뒤의 스테이지에 쓰려고 모델만 보관합니다(내놓는 게임에는 담지 않음: `PackList.KEPT`). 게임에서는 `godot/scripts/final/trooperart.gd`의 `TrooperArt`가 이것으로 사람을 세우고 움직입니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/troops/`에 들어 있습니다. 모양이나 옷, 얼굴, 장비를 고칠 때만 씁니다.

- **공군 병사**(`airman`): 디지털 무늬 군복, 조끼와 주머니, 검은 장갑, 방탄모. 손에는 소총이나 탄 상자를 들거나 아무것도 들지 않습니다.
- **공수부대원**(`para`): 누런 갈색 얼룩무늬 군복, 갈색 장비 조끼, 목도리, 얼굴의 검댕. 병과마다 걸친 것이 다릅니다: 소총수 셋, 기관총수, 공병, 저격수, 지휘관.

**겉모습만 있는 게임 소품입니다.** 총은 눈대중으로 겉만 지었고 속은 비었습니다. 별과 견장은 지어낸 모양이고, 이름표에는 이름이 없습니다.

**얼굴은 누구의 얼굴도 아닙니다.** MakeHuman의 값들을 섞어 지어냈고(`look.py`의 `WHO`), 사진 속 사람도 실제 인물도 닮게 하지 않았습니다. 몸의 바탕 메시와 값, 살갗의 바탕 그림은 신궁 군인과 같은 MakeHuman의 자료(CC0)입니다.

## 돌리기

파이썬 묶음과 바탕 자료는 신궁의 것 그대로입니다(`../singung/README.md`의 "돌리기").

```bash
SINGUNG_MH=build/singung/mh SINGUNG_CC0=build/singung/cc0 PY=$PWD/build/vulcan/venv/bin/python GODOT=godot ./tools/troops/build.sh
```

네 코어에서 6분쯤 걸리고, 다시 만들어도 바이트까지 같은 파일이 나옵니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다: `./tools/troops/build.sh people`(`pose` `cut` `wear` `people` `pictures` `game`). 중간 결과의 자리는 `TROOPS_WORK`로 바꿉니다(기본 `build/troops`).

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| pose | `look.py` | 두 사람의 얼굴과 몸, 소총을 가슴 앞에 비껴 든 자세 하나. 손가락은 쥔 것에 닿을 때까지 접음 |
| cut, wear | `clothes.py` | 옷을 재단하고 그 자세에서 주름을 잡음(`../singung/uniform.py`의 방법 그대로) |
| people | `suit.py` `props.py` `troop.py` `camo.py` | 걸친 것과 손에 든 것을 지어 뼈 38개에 묶고, 그늘을 굽고, 옷과 살의 그림을 칠함 / 이어 붙는 얼룩무늬 |
| pictures | `pictures.py` | 그림들을 webp로 |
| game | `trooppack.gd` | 메시를 Godot의 `.res`로. 끝으로 `tools/pack_res.sh`로 내용은 그대로 두고 더 작게 |

## 메시 하나로 여러 병과

끄고 켜는 것(방탄모, 고글, 탄창 주머니, 배낭, 총 넷, 탄 상자…)은 메시에 모두 들어 있고, 점마다 어느 것인지가 `CUSTOM0.x`에 적혀 있습니다(뼈 + 64 × 재질 + 2048 × 것). 셰이더가 그 사람이 걸치지 않은 것을 그리지 않습니다. 병과마다 무엇을 걸치는지는 `trooperart.gd`의 `WEAR`에 있습니다.

메시는 거리에 따라 가벼운 것으로 바뀝니다(공군 병사 87,000개에서 400개까지, 공수부대원 112,000개에서 900개까지의 삼각형). 그림자는 따로 만든 가벼운 메시(3,000~5,000개)가 드리웁니다.

## 보면서 고치기

- `python view.py 나올곳.jpg para pose`: 자세를 잡은 몸(목 위를 뺀 회색 마네킹). `wear`를 주면 옷까지.
- `python dressview.py 나올곳.jpg para helmet,mags,rifle f,s,b`: 다 걸친 것.
- 게임의 빛에서 몸짓까지 보려면 `godot/tests/troop_show.tscn`을 씁니다(쓰는 법은 `troop_show.gd` 첫머리). `--fit`은 손과 눈, 무릎이 제자리에 있는지 숫자로 알려 줍니다. 시험은 `run.tscn -- --only=troops`입니다.

## 낮음의 가벼운 짝

군인의 메시나 그림을 다시 만들면 짝도 다시 만듭니다(1.110.0). 낮음 화질과 웹판, 앱이 씁니다(`Gfx.shape()`, `Gfx.pic()`).

```bash
godot --headless --path godot -s ../tools/light_mesh.gd -- art/troops/airman=2 art/troops/para=2
python3 tools/half_pictures.py godot/art/troops/{airman_mask,airman_skin,para_mask,para_skin}.webp
GODOT=godot ./tools/pack_res.sh godot/art/troops/airman_low.res godot/art/troops/para_low.res
```

짝이 낡으면 `run.tscn -- --only=grades`가 알려 줍니다.
