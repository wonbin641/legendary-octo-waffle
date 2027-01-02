extends Node
## A finger on the menus, as on a phone: a window the size of a 2400 x 1080 phone at 420 dpi (2.625 pixels a point), a
## finger pressed, dragged and lifted through Godot's Input (as Android sends it), on the lists the phone app scrolls (the
## weapon layout in the menu and in a stage, the shop, the codex, the settings), on a gun box, a slider and the save-code
## box, and on the fire button in a fight. It needs a real window (a phone's size cannot be had headless):
## xvfb-run -a -s "-screen 0 2400x1080x24" godot --rendering-driver opengl3 --resolution 2400x1080 --path godot res://tests/touch.tscn
## (the 초기화면's checks alone, for a version that runs only the checks of what it changed (CLAUDE.md) and changed only it: ... res://tests/touch.tscn -- --only=title; 1.74.0's,
## the skill game-detail-bar's on the phone: -- --only=skill, after the 초기화면's; 1.93.0's records: -- --only=records, after them too; 1.95.0's 3인칭 and the hero: -- --only=view3, the same; stage 6: -- --only=realm, the same; the elf's scope, stage 6's law: -- --only=law, the same; 1-3's duel, 1.107.0: -- --only=duel, the same; 2-N's machine guns, 1.107.0: -- --only=posts, the same)
## Its final checks (run 50 times or more and never failed: final_check, 1.90.0) are told only by the final test, which runs only when
## the owner says "최종 테스트 돌려" or with the full tests of a version whose middle number is a multiple of 30: the same command with res://tests/final/final_touch.tscn (final/README.md)

const K := 2.625
var fails := 0
var told := 0   # the checks told in this run (ok or FAIL)
var main
## the final test's (final/final_touch.gd sets it, 1.90.0): then the final checks are told and the everyday ones not. An everyday
## run leaves the final checks out (written final_check(...) here) but does their work all the same, so every other check
## sees what it always saw
var final_mode := false

## the ledger of test runs (tests/ledger.gd): each check told, so the ones that have earned the final test can be found
var ledger = preload("res://tests/ledger.gd").new("touch")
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

## the engine's log, heard while the checks run (tests/watch.gd; 1.76.1, the code review's G-1): an error no check expected
## fails the run, as does a run that told no check, an --only that names no block of it, or a run that never ends
var watch = preload("res://tests/watch.gd").new()
const ONLY := ["title", "skill", "records", "view3", "realm", "law", "duel", "posts", "boss"]
const LIMIT_S := 2400.0   # (1.110.0: a whole run in one window takes some twenty minutes by now; 900 till then)
## the run's own checks (watch.verdicts): not in the ledger
func _harness(name: String, ok: bool, info = "") -> void:
	print(("ok   " if ok else "FAIL ") + name + ((" " + str(info)) if str(info) != "" else ""))
	if not ok: fails += 1
func _limit() -> void:
	await get_tree().create_timer(LIMIT_S, true, false, true).timeout
	_harness("the run ended within %d s" % int(LIMIT_S), false, "%d checks told by then" % told)
	print("%d FAILED" % fails); get_tree().quit(1)
## the end of a run: the run's own checks, the ledger written, and the verdict
func _end() -> void:
	for v: Array in watch.verdicts(told): _harness(v[0], v[1], v[2])
	print("%d %s checks told" % [told, "final" if final_mode else "everyday"])
	ledger.save(final_mode); print("ALL OK" if fails == 0 else "%d FAILED" % fails)
	get_tree().quit(1 if fails > 0 else 0)

## what lies behind the menus and round the fight is drawn one frame in thirty here (tests/unseen.gd, 1.102.0): no check of
## this test looks at a picture (aim.tscn's do), and with every one drawn the test did not get through in its LIMIT_S on a
## slow machine. An error in drawing the world is still heard
var unseen = preload("res://tests/unseen.gd").new()
var _nth := 0
func _process(_dt: float) -> void: _nth += 1; unseen.draw(main, _nth % 30 == 1)

func _frames(n := 2) -> void:
	for i in n: await get_tree().process_frame
func _press(p: Vector2) -> void:
	var e := InputEventScreenTouch.new(); e.position = p * K; e.pressed = true; Input.parse_input_event(e); await _frames()
func _lift(p: Vector2) -> void:
	var e := InputEventScreenTouch.new(); e.position = p * K; e.pressed = false; Input.parse_input_event(e); await _frames()
func _tap(p: Vector2) -> void:
	await _press(p); await _lift(p)
## the Esc key pressed and let go, as a keyboard sends it
func _esc() -> void:
	for down in [true, false]:
		var e := InputEventKey.new(); e.keycode = KEY_ESCAPE; e.physical_keycode = KEY_ESCAPE; e.pressed = down; Input.parse_input_event(e); await _frames()
## a finger pressed at p, moved by `by` over ten frames and lifted there
func _drag(p: Vector2, by: Vector2) -> void:
	await _press(p)
	for i in 10:
		var m := InputEventScreenDrag.new(); m.position = (p + by * (i + 1) / 10.0) * K; m.relative = by / 10.0 * K; Input.parse_input_event(m); await _frames(1)
	await _lift(p + by)

func _list() -> ScrollContainer:
	return (main.ui.screens[main.ui.cur] as Control).find_children("*", "ScrollContainer", true, false)[0]
func _room(sc: ScrollContainer) -> int:
	return int(sc.get_v_scroll_bar().max_value - sc.get_v_scroll_bar().page)
func _any_open() -> bool:
	for ob in (main.ui.screens[main.ui.cur] as Control).find_children("*", "OptionButton", true, false):
		if (ob as OptionButton).get_popup().visible: return true
	return false
## the list scrolled from the top by a finger drag up from p (settling for a moment); and whether a gun box opened
func _scrolls(p: Vector2) -> Array:
	var sc := _list(); sc.scroll_vertical = 0; await _frames()
	await _drag(p, Vector2(0, -90)); await get_tree().create_timer(0.5).timeout
	var opened := _any_open()
	for ob in sc.find_children("*", "OptionButton", true, false): (ob as OptionButton).get_popup().hide()
	return [sc.scroll_vertical, opened]

func _layout_checks(where: String) -> void:
	var sc := _list(); var row: Control = sc.get_child(0).get_child(2)
	var on_box: Array = await _scrolls((row.get_child(1) as Control).get_global_rect().get_center())
	var on_num: Array = await _scrolls((row.get_child(0) as Control).get_global_rect().get_center())
	final_check(where + ": a finger dragged up scrolls the weapon layout, from a gun box (which stays shut) or from a slot's number",
		_room(sc) > 40 and on_box[0] > 40 and not on_box[1] and on_num[0] > 40, [_room(sc), on_box, on_num])
	sc.scroll_vertical = 0; await _frames()
	var ob: OptionButton = sc.get_child(0).get_child(1).get_child(1); var c := ob.get_global_rect().get_center()
	await _press(c); var on_press := ob.get_popup().visible; await _lift(c); var pop := ob.get_popup(); var open := pop.visible
	var was = Store.save.loadout[1]
	if open: await _tap(Vector2(pop.position.x + pop.size.x * 0.5, pop.position.y + pop.size.y * 1.5 / pop.item_count))
	final_check(where + ": a tap on slot 2's gun box opens it as the finger lifts (not as it lands), and a tap on its first gun puts that gun in slot 2",
		not on_press and open and was == null and Store.save.loadout[1] == "pistol", [on_press, open, was, Store.save.loadout[1]])

