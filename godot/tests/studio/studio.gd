extends "res://tests/fight.gd"
## 촬영소 (1.111.0): the auto-player (tests/fight.gd's bot) plays a stage in the real game while a camera of its own films
## it. The fight goes on by the player's own eye (Main.cam); only what the picture is drawn from changes (_look). It is no part
## of the game that is given out (export_presets.cfg leaves tests/ out).
## A film is a file, shots/<name>.json (README.md tells what may stand in it): --shot=<name>. What is given here as well goes
## before what the file says. Options, after "--": --stage=1 --seed=0 --from=0 (seconds of the fight passed over before the film
## begins) --secs=9 --shots=eye,hero,orbit,rail (without a file: one after another, each as long; cams.gd has the seven kinds)
## --who=man or woman (3인칭: the hero is there to be seen; another fight than in 1인칭) --level=high --slow=0.25 --dof --hud
## --music=0 (the sounds alone) --bot=fight (or hold, walk, run) --hand=2.5 (how far the bot's eye may turn in a frame, in
## degrees) --do="0:stampede;14:killall" (the game's own words for its tests, Main.command, at these seconds of the fight,
## --from's too) --intro (the film before the stage, by the game's own camera) --trace (how the fight stood each second: the
## same line again means the same fight again)
## --title (the 초기화면 alone) --snap=2.5,4 (instead of a film: pictures at these seconds of it, ../film/steam/<shot>_<second>.png)
## The first second of every film is not part of it: the fight stands still while the briefing fades away. Cut it off (-ss 1).
const STEP := 1.0 / 60.0
const Cams := preload("res://tests/studio/cams.gd")
const DIR := "res://tests/studio/shots/"
var o := {"stage": "1", "seed": "0", "from": "0", "secs": "9", "shots": "eye,orbit,rail", "who": "", "level": "high", "music": "0", "bot": "fight", "hand": "2.5"}
var plan: Array = []          # the shots: {"kind", "secs", ...}
var speeds: Array = []        # [frame of the fight, how fast it goes from there on] (the live mode's files)
var views: Array = []         # [frame of the fight, whose back is seen from there on: "man", "woman", or "" for 1인칭] (the same)
var todo: Array = []          # [second of the fight, a word for Main.command]
var lens: Camera3D; var rig; var on := false
var gf := 0                   # the frames of the fight gone by, those passed over too
var frames := 0; var total := 0; var now := -1; var ends: Array = []
var walls := 0; var hid := 0; var seen := 0; var most := 0.0; var most_at := 0; var was = null; var mark: Array = []; var bot_most := 0.0; var bot_was := Vector3.ZERO
var idle := 0.0; var n := 0; var side := KEY_A; var side_t := 0.0; var path_t := 0.0; var path := Vector2.ZERO; var last := Vector3.ZERO; var stuck := 0.0; var spin := Vector2.ZERO; var way := 0.0; var way_t := 0.0

## after the game's own frame and before it is drawn: where the camera goes
class After extends Node:
	var studio
	func _process(_delta: float) -> void: studio.film()

func _ready() -> void:
	Store.ephemeral = true; Cloud.mute()   # (first of all: the player's save, settings and account are never touched)
	_options()
	main = load("res://main.tscn").instantiate(); add_child(main); await get_tree().process_frame
	if o.has("title"): main.command("gfx " + str(o.level)); Music.off = true; main.to_title(); _after(); on = true; return
	_begin()
	if o.has("intro"): await _lead(); main.command("start %d intro" % int(o.stage)); on = true; _after(); return
	while gf < int(o.get("skip", 0)): var dt := STEP * Engine.time_scale; _before(dt); main._process(dt)
	await _lead(); _after(); on = true

