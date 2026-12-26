extends Node
## 최종장2 ((다음 버전)) played through by a bot on its feet, to see how hard it is and how its men fight. Not a test. Headless, in a minute or two:
## godot --headless --path godot res://tests/ground_bot.tscn -- --mode=easy|hard --skill=0..1 --seed=1 [--from=<goal 0..4>] [--to=<goal>] [--gun=smg] [--trace]
## skill: how soon it sees somebody, how fast it turns and how near the mark it holds the crosshair; whether it keeps down behind something
## between its bursts. It walks the way the mark on the screen shows, fights whoever it can see, goes behind something when it is hurt,
## waits for the medic when it is badly hurt, and presses E where there is something to do. Printed: each goal's end, what it cost, how
## the paratroopers spent their time and what of them hurt it.
## --movie [--since=<s>] [--secs=<s>] [--nogun] with Godot's own --write-movie <dir>/x.png --fixed-fps 30: so much of the fight, a picture and
## a thirtieth of a second of its sound for each step ([--film]: the opening film before it, and the last one after it).
## In a window instead, --screens=all (or some of board,brief,start,walk,men,siege,store,box,radar,room,nest,plate,beacon,tower,map,pause,cont,lost,won,codex) with
## --out=<folder>: those screens pictured, nothing in anybody's hands (--guns: as they are), and what Ui.audit says of each menu.
## [--touch] [--notch: a camera hole] [--money=n]
## fight.tscn plays the stage with the same bot (hired: play() alone, in the game it is given).
var args := {}; var main; var R := RandomNumberGenerator.new()
var way := PackedVector2Array(); var wi := 0; var way_t := 0.0; var goal := Vector3.INF

var with_us := {}; var hired := false
func _ready() -> void:
	if hired: return
	for a: String in OS.get_cmdline_user_args(): var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Store.ephemeral = true; Cloud.mute(); main = load("res://main.tscn").instantiate(); add_child(main); main.set_process(false); main.set_physics_process(false)
	Store.save = Store.save0(); Store.fix_save(); Store.settings.dev = false; Store.settings.god = false; (_screens if args.has("screens") else _go).call_deferred()

func _go() -> void:
	var mode := str(args.get("mode", "easy")); if mode != Store.mode(): Store.set_mode(mode)
	if args.has("gun"): Store.save.owned.push_back(str(args.gun)); Store.save.loadout[2] = str(args.gun)
	Store.save.cleared.push_back(25); seed(int(args.get("seed", "1"))); R.seed = int(args.get("seed", "1")); Store.save.asl = {"at": int(args.get("from", "0")), "time": 0, "coins": 0}; var t0 := Time.get_ticks_msec(); if args.has("gfx"): Store.settings.gfx = str(args.gfx); main.apply_settings()
	main.command("start 26 intro" if args.has("film") else "start 26"); print("begun in %d ms, state %s" % [Time.get_ticks_msec() - t0, main.state])
	if args.has("nogun"): TrooperArt.bare = true
	while args.has("film") and main.state == "cutscene": main._process(1.0 / 30.0); await get_tree().process_frame
	if main.state != "playing": main.cut.finish() if main.state == "cutscene" else main._go_play()
	if args.has("gun"): main.guns.switch_to(str(args.gun))
	elif main.guns.slots.has("rifle"): main.guns.switch_to("rifle")
	await play()
	for i in (30 * 24 if args.has("film") and main.world.field != null and main.world.field.fight.out_t >= 0.0 else 0): main._process(1.0 / 30.0); await get_tree().process_frame
	get_tree().quit()

