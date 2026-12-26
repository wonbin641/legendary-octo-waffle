extends "res://tests/studio/studio.gd"
## 촬영소 (1.111.0): the filming mode, for a person: the bot fights (or you do, F8) and you fly the camera, mark a way for it
## and save it as a shot file. Nothing is filmed here: "studio.sh shot <name>" plays the same fight again and films it at its best.
## So all that changes the fight is written down with its frame: how fast it goes (F6), 1인칭 or 3인칭 (F2).
const HELP := """촬영 모드
F1  이 도움말
F2  카메라: 1인칭 · 3인칭 · 따라가기 · 적을 돌기 · 자유
마우스, I J K L, U O  자유 카메라: 보기, 움직이기, 내리기·올리기
휠  빠르기      [ ]  시야각
F5  HUD      F6  슬로우 모션 (1 · 0.5 · 0.25 · 0.1배)
F7  싸움 멈추기 (카메라는 움직임)
F8  봇이 싸우기 / 내가 직접 싸우기
F9  지금 자리를 길의 점으로 찍기
F10  길 미리 보기, 한 번 더 누르면 저장      Backspace  마지막 점 지우기
F12  사진 (film 폴더)
Insert  무적      Delete  무한 탄약      Esc  마우스 놓기

내가 직접 싸운 것은 똑같이 다시 만들 수 없어요.
그때는 윈도우의 화면 녹화(Win+Alt+R)로 찍으세요."""
const MODES := ["eye", "third", "follow", "orbit", "free"]
const NAMES := {"eye": "1인칭", "third": "3인칭", "follow": "따라가기", "orbit": "적을 돌기", "free": "자유 카메라"}
const SPEEDS := [1.0, 0.5, 0.25, 0.1]
const READ := [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_SPACE, KEY_CTRL, KEY_C, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_Q, KEY_E, KEY_EQUAL, KEY_MINUS]   # the game reads these from Input itself
var mode := "third"; var fresh := true; var mode_t := 0.0; var hud_on := false; var held := false; var mine := false; var ever_mine := false; var ammo := true
var sp := 0; var sp_want := -1; var view_want := "-"; var sp_log: Array = []; var view_log: Array = []
var at := Vector3.ZERO; var vel := Vector3.ZERO; var turn := Vector2.ZERO; var turn_v := Vector2.ZERO; var moved := Vector2.ZERO; var fast := 6.0; var fov := 55.0; var fov_v := 55.0; var down := {}
var keys_: Array = []; var show := -1.0; var shown := false; var words := ""; var words_t := 0.0; var help_t := 12.0; var helping := true; var photo := false; var clock := 0
var panel: Label; var line: Label; var layer: CanvasLayer; var save_to := ""

func _ready() -> void:
	Store.ephemeral = true; Cloud.mute(); _options()
	if o.who == "": o.who = "man"   # (from outside there is somebody to be seen)
	main = load("res://main.tscn").instantiate(); add_child(main); await get_tree().process_frame
	_begin(); main.command("music on")
	layer = CanvasLayer.new(); layer.layer = 120; add_child(layer); var f := SystemFont.new(); f.font_names = PackedStringArray(["Malgun Gothic", "Noto Sans CJK KR", "sans-serif"])
	for i in 2:
		var l := Label.new(); var ls := LabelSettings.new(); ls.font = f; ls.font_size = 18; ls.outline_size = 6; ls.outline_color = Color(0, 0, 0, 0.8); l.label_settings = ls; l.position = Vector2(24, 60 if i == 0 else 20); layer.add_child(l)
		if i == 0: panel = l
		else: line = l
	panel.text = HELP
	await _lead(); _after(); on = true; clock = Time.get_ticks_usec()

func _process(delta: float) -> void:
	if not on: return
	if DisplayServer.get_name() != "headless":   # (--fixed-fps lets the game run as fast as it can: kept to a clock here)
		var wait := clock + 16667 - Time.get_ticks_usec()
		if wait > 0: OS.delay_usec(wait)
		clock = Time.get_ticks_usec()
	if main.state == "paused" and not mine: main.ui.show_screen(""); main._set_state("playing"); Snd.away(false)
	if not held: _before(delta)

func _before(dt: float) -> void:
	if sp_want >= 0: sp = sp_want; sp_want = -1; _speed(SPEEDS[sp]); sp_log.push_back([gf, SPEEDS[sp]])
	if view_want != "-": _third(view_want != "", view_want if view_want != "" else str(o.who)); view_log.push_back([gf, view_want]); view_want = "-"
	if not mine:   # (what is pressed by hand is not for the fight: each key as the bot has it)
		for c in READ:
			var want := bool(keys.get(c, false))
			if Input.is_physical_key_pressed(c) != want: var e := InputEventKey.new(); e.physical_keycode = c; e.keycode = c; e.pressed = want; Input.parse_input_event(e); Input.flush_buffered_events()
	super(dt)

