# 최종장1 강릉 공군 기지의 그림, 소리, 음악 만들기 ((다음 버전))

최종장1(`godot/scripts/final/`)이 쓰는 그림 석 장, 효과음 51개(26가지), 음악 여섯 곡을 만드는 도구입니다. 최종장2의 효과음 15개(11가지)와 음악 다섯 곡도 여기서 만듭니다(`sound2.py`, `music2.py`). 게임을 고치기만 할 때는 필요 없습니다. 결과가 이미 저장소에 있습니다(`godot/art/airbase/`, `godot/sounds/f1_*.wav`·`f2_*.wav`, `godot/music/f1_*.ogg`·`f2_*.ogg`).

기지의 건물과 땅, 적기와 작은 드론, 낙하산병은 그림이나 도구 없이 게임이 켜질 때 코드로 짓습니다(`airbaseart.gd`, `jetart.gd`, `raidart.gd`). 발칸, AN-2, 샛별 둘, 신궁과 두 군인은 저마다의 도구가 있습니다(`tools/vulcan`, `tools/an2`, `tools/saetbyol`, `tools/singung`).

**지어낸 곳입니다.** 이름만 강릉 공군 기지이고, 활주로와 건물의 자리, 뒤의 산줄기, 앞바다는 실제 기지나 실제 지형을 본뜬 것이 아닙니다.

## 돌리기

파이썬 묶음은 발칸 것과 같습니다(`tools/vulcan/README.md`의 `uv venv …` 줄: numpy, scipy, numba, Pillow). 음악은 ffmpeg(libvorbis)도 씁니다. 난수가 모두 정해져 있어 돌릴 때마다 같은 결과가 나옵니다.

```bash
PY=$PWD/build/vulcan/venv/bin/python
$PY tools/airbase/sea.py godot/art/airbase/sea.webp         # 바다의 물결 (몇 초)
$PY tools/airbase/trees.py godot/art/airbase/trees.webp     # 나무 여섯 그루 (몇십 초)
$PY tools/airbase/sky.py godot/art/airbase/sky.webp         # 하늘 (몇 분; 뒤에 0.25를 적으면 작은 미리보기)
$PY tools/airbase/sound.py [이름 앞부분 …]                    # 효과음 (이름을 주면 그것만)
$PY tools/airbase/music.py [low mid high | film | won | lost]  # 음악 (싸움의 세 층은 늘 함께)
$PY tools/airbase/sound2.py [이름 앞부분 …]                   # 최종장2의 효과음
$PY tools/airbase/music2.py                                  # 최종장2의 음악
python3 tools/half_pictures.py godot/art/airbase/sky.webp     # 하늘을 다시 만들었으면 낮음의 짝도
godot --headless --path godot --import
```

그림을 다시 만들어도 `.import`는 저장소의 것을 그대로 씁니다(손실 압축의 질, 밉맵). 그다음 시험은 `run.tscn -- --only=airbase,afilm,ascreens`(최종장2의 것은 `gscreens`)입니다.

## 그림

| 파일 | 만드는 것 | 게임이 쓰는 법 |
| --- | --- | --- |
| `sea.py` → `sea.webp` (512 × 512) | 바람이 일으키는 물결의 크기 분포(필립스 분포)를 거꾸로 푼 48 m짜리 물결 조각. 기울기 둘과 물마루의 뾰족함을 담습니다 | 크기와 방향을 달리해 겹쳐 흘리고, 물마루에 거품을 얹습니다(`AirbaseArt`의 바다 셰이더) |
| `trees.py` → `trees.webp` | 솔잎을 하나하나 그어 만든 바닷가 소나무 넷과 넓은잎나무 둘을 옆에서 본 것. 빛깔과 겉이 향하는 쪽을 두 줄로 | 멀리 선 나무의 카드에 바르고 해의 방향으로 다시 밝힙니다 |
| `sky.py` → `sky.webp` | 이른 아침의 하늘 한 바퀴: 부피가 있는 뭉게구름을 해 쪽으로 다시 재어 밝히고, 새털구름과 등 뒤의 산줄기를 넣습니다 | 하늘의 둥근 천장에 그대로 바릅니다. 구름을 미리 셈해 두어서 게임은 느려지지 않습니다 |

해의 자리(앞에서 오른쪽으로 62도, 높이 24도)는 `sky.py`의 `SUN_AZ`·`SUN_EL`과 스테이지의 빛(`style`의 `sunOff`)이 같아야 합니다.

## 소리와 음악

- 무엇이 언제 나는지와 만든 법은 `godot/AUDIO.md`의 "최종장1의 소리와 음악"에 있습니다.
- 효과음은 스테이지 4 드론의 소리 도구(`tools/make_drone_sounds.py`)의 함수를, 음악은 여왕벌의 음악 도구(`tools/make_queen_music.py`)의 악기와 연주회장 울림을 그대로 씁니다. 그 둘을 고치면 여기의 소리도 바뀝니다.
- 영상의 음악은 `music.py`의 `CUTS`에 맞춰 지었습니다. 영상의 장면이 바뀌는 때(`finalfilm.gd`의 `CUTS`)를 고치면 둘을 함께 고치고 `music.py film`을 다시 돌립니다. 다르면 `--only=afilm`이 알려 줍니다.
- 들어 볼 다른 폴더에 쓰려면 `AIRBASE_SOUNDS=폴더`, `AIRBASE_MUSIC=폴더`를 앞에 적습니다.
