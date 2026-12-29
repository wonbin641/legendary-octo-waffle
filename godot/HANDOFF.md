# HANDOFF · 세션 B → C · 1.92.0 · 2026-12-22 (KST) · 1.93.0 ~ 1.120.0 (세션 C) 에서 고친 줄에는 그 번호를 적음

<!-- 기계용 인계 요약. 주인: "인간의 언어를 쓰지 않아도 좋아" (B-88).
     우선순위: CLAUDE.md > 이 파일 > README·AUDIO·REVIEW. 숫자와 이름은 1.92.0 코드에서 확인한 것.
     코드와 다르면 코드를 믿고 이 파일을 고칠 것. 다음 일: "스테이지를 좀더 다듬고 Bgm등을 추가하고 등등" (B-88). -->

## 0 · meta

```yaml
version: 1.120.0                 # godot/export_presets.cfg (version/name, file_version, product_version "1.120.0.0", 안드로이드의 version/code 1120000 은 build_android.sh 가 셈), godot/project.godot (config/version); 이 파일을 쓴 때는 1.92.0
bump: {feature: minor, fix: patch}
head: "main == demon-maps (cb774c0 다음의 이 파일 커밋)"
session_from:
  letter: B
  id: session_01Kp9ZNhnbGpidhnYuQazbVY
  title: "스테이지5 기차 경로 변경"
  last_label: B-88
session_next:
  letter: C                      # 라벨 C-1, C-2 … 주인의 말에 답할 때 첫 글의 첫 줄에 한 번만, 굵게
  first_commit: "CLAUDE.md 세션 표에 C 줄 (제목·id 는 get_session)"
  chapter: "C-1 은 MarkChapter 안 함. C-2 부터 답마다 하나: 'C-n · 짧은 내용' (40자 아래)"
  label_tool: "python3 tools/chat_list.py --label C --count"
  label_tool_caveat: "컨테이너가 새로 뜨면 그 뒤 기록만 셈 (B-88 에서 'B-7' 이 나옴) → 대화 요약의 마지막 라벨 + 1 을 믿음"
live:
  web: https://wonbin641.github.io/legendary-octo-waffle/godot-web/   # 1.119.0 이 마지막 (주인의 말 C-41 "이제 웹 버전은 만들지마"); 열린 채 그대로 둠. 아래의 아티팩트도 같음
  windows: https://github.com/wonbin641/legendary-octo-waffle/releases/latest/download/Yarr07-Setup.exe   # GitHub 릴리스의 가장 새 버전 (1.100.1 부터; 옛 주소 …github.io/…/download/Yarr07-Setup.exe 의 쪽이 여기로 보냄)
  myzak_zip: 없음   # 1.104.1 이 마지막 (1.105.0 부터 만들지 않음, 주인의 말 C-23); 만들던 것과 옛 주소의 쪽과 릴리스의 ZIP 7개 모두 1.109.0 뒤(12월 26일)에 지움 (주인의 말 C-31)
  artifact:
    title: "국방온라인: 야르07"      # 1.108.0 부터 (주인의 말 C-28); 1.107.0 까지 "Yarr 07 Godot". 영어 이름은 "Military Service Online: Yarr07" (C-35)
    slug: 91540e1a-2863-4929-bd3d-66d61eaccad8
    read: public                 # 올릴 때 shared_live=public, artifact_title="국방온라인: 야르07"
    version_at_handoff: 1798471326-8692   # 1.119.0 (1.118.0 은 1798457571-6f1f, 1.117.0 은 1798450249-e4d5, 1.116.1 은 1798409957-eb74, 1.116.0 은 1798405256-1b75, 1.115.0 은 1798397633-d9fb, 1.114.0 은 1798385747-9990, 1.113.0 은 1798369092-9f7e, 1.112.0 은 1798357417-4a77, 1.111.0 은 1798321735-45c1, 1.110.0 은 1798311692-796c, 1.109.1 은 1798295095-8225, 1.107.0 은 1798194550-c8a4, 1.106.0 은 1798182289-564a, 1.105.0 은 1798160660-66db, 1.104.1 은 1798126245-9fb6, 1.104.0 은 1798124986-b1c4, 1.103.0 은 1798111407-2da3, 1.102.0 은 1798092828-453d, 1.101.0 은 1798052607-3446, 1.100.1 은 1798047500-aeac, 1.100.0 은 1798045340-f358, 1.99.1 은 1798040496-2190, 1.99.0 은 1798027994-c0e8, 1.98.0 은 1798013473-fed2, 1.97.0 은 1797991535-0e0b, 1.96.0 은 1797966784-d6d2, 1.95.1 은 1797960636-e68d, 1.95.0 은 1797958895-a323, 1.94.0 은 1797942702-9f19, 1.93.0 은 1797937718-b18f, B 가 넘길 때는 1797913328-8f05, 1.92.0); 올리기 전 list_files 로 지금 판 확인
    url: https://claude.ai/artifact/JwrYiMwk3xpzqHehckcnXq
  apk: https://github.com/wonbin641/legendary-octo-waffle/releases/latest/download/Yarr07.apk   # 1.107.0 부터 다시, 테스트용 (주인의 말 C-26; 서비스는 PC 만). 저장소의 download/Yarr07.apk (1.81.0) 는 1.109.0 뒤에 지움 (주인의 말 C-31)
```

## 1 · boot

```yaml
read_order:
  - CLAUDE.md                    # 새 세션이 자동으로 읽음
  - godot/HANDOFF.md             # 이것
  - godot/REVIEW.md              # 구조 (짧음)
  - godot/STORY.md               # 이야기와 협동의 법칙: 주인의 말 그대로, 지금 게임이 다른 곳, 아직 정하지 않은 것 (C-35). 글·컷씬·최종장·협동을 만들기 전에
  - godot/README.md              # 270 KB+: 통째로 읽지 말고 grep·줄 범위. 스테이지 5 방들은 55~115줄 근처
  - godot/AUDIO.md               # 소리·음악 (절: 1.87.0 주방, 1.89.0 욕실, 1.90.0 거실 소리·왈츠)
  - godot/BUGS.md
spec_model: download/stage5-4-living-room-guide.md   # 방 하나의 전체 설계서 (맵·빛·적·§7 BGM 코드 악보·화면·성능). 새 BGM·방 설계서의 본보기
env:
  godot: "godot (4.7, PATH 에 있음)"
  headless: "godot --headless --path godot <scene or -s script>"
  window_compat: 'xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --path godot <scene>'
  window_fplus: "같은 것에 --rendering-driver vulkan (Forward+)"
  touch_window: 'xvfb-run -a -s "-screen 0 2400x1080x24" godot --rendering-driver opengl3 --resolution 2400x1080 --path godot res://tests/touch.tscn'
  audio_tools: ["python3", "numpy 2.x", "ffmpeg 6.1 (libvorbis)"]   # 이 컨테이너에 있었음
  browser: "playwright + chromium 미리 설치됨 (다시 설치하지 않음)"
  reimport: "새 파일(소리·음악·class_name 스크립트)을 더하거나 지우면: godot --headless --path godot --import"
  scenetree_script: "extends SceneTree; _initialize(); await process_frame; root.get_node('Store')  # autoload 이름은 컴파일 때 못 씀"
  long_runs: "Bash 앞쪽 120 s 제한 → (cmd > log 2>&1; echo exit $? >> log) & 그다음 sleep·grep"
  fail_signals: "grep -E 'SCRIPT ERROR|Parse Error|FAIL' <log>  # 끝 줄 'ALL OK' 또는 'N FAILED' 도 봄"
  stop_only_own: "내가 띄운 PID 만 멈춤"
```

## 2 · stage 5 family (장난감 세계)

```yaml
flow: "9(5) → 17(5-1) → 19(5-2) → 20(5-3)"   # Store.NEXT {9:[10,17], 17:[19], 19:[20], 20:[]}, NEEDS {17:9, 19:17, 20:19}
board:                                       # Ui.NODE_AT [열, 줄]; TRACKS [9,17] [17,19] [19,20]; Ui.BUILT 에도 있음
  "5": [4, 0]
  "5-1": [4, 1]
  "5-2": [4, 2]
  "5-3": [4, 3]
  "6-A": [4, 4]
  "6-B": [3, 4]
  "[3,3]": empty
removed:
  id: 18
  name: 마당 (1.88.0~1.91.0)
  when: 1.92.0 (B-87)
  reverse_wiring_list: "git show e21a765 --stat  # 마당이 닿아 있던 곳 모두"
  left_on_purpose: ["저장의 t18 기록 키 (안 씀)", "코인 내역에서 마당에서 쓴 코인 = '코인 사용 · 스테이지 모름'"]
  not_the_yard: "yard_for · Y_* · y_song · tools/make_yard_music.py · YardUltra 는 스테이지 1 (컨테이너 부두) 의 것. 지운 장난감 마당과 무관 → 지우지 않음"
phases:                                      # 주인이 정함 (README:579)
  "1": "그래픽 50%"
  "2": "부분 사진·영상으로 그래픽 100%"
  "3": "물건·배경과 주인공의 상호작용 결정"
phase_status:                                # B-87 답
  "5 (방)": "2단계 (1.81.0, 사진·영상)"
  "5-1, 5-2": "1단계 (주인 지시서 1단계 + RoomArt 방식의 '최고화질' 모습, 사진 대조 없음)"
  "5-3": "1단계 (내 설계서, 사진 없음)"
  "이미 있던 피규어·블록·로봇": "판정에서 뺌 (B-87 질문대로; 액션 피규어 1.62.0·블록 피규어 1.64.0 은 사진·영상대로 만든 것)"
  "2단계에 필요한 것": "주인의 방 사진·영상"

rooms:
  - tag: "5"
    id: 9
    name: 장난감 방 (아이 침실)
    code: [toyroom.gd ToyRoom, roomart.gd RoomArt, roomkit.gd RoomKit, roomtex.gd RoomTex, lampart.gd, catart.gd CatArt]
    light: data/room_light.res
    music: march
    modes: [소탕 작전, 건전지 쟁탈전, 기차 호위전, 얼음땡]   # 팀 모드 셋은 이 방에서만; 5-1~5-3 은 소탕 작전 하나
    cover: "침대 밑 (ToyRoom.under_bed) → 행진곡 'bed'"

  - tag: "5-1"
    id: 17
    name: 주방 (1.87.0)
    code: [toy_kitchen.gd ToyKitchen, kitchen_art.gd KitchenArt, kitchen_tex.gd, "sinkwater.gd SinkWater (싱크대의 물, 1.97.0)"]
    light: {res: data/kitchen_light.res, faces: 130413, bake: "godot --headless --path godot res://tests/room_light_bake.tscn -- --kitchen", secs: 30}
    music: "march (방과 같음; 자기 BGM 없음)"
    sfx: "장치는 다시 쓴 것만 (AUDIO.md '1.87.0'); 새것 12 = 싱크대·씨리얼 (toy_plunge·toy_wade·toy_plop·toy_crunch, 1.97.0); Snd.loop 0 = 바탕 소리 없음"
    foes_100: {soldier: "50 (보병 30, 저격 10, 보초 10)", action_figure: 20, rc: 10, block_figure: 20}
    drop: "(0, 58) 식탁 남쪽, 낙하산"
    cover: "아일랜드 밑 13.8 m (ToyKitchen.under_island) → 행진곡 'bed'"
    devices: [투석기, 토스터, "노끈 짚라인 ×2", "스펀지 ×2 (점프 1.18배)", "로봇 청소기 (5 m/s, 올라타면 같이 감)", "가스레인지 화구 (느려짐·데임)", "씨리얼 상자(꼭대기 32)로 오르는 작은 상자 18단 MINI · 그릇으로 오르는 각설탕 SUGAR (1.97.0)", "싱크대의 물 (서는 바닥·빠르기 그대로, 그림과 소리만; 1.97.0)"]
    heights: {조리대·아일랜드: 15, 식탁: 9.5, "냉장고 위·선반·후드": 23, 싱크대: 12}
    glare: {sun: 0.15, fplus_mult: 5.4, exposure: 0.9, cap: "KitchenArt.WHITE_CAP 0.8"}
    not_done: ["팀 모드 (길 ToyMatch.KITCHEN_NODES 13곳 + KITCHEN_EDGES 는 있음)", "수전 아치·트랙 밑 비탈 블록 = 그림만, 안 부딪침", "과일이 그릇 상자보다 ~1 m 위"]
    perf: {meshes: 63, tris: 136121, draws: "218~248"}   # llvmpipe, compat, 1280×720, 장난감 100 싸움 중

  - tag: "5-2"
    id: 19
    name: 욕실 (1.89.0; 1.92.0 전 5-3)
    code: [toy_bathroom.gd ToyBathroom, bath_art.gd BathArt, bath_tex.gd BathTex]
    light: {res: data/bath_light.res, faces: 87482, bake: "… room_light_bake.tscn -- --bathroom", secs: 19}
    music: "march (자기 BGM 없음)"
    sfx: "새것 0 (AUDIO.md '1.89.0'); 물·환풍기 바탕 소리, 오리 소리 없음 (1.89.0 약점)"
    foes_100: {soldier: "44 (보병 21, 저격 7, 그 밖 16)", action_figure: 26, windup_robot: 16, block_figure: 14}
    drop: "(0, 58) 문 앞 욕실 매트, 낙하산"
    heights: {바닥: 0, 대야: 4.5, 욕조: 8, 세면대: 14, 거울 선반: 22}
    cover: "세면대 밑 그늘 (ToyBathroom.under_cover, VANITY) → 행진곡 'bed'"
    devices: [배수구 물줄기, 비누 펌프, 투석기, "짚라인 (샤워 호스, 빨랫줄)", 스펀지, "뜨거운 물", "칫솔·머리빗", "고무 오리 보트"]
    glare: {cap: "BathArt.WHITE_CAP 0.78", mean_floor: "aim.gd MEAN_BATH 0.4"}
    phase3_placeholders: ["ToyBathroom.STREAM (샤워 물줄기: 시야·넉백)", "SLICK (비눗물: 미끄러짐)", "STEAM (김: 적 시야)", "문 안 열림", "팀 모드 (길 BATH_NODES 12곳 + BATH_EDGES 있음)"]
    balance_note: "마당 다음 판으로 지었는데 1.92.0부터 주방 바로 다음; 수치 그대로, 다시 재지 않음"
    perf: {meshes: 78, tris: 104478, draws: "189~216"}

  - tag: "5-3"
    id: 20
    name: 거실 해 질 녘 (1.90.0; 1.92.0 전 5-4)
    code: [toy_living.gd ToyLiving, living_art.gd LivingArt, living_tex.gd, living_fx.gd, living_foes.gd LivingFoes,
           "living/ks_base.gd + ks_*.gd ×9", living/keepsake_art.gd KeepsakeArt, living/living_break.gd, living/living_shots.gd,
           waltz_clock.gd WaltzClock]
    light: {res: data/living_light.res, faces: 317313, bake: "… room_light_bake.tscn -- --living", secs: 40}
    music: "waltz (자기 것; §4)"
    sfx: "새것 58 (AUDIO.md '1.90.0의 거실 소리'; 파일 toy_lv_* 46 · toy_nut_* 22 · toy_mar_* 18 … 소리마다 테이크 여럿)"
    foes_100: {오뚝이: 10, 깜짝상자: 8, 배틀팽이: 14, 종이학: 24, 호두까기인형: 18, 꼭두각시: 8, 발레리나: 5, 비눗방울개구리: 12, 마트료시카대모: "1 (HP 4900, 중간 보스)"}
    rule: "모든 공격이 왈츠 박에 떨어짐 (WaltzClock 이 Music.l_time 을 읽음); 예고 ≥ 0.75마디"
    glare: {cap: "LivingArt.WHITE_CAP 0.74", mean_floor: "aim.gd MEAN_LIVING 0.30", ceil_shadow: "RoomArt.ceil_shadow (낮은 해가 벽 위로 들어오지 않게; 거실만)"}
    loops: ["toy_lv_turntable", "toy_lv_airship_prop", "toy_top_whine (팽이)", "toy_mat_spin (대모)"]   # 이 게임에서 Snd.loop 바탕 소리는 거실뿐 (그 밖엔 컷신 rotor)
    not_done: ["팀 모드 (LIVING_NODES/EDGES 는 호두까기 행진에 씀)", "아기 문 너머 현관은 그림만"]
    perf: {meshes: 91, tris: 315755}
```

## 3 · wiring (장난감 맵 하나가 닿는 곳)