func _ready() -> void:
	OS.add_logger(watch)   # (first: every error from here on is heard)
	_limit()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="): _harness("--only names a block of this test " + str(ONLY), arg.trim_prefix("--only=") in ONLY, arg)
	Store.ephemeral = true   # (nothing the checks write reaches this machine's own save and settings)
	Cloud.mute()   # (whoever is signed in on this machine: the checks' saves go to no account)
	get_window().size = Vector2i(2400, 1080); get_window().content_scale_factor = K
	main = load("res://main.tscn").instantiate(); add_child(main)
	await _frames(3)
	get_window().content_scale_factor = K; Input.emulate_touch_from_mouse = true   # (the window's system has no touch screen: Godot then takes the mouse as one)
	await _frames(2)
	if main.ui.size.x < 800.0 or not DisplayServer.is_touchscreen_available():
		print("FAIL needs a phone-sized window and a touch screen: run under xvfb-run as at the top of this file ", main.ui.size); get_tree().quit(1); return
	var keep_save: Dictionary = Store.save.duplicate(true); var keep_settings: Dictionary = Store.settings.duplicate(true)   # (put back at the end)
	Store.save = Store.save0(); Store.settings.dev = false; Store.settings.god = false; Store.save.money = 100000
	var ui = main.ui; ui.is_touch = true
	# the 초기화면 (1.68.0, the owner's): the game opens on it; its three boxes on the phone, a tap on 이지모드 into the 메인메뉴 in that
	# mode, its chip back; the phone's back button from the 메인메뉴 back to it as well
	var t_open: bool = main.state == "menu" and ui.cur == "title"
	await _frames(); var t_issues: Array = ui.audit()
	var tbs: Array = ["easy", "hard", "login"].map(func(k): return (ui.title_btns[k] as Button).get_global_rect())
	await _tap((tbs[0] as Rect2).get_center()); await _frames(3)
	var t_easy: bool = ui.cur == "menu" and Store.mode() == "easy" and main.guns.auto_fire and main.guns.corpse_shot
	await _tap(ui.mode_chip.get_global_rect().get_center()); await _frames(3); var t_chip: bool = ui.cur == "title"
	await _tap((tbs[1] as Rect2).get_center()); await _frames(3)
	var t_hard: bool = ui.cur == "menu" and Store.mode() == "hard" and not main.guns.auto_fire and not main.guns.corpse_shot
	main._back(); await _frames(); var t_back: bool = ui.cur == "title" and main.state == "menu"
	final_check("the 초기화면 on the phone (1.68.0): the game opens on it, its three boxes on the screen, apart and big enough for a finger; a tap on 이지모드 goes into the 메인메뉴 with auto-fire and the corpse shot on, on 하드모드 with both off; the top line's chip and the back button go back to it",
		t_open and t_issues.is_empty() and tbs.all(func(r): return (r as Rect2).size.x >= 300.0 and (r as Rect2).size.y >= 60.0) and t_easy and t_chip and t_hard and t_back, [t_open, t_issues, tbs, t_easy, t_chip, t_hard, t_back])
	# (on in 이지모드, as the phone app has always played: the finger pressed on its box and moved a little before it is lifted.
	# The words a mouse over the box brings, 1.69.0, do not come with a finger, which Godot passes on as a mouse's too)
	var e_at: Vector2 = (tbs[0] as Rect2).get_center(); await _press(e_at)
	var fd := InputEventScreenDrag.new(); fd.position = (e_at + Vector2(14, 4)) * K; fd.relative = Vector2(14, 4) * K; Input.parse_input_event(fd); await _frames(2)
	var t_no_words: bool = ui.cur == "title" and not ui.title_hint.visible
	await _lift(e_at + Vector2(14, 4)); await _frames(3)
	final_check("a finger on the 초기화면's 이지모드, moved on it before it is lifted, brings none of the words a mouse over it does (1.69.0), and still goes in",
		t_no_words and ui.cur == "menu" and Store.mode() == "easy", [t_no_words, ui.cur, Store.mode()])
	# (1.70.0, the owner's) on a phone's browser, who each mode is for in its box, small, under its name (no mouse to hold over it),
	# whole; on the Android app and a tablet (Store.easy_only: 이지모드 alone there) one box, 게임시작, in the middle and big enough
	# for a finger, into the 메인메뉴 in 이지모드 with auto-fire and the corpse shot on as its two switches start, each of which can
	# be turned off there (its auto-fire still has bugs on the app); the chip names the mode and offers no other
	var p_lines: Array = ["easy", "hard"].map(func(k): return ui.title_sub(k)); var p_ss: int = ui._title_geo()[4]
	var p_whole: bool = ["easy", "hard"].all(func(k): return ui._tw(ui.f_body, ui.TITLE_HINT[k], p_ss) <= (ui.title_btns[k] as Button).size.x - 28.0)
	final_check("1.70.0 (the owner's): on a phone's browser the 초기화면's 이지모드 and 하드모드 have who each is for small under their names, whole",
		p_lines == ["초등학생, 유아 수준입니다", "일반적인 FPS를 해봤습니다"] and p_whole and p_ss <= 13 and ui.hint_in_box(), [p_lines, p_whole, p_ss])
	Store.easy_only = true; main.to_title(); await _frames(3)
	var s_keys: Array = ui.title_btns.keys().filter(func(k): return (ui.title_btns[k] as Button).is_visible_in_tree())
	var s_r: Rect2 = (ui.title_btns.start as Button).get_global_rect(); var s_issues: Array = ui.audit(); var s_mid: Vector2 = ui.get_global_rect().get_center()
	var s_word: String = ui.title_btns.start.get_meta("label"); var s_sub: String = ui.title_sub("start")
	await _tap(s_r.get_center()); await _frames(3)
	var s_in: bool = ui.cur == "menu" and Store.mode() == "easy" and main.guns.auto_fire and main.guns.corpse_shot and ui.mode_chip.text == "이지모드"
	Store.settings.easyAuto = false; main.apply_settings(); var s_auto_off: bool = not main.guns.auto_fire and main.guns.corpse_shot
	Store.settings.easyCorpse = false; main.apply_settings(); var s_both_off: bool = not main.guns.auto_fire and not main.guns.corpse_shot
	Store.settings.easyAuto = true; Store.settings.easyCorpse = true; Store.easy_only = false; main.apply_settings(); main.to_title(); await _frames(2)
	var s_back: bool = ui.title_btns.keys().filter(func(k): return (ui.title_btns[k] as Button).is_visible_in_tree()) == ["easy", "hard", "login"]
	final_check("1.70.0 (the owner's): on the Android app and a tablet the 초기화면 is one box, 게임시작, in the middle and big enough for a finger, into the 메인메뉴 in 이지모드 (auto-fire and the corpse shot on as they start; each can be turned off there); the chip names the mode alone",
		s_keys == ["start"] and s_word == "게임시작" and s_sub == "" and s_issues.is_empty() and s_r.size.x >= 300.0 and s_r.size.y >= 60.0 and s_r.get_center().distance_to(s_mid) < 2.0 \
		and s_in and s_auto_off and s_both_off and s_back, [s_keys, s_word, s_sub, s_issues, s_r, s_mid, s_in, ui.mode_chip.text, s_auto_off, s_both_off, s_back])
	await _tap((tbs[0] as Rect2).get_center()); await _frames(3)   # (into the 메인메뉴 in 이지모드 again, as the checks after go on)
	# 1.85.1 (B-74, the owner's word again): a device signed out by an earlier version is asked once, on the 메인메뉴, whether to
	# start over (Cloud.clean_up): on the phone the dialog whole on the screen, its two buttons big enough for a finger (nothing
	# off it, squeezed, small or on another); 그대로 두기 tapped keeps the progress
	var oo_keep: Dictionary = Store.save.duplicate(true)
	Store.save.money = 500; Store.save.cleared = [1, 2]; Store.persist(); Cloud.left_behind = true; ui.old_out_asked = false
	main.to_title(); await _frames(3); await _tap((tbs[0] as Rect2).get_center()); await _frames(4)
	var oo_q: Array = [ui.cur, ui.dlg_kind]; var oo_issues: Array = ui.audit(); var oo_btns: Array = [ui.dlg_ok.get_global_rect(), ui.dlg_cancel.get_global_rect()]
	await _tap(ui.dlg_cancel.get_global_rect().get_center()); await _frames(3); var oo_kept: Array = [ui.cur, int(Store.save.money), Cloud.left_behind]
	check("1.85.1 (B-74): on the phone, the question a device signed out by an earlier version is asked once on the 메인메뉴 (start over?) is whole on the screen, its two buttons big enough for a finger, nothing off it, squeezed or on another; 그대로 두기 tapped keeps the progress",
		oo_q == ["dlg", "old_out"] and oo_issues.is_empty() and oo_btns.all(func(r): return (r as Rect2).size.x >= 44.0 and (r as Rect2).size.y >= 44.0) and oo_kept == ["menu", 500, false],
		[oo_q, oo_issues, oo_btns, oo_kept])
	Store.save = oo_keep; Store.persist()
	if "--only=title" in OS.get_cmdline_user_args() or "--only=skill" in OS.get_cmdline_user_args() or "--only=records" in OS.get_cmdline_user_args() or "--only=view3" in OS.get_cmdline_user_args() or "--only=realm" in OS.get_cmdline_user_args() or "--only=law" in OS.get_cmdline_user_args() or "--only=duel" in OS.get_cmdline_user_args() or "--only=posts" in OS.get_cmdline_user_args() or "--only=boss" in OS.get_cmdline_user_args():   # (CLAUDE.md: a version that doesn't run the full tests runs the checks of what it changed: here the 초기화면's, or 1.74.0's or 1.93.0's after them)
		if "--only=skill" in OS.get_cmdline_user_args(): await _skill_check()
		if "--only=records" in OS.get_cmdline_user_args(): await _records_check()
		if "--only=view3" in OS.get_cmdline_user_args(): await _view3_check()
		if "--only=realm" in OS.get_cmdline_user_args(): await _realm_check()
		if "--only=law" in OS.get_cmdline_user_args(): await _law_check(); await _forge_check(); await _skills_check(); await _demon_check()
		if "--only=duel" in OS.get_cmdline_user_args(): await _duel_check()
		if "--only=posts" in OS.get_cmdline_user_args(): await _posts_check()
		if "--only=boss" in OS.get_cmdline_user_args(): await _boss_check()
		main.to_menu(); Store.save = keep_save; Store.settings = keep_settings; Store.persist(); Store.persist_settings()
		_end(); return
	# the weapon layout from the menu
	ui.open_sub("loadout"); await _frames(); await _layout_checks("the menu"); ui.close_sub(); await _frames()
	# its toy room's page (1.76.0, the owner's): opened with the toy room picked, its nine toys on a shelf; a tap picks one up and a
	# tap on another changes the two over; a drag that starts on a toy scrolls the shelf and picks nothing up
	var lt_sel: int = ui.sel; ui.sel = Store.ST_TOY; ui.open_sub("loadout"); await _frames(3)
	var lt_issues: Array = ui.audit(); var lt_tab: String = ui.lo_tab
	var lt_pack := func(id: String) -> Button: return _list().find_children("*", "Button", true, false).filter(func(b): return str(b.get_meta("toy", "")) == id and str(b.get_meta("part", "")) == "pack")[0]
	var lt_drag: Array = await _scrolls((lt_pack.call("shotgun") as Control).get_global_rect().get_center())
	var lt_after_drag := [ui.toy_pick, Store.toys() == Toys.ORDER]
	_list().scroll_vertical = 0; await _frames()
	await _tap((lt_pack.call("pistol") as Control).get_global_rect().get_center()); var lt_held: String = ui.toy_pick
	_list().ensure_control_visible(lt_pack.call("lmg")); await _frames()
	await _tap((lt_pack.call("lmg") as Control).get_global_rect().get_center()); var lt_order: Array = Store.toys()
	check("the weapon layout opened with the toy room picked, on a phone: on the toy room's page, nothing out of the window, too small or on top of another; a drag that starts on a toy scrolls the shelf and picks nothing up; a tap picks the dart pistol up, a tap on the gatling changes the two over (1.76.0)",
		lt_tab == "toy" and lt_issues.is_empty() and lt_drag[0] > 40 and lt_after_drag == ["", true] and lt_held == "pistol" and lt_order[0] == "lmg" and lt_order[6] == "pistol" and ui.toy_pick == "",
		[lt_tab, lt_issues, lt_drag, lt_after_drag, lt_held, lt_order])
	Store.save.toys = Toys.ORDER.duplicate(); ui.close_sub(); ui.sel = lt_sel; await _frames()
	# the shop: a drag scrolls from a row's words or from a rent button, and buys nothing; a tap buys once
	ui.shop_ctx = 1; ui.open_sub("shop"); await _frames()
	var sc := _list(); var words: Vector2 = (sc.get_child(0).get_child(2) as Control).get_global_rect().position + Vector2(30, 14)
	var on_words: Array = await _scrolls(words)
	var rent: Button = null
	for b in sc.find_children("*", "Button", true, false):
		if (b as Button).text == "대여" and not (b as Button).disabled: rent = b; break
	sc.scroll_vertical = 0; await _frames(); sc.ensure_control_visible(rent); await _frames()
	var s0 := sc.scroll_vertical; var m0: int = Store.save.money
	await _drag(rent.get_global_rect().get_center(), Vector2(0, -80)); await get_tree().create_timer(0.5).timeout
	var s1 := sc.scroll_vertical; var m1: int = Store.save.money; var r1: Array = (Store.save.rented as Array).duplicate()
	final_check("the shop: a finger dragged up scrolls it from a row's words and from a rent button, and the drag rents nothing",
		on_words[0] > 40 and s1 - s0 > 40 and m1 == m0 and r1.is_empty(), [_room(sc), on_words[0], s0, s1, m0, m1, r1])
	for b in sc.find_children("*", "Button", true, false):
		if (b as Button).text == "대여" and not (b as Button).disabled: rent = b; break
	sc.ensure_control_visible(rent); await _frames(); var s_tap := sc.scroll_vertical; await _tap(rent.get_global_rect().get_center()); await _frames(3)
	var s_after := sc.scroll_vertical
	final_check("the shop: drawn again after the rent, the list stays where it was scrolled to (not sent back to the top)", s_tap > 40 and s_after == s_tap, [s_tap, s_after])
	final_check("the shop: a tap on a rent button rents that gun once", (Store.save.rented as Array).size() == 1 and Store.save.money == m0 - Weapons.rent(Store.save.rented[0]), [Store.save.rented, Store.save.money])
	ui.close_sub(); await _frames()
	# the codex and the settings
	ui.open_sub("codex"); await _frames(); var cr := _list().get_global_rect()
	var cx: Array = await _scrolls(Vector2(cr.get_center().x, cr.position.y + cr.size.y * 0.7)); ui.close_sub(); await _frames()
	ui.open_sub("settings"); await _frames(); var sr := _list().get_global_rect()
	var sx: Array = await _scrolls(Vector2(sr.position.x + 30, sr.position.y + sr.size.y * 0.7))
	final_check("the codex and the settings scroll under a finger", cx[0] > 40 and sx[0] > 40, [cx, sx])
	# the tower's alchemy workshop (6-A's spoils) on a phone: its cards and buttons on the screen, big enough, apart, and the list scrolls
	_list().scroll_vertical = 0; ui.close_sub(); await _frames()
	Store.save.raid = RaidLoot.blank(); Store.save.raid.mat = {"heart": 12, "shard": 20, "sulfur": 30}; Store.save.raid.coins = 2000; Store.save.raid.relics = ["rl_ward"]; Store.save.raid.boxes = 1
	ui.open_sub("workshop"); await _frames(3); var ws_issues: Array = ui.audit(); var wr := _list().get_global_rect()
	var wx: Array = await _scrolls(Vector2(wr.get_center().x, wr.position.y + wr.size.y * 0.7))
	final_check("the tower's alchemy workshop on a phone: nothing off the screen, squeezed, on top of another or smaller than a finger, and its list scrolls under a finger", ws_issues.is_empty() and wx[0] > 40, [ws_issues.slice(0, 6), wx])
	_list().scroll_vertical = 0; await _frames(); Store.save.raid = RaidLoot.blank()
	ui.close_sub(); await _frames(); ui.open_sub("settings"); await _frames()
	_list().scroll_vertical = 0; await _frames()
	var sl: HSlider = (ui.screens.settings as Control).find_children("*", "HSlider", true, false)[0]; var g := sl.get_global_rect()
	var v_to := sl.min_value + (sl.max_value - sl.min_value) * 0.8
	await _drag(Vector2(g.position.x + g.size.x * 0.3, g.get_center().y), Vector2(g.size.x * 0.5, 0))
	final_check("a settings slider follows a finger along it, and the list stays put", absf(sl.value - v_to) < (sl.max_value - sl.min_value) * 0.08 and _list().scroll_vertical == 0, [sl.value, v_to])
	ui.close_sub(); await _frames()
	ui.open_dialog("load"); await _frames(); ui.dlg_in.release_focus(); await _frames(); await _tap(ui.dlg_in.get_global_rect().get_center())
	final_check("the save-code box takes a finger's tap (and so the phone's keyboard)", ui.dlg_in.has_focus()); ui.close_sub(); await _frames()
	# the account's screens under a finger (with a stand-in server that answers nothing: no request leaves this machine)
	Cloud.store_key = "account_check"; Cloud.base = "http://check"; Cloud.transport = func(_m: String, _p: String, _b, _t: String) -> Dictionary: return {"status": 0, "json": {}}
	var named := func(t: String) -> Button:
		for b in (ui.screens[ui.cur] as Control).find_children("*", "Button", true, false):
			if (b as Button).text == t and (b as Button).is_visible_in_tree(): return b
		return null
	ui.show_screen("menu"); ui.open_sub("settings"); await _frames(); _list().scroll_vertical = 0; await _frames()
	await _tap((named.call("로그인 · 회원가입") as Button).get_global_rect().get_center())
	var ac_open: bool = ui.cur == "account" and ui.ac_mode == "in"; var ac_issues := {"in": ui.audit()}
	ui.ac_id.release_focus(); ui.ac_pw.release_focus(); await _frames()
	await _tap(ui.ac_pw.get_global_rect().get_center()); await _frames(3)
	var box_top: float = ui.ac_pw.get_global_rect().position.y - _list().get_global_rect().position.y; var box_on: bool = ui.ac_pw.has_focus()
	for ch in "ab1":
		for down in [true, false]:
			var ke := InputEventKey.new(); ke.unicode = ch.unicode_at(0); ke.keycode = ch.to_upper().unicode_at(0) as Key; ke.pressed = down; Input.parse_input_event(ke); await _frames(1)
	var typed: String = ui.ac_pw.text
	var to_up: Button = named.call("회원가입"); _list().ensure_control_visible(to_up); await _frames(); await _tap(to_up.get_global_rect().get_center())
	var up_open: bool = ui.ac_mode == "up" and ui.ac_pw2 != null; _list().scroll_vertical = 0; await _frames(); ac_issues["up"] = ui.audit()
	ui._account_mode("rc"); await _frames(); ac_issues["rc"] = ui.audit()
	ui.ac_code = "ABCD-EFGH-JKLM-NPQR"; ui.ac_mode = "code"; ui.render_account(); await _frames(); ac_issues["code"] = ui.audit()
	main._back(); await _frames(); var code_stays: bool = ui.cur == "account" and ui.ac_mode == "code"   # (the phone's back button)
	ui.ac_code = ""; Cloud.id = "finger_kid"; Cloud.token = "t"; ui.ac_mode = "me"; ui.render_account(); await _frames(); ac_issues["me"] = ui.audit()
	ui._account_mode("del"); await _frames(); ac_issues["del"] = ui.audit()
	Cloud.ask = {"data": Store.save0(), "rev": 3, "updated": 1795000000}; ui.render_account(); await _frames(); ac_issues["ask"] = ui.audit()
	main._back(); await _frames(); var ask_shut: bool = ui.cur == "settings"
	Cloud.mute(); Cloud.store_key = "account"; ui.back(); await _frames()
	final_check("the account's screens on the phone: the way in from the settings by a tap; in every one of them nothing off the screen, squeezed, overlapping or too small to press; a tapped box takes the finger (and so the phone's keyboard), goes to the top of the list clear of it, and takes what is typed; the recovery code is not put away by the back button, the question of which progress is",
		ac_open and ac_issues.values().all(func(a): return (a as Array).is_empty()) and box_on and box_top < 12.0 and typed == "ab1" and up_open and code_stays and ask_shut and ui.cur == "menu", [ac_open, ac_issues, box_on, box_top, typed, up_open, code_stays, ask_shut, ui.cur])
	# a fight: the finger works the touch controls, and its mouse copy neither aims, fires nor grabs the pointer
	Store.save.rented = []; Store.save.loadout = ["pistol", null, null, null, null, null, null]
	main.command("start 1"); await get_tree().create_timer(0.8).timeout
	await _tap(Vector2(450, 200)); await get_tree().create_timer(0.2).timeout
	var fire: Vector2 = main._touch_buttons().fire[0]; var sh0: int = main.guns.shots
	await _press(fire); await get_tree().create_timer(0.4).timeout; var held: bool = main.guns.trigger; var lit: bool = main.btn_down.has("fire"); await _lift(fire); await get_tree().create_timer(0.2).timeout
	final_check("in a fight a tap turns the touch controls on and the fire button fires while held, the mouse left free",
		main.look_mode == "touch" and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and held and not main.guns.trigger and main.guns.shots - sh0 >= 1, [main.look_mode, held, main.guns.shots - sh0])
	var rl: Vector2 = main._touch_buttons().reload[0]; await _press(rl); var rl_lit: bool = main.btn_down.has("reload"); await _lift(rl)
	check("every round button is drawn pressed while a finger is on it (before 1.65.0 the fire and aim buttons only), and let go as the finger lifts",
		lit and not main.btn_down.has("fire") and rl_lit and not main.btn_down.has("reload"), [lit, rl_lit, main.btn_down])
	# stage 2's zombie corpse shot (Guns._corpse_shot): until 1.68.0 the phone's own setting, on at first; since then 이지모드's,
	# with auto-fire (the owner's): on in 이지모드, off in 하드모드, and a player who never chose plays as before (on)
	# (the jab at a crate in reach stays the touch screen's in both modes)
	# (1.70.0, the owner's: a phone's browser keeps auto-fire on in 이지모드, its corpse shot can be turned off; 하드모드 has
	# neither. The save's progress read as the other mode's for the check, as nothing is swapped in a fight: Store.align)
	var keep_m := [Store.save.get("mode", ""), Store.save.get("mode_t", 0), Store.save.get("top", "")]; var keep_af = Store.settings.get("autoFire", false)
	Store.save.mode = ""; Store.save.erase("top"); Store.settings.autoFire = Store.settings0(true).autoFire; main.apply_settings()   # (as a new player on the phone has it)
	var cs_new: bool = main.guns.corpse_shot and main.guns.auto_fire and main.guns.auto_jab; Store.settings.autoFire = keep_af
	Store.save.top = "hard"; main.apply_settings(); var cs_off: bool = not main.guns.corpse_shot and not main.guns.auto_fire and main.guns.auto_jab
	Store.save.top = "easy"; main.apply_settings(); var cs_on: bool = main.guns.corpse_shot and main.guns.auto_fire and main.guns.auto_jab and not main.guns.calm
	Store.settings.easyCorpse = false; main.apply_settings(); var cs_switch: bool = not main.guns.corpse_shot and main.guns.auto_fire; Store.settings.easyCorpse = true
	Store.save.mode = keep_m[0]; Store.save.mode_t = keep_m[1]; Store.save.top = keep_m[2]; main.apply_settings()
	check("on the phone the zombie corpse shot comes with 이지모드 (with auto-fire), and is off in 하드모드; one who never chose plays on with it, as the phone app did; the jab at a crate stays on in both; 1.70.0: 이지모드's corpse shot turned off by its switch leaves auto-fire on, and a touch screen's view kicks as before",
		cs_new and cs_off and cs_on and cs_switch, [main.look_mode, cs_new, cs_off, cs_on, cs_switch])
	# a finger on the jump or the down button (flying) as the pause comes, lifted only in the pause: let go with the pause, so
	# neither stays held when the fight goes on (bug-note 14: it once flew on up, or down, by itself)
	main.player.jet_on = true; main.player.jet_t = 10.0; await _frames(); var tb: Dictionary = main._touch_buttons(); var still := []   # (flying, with fuel: the down button shows)
	for bn in ["jump", "down"]:
		var bp: Vector2 = tb[bn][0]
		await _press(bp); var on: bool = main.player.in_up if bn == "jump" else main.player.in_down
		main.pause_game(); await _frames(); await _lift(bp); main.resume_game(); await _frames()
		still.push_back([on, main.player.in_up or main.player.in_down])
	main.player.jet_end()
	final_check("a finger on the jump or the down button as the pause comes is let go with it: neither stays held when the fight goes on", still == [[true, false], [true, false]], still)
	# the pause of a stage: no shop in a fight (1.76.0, the owner's: "게임 중간에 상점에 들어가서 살 수 없게해. 무기, 아이템, 총알 모두")
	main.pause_game(); await get_tree().create_timer(0.4).timeout
	var p_shop: bool = _named(ui.screens.pause, "상점") != null; var p_issues: Array = ui.audit(); main.command("screen shop"); await _frames(); var p_stay: String = ui.cur
	# the weapon layout in the pause of a stage (where it was first seen not to scroll)
	ui.open_sub("loadout"); await _frames(); var p_rent: bool = _named(ui.screens.loadout, "무기 대여") != null
	check("1.76.0 (the owner's: no shop in a fight) on the phone: a stage's pause has no 상점 (nothing off it, squeezed or on another), the shop asked for anyway changes nothing, and 무기 편성 from it has no 무기 대여",
		not p_shop and p_issues.is_empty() and p_stay == "pause" and not p_rent, [p_shop, p_issues, p_stay, p_rent])
	await _layout_checks("a stage's pause")
	# there, emptied, the layout is not shut by the phone's back button or by Esc either (as by 완료); with a gun put back, Esc shuts it
	var lo_keep: Array = (Store.save.loadout as Array).duplicate(); Store.save.loadout = [null, null, null, null, null, null, null]; ui.render_loadout(); await _frames()
	main._back(); await _frames(); var by_back: String = ui.cur
	await _esc(); var by_esc: String = ui.cur
	Store.save.loadout = lo_keep; await _esc()
	final_check("in a fight the emptied weapon layout stays open by the phone's back button and by Esc (as by 완료); with a gun put back, Esc shuts it",
		by_back == "loadout" and by_esc == "loadout" and ui.cur == "pause", [by_back, by_esc, ui.cur])
	# the toy room on the phone: its modes are packages on a shelf (a tap tears one open), and in the fight the paper map is the map button
	main.to_menu(); await _frames(); Store.settings.toyMode = "sweep"; ui.open_brief(9); await _frames(4)
	var packs: Array = ui.br_modes.get_children().filter(func(c): return c.has_meta("mode")); var view := Rect2(Vector2.ZERO, ui.size); var shelf_rows := {}; var in_sight := true
	for c in packs: shelf_rows[roundi((c as Control).global_position.y)] = true; in_sight = in_sight and view.encloses((c as Control).get_global_rect())
	Snd.keep_log = true; Snd.played.clear(); var rush_pack: Control = packs.filter(func(c): return c.get_meta("mode") == "rush")[0]
	await _tap(rush_pack.get_global_rect().get_center()); await _frames(4); Snd.keep_log = false
	final_check("stage 5's briefing on the phone: the four modes are packages on one shelf, all in sight; a tap on one tears it open (the rip) and the room is built for that mode",
		packs.size() == 4 and shelf_rows.size() == 1 and in_sight and Store.settings.toyMode == "rush" and main.game.tm != null and main.game.tm.key == "rush" and Snd.played.has("toy_rip") and ui.br_title.text.contains("배터리 쟁탈전"),
		[packs.size(), shelf_rows.size(), in_sight, Store.settings.toyMode, ui.br_title.text])
	main.command("start 9"); await get_tree().create_timer(0.8).timeout; await _tap(Vector2(450, 200)); await get_tree().create_timer(0.2).timeout
	var paper: Rect2 = main._touch_rects().map; var lay: Dictionary = ToyHud.layout(main.hud.size, true, main.safe_in); var under: Array = []
	var ctl: Dictionary = main.command("touchlayout")   # (every touch control with all its pills out, as rectangles)
	for k in ctl:
		if k == "size" or k == "map": continue
		var ctl_r := Rect2(ctl[k][0], ctl[k][1], ctl[k][2], ctl[k][3])
		for piece in ["battery", "tray", "map"]:
			if (lay[piece] as Rect2).intersects(ctl_r): under.push_back([piece, k])
	await _tap(paper.get_center()); await _frames(4); var map_open: bool = ui.cur == "map"
	final_check("in the toy room's fight the paper map at the top right is the map button (a tap on it opens the tactical map), and the battery, the tray and the map lie under none of the touch controls",
		paper == lay.map and paper.size.x > 46.0 and map_open and under.is_empty(), [paper, ui.cur, under])
	if map_open: main.close_map(); await _frames()
	# stage 5's things to throw on the phone (1.61.0): three round buttons of their own, each saying how many are left; a tap throws one
	var thr_b: Dictionary = main._touch_buttons(); var thr_words := []
	for thr_k: String in Throws.KINDS: thr_words.push_back(str(thr_b[thr_k][2]) if thr_b.has(thr_k) else "")
	var thr_left0: int = int(main.guns.throws.left[Throws.SNAP]); Snd.keep_log = true; Snd.played.clear()
	await _tap(thr_b[Throws.SNAP][0]); await _frames(2)
	var thr_kind: String = main.guns.throws.kind; var thr_left1: int = int(main.guns.throws.left[Throws.SNAP]); var thr_word1 := str(main._touch_buttons()[Throws.SNAP][2])
	await get_tree().create_timer(0.9).timeout; var thr_heard: bool = Snd.played.has("toy_throw"); Snd.keep_log = false
	final_check("stage 5's things to throw on the phone (1.61.0): three round buttons of their own, each saying how many are left (%s); a tap on 콩알탄 throws a snap (its whoosh heard) and its button counts one fewer (%s)" % [", ".join(thr_words), thr_word1],
		thr_words == ["콩알탄 4", "캔폭탄 2", "지우개 2"] and thr_kind == Throws.SNAP and thr_left1 == thr_left0 - 1 and thr_word1 == "콩알탄 %d" % (thr_left0 - 1) and thr_heard,
		[thr_words, thr_kind, thr_left0, thr_left1, thr_word1, thr_heard])
	await _realm_check()
	Store.settings.realmMode = "solo"
	# the board on the phone (the owner's, 1.57.0): a tap on a stage's little dot starts it at once, past its briefing; a tap on the
	# label box under the dot only picks it (the menu stays, its details beside the board); a locked stage's dot only picks it
	Store.save = Store.save0(); main.to_menu(); await _frames(3)
	ui.page_to(1); await _frames()   # (the menu shows again on the page with 6-1, the stage begun last: stage 1's turned to, 1.66.0)
	var bd_b: Button = ui.stage_btns[1]; var bd_dot: Vector2 = ui.board.global_position + ui._node_pos(1)
	var bd_box: Vector2 = bd_b.global_position + Vector2(bd_b.size.x / 2.0, 22.0 + ui._dot_r(1) + 4.0 + 18.0)
	ui.sel = 2; ui.refresh_menu(); await _frames()
	await _tap(bd_box); await _frames(3)
	var bd_picked: bool = ui.sel == 1 and main.state == "menu" and ui.cur == "menu"
	# (4-3 on the board's second page, a phone's, since 1.66.0: turned to with its arrow, and back)
	await _tap(ui.pg_next.get_global_rect().get_center()); await get_tree().create_timer(0.4).timeout
	var bd_page: bool = ui.page == 1 and (ui.stage_btns[15] as Button).visible and not (ui.stage_btns[1] as Button).visible
	await _tap(ui.board.global_position + ui._node_pos(15)); await _frames(3)
	var bd_locked: bool = ui.sel == 15 and not Store.stage_open(15) and main.state == "menu" and ui.cur == "menu"
	await _tap(ui.pg_prev.get_global_rect().get_center()); await get_tree().create_timer(0.4).timeout
	var bd_page0: bool = ui.page == 0 and (ui.stage_btns[1] as Button).visible
	ui.sel = 2; ui.refresh_menu(); await _frames()
	await _tap(bd_dot); await _frames(4)
	var bd_started: bool = main.state != "menu" and main.game.stage == 1 and main.game.deployed and ui.cur != "brief"
	check("the board on the phone (1.57.0): a tap on a stage's dot starts it at once, past its briefing; a tap on its label box under the dot only picks it, and so does a locked stage's dot (4-3's, on the board's second page: its arrow turns to it, 1.66.0)",
		bd_picked and bd_page and bd_locked and bd_page0 and bd_started, [bd_picked, bd_page, bd_locked, bd_page0, main.state, main.game.stage, ui.cur, ui.sel])
	# a finger drawn sideways over the board turns its page, and the stage it began on is not picked; a short slide picks nothing
	# (1.66.0); the menu on the phone with nothing off the screen, squeezed, too small for a finger or lying on another, on either page
	main.to_menu(); await _frames(3); ui.sel = 1; ui.refresh_menu(); await _frames()
	var bs_b: Button = ui.stage_btns[2]; var bs_at: Vector2 = bs_b.global_position + Vector2(bs_b.size.x / 2.0, bs_b.size.y - 20.0)
	await _drag(bs_at, Vector2(-110, 0)); await get_tree().create_timer(0.4).timeout
	var bs_next: bool = ui.page == 1 and ui.sel == 1
	var bs_issues := {"1": ui.audit()}
	await _drag(ui.board.global_position + Vector2(ui.board.size.x * 0.3, ui.board.size.y * 0.6), Vector2(110, 0)); await get_tree().create_timer(0.4).timeout
	var bs_back: bool = ui.page == 0 and ui.sel == 1
	await _drag(bs_at, Vector2(-26, 0)); await get_tree().create_timer(0.4).timeout
	var bs_short: bool = ui.page == 0 and ui.sel == 1
	bs_issues["0"] = ui.audit(); ui.sel = 5; ui.refresh_menu(); await _frames(); bs_issues["5"] = ui.audit()
	check("a finger drawn sideways over the board on the phone turns its page (and back), the stage it began on not picked; a short slide picks nothing (1.66.0)",
		bs_next and bs_back and bs_short, [bs_next, bs_back, bs_short, ui.page, ui.sel])
	check("the 작전 menu on the phone (1.66.0): nothing off the screen, squeezed, smaller than a finger or lying on another, on either page of the board and with a shut stage picked",
		bs_issues.values().all(func(v): return (v as Array).is_empty()), bs_issues)
	ui.sel = 2; ui.refresh_menu()
	await _skill_check()
	await _records_check()   # (1.93.0: last, so no check before it sees anything else)
	await _view3_check()   # (1.95.0: 3인칭 and the hero, after them all)
	await _law_check()   # (1.101.0: the elf's scope)
	await _forge_check()   # (1.102.0: the dwarf's giant turret)
	await _skills_check()   # (1.107.0: the elf's 바람걸음 and the orc's 전쟁의 포효)
	await _duel_check()   # (1-3's duel, 1.107.0)
	await _posts_check()   # (1.107.0: 2-N's machine guns)
	await _boss_check()   # (1.111.0: a boss's page in the enemy book)
	main.to_menu(); Store.save = keep_save; Store.settings = keep_settings; Store.persist(); Store.persist_settings()
	_end()

