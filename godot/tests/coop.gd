extends "res://tests/bench.gd"
## 협동 (1.112.0, the owner's C-36) played: this is ONE of the copies of the game; tests/coop.sh starts two to four of them at once on
## this computer, joined as friends' computers are (Coop, over ENet), each played by the auto-player (tests/fight.gd's bot) with a
## save of its own. Not checks by itself: each copy writes down what it saw four times a second, and tests/coop_apart.py lays them side
## by side (how far apart the same enemy stands, who is dead on one copy and not on another, the money, the coins, the records).
##   -- --me=0 --n=3 --stage=1 --secs=30 --port=24707 --log=a.json        (seat 0 is the host)
##   --late=40 --lose=2   a bad line: ms on the way, of a hundred lost       --immortal   nobody is hurt
##   --do="5:1:die;7:1:coin;12:0:pause;20:2:leave"   at 5 s of the fight seat 1 falls, and so on (see _act)
##   --relay=ws://127.0.0.1:8787   not straight to each other but over the internet's relay (node server/test/coop.test.mjs --serve=8787)
##   --give=5000,2   what the host hands each of them before the start       --look   nobody plays: they stand there
##   --near=6   they go on to within so many metres of what they shoot at (26; a flamethrower needs it)
##   --draw=8,14,20 --shot=/tmp/p   pictures at those seconds (needs a window): /tmp/p-0-8.png
var log_ := {"track": [], "said": [], "acts": []}; var acts: Array = []; var me := 0; var n_ := 2; var t0 := 0; var due_shots: Array = []

func _ready() -> void:
	if "--parse" in OS.get_cmdline_user_args(): load("res://main.tscn"); get_tree().quit(); return   # (only whether every script can be read)
	OS.add_logger(watch); Store.ephemeral = true; Cloud.mute()
	o.merge({"me": "0", "n": "2", "port": str(CoopWire.PORT), "late": "0", "lose": "0", "log": "", "do": "", "give": "", "shot": "", "gun": "rifle"}, true)
	for a: String in OS.get_cmdline_user_args():
		var i := a.find("="); o[a.substr(2, i - 2) if i > 0 else a.substr(2)] = a.substr(i + 1) if i > 0 else "1"
	me = int(o.me); n_ = int(o.n); Engine.max_fps = 60; CoopWire.relay = str(o.get("relay", ""))
	for x: String in str(o.do).split(";", false): var q := x.split(":"); if int(q[1]) == me: acts.push_back([float(q[0]), q[2], q[3] if q.size() > 3 else ""])
	if o.has("draw"): due_shots = Array(str(o.draw).split(",")).map(func(s: String) -> float: return float(s))
	main = load("res://main.tscn").instantiate(); add_child(main); await get_tree().process_frame
	Store.save = Store.save0(); var gs: PackedStringArray = str(o.gun).split(",")
	if me == 0:
		Store.save.owned = Array(gs); Store.save.loadout = [gs[0], "pistol", null, null, null, null, null]; Store.save.money = 100000; Store.save.items.vest = 10; Store.save.items.helmet = 1
		if gs.size() > 1: Store.save.loadout[1] = gs[1]
	else: Store.save.money = 777 + me
	Store.fix_save(); Store.settings.coopName = ["방장", "가나", "다라", "마바"][me]; Store.settings.hero = ["man", "woman", "man", "woman"][me]; Store.settings.dev = false; Store.settings.god = false
	log_.me = me; log_.before = {"money": Store.save.money, "coins": Store.coins(), "cleared": Store.save.cleared.duplicate()}
	main.look_mode = "drag"; main.guns.look_mode = "drag"   # (no window to lock the mouse in)
	main.command("gfx " + str(o.level)); main.set_process(false); Coop.changed.connect(func(w: String) -> void: log_.said.push_back(w))
	if not await _meet(): print("%d: never met: %s '%s'" % [me, Coop.state, Coop.last_why]); _write(); get_tree().quit(1); return
	if not due_shots.is_empty(): RenderingServer.render_loop_enabled = false
	await _together(float(o.secs)); _write(); get_tree().quit()

func _step() -> void:
	main._process(clampf((Time.get_ticks_usec() - _t1) / 1e6, 0.001, 0.1)); _t1 = Time.get_ticks_usec(); await get_tree().process_frame
var _t1 := 0
func _until(ok: Callable, secs := 20.0) -> bool:
	var a := Time.get_ticks_msec(); _t1 = Time.get_ticks_usec()
	while not ok.call():
		if Time.get_ticks_msec() - a > secs * 1000.0: return false
		await _step()
	return true