```yaml
store.gd: ["ST_TOY_KITCHEN 17, ST_TOY_BATH 19, ST_TOY_LIVING 20", "TOY_MAP {9 room, 17 kitchen, 19 bathroom, 20 living}",
           STAGE_ORDER, STAGE_TAG, NEXT, NEEDS, "fix_save (순서에 없는 id 를 클리어에서 버림)", "기록 키 t<id>…"]
game.gd: "STAGES {id: name, enemy, goal, intro …}"
ui.gd: [NODE_AT, TRACKS, BUILT, "Ui._geom / _dot_r (메인메뉴 판의 칸 크기; 다섯 줄을 다섯 크기로 보는 검사 --only=bath,kitchen)"]
world.gd: "스테이지별 하늘·안개·해·노출 (17, 19, 20: toy true; fplusSun = Forward+ 배율)"
roomart.gd: ["RoomArt.map (지금 맵)", "공유 메시·재질, 모양 quad4/tri3/flat_poly/blob/잎", "ceil_shadow (거실만)"]
roomtex.gd: "공유 그림: soil bark bricks terracotta stone felt falls mix wrap_rect opaque … (1.92.0 에 마당에서 옮김)"
roomkit.gd: "메시 짓기, cap (밝기 한계)"
roomlight.gd: "구운 그늘 읽기·굽기"
toyroom.gd: "ToyRoom.hiding(p) → 맵마다 숨는 곳 (행진곡 'bed')"
toyfoes.gd: "populate_kitchen / populate_bathroom / populate_living (장난감 100)"
match.gd: "ToyMatch.<MAP>_NODES / _EDGES"
tacmap.gd: "작전 지도 이름·움직이는 것"
toyhud.gd: "ToyHud: 스테이지 5 싸움 화면 (아이 책상 물건 모양의 HUD), 종이 지도"
codex.gd: "CHIPS (… 5-1, 5-2, 5-3), 카드의 st 태그"
main.gd: ["_smoke() (--smoke: 모든 스테이지 2초씩)", "music_ctx → living_for | yard_for | village_for | savanna_for | music_for"]
tests: ["run.gd --only 묶음", "fight.gd MIN_KILLS / PIECES", "aim.gd 눈부심 MEAN_*", "room_light_bake.gd 플래그", "web_sound.js"]
docs: ["README 스테이지 절 + '만들기와 시험'", REVIEW.md, AUDIO.md, "CLAUDE.md 의 관련 시험 목록"]
commits: {kitchen: b193808, yard_add: 6fec675, bath: ec3ab0b, living: 6bd6786, living_music_wiring: 4477d1e, yard_remove: e21a765}
```

## 4 · music (BGM)

```yaml
route: "main.gd music_ctx(dt) (1374줄): game.rm (6 전투) → 6 브리핑 warm → living_for (20) → yard_for (스테이지 1) → village_for (스테이지 2, 1.94.0) → savanna_for (3·7·8, 1.96.0) → music_for (장난감 맵이면 'march', 브리핑·결과 'lobby')"
engine: "music.gd update(frame_dt, ctx, dt) 가 ctx.what 으로 나눔: 행진곡 _start_match / _begin_march / _march(adt, dt, ctx) / _stop_march, 왈츠 _start_living / _living / _stop_living, 6 _start_realm / _realm, 1 _start_yard, 2 _start_village / _village / _stop_village (1.94.0), 3 _start_savanna / _savanna / _stop_savanna (1.96.0); 미리 데우기 WARM / _warm_set (브리핑의 스테이지 한 벌, 한 프레임에 한 파일), 웹에서 다른 스테이지 것 놓아주기 _let_go → Snd.music_let_go (1.96.0); 상태 status() (시험이 읽음)"
sets:
  y_song:                         # 스테이지 1
    tool: tools/make_yard_music.py
    form: "160 BPM, 처음 30 s 한 번 + 48마디(72 s) 고리"
    reacts: false                 # 1.51.0 주인: 보통 노래
  village:                        # 스테이지 2 (1.94.0, C-2: 주인이 준 설계서대로)
    tool: tools/make_village_music.py
    check: "python3 tools/check_village_music.py   # 29가지: 길이, 이음매, 크기, 박, 신음·심장 소리가 묻히지 않는지"
    form: "D 프리지아 4/4 16마디; 두 벌: z 88 BPM (돌아다님) · zh 124 BPM (싸움); 바람 z_cabin 은 한 벌이 둘 위로"
    layers: {z: [drone, pulse], zh: [drone, pulse, perc, strings], both: cabin, stinger: z_screech}
    states: {idle: 조용함, near: "깨어난 좀비 28 m 안", hunt: "heat ≥ 0.6 (행진곡 규칙)", breach: "감염·중독, 오두막 안의 좀비, 8 m 안에 8, 성난 거대 좀비 25 m"}   # Music.Z_MIX, Music._z_next; 마을이 알려 줌: Main.village_now
    change: "싸움으로는 다음 박 (≤ 0.68 s), 돌아올 때는 두 마디 경계 (≤ 3.9 s); 넘어갈 벌을 미리 소리 없이 틀어 둠 (_z_cue_set → _z_open → _z_switch)"
    gain: 0.5
  savanna:                        # 스테이지 3, 3-1, 3-2 (1.96.0, C-4: 주인이 준 설계서를 참고함)
    tool: tools/make_savanna_music.py   # 45 s; --out, --preview
    check: "python3 tools/check_savanna_music.py   # 24가지: 길이, 이음매, 크기, 설계서의 화음과 선율 75음, 총소리 자리, 동물 울음이 묻히지 않는지"
    form: "F장조·D단조 122 BPM 4/4, 24마디 (47.2 s) 한 곡: 여명 1~4 · 웅장함 5~12 · 교전 13~20 · 휘파람 21~24"
    layers: {s_band: 젬베·칼림바·베이스, s_choir: 합창, s_flute: 플루트·휘파람, s_war: "싸움 (둔둔·손뼉·낮은 현·외침)", s_call: "길들였을 때 한 번 (3.56 s)"}   # S_MIX
    states: {calm: "여명 → 웅장함 → 휘파람 (교전은 건너뜀); 탈 수 있는 동물이 가까울수록 플루트·합창", fight: "덤비는 동물 22 m (이미 싸움이면 28 m, 돌진 40 m, 거대 고릴라 45 m)"}   # Main.savanna_now
    change: "곡의 다른 마디로 건너뜀: 싸움은 다음 반 마디 (≤ 0.98 s), 끝난 뒤 3.5 s 와 길들임은 다음 마디; 같은 네 층의 다른 한 벌을 0.7 s 전에 소리 없이 틀어 둠 (_s_plan → _s_cue_to → _s_open → _s_switch)"
    gain: 0.38
  march:                          # 스테이지 5, 5-1, 5-2 (공유)
    tool: tools/make_music.py
    form: "F장조 120 BPM 4/4, 16마디 = 32 s"
    layers: {box: 오르골·나무 블록, xylo: 실로폰·피치카토, beat: 나무 블록·캐스터네츠, bass: 봄웨커, tick: 시계, war: 카주·리코더·양철북·토이 피아노}   # m_*.ogg
    states: {spawn: 기지·대기, explore: 이동, bed: "숨는 곳 (저역 통과 900 Hz)", battle: 난전}   # Music.MIX
    extras: ["lobby (오르골; 브리핑·결과)", "leadin (양철북 2마디) → KICKOFF 4마디", "overtime o_* (150 BPM, +1반음, 자명종 o_alarm; 시간 모드 마지막 30 s)",
             "trumpet_us / trumpet_them (팀 모드)", "ot_bell", "가까운 폭발 → 테이프 늘어짐 1.5 s (TAPE, TAPE_LOW 0.62)"]
    gain: 0.25
  living:                         # 5-3
    tool: tools/make_living_music.py
    check: "python3 tools/check_living_music.py   # 54가지: 길이 32 s ±1 ms, 이음매, 크기 …"
    form: "G장조 3/4, 180 BPM (한 마디 = 1 s), 32마디"
    layers: [box, waltz, tick, melody, strings, war]   # l_*.ogg; L_MIX 상태별 + 가까운 발레리나가 box
    boss: "lb_*.ogg, LB_MIX 껍데기별; 껍데기가 깨지면 다음 박에 한 마디 건너뜀; 숨바꼭질에서 진짜가 자장가(3D)"
    extras: [l_lobby, "l_leadin (3마디)", "l_chime / l_strike (일곱 시)", "l_end (클리어: 1.8 s 동안 1/4 속도로)"]
    gain: 0.28
  realm:                          # 스테이지 6
    tool: tools/make_realm_music.py
    form: "rf / rt / rp, 벌마다 4 스템, 90 BPM 16마디"
files: "godot/music/*.ogg 61개, 17.8 MB (1.96.0; ffmpeg -page_duration 100000: 가운데에서 틀 때 0.1 s 만 읽음)"
start_rule: "같이 도는 층은 Music._begin 으로만 시작 (AudioServer.lock: 섞개의 한 걸음에 모두 들어감, 1.96.0); 웹은 Snd.music_together (한 순간) / Snd.music_moment (정한 순간)"
gen: "python3 tools/make_<x>_music.py → godot/music/*.ogg → godot --headless --path godot --import"
loop_rule: "층 길이 = 고리 길이 (±1 ms), 끝이 처음으로 매끈하게; 같이 도는 층은 길이가 같음"
web_rules:                        # Godot 웹 = 브라우저 WebAudio 의 샘플로 재생, 버스 효과 없음
  - "Snd.WEB_MIX: 브라우저 노드로 믹스 (팬·컴프레서·저역 Snd.music_lowpass)"
  - "한 프레임에 시작한 층은 한 순간에 시작 (Snd.music_together → lead); 박 자리는 Snd.music_moment"
  - "stream_paused 로 멈췄다 놓으면 웹에서 어긋남 (W-02) → 웹은 멈추지 않고 0.4 로 계속 (Music.l_can_hold)"
  - "샘플 등록은 하나씩 → 브리핑에서 미리 데움 (music_ctx 의 'warm' 키, Music._warm)"
  - "시간은 오디오 시계 (Snd.audio_clock), 프레임 dt 아님"
gaps: ["5-1 주방: 자기 BGM 없음", "5-2 욕실: 자기 BGM 없음", "행진곡 전용 --only 시험 묶음 없음 (§6)"]
```

## 5 · sfx (효과음)

```yaml
policy: "소리는 모두 코드로 만듦; 녹음해 받은 소리 없음 (AUDIO.md '소리를 만드는 방법')"
files: "godot/sounds/*.wav 766개 (1.99.0), 모두 모노 16비트 (22,050 Hz 452 · 44,100 Hz 314), 반 크기로 저장 (Snd.SCALE 0.5)"
gen:
  make_sounds.py: "Godot판만의 소리 (toy_*, ui_*, elf_*, rm_*, rhino_*, zebra_*, beast_hit); 시드 7; python3 tools/make_sounds.py <이름…>  # 이름만 주면 그것만"
  render_sounds.js: "브라우저판 소리 (src/03_core.js 를 헤드리스 크로미엄으로; src/ 는 고치지 않음)"
  make_zombie_sounds.py: "스테이지 2 좀비"
api:
  play: "Snd.play(name, gain, at, own)"
  toy: "Snd.toy(name, gain, at, pitch)"
  loop: "Snd.loop(name, gain, pitch)"
  variants: "Snd.takes(name)"
  limits: "목소리 한도 _free_voice, 같은 소리 간격 _crowded, 음 흔들림 _pitch"
doc_rule: "AUDIO.md 에 판마다 절 (새것 / 다시 쓴 것, 만든 방법, 크기)"
recorded_option: "스킬 game-asset-pipeline (sfx-guide.md, music-guide.md). 녹음 소리를 들이면 지금 방침과 다름 → AUDIO.md 에 제목·작가·ID·라이선스·바이트, 보고서에 밝힘"
gaps: ["주방·욕실 장치 소리는 모두 다시 쓴 것 (주방의 싱크대와 씨리얼만 제 소리, 1.97.0)", "주방·욕실 바탕 소리 (Snd.loop) 없음", "욕실: 물·환풍기·오리"]
```

## 6 · tests

