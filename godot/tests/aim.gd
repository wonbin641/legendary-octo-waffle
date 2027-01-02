extends Node
## Aiming, in the whole game with a real window: each gun you can take into stage 1 (iron sights), aimed all the way, leaves the
## middle of the screen as it is without the gun (held on its sight line, as before 1.5.5, the top of most guns sat right under
## the aim), and the gun is drawn no bigger for the zoom (the world zooms, the gun in your hands does not, as the browser
## game's own camera for it). The toy guns and the optics are checked by rays in tests/run.gd. Needs a real window:
## xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --path godot res://tests/aim.tscn
## (the 초기화면's checks alone, for a version that runs only the checks of what it changed (CLAUDE.md) and changed only it: ... res://tests/aim.tscn -- --only=title; the input's,
## a computer's touch screen and the game pad: -- --only=input; the shop's on a computer's screen: -- --only=shop; 1.74.0's,
## the skill game-detail-bar's in the whole game: -- --only=skill; 1.93.0's records: -- --only=records; 1.95.0's 3인칭 and the hero: -- --only=view3; the elf's scope, stage 6's law, (1.101.0): -- --only=law (with --rendering-driver vulkan: --only=law --fplus); stage 4-2's queen bee, her charge and her honey, 1.102.0: -- --only=queen, and stage 4's 드론 A and how it goes up, 1.100.0: -- --only=drone (with --rendering-driver vulkan as the computer draws it); the green line round a tamed animal, 1.104.0: -- --only=tame (with both renderers too); stage 5's room and the toys in your hands, its glare, the
## rubber bands, the water and the ruler's wobble, and 5-1's kitchen's glare: -- --only=toy, 1.81.0; the guns of stage 1 aimed, their heat, the health bars, the laser's light: -- --only=guns, 1.102.0; the kitchen, 1.87.0; the sky
## from the edges of the wide maps: -- --only=sky, 1.99.1, with this driver and with vulkan; the computer's own game at 낮음, and the edges of its picture: -- --only=pc, 1.105.0, with both; the docks' containers, worn and dull: -- --only=worn, 1.107.0, with both). The computer's renderer, Forward+, alone (1.78.0: the smoke
## over a wall the muzzle lights; 1.87.0: 5-1's kitchen's glare): ... godot --rendering-driver vulkan ... res://tests/aim.tscn -- --only=fplus (lavapipe will do; --room=kitchen, bath or living after it, or after --only=toy: that room alone, 1.97.0; --room=smoke after it: the smoke alone, 1.99.1)
## Its final checks (run 50 times or more and never failed: final_check) are told only by the final test, which runs only when
## the owner says "최종 테스트 돌려" or with the full tests of a version whose middle number is a multiple of 30: the same command with res://tests/final/final_aim.tscn (final/README.md)

const R := 0.05   # the middle: a disc 5 % of the screen's height across each way from the aim
var fails := 0
var told := 0   # the checks told in this run (ok or FAIL)
var main
## the final test's (final/final_aim.gd sets it): then the final checks are told and the everyday ones not. An everyday run
## leaves the final checks out (written final_check(...) here) but does their work all the same, so every other check
## sees what it always saw
var final_mode := false

## the ledger of test runs (tests/ledger.gd): each check told, so the ones that have earned the final test can be found
var ledger = preload("res://tests/ledger.gd").new("aim")
func check(name: String, ok: bool, info = "") -> void:
	if not final_mode: _tell(name, ok, info)

## a final check (it ran 50 times or more and never failed): told in the final test only
func final_check(name: String, ok: bool, info = "") -> void:
	if final_mode: _tell(name, ok, info)

func _tell(name: String, ok: bool, info) -> void:
	print(("ok   " if ok else "FAIL ") + name + ((" " + str(info)) if str(info) != "" else ""))
	told += 1
	if not ok: fails += 1
	ledger.note(name, ok)

## the engine's log, heard while the checks run (tests/watch.gd; 1.76.1, the code review's G-1 and G-3): an error no check
## expected fails the run, as does a run that told no check (an --only that names no block of it) or one that never ends
var watch = preload("res://tests/watch.gd").new()
const ONLY := ["title", "guns", "input", "shop", "skill", "fplus", "toy", "records", "view3", "sky", "drone", "law", "queen", "tame", "pc", "finest", "ship", "dazzle", "patrol", "worn"]
const LIMIT_S := 2400.0   # (1.110.0: a whole run in one window takes some twenty minutes by now; 900 till then)
## the run's own checks (watch.verdicts): told in both modes, not in the ledger
func _harness(name: String, ok: bool, info = "") -> void:
	print(("ok   " if ok else "FAIL ") + name + ((" " + str(info)) if str(info) != "" else ""))
	if not ok: fails += 1
func _limit() -> void:
	await get_tree().create_timer(LIMIT_S, true, false, true).timeout
	_harness("the run ended within %d s" % int(LIMIT_S), false, "%d checks told by then" % told)
	print("%d FAILED" % fails); get_tree().quit(1)

## the end of a run: how many checks it told, the ledger written, and the verdict
func _end() -> void:
	for v: Array in watch.verdicts(told): _harness(v[0], v[1], v[2])
	print("%d %s checks told" % [told, "final" if final_mode else "everyday"])
	ledger.save(final_mode); print("ALL OK" if fails == 0 else "%d FAILED" % fails)
	get_tree().quit(1 if fails > 0 else 0)

func _frames(n := 2) -> void:
	for i in n: await get_tree().process_frame
## so long by the game's time. The world is drawn only in the last of it (tests/unseen.gd, 1.102.0): nobody looks at the frames
## before, and drawn by the processor alone each took half a second and more, which the game counts as an eighth of one, so
## a wait of a second took four and more
var unseen = preload("res://tests/unseen.gd").new()
const SEEN := 0.45
func _wait(s: float) -> void:
	var tm := get_tree().create_timer(s); var over := [false]; tm.timeout.connect(func() -> void: over[0] = true)
	while not over[0]:
		unseen.draw(main, tm.time_left < SEEN); await get_tree().process_frame
	unseen.draw(main, true)
## the share of the middle that differs between two pictures
func _differs(a: Image, b: Image) -> float:
	var c := Vector2(a.get_width() / 2.0, a.get_height() / 2.0); var r := a.get_height() * R; var n := 0; var hit := 0
	for y in range(int(c.y - r), int(c.y + r) + 1):
		for x in range(int(c.x - r), int(c.x + r) + 1):
			if Vector2(x, y).distance_to(c) > r: continue
			n += 1; var p := a.get_pixel(x, y); var q := b.get_pixel(x, y)
			if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.06: hit += 1
	return float(hit) / maxf(1.0, n)

func _ready() -> void:
	OS.add_logger(watch)   # (first: every error from here on is heard)
	_limit()
	Store.ephemeral = true   # (nothing the checks write reaches this machine's own save and settings)
	Cloud.mute()   # (whoever is signed in on this machine: the checks' saves go to no account)
	main = load("res://main.tscn").instantiate(); add_child(main)
	await _frames(3)
	if DisplayServer.get_name() == "headless": print("FAIL needs a real window: run under xvfb-run as at the top of this file"); get_tree().quit(1); return
	var keep_save: Dictionary = Store.save.duplicate(true); var keep_settings: Dictionary = Store.settings.duplicate(true)   # (put back at the end)
	Store.save = Store.save0(); Store.settings.dev = true; Store.settings.god = true   # (every gun to hand; nothing hurts you while you look)
	var ids := ["pistol", "shotgun", "rifle", "smg", "gl", "lmg", "rocket"]; Store.save.loadout = ids.duplicate()
	var only := ""; var room := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="): only = arg.trim_prefix("--only=")
		if arg.begins_with("--room="): room = arg.trim_prefix("--room=")   # (1.97.0: with toy or fplus, one room's glare alone: the one whose look was changed)
	if room != "": _harness("--room names a room of --only=toy and --only=fplus %s, or fplus's smoke" % str(ROOMS), (room in ROOMS and only in ["toy", "fplus"]) or (room == "smoke" and only == "fplus"), room)
	if only != "": _harness("--only names a block of this test " + str(ONLY), only in ONLY, only)
	if only == "" or only == "title": await _title_check(); await _title_look_check(); await _brief_check(); await _left_on_check(); await _old_out_check()
	if only == "input": await _input_check()
	if only == "" or only == "shop": await _shop_check()
	if only == "" or only == "skill": await _skill_check()
	if only == "records": await _records_check()
	if only == "view3": await _view3_check()
	if only == "sky": await _sky_check()   # (to be run with both renderers: the full run, opengl3, has it too, but the flaw it was made for was Forward+'s)
	if only == "drone": await _drone_check()
	if only == "law": await _law_check(); await _forge_check(); await _cloak_check(); await _ball_check(); await _ult_check()
	if only == "queen": await _queen_check()
	if only == "tame": await _tame_check()
	if only == "finest": await _finest_check()   # (Forward+ only: what 최고 adds is drawn by nothing else; 1.106.0)
	if only == "pc": await _pc_check()   # (to be run with both renderers: 낮음 is drawn by either on a computer)
	if only == "ship": await _ship_check(); await _ship_dazzle_check()
	if only == "dazzle": await _ship_dazzle_check()   # (the second half of "ship" alone)
	if only == "patrol": await _patrol_check()
	if only == "worn": await _worn_check()   # (to be run with both renderers: what shines and how strong a colour comes out is each one's own)
	if only == "fplus":   # (Forward+ only: the full run's driver, opengl3, draws with the compatibility renderer; 5-1's kitchen's glare as the computer draws it, 1.87.0, 5-2's bathroom's, 1.89.0, and 5-3's living room's and its television's light, 1.90.0)
		if room in ["", "smoke"]: await _fplus_check()   # (--room=smoke: this one alone, 1.99.1; the whole block takes 13 minutes here)
		main.command("gfx high"); await _rooms_glare(room)   # (at 최고, chosen by hand: the floors that mirror the lights are the most dazzling a computer draws. 1.106.0; one room alone was looked at on 자동 until then)
	if only == "toy":   # (as the full run has them, the ruler's after the water gun's; 5-1's kitchen, 1.87.0, 5-2's bathroom, 1.89.0, and 5-3's living room and its television's light, 1.90.0, last)
		if room == "": await _toy_glare_check(); await _gatling_check(); await _water_check(); await _ruler_check()
		await _rooms_glare(room)
	if only != "" and only != "guns":   # (CLAUDE.md: a version that doesn't run the full tests runs the checks of what it changed: the 초기화면's, the input's, the shop's, 1.74.0's or stage 5's)
		main.to_menu(); Store.save = keep_save; Store.settings = keep_settings; Store.persist(); Store.persist_settings()
		_end(); return
	main.command("start 1"); await _wait(1.0); main.player.invuln = 1e9
	var covered := {}
	for id in ids:
		main.guns.switch_to(id); await _wait(0.6)
		main.guns.ads_held = true; await _wait(1.0)
		main.hold = true; await _frames(2)   # (1.82.0: stage 1's snow, clouds and sea move by themselves; the clock held while the two pictures are taken, so the gun is all that differs)
		var a := get_viewport().get_texture().get_image()
		main.view.visible = false; await _frames(3)
		var b := get_viewport().get_texture().get_image(); main.view.visible = true; main.hold = false
		covered[id] = snappedf(_differs(a, b), 0.001)
		if id == "rifle": await _lens_check()
		main.guns.ads_held = false; await _wait(0.4)
	final_check("aimed all the way, no gun hides what you aim at: the middle of the screen looks the same with the gun as without it, for every gun of stage 1",
		covered.values().all(func(v): return v <= 0.01), covered)
	main.guns.ads_held = false; await _calm_check()
	await _bar_check()
	await _heat_check()
	await _laser_light_check()
	if only == "guns":   # (1.102.0: the guns of stage 1 alone, aimed, their heat, the health bars, the laser's light: with the other blocks the whole test in parts)
		main.to_menu(); Store.save = keep_save; Store.settings = keep_settings; Store.persist(); Store.persist_settings()
		_end(); return
	await _toy_glare_check()
	await _gatling_check()
	await _water_check()
	await _ruler_check()
	await _input_check()
	final_check("whatever names no font of its own (a drop-down's list, a tooltip) is drawn in the game's body font, which has the Korean (on the web, with no system fonts behind Godot's own, it came out as boxes)",
		ThemeDB.fallback_font == main.f_body and main.f_body.has_char("총".unicode_at(0)) and main.f_body.has_char("탄".unicode_at(0)))
	await _kitchen_glare_check()   # (1.87.0: last of all, so no check before it sees anything else)
	await _bath_glare_check()   # (1.89.0: after the kitchen's; the yard's between them, 1.88.0, went in 1.92.0)
	await _living_glare_check()   # (1.90.0: after the bathroom's)
	await _living_tv_check()   # (1.90.0: its television's light, L-15)
	await _records_check()   # (1.93.0: a clear in the whole game and its records; after them all)
	await _view3_check()   # (1.95.0: 3인칭 and the hero)
	await _sky_check()   # (1.99.1: the sky from the edges of the wide maps)
	await _drone_check()   # (1.100.0: stage 4's 드론 A drawn, after them all)
	await _law_check()   # (1.101.0: the elf's scope, after them all)
	await _forge_check()   # (1.102.0: the dwarf's giant turret and hammer, drawn)
	await _cloak_check()   # (1.107.0: 바람걸음 drawn on you)
	await _ball_check()   # (1.107.0: the ball of 악마의 속삭임's way 1)
	await _ult_check()   # (1.107.0: stage 6's ultimates, and how far they reach)
	await _queen_check()   # (1.102.0: stage 4-2's queen bee drawn, after them all)
	await _tame_check()   # (1.104.0: the green line round the animals you have tamed, drawn, after them all)
	await _ship_check()   # (1.107.0: stage 4's ship drawn, after them all)
	await _ship_dazzle_check()   # (1.121.0: it does not dazzle, and its enemies stand out of it)
	main.to_menu(); Store.save = keep_save; Store.settings = keep_settings; Store.persist(); Store.persist_settings()
	_end()

## the health bars, as drawn: an enemy at 60 % seven metres ahead, looked at from the north, east, south and west: along its
## bar, the colour runs unbroken from its left end to 60 % of it (no marks at the quarters: 1.26.5) and the rest is dark (the
## old bars' colour ran from the right seen from the south, and hid behind the bar's own dark from the east and the west)
## a left click on a control, as the mouse sends it (in the viewport's own coordinates, whatever the window's scale)
func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_transform_with_canvas() * (c.size * 0.5)
	for down in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = at; e.global_position = at
		get_viewport().push_input(e, true); await _frames()
func _esc() -> void:
	for down in [true, false]:
		var e := InputEventKey.new(); e.keycode = KEY_ESCAPE; e.physical_keycode = KEY_ESCAPE; e.pressed = down; Input.parse_input_event(e); await _frames()
## the mouse moved to p (the viewport's own coordinates), as a mouse sends it
func _move(p: Vector2) -> void:
	_move_now(p); await _frames()
## the same, the frame not let go on (what it does at once)
func _move_now(p: Vector2) -> void:
	var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; get_viewport().push_input(e, true)
## a key pressed and let go, as the keyboard sends it
func _key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new(); e.keycode = code; e.physical_keycode = code; e.pressed = down; Input.parse_input_event(e); await _frames()

## the 초기화면 on a computer (1.68.0, the owner's): the game opens on it, three boxes down the middle with nothing off the screen,
## squeezed or on top of another; a click on 하드모드 goes into the 메인메뉴 with no auto-fire, Esc from there comes back, a click on
## 이지모드 goes in with auto-fire and stage 2's zombie corpse shot on, with the mouse's own aim (the jab at a crate stays the
## touch screen's) and the view calm as you shoot (1.70.0); the 메인메뉴's chip names the mode and goes back. The save left as found
func _title_check() -> void:
	var ui = main.ui; var keep_s: Dictionary = Store.save.duplicate(true)
	var t_open: bool = main.state == "menu" and ui.cur == "title"; var t_issues: Array = ui.audit()
	var rects: Array = ["easy", "hard", "login"].map(func(k): return (ui.title_btns[k] as Control).get_global_rect())
	var mid: float = ui.get_viewport_rect().size.x * 0.5
	var down_mid: bool = rects.all(func(r): return absf((r as Rect2).get_center().x - mid) < 2.0 and (r as Rect2).size.x >= 300.0) \
		and (rects[0] as Rect2).end.y < (rects[1] as Rect2).position.y and (rects[1] as Rect2).end.y < (rects[2] as Rect2).position.y
	# (1.69.0, the owner's) the mouse over 이지모드 and over 하드모드: who each is for, beside the pointer, all on the screen and
	# over nothing it hides from the audit; over 로그인 or off the boxes, nothing; the boxes' names alone, no line under them.
	# 1.70.0 (the owner's): not as the mouse comes onto the box, but once it has stayed there 0.3 s (TITLE_WAIT)
	var vp: Vector2 = ui.get_viewport_rect().size; var h_at: Array = []; var h_seen: Array = []; var h_soon: Array = []
	for at in [(rects[0] as Rect2).get_center(), (rects[1] as Rect2).get_center() + Vector2(160, 30), (rects[2] as Rect2).get_center(), Vector2(60, 60)]:
		_move_now(at); h_soon.push_back(ui.title_hint.visible)   # (as it comes: nothing yet)
		await _wait(ui.TITLE_WAIT + 0.15); await _frames()
		var hr: Rect2 = ui.title_hint.get_global_rect()
		h_seen.push_back([ui.title_hint.visible, ui.title_hint_lbl.text if ui.title_hint.visible else ""])
		h_at.push_back(ui.title_hint.visible and Rect2(Vector2.ZERO, vp).encloses(hr) and not hr.has_point(at) and hr.position.distance_to(at) < 40.0)
		if h_seen.size() == 1: h_at.push_back(ui.audit())
	var h_ok: bool = h_seen == [[true, "초등학생, 유아 수준입니다"], [true, "일반적인 FPS를 해봤습니다"], [false, ""], [false, ""]] and h_at[0] and (h_at[1] as Array).is_empty() and h_at[2] \
		and ui.title_sub("easy") == "" and ui.title_sub("hard") == ""
	final_check("the 초기화면's mode boxes on a computer (1.69.0): the mouse over 이지모드 shows '초등학생, 유아 수준입니다' beside the pointer, over 하드모드 '일반적인 FPS를 해봤습니다', on the screen and in the way of nothing; over 로그인 or off the boxes nothing; no line under the modes' names",
		h_ok, [h_seen, h_at])
	# (the wait: none of it as the mouse comes onto a box; half of it, still none; once the words are up, they follow the mouse
	# over the box at once, with no new wait)
	var w_at: Vector2 = (rects[0] as Rect2).get_center() + Vector2(-60, 0); _move_now(w_at); var w0: bool = ui.title_hint.visible
	ui.set_process(false); ui.title_tick(ui.TITLE_WAIT * 0.5); var w_half: bool = ui.title_hint.visible; ui.title_tick(ui.TITLE_WAIT * 0.5 + 0.01); ui.set_process(true)
	var w_up: bool = ui.title_hint.visible and ui.title_hint_key == "easy"; var w_from: Vector2 = ui.title_hint.position
	_move_now(w_at + Vector2(40, 6)); var w_follow: bool = ui.title_hint.visible and ui.title_hint.position == w_from + Vector2(40, 6)
	final_check("1.70.0 (the owner's): the mouse's words wait 0.3 s: none as it comes onto 이지모드 (from off the boxes), none after half of it, up at its end; then they follow the mouse over the box at once",
		h_soon == [false, false, false, false] and not w0 and not w_half and w_up and w_follow, [h_soon, w0, w_half, w_up, w_from, ui.title_hint.position])
	# (1.70.0, the owner's) the keyboard: a mode's box chosen with it has who it is for beside the box, at once, on the screen and
	# over no box (on its right, level with it); 로그인 has none; the focus the screen gave its first box as it opened had none
	_move_now(Vector2(60, 60)); await _frames()
	var k_first: bool = ui.get_viewport().gui_get_focus_owner() == ui.title_btns.easy and not ui.title_hint.visible
	var k_seen: Array = []; var k_beside: Array = []
	for key in [KEY_DOWN, KEY_UP, KEY_DOWN, KEY_DOWN]:
		await _key(key)
		var fo = ui.get_viewport().gui_get_focus_owner(); var at := -1
		for i in 3:
			if fo == ui.title_btns[["easy", "hard", "login"][i]]: at = i
		k_seen.push_back([at, ui.title_hint.visible, ui.title_hint_lbl.text if ui.title_hint.visible else ""])
		if ui.title_hint.visible:
			var kr: Rect2 = ui.title_hint.get_global_rect(); var br: Rect2 = rects[at]
			k_beside.push_back(Rect2(Vector2.ZERO, vp).encloses(kr) and kr.position.x >= br.end.x and absf(kr.get_center().y - br.get_center().y) <= 1.0 \
				and not rects.any(func(r): return (r as Rect2).intersects(kr)) and ui.audit().is_empty())
	final_check("1.70.0 (the owner's): with the keyboard, 하드모드 chosen (↓) has '일반적인 FPS를 해봤습니다' beside it at once, 이지모드 (↑) '초등학생, 유아 수준입니다', on the screen right of the box and over none; 로그인 none; the first box's focus as the screen opened none",
		k_first and k_seen == [[1, true, "일반적인 FPS를 해봤습니다"], [0, true, "초등학생, 유아 수준입니다"], [1, true, "일반적인 FPS를 해봤습니다"], [2, false, ""]] and k_beside == [true, true, true],
		[k_first, k_seen, k_beside])
	await _key(KEY_UP); var k_again: bool = ui.title_hint.visible and ui.title_hint_by == "key" and ui.title_hint_key == "hard"   # (하드모드 again: its words beside it)
	_move_now((rects[0] as Rect2).get_center()); var k_mouse: bool = k_again and not ui.title_hint.visible and ui.title_wait_key == "easy"   # (the mouse onto a box: the keyboard's words give way to its wait)
	await _key(KEY_UP)   # (the focus back on 이지모드)
	await _move((rects[0] as Rect2).get_center()); await _wait(ui.TITLE_WAIT + 0.15)   # (the words up as the other box is clicked: they go with the 초기화면)
	await _click(ui.title_btns.hard); await _frames(3)
	var hard: bool = ui.cur == "menu" and Store.mode() == "hard" and not main.guns.auto_fire and not main.guns.corpse_shot and not main.guns.calm
	var m_issues: Array = ui.audit(); var chip: String = ui.mode_chip.text
	await _esc(); await _frames(); var esc_back: bool = ui.cur == "title" and main.state == "menu"
	var h_gone: bool = not ui.title_hint.visible and ui.title_hint_key == ""
	await _click(ui.title_btns.easy); await _frames(3)
	var easy: bool = ui.cur == "menu" and Store.mode() == "easy" and main.guns.auto_fire and main.guns.corpse_shot and not main.guns.auto_jab and main.look_mode != "touch" and main.guns.calm
	await _click(ui.mode_chip); await _frames(3); var chip_back: bool = ui.cur == "title"
	final_check("the 초기화면 on a computer (1.68.0): the game opens on it, its three boxes down the middle, nothing off the screen or on another; 하드모드 goes into the 메인메뉴 with no auto-fire, Esc comes back; 이지모드 goes in with auto-fire and the zombie corpse shot on (the mouse's aim, no jab at a crate) and, 1.70.0, the view calm as you shoot (none in 하드모드); the 메인메뉴's chip names the mode and comes back",
		t_open and t_issues.is_empty() and down_mid and hard and m_issues.is_empty() and chip.begins_with("하드모드") and esc_back and easy and chip_back,
		[t_open, t_issues, rects, hard, m_issues, chip, esc_back, easy, chip_back])
	final_check("the words beside the mouse go with the 초기화면: up as a box was clicked, none are left there when Esc brings it back (1.69.0), nor any for the box Esc's return gives the focus (1.70.0); the mouse onto a box takes them from the keyboard", h_gone and k_mouse, [h_gone, k_mouse])
	Store.save = keep_s; main.apply_settings(); main.to_menu(); await _frames()

## the menu's 출동 (1.76.1, the review's E-1): the briefing it opens is the game's briefing, as the one from the results' 다시 하기
## is: stage 1's song made ready, Android's back to the 메인메뉴 (it went to the 초기화면, no music). And 4-3's question (the
## review's E-3): left as 응애 begs by the error card's 메인 메뉴로, it goes with the fight (it stayed over the menu, its answers dead)
func _brief_check() -> void:
	var ui = main.ui; main.to_menu(); await _frames()
	ui._stage_press(1); ui.d_go.pressed.emit(); await _frames(2)
	var b_menu: Array = [main.state, ui.cur, main.back_action(main.state, ui.cur, not ui.back_stack.is_empty()), main.music_ctx(0.0)]
	ui.do_menu.call(); await _frames(2); var b_back: Array = [main.state, ui.cur]
	main.command("start 1"); await _frames(3)
	if main.state == "cutscene": main.command("skip"); await _frames(3)
	main._ask(null); await _frames(2); var a_up: Array = [main.state, ui.ask_root.visible]
	print("(a script error on purpose follows: the error card over 4-3's question)")
	watch.expect(true); main.command("qa error"); await _frames(3); watch.expect(false)
	var a_card: String = ui.cur; ui.do_error.call("menu"); await _frames(3)
	var a_left: Array = [main.state, ui.cur, ui.ask_root.visible]
	main.command("start 1"); await _frames(3)
	if main.state == "cutscene": main.command("skip"); await _frames(3)
	var a_next: bool = ui.ask_root.visible
	check("the menu's 출동 opens the game's briefing (stage 1's song made ready, back goes to the 메인메뉴), and 4-3's question left by the error card's 메인 메뉴로 goes with the fight, over neither the menu nor the next stage (1.76.1, the review's E-1 and E-3)",
		b_menu == ["brief", "brief", "menu", {"warm": "yard"}] and b_back == ["menu", "menu"] and a_up == ["ask", true] and a_card == "error" and a_left == ["menu", "menu", false] and not a_next,
		[b_menu, b_back, a_up, a_card, a_left, a_next])
	main.to_menu(); await _frames()

## what went on drawing unseen (1.76.1, the review's F-1 and F-2): the finishing pass's bloom where the quality ladder had turned
## it off, back on with any setting, a pause or a sortie; a boss chest's card, its gun turning in a view of its own, on under
## the result sheet and the menu
func _left_on_check() -> void:
	main.to_menu(); await _frames()
	var gr: Grade = main.grade; var lp0: bool = gr.level_post
	gr.level_post = false; gr.visible = false; main.apply_settings(); var f1_low: bool = gr.visible
	gr.level_post = true; main.apply_settings(); var f1_up: bool = gr.visible
	gr.level_post = lp0; main.apply_settings()
	check("a setting, a pause or a sortie leaves the finishing pass (its bloom) off where the quality ladder turned it off, and on where it is on (till 1.76.1 any of them turned its bloom's ten views back on, the review's F-1)",
		not f1_low and f1_up == (gr.allowed and main.world.toy == null) and f1_up, [f1_low, f1_up, gr.allowed])
	var rw: Reward = main.reward; var f2 := []
	for f2_way: String in ["menu", "result"]:
		main.command("start 1"); await _frames(3)
		if main.state == "cutscene": main.command("skip"); await _frames(3)
		rw.start("smg", main.hud.size); await _frames(2); var f2_up: bool = rw.on()
		if f2_way == "menu": main.to_menu()
		else: main._show_result("fail")
		await _frames(3)
		f2.push_back([f2_way, f2_up, rw.on(), rw.vp == null or rw.vp.render_target_update_mode == SubViewport.UPDATE_DISABLED])
	check("a boss chest's card (its gun turning in its own view) goes with the fight: given up to the menu, or with the result sheet up, the card off and its view no longer drawn (till 1.76.1 it went on under them till the next sortie, the review's F-2)",
		f2 == [["menu", true, false, true], ["result", true, false, true]], f2)
	# stage 5's rush with the battery in your arms, given up: the battery goes with it (the bug notes' 27)
	var cv_mode: String = str(Store.settings.get("toyMode", "sweep")); main.command("toymode rush"); main.command("start 9"); await _frames(3)
	if main.state == "cutscene": main.command("skip"); await _frames(3)
	main.command("tmc carry"); await _frames(10)
	var cv: Node3D = main.carry_view; var cv_held: bool = cv != null and cv.visible and main.game.tm != null and main.game.tm.key == "rush"
	main.to_menu(); await _frames(4)
	check("stage 5's rush given up with the battery in your arms: it goes with the stage, not left big and black before the menu's view till the next sortie (the bug notes' 27, 1.76.1)",
		cv_held and cv != null and not cv.is_visible_in_tree() and main.state == "menu", [cv_held, cv.visible if cv != null else null, main.state])
	Store.settings.toyMode = cv_mode
	main.to_menu(); await _frames()

## 1.85.1 (B-74, the owner's word again: "스테이지가 클리어된 계정으로 로그인을 하고, 로그아웃을 했을때 스테이지가 깬 상태로
## 남아있는 버그를 수정해"): a device signed out by an earlier version may still hold an account's progress as its own, and the
## 메인메뉴 asks once whether to start over (Cloud.clean_up). In a real window: the dialog whole on the screen (nothing off it,
## squeezed or on another), 그대로 두기 the first key's answer (Enter keeps the progress), not asked again this run; 처음부터
## clicked starts a new player's. The save left as found
func _old_out_check() -> void:
	var ui = main.ui; var C = Cloud; var keep_s: Dictionary = Store.save.duplicate(true)
	main.to_title(); await _glided()
	Store.set_mode("easy"); Store.save.money = 500; Store.save.cleared = [1, 2]; Store.persist()   # (this device's own, in the mode the box below goes into)
	C.left_behind = true; ui.old_out_asked = false
	await _click(ui.title_btns.easy); await _wait(0.4)
	var q: Array = [ui.cur, ui.dlg_kind, ui.dlg_title.text, ui.dlg_ok.text, ui.dlg_cancel.text]
	var q_first: bool = get_viewport().gui_get_focus_owner() == ui.dlg_cancel; var q_issues: Array = ui.audit()
	await _key(KEY_ENTER); await _wait(0.3); var kept: Array = [ui.cur, int(Store.save.money), (Store.save.cleared as Array).duplicate(), C.left_behind]
	await _esc(); await _glided(); await _click(ui.title_btns.easy); await _wait(0.4); var once: bool = ui.cur == "menu"
	C.left_behind = true; ui.old_out_asked = false; await _esc(); await _glided(); await _click(ui.title_btns.easy); await _wait(0.4)
	await _click(ui.dlg_ok); await _wait(0.3); var over: Array = [ui.cur, int(Store.save.money), (Store.save.cleared as Array).size(), C.left_behind]
	check("1.85.1 (B-74): a device signed out by an earlier version is asked once on the 메인메뉴 whether to start over: in a real window the dialog is whole on the screen, 그대로 두기 the first key's answer (Enter keeps the progress, not asked again this run), 처음부터 clicked starts a new player's",
		q == ["dlg", "old_out", "처음부터 시작할까요?", "처음부터", "그대로 두기"] and q_first and q_issues.is_empty() and kept == ["menu", 500, [1, 2], false] and once and over == ["menu", 0, 0, false],
		[q, q_first, q_issues, kept, once, over])
	C.left_behind = false; Store.save = keep_s; Store.fix_save(); Store.persist(); main.to_menu(); await _frames()