## stage 6 on the phone (a block of its own since 1.101.0, run in its place among the rest; alone: -- --only=realm): the
## heat bar over a pill, on your own in 6-1 and 6-B, 6-1's team battle, 6-2, 6-A and 6-1's siege struck down
func _realm_check() -> void:
	var ui = main.ui
	# the machine gun's heat bar on the phone (1.34.0): while it is warm in your hands, low in the middle (here lifted over the pill
	# for riding: on the savanna, beside a zebra; over the alchemist's bomb's of stage 6 with your guns till stage 6's law), its words
	# with it, under none of the touch controls
	main.command("start 3"); await get_tree().create_timer(0.8).timeout; await _tap(Vector2(450, 200)); await get_tree().create_timer(0.2).timeout
	main.player.invuln = 1e9; var hb_z: Array = main.enemies.list.filter(func(e): return e.alive and e.type == "zebra"); var hb_e = hb_z[0] if not hb_z.is_empty() else null
	if hb_e != null: hb_e.caged = false; hb_e.release_t = 0.0
	var hb_g = main.guns; var hb_cur: String = hb_g.cur; hb_g.cur = "lmg"; await _frames(2)
	hb_g.wstate.lmg.heat = 0.5; hb_g.wstate.lmg.cool_t = 99.0
	for i in 200:   # (till the bar is full up, the zebra kept beside: it walks off)
		if hb_e != null: main.player.pos = hb_e.pos + Vector3(1.4, 0, 0); main.player.yaw = PI * 0.5
		await _frames(1)
		if main.hudd.heat_a > 0.95 and main._touch_pills().has("car"): break
	var hb_s: Vector2 = main.hud.size; var hb_r: Rect2 = main.hudd.heat_where(hb_s, true); var hb_foot := Rect2(hb_r.position.x, hb_r.position.y - 26.0, hb_r.size.x + 52.0, hb_r.size.y + 26.0)
	var hb_under := []; var hb_p: Dictionary = main._touch_pills(); var hb_tr: Dictionary = main._touch_rects(); var hb_tb: Dictionary = main._touch_buttons()
	for k in hb_p:
		if (hb_p[k][0] as Rect2).intersects(hb_foot): hb_under.push_back(k)
	for k in ["pad", "pause", "map"]:
		if (hb_tr[k] as Rect2).intersects(hb_foot): hb_under.push_back(k)
	for k in hb_tb:
		if Rect2(hb_tb[k][0] - Vector2.ONE * float(hb_tb[k][1]), Vector2.ONE * float(hb_tb[k][1]) * 2.0).intersects(hb_foot): hb_under.push_back(k)
	var hb_free: Rect2 = Hud.heat_rect(hb_s, true)   # (where it would lie with nothing there)
	check("the machine gun's heat bar on the phone: shown while it is warm in your hands, a third of the screen wide low in the middle (here over the pill for riding a zebra), under none of the touch controls",
		main.hudd.heat_a > 0.9 and absf(hb_r.size.x - hb_s.x / 3.0) < 0.01 and absf(hb_r.get_center().x - hb_s.x / 2.0) < 0.01 and hb_r.position.y > hb_s.y * 0.6 and hb_under.is_empty() and hb_p.has("car") and hb_r.position.y < hb_free.position.y,
		[hb_r, hb_free, hb_under, main.hudd.heat_a, hb_p.keys()])
	hb_g.wstate.lmg.heat = 0.0; hb_g.wstate.lmg.cool_t = 0.0; hb_g.cur = hb_cur; main.player.invuln = 0.0
	# on your own on the phone, 6-1 and 6-B alike (단독 모드, stage 6's law, 1.101.0; 6-1 went by the round button 교대 from one people to
	# the next until it, and 6-B was your guns' with a pill for the alchemist's bomb): the people picked, its own nine round buttons
	# and no more, all on the screen and clear of one another and of the arrows; its bomb is one of them, and counts how many are left
	Store.settings.realmMode = "solo"; Store.settings.altarMode = "solo"; Store.settings.realmRace = "dwarf"; var lo_seen := {}
	for lo_s: int in [10, 16]:
		main.command("start %d" % lo_s); await get_tree().create_timer(0.8).timeout; await _tap(Vector2(450, 200)); await get_tree().create_timer(0.2).timeout
		var lo_rm = main.game.rm; var lo_me = lo_rm.me; lo_rm.log_on = true; lo_me.inv = 1e9
		var lo_b: Dictionary = main._touch_buttons(); var lo_clash := _apart(lo_b)
		var lo_w0 := str(lo_b.bomb[2]) if lo_b.has("bomb") else ""; var lo_n0: int = lo_me.bombs; await _tap(lo_b.bomb[0]); await _frames(2)
		lo_seen[lo_s] = [lo_rm.mode is ModeLone, lo_me.race, main._touch_pills().keys(), lo_b.keys().size(), lo_b.has("switch"), lo_clash, lo_me.bombs == lo_n0 - 1, lo_w0 != str(main._touch_buttons().bomb[2]), lo_rm.log.filter(func(q): return q[0] == "bomb").size()]
	check("on your own on the phone, 6-1 and 6-B alike (단독 모드): the people picked (the dwarf) with its own nine round buttons, on the screen and clear of one another and of the arrows, no button to change it for another and no pill of the gun battle's alchemist's bomb; a tap on its bomb's button throws one, and the button counts",
		lo_seen.values().all(func(q): return q == [true, "dwarf", [], 9, false, [], true, true, 1]), lo_seen)
	# stage 6-1's team battles on the phone: the altar is a button while the round is made ready; the round buttons are the
	# people's own (attack, special, Shift, bomb, ultimate, dagger, parry) and lie clear of one another and of the arrows
	Store.settings.realmMode = "sanctum"; Store.settings.realmRace = "orc"
	main.command("start 10"); await get_tree().create_timer(0.8).timeout; await _tap(Vector2(450, 200)); await get_tree().create_timer(0.2).timeout
	var rmt = main.game.rm; var rme = rmt.me; rmt.log_on = true
	var ap: Dictionary = main._touch_pills(); var a_has := ap.has("altar")
	if a_has: await _tap((ap.altar[0] as Rect2).get_center()); await _frames(4)
	var alt_open: bool = ui.cur == "altar"
	if alt_open: main.close_altar(); await _frames()
	rmt.mode.set_phase("fight"); rmt.ai_off = true; rmt.look.base_shield(false); await _frames(2)
	var rb: Dictionary = main._touch_buttons(); var scr := Rect2(Vector2.ZERO, main.hud.size); var clash := []
	var names: Array = rb.keys()
	for i in names.size():
		var bp1: Vector2 = rb[names[i]][0]; var br1: float = rb[names[i]][1]
		if not scr.grow(-2.0).encloses(Rect2(bp1 - Vector2.ONE * br1, Vector2.ONE * br1 * 2.0)): clash.push_back([names[i], "off"])
		if (main._touch_rects().pad as Rect2).grow(br1).has_point(bp1): clash.push_back([names[i], "pad"])
		for j in range(i + 1, names.size()):
			if bp1.distance_to(rb[names[j]][0]) < br1 + float(rb[names[j]][1]) + 2.0: clash.push_back([names[i], names[j]])
	var labels := [str(rb.fire[2]), str(rb.ads[2]), str(rb.melee[2]), str(rb.swap[2])]
	var noted := func(w: String) -> int: return rmt.log.filter(func(q): return q[0] == w).size()
	rmt.log.clear()
	await _tap(rb.skill[0]); await _frames(4); var t_skill: int = noted.call("skill")
	await _tap(rb.bomb[0]); await _frames(2); var t_bomb: int = noted.call("bomb")
	await _tap(rb.melee[0]); await _frames(2); var t_cut: bool = rme.dag_t > 0.0
	await _tap(rb.swap[0]); await _frames(2); var t_parry: bool = rme.parry_t > 0.0 or rme.parry_cd > 9.0
	await _press(rb.ads[0]); await _frames(3); var t_alt: bool = rme.alt_cd > 0.0; await _lift(rb.ads[0])
	await _press(rb.fire[0]); await get_tree().create_timer(0.5).timeout; var t_swing: int = noted.call("swing"); await _lift(rb.fire[0])
	rme.gauge = Races.full(rme.race); await _frames(2); var ult_word := str(main._touch_buttons().ult[2]); await _tap(rb.ult[0]); await _frames(2); var t_ult: int = noted.call("ult")
	final_check("stage 6-1's team battle on the phone: while the round is made ready a button opens the rune altar; then the round buttons are the people's own (attack, special, Shift, bomb, ultimate, dagger, parry, jump, load), all on the screen and clear of one another and of the arrows, and each does what it says",
		a_has and alt_open and names.size() == 9 and clash.is_empty() and labels == ["공격", "특수", "단검", "튕기기"] and t_skill == 1 and t_bomb == 1 and t_cut and t_parry and t_alt and t_swing >= 1 and ult_word.begins_with("비기") and t_ult == 1,
		[a_has, alt_open, names, clash, labels, t_skill, t_bomb, t_cut, t_parry, t_alt, t_swing, ult_word, t_ult])
	# stage 6-2 on the phone: the same round buttons; the rune altar's button while you get ready, and in the fight only by
	# your own people's landmark
	Store.settings.realmRace = "elf"
	main.command("start 11"); await get_tree().create_timer(0.8).timeout; await _tap(Vector2(450, 200)); await get_tree().create_timer(0.2).timeout
	var pm = main.game.rm; var pme = pm.me
	var p_prep: bool = main._touch_pills().has("altar")
	pm.mode.set_phase("fight"); pm.ai_off = true; await _frames(2)
	var p_home: bool = main._touch_pills().has("altar")
	main.player.pos = Vector3(0.0, 0.0, -30.0); pme.pos = main.player.pos; await _frames(2)
	var p_away: bool = main._touch_pills().has("altar")
	var pb: Dictionary = main._touch_buttons()
	final_check("stage 6-2 on the phone: the same nine round buttons as the team battles; the rune altar's button while you get ready, and in the fight only by your own landmark",
		p_prep and p_home and not p_away and pb.size() == 9, [p_prep, p_home, p_away, pb.keys()])
	# stage 6-A on the phone (stage 6's law, 1.101.0: a tenth button, 교대, went from one of the party to the next until it): the
	# same nine; the rune altar's button by the camp's altar only; down for good, one button, 관전, big enough for a finger, where
	# the round buttons were, a tap on which looks on with the next of those still standing; the arrows take no finger then
	Store.settings.realmRace = "elf"
	main.command("start 13"); await get_tree().create_timer(0.8).timeout; await _tap(Vector2(450, 200)); await get_tree().create_timer(0.2).timeout
	var qm = main.game.rm; qm.ai_off = true; await _frames(2)
	var qb: Dictionary = main._touch_buttons(); var q_clash := _apart(qb); var q_first = qm.me
	main.player.pos = main.world.road.altar_at + Vector3(0, 0, 1.6); qm.me.pos = main.player.pos; await _frames(2)
	var q_altar: bool = main._touch_pills().has("altar")
	main.player.pos = DemonRoad.CHECK[1]; qm.me.pos = main.player.pos; await _frames(2)
	var q_road: bool = main._touch_pills().has("altar")
	check("stage 6-A on the phone: the same nine round buttons (none to go into another of the party, stage 6's law), all on the screen and clear of one another and of the arrows; the rune altar's button by the camp's altar, not out on the road",
		qb.size() == 9 and not qb.has("switch") and q_clash.is_empty() and q_altar and not q_road, [qb.keys(), q_clash, q_altar, q_road])
	qm.mode.revives = 0; qm.me.inv = 0.0; qm.slay(qm.me, null)
	for i in 600:   # (by the game's own clock, which a slow computer's frames hold back)
		await _frames(1)
		if qm.watched != null: break
	await _frames(int(ceilf(ModeRaid.WATCH_CD * 60.0)))
	var qw: Dictionary = main._touch_buttons(); var qw_on = qm.watched; var qw_clash := _apart(qw); var qw_pad: Vector2 = (main._touch_rects().pad as Rect2).get_center() + Vector2(0, -52)
	await _press(qw_pad); var qw_joy: Vector2 = main.joy; await _lift(qw_pad)
	if qw.has("watch"): await _tap(qw.watch[0]); await _frames(3)
	var qw_next = qm.watched
	check("...down for good, one round button, 관전, on the screen and big enough for a finger; the view is an ally's still standing, and a tap on the button gives the next one's; you are still who you were, and the arrows take no finger",
		qw.keys() == ["watch"] and str(qw.watch[2]) == "관전" and float(qw.watch[1]) * 2.0 >= 44.0 and qw_clash.is_empty() and qw_on != null and qw_on.alive and qw_next != null and qw_next != qw_on and qw_next.alive and qm.me == q_first and not q_first.alive and qw_joy == Vector2.ZERO,
		[qw.keys(), qw_clash, qw_on.race if qw_on != null else "", qw_next.race if qw_next != null else "", qw_joy])
	# 6-1's siege on the phone, struck down (1.43.2): while the card of how you fell is up, the controls only the living use
	# step aside, as they go when you fall elsewhere: the round buttons and the arrows take no finger, the map button still
	# opens the map; back on your feet they answer again
	Store.settings.realmMode = "siege"; Store.settings.realmRace = "elf"
	main.command("start 10"); await get_tree().create_timer(0.8).timeout; await _tap(Vector2(450, 200)); await get_tree().create_timer(0.2).timeout
	var sg = main.game.rm; var sge = sg.me; sg.ai_off = true; sg.mode.set_phase("fight"); await _frames(2)
	var sgb: Dictionary = main._touch_buttons(); var sg_pad: Vector2 = (main._touch_rects().pad as Rect2).get_center() + Vector2(0, -52)
	var sg_foe = sg.all.filter(func(f): return f.team == "them" and f.alive)[0]; var sg_up0: bool = main.down_card()
	sge.inv = 0.0; sg.hurt(sge, 99999.0, "physical", sg_foe, {"melee": true, "src": "sword3"}); await _frames(2)
	var sg_up: bool = main.down_card() and not sge.alive
	await _press(sgb.fire[0]); var sg_fire: bool = main.guns.trigger; await _lift(sgb.fire[0])
	await _press(sgb.ads[0]); var sg_alt: bool = main.guns.ads_held; await _lift(sgb.ads[0])
	await _press(sg_pad); var sg_joy: Vector2 = main.joy; await _lift(sg_pad)
	await _tap((main._touch_rects().map as Rect2).get_center()); await _frames(4); var sg_map: bool = ui.cur == "map"
	if sg_map: main.close_map(); await _frames()
	sge.back_t = 0.05; await get_tree().create_timer(0.3).timeout; var sg_back: bool = sge.alive and not main.down_card()
	await _press(sgb.fire[0]); var sg_fire2: bool = main.guns.trigger; await _lift(sgb.fire[0])
	await _press(sg_pad); var sg_joy2: Vector2 = main.joy; await _lift(sg_pad)
	final_check("6-1's siege on the phone, struck down: while the card of how you fell is up the round buttons and the arrows take no finger (as the controls go when you fall elsewhere), the map button still opens the map; back on your feet they answer again",
		not sg_up0 and sg_up and not sg_fire and not sg_alt and sg_joy == Vector2.ZERO and sg_map and sg_back and sg_fire2 and sg_joy2 != Vector2.ZERO,
		[sg_up0, sg_up, sg_fire, sg_alt, sg_joy, sg_map, sg_back, sg_fire2, sg_joy2])
	Store.settings.realmMode = "solo"; Store.settings.realmRace = "elf"