```yaml
version_rule:                     # CLAUDE.md '어떤 시험을 돌릴지'
  "1.93.0 ~ 1.99.x": 관련 시험만
  "1.100.0": "대규모 (평소 시험 모두, 웹·계정까지) — 바로 전 판이 대규모였으면 관련만"
  "1.120.0": "대규모 + 최종 (final.tscn, final_aim.tscn, final_touch.tscn, final_fight.tscn, server.test.mjs --final): 함. 웹판의 시험은 1.119.0 이 마지막 (C-41)"
  next: "대규모는 1.130.0, 대규모 + 최종은 1.150.0"
  owner_says: "'최종 테스트 돌려' 이면 언제든"
  last_large: 1.120.0               # 1.110.0 다음; 1.111.0 ~ 1.119.1 은 관련만 (1.118.0 은 run 을 통째로). 다음 패치 1.120.1 은 관련만
  last_final: 1.120.0               # 120 이 30 의 배수라 대규모와 함께; 그 전에는 1.119.0 (주인의 말 "응 새 버전만 남기고 최종시험도 돌려." C-40), 1.111.0 (C-34), 1.110.0 (C-33), 1.90.0 (final.tscn 만은 1.103.0 에서도)
recommend_final: "없음 (1.120.0 에 다섯 모두 돌림, 실패 없음). 그 전: (1.119.0 에 다섯 모두 돌림; 처음에 실패한 둘은 주인의 말로 바뀐 동작이라 평소로 되돌려 고침, 어디서도 돌지 않던 여덟을 찾아 다시 돌게 함: tests/final/README.md). 그 전에 권하던 까닭: 스테이지 6 의 혼자 하는 코드도 협동에 맞추며 고침 (6-1·6-B 의 단독 모드 1.115.0; 6-A 의 악마 fiends.gd·mode_raid.gd, 6-2 의 mode_plain.gd 1.116.0; 같은 난수로 여덟 판이 앞뒤 한 줄도 다르지 않음), 2-2 의 거인이 사람의 자리를 묻는 함수와 바람걸음이 다음 자리를 고르는 함수도 (colossus.gd, windwalk.gd 1.116.1; 동작은 그대로). 1.113.0 뒤에 한 번 권함: 5-1·5-3 의 적의 코드 (kitchen/, living/, kitchen_foes.gd, living_foes.gd) 를 협동에 맞추며 혼자 할 때의 고장 다섯을 고침 (관련 시험은 모두 통과, 최종 시험은 돌리지 않음). 1.112.0 (협동) 은 혼자 하는 게임을 바꾸지 않아서 권할 것 없음. 1.111.0 에 다섯 모두 돌림 (모두 통과; 1.110.0 에는 옛 기대값을 보던 8 을 고쳐 평소로): 지금은 권할 것 없음. 그 뒤 최종 검사가 지키는 동작을 바꾸면 여기에 적음"
counts_1_92_0: {run: 366, aim: 42, aim_fplus: 5, touch: 15, web_sound: 33, final_run: 1296, final_aim: 9, final_touch: 24}
counts_1_93_0: {run: 375, aim: 44, touch: 17, final_run: 1302}   # 기록과 순위 run 15 · aim 2 · touch 2 더함, run 6 을 최종으로
counts_1_94_0: {run: 391, web_sound: 40, final_run: 1302}   # 스테이지 2 음악 run 16 · fight 2 에 1 · web_sound 7 더함; run 은 통째로 돌림 (391, 159 s)
counts_1_95_0: {run: 377, aim: 47, touch: 19, final_run: 1333}   # 시점과 주인공 run 17 · aim 3 · touch 2 · fight 의 view3 넷과 third 넷 더함, run 31 을 최종으로; run·aim·touch 를 통째로 돌림
counts_1_95_1: {run: 378, aim: 47, touch: 19, final_run: 1333}   # 창 끝의 단추가 커질 때 테두리가 잘리던 것 (ui.gd SHEET_ROOM) 을 고치고 run 의 view3 에 1 더함
counts_1_96_0: {run: 398, aim: 47, touch: 19, web_sound: 48, final_run: 1335}   # 스테이지 3 음악 run 22 · fight 3·7·8 에 하나씩 · web_sound 8 더함, run 2 (1.77.1 의 총 쏘는 빠르기) 를 최종으로; run 과 web_sound 는 통째로, fight 는 음악이 있는 판을 돌림
counts_1_97_0: {run: 402, aim: 47, touch: 19, web_sound: 48, final_run: 1335}   # 5-1 의 씨리얼·싱크대와 5-3 의 책·투석기 run 4 (kitchen 2, living 2) · fight 의 sink (6) 더함; 관련 묶음만 돌림 (402 는 셈으로 낸 수)
counts_1_98_0: {run: 417, aim: 47, touch: 19, web_sound: 48, final_run: 1335}   # 스테이지 3 의 코뿔소 run 14 (rhino) 와 하늘 run 1 (sky) 더함; 관련 묶음만 돌림 (417 은 셈으로 낸 수)
counts_1_99_0: {run: 410, aim: 47, touch: 19, web_sound: 48, final_run: 1364}   # 스테이지 3 의 얼룩말 run 13 (zebra), 동물의 피 run 9 (blood), 코뿔소의 걸음 run 1 (rhino) 더함, 예전 얼룩말의 모양을 보던 최종 1 지움, 50번을 채운 30 (1.77.1 의 화염방사기 1, 1.78.0 의 4-1, 1.80.0 의 코인 등) 을 최종으로 옮김; run 은 통째로 돌림 (410, 12월 23일)
counts_1_99_1: {run: 410, aim: 48, touch: 19, web_sound: 48, final_run: 1366}   # 하늘과 3-1 의 먼 산 run 2 (sky) · aim 1 (sky; vulkan 으로도 따로) 더함, run 2 (roomlook 1, coin 1) 를 최종으로 옮김; run 과 aim 을 통째로 돌림 (aim 719 s, LIMIT_S 900)
counts_1_120_0: {run: 1129, aim: 72, aim_vulkan: 38, touch: 27, fight: 107, living_bots: 4, coop_check: 88, coop_relay: 19, cloud: 15, server: 71, live: 15, web_test: 12, final_run: 1581, final_aim: 14, final_touch: 25, final_fight: 6, final_server: 29}   # 대규모 + 최종. touch 는 28 / 24 로 돌린 뒤 하나가 50번을 채워 옮김 (27 / 25 로 다시 돌림). run 은 coopgive 11 과 coopunseen 1 을 더하고 3 을 최종으로; 1.118.0 ~ 1.119.1 에 적은 수는 run_side.py 가 묶음마다 붙이는 줄 14개쯤을 함께 센 것
counts_1_119_1: {run: 1134, final_run: 1578}   # 관련 시험만. run 은 trust 6 과 release 1 을 더함 (셈으로 낸 수)
counts_1_119_0: {run: 1127, coop_check: 87, coop_relay: 19, final_run: 1578, final_aim: 14, final_touch: 24, final_fight: 6, web_sound_final: 21}   # 관련 시험만 + 최종 시험 다섯 (주인의 말). run 은 coopguns 8 과 release 1 을 더하고 최종에서 2 를 되돌림 (셈으로 낸 수)
counts_1_118_0: {run: 1116, coop_check: 87, coop_relay: 19, server: 80, live: 13, final_run: 1580}   # run 은 통째로 돌림 (cash 14, coopcamp 6, coopunseen 1 을 더하고 living 2 를 최종으로); 나머지는 관련 시험만 (118 은 10 의 배수가 아님)
counts_1_117_0: {run: 1097, coop_check: 87, coop_relay: 19, final_run: 1578}   # 관련 시험만 (117 은 10 의 배수가 아님). run 은 스테이지 8 의 103 (korea 80, palace 15, barracks 8) 과 ascreens 1 을 더함; 1.118.0 에서 통째로 세어 거꾸로 낸 수 (전에 적은 1133 은 묶음마다 붙는 넉 줄을 함께 센 것)
counts_1_116_1: {run: 977, coop_check: 87, coop_relay: 19, final_run: 1578}   # 관련 시험만. run 은 coopunseen 3 을 더함
counts_1_116_0: {run: 974, coop_check: 87, coop_relay: 19, final_run: 1578}   # 관련 시험만 (116 은 10 의 배수가 아님). coop_check 는 이야기 스물다섯 (6-A, 6-2 를 더함); run 은 coophost 7 을 더함
counts_1_115_0: {run: 967, coop_check: 79, coop_relay: 19, final_run: 1578}   # 관련 시험만 (115 는 10 의 배수가 아님). coop_check 는 이야기 스물셋 (6-1, 6-B 를 더함); run 은 협동 검사와 lonepuff 를 더하고 둘을 최종으로 옮겨 8 늘어남
counts_1_114_0: {run: 959, coop_check: 70, coop_relay: 19, final_run: 1576}   # 관련 시험만 (114 는 10 의 배수가 아님). coop_check 는 이야기 스물하나 (f1 최종장1, f2 최종장2 를 더함); run 은 협동 검사 21 과 groundtwo 3 으로 9 늘어남
counts_1_113_0: {run: 950, coop_check: 62, coop_relay: 19, final_run: 1576}   # 관련 시험만 (113 은 10 의 배수가 아님). coop_check 는 이야기 열아홉 (4-1 ~ 4-3, 5 ~ 5-3 을 더함); run 의 수는 그대로 (협동 검사 15 가 PLAYED 를 읽음)
counts_1_112_0: {run: 950, coop_check: 36, coop_relay: 19, final_run: 1576}   # 관련 시험만 (112 는 10 의 배수가 아님); run 은 협동 15 를 더하고 10 을 최종으로 옮김. coop_check 는 게임 두 벌 ~ 네 벌로 하는 열두 이야기 (tests/coop_check.js), coop_relay 는 server/test/coop.test.mjs
counts_1_111_0: {run: 945, touch: 28, final_run: 1566}   # 관련 시험 + 최종 시험 (주인의 말 C-34). run 은 셈으로: 920 + 26 (bossbook 10, bosspages 1, bossfacts 15) - 1 (하늘 검사를 최종으로 옮김); 나머지는 1.110.0 과 같음
counts_1_110_0: {run: 920, aim: 72, touch: 27, fight: 95, web_sound: 36, living_bots: 4, server: 70, final_run: 1565, final_aim: 14, final_touch: 24, final_fight: 6, final_web_sound: 21}   # 대규모 시험 + 최종 시험 (주인의 말 C-33). 최종장 run 109 · fight 4, 프레임 우선·자동 run 5 (pc), 그림을 들여오는 설정 run 1 (packs), 5-3 의 튕김과 인형의 자리 run 3 (lfoes) 더함; 최종 14줄을 평소로 되돌리고 50번을 채운 13 을 최종으로; run 은 tools/run_side.py 로 넷에 나눠, 그리고 하나로 한 번
counts_1_109_1: {run: 801, aim: 61, touch: 27, fight: 91, web_sound: 36, final_run: 1566, final_aim: 14, final_touch: 24, final_fight: 6, final_web_sound: 21}   # 관련 시험만: 설정의 "그래픽"에 적힌 화질 기준 (주인의 말 C-32; ladder 의 최종 하나를 평소로 다시 쓰고 pc 에 하나 더함; 셈으로 낸 수)
counts_1_109_0: {run: 799, aim: 61, touch: 27, fight: 91, web_sound: 36, final_run: 1567, final_aim: 14, final_touch: 24, final_fight: 6, final_web_sound: 21}   # 관련 시험만: 총의 예비탄 run 3 (rounds) 더함, 최종 다섯의 기대값을 고침, 50번을 채운 run 29 (coinlog 16, zmusic 11, rhino 2) 를 최종으로 (799 는 셈으로 낸 수: 828 - 29); run 은 통째로, fight 는 1·2-1·2-N·2-2·5, aim 은 guns
counts_1_108_0: {run: 825, aim: 61, touch: 27, fight: 91, web_sound: 36, final_run: 1538, final_aim: 14, final_touch: 24, final_fight: 6, final_web_sound: 21}   # 관련 시험만: 새 제목과 저장 폴더 run 4 (name) · web_sound 1 더함, 50번을 채운 run 21 (smusic 8, view3 13) · touch 3 · aim 5 (초기화면) · web_sound 21 (소리 섞기, 스테이지 5 음악, 스테이지 1 노래; 최종 모드 --final 을 새로 만듦) 을 최종으로; run 은 name·accounts·font·starting·release·packs·coinshop·smusic·view3, touch 와 aim 은 title, 서버 시험을 돌림 (825·61·27 은 셈으로 낸 수)
counts_1_107_0: {run: 842, aim: 66, touch: 30, fight: 91, web_sound: 56, final_run: 1517, final_aim: 9, final_touch: 21, final_fight: 6}   # 관련 시험만의 차례지만 다섯 세션을 합쳐 run·fight·touch 를 통째로, aim 은 통째로(opengl3)와 묶음마다(vulkan) 돌림. 합친 세션들의 run 201 (스테이지 1·1-2 의 사람과 1-3 결투, 2-N, 4 의 우주선과 순찰 로봇, 6 의 보상과 비기) 더함, 50번을 채운 run 17 을 최종으로 옮김. aim 의 patrol·worn·pc·finest 는 통째로 돌릴 때는 안 나옴
counts_1_106_0: {run: 646, aim: 58, touch: 25, fight: 68, web_sound: 56, final_run: 1512, final_touch: 21, final_fight: 6}   # 관련 시험만의 차례지만 그림과 총·손을 모든 스테이지에서 고쳐 run·fight 를 통째로, aim 은 묶음마다 두 렌더러로 돌림. 설치판의 최고 run 7 · aim 3 (finest; vulkan 만, 통째로 돌릴 때는 안 나옴), 1인칭의 두 팔 run 4 (arms), 끌 때 run 1 (shut), 싸우는 화면의 숫자와 빛을 더하는 셰이더 run 2 (edge), 켜지는 동안과 처음 가는 스테이지 run 2 (starting) 더함, 50번을 채운 run 13 (코뿔소 9 등) 과 touch 1 (초기화면) 을 최종으로 옮김
counts_1_105_0: {run: 643, aim: 58, touch: 26, fight: 68, web_sound: 56, final_run: 1499, final_fight: 6}   # 관련 시험만의 차례지만 그리는 방식을 거의 모든 곳에서 고쳐 run·fight 를 통째로, aim 은 묶음마다 두 렌더러로 돌림. PC 판의 낮음 run 37 (pc) · aim 4 (pc; opengl3 4, vulkan 3; 통째로 돌릴 때는 안 나옴), 광선검 조직원의 소매뼈 run 1 (saber) 더함, 50번을 채운 run 11 (5-2 욕실의 적·놀이·보스·화면) 을 최종으로 옮김; 최종 검사 하나 (낮음 아래의 단계) 의 기대값을 주인의 말대로 바꿈
counts_1_104_1: {run: 613, aim: 58, touch: 26, fight: 68, web_sound: 56, final_run: 1488, final_fight: 6}   # 관련 시험만: 기린·코끼리의 다리가 몸에 이어지는지 run 1 (tame) 더함; run 은 tame·blood·view3, fight 는 3·7·8·view3 places, aim 은 tame (두 렌더러)
counts_1_104_0: {run: 612, aim: 58, touch: 26, fight: 68, web_sound: 56, final_run: 1488, final_fight: 6}   # 관련 시험만: 길들인 동물의 초록 테두리 run 4 · aim 2 (tame) 더함, 50번을 채운 fight 2곳·3줄 (6-B 의 건물 소환전 둘, 6-A) 을 최종으로 (FINAL_PIECES 에 판 셋); run 은 tame·zebra·lion·rhino·blood·closing·sky·view3, fight 는 3·7·8·view3 places 와 옮긴 셋, aim 은 tame·sky 를 두 렌더러로 돌림 (612·58·68 은 셈으로 낸 수)
counts_1_103_0: {run: 608, aim: 56, touch: 26, fight: 71, web_sound: 56, final_run: 1488, final_fight: 3}   # 관련 시험만: 스테이지 3 의 사자 run 19 (lion) 과 끌 때의 층·다시 시작할 때의 메모리 run 2 (closing) 더함, 50번을 채운 run 36 (코인 상점 16, 동료 응애 8, 발자국 5, 1-1·1-2 의 모습 3, 좀비 2, 거실 예고 1, 작전 판 1) 과 fight 1 (keys) 을 최종으로; run 과 fight 는 통째로 (여러 번), aim 은 sky·drone·queen, 웹 시험 둘을 돌림. 마지막 run 뒤에 50번을 채운 fight 2곳 (6-B 소환전 fight.gd:390, 6-A fight.gd:415) 은 다음 버전에 옮김 (FINAL_PIECES 에 그 판의 이름도)
counts_1_102_0: {run: 623, aim: 56, touch: 26, fight: 72, web_sound: 56, final_run: 1452, final_touch: 20, final_aim: 9, final_fight: 2}   # 관련 시험만의 차례지만 보조 세션 여섯을 합쳐 모두 돌림 (최종만 안 돌림). 더한 묶음: queen, saucer, saber, vulcan, an2, saetbyol, headpop, rampart, colossus, giant, packs, torn; law 는 55; 50번을 채운 run 36곳을 최종으로
counts_1_101_0: {run: 486, aim: 53, touch: 25, fight: 64, final_run: 1416, final_touch: 20, final_fight: 2}   # 관련 시험만이지만 두 브랜치가 거의 모든 곳을 건드려 run·fight·aim·touch 를 통째로 돌림. 주방 적 run 55 (kfoes; 합치며 더한 바람걸음 2 까지), 스테이지 6 의 법칙 run 39 (law) + 다시 쓴 12 · aim 3 · fight 의 lonekeys·law 더함, 50번을 채운 run 21 (zombie 13, accounts 5, living 3) 과 fight 2 (flame, sling) 를 최종으로 옮기고 fight 의 최종 모드를 만듦
counts_1_100_1: {run: 400, final_run: 1409}   # 관련 시험만 (바로 전 1.100.0 이 대규모): run 통째 (설치 파일의 주소 검사 1 더함, 50번을 채운 거실 적 1 과 ultra 6 을 최종으로 옮김) · web_myzak 18 · 스모크
counts_1_100_0: {run: 406, aim: 50, touch: 19, fight: 62, web_sound: 51, final_run: 1402}   # 대규모 시험. 드론 A run 18 (drone) · aim 2 (drone; vulkan 으로도 따로) · web_sound 3, 할아버지 조직원 run 14 (elder) 더함, 50번을 채운 run 36 (living 29, ultra 6, 30cm 자 1) 을 최종으로 옮김; aim 은 평소 시험과 나란히 돌려 877 s, touch 는 Vulkan 의 시험과 나란히 871 s: 둘 다 LIMIT_S 900 에 거의 닿으니 다음 대규모 시험에서는 창 시험을 하나씩만 돌리거나 한도를 올릴 것
ledger: "godot/tests/final/ledger.json: 시험이 바꾸면 그 작업 커밋에 넣음; python3 tools/final_tests.py (50번+ 무실패면 move)"
by_area:
  kitchen: ["run.tscn -- --only=kitchen (22)", "run.tscn -- --only=kfoes (55, 45 s; 1.101.0; 적 열 종: 적만 바꾸면 이것만)", 'fight.tscn -- --one="fight 17" (봇 4+)', 'fight.tscn -- --one="sink" (싱크대의 물보라와 소리, 씨리얼; 1.97.0)', "aim.tscn -- --only=toy (compat), --only=fplus (vulkan)", "모양 바꾸면 빛 굽기 --kitchen"]
  bath: ["run.tscn -- --only=bath (20)", 'fight 19 (3+)', "aim toy / fplus", "모양 바꾸면 --bathroom", "작전 판 칸 바꾸면 --only=bath,kitchen"]
  living: ["run.tscn -- --only=living (55; lscreens / lmusic / lfoes)", 'fight 20 (3+)', "living_bots.tscn (~3 min; 적 수치·배치)", "aim toy / fplus", "모양 바꾸면 --living",
           "음악: python3 tools/check_living_music.py + node godot/tests/web_sound.js"]
  village_music: ["run.tscn -- --only=zmusic (16, 12 s; 1.94.0)", 'fight 2', "node godot/tests/web_sound.js", "음악을 다시 만들면 python3 tools/check_village_music.py"]
  savanna_music: ["run.tscn -- --only=smusic (22, 14 s; 1.96.0; 모든 음악의 층이 함께 시작하는지도)", 'fight 3', 'fight 7', 'fight 8', "node godot/tests/web_sound.js", "음악을 다시 만들면 python3 tools/check_savanna_music.py", "music.gd 의 _begin·_warm_set·_let_go 를 바꾸면 --only=smusic,zmusic,lmusic"]
  rhino: ["run.tscn -- --only=rhino (15, 20 s; 1.98.0)", 'fight 3', 'fight 7', 'fight 8', "소리를 바꾸면 node godot/tests/web_sound.js", "모양·피부를 바꾸면 tools/rhino/build.sh (주인의 사진 다섯 장 필요)"]
  zebra: ["run.tscn -- --only=zebra (13, 20 s; 1.99.0)", 'fight 3', 'fight 7', 'fight 8', "타는 모습이면 fight 'view3 places'", "소리를 바꾸면 node godot/tests/web_sound.js", "모양·줄무늬를 바꾸면 tools/zebra/build.sh (주인의 영상 둘 필요)"]
  pc: ["run.tscn -- --only=pc,ladder (43+3, 1 min; 1.105.0, 1.110.0; 설치 파일의 낮음·PC 설정·미리 그려 두기)", "aim.tscn -- --only=pc 를 opengl3 와 vulkan 둘 다로 (5 / 4, 2~3 min; aim 을 통째로 돌릴 때는 안 나옴)", "얼마나 무거운지: bench.tscn (README '얼마나 무거운지 재기')"]
  finest: ["run.tscn -- --only=finest (7, 30 s; 1.106.0; 설치판의 최고: 다른 단계·자동·웹에서는 모든 값이 제자리인지, 풀이 나지 않는 곳, 등불의 그림자, 총알 자국, 스테이지 6 의 불, 멀리 있는 장난감의 키·맞는 자리·총구가 그려진 자세의 것인지)", "aim.tscn -- --only=finest 를 vulkan 으로만 (3; 풀이 고리와 물건을 가리지 않는지, 바닥에 비치는지, 그림자)", "스테이지 5 의 방의 재질이면 aim.tscn -- --only=fplus --room=… (눈부심)"]
  arms: ["run.tscn -- --only=arms,view3,packs (4; 1.106.0; 1인칭의 두 팔)", 'fight "view3 hands"', "총의 모양·손의 자리를 바꾸면 tools/arms/build.sh"]
  shut: ["run.tscn -- --only=shut (1, 15 s; 1.106.0; 엔진이 셰이더를 만드는 중에 꺼도 끝나는지; tests/close.tscn 을 따로 켬)"]
  edge: ["run.tscn -- --only=edge (2, 몇 초; 1.106.0; hud.gd 의 큰 글의 어두운 테두리, 빛을 더하는 셰이더마다 fog_disabled)"]
  starting: ["run.tscn -- --only=starting (2, 몇 초; 1.106.0; 시작 그림 boot.png, 작전 판의 '처음 한 번만 그림을 준비합니다')", "시작 그림은 python3 tools/make_boot.py"]
  tame: ["run.tscn -- --only=tame (5, 15 s; 1.104.0, 1.104.1; 길들인 동물의 초록 테두리, 기린·코끼리의 다리가 몸에 이어지는지)", "aim.tscn -- --only=tame 을 opengl3 와 vulkan 둘 다로 (2, 52 s 와 107 s)", 'fight 3', 'fight 7', 'fight 8', "타는 것을 바꾸면 fight 'view3 places'", "탈 수 있는 동물의 몸 (메시의 body 표시, 안장 ZebraTack), 카메라의 층, Gfx.PRIO_* 를 바꿀 때도"]
  blood: ["run.tscn -- --only=blood (9, 20 s; 1.99.0)", 'fight 3', 'fight 7', 'fight 8']
  sky: ["run.tscn -- --only=sky (3, 15 s; 1.98.0, 1.99.1)", "aim.tscn -- --only=sky 를 opengl3 와 vulkan 둘 다로 (1, 2~3 min; 1.99.1)", "안개·그늘·반투명한 것의 셰이더 (gfx.gd FOG_SHADER·SHOWN_GLSL·SKY_BACK, aoview.gd) 나 World.FAR 를 바꿀 때도", "Forward+ 의 연기만: aim.tscn -- --only=fplus --room=smoke"]
  drone: ["run.tscn -- --only=drone (18, 25 s; 1.100.0; 스테이지 4-1·4-2 의 드론 A)", "aim.tscn -- --only=drone 을 opengl3 와 vulkan 둘 다로 (2, 20~50 s)", 'fight 4', "소리를 바꾸면 node godot/tests/web_sound.js", "모양·칠을 바꾸면 tools/drone/build.sh (사진 없이도 됨)"]
  elder: ["run.tscn -- --only=elder (14, 15 s; 1.100.0; 스테이지 1 의 100명 가운데 24명)", 'fight 1', 'third 1', "모양·칠을 바꾸면 tools/elder/build.sh (주인의 그림 셋과 MakeHuman 의 자료 필요)", "스테이지 1 에 미리 준비하는 것은 할아버지 것뿐 (run.gd _bare): 새 모델을 더하면 rhino·zebra·drone 의 '미리 준비' 검사도 봄"]
  law: ["run.tscn -- --only=law (55, 2 min; 1.101.0, 1.102.0; 스테이지 6 의 법칙·바람걸음·천리안 조준경·드워프의 포탑과 망치와 방어막)", 'fight.tscn 의 "lonekeys" "raidkeys" "fight 10" "fight 16" "law" "forge"', "aim.tscn -- --only=law (opengl3), --rendering-driver vulkan … --only=law --fplus", "touch.tscn -- --only=realm, --only=law", "저장의 law 를 바꾸면 accounts,records 와 server 의 game.test.mjs", "적의 공격을 새로 만들면 Player.slip 을 먼저 물음 (LivingFoes.hit_you 가 false 면 딸린 것도 하나도 없게): README '바람걸음'"]
  queen: ["run.tscn -- --only=queen (20; 1.102.0; 4-2 의 여왕벌드론)", "aim.tscn -- --only=queen 을 opengl3 와 vulkan 둘 다로", 'fight 4', 'fight 14', "드론 A 와 함께 쓰는 것이면 --only=drone,queen", "소리·음악이면 node godot/tests/web_sound.js", "모양을 바꾸면 tools/queen/build.sh"]
  saucer: ["run.tscn -- --only=saucer (5, 30 s; 1.102.0; 4-3 응애의 비행접시·별·레이저 라이플)", "응애의 얼굴·몸을 바꾸면 --only=pal 도"]
  torn: ["run.tscn -- --only=torn (1; 1.102.0; 스테이지 5 브리핑의 뜯긴 포장)"]
  closing: ["run.tscn -- --only=closing (3; 1.103.0; 2-2 의 거인은 1.105.0; 그림자용 메시와 3인칭에서 감추는 것이 Forward+ 에서 layers 0 이 되지 않는지: Gfx.stand_layers; 스테이지를 다시 시작하면 앞 판의 적·몸·떼·거인·스테이지 6 의 싸움과 맵이 메모리에서 사라지는지, 열 스테이지: Foe.gone, World.dispose, Realm.clear; BUGS.md 의 1.103.0)"]
  saber: ["run.tscn -- --only=saber (23; 1.102.0, 1.105.0; 1-2 의 광선검 조직원)", 'fight 5', "할아버지와 함께 쓰는 것이면 --only=saber,elder", "모양·칠·몸짓을 바꾸면 tools/saber/build.sh (주인의 그림 셋 등 필요)"]
  headpop: ["run.tscn -- --only=headpop,zombie (10 + ; 1.102.0)", 'fight 2']
  rampart: ["run.tscn -- --only=rampart (23, 30 s; 1.102.0; 2-1)", 'fight 21', "벽·초소의 모양이면 'view3 camera'", "수를 바꾸면 ui.gd NOTE[21] 과 codex.gd 도"]
  colossus: ["run.tscn -- --only=colossus (32, 90 s; 1.102.0; 2-2)", 'fight 22', "하늘·안개면 --only=sky 두 렌더러로", "모양·칠을 바꾸면 tools/colossus/build.sh"]
  giant: ["run.tscn -- --only=giant (12; 1.102.0; 5-2 의 보스와 컷씬)", 'fight.tscn -- --one="giant"', "대사면 --only=font", "모양·칠을 바꾸면 tools/giant/build.sh (주인의 그림 넷 필요)"]
  final_chapter: ["run.tscn -- --only=vulcan,an2,saetbyol,singung,troops (7 + 11 + 11 + 11 + 7; 모델들)", "최종장1: run.tscn -- --only=airbase,battery,afilm,ascreens (24 + 15 + 3 + 12, 3 min), fight.tscn --one=\"fight 25\"", "최종장2: run.tscn -- --only=ground,goals,gscreens (11 + 9 + 10, 2 min), fight.tscn --one=\"fight 26\"", "화질 두 끝: --only=grades (5)", "봇: raid_bot.tscn, ground_bot.tscn", "눈으로: vulcan_show, an2_show, saetbyol_show, singung_show, troop_show, final_show .tscn"]
  packs: ["run.tscn -- --only=packs (3, 몇 초; 1.102.0)", "모델을 만들거나 빛을 구우면 ./tools/pack_res.sh 부터"]
  view3: ["run.tscn -- --only=view3 (18; 1.95.1)", 'fight.tscn --one="view3 camera" / "view3 hands" / "view3 keys" / "view3 places" / "third 1" "third 2" "third 4" "third 9"', "aim.tscn -- --only=view3 (3)", "touch.tscn -- --only=view3 (2)",
          "총·장난감 총의 모양이나 재장전을 바꾸면 'view3 hands' (손이 총에 붙어 있는지)"]
  room5_look: "run.tscn -- --only=roomlook,toyroom; aim --only=toy"
  march_music: "검사는 run.gd _music() (6403줄부터, Main.music_for 와 Music 상태) — 전용 --only 묶음 없음 → run.tscn 전체 (3 min) 또는 _only 에 묶음을 새로; node godot/tests/web_sound.js 도"
  screen_text: "run.tscn -- --only=font; 스테이지 5 손글씨 글꼴에 없는 글자면 tools/make_toy_font.py"
  always: "build/linux/Yarr07.x86_64 --headless -- --smoke → 'smoke: ok' (스테이지마다 2초씩; 내놓는 판을 export 한 뒤)"
only_groups: [accounts, font, ladder, toyroom, skill, toyorder, noshop, steady, pal, coin, coinshop, coinlog, cash, coopcamp, records, roomlook, ultra, zombie, replay, steps, kitchen, kfoes, bath, living, lscreens, lmusic, lfoes, zmusic, smusic, view3, rhino, sky, zebra, lion, blood, drone, elder, release, law, queen, saucer, vulcan, an2, saetbyol, saber, headpop, rampart, colossus, packs, giant, torn, closing, tame, pc, arms, finest, shut, edge, starting, men, ship, duel, duelyou, duelhim, duelsee, endless, patrol, worn, undead, name, bugs, rounds, singung, airbase, battery, afilm, ascreens, troops, ground, goals, gscreens, grades]   # noshop 은 1.93.0 부터 최종 시험에만: final.tscn -- --only=noshop; records 와 view3 는 run·touch·aim 에 (1.93.0, 1.95.0); sky 와 drone 은 run 과 aim 에 (1.99.1, 1.100.0; aim 의 것은 opengl3 와 vulkan 둘 다로); tame 과 pc 도 run 과 aim 에 (1.104.0, 1.105.0; aim 의 pc 는 --only=pc 라고 할 때만); finest 도 run 과 aim 에 (1.106.0; aim 의 것은 vulkan 으로 --only=finest 라고 할 때만)
glare_one_room: "aim.tscn -- --only=toy|fplus --room=kitchen|bath|living (1.97.0; fplus 는 방마다 2분쯤, 셋 모두면 10분 넘게); 연기만은 fplus --room=smoke (1.99.1)"
glare_rule: "거의 흰 픽셀 (밝기 > 0.92) 화면 3% 미만, 두 렌더러 모두; 평균 밝기 하한 MEAN_*; 칠·플라스틱은 *Art.WHITE_CAP / RoomKit.cap"
times_min: {run_full: 15, run_side: 10, final: 5, fight: 8, aim_full: 13, touch_full: 7, web_sound: 6, living_bots: 7}   # run_side 는 1.120.0 에 (7 ~ 10; 1.118.0 에는 13), run·final·fight 는 1.110.0 에, 나머지는 1.100.0 에 다른 시험과 나란히 돌려 잰 것
sizes_1_120_0: {setup_exe: 289922426, app: 227865154}
sizes_1_119_1: {setup_exe: 289907732, app: 227852866}   # 웹판은 만들지 않음
sizes_1_119_0: {setup_exe: 289794833, app: 227729774, index_pck: 93766300, final_pck: 65126868, korea_pck: 8460132, giant_pck: 11353608}   # index.pck 은 한도까지 11091300 바이트 남음
sizes_1_118_0: {setup_exe: 289792647, app: 227725678, index_pck: 93762508, final_pck: 65126868, korea_pck: 8460132, giant_pck: 11353608}   # index.pck 은 한도까지 11095092 바이트 남음
sizes_1_117_0: {setup_exe: 289768076, app: 227696853, index_pck: 93737704, final_pck: 65126868, korea_pck: 8460132, giant_pck: 11353608}   # 스테이지 8 의 것 (korea.pck) 과 2-2 의 거인 (giant.pck) 을 웹판이 따로 받게 해서 index.pck 은 한도까지 11119896 바이트 남음
sizes_1_111_0: {setup_exe: 281091245, app: 218795327, index_pck: 104246848, final_pck: 65126868}   # index.pck 은 한도까지 610752 바이트 남음
sizes_1_110_0: {setup_exe: 281034737, app: 218741775, index_pck: 104191308, final_pck: 65126868}   # 1.109.1 은 152173747, 153498804, 103693744. index.pck 은 한도까지 666292 바이트 남음: 다음 브랜치를 합치면 넘을 수 있음 (12월 27일의 stage5 만 해도 게임에 20 MB 쯤을 더함: art/wife 9.7, sounds/vault_* 4)
sizes_1_106_0: {setup_exe: 124640032, index_pck: 93084984, artifact_MiB: 94.9}   # 늘어난 것은 1인칭의 두 팔 (고운 메시와 그림은 설치 파일에만). 1.105.0 은 113005637, 91554320, 93.4
sizes_1_103_0: {setup_exe: 112956570, index_pck: 91509244, myzak_zip: 97673082, artifact_MiB: 93.4}   # (1.105.0 부터 마이작 ZIP 을 만들지 않아 그 한도 100 MB 는 상관없음)
sizes_1_102_0: {setup_exe: 111611715, index_pck: 90014744, myzak_zip: 96329619, artifact_MiB: 92.1}   # 크기를 줄인 길은 README '묶음의 크기'
sizes_1_101_0: {setup_exe: 81660197, index_pck: 59591500, myzak_zip: 66322535, artifact_MiB: 63.5}   # 1.100.1 은 80601728, 58335808, 65233229, 62.4; 1.100.0 은 80602124 (릴리스의 것), 58335776, 65233274; 1.99.1 은 71280373, 48652700, 55789761
sizes_limit: "GitHub 은 파일 하나가 100 MiB(104,857,600) 를 넘으면 push 를 거절함; 아티팩트는 한 번에 64 MiB 까지 (넘으면 바뀌지 않은 engine.wasm 을 빼거나 두 번에 나눠 올림). 1.102.0 에 보조 세션 여섯을 모두 합침: 모델·구운 빛의 .res 를 한 덩어리로 묶고 (tools/pack_res.sh, 모델을 만들거나 빛을 구운 뒤 돌림) 최종장의 모델·그림·소리·음악은 1.110.0 부터 설치 파일과 앱에는 들어가고, 웹판만 따로 받음 (final.pck). 1.117.0 부터 스테이지 8·8-1 (korea.pck) 과 2-2 의 거인 (giant.pck) 도 (tools/stage_packs.sh, scripts/packlist.gd 의 표 = \"Web\" 의 exclude_filter; run.gd _packs 가 봄). 아껴 둔 것: 큰 그림 열 장의 lossy_quality 0.94 → 0.90 이면 3 MB 쯤. 저장소 전체는 6.4 GB (12월 26일, gh api repos/… .size; 12월 23일에는 5.2; GitHub 의 권장은 5 GB 아래, 많아야 10 GB). 거의 모두 지난 버전의 기록이고, 줄이는 법은 README 'GitHub 용량과 지난 기록' (C-31). 설치 파일은 1.100.1 부터 저장소에 넣지 않으므로 (아래 releases) 내놓을 때마다 웹판(index.pck)만큼, 60 MB 쯤만 늘어남. Setup.exe 는 릴리스에 있으니 100 MiB 를 넘어도 됨 (릴리스의 파일은 2 GiB 까지); 이제 먼저 차는 것은 index.pck (push 의 100 MiB)"
```

