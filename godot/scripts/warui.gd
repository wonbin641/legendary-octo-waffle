class_name WarUi
extends Control
## The director's desk of stage 8's war ((다음 버전), the owner's: "전쟁 시뮬레이션을 돌려서 시네마틱을 찍는 용도"): what is seen over the war
## and what is asked of it. Main keeps it, shows it in its state "war", and hands it the time (step), and the input (input).
##   the top     the two sides' strength, the war's clock, what has just happened
##   the bottom  four pages of buttons: 공격 (a barrage, an air raid, a missile, the bomb, an advance, a town brought down: picked here,
##               then the place pressed on the map), 카메라 (WarCam's ways, the lens), 경로 (the points of a camera's way), 장면 (which war,
##               the hour of the day, the weather, the captions, the colours of who holds what); and the war's speed, always there
##   the frame   H: the desk away, H again: and the film's wide picture with it, H again: back
## The keys are in KEYS, said in the briefing and the pause.

const KEYS := "1~7 공격 고르기 · Tab 편 바꾸기 · V 자동 연출 · C 전도 · F 자유 시점 · N 다음 장면 · K 경로에 점 찍기 · L 경로 재생 · Space 멈춤 · [ ] 빠르기 · H 화면 정리 · T 지휘관 · M 지도"
const TOOLS := [["shell", "포격"], ["raid", "공습"], ["missile", "미사일"], ["nuke", "핵폭탄"], ["go", "진격"], ["raze", "붕괴"], ["land", "상륙"]]
const SAY := {"shell": "포탄이 떨어질 곳을 누르세요", "raid": "폭격기가 칠 곳을 누르세요", "missile": "미사일이 떨어질 곳을 누르세요", "nuke": "핵폭탄이 터질 곳을 누르세요", "go": "가까운 부대 12개를 보낼 곳을 누르세요", "raze": "무너뜨릴 도시나 명소를 누르세요", "land": "상륙할 바닷가나 항구 도시를 누르세요"}
const SPEEDS := [0.1, 0.25, 0.5, 1.0, 2.0, 4.0]
const HOURS := {"noon": "낮", "dusk": "노을", "night": "밤"}
const LIGHT := {"noon": {},
	"dusk": {"fog": [0.86, 0.56, 0.38], "density": 0.0036, "zenith": [0.10, 0.14, 0.34], "glow": [0.0, 0.0, 0.0], "hemi": ["c0a4a8", "6a5248", 0.62], "moon": ["ffab68", 1.05], "sunOff": [-62, 19, 20]},
	"night": {"day": false, "fog": [0.030, 0.042, 0.075], "density": 0.0036, "zenith": [0.004, 0.007, 0.02], "glow": [0.0, 0.0, 0.0], "hemi": ["6d84b6", "1f2128", 0.55], "moon": ["b4c8ff", 0.5], "sunOff": [34, 52, 30], "exposure": 1.15}}
const TUNES := [["auto", "음악 자동"], ["open", "음악 개전"], ["turn", "음악 총반격"], ["win", "음악 점령"], ["off", "음악 끔"]]
const BLUE := Color("6fa8ff"); const RED := Color("ff7466")
const AIR := 0.54                   # the haze straight down at most: a quarter of what is there gone into it (from 150 m up on a clear day)
const WIDE := 2.39                  # the film's picture, its width to its height

var ui: Ui; var m: Node             # (Main)
var war: War; var wc := WarCam.new()
var tool := ""; var side := 0; var kt := 1; var air := false; var at_once := false
var speed := 3; var held := false; var slow := 1.0; var frame := 0; var page := "strike"; var marks := true; var hour := "noon"; var weather := "clear"
var sky: WarSky = null; var subs := WarSubs.new()   # (the weather; the film's captions)
var tune := "auto"                 # the music: by how the war goes, one of its songs whatever happens, or none
var says: Array = []                # [text, big, seconds left]
var _rows := {}; var _tabs := {}; var _bar: PanelContainer; var _row: Control; var _pic: Control; var _pause_b: Button; var _speed_l: Label; var _opts := {}; var _turns := {}
var _down := {}; var _moved := 0.0; var _drag := ""; var _spot := Vector3.INF; var _tick := 0.0; var _pad_y := Vector2.ZERO
var _was_size := Vector2.ZERO; var big := 1.0   # (on a tall screen the desk and its words are larger)

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false
	_pic = Control.new(); _pic.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_pic); _pic.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _pic.draw.connect(_paint)
	_build()