func _options() -> void:
	var given := {}
	for a: String in OS.get_cmdline_user_args():
		var i := a.find("="); given[a.substr(2, i - 2) if i > 0 else a.substr(2)] = a.substr(i + 1) if i > 0 else "1"
	var file := {}
	if given.has("shot"):
		var at: String = given.shot if ":" in str(given.shot) else DIR + str(given.shot) + ".json"
		var got = JSON.parse_string(FileAccess.get_file_as_string(at))
		if got is Dictionary: file = got
		else: print("CHECK %s BAD: the file cannot be read" % given.shot); get_tree().quit(1)
	for k in file:
		if not k in ["shots", "do", "speeds", "views", "note"]: o[k] = file[k]
	for k in given: o[k] = given[k]
	speeds = (file.get("speeds", []) as Array).duplicate(true); views = (file.get("views", []) as Array).duplicate(true)
	for q in file.get("do", []): todo.push_back([float(q[0]), str(q[1])])
	if given.has("do"):
		todo.clear()
		for q in str(given.do).split(";", false): todo.push_back([float(q.get_slice(":", 0)), q.substr(q.find(":") + 1)])
	if file.has("shots") and not given.has("shots"): plan = file.shots.duplicate(true)
	else:
		var ks := str(o.shots).split(",")
		for k in ks: plan.push_back({"kind": k, "secs": float(o.secs) / ks.size()})
	for s: Dictionary in plan:
		if given.has("slow"): s.slow = float(given.slow)
		for k in ["dof", "hud"]:
			if o.has(k): s[k] = true
		total += roundi(float(s.get("secs", 3.0)) * 60.0); ends.push_back(total)
	o.skip = int(o.skip) if o.has("skip") else roundi(float(o.from) * 60.0)

## the stage, as it stands when the fight begins: the same every time for the same options
func _begin() -> void:
	Store.save = Store.save0(); Store.save.owned = ["rifle"]; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]
	Store.save.items.helmet = 1; Store.save.items.vest = 10; Store.fix_save(); main.command("gfx " + str(o.level))
	if o.who != "": _third(true, str(o.who))   # (before the stage begins; another fight than in 1인칭)
	if o.has("race"): Store.settings.realmRace = str(o.race)
	if o.has("mode"): Store.settings.realmMode = str(o.mode); Store.settings.altarMode = str(o.mode)
	if o.has("gun"): Store.save.owned = [str(o.gun), "pistol"]; Store.save.loadout[0] = str(o.gun)
	var st := int(o.stage); seed(7000 + st + int(o.seed)); main.command("start %d" % st); main.game.flow_budget = -1   # (the same fight every time)
	Store.settings.dev = true; Store.settings.god = true
	if main.game.rm != null: main.game.rm.auto = true   # (stage 6: your fighter by itself too)
	if main.game.rehearsal != null:
		while main.game.rehearsal.busy(): main.game.rehearsal.step()   # (every look drawn once ahead: no hitch in the film)
	main.set_process_unhandled_input(false)   # (the real mouse and keys; the bot's are given to the game by hand)
	if str(o.music) == "0": main.command("music off")
	lens = Camera3D.new(); lens.near = main.cam.near; lens.far = main.cam.far; lens.cull_mask = main.cam.cull_mask; lens.keep_aspect = main.cam.keep_aspect; add_child(lens)
	rig = Cams.new(); rig.studio = self; rig.main = main; rig.lens = lens

func _lead() -> void:
	main.hold = true
	for i in 60: await get_tree().process_frame
	main.hold = false
func _after() -> void: var a := After.new(); a.studio = self; a.process_priority = 100; add_child(a)

## before the game's own frame
func _process(delta: float) -> void:
	if on and not o.has("title"): _before(delta)

func _before(dt: float) -> void:
	while not todo.is_empty() and gf >= int(todo[0][0] * 60.0): print("DO %s at %.2f s" % [todo[0][1], gf * STEP]); main.command(todo.pop_front()[1])
	while not speeds.is_empty() and gf >= int(speeds[0][0]): _speed(float(speeds.pop_front()[1]))   # (from the next frame on)
	while not views.is_empty() and gf >= int(views[0][0]): var w := str(views.pop_front()[1]); _third(w != "", w if w != "" else "man")
	if gf % 60 == 0 and main.state == "playing": mark.push_back(_stand_now())
	_hands(dt); gf += 1