```yaml
releases:   # 1.100.1 부터 (주인의 말 C-14 '릴리스로 옮기기', C-15 'GitHub이 올리게 하기')
  what: "Yarr07-Setup.exe 는 GitHub Releases v<버전> 에만; 저장소의 download/ 에는 그 이름의 폴더(옛 주소로 온 사람을 보내는 쪽)만. Yarr07-myzak.zip 은 v1.104.1 의 것이 마지막 (1.105.0, 주인의 말 C-23 '이제 마이작판은 아에 만들지도 말고'; 만들던 tools/build_myzak.sh, tools/myzak.html, tests/web_myzak.js 는 1.109.0 뒤에 지움, 주인의 말 C-31)"
  why_actions: "클라우드 세션은 릴리스를 만들거나 고칠 수 없음 (gh api -X POST repos/…/releases 가 403 'Creating, editing, or deleting releases is not permitted for this session type'). 보고 받는 것(GET)은 됨"
  how: "main 에 새 version/name 이 올라오면 .github/workflows/release.yml → tools/release/release.sh new·engine·build·check·publish; 시험한 파일(tools/release/sha256.txt)과 바이트까지 같을 때만 냄"
  same_bytes: "music/*.import 61개를 저장소에 (그 안의 uid 는 처음 들여온 때의 내용으로 정해지고 곡을 다시 만들어도 그대로라 폴더마다 다름); main.tscn 의 노드에 unique_id (없으면 내보낼 때마다 난수); SOURCE_DATE_EPOCH = notes.md 첫 줄의 날짜; tools/windows_icon.ico. 새 곡은 .import 도 커밋. 1.101.0 부터 fonts/*.import 8개도 저장소에 (글자를 더한 글꼴은 여기서는 옛 uid, 새 폴더에서는 새 uid 라 1.101.0 의 첫 실행이 멈췄음), 나머지 .import 와 godot/.godot 은 build_godot.sh 가 지우고 새로 들여옴 (그동안 시험을 돌리지 않음)"
  look: "tools/release/release.sh status; 안 나왔으면 gh api repos/wonbin641/legendary-octo-waffle/actions/runs/<id>/jobs 와 그 기록"
  on_windows: "릴리스 뒤에 같은 workflow 의 두 번째 일 windows 가 GitHub 의 Windows 컴퓨터 (그래픽 카드 없음, WARP) 에서 tools/release/windows.sh 를 부름: 설치 /S, --headless -- --smoke, 세 번 켜기 (탐색기에서 파일을 골라 Enter; 고화질 · 처음 켠 낮음 = 스스로 한 번 다시 켜짐 · 두 번째 낮음), 저마다 Enter 로 스테이지 1 까지 가며 화면마다 몇 초 움직이고 멈췄는지 (moves/a little/still/stuck) 와 맨 앞에 온 때를 적음, 제거; 막지는 않음. 결과는 tools/release/release.sh windows (그림은 일의 기록에 실려 와 build/windows-check 에 풀림; 그래픽 카드가 없어 시간은 앞 버전의 기록과만 견줌; 1.106.0)"
```

## 7 · release (CLAUDE.md '브랜치와 내놓기' 순서)

