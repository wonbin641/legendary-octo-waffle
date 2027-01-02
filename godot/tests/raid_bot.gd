extends Node
const GunCover := preload("res://tests/gun_cover.gd")
## 최종장1 (1.110.0) played through by a bot at the Vulcan, to see how hard it is. Not a test. Headless, in a minute or two:
## godot --headless --path godot res://tests/raid_bot.tscn -- --mode=easy|hard --skill=0..1 --seed=1 [--from=<wave>, by night the second it begins at] [--quiet]
## skill: how fast the bot turns and how near the mark it holds the crosshair (1: a sure hand; 0.4: somebody new to it). It
## looks at what is nearest to doing harm, takes a moment to see it, turns onto the mark (Flak.lead) and with it as it moves, fires while it is near it, lets the barrels cool
## and calls the Singung for the big ones. --guns=<n> --men=<n>: so many more Vulcans bought, and men for them; while the belt of its own is
## changed it gets down and goes over to one that stands loaded with nobody at it, or else fires the gun in its hands (--hand=rifle:
## which; the pistol without it) till its own is ready. --stay: it stays in its seat all the while. --early=<rounds>: with fewer than so many left it changes the belt between two waves. --pace=<k> tries the waves k times as far apart. In a window, --shots=<s,s,…> --out=<folder> writes what is on the screen at those times (--nogun: without the gun,
## --touch: a phone's controls; --spots=name:x,y,z,x,y,z,fov;…: and what is to be seen of it from there, looking there, without what the screen says). --screens[=brief] --out=<folder>: the board with the stage picked, its briefing, its pages of the codex, the
## pause and both ends, a picture of each (and what Ui.audit finds). --cover: how much of the screen the gun takes, in numbers.
## --movie [--secs=<s>] [--since=<s>] [--nofilm] with Godot's own --write-movie <dir>/x.png --fixed-fps 30: the opening film and so much of the fight, a picture and
## its sound for every frame (--since: only from then on; the picture it begins with is told). --ending=<s,s,…>: once it is over, what the game goes on to show, pictures of it too. --gfx=high: at that picture quality. --late=<m>: it leaves the big ones alone till they are so near. Printed: every wave's end, for how much of each nobody was in the gun's reach, and how it came out.
## --watch=<from>,<to>:<eye as it begins>,<eye as it ends>,<what it looks at, twice>,<how wide, twice>[,<0..3>];…: a film's camera set elsewhere for those seconds of the night (with the
## last number: what it looks at goes with that one of the four 비호). --thin=<n>: only every n-th picture of it, to look a film's cameras over in a minute
## --stage=30: 최종장2 instead, the night by the sea ((다음 버전)): it turns to where the command post says, puts up flares there, shoots at what can be seen (--deaf: it does not listen; --dark: no flares of its own; --idle: it sits there and does nothing at all)
var args := {}; var main; var R := RandomNumberGenerator.new()
## every Vulcan of the ridge drawn, or none of them (--nogun)
func _guns(on: bool) -> void: for m: Mount in main.world.airbase.posts: m.rig.root.visible = on
var to: Mount = null; var way: Array = []; var walked := 0.0; var on_foot := 0.0; var by_hand := 0; var swaps := 0

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args(): var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Store.ephemeral = true; Cloud.mute(); main = load("res://main.tscn").instantiate(); add_child(main); main.set_process(false); main.set_physics_process(false)
	Store.save = Store.save0(); Store.fix_save(); Store.settings.dev = false; Store.settings.god = false; _go.call_deferred()

