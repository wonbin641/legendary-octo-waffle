# 고릴라 만들기 ((다음 버전))

스테이지 3의 거대 고릴라와 그가 부르는 졸개들, 3-1의 고릴라(`godot/scripts/gorillaart.gd`의 `GorillaArt`)가 쓰는 메시 여섯(몸 셋, 긴 털 셋)과 그림 셋을 이 판의 주인이 준 사진 다섯 장(앞, 옆, 뒤, 위, 아래)에서 만듭니다. 게임을 고치거나 내보낼 때는 필요 없습니다: 결과가 `godot/art/gorilla/`에 들어 있습니다. 모양이나 털을 고칠 때만 씁니다. 네 발로 뛰는 발의 차례와 가슴을 두드리는 박자는 주인의 동영상 둘에서 쟀고 `gorillaart.gd`의 `PACE`와 `BLOWS`에 있습니다(소리는 `tools/make_gorilla_sounds.py`).

## 돌리기

사진은 저장소에 없습니다(이 판의 주인의 것). `build/gorilla/photos/`에 `front.png`, `side.png`(왼쪽을 봄), `rear.png`, `above.png`, `below.png`로 넣습니다. 숫자들은 그 사진들의 픽셀에서 잰 것이라 다른 사진으로는 안 됩니다. 꾸러미는 코뿔소(`tools/rhino/README.md`)와 같고 `build/gorilla/venv`에 둡니다.

```bash
GODOT=godot ./tools/gorilla/build.sh
```

6분쯤 걸립니다(코어 넷). 같은 사진과 같은 꾸러미면 `godot/art/gorilla/`의 파일 열하나가 바이트까지 똑같이 나옵니다(빈 폴더에서 처음부터 돌려 견줌). 뒤의 것만 다시 하려면 어디부터인지 적습니다(예: 가죽의 색만 고쳤으면 `./tools/gorilla/build.sh bake`, 긴 털만 고쳤으면 `./tools/gorilla/build.sh hair`). 자리는 환경 변수로 바꿉니다: `GORILLA_PHOTOS`, `GORILLA_WORK`, `PYTHON`. 마지막 단계가 `./tools/pack_res.sh`와 `tools/half_pictures.py`(낮음과 앱이 쓰는 절반 크기의 그림)까지 돌립니다.

## 차례

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| cut | `cut.py` | 사진의 밝은 바탕을 떼고 고릴라만 남긴 가림판을 만듭니다(bake와 hair가 읽음) |
| body | `sdf.py` `body.py` | 몸통, 목과 머리(정수리의 볏, 눈썹뼈, 콧구멍, 입술, 귀), 주먹 등을 땅에 댄 팔과 손, 엄지가 벌어진 발을 거리함수로 합쳐 2.6 mm 격자에서 겉면을 뽑습니다. 입은 다문 채로 입술 사이와 입 속이 비어 있어 턱뼈로 벌립니다. 긴 털은 겉면에 넣지 않습니다(hair가 심음) |
| half | `half.py` | 왼쪽 반만 남겨 거리함수의 겉면에 정확히 붙입니다(오른쪽은 끝에서 거울로) |
| weights | `bones.py` `weights.py` | 뼈 71개의 자리와, 겉면을 따라 번지게 한 뼈의 몫. 한가운데의 점은 왼쪽 뼈와 오른쪽 뼈를 똑같이 따라가서 다리를 벌려도 배가 갈라지지 않습니다. `pose.py`로 굽혀 봅니다 |
| low | `low.py` | 가까이의 가죽: 얼굴·입·귀·손·발은 촘촘하게, 몸통은 성기게 |
| unfold | `unfold.py` | 눈에 덜 띄는 곳에 솔기를 두고 펼칩니다(블렌더의 펼치기, `bpy`). 얼굴은 두 배 촘촘하게 |
| texel | `texel.py` | 그림의 칸마다 몸의 어디인지 |
| bake | `views.py` `fur.py` `bake.py` | 사진 다섯 장의 카메라를 맞추고(팔·다리·몸통마다 따로 폄), 색은 넓게 털결과 주름은 좁게 섞습니다. 등이 은빛이고 배가 검어서 사진 속 빛은 조금만 지웁니다(다 지우면 은빛 등까지 지워짐). 어느 사진에도 없는 곳은 이웃 색을 겉면 위로 번지게 합니다. 엉덩이와 사타구니의 가운데는 사진을 쓰지 않고 둘레의 털로 덮습니다 |
| final | `parts.py` `final.py` | 거울로 붙이고 눈알·잇몸·이빨·혀·손톱·발톱을 심어 거리마다의 메시 셋으로 |
| hair | `fur.py` `hair.py` | 긴 털: 살갗에서 결을 따라 일어선 휜 털 묶음(가까이 12,000묶음쯤, 묶음마다 여러 가닥). 색은 묶음이 난 자리의 가죽 그림에서, 모양은 그려 둔 털 무늬로 오려 냅니다. 어깨와 팔은 길고 등은 짧고 얼굴·가슴·손발은 맨살입니다 |
| game | `game.py` `../lion/pack.gd` `../rhino/pack.gd` | 그림을 webp로, 메시를 Godot의 `.res`로, 절반 크기의 그림까지 |

그림 셋: `gorilla_coat`(가죽과 짧은 털의 색; 긴 털도 여기서 색을 읽음), `gorilla_bump`(살의 기울기 둘, 그늘), `gorilla_strands`(털 묶음을 오려 내는 무늬). `.import`(손실 압축, 밉맵)는 저장소에 함께 있습니다(`godot/.gitignore`에서 뺌).

눈으로 볼 때: `look.py`(덩어리를 사진과 나란히), `seen.py`(가죽 그림을 입힌 몸), `hairshot.py`(털까지), `fur.py`(털의 길이). 그림은 `build/gorilla/out/`에 남습니다. 움직이는 모습은 게임의 코드 그대로 도는 `godot/tests/gorilla_show.tscn`으로 봅니다(쓰는 법은 그 스크립트의 첫머리). `rast.py`(작은 그리기)는 코뿔소의 것을 함께 씁니다. `place.py`는 자리입니다.

## 틀

+z가 앞, +x가 동물의 왼쪽, y가 위(m). 네 발로 섰을 때 정수리까지 1.66 m, 뒤꿈치에서 손까지 1.76 m. 게임은 이것을 두목은 3배, 졸개와 3-1의 것은 1.15배로 세웁니다. 뼈의 차례와 자리는 `bones.py`와 `gorillaart.gd`의 `REST`가 같아야 합니다(가운데 열셋, 왼쪽 것 스물아홉, 그다음 오른쪽 스물아홉).
