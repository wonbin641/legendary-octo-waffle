extends Node
## Stage 8-1 played through by a bot on its feet, never invincible, to see how hard it is (1.117.0). Not a test. Headless, in a minute or so:
## godot --headless --path godot res://tests/palace_bot.tscn -- --mode=easy|hard --skill=0..1 --seed=1 [--coins=5] [--secs=1200] [--rush] [--sweep: the square cleared to the last man] [--trace] [--bare: the stage's potions taken away first]
## It carries what a player a few stages in has (an AR-7, a helmet, a whole vest) and goes the way anybody would: up the square, through the
## great gate, the hall and the stair to him, and after him up the lift. skill: how soon it notices somebody, how fast it turns and how near
## the mark it aims. It shoots whoever it sees, gets behind a planter or a pillar when it is hurt or has to load, goes for the potions
## when it is low (--rush: it does none of that, and walks at them firing from the hip, as somebody in a hurry), and fallen puts a coin in while it has any. Printed: when each part was behind it, and what it cost.
const DT := 1.0 / 30.0
const WAY := [[0, 215], [0, 165], [0, 120], [0, 72], [0, 40], [0, 0], [0, -34], [0, -70], [0, -98], [0, -125]]
const PARTS := [["square", 84.0], ["portico", 48.0], ["hall", -42.0], ["throne", -78.0]]      # (each done as one is north of this)
var args := {}; var main; var R := RandomNumberGenerator.new()

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args(): var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Store.ephemeral = true; Cloud.mute(); main = load("res://main.tscn").instantiate(); add_child(main); main.set_process(false); main.set_physics_process(false)
	Store.save = Store.save0(); Store.fix_save(); Store.settings.dev = false; Store.settings.god = false; _go.call_deferred()

func _go() -> void:
	var mode := str(args.get("mode", "easy")); if mode != Store.mode(): Store.set_mode(mode)
	Store.save.owned.push_back("rifle"); Store.save.loadout[2] = "rifle"; Store.save.items.helmet = 1; Store.save.items.vest = 10; Store.fix_save()
	seed(int(args.get("seed", "1"))); R.seed = int(args.get("seed", "1")); main.command("start 28"); if main.state == "cutscene": main.cut.finish()
	if main.guns.slots.has("rifle"): main.guns.switch_to("rifle")
	if args.has("bare"): main.loot.clear()
	await play(); get_tree().quit()

func _sees(eye: Vector3, e: Enemies.Foe) -> bool: return Phys.line_of_sight(eye, _chest(e)) or Phys.line_of_sight(eye, e.pos + Vector3(0, e.H * 0.88, 0))
func _chest(e: Enemies.Foe) -> Vector3: return e.pos + Vector3(0, e.H * 0.62, 0)
## which way to walk to get there: the walking grid's flow from it, put back to flow to the player as the guards use it
func _toward(pl: Player, to: Vector3) -> Vector2:
	Phys.update_flow(to.x, to.z); var f := Phys.flow_dir(pl.pos.x, pl.pos.z); Phys.update_flow(pl.pos.x, pl.pos.z)
	return f if f != Vector2.ZERO else Vector2(to.x - pl.pos.x, to.z - pl.pos.z).normalized()
## the nearest spot behind something, from him: hidden low down (one shoots over a planter), within r
func _behind(pl: Player, foe: Vector3, r: float) -> Vector3:
	var best := Vector3.INF; var b := r; var m := foe + Vector3(0, 1.35, 0)
	for q: Phys.Box in Phys.query_near(pl.pos.x - r, pl.pos.z - r, pl.pos.x + r, pl.pos.z + r):
		if q.maxy < pl.pos.y + 1.0 or q.miny > pl.pos.y + 0.5 or q.maxx - q.minx > 14.0 or q.maxz - q.minz > 14.0 or maxf(q.maxx - q.minx, q.maxz - q.minz) < 0.9: continue
		var c := Vector2((q.minx + q.maxx) * 0.5, (q.minz + q.maxz) * 0.5); var d := Vector2(c.x - foe.x, c.y - foe.z).normalized(); var h := Vector2(q.maxx - q.minx, q.maxz - q.minz) * 0.5 + Vector2.ONE * 0.55
		var k := minf(h.x / maxf(absf(d.x), 0.001), h.y / maxf(absf(d.y), 0.001)); var p := Vector3(c.x + d.x * k, pl.pos.y, c.y + d.y * k); var far := p.distance_to(pl.pos)
		if far < b and not Phys.box_at(p.x, p.z, 0.36, pl.pos.y + 0.4, pl.pos.y + 1.7) and not Phys.line_of_sight(m, p + Vector3(0, 1.0, 0)): b = far; best = p
	return best