## the 초기화면's look in a real window (1.75.0, the owner's pick of its mockup: "어 이 시안대로 만들어"): the camera before the
## gantry crane, its trolley's underside just where the ropes to the name's container go up to; the boxes' steel and the name's
## container drawn by the graphics card in their colours (the shaders compiled and ran); the container swaying, held still with
## 움직임 줄이기; between the 초기화면 and the 메인메뉴 a glide, not a jump (at once with 움직임 줄이기); the lamps' hum there alone
## (and not with 번쩍임 줄이기); from a stage played since, the yard of stage 1 built again behind it
func _title_look_check() -> void:
	var ui = main.ui; main.to_title(); await _glided()
	var T: Vector3 = main.world.title_hook(); var vp: Vector2 = ui.get_viewport_rect().size; var on: Vector2 = main.cam.unproject_position(T)
	var hooked: bool = is_finite(T.x) and absf(on.y - ui.title_hook_y()) <= 2.0 and absf(on.x - vp.x / 2.0) <= 1.0 and ui.title_hook.distance_to(on) <= 0.5 and ui.title_settle == 1.0 and ui.title_rig.visible
	var img := get_viewport().get_texture().get_image(); var px := float(img.get_width()) / vp.x
	var avg := func(r: Rect2) -> Color:
		var c := Color(0, 0, 0, 0); var n := 0
		for y in 6:
			for x in 6:
				var p := (r.position + r.size * Vector2((x + 0.5) / 6.0, (y + 0.5) / 6.0)) * px; c += img.get_pixel(int(p.x), int(p.y)); n += 1
		return c / float(n)
	var side := func(c: Control) -> Rect2:   # (a box's left end, between its corner post and its placard: steel alone)
		var r: Rect2 = c.get_global_rect(); return Rect2(r.position.x + 12.0, r.position.y + 12.0, r.size.x * 0.14, r.size.y - 24.0)
	var c_easy: Color = avg.call(side.call(ui.title_btns.easy)); var c_hard: Color = avg.call(side.call(ui.title_btns.hard)); var c_name: Color = avg.call(side.call(ui.title_rig))
	var colours: bool = c_easy.g > c_easy.r + 0.05 and c_easy.g > c_easy.b + 0.05 and c_hard.r > c_hard.g + 0.1 and c_hard.r > c_hard.b + 0.1 and c_name.b > c_name.r + 0.03
	var sway: Array = []
	for i in 10:
		await _wait(0.15); sway.push_back(rad_to_deg(ui.title_rig.rotation))
	var buzz_t: bool = main.world.title_buzz
	Store.settings.flashLess = true; main.apply_settings(); await _frames(2); var buzz_flash: bool = main.world.title_buzz; Store.settings.flashLess = false; main.apply_settings()
	check("1.75.0 (the owner's pick of the mockup): the 초기화면's camera before the gantry crane, its trolley's underside where the ropes to the name's container go up to (within 2 points); the boxes' steel and the container drawn in their colours (이지모드 green, 하드모드 red, the name blue); the container swaying on its ropes; the lamps humming (not with 번쩍임 줄이기)",
		hooked and colours and sway.max() - sway.min() > 0.05 and buzz_t and not buzz_flash, [T, on, ui.title_hook_y(), ui.title_hook, ui.title_settle, c_easy, c_hard, c_name, sway, buzz_t, buzz_flash])
	# (the glide: to the 메인메뉴's circle round the yard and back, each at its end, and no jump on the way: no step of the camera's
	# in a frame over a fourteenth of the way (a frame's time is held to 0.05 s: 1.2 s takes 24 frames at the least)
	# with 움직임 줄이기 there at once, and the container held at -0.7)
	var steps := func() -> Array:
		var most := 0.0; var from: Vector3 = main.cam.position; var was := from; var t := 0.0
		while main.cam_k < 1.0 and t < 20.0:
			await _frames(1); t += get_process_delta_time(); most = maxf(most, main.cam.position.distance_to(was)); was = main.cam.position
		return [most, main.cam.position, from.distance_to(main.cam.position)]
	main.to_menu(); await _frames(1); var g_out: Array = await steps.call()
	var circled: bool = absf(Vector2((g_out[1] as Vector3).x, (g_out[1] as Vector3).z).length() - 42.0) < 0.5 and ui.title_settle == 0.0 and not main.world.title_buzz
	main.to_title(); await _frames(1); var g_in: Array = await steps.call(); await _frames(2)
	var at_crane: bool = main.cam.position.distance_to(Vector3(T.x, 8.0, T.z + 17.5)) < 0.01
	Store.settings.motionLess = true; main.apply_settings(); main.to_menu(); await _frames(2); var calm_jump: bool = main.cam_k == 1.0
	main.to_title(); await _frames(3); var calm_held: bool = main.cam_k == 1.0 and is_equal_approx(rad_to_deg(ui.title_rig.rotation), -0.7)
	Store.settings.motionLess = false; main.apply_settings()
	check("1.75.0: from the 초기화면 to the 메인메뉴's circle round the yard and back, the camera glides (no jump: no step in a frame over a fourteenth of the way) and ends where each wants it; with 움직임 줄이기 it is there at once and the container still",
		g_out[0] < float(g_out[2]) / 14.0 and g_out[2] > 5.0 and circled and g_in[0] < float(g_in[2]) / 14.0 and g_in[2] > 5.0 and at_crane and calm_jump and calm_held, [g_out, circled, g_in, at_crane, calm_jump, calm_held])
	# (a stage played since: its world is behind the 메인메뉴; back on the 초기화면 the yard of stage 1 is built again, the crane there)
	main.world.build_stage(2); main.to_menu(); await _frames(3); var b_menu: int = main.world.built
	main.to_title(); await _glided(); var T2: Vector3 = main.world.title_hook()
	check("1.75.0: back on the 초기화면 from a stage played since (its world behind the 메인메뉴), the yard of stage 1 is built again and the camera stands before its crane",
		b_menu == 2 and main.world.built == 1 and is_finite(T2.x) and main.cam.position.distance_to(Vector3(T2.x, 8.0, T2.z + 17.5)) < 0.01 and ui.audit().is_empty(), [b_menu, main.world.built, T2, main.cam.position, ui.audit()])

## the camera's glide between the 초기화면 and the 메인메뉴 over (main.cam_k), and a few frames more
func _glided() -> void:
	var t := 0.0
	while main.cam_k < 1.0 and t < 20.0:
		await _frames(1); t += get_process_delta_time()
	await _frames(3)

## 이지모드 on a computer (1.70.0, the owner's: the view kicking and shaking as you shoot made them sick; a phone's did not): its
## shots leave the view where you hold it, neither kicked up or aside nor shaken; the gun still kicks in your hands. 하드모드 as before
func _calm_check() -> void:
	var g = main.guns; var p = main.player; var got := {}
	g.switch_to("rifle"); await _wait(0.6)
	for calm in [true, false]:
		g.calm = calm; await _wait(0.3); p.shake = 0.0; p.recoil_pitch = 0.0
		var before := [p.pitch, p.yaw]; var kz: float = g.kick_z; g.cooldown = 0.0; var n: int = g.shots; g.fire()
		got[calm] = [g.shots - n, p.recoil_pitch, p.pitch - before[0], p.yaw - before[1], p.shake, g.kick_z - kz]
	main.apply_settings()   # (the mode's own again)
	var c: Array = got[true]; var h: Array = got[false]
	check("1.70.0 (the owner's): in 이지모드 on a computer (Guns.calm) a shot leaves the view as it is held (no kick up or aside, no shake), the gun still kicking in the hands; in 하드모드 the view kicks up and shakes as before",
		c[0] == 1 and c[1] == 0.0 and c[2] == 0.0 and c[3] == 0.0 and c[4] == 0.0 and c[5] > 0.0 and h[0] == 1 and h[1] > 0.0 and h[2] > 0.0 and h[4] > 0.0 and h[5] > 0.0, got)

func _bar_check() -> void:
	main.command("start 1"); await _wait(0.6); main.player.invuln = 1e9; main.hold = true; main.hud.visible = false; HpBar.clear()
	for sn: Node3D in main.world._air: sn.visible = false   # (1.82.0: stage 1's snow, a flake between you and the bar is not the bar's colour; 1.83.0: or 1-1's and 1-2's mist)
	var en = main.enemies; var p: Vector3 = main.player.pos; var e = null
	for q in en.list:
		if q.alive and not q.boss and e == null: e = q
		elif q.alive: q.pos += Vector3(400, 0, 400); q.g.position = q.pos; q.bar.visible = false
	var cam: Camera3D = main.cam; var out := {}; var ok := true
	for d: Array in [["north", 0.0], ["east", -PI / 2], ["south", PI], ["west", PI / 2]]:
		var yaw: float = d[1]; var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
		e.pos = p + fwd * 7.0; e.pos.y = Phys.ground_at(e.pos.x, 2.0, e.pos.z, 0.4); e.g.position = e.pos; e.g.visible = true
		e.hp = e.max_hp * 0.6; e.bar.visible = true; e.bar.position = e.pos + Vector3(0, e.H + 0.4 * e.scale, 0); e.bar.reset(0.6)
		main.player.yaw = yaw; main.player.pitch = 0.0; main.player.update(0.0, cam, 0.0)
		await _frames(4)
		var img := get_viewport().get_texture().get_image(); var sc := Vector2(img.get_size()) / cam.get_viewport().get_visible_rect().size
		var t: Transform3D = e.bar.pivot.global_transform; var row := []
		var lit := 0; var dark := 0
		for q: float in [0.06, 0.15, 0.25, 0.34, 0.42, 0.5, 0.54, 0.67, 0.75, 0.84, 0.93]:   # (along the inside, the quarters too: nothing marks them)
			var at := cam.unproject_position(t * Vector3(-HpBar.W * 0.5 + HpBar.BX + q * (HpBar.W - 2.0 * HpBar.BX), HpBar.H * 0.5, 0)) * sc
			var c := img.get_pixelv(Vector2i(at.round()))
			var red := c.r > 0.5 and c.r > c.g + 0.2 and c.r > c.b + 0.15; var black := c.r + c.g + c.b < 0.45
			row.push_back("R" if red else ("." if black else "?"))
			if q < 0.6: lit += int(red)
			else: dark += int(black)
		out[d[0]] = "".join(row); ok = ok and lit == 7 and dark == 4
	main.hold = false; main.hud.visible = true
	for sn: Node3D in main.world._air: sn.visible = true
	final_check("the health bars as drawn: an enemy at 60 %, looked at from the north, east, south and west, its bar coloured from the left end to 60 % with no marks at the quarters, and dark beyond, every way", ok, out)

## the machine gun's heat bar, as drawn (1.34.0): warm in your hands, low in the middle of the screen; its bright part yellow going
## orange at 25°C, an orange-red at 85°C (the rest of it dark), a bright red when it jams at 100 (since 1.45.0; the shares 0.25, 0.85, 1 of it)
func _heat_check() -> void:
	main.command("start 1"); await _wait(0.6); main.player.invuln = 1e9
	main.guns.switch_to("lmg"); await _wait(0.8)
	var s: Dictionary = main.guns.wstate.lmg; var out := {}; var ok: bool = main.guns.cur == "lmg"
	for d: Array in [["25", 0.25, false], ["85", 0.85, false], ["jam", 1.0, true]]:
		s.heat = d[1]; s.cool_t = 99.0; s.hot = d[2]; s.hot_t = 0.0
		await _wait(0.3)
		var img := get_viewport().get_texture().get_image(); var vs: Vector2 = main.hud.size; var sc := Vector2(img.get_size()) / vs
		var r: Rect2 = main.hudd.heat_where(vs, main.look_mode == "touch")
		var c := img.get_pixelv(Vector2i(((r.position + Vector2(r.size.x * 0.12, r.size.y * 0.5)) * sc).round()))
		var e := img.get_pixelv(Vector2i(((r.position + Vector2(r.size.x * 0.97, r.size.y * 0.5)) * sc).round()))
		var good := false
		if d[0] == "25": good = c.r > 0.9 and c.g > 0.6 and c.b < 0.3 and e.r + e.g + e.b < c.r + c.g + c.b - 0.3
		elif d[0] == "85": good = c.r > 0.9 and c.g > 0.2 and c.g < 0.45 and c.b < 0.2 and e.r + e.g + e.b < c.r + c.g + c.b - 0.3
		else: good = c.r > 0.5 and c.r > c.g + 0.3 and c.r > c.b + 0.3
		out[d[0]] = [c.to_html(false), e.to_html(false)]; ok = ok and good and r.position.y > vs.y * 0.8 and absf(r.get_center().x - vs.x / 2.0) < 1.0
	s.heat = 0.0; s.hot = false; s.cool_t = 0.0
	final_check("the machine gun's heat bar as drawn: low in the middle of the screen, its bright part yellow going orange at 25°C, orange-red at 85°C with the rest of it dark, a bright red when it jams at 100", ok, out)

## 응애's laser pointer rifle's light (1.54.0): held down, its burst lights your hands and round you green, and each shot's light
## dies away green too (it went the warm orange of a gun's flash as it faded, between the shots and after the burst)
func _laser_light_check() -> void:
	Store.save.owned = ["laser"]; Store.save.loadout = ["laser", "pistol", null, null, null, null, null]
	main.command("start 1"); await _wait(0.6); main.player.invuln = 1e9
	main.guns.switch_to("laser"); await _wait(0.8)
	var fl: OmniLight3D = main.flash_light; var lit := 0; var warm := 0; var seen := []; var m0: int = int(main.guns.st().mag)
	main.guns.trigger = true
	for i in 90:   # (held for 30 frames, then its light dying away)
		if i == 30: main.guns.trigger = false
		await _frames(1)
		if fl.light_energy > 0.05:
			lit += 1
			if not (fl.light_color.g > fl.light_color.r + 0.3): warm += 1; seen.push_back(fl.light_color.to_html(false))
	main.guns.trigger = false
	var shots: int = m0 - int(main.guns.st().mag)
	check("응애's laser rifle: held down, its burst (%d shots) lights what is round you green, and each shot's light dies away green too, never a gun flash's warm orange" % shots,
		main.guns.cur == "laser" and shots >= 3 and lit >= 3 and warm == 0, [main.guns.cur, shots, lit, warm, seen.slice(0, 4)])

## stage 5 not dazzling (1.34.1, the owner's): from where you start, over the lower bunk and on the upper bunk, hardly anything on
## the screen comes out near white (it was a sixth, a third and two thirds: the sun on every pale thing), and the room is still a
## bright one
func _toy_glare_check() -> void:
	Store.settings.toyMode = "sweep"; main.command("start 9"); await _wait(2.0); main.player.invuln = 1e9; main.command("hudoff")
	var out := {}; var ok := true
	for v: Array in [["start", "0 1.7 56 0 0"], ["lower bunk", "-6 10 40 -0.75 -0.15"], ["upper bunk", "36 31 2 1.9 -0.25"]]:
		main.command("cam " + str(v[1])); await _frames(20)
		var img := get_viewport().get_texture().get_image(); var n := 0; var white := 0; var sum := 0.0
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				var c := img.get_pixel(x, y); var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b; n += 1; sum += l
				if l > 0.92: white += 1
		var wf := float(white) / n; var mean := sum / n
		out[v[0]] = [snappedf(wf * 100.0, 0.1), snappedf(mean, 0.001)]; ok = ok and wf < 0.03 and mean > 0.45 and mean < 0.9
	main.hud.visible = true; main.view.visible = true   # (what hudoff hid)
	check("stage 5 is no longer dazzling: from the start, over the lower bunk and on the upper bunk under 3% of the screen near white, and still a bright room (% near white, mean brightness)", ok, out)

## stage 5's other rooms, all of them or the one named (--room=, 1.97.0)
const ROOMS := ["kitchen", "bath", "living"]
func _rooms_glare(room: String) -> void:
	if room == "" or room == "kitchen": await _kitchen_glare_check()
	if room == "" or room == "bath": await _bath_glare_check()
	if room == "" or room == "living": await _living_glare_check(); await _living_tv_check()

## 5-1's kitchen (1.87.0) by the room's rule above: the owner's "stage 5 is not dazzling" (1.34.1) holds in its kitchen too.
## Its white paint, marble, tiles and the fridge's mint in the sun came out near white over a third to a half of the screen
## (the web's renderer, 52% on the fridge's top; the computer's, 38%) before it had a sun of its own (World: 0.15, and 5.4 times
## that on Forward+) and its paint a limit (KitchenArt.WHITE_CAP). Looked at from where you come down, on the island's top,
## the stove's counter, the fridge's top, the table, the sink's counter and the floor, its toys hidden (the kitchen's light and
## paint are what is judged; a sniper on the fridge's top would stand in the picture). By the renderer it is run with: the
## compatibility renderer (the web's) in the full run and --only=toy, Forward+ (the computer's) in --only=fplus. Run last, so
## no check before it sees anything else. The hidden toys' warnings are put out too (1.106.0): gold rings round where you come down, a
## disc of light as one strikes, 1.7 to 4.4% of the screen by the moment the fight was stopped at, where the kitchen itself has under 1%
func _kitchen_glare_check() -> void:
	Store.settings.toyMode = "sweep"; main.command("start 17"); await _frames(3)
	if main.state == "cutscene": main.command("skip"); await _frames(3)
	await _wait(2.0); main.player.invuln = 1e9; main.command("hudoff"); main.enemies.visible = false
	var out := {}; var ok := true
	for v: Array in [["start", "0 1.7 58 0 0"], ["island top", "0 16.7 6 0 -0.15"], ["stove counter", "-20 16.7 -48 -1.2 -0.15"], ["fridge top", "-54 24.7 -22 -0.7 -0.3"],
			["table", "0 11.2 47 0 -0.1"], ["sink counter", "40 16.7 -30 1.0 -0.2"], ["floor", "30 1.7 30 0.6 0.05"]]:
		main.command("cam " + str(v[1])); LivingFx.cur._tel_clear(); await _frames(20)
		var img := get_viewport().get_texture().get_image(); var n := 0; var white := 0; var sum := 0.0
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				var c := img.get_pixel(x, y); var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b; n += 1; sum += l
				if l > 0.92: white += 1
		var wf := float(white) / n; var mean := sum / n
		out[v[0]] = [snappedf(wf * 100.0, 0.1), snappedf(mean, 0.001)]; ok = ok and wf < 0.03 and mean > 0.45 and mean < 0.9
	main.enemies.visible = true; main.hud.visible = true; main.view.visible = true   # (what hudoff hid)
	var how := "Forward+ (the computer's)" if RenderingServer.get_current_rendering_method() == "forward_plus" else "the compatibility renderer (the web's)"
	check("5-1's kitchen is not dazzling either, drawn by %s: from where you come down, on the island, the stove's counter, the fridge's top, the table, the sink's counter and the floor under 3%% of the screen near white, and still a bright kitchen (%% near white, mean brightness)" % how, ok, out)
	main.to_menu(); await _frames(2)

## 5-2's bathroom (1.89.0; 5-3's till 1.92.0) by the same rule: its white porcelain, marble and tiles under the window's light (BathArt.WHITE_CAP
## and "marble" among the capped, as the kitchen's paint), from where you come down, on the vanity before the mirror, on the
## glass shelf, on the bath's rim over its water, on the shower bench, on the ledge and on the floor, its toys hidden (its light
## and paint are what is judged). It is judged against MEAN_BATH (its views were 0.58 to 0.71 on either renderer when it was
## made, near white on 0.6% at most: as bright as the kitchen). By the renderer it is run with, as the kitchen's; run after it
const MEAN_BATH := 0.4
func _bath_glare_check() -> void:
	Store.settings.toyMode = "sweep"; main.command("start 19"); await _frames(3)
	if main.state == "cutscene": main.command("skip"); await _frames(3)
	await _wait(2.0); main.player.invuln = 1e9; main.command("hudoff"); main.enemies.visible = false
	var out := {}; var ok := true
	for v: Array in [["start", "0 1.7 58 0 0"], ["vanity", "0 16.7 -40 0 -0.15"], ["shelf", "-4 24.7 -58 3.1416 -0.3"], ["bath rim", "29.5 10.7 -4 -1.5 -0.15"],
			["bench", "-56 16.7 16 -1.3 -0.18"], ["ledge", "52 16.7 -50 2.6 -0.25"], ["floor", "30 1.7 30 0.6 0.05"]]:
		main.command("cam " + str(v[1])); await _frames(20)
		var img := get_viewport().get_texture().get_image(); var n := 0; var white := 0; var sum := 0.0
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				var c := img.get_pixel(x, y); var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b; n += 1; sum += l
				if l > 0.92: white += 1
		var wf := float(white) / n; var mean := sum / n
		out[v[0]] = [snappedf(wf * 100.0, 0.1), snappedf(mean, 0.001)]; ok = ok and wf < 0.03 and mean > MEAN_BATH and mean < 0.9
	main.enemies.visible = true; main.hud.visible = true; main.view.visible = true   # (what hudoff hid)
	var how := "Forward+ (the computer's)" if RenderingServer.get_current_rendering_method() == "forward_plus" else "the compatibility renderer (the web's)"
	check("5-2's bathroom is not dazzling either, drawn by %s: from where you come down, on the vanity, the glass shelf, the bath's rim, the shower bench, the ledge and the floor under 3%% of the screen near white, and still a bright bathroom (%% near white, mean brightness)" % how, ok, out)
	main.to_menu(); await _frames(2)

## 5-3's living room (1.90.0; 5-4's till 1.92.0) by the same rule, from the seven places of the guide (download/stage5-4-living-room-guide.md 4.9:
## its LIVING_VIEWS), its toys hidden: a room at dusk, its sun low through the west windows and its walnut, velvet and green
## panelling dark, so judged against MEAN_LIVING, lower than the bathroom's (the guide's own floor). Its "start" is the view
## coming down on the parachute (30 up over where you land, looking over the sofa): the guide's 1.7 up there is the sofa's back
## filling the screen, a red wall in its own shade (0.15), which no light of an evening room makes 0.3. By the renderer it is
## run with, as the bathroom's; run after the bathroom's
const MEAN_LIVING := 0.30
const LIVING_VIEWS := [["start", "0 30 58 0 -0.45"], ["window", "-30 8.7 -6 1.5708 -0.05"], ["fireplace", "20 2.5 0 -1.5708 0"], ["tv", "0 9.7 -30 0 -0.1"],
	["mantel", "58 20.9 10 3.1416 -0.2"], ["shelf", "66 24.1 -40 1.5708 -0.25"], ["under", "0 1.7 -66 3.1416 0"]]
func _living_glare_check() -> void:
	Store.settings.toyMode = "sweep"; main.command("start 20"); await _frames(3)
	if main.state == "cutscene": main.command("skip"); await _frames(3)
	await _wait(2.0); main.player.invuln = 1e9; main.command("hudoff"); main.enemies.visible = false
	var out := {}; var ok := true
	for v: Array in LIVING_VIEWS:
		main.command("cam " + str(v[1])); LivingFx.cur._tel_clear(); await _frames(20)
		var img := get_viewport().get_texture().get_image(); var n := 0; var white := 0; var sum := 0.0
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				var c := img.get_pixel(x, y); var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b; n += 1; sum += l
				if l > 0.92: white += 1
		var wf := float(white) / n; var mean := sum / n
		out[v[0]] = [snappedf(wf * 100.0, 0.1), snappedf(mean, 0.001)]; ok = ok and wf < 0.03 and mean > MEAN_LIVING and mean < 0.9
	main.enemies.visible = true; main.hud.visible = true; main.view.visible = true   # (what hudoff hid)
	var how := "Forward+ (the computer's)" if RenderingServer.get_current_rendering_method() == "forward_plus" else "the compatibility renderer (the web's)"
	check("5-3's living room is not dazzling either, drawn by %s: coming down over the sofa, by the west windows into the low sun, before the fireplace, before the television, on the mantel, on the bookshelf and under the media console under 3%% of the screen near white, and still light enough to play in at dusk (%% near white, mean brightness)" % how, ok, out)
	main.to_menu(); await _frames(2)

## 5-3's television (1.90.0, 5-4's till 1.92.0; the owner's guide 4.6, L-15): the light it throws is its cartoon's mean colour, worked out from how
## much of it its sea, its sky and its boat are (LivingFx.tv_mean), not drawn again on the CPU. Its shader drawn by itself, the
## picture filling a view of its own at the screen's 18.4 x 10, at 0, 12 and 24 bars of the waltz (the dusk the stage has
## then): its pixels taken back to the shader's own values (those tv_mean adds up; a grey of 0.5 drawn first tells how this
## renderer keeps them: the compatibility renderer's view as they are, Forward+'s as sRGB), averaged, and scaled as tv_mean is
## (its brightest channel 1: the light's colour, its energy apart) come within 0.05 of it on each of red, green and blue
func _living_tv_check() -> void:
	var S: Array = LivingArt.TV_SCREEN; var tw := float(S[1]) - float(S[0]); var th := float(S[3]) - float(S[2])
	var sv := SubViewport.new(); sv.size = Vector2i(roundi(tw * 20.0), roundi(th * 20.0)); sv.own_world_3d = true; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(sv)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.size = th; cam.position = Vector3(0.0, 0.0, 5.0); sv.add_child(cam); cam.current = true
	var sh := Shader.new(); sh.code = LivingFx.TV; var mat := ShaderMaterial.new(); mat.shader = sh
	var q := QuadMesh.new(); q.size = Vector2(tw, th); var mi := MeshInstance3D.new(); mi.mesh = q; sv.add_child(mi)
	var gsh := Shader.new(); gsh.code = "shader_type spatial;\nrender_mode unshaded, shadows_disabled, fog_disabled;\nvoid fragment() { ALBEDO = vec3(0.5); }\n"
	var gmat := ShaderMaterial.new(); gmat.shader = gsh; mi.material_override = gmat; await _frames(4)
	var g0 := sv.get_texture().get_image().get_pixel(sv.size.x / 2, sv.size.y / 2).r; var srgb := absf(g0 - 0.7354) < absf(g0 - 0.5)
	mi.material_override = mat
	var out := {"grey 0.5 comes back as": snappedf(g0, 0.001)}; var ok := absf(g0 - (0.7354 if srgb else 0.5)) < 0.02
	for bars: float in [0.0, 12.0, 24.0]:
		var dk := clampf(bars * WaltzClock.BAR / LivingFx.SUNSET, 0.0, 1.0)
		mat.set_shader_parameter("bars", bars); mat.set_shader_parameter("dusk", dk); mat.set_shader_parameter("snow_k", 0.0); await _frames(4)
		var img := sv.get_texture().get_image(); var sum := Vector3.ZERO; var n := 0
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if srgb: c = c.srgb_to_linear()
				sum += Vector3(c.r, c.g, c.b); n += 1
		var mean := sum / float(maxi(n, 1)); var mx := maxf(mean.x, maxf(mean.y, mean.z)); var pic := mean / maxf(mx, 1e-6)
		var want := LivingFx.tv_mean(bars, dk); var off := maxf(absf(pic.x - want.r), maxf(absf(pic.y - want.g), absf(pic.z - want.b)))
		out[int(bars)] = ["picture", pic.snappedf(0.001), "tv_mean", Vector3(want.r, want.g, want.b).snappedf(0.001), "off", snappedf(off, 0.001), "bright", snappedf(mx, 0.001)]
		ok = ok and off <= 0.05 and mx > 0.05
	sv.queue_free()
	check("5-3's television (L-15): the colour of the light it throws (LivingFx.tv_mean, from its sea's, sky's and boat's shares) is its cartoon's: the shader drawn by itself at 0, 12 and 24 bars of the waltz, its mean in the shader's own values within 0.05 on each channel (both scaled to their brightest)", ok, out)

## stage 5's toys gone from its room without a kill told, so nothing but what is looked at moves or stands in the picture
func _no_toys() -> void:
	for e in main.enemies.list.duplicate(): main.enemies.vanish(e)

