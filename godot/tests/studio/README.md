# 촬영소 (1.111.0)

스팀에 올릴 영상과 스크린샷을 찍는 도구입니다. 자동 플레이 봇이 진짜 게임에서 싸우고, 따로 둔 카메라가 그것을 찍습니다. 내놓는 판에는 들어가지 않습니다(`tests/`). 찍은 것은 저장소 밖의 `../film/`에 놓입니다.

**같은 장면 파일은 늘 같은 싸움을 냅니다.** 그래서 창 없이 고르고(`dry`, `check`, `find`), 고른 것만 최고 화질로 찍습니다(`shot`).

## 명령 (윈도우의 Git Bash, 저장소의 맨 위에서)

Godot 4.7은 저장소 옆의 `engine/`에 있어야 합니다. 저장 폴더를 따로 써서 플레이어의 저장을 건드리지 않습니다.

```bash
bash godot/tests/studio/studio.sh                      # 할 수 있는 일의 목록
bash godot/tests/studio/studio.sh find 2 4 --who=man   # 스테이지 2를 씨앗 넷으로 60초씩: 볼만한 때 다섯
bash godot/tests/studio/studio.sh check s2_horde       # 장면 파일을 두 번 돌려 기준을 봄 (이름이 없으면 모두, 9분쯤)
bash godot/tests/studio/studio.sh shot s2_horde        # 찍기 -> ../film/s2_horde.mp4 (1분쯤)
bash godot/tests/studio/studio.sh sheet s2_horde       # 아홉 장을 모은 그림
bash godot/tests/studio/trailer.sh films               # 순서표(trailer.json)에 있는데 아직 없는 영상 찍기
bash godot/tests/studio/trailer.sh make                # 순서표대로 트레일러 만들기
bash godot/tests/studio/trailer.sh stills              # 스크린샷
bash godot/tests/studio/trailer.sh check               # 스팀의 규격에 맞는지
```

클라우드 세션(리눅스)에서는 `studio.sh` 대신 엔진을 바로 부릅니다:

```bash
godot --headless --fixed-fps 60 --path godot res://tests/studio/studio.tscn -- --shot=s2_horde --level=low --trace --check
godot --headless --fixed-fps 60 --path godot res://tests/studio/find.tscn -- --stage=2 --seed=3 --who=man
godot --headless --fixed-fps 60 --path godot res://tests/studio/livetest.tscn
```

`check`의 기준: 카메라가 벽 속에 0장, 대상이 가려진 것이 10% 아래, 한 프레임에 도는 각도 2도 아래, 두 번의 싸움이 같음. 게임이 바뀌면 싸움도 달라지니, 다시 찍기 전에 `check`부터 돌립니다.

## 장면 파일 (`shots/<이름>.json`)

| 칸 | 뜻 |
| --- | --- |
| `stage`, `seed`, `from` | 스테이지의 내부 번호, 씨앗, 싸움의 몇 초부터 찍을지 |
| `who` | `man`, `woman`: 3인칭(주인공이 보임). 없으면 1인칭이고 서로 다른 싸움입니다 |
| `bot` | `fight`, `hold`(서서 쏘기), `walk`(쏘지 않고 걷기), `run`(앞으로 달리기: 동물을 탔을 때도), `still`. 장면마다 따로 줄 수 있음 |
| `hand` | 봇의 눈이 한 프레임에 도는 각도의 끝(2.5도). `eye`와 `third`로 찍을 때는 1.7이 보기 좋음 |
| `mode`, `race` | 스테이지 6의 모드와 종족 |
| `do` | `[초, 명령]`: 게임의 시험용 명령(`main.gd`의 `command`). 틀린 이름은 오류 없이 지나갑니다 |
| `shots` | 카메라의 차례 |

카메라(`kind`)는 `eye`, `third`(게임의 것), `follow`(뒤나 옆에서 따라가기), `hero`(주인공을 앞에서 돌기), `orbit`(하나를 돌기), `rail`(점들을 잇는 길), `still`(세워 두기), `path`(촬영 모드에서 날아간 길)입니다. 칸마다의 뜻은 `cams.gd`의 첫머리에 있습니다. 모두 `secs`, `fov`(처음과 끝), `slow`(배속), `dof`(흐린 배경), `shake`, `hud`를 받습니다.

## 촬영 모드 (`live.tscn`)

사람이 카메라를 직접 날려 보며 길을 정하는 모드입니다. F1이 도움말입니다. F9로 점을 찍고 F10을 두 번 누르면 `shots/live1.json`처럼 저장되고, `studio.sh shot live1`이 그 싸움을 다시 내어 찍습니다. 저장한 파일이 같은 싸움을 내는지는 `studio.sh live`가 봅니다. 내가 직접 싸운 것(F8)은 다시 만들 수 없습니다.

## 순서표 (`trailer.json`)

`cuts`의 한 줄이 영상 한 토막입니다: 어느 영상(`film`)의 몇 초부터(`from`) 몇 마디(`bars`), 싸움 소리의 크기(`sound`), 앞 토막에서 넘어오는 법(`join`: 없으면 바로, `black`, `white`). 한 마디는 `bar`초(160 BPM의 네 박, 1.5초)라 장면이 늘 박자에 바뀝니다. `stills`는 스크린샷이고, `clean`은 피와 폭력이 없다고 사람이 보고 적은 표시입니다.

`PC_BENCH.md`는 진짜 그래픽카드에서 잰 성능입니다(`studio.sh bench 1 high`).