func _stand_now() -> String:
	var all := 0.0
	for e in main.enemies.list: all += e.pos.x + e.pos.z * 3.0
	if main.game.rm != null:
		for f in main.game.rm.all: all += f.pos.x + f.pos.z * 3.0 + f.hp
	return "%d:%.2f,%.2f,%.2f,%d,%d" % [gf, main.player.pos.x, main.player.pos.z, all, main.game.kills, main.game.stats.shots]

func _speed(k: float) -> void: Engine.time_scale = k; AudioServer.playback_speed_scale = k

## what the bot does: "fight" (as a player), "hold" (shoots from where it stands), "walk" (goes to them, shoots at nobody), "run"
## (straight on as fast as it can, round what stands in the way: on an animal's back too), "still"
func _way() -> String: return str(plan[now].get("bot", o.bot)) if now >= 0 and now < plan.size() else str(o.bot)

func _hands(dt: float) -> void:
	if main.state == "cutscene" and not o.has("intro"): main.cut.skip()
	if main.state == "paused": main.ui.show_screen(""); main._set_state("playing"); Snd.away(false)   # (another window was clicked)
	if main.state != "playing": return
	var pl = main.player; var en = main.enemies; var eye: Vector3 = main.cam.global_position; n += 1; var what := _way()
	if main.game.rm != null:   # (stage 6: he fights by himself; whom he is at is only for the camera)
		if n % 30 == 1 or cur == null or not cur.alive: cur = rig.rival()
		return
	var s: Dictionary = main.guns.st(); s.reserve = maxi(int(s.reserve), 240)   # (never out of rounds; it still reloads)
	if int(s.mag) == 0: _tap(KEY_R)
	var q = _target(en, eye) if n % 6 == 0 or cur == null or not cur.alive else cur
	if what in ["walk", "run", "still"]:
		_fire(false); _key(KEY_A, false); _key(KEY_D, false)
		if what == "still": _key(KEY_W, false); return
		way_t -= dt
		if way_t <= 0.0:
			way_t = 0.25
			if what == "run": way = _open(pl)
			else: var p := _path_to_nearest(en, pl); way = atan2(-p.x, -p.y) if p != Vector2.ZERO else pl.yaw
		_ease(pl, wrapf(way - pl.yaw, -PI, PI) * 0.35, -pl.pitch, dt); _key(KEY_W, true)
		_shift(what == "run")
	elif q != null:
		_shift(false); var to: Vector3 = _aim_at(q) - eye; var w := Vector2(atan2(-to.x, -to.z), asin(clampf(to.y / maxf(to.length(), 0.001), -1.0, 1.0)))
		if main.v3.on and main.v3.aim_from(eye + to).is_finite(): w = main.v3.aim_from(eye + to)
		var off := Vector2(wrapf(w.x - pl.yaw, -PI, PI), w.y - pl.pitch)
		_ease(pl, off.x, off.y, dt); _fire(off.length() < 0.16); _key(KEY_W, to.length() > 26.0 and what != "hold"); side_t -= dt
		if what == "hold": _key(KEY_A, false); _key(KEY_D, false)
		elif side_t <= 0.0: side_t = 1.4; _key(side, false); side = KEY_D if side == KEY_A else KEY_A; _key(side, true)
	else:
		_fire(false); _key(KEY_A, false); _key(KEY_D, false); path_t -= dt
		if path_t <= 0.0: path_t = 0.5; path = _path_to_nearest(en, pl)
		if path != Vector2.ZERO: _ease(pl, wrapf(atan2(-path.x, -path.y) - pl.yaw, -PI, PI) * 0.6, -pl.pitch * 0.6, dt)
		_key(KEY_W, path != Vector2.ZERO and what != "hold")
	stuck = stuck + dt if (pl.pos as Vector3).distance_to(last) < 0.6 * dt and keys.get(KEY_W, false) else 0.0
	if stuck > 0.6: stuck = 0.0; _tap(KEY_SPACE)
	last = Vector3(pl.pos)