func _all_in() -> bool: return Coop.count() == n_
func _in_room() -> bool: return Coop.state == "room" and Store.away
func _off() -> bool: return Coop.crew != null and Coop.crew.live and main.state == "playing"
func _ready_all() -> bool: return Coop.all_ready()
func _skipping() -> bool:
	if main.state == "cutscene": main.cut.skip()
	return _off()

func _meet() -> bool:
	if me == 0:
		var bad := Coop.open_room(int(o.port))
		if bad != "": print("host: ", bad); return false
		if CoopWire.relay != "": Coop.code = "%06d" % int(o.port); Coop.finder.shut(); Coop.finder = null
	else:
		for k in 20:   # (the host's copy may be up later than this one)
			if Coop.state == "": Coop.join("127.0.0.1:" + str(o.port) if CoopWire.relay == "" else "%06d" % int(o.port))
			if await _until(_in_room, 1.5 if CoopWire.relay == "" else 4.0): break
			if Coop.state != "call": continue
	Coop.wire.late = float(o.late); Coop.wire.lose = float(o.lose)
	if me == 0:
		if not await _until(_all_in, 25.0): return false
		if str(o.give) != "":
			var g := str(o.give).split(",")
			for s in range(1, n_): Coop.give(s, int(g[0]), int(g[1]))
		if not await _until(_ready_all, 10.0): return false
		log_.lent = {"money": Store.save.money, "coins": Store.coins()}; var no := Coop.start(int(o.stage))
		if no != "": print("host: ", no); return false
	else:
		if not await _until(_in_room, 5.0): return false
		await _until(func() -> bool: return str(o.give) == "" or Store.guest_coins > 0 or Store.save.money > 0, 5.0)
		log_.share = {"money": Store.save.money, "coins": Store.coins()}; Coop.set_ready(true)
	return await _until(_skipping, 40.0)

func _together(secs: float) -> void:
	var g = main.game; var pl = main.player; var en = main.enemies; var c: Crew = Coop.crew; t0 = Time.get_ticks_usec(); _t1 = t0; var ms := PackedFloat32Array(); var was := -1; var i := 0
	var path_t := 0.0; var path := Vector2.ZERO; var side := KEY_A; var side_t := 0.0; var last := Vector3.ZERO; var stuck := 0.0; var up0 := Coop.wire.up; var down0 := Coop.wire.down; var pk0 := Coop.wire.packs
	log_.me = Coop.me   # (the seat: they need not come in in the order of their numbers)
	log_.n = en.list.size(); log_.goal = g.goal; log_.hp = en.list.slice(0, 12).map(func(e) -> float: return e.max_hp); log_.pay = 0
	while Time.get_ticks_usec() - t0 < secs * 1e6 and Coop.crew == c:
		var now := Time.get_ticks_usec(); var dt := clampf((now - _t1) / 1e6, 0.001, 0.1); _t1 = now; i += 1; var t := (now - t0) / 1e6
		while not acts.is_empty() and t >= float(acts[0][0]): var a: Array = acts.pop_front(); log_.acts.push_back([snappedf(t, 0.01), a[1]]); _act(str(a[1]), str(a[2]))
		if Coop.crew != c: break
		if o.has("immortal"): pl.invuln = 9.0; g.infected = false; g.poison_t = 0.0
		if main.state == "playing" and not g.ended and not o.has("look"):
			var eye: Vector3 = main.cam.global_position; var e = _hunted(en, eye) if i % 6 == 0 or cur == null or not cur.alive else cur
			if int(main.guns.st().mag) == 0: _tap(KEY_R)
			if e != null:
				var to: Vector3 = _aim_at(e) - eye
				_turn(pl, wrapf(atan2(-to.x, -to.z) - pl.yaw, -PI, PI), asin(clampf(to.y / maxf(to.length(), 0.001), -1.0, 1.0)) - pl.pitch)
				_fire(true); _key(KEY_W, to.length() > float(o.get("near", "26")) and main.world.rampart == null); side_t -= dt
				if side_t <= 0.0: side_t = 1.4; _key(side, false); side = KEY_D if side == KEY_A else KEY_A; _key(side, true)
			else:
				_fire(false); _key(KEY_A, false); _key(KEY_D, false); path_t -= dt
				if path_t <= 0.0: path_t = 0.5; path = _path_to_nearest(en, pl)
				if path != Vector2.ZERO and main.world.rampart == null: _turn(pl, wrapf(atan2(-path.x, -path.y) - pl.yaw, -PI, PI), -pl.pitch); _key(KEY_W, true)
				else: _key(KEY_W, false)
			stuck = stuck + dt if (pl.pos as Vector3).distance_to(last) < 0.01 and keys.get(KEY_W, false) else 0.0
			if stuck > 0.6: stuck = 0.0; _tap(KEY_SPACE)
			last = Vector3(pl.pos)
		elif main.state == "cutscene": main.cut.skip()
		var a := Time.get_ticks_usec(); main._process(dt); ms.push_back((Time.get_ticks_usec() - a) / 1000.0)
		if not due_shots.is_empty() and t >= float(due_shots[0]): await _shot(int(due_shots.pop_front()))
		var q := int(Time.get_unix_time_from_system() * 4.0)
		if q != was and Coop.crew == c: was = q; _note_down(q, c)
		await get_tree().process_frame
	_let_go(); var w := (Time.get_ticks_usec() - t0) / 1e6
	log_.work = _spread(ms); log_.secs = snappedf(w, 0.1); log_.frames = ms.size(); log_.state = main.state; log_.result = g.result; log_.stats = g.stats.duplicate(); log_.conts = g.conts; log_.kills = g.kills; log_.crew = c.stats
	if Coop.wire != null: log_.up = snappedf((Coop.wire.up - up0) / w / 1024.0, 0.1); log_.down = snappedf((Coop.wire.down - down0) / w / 1024.0, 0.1); log_.packs = snappedf((Coop.wire.packs - pk0) / w, 0.1)
	if Coop.state == "fight" and str(o.get("stay", "")) == "": main.co.home(); await _until(func() -> bool: return false, 0.6)
	log_.back = {"state": Coop.state, "ui": main.ui.cur, "money": Store.save.money, "coins": Store.coins(), "seats": Coop.seats.duplicate(true)}
	await _until(func() -> bool: return false, 0.5 if me > 0 else 1.5)
	if Coop.state != "": Coop.leave()
	log_.after = {"money": Store.save.money, "coins": Store.coins(), "cleared": Store.save.cleared.duplicate(), "rec": Store.save.get("rec", {}), "crew": Store.save.get("crew", {}), "away": Store.away, "lent": Store.save.get("lent", 0)}