func _go() -> void:
	var mode := str(args.get("mode", "easy")); if mode != Store.mode(): Store.set_mode(mode)
	if args.has("gfx"): Store.settings.gfx = str(args.gfx); main.apply_settings()
	if args.has("touch"): main.look_mode = "touch"; main.is_touch = true; main.ui.is_touch = true; main.guns.look_mode = "touch"; main.apply_settings(); main._zoom_touch()
	Store.save.flak = Battery.fix({"guns": range(1, 1 + int(args.get("guns", "0"))), "men": int(args.get("men", "0"))}); if args.has("hand"): Store.save.owned.push_back(str(args.hand)); Store.save.loadout[1] = str(args.hand)
	seed(int(args.get("seed", "1"))); R.seed = int(args.get("seed", "1")); var t0 := Time.get_ticks_msec(); var no := int(args.get("stage", "25")); main.command("start %d%s" % [no, " intro" if args.has("movie") else ""]); print("built in %d ms, state %s" % [Time.get_ticks_msec() - t0, main.state])
	var raid: AirRaid = main.world.airbase.raid; var seat := raid.seat; var pl: Player = main.player; var g: Game = main.game; var guns: Guns = main.guns; var skill := float(args.get("skill", "0.7")); raid.R.seed = 2307 + int(args.get("seed", "1"))
	if args.has("from") and raid is NightRaid: begin(raid, float(args.from))
	elif args.has("from"): raid.wave = int(args.from)
	if args.has("pace"): raid.pace = float(args.pace)
	if args.has("screens"): await _screens(); get_tree().quit(); return
	if args.has("cover"): _cover(); get_tree().quit(); return
	const DT := 1.0 / 30.0; var last := -1; var target = null; var react := 0.0; var notice := 0.0; var off := Vector2.ZERO; var was := Vector2.ZERO; var was_on = null; var rate := Vector2.ZERO; var worst := 0.0; var work := 0.0; var n := 0; var t1 := Time.get_ticks_msec(); var shots0 := 0
	var night: NightRaid = raid as NightRaid; var told_n := 0; var toward = null; var toward_t := 0.0; var flares := 0; var idle := {}; var gap := 0.0; var film := args.has("movie"); var told := 0; var late := float(args.get("late", "1900")); var since := float(args.get("since", "0")); var thin := int(args.get("thin", "1")); if film: _guns(not args.has("nogun"))
	while film and not args.has("nofilm") and main.state == "cutscene": main._process(DT); await get_tree().process_frame
	if main.state != "playing": main.cut.finish() if main.state == "cutscene" else main._go_play()
	var shots: Array = str(args.get("shots", "")).split(",", false); if args.has("touch"): main.touch_ui.visible = true
	while Time.get_ticks_msec() - t1 < int(args.get("ms", "3600000" if film else "100000")) and g.stats.time < float(args.get("secs", "9999")):
		while not shots.is_empty() and g.stats.time >= float(shots[0]):
			var at: String = shots.pop_front(); _guns(not args.has("nogun")); main.hudd.in_t = 9.0; main.hud.queue_redraw(); main.touch_ui.queue_redraw()
			for i in 4: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(str(args.get("out", "/tmp")).path_join("r%s.png" % at)); print("shot at %s s: %d in the air" % [at, raid.list.size()])
			for q in str(args.get("spots", "")).split(";", false):      # (...and what is to be seen of it from elsewhere at that moment, without what the screen says)
				var v := q.get_slice(":", 1).split_floats(","); var c: Camera3D = main.cam; var stood := c.global_transform; var wide := c.fov; main.hud.visible = false; c.look_at_from_position(Vector3(v[0], v[1], v[2]), Vector3(v[3], v[4], v[5])); c.fov = v[6]
				for i in 3: await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png(str(args.get("out", "/tmp")).path_join("r%s_%s.png" % [at, q.get_slice(":", 0)])); c.global_transform = stood; c.fov = wide; main.hud.visible = true
		if args.has("shots") and shots.is_empty(): break
		if raid.wave != last: print("%6.1f s wave %d: guard %.0f hp %.0f kills %d passed %d sent %d shots %d hits %d" % [g.stats.time, raid.wave, raid.guard, pl.hp, g.kills, raid.passed, raid.sent, guns.shots, guns.hits]); last = raid.wave
		if g.ended: break
		# whom: what is nearest to doing harm, held to till it is down
		react -= DT
		if target == null or not target.live or react <= 0.0:
			react = 0.9; var best = null; var b := 1e9
			for f in raid.list:
				if not f.live or not raid.seen(f): continue
				var d: float = f.at.distance_to(pl.pos); if d > ((late if f.heavy else 1500.0) if seat.on else 240.0): continue
				var s: float = d * (0.45 if f.kind == "msl" else (0.6 if f.state == "dive" else (1.6 if f.heavy else (1.4 if f.kind == "man" else 1.0)))) * (0.75 if f == target else 1.0)
				if s < b: b = s; best = f
			if best != target:   # (somebody has to see it first: longer where it is not before them)
				off = Vector2(R.randf_range(-1, 1), R.randf_range(-1, 1)) * lerpf(0.16, 0.05, skill); target = best
				if best != null: notice = lerpf(1.1, 0.2, skill) * (1.0 if Flak.dir(pl.yaw, pl.pitch).angle_to((best.at - seat.you()).normalized()) > 0.7 else 0.4)
		off *= exp(-DT * lerpf(1.6, 4.0, skill)); var fire := false; notice -= DT
		if args.has("idle"): target = null
		elif night != null:      # (listens, looks that way, and lights it up)
			if night.calls.size() > 0 and night.calls[-1].grp != told_n and not args.has("deaf"): told_n = night.calls[-1].grp; toward = night.calls[-1].deg; toward_t = 7.0 + lerpf(0.0, 2.0, skill)
			elif toward == null and target == null: var ears := NightHud.heard(night); if not ears.is_empty() and ears[0][1] > 0.25 and skill > 0.3: toward = ears[0][0]; toward_t = 4.0
			if toward != null:
				toward_t -= DT; var off_ := wrapf(-deg_to_rad(toward) - pl.yaw, -PI, PI)
				if target == null or target.at.distance_to(pl.pos) > 1000.0: pl.yaw += clampf(off_ * 0.12, -lerpf(1.6, 4.2, skill) * DT, lerpf(1.6, 4.2, skill) * DT); pl.pitch = lerpf(pl.pitch, 0.03, 0.05)
				if absf(off_) < 0.12 and night.tubes > 0 and not args.has("dark") and toward_t < 7.0 and night.night.on(night.bearing(toward) * 650.0 + Vector3(0, 40, 0)) < 0.25 and not night.ups.any(func(u: Array) -> bool: return u[3]): if night.call_flare(): flares += 1
				if toward_t <= 0.0: toward = null
		if seat.on and seat.reload_t <= 0.0 and raid.lull() > 0.0 and seat.belt < int(args.get("early", "560")): seat.want_reload(); seat.want_reload()      # (between two waves: the belt changed before it is empty, as anyone would who has seen what the minute costs)
		var walks := _feet(seat, raid, pl, DT)
		if target != null and notice <= 0.0 and not walks:
			var there: Vector3 = seat.lead if seat.lead_on == target else target.at; var d := (there - seat.you()).normalized(); var at := Vector2(atan2(-d.x, -d.z), asin(clampf(d.y, -1, 1)))
			if was_on == target: rate = rate.lerp(Vector2(wrapf(at.x - was.x, -PI, PI), at.y - was.y) / DT, 0.2)
			else: rate = Vector2.ZERO
			was = at; was_on = target; var hand := lerpf(0.12, 0.3, skill); var ahead := rate.limit_length(1.2) * ((1.0 - hand) / hand * DT) * minf(1.0, skill + 0.15); var wy := at.x + off.x + ahead.x; var wp := at.y + off.y + ahead.y; var sp := lerpf(1.6, 4.2, skill) * DT
			pl.yaw += clampf(wrapf(wy - pl.yaw, -PI, PI) * hand, -sp, sp); pl.pitch += clampf((wp - pl.pitch) * hand, -sp, sp)   # (a hand that comes after the mark, and leads it by most of what it is behind)
			if seat.on: fire = seat.lead_on != null and seat.near() < lerpf(0.05, 0.03, skill) and seat.heat < 0.9 and target.at.distance_to(pl.pos) < 1300.0
			else: fire = Flak.dir(pl.yaw, pl.pitch).angle_to(d) < 0.05 and n % 5 != 0      # (a gun that is not automatic: pressed again and again)
			if (target.heavy or raid.pointed() != null) and raid.can_call() and raid.pointed().at.distance_to(pl.pos) < late: raid.call_crew()
		if args.has("trace") and n % 90 == 0: print("  %.0f s %s gun %d %s | %s | to %s way %d | at %.1f %.1f | men %s" % [g.stats.time, "on" if seat.on else "FOOT", seat.gun.n, "" if not guns.reload_t > 0.0 else "(hand reload)", seat.ab.posts.filter(func(m: Mount) -> bool: return m.owned).map(func(m: Mount) -> String: return "%d:%d/%.0f/%.1f" % [m.n, m.belt, m.reload_t, m.heat]), to.n if to != null else 0, way.size(), pl.pos.x, pl.pos.z, seat.men.map(func(q: Gunner) -> String: return "%d %s %s fire %s" % [q.gun.n, q.state, q.mark.kind if q.mark != null else "-", q.fire])])
		guns.trigger = fire; guns.ads_held = args.has("zoom"); var q := Time.get_ticks_usec(); var k0 := g.kills; var m0 := raid.by_men; main._process(DT) if film else main.tick(DT); var ms := (Time.get_ticks_usec() - q) / 1000.0; worst = maxf(worst, ms); work += ms; n += 1
		if not seat.on: by_hand += g.kills - k0 - (raid.by_men - m0)
		if not film: main.hudd.update(DT)      # (what the screen says goes by its own clock)
		# with nothing to shoot at (all of it out of the gun's reach, or nobody there): how long, and the longest without a break, by the wave
		if not idle.has(raid.wave): idle[raid.wave] = [0.0, 0.0, 0.0, 0.0, 0.0]; gap = 0.0
		var Q: Array = idle[raid.wave]; Q[2] += DT; gap = 0.0 if raid.list.any(func(f) -> bool: return f.live and f.at.distance_to(pl.pos) < Flak.V * Flak.LIFE * 0.97) else gap + DT
		if gap > 0.0:
			Q[0] += DT; if gap > Q[1]: Q[1] = gap; Q[4] = Q[2] - gap
		if not raid.list.any(func(f) -> bool: return f.live): Q[3] += DT
		if film and g.kills != told: told = g.kills; print("at %.1f s kill %d: %s, %d men out" % [g.stats.time, told, str(raid.downed), raid.list.filter(func(f) -> bool: return f.kind == "man").size()])
		if film and since > 0.0 and g.stats.time >= since: since = 0.0; print("from picture %d" % Engine.get_process_frames())
		if film and args.has("watch"): _watch(_clock(night) if night != null else g.stats.time)
		if (film and since <= 0.0 and n % thin == 0) or n % 400 == 0: await get_tree().process_frame
	main.hud.visible = true; if args.has("ending") and g.ended: await _ending()
	print("IDLE by the wave (nothing in reach s of s, the longest and when in the wave; nobody at all): " + ", ".join(idle.keys().map(func(k) -> String: return "%d: %.0f of %.0f, %.0f at %.0f; %.0f" % [k, idle[k][0], idle[k][2], idle[k][1], idle[k][4], idle[k][3]])))
	print("END %s mode %s skill %.2f: %.0f s, wave %d, kills %d/%d, passed %d, guard %.0f, hp %.0f, earned %d, shots %d hits %d | downed %s | %.2f ms a tick, %.1f worst | on foot %.0f s, changed guns %d times, brought down by the men %d, by hand %d" % [g.result if g.result != "" else "(still on)", mode, skill, g.stats.time, raid.wave, g.kills, g.goal, raid.passed, raid.guard, pl.hp, g.stats.earned, guns.shots, guns.hits, str(raid.downed), work / maxi(1, n), worst, on_foot, swaps, raid.by_men, by_hand]); if night != null: print("NIGHT flares %d, runway %.0f, struck %s" % [flares, raid.guard, str(raid.said.keys())])
	print("MEN ", " ".join(seat.men.map(func(q: Gunner) -> String: return "%d: %d of %d hit" % [q.gun.n, q.hits, q.shots])))
	get_tree().quit()

