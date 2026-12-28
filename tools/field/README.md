# 걸어 다닐 수 있는 강릉 공군 기지 만들기 (1.110.0)

1.119.0까지의 최종장2(지상전)가 쓰던 맵입니다. (다음 버전)에 그 스테이지는 지우고 맵은 뒤에 쓰려고 보관합니다(주인의 말, ㄱ-44와 ㄱ-45). 지금은 어느 스테이지에서도 갈 수 없고 내놓는 게임에도 담지 않습니다(`PackList.KEPT`).

최종장1에서 언덕 위의 발칸으로 지키던 강릉 공군 기지를 걸어 내려가 볼 수 있게 한 것입니다. 언덕과 울타리 안(360 × 360 m)을 팔 닿는 데서 봐도 되게 새로 짓는 도구입니다. 울타리 밖과 활주로, 바다와 산은 최종장1의 것(`godot/scripts/final/airbase.gd`)을 그대로 씁니다. 게임에서는 `field.gd`의 `Field`가 이 파일들로 기지를 세우고, `fieldart.gd`가 셰이더를, `fieldland.gd`가 땅의 높이를 맡습니다.

**배치는 지어낸 것입니다.** 실제 강릉 기지의 배치도가 아닙니다. 부대 이름과 표어, 건물 번호, 계기판의 숫자도 모두 지어냈습니다. 탄약고와 레이더 같은 것은 겉모습만 있는 배경이고 속은 비었습니다.

## 돌리기

파이썬 묶음은 발칸의 것 그대로입니다(`../vulcan/README.md`의 "돌리기").

```bash
PY=$PWD/build/vulcan/venv/bin/python GODOT=godot ./tools/field/build.sh
```

네 코어에서 빛 굽기까지 5분쯤 걸립니다(자료 받기는 빼고). 뒤의 것만 다시 하려면 어디부터인지 적습니다: `./tools/field/build.sh base`(`get` `pictures` `base` `game`). 모양만 볼 때는 `ROUGH=1`을 붙이면 빛을 거칠게 굽습니다.

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| get | `get.py` | 실물을 찍은 재질, 소품, 나뭇잎을 Poly Haven에서 받음(301개). 저장소에는 넣지 않음 |
| pictures | `surfaces.py` | 재질 열여섯을 평균 색으로 나눠 한 장으로(그래서 같은 재질을 어떤 색으로도 칠함) |
| | `signs.py` | 표지, 게시판, 상황판의 글씨와 바닥의 자국 |
| | `props.py` | 소품 30가지를 삼각형을 줄이고 그림 한 장에 모음 |
| | `plants.py` | 소나무 넷과 활엽수 둘, 울타리 나무, 풀포기. 가지를 짓고 찍은 잎을 붙임. 멀리서 쓸 옆모습도 찍음 |
| base | `build.py` | `places.py`가 놓은 것을 모두 짓고, 점마다 빛을 굽고(`bake.py`), 땅의 그늘과 숨을 자리(`cover.py`)를 셈함 |
| game | `pack.gd` | 메시를 Godot의 `.res`로. 끝으로 `tools/pack_res.sh`로 내용은 그대로 두고 더 작게 |

무엇이 어디 있는지는 `places.py`에, 어떻게 생겼는지는 `works.py`(탄약고, 엄체호, 관제탑, 레이더, 울타리…), `office.py`(작전본부의 안팎), `house.py`(벽과 창), `ruin.py`(무너진 데), `cars.py`(트럭과 지프, 낙하산)에 있습니다. 땅은 `ground.py`입니다: 언덕과 폭탄 구덩이의 높이가 게임의 `fieldland.gd`와 같은 셈이라, 한쪽을 고치면 다른 쪽도 고칩니다.

## 빛

하늘빛과 되비친 빛은 미리 구워 점에 담고(반사 두 번), 해의 그늘은 게임이 가까이에서만 살아 있는 그림자로 바꿔 그립니다. 점마다 담는 여섯 수는 실수 두 개에 나눠 넣습니다: 바이트 넷짜리 칸은 가벼운 렌더러(OpenGL)가 첫 바이트만 읽습니다.

## 자세한 정도