## round buttons off the screen, on one another or on the arrows
func _apart(b: Dictionary) -> Array:
	var out := []; var names := b.keys()
	for i in names.size():
		var p: Vector2 = b[names[i]][0]; var r: float = b[names[i]][1]
		if not Rect2(Vector2.ZERO, main.hud.size).grow(-2.0).encloses(Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2.0)): out.push_back([names[i], "off"])
		if (main._touch_rects().pad as Rect2).grow(r).has_point(p): out.push_back([names[i], "pad"])
		for j in range(i + 1, names.size()):
			if p.distance_to(b[names[j]][0]) < r + float(b[names[j]][1]) + 2.0: out.push_back([names[i], names[j]])
	return out

## a button on a screen by its words (shown ones only)
func _named(root: Node, text: String) -> Button:
	for b in root.find_children("*", "Button", true, false):
		if (b as Button).text == text and (b as Button).is_visible_in_tree(): return b
	return null
## a label or a button with these words on a screen
func _has_words(root: Node, text: String) -> bool:
	return _named(root, text) != null or root.find_children("*", "Label", true, false).any(func(l): return (l as Label).text == text and (l as Label).is_visible_in_tree())

## 1.74.0 (the skill game-detail-bar put in whole) on the phone: the settings with their new rows (효과음 apart from 음악, 화면
## 흔들림, 번쩍임 줄이기, 움직임 줄이기) with nothing off the screen, squeezed, smaller than a finger or on another (CLAUDE.md's
## touch rules 5 and 8); for a player who has never opened the map, its hint at a stage's start, the short one for beside the
## map button; mid-fight a script error on purpose shows the error card, likewise, with no key's focus ring on it (rule 7); a
## tap on 계속하기 back to the pause (likewise); its 작전 포기 asks first (likewise), a tap on 계속하기 back to the fight
func _skill_check() -> void:
	var ui = main.ui; main.to_menu(); await _frames(2)
	ui.open_sub("settings"); await get_tree().create_timer(0.4).timeout
	var s_issues: Array = ui.audit(); var s_words: Array = ["효과음", "화면 흔들림", "번쩍임 줄이기", "움직임 줄이기"].filter(func(w): return _has_words(ui.screens.settings, w))
	var s_none: Array = ["우클릭 조준 고정", "Shift 달리기 전환"].filter(func(w): return _has_words(ui.screens.settings, w))   # (a phone has no right button nor Shift)
	ui.close_sub(); await _frames(2)
	check("1.74.0 (the skill's 3 and 9d): the settings on the phone have the new rows (효과음 apart from 음악, 화면 흔들림, 번쩍임 줄이기, 움직임 줄이기; not a computer's toggles for the right button and Shift), nothing off the screen, squeezed, smaller than a finger or on another",
		s_words.size() == 4 and s_none.is_empty() and s_issues.is_empty(), [s_words, s_none, s_issues])
	var seen0 = Store.settings.get("seen"); Store.settings.seen = {}
	main.command("touch"); main.command("start 1"); await _frames(2); main.player.invuln = 1e9
	var tip: Array = [main.look_mode, main.hudd.hint_at, main.hudd.hint_text, main.hudd.hint_t > 0.0]
	await get_tree().create_timer(0.6).timeout
	print("(a script error on purpose follows: the error card's check)")
	var n0: int = ErrorWatch.count; watch.expect(true); main.command("qa error"); await _frames(3); watch.expect(false)
	var card: Array = [ui.cur, main.state, ErrorWatch.count - n0]
	await get_tree().create_timer(0.4).timeout; var c_issues: Array = ui.audit(); var c_ring: bool = get_viewport().gui_get_focus_owner() != null and not ui.key_mode
	var go := _named(ui.screens.error, "계속하기")
	if go != null: await _tap(go.get_global_rect().get_center())
	await get_tree().create_timer(0.4).timeout
	var back: Array = [ui.cur, main.state]; var p_issues: Array = ui.audit()
	var qb := _named(ui.screens.pause, "작전 포기")
	if qb != null: await _tap(qb.get_global_rect().get_center())
	await get_tree().create_timer(0.4).timeout
	var q: Array = [ui.cur, ui.dlg_kind, ui.dlg_cancel.text]; var q_issues: Array = ui.audit()
	await _tap(ui.dlg_cancel.get_global_rect().get_center()); await get_tree().create_timer(0.4).timeout
	var kept: Array = [main.state, ui.cur]
	check("1.74.0 (the skill's 9e and 12) on the phone: the map's hint at a stage's start for a player who has never opened the map, the short one for beside its button; a script error on purpose mid-fight shows the error card over the paused fight with no focus ring, nothing off the screen, squeezed, too small or on another; a tap on 계속하기 back to the pause (likewise); 작전 포기 asks first (likewise), a tap on 계속하기 back to the fight",
		tip == ["touch", "map", "적 위치를 볼 수 있습니다", true] and card == ["error", "paused", 1] and c_issues.is_empty() and not c_ring and back == ["pause", "paused"] and p_issues.is_empty() \
		and q == ["dlg", "quit", "계속하기"] and q_issues.is_empty() and kept == ["playing", ""], [tip, card, c_issues, c_ring, back, p_issues, q, q_issues, kept])
	main.to_menu(); await _frames(2)
	if seen0 is Dictionary: Store.settings.seen = seen0
	else: Store.settings.erase("seen")