```sh
# 1 버전: godot/export_presets.cfg (version/name, file_version, product_version "x.y.z.0") + godot/project.godot (config/version) + tools/release/notes.md (첫 줄 "# x.y.z (한국 날짜)", 새로워진 것 두세 줄)
# (웹판과 아티팩트는 1.119.0 이 마지막, C-41: tools/build_godot.sh 는 쓰지 않음)
./tools/build_windows.sh                             # GODOT 없으면 PATH 의 godot; NSIS 필요; 길면 백그라운드. 맨 먼저 tools/anew.sh (모든 파일을 새로 들여옴, 1.119.1)
./tools/build_android.sh                             # 테스트용 앱과 그 서명 (tools/release/apk.sig)
tools/release/release.sh tested                      # 설치 파일의 해시 → tools/release/sha256.txt (notes.md 첫 줄이 이 버전이어야 함)
godot --headless --path godot --export-release "Linux" "$PWD/build/linux/Yarr07.x86_64"
build/linux/Yarr07.x86_64 --headless -- --smoke      # smoke: ok
# 아티팩트 (1.119.0 까지 하던 것; 다시 올릴 일이 생길 때를 위해 남김): list_files → publish_files 두세 번 (한 번에 64 MiB 까지; base_version = 지금 판, shared_live=public, artifact_title="국방온라인: 야르07", label=x.y.z): 첫 번에 build/godot-artifact 의 새 조각 다섯 (g버전-1 ~ 5.wasm), 다음 번에 나머지 조각과 최종장의 묶음 (f<해시 8자>-1 ~ 6.wasm, 1.110.0 부터; 최종장의 파일이 그대로면 이름도 그대로라 다시 올리지 않음), 마지막 번에 index.html 을 올리고 옛 조각은 remove. 올린 결과의 warnings 에 "can't be reviewed" 가 있으면 조직 밖에서는 아티팩트가 통째로 열리지 않음: 그 파일을 고쳐 다시 올림 (1.110.0 에 조각 하나가 '<' 로 시작해 그랬음; build_godot.sh 의 cut_up 이 막음). 조각의 이름에 버전이 있어 (1.103.0) 올리는 사이에도 열려 있는 판이 온전함. engine.wasm · index.js · 소리 파일 둘은 엔진이 바뀔 때만
#   페이지의 <meta name="claude:search"> 는 서버가 바라는 짧은 설명 (tools/build_godot.sh 가 넣음, 1.100.0; 게임이 달라지면 고침)
python3 tools/make_review_bundle.py                  # 스크립트가 바뀌었으면 download/yarr07-code-review.zip 다시
git commit -F feature.txt                            # "Stage 5-1: … (x.y.z)" 영어, 본문에 무엇·왜; ledger.json·리뷰 묶음 포함
git add tools/release/sha256.txt tools/release/apk.sig
git commit -m "Release x.y.z: Windows installer and Android app"
git push origin demon-maps:main && git push origin demon-maps
# 세션 브랜치: 그 세션 시스템 프롬프트가 정한 이름. 강제 push 없이:
#   M=$(git commit-tree 'demon-maps^{tree}' -p origin/<session-branch> -p demon-maps -m "Merge …"); git push origin $M:refs/heads/<session-branch>
gh api "repos/wonbin641/legendary-octo-waffle/actions/runs?per_page=1" --jq '.workflow_runs[] | [.head_sha[0:7], .status, .conclusion]'
tools/release/release.sh status                      # push 하고 4분쯤 뒤: 릴리스가 나왔는지, 시험한 파일과 같은지, 받는 주소가 열리는지
tools/release/release.sh windows                     # 그 뒤 15분쯤: 진짜 Windows 에서 설치하고 켜 본 결과와 그림
# 커밋 꼬리줄은 그 세션의 지시대로. 그다음 한국어 보고서 (CLAUDE.md '보고서 형식')
```

## 8 · rules digest (원본은 CLAUDE.md)

```yaml
speech: "한국어 해요체; 라벨은 답의 첫 글 첫 줄에 한 번; 상태 줄·보고서에는 다시 안 씀"
pc_only: "서비스는 PC만; Android 앱은 1.107.0부터 테스트용으로 다시 만들어 릴리스에 올림(주인의 말 C-26), 옛 앱은 1.109.0 뒤에 지움(주인의 말 C-31); 휴대폰 브라우저 막지 않음; 1.81.0 앱이 같은 클라우드 저장을 읽고 다시 올려도 진행이 사라지지 않게"
no_touch: ["src/", "맨 위 index.html, game.js", "android/"]
tests: "돌린 시험은 모두 통과; 지우거나 느슨하게 하지 않음; 기대값은 요청된 동작일 때만 바꾸고 보고서에 적음; 새 기능엔 새 검사"
secrets: "키·비밀값은 저장소·채팅에 적지 않음 (환경 변수로만)"
pr: "요청이 있을 때만"
release: "끝난 일은 묻지 말고 바로 내놓기 (메인 세션만)"
sessions: "메인 (A, B, C…; 지금 C) 만 내놓음; 보조 C-ㄱ… 과 메타 ㄱ… 은 자기 브랜치에서 시험까지; 주인이 합치라면 메인이 git merge → '1.102.0' 을 번호로 → 시험 → 내놓기 (CLAUDE.md '여러 세션이 함께 일할 때', 1.98.0)"
report: ["첫머리 2~3문장", "링크 (Windows·테스트용 앱; 웹과 아티팩트는 1.119.0 이 마지막)", "알고 있는 약점 (맨 앞)", "내용 절", "그대로 둔 것", "하다가 고친 것", "확인한 것 (시험 수·고른 까닭)", "성능"]
pictures: "절마다 1~2장; 사람 손으로 못 해 봤음을 밝힘"
touch_ui: "CLAUDE.md 터치 UI 규칙 1~8 (44 px, 11 px 글자, 주황은 누를 것, 5 크기 + 카메라 구멍)"
skills: ["game-detail-bar (SKILL.md 59 KB, 무거움)", "game-asset-pipeline"]
```

## 9 · open items (B 가 끝날 때)