## stage 5's rubber-band gatling (1.55.0) in the whole game: its band sets off from where the top barrel's tip is drawn; held
## down at the floor its bands come to lie there, and they are seen (a band's strip is a few millimetres: Bands draws it no
## thinner than a pixel or so); its reload brings it up before you, its muzzle up, your right hand at the barrels, and leaves
## it full and at your hip again
func _gatling_check() -> void:
	var gfx := str(Store.settings.gfx); main.command("gfx good")   # (one quality held, as _tame_check's: left to itself the picture is drawn at half to three quarters of its size on a machine without a graphics card, 1.105.0, and there a band is now and then too thin to be told from the rug, 1.107.0)
	Store.settings.toyMode = "sweep"; main.command("start 9"); await _frames(3)
	if main.state == "cutscene": main.command("skip"); await _frames(3)
	# (the game held still between its steps here, and stepped by hand, and the room's toys taken away: a remote-controlled car
	# is on you in three seconds, shoves you, and may stand before a band, 1.107.0; until then this said they take ten; set down on the rug at once rather than under the parachute)
	Engine.time_scale = 0.0; main.player.invuln = 1e9; main.command("at 0 56 0 0"); _no_toys(); main.command("sim 0.3"); main.guns.switch_to("lmg"); main.command("sim 0.8"); _no_toys(); await _frames(3)
	var g = main.guns; var cam: Camera3D = main.cam; var m: Node3D = main.toy_models.lmg; var W: Dictionary = g.w()
	var size := Vector2(get_viewport().get_texture().get_size()); var sc := size / cam.get_viewport().get_visible_rect().size
	var eye := cam.global_position; var mz: Vector3 = g.muzzle_at
	var tip_px := cam.unproject_position(m.global_transform * GatlingArt.TOP) * sc; var mz_px := cam.unproject_position(mz) * sc
	final_check("stage 5's rubber-band gatling in your hands: its band sets off %.1f m out on the line from your eye through the top barrel's tip as it is drawn (a little under your aim, about the middle of the screen)" % GatlingArt.SHOT_OUT,
		main.state == "playing" and main.player.grounded and g.cur == "lmg" and m.is_visible_in_tree() and absf(mz.distance_to(eye) - GatlingArt.SHOT_OUT) < 1e-3 and tip_px.distance_to(mz_px) < 1.5
		and tip_px.y > size.y * 0.5 and tip_px.y < size.y * 0.8 and absf(tip_px.x - size.x * 0.5) < size.x * 0.2, [main.state, main.player.grounded, g.cur, snappedf(mz.distance_to(eye), 0.001), tip_px.round(), mz_px.round()])
	# the trigger held for a second, the muzzle down at the floor a few steps off; then the room with its bands, and without
	_no_toys()
	main.player.pitch = -0.42; main.command("sim 0.3"); g.cooldown = 0.0; g.trigger = true; main.command("sim 1.0"); g.trigger = false; main.command("sim 2.0")
	main.command("hudoff"); await _frames(4)
	var a := get_viewport().get_texture().get_image(); (g.bands._rest as Node3D).visible = false; await _frames(4)
	var b := get_viewport().get_texture().get_image(); (g.bands._rest as Node3D).visible = true; await _frames(4)
	var a2 := get_viewport().get_texture().get_image()
	var in_view := 0; var seen := 0; var px := 0; var noise := 0; var sum := Vector3.ZERO; var far := Vector2(INF, 0.0)
	for q: Array in g.bands.resting:
		var o: Vector3 = (q[0] as Transform3D).origin
		if cam.is_position_behind(o): continue
		var p := cam.unproject_position(o) * sc
		if p.x < 10.0 or p.y < 10.0 or p.x > size.x - 11.0 or p.y > size.y - 11.0: continue
		in_view += 1; var n := 0; far = Vector2(minf(far.x, eye.distance_to(o)), maxf(far.y, eye.distance_to(o)))
		for y in range(int(p.y) - 8, int(p.y) + 9):
			for x in range(int(p.x) - 8, int(p.x) + 9):
				var ca := a.get_pixel(x, y); var cb := b.get_pixel(x, y); var c2 := a2.get_pixel(x, y)
				if absf(ca.r - c2.r) + absf(ca.g - c2.g) + absf(ca.b - c2.b) > 0.06: noise += 1
				elif absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.06: n += 1; sum += Vector3(ca.r, ca.g, ca.b)
		px += n
		if n >= 4: seen += 1
	var mean := sum / maxf(1.0, px); var shots: int = int(W.mag) - int(g.st().mag)
	check("held down at the floor for a second, its bands (%d) come to lie there, %.1f to %.1f m from your eye, and every one in the picture is seen: the room drawn with them differs from the room without them at each band's place (about %d pixels a band; a band's strip is drawn no thinner than %.1f pixels of 720 lines), in the bands' own colours (tan and red: warm, not dark)" % [shots, far.x, far.y, px / maxi(1, in_view), Bands.MIN_PX],
		shots >= 12 and g.bands.resting.size() == shots and g.bands.flying.is_empty() and in_view >= shots - 2 and seen == in_view and noise == 0 and px >= in_view * 8 and mean.x > 0.45 and mean.x > mean.z + 0.15 and mean.x > mean.y,
		[shots, g.bands.resting.size(), in_view, seen, px, noise, mean.snapped(Vector3.ONE * 0.01), far.snapped(Vector2.ONE * 0.1)])
	# its reload, stopped half way: three bands left, the fourth barrel's band being drawn
	main.hud.visible = true; main.view.visible = true; main.player.pitch = 0.0; main.command("sim 0.8")   # (what hudoff hid)
	var still := func() -> void: main.player.vel = Vector3.ZERO; main.player.speed_xz = 0.0   # (standing still: a toy that has walked up to you by now shoves you, and the gun bobs with your steps)
	var settle := func() -> void: still.call(); main.player.update(0.0, cam, main.time); main._pose_gun(0.0)   # (the clock held as the pictures are drawn, posed by hand: as the water gun's below, 1.65.0)
	main.command("hold 1"); settle.call(); await _frames(3)
	var rot0: Vector3 = main.view.rotation; var pos0: Vector3 = main.view.position
	g.st().mag = 3; g.start_reload(); var f := GatlingArt.R_LOAD + GatlingArt.R_EACH * 3.5; g.reload_t = float(W.reload) * (1.0 - f)
	settle.call(); await _frames(3)
	var d_rot: Vector3 = main.view.rotation - rot0; var d_pos: Vector3 = main.view.position - pos0
	var tip2 := cam.unproject_position(m.global_transform * GatlingArt.TOP) * sc; var hand2 := cam.unproject_position((m.get_node("pinch") as Node3D).global_position) * sc
	var parts := [(m.get_node("pinch") as Node3D).visible, (m.get_node("pull") as Node3D).visible, (m.get_node("rhand") as Node3D).visible, (m.get_node("rotor/bands2") as Node3D).get_meta("n"), (m.get_node("rotor/bands3") as Node3D).get_meta("n"), (m.get_node("rotor/bands5") as Node3D).get_meta("n")]
	var w1 := get_viewport().get_texture().get_image(); main.view.visible = false; await _frames(3)
	var w0 := get_viewport().get_texture().get_image(); main.view.visible = true
	var cover := 0; var tot := 0
	for y in range(0, w1.get_height(), 4):
		for x in range(0, w1.get_width(), 4):
			tot += 1; var c1 := w1.get_pixel(x, y); var c0 := w0.get_pixel(x, y)
			if absf(c1.r - c0.r) + absf(c1.g - c0.g) + absf(c1.b - c0.b) > 0.06: cover += 1
	var share := float(cover) / maxf(1.0, tot)
	main.command("sim %f" % (float(g.reload_t) + 0.4)); settle.call(); await _frames(3)
	var back: Vector3 = main.view.rotation - rot0; var back_p: Vector3 = main.view.position - pos0; main.command("hold 0"); Engine.time_scale = 1.0
	check("its reload, stopped half way: the gatling is up before you (%.0f%% of the picture), its muzzle up (the top barrel's tip in the upper half), turned and moved from its place at your hip as GatlingArt.hold says; your right hand off the knob and at the barrels in the picture, drawing a band out (the strands from the peg to your fingers); the barrels before it loaded (two loops each), the one in hand not yet (none), those to come as they were (one); let run to its end it is full (%d) and back at your hip, your hand on the knob" % [share * 100.0, int(W.mag)],
		d_rot.distance_to(GatlingArt.HOLD_ROT) < 0.03 and d_pos.distance_to(GatlingArt.HOLD_POS) < 0.01 and tip2.y < size.y * 0.5 and tip2.y > 0.0 and Rect2(Vector2.ZERO, size).has_point(hand2) and hand2.y > tip2.y
		and parts == [true, true, false, GatlingArt.LOOPS, 0, 1] and share > 0.08 and int(g.st().mag) == int(W.mag) and g.reload_t == 0.0 and back.length() < 0.03 and back_p.length() < 0.01
		and (m.get_node("rhand") as Node3D).visible and not (m.get_node("pinch") as Node3D).visible,
		[d_rot.snapped(Vector3.ONE * 0.001), d_pos.snapped(Vector3.ONE * 0.001), tip2.round(), hand2.round(), parts, snappedf(share, 0.001), g.st().mag, g.reload_t, back.snapped(Vector3.ONE * 0.001), back_p.snapped(Vector3.ONE * 0.001), (m.get_node("rhand") as Node3D).visible, (m.get_node("pinch") as Node3D).visible])
	main.command("gfx " + gfx)

## stage 5's pump water gun (1.56.0) in the whole game: its water sets off from its nozzle as drawn and stays on it as it
## squirts; shot at the floor, its jet is seen (light: clear water), and where its water landed the floor is seen wet (darker);
## its reload, stopped as the bottle pours: the gun up before you, the bottle, its stream and the tank's neck in the picture
## (your forearm not over the neck); let run to its end it is full and at your hip again
func _water_check() -> void:
	var gfx := str(Store.settings.gfx); main.command("gfx good")   # (as the gatling's above: drawn at half its size, your forearm's edge ran into the pixel looked at on the tank's neck, 1.107.0)
	Store.settings.toyMode = "sweep"; main.command("start 9"); await _frames(3)
	if main.state == "cutscene": main.command("skip"); await _frames(3)
	Engine.time_scale = 0.0; main.player.invuln = 1e9; main.command("at 0 56 0 0"); _no_toys(); main.command("sim 0.3"); main.guns.switch_to("shotgun"); main.command("sim 0.8"); _no_toys(); await _frames(3)
	var g = main.guns; var cam: Camera3D = main.cam; var m: Node3D = main.toy_models.shotgun; var W: Dictionary = g.w()
	var size := Vector2(get_viewport().get_texture().get_size()); var sc := size / cam.get_viewport().get_visible_rect().size
	var eye := cam.global_position; var mz: Vector3 = g.muzzle_at
	var nz_px := cam.unproject_position(m.global_transform * WaterArt.EXIT) * sc; var mz_px := cam.unproject_position(mz) * sc
	final_check("stage 5's pump water gun in your hands: its water sets off %.2f m out on the line from your eye through its nozzle as it is drawn (below your aim, a little right of the middle)" % WaterArt.SHOT_OUT,
		main.state == "playing" and main.player.grounded and g.cur == "shotgun" and m.is_visible_in_tree() and absf(mz.distance_to(eye) - WaterArt.SHOT_OUT) < 1e-3 and nz_px.distance_to(mz_px) < 1.5
		and mz_px.y > size.y * 0.5 and mz_px.y < size.y * 0.85 and mz_px.x > size.x * 0.45 and mz_px.x < size.x * 0.75, [main.state, main.player.grounded, g.cur, snappedf(mz.distance_to(eye), 0.001), nz_px.round(), mz_px.round()])
	# a shot at the floor a few steps off; just after it, the picture with its water in the air and without
	var still := func() -> void: main.player.vel = Vector3.ZERO; main.player.speed_xz = 0.0; main.player.shake = 0.0   # (the shot's shake of the view: with the game held still it would jolt the picture each frame)
	main.player.pitch = -0.35; main.command("sim 0.3"); still.call(); g.cooldown = 0.0; g.squirts.clear(); seed(5603)
	main.command("hudoff"); g.trigger = true; g.trigger_edge = true; main.command("sim 0.07"); g.trigger = false; still.call(); await _frames(2)
	var jets: Array = g.squirts.flying.filter(func(a): return bool(a.jet)); var on_nz: bool = jets.size() == 1 and (jets[0].from as Vector3).distance_to(g.muzzle_at) < 1e-4
	var j1 := get_viewport().get_texture().get_image(); (g.squirts._jet as Node3D).visible = false; await _frames(3)
	var j0 := get_viewport().get_texture().get_image(); (g.squirts._jet as Node3D).visible = true; await _frames(3)
	var j2 := get_viewport().get_texture().get_image()   # (...and with it again: nothing else in the picture changes meanwhile)
	var jn := 0; var lighter := 0; var noise := 0
	for y in range(0, j1.get_height(), 2):
		for x in range(0, j1.get_width(), 2):
			var c1 := j1.get_pixel(x, y); var c0 := j0.get_pixel(x, y); var c2 := j2.get_pixel(x, y)
			if absf(c1.r - c2.r) + absf(c1.g - c2.g) + absf(c1.b - c2.b) > 0.06: noise += 1
			elif absf(c1.r - c0.r) + absf(c1.g - c0.g) + absf(c1.b - c0.b) > 0.06:
				jn += 1
				if c1.get_luminance() > c0.get_luminance(): lighter += 1
	check("shot at the floor, its water is seen in the air (%d pixels of the picture at every other line and column), lighter than what it is seen against (%.0f%% of them: clear water and white drops), its jet still on the nozzle as it squirts" % [jn, 100.0 * lighter / maxf(1.0, jn)],
		on_nz and g.squirts.flying.size() == 10 and jn > 150 and lighter > jn * 0.6 and noise == 0, [on_nz, g.squirts.flying.size(), jn, lighter, noise])
	# where it landed: the floor wet, darker there
	main.command("sim 1.0"); still.call(); await _frames(3)
	var w1 := get_viewport().get_texture().get_image(); (g.squirts._wet as Node3D).visible = false; await _frames(3)
	var w0 := get_viewport().get_texture().get_image(); (g.squirts._wet as Node3D).visible = true
	var in_view := 0; var darker := 0; var drop := 0.0
	for q: Array in g.squirts.wet:
		var o: Vector3 = (q[0] as Transform3D).origin
		if cam.is_position_behind(o): continue
		var p := cam.unproject_position(o) * sc
		if p.x < 2.0 or p.y < 2.0 or p.x > size.x - 3.0 or p.y > size.y - 3.0: continue
		in_view += 1; var l1 := w1.get_pixelv(Vector2i(p)).get_luminance(); var l0 := w0.get_pixelv(Vector2i(p)).get_luminance()
		if l1 < l0 - 0.02: darker += 1
		drop = maxf(drop, l0 - l1)
	final_check("where its water landed the floor is seen wet: darker at each patch's middle in the picture (%d of %d; up to %.2f darker)" % [darker, in_view, drop],
		g.squirts.flying.is_empty() and g.squirts.wet.size() == 10 and in_view >= 8 and darker == in_view, [g.squirts.wet.size(), in_view, darker, snappedf(drop, 0.01)])
	# its reload, stopped as the bottle pours. The clock held while these pictures are drawn, and you and the gun posed by hand
	# standing still (1.65.0): by now a toy car driving about may ram you, and a frame's own step of the game (one of no time)
	# is enough for that, so the gun bobbed with the speed it gave you as its place at your hip was taken, now and then
	var settle := func() -> void: still.call(); main.player.update(0.0, cam, main.time); main._pose_gun(0.0)
	main.hud.visible = true; main.view.visible = true; main.player.pitch = 0.0; main.command("sim 0.8"); main.command("hold 1"); settle.call(); await _frames(3)
	var rot0: Vector3 = main.view.rotation; var pos0: Vector3 = main.view.position
	g.st().mag = 0; g.start_reload(); var f := (WaterArt.R_POUR.x + WaterArt.R_POUR.y) * 0.5; g.reload_t = float(W.reload) * (1.0 - f)
	settle.call(); await _frames(3)
	var d_rot: Vector3 = main.view.rotation - rot0; var d_pos: Vector3 = main.view.position - pos0
	var px := func(v: Vector3) -> Vector2: return cam.unproject_position(m.global_transform * v) * sc
	var neck: Vector2 = px.call(Vector3(0.0, WaterArt.NECK_TOP, WaterArt.NECK.z)); var B: Node3D = m.get_node("bottle")
	var mouth: Vector2 = px.call(B.transform * Vector3(0.0, WaterArt.BOT_H, 0.0)); var foot: Vector2 = px.call(B.transform * Vector3(0.0, 0.0, 0.0))
	var r1 := get_viewport().get_texture().get_image(); (m.get_node("lforearm") as Node3D).visible = false; await _frames(3)
	var r0 := get_viewport().get_texture().get_image(); (m.get_node("lforearm") as Node3D).visible = true
	var nc1 := r1.get_pixelv(Vector2i(neck)); var nc0 := r0.get_pixelv(Vector2i(neck)); var bare := absf(nc1.r - nc0.r) + absf(nc1.g - nc0.g) + absf(nc1.b - nc0.b) < 0.03
	var view := Rect2(Vector2.ZERO, size); var parts := [B.visible, (m.get_node("pour") as Node3D).visible, (m.get_node("lhand/wrap") as Node3D).visible, (m.get_node("cap") as Node3D).visible, (m.get_node("lforearm") as Node3D).visible]
	main.command("sim %f" % (float(g.reload_t) + 0.4)); settle.call(); await _frames(3)
	var back: Vector3 = main.view.rotation - rot0; var back_p: Vector3 = main.view.position - pos0; main.command("hold 0"); Engine.time_scale = 1.0
	check("its reload, stopped as the bottle pours: the water gun is up before you, turned and moved from its place at your hip as WaterArt.hold says; the tank's open neck, the bottle's mouth over it and its foot all in the picture (the bottle tipped down to the neck, its foot up to the left), the stream from it seen, your left hand round the bottle and its cap away; your forearm not over the neck; let run to its end it is full (%d) and back at your hip" % int(W.mag),
		d_rot.distance_to(WaterArt.HOLD_ROT) < 0.03 and d_pos.distance_to(WaterArt.HOLD_POS) < 0.01 and view.has_point(neck) and view.has_point(mouth) and view.has_point(foot) and mouth.distance_to(neck) < 40.0 and foot.x < mouth.x and foot.y < mouth.y
		and parts == [true, true, true, false, true] and bare and int(g.st().mag) == int(W.mag) and g.reload_t == 0.0 and back.length() < 0.03 and back_p.length() < 0.01 and not (m.get_node("bottle") as Node3D).visible,
		[d_rot.snapped(Vector3.ONE * 0.001), d_pos.snapped(Vector3.ONE * 0.001), neck.round(), mouth.round(), foot.round(), parts, bare, g.st().mag, g.reload_t, back.snapped(Vector3.ONE * 0.001), back_p.snapped(Vector3.ONE * 0.001)])
	main.command("gfx " + gfx)

## stage 5's jab (1.60.0): once its blow lands the ruler wobbles as its sound flutters, bent by its shaders. At one point of the
## swing (u 0.3) it is drawn straight (its blow not landed yet) and bent (as main poses it 15 ms after the blow: RulerArt.flap_at):
## the outer part of its blade is drawn elsewhere, your fist below your first finger and your forearm as they were
func _ruler_check() -> void:
	Engine.time_scale = 0.0; var g = main.guns; var cam: Camera3D = main.cam; var R: Node3D = main.ruler
	main.command("at 0 56 0 0"); main.player.pitch = 0.0; g.switch_to("pistol"); main.command("sim 0.8")
	main.player.vel = Vector3.ZERO; main.player.speed_xz = 0.0; main.player.shake = 0.0; main.command("hudoff gun"); await _frames(3)   # (the HUD off, the ruler in your hand still drawn)
	var size := Vector2(get_viewport().get_texture().get_size()); var sc := size / cam.get_viewport().get_visible_rect().size; var t := 0.125
	var flap := func() -> float: return float((R.get_meta("flap_mats")[0] as ShaderMaterial).get_shader_parameter("flap"))
	var jab := func(landed: float) -> void:   # (held at t into the jab, its blow landed at `landed` or not)
		g.melee_on = true; g.melee_t = t; g.melee_cd = 0.62 - t; g._melee_hit = true; g.melee_landed = landed; g.melee_take = 0; g.melee_pitch = 1.0; main._pose_gun(0.0)
	jab.call(-1.0); await _frames(3); var a := get_viewport().get_texture().get_image(); var wa: float = flap.call()
	jab.call(0.11); await _frames(3); var b := get_viewport().get_texture().get_image(); var wb: float = flap.call()
	var px := func(v: Vector3) -> Vector2: return cam.unproject_position(R.global_transform * v) * sc
	var tip0: Vector2 = px.call(RulerArt.at(RulerArt.L0, 0.0)); var tip1: Vector2 = px.call(RulerArt.bend(RulerArt.at(RulerArt.L0, 0.0), Vector3.UP, wb, RulerArt.blade_xf())[0])
	var fist: Vector2 = px.call(RulerArt.at(275.0, 0.0)); var arm: Node3D = R.get_node("arm"); var fore := cam.unproject_position(arm.global_transform * Vector3(0.0, 0.0, -0.12)) * sc
	jab.call(-1.0); await _frames(3); var a2 := get_viewport().get_texture().get_image()   # (and straight again: nothing else in the picture changes meanwhile)
	var near := func(c: Vector2, r: float) -> Vector2i:   # (pixels round c that differ: straight against bent, straight against straight)
		var n := Vector2i.ZERO
		for y in range(maxi(0, int(c.y - r)), mini(a.get_height(), int(c.y + r) + 1)):
			for x in range(maxi(0, int(c.x - r)), mini(a.get_width(), int(c.x + r) + 1)):
				if Vector2(x, y).distance_to(c) > r: continue
				var p := a.get_pixel(x, y); var q := b.get_pixel(x, y); var p2 := a2.get_pixel(x, y)
				if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.06: n.x += 1
				if absf(p.r - p2.r) + absf(p.g - p2.g) + absf(p.b - p2.b) > 0.06: n.y += 1
		return n
	var H := size.y; var at_tip: Vector2i = near.call((tip0 + tip1) * 0.5, H * 0.06); var at_fist: Vector2i = near.call(fist, H * 0.03); var at_arm: Vector2i = near.call(fore, H * 0.03)
	g.melee_on = false; g.melee_t = 0.0; g.melee_cd = 0.0; g.melee_landed = -1.0; main._pose_gun(0.0); main.hud.visible = true; main.view.visible = true; Engine.time_scale = 1.0
	var view := Rect2(Vector2.ZERO, size)
	final_check("stage 5's jab: once its blow lands the ruler wobbles, bent by its shaders (main sets it as RulerArt.flap_at says: %.1f cm at its 0 end 15 ms after the blow, none before it): its blade's outer part drawn elsewhere (%d pixels round its 0 end, which moved %.0f pixels), your fist below your first finger and your forearm as they were (%d and %d)" % [wb * 100.0, at_tip.x, tip0.distance_to(tip1), at_fist.x, at_arm.x],
		wa == 0.0 and is_equal_approx(wb, RulerArt.flap_at(t, 0.11, 0, 1.0)) and absf(wb) > 0.02 and view.has_point(tip0) and view.has_point(fist) and view.has_point(fore) and tip0.distance_to(tip1) > 8.0
		and at_tip.x > 150 and at_tip.x > 10 * (at_tip.y + 1) and at_fist.x <= at_fist.y + 2 and at_arm.x <= at_arm.y + 2, [snappedf(wa, 1e-4), snappedf(wb, 1e-4), tip0.round(), tip1.round(), fist.round(), fore.round(), at_tip, at_fist, at_arm])

## the input's checks (1.71.0): a computer's touch screen, then the game pad
func _input_check() -> void:
	await _desk_check()
	await _start_check()
	await _pad_check()

## a game pad's button or stick, as the system sends it (device 0)
func _pad_btn(b: int, down: bool) -> void:
	var e := InputEventJoypadButton.new(); e.device = 0; e.button_index = b; e.pressed = down; Input.parse_input_event(e)
func _pad_tap(b: int) -> void:
	_pad_btn(b, true); await _frames(2); _pad_btn(b, false); await _frames(2)
func _pad_axis(ax: int, v: float) -> void:
	var e := InputEventJoypadMotion.new(); e.device = 0; e.axis = ax; e.axis_value = v; Input.parse_input_event(e)

## a game pad (1.71.0, the handover's list from the skill) in the whole game: the left stick walks, nothing within its deadzone
## (0.18 of the way: a stick resting off centre), slowly from there, no faster on the diagonal; its press sprints till you stop
## pushing forward; the right stick turns up to Pad.YAW a second across and creeps near the middle; RT fires and LT aims as
## the mouse's buttons; A jumps, X reloads, RB and LB change guns; a stick pushed past half way shuts the stage's banner as a
## key does; the hints name the pad's buttons after its press and the keys again after a key; the pad rumbles on a big event;
## 메뉴 pauses, the D-pad moves the pause's focus and A presses 계속하기; 보기 opens the map and B shuts it; a pad gone
## mid-fight lets go of its trigger and pauses
func _pad_check() -> void:
	main.command("start 1"); await _wait(0.4); main.player.invuln = 1e9
	var P = main.player; var G = main.guns
	_pad_axis(JOY_AXIS_LEFT_Y, -0.12); await _frames(3); var dead: Array = [P.in_f, main.hudd.banner_quit]
	_pad_axis(JOY_AXIS_LEFT_Y, -0.6); await _frames(3); var half: Array = [P.in_f, main.hudd.banner_quit, main.hudd.banner_t]
	_pad_axis(JOY_AXIS_LEFT_Y, -1.0); await _frames(3); var full: float = P.in_f
	_pad_axis(JOY_AXIS_LEFT_X, 1.0); await _frames(3); var diag := Vector2(P.in_s, P.in_f).length()
	_pad_axis(JOY_AXIS_LEFT_X, 0.0); var pos0: Vector3 = P.pos; var t0: float = main.time; await _wait(0.5)
	var walked: float = Vector2(P.pos.x - pos0.x, P.pos.z - pos0.z).length() / maxf(main.time - t0, 0.001)   # (metres a second of the game's own time: a slow window's frames are capped)
	await _pad_tap(JOY_BUTTON_LEFT_STICK); await _frames(3); var run_on: bool = main.pad_run and P.sprinting
	_pad_axis(JOY_AXIS_LEFT_Y, 0.0); await _frames(3); var run_off: bool = not main.pad_run and not P.sprinting
	check("the pad's left stick: nothing within its deadzone, a slow walk half way (rescaled from the deadzone's edge), full speed all the way and no faster on the diagonal; its press sprints till you stop pushing forward",
		dead[0] == 0.0 and is_equal_approx(half[0], (0.6 - Pad.DEAD) / (1.0 - Pad.DEAD)) and is_equal_approx(full, 1.0) and absf(diag - 1.0) < 0.001 and walked > 4.0 and run_on and run_off,
		[dead, half, full, diag, walked, run_on, run_off])
	check("the stage's banner: a stick inside half way leaves it up, past half way shuts it as a key does",
		dead[1] and not half[1] and half[2] <= 0.2, [dead, half])
	_pad_axis(JOY_AXIS_RIGHT_X, 1.0); await _frames(1); var y0: float = P.yaw; var t1: float = main.time; await _wait(0.5)   # (from the frame the stick is read in)
	var turned: float = (y0 - P.yaw) / maxf(main.time - t1, 0.001)   # (radians a second of the game's own time, the stick still over)
	_pad_axis(JOY_AXIS_RIGHT_X, 0.0); await _frames(2)
	var y1: float = P.yaw; _pad_axis(JOY_AXIS_RIGHT_X, 0.1); await _wait(0.3); _pad_axis(JOY_AXIS_RIGHT_X, 0.0); await _frames(2); var still: float = absf(P.yaw - y1)
	_pad_axis(JOY_AXIS_RIGHT_X, 0.4); await _frames(1); var y2: float = P.yaw; var t2: float = main.time; await _wait(0.5)
	var crept: float = (y2 - P.yaw) / maxf(main.time - t2, 0.001); _pad_axis(JOY_AXIS_RIGHT_X, 0.0); await _frames(2)
	var p0: float = P.pitch; _pad_axis(JOY_AXIS_RIGHT_Y, -1.0); await _wait(0.3); _pad_axis(JOY_AXIS_RIGHT_Y, 0.0); await _frames(2); var up: float = P.pitch - p0
	check("the pad's right stick turns right up to Pad.YAW a second all the way over (about 180 degrees), none within the deadzone, slowly a little way over; pushed up, it looks up",
		absf(turned - Pad.YAW) < 0.05 and still == 0.0 and absf(crept - Pad.YAW * pow((0.4 - Pad.DEAD) / (1.0 - Pad.DEAD), 2.0)) < 0.02 and up > 0.05, [turned, still, crept, up])
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0); await _frames(2); var rt: Array = [G.trigger]
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 0.3); await _frames(2); rt.push_back(G.trigger)
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0); await _frames(2); rt.push_back(G.trigger)
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0); await _frames(2); var lt: Array = [G.ads_held]
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.0); await _frames(2); lt.push_back(G.ads_held)
	await _wait(0.6); await _pad_tap(JOY_BUTTON_A); var jumped: bool = P.vel.y > 0.5 or not P.grounded
	await _wait(1.0); var st: Dictionary = G.st(); st.mag = maxi(int(st.mag) - 3, 0); await _pad_tap(JOY_BUTTON_X); var reloading: bool = G.reload_t > 0.0
	await _wait(3.0); var g0: String = G.cur; await _pad_tap(JOY_BUTTON_RIGHT_SHOULDER); await _wait(0.8); var g1: String = G.cur
	await _pad_tap(JOY_BUTTON_LEFT_SHOULDER); await _wait(0.8); var g2: String = G.cur
	check("the pad's RT fires (held till let go under its lower line) and LT aims as the mouse's buttons; A jumps, X reloads, RB and LB change guns as the wheel does",
		rt == [true, true, false] and lt == [true, false] and jumped and reloading and g1 != g0 and g2 == g0, [rt, lt, jumped, reloading, g0, g1, g2])
	var by_pad: String = main.press_by("reload"); var map_pad: String = main.press_by("map")
	await _key(KEY_W); var by_key: String = main.press_by("reload")
	await _pad_tap(JOY_BUTTON_Y); Snd.buzz(160); var rumble: Vector2 = Input.get_joy_vibration_strength(0)
	check("the hints name the pad's buttons after its press ('X 버튼으로 재장전', '보기 버튼으로' the map) and the keys again after a key; the pad rumbles on a big event (both motors for a heavy one)",
		by_pad == "X 버튼으로" and map_pad == "보기 버튼으로" and by_key == "R 키로" and rumble.x > 0.5 and rumble.y > 0.3, [by_pad, map_pad, by_key, rumble])
	await _pad_tap(JOY_BUTTON_START); await _frames(2); var paused: bool = main.state == "paused" and main.ui.cur == "pause"
	var f0 = get_viewport().gui_get_focus_owner(); await _pad_tap(JOY_BUTTON_DPAD_RIGHT); var f1 = get_viewport().gui_get_focus_owner()   # (the pause's buttons stand in a row)
	await _pad_tap(JOY_BUTTON_DPAD_LEFT); var f2 = get_viewport().gui_get_focus_owner()
	await _pad_tap(JOY_BUTTON_A); await _frames(2); var resumed: bool = main.state == "playing"
	await _pad_tap(JOY_BUTTON_BACK); await _frames(2); var mapped: bool = main.state == "paused" and main.ui.cur == "map"
	await _pad_tap(JOY_BUTTON_B); await _frames(2); var unmapped: bool = main.state == "playing"
	check("the pad's 메뉴 pauses; there the D-pad moves the focus and A presses 계속하기; 보기 opens the map and B shuts it",
		paused and f0 is Button and (f0 as Button).text == "계속하기" and f1 != f0 and f2 == f0 and resumed and mapped and unmapped, [paused, f0, f1, f2, resumed, mapped, unmapped])
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0); await _frames(2); var held: bool = G.trigger
	Input.joy_connection_changed.emit(0, false); await _frames(2)
	var gone: Array = [held, G.trigger, main.state, main.pad_dev, main.pad_on]
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0); await _frames(2)
	check("a pad gone mid-fight: its trigger let go, the fight paused", gone == [true, false, "paused", -1, false], gone)
	main.to_menu(); await _frames(2)

## the shop on a computer's screen (1.71.0): two rows to a line under each heading with nothing off the screen, squeezed or on top
## of another once the window has opened (and none at the window's first frame either: the look over it waits for its motion)
func _shop_check() -> void:
	var ui = main.ui; main.to_menu(); await _frames(2)
	Store.save.money = 300000; ui.shop_ctx = 3; ui.open_sub("shop"); await _frames(1)
	var early: Array = ui.audit()
	await _wait(0.4); var issues: Array = ui.audit(); var cols: int = ui.shop_cols()
	var grids: Array = ui.shop_list.get_children().filter(func(c): return c is GridContainer).map(func(g): return (g as GridContainer).columns)
	ui.close_sub(); await _wait(0.3)
	check("the shop on a computer's 1280 x 720 screen: two rows to a line under each heading, nothing off the screen, squeezed or on top of another (as it opens too)",
		cols == 2 and not grids.is_empty() and grids.all(func(c): return c == 2) and issues.is_empty() and early.is_empty() and ui.cur == "menu", [cols, grids, issues, early, ui.cur])

## a key, pressed or let go, as the keyboard sends it
func _key_at(code: Key, down: bool) -> void:
	var e := InputEventKey.new(); e.keycode = code; e.physical_keycode = code; e.pressed = down; Input.parse_input_event(e)

