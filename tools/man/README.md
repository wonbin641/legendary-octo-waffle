# 사람이던 때의 거인, 주인공의 손과 귀, 천의 그림 만들기 ((다음 버전))

스테이지 5-2를 깬 뒤의 컷씬에서 회상에 나오는 사람이던 때의 거인(`godot/scripts/giant/giant_man.gd`의 `GiantMan`)과, 작아진 부인이 올라서는 주인공의 장갑 낀 손과 귀(`giant_tiny.gd`의 `GiantTiny`)의 메시와 그림을 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/giant/man_*`와 `godot/art/wife/near_*`, `godot/art/wife/wife_{wool,linen,knit}.webp`에 들어 있습니다. 모양이나 칠을 고칠 때만 씁니다. 주인의 그림대로인 새 부인은 [`tools/wife`](../wife/README.md)에서 만듭니다.

- **이 폴더는 그전의 부인(마흔 안팎, 쪽 찐 머리, 원피스와 숄)을 만들던 것입니다.** 주인의 그림대로 만드는 새 부인(C-ㄹ-20, [`tools/wife`](../wife/README.md))이 허락을 받아 게임에 들어갈 때까지는 게임에도 이 부인이 나옵니다. 그 뒤에도 천을 재단하고 떨어뜨리고 메시를 줄이는 함수를 남편과 손·귀가 함께 써서 그 스크립트를 남겨 두었습니다(아래 표의 "빌려 쓰는 것"). 회상의 천 그림 셋도 그때의 이름 그대로입니다.
- 바탕이 되는 사람 메시와 그 모양을 바꾸는 값, 짧은 머리는 MakeHuman의 자료이고 CC0(누구나 자유롭게)입니다. 누구의 얼굴도 닮게 하지 않았습니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다.
- 천을 떨어뜨려 보는 계산과 만드는 동안 눈으로 보는 그림은 Blender를 파이썬 모듈로 불러 씁니다(`bpy`). 게임에는 Blender의 것이 들어가지 않습니다: 나온 점의 자리만 씁니다.

## 돌리기

```bash
uv venv -p 3.11 build/man/venv && uv pip install --python build/man/venv/bin/python bpy==4.5.* numpy==1.26.4 scipy numba pillow opencv-python-headless embreex meshoptimizer==0.2.30a0 xatlas networkx trimesh
```

- `GIANT_MH`: MakeHuman의 자료(`tools/giant/README.md`와 같은 것. 없으면 `build/giant/mh`).
- `MAN_CC0`: MakeHuman이 내놓는 CC0 묶음 `makehuman_system_assets_cc0.zip`(files.makehumancommunity.org의 asset_packs)을 푼 자리. 없으면 `build/man/cc0`.
- `MAN_WORK`: 만드는 자리(없으면 `build/man`). 나온 것은 그 안의 `w/`에 남습니다. 거인을 사람으로 만들 때는 `GIANT_WORK`도 봅니다.

모두 `tools/man`에서 돌립니다(`PY`는 위의 파이썬).

### 주인공의 손과 귀

```bash
$PY near.py hand && $PY near.py ear && $PY near.py write && $PY grain.py ../../godot/art/wife/near_grain.webp
godot --headless --path ../../godot -s ../tools/man/pack_near.gd -- <자리>/w/near.bin
```

### 사람이던 때의 거인

```bash
(cd ../giant && $PY manbase.py)      # 한 번: 거인의 맞춘 몸(build.sh가 head까지 끝난 뒤)
$PY man.py shirt && $PY man.py trousers && $PY man.py write   # (write는 build.sh가 끝에 쓰는 거인의 w/giant.bin도 읽음)
godot --headless --path ../../godot -s ../tools/man/pack_man.gd -- <자리>/w/man.bin
$PY weave.py                         # 셔츠의 리넨, 바지와 소매의 모직, 뜨개의 올: w/wife_{wool,linen,knit}.webp -> godot/art/wife/
```

### 어느 것이든 끝에

```bash
godot --headless --path ../../godot -s ../tools/man/round.gd -- res://art/giant/man_0.res ...   # 새로 만든 .res만; 여러 번 돌려도 같은 파일. 부인의 것(wife_*.res)에는 쓰지 않음
cd ../.. && ./tools/pack_res.sh godot/art/wife/near_*.res godot/art/giant/man_*.res
python3 tools/half_pictures.py godot/art/wife/wife_linen.webp ...                                # 새로 만든 그림만: 웹판·앱·낮음이 쓰는 반 크기
```

그다음 `run.tscn -- --only=secret,packs`를 돌립니다.

## 파일마다 하는 일

| 파일 | 하는 일 |
| --- | --- |
| `man.py` | 거인의 맞춘 몸을 날씬하게 하고(게임도 살을 같은 만큼 줄임) 리넨 셔츠·모직 바지·멜빵·짧은 머리를 입힙니다. 목 둘레의 셔츠와 옷깃과 멜빵은 그 아래 살과 똑같이 움직이게 합니다(`collared`, `hung`: 거인의 `giant.bin`에서 살의 뼈 몫을 읽음). 그러지 않으면 팔을 들 때 어깨가 셔츠를 뚫고 나옵니다(`run.tscn -- --only=secret`이 봄). 소매는 팔꿈치 아래까지 바느질해 드리운 것을 팔꿈치 위로 걷어 올린 모양으로 자르고(`rolled`), 허리띠에 물린 셔츠와 바지는 허리띠와 함께 움직입니다 |
| `near.py` `grain.py` | 백 배로 키운 장갑 낀 손(박음질까지)과 귀(솜털까지) / 장갑 가죽의 결 |
| `weave.py` | 모직·리넨·뜨개의 올 그림(사방으로 이어짐) |
| `sim.py` `view.py` | 천을 떨어뜨리는 계산(Blender의 천)을 부르는 곳 / 만드는 동안 눈으로 볼 때(게임과 관계없음) |
| `pack_near.gd` `pack_man.gd` `round.gd` | 위의 결과를 Godot의 파일로 / 눈에 보이지 않는 자릿수를 떼어 파일을 줄임(`tools/giant/round.gd`와 같은 일) |
| `woman.py` `dress.py` `bits.py` `game.py` (`hair.py` `shapes.py` `boots.py`) | **빌려 쓰는 것**: 바탕 메시와 뼈를 읽기, 천을 재단하는 그물, 띠와 단, 메시를 줄이고 뼈의 몫 넷을 고르는 함수. 그 밖의 부분(그전 부인의 몸·옷·머리)은 이제 게임에 나오지 않습니다 |

## 가벼운 짝

그래픽 낮음과 웹판·앱은 가까운 메시(`man_0`, `near_hand`, `near_ear`) 대신 다음 것을 쓰고, 그림은 `_s`를 씁니다. 고르는 곳은 `GiantArt.fine()`과 `Gfx.pic()`이고, 웹판과 앱에 큰 것을 담지 않는 목록은 `godot/export_presets.cfg`의 `exclude_filter`입니다. 새 큰 파일을 더하면 그 목록에도 넣습니다(`run.tscn -- --only=packs`가 봅니다).

| | 점 | 삼각형 | 파일 |
| --- | --- | --- | --- |
| 사람이던 거인: 가까이 / 멀리 | 41,944 / 8,866 | 82,316 / 17,196 | 946,568 / 216,773 B |
| 손 / 가벼운 짝, 귀 / 가벼운 짝 | | | 657,629 / 208,651, 535,397 / 191,124 B |

## 틀

+z가 앞, +x가 왼쪽, y가 위. 도구 안에서는 미터이고, 손과 귀는 1 cm가 1입니다. `man_bones.gd`는 도구가 만드는 파일이라 손으로 고치지 않습니다.