```yaml
- id: records_1_93_0
  what: "C-1 로 한 일: 스테이지 기록 = 코인 적은 순, 같으면 빠른 순, 다섯까지 (README '기록과 순위')"
  state: done
- id: village_music_1_94_0
  what: "C-2 로 한 일: 스테이지 2 의 음악 「문 두드리는 밤」 (AUDIO.md '1.94.0 스테이지 2의 음악')"
  state: done
- id: view3_and_heroes_1_95_0
  what: "C-3 으로 한 일: 3인칭 시점 (H) 과 남녀 주인공 (README '시점과 주인공')"
  state: done
  next: "주인이 고화질 사진을 주면 두 모델을 다시 만듦: heroart.gd 의 LOOKS, 또는 뼈 23개 (HeroArt 의 HIPS ~ TO_R 차례) 에 맞춘 메시 + 사진 그림; hero.gd·view3.gd·herostage.gd 는 그대로"
  code: {camera_aim_grips: view3.gd, poses: hero.gd, models: heroart.gd, screen: herostage.gd, eye: "main.cam (싸움)", picture: "main.vcam (그림)"}
  known_weak: ["총구가 바로 앞의 벽에 들어감", "6 의 종족 몸: 단검·튕기기 방패·든 폭탄이 3인칭에서 안 보임", "패드는 싸울 때 시점 버튼이 없음 (일시정지에서)"]
- id: rhino_1_98_0
  what: "C-7 로 한 일: 스테이지 3·3-1·3-2 의 코뿔소를 주인의 사진·영상대로 깎은 모델로, 달리기와 뿔로 받는 모션 (README '스테이지 3의 코뿔소')"
  state: done
  code: {pose_and_draw: rhinoart.gd, hooks: "animals.gd _rhino_build · HITS.rhino, enemies.gd Foe.art", dust: "fx.gd dust()", make: tools/rhino/}
  next: "얼룩말은 1.99.0 에 함 (아래)"
- id: zebra_and_blood_1_99_0
  what: "C-9 로 한 일: 스테이지 3·3-1·3-2 의 얼룩말을 주인의 영상 둘대로 깎은 모델로 (걷기~갤럽, 풀 뜯기, 안장), 모든 동물이 맞으면 피가 튐 (README '스테이지 3의 얼룩말', '동물의 피')"
  state: done
  code: {pose_and_draw: zebraart.gd, blood: blood.gd, hooks: "animals.gd _zebra_build · HITS.zebra, enemies.gd damage()·kill()·Foe.was/go, fx.gd blood·blood_ready·sparks/puff(…, seen), game.gd begin(), guns.gd beast_hit, view3.gd·hero.gd (등자)", make: tools/zebra/}
  next: "다른 동물(물소·하마·치타·호랑이·기린·코끼리·고릴라)은 예전의 상자 모습 → 코뿔소와 얼룩말과 사자(1.103.0)만 튐; 1.120.0 뒤부터 보조 세션 C-ㅁ 이 만듦 (주인의 말 C-43 \"동물들 C-ㅁ에서 만들게 해줘.\"): 자료는 주인이 C-ㅁ 에 올리고, 할 일과 지킬 것은 tools/animals.md, 메인 세션은 합치기만. 피를 끄는 설정은 없음 (주인이 말한 적 없음)"
- id: drone_and_elder_1_100_0
  what: "C-13 (주인의 말 \"둘 다 합쳐서 내놔\") 으로 한 일: C-ㄱ 의 드론 A (4-1 의 36대, 4-2 의 호위 10대; 모습·윙윙 소리·터지는 모션) 와 C-ㅁ 의 할아버지 조직원 (스테이지 1 의 100명 가운데 24명) 을 합침 (README '드론 A', '할아버지 조직원')"
  state: done
  code: {drone: "droneart.gd (모습·몸짓·부서지기), droneboom.gd (이펙트), robots.gd, snd.gd (HUM)", elder: "elderart.gd, elderbones.gd, game.gd (어느 초소: ElderArt.is_him), enemies.gd (Foe.elder·el)", make: "tools/drone/, tools/elder/, tools/make_drone_sounds.py"}
  known_weak: ["그래픽 카드 없이 잰 프레임: 드론 열둘 148 → 181 ms, 할아버지 24명 187 → 270 ms (웹 렌더러; 두 세션이 잼)", "할아버지의 흰 신발이 가로등 아래 눈 위에서 거의 안 보임", "드론 소리는 사람 귀로 못 들어 봄"]
  next: "C-ㄷ stage6-race 와 C-ㄹ stage5 는 1.101.0 에 합침 (아래)"
- id: releases_1_100_1
  what: "C-14·C-15 로 한 일: 설치 파일과 마이작 ZIP 을 저장소에서 GitHub Releases 로 옮기고, 새 버전마다 GitHub Actions 가 만들어 올리게 함 (README '릴리스', 위의 releases)"
  state: done
  next: "합칠 브랜치에 새 곡이 있으면 godot/music/*.import 도 커밋됐는지 봄 (없으면 GitHub 이 만든 것이 시험한 것과 달라 릴리스가 멈춤)"
- id: kitchen_foes_and_law_1_101_0
  what: "C-16 (주인의 말 \"오케이 지금 완료된 세션2개 합쳐\") 으로 한 일: C-ㄹ 의 주방 적 열 종 (5-1 의 100개 모두) 과 C-ㄷ 의 스테이지 6 의 법칙 (종족 하나로 끝까지, 단독 모드, 엘프의 바람걸음과 천리안 조준경) 을 합침 (README '처음 나오는 적 열 종', '스테이지 6의 법칙')"
  state: done
  code: {kitchen: "kitchen_foes.gd (공통 틀·배치), kitchen/kk_*.gd (종류마다 규칙), kitchen/*_art.gd (모습), kitchen_shots.gd, kitchen_haze.gd, kitchen_break.gd, king_bar.gd", law: "law.gd (규칙·REWARD), lawui.gd, racestage.gd, mode_lone.gd, farscope.gd·farart.gd·farstage.gd, player.gd (slip)"}
  met: "둘이 만난 곳: 바람걸음으로 피한 주방 적의 공격이 밀어냄·젖음·대왕의 비웃음을 남기던 것 → KitchenFoes.hit_you 가 피했는지 알려 주고 스무 가지가 모두 물음 (kfoes 의 끝 둘). 그리고 가까이 깨어 있는 장난감이 적으면 하나씩 부르는 새 규칙이 시험이 방 밖 (500, 0, 500) 으로 치운 것까지 깨워 돌아오게 하던 것 → 250 m 안의 것만 부름 (_press; 방 안은 그대로)"
  known_weak: ["사람이 해 보지 않음 (둘 다)", "새 주방은 잘 피하는 사람에게 예전보다 조금 쉬움", "천리안 조준경을 진짜 그래픽 카드로는 못 봄", "스테이지 6 의 최종 검사 여럿이 바뀌었는데 최종 시험은 아직 안 돌림"]
  owner_decides: "드워프·오크·악마로 끝까지 깬 보상 (law.gd 의 REWARD; 지금은 '보상은 아직 준비 중입니다', 먼저 깬 사람은 그날 받음)"
  next: "아직 안 합쳤던 브랜치 넷도 1.102.0 에 합침 (아래)"
- id: six_helpers_1_102_0
  what: "C-19 의 앞부분 (주인의 말 \"1.일단 세션들을 합친다.\") 으로 한 일: 보조 세션 여섯을 모두 합침. C-ㄷ stage6-race (드워프의 보상: 거대 룬 포탑·망치·방어막·면역), C-ㄱ stage4-drone-a (4-2 여왕벌드론; 4-3 응애의 레이저 라이플과 벽에서 터지는 별), C-ㄴ stage-final (최종장의 발칸·AN-2·샛별-4·샛별-9 모델과 샛별-4 의 소리; 쓰는 스테이지는 아직 없음), C-ㅁ stage1 (1-2 의 광선검 조직원 열다섯), C-ㄹ stage5 (5-2 의 보스 '전격의 거인' 의 모델과 처음 나오는 컷씬; 싸움의 규칙은 아직 없음), C-ㅂ claude/focused-cannon-ue6a4b (2-1 최후의 방벽, 2-2 거인의 폐허와 시체 거인, 머리 터짐)"
  state: done
  met: "만난 곳: 2-2 의 시체 거인이 드워프의 포탑을 아무 일 없이 뚫고 지나가던 것 → 주먹·발·팔·돌진·던진 차가 나와 같은 만큼 다치게 함 (Colossus._pal·_tower_struck). 2-1 에서는 포탑이 벽 난간에 42% 크기로 섬. 방 넷의 빛을 다시 구움 (5-1 냉장고의 앞 가운데 벌어진 줄을 고친 RoomKit.cushion 때문)"
  known_weak: ["모두 사람이 해 보지 않음 (봇과 자동 조작), 소리는 사람 귀로 못 들어 봄", "드워프의 보상이 있으면 스테이지 2 에서 거의 지지 않음 (감염·중독 면역)", "2-2 는 코인 없이 봇 열둘 가운데 둘만 이김", "1-2 의 광선검 열다섯이 한꺼번에 나오면 칼 든 조직원의 1.8~1.9배, 여왕벌은 4 m 앞에서 가장 높은 화질일 때 한 프레임 159 → 484 ms (이 컨테이너; 화질을 낮추면 가벼운 여왕벌이 나옴)", "최종 검사 열 곳 넘게 바뀜: 최종 시험을 권함"]
  owner_decides: "1-2 칼빛 (빨강 한 자루 / 파랑 두 자루 그대로?), 샛별-4 의 날개 길이 28.4 m (그림) 또는 35 m 쯤 (분석), 샛별-9 의 소리, 2-2 보스의 음악, 5-2 거인의 싸움, 오크·악마의 보상"
  next: "사자 (C-19 의 뒷부분) 는 1.103.0 에 함 (아래)"
- id: server_gives_1_120_0   # 앞의 forged_gifts (주인의 말 C-40: "이문제는 심각한 문제야. 버그노트에 가장 먼저 고쳐야될것으로 넣고.") 를 고친 것
  what: "C-41 (주인의 말 \"응 건네기를 계정 서버가 맡게 고쳐.\"; 하루 한도 번 돈 100만 원·무료 코인 5개는 제안대로 정해짐): 협동에서 돈과 코인을 건네는 것을 계정 서버가 맡음. 저장이나 게임을 고쳐 지어낸 것이 정직한 사람에게 들어가지 않음"
  how: "server/src/give.js (표 gives, 길 넷: GET /give?to=, POST /give, GET /give/<이름>, GET /gives): INSERT 하나가 장부·한도·계정을 모두 보고 한 번에 넣음 (ON CONFLICT DO NOTHING 이라 같은 이름은 두 번 되지 않음). 주머니 여덟: won·free (번 돈·무료 코인: 하루 한도), wgot·got (친구가 준 것: 한도), cash·buy (산 것: 장부만큼), tcash·tbuy (시험 결제: 시험하는 계정끼리). 게임: Store.LEDGER·POCKETS·parts·most·settle·held, Cloud.give_room·give·give_state·gives·_ledger, Coop.give·giving·_handed (PROTO 4: HAND 는 이름만)"
  save: "coin.got·wgot (받은 것), coin.use 의 'ace'·wgave (건넨 무료 코인·번 돈) 는 서버만 씀; coin.gspent·wspent (받은 것 가운데 쓴 것), wdone (건넨 번 돈 가운데 이 진행에서 뺀 것) 은 게임이 씀. 서버는 쓴 수를 앞의 저장보다 줄이지 않음 (asKept). 1.118.0 의 coin.gifts 는 이제 안 쓰지만 서버가 그대로 둠"
  old_games: "1.119.1 까지의 게임과 열려 있는 웹판 (1.119.0) 이 같은 계정에 올려도 서버가 이 칸들을 지킴 (server/test/web.test.mjs 를 열려 있는 웹판으로 돌려 봄). 그 게임들에는 건네받은 것이 안 보일 뿐"
  mine: "한 계정이 하루에 받는 한도 300만 원·15개, 받은 것을 다시 건네는 것도 한도에 듦, 하루는 한국 시각 자정에 바뀜, 건넨 산 것은 환불 안 됨, 방장은 건네는 중에 8초까지 출동 못 함 (STORY.md)"
  known_weak: ["번 돈은 싸움이 컴퓨터에서 돌아 참인지 알 수 없음: 지어내도 하루 100만 원까지 (BUGS.md)", "새 계정마다 무료 코인 5개", "사람이 해 보지 않음: 게임 두 벌이 진짜 서버의 코드에 붙어 건네는 것 (coop_check.js 의 1) 과, 실제 서버에 버리는 계정 둘로 부른 것 (live.py)", "건네려면 둘 다 로그인하고 인터넷에 이어져 있어야 함"]
  tests: "run 의 coopgive 11 (새 묶음), cooproom·coopcamp·cash 를 새 길로 고침, server/test/give.test.mjs 20, game.test.mjs 15, live.py 15, coop_check.js 의 1 (server/ 에서 npm ci 를 먼저)"
  bricks: "대규모 시험에서 협동 이야기 5-2 가 한 번 걸림: 블록 인형을 두 사람이 거의 동시에 쏴 쓰러뜨리면 떨어진 조각의 수가 화면마다 하나 달라질 수 있었음 (1.113.0 부터). 방장이 0.4초마다 바닥의 조각을 알리고 (coop/toys.gd 의 _lying·_lie), 두 번 이어 다르면 맞춤. 시험 coopunseen 1"
  server_deployed: "2026-12-29 22:30 (한국), Cloudflare 버전 d42ebc04-1546-4c94-95ad-c4a85148680e (server/README.md '올린 기록')"
  released: "cb774c0 (12월 30일 1시 3분), GitHub 의 실행 52557917493 의 release·windows·tidy 모두 통과: 시험한 두 파일과 바이트까지 같음, 받는 주소 둘 다 열림, 1.119.1 의 두 파일은 저절로 빠짐"
- id: login_1_119_1
  what: "C-41 (주인의 말 \"응 건네기를 계정 서버가 맡게 고쳐. 그리고 이제 웹 버전은 만들지마. 그리고 지금 윈도우버전 다운받았는데 로그인이 안돼. 서버에 연결하지 못했습니다. 인터넷 연결을 확인하고 다시 해 주세요. 라고 떠.\"): 로그인을 고치고 웹판을 그만둔 1.119.1. 건네기는 위의 server_gives_1_120_0"
  why: "서버의 인증서가 2026-11-26 에 Let's Encrypt 의 새 줄 (YE2 ← ISRG Root YE ← X2 ← X1) 로 바뀜. Godot 는 Windows 에 이미 들어 있는 기관만 믿고, Windows 는 기관을 처음 만날 때 하나씩 받아 둠 → 그 기관을 만난 적 없는 PC 에서 HTTPRequest 결과 5 (TLS -9984), 상태 0. 브라우저는 제 목록이 있어 멀쩡했음"
  how: "scripts/trust.gd (Trust.how(): 게임의 목록 data/roots.crt + 컴퓨터의 목록), Cloud._call 과 CoopWire.Far 가 넘김; tools/make_roots.sh 로 새로 만듦 (한 해에 한 번쯤). project.godot 의 connect_timeout_seconds 4 (엔진은 30: 첫 주소가 막히면 다음 주소를 못 써 봄), Cloud.PATIENCE 16. 못 이으면 Cloud.unheard 가 까닭과 번호를 알림"
  no_web: "tools/build_godot.sh 가 하던 '모든 파일을 새로 들여오기' 를 tools/anew.sh 로 떼어 build_windows.sh 가 맨 먼저 부름. 웹판의 파일·도구·시험은 지우지 않음. 열려 있는 1.119.0 의 웹판이 같은 계정을 쓰니 서버를 바꾸면 (cd server && WEB_DIR=../godot-web node test/web.test.mjs)"
  tests: "run 의 trust 6 (시험 안에 진짜 TLS 서버를 세움), release 1"
  known_weak: ["주인의 PC 를 들여다보지는 못함: 여기서 그 기관이 없는 컴퓨터로 꾸며 재현하고 고침", "회사 보안 프로그램이 제 기관으로 바꿔치는 곳에서는 그 기관이 PC 의 목록에 있어야 함"]
  released: "ebb9e62 (12월 29일 21시 23분), GitHub 의 실행 52518435978 의 release·windows·tidy 모두 통과: 시험한 두 파일과 바이트까지 같음, 받는 주소 둘 다 열림, 1.119.0 의 두 파일은 저절로 빠짐. Windows 점검의 기록: '113 authorities of the game's own, 347 of the computer's'"
- id: own_guns_1_119_0
  what: "C-40 (주인의 말 \"응 새 버전만 남기고 최종시험도 돌려. … 이문제는 심각한 문제야. 버그노트에 가장 먼저 고쳐야될것으로 넣고. 팀원들은 총도 자기데이터에서 가져오게된다.\"): 협동의 팀원이 자기 총 (부착물·색·편성·천리안 조준경까지) 으로 싸움, 릴리스에는 가장 새 버전의 설치 파일과 앱만, 최종 시험 다섯"
  how: "Store.BAG 에 owned·loadout·custom·toys 를 넣고 GUESTS 에서 뺌. 조준경은 Law.scope_gun·has_part 가 Store.own() 을 봄. 보물상자의 총은 방장의 것이고 팀원은 Game.bonus_guns 로 그 스테이지 동안만. 친구의 총의 모습은 Custom.told·heard (편지 PURSE, Coop.PROTO 3) 와 GunModels.twin (총마다 제 재질, 내 손 없이); 장난감과 레이저 라이플은 새로 지음. 방에서는 저장 코드가 자기 게임의 것이고 불러오기·초기화를 막음 (CoopUi.shuts)"
  releases: "release.yml 의 셋째 일 tidy (release 와 windows 다음) 가 release.sh tidy 를 부름: 앞 버전들의 Yarr07-Setup.exe 와 Yarr07.apk 를 뺌. 가장 새 릴리스에 같은 이름의 파일이 있을 때만. DRY=1 로 미리 보고, status 의 마지막 줄이 남은 수를 알려 줌"
  final_tests: "다섯 모두 (final.tscn 은 처음에 둘 실패: 결과 화면의 협동 줄, 메인메뉴의 열째 줄 '협동' (C-36); 둘 다 주인의 말로 바뀐 동작). 최종으로 옮긴 여덟 (동물의 피 6, 모델 파일·냉장고 2) 이 1.112.0 부터 어디서도 돌지 않던 것을 찾아 고침: run.gd 의 if final_mode 줄이 그 묶음을 따로 부르고, _passed_by 가 정말로 봄"
  tests: "run 의 coopguns 8 과 release 1 을 더함; cooproom 의 검사 하나는 기대값을 바꿈 (팀원의 총이 방장의 것 → 자기 것: 주인의 말)"
  mine: "보물상자의 총은 방장에게 남고 그 스테이지 동안만 함께 씀, 총이 없는 팀원은 권총이나 자기 돈으로 빌림, 스테이지 6 의 종족과 능력은 방장의 것 (STORY.md)"
  known_weak: ["사람이 해 보지 않음 (게임을 여러 벌 켠 봇)", "모두가 1.119.0 이어야 함께 할 수 있음"]
  released: "2026-12-29 00:28 (한국): 릴리스 v1.119.0 의 두 파일이 시험한 것과 바이트까지 같음; 웹판과 아티팩트도 1.119.0. GitHub 의 Windows 점검은 모두 통과 (설치, 화면 없이 모든 스테이지, 세 번 켜기, 출동, 지우기). 그 뒤 새 일 tidy 가 처음 돌아 옛 파일 열셋 (1.109.0 ~ 1.117.0 의 앱 열하나, 1.118.0 의 두 파일) 을 뺐고, 릴리스에는 1.119.0 의 두 파일만 남음 (직접 확인)"
- id: money_and_barracks_1_118_0
  what: "C-38 (주인의 말 \"이제 게임내 원화도 실제 돈으로 살수 있다. 비율은 100대1이고 … 결제할 때선물하기 기능도있다. … 스테이지가 끝나면 내무반인데 내무반에서 팀원과 팀장끼리 자유롭게 코인과 돈을 교환할 수 있다. …\"; 온전한 말은 STORY.md, 법칙은 CLAUDE.md '협동의 법칙' 4): 게임 돈 사기 (실제 1원 = 게임 100원, $1 = 15만 원), 코인과 게임 돈 선물하기, 협동에서 저마다 자기 돈·코인·주인공으로 싸우기, 스테이지가 끝나면 내무반에 모여 주고받기. '쓰지 않은 것은 방장에게 돌아온다' (C-35) 는 취소"
  state: "게임과 서버 모두 내놓음 (1.118.0). 상점은 닫힌 그대로 (주인의 사업자 등록과 토스 키를 기다림)"
  how: "산 돈은 산 코인처럼 계정의 것: 저장의 coin.cash·tcash {주문: 원} (서버만 씀), coin.cspent·tcspent {기기: 원}. 화면의 돈은 Store.purse() = 번 돈 + 산 돈, 쓰는 코드는 Store.pay(), 들어오는 것 가운데 이긴 돈이 아닌 것 (물린 값, 판 상아, 친구가 건넨 돈) 은 Store.pocket(). 건넨 것은 hand_over / take_in, 닿지 않았으면 take_back 이었고 (1.120.0 부터 서버가 옮김: 위의 server_gives_1_120_0) 친구가 준 코인은 coin.got·gspent, 주고받은 기록은 coin.gifts (최근 30; 1.120.0 부터 서버의 표). 방장의 게임에 들어가 있는 동안 (Store.away) 진행·총·종족은 방장의 것, 가방 (돈, 물건, 빌린 총) 과 코인과 주인공은 내 것"
  code: {save: "scripts/store.gd", shop: "scripts/ui.gd (CASH_PACKS, cs_kind·cs_gift·cs_to, CL_TABS), scripts/cloud.gd (order, order_state, orders)", barracks: "scripts/coop/camp.gd (CoopCamp: 8-2 의 내무반에 함께 섬; 싸움의 Crew 와 따로), play.gd to_camp·strike, coop.gd give·owed (PROTO 2: 1.117 까지의 게임과는 함께 못 함)", server: "server/src/shop.js (CASH, gift, /shop/orders?v=2), schema.sql (orders.kind·payer)", tests: "run.gd _cash118 14 · _co_camp 6, tests/coop_show.gd (camp, shop), server/test/shop.test.mjs 10"}
  mine: "주인이 말하지 않아 이 세션이 정한 것은 STORY.md '주인이 아직 말하지 않은 것' 의 협동 줄들과 README '협동' 에"
  known_weak: ["사람이 해 보지 않음 (게임을 여러 벌 켠 봇과 자동 조작)", "진짜 결제는 해 보지 못함 (상점이 닫혀 있어 흉내 서버로만)", "첫 스테이지 전에는 내무반이 아니라 방의 화면 ('내무반으로' 로 들어갈 수 있음)", "8, 8-1, 8-2 는 아직 협동이 안 됨 (주인이 정한 대로)"]
  owner_decided: "릴리스에는 가장 새 버전의 설치 파일과 앱만 (C-40, 1.119.0; 위의 own_guns_1_119_0)"
  released: "2026-12-28 20:41 (한국): 릴리스 v1.118.0 의 두 파일이 시험한 것과 바이트까지 같음; 웹판과 아티팩트도 1.118.0. GitHub 의 Windows 점검은 모두 통과 (설치, 화면 없이 모든 스테이지, 세 번 켜기, 출동, 지우기). 계정 서버는 그보다 먼저 올림 (Cloudflare 버전 88c5c8be-…, server/README.md). 1.117.0 의 설치 파일은 이 릴리스가 나온 바로 뒤에 지워짐 (한 번 도는 단계와 clear_old.sh 는 그 뒤에 뺌)"
  last_test_runs: "run 통째로 (고친 둘은 다시), 협동 이야기 스물다섯 (5-3 의 하나를 고치고 5-3 을 세 번, 그 뒤 2-2·4-3·6-1·f2), coop 묶음, touch·aim 의 title·records, web_sound 36, web_packs 14, server 80 + 중계 19 + 게임이 붙는 13 + 웹 12 + 실제 서버 13"
- id: stage8_1_117_0
  what: "C-39 (주인의 말 \"과거 윈도우 설치파일 다 삭제하고 stage8 합쳐 줘.\"): 스테이지 8 (한반도 전쟁), 8-1 (주석궁), 8-2 (내무반) 을 stage8 (44ef8cd) 에서 합쳐 1.117.0 으로 내놓음. 안쪽 번호 27, 28, 29"
  packs: "웹판이 따로 받는 묶음 둘을 더함: korea.pck (8, 8-1), giant.pck (2-2 의 거인). 무엇이 어디에 드는지는 scripts/packlist.gd 의 표 하나 (README '묶음의 크기')"
  keep: ["8, 8-1, 8-2 는 협동을 만든 뒤에 Crew.PLAYED 에 넣음", "8-1 에는 물약 둘만 있고 탄약 상자는 없음", "김정은의 얼굴은 그대로"]
  released: "2026-12-28 18:36 (한국): 릴리스 v1.117.0 의 두 파일이 시험한 것과 바이트까지 같음; 웹판과 아티팩트도 1.117.0. GitHub 의 Windows 점검은 설치·세 번 켜기·출동·지우기가 모두 되었지만 한 항목이 걸림: 낮음으로 처음 켤 때 (가벼운 렌더러의 셰이더를 처음 만들 때) 39초 뒤에도 '불러오는 중' 이었음. 그 뒤의 메뉴·작전 판·싸움은 나왔고 두 번째로 켤 때는 바로 나옴. 그날의 컴퓨터가 느렸음 (모든 스테이지 2초씩에 52초; 1.116.1 은 42초이고 제목까지 34초, 1.116.0 은 27초에 12초). 같은 파일로 다시 돌린 점검은 모두 통과 (제목까지 17초; 10:08 UTC)"
- id: coop_1_112_0   # 1.113.0, 1.114.0, 1.115.0, 1.116.0, 1.116.1 에서 이어 감
  what: "C-36 (주인의 말 \"협동부터 만들어. 단순해. 아군끼린 공격이 되지 않는다. 로켓런쳐는 아군도 데미지를 입는다. 2명이면 적군 수 1.5배,체력1.5배이고 …\"; 모두 CLAUDE.md '협동의 법칙' 에): 최대 4명의 협동. 첫 판 (1.112.0) 은 스테이지 열 개 (1, 1-1, 1-2, 2, 2-1, 2-2, 2-N, 3, 3-1, 3-2), 둘째 판 (1.113.0) 에 일곱 (4-1, 4-2, 4-3, 5, 5-1, 5-2, 5-3) 을 더해 열일곱, 셋째 판 (1.114.0) 에 둘 (최종장1, 최종장2) 을 더해 열아홉, 넷째 판 (1.115.0) 에 둘 (6-1, 6-B 의 단독 모드), 다섯째 판 (1.116.0) 에 둘 (6-A, 6-2) 을 더해 스물셋: 깨는 스테이지는 1-3 의 결투만 빼고 모두 (crew.gd PLAYED), PC 다운로드판에만"
  state: "스물셋 모두 내놓음 (1.116.0; 1.116.1 은 협동에서 바람걸음으로 숨은 사람과 스테이지 5 의 블록을 고침). 스테이지 5 와 6 의 팀전 (다섯이서 하는 것) 과 1-3 의 결투는 혼자: 주인이 말하면 함"
  how: "게임마다 싸움을 통째로 돌리고, 어긋나면 안 되는 것만 서로 알림 (README '협동 (1.112.0)'). 적마다 그 적이 노리는 사람의 컴퓨터가 자리를 맡음. 새 스테이지는 CrewPart 하나 (part.gd) 를 더하고 PLAYED 에 적음"
  code: {net: "scripts/coop/wire.gd (직접, 중계), coop.gd (방·편지)", fight: "crew.gd, part.gd 와 heap·giant·beasts·ship·toys·toykitchen·toyliving·raid (최종장1)·field (최종장2)·realm (6-1, 6-B)·hosted (6-A 와 6-2 의 바탕: 상대는 방장의 게임만 생각함)·tower (6-A)·plain (6-2), friend.gd (친구의 몸), play.gd (쓰러짐·끝)", screens: "coopui.gd, coophud.gd", relay: "server/coop/ (Cloudflare Worker coop, 방마다 Durable Object; wss://coop.yarr07.workers.dev)", tests: "run.gd _coop, tests/coop.gd·coop.sh·coop_check.js·coop_show.gd, server/test/coop.test.mjs"}
  save: "crew (깬 스테이지마다 누가 코인 몇 개), lent (나눠 준 돈: 게임이 죽어도 돌아옴). 옛 게임이 받아 다시 올려도 남음"
  known_weak: ["사람이 해 보지 않음 (봇만)", "이 컨테이너는 중계의 주소를 막아서 인터넷 연결은 같은 코드를 이 컴퓨터에서 켜고 해 봄", "넷이 붐비는 스테이지 (2-1 은 좀비 500) 를 하면 프로세서가 바쁨: 네 벌이 네 코어를 나눠 쓸 때 한 프레임 평균 19 ~ 20 ms", "중계는 Cloudflare 무료 한도 안에서: 모든 방을 합쳐 하루에 넷이서 12시간쯤, 넘으면 이튿날 09:00 까지 인터넷 연결만 안 됨 (돈은 들지 않음)", "친구의 거대 포탑은 1.114.0 부터 보임 (전쟁의 포효도 모두에게 통함); 불타는 모습은 서로 보이지 않음", "5-3 의 마리오네트 하나가 한 번 두 화면에서 2초 동안 18 m 어긋남: 다시 나오지 않아 까닭을 모름"]
  merge_note: "C-ㄹ stage5 를 합칠 때: 거인의 부인 (guide.gd) 은 방장에게만 → Coop.host_only() 를 묻게 함"
  released: "2026-12-27 16:49 (한국): 릴리스 v1.112.0 의 두 파일이 시험한 것과 바이트까지 같음; GitHub 의 Windows 컴퓨터에서 설치하고 세 번 켜고 지우는 점검 통과; 웹판과 아티팩트도 1.112.0. 1.113.0 은 2026-12-27 20:04 (한국) 에 나옴: 두 파일이 시험한 것과 같음, Windows 점검 통과, 웹판과 아티팩트도 1.113.0. 1.114.0 은 2026-12-28 00:42 (한국) 에 나옴: 두 파일이 시험한 것과 같음, Windows 점검 통과, 웹판과 아티팩트도 1.114.0. 1.115.0 은 2026-12-28 04:00 (한국) 에 나옴: 두 파일이 시험한 것과 같음, Windows 점검 통과, 웹판과 아티팩트도 1.115.0. 1.116.0 은 2026-12-28 06:05, 1.116.1 은 2026-12-28 07:24 (한국) 에 나옴: 두 파일이 시험한 것과 같음, Windows 점검 통과, 웹판과 아티팩트도 1.116.1 중계 서버의 진짜 주소 (coop.yarr07.workers.dev) 는 2026-12-28 15:35 (한국) 에 이 컨테이너에서 처음 불러 봄 (주인이 환경의 허용 목록에 넣는 것을 승인): node server/test/coop_live.mjs 9 가지, 게임 두 벌과 네 벌로 coop_check.js 의 1 과 four 7 가지 통과. 게임은 컨테이너의 프록시를 모르므로 사이에 작은 다리를 놓았음 (ws://127.0.0.1 로 받아 HTTPS_PROXY 로 넘김)."
- id: story_after_1_111_0
  what: "C-35 (주인의 말: 영어 이름, 2028년 ~ 2029년 3월 8일의 이야기, 국방기어, 최대 4인 협동의 법칙; \"이 내용을 기억하고 이런 법칙을 정리해서 claude.md에 적고 보고해.\")"
  state: "글로 적음 (CLAUDE.md '이 게임의 이야기'·'협동의 법칙', godot/STORY.md). 게임과 서버는 바꾸지 않았고 새 버전도 없음"
  english_name: "Military Service Online: Yarr07"   # 옛 이름 (Yarr 07) 이 남았던 두 곳 (server/src/shop.js 의 PayPal 글, tools/build_godot.sh 의 claude:search) 은 1.112.0 에 바꿈
  found: "지금 게임이 이야기와 다른 곳 (STORY.md): 최종장이 아침 07:05 (이야기는 13:00), 침대·사이렌·달려가는 장면 없음, 거대 룬 포탑과 동료 응애가 최종장에 안 나옴, 최종장1 이 처음부터 열려 있음, 선택과 결말 없음, 상금의 합이 640만 ~ 910만 원 (이야기는 1000만 원). 기록에 이름 없음과 협동 없음은 1.112.0 에 됨"
  owner_decided: "협동부터 (C-36, 1.112.0; 위의 coop_1_112_0). 최종장을 이야기에 맞추는 것은 그 다음"
  owner_decides: "능력을 쓸 수 있는 까닭과 선택·결말, 협동의 나머지 (STORY.md '주인이 아직 말하지 않은 것')"
  replaced: "C-29 의 검토에서 이 세션이 제안한 '코인 대신 친구가 일으켜 세우기' → 팀원도 코인을 씀 (법칙 4·5)"
- id: boss_pages_1_111_0
  what: "C-34 (주인의 말 \"studio 브랜치 합쳐 줘. … CLAUDE.md의 \\\"아직 어느 카드에서도 재지 못했습니다\\\"를 이 결과로 고쳐 줘. 그리고 C-ㅂ 도 합쳐 줘. 그리고 최종시험 돌려\"): studio (촬영소, 트레일러를 찍는 도구; 게임 코드는 그대로) 와 C-ㅂ claude/focused-cannon-ue6a4b (도감의 보스 칸마다 '자세히 보기') 를 합침"
  state: done
  code: {pages: "bosspages.gd (글), bossbook.gd (그림), codex.gd 의 more; 싸움의 식에 있던 수에 이름을 붙임 (값은 그대로)", tests: "tests/bossfights.gd (쪽에 적힌 것 206 가지를 싸움에서 잼), run.gd _bossbook·_bosspages·_bossfacts, touch.gd _boss_check", studio: "godot/tests/studio/ (README.md, PC_BENCH.md)"}
  added_while_merging: "최종장2 의 강하 대대장 (C-ㅂ 이 갈라진 뒤에 생긴 보스) 의 쪽과 스물다섯 가지 (skirmish.gd NADE, assault.gd CHIEF_AT·CHIEF_MORE 로 이름만)"
  measured: "주인의 RTX 4060 (i5-13600KF, 1.107.0 의 코드, 1920 × 1080, 자동 플레이 20 s): 스테이지 1 / 2 / 3 / 5-3 의 초당 장면이 낮음 210/235/274/189, 보통 223/248/300/211, 높음 216/236/292/210 (느린 1% 도 122 위 → 기준을 지킴), 매우 높음 152/167/157/210, 최고 38/18/23/57 (그래픽 카드가 막음)"
  known_weak: ["보스의 쪽은 사람이 넘겨 보지 않음 (자동 조작과 그림)", "RTX 5060·3060·2060 과 약한 컴퓨터, 붐비는 2-1·3-1·5-1·최종장2, 1.107.0 뒤의 코드는 재지 못함"]
  owner_decides: "적혀 있거나 알려 주는 것보다 싸움이 쉬운 네 곳을 고칠지 (고치면 어려워짐; BUGS.md): 5-3 마트료시카 대모의 구르기가 60 프레임 이상에서 밟고 지나가도 안 아픔, 6-A 바알의 부채꼴이 8 ~ 14 m 에 선 사람을 넘어감, 최종장2 대대장이 체력 28% 에서 '돌진합니다' 라고 하고 돌진하지 않음, 최종장2 의 적이 내 화면 밖에서는 총을 쏘지 않음"
  released: "2026-12-27 06:55 (한국): 릴리스 v1.111.0 의 두 파일이 시험한 것과 바이트까지 같음; GitHub 의 Windows 컴퓨터에서 설치하고 세 번 켜고 지우는 점검 통과; 웹판과 아티팩트도 1.111.0"
- id: final_chapter_1_110_0
  what: "C-33 (주인의 말 \"응 프레임 우선을 모니터 주사율에 맞추게 바꿔. 그리고 자동은60hz에 맞추고. 둘다 claude.md와 인게임내 똑같이 적어 놔야한다. 그리고 C-ㄱ,ㄴ,ㄷ,ㅁ 과 메타세션인 ㄱ까지 체크해서 브랜치합쳐. 용량부족하면 말하고. 최종시험도 돌려.\"): C-ㄴ stage-final 을 합침 (최종장1·최종장2, 신궁과 두 군인, 군인들; README '스테이지 최종장1', '스테이지 최종장2'), 프레임 우선과 자동 (README '프레임 우선은 모니터 주사율에, 자동은 60Hz에'). C-ㄱ·C-ㄷ·C-ㅁ·ㄱ 의 브랜치에는 1.107.0 뒤의 새 일이 없었음"
  state: done
  code: {pace: "main.gd pace()·_paced(), world.gd gfx_pace·gfx_aim·govern·SPARE, ui.gd GFX·GFX_SAY", chapter: "scripts/final/ (최종장1: battery·airraid·finalfilm …, 최종장2: field*·assault*·skirmish·mates·covers), stagepack.gd·packlist.gd (웹판이 따로 받는 묶음 셋; 1.116 까지 final/finalpack.gd)", tests: "tools/run_side.py (평소 시험을 나눠 함께 돌림), run.gd 의 body_only (-- --body)"}
  met: "최종장의 그림 열다섯 장의 .import 가 godot/.gitignore 에 빠져 있어서 새로 받은 폴더에서는 최종장2 에 땅이 없었음 (BUGS.md 1.110.0) → 넣고 packs 가 보게 함. 주인공의 예전 이름이 든 커밋은 합치지 않고, 지금 이름 (봉준서) 으로 다시 만든 같은 일을 합침: origin/stage-final 은 그대로라 C-ㄴ 은 다음 일을 main 의 새 브랜치에서 시작할 것. 거실의 균형 봇이 총알이 모자라 실패한 것 (1.109.0 의 권총 1,080발) 을 고치다가 5-3 의 버그 둘을 찾아 고침: 벽에 겹친 장난감이 방 반대편으로 튕김 (LivingFoes.kept), 마트료시카의 다음 인형과 숨바꼭질이 가구 속으로 (KsMatryoshka._emerge_spot · _game_place) (BUGS.md 1.110.0). C-ㄹ 의 stage5 도 이 파일들을 고치니 합칠 때 살필 것"
  known_weak: ["최종장 둘은 사람이 해 보지 않음 (봇만), 소리는 사람 귀로 못 들어 봄", "최종장의 밝은 활주로와 구름 위에서는 주황색 안내 글씨가 잘 안 보임 (글자의 테두리가 얇음)", "어느 그래픽 카드에서도 재지 못함", "144Hz: 붐비는 곳은 프로세서의 셈만 7 ~ 8.4 ms 라 (이 컨테이너) 144 를 못 채울 수 있음; 그때는 단계를 내리지 않음"]
  released: "2026-12-27 04:05 (한국): 릴리스 v1.110.0 의 두 파일이 시험한 것과 바이트까지 같음; GitHub 의 Windows 컴퓨터에서 설치하고 세 번 켠 점검 통과; 아티팩트는 조각 하나를 고쳐 다시 올림 (BUGS.md 1.110.0)"
  owner_decided: "최종장의 전쟁은 훈련 게임 밖의 일로 이야기됨: 2029년 3월 8일 오후 1시의 공습 (C-35; 위의 story_after_1_111_0, STORY.md)"
  not_merged: ["C-ㄹ stage5 (일하는 중)"]   # C-ㅂ 은 1.111.0 에 합침
- id: gfx_standards_1_109_1
  what: "C-32 (주인의 말 \"… 화질 기준을 claude.md에도 적고 게임 안에도 적어놔. '최고(고정)' 이렇게 적혀있는걸 '최고(가능한 최고의 그래픽)' 이렇게 적어. …\"): 단계마다의 기준 (매우 높음 RTX 5060, 높음 4060, 보통 3060, 낮음 2060 에서 144Hz) 을 CLAUDE.md '그래픽의 목표와 화질 기준' 의 표와 설정의 '그래픽' 에 적음"
  state: "글은 done. RTX 4060 의 높음은 기준을 지킴 (1.111.0 에 적음); 나머지 세 카드는 아직 모름"
  code: "ui.gd GFX·GFX_WEB·PC_NOTE, main.gd perf_format ('직접 고름'), run.gd _ladder·_pc_screen"
  measured: "그림 없이 셈만: 붐비는 여섯 곳 (1, 2-1, 3-1, 5-1, 5-3, 1.110.0 의 최종장2) 의 느린 프레임이 이 컨테이너의 2.1 GHz Xeon 에서 7 ~ 8.4 ms; 144Hz 는 6.9 ms (README '화질 기준')"
  waits_for: "RTX 5060·3060·2060 이 있는 컴퓨터에서 studio.sh bench 또는 F3 을 누른 화면 (주인); RTX 4060 은 잼: 위의 boss_pages_1_111_0"
  owner_decided: "프레임 우선은 모니터의 주사율에, 자동은 60Hz 에 (C-33, 1.110.0; 아래 final_chapter_1_110_0)"
- id: old_versions_after_1_109_0
  what: "C-31 (주인의 말 \"깃허브 용량이 부족하다는데 웹버전,마이작,안드로이드 옛버전 다 삭제해.\"; 물어본 것의 답: 기록에서는 '말씀하신 셋만', 웹판은 '옛 버전만 삭제', 릴리스 파일은 'GitHub 자동 작업으로') (README 'GitHub 용량과 지난 기록')"
  state: "저장소와 릴리스의 옛 파일은 지움. 지난 기록에서 빼는 일은 아직 (옛 Windows 설치 파일도 함께, C-39: 6.19 → 0.81 GB; 1.118.0 까지 올린 복사본에서 연습함)"
  waits_for: ["C-ㄹ stage5 를 합치고 내놓기 (C-ㄴ stage-final 은 1.110.0 에 합침)", "주인이 GitHub 의 'main 보호' 규칙을 잠깐 끄기"]
  code: tools/slim_history.py
  unknown: "클라우드 세션이 태그를 옮겨 올릴 수 있는지 (막히면 아무것도 안 바뀜)"
- id: merge_1_107_0
  what: "C-26 (주인의 말 \"… 안드로이드 앱은 상업용이 아니로 테스트용으로라도 있어야겠어. 다시 내놓아. claude/tender-newton-nwjyf3 브랜치 합쳐. 지금 작업 완료된 세션 브랜치 합쳐.\"): ㄱ claude/tender-newton-nwjyf3, C-ㄷ stage6-race (오크·악마의 보상, 비기의 범위 표시, 스테이지 6 의 이지모드), C-ㄱ stage4-drone-a (우주선의 모습, 격투 순찰 로봇), C-ㅁ stage1 (스테이지 1·1-1·1-2 의 모든 조직원, 1-3 광선검 결투, 낡은 컨테이너·크레인), C-ㅂ claude/focused-cannon-ue6a4b (2-N 무한 웨이브, 2-1 의 지는 법을 스테이지 2 와 같게, 좀비 스테이지에서 룬 갑주 없음, 2-2 의 넓어진 도시와 한 발에 터지는 머리), B 의 버그 노트를 합침. 그때 아직 일하던 두 브랜치는 합치지 않음: C-ㄹ stage5 (1e10ebc 까지 봄: 5-2 거인의 싸움과 컷씬), C-ㄴ stage-final (3a54a93 까지 봄: 최종장 1·2)"
  state: done
  code: {android: "tools/build_android.sh + tools/release/apk.py·apk.sig, release.sh 의 app (README '릴리스'); 서명 키는 이 컴퓨터에만", light: "Gfx.pic·light_pics, tools/half_pictures.py, export_presets.cfg 의 Web·Android exclude_filter (README '묶음의 크기'); 웹판의 데이터가 한도까지 1.2 MB 남음"}
  met: "스테이지 6 의 액티브 스킬 셋과 악마의 날개와 드워프의 포탑은 1-3 결투에서 쓸 수 없게 함 (주인의 말 '주인공은 광선검밖에 못씀'); 저절로 되는 룬 갑주와 피의 갈증은 됨. 최고에서 우주선의 바닥판은 서 있는 것을 비춤 (ShipArt.mirror), 휴대폰의 우주선은 낮음의 모습. 바람걸음은 1.106.0 의 두 팔도 투명하게 함 (cloak.gd _arms). 2-2 의 거인에게 준 피해는 Enemies._yours 한 곳에서 피의 갈증과 포탑의 게이지로 감 (C-ㅂ 의 _fill 과 겹쳐서 하나만 남김). 숨은 나를 좀비가 찾는 자리는 Game._flow_at 과 Colossus._you (마지막으로 본 자리)"
  known_weak: ["앱을 진짜 휴대폰에서 해 보지 못함 (여기에는 에뮬레이터가 없음)", "합친 것 모두 봇과 자동 조작으로만 봄", "순찰 로봇이 무거움: 로봇 여섯을 앞에 두면 웹판 낮음 518 → 755 ms (이 컨테이너)", "최종 검사 스물 남짓 바뀜: 최종 시험을 권함"]
  owner_decides: "악마의 속삭임의 세 방식 가운데 하나 (C-ㄷ 는 시간정지를 권함), 순찰 로봇의 옆차기를 더 자주?, 바닥의 노란 선과 07 도 바래게?"
- id: pc_high_1_106_0
  what: "C-23 의 뒷부분 (주인의 말은 아래 pc_low_1_105_0): 설치 파일의 최고를 사양 상관없이 가장 좋은 그림으로 (README 'PC 판의 최고'), 모든 단계의 1인칭 두 팔·총알 자국·스테이지 6 의 불 (README '모든 단계에서 달라진 것'), 끌 때 멈추던 것 (BUGS.md 1.106.0)"
  state: done
  code: {all: "finest.gd (Finest.dress: 단계를 정한 뒤와 스테이지를 지은 뒤; polish·room = 비치는 바닥, fade = 등불의 그림자가 옮겨 갈 때)", grass: "lawn.gd (Lawn.Plot: 스테이지가 땅을 지으며 말함; village·safari·elfwood·plain·demonroad.gd)", ao: "aoview.gd set_fine", arms: "armart.gd + tools/arms/ (build.sh 10분쯤; MakeHuman 의 자료 필요, 사진은 쓰지 않음)", holes: "fx.gd decal + tools/make_holes.py", fires: "Village.build_fires 를 demonroad.gd·plain.gd 도 씀 (자기 주사위 R)", quit: "gfx.gd wait_looks, main.gd NOTIFICATION_EXIT_TREE", far_toys: "toyfoes.gd _far_as (멀리 있는 장난감의 키·맞는 자리·총구 = 그려진 자세의 것)", numbers: "hud.gd _t, EDGE_FROM (16 px 이상의 글에 어두운 테두리)", starting: "project.godot boot_splash/*.pc + boot.png (tools/make_boot.py); rehearsal.gd share·LONG → ui.gd making (작전 판의 br_wait)", boxes: "living_fx.gd·kitchen_haze.gd·saetbyolart.gd fog_disabled", third_person_hand: "hero.gd short"}
  choices: ["최고를 직접 고를 때만 (gfx_mode == high): 자동은 싸우는 중에 오르내려서, 켜질 때마다 엔진이 셰이더를 다시 만들고 바닥이 눈앞에서 바뀜", "풀은 땅의 깊이로 그림: 경고 고리·떨어진 물건을 가리지 않음 (난이도가 단계마다 같게)", "스테이지 1 의 하얀 눈과 가림은 주인의 파일 그대로"]
  gotchas: ["스테이지를 짓는 코드에서 randf/randi 를 더 쓰면 전체 난수 차례가 밀림 (스테이지 2 의 불: randf() 와 randf_range() 는 뽑는 수가 다름)", "GDScript 의 재질을 polish 에 맡기면 제 값도 기억함: 스테이지 밖에서 그 재질의 값을 바꾸면 되돌릴 때 옛 값이 됨", "MultiMesh 의 vertex() 에서 MODEL_MATRIX 는 이미 하나하나의 자리를 품음", "색 그림을 source_color 로 읽고 Gfx.albedo_of 에 넣으면 하얘짐: 직접 선형으로 바꾸기 (lin)", "엔진의 WorkerThreadPool 은 낮은 순위의 일이 둘 넘게 남은 채 닫으면 끝나지 않음 (tests/close.gd -- bare)", "사방으로 비추는 등 (OmniLight3D) 하나는 그림자 지도에서 이웃한 두 칸을 씀: 사분면을 나누지 않으면 (SUBDIV_1) 말없이 그림자가 없음 (finest.gd _picture 는 SUBDIV_4 = 등 여덟 몫)", "멀리 있는 것으로 바뀌는 거리는 단계마다 다름 (Gfx.seem_far; 28 m 가 낮음 21.5, 최고 56): 멀 때 멈추는 셈이 싸움에 닿으면 단계마다 난이도가 달라짐 (장난감은 고침; 다른 스테이지의 사람·동물·로봇은 멀리서도 같은 자리로 맞음)"]
  known_weak: ["진짜 그래픽 카드에서는 재지 못함", "Windows 파일은 GitHub 의 Windows 컴퓨터 (그래픽 카드와 소리 없음) 에서만 켜 봄: release.sh windows", "풀·반사는 자동 조작과 그림으로만 봄"]
  next: "주인이 고르면 배경 모델을 스테이지마다 새로 (스테이지 2 의 고깔 나무 등)"
- id: pc_low_1_105_0
  what: "C-23 의 앞부분 (주인의 말 \"이제 마이작판은 아에 만들지도 말고 사실 최종은 스팀에 올릴거라 pc다운로드 판이 아닌 웹버전은 삭제될거야. 그러니까 pc다운로드 판에 많은 노력을 기울여. 최고그래픽은 화질과 그래픽을 사양상관없이 최고로 하는것에 신경쓰고 낮은 그래픽은 최적화에 신경을 많이써. 렉이 안걸리고 낮은 사양에서도 원활하게 돌아가도록\"): 마이작 묶음을 그만두고, 설치 파일의 낮음을 가볍게, PC 설정 셋 (README 'PC 판의 낮음과 PC 설정')"
  state: done
  code: {levels: "world.gd (GFX_PC, UNDER_PC, SEEM, govern, card_step, gfx_pace; 웹과 함께 쓰는 GFX_LEVELS·UNDER_SHARE 는 최종 검사가 지키는 값이라 그대로)", light_renderer: "renderer.gd + project.godot 의 project_settings_override=user://renderer.cfg", picture: "picture.gd (LAID_SHADER 윤곽, most 화소의 한도)", shadow: "moonshadow.gd (LIGHT_SHADER, GREYS, be_calm)", first_use: "rehearsal.gd + 각 클래스의 first()", cpu: "enemies.gd _separate, phys.gd flow_thread, custom.gd _made, animals.gd _gait", settings: "ui.gd _pc_rows, store.gd CHOICES (vsync, fpsCap, draw)"}
  gotchas: ["renderer.cfg 가 저장 폴더 (~/.local/share/godot/app_userdata/Yarr! 07) 에 남으면 그 컴퓨터의 모든 실행이 OpenGL 이 됨: 시험은 Renderer.path 를 바꾸고 pretend = true", "--rendering-method gl_compatibility 와 --headless 를 함께 주면 가벼운 쪽의 모습으로 돌아감 (화면 없이)", "무슨 일이 생겨야 나오는 재질을 새로 만들면 first() 에 넣기: 빠진 것은 bench.tscn 의 --first --arms, 스테이지의 끝은 --ends", "Forward+ 는 MSAA 그림의 깊이를 평균 내어 내줌 (yard_edges)", "extra_cull_margin 은 노드의 크기를 곱한 뒤에 셈: 아주 작게 그린 것은 custom_aabb 로", "SubViewport 의 등 그림자 (positional_shadow_atlas_size) 는 기본이 0"]
  known_weak: ["진짜 그래픽 카드에서는 재지 못함 (이 컨테이너에는 없음; F3 의 다섯째 줄이 카드가 일한 시간)", "낮음으로 처음 켤 때 게임이 스스로 한 번 다시 켜짐 (창이 닫혔다 열림)", "설치한 뒤 스테이지마다 처음 한 번은 작전 판이 잠깐 끊김 (셰이더를 만드는 동안)"]
  steam: "Valve 의 안내로는 스팀판의 게임 안 결제는 스팀 지갑 (마이크로트랜잭션 API) 으로만: 지금의 토스페이먼츠 코인 상점은 스팀판에 그대로 쓸 수 없음 (12월 24일에 봄; 주인이 계약하기 전에 알려야 함)"
  next: "최고는 1.106.0 에 함 (위의 pc_high_1_106_0)"
  left_out: "아래 tame_line_1_104_0 의 left_out (여섯 브랜치는 합치지 않음)"
- id: tame_line_1_104_0
  what: "C-22 (주인의 말 \"길들여진 동물은 초록색 테두리로 알아볼수있게 표시해줘.\") 로 한 일: 스테이지 3·3-1·3-2 에서 한 번 탄 동물 (얼룩말·기린·코끼리) 둘레에 초록 선 (README '길들인 동물의 초록 테두리')"
  state: done
  code: {all: "tameline.gd (TameLine: World 의 자식, Picture 보다 먼저 만듦)", hooks: "world.gd (tame, stage, clear), main.gd (카메라가 층 14 를 뺌, tame.en), game.gd (warm), gfx.gd (PRIO_LINE 125)"}
  layer: "렌더 층 14 = TameLine.LAYER (길들인 동물의 메시가 자기 층에 더해 가짐; 게임 세계를 보는 카메라는 모두 이 층을 뺌: 새 카메라를 만들면 main.cam 의 cull_mask 를 베끼거나 set_cull_mask_value(TameLine.LAYER, false)). 쓰는 층: 1 세계, 11 MoonShadow.CASTER, 12 LAMPLESS, 14 여기, 15 C-ㄱ 의 BAKED (안 합침), 16 STAND_IN, 17 AoView, 18 IN_HAND, 19 MAIN_ONLY, 20 MoonShadow.ENCODE"
  then: "1.104.1: 기린·코끼리 (브라우저판의 상자 모델) 의 다리가 몸에서 떨어져 선이 조각마다 둘러지던 것을 어깨·엉덩이 공으로 이음 (animals.gd quad_spec; HITS 는 그대로)"
  choices: ["가린 것 너머로는 안 보임", "타고 있는 동물에는 없음 (조준을 가림), 처음 탄 순간에만 1초쯤 반짝임", "화면에 길들인 동물이 없으면 아무것도 더 그리지 않음"]
  gotchas: ["호환 렌더러의 PROJECTION_MATRIX[1][1] 은 음수 (위아래를 뒤집어 그림): abs()", "Gfx.SHOWN_GLSL 안의 이름 (far_m …) 과 겹치는 uniform 은 Forward+ 에서만 'Redefinition'", "밝은 순 초록은 톤 매핑 (ACES) 에서 연두가 됨: (0.27, 0.785, 0.2) 가 거의 끝"]
  known_weak: ["사람 손으로 해 보지 못함 (자동 조작과 그림으로 봄)", "소프트웨어 렌더러에서만 잼: 길들인 셋이 앞에 보일 때 한 프레임이 웹 렌더러 +0.6 %, Forward+ +11 % (거친 값; README 의 성능)"]
  left_out: "1.103.0 뒤에 올라온 보조 세션들의 새 일은 합치지 않음 (12월 24일 14:55 UTC 에 봄; 여섯 모두 도는 중): C-ㄷ stage6-race b58c433 (엘프의 바람걸음을 Q 로 쓰는 스킬로, 오크의 보상 피의 갈증·전쟁의 포효, 악마의 보상 날개·속삭임, 한 판은 한 종족으로), C-ㄹ stage5 5155586 (5-2 의 전격의 거인과 싸우는 규칙과 봇 셋), C-ㅂ claude/focused-cannon-ue6a4b 8464a75 (2-N; 최종 검사 여덟의 셈이 바뀌니 합치면 최종 시험을 권함), C-ㄱ stage4-drone-a 7da2b8f (스테이지 4 우주선 안을 주인의 복도 모습으로), C-ㅁ stage1 43a7b2a (스테이지 1·1-1·1-2 의 모든 사람을 깎은 몸으로 = d5f5fb6 까지; 1-3 의 광선검 결투는 만드는 중), C-ㄴ stage-final 48f76c8 (신궁과 두 병사, 공군기지 습격은 만드는 중)"
  when_merging: ["층 14 를 쓰는 브랜치는 아직 없음 (6개 모두 봄)", "C-ㄷ 의 animals.gd 가 타고 내리는 곳 (ride_on·get_off) 을 바꾸면 --only=tame 의 '언제' 를 봄", "여섯을 모두 합치면 모델과 소리가 19 MB 쯤 늘어 GitHub 의 파일 하나 (100 MiB, 웹판의 index.pck) 를 넘음: 웹판 데이터를 둘로 나누거나 웹판의 내보내기에서만 큰 그림을 빼는 길 (해 보지는 않음; 마이작 ZIP 은 1.105.0 부터 만들지 않음)"]
- id: lion_1_103_0
  what: "C-19 의 뒷부분 (주인의 말 \"2. 스테이지3의 사자이다. 최고화질3d 모델링으로 만들어.  동영상은 사자가 스킬인 포효를 쓰는 순간이다.\") 으로 한 일: 스테이지 3·3-1·3-2 의 모든 숫사자를 주인의 사진 다섯 장대로 깎은 모델로, 포효의 몸짓과 소리는 동영상대로 (README '스테이지 3의 사자')"
  state: done
  code: {pose_and_draw: lionart.gd, hooks: "animals.gd _art_build · HITS · cry · king_roar · _biter (포효 1.4 → 2.6 s), game.gd (warm), cutscene.gd·safari.gd (cry)", sounds: "tools/make_lion_sounds.py → sounds/lion_*.wav 17개", make: "tools/lion/ (build.sh 4분쯤; 주인의 사진은 저장소에 없음)"}
  known_weak: ["가까이서 무거움: 사자 하나가 고운 메시로 9만 4천 삼각형 (그래서 12 m 안에서만 씀)", "소리는 사람 귀로 못 들어 봄", "갈기는 아주 가까이서 보면 사진의 가는 털보다 굵은 묶음으로 보임 (묶음 하나가 삼각형 여덟에서 열둘)"]
  shade: "MoonShadow.FUR (5): 스테이지의 그늘은 받고 AO 는 비켜 감 (사자의 몸과 털, 코뿔소). 웹판은 World.shadow_fur 가 그늘 층의 둘째 번 그리기 (style 의 ride 인 3·3-1·3-2 만). 그늘 층의 값은 World._shade_set 으로 넣어야 둘에 다 들어감. 얼룩말은 예전 그대로 (AO 받음)"
  met: "사자를 넣다가 찾은 예전 버그 셋도 고침 (BUGS.md 의 1.103.0): 끌 때 엔진이 멈추던 것 (Gfx.stand_layers), 다시 시작할 때마다 앞 판이 메모리에 남던 것 (Foe.gone, World.dispose, Realm.clear), 가장 좋은 화질에서 코뿔소의 접힌 살이 검은 띠가 되던 것 (위의 shade). 검사 --only=closing, lion"
  left_out: "아래 tame_line_1_104_0 의 left_out (더 새로 봄)"
  when_merging: ["C-ㄷ: 바람걸음 때 동물이 나를 못 보는 것 (Foe.eyes·gaze, WindWalk) 을 lionart.gd 에도 넣음 (_mind 에 주는 cam.origin 과 near 두 곳: 그 브랜치가 zebraart.gd 에 한 것 그대로), 포효는 animals.gd 에 이미 있음", "C-ㅁ: 그 브랜치의 BUGS.md 에 '남은 문제' 로 있는 둘 (메모리에 남음, 끌 때의 엔진 경고) 은 여기서 고쳤으니 지움; 할아버지·광선검의 shade() 는 같은 뜻을 풀어 쓴 것이라 그쪽 것을 받음", "새 스테이지나 새 몸은 --only=closing 의 목록에 더함"]
  next: "주인이 악마의 보상, C-ㄹ 의 5-2 거인 싸움 규칙, 2-2 보스의 음악을 정하면 그것부터. C-ㄷ·C-ㅁ 은 주인이 합치라고 하면 다음 버전에"
- id: readme_phase_wording
  what: "README:73 '주방처럼 2단계(BathArt, 모습 100%)까지 했습니다' 와 :65 / :80 '2단계의 방법' ↔ B-87 답 '넷 다 1단계'"
  state: "주인에게 고칠지 물었음 (B-87 끝), 답 없음 → 답이 오면 고침"
- id: final_test
  what: "최종 시험 한 번 권함 (§6 recommend_final)"
- id: kitchen_bath_audio
  what: "자기 BGM, 새 장치 소리, 바탕 소리 (다음 일의 1순위 후보)"
- id: phase3
  what: "욕실 STREAM / SLICK / STEAM, 문; 주방·욕실·거실 팀 모드 (길은 있음)"
  owner_decides: true
- id: phase2
  what: "5-1~5-3 사진 대조"
  needs: "주인의 사진·영상"
- id: bath_balance
  what: "욕실이 주방 바로 다음이 된 뒤의 난이도 (fight 19: 봇 6~11개 잡고 16~34 s 에 쓰러짐)"
- id: bugs
  what: "BUGS.md '한눈에': 가장 먼저 고칠 것이던 지어낸 코인 건네기는 1.120.0 에 고침; 진짜 문제 남은 19건, 리뷰 밖 24건 (1.100.0 에 제트팩의 작은 틱 소리: 주인이 고치지 말고 적어만 두라고 함), 확인 못 한 16건 (1.107.0)"
```