func _build() -> void:
	_bar = PanelContainer.new(); _bar.add_theme_stylebox_override("panel", ui._box(Color(Ui.NIGHT, 0.72), Ui.LINE, 1, 8)); add_child(_bar); _bar.resized.connect(func() -> void: _bar.position.y = _pic.size.y - _bar.size.y * big - 8.0)
	var v := ui.vbox(6); _bar.add_child(v); var head := HFlowContainer.new(); head.add_theme_constant_override("h_separation", 6); head.add_theme_constant_override("v_separation", 6); v.add_child(head)
	for t: Array in [["strike", "공격"], ["cam", "카메라"], ["way", "경로"], ["scene", "장면"]]: var b := _b(t[1], turn_to.bind(t[0])); _tabs[t[0]] = b; head.add_child(b)
	var gap := Control.new(); gap.size_flags_horizontal = SIZE_EXPAND_FILL; gap.mouse_filter = MOUSE_FILTER_IGNORE; head.add_child(gap)
	head.add_child(_b("느리게", faster.bind(-1))); _pause_b = _b("멈춤", hold_war); head.add_child(_pause_b); head.add_child(_b("빠르게", faster.bind(1)))
	_speed_l = ui.lbl("1배", ui.f_bold, 14, Ui.INK); _speed_l.custom_minimum_size = Vector2(44, 44); _speed_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _speed_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; head.add_child(_speed_l)
	head.add_child(_b("화면 정리", framed)); head.add_child(_b("메뉴", func() -> void: m.pause_game()))
	_row = MarginContainer.new(); v.add_child(_row)
	var s := _flow("strike"); _turn(s, "side", [["0", "국군으로"], ["1", "북한군으로"]], func(k: String) -> void: side = int(k)); _gap(s)
	_group(s, "tool", TOOLS, pick); _gap(s)
	_turn(s, "kt", [["0", "위력 10 kt"], ["1", "위력 100 kt"], ["2", "위력 1 Mt"]], func(k: String) -> void: kt = int(k)); _turn(s, "air", [["0", "지상 폭발"], ["1", "공중 폭발"]], func(k: String) -> void: air = k == "1"); _turn(s, "once", [["0", "미사일로"], ["1", "바로 터뜨림"]], func(k: String) -> void: at_once = k == "1")
	var c := _flow("cam"); var modes := []; for k: String in WarCam.MODES: if k != "track": modes.push_back([k, WarCam.NAME[k]])
	_group(c, "mode", modes, film); c.add_child(_b("다음 장면", wc.next)); _gap(c); var lens := []; for i in WarCam.LENS.size(): lens.push_back([str(i), WarCam.LENS[i][1]])
	_turn(c, "lens", lens, func(k: String) -> void: wc.zoom(int(k)));
	var w := _flow("way"); w.add_child(_b("지금 자리에 점 찍기", key)); w.add_child(_b("경로 재생", play)); w.add_child(_b("경로 지우기", wipe))
	var e := _flow("scene"); var plans := []; for k: String in War.PLANS: plans.push_back([k, War.PLANS[k].name])
	_group(e, "plan", plans, func(k: String) -> void: restart(k, war.seed_)); e.add_child(_b("처음부터", func() -> void: restart(war.plan, war.seed_))); e.add_child(_b("다른 전투", func() -> void: restart(war.plan, war.seed_ + 1))); _gap(e)
	var hs := []; for k: String in HOURS: hs.push_back([k, HOURS[k]])
	_group(e, "hour", hs, light); var ws := []; for k: String in WarSky.KINDS: ws.push_back([k, "날씨 " + WarSky.KINDS[k]])
	_turn(e, "weather", ws, func(k: String) -> void: blow(k)); _turn(e, "hold", [["1", "이름·점령 색 켬"], ["0", "이름·점령 색 끔"]], func(k: String) -> void: marks = k == "1"; war.hold_shown(marks))
	_turn(e, "tune", TUNES, func(k: String) -> void: tune = k); _turn(e, "subs", [["1", "자막 켬"], ["0", "자막 끔"]], func(k: String) -> void: subs.on = k == "1"; tell("자막은 화면 정리(H)를 하면 나옵니다" if subs.on else "자막이 나오지 않습니다")); e.add_child(_b("결말 보기", to_end))
	turn_to("strike")
