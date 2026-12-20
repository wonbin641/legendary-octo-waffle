# 야르 07 · 스테이지 5-4 「거실 — 해 질 녘의 왈츠」 제작 지시서

다른 AI가 이 문서 하나로 장난감 세계의 다섯 번째 방, **거실**을 만들 수 있게 썼어요. 말로 된 바람이 아니라 **코드로 된 계약서**예요. 이름·숫자·자료 구조·상태표·악보·셰이더·시험이 모두 코드 블록에 있고, 받는 AI는 그 이름과 숫자를 그대로 옮겨 적으면서 몸통을 채우면 돼요.

- 게임: 야르 07 (Yarr! 07) **1.89.0** (커밋 e13bbb0, 2026년 12월 20일 기준). 저장소 https://github.com/wonbin641/legendary-octo-waffle
- 이 파일: https://wonbin641.github.io/legendary-octo-waffle/download/stage5-4-living-room-guide.md
- 만들 판: **1.90.0** (기능이라 마이너를 올림). 중간 숫자 90은 10과 30의 배수이고 1.89.0은 대규모 시험을 돌리지 않았으니, **대규모 시험과 최종 시험을 모두** 돌려야 해요(12절).
- 가장 가까운 본보기: 스테이지 5-3 욕실(1.89.0의 `toy_bathroom.gd`, `bath_art.gd`, `bath_tex.gd`, `run.gd`의 `_bath()`).

> **For an AI reading this (English quick start).** Build stage 5-4, the *living room at dusk*, as stage id **20** of the
> Godot 4.7 FPS game Yarr! 07 (`godot/`, GDScript, must run on the GL Compatibility renderer because the web build uses it).
> It is the fifth room of the toy world after the room (9), kitchen (17), yard (18) and bathroom (19), and it copies the
> bathroom's wiring (section 3.10 lists every file and line). Three things are new and are the point of this stage:
> (1) a top-quality dusk living room built entirely in code (RoomKit meshes, code-made textures, a low golden sun through
> two west windows, a fireplace, a TV, fairy lights, an airship looping round the chandelier as the room's "train");
> (2) **nine enemy kinds that have never appeared in the game** (tumbler doll, jack-in-the-box, battle top, paper cranes,
> nutcracker squads, string marionettes, music-box ballerina, bubble frog, and a five-shell matryoshka mid-boss), all
> driven by one **3/4 waltz clock** so that every attack lands on a beat; (3) an adaptive **waltz score** (G major,
> 180 BPM, 3/4, one bar = one second = one swing of the grandfather clock's pendulum) synthesized offline by a new
> `tools/make_living_music.py`, with a G minor boss set for the matryoshka. Nothing may be downloaded: every mesh, texture,
> sound and note is made by code in this repo. Names and numbers inside code blocks are a contract: copy them exactly.
> Work in the phases of section 0.3, keep every existing test green, add the tests of section 11, then release 1.90.0 with
> the large and final test runs (section 12). The owner's rules in `CLAUDE.md` win over this document. Prose is Korean;
> code comments should be English, as in the rest of the code.

## 차례

| 절 | 내용 |
| --- | --- |
| 0 | 받는 AI에게: 읽는 법, 낱말의 강도, 단계 |
| 1 | 절대 규칙 |
| 2 | 비전: 이야기, 세 기둥, 색, 화면에 나오는 글 |
| 3 | 공간 명세: 좌표·높이·가구·오르는 길·장치·길 그래프·숨는 곳·배선 |
| 4 | 배경과 빛: 하늘, 햇빛, 빛줄기, 벽난로, TV, 꼬마전구, 먼지, 공기(셰이더 코드) |
| 5 | 최고화질 기준: 모양, 재질, 그림, LOD, 예산 |
| 6 | 새 적 아홉: 공통 틀, 왈츠 시계, 하나하나의 명세, 배치, 균형 |
| 7 | BGM: 괘종시계 왈츠(코드 악보), 대모의 자장가, 층과 상태, 시계 |
| 8 | 효과음: 새 소리 목록과 만드는 식 |
| 9 | 화면: 작전 판, 도감, 처음 만난 적 카드, 대모의 체력 띠, 터치 |
| 10 | 성능 예산과 재는 법 |
| 11 | 시험: 새 검사 목록 |
| 12 | 작업 순서, 완료 기준, 내놓기(1.90.0) |
| 13 | 하지 말 것 |
| 부록 | 지도를 그린 스크립트, 파일 목록, 좌표 요약, 예비 적, 검수표 |

---

## 0. 받는 AI에게

### 0.1 무엇을 만드나요

해가 지는 저녁, 식구들이 모두 나간 거실이에요. 서쪽 창으로 낮은 금빛 햇살이 길게 들어와 마룻바닥을 가로질러 맞은편 벽까지 닿고, 벽난로의 불은 혼자 타닥거리고, 아무도 보지 않는 TV에서는 종이배 만화가 흘러요. 괘종시계가 한 번 째깍일 때마다 한 마디가 지나가요. 그 박자에 맞춰 집안의 오래된 물건들, 곧 할머니의 마트료시카, 크리스마스의 호두까기 인형, 오르골 속 발레리나, 창가의 천 마리 종이학이 깨어나요.

플레이어가 할 일은 다른 장난감 방과 같아요. 장난감 총으로 적 100개를 쓰러뜨리면 이겨요(쓸기 모드만 있음). 다른 점은 셋이에요.

1. **박자가 곧 경고예요.** 이 판의 모든 적은 왈츠의 박에 맞춰 공격해요. 소리를 들으면 언제 맞을지 알 수 있어요.
2. **적이 모두 처음 보는 것이에요.** 플라스틱 군인, 액션 피규어, 태엽·RC 유닛, 조립 블록 피규어는 이 판에 한 개도 나오지 않아요.
3. **해 질 녘의 빛이에요.** 다른 장난감 방은 모두 낮이에요. 여기는 낮은 해, 긴 그림자, 따뜻한 불빛과 차가운 TV 빛이 맞서는 방이에요.

### 0.2 이 문서를 읽는 법

- 코드 블록은 **계약**이에요. `## SPEC`으로 시작하는 블록의 이름·타입·숫자는 그대로 써요. `# …`나 `pass`로 비운 몸통은 받는 AI가 채워요.
- 낱말의 강도:

| 낱말 | 뜻 |
| --- | --- |
| **반드시** (MUST) | 빼면 완성이 아니에요. 시험이 지켜요. |
| **되도록** (SHOULD) | 강한 까닭이 있으면 바꿀 수 있어요. 바꾸면 보고서에 까닭을 적어요. |
| **해도 됨** (MAY) | 시간이 남으면 해요. |

- 숫자는 처음 값이에요. 눈부심·성능·전투 시험을 통과하려고 바꿔야 하면 바꾸되, **바꾼 값과 까닭을 README의 해당 절에 적어요**(이 저장소의 방식).
- 줄 번호는 1.89.0의 것이에요. 파일이 바뀌었으면 이름으로 찾아요(`grep -n`).
- `godot/README.md`는 270 KB가 넘어요. 통째로 읽지 말고 `grep`이나 줄 범위로 필요한 곳만 읽어요(`CLAUDE.md`의 규칙).

### 0.3 단계

한 단계가 끝날 때마다 그 단계의 시험을 돌려요. 단계를 건너뛰어 나중에 몰아서 고치면 세션이 무거워지고 원인을 찾기 어려워요.

| 단계 | 할 일 | 끝났다는 증거 |
| --- | --- | --- |
| P0 배선 | 스테이지 20을 게임에 꽂기(3.10절의 목록 전부), 빈 방으로 시작되게 | `run.tscn -- --only=living`의 배선 검사 통과, 스모크 시험에 "stage 5-4" |
| P1 공간 | `ToyLiving`의 충돌 상자·높이·오르는 길·장치·숨는 곳·길 그래프 | 공간 검사(11.2의 L-04~L-12) 통과 |
| P2 모양 | `LivingArt`, `LivingTex`로 모든 가구를 최고화질로 | 그림을 찍어 5절의 기준과 비교, 충돌 상자와 그림 맞춤 검사(L-08) |
| P3 빛 | 해 질 녘 무대(`STAGE_STYLE[20]`), 배경 하늘, 빛줄기, 불, TV, 꼬마전구, 빛 굽기 | 눈부심 검사(웹·Forward+ 둘 다), 빛 굽기 서명 검사 |
| P4 적의 틀 | `WaltzClock`, `LivingFoes`, `KeepsakeArt`, `LivingBreak`, `LivingShots`, 경고 고리 | 틀 검사(11.3) |
| P5 적 아홉 | 6.3~6.11절의 하나하나 | 적마다의 검사, `fight 20` |
| P6 소리 | `make_living_music.py`, 음악 상태, 효과음 | 음악 검사(11.5), `web_sound.js` |
| P7 화면 | 작전 판, 도감, 처음 만난 적 카드, 대모의 체력 띠, 종이 지도, 글꼴 | 글꼴·판·터치 검사 |
| P8 성능 | 10절의 예산 재기와 맞추기 | 잰 값을 README에 |
| P9 내놓기 | 1.90.0 (12절) | 대규모 시험·최종 시험·스모크·아티팩트 |

### 0.4 먼저 읽을 것

1. 저장소 맨 위의 `CLAUDE.md`(규칙. 이 문서와 다르면 그쪽이 이겨요)
2. `godot/REVIEW.md`(구조 안내, 짧음)
3. 욕실 세 파일: `godot/scripts/toy_bathroom.gd`(634줄), `bath_art.gd`(1428줄), `bath_tex.gd`(262줄)
4. `godot/scripts/toyfoes.gd`의 머리말(3~26줄), `build`(132), `update`(408), `lod`(574), `on_hurt`(1252)
5. `godot/scripts/music.gd` 전체(437줄)와 `tools/make_music.py`의 도구 부분(26~300줄)
6. `.claude/skills/game-detail-bar/SKILL.md`(완성도 기준. 이 게임은 FPS라 2D·캐주얼 규칙은 조준을 방해하지 않는 만큼만 따라요)

---

## 1. 절대 규칙

어기면 작업 전체가 무효예요.

```gdscript
## SPEC — the rules of this stage (a checklist, not code to paste)
const RULES := [
	"R1  Godot 4.7, GDScript. Everything must run on the GL Compatibility renderer (the web build): no SDFGI, VoxelGI, SSR,"
	+ " SSIL, volumetric fog, compute shaders, screen-space refraction or real-time reflections. Forward+ (Windows) gets the same scene.",
	"R2  Nothing from outside: every mesh is built in code (RoomKit / ArrayMesh), every texture is drawn in code (RoomTex style,"
	+ " Image at load), every sound comes from tools/make_sounds.py, every note from tools/make_living_music.py. No downloaded"
	+ " models, pictures, fonts, samples or loops. (The only font is the existing Jua subset, rebuilt by tools/make_toy_font.py.)",
	"R3  Never edit src/, the repository's top index.html or game.js, or android/.",
	"R4  Other stages stay exactly as they are: the room (9), kitchen (17), yard (18) and bathroom (19) keep their enemies,"
	+ " music, light and tests. Existing enemy kinds keep their behaviour. The four old toy kinds never appear in stage 20.",
	"R5  Every test that runs must pass. Never delete or loosen a test. An expected value may change only where this stage"
	+ " changes the behaviour on purpose (listed in 11.7); say so in the report.",
	"R6  New run.gd checks go only at the END of the file's run order (after _bath), so the seeded mulberry32 draws of every"
	+ " earlier check stay the same.",
	"R7  Gameplay randomness draws from a seeded generator of this stage (LivingFoes.rng, seed 5150 + 20 * 101 = 7170);"
	+ " looks and sound draw from their own generators. Headless tests read the waltz clock from game time (6.1.3).",
	"R8  PC only: no Android build (do not delete android files either). The web build still opens on phone browsers, so the"
	+ " touch rules of CLAUDE.md apply to every new screen (44 px targets, 11 px text, 915x412 / 780x360 / 740x320 / tablet).",
	"R9  On-screen text is Korean. After adding text, rebuild the font (python3 tools/make_toy_font.py) and run"
	+ " run.tscn -- --only=font.",
	"R10 The budgets of section 10 are limits, not wishes. Measure them and write the numbers in README.",
	"R11 After adding a class_name, run godot --headless --path godot --import once before the tests.",
	"R12 Colours given as hex are sRGB: turn them into the renderer's colour with World.lin() where the code does so elsewhere.",
	"R13 Give a Dictionary value its type before := (var x: float = d.x), as the code does everywhere (GDScript cannot infer it).",
	"R14 No secrets in the repository or in chat. Nothing in this stage needs one.",
]
```

---

## 2. 비전

### 2.1 이야기

> 저녁 여섯 시 쉰다섯 분. 식구들은 모두 나갔고, 서쪽 창의 해는 지붕 너머로 기울어요. 길게 누운 금빛이 마룻바닥의 청어뼈 무늬를 타고 건너가 맞은편 벽난로 앞 돌판까지 닿아요. 아무도 보지 않는 TV에서는 종이배가 파도를 넘고, 벽난로의 장작은 혼자 타닥거려요.
>
> 괘종시계의 추가 한 번 흔들리면 한 마디. 축음기의 바늘이 내려앉고 왈츠가 시작되면, 집안의 오래된 물건들이 하나씩 눈을 떠요. 일곱 시 종이 울리면 책장 앞에 잠든 할머니의 마트료시카가 깨어나요.

### 2.2 세 기둥

| 기둥 | 뜻 | 어디서 드러나나요 |
| --- | --- | --- |
| **박자가 경고예요** | 모든 적의 공격이 왈츠의 박(대개 한 마디의 첫 박) 위에 떨어져요. 준비 동작은 적어도 0.75마디(0.75초) 전에 시작돼요. | 6.1.3 왈츠 시계, 6.3~6.11 적마다의 "준비 → 때림" 표, 7절의 음악 |
| **해 질 녘의 빛** | 다른 장난감 방은 모두 낮이에요. 여기는 13° 높이의 낮은 해, 맞은편 벽까지 닿는 빛 무늬, 따뜻한 불빛과 차가운 TV 빛의 맞섬이에요. | 4절 |
| **추억이 부서지는 방식** | 플라스틱 조각이 튀는 다른 장난감과 달리, 여기 적은 저마다의 재료대로 부서져요. 종이학은 펼쳐진 색종이로 팔랑이며 내려앉고, 호두까기 인형은 나뭇결을 따라 갈라지고, 발레리나의 오르골은 태엽이 풀리며 느려져요. | 6절의 "부서짐", `LivingBreak` |

### 2.3 색

색은 sRGB 16진수예요. 코드에서는 다른 곳처럼 `World.lin()`을 거쳐요.

```gdscript
## SPEC — LivingArt palette (godot/scripts/living_art.gd)
const OAK_C := "a56b3c"         # herringbone parquet (each plank ±6% in value, ±3° in hue)
const WALNUT_C := "5a3722"      # coffee table, console, piano, bookshelf frames, the clock's case
const CREAM_C := "e8d8bc"       # plaster above the dado (with a faint gold damask, 4% contrast)
const TEAL_C := "2e5753"        # wainscot panels below the sill line, the inside of the bookshelves
const BRASS_C := "c8a050"       # hinges, the clock's dial ring and pendulum, the gramophone's horn, rods, the chandelier
const TERRACOTTA_C := "a4503a"  # the velvet sofa
const MUSTARD_C := "c9972f"     # the velvet armchair
const WINE_C := "6b2335"        # the velvet curtains (gold tie-backs)
const SLATE_C := "3b3f44"       # the hearth and the firebox
const IVORY_C := "f1e9da"       # piano keys, lamp shades, the ceiling (capped so it never glares: 6.5)
const INDIGO_C := "26355e"      # the rug's border and medallion
const RUST_C := "8c2f2a"        # the rug's field
const SUN_C := "ffb066"         # the low sun (World STAGE_STYLE[20].moon)
const FIRE_C := "ff9a3c"        # the fire's light
const TV_C := "8fbaff"          # the TV's light (it follows the cartoon on screen: 4.6)
const GOLD_WARN := "e9c46a"     # the colour of every warning in this stage (the clock's hands): 6.1.4
```

적마다 다른 색 하나가 방에서 튀어나와요(겹치지 않게 골랐어요).

| 적 | 몸 색 | 튀는 색 |
| --- | --- | --- |
| 오뚝이 | 유광 주황 `f07a1e` | 크림 얼굴 `f4e3c8`, 볼 `e25b5b` |
| 깜짝 상자 | 양철 남색 `1f3f8f` | 노랑 마름모 `f2c230`, 광대 옷 빨강·흰 줄 |
| 배틀 팽이 | 강철 `b8c2cc` | 청록 투명 고리 `26c6c0`, 무지개 회전 띠 |
| 종이학 | 무리마다 하늘 `9fd3f0` · 분홍 `f6b3c8` · 금 `e7c35a` · 흰 무늬 `f4f1e8` | 접힌 선의 그림자 |
| 호두까기 인형 | 왕실 파랑 외투 `2446a8` | 금단추 `d9b24c`, 빨간 바지 `b3262e`, 흰 수염 |
| 꼭두각시 곡예사 | 나무 `c79a6a` | 연두·자주 줄무늬 옷 `9bd34a` / `6b3fa0` |
| 오르골 발레리나 | 은빛 상자 `d9d4cc` | 분홍 튀튀 `f3a6c0` |
| 비눗방울 개구리 | 라임 `a6e22e` | 파란 비눗물 통 `3fa7e0`, 무지갯빛 방울 |
| 마트료시카 대모 | 진홍 `c0242c` | 금 `e0b040`, 초록 잎 `3e8a3a`, 흰 앞치마 |

### 2.4 화면에 나오는 글

```gdscript
## SPEC — texts (Korean, as shown)
# game.gd STAGES[20]
20: {"name": "거실", "enemy": "toy", "goal": 100, "unit": "개", "label": "장난감",
	"intro": "거실 전체가 싸움터 · 해 질 녘, 괘종시계의 왈츠에 맞춰 집안의 추억이 깨어납니다 · 오뚝이 10, 깜짝 상자 8, 배틀 팽이 14, 종이학 24, 호두까기 인형 18, 꼭두각시 곡예사 8, 오르골 발레리나 5, 비눗방울 개구리 12, 그리고 일곱 시에 깨어나는 마트료시카 대모"},
# ui.gd NOTE[20] (the board's note)
20: "거실 전체가 싸움터 · 장난감 100개 · 처음 보는 적 아홉 · 벽난로와 괘종시계, 책장의 책 계단, 소파 뒤 · 샹들리에를 도는 장난감 비행선 · 꼬마전구 줄과 풀무 발판 · 모든 공격은 왈츠의 박자에 떨어집니다",
# ui.gd STAGE_TIP[20] (the tip after a defeat; one line)
20: "적의 공격은 마디의 첫 박에 떨어져요. 째깍 소리를 세다가 첫 박 직전에 비키세요",
# the clear banner's second line
"괘종시계가 멈췄어요 · 거실 정리 끝",
```

---

## 3. 공간 명세

### 3.1 크기와 높이

좌표: x는 동쪽(+), z는 남쪽(+), y는 위. 북쪽은 −z예요. 1/16 축척이라 진짜 1 cm가 0.16 m예요. 플레이어는 키 1.7 m, 눈 1.62 m, 반지름 0.36 m이고, 걸어서 0.5 m를 오르고, 뛰면 1.15 m까지 올라요(`player.gd`의 6.6 m/s와 19 m/s²). 그래서 **계단 한 칸은 0.9 m를 넘지 않고**, 지나갈 틈은 1.8 m 이상이에요.

```gdscript
## SPEC — ToyLiving (godot/scripts/toy_living.gd): class_name ToyLiving extends RefCounted
const HALF := 70.0                 # 140 x 140 m (8.75 x 8.75 m real)
const WALL_H := 46.0               # 2.9 m ceiling
const FLOOR_Y := 0.0
const RUG_TOP := 0.25              # wool, 1.5 cm
const HEARTH_Y := 0.8              # slate hearth, 5 cm
const POUF_Y := 6.4                # 40 cm
const SEAT_Y := 7.0                # sofa, chaise, armchair seats; coffee table top (44 cm)
const CONSOLE_Y := 8.0             # media console top (50 cm), its legs 3.2 (20 cm) high
const CONSOLE_FOOT := 3.2
const BENCH_Y := 8.0               # piano bench
const SIDE_Y := 8.8                # side table (55 cm)
const ARM_Y := 10.0                # sofa arms; armchair arms are ARM_Y + 0.5
const KEYS_Y := 11.5               # the piano's keys (72 cm)
const TABLE_Y := 12.0              # the console table behind the sofa (75 cm)
const GRAMO_Y := 12.8              # the gramophone's cabinet (80 cm); its turntable 0.6 higher
const BACK_Y := 13.6               # sofa back (85 cm)
const SILL_Y := 14.4               # window sills, the dado rail (90 cm)
const SPEAKER_Y := 16.0            # tower speakers (100 cm)
const MANTEL_Y := 19.2             # mantel shelf, the piano's top (120 cm)
const SHELF_Y := [5.6, 11.2, 16.8, 22.4, 28.0]   # bookshelf boards
const DECK_Y := 22.4               # the airship's deck = the 4th board, so you step across
const CROWN_Y := 32.0              # bookshelf crowns, the clock's hood (200 cm)
const PICTURE_RAIL_Y := 37.0
const ROD_Y := 40.0                # curtain rods (250 cm)
const STEP_RISE := 0.9             # never more for a step you climb
const CLEAR := 1.8                 # never less for a gap you walk through
```

### 3.2 위에서 본 지도

한 칸이 가로 2 m, 세로 4 m예요. 아래 지도는 3.3절의 상자를 그대로 그린 것이에요(그린 스크립트는 부록 A).

```text
     x=-70                                                        x=+70
     +----------------------------------------------------------------------+
z -70|                   SSS  CCCCCCCCCCCCCCCCCCCCCC  SSS                   |
     |                   SSS  CCCCCCCCCCCCCCCCCCCCCC  SSS           GGGG    |
     |     KKKKKK                                                   GGGG    |
     |    KKKKKKKK                                                       BBB|
     |     KKKKKK                 ************************************** BBB|
z -50|               **************                                XX  * BBB|
     |              **                                             XX  * BBB|
     |WW            *   oooo                                           * BBB|
     |WW           **  o    o    ..          ..                        * BBB|
     |WW           *   o    o ..                ..                     * BBB|
z -30|WW           *   Yoooo .                    .                    * BBB|
     |WW          *        ..                      ..                 **    |
     |WW          *        .     TTTTTTTTTTT ppp    .                 mmFFFF|
     |           **       .      TTTTTTTTTTTppppp    .                mmFFFF|
     |           *        .      TTTTTTTTTTT bbb     .              hhmmFFFF|
z -10|    MM     *        .                  bbb     .              hfmmFFFF|
     |   MMMM   *          .                 bbb    .               hhmmFFFF|
     |    MM    *          ..                      ..               hhmmFFFF|
     |          *         OOOOOOOO                .                 hhmmFFFF|
     |WW        *         OOOOOOOO              ..                  hhmmFFFF|
z +10|WW        **        OOOOOOOO.          ..                     hhmmFFFF|
     |WW         *        OOOOOOOO                                    mmFFFF|
     |WW  v      **       OOOOOOOO                                    mmFFFF|
     |WW          *       OOOOOOOO                                    *     |
     |WW          **      OOOOOOOOOOOOOOOOOOOOOOOOOOOO                 * BBB|
z +30|        AAAAAAAA    OOOOOOOOOOOOOOOOOOOOOOOOOOOO                 * BBB|
     |        AAAAAAAA    OOOOOOOOOOOOOOOOOOOOOOOOOOOO                 * BBB|
     |        AAAAAAAA sssOOOOOOOOOOOOOOOOOOOOOOOOOOOO          Y      * BBB|
     |   LL   AAAAAAAA sss                                             * BBB|
     |  RRRRRR       *        cccccccccccccccccccc      nnnnnnnn       * BBB|
z +50|  RRRRRR        ****************                  nnnnnnnn       * BBB|
     |  RRRRRR                        ****************kkkkkkkkkkkk****** BBB|
     |                                   @           PkkkkkkkkkkkkP         |
     |                                               PPPPPPPPPPPPPP         |
     |            =============                      PPPPPPPPPPPPPP         |
     +----------------------------------------------------------------------+
```

| 글자 | 무엇 | 글자 | 무엇 |
| --- | --- | --- | --- |
| C | TV 아래 수납장(밑으로 기어 들어감) | O | 소파와 카우치(ㄱ자) |
| S | 톨보이 스피커 | c | 소파 뒤 콘솔 탁자 |
| K | 장난감 바구니 | T | 커피 탁자(밑이 빔) |
| G | 괘종시계 | p | 푸프(통통 튐) |
| B | 붙박이 책장(북·남) | b | 그림책 계단 |
| F | 벽난로 굴뚝 벽 | o | 팽이 경기장 |
| m | 벽난로 선반(위, 19.2) | Y | 투석기 둘 |
| h | 화로 앞 돌판 | W | 창턱(14.4) |
| f | 풀무 발판 | r | 라디에이터(뜨거움) |
| P, k, n | 피아노, 건반, 의자 | M | 몬스테라 화분 |
| R | 축음기 | v | 바닥 통풍구 발판 |
| A, s, L | 안락의자, 곁 탁자, 아치 스탠드 | = | 복도 아치와 아기 문 |
| X | 잠든 마트료시카 | @ | 출발(0, 58) |
| * | 비행선의 길(갑판 22.4) | . | 둥근 러그의 가장자리 |

### 3.3 가구 표

상자는 `[minx, minz, maxx, maxz]`, 높이는 `y0`(아래)와 `top`(위)이에요. `kind`는 `Phys.add_collider`의 재질(발소리·맞는 소리)이고, `region`은 `LivingArt`가 메시를 묶는 구역이에요(`RoomArt.region`, 5.4절).

```gdscript
## SPEC — the furniture (ToyLiving.FURNITURE). Colliders follow these boxes; the drawn shape follows the collider
## within 0.6 m (the "drawn where it stands" test, 11.2 L-08). Round things list their centre and radius instead.
const FURNITURE := [
	# --- north: the media wall ---
	{"id": "console",      "box": [-22.0, -70.0, 22.0, -63.0], "y0": CONSOLE_FOOT, "top": CONSOLE_Y, "kind": "wood",  "region": "north", "note": "walnut, 4 tapered brass-shod legs, open below (hide)"},
	{"id": "tv",           "box": [-9.8, -70.0, 9.8, -69.2],   "y0": 15.2, "top": 26.4, "kind": "metal", "region": "north", "note": "55-inch, 2 cm bezel, screen = LivingFx.tv() (4.6)"},
	{"id": "speaker_w",    "box": [-32.0, -69.0, -26.0, -63.0], "y0": 0.0, "top": SPEAKER_Y, "kind": "wood",  "region": "north", "note": "walnut cabinet, cloth grille, 3 cones visible through the cloth"},
	{"id": "speaker_e",    "box": [26.0, -69.0, 32.0, -63.0],  "y0": 0.0, "top": SPEAKER_Y, "kind": "wood",  "region": "north"},
	{"id": "records",      "box": [-27.0, -62.0, -23.0, -53.0], "y0": 0.0, "top": CONSOLE_Y, "kind": "paper", "region": "north", "note": "LP crates as 9 steps up to the console (3.4 r_console)"},
	{"id": "basket",       "c": [-54.0, -56.0], "r": 7.0,       "y0": 0.0, "top": 7.0, "kind": "wicker", "region": "north", "note": "wicker toy basket, toys sticking out (none of the 4 old enemy kinds!)"},
	{"id": "walnuts",      "c": [14.0, -66.0], "r": 2.2,        "y0": CONSOLE_Y, "top": CONSOLE_Y + 1.4, "kind": "wood", "region": "north", "note": "a bowl of walnuts and cracked shells (tacks 'shell')"},
	# --- north-east: the clock ---
	{"id": "clock",        "box": [54.0, -66.0, 62.0, -60.0], "y0": 0.0, "top": CROWN_Y, "kind": "wood", "region": "east", "note": "grandfather clock, 6.4 m wide hood, dial at y 26.4 showing 6:55 at the start (4.8)"},
	# --- east: shelves and the fireplace ---
	{"id": "shelf_n",      "box": [64.0, -58.0, 70.0, -28.0], "y0": 0.0, "top": CROWN_Y, "kind": "wood", "region": "east", "note": "boards at SHELF_Y, crown 32, a book staircase to the crown (3.4 r_shelf_n)"},
	{"id": "chimney",      "box": [62.0, -22.0, 70.0, 22.0],  "y0": 0.0, "top": WALL_H, "kind": "stone", "region": "east", "note": "firebox z -9..9, y 0.8..12.8, 6 m deep"},
	{"id": "hearth",       "box": [54.0, -14.0, 62.0, 14.0],  "y0": 0.0, "top": HEARTH_Y, "kind": "stone", "region": "east"},
	{"id": "mantel",       "box": [58.0, -20.0, 63.0, 20.0],  "y0": 18.0, "top": MANTEL_Y, "kind": "wood", "region": "east", "note": "on two pilasters [60,-20,62,-16] and [60,16,62,20] from 0 to 18; the airship's gondola passes over x 57.3..59.7: things on the mantel stay under 1.6 m there and under 3.0 m at x >= 60.9"},
	{"id": "shelf_s",      "box": [64.0, 28.0, 70.0, 58.0],   "y0": 0.0, "top": CROWN_Y, "kind": "wood", "region": "east", "note": "reached by the south catapult (3.5)"},
	# --- south ---
	{"id": "piano",        "box": [24.0, 60.0, 52.0, 70.0],   "y0": 0.0, "top": MANTEL_Y, "kind": "wood", "region": "south", "note": "upright, black lacquer (not walnut: it must read apart), candle sconces"},
	{"id": "keys",         "box": [26.0, 56.0, 50.0, 60.0],   "y0": 10.3, "top": KEYS_Y, "kind": "wood", "region": "south", "note": "52 white keys 0.46 m wide, 36 black; stepping plays (3.5 PIANO)"},
	{"id": "bench",        "box": [30.0, 48.0, 46.0, 54.0],   "y0": 0.0, "top": BENCH_Y, "kind": "wood", "region": "south", "note": "a stack of song books on it climbs to the keys (r_piano)"},
	{"id": "gramophone",   "box": [-66.0, 46.0, -54.0, 58.0], "y0": 0.0, "top": GRAMO_Y, "kind": "wood", "region": "south", "note": "cabinet; turntable r 3.8 at y 13.4 turns 0.12 rev/s (3.5 TURNTABLE); brass horn up to y 22"},
	{"id": "arch",         "box": [-46.0, 68.0, -20.0, 70.0], "y0": 0.0, "top": 36.0, "kind": "wood", "region": "south", "note": "opening to the hallway backdrop; a 12 m baby gate and an invisible wall to the ceiling"},
	# --- west ---
	{"id": "window_a",     "box": [-70.0, -42.0, -66.8, -18.0], "y0": 0.0, "top": SILL_Y, "kind": "wood", "region": "west", "note": "sill 3.2 deep; glass from 14.4 to 36; 2 x 3 panes; cactus pots (tacks 'spine')"},
	{"id": "radiator",     "box": [-69.0, -40.0, -66.0, -20.0], "y0": 1.2, "top": 10.0, "kind": "metal", "region": "west", "note": "cast iron, 14 fins, hot (tacks 'hot')"},
	{"id": "window_b",     "box": [-70.0, 6.0, -66.8, 30.0],  "y0": 0.0, "top": SILL_Y, "kind": "wood", "region": "west", "note": "a window-seat cushion on the sill (a bed)"},
	{"id": "monstera",     "c": [-60.0, -4.0], "r": 4.5,      "y0": 0.0, "top": POUF_Y, "kind": "ceramic", "region": "west", "note": "pot; 11 leaves up to y 16, reach 8 m (stay 10 m from the airship's path)"},
	{"id": "armchair",     "box": [-54.0, 32.0, -38.0, 46.0], "y0": 0.0, "top": SEAT_Y, "kind": "cloth", "region": "west", "note": "back on the west side to 15, arms ARM_Y + 0.5"},
	{"id": "side_w",       "box": [-36.0, 40.0, -30.0, 46.0], "y0": 0.0, "top": SIDE_Y, "kind": "wood", "region": "west"},
	{"id": "arc_lamp",     "c": [-62.0, 44.0], "r": 2.5,      "y0": 0.0, "top": 1.2, "kind": "stone", "region": "west", "note": "marble base; brass arc to y 34; dome shade at (-50, 28, 40) r 3"},
	# --- middle ---
	{"id": "rug",          "c": [-2.0, -12.0], "r": 28.0,     "y0": 0.0, "top": RUG_TOP, "kind": "cloth", "region": "middle", "note": "round, rust field, indigo border and medallion, 0.6 m fringe"},
	{"id": "coffee",       "box": [-16.0, -22.0, 6.0, -12.0], "y0": 6.0, "top": SEAT_Y, "kind": "wood", "region": "middle", "note": "4 turned legs; open below (hide); a tea set, a half-done jigsaw, tulips"},
	{"id": "pouf",         "c": [11.0, -17.0], "r": 4.2,      "y0": 0.0, "top": POUF_Y, "kind": "cloth", "region": "middle", "note": "knitted, a bed"},
	{"id": "stadium",      "c": [-30.0, -34.0], "r": 7.0,     "y0": 0.0, "top": 1.0, "kind": "plastic", "region": "middle", "note": "the battle tops' bowl: a ring rim, dished floor 0.3"},
	{"id": "sofa",         "box": [-30.0, 26.0, 26.0, 42.0],  "y0": 0.0, "top": SEAT_Y, "kind": "cloth", "region": "middle", "note": "back [-30,38,26,42] to BACK_Y, arms [-30,26,-26,38] and [22,26,26,38] to ARM_Y"},
	{"id": "chaise",       "box": [-30.0, 4.0, -14.0, 26.0],  "y0": 0.0, "top": SEAT_Y, "kind": "cloth", "region": "middle"},
	{"id": "table",        "box": [-22.0, 45.0, 18.0, 49.0],  "y0": 11.0, "top": TABLE_Y, "kind": "wood", "region": "south", "note": "console table on 4 legs; a ceramic lamp with a linen shade (glows)"},
]
```

### 3.4 오르는 길

모든 길은 시험이 플레이어를 걸려서 끝까지 가는지 봐요(11.2의 L-09). 계단은 욕실의 `_steps(x, y, z, dir, n, rise, run, width, kind)`를 그대로 써요.

```gdscript
## SPEC — ways up (ToyLiving.ROUTES): [name, from, to, how]
const ROUTES := [
	["r_pouf",     "floor (11, 0, -3)",      "pouf 6.4",        "_steps(11, 0, -3, '-z', 7, 0.914, 1.4, 4.0, 'paper')  # picture books, each stack a different book"],
	["r_coffee",   "pouf 6.4",               "coffee table 7",  "a 0.8 m gap to the table's east edge (x 6): a hop"],
	["r_chaise",   "floor (-22, 0, 1)",      "chaise seat 7",   "_steps(-22, 0, 1, '+z', 8, 0.875, 0.38, 6.0, 'cloth')  # floor cushions (bangseok), 3 m deep in all"],
	["r_back",     "sofa seat 7",            "sofa back 13.6",  "_steps(-23, 7, 37.5, '+z', 7, 0.943, 0.0, 6.0) as 7 folds of the knitted blanket, each 0.57 m deeper (runs over the back's top)"],
	["r_console",  "floor (-25, 0, -53)",    "console top 8",   "_steps(-25, 0, -53, '-z', 9, 0.889, 1.0, 4.0, 'paper')  # LP crates"],
	["r_shelf_n",  "floor (62, 0, -29)",     "shelf_n crown 32","6 flights of books: floor->5.6->11.2->16.8->22.4->28 (6 steps of 0.93 each, zig-zag along z on each board) and 28->32 (5 steps of 0.8)"],
	["r_clock",    "shelf_n crown 32",       "clock hood 32",   "a 2.8 m running jump across the corner (x 62..64, z -60..-58)"],
	["r_piano",    "floor",                  "keys 11.5",       "bench 8 (r_bench: 9 steps of song books from the floor at (38, 0, 47)), then 4 steps of sheet music on the bench to 11.5"],
	["r_mantel",   "hearth 0.8",             "mantel 19.2",     "the bellows pad (3.5 PADS.bellows)"],
	["r_sill_a",   "rug",                    "sill A 14.4",     "the west catapult (3.5 CATAPULTS[0])"],
	["r_sill_b",   "floor",                  "sill B 14.4",     "the floor vent pad (3.5 PADS.vent)"],
	["r_shelf_s",  "floor",                  "shelf_s crown 32","the south catapult (3.5 CATAPULTS[1])"],
	["r_deck",     "shelf_n board 4 (22.4)", "airship deck 22.4","a running hop over the 2.5 m gap as the gondola passes (also from shelf_s board 4)"],
	["r_blimp",    "shelf crowns 32",        "the airship's top 29.2","a running jump out 3.5 m and down 2.8 m onto the envelope's ridge (a secret way, 3.5 AIRSHIP)"],
	["r_down",     "the deck",               "mantel 19.2, piano top 19.2, armchair seat 7", "step off over the mantel (east leg), off the south rail onto the piano (1.3 m out), or down 15 m into the armchair (a bed; this game has no fall damage)"],
]
```

### 3.5 장치

```gdscript
## SPEC — the airship: the living room's "train" (ToyLiving.train, the same Dictionary as the bathroom's duck boat:
## {"loop": lp, "t": 0.0, "speed": AIRSHIP_SPEED, "cars": [car]}). One car: the gondola.
const AIRSHIP := [Vector2(60.3, -52.0), Vector2(60.3, -26.0), Vector2(58.5, -22.0), Vector2(58.5, 22.0), Vector2(60.3, 26.0),
	Vector2(60.3, 54.0), Vector2(50.0, 57.5), Vector2(22.0, 57.5), Vector2(-38.0, 50.0), Vector2(-50.0, 4.0),
	Vector2(-40.0, -46.0), Vector2(0.0, -52.0)]   # rounded with TURN_R 8 (7 points a corner, as ToyBathroom.loop())
const TURN_R := 8.0
const AIRSHIP_SPEED := 4.5          # a lap is 450.5 m: 100 s
const GONDOLA_L := 6.0              # the walkable deck: 6 x 2.4 m at DECK_Y, its hull's underside at 21.0;
const GONDOLA_W := 2.4              # rails 0.45 m high (you step over them, the step-up is 0.5), open ends
const ENVELOPE := Vector3(12.0, 4.6, 4.6)   # the gas bag: length, height, width; its centre 4.5 m over the deck (26.9),
                                            # its underside 24.6 (your head on the deck reaches 24.1), rigging cords between
const RIDGE_Y := 29.2               # c.b2: a 8 x 1.4 m box along the envelope's top you can stand on
# car = {"n": 0, "body": Node3D, "b": deck box, "b2": ridge box, "off": 0.0, "pos": Vector3, "engine": true, "yaw": 0.0,
#        "wheels": [propeller Node3D]}. Re-add b and b2 as step colliders every frame and carry the rider, as ToyBathroom._duck().
# It never stops; it leans 4 degrees into each turn; its propeller turns 3 times a second; its pennant flutters.
# Its swept shape (hull and envelope over a whole lap) keeps 1.2 m from every collider and 0.3 m from every drawn mesh
# of the room (test L-12). That is why the path runs at x 60.3 by the shelves and x 58.5 over the mantel.

## SPEC — lines (fairy-light garlands you ride: ToyLiving.ziplines, {a, b, speed})
const ZIPS := [   # the rooms' rule: each end 2.0 m over the surface you stand on (the rider hangs 1.9 m under the line)
	{"a": Vector3(66.0, CROWN_Y + 2.0, 44.0), "b": Vector3(0.0, BACK_Y + 2.0, 40.0), "speed": 20.0},    # shelf_s crown -> sofa back
	{"a": Vector3(66.0, CROWN_Y + 2.0, -44.0), "b": Vector3(-2.0, SEAT_Y + 2.0, -17.0), "speed": 20.0},  # shelf_n crown -> coffee table
]
# where they cross the airship's east legs a rider's feet are at 30.85 and 30.45: over its top 29.2 by 1.25 m or more
# (test L-12). Drawn with a 4% sag (visual only); a rider passing over the airship makes it bob 0.2 m.

## SPEC — pads ({x, z, y, r, vel, kind}) and catapults (CatArt.rig + {x, z, y, vel})
const PADS := {
	"vent":    {"x": -62.0, "z": 18.0, "y": 0.0, "r": 2.0, "vel": Vector3(-3.6, 24.5, 0.0), "kind": "vent"},    # warm air: lands you on sill B
	"bellows": {"x": 56.0, "z": -10.0, "y": HEARTH_Y, "r": 1.6, "vel": Vector3(2.8, 27.4, -1.0), "kind": "bellows"},   # a puff: onto the mantel
}   # the bellows waits (a wheeze, its leather sagging) while the gondola is within 8 m of (58.5, -10): its arc passes under the hull
const CATAPULTS := [
	{"x": -36.0, "z": -30.0, "y": RUG_TOP, "aim": Vector3(-67.5, SILL_Y, -28.0)},   # west, onto sill A between the cactus pots
	{"x": 46.0, "z": 40.0, "y": 0.0, "aim": Vector3(66.0, CROWN_Y, 44.0)},          # east, onto shelf_s's crown
]   # solve vel at build time (gravity 19) with the apex 0.8..4 m over the aim; the arc keeps 1.5 m from the airship's
    # swept shape (the east one passes over it at about y 34). The tests fly both and check the landing.

## SPEC — soft and sore things
const BEDS := [   # [minx, minz, maxx, maxz, top]: jump_mul 1.18 (the room's beds)
	[-26.0, 26.0, -10.0, 38.0, SEAT_Y], [-10.0, 26.0, 6.0, 38.0, SEAT_Y], [6.0, 26.0, 22.0, 38.0, SEAT_Y],   # sofa cushions
	[-30.0, 4.0, -14.0, 26.0, SEAT_Y],                                                                         # chaise
	[6.8, -21.2, 15.2, -12.8, POUF_Y],                                                                         # pouf
	[-52.0, 34.0, -40.0, 44.0, SEAT_Y],                                                                        # armchair
	[-69.6, 8.0, -66.8, 28.0, SILL_Y + 0.6],                                                                   # window seat cushion
]
const PILLOWS := 5     # 4 throw pillows against the sofa's back, 1 on the armchair: they squash under you (the room's pillows)
const TACKS := [       # {x, z, r, y, kind}: slow 0.55 and 20 damage every 0.5 s (the room's tacks)
	{"x": 66.0, "z": 0.0, "r": 5.0, "y": HEARTH_Y, "kind": "fire"},       # inside the firebox
	{"x": -68.4, "z": -39.5, "r": 1.2, "y": SILL_Y, "kind": "spine"},    # three cactus pots on sill A, z -33..-23 left free
	{"x": -68.4, "z": -36.5, "r": 1.2, "y": SILL_Y, "kind": "spine"},    # for the catapult's landing
	{"x": -68.4, "z": -20.5, "r": 1.2, "y": SILL_Y, "kind": "spine"},
	{"x": -67.5, "z": -34.0, "r": 1.5, "y": 10.0, "kind": "hot"},         # the radiator's top (two circles)
	{"x": -67.5, "z": -26.0, "r": 1.5, "y": 10.0, "kind": "hot"},
	{"x": 14.0, "z": -66.0, "r": 1.5, "y": CONSOLE_Y, "kind": "shell"},   # cracked walnut shells
]

## SPEC — toys of the room you play with (no damage)
const PIANO := {"keys": 52, "x0": 26.0, "x1": 50.0, "scale": [55, 57, 59, 62, 64, 67, 69, 71, 74, 76, 79]}
# stepping onto a white key plays the toy piano voice of section 8 at the note of PIANO.scale (G major pentatonic + leading
# tones: always in key with the waltz), the key dips 0.25 m under you and springs back; at most 3 notes a second.
const TURNTABLE := {"c": Vector3(-60.0, 13.4, 52.0), "r": 3.8, "rev_s": 0.12}
# standing on the record carries you round at 0.12 turns a second (add w x r to your move, like the deck carries you).
```

### 3.6 숨는 곳, 출발, 상자

```gdscript
## SPEC
static func under_cover(p: Vector3) -> bool:   # the music's quiet verse (7.4 "hide") plays here
	return p.y < CLEAR and ((absf(p.x) < 21.5 and p.z > -69.5 and p.z < -63.5)            # under the media console
		or (p.x > -15.5 and p.x < 5.5 and p.z > -21.5 and p.z < -12.5))                 # under the coffee table
# start: world.start = {"x": 0.0, "z": 58.0, "yaw": 0.0} (behind the sofa, facing north), the parachute from y 42 as every
# toy room (game.gd:182): coming down you see the whole room at once, then land in the sofa's cover.
const CRATES := 24       # potion boxes, placed by world._place_crates with World.Rng.new(201), off the airship's path
                         # and off the tacks (the bathroom's _crates and off_ways are the pattern)
```

### 3.7 길 그래프, 하늘 길, 줄 레일

이 방에는 팀 모드가 없어요(`ToyMatch.offered()`는 스테이지 9만). 그래도 그래프를 만들어요. 다른 방도 만들어 두었고, **호두까기 인형의 분대가 이 그래프의 바닥 길을 따라 행진**하기 때문이에요(6.7).

```gdscript
## SPEC — match.gd
const MAP_LIVING := "living"
const LIVING_NODES := {
	"south_mid": Vector3(0, 0, 58), "hall": Vector3(-32, 0, 60), "piano_foot": Vector3(38, 0, 44), "gramo_foot": Vector3(-48, 0, 54),
	"sofa_west": Vector3(-38, 0, 20), "sofa_east": Vector3(34, 0, 22), "rug_mid": Vector3(-2, 0.25, 0), "rug_north": Vector3(-2, 0.25, -36),
	"window_floor": Vector3(-56, 0, -14), "basket": Vector3(-40, 0, -56), "console_floor": Vector3(0, 0, -56), "clock_foot": Vector3(46, 0, -50),
	"hearth": Vector3(50, 0.8, 0), "shelf_s_foot": Vector3(56, 0, 40),
	"coffee_top": Vector3(-4, 7, -17), "sofa_seat": Vector3(-2, 7, 32), "mantel": Vector3(60.5, 19.2, 0), "sill_a": Vector3(-68, 14.4, -30),
	"sill_b": Vector3(-68, 14.4, 18), "shelf_n_top": Vector3(67, 32, -44), "console_top": Vector3(0, 8, -66),
}
const LIVING_EDGES := [
	["south_mid", "hall"], ["south_mid", "piano_foot"], ["hall", "gramo_foot"], ["gramo_foot", "sofa_west"], ["piano_foot", "sofa_east"],
	["piano_foot", "shelf_s_foot"], ["shelf_s_foot", "hearth"], ["sofa_west", "rug_mid"], ["sofa_east", "rug_mid"], ["sofa_west", "window_floor"],
	["rug_mid", "rug_north"], ["rug_mid", "hearth"], ["rug_north", "console_floor"], ["rug_north", "basket"], ["window_floor", "basket"],
	["console_floor", "clock_foot"], ["clock_foot", "hearth"],
	["rug_mid", "coffee_top", false, "high"], ["sofa_west", "sofa_seat", false, "high"], ["console_floor", "console_top", false, "high"],
	["hearth", "mantel", true, "fly"], ["window_floor", "sill_b", true, "fly"], ["rug_north", "sill_a", true, "fly"],
	["clock_foot", "shelf_n_top", false, "high"], ["shelf_n_top", "coffee_top", true, "zip"],
]
# graph_of: MAP_LIVING: return [LIVING_NODES, LIVING_EDGES]. Every floor edge is clear for BOT_BODY 0.8 (test L-11).

## SPEC — the cranes' sky (ToyLiving.FLIGHT): perches and waypoints, 3 m clear of every collider and of the airship's path
const FLIGHT := {
	"garland": Vector3(-64, 34, -30),   # the thousand cranes hanging from rod A: two flocks start here
	"chandelier": Vector3(0, 36, -8), "rod_b": Vector3(-64, 38, 18), "shelf_n": Vector3(66, 35, -44), "shelf_s": Vector3(66, 35, 44),
	"clock": Vector3(58, 35, -63), "tv": Vector3(0, 29.5, -67), "high_mid": Vector3(0, 40, 20), "high_east": Vector3(40, 40, -20),
	"high_west": Vector3(-40, 40, -10), "piano": Vector3(38, 23, 66),
}

## SPEC — the marionettes' rails (ToyLiving.RAILS): their wooden control bars slide along these, the puppets hang under
const RAILS := {   # a puppet hangs 7..9 m under its bar: every rail keeps that hanging space 3 m from the airship and the furniture
	"beam_w": [Vector3(-22, 44, -40), Vector3(-22, 44, 30)],      # two painted ceiling beams (ceiling 46, beams 2 deep)
	"beam_e": [Vector3(26, 44, -40), Vector3(26, 44, 30)],
	"rod_a": [Vector3(-66, 40, -46), Vector3(-66, 40, -14)],      # the curtain rods over the west windows
	"rod_b": [Vector3(-66, 40, 2), Vector3(-66, 40, 34)],
	"chandelier": "a circle r 9 round (0, 38, -8), 24 points",   # the chandelier's outer ring
}
```

### 3.8 이름과 종이 지도

```gdscript
## SPEC
const NAMES := [["TV와 수납장", 0.0, -66.0], ["괘종시계와 책장", 60.0, -48.0], ["벽난로", 58.0, 0.0], ["창가", -62.0, -6.0],
	["둥근 러그", -2.0, -12.0], ["소파와 피아노", 2.0, 40.0]]
const PLAN := [   # [what, minx, minz, maxx, maxz, hex], drawn in this order on the paper map (ToyHud) — 22 rows
	["floor", -70.0, -70.0, 70.0, 70.0, "b98a5c"], ["rug", -30.0, -40.0, 26.0, 16.0, "8c2f2a"], ["console", -22.0, -70.0, 22.0, -63.0, "5a3722"],
	["speaker", -32.0, -69.0, -26.0, -63.0, "4a3020"], ["speaker", 26.0, -69.0, 32.0, -63.0, "4a3020"], ["basket", -61.0, -63.0, -47.0, -49.0, "b98d55"],
	["clock", 54.0, -66.0, 62.0, -60.0, "5a3722"], ["shelf", 64.0, -58.0, 70.0, -28.0, "2e5753"], ["chimney", 62.0, -22.0, 70.0, 22.0, "8a8178"],
	["hearth", 54.0, -14.0, 62.0, 14.0, "3b3f44"], ["shelf", 64.0, 28.0, 70.0, 58.0, "2e5753"], ["piano", 24.0, 56.0, 52.0, 70.0, "1d1a17"],
	["bench", 30.0, 48.0, 46.0, 54.0, "1d1a17"], ["gramophone", -66.0, 46.0, -54.0, 58.0, "6b4a2e"], ["armchair", -54.0, 32.0, -38.0, 46.0, "c9972f"],
	["sofa", -30.0, 26.0, 26.0, 42.0, "a4503a"], ["sofa", -30.0, 4.0, -14.0, 26.0, "a4503a"], ["table", -22.0, 45.0, 18.0, 49.0, "5a3722"],
	["coffee", -16.0, -22.0, 6.0, -12.0, "5a3722"], ["pouf", 6.8, -21.2, 15.2, -12.8, "d9c7a8"], ["window", -70.0, -42.0, -66.8, -18.0, "cfe3f0"],
	["window", -70.0, 6.0, -66.8, 30.0, "cfe3f0"],
]
```

### 3.9 공개 인터페이스

`ToyLiving`은 다른 네 방과 같은 이름을 같은 뜻으로 가져요(오리처럼 걸으면 오리: 이 게임은 방을 타입으로 묻지 않고 이름으로 불러요).

```gdscript
## SPEC — the fields and methods every toy room has (compare ToyBathroom, toy_bathroom.gd:154-231, 473, 547-586)
var world: World; var G: Node3D
var parts: Array = []            # team-mode boxes: none here
var pads: Array = []             # from PADS
var catapults: Array = []        # CatArt.rig + {x, z, y, vel}
var ziplines: Array = []         # from ZIPS
var tacks: Array = []            # from TACKS
var beds: Array = []             # from BEDS
var pillows: Array = []
var train: Dictionary = {}       # the airship
var riding = null                # {line, t} while on a line
var tm = null                    # ToyMatch: always null here
var train_hold := false
var art: LivingArt
var fx: LivingFx                 # the sky, shafts, fire, TV, lights, dust (section 4)
func build(w: World, group: Node3D) -> void:
	# 1 ToyRoom.rug_on = false; RoomArt.use("living"); art = LivingArt.new()
	# 2 Phys.set_world_size(HALF); Phys.set_nav(150, 1.0)
	# 3 art.living_shell(); four wall colliders of WALL_H; the arch's gate and invisible wall
	# 4 _north(); _east(); _west(); _middle(); _south(); _airship(); _gimmicks()
	# 5 art.flush(G); fx = LivingFx.new(); fx.build(G, self); _crates(); Phys.index_colliders(); Phys.build_nav()
	# 6 world.start = {"x": 0.0, "z": 58.0, "yaw": 0.0}; world.spawns.clear(); WaltzClock.reset()
	pass
func update(dt: float, p: Player) -> void:
	# WaltzClock.tick(dt); CatArt.animate; LivingArt.flow(t) (the moving looks' shader time, as BathArt.flow, bath_art.gd:1424);
	# fx.update(dt, p); _airship(dt); pads, catapults, beds, tacks,
	# lines (as the bathroom), the piano's keys and the turntable; the clock's hands and pendulum (4.8)
	pass
func track_d(x: float, z: float) -> float: return INF   # distance to the airship's path in plan; INF if none (tests call it)
func _skip(what: String) -> bool: return false
static func loop() -> Array: return []                    # AIRSHIP rounded (TURN_R, 7 points a corner)
```

### 3.10 배선 체크리스트

1.89.0에서 욕실(19)이 들어간 자리마다 거실(20)이 들어가요. 줄 번호는 1.89.0의 것이에요.

| 파일 | 자리 | 할 일 |
| --- | --- | --- |
| `store.gd` | :11 | `const ST_TOY_LIVING := 20` |
| | :14 | `TOY_MAP`에 `20: "living"` |
| | :21 | `STAGE_ORDER`에서 19 바로 뒤에 20 |
| | :22 | `STAGE_TAG`에 `20: "5-4"` |
| | :23 | `NEXT`: `19: [20], 20: []` |
| | :218 | 저장 고치기 목록에 `ST_TOY_LIVING` (이 목록에 없으면 "깬 판" 기록이 복구되지 않아요) |
| | :525 | `NEEDS`에 `20: 19` |
| `game.gd` | :18 | `STAGES[20]` (2.4절) |
| | :26~ | `BOSS`에는 넣지 않아요. 대모는 중간 보스라 `populate`에서 놓아요(장난감 판은 :304에서 돌아가므로) |
| | :218 `boss_pay` | 장난감 갈래를 더해 `ToyFoes.TOYS[type].money`를 쓰게(지금은 1000으로 떨어짐) |
| | :293~294 | 그대로(`enemies.toys.populate(put, SR)`) |
| `world.gd` | :53 | `STAGE_STYLE[20]` (4.1절) |
| | :624~629 | `"living": toy = ToyLiving.new()` |
| `main.gd` | :147 | 스모크 목록에 "20" |
| | :825~843 | `FIRST_MET`는 그대로 두고(최종 검사가 아홉 줄을 지켜요), `first_met_line`이 `LivingFoes.owns(e.type)`이면 `LivingFoes.FIRST_MET[e.type]`을 쓰게 (9.3) |
| | :1359~1367 | `music_for`: 스테이지 20이면 `{"what": "living", ...}` (7.5) |
| `match.gd` | :117, :187 | `MAP_LIVING`, `LIVING_NODES`, `LIVING_EDGES`, `graph_of` (3.7). `offered()`는 그대로 |
| `meta.gd` | :28 | `9, 17, 18, 19, 20:` |
| `codex.gd` | :9 | `CHIPS`에 `["5-4", "5-4"]` |
| | :94~95 | `toy` 도우미는 그대로 두고, 새 카드마다 `"st": ["5-4"]`를 넘겨요(`merge`가 덮어써요; 옛 넷의 카드는 그대로, 9.2) |
| | :148~ | 새 카드 아홉 (9.2) |
| `roomart.gd` | :43, :99~ | 새 재질(5.3) |
| | :254, :261 | `living` 지도의 구역 묶기와 밝기 상한(`LivingArt.ONE`, `CAPPED`, `WHITE_CAP`) |
| | :272 | `SEE_THROUGH`에 새 반투명 재질(`sky`, `shaft`, `bubble`, `flame`, `glass_l`) |
| `roomlight.gd` | :23, :26~31 | `LIVING_PATH := "res://data/living_light.res"`, `path_of("living")` |
| `tests/room_light_bake.gd` | :31 | `--living`이면 `Store.ST_TOY_LIVING` |
| `tacmap.gd` | :21, :44 | `THEME[20]`, `KINDS[20]`(새 아홉의 색과 이름, 9.4) |
| | :218 | 비행선 길을 점선으로, 곤돌라를 그리기 |
| | :393 | `names_of(20)` → `ToyLiving.NAMES` |
| `toyhud.gd` | :531, :542 | `"living": return ToyLiving.PLAN`, `_which()` |
| | 새 | 대모의 체력 띠(9.5) |
| `toyroom.gd` | :22~27 | `hiding(p)`: `"living"` → `ToyLiving.under_cover` |
| `toyfoes.gd` | :28~34 | `TOYS`와 `FEET`에 새 아홉 줄(6.2) |
| | :170~173 | `if world.toy is ToyLiving: LivingFoes.populate(self, put, SR); return` |
| | build·update·_walk·lod·rebake·warm·on_hurt | 맨 앞에 `if LivingFoes.owns(type): return LivingFoes.<같은 이름>(...)` (6.1.1) |
| `toybreak.gd` | struck :349, fell :701, dying :725 | 맨 앞에서 `LivingBreak`로 넘기기 |
| `enemies.gd` | :267 `raycast` | 돌려주는 사전에 맞은 부위 `"part"`를 더하고, 부위가 캡슐(`"o2"`)이면 캡슐로 재기(6.1.2) |
| | :468 `kill` | `rc_burst`처럼 새 종류의 끝 처리(대모의 껍데기 등)를 `LivingFoes.on_kill`로 |
| `ui.gd` | :13, :29~32 | `NOTE[20]`, `NODE_AT[20] = [3, 3]`, `TRACKS`에 `[19, 20]`, `BUILT`에 20 (9.1) |
| | STAGE_TIP | 2.4절의 한 줄 |
| `music.gd` | 새 | 거실 세트(7.5) |
| `snd.gd` | | 바꾸지 않아요(새 소리는 파일 이름만 있으면 돼요) |
| `godot/AUDIO.md`, `README.md`, `REVIEW.md` | | 새 절(12.3) |
| `tools/make_review_bundle.py` | | 새 스크립트를 묶음 목록에(1.89.0이 한 것처럼) |
| `export_presets.cfg` | | `version/name="1.90.0"` |

---

## 4. 배경과 빛

이 방의 빛은 세 가지가 맞서요. 서쪽 창으로 낮게 들어오는 **해**(주황), 동쪽 벽난로의 **불**(주황빛 빨강), 북쪽 TV의 **화면**(푸른빛)이에요. 해는 그림자를 드리우는 유일한 빛이고, 나머지는 그림자 없는 실시간 빛이거나 빛나는 재질이에요.

### 4.1 무대 모양

```gdscript
## SPEC — world.gd STAGE_STYLE[20] (the toy branch, world.gd:609-631, reads every key below)
20: {"toy": true,
	"fog": [0.56, 0.47, 0.44], "density": 0.0045,        # a warm haze: the far wall softens, the near room stays crisp
	"zenith": [0.36, 0.33, 0.45], "glow": [0.09, 0.05, 0.01],
	"hemi": ["f3c79b", "7e7288", 0.40],                  # ambient = lerp(hemi[0], hemi[1], 0.35): apricot over violet
	"moon": ["ffab5e", 0.42],                             # the low sun (Compat); Forward+ uses moon[1] * fplusSun
	"fplusSun": 3.4,
	"lamp": ["ffffff", 0.0],
	"seed": 201, "crates": 24,
	"sunOff": [-84, 19.4, 21],                            # from WSW, 12.6 degrees up: long patches across the floor
	"exposure": 0.92,
	"fill": ["b9c6ff", 0.12], "fillOff": [1.0, 0.4, -0.2],   # a cool bounce from the east (the TV side), no specular
	"shadowFar": 240.0,
	"grade3d": [1.12, 1.04]},                             # saturation, contrast: a touch richer than the bathroom's
```

해의 방향 `(84, −19.4, −21)`을 따라 계산하면, 창 A의 아래 가장자리(14.4)를 지난 빛은 x ≈ −8에서 바닥에 닿고, 창의 위 가장자리(36)를 지난 빛은 동쪽 벽의 y ≈ 3.7에 닿아요. 그래서 두 창의 빛 무늬는 러그와 커피 탁자를 가로질러 길게 누워 화로 돌판과 동쪽 벽의 발치까지 가요. 창살(가로 2 × 세로 3)이 무늬를 여섯 칸으로 나눠요. **이 무늬가 이 방의 얼굴이에요.** 그림자 지도(`shadowFar` 240)의 해상도가 모자라 창살 그림자가 뭉개지면 `moon.directional_shadow_split_*`를 고치고, 고친 값을 보고서에 적으세요.

### 4.2 실시간 빛

```gdscript
## SPEC — LivingFx (godot/scripts/living_fx.gd: class_name LivingFx extends RefCounted; ToyLiving.fx holds one, 3.9)
## its lights: at most 3 lights besides the sun and the fill, none casting shadows
## (Compat draws each light per object again: rendering/limits/opengl/max_lights_per_object stays 8)
const FIRE_LIGHT := {"type": "omni", "at": Vector3(64.0, 4.0, 0.0), "color": "ffae5c", "energy": 1.6, "range": 34.0, "atten": 1.6}
const TV_LIGHT := {"type": "spot", "at": Vector3(0.0, 21.0, -68.5), "dir": Vector3(0, -0.35, 1), "color": "9cc4ff",
	"energy": 0.6, "range": 46.0, "angle": 62.0}   # its colour follows the cartoon's mean colour (4.6), eased by 1 - exp(-8 dt)
const ARC_LIGHT := {"type": "spot", "at": Vector3(-50.0, 27.4, 40.0), "dir": Vector3.DOWN, "color": "ffd59a",
	"energy": 1.2, "range": 30.0, "angle": 48.0}   # the arc lamp's pool on the armchair
# emissive only (no light): the console-table lamp's shade, the fairy lights, the chandelier's bulbs (dim, 0.3),
# the clock's dial lamp, the radiator's glow (no: it is iron; its heat shimmers instead, 4.7)
static func fire_flicker(t: float) -> float:   # 1/f: three sines and a slow noise, never below 0.78
	return clampf(0.9 + 0.05 * sin(t * 7.3) + 0.035 * sin(t * 13.1 + 1.7) + 0.02 * sin(t * 23.9 + 0.4)
		+ 0.04 * (fposmod(sin(floor(t * 3.0) * 12.9898) * 43758.5453, 1.0) - 0.5), 0.78, 1.0)
```

### 4.3 창 너머

창 밖은 **그림 한 장이 아니라 층**이에요. 창 A와 창 B 뒤 x −90에 휜 판(남북 −60..50, 높이 0..60)을 세우고 아래 셰이더를 입혀요. 판은 방의 벽 밖이라 충돌이 없고, 그림자를 드리우지 않아요.

```glsl
// SPEC — LivingFx.SKY: the dusk outside the west windows (a curved card at x -90; UV.x runs south -> north, UV.y top -> bottom)
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
uniform vec3 zenith : source_color = vec3(0.36, 0.33, 0.45);
uniform vec3 horizon : source_color = vec3(1.0, 0.62, 0.36);
uniform vec3 sun_c : source_color = vec3(1.0, 0.78, 0.5);
uniform vec2 sun_uv = vec2(0.58, 0.72);        // just over the roofs, behind window B's northern pane
uniform vec3 roof_c : source_color = vec3(0.16, 0.13, 0.2);
uniform vec3 lamp_c : source_color = vec3(1.0, 0.72, 0.36);
uniform float drift = 1.0;                     // 0 with 움직임 줄이기 (motionLess): the clouds stop
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float s = 0.0; float a = 0.5;
	for (int k = 0; k < 5; k++) { s += a * n2(p); p *= 2.03; a *= 0.5; }
	return s;
}
void fragment() {
	float up = 1.0 - UV.y;
	vec3 c = mix(horizon, zenith, smoothstep(0.08, 0.9, up));
	float d = distance(vec2(UV.x * 2.2, up), vec2(sun_uv.x * 2.2, 1.0 - sun_uv.y));
	c += sun_c * (exp(-d * 9.0) * 1.4 + exp(-d * 2.5) * 0.3);
	// two decks of cloud, their bellies lit from below by the sun
	float cl = smoothstep(0.52, 0.82, fbm(vec2(UV.x * 3.0 + TIME * 0.004 * drift, up * 7.0)));
	vec3 cloud = mix(vec3(0.55, 0.42, 0.52), vec3(1.0, 0.7, 0.48), smoothstep(0.3, 0.9, 1.0 - d));
	c = mix(c, cloud, cl * smoothstep(0.3, 0.6, up) * 0.85);
	// the street's roofs, a TV aerial on every third, warm windows lighting one by one as the clock nears seven
	float col = floor(UV.x * 14.0);
	float roof = 0.2 + 0.08 * step(0.5, h(vec2(col, 3.0))) + 0.05 * h(vec2(floor(UV.x * 37.0), 7.0));
	float aerial = step(0.66, h(vec2(col, 9.0))) * step(abs(fract(UV.x * 14.0) - 0.5), 0.012) * step(up, roof + 0.06);
	float in_roof = max(step(up, roof), aerial);
	c = mix(c, roof_c, in_roof);
	vec2 cell = floor(vec2(UV.x * 90.0, up * 60.0)); vec2 w = fract(vec2(UV.x * 90.0, up * 60.0));
	float pane = step(0.3, w.x) * step(w.x, 0.7) * step(0.3, w.y) * step(w.y, 0.75) * step(up, roof - 0.03) * step(1.0 - aerial, 0.5);
	c += lamp_c * pane * step(0.62, h(cell)) * 0.8;
	ALBEDO = c;
}
```

- 해 질 녘이 흐르게: `LivingFx`가 판의 `sun_uv.y`를 300초 동안 0.72에서 0.82로 내리고, `zenith`를 보라 쪽으로 8% 더 어둡게 해요. 일곱 시(4.8)가 되면 해는 지붕 뒤로 숨고 창의 불빛 셀은 두 배가 돼요. 실제 해(`moon`)의 세기도 같이 15% 줄어요.
- 창유리(`glass_l`): 거의 투명(알파 0.08), 가장자리만 하늘빛을 띠고, 유리 바깥면에 아주 옅은 실내 반사(가짜: 방 안쪽을 향한 밝은 그러데이션)를 둬요.
- **복도 아치 너머** (z 70..92): 진짜 낮은 폴리곤 기하예요. 어두운 복도, 계단 아래쪽, 가족사진 액자 셋, 그리고 끝에 **5-3 욕실의 문**이 반쯤 열려 푸른 타일 빛 한 줄이 새어 나와요(지난 판으로 이어지는 인사). 아기 문 너머라 갈 수는 없어요. 삼각형 6천 개 아래.

### 4.4 빛줄기와 먼지

```glsl
// SPEC — LivingFx.SHAFT: one prism per window pane (6 per window), from the glass along the sun's direction, 70 m long
// UV.x across the shaft (0..1), UV.y along it (0 at the glass, 1 at the far end)
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.72, 0.42);
uniform float strength = 0.08;   // the glare test caps it: never more than 0.1
uniform float sway = 0.0;        // the curtains' breath (LivingFx: 0.15 * sin(t * 0.4))
void fragment() {
	float edge = smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x);
	float fade = (1.0 - UV.y) * (1.0 - UV.y);
	float motes = 0.85 + 0.15 * sin(UV.x * 40.0 + TIME * 0.7 + UV.y * 9.0 + sway * 6.0);
	float near = smoothstep(1.0, 7.0, length(VERTEX));   // walk into it and it thins out instead of fogging the screen
	ALBEDO = tint * strength * edge * fade * motes * near;
}
```

먼지는 빛줄기 안에만 있어요. 작은 사각 160개를 MultiMesh 하나로 그리고, 정점 셰이더가 `TIME`으로 천천히 띄워요(CPU 일 없음). 빛줄기 밖으로 나가면 사라지게, 정점마다 "해의 방향으로 창까지 거슬러 갔을 때 유리 안인가"를 계산해 크기를 0으로 줄여요. 움직임 줄이기에서는 멈춰요.

### 4.5 벽난로

```glsl
// SPEC — LivingFx.FLAME: 3 crossed cards (60 degrees apart) per flame tongue, 5 tongues on the logs
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float seed = 0.0;
uniform float k = 1.0;           // the fire's flicker (4.2), the same number the light uses: they breathe together
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	float n = 0.6 * n2(vec2(uv.x * 3.0 + seed, uv.y * 2.0 - TIME * 1.7)) + 0.4 * n2(vec2(uv.x * 7.0 - seed, uv.y * 5.0 - TIME * 3.1));
	float body = smoothstep(0.5, 0.05, abs(uv.x - 0.5) * (1.3 + uv.y * 2.0)) * (1.0 - uv.y * 0.9);
	float f = smoothstep(0.22, 0.75, body * (0.55 + n) * k);
	vec3 col = mix(vec3(0.85, 0.2, 0.03), vec3(1.0, 0.84, 0.48), smoothstep(0.45, 0.95, f));
	ALBEDO = col * f * 1.25;
}
```

- 장작 셋: 나무껍질 메시(lathe, 24 마디)와 갈라진 틈이 빛나는 숯 재질(틈의 밝기 = `k`).
- 불티: MultiMesh 40개, 위로 오르며 옆으로 흔들리다 1.2~2.4초에 꺼져요. 박자의 첫 박에 장작이 "탁" 하며(효과음 `toy_lv_crack`) 불티 8개를 한꺼번에 튀겨요.
- 벽난로 안은 압정 "fire"예요(3.5). 불 앞의 철망 가리개(fire screen)는 낮아서(0.8 m) 넘어 들어갈 수 있어요. 들어가면 아파요.
- 굴뚝 벽의 돌은 벽돌 셰이더가 아니라 진짜 돌 메시(돌 140개, 하나하나 크기와 높이가 다름)예요. 5.2의 예산 안에서 한 메시로 묶어요.

### 4.6 TV

```glsl
// SPEC — LivingFx.TV: a paper boat on a cartoon sea that rocks to the waltz. LivingFx sets `bars` = WaltzClock.now() / BAR
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform float bars = 0.0;
uniform float snow_k = 0.0;      // the matryoshka's fight: the picture breaks into snow for 2 bars at each of her shells
uniform float dusk = 0.0;        // 0..1 over the stage: the cartoon's sky follows the room's
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec3 cartoon(vec2 uv) {
	vec3 sky = mix(mix(vec3(1.0, 0.85, 0.6), vec3(1.0, 0.55, 0.45), dusk), mix(vec3(0.45, 0.7, 1.0), vec3(0.35, 0.3, 0.6), dusk), uv.y);
	float sea_y = 0.38 + 0.025 * sin(uv.x * 18.0 + bars * 2.0944) + 0.015 * sin(uv.x * 41.0 - bars * 2.0);
	vec3 c = uv.y < sea_y ? mix(vec3(0.1, 0.35, 0.7), vec3(0.25, 0.6, 0.9), uv.y / sea_y) : sky;
	c = mix(c, vec3(1.0, 0.9, 0.5), smoothstep(0.075, 0.07, distance(uv * vec2(1.78, 1.0), vec2(1.35, 0.78 - 0.3 * dusk))));
	float rock = 0.14 * sin(bars * 6.2832);   // one rock a bar: the downbeat at the right, the third beat on the way back
	vec2 p = uv - vec2(0.5 + 0.05 * sin(bars * 0.4), sea_y + 0.02);
	p = mat2(vec2(cos(rock), -sin(rock)), vec2(sin(rock), cos(rock))) * p;
	float hull = step(abs(p.x), 0.13 - p.y * 0.9) * step(-0.05, p.y) * step(p.y, 0.0);
	float sail = step(0.0, p.y) * step(p.y, 0.16) * step(abs(p.x), 0.08 * (1.0 - p.y / 0.16));
	return mix(c, vec3(0.96, 0.95, 0.9), max(hull, sail));
}
void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	vec3 c = cartoon(uv);
	c *= 0.92 + 0.08 * sin(UV.y * 900.0);                       // scanlines
	c *= smoothstep(1.25, 0.45, length(uv - vec2(0.5)) * 1.4);  // the old tube's vignette
	float snow = h(floor(UV * vec2(320.0, 180.0)) + vec2(floor(TIME * 24.0)));
	ALBEDO = mix(c, vec3(snow), snow_k) * 1.3;
}
```

TV 빛(4.2)의 색은 이 그림의 평균색이에요. 셰이더를 CPU에서 다시 그리지 말고, `LivingFx.tv_mean(bars, dusk)`가 바다·하늘·배의 넓이 비로 평균을 셈해요(시험 L-15가 셰이더를 찍은 그림의 평균과 5% 안인지 봐요).

### 4.7 작은 빛과 움직임

| 무엇 | 어떻게 | 박자 |
| --- | --- | --- |
| 꼬마전구 줄 (짚라인 둘, 벽난로 선반의 가랜드) | 전구 하나는 지름 0.35 m 유리 구슬과 그 안의 필라멘트. MultiMesh 하나, 전구 180개. 색은 따뜻한 흰빛 `ffe2a8` | 마디의 첫 박에 1.0, 셋째 박까지 0.7로 내려감. 번쩍임 줄이기(`flashLess`)에서는 늘 0.85 |
| 샹들리에 | 놋쇠 팔 여섯, 초 모양 전구, 크리스털 방울 36개(굴절 없이 반짝이는 재질) | 꼭두각시가 고리 레일을 지나면 방울이 흔들려요(정점 셰이더, 감쇠 진동) |
| 라디에이터 | 위로 아지랑이(화면을 흔드는 셰이더 대신, 얇은 굴절 없는 판에 노이즈로 밝기만 흔듦) | 없음 |
| 커튼 | 와인색 벨벳, 접힌 주름 12개, 아래 끝이 바닥에 닿아 고임. 정점 셰이더로 숨 쉬듯 흔들림(0.15 m) | 없음 |
| 축음기 | 레코드판이 0.12 바퀴/초로 돌고(3.5), 바늘 팔이 판의 홈을 따라 천천히 안으로 | 대모의 싸움 동안 바늘이 판을 긁어 음악이 한 번 튀어요(7.6) |
| 괘종시계 | 4.8 | 추가 한 마디에 한 번 흔들려요 |
| 화분과 몬스테라 | 잎 11장이 따로 흔들려요(바람 대신 라디에이터의 더운 공기) | 없음 |

### 4.8 괘종시계

방의 시간은 이 시계가 정해요. 게임을 시작하면 바늘이 **6시 55분**에 있어요.

```gdscript
## SPEC — the clock (ToyLiving): its face drawn in LivingTex.dial() (roman numerals, a moon dial in the arch)
const CLOCK_START := 6.0 * 3600.0 + 55.0 * 60.0     # 6:55:00 at the start
const SEVEN_AT := 300.0                              # play seconds to 7:00 (paused time does not count)
# hands: hour and minute turn with play time (real minutes); the second hand jumps once a beat (3 per second, a toy's
# clock: say so in the README); the pendulum swings once a bar: tick at one end on odd bars, tock at the other on even bars.
# At SEVEN_AT: the room's music hands over to the chime (7.6); 7 strikes, one a bar; the sun card sinks (4.3);
# the matryoshka wakes if she still sleeps (6.11). If you clear the stage before seven, the clock still strikes on the
# results screen's first bar (a small reward to hear).
```

### 4.9 눈부심과 밝기

밝은 크림 벽, 상아색 건반, 하얀 갓은 해를 받으면 하얗게 날아가요. 지난 세 방처럼 재질의 밝기 상한을 둬요.

```gdscript
## SPEC — LivingArt glare rules (roomart.gd:254-261 pattern)
const CAPPED := ["plaster", "ivory", "shade", "paper", "glass_l", "ceramic"]
const WHITE_CAP := 0.74          # a little lower than the bathroom's 0.78: this sun comes in flat and hits walls square
const ONE := ["north", "east", "south", "west", "middle", "walls", "view"]   # the regions merged into one mesh each
```

조준 시험에 `_living_glare_check`를 더해요(11.4). 거의 흰 픽셀(밝기 0.92 넘음)이 3% 아래이고, 평균 밝기가 `MEAN_LIVING`(0.30)과 0.9 사이여야 해요. 저녁 방이라 다른 방(욕실 0.4)보다 기준이 낮아요.

```gdscript
## SPEC — the seven views (main.gd's `cam x y z yaw pitch`; yaw 0 looks north (-z), PI south, -PI/2 east)
const LIVING_VIEWS := {
	"start":     "0 1.7 58 0 0",
	"window":    "-30 8.7 -6 1.5708 -0.05",    # into the sun, both windows: the hardest
	"fireplace": "20 2.5 0 -1.5708 0",
	"tv":        "0 9.7 -30 0 -0.1",
	"mantel":    "58 20.9 10 3.1416 -0.2",
	"shelf":     "66 24.1 -40 1.5708 -0.25",
	"under":     "0 1.7 -66 3.1416 0",          # from under the media console
}
const MEAN_LIVING := 0.30
```

### 4.10 빛 굽기

`RoomLight`는 그늘과 트임만 굽는다는 것을 잊지 마세요(해의 그림자는 실시간이에요).

```bash
godot --headless --path godot res://tests/room_light_bake.tscn -- --living
```

- `roomlight.gd`: `LIVING_PATH := "res://data/living_light.res"`, `path_of("living")`.
- 굽는 면은 120,000개 아래. 욕실(87,482면)이 19초였으니 30초 안팎이면 돼요.
- 방의 모양(충돌 상자나 큰 메시)을 바꾸면 다시 구워요. 색만 바꾸면 굽지 않아도 돼요. `run.gd`가 굽기의 서명을 봐요(1.89.0의 :13050과 같은 검사, 11.2 L-16).

---

## 5. 최고 화질의 뜻

"최고 화질"은 느낌이 아니라 아래 숫자예요. 지난 세 방(주방·마당·욕실)과 같은 기준이고, 몇 가지는 더 높아요.

### 5.1 모양

```gdscript
## SPEC — LivingArt quality floor
static func segs(r: float) -> int:      # round things: the segment count by radius (lathe, cyl, disc, ball)
	return 16 if r < 0.5 else (24 if r < 2.0 else (32 if r < 6.0 else 48))
const BEVEL_MIN := 0.04                 # every box edge you can see; furniture 0.08, the coffee table's top 0.12 (a soft round)
const CURVE_M := 6                      # _curve() subdivisions for every swept profile (piping, rods, the arc lamp)
```

| 물건 | 꼭 보여야 하는 것 |
| --- | --- |
| 마루 | 청어뼈 무늬(널 하나 0.8 × 4.8 m), 널마다 색·결 방향이 다름, 널 사이 0.03 m 홈(노멀이 아니라 진짜 홈은 아니어도 됨: 텍스처의 어두운 선과 빛 굽기의 그늘), 벽을 따라 걸레받이(높이 1.6, 몰딩 단면) |
| 벽 | 의자 높이 몰딩(14.4) 아래는 청록 판넬(판넬마다 테두리 단면), 위는 크림 회벽에 아주 옅은 금빛 다마스크, 천장 아래 크라운 몰딩(단면 5단) |
| 소파 | 벨벳(빛을 등지면 테두리가 밝아지는 재질), 쿠션 셋은 `RoomKit.cushion`으로 가운데가 처짐, 등받이 쿠션의 단추 18개(오목), 다리 여섯(놋쇠 끝), 니트 담요(`RoomTex.knit`)가 등받이에 걸침 |
| 피아노 | 검은 래커(강한 반사), 건반 52+36개 하나하나 메시(흰 건반 사이 0.02 홈), 촛대 둘, 악보대에 펼친 악보(종이 휨), 페달 셋 |
| 책장 | 책 300권 이상(크기·색·두께·기울기가 다름, 몇 권은 눕혀 쌓음, 금박 띠), 책 계단(3.4)은 같은 책들로 지어 다른 책과 구별되지 않게 |
| 괘종시계 | 호두나무 몸통, 아치 모양 머리, 유리 문 너머 놋쇠 추(진자 막대와 원판), 무게추 셋(사슬), 다이얼의 로마 숫자, 위 아치의 달 그림 |
| 축음기 | 나팔(놋쇠, 24마디 lathe를 꽃잎 8장으로 주름), 레코드(홈은 텍스처의 동심원과 빛 줄), 바늘 팔 |
| 러그 | 둥근 양모, 가장자리 술 0.6 m(MultiMesh), 모양은 RoomTex.rug 방식의 1024² 그림: 녹 빛 바탕, 남색 테두리와 가운데 메달 |
| 커피 탁자 | 원목 상판(나뭇결이 이어짐), 다리는 선반에 깎은 모양(lathe), 위에 찻잔 세트(찻주전자·잔 둘·각설탕 그릇), 반쯤 맞춘 퍼즐, 꽃병의 튤립 다섯 |
| 창 | 나무 창틀(단면이 있는 살), 창턱의 선인장 화분 셋, 커튼과 놋쇠 봉, 술 달린 끈 |

### 5.2 예산

| 무엇 | 한도 | 견줄 것(1.89.0) |
| --- | --- | --- |
| 방 메시 | 95개 아래 | 욕실 78, 주방 63, 마당 70 |
| 방 삼각형 | 260,000 아래 | 욕실 104,478, 주방 136,121, 마당 317,632 |
| 굽는 면 | 120,000 아래 | 욕실 87,482 |
| 적 하나 가까이(LOD0) | 9,000 아래(대모 20,000) | |
| 적 하나 중간(LOD1) | 4,000 아래 | |
| 적 하나 멀리(LOD2) | 1,200 아래, 메시 하나·재질 하나 | |
| 그리기 호출(시작 자리, 컴퓨터) | 300 아래 | |
| 음악(새 ogg 모두) | 3.6 MB 아래 | |
| 새 효과음(WAV) | 2.2 MB 아래 | 8.6의 어림 1.9 MB |
| 프레임 시간(1280 × 720) | 욕실의 같은 자리보다 20% 넘게 느려지지 않음 | 같은 기계, 같은 그래픽 설정에서 잼 |

### 5.3 재질

`RoomArt.mat()`(roomart.gd:99~)에 새 이름을 더해요. 셰이더를 새로 만들기보다 지금 있는 셰이더(`_lit`, `_rug`, `_dent`)의 값을 바꿔 써요.

```gdscript
## SPEC — new RoomArt materials (name: what it must look like). Albedo textures come from LivingTex, made in code (R2).
const LIVING_MATS := {
	"parquet":  "oak herringbone, LivingTex.parquet() 1024^2, rough 0.55, a faint clear-coat sheen",
	"plaster":  "cream with gold damask 4% contrast, LivingTex.damask() 512^2, rough 0.9 (CAPPED)",
	"wainscot": "teal paint over raised panels, rough 0.7",
	"velvet":   "terracotta/mustard/wine; rough 0.95 + a rim term 0.35 (light from behind the eye's line brightens the edge)",
	"lacquer":  "piano black 0.03 albedo, rough 0.12, specular 0.6",
	"walnut":   "LivingTex.walnut() 512^2, rough 0.5",
	"brass":    "metallic 1.0, rough 0.32, albedo c8a050 (no env map in Compat: a fake one from the hemi colours)",
	"ivory":    "keys and shades, rough 0.4 (CAPPED)",
	"paper":    "book pages, sheet music, origami: rough 1.0, two-sided (CAPPED)",
	"wicker":   "LivingTex.wicker() 512^2 weave, rough 0.85",
	"marble":   "white with grey veins, LivingTex.marble() 512^2, rough 0.25",
	"iron":     "radiator and fire screen, rough 0.6, metallic 0.8",
	"ceramic":  "pots and the table lamp, rough 0.3 (CAPPED)",
	"glass_l":  "see-through (SEE_THROUGH), alpha 0.08, rim tint",
	"stone":    "fieldstones of the chimney breast, LivingTex.stone() 512^2",
	"wool":     "the rug: RoomArt._rug shader with LivingTex.rug_round() 1024^2",
}
```

### 5.4 그림(LivingTex)

`RoomTex`처럼 한 번 만들고 `_keep(key, make)`로 붙들어 둬요. 바깥 그림 파일은 쓰지 않아요(R2).

```gdscript
## SPEC — LivingTex (godot/scripts/living_tex.gd): class_name LivingTex extends RefCounted
static func parquet() -> ImageTexture: return null   # 1024^2: herringbone at 45 deg, 24 planks across; per plank: hue +-3 deg,
	# value +-6%, grain running along the plank (RoomTex.oak's noise stretched 1:9), a 2 px dark joint, mipmaps on
static func damask() -> ImageTexture: return null    # 512^2: a repeating medallion and leaf in gold over cream, 4% contrast
static func rug_round() -> ImageTexture: return null # 1024^2: rust field, indigo border 12% of the radius with a gold guard
	# stripe, an indigo medallion with 8 petals, a pile noise, 3% darker under where the coffee table's legs stand
static func walnut() -> ImageTexture: return null    # 512^2
static func wicker() -> ImageTexture: return null    # 512^2: over-under weave, 18 strands
static func marble() -> ImageTexture: return null    # 512^2: veins by ridged fbm
static func stone() -> ImageTexture: return null     # 512^2: albedo variation for the fieldstones (the stones are meshes)
static func spines() -> ImageTexture: return null    # 1024^2 atlas of 64 book spines: cloth colours, gilt bands, a title
	# block as abstract lines (no readable words), 4 of them the old toy-box picture books of stage 5 (a quiet callback)
static func dial() -> ImageTexture: return null      # 512^2 clock face: roman numerals, a moon dial in the arch
static func sheet_music() -> ImageTexture: return null   # 512^2: staves with the waltz's first 8 bars (7.2), readable!
```

악보대의 악보에는 **이 판의 왈츠 첫 여덟 마디**가 진짜 악보로 그려져요(7.2의 음표 그대로). 피아노를 아는 사람만 알아볼 숨은 선물이에요.

---

## 6. 처음 보는 적 아홉

지금 게임의 장난감 적은 넷이에요: 플라스틱 군인, 액션 피규어, 태엽·RC 유닛, 조립 블록 피규어. 이 넷, 그리고 다른 방의 팀 모드 장치(러시 모드의 거대 로봇과 요새, 얼음 모드의 주인 손, 호위 모드의 압정과 쥐덫)와 다른 방에만 있는 물건(주방의 토스터, 욕실의 고무 오리 같은 것)은 **스테이지 20에 하나도 나오지 않아요**(R4). 투석기·발판·아픈 자리(압정 틀)·푹신한 자리·타는 것(기차 틀)처럼 장난감 방이 함께 쓰는 틀은 거실도 쓰지만, 모두 거실의 물건으로 다시 지어요(3.5: 비행선, 풀무, 벽난로, 선인장 화분). 아래 아홉은 이 저장소의 어디에도 없는 이름과 모양이에요(시험 L-20이 옛 넷의 `type`이 스테이지 20에 없음을 봐요).

| 종류(`type`) | 이름 | 수 | 체력 | 돈 | 한 줄 |
| --- | --- | --- | --- | --- | --- |
| `tumbler` | 오뚝이 | 10 | 520 | 1,600 | 흔들어서 밑동을 드러내야 아파요. 박자에 맞춰 쏘면 공명해요 |
| `jackbox` | 깜짝 상자 | 8 | 240 | 1,300 | 손잡이를 돌려 왈츠 두 마디를 연주한 뒤 튀어나와요 |
| `spintop` | 배틀 팽이 | 14 | 130 | 900 | 빨리 도는 동안 총알이 튕겨요. 지치면 경기장으로 돌아가요 |
| `origami` | 종이학 | 24 (여섯씩 넷) | 28 | 300 | 무리 지어 날다가 1·2·3박에 차례로 내리꽂혀요 |
| `nutcracker` | 호두까기 인형 | 18 (여섯씩 셋) | 150 / 220 / 130 | 1,200 | 북 치는 병사의 박자에 맞춰 일제 사격해요 |
| `marionette` | 꼭두각시 곡예사 | 8 | 170 | 1,300 | 줄 다섯을 다 끊으면 쓰러져요 |
| `ballerina` | 오르골 발레리나 | 5 | 280 | 2,000 | 주위 적을 빠르게 하고, 음악의 오르골 층이 그녀의 소리예요 |
| `bubblefrog` | 비눗방울 개구리 | 12 | 200 | 1,200 | 큰 방울에 가두어 띄워 올려요 |
| `matryoshka` | 마트료시카 대모 | 1 (중간 보스) | 4,900 (다섯 껍데기) | 2,000 | 껍데기마다 싸우는 법이 달라요 |

합: 10 + 8 + 14 + 24 + 18 + 8 + 5 + 12 + 1 = **100**.

### 6.1 공통 틀

#### 6.1.1 파일과 연결

```gdscript
## SPEC — godot/scripts/living_foes.gd
class_name LivingFoes extends RefCounted
const KINDS := ["tumbler", "jackbox", "spintop", "origami", "nutcracker", "marionette", "ballerina", "bubblefrog", "matryoshka"]
static func owns(type: String) -> bool: return type in KINDS
static var rng := RandomNumberGenerator.new()      # gameplay choices only: seeded 7170 in populate (R7)
static var fx_rng := RandomNumberGenerator.new()   # looks only (wobble phases, sparks, idle fidgets): seeded 7171
# Each kind lives in its own file under godot/scripts/living/: ks_tumbler.gd (KsTumbler) ... ks_matryoshka.gd (KsMatryoshka),
# each with: static func rig(tf, e) (the model), static func act(tf, e, dt, dist, to) (the AI), static func pose(tf, e, dt),
# static func far(tf, e) (LOD2 mesh), and the kind's constants. LivingFoes only dispatches.
# The framework's helpers, one class a file:
#   godot/scripts/living/keepsake_art.gd  KeepsakeArt: the nine kinds' shared materials (lacquer, painted wood, tin, paper,
#                                         porcelain, felt, glass eyes, gold leaf) and painted faces from LivingTex, made once
#                                         in LivingFoes.warm() and shared by every foe (no material made per foe)
#   godot/scripts/living/living_break.gd  LivingBreak: how each kind breaks (6.1.6), called by toybreak.gd's three guards below
#   godot/scripts/living/living_shots.gd  LivingShots: corks, juggling balls and bubbles (6.7, 6.8, 6.10), pooled like Proj's
#   godot/scripts/living_fx.gd            LivingFx: the room's lights and shaders (4), the telegraph (6.1.4), sfx (8.4)
```

옛 넷의 코드를 바꾸지 않고, 갈림길 하나씩만 둬요.

```gdscript
## SPEC — the guards. One line at the top of each function; the old four never reach them.
# toyfoes.gd
func build(e, type, opts):              if LivingFoes.owns(type): return LivingFoes.build(self, e, type, opts)        # :132
func update(e, dt, dist, to, face_yaw): if LivingFoes.owns(e.type): return LivingFoes.update(self, e, dt, dist, to, face_yaw)  # :408
func _walk(e, sp, dt, aim, at = null):  if LivingFoes.owns(e.type): return LivingFoes.walk(self, e, sp, dt, aim, at)   # :397
func lod(e, phone, esh):                if LivingFoes.owns(e.type): return LivingFoes.lod(self, e, phone, esh)       # :574
func rebake(e):                         if LivingFoes.owns(e.type): return LivingFoes.rebake(self, e)                # :606
func on_hurt(e):                        if LivingFoes.owns(e.type): return LivingFoes.on_hurt(self, e)               # :1252
func warm():                            # :957, at its end:
	LivingFoes.warm(self)               # every kind's meshes, materials and shaders made once, behind the loading card
# toybreak.gd
func struck(e, at, dir, weak, dmg):     if LivingFoes.owns(e.type): return LivingBreak.struck(self, e, at, dir, weak, dmg)   # :349
func fell(e, weak, dir, seen := true):  if LivingFoes.owns(e.type): return LivingBreak.fell(self, e, weak, dir, seen)        # :701
func dying(e, dt):                      if LivingFoes.owns(e.type): return LivingBreak.dying(self, e, dt)                    # :725
```

#### 6.1.2 맞은 부위와 줄(캡슐)

지금 `Enemies.raycast`(enemies.gd:267)는 구만 재고, 어느 부위를 맞았는지 돌려주지 않아요. 꼭두각시의 줄과 오뚝이의 밑동처럼 "어디를 맞았나"가 규칙인 적을 위해 두 가지를 더해요. 옛 적은 그대로예요.

```gdscript
## SPEC — enemies.gd
# (1) a part may be a capsule: {"o": Vector3, "o2": Vector3, "r": float, ...}; raycast tests it with ray_capsule
# (2) the winning part is returned as "part" and kept on the foe until damage() has used it
var hit_part := {}   # a new Foe field ({} = the body: splash, fire, bleed)
static func ray_capsule(o: Vector3, d: Vector3, a: Vector3, b: Vector3, r: float) -> float:   # d is a unit vector; -1 if missed
	var ab := b - a; var w0 := o - a
	var bd := d.dot(ab); var cc := ab.dot(ab); var dd := d.dot(w0); var ee := ab.dot(w0)
	var den := cc - bd * bd
	var s := clampf((ee - bd * dd) / den, 0.0, 1.0) if den > 1e-8 else 0.0   # the closest point of the segment to the ray
	var oc := o - (a + ab * s)
	var bb := oc.dot(d); var disc := bb * bb - (oc.length_squared() - r * r)
	if disc < 0.0: return -1.0
	var t := -bb - sqrt(disc)
	return t if t >= 0.0 else -bb + sqrt(disc)
# in raycast's loop:  var t := ray_capsule(o, d, part_centre(e, p), part_end(e, p), pr) if p.has("o2") else <the sphere test as now>
# when it picks a part: r_part = p;  at its end: hit.hit_part = r_part;  return {..., "part": r_part}
# damage(): if e.toy and LivingFoes.owns(e.type): LivingFoes.took(self, e, dmg, _at, dir, weak, e.hit_part); then e.hit_part = {}
```

`part_end(e, p)`는 `part_centre`와 같은 식으로 `p.o2`를 돌려요. 부위의 `o`는 매 프레임 바꿔도 돼요(오뚝이가 기울면 부위도 함께 기울고, 꼭두각시의 줄은 손과 막대 사이에 걸쳐요).

#### 6.1.3 왈츠 시계

모든 공격은 마디의 박 위에 떨어져요. 그 박은 음악이 정해요.

```gdscript
## SPEC — godot/scripts/waltz_clock.gd
class_name WaltzClock extends RefCounted
const BPM := 180.0
const BEATS := 3
const BEAT := 60.0 / BPM              # 0.3333 s
const BAR := BEAT * BEATS             # 1.0 s: one bar a second, so "bars" and "seconds" read the same in this stage
const BARS := 32
const LOOP := BAR * BARS              # 32 s: the living set's loop (7.1)
static var game_t := 0.0              # play time in this stage (paused time does not count)
static func reset() -> void: game_t = 0.0
static func tick(dt: float) -> void: game_t += dt
## the stage's clock: the music's own position while the living set plays (so the room hears what it sees), else play time
static func now() -> float:
	return Music.l_time if Music.l_on else game_t
static func beat_f() -> float: return now() / BEAT                 # beats since the start (a float)
static func beat_in_bar() -> int: return int(floor(beat_f())) % BEATS   # 0 = the downbeat
## seconds from music time t to the next beat k (0, 1 or 2 of a bar; -1: any beat) at least `at_least` away
static func until_beat_from(t: float, k: int, at_least: float) -> float:
	var b := t / BEAT; var n := ceil(b)
	while true:
		if (k < 0 or int(n) % BEATS == k) and (n - b) * BEAT >= at_least: return (n - b) * BEAT
		n += 1.0
	return 0.0
## seconds to the next beat k at least `at_least` away (never under 0.75 bar for a warning: 6.1.4)
static func until_beat(k: int, at_least := 0.75 * BAR) -> float: return until_beat_from(now(), k, at_least)
static func until_downbeat(at_least := 0.75 * BAR) -> float: return until_beat(0, at_least)
## the play time (game_t) of that beat: the strike time of every attack. Store THIS and compare it with game_t; never store
## now() + something (now() goes round at LOOP and jumps whole bars at the music's cues and the needle's skips: 7.5)
static func strike_at(k: int, at_least := 0.75 * BAR) -> float: return game_t + until_beat(k, at_least)
```

`Music.l_time`과 `Music.l_on`은 7.5에서 만들어요. 음악을 끄면(음량 0) `l_on`은 그래도 참이에요(재생은 계속되고 소리만 꺼짐). 일시정지와 이어하기 화면에서는 음악이 그 자리에 잡히고 놀이 시간도 멈추니 두 시계가 함께 멈춰요(7.5). **공격의 때는 `strike_at()`으로 저장하고 `game_t`와 견줘요.** 박의 자리는 음악의 시계에서, 길이는 놀이 시간에서 와요(7.5의 "두 시계").

#### 6.1.4 예고(텔레그래프)

```gdscript
## SPEC — LivingFx.telegraph: ONE look for every warning in this stage (the skill: the same warning language everywhere)
## a gold ring (GOLD_WARN) on the ground or a gold dashed line for a path; its dashes are the beats left: 3 dashes ... 1 dash,
## each going out with a tick (toy_lv_warn_tick) on its beat; at the strike the ring flashes once and is gone.
## Never shorter than 0.75 bar. Colour is not alone: the dash count and the tick carry it too (colour-blind players).
static func telegraph(at: Vector3, r: float, strike_in: float, kind := "ring", to := Vector3.ZERO) -> int: return 0   # returns an id
static func cancel(id: int) -> void: pass
```

| 예고 | 모양 | 쓰는 적 |
| --- | --- | --- |
| `ring` | 바닥의 금빛 고리, 반지름 = 닿는 거리 | 오뚝이의 내려찍기, 꼭두각시의 낙하, 대모의 내려찍기 |
| `line` | 바닥의 금빛 점선, 끝에 화살촉 | 팽이의 돌진, 대모의 구르기, 종이학의 급강하(공중에 그림) |
| `cone` | 바닥의 금빛 부채꼴 | 깜짝 상자의 주먹, 근위병의 찌르기 |
| `glint` | 적의 몸에 금빛 반짝임이 커짐 | 발레리나의 거울, 호두까기의 일제 사격(총구마다) |

#### 6.1.5 상태 틀

```gdscript
## SPEC — every living foe's AI is these states; e.state holds the name, e.state_t the time in it
## sleep -> idle -> alert ("!" over it: Hud's react bar, 1.74.0) -> act (the kind's verbs) -> recover -> act ...
## hurt is not a state: a hit plays a flinch on top of any state (6.1.6)
## A verb is {name, wind (bars, >= 0.75), beat (0, 1, 2), strike: Callable, recover (bars)}: LivingFoes.start_verb(e, verb)
## asks WaltzClock.until_beat(verb.beat, verb.wind * BAR) for the strike time and starts the telegraph with that time.
```

#### 6.1.6 맞았을 때(모든 종류)

- 맞은 자리에서 재료에 맞는 조각(나무 부스러기, 종이 조각, 쇳가루 불꽃, 칠 조각)과 소리(`toy_lv_hit_wood`, `_paper`, `_tin`, `_lacquer`, `_porcelain`).
- 0.08초 주황 번쩍임은 쓰지 않아요(장난감은 지금도 쓰지 않아요). 대신 재질의 밝기가 0.06초 동안 1.25배.
- 맞은 부위가 약점이면 소리가 한 단계 높고 조각이 두 배.
- 넉백은 지금 장난감의 0.9를 쓰되, 무게(`mass`)로 나눠요: 오뚝이 4, 호두까기 2, 대모 20.

### 6.2 표에 더할 줄

```gdscript
## SPEC — toyfoes.gd TOYS and FEET: nine rows more (spawn, codex, tacmap and pay all read TOYS)
"tumbler":    {"name": "오뚝이",            "hp": 520, "speed": 0.9, "r": 1.5,  "h": 3.2, "money": 1600, "sight": 22.0, "mass": 4.0},
"jackbox":    {"name": "깜짝 상자",         "hp": 240, "speed": 0.0, "r": 1.25, "h": 2.4, "money": 1300, "sight": 26.0},
"spintop":    {"name": "배틀 팽이",         "hp": 130, "speed": 9.0, "r": 0.8,  "h": 1.2, "money": 900,  "sight": 28.0},
"origami":    {"name": "종이학",            "hp": 28,  "speed": 7.5, "r": 0.9,  "h": 0.8, "money": 300,  "sight": 34.0, "fly": true},
"nutcracker": {"name": "호두까기 인형",     "hp": 150, "speed": 2.4, "r": 0.55, "h": 3.4, "money": 1200, "sight": 30.0},   # hp by role, 6.7
"marionette": {"name": "꼭두각시 곡예사",   "hp": 170, "speed": 4.0, "r": 0.6,  "h": 3.0, "money": 1300, "sight": 30.0, "fly": true},
"ballerina":  {"name": "오르골 발레리나",   "hp": 280, "speed": 0.0, "r": 1.4,  "h": 4.2, "money": 2000, "sight": 24.0},
"bubblefrog": {"name": "비눗방울 개구리",   "hp": 200, "speed": 3.0, "r": 1.0,  "h": 1.6, "money": 1200, "sight": 26.0},
"matryoshka": {"name": "마트료시카 대모",   "hp": 4900, "speed": 1.6, "r": 3.2, "h": 9.0, "money": 2000, "sight": 40.0, "mid": true},
# FEET: [minx, maxx, minz, maxz] of the foot box, as the old rows (a round base gives its square)
"tumbler": [-1.1, 1.1, -1.1, 1.1], "jackbox": [-1.2, 1.2, -1.2, 1.2], "spintop": [-0.3, 0.3, -0.3, 0.3], "origami": [-0.2, 0.2, -0.2, 0.2],
"nutcracker": [-0.55, 0.55, -0.4, 0.6], "marionette": [-0.3, 0.3, -0.3, 0.3], "ballerina": [-1.4, 1.4, -1.0, 1.0],
"bubblefrog": [-0.8, 0.8, -1.1, 1.1], "matryoshka": [-3.0, 3.0, -3.0, 3.0],
```

---

### 6.3 오뚝이 `tumbler`

**모습.** 달걀꼴 몸, 유광 주황 칠(`f07a1e`, 거의 거울처럼 해를 비춤). 크림빛 얼굴(`f4e3c8`)에 동그란 눈, 발그레한 볼(`e25b5b`), 웃는 입, 정수리의 작은 상투. 키 3.2 m, 둥근 밑동 반지름 1.5 m. 몸 안에 놋쇠 방울이 있어서 흔들릴 때마다 소리가 나요. 칠이 벗겨진 자리 둘(오래 가지고 논 장난감), 바닥의 펠트 원판.

**움직임.** 걷지 못해요. 몸을 흔들어 굴러요: 한 마디에 한 번 앞으로 기울며 0.9 m 나아가요. 그래서 느리지만 멈추지 않아요.

**규칙: 흔들어야 아파요.** 몸통은 두꺼운 칠 나무라 ×0.35예요. 밑동은 ×1.8이지만 몸이 32° 넘게 기울었을 때, 그리고 밑동이 쏘는 사람 쪽을 볼 때만 맞아요. 총알은 몸을 밀어요(충격량). 그래서 **흔들리는 박자에 맞춰 쏘면 공명**해서 크게 기울고, 막 쏘아 대면 한쪽으로 조금 기울 뿐이에요. 저격 한 발(125)이면 한 번에 넘어가요.

```gdscript
## SPEC — KsTumbler
const OMEGA := TAU / WaltzClock.BAR     # its own rocking: one swing a bar
const ZETA := 0.05                      # dry: amplitude x0.73 a bar
const ZETA_WET := 0.02                  # for 4 s after a water hit (펌프 물총): it rocks longer
const KICK := 0.03                      # rad/s of swing per point of damage, times the lever (part height / 2.6)
const RULER_KICK := 3.0                 # the 30 cm ruler's hit pushes three times as hard
const BARE := deg_to_rad(32.0)          # past this tilt the base shows
const PARTS := [   # o leans with the tilt every frame (rotate about the floor contact)
	{"id": "head", "o": Vector3(0, 2.6, 0), "r": 0.95, "mult": 0.35, "weak": false},
	{"id": "body", "o": Vector3(0, 1.4, 0), "r": 1.45, "mult": 0.35, "weak": false},
	{"id": "base", "o": Vector3(0, 0.35, 0), "r": 1.1, "mult": 1.8, "weak": true},   # only when |tilt| > BARE and it faces the shooter
]
## tilt is a 2D angle (x: pitch toward its facing, z: roll); its swing obeys a spring:
##   tilt_v += (-OMEGA * OMEGA * tilt - 2.0 * zeta * OMEGA * tilt_v) * dt;  tilt += tilt_v * dt
##   a hit adds  tilt_v += dir_flat * KICK * dmg * lever  (dir_flat: the shot's direction on the ground, in its frame)
## So hits that land as it swings away from you add up (resonance); a steady stream only leans it ~6 degrees.
```

| 동작 | 예고 | 때림 | 피해 | 받아치기 |
| --- | --- | --- | --- | --- |
| 박치기 (3.5 m 안, 앞 ±50°) | 2박 동안 뒤로 36° 젖힘(**밑동이 나를 봄**), `cone` | 다음 첫 박에 앞으로 45° | 45, 넉백 8 m/s | 젖히는 동안 밑동을 쏴요: 예고가 곧 기회 |
| 세 번 흔들어 내려찍기 (3.5~9 m에 4마디 머물면) | 세 마디 동안 12°, 24°, 40°로 커지며 방울이 점점 크게, `ring` 반지름 6 | 넷째 마디 첫 박에 70°까지 쓰러졌다 일어나며 바닥을 침 | 25 (바닥에 선 사람만: 뛰면 피함) | 첫 박에 뛰기 |
| 구르기 | 없음(늘 하는 것) | | 부딪히면 10, 넉백 4 | |

**부서짐.** 체력이 0이 되면 칠의 이음매를 따라 달걀처럼 위아래로 갈라져요. 놋쇠 방울이 굴러 나와 바닥을 구르며 울리다 멈추고(진짜 물리 조각, 20초 남음), 아래 반쪽은 혼자 흔들리다 서요.

**소리.** `toy_tumb_bell`(흔들림의 양 끝마다, 기울기에 비례한 크기), `toy_tumb_knock`(맞음: 속이 빈 나무), `toy_tumb_slam`, `toy_tumb_crack`, `toy_tumb_roll`(방울 구르기).

### 6.4 깜짝 상자 `jackbox`

**모습.** 양철 상자 2.4 m, 남색(`1f3f8f`)에 노란 마름모(`f2c230`), 모서리의 놋쇠 보강, 옆의 놋쇠 손잡이(크랭크). 안에는 용수철 위의 광대: 빨강·흰색 마름모 옷, 방울 셋 달린 고깔, 크게 웃는 얼굴. 그리고 **가위 팔(지그재그로 늘어나는 팔) 끝의 권투 장갑** 한 쌍.

**규칙: 왈츠를 연주하고 튀어나와요.** 보고 있으면 손잡이를 돌려요. 손잡이가 한 바퀴 돌 때마다 음악의 **첫 두 마디 선율(D4 B4 · A4 G4 D4)**이 한 음씩, 음악의 박에 맞춰 나와요. 다섯째 음 다음의 첫 박에 뚜껑이 열리고 광대가 튀어나오며 장갑이 날아와요.

```gdscript
## SPEC — KsJackbox
const MOTIF := [[0, 0, 62], [0, 1, 71], [1, 0, 69], [1, 1, 67], [1, 2, 62]]   # [bar, beat, midi]: the waltz's bars 1-2 (7.2)
                                                                             # (bar 1's B4 lasts two beats: the crank plays it once)
                                                                             # each note an octave up, as the music box plays the tune:
                                                                             # LivingFx.sfx("toy_jack_tine", g, at, pow(2.0, (midi + 12 - 74) / 12.0))
                                                                             # (the tine is a D5, 74: 8.3), so D5 B5 A5 G5 D5
const CRANK_BARS := 2                  # cranking = the telegraph (>= 0.75 bar, always)
const POP_REACH := 7.0                 # the gloves fly out to 7 m along the line to where you were at the motif's last note
const POP_TIME := 0.12                 # s to full reach: strafe during the last beat and it misses
const PUNCH := 40.0                    # and knockback 6
const SWAY_BARS := 3                   # out, swaying: the jester's head is open
const JAM_HITS := 2                    # crank hits while it cranks: jammed for JAM_BARS
const JAM_BARS := 4
const PARTS := [
	{"id": "box", "o": Vector3(0, 1.2, 0), "r": 1.25, "mult": 0.15, "weak": false},         # 0.6 while jammed (the lid is loose)
	{"id": "crank", "o": Vector3(1.35, 1.3, 0), "r": 0.35, "mult": 1.0, "weak": false},     # counts hits; on the box's right side
	{"id": "head", "o": Vector3(0, 3.6, 0), "r": 0.55, "mult": 2.0, "weak": true},          # only out of the box
	{"id": "spring", "o": Vector3(0, 2.4, 0), "o2": Vector3(0, 3.1, 0), "r": 0.3, "mult": 1.0, "weak": false},
]
```

| 단계 | 보이는 것 | 들리는 것 | 박 |
| --- | --- | --- | --- |
| 기다림 | 뚜껑 닫힘, 손잡이 멈춤 | 째깍(아주 작게) | |
| 돌리기 2마디 | 손잡이가 박마다 1/3 바퀴, 상자가 들썩임, 금빛 `cone`이 나를 향함(점 5개가 음마다 하나씩 꺼짐) | 오르골 음 `toy_jack_tine`(MOTIF의 높이로) | 1·2마디 |
| 펑 | 뚜껑이 튀고 광대가 3.6 m로 솟음, 장갑이 지그재그로 뻗음 | `toy_jack_pop`, `toy_jack_boing`, `toy_jack_punch` | 3마디 첫 박 |
| 흔들림 3마디 | 광대가 용수철 위에서 흔들림, 장갑이 접힘 | 고깔의 방울 | |
| 들어가기 | 광대가 눌려 들어가고 뚜껑이 닫힘 | `toy_jack_shut` | 다음 첫 박 |
| 걸림 4마디 | 손잡이를 두 번 맞히면: 음이 하나 틀리고(반음 낮게) 손잡이가 덜컥 멈춤, 뚜껑이 들썩임 | `toy_jack_jam` | |

**부서짐.** 용수철이 "보잉" 하고 늘어지며 광대가 상자 밖으로 축 늘어져요. 뚜껑은 경첩 하나에 매달려 흔들리고, 상자 안의 오르골이 마지막으로 MOTIF를 한 번, 점점 느리게 연주하고 멈춰요.

### 6.5 배틀 팽이 `spintop`

**모습.** 지름 1.6 m, 높이 1.2 m. 강철 원판(`b8c2cc`, 금속 재질), 청록 투명 공격 고리(`26c6c0`), 위의 별 무늬 스티커, 뾰족한 심. 돌 때는 원판 위에 방사형 번짐 셰이더와 무지개 꼬리.

**규칙: 회전(S)이 방패예요.** S는 0~100이고, 시작은 100, 저절로 초당 1.2씩 줄어요. S가 35 이상이면 고리에 맞은 총알이 튕겨 나가요(×0.15, 튕긴 방향은 고리의 법선으로 반사: 무작위 없음). 위에서 쏘면(총알 방향의 y < −0.5) 스티커에 맞아 ×2.0. S가 35 아래로 떨어지면 비틀거리며(세차 운동) 어디를 맞아도 ×1.6이에요.

```gdscript
## SPEC — KsSpintop
const S_MAX := 100.0
const S_DECAY := 1.2                  # a second
const S_HIT := 0.06                   # S lost per point of damage taken
const S_WET := 8.0                    # more S lost to a water hit
const S_GUARD := 35.0                 # at or above: ring hits ricochet
const S_FUEL := 12.0                  # S a second gained while in the stadium's bowl
const DASH := 9.0                     # m/s
const DASH_HIT := 30.0                # and knockback 5
const CLASH := 10.0                   # S both tops lose when they meet; they bounce apart with sparks
const PARTS := [
	{"id": "ring", "o": Vector3(0, 0.6, 0), "r": 0.85, "mult": 1.0, "weak": false},      # x0.15 and a ricochet while S >= S_GUARD
	{"id": "sticker", "o": Vector3(0, 1.15, 0), "r": 0.4, "mult": 2.0, "weak": true},    # only from above (d.y < -0.5)
]
## the ricochet: a new Proj.bullet from the hit point along reflect(d, ring_normal), team "none", damage 0, a spark and toy_top_ting.
## It never hurts you: it is a sign, not a trap.
```

| 동작 | 예고 | 때림 | 피해 | 받아치기 |
| --- | --- | --- | --- | --- |
| 돌진 | 0.75마디 동안 윙 소리가 높아지고 심이 바닥에 금빛 `line`을 긁음 | 첫 박에 9 m/s로 곧게, 벽과 가구에 반사, 조금씩 휘어짐 | 30, 넉백 5 | 옆으로 비키기, 위에서 쏘기 |
| 부딪힘 | | 다른 팽이와 만나면 | 둘 다 S −10 | 팽이끼리 싸우게 유인하기 |
| 기름 넣기 | S < 35이고 경기장(−30, −34)에서 18 m 안 | 경기장 그릇 안에서 초당 S +12 | | 그릇 가장자리에 서서 막거나, 비틀거릴 때 쏘기 |

**부서짐.** 비틀거림이 커지다 옆으로 눕고, 눕는 동안 소리의 높이가 점점 올라가는 **오일러의 원반** 소리(`toy_top_euler`: 1.6초 동안 진동수가 18 Hz에서 90 Hz로 오르며 끊김이 촘촘해짐)를 내다 뚝 멈춰요. 강철이라 깨지지 않고, 청록 고리만 떨어져 굴러가요.

### 6.6 종이학 `origami`

**모습.** 날개 너비 2.4 m의 종이학. 접힌 면이 그대로 보이게 평평한 면들로(면마다 빛이 달라 접은 선이 읽혀요), 종이는 양면 재질. 무리마다 종이 색: 하늘 `9fd3f0`, 분홍 `f6b3c8`, 금박 `e7c35a`, 흰 바탕에 쪽빛 무늬. 날갯짓은 접힌 선을 경첩으로 하는 정점 애니메이션.

**처음 만남.** 창 A의 커튼 봉에 **천 마리 학 줄(센바즈루)**이 걸려 있어요: 장식 학 수백 마리(한 MultiMesh) 사이에 진짜 학 12마리가 섞여 있어요. 가까이 가면(16 m) 진짜 12마리가 줄에서 떨어져 나와 날아올라요. 나머지 두 무리는 TV 위와 책장 N 위에 앉아 있어요.

```gdscript
## SPEC — KsOrigami (a flock of 6 shares one boids update; one MultiMesh per flock for LOD1/LOD2)
const FLOCK := 6
const SEP := 2.0; const ALIGN := 0.6; const COHERE := 0.35; const SEEK := 0.9   # boids weights
const AVOID_AIRSHIP := 7.0            # the airship is a moving sphere r 7: steer out of it
const CRUISE := 7.5                   # m/s, in a V of 6 when they travel between FLIGHT nodes (3.7)
const DIVE := 22.0                    # m/s
const DIVE_HIT := 14.0
const STUCK_BARS := 2                 # a missed dive leaves its beak in the floor or the furniture: it flaps, stuck
const PARTS := [{"id": "body", "o": Vector3(0, 0.4, 0), "r": 0.9, "mult": 1.0, "weak": false}]
## fire: a flame hit (장난감 화염방사기) is x4 and lights it (ToyFoes.ignite); a burning crane lights any crane within 2.5 m
## water: a soaked crane cannot fly: it drops and hops on the ground at 1.5 m/s until dry (6 s)
```

| 동작 | 예고 | 때림 | 피해 | 받아치기 |
| --- | --- | --- | --- | --- |
| 폭포 급강하 | 셋이 날개를 접고(종이 바스락), 공중에 금빛 `line` 셋이 나를 향함 | 1·2·3박에 한 마리씩 | 14씩 | 옆으로 계속 움직이기; 빗나간 학은 2마디 동안 꽂혀 있어요 |
| 맴돌기 | | 무리가 내 머리 위 10 m를 돌며 다음 급강하를 고름 | | 그동안 쏘기(한 발이면 떨어짐) |

**부서짐.** 맞으면 접힌 종이가 **펼쳐지며** 네모난 색종이 한 장이 되어 낙엽처럼 팔랑팔랑 떨어져요(좌우로 흔들리며 돌다가 바닥에 눕기). 바닥의 종이는 30초 뒤에 흐려져요. 불에 탄 학은 가장자리부터 검게 말리며 재가 날려요.

### 6.7 호두까기 인형 `nutcracker`

**모습.** 키 3.4 m의 나무 병정. 왕실 파랑 외투(`2446a8`), 금단추와 견장(`d9b24c`), 빨간 바지(`b3262e`), 검은 장화, 빨간 깃털이 꽂힌 높은 검은 모자, 흰 양털 수염과 머리, 무섭게 찌푸린 눈썹. 네모난 턱이 등 뒤의 지렛대로 열리고 닫혀요. 나뭇결이 보이는 칠.

**분대.** 여섯이 한 분대: 북 치는 병사 1, 근위병 2(긴 칼), 총병 3(**줄 달린 코르크 총**). 셋째 분대는 벽난로 선반(19.2) 위에 한 줄로 서서 방 전체를 내려다봐요(겨울의 벽난로 선반 위 호두까기 인형 줄 그대로).

```gdscript
## SPEC — KsNutcracker
const ROLES := {"drum": {"hp": 150}, "guard": {"hp": 220}, "musket": {"hp": 130}}
const SQUAD := ["drum", "guard", "guard", "musket", "musket", "musket"]
const MARCH := 2.4                    # m/s; one stamp a bar on the downbeat, in step, along LIVING_EDGES' floor edges (3.7)
const VOLLEY_EVERY := 2               # bars: the drum rolls a whole bar, the muskets fire together on the next downbeat
const CORK := {"speed": 28.0, "range": 18.0, "dmg": 18.0}   # on a string: it flies out to 18 m and is yanked back (LivingShots.cork)
const PARRY_BEATS := [0, 1]           # a guard's sabre is up on beats 1 and 2: hits to its front half (+-60 deg) clang off (x0)
const LUNGE := {"reach": 3.0, "dmg": 35.0}    # within 5 m, on a downbeat, after a 0.75 bar cone
const CHOMP := {"reach": 2.0, "dmg": 50.0}    # within 2 m: the jaw gapes for 0.75 bar, then snaps
const PARTS := [
	{"id": "shako", "o": Vector3(0, 3.15, 0), "r": 0.45, "mult": 0.3, "weak": false},
	{"id": "head", "o": Vector3(0, 2.55, 0.05), "r": 0.42, "mult": 1.5, "weak": true},
	{"id": "lever", "o": Vector3(0, 2.4, -0.42), "r": 0.28, "mult": 2.5, "weak": true},    # the jaw's lever, on its back
	{"id": "body", "o": Vector3(0, 1.55, 0), "r": 0.6, "mult": 1.0, "weak": false},
	{"id": "legs", "o": Vector3(0, 0.6, 0), "r": 0.5, "mult": 0.8, "weak": false},
]
## the drummer: when it falls the squad loses the beat: volleys turn ragged (each musket fires on its own rng beat,
## LivingFoes.rng), they march out of step, and their aim spreads 1.6x. The drum rolls away when it falls.
```

| 동작 | 예고 | 때림 | 피해 | 받아치기 |
| --- | --- | --- | --- | --- |
| 일제 사격 | 북이 한 마디 내내 굴리고(`toy_nut_drum_roll`), 총구마다 금빛 `glint` | 다음 첫 박에 셋이 함께 | 18씩 | 북 치는 병사를 먼저 쓰러뜨리기; 코르크는 18 m에서 돌아가요 |
| 칼 막기 | 칼을 든 모습 자체가 예고 | 1·2박에 앞에서 오는 총알을 튕김(쨍) | | 셋째 박에 쏘기, 또는 뒤의 지렛대 |
| 찌르기 | 0.75마디 `cone` | 첫 박 | 35 | 5 m 밖으로 |
| 턱 물기 | 턱이 크게 벌어짐 0.75마디 | 첫 박에 딱 | 50 | 2 m 안에 머물지 않기 |

**부서짐.** 나뭇결을 따라 세로로 쪼개지고, 턱이 떨어져 나가고, 높은 모자가 굴러가요. 총병의 코르크는 줄에 매달린 채 흔들려요.

### 6.8 꼭두각시 곡예사 `marionette`

**모습.** 키 3.0 m의 나무 꼭두각시 곡예사(공 모양 관절이 보임), 연두·자주 줄무늬 옷(`9bd34a` / `6b3fa0`), 뾰족 모자, 칠한 웃음. 머리 위 7~9 m에 X자 나무 조종대(2.4 m)가 레일(3.7의 `RAILS`)을 따라 미끄러지고, **줄 다섯**(머리, 두 손, 두 발)이 조종대에서 내려와요.

**규칙: 줄을 끊어요.** 줄은 캡슐 부위(6.1.2)이고, 어떤 총알이든 한 번 맞으면 끊겨요(보이는 굵기 0.06 m, 맞는 굵기 0.12 m: 공정하게). 몸통(×0.6, 체력 170)을 쏴서 쓰러뜨릴 수도 있지만, 줄이 빨라요.

```gdscript
## SPEC — KsMarionette
const STRINGS := ["head", "hand_l", "hand_r", "foot_l", "foot_r"]   # each a capsule part from its bar point to its body point
const STRING_R := 0.12                # hit radius (drawn 0.06)
const HANG := [7.0, 9.0]              # string length range; the body swings as a pendulum under the moving bar
const PARTS_BODY := [{"id": "body", "o": Vector3(0, 1.6, 0), "r": 0.7, "mult": 0.6, "weak": false},
	{"id": "head", "o": Vector3(0, 2.6, 0), "r": 0.38, "mult": 0.6, "weak": false}]
const DROP := {"len": 4.0, "time": 0.2, "dmg": 40.0}   # the strings pay out 4 m at once: it drops on you (ring, 0.75 bar)
const WHIRL := {"r": 2.5, "dmg": 15.0}                  # arms out, spinning: a hit on each beat while you are in reach
const JUGGLE := {"range": 22.0, "dmg": 18.0, "balls": 3} # lobbed on beats 1-2-3 (LivingShots.ball: an arc, a bounce, a roll)
## what a cut string takes away: hand_l / hand_r: one ball fewer each (0 balls: no juggling);
## head: its lobs go wide (aim error x3); foot_l / foot_r: the drop strike wobbles (lands 1.5 m off per cut foot);
## all five: it falls (dead). Each cut: toy_mar_snap, the limb drops and dangles, the bar bobs up.
```

| 동작 | 예고 | 때림 | 피해 | 받아치기 |
| --- | --- | --- | --- | --- |
| 떨어지기 | 조종대가 떨리고 내 발밑에 `ring` 0.75마디 | 첫 박에 쿵 | 40 | 고리 밖으로; 떨어진 뒤 1마디는 줄이 느슨해 맞히기 쉬움 |
| 회전 | 팔을 벌리고 돌기 시작(0.75마디) | 박마다 | 15씩 | 2.5 m 밖 |
| 공 저글링 | 공 셋을 던져 올리기 시작 | 1·2·3박에 한 개씩 포물선 | 18씩 | 손 줄을 끊기 |

**부서짐.** 줄 다섯이 다 끊기면 몸이 바닥에 우르르 무너져요(나무가 딸깍딸깍). 조종대는 레일에 남아 흔들리다 멈춰요.

### 6.9 오르골 발레리나 `ballerina`

**모습.** 은빛 오르골 상자(`d9d4cc`, 폭 2.8 m, 안은 자주 벨벳), 열린 뚜껑 안쪽의 타원 거울. 상자 위의 발레리나(2.6 m)는 분홍 튀튀(`f3a6c0`, 겹겹의 망사), 두 팔을 머리 위로 둥글게(5번 자세), 발끝으로 용수철 기둥 위에서 돌아요. 상자 뒤의 놋쇠 태엽 열쇠가 천천히 돌아가요.

**규칙: 그녀는 음악이에요.** 음악의 오르골 층(`l_box`)은 **가장 가까운 발레리나와의 거리**로 커지고 작아져요(7.4). 소리로 그녀를 찾을 수 있어요. 마지막 발레리나가 쓰러지면 오르골 층은 **그 판이 끝날 때까지 다시 나오지 않아요**. 방의 음악에서 무언가가 영영 빠지는 순간이에요.

```gdscript
## SPEC — KsBallerina
const AURA_R := 14.0                  # foes in it: speed x1.25, the rest between their verbs x0.8 (telegraphs stay >= 0.75 bar)
const LID_SHUT := {"after": 60.0, "bars": 2}   # 60 damage within 1 s shuts the lid for 2 bars (x0.1), it opens on a downbeat
const KEY_HITS := 3                   # 3 hits on the key: she winds down for 4 bars (aura off, no glint, she takes x2), then winds up
const GLINT := {"range": 24.0, "cone": 40.0, "blind": 1.2}   # the mirror finds you; blinds only if you look within 40 deg of her
const PARTS := [
	{"id": "dancer", "o": Vector3(0, 3.4, 0), "r": 0.6, "mult": 1.0, "weak": false},
	{"id": "box", "o": Vector3(0, 0.9, 0), "r": 1.3, "mult": 0.5, "weak": false},
	{"id": "lid", "o": Vector3(0, 2.2, -1.0), "r": 1.1, "mult": 0.1, "weak": false},   # covers the dancer while shut
	{"id": "key", "o": Vector3(0, 1.0, -1.55), "r": 0.3, "mult": 3.0, "weak": true},
]
## blind: a white sheet over the screen at 0.7 that fades over 1.2 s; with 번쩍임 줄이기 (flashLess) a dark vignette at 0.6 instead.
## Never more than one glint a 2 bars per ballerina, and never two blinds within 3 s (the skill: at most 3 full-screen flashes a second).
```

| 동작 | 예고 | 때림 | 받아치기 |
| --- | --- | --- | --- |
| 거울 반짝임 | 뚜껑의 거울이 나를 향해 돌고 금빛 `glint`가 커짐(0.75마디), `toy_bal_shimmer` | 첫 박에 번쩍: 1.2초 눈부심 | 그녀를 보지 않기, 가려진 곳으로 |
| 북돋기(늘) | 바닥의 분홍 고리, 영향받는 적 주위를 도는 분홍 반짝이 | | 그녀를 먼저 |
| 뚜껑 닫기 | 1초에 60 넘게 맞으면 | 2마디 동안 ×0.1 | 뒤로 돌아가 태엽 열쇠 |

**부서짐.** 용수철 기둥이 툭 끊기며 발레리나가 벨벳 위로 쓰러져요. 오르골이 점점 느려지며(`toy_bal_rundown`: 원통이 느려져 음 사이가 길어져요. 빗살은 쇠라서 음 높이는 그대로예요) 마지막 음은 핀이 빗살에 걸린 채 반쯤만 튕기고 멈춰요.

### 6.10 비눗방울 개구리 `bubblefrog`

**모습.** 라임색 양철 태엽 개구리(`a6e22e`), 길이 2.2 m, 큰 눈, 등에 파란 비눗물 통(`3fa7e0`)과 고리 막대, 옆구리의 태엽 열쇠, 목의 울음주머니(부풀면 연노랑 반투명). 양철이라 이음매와 리벳이 보여요.

```gdscript
## SPEC — KsBubblefrog
const HOP := {"len": 3.0, "high": 1.5, "beat": 0}   # one hop a bar on the downbeat; two hops to climb up to 3 m
const FAN := {"n": 9, "dmg": 6.0, "speed": 6.0, "spread": 50.0}   # small bubbles on a downbeat, wobbling (LivingShots.bubble)
const SAC := {"swell_beats": 2, "r": 1.6, "speed": 5.0, "hp": 40.0}   # the throat swells on beats 2-3, the giant bubble on beat 1
const TRAP := {"rise": 2.0, "max": 2.5, "shots": 3}   # caught: you float up at 2 m/s for up to 2.5 s; 3 of your shots or one
                                                       # ruler swing pop it; you can look and shoot inside; you fall unhurt
const TANK_HP := 60.0                 # its tank bursts: no more bubbles, it only tongue-slaps (20, 1.5 m, a 0.75 bar cone)
const PARTS := [
	{"id": "body", "o": Vector3(0, 0.8, 0.2), "r": 0.9, "mult": 1.0, "weak": false},
	{"id": "sac", "o": Vector3(0, 0.6, 0.95), "r": 0.5, "mult": 2.5, "weak": true},    # only while it swells
	{"id": "tank", "o": Vector3(0, 1.45, -0.4), "r": 0.45, "mult": 1.8, "weak": false},
]
```

갇힌 동안의 화면: 방울의 무지개 막(얇은 막 셰이더: 시야 가장자리에 무지갯빛, 가운데는 맑음)이 나를 감싸고, 소리는 낮은음 통과로 먹먹해져요(`Snd`의 효과 버스, 2.5초). 갇힌 나를 다른 적이 노리기 좋아요: 그래서 3발이면 나와요.

```glsl
// SPEC — LivingFx.FILM: the bubbles' thin film (small bubbles, the giant one, and the trap seen from inside)
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float thick = 1.0;       // 0.6..1.4: the film's thickness, drifting in time
uniform float alpha_k = 0.55;
void fragment() {
	float f = 1.0 - abs(dot(NORMAL, VIEW));                 // bright at the rim, clear in the middle
	float ph = (f * 3.0 + thick + TIME * 0.15) * 6.2832;
	vec3 iri = 0.5 + 0.5 * cos(vec3(ph, ph + 2.094, ph + 4.188));   // thin-film colours
	ALBEDO = iri * pow(f, 2.2) * alpha_k + vec3(0.02);
}
```

**부서짐.** 뒤집혀 다리를 버둥거리고(태엽이 풀리는 소리), 통에서 비눗방울이 줄줄이 솟아 천장까지 올라가 터져요.

### 6.11 마트료시카 대모 `matryoshka` (중간 보스)

**모습.** 키 9 m의 거대한 마트료시카. 진홍(`c0242c`) 바탕에 금(`e0b040`) 무늬, 꽃무늬 스카프(초록 잎 `3e8a3a`), 꽃다발이 그려진 흰 앞치마, 발그레한 볼의 할머니 얼굴. 다섯 껍데기가 저마다 달라요.

| 껍데기 | 크기 | 체력 | 그림 | 싸우는 법 |
| --- | --- | --- | --- | --- |
| 1 | 9.0 m | 1,800 | 진홍, 꽃 스카프 | 뛰어 내려찍기와 구르기 |
| 2 | 7.0 m | 1,300 | 파랑 스카프, 해바라기 | 뛰기와 꽃 부메랑 |
| 3 | 5.4 m | 900 | 초록, 딸기 | 팽이처럼 돌며 총알 튕기기 |
| 4 | 4.0 m | 600 | 보라, 품에 고양이 | 넷으로 나뉘어 섞이기(야바위) |
| 5 | 1.2 m | 300 | 금빛 아기 | 도망치기 |

합 4,900. 체력 띠는 다섯 칸(9.5)이에요.

**잠과 깨어남.** 괘종시계 옆 (54, −46)에서 눈을 감고 잠들어 있어요(눈꺼풀이 그려진 판). 깨어나는 때: 적 50을 쓰러뜨렸을 때, 대모를 세 번 맞혔을 때, 12 m 안에 들어왔을 때, 또는 **일곱 시 종**(300초)이 울릴 때. 넷 가운데 먼저 오는 것이에요.

**등장(스킬의 "큰 등장": 먼저 고요, 소리로 지은 장면, 그리고 첫 마디의 주제).**

```gdscript
## SPEC — KsMatryoshka.wake(): the entrance, bar by bar (WaltzClock bars from the next downbeat)
const ENTRANCE := [
	{"bars": 2, "music": "tick_only",  "see": "every other layer ducks out; the clock's pendulum swings; dust falls from her"},
	{"bars": 2, "music": "l_chime",    "see": "the chime stinger; her painted eyelids slide up; her top half lifts 0.3 m and drops: clunk"},
	{"bars": 0, "music": "lb_* bar 1", "see": "the title card 마트료시카 대모 (Hud's title card), the boss set from its first bar, the boss bar"},
]
const ENTRANCE_RETRY := [{"bars": 1, "music": "tick_only"}, {"bars": 0, "music": "lb_* bar 1"}]   # after a retry in the same session
```

```gdscript
## SPEC — KsMatryoshka phases
const SHELLS := [1800.0, 1300.0, 900.0, 600.0, 300.0]
const SLAM := {"every": 2, "r": 9.0, "dmg": 30.0, "speed": 14.0}   # shell 1: a hop and a ring shock that runs out 0 -> 9 m (jump it)
const ROLL := {"lean_bars": 1, "speed": 7.0, "bars": 2, "dmg": 40.0}   # shell 1: she tips over and rolls at you, then rights herself
const FLOWERS := {"n": 3, "dmg": 20.0, "speed": 12.0, "curve": 0.6}   # shell 2: painted wooden flowers, boomerangs on beats 1-2-3
const SPIN := {"bars": 4, "rest": 2, "deflect": 0.1, "dizzy": 1.5}   # shell 3: spinning, shots glance off (x0.1, sparks);
                                                                     # then 2 bars dizzy and wobbling (x1.5)
const SHELL_GAME := {"dolls": 4, "shuffle_bars": 2, "fake_hp": 1.0}   # shell 4: four dolls, one real; they shuffle round a circle
	# the real one hums the boss box stem's lullaby from where it stands (3D) AND carries the cat in her arms (the fakes do not):
	# never sound alone. A fake hit cracks open empty and vanishes, and the rest shuffle again.
const FLEE := {"speed": 8.0, "hide": ["coffee", "console"]}   # shell 5: the gold baby runs and hides under furniture; no attacks
## a shell broken: it splits at the waist seam, the top half flies up and lands; both halves stay as cover (static colliders)
## for the rest of the stage, and the next shell steps out on the next downbeat. The music's boss set changes its layers (7.6).
## coin_push: a coin revive holds her still 0.5 s (game.gd's rule for bosses and mid-bosses: T.mid)
```

**부서짐.** 금빛 아기가 쓰러지면 금가루가 쏟아지고, 방 곳곳에 남은 껍데기들이 한꺼번에 빛나다 꽃잎 조각으로 흩어져요. 음악은 보스 세트에서 거실 세트로, 그녀가 깨기 전의 자리로 돌아가요.

### 6.12 배치

```gdscript
## SPEC — LivingFoes.populate(tf, put, SR): put(type, at, opts) as the other rooms; positions in metres, y = the surface
## LivingFoes.rng.seed = 7170 before anything is placed; SR (World.Rng from game.gd: 5150 + map * 101) only for crates
const PLACE := [
	# --- south: you land here. Tumblers first, alone, where failing costs little (the skill's "introduce, test, twist")
	["tumbler", Vector3(-6, 0, 51)], ["tumbler", Vector3(22, 0, 50)], ["tumbler", Vector3(30, 0, 44)], ["tumbler", Vector3(-24, 0, 56)],
	["jackbox", Vector3(-40, 0, 62)], ["jackbox", Vector3(20, 0, 64)],
	["bubblefrog", Vector3(-30, 0, 64)], ["bubblefrog", Vector3(-18, 0, 66)],
	["ballerina", Vector3(38, 19.2, 64)],            # on the piano's top
	# --- west: windows, armchair, the vent
	["tumbler", Vector3(-58, 0, 6)],
	["jackbox", Vector3(-46, 0, -20)],
	["bubblefrog", Vector3(-62, 0, 26)], ["bubblefrog", Vector3(-68, 15.0, 12)], ["bubblefrog", Vector3(-68, 15.0, 24)],   # on the window seat
	 ["bubblefrog", Vector3(-46, 0, 30)],
	["ballerina", Vector3(-56, 12.8, 56.6)],         # on the gramophone's cabinet, beside the turning record (clear of it)
	["marionette", "rod_b", 0.3], ["marionette", "rod_b", 0.8],
	["origami_flock", "garland", "9fd3f0"], ["origami_flock", "garland", "f6b3c8"],   # 12 alive among the garland's paper cranes
	# --- middle: the rug, the coffee table, the sofa
	["spintop", "stadium", 6],                       # six in the bowl
	["spintop", Vector3(-10, 0.25, -2)], ["spintop", Vector3(8, 0.25, -30)], ["spintop", Vector3(-20, 0.25, -6)], ["spintop", Vector3(16, 0.25, -4)],
	["spintop", Vector3(-12, 7, -18)], ["spintop", Vector3(0, 7, -16)],     # on the coffee table
	["tumbler", Vector3(-4, 0.25, 8)], ["tumbler", Vector3(20, 0.25, -24)], ["tumbler", Vector3(-26, 0.25, -14)],
	["bubblefrog", Vector3(-20, 7, 18)], ["bubblefrog", Vector3(10, 7, 32)], ["bubblefrog", Vector3(-22, 7, 32)],
	["ballerina", Vector3(-6, 7, -15)],              # on the coffee table, among the tea set
	["nutcracker_squad", "rug_mid"],
	["marionette", "chandelier", 0.0], ["marionette", "chandelier", 0.5],
	# --- north: the TV, the console, the basket
	["spintop", Vector3(-12, 8, -66)], ["spintop", Vector3(12, 8, -66)],     # on the console's top
	["jackbox", Vector3(-54, 7, -56)], ["jackbox", Vector3(-50, 0, -46)], ["jackbox", Vector3(-58, 0, -46)],   # in and by the toy basket
	["bubblefrog", Vector3(-48, 7, -58)], ["bubblefrog", Vector3(-59.5, 7, -52.5)],                               # on the basket's rim
	["ballerina", Vector3(0, 8, -65)],               # on the console, under the TV
	["nutcracker_squad", "console_floor"],
	["origami_flock", "tv", "e7c35a"],
	["marionette", "beam_w", 0.2], ["marionette", "beam_w", 0.7],
	# --- east: the clock, the shelves, the fireplace
	["tumbler", Vector3(44, 0, -30)], ["tumbler", Vector3(46, 0, 20)],
	["jackbox", Vector3(48, 0, -12)], ["jackbox", Vector3(50, 0, 30)],
	["bubblefrog", Vector3(40, 0, -4)],
	["ballerina", Vector3(67, 16.8, -40)],           # on shelf N's third board
	["nutcracker_squad", "mantel"],                  # a firing line at x 61.4 on the mantel (19.2), scale 0.85 (2.9 m):
	                                                 # the gondola passes 1.2 m from them; they salute it as it goes by
	["origami_flock", "shelf_n", "f4f1e8"],
	["marionette", "beam_e", 0.3], ["marionette", "beam_e", 0.8],
	["matryoshka", Vector3(54, 0, -46)],
]
## counts (test L-21 checks them): tumbler 10, jackbox 8, spintop 14, origami 24, nutcracker 18, marionette 8,
## ballerina 5, bubblefrog 12, matryoshka 1 = 100. No two foes within 2.4 m of each other at the start; none on a tack,
## inside a collider, on the airship's path, or within 18 m of the start (0, 58) except the first tumbler at 9.2 m
## (the first thing you meet: slow, loud, and its telegraph is its opening).
```

### 6.13 균형

```gdscript
## SPEC — the numbers the bots must land (tests/fight.gd "fight 20": 10 seeds 7020..7029)
const FIGHT_20 := {"min_kills": 3, "pieces": 100}
## A rough damage budget per kind, for the rifle (너프 블래스터, 42 a shot): shots to kill on the weak spot / the body
## tumbler 7 (base) / 36 (body) - the body is the wrong answer on purpose
## jackbox 3 (head) / 39 (closed box) - jam it or wait for the pop
## spintop 2 (sticker) / 21 (ring at S >= 35) / 2 (wobbling)
## origami 1
## nutcracker drum 3 / guard 4 (lever) / musket 3
## marionette 5 strings (5 shots) / 7 (body)
## ballerina 3 key hits + 4 (x2 for 4 bars) / 7 (dancer)
## bubblefrog 2 (sac while swelling) / 5 (body)
## matryoshka about 120 shots in all
```

세 가지 봇(능숙·보통·서투름)이 판을 돌 때, 능숙한 봇이 대모까지 이기고, 보통 봇은 일곱 시 전에 절반(대모를 깨우는 50)을, 서투른 봇도 적 20은 쓰러뜨려야 해요(11.3의 L-34~L-36). 맞지 않으면 숫자를 고치고 고친 까닭을 README에 적어요.

---

## 7. 음악 「괘종시계 왈츠」

거실의 음악은 거실의 시계예요. 벽난로 옆의 괘종시계가 한 마디에 한 번 흔들리고, 그 흔들림이 왈츠의 첫 박이 돼요. 적은 모두 그 박 위에서 공격하고(6.1.3), 예고는 박을 세며 꺼져요(6.1.4). 그래서 **음악을 들으면 싸움이 보여요.** 이 절의 숫자와 악보는 이 문서를 쓰는 동안 실제로 돌려서 소리 파일까지 만들어 본 것이에요(7.8).

### 7.1 곡

| 무엇 | 값 | 까닭 |
| --- | --- | --- |
| 제목 | 괘종시계 왈츠 | 방의 주인공은 시계이고, 시계가 일곱 시를 치면 이야기가 바뀌어요(7.6) |
| 조 | G장조(보스: G단조) | 해 질 녘의 따뜻함. 같은 으뜸음의 단조로 넘어가면 같은 방이 어두워진 것처럼 들려요 |
| 박자 | 3/4 | 왈츠: 쿵-짝-짝. 첫 박이 무겁고 둘째·셋째 박이 가벼워서 "언제 맞는지"가 몸에 들어와요 |
| 빠르기 | 180 BPM, 한 박 1/3초 | **한 마디가 꼭 1초**예요. 설계의 모든 숫자를 "마디"와 "초"로 똑같이 읽을 수 있어요(예고 0.75마디 = 0.75초) |
| 길이 | 32마디 = 32초, 끝이 처음으로 이어짐 | A 16마디(G장조) + B 16마디(E단조로 갔다가 돌아옴) |
| 분위기 | 오르골과 낡은 레코드, 장난감 악단 | 옛 거실의 축음기에서 흘러나오는 왈츠. 아름답지만 조금 섬뜩해요(장난감들이 그 박에 맞춰 움직이니까요) |
| 무엇을 위해 | 층이 상태에 따라 켜지고 꺼지는 적응형 음악 | 스테이지 5의 행진곡(`music.gd`)과 같은 방식: 여섯 층이 늘 함께 돌고 크기만 바뀜 |

모든 소리는 코드로 만들어요(R2: 밖에서 가져오지 않음). 스테이지 5의 행진곡을 만든 `tools/make_music.py`의 악기와 방 울림을 그대로 쓰고(`import make_music as mm`), 이 방에 필요한 악기만 새로 만들어요(7.3).

### 7.2 악보

```text
# the waltz (G major): bars 1-16 the A strain, 17-32 the B strain
bar   1            2            3            4            5            6            7            8            
chord G            G            C            Cmaj7        Am           D7           G            D7           
tune  D4 B4-       A4 G4 D4     E4 C5-       B4 A4 E4     A4 C5 E5     D5 C5 F#4    G4- B4       A4--         
line  D4           D4           E4           E4           E4           F#4          G4           F#4          

bar   9            10           11           12           13           14           15           16           
chord G            G            E7           Am           Cm           G/D          D7           G            
tune  D4 B4-       A4 G4 D4     E4 G#4 D5    C5- A4       G4 Eb5 C5    B4 D5 G5     F#5 E5 C5    B4 G4-       
line  D4           D4           D4           C4           Eb4          D4           C4           B3           

bar   17           18           19           20           21           22           23           24           
chord Em           Em           Am           B7           Em           C            Am7          B7           
tune  B4 E5-       D#5 E5 G5    C5 E5 A5     F#5- D#5     E5 B4 G4     C5 E5 G5     E5 C5 A4     B4- D#5      
line  B3           B3           C4           D#4          E4           E4           E4           D#4          

bar   25           26           27           28           29           30           31           32           
chord G            G            C            Cm           G/D          A7           D7           G            
tune  D5 B5-       A5 G5 D5     E5 C6-       C6 G5 Eb5    D5 G5 B5     A5 C#6 G5    F#5 A5 C6    G5 D5 B4     
line  D4           D4           E4           Eb4          D4           C#4          C4           B3           

# the matryoshka (G minor): the same tempo and length, so the two sets meet at any bar line
bar   1            2            3            4            5            6            7            8            
chord Gm           Gm           Cm           Cm           D7           D7           Gm           Gm           
tune  D5 G5 Bb5    A5 G5 F#5    G5 Eb5-      D5 C5 Bb4    A4 C5 F#5    Eb5- D5      D5 Bb4 G4    G4--         
line  D4           D4           Eb4          Eb4          F#4          F#4          G4           G4           

bar   9            10           11           12           13           14           15           16           
chord Eb           Eb           Cm           Cm           D            D7           Gm           Gm           
tune  Bb4 Eb5 G5   F5 Eb5 D5    C5 Eb5 G5    Ab5 G5 Eb5   D5 F#5 A5    C6- A5       Bb5 A5 G5    G5--         
line  G4           G4           G4           G4           F#4          F#4          G4           G4           

bar   17           18           19           20           21           22           23           24           
chord Cm           Cm           Gm           Gm           Eb           Cm           D7           D7           
tune  Eb5 G5-      C6 Bb5 G5    Bb5 D5-      G5 F#5 G5    Bb5 G5 Eb5   Eb5 C5 G4    F#4 A4 C5    Eb5- D5      
line  Eb4          Eb4          D4           D4           Eb4          Eb4          D4           C4           

bar   25           26           27           28           29           30           31           32           
chord Gm           Gm           Cm           Cm           Ab           D7           Gm           Gm           
tune  D5 G5 Bb5    D6- Bb5      C6 Bb5 G5    Eb6- C6      Ab5 C6 Eb6   D6 C6 F#5    G5 D5 Bb4    G4--         
line  Bb3          D4           Eb4          Eb4          Eb4          D4           D4           D4           
```

읽는 법: `tune`은 그 마디의 선율(한 박에 한 음, `-`는 한 박 더 끄는 것), `line`은 활로 켜는 대선율(마디에 한 음), `chord`는 화음이에요. 오르골과 첼레스타는 적힌 음보다 한 옥타브 위에서 연주해요.

화성의 뼈대:

- **A(1~16마디)**: G장조의 집. 3~4마디 C–Cmaj7(따뜻한 장7도), 5~6마디 Am–D7로 첫 반쪽을 닫아요. 11마디 E7→Am(부속 화음)으로 한 걸음 옆에 들렀다가, **13마디의 Cm**(G장조에서 빌려 온 단조의 iv)이 "해가 지는 화음"이에요. 이 화음이 나올 때마다 방이 한순간 어두워지는 느낌이 나요. 14마디 G/D–D7–G로 닫아요.
- **B(17~32마디)**: E단조(나란한조)로 내려가요. 20·24마디의 B7이 E단조를 붙잡고, 25마디에 G장조로 돌아와 선율이 한 옥타브 올라가요(5도 위에서 다시 시작하는 A의 메아리). 28마디에 다시 Cm, 30마디 A7(D7의 부속 화음)을 지나 32마디 G에서 처음으로 이어져요.
- **보스(G단조)**: 같은 빠르기, 같은 길이, 같은 마디 수예요. 그래서 두 세트는 **어느 마디선에서든** 서로 넘어갈 수 있어요(7.5). 9마디의 E♭(VI), 29마디의 A♭(나폴리풍의 ♭II)이 그녀의 무게예요.
- **자장가(LULLABY)**: 보스 세트의 오르골 층(`lb_box`)이 부르는 선율이에요. 대모의 넷째 껍데기(야바위)에서 진짜 인형이 이 노래를 흥얼거려요(7.6).

`check()`가 세 악보 모두를 검사해요. 마디마다 꼭 3박인지, 첫 박의 음이 그 마디 화음의 음이거나 반음·온음 한 걸음으로 화음의 음에 들어가는 꾸밈음(아포자투라)인지, 대선율이 늘 화음의 음인지. 악보를 고치면 `python3 tools/make_living_music.py --check`를 먼저 돌려요. 4마디를 처음에 C6로 썼다가 검사에 걸려서 Cmaj7로 고친 것처럼, 이 검사가 화성의 실수를 잡아요.

### 7.3 악기

| 층 | 악기 | 하는 일 | 방 울림(WET) | 만든 곳 |
| --- | --- | --- | --- | --- |
| `box` | 오르골(선율 한 옥타브 위) + 마디마다 근음 | 발레리나의 목소리. 가까울수록 커지고, 마지막 발레리나가 쓰러지면 영영 사라져요 | 0.34 | `mm.v_box` |
| `waltz` | 피치카토 베이스(쿵) + 토이 피아노 화음 셋(짝, 짝) | 왈츠의 몸. 베이스는 근음과 5도를 번갈아 | 0.14 | `mm.v_pizz`, `mm.v_toypiano` |
| `tick` | 괘종시계의 째깍(홀수 마디)·똑딱(짝수 마디) + 레코드판 먼지 | 시계 그 자체. 숨어 있을 때 가장 크게 들려요 | 0.30 | 새 `tick`, `crackle` |
| `melody` | 첼레스타(선율 한 옥타브 위), B에 리코더, B의 첫 박에 글로켄슈필 | 곡의 노래 | 0.22 | 새 `v_celesta`, `mm.v_recorder`, `mm.v_glock` |
| `strings` | 활로 켜는 현의 대선율(마디에 한 음), B에 근음, 단조 세트에 리드 오르간 화음 | 감정의 바닥. 숨을 때 올라와요 | 0.26 | 새 `v_bow`, `v_reed` |
| `war` | 토이 트럼펫(첫 박, 선율 아래 화음음), 브러시 스네어(2·3박), 8마디마다 심벌과 팀파니, 프레이즈 끝의 팀파니 롤, 단조 세트는 첫 박마다 팀파니 | 싸움 | 0.12 | `mm.v_trumpet`, `mm.v_cymbal`, 새 `v_brush`, `v_timp` |

새 악기의 소리(코드는 7.7):

- `v_celesta`: 나무 상자 위의 강철판을 치는 소리. 기음과 2배·3.98배·6.9배 부분음이 각자 다른 빠르기로 사라져요. 글로켄슈필보다 부드러워요.
- `v_bow`: 작은 현악합주. 톱니파에 가까운 15개 부분음, 0.35초에 걸쳐 들어오는 5.3 Hz 비브라토, 느린 활(0.14초에 올라옴), 송진 소리(2.5~7 kHz 잡음 조금).
- `v_reed`: 리드 오르간. 1.0012배 어긋난 두 리드가 천천히 맥놀이해요.
- `v_brush`: 브러시가 스네어 위를 쓸고 가볍게 치는 소리.
- `v_timp`: 장난감 팀파니. 치는 순간 음이 조금 높았다가 자리를 잡아요(30 ms).
- `v_chime`: 괘종시계의 차임 막대. 양 끝이 자유로운 막대의 부분음(1, 2.756, 5.404, 8.933배)이 길게 울려요.
- `tick`: 진자의 탈진기. 째깍(2.7 kHz)과 똑딱(1.6 kHz)이 다르고, 시계 상자의 나무가 대답해요.
- `crackle`: 레코드판의 먼지. 1초에 22번쯤 작은 딸깍과 부드러운 쉬익.

방의 울림은 `mm.room_ir(0.75, 2300)`이에요. 아이 방(행진곡)보다 크고 부드러운 방이에요(러그, 커튼, 소파가 높은 소리를 먹어요).

### 7.4 층과 상태

음악은 늘 여섯 층이 함께 돌고, 상태가 각 층의 크기를 정해요. 크기는 `EASE`(0.7초에 63%)로 따라가요. 행진곡과 같아요.

```gdscript
## SPEC — music.gd: L_MIX and LB_MIX are make_living_music.py's, number for number (test M-03 reads the tool and compares)
const L_MIX := {   # the waltz: each state's level for each layer (a layer not named: 0)
	"spawn":   {"box": 0.8, "waltz": 0.35, "tick": 0.9, "strings": 0.3},                   # the first 5 s: the music box says hello
	"explore": {"waltz": 0.75, "tick": 0.7, "melody": 0.9, "strings": 0.45},              # walking about: the tune
	"hide":    {"waltz": 0.5, "tick": 1.0, "strings": 0.8},                               # under cover: the clock and the strings, low-passed
	"battle":  {"waltz": 1.0, "tick": 0.5, "melody": 1.0, "strings": 0.85, "war": 1.0},   # a fight: the whole band
}
const LB_MIX := [   # the matryoshka's set, by her shell (index 0 = shell 1)
	{"waltz": 1.0, "tick": 0.5, "melody": 1.0, "strings": 0.85, "war": 1.0},    # 1: the whole theme from its first bar
	{"waltz": 1.0, "tick": 0.5, "melody": 1.0, "strings": 1.0, "war": 0.6},     # 2: her flowers: the strings up, the drums back
	{"waltz": 0.8, "tick": 1.0, "melody": 0.6, "strings": 0.9, "war": 1.0},     # 3: she spins: the clock and the drums
	{"box": 1.0, "waltz": 0.35, "tick": 1.0, "strings": 0.5},                   # 4: the shell game: the lullaby (3D, from the real doll)
	{"waltz": 0.6, "tick": 1.0, "melody": 0.5},                                 # 5: the gold baby runs: light and quick
]
```

| 상태 | 언제 | box | waltz | tick | melody | strings | war | 그 밖 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `spawn` | 시작(시작 소리 뒤) 5초, 싸움이 없을 때 | 0.8 | 0.35 | 0.9 | 0 | 0.3 | 0 | |
| `explore` | 평소 | 0 | 0.75 | 0.7 | 0.9 | 0.45 | 0 | |
| `hide` | `ToyLiving.under_cover(pos)`이고 싸움이 아닐 때 | 0 | 0.5 | 1.0 | 0 | 0.8 | 0 | 음악 버스에 900 Hz 저역 통과(행진곡의 침대 밑과 같음) |
| `battle` | 행진곡과 같은 열기(heat) 계산: 내 사격, 내가 맞음, 20 m 안의 깨어 있는 적 | 0 | 1.0 | 0.5 | 1.0 | 0.85 | 1.0 | `HEAT_ON` 0.6에 켜지고 `HEAT_OFF` 0.3 아래로 꺼짐 |

**발레리나의 오르골(6.9).** 발레리나가 하나라도 살아 있으면 `box`의 목표 크기는 상태의 값과 거리의 값 가운데 큰 것이에요.

```gdscript
## SPEC — the box layer's target, each frame (d: the nearest living ballerina, from ctx.box_d)
var near := clampf((L_BOX_FAR - d) / (L_BOX_FAR - L_BOX_NEAR), 0.0, 1.0)   # 1 within 6 m, 0 beyond 30 m, straight between
var want_box := 0.0 if l_box_gone else maxf(float(L_MIX[l_state].get("box", 0.0)), near)
## l_box_gone: true from the frame no ballerina is alive (ctx.box_n == 0 after it was ever > 0) to the end of the stage:
## the box never comes back, not in "spawn" either, not after a coin's continue. A new stage (or a retry) resets it.
```

`make_living_music.py`는 음량을 정할 때 **상태마다 box를 가득(1.0) 더한 섞음** 가운데 가장 큰 꼭대기를 0.89에 맞춰요. 그래서 발레리나 옆에서 싸워도(battle + box 1.0) 소리가 찢어지지 않아요(7.8에서 잰 꼭대기 0.890).

### 7.5 music.gd에 잇기

`music.gd`(오토로드 `Music`)에 거실 세트를 더해요. 행진곡(`_n`, `_o`), 6부의 전투 음악(`_r`), 스테이지 1의 노래(`_y_song`)는 한 글자도 바꾸지 않아요. 시험 `run.tscn -- --only=...`의 음악 검사가 지금처럼 모두 통과해야 해요.

**두 시계.** 이 스테이지에는 시계가 둘이에요.

- `Music.l_time`: 들리는 세트가 고리의 몇 초에 있는지(0~32). 오디오 시계로 흘러요. **박의 자리(위상)는 이것만 믿어요.** 32에서 0으로 돌고, 세트가 바뀌거나 바늘이 튈 때 마디 단위로 뛰어요(박의 자리는 그대로).
- `WaltzClock.game_t`: 이 스테이지의 놀이 시간. 프레임 시간으로 흘러요. **길이(언제 칠지)는 이것으로 재요.**

그래서 공격을 예약할 때는 `WaltzClock.strike_at(k)`(= `game_t + until_beat(k)`)를 저장하고 `game_t`와 비교해요. `now()`에 무엇을 더해서 저장하면 안 돼요(32초마다 돌고 뛰니까요). 보통은 두 시계가 함께 흘러서 공격이 음악의 박에 떨어져요. 프레임이 크게 끊기면 그때 날아가던 공격 하나만 박에서 조금 어긋나고, 다음 예약부터는 다시 박 위예요.

```gdscript
## SPEC — music.gd: stage 5-4's waltz (what = "living"). Its own players; nothing of the march's, the realm's or the yard's changes
const L_LAYERS := ["box", "waltz", "tick", "melody", "strings", "war"]
const L_BAR := 1.0; const L_BEAT := 1.0 / 3.0; const L_LOOP := 32.0   # = WaltzClock.BAR, BEAT, LOOP (test M-01 compares)
const L_GAIN := 0.28         # the waltz under the toys' sounds (the march's GAIN is 0.25; the waltz's stems are a little quieter)
const L_LOBBY := 1.6         # the briefing's music box alone (l_lobby)
const L_LEADIN := 3.0        # three bars before bar 1: the needle lands, tick, tock (l_leadin)
const L_BOX_NEAR := 6.0; const L_BOX_FAR := 30.0
const L_HOLD := 0.15         # paused: the set fades out over this and is held where it is; the music box alone plays, low
const L_SLOW := 1.8; const L_SLOW_TO := 0.25   # cleared: the record slows to a quarter speed over 1.8 s, then l_end
var l_on := false            # the living set is the stage's music (WaltzClock.now() reads l_time while this is true)
var l_time := 0.0            # seconds into the heard set's loop (0..32); only its phase is to be trusted (see above)
var l_set := "l"             # the set heard: "l" (the waltz) or "lb" (the matryoshka's)
var l_state := "spawn"; var l_level := {}; var l_box_gone := false; var l_shell := 0   # 0: no boss set; 1..5: her shell
var _l := {"l": {}, "lb": {}}            # set -> layer -> AudioStreamPlayer (bus "Music"; 12 in all, made in _ready)
var _l_lead: AudioStreamPlayer          # l_leadin
var _l_one: Array[AudioStreamPlayer] = []   # 4 for the chime, the strikes and the end (a strike rings 4 s: four can overlap)
var _l_hum: AudioStreamPlayer3D         # shell 4: lb_box from the real doll (bus "Music"; unit_size 8, max_distance 60)
var _l_cue := {}                         # a change of set on its way: {"to": "lb", "t": where it will be, "left": music-seconds to the bar line}
var _l_steps: Array = []                 # bar-line steps to come (the entrance, seven o'clock): [{"left": music-seconds, "do": String}]
var _l_woke := 0.0                       # the waltz's bar when she woke (it comes back there when she falls)
var _l_held := false; var _l_slow := -1.0; var _l_since := 0.0; var _l_skips := 0; var _l_skip_in := -1.0
var w_boss := 0.0                        # how much of the boss set is heard (0 the waltz, 1 hers): 0.06 s across at the bar line
var _l_box_seen := false; var _l_boss := ""; var _l_seven := false; var _l_rr := 0   # (_l_rr: the next of _l_one, in turn)
```

`_ready()`에서 열두 층(`l_box`…`lb_war`)을 `_player("l_" + k, true)`처럼 만들고, 웹을 위해 `Snd.music_loops()`와 `Snd.music_together()`의 목록에 더해요(지금 `_n`·`_o`를 더하는 그 자리). `_l_lead`는 `_player("l_leadin", false)`, `_l_one` 넷은 `_shot`처럼 스트림 없이 만들어요.

**들어가는 문.** `update()`의 `want` 분기에 한 줄을 더해요: `elif want == "living" and what != "living": _start_living()`. 그리고 `if what == "living": _living(dt, env_dt, ctx)`. 브리핑의 오르골은 지금의 `_lobby` 플레이어를 그대로 쓰되 스트림만 `l_lobby`로 바꿔요(`ctx.lobby`가 있으면 그 이름, 없으면 지금의 `lobby`).

```gdscript
## SPEC — music.gd
func _start_living() -> void:   # (as _start_match: the lead-in, and the waltz's six layers silent from three bars before bar 1)
	_stop_living(); _say("living")
	what = "living"; l_on = true; l_set = "l"; l_state = "spawn"; l_shell = 0; l_box_gone = false
	_l_cue = {}; _l_steps = []; _l_held = false; _l_slow = -1.0; _l_since = -L_LEADIN; _l_skips = 0; _l_skip_in = -1.0
	w_boss = 0.0; _l_box_seen = false; _l_boss = ""; _l_seven = false
	heat = 0.0; battle = false; _shots = -1; _hp = -1.0
	for k in L_LAYERS: l_level[k] = 0.0; _vol(_l.l[k], 0.0); _l.l[k].pitch_scale = 1.0
	_vol(_l_lead, 0.0); _l_lead.play()
	l_time = L_LOOP - L_LEADIN
	for k in L_LAYERS: _l.l[k].play(l_time)   # (all in the one frame: they go round together, and with the lead-in)
	l_time -= lead                            # (the web: they begin that much later)

## the next bar line at least `ahead` away, in music-seconds from now (the heard set's bars)
func _l_next_bar(ahead := 0.05) -> float:
	var b := floorf(l_time / L_BAR + 0.0001) + 1.0
	while b * L_BAR - l_time < ahead + lead: b += 1.0
	return b * L_BAR - l_time

## the other set (or this one, after a while silent) from `bar` (0-based), heard from the next bar line: started silent now where
## it will be there, as _prepare() starts the overtime's set
func _l_cue_set(to: String, bar: float) -> void:
	var into := _l_next_bar()
	var from := fposmod(bar * L_BAR - into + lead, L_LOOP)   # (the web: it begins `lead` later, so from that much further on)
	for k in L_LAYERS: _vol(_l[to][k], 0.0); _l[to][k].pitch_scale = 1.0; _l[to][k].play(from)
	_l_cue = {"to": to, "t": bar * L_BAR, "left": into}; _say("cue %s bar %d" % [to, int(bar) + 1])
```

```gdscript
## SPEC — music.gd: a frame of the living set. ctx (main.gd's living_for(), below): hold, clear, near, shots, hp, cover, box_d,
## box_n, boss ("" sleeping, "wake", "1".."5", "dead"), wake_in, retry, seven, skip (her shells broken so far), doll
func _living(adt: float, dt: float, ctx: Dictionary) -> void:
	_l_hold_step(bool(ctx.get("hold", false)), dt)   # (paused, or the continue screen: held where it is; the box alone, low)
	if _l_held: return
	if bool(ctx.get("clear", false)): _l_finish(dt); return
	l_time = fposmod(l_time + adt, L_LOOP); _l_since += adt
	# the matryoshka (6.11, 7.6): her entrance once (the stage picks its downbeat: wake_in), her shells, her fall
	var boss := str(ctx.get("boss", ""))
	if boss == "wake" and _l_boss == "": _l_entrance(float(ctx.get("wake_in", 0.0)), bool(ctx.get("retry", false)))
	elif boss.is_valid_int() and l_set == "lb": l_shell = int(boss)
	elif boss == "dead" and _l_boss != "dead": _l_steps = [{"left": _l_next_bar(0.25), "do": "tick_only"}, {"left": _l_next_bar(0.25) + 0.5, "do": "cue_back"}]
	if boss != "wake" or _l_boss == "": _l_boss = boss
	# seven o'clock (4.8), once: what it does depends on her (7.6's table)
	if bool(ctx.get("seven", false)) and not _l_seven: _l_seven = true; _l_seven_o_clock()
	# the bar-line steps and the change of set
	for st in _l_steps: st.left -= adt   # ("in" is a keyword: the key is "left")
	while not _l_steps.is_empty() and _l_steps[0].left <= 0.5 * adt: _l_do(_l_steps.pop_front().do)
	if not _l_cue.is_empty():
		_l_cue.left -= adt
		if _l_cue.left <= 0.5 * adt: _l_switch()
	w_boss = move_toward(w_boss, 1.0 if l_set == "lb" else 0.0, dt / XFADE)
	if (w_boss <= 0.0 or w_boss >= 1.0) and _l_cue.is_empty(): _l_quiet_other()   # (the set not heard stops: six streams fewer)
	# a shell broken: the record skips a bar on the next beat (the boss set only)
	var sk := int(ctx.get("skip", 0))
	if sk > _l_skips and l_set == "lb": _l_skips = sk; _l_skip_in = WaltzClock.until_beat_from(l_time, -1, 0.05)
	if _l_skip_in >= 0.0:
		_l_skip_in -= adt
		if _l_skip_in <= 0.5 * adt: _l_skip_in = -1.0; _l_skip()
	# the state (the march's heat, reckoned as _march() does) and the layers' levels
	var shots: int = ctx.get("shots", 0); var hp: float = ctx.get("hp", 0.0)
	if _shots >= 0 and shots > _shots and shots - _shots < 60: heat += 0.06 * (shots - _shots)
	if _hp >= 0.0 and hp < _hp - 0.5: heat += 0.3
	_shots = shots; _hp = hp
	heat = minf(1.5, maxf(heat, 0.25 * float(ctx.get("near", 0)))) * exp(-dt / HEAT_T)
	battle = heat >= HEAT_ON or (battle and heat > HEAT_OFF)
	var ns := "explore"
	if _l_since < SPAWN_T and not battle: ns = "spawn"
	elif battle: ns = "battle"
	elif bool(ctx.get("cover", false)): ns = "hide"
	if ns != l_state: _say("living " + ns); l_state = ns
	var bn := int(ctx.get("box_n", 0))
	if bn > 0: _l_box_seen = true
	elif _l_box_seen: l_box_gone = true          # (the last ballerina down: the box is gone for good, 6.9)
	var want := _l_want(float(ctx.get("box_d", INF)))   # layer -> target: L_MIX or LB_MIX, the box rule, a step's "tick only"
	var k := 1.0 - exp(-dt / EASE)
	for l in L_LAYERS: l_level[l] += (float(want.get(l, 0.0)) - l_level[l]) * k
	lp = exp(lerpf(log(lp), log(LP_BED if l_state == "hide" else LP_OPEN), 1.0 - exp(-dt / 0.25)))
	var m := L_GAIN * volume * Snd.volume
	for l in L_LAYERS:
		_vol(_l.l[l], l_level[l] * m * (1.0 - w_boss)); _vol(_l.lb[l], l_level[l] * m * w_boss)
	_l_hum_step(ctx, m)
```

나머지 함수의 약속(몸은 위의 방식대로 써요):

| 함수 | 하는 일 |
| --- | --- |
| `_l_switch()` | 마디선에서: 왈츠에서 보스로 넘어가면 `_l_woke = floorf(l_time)`(그때의 왈츠 마디)을 적고 `l_shell = 1`. 그다음 `l_set = _l_cue.to`, `l_time = _l_cue.t`, `_l_cue = {}`, 층 크기는 새 세트의 목표로 곧장(스킬: "주제가 첫 마디부터"). 두 세트 사이는 `w_boss`가 0.06초에 건너요 |
| `_l_quiet_other()` | 들리지 않는 세트의 플레이어를 `stop()`(행진곡의 `_quiet_other`처럼). 다음 `cue`가 다시 틀어요 |
| `_l_entrance(wake_in, retry)` | `B0 = wake_in`(무대가 고른 첫 박까지의 초). 처음: `[B0 tick_only, B0+2 chime, B0+3.5 cue_boss]`; 다시 하기: `[B0 tick_only, B0+0.5 cue_boss]`. `cue_boss`는 다음 마디선(B0+4, 다시 하기는 B0+1)에 보스 세트의 1마디를 맞춰요 |
| `_l_seven_o_clock()` | 7.6의 표대로 단계를 걸어요. 등장이 이미 걸려 있으면(대모가 그때 깸) 아무것도 더하지 않아요 |
| `_l_want(box_d)` | `l_set == "l"`이면 `L_MIX[l_state]`에 7.4의 box 규칙, `"lb"`이면 `LB_MIX[l_shell - 1]`(넷째 껍데기의 box는 0: 3D가 대신 부름). 단계가 "tick only"를 걸어 두었으면 tick만 1.0, 나머지 0 |
| `_l_do(what)` | 마디선 단계: `"tick_only"`, `"tick_off"`(tick only 풀기), `"chime"`(`l_chime`을 `_l_one[_l_rr]`로, `_l_rr`은 차례로 돎), `"strike"`(`l_strike`), `"cue_boss"`(`_l_cue_set("lb", 0)`), `"cue_back"`(`_l_cue_set("l", _l_woke)`, 그리고 `tick_off`), `"duck_boss"`/`"unduck_boss"`(보스 세트 ×0.6). 한 번만 소리 내는 것(`_l_one`)의 크기는 `L_GAIN × volume × Snd.volume`이고 멈춤 때 함께 잡혀요 |
| `_l_skip()` | 바늘 튐: 보스 세트 여섯 층을 한 프레임에 `play(fposmod(l_time + L_BAR + lead, L_LOOP))`, `l_time += L_BAR`, `LivingFx.sfx("toy_lv_skip", 0.9)`. 박의 자리는 그대로예요(1마디 = 3박) |
| `_l_hum_step(ctx, m)` | 넷째 껍데기: `ctx.doll`이 있으면 `_l_hum`을 그 인형 노드의 아이로 옮기고(처음 한 번 `play(fposmod(l_time + lead, L_LOOP))`), 크기 `LB_MIX[3].box * m`. 껍데기가 바뀌면 멈춤 |
| `_l_hold_step(on, dt)` | 멈춤과 이어하기 화면: 0.15초에 걸쳐 0으로 낮춘 뒤 열두 층과 `_l_one`, `_l_hum`의 `stream_paused = true`(한 프레임에 모두). 그동안 `_lobby`(`l_lobby`)가 `L_LOBBY × 0.4`로 흘러요: `update()`의 오르골 줄을 `var lob := what == "lobby" or (what == "living" and _l_held)`로 바꿔요. 풀리면 `_lobby`는 0.3초에 사라지고 모두 한 프레임에 `stream_paused = false`, 0.15초에 제 크기로. 잡혀 있는 동안 `l_time`은 흐르지 않아요(놀이 시간도 멈춰 있으니 두 시계가 함께 멈춰요) |
| `_l_finish(dt)` | 이겼을 때: 들리는 세트의 `pitch_scale`을 1.8초에 걸쳐 1 → 0.25로(턴테이블의 모터가 꺼진 것처럼 곧게), 마지막 0.3초는 소리도 줄여요. 그다음 모두 멈추고 `l_end`를 한 번. `l_on = false` |
| `_stop_living()` | 열두 층, `_l_lead`, `_l_one`, `_l_hum`을 멈추고 `l_on = false`. `want`가 다른 것이 되면 부름 |
| `status()` | 지금의 사전에 `"l_on"`, `"l_time"`, `"l_set"`, `"l_state"`, `"l_level"`, `"l_shell"`, `"l_box_gone"`, `"l_held"`, `"l_cue"`, `"l_steps"`를 더함(시험이 읽음) |

`WaltzClock`의 `until_beat_from(t, k, at_least)`(k가 -1이면 아무 박이나)와 `strike_at()`은 6.1.3에 있어요. music.gd도 같은 함수로 박을 세요.

**웹.** 웹에서는 층이 브라우저의 소리로 돌아요(`Snd.music_loops`, `music_together`). `stream_paused`로 잡았다 풀어도 열두 층이 함께인지(5 ms 안) `node godot/tests/web_sound.js`에 새 경우를 더해 확인해요. 함께가 아니면 **웹에서만** 행진곡처럼 ×0.4로 낮춰 계속 돌리고(잡지 않음), README에 적어요. 그때는 멈췄다 돌아온 뒤 날아가던 공격 하나가 박에서 어긋날 수 있어요.

**main.gd.** `music_ctx()`가 `yard_for()`보다 먼저 `living_for()`를 물어요.

```gdscript
## SPEC — main.gd (next to yard_for): stage 5-4's music. null: not stage 5-4's to say
static func living_for(st: String, sel: int, stage: int, ended: bool, won: bool, l: Dictionary):
	if st == "brief": return {"what": "lobby", "lobby": "l_lobby", "warm": "living"} if sel == Store.ST_TOY_LIVING else null
	if stage != Store.ST_TOY_LIVING: return null
	if st == "gameover": return {"what": "lobby", "lobby": "l_lobby", "strike": won and not bool(l.get("seven", false))}
	if not (st == "playing" or st == "paused" or st == "down" or st == "cutscene" or st == "cont"): return {}
	var c := {"what": "living", "hold": st == "paused" or st == "cont", "clear": ended}
	c.merge(l)   # ToyLiving.music(): built by the stage once a frame (below)
	return c
## ToyLiving.music() -> {"near": int (awake living foes within 20 m), "shots": guns.shots, "hp": player.hp, "cover": under_cover(pos),
##   "box_d": float (the nearest living ballerina, INF if none), "box_n": int (ballerinas alive), "boss": String,
##   "wake_in": float (seconds to the downbeat her entrance starts on: KsMatryoshka.wake() picks it once with
##   WaltzClock.until_beat(0, 0.25 * BAR) and counts it down, so the music and her eyelids keep the one bar), "retry": bool,
##   "seven": bool (the clock has struck seven), "skip": int (her shells broken so far), "doll": Node3D or null}
```

`"warm": "living"`이면 브리핑 동안 웹에서 열두 층과 `l_leadin`, `l_chime`, `l_strike`, `l_end`를 미리 준비해요(`_warm`, 지금의 `"yard"`처럼). 결과 화면에서 `"strike"`가 참이면(일곱 시 전에 이김) `l_chime`과 일곱 번의 `l_strike`를 한 마디(1초)씩 친 뒤 오르골이 들어와요(4.8: "그래도 시계는 결과 화면에서 친다").

### 7.6 보스, 일곱 시, 끝

**대모가 깨어날 때(6.11의 `ENTRANCE`).** 다음 첫 박을 B0이라 하면:

| 마디 | 음악 | 화면 |
| --- | --- | --- |
| B0 ~ B0+2 | `tick_only`: 시계 소리만 남고 나머지 층이 0.1초에 빠져요 | 진자가 흔들리고 그녀에게서 먼지가 떨어져요 |
| B0+2 ~ B0+4 | `l_chime`: 차임 막대 넷(G B A, D) | 그려진 눈꺼풀이 올라가고 윗도리가 0.3 m 들렸다 떨어져요(`toy_mat_clunk`) |
| B0+4 | 보스 세트의 **1마디부터**(B0+3.5에 `cue_boss`를 걸어 마디선에 맞춤) | 제목 카드 "마트료시카 대모", 보스 띠 |

B0는 무대가 골라요(`KsMatryoshka.wake()`가 `WaltzClock.until_beat(0, 0.25)`로 한 번 정하고 `wake_in`으로 세어 줌). 음악과 그녀의 눈꺼풀이 같은 마디를 세요.

같은 세션에서 다시 하면(`retry`) B0 한 마디 `tick_only` 뒤에 곧장 보스 세트예요(스킬: "다시 하면 주제가 곧장").

**껍데기가 깨질 때.** 다음 박에 바늘이 튀어요(`toy_lv_skip`과 함께 보스 세트가 꼭 한 마디 앞으로). 그 순간 `l_shell`이 바뀌고 층의 크기가 `LB_MIX`의 다음 줄로 가요. 무엇이 바뀌었는지 귀로 알 수 있어요.

**넷째 껍데기(야바위).** 인형 넷이 섞여요. 진짜 인형만 고양이를 안고 있고, 진짜 인형에게서 자장가(`lb_box`)가 **3D로** 들려요(`_l_hum`). 2D의 `lb_box`는 0이에요. 섞이는 동안 소리가 진짜 인형을 따라 움직여요. 소리만으로 가르는 것은 아니에요(고양이가 늘 함께: 소리를 못 듣는 사람도 풀 수 있어요).

**쓰러질 때.** 금빛 아기가 쓰러지면 한 마디 `tick_only` 뒤에 왈츠가 **그녀가 깨기 전의 마디**(`_l_woke`)에서 다시 시작해요(`cue_back`). 그 뒤로 거실은 다시 상태대로 움직여요(이제 적이 거의 없으니 보통 `explore`).

**일곱 시(4.8의 `SEVEN_AT` 300초).** 그때 무엇이 들리는지에 따라 셋으로 나뉘어요.

| 그때 | 음악 |
| --- | --- |
| 대모가 자고 있음 | 그녀가 깨어나요. 위의 등장이 곧 일곱 시의 종이에요(차임 뒤의 일곱 번은 치지 않고 그녀의 세트로 들어가요) |
| 대모와 싸우는 중 | 다음 첫 박부터 일곱 마디 동안 `l_strike`를 한 마디에 한 번, 보스 세트는 그동안 ×0.6(`duck_boss` … `unduck_boss`) |
| 대모가 이미 쓰러짐 | 한 마디 `tick_only`, 두 마디 `l_chime`, 일곱 마디 동안 `l_strike`(tick만 남음), 그다음 왈츠의 층이 8마디 단락의 첫 마디(1·9·17·25마디)에 돌아와요 |

**이겼을 때.** 마지막 적이 쓰러지면 레코드가 느려져요(1.8초에 0.25배). 그다음 바늘이 들리고(`l_end`) 오르골이 마지막 두 마디를 90 BPM으로 불러요. 결과 화면은 위의 `living_for()`대로예요.

**졌을 때.** 결과 화면에서 `l_lobby`(오르골 혼자)가 흘러요. 다른 장난감 스테이지가 `lobby`를 트는 것과 같아요.

### 7.7 만드는 도구 `tools/make_living_music.py`(전문)

이 파일을 그대로 `tools/`에 넣어요. `make_music.py`가 같은 폴더에 있어야 해요. 이 문서를 쓰는 동안 이 컨테이너에서 돌려 7.8의 결과를 얻었어요.

```python
#!/usr/bin/env python3
"""스테이지 5-4(장난감 거실)의 배경 음악 「괘종시계 왈츠」를 만듭니다. 필요한 것: python3, numpy, ffmpeg(libvorbis).

G장조 3/4, 180 BPM(한 마디 = 1초), 32마디(A 16 + B 16 = 32초)를 함께 도는 여섯 층(l_*)과, 마트료시카 대모의 싸움을 위한
G단조의 여섯 층(lb_*), 로비의 오르골(l_lobby), 시작(l_leadin), 일곱 시 종(l_chime, l_strike), 끝(l_end)입니다.
  box      오르골 선율과 마디마다 근음(발레리나의 층: 가까울수록 크게, 마지막 발레리나가 쓰러지면 끝)
  waltz    피치카토 베이스(쿵)와 토이 피아노 화음(짝짝)
  tick     괘종시계의 째깍(홀수 마디)과 똑딱(짝수 마디), 레코드판 잡음
  melody   첼레스타 선율, B(17~32마디)에 리코더와 첫 박의 글로켄슈필
  strings  활로 켜는 현(마디마다 한 음의 대선율), B에 근음, 단조 세트에 리드 오르간 화음
  war      토이 트럼펫(첫 박, 선율 아래 화음음), 브러시 스네어(2·3박), 심벌과 팀파니(여덟 마디마다), 프레이즈 끝의 팀파니 롤
층과 고리(loop)는 모두 끝이 처음으로 이어지게 만듭니다(make_music.Loop). 같은 씨앗(2020)이라 몇 번을 돌려도 같은 소리가 나옵니다.
L_MIX(상태마다)와 LB_MIX(대모의 껍데기마다)는 music.gd의 같은 이름 표와 숫자가 같아야 합니다(시험 M-03이 견줌).
만든 뒤에는 tools/check_living_music.py로 길이·이음매·박·꼭대기·크기를 검사합니다.
  python3 tools/make_living_music.py            # 모두 만들기 (godot/music/)
  python3 tools/make_living_music.py --check    # 악보만 검사: 마디마다 3박, 첫 박은 화음음이거나 화음음으로 한 걸음, 대선율은 화음음
  python3 tools/make_living_music.py --out DIR  # 다른 곳에 만들기 (시험용)
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_music as mm

mm.RNG = np.random.default_rng(2020)   # (its own seed: the march's sounds stay as they are)
SR = mm.SR
BPM = 180.0; SPB = 60.0 / BPM; BEATS = 3; BAR = SPB * BEATS; BARS = 32; SEC = BAR * BARS   # one bar a second, 32 s
LAYERS = ['box', 'waltz', 'tick', 'melody', 'strings', 'war']
L_MIX = {   # music.gd's L_MIX: each state's level for each layer (box comes on top of these by the ballerinas' distance)
    'spawn': {'box': 0.8, 'waltz': 0.35, 'tick': 0.9, 'strings': 0.3},
    'explore': {'waltz': 0.75, 'tick': 0.7, 'melody': 0.9, 'strings': 0.45},
    'hide': {'waltz': 0.5, 'tick': 1.0, 'strings': 0.8},
    'battle': {'waltz': 1.0, 'tick': 0.5, 'melody': 1.0, 'strings': 0.85, 'war': 1.0},
}
LB_MIX = [   # music.gd's LB_MIX: the boss set's levels by shell (1..5); the lullaby (box) only in shell 4, from the real doll (3D)
    {'waltz': 1.0, 'tick': 0.5, 'melody': 1.0, 'strings': 0.85, 'war': 1.0},   # 1: the whole theme from its first bar
    {'waltz': 1.0, 'tick': 0.5, 'melody': 1.0, 'strings': 1.0, 'war': 0.6},    # 2: her flowers: the strings up, the drums back
    {'waltz': 0.8, 'tick': 1.0, 'melody': 0.6, 'strings': 0.9, 'war': 1.0},    # 3: she spins: the clock and the drums
    {'box': 1.0, 'waltz': 0.35, 'tick': 1.0, 'strings': 0.5},                  # 4: the shell game: the lullaby over a thin bed
    {'waltz': 0.6, 'tick': 1.0, 'melody': 0.5},                                # 5: the gold baby runs: light and quick
]
WET = {'box': 0.34, 'waltz': 0.14, 'tick': 0.3, 'melody': 0.22, 'strings': 0.26, 'war': 0.12}

# ---------------- the score ----------------
# (note beats) by commas, bars by |. Written pitch: each instrument plays it in its own octave (the box and the celesta +12)
MELODY = (
    'D4 1,B4 2 | A4 1,G4 1,D4 1 | E4 1,C5 2 | B4 1,A4 1,E4 1 | A4 1,C5 1,E5 1 | D5 1,C5 1,F#4 1 | G4 2,B4 1 | A4 3 |'
    'D4 1,B4 2 | A4 1,G4 1,D4 1 | E4 1,G#4 1,D5 1 | C5 2,A4 1 | G4 1,Eb5 1,C5 1 | B4 1,D5 1,G5 1 | F#5 1,E5 1,C5 1 | B4 1,G4 2 |'
    'B4 1,E5 2 | D#5 1,E5 1,G5 1 | C5 1,E5 1,A5 1 | F#5 2,D#5 1 | E5 1,B4 1,G4 1 | C5 1,E5 1,G5 1 | E5 1,C5 1,A4 1 | B4 2,D#5 1 |'
    'D5 1,B5 2 | A5 1,G5 1,D5 1 | E5 1,C6 2 | C6 1,G5 1,Eb5 1 | D5 1,G5 1,B5 1 | A5 1,C#6 1,G5 1 | F#5 1,A5 1,C6 1 | G5 1,D5 1,B4 1')
CHORDS = ('G G C Cmaj7 Am D7 G D7 G G E7 Am Cm G/D D7 G '
          'Em Em Am B7 Em C Am7 B7 G G C Cm G/D A7 D7 G').split()
STRINGS = ('D4 D4 E4 E4 E4 F#4 G4 F#4 D4 D4 D4 C4 Eb4 D4 C4 B3 '
           'B3 B3 C4 D#4 E4 E4 E4 D#4 D4 D4 E4 Eb4 D4 C#4 C4 B3').split()
# the matryoshka's fight: G minor, the same tempo and length
BOSS_MELODY = (
    'D5 1,G5 1,Bb5 1 | A5 1,G5 1,F#5 1 | G5 1,Eb5 2 | D5 1,C5 1,Bb4 1 | A4 1,C5 1,F#5 1 | Eb5 2,D5 1 | D5 1,Bb4 1,G4 1 | G4 3 |'
    'Bb4 1,Eb5 1,G5 1 | F5 1,Eb5 1,D5 1 | C5 1,Eb5 1,G5 1 | Ab5 1,G5 1,Eb5 1 | D5 1,F#5 1,A5 1 | C6 2,A5 1 | Bb5 1,A5 1,G5 1 | G5 3 |'
    'Eb5 1,G5 2 | C6 1,Bb5 1,G5 1 | Bb5 1,D5 2 | G5 1,F#5 1,G5 1 | Bb5 1,G5 1,Eb5 1 | Eb5 1,C5 1,G4 1 | F#4 1,A4 1,C5 1 | Eb5 2,D5 1 |'
    'D5 1,G5 1,Bb5 1 | D6 2,Bb5 1 | C6 1,Bb5 1,G5 1 | Eb6 2,C6 1 | Ab5 1,C6 1,Eb6 1 | D6 1,C6 1,F#5 1 | G5 1,D5 1,Bb4 1 | G4 3')
BOSS_CHORDS = ('Gm Gm Cm Cm D7 D7 Gm Gm Eb Eb Cm Cm D D7 Gm Gm '
               'Cm Cm Gm Gm Eb Cm D7 D7 Gm Gm Cm Cm Ab D7 Gm Gm').split()
BOSS_STRINGS = ('D4 D4 Eb4 Eb4 F#4 F#4 G4 G4 G4 G4 G4 G4 F#4 F#4 G4 G4 '
                'Eb4 Eb4 D4 D4 Eb4 Eb4 D4 C4 Bb3 D4 Eb4 Eb4 Eb4 D4 D4 D4').split()
LULLABY = (   # the boss set's music box: a grandmother's lullaby, the real doll of the shell game hums it (6.11)
    'G4 2,Bb4 1 | D5 2,Bb4 1 | C5 2,Eb5 1 | G4 3 | F#4 2,A4 1 | C5 2,A4 1 | Bb4 1,A4 1,G4 1 | G4 3 |'
    'Bb4 2,G4 1 | Eb5 3 | C5 2,Eb5 1 | G4 3 | F#4 2,A4 1 | D5 2,C5 1 | Bb4 1,A4 1,G4 1 | G4 3 |'
    'G4 2,C5 1 | Eb5 3 | D5 2,Bb4 1 | G4 3 | Bb4 2,Eb5 1 | C5 2,G4 1 | F#4 1,A4 1,C5 1 | D5 3 |'
    'G4 2,Bb4 1 | D5 3 | Eb5 2,C5 1 | G4 3 | Ab4 2,C5 1 | F#4 2,A4 1 | G4 1,Bb4 1,D5 1 | G4 3')
TONES = {'G': 'G B D', 'C': 'C E G', 'Cmaj7': 'C E G B', 'Am': 'A C E', 'D7': 'D F# A C', 'E7': 'E G# B D', 'Cm': 'C Eb G',
         'G/D': 'G B D', 'Em': 'E G B', 'B7': 'B D# F# A', 'Am7': 'A C E G', 'A7': 'A C# E G',
         'Gm': 'G Bb D', 'Eb': 'Eb G Bb', 'D': 'D F# A', 'Ab': 'Ab C Eb'}
BASS_OF = {'G/D': 'D'}   # an inversion: its bass

def bars_of(s):
    return [[(tok.split()[0], float(tok.split()[1])) for tok in bar.split(',') if tok.strip()] for bar in s.split('|')]

def seq3(bars):
    """bars of (note, beats) -> [(beat, beats, midi)]; every bar three beats"""
    ev = []; b = 0.0
    for i, bar in enumerate(bars):
        assert abs(sum(d for _, d in bar) - BEATS) < 1e-9, ('bar', i + 1, bar)
        for note, d in bar:
            if note != 'r': ev.append((b, d, mm.midi(note)))
            b += d
    return ev

def accent3(b):
    """a waltz's weight: the downbeat, then the second beat, the third, anything between"""
    p = b % 3.0
    if abs(p) < 1e-6: return 1.0
    if abs(p - 1.0) < 1e-6: return 0.72
    if abs(p - 2.0) < 1e-6: return 0.6
    return 0.55

def pcs(ch): return {mm.midi(n + '4') % 12 for n in TONES[ch].split()}
def root_of(ch, octave): return mm.midi(BASS_OF.get(ch, TONES[ch].split()[0]) + str(octave))
def upper3(ch):
    """the chord in the toy piano's hand: its top three tones, from middle C up"""
    ms = sorted({m for n in TONES[ch].split() for m in [mm.midi(n + '4')] + [mm.midi(n + '4') + 12] if 60 <= m < 72})
    return ms[-3:]
def below_in(ch, m):
    """the nearest tone of the chord under m (a third or so below the tune, for the toy trumpets)"""
    p = pcs(ch); k = m - 1
    while k % 12 not in p or m - k < 3: k -= 1
    return k

def check(name, melody, chords, strings):
    bars = bars_of(melody)
    assert len(bars) == BARS and len(chords) == BARS and len(strings) == BARS, (name, len(bars), len(chords), len(strings))
    seq3(bars)
    for i, (bar, ch) in enumerate(zip(bars, chords)):
        t = pcs(ch); a = mm.midi(bar[0][0])
        if a % 12 not in t:   # an appoggiatura: it steps into a chord tone on the next note
            assert len(bar) > 1 and abs(mm.midi(bar[1][0]) - a) <= 2 and mm.midi(bar[1][0]) % 12 in t, (name, 'bar', i + 1, ch, bar)
        assert mm.midi(strings[i]) % 12 in t, (name, 'strings', i + 1, ch, strings[i])
    print('%-7s 32 bars of 3/4: every downbeat a chord tone or a step into one, the counter-line on chord tones' % name)

# ---------------- the new instruments ----------------
def v_celesta(f, dur, vel):    # struck steel plates over wooden boxes: a soft bell, sweeter than the glockenspiel
    y = mm.sines(f, 1.8, [(1, 1.0, 0.9), (2.0, 0.16, 0.4), (3.98, 0.1, 0.13), (6.9, 0.04, 0.05)], att=0.0015)
    return vel * mm.add(y, 0.04 * mm.burst(0.01, 1500, 6000, 0.002))

def v_bow(f, dur, vel):        # a small bowed string section, made: a bright tone, vibrato coming in, a slow bow, rosin
    rel = 0.22; n = int((dur + rel) * SR); t = mm.t_of(n)
    vib = 0.0045 * np.sin(2 * np.pi * 5.3 * t) * np.minimum(1.0, t / 0.35) + 0.0015 * mm.slow_noise(n, 3)
    ph = mm.glide_phase(f, n, vib); y = np.zeros(n)
    for k in range(1, 16):
        if f * k >= SR * 0.45: break
        y += (1.0 / k) * np.sin(k * ph)
    y = mm.band(y, 0, 3400) + 0.03 * mm.band(mm.RNG.standard_normal(n), 2500, 7000)
    return vel * 0.3 * y * mm.env_note(n, dur, 0.14, rel)

def v_reed(f, dur, vel):       # a reed organ: two reeds a hair apart, beating slowly
    rel = 0.12; n = int((dur + rel) * SR); t = mm.t_of(n); y = np.zeros(n)
    for det in (1.0, 1.0012):
        ph = 2 * np.pi * f * det * t
        for k, a in [(1, 1.0), (2, 0.55), (3, 0.42), (4, 0.25), (5, 0.2), (6, 0.12), (7, 0.08)]:
            if f * k < SR * 0.45: y += a * np.sin(k * ph)
    return vel * 0.16 * mm.band(y, 0, 2800) * mm.env_note(n, dur, 0.06, rel)

def v_brush(vel):              # a brush swept over a snare: a hiss and a soft tap
    return vel * mm.add(0.5 * mm.burst(0.22, 2200, 9000, 0.08, att=0.025), 0.25 * mm.v_snare(0.5, 0.7))

def v_timp(f, dur, vel):       # a toy kettle drum: its pitch settling as it rings
    n = int(1.6 * SR); t = mm.t_of(n)
    ph = mm.glide_phase(f, n, 0.04 * np.exp(-t / 0.03))
    y = (np.sin(ph) * np.exp(-t / 0.55) + 0.5 * np.sin(1.5 * ph) * np.exp(-t / 0.3) + 0.3 * np.sin(1.98 * ph) * np.exp(-t / 0.2)
         + 0.15 * np.sin(2.44 * ph) * np.exp(-t / 0.12)) * np.minimum(1.0, t / 0.002)
    return vel * mm.add(y, 0.25 * mm.burst(0.04, 60, 900, 0.01))

def v_chime(f, dur, vel):      # a grandfather clock's chime rod: a free bar's partials, ringing long
    y = mm.sines(f, max(dur, 3.2), [(1, 1.0, 2.4), (2.756, 0.45, 1.2), (5.404, 0.22, 0.5), (8.933, 0.1, 0.22)], att=0.0008)
    return vel * mm.add(y, 0.06 * mm.burst(0.01, 2000, 8000, 0.002))

def tick(vel, hi):             # the pendulum's escapement: a sharp tick or a duller tock, the case's wood answering
    return mm.add(mm.v_click(2700 if hi else 1600, vel, 0.012 if hi else 0.017), 0.25 * mm.v_wood(1400 if hi else 950, vel))

def crackle(n):                # a record's surface: dust clicks over a soft hiss
    y = 0.004 * mm.band(mm.RNG.standard_normal(n), 400, 5000)
    for at in mm.RNG.integers(0, n - 64, int(n / SR * 22)):
        y[at:at + 64] += mm.RNG.uniform(0.02, 0.09) * (1 if mm.RNG.random() < 0.5 else -1) * mm.burst(0.002, 1500, 9000, 0.0004)[:64]
    return y

# ---------------- the sets ----------------
def living_set(melody, chords, strings, box_tune, minor):
    L = {k: mm.Loop(SEC) for k in LAYERS}
    def put(k, z, beat): L[k].put(z, int(round(beat * SPB * SR)))
    mel = seq3(bars_of(melody)); box = seq3(bars_of(box_tune))
    # box: the tune on the music box (an octave up), the chord's root at each bar
    mm.part(L['box'], box, mm.v_box, BPM, 12, 0.33, vel_of=accent3)
    for i, ch in enumerate(chords): put('box', 0.16 * mm.v_box(mm.hz(root_of(ch, 4)), BAR, 0.8), i * 3.0)
    # waltz: oom (the root, the fifth every other bar) - pah - pah
    for i, ch in enumerate(chords):
        r = root_of(ch, 2); b = r if i % 2 == 0 else (r + 7 if r + 7 <= mm.midi('D3') else r - 5)
        put('waltz', 0.85 * mm.v_pizz(mm.hz(b), SPB, 1.0), i * 3.0)
        for q, v in ((1.0, 0.8), (2.0, 0.66)):
            for m in upper3(ch): put('waltz', 0.15 * mm.v_toypiano(mm.hz(m), SPB, v), i * 3.0 + q)
    # tick: tick on odd bars, tock on even ones, on the downbeat (the pendulum swings once a bar), and the record's surface
    for i in range(BARS): put('tick', tick(0.7, i % 2 == 0), i * 3.0)
    L['tick'].y += crackle(L['tick'].n)
    # melody: the celesta; in B a recorder with it and a glockenspiel on the downbeats
    mm.part(L['melody'], mel, v_celesta, BPM, 12, 0.42, vel_of=accent3)
    second = [e for e in mel if e[0] >= 48.0]
    mm.part(L['melody'], second, mm.v_recorder, BPM, 0, 0.17, vel_of=accent3)
    mm.part(L['melody'], [e for e in second if abs(e[0] % 3.0) < 1e-6], mm.v_glock, BPM, 12, 0.12, vel_of=accent3)
    # strings: the counter-line, a note a bar; in B the roots under it; the minor set's reed organ holding the chords
    mm.part(L['strings'], [(i * 3.0, 3.0, mm.midi(n)) for i, n in enumerate(strings)], v_bow, BPM, 0, 0.9, jit=0.0, vel_of=lambda b: 0.8)
    mm.part(L['strings'], [(i * 3.0, 3.0, root_of(ch, 3)) for i, ch in enumerate(chords) if i >= 16], v_bow, BPM, 0, 0.5, jit=0.0, vel_of=lambda b: 0.7)
    if minor:
        mm.part(L['strings'], [(i * 3.0, 3.0, m) for i, ch in enumerate(chords) for m in upper3(ch)], v_reed, BPM, -12, 0.35, jit=0.0, vel_of=lambda b: 0.6)
    # war: toy trumpets under the tune's downbeats, brushes on 2 and 3, a cymbal and a kettle drum every eight bars, a roll
    # into each phrase; the minor set's kettle drum on every downbeat
    for i, ch in enumerate(chords):
        top = [e for e in mel if abs(e[0] - i * 3.0) < 1e-6]
        if top: put('war', 0.22 * mm.v_trumpet(mm.hz(below_in(ch, top[0][2])), SPB * 0.95, 0.9), i * 3.0)
        put('war', v_brush(0.5), i * 3.0 + 1.0); put('war', v_brush(0.38), i * 3.0 + 2.0)
        if i % 8 == 0:
            put('war', mm.v_cymbal(0.45), i * 3.0); put('war', 0.7 * v_timp(mm.hz(root_of(ch, 2)), BAR, 1.0), i * 3.0)
        elif minor:
            put('war', 0.45 * v_timp(mm.hz(root_of(ch, 2)), BAR, 0.8), i * 3.0)
        if i % 8 == 7:
            nxt = chords[(i + 1) % BARS]
            for j in range(9): put('war', 0.35 * v_timp(mm.hz(root_of(nxt, 2)), SPB, 0.25 + 0.5 * j / 8.0), i * 3.0 + 1.5 + j * (1.5 / 9.0))
    for k, amt in WET.items(): L[k].y = mm.wet(L[k].y, amt, True)
    return {k: v.y for k, v in L.items()}

def lobby():
    """the briefing: the music box alone, slower (126 BPM), the A strain with its roots"""
    bpm = 126.0; spb = 60.0 / bpm; sec = 16 * 3 * spb; L = mm.Loop(sec)
    mm.part(L, seq3(bars_of(MELODY)[:16]), mm.v_box, bpm, 12, 0.6, jit=0.004, vel_of=accent3)
    for i, ch in enumerate(CHORDS[:16]):
        L.put(0.3 * mm.v_box(mm.hz(root_of(ch, 4)), 3 * spb, 0.8), int(round(i * 3.0 * spb * SR)))
        for q in (1.0, 2.0):
            for m in upper3(ch)[1:]: L.put(0.12 * mm.v_box(mm.hz(m + 12), spb, 0.6), int(round((i * 3.0 + q) * spb * SR)))
    return mm.wet(L.y, 0.42, True), sec

def leadin():
    """three bars into the waltz: the needle drops (bar 1), tick (bar 2), tock (bar 3), and the tune's first note, high, on bar 3's last beat"""
    y = np.zeros(int(3.6 * SR))
    y = mm.add(y, 0.5 * mm.burst(0.08, 60, 700, 0.03), 0)                    # the needle lands
    y = mm.add(y, np.linspace(0.0, 1.0, int(1.2 * SR)) * crackle(int(1.2 * SR)), 0)   # the groove's dust, coming up
    y = mm.add(y, crackle(int(1.8 * SR)), int(1.2 * SR))
    y = mm.add(y, tick(0.7, True), int(1.0 * SR)); y = mm.add(y, tick(0.7, False), int(2.0 * SR))
    y = mm.add(y, 0.25 * mm.v_glock(mm.hz(mm.midi('D5')), SPB, 0.6), int(round((2.0 + 2 * SPB) * SR)))
    return mm.wet(y, 0.2, False)

def chime():
    """seven o'clock: a quarter change on the chime rods over two bars (G B A | D), the hour's strikes are l_strike"""
    y = np.zeros(int(5.5 * SR))
    for k, (n, beat) in enumerate([('G4', 0), ('B4', 1), ('A4', 2), ('D4', 3)]):
        y = mm.add(y, (0.9 if k < 3 else 1.0) * v_chime(mm.hz(mm.midi(n)), 3.2, 1.0), int(round(beat * SPB * SR)))
    return mm.wet(y, 0.35, False)

def strike():
    """one of the hour's strikes: the low G rod and the case's wood"""
    return mm.wet(mm.add(v_chime(mm.hz(mm.midi('G3')), 3.2, 1.0), 0.3 * mm.v_wood(700, 0.8)), 0.35, False)

def ending():
    """cleared: the record slows (music.gd bends the set's pitch down), the needle lifts, the box sings the last two bars"""
    y = np.zeros(int(4.2 * SR))
    y = mm.add(y, 0.4 * mm.burst(0.05, 1500, 8000, 0.02), 0)                  # the needle's lift
    spb = 60.0 / 90.0
    for k, (n, d) in enumerate([('F#5', 1), ('A5', 1), ('C6', 1), ('G5', 1), ('D5', 1), ('B4', 1), ('G4', 3)]):
        y = mm.add(y, 0.5 * mm.v_box(mm.hz(mm.midi(n)), d * spb, 0.9 if k < 6 else 1.0), int(round((0.2 + k * spb) * SR)))
    return mm.wet(y, 0.4, False)

def main():
    args = sys.argv[1:]
    check('waltz', MELODY, CHORDS, STRINGS); check('boss', BOSS_MELODY, BOSS_CHORDS, BOSS_STRINGS); check('lullaby', LULLABY, BOSS_CHORDS, BOSS_STRINGS)
    if '--check' in args: return
    if '--out' in args:
        d = os.path.abspath(args[args.index('--out') + 1]); mm.OUT = d; mm.TMP = os.path.join(d, 'wav')
    mm.IR = mm.room_ir(0.75, 2300.0)   # the living room: a bigger, softer room than the bedroom's (rugs, curtains, a sofa)
    a = living_set(MELODY, CHORDS, STRINGS, MELODY, False)
    b = living_set(BOSS_MELODY, BOSS_CHORDS, BOSS_STRINGS, LULLABY, True)
    def worst(S, mixes, box):   # the loudest way the layers are put together (the waltz: each state's mix with the box at full)
        return max(np.max(np.abs(sum(lv * S[k] for k, lv in mix.items()) + box * S['box'])) for mix in mixes)
    g = 0.89 / max(worst(a, L_MIX.values(), 1.0), worst(b, LB_MIX, 0.0)); n = int(round(SEC * SR))
    for k in LAYERS: mm.write('l_' + k, a[k] * g, n)
    for k in LAYERS: mm.write('lb_' + k, b[k] * g, n)
    rms = np.sqrt(np.mean((sum(lv * a[k] for k, lv in L_MIX['battle'].items()) * g) ** 2))
    print('the battle mix: rms %.1f dBFS' % (20 * np.log10(rms)))
    ly, lsec = lobby(); mm.write('l_lobby', mm.norm(ly, 0.7), int(round(lsec * SR)))
    mm.write('l_leadin', mm.norm(leadin(), 0.8))
    mm.write('l_chime', mm.norm(chime(), 0.75)); mm.write('l_strike', mm.norm(strike(), 0.7))
    mm.write('l_end', mm.norm(ending(), 0.7))

if __name__ == '__main__':
    main()
```

만든 소리는 `godot/music/`에 `ogg`로 들어가요(`mm.write`: libvorbis q3, bitexact). Godot에 들여오려면 `godot --headless --path godot --import`를 한 번 돌려요(R11). 들여온 `l_*`, `lb_*`, `l_lobby`는 고리(loop)를 켜요: `.import` 파일의 `loop=true`(행진곡의 `m_*.ogg.import`와 같게). `l_leadin`, `l_chime`, `l_strike`, `l_end`는 끕니다.

### 7.8 잰 값과 받아들일 기준

이 문서를 쓰며 위의 도구를 그대로 돌린 결과예요(같은 씨앗이라 받는 쪽에서 돌려도 같은 소리가 나와요. ffmpeg의 판이 다르면 파일 크기만 조금 다를 수 있어요).

| 파일 | 길이 | 크기 | 파일 | 길이 | 크기 |
| --- | --- | --- | --- | --- | --- |
| `l_box` | 32.000 s | 145,041 B | `lb_box` | 32.000 s | 129,815 B |
| `l_waltz` | 32.000 s | 181,621 B | `lb_waltz` | 32.000 s | 177,347 B |
| `l_tick` | 32.000 s | 290,542 B | `lb_tick` | 32.000 s | 291,488 B |
| `l_melody` | 32.000 s | 163,968 B | `lb_melody` | 32.000 s | 164,127 B |
| `l_strings` | 32.000 s | 256,318 B | `lb_strings` | 32.000 s | 257,186 B |
| `l_war` | 32.000 s | 259,236 B | `lb_war` | 32.000 s | 254,813 B |
| `l_lobby` | 22.857 s | 96,967 B | `l_leadin` | 6.017 s | 44,012 B |
| `l_chime` | 6.250 s | 25,413 B | `l_strike` | 3.950 s | 15,869 B |
| `l_end` | 7.350 s | 30,781 B | **합** | 17개 | **2,784,544 B**(한도 3.6 MB) |

- 만드는 데 13.1초(이 컨테이너, numpy).
- 섞은 소리의 꼭대기: 왈츠 spawn+box 0.768, explore+box 0.580, hide+box 0.598, **battle+box 0.890**(이것이 기준), 보스 껍데기 1~5: 0.764, 0.736, 0.732, 0.541, 0.475.
- 세기: battle 섞음 −19.5 dBFS RMS, explore −21.9 dBFS.
- 박: 층의 세기를 한 박과 한 마디로 접어 평균 냈을 때 가장 가파르게 오르는 자리(박이 0): box +1.0 ms, waltz +0.5, tick −2.0(5 ms로 고르게 한 탓), melody +2.6, war +0.6, 보스 세트도 +0.2~+1.8 ms. 모두 박 위예요.
- 이음매: 고리의 끝과 처음 사이의 한 걸음이 모든 층에서 파일 안의 큰 걸음 0.1%보다 작고, 32마디가 끝나는 세기가 다른 31마디의 범위 안이에요.

이 검사들을 도구로 남겨요. `tools/check_living_music.py`(아래 전문)를 만들어 소리를 고칠 때마다 돌려요. 위의 결과에서 **54가지가 모두 통과**했어요.

```python
#!/usr/bin/env python3
"""스테이지 5-4의 음악을 소리 파일 그대로 검사합니다(make_living_music.py가 만든 godot/music/의 l_*, lb_*). 필요한 것: numpy, ffmpeg.
  python3 tools/check_living_music.py            # godot/music/
  python3 tools/check_living_music.py DIR        # 다른 곳 (make_living_music.py --out DIR로 만든 것)
보는 것(54가지):
  - 층 열두 개가 꼭 32초(±1 ms)인지
  - 끝이 처음으로 이어지는지: 이음매의 한 걸음이 파일 안에서 큰 걸음 0.1%보다 작고, 32마디가 끝나는 세기가 다른 31마디가
    끝나는 세기의 3 dB 안(꼬리가 잘리거나 남는 것이 없음)
  - 박에 맞는지: 층의 세기를 한 박(1/3초)과 한 마디(1초)로 접어 평균 낸 곡선이 가장 가파르게 오르는 자리가 박과 첫 박의
    -3~+6 ms(활로 켜는 strings는 천천히 일어나서 빼요)
  - 섞은 소리의 꼭대기가 0.95 아래인지: 왈츠는 상태마다 box를 가득 더해서, 보스 세트는 껍데기마다
  - 열일곱 파일의 합이 3.6 MB 아래인지
하나라도 어긋나면 1로 끝납니다."""
import os, sys, subprocess
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import make_living_music as L
SR = 32000
d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', 'godot', 'music')
bad = []
def ok(what, good, got):
    print(('ok    ' if good else 'FAIL  ') + what + '  ' + str(got))
    if not good: bad.append(what)
def dec(name):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(d, name + '.ogg'), '-f', 'f32le', '-ac', '1', '-ar', str(SR), '-'], capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).astype(np.float64)
S = {}
for pre in ('l_', 'lb_'):
    for k in L.LAYERS:
        y = S[pre + k] = dec(pre + k)
        ok('%s%s is 32 s' % (pre, k), abs(len(y) / SR - 32.0) < 0.001, '%.4f s' % (len(y) / SR))
        # the wrap (bar 32 into bar 1) is one bar line more: its step no bigger than the file's big steps, and bar 32 ends as
        # the other 31 bars end (100 ms up to 10 ms before the bar line: the encoder's pre-echo of the next downbeat stays out),
        # within 3 dB of their quietest and loudest: no tail cut off, nothing left over
        step = abs(y[0] - y[-1]); big = np.percentile(np.abs(np.diff(y)), 99.9)
        def db(v): return 10 * np.log10(np.mean(v ** 2) + 1e-12)
        ends = [db(y[b * SR - 3520:b * SR - 320]) for b in range(1, 33)]
        ok('%s%s loops without a seam' % (pre, k), step <= big and min(ends[:31]) - 3.0 <= ends[31] <= max(ends[:31]) + 3.0,
           'step %.4f (0.1%% of steps > %.4f); bar 32 ends at %.1f dB, the others %.1f..%.1f dB' % (step, big, ends[31], min(ends[:31]), max(ends[:31])))
        if k == 'strings': continue
        for unit, name in ((1.0 / 3.0, 'beat'), (1.0, 'downbeat')):
            n = int(round(unit * SR)); c = len(y) // n
            fold = np.mean((y[:c * n] ** 2).reshape(c, n), axis=0)
            w = int(0.005 * SR); sm = np.convolve(np.concatenate([fold[-w:], fold]), np.ones(w) / w, mode='valid')[:n]
            db = 10 * np.log10(sm + 1e-12); st = int(0.002 * SR); rise = db[st:] - db[:-st]
            at = 1000.0 * int(np.argmax(rise)) / SR
            if at > 500.0 * unit: at -= 1000.0 * unit
            ok('%s%s rises on the %s' % (pre, k, name), -3.0 <= at <= 6.0, '%+.1f ms' % at)
n = min(len(v) for v in S.values())
for st, m in L.L_MIX.items():
    p = np.max(np.abs(sum(lv * S['l_' + k][:n] for k, lv in m.items()) + S['l_box'][:n]))
    ok('the waltz, %s with the box at full, peaks under 0.95' % st, p < 0.95, '%.3f' % p)
for i, m in enumerate(L.LB_MIX):
    p = np.max(np.abs(sum(lv * S['lb_' + k][:n] for k, lv in m.items())))
    ok('the boss set, shell %d, peaks under 0.95' % (i + 1), p < 0.95, '%.3f' % p)
names = ['l_' + k for k in L.LAYERS] + ['lb_' + k for k in L.LAYERS] + ['l_lobby', 'l_leadin', 'l_chime', 'l_strike', 'l_end']
tot = sum(os.path.getsize(os.path.join(d, x + '.ogg')) for x in names)
ok('17 files under 3.6 MB', tot < 3.6e6, '%d B' % tot)
print('%d checks failed' % len(bad) if bad else 'all passed')
sys.exit(1 if bad else 0)
```

음악의 시험(11장의 M-01~M-12)은 Godot 안에서 `music.gd`의 움직임을 봐요. 소리 파일 자체는 이 도구가 봐요.

## 8. 효과음

### 8.1 원칙

- **코드로 만들어요.** 이 게임의 소리는 모두 코드로 만들어요(`godot/AUDIO.md`의 "소리를 만드는 방법"). 받아 온 녹음은 없어요(R2). 새 소리는 `tools/make_sounds.py`의 `SOUNDS`에 더해요. 스킬은 "녹음한 소리"를 바라지만 이 저장소의 규칙이 이겨요. 대신 **물리로 만들어요**: 30 cm 자가 휘어 울리는 모드(1.59.0, `ruler_strike`), 투석기 팔이 가로대의 가죽 받침을 치는 소리(1.72.0)처럼, 이 방의 소리도 실제 물건이 울리는 방식(빗살의 굽힘 모드, 종의 부분음, 나무 껍데기의 공명)에서 숫자를 가져와요.
- **씨앗은 8200~8399.** 새 소리의 잡음은 모두 제 씨앗을 가진 `NO(seed, …)`, `swept(seed, …)`, `crackle(seed, …)`만 써요. 함께 쓰는 `N`(전역 난수)은 쓰지 않아요. 그래야 다른 소리 1,200여 개가 지금 그대로 나와요(`make_sounds.py`는 모든 소리를 정해진 차례로 만들고, 전역 난수를 쓰는 소리는 앞의 것이 가져간 만큼 밀려요).
- **이름은 `toy_`로 시작해요.** 스테이지 5의 다른 장난감 소리처럼 `Master` 버스에서 거리만큼 작게 나요(`Snd.toy`, 8.4).
- **게임의 난수를 건드리지 않아요.** 이 방의 소리는 `Snd.play`(게임의 난수로 테이크와 높이를 뽑음)가 아니라 `LivingFx.sfx()`(8.4)로 내요. 높이와 테이크는 `LivingFoes.fx_rng`(씨앗 7171)에서 뽑아요. 싸움의 난수 차례가 그대로예요(스킬 11절: 겉모습의 난수는 따로).
- **같은 소리가 같지 않게.** 자주 나는 소리는 테이크 2~3개(`이름__1`, `이름__2`: `Snd.takes()`가 읽는 방식)와 ±4% 높이 흔들림. 음이 정해진 소리(빗살, 피아노 건반, 경고 틱, 종)는 높이를 흔들지 않아요(왈츠의 조에 맞아야 해서).
- **박 위에.** 적의 공격 소리는 그 공격이 박 위에 떨어지니 저절로 박 위에 나요. 경고 틱(`toy_lv_warn_tick`)은 D6(왈츠의 딸림음)이라 음악과 부딪치지 않아요.

### 8.2 목록

58개 이름, 테이크까지 89개 파일, 모두 모노 22,050 Hz 16비트 WAV(`make_sounds.py`의 `SR`). **굵게** 쓴 것은 8.3에 이 문서를 쓰며 실제로 돌려 본 레시피가 있어요.

| 이름 | 테이크 | 길이 | 나는 때 | 만드는 법 | 씨앗 |
| --- | --- | --- | --- | --- | --- |
| **`toy_lv_warn_tick`** | 1 | 0.12 s | 예고가 박을 하나 셀 때(6.1.4) | 탈진기의 딸깍(5.2 kHz) + D6 작은 종 + 2.4 kHz 띠 | 8200~8201 |
| **`toy_lv_skip`** | 1 | 0.38 s | 대모의 껍데기가 깨져 레코드가 튈 때(7.6) | 바늘이 홈을 가로지르는 빠른 띠 쓸기 + 톤암의 둔한 쿵 + 먼지 | 8202~8204 |
| `toy_lv_crack` | 2 | 0.35 s | 벽난로의 장작이 첫 박에 "탁"(4.5) | 마른 나무가 갈라지는 딸깍 셋(1.5~4 kHz) + 불티 `crackle` | 8205~8206 |
| `toy_lv_bellows` | 1 | 1.2 s | 풀무가 사람을 밀어 올릴 때(3.5) | 가죽 주름이 접히는 삐걱 + 바람(400→1,500 Hz `swept`) | 8207 |
| `toy_lv_key` | 1 | 0.9 s | 피아노 건반을 밟을 때(G4로 만들고, 건반마다 `pitch`로 G3~G5: 3.5 `PIANO.scale`) | 해머의 둔한 톡 + 줄의 부분음(조금 어긋난 1·2·3·4배, 1.0007ⁿ²) + 울림판 | 8208 |
| `toy_lv_turntable` | 1(고리) | 2.0 s | 축음기 판이 도는 동안(`Snd.loop`) | 33⅓ rpm(0.556 Hz)의 우르릉 + 모터의 120 Hz 웅 | 8209 |
| `toy_lv_airship_prop` | 1(고리) | 1.0 s | 비행선이 가까울 때(`Snd.loop`, 거리로 크기) | 종이 프로펠러의 날개 지나감(3날 × 14 Hz) + 작은 모터 | 8350~8351 |
| `toy_lv_hit_wood` | 3 | 0.18 s | 나무 적을 맞힘(오뚝이, 근위병, 꼭두각시, 대모) | 속이 빈 나무 판의 부분음(300·820·1,650 Hz) + 딸깍 | 8330~8332 |
| `toy_lv_hit_paper` | 3 | 0.15 s | 종이학을 맞힘 | 종이가 찢기는 띠 잡음(2~6 kHz, 짧은 딱딱이) | 8336~8338 |
| `toy_lv_hit_tin` | 3 | 0.25 s | 깜짝 상자·팽이의 쇠를 맞힘 | 얇은 양철의 울림(어긋난 부분음 넷) + 높은 딸깍 | 8339~8341 |
| `toy_lv_hit_lacquer` | 3 | 0.2 s | 칠한 나무(대모의 껍데기, 근위병의 모자) | 단단한 표면의 밝은 톡 + 나무의 낮은 몸 | 8342~8344 |
| **`toy_lv_hit_porcelain`** | 3 | 0.2 s | 도자기(발레리나, 그려진 얼굴) | 밝은 쨍(2.9·5.23·7.65 kHz, 짧게) | 8334(그리고 8333, 8335) |
| **`toy_tumb_bell`** | 2 | 1.1 s | 오뚝이가 흔들리는 양 끝마다(기울기만큼 크게) | 속의 작은 종(G5·B5, 작은 종의 부분음) + 몸의 나무 | 8210~8211 |
| `toy_tumb_knock` | 2 | 0.2 s | 오뚝이의 몸을 맞힘(잘못 맞힌 것) | 속이 빈 둥근 나무 + 속의 종이 조금 울림 | 8212~8213 |
| `toy_tumb_slam` | 1 | 0.6 s | 오뚝이가 내려찍음(첫 박) | 무거운 바닥의 쿵(60 Hz) + 판자의 울림 + 종 | 8214 |
| `toy_tumb_crack` | 1 | 0.5 s | 바닥 추가 드러나 깨질 때 | 나무가 쪼개지는 딱 + 조각 | 8215~8216 |
| `toy_tumb_roll` | 1 | 1.2 s | 쓰러진 뒤 속의 종 공이 굴러 나옴 | 작은 종이 짧게 여러 번(점점 잦아짐) + 마루 구르기 | 8217~8219 |
| **`toy_jack_tine`** | 1 | 0.9 s | 깜짝 상자의 손잡이가 한 음을 낼 때(`pitch`로 선율) | 오르골 빗살(양 끝 중 한쪽만 붙은 쇠 막대의 굽힘 모드: 1, 6.267, 17.547, 34.39배) + 핀의 틱 | 8220 |
| **`toy_jack_pop`** | 1 | 0.08 s | 뚜껑이 튈 때 | 걸쇠의 딱 + 뚜껑의 경첩 톡 | 8221~8222 |
| **`toy_jack_boing`** | 1 | 0.5 s | 광대가 용수철 위에서 튀어나올 때(`pop`과 함께) | 420→150 Hz로 내려앉는 용수철 + 감김이 닿는 지잉 | 8223 |
| `toy_jack_punch` | 2 | 0.2 s | 장갑이 날아와 칠 때 | 천 장갑의 퍽 + 바람 | 8224~8225 |
| `toy_jack_shut` | 1 | 0.3 s | 광대가 들어가고 뚜껑이 닫힘 | 용수철 눌리는 소리 + 뚜껑의 탁 + 걸쇠 | 8226 |
| `toy_jack_jam` | 1 | 0.5 s | 손잡이를 두 번 맞혀 걸림(음이 하나 틀림) | 톱니가 걸려 덜컥 + 다시 덜컥 | 8227~8229 |
| `toy_top_whine` | 1(고리) | 1.0 s | 팽이가 도는 동안(`Snd.loop`, S로 크기) | 바닥에 닿은 끝의 쉬익 + 몸의 낮은 웅(돌기 수만큼) | 8230 |
| `toy_top_ting` | 3 | 0.25 s | 총알이 고리에 튕길 때 | 쇠고리의 쨍(높은 부분음) + 스치는 쉭 | 8231, 8380~8381 |
| `toy_top_clash` | 2 | 0.4 s | 팽이끼리 부딪침 | 쇠끼리의 쨍 둘 + 튕겨 나가는 쉭 | 8239, 8382 |
| **`toy_top_euler`** | 1 | 2.0 s | 팽이가 옆으로 누우며 멈출 때(6.5) | 오일러의 원반: 1.6초 동안 18 → 90 Hz로 잦아지는 테두리의 딸깍 + 쇠의 울림, 마지막에 철썩 | 8232~8238 |
| **`toy_crane_rustle`** | 2 | 0.5 s | 종이학 떼가 날아오를 때 | 마른 종이의 바스락(`swept`) + 구김 딸깍 | 8240~8241 |
| `toy_crane_dive` | 1 | 0.5 s | 종이학의 급강하 | 종이 날개가 가르는 휘파람(높아짐) | 8242 |
| `toy_crane_unfold` | 1 | 0.4 s | 종이학이 펼쳐져 쓰러질 때 | 접힌 종이가 풀리는 바스락 셋 | 8243 |
| `toy_crane_burn` | 1 | 1.0 s | 벽난로 불에 닿은 종이학 | 확 붙는 불(저역 훅) + 탁탁 | 8244~8245 |
| `toy_crane_soak` | 1 | 0.4 s | 물(거품 개구리)에 젖은 종이학 | 젖은 종이의 철퍽 | 8246 |
| **`toy_nut_cork_pop`** | 3 | 0.13 s | 근위병의 코르크 총 | 코르크의 퐁(380→120 Hz) + 뒤따르는 바람 + 줄이 당기는 틱 | 8250~8251 |
| `toy_nut_stamp` | 2 | 0.25 s | 근위병들이 발을 맞춰 구를 때 | 나무 장화의 쿵(여럿이 2~6 ms 어긋나게) | 8252~8253 |
| `toy_nut_drum_roll` | 1 | 1.0 s | 북 치는 병사의 한 마디 굴림(일제 사격 예고) | 장난감 작은북의 굴림(점점 세게) + 마지막 한 번 | 8254 |
| `toy_nut_string_yank` | 1 | 0.2 s | 코르크의 줄이 당겨져 돌아감 | 줄의 퉁 + 코르크가 총구에 톡 | 8255 |
| `toy_nut_clang` | 2 | 0.3 s | 총알이 근위병의 양철 장식을 맞힘 | 얇은 쇠의 쨍 | 8256~8257 |
| `toy_nut_chomp` | 1 | 0.25 s | 호두까기의 턱(지렛대)이 딱 닫힘 | 나무 턱이 맞부딪는 딱 + 경첩 | 8258 |
| `toy_nut_split` | 1 | 0.5 s | 근위병이 쓰러져 쪼개짐 | 나무가 결대로 갈라지는 소리 + 조각 셋 | 8259~8261 |
| `toy_mar_snap` | 3 | 0.15 s | 꼭두각시의 줄이 끊김 | 팽팽한 줄의 팅(높이가 끊긴 줄마다 다름) | 8270~8272 |
| `toy_mar_clack` | 3 | 0.2 s | 나무 팔다리가 덜그럭 | 작은 나무 토막 둘셋의 딸깍 | 8273~8275 |
| `toy_mar_whirl` | 1 | 0.8 s | 꼭두각시의 회전 공격 | 팔이 가르는 바람(돌기 수로 오르내림) | 8276 |
| `toy_mar_juggle` | 2 | 0.15 s | 공을 던지고 받을 때 | 나무 공의 톡 | 8277~8278 |
| `toy_bal_shimmer` | 1 | 0.75 s | 거울이 나를 찾을 때(0.75마디 예고) | 유리 같은 반짝임이 0.75초에 걸쳐 오름(고음 사인 다섯이 차례로) | 8280 |
| `toy_bal_glint` | 1 | 0.3 s | 거울이 번쩍(첫 박) | 밝은 쨍 + 높은 쉭 | 8281 |
| `toy_bal_lid` | 1 | 0.3 s | 오르골 뚜껑이 닫힘(60 피해 안에) | 작은 경첩 + 벨벳에 닿는 부드러운 탁 | 8288 |
| **`toy_bal_rundown`** | 1 | 4.0 s | 발레리나가 쓰러짐(6.9) | 오르골이 풀려 느려짐: 빗살 여섯이 점점 멀어지고(음 높이는 그대로), 마지막은 반쯤만 튕김 | 8282~8289(8288 빼고) |
| `toy_frog_hop` | 2 | 0.2 s | 거품 개구리가 뜀 | 고무 몸의 퐁 + 착지 | 8290~8291 |
| `toy_frog_tongue` | 1 | 0.25 s | 끈끈한 혀 | 젖은 짝 + 고무줄 | 8292 |
| `toy_bub_blow` | 1 | 0.8 s | 거품을 불 때(주머니가 부풂) | 젖은 휘파람 + 비누막이 늘어나는 떨림 | 8293 |
| `toy_bub_pop` | 3 | 0.08 s | 거품이 터짐 | 아주 짧은 퐁(높이 셋) + 물방울 | 8294~8296 |
| `toy_bub_giant` | 1 | 1.2 s | 큰 거품이 만들어짐 | 낮게 출렁이는 막(2~4 Hz 떨림) | 8297 |
| `toy_bub_trap` | 1 | 0.6 s | 거품에 갇힘(그 안의 소리) | 모든 것이 먹먹해지는 쉬익(저역 통과) | 8298 |
| **`toy_mat_clunk`** | 1 | 0.3 s | 대모의 위아래가 맞부딪침(등장 2마디째, 6.11) | 칠한 큰 나무 껍데기 둘(180·410·770·1,250 Hz) + 속 빈 공기의 쿵(110→72 Hz) | 8310~8311 |
| `toy_mat_split` | 1 | 0.6 s | 껍데기가 허리에서 열림 | 비틀리는 나무의 삐걱 + 퐁(뚜껑) | 8312~8313 |
| `toy_mat_roll` | 1 | 2.0 s | 대모가 굴러옴 | 큰 나무 통이 마루를 구르는 우르릉(바퀴마다 한 번 쿵) | 8314~8315 |
| `toy_mat_flower` | 2 | 0.3 s | 칠한 나무 꽃이 부메랑처럼 날아옴 | 날개 셋이 가르는 부르릉 | 8316~8317 |
| `toy_mat_spin` | 1(고리) | 1.0 s | 셋째 껍데기가 돎 | 큰 나무 팽이의 웅 + 바닥 마찰 | 8318 |

씨앗 칸은 그 소리의 몫이에요. 테이크마다 씨앗이 적어도 하나 있어야 하고(같은 씨앗의 두 테이크는 같은 잡음이 돼요), 한 테이크가 잡음 층을 여럿 쓰면 씨앗도 여럿 써요(`crackle`과 `NO`가 같은 씨앗이면 두 잡음이 닮아요). 칸이 모자라면 남은 8352~8379, 8383~8399에서 받아 이 표와 `AUDIO.md`에 적어요. 다른 소리의 씨앗(8199 아래, 8400 위)은 쓰지 않아요.

### 8.3 레시피(돌려 본 것)

`tools/make_sounds.py`의 `SOUNDS.update(UI)` 바로 아래에 이 덩어리를 그대로 넣어요. 위에서 굵게 쓴 13개가 여기 있어요. 나머지 45개는 같은 방식으로 만들어요.

```python
# ---- stage 5-4, the living room (seeds 8200-8399: each sound's noise its own, the others' untouched) ----
# a clamped-free steel tine (a music box's comb): its bending modes at 1, 6.27, 17.55 and 34.39 times the first
TINE = [(1.0, 1.0, 0.55), (6.267, 0.22, 0.09), (17.547, 0.06, 0.025), (34.39, 0.02, 0.01)]
def tine(seed, m, g, d=0.0):
    """a music box's tine plucked by a pin of the drum: the pin's tick, the steel ringing (the box's wood under it)"""
    f = NOTE(m)
    return [NO(seed, 0.003, 'highpass', 6500, 5000, 0.8, 0.35 * g, d), struck(f, TINE, 0.9, 0.5 * g, d, 0.0006),
            struck(1.0, [(f * 0.5, 0.25, 0.06), (380.0, 0.2, 0.03)], 0.12, 0.25 * g, d, 0.002)]
def euler(seed, dur=1.6, f0=18.0, f1=90.0, g=1.0):
    """a top settling (Euler's disk): its rim rolling round faster and faster as it lies down (f0 -> f1 a second), each turn a
    tick of the rim on the floor and the steel ringing, louder then gone at once as it comes to rest"""
    out = []; t = 0.0; ph = 0.0; k = 0
    while t < dur:
        f = f0 * (f1 / f0) ** (t / dur); ph += f / 1000.0; t += 0.001
        if ph >= 1.0:
            ph -= 1.0; a = g * (0.25 + 0.75 * t / dur)
            out.append(NO(seed + k % 6, 0.003, 'bandpass', 3200, 2600, 1.5, 0.4 * a, t)); k += 1
    out.append(struck(1240.0, [(1.0, 1.0, 0.5), (2.32, 0.4, 0.25), (4.25, 0.15, 0.1)], dur + 0.4, 0.06 * g, 0.0, 0.3))
    out.append(NO(seed + 6, 0.02, 'lowpass', 900, 200, 0.8, 0.5 * g, dur))   # (the last slap as it lies flat)
    return out
def rundown(seed, g=1.0):
    """a music box running down (the ballerina felled, 6.9): the drum turning slower and slower, so the notes come further
    apart; the tines are steel, so each keeps its pitch; at the end a pin stops against a tine and only half plucks it"""
    out = []; d = 0.0
    for k, (m, gap) in enumerate([(86, 0.36), (95, 0.42), (93, 0.5), (91, 0.62), (86, 0.8), (88, 1.05)]):
        out += tine(seed + k, m, g * (1.0 - 0.07 * k), d); d += gap
    f = NOTE(96)   # (the last: C7, half plucked, the pin resting on the tine buzzes a moment and stops it)
    out += [NO(seed + 7, 0.003, 'highpass', 6000, 4500, 0.8, 0.2 * g, d), struck(f, [(1.0, 1.0, 0.09), (6.267, 0.2, 0.02)], 0.25, 0.2 * g, d, 0.0006),
            T('square', f * 0.5, f * 0.5, 0.05, 0.03 * g, d + 0.01)]
    return out
LIVING = {
    # the beat a warning counts down (LivingFx.telegraph): the clock's escapement and a small bell at D6, in the waltz's key
    'toy_lv_warn_tick': lambda: [NO(8200, 0.004, 'highpass', 5200, 3800, 0.8, 0.5), struck(NOTE(86), [(1.0, 1.0, 0.05), (2.76, 0.25, 0.02)], 0.12, 0.18, 0.0, 0.0008),
                                 NO(8201, 0.012, 'bandpass', 2400, 1600, 2.0, 0.25, 0.002)],
    # the record skipping (the matryoshka's shell broken: the boss set jumps a bar, 7.6): the stylus kicked across the groove,
    # the tone arm's thump, the groove's dust
    'toy_lv_skip': lambda: [swept(8202, 0.09, 'bandpass', 1.2, lambda t: 5200 - 40000 * t, lambda t: 0.5 * math.exp(-t / 0.03)),
                            NO(8203, 0.05, 'lowpass', 400, 90, 0.8, 0.6, 0.015)] + crackle(8204, 0.4, 40, 0.18, 0.02, 3800),
    # the roly-poly's chime ball (it rings each time it rocks), two takes a third apart (G5, B5)
    'toy_tumb_bell': lambda: [struck(NOTE(79), SMALL_BELL, 1.1, 0.45, 0.0, 0.002), NO(8210, 0.008, 'bandpass', 3000, 2200, 1.5, 0.2),
                              struck(1.0, [(290.0, 1.0, 0.04), (760.0, 0.4, 0.02)], 0.1, 0.25, 0.004, 0.002)],
    'toy_tumb_bell__1': lambda: [struck(NOTE(83), SMALL_BELL, 1.1, 0.42, 0.0, 0.002), NO(8211, 0.008, 'bandpass', 3200, 2300, 1.5, 0.2),
                                 struck(1.0, [(300.0, 1.0, 0.04), (790.0, 0.4, 0.02)], 0.1, 0.25, 0.004, 0.002)],
    # the jack-in-the-box's tune, a tine at D5 (LivingFx.sfx pitches it to each note of the motif: 7.3 / 6.4)
    'toy_jack_tine': lambda: tine(8220, 74, 1.0),
    # the lid flying open: the latch's snap and the lid's knock on its hinge (the spring is toy_jack_boing, at the same moment)
    'toy_jack_pop': lambda: [NO(8221, 0.005, 'highpass', 5000, 3500, 0.8, 0.7), struck(1.0, [(520.0, 1.0, 0.03), (1340.0, 0.5, 0.015)], 0.08, 0.5, 0.002, 0.001),
                             NO(8222, 0.03, 'lowpass', 900, 250, 0.8, 0.35, 0.004)],
    # the jack on his spring: a coil spring's boing, its pitch sliding down as it settles, a buzz of the coils touching
    'toy_jack_boing': lambda: [T('sine', 420, 150, 0.45, 0.35), T('sine', 840, 310, 0.3, 0.08), T('triangle', 210, 95, 0.5, 0.18, 0.005),
                               swept(8223, 0.3, 'bandpass', 3.0, lambda t: 2300 - 2500 * t, lambda t: 0.06 * math.exp(-t / 0.08) * (1.0 + math.sin(t * 2 * math.pi * 38.0)))],
    # the spinning top lying down at last (it falls on its side: then it can be shot apart, 6.5)
    'toy_top_euler': lambda: euler(8232, 1.6, 18.0, 90.0, 2.5),
    # paper wings: a flock of folded cranes taking off (a dry rustle, crinkles)
    'toy_crane_rustle': lambda: [swept(8240, 0.5, 'bandpass', 0.8, lambda t: 2600 + 900 * math.sin(t * 31.0), lambda t: 0.22 * min(1.0, t / 0.05) * math.exp(-t / 0.22))]
                                + crackle(8241, 0.45, 70, 0.3, 0.0, 3000),
    # the nutcracker's cork gun: the cork's pop (a low thup falling), the air after it, the string snapping it back
    'toy_nut_cork_pop': lambda: [T('sine', 380, 120, 0.06, 0.7), NO(8250, 0.01, 'bandpass', 1400, 700, 1.2, 0.8), NO(8251, 0.12, 'highpass', 3500, 2500, 0.7, 0.15, 0.008),
                                 struck(1.0, [(1900.0, 1.0, 0.01)], 0.03, 0.15, 0.09, 0.001)],
    # the ballerina's box running down (6.9)
    'toy_bal_rundown': lambda: rundown(8282, 1.0),
    # the matryoshka's halves meeting (her entrance, 6.11): two big lacquered wooden shells, hollow, the air in them thumping
    'toy_mat_clunk': lambda: [NO(8310, 0.01, 'bandpass', 1800, 1100, 1.0, 0.6), struck(1.0, [(180.0, 1.0, 0.09), (410.0, 0.6, 0.05), (770.0, 0.35, 0.025), (1250.0, 0.2, 0.012)], 0.3, 0.6, 0.0, 0.0015),
                              T('sine', 110, 72, 0.22, 0.45), NO(8311, 0.08, 'lowpass', 600, 150, 0.8, 0.35, 0.006)],
    # a porcelain figure struck (the ballerina, the shells' painted faces): a bright clink, its high partials far apart
    'toy_lv_hit_porcelain': lambda: [NO(8334, 0.004, 'highpass', 7000, 5000, 0.8, 0.5), struck(1.0, [(2900.0, 1.0, 0.06), (5230.0, 0.5, 0.035), (7650.0, 0.25, 0.02)], 0.2, 0.35, 0.0, 0.0005)],
}
SOUNDS.update(LIVING)
```

이 덩어리를 `make_sounds.py`의 사본에 넣어 이 13개만 만들어 봤어요(사본은 바깥 폴더에 쓰도록만 바꿈). 파이썬을 켜는 시간까지 0.66초에 만들어졌고, 두 번 만들어도 바이트가 같았어요(13개의 md5가 같음). 결과는 이래요.

| 이름 | 길이 | 꼭대기 | RMS | 크기 |
| --- | --- | --- | --- | --- |
| `toy_lv_warn_tick` | 0.120 s | 0.11 | 0.016 | 5,336 B |
| `toy_lv_skip` | 0.384 s | 0.09 | 0.008 | 17,000 B |
| `toy_lv_hit_porcelain` | 0.200 s | 0.14 | 0.028 | 8,864 B |
| `toy_tumb_bell` / `__1` | 1.100 s | 0.18 / 0.18 | 0.022 / 0.021 | 48,554 B씩 |
| `toy_jack_tine` | 0.900 s | 0.17 | 0.052 | 39,734 B |
| `toy_jack_pop` | 0.082 s | 0.18 | 0.042 | 3,660 B |
| `toy_jack_boing` | 0.505 s | 0.12 | 0.020 | 22,314 B |
| `toy_top_euler` | 2.000 s | 0.09 | 0.008 | 88,244 B |
| `toy_crane_rustle` | 0.500 s | 0.06 | 0.008 | 22,094 B |
| `toy_nut_cork_pop` | 0.128 s | 0.11 | 0.018 | 5,688 B |
| `toy_bal_rundown` | 4.000 s | 0.21 | 0.051 | 176,442 B |
| `toy_mat_clunk` | 0.300 s | 0.25 | 0.051 | 13,274 B |

견줄 것(지금 있는 장난감 소리, 같은 방법으로 잼): `toy_cat_knock` 꼭대기 0.27·RMS 0.032, `toy_pillow` 0.13·0.017, `toy_xtick` 0.09·0.007, `toy_din` 0.05·0.003, `toy_shatter` 0.30·0.017. 새 소리가 같은 크기의 범위에 있어요. 나머지 45개도 이 범위(0.05~0.30)에 두고, 자주 나는 소리일수록 작게 둬요.

**처음 넣을 때 조심할 것.** `crackle()`은 층 하나가 아니라 층의 목록을 돌려줘요. 목록 안에 넣지 말고 `[...] + crackle(...)`로 이어 붙여요(이 문서를 쓰며 처음에 이것을 틀려서 `ValueError: too many values to unpack`이 났어요).

### 8.4 소리 내는 곳

```gdscript
## SPEC — LivingFx.sfx: every sound of this stage goes through here (never Snd.play: it draws its take and pitch from the
## game's random numbers, so a new sound would move every fight after it)
const TUNED := ["toy_lv_warn_tick", "toy_lv_key", "toy_jack_tine", "toy_bal_rundown", "toy_tumb_bell"]   # in the waltz's key: no jitter
static var _frame := -1
static var _count := {}
static func sfx(name: String, gain := 1.0, at = null, pitch := -1.0) -> void:
	var n := Snd.takes(name).size()
	if n == 0: return
	var f := Engine.get_process_frames()
	if f != _frame: _frame = f; _count.clear()
	_count[name] = int(_count.get(name, 0)) + 1
	if _count[name] > Snd.PER_FRAME: return   # (Snd.toy counts each take's file apart: so the takes together, here)
	var k := LivingFoes.fx_rng.randi() % n
	var p := pitch if pitch > 0.0 else (1.0 if TUNED.has(name) else LivingFoes.fx_rng.randf_range(0.96, 1.04))
	Snd.toy(name if k == 0 else "%s__%d" % [name, k], gain, at, p)
```

- `Snd.toy(name, gain, at, pitch)`(`scripts/snd.gd`)는 그 이름의 첫 테이크를 `Master` 버스로 내고, 게임의 난수를 하나도 뽑지 않아요. 거리 `d`만큼 `clampf(1.6 / (1 + 0.09 d), 0.04, 1)`배로 작아져요. 그래서 테이크는 `이름__k`를 이름으로 넘겨요.
- 한 프레임에 같은 소리는 3개까지예요(`Snd.PER_FRAME`). `Snd.toy`는 파일 이름마다 세니, 테이크를 합쳐 세는 일은 `sfx()`가 해요.
- 시험이 소리를 셀 때(`Snd.keep_log`, `Snd.played`)는 이름이 `이름__k`로 남으니 `begins_with(이름)`으로 세요(베개의 시험이 그렇게 해요: `run.gd`의 `toy_pillow`).
- 고리 소리(`toy_lv_turntable`, `toy_lv_airship_prop`, `toy_top_whine`, `toy_mat_spin`)는 `Snd.loop(name, gain)`으로 내요. 처음 부를 때 파일 전체를 고리로 만들어 `Mix` 버스에서 틀고, 다시 부르면 크기만 바꾸고, 0을 주면 멈춰요. 자리가 없는 소리라서 크기를 거리와 상태로 정해 매 프레임 불러요. 팽이가 여럿이면 가장 가까운 것 하나만 고리로 내요. 판이 끝나거나 일시정지하면 모두 0으로 불러 멈춰요.
- 깜짝 상자의 선율: `sfx("toy_jack_tine", g, at, pow(2.0, (midi + 12 - 74) / 12.0))`(6.4의 `MOTIF`). 걸림(`jam`)일 때는 그 음을 반음 낮게.
- 피아노 건반: `sfx("toy_lv_key", g, at, pow(2.0, (midi - 67) / 12.0))`. 왼쪽부터 i번째 흰 건반의 `midi`는 `PIANO.scale[i * 11 / 52]`(3.5: G3 55 ~ G5 79, G장조 안의 열한 음)이라 무엇을 밟아도 왈츠와 어울려요.

### 8.5 섞기

| 무리 | 크기(`gain`) | 까닭 |
| --- | --- | --- |
| 예고 틱 | 0.55 | 들려야 하지만 음악 위로 튀면 안 돼요. 음악의 박과 같은 자리라서 작아도 들려요 |
| 적의 큰 공격(내려찍기, 펑, 일제 사격, 굴러옴) | 0.9~1.0 | 피해가 큰 것일수록 커요 |
| 맞힘(`toy_lv_hit_*`) | 0.6 | 자주 나요 |
| 부서짐(쓰러짐) | 0.8~1.0 | 보상의 소리 |
| 방의 소리(벽난로, 축음기, 비행선) | 0.25~0.4 | 바탕(ambience). 한 번 나는 소리(장작의 탁)는 4초 넘게 띄워요 |

- 음악은 장난감 소리 아래에 있어요. 행진곡은 `GAIN` 0.25에서 장난감 총소리보다 7 dB쯤 아래예요(`music.gd`의 주석). 왈츠의 `L_GAIN` 0.28은 그보다 1 dB쯤 커요(20 · log10(0.28 / 0.25) ≈ 0.98 dB). 축음기 소리가 방의 주인공이라서예요.
- 행진곡은 6 m 안의 폭발에 테이프가 늘어나듯 잠깐 낮아져요(`Music.blast`, `TAPE`). 왈츠는 그러지 않아요. `blast()`는 `what`이 `march`나 `leadin`일 때만 움직이니 손대지 않아도 돼요. 왈츠의 높이가 바뀌는 것은 레코드가 튈 때(7.6)와 클리어 때(`L_SLOW`, 7.6)뿐이에요.
- 큰 소리에 음악을 낮추지도(덕킹) 않아요. 박 위에 떨어지는 공격의 소리와 음악이 함께 들리는 것이 이 스테이지의 맛이에요.

### 8.6 크기와 문서

- 어림: 58개 이름, 89개 파일, 합쳐 43.6초 → WAV로 **약 1.93 MB**(22,050 Hz × 2바이트). 한도 2.2 MB(5.2).
- 다 만든 뒤 `python3 tools/make_sounds.py <새 이름들>`, 그다음 `godot --headless --path godot --import`(R11).
- `godot/AUDIO.md`: 절을 하나 더해요. 제목은 지금의 절들처럼 "1.90.0의 거실 소리 (새것 58개)"이고, 표의 열도 같아요(`| 이름 | 나는 때 | 만든 법 | 씨앗 | 길이 | 파일 크기 |`). 맨 위 "소리를 만드는 방법"의 **음악** 줄에 `tools/make_living_music.py`(스테이지 5-4)를, **파일** 줄에 새 WAV 89개를 더해요.
- `godot/README.md`: "옮긴 것" 절의 스테이지 5 배경 음악 줄(`tools/make_music.py` → `music/`) 아래에 거실의 왈츠(7장)를 적고, "만들기와 시험"의 명령 목록에 `python3 tools/make_living_music.py`와 `python3 tools/check_living_music.py`를 더해요.
- 시험: `run.gd`의 "every toy sound exists"는 최종 검사(`final_check`)예요. 그 목록에 더하지 말고, 거실 시험(`_living()`, 11장)에 평소 검사 `check("every living-room sound exists: 58 names, 89 files", ...)`를 새로 넣어요(CLAUDE.md: 새 검사는 평소 시험에).

## 9. 화면

이 판에서 새로 보이는 화면은 다섯이에요: 메인메뉴의 작전 판에 놓일 자리, 도감 카드 아홉, 처음 만난 적 카드, 작전 지도(전술 지도)의 범례, 그리고 싸우는 동안의 **대모의 체력 띠**와 **박자 진자**. 모두 `CLAUDE.md`의 터치 화면 규칙(누르는 것 44 px, 글자 11 px, 다섯 크기 확인)을 따라요.

### 9.1 작전 판

메인메뉴의 스테이지 지도는 칸으로 된 판이에요(`ui.gd`의 `NODE_AT`, `TRACKS`). 1.89.0의 판은 이렇게 생겼어요(열, 행):

```text
         0       1       2       3       4       5
row 0    1 ───── 2 ───── 3 ───── 4-1 ─── 5 ───── 6-1
         │               │       │       │       │
row 1    1-1             3-1     4-2     5-1     │
         │               │       │       │       │
row 2    1-2             3-2     4-3     5-2     6-2
                                         │       │  ╲
row 3                            [5-4] ─ 5-3     6-3  ╲
                                                       ╲
row 4                            6-B ─────────── 6-A ───┘
```

`[3, 3]`이 비어 있어요. 5-4를 거기 두면 판이 여섯째 행으로 늘지 않고(`board_rows()`가 5 그대로), 6-A `[4, 4]`와 6-B `[3, 4]`도 자리를 옮기지 않아요. 5-3에서 왼쪽으로 한 칸 가는 선로 `[19, 20]`이 생겨요.

```gdscript
## SPEC — ui.gd (1.89.0: NOTE :10~19, NODE_AT :29, TRACKS :30, BUILT :31, STAGE_TIP :2992)
# NOTE[20] and STAGE_TIP[20]: the lines of 2.4, as they are
const NODE_AT := {..., 19: [4, 3], 20: [3, 3], ...}   # 1.90.0: 5-4 left of 5-3, in 4-3's column under it: still five rows,
                                                     # 6-A [4, 4] and 6-B [3, 4] stay where they are
const TRACKS := [..., [18, 19], [19, 20], ...]       # the track runs left along row 3
const BUILT := [..., 19, 20]
```

- 4-3 `[3, 2]` 바로 아래에 5-4가 오지만 둘을 잇는 선로는 없어요. 선로는 `TRACKS`에 적힌 것만 그려요(지금 코드 그대로).
- 판의 칸 크기는 스테이지 수에서 계산돼요(1.88.0의 시험이 `STAGE_ORDER.size()`로 셈). 스테이지가 스무 개가 되어도 다섯 크기에서 칸이 44 px 아래로 줄지 않는지 그림으로 확인해요(11.6의 U-01).

### 9.2 도감

`codex.gd`의 도감은 숫자를 표에서 읽어요. 이 판도 그래요: **카드의 숫자는 상수에서 읽고, 손으로 두 번 적지 않아요.**

```gdscript
## SPEC — codex.gd (1.89.0: CHIPS :9, the toy helper :94~95, the toy cards :148~153)
const CHIPS := [..., ["5-3", "5-3"], ["5-4", "5-4"], ["6-1", "6-1"], ...]

## the toy helper stays as it is: {"st": ["5", "5-1", "5-2", "5-3"], name, hp, speed, pay} then e.merge(o, true),
## so each new card passes "st": ["5-4"] and the merge puts it over the old four's list (the old four's cards do not change)

## one more helper in LivingFoes, so a card never types a multiplier twice
static func part_mult(type: String, id: String) -> float   # the PARTS row's "mult" of that kind (matryoshka: of shell 1)
```

6장에는 표나 주석에만 적은 숫자가 몇 있어요. 적의 AI와 카드가 같은 값을 읽게 상수로 두어요:

```gdscript
## SPEC — the numbers 6.3~6.11 gave only in a table or a comment, as constants (the AI and the card both read these)
# KsTumbler (6.3's table)
const BUTT := {"reach": 3.5, "cone": 50.0, "lean": 36.0, "wind_beats": 2, "dmg": 45.0, "kb": 8.0}
const SLAM := {"near": 3.5, "far": 9.0, "stay_bars": 4, "swings": [12.0, 24.0, 40.0], "r": 6.0, "dmg": 25.0}
const ROLL := {"step": 0.9, "dmg": 10.0, "kb": 4.0}
# KsJackbox: the box's multiplier while jammed (6.4's PARTS comment)
const JAM_MULT := 0.6
# KsSpintop: any hit while it wobbles (S under S_GUARD, 6.5)
const WOBBLE_MULT := 1.6
# KsOrigami: a flame hit (6.6)
const FIRE_MULT := 4.0
# KsBallerina: three key hits wind her down (6.9: aura off, no glint)
const WOUND := {"bars": 4, "mult": 2.0}
# KsBubblefrog: with its tank burst it only slaps with its tongue (6.10)
const TONGUE := {"dmg": 20.0, "reach": 1.5, "wind": 0.75}
# KsMatryoshka: she wakes on the first of these, or at SEVEN_AT (4.8; 6.11)
const WAKE := {"kills": 50, "hits": 3, "near": 12.0}
```

카드 아홉(브릭 카드 다음, 엘프 카드 앞). `pm`은 `LivingFoes.part_mult`, `pct`·`num`·`ms`·`n`은 `codex.gd`에 이미 있는 것이에요.

```gdscript
## SPEC — codex.gd: the nine cards. Korean as shown; every number from a constant
var pm := func(t: String, id: String) -> String: return "×" + num(LivingFoes.part_mult(t, id))
toy.call("tumbler", {"st": ["5-4"], "arms": "박치기 · 내려찍기 · 구르는 몸",
	"dmg": "박치기 " + num(KsTumbler.BUTT.dmg) + " + 밀쳐냄 · 내려찍기 " + num(KsTumbler.SLAM.dmg) + " (반경 " + num(KsTumbler.SLAM.r) + " m, 뛰면 피함) · 구르는 몸에 닿으면 " + num(KsTumbler.ROLL.dmg),
	"trait": "10개 · 쓰러지지 않음: 몸통과 머리 " + pm.call("tumbler", "body") + " · 밑동 " + pm.call("tumbler", "base") + " (" + num(rad_to_deg(KsTumbler.BARE)) + "° 넘게 기울어 나를 볼 때만)",
	"skill": "총알이 몸을 밀어 흔듦 · 흔들리는 박자에 맞춰 쏘면 공명해 크게 기욺 · " + num(KsTumbler.BUTT.reach) + " m 안이면 두 박 젖혔다가 첫 박에 박치기 · 멀리서 " + str(KsTumbler.SLAM.stay_bars) + "마디 머물면 세 번 흔들어 내려찍기 · 물에 맞으면 더 오래 흔들림"}),
toy.call("jackbox", {"st": ["5-4"], "speed": "제자리", "arms": "가위 팔 끝의 권투 장갑",
	"dmg": "장갑 " + num(KsJackbox.PUNCH) + " + 밀쳐냄 (" + num(KsJackbox.POP_REACH) + " m까지)",
	"trait": "8개 · 닫힌 상자 " + pm.call("jackbox", "box") + " · 튀어나온 광대 머리 " + pm.call("jackbox", "head"),
	"skill": "보이면 손잡이를 " + str(KsJackbox.CRANK_BARS) + "마디 돌리며 왈츠 첫 다섯 음을 연주하고, 다음 첫 박에 튀어나옴 · 돌리는 동안 손잡이를 " + str(KsJackbox.JAM_HITS) + "번 맞히면 음이 틀리며  + str(KsJackbox.JAM_BARS) + "마디 걸림 (그동안 상자 ×" + num(KsJackbox.JAM_MULT) + ")"}),
toy.call("spintop", {"st": ["5-4"], "arms": "몸통 박치기",
	"dmg": "돌진 " + num(KsSpintop.DASH_HIT) + " + 밀쳐냄 (" + ms(KsSpintop.DASH) + ")",
	"trait": "14개 · 회전이 방패: " + num(KsSpintop.S_GUARD) + " 이상이면 고리에 맞은 총알이 튕김 · 위에서 쏘면 스티커 " + pm.call("spintop", "sticker") + " · 비틀거리면 어디든 ×" + num(KsSpintop.WOBBLE_MULT),
	"skill": "회전은 저절로 줄고 경기장 그릇 안에서 다시 참 · 팽이끼리 부딪히면 둘 다 " + num(KsSpintop.CLASH) + "씩 잃고 튕겨남 · 물에 맞으면 크게 느려짐"}),
toy.call("origami", {"st": ["5-4"], "speed": ms(KsOrigami.CRUISE) + " · 내리꽂기 " + ms(KsOrigami.DIVE), "arms": "부리",
	"dmg": "내리꽂기 " + num(KsOrigami.DIVE_HIT),
	"trait": "24마리, " + str(KsOrigami.FLOCK) + "마리씩 무리 · 한 발이면 펼쳐져 떨어짐 · 창가의 천 마리 학 줄 사이에 숨어 있음",
	"skill": "V자로 날다가 금빛 선을 긋고 박자에 맞춰 내리꽂음 · 빗나가면 부리가 " + str(KsOrigami.STUCK_BARS) + "마디 박혀 퍼덕임 · 불에 " + num(KsOrigami.FIRE_MULT) + "배, 물에 젖으면 날지 못함"}),
toy.call("nutcracker", {"st": ["5-4"], "hp": "북 " + n(KsNutcracker.ROLES.drum.hp) + " · 근위병 " + n(KsNutcracker.ROLES.guard.hp) + " · 총병 " + n(KsNutcracker.ROLES.musket.hp),
	"speed": ms(KsNutcracker.MARCH) + " (첫 박마다 한 걸음)", "arms": "줄 달린 코르크 총 · 긴 칼 · 턱",
	"dmg": "코르크 " + num(KsNutcracker.CORK.dmg) + " (" + num(KsNutcracker.CORK.range) + " m) · 찌르기 " + num(KsNutcracker.LUNGE.dmg) + " · 물기 " + num(KsNutcracker.CHOMP.dmg),
	"trait": "18명, 여섯이 한 분대 (북 1 · 근위병 2 · 총병 3) · 한 분대는 벽난로 선반 위 · 근위병의 칼은 1·2박에 앞을 막음",
	"skill": "발을 맞춰 행진 · 북이 한 마디를 울리면 다음 첫 박에 총병이 한꺼번에 쏨 · 북 치는 병사가 쓰러지면 분대가 박자를 잃음 (따로 쏘고 조준이 흐트러짐)"}),
toy.call("marionette", {"st": ["5-4"], "arms": "떨어지기 · 팔 돌리기 · 나무 공",
	"dmg": "떨어지기 " + num(KsMarionette.DROP.dmg) + " · 팔 돌리기 박마다 " + num(KsMarionette.WHIRL.dmg) + " · 공 " + num(KsMarionette.JUGGLE.dmg),
	"trait": "8개 · 천장 레일의 조종대에 줄 " + str(KsMarionette.STRINGS.size()) + "개로 매달림 · 줄은 한 발에 끊김 · 몸통 " + pm.call("marionette", "body"),
	"skill": "줄을 한꺼번에 풀어 내 위로 떨어짐 · 끊긴 줄마다 할 수 있는 것이 줄어듦 (손: 공 하나씩, 머리: 조준이 빗나감, 발: 떨어질 자리가 흔들림) · 다섯을 다 끊으면 무너짐"}),
toy.call("ballerina", {"st": ["5-4"], "speed": "제자리 (오르골 상자 위)", "arms": "거울 번쩍임",
	"dmg": "없음 · 거울에 비친 해가 " + num(KsBallerina.GLINT.blind) + "초 동안 눈을 가림 (" + num(KsBallerina.GLINT.cone) + "° 안에서 볼 때만)",
	"trait": "5개 · 그녀가 곧 음악: 가장 가까운 발레리나와의 거리로 오르골 소리가 커짐 · 마지막 하나가 쓰러지면 오르골 소리가 그 판 내내 사라짐",
	"skill": num(KsBallerina.AURA_R) + " m 안의 적을 빠르게 함 · 짧은 사이에 많이 맞으면 뚜껑을 닫음 · 태엽 열쇠를 " + str(KsBallerina.KEY_HITS) + "번 맞히면 " + str(KsBallerina.WOUND.bars) + "마디 동안 멈추고 " + num(KsBallerina.WOUND.mult) + "배로 아픔"}),
toy.call("bubblefrog", {"st": ["5-4"], "speed": "한 마디에 한 번 뜀", "arms": "비눗방울 · 큰 방울 · 혀",
	"dmg": "방울 " + num(KsBubblefrog.FAN.dmg) + " × " + str(KsBubblefrog.FAN.n) + " · 큰 방울에 갇히면 떠오름 (총 " + str(KsBubblefrog.TRAP.shots) + "발로 터뜨림) · 통이 터지면 혀 " + num(KsBubblefrog.TONGUE.dmg),
	"trait": "12개 · 울음주머니 " + pm.call("bubblefrog", "sac") + " (부풀 때) · 등의 비눗물 통은 " + num(KsBubblefrog.TANK_HP) + " 맞으면 터짐",
	"skill": "첫 박에 뛰고 작은 방울을 부채꼴로 · 목이 두 박 부푼 뒤 첫 박에 큰 방울 · 갇혀 떠오른 사람은 떨어질 때 다침"}),
toy.call("matryoshka", {"st": ["5-4"], "boss": 2, "hp": n(ToyFoes.TOYS.matryoshka.hp) + " (껍데기 다섯: " + ", ".join(KsMatryoshka.SHELLS.map(func(v): return n(v))) + ")",
	"arms": "내려찍기 · 구르기 · 꽃 부메랑 · 회전 · 야바위 · 도망",
	"dmg": "내려찍기 " + num(KsMatryoshka.SLAM.dmg) + " (반경 " + num(KsMatryoshka.SLAM.r) + " m, 뛰면 피함) · 구르기 " + num(KsMatryoshka.ROLL.dmg) + " · 꽃 " + num(KsMatryoshka.FLOWERS.dmg) + " × " + str(KsMatryoshka.FLOWERS.n),
	"trait": "중간보스 · 괘종시계 곁에서 잠듦 · 적 " + str(KsMatryoshka.WAKE.kills) + "개를 쓰러뜨리거나, 그녀를 " + str(KsMatryoshka.WAKE.hits) + "번 맞히거나, " + num(KsMatryoshka.WAKE.near) + " m 안에 들어가거나, 일곱 시 종이 울리면 깨어남 · 깨진 껍데기는 방에 남아 엄폐물이 됨",
	"skill": "껍데기마다 싸우는 법이 다름: 1 뛰어 내려찍기와 구르기 · 2 꽃 부메랑 · 3 팽이처럼 돌며 총알 튕기기, 그다음 어지러움 · 4 넷으로 나뉘어 섞임 (진짜는 고양이를 안고 자장가를 흥얼거림) · 5 금빛 아기가 가구 밑으로 도망"}),
```

- `"pay"`는 도우미가 `TOYS[t].money`로 채워요(6.2의 표). 대모의 카드에 `"boss": 2`가 있으면 도감 화면이 "중간보스"라고 적어요(1.89.0의 `ui.gd:1680~1688` 그대로).
- 도감의 카드는 1.89.0에 58장이고, 이 판에서 **67장**이 돼요. 그 수를 지키는 검사는 최종 검사예요(11.7).
- 칩이 하나 늘어 19개가 돼요. 칩 줄이 휴대폰에서 넘치면 지금 코드가 하는 대로(가로로 밀기) 두고, 다섯 크기 그림에서 "5-4" 칩이 44 px 이상인지 봐요(U-02).

### 9.3 처음 만난 적 카드

1.74.0부터 사람 적을 처음 만나면 조준점 아래에 한 줄이 떠요(`main.gd`의 `FIRST_MET`, `first_met_line`, 본 것은 저장의 `seen`에 "foe_" + 종류). 그 표에는 아홉 줄이 있고, **그 수를 지키는 최종 검사**(`run.gd:10839`, `FIRST_MET.size() == 9`)가 있어요. 그래서 거실의 아홉 줄은 그 표에 넣지 않고 `LivingFoes`의 표에 따로 둬요. 최종 검사는 그대로 통과해요.

```gdscript
## SPEC — LivingFoes.FIRST_MET: the one thing to know, once per player (the game's own 합니다 tone, at most 40 characters)
const FIRST_MET := {
	"tumbler": "오뚝이 · 몸통은 거의 안 아픕니다 · 기울어 드러난 밑동을 쏘세요",
	"jackbox": "깜짝 상자 · 다섯 음을 다 연주하면 튀어나옵니다",
	"spintop": "배틀 팽이 · 빨리 돌면 총알이 튕깁니다 · 위에서 쏘세요",
	"origami": "종이학 · 금빛 선을 따라 내리꽂습니다 · 옆으로 비키세요",
	"nutcracker": "호두까기 인형 · 북 치는 병사부터 쓰러뜨리세요",
	"marionette": "꼭두각시 곡예사 · 줄 다섯을 끊으면 무너집니다",
	"ballerina": "오르골 발레리나 · 오르골 소리를 따라가세요 · 태엽 열쇠가 약점",
	"bubblefrog": "비눗방울 개구리 · 목이 부풀 때 울음주머니를 쏘세요",
	"matryoshka": "마트료시카 대모 · 껍데기 다섯 · 진짜는 자장가를 흥얼거립니다",
}

## SPEC — main.gd first_met_line (1.89.0 :840~843): one branch at the top; the men's table and its nine stay as they are
static func first_met_line(e: Enemies.Foe, team: bool) -> String:
	if LivingFoes.owns(e.type):   # 1.90.0: the living room's nine, from their own table (seen "foe_" + its type)
		if team or not LivingFoes.FIRST_MET.has(e.type) or seen("foe_" + e.type): return ""
		mark_seen("foe_" + e.type); return "처음 보는 적 · " + str(LivingFoes.FIRST_MET[e.type])
	...   # (as it is)
```

- 언제 뜨나요: 사람 적은 `enemies.gd:1063`에서 처음 나를 보고 싸움에 들어갈 때 `first_met`를 불러요. 거실의 적은 `LivingFoes`의 상태 틀(6.1.5)이 `idle → alert`로 넘어갈 때 `tf.enemies.first_met.call(e)`를 불러요(`is_valid()`를 먼저 봐요). 대모는 등장의 제목 카드가 사라진 다음 마디에 불러요(제목 카드와 겹치지 않게).
- 한 번에 하나: `hint`는 하나만 보여요. 두 종류를 같은 프레임에 처음 만나면 하나는 다음 기회(그 종류의 다음 `alert`)로 미뤄져요. 그래도 괜찮아요: `seen`은 보여 준 것만 적어요.
- 팀 모드에서는 뜨지 않아요(`team`). 거실에는 팀 모드가 없어서(`ToyMatch.offered`는 9만) 늘 떠요.

### 9.4 작전 지도(전술 지도)

```gdscript
## SPEC — tacmap.gd (1.89.0: THEME :8~, KINDS :32~, the train's rail :218, names_of :389)
THEME[20] = {"bg": "2a2220", "grid": [250, 230, 205, 0.06], "block": "6b5240", "blockHi": "a07a58", "wall": "d8c3a0", "label": "거실"}
	# (1.90.0: the walnut, the oak and the plaster at dusk)
KINDS[20] = [["tumbler", "f07a1e", "오뚝이"], ["jackbox", "f2c230", "깜짝 상자"], ["spintop", "3ec7c0", "배틀 팽이"],
	["origami", "9fd3f0", "종이학"], ["nutcracker", "4f7ff0", "호두까기 인형"], ["marionette", "c08a5a", "꼭두각시 곡예사"],
	["ballerina", "f3a6c0", "오르골 발레리나"], ["bubblefrog", "a6e22e", "비눗방울 개구리"], ["matryoshka", "ff5260", "마트료시카 대모"]]
# the airship's path: a dotted loop (dash 6, gap 6) in the wall colour, its gondola a small ellipse where it is now;
# names_of(20) -> ToyLiving.NAMES
```

- 색은 2.3의 몸 색에서 왔고, 어두운 바탕에서 서로 구별되게 조금 밝혔어요(호두까기 인형의 파랑, 대모의 빨강). 색만으로 구별하지 않아요: 범례에 이름이 있고, 지도의 핀 모양이 종류마다 달라요(대모는 큰 왕관 핀).
- 범례가 아홉 줄이라 다른 방(넷)보다 길어요. 범례 칸이 넘치면 두 열로 나누고(스킬 9b: 개수에서 배치를 계산), 다섯 크기 그림으로 확인해요(U-04).

### 9.5 대모의 체력 띠

장난감 판의 HUD는 `ToyHud`(`toyhud.gd`)가 그려요. 다른 판의 보스 줄(`hud.gd:386~392`, "보스 · 이름"과 7 px 막대)은 장난감 판에서 쓰지 않아요. 그래서 대모의 띠를 `ToyHud`에 새로 그려요. 스킬의 9c("잃은 칸이 번쩍이고 0.3초 머문 뒤 빠짐", "칸으로 나뉜 띠")와 2절의 "상태는 그것이 바꾸는 물건 위에"를 따라요.

```gdscript
## SPEC — toyhud.gd: the matryoshka's bar (game.mid: populate set it, her TOYS row has "mid": true)
## where: under the top group's time sticker, in the top group's own coordinates (so it scales with top_k):
##   Rect2(-150, 112, 300, 30) at top_k (desktop 1.0 / 0.85; touch 0.8 -> 240 x 24 on a phone)
## layout() gains "boss": that rect in screen pixels (tests read it)
const BOSS_W := 300.0
const BOSS_H := 30.0
const BOSS_Y := 112.0
const GHOST_HOLD := 0.3       # the lost chunk flashes, holds 0.3 s, then drains (ghost)
const GHOST_DRAIN := 0.45     # s for the ghost to drain to the new value
const IN_TIME := 0.25         # it slides down from under the top group with a small overshoot when she wakes

func draw_boss(ci, g: Game) -> void:
	# shown from the end of her entrance's title card (6.11 ENTRANCE row 3) until she dies or the stage ends; hidden while a
	# banner shows (it slides up behind the top group and back: a banner moves other top-centre things aside, the skill's 9b)
	# five segments, each as wide as its shell's share of 4,900 (1800, 1300, 900, 600, 300): the broken shells cracked and grey,
	# the current one filled in her crimson (c0242c) with a gold rim (e0b040), the ones to come empty with a faint outline
	# the current segment drains with her shell's hp; a break: the segment cracks across (two short lines), a gold flash riding
	# on the world's own break sound (no second sound at that moment), and the next segment lights up
	# entering: the segments fill one by one, 30 ms apart, each with coin_tick (the game's count-up tick: a reuse that fits,
	# say so in the report); leaving: it slides up behind the top group as she breaks (her break is the sound)
	# text over it, outlined (CLAUDE.md touch rule 6): "마트료시카 대모 · 껍데기 n/5" at 13 px (11 px never less), cut with … if long
	# shell 4 (the four dolls): the bar shows "?" over the segment until the real one is hit once (the bar does not tell you which)
	# shell 5 (fleeing): the segment pulses slowly; motionLess: no pulse, no overshoot, the drain still shows
	pass
```

- 자리: 휴대폰(915 × 412)에서 위 무리는 y 6에서 시작하고 `top_k` 0.8이라, 띠는 y ≈ 96~120에 놓여요. 조준점(y 206)까지 한참 남아요. 배너는 큰 글씨가 y 0.24 × 높이(≈ 99)에서 시작하므로, **배너가 보이는 동안 띠가 위로 숨어요**(`hud.banner_a`를 보고 반대로 움직임). 등장의 제목 카드도 배너라서, 띠는 제목 카드가 사라진 뒤 칸마다 하나씩 차오르며(30 ms 간격, 칸마다 `coin_tick`) 들어와요.
- 터치 화면에서는 `hud.top_y`(배너가 그 아래로 가는 선)를 띠의 아래 끝까지 내려요. 컴퓨터 화면은 위 무리 아래가 넉넉해요.
- 색만으로 말하지 않아요: 깨진 칸은 금이 간 모양, 지금 칸은 테두리, 남은 칸은 점선이에요(색맹 흉내 그림에서도 읽혀야 해요, U-05).
- 지도 안내, 체력 판, 처치 줄과 겹치지 않아요. 위 무리 오른쪽의 가방·태그 줄은 x가 다르므로 겹치지 않지만, **930 px보다 좁은 화면에서는 시험으로 확인**해요(U-05).

### 9.6 박자 진자 (소리에 그림을)

이 판은 박자가 경고예요(2.2). 소리를 못 듣는 사람도 박자를 볼 수 있어야 해요(스킬 9d "소리가 정보를 실으면 그림도"). 위 무리의 시계 아래, 시간 스티커 왼쪽에 작은 진자와 점 셋을 그려요.

```gdscript
## SPEC — toyhud.gd: the beat pendulum (stage 20 only)
## a brass pendulum 18 px long swinging once a bar (left on odd bars, right on even: as the grandfather clock's, 4.8),
## and three dots under it: the downbeat's dot bigger (7 px) than the other two (5 px); the dot of the beat now lights gold
## it reads WaltzClock (6.1.3): the same phase the foes strike on, so what you see is what hits you
## motionLess: no swing, the dots only. It never flashes: one dot lit at a time
```

### 9.7 글꼴

새 글(2.4의 글, 9.2의 카드, 9.3의 아홉 줄, 9.5의 띠, 3.8의 이름, 9.4의 범례)을 넣은 뒤 글꼴을 다시 만들어요. 1.69.0에 새 글에서 두 글자가 빠진 일이 있었어요.

```bash
python3 tools/make_toy_font.py
godot --headless --path godot res://tests/run.tscn -- --only=font
```

### 9.8 터치

- 대모의 띠와 박자 진자는 `ToyHud.layout()`의 새 열쇠 `"boss"`, `"beat"`로 자리를 알려요. 1.89.0의 배치 시험(`run.gd:8421` 근처, 배터리·트레이·지도가 손가락 버튼과 겹치지 않음)과 같은 방식으로, 새 둘이 **패드·일시정지·둥근 버튼·지도와 겹치지 않고 화면 안에 있는지** 봐요.
- 크기: 휴대폰 915 × 412, 갤럭시 780 × 360, 낮은 휴대폰 740 × 320, 태블릿 1280 × 800(`touch_zoom` 확대), 컴퓨터 1280 × 720, 그리고 카메라 구멍(`Ui.safe`, 왼 32 · 오 24).
- 누르는 것은 새로 생기지 않아요. 띠와 진자는 보기만 하는 것이라 44 px 규칙은 없고, 글자 11 px 규칙만 있어요.

---

## 10. 성능 예산과 재는 법

### 10.1 재는 법

1.89.0이 욕실을 잰 방법 그대로예요(README의 욕실 절, 100번째 줄 근처). 같은 기계, 같은 방법으로 재야 견줄 수 있어요.

```text
renderer   GL Compatibility (the web's), llvmpipe in this container (xvfb-run), 1280 x 720
scene      stage 20, 100 foes alive, three places: the start (0, 58), the hearth (50, 0), the coffee table (-6, -17)
frames     120 after 60 warm-up frames, each place; report the median and the 99th percentile
counts     RenderingServer: draw calls (RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), primitives; meshes and baked faces as 1.89.0 counts them
start      from the command to the fight's first frame (the parachute), three runs, the median
web        index.pck and index.wasm bytes after ./tools/build_godot.sh
```

1.89.0에서 잰 값(같은 컨테이너, llvmpipe):

| | 욕실(5-3) | 주방(5-1) | 마당(5-2) |
| --- | --- | --- | --- |
| 메시 | 78 | | |
| 삼각형(방만) | 104,478 (구운 면 87,482) | | |
| 그리기 호출 | 189~216 | 218~248 | 269~287 |
| 삼각형(장난감 포함) | 360k~390k | | |
| 프레임 중앙값 / 99번째 | 180 / 258 ms | 269 / 491 ms | 331 / 373 ms |
| 시작 → 싸움 | 4.6 s | 4.0 s | 5.3 s |

웹판은 1.89.0에 `index.pck` 28,499,592 바이트, `index.wasm` 39,509,339 바이트예요. 음악 폴더는 7.6 MB, 효과음 폴더는 29 MB예요.

### 10.2 예산

5.2의 표(메시·삼각형·LOD·그리기 호출·음악·효과음)에 더해, 이 판의 한도는 이래요. llvmpipe는 소프트웨어 렌더러라 진짜 그래픽 카드보다 몇십 배 느려요. 그래서 **절대값이 아니라 욕실과의 비**로 재요.

```gdscript
## SPEC — the budgets (R10: limits, measured, written in README)
const BUDGET := {
	"frame_median": 1.2,      # x the bathroom's, same machine and method (llvmpipe 180 ms -> at most 216 ms)
	"frame_p99": 1.3,         # x the bathroom's (258 ms -> at most 335 ms)
	"start_s": 6.0,           # the command to the fight's first frame
	"foes_ms": 2.0,           # LivingFoes.update for all 100, headless, ms a frame (median over 600 frames)
	"music_ms": 0.1,          # music.gd's living frame (_living) ms a frame
	"particles": 400,         # live GPU/CPU particles at once at the worst moment (the matryoshka's break, a crane flock burning)
	"first_meet": 1.5,        # the worst frame of the first meeting of each kind / the median (LivingFoes.warm did its work)
	"tex_mb": 40.0,           # decoded new textures (w x h x 4 x 1.33 for mips), LivingTex all together (estimate ~28 MB)
	"pck_growth_mb": 6.0,     # index.pck growth over 1.89.0 (music 3.6 MB + sounds 2.2 MB + data)
}
```

- `first_meet`: 스킬의 "처음 하는 일은 미리"예요. 적 아홉의 메시·재질·셰이더·소리는 시작 화면(낙하산) 동안 `LivingFoes.warm()`이 한 번씩 그리고 울려 둬요. 그 데움이 진짜 일을 했는지는, **처음 만나는 프레임의 시간**을 재서 확인해요(빈 데움은 겉보기만 끝나요).
- 대모의 부서짐(꽃잎 조각과 금가루), 종이학 무리가 불탈 때, 비눗방울 개구리 열둘의 방울이 가장 많을 때가 가장 무거운 순간이에요. 그 셋을 따로 재요.

### 10.3 줄이는 순서

넘으면 이 순서로 줄여요(보기에 덜 아픈 것부터). 줄인 것과 그 값을 README에 적어요.

1. 먼지 입자의 수(4.4)를 반으로, 꼬마전구의 반짝임을 두 무리로 묶기
2. 종이학 장식(천 마리 학 줄)의 LOD를 더 일찍(가까운 거리에서) 바꾸기
3. 적의 LOD1 거리를 줄이기(5.2의 LOD 표)
4. 커튼과 소파의 천 주름 단면 수를 줄이기
5. 빛줄기(4.4)를 한 장으로 합치기
6. 마지막으로, 실시간 빛을 하나 줄이기(4.2: 셋 → 둘. TV 빛을 구운 빛으로)

### 10.4 README에 적기

README의 "스테이지 5-4" 절 끝에 1.89.0의 욕실 절과 같은 모양의 성능 줄을 둬요: 메시, 삼각형(구운 면), 그리기 호출 범위, 장난감 포함 삼각형, 프레임 중앙값과 99번째(세 자리), 시작 시간, 웹판 크기의 늘어남, 그리고 위 BUDGET의 나머지 값. 예산을 넘은 값이 있으면 숨기지 않고 적고, 무엇을 줄였는지 함께 적어요.

---

## 11. 시험

### 11.1 넣는 곳

| 파일 | 무엇을 | 어떻게 |
| --- | --- | --- |
| `godot/tests/run.gd` | 무대·적·음악·화면의 검사(L-, M-, U-) | 새 함수 `_living()`을 **`_bath()` 다음, `_finish()` 앞**에서 불러요(R6: 앞 검사들의 씨앗 있는 난수가 그대로). `ALONE`에 `"living"`을 넣고 `--only=living`의 갈래를 더해요(1.89.0의 `"bath"`가 :27, :186~188에 들어간 방식). 새 검사는 모두 평소 검사 `check(...)`예요 |
| `godot/tests/aim.gd` | 눈부심(G-) | `_living_glare_check`, `MEAN_LIVING := 0.30`. `--only=toy`와 `--only=fplus`와 전체 실행의 맨 끝(욕실 다음)에서 불러요 |
| `godot/tests/fight.gd` | 자동 플레이 `"fight 20"` | `PIECES`와 `MIN_KILLS`에 더하기(11.7), 머리말 주석에 열 씨앗의 결과 |
| `godot/tests/living_bots.gd` + `.tscn` | 균형 봇 셋(L-34~L-36) | 새 장면. 대규모 시험과, 거실의 적을 바꾼 버전에서 돌려요 |
| `godot/tests/web_sound.js` | 웹의 음악(W-) | 1.89.0의 마당 검사 다음에 거실 둘 |
| `tools/check_living_music.py` | 음악 파일(7.8의 54가지) | 음악을 다시 만들 때마다 |

`run.gd`의 검사 이름은 다른 검사처럼 **영어 문장**이고, 앞에 `stage 5-4 (1.90.0, the owner's guide):` 같은 출처를 적어요(1.89.0의 욕실 검사처럼). 아래 표의 번호(L-01 같은)는 이 문서 안에서 부르는 이름이에요. 검사 이름에는 넣지 않아도 돼요.

### 11.2 무대 (L-01~L-16)

| 번호 | 지키는 것 | 어떻게 |
| --- | --- | --- |
| L-01 | 배선 | `Store.ST_TOY_LIVING == 20`, `toy_map(20) == "living"`, `STAGE_ORDER`에서 19 바로 뒤, `STAGE_TAG[20] == "5-4"`, `NEXT[19] == [20]`, `NEXT[20] == []`, `NEEDS[20] == 19`, 5-3을 깨야 열리고 한 번 깨면 열린 채, 개발자 모드에서 열림, `Game.STAGES[20].goal == 100`, `Game.BOSS`에 20이 없음, `TOY_MAP`, `meta.gd`의 장난감 갈래, `RoomLight.path_of("living")`. 1.89.0의 `_bath()` 첫 검사를 본떠요 |
| L-02 | 지은 방 | `world.toy is ToyLiving`, 오류 0, `STAGE_STYLE[20]`의 해 높이 13°, 실시간 빛 3개 이하(R1, 4.2), `FURNITURE`의 모든 줄에 충돌 상자 |
| L-03 | 출발 | `(0, 58)`, 방향 0, 낙하산, 18 m 안에 첫 오뚝이 말고 적 없음. 스모크 시험(`--smoke`)의 줄에 `stage 5-4`와 `100 enemies` |
| L-04 | 크기와 높이(3.1) | 방 ±70 m, 걸어서 지나는 틈은 모두 `CLEAR` 1.8 이상, 계단 한 칸은 `STEP_RISE` 0.9 이하 |
| L-05 | 가구 표(3.3) | 모든 가구가 방 안, 서로 뚫고 들어가지 않음(겹치게 설계한 쌍은 표에 적고 그것만 허락) |
| L-06 | 오르는 길(3.4) | `ROUTES`의 모든 줄: `from`과 `to`가 있는 자리, 오르는 칸이 0.9 이하, 끝이 다른 가구 속이 아님 |
| L-07 | 장치(3.5) | 풀무·바닥 통풍구·투석기 둘을 진짜로 날려 `aim`의 1.5 m 안에 내림(1.72.0 투석기 시험 방식). 곤돌라가 8 m 안이면 풀무가 기다림. 꼬마전구 줄 둘(`ZIPS`)을 타고 끝까지 감, 비행선 위를 지날 때 1.25 m 넘게 떨어짐 |
| L-08 | 그림과 충돌 상자 | 가구마다 그린 메시의 경계 상자와 충돌 상자의 차가 0.6 m 안(3.3) |
| L-09 | 모든 길을 걸어 봄 | 걷는 봇이 `ROUTES`를 하나씩 처음부터 끝까지 감(제자리에서 4초 넘게 막히면 실패, 어느 길에서 막혔는지 적음) |
| L-10 | 숨는 곳·출발·상자(3.6) | `under_cover`가 수납장 밑과 커피 탁자 밑에서만 참, 출발이 `(0, 58)`에서 낙하산, 보급 상자 24개(`CRATES`)가 비행선 길과 아픈 자리(`TACKS`) 밖 |
| L-11 | 길 그래프(3.7) | `graph_of(MAP_LIVING)`가 이어져 있음(모든 바닥 마디가 한 덩어리), 바닥 간선이 `BOT_BODY` 0.8로 막힘 없음, `FLIGHT`의 마디가 모든 충돌 상자에서 3 m, `RAILS`가 천장 아래 |
| L-12 | 비행선(3.5) | 한 바퀴를 쓴 모양이 모든 충돌 상자에서 1.2 m, 그린 메시에서 0.3 m 떨어짐, 갑판이 탄 사람을 실어 나름, 고리가 닫힘, `DECK_Y`가 책장 넷째 칸 |
| L-13 | 이름과 종이 지도(3.8) | `NAMES`의 구역이 방의 모든 바닥을 덮음(빈 자리 없음), 종이 지도(`ToyHud`의 `PLAN`)에 가구가 다 그려짐 |
| L-14 | 피아노와 축음기(3.5) | 흰 건반 52개, 왼쪽부터 i번째를 밟으면 `PIANO.scale[i * 11 / 52]`의 음(G3~G5, 모두 G장조 안), 0.25 m 내려갔다 올라옴, 1초에 3음 넘지 않음. 레코드판 위에 서면 0.12 바퀴/초로 실려 돎 |
| L-15 | TV 빛의 색 | `LivingFx.tv_mean(bars, dusk)`가 TV 셰이더를 찍은 그림의 평균과 5% 안(4.6), 세 순간(0, 12, 24마디) |
| L-16 | 빛 굽기 서명 | `data/living_light.res`의 서명이 지금 방의 모양과 같음(1.89.0의 빛 굽기 서명 검사 그대로). 모양을 바꾸고 굽지 않으면 실패 |

### 11.3 적 (L-17~L-36)

틀(6.1)부터, 그다음 종류마다, 그다음 균형이에요.

| 번호 | 지키는 것 | 어떻게 |
| --- | --- | --- |
| L-17 | 왈츠 시계(6.1.3) | `BPM 180`, `BEATS 3`, `BAR == 1.0`, `LOOP == 32.0`. `game_t`는 놀 때만 흐름(일시정지·이어하기 화면에서 멈춤). `until_beat(k, at_least)`의 경우: 박 바로 위, 박 바로 뒤, 고리가 넘어갈 때(31.9 → 0.2), `k = -1`. 공격은 `strike_at()`(게임 시간)을 저장하고 `now() + x`를 저장하지 않음(코드를 `grep`으로도 봄) |
| L-18 | 예고(6.1.4) | 모든 동작(verb)의 `wind`가 0.75마디 이상. 때림이 예고의 박 위에서 한 프레임 안. 예고의 점이 박마다 하나씩 꺼지고 그때 `toy_lv_warn_tick`. 금빛 고리만이 아니라 점의 수로도 셈(색만으로 말하지 않음) |
| L-19 | 옛 판 그대로(R4) | 9·17·18·19를 채운 뒤 `type`별 수와 첫 열 자리가 1.89.0과 같음(1.89.0에서 뽑아 둔 값을 시험에 적음). 그 판들의 음악 상태 이름도 그대로 |
| L-20 | 옛 넷은 없음 | 스테이지 20의 적에 `soldier`, `figure`, `rc`, `brick`이 하나도 없음, 팀 모드 장치도 없음 |
| L-21 | 수와 자리(6.12) | 10·8·14·24·18·8·5·12·1 = 100. 처음에 서로 2.4 m 안에 둘이 없음, 충돌 상자 속이 아님, 비행선 길 위가 아님, 출발 18 m 안에는 첫 오뚝이만 |
| L-22 | 맞은 부위(6.1.2) | `raycast`가 `"part"`를 돌려줌. 꼭두각시의 줄(캡슐 `o2`)을 반지름 0.12로 맞힘. 약점은 조건이 맞을 때만: 오뚝이 밑동(32° 넘게 기울고 나를 봄), 상자 광대 머리(튀어나왔을 때), 팽이 스티커(위에서) |
| L-23 | 오뚝이(6.3) | 흔들림의 박에 맞춰 10발 쏘면 `BARE`를 넘음, 같은 피해를 아무 때나 10발 쏘면 12° 아래. 물에 맞으면 4초 동안 `ZETA_WET`. 박치기는 두 박 젖힌 뒤 첫 박에, 내려찍기는 뛴 사람을 맞히지 않음 |
| L-24 | 깜짝 상자(6.4) | 돌리기 2마디 동안 다섯 음이 박 위에, 높이는 `MOTIF`. 셋째 마디 첫 박에 튀어나옴. 손잡이 2번 맞히면 다음 음이 반음 낮고 4마디 걸림(상자 ×0.6) |
| L-25 | 배틀 팽이(6.5) | S가 초당 1.2 줄어듦, 경기장 그릇에서 참. S ≥ 35에서 고리 맞은 총알이 `reflect`로 튕김(같은 입력이면 같은 방향, 무작위 없음), 위에서 스티커 ×2, 비틀거리면 ×1.6, 둘이 부딪히면 둘 다 10 잃음 |
| L-26 | 종이학(6.6) | 한 발에 떨어짐. 여섯이 서로 `SEP` 2 m 밖. 내리꽂기 전에 금빛 선 0.75마디 이상, 박 위에서 내리꽂음. 빗나가면 2마디 박힘. 불 ×4, 젖으면 걸어 다님 |
| L-27 | 호두까기 인형(6.7) | 첫 박마다 발을 맞춤. 북이 한 마디 울리면 다음 첫 박에 총병 셋이 함께 쏨. 북 치는 병사가 쓰러지면 따로 쏘고 조준이 1.6배 흐트러짐. 근위병은 1·2박에 앞 ±60°를 막음. 코르크는 18 m 나갔다 돌아옴 |
| L-28 | 꼭두각시(6.8) | 줄 다섯이 한 발씩에 끊김, 끊긴 줄마다 정해진 것이 사라짐(6.8의 표), 다섯이면 무너짐, 몸통 ×0.6 |
| L-29 | 발레리나(6.9) | 14 m 안의 적이 ×1.25 빠름(예고는 여전히 0.75마디 이상). 1초 안에 60을 맞으면 뚜껑이 2마디 닫힘. 열쇠 3번이면 4마디 멈춤·×2. 거울 번쩍임은 40° 안에서 볼 때만, 3초 안에 두 번 없음, `flashLess`면 흰 막이 옅음 |
| L-30 | 비눗방울 개구리(6.10) | 첫 박에 뜀, 작은 방울 9개 × 6, 울음주머니가 2·3박에 부풀고 첫 박에 큰 방울, 갇히면 초당 2 m로 2.5초까지 뜸, 내 총 3발로 풀림, 통이 60 맞으면 터져 혀만 |
| L-31 | 대모(6.11) | 깨어남의 네 조건을 하나씩(적 50, 세 번 맞힘, 12 m, 일곱 시), 등장이 B0, B0+2, B0+4에, 다시 하기(같은 세션)는 1마디. 껍데기 합 4,900, 껍데기마다의 동작, 넷째 껍데기의 진짜만 3D로 흥얼거리고 고양이를 안음, 가짜를 맞히면 다시 섞임, 다섯째는 가구 밑으로 숨음, 깨진 반쪽이 충돌 상자로 남음, 코인 부활이 0.5초 붙잡음, `game.mid`가 그녀 |
| L-32 | 부서짐과 소리 | 종류마다 `LivingBreak`의 모습이 나오고 조각이 가라앉아 정해진 때에 사라짐(방울 20초, 종이 30초). `"every living-room sound exists: 58 names, 89 files"`(8.6). 코드가 `LivingFx.sfx`로 부르는 이름이 모두 그 목록에 있음 |
| L-33 | 정해진 수(R7) | 같은 씨앗이면 두 번 채워도 자리가 같음. `LivingFoes.rng` 7170, `fx_rng` 7171. `fx_rng`를 다른 씨앗으로 바꿔 600프레임을 돌려도 적의 자리·체력·때림이 같음(모습과 소리는 놀이를 움직이지 않음) |

**균형 봇 (L-34~L-36).** 스킬의 "봇이 진짜 게임을 한다(능숙·보통·서투름)"예요. `fight.gd`의 봇은 키보드와 마우스로만 놀고 무적이 아니라서 몇십 초 만에 쓰러져요(1.89.0의 욕실: 16~34초). 그것으로는 대모까지 갈 수 없어요. 그래서 거실의 균형은 새 장면 `tests/living_bots.tscn`에서 **무적을 켠 봇** 셋이 재요. 무적이어도 맞은 피해는 셀 수 있어요: 그것이 "실력이 덜 맞게 하는가"의 증거예요.

```gdscript
## SPEC — tests/living_bots.gd: three bots, the real game, god mode on (counting the damage they would have taken)
const BOTS := {
	"skilled":  {"aim_err_deg": 0.5, "react": 0.25, "weak_parts": true,  "dodge_beats": true,  "reads": "telegraphs"},
	"average":  {"aim_err_deg": 1.5, "react": 0.45, "weak_parts": false, "dodge_beats": true,  "reads": "rings only"},
	"careless": {"aim_err_deg": 4.0, "react": 0.70, "weak_parts": false, "dodge_beats": false, "reads": "nothing"},
}
## skilled: shoots weak parts when they are open (the tumbler's base at the swing, the jack's head out, stickers from above,
##   strings first, the drummer first, the key, the sac while it swells; the real doll by her hum), steps out of rings on the
##   beat before the strike. average: the body's middle, steps out of rings. careless: the nearest body, never dodges.
const SEEDS := [7020, 7021, 7022]   # the first three of fight 20's ten
const LIMITS := {
	"skilled":  {"seconds": 900.0, "all_100": true,  "mid_dead": true},   # clears the room, the matryoshka included
	"average":  {"seconds": 300.0, "kills_min": 50},
	"careless": {"seconds": 300.0, "kills_min": 20},
}
## and: skilled takes at most half the damage a minute the careless one takes (seed by seed): reading the beat must pay
```

| 번호 | 봇 | 기준 | 까닭 |
| --- | --- | --- | --- |
| L-34 | 능숙 | 세 씨앗 모두 900초 안에 100개 전부(대모 포함) | 끝까지 깰 수 있어야 해요. 대모의 다섯 껍데기가 봇에게도 풀려야 사람에게 공정해요 |
| L-35 | 보통 | 300초 안에 50개 이상 | 보통의 플레이어가 일곱 시(300초) 전에 절반을 쓰러뜨려 대모를 스스로 깨울 수 있어야 해요(6.11의 깨어남 조건 "적 50") |
| L-36 | 서투름 | 300초 안에 20개 이상, 그리고 능숙한 봇의 분당 피해가 서투른 봇의 절반 이하 | 서툴러도 진행은 되지만, 박을 읽는 것이 보상받아야 해요 |

- 게임 시간 1,500초 × 3씨앗 = 4,500초를 돌아요. 머리 없는 실행에서 한 프레임에 3 ms라면 15분쯤이에요. 그래서 평소에는 돌리지 않고, 대규모 시험과 거실의 적을 바꾼 버전에서 돌려요.
- 숫자가 맞지 않으면 시험을 느슨하게 하지 말고 6.13의 숫자를 고치고, README의 거실 절에 까닭을 적어요(0.2).

### 11.4 눈부심 (G-01, G-02)

| 번호 | 지키는 것 | 어떻게 |
| --- | --- | --- |
| G-01 | 웹(Compatibility)의 눈부심 | `aim.gd`의 `_living_glare_check`: 4.9의 일곱 자리(`LIVING_VIEWS`)에서 그림을 찍어, 거의 흰 픽셀(밝기 0.92 넘음)이 3% 아래이고 평균 밝기가 `MEAN_LIVING`(0.30)과 0.9 사이. 1.89.0의 `_bath_glare_check`(:519)와 같은 꼴 |
| G-02 | Windows(Forward+)의 눈부심 | 같은 검사를 `--only=fplus`의 Forward+ 렌더러로. 해 질 녘이라 평균이 낮아요: 0.30 아래로 떨어지면 무대의 밝기(`STAGE_STYLE[20]`의 `grade3d`, 4.1)를 올리지, 기준을 낮추지 않아요 |

### 11.5 음악 (M-01~M-12, W-01·W-02)

`music.gd`의 움직임은 `Music.status()`의 거실 열쇠(`l_on`, `l_time`, `l_set`, `l_state`, `l_level`, `l_shell`, `l_box_gone`, `l_held`, `l_cue`, `l_steps`: 7.5)로 봐요. 머리 없는 실행에는 소리 장치가 없으니 1.88.0의 마당 음악 검사처럼 상태와 시계로 봐요.

| 번호 | 지키는 것 | 어떻게 |
| --- | --- | --- |
| M-01 | 상수와 두 시계 | `L_BAR`, `L_BEAT`, `L_LOOP`가 `WaltzClock.BAR`, `BEAT`, `LOOP`와 같음. 거실 세트가 울 때 `WaltzClock.now()`가 `l_time`을 따름 |
| M-02 | 시작 | `_start_living`: 층 여섯이 한꺼번에 시작(같은 프레임), 들어가는 소리(`l_leadin`) 3초 뒤 첫 마디, 처음 꺼진 층은 소리 0으로 돎(멈추지 않음) |
| M-03 | 섞기 표 | `L_MIX`와 `LB_MIX`가 `tools/make_living_music.py`의 값과 숫자 하나하나 같음(시험이 파이썬 글을 읽어 비교) |
| M-04 | 상태 | `spawn`·`explore`·`hide`·`battle`의 조건(7.4)대로 `l_state`가 바뀜, `heat`과 거르개(`lp`)가 1.88.0의 규칙대로 |
| M-05 | 오르골 층 | 가장 가까운 발레리나 6 m 안이면 가득, 30 m 밖이면 0, 그 사이는 7.4의 곡선. 마지막 발레리나가 쓰러지면 `l_box_gone`이 참이 되고, 그 판 끝까지(코인 이어하기 뒤에도) 0 |
| M-06 | 시계의 경계 | 고리가 넘어가는 순간(32 → 0)에도 `until_beat_from`이 맞음(박 바로 위·뒤, 고리 너머의 박). 적의 때림은 게임 시간이라 고리가 넘어가도 흔들리지 않음 |
| M-07 | 멈춤 | 일시정지·이어하기 화면에서 0.15초에 낮춘 뒤 `stream_paused`로 붙잡고(`l_held`), 그동안 `l_lobby`가 `L_LOBBY × 0.4`로 흐름. 풀리면 같은 자리에서 한 프레임에 함께. 두 시계가 함께 멈춤 |
| M-08 | 대모의 등장 | `wake_in`으로 B0를 정하고, B0에 `tick_only`, B0+2에 `l_chime`, B0+4에 보스 세트의 1마디(`l_cue`, `l_steps`로 봄). 같은 세션의 다시 하기는 1마디 |
| M-09 | 껍데기 | 껍데기가 깨질 때 바늘이 튀어 +1마디(`_l_skip`, `toy_lv_skip`). 넷째 껍데기에서 진짜 인형이 3D로 흥얼거림(`_l_hum`) |
| M-10 | 쓰러뜨림 | 대모가 쓰러지면 거실 세트로, 그녀가 깨기 전의 자리(`_l_woke`)로 돌아감 |
| M-11 | 일곱 시 | 7.6의 세 경우(대모가 잠든 채, 싸우는 중, 이미 쓰러짐)마다 무엇이 울리는지 |
| M-12 | 끝 | 클리어: 1.8초 동안 높이 0.25배로 느려진 뒤 `l_end`. 일곱 시 전에 깨면 결과 화면 첫 마디에 종과 7번. 지면 로비 |

**웹(`web_sound.js`).** 웹판은 Godot의 소리 대신 브라우저가 층을 틀어요(1.88.0부터).

| 번호 | 지키는 것 |
| --- | --- |
| W-01 | 거실의 층 여섯이 같은 시각에 시작하고, 브라우저가 고리를 돌림(32초) |
| W-02 | 일시정지로 잡았다 풀어도 열두 층이 5 ms 안에 함께. 함께가 아니면 7.5의 웹 규칙(웹에서만 ×0.4로 낮춰 계속 돌림)을 쓰고, 그 경우를 시험이 확인함 |

**음악 파일.** `python3 tools/check_living_music.py`: 7.8의 54가지(길이, 꼭대기, 세기, 박, 이음매). 음악을 다시 만들 때마다 돌려요.

### 11.6 화면 (U-01~U-06)

| 번호 | 지키는 것 | 어떻게 |
| --- | --- | --- |
| U-01 | 작전 판(9.1) | `Ui.NODE_AT[20] == [3, 3]`, `TRACKS`에 `[19, 20]`, `BUILT`에 20, `board_rows() == 5`, 두 스테이지가 한 칸에 있지 않음, 6-A·6-B 자리 그대로, 다섯 크기에서 칸이 44 px 이상 |
| U-02 | 도감(9.2) | 5-4 카드 아홉, 모두 `arms`·`dmg`·`trait`·`skill`이 빈 글이 아님, 대모는 `boss == 2`, 카드의 체력이 `TOYS`와 같음, `TOYS.matryoshka.hp == SHELLS`의 합, "5-4" 칩이 다섯 크기에서 44 px 이상 |
| U-03 | 처음 만난 적(9.3) | `LivingFoes.FIRST_MET`이 아홉, 모두 40자 이하, 한 번만 뜸(두 번째는 ""), `seen`에 "foe_" + 종류, 팀이면 "". `main.gd`의 `FIRST_MET`은 그대로 아홉 |
| U-04 | 작전 지도(9.4) | `TacMap.names_of(20) == ToyLiving.NAMES`, `THEME.has(20)`, `KINDS[20]`이 아홉, 범례가 다섯 크기에서 넘치지 않음 |
| U-05 | 대모의 띠(9.5) | `ToyHud.layout()`의 `"boss"`가 다섯 크기와 카메라 구멍에서 화면 안, 패드·일시정지·둥근 버튼·지도·배터리·트레이와 겹치지 않음, 조준점(화면 가운데)에서 40 px 넘게 떨어짐, 글자 11 px 이상. 배너가 보이면 숨음. 칸의 너비가 껍데기 체력의 비 |
| U-06 | 박자 진자(9.6) | `"beat"`의 자리가 U-05와 같은 조건, 진자가 `WaltzClock`의 박을 따름, `motionLess`면 흔들리지 않음 |

글꼴 검사(`--only=font`)는 9.7대로 새 글을 넣을 때마다 돌려요.

### 11.7 기대값이 바뀌는 곳

R5대로, 이 판이 **일부러 바꾸는 동작** 때문에 기대값이 바뀌는 곳은 아래뿐이에요(1.89.0의 줄 번호). 보고서에 이 목록을 그대로 적어요.

| 파일:줄 | 검사 | 지금 | 1.90.0 | 까닭 |
| --- | --- | --- | --- | --- |
| `run.gd:570` | 최종 검사(스테이지가 열리는 규칙) | `STAGE_ORDER.size() == 19`, `playable().size() == 18` | 20, 19 | 스테이지 20이 생김 |
| `run.gd:578` | 최종 검사(스테이지 6) | `STAGE_ORDER.slice(14) == [10, 11, 12, 13, 16]` | `slice(15)` | 20이 19 바로 뒤(14번째 자리)에 들어가 6의 자리가 하나 밀림 |
| `run.gd:4951` | 최종 검사(도감) | `cx_all.size() == 58`, 이름의 "58 cards" | 67, "67 cards" | 카드 아홉 |
| `run.gd:12846` | 평소 검사(욕실) | `nx19 == []` | `nx19 == [20]` | 5-3 다음이 5-4 |
| `fight.gd:26` | `MIN_KILLS` | (20 없음) | `20: n` | 11.8 |
| `fight.gd:58` | `PIECES` | (없음) | `"fight 20"`을 `"fight 19"` 다음에 | |

- **최종 검사의 이름은 숫자만 바꿔요.** 기록(`godot/tests/final/ledger.json`)은 이름 속 숫자를 `#`로 바꿔 세기 때문에(`tests/final/README.md`), "58 cards"를 "67 cards"로 바꾸면 같은 검사로 이어져요. 낱말을 더하거나 바꾸면 새 검사가 되어 그동안 센 횟수를 잃어요.
- 최종 검사가 지키는 동작이 바뀌었으니 최종 시험을 돌려요. 1.90.0은 어차피 최종 시험을 돌리는 버전이에요(12.2).

다시 봐야 하지만 **바뀌지 않을 것**(돌려서 통과를 확인만 해요):

| 파일:줄 | 검사 | 바뀌지 않는 까닭 |
| --- | --- | --- |
| `run.gd:12312~12318` | 주방: `board_rows() == 5`, `NODE_AT[17]` | `[3, 3]`이 다섯째 행 안 |
| `run.gd:12560~12563` | 마당: `NODE_AT[13] == [4, 4]`, `NODE_AT[16] == [3, 4]` | 6-A·6-B를 옮기지 않음 |
| `run.gd:6861~6879`, `:12539`, `:12822`, `:13116` | 판 칸 크기와 다섯 크기 | `STAGE_ORDER.size()`로 셈해서 스스로 맞춰짐(그래도 칸이 44 px 아래로 줄면 실패: U-01) |
| `run.gd:7950` | 저장의 크기 | 스스로 맞춰짐 |
| `run.gd:10836~10839` | 처음 만난 적(최종) | 거실의 줄은 `LivingFoes`의 표에(9.3) |
| `run.gd:4966` | 도감 칩별 수 `[4, 5, 7, 6]` | 새 카드는 "5-4"에만 |
| `final.gd:1814` | 6-A가 6-2 아래 두 칸 | 6-A를 옮기지 않음 |

### 11.8 fight 20

```gdscript
## SPEC — tests/fight.gd: stage 5-4 (1.90.0). Run the bot over ten seeds first, then write the bound (about half what it does)
const MIN_KILLS := {..., 19: 3, 20: 3}   # replace 3 by half the bot's median over the ten seeds, at least 3 (6.13 FIGHT_20)
const PIECES := [..., "fight 19", "fight 20", ...]
# header comment, in the file's own words, e.g.:
# 5-4's living room (20, 1.90.0): over ten seeds (7020 to 7029) it killed a to b (c on its own, 7020) before it fell,
# d to e s in: f at least
```

- 1.89.0 욕실의 봇은 6~11개를 쓰러뜨리고 16~34초에 쓰러졌어요. 거실의 적은 예고가 길어 봇이 조금 더 버틸 수 있지만, 박을 읽지 못하는 봇이라 비슷할 거예요. **먼저 열 씨앗을 돌려 보고** 그 절반을 적어요(지금 머리말의 방식).
- `"fight 20"`은 무적이 아닌 진짜 싸움이라 균형 봇(L-34~L-36)과 하는 일이 달라요. 둘 다 있어야 해요.

### 11.9 1.90.0의 시험 명령

1.90.0은 중간 숫자 90이 10과 30의 배수이고, 바로 전 1.89.0은 대규모 시험을 돌리지 않았어요. 그래서 **대규모 시험과 최종 시험**을 모두 돌려요(`CLAUDE.md`). 단계마다는 관련 시험만 돌리고, 끝에서 한 번 모두 돌려요.

```bash
godot --headless --path godot --import                                      # once, after the new class_names (R11)
godot --headless --path godot res://tests/run.tscn -- --only=living         # this stage's checks, each phase
godot --headless --path godot res://tests/run.tscn -- --only=font           # after any new text
godot --headless --path godot res://tests/room_light_bake.tscn -- --living  # after the room's shape changes
godot --headless --path godot res://tests/fight.tscn -- --one="fight 20"
godot --headless --path godot res://tests/living_bots.tscn                  # the three bots (about 15 min)
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --path godot res://tests/aim.tscn -- --only=toy
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --resolution 1280x720 --path godot res://tests/aim.tscn -- --only=fplus   # about 8 min
python3 tools/check_living_music.py
node godot/tests/web_sound.js
# the large run (everything, the normal tests), then the final tests:
godot --headless --path godot res://tests/run.tscn
godot --headless --path godot res://tests/fight.tscn
xvfb-run -a -s "-screen 0 2400x1080x24" godot --rendering-driver opengl3 --resolution 2400x1080 --path godot res://tests/touch.tscn
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --path godot res://tests/aim.tscn
node godot/tests/web_myzak.js
(cd server && npm test)
godot --headless --path godot res://tests/final/final.tscn
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --path godot res://tests/final/final_aim.tscn
```

진짜 창이 있어야 하는 시험의 꼴(`xvfb-run`, 렌더러, 창 크기)은 1.89.0 README의 "만들기와 시험"(:737~740)과 같아요. 평소 시험 끝에 `N checks have run 50 times or more and never failed`가 나오면 `python3 tools/final_tests.py`로 보고 `move`로 옮긴 뒤, 평소 시험을 다시 돌려 통과를 확인해요. 바뀐 `ledger.json`은 기능 커밋에 함께 넣어요.

---

## 12. 작업 순서, 완료 기준, 내놓기(1.90.0)

0.3의 단계를 끝까지 풀어 적어요. 한 단계의 `done`이 모두 참이 되기 전에는 다음 단계로 가지 않아요.

### 12.1 단계와 완료 기준

```gdscript
## SPEC — the phases (a checklist, not code to paste). "done": the checks of section 11 that must pass before the next phase.
## "look": the pictures to take and compare with sections 2~5 (CLAUDE.md: a passing test is not a picture).
const PHASES := [
	{"id": "P0", "what": "wiring: every row of 3.10; ToyLiving with the walls, the floor and the start only",
		"done": ["L-01", "L-03", "U-01", "the smoke run prints 'smoke: stage 5-4'"],
		"look": ["the stage board at 1280x720 and 915x412 (9.1)"]},
	{"id": "P1", "what": "space: FURNITURE colliders, the heights, ROUTES, PADS, CATAPULTS, ZIPS, BEDS, TACKS, PIANO,"
		+ " TURNTABLE, the airship, under_cover, CRATES, the graph, FLIGHT, RAILS, NAMES and the paper map",
		"done": ["L-04", "L-05", "L-06", "L-07", "L-09", "L-10", "L-11", "L-12", "L-13", "L-14"],
		"look": ["the colliders from the seven views of 4.9 (grey boxes are enough here)"]},
	{"id": "P2", "what": "shape: LivingArt and LivingTex, every piece of furniture at the quality floor of 5.1, the materials of 5.3",
		"done": ["L-08", "the quality floor's counts (5.1) printed and met"],
		"look": ["the seven views at 1280x720, next to the palette of 2.3"]},
	{"id": "P3", "what": "light: STAGE_STYLE[20], LivingFx (sky, shafts, dust, fire, TV, fairy lights, the three lights), the bake",
		"done": ["L-02", "L-15", "L-16", "G-01", "G-02"],
		"look": ["the seven views again on both renderers; the six-pane sun pattern of 4.1 across the rug"]},
	{"id": "P4", "what": "the foes' frame: WaltzClock, LivingFoes, KeepsakeArt, LivingBreak, LivingShots, the telegraph, the guards",
		"done": ["L-17", "L-18", "L-19", "L-20", "L-22", "L-33", "the old rooms' own checks: --only=kitchen,yard,bath,toyroom"],
		"look": ["one telegraph ring from above and from the eyes, at 3, 2 and 1 dash"]},
	{"id": "P5", "what": "the nine, one at a time in the order of 6.3~6.11; then 6.12 (placing) and 6.13 (balance)",
		"done": ["L-21", "L-23", "L-24", "L-25", "L-26", "L-27", "L-28", "L-29", "L-30", "L-31", "L-32",
			"fight 20 (11.8)", "L-34", "L-35", "L-36"],
		"look": ["each kind at 3 m, 12 m and 40 m (LOD2), idle, mid-attack and breaking"]},
	{"id": "P6", "what": "sound: make_living_music.py, check_living_music.py, music.gd's living set, the 58 sounds, LivingFx.sfx",
		"done": ["make_living_music.py --check", "check_living_music.py: 54 of 54", "M-01~M-12", "W-01", "W-02",
			"every living-room sound exists: 58 names, 89 files"],
		"look": ["(listen) each layer, the four states with the box and the five shells' mixes; in a cloud session say in the"
			+ " report that no person listened (CLAUDE.md: hands-on play)"]},
	{"id": "P7", "what": "screen: the board, the codex, FIRST_MET, the tacmap, the boss bar, the beat pendulum, the font",
		"done": ["U-01", "U-02", "U-03", "U-04", "U-05", "U-06", "run.tscn -- --only=font", "touch.tscn"],
		"look": ["the HUD at the five sizes and the safe insets of 9.8, with a banner up, and with her bar up"]},
	{"id": "P8", "what": "performance: section 10's budgets",
		"done": ["every BUDGET line measured; over-budget lines fixed in the order of 10.3 or written down; numbers in README (10.4)"],
		"look": ["the worst view's frame times over 20 s"]},
	{"id": "P9", "what": "release 1.90.0 (12.4)",
		"done": ["every run of 12.2 passes", "the smoke run", "the artifact's new version opens"],
		"look": ["the report's pictures (12.5)"]},
]
```

- 단계마다 그 단계의 시험만 돌려요(11.9의 위쪽 명령). 모든 시험은 P9에서 한 번 돌려요.
- 커밋은 12.4의 둘뿐이에요(기능 커밋, Release 커밋). 단계 사이에 남겨 두고 싶으면 작업용 브랜치(예: `living-wip`)에 커밋해 두었다가, 내놓을 때 `git merge --squash`로 `demon-maps` 위에 기능 커밋 하나로 만들어요. `main`과 `demon-maps`에는 중간 커밋을 올리지 않아요.
- 한 단계가 길어져 세션이 무거워지면(CLAUDE.md의 "세션을 가볍게 쓰는 법") 단계의 끝에서 새 세션을 열고, 이 문서와 작업용 브랜치로 이어 가요.

### 12.2 시험 고르기

| 묻는 것 | 1.90.0의 답 |
| --- | --- |
| 중간 숫자 | 90: 10의 배수이고 30의 배수예요 |
| 바로 전 버전(1.89.0)이 대규모 시험을 돌렸나 | 아니요. 관련 시험만 돌렸어요. README의 "대규모 시험(모든 시험)을 마지막으로 돌린 버전"은 **1.80.0**이에요 |
| 그래서 | **대규모 시험(평소 시험 모두, 웹·계정 시험까지)과 최종 시험** (11.9) |

- 다 돌린 뒤 README "만들기와 시험"의 그 줄을 **1.90.0**으로 바꾸고, 1.80.0의 줄처럼 시험마다 수를 적어요(`run`, `aim`, `touch`, `fight`, `cloud`, 계정 서버, `web_sound`, `web_myzak`, 그리고 이번에는 최종 시험 `final`과 `final_aim`, 새 `living_bots`).
- 평소 시험 끝에 `N checks have run 50 times or more and never failed`가 나오면 `python3 tools/final_tests.py`로 보고 `python3 tools/final_tests.py move`로 옮긴 뒤 평소 시험을 다시 돌려요. 옮긴 수는 보고서와 `godot/tests/final/README.md`에 적어요(1.89.0이 한 것처럼).
- 최종 시험에서 실패한 최종 검사는 규칙대로 평소 시험으로 되돌려요(`back`). 단, 11.7의 세 최종 검사는 이 판이 **일부러** 바꾼 것이라 숫자를 고쳐 통과시켜요(실패로 세지 않음).
- 시험이 하나라도 실패하면 내놓지 않아요. 시험을 지우거나 느슨하게 하지 않아요(R5).

### 12.3 문서

| 파일 | 무엇을 적나 |
| --- | --- |
| `godot/README.md` | ① 스테이지 5의 목록에 **5-4 거실** 절을 1.89.0의 5-3 욕실 절(README:86~101)과 같은 모양으로: 출처(이 판의 주인이 다른 AI에게 준 지시서, `download/stage5-4-living-room-guide.md`), 싸움, 구역과 높이, 장치, 오르는 길, 길 그래프, 적 아홉(한 줄씩), 대모, 음악, 소리, 모습, 빛과 눈부심, 그리는 값(10.4), 그대로 둔 것. ② 이 문서의 숫자를 시험 때문에 바꿨으면 바꾼 값과 까닭(0.2). ③ "옮긴 것"의 스테이지 5 음악 줄 아래에 거실의 왈츠(8.6). ④ "만들기와 시험"에 `--only=living` 줄, `living_bots.tscn`, `room_light_bake.tscn -- --living`, `make_living_music.py`, `check_living_music.py`를 더하고, `--only=toy`와 `--only=fplus`의 설명에 "5-4 거실의 눈부심(1.90.0부터)", `fight`의 판 목록에 20. ⑤ "대규모 시험을 마지막으로 돌린 버전: 1.90.0"(12.2) |
| `godot/AUDIO.md` | 새 절 "1.90.0의 거실 소리 (새것 58개)"와 맨 위의 음악·파일 줄(8.6) |
| `godot/REVIEW.md` | 스테이지 5 줄(REVIEW:57)에 거실의 파일(부록 B의 새 스크립트)과 한 줄 설명 |
| `godot/BUGS.md` | 고치지 못하고 남긴 것이 있으면(보고서의 "알고 있는 약점"과 같은 것) |
| `godot/tests/final/README.md` | 옮긴 검사의 수(12.2) |
| `CLAUDE.md` | "관련 시험 고르기"에 5-4 줄 하나: `run.tscn -- --only=living`, `fight.tscn -- --one="fight 20"`, `aim.tscn -- --only=toy`와 `--only=fplus`(거실의 눈부심), 모양을 바꾸면 `room_light_bake.tscn -- --living`, 적을 바꾸면 `living_bots.tscn`, 음악을 바꾸면 `check_living_music.py`. 1.87.0~1.89.0이 방마다 한 줄씩 더한 방식이에요. 다른 규칙은 고치지 않아요 |
| `tools/make_review_bundle.py` | 스테이지 5 묶음(:35~36)의 파일 목록에 새 스크립트(부록 B) |
| `godot/export_presets.cfg` | `version/name="1.90.0"`, `application/file_version`과 `application/product_version`은 `"1.90.0.0"`. `version/code`(18100)는 그대로예요(앱은 1.81.0에 멈춤). `project.godot`의 `config/version`은 `build_godot.sh`가 `version/name`을 보고 맞춰요 |

### 12.4 내놓기

CLAUDE.md의 "끝난 작업은 묻지 말고 바로 내놓습니다" 그대로예요.

```bash
# 1. the version (in the feature commit, as 1.89.0 did): export_presets.cfg as 12.3; build_godot.sh copies it to project.godot
# 2. the web build, the artifact's files and the Myzak zip, then its test
./tools/build_godot.sh            # -> godot-web/, build/godot-artifact/, download/Yarr07-myzak.zip (GODOT=<path> if not on PATH)
node godot/tests/web_myzak.js
# 3. Windows
./tools/build_windows.sh          # -> download/Yarr07-Setup.exe
# 4. no Android: the app stays at 1.81.0 (CLAUDE.md "PC에서만 서비스"); keep its files and its export preset
# 5. the Linux smoke run: every stage started and played for two seconds
godot --headless --path godot --export-release "Linux" "$PWD/build/linux/Yarr07.x86_64"
build/linux/Yarr07.x86_64 --headless -- --smoke            # expect "smoke: stage 5-4 ..., 100 enemies" and the last line "smoke: ok"
# 6. a new version of the claude.ai artifact "Yarr 07 Godot" from build/godot-artifact/ (every file, as before)
# 7. two commits on demon-maps, then main fast-forwards
git add -A godot tools CLAUDE.md && git commit       # "Stage 5-4: the living room at dusk, ... (1.90.0)": code, tests, ledger.json, docs
git add -A godot-web download && git commit          # "Release 1.90.0: web and Windows installer"
git push origin demon-maps:main && git push origin demon-maps
```

- 스모크 목록(`main.gd`의 `_smoke`)에 "20"을 19 다음에 더하고 주석에 "20: 5-4, the living room"을 적어요(3.10).
- 기능 커밋의 제목은 영어로 "Stage 5-4: …(1.90.0)", 본문에 무엇을 왜 했는지 적어요(1.89.0의 `ec3ab0b`처럼). 시험을 돌려 바뀐 `godot/tests/final/ledger.json`도 이 커밋에 넣어요.
- `git add -A`는 바뀐 것을 모두 보고 넣어요. `build/`와 `.import` 파일은 `.gitignore`가 빼요(새 `ogg`·`wav`만 들어감). 비밀값이 든 파일은 없어야 해요(R14).
- push가 거절되면 강제로 밀지 말고 `git fetch`로 받은 뒤 합쳐요.

### 12.5 보고서

CLAUDE.md의 "보고서 형식" 그대로, 한국어로, 그림과 함께 써요. 이 판에서는 절을 이렇게 둬요.

1. **알고 있는 약점** (맨 앞; 플레이어가 지루하거나 거슬린다고 할 만한 것을 숨기지 않음. 자동 조작으로만 확인한 것은 그렇게 밝힘)
2. 첫머리: 무엇을 했는지 두세 문장
3. 링크: 웹판, Windows 설치 파일, 아티팩트(버전 번호 포함). Android APK는 넣지 않아요
4. **방**(모습·빛 그림 두세 장), **적 아홉**(종류마다 한 줄과 그림 한 장 안쪽), **음악**(상태와 대모의 세트, 잰 값), **소리**(새것 58개와 다시 쓴 것)
5. **기대값을 바꾼 곳**: 11.7의 표 그대로
6. **그대로 둔 것**: 팀 모드를 거실에 열지 않은 것(길은 만듦), 그 밖에 일부러 안 한 것과 까닭
7. **하다가 고친 것**
8. **확인한 것**: 돌린 시험과 수, 대규모·최종 시험을 고른 까닭(중간 숫자 90, 1.89.0은 관련 시험만), 옮긴 최종 검사의 수, 봇 셋의 결과, `fight 20`의 열 씨앗
9. **성능**: 10.2의 예산과 잰 값을 나란히

그림은 절마다 한두 장이면 돼요(CLAUDE.md "그림은 꼭 필요한 것만").

---

## 13. 하지 말 것

1절의 규칙을 어기는 흔한 길들이에요. 하나라도 하면 그 단계를 다시 해요.

```gdscript
## SPEC — NEVER (each line: what not to do, and why or what instead)
const NEVER := [
	# the repository
	"edit src/, the top index.html or game.js, or android/ (R3)",
	"download anything: models, textures, HDRIs, fonts, samples, loops, MIDI, shaders from a site (R2)",
	"read godot/README.md whole: grep it, or read a range of lines (it is over 270 KB)",
	"commit or push to a branch other than demon-maps and main (12.4), or force-push",
	"put a key, token or password in the repository, a test, a log or the chat (R14)",
	"build, sign or upload an Android app, or delete android files, tools/build_android.sh or the Android preset (R8)",
	# the old stages
	"change what stages 9, 17, 18 and 19 do, show, play or sound like (R4); the guards of 6.1.1 are one line each",
	"let a soldier, figure, rc or brick, or a team-mode device (the rush mode's giant robot and fortress, the freeze mode's"
		+ " owner's hand, the escort mode's pushpins and mousetraps), into stage 20; the shared frames of 3.5 (pads, catapults,"
		+ " sore and soft spots, the ride) are fine, built as the living room's own things",
	"reuse the toaster, rubber duck or any other room's own prop: the living room's things are its own (3.5)",
	"add the matryoshka to game.gd's BOSS: she is a mid-boss placed by populate (3.10)",
	"add the nine first-met lines to main.gd's FIRST_MET: they live in LivingFoes.FIRST_MET (9.3; a final check counts nine)",
	# randomness and time
	"call randf(), randi(), randomize() or Snd.play for this stage: LivingFoes.rng (gameplay), fx_rng (looks), LivingFx.sfx (sound)",
	"store now() + something as an attack's time: store WaltzClock.strike_at() and compare it with game_t (6.1.3)",
	"start, stop or seek one music layer on its own: the layers move together, or the hold of 7.5 lowers them all",
	"let a telegraph run shorter than 0.75 bar, or strike off its beat (6.1.4)",
	# looks and light
	"add a fourth light besides the sun and the fill, or let a lamp cast shadows (4.2)",
	"use SDFGI, VoxelGI, SSR, SSIL, volumetric fog, compute shaders or screen-space refraction (R1)",
	"make a material per foe or per piece: share KeepsakeArt's and RoomArt's (performance, 10)",
	"lower the glare bar of G-01 or G-02 to pass: change the room's light or materials instead (11.4)",
	# words and screen
	"show English words to the player: on-screen text is Korean (R9)",
	"add text without rebuilding the font (python3 tools/make_toy_font.py) and running --only=font (R9)",
	"draw a touch target under 44 px or text under 11 px (R8; CLAUDE.md's touch rules)",
	"tell anything by colour alone: the telegraph's dashes, the boss bar's segments and its words carry it too",
	# tests
	"delete a test, loosen a bound, or change an expected value outside 11.7 (R5)",
	"rename a final check beyond its numbers: the ledger keys on the name with digits as # (11.7)",
	"put a new run.gd check before _bath(): new checks go at the end of the run order (R6)",
	# music and names
	"quote a known melody: no Tchaikovsky (The Nutcracker, Swan Lake), no Strauss, no music-box classics, no folk tunes;"
		+ " every note is the leadsheet of 7.2",
	"use a trademark or a product's look: the battle tops are tops, not any brand's; the nutcrackers wear no team's colours",
]
```

---

## 부록

### 부록 A. 지도를 그린 스크립트

3.2의 위에서 본 지도는 3.3의 상자로 이 스크립트가 그렸어요(가로 한 칸 2 m, 세로 한 줄 4 m). 돌리면 3.2의 지도와 글자 하나까지 같은 것이 나와요. 가구를 옮겼으면 이 스크립트의 상자도 고쳐 다시 그리고, README의 5-4 절에 넣어요.

```python
# draws the living room's top view from the boxes of the guide (2 m a column, 4 m a row)
import math
W, H = 70, 35
g = [[' '] * W for _ in range(H)]
def cell(x, z): return int((x + 70) // 2), int((z + 70) // 4)
def box(x0, z0, x1, z1, ch, border=False):
    for r in range(H):
        for c in range(W):
            x = -70 + c * 2 + 1; z = -70 + r * 4 + 2
            if x0 <= x <= x1 and z0 <= z <= z1:
                g[r][c] = ch
def circle(cx, cz, rad, ch, ring=False):
    for r in range(H):
        for c in range(W):
            x = -70 + c * 2 + 1; z = -70 + r * 4 + 2
            d = math.hypot(x - cx, z - cz)
            if (ring and rad - 2.2 <= d <= rad) or (not ring and d <= rad): g[r][c] = ch
def label(x, z, s):
    c, r = cell(x, z)
    for i, ch in enumerate(s):
        if 0 <= c + i < W: g[r][c + i] = ch
circle(-2, -12, 28, '.', ring=True)         # rug edge
box(-16, -22, 6, -12, 'T')                  # coffee table
circle(11, -17, 4.2, 'p')                   # pouf
box(9, -12.8, 13, -3, 'b')                  # book stairs to the pouf
circle(-30, -34, 7, 'o', ring=True)         # stadium
box(-22, -70, 22, -63, 'C')                 # media console
box(-32, -69, -26, -63, 'S'); box(26, -69, 32, -63, 'S')   # speakers
circle(-54, -56, 7, 'K')                    # toy basket
box(54, -66, 62, -60, 'G')                  # grandfather clock
box(64, -58, 70, -28, 'B'); box(64, 28, 70, 58, 'B')       # bookshelves
box(62, -22, 70, 22, 'F')                   # chimney breast
box(54, -14, 62, 14, 'h')                   # hearth
box(58, -20, 62, 20, 'm')                   # mantel (above)
box(24, 60, 52, 70, 'P'); box(26, 56, 50, 60, 'k')         # piano and its keys
box(30, 48, 46, 54, 'n')                    # bench
box(-66, 46, -54, 58, 'R')                  # gramophone
box(-54, 32, -38, 46, 'A')                  # armchair
box(-36, 40, -30, 46, 's')                  # side table
circle(-62, 44, 2.5, 'L')                     # arc lamp base
box(-30, 26, 26, 42, 'O')                   # sofa
box(-30, 4, -14, 26, 'O')                   # chaise
box(-22, 45, 18, 49, 'c')                   # console table
box(-69, -40, -66, -20, 'r')                # radiator
box(-70, -42, -67, -18, 'W'); box(-70, 6, -67, 30, 'W')    # windows and sills
circle(-60, -4, 4.5, 'M')                   # monstera
box(-46, 68, -20, 70, '=')                  # arch and baby gate
circle(54, -46, 2.5, 'X')                   # the matryoshka, asleep
loop=[(60.3,-52),(60.3,-26),(58.5,-22),(58.5,22),(60.3,26),(60.3,54),(50,57.5),(22,57.5),(-38,50),(-50,4),(-40,-46),(0,-52)]
for i in range(len(loop)):
    (ax,az),(bx,bz)=loop[i],loop[(i+1)%len(loop)]
    n=int(math.hypot(bx-ax,bz-az)/1.0)+1
    for k in range(n):
        x=ax+(bx-ax)*k/n; z=az+(bz-az)*k/n; c,r=cell(x,z)
        if 0<=c<W and 0<=r<H and g[r][c] in ' .': g[r][c]='*'
for (x,z,s) in [(0,58,'@'),(-62,18,'v'),(56,-10,'f'),(-36,-30,'Y'),(46,40,'Y'),(54,-46,'X')]:
    label(x,z,s)
out = ['     x=-70' + ' ' * 56 + 'x=+70', '     +' + '-' * W + '+']
for r in range(H):
    z = -70 + r * 4
    tag = ('z%+4d' % z) if r % 5 == 0 else '     '
    out.append(tag + '|' + ''.join(g[r]) + '|')
out.append('     +' + '-' * W + '+')
print('\n'.join(out))
```

### 부록 B. 파일 목록

**새 파일**

| 파일 | 클래스 | 절 |
| --- | --- | --- |
| `godot/scripts/toy_living.gd` | `ToyLiving` | 3 |
| `godot/scripts/living_art.gd` | `LivingArt` | 2.3, 4.9, 5 |
| `godot/scripts/living_tex.gd` | `LivingTex` | 5.4 |
| `godot/scripts/living_fx.gd` | `LivingFx` | 4, 6.1.4, 8.4 |
| `godot/scripts/living_foes.gd` | `LivingFoes` | 6.1.1, 6.12, 9.2, 9.3 |
| `godot/scripts/waltz_clock.gd` | `WaltzClock` | 6.1.3 |
| `godot/scripts/living/keepsake_art.gd` | `KeepsakeArt` | 6.1.1 |
| `godot/scripts/living/living_break.gd` | `LivingBreak` | 6.1.1, 6.1.6 |
| `godot/scripts/living/living_shots.gd` | `LivingShots` | 6.1.1, 6.7, 6.8, 6.10 |
| `godot/scripts/living/ks_tumbler.gd` … `ks_matryoshka.gd` (9개) | `KsTumbler` … `KsMatryoshka` | 6.3~6.11 |
| `godot/data/living_light.res` | (구운 빛) | 4.10 |
| `godot/music/l_*.ogg`, `lb_*.ogg` (17개) | | 7.7, 7.8 |
| `godot/sounds/*.wav` (58개 이름, 89개 파일) | | 8.2, 8.6 |
| `godot/tests/living_bots.gd`, `living_bots.tscn` | | 11.3 |
| `tools/make_living_music.py`, `tools/check_living_music.py` | | 7.7, 7.8 |

**바꾸는 파일**: 3.10의 표 전부, 그리고 `tools/make_sounds.py`(8.3의 레시피), `tools/make_toy_font.py`가 다시 만드는 글꼴(9.7), 시험(`run.gd`, `aim.gd`, `fight.gd`, `web_sound.js`: 11.1), 문서(12.3), `godot/tests/final/ledger.json`(12.2).

**바꾸지 않는 파일**: `src/`, 맨 위의 `index.html`·`game.js`, `android/`(R3), `snd.gd`(3.10), 옛 방 넷의 파일(`toyroom.gd`의 `hiding` 한 갈래 말고), `toyfoes.gd`·`toybreak.gd`의 옛 넷 코드(갈림길 한 줄씩 말고).

### 부록 C. 좌표와 숫자 요약

x는 동쪽(+), z는 남쪽(+), y는 위예요. 상자는 `[minx, minz, maxx, maxz]`, 높이는 3.1의 상수예요.

| 무엇 | 자리 | 높이 |
| --- | --- | --- |
| 방 | x, z −70~70 | 벽 46 (`WALL_H`) |
| 출발 | (0, 58), 방향 0(북), 낙하산 y 42 | 소파 뒤 |
| 서쪽 창 A, B | `[-70, -42, -66.8, -18]`, `[-70, 6, -66.8, 30]` | 창턱 14.4 |
| 해의 방향 | (84, −19.4, −21) | 높이 13° (4.1) |
| 벽난로 | 굴뚝 `[62, -22, 70, 22]`, 화로 돌판 `[54, -14, 62, 14]`, 불 (66, 0) r 5 | 돌판 0.8, 선반 19.2 |
| TV와 수납장 | TV `[-9.8, -70, 9.8, -69.2]`, 수납장 `[-22, -70, 22, -63]` | TV 15.2~26.4, 수납장 8 |
| 괘종시계 | `[54, -66, 62, -60]` | 32 |
| 책장 북·남 | `[64, -58, 70, -28]`, `[64, 28, 70, 58]` | 판 5.6·11.2·16.8·22.4·28, 꼭대기 32 |
| 피아노 | 몸 `[24, 60, 52, 70]`, 건반 `[26, 56, 50, 60]`, 의자 `[30, 48, 46, 54]` | 건반 11.5, 뚜껑 19.2, 의자 8 |
| 축음기 | `[-66, 46, -54, 58]`, 판 (−60, 52) r 3.8 | 12.8, 판 13.4 |
| 소파·긴 의자 | `[-30, 26, 26, 42]`, `[-30, 4, -14, 26]` | 앉는 곳 7, 등 13.6, 팔걸이 10 |
| 안락의자·곁 탁자 | `[-54, 32, -38, 46]`, `[-36, 40, -30, 46]` | 7, 8.8 |
| 콘솔 탁자 | `[-22, 45, 18, 49]` | 12 |
| 러그 | (−2, −12) r 28 | 0.25 |
| 커피 탁자·푸프 | `[-16, -22, 6, -12]`, (11, −17) r 4.2 | 7, 6.4 |
| 팽이 경기장 | (−30, −34) r 7 | 1 |
| 장난감 바구니 | (−54, −56) r 7 | 7 |
| 라디에이터 | `[-69, -40, -66, -20]` | 10 (뜨거움) |
| 몬스테라 | (−60, −4) r 4.5 | 6.4 |
| 아치와 아기 문 | `[-46, 68, -20, 70]` | 36 |
| 잠든 대모 | (54, −46) | 바닥 |
| 비행선 | `AIRSHIP` 12점, 모서리 r 8, 4.5 m/s(한 바퀴 100초) | 갑판 22.4, 등 29.2 |
| 줄(짚라인) | 남쪽 책장 꼭대기 → 소파 등, 북쪽 책장 꼭대기 → 커피 탁자 | 각 끝 2 m 위 |
| 튀어 오르기 | 바닥 통풍구 (−62, 18) → 창턱 B, 풀무 (56, −10) → 벽난로 선반 | |
| 투석기 | (−36, −30) → 창턱 A, (46, 40) → 남쪽 책장 꼭대기 | |
| 숨는 곳 | 수납장 밑, 커피 탁자 밑 (`under_cover`) | 1.8 아래 |

| 숫자 | 값 |
| --- | --- |
| 스테이지 | 안 20, 보이는 이름 5-4, 판 칸 `[3, 3]`, 선 `[19, 20]` |
| 적 | 10·8·14·24·18·8·5·12·1 = 100, 상자 24 |
| 왈츠 | G장조, 180 BPM, 3/4, 한 마디 1초, 고리 32마디(32초), 일곱 시 300초 |
| 씨앗 | `LivingFoes.rng` 7170, `fx_rng` 7171, 소리 8200~8399, 상자 `World.Rng` 201, `fight 20` 7020~7029, 봇 7020~7022 |
| 돈 | 종류마다 6장의 표(`TOYS[type].money`), 대모 2,000 |
| 크기 | 음악 17개 2.78 MB(한도 3.6), 소리 89개 약 1.93 MB(한도 2.2) |

### 부록 D. 예비 적 셋

아홉 가운데 하나가 시험(특히 L-34~L-36의 균형)을 끝내 통과하지 못하거나, 주인이 하나를 바꾸자고 할 때 쓰는 설계예요. **셋 모두 이 게임에 나온 적이 없어요**(1.89.0의 코드에서 이름과 모양을 찾아 확인함). 쓸 때는 6장의 틀(왈츠 시계, 예고, 상태, 맞은 부위, `LivingFx.sfx`)을 그대로 따르고, 6.12의 수와 9.2의 카드와 11.3의 검사를 함께 바꾸고, 바꾼 까닭을 보고서에 적어요. 쓰지 않으면 아무것도 만들지 않아요.

```gdscript
## SPEC — spares (not built unless needed). Same frame as 6.1; numbers are a first guess for the bots to tune.
const SPARES := {
	"rockinghorse": {"name": "흔들목마", "hp": 360, "money": 1500, "count_hint": 6,
		# a painted wooden horse on bow rockers, a horsehair mane, a leather saddle, brass tacks
		"verb": "rocks harder each bar (the rocker's angle 8 -> 14 -> 22 degrees) and on the third downbeat lunges 6 m forward"
			+ " along its facing, landing on the next downbeat",
		"telegraph": "a gold dashed line on the floor, 6 m long, its dashes the beats left",
		"weak": "the underside of the rockers shows at the top of each back-swing: x3 there; the painted body x0.5",
		"break": "the rockers split at the glue line, the horse tips over and rocks once more, the mane drifts down",
		"sounds": ["toy_horse_creak", "toy_horse_thump", "toy_horse_split"]},
	"chessknight": {"name": "체스 기사", "hp": 150, "money": 900, "count_hint": 12,
		# a turned boxwood or ebony knight, felt base, a carved mane, glass-bead eyes; they come in pairs, one light, one dark
		"verb": "moves only in L jumps of 2 + 1 cells (a 3 m grid laid over the rug), one jump a bar, landing on the downbeat;"
			+ " landing within 1.5 m of you hurts",
		"telegraph": "the landing cell lights as a gold square with its corner ticks counting the beats",
		"weak": "in the air it cannot turn: a hit mid-jump knocks it off its square (it lands on its side, stunned 2 bars)",
		"break": "the head snaps at the neck, the felt base spins away; the two halves stay as cover for 20 s",
		"sounds": ["toy_knight_clack", "toy_knight_land", "toy_knight_snap"]},
	"domino": {"name": "도미노 행렬", "hp": 40, "money": 200, "count_hint": 30,
		# a line of 10 ivory-white dominoes with black pips, standing on end 1.2 m apart; three lines in the room
		"verb": "one line topples toward you, one domino a beat: the falling wave travels 3.6 m a second and knocks you 4 m",
		"telegraph": "each domino about to fall tilts 4 degrees on the beat before (the wave is its own warning)",
		"weak": "shoot a domino ahead of the wave to make a gap: the wave stops there and the rest stand still (and can be shot)",
		"break": "split in two at its centre line, the pips scatter as black beads",
		"sounds": ["toy_domino_tick", "toy_domino_clatter", "toy_domino_split"]},
}
```

### 부록 E. 검수표

내놓기 전에 하나씩 확인해요. 하나라도 비면 내놓지 않아요.

```text
[ ] 1절의 R1~R14를 모두 지켰어요 (특히 내려받은 것 없음, 옛 판 그대로, 씨앗 있는 난수)
[ ] 3.10의 배선이 모두 들어갔고, 스모크가 "smoke: stage 5-4 …, 100 enemies"와 "smoke: ok"를 찍어요
[ ] 방: 3.3의 가구가 모두 있고, 그린 것과 충돌 상자가 0.6 m 안에서 맞아요 (L-08)
[ ] 오르는 길을 봇이 모두 걸었고 (L-09), 비행선이 어디에도 부딪치지 않아요 (L-12)
[ ] 해 질 녘: 창살 그림자 여섯 칸이 러그를 가로지르고, 불과 TV와 꼬마전구가 따뜻함과 차가움으로 맞서요 (4장)
[ ] 눈부심: 웹과 Forward+ 둘 다 기준 안 (G-01, G-02)
[ ] 적 아홉이 모두 처음 보는 것이고, 모든 공격이 박 위에 떨어지고, 예고가 0.75마디 이상이에요 (L-17, L-18)
[ ] 종류마다 맞는 법이 하나씩 있고, 그 법이 봇의 결과로 보여요 (L-23~L-31, L-34~L-36)
[ ] 대모: 깨어나는 네 길, 껍데기 다섯의 서로 다른 싸움, 넷째의 가짜 셋, 다섯째의 마지막 (6.11, L-31)
[ ] 음악: 악보 검사, 54가지 검사, M-01~M-12, W-01·W-02가 통과하고, 층이 언제나 함께 움직여요
[ ] 소리: 새것 58개가 모두 있고(89개 파일), 모두 LivingFx.sfx로 나요
[ ] 화면: 작전 판, 도감 67장, 처음 만난 적 아홉, 작전 지도, 대모의 띠, 박자 진자 (U-01~U-06)
[ ] 터치: 다섯 크기와 카메라 구멍에서 넘침·겹침·잘림이 없고, 누르는 것은 44 px 이상이에요
[ ] 글꼴을 다시 만들고 --only=font가 통과했어요
[ ] 성능: 10.2의 예산을 모두 재어 README에 적었어요
[ ] 대규모 시험과 최종 시험이 모두 통과했고, 50번을 채운 검사를 옮겼어요 (12.2)
[ ] 기대값을 바꾼 곳은 11.7의 표뿐이에요
[ ] 12.3의 표대로 문서를 고쳤어요
[ ] 웹·Windows·Linux 스모크·아티팩트를 내놓았고, 커밋 둘을 main까지 올렸어요 (12.4)
[ ] 보고서가 "알고 있는 약점"으로 시작해요 (12.5)
```

이 문서의 끝이에요. 받는 AI가 이 계약을 다 채우면, 해가 지는 거실에서 괘종시계가 한 마디를 칠 때마다 집안의 오래된 물건들이 깨어나고, 플레이어는 음악을 듣고 그 박을 읽어 살아남을 거예요.