## 10 · recipes

### R1 · 방에 자기 BGM (예: 5-1 주방, 5-2 욕실)

```text
spec   → 주인 지시서가 오면 그대로. 없으면: 조성·템포·박자·층 4~6·상태 (spawn / explore / cover / battle)·스팅어 (입장·클리어·위기)
         본보기: tools/make_living_music.py, download/stage5-4-living-room-guide.md §7, tools/make_music.py
make   → tools/make_<room>_music.py: numpy 합성 → ffmpeg libvorbis → godot/music/<p>_*.ogg (층 길이 = 고리 길이, 이음매 매끈)
check  → tools/check_<room>_music.py (check_living_music.py 처럼: 길이 ±1 ms, 이음매, 크기, 층 합)
engine → music.gd: 새 set (L_LAYERS·L_MIX·L_GAIN·L_LOBBY·L_LEADIN 처럼 접두 붙인 상수), _start_<x> / _stop_<x> / _<x>(adt, dt, ctx) 를 update() 에 연결, status() 에 상태; §4 web_rules 지킴
route  → main.gd music_ctx: Store.TOY_MAP 으로 고름 (living_for 를 일반화하거나 <room>_for 추가); 브리핑에서 'warm'
feed   → To<Room>.music(player, foes) (ToyLiving.music 처럼: 숨는 곳 = ToyRoom.hiding, 가까운 적, 싸움 열기)
tests  → run.gd _only 에 새 묶음 (예: kmusic, bmusic; 본보기 _living_music 15460줄, 두 벌을 넘나드는 곡은 _village_music 15846줄 (1.94.0)); kitchen / bath 묶음의 "the march's quiet verse plays under …" 검사 (12973, 13239줄) 는 ToyRoom.hiding 을 봄 → 새 곡도 숨는 곳을 쓰면 그대로, 행진곡이 아니게 되면 그 글만 고치고 보고서에 적음; _music() 의 행진곡 검사는 방 (9) 에 그대로; web_sound.js 에 층 동시 시작·멈춤 검사
docs   → AUDIO.md 새 절 (파일·바이트), README 그 방 절과 음악 절, CLAUDE.md 관련 시험 줄
size   → pck 가 커지면 조각은 자동; 웹판의 index.pck 은 100 MiB 아래
```