func _b(text: String, cb: Callable) -> Button:
	var b := ui.btn(text, "small", cb); b.focus_mode = FOCUS_NONE; b.custom_minimum_size.x = maxf(44.0, b.custom_minimum_size.x)
	for st in ["normal", "hover", "pressed", "disabled"]: var sb := b.get_theme_stylebox(st); sb.content_margin_left = 10; sb.content_margin_right = 10
	return b
func _flow(key_: String) -> HFlowContainer:
	var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 6); f.add_theme_constant_override("v_separation", 6); _row.add_child(f); _rows[key_] = f; return f
func _gap(f: Control) -> void: var g := Control.new(); g.custom_minimum_size = Vector2(8, 44); g.mouse_filter = MOUSE_FILTER_IGNORE; f.add_child(g)
## a row of buttons of which one is on
func _group(f: Control, name_: String, items: Array, cb: Callable) -> void:
	_opts[name_] = {}
	for q: Array in items: var k: String = q[0]; var b := _b(q[1], func() -> void: cb.call(k); _lit()); _opts[name_][k] = b; f.add_child(b)
## one button that goes from each of its items to the next (it says which it is at)
func _turn(f: Control, name_: String, items: Array, cb: Callable) -> void:
	var b := _b(items[0][1], func() -> void:
		var i := 0; for q in items.size(): if items[q][0] == _turns[name_].at: i = q
		cb.call(items[(i + 1) % items.size()][0]); _lit())
	var wide := 0.0; for q: Array in items: b.text = q[1]; wide = maxf(wide, b.get_combined_minimum_size().x)
	b.custom_minimum_size.x = maxf(44.0, wide); _turns[name_] = {"b": b, "items": items, "at": ""}; f.add_child(b)
func turn_to(k: String) -> void:
	page = k; if k != "strike": tool = ""
	for q: String in _rows: _rows[q].visible = q == k
	_lit()
## what is on, lit
func _lit() -> void:
	for k: String in _tabs: _on(_tabs[k], k == page)
	if war == null: return
	var now := {"side": str(side), "tool": tool, "kt": str(kt), "air": "1" if air else "0", "once": "1" if at_once else "0", "mode": wc.mode, "lens": str(wc.lens), "plan": war.plan, "hour": hour, "hold": "1" if war.show_hold else "0", "tune": tune, "weather": weather, "subs": "1" if subs.on else "0"}
	for g: String in _opts: for k: String in _opts[g]: _on(_opts[g][k], now[g] == k)
	for g: String in _turns: var o: Dictionary = _turns[g]; o.at = now[g]; for q: Array in o.items: if q[0] == now[g]: o.b.text = q[1]
	for g: String in ["kt", "air", "once"]: _turns[g].b.visible = tool == "nuke"
	_speed_l.text = ("%d배" % int(SPEEDS[speed])) if SPEEDS[speed] >= 1.0 else "%s배" % str(SPEEDS[speed]); _pause_b.text = "계속" if held else "멈춤"; _place()
