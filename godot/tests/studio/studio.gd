extends "res://tests/fight.gd"
## 촬영소 (다음 버전): the auto-player (tests/fight.gd's bot) plays a stage in the real game while a camera of its own films
## it. The fight goes on by the player's own eye (Main.cam); only what the picture is drawn from changes (_look). It is no part
## of the game that is given out (export_presets.cfg leaves tests/ out).
## Options, after "--": --stage=1 --seed=0 --from=0 (seconds of the fight passed over before the film begins) --secs=9
## --shots=eye,hero,orbit,rail (one after another, each as long) --who=man or woman (3인칭: the hero is there to be seen)
## --level=high --slow=0.25 (hero and orbit) --dof (what is far off blurred; Forward+ only) --music=0 (the sounds alone)
## --do="0:stampede;14:killall" (the game's own words for its tests, Main.command, at these seconds of the fight, --from's too)
## --trace (how the fight stood each second: the same line again means the same fight again)
## The first second of every film is not part of it: the fight stands still while the briefing fades away. Cut it off (-ss 1).
const STEP := 1.0 / 60.0
var o := {"stage": "1", "seed": "0", "from": "0", "secs": "9", "shots": "eye,orbit,rail", "who": "", "level": "high", "slow": "0.25", "music": "1"}
var lens: Camera3D; var on := false; var t := 0.0; var frames := 0; var now := -1; var subject = null; var walls := 0; var hid := 0; var mark := ""
var idle := 0.0; var todo: Array = []; var n := 0; var side := KEY_A; var side_t := 0.0; var path_t := 0.0; var path := Vector2.ZERO; var last := Vector3.ZERO; var stuck := 0.0

## after the game's own frame and before it is drawn: where the camera goes
class After extends Node:
	var studio
	func _process(delta: float) -> void: studio.film(delta / maxf(Engine.time_scale, 0.001))   # (the film's own seconds, slowed or not)

func _ready() -> void:
	Store.ephemeral = true; Cloud.mute()   # (first of all: the player's save, settings and account are never touched)
	for a: String in OS.get_cmdline_user_args():
		var i := a.find("="); o[a.substr(2, i - 2) if i > 0 else a.substr(2)] = a.substr(i + 1) if i > 0 else "1"
	for q in str(o.get("do", "")).split(";", false): todo.push_back([float(q.get_slice(":", 0)), q.substr(q.find(":") + 1)])
	main = load("res://main.tscn").instantiate(); add_child(main); await get_tree().process_frame
	Store.save = Store.save0(); Store.save.owned = ["rifle"]; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]
	Store.save.items.helmet = 1; Store.save.items.vest = 10; Store.fix_save(); main.command("gfx " + str(o.level))
	if o.who != "": _third(true, str(o.who))   # (before the stage begins; another fight than in 1인칭)
	var st := int(o.stage); seed(7000 + st + int(o.seed)); main.command("start %d" % st); main.game.flow_budget = -1   # (the same fight every time)
	Store.settings.dev = true; Store.settings.god = true
	if main.game.rm != null: main.game.rm.auto = true   # (stage 6: your fighter by itself too)
	if main.game.rehearsal != null:
		while main.game.rehearsal.busy(): main.game.rehearsal.step()   # (every look drawn once ahead: no hitch in the film)
	main.set_process_unhandled_input(false)   # (the real mouse and keys; the bot's are given to the game by hand)
	if o.music == "0": main.command("music off")
	lens = Camera3D.new(); lens.near = main.cam.near; lens.far = main.cam.far; lens.cull_mask = main.cam.cull_mask; lens.keep_aspect = main.cam.keep_aspect; add_child(lens)
	for i in int(float(o.from) * 60.0): _due(i * STEP); _hands(STEP); main._process(STEP)
	var lead := 0.0; main.hold = true
	while lead < 0.9999: await get_tree().process_frame; lead += get_process_delta_time()
	main.hold = false; var a := After.new(); a.studio = self; a.process_priority = 100; add_child(a); on = true

## before the game's own frame
func _process(delta: float) -> void:
	if on: _hands(delta)

func _hands(dt: float) -> void:
	if main.state == "cutscene": main.cut.skip()
	if main.state == "paused": main.ui.show_screen(""); main._set_state("playing"); Snd.away(false)   # (another window was clicked)
	if main.state != "playing": return
	var pl = main.player; var en = main.enemies; var eye: Vector3 = main.cam.global_position; n += 1
	var s: Dictionary = main.guns.st(); s.reserve = maxi(int(s.reserve), 240)   # (never out of rounds; it still reloads)
	if int(s.mag) == 0: _tap(KEY_R)
	var q = _target(en, eye) if n % 6 == 0 or cur == null or not cur.alive else cur
	if q != null:
		var to: Vector3 = _aim_at(q) - eye; var w := Vector2(atan2(-to.x, -to.z), asin(clampf(to.y / maxf(to.length(), 0.001), -1.0, 1.0)))
		if main.v3.on and main.v3.aim_from(eye + to).is_finite(): w = main.v3.aim_from(eye + to)
		_turn(pl, wrapf(w.x - pl.yaw, -PI, PI) * minf(1.0, dt * 9.0), (w.y - pl.pitch) * minf(1.0, dt * 9.0))   # (onto it softly: a hand, not a machine)
		_fire(true); _key(KEY_W, to.length() > 26.0); side_t -= dt
		if side_t <= 0.0: side_t = 1.4; _key(side, false); side = KEY_D if side == KEY_A else KEY_A; _key(side, true)
	else:
		_fire(false); _key(KEY_A, false); _key(KEY_D, false); path_t -= dt
		if path_t <= 0.0: path_t = 0.5; path = _path_to_nearest(en, pl)
		if path != Vector2.ZERO: _turn(pl, wrapf(atan2(-path.x, -path.y) - pl.yaw, -PI, PI) * minf(1.0, dt * 5.0), -pl.pitch * minf(1.0, dt * 5.0))
		_key(KEY_W, path != Vector2.ZERO)
	stuck = stuck + dt if (pl.pos as Vector3).distance_to(last) < 0.6 * dt and keys.get(KEY_W, false) else 0.0
	if stuck > 0.6: stuck = 0.0; _tap(KEY_SPACE)
	last = Vector3(pl.pos)

