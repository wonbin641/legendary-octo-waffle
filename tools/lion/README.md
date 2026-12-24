# 사자 만들기 (1.103.0)

스테이지 3·3-1·3-2의 사자(`godot/scripts/lionart.gd`의 `LionArt`)가 쓰는 메시 아홉(몸 셋, 수사자의 털 셋, 암사자의 털 셋)과 그림 넷을 이 판의 주인이 준 사진 다섯 장(앞, 옆, 뒤, 위, 아래)에서 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/lion/`에 들어 있습니다. 모양이나 털을 고칠 때만 씁니다. 포효의 박자는 주인의 동영상에서 쟀고 `lionart.gd`의 `ROAR`에 있습니다(소리는 `tools/make_lion_sounds.py`).

## 돌리기

사진은 저장소에 없습니다(이 판의 주인의 것). `build/lion/photos/`에 `front.png`, `side.png`, `back.png`, `top.png`, `underside.png`로 넣습니다. 숫자들은 그 사진들의 픽셀에서 잰 것이라 다른 사진으로는 안 됩니다. 꾸러미는 코뿔소(`tools/rhino/README.md`)와 같고 `build/lion/venv`에 둡니다.

```bash
GODOT=godot ./tools/lion/build.sh
```

4분쯤 걸립니다(코어 넷). 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 가죽의 색만 고쳤으면 `./tools/lion/build.sh bake`, 갈기만 고쳤으면 `./tools/lion/build.sh mane`). 자리는 환경 변수로 바꿉니다: `LION_PHOTOS`, `LION_WORK`, `PYTHON`. 메시를 새로 만들었으면 끝에 `./tools/pack_res.sh`를 돌립니다(파일의 크기를 줄임).

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| body | `shape.py` `body.py` | 갈기를 걷어 낸 옆 윤곽을 곳마다의 폭으로 부풀리고(겹조화 보간), 다리·발가락·귀·꼬리·얼굴(눈구멍, 코, 입술, 입 속)을 거리함수로 합쳐 2.4 mm 격자에서 겉면을 뽑습니다. 입은 다문 채로 입술 사이와 입 속이 비어 있어 턱뼈로 벌립니다 |
| half | `half.py` | 왼쪽 반만 남겨 거리함수의 겉면에 정확히 붙입니다(오른쪽은 끝에서 거울로) |
| weights | `bones.py` `weights.py` | 뼈 52개의 자리와, 겉면을 따라 번지게 한 뼈의 몫. `pose.py`로 굽혀 봅니다 |
| low | `low.py` | 세 거리의 가죽: 머리·입·귀·발은 촘촘하게, 몸통은 성기게 |
| unfold | `unfold.py` | 눈에 덜 띄는 곳에 솔기를 두고 펼칩니다(블렌더의 펼치기, `bpy`). 얼굴은 두 배 촘촘하게 |
| texel | `texel.py` | 그림의 칸마다 몸의 어디인지 |
| bake | `views.py` `bake.py` | 사진 다섯 장의 카메라를 맞추고, 사진마다 짧은 털만 골라 사진 속 빛을 지운 뒤 색은 넓게 털결은 좁게 섞습니다. 갈기 밑처럼 어느 사진에도 없는 곳은 이웃 색을 겉면 위로 번지게 합니다 |
| mane | `manehull.py` `maneflow.py` `quilt.py` `mane.py` | 갈기: 사진의 윤곽으로 부풀린 덩어리(귀 둘레는 오목하게 팜) 위에, 사진에서 읽은 결을 따라 휜 털 묶음을 기왓장처럼 겹겹이 얹습니다. 묶음마다 제가 향한 쪽의 사진에서 색을 입고, 그려 둔 털 무늬로 오려 냅니다. 사진에서 털이 아닌 곳(얼굴, 등, 턱 밑의 그늘)은 비우고 `quilt.py`가 바로 옆의 진짜 털을 조각보처럼 이어 채웁니다. 턱수염, 팔꿈치와 배의 술, 귀 털, 꼬리 술도 여기서 만듭니다 |
| final | `parts.py` `final.py` | 거울로 붙이고 눈알·눈꺼풀·잇몸·이빨·혀·발톱·수염을 심어 거리마다의 메시 셋으로 |
| game | `game.py` `pack.gd` `../rhino/pack.gd` | 그림을 webp로, 메시를 Godot의 `.res`로 |

그림 넷: `lion_coat`(짧은 털의 색), `lion_bump`(살의 기울기 둘, 젖은 정도, 그늘), `lion_mane`(갈기의 색), `lion_strands`(털 묶음을 오려 내는 무늬). `.import`(손실 압축, 밉맵)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌).

눈으로 볼 때: `look.py`(덩어리), `show.py`(가죽 그림을 입힌 몸), `seen.py`(게임에 넣을 메시), `hairshot.py`(털까지), `facecmp.py <front|side> ...`(사진과 같은 투영으로 나란히). 그림은 `build/lion/out/`에 남습니다. 움직이는 모습은 게임의 코드 그대로 도는 `godot/tests/lion_show.tscn`으로 봅니다(쓰는 법은 그 스크립트의 첫머리). `rast.py`(작은 그리기)는 코뿔소의 것을 함께 씁니다. `place.py`는 자리입니다.

## 틀

+z가 앞, +x가 동물의 왼쪽, y가 위(m). 이마까지 1.52 m(갈기까지 1.68 m), 코에서 늘어뜨린 꼬리까지 2.41 m. 게임은 이것을 1.5배로 세웁니다(`Lab.LION_SCALE`). 뼈의 차례와 자리는 `bones.py`와 `lionart.gd`의 `REST`가 같아야 합니다(가운데 열여덟, 왼쪽 것 열일곱, 그다음 오른쪽 열일곱).