func _on(b: Button, on: bool) -> void:
	if b.has_meta("on") and b.get_meta("on") == on: return
	ui._seg_look(b, on)
	for st in ["normal", "hover", "pressed"]: var sb := b.get_theme_stylebox(st); sb.content_margin_left = 10; sb.content_margin_right = 10
func _place() -> void:
	var s := _pic.size; if s.x <= 0.0: s = get_viewport_rect().size
	big = clampf(s.y / 900.0, 1.0, 2.0); _bar.scale = Vector2.ONE * big; var hole := maxf(float(ui.safe[0]), float(ui.safe[2])); var w := minf(1160.0, (s.x - 16.0 - 2.0 * hole) / big)
	_bar.custom_minimum_size.x = w; _bar.size = Vector2(w, 0); _bar.position = Vector2((s.x - w * big) * 0.5, s.y - _bar.size.y * big - 8.0)
	_bar.reset_size.call_deferred()

# ---------------- on and off ----------------
func enter(w: War) -> void:
	war = w; war.say = tell; wc.read(); wc.setup(war); frame = 0; held = false; speed = 3; tool = ""; says.clear(); page = "strike"; visible = true; war.hold_shown(marks); subs.reset(war); sky = WarSky.new(); war.K.G.add_child(sky); sky.setup(war.world); if hour != "noon": light(hour)
	Snd.play("w_siren", 0.5, null, true); tell(War.PLANS[war.plan].say, true); turn_to("strike"); _bar.visible = true; _place.call_deferred()
func leave() -> void:
	if sky != null and is_instance_valid(sky): sky.leave(); sky.queue_free()
	sky = null; weather = "clear"; subs.war = null; visible = false; war = null; hour = "noon"; tool = ""; wc.war = null; wc.S = {}
func restart(plan: String, s: int) -> void:
	war.start(plan, s); war.say = tell; wc.setup(war); wc.cuts = 0; subs.reset(war); says.clear(); Snd.play("w_siren", 0.5, null, true); tell(War.PLANS[plan].say, true); _lit()
func light(k: String) -> void:
	hour = k; war.world.relight(WarSky.style(LIGHT[k], weather)); WarTown.mat().set_shader_parameter("night", {"noon": 0.0, "dusk": 0.45, "night": 1.0}[k]); _lit()
## clear, rain or snow (WarSky.KINDS); full: already lying, for a film that begins in it
func blow(k: String, full := false) -> void: weather = k; sky.turn(k, full); light(hour)
func film(k: String) -> void: wc.set_mode(k); _lit()
func pick(k: String) -> void:
	tool = "" if tool == k else k; if page != "strike": turn_to("strike")
	_lit()
func faster(by: int) -> void: speed = clampi(speed + by, 0, SPEEDS.size() - 1); held = false; _lit()
func hold_war() -> void: held = not held; _lit()
func framed() -> void: frame = (frame + 1) % 3; _bar.visible = frame == 0; war.hold_shown(marks and frame == 0); if frame != 0: tool = ""   # (a clean picture has no names on the land)
func key() -> void: tell("경로 점 %d개" % wc.add_key())
func play() -> void:
	if wc.keys.size() < 2: tell("점을 두 개 이상 찍으면 그 사이를 카메라가 따라갑니다"); return
	wc.set_mode("track"); _lit()
func wipe() -> void: wc.drop_keys(); tell("경로를 지웠습니다")
## straight to the war's end, to film it (War.conquer); what was asked is kept, as the rest is
func to_end() -> void:
	if war.over >= 0: tell("이미 끝난 전쟁입니다"); return
	war.order({"t": war.time, "what": "end", "side": 0, "x": 0.0, "z": 0.0, "kt": 0.0, "air": false, "once": false}); if not wc.keys.is_empty(): wc.save()
	if wc.mode != "auto" and wc.mode != "free": wc.set_mode("auto")
	_lit()