## 1.93.0 (the owner's C-1: a stage's records by the fewest coins, and of as many by the fastest) on the phone: the 메인메뉴's 최고 기록
## tapped opens the stage's records; a long list of them (6-B's battles) goes with a finger drawn up from one of its rows, and the
## phone's back button closes it; a clear's result sheet has them beside its numbers, that clear marked in its place, every row in
## sight, its 메인 메뉴 tapped. Nothing off the screen, squeezed, smaller than a finger or on another
func _records_check() -> void:
	var ui = main.ui; main.to_menu(); await _frames(2)
	var keep: Dictionary = Store.save.duplicate(true); var d := Store.today() - Store.COIN_EPOCH
	Store.save.cleared = Array(Store.playable()); Store.save.rec = {}; Store.save.best = {}
	var put := func(key: String, text: String) -> void: Store.save.rec[key] = text; Store.save.best[key] = int(Store.rec_read(text)[0].t)
	put.call("t1", "0,212,%d;0,245,%d;2,188,%d" % [d - 1, d - 3, d - 2]); put.call("t16", "2,1300,%d;3,1210,%d" % [d - 5, d - 4])
	for r: String in Races.ORDER: put.call("t16p" + r, "0,900,%d;0,950,%d;0,1000,%d" % [d - 3, d - 2, d - 1])
	Store.fix_save(); ui.sel = 1; ui.show_screen("menu"); await get_tree().create_timer(0.4).timeout
	var said := [ui.d_best.text, ui.d_rec_more.visible]
	await _tap(ui.d_rec.get_global_rect().get_center()); await get_tree().create_timer(0.6).timeout
	var rows: Array = ui.rc_body.find_children("*", "PanelContainer", true, false)
	var opened := [ui.cur, rows.size(), rows.all(func(r): return (r as Control).modulate.a > 0.99)]; var o_issues: Array = ui.audit()
	var shut_b := _named(ui.screens.records, "닫기")
	if shut_b != null: await _tap(shut_b.get_global_rect().get_center())
	await get_tree().create_timer(0.4).timeout; var closed: String = ui.cur
	ui.sel = 16; ui.refresh_menu(); await _frames()
	await _tap(ui.d_rec.get_global_rect().get_center()); await get_tree().create_timer(0.6).timeout
	var moved: Array = await _scrolls((ui.rc_body.find_children("*", "PanelContainer", true, false)[1] as Control).get_global_rect().get_center())
	var long_: Array = [ui.cur, _room(_list()), moved[0]]; main._back(); await get_tree().create_timer(0.4).timeout; var backed: String = ui.cur
	check("1.93.0 (the owner's: a stage's records by the fewest coins, and of as many by the fastest) on the phone: the 메인메뉴's 최고 기록 (코인 0개 · 3:32) tapped opens the stage's records, all there a moment later, 닫기 tapped closes them; a long list of them goes with a finger drawn up from one of its rows, and the phone's back button closes it; nothing off the screen, squeezed, too small for a finger or on another",
		said == ["코인 0개 · 3:32", true] and opened == ["records", 3, true] and o_issues.is_empty() and closed == "menu" and long_[0] == "records" and long_[1] > 40 and long_[2] > 40 and backed == "menu", [said, opened, o_issues, closed, long_, backed])
	main.command("touch"); main.command("start 1"); await _frames(2); main.player.invuln = 1e9
	main.game.stats.time = 180.4; main.game.conts = 1; main.game.finish(); main.command("result clear"); await get_tree().create_timer(1.4).timeout
	var clear_: Array = ui.ov.recs.find_children("*", "PanelContainer", true, false)
	var r_said: Array = clear_.map(func(r): return " ".join(r.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)))
	var r_seen: bool = clear_.all(func(r): return (r as Control).modulate.a > 0.99 and ((ui.ov.cols as Control).get_parent() as Control).get_global_rect().grow(0.5).encloses((r as Control).get_global_rect()))
	var r_issues: Array = ui.audit(); var home_b := _named(ui.screens.over, "메인 메뉴")
	if home_b != null: await _tap(home_b.get_global_rect().get_center())
	await get_tree().create_timer(0.4).timeout
	check("1.93.0 on the phone: a clear's result sheet has the stage's records beside its numbers, this clear (a coin used, 3:00) marked 이번 in its place under those without a coin, every row there and in sight without scrolling; nothing off the screen, squeezed, too small for a finger or on another; 메인 메뉴 tapped goes there",
		r_said.size() == 4 and r_said[0].begins_with("1위 0개 3:32 ") and r_said[1].begins_with("2위 0개 4:05 ") and r_said[2] == "3위 1개 3:00 이번" and r_said[3].begins_with("4위 2개 3:08 ") and r_seen and r_issues.is_empty() and ui.cur == "menu", [r_said, r_seen, r_issues, ui.cur])
	Store.save = keep; Store.persist(); ui.sel = 1; ui.refresh_menu(); await _frames(2)