## from where the game it is in stands: what came of it, and of each goal what it took ([seconds, hurt, kills])
func play() -> Dictionary:
	var mode := Store.mode(); var each := []; var fell := ""
	var f: Assault = main.world.field.fight; var sk := f.sk; var pl: Player = main.player; var g: Game = main.game; var guns: Guns = main.guns; var skill := float(args.get("skill", "0.7")); sk.rng.seed = 24000 + int(args.get("seed", "1"))
	if args.has("trace"): sk.on_wake = func(s: Skirmish.Squad) -> void: print("  WOKE %s at %.1f s, you at %.0f,%.0f by %s" % [s.name, g.stats.time, pl.pos.x, pl.pos.z, ", ".join(get_stack().slice(1, 5).map(func(q: Dictionary) -> String: return str(q.function)))])
	const DT := 1.0 / 30.0; var last := f.at; var t1 := Time.get_ticks_msec(); var n := 0; var worst := 0.0; var work := 0.0; var foe: Skirmish.Man = null; var react := 0.0; var notice := 0.0; var off := Vector2.ZERO; var hp0 := pl.hp; var shot_at := 0.0; var up_t := 0.0; var down_t := 0.0; var hide := -1; var spent := {}; var hurts := 0.0; var from_goal := [g.stats.time, pl.hp, 0]; var idle := 0.0; var burst := 0.0; var seen_n := 0; var coins := 0; var wait_t := 0.0; var strafe := 0.0; var most_seen := 0; var cover_t := 0.0; var stage_hurt := 0.0
	main.look_mode = "drag"; guns.look_mode = "drag"; var up := false; var film := args.has("movie"); var since := float(args.get("since", "0"))
	while Time.get_ticks_msec() - t1 < int(args.get("ms", "3600000" if film else "100000")) and g.stats.time < float(args.get("secs", "1500")):
		if f.at != last or (f.out_t >= 0.0 and each.size() < 5 and not up):
			up = f.out_t >= 0.0
			print("%6.1f s goal %d done: took %.0f s, hurt by %.0f, killed %d, hp %.0f, rounds left %s" % [g.stats.time, last + 1, g.stats.time - from_goal[0], stage_hurt, g.kills - from_goal[2], pl.hp, str(guns.st())]); each.push_back([roundi(g.stats.time - from_goal[0]), roundi(stage_hurt), int(g.kills - from_goal[2])]); from_goal = [g.stats.time, pl.hp, g.kills]; last = f.at; stage_hurt = 0.0; way = PackedVector2Array()
			if f.at > int(args.get("to", "9")): break
		if f.out_t >= 0.0 and g.loot.pending() == null: break      # (the flag up before the commander's chest was opened: to that first, as the game says)
		if g.ended or g.cont_on or main.state in ["cont", "down", "gameover"]:
			if coins < int(args.get("coins", "0")): coins += 1; main.cont_use(); print("%6.1f s a coin" % g.stats.time); await get_tree().process_frame; continue
			print("%6.1f s FELL at goal %d (%s), killed %d" % [g.stats.time, f.at + 1, str(g.result), g.kills]); fell = str(g.result); break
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
			most_seen = maxi(most_seen, seen); seen_n = seen
			if best != foe and best != null: foe = best; notice = lerpf(0.8, 0.18, skill) * R.randf_range(0.8, 1.3); off = Vector2(R.randf_range(-1, 1), R.randf_range(-1, 1)) * lerpf(0.10, 0.03, skill)
			elif best == null: foe = null
		var fire := false; var see: bool = foe != null and (Phys.line_of_sight(eye, foe.chest()) or Phys.line_of_sight(eye, foe.eye()))
		if foe != null:
			var c := foe.chest() if Phys.line_of_sight(eye, foe.chest()) else foe.eye(); var d := c - eye; var far := d.length(); off *= exp(-DT * lerpf(1.2, 3.4, skill)); var wob := Vector2(sin(n * 0.11), cos(n * 0.083)) * lerpf(0.013, 0.002, skill)
			var wy := atan2(-d.x, -d.z) + off.x + wob.x; var wp := asin(clampf(d.y / far, -1, 1)) + off.y + wob.y; var sp := lerpf(2.2, 6.0, skill) * DT; var hand := lerpf(0.14, 0.34, skill)
			pl.yaw += clampf(wrapf(wy - pl.yaw, -PI, PI) * hand, -sp, sp); pl.pitch += clampf((wp - pl.pitch) * hand, -sp, sp)
			var e := absf(wrapf(atan2(-d.x, -d.z) - pl.yaw, -PI, PI)) + absf(asin(clampf(d.y / far, -1, 1)) - pl.pitch); fire = notice <= 0.0 and see and e < maxf(0.35 / far, 0.012) * lerpf(1.8, 1.1, skill)
		# where it walks
		main.joy = Vector2.ZERO; main.pad_sprint = false; way_t -= DT; strafe -= DT; var lost: float = hp0 - pl.hp; if lost > 0.0: shot_at = g.stats.time; hurts += lost; stage_hurt += lost
		hp0 = pl.hp; var pressed: bool = float(g.stats.time) - shot_at < 1.6 and shot_at > 0.0; var weak: bool = pl.hp < pl.max_hp * lerpf(0.30, 0.45, skill) and f.mates.with_you() and f.mates.aid_cd < 12.0      # (worth waiting only for the medic: health does not come back by itself)
		var bare: bool = float(guns.st().mag) + float(guns.st().reserve) <= 0.0      # (not a round left: off to where there are some, whoever is looking)
		if f.use != "" and not f.work and (not see or bare): f.press()
		if f.work: pass
		elif (foe != null or pressed or (weak and wait_t < 14.0)) and not bare:
			wait_t = wait_t + DT if weak and foe == null else (0.0 if not weak else wait_t)
			var near := 1e9 if goal.x == INF else Vector2(goal.x - pl.pos.x, goal.z - pl.pos.z).length()
			if (pressed or weak or (seen_n >= 3 and skill >= 0.6)) and cover_t <= 0.0 and R.randf() < skill + 0.2:      # (behind something, the nearest that hides it from him; a good one before it is hit)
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
			if hide < 0 and see and foe.off() > 40.0 and not pressed:      # (nearer by his way, a second and a half of it, then two and a half of standing and shooting)
				adv -= DT
				if adv < -1.6: adv = 2.4
				elif adv < 0.0:
					if wi >= way.size(): way = sk.ways.find(pl.pos, foe.e.pos); wi = 0
					_walk(pl, false, false)
		else:
			cover_t = 0.0; wait_t = 0.0; hide = -1; if pl.duck: main.duck()
			var to := f.spot(); var dry: bool = float(guns.st().reserve) < minf(45.0, float(Custom.weapon(guns.cur).reserve) * 0.25) and is_finite(float(guns.st().reserve))
			if dry or pl.hp < pl.max_hp * 0.75:      # (rounds or health to be had near by: there first)
				var b := INF
				for L: Dictionary in g.loot.list: var lp: Vector3 = L.g.position; var ld := lp.distance_to(pl.pos); if (L.kind == "hp" and pl.hp < pl.max_hp * 0.9 or L.kind == "ammo" and dry) and ld < minf(b, 30.0): b = ld; to = lp
				if dry: for i in Assault.AMMO.size(): var ad: float = Assault.AMMO[i].distance_to(pl.pos); if f.full[i] and ad < minf(b, 90.0): b = ad; to = Assault.AMMO[i]
			if f.at == 2 and f.lull > 0 and not dry:      # (somebody in the radar's ring whom one does not see: to look for him, as the line at the top says)
				var b := INF
				for m: Skirmish.Man in sk.men.values(): var ld := m.e.pos.distance_to(pl.pos); if m.st != "hang" and Vector2(m.e.pos.x - 146.0, m.e.pos.z - 26.0).length() < Assault.RING and ld < b: b = ld; to = m.e.pos
			var box = g.loot.pending(); if box != null: to = Vector3(box.x, 0.0, box.z)      # (the commander's chest, before the flag)
			if way_t <= 0.0 or wi >= way.size() or goal.distance_to(to) > 3.0: goal = to; way_t = 3.0; way = sk.ways.find(pl.pos, to); wi = 0
			_walk(pl, bare, true)
		if guns.st().mag < 9 and (foe == null or not see) and guns.reload_t <= 0.0: guns.want_reload()
		idle = 0.0 if foe != null or pressed else idle + DT
		# (in bursts of half a second, as anybody holds a rifle that climbs)
		burst += DT if fire or burst < 0.0 else -minf(burst, DT); if burst > lerpf(0.7, 0.45, skill): burst = -lerpf(0.35, 0.18, skill)
		# (nor on the run: that only spreads them)
		if main.joy != Vector2.ZERO and foe != null and foe.off() > 9.0: fire = false
		var held_ := guns.trigger; guns.trigger = fire and burst > 0.0 and (guns.cur != "pistol" or n % 6 < 3); if guns.trigger and not held_: guns.trigger_edge = true
		guns.ads_held = foe != null and see and foe.off() > 9.0
		for m: Skirmish.Man in sk.men.values(): if m.e.alert: spent[m.st] = float(spent.get(m.st, 0.0)) + DT
		if f.mates.with_you():
			var hot := sk.men.values().any(func(q: Skirmish.Man) -> bool: return q.e.alert and q.e.dist < 60.0)
			for q: Skirmish.Man in f.mates.men: var k: String = ["m ", "s "][q.role] + (("hot " + q.st + (" sees" if q.sees else "")) if hot else "calm"); with_us[k] = float(with_us.get(k, 0.0)) + DT
		var q := Time.get_ticks_usec(); main._process(DT) if film and since <= 0.0 else main.tick(DT); var ms := (Time.get_ticks_usec() - q) / 1000.0; worst = maxf(worst, ms); work += ms; n += 1
		if not film or since > 0.0: main.hudd.update(DT)
		if since > 0.0 and g.stats.time >= since: since = 0.0; print("from picture %d" % Engine.get_process_frames())
		if args.has("nogun") and main.view != null: main.view.visible = false
		if args.has("trace") and n % 60 == 0:
			var by := {}; for m: Skirmish.Man in sk.men.values(): if m.e.alert: by[m.st] = int(by.get(m.st, 0)) + 1
			print("  %5.1f s at %.0f,%.0f,%.1f hp %.0f goal %d %s | foe %s %s | awake %s | mates %s | use %s %s clock %.0f held %.0f | gun %s %d/%s" % [g.stats.time, pl.pos.x, pl.pos.z, pl.pos.y, pl.hp, f.at + 1, "DUCK" if pl.duck else "", foe.e.type + " %.0f m " % foe.e.pos.distance_to(pl.pos) + foe.st if foe != null and foe.e != null else "-", "seen" if see else "", str(by), f.mates.state, f.use, "work" if f.work else "", f.clock, f.held, guns.cur, guns.st().mag, str(guns.st().reserve)])
		if args.has("trace") and n % 150 == 0: print("        squads: " + ", ".join(f.squads.keys().filter(func(k: String) -> bool: return f.squads[k].mode != "guard" or f.squads[k].men.is_empty()).map(func(k: String) -> String: return "%s %s %d" % [k, f.squads[k].mode, f.squads[k].men.size()])))
		if n % 300 == 0 or (film and since <= 0.0): await get_tree().process_frame
	print("END %s mode %s skill %.2f seed %s: %.0f s, goal %d, kills %d, hp %.0f, hurt %.0f, earned %d, shots %d hits %d heads %d | %.2f ms a tick, %.1f worst | ways %d, %.2f ms most | men's time %s | most seen at once %d" % [g.result if g.result != "" else ("WON" if f.out_t >= 0.0 else "(still on)"), mode, skill, str(args.get("seed", "1")), g.stats.time, f.at + 1, g.kills, pl.hp, hurts, g.stats.earned, guns.shots, guns.hits, g.stats.heads, work / maxi(1, n), worst, sk.ways.count, sk.ways.most / 1000.0, ", ".join(spent.keys().map(func(k: String) -> String: return "%s %.0f" % [k, spent[k]])), most_seen])
	var wu := with_us.keys(); wu.sort(); print("YOURS " + ", ".join(wu.map(func(k: String) -> String: return "%s %.0f" % [k, with_us[k]])))
	print("ORDERS %s | yours: %s" % [str(sk.did), str(f.mates.men.map(func(q: Skirmish.Man) -> Array: return [q.role, q.shots, q.idle, q.st]))])
	return {"goal": f.at, "won": f.out_t >= 0.0, "fell": fell, "by": each, "time": float(g.stats.time), "kills": int(g.kills), "hurt": hurts, "shots": guns.shots, "hits": guns.hits, "worst": worst}