## what the music is told (WarMusic): the song this moment of the war has, and how much of its second layer
func music(paused: bool) -> Dictionary:
	if tune == "off": return {"what": "war", "cue": ""}
	var c := tune if tune != "auto" else ("win" if war.over >= 0 else ("turn" if war.turned >= 0.0 else "open")); var more := 0.0
	if c == "open": more = clampf((war.fighting - 0.1) / 0.3, 0.0, 1.0)
	elif c == "turn": more = 1.0 if war.capital_taken() else 0.0
	return {"what": "war", "cue": c, "more": more, "bombs": war.bombs, "paused": paused}
func tell(text: String, big := false) -> void:
	for s: Array in says: if s[0] == text: s[2] = 4.0; return
	says.push_back([text, big, 5.0 if big else 4.0]); if says.size() > 4: says.pop_front()
func summary() -> String:
	if war == null: return ""
	return ("북한 전역 점령 · " if war.over == 0 else "북한 도시 %d / %d 점령 · " % [war.taken(), Korea.NORTH_CITIES.size()] if war.turned >= 0.0 else "") + "%s · %s · 국군 %d부대 · 북한군 %d부대 · 무너진 건물 %d · 핵폭발 %d" % [War.PLANS[war.plan].name, clock(), war.standing(0), war.standing(1), war.razed, war.bombs]
func clock() -> String: return "%02d:%02d" % [int(war.time) / 60, int(war.time) % 60]

# ---------------- as it goes ----------------
func step(dt: float) -> void:
	_read(); _spot = Vector3.INF
	var wdt := 0.0 if held else dt * float(SPEEDS[speed]) * slow; var left := wdt
	war.win.beat = Music.war.at if speed == 3 and not held and slow == 1.0 and Music.war.on and Music.war.cue == "win" else -1.0   # (the parade's step on the music's beat)
	while left > 0.0001: var q := minf(left, 0.05); war.step(q); left -= q
	sky.step(dt, wdt, wc.steady); subs.step(dt, wc)
	var hs := maxf(_pic.size.y, 1.0); var crop := maxf(0.0, (1.0 - _pic.size.x / WIDE / hs) * 0.5) if frame == 2 else 0.0; wc.aspect = _pic.size.x / hs; wc.room = Vector2(76.0 * big / hs, _bar.position.y / hs - 0.01) if frame == 0 else Vector2(crop, 1.0 - crop)
	var was: String = wc.mode; wc.step(dt, wdt); if wc.mode != was: _lit()
	war.world.thin_air(minf(1.0, AIR / (float(war.world.style.density) * maxf(wc.p.y, 1.0))), wc.p.y); war.K.tags_from(wc.p.y)   # (from high up the air is thinner and the names are larger: the land shows through)
	for s: Array in says: s[2] -= dt
	says = says.filter(func(s: Array) -> bool: return s[2] > 0.0)
	if tool != "" and not ui.is_touch: _spot = _under(get_local_mouse_position())
	if _was_size != _pic.size: _was_size = _pic.size; _place()
	if _bar.size.y > _bar.get_combined_minimum_size().y + 1.0: _bar.reset_size()   # (its rows are first measured one button wide, and it stayed that tall)
	_bar.position.y = _pic.size.y - _bar.size.y * big - 8.0
	_pic.queue_redraw()