## the night's second, which goes on while the four 비호 fight on after its five minutes (the raid's own clock stands then)
func _clock(r: NightRaid) -> float: return r.wt if r.rescue == null else NightRaid.LAST + r.rescue.t
## a film's camera set somewhere else than at the seat, for so many seconds of it (what the screen says is left out meanwhile):
## --watch=<from>,<to>:x,y,z,x,y,z,x,y,z,x,y,z,fov,fov[,i];… (where the eye is as it begins and as it ends, what it looks at at both, how wide)
func _watch(t: float) -> void:
	var raid: AirRaid = main.world.airbase.raid
	var on := false
	for q in str(args.watch).split(";", false):
		var w := q.get_slice(":", 0).split_floats(","); if t < w[0] or t >= w[1]: continue
		var v := q.get_slice(":", 1).split_floats(","); var k := smoothstep(0.0, 1.0, (t - w[0]) / (w[1] - w[0])); var c: Camera3D = main.cam; on = true
		var by: Vector3 = (raid as NightRaid).rescue.trucks[int(v[14])].n.global_position if v.size() > 14 else Vector3.ZERO
		c.look_at_from_position(Vector3(v[0], v[1], v[2]).lerp(Vector3(v[3], v[4], v[5]), k), by + Vector3(v[6], v[7], v[8]).lerp(Vector3(v[9], v[10], v[11]), k)); c.fov = lerpf(v[12], v[13], k)
	main.hud.visible = not on; main.touch_ui.visible = not on and args.has("touch")