## the fight's start in the whole game (1.71.0): the HUD begins to slide in and the stage's banner stands; a key in its first 0.3 s
## leaves it (the press that sent you in), the first key after closes it, gone in 0.2 s
func _start_check() -> void:
	main.command("start 1"); await _frames(2)
	var at0 := [main.hudd.in_t < 0.2, main.hudd.banner_quit, main.hudd.banner_t > 3.0, main.hudd.banner_big]
	_key_at(KEY_W, true); await _frames(2); _key_at(KEY_W, false); await _frames(1)
	var early: bool = main.hudd.banner_quit and main.hudd.banner_t > 3.0
	await _wait(0.4); _key_at(KEY_W, true); await _frames(2); var shut: float = main.hudd.banner_t; _key_at(KEY_W, false)
	await _wait(0.45)
	check("the fight's start: the HUD slides in, the stage's banner stands through a key in its first 0.3 s and the first key after closes it (out in 0.2 s)",
		at0 == [true, true, true, "스테이지 1"] and early and shut <= 0.2 and main.hudd.banner_a == 0.0 and not main.hudd.banner_quit, [at0, early, shut, main.hudd.banner_a])
	main.to_menu(); await _frames(2)

## a computer whose main pointer is a mouse (1.71.0, the owner's: "마우스를 주로 쓰는 기기는 컴퓨터로"), with a touch screen: the game
## opened as a computer (no touch at the start, so no tablet enlargement either); a finger on the screen mid-fight turns the
## fight to touch, the mouse button that same finger also came as (a system that sends a finger on as the mouse too) does not
## turn it back, nor does a key where touch was known from the start; here a key does, and lets go of what the finger held,
## the finger's own look given back; the finger lifted afterwards leaves it so
func _desk_check() -> void:
	main.command("start 1"); await _wait(0.6); main.player.invuln = 1e9
	var lm0: String = main.look_mode; var start0: bool = main.touch_start; var k0: float = main.ui_k
	var at: Vector2 = main.hud.size * Vector2(0.55, 0.3)
	var t := InputEventScreenTouch.new(); t.index = 0; t.position = at; t.pressed = true; Input.parse_input_event(t)
	var mb := InputEventMouseButton.new(); mb.button_index = MOUSE_BUTTON_LEFT; mb.pressed = true; mb.position = at; mb.global_position = at; Input.parse_input_event(mb)
	await _frames(3)
	var by_finger := [main.look_mode, main.is_touch, main.ui.is_touch, main.touch_ui.visible, main.look_id, main.ui_k]
	main.touch_start = true; _key_at(KEY_W, true); await _frames(2); var kept: String = main.look_mode; _key_at(KEY_W, false); await _frames(2)
	main.touch_start = start0; _key_at(KEY_W, true); await _frames(2)
	var by_key := [main.look_mode, main.is_touch, main.ui.is_touch, main.touch_ui.visible, main.look_id, main.guns.look_mode]
	_key_at(KEY_W, false); var up := InputEventScreenTouch.new(); up.index = 0; up.position = at; up.pressed = false; Input.parse_input_event(up)
	var mu := InputEventMouseButton.new(); mu.button_index = MOUSE_BUTTON_LEFT; mu.pressed = false; mu.position = at; mu.global_position = at; Input.parse_input_event(mu)
	await _frames(3)
	check("a computer's touch screen (1.71.0): the game opened as a computer (%s); a finger mid-fight turns it to touch (the mouse button it also came as does not turn it back; no tablet enlargement), a key does not where touch was known from the start, and here a key turns it back with what the finger held let go; the finger lifted then leaves it so" % lm0,
		not start0 and lm0 != "touch" and by_finger == ["touch", true, true, true, 0, k0] and kept == "touch" and by_key == [lm0, false, false, false, -1, lm0] and main.look_mode == lm0 and not main.touch_ui.visible,
		[start0, lm0, by_finger, kept, by_key, main.look_mode])
	main.to_menu(); await _frames(2)

## the rifle aimed (the world zoomed to 42 degrees): two points of it fall on the screen just where a camera at the hip's angle
## of view, with no zoom, would put them
func _lens_check() -> void:
	var cam: Camera3D = main.cam; var g: Node3D = main.gun_models.rifle
	var ref := Camera3D.new(); cam.get_parent().add_child(ref); ref.global_transform = cam.global_transform; ref.fov = main.base_fov; ref.near = cam.near; ref.far = cam.far
	var off := []
	for i: int in [0, g.get_child_count() - 1]:
		var mi: Node3D = g.get_child(i)
		var plain: Vector3 = cam.global_transform * (main.view.transform * g.transform * mi.transform).origin   # (where it is held, before the lens)
		off.push_back(snappedf(cam.unproject_position(mi.global_position).distance_to(ref.unproject_position(plain)), 0.01))
	ref.free()
	final_check("aimed, the world zooms but the gun in your hands is drawn as at the hip's angle of view (the rifle: %.0f degrees of view, %.0f for the gun)" % [cam.fov, main.base_fov],
		cam.fov < main.base_fov - 20.0 and off.all(func(d): return d < 0.5), off)

## frames until cond holds (at most limit seconds of the wall's clock)
## (the world not drawn while it waits, and forty frames at the least, 1.102.0: a gun's swap takes eight frames of the game's
## clock, which drawn on a busy computer took longer than the five seconds, and the shot after it was refused)
func _until(cond: Callable, limit := 5.0) -> void:
	var t0 := Time.get_ticks_msec(); var n := 0
	while not cond.call() and (Time.get_ticks_msec() - t0 < int(limit * 1000.0) or n < 40):
		n += 1; unseen.draw(main, false); await get_tree().process_frame
	unseen.draw(main, true)

## a button on a screen by its words (shown ones only)
func _named(root: Node, text: String) -> Button:
	for b in root.find_children("*", "Button", true, false):
		if (b as Button).text == text and (b as Button).is_visible_in_tree(): return b
	return null

## 1.74.0 (the skill game-detail-bar put in whole), in the whole game on a computer's 1280 x 720 screen. For a player who has
## never opened the map, its hint at a stage's start (the pointer locked, as a computer plays), gone as the map opens and not
## shown again. The gun lags a turn of the view a little and comes back. A script error thrown on purpose mid-fight ('qa
## error') shows the error card over the fight, paused under it, nothing off the screen, squeezed or on another, the save as it
## was; 계속하기 back to the pause. 작전 포기 there asks first, saying what it costs, its 계속하기 the answer the first key gives
## (Enter: back to the fight); the dialog's own 작전 포기 leaves for the 메인메뉴. The pause and the settings: nothing off the
## screen. The rifle's case out of its port and on the screen after a shot; the machine gun brought up after the rifle has
## fired throws no cases for those shots (before 1.74.0 it did, and jolted and shook its legs for them)
func _skill_check() -> void:
	var ui = main.ui; main.to_menu(); await _frames(2)
	var seen0 = Store.settings.get("seen"); var save_keep: Dictionary = Store.save.duplicate(true)   # (작전 포기 below takes the guns not owned out of the loadout, Store.fix_save: put back after)
	Store.settings.seen = {}; main.look_mode = "lock"; main.guns.look_mode = "lock"
	main.command("start 1"); await _frames(2); main.player.invuln = 1e9
	var tip: Array = [main.hudd.hint_at, main.hudd.hint_text, main.hudd.hint_t > 0.0]; var tip_want: String = main.map_tip_text(false, false, main.press_by("map"))
	main.open_map("play"); await _frames(2); var map_on: bool = ui.cur == "map"; var tip_gone: bool = main.hudd.hint_t <= 0.0 and main.seen("map")
	main.to_menu(); await _frames(2); main.look_mode = "lock"; main.guns.look_mode = "lock"
	main.command("start 1"); await _frames(2); main.player.invuln = 1e9; var tip_again: bool = main.hudd.hint_at == "map" and main.hudd.hint_t > 0.0
	check("1.74.0 (the skill's 9e): the map's hint at a stage's start for a player who has never opened the map ('%s'), gone as the map opens and not shown at the next start" % tip_want,
		tip == ["map", tip_want, true] and tip_want.begins_with("M 키로") and map_on and tip_gone and not tip_again, [tip, map_on, tip_gone, tip_again])
	# the gun's lag behind a turn of the view, and its way back
	await _wait(0.6); var sw0: Vector2 = main.sway
	for i in 5:
		main.player.yaw += 0.03; await _frames(1)
	var sw1: Vector2 = main.sway; await _wait(0.6); var sw2: Vector2 = main.sway
	check("1.74.0 (the skill's 4: a carried weight swings): the gun lags a turn of the view a little (%.3f for 0.15 of a turn) and comes back" % sw1.x,
		sw0.length() < 0.002 and sw1.x < -0.004 and sw1.x >= -main.SWAY_MAX and absf(sw2.x) < absf(sw1.x) * 0.1, [sw0, sw1, sw2])
	# the error card mid-fight
	var mem0 = Store._mem.get("save", ""); var n0: int = ErrorWatch.count
	print("(a script error on purpose follows: the error card's check)")
	watch.expect(true); main.command("qa error"); await _frames(3); watch.expect(false)
	var card: Array = [ui.cur, main.state, ErrorWatch.count - n0, ui.er_again.visible]
	await _wait(0.4); var c_issues: Array = ui.audit(); var go := _named(ui.screens.error, "계속하기")
	var go_first: bool = go != null and get_viewport().gui_get_focus_owner() == go
	await _click(go); await _wait(0.4)
	var after: Array = [ui.cur, main.state, Store._mem.get("save", "") == mem0]; var p_issues: Array = ui.audit()
	check("1.74.0 (the skill's 12): a script error thrown on purpose mid-fight shows the error card over the fight, paused under it, its 계속하기 first, nothing off the screen, squeezed or on another; 계속하기 back to the pause (nothing off it either), the save as it was",
		card == ["error", "paused", 1, true] and c_issues.is_empty() and go_first and after == ["pause", "paused", true] and p_issues.is_empty(), [card, c_issues, go_first, after, p_issues])
	# no shop in a fight (1.76.0, the owner's: "게임 중간에 상점에 들어가서 살 수 없게해. 무기, 아이템, 총알 모두")
	var no_shop: bool = _named(ui.screens.pause, "상점") == null; main.command("screen shop"); await _frames(2); var stay: Array = [ui.cur, main.state]
	await _click(_named(ui.screens.pause, "무기 편성")); await _wait(0.4); var lo_mid: Array = [ui.cur, _named(ui.screens.loadout, "무기 대여") == null]; var lo_issues: Array = ui.audit()
	ui.close_sub(); await _wait(0.4); var back_p: Array = [ui.cur, main.state]
	check("1.76.0 (the owner's: no shop in a fight): the pause on a computer's screen has no 상점, the shop asked for anyway changes nothing, 무기 편성 from it has no 무기 대여 (nothing off the screen, squeezed or on another) and closes back to the pause",
		no_shop and stay == ["pause", "paused"] and lo_mid == ["loadout", true] and lo_issues.is_empty() and back_p == ["pause", "paused"], [no_shop, stay, lo_mid, lo_issues, back_p])
	# 작전 포기 asks first
	Store.money_lock = int(Store.save.money); Store.save.money = int(Store.save.money) + 150
	await _click(_named(ui.screens.pause, "작전 포기")); await _wait(0.4)
	var q: Array = [ui.cur, ui.dlg_kind, ui.dlg_title.text, ui.dlg_ok.text, ui.dlg_cancel.text, ui.dlg_text.text.contains("150원을 잃고")]
	var q_first: bool = get_viewport().gui_get_focus_owner() == ui.dlg_cancel; var q_issues: Array = ui.audit()
	await _key(KEY_ENTER); await _wait(0.3); var kept: Array = [main.state, ui.cur]
	main.pause_game(); await _wait(0.4); await _click(_named(ui.screens.pause, "작전 포기")); await _wait(0.4)
	await _click(ui.dlg_ok); await _wait(0.3); var left: Array = [main.state, ui.cur]
	check("1.74.0 (the skill's 9a): 작전 포기 in the pause asks first and says what it costs (the 150원 made in the fight), its 계속하기 the first key's answer (Enter: back to the fight), nothing off the screen; the dialog's 작전 포기 leaves for the 메인메뉴",
		q == ["dlg", "quit", "작전을 포기할까요?", "작전 포기", "계속하기", true] and q_first and q_issues.is_empty() and kept == ["playing", ""] and left == ["menu", "menu"],
		[q, q_first, q_issues, kept, left])
	ui.open_sub("settings"); await _wait(0.4); var s_issues: Array = ui.audit()
	var s_words: Array = ["효과음", "화면 흔들림", "번쩍임 줄이기", "움직임 줄이기", "우클릭 조준 고정", "Shift 달리기 전환"].filter(func(w): return ui.screens.settings.find_children("*", "Label", true, false).any(func(l): return (l as Label).text == w) or _named(ui.screens.settings, w) != null)
	ui.close_sub(); await _wait(0.3)
	check("1.74.0 (the skill's 3 and 9d): the settings on a computer's screen have the new rows (효과음 apart from 음악, 화면 흔들림, 번쩍임 줄이기, 움직임 줄이기, the hold keys as toggles), nothing off the screen, squeezed or on another",
		s_words.size() == 6 and s_issues.is_empty(), [s_words, s_issues])
	# the empty cases
	Store.save = save_keep.duplicate(true); main.command("start 1"); await _wait(0.6); main.player.invuln = 1e9
	var g = main.guns; var gmm = main.gm_models
	# (a gun's swap takes 0.36 s of the game's clock, which runs slower than the wall's in a slow window: a frame's step is at most
	# 0.05 s. So the swaps are waited for, not timed)
	var held: Array = [g.cur]; g.switch_to("lmg"); await _until(func() -> bool: return g.cur == "lmg" and g.switch_t <= 0.0); await _frames(3); held.push_back(g.cur)
	g.switch_to("rifle"); await _until(func() -> bool: return g.cur == "rifle" and g.switch_t <= 0.0); held.push_back(g.cur)
	var cs: Dictionary = gmm.models.rifle.cs; g.cooldown = 0.0; var n1: int = g.shots; g.fire(); await _frames(3)
	var flying: Array = (cs.nodes as Array).filter(func(c): return (c as Node3D).visible)
	var on_screen: bool = flying.size() == 1 and not main.cam.is_position_behind((flying[0] as Node3D).global_position) \
		and Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).has_point(main.cam.unproject_position((flying[0] as Node3D).global_position))
	for i in 2:
		await _wait(0.15); g.cooldown = 0.0; g.fire()
	await _wait(0.7); var fired: int = g.shots - n1
	g.switch_to("lmg"); await _until(func() -> bool: return g.cur == "lmg"); await _frames(3); held.push_back(g.cur)
	var L: Dictionary = gmm.models.lmg.lm
	var lm_ok: bool = int(L.shots) == g.shots and (gmm.models.lmg.cases as Array).all(func(c): return not (c as Node3D).visible)
	check("1.74.0 (the skill's 2: effects come from the art): the rifle's empty case out of its port and on the screen after a shot; the machine gun brought up after the rifle has fired %d throws no cases for those shots" % fired,
		held == ["pistol", "lmg", "rifle", "lmg"] and on_screen and fired == 3 and lm_ok, [held, flying.size(), on_screen, fired, L.shots, g.shots, L.case_age])
	# a click quicker than a step (the skill's 10: a press is never lost, nor counted twice): pressed and let go before the fight's
	# next step, it fires in that step, once; the steps after it, many in one frame too ('sim', as the auto-play's bot steps the
	# game), find the trigger let go (it stayed held there once: counted in the engine's frames, not the fight's steps)
	await _until(func() -> bool: return g.switch_t <= 0.0 and g.reload_t <= 0.0)
	var qc_af: bool = g.auto_fire; g.auto_fire = false; g.cooldown = 0.0; var qc0: int = g.shots
	var qd := InputEventMouseButton.new(); qd.button_index = MOUSE_BUTTON_LEFT; qd.pressed = true; main._unhandled_input(qd)
	var qu := InputEventMouseButton.new(); qu.button_index = MOUSE_BUTTON_LEFT; qu.pressed = false; main._unhandled_input(qu)
	var qc_held: bool = g.trigger; main.tick(1.0 / 60.0); var qc_one: int = g.shots - qc0; var qc_let: bool = not g.trigger
	main.command("sim 1"); var qc_sim: int = g.shots - qc0; g.auto_fire = qc_af
	check("1.74.0 (the skill's 10): a click let go before the fight's next step still fires in that step, once; the trigger is let go after it, so the 30 steps that follow in one frame fire nothing more",
		qc_held and qc_one == 1 and qc_let and qc_sim == 1, [qc_held, qc_one, qc_let, qc_sim])
	main.to_menu(); await _frames(2); Store.save = save_keep
	if seen0 is Dictionary: Store.settings.seen = seen0
	else: Store.settings.erase("seen")

## the computer's game draws with Forward+, and on it the see-through smoke reads the picture under it and is mixed in as
## three.js mixes it (Gfx.SHOWN_GLSL). Stage 4-1 emptied of enemies, the machine gun fired at the corridor's wall from a step
## away (its muzzle lights the wall far past white), and the same frame drawn with and without the mixed layers (the gun's
## smoke and the smoke pool): the smoke greys what is under it and never makes it bluer than grey smoke can. Until 1.77.1 a few
## overlapping puffs over the lit wall took away more red and green than there was there and left blue (and black) blotches
## (the owner's report, 1.78.0: "기관총 쏠 때 파란색 파티클"). The game is stepped by hand (hold), the clock stopped for each pair
func _fplus_check() -> void:
	var how := RenderingServer.get_current_rendering_method()
	if how != "forward_plus": _harness("--only=fplus draws with Forward+ (run it with --rendering-driver vulkan)", false, how); return
	main.command("gfx high"); main.command("start 4"); await _wait(2.5); main.player.invuln = 1e9
	for e in main.enemies.list.duplicate(): main.enemies.vanish(e)
	var g = main.guns; g.switch_to("lmg"); await _wait(1.0)
	main.command("stand -45.2 8"); main.player.yaw = PI / 2.0; main.player.pitch = -0.05; await _wait(0.8)
	g.wstate.lmg.mag = 120; g.wstate.lmg.heat = 0.0; g.wstate.lmg.hot = false
	main.hold = true
	var blue := []; var greyed := []; var lamps := []; var shots := 0
	for i in 4:
		for s in 10:   # (a third of a second a pair; the last pair a third of a second after letting go)
			g.trigger = i < 3; main.tick(1.0 / 30.0); main._pose_gun(1.0 / 30.0)
		g.trigger = false; shots = 120 - int(g.wstate.lmg.mag)
		Engine.time_scale = 0.0
		for f in 3: await RenderingServer.frame_post_draw
		var a := get_viewport().get_texture().get_image()
		main.gun_smoke.visible = false; main.fx._smoke.node.visible = false
		for f in 3: await RenderingServer.frame_post_draw
		var b := get_viewport().get_texture().get_image()
		main.gun_smoke.visible = true; main.fx._smoke.node.visible = true; Engine.time_scale = 1.0
		var n := _bluer(a, b); blue.append(n[0]); greyed.append(n[1]); lamps.append(n[2])
	main.hold = false; await _frames(2)
	check("Forward+ (1.78.0): the machine gun's smoke over a wall its muzzle lights greys it and never turns it blue: no pixel the smoke made bluer than grey smoke can, a third, two thirds and a whole second into a burst at the wall from a step away and a third of a second after",
		shots >= 12 and blue == [0, 0, 0, 0] and greyed[3] >= 2000 and range(4).all(func(i): return lamps[i] * 5 <= greyed[i]),
		{"shots": shots, "bluer": blue, "changed": greyed, "lamp (not judged; a fifth of the changed at most)": lamps})
	main.to_menu(); await _frames(2)

## 1.99.1: the sky stands behind everything, from the edge of a wide map as from its middle. Forward+ told it from the world by its
## distance from the map's middle (370 m) while 1.98.0's sky goes with the eye: from more than 80 m out a great round patch of
## it took the fog's colour in front of whoever looked in (found in a picture of 1.99.0's), and the hills across the savanna,
## past the sky's 448 m, were hidden by it in both renderers. Each view is drawn as played, then without the fog, the shade
## and the shadows, then with the sky's own colours changed (which tells its pixels; one with something else within two
## pixels of it is no pixel of the sky's alone and is not judged): none may differ between the first two. And from 3-1's
## corner the hills across it stand in the picture's middle. The clock is stopped for each view
const SKY_VIEWS := [[7, Vector3(-170, 1.7, -170)], [7, Vector3(0, 1.7, 20)], [13, Vector3(0, 9.7, 186)], [11, Vector3(66, 1.7, 66)], [1, Vector3(-55, 1.7, 55)],
	[21, Vector3(36, 6.2, 1.9)], [22, Vector3(3, 1.7, 46), 1.3], [23, Vector3(-36, 6.2, 1.9)]]   # (2-1's own overcast sky, along the top of its wall, and the same at dusk in 2-N (1.107.0); 2-2's storm, looking up from its street: lower down the wires and the bars over the ruins, thinner than a pixel, are fogged as they should be, 1.102.0)
func _sky_check() -> void:
	main.command("gfx high"); var w: World = main.world; var seen := []; var over := {}; var last := 0
	var shot := func() -> Image:
		for f in 3: await RenderingServer.frame_post_draw
		var im := _picture(); im.convert(Image.FORMAT_RGB8); return im
	for q: Array in SKY_VIEWS:
		if last != q[0]: last = q[0]; main.hold = false; main.command("start %d" % last); await _frames(6)
		var p: Vector3 = q[1]; main.player.pos = Vector3(p.x, p.y - 1.7, p.z); main.command("cam %f %f %f %f %f" % [p.x, p.y, p.z, atan2(p.x, p.z), float(q[2]) if q.size() > 2 else 0.16]); await _frames(2)
		main.hold = true; Engine.time_scale = 0.0
		var on := {"grade": main.grade.visible, "fog": w.fog_layer.visible, "ao": w.ao_layer.visible, "shadow": w.shadow_layer.visible}
		main.grade.visible = false; var a: Image = await shot.call()
		var hills: Node3D = w.find_child("Hills", true, false) if seen.is_empty() else null
		if hills != null:   # (3-1's corner: the hills straight across, 540 to 600 m off)
			hills.visible = false; var bare: Image = await shot.call(); hills.visible = true; var W := a.get_width(); var n := 0; var cols := 0
			for x in range(int(W * 0.35), int(W * 0.65), 2):
				cols += 1
				for y in range(0, a.get_height(), 2):
					if (a.get_pixel(x, y) - bare.get_pixel(x, y)).v > 0.03 or (bare.get_pixel(x, y) - a.get_pixel(x, y)).v > 0.03: n += 1; break
			over = {"across": snappedf(float(n) / cols, 0.01)}
		w.fog_layer.visible = false; w.ao_layer.visible = false; w.shadow_layer.visible = false; var b: Image = await shot.call()
		var its_own: ShaderMaterial = w.dome.material_override; var mat: ShaderMaterial = its_own if its_own.get_shader_parameter("horizon") != null else w.sky_mat; w.dome.material_override = mat   # (2-2's storm has no such colours: the plain sky stands in for this one picture, on the same dome)
		var own := ["horizon", "zenith", "glow"].map(func(k: String): return mat.get_shader_parameter(k))
		mat.set_shader_parameter("horizon", Vector3(1, 0, 1)); mat.set_shader_parameter("zenith", Vector3(1, 0, 1)); mat.set_shader_parameter("glow", Vector3.ZERO); var c: Image = await shot.call()
		for i in 3: mat.set_shader_parameter(["horizon", "zenith", "glow"][i], own[i])
		w.dome.material_override = its_own
		main.grade.visible = on.grade; w.fog_layer.visible = on.fog; w.ao_layer.visible = on.ao; w.shadow_layer.visible = on.shadow
		Engine.time_scale = 1.0; main.hold = false
		var da := a.get_data(); var db := b.get_data(); var dc := c.get_data(); var sky := 0; var off := 0; var all := 0; var worst := 0
		var row := a.get_width() * 3; var its := func(i: int) -> bool: return absi(dc[i] - db[i]) >= 40 or absi(dc[i + 2] - db[i + 2]) >= 40
		for y in range(2, a.get_height() - 2, 3):
			for x in range(2, a.get_width() - 2, 3):
				var i := y * row + x * 3; all += 1
				if not (its.call(i) and its.call(i - 6) and its.call(i + 6) and its.call(i - row * 2) and its.call(i + row * 2)): continue
				sky += 1; var d := maxi(maxi(absi(da[i] - db[i]), absi(da[i + 1] - db[i + 1])), absi(da[i + 2] - db[i + 2]))
				if d > 3: off += 1
				worst = maxi(worst, d)
		seen.push_back([Store.STAGE_TAG[q[0]], str(q[1]), snappedf(float(sky) / all, 0.01), snappedf(float(off) / maxi(sky, 1), 0.0001), worst])
	check("1.99.1: the sky is behind everything, from the edge of a wide map as from its middle: none of it takes the fog, the shade or a shadow (3-1 from a corner and from its middle, 6-A, 6-2 and stage 1 from their edges, 2-1 and 2-N from up on the wall, 2-2 looking up from its street), and from 3-1's corner the hills across it stand under it",
		seen.size() == SKY_VIEWS.size() and seen.all(func(v): return float(v[2]) > 0.05 and float(v[3]) <= 0.0005) and float(over.get("across", 0.0)) > 0.6, [RenderingServer.get_current_rendering_method(), over, seen])
	main.to_menu(); await _frames(2)

## [pixels the smoke made bluer than grey smoke can, pixels it changed, lamp pixels] between a picture with the smoke (a) and
## without (b), in the middle of the screen where the gun's smoke and the hits are: bluer is the blue above the brighter of red
## and green (0..255), over what it was without the smoke (at least 3) by more than 20 (the hits' puffs are a touch blue: 8 at
## most). A lamp pixel is not judged: one whose blue was full (255) and more than 10 over its red and green without the smoke,
## a blue light past white such as 4-1's ceiling strip. The picture under it holds more blue than the screen shows, so grey
## smoke takes its red and green down and leaves its blue at 255 (a deeper blue, as Forward+ mixes; the compatibility renderer
## mixes after the screen's limit). The check's first full run (1.78.0) found 483 and 1,074 such pixels on the strip, and
## none bluer anywhere else; white (255, 255, 255) and a warm lit wall are still judged
func _bluer(a: Image, b: Image) -> Array:
	a.convert(Image.FORMAT_RGB8); b.convert(Image.FORMAT_RGB8)
	var w := a.get_width(); var h := a.get_height(); var da := a.get_data(); var db := b.get_data(); var n := 0; var ch := 0; var lamp := 0
	for y in range(int(h * 0.08), int(h * 0.78)):
		for x in range(int(w * 0.3), int(w * 0.7)):
			var o := (y * w + x) * 3
			var ar := da[o]; var ag := da[o + 1]; var ab := da[o + 2]; var br := db[o]; var bg := db[o + 1]; var bb := db[o + 2]
			if absi(ar - br) + absi(ag - bg) + absi(ab - bb) <= 6: continue
			ch += 1
			if bb == 255 and bb - maxi(br, bg) > 10: lamp += 1; continue
			if ab - maxi(ar, ag) > maxi(bb - maxi(br, bg), 3) + 20: n += 1
	return [n, ch, lamp]

## 1.93.0 (the owner's C-1: "기록에 가장 적게 쓴 코인으로 하고 코인이 같으면 빨리깬 순으로") in the whole game on a computer: stage 1 cleared three
## times over, each clear the game's own (its helicopter scene skipped with a key, then the result sheet): with a coin used, without
## one but slower, and without one and faster: each goes in its place, that clear marked. 메인 메뉴 clicked; the stage's 최고 기록
## clicked opens its records, Esc closes them; a long list (6-B's battles) is walked by the Down key, the list following it
func _records_check() -> void:
	var ui = main.ui; var keep: Dictionary = Store.save.duplicate(true); var dev = Store.settings.dev; var god = Store.settings.god
	Store.settings.dev = false; Store.settings.god = false; Store.save.rec = {}; Store.save.best = {}; Store.save.cleared = []; Store.save.coin = {"d0": Store.COIN_EPOCH, "use": {}}; Store.fix_save()
	var said := func(box: Node) -> Array: return box.find_children("*", "PanelContainer", true, false).map(func(r): return " ".join(r.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)))
	var runs: Array = []; var bad: Array = []
	for q: Array in [[1, 180.6], [0, 300.2], [0, 240.0]]:
		main.command("start 1"); await _frames(2); main.player.invuln = 1e9
		main.game.conts = q[0]; main.game.stats.time = q[1]; main.game.finish(); main.game._result_t = 0.05   # (its 1.7 s take many times that here, drawn by the processor)
		for i in 400:
			if main.state == "cutscene": break
			await _frames(1)
		var flown: bool = main.state == "cutscene"; await _frames(4)
		for i in 60:
			if main.state == "gameover": break
			await _key(KEY_SPACE)
		await _wait(1.3)
		runs.push_back([flown, main.state, ui.cur, said.call(ui.ov.recs)]); bad.append_array(ui.audit())
		if not (ui.ov.recs as Node).find_children("*", "PanelContainer", true, false).all(func(r): return (r as Control).modulate.a > 0.99): bad.push_back("rows not in")
	var day: String = ui._rec_day(Store.today())
	check("1.93.0 (the owner's: a stage's records by the fewest coins, and of as many by the fastest), in the whole game: stage 1 cleared with a coin in 3:00, then without one in 5:00, then without one in 4:00, each clear the game's own with its helicopter scene and its result sheet: each in its place (the slower one without a coin over the faster one with it), marked 이번, a record beaten 이번 · 새 기록; the rows all there a moment later, nothing off the screen, squeezed or on another",
		runs == [[true, "gameover", "over", ["1위 1개 3:00 이번"]], [true, "gameover", "over", ["1위 0개 5:00 이번 · 새 기록", "2위 1개 3:00 " + day]], [true, "gameover", "over", ["1위 0개 4:00 이번 · 새 기록", "2위 0개 5:00 " + day, "3위 1개 3:00 " + day]]] and bad.is_empty(), [runs, bad])
	await _click(_named(ui.screens.over, "메인 메뉴")); await _wait(0.4)
	var menu_ := [ui.cur, ui.sel, ui.d_best.text]
	await _click(ui.d_rec); await _wait(0.5); var opened := [ui.cur, said.call(ui.rc_body)]; var issues: Array = ui.audit()
	await _esc(); await _wait(0.3); var closed: String = ui.cur
	for r: String in Races.ORDER: Store.save.rec["t16p" + r] = "0,900,1;0,950,2;0,1000,3;0,1001,3;0,1002,3"; Store.save.best["t16p" + r] = 900
	Store.save.cleared = Array(Store.playable()); Store.fix_save(); ui.sel = 16; ui.show_screen("menu"); await _wait(0.3)
	await _click(ui.d_rec); await _wait(0.4)
	var sc := (ui.rc_body as Control).get_parent() as ScrollContainer; var at0 := sc.scroll_vertical
	for i in 24: await _key(KEY_TAB)
	await _frames(2); var who := get_viewport().gui_get_focus_owner(); var last: Array = ui.rc_body.find_children("*", "PanelContainer", true, false)
	var walked: Array = [who != null and last.has(who), sc.scroll_vertical > at0 + 100, who != null and sc.get_global_rect().grow(1.0).encloses(who.get_global_rect())]
	await _esc(); await _wait(0.3)
	check("1.93.0: 메인 메뉴 clicked on the result sheet, the stage's 최고 기록 (코인 0개 · 4:00) clicked there opens its records in the same order, nothing off the screen, squeezed or on another, Esc closes them; a long list of them walked with the keyboard, the list following to keep the row in sight",
		menu_ == ["menu", 1, "코인 0개 · 4:00"] and opened == ["records", ["1위 0개 4:00 " + day, "2위 0개 5:00 " + day, "3위 1개 3:00 " + day]] and issues.is_empty() and closed == "menu" and walked == [true, true, true] and ui.cur == "menu", [menu_, opened, issues, closed, walked, ui.cur])
	Store.save = keep; Store.settings.dev = dev; Store.settings.god = god; Store.persist(); ui.sel = 1; ui.refresh_menu(); await _frames(2)