## along its way: facing where it goes while there is nobody to look at
var adv := 0.0; var held_at := Vector3.ZERO; var held_t := 0.0
func _walk(pl: Player, run: bool, look: bool) -> void:
	held_t += 1.0 / 30.0      # (held up by something for most of a second: that is as near as it gets, or another way is looked for)
	if held_t >= 0.7: held_t = 0.0; var on := pl.pos.distance_to(held_at) > 0.25; held_at = pl.pos; wi = wi if on else way.size()
	while wi < way.size() and Vector2(way[wi].x - pl.pos.x, way[wi].y - pl.pos.z).length() < (0.45 if wi < way.size() - 1 else 0.25): wi += 1
	if wi >= way.size(): return
	var h := way[wi] - Vector2(pl.pos.x, pl.pos.z); var want := atan2(-h.x, -h.y)
	if look: pl.yaw += clampf(wrapf(want - pl.yaw, -PI, PI), -0.2, 0.2); pl.pitch = move_toward(pl.pitch, 0.0, 0.06)
	var a := wrapf(want - pl.yaw, -PI, PI); main.joy = Vector2(-sin(a), -cos(a)); main.pad_sprint = run and absf(a) < 0.4

# ---------------- the screens ----------------
func _on(s: float) -> void:
	for i in int(s * 30.0): main._process(1.0 / 30.0)
	for i in 4: await get_tree().process_frame