func _read() -> void:
	if ui.pad:   # (a pad: the sticks fly and turn, the triggers go up and down)
		var d: int = m.pad_dev; var mv := Vector2(Input.get_joy_axis(d, JOY_AXIS_LEFT_X), Input.get_joy_axis(d, JOY_AXIS_LEFT_Y)); var tn := Vector2(Input.get_joy_axis(d, JOY_AXIS_RIGHT_X), Input.get_joy_axis(d, JOY_AXIS_RIGHT_Y))
		if mv.length() < 0.18: mv = Vector2.ZERO
		if tn.length() < 0.18: tn = Vector2.ZERO
		wc.held = Vector3(mv.x, Input.get_joy_axis(d, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(d, JOY_AXIS_TRIGGER_LEFT), -mv.y); wc.turn = tn; wc.fast = Input.is_joy_button_pressed(d, JOY_BUTTON_LEFT_STICK)
	else:
		var k := func(a: int, b: int) -> float: return float(Input.is_physical_key_pressed(a)) - float(Input.is_physical_key_pressed(b))
		wc.held = Vector3(k.call(KEY_D, KEY_A), k.call(KEY_E, KEY_Q), k.call(KEY_W, KEY_S)); wc.turn = Vector2(k.call(KEY_RIGHT, KEY_LEFT), k.call(KEY_DOWN, KEY_UP)); wc.fast = Input.is_physical_key_pressed(KEY_SHIFT)
	if (wc.held.length() > 0.1 or wc.turn.length() > 0.1) and wc.mode != "free": film("free")

func _under(at: Vector2) -> Vector3:
	var s := _pic.size; if s.y <= 0.0: return Vector3.INF
	var h := tan(deg_to_rad(wc.fov) * 0.5); var q := Vector3((at.x / s.x * 2.0 - 1.0) * h * s.x / s.y, (1.0 - at.y / s.y * 2.0) * h, -1.0)
	return wc.hit(wc.p, (Basis.from_euler(Vector3(wc.pitch, wc.yaw, 0), EULER_ORDER_YXZ) * q).normalized())
## the picked thing asked for there. true: done
func strike(at: Vector3) -> bool:
	if tool == "" or not at.is_finite(): return false
	var p := Vector2(at.x, at.z); if not Korea.inside(p.x, p.y): return false
	var n := war.order({"t": war.time, "what": tool, "side": side, "x": p.x, "z": p.y, "kt": float(WarNuke.YIELDS[kt]), "air": air, "once": at_once})
	if tool == "go": tell("%s %d부대 진격" % [War.SIDE[side], n])
	elif n == 0: tell("무너뜨릴 건물이 가까이에 없습니다" if tool == "raze" else ("이곳에는 지금 배를 댈 수 없습니다" if tool == "land" else ""))
	if not wc.keys.is_empty(): wc.save()
	Snd.play("ui_press"); return true

func input(e: InputEvent) -> void:
	if e is InputEventKey:
		if e.pressed and not e.echo: press(e.physical_keycode)
	elif e is InputEventMouseButton: _mouse(e)
	elif e is InputEventMouseMotion:
		if _drag != "": _moved += e.relative.length()
		if _drag == "look" and _moved > 4.0: wc.look(e.relative); _lit_mode()
		elif _drag == "pan" and _moved > 4.0: wc.pan(e.relative, _pic.size.y); _lit_mode()
	elif e is InputEventScreenTouch:
		if e.pressed:
			_down[e.index] = e.position; if _down.size() == 1: _moved = 0.0
		else:
			if _down.size() == 1 and _moved < Ui.TOUCH_SLOP: _tap(e.position)
			_down.erase(e.index)
	elif e is InputEventScreenDrag and _down.has(e.index):
		_moved += e.relative.length()
		if _down.size() == 1:
			_down[e.index] = e.position; if _moved > Ui.TOUCH_SLOP: wc.look(-e.relative, 0.0042); _lit_mode()   # (the land goes with the finger)
		elif _down.size() == 2:
			var o: Vector2 = _down.values()[0 if _down.keys()[1] == e.index else 1]; var was: float = (_down[e.index] as Vector2).distance_to(o); _down[e.index] = e.position
			wc.dolly((e.position.distance_to(o) - was) * 0.03); wc.pan(e.relative * 0.5, _pic.size.y); _lit_mode()
func _lit_mode() -> void: if not _opts.mode.free.get_meta("on", false): _lit()
func _mouse(e: InputEventMouseButton) -> void:
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP: if e.pressed: wc.dolly(1.6); _lit_mode()
		MOUSE_BUTTON_WHEEL_DOWN: if e.pressed: wc.dolly(-1.6); _lit_mode()
		MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
			if e.pressed: _drag = "look" if e.button_index == MOUSE_BUTTON_RIGHT else "pan"; _moved = 5.0
			else: _drag = ""
		MOUSE_BUTTON_LEFT:
			if e.pressed: _drag = "pan"; _moved = 0.0
			else:
				if _drag == "pan" and _moved <= 4.0: _tap(e.position)
				_drag = ""
func _tap(at: Vector2) -> void:
	if frame != 0: frame = 2; framed(); return
	strike(_under(at))
## a key (a pad's button comes as one: PAD). true: it was the desk's
func press(k: int) -> bool:
	if k >= KEY_1 and k < KEY_1 + TOOLS.size(): pick(TOOLS[k - KEY_1][0]); return true
	match k:
		KEY_TAB: side = 1 - side; _lit()
		KEY_V: film("auto")
		KEY_F: film("free")
		KEY_C: film("map")
		KEY_N:
			if wc.mode in ["free", "track"]: film("auto")
			else: wc.next()
		KEY_K: key()
		KEY_L: play()
		KEY_SPACE: hold_war()
		KEY_BRACKETLEFT, KEY_MINUS: faster(-1)
		KEY_BRACKETRIGHT, KEY_EQUAL: faster(1)
		KEY_H: framed()
		KEY_Z: wc.zoom(wc.lens + 1); _lit()
		KEY_G: strike(wc.focus)
		KEY_T: m.open_roster()
		KEY_M: m.open_map("play")
		KEY_ESCAPE, KEY_P:
			if tool != "": tool = ""; _lit()
			else: m.pause_game()
		_: return false
	return true
const PAD := {JOY_BUTTON_A: KEY_G, JOY_BUTTON_B: KEY_N, JOY_BUTTON_X: KEY_SPACE, JOY_BUTTON_Y: KEY_V, JOY_BUTTON_LEFT_SHOULDER: KEY_BRACKETLEFT, JOY_BUTTON_RIGHT_SHOULDER: KEY_BRACKETRIGHT, JOY_BUTTON_DPAD_UP: KEY_K, JOY_BUTTON_DPAD_DOWN: KEY_H, JOY_BUTTON_DPAD_LEFT: KEY_T, JOY_BUTTON_RIGHT_STICK: KEY_Z, JOY_BUTTON_START: KEY_ESCAPE, JOY_BUTTON_BACK: KEY_M}
func pad(b: int) -> void:
	if b == JOY_BUTTON_DPAD_RIGHT: var i := 0; for q in TOOLS.size(): if TOOLS[q][0] == tool: i = q + 1; pick(TOOLS[i % TOOLS.size()][0]); return
	if PAD.has(b): press(PAD[b])

# ---------------- what is drawn ----------------
func _paint() -> void:
	if war == null: return
	var s := _pic.size; var f := 0.0
	for n in war.nukes: f = maxf(f, n.flash(wc.p))
	if sky != null: f = maxf(f, sky.flash * 0.10)
	if f > 0.002: _pic.draw_rect(Rect2(Vector2.ZERO, s), Color(1.0, 0.98, 0.94, f * (0.35 if wc.steady else 1.0)))
	var h := maxf(0.0, (s.y - s.x / WIDE) * 0.5) if frame == 2 else 0.0; if frame != 0: subs.draw(_pic, ui, Rect2(0, h, s.x, s.y - 2.0 * h))
	if frame == 2: _pic.draw_rect(Rect2(0, 0, s.x, h), Color.BLACK); _pic.draw_rect(Rect2(0, s.y - h, s.x, h), Color.BLACK)
	if frame != 0: return
	_top(s); _mark(s)
	var c := wc.caption(); if c != "": _text(ui.f_bold, c, Vector2(16.0 + float(ui.safe[0]), _bar.position.y - 14.0), 15, Ui.INK)
func _text(f: Font, t: String, at: Vector2, fs: int, col: Color, center := false) -> void:
	fs = roundi(fs * big)
	if center: at.x -= f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5
	_pic.draw_string_outline(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(Ui.NIGHT, 0.85)); _pic.draw_string(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
func _top(s: Vector2) -> void:
	var u := big; var w := minf(520.0 * u, s.x - 150.0); var x := (s.x - w) * 0.5; var y := 12.0 + float(ui.safe[1]); var a := war.standing(0); var b := war.standing(1); var k := float(a) / maxf(1.0, a + b)
	var short := w < 400.0; var l := "국군 %d%s" % [a, "" if short else " · 도시 %d" % war.held(0)]; var r := "북한군 %d%s" % [b, "" if short else " · 도시 %d" % war.held(1)]; if war.over == 0: r = "북한군 %d부대 항복" % b
	_text(ui.f_bold, l, Vector2(x, y + 14.0 * u), 14, BLUE); _text(ui.f_bold, r, Vector2(x + w - ui.f_bold.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(14.0 * u)).x, y + 14.0 * u), 14, RED)
	_text(ui.f_mono, clock(), Vector2(s.x * 0.5, y + 14.0 * u), 15, Ui.INK, true); if not short: _text(ui.f_bold, WarSubs.day_word(war.time), Vector2(s.x * 0.5, y + 19.0 * u + 21.0 * u), 12, Color(Ui.INK, 0.85), true); y += 22.0 * u; _pic.draw_rect(Rect2(x, y, w, 5.0 * u), Color(RED, 0.9)); _pic.draw_rect(Rect2(x, y, w * k, 5.0 * u), Color(BLUE, 0.95)); _pic.draw_rect(Rect2(x + w * k - 1.0, y - 3.0 * u, 2.0 * u, 11.0 * u), Ui.INK)
	var ty := y + (30.0 if short else 44.0) * u
	if war.turned >= 0.0: _text(ui.f_bold, "북한 전역 점령" if war.over == 0 else "국군 총반격 · 북한 도시 %d / %d 점령" % [war.taken(), Korea.NORTH_CITIES.size()], Vector2(s.x * 0.5, y + (24.0 if short else 38.0) * u), 13, BLUE, true); ty += 20.0 * u
	for q: Array in says:
		var fs := 26 if q[1] else 15; if ui.f_bold.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs * u)).x > s.x - 32.0: fs = 15
		_text(ui.f_title if fs > 20 else ui.f_bold, q[0], Vector2(s.x * 0.5, ty + (8.0 * u if fs > 20 else 0.0)), fs, Color(Ui.INK, minf(1.0, q[2] * 2.0)), true); ty += (36.0 if fs > 20 else 22.0) * u
	if tool != "": _text(ui.f_bold, SAY[tool], Vector2(s.x * 0.5, _bar.position.y - 14.0), 15, Ui.SODIUM, true)
	elif held: _text(ui.f_bold, "멈춤", Vector2(s.x * 0.5, _bar.position.y - 14.0), 15, Ui.INK, true)
## where the picked thing would come down, and how far it reaches
func _mark(_s: Vector2) -> void:
	if tool == "" or not _spot.is_finite() or get_viewport().gui_get_hovered_control() != null: return
	var c: Camera3D = m.cam; var rs := [{"shell": 7.0, "raid": 6.0, "missile": 5.0, "go": 5.0, "raze": 7.0, "land": 9.0}.get(tool, 0.0)]
	if tool == "nuke": var y := float(WarNuke.YIELDS[kt]); rs = [WarNuke.reach(y, 5.0, air), WarNuke.reach(y, 1.5, air)]
	for i in rs.size():
		var l := PackedVector2Array()
		for q in 41:
			var a := TAU * q / 40.0; var p := _spot + Vector3(cos(a), 0, sin(a)) * float(rs[i]); p.y = maxf(0.1, war.ground(p.x, p.z)) + 0.15
			if c.is_position_behind(p): l.clear(); break
			l.push_back(c.unproject_position(p))
		if l.size() > 2: _pic.draw_polyline(l, Color(Ui.SODIUM if i == 0 else Ui.INK, 0.95 if i == 0 else 0.5), 2.0, true)