## the share of a part of the screen (0 .. 1 each way) that differs between two pictures
func _apart(a: Image, b: Image, part: Rect2) -> float:
	var W := a.get_width(); var H := a.get_height(); var n := 0; var hit := 0
	for y in range(int(part.position.y * H), int(part.end.y * H), 3):
		for x in range(int(part.position.x * W), int(part.end.x * W), 3):
			n += 1; var p := a.get_pixel(x, y); var q := b.get_pixel(x, y)
			if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.08: hit += 1
	return snappedf(float(hit) / maxf(1.0, n), 0.0001)
## the same of what was not so in another picture of the place (1.107.0: stage 4's walls are gold, as bright and warm as a fire before them)
func _share_new(a: Image, b: Image, part: Rect2, is_it: Callable) -> float:
	var W := a.get_width(); var H := a.get_height(); var n := 0; var hit := 0
	for y in range(int(part.position.y * H), int(part.end.y * H), 2):
		for x in range(int(part.position.x * W), int(part.end.x * W), 2):
			n += 1; if is_it.call(a.get_pixel(x, y)) and not is_it.call(b.get_pixel(x, y)): hit += 1
	return snappedf(float(hit) / maxf(1.0, n), 0.0001)
func _picture() -> Image: return get_viewport().get_texture().get_image()
## a click at a point of the screen
func _click_at(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = at; e.global_position = at
		get_viewport().push_input(e, true); await _frames()

## 1.95.0 (the owner's: "지금 게임이 1인칭인데 3인칭으로도 바꿀수있게하고, 주인공 캐릭터 3d 모델도 남자,여자 2개"), in the whole game on
## a computer's screen. H on the keyboard in stage 1: the picture is the camera's behind you, him and then her in it to the left
## of the crosshair with the gun in hand, and nothing of either on what you aim at, held at the hip or aimed; H again: your own
## eye's picture, with no hero. The 메인메뉴's 주인공 by the mouse: the two standing side by side, a click on her picks her (she
## steps forward), a drag turns them and picks nobody, the buttons under them pick him and 3인칭, 완료 closes. Stage 5 cleared
## in 3인칭: the hero seen from the front in the room beside the result sheet
func _view3_check() -> void:
	var ui = main.ui; var v: View3 = main.v3; var keep: Dictionary = Store.save.duplicate(true); var set_: Dictionary = Store.settings.duplicate(true); var pl = main.player
	Store.settings.dev = true; Store.settings.god = true; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]; Store.settings.view3 = false; Store.settings.hero = "man"; main.apply_settings()
	main.command("start 1"); await _wait(0.6); pl.invuln = 1e9; pl.pos = Vector3(0, 0, 60); pl.vel = Vector3.ZERO; pl.yaw = 0.0; pl.pitch = 0.03; main.guns.switch_to("rifle"); await _wait(0.5)
	var seen: Array = []; var free: Array = []; var none: Array = [main.vcam == main.cam, v.hero != null and not v.hero.visible]
	for kd: String in HeroArt.KINDS:
		Store.settings.hero = kd; main.apply_settings()
		if not v.on: await _key(KEY_H)
		await _until(func() -> bool: return v.k >= 1.0, 6.0); await _wait(0.4)
		for aimed: bool in [false, true]:
			main.guns.ads_held = aimed; await _wait(0.9); pl.yaw = 0.0; pl.pitch = 0.03; await _frames(3); main.hold = true; await _frames(3)
			var a := _picture(); v.hero.visible = false; main.view.visible = false; await _frames(3); var b := _picture(); v.hero.visible = true; main.view.visible = true; main.hold = false
			free.push_back(snappedf(_differs(a, b), 0.001)); seen.push_back([main.vcam == v.cam, v.hero.kind, _apart(a, b, Rect2(0.2, 0.1, 0.29, 0.9)), _apart(a, b, Rect2(0.6, 0.0, 0.4, 0.75))])
		main.guns.ads_held = false; await _wait(0.4)
	await _key(KEY_H); await _until(func() -> bool: return v.k <= 0.0, 6.0); await _frames(3); var back: Array = [Store.settings.view3, main.vcam == main.cam, v.hero.visible]
	check("1.95.0 (the owner's: 3인칭 as well): H on the keyboard in stage 1 and the picture is from behind you, him and her in it to the left of the crosshair with the rifle, on nothing you aim at (the middle of the screen the same with the hero as without, at the hip and aimed) and nowhere on the right of the screen above the ground; H again, your own eye's picture with no hero in it",
		none == [true, true] and seen.size() == 4 and seen[0][1] == "man" and seen[2][1] == "woman" and seen.all(func(q): return q[0] and float(q[2]) > 0.08 and float(q[3]) < 0.002) and free.all(func(q): return q <= 0.01) and back == [false, true, false], [none, seen, free, back])
	Store.settings.hero = "man"; main.apply_settings()
	main.to_menu(); ui.sel = 1; ui.refresh_menu(); await _wait(0.4); await _click(ui.rail_btns[8]); await _until(func() -> bool: return ui.cur == "hero" and ui.hero_pic.men.size() == 2, 6.0); await _wait(0.8)
	var P: HeroStage = ui.hero_pic; var r := P.get_global_rect(); var W: Vector2 = ui.size; var part := func(x0: float, x1: float) -> Rect2: return Rect2((r.position.x + r.size.x * x0) / W.x, r.position.y / W.y, r.size.x * (x1 - x0) / W.x, r.size.y / W.y)
	var on := func() -> Array: return ui.hero_two.find_children("*", "Button", true, false).filter(func(b): return bool(b.get_meta("on", false))).map(func(b): return (b as Button).text)
	var first: Array = [ui.cur, P.kind, on.call()]; var issues: Array = ui.audit(); var a1 := _picture()
	for kd: String in P.men: (P.men[kd] as Hero).visible = false
	await _frames(3); var b1 := _picture()
	for kd: String in P.men: (P.men[kd] as Hero).visible = true
	var both: Array = [_apart(a1, b1, part.call(0.1, 0.5)), _apart(a1, b1, part.call(0.5, 0.9))]
	await _click_at(r.position + r.size * Vector2(0.72, 0.55)); await _until(func() -> bool: return absf((P.men.woman as Hero).at.z - HeroStage.FRONT) < 0.02 and absf((P.men.man as Hero).at.z - HeroStage.BACK) < 0.02, 12.0)
	var her: Array = [str(Store.settings.hero), P.kind, on.call(), absf((P.men.woman as Hero).at.z - HeroStage.FRONT) < 0.02, absf((P.men.man as Hero).at.z - HeroStage.BACK) < 0.02]
	var from := r.position + r.size * Vector2(0.3, 0.6); var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = from; e.global_position = from; get_viewport().push_input(e, true); await _frames()
	for i in 10:
		var mo := InputEventMouseMotion.new(); mo.button_mask = MOUSE_BUTTON_MASK_LEFT; mo.position = from + Vector2(18.0 * (i + 1), 0); mo.global_position = mo.position; mo.relative = Vector2(18.0, 0); get_viewport().push_input(mo, true); await _frames(1)
	var turned := P.turn; var up_ := InputEventMouseButton.new(); up_.button_index = MOUSE_BUTTON_LEFT; up_.pressed = false; up_.position = from + Vector2(180, 0); up_.global_position = up_.position; get_viewport().push_input(up_, true); await _frames(3)
	var after: String = P.kind
	await _click(_named(ui.screens.hero, "남자")); await _click(_named(ui.screens.hero, "3인칭")); await _wait(0.3); var by_btn: Array = [str(Store.settings.hero), P.kind, bool(Store.settings.view3), v.on, on.call()]
	await _click(_named(ui.screens.hero, "완료")); await _wait(0.3)
	check("1.95.0 (the owner's: \"주인공 캐릭터 3d 모델도 남자,여자 2개\"): the 메인메뉴's 주인공 by the mouse shows the two side by side, nothing off the screen, squeezed or on another; a click on her picks her, she a step forward and he back; a drag turns them round and picks nobody; 남자 and 3인칭 under them clicked are what is chosen; 완료 back to the 메인메뉴",
		first == ["hero", "man", ["남자", "1인칭"]] and issues.is_empty() and float(both[0]) > 0.08 and float(both[1]) > 0.08 and her == ["woman", "woman", ["여자", "1인칭"], true, true] and turned > 1.5 and after == "woman" and by_btn == ["man", "man", true, true, ["남자", "3인칭"]] and ui.cur == "menu",
		[first, issues, both, her, turned, after, by_btn, ui.cur])
	var beside: Array = []
	for kd: String in HeroArt.KINDS:
		Store.settings.hero = kd; Store.settings.view3 = true; main.apply_settings()
		main.command("start 9"); await _frames(4); pl.invuln = 1e9; await _until(func() -> bool: return pl.grounded and not pl.chute, 20.0); await _wait(0.5); main.game.stats.time = 200.0; main.game.finish(); main.game.enemies.clear(); main.game._result_t = 0.05   # (no toy is left once the stage is won: one of those left alive here drove before the camera now and then and hid her, 1.107.0)
		await _until(func() -> bool: return main.state == "gameover", 12.0); await _wait(2.4)
		var sheet: Rect2 = (ui.screens.over.get_meta("panel") as Control).get_global_rect(); var h: Hero = v.hero; var is_: Array = [main.state, main.game.result, main.vcam == v.cam, h.kind]
		var head := v.cam.unproject_position(h.at + Vector3(0, 1.8, 0)); var feet := v.cam.unproject_position(h.at); main.set_process(false); await _frames(2)
		var a2 := _picture(); h.visible = false; await _frames(3); var b2 := _picture(); h.visible = true; main.set_process(true)
		beside.push_back([is_, snappedf(head.x / W.x, 0.001), snappedf(sheet.position.x / W.x, 0.001), snappedf(head.y / W.y, 0.001), snappedf(feet.y / W.y, 0.001), _apart(a2, b2, Rect2(0, 0, sheet.position.x / W.x, 1))])
		main.to_menu(); await _wait(0.2)
	check("1.95.0: stage 5 cleared in 3인칭 (no helicopter comes there), the hero stands behind the result sheet, him or her, whole and big in the room to its left, seen from the front", [0, 1].all(func(i): return beside[i][0] == ["gameover", "clear", true, HeroArt.KINDS[i]] and beside[i][1] > 0.0 and beside[i][1] < beside[i][2] and beside[i][3] > 0.0 and beside[i][4] < 1.0 and beside[i][4] - beside[i][3] > 0.4 and beside[i][5] > 0.15), beside)
	Store.save = keep; Store.settings = set_; Store.persist(); Store.persist_settings(); main.apply_settings(); ui.sel = 1; ui.refresh_menu(); await _frames(2)

## (1.100.0) stage 4's 드론 A drawn for real (DroneArt, DroneBoom), on whichever renderer this runs with: one of them hung before you
## in 4-1's corridor, the clock held; its body, the blur of its blades, its red lens; then shot in the camera and looked at as it goes up
func _drone_check() -> void:
	main.command("start 4"); await _frames(4); main.set_process(false); main.view.visible = false; main.ui.visible = false; var en = main.enemies; var cam: Camera3D = main.cam; var d = null; var DT := 1.0 / 60.0
	for e in en.list:
		if e.type == "droneA" and d == null: d = e
		e.g.visible = e == d; e.bar.visible = false
	var at := Vector3(-41.4, 2.5, 12.0); d.pos = at; d.yaw = 0.35; d.alert = true; d.los = true; d.dist = 2.4; d.g.position = at; d.g.rotation = Vector3(0, 0.35, 0); cam.fov = 50.0; cam.position = at + Vector3(0.5, -0.55, 2.3); cam.look_at(at)
	var r = d.art
	for i in 40: r.sync(DT, cam.global_transform)
	await _frames(3); var whole := _picture(); r.disc.visible = false; await _frames(3); var bare := _picture(); r.mi.visible = false; await _frames(3); var none := _picture(); r.mi.visible = true; r.disc.visible = true
	var mid := Rect2(0.3, 0.3, 0.4, 0.45); var all := Rect2(0, 0, 1, 1); var lens := cam.unproject_position(r.tilt.global_transform * DroneArt.NOSE) / Vector2(get_viewport().get_visible_rect().size); var eye := Rect2(lens - Vector2(0.02, 0.035), Vector2(0.04, 0.07))
	var look := [_apart(bare, none, mid), _mean(whole, bare, all).length(), _share(bare, eye, func(c: Color) -> bool: return c.r > 0.5 and c.r > c.g * 1.8 and c.r > c.b * 1.8)]
	en.damage(d, 30.0, at, (at - cam.position).normalized(), true); var t := 0.0; var pics := {}
	for until: float in [0.05, 0.35, 1.3, 5.2]:
		while t < until: t += DT; en.update_dying(DT); en.robots.tick(DT); main.fx.update(DT)
		await _frames(3); pics[until] = _picture()
	var hot := func(c: Color) -> bool: return c.r > 0.75 and c.r > c.b * 1.15 and c.r >= c.g
	var wall := Rect2(0.02, 0.5, 0.1, 0.4)   # (the wall to the left, out of the fire's reach: what its light does)
	var fire := [_share_new(pics[0.05], none, mid, func(c: Color) -> bool: return c.r + c.g + c.b > 2.5), _share_new(pics[0.35], none, mid, hot), _share_new(pics[1.3], none, mid, hot)]; var lit := _mean(pics[0.05], none, wall); var left := [_apart(pics[1.3], none, all), _apart(pics[5.2], none, all)]
	check("stage 4's drone (1.100.0) as it is drawn (%s): its body stands before you, the blades' blur over it, the lens in its nose red" % RenderingServer.get_current_rendering_method(), float(look[0]) > 0.05 and float(look[1]) > 0.0004 and float(look[2]) > 0.01, look)
	check("...and as it goes up: a white flash and its light on the walls, a third of a second on a ball of fire, a second later smoke and pieces; five seconds on nothing of it is left in the air", float(fire[0]) > 0.1 and float(fire[1]) > 0.12 and float(fire[2]) < 0.01 and lit.x > 0.03 and float(left[0]) > 0.01 and float(left[1]) < 0.002, [fire, lit, left])
	main.set_process(true); main.view.visible = true; main.ui.visible = true; main.to_menu(); await _frames(2)
## 1.102.0 stage 4-2's queen bee as she is drawn, in the whole game, by the renderer it is run with (the owner's: "최고화질3d모델로 … 동영상은 꿀을 먹는 스킬, 창으로 돌진하는
## 스킬이야"): herself, her fur and her wings; the light she gathers, her burst and the fire she flies on; the honey over the hive's brim, its thread from her lips and the
## green of its strength; and nothing of her left in the air once she is down and gone
func _queen_check() -> void:
	main.command("start 14"); await _frames(4); main.set_process(false); main.view.visible = false; main.ui.visible = false; var hud_: bool = main.hud.visible; main.hud.visible = false
	var en = main.enemies; var cam: Camera3D = main.cam; var q = main.game.mid; var DT := 1.0 / 60.0; var told_: Callable = en.on_kill; en.on_kill = Callable()
	for e in en.list: e.g.visible = e == q; e.bar.visible = false
	var at := Vector3(74.0, 9.5, -65.0); q.pos = at; q.yaw = -PI / 2.0; q.sealed = false; q.alert = true; q.los = true; q.dist = 5.0; q.g.position = at; q.g.rotation = Vector3(0, q.yaw, 0)
	var eye := at + Vector3(-5.2, -0.35, 0.36); cam.fov = 45.0; cam.position = eye; cam.look_at(at + Vector3(0, -0.15, 0)); var r = q.art; var fx = r.fx
	var pic := func() -> Image: await _frames(3); return _picture()
	# (her clock led from one moment of a way of hers to another, as the fight leads it; the camera with her as she flies)
	var lead := func(way: String, from: float, to: float) -> void:
		var t := from
		while t < to - 0.001:
			t += DT; q.k.dash = {"mode": "go", "at": at + Vector3(-20, 0, 0), "v": Vector3(-1, 0, 0), "hit": false}
			match way:
				"": q.k.mode = "move"
				"charge": q.k.mode = "wind" if t < 3.0 else "go"; q.k.t = t - 1.7 if t < 3.0 else t - 3.0; if t >= 3.0: q.pos.x -= 20.0 * DT; cam.position.x -= 20.0 * DT
				"honey": q.k.mode = "honey"; q.k.t = t; q.k.buff_t = 10.0
			q.g.position = q.pos; r.sync(DT, cam.global_transform); en.robots.tick(DT); main.fx.update(DT)
	var with_and_without := func(n: Node3D) -> Array: var a: Image = await pic.call(); n.visible = false; var b: Image = await pic.call(); n.visible = true; return [a, b]
	var all := Rect2(0, 0, 1, 1); var mid := Rect2(0.3, 0.1, 0.4, 0.8)
	lead.call("", 0.0, 1.0); var whole: Image = await pic.call(); r.hair.visible = false; var shorn: Image = await pic.call()
	for w in r.wings: w.visible = false
	var bare: Image = await pic.call(); r.mi.visible = false; var none: Image = await pic.call(); r.mi.visible = true; r.hair.visible = true
	for w in r.wings: w.visible = true
	var yellow := func(c: Color) -> bool: return c.r > 0.5 and c.g > 0.35 and c.b < c.g * 0.6
	var bands := 0; var was := ""; var tail := cam.unproject_position(r.out_at(QueenArt.ABD1, QueenArt.Rig.ABD - QueenArt.rest[QueenArt.ABD1]))   # (down the middle of her abdomen: yellow, black, yellow...)
	for y in range(int(tail.y - 90.0), int(tail.y + 90.0), 2):
		var c := whole.get_pixel(int(tail.x), y); var k: String = "yellow" if yellow.call(c) else ("black" if c.r + c.g + c.b < 0.45 and none.get_pixel(int(tail.x), y) != c else ""); if k != "" and k != was: bands += 1; was = k
	var look := [_apart(whole, none, mid), _apart(whole, shorn, mid), _apart(shorn, bare, all), _share(whole, mid, yellow), _share(whole, mid, func(c: Color) -> bool: return minf(c.r, minf(c.g, c.b)) > 0.75), bands]
	var gold := func(c: Color) -> bool: return c.r > 0.8 and c.g > 0.5 and c.b < c.r * 0.8
	var hot := func(c: Color) -> bool: return c.r > 0.8 and c.g > 0.45 and c.r > c.b * 1.2   # (0.9 before 1.121.0: by that half of what was counted was her own yellow, a little lighter in the fire's light; the whiter light on her since then has it there without any fire. The fire itself is what it was, 0.31 % of the picture then and now)
	var L := {}
	lead.call("charge", 0.0, 2.2); var a: Array = await with_and_without.call(fx); L.gather = [_apart(a[0], a[1], all), _share_new(a[0], a[1], all, gold)]
	lead.call("charge", 2.2, 2.55); a = await with_and_without.call(fx); L.burst = [_apart(a[0], a[1], all), _mean(a[0], a[1], all).snappedf(0.0001)]
	lead.call("charge", 2.55, 3.3); a = await with_and_without.call(fx); L.fly = [_apart(a[0], a[1], all), _share_new(a[0], a[1], all, hot)]   # (what the fire turned hot, 1.107.0: the wall behind her is gold itself since then, and what it took from the wall was counted against it)
	q.pos = at; cam.position = at + Vector3(-2.9, 0.35, 0.2); lead.call("", 0.0, 2.5)   # (nearer, for the honey)
	lead.call("honey", 0.0, 1.5); a = await with_and_without.call(fx.pot); L.pot = _apart(a[0], a[1], mid)
	lead.call("honey", 1.5, 2.8); a = await with_and_without.call(fx.thread); L.thread = _apart(a[0], a[1], mid); a = await with_and_without.call(fx.petals); L.petals = _apart(a[0], a[1], all)
	# (the green of its strength by itself: her own pixels with it and without it. While this was first made the petals, the gold dust and the honey's amber stood in the one picture and not in the other, and how green that came out hung on how much of them there was)
	lead.call("honey", 2.8, 5.0); fx.visible = false; var strong: Image = await pic.call(); r.aura(0.0); var weak: Image = await pic.call(); q.g.visible = false; var hall: Image = await pic.call(); q.g.visible = true; fx.visible = true; L.green = _mean(strong, weak, mid, hall, 0.9).snappedf(0.0001)   # (where there is room for it, 1.107.0: in the golden hall more of her yellow is as green as a pixel gets, and only its blue rose)
	q.k.buff_t = 0.0; cam.position = eye; lead.call("", 0.0, 2.5); en.damage(q, 1e7, at, Vector3(1, 0, 0), false); var t2 := 0.0; var pics := []
	for until: float in [0.3, 5.2]:
		while t2 < until: t2 += DT; en.update_dying(DT); en.robots.tick(DT); main.fx.update(DT)
		pics.push_back(await pic.call())
	var left := [_apart(pics[0], none, all), _apart(pics[1], none, all)]; var g: Vector3 = L.green
	check("stage 4-2's queen bee (1.102.0) as she is drawn (%s): she stands before you in yellow and black, her abdomen banded, her gloves white, fur on her and four wings behind her" % RenderingServer.get_current_rendering_method(),
		float(look[0]) > 0.2 and float(look[1]) > 0.06 and float(look[2]) > 0.005 and float(look[3]) > 0.06 and float(look[4]) > 0.01 and int(look[5]) >= 4, look)
	check("...her charge: gold about her as she gathers, a burst that lights the whole hall, fire as she flies; her honey: over the hive's brim, a thread of it from her lips, petals, her fur green with its strength; shot down she falls before your eyes, and five seconds on nothing of her is left",
		float(L.gather[0]) > 0.02 and float(L.gather[1]) > 0.002 and float(L.burst[0]) > 0.12 and (L.burst[1] as Vector3).x > 0.03 and float(L.fly[0]) > 0.02 and float(L.fly[1]) > 0.002
		and float(L.pot) > 0.002 and float(L.thread) > 0.0003 and float(L.petals) > 0.0015 and g.y > 0.02 and g.y > g.x * 1.25 and g.y > g.z * 1.25 and float(left[0]) > 0.03 and float(left[1]) < 0.002, [L, left])
	en.on_kill = told_; main.hud.visible = hud_; main.set_process(true); main.view.visible = true; main.ui.visible = true; main.to_menu(); await _frames(2)

## 1.104.0 the green line round the animals you have tamed as it is drawn, in the whole game, by the renderer it is run with (the owner's: "길들여진 동물은 초록색
## 테두리로 알아볼수있게 표시해줘."): whole and green round yours, though another of yours stands behind it, none round a wild one; not through a wall; seen from far off;
## and none while you ride
func _tame_check() -> void:
	var gfx := str(Store.settings.gfx); main.command("gfx good")   # (one quality held: left to itself the picture starts at the least of them on a machine that draws without a graphics card, 1.105.0, and there an eighth of the line is too thin to be read as green)
	main.command("start 7"); await _frames(4); main.set_process(false); main.view.visible = false; main.ui.visible = false; var hud_: bool = main.hud.visible; main.hud.visible = false
	var en = main.enemies; var T: TameLine = main.world.tame; var cam: Camera3D = main.cam; var eye := Vector3(0, 1.62, 20.0); var who := {}; var W := 0; var H := 0
	for e in en.list:
		var k: String = "wild" if e.type == "zebra" and who.has("zebra") else str(e.type)
		if k in ["zebra", "wild", "elephant", "giraffe"] and not who.has(k): who[k] = e
		e.g.visible = false; e.bar.visible = false
	cam.fov = 75.0; cam.position = eye; cam.look_at(eye + Vector3(0, 0, -14.0))
	var put := func(k: String, x: float, z: float, yaw: float) -> void:
		var e = who[k]; e.pos = Vector3(x, main.world.ground_y(x, z) if main.world.has_method("ground_y") else 0.0, z); e.yaw = yaw; e.g.position = e.pos; e.g.rotation = Vector3(0, yaw, 0); e.g.visible = true
		if e.art != null: e.art.last = e.pos; e.art._afresh(); for i in 20: e.art.sync(1.0 / 60.0, cam.global_transform)
	var green := func(c: Color) -> bool: return c.g > 0.5 and c.g > c.r * 1.7 and c.g > c.b * 1.9
	var all := Rect2(0, 0, 1, 1)
	put.call("zebra", -3.0, 11.0, 4.0); put.call("wild", 3.0, 10.0, 4.8); await _frames(3); var bare := _picture(); W = bare.get_width(); H = bare.get_height(); var none := [_share(bare, all, green), T.drawn]
	who.zebra.tamed = true; who.zebra.art.sync(1.0 / 60.0, cam.global_transform); await _until(func() -> bool: return T._ones.has(who.zebra) and T._ones[who.zebra].k == 1.0); await _frames(2)
	# each point just beside the animal, by the line's own small picture: is it green in the finished one
	var pic := _picture(); var m: Image = T.vp.get_texture().get_image(); var rim := []; var sum := Vector3.ZERO; var own := who.zebra.pos.distance_to(eye) as float; var off := 0.0
	for y in m.get_height():
		for x in m.get_width():
			var c := m.get_pixel(x, y); var b := roundi(c.b * 255.0)
			if b == 136: off = maxf(off, absf((roundi(c.r * 255.0) * 256.0 + roundi(c.g * 255.0)) / 65535.0 * World.FAR - own))
			if b == 0 or b == 136 or absi(b / 16 - 8) + absi(b % 16 - 8) > 1: continue
			rim.push_back(Vector2i(roundi((x + 0.5) * W / m.get_width() - 0.5), roundi((y + 0.5) * H / m.get_height() - 0.5)))
	var ring := func(p: Image) -> float:
		var n := 0
		for q: Vector2i in rim: if green.call(p.get_pixelv(q)): n += 1
		return snappedf(float(n) / maxf(1.0, rim.size()), 0.001)
	for q: Vector2i in rim: var c := pic.get_pixelv(q); if green.call(c): sum += Vector3(c.r, c.g, c.b)
	var tint: Vector3 = sum / maxf(1.0, rim.size() * float(ring.call(pic))); var right := Rect2(0.55, 0.0, 0.45, 1.0); var one := [ring.call(pic), rim.size(), _share(pic, right, green), snappedf(off, 0.01), tint]
	# another of yours six metres behind it: its own line, and this one's as whole as before
	put.call("elephant", -3.6, 5.0, 4.3); who.elephant.tamed = true; await _until(func() -> bool: return T._ones.has(who.elephant) and T._ones[who.elephant].k == 1.0); await _frames(2); var two := _picture(); var both := [ring.call(two), _share(two, all, green), _share(pic, all, green), T.drawn]
	# a wall before the zebra: nothing of the line on it, the elephant's beside it as it was
	var wall := MeshInstance3D.new(); var bx := BoxMesh.new(); bx.size = Vector3(3.4, 2.1, 0.2); wall.mesh = bx; var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.albedo_color = Color(0.3, 0.3, 0.32); wall.material_override = mat
	main.world.add_child(wall); wall.position = Vector3(-2.4, 1.05, 13.0); await _frames(3); var hid := _picture(); var size := Vector2(get_viewport().get_visible_rect().size); var a := cam.unproject_position(Vector3(-4.1, 2.1, 13.1)) / size; var z := cam.unproject_position(Vector3(-0.7, 0.0, 13.1)) / size
	var on := Rect2(a + Vector2(0.004, 0.006), z - a - Vector2(0.008, 0.012)); var behind := [_share(hid, on, green), _share(two, on, green), _share(hid, all, green)]; wall.free()
	# far off, and as you ride it
	who.elephant.g.visible = false; who.elephant.alive = false; who.zebra.g.visible = false; cam.position = Vector3(0, 1.62, 60.0); put.call("giraffe", 2.0, 15.0, 4.2); who.giraffe.tamed = true; await _until(func() -> bool: return T.drawn == 1 and T._ones.has(who.giraffe) and T._ones[who.giraffe].k == 1.0); await _frames(2)
	var there := cam.unproject_position(who.giraffe.pos + Vector3(0, 2.6, 0)) / size; var far := _share(_picture(), Rect2(there - Vector2(0.03, 0.05), Vector2(0.06, 0.1)), green)
	who.giraffe.ridden = true; await _until(func() -> bool: return T.drawn == 0); await _frames(2); var ride := [_share(_picture(), all, green), T.drawn, T.vp.render_target_update_mode == SubViewport.UPDATE_DISABLED]
	check("the green line round a tamed animal (1.104.0) as it is drawn (%s): the whole way round yours, a true green, and none round the wild one beside it; what its small picture holds is how far off the animal is" % RenderingServer.get_current_rendering_method(),
		none == [0.0, 0] and float(one[0]) > 0.93 and int(one[1]) > 300 and float(one[2]) == 0.0 and off < 2.6 and tint.distance_to(TameLine.COL) < 0.08, [none, one])
	check("...with another of yours behind it, both have theirs, the nearer one's as whole as alone; none through a wall; it is seen on one 45 m off; and there is none while you ride",
		float(both[0]) > 0.93 and float(both[1]) > float(both[2]) * 1.4 and int(both[3]) == 2 and float(behind[0]) == 0.0 and float(behind[1]) > 0.02 and float(behind[2]) > 0.0002 and far > 0.03 and ride == [0.0, 0, true], [both, behind, far, ride])
	who.giraffe.ridden = false; main.set_process(true); main.view.visible = true; main.ui.visible = true; main.hud.visible = hud_; main.command("gfx " + gfx); main.to_menu(); await _frames(2)