func _hands(dt: float) -> void:
	if not mine: super(dt); return
	if ammo: var s: Dictionary = main.guns.st(); s.reserve = maxi(int(s.reserve), 240)

func say(t: String) -> void: words = t; words_t = 4.0

func _input(e: InputEvent) -> void:
	if not on: return
	if e is InputEventMouseMotion and mode == "free" and not mine and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: moved += e.relative; return
	if e is InputEventMouseButton and e.pressed and not mine:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: fast = minf(fast * 1.2, 60.0); say("빠르기 %.1f m/s" % fast)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: fast = maxf(fast / 1.2, 0.5); say("빠르기 %.1f m/s" % fast)
		elif mode == "free": _grab(true)
		return
	if not e is InputEventKey or e.echo: return
	down[e.physical_keycode] = e.pressed
	if not e.pressed: return
	var mark_it := true
	match e.physical_keycode:
		KEY_F1: helping = not helping; help_t = INF
		KEY_F2:
			if not mine: _mode(MODES[(MODES.find(mode) + 1) % MODES.size()])
		KEY_F5: hud_on = not hud_on
		KEY_F6: sp_want = ((sp_want if sp_want >= 0 else sp) + 1) % SPEEDS.size(); say("%s배" % SPEEDS[sp_want])
		KEY_F7: held = not held; main.hold = held; say("싸움을 멈췄어요" if held else "싸움이 이어져요")
		KEY_F8: _mine(not mine)
		KEY_F9: _point()
		KEY_F10: _way_key()
		KEY_BACKSPACE:
			if not mine and not keys_.is_empty(): keys_.pop_back(); shown = false; say("점을 지웠어요 (남은 점 %d개)" % keys_.size())
		KEY_F12: _photo()
		KEY_INSERT: Store.settings.god = not Store.settings.god; ever_mine = true; say("무적 " + ("켬" if Store.settings.god else "끔 (이제부터의 싸움은 파일로 다시 만들 수 없어요)"))
		KEY_DELETE: ammo = not ammo; say("무한 탄약 " + ("켬" if ammo else "끔") + (" (내가 싸울 때만)" if not mine else ""))
		KEY_ESCAPE:
			mark_it = not mine
			if not mine: _grab(false)
		_: mark_it = not mine
	if mark_it: get_viewport().set_input_as_handled()

func _grab(yes: bool) -> void: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if yes else Input.MOUSE_MODE_VISIBLE

func _mode(m: String) -> void:
	if m == "free": var c := _shown(); at = c.global_position; turn = Vector2(c.global_rotation.y, c.global_rotation.x); vel = Vector3.ZERO; turn_v = Vector2.ZERO; fov = clampf(c.fov, 12.0, 100.0); fov_v = fov
	mode = m; fresh = true; mode_t = 0.0; show = -1.0; _grab(m == "free"); say(NAMES[m])
	var was_on: bool = main.v3.on
	if (m == "eye") == was_on: view_want = "" if m == "eye" else str(o.who)

func _shown() -> Camera3D: return lens if lens.current else (main.v3.cam if main.v3.up_now else main.cam) as Camera3D

func _mine(yes: bool) -> void:
	if held: held = false; main.hold = false
	_let_go(); mine = yes; main.set_process_unhandled_input(yes); show = -1.0
	if yes: ever_mine = true; mode = "third" if main.v3.on else "eye"; hud_on = true; main.look_mode = "lock"; main.guns.look_mode = "lock"; main.request_lock(); say("직접 싸워요. 이제부터의 싸움은 파일로 다시 만들 수 없어요: Win+Alt+R로 찍으세요")
	else: hud_on = false; main.look_mode = "drag"; main.guns.look_mode = "drag"; _grab(false); say("봇이 싸워요")

func _point() -> void:
	var c := _shown(); var y := c.global_rotation.y; var f := gf
	if not keys_.is_empty(): y = float(keys_.back()[4]) + wrapf(y - float(keys_.back()[4]), -PI, PI); f = maxi(f, int(keys_.back()[0]) + 30) if not held else maxi(f, int(keys_.back()[0]) + 90)   # (points marked while the fight stands still are a second and a half apart)
	var p := c.global_position; keys_.push_back([f, snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001), snappedf(y, 0.0001), snappedf(c.global_rotation.x, 0.0001), snappedf(c.fov, 0.01)]); shown = false; show = -1.0
	say("점 %d · %.1f초" % [keys_.size(), f * STEP])

