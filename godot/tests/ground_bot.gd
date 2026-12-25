extends Node
## 최종장2 ((다음 버전)) played through by a bot on its feet, to see how hard it is and how its men fight. Not a test. Headless, in a minute or two:
## godot --headless --path godot res://tests/ground_bot.tscn -- --mode=easy|hard --skill=0..1 --seed=1 [--from=<goal 0..4>] [--to=<goal>] [--gun=smg] [--trace]
## skill: how soon it sees somebody, how fast it turns and how near the mark it holds the crosshair; whether it keeps down behind something
## between its bursts. It walks the way the mark on the screen shows, fights whoever it can see, goes behind something when it is hurt,
## waits for the medic when it is badly hurt, and presses E where there is something to do. Printed: each goal's end, what it cost, how
## the paratroopers spent their time and what of them hurt it.
var args := {}; var main; var R := RandomNumberGenerator.new()
var way := PackedVector2Array(); var wi := 0; var way_t := 0.0; var goal := Vector3.INF

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args(): var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Store.ephemeral = true; Cloud.mute(); main = load("res://main.tscn").instantiate(); add_child(main); main.set_process(false); main.set_physics_process(false)
	Store.save = Store.save0(); Store.fix_save(); Store.settings.dev = false; Store.settings.god = false; _go.call_deferred()

