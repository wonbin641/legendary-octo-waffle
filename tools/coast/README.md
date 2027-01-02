# 밤의 해안 진지 만들기 (1.121.0)

최종장2(발칸 야간 사격)의 맵과 소리와 음악을 만드는 도구입니다. 게임에서는 `godot/scripts/final/coast.gd`의 `Coast`가 이 파일들로 해안을 세우고, 빛은 `nightlook.gd`와 `night.gd`가 그때그때 곱합니다.

주인이 정한 것(C-ㄴ-17): 발칸 네 대는 중심에서 중심까지 12 m, 20 m 뒤에 신궁포대(5 × 5 × 6 m의 직육면체, 옥상에 신궁과 은색 쇠파이프 울타리, 외벽을 돌아 오르는 계단), 언덕의 높이는 해수면에서 15 m쯤, 발칸 둘레에 1 m쯤 쌓은 모래주머니.

**나머지 배치는 지어낸 것입니다.** 실제 해안이나 부대의 배치가 아닙니다. 부대 이름과 표어는 없고, 표지에는 자리의 번호와 흔한 경고만 있습니다. 신궁포대와 발전기 같은 것은 겉모습만 있는 배경입니다.

## 돌리기

파이썬 묶음은 발칸의 것 그대로입니다(`../vulcan/README.md`의 "돌리기").

```bash
PY=$PWD/build/vulcan/venv/bin/python GODOT=godot ./tools/coast/build.sh
```

네 코어에서 빛 굽기까지 4분쯤 걸립니다(자료 받기와 소리는 빼고). 뒤의 것만 다시 하려면 어디부터인지 적습니다: `./tools/coast/build.sh coast`(`get` `pictures` `coast` `game` `sound`). 모양만 볼 때는 `ROUGH=1`을 붙입니다.

| 단계 | 파일 | 하는 일 |
| --- | --- | --- |
| get | `get.py` | 실물을 찍은 재질과 바위, 소품을 Poly Haven에서 받음. 저장소에는 넣지 않음 |
| pictures | `surfaces.py` | 재질 열여섯을 한 장으로(`../field/surfaces.py`의 셈) |
| | `signs.py` | 번호판과 경고판, 벽의 얼룩, 바퀴 자국 |
| | `props.py` | 바위와 소품의 삼각형을 줄이고 그림 한 장에 모음. 바위는 동해안의 빛깔로, 멀리서 볼 성긴 모양(`_far`, 다섯 가운데 하나)도 함께 |
| | `../field/plants.py` | 소나무(걸어 다니는 기지의 것 그대로) |
| coast | `build.py` | `places.py`가 놓은 것(발칸에서 볼 때 하늘과 맞닿는 능선의 소나무도)을 모두 짓고, 점마다 빛을 굽고(`night.py`), 물가까지의 거리와 땅의 높이를 그림 두 장에 적음 |
| game | `pack.gd` | 메시와 배치를 Godot의 `.res`로. 바위의 성긴 모양은 고운 것과 한 메시에, 모래주머니는 엔진이 줄인 모양 셋을 더해 담음(어느 것을 그릴지는 `coast.gd`의 `BAGS`·`ROCKS`·`ALL`이 화질마다 정함). 끝으로 `tools/pack_res.sh`로 내용은 그대로 두고 더 작게 |
| sound | `sound.py`, `music.py` | 밤바다, 조명탄, 전투기, 비호의 소리와 음악 "버티는 밤" |

어디가 땅이고 물인지는 `land.py`의 셈 하나가 정합니다. 게임의 `coastland.gd`는 그 셈을 적어 둔 그림(`plan.res`)을 읽으므로, 땅을 고치면 `coast`부터 다시 돌립니다. 브리핑의 지도(`godot/scripts/final/coastmap.gd`)에 그려진 물가와 등고선은 `map.py`가 찍어 주는 네 줄을 붙인 것입니다(`run.tscn -- --only=coastal`이 땅과 견줌). 비호가 올라오는 흙길(`land.py`의 `DRIVE`·`DRIVE_W`: 뒤의 길에서 뒷문까지 깎고 돋운 비탈)도 거기 있습니다. 그 길로 비호가 다니는 선은 게임 쪽(`godot/scripts/final/rescue.gd`의 `RAMP`·`WAYS`)이라, 길을 옮기면 둘을 함께 고치고 `run.tscn -- --only=biho,coastal`을 돌립니다.

## 빛