## the night begun at this second: what was due before it has been and gone
static func begin(raid: NightRaid, s: float) -> void:
	raid.wt = s; while raid._next < raid.coming.size() and float(raid.coming[raid._next][0]) < s: raid._next += 1
	while raid._light < NightRaid.LIGHTS.size() and float(NightRaid.LIGHTS[raid._light][0]) < s - 20.0: raid._light += 1
	while raid.part + 2 < NightRaid.PARTS.size() and float(NightRaid.PARTS[raid.part + 2].at) <= s: raid.part += 1

## won or lost: the rest of it as the game runs it (a closing look, the result sheet), a picture at each of so many seconds
func _ending() -> void:
	var at := Array(str(args.ending).split_floats(",")); var t := 0.0; const STEP := 1.0 / 30.0
	while not at.is_empty() and t < 60.0:
		main._process(STEP); t += STEP; if args.has("movie") and int(t / STEP + 0.5) % int(args.get("thin", "1")) == 0: await get_tree().process_frame
		if t < float(at[0]): continue
		for i in 0 if args.has("movie") else 3: await get_tree().process_frame
		var s: float = at.pop_front(); print("ending %.1f s: %s, %s" % [s, main.state, main.cut.kind()])
		if DisplayServer.get_name() != "headless" and not args.has("movie"): get_viewport().get_texture().get_image().save_png(str(args.get("out", "/tmp")).path_join("e%04.1f.png" % s))