## a list drawn up (or down) by the finger until a control of it is in sight; how far it had to be drawn
func _bring(c: Control) -> int:
	var sc: ScrollContainer = null; var n: Node = c.get_parent()
	while n != null and sc == null: sc = n as ScrollContainer; n = n.get_parent()
	if sc == null: return 0
	for i in 16:
		var r := sc.get_global_rect(); var at := c.get_global_rect()
		if r.grow(1.0).encloses(at): break
		await _drag(Vector2(r.position.x + 30.0, r.get_center().y), Vector2(0, -90.0 if at.end.y > r.end.y else 90.0)); await get_tree().create_timer(0.5).timeout
	return sc.scroll_vertical

## 1.95.0 (the owner's: "지금 게임이 1인칭인데 3인칭으로도 바꿀수있게하고, 주인공 캐릭터 3d 모델도 남자,여자 2개") on the phone, all by the
## finger: 주인공, the last of the 메인메뉴's rail; the two of them beside the buttons; a tap on her picks her, a finger drawn
## sideways turns them as far as it goes and picks nobody; 3인칭 and 완료. In a fight then the picture is from behind her;
## the pause's 시점 to 1인칭 and back; the fire button fires and a finger drawn over the screen turns the view, from behind too
func _view3_check() -> void:
	var ui = main.ui; var v: View3 = main.v3; var wait := func(t: float) -> void: await get_tree().create_timer(t).timeout
	main.to_menu(); await _frames(2); var keep: Dictionary = Store.save.duplicate(true); var set_: Dictionary = Store.settings.duplicate(true)
	Store.settings.view3 = false; Store.settings.hero = "man"; main.apply_settings(); ui.sel = 1; ui.show_screen("menu"); await wait.call(0.4)
	var row: Button = ui.rail_btns[8]; var drawn: int = await _bring(row); var big: Vector2 = row.get_global_rect().size; await _tap(row.get_global_rect().get_center())
	for i in 300:
		if ui.cur == "hero" and ui.hero_pic.men.size() == 2: break
		await _frames(1)
	await wait.call(0.6); var P: HeroStage = ui.hero_pic; var r := P.get_global_rect(); var opened: Array = [str(row.get_meta("label")), ui.cur, P.kind, ui.hero_cols.vertical]; var issues: Array = ui.audit()
	await _tap(r.position + r.size * Vector2(0.72, 0.55)); await _frames(3); var her: Array = [str(Store.settings.hero), P.kind]
	var from := r.position + r.size * Vector2(0.2, 0.6); await _press(from)
	for i in 10:
		var m := InputEventScreenDrag.new(); m.position = (from + Vector2(15.0 * (i + 1), 0)) * K; m.relative = Vector2(15.0, 0) * K; Input.parse_input_event(m); await _frames(1)
	var turned := P.turn; await _lift(from + Vector2(150.0, 0)); await _frames(3); var after: Array = [str(Store.settings.hero), P.kind]
	await _tap(_named(ui.screens.hero, "3인칭").get_global_rect().get_center()); await _frames(3); var third: Array = [bool(Store.settings.view3), v.on]
	await _tap(_named(ui.screens.hero, "완료").get_global_rect().get_center()); await wait.call(0.4)
	check("1.95.0 (the owner's: 3인칭 as well, and two heroes, a man and a woman) on the phone: 주인공, the last of the 메인메뉴's rail, tapped shows the two beside the buttons, nothing off the screen, squeezed, smaller than a finger or on another; a tap on her picks her; a finger drawn sideways turns them round just as far as it goes and picks nobody; 3인칭 tapped is what is chosen; 완료 back to the 메인메뉴",
		opened == ["주인공", "hero", "man", false] and big.y >= 44.0 and issues.is_empty() and her == ["woman", "woman"] and absf(turned - 150.0 * HeroStage.DRAG) < 0.12 and after == ["woman", "woman"] and third == [true, true] and ui.cur == "menu",
		[drawn, big, opened, issues, her, turned, after, third, ui.cur])
	Store.save.loadout = ["pistol", null, null, null, null, null, null]; main.command("touch"); main.command("start 1"); main.player.invuln = 1e9; await wait.call(0.8)
	var p_at: Vector2 = main._touch_rects().pause.get_center(); var in_fight: Array = [[v.up_now, v.k >= 1.0, v.hero.visible, v.hero.kind]]; var p_issues: Array = []
	for word: String in ["1인칭", "3인칭"]:
		await _tap(p_at); await wait.call(0.4); var b := _named(ui.screens.pause, word); var was: String = main.state
		if b != null: await _bring(b); p_issues.append_array(ui.audit()); await _tap(b.get_global_rect().get_center())
		await _frames(2); var go := _named(ui.screens.pause, "계속하기"); await _tap(go.get_global_rect().get_center())
		for i in 200:
			if main.state == "playing" and (v.k >= 1.0 if word == "3인칭" else v.k <= 0.0): break
			await _frames(1)
		await _frames(2); in_fight.push_back([was, main.state, v.up_now, main.vcam == (v.cam if word == "3인칭" else main.cam), v.hero.visible])
	var fire: Vector2 = main._touch_buttons().fire[0]; var sh0: int = main.guns.shots; await _press(fire); await wait.call(0.4); await _lift(fire); var shot: int = main.guns.shots - sh0
	var yaw0: float = main.player.yaw; await _drag(Vector2(ui.size.x * 0.62, ui.size.y * 0.35), Vector2(90, 0)); await _frames(3); var round_ := wrapf(main.player.yaw - yaw0, -PI, PI)
	check("1.95.0 on the phone: the fight then is seen from behind her; the pause's 시점 (its list drawn up by the finger; nothing off the screen, squeezed, small or on another) to 1인칭 and back to 3인칭; from behind too the fire button fires while held and a finger drawn over the screen turns the view",
		in_fight == [[true, true, true, "woman"], ["paused", "playing", false, true, false], ["paused", "playing", true, true, true]] and p_issues.is_empty() and shot >= 1 and round_ < -0.05, [in_fight, p_issues, shot, round_])
	main.to_menu(); Store.save = keep; Store.settings = set_; Store.persist(); Store.persist_settings(); main.apply_settings(); ui.sel = 1; ui.refresh_menu(); await _frames(2)

## 천리안 조준경 (1.101.0, the elf's; FarScope) by a finger: in 총기 커스텀 its card's button set on the gun, asked first and 이 총에
## 달기 tapped; in a fight 조준 tapped looks through it, and only then there are ＋ and － beside the arrows, a finger's size and
## clear of everything else; a tap is a notch, a finger held on goes on; nothing of it once 조준 is tapped again
func _law_check() -> void:
	var ui = main.ui; var G = main.guns; var lens: FarScope = G.lens; var wait := func(t: float) -> void: await get_tree().create_timer(t).timeout
	var game_ := func(t: float) -> void:   # (so many seconds of the game's own time: a slow window's frames are capped)
		var t0: float = main.time
		while main.time - t0 < t: await _frames(1)
	main.to_menu(); await _frames(2); var keep: Dictionary = Store.save.duplicate(true)
	Store.save.owned = ["rifle"]; Store.save.law = Law.blank(); Store.save.law.won = ["elf"]; ui.cu_gun = "rifle"; ui.open_sub("custom"); await wait.call(0.5)
	var on_: Button = _named(ui.screens.custom, "이 총에 달기"); var issues: Array = ui.audit(); await _bring(on_); issues.append_array(ui.audit()); var big := on_.get_global_rect().size; await _tap(on_.get_global_rect().get_center()); await wait.call(0.4)
	var asked := [ui.cur, ui.dlg_title.text, Law.scope_gun()]; issues.append_array(ui.audit()); await _tap(ui.dlg_ok.get_global_rect().get_center()); await wait.call(0.4); asked.append_array([ui.cur, Law.scope_gun(), _named(ui.screens.custom, "이 총에 달기")])
	ui.open_sub("settings"); await wait.call(0.3); var says: bool = _has_words(ui.screens.settings, "천리안 조준경으로 보는 중 · + - 버튼 확대·축소 (누르고 있으면 계속)") or ui.screens.settings.find_children("*", "Label", true, false).any(func(l): return (l as Label).text.begins_with("천리안 조준경으로 보는 중 · + -"))
	check("the elf's scope on the phone: in 총기 커스텀 its button tapped asks first, 이 총에 달기 tapped there sets it on and the button is gone; nothing off the screen, squeezed, smaller than a finger or on another; the settings say how a finger turns it",
		big.y >= 44.0 and issues.is_empty() and asked == ["dlg", "AR-7 돌격소총에 달까요?", "", "custom", "rifle", null] and says, [big, issues, asked, says])
	main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED   # (nothing here looks at the world itself: undrawn, the waits, by the game's own time, are as long as they say)
	Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]; main.command("touch"); main.command("start 1"); main.player.invuln = 1e9; await game_.call(0.8); await _tap(Vector2(450, 200)); await game_.call(0.3)
	if G.cur != "rifle": G.switch_to("rifle"); await game_.call(0.8)
	var before: Array = main._touch_buttons().keys(); await _tap(main._touch_buttons().ads[0]); await game_.call(0.8)
	var b: Dictionary = main._touch_buttons(); var with := b.keys().filter(func(k): return not before.has(k)); var clash := _apart(b); var look := [lens.on, FarScope.say(lens.now), float(b.zin[1]) * 2.0 >= 44.0]
	await _tap(b.zin[0]); await game_.call(0.5); look.push_back(FarScope.say(lens.now)); await _tap(b.zout[0]); await game_.call(0.5); look.push_back(FarScope.say(lens.now))
	await _press(b.zin[0]); await game_.call(1.6); await _lift(b.zin[0]); await game_.call(0.4); var held: float = lens.now; await game_.call(0.3); look.append_array([held > 9.0, is_equal_approx(lens.now, held), G.cur])
	await _tap(main._touch_buttons().ads[0]); await game_.call(0.7); var after: Array = [lens.on, main._touch_buttons().keys() == before]
	check("...in a fight 조준 tapped looks through it, and ＋ and － are there beside the arrows (a finger's size, on the screen and clear of every other button and the arrows): a tap a notch in or out, held on it goes on till it is lifted; gone once 조준 is tapped again",
		with == ["zin", "zout"] and clash.is_empty() and look == [true, "×4.0", true, "×5.0", "×4.0", true, true, "rifle"] and after == [false, true], [with, clash, look, held, after])
	main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; main.to_menu(); Store.save = keep; Store.persist(); main.apply_settings(); await _frames(2)