func _shift(down: bool) -> void:   # (the game reads this one from Input itself)
	if bool(keys.get(KEY_SHIFT, false)) == down: return
	keys[KEY_SHIFT] = down; var e := InputEventKey.new(); e.physical_keycode = KEY_SHIFT; e.keycode = KEY_SHIFT; e.pressed = down; Input.parse_input_event(e); Input.flush_buffered_events()

## the bot's eye turned towards there as a hand turns a mouse: it gathers speed, never goes faster than --hand, and slows down
## before it is there
func _ease(pl, dyaw: float, dpitch: float, dt: float) -> void:
	var off := Vector2(dyaw, dpitch); var far := off.length(); var top := deg_to_rad(float(o.hand)) * 60.0; var gain := top / 0.14
	spin = spin.move_toward(off / maxf(far, 0.0001) * minf(minf(top, far * 11.0), sqrt(1.4 * gain * far)), gain * dt)
	_turn(pl, spin.x * dt, spin.y * dt)

## the way nearest to straight on that is open for 14 m
func _open(pl) -> float:
	var at: Vector3 = pl.pos + Vector3(0, 1.0, 0); var best: float = pl.yaw; var far := -1.0
	for d: float in [0.0, 0.2, -0.2, 0.45, -0.45, 0.8, -0.8, 1.2, -1.2, 1.7, -1.7, 2.4, -2.4, PI]:
		var f := Vector3(-sin(pl.yaw + d), 0, -cos(pl.yaw + d)); var r := Vector3(f.z, 0, -f.x) * 1.0; var free := 0.0
		for m: float in [4.0, 8.0, 14.0]:
			if not (Phys.line_of_sight(at + r, at + r + f * m) and Phys.line_of_sight(at - r, at - r + f * m)): break
			free = m
		if free >= 14.0: return pl.yaw + d
		if free > far: far = free; best = pl.yaw + d
	return best

## the picture is drawn from this camera (what View3.pick does for its own, every frame: it takes it back when it changes its mind)
func _look(c: Camera3D) -> void:
	main.vcam = c; main.enemies.vcam = c; main.picture.follow = c
	if not c.current: c.make_current()

## what of the screen's own is seen (each frame: the game shows them again)
func _bare(hud: bool, hands: bool) -> void:
	main.hud.visible = hud; main.touch_ui.visible = false; main.ui.visible = hud; main.view.visible = hands or main.v3.up_now
	if hud: return
	for b in get_tree().get_nodes_in_group("hp_bar"): (b as Node3D).visible = false
	if HpBar._num != null and is_instance_valid(HpBar._num): HpBar._num.visible = false

func _light(at: Vector3) -> void: main.world._lamp_t = 0.0; main.world.update_world(0.0, main.time, at.x, at.z)   # (the lamps' lights and the moon's shadow about the camera, not the player)

var snaps: Array = []
func _snap() -> void:
	var nm := "%s_%.2f.png" % [o.get("shot", "stage" + str(o.stage)), frames * STEP]; var last_one: bool = snaps.size() == 1; snaps.pop_front(); await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("res://").path_join("../../film/steam").simplify_path(); DirAccess.make_dir_recursive_absolute(dir); var img := get_viewport().get_texture().get_image(); img.convert(Image.FORMAT_RGB8)
	print("SHOT snap %s %s %s" % [nm, img.get_size(), "ok" if img.save_png(dir.path_join(nm)) == OK else "NOT saved"])
	if last_one: on = false; get_tree().quit()

