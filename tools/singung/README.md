# 신궁과 두 군인 만들기 ((다음 버전))

최종장의 신궁과 그것을 2인 1조로 다루는 공군 병사 둘(`godot/scripts/singungart.gd`의 `SingungArt`, `godot/scripts/soldierart.gd`의 `SoldierArt`)이 쓰는 메시와 그림, 미리 풀어 둔 몸짓을 만드는 도구입니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/singung/`에 들어 있습니다. 모양이나 때, 글씨, 옷, 얼굴, 자세를 고칠 때만 씁니다.

- **신궁**: 세 다리 받침대에 세운 것. 안장과 조준기와 발사관이 기둥을 돌고, 발사관이 오르내립니다. 곁에 예비 발사관 둘과 상자가 놓여 있습니다.
- **사수**: 안장에 앉아 두 손으로 손잡이를 쥐고 오른눈을 접안부에 댄 병사. 흰 마스크, 안경, 검은 장갑과 흰 장갑, 시계.
- **관측병**: 옆에 서서 오른손을 사수의 어깨에 얹고 왼손의 무전기로 말하는 병사. 가슴의 쌍안경을 들어 직접 봅니다. 흰 마스크.

**겉모습만 있는 게임 소품입니다.** 이 판의 주인이 준 사진 다섯 장을 보고 눈으로 비율을 맞췄고, 잰 도면이 아닙니다. 겉에서 보이지 않는 속은 만들지 않았고, 진짜가 어떻게 움직이는지에 대한 것은 어디에도 없습니다. 겉에 적힌 글씨와 번호는 모두 새로 지은 것입니다. 사진은 저장소에 없습니다(이 판의 주인의 것). 없어도 똑같이 만들어집니다.

**얼굴은 누구의 얼굴도 아닙니다.** 사진 속 군인은 실제 사람이라 얼굴을 옮기지 않았습니다. MakeHuman의 값들을 섞어 지어낸 스물한두 살의 두 사람이고(`man.py`의 `LOOK`), 이름표에도 이름이 없습니다. 몸의 바탕 메시와 모양을 바꾸는 값, 뼈의 몫, 살갗·눈썹·눈동자의 바탕 그림은 MakeHuman의 자료로 CC0(누구나 자유롭게)입니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다.

## 돌리기

파이썬 묶음은 발칸 것과 같고(`tools/vulcan/README.md`의 `uv venv …` 줄) 셋을 더합니다: `uv pip install --python build/vulcan/venv/bin/python xatlas scikit-image gpytoolbox`. 기본 조각, 삼각형으로 나누기, 굽기는 `tools/vulcan/`의 `kit.py` `mesh.py` `bake.py` `noise.py` `build.py`를 그대로 씁니다. 바탕 자료는 둘을 받습니다(합쳐서 430 MB쯤; 묶음에서 쓰는 것은 `skins/young_asian_male`, `eyebrows`, `eyelashes`, `eyes`뿐).

```bash
git clone --filter=blob:none --no-checkout https://github.com/makehumancommunity/makehuman build/singung/mh && git -C build/singung/mh sparse-checkout set --no-cone /LICENSE.ASSETS.md /makehuman/data/3dobjs /makehuman/data/targets /makehuman/data/rigs && git -C build/singung/mh checkout a8bc2d5
mkdir -p build/singung/cc0 && curl -L -o build/singung/cc0.zip https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip && unzip -q build/singung/cc0.zip -d build/singung/cc0
PY=$PWD/build/vulcan/venv/bin/python GODOT=godot ./tools/singung/build.sh
```

네 코어에서 9분쯤 걸립니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다: `./tools/singung/build.sh people`(`pose` `cut` `wear` `moves` `people` `gun` `pictures` `game`). 바탕 자료의 자리는 `SINGUNG_MH`와 `SINGUNG_CC0`, 중간 결과의 자리는 `SINGUNG_WORK`로 바꿉니다.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| (틀) | `form.py` `rig.py` `man.py` | 손잡이·접안부·안장의 자리(신궁과 사람이 함께 씀) / 신궁의 뼈 다섯 / 바탕이 되는 몸과 두 얼굴의 값, 뼈 돌리기 |
| pose | `poses.py` `hands.py` | 손이 손잡이에, 눈이 접안부에, 엉덩이가 안장에, 발이 땅에 닿게 관절을 풉니다(최소 제곱). 손가락은 쥔 것의 겉에 닿을 때까지 마디마다 접습니다(쌍안경을 든 엄지는 마스크 밖에 남깁니다) |
| cut | `uniform.py` `cloth.py` | 군복을 재단합니다: 몸의 겉까지의 거리를 격자에 재고, 자리마다의 여유만큼 떨어진 겉면을 떠서 고른 삼각형으로 나눕니다 |
| wear | `uniform.py` `cloth.py` | 몸이 쉬는 자세에서 일하는 자세로 가는 동안 옷감을 흔들어 주름을 잡습니다(XPBD). 바지, 웃옷, 조끼의 차례로 입힙니다 |
| moves | `moves.py` | 몸짓을 미리 풀어 표로 만듭니다: 발사관의 각 열여섯 가지마다의 사수와 관측병, 무전기를 꽂고 쌍안경을 드는 동작, 둘러보기, 숨쉬기, 발사 때 움찔하기 |
| people | `gear.py` `mask.py` `skin.py` `flat.py` `people.py` `camo.py` | 조끼와 주머니, 흰 마스크(얼굴에 맞춰 세 폭으로 짓고 귀에 거는 끈을 붙임), 방탄모, 턱끈, 안경, 장갑, 시계, 군화, 무전기, 쌍안경 / 얼굴과 손 / 옷감을 이음매를 따라 나눠 늘어나지 않게 펼치기 / 보이지 않는 삼각형 걷기, 그늘 굽기, 옷과 살의 그림 칠하기, 뼈 43개에 묶기 / 디지털 무늬와 천의 결 |
| gun | `launcher.py` `labels.py` `dirt.py` `build.py` | 신궁의 조각 / 글씨 / 때와 닳은 칠 / 발칸의 굽는 도구로 메시와 그림까지 |
| pictures | `pictures.py` | 그림들을 webp로, 땅에 드리우는 그늘 한 장도. 옷의 그림은 값을 네 단계씩 묶고 손실 없이 담습니다(손실 압축은 펼친 조각의 가장자리마다 옆 조각의 값이 번짐). 살의 그림은 게임에 넣을 때 손실 압축(0.95) |
| game | `pack.gd` `crewpack.gd` | 메시를 Godot의 `.res`로(뼈, 재질의 이름, 몸짓의 표, 만드는 도구가 셈한 자세도 그 안에), 끝으로 `tools/pack_res.sh`로 내용은 그대로 두고 더 작게 묶음 |

## 옷을 그리는 법

군복의 무늬는 구운 그림이 아닙니다. 옷감을 이음매를 따라 펼친 자리(UV)에 이어 붙는 무늬 한 장(`camo.webp`, 네모 하나가 2.4 mm)과 천의 결 한 장(`cloth.webp`)을 되풀이해 그려서, 가까이 가도 네모와 올이 또렷하고 어느 조각에서나 네모의 크기가 같습니다. 조각이 갈리는 곳은 진짜 옷처럼 이음매입니다. 한 사람에 한 장인 그림(`gunner_mask.webp`, `helper_mask.webp`)에는 접힌 곳의 그늘과 밝기와 흙먼지만 있습니다. 무늬는 사진 속 군복의 빛깔과 얼룩의 크기만 보고 새로 만든 것이라 진짜 무늬와 네모 하나하나가 같지는 않습니다.

관측병의 옷 주름과 손가락은 두 벌입니다: 무전기를 들었을 때와 쌍안경을 들었을 때. 점마다 둘째 모양까지의 거리를 함께 담아 셰이더가 그 사이를 잇습니다.

## 보면서 고치기

- `python views.py 나올곳.png photo,left`: 신궁을 블렌더로 찍어 봅니다. `python faces.py 나올곳.jpg gunner`: 얼굴.
- `python crewview.py 나올곳.jpg radio`: 자세를 잡은 두 몸(회색 마네킹)과 신궁. `python dressview.py 나올곳.jpg wear aim`: 옷까지. `python soldierview.py 나올곳.jpg aim,radio gun`: 다 걸친 것.
- 게임의 빛에서 보려면 `godot/tests/singung_show.tscn`을 씁니다(쓰는 법은 `singung_show.gd` 첫머리). `--states`로 발사관의 각과 두 사람이 하는 일을 정하고, `--film`은 영상을 뽑습니다.

## 틀

+z가 발사관이 보는 쪽, +x가 왼쪽(사수의 자리), y가 위(m)이고 기둥이 원점, 땅이 0입니다. 신궁의 뼈는 `rig.py`의 차례(받침, 도는 것, 기우는 것, 발사관, 곁의 것), 사람의 뼈는 `people.py`의 `BONES`이고 메시에 이름으로 함께 들어 있습니다. 자세는 메시에 함께 넣는 기준 자세(`ref`)로 `run.tscn -- --only=singung`이 견줍니다. 재질의 색과 거칠기는 여기가 아니라 `singungart.gd`와 `soldierart.gd`의 `MATS`에 있어, 색만 바꿀 때는 다시 만들지 않아도 됩니다. 손잡이나 안장, 접안부의 자리(`form.py`)를 옮기면 두 사람의 자세부터 다시 풉니다(`build.sh`를 처음부터).

## 낮음의 가벼운 짝

신궁이나 두 군인의 메시나 그림을 다시 만들면 짝도 다시 만듭니다((다음 버전)). 낮음 화질과 웹판, 앱이 씁니다(`Gfx.shape()`, `Gfx.pic()`).

```bash
godot --headless --path godot -s ../tools/light_mesh.gd -- art/singung/singung=2 art/singung/gunner=1 art/singung/helper=1
python3 tools/half_pictures.py godot/art/singung/{singung_mask,singung_label,gunner_mask,gunner_skin,helper_mask,helper_skin}.webp
GODOT=godot ./tools/pack_res.sh godot/art/singung/singung_low.res godot/art/singung/gunner_low.res godot/art/singung/helper_low.res
```

짝이 낡으면 `run.tscn -- --only=grades`가 알려 줍니다.