## what is shot at: the nearest to be seen, or of the kind it is told to go for alone (the act "hunt"; "hunt:none" holds its fire)
var _hunt := ""
func _hunted(en, eye: Vector3):
	if _hunt == "": return _target(en, eye)
	cur = null; var bd := INF
	for e in en.list:
		if not e.alive or e.type != _hunt: continue
		var d := eye.distance_to(_aim_at(e))
		if d < bd and d < 60.0 and Phys.line_of_sight(eye, _aim_at(e)): bd = d; cur = e
	return cur

func _act(what: String, more: String) -> void:
	var pl = main.player; var g = main.game
	match what:
		"die": pl.invuln = 0.0; pl.hp = 0.0
		"coin": main.cont_age = 9.0; main.cont_use()
		"giveup": main.cont_age = 9.0; main.cont_give_up()
		"pause": main.pause_game()
		"resume": main.resume_game()
		"leave": Coop.leave()
		"quit": main.ui.do_quit.call()
		"crash": OS.kill(OS.get_process_id())
		"next": main.co.next()
		"to": var f: Friend = Coop.crew.pals.values()[0]; pl.pos = f.pos + Vector3(1.0, 0.1, 0.0)
		"gaze":   # (so many metres from a friend, at an angle from his back, and look at him; 0: only look)
			var f: Friend = Coop.crew.pals.values()[0]; var w := str(more).split_floats(","); var d := w[0] if str(more) != "" else 4.0; var r := f.yaw + (w[1] if w.size() > 1 else 2.5); var q := f.pos + Vector3(sin(r), 0.0, cos(r)) * d
			if d > 0.0 and Phys.collide_at(q.x, f.pos.y + 0.1, q.z, Player.R, 1.7) == null: pl.pos = Vector3(q.x, pl.pos.y if absf(pl.pos.y - f.pos.y) > 1.5 else f.pos.y + 0.05, q.z)
			var to: Vector3 = f.eye() - Vector3(0, 0.4, 0) - pl.pos - Vector3(0, pl.eye, 0); pl.yaw = atan2(-to.x, -to.z); pl.pitch = asin(clampf(to.y / maxf(to.length(), 0.001), -1.0, 1.0))
		"rocket":   # (one of yours beside a friend)
			var f: Friend = Coop.crew.pals.values()[0]; var from: Vector3 = f.pos + Vector3(0, 1.4, 3.0); main.proj.rocket(from, Vector3(0, -0.4, -1).normalized(), Weapons.LIST["rocket"], null)
		"boom": var f: Friend = Coop.crew.pals.values()[0]; main.proj.grenade(f.pos + Vector3(0, 1.4, 3.0), Vector3(0, -0.4, -1).normalized(), Weapons.LIST["gl"])   # (one of the launcher's shells beside a friend: it hurts nobody of yours)
		"chest":   # (walk up to the boss's chest)
			for ch: Dictionary in main.loot.chests: if not ch.open: pl.pos = Vector3(ch.x, ch.y + 0.05, ch.z) + Vector3(0.8, 0, 0.8)
		"win":
			for e in main.enemies.list.duplicate(): if e.alive and e.whom == Coop.me or Coop.host: main.enemies.damage(e, 1e6, e.pos, Vector3.FORWARD, false)
		"view3": main.toggle_view()
		"slay":   # (all there are, whoever's: for good; those a stage ends with come last)
			main.enemies.sure = true; var them: Array = main.enemies.list.duplicate(); them.sort_custom(func(a, b) -> bool: return int(a.boss or bool(a.T.get("mid", false))) < int(b.boss or bool(b.T.get("mid", false))))
			for e in them: if e.alive: main.enemies.damage(e, 1e5, e.pos, Vector3.FORWARD, false)
			main.enemies.sure = false
		"ride": _ride(more)   # (put beside the nearest of a kind, and up on it)
		"off": main.enemies.animals.ride_off(false)
		"tower": _up_tower()
		"stampede": main.world.safari.t = Safari.T_STAMPEDE - 1.0
		"towerhp": main.world.safari.hp = float(more)
		"open":   # (a cage by its number, or all of them)
			for i in main.world.lab.cages.size(): if (str(more) == "all" or i == int(more)) and not main.world.lab.cages[i].open: main.world.lab.open(main.world.lab.cages[i])
		"hurt":   # (the boss, so much of him)
			for e in main.enemies.list.duplicate():
				if e.boss and e.alive: main.enemies.damage(e, float(more), main.enemies.colossus.mark() if main.enemies.colossus != null else e.pos + Vector3(0, e.H * 0.6, 0), Vector3.FORWARD, false)
		"giant": main.enemies.colossus._begin(more)   # (one of his blows, by the host's)
		"door":   # (up against the door that is to be gone in at)
			for D: Dictionary in main.world.ship.doors:
				if D.part == main.world.ship.part or (main.world.ship.part == "corr" and D.room == "bridge"): var q: Vector2 = Ship.door_mid(D) - Ship.door_in(D) * 0.9; pl.pos = Vector3(q.x, 0.05, q.y); pl.vel = Vector3.ZERO
		"queen", "mite":   # (one of her ways, or its, by whoever keeps it)
			for e in main.enemies.list:
				if not e.alive or not e.type in ["gdrone", "mite"] or not Coop.crew.keeps(e): continue
				if what == "queen": main.enemies.robots._bees().call("_" + more, e)
				elif more in ["babies", "spikes", "stomp"]: main.enemies.robots._mite()._start(e, more, 3)
				else: main.enemies.robots._mite()._strike_at(e, more)
		"answer": main._answer(more == "spare")
		"hold": main.guns.switch_slot(main.guns.slots.find(more))   # (a gun of those at hand: stage 5's toys are)
		"hunt": _hunt = more; cur = null
		"wake":   # (all of a kind have noticed you)
			for e in main.enemies.list: if e.alive and e.type == more: main.enemies.alarm(e)
		"under":   # (on the floor under the nearest of a kind: the cranes on the garland, the marionettes)
			var w := str(more).split(","); var best: Enemies.Foe = null; var bd := INF; var far := float(w[1]) if w.size() > 1 else 3.0
			for e in main.enemies.list: if e.alive and e.type == w[0] and e.pos.distance_to(pl.pos) < bd: bd = e.pos.distance_to(pl.pos); best = e
			for r: float in [far, far + 2.0, far + 4.0]:
				for k in 16:
					if best == null: return
					var q := best.pos + Vector3(sin(k * TAU / 16.0), 0.0, cos(k * TAU / 16.0)) * r; q.y = Phys.ground_at(q.x, best.pos.y - 1.0, q.z, Player.R)
					if absf(q.x) < Phys.HALF - 1.0 and absf(q.z) < Phys.HALF - 1.0 and Phys.collide_at(q.x, q.y + 0.05, q.z, Player.R, 1.7) == null and Phys.line_of_sight(q + Vector3(0, 1.6, 0), best.pos + Vector3(0, 0.3, 0)): pl.pos = q + Vector3(0, 0.05, 0); pl.vel = Vector3.ZERO; return
		"by":   # (beside the nearest of a kind, on what it stands on; "by:hangul,6": so many metres from it)
			var w := str(more).split(","); var best: Enemies.Foe = null; var bd := INF; var far := float(w[1]) if w.size() > 1 else 3.0
			for e in main.enemies.list: if e.alive and e.type == w[0] and e.pos.distance_to(pl.pos) < bd: bd = e.pos.distance_to(pl.pos); best = e
			if best == null: return
			for k in 16:
				var q := best.pos + Vector3(sin(k * TAU / 16.0), 0.0, cos(k * TAU / 16.0)) * far; q.y = Phys.ground_at(q.x, best.pos.y + 0.6, q.z, Player.R)
				if Phys.collide_at(q.x, q.y + 0.05, q.z, Player.R, 1.7) == null and absf(q.y - best.pos.y) < 2.5: pl.pos = q + Vector3(0, 0.05, 0); pl.vel = Vector3.ZERO; break
		"wave": (main.world.rampart.horde as Endless).call_now()
		"burst": main.world.rampart.gates.fling(int(more))
		"breach": (Coop.crew.own as CrewHeap).breach()
		"post":   # (to one of 2-N's fixed guns, and hold of it; the same again lets go)
			var gp: GunPosts = main.world.rampart.posts
			if gp.on == null: var q = gp.list[int(more)]; pl.pos = q.spot(q.yaw0); pl.vel = Vector3.ZERO; pl.grounded = true
			gp.press()