## 1.107.0 stage 4's ship as it is drawn, in the whole game, by the renderer it is run with (the owner's, with a corridor of their own: "전체적으로 우주선 내부를 이런 테마로 바꿔.
## 스테이지4,4-1,4-2도"): in every part of it gold between dark ribs in warm light, nothing blown out and nothing left black; stars beyond its windows and a blue world beyond the control
## room's; a shot's flash on its walls, though their own light is a picture of it; at 낮음 the same room, plainer; and the gravity device wrecked, the hall dim and red
func _ship_check() -> void:
	var gfx := str(Store.settings.gfx); var hud_: bool = main.hud.visible; var cam: Camera3D = main.cam; var out := {}
	var stand := func(stage: int) -> void:
		main.command("start %d" % stage); await _frames(3); main.set_process(false); main.view.visible = false; main.ui.visible = false; main.hud.visible = false; for e in main.enemies.list: e.g.visible = false; e.bar.visible = false
		for n: Node3D in [main.laser, main.laser_body, main.beam_dot, main.laser_dot]: n.visible = false   # (the pointer of 응애's laser rifle, which the whole run leaves in your hands: seen from elsewhere its beam hung the length of the corridor)
		if main.cut != null and main.cut.has_method("skip"): main.cut.skip()
	var look := func(eye: Vector3, at: Vector3, fov := 74.0) -> Image: cam.fov = fov; cam.global_position = eye; cam.look_at(at); await _frames(4); cam.global_position = eye; cam.look_at(at); await _frames(2); return _picture()
	var gold := func(c: Color) -> bool: return c.r > 0.35 and c.g > c.r * 0.35 and c.g < c.r * 0.85 and c.b < c.r * 0.45
	var dark := func(c: Color) -> bool: return maxf(c.r, maxf(c.g, c.b)) < 0.16
	var white := func(c: Color) -> bool: return minf(c.r, minf(c.g, c.b)) > 0.93
	var blue := func(c: Color) -> bool: return c.b > 0.3 and c.b > c.r * 1.3
	var all := Rect2(0, 0, 1, 1)
	var tell := func(a: Image) -> Array:   # how bright; how much of it gold, dark, burnt out; how much redder than it is blue
		var v := Vector3.ZERO; var n := 0
		for y in range(0, a.get_height(), 4):
			for x in range(0, a.get_width(), 4): var c := a.get_pixel(x, y); v += Vector3(c.r, c.g, c.b); n += 1
		v /= n; return [snappedf((v.x + v.y + v.z) / 3.0, 0.001), _share(a, all, gold), _share(a, all, dark), _share(a, all, white), snappedf(v.x / maxf(v.z, 1e-3), 0.01)]
	main.command("gfx good"); await stand.call(4); var a: Image = await look.call(Vector3(-41.75, 1.62, 22.6), Vector3(-41.75, 1.9, 0.0)); out.corridor = tell.call(a)
	main.world.ship.door_open = 0.0; main.world.ship.closing = false; main.world.ship.anim_door(0.0); var back: Image = await look.call(Vector3(-41.75, 2.25, 17.0), Vector3(-41.75, 2.25, 25.0), 36.0); var door := Rect2(0.36, 0.2, 0.28, 0.6)   # (the airlock's door, looked back at)
	var lock := [_share(back, door, func(c: Color) -> bool: return c.r > 0.55 and c.g < c.r * 0.3 and c.b < c.r * 0.3), _share(back, door, gold), _share(back, door, dark)]
	var turn: Image = await look.call(Vector3(-41.75, 1.62, -55.0), Vector3(-36.0, 2.4, -69.0)); out.turn = tell.call(turn); var glass: Image = await look.call(Vector3(-43.6, 1.9, -65.0), Vector3(-47.0, 2.4, -65.0), 40.0)
	var stars := 0; var mid := Rect2(0.35, 0.3, 0.3, 0.4); var sky := _share(glass, mid, dark)
	for y in range(int(glass.get_height() * 0.3), int(glass.get_height() * 0.7)):
		for x in range(int(glass.get_width() * 0.35), int(glass.get_width() * 0.65)): var c := glass.get_pixel(x, y); stars += 1 if c.get_luminance() > 0.35 else 0
	# a flash by the wall: a light of the game's own kind, as a gun's or an explosion's
	var dim: Image = await look.call(Vector3(-41.75, 1.62, -8.0), Vector3(-46.5, 1.8, -8.0)); var fl := OmniLight3D.new(); fl.light_color = Color(1.0, 0.8, 0.5); fl.light_energy = 3.0; fl.omni_range = 7.0; fl.position = Vector3(-44.4, 1.8, -8.0); main.world.add_child(fl)
	var lit: Image = await look.call(Vector3(-41.75, 1.62, -8.0), Vector3(-46.5, 1.8, -8.0)); fl.queue_free(); var flash := _mean(lit, dim, Rect2(0.3, 0.3, 0.4, 0.4)).snappedf(0.001)
	# what is said under the crosshair, before that wall: as amber as it, so on a dark plate
	var room: Vector2 = main.hud.size; var words := "M 키로 작전 지도를 볼 수 있습니다"; var wide: float = main.hudd._w(main.f_mono, words, 12); var line := Rect2(0.5 - wide * 0.5 / room.x, 0.5 + 56.0 / room.y, wide / room.x, 20.0 / room.y)
	dim = await look.call(Vector3(-41.75, 1.62, 6.0), Vector3(-46.5, 1.2, 6.0)); main.hudd.hint(words, 9.0); main.hud.visible = true; main.hud.queue_redraw(); var said: Image = await look.call(Vector3(-41.75, 1.62, 6.0), Vector3(-46.5, 1.2, 6.0)); main.hud.visible = false; main.hudd.hint("", 0.0)
	var read := [_share(dim, line, func(c: Color) -> bool: return c.get_luminance() > 0.2), _share(said, line, func(c: Color) -> bool: return c.get_luminance() < 0.3), _share(said, line, func(c: Color) -> bool: return c.r > 0.75 and c.g > c.r * 0.5 and c.b < c.r * 0.5)]
	main.command("gfx low"); for i in 3: main.world.ship._look()
	var low: Image = await look.call(Vector3(-41.75, 1.62, 22.6), Vector3(-41.75, 1.9, 0.0)); out.low = tell.call(low); var part := _mean(a, low, all).snappedf(0.001); main.command("gfx good")
	await stand.call(14); a = await look.call(Vector3(60.5, 1.62, -65.0), Vector3(89.0, 5.0, -65.0)); out.control = tell.call(a); var world_ := _share(a, Rect2(0.3, 0.2, 0.4, 0.4), blue); a = await look.call(Vector3(71.5, 1.62, -87.5), Vector3(71.5, 2.0, -99.5)); out.passage = tell.call(a)
	await stand.call(15); a = await look.call(Vector3(71.5, 1.62, -102.5), Vector3(66.5, 4.0, -150.0)); out.hall = tell.call(a); var sh: Ship = main.world.ship
	# 응애's saucer over the hall, looked down on: its white hull, part by part of it (what is not there without it, and is pale)
	var disc := Node3D.new(); main.world.add_child(disc); MiteArt.saucer(disc); disc.position = Vector3(54.0, 9.0, -133.0); disc.visible = false; var hull := []
	for from: Vector3 in [Vector3(1.5, 6.5, 5.5), Vector3(5.0, 2.6, 7.5)]:
		var bare: Image = await look.call(disc.position + from, disc.position + Vector3(0, 0.6, 0)); disc.visible = true; var with_: Image = await look.call(disc.position + from, disc.position + Vector3(0, 0.6, 0)); disc.visible = false; var n := 0; var burnt := 0; var tone := 0.0
		for y in range(0, with_.get_height(), 3):
			for x in range(0, with_.get_width(), 3):
				var c := with_.get_pixel(x, y); var b := bare.get_pixel(x, y); var hi := maxf(c.r, maxf(c.g, c.b)); var lo := minf(c.r, minf(c.g, c.b))
				if lo > 0.4 and hi - lo < 0.24 and absf(c.r - b.r) + absf(c.g - b.g) + absf(c.b - b.b) > 0.15: n += 1; tone += (hi + lo) * 0.5; burnt += 1 if lo > 0.97 else 0
		hull.push_back([n, snappedf(tone / maxf(n, 1.0), 0.001), snappedf(burnt / maxf(n, 1.0), 0.001)])
	disc.queue_free(); sh.break_gravity(); main.player.zero_g = false
	for i in 300: sh.update(1.0 / 30.0, 1.0 + i / 30.0)
	sh.update(0.0, TAU * 0.75 / 5.5); var gone: Image = await look.call(Vector3(71.5, 1.62, -102.5), Vector3(66.5, 4.0, -150.0)); out.wrecked = tell.call(gone); sh.update(0.0, TAU * 0.25 / 5.5); var red: Image = await look.call(Vector3(71.5, 1.62, -102.5), Vector3(66.5, 4.0, -150.0)); out.alarm = tell.call(red); var beat := _mean(red, gone, all).snappedf(0.001)
	var ok := true
	for k: String in ["corridor", "turn", "low", "control", "passage", "hall"]: var q: Array = out[k]; ok = ok and q[0] > 0.10 and q[0] < 0.45 and q[1] > 0.18 and q[2] < 0.70 and q[3] < 0.07 and q[4] > 1.4
	check("stage 4's ship (1.107.0) as it is drawn (%s): the corridor and its turn, the control room, the passage and the main hall in gold and brown, warm, neither black nor burnt out; the airlock's door, looked back at, gold with its red name; stars in the corner's window, a blue world beyond the control room's" % RenderingServer.get_current_rendering_method(),
		ok and lock[0] > 0.015 and lock[1] > 0.25 and lock[2] < 0.6 and sky > 0.6 and stars > 12 and world_ > 0.03, [out, lock, sky, stars, world_])
	check("...a flash by its wall lights it up; at 낮음 the same corridor, as bright and as warm; the gravity device wrecked, the hall is dimmer, and goes red with each turn of the warning lights; what is said under the crosshair is amber on a dark plate, not on the gold",
		read[0] > 0.5 and read[1] > 0.55 and read[2] > 0.06 and flash.x > 0.05 and absf(part.x) < 0.04 and absf(part.y) < 0.04 and absf(part.z) < 0.04 and out.wrecked[0] < out.hall[0] * 0.9 and beat.x > 0.025 and beat.x > beat.y * 2.0 and beat.x > beat.z * 2.0, [read, flash, part, out.hall, out.wrecked, out.alarm, beat])
	check("4-3 (1.107.0, the owner's \"비행접시 흰 몸통도 번지지 않게 고쳐\"): the saucer's white hull keeps its shape in the hall's lamplight, light and shade on it, only its highlight burnt out, and is white, not grey", hull.all(func(q: Array) -> bool: return q[0] > 1500 and q[1] > 0.78 and q[1] < 0.88 and q[2] < 0.12), hull)
	main.command("gfx " + gfx); main.apply_settings(); main.hud.visible = hud_; main.set_process(true); main.view.visible = true; main.ui.visible = true; main.to_menu(); await _frames(2)

## 1.121.0 the ship does not dazzle, and who is in it stands out of it (the owner's: "지금 우주선 화면이 너무 눈부셔. 그래서 적이 잘 안보여. 개선해줘"), by the
## renderer it is run with, at 높음 (from there up what is bright has a haze round it). First its rooms with nobody in them, from where you walk in 4-1, 4-2 and
## 4-3: how much of the picture is near white, how much as bright as the screen gets in any colour (a strong orange dazzles as white does: that was 5 to 19 % of
## it), how light it is on the whole; and the same as the strongest of the guns goes off beside a wall (13 % of the picture as bright as it gets). Then its enemies,
## each at its place before what is behind it there, in three pictures: as it is, in one flat colour (where it is), without it (what is behind it): how many times as
## light it is as that (till then 6 the robot in the corridor and 2 on the hall's steps, 2 the drone, 0.6 응애's robot), and how far off that in colour on the average
func _ship_dazzle_check() -> void:
	var gfx := str(Store.settings.gfx); var hud_: bool = main.hud.visible; var cam: Camera3D = main.cam; var W: World = main.world; main.command("gfx good")
	var stand := func(stage: int) -> void:
		main.command("start %d" % stage); await _frames(3); main.set_process(false); main.view.visible = false; main.ui.visible = false; main.hud.visible = false; for e in main.enemies.list: e.g.visible = false; e.bar.visible = false
		if main.cut != null and main.cut.has_method("skip"): main.cut.skip()
		for n: Node3D in [main.laser, main.laser_body, main.beam_dot, main.laser_dot]: n.visible = false
	var look := func(eye: Vector3, at: Vector3, fov := 75.0) -> Image:
		cam.fov = fov; cam.global_position = eye; cam.look_at(at); W = main.world; W._lamp_t = 0.0
		for i in 12: W.update_world(1.0 / 30.0, 3.0, eye.x, eye.z)   # (the lamps nearest to you light who is there)
		await _frames(3); cam.global_position = eye; cam.look_at(at); await _frames(1); return _picture()
	var glare := func(a: Image) -> Array:   # near white; as bright as it gets in any colour (both in %); how light on the whole
		var n := 0; var white := 0; var loud := 0; var sum := 0.0
		for y in range(0, a.get_height(), 4):
			for x in range(0, a.get_width(), 4):
				var c := a.get_pixel(x, y); var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b; n += 1; sum += l; white += 1 if l > 0.92 else 0; loud += 1 if maxf(c.r, maxf(c.g, c.b)) > 0.85 else 0
		return [snappedf(white * 100.0 / n, 0.1), snappedf(loud * 100.0 / n, 0.1), snappedf(sum / n, 0.001)]
	var flat := StandardMaterial3D.new(); flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; flat.albedo_color = Color(1, 0, 1); flat.disable_fog = true
	var seen := func(e: Enemies.Foe, eye: Vector3, at: Vector3, fov: float) -> Array:   # at how many points it is seen; how many times as light as what is behind it; how far from that in colour
		e.g.visible = true; var it: Image = await look.call(eye, at, fov); var own := []; var st: Array[Node] = [e.g]
		while not st.is_empty():
			var q: Node = st.pop_back(); st.append_array(q.get_children())
			if q is GeometryInstance3D and not q is Label3D and not (q is MeshInstance3D and (q as MeshInstance3D).mesh is QuadMesh): own.push_back([q, (q as GeometryInstance3D).material_override]); (q as GeometryInstance3D).material_override = flat
		var where: Image = await look.call(eye, at, fov); for q: Array in own: (q[0] as GeometryInstance3D).material_override = q[1]
		e.g.visible = false; var none: Image = await look.call(eye, at, fov); var n := 0; var its := 0.0; var behind := 0.0; var off := 0.0
		for y in it.get_height():
			for x in it.get_width():
				var m := where.get_pixel(x, y); if m.r < 0.5 or m.b < 0.5 or m.g > 0.45: continue
				var c := it.get_pixel(x, y); var b := none.get_pixel(x, y); if b.r > 0.5 and b.b > 0.5 and b.g < 0.45: continue
				n += 1; its += c.srgb_to_linear().get_luminance(); behind += b.srgb_to_linear().get_luminance(); off += Vector3(c.r - b.r, c.g - b.g, c.b - b.b).length()
		var k := maxf(n, 1.0); return [n, snappedf((its / k + 0.004) / (behind / k + 0.004), 0.01), snappedf(off / k, 0.001)]
	var first := func(kind: String) -> Enemies.Foe:
		for e: Enemies.Foe in main.enemies.list: if e.type == kind: return e
		return null
	var put := func(e: Enemies.Foe, at: Vector3, yaw := 0.0) -> void: e.pos = at; e.yaw = yaw; e.lod = 99.0; e.g.position = at; e.g.rotation = Vector3(0, yaw, 0)
	var out := {}; var foes := {}
	await stand.call(4)
	for v: Array in [["leg", Vector3(-41.75, 1.62, 22.6), Vector3(-41.75, 1.9, 0.0)], ["wall", Vector3(-40.0, 1.62, -20.0), Vector3(-46.0, 2.2, -34.0)], ["east", Vector3(-30.0, 1.62, -65.0), Vector3(20.0, 2.0, -65.0)]]: out[v[0]] = glare.call(await look.call(v[1], v[2]))
	var most := 0.0; for k: String in Weapons.LIST: most = maxf(most, float(Weapons.LIST[k].get("flash", 0.0)))
	var fl: Light3D = main.flash_light; fl.position = Vector3(0.12, -0.10, -0.95); fl.light_color = Color(1, 0.8, 0.5); fl.light_energy = most * float(main.world.style.get("flash", 1.0)); out.shot = glare.call(await look.call(Vector3(-40.0, 1.62, -20.0), Vector3(-46.0, 2.2, -34.0))); main.guns.flash_t = 0.05; main._pose_gun(0.001); var own: float = fl.light_energy / (float(main.guns.w().flash) * main.flash_k); main.guns.flash_t = 0.0; fl.light_energy = 0.0   # (own: how much of its flash the gun in your hands has here)
	var e: Enemies.Foe = first.call("patrol"); put.call(e, Vector3(-41.2, 0.0, 4.0)); foes.patrol = await seen.call(e, Vector3(-41.75, 1.62, 22.6), Vector3(-41.2, 1.2, 4.0), 40.0)
	e = first.call("droneA"); put.call(e, Vector3(-42.6, 3.1, 6.0)); foes.drone = await seen.call(e, Vector3(-41.75, 1.62, 20.0), Vector3(-42.6, 3.0, 6.0), 40.0)
	await stand.call(14)
	for v: Array in [["bridge", Vector3(60.5, 1.62, -65.0), Vector3(89.0, 5.0, -65.0)], ["gallery", Vector3(86.0, 8.62, -48.0), Vector3(62.0, 3.0, -75.0)], ["stair", Vector3(76.0, 1.62, -65.0), Vector3(71.0, 3.0, -86.0)]]: out[v[0]] = glare.call(await look.call(v[1], v[2]))
	await stand.call(15)
	for v: Array in [["hall", Vector3(71.5, 1.62, -102.5), Vector3(66.5, 4.0, -150.0)], ["corner", Vector3(26.0, 1.62, -108.0), Vector3(75.0, 8.0, -170.0)], ["walk", Vector3(24.0, 1.62, -146.0), Vector3(23.0, 3.0, -120.0)]]: out[v[0]] = glare.call(await look.call(v[1], v[2]))
	e = first.call("patrol"); put.call(e, Vector3(33.0, 0.0, -128.0), -2.4); foes.hall = await seen.call(e, Vector3(24.0, 1.62, -106.0), Vector3(33.0, 1.1, -128.0), 40.0)
	e = first.call("mine"); put.call(e, Vector3(33.0, Phys.ground_at(33.0, 1.0, -128.0, 0.3), -128.0)); e.bs = "run"; main.enemies.robots._mine_legs(e, 0.03, 8.5); foes.mine = await seen.call(e, Vector3(33.0, Phys.ground_at(33.0, 1.0, -124.5, 0.3) + 1.62, -124.5), e.pos + Vector3(0, 0.1, 0), 60.0)   # (awake, and after you)
	e = main.game.boss; foes.mite = await seen.call(e, Vector3(66.5, 1.62, -108.0), Vector3(66.5, -4.0, -145.0), 60.0)
	check("the ship does not dazzle, drawn by %s (1.121.0, the owner's: \"지금 우주선 화면이 너무 눈부셔\"): from where you walk in 4-1, 4-2 and 4-3 next to nothing of the picture is near white or as bright as the screen gets, nor when the strongest gun goes off by a wall (its flash 0.6 times what it is elsewhere), and it is still a lit place (%% near white, %% as bright as it gets, mean brightness)" % RenderingServer.get_current_rendering_method(),
		out.values().all(func(q: Array) -> bool: return q[0] < 0.5 and q[1] < 1.5 and q[2] > 0.10 and q[2] < 0.24) and absf(own - 0.6) < 0.01, [out, own])
	check("...and who is in it stands out of it (\"그래서 적이 잘 안보여\"): the white robot in the corridor and on the hall's steps is several times as light as what is behind it, the dark drone, a spider mine once it is awake and 응애's robot are lighter than it too (points, how many times as light, how far off in colour)",
		foes.patrol[0] > 800 and foes.patrol[1] > 9.0 and foes.drone[0] > 400 and foes.drone[1] > 3.0 and foes.hall[0] > 500 and foes.hall[1] > 5.0 and foes.mine[0] > 1000 and foes.mine[1] > 1.6 and foes.mite[0] > 25000 and foes.mite[1] > 1.4, foes)
	main.command("gfx " + gfx); main.apply_settings(); main.hud.visible = hud_; main.set_process(true); main.view.visible = true; main.ui.visible = true; main.to_menu(); await _frames(2)

## 1.107.0 stage 4's 격투 순찰 로봇 as it is drawn, in the whole game, by the renderer it is run with (the owner's: "사진을 최고화질로 3D모델로 만들고 동영상처럼
## 이펙트가 나게 해"): itself before you in 4-1's corridor, white shells over dark joints and two blue lights for eyes, nothing of it burnt out; a bullet's mark on it; the gold its kicking foot
## draws, the burst of its front and its side kick and of its flying one with their light on the floor, the dust it stamps up; at 낮음 the same robot in the same place; shot down it lies there
## with its eyes out, and five seconds on nothing of it is left
func _patrol_check() -> void:
	var gfx := str(Store.settings.gfx); main.command("gfx good"); main.command("start 4"); await _frames(4); main.set_process(false); main.view.visible = false; main.ui.visible = false; var hud_: bool = main.hud.visible; main.hud.visible = false
	var en = main.enemies; var cam: Camera3D = main.cam; var e = null; var DT := 1.0 / 60.0; var told_: Callable = en.on_kill; en.on_kill = Callable()
	for q in en.list:
		if q.type == "patrol" and e == null: e = q
		q.g.visible = q == e; q.bar.visible = false
	var at := Vector3(-41.75, 0.0, 8.0); e.pos = at; e.yaw = 0.0; e.alert = true; e.los = true; e.dist = 3.0; e.lod = 99.0; e.g.position = at; e.g.rotation = Vector3.ZERO; var r = e.art; var fx = en.robots.kicks()
	var pic := func() -> Image: await _frames(3); return _picture()
	var lead := func(mode: String, from: float, to: float) -> void:   # (its clock led on by hand from one moment of what it is at to another)
		var t := from
		while t < to - 0.001: t += DT; e.k.mode = mode; e.k.t = t; e.k.n = 9; r.sync(DT, cam.global_transform); en.robots.tick(DT); main.fx.update(DT)
	var with_and_without := func(n: Node3D) -> Array: var a: Image = await pic.call(); n.visible = false; var b: Image = await pic.call(); n.visible = true; return [a, b]
	var stand := func(o: Vector3, to: Vector3, fov: float) -> void: cam.fov = fov; cam.position = at + o; cam.look_at(at + to)
	var all := Rect2(0, 0, 1, 1); var W := get_viewport().get_visible_rect().size
	# what of the picture is the robot (not there without it), and of what colours: pale shells, dark joints, burnt out
	var tell := func(a: Image, none: Image) -> Array:
		var n := 0; var pale := 0; var dark := 0; var burnt := 0; var tone := Vector3.ZERO
		for y in range(0, a.get_height(), 2):
			for x in range(0, a.get_width(), 2):
				var c := a.get_pixel(x, y); var b := none.get_pixel(x, y)
				if absf(c.r - b.r) + absf(c.g - b.g) + absf(c.b - b.b) <= 0.06: continue
				var hi := maxf(c.r, maxf(c.g, c.b)); var lo := minf(c.r, minf(c.g, c.b)); n += 1; pale += 1 if lo > 0.42 and hi - lo < 0.25 else 0; dark += 1 if hi < 0.22 else 0; burnt += 1 if lo > 0.97 else 0; tone += Vector3(c.r, c.g, c.b)
		var m := maxf(n, 1.0); return [n, snappedf(pale / m, 0.001), snappedf(dark / m, 0.001), snappedf(burnt / m, 0.001), (tone / m).snappedf(0.001)]
	var blue := func(c: Color) -> bool: return c.b > 0.6 and c.b > c.r * 1.25 and c.b >= c.g
	var gold := func(c: Color) -> bool: return c.r > 0.7 and c.g > 0.42 and c.b < c.r * 0.85   # (0.85 and 0.5 until the ship's walls were softened, 1.121.0: the strands are laid over the wall behind them, the sparks added to it, and it no longer lifts them so far)
	var eyes := func() -> Rect2: var p := cam.unproject_position(r.body.global_transform * (r.M[PatrolArt.HEAD] * Vector3(0, 1.845, 0.09))) / W; return Rect2(p - Vector2(0.035, 0.04), Vector2(0.07, 0.08))
	# ---- itself, its fists up
	stand.call(Vector3(0.25, 1.45, 2.5), Vector3(0, 1.02, 0), 50.0); lead.call("", 0.0, 1.2); var whole: Image = await pic.call(); r.mi.visible = false; var none: Image = await pic.call(); r.mi.visible = true
	var look: Array = tell.call(whole, none); var eye: float = _share(whole, eyes.call(), blue)
	# ---- a bullet's mark on its chest (the flash of the hit gone by, the clock held)
	var chest: Vector3 = r.body.global_transform * (r.M[PatrolArt.CHEST] * Vector3(0.05, 1.44, 0.16)); var spot := cam.unproject_position(chest) / W; var near := Rect2(spot - Vector2(0.012, 0.02), Vector2(0.024, 0.04))
	for k in 3: r.wound_f = -1; e.hit_at = Engine.get_process_frames(); r.hit(chest + Vector3(0, 0.012 * (k - 1), 0) - (chest - cam.position).normalized() * 0.1, (chest - cam.position).normalized(), false, 0.0, null)
	var shot: Image = await pic.call(); var mark := _mean(shot, whole, near).snappedf(0.001)
	# ---- 낮음: the same robot from the same place
	main.command("gfx low"); lead.call("", 1.2, 1.25); var low: Image = await pic.call(); r.mi.visible = false; var low0: Image = await pic.call(); r.mi.visible = true; var plain: Array = tell.call(low, low0); var plain_eye: float = _share(low, eyes.call(), blue); main.command("gfx good")
	# ---- its kicks, from the side; and by another light, the floor before it
	var L := {}; stand.call(Vector3(2.9, 1.25, 1.1), Vector3(0, 1.0, 0.75), 58.0); var floor_ := Rect2(0.2, 0.8, 0.5, 0.18)
	lead.call("combo", 1.0, 1.60); var a: Array = await with_and_without.call(fx); L.trail = [_apart(a[0], a[1], all), snappedf(_share(a[0], all, gold) - _share(a[1], all, gold), 0.0001)]
	a = await with_and_without.call(fx.tq); var more := Vector3.ZERO; L.pale = [0, 0.0]   # (the strands alone, where they lighten what is behind them: at how many points, and how much more blue they bring for each green)
	for y in range(0, a[0].get_height(), 2):
		for x in range(0, a[0].get_width(), 2):
			var c: Color = a[0].get_pixel(x, y); var b: Color = a[1].get_pixel(x, y); if c.r + c.g + c.b > b.r + b.g + b.b + 0.15: L.pale[0] += 1; more += Vector3(c.r - b.r, c.g - b.g, c.b - b.b)
	L.pale[1] = snappedf(more.z / maxf(more.y, 0.01), 0.001)
	lead.call("combo", 1.60, 1.70); a = await with_and_without.call(fx); L.front = [_apart(a[0], a[1], all), snappedf(_share(a[0], all, gold) - _share(a[1], all, gold), 0.0001)]
	lead.call("combo", 1.70, 2.42); a = await with_and_without.call(fx.dq); L.dust = _apart(a[0], a[1], all)
	lead.call("combo", 2.42, 3.24); a = await with_and_without.call(fx); L.side = [_apart(a[0], a[1], all), snappedf(_share(a[0], all, gold) - _share(a[1], all, gold), 0.0001), _mean(a[0], a[1], floor_).snappedf(0.001)]
	lead.call("combo", 3.24, 4.2); lead.call("", 0.0, 2.0); lead.call("leap", 0.0, 0.34); a = await with_and_without.call(fx); L.fly = [_apart(a[0], a[1], all), snappedf(_share(a[0], all, gold) - _share(a[1], all, gold), 0.0001), _mean(a[0], a[1], floor_).snappedf(0.001)]
	lead.call("leap", 0.34, 1.9); lead.call("", 0.0, 2.5); var after: Array = await with_and_without.call(fx); L.after = _apart(after[0], after[1], all)
	# ---- shot down
	stand.call(Vector3(0.25, 1.45, 2.5), Vector3(0, 0.75, -0.2), 62.0); e.g.visible = false; var bare: Image = await pic.call(); e.g.visible = true; var up: Array = tell.call(await pic.call(), bare)
	e.k.mode = ""; en.damage(e, 1e7, at + Vector3(0, 1.3, 0.2), Vector3(0, 0, -1), false); var t2 := 0.0; var down := []
	for until: float in [2.4, 5.2]:
		while t2 < until: t2 += DT; en.update_dying(DT); en.robots.tick(DT); main.fx.update(DT)
		var p: Image = await pic.call(); down.push_back(tell.call(p, bare)); if until < 5.0: down.push_back(_share(p, all, blue)); down.push_back(_apart(p, bare, Rect2(0.0, 0.0, 1.0, 0.42)))
	check("stage 4's fighting patrol robot (1.107.0) as it is drawn (%s): it stands before you with its fists up, white shells over dark joints, its two eyes alight blue, nothing of it burnt out; a bullet leaves a dark mark on its chest; at 낮음 the same robot from the same place, as big and as bright" % RenderingServer.get_current_rendering_method(),
		look[0] > 9000 and look[1] > 0.12 and look[2] > 0.15 and look[3] < 0.015 and eye > 0.004 and mark.x < -0.04 and mark.y < -0.04 and absf(float(plain[0]) / float(look[0]) - 1.0) < 0.12 and (plain[4] - look[4] as Vector3).length() < 0.08 and plain[3] < 0.015 and plain_eye > 0.003, [look, eye, mark, plain, plain_eye])
	check("...the strands pale gold going over into smoke, as on the film: before the ship's orange walls they bring as much blue as green, or near it, and so stay pale, not a loud yellow", L.pale[0] > 300 and L.pale[1] > 0.9, L.pale)
	check("...its kicks as in the owner's film: gold strands after its foot, a burst of sparks at the top of the front kick, a bigger one with a flash on the floor for the side kick and the flying one, dust as its foot stamps down; all gone two seconds after; shot down it lies on the floor, its eyes out, and five seconds on nothing of it is left",
		L.trail[0] > 0.004 and L.trail[1] > 0.0008 and L.front[0] > 0.008 and L.front[1] > 0.0015 and L.dust > 0.004 and L.side[0] > 0.02 and L.side[1] > 0.003 and (L.side[2] as Vector3).x > 0.01 and L.fly[0] > 0.02 and L.fly[1] > 0.003 and (L.fly[2] as Vector3).x > 0.01 and L.after < 0.002
		and up[0] > 6000 and down[0][0] > 1500 and down[1] < 0.0005 and down[2] < 0.01 and down[3][0] < 200, [L, up, down])
	en.on_kill = told_; main.command("gfx " + gfx); main.apply_settings(); main.hud.visible = hud_; main.set_process(true); main.view.visible = true; main.ui.visible = true; main.to_menu(); await _frames(2)

## how much brighter part of picture a is than b, on the whole (each colour); with a third picture, only where b is another than that (what stands before it)
func _mean(a: Image, b: Image, part: Rect2, but: Image = null, full := 9.0) -> Vector3:   # (full: none of those whose green has already come so far)
	var W := a.get_width(); var H := a.get_height(); var s := Vector3.ZERO; var n := 0
	for y in range(int(part.position.y * H), int(part.end.y * H), 3):
		for x in range(int(part.position.x * W), int(part.end.x * W), 3):
			var p := a.get_pixel(x, y); var q := b.get_pixel(x, y)
			if q.g > full: continue
			if but != null: var o := but.get_pixel(x, y); if absf(q.r - o.r) + absf(q.g - o.g) + absf(q.b - o.b) <= 0.08: continue
			s += Vector3(p.r - q.r, p.g - q.g, p.b - q.b); n += 1
	return s / maxf(1.0, n)
