# 거인의 부인 만들기 ((다음 버전))

스테이지 5-2를 깬 뒤의 컷씬과 귓속의 안내자로 나오는 거인의 부인(`godot/scripts/giant/wife_art.gd`의 `WifeArt`)의 메시, 그림, 머리카락, 몸짓을 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/wife/`와 `godot/scripts/giant/wife_bones.gd`에 들어 있습니다. 모양이나 칠이나 몸짓을 고칠 때만 씁니다. 회상에 나오는 남편과, 그녀가 올라서는 손과 귀는 [`tools/man`](../man/README.md)에서 만듭니다.

- **주인이 준 그림 여덟 장과 영상 세 개의 여자입니다**(C-ㄹ-20: "지금 모델 대신 이 모델을 가능한 모든 방법을 써서 이거랑 똑같이 만들고 최고화질로 만들고 모션도 동영상처럼 자연스럽게 만들어"). 앞머리가 눈썹까지 내려온 검은 머리를 높이 묶고, 이음매가 밝은 검정 운동복, 골지 흰 양말, 흰 운동화, 왼쪽 손목에 은팔찌 둘. 그림과 영상은 이 공개 저장소에 없고 어디에도 보내지 않았습니다. 다시 맞추려면 있어야 합니다.
- **누가 보아도 어른입니다.** 거인의 아내이므로, 그림의 얼굴보다 턱과 볼 아래가 조금 길고 날씬하고 눈이 2.5% 작으며 키는 머리의 7.2배입니다(`grown.py`). 키는 신발을 신고 1.58 m입니다.
- **옷은 언제나 입고 있습니다.** 운동복은 살과 함께 하나의 메시이고, 어느 거리의 모양에도 들어 있습니다. 천은 무광이고 몸의 작은 굴곡을 따라가지 않으며, 만드는 동안에도 몸만 따로 그리지 않습니다(`clay.py`가 거절합니다).
- 신발은 새로 디자인한 것이고 상표가 없습니다. 영상 셋 가운데 몸짓을 가져온 것은 첫째와 셋째입니다.
- 바탕이 되는 사람 메시와 그 모양을 바꾸는 값, 이와 혀, 표정의 단위는 MakeHuman의 자료이고 CC0(누구나 자유롭게)입니다. MakeHuman의 프로그램 코드(AGPL)는 쓰지 않습니다. 그림과 영상을 읽는 데 쓴 신경망은 mediapipe(Apache-2.0), BiRefNet(MIT), Real-ESRGAN(BSD-3), Marigold의 노멀 판(Apache-2.0)이고, 모두 이 컴퓨터에서 돌렸으며 게임에는 들어가지 않습니다.

## 돌리기

```bash
uv venv -p 3.11 build/wife/venv && uv pip install --python build/wife/venv/bin/python bpy==4.5.* numpy==1.26.4 scipy numba pillow opencv-python-headless embreex meshoptimizer==0.2.30a0 xatlas trimesh torch diffusers
uv venv -p 3.11 build/wife/finders && uv pip install --python build/wife/finders/bin/python mediapipe opencv-python-headless onnxruntime numpy scipy pillow
```

환경 변수(모두 저장소 밖의 자리): `WIFE_WORK` 만드는 자리(없으면 `build/wife`; 나온 것은 그 안의 `w/`, 보는 그림은 `out/`), `WIFE_REF` 주인의 그림 여덟 장(`a_34l.jpg` 비스듬히, `b_backlow.jpg` 뒤에서 낮게, `c_top.jpg` 위, `d_high.png` 앞 위, `e_low.png` 앞 아래, `f_side.png` 왼쪽 옆, `g_front.png` 앞, `h_back.png` 뒤), `$WIFE_WORK/vid/v1.mp4`와 `v3.mp4` 영상, `$WIFE_WORK/models/` mediapipe의 세 파일과 BiRefNet lite(onnx), `WIFE_E2E` Marigold 노멀 망, `WIFE_ESR` Real-ESRGAN의 값, `WIFE_MH` MakeHuman의 자료(`tools/giant/README.md`와 같은 것), `WIFE_CC0` MakeHuman의 CC0 묶음, `WIFE_GAME` 가져오기를 마친 게임 폴더(없으면 저장소의 `godot`), `GODOT`.

```bash
./build.sh see      # 그림에서 읽기: 관절과 얼굴의 자리, 오려 내기, 무엇이 무엇인지, 크게, 면이 기운 방향
./build.sh fit      # 몸과 얼굴을 여덟 장에 맞추기(여러 번 되풀이하며 눈으로 봄. 아래의 "맞추기")
./build.sh head     # 다듬은 얼굴에서 머리카락, 눈꺼풀, 그늘, 얼굴의 그림
./build.sh suit     # 옷: 단, 천, 이음매, 바느질, 드리우기, 양말과 신발과 팔찌
./build.sh flesh    # 살이 어깨·엉덩이·팔꿈치·무릎에서 어떻게 밀리는지(한 시간쯤)
./build.sh films    # 두 영상의 뼈대, 웃는 얼굴, 게임의 몸짓
./build.sh pack     # 모두 묶어 godot/art/wife/와 wife_bones.gd로(6분쯤)
./build.sh hands    # 그림 여덟 장의 손 모양(다섯 분쯤). hands.py를 고쳤으면 다음에 films를 다시
./build.sh grips    # 병과 창살을 쥐고 가슴과 무릎에 얹는 손을 살갗으로 맞추기(두 분쯤; 나온 줄을 giant_tale.gd에 손으로 옮김)
./build.sh laugh    # 두 몸짓의 표정을 영상의 얼굴에 한 번 더 맞추기(네 번 되풀이, 20분쯤)
./build.sh guide    # 안내판의 얼굴 여덟 장
```

그다음 `run.tscn -- --only=wife,secret,guide,packs`를 돌립니다. 하나만 고쳤으면 그 단계와 `pack`만 돌립니다(예: 머리카락은 `$PY locks.py && ./build.sh pack`).

### 맞추기

`fit`은 명령 하나로 끝나는 일이 아니었습니다. 그림 여덟 장은 그림 만드는 프로그램이 그린 것이라 서로 한 사람의 몸과 꼭 맞지 않고, 신경망이 읽은 자리는 만화풍 얼굴에서 몇 mm씩 어긋납니다. 그래서 돌리고, 그림 위에 겹쳐 보고(`over.py`, `seeit.py`, `close.py`), 어긋난 표시점을 눈으로 다시 찍고, 또 돌렸습니다. 결과는 `w/head2_c.npz`(그림 그대로의 얼굴)와 `w/head4.npz`(어른으로 다듬은 뒤), `w/clean_D.npy`(몸)에 남습니다.

머리의 틀은 둘입니다: **그림의 틀**(다듬기 전; 색과 머리카락을 그림에서 읽을 때)과 **게임의 틀**(다듬은 뒤). `head4.npz`가 둘을 잇습니다.

## 파일마다 하는 일

| 파일 | 하는 일 |
| --- | --- |
| `place.py` `ras.py` `simp.py` `loops.py` | 자리들 / 작은 z버퍼와 카메라 / 메시 줄이기(meshoptimizer) / 눈꺼풀과 입술을 따라가는 점의 줄 |
| `mpstill.py` `mpvid.py` `matte.py` `labels.py` `bigger.py` `lean.py` | 그림과 영상에서 관절·손·얼굴의 자리 / 사람만 오려 내기 / 천·살·머리카락·신발 가르기 / 네 배로 크게 / 면이 기운 방향 |
| `base.py` `fit.py` `skin.py` `hands.py` | 바탕의 어른 여자와 거인과 같은 뼈 57개 / 여덟 장에 한꺼번에 맞추기(모양의 값, 관절, 카메라) / 값으로 안 되는 나머지를 윤곽까지 매끄럽게 / 손은 MakeHuman의 깨끗한 손으로 바꾸고, 엄지와 손바닥의 길이는 그림과 게임의 손을 같은 신경망으로 읽어 견준 만큼 줄임(`LONG`). 손가락의 뼈도 새 손의 마디 안으로 옮깁니다(`w/clean_J.npy`, `pose.rests`: 이것이 없으면 손가락이 마디가 아닌 곳에서 굽음) |
| `faceview.py` `facefind.py` `facemarks.py` `face.py` `facefit.py` `prep.py` `relief.py` | 얼굴: 표시점 478개가 메시의 어디인지, 맞추기, 귀와 턱 밑, 입체(그림의 기운 방향까지) |
| `grown.py` `whole.py` | 어른으로 다듬기 / 곱게 나눈 온몸(그림의 틀과 게임의 틀). 어깨 위와 바깥의 모서리를 둥글게 하는 것도 `whole.py`의 `shoulders` |
| `colour.py` `blend.py` `paint.py` `crease.py` `eye.py` `lash.py` `lidfit.py` | 그림의 색에서 빛을 떼어 살빛을 읽고, 얼굴의 그림 4096 × 2048(눈썹은 한 올씩, 눈화장, 입술), 입과 콧구멍의 그늘, 눈, 속눈썹 한 올씩, 눈동자를 가리는 눈꺼풀의 선 |
| `bodypic.py` `bodycol.py` | 팔·어깨·목·손의 그림(손마디와 손톱까지). 손의 색도 그림의 손과 같은 자리끼리 견준 값입니다: 손등은 아래팔만큼 희고, 손마디와 손가락이 붉고, 손끝이 가장 붉음 |
| `hem.py` `suit.py` `seams.py` `sew.py` `drape.py` `trim.py` `shoe.py` | 운동복의 단(팔 둘레의 깊이는 `armholes`: 여섯 장이 서로 달라 가운데로), 팽팽한 천, 밝은 이음매, 바느질과 가장자리(단 가까이에서 그물을 3 mm로 나눈 뒤 자르고, 자른 자리의 바늘 같은 삼각형을 없앰), 오목한 곳을 건너는 천, 양말과 팔찌, 신발 |
| `vest.py` `tuck.py` | 팔을 들 때 살은 움직이고 천은 몸통에 남아 살 위로 미끄러지는 만큼 / 컷씬과 두 영상의 자세 251개를 모두 잡아 보고, 어느 자세에서든 어깨끈과 팔 둘레의 가장자리를 넘는 살을 끈 밑으로 눌러 넣기(대부분 1 mm 안쪽; `pack.py`가 부릅니다) |
| `locks.py` | 머리카락 1,627 가닥다발: 빗어 넘긴 머리, 앞머리와 옆머리, 묶은 머리, 잔머리. 앞머리는 그림에 보이는 갈래마다(`KEY`), 묶은 머리의 끝은 여덟 점으로(`TIPS`) 모이고 몇 가닥은 삐져나옵니다(`ASTRAY`). 흔들리는 사슬 여덟. 그림의 머리와 어디가 다른지는 `hairdiff.py gafh`(빨강은 우리 것만, 파랑은 그림에만) |
| `looks.py` `mouth.py` `smiles.py` `filmed.py` | 표정 열여섯과 눈 감기, 이와 혀, 영상의 웃음 두 가지를 읽어 얼굴로 |
| `flesh_in.py` `flesh/` | 살이 어떻게 밀리는지: 거인과 같은 셈(`tools/giant/flex.py`)을 그녀의 크기와 자세 서른여섯으로. 몸의 모양을 조금만 고쳤으면 다시 풀지 않아도 됩니다: `flesh_in.py`와 `flesh/flexed.py`만 돌리면 풀 때의 몸(`w/flex/w/solved.npz`)과 달라진 만큼을 뼈를 따라 옮깁니다 |
| `calib.py` `headpose.py` `hems.py` `mocap.py` `fingfit.py` `takes.py` `takes.gd` | 영상의 몸짓: 찾은 자리가 뼈의 어디인지, 머리가 향한 쪽, 바짓단, 프레임마다의 뼈대와 카메라, 손가락, 게임의 몸짓으로(선 발은 붙들고, 가는 발은 띄우고, 손은 몸에서 떼거나 얹음; 입술에 댄 손끝은 영상의 렌즈로 본 자리에서 입술에 닿게 하고, 팔과 엄지가 그것을 따라감: `takes.lay`) |
| `outline.py` | 신경망이 찍은 관절은 골반의 기울기와 뒤꿈치를 드는 몸짓을 절반쯤 놓칩니다. 그래서 `mocap.py`의 마지막 단계가 영상에서 가장 또렷한 것, 곧 검은 옷의 윤곽을 읽어 골반과 두 다리를 그 위에 얹습니다. 혼자 돌리면(`outline.py v1 v3`) 게임의 몸짓과 영상의 옷이 겹치는 넓이를 알려 줍니다 |
| `swing.py` | 묶은 머리의 흔들림. 게임은 묶은 머리를 매달린 밧줄로 셈합니다(`WifeArt.Rig.sway`; 여기의 `_run`과 숫자까지 같아야 하니 한쪽을 고치면 다른 쪽도 고칩니다). 영상의 머리는 어떤 밧줄보다 크게 날려서, 프레임마다 묶은 머리가 보이는 자리를 읽고 밧줄이 거기 놓이게 하는 작은 힘(옆과 앞뒤, 가장 셀 때도 머리 무게의 0.9배)을 찾아 몸짓의 마지막 두 칸에 넣습니다. 그대로 두면 영상에서 평균 4.0점과 3.6점(화면의 폭이 720점), 넣으면 1.0점과 0.8점 벗어납니다. 머리에 가려 영상에서 보이지 않는 때는 밧줄에 맡깁니다 |
| `mpgame.py` `smiled.py` | 얼굴을 두 번째로 읽기. 얼굴 찾는 신경망은 옆을 돌아본 얼굴의 웃음을 다문 입으로 읽습니다. 그래서 게임의 얼굴도 영상의 렌즈로 그려(`wife_show.tscn -- --take=v3 --cams=… --box=face --quick`) 같은 신경망에 보이고(`mpgame.py`), 두 얼굴의 478곳이 어긋난 만큼을 게임의 표정 여덟(미소, 이를 보이는 웃음, 벌린 입, 감은 눈, 크게 뜬 눈, 볼, 올린 눈썹, 내린 눈썹)이 얼마나 더 있어야 하는지로 풉니다(`smiled.py`). 웃을 때 윗니 아래의 어두운 틈의 높이도 함께 맞춥니다. 그리고 읽고 고치기를 네 번쯤 하면 표정마다 0.06 안으로, 입술 사이는 1 mm 안팎으로 맞습니다. 얼굴이 옆으로 다 돌아가 찾지 못하는 때는 눈으로 읽은 값(`EYE`)입니다 |
| `facediff.py` | 게임에서 찍은 몸짓의 얼굴을 영상의 얼굴과 같은 신경망으로 읽어 견주고, 웃을 때 모자라거나 지나친 만큼을 `filmed.py`에 넘깁니다(없으면 없는 대로 돌아갑니다) |
| `posejson.py` | 그림 여덟 장의 자세와 카메라(`w/poses.json`; 보는 장면 `wife_show.tscn`이 씀) |
| `mphands.py` `handfit.py` | 그림 여덟 장의 손: 손마다 관절 스물하나를 아홉 번 읽어(`mphands.py`) 여덟 장이 함께 쓰는 편안한 손 하나와 장마다의 작은 차이로 풉니다(`handfit.py`: 아래팔의 비틀림, 손목, 손가락). 게임의 손도 그려 같은 신경망으로 읽으면(`./build.sh hands`가 세 번 되풀이) 신경망이 늘 틀리게 보는 만큼이 빠집니다. 그 편안한 손은 컷씬에서 늘어뜨린 손이 됩니다(`WifeBones.EASY`, 손을 말하는 말의 `easy`) |
| `grips.py` | 물건을 쥐는 손. 장면마다의 팔과 물건의 자리(`wife_show.tscn -- --held=…`)를 읽고, 가까이에서 보는 메시의 손 살갗이 물건에 닿되 그 속으로 들어가지 않게 손목의 자리와 손의 방향과 손가락 마디 열다섯과 벌림 다섯을 풉니다. 손은 펴진 채로 손바닥 쪽에서 다가와 손바닥, 손가락의 뿌리, 끝의 차례로 닿습니다. 빈 병(왼손은 밑, 오른손은 뒤), 플라스크, 창살, 가슴에 얹은 손, 앉아서 허벅지에 얹은 손의 여섯입니다. 나온 줄은 `giant_tale.gd`의 `UNDER`·`BEHIND`·`FLASK`·`BAR`·`HEART`·`LAP`이고, 맞는지는 `run.tscn -- --only=secret`이 봅니다 |
| `pack.py` `pack.gd` `pics.py` | 모두를 메시 넷(가까이, 중간, 멀리, 가벼운 것)과 표와 그림으로 |
| `guideface.py` | 게임의 모델로 찍은 작은 얼굴 여덟 장(`godot/tests/wife_face.tscn`)을 한 장으로 |
| `clay.py` `dressed.py` `over.py` `seeit.py` `close.py` `facelook.py` `earlook.py` `handlook.py` `armlook.py` `leanlook.py` `seamlook.py` `shoelook.py` `hairlook.py` `fleshlook.py` `posed.py` `posedlook.py` `skinny.py` `cover.py` `unfold.py` `zoom.py` | 만드는 동안 보거나 재는 것(옷을 입은 모습으로) |

게임의 모델을 그대로 보려면 `godot/tests/wife_show.tscn`을 씁니다(아무 쪽에서나, 그림의 카메라로, 또는 영상의 카메라 앞에서 몸짓을; 쓰는 법은 그 스크립트의 첫머리).

## 크기

| | 점 | 삼각형 | 파일 |
| --- | --- | --- | --- |
| 가까이 / 중간 / 멀리 | 294,382 / 42,207 / 10,556 | 560,235 / 76,059 / 17,014 | 7,287,739 / 1,201,619 / 294,729 B |
| 가벼운 것(낮음, 웹판, 앱: 어느 거리에서나 하나) | 27,828 | 48,614 | 755,977 B |
| 머리카락의 표 / 가벼운 짝 | 1,627 다발 | 가까이에서 다발마다 48올 | 678,000 / 253,780 B |
| 표정과 살과 옷이 밀리는 표 / 가벼운 짝 | | | 3,617,153 / 275,909 B |
| 두 영상의 몸짓(10초씩) | | | 106,374 B |

그림은 얼굴 4096 × 2048, 몸 4096 × 3328, 눈 1024 × 1024, 신발 2048 × 1100이고, 반 크기의 짝(`*_s.webp`)이 있습니다. 큰 것은 웹판과 앱에 담지 않습니다(`godot/export_presets.cfg`의 `exclude_filter`, `run.tscn -- --only=packs`가 봄). 그림의 `.import`는 손으로 적은 것이라(손실 0.94, 밉맵) 지우지 않습니다.

## 틀

+z가 앞, +x가 그녀의 왼쪽, y가 위. 도구 안에서는 미터이고 신발 바닥이 −0.8712, 게임에서는 거인과 같은 25.5배에 바닥이 0입니다. 쉬는 자세는 그림의 자세(팔을 43도쯤 벌리고 팔꿈치를 조금 굽힘)입니다. `wife_bones.gd`는 도구가 만드는 파일이라 손으로 고치지 않습니다.

## 알고 있는 약점

- `build.sh`를 `see`부터 `guide`까지 한 번에 돌려 본 적은 없습니다. 단계마다 따로 돌리며 만들었고, 중간 파일(`w/`)은 저장소에 없습니다.
- 그림 여덟 장과 윤곽이 겹치는 넓이는 85~93%입니다. 아래에서 본 그림(e)이 가장 덜 맞습니다: 그 그림의 목선과 신발 앞코가 다른 그림들과 다릅니다. 팔 둘레의 앞은 옆 그림(f)보다 1.5 cm쯤 덜 파였습니다: 그대로 파면 앞 그림(g)과 어긋나고 겨드랑이에서 옷 끝이 비어져 나옵니다.
- 두 영상에서 왼쪽 어깨가 12 mm쯤 바깥에 있고, 몸 앞에서 빠르게 지나가는 손은 영상과 몇 cm 다를 수 있습니다(손이 몸을 뚫지 않게 옮겼습니다).
- 자세 서른여섯에 없는 자세(예: 팔을 등 뒤로 깊이 돌리기)에서는 어깨 살에 각이 질 수 있습니다. 새 몸짓이 그런 자세를 쓰면 `flesh/flesh.py`의 `ARM`·`LEG`에 더하고 `flesh`부터 다시 합니다.