func _way_key() -> void:
	if keys_.size() < 2: say("F9로 점을 둘 이상 찍어 주세요"); return
	if not shown: shown = true; show = float(keys_[0][0]); say("길을 미리 봐요. 한 번 더 누르면 저장해요"); return
	if ever_mine: say("직접 싸웠거나 무적을 바꾼 싸움은 저장할 수 없어요. 게임을 다시 켜 주세요"); return
	var first := int(keys_[0][0]); var end := int(keys_.back()[0])
	if end - first > 1200: say("길이 20초를 넘어요 (%.0f초). 점을 지워 짧게 해 주세요" % ((end - first) * STEP)); return
	var to := save_to
	if to == "":
		var i := 1
		while FileAccess.file_exists(DIR + "live%d.json" % i): i += 1
		to = DIR + "live%d.json" % i
	var d := {"note": "made in the filming mode", "stage": int(o.stage), "seed": int(o.seed), "who": o.who, "hand": float(o.hand), "bot": o.bot, "skip": first,
		"speeds": sp_log.filter(func(q): return q[0] < end), "views": view_log.filter(func(q): return q[0] < end), "shots": [{"kind": "path", "secs": (end - first + 1) / 60.0, "keys": keys_}]}
	var file := FileAccess.open(to, FileAccess.WRITE)
	if file == null: say("저장하지 못했어요"); return
	file.store_string(JSON.stringify(d, "  ", false)); file.close(); var nm := to.get_file().get_basename(); say("저장했어요: %s  (찍기: studio.sh shot %s)" % [nm, nm]); print("LIVE saved ", nm); words_t = 10.0; keys_ = []; shown = false

func _photo() -> void:
	photo = true; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var img := get_viewport().get_texture().get_image(); photo = false
	var dir := ProjectSettings.globalize_path("res://").path_join("../../film").simplify_path(); DirAccess.make_dir_recursive_absolute(dir); var i := 1
	while FileAccess.file_exists("%s/photo%d.png" % [dir, i]): i += 1
	say("사진: film/photo%d.png" % i if img.save_png("%s/photo%d.png" % [dir, i]) == OK else "사진을 저장하지 못했어요")

func film() -> void:
	if not on: return
	frames += 1; help_t -= STEP; words_t -= STEP; mode_t += STEP; layer.visible = not photo; panel.visible = helping and help_t > 0.0
	line.text = "%s · %.1f초 · %s배 · 점 %d%s%s" % [NAMES[mode], gf * STEP, SPEEDS[sp], keys_.size(), (" · 멈춤" if held else "") + (" · 벽 속" if mode == "free" and _cam_in_wall(lens) else ""), "    " + words if words_t > 0.0 else ""]
	if not main.state in ["playing", "paused"]: line.text = "이 판의 싸움이 끝났어요. 창을 닫고 다시 켜 주세요"; return
	var own := mode in ["eye", "third"] and show < 0.0
	if mine: return   # (the game as it is)
	_bare(hud_on and not photo, own)
	if show >= 0.0:
		rig.fly(keys_, show); show += 1.0
		if show > float(keys_.back()[0]): show = -1.0; fresh = true; say("F10을 한 번 더 누르면 저장해요")
	elif own: _look((main.v3.cam if main.v3.up_now else main.cam) as Camera3D); return
	elif mode == "free": _fly()
	else:
		if mode == "orbit" and rig.who != null and not rig.who.alive and mode_t > 3.0: fresh = true
		if fresh: mode_t = 0.0
		rig.shoot({"kind": mode, "ease": false, "turn": mode_t * 18.0 if mode == "orbit" else 0.0, "shake": 0.0}, 1.0, fresh); fresh = false
	_look(lens); _light(lens.position)

## the free camera: what the hand does is a push, and it glides on a little and stops
func _fly() -> void:
	turn_v = turn_v.lerp(-moved * 0.0016 * lerpf(0.3, 1.0, fov_v / 90.0), 0.16); moved = Vector2.ZERO; turn += turn_v; turn.y = clampf(turn.y, -1.5, 1.5)
	var k := func(c: Key) -> float: return 1.0 if down.get(c, false) else 0.0
	var b := Basis.from_euler(Vector3(turn.y, turn.x, 0.0)); var go: Vector3 = b * Vector3(k.call(KEY_L) - k.call(KEY_J), 0.0, k.call(KEY_K) - k.call(KEY_I)) + Vector3.UP * (k.call(KEY_O) - k.call(KEY_U))
	vel = vel.lerp(go.limit_length(1.0) * fast, 1.0 - exp(-STEP * 3.5)); at += vel * STEP
	fov = clampf(fov + (k.call(KEY_BRACKETRIGHT) - k.call(KEY_BRACKETLEFT)) * 0.6, 12.0, 100.0); fov_v = lerpf(fov_v, fov, 0.1)
	lens.position = at; lens.rotation = Vector3(turn.y, turn.x, 0.0); lens.fov = fov_v; lens.attributes = null