### R2 · 효과음·바탕 소리 (예: 욕실 물방울, 환풍기)

```text
tools/make_sounds.py 에 만드는 함수 (접두 예: toy_b_*, toy_k_*) → python3 tools/make_sounds.py <이름…> → godot --import
코드: 장치·자리에서 Snd.toy(name, gain, at, pitch) (자리·거리는 Snd 가 함) / 바탕은 Snd.loop(name, gain, pitch) (자리 없음 → 거리는 gain 으로; 본보기 toy_living.gd 897·921줄)
AUDIO.md 기록; run.gd 에 '그 일에 그 소리가 울린다' 검사
```

### R3 · 방 모습 다듬기

```text
<room>_art.gd / <room>_tex.gd → 모양이 바뀌면 빛 다시 굽기 (room_light_bake.tscn -- --<map>)
→ 눈부심 두 렌더러 (aim --only=toy, --only=fplus) → '그린 것이 상자를 채움' 검사 (--only=<map>)
→ 성능 잼 (llvmpipe, compat, 1280×720, 장난감 100 싸움 중: 메시·삼각형·그리기 호출·프레임 중앙값 / 99%)
→ 바꾼 화면은 그림을 찍어 봄 (작전 판은 다섯 크기). 2단계는 주인 사진·영상이 있어야 함
```

### R4 · 3단계 상호작용

```text
주인이 정함. 자리: ToyBathroom.STREAM / SLICK / STEAM; 팀 모드 길은 ToyMatch.<MAP>_NODES / _EDGES 에 있음
```
