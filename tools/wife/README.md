# 거인의 부인과, 사람이던 때의 거인 만들기 ((다음 버전))

스테이지 5-2를 깬 뒤의 컷씬과 귓속의 안내자로 나오는 거인의 부인(`godot/scripts/giant/wife_art.gd`의 `WifeArt`), 회상에 나오는 사람이던 때의 거인(`giant_man.gd`의 `GiantMan`), 그녀가 올라서는 주인공의 장갑 낀 손과 귀(`giant_tiny.gd`의 `GiantTiny`)의 메시와 그림을 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/wife/`와 `godot/art/giant/man_*`에 들어 있습니다. 모양이나 칠을 고칠 때만 씁니다.

- **새로 디자인한 어른입니다**: 마흔 살쯤, 키 1.645 m에 굽 2 cm. 놋쇠 핀으로 낮게 틀어 올린 밤색 머리에 은빛 한 가닥, 둥근 놋쇠 안경, 짙은 청록 모직 드레스, 크림색 리넨 앞치마, 약병과 주머니가 달린 가죽 벨트, 겨자색 뜨개 숄, 발목 부츠. 주인이 보여 준 다른 작품의 인물에게서는 "귓속에서 길을 알려 주는" 역할만 가져왔고, 얼굴·머리·옷·이름은 쓰지 않았습니다. 그 그림과 영상은 저장소에 없고 어디에도 보내지 않았습니다.
- 바탕이 되는 사람 메시와 그 모양을 바꾸는 값, 눈·눈썹·속눈썹·이·짧은 머리(거인), 살갗의 바탕 그림은 MakeHuman의 자료이고 CC0(누구나 자유롭게)입니다. 누구의 얼굴도 닮게 하지 않았습니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다.
- 천을 떨어뜨려 보는 계산과 만드는 동안 눈으로 보는 그림은 Blender를 파이썬 모듈로 불러 씁니다(`bpy`). 게임에는 Blender의 것이 들어가지 않습니다: 나온 점의 자리만 씁니다.
- 옷 속의 몸은 게임에 담지 않습니다. 담는 살은 머리와 목, 손뿐입니다.

## 돌리기

```bash
uv venv -p 3.11 build/wife/venv && uv pip install --python build/wife/venv/bin/python bpy==4.5.* numpy==1.26.4 scipy numba pillow opencv-python-headless embreex meshoptimizer==0.2.30a0 xatlas networkx trimesh
```

- `WIFE_MH`: MakeHuman의 자료(`tools/giant/README.md`와 같은 것. 없으면 `GIANT_MH`나 `build/giant/mh`).
- `WIFE_CC0`: MakeHuman이 내놓는 CC0 묶음 `makehuman_system_assets_cc0.zip`(files.makehumancommunity.org의 asset_packs)을 푼 자리. 없으면 `build/wife/cc0`.
- `WIFE_WORK`: 만드는 자리(없으면 `build/wife`). 나온 것은 그 안의 `w/`에 남습니다. 거인을 사람으로 만들 때는 `GIANT_WORK`도 봅니다.

모두 `tools/wife`에서 돌립니다(`PY`는 위의 파이썬).

### 부인

```bash
$PY dress.py skirt && $PY dress.py bodice && $PY dress.py shawl && $PY dress.py apron
$PY shapes.py sit:skirt sit:apron left:skirt left:apron right:skirt right:apron wind:skirt wind:apron wind:shawl arms:shawl
$PY bits.py && $PY boots.py && $PY hair.py && $PY weave.py
$PY game.py
godot --headless --path ../../godot -s ../tools/wife/pack.gd -- <자리>/w/wife.bin
```

`game.py` 뒤에 `w/wife_{skin,bump,hair,wool,linen,knit}.webp`를 `godot/art/wife/`로, `w/wifebones.gd`를 `godot/scripts/giant/wife_bones.gd`로 옮깁니다. 셋째 줄 앞의 천은 하나에 몇 분씩 걸리니, 고친 것만 다시 합니다(윗옷을 고치면 숄도, 치마를 고치면 앞치마도).

### 주인공의 손과 귀

```bash
$PY near.py hand && $PY near.py ear && $PY near.py write && $PY grain.py ../../godot/art/wife/near_grain.webp
godot --headless --path ../../godot -s ../tools/wife/pack_near.gd -- <자리>/w/near.bin
```

### 사람이던 때의 거인

```bash
(cd ../giant && $PY manbase.py)      # 한 번: 거인의 맞춘 몸(build.sh가 head까지 끝난 뒤)
$PY man.py shirt && $PY man.py trousers && $PY man.py write   # (write는 build.sh가 끝에 쓰는 거인의 w/giant.bin도 읽음)
godot --headless --path ../../godot -s ../tools/wife/pack_man.gd -- <자리>/w/man.bin
```

### 안내판의 얼굴

```bash
xvfb-run -a -s "-screen 0 640x640x24" godot --rendering-driver vulkan --resolution 640x640 --path ../../godot res://tests/wife_face.tscn -- out=/tmp/face
$PY face.py /tmp/face                # -> godot/art/wife/guide_face.webp
```

### 어느 것이든 끝에

```bash
godot --headless --path ../../godot -s ../tools/wife/round.gd -- res://art/wife/wife_0.res ...   # 새로 만든 .res만; 여러 번 돌려도 같은 파일
cd ../.. && ./tools/pack_res.sh godot/art/wife/*.res godot/art/giant/man_*.res
python3 tools/half_pictures.py godot/art/wife/wife_skin.webp ...                                 # 새로 만든 그림만: 웹판·앱·낮음이 쓰는 반 크기
```

그다음 `run.tscn -- --only=secret,guide,packs`를 돌립니다.

## 파일마다 하는 일

| 파일 | 하는 일 |
| --- | --- |
| `woman.py` | 바탕 메시에 어른 여자의 값들을 얹고, 거인과 같은 뼈 57개를 넣습니다. 그래서 거인의 몸짓을 쓰는 틀(`GiantMoves`)이 부인도 움직입니다 |
| `dress.py` | 드레스(윗옷과 치마), 앞치마, 숄을 네모 그물로 재단해 몸 위에 떨어뜨립니다 |
| `sim.py` | 천을 떨어뜨리는 계산(Blender의 천)을 부르는 곳 |
| `shapes.py` | 앉을 때, 왼발·오른발을 내디딜 때, 앞에서 폭풍이 불 때, 두 팔을 앞으로 뻗을 때 옷이 어떻게 놓이는지를 다시 떨어뜨려 구합니다. 앉은 모양은 앉는 동안의 몸과 의자를 순간마다 넣어, 치마가 무릎 뒤에 끼었다가 눌리는 것까지 따라갑니다 |
| `bits.py` `boots.py` | 앞치마의 끈과 리본, 벨트와 약병과 주머니, 깃과 소매의 단, 브로치, 핀, 안경 / 부츠 |
| `hair.py` | 머리: 두피 위에 놓은 가닥 띠 수백 개와 그 위의 가닥 그림 |
| `weave.py` | 모직·리넨·뜨개의 올 그림(사방으로 이어짐) |
| `game.py` | 살·눈·이·눈썹·옷·유리·머리를 거리마다의 메시로 줄이고, 뼈의 몫과 그늘을 넣고, 표정 여섯과 옷이 놓이는 모양을 "얼마나 밀리는지"의 표로 적습니다 |
| `near.py` `grain.py` | 백 배로 키운 장갑 낀 손(박음질까지)과 귀(솜털까지) / 장갑 가죽의 결 |
| `man.py` | 거인의 맞춘 몸을 날씬하게 하고(게임도 살을 같은 만큼 줄임) 리넨 셔츠·모직 바지·멜빵·짧은 머리를 입힙니다. 목 둘레의 셔츠와 옷깃과 멜빵은 그 아래 살과 똑같이 움직이게 합니다(`collared`, `hung`: 거인의 `giant.bin`에서 살의 뼈 몫을 읽음). 그러지 않으면 팔을 들 때 어깨가 셔츠를 뚫고 나옵니다(`run.tscn -- --only=secret`이 봄). 소매는 팔꿈치 아래까지 바느질해 드리운 것을 팔꿈치 위로 걷어 올린 모양으로 자르고(`rolled`), 허리띠에 물린 셔츠와 바지는 허리띠와 함께 움직입니다 |
| `pack.gd` `pack_near.gd` `pack_man.gd` | 위의 결과를 Godot의 파일로 |
| `round.gd` | 눈에 보이지 않는 자릿수를 떼어 파일을 줄입니다(`tools/giant/round.gd`와 같은 일): 점의 자리는 부인에게서 0.1 mm |
| `face.py` | 게임의 모델로 찍은 작은 얼굴 여덟 장을 한 장으로 |
| `view.py` | 만드는 동안 눈으로 볼 때(게임과 관계없음) |

## 가벼운 짝

그래픽 낮음과 웹판·앱은 가까운 메시(`wife_0`, `wife_hair_0`, `man_0`, `near_hand`, `near_ear`) 대신 다음 것을 쓰고, 옷의 표는 `wife_shifts_s`(중간 메시의 것만), 그림은 `_s`를 씁니다. 고르는 곳은 `GiantArt.fine()`과 `Gfx.pic()`이고, 웹판과 앱에 큰 것을 담지 않는 목록은 `godot/export_presets.cfg`의 `exclude_filter`입니다. 새 큰 파일을 더하면 그 목록에도 넣습니다(`run.tscn -- --only=packs`가 봅니다).

| | 점 | 삼각형 | 파일 |
| --- | --- | --- | --- |
| 부인: 가까이 / 중간 / 멀리 | 104,196 / 28,952 / 9,103 | 199,332 / 52,710 / 14,821 | 2,203,466 / 689,670 / 209,055 B |
| 머리: 가까이 / 중간 / 멀리 | 102,136 / 33,836 / 13,532 | 116,266 / 37,350 / 13,300 | 1,521,676 / 507,361 / 203,100 B |
| 옷과 표정의 표 / 가벼운 짝 | | | 1,118,491 / 282,103 B |
| 사람이던 거인: 가까이 / 멀리 | 41,944 / 8,866 | 82,316 / 17,196 | 946,568 / 216,773 B |
| 손 / 가벼운 짝, 귀 / 가벼운 짝 | | | 657,629 / 208,651, 535,397 / 191,124 B |

## 틀

+z가 앞, +x가 왼쪽, y가 위. 도구 안에서는 미터이고, 게임의 틀은 거인과 같은 25.5배(부인), 손과 귀는 1 cm가 1입니다. `wife_bones.gd`와 `man_bones.gd`는 도구가 만드는 파일이라 손으로 고치지 않습니다.

## 알고 있는 약점

- 앉거나 크게 내디디면 발이 치맛단보다 앞으로 나와 보입니다. 표에 없는 자세(다리를 꼬거나 쪼그리기)를 새로 만들면 옷이 다리를 따라가지 못하니, 그 자세를 `shapes.py`에 더합니다.
- 앉은 자세에서 왼쪽 치마 아래에 접힌 자리의 작은 그늘이 얼룩처럼 보일 때가 있습니다.
- 머리카락은 흔들리지 않습니다(한 덩어리로 머리를 따라감).