## 거대 룬 포탑 (1.102.0, the dwarf's; HeroTower) by a finger: with stage 6 finished as the dwarf there is a button more in a fight,
## a finger's size and clear of everything; tapped before its gauge is full it says how far it is and builds nothing, tapped
## full it sets the turret up; before the turret 근접 is 망치, and a tap of it mends; the view still turns under a finger there
func _forge_check() -> void:
	var game_ := func(t: float) -> void:   # (so many seconds of the game's own time)
		var t0: float = main.time
		while main.time - t0 < t: await _frames(1)
	main.to_menu(); await _frames(2); var keep: Dictionary = Store.save.duplicate(true); main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var names := []; var clash := []; var sizes := []
	for won: Array in [[], ["dwarf"]]:
		Store.save.law = Law.blank(); Store.save.law.won = won; Store.save.loadout = ["pistol", null, null, null, null, null, null]; main.command("touch"); main.command("start 1"); main.player.invuln = 1e9; await game_.call(0.8); await _tap(Vector2(450, 200)); await game_.call(0.3)
		var b: Dictionary = main._touch_buttons(); names.push_back(b.has("turret")); clash.append_array(_apart(b))
		if b.has("turret"): sizes.push_back(float(b.turret[1]) * 2.0); sizes.push_back(b.melee[2])
	for e in main.enemies.list: e.pos = Vector3(500.0, 0.0, 500.0); e.alert = false
	var P: Player = main.player; P.pos = Vector3(0.0, 0.0, 6.0); P.yaw = 0.0; P.pitch = 0.0; var tw: HeroTower = main.enemies.turret; tw.gauge = 0.64 * HeroTower.full(); var at: Vector2 = main._touch_buttons().turret[0]
	await _tap(at); await game_.call(0.1); var did := [tw.up(), main.hudd.hint_text]; tw.gauge = HeroTower.full(); await _tap(at); await game_.call(0.8); did.append_array([tw.up(), tw.gauge])
	if tw.up(): P.pos = tw.body.pos + Vector3(0.0, 0.0, TurretArt.HALF * tw.body.k + 0.8); P.yaw = 0.0; tw.hp = 1000.0; await game_.call(0.1)
	var by: Dictionary = main._touch_buttons(); clash.append_array(_apart(by)); did.push_back(by.melee[2]); await _tap(by.melee[0]); await game_.call(0.4); did.push_back(tw.hp); var yaw0: float = P.yaw
	await _drag(Vector2(main.hud.size.x * 0.62, main.hud.size.y * 0.35), Vector2(90, 0)); await _frames(3); var turned := wrapf(P.yaw - yaw0, -PI, PI) < -0.05
	check("the dwarf's giant turret on the phone: a button more in a fight once it is yours, a finger's size and clear of every other and the arrows; tapped at 64 % it says so and builds nothing, tapped full it sets the turret up; before the turret 근접 is 망치 and a tap of it gives the turret 300 of its health; a finger drawn over the screen still turns the view",
		names == [false, true] and clash.is_empty() and sizes[0] >= 44.0 and sizes[1] == "근접" and did.slice(0, 2) == [false, "거대 룬 포탑 · 게이지 64%"] and did.slice(2) == [true, 0.0, "망치", 1300.0] and turned, [names, clash, sizes, did, turned])
	main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; main.to_menu(); Store.save = keep; Store.persist(); main.apply_settings(); await _frames(2)

## 악마의 날개 and 악마의 속삭임 (1.107.0, the demon's, C-ㄷ-8, C-ㄷ-10; Wings, Whisper) by a finger: their two buttons, and 내려가기 while you are
## in the air, a finger's size and clear of everything, in stage 1 and among stage 5's things to throw; a tap of jump throws you five
## metres up, another there ten, 내려가기 held brings you down at once; the wings' button switches them off and on; the whisper's puts
## the ball up, and says how long it has yet, or stops time
func _demon_check() -> void:
	var game_ := func(t: float) -> void:   # (so many seconds of the game's own time)
		var t0: float = main.time
		while main.time - t0 < t: await _frames(1)
	main.to_menu(); await _frames(2); var keep: Dictionary = Store.save.duplicate(true); var set0 := [Store.settings.get("wings", true), Store.settings.get("whisper", "ball")]; main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var P: Player = main.player; var en: Enemies = main.enemies; var names := []; var clash := []; var did := []; Store.settings.wings = true; Store.settings.whisper = "ball"
	for st: int in [9, 1]:
		Store.save.law = Law.fix({"race": "demon", "done": Law.stages()}); Store.save.loadout = ["pistol", null, null, null, null, null, null]; main.command("touch"); main.command("start %d" % st); P.invuln = 1e9; await game_.call(0.8); await _tap(Vector2(450, 200)); await game_.call(0.3)
		if st == 9: P.chute = false; en.wings.drop = false; P.pos = Vector3(0.0, 0.0, 20.0)
		else: P.pos = Vector3(0.0, 0.0, 6.0)
		for e in en.list: e.pos = Vector3(500.0, 0.0, 500.0); e.alert = false
		P.vel = Vector3.ZERO; P.yaw = 0.0; P.pitch = 0.0; await game_.call(0.8); var row := [P.grounded, main._touch_buttons().has("down")]; await _tap(main._touch_buttons().jump[0]); await game_.call(0.4); var b: Dictionary = main._touch_buttons(); clash.append_array(_apart(b))
		for k: String in ["whisper", "wings", "down"]: row.append_array([b.has(k) and float(b[k][1]) * 2.0 >= 44.0, b[k][2] if b.has(k) else ""])
		names.push_back(row); P.pos.y = 0.0; P.vel = Vector3.ZERO; await game_.call(0.4)
	var high := func() -> float: return P.pos.y - Phys.ground_at(P.pos.x, P.pos.y, P.pos.z, Player.R)
	var at := func(k: String) -> Vector2: return main._touch_buttons()[k][0]
	var lands := func() -> void: for i in 60: if not P.grounded: await game_.call(0.1)
	var jump: Vector2 = at.call("jump"); await _tap(jump); await game_.call(0.55); var one: float = high.call(); await _tap(jump); await game_.call(0.6); var two: float = high.call(); did.append_array([one > 4.0 and one < 5.2, two > 8.0 and two < 10.8]); await game_.call(0.4); did.push_back(P.glide)
	two = high.call(); await _press(at.call("down")); await game_.call(0.5); var low: float = high.call(); await _lift(at.call("down")); did.push_back(low < two - 1.8); await lands.call(); await game_.call(0.1); did.append_array([P.grounded, main._touch_buttons().has("down")])
	await _tap(at.call("wings")); await game_.call(0.3); did.push_back(en.wings.on); await _tap(jump); await game_.call(0.25); did.push_back(high.call() > 0.4 and high.call() < 1.3); await game_.call(0.8); await _tap(at.call("wings")); await game_.call(0.3); did.append_array([en.wings.on, P.wings])
	var w: Whisper = en.whisper; await _tap(at.call("whisper")); await game_.call(0.2); did.append_array([w.on, main.hudd.feed.any(func(f): return str(f[0]).begins_with("악마의 속삭임: 關係逆轉"))]); await _tap(at.call("whisper")); await game_.call(0.1); did.append_array([w.on, main.hudd.hint_text])
	w.leave(); w.cd = 0.0; Whisper.pick("stop"); await _tap(at.call("whisper")); await game_.call(0.2); did.append_array([w.halts(), main.hudd.feed.any(func(f): return str(f[0]).begins_with("악마의 속삭임: 時間停止"))])
	var yaw0: float = P.yaw; await _drag(Vector2(main.hud.size.x * 0.62, main.hud.size.y * 0.35), Vector2(90, 0)); await _frames(3); did.push_back(wrapf(P.yaw - yaw0, -PI, PI) < -0.05)
	check("악마의 날개 and 악마의 속삭임 on the phone: once they are yours a button each, 날개 and 속삭임, and 내려가기 with them while you are in the air, a finger's size and clear of every other and the arrows, among stage 5's things to throw too; a tap of jump throws you five metres up and another ten, then you come slowly down; 내려가기 held brings you down at once, gone again on the ground; the wings' button off, you jump as anybody, and on again; the whisper's puts the ball up, and says how long it has yet, or stops time; a finger drawn over the screen still turns the view",
		names == [[true, false, true, "속삭임", true, "날개", true, "내려가기"], [true, false, true, "속삭임", true, "날개", true, "내려가기"]] and clash.is_empty() and did == [true, true, true, true, true, false, false, true, true, true, true, true, true, "악마의 속삭임 · 5초 남음", true, true, true], [names, clash, did, one, two, low])
	main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; main.to_menu(); Store.save = keep; Store.settings.wings = set0[0]; Store.settings.whisper = set0[1]; Store.persist(); main.apply_settings(); await _frames(2)

## 바람걸음 or 전쟁의 포효 (1.107.0, the elf's and the orc's, each in a game of its own; WindWalk, WarCry) by a finger: a button for it
## once it is yours, 투명 or 포효, a finger's size and clear of everything, in stage 1 and among stage 5's things to throw; a tap
## uses it, the next says how long it has yet or that it is used up; the view still turns under a finger there
func _skills_check() -> void:
	var game_ := func(t: float) -> void:   # (so many seconds of the game's own time)
		var t0: float = main.time
		while main.time - t0 < t: await _frames(1)
	main.to_menu(); await _frames(2); var keep: Dictionary = Store.save.duplicate(true); main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var names := []; var clash := []; var sizes := []; var P: Player = main.player; var en: Enemies = main.enemies; var did := []
	for q: Array in [["", 1, ""], ["elf", 9, "wind"], ["elf", 1, "wind"], ["orc", 9, "cry"], ["orc", 1, "cry"]]:
		Store.save.law = Law.fix({"race": q[0], "done": Law.stages()}); Store.save.loadout = ["pistol", null, null, null, null, null, null]; main.command("touch"); main.command("start %d" % q[1]); P.invuln = 1e9; await game_.call(0.8); await _tap(Vector2(450, 200)); await game_.call(0.3)
		var b: Dictionary = main._touch_buttons(); names.push_back([b.has("wind"), b.has("cry")]); clash.append_array(_apart(b))
		if q[2] != "": sizes.append_array([float(b[q[2]][1]) * 2.0 >= 44.0, b[q[2]][2]])
		if q[1] != 1 or q[2] == "": continue
		for e in en.list: e.pos = Vector3(500.0, 0.0, 500.0); e.alert = false
		P.chute = false; P.pos = Vector3(0.0, 0.0, 6.0); P.yaw = 0.0; P.pitch = 0.0; await game_.call(0.1); var at: Vector2 = main._touch_buttons()[q[2]][0]; var w = en.get(q[2])
		await _tap(at); await game_.call(0.2); did.append_array([w.on, P.swift, P.firm, main.hudd.feed.any(func(f): return str(f[0]).begins_with(Hud.SKILL[q[2]][0]))]); await _tap(at); await game_.call(0.1); did.append_array([w.on, str(main.hudd.hint_text).begins_with(Hud.SKILL[q[2]][0] + " · ") and str(main.hudd.hint_text).ends_with("초 남음")])
		if q[2] == "cry": w.left = 0.01; await game_.call(0.2); await _tap(at); await game_.call(0.1); did.append_array([w.on, main.hudd.hint_text])
	var yaw0: float = P.yaw; await _drag(Vector2(main.hud.size.x * 0.62, main.hud.size.y * 0.35), Vector2(90, 0)); await _frames(3); did.push_back(wrapf(P.yaw - yaw0, -PI, PI) < -0.05)
	check("바람걸음 or 전쟁의 포효 on the phone: once it is yours a button for it, 투명 or 포효, a finger's size and clear of every other and the arrows, among stage 5's things to throw too; a tap uses it, another says how long it has yet, or that it is once a stage; a finger drawn over the screen still turns the view",
		names == [[false, false], [true, false], [true, false], [false, true], [false, true]] and clash.is_empty() and sizes == [true, "투명", true, "투명", true, "포효", true, "포효"] and did == [true, 1.3, false, true, true, true, true, 1.0, true, true, true, true, false, "전쟁의 포효는 스테이지마다 한 번만 쓸 수 있습니다", true], [names, clash, sizes, did])