## the share of part of a picture that is of a colour
func _share(a: Image, part: Rect2, is_it: Callable) -> float:
	var W := a.get_width(); var H := a.get_height(); var n := 0; var hit := 0
	for y in range(int(part.position.y * H), int(part.end.y * H), 2):
		for x in range(int(part.position.x * W), int(part.end.x * W), 2):
			n += 1; if is_it.call(a.get_pixel(x, y)): hit += 1
	return snappedf(float(hit) / maxf(1.0, n), 0.0001)
## 천리안 조준경 (1.101.0, FarScope; the owner's: "무한사거리와무한줌을가진 조준경. 마우스휠로 확대가능") on a computer, sent as a mouse,
## a keyboard and a pad send it: on the gun it sits on the right button looks through it and the wheel turns its zoom, a notch at a
## time, its press back to ×4; + held goes on turning, - a notch back; a pad's shoulders while its trigger aims; with nothing
## aimed the wheel changes guns as ever. And what is drawn: at sixteen times it is the middle quarter of what is seen at four,
## and at two hundred that of fifty (there the camera's lens is another kind: FarScope.set_lens), the crosshair's own point
## staying where it is
func _law_check() -> void:
	var G = main.guns; var lens: FarScope = G.lens; var keep: Dictionary = Store.save.duplicate(true)
	var how := RenderingServer.get_current_rendering_method()   # (asked for Vulkan where there is no driver for it, the engine turns to OpenGL with no more than a line in its log)
	if "--fplus" in OS.get_cmdline_user_args(): _harness("--fplus: drawn with Forward+ (--rendering-driver vulkan, and a driver for it: mesa-vulkan-drivers)", how == "forward_plus", how)
	Store.save.law = Law.blank(); Store.save.law.won = ["elf"]; Store.save.law.scope = "rifle"; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]
	# (낮음 all through: no finishing pass, whose darker edges are the picture's own and not what is seen in it. And the world drawn
	# only while a picture of it is taken: the waits go by the game's own time, which a slow window draws out many times over)
	var gfx := str(Store.settings.gfx); main.command("gfx low"); _draws(false)
	main.command("start 1"); await _game(0.6); main.player.invuln = 1e9; G.switch_to("rifle"); await _game(0.8)
	for e in main.enemies.list: e.pos = Vector3(500.0, 0.0, 500.0); e.alert = false
	await _wheel(MOUSE_BUTTON_WHEEL_DOWN); await _game(0.9); var hip := [G.cur, lens.on]; await _wheel(MOUSE_BUTTON_WHEEL_UP); await _game(0.9); hip.push_back(G.cur)
	_mouse_at(MOUSE_BUTTON_RIGHT, true); await _game(0.9); var look := [lens.on, FarScope.say(lens.now)]
	for i in 3: await _wheel(MOUSE_BUTTON_WHEEL_UP); await _game(0.25)
	await _game(0.4); look.push_back(FarScope.say(lens.now)); await _wheel(MOUSE_BUTTON_WHEEL_DOWN); await _game(0.5); look.push_back(FarScope.say(lens.now))
	_mouse_at(MOUSE_BUTTON_MIDDLE, true); _mouse_at(MOUSE_BUTTON_MIDDLE, false); await _game(0.6); look.push_back(FarScope.say(lens.now)); look.push_back(G.cur)
	await _key(KEY_EQUAL); await _game(0.4); var keyed := [FarScope.say(lens.now)]; _key_at(KEY_EQUAL, true); await _game(1.6); _key_at(KEY_EQUAL, false); await _game(0.4); var held: float = lens.now; await _game(0.4)
	keyed.append_array([held > 9.0, is_equal_approx(lens.now, held)]); await _key(KEY_MINUS); await _game(0.4); keyed.push_back(absf(lens.now * FarScope.NOTCH / held - 1.0) < 0.01)
	check("the elf's scope with a real mouse and keyboard: with nothing aimed the wheel changes guns; the right button looks through it at ×4, each notch of the wheel a quarter nearer (three: ×7.8) and one back, the wheel pressed back to ×4, the gun the same all the while; + a notch, held on and on, - a notch back",
		hip == ["pistol", false, "rifle"] and look == [true, "×4.0", "×7.8", "×6.2", "×4.0", "rifle"] and keyed == ["×5.0", true, true, true], [hip, look, keyed, held])
	# ---- what is drawn: the middle of one picture, and the next, four times nearer
	var seen := {}; main.player.yaw += 0.193
	for z: float in [4.0, 50.0]: seen[z] = await _nearer(lens, z)
	check("...and what is seen through it: at ×16 the middle quarter of what is seen at ×4, and at ×200 that of ×50 (where the camera takes a finer lens): the same picture four times as big, about the crosshair, and like no other part of it",
		seen.values().all(func(q): return q[0] < 0.05 and q[1] > q[0] * 2.0 and q[2] > 0.02), seen)
	_mouse_at(MOUSE_BUTTON_RIGHT, false); await _game(0.7); var off := [lens.on, main.cam.projection == Camera3D.PROJECTION_PERSPECTIVE, absf(main.cam.fov - main.base_fov) < 0.5, is_equal_approx(main.cam.near, 0.05)]
	_pad_axis(JOY_AXIS_TRIGGER_LEFT, 1.0); await _game(0.8); lens.back(); await _game(0.5); await _pad_tap(JOY_BUTTON_RIGHT_SHOULDER); await _game(0.5); var pad := [lens.on, FarScope.say(lens.now)]
	await _pad_tap(JOY_BUTTON_LEFT_SHOULDER); await _game(0.5); pad.push_back(FarScope.say(lens.now)); pad.push_back(G.cur); _pad_axis(JOY_AXIS_TRIGGER_LEFT, 0.0); await _game(0.7); await _pad_tap(JOY_BUTTON_RIGHT_SHOULDER); await _game(0.9); pad.append_array([lens.on, G.cur])
	check("...let go of, the camera is as it was; a pad's LT looks through it, RB and LB turn it a notch in and out, and change guns again once LT is let go of", off == [false, true, true, true] and pad == [true, "×5.0", "×4.0", "rifle", false, "pistol"], [off, pad])
	_draws(true); main.to_menu(); Store.save = keep; Store.persist(); main.command("gfx " + gfx); main.apply_settings(); await _frames(2)

## 거대 룬 포탑 and the rune hammer (1.102.0, HeroTower; the owner's, C-ㄷ-4: "이 포탑은 거대포탑이고 사람키의 3배이다"), as this
## renderer draws them. Stage 6 finished as the dwarf and the gauge full, X sets the turret up before you: from twelve metres
## off it is in the picture where it stands, solid, from the ground to three people's height, your side's blue on it. V before
## it is the hammer: in your right hand, in your view while the gun is out of it; what it strikes gets a part of its health back
func _forge_check() -> void:
	var G = main.guns; var P: Player = main.player; var keep: Dictionary = Store.save.duplicate(true); var gfx := str(Store.settings.gfx); main.command("gfx low"); _draws(false)
	Store.save.law = Law.blank(); Store.save.law.won = ["dwarf"]; Store.save.loadout = ["pistol", null, null, null, null, null, null]
	main.command("start 1"); await _game(0.9); P.invuln = 1e9
	for e in main.enemies.list: e.pos = Vector3(500.0, 0.0, 500.0); e.alert = false
	P.pos = Vector3(0.0, 0.0, 6.0); P.yaw = 0.0; P.pitch = 0.0; var tw: HeroTower = main.enemies.turret; tw.gauge = HeroTower.full(); await _key(KEY_X); var B := tw.body; var tall := 0.0; var seen := []; var ham := []
	if B != null:
		P.pos = B.pos + Vector3(0.0, 0.0, 12.0); await _game(0.9); var c: Camera3D = main.cam; var vs := c.get_viewport().get_visible_rect().size
		var foot := c.unproject_position(B.pos) / vs; var top := c.unproject_position(B.pos + Vector3(0.0, 3.0 * TurretArt.PERSON, 0.0)) / vs; var m := (foot.y - top.y) / (3.0 * TurretArt.PERSON)   # (how much of the picture's height a metre is, there)
		main.view.visible = false; var two: Array = await _with_and_without(tw.rig.root); main.view.visible = true; var s: Vector2 = Vector2((two[0] as Image).get_size())
		var part := func(l: float, r: float, y0: float, y1: float) -> Rect2: return Rect2(foot.x + l * m * s.y / s.x, foot.y - y1 * m, (r - l) * m * s.y / s.x, (y1 - y0) * m)   # (so many metres to either side of it, so many up)
		var y := foot.y - 7.0 * m
		while y < foot.y and _other(two, Rect2(foot.x - 2.6 * m * s.y / s.x, y, 5.2 * m * s.y / s.x, 0.012)) < 0.04: y += 0.006
		tall = (foot.y - y) / m; var blue := func(p: Color) -> bool: return p.b > p.r + 0.3 and p.b > 0.5   # (its paint: the night sky behind it is darker)
		seen = [_other(two, part.call(-0.6, 0.6, 0.3, 3.0)), _share(two[0], part.call(-2.2, 2.2, 0.3, 5.4), blue), _share(two[1], part.call(-2.2, 2.2, 0.3, 5.4), blue)]
		P.pos = B.pos + Vector3(0.0, 0.0, TurretArt.HALF + 0.8); tw.hp = 1000.0; await _frames(3); _key_at(KEY_V, true); await _frames(2); _key_at(KEY_V, false)
		G.melee_t = 0.06; main._pose_gun(0.0); ham = [G.melee_on, G.ham, (main.hammer.root as Node3D).visible, (main.gun_models.pistol as Node3D).visible]   # (just before it lands)
		two = await _with_and_without(main.hammer.root); ham.append_array([_other(two, Rect2(0.5, 0.0, 0.5, 1.0)), _other(two, Rect2(0.0, 0.0, 0.45, 1.0))]); await _game(1.0); ham.append_array([tw.hp, (main.hammer.root as Node3D).visible, (main.gun_models.pistol as Node3D).visible])
	check("거대 룬 포탑 as it is drawn (X, the gauge full): from twelve metres off it stands in the picture from the ground to three people's height (5.4 m), solid, blue on it; V before it is the rune hammer, in the right half of your view with the gun gone from it, and it gives the turret 300 of its health; then the gun is back",
		B != null and B.k == 1.0 and absf(tall - 5.4) < 0.45 and seen[0] > 0.9 and seen[1] > 0.02 and seen[1] > float(seen[2]) * 3.0 and ham.slice(0, 4) == [true, true, true, false] and ham[4] > 0.03 and ham[4] > float(ham[5]) * 3.0 and ham.slice(6) == [1300.0, false, true], [snappedf(tall, 0.01), seen, ham])
	_draws(true); main.to_menu(); Store.save = keep; Store.persist(); main.command("gfx " + gfx); main.apply_settings(); await _frames(2)
## 바람걸음 (1.107.0, WindWalk; the owner's, C-ㄷ-6: "투명") as this renderer draws it on you (Cloak): before a board of red and
## white squares the pistol in your hands, and in 3인칭 the 주인공, cover what is behind them; the skill on, the squares show through
## them, and enough of them is left to see that they are there; the skill over, they cover it as they did
func _cloak_check() -> void:
	var P: Player = main.player; var keep: Dictionary = Store.save.duplicate(true); var gfx := str(Store.settings.gfx); var third: bool = Store.settings.view3; main.command("gfx low"); _draws(false)
	Store.save.law = Law.blank(); Store.save.law.won = ["elf"]; Store.save.loadout = ["pistol", null, null, null, null, null, null]
	main.command("start 1"); await _game(0.9); P.invuln = 1e9; main.v3.choose(false, "man"); await _game(0.3)
	for e in main.enemies.list: e.pos = Vector3(500.0, 0.0, 500.0); e.alert = false
	P.pos = Vector3(0.0, 0.0, 6.0); P.yaw = 0.0; P.pitch = 0.0; await _game(0.6); var board := MeshInstance3D.new(); board.mesh = QuadMesh.new(); (board.mesh as QuadMesh).size = Vector2(9.0, 6.0)
	var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded, fog_disabled, cull_disabled; void fragment() { vec2 q = floor(UV * vec2(45.0, 30.0)); ALBEDO = mod(q.x + q.y, 2.0) < 0.5 ? vec3(0.8) : vec3(0.7, 0.02, 0.02); }"
	var mt := ShaderMaterial.new(); mt.shader = sh; board.material_override = mt; board.position = Vector3(0.0, 1.6, 3.2); main.add_child(board)
	var apart_ := func(p: Color, o: Color) -> float: return absf(p.r - o.r) + absf(p.g - o.g) + absf(p.b - o.b)
	var seen := {}; var w: WindWalk = main.enemies.wind
	for behind: bool in [false, true]:
		main.v3.choose(behind, "man"); await _game(0.8); var it: Node3D = main.v3.hero if behind else main.view; var row := []; var mask := []; w.cd = 0.0
		for step in 3:
			if step == 1: w.press(); await _game(0.8)
			elif step == 2: w.left = 0.01; await _game(0.8)
			var two: Array = await _with_and_without(it); var a: Image = two[0]; var b: Image = two[1]; var sum := 0.0
			if step == 0:   # (the places it covers)
				for y in range(0, a.get_height(), 3):
					for x in range(0, a.get_width(), 3):
						if apart_.call(a.get_pixel(x, y), b.get_pixel(x, y)) > 0.3: mask.push_back(Vector2i(x, y))
			for q: Vector2i in mask: sum += apart_.call(a.get_pixelv(q), b.get_pixelv(q))
			row.push_back(snappedf(sum / maxf(1.0, mask.size()), 0.001))   # (how far the picture with it is from the one without there, 0 to 3)
		row.push_back(mask.size()); seen["the hero" if behind else "the pistol"] = row
	check("바람걸음 as it is drawn on you, before a board of red and white squares: the pistol in your hands, and from behind the hero, solid before it; while it is on the squares show through them, their edges still there to be seen; over, as solid as before",
		seen.values().all(func(q): return q[3] > 900 and q[1] < q[0] * 0.55 and q[1] > q[0] * 0.03 and absf(q[2] / q[0] - 1.0) < 0.15), seen)
	board.queue_free(); main.v3.choose(third, "man"); _draws(true); main.to_menu(); Store.save = keep; Store.persist(); main.command("gfx " + gfx); main.apply_settings(); await _frames(2)

## 악마의 속삭임's ball and 악마의 날개 (1.107.0, the demon's, C-ㄷ-8, C-ㄷ-10; WhisperArt, WingArt) as this renderer draws them. Let down
## slowly by the wings, their ends are seen at both edges of the picture and nowhere near where you aim, not at all while you do; from
## behind they stand to both sides of him and leave the place round the crosshair clear. The ball up, there is from within a violet veil at
## the edges and next to nothing in the middle, and from behind it is about him, he seen in it; it over, nothing of it is left. With time
## stopped each shot that hangs has its dial and its streak, and once it goes on they are gone
func _ball_check() -> void:
	var P: Player = main.player; var keep: Dictionary = Store.save.duplicate(true); var gfx := str(Store.settings.gfx); var third: bool = Store.settings.view3; var set0 := [Store.settings.get("wings", true), Store.settings.get("whisper", "ball")]; main.command("gfx low"); _draws(false)
	Store.save.law = Law.blank(); Store.save.law.won = ["demon"]; Store.save.loadout = ["pistol", null, null, null, null, null, null]; Store.settings.wings = true; Store.settings.whisper = "ball"
	main.command("start 1"); await _game(0.9); P.invuln = 1e9; main.v3.choose(false, "man"); await _game(0.3)
	for e in main.enemies.list: e.pos = Vector3(500.0, 0.0, 500.0); e.alert = false
	P.pos = Vector3(0.0, 0.0, 6.0); P.yaw = 0.0; P.pitch = 0.0; await _game(0.6)
	var far := func(two: Array, part: Rect2) -> Array:   # (how far the picture with it is from the one without there, 0 to 3; and how much more violet it is: red and blue over green)
		var a: Image = two[0]; var b: Image = two[1]; var W := a.get_width(); var H := a.get_height(); var n := 0; var sum := 0.0; var hue := 0.0
		for y in range(int(part.position.y * H), int(part.end.y * H), 3):
			for x in range(int(part.position.x * W), int(part.end.x * W), 3):
				var p := a.get_pixel(x, y); var q := b.get_pixel(x, y); n += 1; sum += absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b); hue += (p.r + p.b) * 0.5 - p.g - ((q.r + q.b) * 0.5 - q.g)
		return [snappedf(sum / maxf(1.0, n), 0.001), snappedf(hue / maxf(1.0, n), 0.001)]
	var mask: Array[Vector2i] = []; var plain := 0.0; var apart := func(two: Array) -> float:   # (how far the two are from each other over the places he covers)
		var sum := 0.0
		for q in mask: var p: Color = (two[0] as Image).get_pixelv(q); var o: Color = (two[1] as Image).get_pixelv(q); sum += absf(p.r - o.r) + absf(p.g - o.g) + absf(p.b - o.b)
		return sum / maxf(1.0, mask.size())
	var mid := Rect2(0.47, 0.45, 0.06, 0.1); var w: Whisper = main.enemies.whisper; var seen := {}
	for behind: bool in [false, true]:
		main.v3.choose(behind, "man"); await _game(0.8); var row := []; var air := []
		P.pos = Vector3(0.0, 9.0, 6.0); P.vel = Vector3.ZERO; P.grounded = false; await _game(0.9); var wg: Array = await _with_and_without(main.v3.hero.wings if behind else main.v3.ends); air = [P.glide, _other(wg, Rect2(0.1, 0.1, 0.8, 0.8)), _other(wg, mid), _other(wg, Rect2(0.0, 0.0, 0.2, 1.0)), _other(wg, Rect2(0.8, 0.0, 0.2, 1.0)), _other(wg, Rect2(0.3, 0.0, 0.4, 1.0))]
		if not behind: P.pos.y = 9.0; _mouse_at(MOUSE_BUTTON_RIGHT, true); await _game(0.8); wg = await _with_and_without(main.v3.ends); air.append_array([P.glide, main.guns.ads > 0.95, _other(wg, Rect2(0.0, 0.0, 1.0, 1.0))]); _mouse_at(MOUSE_BUTTON_RIGHT, false)
		P.pos = Vector3(0.0, 0.0, 6.0); P.vel = Vector3.ZERO; P.grounded = true; await _game(0.9); seen["the wings from behind" if behind else "their ends"] = air
		if behind:
			var bare: Array = await _with_and_without(main.v3.hero); var a: Image = bare[0]; var b: Image = bare[1]
			for y in range(0, a.get_height(), 3):
				for x in range(0, a.get_width(), 3): if absf(a.get_pixel(x, y).r - b.get_pixel(x, y).r) + absf(a.get_pixel(x, y).g - b.get_pixel(x, y).g) + absf(a.get_pixel(x, y).b - b.get_pixel(x, y).b) > 0.3: mask.push_back(Vector2i(x, y))
			plain = apart.call(bare)
		w.cd = 0.0; w.press(); await _game(0.7); var two: Array = await _with_and_without(w.art); row.append_array([w.on, far.call(two, Rect2(0.0, 0.0, 1.0, 0.16)), far.call(two, Rect2(0.0, 0.2, 0.14, 0.6)), far.call(two, mid), _other(two, Rect2(0.0, 0.0, 1.0, 1.0))])
		if behind:   # (where he was in the picture, now that the ball is about him: with him and without, against the same with no ball)
			var him: Array = await _with_and_without(main.v3.hero); row.push_back([mask.size(), snappedf(apart.call(him) / maxf(0.001, plain), 0.01)])
		w.left = 0.01; await _game(0.9); two = await _with_and_without(w.art); row.append_array([w.on, _other(two, Rect2(0.0, 0.0, 1.0, 1.0))]); seen["from behind" if behind else "from within"] = row
	main.v3.choose(false, "man"); Store.settings.whisper = "all"; await _game(0.6); w.cd = 0.0; var him: Enemies.Foe = main.enemies.list[0]; him.pos = Vector3(0.0, 0.0, -12.0)   # (way 2: twelve shots of one of theirs held in the air before you, the wave going out over them and they back along it)
	main.proj.by = him
	for i in 12: main.proj.bullet(Vector3(-5.5 + i, 1.2 + 0.25 * (i % 4), -3.0), Vector3(-5.5 + i, 1.2 + 0.25 * (i % 4), 40.0), 3.0, 9.0, 0.0)
	main.proj.by = null; w.press(); await _game(0.12); var wv: Array = await _with_and_without(w.art.wave); await _game(0.33); var back := w.turned.size(); var tr: Array = await _with_and_without(w.art.trails)
	seen["the wave, the streaks"] = [_other(wv, Rect2(0.0, 0.0, 1.0, 1.0)), back, _other(tr, Rect2(0.2, 0.3, 0.6, 0.35))]
	Store.settings.whisper = "stop"; w.leave(); main.proj.clear(); await _game(0.9); w.cd = 0.0; main.proj.by = him   # (way 3: twelve of one of theirs in full flight, across the view, stopped)
	for i in 12: main.proj.bullet(Vector3(-5.5 + i, 1.2 + 0.25 * (i % 4), -3.0), Vector3(24.5 + i, 1.2 + 0.25 * (i % 4), 5.0), 40.0, 9.0, 0.0)
	main.proj.by = null; w.press(); await _game(1.2); var dl: Array = await _with_and_without(w.art.dials); var sk: Array = await _with_and_without(w.art.trails); var hangs := [w.halts(), w.n, main.proj.list.size(), _other(dl, Rect2(0.1, 0.3, 0.8, 0.4)), far.call(dl, Rect2(0.1, 0.3, 0.8, 0.4))[1], _other(sk, Rect2(0.1, 0.3, 0.8, 0.4))]
	w.left = 0.01; await _game(0.4); dl = await _with_and_without(w.art.dials); sk = await _with_and_without(w.art.trails); hangs.append_array([w.on, _other(dl, Rect2(0.0, 0.0, 1.0, 1.0)), _other(sk, Rect2(0.0, 0.0, 1.0, 1.0))]); seen["time stopped"] = hangs
	var A: Array = seen["from within"]; var B: Array = seen["from behind"]; var E: Array = seen["their ends"]; var G_: Array = seen["the wings from behind"]; var S_: Array = seen["time stopped"]
	check("악마의 날개 as they are drawn: let down slowly by them you see their ends at both edges of the picture, nothing of them in the middle two fifths of it, and none of them at all while you aim; from behind the 주인공's stand to both sides of him, the place round the crosshair clear of them",
		E[0] and E[3] > 0.02 and E[4] > 0.02 and E[2] == 0.0 and E[5] < 0.002 and E[6] and E[7] and E[8] < 0.001 and G_[0] and G_[1] > 0.05 and G_[2] < 0.02, [E, G_])
	check("악마의 속삭임's ball as it is drawn: from within a violet veil at the edges of the picture and nothing of it in the middle, where you aim; from behind it is about him, he plain to see in it, the crosshair clear of that too; over, nothing of it is left. The second way: its wave over the whole picture, and a streak behind each of the twelve shots on their way back. The third: a violet dial and a streak at each of twelve that hang in the air, and none of either once time goes on",
		A[0] and A[1][0] > 0.03 and A[1][0] < 0.45 and A[1][1] > 0.02 and A[2][0] > 0.03 and A[2][1] > 0.02 and A[3][0] < 0.02 and A[4] > 0.3 and not A[5] and A[6] < 0.002
		and B[0] and B[2][0] > 0.1 and B[2][1] > 0.05 and B[3][0] < 0.05 and B[4] > 0.25 and B[5][0] > 900 and B[5][1] > 0.4 and not B[6] and B[7] < 0.002
		and seen["the wave, the streaks"][0] > 0.2 and seen["the wave, the streaks"][1] == 12 and seen["the wave, the streaks"][2] > 0.004
		and S_[0] and S_[1] >= 12 and S_[2] == S_[1] and S_[3] > 0.004 and S_[4] > 0.0 and S_[5] > 0.001 and not S_[6] and S_[7] == 0.0 and S_[8] < 0.001, seen)
	main.v3.choose(third, "man"); _draws(true); main.to_menu(); Store.save = keep; Store.settings.wings = set0[0]; Store.settings.whisper = set0[1]; Store.persist(); main.command("gfx " + gfx); main.apply_settings(); await _frames(2)

## stage 6's ultimates (1.107.0, UltArt; the owner's, C-ㄷ-14: "이펙트가 불분명하고 범위도 잘 모르겠어. 좀 눈에 띄게 해봐") as this renderer
## draws them. Looked at from straight above, the last of the line's own light, whichever way from the middle, is where the ultimate
## ends by the rules (RealmKit.inside: run.gd's _law_ults), over whatever lies there; in your people's colour, or the danger red. And
## from where you stand, in it and twenty metres off, there is no missing it: the arrows, the flames, the blade's wave as well
func _ult_check() -> void:
	var P: Player = main.player; var gfx := str(Store.settings.gfx); main.command("gfx low"); _draws(false); main.command("start 1"); await _game(0.9); _as_large(); P.invuln = 1e9
	for e in main.enemies.list: e.pos = Vector3(500.0, 0.0, 500.0); e.alert = false
	P.pos = Vector3(0.0, 0.0, 6.0); P.yaw = 0.0; P.pitch = 0.0; await _game(0.6); var at := Vector3(0.0, 0.0, 6.0); UltArt.plain = true
	# (over a part of the yard where the line has something to lie on nearly all round, for the widest of them too: not the sea, nor under a roof, nor up on what is higher than it is drawn)
	var over := at; var most := -1
	for x in range(-48, 49, 6):
		for z in range(-48, 49, 6):
			var n := 0
			for r: float in [6.0, 9.0, 10.0, 14.2]:
				for i in 40:
					var w := Vector3(x + cos(i * TAU / 40.0) * (r - 0.1), 20.0, z + sin(i * TAU / 40.0) * (r - 0.1)); if Phys.raycast_static(w, Vector3.DOWN, 40.0) and absf(20.0 - Phys.rh_t) < 0.4: n += 1
			if n > most: most = n; over = Vector3(x, 0.0, z)
	var top := Camera3D.new(); main.add_child(top); top.projection = Camera3D.PROJECTION_ORTHOGONAL; top.near = 0.1; top.far = 80.0; top.environment = main.cam.environment; top.attributes = main.cam.attributes; top.cull_mask = main.cam.cull_mask
	top.global_position = over + Vector3(0.0, 40.0, 0.0); top.rotation = Vector3(-PI / 2.0, 0.0, 0.0); var follow = main.picture.follow; main.picture.follow = top; main.view.visible = false
	var rings := {}
	for q: Array in [["star", false], ["dome", false], ["furnace", false], ["rage", false], ["star", true], ["dome", true], ["furnace", true], ["rage", true]]:
		var U: Dictionary = Races.ULT; var r: float = {"star": U.elf.r, "dome": U.dwarf.r, "furnace": U.demon.r, "rage": 14.2}[q[0]]; top.size = 2.0 * r + 3.0
		var a := UltArt.Area.new(q[0], q[1], r, {"star": 14.0, "dome": 7.0, "furnace": 6.0, "rage": 4.0}[q[0]]); main.add_child(a); main.picture.scene_cam.size = top.size   # (FarScope.copy hands on a frustum's size only)
		for i in 60: a.step(over, 1.0, 5.0, 1.0 / 60.0)
		var two: Array = await _with_and_without(a); var A: Image = two[0]; var B: Image = two[1]; var m := top.size / A.get_height(); var far := []; var hue := Vector3.ZERO
		for i in 40:   # (the last place on the way out that is lighter for it in any colour, or, where the ground is white already, of its colour: the hem past the line is only darker)
			var w := Vector2(cos(i * TAU / 40.0), sin(i * TAU / 40.0)); var d := r + 1.2
			while d > 0.0:
				var x := roundi(A.get_width() / 2.0 + w.x * d / m); var y := roundi(A.get_height() / 2.0 + w.y * d / m); d -= m * 0.5
				if x < 0 or y < 0 or x >= A.get_width() or y >= A.get_height(): continue
				var p := A.get_pixel(x, y); var o := B.get_pixel(x, y)
				var dr := p.r - o.r; var dg := p.g - o.g; var db := p.b - o.b
				if maxf(dr, maxf(dg, db)) > 0.12 or maxf(absf(dr - db), maxf(absf(dr - dg), absf(dg - db))) > 0.15: break
			far.push_back(d)
			for u: float in [0.04, 0.08, 0.12]: var p := A.get_pixel(clampi(roundi(A.get_width() / 2.0 + w.x * (r - u) / m), 0, A.get_width() - 1), clampi(roundi(A.get_height() / 2.0 + w.y * (r - u) / m), 0, A.get_height() - 1)); hue += Vector3(p.r, p.g, p.b) / 3.0   # (its colour: on the line itself)
		far.sort(); hue /= 40.0; rings["%s%s" % ["their " if q[1] else "", q[0]]] = [snappedf(far[4] - r, 0.01), snappedf(far[35] - r, 0.01), snappedf(far[39] - r, 0.01), snappedf(m, 0.001), hue.snappedf(0.01)]; a.queue_free()
	main.picture.follow = follow; top.queue_free()
	# from where you stand: in the middle of one of theirs; before your own, twenty metres off
	var seen := {}
	for q: Array in [["star", true, 0.0], ["dome", true, 0.0], ["furnace", true, 0.0], ["star", false, 20.0], ["dome", false, 20.0], ["furnace", false, 20.0], ["aim", false, 20.0], ["rage", false, 0.0]]:
		var a := UltArt.Area.new(q[0], q[1], {"star": 9.0, "dome": 6.0, "furnace": 10.0, "aim": 9.0, "rage": 14.2}[q[0]], {"star": 14.0, "dome": 7.0, "furnace": 6.0, "aim": 14.0, "rage": 4.0}[q[0]]); main.add_child(a); P.pitch = -0.2 if q[2] == 0.0 else -0.05; await _frames(2)
		for i in 60: a.step(at - Vector3(0.0, 0.0, q[2]), 1.0, 5.0, 1.0 / 60.0)
		seen["%s%s %d m" % ["their " if q[1] else "", q[0], q[2]]] = _other(await _with_and_without(a), Rect2(0.0, 0.0, 1.0, 1.0)); a.queue_free()
	P.pitch = 0.0; var rain := UltArt.Rain.new(); main.add_child(rain)
	for i in 6: rain.fall(at + Vector3(i - 2.5, 13.5, -14.0), at + Vector3(i - 2.5, 0.0, -14.0), false, 1.0, 0.34)
	rain.step(0.1); seen["six arrows"] = _other(await _with_and_without(rain), Rect2(0.0, 0.0, 1.0, 1.0)); rain.queue_free()
	for k: String in ["flames", "wave"]:
		var n: MeshInstance3D = UltArt.coat(false) if k == "flames" else UltArt.wave(false, false); main.add_child(n); n.global_position = at + Vector3(0.0, 0.0 if k == "flames" else 1.2, -5.0); n.scale = Vector3.ONE * (2.1 if k == "flames" else 1.0)
		if k == "flames": (n.material_override as ShaderMaterial).set_shader_parameter("u_clock", 1.0)
		seen[k] = _other(await _with_and_without(n), Rect2(0.0, 0.0, 1.0, 1.0)); n.queue_free()
	main.view.visible = true
	var hue_ok := func(k: String) -> bool: var c: Vector3 = rings[k][4]; return (c.x > c.y + 0.15 and c.x > c.z + 0.1) if k.begins_with("their") else {"star": c.z > c.x + 0.05, "dome": c.x > c.z + 0.2 and c.y > c.z + 0.1, "furnace": c.x > c.z + 0.2, "rage": c.x > c.z + 0.2}[k]
	check("stage 6's ultimates as they are drawn, from straight above: whichever way from the middle, the last of the line's light is where the ultimate ends, to a few centimetres (the star 9 m, the steam 6, the fire 10, the orc's waves 14.2), over the ground and what lies on it; your people's own colour, one of theirs red",
		rings.size() == 8 and rings.values().all(func(k: Array) -> bool: return k[0] > -0.12 and k[1] < 0.09 and k[2] < 0.15) and rings.keys().all(hue_ok), [rings, over, most])
	check("...and there is no missing it: from within one of theirs, and twenty metres from your own, a good part of the picture is another with it; the dashed line of where the elves' would come down is seen from as far; the arrows, the orc's flames and his sword's wave are drawn", seen["their star 0 m"] > 0.4 and seen["their dome 0 m"] > 0.5 and seen["their furnace 0 m"] > 0.3 and seen["star 20 m"] > 0.08 and seen["dome 20 m"] > 0.03 and seen["furnace 20 m"] > 0.015
		and seen["aim 20 m"] > 0.01 and seen["rage 0 m"] > 0.012 and seen["six arrows"] > 0.015 and seen.flames > 0.014 and seen.wave > 0.01, seen)
	_draws(true); main.to_menu(); main.command("gfx " + gfx); main.apply_settings(); await _frames(2)