func play() -> Dictionary:
	var pl: Player = main.player; var g: Game = main.game; var guns: Guns = main.guns; var P: Palace = main.world.palace; var skill := float(args.get("skill", "0.6")); var coins := int(args.get("coins", "5"))
	main.look_mode = "drag"; guns.look_mode = "drag"; var n := 0; var foe: Enemies.Foe = null; var react := 0.0; var notice := 0.0; var off := Vector2.ZERO; var hp0 := pl.hp; var shot_at := -9.0; var hurts := 0.0; var burst := 0.0; var at := 0; var part := 0; var falls := []; var parts := []; var was := {"t": 0.0, "hurt": 0.0, "k": 0}; var hide := Vector3.INF; var hide_t := 0.0; var strafe := 0.0; var side := 0.0; var path := Vector2.ZERO; var path_t := 0.0; var fell := false; var t1 := Time.get_ticks_msec(); var stuck := 0.0; var last := pl.pos; var most := 0; var calm := 0.0; var close := 0.0; var dry := -1.0; var wait_ := 0.0; var rush := args.has("rush"); var drunk := []
	var mark := func(name_: String) -> void:
		var s := float(g.stats.time); parts.push_back([name_, roundi(s - float(was.t)), roundi(was.hurt), int(g.kills) - int(was.k)]); was.t = s; was.k = int(g.kills); was.hurt = 0.0
	while float(g.stats.time) < float(args.get("secs", "900")) and Time.get_ticks_msec() - t1 < int(args.get("ms", "85000")):
		if main.state == "cont" or main.state == "down":
			if main.state == "cont":
				if falls.size() >= coins: falls.push_back(roundi(g.stats.time)); fell = true; break
				falls.push_back(roundi(g.stats.time)); main.cont_age = 9.0; main.cont_use(); hp0 = pl.hp
			main._process(DT); n += 1; if n % 30 == 0: await get_tree().process_frame
			continue
		if g.ended or main.state != "playing": break
		var now := float(g.stats.time); var eye := pl.pos + Vector3(0, pl.eye, 0); react -= DT; notice -= DT; var lost := maxf(0.0, hp0 - pl.hp); hurts += lost; was.hurt += lost; hp0 = pl.hp
		if lost > 0.0: shot_at = now
		if foe != null and not foe.alive: foe = null
		if react <= 0.0:
			react = 0.3; var best: Enemies.Foe = null; var b := INF; var seen := 0
			for e: Enemies.Foe in main.enemies.list:
				if not e.alive or absf(e.pos.y - pl.pos.y) > 14.0: continue
				var d := e.pos.distance_to(pl.pos); if d > (72.0 if P.phase == "throne" else 40.0): continue
				var a := absf(wrapf(atan2(-(e.pos.x - eye.x), -(e.pos.z - eye.z)) - pl.yaw, -PI, PI)); if a > 1.1 and e != foe and d > 10.0 and now - shot_at > 1.5: continue
				if not _sees(eye, e): continue
				seen += 1; var s := d * (0.75 if e == foe else 1.0) * (1.4 if e.boss else 1.0); if s < b: b = s; best = e
			most = maxi(most, seen)
			if best != foe and best != null: notice = lerpf(0.7, 0.2, skill) * R.randf_range(0.8, 1.3); off = Vector2(R.randf_range(-1, 1), R.randf_range(-1, 1)) * lerpf(0.10, 0.03, skill)
			foe = best
		var see: bool = foe != null and _sees(eye, foe); var far := foe.pos.distance_to(pl.pos) if foe != null else 0.0; var fire := false; calm = 0.0 if see else calm + DT
		main.joy = Vector2.ZERO; main.pad_sprint = false; path_t -= DT; strafe -= DT; hide_t -= DT; var go := Vector2.ZERO
		if foe != null:
			var c := _chest(foe) if Phys.line_of_sight(eye, _chest(foe)) else foe.pos + Vector3(0, foe.H * 0.88, 0); var d := c - eye; off *= exp(-DT * lerpf(1.2, 3.4, skill)); var wob := Vector2(sin(n * 0.11), cos(n * 0.083)) * lerpf(0.012, 0.002, skill)
			var wy := atan2(-d.x, -d.z) + off.x + wob.x; var wp := asin(clampf(d.y / d.length(), -1, 1)) + off.y + wob.y; var sp := lerpf(2.2, 6.0, skill) * DT; var hand := lerpf(0.14, 0.34, skill)
			pl.yaw += clampf(wrapf(wy - pl.yaw, -PI, PI) * hand, -sp, sp); pl.pitch += clampf((wp - pl.pitch) * hand, -sp, sp)
			var err := absf(wrapf(atan2(-d.x, -d.z) - pl.yaw, -PI, PI)) + absf(asin(clampf(d.y / d.length(), -1, 1)) - pl.pitch); fire = notice <= 0.0 and see and err < maxf(0.35 / d.length(), 0.012) * lerpf(1.8, 1.1, skill)
		# where it walks: behind something when it is hurt; a little from side to side in the open; nearer when he is far; else on its way
		var pressed := now - shot_at < 1.4
		if foe != null and not rush and (pressed or guns.st().mag < 4) and hide_t <= 0.0: hide_t = 6.0; hide = _behind(pl, foe.pos, 13.0)
		if hide_t <= 0.0 and calm > 1.0: hide = Vector3.INF
		if hide.is_finite() and (foe != null or calm < 1.2):
			if Vector2(hide.x - pl.pos.x, hide.z - pl.pos.z).length() > 0.35: go = Vector2(hide.x - pl.pos.x, hide.z - pl.pos.z).normalized()
		elif see:
			if strafe <= 0.0: strafe = R.randf_range(0.5, 1.2); side = [-1.0, 0.0, 1.0][R.randi() % 3]
			go = Vector2(cos(pl.yaw), -sin(pl.yaw)) * side; close -= DT
			if rush: go = (Vector2(cos(pl.yaw), -sin(pl.yaw)) * (side if side != 0.0 else 1.0) + (Vector2(-sin(pl.yaw), -cos(pl.yaw)) if far > 26.0 else Vector2.ZERO)).normalized()
			elif far > 38.0 and not pressed:
				if close < -1.6: close = 2.0
				elif close < 0.0: go = Vector2(-sin(pl.yaw), -cos(pl.yaw))
		else:
			hide = Vector3.INF; var to := pl.pos; var up := pl.pos.y > 300.0
			if P.phase == "deck" and not up: to = Vector3(Palace.LIFT.x, 0, Palace.LIFT.y)
			elif at < WAY.size() and P.phase == "throne":
				to = Vector3(WAY[at][0], 0, WAY[at][1]); if Vector2(to.x - pl.pos.x, to.z - pl.pos.z).length() < 6.0 or pl.pos.z < to.z: at += 1
			elif P.boss != null: to = P.boss.pos
			if args.has("sweep") and P.phase == "throne" and part < 1:      # (nobody left behind in the square)
				var b := INF
				for e: Enemies.Foe in main.enemies.list: if e.alive and e.pos.y < 3.0 and e.pos.distance_to(pl.pos) < b: b = e.pos.distance_to(pl.pos); to = e.pos
			if pl.hp < pl.max_hp * 0.7:
				var b := 32.0
				for L: Dictionary in g.loot.list: var lp: Vector3 = L.g.position; var ld := lp.distance_to(pl.pos); if L.kind == "hp" and ld < b and absf(lp.y - pl.pos.y) < 3.0: b = ld; to = lp
				if "crates" in g.world: for C: Dictionary in g.world.crates: var cp := Vector3(C.x, C.y, C.z); if cp.distance_to(pl.pos) < b and not C.get("gone", false): b = cp.distance_to(pl.pos); to = cp
			if P.phase == "deck" and not up and Vector2(to.x - pl.pos.x, to.z - pl.pos.z).length() < 0.8:
				path = Vector2.ZERO; path_t = 0.2; wait_ += DT
				if wait_ > 1.5: wait_ = -2.5      # (it was ridden down: off it, and on again)
				if wait_ < 0.0: path = Vector2(0, 1)
			elif P.phase == "deck" and not up and wait_ < 0.0: wait_ += DT; path = Vector2(0, 1); path_t = 0.0
			elif path_t <= 0.0: path_t = 0.4; path = _toward(pl, to)
			if up and calm > 2.0: path = Vector2(to.x - pl.pos.x, to.z - pl.pos.z).normalized().rotated(1.25 if fmod(calm, 8.0) < 5.0 else -1.25)      # (a pillar of the deck between the two of them: round it. It stood there for good, and he on the other side)
			go = path
			if path != Vector2.ZERO: pl.yaw += clampf(wrapf(atan2(-path.x, -path.y) - pl.yaw, -PI, PI), -0.16, 0.16)
			pl.pitch = move_toward(pl.pitch, 0.0, 0.05); main.pad_sprint = now - shot_at > 4.0 and foe == null
		if go != Vector2.ZERO:
			var a := wrapf(atan2(-go.x, -go.y) - pl.yaw, -PI, PI); main.joy = Vector2(-sin(a), -cos(a)); if absf(a) > 0.4: main.pad_sprint = false
			stuck = stuck + DT if pl.pos.distance_to(last) < 0.02 else 0.0
			if stuck > 0.5: stuck = 0.0; hide = Vector3.INF; hide_t = 2.0; main.press_key(KEY_SPACE)
		last = pl.pos
		if float(guns.st().mag) + float(guns.st().reserve) <= 0.0 and dry < 0.0 and guns.slots.has("pistol"): dry = now; guns.switch_to("pistol")      # (not a round left in it: the pistol)
		if guns.st().mag < (1 if see else 12) and guns.reload_t <= 0.0: guns.want_reload()
		burst += DT if fire or burst < 0.0 else -minf(burst, DT); if burst > lerpf(0.7, 0.45, skill): burst = -lerpf(0.35, 0.18, skill)
		var held := guns.trigger; guns.trigger = fire and burst > 0.0 and (guns.cur != "pistol" or n % 6 < 3); if guns.trigger and not held: guns.trigger_edge = true
		guns.ads_held = see and far > 9.0 and not rush
		var lay: int = g.loot.list.size(); var low := pl.hp; main.tick(DT); n += 1
		if g.loot.list.size() < lay: drunk.push_back([roundi(now), roundi(pl.pos.z), roundi(low)])
		if P.boss != null or main.state == "playing":
			if part < PARTS.size() and pl.pos.z < float(PARTS[part][1]): mark.call(PARTS[part][0]); part += 1
			elif part == PARTS.size() and P.phase == "deck": mark.call("him"); part += 1
		if args.has("trace") and n % 90 == 0: print("  %5.1f s at %.0f,%.0f,%.0f hp %.0f kills %d | foe %s | cover %s | gun %d/%s | %s at %d joy %s | him %s hp %.0f" % [now, pl.pos.x, pl.pos.z, pl.pos.y, pl.hp, g.kills, "%.0f m %s" % [far, "seen" if see else ""] if foe != null else "-", str(hide.round()) if hide.is_finite() else "-", guns.st().mag, str(guns.st().reserve), P.phase, at, str(main.joy.round()), str(P.boss.pos.round()) if P.boss != null else "-", P.boss.hp if P.boss != null else 0.0])
		if n % 300 == 0: await get_tree().process_frame
	mark.call("deck" if part > PARTS.size() else "(stopped)"); var won: bool = str(g.result) == "clear"
	print("PALACE %s mode %s skill %.2f%s seed %s: %.0f s, killed %d, hurt %.0f, falls at %s, shots %d hits %d, the rifle empty at %.0f s, most seen at once %d, potions [when, how far north, health then] %s | [part, seconds, hurt, killed] %s" % ["WON" if won else ("FELL" if fell else "(still on)"), Store.mode(), skill, " rushing" if rush else "", str(args.get("seed", "1")), g.stats.time, g.kills, hurts, str(falls), guns.shots, guns.hits, dry, most, str(drunk), str(parts)])
	return {"won": won, "falls": falls, "time": float(g.stats.time), "parts": parts}