func film() -> void:
	if not on: return
	if o.has("snap"):
		if frames == 0: snaps = Array(str(o.snap).split(",")).map(func(q): return maxi(1, roundi(float(q) * 60.0)))
		if not snaps.is_empty() and frames + 1 == snaps[0]: _snap.call_deferred()
	if o.has("title"):   # (the game's name alone: without the boxes to press)
		for b in main.ui.screens["title"].find_children("*", "Button", true, false): (b as Control).modulate.a = 0.0
	if o.has("intro") or o.has("title"):   # (the game's own picture, as it is)
		frames += 1
		if o.has("intro") and main.state != "cutscene" and frames > 3 or frames >= int((float(o.secs) + (1.0 if o.has("title") else 0.0)) * 60.0): _end("DONE")
		return
	idle = 0.0 if main.state == "playing" else idle + STEP
	if idle > 3.0: _end("OVER (the stage is %s)" % main.state); return   # (won, or its bag is being opened: there is no more fight to film)
	if idle > 0.0: return
	var i := 0
	while i < plan.size() - 1 and frames >= int(ends[i]): i += 1
	var s: Dictionary = plan[i]; var first := 0 if i == 0 else int(ends[i - 1]); var k := clampf(float(frames - first) / maxf(int(ends[i]) - first - 1, 1), 0.0, 1.0)
	var cut := i != now; frames += 1
	if cut:
		_tally(); now = i
		if s.has("slow") or i > 0 and plan[i - 1].has("slow"): _speed(float(s.get("slow", 1.0)))
		print("SHOT %s at %.2f s, kills %d" % [s.kind, (frames - 1) * STEP, main.game.kills])
	var own: bool = s.kind in ["eye", "third"]; _bare(bool(s.get("hud", false)), own)
	var look: Camera3D = (main.v3.cam if main.v3.up_now else main.cam) as Camera3D
	if own: _look(look)
	else:
		rig.shoot(s, k, cut); _look(lens); _light(lens.position); look = lens; seen += 1
		if _cam_in_wall(lens): walls += 1
		if s.kind != "path" and rig.hidden(lens.position): hid += 1   # (a wall, or somebody, before whom it looks at)
	var dir: Vector3 = -look.global_basis.z
	if was != null and not cut and s.kind != "eye": var a := rad_to_deg(dir.angle_to(was)); if a > most: most = a; most_at = frames
	was = dir; var b: Vector3 = -main.cam.global_basis.z
	if bot_was != Vector3.ZERO: bot_most = maxf(bot_most, rad_to_deg(b.angle_to(bot_was)))
	bot_was = b
	if frames >= total: _end("DONE")

var _t0 := [0, 0]
func _tally() -> void:   # how the shot just over went
	if now >= 0 and (walls > _t0[0] or hid > _t0[1]): print("SHOT   (%s: in a wall %d, hidden %d)" % [plan[now].kind, walls - _t0[0], hid - _t0[1]])
	_t0 = [walls, hid]

func _end(how: String) -> void:
	on = false; _let_go(); _speed(1.0); _tally()
	print("%s %.2f s, %d frames, kills %d; the camera in a wall in %d, its subject hidden in %d, turned %.2f degrees in a frame at most (frame %d); the bot's eye %.2f" % [how, frames * STEP, frames, main.game.kills, walls, hid, most, most_at, bot_most])
	if o.has("trace"): var l := " ".join(mark); print("TRACE ", l.md5_text(), " ", l)
	if o.has("check"):
		var bad: Array = []
		if how != "DONE": bad.push_back("the stage ended")
		if walls > 0: bad.push_back("in a wall")
		if hid * 10 >= maxi(seen, 1): bad.push_back("hidden")
		if most >= 2.0: bad.push_back("turns too fast")
		print("CHECK %s %s: wall %d, hidden %d of %d, turn %.2f at %d, kills %d" % [o.get("shot", "?"), "ok" if bad.is_empty() else "BAD (" + ", ".join(bad) + ")", walls, hid, seen, most, most_at, main.game.kills])
	get_tree().quit()
