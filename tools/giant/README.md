# 전격의 거인 만들기 1.102.0

스테이지 5-2의 보스 "전격의 거인"(`godot/scripts/giant/`의 `GiantArt`)이 쓰는 메시 셋, 표정과 살 움직임의 표, 그림 일곱을 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/giant/`에 들어 있습니다. 모양이나 칠을 고칠 때만 씁니다.

- 체형, 얼굴, 근육의 결, 살빛, 팬티의 자리는 이 판의 주인이 준 그림 넷(아래에서, 위에서, 뒤, 오른쪽)에서 쟀습니다. 살빛은 그림에서 빛을 걷어 내고 칠했습니다. 그림은 저장소에 없습니다.
- 바탕이 되는 사람 메시, 그 모양을 바꾸는 값(target), 뼈의 몫, 표정의 값은 MakeHuman의 자료이고 CC0(누구나 자유롭게)입니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다.
- 그림에서 살갗이 어느 쪽으로 기울었는지는 공개된 신경망 `GonzaloMG/marigold-e2e-ft-normals`(Apache-2.0)로 읽었습니다. 이 컴퓨터 안에서만 돌고, 그림은 어디에도 보내지 않습니다. 신경망의 값은 저장소에 넣지 않습니다.
- 이, 잇몸, 혀, 눈알, 살결의 모공은 도구가 직접 만듭니다.

## 돌리기

그림은 `build/giant/ref/`에 `1.jpg`(아래에서 본 앞), `2.jpg`(위에서 본 앞), `3.jpg`(뒤), `4.jpg`(오른쪽)로 넣습니다(1500×2000). `mask.py`, `marks.py`, `nrm.py`의 숫자들은 그 그림들의 픽셀에서 잰 것이라 다른 그림으로는 안 됩니다. MakeHuman의 자료는 `build/giant/mh/`에 받습니다(`tools/elder/README.md`와 같은 a8bc2d5).

```bash
uv venv build/giant/venv && uv pip install --python build/giant/venv/bin/python numpy==1.26.4 scipy opencv-python-headless numba xatlas embreex meshoptimizer==0.2.30a0 jax==0.4.38 torch diffusers transformers safetensors
```

```bash
PY=$PWD/build/giant/venv/bin/python GODOT=godot ./tools/giant/build.sh
```

처음부터 하면 그림을 읽는 `read`가 가장 오래 걸립니다(그래픽 카드가 없으면 조각 하나에 몇 분, 조각은 48개쯤). 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 얼굴 표정만 고쳤으면 `./tools/giant/build.sh head`). 자리는 환경 변수로 바꿉니다: `GIANT_REF`, `GIANT_MH`, `GIANT_E2E`, `GIANT_WORK`.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| fit | `mask.py` `pick0.py` `marks.py` `fit.py` `skin.py` `align.py` | 그림에서 사람을 오려 내고, 바탕 메시의 비율·관절과 그림 넷의 카메라를 한꺼번에 맞춘 다음, 남은 차이는 살갗을 부드럽게 옮겨 윤곽선과 표식에 맞춥니다 |
| read | `nrm.py` | 그림 조각마다 살갗이 기운 쪽을 신경망으로 읽습니다 |
| carve | `uvs.py` `comp.py` `tidy.py` `dense.py` `carve.py` `cloth.py` | 메시를 잘게 나누고(19만 점), 읽은 기울기대로 근육과 힘줄을 새깁니다. 귀·코·눈꺼풀은 새기기 전에 바로잡고, 턱뼈 모서리는 새긴 뒤에 고르게 폅니다(골이 울퉁불퉁하게 나옴). 팬티의 허리와 밑단은 그림의 경계를 따라 돕니다 |
| paint | `bake.py` `tex.py` | 그림 넷에서 살빛을 읽어 빛을 걷어 내고 몸과 머리 두 장으로 칠합니다. 그림들의 몫은 6 mm에 걸쳐 서로 스며들고, 어느 그림에도 없는 자리는 둘레의 살에서 이어 채웁니다(전에는 칼로 자른 듯한 금이 남음). 근육 사이의 골은 새긴 모양을 재서 더 짙게 합니다. 팬티의 띠·솔기·박음질은 그려 넣습니다 |
| head | `head.py` | 입과 눈의 안쪽, 눈알, 이·잇몸·혀, 턱의 축, 표정 여섯(분노, 벌림, 포효, 미소, 감음, 부릅뜸) |
| flex | `flex.py` | 몸속을 점으로 채워 자세 스물다섯 가지로 움직여 보고, 살갗의 점마다 어느 뼈를 얼마나 따르는지를 구합니다. 뼈만으로 안 되는 나머지는 살이 더 밀리는 만큼으로 적습니다: 어깨와 엉덩이는 팔다리마다 여덟 가지, 팔꿈치와 무릎은 굽은 각도(137도를 1로 한 x)의 x, x², x³ 셋(`game.py`의 `flexed`). 여기 없는 자세와 많이 다른 몸짓은 살이 찌그러지니, 그런 몸짓을 새로 만들면 `flex.py`의 `ARM`이나 `LEG`에 더합니다 |
| game | `pore.py` `puff.py` `sky.py` `game.py` `pack.gd` `round.gd` | 거리마다의 메시 셋, 표정과 살 움직임의 표, 그림의 요철을 게임의 틀로. 자세 스물다섯마다 광선으로 살이 서로 가리는 정도를 재서 표의 네 번째 칸에 넣고(접힌 팔꿈치 안쪽, 겨드랑이, 무릎 뒤가 그때만 어두워짐), 뒤에서 스치는 빛이 닿지 않는 오목한 곳은 점의 색의 네 번째 칸에 넣습니다. 뼈의 자리는 `godot/scripts/giant/giant_bones.gd`로. `puff.py`는 김·먼지·연기의 구름 열여섯 조각(`giant_puff.webp`), `sky.py`는 컷씬에서 무너지는 도시의 하늘(`giant_sky.webp`)입니다. 둘은 주인의 그림 없이도 만들어집니다 |

그림 일곱의 `.import`(손실 압축, 밉맵)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌).

게임에 담는 표는 둘입니다((다음 버전)): `giant_looks.res`(메시 셋의 것 모두)와 `giant_looks_s.res`(중간과 먼 메시의 것만). 그래픽 낮음과 웹판·앱은 가까운 메시 대신 중간 메시를 쓰고(`GiantArt.fine()`), 이 표와 반 크기 그림(`*_s.webp`, `tools/half_pictures.py`)만 씁니다. 그림을 다시 만들면 반 크기도 다시 만듭니다.

`round.gd`((다음 버전))는 메시 셋과 표에서 눈에 보이지 않는 자릿수를 떼어 냅니다. 숫자의 끝자리는 잡음이라 묶이지 않아서, 이것만으로 네 파일이 5.5 MB에서 3.8 MB가 됩니다. 남기는 것은 점의 자리 1/1024 m(키 43 m의 거인이니 사람으로는 0.04 mm), 움직임의 표 1/512 m, 그림의 자리 1/16화소, 살갗이 향하는 쪽 0.2도 안입니다. 고친 앞뒤를 같은 자리에서 찍어 견주면 차이가 45~74 dB입니다. 여러 번 돌려도 같은 파일이 나옵니다.

눈으로 볼 때: `look.py`(새긴 모양), `tex.py`(칠한 모습), `facelook.py`(표정). 그림은 `build/giant/out/`에 남습니다. `place.py`는 자리, `human.py`는 바탕 메시, `ras.py`는 카메라와 그리기입니다. `manbase.py`는 사람이던 때의 거인을 만들 때 쓰는, 그림에 맞춘 몸과 뼈와 얼굴입니다(`build.sh`가 `head`까지 끝난 뒤 한 번; 옷을 입히는 것은 `tools/wife/man.py`).

## 틀

+z가 앞, +x가 거인의 왼쪽, y가 위. 도구 안에서는 키 1.85 m의 사람이고, 게임에서는 23.8배(43 m)입니다. `giant_bones.gd`는 `game.py`가 만드는 파일이라 손으로 고치지 않습니다.