func _note_down(q: int, c: Crew) -> void:
	var f := {}
	for e in main.enemies.list:
		if e.awake or e.hp < e.max_hp: f[e.nid] = [snappedf(e.pos.x, 0.01), snappedf(e.pos.z, 0.01), snappedf(e.hp, 0.1), e.whom, e.state if e.mob == null else "mob%d" % e.mob.st, e.alert, snappedf(e.dist, 0.1), snappedf(e.pos.y, 0.01), e.type, str(e.k.get("verb", ""))]
	var p := {}
	for s: int in c.pals: var x: Friend = c.pals[s]; p[s] = [snappedf(x.pos.x, 0.01), snappedf(x.pos.z, 0.01), snappedf(x.hp, 0.01), x.flags]
	log_.track.push_back({"q": q, "me": [snappedf(main.player.pos.x, 0.01), snappedf(main.player.pos.z, 0.01), snappedf(main.player.hp / main.player.max_hp, 0.01)], "st": main.state, "foes": f, "pals": p, "kills": main.game.kills, "goal": main.game.goal, "own": _own(), "left": main.enemies.list.filter(func(e) -> bool: return e.alive).size(), "money": Store.save.money, "time": snappedf(main.game.stats.time, 0.01)})
## what the stage has of its own, as this copy has it
func _own() -> Array:
	var r: Rampart = main.world.rampart
	if r != null:
		var h: Horde = r.horde; var a := [h.wave, h.limit, h.inside(), h.given]
		if r.more: var l: Endless = h as Endless; a.append_array([l.n, l.resting, l.left(), r.gates.list.map(func(g) -> Array: return [g.open, int(g.hp)]), r.posts.list.map(func(p) -> int: return p.by), r.posts.on.i if r.posts.on != null else -1, r.posts.list.map(func(p) -> int: return int(p.st.mag)), main.game.antidotes])
		return a
	var C: Colossus = main.enemies.colossus
	if C != null and C.e != null:
		var st := {}
		for d in C.herd: st[d.st] = int(st.get(d.st, 0)) + 1
		return [C.mode, C.phase, C.rig.act, C.last_act, C.left, int(C.e.hp / 100.0), C.e.whom, C.eaten, C.falls, main.world.ruins.broken, st]
	var S: Ship = main.world.ship
	if S != null:
		var a: Array = [S.doors.map(func(D: Dictionary) -> String: return D.mode), S.zero_g, main.game.goal, main.enemies.list.filter(func(x) -> bool: return x.alive).size(), main.enemies.pal != null]; var ms := {}
		for e in main.enemies.list:
			if e.alive and e.type in ["gdrone", "mite"]: a.append_array([str(e.k.get("form", "")), str(e.k.get("mode", "")), int(e.hp), e.whom])
			elif e.alive and e.type == "patrol" and e.alert: ms[str(e.k.mode)] = int(ms.get(str(e.k.mode), 0)) + 1
			elif e.alive and e.type == "mine" and e.bs != "hidden": ms[e.bs] = int(ms.get(e.bs, 0)) + 1
		var M: Mite = main.enemies.robots.mite; a.append_array([ms, M.spikes.size() if M != null else 0, M.shot_down if M != null else 0, M.ending if M != null else ""]); return a
	var T = main.world.toy
	if T != null:
		var a: Array = [snappedf(T.train.t, 0.1) if not (T.train as Dictionary).is_empty() else 0.0, main.enemies.toys.bricks.size(), main.game.goal, main.game.kills]; var st := {}
		for e in main.enemies.list:
			if not e.alive: continue
			var w := ""
			match e.type:
				"mugsaucer": w = str(e.k.st)
				"panegg": w = "pan" if e.k.pan else "bare"
				"fruit": w = "whole" if KkFruit.whole(e) else "half"
				"icepenguin": w = str(e.k.mode)
				"cooker": a.append_array([str(e.k.mode), str(e.k.verb), snappedf(e.k.p, 0.1), int(e.hp), e.whom])
				"matryoshka": a.append_array([str(e.k.st), int(e.k.s), str(e.k.get("mv", "")), int(e.hp), e.whom])
				"ballerina": w = ("shut" if KsBallerina._shut(e) else "") + ("down" if float(e.k.wound_until) > 0.0 else "")
				"origami": w = str(e.k.cst)
				"marionette": w = str(e.k.mst)
			if w != "": st[e.type + " " + w] = int(st.get(e.type + " " + w, 0)) + 1
		if T is ToyKitchen: a.append_array([KkHangul.word.get("w", ""), KkHangul.word.get("phase", ""), KitchenHaze.clouds.size()])
		if T is ToyLiving: a.append_array([LivingFoes.flocks.map(func(f: Dictionary) -> String: return str(f.st)), LivingFoes.squads.map(func(q: Dictionary) -> String: return str(q.st))])
		a.push_back(st); return a
	var L: Lab = main.world.lab; var W: Safari = main.world.safari; var an: Animals = main.enemies.animals
	if L != null or W != null:
		var ang := 0; var rid: Array = []; var bs: Array = []; var tam := 0
		for e in main.enemies.list:
			if e.angry: ang += 1
			if e.ridden: rid.push_back(e.nid)
			if e.tamed: tam += 1
			if e.boss and e.alive: bs = [e.k.get("mode", ""), int(e.hp)]
		return [L.cages.filter(func(c: Dictionary) -> bool: return c.open).size() if L != null else -1, "stampede" if W != null and W.stampede else "", int(W.hp) if W != null else 0, main.game.kills, main.game.calm, main.game.goal, ang, rid, tam, bs, an.m.nid if an.m != null else 0]
	return []
func _ride(kind) -> void:
	var best: Enemies.Foe = null; var bd := INF; var an: Animals = main.enemies.animals
	for e in main.enemies.list:
		if e.type != str(kind) or not an.ride_ok(e): continue
		var d: float = e.pos.distance_to(main.player.pos)
		if d < bd: bd = d; best = e
	if best != null: main.player.pos = best.pos + Vector3(1.6, 0.0, 0.0); an.ride_on(best)
func _up_tower() -> void: main.player.pos = main.world.safari.outer.position + Vector3(0.7 * Coop.me - 0.7, Safari.TOWER.ph + 0.05, 0.3); main.player.vel = Vector3.ZERO
func _write() -> void:
	log_.errors = watch.lines.duplicate() if "lines" in watch else []
	if str(o.log) != "": var f := FileAccess.open(str(o.log), FileAccess.WRITE); f.store_string(JSON.stringify(log_)); f.close()
func _shot(t: int) -> void:
	RenderingServer.render_loop_enabled = true   # (drawn only for the picture: slow without a graphics card, and the others wait for nobody)
	for k in 3: main._process(0.016); await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s-%d-%d.png" % [o.shot, me, t]); RenderingServer.render_loop_enabled = false
