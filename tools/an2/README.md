# AN-2 만들기 (1.102.0)

최종장 1의 적 복엽기(`godot/scripts/an2art.gd`의 `An2Art`)가 쓰는 메시 셋과 그림 다섯을 만드는 도구입니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/an2/`에 들어 있습니다. 모양이나 때, 무늬, 글씨를 고칠 때만 씁니다.

**게임에 띄워 놓고 보는 모형입니다.** 이 판의 주인이 준 그림 다섯 장(옆, 위, 아래, 앞, 뒤)과 사진 한 장, 영상 하나를 보고 비율을 맞추고, 널리 알려진 전체 크기(윗날개 18.18 m, 아랫날개 14.24 m, 길이 12.7 m)로 늘렸습니다. 도면이 아닙니다. 양옆의 기관총은 특정한 총을 옮긴 것이 아니라 멀리서 기관총으로 보이는 단순한 모양이고, 겉모습뿐입니다.

그림과 영상은 저장소에 없습니다(이 판의 주인의 것). 위장 무늬만은 그림에서 '어느 자리가 무슨 색인지'를 뽑아 둔 지도 `camo.png`가 있어, 그림이 없어도 똑같이 만들어집니다. 무늬를 다시 뽑을 때만 그림이 필요합니다(`camo.py`).

## 돌리기

파이썬 묶음은 발칸 것과 같습니다(`tools/vulcan/README.md`의 `uv venv …` 줄; 여기에 `xatlas`를 더함). 기본 조각, 삼각형으로 나누기, 굽기는 `tools/vulcan/`의 `kit.py` `mesh.py` `bake.py` `noise.py`와 `build.py`의 `slim`·`order`를 그대로 씁니다.

```bash
PY=$PWD/build/vulcan/venv/bin/python GODOT=godot ./tools/an2/build.sh
```

5분쯤 걸립니다. 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 때만 고쳤으면 `./tools/an2/build.sh paint`, 글씨만 고쳤으면 `… pictures`). 중간 결과의 자리는 `AN2_WORK`로 바꿉니다.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| (겉면) | `form.py` | 동체·엔진 덮개·날개·꼬리의 면을 수식으로 정합니다. 조각도, 무늬와 이음매의 지도도 모두 이것을 씁니다 |
| (모양) | `hold.py` `body.py` `nose.py` `wings.py` `tail.py` `gear.py` `crew.py` | 겉면에서 조각을 떼어 내는 함수들 / 동체와 객실, 문, 창 / 엔진과 프로펠러 / 두 겹 날개와 기둥, 줄 / 꼬리 / 바퀴다리 / 조종석, 사람 넷, 기관총 |
| | `rig.py` | 조각 3천여 개를 뼈 30개에 나누고, 움직임(프로펠러, 조종면, 플랩, 슬랫, 다리, 문, 총, 머리)을 풉니다 |
| mesh | `build.py` | 삼각형으로 나누고, 뒤집힌 조각을 바로잡고, 뒷면이 보이는 얇은 판에 안쪽 면을 덧대고, 밖에서 보이지 않는 삼각형을 걷어 내고, 겉면 지도에서의 자리(UV2)를 줍니다 |
| uv | `build.py` | 4096 그림 한 장에 펼칩니다(1 m에 200픽셀쯤) |
| bake, paint | `build.py` `wear.py` | 구석의 그늘과 볼록한 모서리 / 흙, 기름, 빗물, 벗겨진 곳 |
| pack | `build.py` | 거리마다의 가벼운 단계 넷과 그림자용 메시까지 `an2.bin`으로. 객실 안의 점에는 표시를 붙입니다(`room`: 게임이 해를 열린 문으로만 들임) |
| pictures | `pictures.py` `skin.py` `marks.py` `camo.py` | 때 그림, 이음매와 리벳의 지도, 표식과 글씨, 위장 무늬의 지도를 webp로 |
| game | `pack.gd` | 메시 셋(전체, 그림자용, 유리)을 Godot의 `.res`로(뼈의 축과 표식의 자리도 그 안에) |
| (소리) | `sound.py` | 엔진과 프로펠러가 나는 소리 고리 셋(`godot/sounds/a2_*.wav`)을 합성합니다((다음 버전)). `build.sh`와 따로 돌립니다: `python tools/an2/sound.py`(numpy와 scipy, 10초쯤). 셈에 쓰는 함수는 `tools/saetbyol/sound.py`의 것이고, 게임에서는 `JetVoice`(`scripts/jetvoice.gd`)가 자리와 방향으로 섞습니다 |

## 겉면을 그리는 법

비행기는 커서(18 m) 겉면을 그림 한 장에 다 그리면 가까이에서 흐려집니다. 그래서 겉면은 색 그림이 없고, 아래의 '지도'들을 읽어 셰이더가 그 자리에서 그립니다. 아무리 가까이 가도 경계와 이음매가 또렷합니다.

- `an2_camo.webp`(2048 × 1024, 한 칸 15 mm): 자리마다 다섯 색 가운데 무엇인지. 경계는 셰이더가 뿌린 페인트처럼 그립니다.
- `an2_lines.webp`: 가장 가까운 판 이음매·갈비뼈·골까지의 거리(0.5 mm 눈금)와 종류. 리벳, 나사, 천의 띠, 골이 진 판을 셰이더가 이것으로 그립니다.
- `an2_index.webp`와 `an2_mark.webp`: 자리마다 어떤 표식인지와, 표식 여덟 가지의 그림.
- `an2_mask.webp`(4096 × 4096): 구석의 그늘, 때, 닳은 모서리. 모든 조각이 함께 씁니다.

뒤의 `.import`(압축, 밉맵)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌). 자리만 적힌 `lines`와 `index`는 값이 섞이면 안 되므로 밉맵이 없습니다.

## 보면서 고치기

- `python prev.py 나올곳.png body,wings side`: 짓는 중의 모양을 블렌더로 찍어 봅니다.
- `python fit.py 그림폴더 나올곳.jpg`: 이 판의 주인의 그림에 모델의 윤곽을 겹쳐 봅니다(그림이 있어야 함).
- 게임의 빛에서 보려면 `godot/tests/an2_show.tscn`을 씁니다(쓰는 법은 `an2_show.gd` 첫머리).
- `python holes.py build/an2`(20초쯤): 게임은 뒷면을 그리지 않아 틈으로 조각의 안쪽이 보이면 그 자리로 뒤가 비칩니다. `an2_show.gd`의 스물여섯 자리에서(쉬는 자세와 다 연 자세) 그런 점을 세고, 어느 조각의 안쪽인지 많은 차례로 적습니다(지금은 본 점 1,059만 개 가운데 1,289개). 게임 화면에서는 `an2_show.tscn`의 `--holes`가 그런 점을 분홍으로 칠합니다.

## 틀

+z가 기수, +x가 비행기의 왼쪽, y가 위(m). 원점은 프로펠러 축 높이의 무게중심쯤이고(프로펠러 면이 z = 3.90), 땅에 서면 이 틀이 9.8도 들립니다(`an2art.gd`의 `stand()`). 뼈의 차례는 `rig.py`의 `NAMES`와 `an2art.gd`의 상수가 같아야 하고, 자세는 `build.py`가 메시에 함께 넣는 기준 자세 셋(`ref`)으로 `run.tscn -- --only=an2`가 견줍니다. 재질의 색과 거칠기는 여기가 아니라 `an2art.gd`의 `PAINTS`와 `MATS`에 있어, 색만 바꿀 때는 다시 만들지 않아도 됩니다.

## 낮음의 가벼운 짝

AN-2의 메시나 그림을 다시 만들면 짝도 다시 만듭니다((다음 버전)). 낮음 화질과 웹판, 앱이 씁니다(`Gfx.shape()`, `Gfx.pic()`).

```bash
godot --headless --path godot -s ../tools/light_mesh.gd -- art/an2/an2=2
python3 tools/half_pictures.py godot/art/an2/an2_mask.webp godot/art/an2/an2_camo.webp godot/art/an2/an2_mark.webp
GODOT=godot ./tools/pack_res.sh godot/art/an2/an2_low.res
```

짝이 낡으면 `run.tscn -- --only=grades`가 알려 줍니다.
