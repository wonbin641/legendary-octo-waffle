# 모형 발칸 만들기 (1.102.0)

최종장의 견인 발칸(`godot/scripts/vulcanart.gd`의 `VulcanArt`)이 쓰는 메시 둘과 그림 넷을 만드는 도구입니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/vulcan/`에 들어 있습니다. 모양이나 때, 글씨를 고칠 때만 씁니다.

**게임에 세워 두고 보는 모형입니다.** 이 판의 주인이 준 사진 다섯 장과 널리 알려진 전체 크기를 보고 눈으로 비율을 맞춰 지었습니다. 실물을 잰 도면이 아니고, 겉에서 보이지 않는 속은 만들지 않습니다(보이지 않는 면은 `build.py`가 걷어 냅니다). 글씨와 경고판의 내용도 게임을 위해 지어낸 것입니다.

사진은 저장소에 없습니다(언론사와 이 판의 주인의 것). 도구는 사진을 읽지 않으므로 없어도 똑같이 만들어집니다.

## 돌리기

```bash
uv venv build/vulcan/venv && uv pip install --python build/vulcan/venv/bin/python numpy==1.26.4 scipy opencv-python-headless numba pillow embreex meshoptimizer==0.2.30a0 bpy==4.5.18
```

```bash
PY=$PWD/build/vulcan/venv/bin/python GODOT=godot ./tools/vulcan/build.sh
```

4분쯤 걸립니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 때만 고쳤으면 `./tools/vulcan/build.sh paint`). 중간 결과의 자리는 `VULCAN_WORK`로 바꿉니다.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| (모양) | `kit.py` | 상자·관·돌린 모양·밀어낸 모양·눌러 만든 판·볼트 같은 기본 조각과, 모서리 깎기, 조각끼리 파내기(블렌더, `bpy`) |
| | `carriage.py` `turret.py` `gun.py` `sight.py` `radar.py` `labels.py` | 끄는 틀·다리·바퀴 / 도는 판·탄약통·상자·조종판·자리 / 총 / 조준경 / 레이더 / 붙인 글씨 |
| | `rig.py` | 조각 2천여 개를 뼈 48개에 나누고, 움직임(돌기·올리기·뚜껑·끌 때 들리기)과 탄띠가 놓이는 길을 풉니다 |
| mesh | `mesh.py` `build.py` | 삼각형으로 나누고, 뒤집힌 조각을 바로잡고, 똑같은 조각을 묶고, 뒷면이 보이는 얇은 판에 안쪽 면을 덧대고, 어느 자세에서도 밖에서 보이지 않는 삼각형을 걷어 냅니다 |
| uv | `build.py` | 4096 그림 한 장에 펼칩니다(1 m에 400픽셀쯤, 사수 자리에 가까울수록 촘촘) |
| bake | `bake.py` | 구석의 그늘과 볼록한 모서리 |
| paint | `dirt.py` `noise.py` | 먼지·흙·빗물 자국·기름·손때를 칠합니다(`noise.py`는 고르지 않은 얼룩과 흘러내린 자국의 바탕) |
| pack | `build.py` | 거리마다의 가벼운 단계 셋과 그림자용 메시까지 `vulcan.bin`으로 |
| pictures | `pictures.py` `decals.py` `grain.py` | 때 그림, 글씨 그림, 되풀이되는 결 그림, 땅 그늘을 webp로 |
| game | `pack.gd` | 메시를 Godot의 `.res`로(뼈의 자리와 탄띠의 길도 그 안에) |

그림 넷의 `.import`(손실 압축, 밉맵)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌).

`kit.py` `mesh.py` `bake.py` `noise.py`와 `build.py`의 `slim`·`order`는 AN-2를 만드는 도구(`tools/an2/`)도 함께 씁니다. 고치면 두 모형의 결과가 다 바뀔 수 있습니다.

모양을 고친 뒤에는 `python clear.py`로 움직이는 부위끼리 부딪치지 않는지(20초쯤), `python holes.py build/vulcan`으로 틈에서 조각의 안쪽이 보이지 않는지(15초쯤; 게임은 뒷면을 그리지 않아 그런 틈으로 뒤가 비침) 봅니다. 게임 화면에서 틈을 볼 때는 `vulcan_show.tscn`의 `--holes`를 씁니다. `views.py`는 블렌더로 정해진 방향에서 찍어 봅니다. 게임의 빛에서 보려면 `godot/tests/vulcan_show.tscn`을 씁니다(쓰는 법은 `vulcan_show.gd` 첫머리).

## 틀

+z가 총이 보는 쪽(끄는 고리도 이쪽), +x가 왼쪽(탄약통), y가 위(m), 땅이 0. 뼈의 차례는 `rig.py`의 `NAMES`와 `vulcanart.gd`의 상수가 같아야 하고, 자세는 `build.py`가 메시에 함께 넣는 기준 자세 셋(`ref`)으로 `run.tscn -- --only=vulcan`이 견줍니다. 재질의 색과 거칠기는 여기가 아니라 `vulcanart.gd`의 `MATS`에 있어, 색만 바꿀 때는 다시 만들지 않아도 됩니다.

## 낮음의 가벼운 짝

발칸의 메시나 그림을 다시 만들면 짝도 다시 만듭니다(1.110.0). 낮음 화질과 웹판, 앱이 씁니다(`Gfx.shape()`, `Gfx.pic()`).

```bash
godot --headless --path godot -s ../tools/light_mesh.gd -- art/vulcan/vulcan=2
python3 tools/half_pictures.py godot/art/vulcan/vulcan_mask.webp godot/art/vulcan/vulcan_label.webp
GODOT=godot ./tools/pack_res.sh godot/art/vulcan/vulcan_low.res
```

그림자만 만드는 메시의 짝(`vulcan_shade_low.res`, 2 cm 안에서 줄여 9,400 삼각형; 낮음에서 그림자 그림의 한 칸은 7.8 cm)은 `build.sh`가 `vulcan_shade.res`와 함께 만듭니다((다음 버전)). 이것도 `tools/pack_res.sh`를 거칩니다.

짝이 낡으면 `run.tscn -- --only=grades`가 알려 줍니다.