작은 것은 가까이에서만 그립니다(`stuff.py`의 `lod`): 0 늘 보이는 큰 것, 1과 2 가까운 것, 3 둥글고 많은 것(모래주머니, 바퀴)의 고운 모양, 4 그것의 멀리서 쓸 네모난 모양. 소품과 나무도 거리에 따라 가벼워집니다.

## 길과 숨을 자리

게임의 길 찾기 그물은 한 칸이 1 m입니다. 문은 가운데가 칸의 가운데(예: 116.5 m)에 오게 놓습니다. 그러지 않으면 좁은 문이 막힌 것으로 잡힙니다. 막는 상자의 종류가 `floor`인 것(방바닥)은 길을 막지 않습니다.

`cover.py`는 상자들만 보고 몸을 숨길 자리를 찾습니다(1,749곳). 자리마다 열여섯 쪽으로 "앉으면 가려지고 서면 너머로 쏠 수 있는지", "벽 뒤에서 왼쪽·오른쪽으로 한 걸음 나가 쏠 수 있는지"를 적습니다. 적과 전우가 이것으로 숨고 쏩니다(`godot/scripts/final/covers.gd`).

## 자료의 출처

모두 Poly Haven의 CC0입니다(<https://polyhaven.com/license>, 누구나 어디에나 써도 되고 이름을 밝히지 않아도 됨). 고마움으로 만든 사람을 적습니다.

- 재질: Amal Kumar(painted_plaster_wall, sparse_grass, rubble, grey_tiles), Rob Tuytel(white_plaster_02, grass_path_3, burned_ground_01, green_metal_rust, wood_planks_dirt), Dario Barresi·Charlotte Baglioni(concrete_wall_008), Dimitrios Savva·Rico Cilliers(concrete_floor_worn_001), Jenelle van Heerden·Sergej Majboroda(asphalt_04, corrugated_iron_02), Charlotte Baglioni(withered_grass, dirt), colormass·Rico Cilliers(hessian_230)
- 소품: Amal Kumar(concrete_road_barrier, _02), Prabhjinder Singh(wooden_military_crate), Jack Mavar(old_military_crate), DanKit(ammo_box), Jorge Camacho(Barrel_01), Serhii Khromov(barrel_03), Ulan Cabanilla(metal_jerrycan_green, metal_office_desk, medical_box, small_lpg_tank), MP(old_tyre), James Ray Cock(portable_generator, utility_box_01, _02, flood_lights), Monsta3D(exterior_aircon_unit), Rico Cilliers·Yann Kervran(power_box_01), Gonçalo Felício(fire_hydrant), UM JOORIN(korean_fire_extinguisher_01), Brian Speight(old_military_compressor), Mutanzom3D(hand_truck), Yann Kervran·John Hutcheson(metal_tool_chest), GurJas Studios(metal_trash_can), Rahul Chaudhary(cardboard_box_01), Ethan Place(SchoolChair_01), Mateusz Sadek(vintage_radio_transceiver), PeterM(projector_screen), Arrangemonk(classic_laptop), Jule Bielitz(industrial_storage_cart), PierreB3D(cement_bag)
- 나무와 풀: Rob Tuytel·Rico Cilliers(pine_tree_01, grass_medium_01, dandelion_01, weed_plant_02), Rico Cilliers(tree_small_02, grass_medium_02), James Ray Cock·Jenelle van Heerden(searsia_burchellii)

## 보면서 고치기

`godot/tests/final_show.tscn -- --stage=26 --spots=…`로 어디서든 찍습니다(쓰는 법은 그 스크립트의 첫머리). 소품과 재질의 색은 `surfaces.py`와 `props.py`의 표에서, 자리는 `places.py`에서 고칩니다.

- `python tools/field/holes.py <중간 결과 폴더>`: 걸어 다닐 수 있는 6,000곳에서 사방을 보아 벽의 뒷면이 보이는 몫을 셉니다(뚫려 보이는 벽; 0.02 % 밑이어야 함). 벽이나 문을 옮기면 돌립니다.
- `python3 -I tools/field/map.py <찍은 그림.png>`: 위에서 찍은 그림으로 작전 지도의 바탕(`map.webp`)을 만듭니다(찍는 법은 그 도구의 첫머리). 기지를 바꾸면 다시 돌립니다.
- 시험은 `run.tscn -- --only=ground,goals,gscreens,grades`입니다.