var _want: PackedStringArray
func _asks(n: String) -> bool: return _want.has("all") or _want.has(n)
func _snap(n: String, wait := 1.2, menu := false) -> void:
	await _on(wait); if main.view != null and not args.has("guns"): main.view.visible = false
	main.hud.queue_redraw(); main.touch_ui.queue_redraw(); for i in 3: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(str(args.get("out", "/tmp")).path_join(n + ".png")); print("screen %s%s" % [n, ": " + str(main.ui.audit()) if menu else ""])
## at the k-th goal, standing at x, z and looking at tx, tz
func _at(k: int, x: float, z: float, tx: float, tz: float) -> Assault:
	var f: Assault = main.world.field.fight; main.game.enemies.clear(); f.clear(); Assault.from = k; f.begin(main.game); f.opened(); f.mates.join(Vector3(x, 0, z)) if k > 0 else null
	var p: Player = main.player; p.reset(x, z, atan2(-(tx - x), -(tz - z))); p.pos.y = Phys.ground_at(x, main.world.field.land.y(x, z) + 0.5, z, Player.R); p.invuln = 1e9; main.hudd.banner_t = 0.0; main.hudd.banner_a = 0.0; main.hudd.hint_t = 0.0; main.hudd.feed.clear(); return f
func _screens() -> void:
	_want = str(args.screens).split(","); TrooperArt.bare = not args.has("guns"); var g: Game = main.game; var ui: Ui = main.ui; Store.save.cleared.push_back(25); Store.save.money = int(args.get("money", "1234000")); seed(5)
	if args.has("notch"): ui.safe = [32.0, 24.0, 0.0, 0.0]; main.safe_in = ui.safe; main._on_resize()
	if _asks("board"): main.to_menu(); await get_tree().process_frame; main.command("select 26"); await _snap("board", 1.2, true)
	if _asks("brief"):
		main.to_menu(); await get_tree().process_frame; main.command("brief 26"); await _snap("brief", 1.2, true); Store.save.asl = {"at": 2, "time": 250, "coins": 1}; main.command("brief 26"); await _snap("brief2", 1.2, true); Store.save.asl = Assault.blank()
	if args.has("touch"): main.look_mode = "touch"; main.is_touch = true; ui.is_touch = true; main.guns.look_mode = "touch"; main.apply_settings(); main._zoom_touch()
	else: main.look_mode = "drag"; main.guns.look_mode = "drag"
	main.command("start 26"); if main.state != "playing": main.cut.finish() if main.state == "cutscene" else main._go_play()
	main.player.invuln = 1e9; if args.has("touch"): main.look_mode = "touch"; main.guns.look_mode = "touch"; main.touch_ui.visible = true
	else: main.look_mode = "drag"; main.guns.look_mode = "drag"
	if args.has("gfx"): Store.settings.gfx = str(args.gfx); main.apply_settings()
	if _asks("start"): await _snap("start", 1.0)
	if _want.has("men"):      # (each kind of them in turn, four metres off, as he stands)
		_at(0, -20.0, 84.0, -66.0, 124.0); main.hud.visible = false; var seen := {}
		for sq: Skirmish.Squad in main.world.field.fight.squads.values():
			for m: Skirmish.Man in sq.men:
				if seen.has(m.e.type) or m.e.type == "para_snipe": continue
				seen[m.e.type] = true; var p: Player = main.player; var f := Vector3(sin(m.e.yaw), 0, cos(m.e.yaw)); p.pos = m.e.pos + f * 4.0 + f.cross(Vector3.UP) * 1.4; p.yaw = atan2(p.pos.x - m.e.pos.x, p.pos.z - m.e.pos.z); p.pitch = -0.12; await _snap("man_" + m.e.type, 0.5)
	if _asks("walk"): _at(0, -20.0, 84.0, -66.0, 124.0); await _snap("walk", 0.6)
	if _asks("siege"):
		var f := _at(0, -47.0, 97.0, -63.0, 104.0); for s in ["ring_l", "ring_r"]: f.squads[s].wake(main.player.pos, 0.0)
		await _snap("siege", 2.6); main.player.duck = true; await _snap("siege_low", 1.0); main.player.duck = false
	if _asks("store"): var f := _at(1, 57.5, 119.8, 58.0, 122.0); f.clock = 27.0; await _snap("store", 0.8); f.press(); await _snap("store_work", 1.0)
	if _asks("radar"): var f := _at(2, 139.0, 36.0, 146.0, 24.0); f.told["radar"] = true; f.held = 24.0; await _snap("radar", 1.0)
	if _want.has("room"): _at(0, -83.0, 127.0, -78.6, 131.0); await _snap("room", 1.0)      # (the two shut in there)
	if _want.has("box"): var f := _at(2, 146.4, 37.2, 143.4, 32.0); f.mates.start_radar(); await _snap("box", 7.0)      # (the signaller at the switch box)
	if _asks("nest"): _at(3, 104.0, -52.0, 120.0, -87.0); await _snap("nest", 1.2)
	if _want.has("plate"):      # (the nest from behind with nobody left at it: its plate up, going over, down)
		var f := _at(3, 121.2, -88.6, 119.8, -85.6)
		for n: String in ["nest", "shed"]:
			for m: Skirmish.Man in f.squads[n].men.duplicate(): main.game.enemies.damage(m.e, 1e6, m.chest(), Vector3(0, 0, 1), false, true)
		main.player.pitch = -0.16; await _snap("plate_up", 2.0); f.press(); await _on(1.7); await _snap("plate_over", 0.3); await _snap("plate_down", 1.4)
	if _want.has("beacon"): var f := _at(2, 126.0, 44.0, 146.0, 26.0); f.told["radar"] = true; f.held = 52.0; f.drops = 3; f.hums = 1.0; main.player.pitch = 0.34; await _snap("beacon", 1.0); await _snap("beacon2", 0.45)
	if _asks("tower"): var f := _at(4, -100.0, -88.0, -112.0, -66.0); f.squads.guard.wake(main.player.pos, 0.0); await _snap("tower", 4.0)
	if _asks("map"): _at(1, 20.0, 100.0, 60.0, 118.0); await _on(1.5); main.command("map"); await _snap("map", 0.6, true); main.command("mapclose")
	if _asks("pause"): _at(1, 20.0, 100.0, 60.0, 118.0); await _on(0.4); main.pause_game(); await _snap("pause", 0.8, true); main.resume_game()
	if _asks("cont"): _at(1, 20.0, 100.0, 60.0, 118.0); await _on(0.4); main.player.invuln = 0.0; g.over("dead"); await _snap("cont", 1.4, true); main.cont_give_up(true); await _on(0.2)
	if _asks("lost") and not _asks("cont"): _at(1, 20.0, 100.0, 60.0, 118.0); await _on(0.4); g.conts = 99; g.over("dead"); main.cont_give_up(true) if g.cont_on else null
	if _asks("lost"): await _snap("lost", 8.0, true); main.command("start 26"); main._go_play() if main.state != "playing" else null
	if _asks("won"): var f := _at(4, -112.0, -70.0, -112.0, -60.0); f.banked = 210000; g.stats.earned = 310000; g.stats.time = 512.0; g.kills = 71; g.stats.kills = 71; f.out_t = 0.0; await _on(4.0); await _snap("won", 9.0, true)
	if _asks("codex"): main.to_menu(); await get_tree().process_frame; ui.cx_tab = "enemy"; ui.cx_st = Store.STAGE_TAG[26]; ui.open_sub("codex"); await _snap("codex", 1.2, true)
	get_tree().quit()
