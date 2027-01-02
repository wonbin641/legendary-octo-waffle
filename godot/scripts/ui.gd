class_name Ui
extends Control
## Every screen that is not the fight itself: the main menu (the harbour control console), the shop, the weapon layout, gun
## customisation, the codex, settings and saving, the briefing, the pause and the result sheet.

const NIGHT := Color("0d1220"); const INK := Color("ece6d8"); const STEEL := Color("8f9bb0"); const SODIUM := Color("f2a33a")
const ALARM := Color("ff5260"); const VITAL := Color("5ed6b0"); const LINE := Color(0.56, 0.61, 0.69, 0.35)
const NOTE := {23: "해 질 녘의 방벽 · 좀비가 웨이브마다 더 많이, 더 질기고 빠르게 끝없이 몰려옴 · 고정 기관총 포대 6곳과 엎드려서 쏘는 진지 3곳 · 관문 셋이 부서지면 마당으로 들어옴 · 벽 안에 살아 있는 좀비가 30마리면 끝 · 웨이브를 막을 때마다 번 돈을 챙기고 탄약·해독약 보급과 수리 · 가장 많이 막은 웨이브가 기록", 26: "폭격이 끝난 강릉 공군 기지 · 발칸에서 내려 걸어서 싸움 · 기지에 내린 공수부대를 몰아내고 작전본부, 탄약고, 레이더 기지, 엄체호, 관제탑을 차례로 되찾기 · 구해 낸 의무병과 통신병이 함께 싸움 · 모래주머니 뒤에서 몸을 숙이면 총알을 피함 · 소총이 없으면 공군 소총 한 자루를 빌려줌 · 목표를 이룰 때마다 번 돈이 내 것이 되고, 쓰러지면 그 목표부터 다시 시작할 수 있음",
	25: "강릉 공군 기지 · 아침의 대규모 폭격 뒤 다섯 파로 몰려오는 드론과 적기 100대 · 발칸포에 앉아 기지를 지키기 · 새 탄띠를 거는 데 1분 · 발칸을 네 대까지 더 사고(한 대 30만 원) 군인을 고용(한 명 10만 원)할 수 있음 · 군인이 없는 발칸은 비어 있으니 옮겨 앉을 수 있음 · 내려오면 내 무기로 싸움 · 건물 여섯이 부서질수록 기지 방어도가 떨어지고 0이 되면 패배 · AN-2, 샛별-9, 샛별-4는 신궁에 맡길 수도 있음",
	28: "가로·세로·높이 700 m의 화려한 주석궁 · 김일성·김정은 동상이 선 광장 · 대전과 연회장, 상황실, 옥좌의 방 · 황금 승강기로 560 m 전망대까지 · 김정은이 쓰러지면 북한이 항복", 29: "주인공과 전우 스무 명이 사는 내무반 · 침상과 관물대, 총기함, 텔레비전 · 다가가 말을 걸면 저마다 대답합니다 · 싸움 없음", 27: "최종장의 시네마틱을 찍는 전쟁 시뮬레이션 · 국군과 북한군 200개 부대 · 전차, 비행기, 군함, 미사일, 핵폭탄 · 상륙작전 · 무너지는 도시 · 비와 눈 · 자동 카메라와 자유 카메라", 22: "폭풍 속의 폐허 도시 · 좀비 수백 마리가 한 덩어리로 뭉친 16 m 거인 · 주변 좀비를 움켜쥐어 먹고 체력을 회복 · 온몸의 머리가 함께 울부짖으면 벽이나 차 바로 뒤로 · 빨간 상처를 맞혀 무릎 꿇리기 · 체력 1,000에 감염과 중독까지 · 해독약은 쓰러뜨린 좀비에게서", 21: "벌판과 5 m 방벽 · 좀비 200마리가 네 번에 나눠 몰려와 서로를 밟고 쌓아 올라옴 · 벽 위 난간과 튀어나온 초소 두 곳에서 막기 · 스테이지 2처럼 체력 없이 감염과 중독만 · 벽 위 상자에 해독약 · 50마리를 잡을 때마다 탄약 보급", 1: "밀수 조직원 100명 · 총소리를 들으면 몰려옵니다", 6: "오토바이 헬멧 쓴 조직원 100명 · 헬멧은 헤드샷 한 번에 벗겨짐 · 보스는 광선검", 5: "단검 27 · 야구방망이 23 · 자폭맨 · 저격 · 보스는 기관총 · 오른쪽 아래 구석에서 시작", 24: "컨테이너로 둘러싼 결투장 · 파란 광선검 두 자루를 든 쌍검 두목 하나 · 총은 못 쓰고 1-1에서 얻은 광선검 한 자루로만 싸움 · 노란 신호는 막기, 빨간 신호는 피하기",
	2: "불타는 오두막 마을 · 좀비 100마리 · 체력 없이 감염과 중독만 · 해독약 상자는 오두막 안에만", 7: "넓은 사파리 · 5분 뒤 동물 93마리가 가운데 감시탑으로 습격 · 탑 체력 10,000", 8: "우리를 하나씩 · 앞 우리 동물을 다 잡아야 원숭이 박사가 다음 우리를 엶 · 모든 우리 방탄유리",
	9: "아이 방 전체가 싸움터 · 장난감 100개 · 플라스틱 군인, 액션 피규어, 태엽·RC 유닛, 조립 블록 피규어",
	17: "부엌 전체가 싸움터 · 장난감 100개 · 가스레인지 불판, 냉장고 꼭대기, 아일랜드 식탁 밑 굴, 싱크대 · 바닥을 도는 로봇 청소기 · 토스터 발사대",
	19: "욕실 전체가 싸움터 · 장난감 100개 · 거울 선반의 저격수, 세면대 밑 굴, 샤워 부스와 타일 벤치, 김 오르는 욕조 · 욕조를 도는 고무 오리 보트 · 비누 펌프와 배수구 물줄기 발판",
	20: "거실 전체가 싸움터 · 장난감 100개 · 처음 보는 적 아홉 · 벽난로와 괘종시계, 책장의 책 계단, 소파 뒤 · 샹들리에를 도는 장난감 비행선 · 꼬마전구 줄과 풀무 발판 · 모든 공격은 왈츠의 박자에 떨어집니다",
	3: "우리 10개가 차례로 열리는 연구소 · 얼룩말·기린·코끼리를 타고 싸움 · 보스 고릴라는 방탄유리 우리에",
	4: "우주선 에어록과 ┌자로 꺾인 복도 · 로봇 100대: CCTV 포탑, 격투 순찰 로봇, 드론 떼, 바리케이드 뒤에 숨은 스파이더 마인 · 상자·회복 물약 없음 · 복도 끝 운전실 문 앞까지 가면 클리어(경비 로봇 넷이 지킴), 로봇을 모두 처치해도 클리어 · 문 너머가 운전실(4-2)",
	14: "복도 끝 2층 운전실 · 여왕벌드론과 호위 드론 15대 (드론 A 10대가 여왕벌 둘레에서 떼 지어 지킴) · 창 돌진 · 수컷벌 소환 · 꿀 · 쓰러뜨리면 메인홀 열쇠와 함께 클리어, 운전실 왼쪽 계단 아래 문이 열려 메인홀 가는 길이 열림",
	15: "유리 천장 너머 우주가 보이는 메인홀 · 최종 보스 응애 · 구덩이 속 거대 로봇(내려찍기 충격파는 점프로 넘기) → 무중력 속 비행접시 → 살려 달라고 비는 맨몸의 응애",
	10: "엘프의 숲 · 고른 종족의 전사들이 차례로 혼자 싸움 (모두 쓰러지면 끝) · 엘프 60명과 대마법사 · 회복은 달샘 (악마는 불 흡수도) · 보스전 총·헬멧·제트팩 필요 없음",
	11: "정사각형 평원 · 네 모서리의 엘프·드워프·오크·악마 건물 · 고른 종족의 건물은 아군을, 나머지 셋은 적을 소환 · 적 건물과 남은 적을 모두 쓰러뜨리면 클리어 · 보스전 총·헬멧·제트팩 필요 없음", 12: "오크의 땅 · 준비 중",
	13: "악마의 땅 · 숲속 캠프에서 무너진 외성문, 용암 위 사슬 다리, 탑의 나선 계단을 지나 꼭대기 제단의 심연의 대군주 바알까지 · 회복 물약 상자 없음 · 보스전 총·헬멧·제트팩 필요 없음",
	16: "악마의 칼데라 · 끓는 용암 위 세 층(감시 회랑, 쇠사슬에 매달린 제단, 유황 협곡) · 고른 종족으로 혼자 악마 37과 심연의 고문관을 모두 쓰러뜨리면 클리어 · 회복 물약 상자 없음, 셋마다 물약 · 보스전 총·헬멧·제트팩 필요 없음"}
# (six columns: the main stages along the top, 1, 2, 3, 4-1, 5 and 6-1; each stage's later parts hang under it, 1-1 and 1-2 under 1,
# 3-1 and 3-2 under 3, 4-2 and 4-3 under 4-1, 6-2 and 6-3 under 6-1; from 6-2 back to the left, 6-A, and 6-B under it. Each its
# [column, row] on the board's grid since 1.66.0, laid out from the board's room: _geom. 1.87.0: 5-1 (the kitchen) under 5, and so
# a fourth row: 6-2 and 6-3 a row lower, 6-A and 6-B with them; 5-3 waits off the board until it is built. 1.88.0: 5-2 (the yard)
# under 5-1, and so 6-A a row lower again, under it (its track from 6-2 bent down the gap between their columns: track_pts), 6-B
# back to its left, under 4-3: still four rows. 1.89.0: 5-3 (the bathroom) under 5-2, and so a fifth row: 6-A under 5-3 (its
# track from 6-2 down the same gap, a row further), 6-B to its left again, under 4-3's column. 1.90.0: 5-3 (the living room) left
# of 5-3, under 4-3 in its column (no track between them): still five rows, 6-A and 6-B where they were. 1.92.0: the yard gone,
# 5-2 (the bathroom) and 5-3 (the living room) under 5-1 in its column, as 5-1 to 5-3 were in 1.89.0: still five rows, 6-A
# under 5-3 and 6-B to its left where they were; under 4-3 empty again. 1.102.0: 2-1 (the wall) under 2, in the one column
# that had no row under its first; 2-2 under 2-1; 2-N under 2-2, its track from 2-1 (which opens it) down the gap beside 2-2: track_way, (1.107.0)). 1.117.0: 8 under 3-2, 8-1 beside it under 4-3 and 8-2 under it, tracks among the three alone: the free places of the two last rows)
const NODE_AT := {1: [0, 0], 2: [1, 0], 3: [2, 0], 4: [3, 0], 9: [4, 0], 10: [5, 0],
	6: [0, 1], 5: [0, 2], 24: [0, 3], 21: [1, 1], 22: [1, 2], 23: [1, 3], 7: [2, 1], 8: [2, 2], 14: [3, 1], 15: [3, 2], 17: [4, 1], 19: [4, 2], 20: [4, 3], 11: [5, 2], 12: [5, 3], 13: [4, 4], 16: [3, 4], 25: [0, 4], 26: [1, 4], 27: [2, 3], 28: [3, 3], 29: [2, 4]}   # (최종장, a chapter of its own: its two parts side by side at the bottom left, a track between them alone, 1.110.0)
const TRACKS := [[1, 2], [2, 3], [3, 4], [4, 9], [9, 10], [1, 6], [6, 5], [5, 24], [2, 21], [21, 22], [21, 23], [3, 7], [7, 8], [4, 14], [14, 15], [9, 17], [17, 19], [19, 20], [10, 11], [11, 12], [11, 13], [13, 16], [27, 28], [27, 29], [25, 26]]
const BUILT := [1, 6, 5, 24, 2, 21, 22, 23, 3, 7, 8, 4, 14, 15, 9, 17, 19, 20, 10, 11, 13, 16, 27, 28, 29, 25, 26]   # stages the Godot version can play so far
static var _rows := 0
## the board's rows: as many as NODE_AT uses (four since 1.87.0, five since 1.89.0)
static func board_rows() -> int:
	if _rows == 0:
		for s in NODE_AT: _rows = maxi(_rows, int(NODE_AT[s][1]) + 1)
	return _rows
const TRACK_ON := Color(INK, 0.75)   # an open track on the board, and its arrow to the other page: the console's ink (the amber until 1.66.0)
const DOT_HINT := "동그라미를 누르면 바로 출동"   # (over the board: a stage's dot starts it, 1.57.0)
const RACE_SHORT := {"elf": "엘", "dwarf": "드", "orc": "오", "demon": "악"}

var f_title: Font; var f_body: Font; var f_bold: Font; var f_mono: Font
var game: Game; var guns: Guns
var is_touch := false
var pad := false; var pad_ps := false   # a game pad is what was used last (Main._pad_turn): its names in the words, 1.71.0
var zoom := 1.0   # a tablet's touch screen enlarged as a phone's (main.touch_zoom): laid out as a phone's, however tall
var sel := 1                      # the stage picked on the map
var screens := {}
var cur := ""
var back_stack: Array = []
var do_deploy: Callable; var do_resume: Callable; var do_quit: Callable; var do_menu: Callable; var do_again: Callable; var on_settings: Callable
var in_stage := false             # a stage is under way (the shop and the layout are opened from the pause)
# menu parts
var strip: Control; var rail: Control; var board: Control; var detail: PanelContainer; var stage_btns := {}; var rail_btns: Array = []
var d_code: Label; var d_name: Label; var d_note: Label; var d_best: Label; var d_spec: Label; var d_spec_list: Label; var d_go: Button; var d_msg: Label
var d_rec: Button; var d_rec_more: Label   # the record's cell, and its "순위 ›" (1.93.0)
var strip_l: Label; var strip_r: Label; var brand: Control
var strip_brand: Control   # a phone's: the name in the top line, so that all seven of the rail fit a low screen (1.65.0)
var strip_links: Array[Button] = []   # the menu's top line's links (menu_links)
var shop_ctx := 0                 # the stage whose recommended kit the shop shows first (0: none)
var shop_list: VBoxContainer; var shop_msg: Label; var shop_head: Label; var shop_money: Label
var lo_list: VBoxContainer; var lo_sum: Label; var lo_msg: Label
var cu_gun := "pistol"; var cu_body: VBoxContainer
var cx_tab := "gun"; var cx_list: VBoxContainer; var cx_drawn := Vector2.ZERO   # (cx_drawn: the screen it was drawn for)
var boss_ui: BossBook = null:   # the page behind a boss's card (자세히 보기, 1.111.0), there whichever of the menus are built
	get:
		if boss_ui == null: boss_ui = BossBook.new(self)
		return boss_ui
var ws_list: VBoxContainer; var ws_msg: Label   # the tower's alchemy workshop (6-A's spoils)
var set_body: VBoxContainer; var set_msg: Label
var dlg_title: Label; var dlg_text: Label; var dlg_in: LineEdit; var dlg_msg: Label; var dlg_ok: Button; var dlg_kind := ""
var br_title: Label; var br_code: Label; var br_map: Control; var br_note: Label; var br_gear: Label; var br_go: Button; var br_guns: BatteryCard; var br_fight: AssaultCard
var br_god: CheckBox; var br_god_note: Label   # 무적, where it can be on (developer mode, or a stage or mode won before: 1.51.0)
var br_modes: HFlowContainer   # stage 5: the sweep, or one of the three team modes
var br_wait: Label   # (making: how far the stage's looks are, the first time after the game was installed)
# the tactical map: drawn on the briefing and on its own screen (M, the pause's map button, the touch map button)
var tac: TacMap
var br_body: VBoxContainer; var br_box: BoxContainer; var br_side: VBoxContainer; var br_leg_h: HFlowContainer; var br_leg_v: VBoxContainer
var mp_box: BoxContainer; var mp_map: Control; var mp_side: VBoxContainer; var mp_leg_h: HFlowContainer; var mp_leg_v: VBoxContainer; var mp_code: Label; var mp_hint: Label
var do_map: Callable; var do_map_close: Callable
var map_short := false   # a short landscape screen: the map on the left, the rest beside it
var pa_note: Label; var pa_body: VBoxContainer
var law_ui: LawUi = null:   # stage 6's law: its own screens (1.101.0), there whichever of the menus are built (the checks build a few)
	get:
		if law_ui == null: law_ui = LawUi.new(self)
		return law_ui
var coop: CoopUi = null:   # 협동's own screens: the door, and the room (1.112.0)
	get:
		if coop == null: coop = CoopUi.new(self)
		return coop
var pack_ui: StagePack = null:   # what a stage has of its own (최종장, 1.110.0; stage 8's and 2-2's on the web, 1.117.0), fetched and read in before it is begun: the window that says so
	get:
		if pack_ui == null: pack_ui = StagePack.new(self)
		return pack_ui
var korea_ui: KoreaUi = null:   # stage 8's roster of the hundred soldiers (1.117.0), the same way
	get:
		if korea_ui == null: korea_ui = KoreaUi.new(self)
		return korea_ui
var ov: Dictionary = {}
## 움직임 줄이기 (1.74.0, Main.apply_settings): the windows fade in and out without growing or shrinking, the buttons do not
## sink or lift, the result's numbers land without their pop
static var calm := false

# ---------------- small builders ----------------
func lbl(text: String, font: Font, size: int, color: Color, wrap := false) -> Label:
	var l := Label.new(); l.text = text; l.add_theme_font_override("font", font); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", color)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _box(bg: Color, border: Color, bw := 1, pad := 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new(); sb.bg_color = bg; sb.border_color = border; sb.set_border_width_all(bw); sb.set_content_margin_all(pad)
	return sb

func btn(text: String, kind := "ghost", cb: Callable = Callable()) -> Button:   # kind: primary, ghost, small, rail
	var b := Button.new(); b.text = text; b.focus_mode = Control.FOCUS_ALL
	var primary := kind == "primary"
	b.custom_minimum_size = Vector2(0, 44); b.add_theme_font_override("font", f_title if primary else f_bold); b.add_theme_font_size_override("font_size", 22 if primary else (13 if kind == "small" else 14))
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := StyleBoxFlat.new(); sb.set_content_margin_all(8); sb.content_margin_left = 16; sb.content_margin_right = 16
		if st == "focus": sb.draw_center = false; sb.border_color = SODIUM; sb.set_border_width_all(2); sb.set_expand_margin_all(2)
		elif kind == "rail": sb.bg_color = Color(INK, 0.0 if (st == "normal" or st == "disabled") else 0.14); sb.content_margin_left = 16; sb.content_margin_right = 12   # (the console's ink, not the amber: 1.66.0)
		elif st == "disabled": sb.bg_color = Color(NIGHT, 0.5); sb.border_color = Color(STEEL, 0.2); sb.set_border_width_all(1)
		elif primary: sb.bg_color = SODIUM if st == "normal" else SODIUM.lightened(0.15)
		else: sb.bg_color = Color(NIGHT, 0.6 if st == "normal" else 0.9); sb.border_color = Color(STEEL, 0.45 if st == "normal" else 0.95); sb.set_border_width_all(1)
		b.add_theme_stylebox_override(st, sb)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(c, NIGHT if primary else INK)
	b.add_theme_color_override("font_disabled_color", Color(STEEL, 0.85))   # (0.6 until 1.65.0: too faint to read)
	if kind == "rail": b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if cb.is_valid(): b.pressed.connect(cb)
	return b

## the pages the menu links to: on the web the Windows version's installer, and in every build (the web, the Windows
## and Linux versions, the Android app) the game's post on FM Korea. [label, short label, address]
## the game's name in a line (1.108.0, the owner's: "이 게임의 제목을 바꾼다. 국방온라인 :야르07 로"; until then 야르 07, in English Yarr! 07), and its parts
## as they are drawn, 07 in the amber. The window's title and the page's are project.godot's; the installer's, the app's and the pages' are
## written in export_presets.cfg and tools/ ("-- --only=name" holds them all together, and that the save's folder keeps its old name)
const GAME := "국방온라인: 야르07"
const GAME_A := "국방온라인"; const GAME_B := "야르"; const GAME_C := "07"
const LINK_WINDOWS := "https://github.com/wonbin641/legendary-octo-waffle/releases/latest/download/Yarr07-Setup.exe"   # (GitHub's releases: the newest version's; until 1.100.1 the repository's download/)
const LINK_POST := "https://www.fmkorea.com/10589972531"
static func menu_links(web: bool) -> Array:
	var l: Array = []
	if web: l.push_back(["윈도우 버전 받기", "윈도우판", LINK_WINDOWS])
	l.push_back(["에펨코리아 글", "펨코", LINK_POST])
	return l

## a page opened from the game: in a new tab on the web, in the device's browser elsewhere
var opener := Callable()   # (the checks put their own here, so that nothing is opened)
func open_link(url: String) -> void:
	last_link = url
	if opener.is_valid(): opener.call(url); return
	if OS.has_feature("web"): JavaScriptBridge.eval("try{window.open(%s, '_blank', 'noopener')}catch(e){}" % JSON.stringify(url))
	else: OS.shell_open(url)

## a link in the menu's top line: plain text in the line's own letters that opens its page (in the console's ink, as wide and as tall
## as a finger: 44 points, 1.66.0)
func _link_btn(text: String, url: String) -> Button:
	var b := Button.new(); b.text = text; b.flat = true; b.focus_mode = Control.FOCUS_ALL; b.set_meta("url", url); b.custom_minimum_size = Vector2(44, 44)
	b.add_theme_font_override("font", f_mono); b.add_theme_font_size_override("font_size", 12)
	for c in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(c, INK)
	var fs := StyleBoxFlat.new(); fs.draw_center = false; fs.border_color = SODIUM; fs.set_border_width_all(1); fs.content_margin_left = 10; fs.content_margin_right = 10
	b.add_theme_stylebox_override("focus", fs)
	for st in ["normal", "hover", "pressed"]:
		var e := StyleBoxFlat.new(); e.bg_color = Color(INK, 0.1 if st == "pressed" else (0.06 if st == "hover" else 0.0)); e.content_margin_left = 10; e.content_margin_right = 10; b.add_theme_stylebox_override(st, e)
	b.pressed.connect(func() -> void: open_link(url))
	return b

func hbox(sep := 8) -> HBoxContainer:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", sep); return h
func vbox(sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return v
func clear(n: Node) -> void:
	for c in n.get_children(): n.remove_child(c); c.queue_free()

## room round a sheet's list inside its scroller (at its sides, over and under it), so that a button at the end of a row lifts under
## the mouse (LIFT) with its edge whole (1.95.1: the scroller, just as wide as the list, cut it off). The list is where it was: the
## scroller is that much larger, out into the sheet's own margin
const SHEET_ROOM := Vector2i(6, 2)
## a document sheet over the dimmed scene: [root, body (inside a scroller), footer row, message label]
func sheet(key: String, title: String, code: String, max_w := 760.0) -> Array:
	var root := Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.visible = false; add_child(root); screens[key] = root
	var dim := ColorRect.new(); dim.color = Color(NIGHT, 0.62); dim.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(dim)
	var panel := PanelContainer.new(); panel.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.94), LINE, 1, 16)); root.add_child(panel)
	panel.set_meta("max_w", max_w); root.set_meta("panel", panel)
	var v := vbox(10); panel.add_child(v)
	var head := hbox(); v.add_child(head)
	var t := lbl(title, f_mono, 12, STEEL); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t.clip_text = true; head.add_child(t); var c := lbl(code, f_mono, 12, SODIUM); head.add_child(c)
	root.set_meta("title", t); root.set_meta("code", c)
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = TOUCH_SLOP
	var out := MarginContainer.new(); out.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(out); out.add_child(sc); var room := StyleBoxEmpty.new(); sc.add_theme_stylebox_override("panel", room)
	for m: Array in [["left", SHEET_ROOM.x], ["right", SHEET_ROOM.x], ["top", SHEET_ROOM.y], ["bottom", SHEET_ROOM.y]]: out.add_theme_constant_override("margin_" + m[0], -m[1]); room.set("content_margin_" + m[0], m[1])
	var body := vbox(10); sc.add_child(body)
	# the buttons along the bottom go on to a second line when they do not fit (the browser game's .actions wrap)
	var foot := HFlowContainer.new(); foot.add_theme_constant_override("h_separation", 8); foot.add_theme_constant_override("v_separation", 8); v.add_child(foot)
	var msg := lbl("", f_body, 13, SODIUM, true); msg.custom_minimum_size.x = 200.0; foot.add_child(msg)
	return [root, body, foot, msg]

func layout() -> void:
	_layout_maps(); _layout_ask(); _layout_cont()
	if cur == "over" and ov.has("recs") and ov_most != _over_most(): _over_recs(false)   # (the screen turned or the window sized: as many of the records as it has room for, 1.93.0)
	_layout_over(); _layout_hero(); law_ui.layout(); boss_ui.layout(); korea_ui.layout()
	for q in rows3: if is_instance_valid(q): (q as BoxContainer).vertical = size.x < ROW3
	for key in screens: _size_panel(screens[key])
	_layout_menu(); _layout_title(); _place_note()
	if shop_list != null and cur == "shop" and _shop_cols_drawn != shop_cols(): render_shop()   # (the window widened or narrowed past SHOP_WIDE: its rows one or two to a line again)
	if cs_body != null and cur == "coins" and cs_order == "" and cs_cols_drawn != coin_cols(): render_coins()   # (the coin packs as many to a line as fit now)

## a screen's window in the middle at the top: as wide as its own width (the shop's wider with its rows two to a line) or the
## screen less 16, as tall as the screen less 16
func _size_panel(root: Control) -> void:
	if not root.has_meta("panel"): return
	var p: PanelContainer = root.get_meta("panel"); var w := minf(p.get_meta("wide") if (p.has_meta("wide") and shop_cols() > 1) else p.get_meta("max_w"), size.x - 16.0); var h := size.y - 16.0
	if p.has_meta("tall"): h = minf(h, p.get_meta("tall"))   # (a small window of a few lines, in the middle: 최종장's files, 1.110.0)
	p.position = Vector2((size.x - w) / 2, (size.y - h) / 2); p.size = Vector2(w, h)

func show_screen(key: String) -> void:
	var was := cur
	cur = key
	if key != was: trail.push_back(key if key != "" else "싸움"); trail = trail.slice(-8)
	for k in screens: (screens[k] as Control).visible = k == key
	_opening = true   # (opened afresh: its list starts at the top)
	if key == "title" or key == "menu": title_login = false   # (the account's screen left without signing in, or signed in: done either way)
	if key == "menu" and Cloud.left_behind and not old_out_asked and not in_stage and not Cloud.signed_in():   # (1.85.1: asked once a run, on the 메인메뉴)
		old_out_asked = true; open_dialog.call_deferred("old_out")
	elif key == "menu" and Law.due() and not law_ui.due_asked and not in_stage: law_ui.due_asked = true; law_ui.open.call_deferred()   # (a save from before with several peoples' rewards: which one it keeps, asked once a run, 1.107.0)
	elif key == "menu" and ask_after and not in_stage and not Coop.on():   # (협동: a choice between two progresses that came up in a room, 1.118.0)
		ask_after = false; if Cloud.asking(): open_account.call_deferred()
	if not news.is_empty(): say_news.call_deferred()
	match key:
		"title": refresh_title()
		"menu": page_to(sel); refresh_menu(); coin_told()   # (the board on the page with the stage picked)
		"shop": render_shop()
		"loadout": render_loadout()
		"custom": render_custom()
		"codex":
			if was != "boss" or cx_drawn != size: render_codex()   # (back from a page of it, 1.111.0: as it was left, not drawn again)
			boss_ui.back_in_book(was)
		"boss": boss_ui.render()   # (a page of the book: 자세히 보기, 1.111.0)
		"workshop": render_workshop()
		"settings": render_settings()
		"account": render_account()
		"coins": render_coins()
		"coinlog": render_coinlog()
		"records": render_records()
		"hero": render_hero()
		"oath": law_ui.render()   # (stage 6's law, 1.101.0)
		"coop": coop.render()
		"boon": law_ui.render_boon()
		KoreaUi.KEY: korea_ui.render()   # (stage 8's roster, 1.117.0)
		"pause": render_pause()
		"brief": _brief_gear()   # (back from the layout or the shop: the guns to deploy with, the kit, whether 출동 can be pressed)
		"over": _over_money()    # (back from the shop: the bag as it is now)
	if was != key: _win_motion(was, key)   # (every window's way in and out, the shop's since 1.71.0, all of them since 1.74.0)
	_opening = false
	if key != "": _focus_first.call_deferred(screens[key])

var _opening := false
## a list drawn again in its place (a button in it pressed): its scroller stays where it was, not sent back to the top (the
## rows go and come back, and for that moment there is nothing to scroll). Put back once the new rows are laid out
func _hold_scroll(list: Control) -> void:
	if _opening or not is_inside_tree(): return
	var sc := list.get_parent() as ScrollContainer
	if sc == null or sc.scroll_vertical <= 0: return
	var at := sc.scroll_vertical
	var put := func() -> void:
		if is_instance_valid(sc): sc.scroll_vertical = at
	put.call_deferred(); get_tree().process_frame.connect(put, CONNECT_ONE_SHOT)

var key_mode := false   # a touch screen a key has been pressed on: its focus shown from then on
func _focus_first(n: Node) -> void:
	if is_touch and not key_mode: return   # (1.65.0: a finger has no use for the focus, and its ring round 출동 looked like a choice made)
	if not is_instance_valid(n) or bool(n.get_meta("ghost", false)): return   # (a window gone again in the frame it came, as 출동 at once after the briefing: on its way out, it takes no focus. _ghost)
	for c in n.find_children("*", "Button", true, false):
		if (c as Button).is_visible_in_tree() and not (c as Button).disabled and (c as Button).focus_mode != Control.FOCUS_NONE and (c as Button).has_meta("first"):
			var keyed := title_keyed; title_keyed = false; (c as Button).grab_focus(); title_keyed = keyed   # (the focus a screen gives as it opens: no words for it, _title_focus)
			return

func open_sub(key: String) -> void:   # a screen opened from another: closing it goes back
	if key == "shop" and fighting(): return   # (no shop in a fight, whatever asks for it: 1.76.0, the owner's "게임 중간에 상점에 들어가서 살 수 없게해")
	var from := cur; back_stack.push_back(cur)
	if key == "loadout" and from != "loadout": lo_tab = "toy" if _toy_side(from) else "gun"; toy_pick = ""   # (the page for where it was opened from: 1.76.0)
	show_screen(key)
func close_sub() -> void:
	var to: String = back_stack.pop_back() if not back_stack.is_empty() else "menu"
	if to == "" and in_stage: do_resume.call()   # (opened straight from play, the room's sheet over the 내무반: on with it, 1.118.0)
	else: show_screen(to)

## a finger on a list (a phone, a touch screen): Godot's lists scroll as a dragged finger, sent on as the mouse, moves them,
## but only when the press gets to the list. So what is in a list (a button, a shop row's panel) lets the press through to it,
## all but what a finger drags itself (a slider, a text box), and a gun box opens when the finger lifts, not as it lands.
## A finger that moves more than TOUCH_SLOP (in the screen's points) scrolls, and the button under it lets go; one that
## stays put is a tap.
const TOUCH_SLOP := 10.0
func _touch_fit(n: Node) -> void:
	if not n is Control or not is_ancestor_of(n): return
	var c := n as Control
	if c.get_viewport() != get_viewport(): return   # (a gun box's drop-down is a window of its own: left as Godot makes it)
	if c.mouse_filter == Control.MOUSE_FILTER_IGNORE or c is ScrollContainer or c is Slider or c is ScrollBar or c is LineEdit or c is TextEdit or c is SpinBox: return
	var p := n.get_parent()
	while p != null and p != self:
		if p is ScrollContainer:
			c.mouse_filter = Control.MOUSE_FILTER_PASS
			if c is OptionButton and is_touch: (c as BaseButton).action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
			return
		p = p.get_parent()

func _ready() -> void:
	get_tree().node_added.connect(_touch_fit); get_tree().node_added.connect(_feel_fit)

## a button's feel (1.74.0, the skill's 9c and 3: "hover lifts, press sinks", each with its own sound): the mouse coming onto it
## lifts it a little (LIFT) with a breath of a tick (ui_hover, a real mouse's only: a finger's touch shows no hover); pressed down
## it sinks (SINK) and springs back as it is let go; taken (pressed), a soft click (ui_press). It grows about its middle and moves
## nothing beside it (a scale: the lists lay them out). Not the 초기화면's boxes (their own frame, and the words that follow the
## mouse over them), nor a disabled one (it shakes: shake). 움직임 줄이기 (calm): the sounds alone
const LIFT := 1.03; const SINK := 0.95
var _hover_at := -1.0   # (the last hover's tick: not more than one in 60 ms as the mouse runs down a list)
func _feel_fit(n: Node) -> void:
	if not n is BaseButton or n.has_meta("felt") or not is_ancestor_of(n): return
	var b := n as BaseButton; b.set_meta("felt", true)
	var lift := not b.has_meta("key") and not (b is OptionButton)   # (the 초기화면's boxes; a drop-down's list opens over it)
	b.mouse_entered.connect(func() -> void:
		if is_touch or b.disabled or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): return
		if lift: _btn_to(b, LIFT, 0.09)
		var now := Time.get_ticks_msec() / 1000.0
		if now - _hover_at > 0.06: _hover_at = now; Snd.play("ui_hover"))
	b.mouse_exited.connect(func() -> void: if lift: _btn_to(b, 1.0, 0.1))
	b.button_down.connect(func() -> void: if lift and not b.disabled: _btn_to(b, SINK, 0.05))
	b.button_up.connect(func() -> void: if lift: _btn_to(b, LIFT if (b.is_hovered() and not is_touch) else 1.0, 0.16, true))
	b.pressed.connect(func() -> void: Snd.play("ui_press"))
func _btn_to(b: BaseButton, k: float, sec: float, spring := false) -> void:
	if calm or not b.is_inside_tree():
		b.scale = Vector2.ONE; return
	var tw: Tween = b.get_meta("tw") if b.has_meta("tw") else null
	if tw != null and tw.is_valid(): tw.kill()
	if is_equal_approx(b.scale.x, k): return
	b.pivot_offset = b.size / 2.0
	tw = create_tween().set_ignore_time_scale(true); b.set_meta("tw", tw)
	tw.tween_property(b, "scale", Vector2.ONE * k, sec).set_trans(Tween.TRANS_BACK if spring else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
## every button at its size (the look over the screen: settle_motion)
func _settle_buttons() -> void:
	for b in find_children("*", "BaseButton", true, false):
		if b.has_meta("tw"):
			var tw: Tween = b.get_meta("tw")
			if tw != null and tw.is_valid(): tw.kill()
			b.remove_meta("tw")
		(b as Control).scale = Vector2.ONE

## a keyboard on a touch screen (a tablet's): from its first key on, the screens' first buttons take the focus as on a computer
func _input(e: InputEvent) -> void:
	_swipe(e)   # (the board's pages: a finger drawn sideways over it, 1.66.0)
	# (the 초기화면: a key or a pad moves the focus, a press of the mouse or a finger does not: _title_focus)
	if e is InputEventKey or e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf((e as InputEventJoypadMotion).axis_value) > 0.5): title_keyed = true
	elif e is InputEventMouseButton or e is InputEventScreenTouch: title_keyed = false
	if not is_touch or key_mode or not ((e is InputEventKey or e is InputEventJoypadButton) and e.is_pressed()): return   # (a pad's button too, 1.71.0)
	key_mode = true
	if cur != "" and screens.has(cur) and get_viewport().gui_get_focus_owner() == null:
		_focus_first(screens[cur])
		if get_viewport().gui_get_focus_owner() != null: get_viewport().set_input_as_handled()   # (that key only showed where the focus is)

func build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE   # (already in the tree: the offsets must be set too)
	tac = TacMap.new(); tac.game = game; tac.f_mono = f_mono; tac.f_bold = f_bold
	_build_title(); _build_menu(); _build_shop(); _build_loadout(); _build_custom(); _build_codex(); _build_settings(); _build_dialog(); _build_account(); _build_coins(); _build_coinlog(); _build_records(); _build_hero(); law_ui.build(); pack_ui.build(); coop.build(); korea_ui.build(); _build_brief(); _build_map(); _build_altar(); _build_pause(); _build_over(); _build_workshop(); _build_ask(); _build_cont(); _build_error(); _build_notice()
	resized.connect(layout); layout()

# ================= the 초기화면 (1.68.0, the owner's): the screen the game opens on =================
# Three oblong boxes one under another in the middle of the screen: 이지모드, 하드모드, 로그인. A mode's box goes into the 메인메뉴
# (the stage board) in that mode, as whoever is signed in on this device or as a guest; 로그인 goes into the 메인메뉴 of the mode
# played last (the account brings it from any device: Store.wanted), by way of the account's screen when nobody is signed in yet.
# The 메인메뉴's back button, Esc and its mode chip come back here (main.to_title).
# 1.69.0 (the owner's): the two modes' boxes say their names only (what each turns on, the line under them until then, is gone);
# who each is for shows beside the mouse while it is over the box (TITLE_HINT, written as the owner gave it, its spacing set).
# 1.70.0 (the owner's): the mouse's words wait 0.3 s (TITLE_WAIT); a mode's box chosen with the keyboard (or a pad) has them
# beside it; on a phone's browser they are the small line under the box's name (no mouse to hold over it). 로그인's line under
# it only says who is signed in (a guest's "바로 전에 하던 모드로 · 진행 상황은 계정에" is gone). On the Android app and a tablet
# (Store.easy_only: 이지모드 alone there) one box, 게임시작, into the 메인메뉴 in 이지모드.
# 1.75.0 (the owner's pick of its mockup: "어 이 시안대로 만들어"): the yard's own things in place of the console's panels
# (TitleArt). Each mode's box is a container's ribbed steel, 이지모드 green and 하드모드 red, with a dangerous-goods placard
# (a lock-on sight, a skull); 게임시작 green with a go sign; 로그인 the riveted zinc data plate off a container's door. The game's
# name is painted on a container the gantry crane at (24, 22) holds up over them on its four ropes (main.title_view stands the
# camera before that crane and puts its trolley where the ropes want it, title_hook_y); it sways a little, still with 움직임
# 줄이기. Who a mode is for is on a manila cargo tag (on a piece of twine from the pointer, or beside the box chosen with a key);
# on a phone's browser on a cream sticker under the mode's word. A box the mouse is over or the keyboard has chosen is lit
# and lifts 2 points, a phone's first box lit as the one to press; chosen with a key (or a pad) an amber ring goes round it;
# pressed, it sinks 2. Behind them the yard darkens to its edges and its foot, a thin mist drifting over the ground
const TITLE_HINT := {"easy": "초등학생, 유아 수준입니다", "hard": "일반적인 FPS를 해봤습니다"}
const TITLE_WAIT := 0.3   # how long the mouse is over a mode's box before who it is for shows
var title_btns := {}   # "easy", "hard", "login", and "start" (게임시작: the Android app's and a tablet's alone)
var title_hint: PanelContainer   # the words beside the mouse (or the box chosen with the keyboard) over 이지모드 or 하드모드: a cargo tag
var title_hint_lbl: Label
var title_hint_key := ""   # the box they are shown for ("": none shown)
var title_hint_by := ""    # shown by the "mouse" or by a "key"
var title_wait_key := ""   # the mode's box the mouse is waiting over ("": none)
var title_wait := 0.0      # how much longer it waits
var title_mouse := Vector2.ZERO   # where the mouse is on the 초기화면 (the words go by it once the wait is over)
var title_keyed := false   # the last thing pressed was a key (a keyboard's or a pad's): the focus it moves shows the words
var title_brand: Control   # the game's name on its container (title_rig), and what holds it up
var title_rig: Control     # the container: it sways about the trolley's underside (its pivot)
var title_air: ColorRect   # the yard's edges and foot darkened, and the mist (TitleArt.AIR_GLSL)
var title_hook := Vector2.INF   # where the trolley's underside is on the screen (main, as it draws the yard); INF: not known
var title_settle := 1.0    # how far the camera has come to the crane (main): the container shows as it gets there
var title_t := 0.0         # the 초기화면's own time (the sway)
var title_mist_t := 0.0    # the mist's (stopped with 움직임 줄이기)
var title_lay := {}        # the layout as last worked out: the name's container (rect, letters, code) and the trolley's height
var _rig_hook := Vector2.INF   # the ropes' top as last drawn (in the container's own units)
var title_login := false   # the account's screen opened from 로그인: once signed in (and the progress settled), on into the 메인메뉴
var do_title: Callable     # back to the 초기화면 (main.to_title)

func _build_title() -> void:
	var root := Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.visible = false; add_child(root); screens["title"] = root
	title_air = ColorRect.new(); title_air.color = Color.WHITE; title_air.material = TitleArt.material("air"); title_air.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_air.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(title_air)
	title_brand = Control.new(); title_brand.mouse_filter = Control.MOUSE_FILTER_IGNORE; title_brand.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(title_brand)
	title_rig = Control.new(); title_rig.mouse_filter = Control.MOUSE_FILTER_IGNORE; title_brand.add_child(title_rig); title_rig.draw.connect(_draw_rig)
	var skin := ColorRect.new(); skin.name = "Skin"; skin.mouse_filter = Control.MOUSE_FILTER_IGNORE; skin.material = TitleArt.material("steel"); title_rig.add_child(skin)
	var m: ShaderMaterial = skin.material; m.set_shader_parameter("col", _rgb(TitleArt.steel_of("name"))); m.set_shader_parameter("seed", 70.0); m.set_shader_parameter("glow_up", 0.16)
	var paint := Control.new(); paint.name = "Paint"; paint.mouse_filter = Control.MOUSE_FILTER_IGNORE; paint.material = TitleArt.material("spray"); title_rig.add_child(paint); paint.draw.connect(_draw_name.bind(paint))
	var code := Control.new(); code.name = "Code"; code.mouse_filter = Control.MOUSE_FILTER_IGNORE; title_rig.add_child(code); code.draw.connect(_draw_code.bind(code))   # (stencilled, not sprayed: small)
	var spray := TitleArt.material("spray")
	for k in ["easy", "hard", "login", "start"]:
		var b := Button.new(); b.focus_mode = Control.FOCUS_ALL; b.set_meta("key", k); b.set_meta("label", "로그인" if k == "login" else ("게임시작" if k == "start" else Store.MODE_NAME[k]))
		for st in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(st, StyleBoxEmpty.new())   # (its parts draw it)
		# its parts, each over the one before: its shadow, glow and ring; its steel; its placard or key and the lines under its
		# word; its word, sprayed on. They lift and sink as it does, the box itself (what is pressed) staying where it is
		var back := _plate_part(b, "Back"); back.draw.connect(_draw_plate_back.bind(b))
		var sk := ColorRect.new(); sk.name = "Skin"; sk.mouse_filter = Control.MOUSE_FILTER_IGNORE; sk.material = TitleArt.material("steel"); b.add_child(sk)
		var sm: ShaderMaterial = sk.material; sm.set_shader_parameter("col", _rgb(TitleArt.steel_of(k))); sm.set_shader_parameter("zinc", 1.0 if k == "login" else 0.0)
		sm.set_shader_parameter("seed", {"easy": 11.0, "hard": 23.0, "login": 12.0, "start": 31.0}[k])
		var face := _plate_part(b, "Face"); face.draw.connect(_draw_plate_face.bind(b))
		var word := _plate_part(b, "Word"); word.material = spray; word.draw.connect(_draw_plate_word.bind(b))
		b.set_meta("v", {"lit": 0.0, "press": 0.0, "ring": 0.0})   # (how lit, pressed and ringed it is shown: eased to what it is, _title_anim)
		b.pressed.connect(_title_press.bind(k)); b.gui_input.connect(_shut_press.bind(b))   # (shut, 로그인 shakes)
		if TITLE_HINT.has(k):
			b.gui_input.connect(_title_hover.bind(b)); b.mouse_exited.connect(_title_leave.bind(k))
			b.focus_entered.connect(_title_focus.bind(b)); b.focus_exited.connect(_title_unfocus.bind(k))
		root.add_child(b); title_btns[k] = b
	for k in ["easy", "start"]: (title_btns[k] as Button).set_meta("first", true)   # (one of them is there: title_keys)
	# (after the boxes, so drawn over them; never in the mouse's way)
	title_hint = PanelContainer.new(); title_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE; title_hint.visible = false
	title_hint.add_theme_stylebox_override("panel", StyleBoxEmpty.new()); title_hint.draw.connect(_draw_tag)   # (the tag under the words: TitleArt.tag)
	title_hint_lbl = lbl("", f_bold, 14, TitleArt.TAG_INK); title_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE; title_hint.add_child(title_hint_lbl)
	root.add_child(title_hint); root.visibility_changed.connect(_title_unhint)
func _plate_part(b: Button, n: String) -> Control:
	var c := Control.new(); c.name = n; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(c); return c
static func _rgb(c: Color) -> Vector3: return Vector3(c.r, c.g, c.b)

## the boxes there are: 게임시작 alone on the Android app and a tablet (이지모드 alone there, 1.70.0), else the modes and 로그인
func title_keys() -> Array:
	return ["start"] if Store.easy_only else ["easy", "hard", "login"]
## the 초기화면's sizes for the screen (1.75.0, the mockup's; a phone's three boxes 60 high, a finger's and more): [0] a mode's
## box's width, [1] its height, [2] the gap between the boxes, [3] a mode's word's size, [4] the line under it (a phone's
## browser's sticker; the words beside the mouse are a size up), [5] 로그인's width, [6] its height, [7] its word's size, [8]
## the line under it, [9] the name's container's width, [10] its height, [11] its letters' size, [12] its code shown, [13]
## 게임시작's width, [14] its height, [15] its word's size, [16] the room between the name's container and the boxes
func _title_geo() -> Array:
	match _mode():
		"pc": return [400.0, 86.0, 14.0, 34, 13, 300.0, 56.0, 24, 12, 520.0, 108.0, 54, true, 420.0, 92.0, 36, 24.0]
		"portrait":
			var w := minf(360.0, size.x - 40.0)
			return [w, 76.0, 14.0, 30, 12, minf(300.0, w), 60.0, 22, 12, minf(366.0, size.x - 40.0), 76.0, 43, false, minf(380.0, size.x - 40.0), 84.0, 34, 16.0]
	return [340.0, 60.0, 8.0, 24, 11, 300.0, 60.0, 20, 11, 300.0, 62.0, 35, false, 380.0, 84.0, 34, 8.0]
## the name's container as the 초기화면 would have it at its biggest: [width, height, letters, code]. The Android app's and a
## tablet's (게임시작 alone: room to spare) bigger, as the mockup's
func _name_geo(g: Array) -> Array:
	if Store.easy_only and _mode() != "pc": return [minf(366.0, size.x - 40.0), 76.0, 43, false]
	return [g[9], g[10], g[11], g[12]]
func _layout_title() -> void:
	if title_btns.is_empty(): return
	var g := _title_geo(); var keys := title_keys(); var ws: Array = []; var hs: Array = []
	for k in keys:
		ws.push_back(_login_w(g) if k == "login" else (g[13] if k == "start" else g[0])); hs.push_back(g[6] if k == "login" else (g[14] if k == "start" else g[1]))
	var tot: float = float(g[2]) * (keys.size() - 1)
	for h: float in hs: tot += h
	var top := roundf((size.y - tot) / 2.0); var y := top   # (in the very middle)
	for k in title_btns: (title_btns[k] as Button).visible = keys.has(k)
	for i in keys.size():
		var b: Button = title_btns[keys[i]]; b.position = Vector2(roundf((size.x - float(ws[i])) / 2.0), y); b.size = Vector2(ws[i], hs[i]); y += float(hs[i]) + float(g[2])
		var sm: ShaderMaterial = (b.get_node("Skin") as ColorRect).material; sm.set_shader_parameter("wh", b.size); sm.set_shader_parameter("rib", 10.0 if _mode() == "pc" else 8.0)
		_plate_show(b)
	# the name's container over them, as big as the room above allows: its rig and a little rope over it, the trolley's
	# underside a little below the screen's top (hook_min). None on a screen too low for it (under 34 high), the crane alone
	var ng := _name_geo(g); var hook_min := roundf(size.y * 0.046); var bottom := top - float(g[16])
	var lh := minf(float(ng[1]), bottom - TitleArt.rig_h(ng[1]) - 6.0 - hook_min); var shown := lh >= 34.0
	var r := Rect2()
	if shown:
		var lw := roundf(float(ng[0]) * lh / float(ng[1])); r = Rect2(roundf((size.x - lw) / 2.0), bottom - lh, lw, lh)
	var hook_y: float = maxf(hook_min, r.position.y - TitleArt.rig_h(lh) - roundf(size.y * 0.038)) if shown else hook_min
	var fs := mini(roundi(float(ng[2]) * lh / float(ng[1])), floori(r.size.x * 92.0 / _tw(f_title, GAME, 100))) if shown else 0   # (a long name since 1.108.0: at most nine tenths of its container)
	title_lay = {"rect": r, "fs": fs, "code": bool(ng[3]) and lh >= 90.0, "hook_y": hook_y, "shown": shown}
	title_rig.visible = shown; title_rig.position = r.position; title_rig.size = r.size
	for c in title_rig.get_children(): (c as Control).position = Vector2.ZERO; (c as Control).size = r.size
	var nm: ShaderMaterial = (title_rig.get_node("Skin") as ColorRect).material; nm.set_shader_parameter("wh", r.size); nm.set_shader_parameter("rib", maxf(8.0, roundf(lh / 11.0)))
	(title_air.material as ShaderMaterial).set_shader_parameter("wh", size)
	_rig_hook = Vector2.INF; _title_rig_step()
	for n in ["Paint", "Code"]: (title_rig.get_node(n) as Control).queue_redraw()
## where the trolley's underside is to be on the screen, for the camera to put it there (main.title_view): above the ropes
func title_hook_y() -> float: return float(title_lay.get("hook_y", roundf(size.y * 0.046)))
## 로그인's plate as wide as what is on it needs (its key, its word, who is signed in: the mockup's 300 on a computer, or a
## phone's), up to a mode's box's width; past that, the line under its word is cut with …
func _login_w(g: Array) -> float:
	var h: float = g[6]; var sub := title_sub("login"); var fs: int = g[7] if sub == "" else int(g[7]) - 3
	var need := 2.0 * maxf(4.0, roundf(h * 0.11)) + roundf(h * 0.46) + 14.0 + maxf(_tw(f_title, "로그인", fs), _tw(f_bold, sub, int(g[8])) if sub != "" else 0.0) + 24.0
	return clampf(ceilf(need), float(g[5]), float(g[0]))

## the 초기화면's time going by (_process, while it is shown): each box shown as it is (lit, pressed, ringed: eased there in
## about a tenth of a second), the container swaying from its ropes, the mist drifting
func _title_anim(dt: float) -> void:
	title_t += dt
	if not calm: title_mist_t += dt
	(title_air.material as ShaderMaterial).set_shader_parameter("t", title_mist_t)
	var e := 1.0 - exp(-18.0 * dt)
	for k in title_keys():
		var b: Button = title_btns[k]; var v: Dictionary = b.get_meta("v"); var to := plate_state(b); var moved := false
		for n: String in to:
			var nv := lerpf(float(v[n]), float(to[n]), e)
			if absf(nv - float(to[n])) < 0.004: nv = float(to[n])
			if nv != float(v[n]): v[n] = nv; moved = true
		if moved: _plate_show(b)
	_title_rig_step()
## what a box is as things stand: lit (the mouse over it, chosen with a key, pressed; on a phone the first box until a key is
## pressed, the one to press), pressed (held down), ringed (chosen with a key or a pad: a finger's screen shows no focus)
func plate_state(b: Button) -> Dictionary:
	if b.disabled: return {"lit": 0.0, "press": 0.0, "ring": 0.0}
	var dm := b.get_draw_mode(); var down := dm == BaseButton.DRAW_PRESSED or dm == BaseButton.DRAW_HOVER_PRESSED
	var hover := not is_touch and (dm == BaseButton.DRAW_HOVER or dm == BaseButton.DRAW_HOVER_PRESSED)
	var keyed := b.has_focus() and (not is_touch or key_mode); var hero := is_touch and not key_mode and b.has_meta("first")
	return {"lit": 1.0 if (hover or keyed or down or hero) else 0.0, "press": 1.0 if down else 0.0, "ring": 1.0 if keyed else 0.0}
## a box shown as its state is (v): its parts lifted or sunk (not with 움직임 줄이기), its steel's light (the mockup's filters:
## a mode's box 0.8 bright, lit 1.03 and more saturated, pressed 0.8 again; shut, grey and dark)
func _plate_show(b: Button) -> void:
	var v: Dictionary = b.get_meta("v"); var zinc := str(b.get_meta("key")) == "login"; var lit: float = v.lit; var pr: float = v.press
	var dy: float = 0.0 if calm else roundf(lerpf(-2.0 * lit, 2.0, pr) * 4.0) / 4.0
	for c in b.get_children(): (c as Control).position = Vector2(0, dy); (c as Control).size = b.size
	var m: ShaderMaterial = (b.get_node("Skin") as ColorRect).material
	var bright: float = lerpf(lerpf(1.0, 1.08, lit), 0.85, pr) if zinc else lerpf(lerpf(0.8, 1.03, lit), 0.8, pr)
	m.set_shader_parameter("bright", 0.62 if b.disabled else bright); m.set_shader_parameter("grey", 0.9 if b.disabled else 0.0)
	m.set_shader_parameter("sat", 1.0 if zinc else lerpf(lerpf(1.0, 1.12, lit), 1.05, pr)); m.set_shader_parameter("lit", 0.0 if zinc else lit)
	for n in ["Back", "Face", "Word"]: (b.get_node(n) as Control).queue_redraw()
## the container on its ropes: its pivot where the trolley's underside is (main tells where: title_hook; not told, right over
## it), swaying a degree and a bit about -0.7 (held at -0.7 with 움직임 줄이기), there as the camera comes to the crane
func _title_rig_step() -> void:
	if title_rig == null or not title_rig.visible or not title_lay.has("rect"): return
	var r: Rect2 = title_lay.rect
	var hook: Vector2 = title_hook - r.position if is_finite(title_hook.x) and is_finite(title_hook.y) else Vector2(r.size.x / 2.0, float(title_lay.hook_y) - r.position.y)
	if not is_finite(_rig_hook.x) or hook.distance_to(_rig_hook) > 0.25: _rig_hook = hook; title_rig.queue_redraw()
	title_rig.pivot_offset = hook
	title_rig.rotation = deg_to_rad(-0.7 if calm else -0.7 + 0.55 * sin(title_t * TAU / 6.2) + 0.12 * sin(title_t * TAU / 2.3 + 1.1))
	title_rig.modulate.a = smoothstep(0.6, 1.0, title_settle)

## a box's shadow on the yard behind it (7 below and 14 soft; lit 11 and 20; pressed 3 and 6), its dark edge, and chosen with
## a key, its amber glow and ring (the ring 2 wide, a dark band 2 wide outside it)
func _draw_plate_back(b: Button) -> void:
	var c: Control = b.get_node("Back"); var v: Dictionary = b.get_meta("v"); var r := Rect2(Vector2.ZERO, b.size)
	var lit: float = v.lit; var pr: float = v.press; var ring: float = v.ring; var zinc := str(b.get_meta("key")) == "login"
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, 0)
	sb.shadow_color = Color(0, 0, 0, lerpf(lerpf(0.55, 0.6, lit), 0.6, pr)); sb.shadow_size = roundi(lerpf(lerpf(10.0, 14.0, lit), 4.0, pr)); sb.shadow_offset = Vector2(0, lerpf(lerpf(7.0, 11.0, lit), 3.0, pr))
	c.draw_style_box(sb, r)
	if ring > 0.0:
		var gl := StyleBoxFlat.new(); gl.bg_color = Color(0, 0, 0, 0); gl.set_expand_margin_all(lerpf(3.0, 2.0, pr))
		gl.shadow_color = Color(SODIUM, lerpf(0.42, 0.32, pr) * ring); gl.shadow_size = roundi(lerpf(18.0, 13.0, pr)); c.draw_style_box(gl, r)
	var edge := StyleBoxFlat.new(); edge.bg_color = Color(0, 0, 0, lerpf(0.6, 0.5, lit)); edge.set_expand_margin_all(1); edge.set_corner_radius_all(4 if zinc else 0); c.draw_style_box(edge, r)
	if ring > 0.0:   # (filled, under the steel: what shows of them is the band and the ring, round 로그인's corners too)
		var band := StyleBoxFlat.new(); band.bg_color = Color(NIGHT, 0.85 * ring); band.set_expand_margin_all(4); band.set_corner_radius_all(7 if zinc else 0); c.draw_style_box(band, r)
		var rg := StyleBoxFlat.new(); rg.bg_color = Color(SODIUM, ring); rg.set_expand_margin_all(2); rg.set_corner_radius_all(5 if zinc else 0); c.draw_style_box(rg, r)
## a box's placard (a mode's) or key (로그인's), and the lines under its word: on a phone's browser a mode's sticker, who it
## is for; 로그인's, who is signed in. 로그인's word too (stamped on its plate, not sprayed)
func _draw_plate_face(b: Button) -> void:
	var c: Control = b.get_node("Face"); var L := plate_lay(b); var k := str(b.get_meta("key")); var v: Dictionary = b.get_meta("v")
	if k == "login":
		var a := 0.5 if b.disabled else 1.0
		TitleArt.key_icon(c, L.icon_c, L.icon, Color(INK, a))
		c.draw_string(f_title, L.word_at + Vector2(0, 1), L.word, HORIZONTAL_ALIGNMENT_LEFT, -1, L.fs, Color(0, 0, 0, 0.75 * a))
		c.draw_string(f_title, L.word_at + Vector2(0, -1), L.word, HORIZONTAL_ALIGNMENT_LEFT, -1, L.fs, Color(1, 1, 1, 0.1 * a))
		c.draw_string(f_title, L.word_at, L.word, HORIZONTAL_ALIGNMENT_LEFT, -1, L.fs, Color(INK, a))
		if L.sub != "":
			var col: Color = Color("9aa3b2") if b.disabled else (ALARM if Cloud.asking() else TitleArt.WHO)
			c.draw_string(f_bold, L.sub_at + Vector2(0, 1), L.sub, HORIZONTAL_ALIGNMENT_LEFT, -1, L.ss, Color(0, 0, 0, 0.6)); c.draw_string(f_bold, L.sub_at, L.sub, HORIZONTAL_ALIGNMENT_LEFT, -1, L.ss, col)
		return
	TitleArt.placard(c, L.placard_c, L.placard, k, lerpf(0.9, 1.0, float(v.lit)))
	if L.sub != "":
		var sr: Rect2 = L.sticker
		c.draw_rect(Rect2(sr.position + Vector2(0, 1), sr.size), Color(0, 0, 0, 0.35)); c.draw_rect(sr, TitleArt.STICKER)
		c.draw_string(f_bold, L.sub_at, L.sub, HORIZONTAL_ALIGNMENT_LEFT, -1, L.ss, TitleArt.STICKER_INK)
## a mode's word, sprayed on its steel (TitleArt.SPRAY_GLSL wears it), with its shadow
func _draw_plate_word(b: Button) -> void:
	if str(b.get_meta("key")) == "login": return
	var c: Control = b.get_node("Word"); var L := plate_lay(b)
	c.draw_string(f_title, L.word_at + Vector2(0, 2), L.word, HORIZONTAL_ALIGNMENT_LEFT, -1, L.fs, Color(0, 0, 0, 0.45))
	c.draw_string(f_title, L.word_at, L.word, HORIZONTAL_ALIGNMENT_LEFT, -1, L.fs, INK)
## where a box's things go, in a row in its middle (the mockup's): a mode's placard (0.7 of its height), 14 points, its word and
## under it its sticker; 로그인's key (0.46 of its height), its word and under it who is signed in (cut with … to the plate)
func plate_lay(b: Button) -> Dictionary:
	var g := _title_geo(); var k := str(b.get_meta("key")); var w := b.size.x; var h := b.size.y; var gap := 14.0
	var L := {"word": str(b.get_meta("label")), "sub": title_sub(k)}
	if k == "login":
		var inset := maxf(4.0, roundf(h * 0.11)); var icon := roundf(h * 0.46); var fs: int = g[7] if L.sub == "" else int(g[7]) - 3; var ss: int = g[8]
		var sub: String = _cut(L.sub, f_bold, ss, w - 2.0 * inset - icon - gap - 12.0) if L.sub != "" else ""
		var col_w := maxf(_tw(f_title, L.word, fs), _tw(f_bold, sub, ss) if sub != "" else 0.0); var x0 := roundf((w - (icon + gap + col_w)) / 2.0)
		var col_h: float = float(fs) + (3.0 + ceilf(f_bold.get_height(ss)) if sub != "" else 0.0); var y0 := roundf((h - col_h) / 2.0)
		L.merge({"icon": icon, "icon_c": Vector2(x0 + icon / 2.0, h / 2.0), "fs": fs, "ss": ss, "sub": sub, "word_at": Vector2(x0 + icon + gap, _base(f_title, fs, y0, fs)),
			"sub_at": Vector2(x0 + icon + gap, _base(f_bold, ss, y0 + fs + 3.0, ceilf(f_bold.get_height(ss))))}, true)
		return L
	var fs: int = g[15] if k == "start" else g[3]; var ss: int = g[4]; var ps := roundf(h * 0.7); var post := maxf(4.0, roundf(h * 0.075))
	var sub: String = L.sub; var sw := 0.0; var sh := 0.0
	if sub != "":
		sub = _cut(sub, f_bold, ss, w - 2.0 * post - 8.0 - ps - gap - 12.0); sw = _tw(f_bold, sub, ss) + 12.0; sh = roundf(ss * 1.25) + 3.0
	var col_w := maxf(_tw(f_title, L.word, fs), sw); var x0 := roundf((w - (ps + gap + col_w)) / 2.0)
	var col_h: float = float(fs) + (3.0 + sh if sub != "" else 0.0); var y0 := roundf((h - col_h) / 2.0); var wx := x0 + ps + gap
	L.merge({"placard": ps, "placard_c": Vector2(x0 + ps / 2.0, h / 2.0), "fs": fs, "ss": ss, "sub": sub, "word_at": Vector2(wx, _base(f_title, fs, y0, fs)),
		"sticker": Rect2(wx, y0 + fs + 3.0, sw, sh), "sub_at": Vector2(wx + 6.0, _base(f_bold, ss, y0 + fs + 3.0, sh))}, true)
	return L

## the crane's rig over the name's container and the container's shadow on the night (TitleArt.rig); the ropes to the trolley
func _draw_rig() -> void:
	var r: Rect2 = title_lay.get("rect", Rect2()); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, 0)
	sb.shadow_color = Color(0, 0, 0, 0.4); sb.shadow_size = 16; sb.shadow_offset = Vector2(0, 14); title_rig.draw_style_box(sb, Rect2(Vector2.ZERO, r.size))
	TitleArt.rig(title_rig, r.size.x, r.size.y, _rig_hook)
## the game's name in a line, from its foot's left end: 07 in the amber
func _draw_game(c: Control, at: Vector2, fs: int, ink := INK, amber := SODIUM) -> void:
	var a := GAME.trim_suffix(GAME_C)
	c.draw_string(f_title, at, a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink); c.draw_string(f_title, at + Vector2(_tw(f_title, a, fs), 0), GAME_C, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, amber)
## ...and as a mark of two lines as wide as each other (1.108.0): 국방온라인 over 야르07. Its left end, the upper line's size and foot, the lower's: on
## a computer's rail, and in a phone's top line (there from the line's middle: 44 high, 7 clear over it and 6 under)
const MARK_RAIL := [20.0, 46, 54.0, 67, 117.0]
const MARK_STRIP := [0.0, 15, -4.0, 22, 16.0]
func _draw_mark(c: Control, at: Array, down := 0.0) -> void:
	var x: float = at[0]; var fs_a: int = at[1]; var y_a: float = down + at[2]; var fs_b: int = at[3]; var y_b: float = down + at[4]
	c.draw_string(f_title, Vector2(x, y_a), GAME_A, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_a, INK); c.draw_string(f_title, Vector2(x, y_b), GAME_B, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_b, INK)
	c.draw_string(f_title, Vector2(x + _tw(f_title, GAME_B, fs_b), y_b), GAME_C, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_b, SODIUM)
func _mark_w(at: Array) -> float: return ceilf(maxf(_tw(f_title, GAME_A, at[1]), _tw(f_title, GAME_B + GAME_C, at[3])))
## the game's name sprayed on its container, 07 in the amber (the mockup's), and on a computer's screen its
## owner's code and type in the top right, as every container in the yard has
func name_at(r: Vector2, fs: int) -> Vector2: return Vector2(roundf((r.x - _tw(f_title, GAME, fs)) / 2.0), roundf(r.y / 2.0 + fs * 0.375))   # (its letters, 0.75 of their size high, in the very middle)
func _draw_name(c: Control) -> void:
	if not title_lay.get("shown", false): return
	var fs: int = title_lay.fs; var at := name_at((title_lay.rect as Rect2).size, fs)
	_draw_game(c, at + Vector2(0, 2), fs, Color(0, 0, 0, 0.28), Color(0, 0, 0, 0.28)); _draw_game(c, at, fs, Color(INK, 0.92))
## (each line of it: its words, their size, where they stand on a container this large)
func code_at(r: Vector2) -> Array:
	var cs := maxi(11, roundi(r.y * 0.105)); var cs2 := maxi(11, cs - 2); var right := r.x - roundf(r.y * 0.16); var b1 := roundf(r.y * 0.13) + f_mono.get_ascent(cs)
	return [["YRDU 070007 0", cs, Vector2(right - _tw(f_mono, "YRDU 070007 0", cs), b1)], ["45G1", cs2, Vector2(right - _tw(f_mono, "45G1", cs2), b1 + roundf(cs * 1.15))]]
func _draw_code(c: Control) -> void:
	if not title_lay.get("shown", false) or not title_lay.code: return
	for l: Array in code_at((title_lay.rect as Rect2).size): c.draw_string(f_mono, l[2], l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, l[1], Color(0.941, 0.925, 0.886, 0.78))
## who a mode is for, on its cargo tag; by the mouse, its twine to the pointer
func _draw_tag() -> void:
	TitleArt.tag(title_hint, title_hint.size, title_mouse - title_hint.position if title_hint_by == "mouse" else Vector2.INF)
## the line under a box's word: on a phone's browser a mode's, who it is for (1.70.0: no mouse to hold over it there); 로그인's,
## who is signed in (or that there is no account here, or that the server signed this device out). Else none
func title_sub(k: String) -> String:
	if TITLE_HINT.has(k): return TITLE_HINT[k] if hint_in_box() else ""
	if k != "login": return ""
	if not Cloud.enabled(): return "이 곳에서는 계정을 쓸 수 없습니다 · 비로그인으로 하세요"
	if Cloud.signed_in():
		if Cloud.asking(): return Cloud.id + " · 진행 상황을 골라야 합니다"
		return Cloud.id + " · 바로 전에 하던 " + Store.MODE_NAME[Store.wanted()] + "로"
	return "다시 로그인해 주세요" if Cloud.lost else ""
## the modes' words in their boxes: a phone's browser (a touch screen, not a tablet's: the app and tablets have 게임시작 alone)
func hint_in_box() -> bool: return is_touch and not Store.easy_only
## the boxes as things stand (who is signed in; 로그인 shut where there is no account; which boxes there are)
func refresh_title() -> void:
	if title_btns.is_empty(): return
	(title_btns.login as Button).disabled = not Cloud.enabled()
	_layout_title()
	for b in title_btns.values(): _plate_show(b)

## the mouse moving over a mode's box: who the mode is for, just below and right of the pointer (on its other side where the
## screen ends), once it has been there TITLE_WAIT (title_tick), then following it. A real mouse's only: a finger's touches,
## which Godot passes on as a mouse's too, show nothing (on a phone there is no pointer to stay over a box: the words are in it)
func _title_hover(e: InputEvent, b: Button) -> void:
	if not (e is InputEventMouseMotion) or e.device == InputEvent.DEVICE_ID_EMULATION or hint_in_box(): return
	var k := str(b.get_meta("key")); title_mouse = b.position + (e as InputEventMouseMotion).position
	if title_hint.visible and title_hint_by == "mouse" and title_hint_key == k:
		title_hint.position = hint_at(title_mouse, title_hint.size); title_hint.queue_redraw(); return   # (its twine to the pointer)
	if title_wait_key != k:
		if title_hint.visible: _title_unhint()   # (a keyboard's words: the mouse has taken over)
		title_wait_key = k; title_wait = TITLE_WAIT
## the time going by on the 초기화면 (_process): the mouse's wait over a box, and at its end the words
func title_tick(dt: float) -> void:
	if title_wait_key == "": return
	title_wait -= dt
	if title_wait > 0.0: return
	var k := title_wait_key; title_wait_key = ""
	_title_show(k, "mouse"); title_hint.position = hint_at(title_mouse, title_hint.size); title_hint.queue_redraw()
func _process(dt: float) -> void:
	if title_wait_key != "": title_tick(dt)
	if cur == "title": _title_anim(dt)
	notice_tick(dt); count_tick(dt); _cont_anim(dt); _revive_tick(dt); coins_tick(dt)
## a mode's box given the focus: by a key (title_keyed), who it is for beside the box at once; not the focus the screen gives its
## first box as it opens, nor a press's
func _title_focus(b: Button) -> void:
	if not title_keyed or hint_in_box() or not b.is_visible_in_tree(): return
	var k := str(b.get_meta("key")); title_wait_key = ""
	_title_show(k, "key"); title_hint.position = hint_by(Rect2(b.position, b.size), title_hint.size); title_hint.queue_redraw()
## the mouse off a mode's box: the words the mouse brought there go, and the wait for them (not the keyboard's, nor another box's:
## the mouse may come straight onto the next box before it is off this one)
func _title_leave(k: String) -> void:
	if title_wait_key == k: title_wait_key = ""
	if title_hint_key == k and title_hint_by == "mouse": _title_unhint()
func _title_unfocus(k: String) -> void:
	if title_hint_by == "key" and title_hint_key == k: _title_unhint()
## who a mode is for shown (by the mouse or a key), on its tag: the words a size over the line under a box's word, the tag
## 2.35 times as high as they are, its eyelet's end on their left (the mockup's)
func _title_show(k: String, by: String) -> void:
	title_hint.visible = true; title_hint_by = by
	if title_hint_key != k:
		title_hint_key = k; title_hint_lbl.text = TITLE_HINT[k]
		var fs := int(_title_geo()[4]) + 1; var th := roundf(fs * 2.35); var lh := ceilf(f_bold.get_height(fs)); var sb: StyleBox = title_hint.get_theme_stylebox("panel")
		sb.content_margin_left = roundf(th * 0.78); sb.content_margin_right = 16.0
		sb.content_margin_top = floorf((th - lh) / 2.0); sb.content_margin_bottom = th - lh - floorf((th - lh) / 2.0)
		title_hint_lbl.add_theme_font_size_override("font_size", fs); title_hint.reset_size()
	title_hint.queue_redraw()
## a box pressed, the 초기화면 left, or the mouse come onto a box where the keyboard's words are: the words go (and the mouse's wait)
func _title_unhint() -> void:
	title_hint_key = ""; title_hint_by = ""; title_wait_key = ""
	if title_hint != null: title_hint.visible = false
## where words of size s go for the pointer at p on the 초기화면: below and right of it, clear of the arrow; on its left or above
## it where they would run off the screen, and never past its edges
func hint_at(p: Vector2, s: Vector2) -> Vector2:
	var area: Vector2 = (screens.title as Control).size
	var x := p.x + 16.0; var y := p.y + 22.0
	if x + s.x > area.x - 8.0: x = p.x - 10.0 - s.x
	if y + s.y > area.y - 8.0: y = p.y - 10.0 - s.y
	return Vector2(clampf(x, 8.0, maxf(8.0, area.x - 8.0 - s.x)), clampf(y, 8.0, maxf(8.0, area.y - 8.0 - s.y))).round()
## where words of size s go for the box r chosen with the keyboard: beside it on its right, level with its middle; on its left where
## there is no room, under it where there is none either; never past the screen's edges
func hint_by(r: Rect2, s: Vector2) -> Vector2:
	var area: Vector2 = (screens.title as Control).size
	var x := r.end.x + 12.0; var y := r.position.y + (r.size.y - s.y) / 2.0
	if x + s.x > area.x - 8.0: x = r.position.x - 12.0 - s.x
	if x < 8.0: x = r.position.x + (r.size.x - s.x) / 2.0; y = r.end.y + 6.0
	return Vector2(clampf(x, 8.0, maxf(8.0, area.x - 8.0 - s.x)), clampf(y, 8.0, maxf(8.0, area.y - 8.0 - s.y))).round()

func _title_press(k: String) -> void:
	_title_unhint()
	if k == "login": _title_login(); return
	Store.set_mode("easy" if k == "start" else k); title_login = false; on_settings.call(); do_menu.call()   # (as whoever is signed in, or as a guest)
## 로그인: signed in already, on into the 메인메뉴 of the mode played last; else the account's screen first (and back here from it
## if it is closed). A choice of progress waiting is made there first
func _title_login() -> void:
	if not Cloud.enabled() or in_stage: return
	if Cloud.signed_in() and not Cloud.asking(): _title_in(); return
	open_account(); title_login = cur == "account"
## signed in from the 초기화면 (the progress settled): into the 메인메뉴 of the mode played last, the account's if it was chosen
## later (its progress brought to the top: Store.align)
func _title_in() -> void:
	title_login = false
	if Store.align(): Store.persist()
	on_settings.call(); do_menu.call()   # (the top line says who, and the mode: mode_chip)

# ================= the main menu: the harbour control console =================
# 1.66.0, the owner's pick from the UI comparison (its second design): the one colour kept for what to press (출동) and the stage
# picked, the open tracks and rings in the console's ink; the board's grid worked out from its room and the stages' names (six
# columns, or three at a time on two pages where a name would not fit two lines in one); the line over the board on a plate, with
# the pages' arrows; the screen this is marked on the rail and the workshop shut with a padlock; 출동 with the boss's bounty;
# everything a finger presses 44 points or more; a phone app's menu inside its camera hole; a press on what cannot be done yet shakes
const TOP := 44.0   # the top line's height (34 until 1.66.0: its links now a finger's size)
var view: Control   # the board's tracks and stages, apart from its head and legend, so that a page slides alone
var pg_prev: Button; var pg_next: Button   # the board's pages
var page := 0   # the board's page shown (a narrow board's three columns at a time)
var geo := {}   # the board's grid as last laid out (_geom)
var safe := [0.0, 0.0, 0.0, 0.0]   # the phone app's safe area round a camera hole (main's safe_in): left, top, right, bottom
var d_gain := 0   # the bounty 출동 shows (0: none)
var swiped := false; var _swipe_x0 = null   # a finger drawn sideways over the board: its page turns, and no stage is picked
var detail_h := 0.0   # the details' panel's height as laid out: a phone's as tall as the screen allows (0: a computer's, as tall as what is in it)
var note_full := ""; var spec_full := ""   # the details' note and list of gear before _fit_detail shortens them

func _build_menu() -> void:
	var root := Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root); screens["menu"] = root
	var sb := _box(Color(NIGHT, 0.92), LINE, 0, 0); sb.content_margin_left = 12; sb.content_margin_right = 2   # (the links touched over the line's whole height: 1.65.0)
	strip = PanelContainer.new(); strip.add_theme_stylebox_override("panel", sb); root.add_child(strip)
	var sh := hbox(14); strip.add_child(sh)
	strip_brand = Control.new(); strip_brand.custom_minimum_size = Vector2(_mark_w(MARK_STRIP) + 2.0, 0); strip_brand.mouse_filter = Control.MOUSE_FILTER_IGNORE; strip_brand.draw.connect(_draw_strip_brand); sh.add_child(strip_brand)
	mode_chip = _mode_btn(); sh.add_child(mode_chip)
	strip_l = lbl("● 7번 야드 관제", f_mono, 12, STEEL); strip_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; strip_l.clip_text = true; strip_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; strip_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; sh.add_child(strip_l)
	strip_r = lbl("", f_mono, 12, INK); strip_r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; sh.add_child(strip_r)
	strip_links.clear()
	for k: Array in menu_links(OS.has_feature("web")):   # (the links, at the line's right end)
		var lb := _link_btn(str(k[0]) + " ↗", str(k[2])); lb.set_meta("long", str(k[0]) + " ↗"); lb.set_meta("short", str(k[1]) + " ↗"); sh.add_child(lb); strip_links.push_back(lb)
	rail = PanelContainer.new(); rail.add_theme_stylebox_override("panel", _box(Color(0.04, 0.055, 0.1, 0.9), LINE, 0, 0)); root.add_child(rail)
	var rv := vbox(0); rail.add_child(rv)
	brand = Control.new(); brand.custom_minimum_size = Vector2(0, 150); rv.add_child(brand); brand.draw.connect(_draw_brand)
	var items := [["작전", func() -> void: show_screen("menu")], ["상점", func() -> void: shop_ctx = sel; open_sub("shop")], ["무기 편성", func() -> void: open_sub("loadout")],
		["총기 커스텀", func() -> void: open_sub("custom")], ["도감", func() -> void: open_sub("codex")], ["설정 · 저장", func() -> void: open_sub("settings")], ["연금술 공방", func() -> void: open_sub("workshop")],
		["코인 상점", open_coins], ["주인공", func() -> void: open_sub("hero")]]   # (1.86.0: the eighth, 1.95.0: the ninth, last so that the rows before keep their places)
	if Coop.offered(): items.push_back(["협동", func() -> void: coop.open()])   # (the tenth, 1.112.0; not on the web nor the phone)
	# (its rows a finger's size, 44 points and up: on a low screen they scroll, 1.66.0)
	var rs := ScrollContainer.new(); rs.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; rs.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	rs.size_flags_vertical = Control.SIZE_EXPAND_FILL; rs.scroll_deadzone = int(TOUCH_SLOP); rv.add_child(rs); rail.set_meta("scroll", rs)
	var rg := GridContainer.new(); rg.columns = 1; rg.add_theme_constant_override("h_separation", 0); rg.add_theme_constant_override("v_separation", 0); rg.size_flags_horizontal = Control.SIZE_EXPAND_FILL; rs.add_child(rg); rail.set_meta("grid", rg)
	for i in items.size():
		var b := btn("", "rail", items[i][1]); b.set_meta("label", items[i][0]); b.set_meta("num", "%02d" % (i + 1)); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; rg.add_child(b); rail_btns.push_back(b)
		b.draw.connect(_draw_rail.bind(b))
	(rail_btns[0] as Button).add_theme_stylebox_override("normal", _rail_box(Color(INK, 0.1)))   # (작전, the screen this is: lit, with a bar beside it)
	(rail_btns[6] as Button).gui_input.connect(_shut_press.bind(rail_btns[6]))   # (the workshop, shut until 6-A: a press shakes it)
	var bug := lbl("버그 제보\nccoo112@naver.com", f_mono, 11, STEEL); var bm := MarginContainer.new(); bm.add_theme_constant_override("margin_left", 16); bm.add_theme_constant_override("margin_bottom", 12); bm.add_theme_constant_override("margin_top", 8); bm.add_child(bug); rv.add_child(bm); rail.set_meta("bug", bm)
	board = Control.new(); root.add_child(board); board.draw.connect(_draw_board)
	view = Control.new(); view.clip_contents = true; view.mouse_filter = Control.MOUSE_FILTER_IGNORE; board.add_child(view); view.draw.connect(_draw_view)
	for s in Store.STAGE_ORDER:
		var b := Button.new(); b.flat = true; b.focus_mode = Control.FOCUS_ALL
		var fs := StyleBoxFlat.new(); fs.draw_center = false; fs.border_color = SODIUM; fs.set_border_width_all(2); b.add_theme_stylebox_override("focus", fs)
		for st in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		b.gui_input.connect(func(ev: InputEvent) -> void: _stage_down(s, ev))
		b.button_down.connect(view.queue_redraw); b.button_up.connect(view.queue_redraw)   # (its label box lit while pressed)
		b.pressed.connect(func() -> void: _stage_press(s)); view.add_child(b); stage_btns[s] = b
	pg_prev = _pager(-1); pg_next = _pager(1)
	detail = PanelContainer.new(); detail.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.9), LINE, 1, 14)); root.add_child(detail)
	detail.draw.connect(func() -> void: _brackets(detail, Rect2(Vector2.ZERO, detail.size)))
	var dv := vbox(8); detail.add_child(dv)
	d_code = lbl("", f_mono, 12, STEEL); dv.add_child(d_code)   # (the console's steel: the amber is 출동's alone, 1.66.0)
	d_name = lbl("", f_title, 34, INK); dv.add_child(d_name); korea_ui.menu_row(d_name)   # (stage 8's roster beside its name, 1.117.0)
	d_note = lbl("", f_body, 13, INK, true); dv.add_child(d_note)
	var grid := GridContainer.new(); grid.columns = 2; grid.add_theme_constant_override("h_separation", 8); grid.add_theme_constant_override("v_separation", 8); dv.add_child(grid); detail.set_meta("grid", grid)
	d_rec = _rec_cell(); grid.add_child(d_rec)   # (the best record, and the way to the stage's records: 1.93.0)
	var c2 := PanelContainer.new(); c2.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.6), LINE, 1, 8)); c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; grid.add_child(c2)
	var c2v := vbox(2); c2.add_child(c2v); c2v.add_child(lbl("권장 스펙", f_mono, 11, STEEL)); d_spec = lbl("", f_bold, 18, VITAL); c2v.add_child(d_spec)
	d_spec_list = lbl("", f_body, 12, STEEL, true); dv.add_child(d_spec_list)
	d_go = btn("출동", "primary", func() -> void: _to_brief()); d_go.set_meta("first", true); dv.add_child(d_go)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]: (d_go.get_theme_stylebox(st) as StyleBoxFlat).content_margin_top = 4; (d_go.get_theme_stylebox(st) as StyleBoxFlat).content_margin_bottom = 4   # (44 high on a phone, as the UI kit's)
	d_go.draw.connect(_draw_go); d_go.gui_input.connect(_shut_press.bind(d_go))   # (the boss's bounty on it; shut, a press shakes it)
	var row := hbox(); dv.add_child(row); detail.set_meta("row", row)
	var b1 := btn("상점", "ghost", func() -> void: shop_ctx = sel; open_sub("shop")); b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(b1); detail.set_meta("shop", b1)   # (not for the toy room: refresh_menu)
	var b2 := btn("무기 편성", "ghost", func() -> void: open_sub("loadout")); b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(b2)
	d_msg = lbl("", f_body, 12, SODIUM, true); dv.add_child(d_msg)

func _mode() -> String: return mode_of(size, zoom)
## the menu's layout for a screen's size: upright, a phone's (a low screen, or a tablet's touch screen enlarged as a phone's,
## 1.65.0: 915 points wide and up to 690 tall is too narrow for the computer's), or the computer's
static func mode_of(s: Vector2, k := 1.0) -> String:
	return "portrait" if s.y > s.x * 1.1 else ("phone" if s.y < 520 or k > 1.0 else "pc")

func _draw_brand() -> void:
	var m := _mode()
	if m == "pc":
		_draw_mark(brand, MARK_RAIL)
		brand.draw_string(f_mono, Vector2(20, 140), "단독 작전 · 작업 지시서", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL)
	else:
		_draw_game(brand, Vector2(14 + float(safe[0]), 32), 26)

## the mode played, at the top line's left (1.68.0): pressed, back to the 초기화면 to choose again. A finger's size (44), its word in
## a frame the line's own height less a margin, the console's ink
var mode_chip: Button
func _mode_btn() -> Button:
	var b := Button.new(); b.flat = true; b.focus_mode = Control.FOCUS_ALL; b.custom_minimum_size = Vector2(44, 44)
	b.add_theme_font_override("font", f_bold); b.add_theme_font_size_override("font_size", 13)
	for c in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(c, INK)
	var fs := StyleBoxFlat.new(); fs.draw_center = false; fs.border_color = SODIUM; fs.set_border_width_all(1); fs.content_margin_left = 14; fs.content_margin_right = 14
	b.add_theme_stylebox_override("focus", fs)
	for st in ["normal", "hover", "pressed"]:
		var e := StyleBoxFlat.new(); e.bg_color = Color(INK, 0.1 if st == "pressed" else (0.06 if st == "hover" else 0.0)); e.content_margin_left = 14; e.content_margin_right = 14; b.add_theme_stylebox_override(st, e)
	b.draw.connect(func() -> void:   # (its frame: a chip, so that it reads as something to press)
		var h := minf(28.0, b.size.y - 12.0); b.draw_rect(Rect2(Vector2(3.0, (b.size.y - h) / 2.0), Vector2(b.size.x - 6.0, h)), Color(STEEL, 0.6), false, 1.0))
	b.pressed.connect(func() -> void: if do_title.is_valid(): do_title.call())
	return b
func _mode_chip_text(long: bool) -> String:
	return Store.MODE_NAME[Store.mode()] + (" · 바꾸기" if long and not Store.easy_only else "")   # (the Android app and a tablet: 이지모드 alone, nothing to change)

func _draw_strip_brand() -> void:
	_draw_mark(strip_brand, MARK_STRIP, roundf(strip_brand.size.y / 2.0))

func _layout_menu() -> void:
	if strip == null: return
	var m := _mode(); var W := size.x; var H := size.y; var sl := float(safe[0]); var st := float(safe[1]); var sr := float(safe[2]); var sbt := float(safe[3]); var top := TOP + st
	var ssb := strip.get_theme_stylebox("panel") as StyleBoxFlat; ssb.content_margin_left = 12.0 + sl; ssb.content_margin_right = 2.0 + sr; ssb.content_margin_top = st
	strip.position = Vector2.ZERO; strip.size = Vector2(W, top)
	for lb: Button in strip_links: lb.text = str(lb.get_meta("long" if m == "pc" else "short"))   # (shorter on a phone)
	mode_chip.text = _mode_chip_text(m == "pc"); strip_r.text = _strip_text(); strip.get_child(0).add_theme_constant_override("separation", 8 if m == "portrait" else 14)
	var small := m != "pc"
	brand.custom_minimum_size.y = 150.0 if m == "pc" else (44.0 if m == "portrait" else 0.0); brand.visible = m != "phone"; strip_brand.visible = m == "phone"   # (a phone: the name in the top line, 1.65.0)
	# the rail's rows: 46 on a computer's, 44 to 48 on a phone's (they scroll where seven do not fit, 1.66.0)
	var row_h := 46.0 if m == "pc" else (44.0 if m == "portrait" else clampf(floorf((H - top - sbt) / rail_btns.size()), 44.0, 48.0))
	for b: Button in rail_btns:
		var shut := str(b.get_meta("why", "")) != ""   # (the workshop before 6-A: drawn by _draw_rail, with its padlock)
		b.text = "" if shut else (("%s   %s" % [b.get_meta("num"), b.get_meta("label")]) if m == "pc" else str(b.get_meta("label")))
		b.custom_minimum_size = Vector2(_rail_w(b, m == "pc") if shut else 0.0, row_h)
		b.add_theme_font_size_override("font_size", 15 if m == "pc" else 13)
	var rsb := rail.get_theme_stylebox("panel") as StyleBoxFlat; rsb.content_margin_left = sl if m != "portrait" else 0.0; rsb.content_margin_bottom = sbt if m != "portrait" else 0.0
	(rail.get_meta("bug") as Control).visible = m == "pc"
	(rail.get_meta("grid") as GridContainer).columns = 3 if m == "portrait" else 1
	if m == "portrait":
		# everything stacked: the brand and the menu on top, the map, then the picked stage
		var rh := 44.0 + 44.0 * ceili(rail_btns.size() / 3.0) + 4; rail.position = Vector2(0, top); rail.size = Vector2(W, rh)
		var bh := minf(H * 0.36, 320.0); board.position = Vector2(sl, top + rh); board.size = Vector2(W - sl - sr, bh)
		var dy := top + rh + bh + 4.0; detail_h = maxf(120.0, H - dy - 8.0 - sbt); detail.position = Vector2(8 + sl, dy); detail.size = Vector2(W - 16 - sl - sr, detail_h)
	else:
		var rw := (232.0 if m == "pc" else 132.0) + sl
		rail.position = Vector2(0, top); rail.size = Vector2(rw, H - top); rw = maxf(rw, rail.get_combined_minimum_size().x); rail.size.x = rw   # (a long name widens the rail: the board starts past it, 1.65.0)
		var dw := 380.0 if m == "pc" else minf(300.0, roundf(W * 0.38)); var gap := 18.0 if m == "pc" else 6.0
		var dx := W - sr - gap - dw; var dy := top + gap
		detail_h = 0.0 if m == "pc" else H - dy - gap - sbt; detail.position = Vector2(dx, dy); detail.size = Vector2(dw, detail_h)
		if m == "pc": detail.reset_size(); detail.size.x = dw
		board.position = Vector2(rw, top); board.size = Vector2(maxf(0.0, dx - gap - rw), H - top - sbt)
	d_name.add_theme_font_size_override("font_size", 34 if m == "pc" else 22); d_note.add_theme_font_size_override("font_size", 13 if m == "pc" else 11)
	(detail.get_meta("row") as Control).visible = m != "phone"
	d_spec_list.add_theme_font_size_override("font_size", 12 if m == "pc" else 11)
	d_go.custom_minimum_size.y = 52.0 if m == "pc" else 44.0
	d_go.get_parent().move_child(d_go, 4 if m == "phone" else 5)   # on a low screen the button comes before the list of gear, so it is never off the bottom
	var pad := 10 if small else 14; (detail.get_theme_stylebox("panel") as StyleBoxFlat).set_content_margin_all(pad)
	view.position = Vector2.ZERO; view.size = board.size
	geo = _geom(); page = clampi(page, 0, int(geo.pages) - 1)
	_place_nodes(); board.queue_redraw(); view.queue_redraw(); brand.queue_redraw(); detail.queue_redraw(); _fit_detail()

## the board's grid for its size (1.66.0): six columns where every stage's name fits two lines in one, or else three at a time on
## two pages (a phone's); three rows (four since 1.87.0, five since 1.89.0: board_rows); the label box two lines of name and the state under them, or one of name on a low screen
func _geom() -> Dictionary:
	var pc := _mode() == "pc"; var bw := board.size.x; var bh := board.size.y
	var head := 44.0; var foot := 48.0 if pc else 0.0; var pad_x := 12.0 if pc else 6.0; var nfs := 14 if pc else 12; var lh := 17.0 if pc else 14.0
	var need := 0.0
	for s in Store.STAGE_ORDER: need = maxf(need, _two_line_w(str(Game.STAGES[s].name), nfs))
	need = ceilf(need) + 8.0
	var per := 6 if (bw - 2.0 * pad_x) / 6.0 - 8.0 >= need else 3
	var pitch := (bw - 2.0 * pad_x) / per; var w := floorf(minf(pitch - 8.0, 150.0 if pc else 128.0))
	var rs := 20.0 if pc else 14.0; var row_h := (bh - head - foot - 4.0) / float(board_rows())
	var room := maxf(44.0, row_h - 2.0)   # (a stage's cell: 44 points at least, and off the next row's)
	if not pc and 2.0 * rs + 2.0 + 8.0 + lh > room: rs = (room - 10.0 - lh) / 2.0   # (1.89.0: five rows on a low phone's, 740 × 320: a smaller slot for the dot (and the dot as much smaller, _dot_r), so the cell keeps off the next row's and its label a line's room, 4 + lh: it had 14 points for 18)
	var dot_h := 2.0 * rs + 2.0
	var lines := 2; var box_h := 4.0 + 2.0 * lh + 2.0 + 14.0 + 5.0
	if dot_h + 4.0 + box_h > row_h - 2.0: lines = 1; box_h -= lh
	var h := minf(dot_h + 4.0 + box_h, maxf(dot_h + 18.0, room)); box_h = h - dot_h - 4.0   # (never over the next row's: a press there picks the stage under it, 1.65.0)
	return {"pc": pc, "head": head, "foot": foot, "pad_x": pad_x, "per": per, "pages": 6 / per, "pitch": pitch, "w": w, "h": h, "row_h": row_h,
		"rs": rs, "dot_h": dot_h, "box_h": box_h, "nfs": nfs, "lh": lh, "lines": lines}

func _page_of(s: int) -> int: return int(NODE_AT[s][0]) / int(geo.get("per", 6))
## the board turned to a page (dir: the way it came, for its slide; 0 for none)
func set_page(p: int, dir := 0) -> void:
	p = clampi(p, 0, int(geo.get("pages", 1)) - 1)
	if p == page: return
	page = p; _place_nodes(); board.queue_redraw(); view.queue_redraw()
	if dir != 0:
		view.position.x = 36.0 * dir; view.modulate.a = 0.0
		var tw := create_tween().set_parallel(); tw.tween_property(view, "position:x", 0.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); tw.tween_property(view, "modulate:a", 1.0, 0.22)
## the board on the page with this stage (the menu shown again, a stage picked from elsewhere)
func page_to(s: int) -> void:
	if geo.is_empty(): return
	set_page(_page_of(s))

func _node_pos(s: int) -> Vector2:
	var G := geo; var c: Array = NODE_AT[s]; var col := int(c[0]) % int(G.per)
	return Vector2(float(G.pad_x) + (col + 0.5) * float(G.pitch), float(G.head) + 2.0 + int(c[1]) * float(G.row_h) + (float(G.row_h) - float(G.h)) / 2.0 + float(G.rs) + 1.0)

## a stage's dot on the board, its radius as drawn: bigger for the one picked, smaller off a computer's screen
func _dot_r(s: int) -> float:
	return (20.0 if s == sel else 15.0) * (1.0 if _mode() == "pc" else 0.7 * minf(1.0, float(geo.get("rs", 14.0)) / 14.0))   # (a low phone's smaller slot for it, 1.89.0: as much smaller)
## whether a point on a stage's button (in its own coordinates) is on its dot: above the label box, within a finger's width of it
func _on_dot(s: int, at: Vector2) -> bool:
	var b: Button = stage_btns[s]; var c := _node_pos(s) - b.position; var r := _dot_r(s)
	return at.y <= c.y + r + 4.0 and absf(at.x - c.x) <= maxf(r + 8.0, 22.0)
## where a press came down on a stage's button (a mouse or a finger), and when
func _stage_down(s: int, ev: InputEvent) -> void:
	var at = null
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and ev.pressed: at = (ev as InputEventMouseButton).position
	elif ev is InputEventScreenTouch and ev.pressed: at = (ev as InputEventScreenTouch).position
	if at != null: (stage_btns[s] as Button).set_meta("down", [_on_dot(s, at), Time.get_ticks_msec()])
## a stage on the board pressed: its label box (or a key) picks it, its details beside the board and the briefing from there; its dot
## (the owner's, 1.57.0) starts it at once, if it is open. A finger that turned the board's page picks nothing
func _stage_press(s: int) -> void:
	var b: Button = stage_btns[s]; var d = b.get_meta("down") if b.has_meta("down") else null   # (a key's press has none: get_meta with a null default said so as an error)
	if b.has_meta("down"): b.remove_meta("down")
	if swiped: return
	var dot: bool = d is Array and bool(d[0]) and Time.get_ticks_msec() - int(d[1]) < 2000
	var changed := sel != s; sel = s; refresh_menu()
	if changed:   # (the details beside the board fade in as they change, 1.66.0)
		var dv: Control = detail.get_child(0); dv.modulate.a = 0.0; create_tween().tween_property(dv, "modulate:a", 1.0, 0.16).set_ease(Tween.EASE_OUT)
	if dot: start_now(s)
## straight into a stage, as its briefing's 출동 does, with the choices the briefing last had (its mode, your people, 무적); where
## there is nothing to fight with, the briefing stays up to say so
func start_now(s: int) -> void:
	if not Store.stage_open(s) or not BUILT.has(s): return
	if law_ui.asks(s, start_now.bind(s)) or pack_ui.asks(s, start_now.bind(s)): return   # (stage 6: a people is chosen first, 1.101.0; 최종장: its files are fetched and read in first, 1.110.0; on the web stage 8's and 2-2's too, 1.117.0)
	_brief(s); _deploy()

## a finger (or the mouse) drawn sideways over the board turns its page (more than 40 points); one that moved sideways at all picks no
## stage as it lifts
func _swipe(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			swiped = false
			_swipe_x0 = mb.position.x if (cur == "menu" and view != null and view.is_visible_in_tree() and int(geo.get("pages", 1)) > 1 and view.get_global_rect().has_point(mb.position)) else null
		elif _swipe_x0 != null:
			var dx: float = mb.position.x - float(_swipe_x0); _swipe_x0 = null
			if absf(dx) > 40.0: swiped = true; set_page(page + (1 if dx < 0.0 else -1), 1 if dx < 0.0 else -1)
			if swiped: (func() -> void: swiped = false).call_deferred()   # (once the lifted finger has reached the stage it was on)
	elif e is InputEventMouseMotion and _swipe_x0 != null and absf((e as InputEventMouseMotion).position.x - float(_swipe_x0)) > 14.0: swiped = true

func _place_nodes() -> void:
	var G := geo
	if G.is_empty(): return
	for s in stage_btns:
		var b: Button = stage_btns[s]; b.visible = _page_of(s) == page
		var p := _node_pos(s); b.position = Vector2(roundf(p.x - float(G.w) / 2.0), roundf(p.y - float(G.rs) - 1.0)); b.size = Vector2(G.w, G.h)
	var many := int(G.pages) > 1
	pg_prev.visible = many; pg_next.visible = many
	if many:   # (at the right of the line over the board: ‹ 1 / 2 ›)
		var nw := ceilf(_tw(f_mono, "%d / %d" % [page + 1, int(G.pages)], 11))
		pg_next.position = Vector2(board.size.x - 44.0, 0); pg_prev.position = Vector2(board.size.x - 44.0 - 4.0 - nw - 4.0 - 44.0, 0)
		pg_prev.queue_redraw(); pg_next.queue_redraw()

## the line over the board (on a plate: 1.66.0) and, on a computer's, the legend
func _draw_board() -> void:
	var G := geo
	if G.is_empty(): return
	var bw := board.size.x; var head := float(G.head); var pages := int(G.pages)
	board.draw_rect(Rect2(0, 0, bw, head), Color(NIGHT, 0.86)); board.draw_rect(Rect2(0, head - 1.0, bw, 1.0), LINE)
	var pgn := "%d / %d" % [page + 1, pages]; var avail := bw - 14.0 - ((96.0 + ceilf(_tw(f_mono, pgn, 11))) if pages > 1 else 0.0)
	if G.pc:   # what this is, what to do, and what a dot does (1.57.0), on one line
		var base := _base(f_title, 18, 0.0, head); var x := 10.0
		board.draw_string(f_mono, Vector2(x, base), "작전 경로", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL); x += _tw(f_mono, "작전 경로", 11) + 12.0
		board.draw_string(f_title, Vector2(x, base), "스테이지를 고르세요", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, INK); x += _tw(f_title, "스테이지를 고르세요", 18) + 12.0
		board.draw_string(f_mono, Vector2(x, base), _cut(DOT_HINT, f_mono, 11, 10.0 + avail - x), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL)
	else:   # two lines, or three where two do not fit (wrapped before anything is cut)
		var a := "작전 경로 · "; var b := "스테이지를 고르세요"
		if _tw(f_mono, a + b, 11) <= avail:
			var y1 := _base(f_mono, 11, 7.0, 15.0)
			board.draw_string(f_mono, Vector2(10, y1), a, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL); board.draw_string(f_mono, Vector2(10.0 + _tw(f_mono, a, 11), y1), b, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)
			board.draw_string(f_mono, Vector2(10, _base(f_mono, 11, 22.0, 15.0)), _cut(DOT_HINT, f_mono, 11, avail), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL)
		else:
			var lines := [["작전 경로", STEEL], [b, INK], [DOT_HINT, STEEL]]
			for i in 3: board.draw_string(f_mono, Vector2(10, _base(f_mono, 11, 1.0 + 14.0 * i, 14.0)), _cut(str(lines[i][0]), f_mono, 11, avail), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, lines[i][1])
	if pages > 1: board.draw_string(f_mono, Vector2(pg_prev.position.x + 48.0, _base(f_mono, 11, 0.0, head)), pgn, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL)
	if G.pc:   # the legend: the shapes as well as the colours (never colour alone)
		var items := [["open", "도전 가능"], ["done", "클리어"], ["locked", "잠김"]]; var lw := 24.0 + 14.0 * (items.size() - 1)
		for it in items: lw += 18.0 + _tw(f_mono, str(it[1]), 11)
		var y := board.size.y - 38.0; var x := 22.0
		board.draw_rect(Rect2(10, y, lw, 28), Color(NIGHT, 0.86)); board.draw_rect(Rect2(10, y, lw, 28), LINE, false, 1.0)
		for it in items:
			_legend_mark(Vector2(x + 6.0, y + 14.0), str(it[0]))
			board.draw_string(f_mono, Vector2(x + 18.0, _base(f_mono, 11, y, 28.0)), str(it[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL); x += 18.0 + _tw(f_mono, str(it[1]), 11) + 14.0

## a track's way between two dots on the same page of the board (1.88.0): straight along a row or down a column; between two
## rows and two columns (6-2 to 6-A, once 5-2 took 6-A's old place beside 6-2: the yard then, the bathroom since 1.92.0) along the first one's row to the gap between the
## columns, down the gap and along the second one's row, so it never runs under another stage's box (a straight line there
## came out from under 5-2's box, as if 6-A came after 5-2)
static func track_pts(A: Vector2, B: Vector2) -> PackedVector2Array:
	if absf(A.x - B.x) < 0.5 or absf(A.y - B.y) < 0.5: return PackedVector2Array([A, B])
	var mx := roundf((A.x + B.x) / 2.0)
	return PackedVector2Array([A, Vector2(mx, A.y), Vector2(mx, B.y), B])
## ...and a track's as it is drawn: the same, but where another stage stands between its two in their column (2-1 to 2-N, past 2-2;
## (1.107.0)) out to the gap at the column's right, down it and back, for the same reason
func track_way(a: int, b: int) -> PackedVector2Array:
	var A := _node_pos(a); var B := _node_pos(b); var ca: Array = NODE_AT[a]; var cb: Array = NODE_AT[b]
	if int(ca[0]) != int(cb[0]) or absi(int(ca[1]) - int(cb[1])) < 2: return track_pts(A, B)
	var x := roundf(A.x + float(geo.pitch) * 0.5); return PackedVector2Array([A, Vector2(x, A.y), Vector2(x, B.y), B])

## the board's tracks and stages on the page shown
func _draw_view() -> void:
	var G := geo
	if G.is_empty(): return
	var pc: bool = G.pc; var bw := view.size.x; var ink := TRACK_ON
	for t in TRACKS:
		var a: int = t[0]; var b: int = t[1]; var on_a := _page_of(a) == page; var on_b := _page_of(b) == page
		if not on_a and not on_b: continue
		var A := _node_pos(a); var B := _node_pos(b); var head := PackedVector2Array()
		if not (on_a and on_b):   # a track on to the other page: to the board's edge, an arrow there
			var inside := A if on_a else B; var ex := bw - 3.0 if _page_of(b if on_a else a) > page else 3.0
			if on_a: B = Vector2(ex, inside.y)
			else: A = Vector2(ex, inside.y)
			var sg := signf(ex - inside.x); head = PackedVector2Array([Vector2(ex, inside.y), Vector2(ex - sg * 8.0, inside.y - 6.0), Vector2(ex - sg * 8.0, inside.y + 6.0)])
		var pts := track_way(a, b) if on_a and on_b else PackedVector2Array([A, B])
		if Store.stage_open(b): view.draw_polyline(pts, ink, 4.0 if pc else 3.0)   # (open: the console's ink, as the amber was until 1.66.0)
		else:
			for i in pts.size() - 1: view.draw_dashed_line(pts[i], pts[i + 1], Color(INK, 0.3), 3.0 if pc else 2.0, 6.0)
		if not head.is_empty(): view.draw_colored_polygon(head, ink)
	for s in Store.STAGE_ORDER:
		if _page_of(s) != page: continue
		var p := _node_pos(s); var st: Array = _status(s); var picked: bool = s == sel; var r := _dot_r(s); var dim: bool = st[0] == "locked" or st[0] == "soon"
		_dot_mark(view, p, r, str(st[0]), picked)
		if s == Store.ST_PLAIN and st[0] != "soon":   # 6-2: which peoples have taken it, as four small marks beside its dot
			var by := ModePlain.cleared_by(); var dr := 3.6 if pc else 2.6
			for i in 4:
				var race: String = Races.ORDER[i]; var q := p + Vector2(r + 7.0 + dr, (i - 1.5) * (dr * 2.0 + 2.0))
				view.draw_circle(q, dr, Color(str(Races.R[race].col)) if by.has(race) else Color(NIGHT, 0.9)); view.draw_arc(q, dr, 0, TAU, 12, Color(str(Races.R[race].col)), 1.2)
		# its tag beside the dot, edged to be read over the harbour
		var tp := Vector2(p.x + r + (16.0 if s == Store.ST_PLAIN else 5.0), _base(f_mono, 11, p.y - 7.0, 14.0))
		view.draw_string_outline(f_mono, tp, Store.STAGE_TAG[s], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color(NIGHT, 0.9)); view.draw_string(f_mono, tp, Store.STAGE_TAG[s], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL)
		# the label under the dot: the name in two lines (or one, on a low screen; down to 11 points, then cut with …) and the state
		var b: Button = stage_btns[s]; var box := Rect2(b.position + Vector2(0, float(G.dot_h) + 4.0), Vector2(float(G.w), float(G.box_h)))
		var down := b.get_draw_mode() == BaseButton.DRAW_PRESSED
		view.draw_rect(box, Color(0.125, 0.15, 0.21, 0.95) if down else (Color(0.055, 0.075, 0.13, 0.94) if picked else Color(NIGHT, 0.9))); view.draw_rect(box, SODIUM if picked else LINE, false, 1.0)
		var fit := _fit_text(str(Game.STAGES[s].name), f_title, [int(G.nfs), 11], box.size.x - 8.0, int(G.lines)); var nl: PackedStringArray = fit[1]; var lh := float(G.lh); var ty := box.position.y + 4.0
		for i in nl.size(): view.draw_string(f_title, Vector2(box.position.x, _base(f_title, fit[0], ty + lh * i, lh)), nl[i], HORIZONTAL_ALIGNMENT_CENTER, box.size.x, fit[0], STEEL if dim else INK)
		var line := card_line(str(st[1]), box.size.x)
		if box.end.y - (ty + lh * nl.size() + 2.0) >= 13.0:
			view.draw_string(f_mono, Vector2(box.position.x, _base(f_mono, 11, ty + lh * nl.size() + 2.0, 14.0)), line, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 11, VITAL if st[0] == "done" else (INK if st[0] == "open" else STEEL))

## a card's line on its stage, shorter where the box is too narrow for it: '잠김 · 4-2 후' for '잠김 · 4-2 클리어 후', then '4-2 후';
## 6-2's '종족 4/4' for '클리어 · 종족 4/4' (its dot has the tick; until 1.93.0 the end was cut off): never cut off in the middle
func card_line(line: String, w: float) -> String:
	for q: Array in [[" 클리어 후", " 후"], ["잠김 · ", ""], ["클리어 · ", ""]]:
		if _tw(f_mono, line, 11) > w - 6.0: line = line.replace(q[0], q[1])
	return line

## a stage's mark (its dot, or the legend's): the one picked a lit lamp with a play mark, a cleared one filled with a tick, an open one
## an empty ring in the console's ink (amber until 1.66.0), a shut one a dashed ring and a padlock (one not made yet: three dots)
func _dot_mark(ci: CanvasItem, p: Vector2, r: float, kind: String, picked: bool) -> void:
	if picked:
		ci.draw_circle(p, r + 6, Color(SODIUM, 0.22)); ci.draw_circle(p, r, SODIUM)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 0.3, -r * 0.42), p + Vector2(r * 0.48, 0), p + Vector2(-r * 0.3, r * 0.42)]), NIGHT)
	elif kind == "done":
		ci.draw_circle(p, r, VITAL); ci.draw_polyline(PackedVector2Array([p + Vector2(-r * 0.4, 0), p + Vector2(-r * 0.1, r * 0.3), p + Vector2(r * 0.42, -r * 0.32)]), NIGHT, 2.5 if r > 8.0 else 1.6)
	elif kind == "open": ci.draw_circle(p, r, NIGHT); ci.draw_arc(p, r, 0, TAU, 32, INK, 2.5 if r > 8.0 else 2.0)
	else:
		ci.draw_circle(p, r, NIGHT)
		for k in 10: ci.draw_arc(p, r, k * TAU / 10, k * TAU / 10 + TAU / 20, 6, Color(STEEL, 0.9), 2.0 if r > 8.0 else 1.4)
		if kind == "soon":
			for k in 3: ci.draw_circle(p + Vector2((k - 1) * r * 0.42, 0), r * 0.11, STEEL)
		else: ci.draw_rect(Rect2(p + Vector2(-r * 0.32, -r * 0.05), Vector2(r * 0.64, r * 0.45)), STEEL); ci.draw_arc(p + Vector2(0, -r * 0.05), r * 0.24, PI, TAU, 10, STEEL, 2.0 if r > 8.0 else 1.4)

## the legend's marks, 12 points (the UI kit's): an ink ring, a green dot with a tick, a dashed ring with a padlock
func _legend_mark(p: Vector2, kind: String) -> void:
	var r := 5.5
	if kind == "open": board.draw_circle(p, r, NIGHT); board.draw_arc(p, r - 1.0, 0, TAU, 24, INK, 2.0)
	elif kind == "done": board.draw_circle(p, r, VITAL); board.draw_polyline(PackedVector2Array([p + Vector2(-2.4, 0), p + Vector2(-0.6, 1.8), p + Vector2(2.6, -2)]), NIGHT, 1.6)
	else:
		board.draw_circle(p, r, NIGHT)
		for k in 10: board.draw_arc(p, r - 0.7, k * TAU / 10, k * TAU / 10 + TAU / 20, 4, Color(STEEL, 0.9), 1.4)
		board.draw_rect(Rect2(p + Vector2(-3.5, -0.5), Vector2(7, 5)), STEEL); board.draw_arc(p + Vector2(0, -0.5), 2.6, PI, TAU, 8, STEEL, 1.6)

func _status(s: int) -> Array:   # [state, line]
	if Store.SOON.has(s): return ["soon", "준비 중"]   # (named on the board, not made yet)
	var open := Store.stage_open(s); var done: bool = Store.save.cleared.has(s); var best := int(Store.save.best.get("t%d" % s, 0))
	if not open: return ["locked", "잠김 · %s 클리어 후" % Store.STAGE_TAG[Store.NEEDS[s]]] if Store.NEEDS.has(s) else ["locked", "잠김"]
	if done and s == Store.ST_PLAIN: return ["done", "클리어 · 종족 %d/4" % ModePlain.cleared_by().size()]
	if done: return ["done", "클리어" + (" " + Store.fmt_time(best) if best > 0 else "")]
	if s == Store.ST_ENDLESS and Store.runs_best() > 0: return ["open", "최고 웨이브 %d" % Store.runs_best()]   # (2-N, 1.107.0: never cleared, always there to do better in)
	return ["open", "도전 가능"]

## the board's page arrows (‹ ›: 44 points square); past the last page a press shakes
func _pager(dir: int) -> Button:
	var b := Button.new(); b.flat = true; b.focus_mode = Control.FOCUS_ALL; b.size = Vector2(44, 44); b.custom_minimum_size = Vector2(44, 44); b.visible = false
	for st in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var fs := StyleBoxFlat.new(); fs.draw_center = false; fs.border_color = SODIUM; fs.set_border_width_all(2); b.add_theme_stylebox_override("focus", fs)
	b.draw.connect(func() -> void:
		var end := (dir < 0 and page <= 0) or (dir > 0 and page >= int(geo.get("pages", 1)) - 1); var k := 0.93 if b.get_draw_mode() == BaseButton.DRAW_PRESSED else 1.0; var c := b.size / 2.0
		b.draw_polyline(PackedVector2Array([c + Vector2(-2.5 * dir, -5.5) * k, c + Vector2(3.0 * dir, 0) * k, c + Vector2(-2.5 * dir, 5.5) * k]), Color(STEEL, 0.4) if end else INK, 2.2, true))
	b.button_down.connect(b.queue_redraw); b.button_up.connect(b.queue_redraw)
	b.pressed.connect(func() -> void:
		var to := page + dir
		if to < 0 or to >= int(geo.get("pages", 1)): shake(b)
		else: set_page(to, dir))
	board.add_child(b); return b

## the rail's style for a row (its own background)
func _rail_box(bg: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new(); sb.set_content_margin_all(8); sb.content_margin_left = 16; sb.content_margin_right = 12; sb.bg_color = bg; return sb
## a rail row's marks: the bar beside the screen this is (작전), and the shut workshop's padlock, its name and what opens it (1.66.0)
func _draw_rail(b: Button) -> void:
	if b == rail_btns[0]: b.draw_rect(Rect2(0, 9, 3, b.size.y - 18), INK)
	var why := str(b.get_meta("why", ""))
	if why == "": return
	var pc := _mode() == "pc"; var fs := 15 if pc else 13; var col := Color(STEEL, 0.85); var x := 16.0; var cy := b.size.y / 2.0; var base := _base(f_bold, fs, 0.0, b.size.y)
	if pc:
		var num := str(b.get_meta("num")) + "   "; b.draw_string(f_bold, Vector2(x, base), num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col); x += _tw(f_bold, num, fs)
	_lock(b, Vector2(x + 5.5, cy), STEEL); x += 17.0
	b.draw_string(f_bold, Vector2(x, base), str(b.get_meta("label")), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	if _mode() != "portrait": b.draw_string(f_mono, Vector2(b.size.x - 12.0 - _tw(f_mono, why, 11), _base(f_mono, 11, 0.0, b.size.y)), why, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, STEEL)
func _rail_w(b: Button, pc: bool) -> float:
	var fs := 15 if pc else 13
	var why := 0.0 if _mode() == "portrait" else 14.0 + _tw(f_mono, str(b.get_meta("why")), 11)   # (upright, three to a row: the padlock only)
	return ceilf(16.0 + (_tw(f_bold, str(b.get_meta("num")) + "   ", fs) if pc else 0.0) + 17.0 + _tw(f_bold, str(b.get_meta("label")), fs) + why + 12.0)

## 출동 with the boss's bounty (the menu's one amber, and its biggest number, 1.66.0): 출동  ♛ 40,000원
func _draw_go() -> void:
	if d_gain <= 0: return
	var amt := Store.won(d_gain); var lw := _tw(f_title, "출동", 22); var aw := _tw(f_mono, amt, 20); var col := NIGHT
	var x := (d_go.size.x - (lw + 14.0 + 17.0 + 5.0 + aw)) / 2.0; var cy := d_go.size.y / 2.0
	d_go.draw_string(f_title, Vector2(x, _base(f_title, 22, 0.0, d_go.size.y) + 0.7), "출동", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col); x += lw + 14.0
	var o := Vector2(x, cy - 6.5); var kx := 17.0 / 16.0; var ky := 13.0 / 12.0   # (the crown: the UI kit's 16 x 12 drawn 17 x 13)
	var crown := PackedVector2Array()
	for q: Vector2 in [Vector2(1, 3.2), Vector2(4.7, 6.3), Vector2(8, 0.8), Vector2(11.3, 6.3), Vector2(15, 3.2), Vector2(13.7, 11.2), Vector2(2.3, 11.2)]: crown.push_back(o + Vector2(q.x * kx, q.y * ky))
	d_go.draw_colored_polygon(crown, col); x += 17.0 + 5.0
	d_go.draw_string(f_mono, Vector2(x, _base(f_mono, 20, 0.0, d_go.size.y)), amt, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, col)

## a press on what cannot be done yet (출동 of a shut stage, the workshop before 6-A): it shakes, and 출동's reason under it bumps
func _shut_press(ev: InputEvent, b: Button) -> void:
	if not b.disabled or not ((ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed)): return
	shake(b)
	if b == d_go and d_msg.text != "":
		d_msg.pivot_offset = Vector2(0, d_msg.size.y / 2.0); var tw := create_tween(); tw.tween_property(d_msg, "scale", Vector2.ONE * 1.12, 0.1); tw.tween_property(d_msg, "scale", Vector2.ONE, 0.18)
## a shake to the side (0.32 s) with the dry click, as nothing happens (once at a time)
func shake(c: Control) -> void:
	if c.has_meta("shaking"): return
	Snd.play("empty"); var x0 := c.position.x; c.set_meta("shaking", true)
	var tw := c.create_tween() if c.is_inside_tree() else create_tween()   # (bound to what shakes: gone with it, as a list drawn again frees a button mid-shake, 1.86.0)
	for dx: float in [-5.0, 5.0, -3.0, 2.0, 0.0]: tw.tween_property(c, "position:x", x0 + dx, 0.064)
	tw.tween_callback(func() -> void:
		c.remove_meta("shaking"); if c.get_parent() is Container: (c.get_parent() as Container).queue_sort())   # (laid out anew meanwhile, the window drawn wider or the phone turned: not left where it had been, 1.110.0)

## the UI kit's frame on a panel (a stand-in for painted art, 1.66.0): a bracket 7 long and 2 thick at each corner
func _brackets(ci: CanvasItem, r: Rect2) -> void:
	var c := Color(INK, 0.5)
	ci.draw_rect(Rect2(r.position, Vector2(7, 2)), c); ci.draw_rect(Rect2(r.position, Vector2(2, 7)), c)
	ci.draw_rect(Rect2(Vector2(r.end.x - 7, r.position.y), Vector2(7, 2)), c); ci.draw_rect(Rect2(Vector2(r.end.x - 2, r.position.y), Vector2(2, 7)), c)
	ci.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 2), Vector2(7, 2)), c); ci.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 7), Vector2(2, 7)), c)
	ci.draw_rect(Rect2(r.end - Vector2(7, 2), Vector2(7, 2)), c); ci.draw_rect(Rect2(r.end - Vector2(2, 7), Vector2(2, 7)), c)
## a padlock 11 points wide round c (the UI kit's: its body and its shackle)
func _lock(ci: CanvasItem, c: Vector2, col: Color, w := 11.0) -> void:
	var k := w / 12.0; var o := c - Vector2(6.0, 7.0) * k
	ci.draw_rect(Rect2(o + Vector2(1.4, 6.0) * k, Vector2(9.2, 7.2) * k), col)
	ci.draw_arc(o + Vector2(6.0, 4.3) * k, 2.5 * k, PI, TAU, 10, col, 1.7 * k)
	ci.draw_line(o + Vector2(3.5, 4.3) * k, o + Vector2(3.5, 6.0) * k, col, 1.7 * k); ci.draw_line(o + Vector2(8.5, 4.3) * k, o + Vector2(8.5, 6.0) * k, col, 1.7 * k)

func _tw(font: Font, text: String, fs: int) -> float: return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
## where a line of text sits in a band (its top and height): the baseline that centres its letters there
func _base(font: Font, fs: int, top: float, h: float) -> float: return top + (h - (font.get_ascent(fs) + font.get_descent(fs))) / 2.0 + font.get_ascent(fs)
## a line cut short with … to a width (more: there is more after it, so the … comes whether it fits or not)
func _cut(text: String, font: Font, fs: int, max_w: float, more := false) -> String:
	if not more and _tw(font, text, fs) <= max_w: return text
	var t := text
	while t.length() > 1 and _tw(font, t + "…", fs) > max_w: t = t.substr(0, t.length() - 1)
	return t.strip_edges() + "…"
## the narrowest box that holds a name in two lines, broken at a space (or, one word, between its letters)
func _two_line_w(text: String, fs: int) -> float:
	var parts := text.split(" ", false); var sep := " "
	if parts.size() < 2:
		sep = ""; parts = PackedStringArray()
		for i in text.length(): parts.push_back(text.substr(i, 1))
	if parts.size() < 2: return _tw(f_title, text, fs)
	var best := INF
	for k in range(1, parts.size()): best = minf(best, maxf(_tw(f_title, sep.join(parts.slice(0, k)), fs), _tw(f_title, sep.join(parts.slice(k)), fs)))
	return best
## text wrapped to a width: at its spaces, and a word too long for a line between its letters
func _wrap(text: String, font: Font, fs: int, max_w: float) -> PackedStringArray:
	var out := PackedStringArray(); var line := ""
	for wd in text.split(" ", false):
		var t := (line + " " + wd) if line != "" else wd
		if _tw(font, t, fs) <= max_w: line = t; continue
		if line != "": out.push_back(line)
		if _tw(font, wd, fs) <= max_w: line = wd; continue
		var part := ""
		for i in wd.length():
			var ch := wd.substr(i, 1)
			if part != "" and _tw(font, part + ch, fs) > max_w: out.push_back(part); part = ch
			else: part += ch
		line = part
	if line != "": out.push_back(line)
	return out
## text fitted to a box (the skill's rule): wrapped in so many lines at the first size it fits, or at the smallest with its last
## line cut short with …; [size, lines]
func _fit_text(text: String, font: Font, sizes: Array, max_w: float, max_lines: int) -> Array:
	for f: int in sizes:
		var L := _wrap(text, font, f, max_w)
		if L.size() <= max_lines: return [f, L]
	var fmin: int = sizes[sizes.size() - 1]; var all := _wrap(text, font, fmin, max_w); var out := all.slice(0, max_lines)
	out[max_lines - 1] = _cut(" ".join(all.slice(max_lines - 1)), font, fmin, max_w)
	return [fmin, out]

## the bag, the coins (1.80.0) and the stages cleared, at the top line's right end; on a screen held upright the first two alone
## (1.95.0: with every stage cleared the line ran 18 points off a phone's edge)
func _strip_text() -> String:
	if _mode() == "portrait": return "%s  코인 %d" % [Store.won(Store.purse()), Store.coins()]
	return "가방 %s    코인 %d    클리어 %d / %d" % [Store.won(Store.purse()), Store.coins(), Store.save.cleared.size(), Store.clearable().size()]

func refresh_menu() -> void:
	if strip == null: return
	strip_r.text = _strip_text()
	var chip := _mode_chip_text(_mode() == "pc")
	if mode_chip.text != chip: mode_chip.text = chip
	strip_l.text = "● 7번 야드 관제" + ("  ·  개발자 모드 켜짐" if Store.settings.dev else "") + ("  ·  " + account_badge() if Cloud.enabled() else "") + coop.badge()
	var relay := false
	var cxb: Button = rail_btns[4]; var cx_ok := Codex.ready()   # (the book is open from the start since 1.37.0: the owner's)
	if cxb.disabled == cx_ok: cxb.disabled = not cx_ok; cxb.set_meta("why", "" if cx_ok else "첫 클리어 후"); relay = true
	var set_label := "설정 · 계정" if Cloud.enabled() else "설정 · 저장"   # (the account is in with the settings and the save codes)
	if str(rail_btns[5].get_meta("label")) != set_label: rail_btns[5].set_meta("label", set_label); relay = true
	var wsb: Button = rail_btns[6]; var ws_ok := Store.stage_open(Store.ST_ROAD)   # (the workshop opens with 6-A: till then a padlock and what opens it, 1.66.0)
	if wsb.disabled == ws_ok: wsb.disabled = not ws_ok; wsb.set_meta("why", "" if ws_ok else "6-A 후"); relay = true
	if relay: _layout_menu()
	var tt := str(RaidLoot.data().title)
	if tt != "": strip_l.text += "  ·  「%s」" % str(RaidLoot.TITLES[tt])
	var open := Store.stage_open(sel); var st: Array = _status(sel); var done: bool = Store.save.cleared.has(sel)
	d_code.text = "스테이지 " + Store.STAGE_TAG[sel] + "  ·  " + st[1]
	d_name.text = Game.STAGES[sel].name; korea_ui.menu_show(sel)
	note_full = NOTE[sel] + (" · 다시 하면 보상 없음" if done and sel != Store.ST_PLAIN else "")
	if Store.realm(sel) != "" and open: note_full = law_ui.menu_line() + "\n" + note_full   # (stage 6's law first: the note gives up its last lines on a low screen)
	if sel == Store.ST_PLAIN:   # 6-2: the peoples that have taken it, each with its best time (a first win with each pays)
		var by := ModePlain.cleared_by(); var parts: Array = []
		for r: String in Races.ORDER: parts.push_back(str(Races.R[r].name) + " " + (Store.fmt_time(float(by[r])) if by.has(r) else "—"))
		note_full += "\n깬 종족 · " + " · ".join(parts)
	_rec_cell_say()
	var fit := Meta.fits(sel); var miss := Meta.missing(sel)
	var no_spec: bool = Meta.spec(sel).all.is_empty() and Meta.spec(sel).any.is_empty()
	d_spec.text = "—" if no_spec else ("적합" if fit else "부적합"); d_spec.add_theme_color_override("font_color", INK if no_spec else (VITAL if fit else ALARM))
	spec_full = "" if no_spec else "권장 스펙 · " + Meta.spec_text(sel) + ("" if fit else "\n없는 것 · " + ", ".join(miss.map(func(id): return Meta.name_must(sel, id))))
	var built := BUILT.has(sel)
	# no 상점 beside 무기 편성 for the toy room (1.76.0, the owner's: "메인메뉴에서 장난감 방 스테이지를 선택한 상태에서 나오는 메뉴에서
	# 상점을 삭제해"): it hands you its nine toy guns, nothing there is rented or bought; 무기 편성 takes the whole row
	(detail.get_meta("shop") as Control).visible = not Store.is_toy(sel)   # (1.87.0: 5-1's kitchen too)
	d_go.disabled = not open or not built
	d_gain = Game.bounty(sel) if open and built else 0   # (the boss's bounty, on 출동: none on a replay, 1.66.0)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: d_go.add_theme_color_override(c, Color(NIGHT, 0.0) if d_gain > 0 else NIGHT)   # (drawn by _draw_go then)
	d_go.queue_redraw()
	d_msg.text = ("스테이지 %s 깨면 열립니다" % Races.josa(Store.STAGE_TAG[Store.NEEDS[sel]], "을를") if Store.NEEDS.has(sel) else "") if not open else ("" if built else "이 스테이지는 아직 Godot판에 옮기지 않았습니다")   # (을 or 를 as the tag is said: "4-2를", "6-A를", 1.76.1, the review's E-6)
	if Store.SOON.has(sel): d_msg.text = "준비 중인 스테이지입니다 · 맵이 정해지면 열립니다"
	_fit_detail(); board.queue_redraw(); view.queue_redraw()

## the details fitted to their panel where it is as tall as the screen allows (a phone's, 1.66.0): the note gives up lines, its last
## ending in …, then the list of gear, before anything runs out of the panel (the skill's rule: all text fits its box)
func _fit_detail() -> void:
	if detail == null: return
	_rec_cell_fit()
	d_note.text = note_full; d_spec_list.text = spec_full; d_spec_list.visible = spec_full != ""; d_msg.visible = d_msg.text != ""   # (no empty lines kept)
	if detail_h <= 0.0:   # (a computer's: as tall as what is in it, smaller again for a stage with less to say)
		var w := detail.size.x; var p0 := (detail.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_left
		# (its lines wrapped at the width the panel gives them first: laid out behind the 초기화면, the 메인메뉴 not yet shown, they
		# were measured unwrapped and the panel came out three times too tall, down off the screen, 1.68.0)
		for l: Label in [d_code, d_name, d_note, d_spec_list, d_msg]: l.size.x = w - 2.0 * p0
		detail.reset_size(); detail.size.x = w; return
	if not detail.is_inside_tree(): return
	var pad := (detail.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_top; var dv: Control = detail.get_child(0); var inner := detail.size.x - 2.0 * pad
	for l: Label in [d_code, d_name, d_note, d_spec_list, d_msg]: l.size.x = inner   # (wrapped at the width the panel gives them)
	for l: Label in [d_note, d_spec_list]:
		if dv.get_combined_minimum_size().y + 2.0 * pad <= detail_h + 0.5: break
		var fs := l.get_theme_font_size("font_size"); var L := PackedStringArray()
		for par in l.text.split("\n"): L.append_array(_wrap(par, f_body, fs, inner - 2.0))
		for n in range(L.size() - 1, 0, -1):
			l.text = "\n".join(L.slice(0, n - 1) + PackedStringArray([_cut(L[n - 1], f_body, fs, inner - 2.0, true)]))   # (as a line clamp: the last line kept, then …)
			if dv.get_combined_minimum_size().y + 2.0 * pad <= detail_h + 0.5: break
	if dv.get_combined_minimum_size().y + 2.0 * pad > detail_h + 0.5: d_spec_list.visible = false   # (the last to go: its fit is in the cell above it all the same)
	detail.size.y = detail_h

func _to_brief() -> void:
	if Coop.on():   # (협동: the room sends us off, to the stage picked here)
		if Crew.plays(sel) and Store.stage_open(sel): Coop.pick(sel)
		coop.open(); return
	if not Store.stage_open(sel) or not BUILT.has(sel): return
	_brief(sel)
## the briefing, through the game's own way to it where there is one (main: its state the briefing's, so its music is the briefing's
## and the back button goes to the menu, as from the results' 다시 하기; 1.76.1, the review's E-1: from the menu's 출동 the game
## stayed in the menu's state, the music silent and Android's back going to the 초기화면)
func _brief(s: int) -> void:
	if law_ui.asks(s, _brief.bind(s)) or pack_ui.asks(s, _brief.bind(s)): return   # (stage 6: a people is chosen first, 1.101.0; 최종장: its files are fetched and read in first, 1.110.0; on the web stage 8's and 2-2's too, 1.117.0)
	if do_again.is_valid(): do_again.call(s)
	else: open_brief(s)

# ================= the shop =================
func _build_shop() -> void:
	var s := sheet("shop", "상점", "가방 0원"); shop_list = s[1]; shop_msg = s[3]
	shop_head = s[0].get_meta("title"); shop_money = s[0].get_meta("code"); (s[0].get_meta("panel") as Control).set_meta("wide", SHOP_WIDE_W)
	var b := btn("돌아가기", "primary", close_sub); b.set_meta("first", true); s[2].add_child(b); s[2].move_child(b, 0)
	s[2].add_child(btn("게임 돈 사기", "ghost", open_coins.bind("cash")))   # (1.118.0, the owner's C-38)

const REC_FILL := Color(0.95, 0.64, 0.23, 0.17)   # the shop: a gun or item in the stage's recommended kit (and not had yet) is filled amber
func _row(title: String, tag: String, desc: String, state: String, price: String, buttons: Array, own := false, bars := [], rec := false) -> Control:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", _box(REC_FILL if rec else (Color(0.1, 0.16, 0.2, 0.55) if own else Color(NIGHT, 0.5)), Color(SODIUM, 0.8) if rec else (Color(VITAL, 0.5) if own else LINE), 2 if rec else 1, 10))
	p.set_meta("rec", rec)
	var narrow := size.x < 560
	var h: BoxContainer = vbox(6) if narrow else hbox(12); p.add_child(h)
	var left := vbox(2); h.add_child(left)
	var th := hbox(8); left.add_child(th); th.add_child(lbl(title, f_bold, 15, INK)); th.add_child(lbl(tag, f_mono, 11, SODIUM))
	left.add_child(lbl(desc, f_body, 12, STEEL, true))
	if state != "": left.add_child(lbl(state, f_mono, 11, VITAL if own else STEEL))
	if not bars.is_empty():   # 피해 / 연사 / 탄창 as small bars
		var bh := hbox(6); left.add_child(bh)
		for b in bars:
			bh.add_child(lbl(b[0], f_mono, 10, STEEL)); var pb := ProgressBar.new(); pb.custom_minimum_size = Vector2(54, 6); pb.show_percentage = false; pb.max_value = 1.0; pb.value = clampf(b[1], 0.04, 1.0)
			pb.add_theme_stylebox_override("background", _box(Color(NIGHT, 0.8), LINE, 0, 0)); pb.add_theme_stylebox_override("fill", _box(SODIUM, SODIUM, 0, 0)); pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER; bh.add_child(pb)
	var right := vbox(4); right.size_flags_horizontal = Control.SIZE_SHRINK_END if not narrow else Control.SIZE_EXPAND_FILL; h.add_child(right)
	right.add_child(lbl(price, f_mono, 12, INK))
	var bb := hbox(6); right.add_child(bb)
	for b in buttons:
		var x := btn(b[0], "small", b[1]); x.disabled = b.size() > 2 and b[2]; bb.add_child(x)
	return p

func _head(t: String, color := STEEL) -> Label:
	return lbl(t, f_mono, 12, color)

## the shop in stage 5's run (its briefing, its pause, its result sheet): the toy room hands you its nine toy guns, so there no gun is
## rented, given bullets or put in the layout (what you rented before waits for the next stage: Game.return_rentals)
func toy_shop() -> bool:
	return game != null and Store.is_toy(game.stage) and (in_stage or back_stack.has("brief") or back_stack.has("over"))

func _gun_row(id: String, rec := false) -> Control:
	var W: Dictionary = Custom.weapon(id); var rented: bool = Store.save.rented.has(id); var owned: bool = Store.save.owned.has(id); var free: bool = id == "pistol" or Store.settings.dev
	var has: bool = free or rented or owned; var fee := Weapons.rent(id); var mid := in_stage; var toy := toy_shop()
	var price := "무료" if id == "pistol" else ("무료 · 개발자 모드" if Store.settings.dev else ("보유 · 영구 (보물상자)" if owned else ("대여 중" if rented else "대여료 " + Store.won(fee))))
	var bs := []
	if toy: pass   # (the row as it is, with nothing to press)
	elif not has: bs.push_back(["대여", func() -> void: shop_msg.text = Meta.rent(id, mid); _after_buy(id), Store.purse() < fee])
	elif rented and not owned and not mid and not Store.settings.dev: bs.push_back(["대여 취소", func() -> void: shop_msg.text = Meta.cancel_rent(id); _after_buy(id)])
	# (mid: the shop as it was in a fight, renting for the stage and filling up ammo. Since 1.76.0 the game no longer opens the
	# shop in a fight (open_sub), so a player never sees it; kept as it was for Meta's rules and the checks that draw it)
	if has and mid and not toy and Weapons.AMMO100.has(id):
		var pk := Meta.ammo_pack(id, guns); var c: int = pk[1]; var rk: bool = W.get("rocket", false); var st: Dictionary = guns.wstate[id]; var full := Meta.ammo_room(id, guns) < 1
		bs.push_back([("로켓 +1 · " if rk else ("총알 가득" if full else "총알 +%d · " % int(pk[0]))) + ("" if (full and not rk) else (Store.won(c) if c > 0 else "무료")) + (" (%d/%d)" % [int(st.mag + st.reserve), int(W.mag + W.reserve)] if rk else ""),
			func() -> void: shop_msg.text = Meta.buy_ammo(id, guns); _after_buy(id), Store.purse() < c or full])
	var in_lo: bool = Store.save.loadout.has(id)
	var state := "" if (not has or toy) else ("%d번 칸" % (Store.save.loadout.find(id) + 1) if in_lo else "빈 칸이 없어 무기 편성에서 넣어 주세요" if not Store.save.loadout.has(null) else "무기 편성에서 넣어 주세요")
	if has and not toy and not in_lo and Store.save.loadout.has(null): bs.push_back(["무기 편성", func() -> void: Meta.place(id); _after_buy(id)])
	return _shop_tag(id, _row(W.name, W.model, W.cls + " · 총알 " + ("무제한" if W.reserve == INF else "%d발" % int(W.reserve)) + (" · " + W.note if W.has("note") else ""), state, price, bs, has,
		[["피해", (W.dmg * W.pellets) / 170.0], ["연사", (1.0 / W.rate) / 22.2], ["탄창", log(W.mag) / log(1200.0)]], rec))

func _item_row(id: String, rec := false) -> Control:
	var I: Dictionary = Meta.ITEMS[id]; var have: bool = int(Store.save.items[id]) > 0; var price: int = 0 if Store.settings.dev else I.price
	var tag: String = I.tag + "".join(Meta.must_for(id).map(func(t): return " · %s 필수" % t))   # (the jetpack: 4-3's must, 1.57.0)
	return _shop_tag(id, _row(I.name, tag, I.desc_touch if (is_touch and I.has("desc_touch")) else I.desc, Meta.item_state(id), Store.won(price) if price > 0 else "무료 · 개발자 모드",
		[["보유 중" if have else "구매", func() -> void: shop_msg.text = Meta.buy_item(id); _after_buy(id), have or Store.purse() < price]], have, [], rec))

## a press in the shop done: the layout followed in a fight, the shop drawn again in its place, the row pressed in it flashing
func _after_buy(id := "") -> void:
	if in_stage: guns.loadout = game.layout(); guns.slots = guns.loadout.filter(func(x): return x != null); guns.none = guns.slots.is_empty() or game.seated()
	shop_flash = id; render_shop()

# ---- the shop's motion and wide screens (1.71.0, the handover's list from the skill: "panels open with a scale-and-fade
# overshoot and close faster than they open", "count-ups speed up then land with a pop", a flash on what was bought, and a
# wide screen's room used) ----
## a computer's screen from SHOP_WIDE points across: the shop's window SHOP_WIDE_W wide (760 before) and its rows two to a line
## under each heading; a phone's, a tablet's (laid out as a phone's) and a narrower window's: one to a line, as they were
const SHOP_WIDE := 1116.0; const SHOP_WIDE_W := 1180.0
func shop_cols() -> int: return 2 if (size.x >= SHOP_WIDE and _mode() == "pc") else 1
var shop_flash := ""   # the row just pressed (a gun's or an item's id, "ivory"): it flashes as the shop is drawn again
func _shop_tag(id: String, row: Control) -> Control:
	row.set_meta("id", id); return row
## the shop's lists: each heading (and the words under it), then its rows, one to a line or two (shop_cols); the row just
## pressed brightens and settles back in ROW_FLASH
const ROW_FLASH := 0.45
var _shop_cols_drawn := 0
func _shop_lay(parts: Array) -> void:
	var cols := shop_cols(); var was := _shop_cols_drawn; _shop_cols_drawn = cols
	for P: Array in parts:
		for h: Control in P[0]: shop_list.add_child(h)
		var into: Container = shop_list
		if cols > 1:
			var g := GridContainer.new(); g.columns = cols; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10)
			g.size_flags_horizontal = Control.SIZE_EXPAND_FILL; shop_list.add_child(g); into = g
		for r: Control in P[1]:
			if cols > 1: r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			into.add_child(r)
			if shop_flash != "" and str(r.get_meta("id", "")) == shop_flash:
				r.modulate = Color(1.7, 1.7, 1.7)
				r.create_tween().set_ignore_time_scale(true).tween_property(r, "modulate", Color.WHITE, ROW_FLASH).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	shop_flash = ""
	# (one or two to a line now where it was the other: the window sized again for these rows. Sized with the old ones in it, it
	# could not be narrower than they needed: 796 for 760, past the edge of a window 800 wide)
	if was != 0 and was != cols and size.x > 0.0: _size_panel(screens.shop)
## the bag at the top: drawn at once as the shop opens; after a press it runs from what it showed to what is in the bag in
## BAG_ROLL, faster as it goes, and lands with a pop (a fifth bigger, back with a small overshoot)
const BAG_ROLL := 0.45
var _bag_shown := -1; var _bag_tw: Tween = null; var _bag_goal := 0
func _bag_to(n: int) -> void:
	if _bag_tw != null: _bag_tw.kill(); _bag_tw = null
	_bag_goal = n
	if _bag_shown < 0 or _opening or not shop_money.is_visible_in_tree() or n == _bag_shown:
		_bag_shown = n; shop_money.text = "가방 " + Store.won(n); shop_money.scale = Vector2.ONE; return
	_bag_tw = create_tween().set_ignore_time_scale(true)
	_bag_tw.tween_method(func(v: float) -> void: _bag_shown = roundi(v); shop_money.text = "가방 " + Store.won(_bag_shown), float(_bag_shown), float(n), BAG_ROLL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_bag_tw.tween_callback(func() -> void: shop_money.pivot_offset = shop_money.size / 2.0)   # (about the middle of the number as it ends)
	_bag_tw.tween_property(shop_money, "scale", Vector2.ONE * 1.2, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bag_tw.tween_property(shop_money, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
## a window opening (1.71.0 the shop's, 1.74.0 every window's: the skill's 9c): from 94 % and clear to its size with a small
## overshoot, in SHOP_IN, the dim behind it fading in, and the sound of it (ui_open); closing: the screen under it there at once
## (the next press is its), the window going to 96 % and clear in SHOP_OUT, faster than it came, taking no press or focus
## meanwhile (ui_close as it goes back to the fight or the menu's board, not as another window takes its place). A screen without a
## window (the 초기화면, the 메인메뉴's board) fades in. 움직임 줄이기 (calm): the fades alone, nothing grows or shrinks
const SHOP_IN := 0.2; const SHOP_OUT := 0.12; const FADE_IN := 0.15
var _win_tw := {}   # a screen's key -> its motion under way
var _shop_tw: Tween:
	get: return _win_tw.get("shop")
func _win_parts(key: String) -> Array:
	var root: Control = screens[key]; return [root, root.get_meta("panel"), root.get_child(0)]
func _win_motion(was: String, key: String) -> void:
	if not is_inside_tree(): return   # (a sheet shown before the UI is on the screen: no tween to run it)
	if was != "" and screens.has(was) and (screens[was] as Control).has_meta("panel"): _win_close(was, key == "" or not (screens.get(key, self) as Control).has_meta("panel"))
	if key == "" or not screens.has(key): return
	if (screens[key] as Control).has_meta("panel"): _win_open(key)
	else: _fade_in(key)
func _win_open(key: String) -> void:
	var q := _win_parts(key); var p: Control = q[1]; var dim: Control = q[2]
	_win_settle(key); p.pivot_offset = p.size / 2.0; p.scale = Vector2.ONE * (1.0 if calm else 0.94); p.modulate.a = 0.0; dim.modulate.a = 0.0
	var tw := create_tween().set_parallel(true).set_ignore_time_scale(true); _win_tw[key] = tw
	if not calm: tw.tween_property(p, "scale", Vector2.ONE, SHOP_IN).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "modulate:a", 1.0, SHOP_IN * 0.7).set_ease(Tween.EASE_OUT)
	tw.tween_property(dim, "modulate:a", 1.0, SHOP_IN * 0.7)
	Snd.play("ui_open")
func _win_close(key: String, heard: bool) -> void:
	var q := _win_parts(key); var root: Control = q[0]; var p: Control = q[1]; var dim: Control = q[2]
	_win_settle(key); root.visible = true; _ghost(root, true); p.pivot_offset = p.size / 2.0
	var tw := create_tween().set_parallel(true).set_ignore_time_scale(true); _win_tw[key] = tw
	if not calm: tw.tween_property(p, "scale", Vector2.ONE * 0.96, SHOP_OUT).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(p, "modulate:a", 0.0, SHOP_OUT).set_ease(Tween.EASE_IN)
	tw.tween_property(dim, "modulate:a", 0.0, SHOP_OUT)
	tw.chain().tween_callback(_win_settle.bind(key))
	if heard: Snd.play("ui_close")
## the 초기화면 and the 메인메뉴: there in a fade (FADE_IN), not a hard cut
func _fade_in(key: String) -> void:
	var root: Control = screens[key]; _win_settle(key); root.modulate.a = 0.0
	var tw := create_tween().set_ignore_time_scale(true); _win_tw[key] = tw
	tw.tween_property(root, "modulate:a", 1.0, FADE_IN).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_win_settle.bind(key))
## every motion ended where it goes (for the look over the screen, and the checks): the windows at rest, the bag at what is in it,
## the buttons at their size, the result's numbers at their sums
func settle_motion() -> void:
	if _bag_tw != null: _bag_tw.kill(); _bag_tw = null; _bag_shown = _bag_goal; shop_money.text = "가방 " + Store.won(_bag_goal); shop_money.scale = Vector2.ONE
	for k in _win_tw.keys(): _win_settle(k)
	_settle_buttons(); _count_settle(); _cont_settle(); _rec_settle()
## a screen's motion ended where it goes: its window at rest at its size, clear; hidden unless it is the screen
func _win_settle(key: String) -> void:
	var tw: Tween = _win_tw.get(key)
	if tw != null: tw.kill(); _win_tw.erase(key)
	var root: Control = screens[key]; root.modulate.a = 1.0
	if root.has_meta("panel"):
		var q := _win_parts(key); var p: Control = q[1]; var dim: Control = q[2]
		_ghost(root, false); p.scale = Vector2.ONE; p.modulate.a = 1.0; dim.modulate.a = 1.0
	root.visible = cur == key
## a window going away over the screen after it: no press reaches it, nothing in it keeps or takes the focus
func _ghost(root: Control, on: bool) -> void:
	if bool(root.get_meta("ghost", false)) == on: return
	root.set_meta("ghost", on)
	for c: Control in [root] + root.find_children("*", "Control", true, false):
		if on:
			c.set_meta("mf", c.mouse_filter); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.set_meta("fm", c.focus_mode)
			if c.has_focus(): c.release_focus()
			c.focus_mode = Control.FOCUS_NONE
		elif c.has_meta("mf"): c.mouse_filter = c.get_meta("mf"); c.focus_mode = c.get_meta("fm"); c.remove_meta("mf"); c.remove_meta("fm")

func render_shop() -> void:
	_hold_scroll(shop_list); clear(shop_list); var mid := in_stage
	_bag_to(Store.purse())
	var toy := toy_shop(); var parts: Array = []
	shop_head.text = "상점 · 개발자 모드: 모두 무료" if Store.settings.dev else ("상점 · 장난감 방" if toy else ("상점 · 대여는 이번 스테이지 동안" if mid else "상점 · 아이템과 무기 대여"))
	# the stage's recommended kit, when something in it is missing
	var miss: Array = Meta.missing(shop_ctx) if shop_ctx > 0 else []
	if not miss.is_empty():
		parts.push_back([[_head("추천 상품 · 스테이지 %s 권장 스펙에 없는 것" % Store.STAGE_TAG[shop_ctx], ALARM)], miss.map(func(id): return _item_row(id, true) if Meta.ITEMS.has(id) else _gun_row(id, true))])
	var items: Array = Meta.ITEM_ORDER.map(func(id): return _item_row(id, miss.has(id)))
	var have := int(Store.save.items.ivory); var can: int = have if Store.ivory_lock == null else mini(have, Store.ivory_lock)
	var ib := [["1개 팔기", func() -> void: shop_msg.text = Meta.sell_ivory(1); shop_flash = "ivory"; render_shop(), can < 1]]
	if can > 1: ib.push_back(["모두 팔기 · " + Store.won(Meta.ivory_price() * can), func() -> void: shop_msg.text = Meta.sell_ivory(can); shop_flash = "ivory"; render_shop()])
	items.push_back(_shop_tag("ivory", _row("상아", "팔기", "스테이지 3의 코끼리를 잡으면 얻습니다(다시 하기에서는 안 나옴). 1개에 " + Store.won(Meta.ivory_price()) + "에 삽니다.", "%d개 가지고 있음" % have if have > 0 else "없음", "1개 " + Store.won(Meta.ivory_price()), ib, have > 0)))
	parts.push_back([[_head("아이템 · 다 쓸 때까지 가지고 다닙니다")], items])
	var gh: Array = [_head("무기 대여 · 장난감 방에서는 장난감 총만 씁니다" if toy else ("무기 대여 · 이번 스테이지 동안" if mid else "무기 대여 · 다음 스테이지 한 번"))]
	if toy: gh.push_back(lbl("대여한 무기는 여기서 반납되지 않고 다음에 다른 스테이지에서 씁니다", f_body, 13, INK, true))
	parts.push_back([gh, Weapons.carried().map(func(id): return _gun_row(id, miss.has(id)))])   # (a prize gun, once it is yours: no rent, its rounds mid-stage)
	_shop_lay(parts)

# ================= the weapon layout =================
func _build_loadout() -> void:
	var s := sheet("loadout", "무기 편성 · 1-7번 키에 놓을 총", "YRD-LOAD", 620.0); lo_list = s[1]; lo_msg = s[3]
	var b := btn("완료", "primary", close_loadout); b.set_meta("first", true)
	var r := btn("무기 대여", "ghost", func() -> void: shop_ctx = sel; open_sub("shop")); s[0].set_meta("rent", r)
	var c := btn("총기 커스텀", "ghost", func() -> void: open_sub("custom")); s[0].set_meta("cu", c)
	s[2].add_child(b); s[2].add_child(r); s[2].add_child(c); s[2].move_child(b, 0); s[2].move_child(r, 1); s[2].move_child(c, 2)
	# its two pages (1.76.0): tabs under the title, over the list (they stay as it scrolls); not in a fight (_lo_page)
	var v: Control = (s[0].get_meta("panel") as Control).get_child(0); var tabs := hbox(6); v.add_child(tabs); v.move_child(tabs, 1); s[0].set_meta("tabs", tabs)
	for t: Array in [["gun", "총 · 1-7번"], ["toy", "장난감 방 · 1-9번"]]:
		var tb := btn(t[1], "ghost", _lo_tab_to.bind(str(t[0]))); tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tb.set_meta("tab", t[0]); tabs.add_child(tb)

## the weapon layout's other page: the list fades in on it (as the codex's do), the one picked on the shelf put back
func _lo_tab_to(t: String) -> void:
	if lo_tab == t: return
	lo_tab = t; toy_pick = ""; _opening = true; render_loadout(); _opening = false   # (the new page from its top: _hold_scroll)
	(lo_list.get_parent() as ScrollContainer).scroll_vertical = 0
	if not calm and lo_list.is_inside_tree(): lo_list.modulate.a = 0.0; lo_list.create_tween().tween_property(lo_list, "modulate:a", 1.0, 0.16).set_ease(Tween.EASE_OUT)
## a tab's look: the page open in the console's amber, as btn's primary; the other plain, as its ghost
func _tab_look(b: Button, on: bool) -> void:
	var src := btn("", "primary" if on else "ghost")
	for st in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(st, src.get_theme_stylebox(st))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(c, src.get_theme_color(c))
	b.add_theme_font_override("font", f_title if on else f_bold); b.add_theme_font_size_override("font_size", 17 if on else 15); src.free()

## the weapon layout closed (its 완료, Esc, the phone's back button: all come here): in a fight, not with no gun at all in it
func close_loadout() -> void:
	if in_stage and game.layout().all(func(x): return x == null): lo_msg.text = "싸우는 중에는 무기를 하나 이상 넣어야 합니다"; return
	close_sub()

## back from the screen on top (Esc, the phone's back button): the weapon layout through its own check
func back() -> void:
	if cur == "loadout": close_loadout()
	elif cur == "account": close_account()
	else: close_sub()

## the weapon order changed in the pause or on the loadout screen: the number keys follow at once, the gun in hand stays in hand
func _relayout() -> void:
	if not in_stage: return
	guns.loadout = game.layout(); guns.slots = guns.loadout.filter(func(x): return x != null); guns.none = guns.slots.is_empty() or game.seated()
func _move_gun(id: String, step: int, toys: bool, again: Callable) -> void:
	if Meta.move_gun(id, step, toys): Snd.play("reload0")
	_relayout(); again.call()
## (across: left and right arrows, for things laid out in a row as the toy shelf's). [the one back, the one on]
func _arrows(row: HBoxContainer, up: Callable, down: Callable, can_up: bool, can_down: bool, across := false) -> Array:
	var u := btn("◀" if across else "▲", "small", up); u.disabled = not can_up; u.tooltip_text = "앞 번호로"; row.add_child(u)
	var d := btn("▶" if across else "▼", "small", down); d.disabled = not can_down; d.tooltip_text = "뒤 번호로"; row.add_child(d)
	return [u, d]
## the guns in your hands in key order, each with arrows to move it (the pause; the toy room's nine toy guns there)
func _gun_order(into: VBoxContainer, again: Callable) -> void:
	var toys: bool = Store.is_toy(game.stage); var lay: Array = guns.loadout; var held := lay.filter(func(x): return x != null)
	into.add_child(_head("무기 순서 · 숫자 키 %d-%d번" % [1, lay.size()]))
	for i in lay.size():
		var id = lay[i]
		if id == null: continue
		var row := hbox(8); into.add_child(row); var at := held.find(id)
		var k := lbl(str(i + 1), f_mono, 15, SODIUM); k.custom_minimum_size = Vector2(22, 0); row.add_child(k)
		var nm := lbl(Toys.NAMES[id] if toys else Weapons.LIST[id].name + " " + Weapons.LIST[id].model, f_body, 14, INK); nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(nm)
		_arrows(row, func() -> void: _move_gun(id, -1, toys, again), func() -> void: _move_gun(id, 1, toys, again),
			Meta.can_move_toy(id, -1) if toys else at > 0, Meta.can_move_toy(id, 1) if toys else at < held.size() - 1)

## The weapon layout has two pages outside a fight (1.76.0, the owner's: "무기 편성에서 직접 딱총,고무줄개틀링건 등 순서를
## 조정하고 바꿀 수 있게 해"): "gun", the guns on keys 1-7 for every stage but the toy room; "toy", the toy room's nine toy guns
## on 1-9, an order of their own (Store.toys). It opens on the toy room's for the toy room (picked on the 메인메뉴's map, its
## briefing, its result sheet: open_sub), on the guns' elsewhere; in a fight only that fight's page is there (_lo_page)
var lo_tab := "gun"
var toy_pick := ""   # the toy picked up on the shelf, to change places with the next one pressed ("": none)
var toy_flash: Array = []   # the toys that have just changed places: they flash as the shelf is drawn again
func _lo_page() -> String:
	if in_stage: return "toy" if Store.is_toy(game.stage) else "gun"
	return lo_tab
## the weapon layout opened from this screen for the toy room: it picked on the 메인메뉴, or its briefing or result sheet
## (toy_shop, once this screen is on the stack)
func _toy_side(from: String) -> bool:
	return toy_shop() or (from == "menu" and Store.is_toy(sel))

## the toy room's nine toys on the toy shop's shelf, each in its package in key order (its picture from the side under the
## bubble, its name, its key on the sticker). 1.76.0 (the owner's): any toy on any key, set straight here; until 1.75.0 the
## weapon layout's toys came first and an arrow moved a toy only among its own kind, so the dart pistol stayed on 1. A press
## picks a toy up (it stands forward, edged in yellow, 선택 on its tape), a press on another changes the two over (both
## flash, the click of the arrows), a press on it again puts it back; the arrows under one move it a place. From a key or a
## pad the focus stays on the toy pressed (title_keyed): a finger's tap leaves no ring
func _toy_shelf(into: VBoxContainer, again: Callable) -> void:
	var lay: Array = Store.toys()
	if not lay.has(toy_pick): toy_pick = ""
	into.add_child(_head("장난감 진열대 · 1-%d번 차례 · 1번을 처음 듭니다" % lay.size()))
	into.add_child(lbl(("고른 장난감 · %s · 바꿀 자리의 장난감을 누르세요" % Toys.NAMES[toy_pick]) if toy_pick != "" else "장난감을 누르고 다른 장난감을 누르면 두 자리가 바뀝니다 · 화살표는 한 칸씩", f_body, 13, SODIUM if toy_pick != "" else INK, true))
	var flow := HFlowContainer.new(); flow.add_theme_constant_override("h_separation", 8); flow.add_theme_constant_override("v_separation", 10); flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL; into.add_child(flow)
	for i in lay.size():
		var id: String = lay[i]
		var cell := VBoxContainer.new(); cell.add_theme_constant_override("separation", 2); flow.add_child(cell)
		var pk := _pack(Vector2(136, 116), func(c: Button) -> void:
			ToyKit.pack(c, c.size, Toys.NAMES[id], Color(str(ToyKit.BRICKS[i % 5])).lightened(0.4), "", toy_pick == id, c.is_hovered() or c.has_focus(), false, func(r: Rect2) -> void: ToyKit.gun(c, id, r.grow(-2.0)), 0.0, str(i + 1)),
			func() -> void: _toy_press(id, again))
		pk.set_meta("toy", id); pk.set_meta("part", "pack"); pk.tooltip_text = Toys.NAMES[id]; cell.add_child(pk)
		if toy_flash.has(id):
			pk.modulate = Color(1.7, 1.7, 1.7)
			if is_inside_tree(): pk.create_tween().set_ignore_time_scale(true).tween_property(pk, "modulate", Color.WHITE, ROW_FLASH).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			else: pk.modulate = Color.WHITE
		var row := hbox(6); row.alignment = BoxContainer.ALIGNMENT_CENTER; cell.add_child(row)
		var ar: Array = _arrows(row, func() -> void: _toy_step(id, -1, again), func() -> void: _toy_step(id, 1, again), Meta.can_move_toy(id, -1), Meta.can_move_toy(id, 1), true)
		for k in 2: (ar[k] as Button).set_meta("toy", id); (ar[k] as Button).set_meta("part", ["back", "on"][k])
	toy_flash = []
	into.add_child(lbl("장난감 방에서는 아홉 자루를 모두 듭니다 · 다른 스테이지의 총 편성과는 따로입니다", f_body, 12, STEEL, true))
## a toy's package pressed: picked up, put back, or changed over with the one picked
func _toy_press(id: String, again: Callable) -> void:
	if toy_pick == "": toy_pick = id
	elif toy_pick == id: toy_pick = ""
	else:
		if Meta.swap_toys(toy_pick, id): Snd.play("reload0"); toy_flash = [toy_pick, id]; _relayout()
		toy_pick = ""
	again.call(); _toy_focus(id, "pack")
## an arrow under a toy: it moves a place (the others' picked one stays picked)
func _toy_step(id: String, step: int, again: Callable) -> void:
	if Meta.move_toy(id, step): Snd.play("reload0"); toy_flash = [id]
	_relayout(); again.call(); _toy_focus(id, "back" if step < 0 else "on")
## after a key's or a pad's press on the shelf: the focus on the same toy's package or arrow, drawn again (an arrow at the end
## of the shelf, shut now: its package)
func _toy_focus(id: String, part: String) -> void:
	if not title_keyed or lo_list == null: return
	var pack: Button = null
	for c in lo_list.find_children("*", "Button", true, false):
		if str(c.get_meta("toy", "")) != id: continue
		if str(c.get_meta("part", "")) == part and not (c as Button).disabled: (c as Button).grab_focus(); return
		if str(c.get_meta("part", "")) == "pack": pack = c
	if pack != null: pack.grab_focus()

func render_loadout() -> void:
	_hold_scroll(lo_list); clear(lo_list); var page := _lo_page()
	(screens.loadout.get_meta("cu") as Button).visible = not in_stage and page == "gun"
	(screens.loadout.get_meta("rent") as Button).visible = page == "gun" and not in_stage   # (no toy is rented, and nothing in a fight: 1.76.0)
	(screens.loadout.get_meta("title") as Label).text = "무기 편성 · 장난감 방 1-9번" if page == "toy" else "무기 편성 · 1-7번 키에 놓을 총"
	var tabs: Control = screens.loadout.get_meta("tabs"); tabs.visible = not in_stage   # (the two pages: the guns, and the toy room's toys)
	for tb in tabs.get_children(): _tab_look(tb, str(tb.get_meta("tab")) == page)
	if page == "toy":   # the toy room hands you all nine toy guns: only their order (keys 1-9) is yours to set
		_toy_shelf(lo_list, render_loadout); return
	for i in 7:
		var cur_id = Store.save.loadout[i]; var row := hbox(10); lo_list.add_child(row)
		var k := lbl(str(i + 1), f_mono, 16, SODIUM); k.custom_minimum_size = Vector2(22, 0); row.add_child(k)
		var ob := OptionButton.new(); ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ob.custom_minimum_size = Vector2(0, 44); ob.add_theme_font_override("font", f_body); ob.add_theme_font_size_override("font_size", 14); _list_font(ob); row.add_child(ob)
		ob.add_item("비어 있음"); ob.set_item_metadata(0, null); var pick := 0
		for id in Weapons.carried() + ([cur_id] if (Weapons.PRIZE.has(cur_id) and not Weapons.carried().has(cur_id)) else []):   # (a prize gun once it is yours: 응애's laser rifle, 1.54.0)
			var ok := Store.gun_available(id)
			if not ok and id != cur_id: continue
			var W: Dictionary = Weapons.LIST[id]; var at: int = Store.save.loadout.find(id); var mv := " (%d번에서 옮기기)" % (at + 1) if (at >= 0 and at != i) else ""
			ob.add_item(W.name + " " + W.model + ((" (없음)" if Weapons.PRIZE.has(id) else " (대여 필요)") if not ok else (" · 보유" + mv if Store.save.owned.has(id) else mv))); ob.set_item_metadata(ob.item_count - 1, id)
			if id == cur_id: pick = ob.item_count - 1
		ob.select(pick)
		ob.item_selected.connect(func(ix: int) -> void:
			Meta.set_slot(i, ob.get_item_metadata(ix)); _relayout(); render_loadout())
		var note := "" if cur_id == null else ("이번에는 빈 칸" if not Store.gun_available(cur_id) else ("무료" if cur_id == "pistol" else ("개발자 모드" if Store.settings.dev else ("보유" if Store.save.owned.has(cur_id) else "대여 중"))))
		var nl := lbl(note, f_mono, 11, STEEL); nl.custom_minimum_size = Vector2(84, 0); row.add_child(nl)
		_arrows(row, func() -> void: Meta.swap_slots(i, i - 1); Snd.play("reload0"); _relayout(); render_loadout(),
			func() -> void: Meta.swap_slots(i, i + 1); Snd.play("reload0"); _relayout(); render_loadout(), i > 0, i < 6)
	var ready := []
	for i in 7:
		var id = Store.save.loadout[i]
		if id != null and Store.gun_available(id): ready.push_back("%d %s" % [i + 1, Weapons.LIST[id].short])
	lo_sum = lbl("출동하면 쓸 무기 · " + " · ".join(ready) if not ready.is_empty() else "넣은 무기가 없습니다 · 무기를 하나 이상 넣어야 출동할 수 있습니다", f_body, 13, INK if not ready.is_empty() else ALARM, true)
	lo_list.add_child(lo_sum)
	if not in_stage: lo_list.add_child(lbl("장난감 방(스테이지 5)은 이 편성을 쓰지 않습니다 · 위의 장난감 방 1-9번을 누르면 따로 정합니다", f_body, 12, STEEL, true))

# ================= gun customisation =================
func _build_custom() -> void:
	var s := sheet("custom", "총기 커스텀 · 부착물과 색", "YRD-GUN", 620.0); cu_body = s[1]
	var b := btn("완료", "primary", close_sub); b.set_meta("first", true); var r := btn("이 총 기본으로", "ghost", func() -> void: Custom.reset(cu_gun); render_custom())
	s[2].add_child(b); s[2].add_child(r); s[2].move_child(b, 0); s[2].move_child(r, 1)

func _option(items: Array, picked: int, cb: Callable) -> OptionButton:
	var ob := OptionButton.new(); ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ob.custom_minimum_size = Vector2(0, 44); ob.add_theme_font_override("font", f_body); ob.add_theme_font_size_override("font_size", 14)
	_list_font(ob)
	for t in items: ob.add_item(t)
	ob.select(picked); ob.item_selected.connect(cb); return ob

## a drop-down's list of choices in the game's own font: the list is a window of its own, which takes no font from the button,
## and on the web (no system fonts behind Godot's own) its Korean came out as boxes
func _list_font(ob: OptionButton) -> void:
	var pm := ob.get_popup(); pm.add_theme_font_override("font", f_body); pm.add_theme_font_size_override("font_size", 15)

func render_custom() -> void:
	clear(cu_body)
	var ids: Array = law_ui.fitted_guns()   # (the eight; and 응애's laser rifle while the elf's scope can go on it, or sits on it)
	if not ids.has(cu_gun): cu_gun = "pistol"
	var names: Array = ids.map(func(id): return Weapons.LIST[id].name + " " + Weapons.LIST[id].model)
	cu_body.add_child(_option(names, ids.find(cu_gun), func(ix: int) -> void: cu_gun = ids[ix]; render_custom()))
	law_ui.scope_row(cu_body)   # (천리안 조준경, once it is yours: LawUi, 1.101.0)
	var set := Custom.setup(cu_gun)
	for slot in Custom.SLOTS:
		var P: Dictionary = Custom.PARTS[slot]; var fit: Array = P.list.filter(func(p): return Custom.fits(cu_gun, slot, p.id))
		var row := hbox(10); cu_body.add_child(row); var k := lbl(P.name, f_bold, 14, SODIUM); k.custom_minimum_size = Vector2(60, 0); row.add_child(k)
		var col := vbox(2); row.add_child(col)
		if slot == "sight" and set.sight == "far": law_ui.scope_slot(col); continue
		if fit.size() < 2: col.add_child(lbl("이 총에는 달 수 없습니다", f_body, 13, STEEL)); continue
		var ix := 0
		for i in fit.size():
			if fit[i].id == set[slot]: ix = i
		col.add_child(_option(fit.map(func(p): return p.name), ix, func(j: int) -> void: Custom.set_part(cu_gun, slot, fit[j].id); render_custom()))
		col.add_child(lbl(fit[ix].desc, f_body, 12, STEEL, true))
	var prow := hbox(10); cu_body.add_child(prow); var pk := lbl("색", f_bold, 14, SODIUM); pk.custom_minimum_size = Vector2(60, 0); prow.add_child(pk)
	prow.add_child(_option(Custom.PAINTS.map(func(p): return p.name), Custom.paint_index(set.paint), func(j: int) -> void: Custom.set_part(cu_gun, "paint", Custom.PAINTS[j].id); render_custom()))
	# the aim's mark once you aim down the sights: one colour for every gun, not this gun's own
	var arow := hbox(10); cu_body.add_child(arow); var ak := lbl("정조준\n조준선", f_bold, 14, SODIUM); ak.custom_minimum_size = Vector2(60, 0); arow.add_child(ak)
	var aj := 0
	for i in ADS_COL.size():
		if ADS_COL[i][0] == str(Store.settings.get("adsColor", ADS_COL[0][0])): aj = i
	var acol := vbox(2); acol.size_flags_horizontal = Control.SIZE_EXPAND_FILL; arow.add_child(acol); var apick := hbox(8); acol.add_child(apick)
	var sw := ColorRect.new(); sw.color = Color(str(ADS_COL[aj][0])); sw.custom_minimum_size = Vector2(26, 26); sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER; sw.name = "AdsSwatch"; apick.add_child(sw)
	var aob := _option(ADS_COL.map(func(c): return c[1]), aj, func(j: int) -> void: Store.settings.adsColor = ADS_COL[j][0]; Store.persist_settings(); render_custom())
	aob.name = "AdsColor"; apick.add_child(aob)
	acol.add_child(lbl("모든 총에 같이 적용 · 정조준하면 화면 가운데 나오는 점(저격총은 조준경의 십자선)의 색", f_body, 12, STEEL, true))
	var W := Custom.weapon(cu_gun); var B: Dictionary = Weapons.LIST[cu_gun]
	var line := func(name: String, key: String, fmt: String, scale_: float) -> String:
		var a := float(B.get(key, 7.0)) * scale_; var b := float(W.get(key, 7.0)) * scale_
		return name + " " + (fmt % b) + ("" if absf(a - b) < 1e-9 else " (기본 " + (fmt % a) + ")")
	cu_body.add_child(lbl(" · ".join([line.call("데미지", "dmg", "%.1f", 1.0), line.call("반동", "recoil", "%.1f", 1000.0), line.call("퍼짐", "spread", "%.1f", 1000.0), line.call("정조준 퍼짐", "adsSpread", "%.1f", 1000.0), line.call("정조준 속도", "adsSpeed", "%.1f", 1.0)]), f_mono, 11, INK, true))
	on_settings.call()   # the gun in your hands is repainted

# ================= the codex =================
func _build_codex() -> void:
	var s := sheet("codex", "도감 · 무기와 적의 모든 수치", "CODEX", 1060.0); cx_list = s[1]
	(cx_list.get_parent() as ScrollContainer).follow_focus = true   # (a button given the focus by the arrows or a pad, a card's 자세히 보기 far down: scrolled into sight)
	var b := btn("돌아가기", "primary", close_sub); b.set_meta("first", true); s[2].add_child(b); s[2].move_child(b, 0); boss_ui.build()

func _bar_row(name: String, value: String, frac: float) -> Control:
	var h := hbox(8); var n := lbl(name, f_mono, 11, STEEL); n.custom_minimum_size = Vector2(56, 0); h.add_child(n)
	var pb := ProgressBar.new(); pb.custom_minimum_size = Vector2(0, 8); pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER; pb.show_percentage = false; pb.max_value = 1.0; pb.value = clampf(frac, 0.02, 1.0)
	pb.add_theme_stylebox_override("background", _box(Color(NIGHT, 0.8), LINE, 0, 0)); pb.add_theme_stylebox_override("fill", _box(SODIUM, SODIUM, 0, 0)); h.add_child(pb)
	var v := lbl(value, f_mono, 11, INK); v.custom_minimum_size = Vector2(92, 0); v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; h.add_child(v)
	return h

var cx_st := "all"   # the enemy book's stage filter
## a card in the books: the name (and a boss badge, the stages), the line under it, the price, the numbers with bars, a note
func _cx_card(c: Dictionary, stages: bool) -> Control:
	var locked: bool = c.get("locked", false); var boss: int = int(c.get("boss", 0))
	var border := Color(STEEL, 0.25) if locked else (Color(ALARM, 0.55) if boss == 1 else (Color(SODIUM, 0.55) if boss == 2 else (Color(SODIUM, 0.45) if c.get("own", false) else LINE)))
	var bg := Color(ALARM, 0.05) if boss == 1 and not locked else (Color(SODIUM, 0.04) if boss == 2 and not locked else Color(INK, 0.015 if locked else 0.03))
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", _box(bg, border, 1, 12)); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := vbox(7); p.add_child(v)
	var top := HFlowContainer.new(); top.add_theme_constant_override("h_separation", 8); v.add_child(top)
	top.add_child(lbl("???" if locked else str(c.name), f_title, 21, STEEL if locked else INK))
	if boss > 0 and not locked:
		var bd := lbl("보스" if boss == 1 else "중간보스", f_mono, 10, Color.WHITE if boss == 1 else NIGHT); var bp := PanelContainer.new(); bp.add_theme_stylebox_override("panel", _box(ALARM if boss == 1 else SODIUM, ALARM if boss == 1 else SODIUM, 0, 2)); bp.add_child(bd); bp.size_flags_vertical = Control.SIZE_SHRINK_CENTER; top.add_child(bp)
	if stages:
		for st in c.st:
			var sp := PanelContainer.new(); sp.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), LINE, 1, 2)); sp.add_child(lbl(str(st), f_mono, 10, INK)); sp.size_flags_vertical = Control.SIZE_SHRINK_CENTER; top.add_child(sp)
	if locked:
		var tags: Array = c.st
		v.add_child(lbl("스테이지 " + " · ".join(tags) + (" 중 하나를" if tags.size() > 1 else Codex.eul(str(tags[0]))) + " 깨면 열립니다", f_body, 12, STEEL, true)); return p
	if str(c.get("sub", "")) != "": v.add_child(lbl(str(c.sub), f_body, 12, STEEL, true))
	if str(c.get("tag", "")) != "": v.add_child(lbl(str(c.tag), f_mono, 11, SODIUM, true))
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 5); v.add_child(g)
	for r: Array in c.rows:
		var dt := lbl(str(r[0]), f_mono, 11, STEEL); dt.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; g.add_child(dt)
		var dd := vbox(4); dd.size_flags_horizontal = Control.SIZE_EXPAND_FILL; dd.add_child(lbl(str(r[1]), f_body, 13, Color("d9dee8"), true))
		if r.size() > 2:
			var bar := Control.new(); bar.custom_minimum_size = Vector2(0, 4); var fr := clampf(float(r[2]), 0.03, 1.0)
			bar.draw.connect(func() -> void: bar.draw_rect(Rect2(Vector2.ZERO, bar.size), Color(INK, 0.12)); bar.draw_rect(Rect2(0, 0, bar.size.x * fr, bar.size.y), SODIUM)); dd.add_child(bar)
		g.add_child(dd)
	if str(c.get("note", "")) != "": v.add_child(lbl(str(c.note), f_body, 12, STEEL, true))
	if str(c.get("more", "")) != "": v.add_child(boss_ui.opener(str(c.more)))
	return p

## the book drawn again (a tab or a stage of it pressed), or back in it from a boss's page: the focus on that same button (다음
## 버전; it went with the buttons there had been, and no arrow and no pad could go on from it), its ring only after a key or a pad
func _codex_focus(key: String) -> void:
	if cur != "codex" or (is_touch and not key_mode): return
	for b: Button in cx_list.find_children("*", "Button", true, false):
		if str(b.get_meta("cx", "")) == key: b.grab_focus(not title_keyed); return
func render_codex() -> void:
	var fo := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if fo != null and fo.has_meta("cx") and cx_list.is_ancestor_of(fo): _codex_focus.call_deferred(str(fo.get_meta("cx")))
	_hold_scroll(cx_list); clear(cx_list); cx_drawn = size
	var every := Codex.foes(); var open_n := every.filter(func(e): return Codex.seen(e.st)).size()
	var tabs := hbox(4); cx_list.add_child(tabs)
	for t in [["gun", "총기도감"], ["enemy", "적 도감 %d/%d" % [open_n, every.size()]]]:
		var b := btn(t[1], "primary" if cx_tab == t[0] else "ghost", func() -> void: cx_tab = t[0]; render_codex()); b.set_meta("cx", t[0]); b.add_theme_font_override("font", f_title); b.add_theme_font_size_override("font_size", 20); tabs.add_child(b)
	var cols := maxi(1, int((minf(1060.0, size.x - 16.0) - 32.0 + 10.0) / 320.0))
	if cx_tab == "enemy":
		var chips := HFlowContainer.new(); chips.add_theme_constant_override("h_separation", 6); chips.add_theme_constant_override("v_separation", 6); cx_list.add_child(chips)
		for ch in Codex.CHIPS:
			var cb := btn(ch[1] if ch[0] == "all" else "스테이지 " + str(ch[1]), "primary" if cx_st == ch[0] else "small", func() -> void: cx_st = ch[0]; render_codex())
			cb.set_meta("cx", "st " + str(ch[0])); cb.add_theme_font_override("font", f_mono); cb.add_theme_font_size_override("font_size", 12); chips.add_child(cb)
	var grid := GridContainer.new(); grid.columns = cols; grid.add_theme_constant_override("h_separation", 10); grid.add_theme_constant_override("v_separation", 10); cx_list.add_child(grid)
	if cx_tab == "gun":
		for c: Dictionary in Codex.guns(): grid.add_child(_cx_card(c, false))
		cx_list.add_child(lbl(Codex.INFO_GUN, f_body, 12, STEEL, true)); return
	for e: Dictionary in every:
		if cx_st != "all" and not (e.st as Array).has(cx_st): continue
		if not Codex.seen(e.st): grid.add_child(_cx_card({"locked": true, "st": e.st}, true)); continue
		var rows := [["체력", e.hp], ["이동속도", e.speed], ["무장", e.arms], ["데미지", e.dmg], ["특징", e.trait], ["스킬", e.skill]]
		if e.has("pay"): rows.push_back(["처치 보상", Store.won(int(e.pay) * Store.PAY)])   # (twice the browser game's, as every income here)
		elif e.has("reward"): rows.push_back(["처치 보상", str(e.reward)])   # (6-A: shards to the whole party, not money)
		grid.add_child(_cx_card({"name": e.name, "st": e.st, "boss": e.get("boss", 0), "rows": rows, "more": e.get("more", "")}, true))
	cx_list.add_child(lbl(Codex.INFO_FOE, f_body, 12, STEEL, true))

# ================= the tower's alchemy workshop (6-A's spoils) =================
func _build_workshop() -> void:
	var s := sheet("workshop", "마탑 연금술 공방 · 토벌 보상", "WORKSHOP", 860.0); ws_list = s[1]; ws_msg = s[3]
	var b := btn("돌아가기", "primary", close_sub); b.set_meta("first", true); s[2].add_child(b); s[2].move_child(b, 0)

## a card in the workshop: its title (gold once yours), what it is, and its buttons
func _ws_card(title: String, sub: String, text: String, have: bool, buttons: Array) -> Control:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", _box(Color("f2c14e", 0.06) if have else Color(INK, 0.03), Color("f2c14e", 0.6) if have else LINE, 1, 10)); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := vbox(5); p.add_child(v)
	var top := HFlowContainer.new(); top.add_theme_constant_override("h_separation", 8); v.add_child(top)
	top.add_child(lbl(title, f_title, 18, Color("f2c14e") if have else INK))
	if sub != "": top.add_child(lbl(sub, f_mono, 11, STEEL))
	v.add_child(lbl(text, f_body, 12, Color("d9dee8"), true))
	if not buttons.is_empty():
		var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 6); v.add_child(row)
		for b: Control in buttons: row.add_child(b)
	return p

func _ws_cost(what: String) -> String:
	var c: Dictionary = RaidLoot.CRAFT[what]; var parts: Array = []
	for k: String in RaidLoot.MATS:
		if int(c.get(k, 0)) > 0: parts.push_back("%s %d" % [str(RaidLoot.MAT_SHORT[k]), int(c[k])])
	if int(c.get("coins", 0)) > 0: parts.push_back("주화 %s" % Store.won(int(c.coins)).trim_suffix("원"))
	return " + ".join(PackedStringArray(parts))

func _ws_done(msg: String, snd := "rd_craft") -> void:
	Store.persist(); Snd.play(snd); render_workshop(); ws_msg.text = msg

func render_workshop() -> void:
	_hold_scroll(ws_list); clear(ws_list)
	var d := RaidLoot.data()
	# what is kept: the three materials and the coins
	var bag := HFlowContainer.new(); bag.add_theme_constant_override("h_separation", 16); bag.add_theme_constant_override("v_separation", 6); ws_list.add_child(bag)
	for k: String in RaidLoot.MATS: bag.add_child(lbl("%s %d" % [str(RaidLoot.MAT_NAME[k]), int(d.mat[k])], f_bold, 15, Color(str(RaidLoot.MAT_COL[k]))))
	bag.add_child(lbl("%s %d" % [RaidLoot.COIN_NAME, int(d.coins)], f_bold, 15, Color("f2c14e")))
	var rec: Array = []
	for k: String in RaidLoot.DIFF_ORDER:
		var r := ModeRaid.best_rank(k); var t := int(Store.save.best.get(RaidLoot.time_key(k), 0))
		rec.push_back("%s %s" % [str(RaidLoot.DIFF[k].name), ("최고 " + r + " · " + Store.fmt_time(t)) if r != "" else ("잠김" if not RaidLoot.diff_open(k) else "—")])
	ws_list.add_child(lbl("토벌 %d번 · %s · 소재와 주화는 6-A 타락한 마탑 토벌전을 이길 때마다, 등급에 따라" % [int(d.runs), " · ".join(PackedStringArray(rec))], f_body, 12, STEEL, true))
	# the legendary relics: had, or made for sure
	ws_list.add_child(_head("전설 룬 유물 · 토벌전에서만 · 룬 제단의 슬롯에 파편 없이 (가진 것은 그 종족 동료가 지니고 출전)", SODIUM))
	for id: String in RaidLoot.RELICS:
		var q: Dictionary = RaidLoot.RELICS[id]; var have := RaidLoot.has_relic(id); var bs: Array = []
		if have and str(q.race) == "":   # the ward: which of the party carries it into the raid
			for r: String in Races.ORDER:
				var b := btn(str(Races.R[r].name) + ("가 지님" if str(d.ward) == r else ""), "primary" if str(d.ward) == r else "small", func() -> void: d.ward = r; _ws_done("흑요석 결계 성물은 %s 동료가 지니고 출전합니다" % str(Races.R[r].name), "rm_shard"))
				b.set_meta("ward", r); bs.push_back(b)
		elif not have:
			var b := btn("확정 연성 · " + _ws_cost("relic"), "ghost", func() -> void:
				if RaidLoot.craft_relic(id): _ws_done(Races.josa(str(q.name), "을를") + " 연성했습니다"))
			b.disabled = not RaidLoot.can_pay("relic"); b.set_meta("craft", id); bs.push_back(b)
		var who := "전 종족 공용" if str(q.race) == "" else str(Races.R[str(q.race)].name) + " 전용"
		ws_list.add_child(_ws_card(str(q.name) + (" · 보유" if have else ""), "슬롯 %s · %s" % [str(q.slot).to_upper(), who], str(q.text), have, bs))
	# the mythic skins: worn or not, smelted for sure, or taken from a choice box
	ws_list.add_child(_head("신화 무기 스킨 · 모든 종족 전투에서 · 겉모습만 바뀜" + ("  ·  선택 상자 %d개" % int(d.boxes) if int(d.boxes) > 0 else ""), SODIUM))
	for id: String in RaidLoot.SKINS:
		var q: Dictionary = RaidLoot.LOOKS[id]; var have := RaidLoot.has_look(id); var bs: Array = []
		if have:
			var on := RaidLoot.wearing(id)
			var b := btn("착용 중 (누르면 벗음)" if on else "착용하기", "primary" if on else "ghost", func() -> void: RaidLoot.wear(id, not on); _ws_done("%s · %s" % [str(q.name), "벗었습니다" if on else "착용했습니다"], "rm_shard"))
			b.set_meta("wear", id); bs.push_back(b)
		else:
			var b := btn("제련 · " + _ws_cost("skin"), "ghost", func() -> void:
				if RaidLoot.craft_skin(id): _ws_done(Races.josa(str(q.name), "을를") + " 제련했습니다"))
			b.disabled = not RaidLoot.can_pay("skin"); b.set_meta("craft", id); bs.push_back(b)
			if int(d.boxes) > 0:
				var bx := btn("선택 상자에서 받기", "primary", func() -> void:
					if RaidLoot.craft_skin(id, true): _ws_done("선택 상자에서 " + Races.josa(str(q.name), "을를") + " 받았습니다", "rd_box"))
				bx.set_meta("box", id); bs.push_back(bx)
		ws_list.add_child(_ws_card(str(q.name) + (" · 보유" if have else ""), str(Races.R[str(q.race)].weapon), str(q.text), have, bs))
	# the other looks: had by deeds
	ws_list.add_child(_head("업적 외형", SODIUM))
	for id: String in ["vfx_eclipse", "frame_obsidian", "charm_mace"]:
		var q: Dictionary = RaidLoot.LOOKS[id]; var have := RaidLoot.has_look(id); var bs: Array = []
		if have:
			var on := RaidLoot.wearing(id)
			var b := btn("켜짐 (누르면 끔)" if on else "켜기", "primary" if on else "ghost", func() -> void: RaidLoot.wear(id, not on); _ws_done("%s · %s" % [str(q.name), "껐습니다" if on else "켰습니다"], "rm_shard"))
			b.set_meta("wear", id); bs.push_back(b)
		ws_list.add_child(_ws_card(str(q.name) + (" · 보유" if have else ""), "" if have else "얻는 법 · " + str(RaidLoot.FEATS[id]), str(q.text), have, bs))
	# the titles
	ws_list.add_child(_head("칭호 · 메인 메뉴 윗줄에 보입니다", SODIUM))
	var tr := HFlowContainer.new(); tr.add_theme_constant_override("h_separation", 8); tr.add_theme_constant_override("v_separation", 6); ws_list.add_child(tr)
	for id: String in RaidLoot.TITLES:
		var have := (d.titles as Array).has(id); var on := str(d.title) == id
		var b := btn("「%s」%s" % [str(RaidLoot.TITLES[id]), (" · 다는 중" if on else "") if have else (" · " + ("S 등급 첫 달성" if id == "eclipse_breaker" else "심연 난이도 S 등급"))], "primary" if on else "ghost", func() -> void: d.title = "" if on else id; _ws_done("칭호를 바꿨습니다", "rm_shard"))
		b.disabled = not have; b.set_meta("title", id); tr.add_child(b)
	ws_list.add_child(lbl("소재 · 확정 소재는 등급마다(S 심장 2·사슬 파편 4·유황 15, A 1·3·10, B 0·2·6, C 유황 4), 악몽은 1.5배 · 유물은 파티원마다 자기 종족 것을 S 35%·A 18%·B 8%·C 2%(악몽 +15%p)로, S는 하나 확정 · 이미 가진 유물은 유황 결정 10 · 명성 주화 S 500·A 350·B 220·C 120 · 저장 코드에는 담기지 않고 계정에는 함께 저장됩니다", f_body, 11, STEEL, true))

# ================= settings and saving =================
func _build_settings() -> void:
	var s := sheet("settings", "설정 · 저장", "YRD-SAVE", 620.0); set_body = s[1]; set_msg = s[3]
	var b := btn("돌아가기", "primary", close_sub); b.set_meta("first", true); s[2].add_child(b); s[2].move_child(b, 0)

func _slider(name: String, key: String, lo: float, hi: float, step: float, show: Callable) -> Control:
	var h := hbox(10); var n := lbl(name, f_body, 14, INK); n.custom_minimum_size = Vector2(96, 0); h.add_child(n)
	var sl := HSlider.new(); sl.min_value = lo; sl.max_value = hi; sl.step = step; sl.value = float(Store.settings[key]); sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sl.custom_minimum_size = Vector2(0, 44); sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(sl)
	var o := lbl(show.call(sl.value), f_mono, 13, SODIUM); o.custom_minimum_size = Vector2(40, 0); h.add_child(o)
	sl.value_changed.connect(func(v: float) -> void:
		Store.settings[key] = v; o.text = show.call(v); Store.persist_settings(); on_settings.call()
		var now := Time.get_ticks_msec() / 1000.0   # (a detent's tick as it moves, 1.74.0: no more than one in 40 ms; at its new level
		if now - _slide_at > 0.04: _slide_at = now; Snd.play("ui_slide"))   # for 음량 and 효과음, so the level is heard as it is set)
	return h
var _slide_at := -1.0

func _check(name: String, key: String, dflt := false) -> CheckBox:
	var c := CheckBox.new(); c.text = name; c.button_pressed = bool(Store.settings.get(key, dflt)); c.add_theme_font_override("font", f_body); c.add_theme_font_size_override("font_size", 14); c.custom_minimum_size = Vector2(0, 44)
	c.toggled.connect(func(on: bool) -> void: Store.settings[key] = on; Store.persist_settings(); on_settings.call())
	return c

const CROSS := [["cross", "십자"], ["circle", "원"], ["big", "큰 원"], ["dot", "점"]]
const CROSS_COL := [["ece6d8", "흰색"], ["5ed6b0", "초록"], ["ff5260", "빨강"], ["ffe14a", "노랑"], ["6fe4ff", "하늘"], ["ff8ac0", "분홍"], ["f2a33a", "주황"]]
## the aim's own mark once you aim down the sights (the dot in the middle; through the sniper's scope its fine cross), one colour
## for every gun (총기 커스텀): red as it always was, or another
const ADS_COL := [["ff4b3a", "빨강 (기본)"], ["4cff7a", "초록"], ["4fd2ff", "하늘"], ["ffe14a", "노랑"], ["ff9a2a", "주황"], ["ff6ad5", "분홍"], ["b48cff", "보라"], ["ffffff", "흰색"]]
## the 그래픽 setting: the browser game's 자동 and 프레임 우선, and (1.71.1, the owner's) each of its five levels kept fixed
## (World.GFX_FIXED), 최고 its "최고 화질" as before. Since 1.109.1 (the owner's, C-32) each says what it is meant for in place of
## "(고정)": the card it is to run smoothly on at 144 Hz (a goal of the installed game's, CLAUDE.md "그래픽의 목표"; not yet
## measured on those cards). 1.110.0 (the owner's, C-33: "프레임 우선을 모니터 주사율에 맞추게 바꿔. 그리고 자동은60hz에 맞추고. 둘다
## claude.md와 인게임내 똑같이 적어 놔야한다"): 자동 and 프레임 우선 each say the rate they go by (Main.pace) as they pick a level by
## themselves. What stands in the brackets here stands word for word in CLAUDE.md's table ("그래픽의 목표와 화질 기준"), and so does
## GFX_SAY: a check compares them (run.gd, _ladder)
const GFX := [["auto", "자동(60Hz에 맞춤)"], ["fast", "프레임 우선(모니터 주사율에 맞춤)"], ["low", "낮음(RTX 2060에서 144Hz로 원활히 실행)"],
	["medium", "보통(RTX 3060에서 144Hz로 원활히 실행)"], ["good", "높음(RTX 4060에서 144Hz로 원활히 실행)"], ["great", "매우 높음(RTX 5060에서 144Hz로 원활히 실행)"], ["high", "최고(가능한 최고의 그래픽)"]]
## (the web is drawn by a browser: its own word under the setting, so that the cards named there promise nothing about it)
const GFX_WEB := "그래픽 카드 기준은 Windows 설치판의 것입니다. 웹판은 브라우저에서 돌아서 이보다 느릴 수 있습니다. 웹판은 모니터 주사율을 알 수 없어, 프레임 우선도 60Hz에 맞추고 보통까지만 올립니다."
const GFX_SAY := "자동은 초당 60프레임, 프레임 우선은 모니터 주사율만큼의 프레임이 나오는 가장 좋은 단계를 스스로 고릅니다. 60Hz 모니터에서는 둘이 같습니다."
## the computer's own game (1.105.0, the owner's: "pc다운로드 판에 많은 노력을 기울여"): 그리는 방식, which of the two ways it is drawn in
## (Renderer; from the next start), 수직 동기화 and 프레임 제한 (Main._apply_pace)
const DRAW := [["auto", "자동"], ["fine", "고화질 (Vulkan)"], ["light", "가벼움 (OpenGL)"]]
const VSYNC := [["on", "켜기"], ["off", "끄기"], ["adaptive", "적응형"]]
const FPS_CAP := [["0", "없음"], ["30", "30"], ["60", "60"], ["75", "75"], ["120", "120"], ["144", "144"], ["165", "165"], ["240", "240"]]
const PC_NOTE := "그래픽: " + GFX_SAY + " 비치는 바닥, 가로등의 그림자, 풀은 최고를 직접 고를 때만 나옵니다 · 그리는 방식: 자동이면 낮음에서 가벼움을, 나머지에서 고화질을 씁니다 · 수직 동기화: 화면이 가로로 찢어져 보이지 않게 함. 끄면 조작이 조금 더 빨리 보입니다 · 프레임 제한: 노트북이 덜 뜨거워지고 조용해집니다"
var _pc_next: VBoxContainer = null
func _pc_rows(into: VBoxContainer) -> void:
	for row: Array in [["그리는 방식", "draw", DRAW], ["수직 동기화", "vsync", VSYNC], ["프레임 제한", "fpsCap", FPS_CAP]]:
		var r := hbox(10); r.set_meta("pc", row[1]); into.add_child(r); var l := lbl(row[0], f_body, 14, INK); l.custom_minimum_size = Vector2(96, 0); r.add_child(l)
		var items: Array = row[2]; var at := 0
		for i in items.size():
			if items[i][0] == str(Store.settings.get(row[1], items[0][0])): at = i
		r.add_child(_option(items.map(func(g): return g[1]), at, func(j: int) -> void: Store.settings[row[1]] = items[j][0]; Store.persist_settings(); on_settings.call(); _pc_say()))
		if row[1] == "draw": _pc_next = vbox(6); into.add_child(_pc_next); _pc_say()
	into.add_child(lbl(PC_NOTE, f_body, 12, STEEL, true))
## under 그리는 방식: that the next start will be drawn the other way, and the button to start again now (not in a fight)
const NEXT_SAY := {1: "다음에 켤 때부터 가벼움으로 그립니다", 2: "다음에 켤 때부터 고화질로 그립니다", -1: "이 컴퓨터에서는 가벼움이 켜지지 않아 고화질로 그리고 있습니다"}
func _pc_say() -> void:
	if _pc_next == null or not is_instance_valid(_pc_next): return
	clear(_pc_next); var n := Renderer.next(); _pc_next.visible = n != 0
	if n == 0: return
	var r := HFlowContainer.new(); r.add_theme_constant_override("h_separation", 10); r.add_theme_constant_override("v_separation", 6); _pc_next.add_child(r)
	r.add_child(lbl(NEXT_SAY[n], f_body, 13, SODIUM))
	if n > 0 and not in_stage: r.add_child(btn("지금 다시 켜기", "small", func() -> void: Store.persist(); Renderer.again(); get_tree().quit()))

## 상세 옵션: the number of health left over whoever you hit (HpBar.shows_number), over everyone's as it always was, the
## boss-class' only, or nobody's
const HP_NUM := [["all", "켜기"], ["boss", "보스급만"], ["off", "끄기"]]
## the settings, in the browser game's order (main menu and pause alike): sensitivity, volume, the mode (이지모드 or 하드모드, the
## touch screen's auto-fire switches until 1.68.0), graphics (computers), the crosshair and its colour, the FPS readout and
## invincibility (see god_row); then the 상세 옵션
func _settings_rows(into: VBoxContainer, _full: bool) -> void:
	into.add_child(_slider("터치 감도" if is_touch else "마우스 감도", "sens", 0.2, 3.0, 0.1, func(v: float) -> String: return "%.1f" % v))
	into.add_child(_slider("음량", "vol", 0.0, 1.0, 0.05, func(v: float) -> String: return str(roundi(v * 100))))
	into.add_child(_slider("음악", "music", 0.0, 1.0, 0.05, func(v: float) -> String: return str(roundi(v * 100))))   # (stage 5's music)
	into.add_child(_slider("효과음", "sfx", 0.0, 1.0, 0.05, func(v: float) -> String: return str(roundi(v * 100))))   # (1.74.0: the sounds, under 음량 as the music is)
	# the mode, chosen on the 초기화면 (1.68.0): what it turns on, and from the 메인메뉴's settings the way back there to change it.
	# 1.70.0 (the owner's): 이지모드's corpse shot may be turned off (its auto-fire may not, but on the Android app and a tablet,
	# 이지모드 alone there: no mode to show, its two switches); 하드모드 never has either
	if Store.easy_only:
		var er := hbox(16); er.set_meta("easy_row", true); into.add_child(er)
		er.add_child(_check("자동 사격", "easyAuto", true)); er.add_child(_check("좀비 시체 자동 사격", "easyCorpse", true))
		into.add_child(lbl("자동 사격: 조준선에 적이나 12 m 안의 나무 상자가 오면 총이 저절로 쏩니다. 스테이지 6에서는 고른 종족의 무기가 저절로 나갑니다. 좀비 시체 자동 사격(스테이지 2): 서 있는 좀비를 쓰러뜨리면 조준이 저절로 그 시신으로 가서 한 발 쏘고 원래 보던 곳으로 돌아옵니다.", f_body, 12, STEEL, true))
	else:
		var mr := hbox(10); mr.set_meta("mode_row", true); into.add_child(mr); var ml := lbl("모드", f_body, 14, INK); ml.custom_minimum_size = Vector2(96, 0); mr.add_child(ml)
		var mv := lbl(Store.MODE_NAME[Store.mode()], f_bold, 14, SODIUM); mv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; mr.add_child(mv)
		if not in_stage and do_title.is_valid(): mr.add_child(btn("초기화면에서 바꾸기", "small", func() -> void: do_title.call()))
		if Store.mode() == "easy": var cr0 := hbox(16); cr0.set_meta("easy_row", true); into.add_child(cr0); cr0.add_child(_check("좀비 시체 자동 사격", "easyCorpse", true))
		into.add_child(lbl("이지모드: 자동 사격(조준선에 적이나 12 m 안의 나무 상자가 오면 저절로 쏨, 스테이지 6에서는 고른 종족의 무기가 나감)은 늘 켜져 있고, 좀비 시체 자동 사격(스테이지 2: 서 있는 좀비를 쓰러뜨리면 조준이 저절로 그 시신으로 가서 한 발 쏘고 원래 보던 곳으로 돌아옴)은 끌 수 있습니다. 하드모드: 둘 다 쓸 수 없습니다. 진행 상황(기록, 클리어, 가방의 돈, 무기)은 모드마다 따로입니다."
			+ ("" if not in_stage else " 모드는 초기화면에서 바꿉니다."), f_body, 12, STEEL, true))
	_pal_row(into); _demon_rows(into); _view_rows(into)
	if not is_touch:
		var gr := hbox(10); into.add_child(gr); var gl := lbl("그래픽", f_body, 14, INK); gl.custom_minimum_size = Vector2(96, 0); gr.add_child(gl)
		var gi := 0
		for i in GFX.size():
			if GFX[i][0] == str(Store.settings.get("gfx", "auto")): gi = i
		var gb := _option(GFX.map(func(g): return g[1]), gi, func(j: int) -> void: Store.settings.gfx = GFX[j][0]; Store.persist_settings(); on_settings.call(); _pc_say())
		gb.fit_to_longest_item = false; gb.clip_text = true; gb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; gb.set_meta("gfx", true); gr.add_child(gb)   # (its long words push no narrow window wider)
		if can_full(): _pc_rows(into)
		elif OS.has_feature("web"): into.add_child(lbl(GFX_WEB, f_body, 12, STEEL, true))
	var cr := hbox(10); into.add_child(cr); cr.add_child(lbl("조준선", f_body, 14, INK))
	var ci := 0; var cj := 0
	for i in CROSS.size():
		if CROSS[i][0] == Store.settings.cross: ci = i
	for i in CROSS_COL.size():
		if CROSS_COL[i][0] == Store.settings.crossColor: cj = i
	cr.add_child(_option(CROSS.map(func(c): return c[1]), ci, func(j: int) -> void: Store.settings.cross = CROSS[j][0]; Store.persist_settings()))
	cr.add_child(lbl("색", f_body, 14, INK)); cr.add_child(_option(CROSS_COL.map(func(c): return c[1]), cj, func(j: int) -> void: Store.settings.crossColor = CROSS_COL[j][0]; Store.persist_settings()))
	var row := hbox(16); into.add_child(row)
	row.add_child(_check("FPS 표시", "fps"))
	var gn = god_row()   # (the word under the switch; null: no switch)
	if gn != null:
		var gc := _check("무적", "god"); gc.set_meta("god", true); row.add_child(gc)
		if gn != "": var gl := lbl(gn, f_body, 12, STEEL, true); gl.set_meta("god_note", true); into.add_child(gl)
	law_ui.try_row(into)   # (developer mode: a people's reward to try, 1.107.0)
	into.add_child(_head("상세 옵션"))
	var hr := hbox(10); into.add_child(hr); var hl := lbl("체력 숫자", f_body, 14, INK); hl.custom_minimum_size = Vector2(96, 0); hr.add_child(hl)
	var hi := 0
	for i in HP_NUM.size():
		if HP_NUM[i][0] == str(Store.settings.get("hpNum", "all")): hi = i
	var ho := _option(HP_NUM.map(func(h): return h[1]), hi, func(j: int) -> void: Store.settings.hpNum = HP_NUM[j][0]; Store.persist_settings())
	ho.set_meta("hp_num", true); hr.add_child(ho)
	into.add_child(lbl("맞힌 적의 체력바 위에 남은 체력이 숫자로 잠깐 뜹니다. 보스급만 고르면 보스와 여왕벌드론, 용암 거수에게만 뜹니다 (체력바는 그대로 보입니다).", f_body, 12, STEEL, true))
	_ease_rows(into)

## what 응애 is to do (1.85.0, the owner's: "AI 는 자율, 협동 2가지로 하고 게임중에도 바꿀수 있게해"; (다음 버전), the owner's: "아에
## 수납하고 혼자 싸울수 있게도 해줘. 자율,협동,수납 이렇게 메뉴에 놓으면 될꺼야"): 자율, 협동 or 수납, three buttons side by side, in the
## pause menu of a fight 응애 is in, out or put away (Game.pal_toggle: it says so), and among the settings once it is your friend
## (Store.save.mite); T or a pad's D-pad left in a fight as well
func _pal_row(into: VBoxContainer) -> void:
	var here: bool = in_stage and game != null and game.enemies != null and game.enemies.pal != null
	if not here and (in_stage or str(Store.save.get("mite", "")) != "spared"): return
	_two_row(into, "응애 AI", MitePal.MODES.keys().map(func(k): return [k, MitePal.MODES[k]]), MitePal.mode(), func(v) -> void:
		if in_stage and game != null and game.enemies.pal != null: game.pal_toggle(str(v))
		else: Store.settings.palAi = str(v); Store.persist_settings()).get_parent().set_meta("pal_row", true)
	if here and game.enemies.pal.looks_on:   # (1-3, 1.107.0: there, or put away)
		into.add_child(lbl("응애는 이 결투를 지켜만 봅니다", f_body, 13, STEEL, true)); into.add_child(lbl("수납하면 지켜보지도 않고 들어가 있습니다", f_body, 12, STEEL, true)); return
	var how := "" if is_touch else (" · 싸우는 중에 " + (Pad.label(JOY_BUTTON_DPAD_LEFT, pad_ps) + "으로" if pad else "T 키로") + "도 바꿈")
	into.add_child(lbl("자율: 혼자 다니며 눈에 띄는 적을 먼저 쏩니다 · 협동: 곁에서 따라오며 나를 노리는 적만 쏩니다(내가 맞힌 적부터) · 수납: 응애를 넣어 두고 혼자 싸웁니다" + how, f_body, 12, STEEL, true))

## the demon's two (1.107.0, the owner's, C-ㄷ-8, C-ㄷ-10: "두 방식 각각 토글식으로 만들어봐", "하나더 추가해봐", "끌 수도 있고"): which of its three
## ways 악마의 속삭임 has, the one that is on told under them, and the wings out or in; among the settings once they are yours, in the pause menu
## of a fight they are there in
func _demon_rows(into: VBoxContainer) -> void:
	var en: Enemies = game.enemies if in_stage and game != null else null; var w: Wings = en.wings if en != null else null
	if en.whisper != null if en != null else Law.has_active("whisper"):
		var how := "" if is_touch or pad else " · 싸우는 중에 J 키로도 바꿈"; var told := lbl(Whisper.note() + how, f_body, 12, STEEL, true); told.set_meta("whisper_note", true)
		_two_row(into, "악마의 속삭임", Whisper.WAYS.keys().map(func(k): return [k, "%s · %s" % [Whisper.WAYS[k][0], str(Whisper.WAYS[k][1]).get_slice(" ", 0)]]), Whisper.way(), func(v) -> void: Whisper.pick(str(v)); told.text = Whisper.note() + how)
		into.add_child(told)
	if w != null if en != null else Law.has_passive("wings"):
		_two_row(into, "악마의 날개", [[true, "켜기"], [false, "끄기"]], bool(Store.settings.get("wings", true)), func(v) -> void:
			if w != null and w.on != bool(v): w.press()
			else: Store.settings.wings = bool(v); Store.persist_settings())
		into.add_child(lbl(Wings.high() + " · 높은 곳에서 떨어지면 저절로 펴져 천천히 내려옵니다", f_body, 12, STEEL, true))

## 시점 and 주인공 (1.95.0, the owner's: "3인칭으로도 바꿀수있게하고, 주인공 … 3d 모델도 남자,여자 2개"): two buttons each, the
## one that is on in the amber (_seg_look); in the settings, the pause menu and on the 주인공 screen (render_hero)
const VIEWS := [[false, "1인칭"], [true, "3인칭"]]
const HEROES := [["man", "남자"], ["woman", "여자"]]
func _view_rows(into: VBoxContainer) -> void:
	_two_row(into, "시점", VIEWS, bool(Store.settings.get("view3", false)), func(v) -> void: set_view(bool(v)))
	_two_row(into, "주인공", HEROES, str(Store.settings.get("hero", "man")), func(v) -> void: set_hero(str(v)))
	into.add_child(lbl(view_note(), f_body, 12, STEEL, true))
func view_note() -> String:
	return "3인칭: 주인공을 어깨 뒤에서 보며 싸웁니다. 총알은 1인칭과 똑같이 조준선에 맞습니다" + ("" if is_touch else " · 싸우는 중에 H 키로도 바꿈")
func set_view(third: bool) -> void:
	Store.settings.view3 = third
	if Store.settings.get("seen") is Dictionary: Store.settings.seen["view"] = true   # (the once-said word about H is not needed any more: Main._go_play)
	Store.persist_settings(); on_settings.call()
func set_hero(kd: String) -> void:
	Store.settings.hero = kd; Store.persist_settings(); on_settings.call()
	if hero_pic != null: hero_pic.choose(kd)

const ROW3 := 480.0         # (three to choose from, 악마의 속삭임's (1.107.0): on a screen narrower than this, a phone held upright, they stand under its name)
var rows3: Array = []
## a row of two buttons, or three, beside one name: `now` is on. Pressed, that one is
func _two_row(into: Container, name: String, items: Array, now, cb: Callable) -> Control:
	var r := hbox(8); r.set_meta("two", name); var l := lbl(name, f_body, 14, INK); l.custom_minimum_size = Vector2(96, 0); var bs: Array = []
	if items.size() > 2: var line := BoxContainer.new(); line.add_theme_constant_override("separation", 8); line.vertical = size.x < ROW3; into.add_child(line); line.add_child(l); line.add_child(r); r.size_flags_horizontal = Control.SIZE_EXPAND_FILL; rows3 = rows3.filter(func(q): return is_instance_valid(q)); rows3.push_back(line)
	else: into.add_child(r); r.add_child(l)
	for it: Array in items:
		var b := btn(str(it[1]), "ghost"); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.set_meta("is", it[0]); r.add_child(b); bs.push_back(b); _seg_look(b, it[0] == now)
		b.pressed.connect(func() -> void:
			cb.call(it[0])
			for o: Button in bs: _seg_look(o, o == b))
	return r
## one of two: on, an amber frame and word over a breath of amber (the window's one filled button stays the way out of it)
func _seg_look(b: Button, on: bool) -> void:
	b.set_meta("on", on)
	for st in ["normal", "hover", "pressed"]:
		var sb := _box(Color(SODIUM, 0.16 if st == "normal" else 0.26) if on else Color(INK, 0.03 if st == "normal" else 0.12), SODIUM if on else Color(STEEL, 0.45), 2 if on else 1, 8); b.add_theme_stylebox_override(st, sb)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(c, SODIUM if on else INK)

# ================= 주인공 (1.95.0, the owner's): the man and the woman, to look at and to choose from =================
var hero_cols: BoxContainer; var hero_pic: HeroStage = null; var hero_two: Control
func _build_hero() -> void:
	var s := sheet("hero", "주인공 · 남자와 여자", "YRD-07", HERO_W); hero_cols = BoxContainer.new(); hero_cols.vertical = true; hero_cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s[1].add_child(hero_cols)
	hero_pic = HeroStage.new(); hero_pic.set_meta("font", f_title); hero_pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hero_cols.add_child(hero_pic)
	hero_pic.picked.connect(func(kd: String) -> void:
		if kd == str(Store.settings.hero): return
		Snd.play("ui_press"); set_hero(kd); _hero_mark())
	hero_two = vbox(10); hero_two.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hero_cols.add_child(hero_two)
	(s[0] as Control).visibility_changed.connect(func() -> void: if not (s[0] as Control).visible: hero_pic.close())
	var b := btn("완료", "primary", close_sub); b.set_meta("first", true); s[2].add_child(b); s[2].move_child(b, 0); (s[3] as Control).visible = false
## which of the two buttons is on (one picked in the picture itself)
func _hero_mark() -> void:
	for r in hero_two.get_children():
		if str(r.get_meta("two", "")) != "주인공": continue
		for b in r.get_children():
			if b is Button: _seg_look(b, str(b.get_meta("is")) == str(Store.settings.hero))
func render_hero() -> void:
	clear(hero_two); hero_pic.calm = calm; _layout_hero()
	_two_row(hero_two, "주인공", HEROES, str(Store.settings.get("hero", "man")), func(v) -> void: set_hero(str(v)))
	_two_row(hero_two, "시점", VIEWS, bool(Store.settings.get("view3", false)), func(v) -> void: set_view(bool(v)))
	law_ui.gift_rows(hero_two)   # (what stage 6's law left them, 1.101.0)
	hero_two.add_child(lbl(view_note() + " · 그림을 옆으로 끌면 돌려 볼 수 있습니다", f_body, 12, STEEL, true))
	hero_pic.open(str(Store.settings.get("hero", "man")))
## their picture over the buttons, as tall as those leave; on a low screen (a phone's) beside them, in a wider window
const HERO_W := 720.0; const HERO_W2 := 860.0
func _layout_hero() -> void:
	if hero_cols == null: return
	var two: bool = size.y < 520.0 and size.x >= 640.0; hero_cols.vertical = not two; hero_cols.add_theme_constant_override("separation", 18 if two else 10)
	((screens["hero"] as Control).get_meta("panel") as Control).set_meta("max_w", HERO_W2 if two else HERO_W)
	hero_pic.custom_minimum_size = Vector2(0, clampf(size.y - 138.0, 150.0, 420.0) if two else clampf(minf(size.y - 296.0 - LawUi.GIFT_ROW * LawUi.gifts().size(), size.x * 1.1), 170.0, 620.0)); hero_pic.size_flags_stretch_ratio = 1.15 if two else 1.0
	hero_pic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN   # (beside a long column of what stage 6's law left them it keeps its height: stretched along, the two stood below the screen's edge, 1.107.0)
	_size_panel(screens["hero"])

## 1.74.0 (the skill game-detail-bar's 9d and 10): how much the view shakes, the flashes and the motion toned down, and on a computer
## the right button and Shift as switches and the whole screen. Kept with the settings (never the save), as the rest
func _ease_rows(into: VBoxContainer) -> void:
	into.add_child(_head("화면과 조작"))
	var sh := _slider("화면 흔들림", "shake", 0.0, 1.0, 0.05, func(v: float) -> String: return str(roundi(v * 100)) + "%"); sh.set_meta("ease", "shake"); into.add_child(sh)
	var er := HFlowContainer.new(); er.add_theme_constant_override("h_separation", 16); er.add_theme_constant_override("v_separation", 4); er.set_meta("ease_row", true); into.add_child(er)
	er.add_child(_check("번쩍임 줄이기", "flashLess")); er.add_child(_check("움직임 줄이기", "motionLess"))
	if not is_touch:
		er.add_child(_check("우클릭 조준 고정", "adsToggle")); er.add_child(_check("Shift 달리기 전환", "runToggle"))
		if can_full(): er.add_child(_check("전체 화면", "full"))
	into.add_child(lbl("화면 흔들림: 총을 쏘거나 맞거나 가까이서 터질 때 화면이 흔들리는 정도 · 번쩍임 줄이기: 총구 불빛과 맞을 때의 붉은 화면을 어둡게 · 움직임 줄이기: 맞을 때 화면이 밀리는 것, 폭발과 보스 처치 때 시야가 커졌다 작아지는 것, 총의 흔들림, 창이 튀어나오는 움직임을 끔"
		+ ("" if is_touch else " · 우클릭 조준 고정과 Shift 달리기 전환: 누르고 있지 않아도 되게 한 번 눌러 켜고 다시 눌러 끔 (달리기는 앞으로 가기를 멈추면 꺼짐)") + (" · 전체 화면: F11이나 Alt+Enter로도 바꿈" if can_full() else ""), f_body, 12, STEEL, true))
## the 전체 화면 switch: a computer's own window (Windows, Linux), not the web's (the browser's) nor the phone app's (always whole)
static func can_full() -> bool:
	return not OS.has_feature("web") and not OS.has_feature("mobile")

## the 무적 switch among the settings: always in developer mode (no word under it); without it (1.51.0, the owner's) from the
## menu once anything is won, and in a fight only where you have won before (Store.replay_here), with a word on what it does
## then. null: no switch here
const GOD_RULE := "개발자 모드가 아니면 무적은 깬 스테이지와 이긴 모드(6-A는 이긴 난이도, 6-2는 그 종족으로 깬 판)에서만 켜집니다. 무적을 켠 판은 최고 기록을 남기지 않고, 보물상자의 새 총과 6-A의 토벌 보상도 주지 않습니다."
const GOD_HERE := "이미 이긴 곳이라 개발자 모드가 아니어도 무적을 켤 수 있습니다 · 무적을 켠 판은 기록과 보상을 남기지 않습니다"
func god_row():
	if Store.settings.dev: return ""
	if in_stage: return GOD_HERE if Store.replay_here else null
	return GOD_RULE if Store.won_any() else null

func render_settings() -> void:
	clear(set_body)
	((screens.settings as Control).get_meta("title") as Label).text = "설정 · 계정 · 저장" if Cloud.enabled() else "설정 · 저장"
	if Cloud.enabled() and not in_stage:   # the account: who is signed in, and the way to its screen (from the menu only: never in a fight)
		set_body.add_child(_head("계정"))
		set_body.add_child(lbl((Cloud.id + " · " if Cloud.signed_in() else "") + Cloud.status_text(), f_body, 13, ALARM if Cloud.asking() else INK, true))
		var ar := HFlowContainer.new(); ar.add_theme_constant_override("h_separation", 8); ar.add_theme_constant_override("v_separation", 8); set_body.add_child(ar)
		ar.add_child(btn("진행 상황 고르기" if Cloud.asking() else ("계정 · 로그아웃" if Cloud.signed_in() else "로그인 · 회원가입"), "small", open_account))
	set_body.add_child(_head("설정")); _settings_rows(set_body, true)
	set_body.add_child(_head("저장"))
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 8); set_body.add_child(row)
	row.add_child(btn("저장", "small", func() -> void: open_dialog("save"))); row.add_child(btn("불러오기", "small", func() -> void: open_dialog("load")))
	row.add_child(btn("초기화", "small", func() -> void: open_dialog("reset")))
	row.add_child(btn("개발자 모드 켜짐" if Store.settings.dev else "개발자 모드", "small", func() -> void:
		if Store.settings.dev: Store.settings.dev = false; Store.settings.god = false; Store.persist_settings(); set_msg.text = "개발자 모드를 껐습니다"; render_settings()
		else: open_dialog("dev")))
	set_body.add_child(_head("조작법"))
	set_body.add_child(lbl("왼쪽 방향 패드 이동 (▲ 두 번 눌러 달리기) · 화면을 밀어 조준 · 발사 · 조준 · 장전 · 근접 · 던지기(스테이지 5) · 무기 · 점프" if is_touch else
		"WASD 이동 · Shift 달리기 · Space 점프 · 마우스 조준 · 좌클릭 발사 · 우클릭 조준 · R 재장전 · V 근접 · G·T·Z 던지기(스테이지 5) · 1-7 무기 · 휠 무기 바꾸기 · H 시점(1인칭·3인칭) · Esc 일시정지 · 상점 · F3 FPS 표시", f_body, 13, INK, true))
	set_body.add_child(lbl(pad_help(pad_ps), f_body, 13, INK, true)); law_ui.keys_line(set_body)
	set_body.add_child(_head("링크"))
	var lk := HFlowContainer.new(); lk.add_theme_constant_override("h_separation", 8); lk.add_theme_constant_override("v_separation", 8); set_body.add_child(lk)
	for k: Array in menu_links(OS.has_feature("web")):
		var url := str(k[2]); var b := btn(str(k[0]) + " ↗", "small", func() -> void: open_link(url)); b.set_meta("url", url); lk.add_child(b)
	set_body.add_child(lbl("버그 제보: ccoo112@naver.com", f_body, 12, STEEL))

# ---------- one small dialog for save, load, reset and the developer password (Dialog and SaveMail in src/08f_meta.js) ----------
var dlg_cancel: Button; var dlg_head: Label; var mail_box: VBoxContainer; var mail_in: LineEdit; var dlg_code: Label
func _build_dialog() -> void:
	var s := sheet("dlg", "진행 상황", "YRD-SAVE", 560.0); var body: VBoxContainer = s[1]; dlg_msg = s[3]; dlg_head = s[0].get_meta("title")
	dlg_title = lbl("", f_title, 30, INK, true); body.add_child(dlg_title); dlg_text = lbl("", f_body, 13, INK, true); body.add_child(dlg_text)
	dlg_in = LineEdit.new(); dlg_in.custom_minimum_size = Vector2(0, 46); dlg_in.add_theme_font_override("font", f_mono); dlg_in.add_theme_font_size_override("font_size", 15); body.add_child(dlg_in)
	dlg_in.text_submitted.connect(func(_t: String) -> void: _dialog_ok())
	# the code to keep: in a box of its own, wrapped, all of it in sight
	var cb := PanelContainer.new(); cb.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.9), LINE, 1, 12)); body.add_child(cb)
	dlg_code = lbl("", f_mono, 18, SODIUM, true); dlg_code.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY; cb.add_child(dlg_code); dlg_code.set_meta("box", cb)
	# the save code by mail: an address (kept on this device only), the mail app, Gmail, or the whole mail copied
	mail_box = vbox(10); body.add_child(mail_box)
	mail_box.add_child(lbl("이메일로 보내 두기", f_bold, 13, SODIUM))
	mail_in = LineEdit.new(); mail_in.custom_minimum_size = Vector2(0, 46); mail_in.placeholder_text = "받을 주소 (내 이메일, 비워 둬도 됨)"; mail_in.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	mail_in.add_theme_font_override("font", f_bold); mail_in.add_theme_font_size_override("font_size", 16); mail_box.add_child(mail_in)
	mail_in.text_changed.connect(func(t: String) -> void: Store.settings.mailTo = t.strip_edges(); Store.persist_settings())
	var mr := HFlowContainer.new(); mr.add_theme_constant_override("h_separation", 8); mr.add_theme_constant_override("v_separation", 8); mail_box.add_child(mr)
	mr.add_child(btn("메일 앱으로 보내기", "ghost", func() -> void: _send_mail("mailto")))
	mr.add_child(btn("Gmail로 보내기", "ghost", func() -> void: _send_mail("gmail")))
	mr.add_child(btn("메일 내용 복사", "ghost", func() -> void: _copy_mail()))
	mail_box.add_child(lbl("보내 둔 메일 속 코드를 다른 기기나 다시 설치한 앱의 메인 메뉴 '불러오기'에 넣으면 이어서 할 수 있습니다. 메일 앱이 열리지 않으면 '메일 내용 복사'로 복사해 직접 보내세요. 주소는 이 기기에만 기억됩니다.", f_body, 12, STEEL, true))
	dlg_ok = btn("확인", "primary", _dialog_ok); dlg_ok.set_meta("first", true); dlg_cancel = btn("닫기", "ghost", _dialog_cancel)
	s[2].add_child(dlg_ok); s[2].add_child(dlg_cancel); s[2].move_child(dlg_ok, 0); s[2].move_child(dlg_cancel, 1)

## the reset's button is red
func _danger(b: Button, on: bool) -> void:
	for st in ["normal", "hover", "pressed"]:
		var sb := (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat
		sb.bg_color = (ALARM if st == "normal" else ALARM.lightened(0.15)) if on else (SODIUM if st == "normal" else SODIUM.lightened(0.15)); b.add_theme_stylebox_override(st, sb)

## a question another screen asks (1.101.0, LawUi): {head, title, text, ok, no, danger, then: what the answer does}; as with
## the reset, the first key answers no
var dlg_ask := {}
func ask(q: Dictionary) -> void: dlg_ask = q; open_dialog("ask")

func open_dialog(kind: String) -> void:
	if kind in ["load", "reset"] and coop.shuts("save"): return
	dlg_kind = kind; ((screens.dlg as Control).get_meta("code") as Label).text = "YRD-SAVE"; dlg_msg.text = ""; dlg_in.visible = kind == "save" or kind == "load" or kind == "dev"; dlg_in.secret = kind == "dev"; dlg_in.editable = kind != "save"; dlg_in.text = ""; dlg_ok.visible = true
	dlg_in.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER if kind == "dev" else LineEdit.KEYBOARD_TYPE_DEFAULT; mail_box.visible = kind == "save"; _danger(dlg_ok, kind == "reset" or kind == "quit" or kind == "old_out" or (kind == "ask" and bool(dlg_ask.get("danger", false))))
	dlg_in.visible = kind == "load" or kind == "dev"; (dlg_code.get_meta("box") as Control).visible = kind == "save"
	match kind:
		"save":
			dlg_head.text = "진행 상황 저장"; dlg_title.text = "저장 코드"; dlg_code.text = _my_code(); dlg_ok.text = "코드 복사"; dlg_cancel.text = "닫기"
			dlg_text.text = "이 코드를 적어 두거나 복사해 두세요. " + Store.MODE_NAME[str(Store.own().get("top", "easy")) if Store.away else Store.mode()] + "의 진행 상황을 담은 코드입니다(모드마다 따로입니다). 메인 메뉴의 불러오기에 넣으면 지금의 돈, 열린 스테이지, 깬 스테이지, 최고 기록의 시간, 무기 편성, 가진 총, 아이템과 상아, 총기 커스텀으로 돌아갑니다. 대여 중인 무기와 기록에 쓴 코인 수, 2위부터의 순위는 코드에 들어가지 않습니다."
			mail_in.text = str(Store.settings.get("mailTo", ""))
		"load":
			dlg_head.text = "진행 상황 불러오기"; dlg_title.text = "불러오기"; dlg_ok.text = "불러오기"; dlg_cancel.text = "취소"; dlg_in.placeholder_text = "XXXXX-XXXXX-XXXXX-XXXXX-XXXXX-XXXXX-XXXX"
			dlg_text.text = "저장할 때 받은 코드를 넣으세요. 지금 하는 " + Store.MODE_NAME[Store.mode()] + "의 진행 상황이 코드의 내용으로 바뀌고" + _other_mode_kept() + ", 대여 중인 무기는 반납됩니다(대여료는 돌려받지 않습니다)." + (" 로그인 중이라 계정의 진행 상황도 코드의 내용으로 바뀝니다." if Cloud.signed_in() else "")
		"reset":
			dlg_head.text = "진행 상황 초기화 · " + Store.MODE_NAME[Store.mode()]; dlg_title.text = "모두 지울까요?"; dlg_ok.text = "초기화"; dlg_cancel.text = "취소"
			dlg_text.text = Store.MODE_NAME[Store.mode()] + "의 돈, 열린 스테이지, 깬 기록과 순위, 무기 편성, 대여 중인 무기, 가진 총, 아이템과 상아, 총기 커스텀, 스테이지 6에서 고른 종족과 그 보상을 모두 지우고 처음 상태로 돌아갑니다" + _other_mode_kept() + ". 되돌릴 수 없으니 필요하면 먼저 저장 코드를 받아 두세요. 설정(감도, 음량, 개발자 모드)은 그대로입니다." + (" 로그인 중이라 계정에 저장된 진행 상황도 함께 지워집니다." if Cloud.signed_in() else "")
		"quit":   # (1.74.0, the skill's 9a: quitting asks, with 계속하기 the answer the first key gives)
			dlg_head.text = "작전 포기"; dlg_title.text = "작전을 포기할까요?"; dlg_ok.text = "작전 포기"; dlg_cancel.text = "계속하기"
			dlg_text.text = quit_text()
			if game != null and game.stage == Store.ST_KOREA: dlg_head.text = "전쟁 끝내기"; dlg_title.text = "전쟁을 끝낼까요?"; dlg_ok.text = "끝내기"; dlg_text.text = "메인메뉴로 돌아갑니다. 지금 전쟁의 모습은 남지 않고, 찍어 둔 카메라 경로는 이 기기에 남습니다."
		"old_out":   # (1.85.1, the owner's, asked again: a device signed out by an earlier version may hold an account's progress, Cloud.clean_up)
			dlg_head.text = "로그아웃한 기기"; dlg_title.text = "처음부터 시작할까요?"; dlg_ok.text = "처음부터"; dlg_cancel.text = "그대로 두기"
			dlg_text.text = "1.85.0까지는 로그아웃해도 계정의 진행 상황(깬 스테이지, 돈, 무기)이 이 기기에 그대로 남았습니다. 지금 이 기기의 진행 상황이 그렇게 남은 것이면 '처음부터'를 누르세요. 계정의 진행 상황은 계정에 그대로 있어 다시 로그인하면 돌아오고, 지금의 진행 상황은 이 기기에 따로 보관됩니다. 계정을 지운 뒤 이어 온 진행 상황처럼 이 기기의 것이면 '그대로 두기'를 누르세요. 고르면 다시 묻지 않습니다."
		"ask":
			((screens.dlg as Control).get_meta("code") as Label).text = str(dlg_ask.get("code", "")); dlg_head.text = str(dlg_ask.head); dlg_title.text = str(dlg_ask.title); dlg_text.text = str(dlg_ask.text); dlg_ok.text = str(dlg_ask.ok); dlg_cancel.text = str(dlg_ask.no)
		"dev":
			dlg_head.text = "개발자 모드"; dlg_title.text = "비밀번호"; dlg_ok.text = "켜기"; dlg_cancel.text = "취소"; dlg_in.placeholder_text = "비밀번호"
			dlg_text.text = "개발자 모드를 켜려면 비밀번호를 넣으세요. 켜면 모든 스테이지와 모든 총, 아이템을 무료로 쓸 수 있고 무적이 됩니다(무적은 설정에서 끌 수 있습니다)."
	# the first press: as there, the reset and the save start on 취소/닫기 (so one Enter or Space wipes nothing), the load and the
	# password on their box (focused below, after the screen's first button)
	var careful := kind == "save" or kind == "reset" or kind == "quit" or kind == "old_out" or kind == "ask"
	(dlg_cancel if careful else dlg_ok).set_meta("first", true); (dlg_ok if careful else dlg_cancel).remove_meta("first")
	open_sub("dlg")
	if dlg_in.visible: _focus_box.call_deferred(dlg_in)

## what giving up the fight costs, said before it is done: the money it has made so far (the bag goes back to what you came in
## with: Game.forfeit), and the rented guns given back
func quit_text() -> String:
	if Coop.crew != null: return coop.quit_text()
	if camping(): return "메인메뉴로 나갑니다. 방은 그대로 열려 있고, 메인메뉴의 협동에서 내무반으로 다시 들어올 수 있습니다."
	var lost := 0
	if Store.money_lock != null: lost = maxi(0, int(Store.save.money) - int(Store.money_lock))
	return ("지금 나가면 이번 작전에서 번 %s을 잃고 메인 메뉴로 돌아갑니다." % Store.won(lost) if lost > 0 else "지금 나가면 이번 작전은 기록 없이 끝나고 메인 메뉴로 돌아갑니다.") + " 빌린 무기는 반납되고, 가지고 들어온 돈과 총은 그대로입니다."

## (1.70.0: each mode its own progress) the other mode's left as it is, said where there is one to play (not on the Android app
## nor a tablet: 이지모드 alone there)
func _other_mode_kept() -> String:
	if Store.easy_only: return ""
	return "(" + Store.MODE_NAME["hard" if Store.mode() == "easy" else "easy"] + "의 진행 상황은 그대로입니다)"

## the mail: the code, when, the stages cleared and the bag; to the address if one is written
func mail_now() -> Dictionary:
	return SaveCode.mail_text(Store.stored() if Store.away else Store.save, dlg_code.text if dlg_kind == "save" else _my_code(), SaveCode.now_text())
## the code of one's own game, in somebody else's too (협동: what is open and cleared there is his; his progress in a code would have been
## to have for good, 1.119.0)
static func _my_code() -> String: return SaveCode.encode(Store.stored()) if Store.away else SaveCode.encode(Store.save, Store.money_lock, Store.ivory_lock, Store.own_lock)

var last_link := ""   # (the checks read which page was opened)
func _send_mail(how: String) -> void:
	var m := mail_now(); var links := SaveCode.mail_links(mail_in.text, m.subject, m.body); open_link(str(links[how]))
	dlg_msg.text = "메일 앱을 엽니다 · 열리지 않으면 Gmail이나 메일 내용 복사를 써 주세요" if how == "mailto" else "Gmail 쓰기 창을 엽니다"

func _copy_mail() -> void:
	var m := mail_now(); var all: String = m.subject + "\n\n" + str(m.body).replace("\r\n", "\n")
	DisplayServer.clipboard_set(all)
	if OS.has_feature("web"): JavaScriptBridge.eval("try{navigator.clipboard.writeText(%s)}catch(e){}" % JSON.stringify(all))
	dlg_msg.text = "메일 내용을 복사했습니다 · 메일에 붙여 넣어 보내세요"

func _dialog_cancel() -> void:
	if dlg_kind == "quit": do_resume.call(); return
	if dlg_kind == "old_out": Cloud.clean_up(false)   # (그대로 두기: the device's progress stays its own, and it is not asked again)
	close_sub()

func _dialog_ok() -> void:
	match dlg_kind:
		"save":
			DisplayServer.clipboard_set(dlg_code.text)
			if OS.has_feature("web"): JavaScriptBridge.eval("try{navigator.clipboard.writeText(%s)}catch(e){}" % JSON.stringify(dlg_code.text))
			dlg_msg.text = "복사했습니다"
		"load":
			var d = SaveCode.decode(dlg_in.text)
			if d == null: dlg_msg.text = "코드가 맞지 않습니다. 글자를 다시 확인해 주세요."; Snd.play("empty"); return
			Store.replace_save(d); Snd.play("buy"); close_sub()   # (this mode's progress: the other's and the mode chosen stay, 1.70.0)
			var done: Array = Store.STAGE_ORDER.filter(func(st): return Store.save.cleared.has(st)).map(func(st): return Store.STAGE_TAG[st])
			set_msg.text = "불러왔습니다 · 가방 " + Store.won(Store.purse()) + " · 깬 스테이지 " + (", ".join(done) if not done.is_empty() else "없음"); on_settings.call()
		"reset":
			Store.replace_save(); Snd.play("reload0"); close_sub(); set_msg.text = Store.MODE_NAME[Store.mode()] + "의 진행 상황을 모두 지웠습니다"; on_settings.call()
		"quit":
			back_stack.clear(); do_quit.call()
		"ask":
			close_sub(); (dlg_ask.then as Callable).call()
		"old_out":
			Cloud.clean_up(true); Snd.play("reload0"); close_sub()   # (the menu follows: Cloud.changed "guest")
		"dev":
			if SaveCode.dev_hash(dlg_in.text.strip_edges()) != SaveCode.DEV_HASH: dlg_msg.text = "비밀번호가 틀렸습니다"; Snd.play("empty"); return
			Store.settings.dev = true; Store.settings.god = true; Store.persist_settings(); close_sub(); set_msg.text = "개발자 모드 · 모든 스테이지와 모든 총을 쓸 수 있고 무적입니다"; render_settings()

# ================= the account (Cloud): sign in with an id, and the progress is kept on the server too =================
## in: sign in. up: sign up. rc: the recovery code sets a new password. code: the recovery code, shown this once.
## ask: this device's progress or the account's. me: signed in. del: delete the account
var ac_mode := "in"
var ac_body: VBoxContainer; var ac_msg: Label; var ac_head: Label; var ac_ok: Button; var ac_close: Button
var ac_id: LineEdit; var ac_pw: LineEdit; var ac_pw2: LineEdit; var ac_rc: LineEdit; var ac_state: Label
var ac_code := ""; var ac_last_id := ""
var old_out_asked := false   # (1.85.1: the question of a device signed out by an earlier version, asked once a run: Cloud.left_behind)
# ================= the coin shop (1.86.0) =================
## The owner's: "과금상점 만들어. 코인하나는 원화 500원이고 3개에1달러야.1개,3개,10개,30개,100개 이렇게 팔아." The rail's eighth row
## (the menu only: no shop in a fight). Whether it is open and what it sells come from the server (Cloud.shop_info: shut until
## the owner gives it Toss Payments' keys, then open to every signed-in player). A pack bought opens the server's payment page in
## the device's browser in the same press (Toss's window there: the game never sees a card) as its order goes (Cloud.order); the
## game waits for it to be paid (Cloud.order_state every CS_POLL s, and at once as the game comes back to the front: coins_wake),
## and the coins come in with the coin sound, a notice and the count rolling up. Won (a card, an easy payment) or dollars
## (PayPal), as chosen (settings.shopCur).
## Since 1.118.0 the game's money too (the owner's C-38: "이제 게임내 원화도 실제 돈으로 살수 있다. 비율은 100대1이고 달러는 코인과 똑같이
## 1달러에 1500원으로치니까 인게임 15만원이다": cs_kind "cash"), and either for somebody else (선물하기, "가격은 같다": cs_gift; a friend in
## the room by his name, or anybody by his account's id: cs_to). In a room of 협동 it opens as well, also in somebody else's game
const CS_POLL := 3.0
const CS_WAIT := 1800.0   # s an order is waited for (Toss's own window is long shut by then: what was paid comes with the next sync)
const COIN_PACKS := [{"n": 1, "krw": 500, "usd": "0.33"}, {"n": 3, "krw": 1500, "usd": "1.00"}, {"n": 10, "krw": 5000, "usd": "3.33"},
	{"n": 30, "krw": 15000, "usd": "10.00"}, {"n": 100, "krw": 50000, "usd": "33.33"}]   # (the server's PACKS: shown till its own answer is in)
const CASH_PACKS := [{"w": 50000, "krw": 500, "usd": "0.33"}, {"w": 150000, "krw": 1500, "usd": "1.00"}, {"w": 500000, "krw": 5000, "usd": "3.33"},
	{"w": 1500000, "krw": 15000, "usd": "10.00"}, {"w": 5000000, "krw": 50000, "usd": "33.33"}]   # (...its CASH: w, so much of the game's money)
var cs_body: VBoxContainer; var cs_msg: Label
var cs_info := {}; var cs_asking := false   # the server's answer (Cloud.shop_info), for whom (who); on its way
var cs_order := ""; var cs_pack := {}; var cs_cur := ""   # the order waited for ("": none), its pack and money
var cs_t := 0.0; var cs_poll := 0.0; var cs_state := ""; var cs_looking := false; var cs_spin: Control
var cs_kind := "coin"; var cs_gift := false; var cs_to := {}   # what is bought ("coin", "cash"); for somebody else, and whom ({id, name, seat: his in the room, -1 by his id}; {}: not said yet)
var cs_id: LineEdit = null; var cs_friends: Array = []
var cs_from := {}   # orders friends in the room have paid for, for me: the order's name -> whose gift (gift_come)
var ask_after := false   # a choice of progress to ask about once out of the room of 협동
var news: Array = []   # what has come in and is not said yet (in the middle of a fight: said after it)

func _build_coins() -> void:
	var s := sheet("coins", "코인 상점", "YRD-COIN", CS_W); cs_body = s[1]; cs_msg = s[3]
	var close := btn("닫기", "ghost", back); close.set_meta("first", true); s[2].add_child(close); s[2].move_child(close, 0)
	var log_b := btn("코인 내역", "ghost", open_coinlog); log_b.set_meta("coinlog", true); s[2].add_child(log_b); s[2].move_child(log_b, 1)   # (1.91.0: every coin that came and went, and when)

## the packs side by side, as many to a line as fit (all five on a phone's 915 x 412: none scrolled away), else 3 + 2, 2 + 2 + 1
const CS_W := 700.0     # the shop's window at its widest
const CS_CARD := 112.0  # a pack's card at its narrowest
var cs_cols_drawn := 0
func coin_cols() -> int:
	var w := minf(CS_W, size.x - 16.0) - 32.0 - 12.0   # (the window less its margins and the list's bar)
	for c: int in [5, 3, 2]:
		if w >= c * CS_CARD + (c - 1) * 8.0: return c
	return 1

## the money the shop asks in: the one chosen, else won on a Korean device and dollars elsewhere
func shop_cur() -> String:
	var c := str(Store.settings.get("shopCur", ""))
	if c == "KRW" or c == "USD": return c
	return "KRW" if OS.get_locale_language() == "ko" else "USD"
static func pack_price(p: Dictionary, cur: String) -> String:
	return ("$" + str(p.get("usd", ""))) if cur == "USD" else Store.won(int(p.get("krw", 0)))

## a stage being played (not the 내무반 a party is in between two, 1.118.0): no shop there (1.76.0, the owner's)
func fighting() -> bool: return in_stage and Coop.state != "room"
## all of us in the 내무반 (CoopCamp), whether or not something is open over it
func camping() -> bool: return in_stage and Coop.state == "room"
func open_coins(kind := "coin") -> void:
	if fighting(): return
	cs_info = {}; cs_msg.text = ""   # (asked afresh as it opens: the shop may have opened since)
	if cs_order == "": cs_kind = kind; cs_gift = false; cs_to = {}
	open_sub("coins")
static func pack_n(p: Dictionary) -> int: return int(p.get("n", p.get("w", 0)))
## so many coins, or so much of the game's money, in words
static func goods(kind: String, n: int) -> String: return ("게임 돈 " + Store.won(n)) if kind == "cash" else "코인 %d개" % n

func _coins_ask() -> void:
	if cs_asking or not cs_info.is_empty(): return
	cs_asking = true; var who := Cloud.id
	var got := await Cloud.shop_info()
	cs_asking = false; got["who"] = who; cs_info = got
	if cur == "coins": render_coins()

func render_coins() -> void:
	if cs_body == null: return
	_hold_scroll(cs_body); clear(cs_body)
	if not cs_info.is_empty() and str(cs_info.get("who", "")) != Cloud.id: cs_info = {}   # (signed in or out since: asked again)
	if cs_info.is_empty() and not cs_asking: _coins_ask.call_deferred()   # (after this drawing: an answer at once, as with no server, draws it again)
	var cash := cs_kind == "cash"; var cur_ := shop_cur(); var typing := cs_id != null and is_instance_valid(cs_id) and cs_id.has_focus(); var at := cs_id.caret_column if typing else 0
	cs_id = null; cs_friends = []
	# what is sold (coins, the game's money), and on the right the money it is priced in
	if cs_order == "":
		var top := hbox(6); cs_body.add_child(top)
		for k: Array in [["coin", "코인"], ["cash", "게임 돈"]]:
			var kb := btn(str(k[1]), "ghost", _coins_kind.bind(str(k[0]))); kb.custom_minimum_size = Vector2(88, 44); kb.set_meta("kind", k[0]); _tab_look(kb, k[0] == cs_kind); top.add_child(kb)
		var gap := Control.new(); gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL; gap.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.add_child(gap)
		for c: Array in [["KRW", "원화"], ["USD", "달러"]]:
			var mb := btn(str(c[1]), "ghost", _coins_cur.bind(str(c[0]))); mb.custom_minimum_size = Vector2(76, 44); mb.set_meta("cur", c[0]); _tab_look(mb, c[0] == cur_); top.add_child(mb)
	# what is in hand of it, and (beside it, on the right) whom it is for
	var have := hbox(12); cs_body.add_child(have)
	var icon := Control.new(); icon.custom_minimum_size = Vector2(44, 44); icon.mouse_filter = Control.MOUSE_FILTER_IGNORE; have.add_child(icon)
	icon.draw.connect(func() -> void: if cash: bill_draw(icon, icon.size / 2.0, 42.0) else: coin_draw(icon, icon.size / 2.0, 18.0))
	var hv := vbox(0); hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hv.alignment = BoxContainer.ALIGNMENT_CENTER; have.add_child(hv)
	var n := Store.purse() if cash else Store.coins(); var bought := Store.cash() if cash else Store.coins_bought(); var given := Store.won_got() if cash else Store.coins_got()   # (given: by friends, 1.120.0)
	var big := lbl(goods(cs_kind, n), f_title, 26, INK); hv.add_child(big); cs_body.set_meta("count", big)
	var sub := "총을 빌리고, 탄과 장비를 사는 돈" if cash else "매일 한국 시각 자정에 무료 코인 1개"
	if bought + given > 0:
		var of := PackedStringArray()
		for k: Array in [["번 돈" if cash else "무료", n - bought - given], ["친구가 준 돈" if cash else "친구가 준 코인", given], ["산 돈" if cash else "산 코인", bought]]:
			if int(k[1]) > 0 or of.is_empty(): of.push_back("%s %s" % [k[0], Store.won(int(k[1])) if cash else "%d개" % int(k[1])])
		sub = " · ".join(of)
	hv.add_child(lbl(sub, f_mono, 12, STEEL, true))
	if cs_order != "": _coins_wait_card(); return
	var whom := hbox(6); whom.size_flags_vertical = Control.SIZE_SHRINK_CENTER; have.add_child(whom)
	for w: Array in [[false, "나에게"], [true, "선물하기"]]:
		var wb := btn(str(w[1]), "ghost", _coins_whom.bind(bool(w[0]))); wb.custom_minimum_size = Vector2(76, 44); wb.set_meta("gift", w[0]); _seg_look(wb, bool(w[0]) == cs_gift); whom.add_child(wb)
	if cs_gift: _coins_to(typing, at)
	var can := _coins_state()
	var packs: Array = CASH_PACKS if cash else COIN_PACKS
	if bool(cs_info.get("ok", false)) and cs_info.get("cash" if cash else "packs") is Array: packs = cs_info.cash if cash else cs_info.packs
	var grid := GridContainer.new(); cs_cols_drawn = coin_cols(); grid.columns = cs_cols_drawn
	grid.add_theme_constant_override("h_separation", 8); grid.add_theme_constant_override("v_separation", 8); cs_body.add_child(grid)
	for p in packs:
		if p is Dictionary: grid.add_child(_coins_card(p, cur_, can))
	if cs_gift: cs_body.add_child(lbl("선물은 받는 사람의 계정에 들어가요. 값은 내가 살 때와 같아요.", f_body, 12, INK, true))
	elif cash: cs_body.add_child(lbl("싸워서 번 돈과 똑같이 상점에서 써요. 게임 안에서만 쓰는 돈이라 진짜 돈으로 바꿀 수는 없어요.", f_body, 12, INK, true))
	else: cs_body.add_child(lbl("쓰러졌을 때 10초 안에 코인을 쓰면 그 자리에서 다시 일어나요. 체력과 탄이 가득 차고 상태 이상이 풀려요.", f_body, 12, INK, true))
	var where := "산 코인은 계정에 들어가 어느 기기에서든 쓸 수 있고, 무료 코인과 친구가 준 코인을 다 쓴 뒤에 쓰여요."
	if cash: where = "산 돈은 계정에 들어가 이지모드와 하드모드, 어느 기기에서든 쓸 수 있고, 번 돈과 친구가 준 돈을 다 쓴 뒤에 쓰여요."
	var back_ := "선물은 받은 사람이 쓰지 않은 만큼, 결제한 날부터 7일 안에 결제한 사람이 환불을 요청할 수 있어요." if cs_gift else "쓰지 않은 %s은 결제한 날부터 7일 안에 환불을 요청할 수 있어요. 협동에서 친구에게 건넨 것은 환불되지 않아요." % ("돈" if cash else "코인")
	cs_body.add_child(lbl("원화는 카드·간편결제, 달러는 PayPal로 토스페이먼츠의 결제 페이지(브라우저)에서 결제해요. %s %s 만 19세 미만은 법정대리인의 동의를 받아 결제해 주세요." % [where, back_], f_body, 11, STEEL, true))

func _coins_kind(k: String) -> void:
	if cs_kind == k: return
	cs_kind = k; cs_msg.text = ""; _opening = true; render_coins(); _opening = false
func _coins_whom(gift: bool) -> void:
	if cs_gift == gift: return
	cs_gift = gift; cs_msg.text = ""; render_coins()
	if gift and Coop.on():
		for s in Coop.MOST: Coop.ask_account(s)   # (which accounts the friends here are signed in with: CoopUi.heard, iam)

## whom the gift is for: the friends in the room, by name (their games say which accounts they are signed in with), or anybody by his id
func _coins_to(typing: bool, at: int) -> void:
	var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", _box(Color(INK, 0.04), LINE, 1, 10)); cs_body.add_child(card)
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 6); card.add_child(row)
	var l := lbl("받는 사람", f_bold, 14, INK); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(l)
	if Coop.on():
		for s in Coop.MOST:
			if s == Coop.me or Coop.who(s) == "": continue
			var id = Coop.accounts.get(s); var b := btn(Coop.who(s) + (" · 로그인 안 함" if id == "" else ""), "small", _coins_friend.bind(s)); b.set_meta("friend", s); b.disabled = id == null or str(id) == ""
			_seg_look(b, int(cs_to.get("seat", -1)) == s); row.add_child(b); cs_friends.push_back(b)
	cs_id = LineEdit.new(); cs_id.custom_minimum_size = Vector2(170, 44); cs_id.placeholder_text = "계정 아이디"; cs_id.max_length = 40; cs_id.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cs_id.add_theme_font_override("font", f_bold); cs_id.add_theme_font_size_override("font_size", 16)
	cs_id.add_theme_stylebox_override("normal", _box(Color(INK, 0.05), Color(STEEL, 0.45), 1, 10)); cs_id.add_theme_stylebox_override("focus", _box(Color(INK, 0.05), SODIUM, 2, 10)); row.add_child(cs_id)
	if int(cs_to.get("seat", -1)) < 0: cs_id.text = str(cs_to.get("name", ""))
	cs_id.text_changed.connect(func(t: String) -> void:
		cs_to = {"id": Cloud.clean_id(t), "name": t.strip_edges(), "seat": -1} if t.strip_edges() != "" else {}
		for b: Button in cs_friends: _seg_look(b, false))
	if typing: cs_id.grab_focus.call_deferred(); cs_id.caret_column = at
func _coins_friend(s: int) -> void:
	cs_to = {"id": str(Coop.accounts.get(s, "")), "name": Coop.who(s), "seat": s}; cs_msg.text = ""; render_coins()
## why the gift cannot go yet ("": it can)
func _gift_bad() -> String:
	if cs_to.is_empty(): return "받는 사람을 먼저 골라 주세요"
	if int(cs_to.seat) >= 0: return "" if Coop.who(int(cs_to.seat)) == str(cs_to.name) and str(cs_to.id) != "" else "그 사람이 방에서 나갔어요. 받는 사람을 다시 골라 주세요"
	if str(cs_to.id) == Cloud.id: return "내 아이디예요. 내가 쓸 것은 '나에게'에서 사 주세요"
	return Cloud.id_error(str(cs_to.id))

## why nothing can be bought now, in a line with what to do about it; true: it can
func _coins_state() -> bool:
	var line := ""; var col := STEEL; var act: Array = []
	if not Cloud.enabled(): line = "이 판에서는 코인을 살 수 없어요. 윈도우판이나 공식 웹판에서 살 수 있어요."
	elif cs_info.is_empty(): line = "상점을 여는 중…"
	elif not bool(cs_info.get("ok", false)):
		line = "서버에 연결하지 못했어요. 인터넷 연결을 확인해 주세요."; col = ALARM
		act = [["다시 시도", func() -> void: cs_info = {}; render_coins()]]
	elif not Cloud.signed_in():
		line = "산 코인은 계정에 들어가요. 코인을 사려면 로그인해 주세요." if cs_kind == "coin" else "산 돈은 계정에 들어가요. 게임 돈을 사려면 로그인해 주세요."
		if Coop.on(): line += " 계정은 협동 방을 나간 뒤에 바꿀 수 있어요."
		else: act = [["로그인", open_account]]
	elif not bool(cs_info.get("open", false)): line = "코인 판매를 준비하고 있어요. 무료 코인은 지금처럼 매일 1개씩 들어와요." if cs_kind == "coin" else "게임 돈 판매를 준비하고 있어요. 지금은 싸워서 번 돈을 쓸 수 있어요."
	if line == "":
		if bool(cs_info.get("test", false)):
			var tb := PanelContainer.new(); tb.add_theme_stylebox_override("panel", _box(Color(VITAL, 0.08), Color(VITAL, 0.7), 1, 8)); cs_body.add_child(tb)
			tb.add_child(lbl("시험 결제 중이에요 · 실제로 돈이 나가지 않아요", f_bold, 13, VITAL, true))
		return true
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 8); cs_body.add_child(row)
	var l := lbl(line, f_body, 13, col, true); l.custom_minimum_size.x = 240.0; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(l)
	for a: Array in act: row.add_child(btn(str(a[0]), "small", a[1]))
	return false

## a pack's card: a pile of its coins (the more, the higher) or its notes, how many, and its price on the button that buys it (shut:
## the button shakes)
func _coins_card(p: Dictionary, cur_: String, can: bool) -> Control:
	var n := pack_n(p); var cash := p.has("w")
	var panel := PanelContainer.new(); panel.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.5), LINE, 1, 8)); panel.set_meta("n", n)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := vbox(4); panel.add_child(v)
	var icon := Control.new(); icon.custom_minimum_size = Vector2(0, 40); icon.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(icon)
	var as_coins := n / 50000 if cash else n; var k := 1 if as_coins < 3 else (2 if as_coins < 10 else (3 if as_coins < 30 else (4 if as_coins < 100 else 5)))
	icon.draw.connect(func() -> void:
		for i in k:
			if cash: bill_draw(icon, Vector2(icon.size.x / 2.0 - (k - 1) * 2.0 + i * 4.0, icon.size.y - 13.0 - i * 4.0), 38.0)
			else: coin_draw(icon, Vector2(icon.size.x / 2.0 - (k - 1) * 3.0 + i * 6.0, icon.size.y - 14.0 - i * 4.0), 12.0))
	if cash: var what := lbl("게임 돈", f_body, 11, STEEL); what.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(what)   # (what is bought and what is paid are both in won)
	var name_l := lbl(Store.won(n) if cash else "코인 %d개" % n, f_bold, 16, INK); name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(name_l)
	var b := btn(pack_price(p, cur_), "primary", _coins_buy.bind(p)); b.add_theme_font_size_override("font_size", 19); b.set_meta("pack", n); v.add_child(b)
	if not can: b.disabled = true; b.gui_input.connect(_shut_press.bind(b))
	return panel

func _coins_cur(c: String) -> void:
	if shop_cur() == c and str(Store.settings.get("shopCur", "")) == c: return
	Store.settings.shopCur = c; Store.persist_settings(); render_coins()

## a pack bought: its payment page opened at once (a browser opens a page for a press, not a moment later), its order sent. A gift's page
## (but in a browser) once the server has said that there is such an account
func _coins_buy(p: Dictionary) -> void:
	if cs_order != "" or not Cloud.signed_in() or not bool(cs_info.get("open", false)): return
	var bad := _gift_bad() if cs_gift else ""
	if bad != "":
		cs_msg.text = bad; if cs_id != null: shake(cs_id)
		return
	var o := Cloud.new_order(); var c := shop_cur(); var at_once := not cs_gift or OS.has_feature("web")
	cs_order = o; cs_pack = p; cs_cur = c; cs_t = 0.0; cs_poll = CS_POLL; cs_state = "new"; cs_msg.text = ""
	if at_once: open_link(Cloud.pay_url(o))
	render_coins()
	var r: Dictionary = await Cloud.order(o, pack_n(p), c, cs_kind, str(cs_to.id) if cs_gift else "")
	if cs_order != o: return
	if not bool(r.get("ok", false)): cs_order = ""; cs_state = ""; cs_msg.text = str(r.get("error", "")); render_coins()
	elif not at_once: open_link(Cloud.pay_url(o))

## the order waited for: what it is, how it stands, its page again, and an end to the waiting
func _coins_wait_card() -> void:
	var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", _box(Color(0.1, 0.16, 0.2, 0.55), Color(SODIUM, 0.8), 2, 14)); cs_body.add_child(card)
	var v := vbox(8); card.add_child(v)
	var top := hbox(10); v.add_child(top)
	cs_spin = Control.new(); cs_spin.custom_minimum_size = Vector2(30, 30); cs_spin.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.add_child(cs_spin)
	var sp := cs_spin
	var cash := cs_kind == "cash"
	sp.draw.connect(func() -> void:   # (a coin turning over while it waits, or a note; still with 움직임 줄이기)
		if cash: sp.draw_set_transform(sp.size / 2.0, 0.0, Vector2(1.0 if calm else maxf(0.08, absf(cos(cs_t * 4.0))), 1.0)); bill_draw(sp, Vector2.ZERO, 27.0)
		else: coin_draw(sp, sp.size / 2.0, 13.0, 1.0 if calm else cos(cs_t * 4.0)))
	top.add_child(lbl("%s · %s" % [goods(cs_kind, pack_n(cs_pack)), pack_price(cs_pack, cs_cur)], f_title, 22, INK, true)); (top.get_child(1) as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if cs_gift: v.add_child(lbl("%s에게 선물" % str(cs_to.get("name", "")), f_bold, 15, SODIUM, true))
	var comes := "%s에게 바로 들어가요." % str(cs_to.get("name", "")) if cs_gift else "%s 바로 들어와요." % ("코인이" if cs_kind == "coin" else "게임 돈이")
	var t := "브라우저에 열린 결제 페이지에서 결제를 마쳐 주세요. 결제가 끝나면 " + comes
	if cs_state == "paying": t = "결제를 확인하는 중이에요…"
	elif cs_state == "failed": t = "결제가 되지 않았어요. 결제 페이지에서 다시 할 수 있어요."
	v.add_child(lbl(t, f_body, 13, ALARM if cs_state == "failed" else INK, true))
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 8); v.add_child(row)
	var again := btn("결제 페이지 다시 열기", "primary", _coins_reopen)
	again.add_theme_font_size_override("font_size", 17); row.add_child(again)
	row.add_child(btn("그만 기다리기", "ghost", func() -> void: _coins_stop("")))
	v.add_child(lbl("이 창을 닫아도 결제가 끝나면 %s. 주문번호 %s" % ["선물이 들어가요" if cs_gift else "코인이 들어와요" if cs_kind == "coin" else "게임 돈이 들어와요", cs_order], f_mono, 11, STEEL, true))

func _coins_reopen() -> void:
	if cs_order != "": open_link(Cloud.pay_url(cs_order))

## the order waited for, looked at now and then (_process): every CS_POLL s, never in a fight, for CS_WAIT s at most
func coins_tick(dt: float) -> void:
	if cs_order == "": return
	cs_t += dt
	if cs_spin != null and is_instance_valid(cs_spin) and cs_spin.is_visible_in_tree() and not calm: cs_spin.queue_redraw()
	if cs_looking: return
	cs_poll -= dt
	if cs_t > CS_WAIT: _coins_stop("결제를 확인하지 못했어요. 결제했다면 다음에 계정과 맞출 때 코인이 들어와요." if cs_kind == "coin" and not cs_gift else "결제를 확인하지 못했어요. 결제했다면 계정에는 들어가 있어요."); return
	if cs_poll > 0.0 or fighting(): return
	cs_poll = CS_POLL; _coins_look()
## the game back at the front (main: its window, its tab): the order waited for looked at now (the payment was made meanwhile)
func coins_wake() -> void:
	if cs_order != "": cs_poll = 0.0

func _coins_look() -> void:
	if cs_looking or cs_order == "": return
	cs_looking = true; var o := cs_order
	var r: Dictionary = await Cloud.order_state(o)
	cs_looking = false
	if cs_order != o: return
	if not bool(r.get("ok", false)):
		if int(r.get("status", 0)) == 401: _coins_stop("로그인이 끝났어요. 다시 로그인해 주세요.")
		elif int(r.get("status", 0)) == 404 and cs_t > 20.0: _coins_stop("주문을 찾지 못했어요. 다시 해 주세요.")   # (the order never went: the server not reached as it was sent)
		return   # (the server not reached: looked at again in a moment)
	var st := str(r.get("state", ""))
	match st:
		"paid": _coins_paid(int(r.get("n", 0)), o)
		"expired": _coins_stop("주문 시간이 지났어요. 다시 해 주세요.")
		"refunded": _coins_stop("취소된 주문이에요.")
		"check": _coins_stop("결제 내용을 확인하고 있어요. 문제가 있으면 버그 제보 주소로 주문번호 %s를 알려 주세요." % o)
		_:
			if st != cs_state:
				cs_state = st
				if cur == "coins": render_coins()

func _coins_paid(n: int, o := "") -> void:
	var cash := cs_kind == "cash"; var now := Store.purse() if cash else Store.coins(); var gift := cs_gift; var to := cs_to
	cs_order = ""; cs_state = ""; cs_msg.text = ""; Snd.play("coin")
	if gift:
		notice("%s에게 %s 선물했어요" % [str(to.get("name", "")), Races.josa(goods(cs_kind, n), "을를")], 6.0)
		var s := int(to.get("seat", -1))
		if s >= 0 and Coop.who(s) == str(to.name): Coop.tell_gift(s, o)   # (his game looks for it at once)
	elif cash: notice("게임 돈 %s이 들어왔어요 · 지금 %s" % [Store.won(n), Store.won(now)], 6.0)
	else: notice("코인 %d개가 들어왔어요 · 지금 %d개" % [n, now], 6.0)
	if cur == "coins":
		render_coins(); if not gift: _coins_roll(maxi(0, now - n), now)
	refresh_menu()
## a friend in the room has paid for something for me (Coop: GIFT): which order it is; my account has it, and says so (Cloud.came)
func gift_come(o: String, from: String) -> void:
	cs_from[o] = from; Cloud.order_state(o)
## coins or money this device had not heard of (Cloud.came): a friend's gift, or paid for after the shop was shut or on another device;
## or handed over by a friend, his word of it lost (1.120.0: HAND). Said once; what comes in the middle of a fight, after it
func _came() -> void:
	var by := {}
	for o: String in Cloud.came:
		if o == cs_order: continue   # (the order waited for: _coins_paid says it)
		var who := "\n" if o in ["got", "wgot"] or o.begins_with(Cloud.GIVE) else str(cs_from.get(o, "")); cs_from.erase(o); var a: Array = by.get(who, [0, 0]); a[0 if bool(Cloud.came[o][0]) else 1] += int(Cloud.came[o][1]); by[who] = a
	for who: String in by:
		var s := "게임 " + Coop.sum(by[who][0], by[who][1]) if int(by[who][0]) > 0 else Coop.sum(0, by[who][1])
		if who == "\n": news.push_back("협동에서 친구가 건넨 %s 계정에 들어왔어요 · 코인 내역에서 볼 수 있어요" % Races.josa(s, "이가")); continue
		news.push_back("%s %s 선물했어요" % [Races.josa(who, "이가"), Races.josa(s, "을를")] if who != "" else "%s 계정에 들어왔어요 · 코인 내역에서 볼 수 있어요" % Races.josa(s, "이가"))
	say_news()
func say_news() -> void:
	if news.is_empty() or fighting() or cur == "" or cur == "title": return
	Snd.play("coin"); notice("\n".join(PackedStringArray(news)), 7.0); news.clear()
## the count in the shop rolling up to what came in, with a pop
func _coins_roll(from: int, to: int) -> void:
	var big = cs_body.get_meta("count") if cs_body.has_meta("count") else null
	if not (big is Label) or not is_instance_valid(big) or calm or from == to: return
	var lb: Label = big; var kind := cs_kind
	var tw := lb.create_tween(); tw.tween_method(func(v: float) -> void: lb.text = goods(kind, roundi(v)), float(from), float(to), 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	lb.pivot_offset = Vector2(0, lb.size.y / 2.0)
	var tp := lb.create_tween(); tp.tween_property(lb, "scale", Vector2.ONE * 1.15, 0.12); tp.tween_property(lb, "scale", Vector2.ONE, 0.2)

func _coins_stop(why: String) -> void:
	cs_order = ""; cs_state = ""; cs_msg.text = why
	if cur == "coins": render_coins()

# ================= the coin history (1.91.0) =================
## The owner's B-86: "코인 내역 볼수있는곳 만들어. 언제 몇시 몇분 몇초에 코인을 샀고 어디스테이지에서 몇시에 코인 몇개를 썼고
## 언제 코인이 매일 들어오는 것때문에 몇시에 들어왔는지." Opened from the coin shop's foot (코인 내역): every coin that came and went,
## newest first under its day, to the second in Korea's time (the coins' days are Korea's, whatever the device's clock says of
## where it is): the five at first, each day's free one at midnight, each used (where: the stage; in which mode; a free one or
## one bought), each bought and each refunded (the server's word, signed in: Cloud.orders). Store.coin_history makes the lines;
## here they are drawn CL_PAGE at a time (더 보기 for more), as the tabs pick (전체, 받은 코인, 산 코인, 쓴 코인), a day's
## heading with what came and went that day. Since 1.118.0 (C-38) also what friends handed over in the 내무반 and what was handed to
## them, gifts paid for, and (the tab 게임 돈) the game's money bought, handed over and come. The rows take the focus (a keyboard's arrows, a pad's), the list following it;
## its ring only for a key's or a pad's move (title_keyed), never a finger's or the mouse's
const CL_PAGE := 60
const CL_TABS := [["all", "전체"], ["got", "받은 코인"], ["buy", "산 코인"], ["use", "쓴 코인"], ["won", "게임 돈"]]
const CL_KINDS := {"got": ["start", "day", "take", "got"], "buy": ["buy", "back"], "use": ["use", "old", "give", "gave"], "won": ["wbuy", "wback", "wgive", "wtake", "wgave", "wgot"]}
const WEEKDAYS := ["일", "월", "화", "수", "목", "금", "토"]
var cl_body: VBoxContainer; var cl_msg: Label
var cl_tab := "all"; var cl_show := CL_PAGE
var cl_orders := {}; var cl_asking := false   # the coins bought as the server has them (Cloud.orders) and what changed hands (gives: Cloud.gives, 1.120.0), for whom (who); on its way

func _build_coinlog() -> void:
	var s := sheet("coinlog", "코인 내역", "YRD-LOG", CS_W); cl_body = s[1]; cl_msg = s[3]
	(cl_body.get_parent() as ScrollContainer).follow_focus = true   # (a row given the focus by the arrows or a pad: scrolled into sight)
	var close := btn("닫기", "ghost", back); close.set_meta("first", true); s[2].add_child(close); s[2].move_child(close, 0)

func open_coinlog() -> void:
	if fighting(): return
	cl_tab = "won" if cs_kind == "cash" else "all"; cl_show = CL_PAGE; cl_orders = {}; cl_msg.text = ""   # (asked afresh as it opens: a coin bought since)
	open_sub("coinlog")

func _coinlog_ask() -> void:
	if cl_asking or not cl_orders.is_empty() or not Cloud.signed_in(): return
	cl_asking = true; var who := Cloud.id
	var got := await Cloud.orders()
	if bool(got.get("ok", false)):
		var g := await Cloud.gives()
		if bool(g.ok): got["gives"] = g
		else: got = g   # (one of the two not had: asked again)
	cl_asking = false; got["who"] = who; cl_orders = got
	if cur == "coinlog": render_coinlog()

## a moment in Korea's time: [its day, "2026년 12월 21일 (월)", and its time, "22:15:07"]
static func kst_text(t: float) -> Array:
	var d := Time.get_datetime_dict_from_unix_time(int(floor(t)) + 9 * 3600)
	return ["%d년 %d월 %d일 (%s)" % [int(d.year), int(d.month), int(d.day), WEEKDAYS[int(d.weekday) % 7]], "%02d:%02d:%02d" % [int(d.hour), int(d.minute), int(d.second)]]
## a line of the history in words: [what, more of it, its time ("" none known)]
static func coinlog_words(l: Dictionary) -> Array:
	var t := str(kst_text(float(l.t))[1]) if bool(l.get("sure", false)) else ""
	match str(l.k):
		"start": return ["처음 받은 무료 코인", "코인을 처음 받은 때" if t != "" else "받은 날만 남아 있어요 (1.91.0 전에 받음)", t]
		"day":
			if int(l.n) > 1: return ["매일 무료 코인 %d일치" % int(l.n), "오래된 것은 한 줄로 모았어요", ""]
			return ["매일 무료 코인", "한국 시각 자정마다 1개", t]
		"use":
			var st := int(l.get("st", 0))
			var where := ("%s %s" % [Store.STAGE_TAG[st], Game.STAGES[st].name]) if (Store.STAGE_TAG.has(st) and Game.STAGES.has(st)) else "스테이지 모름"
			var kind := str({"f": "무료 코인", "g": "친구에게 받은 코인", "t": "시험으로 산 코인", "b": "산 코인"}.get(str(l.get("p", "")), "코인"))
			return ["코인 사용 · " + where, "%s%s · %s" % ["친구의 게임 · " if bool(l.get("v", false)) else "", "하드모드" if str(l.get("m", "")) == "h" else "이지모드", kind], t]
		"old": return ["시각이 남지 않은 사용", "1.91.0 전에 썼거나, 최근 %d번보다 오래된 사용" % Store.LOG_KEEP, ""]
		"give", "wgive", "take", "wtake":
			var out_ := str(l.k).ends_with("give"); var whom := str(l.get("who", "")); var test_ := " · 시험으로 산 것" if bool(l.get("test", false)) else ""
			return ["%s%s %s" % [whom if whom != "" else "지금은 없는 계정", "에게 건넨" if out_ else "에게서 받은", "게임 돈" if str(l.k).begins_with("w") else "코인"], ("협동의 내무반에서 건넴" if out_ else "협동의 내무반에서 받음") + test_, t]
		"gave", "wgave", "got", "wgot":
			return ["%s %s" % ["친구에게 건넨" if str(l.k).ends_with("gave") else "친구에게서 받은", "게임 돈" if str(l.k).begins_with("w") else "코인"], "오래된 것은 한 줄로 모았어요" if bool(l.get("folded", false)) else "언제였는지는 기록을 불러오면 볼 수 있어요", ""]
		"buy", "back", "wbuy", "wback":
			var usd := str(l.get("cur", "")) == "USD"
			var price := ("$" + str(l.get("amount", ""))) if usd else Store.won(int(str(l.get("amount", "0")).to_int()))
			var how := "PayPal" if usd else str(l.get("method", ""))
			var more := price + (" · " + how if how != "" else "") + (" · 시험 결제" if bool(l.get("test", false)) else "")
			var won_ := str(l.k).begins_with("w"); var what := goods("cash" if won_ else "coin", int(l.get("all", absi(int(l.n))))); var gift := str(l.get("gift", "")); var who := str(l.get("who", ""))
			if str(l.k).ends_with("back"):
				if gift == "from": return ["취소된 선물 · " + what, "결제가 취소되어 빠졌어요", t]
				return ["환불 · %s%s" % ["선물한 " if gift == "to" else "", what], ("결제가 취소되었어요 · " if gift == "to" else "결제가 취소되어 빠졌어요 · ") + more, t]
			if gift == "from": return ["선물 받은 " + what, ("%s 계정에서 결제해 선물함" % who) if who != "" else "지금은 없는 계정에서 결제해 선물함", t]
			if gift == "to": return ["선물한 " + what, ("%s 계정으로 · " % who if who != "" else "") + more, t]
			return [what + " 구매", more, t]
	return [str(l.k), "", t]
## a line's day, for its heading: Korea's day number; -1, none known (the coins used of which no time is kept)
static func coinlog_day(l: Dictionary) -> int: return -1 if float(l.t) <= Store.OLD_T else Store.kst_day(float(l.t))

func render_coinlog() -> void:
	if cl_body == null: return
	var fo := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var keep := str(fo.get_meta("cl")) if (fo != null and cl_body.is_ancestor_of(fo) and fo.has_meta("cl")) else ""   # (drawn again: the focus stays where it was)
	_hold_scroll(cl_body); clear(cl_body)
	if not cl_orders.is_empty() and str(cl_orders.get("who", "")) != Cloud.id: cl_orders = {}   # (signed in or out since: asked again)
	if Cloud.enabled() and Cloud.signed_in() and cl_orders.is_empty() and not cl_asking: _coinlog_ask.call_deferred()
	var day := Store.today(); var c := Store.coin_rec()
	var here := bool(cl_orders.get("ok", false)); var gv: Dictionary = cl_orders.get("gives", {}) if here else {}
	var lines := Store.coin_history(c, day, cl_orders.orders if here else [], gv)
	# the coins in hand, and how they came and went
	var have := hbox(12); cl_body.add_child(have)
	var icon := Control.new(); icon.custom_minimum_size = Vector2(44, 44); icon.mouse_filter = Control.MOUSE_FILTER_IGNORE; have.add_child(icon)
	icon.draw.connect(func() -> void: coin_draw(icon, icon.size / 2.0, 18.0))
	var hv := vbox(2); hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hv.alignment = BoxContainer.ALIGNMENT_CENTER; have.add_child(hv)
	var big := lbl("지금 코인 %d개" % Store.coins(), f_title, 24, INK); hv.add_child(big); cl_body.set_meta("count", big)
	var got_free := Store.COIN_START + maxi(0, day - int(c.d0)); var bought := Store._sum(c.get("buy")) + Store._sum(c.get("tbuy"))
	var used := Store.coins_gone(c); var had := Store._sum(c.get("got")); var gave := int(c.use.get(Store.GAVE, 0))
	if gv.has("all"):   # (the server's sums: of what was bought too some was handed on, or came from a friend, 1.120.0)
		bought = maxi(0, bought + had - gave - int(gv.all.from.coin) + int(gv.all.to.coin)); had = int(gv.all.from.coin); gave = int(gv.all.to.coin)
	var said := "받은 무료 코인 %d개 · 산 코인 %d개 · 쓴 코인 %d개" % [got_free, bought, used]
	if had > 0: said += " · 친구에게서 받은 코인 %d개" % had
	if gave > 0: said += " · 건넨 코인 %d개" % gave
	var paid := Store._sum(c.get("cash")) + Store._sum(c.get("tcash"))
	if paid > 0: said += " · 산 게임 돈 %s, 그중 남은 돈 %s" % [Store.won(paid), Store.won(Store.coin_cash(c))]
	var sums := lbl(said, f_body, 13, INK, true); hv.add_child(sums); cl_body.set_meta("sums", sums)
	var next := kst_text(float(day + 1) * 86400.0 - 9.0 * 3600.0)
	cl_body.add_child(lbl("시각은 모두 한국 시각이에요 · 다음 무료 코인은 %s %s" % [next[0], next[1]], f_body, 12, STEEL, true))
	# what to show: all, or what came free, what was bought, what was used
	var tabs := HFlowContainer.new(); tabs.add_theme_constant_override("h_separation", 6); tabs.add_theme_constant_override("v_separation", 6); cl_body.add_child(tabs)
	for t: Array in CL_TABS:
		var b := btn(str(t[1]), "ghost", _coinlog_tab.bind(str(t[0]))); b.custom_minimum_size = Vector2(88, 44); b.set_meta("cl", "tab_" + str(t[0])); _tab_look(b, cl_tab == t[0]); tabs.add_child(b)
	_coinlog_buys()
	var shown: Array = lines if cl_tab == "all" else lines.filter(func(l): return (CL_KINDS[cl_tab] as Array).has(l.k))
	if shown.is_empty():
		var none := "아직 산 코인이 없어요." if cl_tab == "buy" else ("아직 쓴 코인이 없어요. 쓰러졌을 때 10초 안에 코인을 쓰면 그 자리에서 다시 일어나요." if cl_tab == "use" else "아직 게임 돈을 사거나 친구와 주고받지 않았어요. 싸워서 번 돈은 여기에 적지 않아요." if cl_tab == "won" else "")
		if none != "": cl_body.add_child(lbl(none, f_body, 13, STEEL, true))
	# each day's heading: what came and went that day (of what is shown)
	var per_day := {}
	for l: Dictionary in shown:
		var dk := coinlog_day(l); var pm: Array = per_day.get(dk, [0, 0, 0, 0])
		if int(l.n) > 0: pm[0] = int(pm[0]) + int(l.n)
		else: pm[1] = int(pm[1]) - int(l.n)
		if int(l.get("w", 0)) > 0: pm[2] = int(pm[2]) + int(l.w)   # (the money apart from the coins)
		else: pm[3] = int(pm[3]) - int(l.get("w", 0))
		per_day[dk] = pm
	var list := vbox(0); list.set_meta("rows", true); cl_body.add_child(list)
	var at_day := -2
	for i in mini(cl_show, shown.size()):
		var l: Dictionary = shown[i]; var dk := coinlog_day(l)
		if dk != at_day: at_day = dk; list.add_child(_coinlog_head(dk, per_day[dk]))
		list.add_child(_coinlog_row(l, i))
	if shown.size() > cl_show:
		var more := btn("더 보기 · %d줄 남음" % (shown.size() - cl_show), "ghost", _coinlog_more); more.set_meta("cl", "more"); cl_body.add_child(more)
	if keep != "": _coinlog_refocus.call_deferred(keep)

## the purchases' line: not signed in (they are the account's), on their way, not had (try again)
func _coinlog_buys() -> void:
	if not Cloud.enabled() or not (cl_tab in ["all", "buy", "won"]): return
	var line := ""; var col := STEEL; var act: Array = []
	if not Cloud.signed_in(): line = "산 코인은 계정에 들어가요. 로그인하면 산 기록도 볼 수 있어요."; act = [] if Coop.on() else [["로그인", open_account]]
	elif cl_orders.is_empty(): line = "산 코인 기록을 불러오는 중…"
	elif not bool(cl_orders.get("ok", false)):
		line = "산 코인 기록을 불러오지 못했어요. 인터넷 연결을 확인해 주세요."; col = ALARM
		act = [["다시 시도", func() -> void: cl_orders = {}; render_coinlog()]]
	if line == "": return
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 8); row.set_meta("buys", true); cl_body.add_child(row)
	var l := lbl(line, f_body, 13, col, true); l.custom_minimum_size.x = 240.0; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(l)
	for a: Array in act:
		var b := btn(str(a[0]), "small", a[1]); b.set_meta("cl", "act_" + str(a[0])); row.add_child(b)

## a day's heading: the day, and what came (+) and went (-) that day
func _coinlog_head(dk: int, pm: Array) -> Control:
	var h := hbox(8); h.custom_minimum_size.y = 34.0; h.set_meta("day", dk)
	var name_l := lbl("시각 모름" if dk < 0 else str(kst_text(float(dk) * 86400.0)[0]), f_bold, 13, STEEL); name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; name_l.size_flags_vertical = Control.SIZE_FILL; h.add_child(name_l)
	var parts: Array = []
	if int(pm[0]) > 0: parts.push_back("+%d" % int(pm[0]))
	if int(pm[1]) > 0: parts.push_back("−%d" % int(pm[1]))
	if int(pm[2]) > 0: parts.push_back("+" + Store.won(int(pm[2])))
	if int(pm[3]) > 0: parts.push_back("−" + Store.won(int(pm[3])))
	var sum_l := lbl("  ".join(parts), f_mono, 12, STEEL); sum_l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; sum_l.size_flags_vertical = Control.SIZE_FILL; h.add_child(sum_l)
	return h

## a line: its time, what it was (and more of it), how many came (+, the vital green) or went (-, the ink); a coin for those
## that came. It takes the focus (the arrows, a pad), its ring only for a key's move
func _coinlog_row(l: Dictionary, i: int) -> Control:
	var w := coinlog_words(l); var cash := int(l.get("w", 0)) != 0; var n := int(l.w) if cash else int(l.n)
	var row := PanelContainer.new(); row.focus_mode = Control.FOCUS_ALL; row.set_meta("cl", "row_%d" % i); row.set_meta("line", l)
	var plain := StyleBoxFlat.new(); plain.bg_color = Color(INK, 0.03 if i % 2 == 0 else 0.0); plain.border_color = LINE; plain.border_width_bottom = 1
	plain.content_margin_left = 10; plain.content_margin_right = 12; plain.content_margin_top = 7; plain.content_margin_bottom = 7
	var ring := plain.duplicate(); ring.border_color = SODIUM; ring.set_border_width_all(2); ring.bg_color = Color(SODIUM, 0.08)
	row.add_theme_stylebox_override("panel", plain)
	row.focus_entered.connect(func() -> void: if title_keyed: row.add_theme_stylebox_override("panel", ring))
	row.focus_exited.connect(func() -> void: row.add_theme_stylebox_override("panel", plain))
	var h := hbox(10); row.add_child(h)
	var time_l := lbl(str(w[2]) if str(w[2]) != "" else "시각 모름", f_mono if str(w[2]) != "" else f_body, 13, INK if str(w[2]) != "" else STEEL); time_l.custom_minimum_size.x = 78.0; h.add_child(time_l)
	time_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; time_l.size_flags_vertical = Control.SIZE_FILL
	var v := vbox(1); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v)
	var what := lbl(str(w[0]), f_bold, 14, INK); what.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; what.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_child(what)
	var sub := lbl(str(w[1]), f_body, 12, STEEL); sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_child(sub)
	if n > 0:
		var ic := Control.new(); ic.custom_minimum_size = Vector2(20, 20); ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ic.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(ic)
		ic.draw.connect(func() -> void: if cash: bill_draw(ic, ic.size / 2.0, 20.0) else: coin_draw(ic, ic.size / 2.0, 8.0))
	var many := Store.won(absi(n)) if cash else str(absi(n))
	var amt := lbl("선물" if n == 0 else ("+" if n > 0 else "−") + many, f_mono if n != 0 else f_body, 13 if n == 0 else 15 if cash else 17, VITAL if n > 0 else STEEL if n == 0 else INK); amt.custom_minimum_size.x = 52.0; amt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	amt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; amt.size_flags_vertical = Control.SIZE_FILL; h.add_child(amt)
	return row

func _coinlog_tab(t: String) -> void:
	if cl_tab == t: return
	cl_tab = t; cl_show = CL_PAGE; _opening = true; render_coinlog(); _opening = false   # (another list: from its top)
	var sc := cl_body.get_parent() as ScrollContainer
	if sc != null: sc.scroll_vertical = 0

func _coinlog_more() -> void:
	var was := cl_show; cl_show += CL_PAGE; render_coinlog()
	_coinlog_refocus.call_deferred("row_%d" % was)   # (on from the first line it brought, where 더 보기 was)

func _coinlog_refocus(key: String) -> void:
	if cur != "coinlog" or (is_touch and not key_mode): return   # (a finger has no use for the focus: 1.65.0)
	for n in cl_body.find_children("*", "Control", true, false):
		if n.has_meta("cl") and str(n.get_meta("cl")) == key and (n as Control).is_visible_in_tree():
			(n as Control).grab_focus(); return

# ================= the records (1.93.0, the owner's) =================
## The owner's C-1: "스테이지 깨면 기록에 가장 적게 쓴 코인으로 하고 코인이 같으면 빨리깬 순으로". A stage's clears in that
## order (Store.records: the fewest coins first, of as many the fastest; Store.REC_KEEP of them): on a clear's result sheet, that
## clear marked 이번 (_over_recs), and from the 메인메뉴, where the stage's 최고 기록 is the way to them (the sheet "records": each
## of the stage's modes under its name). A row: its place, the coins used (a coin, and how many; — not known: a clear from before
## 1.93.0 that may have taken some, or a save code's), its time, its day. Where no coin can be used (the battles: Store.rec_coins)
## the rows have none, and the order is the time's alone
const REC_RULE := "코인 적은 순 · 같으면 빠른 순"
const REC_RULE_T := "빠른 순"   # (where no coin can be used)
const RUN_RULE := "많이 막은 순 · 같으면 코인 적은 순"   # (2-N's runs: Store.runs)
var rc_body: VBoxContainer

## a stage's records' keys, each with its name ("": the stage's own alone): stage 5's and 6-1's modes, 6-2's four peoples, 6-A's
## difficulties, 6-B's battles (its summoning battle by the people)
static func rec_keys(s: int) -> Array:
	match s:
		Store.ST_TOY: return ToyMatch.MODES.map(func(k: String) -> Array: return ["t9" + ("" if k == "sweep" else k.substr(0, 1)), str(ToyMatch.NAMES[k])])
		Store.ST_ELF: return Realm.MODES.map(func(k: String) -> Array: return ["t10" + ("" if k == "solo" else k.substr(0, 2)), str(Realm.NAMES[k])])
		Store.ST_PLAIN: return Races.ORDER.map(func(r: String) -> Array: return [ModePlain.record_of(r), str(Races.R[r].name)])
		Store.ST_ROAD: return RaidLoot.DIFF_ORDER.map(func(k: String) -> Array: return [RaidLoot.time_key(k), str(RaidLoot.DIFF[k].name)])
		Store.ST_ALTAR: return [["t16", "단독 모드"], ["t16sa", str(Realm.NAMES.sanctum)], ["t16si", str(Realm.NAMES.siege)]] + Races.ORDER.map(func(r: String) -> Array: return [ModePlainCaldera.record_of_caldera(r), "건물 소환전 · " + str(Races.R[r].name)])
	return [["t%d" % s, ""]]
## the record the 메인메뉴 shows of a stage: its own; 6-2's, the fastest of its four peoples'. {} for none
func rec_top(s: int) -> Dictionary:
	var top := {}
	for k: Array in (rec_keys(s) if s == Store.ST_PLAIN else [rec_keys(s)[0]]):
		var L := Store.records(str(k[0]))
		if not L.is_empty() and (top.is_empty() or Store.rec_before(L[0], top)): top = L[0]
	return top
## a record in a few words: "코인 0개 · 3:21"; the time alone where no coin can be used, or nobody knows how many
static func rec_words(e: Dictionary, coins: bool) -> String:
	return ("코인 %d개 · " % int(e.c) if coins and int(e.c) >= 0 else "") + Store.fmt_time(float(e.t))
## (2-N, 1.107.0) a run in a few words: "웨이브 9 · 코인 2개"
static func run_words(e: Dictionary) -> String: return "웨이브 %d · 코인 %d개" % [int(e.w), int(e.c)]
func _rec_day(d: int) -> String:
	if d <= 0: return "예전 기록"   # (from before the days were kept)
	var at := Time.get_date_dict_from_unix_time(d * 86400); var now := Time.get_date_dict_from_unix_time(Store.today() * 86400)
	return ("%d년 " % int(at.year) if int(at.year) != int(now.year) else "") + "%d월 %d일" % [int(at.month), int(at.day)]

## the 메인메뉴's cell for the picked stage's best record: pressed, the stage's records (nothing to press where there are none)
func _rec_cell() -> Button:
	var b := Button.new(); b.focus_mode = Control.FOCUS_ALL; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size = Vector2(0, 44)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		var lit: bool = st == "hover" or st == "pressed"; var sb := _box(Color(NIGHT, 0.9 if lit else 0.6), Color(STEEL, 0.95) if lit else (LINE if st == "disabled" else Color(STEEL, 0.55)), 1, 8)
		if st == "focus": sb.draw_center = false; sb.border_color = SODIUM; sb.set_border_width_all(2); sb.set_expand_margin_all(2)
		b.add_theme_stylebox_override(st, sb)
	var v := vbox(2); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	var h := hbox(4); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(h)
	var t := lbl("최고 기록", f_mono, 11, STEEL); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(t)
	d_rec_more = lbl("순위 ›", f_mono, 11, INK); h.add_child(d_rec_more)
	d_best = lbl("—", f_bold, 18, INK); v.add_child(d_best)
	b.pressed.connect(open_records)
	return b
func _rec_cell_say() -> void:
	var top := rec_top(sel); var any: bool = rec_keys(sel).any(func(k: Array) -> bool: return Store.save.best.has(k[0]))
	d_best.text = "—" if top.is_empty() else rec_words(top, Store.rec_coins(str(rec_keys(sel)[0][0])))
	if sel == Store.ST_ENDLESS: var L := Store.runs(); any = not L.is_empty(); d_best.text = run_words(L[0]) if any else "—"   # (2-N: how far you have held)
	d_rec.disabled = not any; d_rec.focus_mode = Control.FOCUS_ALL if any else Control.FOCUS_NONE; d_rec_more.visible = any
## its line at the largest size the cell has room for (18 down to 11 points)
func _rec_cell_fit() -> void:
	var w := (detail.size.x - 2.0 * (detail.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_left - 8.0) / 2.0 - 16.0; var fs := 18
	while fs > 11 and _tw(f_bold, d_best.text, fs) > w: fs -= 1
	d_best.add_theme_font_size_override("font_size", fs)

func _build_records() -> void:
	var s := sheet("records", "기록", "YRD-REC", 560.0); rc_body = s[1]
	(rc_body.get_parent() as ScrollContainer).follow_focus = true   # (a row given the focus by the arrows or a pad: scrolled into sight)
	var close := btn("닫기", "ghost", back); close.set_meta("first", true); s[2].add_child(close); s[2].move_child(close, 0)
func open_records() -> void:
	if in_stage: return
	open_sub("records")
func render_records() -> void:
	if rc_body == null: return
	clear(rc_body)
	var keys := rec_keys(sel); var all_rows: Array = []
	var head := vbox(2); rc_body.add_child(head)
	head.add_child(lbl("스테이지 %s  ·  %s" % [Store.STAGE_TAG[sel], Store.MODE_NAME[Store.mode()]], f_mono, 12, STEEL))   # (each mode's records its own)
	head.add_child(lbl(str(Game.STAGES[sel].name), f_title, 28 if size.y >= 520 else 22, INK, true))
	if sel == Store.ST_ENDLESS and not Store.runs().is_empty():   # (2-N: its runs)
		var box := vbox(0); rc_body.add_child(box); box.set_meta("rec", "runs"); box.add_child(_rec_head("", true, RUN_RULE)); var R := Store.runs()
		for i in R.size():
			var row := _rec_row(R[i], i, true); _rec_focus(row); box.add_child(row); all_rows.push_back(row)
	for k: Array in keys:
		var L := Store.records(str(k[0]))
		if L.is_empty(): continue
		var box := vbox(0); rc_body.add_child(box); box.set_meta("rec", k[0])
		box.add_child(_rec_head(str(k[1]), Store.rec_coins(str(k[0]))))
		for i in L.size():
			var row := _rec_row(L[i], i, Store.rec_coins(str(k[0]))); _rec_focus(row); coop.names_under(row, str(k[0]), L[i]); box.add_child(row); all_rows.push_back(row)
	if all_rows.is_empty(): rc_body.add_child(lbl("아직 깬 기록이 없어요." if sel != Store.ST_ENDLESS else "아직 막은 웨이브가 없어요.", f_body, 13, STEEL, true))
	_rec_in(all_rows)
## the line over a list of records: whose they are, and their order
func _rec_head(name_: String, coins: bool, rule := "") -> Control:
	var h := hbox(10); h.custom_minimum_size.y = 28.0
	var a := lbl(name_ if name_ != "" else "순위", f_bold, 15, INK); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; a.clip_text = true; a.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; h.add_child(a)
	h.add_child(lbl(rule if rule != "" else (REC_RULE if coins else REC_RULE_T), f_body, 12, STEEL))
	for l: Label in h.get_children(): l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.size_flags_vertical = Control.SIZE_FILL
	var end := Control.new(); end.custom_minimum_size.x = 2.0; end.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(end)   # (its words end where the rows' days do, clear of the scroll bar)
	return h
## a row of the records: e, the record; i, its place (-1: this clear, not one of those kept); note, this clear's words where the
## others have their day: it has a bar at its left and the vital green besides (never the colour alone). One of 2-N's runs (w: the
## waves held) has them before its coins, and how many it killed where the others have their time, if there is room for it
func _rec_row(e: Dictionary, i: int, coins: bool, note := "") -> PanelContainer:
	var low := size.y < 520; var now := note != ""   # (a phone's rows closer together)
	var row := PanelContainer.new(); row.set_meta("rank", i); row.set_meta("now", now)
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(VITAL, 0.14) if now else Color(INK, 0.03 if i % 2 == 0 else 0.0); sb.border_color = VITAL if now else LINE
	sb.border_width_bottom = 0 if now else 1; sb.border_width_left = 3 if now else 0
	sb.content_margin_left = 10; sb.content_margin_right = 12; sb.content_margin_top = 1 if low else 5; sb.content_margin_bottom = 1 if low else 5
	row.add_theme_stylebox_override("panel", sb)
	var h := hbox(10); row.add_child(h)
	var put := func(l: Label, w: float) -> void: l.custom_minimum_size.x = w; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.size_flags_vertical = Control.SIZE_FILL; h.add_child(l)
	put.call(lbl("%d위" % (i + 1) if i >= 0 else "—", f_bold, 14 if low else 15, INK if i == 0 or now else STEEL), 34.0)
	var run: bool = e.has("w")
	if run: put.call(lbl("웨이브 %d" % int(e.w), f_bold, 15 if low else 17, INK), 84.0)
	if coins:
		var ic := Control.new(); ic.custom_minimum_size = Vector2(18, 18); ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ic.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(ic)
		ic.draw.connect(func() -> void: coin_draw(ic, ic.size / 2.0, 7.5, 1.0, 1.0 if int(e.c) >= 0 else 0.35))
		put.call(lbl("%d개" % int(e.c) if int(e.c) >= 0 else "—", f_bold, 15 if low else 16, INK if int(e.c) >= 0 else STEEL), 48.0)
	if not run: put.call(lbl(Store.fmt_time(float(e.t)), f_mono, 15 if low else 17, INK), 64.0)
	elif size.x >= 560.0: put.call(lbl("%d마리" % int(e.k), f_body, 13, STEEL), 58.0)
	var d := lbl(note if now else _rec_day(int(e.d) if not run else Store.kst_day(float(e.s))), f_bold if now else f_body, 13 if now else 12, VITAL if now else STEEL); d.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; put.call(d, 40.0)
	return row
## a row that takes the focus (the arrows, a pad: the list scrolls to it), its ring only for a key's move
func _rec_focus(row: PanelContainer) -> void:
	var plain: StyleBoxFlat = row.get_theme_stylebox("panel"); var ring: StyleBoxFlat = plain.duplicate(); ring.border_color = SODIUM; ring.set_border_width_all(2); ring.bg_color = Color(SODIUM, 0.08)
	row.focus_mode = Control.FOCUS_ALL
	row.focus_entered.connect(func() -> void: if title_keyed: row.add_theme_stylebox_override("panel", ring))
	row.focus_exited.connect(func() -> void: row.add_theme_stylebox_override("panel", plain))
## rows coming in one after another, 40 ms apart, after so many seconds (움직임 줄이기: there at once)
func _rec_in(rows: Array, wait := 0.0) -> void:
	if calm or not is_inside_tree(): return
	for i in rows.size():
		var r: Control = rows[i]; r.modulate.a = 0.0
		var tw := r.create_tween().set_ignore_time_scale(true); r.set_meta("in", tw)
		tw.tween_interval(wait + 0.04 * i); tw.tween_property(r, "modulate:a", 1.0, 0.18).set_ease(Tween.EASE_OUT)
func _rec_settle() -> void:
	for n in [rc_body, ov.get("recs")]:
		if n == null: continue
		for r in (n as Node).find_children("*", "PanelContainer", true, false):
			if r.has_meta("in"):
				var tw: Tween = r.get_meta("in"); r.remove_meta("in")
				if tw != null and tw.is_valid(): tw.kill()
			(r as Control).modulate = Color.WHITE

## a clear's records on its result sheet: this clear in its place, marked 이번. All of those kept (Store.REC_KEEP); on a very low
## screen as many as it has room for, this clear always among them (rec_pick). A clear that is none of those kept has a row of its
## own under them, saying why (slower or with more coins than the last of them, or 무적 on a replay: no record)
var ov_most := 0   # how many rows the list was drawn for
func _over_most() -> int: return clampi(int((size.y - 170.0) / 27.0), 3, Store.REC_KEEP + 1) if size.y < 520.0 else Store.REC_KEEP + 1
static func rec_pick(n: int, at: int, most: int) -> Array:
	if n <= most: return range(n)
	if at < most: return range(most)
	return range(most - 2) + [at - 1, at]
func _over_recs(coming := true) -> void:
	var box: VBoxContainer = ov.recs; clear(box)
	if game.stage == Store.ST_ENDLESS: _over_runs(box, coming); return
	var st: Dictionary = game.stats; var key := str(st.get("rec", "")); box.visible = ov.get("clear", false) and key != "" and not Coop.guest()   # (협동: the host's game has it)
	if not box.visible: return
	var coins := Store.rec_coins(key); var at := int(st.get("rank", -1)); var L := Store.records(key); var rows: Array = []
	ov_most = _over_most(); box.add_child(_rec_head("기록", coins))
	for i: int in rec_pick(L.size(), at, ov_most - (1 if at < 0 else 0)):
		rows.push_back(_rec_row(L[i], i, coins, ("이번 · 새 기록" if bool(st.get("record", false)) else "이번") if i == at else "")); coop.names_under(rows[-1], key, L[i])
	if at < 0:
		rows.push_back(_rec_row({"c": int(st.get("coins", 0)), "t": int(st.time), "d": 0}, -1, coins, ("이번 · 무적" if size.y < 520.0 else "이번 · 무적이라 기록 안 함") if Store.no_record() else "이번 · %d위 밖" % Store.REC_KEEP))
	for r: Control in rows: box.add_child(r)
	if coming: _rec_in(rows, COUNT_SEC * 0.5)

## (2-N, 1.107.0) the same of its runs: this one in its place among the best of them
func _over_runs(box: VBoxContainer, coming: bool) -> void:
	var st: Dictionary = game.stats; var L := Store.runs(); var held := int(st.get("waves", 0)); var at := int(st.get("rank", -1)) if held > 0 else -1; var rows: Array = []
	box.visible = held > 0 or not L.is_empty()
	if not box.visible: return
	ov_most = _over_most(); box.add_child(_rec_head("기록", true, RUN_RULE))
	for i: int in rec_pick(L.size(), at, ov_most - (1 if at < 0 else 0)): rows.push_back(_rec_row(L[i], i, true, ("이번 · 새 기록" if bool(st.get("record", false)) else "이번") if i == at else ""))
	if at < 0: rows.push_back(_rec_row({"w": held, "c": int(st.get("coins", 0)), "k": int(st.kills), "s": 0}, -1, true, "이번 · 무적" if Store.no_record() else ("이번" if held == 0 else "이번 · %d위 밖" % Store.REC_KEEP)))
	for r: Control in rows: box.add_child(r)
	if coming: _rec_in(rows, COUNT_SEC * 0.5)

func _build_account() -> void:
	var s := sheet("account", "계정", "YRD-ID", 560.0); ac_body = s[1]; ac_msg = s[3]; ac_head = s[0].get_meta("title")
	ac_ok = btn("로그인", "primary", _account_ok); ac_ok.set_meta("first", true); ac_close = btn("닫기", "ghost", back)
	s[2].add_child(ac_ok); s[2].add_child(ac_close); s[2].move_child(ac_ok, 0); s[2].move_child(ac_close, 1)
	Cloud.changed.connect(_account_changed)

## who is signed in, for the menu's top line
func account_badge() -> String:
	if not Cloud.signed_in(): return "게스트"
	return Cloud.id + (" · 골라야 함" if Cloud.asking() else (" · 연결 안 됨" if Cloud.offline else ""))

func open_account() -> void:
	if not Cloud.enabled() or in_stage or coop.shuts("account"): return
	ac_mode = "ask" if Cloud.asking() else ("me" if Cloud.signed_in() else "in"); ac_msg.text = "다시 로그인해 주세요" if Cloud.lost else ""
	open_sub("account")

## Esc, the phone's back button, 닫기: not while the recovery code is still on show, and from the delete question back to the account
func close_account() -> void:
	if Cloud.busy: return
	if ac_mode == "code": ac_msg.text = "복구 코드를 적어 두었으면 '적어 두었습니다'를 눌러 주세요"; return
	if ac_mode == "del": _account_mode("me"); return
	close_sub()

func _account_mode(m: String) -> void:
	if ac_id != null: ac_last_id = ac_id.text
	ac_mode = m; ac_msg.text = ""; render_account()
	if not is_touch and ac_id != null: _focus_box.call_deferred(ac_id)   # (a phone's keyboard comes up when the box is tapped, not before)

func _focus_box(e) -> void:   # (only what can take it: a window on its way out takes none, _ghost; asked of one, the engine warns)
	if is_instance_valid(e) and (e as Control).is_inside_tree() and (e as Control).is_visible_in_tree() and (e as Control).focus_mode != Control.FOCUS_NONE: (e as Control).grab_focus()

## a box to type in. On a phone the list moves the box to the top when it is tapped, clear of the keyboard
func _field(hint: String, secret := false, max_len := 64) -> LineEdit:
	var e := LineEdit.new(); e.custom_minimum_size = Vector2(0, 46); e.placeholder_text = hint; e.secret = secret; e.max_length = max_len
	e.add_theme_font_override("font", f_bold); e.add_theme_font_size_override("font_size", 16)
	if secret: e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD
	e.text_submitted.connect(func(_t: String) -> void: _account_ok())
	e.focus_entered.connect(func() -> void:
		if not is_touch: return
		var sc := ac_body.get_parent() as ScrollContainer
		if sc != null: sc.set_deferred("scroll_vertical", maxi(0, int(e.position.y) - 6)))
	return e

func _note(t: String, color := STEEL) -> void:
	ac_body.add_child(lbl(t, f_body, 12, color, true))

func _row8() -> HFlowContainer:
	var r := HFlowContainer.new(); r.add_theme_constant_override("h_separation", 8); r.add_theme_constant_override("v_separation", 8); ac_body.add_child(r)
	return r

func render_account() -> void:
	clear(ac_body); ac_id = null; ac_pw = null; ac_pw2 = null; ac_rc = null; ac_state = null
	if ac_mode != "code":   # (the recovery code stays on show until it is put away)
		if Cloud.signed_in(): ac_mode = "ask" if Cloud.asking() else ("del" if ac_mode == "del" else "me")
		elif ac_mode != "up" and ac_mode != "rc": ac_mode = "in"
	_danger(ac_ok, ac_mode == "del"); ac_ok.visible = ac_mode != "ask"; ac_close.visible = ac_mode != "code" and ac_mode != "me"; ac_close.text = "닫기"
	match ac_mode:
		"in":
			ac_head.text = "계정 · 로그인"; ac_ok.text = "로그인"
			ac_id = _field("아이디", false, Cloud.ID_MAX); ac_id.text = ac_last_id; ac_body.add_child(ac_id)
			ac_pw = _field("비밀번호", true, Cloud.PW_MAX); ac_body.add_child(ac_pw)
			var row := _row8()
			row.add_child(btn("회원가입", "small", func() -> void: _account_mode("up")))
			row.add_child(btn("비밀번호를 잊었어요 (복구 코드)", "small", func() -> void: _account_mode("rc")))
			_note("로그인하면 진행 상황이 계정에도 저장되어 휴대폰, PC, 웹 어디서든 같은 아이디로 이어서 할 수 있습니다. 로그인하지 않아도 지금처럼 이 기기에 저장하며 계속 할 수 있습니다.")
		"up":
			ac_head.text = "계정 · 회원가입"; ac_ok.text = "가입하기"
			ac_id = _field("아이디 (영문 소문자, 숫자, 밑줄 · %d~%d자)" % [Cloud.ID_MIN, Cloud.ID_MAX], false, Cloud.ID_MAX); ac_id.text = ac_last_id; ac_body.add_child(ac_id)
			ac_pw = _field("비밀번호 (%d자 이상)" % Cloud.PW_MIN, true, Cloud.PW_MAX); ac_body.add_child(ac_pw)
			ac_pw2 = _field("비밀번호 한 번 더", true, Cloud.PW_MAX); ac_body.add_child(ac_pw2)
			_row8().add_child(btn("이미 계정이 있어요 (로그인)", "small", func() -> void: _account_mode("in")))
			_note("이메일이나 이름은 받지 않습니다. 서버에는 아이디, 알아볼 수 없게 바꾼 비밀번호, 게임 진행 상황, 결제하거나 친구와 주고받은 기록만 저장됩니다. 가입하면 이 기기의 지금 진행 상황이 계정에 저장됩니다.")
		"rc":
			ac_head.text = "계정 · 비밀번호 다시 정하기"; ac_ok.text = "새 비밀번호로 바꾸기"
			ac_id = _field("아이디", false, Cloud.ID_MAX); ac_id.text = ac_last_id; ac_body.add_child(ac_id)
			ac_rc = _field("복구 코드 (XXXX-XXXX-XXXX-XXXX)", false, 40); ac_rc.add_theme_font_override("font", f_mono); ac_body.add_child(ac_rc)
			ac_pw = _field("새 비밀번호 (%d자 이상)" % Cloud.PW_MIN, true, Cloud.PW_MAX); ac_body.add_child(ac_pw)
			ac_pw2 = _field("새 비밀번호 한 번 더", true, Cloud.PW_MAX); ac_body.add_child(ac_pw2)
			_row8().add_child(btn("로그인으로 돌아가기", "small", func() -> void: _account_mode("in")))
			_note("가입할 때 받은 복구 코드로 새 비밀번호를 정합니다. 바꾸면 복구 코드도 새것으로 바뀌고, 로그인해 둔 다른 기기는 모두 로그아웃됩니다.")
		"code":
			ac_head.text = "계정 · 복구 코드"; ac_ok.text = "적어 두었습니다"
			ac_body.add_child(lbl("복구 코드", f_title, 30, INK))
			var cb := PanelContainer.new(); cb.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.9), LINE, 1, 12)); ac_body.add_child(cb)
			cb.add_child(lbl(ac_code, f_mono, 22, SODIUM))
			_row8().add_child(btn("코드 복사", "small", func() -> void:
				DisplayServer.clipboard_set(ac_code)
				if OS.has_feature("web"): JavaScriptBridge.eval("try{navigator.clipboard.writeText(%s)}catch(e){}" % JSON.stringify(ac_code))
				ac_msg.text = "복사했습니다"))
			_note("비밀번호를 잊었을 때 새 비밀번호를 정할 수 있는 하나뿐인 방법입니다. 지금 한 번만 보여 드리니 꼭 적어 두거나 복사해 두세요. 이 코드를 아는 사람은 비밀번호를 바꿀 수 있으니 남에게 보여 주지 마세요.", INK)
		"ask":
			ac_head.text = "계정 · 진행 상황 고르기"; ac_close.text = "나중에"
			_note("이 기기와 계정(%s)의 진행 상황이 다릅니다. 어느 쪽으로 이어서 할지 골라 주세요. 두 모드의 진행 상황을 함께 고르며, 고르지 않은 쪽의 진행 상황은 사라집니다." % Cloud.id, INK)
			var two := GridContainer.new(); two.columns = 2 if size.x >= 560.0 else 1; two.add_theme_constant_override("h_separation", 10); two.add_theme_constant_override("v_separation", 10)   # side by side where there is room: both in sight at once
			two.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ac_body.add_child(two)
			for side in ["device", "account"]:
				var pn := PanelContainer.new(); pn.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.6), LINE, 1, 10)); pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL; two.add_child(pn)
				var pv := vbox(6); pn.add_child(pv)
				var saved_at := Cloud.when(int(Cloud.ask.get("updated", 0)))
				pv.add_child(lbl("이 기기" if side == "device" else ("계정" + (" · 마지막 저장 " + saved_at if saved_at != "" else "")), f_bold, 14, SODIUM))
				for ms: Array in Cloud.summary(Store.stored() if side == "device" else Cloud.ask.get("data", {})):   # (each mode's own: 1.70.0)
					pv.add_child(lbl(str(ms[0]), f_bold, 13, STEEL))
					pv.add_child(lbl(str(ms[1]).replace(" · ", "\n"), f_body, 13, INK, true))   # (a line each: the bag, the stages, the guns)
				pv.add_child(btn("이 기기 것으로 이어 하기" if side == "device" else "계정 것으로 이어 하기", "ghost", func() -> void: _account_choose(side)))
		"me":
			ac_head.text = "계정"; ac_ok.text = "닫기"
			ac_body.add_child(lbl(Cloud.id, f_title, 30, INK))
			ac_state = lbl(Cloud.status_text(), f_body, 13, INK, true); ac_body.add_child(ac_state)
			var row5 := _row8()
			row5.add_child(btn("지금 저장", "small", func() -> void: _account_sync()))
			row5.add_child(btn("로그아웃", "small", func() -> void: _account_out()))
			row5.add_child(btn("계정 삭제", "small", func() -> void: _account_mode("del")))
			_note("진행 상황은 바뀔 때마다 계정에 저장됩니다. 다른 기기에서도 같은 아이디로 로그인하면 이어서 할 수 있습니다. 로그아웃하면 계정의 진행 상황은 계정에만 남고, 이 기기는 처음부터 시작하는 게스트가 됩니다. 비밀번호를 바꾸려면 로그아웃한 뒤 '비밀번호를 잊었어요'에서 복구 코드로 새로 정하세요.")
		"del":
			ac_head.text = "계정 · 삭제"; ac_ok.text = "계정 삭제"; ac_close.text = "취소"
			ac_body.add_child(lbl("계정을 지울까요?", f_title, 30, INK))
			_note("계정(%s)과 계정에 저장된 진행 상황을 서버에서 모두 지웁니다. 되돌릴 수 없습니다. 이 기기에 있는 진행 상황은 그대로 남습니다. 비밀번호를 넣어 확인해 주세요." % Cloud.id, INK)
			if Store.coins_bought() > 0: _note("계정에 산 코인 %d개도 함께 사라집니다. 사라진 코인은 돌려받을 수 없습니다." % Store.coins_bought(), ALARM)   # (they are the account's: 1.86.0)
			if Store.cash() > 0: _note("계정에 산 게임 돈 %s도 함께 사라집니다. 사라진 돈은 돌려받을 수 없습니다." % Store.won(Store.cash()), ALARM)   # (and so is the money bought: 1.118.0)
			if Store.won_got() + Store.coins_got() > 0: _note("친구에게서 받은 %s도 함께 사라집니다." % Coop.sum(Store.won_got(), Store.coins_got()), ALARM)   # (the account's too: 1.120.0)
			ac_pw = _field("비밀번호", true, Cloud.PW_MAX); ac_body.add_child(ac_pw)
	if is_touch and (ac_id != null or ac_pw != null):   # room to move a box up clear of the phone's keyboard
		var sp := Control.new(); sp.custom_minimum_size = Vector2(0, 240); sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; ac_body.add_child(sp)
	_account_busy()

func _account_busy() -> void:
	ac_ok.disabled = Cloud.busy
	for b in ac_body.find_children("*", "Button", true, false): (b as Button).disabled = Cloud.busy
	if Cloud.busy: ac_msg.text = ("비밀번호를 암호로 바꾸는 중… %d%%" % roundi(Cloud.progress * 100.0)) if (Cloud.progress > 0.0 and Cloud.progress < 1.0) else "서버와 이야기하는 중…"

func _account_fail(r: Dictionary) -> void:
	ac_msg.text = str(r.get("error", ""))
	if ac_msg.text != "": Snd.play("empty")
	_account_busy()

func _account_ok() -> void:
	if Cloud.busy: return
	match ac_mode:
		"in":
			ac_last_id = ac_id.text
			var r: Dictionary = await Cloud.sign_in(ac_id.text, ac_pw.text)
			if not r.ok: _account_fail(r); return
			Snd.play("buy")
			if title_login and not Cloud.asking(): _title_in(); return   # (from the 초기화면's 로그인: on into the mode played last)
			ac_mode = "me"; ac_msg.text = "" if Cloud.asking() else "로그인했습니다"; render_account()
		"up":
			ac_last_id = ac_id.text
			if ac_pw.text != ac_pw2.text: _account_fail({"error": "비밀번호가 서로 다릅니다"}); return
			var r2: Dictionary = await Cloud.sign_up(ac_id.text, ac_pw.text)
			if not r2.ok: _account_fail(r2); return
			Snd.play("buy"); ac_code = str(r2.get("recovery", "")); ac_mode = "code"; ac_msg.text = "가입했습니다 · 복구 코드를 적어 두세요"; render_account()
		"rc":
			ac_last_id = ac_id.text
			if ac_pw.text != ac_pw2.text: _account_fail({"error": "비밀번호가 서로 다릅니다"}); return
			var r3: Dictionary = await Cloud.recover(ac_id.text, ac_rc.text, ac_pw.text)
			if not r3.ok: _account_fail(r3); return
			Snd.play("buy"); ac_code = str(r3.get("recovery", "")); ac_mode = "code"; ac_msg.text = "비밀번호를 바꿨습니다 · 새 복구 코드를 적어 두세요"; render_account()
		"code":
			ac_code = ""
			if title_login and not Cloud.asking(): _title_in(); return   # (signed up, or a new password, from the 초기화면's 로그인)
			ac_mode = "me"; ac_msg.text = "" if Cloud.asking() else "로그인했습니다 · 진행 상황이 계정에 저장됩니다"; render_account()
		"me": close_sub()
		"del":
			var r4: Dictionary = await Cloud.delete_account(ac_pw.text)
			if not r4.ok: _account_fail(r4); return
			Snd.play("reload0"); ac_mode = "in"; ac_msg.text = "계정을 지웠습니다 · 이 기기의 진행 상황은 그대로입니다"; render_account()

func _account_choose(side: String) -> void:
	if Cloud.busy: return
	await Cloud.choose(side)
	if Cloud.asking(): ac_msg.text = "서버에 연결하지 못했습니다. 잠시 뒤에 다시 골라 주세요."; Snd.play("empty"); render_account(); return
	Snd.play("buy")
	if title_login: _title_in(); return   # (the choice made on the way in from the 초기화면's 로그인)
	ac_mode = "me"; ac_msg.text = "이 기기의 진행 상황을 계정에 저장했습니다" if side == "device" else "계정의 진행 상황을 불러왔습니다"; render_account()

func _account_sync() -> void:
	if Cloud.busy: return
	await Cloud.sync_now()
	ac_msg.text = "" if (Cloud.asking() or not Cloud.signed_in()) else ("서버에 연결하지 못했습니다" if Cloud.offline else "계정에 저장했습니다"); render_account()

func _account_out() -> void:
	if Cloud.busy: return
	var back: bool = await Cloud.sign_out()   # (1.85.1: the account's progress stays on the account, and the device starts again as a new player's)
	ac_mode = "in"; ac_msg.text = "로그아웃했습니다 · " + ("이 기기는 처음부터 시작합니다" if back else "이 기기의 진행 상황은 그대로입니다"); render_account()

## the account has changed under the screens: the menu's top line and the settings follow, the account's own screen keeps
## what is being typed, and a choice that turns up while the menu is on show opens by itself
func _account_changed(what: String) -> void:
	if what == "sign" and not Cloud.signed_in(): cs_order = ""; cs_state = ""   # (signed out: the order waited for is the account's, not this device's to wait on, 1.86.0)
	if what == "busy":
		if cur == "account": _account_busy()
		return
	if what == "came": _came(); return   # (coins or money this device had not heard of, 1.118.0)
	if what == "ask" and Coop.on(): ask_after = true
	if what == "applied" or what == "guest" or (what == "mode" and not in_stage): on_settings.call()   # (the guns' parts and paint, the menu's numbers; the mode chosen later on another device; signed out, a new player's progress, 1.85.0 and 1.85.1)
	if cur == "title": refresh_title()
	elif cur == "menu":
		refresh_menu()
		if what == "ask" and not in_stage and not Coop.on(): open_account()
	elif cur == "settings": render_settings()
	elif cur == "coins" and what != "busy": render_coins()   # (signed in or out, the coins come down: 1.86.0)
	elif cur == "shop" and what == "coin": render_shop()   # (money bought is money to spend there, 1.118.0)
	elif cur == "coinlog" and what != "busy": render_coinlog()   # (the same for the coin history: 1.91.0)
	elif cur == "records" and what != "busy": render_records()   # (the progress of another device came down: 1.93.0)
	elif cur == "account" and not Cloud.busy:
		if what == "sync" and ac_mode != "ask":
			if ac_state != null: ac_state.text = Cloud.status_text()
		elif ac_mode != "code": render_account()

# ================= the briefing =================
func _build_brief() -> void:
	var s := sheet("brief", "작전 브리핑 · 위에서 본 지도", "스테이지 1", 760.0); br_body = s[1]; br_code = s[0].get_meta("code")
	br_title = lbl("", f_title, 36, INK, true); br_body.add_child(br_title)   # (wrapped, 1.101.0: 6-A's long one pushed the window off a narrow screen)
	br_box = BoxContainer.new(); br_box.vertical = true; br_box.add_theme_constant_override("separation", 14); br_body.add_child(br_box)
	br_map = Control.new(); br_map.custom_minimum_size = Vector2(260, 260); br_map.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; br_box.add_child(br_map)
	br_map.draw.connect(func() -> void: tac.draw(br_map, br_map.size))
	br_side = vbox(10); br_box.add_child(br_side)
	br_modes = _flow(); br_modes.alignment = FlowContainer.ALIGNMENT_BEGIN; br_modes.add_theme_constant_override("h_separation", 10); br_modes.add_theme_constant_override("v_separation", 14); br_side.add_child(br_modes)
	br_modes.draw.connect(func() -> void:   # the shelf's plank under each row of packages
		if sel != Store.ST_TOY: return
		var rows := {}
		for c in br_modes.get_children():
			if c is Control and (c as Control).visible: rows[roundi((c as Control).position.y + (c as Control).size.y)] = true
		for y in rows: ToyKit.plank(br_modes, Rect2(-4.0, float(y) - 6.0, br_modes.size.x + 8.0, 9.0)))
	korea_ui.brief_row(br_side)   # (stage 8's roster, 1.117.0)
	br_leg_h = _flow(); br_side.add_child(br_leg_h); br_leg_v = vbox(6); br_side.add_child(br_leg_v)
	br_guns = BatteryCard.new(self); br_guns.visible = false; br_side.add_child(br_guns)   # (최종장1's Vulcans and men to buy, 1.110.0)
	br_fight = AssaultCard.new(self); br_fight.visible = false; br_side.add_child(br_fight)   # (최종장2's five goals, and which to begin from, 1.110.0)
	br_gear = lbl("", f_body, 13, SODIUM, true); br_side.add_child(br_gear); br_note = lbl("", f_body, 13, INK, true); br_side.add_child(br_note)
	br_god = CheckBox.new(); br_god.add_theme_font_override("font", f_body); br_god.add_theme_font_size_override("font_size", 14); br_god.custom_minimum_size = Vector2(0, 44); br_side.add_child(br_god)
	br_god.toggled.connect(func(on: bool) -> void: Store.settings.god = on; Store.persist_settings(); on_settings.call())
	br_god_note = lbl("", f_body, 12, STEEL, true); br_side.add_child(br_god_note)
	br_go = btn("출동", "primary", func() -> void: _deploy()); br_go.set_meta("first", true)
	var b1 := btn("상점", "ghost", func() -> void: shop_ctx = sel; open_sub("shop")); var b2 := btn("무기 편성", "ghost", func() -> void: open_sub("loadout")); var b3 := btn("돌아가기", "ghost", func() -> void: do_menu.call())
	for i in 4: s[2].add_child([br_go, b1, b2, b3][i]); s[2].move_child([br_go, b1, b2, b3][i], i)
	br_wait = s[3]

## the computer's own game, the first time it comes to a stage after it was installed: its looks are being made ready behind the
## briefing (Rehearsal), and the frames are long. Beside 출동, how far that is (k: 0 to 1; below 0: nothing to tell), 1.106.0
func making(k: float) -> void:
	var t := "" if k < 0.0 else "처음 한 번만 그림을 준비합니다 · %d%% · 끝난 뒤 출동하면 끊기지 않습니다" % int(k * 100.0)
	if br_wait.text != t: br_wait.text = t

func open_brief(stage: int) -> void:
	sel = stage; game.begin(stage); tac.setup(stage); back_stack.clear(); if br_box.vertical == brief_aside(): _layout_maps(); _size_panel(screens.brief)
	show_screen("brief"); _legend(br_leg_h, br_leg_v, false)
	br_code.text = "스테이지 " + Store.STAGE_TAG[stage]; br_title.text = Game.STAGES[stage].name + (" · " + ToyMatch.SHORT[game.tm.key] if game.tm != null else (" · " + game.rm.mode.mode_name() if game.rm != null else ""))
	if game.rm != null and game.rm.key == "plain": br_title.text = Game.STAGES[stage].name + " · " + str(Races.R[Realm.picked_race()].name) + "로 출전"
	br_note.text = Game.STAGES[stage].intro + (("\n동물 %d마리 · 감시탑 체력 10,000" % game.goal if stage == 7 else ("\n" + game.boss_msg if Store.ship(stage) == "bridge" or stage == Store.ST_GIANT or stage == Store.ST_DUEL else ("\n적 %d%s" % [game.goal, Game.STAGES[stage].unit] if game.boss == null else "\n" + game.boss_msg + "\n적 %d · 보스 1" % (game.goal - 1)))) if game.goal > 0 else "")   # (4-2: the gold bee alone; 2-2: the giant, 1.102.0)
	if game.tm != null: br_note.text = game.tm.mode.brief() + ("\n이미 이긴 모드라 다시 하기 보상은 없습니다" if game.replay else "\n첫 승리 보너스 " + Store.won(game.tm.mode.bonus()))
	if game.team_rm() != null: br_note.text = "\n".join(PackedStringArray(game.rm.mode.brief())) + ("\n이미 이긴 모드라 다시 하기 보상은 없습니다" if game.replay else "\n첫 승리 보너스 " + Store.won(game.rm.mode.bonus()))
	elif game.lone(): br_note.text += "\n" + "\n".join(PackedStringArray(game.rm.mode.brief()))   # (on your own: the stage as it was, fought as your people)
	if game.rm != null and game.rm.mode is ModeRaid and game.replay: br_note.text = "\n".join(PackedStringArray(game.rm.mode.brief())) + "\n이 난이도는 이미 이겼습니다 · 돈은 없고, 토벌 보상(소재·주화·유물)은 이길 때마다"
	if game.rm != null and game.rm.key == "plain": br_note.text = "\n".join(PackedStringArray(game.rm.mode.brief())) + game.rm.mode.race_note(game.replay)
	if Store.realm(stage) != "": br_note.text += "\n" + Game.st6_gear(stage)   # (stage 6: nothing from the boss fights is needed, the owner's, 1.30.0)
	_brief_god(); _mode_buttons(stage); korea_ui.brief_show(stage); br_map.queue_redraw()

## 무적 on the briefing: in developer mode, or (1.51.0, the owner's) where you have won before: the stage, its team mode, 6-A's
## difficulty, or 6-2 as the people you picked (Game.replay: what pays nothing again). What such a run leaves out is said under it
func _brief_god() -> void:
	var dev: bool = Store.settings.dev; var can: bool = dev or game.replay
	br_god.visible = can; br_god_note.visible = can and not dev
	if not can: return
	br_god.set_pressed_no_signal(bool(Store.settings.god)); br_god.text = "무적 · 개발자 모드" if dev else "무적"
	var raid: bool = game.rm != null and game.rm.mode is ModeRaid; var plain: bool = game.rm != null and game.rm.key == "plain"
	var where := "이긴 난이도라" if raid else ("이 종족으로 깬 판이라" if plain else ("이긴 모드라" if (game.tm != null or game.team_rm() != null) else "깬 스테이지라"))
	br_god_note.text = where + " 개발자 모드가 아니어도 무적을 켤 수 있습니다 · 무적을 켠 판은 " + ("등급 기록과 토벌 보상을 남기지 않습니다" if raid else
		("최고 기록을 남기지 않습니다" if (game.tm != null or game.team_rm() != null) else "최고 기록을 남기지 않고, 보물상자도 새 총을 주지 않습니다"))
	if Law.race() != "" and Law.left().has(sel): br_god_note.text += " · 법칙의 진행에도 넣지 않습니다"   # (stage 6's law, 1.101.0: Game._law_win)

## a button that is a picture: `paint` draws it (it is handed the button), a press calls `cb`
func _pack(min_size: Vector2, paint: Callable, cb: Callable = Callable()) -> Button:
	var b := Button.new(); b.focus_mode = Control.FOCUS_ALL; b.custom_minimum_size = min_size
	for st in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func() -> void: paint.call(b))
	for sg in [b.mouse_entered, b.mouse_exited, b.focus_entered, b.focus_exited]: (sg as Signal).connect(b.queue_redraw)
	if cb.is_valid(): b.pressed.connect(cb)
	return b

## how big a mode's package is on this screen: four to the row beside (or under) the map, two when there is no room for four
func _pack_size() -> Vector2:
	var short := size.x > size.y and size.y <= 600.0; var inner := minf(980.0 if short else 760.0, size.x - 16.0) - 32.0
	var room := inner - 24.0 - ((maxf(minf(size.y - 140.0, size.x * 0.56), 140.0) + 14.0) if short else 0.0)   # (less the sheet's scroll bar; on a short screen the map takes its square first)
	var per := 4 if room >= 430.0 else 2; var w := clampf(floorf((room - (per - 1) * 10.0) / per), 96.0, 160.0)
	return Vector2(w, roundf(w * (0.98 if short else 1.08)))

## stage 5's modes, as packages on a toy shop's shelf: each a card with what the mode is about under a clear bubble, its
## name and a price tag (the first win's bonus); the one picked edged in yellow. A press tears another open (a rip, and
## what is inside springs out) and builds the room for it
var _torn := ""
func _mode_buttons(stage: int) -> void:
	clear(br_modes); br_modes.visible = stage == Store.ST_TOY or stage == Store.ST_ELF or stage == Store.ST_PLAIN or stage == Store.ST_ROAD or stage == Store.ST_ALTAR or Store.ship(stage) == "hall"
	if Store.ship(stage) == "hall": _zerog_note(); return
	if stage == Store.ST_ELF: _realm_buttons(); return
	if stage == Store.ST_ALTAR: _altar_buttons(); return
	if stage == Store.ST_PLAIN or stage == Store.ST_ROAD: _realm_buttons(false); return   # (6-2: no modes, only your people and your bomb; 6-A: the one of the party you start as)
	if stage != Store.ST_TOY: return
	var cur_mode := ToyMatch.picked(); var ps := _pack_size()
	for k: String in ToyMatch.MODES:
		var won: bool = Store.save.cleared.has(Store.ST_TOY) if k == "sweep" else Store.save.best.has("t%d%s" % [stage, k.substr(0, 1)])
		var tag: String = ("장난감 %d개" % int(Game.STAGES[Store.ST_TOY].goal)) if k == "sweep" else ("다시 하기" if won else "첫 승리 +" + Store.won(ToyMode.new().bonus()))
		var b := _pack(ps, func(c: Button) -> void:
			ToyKit.pack(c, c.size, ToyMatch.NAMES[k], Color(str(ToyKit.MODE_CARD[k])), tag, k == cur_mode, c.is_hovered() or c.has_focus(), won, func(r: Rect2) -> void: ToyKit.scene(c, k, r), float(c.get_meta("pop", 0.0))),
			func() -> void: _pick_mode(k))
		b.set_meta("mode", k); b.tooltip_text = ToyMatch.NAMES[k]; br_modes.add_child(b)
		if k == cur_mode and _torn == k and is_inside_tree():
			b.create_tween().tween_method(func(v: float) -> void: b.set_meta("pop", v); b.queue_redraw(), 0.0, 1.0, 0.5)   # (bound to the package: gone with it, as 출동 pressed in that half second frees it, 1.102.0)
	_torn = ""

func _pick_mode(k: String) -> void:
	if ToyMatch.picked() == k: return
	Store.settings.toyMode = k; Store.persist_settings(); Snd.play("toy_rip"); _torn = k; open_brief(sel)

func _brief_gear() -> void:
	br_guns.visible = sel == Store.ST_FINAL; br_fight.visible = sel == Store.ST_FINAL2   # (first of all: other stages leave early below, and the last briefing's card must not stay)
	if br_fight.visible: br_fight.render()
	if sel == Store.ST_KOREA:   # (stage 8: nothing to fight with, a war to film)
		br_gear.text = "이기고 지는 판이 아닙니다 · 무기, 코인, 기록과 상관없습니다" + ("" if is_touch else "\n" + WarUi.KEYS); br_gear.add_theme_color_override("font_color", SODIUM); br_go.disabled = false; return
	if sel == Store.ST_BARRACKS:   # (stage 8-2, 1.117.0: home)
		br_gear.text = "싸우는 곳이 아닙니다 · 총은 총기함에 넣어 둡니다 · 코인, 기록과 상관없습니다"; br_gear.add_theme_color_override("font_color", SODIUM); br_go.disabled = false; return
	if Store.realm(sel) != "":   # (stage 6: your people's own arms, not the layout; on your own too since 1.101.0)
		var R: Dictionary = Races.R[Realm.picked_race()]
		var blade := "망치" if Realm.picked_race() == "dwarf" else "단검"   # (a dwarf's is his rune hammer, 1.102.0)
		br_gear.text = "%s · %s · 룬 %s · 연금술 폭탄\n좌클릭 공격 · 우클릭 특수 · Shift 이동기 · Q(또는 G) 폭탄 · V %s · F 튕겨내기 · X 비전 비기 · B 룬 제단(%s)" % [str(R.name), str(R.weapon), blade, blade, "준비 시간이나 우리 건물 곁" if sel == Store.ST_PLAIN else ("캠프와 탑 꼭대기의 제단 곁" if sel == Store.ST_ROAD else "준비 시간")]
		if sel == Store.ST_ROAD: br_gear.text = "%s 출전 · 나머지 세 종족은 인공지능 동료\n" % Races.josa(str(R.name), "으로") + br_gear.text.get_slice("\n", 1)
		if (sel == Store.ST_ELF and Realm.picked() == "solo") or (sel == Store.ST_ALTAR and Realm.picked_altar() == "solo"):   # (on your own: no altar to cut runes at)
			br_gear.text = "%s 출전 · %s · 전장에는 나 혼자\n좌클릭 공격 · 우클릭 특수 · Shift 이동기 · Q(또는 G) 폭탄 · V %s · F 튕겨내기 · X 비전 비기" % [Races.josa(str(R.name), "으로"), str(R.weapon), blade]
		br_gear.add_theme_color_override("font_color", SODIUM); br_go.disabled = false; return
	if Store.is_toy(sel):   # (first: the toy room's nine toy guns are not the layout, and its flamethrower is no gun of Weapons.LIST; 5-1's kitchen the same, sweep only)
		var k := ToyMatch.picked() if ToyMatch.offered(sel) else "sweep"
		br_gear.text = "장난감 무기 9종 · 1-9번 키 · 1번 %s (차례는 무기 편성에서 바꿉니다)" % Toys.NAMES[Store.toys()[0]] + {"rush": " · 건전지를 들면 다트 권총과 30cm 자만", "escort": " · 화물칸 탄약 상자에서 보급", "freeze": " · 탄산 캔 G"}.get(k, ""); br_go.disabled = false; return
	if sel == Store.ST_DUEL:   # (1-3: the light-saber alone, 1.107.0)
		br_gear.text = "1-1에서 얻은 광선검 한 자루 · 총과 던지는 무기, 제트백팩은 못 씁니다" + (" · 응애는 지켜만 봅니다" if str(Store.save.get("mite", "")) == "spared" and MitePal.mode() != "stow" else "") + "\n" + ("오른쪽 버튼 셋 · 베기 · 막기(닿기 직전이면 받아치기) · 피하기" if is_touch else "%s 베기 · %s 막기(닿기 직전이면 받아치기) · %s 피하기" % ([Pad.label(-2, pad_ps), Pad.label(-1, pad_ps), Pad.label(JOY_BUTTON_A, pad_ps)] if pad else ["좌클릭", "우클릭", "Space"]))
		br_gear.add_theme_color_override("font_color", SODIUM); br_go.disabled = false; return
	if sel == Store.ST_FINAL:   # (최종장1, 1.110.0: you sit at the Vulcan; your own guns are for when you get down)
		br_guns.render(); var hand: Array = game.layout().filter(func(id) -> bool: return id != null).map(func(id) -> String: return str(Weapons.LIST[id].short))
		br_gear.text = "발칸포 · 탄띠 %d발 · 새 탄띠는 1분 · 오래 쏘면 과열\n" % Flak.BELT + ("사격 · 확대 · 탄띠 · 신궁 · 내리기 버튼" if is_touch else ("좌클릭 사격 · 우클릭 확대 · R 탄띠 갈기 · F 신궁 · E 내리기" if not pad else "%s 사격 · %s 확대 · %s 탄띠 갈기 · %s 신궁 · %s 내리기" % [Pad.label(-2, pad_ps), Pad.label(-1, pad_ps), Pad.label(JOY_BUTTON_X, pad_ps), Pad.label(JOY_BUTTON_RIGHT_SHOULDER, pad_ps), Pad.label(JOY_BUTTON_DPAD_UP, pad_ps)])) \
			+ ("\n내려오면 쓰는 총 · " + " · ".join(PackedStringArray(hand)) if not hand.is_empty() else "")
		br_gear.add_theme_color_override("font_color", SODIUM); br_go.disabled = false; return
	var ready := []; var lo := game.layout()
	for i in 7:
		if lo[i] != null: ready.push_back("%d %s" % [i + 1, Weapons.LIST[lo[i]].short] + (" (빌림)" if sel == Store.ST_FINAL2 and lo[i] == "rifle" and Assault.lends_to(game.bonus_guns) else ""))
	var fit := Meta.fits(sel); var lack := Meta.must_missing(sel)
	br_gear.text = ("지도 오른쪽 아래 구석(동남쪽 끝)에 내립니다\n" if sel == Store.ST_ARMED else "") + ("출동하면 쓸 무기 · " + " · ".join(ready) if not ready.is_empty() else "넣은 무기가 없습니다 · 무기를 하나 이상 넣어야 출동할 수 있습니다") + "\n권장 스펙 · " + ("적합" if fit else "부적합")
	if not lack.is_empty(): br_gear.text += " · 필수 장비 없음: " + ", ".join(lack.map(func(id): return Meta.name_of(id))) + " · 상점에서 살 수 있습니다"   # (1.57.0: 4-3's jetpack)
	br_gear.add_theme_color_override("font_color", SODIUM if fit else ALARM); br_go.disabled = ready.is_empty()

func _deploy() -> void:
	game.guns.reset(game.layout()); game.guns.none = game.guns.none or game.seated()   # what the shop and the layout changed since the briefing opened (at 최종장1's Vulcan your hands are full all the same, 1.110.0)
	if game.guns.none and game.rm == null and game.stage != Store.ST_DUEL and game.stage != Store.ST_FINAL and not (sel in [Store.ST_KOREA, Store.ST_BARRACKS]): return   # (1-3: with the light-saber alone, 1.107.0)
	if game.stage == Store.ST_FINAL2: game.world.field.fight.ready()   # (from the goal picked on its card, the lent rifle in hand, 1.110.0)
	game.deployed = true   # (from here on the rentals are used: they go back when the stage ends)
	back_stack.clear(); show_screen(""); do_deploy.call()

## (협동: the host has sent everybody off: Coop, CoopPlay.begin)
func deploy_now() -> void:
	if not Store.is_toy(game.stage) and game.layout().all(func(x) -> bool: return x == null): Store.save.loadout[0] = "pistol"   # (nobody is left behind for an empty layout: the pistol is everybody's)
	_deploy()

# ================= the tactical map =================
func _flow() -> HFlowContainer:
	var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 14); f.add_theme_constant_override("v_separation", 6); f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return f

## what each mark on the map means: a row of items under the map, or a column beside it on a short screen; a column taller
## than the map beside it (5-3's nine kinds, its airship and the rest: thirteen lines and more, 1.90.0, the guide's 9.4) in two,
## worked out from the count (legend_cols: the skill's 9b)
const LEG_GAP := 6.0; const LEG_COLS_GAP := 18
func _legend(h: HFlowContainer, v: VBoxContainer, live: bool) -> void:
	clear(h); clear(v); v.set_meta("live", live)
	var items: Array = tac.legend(live); var m: Control = mp_map if v == mp_leg_v else br_map
	var cols := legend_cols(items.size(), m.custom_minimum_size.y if m != null else 0.0, leg_row()) if v == mp_leg_v or not StagePack.is_final(sel) else 2   # (최종장's briefings have more than the legend beside their map, 1.110.0)
	var per := ceili(items.size() / float(cols)); var outs: Array = [v]
	if cols > 1:
		var two := hbox(LEG_COLS_GAP); v.add_child(two); outs.clear()
		for i in cols:
			var cv := vbox(int(LEG_GAP)); cv.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; two.add_child(cv); outs.push_back(cv)
	for n in items.size():
		var it: Array = items[n]
		for box: Container in [h, outs[mini(n / per, outs.size() - 1)]]:
			var row := hbox(6); var ic := Control.new(); ic.custom_minimum_size = Vector2(18, 18); ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			ic.draw.connect(func() -> void: tac.legend_icon(ic, it)); row.add_child(ic); row.add_child(lbl(str(it[1]), f_body, 12, Color("cfd5e0"))); box.add_child(row)
	var by := map_short if v == mp_leg_v else brief_aside(); h.visible = not by; v.visible = by
## a legend line's height: its icon's 18, or its words' line if taller
func leg_row() -> float: return maxf(18.0, f_body.get_height(12) if f_body != null else 18.0)
## how many columns the legend beside a short screen's map takes: one while its lines fit the map's height, else two
static func legend_cols(n: int, room: float, row: float) -> int:
	return 1 if room <= 0.0 or n * (row + LEG_GAP) - LEG_GAP <= room else 2

func _build_map() -> void:
	var s := sheet("map", "작전 지도", "처치 0 / 100", 760.0); var body: VBoxContainer = s[1]; mp_code = s[0].get_meta("code"); mp_hint = s[3]
	mp_box = BoxContainer.new(); mp_box.vertical = true; mp_box.add_theme_constant_override("separation", 14); body.add_child(mp_box)
	mp_map = Control.new(); mp_map.custom_minimum_size = Vector2(260, 260); mp_map.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; mp_box.add_child(mp_map)
	mp_map.draw.connect(func() -> void: tac.draw(mp_map, mp_map.size))
	mp_side = vbox(10); mp_box.add_child(mp_side); mp_leg_h = _flow(); mp_side.add_child(mp_leg_h); mp_leg_v = vbox(6); mp_side.add_child(mp_leg_v)
	var b := btn("닫기", "primary", func() -> void: do_map_close.call()); b.set_meta("first", true); s[2].add_child(b); s[2].move_child(b, 0)
	mp_hint.add_theme_color_override("font_color", STEEL)

## the map screen, over the paused fight
## 4-3's briefing: how you move in the hall once its gravity is gone (by your guns' kick, and kicking off what you touch; 1.39.0
## let you pick a spacesuit's thrusters instead, which the owner took out, 1.40.0), and (1.57.0, the owner's) the jetpack, its
## must, which flies you there every way at will: red when you have none
func _zerog_note() -> void:
	var box := vbox(8); box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; br_modes.add_child(box)
	box.add_child(lbl("무중력 이동 · 2페이즈", f_mono, 11, STEEL))
	box.add_child(lbl(Player.zg_hint(), f_body, 12, INK, true))
	var has_jet := Meta.has("jet")
	var jl := lbl("제트백팩 (필수) · 점프를 두 번 눌러 켜면 " + Player.jet_zg_hint(is_touch) + " · 무중력에서는 연료가 닳지 않고 중력이 돌아오면 꺼집니다 · 1페이즈에서 켜면 10초 뒤 꺼지니 아껴 두세요"
		+ ("" if has_jet else "\n제트백팩이 없습니다 · 상점에서 살 수 있습니다"), f_body, 12, INK if has_jet else ALARM, true)
	jl.set_meta("jet_note", true); box.add_child(jl)

## stage 6-1's choices on the briefing: the wood on your own, or one of the two team battles; for a battle, your people and
## the alchemical bomb you carry
func _realm_buttons(modes := true) -> void:
	var box := vbox(8); box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; br_modes.add_child(box)
	var cur := Realm.picked()
	var row := func(title: String, items: Array, picked: String, cb: Callable) -> void:
		box.add_child(lbl(title, f_mono, 11, STEEL))
		var f := _flow(); f.alignment = FlowContainer.ALIGNMENT_BEGIN; f.add_theme_constant_override("h_separation", 8); box.add_child(f)
		for it: Array in items:
			var b := btn(str(it[1]), "primary" if it[0] == picked else "ghost", func() -> void: cb.call(str(it[0])))
			b.set_meta("pick", it[0]); f.add_child(b)
	if modes:
		row.call("작전", Realm.MODES.map(func(k): return [k, Realm.NAMES[k]]), cur, func(k: String) -> void: _pick_setting("realmMode", k))
		if cur == "solo": box.add_child(lbl("단독 모드 · " + ModeLone.line_of(Realm.picked_race(), false), f_body, 12, INK, true))
	_realm_rows(box, row)

## your people (its weapon, passive, Shift and ultimate told) and your bomb; 6-A's difficulty
func _realm_rows(box: VBoxContainer, row: Callable) -> void:
	var race := Realm.picked_race(); var bomb := Realm.picked_bomb()
	row.call("종족", Races.ORDER.map(func(r): return [r, Races.R[r].name]), race, func(r: String) -> void: _pick_setting("realmRace", r))
	law_ui.bind_row(box)   # (stage 6's law: the people sworn to alone, 1.101.0)
	var R: Dictionary = Races.R[race]
	var alone: bool = (Realm.picked() if sel == Store.ST_ELF else (Realm.picked_altar() if sel == Store.ST_ALTAR else "")) == "solo"   # (on your own a warrior's health is its own)
	box.add_child(lbl("%s · 체력 %d · 이동 %.1f m/s · 교전 거리 %s\n무기 %s · 패시브 %s · 이동기 %s · 비전 비기 %s" % [str(R.role), int(ModeLone.HP[race] if alone else R.hp), float(R.speed), str(R.range), str(R.weapon), str(R.passive), str(R.skill), str(R.ult)], f_body, 12, INK, true))
	row.call("연금술 폭탄", Races.BOMBS.map(func(b): return [b, Races.BOMB[b].name]), bomb, func(b: String) -> void: _pick_setting("realmBomb", b))
	box.add_child(lbl(str(Races.BOMB[bomb].text), f_body, 12, INK, true))
	if sel == Store.ST_ROAD:   # 6-A: the difficulty (each opens once the one before it is won)
		var dk := RaidLoot.picked()
		box.add_child(lbl("난이도", f_mono, 11, STEEL))
		var f := _flow(); f.alignment = FlowContainer.ALIGNMENT_BEGIN; f.add_theme_constant_override("h_separation", 8); box.add_child(f)
		for k: String in RaidLoot.DIFF_ORDER:
			var open := RaidLoot.diff_open(k); var i := RaidLoot.DIFF_ORDER.find(k)
			var t := str(RaidLoot.DIFF[k].name) + ("" if open else " · %s 승리 후" % str(RaidLoot.DIFF[RaidLoot.DIFF_ORDER[i - 1]].name))
			var best: String = ModeRaid.best_rank(k)
			if open and best != "": t += " · 최고 " + best
			var b := btn(t, "primary" if k == dk else "ghost", func() -> void: _pick_setting("raidDiff", k))
			b.disabled = not open; b.set_meta("pick", k); f.add_child(b)
		box.add_child(lbl(ModeRaid.diff_line(dk), f_body, 12, INK, true))

## stage 6-B's choices on the briefing: on your own as your people (with your guns until the law came, 1.101.0), or one of the
## battles on the caldera (the same rules as 6-1's and 6-2's: your people and your bomb picked as there)
const ALTAR_MODES := [["solo", "단독 모드"], ["sanctum", "성소 각인전 (5:5)"], ["siege", "비전 핵 공성전 (5:5)"], ["plain", "건물 소환전"]]
func _altar_buttons() -> void:
	var box := vbox(8); box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; br_modes.add_child(box)
	var cur := Realm.picked_altar()
	var row := func(title: String, items: Array, picked: String, cb: Callable) -> void:
		box.add_child(lbl(title, f_mono, 11, STEEL))
		var fl := _flow(); fl.alignment = FlowContainer.ALIGNMENT_BEGIN; fl.add_theme_constant_override("h_separation", 8); box.add_child(fl)
		for it: Array in items:
			var b := btn(str(it[1]), "primary" if it[0] == picked else "ghost", func() -> void: cb.call(str(it[0])))
			b.set_meta("pick", it[0]); fl.add_child(b)
	box.add_child(lbl("작전", f_mono, 11, STEEL))
	var f := _flow(); f.alignment = FlowContainer.ALIGNMENT_BEGIN; f.add_theme_constant_override("h_separation", 8); box.add_child(f)
	for it: Array in ALTAR_MODES:
		var open: bool = Realm.ALTAR_MODES.has(it[0])
		var b := btn(str(it[1]) + ("" if open else " · 다음 업데이트"), "primary" if it[0] == cur else "ghost", func() -> void: _pick_setting("altarMode", str(it[0])))
		b.disabled = not open; b.set_meta("pick", it[0]); f.add_child(b)
	if cur == "solo": box.add_child(lbl("단독 모드 · " + ModeLone.line_of(Realm.picked_race(), true) + "\n악마 37과 심연의 고문관 · 모두 쓰러뜨리면 클리어 · 절반을 쓰러뜨리면 용암 조석(하층이 잠기고 대각선에 발판 넷)\n혈약의 차원문은 체력 35로 감시 회랑까지 · 쇠사슬은 점프를 누르고 있으면 등반 · 증폭 화로를 지난 공격은 20% 더 세고 불이 붙습니다", f_body, 12, INK, true))
	_realm_rows(box, row)

## a pick on stage 6's briefing (your people, your bomb, the battle, the difficulty) sounds as an oriole's call: a clear,
## light whistle of two or three notes, four takes of it (tools/make_sounds.py), where it used to be a gun's click
const PICK_SOUND := "rm_pick"
func _pick_setting(key: String, v: String) -> void:
	if str(Store.settings.get(key, "")) == v: return
	Store.settings[key] = v; Store.persist_settings(); Snd.play(PICK_SOUND); open_brief(sel)

# ================= the rune altar =================
## a realm battle's preparation: your people and your bombs changed, runes cut into the three slots for shards (and, when
## your side holds the tower, where its two summoning traps lie). The fight waits while it is open
var al_body: VBoxContainer; var do_altar_close: Callable
func _build_altar() -> void:
	var s := sheet("altar", "고대 룬 제단", "RUNE-ALTAR", 760.0); al_body = s[1]
	var b := btn("닫기", "primary", func() -> void: do_altar_close.call()); b.set_meta("first", true); s[2].add_child(b); s[2].move_child(b, 0)

func open_altar() -> void:
	render_altar(); show_screen("altar")

func render_altar() -> void:
	var rm: Realm = game.rm
	if rm == null or rm.me == null: return
	var f: Realm.Fighter = rm.me
	clear(al_body)
	al_body.add_child(lbl("마력 파편 %d" % f.shards, f_title, 30, Color("ffd66b")))
	var row := func(title: String, items: Array, picked: Array, cb: Callable, off: Array = []) -> void:
		al_body.add_child(lbl(title, f_mono, 11, STEEL))
		var fl := _flow(); fl.alignment = FlowContainer.ALIGNMENT_BEGIN; fl.add_theme_constant_override("h_separation", 8); al_body.add_child(fl)
		for it: Array in items:
			var b := btn(str(it[1]), "primary" if picked.has(it[0]) else "ghost", func() -> void: cb.call(it[0]); render_altar())
			b.disabled = off.has(it[0]); b.set_meta("pick", it[0]); fl.add_child(b)
	if rm.mode is ModePlain:   # (6-2 and the caldera's 건물 소환전: the people picked on the briefing is your landmark's, and its record and
		# first win's are kept for it; changed here, a win as an elf went down as the orcs', 1.76.1, the review's C-3)
		al_body.add_child(lbl("출전한 종족 · %s (%s) · 우리 건물이 이 종족의 것이라 브리핑에서만 고릅니다" % [str(Races.R[f.race].name), str(Races.R[f.race].weapon)], f_body, 13, INK, true))
	elif Law.race() != "":   # (stage 6's law: the people sworn to, whatever the battle, 1.101.0)
		al_body.add_child(lbl("고른 종족 · %s (%s) · 스테이지 6의 법칙이라 끝까지 바꾸지 못합니다" % [str(Races.R[f.race].name), str(Races.R[f.race].weapon)], f_body, 13, INK, true))
	elif not (rm.mode is ModeRaid):   # (6-A's party is one of each people: each keeps his own)
		row.call("종족 (다른 종족의 각인은 값을 돌려받습니다)", Races.ORDER.map(func(r): return [r, Races.R[r].name]), [f.race], func(r) -> void:
			rm.become(f, str(r)); Store.settings.realmRace = str(r); Store.persist_settings())
	else: al_body.add_child(lbl("출전한 종족 · %s (%s) · 동료들의 각인은 동료들이 알아서 새깁니다" % [str(Races.R[f.race].name), str(Races.R[f.race].weapon)], f_body, 13, INK, true))
	row.call("연금술 폭탄", Races.BOMBS.map(func(b): return [b, Races.BOMB[b].name]), [f.bomb_kinds[0]], func(b) -> void:
		f.bomb_kinds = [str(b)]; rm.refit(f); Store.settings.realmBomb = str(b); Store.persist_settings())
	if f.rune("c_pouch"):
		row.call("둘째 폭탄 (이중 연금술 주머니)", Races.BOMBS.filter(func(b): return b != f.bomb_kinds[0]).map(func(b): return [b, Races.BOMB[b].name]), [f.bomb_kinds[1]] if f.bomb_kinds.size() > 1 else [], func(b) -> void:
			f.bomb_kinds = [f.bomb_kinds[0], str(b)]; f.bombs = 2)
	for slot: String in ["a", "b", "c"]:
		al_body.add_child(lbl("슬롯 %s · %s" % [slot.to_upper(), str(Races.SLOTS[slot])], f_bold, 14, SODIUM))
		for id: String in Races.runes_for(f.race, slot):
			var q: Dictionary = Races.RUNES[id]; var own := str(f.runes[slot]) == id
			var back := rm.cost_of(str(f.runes[slot])) if str(f.runes[slot]) != "" else 0
			var line := hbox(10)
			var b := btn(("%s · 장착됨 (누르면 뺍니다)" % str(q.name)) if own else "%s · 파편 %d" % [str(q.name), int(q.cost)], "primary" if own else "ghost", func() -> void:
				if own: rm.sell(f, slot)
				else: rm.buy(f, id)
				Snd.play("rm_shard"); render_altar())
			b.disabled = not own and f.shards + back < int(q.cost); b.set_meta("rune", id); line.add_child(b)
			var t := lbl(str(q.text), f_body, 12, INK, true); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; line.add_child(t); al_body.add_child(line)
		if rm.mode.relics():   # 6-A: the legendary relics you have, for nothing (one of the party carries each)
			for id: String in RaidLoot.RELICS:
				var q: Dictionary = RaidLoot.RELICS[id]
				if str(q.slot) != slot or not RaidLoot.has_relic(id) or (str(q.race) != "" and str(q.race) != f.race): continue
				var own := str(f.runes[slot]) == id; var holder: Realm.Fighter = null
				for o: Realm.Fighter in rm.all:
					if o != f and o.team == f.team and o.rune(id): holder = o
				var line := hbox(10)
				var what := "장착됨 (누르면 뺍니다)" if own else ("%s에게서 가져오기" % str(Races.R[holder.race].name) if holder != null else "끼우기 · 파편 없이")
				var b := btn("전설 · %s · %s" % [str(q.name), what], "primary" if own else "ghost", func() -> void:
					if own: rm.sell(f, slot)
					else:
						if holder != null: rm.sell(holder, slot)
						rm.fit_relic(f, id)
					Snd.play("rd_relic", 0.7); render_altar())
				b.set_meta("rune", id); line.add_child(b)
				var t := lbl(str(q.text), f_body, 12, Color("f2c14e"), true); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; line.add_child(t); al_body.add_child(line)
	if rm.mode is ModeSiege and (rm.mode as ModeSiege).defenders() == "us":   # your side holds the tower (or the caldera's wards): where its two traps lie
		var sg: ModeSiege = rm.mode
		row.call("역소환 함정진 자리 (둘)", range(sg.slots.size()).map(func(i): return [i, sg.slots[i][0]]), sg.trap_pick, func(i) -> void:
			if sg.trap_pick.has(i): return
			sg.trap_pick = [sg.trap_pick[1], int(i)]; sg._lay_traps())

## how much of the stage is down, for the map's heading and the pause: of 2-N, which has no end to count to, the wave (1.107.0)
func _tally() -> String:
	var r: Rampart = game.world.rampart if game.world != null else null
	if r == null or not r.more: return "처치 %d / %d" % [game.kills, game.goal]
	var el := r.horde as Endless; return ("웨이브 %d · " % el.n if el.n > 0 else "") + "처치 %d" % game.kills

func open_map(touch: bool) -> void:
	tac.setup(game.stage); mp_code.text = war_line.call() if game.stage == Store.ST_KOREA and war_line.is_valid() else ("스테이지 %s · %s" % [Store.STAGE_TAG[game.stage], ToyMatch.SHORT[game.tm.key]]) if game.tm != null else ("스테이지 %s · %s" % [Store.STAGE_TAG[game.stage], game.rm.mode.mode_name()]) if game.rm != null else ("스테이지 %s · 목표 %d / %d" % [Store.STAGE_TAG[game.stage], game.world.field.fight.at + 1, Assault.GOALS.size()]) if game.stage == Store.ST_FINAL2 else "스테이지 %s · %s" % [Store.STAGE_TAG[game.stage], _tally()]
	mp_hint.text = "게임 중 오른쪽 위 지도 버튼으로 다시 열 수 있습니다" if touch else (Pad.label(JOY_BUTTON_BACK, pad_ps) + "으로 열고 닫기" if pad else "M 키로 열고 닫기")
	_legend(mp_leg_h, mp_leg_v, true); show_screen("map"); mp_map.queue_redraw()

## whether the briefing has its map at the left, everything else beside it
func brief_aside() -> bool: return size.x > size.y and (size.y <= 600.0 or (StagePack.is_final(sel) and size.x >= 1000.0))
## the map's size: under the title on a tall screen, at the left beside everything else on a short landscape one
func _layout_maps() -> void:
	if br_box == null: return
	var short := size.x > size.y and size.y <= 600.0; map_short = short
	var aside := brief_aside()   # (최종장1's briefing has the ridge's guns to buy besides the map: side by side on a computer's screen too, 1.110.0)
	for key in ["brief", "map"]: (screens[key].get_meta("panel") as PanelContainer).set_meta("max_w", 980.0 if short else (1120.0 if aside and key == "brief" else 760.0))
	var inner := minf(980.0 if short else 760.0, size.x - 16.0) - 32.0
	# a short screen: what is left of the height once the sheet's edges, its heading and the button row are taken (16 + 32 + 18 + 20 + 52)
	var side_b := minf(size.y - 140.0, size.x * 0.56) if short else (minf(minf(size.y - 190.0, (minf(1120.0, size.x - 16.0) - 32.0) * 0.46), 620.0) if aside else minf(minf(inner, size.y - 300.0), 620.0))
	var side_m := minf(size.y - 140.0, size.x * 0.56) if short else minf(minf(inner, size.y - 240.0), 620.0)
	for q in [[br_box, br_map, maxf(side_b, 140.0), br_leg_h, br_leg_v, aside], [mp_box, mp_map, maxf(side_m, 140.0), mp_leg_h, mp_leg_v, short]]:
		var bx: BoxContainer = q[0]; var m: Control = q[1]; var by: bool = q[5]
		bx.vertical = not by; m.custom_minimum_size = Vector2(q[2], q[2]); m.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if by else Control.SIZE_SHRINK_CENTER
		(q[3] as Control).visible = not by; (q[4] as Control).visible = by; m.queue_redraw()
	# (the legend open now beside a map of another size: its lines in one column or two again, 1.90.0)
	if cur == "map" and mp_leg_v.get_child_count() > 0: _legend(mp_leg_h, mp_leg_v, bool(mp_leg_v.get_meta("live", true)))
	elif cur == "brief" and br_leg_v.get_child_count() > 0: _legend(br_leg_h, br_leg_v, false)
	br_title.add_theme_font_size_override("font_size", 36 if size.x >= 1000.0 or (not short and size.x >= 560.0) else 26)
	var want: Node = br_side if aside else br_body
	if br_title.get_parent() != want: br_title.reparent(want); want.move_child(br_title, 0)
	if br_modes.get_parent() != want: br_modes.reparent(want)   # (stage 5's shelf: under the title, over the map)
	want.move_child(br_modes, br_title.get_index() + 1)
	if br_guns.get_parent() != want: br_guns.reparent(want)
	want.move_child(br_guns, br_modes.get_index() + 1)
	if br_fight.get_parent() != want: br_fight.reparent(want)
	want.move_child(br_fight, br_modes.get_index() + 1)
	var ps := _pack_size()   # (its packages keep to the room there is)
	for c in br_modes.get_children():
		if c.has_meta("mode"): (c as Control).custom_minimum_size = ps

# ================= pause =================
func _build_pause() -> void:
	var s := sheet("pause", "작업 지시서 · 단독 작전", "YRD-PAUSE", 560.0); pa_body = s[1]
	var b := btn("계속하기", "primary", func() -> void: do_resume.call()); b.set_meta("first", true)
	var bm := btn("지도", "ghost", func() -> void: do_map.call("pause")); pa_map = bm
	# no 상점 here (1.76.0, the owner's: "게임 중간에 상점에 들어가서 살 수 없게해. 무기, 아이템, 총알 모두"): nothing is rented,
	# bought or filled up in a fight; the shop is for the briefing, the result and the main menu (open_sub turns it away in a fight)
	var b2 := btn("무기 편성", "ghost", func() -> void: open_sub("loadout")); var b3 := btn("작전 포기", "ghost", func() -> void: open_dialog("quit")); pa_guns = b2; pa_quit = b3   # (asked first, 계속하기 the answer ready: 1.74.0)
	for i in 4: s[2].add_child([b, bm, b2, b3][i]); s[2].move_child([b, bm, b2, b3][i], i)

var pa_guns: Button; var pa_quit: Button; var pa_map: Button
var war_line: Callable   # stage 8's war in a line (WarUi.summary)
func render_pause() -> void:
	(screens["pause"].get_meta("title") as Label).text = "작업 지시서 · %s 작전" % ("단독" if Coop.crew == null and not camping() else "협동")
	clear(pa_body); pa_body.add_child(lbl("일시정지" if Coop.crew == null else "메뉴", f_title, 48, INK))
	if Coop.crew != null: pa_body.add_child(lbl("협동 · 싸움은 멈추지 않습니다", f_bold, 13, SODIUM, true))
	var war := game.stage == Store.ST_KOREA
	pa_guns.visible = not war; pa_map.visible = not camping(); pa_quit.text = "전쟁 끝내기" if war else "메인메뉴로" if camping() else "작전 포기"
	if camping():   # (협동's 내무반: the way on to the room's sheet, and the settings)
		if pa_note_text != "": pa_body.add_child(lbl(pa_note_text, f_body, 13, SODIUM, true))
		pa_body.add_child(lbl("내무반 · %s의 방 · %d/%d명" % [Coop.who(0), Coop.count(), Coop.MOST], f_bold, 14, INK, true))
		var go := btn("출동 준비 · 건네기 · 상점", "ghost", func() -> void: open_sub("coop")); go.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; go.set_meta("k", "room"); pa_body.add_child(go)
		_settings_rows(pa_body, false); return
	if game.stage == Store.ST_KOREA:   # (stage 8: the war as it stands)
		if war_line.is_valid(): pa_body.add_child(lbl(war_line.call(), f_bold, 14, INK, true))
		if not is_touch: pa_body.add_child(lbl(WarUi.KEYS, f_body, 13, STEEL, true))
		korea_ui.pause_row(pa_body); _settings_rows(pa_body, false); return
	if pa_note_text != "": pa_body.add_child(lbl(pa_note_text, f_body, 13, SODIUM, true))
	pa_body.add_child(lbl((game.world.field.fight.line() if game.world != null and game.world.field != null and game.world.field.fight.on else game.tm.summary() + " · 처치 %d" % game.kills if game.tm != null else (game.rm.mode.pause_line() + " · 처치 %d" % game.kills if game.team_rm() != null else ((game.rm.mode.pause_line() + " · ") if game.lone() else "") + _tally())) + " · 가방 %s" % Store.won(Store.purse()), f_mono, 13, INK, true))
	korea_ui.pause_row(pa_body)   # (stage 8's roster, 1.117.0)
	if not guns.none: _gun_order(pa_body, render_pause)
	_settings_rows(pa_body, false)
var pa_note_text := ""

# ================= the error card (1.74.0, the skill game-detail-bar's 12) =================
# A script error (ErrorWatch) shows this over whatever is on the screen, the fight paused under it (Main.show_error): what
# happened in a line, that the save is safe (it is only written by what went right: the last good one stays), and the ways on:
# 계속하기 (the game runs on after a script error), 다시 시도 (the stage from its briefing again; elsewhere the card closes),
# 메인 메뉴로 (out of the fight as 작전 포기 leaves it), 내용 복사 (the details for a bug report: the message, where, the
# version, the stage and screen, the last screens). More errors after it count on the card, not a card each
var er_text: Label; var er_more: Label; var er_again: Button; var do_error: Callable
var er_detail := ""; var er_n := 0
var trail: Array = []   # the last screens shown, for the details (show_screen)
func _build_error() -> void:
	var s := sheet("error", "오류 보고", "YRD-ERR", 560.0); var body: VBoxContainer = s[1]
	body.add_child(lbl("문제가 생겼습니다", f_title, 30, INK))
	er_text = lbl("", f_body, 13, INK, true); body.add_child(er_text)
	er_more = lbl("", f_mono, 12, STEEL, true); body.add_child(er_more)
	var go := btn("계속하기", "primary", func() -> void: if do_error.is_valid(): do_error.call("go")); go.set_meta("first", true)
	er_again = btn("다시 시도", "ghost", func() -> void: if do_error.is_valid(): do_error.call("again"))
	var menu := btn("메인 메뉴로", "ghost", func() -> void: if do_error.is_valid(): do_error.call("menu"))
	var copy := btn("내용 복사", "ghost", copy_error)
	for i in 4: s[2].add_child([go, er_again, menu, copy][i]); s[2].move_child([go, er_again, menu, copy][i], i)
	er_msg = s[3]
var er_msg: Label
## the card for the errors just caught (or the count going up on it, if it is on show already)
func show_error(errs: Array, version: String, where: String) -> void:
	if errs.is_empty(): return
	er_n += errs.size()
	if cur == "error":
		er_more.text = "오류 %d번 · 처음 것: %s" % [er_n, str(errs[0].msg)]; return
	er_n = errs.size(); var e: Dictionary = errs[0]; er_msg.text = ""
	er_text.text = "게임 코드에 오류가 나서 방금 하던 일 하나가 끝나지 못했습니다. 진행 상황은 마지막으로 저장된 그대로 안전합니다. 계속하기로 이어서 하고, 이상하면 다시 시도하거나 메인 메뉴로 나가 주세요. 내용 복사를 눌러 버그 제보에 붙여 주시면 고치는 데 도움이 됩니다."
	er_more.text = "오류 %d번 · %s" % [er_n, str(e.msg)]
	er_again.visible = in_stage
	er_detail = "%s %s · %s\n%s\n%s\n위치: %s\n화면: %s · 지나온 화면: %s\n기기: %s %s" % [GAME, version, Time.get_datetime_string_from_system(), str(e.msg), str(e.get("at", "")), where, cur if cur != "" else "싸움", " > ".join(PackedStringArray(trail)), OS.get_name(), "웹" if OS.has_feature("web") else ""]
	Snd.play("ui_error"); open_sub("error")
func copy_error() -> void:
	DisplayServer.clipboard_set(er_detail)
	if OS.has_feature("web"): JavaScriptBridge.eval("try{navigator.clipboard.writeText(%s)}catch(e){}" % JSON.stringify(er_detail))
	er_msg.text = "오류 내용을 복사했습니다 · 버그 제보에 붙여 주세요"

# ================= the notice at the foot of the screen (1.74.0, the skill's 12: "storage can fail") =================
# A small line over any screen, letting every press through: the save that could not be read and its last good copy read
# instead (once, on the 초기화면), or the storage refusing what is written (as long as it does, Store.storage_failed: the menus
# show it here, a fight in its chips, Hud._items). It slides up and fades in with its two notes (ui_toast), and out again
var note_box: PanelContainer; var note_lbl: Label; var _note_tw: Tween = null; var note_left := 0.0; var note_keep := false
func _build_notice() -> void:
	note_box = PanelContainer.new(); note_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; note_box.visible = false
	var sb := _box(Color(NIGHT, 0.96), Color(ALARM, 0.8), 1, 10); sb.content_margin_left = 14; sb.content_margin_right = 14; note_box.add_theme_stylebox_override("panel", sb)
	note_lbl = lbl("", f_bold, 13, INK, true); note_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE; note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; note_box.add_child(note_lbl)
	add_child(note_box)
## a notice for sec seconds (keep: until notice_off)
func notice(text: String, sec := 6.0, keep := false) -> void:
	if note_box == null: return
	var was := note_on and note_lbl.text == text
	note_lbl.text = text; note_left = sec; note_keep = keep; _place_note(); note_on = true
	if was: return
	note_box.visible = cur != "" or camping(); Snd.play("ui_toast")
	if _note_tw != null: _note_tw.kill()
	note_box.modulate.a = 0.0; var y0 := note_box.position.y; note_box.position.y = y0 + (0.0 if calm else 12.0)
	_note_tw = create_tween().set_parallel(true).set_ignore_time_scale(true)
	_note_tw.tween_property(note_box, "modulate:a", 1.0, 0.2); _note_tw.tween_property(note_box, "position:y", y0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
func notice_off() -> void:
	if note_box == null or not note_on: return
	note_on = false; note_keep = false; note_left = 0.0
	if _note_tw != null: _note_tw.kill()
	_note_tw = create_tween().set_ignore_time_scale(true); _note_tw.tween_property(note_box, "modulate:a", 0.0, 0.15); _note_tw.tween_callback(func() -> void: note_box.visible = note_on)
## its place: in the middle at the foot of the screen, as wide as its words (at most 560, or the screen less 32), clear of a
## phone's cut-out (Ui.safe's bottom); hidden while a fight is on (Hud says it there)
func _place_note() -> void:
	if note_box == null: return
	var w := minf(560.0, size.x - 32.0); note_box.custom_minimum_size = Vector2(0, 0); note_lbl.custom_minimum_size.x = 0.0
	note_box.size = Vector2.ZERO; note_lbl.custom_minimum_size.x = minf(w - 28.0, _tw(f_bold, note_lbl.text, 13) + 2.0)
	note_lbl.size = Vector2(note_lbl.custom_minimum_size.x, 0.0); note_lbl.update_minimum_size(); note_box.update_minimum_size(); note_box.reset_size()   # (its words wrapped at that width before the box takes their height: wrapped at the last notice's, a line's box stood several lines tall, a long one's over most of the menu, until 1.80.0)
	note_box.position = Vector2(roundf((size.x - note_box.size.x) / 2.0), roundf(size.y - note_box.size.y - 16.0 - _safe_bottom()))
func _safe_bottom() -> float:
	return float(safe[3])
var note_on := false   # a notice is up (shown over the screens, not over the fight)
func notice_tick(dt: float) -> void:
	if note_box == null or not note_on: return
	note_box.visible = cur != "" or camping()   # (not over the fight: Hud's chip says it there)
	if note_keep: return
	note_left -= dt
	if note_left <= 0.0: notice_off()

# ================= the result sheet =================
func _build_over() -> void:
	var s := sheet("over", "작전 결과 보고", "—", OVER_W); ov.panel = s[0].get_meta("panel")
	# (1.93.0: how the run went, and a clear's records under it, or on a low screen beside it: _layout_over)
	var cols := BoxContainer.new(); cols.vertical = true; cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cols.add_theme_constant_override("separation", 10); s[1].add_child(cols); ov.cols = cols
	var body := vbox(10); cols.add_child(body); ov.body = body
	ov.code = s[0].get_meta("code"); ov.stamp = lbl("작전 실패", f_title, 20, ALARM); body.add_child(ov.stamp)
	ov.title = lbl("", f_title, 40, INK, true); body.add_child(ov.title)
	ov.tip = lbl("", f_body, 13, INK, true); ov.tip.visible = false; body.add_child(ov.tip)   # (a fall: what to try next, 1.74.0)
	var grid := GridContainer.new(); grid.columns = 5 if size.x >= 560 else 2; grid.add_theme_constant_override("h_separation", 18); grid.add_theme_constant_override("v_separation", 8); body.add_child(grid); ov.grid = grid
	for k in [["kills", "처치"], ["earn", "번 돈"], ["hs", "헤드샷"], ["acc", "명중률"], ["time", "시간"]]:
		var v := vbox(0); ov[k[0] + "_n"] = lbl(k[1], f_mono, 11, STEEL); v.add_child(ov[k[0] + "_n"]); ov[k[0]] = lbl("0", f_bold, 20, INK); v.add_child(ov[k[0]]); grid.add_child(v)
	ov.best = lbl("", f_body, 13, STEEL, true); body.add_child(ov.best)
	ov.loot = lbl("", f_body, 13, Color("f2c14e"), true); ov.loot.visible = false; body.add_child(ov.loot)   # (6-A: what the raid won gave)
	ov.recs = vbox(0); ov.recs.visible = false; cols.add_child(ov.recs)   # (a clear's records, 1.93.0: _over_recs)
	ov.with = lbl("", f_body, 13, INK, true); ov.with.visible = false; body.add_child(ov.with)   # (협동: CoopUi.result_line)
	ov.again = btn("다시 도전", "primary", func() -> void: do_menu.call() if Coop.crew != null else _brief(game.stage)); ov.again.set_meta("first", true)
	ov.next = btn("", "primary", func() -> void: _brief(int(ov.next.get_meta("st")))); ov.next2 = btn("", "primary", func() -> void: _brief(int(ov.next2.get_meta("st"))))
	var b1 := btn("상점", "ghost", func() -> void: shop_ctx = sel; open_sub("shop")); var b2 := btn("메인 메뉴", "ghost", func() -> void: do_menu.call())
	ov.b1 = b1; ov.b2 = b2
	for i in 5: s[2].add_child([ov.again, ov.next, ov.next2, b1, b2][i]); s[2].move_child([ov.again, ov.next, ov.next2, b1, b2][i], i)
	(s[3] as Control).visible = false   # (nothing is ever said beside these buttons, and empty it took a line of its own under them: 1.93.0)

## the result sheet laid out for the screen: its five numbers on one line, or two to a line on a narrow screen; a clear's records
## under them. On a low screen (a phone's) those would be down out of sight, so there a clear has its numbers on the left, three to
## a line under a smaller title, and its records on the right, in a wider window (1.93.0)
const OVER_W := 680.0   # (620 until 1.93.0: 메인 메뉴 went onto a line of its own where two stages open next)
const OVER_W2 := 860.0
func _layout_over() -> void:
	if not ov.has("cols"): return
	var two: bool = size.y < 520.0 and size.x >= 640.0 and (ov.recs as Control).visible
	(ov.cols as BoxContainer).vertical = not two; (ov.cols as BoxContainer).add_theme_constant_override("separation", 24 if two else 10); (ov.body as BoxContainer).add_theme_constant_override("separation", 6 if two else 10)
	(ov.grid as GridContainer).columns = 3 if two else (5 if size.x >= 560 else 2)
	(ov.title as Label).add_theme_font_size_override("font_size", 26 if two else 40); (ov.stamp as Label).add_theme_font_size_override("font_size", 15 if two else 20)
	(ov.panel as Control).set_meta("max_w", OVER_W2 if two else OVER_W); _size_panel(screens.over)

func show_result(kind: String) -> void:
	var clear_ := kind == "clear"; var st: Dictionary = game.stats; var tag: String = Store.STAGE_TAG[game.stage]
	var ground: Assault = game.world.field.fight if game.world != null and game.world.field != null else null   # (최종장2, 1.110.0: what you had earned as its last goal was done is yours, whatever came after)
	var got := int(st.earned) if ground == null or clear_ else ground.banked
	(ov.stamp as Label).text = "임무 완료" if clear_ else ("감염" if kind == "zombie" else ("중독" if kind == "poison" else ("출혈" if kind == "bleed" else (("기지 함락" if game.stage == Store.ST_FINAL else ("탄약고 폭발" if ground != null else "방벽 붕괴")) if kind == "breach" else "작전 실패")))); (ov.stamp as Label).add_theme_color_override("font_color", VITAL if clear_ else ALARM)
	var md = game.tm.mode if game.tm != null else (game.rm.mode if game.team_rm() != null else null)   # (on your own, 6-1 and 6-B: the stage's own sheet)
	if md != null:   # a team match (stage 5's modes, stage 6's battles): its own stamp and title
		(ov.stamp as Label).text = "임무 완료" if clear_ else md.lose_stamp
	(ov.title as Label).text = (md.win_title() if clear_ else md.lose_title) if md != null else "스테이지 %s 클리어" % tag if clear_ else ("좀비가 되었습니다" if kind == "zombie" else ("독이 퍼져 쓰러졌습니다" if kind == "poison" else ("고릴라에게 짓눌렸습니다" if kind == "slam" else ("피를 너무 많이 흘렸습니다" if kind == "bleed" else (("기지가 무너졌습니다" if game.stage == Store.ST_FINAL else ("탄약고가 폭발했습니다" if ground != null else "방벽이 뚫렸습니다")) if kind == "breach" else "스테이지 %s · 쓰러짐" % tag)))))
	(ov.kills as Label).text = ("%d · %d 대 %d" % [st.kills, game.tm.score.us, game.tm.score.them]) if game.tm != null else ("%d · %d 대 %d" % [st.kills, game.rm.score("us"), game.rm.score("them")]) if game.team_rm() != null else str(int(st.kills)) if ground != null else "%d%s / %d" % [st.kills, " + 길들임 %d" % game.calm if game.calm > 0 else "", game.goal]; (ov.earn as Label).text = Store.won(got); (ov.hs as Label).text = str(st.heads)
	if game.rm != null and game.rm.mode is ModeRaid:   # (6-A: the party's demons felled, its falls, the rank)
		var rd: ModeRaid = game.rm.mode
		(ov.kills as Label).text = "파티 %d · 쓰러짐 %d%s" % [rd.score("us"), rd.deaths, (" · 등급 " + rd.rank) if rd.rank != "" else ""]
	(ov.earn as Label).add_theme_color_override("font_color", ALARM if (not clear_ and st.earned > 0 and ground == null) else INK)
	var el: bool = game.stage == Store.ST_ENDLESS; var held := int(st.get("waves", 0)); var kept := int(st.get("kept", 0)) if el else int(st.earned)
	if el: _endless_said(st, held, kept)
	(ov.acc as Label).text = "%d%%" % (roundi(100.0 * st.hits / st.shots) if st.shots > 0 else 0); (ov.time as Label).text = Store.fmt_time(st.time)
	# 1.74.0 (the skill's 6 and 9c): the numbers count up from nothing and land with a pop, a tick as they go; a time beaten has
	# its own sound as they land; a fall says what to try next (fail_tip). (A clear's three stars, 1.74.0, are gone: the owner had
	# them taken out in 1.78.1, never having asked for them)
	var raid: AirRaid = game.world.airbase.raid if game.world != null and game.world.airbase != null else null; (ov.hs_n as Label).text = "헤드샷" if raid == null else "기지 방어도"   # (최종장1: how much of the base is left, 1.110.0)
	_count_from_zero([[ov.earn, kept if el else got, func(v: int) -> String: return Store.won(v)], [ov.hs, int(st.heads) if raid == null else ceili(raid.guard), func(v: int) -> String: return str(v)],
		[ov.acc, roundi(100.0 * st.hits / st.shots) if st.shots > 0 else 0, func(v: int) -> String: return "%d%%" % v]])
	if (clear_ or el) and bool(st.get("record", false)): _record_due = RECORD_AT
	else: _record_due = -1.0
	var tip := "" if clear_ else fail_tip(kind, game.stage, md != null, str(Assault.GOALS[ground.at].k) if ground != null else game.enemies.colossus.blow if game.enemies != null and game.enemies.colossus != null else game.duel.blow if game.duel != null else "")
	(ov.tip as Label).text = tip; (ov.tip as Label).visible = tip != ""
	(ov.code as Label).text = "보고 번호 " + Store.iso_code("YRD", (game.stage * 100000 + st.kills * 997) % 1000000)
	(ov.again as Button).text = "다시 하기" if clear_ else "다시 도전"
	var nx: Array = Store.next_stages(game.stage) if clear_ else []
	for i in 2:
		var b: Button = [ov.next, ov.next2][i]; b.visible = i < nx.size()
		if i < nx.size(): b.set_meta("st", nx[i]); b.text = "스테이지 %s" % Races.josa(Store.STAGE_TAG[nx[i]], "으로"); b.disabled = not BUILT.has(nx[i])   # (으로 or 로 as the tag is said: "1-1로", "3으로", "6-1로"; 1.76.1, the review's E-6)
	var all_done: bool = Store.clearable().all(func(s): return Store.save.cleared.has(s))
	# (1.85.0, B-73, the owner's "스테이지3에서 클리어한번하고 다시클리어했을때 돈을 못챙겨가지만 아래 작은글씨로 돈얼마 챙겼다고
	# 나오는데 아에 작은글씨 삭제해") a replay pays nothing (Game.replay: a stage cleared before, a team mode won before), so the
	# small line under the numbers says nothing of money there, neither "번 돈을 챙겼습니다" nor the bag (ov.no_bag): on a stage
	# it is gone altogether (a new gun from a boss's chest alone still said), on a team mode too, but for 6-A's best rank
	var paid_none: bool = game.replay or (Store.away and clear_); ov.no_bag = paid_none   # (협동: what it paid is the host's, and CoopUi.result_line says so)
	var lost := maxi(0, int(st.earned) - int(st.get("spent", 0)) - (ground.banked if ground != null else 0))   # (최종장1: what of it went into Vulcans and men in the raid is not lost with it, 1.110.0)
	ov.best_head = "" if paid_none else ((("모든 스테이지를 깼습니다 · " if all_done else ("탑을 떠나 번 돈을 챙겼습니다 · " if Store.realm(game.stage) != "" else ("기지를 지켜 번 돈을 챙겼습니다 · " if game.stage == Store.ST_FINAL else ("기지를 되찾아 번 돈을 챙겼습니다 · " if ground != null else "헬기로 탈출해 번 돈을 챙겼습니다 · ")))) if clear_ else (("기지를 지키지 못해 이번에" if game.stage == Store.ST_FINAL else ("마지막 목표를 이룬 뒤에" if ground != null else "탈출하지 못해 이번에")) + " 번 %s을 잃었습니다 · " % Store.won(lost) if lost > 0 else "")))
	if el:   # (2-N: what the waves you held paid is yours; what the one you fell in did, is not)
		var gone := int(st.earned) - kept
		ov.best_head = ("막아 낸 웨이브에서 번 %s을 챙겼습니다 · " % Store.won(kept) if kept > 0 else "") + ("무너진 웨이브의 %s은 잃었습니다 · " % Store.won(gone) if gone > 0 else "")
	if md != null: ov.best_head = ("" if paid_none else "이겨서 번 돈을 챙겼습니다 · ") if clear_ else (("져서 이번에 번 %s을 잃었습니다" % Store.won(st.earned) if st.earned > 0 else "다시 도전해 보세요") + " · ")   # (its best time was said here till 1.93.0: at the top of its records now)
	if md is ModeRaid and clear_ and not Store.away: ov.best_head = str(ov.best_head) + "최고 등급 " + ModeRaid.best_rank((md as ModeRaid).diff) + " · "
	(ov.loot as Label).visible = md is ModeRaid and clear_ and not game.spoils.is_empty()
	if (ov.loot as Label).visible:
		var d := RaidLoot.data(); var have: Array = []
		for k: String in RaidLoot.MATS: have.push_back("%s %d" % [str(RaidLoot.MAT_SHORT[k]), int(d.mat[k])])
		(ov.loot as Label).text = "토벌 보상 · " + " · ".join(PackedStringArray(game.spoils.map(func(r): return RaidLoot.line(r)))) + "\n보관 중 · " + " · ".join(PackedStringArray(have)) + " · 명성 주화 %d · 연금술 공방에서 연성과 외형" % int(d.coins)
	if clear_ and Weapons.LIST.has(str(st.get("prize", ""))):   # a boss's chest gave you a new gun: said first
		var PW: Dictionary = Weapons.LIST[str(st.prize)]; ov.best_head = "보물상자 · 새 총 %s %s 획득 · " % [PW.model, PW.name] + str(ov.best_head)
	if clear_ and bool(st.get("saber", false)): ov.best_head = "광선검 획득 · " + ("" if Store.away else "1-3의 결투에서 씁니다 · ") + str(ov.best_head)   # (1-1's, the first time, 1.107.0)
	var law: Dictionary = st.get("law", {}) if clear_ else {}; law_ui.on_result(law)   # (stage 6's law: how far its run is, a line of its own there only when it has something to say, 1.101.0)
	var co: bool = Coop.crew != null   # (협동: back to the room together; who used how many coins, whose the money is)
	(ov.b1 as Button).visible = not co; (ov.b2 as Button).visible = not co; (ov.with as Label).visible = co
	if co:
		(ov.again as Button).text = "내무반으로"; (ov.with as Label).text = coop.result_line(clear_)
		for b: Button in [ov.next, ov.next2]: b.visible = false
	ov.clear = clear_; _over_recs(); _layout_over()
	back_stack.clear(); show_screen("over")   # (which writes the bag on the last line: _over_money)
	if bool(law.get("end", false)): law_ui.boon(str(law.race))   # (the last of the run's stages: what it leaves, over this)

## 2-N's sheet (1.107.0): it only ever ends in a fall, so what counts is how far you held: the title says that, and a run better
## than all before it has the green stamp of a thing won; the numbers no goal to be of, and the money what you keep
func _endless_said(st: Dictionary, held: int, kept: int) -> void:
	if bool(st.get("record", false)): (ov.stamp as Label).text = "새 기록"; (ov.stamp as Label).add_theme_color_override("font_color", VITAL)
	(ov.title as Label).text = "웨이브 %d까지 막았습니다" % held if held > 0 else "첫 웨이브에서 무너졌습니다"
	(ov.kills as Label).text = str(st.kills); (ov.earn as Label).text = Store.won(kept); (ov.earn as Label).add_theme_color_override("font_color", INK)

## a fall's one tip (1.74.0, the skill's 9e: "the fail screen names the cause with one tip that fits it"): for what ended it
## (the stamp and the title say which), else for the stage; none for a team match (its own sheet says how it went)
const FAIL_TIP := {"zombie": "좀비에게 물리면 5초 안에 해독약을 써야 합니다 · 해독약 상자는 오두막 안에만 있으니 미리 모아 두세요",
	"poison": "달려드는 좀비에게 맞으면 중독되어 8초 안에 해독약을 써야 합니다 · 달려오는 좀비부터 쓰러뜨리세요",
	"slam": "고릴라가 내려찍기 전에 바닥에 고리가 나타납니다 · 고리 밖으로 피하세요",
	"bleed": "짐승에게 물릴 때마다 10초 동안 피를 흘리고, 겹치면 더 빨리 흘립니다 · 짐승과 거리를 두고 싸우세요"}
const WALL_TIP := {"zombie": "벽 끝에 매달린 좀비는 팔이 닿는 사람을 뭅니다 · 매달린 곳에서 한 걸음 물러나 쏘고, 물리면 5초 안에 해독약을 쓰세요",
	"poison": "벽을 넘어온 좀비가 달려들면 중독되어 8초 안에 해독약을 써야 합니다 · 벽 안의 좀비부터 쓰러뜨리세요"}   # (2-1, 1.102.0: there are no huts there)
const BASE_TIP := "물결 사이의 조용한 때에 탄띠를 미리 갈아 두세요 · 발칸을 더 사 두면 탄띠를 가는 1분 동안 옆 발칸으로 옮겨 앉을 수 있습니다"   # (최종장1, 1.110.0: the base fallen)
# 최종장2 (1.110.0): by the goal you were at (Assault.GOALS' keys), and the magazines gone up
const GROUND_TIP := {"breach": "폭약이 있는 탄약고 세 동의 문 앞부터 가세요 · 하나를 걷어내는 데 3초가 걸리니 둘레의 적을 먼저 쓰러뜨리세요",
	"hq": "본부를 에워싼 적은 등을 보이고 있습니다 · 뒤나 옆에서 한 명씩 쓰러뜨리고, 들키면 모래주머니 뒤에서 몸을 숙이세요",
	"store": "문 앞의 적을 먼저 쓰러뜨리고 폭약을 걷어내세요 · 하다가 멈춰도 걷어낸 만큼은 남습니다",
	"radar": "낙하산으로 내려오는 동안에는 적이 숨지 못합니다 · 땅에 닿기 전에 쏘세요",
	"apron": "기관총 진지는 앞쪽만 막혀 있습니다 · 옆이나 뒤로 돌아가면 사수가 그대로 보입니다",
	"tower": "대대장이 연막 속으로 물러나면 남은 호위병부터 줄이세요 · 돌진해 오면 거리를 벌리고 쏘세요"}
# 2-2 (1.102.0): by what it was that finished you (Colossus.blow; what is not here: the stage's own line)
const GIANT_TIP := {"zombie": "물리면 5초 안에 해독약을 써야 합니다 · 해독약은 쓰러뜨린 좀비에게서 나오니 떨어지면 주워 두세요",
	"poison": "달려드는 좀비에게 맞으면 8초 안에 해독약을 써야 합니다 · 해독약은 쓰러뜨린 좀비에게서 나옵니다",
	"roar": "거인이 숨을 들이마시면 벽이나 차, 탱크 바로 뒤로 뛰세요 · 울부짖는 동안 거인에게 보이면 계속 다칩니다",
	"charge": "거인이 몸을 낮추고 달려들면 옆으로 멀리 비키세요 · 벽에 부딪히면 한동안 비틀거리니 그때 상처를 쏘세요",
	"car": "거인이 차를 집어 들면 바닥에 붉은 원이 나타납니다 · 원 밖으로 달리세요",
	"ring": "내리친 자리에서 물결이 퍼져 나옵니다 · 발밑에 닿기 직전에 뛰어넘으세요",
	"stomp": "거인의 발밑에는 오래 머물지 마세요 · 발을 들면 그 자리를 벗어나세요"}
# 1-3 (1.107.0): by which blow of his it was (Duel.blow)
const DUEL_TIP := {"twin": "노란 신호가 뜨면 막기를 누르고 계세요 · 닿기 직전에 누르면 받아쳐서 두목이 휘청거립니다",
	"cross": "두 검을 머리 위로 함께 들면 막을 수 없습니다 · 옆으로 피한 다음 빈틈에 베세요",
	"rush": "두 검을 뒤로 빼고 몸을 낮추면 곧 달려듭니다 · 바닥의 빨간 길에서 옆으로 벗어나세요",
	"whirl": "몸을 비틀어 검을 감으면 한 바퀴 돌며 벱니다 · 바닥의 빨간 고리 밖으로 물러나세요",
	"broken": "막기를 오래 하면 무너집니다 · 노란 신호가 뜰 때만 막고, 빨간 신호는 피하세요"}
const ENDLESS_TIP := {"zombie": "기관총을 잡고 있는 동안에는 등 뒤가 빕니다 · 벽 안에 들어온 좀비부터 쓰러뜨리고, 물리면 5초 안에 해독약을 쓰세요",
	"poison": "달려드는 좀비에게 맞으면 8초 안에 해독약을 써야 합니다 · 해독약은 웨이브를 막을 때마다 하나씩, 3개까지 들어옵니다",
	"breach": "관문이 뚫리면 마당으로 내려가 진지에 엎드리세요 · 관문 앞에 모인 좀비는 양쪽 초소의 기관총이 가장 잘 맞힙니다"}   # (2-N, 1.107.0)
const STAGE_TIP := {26: "모래주머니 뒤에서 몸을 숙이고, 적이 장전하거나 고개를 숙일 때 움직이세요 · 쓰러져도 도착한 목표부터 다시 시작할 수 있습니다", 25: "나를 노리는 드론은 발칸에서 내려 옆으로 뛰면 피할 수 있습니다 · 큰 비행기는 신궁에 맡기면 빨리 떨어집니다", 28: "김정은의 체력을 반으로 줄이면 전망대로 달아납니다 · 옥좌 뒤의 승강기로 쫓아가세요", 29: "전우에게 다가가 E 키를 누르면 이야기할 수 있습니다", 27: "V 키를 누르면 카메라가 볼만한 장면을 스스로 찾아갑니다",
	22: "거인이 좀비를 움켜쥐면 그 손이나 입을 쏘아 떨어뜨리세요 · 먹은 만큼 체력이 돌아옵니다",
	21: "양쪽 초소에서는 벽 바로 밑이 보입니다 · 높이 쌓인 곳부터 아래쪽을 쏘아 무너뜨리세요", 1: "총소리를 들으면 조직원들이 몰려옵니다 · 엄폐물 뒤에서 장전하고, 한자리에 오래 서 있지 마세요",
	6: "헬멧은 머리를 한 번 맞히면 벗겨집니다 · 벗겨진 머리를 다시 노리고, 광선검을 든 두목과는 거리를 두세요",
	5: "자폭맨은 다가오기 전에 멀리서 쓰러뜨리고, 칼과 방망이를 든 적과는 거리를 두세요", 24: "노란 신호는 막기, 빨간 신호는 피하기 · 닿기 직전에 막으면 받아쳐서 두목이 휘청거립니다",
	7: "5분 뒤 동물들이 가운데 감시탑으로 몰려옵니다 · 그 전에 장전해 두고 탑 가까이 자리를 잡으세요",   # (1.76.0: no ammo bought in a fight, so not "탄약을 채우고")
	8: "앞 우리의 동물을 다 잡아야 다음 우리가 열립니다 · 우리가 열릴 때는 문에서 떨어져 기다리세요",
	9: "장난감들은 무리 지어 옵니다 · 높은 곳에 올라 내려다보며 쏘세요",
	20: "적의 공격은 마디의 첫 박에 떨어져요. 째깍 소리를 세다가 첫 박 직전에 비키세요",   # (1.90.0: the guide's one line)
	3: "동물을 타고 싸우면 더 빠르고 셉니다 · 바닥에 고리가 나타나면 밖으로 피하세요",
	4: "회복 물약이 없습니다 · 포탑과 로봇은 모퉁이에 숨어 하나씩 상대하세요",
	14: "호위 드론부터 줄이고, 여왕벌드론이 창을 들고 돌진하면 옆으로 피하세요",
	15: "거대 로봇의 내려찍기 충격파는 점프로 넘으세요",
	10: "쓰러진 자리에서 다음 전사가 이어받습니다 · 지치면 달샘에서 체력을 채우고 하나씩 상대하세요",
	11: "적 건물을 부수면 그 건물에서 적이 더 나오지 않습니다 · 가까운 적 건물부터 부수세요",
	13: "회복 물약 상자가 없습니다 · 다리와 계단에서는 한 번에 한 무리씩 상대하세요",
	16: "적 셋을 쓰러뜨릴 때마다 물약이 나옵니다 · 높은 곳에서 떨어지지 않게 조심하세요"}
static func fail_tip(kind: String, stage: int, team: bool, blow := "") -> String:
	if team: return ""
	if stage == Store.ST_FINAL: return BASE_TIP if kind == "breach" else STAGE_TIP[stage]
	if stage == Store.ST_FINAL2: return GROUND_TIP.get("breach" if kind == "breach" else blow, STAGE_TIP[stage])
	if stage == Store.ST_GIANT and GIANT_TIP.has(blow if kind == "dead" else kind): return GIANT_TIP[blow if kind == "dead" else kind]
	if stage == Store.ST_DUEL and DUEL_TIP.has(blow): return DUEL_TIP[blow]
	if stage == Store.ST_WALL and WALL_TIP.has(kind): return WALL_TIP[kind]
	if stage == Store.ST_ENDLESS and ENDLESS_TIP.has(kind): return ENDLESS_TIP[kind]
	return FAIL_TIP.get(kind, STAGE_TIP.get(stage, ""))
## the result's numbers counting up: [label, from, to, how it is written, time] each, run on real time (count_tick); faster as
## they go (COUNT_SEC), a tick each time one shows a new number (not more than one in 50 ms), a pop as it lands. 움직임 줄이기:
## the numbers at their sums at once
const COUNT_SEC := 0.6
const RECORD_AT := COUNT_SEC + 0.15   # a time beaten: its run up (ui_record) as the numbers land
var _counts: Array = []; var _tick_at := -1.0; var _record_due := -1.0
func _count_from_zero(list: Array) -> void:
	_counts.clear()
	for q: Array in list:
		var l: Label = q[0]; l.scale = Vector2.ONE
		if calm or int(q[1]) <= 0: l.text = (q[2] as Callable).call(int(q[1])); continue
		l.text = (q[2] as Callable).call(0); _counts.push_back([l, int(q[1]), q[2], 0.0])
func count_tick(dt: float) -> void:
	if _record_due > 0.0:
		_record_due -= dt
		if _record_due <= 0.0 and cur == "over": Snd.play("ui_record")
	if _counts.is_empty(): return
	var ticked := false
	for q: Array in _counts.duplicate():
		q[3] = float(q[3]) + dt; var u := minf(1.0, float(q[3]) / COUNT_SEC); var l: Label = q[0]
		var v := roundi(float(q[1]) * u * u)   # (slow at first, faster as it goes)
		var txt: String = (q[2] as Callable).call(v)
		if txt != l.text: l.text = txt; ticked = true
		if u >= 1.0:
			_counts.erase(q); l.pivot_offset = l.size / 2.0
			var tw := create_tween().set_ignore_time_scale(true); tw.tween_property(l, "scale", Vector2.ONE * 1.18, 0.07); tw.tween_property(l, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var now := Time.get_ticks_msec() / 1000.0
	if ticked and now - _tick_at > 0.05 and cur == "over": _tick_at = now; Snd.play("ui_tick")
## every count at its sum (the look over the screen: settle_motion)
func _count_settle() -> void:
	for q: Array in _counts: (q[0] as Label).text = (q[2] as Callable).call(int(q[1])); (q[0] as Label).scale = Vector2.ONE
	_counts.clear()

## the result sheet's last line: how the run ended, then the bag as it is now (written again back from the shop)
func _over_money() -> void:
	var t := str(ov.get("best_head", "")) + ("" if bool(ov.get("no_bag", false)) else "가방 " + Store.won(Store.purse()))
	(ov.best as Label).text = t.trim_suffix(" · "); (ov.best as Label).visible = t != ""   # (a replay's: nothing of money, 1.85.0)

## the game pad's controls for the 조작법 (1.71.0; Pad's tables): its names, a PlayStation pad's when that is the one in use
static func pad_help(ps := false) -> String:
	var n := func(b: int) -> String: return Pad.label(b, ps).trim_suffix(" 버튼")
	return "게임패드: 왼쪽 스틱 이동 (누르면 달리기) · 오른쪽 스틱 조준 · %s 발사 · %s 조준 · %s 점프 · %s 재장전 · %s 근접 · %s 던지기·타기 · %s·%s 무기 · 십자 ↑ 타기 ↓ 해독제 ←→ 던지기(스테이지 5) · %s 지도 · %s 일시정지" % [
		Pad.label(-2, ps).trim_suffix(" 버튼"), Pad.label(-1, ps).trim_suffix(" 버튼"), n.call(JOY_BUTTON_A), n.call(JOY_BUTTON_X), n.call(JOY_BUTTON_B), n.call(JOY_BUTTON_Y),
		n.call(JOY_BUTTON_LEFT_SHOULDER), n.call(JOY_BUTTON_RIGHT_SHOULDER), n.call(JOY_BUTTON_BACK), n.call(JOY_BUTTON_START)]

## a look over the screen on show (for the checks at five screen sizes): anything off the edge of the screen (outside a
## scrolling list), anything squeezed below the size its contents need, things to press lying on one another, and things
## to press smaller than 44 x 44 px. Each line says what and where.
func audit() -> Array:
	settle_motion()   # (the screen looked over as it stands, not a window on its way in at 94 %)
	var out: Array = []; var vp := get_viewport_rect().size
	var roots: Array = []; var root: Control = screens.get(cur)
	if root != null: roots.push_back(root)
	if cont_root != null and cont_root.visible: roots.push_back(cont_root)   # (the continue screen over the fight, 1.80.0)
	var presses: Array = []
	for r: Control in roots: _audit_walk(r, vp, out, presses, false, Rect2(Vector2.ZERO, vp))
	for i in presses.size():
		for j in range(i + 1, presses.size()):
			var a: Control = presses[i][0]; var b: Control = presses[j][0]
			if a.is_ancestor_of(b) or b.is_ancestor_of(a): continue
			var r := (presses[i][1] as Rect2).intersection(presses[j][1])
			if r.size.x > 2.0 and r.size.y > 2.0: out.push_back("겹침 %s / %s" % [_who(a), _who(b)])
	return out

# clip: what of the screen the control can show itself in (a scrolling list cuts off what is scrolled away)
func _audit_walk(c: Control, vp: Vector2, out: Array, presses: Array, scrolled: bool, clip: Rect2) -> void:
	if not c.is_visible_in_tree(): return
	var r := c.get_global_rect(); var seen := r.intersection(clip)
	if not scrolled and r.size.x > 0.5 and r.size.y > 0.5 and (r.position.x < -1.0 or r.position.y < -1.0 or r.end.x > vp.x + 1.0 or r.end.y > vp.y + 1.0):
		out.push_back("화면 밖 %s %s" % [_who(c), _rs(r)])
	var m := c.get_combined_minimum_size()
	if m.x > c.size.x + 1.0 or m.y > c.size.y + 1.0: out.push_back("줄어듦 %s 필요 %dx%d 실제 %dx%d" % [_who(c), m.x, m.y, c.size.x, c.size.y])
	if (c is BaseButton or c is LineEdit) and seen.size.x > 0.5 and seen.size.y > 0.5:
		presses.push_back([c, seen])
		if r.size.x < 44.0 or r.size.y < 44.0: out.push_back("작음 %s %dx%d" % [_who(c), r.size.x, r.size.y])
	var inner := clip.intersection(r) if (c is ScrollContainer or c.clip_contents) else clip
	for ch in c.get_children():
		if ch is Control: _audit_walk(ch, vp, out, presses, scrolled or c is ScrollContainer, inner)

func _who(c: Control) -> String:
	var t := ""
	if c is Button: t = (c as Button).text
	elif c is Label: t = (c as Label).text
	elif c is LineEdit: t = (c as LineEdit).placeholder_text
	t = t.replace("\n", " ").strip_edges()
	return "%s「%s」" % [c.get_class(), t.substr(0, 18)] if t != "" else "%s(%s)" % [c.get_class(), c.name]

func _rs(r: Rect2) -> String:
	return "[%d,%d %dx%d]" % [r.position.x, r.position.y, r.size.x, r.size.y]

# ================= 4-3: 응애 begs (1.39.0) =================
## the question, low in the middle of the screen so that the mite begging before you stays in sight: let it go, or finish it. What
## either brings is not said (the owner's, 1.41.0: you find out by choosing). The fight holds still meanwhile (main's "ask"); a
## button, a finger, or the keys (1 or Y, 2 or N) answer it
var ask_root: Control; var ask_panel: PanelContainer; var _ask_cb: Callable; var ask_spare: Button; var ask_kill: Button
func _build_ask() -> void:
	ask_root = Control.new(); ask_root.name = "Ask"; ask_root.set_anchors_preset(Control.PRESET_FULL_RECT); ask_root.visible = false; ask_root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(ask_root)
	ask_panel = PanelContainer.new(); ask_panel.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.88), Color("ff9ac0"), 2, 18)); ask_root.add_child(ask_panel)
	var v := vbox(10); ask_panel.add_child(v)
	var t := lbl("응애가 살려 달라고 빕니다", f_title, 28, INK); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	var sub := lbl("벌들을 조종해 온 작은 기생충이 눈물을 글썽이며 두 손을 모읍니다", f_body, 14, Color("ffc6da"), true); sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(sub)
	var row := hbox(14); row.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(row)
	ask_spare = btn("살려준다", "primary", func() -> void: _ask_answer(true)); ask_spare.set_meta("first", true); ask_spare.custom_minimum_size = Vector2(170, 52); row.add_child(ask_spare)
	ask_kill = btn("처치한다", "ghost", func() -> void: _ask_answer(false)); ask_kill.custom_minimum_size = Vector2(170, 52); ask_kill.add_theme_font_size_override("font_size", 20); row.add_child(ask_kill)
func _layout_ask() -> void:
	if ask_panel == null: return
	var w := minf(560.0, size.x - 24.0); ask_panel.size = Vector2(w, 0); ask_panel.reset_size()
	var h := ask_panel.get_combined_minimum_size().y; ask_panel.size = Vector2(w, h); ask_panel.position = Vector2((size.x - w) / 2.0, size.y - h - maxf(16.0, size.y * 0.05))
func show_ask(cb: Callable) -> void:
	_ask_cb = cb; ask_spare.text = "살려준다" + ("" if is_touch else "  [1]"); ask_kill.text = "처치한다" + ("" if is_touch else "  [2]")
	ask_root.visible = true; _layout_ask(); _layout_ask.call_deferred(); _focus_box.call_deferred(ask_spare); Snd.play("mite_beg")
func hide_ask() -> void:
	if ask_root != null: ask_root.visible = false
func _ask_answer(spare: bool) -> void:
	if _ask_cb.is_valid(): _ask_cb.call(spare)

# ================= the continue screen (1.80.0, the owner's coin) =================
## fallen on your own (main's "cont"): over the fallen view, darkened to its edges, "이어하기?" in silver and the count from 10 in
## big gold chrome figures (the owner's "전체적인 디자인은 메탈슬러그 형식처럼": an arcade's continue count), red over its last
## three, the edges reddening; under it what a coin does, the coins in hand, and the two buttons: 코인 사용 (Space or Enter, the
## pad's A) and 포기 (Esc, the pad's B). With none in hand the button says so and shakes, and the time to the next free one shows.
## Each second the figure pops in (not with 움직임 줄이기). The keys' names are not on a touch screen's buttons
const CONT_GOLD := [Color("fffdf0"), Color("ffe680"), Color("b35a10"), Color("ffd24a"), Color("ff9a1f"), Color("2a1204")]
const CONT_RED := [Color("fff0f0"), Color("ffb0a0"), Color("a01818"), Color("ff5a4a"), Color("d41e1e"), Color("2a0606")]
const CONT_SILVER := [Color("ffffff"), Color("dfe6f0"), Color("5a6478"), Color("c4ccd8"), Color("8f9bb0"), Color("141a26")]
var cont_root: Control; var cont_dim: Control; var cont_box: VBoxContainer; var cont_head: ChromeText; var cont_num: ChromeText
var cont_sub: Label; var cont_icon: Control; var cont_coins: Label; var cont_use_btn: Button; var cont_quit_btn: Button; var cont_wait: Label
const CONT_SUB := "코인 1개로 이 자리에서 다시 일어납니다 · 체력·탄약 가득"
var _cont_use_cb: Callable; var _cont_quit_cb: Callable; var _cont_pop: Tween; var _cont_a := 0.0; var _cont_red := false; var _cont_have := 0
func _build_cont() -> void:
	rv_fx = Control.new(); rv_fx.name = "Revive"; rv_fx.set_anchors_preset(Control.PRESET_FULL_RECT); rv_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE; rv_fx.visible = false; add_child(rv_fx)
	rv_fx.draw.connect(_revive_draw)
	cont_root = Control.new(); cont_root.name = "Cont"; cont_root.set_anchors_preset(Control.PRESET_FULL_RECT); cont_root.visible = false; cont_root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(cont_root)
	cont_dim = Control.new(); cont_dim.set_anchors_preset(Control.PRESET_FULL_RECT); cont_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE; cont_root.add_child(cont_dim); cont_dim.draw.connect(_cont_dim_draw)
	cont_box = vbox(10); cont_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; cont_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; cont_root.add_child(cont_box)
	cont_head = ChromeText.new(); cont_head.font = f_title; cont_head.ink = 0.77; cont_head.wide = "이어하기?"; cont_head.set_look("이어하기?", CONT_SILVER); cont_head.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; cont_box.add_child(cont_head)
	cont_num = ChromeText.new(); cont_num.font = f_title; cont_num.ink = 0.655; cont_num.wide = "10"; cont_num.set_look("10", CONT_GOLD); cont_num.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; cont_box.add_child(cont_num)
	cont_sub = lbl(CONT_SUB, f_body, 14, Color(INK, 0.9), true); cont_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; cont_sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cont_sub.add_theme_color_override("font_outline_color", Color(NIGHT, 0.9)); cont_sub.add_theme_constant_override("outline_size", 4); cont_box.add_child(cont_sub)
	var row := hbox(8); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; cont_box.add_child(row)
	cont_icon = Control.new(); cont_icon.custom_minimum_size = Vector2(30, 30); cont_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(cont_icon)
	cont_icon.draw.connect(func() -> void: coin_draw(cont_icon, cont_icon.size / 2.0, 13.0))
	cont_coins = lbl("× 0", f_title, 24, Color("ffe680")); cont_coins.add_theme_color_override("font_outline_color", Color("2a1204")); cont_coins.add_theme_constant_override("outline_size", 6); row.add_child(cont_coins)
	var btns := hbox(14); btns.alignment = BoxContainer.ALIGNMENT_CENTER; btns.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; cont_box.add_child(btns)
	cont_use_btn = btn("코인 사용", "primary", func() -> void: if _cont_use_cb.is_valid(): _cont_use_cb.call()); cont_use_btn.custom_minimum_size = Vector2(190, 52); btns.add_child(cont_use_btn)
	cont_use_btn.gui_input.connect(func(ev: InputEvent) -> void: _shut_press(ev, cont_use_btn))   # (none in hand: pressed, it shakes)
	cont_quit_btn = btn("포기", "ghost", func() -> void: if _cont_quit_cb.is_valid(): _cont_quit_cb.call()); cont_quit_btn.custom_minimum_size = Vector2(130, 52); cont_quit_btn.add_theme_font_size_override("font_size", 18); btns.add_child(cont_quit_btn)
	cont_wait = lbl("", f_body, 13, STEEL); cont_wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; cont_wait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cont_wait.add_theme_color_override("font_outline_color", Color(NIGHT, 0.9)); cont_wait.add_theme_constant_override("outline_size", 4); cont_box.add_child(cont_wait)
## the screen up: the coins in hand (have), the count's first figure (n), what its two buttons call
## (why: a line over it, when it is not you who fell: 2-1's wall, 1.102.0)
func show_cont(have: int, n: int, use_cb: Callable, quit_cb: Callable, why := "") -> void:
	_cont_use_cb = use_cb; _cont_quit_cb = quit_cb; _cont_have = have; _cont_a = 0.0; _cont_red = false
	var keys := not is_touch or key_mode or pad
	var a_key := ("[%s]" % Pad.label(JOY_BUTTON_A, pad_ps).trim_suffix(" 버튼")) if pad else "[Space]"
	var b_key := ("[%s]" % Pad.label(JOY_BUTTON_B, pad_ps).trim_suffix(" 버튼")) if pad else "[Esc]"
	cont_use_btn.disabled = have <= 0
	cont_use_btn.text = ("코인 사용" + ("  " + a_key if keys else "")) if have > 0 else "코인 없음"
	cont_quit_btn.text = "포기" + ("  " + b_key if keys else "")
	cont_sub.text = (why + "\n" if why != "" else "") + CONT_SUB
	cont_coins.text = "× %d" % have
	cont_wait.visible = have <= 0
	if have <= 0: cont_wait.text = "다음 무료 코인까지 " + wait_text(Store.coin_wait())
	cont_num.set_look(str(n), CONT_GOLD)
	cont_root.visible = true; cont_root.modulate.a = 1.0; cont_box.modulate.a = 0.0
	_layout_cont(); _layout_cont.call_deferred(); cont_dim.queue_redraw(); _cont_pop_in()
	if keys: _focus_box.call_deferred(cont_use_btn if have > 0 else cont_quit_btn)
## a new second of the count: its figure (red over the last three, the edges reddening) popping in
func cont_tick(n: int) -> void:
	if cont_root == null or not cont_root.visible: return
	_cont_red = n <= 3; cont_num.set_look(str(n), CONT_RED if _cont_red else CONT_GOLD); cont_dim.queue_redraw(); _cont_pop_in()
## a coin asked for with none in hand: the button shakes, with the dry click
func cont_denied() -> void:
	if cont_use_btn != null and cont_root.visible: shake(cont_use_btn)
func hide_cont() -> void:
	if cont_root == null: return
	cont_root.visible = false; _cont_use_cb = Callable(); _cont_quit_cb = Callable()
	if _cont_pop != null: _cont_pop.kill(); _cont_pop = null
	cont_num.scale = Vector2.ONE
## the coins told on the 메인메뉴 (1.80.0), once a day on this device (settings' coinTold: the day last told): the first time
## what they are for and how many there are; on a later day the free ones that came meanwhile. Not over a notice that stays
## (storage refusing what is written)
func coin_told() -> void:
	if note_keep and note_on: return
	var t := Store.today(); var told := int(Store.settings.get("coinTold", 0))
	if told >= t: return
	var d0 := int(Store.coin_rec().d0); var gain := t - maxi(told, d0)
	if told <= 0: notice("코인 %d개 · 쓰러졌을 때 10초 안에 쓰면 그 자리에서 다시 일어납니다 · 매일 1개씩 무료" % Store.coins(), 8.0)
	elif gain > 0: notice("무료 코인 +%d · 지금 %d개" % [gain, Store.coins()], 5.0)
	Store.settings.coinTold = t; Store.persist_settings()
## the continue screen as it ends up (the look over the screen: settle_motion): faded in, its figure at its size
func _cont_settle() -> void:
	if cont_root == null or not cont_root.visible: return
	if _cont_pop != null: _cont_pop.kill(); _cont_pop = null
	_cont_a = 1.0; cont_box.modulate.a = 1.0; cont_num.scale = Vector2.ONE; cont_dim.queue_redraw()
## a wait in words: "3시간 12분", "12분" (the minutes rounded up: never "0분")
static func wait_text(secs: int) -> String:
	var m := maxi(1, ceili(secs / 60.0)); var h := m / 60; m = m % 60
	if h <= 0: return "%d분" % m
	return "%d시간" % h if m == 0 else "%d시간 %d분" % [h, m]
## the figure popping in, 1.35 times its size to its own in a fifth of a second (none with 움직임 줄이기)
func _cont_pop_in() -> void:
	if _cont_pop != null: _cont_pop.kill(); _cont_pop = null
	cont_num.pivot_offset = cont_num.custom_minimum_size / 2.0
	if calm: cont_num.scale = Vector2.ONE; return
	cont_num.scale = Vector2.ONE * 1.35
	_cont_pop = create_tween().set_ignore_time_scale(true); _cont_pop.tween_property(cont_num, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
## the screen's size: the figures a third of its height (90 to 220 points), the heading a thirteenth, the whole in the middle
## of what the camera hole leaves (safe)
func _layout_cont() -> void:
	if cont_box == null or not cont_root.visible: return
	var sl: float = safe[0]; var st: float = safe[1]; var sr: float = safe[2]; var sb: float = safe[3]; var W := size.x - sl - sr; var H := size.y - st - sb
	var nfs := int(clampf(H * 0.3, 84.0, 220.0)); var hfs := int(clampf(H * 0.075, 22.0, 48.0))
	cont_num.fs = nfs; cont_num.ow = maxi(4, roundi(nfs * 0.05)); cont_num.drop = maxf(3.0, nfs * 0.03)
	cont_head.fs = hfs; cont_head.ow = maxi(3, roundi(hfs * 0.12)); cont_head.drop = maxf(2.0, hfs * 0.06)
	cont_num.custom_minimum_size = cont_num.need(); cont_head.custom_minimum_size = cont_head.need()
	cont_sub.custom_minimum_size.x = minf(_tw(f_body, cont_sub.text, 14) + 8.0, W - 32.0)
	cont_box.add_theme_constant_override("separation", int(clampf(H * 0.018, 4.0, 14.0)))
	cont_box.reset_size(); var m := cont_box.get_combined_minimum_size()
	cont_box.size = m; cont_box.position = Vector2(sl + (W - m.x) / 2.0, st + maxf(4.0, (H - m.y) / 2.0))
	cont_num.pivot_offset = cont_num.custom_minimum_size / 2.0
	for c: ChromeText in [cont_head, cont_num]: c.queue_redraw()
	cont_dim.queue_redraw()
## its time going by (_process, real time): the darkening and the words fading in over a quarter of a second
func _cont_anim(dt: float) -> void:
	if cont_root == null or not cont_root.visible or _cont_a >= 1.0: return
	_cont_a = minf(1.0, _cont_a + dt / 0.25); cont_box.modulate.a = _cont_a; cont_dim.queue_redraw()
## the darkening: the whole a little, its edges more (dark red over the count's last three)
func _cont_dim_draw() -> void:
	var w := cont_dim.size.x; var h := cont_dim.size.y; var a := _cont_a
	cont_dim.draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.03, 0.06, 0.4 * a))
	var edge := Color(0.28, 0.0, 0.02, 0.6 * a) if _cont_red else Color(0.0, 0.0, 0.0, 0.55 * a); var clear := Color(edge, 0.0); var e := minf(w, h) * 0.3
	cont_dim.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, e), Vector2(0, e)]), PackedColorArray([edge, edge, clear, clear]))
	cont_dim.draw_polygon(PackedVector2Array([Vector2(0, h - e), Vector2(w, h - e), Vector2(w, h), Vector2(0, h)]), PackedColorArray([clear, clear, edge, edge]))
	cont_dim.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(e, 0), Vector2(e, h), Vector2(0, h)]), PackedColorArray([edge, clear, clear, edge]))
	cont_dim.draw_polygon(PackedVector2Array([Vector2(w - e, 0), Vector2(w, 0), Vector2(w, h), Vector2(w - e, h)]), PackedColorArray([clear, edge, edge, clear]))

## up again with a coin (main._revived; the owner's "이펙트같은건 던파를 참고해"): for REVIVE_T s over the view a flash of white
## gold (as bright as 번쩍임 줄이기 allows: k), a pillar of light down the middle of the screen, a ring going out from it, the coin
## turning as it rises and fades, and four-pointed stars glinting about it. With 움직임 줄이기 the flash and the pillar alone
const REVIVE_T := 0.8
var rv_fx: Control; var _rv_t := -1.0; var _rv_k := 1.0; var _rv_stars: Array = []
func revive_fx(k := 1.0) -> void:
	if rv_fx == null: return
	_rv_t = 0.0; _rv_k = k; rv_fx.visible = true; _rv_stars.clear()
	var rng := RandomNumberGenerator.new(); rng.seed = Time.get_ticks_usec()   # (the look's own numbers: nothing drawn from the fight's)
	for i in 10: _rv_stars.push_back([Vector2(rng.randf_range(-0.34, 0.34), rng.randf_range(-0.32, 0.22)), rng.randf_range(0.0, 0.4), rng.randf_range(0.6, 1.0), i % 3])
	rv_fx.queue_redraw()
func _revive_tick(dt: float) -> void:
	if _rv_t < 0.0: return
	_rv_t += dt
	if _rv_t >= REVIVE_T: _rv_t = -1.0; rv_fx.visible = false; return
	rv_fx.queue_redraw()
const RV_STAR := [Color("fffdf0"), Color("ffe680"), Color("a8f4ff")]
func _revive_draw() -> void:
	if _rv_t < 0.0: return
	var W := rv_fx.size.x; var H := rv_fx.size.y; var c := Vector2(W / 2.0, H / 2.0); var t := _rv_t; var u := t / REVIVE_T
	if t < 0.25: rv_fx.draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.96, 0.82, 0.55 * _rv_k * (1.0 - t / 0.25)))   # the flash
	var bw := W * 0.15 * sin(minf(1.0, u * 1.4) * PI); var ba := 0.75 * _rv_k * (1.0 - u)   # the pillar: white at its heart, cyan at its edges
	if bw > 1.0:
		var edge := Color(0.45, 0.95, 1.0, 0.0); var mid := Color(0.88, 1.0, 1.0, ba)
		rv_fx.draw_polygon(PackedVector2Array([Vector2(c.x - bw, 0), Vector2(c.x, 0), Vector2(c.x, H), Vector2(c.x - bw, H)]), PackedColorArray([edge, mid, mid, edge]))
		rv_fx.draw_polygon(PackedVector2Array([Vector2(c.x, 0), Vector2(c.x + bw, 0), Vector2(c.x + bw, H), Vector2(c.x, H)]), PackedColorArray([mid, edge, edge, mid]))
	if calm: return
	var rr := lerpf(24.0, maxf(W, H) * 0.75, ease(u, 0.4))   # the ring going out
	rv_fx.draw_arc(c, rr, 0.0, TAU, 72, Color(1.0, 0.88, 0.45, 0.6 * (1.0 - u)), lerpf(12.0, 2.0, u))
	coin_draw(rv_fx, Vector2(c.x, c.y - H * 0.14 * u), 22.0 * lerpf(1.6, 1.0, minf(1.0, u * 3.0)), cos(t * 16.0), 1.0 - u * u)   # the coin, turning as it rises
	var s := minf(W, H)
	for st: Array in _rv_stars:   # the glints: each in and out again at its own moment
		var v: float = (t - float(st[1])) / 0.35
		if v <= 0.0 or v >= 1.0: continue
		var p: Vector2 = st[0]; var sc: Color = RV_STAR[int(st[3])]; _star4(rv_fx, c + Vector2(p.x * W, p.y * H), s * 0.05 * float(st[2]) * sin(v * PI), Color(sc, 0.95))
## a gold coin of radius r about at (sx: squeezed across as it turns; its back a deeper gold), its rim, its inner ring, its shine
## and a star struck in it: the screen's coin (the continue screen's, the menu's, the burst's)
func coin_draw(ci: CanvasItem, at: Vector2, r: float, sx := 1.0, a := 1.0) -> void:
	ci.draw_set_transform(at, 0.0, Vector2(maxf(0.08, absf(sx)), 1.0))
	ci.draw_circle(Vector2.ZERO, r, Color(Color("b35a10"), a))
	ci.draw_circle(Vector2.ZERO, r * 0.86, Color(Color("ffd24a") if sx >= 0.0 else Color("f0b030"), a))
	ci.draw_arc(Vector2.ZERO, r * 0.66, 0.0, TAU, 28, Color(Color("ff9a1f"), a), maxf(1.0, r * 0.08))
	ci.draw_arc(Vector2.ZERO, r * 0.74, PI * 1.05, PI * 1.45, 10, Color(Color("fffdf0"), 0.9 * a), maxf(1.0, r * 0.1))
	_star4(ci, Vector2.ZERO, r * 0.42, Color(Color("fffdf0"), a))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
## the game's money (1.118.0): a bank note w across
func bill_draw(ci: CanvasItem, at: Vector2, w: float) -> void:
	var h := w * 0.54; var r := Rect2(at - Vector2(w, h) / 2.0, Vector2(w, h)); var deep := Color("2c6a48"); var pale := Color("b9e3b6")
	ci.draw_rect(r, deep); ci.draw_rect(r.grow(-maxf(1.0, w * 0.045)), pale)
	ci.draw_circle(at, h * 0.27, deep); ci.draw_circle(at, h * 0.15, pale)
	for s: float in [-1.0, 1.0]: ci.draw_circle(at + Vector2(s * w * 0.33, 0.0), maxf(1.0, w * 0.045), deep)
## a four-pointed star of radius r (a glint)
func _star4(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	if r < 0.5: return
	var w := r * 0.26
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(w, -w), at + Vector2(r, 0), at + Vector2(w, w), at + Vector2(0, r), at + Vector2(-w, w), at + Vector2(-r, 0), at + Vector2(-w, -w)]), col)

## arcade chrome letters (the continue screen's count and its heading, 1.80.0): the text in five bands of colour down its letters
## (cols: light at the top, a dark line across the middle as polished metal's horizon, bright again below and deep at the foot;
## then the outline's colour), a thin light rim inside a dark outline, and a drop shadow under it. ink: how far above the
## baseline its letters reach, of its size (Black Han Sans's figures 0.64, its Hangul 0.77); wide: the text whose width it keeps
## (the count's "10", so that 9 to 1 do not move it). Each band is a child clipped to its strip, drawing the whole text in its colour
class ChromeText extends Control:
	const CUTS := [0.2, 0.47, 0.53, 0.8]   # the bands' edges down the letters, top to foot
	var text := ""; var wide := ""; var font: Font; var fs := 100; var ink := 0.64; var cols: Array = []; var ow := 6; var drop := 4.0
	var _bands: Array = []
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for i in 5:
			var b := ChromeBand.new(); b.top = self; b.i = i; _bands.push_back(b); add_child(b)
	func set_look(t: String, c: Array) -> void:
		text = t; cols = c; _place(); queue_redraw()
	## what its letters need, outline and shadow and all (the wide text's width)
	func need() -> Vector2:
		var w := font.get_string_size(wide if wide != "" else text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		return Vector2(ceilf(w + ow * 2.0 + drop + 6.0), ceilf(fs * (ink + 0.05) + ow * 2.0 + drop + 4.0))
	## where its baseline starts: the letters in the middle
	func base() -> Vector2:
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		return Vector2(roundf((size.x - w - drop * 0.6) / 2.0), roundf((size.y + fs * ink - drop) / 2.0))
	func _place() -> void:
		if font == null: return
		var top := base().y - fs * ink; var h := fs * (ink + 0.03); var e := [0.0]
		for k: float in CUTS: e.push_back(top + h * k)
		e.push_back(size.y)
		for i in 5:
			var b: Control = _bands[i]; b.position = Vector2(0, e[i]); b.size = Vector2(size.x, maxf(0.0, e[i + 1] - e[i])); b.queue_redraw()
	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED: _place()
	func _draw() -> void:
		if font == null or text == "" or cols.size() < 6: return
		var b0 := base(); var sh := b0 + Vector2(drop * 0.6, drop)
		draw_string_outline(font, sh, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ow, Color(0, 0, 0, 0.5))
		draw_string(font, sh, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.5))
		var rim: Color = cols[0]; var dark: Color = cols[5]
		draw_string_outline(font, b0, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ow, dark)
		draw_string_outline(font, b0, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(2, roundi(ow * 0.34)), Color(rim, 0.9))
## one band of the chrome letters: the whole text in its colour, clipped to its strip
class ChromeBand extends Control:
	var top: ChromeText; var i := 0
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; clip_contents = true
	func _draw() -> void:
		if top == null or top.font == null or top.text == "" or top.cols.size() < 6: return
		draw_string(top.font, top.base() - position, top.text, HORIZONTAL_ALIGNMENT_LEFT, -1, top.fs, top.cols[i])