func _due(at: float) -> void:
	while not todo.is_empty() and at >= todo[0][0]: print("DO %s at %.2f s" % [todo[0][1], at]); main.command(todo.pop_front()[1])

## the picture is drawn from this camera (what View3.pick does for its own, every frame: it takes it back when it changes its mind)
func _look(c: Camera3D) -> void:
	main.vcam = c; main.enemies.vcam = c; main.picture.follow = c
	if not c.current: c.make_current()

## a way for the camera through these points, without corners (a point given to Curve3D without its two handles is one)
static func rail(p: Array) -> Curve3D:
	var c := Curve3D.new()
	for i in p.size(): var h: Vector3 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]) / 6.0; c.add_point(p[i], -h, h)
	return c

func film(real: float) -> void:
	if not on: return
	idle = 0.0 if main.state == "playing" else idle + real
	if idle > 3.0: _end("OVER (the stage is %s)" % main.state)   # (won, or its bag is being opened: there is no more fight to film)
	if idle > 0.0: return
	t += real; frames += 1; var shots := str(o.shots).split(","); var each := float(o.secs) / shots.size()
	var i := mini(int(t / each), shots.size() - 1); var s := shots[i]; var k := clampf(t / each - i, 0.0, 1.0)
	_due(float(o.from) + t)
	if i != now:
		now = i; subject = cur; Engine.time_scale = float(o.slow) if s in ["hero", "orbit"] else 1.0; AudioServer.playback_speed_scale = Engine.time_scale
		print("SHOT %s at %.2f s, kills %d" % [s, t, main.game.kills])
	main.hud.visible = false; main.touch_ui.visible = false; main.ui.visible = false; main.view.visible = s == "eye" or main.v3.up_now   # (each frame: the game shows them again)
	for b in get_tree().get_nodes_in_group("hp_bar"): (b as Node3D).visible = false
	if HpBar._num != null and is_instance_valid(HpBar._num): HpBar._num.visible = false
	if s == "eye": _look(main.v3.cam if main.v3.up_now else main.cam)
	else:
		var at := Vector3.ZERO; lens.fov = 40.0
		match s:
			"hero":   # round the hero, from the front (--who)
				var a: float = main.player.yaw + PI + lerpf(-0.9, 0.5, k); at = main.player.pos + Vector3(0, 1.25, 0); lens.position = at + Vector3(sin(a) * 3.0, 0.15, cos(a) * 3.0)
			"orbit":   # round whoever the bot was shooting at as the shot began
				at = _aim_at(subject) if subject != null else main.player.pos + Vector3(0, 1.25, 0); lens.position = at + Vector3(cos(k * 2.1) * 4.2, 0.9, sin(k * 2.1) * 4.2)
			"rail":   # along a curve, slowly off and slowly to a stop (these points are stage 1's)
				var c := rail([Vector3(-40, 14, 46), Vector3(-18, 9, 30), Vector3(6, 5, 22), Vector3(24, 3, 6)]); at = Vector3(0, 2.5, 0); lens.fov = 50.0
				lens.position = c.sample_baked(smoothstep(0.0, 1.0, k) * c.get_baked_length(), true)
		lens.look_at(at); _look(lens)
		if o.has("dof"):   # (Picture hands the camera's own attributes on to the one that draws)
			if lens.attributes == null: lens.attributes = CameraAttributesPractical.new()
			var b := lens.attributes as CameraAttributesPractical; b.dof_blur_far_enabled = true; b.dof_blur_far_distance = lens.position.distance_to(at) + 1.5; b.dof_blur_far_transition = 6.0; b.dof_blur_amount = 0.12
		main.world._lamp_t = 0.0; main.world.update_world(0.0, main.time, lens.position.x, lens.position.z)   # (the lamps' lights and the moon's shadow about the camera, not the player)
		var d := lens.position.distance_to(at)
		if _cam_in_wall(lens): walls += 1
		if s != "rail" and (not Phys.line_of_sight(lens.position, at) or main.enemies.sight(lens.position, (at - lens.position) / d, d) < d - 1.2): hid += 1   # (a wall, or somebody, before whom it looks at)
	if o.has("trace") and frames % 60 == 0: mark += "%.3f,%.3f,%d,%d " % [main.player.pos.x, main.player.pos.z, main.game.kills, main.game.stats.shots]
	if t >= float(o.secs) - 0.0001: _end("DONE")

func _end(how: String) -> void:
	on = false; _let_go(); Engine.time_scale = 1.0; AudioServer.playback_speed_scale = 1.0
	print("%s %.2f s, %d frames, kills %d; the camera in a wall in %d, its subject hidden in %d" % [how, t, frames, main.game.kills, walls, hid])
	if o.has("trace"): print("TRACE ", mark.md5_text(), " ", mark)
	get_tree().quit()