밤이라 해가 없고, 조명탄이 뜨고 질 때마다 빛이 달라집니다. 그래서 점마다 "얼마나 밝은지"가 아니라 "어디의 빛이 얼마나 닿는지"를 굽습니다: 하늘이 트인 만큼, 작은 붉은 등, 바다 쪽 조명탄의 빛이 되비친 것, 그리고 바다 쪽 하늘이 보이는 만큼. 게임이 지금 떠 있는 조명탄의 세기를 곱합니다. 가까운 조명탄 하나의 그림자만 살아 있는 그림자입니다.

점마다의 수는 실수에 나눠 담습니다: 바이트 넷짜리 칸은 가벼운 렌더러(OpenGL)가 첫 바이트만 읽습니다. 점은 재질마다 1.6~9 m에 하나이고, 신궁포대의 벽만 50 cm에 하나입니다(넓게 두면 벽에 붙은 환기구의 그늘이 그을음처럼 번짐; `build.py`).

## 소리와 목소리

- `sound.py`: 모두 셈으로 만든 소리입니다. 총소리와 폭발은 최종장1의 것(`../airbase/sound.py`), AN-2와 드론이 나는 소리는 `../an2`와 `../saetbyol`의 것을 함께 씁니다.
- `music.py`: 라단조, 1분에 104박, 직접 지은 곡입니다. 여는 영상의 장면이 바뀌는 때(`CUTS`)는 `nightfilm.gd`의 `NIGHT`와 같아야 하고 시험이 견줍니다.
- `voice.py`: 사령부의 브리핑과 말소리입니다. **모두 기계가 만든 목소리입니다.** 사람을 녹음하거나 흉내 낸 것이 아니고, 이름도 실제 부대도 아닙니다. 말하기 모델은 Supertonic 2(Supertone, <https://huggingface.co/Supertone/supertonic-2>; 코드는 MIT, 모델은 OpenRAIL-M이고 만든 소리에는 권리를 주장하지 않음), 바로 들리는지는 받아쓰기 모델 faster-whisper(MIT)가 봅니다. 두 모델은 저장소에도 게임에도 넣지 않습니다. 글은 게임의 표 하나(`NightRaid.lines()`)에서 받아 오므로, 브리핑의 글을 고치면 그 줄만 다시 만듭니다:

```bash
GODOT=godot python voice.py <말하기 모델 폴더> --hear=<받아쓰기 모델 폴더> --takes=5 --again=1 f3_c21
```

만든 뒤에는 `godot --headless --path godot --import`와 `node godot/tests/web_sound.js`를 돌립니다.

## 자료의 출처

모두 Poly Haven의 CC0입니다(<https://polyhaven.com/license>, 누구나 어디에나 써도 되고 이름을 밝히지 않아도 됨). 고마움으로 만든 사람을 적습니다.

- 재질: Charlotte Baglioni(sand_03, withered_grass, dirt), Dimitrios Savva(damp_beach_sand_02), Dario Barresi·Rico Cilliers(rock_face_03), Amal Kumar(sparse_grass, painted_plaster_wall), Rob Tuytel(grass_path_3, coast_sand_03, green_metal_rust, wood_planks_dirt), Dario Barresi·Charlotte Baglioni(concrete_wall_008), Dimitrios Savva·Rico Cilliers(concrete_floor_worn_001), Jenelle van Heerden·Sergej Majboroda(asphalt_04, corrugated_iron_02), colormass·Rico Cilliers(hessian_230)
- 바위: Jenelle van Heerden·Rico Cilliers(namaqualand_cliff_01), Dario Barresi·Rico Cilliers(namaqualand_cliff_02), Greg Zaal·Rico Cilliers(namaqualand_boulder_02), Dario Barresi·Jenelle van Heerden(namaqualand_boulder_03, _05), Jenelle van Heerden(namaqualand_boulder_04)
- 소품: Prabhjinder Singh(wooden_military_crate), Jack Mavar(old_military_crate), DanKit(ammo_box), Jorge Camacho(Barrel_01), Ulan Cabanilla(metal_jerrycan_green), James Ray Cock(portable_generator), Amal Kumar(concrete_road_barrier_02), Mateusz Sadek(vintage_radio_transceiver), MP(old_tyre)
- 소나무: Rob Tuytel·Rico Cilliers(pine_tree_01)

주인이 보내 준 그림과 영상은 눈으로만 보았고 저장소에 넣지 않았습니다.

## 보면서 고치기

`godot/tests/final_show.tscn -- --stage=30 --spots=… --flares=…`로 어디서든 어떤 빛에서든 찍습니다(쓰는 법은 그 스크립트의 첫머리). 싸움은 `raid_bot.tscn -- --stage=30`으로 솜씨가 다른 봇들을 견줍니다. 시험은 `run.tscn -- --only=coastal,nightraid,nfilm,nscreens`, 협동은 `node godot/tests/coop_check.js --only=f2`입니다.