## 1-3's duel by finger (1.107.0, the owner's: "주인공은 광선검밖에 못씀. 응애도 지켜만 봄"): the menu, the briefing and the pause with it; its opening, a
## tap past it; its three buttons, pressed, held, two at once with the arrows; the view by a finger; a coin's screen
func _finger(i: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = p * K; e.pressed = down; Input.parse_input_event(e); await _frames()
func _duel_check() -> void:
	var ui = main.ui; main.to_menu(); await _frames(2); var keep: Dictionary = Store.save.duplicate(true); Store.save.cleared = [1, 6, 5]; Store.save.mite = "spared"; Store.persist(); var bad := {}
	var game_ := func(t: float) -> void:   # (so many seconds of the game's own time)
		var t0: float = main.time
		while main.time - t0 < t: await _frames(1)
	ui.sel = Store.ST_DUEL; ui.refresh_menu(); await _frames(3); bad.menu = ui.audit(); ui.open_brief(Store.ST_DUEL); await _frames(3); bad.brief = ui.audit(); var says: String = ui.br_gear.text; ui.back(); await _frames(2)
	main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; main.command("touch"); main.command("start 24 intro"); await _frames(3); var state0: String = main.state; var words := ""; var t0 := Time.get_ticks_msec()
	while main.state == "cutscene" and float(main.cut.C.t) < 2.8 and Time.get_ticks_msec() - t0 < 20000: await _frames(1)
	words = main.cut.say.text; await _tap(Vector2(450, 200)); await _frames(3); var began := [state0, words, main.state]
	var d: Duel = main.game.duel; var P: Player = main.player; var b: Dictionary = main._touch_buttons(); var clash := _apart(b); var free := {"on": true}
	# (he only stands there while the buttons are looked at)
	var hold_him := func() -> void:
		while free.on: d._calm(9.0); d.e.pos = Vector3(0.0, 0.0, -6.0); P.hp = P.max_hp; await get_tree().process_frame
	hold_him.call(); P.pos = Vector3(0.0, 0.0, 3.0); await game_.call(0.6)
	var n0: int = d.tally.cuts; await _tap(b.fire[0]); await game_.call(0.8); var one: int = int(d.tally.cuts) - n0; n0 = d.tally.cuts; await _press(b.fire[0]); await game_.call(1.3); await _lift(b.fire[0]); await game_.call(0.8); var on := int(d.tally.cuts) - n0
	var pad: Rect2 = main._touch_rects().pad; var up_at := Vector2(pad.get_center().x, pad.position.y + pad.size.y * 0.14); var z0: float = P.pos.z
	await _finger(1, up_at, true); await _finger(2, b.ads[0], true); await game_.call(0.5); var both := [d.guard, z0 - P.pos.z > 0.4, main.btn_down.has("ads")]; await _finger(2, b.ads[0], false); await game_.call(0.15); both.append_array([d.guard, main.joy.y < 0.0])
	d.step_t = 9.0; var at0: Vector3 = P.pos; await _finger(2, b.jump[0], true); await _finger(2, b.jump[0], false); await game_.call(0.4); var stepped := at0.distance_to(P.pos); await _finger(1, up_at, false)
	await game_.call(0.4); var yaw0: float = P.yaw; await _press(Vector2(main.hud.size.x * 0.5, main.hud.size.y * 0.4)); var far := 0.0
	for i in 8:
		var m := InputEventScreenDrag.new(); m.position = (Vector2(main.hud.size.x * 0.5, main.hud.size.y * 0.4) + Vector2(12.0 * (i + 1), 0.0)) * K; m.relative = Vector2(12.0, 0.0) * K; Input.parse_input_event(m); await _frames(1); far = minf(far, wrapf(P.yaw - yaw0, -PI, PI))
	await _lift(Vector2(main.hud.size.x * 0.5 + 96.0, main.hud.size.y * 0.4)); await game_.call(1.6); var back := absf(d.off_look())
	free.on = false; await _frames(2); main.pause_game(); await _frames(3); bad.pause = ui.audit(); var row: bool = ui.screens["pause"].find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == "응애는 이 결투를 지켜만 봅니다" and l.is_visible_in_tree()); main.resume_game(); await _frames(2)
	d.blow = "twin"; P.hp = 0.0; await _frames(20); bad.coin = ui.audit(); var fell: String = main.state
	check("1-3's duel on the phone (1.107.0): the menu, the briefing, the pause and the coin's screen with it hold together (nothing off the screen, squeezed, under a finger's size or on another); a tap goes past his words; 베기, 막기 and 피하기 are its only buttons, clear of one another and of the arrows",
		bad.values().all(func(v: Array) -> bool: return v.is_empty()) and says.contains("광선검") and began == ["cutscene", "총은 내려놔라.", "playing"] and b.keys().size() == 3 and [b.fire[2], b.ads[2], b.jump[2]] == ["베기", "막기", "피하기"] and clash.is_empty() and row and fell == "cont", [bad, began, b.keys(), clash, says, row, fell])
	check("...a tap on 베기 is one cut, held it goes on; 막기 is up as long as a finger is on it, with another on the arrows walking; 피하기 is a step; a finger drawn over the screen turns the view, and let go it comes softly back to him",
		one == 1 and on >= 3 and both == [true, true, true, false, true] and stepped > 2.0 and far < -0.05 and back < 0.12, [one, on, both, stepped, far, back])
	main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; main.to_menu(); Store.save = keep; Store.persist(); main.apply_settings(); await _frames(2)

## 2-N's machine guns (1.107.0, the owner's: "영내에 기관총 진지같은 것도 만들어서 엎드려서 쏠수있게해. 고정형 기관총 포대같은거 여러개
## 설치해놔") by a finger: from where you start, the pill low in the middle takes hold of the gun on the wall; the fire button held
## shoots it, not your rifle, and a finger drawn over the screen turns it; there are no arrows there; the same pill lets go and
## the arrows answer again; the other pill calls the first wave; in the yard the pill lies you down behind a gun, and 점프 gets
## you up. Every pill a finger's size, on the screen and clear of the round buttons, the arrows and one another
func _posts_check() -> void:
	var game_ := func(t: float) -> void:   # (so many seconds of the game's own time)
		var t0: float = main.time
		while main.time - t0 < t: await _frames(1)
	main.to_menu(); await _frames(2); var keep: Dictionary = Store.save.duplicate(true); main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	Store.save.owned = ["rifle"]; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]; main.command("touch"); main.command("start %d" % Store.ST_ENDLESS); await game_.call(0.8); await _tap(Vector2(450, 150)); await game_.call(0.3)
	var P: Player = main.player; var G: Guns = main.guns; var gp: GunPosts = main.world.rampart.posts; var h: Endless = main.world.rampart.horde; var clash := []; var said := []; var pad: Rect2 = main._touch_rects().pad
	h.rest_t = 60.0; var look := func() -> void:
		var b: Dictionary = main._touch_buttons(); var pills: Dictionary = main._touch_pills(); clash.append_array(_apart(b)); said.push_back(pills.values().map(func(v: Array) -> String: return v[1]))
		for k: String in pills:
			var r: Rect2 = pills[k][0]
			if r.size.y < 44.0 or not Rect2(Vector2.ZERO, main.hud.size).encloses(r): clash.push_back([k, r])
			if main.on_foot() and pad.intersects(r): clash.push_back([k, "arrows"])
			for n: String in b:
				if r.grow(float(b[n][1])).has_point(b[n][0]): clash.push_back([k, n])
			for n: String in pills:
				if n != k and r.intersects(pills[n][0]): clash.push_back([k, n])
	var post := func() -> void: await _tap((main._touch_pills().post[0] as Rect2).get_center())
	var arrow := func() -> bool: await _press(pad.get_center() + Vector2(0, -52)); var j: bool = main.joy != Vector2.ZERO; await _lift(pad.get_center() + Vector2(0, -52)); return j
	var shoot := func(sec: float) -> void: var at: Vector2 = main._touch_buttons().fire[0]; await _press(at); await game_.call(sec); await _lift(at)
	look.call(); await post.call(); await game_.call(0.6); look.call(); var did := [gp.on == gp.list[1], G.cur]; var rounds := [int(G.wstate.rifle.mag), int(gp.list[1].st.mag)]
	await shoot.call(0.6); var fired := [int(G.wstate.rifle.mag) == rounds[0], rounds[1] - int(gp.list[1].st.mag)]; var yaw0 := gp.list[1].yaw
	await _drag(Vector2(main.hud.size.x * 0.62, main.hud.size.y * 0.35), Vector2(90, 0)); await game_.call(0.1); var turned := wrapf(gp.list[1].yaw - yaw0, -PI, PI); did.push_back(await arrow.call())
	await post.call(); await game_.call(0.3); did.append_array([gp.on == null, G.cur, await arrow.call()]); P.vel = Vector3.ZERO; await _tap((main._touch_pills().wave[0] as Rect2).get_center()); await game_.call(0.1); did.append_array([h.rest_t <= 3.0 and h.rest_t > 2.0, main._touch_pills().has("wave")])
	h.rest_t = 60.0; var g7: GunPosts.Post = gp.list[7]; P.pos = g7.spot(g7.yaw0) + Vector3(0, 0, 0.4); P.pos.y = 0.0; P.yaw = 0.0; await game_.call(0.1); look.call(); await post.call(); await game_.call(0.8); look.call(); var eye: float = main.cam.global_position.y; var m7 := int(g7.st.mag)
	await shoot.call(0.6); did.append_array([gp.on == g7, m7 - int(g7.st.mag) >= 4]); await _tap(main._touch_buttons().jump[0]); await game_.call(0.8); did.append_array([gp.on == null, main.cam.global_position.y > 1.4])
	check("2-N (1.107.0) on the phone: the pill low in the middle takes hold of the gun you start by, the fire button held shoots it and leaves your rifle's rounds alone, a finger over the screen turns it, no arrows meanwhile; the pill again lets go and the arrows answer; 첫 웨이브 시작 tapped calls it in 3 s; in the yard the pill lies you down behind a gun (your eyes under 0.7 m), it shoots, 점프 gets you up; every pill a finger's size and clear of everything",
		clash.is_empty() and said == [["고정 기관총 잡기", "첫 웨이브 시작"], ["기관총 놓기", "첫 웨이브 시작"], ["엎드려서 기관총 잡기", "첫 웨이브 시작"], ["일어나기", "첫 웨이브 시작"]] and did == [true, "hmg", false, true, "rifle", true, true, false, true, true, true, true] and fired[0] and fired[1] >= 4 and turned < -0.05 and eye < 0.7,
		[clash, said, did, fired, turned, eye])
	# ---- bitten there: the antidote's pill under the finger (the seconds beside it: run.tscn's _undead_rules)
	var gm: Game = main.game; h.rest_t = 60.0; clash.clear(); said.clear(); gm.safe_t = 0.0; P.invuln = 0.0; gm.antidotes = 1; gm.bitten(main.enemies.list[0]); await game_.call(0.3); look.call(); var ill := [gm.infected, gm.infect_t < 4.9 and gm.infect_t > 4.0]
	await _tap((main._touch_pills().anti[0] as Rect2).get_center()); await game_.call(0.1); ill.append_array([gm.inject_on, main._touch_pills().has("anti")]); await game_.call(1.8); ill.append_array([gm.inject_on, gm.infected, gm.antidotes, gm.ended])
	check("(1.107.0) bitten on the phone: the antidote's pill comes up, clear of every button and of the two other pills by a gun; tapped, the needle goes in and the pill is gone; within two seconds you are well, with one antidote fewer",
		clash.is_empty() and said == [["해독약 사용 (1)", "엎드려서 기관총 잡기", "첫 웨이브 시작"]] and ill == [true, true, true, false, false, false, 0, false], [clash, said, ill])
	main.picture.scene_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; main.to_menu(); Store.save = keep; Store.persist(); main.apply_settings(); await _frames(2)

# ---------------- a boss's page in the enemy book (1.111.0, C-ㅂ-15, the owner's: "도감에 보스칸에 … 자세히 보기를 누르면 …") ----------------
## by a finger: the book dragged down to 자세히 보기 at the foot of the giant's card, the button tapped, his page dragged through to its
## end, 돌아가기 tapped, and the phone's own back. Alone: -- --only=boss
func _boss_check() -> void:
	var ui = main.ui; var keyed: bool = ui.key_mode; ui.key_mode = false   # (a phone no key has been pressed on: in a whole run the checks before this have, and the focus is shown from then on)
	main.to_menu(); await _frames(2); ui.cx_tab = "enemy"; ui.cx_st = "2-2"; ui.open_sub("codex"); await get_tree().create_timer(0.5).timeout
	var book := _list(); var more: Button = ui.cx_list.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return str(b.get_meta("cx", "")).begins_with("more"))[0]
	var mid := book.get_global_rect().get_center(); var drags := 0
	while drags < 14 and not book.get_global_rect().encloses(more.get_global_rect()): await _drag(mid, Vector2(0, -70)); await get_tree().create_timer(0.35).timeout; drags += 1
	var there := [drags < 14, book.scroll_vertical > 100, more.get_global_rect().size.y >= 44.0]; var was := book.scroll_vertical
	await _drag(more.get_global_rect().get_center(), Vector2(0, 70)); await get_tree().create_timer(0.5).timeout   # (a drag that starts on the button only drags)
	var dragged := [ui.cur, book.scroll_vertical < was - 30]; book.ensure_control_visible(more); await _frames(3); var at := book.scroll_vertical
	await _tap(more.get_global_rect().get_center()); await get_tree().create_timer(0.6).timeout
	var page := _list(); var up := [ui.cur, page.scroll_vertical, get_viewport().gui_get_focus_owner() == null]; var issues: Array = ui.audit(); var mid2 := page.get_global_rect().get_center(); var n := 0
	var moved: Array = await _scrolls(mid2)
	while n < 24 and page.scroll_vertical < _room(page) - 1: await _drag(mid2, Vector2(0, -90)); await get_tree().create_timer(0.3).timeout; n += 1
	var last: Control = ui.boss_ui.rows[-1]; var foot := [n < 24, page.get_global_rect().grow(1.0).encloses(last.get_global_rect())]
	await _tap(_named(ui.screens.boss, "돌아가기").get_global_rect().get_center()); await get_tree().create_timer(0.5).timeout
	var back := [ui.cur, book.scroll_vertical == at, get_viewport().gui_get_focus_owner() == null]
	await _tap(more.get_global_rect().get_center()); await get_tree().create_timer(0.5).timeout; var again := [ui.cur, _list().scroll_vertical]
	main._back(); await get_tree().create_timer(0.5).timeout; var b1: String = ui.cur; main._back(); await get_tree().create_timer(0.4).timeout
	check("a boss's page on the phone (1.111.0, the owner's: \"… 밑에 자세히 보기를 누르면 …\"): a finger drags the enemy book down to 자세히 보기 at the foot of the giant's card, and a drag begun on it only drags; a tap opens his page at its top, nothing off it, squeezed, small or on another, no ring round anything; dragged through to its last row; 돌아가기 tapped is back in the book where it was, and so is the phone's own back, and once more the 메인메뉴",
		there == [true, true, true] and dragged == ["codex", true] and up == ["boss", 0, true] and issues.is_empty() and moved[0] > 40 and foot == [true, true] and back == ["codex", true, true] and again == ["boss", 0] and b1 == "codex" and ui.cur == "menu",
		[there, dragged, up, issues, moved, foot, n, back, again, b1, ui.cur])
	ui.cx_tab = "gun"; ui.cx_st = "all"; ui.key_mode = keyed