## off the gun while its belt is changed, and on to one that is loaded: true while it is on its way
func _feet(seat: Flak, raid: AirRaid, pl: Player, dt: float) -> bool:
	main.joy = Vector2.ZERO; if args.has("stay") or args.has("idle"): return false
	var free: Mount = null; var near := 1e9
	for m: Mount in seat.ab.posts:
		if not m.owned or m.man != null and not (raid is NightRaid and seat.reload_t > 12.0) or m.out > 0.0 or m.reload_t > 0.0 or m.belt < (150 if m.man == null else 320) or (seat.on and m == seat.gun): continue
		var d := absf(m.at.x - pl.pos.x); if d < near: near = d; free = m
	if seat.on:
		if seat.reload_t > 1.5 and (free != null or raid.list.any(func(f) -> bool: return f.live and f.at.distance_to(pl.pos) < 240.0)): seat.press(); to = null
		return false
	on_foot += dt; if free == null: to = null; return false
	if free != to: to = free; way = seat.ab.way(pl.pos, to.at + Vector3(0, 0, Flak.BACK))
	while not way.is_empty() and Vector2(way[0].x - pl.pos.x, way[0].z - pl.pos.z).length() < 0.5: way.pop_front()
	if way.is_empty():
		if seat.here() == to: swaps += 1; seat.press()
		return false
	var h: Vector3 = way[0] - pl.pos; var want := atan2(-h.x, -h.z); pl.yaw += clampf(wrapf(want - pl.yaw, -PI, PI), -5.0 * dt, 5.0 * dt); pl.pitch = move_toward(pl.pitch, 0.0, 2.0 * dt); main.joy = Vector2(0, -1.0 if absf(wrapf(want - pl.yaw, -PI, PI)) < 0.5 else 0.0); walked += dt; return true      # (as the touch screen's stick: Main reads it into the player's walk)