## the picture with something in it, and without (the HUD off it, the fight held still)
func _with_and_without(n: Node3D) -> Array:
	main.hold = true; main.hud.visible = false; _draws(true); await _frames(4); var a := _picture(); n.visible = false; await _frames(4); var b := _picture()
	n.visible = true; _draws(false); main.hud.visible = true; main.hold = false; return [a, b]
## the share of part of two pictures that is not the same in both
func _other(two: Array, part: Rect2) -> float:
	var a: Image = two[0]; var b: Image = two[1]; var W := a.get_width(); var H := a.get_height(); var n := 0; var hit := 0
	for y in range(maxi(0, int(part.position.y * H)), mini(H, int(part.end.y * H)), 2):
		for x in range(maxi(0, int(part.position.x * W)), mini(W, int(part.end.x * W)), 2):
			var p := a.get_pixel(x, y); var q := b.get_pixel(x, y); n += 1
			if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.045: hit += 1
	return snappedf(float(hit) / maxf(1.0, n), 0.0001)

## whether the world is drawn (the HUD over it always is)
func _draws(on: bool) -> void: main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
## at 낮음 as large as 낮음 is drawn, however slow this computer's frames are, till main.apply_settings(): the steps below it (1.105.0) made the picture coarser in the
## midst of a measurement, sooner or later by how busy the computer was (1.107.0: the ends of the ultimates' lines were read off a picture of 544 × 306)
func _as_large() -> void: main.world.gfx_pace = 0.5; main.world.gfx_set_under(0)
## so many seconds of the game's own time (a slow window's frames are capped: Main)
func _game(t: float) -> void:
	var t0: float = main.time
	while main.time - t0 < t: await _frames(1)

func _mouse_at(b: MouseButton, down: bool) -> void:
	var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = down; e.factor = 1.0; e.position = main.hud.size * 0.5; e.global_position = e.position; Input.parse_input_event(e)
func _wheel(b: MouseButton) -> void:
	_mouse_at(b, true); _mouse_at(b, false); await _frames(2)
## the picture at z times and at four times that (the HUD off it, the fight held still), both made small: how far the second is from
## the first's middle quarter (0 to 1 a colour), how far from that of its corners, and how much there is to see in it
func _nearer(lens: FarScope, z: float) -> Array:
	var pics := []
	for k: float in [1.0, 4.0]:
		lens.ask(z * k); await _game(1.0); _draws(true); main.hold = true; main.hud.visible = false; await _frames(4); pics.push_back(_picture()); main.hud.visible = true; main.hold = false; _draws(false); await _frames(2)
	var a: Image = pics[0]; var b: Image = pics[1]; var s := a.get_size(); var q := s / 4; var small := Vector2i(48, 27)
	var part := func(at: Vector2i) -> Image: var r := a.get_region(Rect2i(at, q)); r.resize(small.x, small.y, Image.INTERPOLATE_TRILINEAR); return r
	b.resize(small.x, small.y, Image.INTERPOLATE_TRILINEAR); var mid := _gap(part.call((s - q) / 2), b); var else_ := INF
	for at: Vector2i in [Vector2i(s.x / 8, (s.y - q.y) / 2), Vector2i(s.x * 5 / 8, (s.y - q.y) / 2), Vector2i((s.x - q.x) / 2, s.y / 8), Vector2i((s.x - q.x) / 2, s.y * 5 / 8)]: else_ = minf(else_, _gap(part.call(at), b))
	var mean := 0.0; var dev := 0.0
	for y in small.y:
		for x in small.x: mean += b.get_pixel(x, y).get_luminance()
	mean /= small.x * small.y
	for y in small.y:
		for x in small.x: dev += absf(b.get_pixel(x, y).get_luminance() - mean)
	return [snappedf(mid, 0.001), snappedf(else_, 0.001), snappedf(dev / (small.x * small.y), 0.001)]
func _gap(a: Image, b: Image) -> float:
	var d := 0.0; var n := 0
	for y in a.get_height():
		for x in a.get_width(): var p := a.get_pixel(x, y); var q := b.get_pixel(x, y); d += (absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)) / 3.0; n += 1
	return d / maxf(1.0, n)

## (1.106.0) what 최고 adds as it is seen: the grass hides nothing that lies on the ground, the floors mirror what stands on
## them, the lamps' shadows fall; and none of it a level lower
func _finest_check() -> void:
	var w: World = main.world; var how := RenderingServer.get_current_rendering_method(); var W := get_window().size.x; var H := get_window().size.y
	if how != "forward_plus": _harness("--only=finest draws with Forward+ (run it with --rendering-driver vulkan)", false, how); return
	var still := func(st: int, cam: String) -> void:
		seed(7000 + st); main.command("start %d" % st); await _frames(3); main.command("hudoff"); main.hold = true; Engine.time_scale = 0.0; main.command("cam " + cam); w._lamp_t = 0.0; w.update_world(0.0, 0.0, main.cam.global_position.x, main.cam.global_position.z); await _frames(2)
	var strong := func(img: Image, is_it: Callable) -> int:
		var n := 0
		for y in range(0, H, 2):
			for x in range(0, W, 2): n += int(is_it.call(img.get_pixel(x, y)))
		return n
	var kept := OS.get_environment("SHOTS"); var n_shot := [0]   # (SHOTS=<folder>: the pictures it looks at are kept there)
	var shot := func() -> Image:
		await _frames(3); var im := get_viewport().get_texture().get_image()
		if kept != "": im.save_png("%s/finest_%d.png" % [kept, n_shot[0]]); n_shot[0] += 1
		return im
	# ---- a ring as flat as a warning's and a small thing, on the plain of 3-1: as much of them to be seen with the grass as without
	main.command("gfx high"); await still.call(7, "90 1.62 90 0 -0.3"); var on: bool = Finest.on and w.lawn != null; var laid := Node3D.new(); w.group.add_child(laid)
	var pink := Gfx.unlit(Color(1, 0, 1), true); var ring := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 1.0; tm.outer_radius = 1.25; ring.mesh = tm; ring.scale.y = 0.02; ring.material_override = pink; ring.position = Vector3(90, 0.06, 84.6); laid.add_child(ring)
	var small := MeshInstance3D.new(); small.mesh = Gfx.box(Vector3(0.3, 0.05, 0.1)); small.material_override = pink; small.position = Vector3(90, 0.03, 87.2); laid.add_child(small); var is_pink := func(c: Color) -> bool: return c.r > 0.7 and c.b > 0.7 and c.g < 0.35
	var a: Image = await shot.call(); w.lawn.visible = false; var b: Image = await shot.call(); w.lawn.visible = true; var pa: int = strong.call(a, is_pink); var pb: int = strong.call(b, is_pink)
	var grass := 0; var all := 0
	for y in range(int(H * 0.62), H, 5):
		for x in range(0, W, 5): all += 1; var p := a.get_pixel(x, y); var q := b.get_pixel(x, y); grass += int(absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.06)
	laid.free(); var seen := snappedf(float(grass) / all, 0.01)
	check("최고 (1.106.0): the grass of 3-1 is there at your feet, and hides neither a warning's ring nor a small thing lying in it", on and seen > 0.35 and pb > 300 and pa > pb * 0.97, [on, seen, pa, pb])
	# ---- a red block on stage 3's floor: seen in the floor before it, and not a level lower
	# (and on the ship's since 1.107.0: its plates mirror a picture of the bare room made beforehand, and at 최고 who stands there too; dull ones, and the carpet between them not at all)
	var red := []; Engine.time_scale = 1.0; main.hold = false
	for on_it: Array in [["high", 3, "0 1.62 0 0 -0.35"], ["great", 3, "0 1.62 0 0 -0.35"], ["high", 4, "-43.4 1.62 13.4 0 -0.35"], ["great", 4, "-43.4 1.62 13.4 0 -0.35"]]:
		main.command("gfx " + on_it[0]); await still.call(on_it[1], on_it[2]); var e: Vector3 = main.cam.global_position; var d: Vector3 = -main.cam.global_basis.z; var far := 4.5; Phys.raycast_static(e, Vector3(d.x, 0, d.z).normalized(), 8.0); far = minf(far, Phys.rh_t - 0.6)
		var at := e + Vector3(d.x, 0, d.z).normalized() * far; var box := MeshInstance3D.new(); box.mesh = Gfx.box(Vector3(0.8, 1.2, 0.3)); box.material_override = Gfx.unlit(Color(1, 0, 0), true); box.position = Vector3(at.x, 0.62, at.z); w.group.add_child(box)
		var img: Image = await shot.call(); var foot: Vector2 = main.cam.unproject_position(Vector3(at.x, 0.0, at.z)) * float(W) / float(main.cam.get_viewport().get_visible_rect().size.x)
		var ruddy := func(x0: int, x1: int) -> float:   # how much redder than green the floor is, just before the block or to the side of it (of 255)
			var t := 0.0; var n := 0
			for y in range(int(foot.y + H * 0.045), int(foot.y + H * 0.11), 2):
				for x in range(x0, x1, 2): var c := img.get_pixel(x, y); t += c.r - c.g; n += 1
			return t / n * 255.0
		var fx := int(foot.x); var wide := int(H * 0.04); red.push_back([snappedf(ruddy.call(fx - wide, fx + wide) - ruddy.call(fx - wide * 8, fx - wide * 5), 0.1), w.env.ssr_enabled]); box.free(); Engine.time_scale = 1.0; main.hold = false
	check("...stage 3's floor shows a red block standing on it, upside down, and does not a level lower", red[0][0] > 6.0 and red[0][1] and absf(red[1][0]) < 2.0 and not red[1][1], red)
	check("...and the ship's plates show it too, dull as they are (1.107.0)", red[2][0] - red[3][0] > 2.0 and red[2][1] and not red[3][1], red.slice(2))
	# ---- the docks' lamps: with their shadows some of what they light is darker, none of it lighter. (they had none at first: the
	# engine finds a lamp no place in a shadow map whose quarters are left whole, and does not say so)
	main.command("gfx high"); await still.call(1, "18 2.2 -4 -1.047 -0.21"); var with_them: Image = await shot.call(); for l: OmniLight3D in w.lights: l.shadow_enabled = false
	var without: Image = await shot.call(); var darker := 0; var lighter := 0; all = 0
	for y in range(int(H * 0.45), H, 3):
		for x in range(0, W, 3): all += 1; var k := with_them.get_pixel(x, y).get_luminance() - without.get_pixel(x, y).get_luminance(); darker += int(k < -0.02); lighter += int(k > 0.05)
	check("...and the four nearest lamps of stage 1 cast shadows on the snow and the containers", float(darker) / all > 0.05 and float(lighter) / all < 0.005, [snappedf(float(darker) / all, 0.001), snappedf(float(lighter) / all, 0.001)])
	Engine.time_scale = 1.0; main.hold = false; main.command("hudon"); main.to_menu(); await _frames(2)

## 1.105.0, the computer's own game: what 낮음 gives up for its speed is hardly to be seen, and two flaws of the picture stay
## mended. With both renderers (opengl3, what 낮음 is drawn with; vulkan, every other level's)
func _pc_shot(n := 3) -> PackedByteArray:   # (the finished picture in greys)
	for f in n: await RenderingServer.frame_post_draw
	var im := _picture(); im.convert(Image.FORMAT_L8); return im.get_data()
func _pc_check() -> void:
	var w: World = main.world; var how := RenderingServer.get_current_rendering_method(); var W := get_window().size.x; var H := get_window().size.y
	# ---- every look a stage has drawn ahead behind its briefing (Rehearsal): done, and never to be seen. 2-2 with its rain, held
	# still: its picture before, at each step of it and after (it is kept waiting until the picture stands)
	var R: Rehearsal = main.game.rehearsal; main.command("gfx low"); seed(7022); main.command("start 22"); var held: Node = R._root; R._root = null; await _frames(6)
	main.command("hudoff"); main.hold = true; main.set_process(false); Engine.time_scale = 0.0; await _frames(3)
	var still := await _pc_shot(2); var stir := 0; var steps := 0; R._root = held; var waited := R.busy() and R.shown == 0
	while R.busy() and steps < 200:
		R._at = 0; R.step(); steps += 1; var now := await _pc_shot(1)
		if now != still:
			for k in range(0, now.size(), 2): stir = maxi(stir, absi(now[k] - still[k]))
	check("1.105.0: every look of a stage drawn ahead behind its briefing (%s): begun with the stage, over within a second or so of frames, and nothing of it seen in the picture" % how, waited and R.shown > 60 and steps < 80 and stir < 6 and R.get_child_count() == 0, [waited, R.shown, steps, stir, R.get_child_count()])
	Engine.time_scale = 1.0; main.hold = false; main.set_process(true); main.command("hudon")
	# ---- and what the briefing says of it the first time after the game was installed (Ui.making, 1.106.0): in one line beside
	# the buttons, inside the window, and nothing moves for it
	main.to_menu(); await _frames(2); main.command("brief 1"); await _wait(0.5); main.set_process(false); var ui: Ui = main.ui; ui.making(-1.0); await _frames(2); var go: Rect2 = ui.br_go.get_global_rect(); ui.making(0.34); await _frames(3)
	var line: Rect2 = ui.br_wait.get_global_rect(); var frame: Rect2 = (ui.screens.brief.get_meta("panel") as Control).get_global_rect(); var amiss: Array = ui.audit()
	check("1.106.0: how far a stage's looks are, on its first briefing (%s): one line beside the buttons, inside the window, and nothing moves for it" % how,
		ui.cur == "brief" and ui.br_wait.text.contains("34%") and ui.br_wait.get_line_count() == 1 and frame.encloses(line) and absf(line.get_center().y - go.get_center().y) < 24.0 and ui.br_go.get_global_rect() == go and amiss.is_empty(), [ui.cur, ui.br_wait.text, ui.br_wait.get_line_count(), line, go, frame, amiss])
	ui.making(-1.0); main.set_process(true); main.to_menu(); await _frames(2)
	# ---- the edges of things, four samples a pixel: no black dots along them. A dot: a point darker by more than 20 of 255 than
	# all nine about it in the same picture with one sample a pixel (an edge smoothed lies between what it parts)
	main.command("gfx good"); main.command("start 1"); await _frames(6); main.command("cam -6 1.7 30 0.35 0.18"); await _frames(2); main.command("hudoff"); main.hold = true; Engine.time_scale = 0.0; main.grade.visible = false
	var smooth := await _pc_shot(); RenderingServer.global_shader_parameter_set("yard_edges", 0.0); var flaw := await _pc_shot(); main.picture.set_msaa(Viewport.MSAA_DISABLED); var bare := await _pc_shot(); main.picture.set_msaa(Viewport.MSAA_4X)
	var dots := func(a: PackedByteArray) -> int:
		var n := 0
		for y in range(1, H - 1, 2):
			for x in range(1, W - 1):
				var i := y * W + x; var c := a[i] + 20
				if c < bare[i] and c < bare[i - 1] and c < bare[i + 1] and c < bare[i - W] and c < bare[i + W] and c < bare[i - W - 1] and c < bare[i - W + 1] and c < bare[i + W - 1] and c < bare[i + W + 1]: n += 1
		return n
	var edges := [dots.call(smooth), dots.call(flaw)]
	check("1.105.0: the edges of things smoothed with four samples a pixel (%s): no black dots along them against the sky, as Forward+ had until then (its depth there is the mean of what an edge parts, and the fog and the see-through things took it for a place between the two)" % how,
		edges[0] < 80 and (edges[1] > edges[0] * 6 if how == "forward_plus" else edges[1] < 80), edges)
	# ---- the occlusion on an open plain, looked at slantwise from a crane's height and from your own: nothing. (flat ground shaded itself, in stripes, until then: the third and fourth, its shader as it was)
	main.command("gfx high"); var plain := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(500, 500); plain.mesh = pm; plain.material_override = Gfx.unlit(Color(0.62, 0.62, 0.62), true); w.add_child(plain); plain.position = Vector3(0, 60, 0); await _frames(2); var shade := []; var code: String = w.ao.mat.shader.code
	for was: bool in [false, true]:
		if was: w.ao.mat.shader.code = code.replace("vec2 uv = (floor(at * vsize) + 0.5) / vsize;", "vec2 uv = at;")
		for up: float in [9.0, 1.7]:
			main.command("cam 0 %f 0 0.35 -0.18" % (60.0 + up)); w.ao_layer.visible = true; var on := await _pc_shot(4); w.ao_layer.visible = false; var off := await _pc_shot(); w.ao_layer.visible = true; var n := 0; var all := 0
			for k in range(int(H * 0.55) * W, H * W, 7): all += 1; n += int(absi(on[k] - off[k]) > 2)
			shade.push_back(snappedf(float(n) / all, 0.001))
	w.ao.mat.shader.code = code; plain.free(); Engine.time_scale = 1.0; main.hold = false; main.command("hudon")
	check("1.105.0: the shade in corners (%s) leaves open ground as it is, from a crane's height and from your own; until then it lay there in stripes" % how, shade[0] < 0.002 and shade[1] < 0.002 and maxf(shade[2], shade[3]) > 0.02, shade)
	# ---- 낮음 in every stage, as a computer that needs it draws it (opengl3): each comes out whole, its moon's shadow by the light
	# layer where the whole one has it and about as dark
	if how != "gl_compatibility": main.to_menu(); await _frames(2); return
	var bad := []; var seen := {}; main.command("gfx low")
	for st: int in Store.playable():
		seed(7000 + st); main.command("start %d" % st)
		if main.game.rm != null: main.game.rm.auto = true
		await _frames(3)
		if main.state == "cutscene": main.cut.skip()
		await _frames(4); main.command("hudoff"); main.hold = true; Engine.time_scale = 0.0; var a := await _pc_shot(2); var tones := {}
		for k in range(0, a.size(), 97): tones[a[k]] = true
		var q := [tones.size()]
		if w.shadow_layer.visible and w.toy == null:
			w.shadow_layer.visible = false; var none := await _pc_shot(2); w.shadow_layer.visible = true; w.set_shade_light(false); w.moon_shadow.render_target_update_mode = SubViewport.UPDATE_ALWAYS; var whole := await _pc_shot(2); w.set_shade_light(true)
			var n := 0; var sum := Vector2.ZERO; var d := 0
			for k in range(0, a.size(), 11):
				if none[k] - whole[k] < 5: continue
				n += 1; d += absi(a[k] - whole[k]); sum += Vector2(none[k] - whole[k], none[k] - a[k])
			q.append_array([n, snappedf(float(d) / maxi(n, 1), 0.1), snappedf(sum.y / maxf(sum.x, 1.0), 0.01)])
			if n > 60 and (q[2] > 9.0 or q[3] < 0.4 or q[3] > 1.5): bad.push_back(Store.STAGE_TAG[st])
		if tones.size() < 24: bad.push_back(Store.STAGE_TAG[st])
		seen[Store.STAGE_TAG[st]] = q; Engine.time_scale = 1.0; main.hold = false; main.command("hudon")
	check("1.105.0: 낮음 drawn the light way in every stage: each comes out whole, and where the moon's shadow lies it is the light layer's, as dark as the whole one's or nearly (its mean difference there under 9 of 255)", bad.is_empty() and seen.size() == Store.playable().size(), [bad, seen])
	main.to_menu(); await _frames(2)

## 1.107.0: the docks' containers as they are seen, the owner's "스테이지 1,1-1,1-2 모두 컨테이너 박스가 너무 새것같고 반짝거리고 채도가 너무
## 높아. 고쳐" (YardUltra.CONT_SHADER; their paint and their pictures: run.gd's --only=worn). In the finished picture of each of the
## four stages at the docks, wherever a container is (found by the same picture with them in flat magenta): how strong their
## colours are, how much of them is a strong one, how much glares white; and in stage 1 how much of them their wear changes.
## As they were before, by the compatibility renderer: 0.84, 0.87 and 0.20 in stage 1's view
const WORN_VIEWS := {1: [Vector3(0, 1.6, 11.5), Vector3(-1.5, 1.4, 17.0)], 6: [Vector3(6, 1.7, 9.5), Vector3(-2, 1.9, 18.3)], 5: [Vector3(-14, 1.7, 13), Vector3(-24, 2.0, 3.7)], 24: [Vector3(4, 1.7, 2), Vector3(13.8, 2.2, 6.2)]}
## and at the yellow cranes and the wooden crates (C-ㅁ-13): one of each from nearby, in the snow and on the plain night
const WORN_YARD_VIEWS := {1: {"crane": [Vector3(12.5, 1.7, 11.5), Vector3(15.5, 3.2, 15.4)], "crate": [Vector3(-13.9, 1.5, 8.9), Vector3(-15.3, 0.55, 10.4)]},
	5: {"crane": [Vector3(14, 1.7, 11), Vector3(24, 2.4, 20.8)], "crate": [Vector3(-11.3, 1.5, 29.7), Vector3(-9.9, 0.55, 31.1)]}}
func _worn_check() -> void:
	var w: World = main.world; var how := RenderingServer.get_current_rendering_method(); var size := get_window().size; get_window().size = Vector2i(640, 360)   # (areas of colour are measured: a small picture will do, and Forward+ is slow without a graphics card)
	main.command("gfx high"); var seen := {}; var wear := 0.0; var ok := true; var yard := {}; var yard_ok := true
	var flat := StandardMaterial3D.new(); flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; flat.albedo_color = Color(1, 0, 1); flat.disable_fog = true
	var shot := func() -> Image:
		for f in 2: await RenderingServer.frame_post_draw
		var im := _picture(); im.convert(Image.FORMAT_RGB8); return im
	# how they come out in the picture a: [their share of it, their colour's mean strength, the share of them that is strong, the share that
	# glares, the share that is another colour in the picture b if there is one]. Where they are: the same picture with them in flat magenta
	var measure := func(them: Array, a: Image, b: Image) -> Array:
		var on := [main.grade.visible, w.fog_layer.visible, w.ao_layer.visible, w.shadow_layer.visible]; main.grade.visible = false; w.fog_layer.visible = false; w.ao_layer.visible = false; w.shadow_layer.visible = false
		var was := them.map(func(n: GeometryInstance3D) -> Material: return n.material_override)
		for n: GeometryInstance3D in them: n.material_override = flat
		var at: Image = await shot.call()
		for i in them.size(): (them[i] as GeometryInstance3D).material_override = was[i]
		main.grade.visible = on[0]; w.fog_layer.visible = on[1]; w.ao_layer.visible = on[2]; w.shadow_layer.visible = on[3]
		var its := func(x: int, y: int) -> bool: var c := at.get_pixel(x, y); return c.r > 0.75 and c.b > 0.75 and c.g < 0.35
		var here := 0; var lit := 0; var sum := 0.0; var strong := 0; var glare := 0; var other := 0; var all := 0
		for y in range(1, a.get_height() - 1, 2):
			for x in range(1, a.get_width() - 1, 2):
				all += 1
				if not (its.call(x, y) and its.call(x - 1, y) and its.call(x + 1, y) and its.call(x, y - 1) and its.call(x, y + 1)): continue
				var c := a.get_pixel(x, y); here += 1; glare += int(c.v > 0.85)
				if c.v > 0.1: lit += 1; sum += c.s; strong += int(c.s > 0.6)   # (where it is all but black its colour is nobody's to see)
				if b != null: var d := b.get_pixel(x, y); other += int(maxf(absf(c.r - d.r), maxf(absf(c.g - d.g), absf(c.b - d.b))) > 0.04)
		return [snappedf(float(here) / all, 0.01), snappedf(sum / maxi(lit, 1), 0.001), snappedf(float(strong) / maxi(lit, 1), 0.001), snappedf(float(glare) / maxi(here, 1), 0.001), snappedf(float(other) / maxi(here, 1), 0.01), lit > here * 0.4]
	var look := func(from: Vector3, to: Vector3) -> void:
		var cam: Camera3D = main.cam; cam.fov = 75.0; cam.position = from; cam.look_at(to); main.player.pos = Vector3(from.x, 0.0, from.z)
		for i in 5: w.update_world(0.2, 1.0, 0, 9.0)
	# (1.121.0) the number on the ground from where one stands, 7 m before it: how much darker (on snow; on the wet asphalt lighter) each part of its
	# two figures is than the ground beside it, ten parts round the 0 and five down the 1, as a share of the lighter one: [the least, the mean, all of them]
	var mask := (load("res://art/stage1/stencil_01.webp") as Texture2D).get_image(); var read := {}
	var figures := func(dark: bool) -> Array:
		look.call(Vector3(0, 1.7, 8.0), Vector3(0, 0, 0.6)); var p: Image = await shot.call(); var px := float(p.get_width()) / get_viewport().get_visible_rect().size.x; var into := {}; var by := {}; var out := {}
		for i in 101 * 63:
			var at := Vector2(-2.5 + 0.05 * (i % 101), -1.55 + 0.05 * (i / 101)); var v := mask.get_pixel(int((at.x + 5.0) / 10.0 * mask.get_width()), int((at.y + 2.5) / 5.0 * mask.get_height())).r
			if v > 0.05 and v < 0.6: continue
			var k := "0 %d" % posmod(int(floor((at - Vector2(-1.165, 0)).angle() / TAU * 10.0)), 10) if at.x < 0.06 else "1 %d" % int((at.y + 1.56) / 0.63); var c := p.get_pixelv(Vector2i((main.cam as Camera3D).unproject_position(Vector3(at.x, 0, at.y + 1.0)) * px)); var d: Dictionary = into if v >= 0.6 else by
			d[k] = (d.get(k, Vector2.ZERO) as Vector2) + Vector2(c.get_luminance(), 1.0)
		for k: String in into: var a: float = into[k].x / into[k].y; var b: float = by[k].x / by[k].y; out[k] = snappedf((b - a if dark else a - b) / maxf(maxf(a, b), 0.001), 0.01)
		var l := out.values(); return [l.min(), snappedf(l.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / l.size(), 0.01), out]
	for st: int in WORN_VIEWS:
		seed(7100 + st); main.set_process(true); main.command("start %d" % st); await _frames(3); main.set_process(false); main.view.visible = false; main.ui.visible = false; main.hud.visible = false
		for e in main.enemies.list: e.g.visible = false; e.bar.visible = false
		look.call(WORN_VIEWS[st][0], WORN_VIEWS[st][1])
		var them := w.group.get_children().filter(func(n: Node) -> bool: return n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh.mesh.get_surface_count() == 3)
		var a: Image = await shot.call(); var b: Image = null
		if st == 1:   # (the same with nothing on the paint: no rust, no dirt, no scrapes)
			var none := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); none.fill(Color(0.5, 0.5, 0.5, 0.0)); var clean := ImageTexture.create_from_image(none); var worn := {}
			for n: MultiMeshInstance3D in them:
				for si in 3:
					var m := n.multimesh.mesh.surface_get_material(si) as ShaderMaterial
					if m != null: worn[m] = m.get_shader_parameter("wear"); m.set_shader_parameter("wear", clean)
			b = await shot.call()
			for m: ShaderMaterial in worn: m.set_shader_parameter("wear", worn[m])
		var q: Array = await measure.call(them, a, b)
		seen[Store.STAGE_TAG[st]] = q.slice(0, 4); ok = ok and q[0] > 0.15 and q[5] and q[1] < 0.33 and q[2] < 0.06 and q[3] < 0.02
		if b != null: wear = q[4]
		for what: String in WORN_YARD_VIEWS.get(st, {}):   # (the cranes by their names, so that any look of theirs can be put to this: till 1.121.0 by how big they were, and each is bent now)
			var those := [w.crate_mmi] if what == "crate" else w.group.get_children().filter(func(n: Node) -> bool: return n is MeshInstance3D and n.name.begins_with("Crane_"))
			look.call(WORN_YARD_VIEWS[st][what][0], WORN_YARD_VIEWS[st][what][1]); var y: Array = await measure.call(those, await shot.call(), null)
			yard["%s, %s" % [Store.STAGE_TAG[st], what]] = y.slice(0, 4); yard_ok = yard_ok and y[0] > 0.10 and y[5] and y[1] < 0.42 and y[2] < 0.06 and y[3] < 0.08
		if st == 1 or st == 5: read[Store.STAGE_TAG[st]] = await figures.call(st == 1)
	get_window().size = size; main.set_process(true); main.view.visible = true; main.ui.visible = true; main.hud.visible = true
	check("1.107.0: the docks' containers (%s) are faded and dull in the finished picture of 1, 1-1, 1-2 and 1-3 (the owner's: \"너무 새것같고 반짝거리고 채도가 너무 높아\"): their colour a third of the strongest at most, hardly any of it strong (0.6), hardly any of them glaring white (the share of the picture, the mean strength, the share that is strong, the share that glares)" % how, ok and seen.size() == 4, seen)
	check("1.107.0: and old (%s): rust, dirt, scrapes and patches change what is seen on a fifth of them and more in stage 1's view" % how, wear > 0.2, wear)
	check("1.107.0: the yellow cranes and the wooden crates beside them (%s) are as faded and dull (the owner's \"어\" to \"이것도 같은 느낌으로 낡게 만들까요?\"): their colour's strength 0.42 at most, hardly any of it strong, next to none glaring (measured as the containers are, in 1 and 1-2)" % how, yard_ok and yard.size() == 4, yard)
	check("1.121.0: the number painted on the ground (%s) is worn and still reads 01 in the finished picture, from where one stands before it: every part of both figures stands out from the ground beside it, on the snow of 1 and on the wet asphalt of 1-2 (the owner's \"낡게 해 … 바닥 숫자는01로\")" % how, read.size() == 2 and read.values().all(func(q: Array) -> bool: return (q[2] as Dictionary).size() == 15 and q[0] > 0.03 and q[1] > 0.10), read)
	main.to_menu(); await _frames(2)