func _go() -> void:
	var mode := str(args.get("mode", "easy")); if mode != Store.mode(): Store.set_mode(mode)
	if args.has("gun"): Store.save.owned.push_back(str(args.gun)); Store.save.loadout[2] = str(args.gun)
	Store.save.cleared.push_back(23); seed(int(args.get("seed", "1"))); R.seed = int(args.get("seed", "1")); Store.save.asl = {"at": int(args.get("from", "0")), "time": 0, "coins": 0}; var t0 := Time.get_ticks_msec(); main.command("start 24"); print("begun in %d ms, state %s" % [Time.get_ticks_msec() - t0, main.state])
	if main.state != "playing": main.cut.finish() if main.state == "cutscene" else main._go_play()
	if args.has("gun"): main.guns.switch_to(str(args.gun))
	elif main.guns.slots.has("rifle"): main.guns.switch_to("rifle")
	var f: Assault = main.world.field.fight; var sk := f.sk; var pl: Player = main.player; var g: Game = main.game; var guns: Guns = main.guns; var skill := float(args.get("skill", "0.7")); sk.rng.seed = 24000 + int(args.get("seed", "1"))
	const DT := 1.0 / 30.0; var last := f.at; var t1 := Time.get_ticks_msec(); var n := 0; var worst := 0.0; var work := 0.0; var foe: Skirmish.Man = null; var react := 0.0; var notice := 0.0; var off := Vector2.ZERO; var hp0 := pl.hp; var shot_at := 0.0; var up_t := 0.0; var down_t := 0.0; var hide := -1; var spent := {}; var hurts := 0.0; var from_goal := [g.stats.time, pl.hp, 0]; var idle := 0.0; var coins := 0; var wait_t := 0.0; var strafe := 0.0; var most_seen := 0; var cover_t := 0.0; var stage_hurt := 0.0
	main.look_mode = "drag"; guns.look_mode = "drag"
	while Time.get_ticks_msec() - t1 < int(args.get("ms", "100000")) and g.stats.time < float(args.get("secs", "1500")):
		if f.at != last or f.out_t >= 0.0:
			print("%6.1f s goal %d done: took %.0f s, hurt by %.0f, killed %d, hp %.0f, rounds left %s" % [g.stats.time, last + 1, g.stats.time - from_goal[0], stage_hurt, g.kills - from_goal[2], pl.hp, str(guns.st())]); from_goal = [g.stats.time, pl.hp, g.kills]; last = f.at; stage_hurt = 0.0; way = PackedVector2Array()
			if f.out_t >= 0.0 or f.at > int(args.get("to", "9")): break
		if g.ended or g.cont_on or main.state in ["cont", "down", "gameover"]:
			if coins < int(args.get("coins", "0")): coins += 1; main.cont_use(); print("%6.1f s a coin" % g.stats.time); await get_tree().process_frame; continue
			print("%6.1f s FELL at goal %d (%s), killed %d" % [g.stats.time, f.at + 1, str(g.result), g.kills]); break
		# whom it sees
		react -= DT; notice -= DT; var eye := pl.pos + Vector3(0, pl.eye, 0); var seen := 0
		if foe != null and (foe.e == null or not foe.e.alive): foe = null
		if react <= 0.0:
			react = 0.35; var best: Skirmish.Man = null; var b := INF
			for m: Skirmish.Man in sk.men.values():
				var c := m.chest(); var d := c.distance_to(eye); if d > (75.0 if m.st != "hang" else 95.0): continue
				var a := absf(wrapf(atan2(-(c.x - eye.x), -(c.z - eye.z)) - pl.yaw, -PI, PI)); if a > 1.1 and m != foe and d > 12.0 and not (m.e.alert and m.shots > 0): continue
				if not (Phys.line_of_sight(eye, c) or Phys.line_of_sight(eye, m.eye())) or sk.smoked(eye, c): continue
				seen += 1; var s := d * (0.7 if m == foe else 1.0) * (0.8 if m.st == "up" or m.st == "open" else 1.0); if s < b: b = s; best = m
			most_seen = maxi(most_seen, seen)
			if best != foe and best != null: foe = best; notice = lerpf(0.8, 0.18, skill) * R.randf_range(0.8, 1.3); off = Vector2(R.randf_range(-1, 1), R.randf_range(-1, 1)) * lerpf(0.10, 0.03, skill)
			elif best == null: foe = null
		var fire := false; var see: bool = foe != null and (Phys.line_of_sight(eye, foe.chest()) or Phys.line_of_sight(eye, foe.eye()))
		if foe != null:
			var c := foe.chest() if Phys.line_of_sight(eye, foe.chest()) else foe.eye(); var d := c - eye; var far := d.length(); off *= exp(-DT * lerpf(1.2, 3.4, skill)); var wob := Vector2(sin(n * 0.11), cos(n * 0.083)) * lerpf(0.020, 0.005, skill)
			var wy := atan2(-d.x, -d.z) + off.x + wob.x; var wp := asin(clampf(d.y / far, -1, 1)) + off.y + wob.y; var sp := lerpf(2.2, 6.0, skill) * DT; var hand := lerpf(0.14, 0.34, skill)
			pl.yaw += clampf(wrapf(wy - pl.yaw, -PI, PI) * hand, -sp, sp); pl.pitch += clampf((wp - pl.pitch) * hand, -sp, sp)
			var e := absf(wrapf(atan2(-d.x, -d.z) - pl.yaw, -PI, PI)) + absf(asin(clampf(d.y / far, -1, 1)) - pl.pitch); fire = notice <= 0.0 and see and e < maxf(0.35 / far, 0.012) * lerpf(1.8, 1.1, skill)
		# where it walks
		main.joy = Vector2.ZERO; main.pad_sprint = false; way_t -= DT; strafe -= DT; var lost: float = hp0 - pl.hp; if lost > 0.0: shot_at = g.stats.time; hurts += lost; stage_hurt += lost
		hp0 = pl.hp; var pressed: bool = float(g.stats.time) - shot_at < 1.6 and shot_at > 0.0; var weak: bool = pl.hp < pl.max_hp * lerpf(0.30, 0.45, skill)
		if f.use != "" and not f.work and not see: f.press()
		if f.work: pass
		elif foe != null or pressed or (weak and wait_t < 14.0):
			wait_t = wait_t + DT if weak and foe == null else (0.0 if not weak else wait_t)
			var near := 1e9 if goal.x == INF else Vector2(goal.x - pl.pos.x, goal.z - pl.pos.z).length()
			if (pressed or weak) and cover_t <= 0.0 and R.randf() < skill + 0.2:      # (behind something, the nearest that hides it from him)
				cover_t = 5.0; var at := foe.e.pos if foe != null else pl.pos + Vector3(-sin(pl.yaw), 0, -cos(pl.yaw)) * 20.0; var q := sk.covers.best(self, pl.pos, at, 14.0, clampf(pl.pos.distance_to(at), 10.0, 45.0), 4.0, 70.0, R); if not q.is_empty(): var w: Vector2 = sk.covers.at[q[0]]; way = sk.ways.find(pl.pos, Vector3(w.x, 0, w.y)); wi = 0; hide = q[0]
			cover_t -= DT
			if hide >= 0 and wi < way.size(): _walk(pl, true, foe == null or not see)
			elif hide >= 0:
				# behind it: up for a burst or two, down for a breath
				if pl.duck:
					down_t -= DT
					if down_t <= 0.0 and not (weak and wait_t < 14.0): main.duck(); up_t = R.randf_range(1.6, 3.2)
				elif foe != null and see:
					up_t -= DT
					if up_t <= 0.0 or (lost > 0.0 and R.randf() < skill): main.duck(); down_t = R.randf_range(0.8, 1.8)
				elif weak: main.duck(); down_t = 4.0
			elif see and strafe <= 0.0: strafe = R.randf_range(0.5, 1.2); main.joy = Vector2([-1.0, 0.0, 1.0][R.randi() % 3], 0)
			if hide < 0 and see and foe.off() > 40.0 and not pressed: main.joy = Vector2(0, -1)
		else:
			cover_t = 0.0; wait_t = 0.0; hide = -1; if pl.duck: main.duck()
			var to := f.spot(); if way_t <= 0.0 or wi >= way.size() or goal.distance_to(to) > 3.0: goal = to; way_t = 3.0; way = sk.ways.find(pl.pos, to); wi = 0
			_walk(pl, false, true)
		if guns.st().mag < 9 and (foe == null or not see) and guns.reload_t <= 0.0: guns.want_reload()
		idle = 0.0 if foe != null or pressed else idle + DT
		var held_ := guns.trigger; guns.trigger = fire and (guns.cur != "pistol" or n % 6 < 3); if guns.trigger and not held_: guns.trigger_edge = true
		guns.ads_held = foe != null and see and foe.off() > 24.0
		for m: Skirmish.Man in sk.men.values(): if m.e.alert: spent[m.st] = float(spent.get(m.st, 0.0)) + DT
		var q := Time.get_ticks_usec(); main.tick(DT); var ms := (Time.get_ticks_usec() - q) / 1000.0; worst = maxf(worst, ms); work += ms; n += 1; main.hudd.update(DT)
		if args.has("trace") and n % 60 == 0:
			var by := {}; for m: Skirmish.Man in sk.men.values(): if m.e.alert: by[m.st] = int(by.get(m.st, 0)) + 1
			print("  %5.1f s at %.0f,%.0f,%.1f hp %.0f goal %d %s | foe %s %s | awake %s | mates %s | use %s %s clock %.0f held %.0f | gun %s %d/%s" % [g.stats.time, pl.pos.x, pl.pos.z, pl.pos.y, pl.hp, f.at + 1, "DUCK" if pl.duck else "", foe.e.type + " %.0f m " % foe.e.pos.distance_to(pl.pos) + foe.st if foe != null else "-", "seen" if see else "", str(by), f.mates.state, f.use, "work" if f.work else "", f.clock, f.held, guns.cur, guns.st().mag, str(guns.st().reserve)])
		if n % 300 == 0: await get_tree().process_frame
	print("END %s mode %s skill %.2f seed %s: %.0f s, goal %d, kills %d, hp %.0f, hurt %.0f, earned %d, shots %d hits %d heads %d | %.2f ms a tick, %.1f worst | ways %d, %.2f ms most | men's time %s | most seen at once %d" % [g.result if g.result != "" else ("WON" if f.out_t >= 0.0 else "(still on)"), mode, skill, str(args.get("seed", "1")), g.stats.time, f.at + 1, g.kills, pl.hp, hurts, g.stats.earned, guns.shots, guns.hits, g.stats.heads, work / maxi(1, n), worst, sk.ways.count, sk.ways.most / 1000.0, ", ".join(spent.keys().map(func(k: String) -> String: return "%s %.0f" % [k, spent[k]])), most_seen])
	get_tree().quit()

## along its way: facing where it goes while there is nobody to look at
func _walk(pl: Player, run: bool, look: bool) -> void:
	while wi < way.size() and Vector2(way[wi].x - pl.pos.x, way[wi].y - pl.pos.z).length() < (0.45 if wi < way.size() - 1 else 0.25): wi += 1
	if wi >= way.size(): return
	var h := way[wi] - Vector2(pl.pos.x, pl.pos.z); var want := atan2(-h.x, -h.y)
	if look: pl.yaw += clampf(wrapf(want - pl.yaw, -PI, PI), -0.2, 0.2); pl.pitch = move_toward(pl.pitch, 0.0, 0.06)
	var a := wrapf(want - pl.yaw, -PI, PI); main.joy = Vector2(-sin(a), -cos(a)); main.pad_sprint = run and absf(a) < 0.4