## the menus that show the stage, one after the other
func _screens() -> void:
	var ui = main.ui; var out := str(args.get("out", "/tmp")); var no := int(args.get("stage", "25")); var raid: AirRaid = main.world.airbase.raid; _guns(false)
	if args.has("notch"): notch()
	var snap := func(n: String) -> void:
		await _on(1.2)
		get_viewport().get_texture().get_image().save_png(out.path_join(n + ".png")); print("screen %s: %s" % [n, ui.audit()])
	if str(args.screens) == "brief":      # (only the briefing, with so much money and so many guns and men; then one more gun bought, and one refused)
		Store.save.money = int(args.get("money", "1234000")); main.to_menu(); await get_tree().process_frame; main.command("brief %d" % no); await snap.call("brief"); var sc: Node = ui.br_side
		while sc != null and not sc is ScrollContainer: sc = sc.get_parent()
		if sc != null: (sc as ScrollContainer).scroll_vertical = 9999; await snap.call("brief_end"); (sc as ScrollContainer).scroll_vertical = 0
		if no != 25: return
		ui.br_guns._buy("gun"); await snap.call("brief_bought"); Store.save.money = 1000; ui.br_guns._buy("man"); await snap.call("brief_poor"); return
	await _on(0.3); main.pause_game(); await snap.call("pause"); main.resume_game(); await get_tree().process_frame
	raid.guard = 74.0; main.game.kills = 93; main.game.finish(); main.game.stats.time = 372.0
	await _on(8.0)
	await snap.call("won"); main.to_menu(); await get_tree().process_frame; main.command("select %d" % no); await snap.call("board")
	var fp: StagePack = ui.pack_ui; ui.open_sub("getting"); fp.got = 41400000; fp.size = 64700000; fp.state = StagePack.GETTING; fp._paint(); await snap.call("getting"); fp._fail("a test"); await snap.call("failed"); fp.quit(); ui.back(); await get_tree().process_frame
	main.command("brief %d" % no); await snap.call("brief"); ui.back(); await get_tree().process_frame; ui.cx_tab = "enemy"; ui.cx_st = Store.STAGE_TAG[no]; ui.open_sub("codex"); await snap.call("codex"); ui.back()
	main.command("start %d" % no); main._go_play() if main.state != "playing" else null; _guns(false); await get_tree().process_frame
	main.player.hp = 500.0; main.world.airbase.raid._cost(200.0, Vector3(80, 0, 0) if no == 25 else main.world.airbase.assets[0].at, 0.0); main.game.kills = 41; main.game.conts = 0; main.game.give_up() if main.game.cont_on else null
	await _on(14.0)
	await snap.call("lost")
## how much of the screen the gun takes, looking about and through its sight
func _cover() -> void:
	if main.state != "playing": main.cut.finish() if main.state == "cutscene" else main._go_play()
	var seat: Flak = main.world.airbase.raid.seat; main.world.airbase.raid._queue.clear(); main.world.airbase.raid.wave = 99
	for z in [false, true]:
		for look: Array in [[0.0, 0.5], [0.0, 0.04], [0.0, 0.0], [0.0, -0.06], [0.0, -0.13], [2.0, 0.0]]:
			main.player.yaw = look[0]; main.player.pitch = look[1]; main.guns.ads_held = z
			for i in 100: main._process(1.0 / 30.0)
			for s: Vector2 in [Vector2(1280, 720), Vector2(740, 320)]:
				var r: Array = GunCover.of(main.world.airbase.gun, main.cam, s, 2); print("%s%s yaw %.1f pitch %.2f (gun at %.2f, lens %.0f): %.0f%% of the screen, %.0f%% of its middle, nearest %.2f m%s" % [s, " zoomed" if z else "", look[0], look[1], seat.pitch, main.cam.fov, r[0] * 100.0, r[1] * 100.0, r[2], GunCover.rows(r[3]) if s.x > 1000 and look[0] == 0.0 and absf(look[1]) < 0.01 else ""])
func notch() -> void: main.ui.safe = [32.0, 24.0, 0.0, 0.0]; main.safe_in = main.ui.safe; main._on_resize()
## so many seconds gone by without drawing them, then a few frames drawn
func _on(s: float) -> void:
	for i in int(s * 30.0): main._process(1.0 / 30.0)
	for i in 4: await get_tree().process_frame
