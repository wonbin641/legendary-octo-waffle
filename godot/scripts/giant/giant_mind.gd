class_name GiantMind
extends RefCounted
## What the giant of lightning does next, and what comes of it ((다음 버전), GiantBoss). He stands and breathes until you have landed
## and he has roared at you; then he comes after you, to where you are before him at an arm's length, and strikes with whatever
## reaches you there: a fist, both, an arm swept round, a foot; from far off a spear of lightning, lightning called down, or all of
## him across the room at once (전격전). Now and then he goes to the bath and puts the current in it (감전). Between two blows he
## rests, less the harder he has been hit. Everything he does is told on the floor from its first moment (GiantBlows, GiantStorm).

const STEP_T := 0.90; const KNEE_T := 1.05   # how long a step takes him, and one on his knees
const STRIDE := 5.6; const KNEE_STRIDE := 3.2 # how far on each brings him
const TURN := 0.72                           # how far he turns in one
const COOL := {"slam": 0.0, "slam2": 6.0, "sweep": 3.5, "stomp": 1.5, "dash": 9.0, "bath": 24.0, "rain": 11.0, "throw": 5.0, "roar": 14.0, "flop": 6.0}
const HID := 5.0                              # so long whatever is over you takes his lightning for you; stay under it longer, and it comes through
const BATHS := [Vector3(18, 0, -20), Vector3(19, 0, 22)]   # where he stands to reach into the tub
var b: GiantBoss; var stage := 0; var act := {}; var rest := 0.6; var cool := {"bath": 12.0, "rain": 5.0, "dash": 0.0}; var last := ""; var twice := 0; var said := 0
var at_: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var yaw := 0.0; var side := 0; var free := 0.0   # where his feet will be once the steps he has planned are done, how he is turned then, which foot goes next, when the last one is down
var goal := Vector3.INF; var goal_t := 0.0; var goal_you := Vector3.INF; var errand := {}; var away_t := 0.0; var land_t := 0.0; var opens := false; var _was := Vector3.INF; var _vel := Vector3.ZERO
var hid_t := 0.0; var _roof := false; var _look := 0.0   # (how long you have been under something, and whether you are)
var rain := {}; var sweeping := {}; var dashing := {}; var holding := {}; var next_: Callable = Callable()
func _init(boss: GiantBoss) -> void: b = boss

# ---------------- standing, walking ----------------
func stand_at(p: Vector3, y: float) -> void: _stand([[p, y], [p, y]], 0.0)
## he stands as his feet are, his arms before him or hanging, and may walk on from there
func _stand(S: Array, over := 0.35) -> void:
	at_ = [S[0][0], S[1][0]]; yaw = lerp_angle(S[0][1], S[1][1], 0.5); free = 0.0; var f := b.fury(); var low := Vector3(0, -0.7 - 0.5 * f, 0); var H := []
	for s in 2: H.push_back([[0, GiantFilm.TENSE]] if b.has_arm(s) else [[0, GiantBlows.HANG]])
	b.mv.play({"stand": S, "steps": [], "hips": [[0, low]], "lean": [[0, Vector3(0.05 + 0.03 * f, 0, 0)]], "back": [[0, Vector3(0.13 + 0.05 * f, 0, 0)]], "hand_l": H[0], "hand_r": H[1], "rage": [[0, 0.7 + 0.15 * f]], "breath": [[0, 1.7 + 0.35 * f]], "open": [[0, 0.03 + 0.05 * f]]}, 0.0, over)
func _fore(s: int, y: float) -> Vector3: return Vector3(sin(y), 0, cos(y)) * GiantWay.FORE if GiantWay.short[1 - s] and not GiantWay.short[s] else Vector3.ZERO
## one step more: toward where he would have you before him, or only round to face you; false if he has none to take
func _plan() -> bool:
	var u := b.aim(); var P := GiantWay.middle([[at_[0]], [at_[1]]]); var to := _goal(P); var d := to - P; d.y = 0.0; var l := d.length(); var want := atan2(u.x - P.x, u.z - P.z); var dir := Vector3.ZERO; var knee := b.legs() > 0
	if not errand.is_empty(): want = errand.yaw
	if l > 3.0: dir = b.way.toward(P, to); if l > 13.0 or not errand.is_empty() and l > 6.0: want = atan2(dir.x, dir.z)
	var off := wrapf(want - yaw, -PI, PI)
	if dir == Vector3.ZERO and absf(off) < 0.32: return false
	var y := yaw + clampf(off, -TURN, TURN); var s := side; var o := 1 - s; var L := minf(KNEE_STRIDE if knee else STRIDE, l) if dir != Vector3.ZERO else 0.0
	if dir != Vector3.ZERO: L *= clampf(cos(wrapf(atan2(dir.x, dir.z) - y, -PI, PI)), 0.3, 1.0)
	var from := at_[o] - _fore(o, yaw); var p := Vector3.INF
	for k: float in [1.0, 0.45, 0.0]:
		var q := from + dir * L * k + _fore(s, y); p = q if GiantWay.foot_ok(s, q, y) else GiantWay.near(s, q, y, 4.6 if k > 0.0 else 6.1)
		if p != Vector3.INF: break
	if p == Vector3.INF: return false
	var f := b.fury(); var T: float = (KNEE_T if knee else STEP_T) * [1.0, 0.90, 0.80][f] * (1.0 + 0.28 * ((1.0 if b.spent[2] else 0.0) + (1.0 if b.spent[3] else 0.0))); var a := maxf(free + 0.05, b.mv.t + 0.30)
	var ex := {"hard": 0.8 if knee else 1.0 + 0.15 * f}; var m := GiantWay.mid(s, p, y); if Vector2(m.x - u.x, m.z - u.z).length() < 15.0 and stage == 2: ex.mark = b.storm.round_(m, 3.2, a + T - b.mv.t); ex.mark.step = true
	(b.mv.clip.steps as Array).push_back([s, a, a + T, p, y, 1.3 if knee else 5.6, ex]); at_[s] = p; yaw = y; side = o; free = a + T; return true
func _goal(P: Vector3) -> Vector3:
	if not errand.is_empty(): return errand.at
	var u := b.aim()
	if goal == Vector3.INF or goal_t > 1.1 or goal_you.distance_to(u) > 9.0:
		goal_t = 0.0; goal_you = u; var g := b.way.post(P, u, 13.0 if b.legs() > 0 else 15.0); goal = P if g == Vector3.INF else g
		if Vector2(P.x - u.x, P.z - u.z).length() < 19.0 and Vector2(P.x - u.x, P.z - u.z).length() > 9.0: goal = P   # (near enough as he is)
	return goal
## the steps that are done let go of (what stands is where they came down)
func _prune() -> void:
	var St: Array = b.mv.clip.steps
	while not St.is_empty() and b.mv.t > float(St[0][2]) + 0.25: b.mv.clip.stand[St[0][0]] = [St[0][3], St[0][4]]; St.remove_at(0)
## a foot in the air, or none
func _afoot() -> bool:
	for q: Array in b.mv.clip.get("steps", []): if b.mv.t > float(q[1]) and b.mv.t < float(q[2]): return true
	return false

# ---------------- what next ----------------
func _hiding(dt: float, u: Vector3) -> void:
	_look -= dt
	if _look <= 0.0: _look = 0.2; _roof = Phys.ground_at(u.x, 46.0, u.z, 0.2) > u.y + 2.0
	hid_t = minf(hid_t + dt, HID + 1.5) if _roof else maxf(hid_t - dt * 2.0, 0.0)
	if hid_t > HID: cool.rain = minf(float(cool.rain), 2.5); GiantSays.teach(b.tf.game, "hid")
func busy() -> bool: return not act.is_empty() and b.mv.t < float(act.arms)
## he has been shot at before he was done waiting
func woken() -> void: if stage == 0: land_t = 9.0
func think(dt: float) -> void:
	for k: String in cool: cool[k] = float(cool[k]) - dt
	rest -= dt; goal_t += dt; var u := b.aim(); _vel = _vel.lerp((u - _was) / maxf(dt, 0.001), 1.0 - exp(-dt * 7.0)) if _was != Vector3.INF and _was.distance_to(u) < 3.0 else Vector3.ZERO; _was = u
	if stage == 2: _hiding(dt, u)
	b.mv.watch = act.aim if act.has("aim") and b.mv.t < float(act.till) else u + Vector3(0, 1.0, 0)
	if not act.is_empty():
		if b.mv.t < float(act.dur): return
		var was: String = act.nm; act = {}; dashing = {}; holding = {}; sweeping = {}; rest = _pause(was); var S := b.mv.stands(); _stand(S); goal = Vector3.INF
		if was == "roar" and stage == 1: stage = 2; rest = 1.1; opens = true; cool.bath = b.rng.randf_range(9.0, 15.0)   # (a breath, and then his charge: he opens with what he is named for)
		if next_.is_valid(): var c := next_; next_ = Callable(); c.call(); return
	_prune()
	if stage == 0:
		var p := b.body(); if not p.chute and p.grounded: land_t += dt
		if land_t > 0.7:
			stage = 1; begin(b.blows.roar())
			if b.tf.en.first_met.is_valid(): b.tf.en.first_met.call(b.e)   # (who he is, once: Main.first_met_line)
		return
	if b.body().hp <= 0.0: return   # (you are down: he stands over you)
	var P := GiantWay.middle(b.mv.stands()); var d := Vector2(u.x - P.x, u.z - P.z).length(); away_t = away_t + dt if d > 23.0 else 0.0
	if not errand.is_empty():
		_go(P, dt)
		if not act.is_empty(): return   # (his hand is on its way into the bath)
	var landed := not b.mv.falls.is_empty()
	if rest <= 0.0 and errand.is_empty() and (landed or not _afoot()):
		if opens:
			opens = false
			if b.legs() == 0 and d > 17.0 and d < 62.0 and _on_floor(u) and begin(_make("dash", P, d, b.mv.stands())): return
		if b.fury() > said and not b.raised: said = b.fury(); cool.roar = 0.0; if begin(b.blows.roar(1.9)): cool.rain = 0.0; return
		if _choose(P, d): return
		rest = 0.12
	if free - b.mv.t < 0.42 and not opens: _plan()
func _pause(was: String) -> float:
	if was in ["crash", "reel"]: return 0.2
	return b.rng.randf_range([1.1, 0.75, 0.45][b.fury()], [1.9, 1.35, 0.95][b.fury()]) * (0.6 if was in ["rain", "roar"] else 1.0)
func begin(w: Dictionary, over := 0.30, drop := false) -> bool:
	if w.is_empty(): return false
	if float(w.arms) > 0.0: b.lower(0.4)
	_unmark()
	act = w; twice = twice + 1 if last == w.nm else 1; last = w.nm; cool[w.nm] = float(COOL.get(w.nm, 0.0)) * [1.0, 0.85, 0.7][b.fury()]; b.mv.play(w.clip, 0.0, over, drop); b.note("did_" + str(w.nm)); GiantSays.blow(b.tf.game, w.nm); return true
## what he was at is broken off: its warnings go, what was still to come of it does not
func stop() -> void:
	for m: Dictionary in act.get("marks", []): b.storm.forget(m)
	_unmark(); rain = {}; sweeping = {}; dashing = {}; holding = {}; errand = {}; next_ = Callable()
func _unmark() -> void:   # (a step he had only planned)
	for q: Array in b.mv.clip.get("steps", []): if q.size() > 6 and (q[6] as Dictionary).has("mark") and b.mv.t < float(q[2]): b.storm.forget(q[6].mark)
func wounded(i: int) -> void:
	stop()
	if i < 2: begin(b.blows.reel(i), 0.18)
	else: begin({"nm": "totter", "clip": b.blows.totter(i - 2), "dur": 3.0, "arms": 3.0, "ev": [[0.0, "howl"]]}, 0.12)
func spent(i: int) -> void:
	if act.is_empty() or not str(act.nm) in ["reel", "crash", "totter"]: stop(); begin(b.blows.flinch(1.0 if i % 2 == 0 else -1.0), 0.15)
func burst() -> void: stop(); if begin(b.blows.burst(), 0.12): b.bare_t = 1.3 + GiantBoss.OPEN; GiantSays.teach(b.tf.game, "open")
## his shin is gone: onto that knee, the foot he has left put out before him
func fall(s: int, S: Array) -> void:
	stop(); var y := lerp_angle(S[0][1], S[1][1], 0.5); var k := b.rig.pose.foot[s].origin; var P := GiantWay.near(2, Vector3(k.x, 0, k.z) - Basis(Vector3.UP, y) * Vector3(3.5 if s == 0 else -3.5, 0, -1.2), y, 9.0)
	if P == Vector3.INF: P = Vector3(k.x, 0, k.z) - Basis(Vector3.UP, y) * Vector3(3.5 if s == 0 else -3.5, 0, -1.2)
	var F := GiantWay.feet(P, y); var St := [[P, y], [P, y]]; St[1 - s] = [S[1 - s][0], S[1 - s][1]]; begin(b.blows.crash(St, [[1 - s, 0.06, 0.62, F[1 - s], y, 3.0, {"hard": 1.5}]]), 0.70, true); act.at = GiantWay.mid(s, P, y); goal = Vector3.INF

## you are on the floor, or in the air over it (not up on the furniture)
func _on_floor(u: Vector3) -> bool: return Phys.ground_at(u.x, u.y + 0.5, u.z, 0.3) < 1.2
## which blow: of those that reach you and are not worn out, one by how good each is just now
func _choose(P: Vector3, d: float) -> bool:
	var u := b.aim(); var low := _on_floor(u); var up := b.raised or b.mv.guard > 0.3; var n := b.arms(); var feet := b.legs() == 0; var W: Array = []; var S := b.mv.stands(); var see := Phys.line_of_sight(b.mv.head_at, u + Vector3(0, 1.0, 0)); var f := b.fury()
	var add := func(nm: String, w: float) -> void: if w > 0.0 and float(cool.get(nm, 0.0)) <= 0.0: W.push_back([nm, w * (1.0 if last != nm else 0.45 if twice < 2 else 0.005) * (1.0 if b.stats.has("did_" + nm) else 1.8)])   # (what you have not seen of him yet sooner than what you have; the same a third time running only if there is nothing else he can do)
	var near := d
	if _roof: var o := _open(u, P); near = Vector2(o[0].x - P.x, o[0].z - P.z).length() if float(o[1]) > 0.0 else d   # (you are under something: it is the open floor before it he strikes, and the shock goes in to you)
	if feet and low: add.call("stomp", 3.2 if near < 9.0 else 1.6 if near < 14.0 else 0.0)
	var free_ := not (up and (b.up_t < 2.0 or b.sore < 1.0))
	if n > 0 and free_:   # (his arms are not taken down from before him the moment they are up, nor while you still shoot at what is behind them)
		add.call("slam", 3.0 if near > 6.0 and near < 21.0 else 0.0); add.call("sweep", 2.2 if d > 8.0 and d < 20.0 else 0.0); add.call("slam2", (1.3 + 0.5 * f) if n == 2 and near > 7.0 and near < 19.5 else 0.0); add.call("throw", (1.0 if d < 22.0 else 3.4) if see and d > 13.0 else 0.0)
	if n > 0 and feet and free_: add.call("bath", 2.0 + _due("bath"))
	if feet and low and free_: add.call("dash", 3.6 + _due("dash") if d > (17.0 if b.stats.has("did_dash") else 11.0) and d < 62.0 else 0.0)   # (his own: he is named for it)
	add.call("rain", (0.9 + 0.4 * f + (1.0 if d > 21.0 or n == 0 else 0.0) + minf(away_t * 0.25, 3.0) + (4.0 if hid_t > HID else 0.0)))
	if n == 0: add.call("flop", 3.0 if d < 21.0 and not feet else 0.0); add.call("roar", 1.4 if d < 20.0 else 0.0)
	while not W.is_empty():
		var sum := 0.0
		for q: Array in W: sum += float(q[1])
		var r := b.rng.randf() * sum; var i := 0
		while i < W.size() - 1 and r > float(W[i][1]): r -= float(W[i][1]); i += 1
		var nm: String = W[i][0]; W.remove_at(i)
		if nm == "bath":
			if _to_bath(P): return true
			continue
		if begin(_make(nm, P, d, S)): return true
	return false
## how much more he wants to do a thing for having been able to so long, and not done it. His charge and the bath he wants above all else till
## you have seen each once: they are what he is, and both are past him once a leg of his is gone
func _due(nm: String) -> float: return clampf(-float(cool.get(nm, 0.0)) * 0.25, 0.0, 4.0) + (0.0 if b.stats.has("did_" + nm) else 40.0)
## where you will be in so long, if you go on as you go
func ahead(secs: float, most := 3.2) -> Vector3: var v := Vector3(_vel.x, 0, _vel.z) * secs; return b.aim() + (v.normalized() * most if v.length() > most else v)
func _hand(P: Vector3) -> int:
	if b.arms() == 1: return 0 if b.has_arm(0) else 1
	var u := b.aim(); return 0 if wrapf(atan2(u.x - P.x, u.z - P.z) - yaw, -PI, PI) > 0.0 else 1
## where a blow meant for a place can come down: there, or, with something over it (the vanity, the stool), on the open floor nearest to
## it on the way to him; and how much farther the shock of it must run to get in under there (below nought: nowhere)
func _open(T: Vector3, P: Vector3) -> Array:
	if Phys.ground_at(T.x, 46.0, T.z, 1.0) <= T.y + 2.0: return [T, 0.0]
	var u := Vector3(P.x - T.x, 0, P.z - T.z); var l := u.length(); u /= maxf(l, 0.01); var q := 2.0
	while q < minf(l - 5.0, 30.0):
		var w := T + u * q; w.y = Phys.ground_at(w.x, 46.0, w.z, 2.2)
		if absf(w.y - T.y) < 1.0: return [w, q]
		q += 1.0
	return [T, -1.0]
func _make(nm: String, P: Vector3, d: float, S: Array) -> Dictionary:
	var f := b.fury(); var s := _hand(P); var T := ahead([0.0, 0.15, 0.25][f]); T.y = Phys.ground_at(T.x, b.aim().y + 1.0, T.z, 0.3)
	if T.y < b.aim().y - 1.5: T = b.aim(); T.y = Phys.ground_at(T.x, T.y + 0.5, T.z, 0.1)
	if nm in ["slam", "slam2", "stomp", "sweep", "flop"]:
		var o := _open(T, P); var far: float = o[1]
		if far < 0.0 or (far > 0.0 and nm in ["sweep", "flop"]): return {}
		T = o[0]; var w := _blow(nm, P, T, s, f); if not w.is_empty(): w.far = far
		return w
	match nm:
		"rain": return b.blows.rain(-1 if b.arms() == 0 or b.raised else s, [5, 7, 9][f] + (3 if away_t > 8.0 else 0), [2.6, 2.7, 2.8][f])
		"throw": return b.blows.throw_(s, T, [1.15, 1.05, 0.95][f])
		"roar": return b.blows.roar(2.0, true)
		"dash":
			var m := GiantWay.middle(S); var v := Vector3(T.x - m.x, 0, T.z - m.z); var l := v.length(); v /= maxf(l, 0.01); var y := atan2(v.x, v.z)
			for a: float in [0.0, 3.0, -3.0]:   # (through where you are, or close by it, to the first place past you, or short of you, where he can stand)
				for k: float in [6.0, 2.0, -2.0, -6.0, -10.0]:
					var q := m + v * (l + k) + Vector3(v.z, 0, -v.x) * a
					if (l + k) > 14.0 and GiantWay.stand_ok(q, y) and b.way.clear(m, q, 3.4): return b.blows.dash(q, [1.40, 1.30, 1.20][f])
	return {}
func _blow(nm: String, P: Vector3, T: Vector3, s: int, f: int) -> Dictionary:
	match nm:
		"slam": return b.blows.slam(s, T, [1.25, 1.12, 1.0][f])
		"slam2": return b.blows.slam(0, T, [1.70, 1.55, 1.40][f], true)
		"sweep": return b.blows.sweep(s, Vector3(b.aim().x, T.y, b.aim().z), [1.20, 1.10, 1.0][f])
		"flop": return b.blows.flop(T, [1.25, 1.15, 1.05][f])
	var k := 0 if wrapf(atan2(T.x - P.x, T.z - P.z) - yaw, -PI, PI) > 0.0 else 1; var w := b.blows.stomp(k, T, [1.15, 1.05, 0.95][f]); return w if not w.is_empty() else b.blows.stomp(1 - k, T, [1.15, 1.05, 0.95][f])
## off to the bath: along it till he is there, turned to it, and then his hand goes in
func _to_bath(P: Vector3) -> bool:
	var best := Vector3.INF
	for q: Vector3 in BATHS: if b.way.joined(P, q) and (best == Vector3.INF or P.distance_to(q) < P.distance_to(best)): best = q
	if best == Vector3.INF or P.distance_to(best) > 46.0: return false
	cool.bath = 4.0; errand = {"at": best, "yaw": PI / 2.0, "t": 0.0}; return true
func _go(P: Vector3, dt: float) -> void:
	errand.t += dt
	if errand.t > 11.0 or b.arms() == 0 or b.legs() > 0: errand = {}; return
	if P.distance_to(errand.at) < 3.6 and absf(wrapf(yaw - PI / 2.0, -PI, PI)) < 0.35 and not _afoot():
		var s := _hand(P); errand = {}
		if begin(b.blows.bath(s, [3.2, 2.9, 2.6][b.fury()])): cool.bath = COOL.bath
		elif b.arms() == 2 and begin(b.blows.bath(1 - s, [3.2, 2.9, 2.6][b.fury()])): cool.bath = COOL.bath

# ---------------- what comes of it ----------------
## what falls between two moments of the blow; and what of it goes on from frame to frame
func passed(was: float, now: float, dt: float) -> void:
	if not act.is_empty(): for ev: Array in act.ev: if float(ev[0]) > was and float(ev[0]) <= now: _do(ev)
	if not act.is_empty() and act.nm == "dash" and now < float(act.ev[1][0]): _gather(dt, now / float(act.ev[1][0]))
	if not rain.is_empty(): _rain(dt)
	if not dashing.is_empty(): _dashing(dt)
	if not sweeping.is_empty(): _sweeping()
	if not holding.is_empty():
		holding.t += dt; var a := b.mv.fists[holding.s]
		if holding.t > 0.05: holding.t = 0.0; b.fx.bolt(a, a + Vector3(b.rng.randfn(), b.rng.randfn(), b.rng.randfn()) * 3.2, 0.12, 0.26, 0.25, 1); b.fx.spark(a, 2, 6.0, 0.12, 0.3)
		if now > float(holding.till): holding = {}
func _do(ev: Array) -> void:
	var fx := b.fx; var R := b.rng; var p := b.you(); var C := b.rig.pose.P[GiantBones.B_CHEST]
	match str(ev[1]):
		"swing": b.hear("giant_swing", 1.2, b.mv.head_at, R.randf_range(0.9, 1.05)); b.hear("giant_grunt", 1.1, b.mv.head_at, R.randf_range(0.92, 1.06))
		"slam":
			var T: Vector3 = ev[2]; var r: float = ev[3]; _boom(T, 1.35 if ev[4] else 1.0); b.smash(T, r + 0.3, GiantBoss.DMG.slam * (1.25 if ev[4] else 1.0), r * 0.6)
			if absf(p.y - T.y) < 3.5 and Vector2(p.x - T.x, p.z - T.z).length() < r + 0.3: b.hurt(GiantBoss.DMG.slam * (1.25 if ev[4] else 1.0), T, 9.0, 6.0, "slam")
			_ring(ev)
		"stomp":
			var T: Vector3 = ev[2]; _boom(T, 1.2); b.smash(T, 5.1, GiantBoss.DMG.stomp, 3.0)
			if p.y < 2.2 and Vector2(p.x - T.x, p.z - T.z).length() < 5.1: b.hurt(GiantBoss.DMG.stomp, T, 9.0, 7.0, "stomp")
			_ring(ev)
		"sweep": sweeping = {"s": ev[2], "m": ev[3], "c": ev[4], "ha": ev[5], "r0": ev[6], "r1": ev[7], "y": ev[8]}
		"swept": sweeping = {}
		"charge": b.hear("giant_charge", 1.5, C); b.spark_off(4, 14.0)
		"dash":
			dashing = {"a": ev[2], "to": ev[3], "t": 0.0, "z": 0.0, "hit": false, "tower": false, "at": b.e.pos}; var u := ((ev[3] as Vector3) - (ev[2] as Vector3)).normalized(); var x := Vector3(u.z, 0, -u.x)
			for i in 7: var h := 1.0 + i * 5.2; fx.bolt((ev[2] as Vector3) + x * R.randf_range(-6, 6) + Vector3(0, h, 0), (ev[3] as Vector3) + x * R.randf_range(-7, 7) + Vector3(0, h * R.randf_range(0.6, 1.1), 0), R.randf_range(0.42, 0.62), 0.9, 0.07, 3, 1.3)   # (all of the way is lit at once, as lightning is)
			b.hear("giant_dash", 1.6, C); b.flash(1.0, C); b.shake(0.35, C); b.fx.dust(b.e.pos + Vector3(0, 1, 0), 8, 14.0, 7.0, Color(0.95, 0.93, 0.90, 0.34), 1.6, 0.3)
		"dashed":
			dashing = {}; var T: Vector3 = ev[2]; b.hear("giant_land", 1.5, T); b.shake(0.45, T); fx.dust(T + Vector3(0, 0.5, 0), 10, 18.0, 7.0, Color(0.95, 0.93, 0.90, 0.36), 1.8, 0.25); _ring(ev); b.spark_off(5, 12.0)
		"plunge":
			var T: Vector3 = ev[2]; b.hear("giant_plunge", 1.4, T); b.storm.flood(ev[3]); b.shake(0.2, T); fx.jet(T, T + Vector3(-9, 9, 0), 14, 2.6, Color(0.86, 0.94, 0.98, 0.5), 1.4); fx.jet(T, T + Vector3(4, 13, 3), 10, 2.4, Color(0.86, 0.94, 0.98, 0.5), 1.5)
		"current": for i in 5: fx.bolt(b.mv.fists[0] if b.has_arm(0) else b.mv.fists[1], (ev[2] as Vector3) + Vector3(R.randf_range(-8, 14), -0.6, R.randf_range(-12, 12)), 0.5, 0.5, 0.2, 2)
		"rain":
			rain = {"n": int(ev[3]), "gap": float(ev[4]) / float(ev[3]), "t": 0.0, "i": 0}; b.hear("giant_thunder", 1.3, b.mv.head_at); b.flash(0.6, C); var a := b.mv.fists[ev[2]] if int(ev[2]) >= 0 else b.mv.head_at + Vector3(0, 2, 0)
			fx.bolt(a, Vector3(a.x + 2.0, 45.6, a.z + 1.0), 0.45, 0.7, 0.14, 3, 1.3)
		"hold": holding = {"s": ev[2], "till": ev[3], "t": 0.0}; b.hear("giant_charge", 0.9, C, 1.35)
		"burst":
			b.hear("giant_burst", 1.5, C); _boom(Vector3(b.e.pos.x, 0, b.e.pos.z), 1.3, false); b.spark_off(9, 20.0); b.smash(Vector3(b.e.pos.x, 0, b.e.pos.z), 9.2, GiantBoss.DMG.burst, 6.0)
			if p.y < 6.0 and Vector2(p.x - b.e.pos.x, p.z - b.e.pos.z).length() < 9.2: b.hurt(GiantBoss.DMG.burst, b.e.pos, 12.0, 6.0, "burst")
			_ring(ev)
		"roar":
			b.hear("giant_roar", 1.6, b.mv.head_at); b.shake(0.4, C); b.flash(0.5, C); b.spark_off(5, 14.0)
			_ring(ev)
		"howl": b.hear("giant_roar_s", 1.6, b.mv.head_at, R.randf_range(0.94, 1.02)); b.shake(0.25, C)
		"crash":
			var T: Vector3 = act.get("at", b.e.pos); b.hear("giant_land", 1.6, T, 0.85); b.shake(0.5, T); fx.dust(T + Vector3(0, 0.5, 0), 12, 17.0, 8.0, Color(0.95, 0.93, 0.90, 0.4), 2.0, 0.25); b.storm.wave(T, 3.0, 17.0, 12.0, 0.0)   # (only to look at: nothing told you of it, and it is you who brought him down)
		"flop":
			var T: Vector3 = ev[2]; _boom(T, 1.4); b.smash(T, 7.8, GiantBoss.DMG.slam, 5.0)
			if p.y < 4.0 and Vector2(p.x - T.x, p.z - T.z).length() < 7.8: b.hurt(GiantBoss.DMG.slam, T, 10.0, 6.0, "slam")
			_ring(ev)
## the shock that runs out along the floor from what of a blow lands (an entry of its `ev`): [from where, how far out it begins, where it dies away, how
## fast it runs], nothing for what sends none. His wife knows them too, and calls your jump by them (GuideGiant)
func ring_of(ev: Array) -> Array:
	var far := float(act.get("far", 0.0))
	match str(ev[1]):
		"slam": return [ev[2], float(ev[3]) * 0.7, float(ev[3]) + (13.0 if ev[4] else 8.0) + far, 14.0]
		"stomp": return [ev[2], 3.6, 22.0 + far, 13.5]
		"dashed": return [ev[2], 5.0, 19.0, 13.5]
		"burst": return [Vector3(b.e.pos.x, 0, b.e.pos.z), 8.0, 25.0, 15.0]
		"roar": return [Vector3(b.e.pos.x, 0, b.e.pos.z), 5.0, 24.0, 13.0] if ev[2] else []
		"flop": return [ev[2], 6.0, 20.0, 13.5]
	return []
func _ring(ev: Array) -> void:
	var q := ring_of(ev); if not q.is_empty(): b.storm.wave(q[0], q[1], q[2], q[3], GiantBoss.DMG.ring, "ring")
## a blow lands: what is seen, heard and felt of it
func _boom(T: Vector3, k: float, sound := true) -> void:
	var R := b.rng; b.shake(0.42 * k, T); b.flash(0.65 * k, T); b.fx.dust(T + Vector3(0, 0.6, 0), roundi(9 * k), 15.0 * k, 6.4 * k, Color(0.95, 0.93, 0.90, 0.38), 1.7, 0.3); b.fx.spark(T + Vector3(0, 0.6, 0), roundi(34 * k), 24.0, 0.17, 0.7, Vector3(0, 0.5, 0))
	if sound: b.hear("giant_smash", 1.4 * k, T, R.randf_range(0.92, 1.05))
	for i in roundi(5 * k): var a := R.randf() * TAU; b.fx.bolt(T + Vector3(0, 0.7, 0), T + Vector3(sin(a) * R.randf_range(4, 11), R.randf_range(0.2, 4.0), cos(a) * R.randf_range(4, 11)), R.randf_range(0.14, 0.32), 0.34, 0.2, 2)
## lightning that comes after you: one in three where you are just then, the others about you
func _rain(dt: float) -> void:
	rain.t -= dt
	if rain.t > 0.0: return
	rain.t = rain.gap; rain.i += 1; var R := b.rng; var i: int = rain.i; var T := b.aim()
	if i % 3 != 1: var a := R.randf() * TAU; T += Vector3(sin(a), 0, cos(a)) * R.randf_range(4.5, 11.0)
	T.y = Phys.ground_at(T.x, b.aim().y + 1.0 if hid_t > HID else 45.0, T.z, 0.2)   # (whatever is over you takes it, till you have been under it too long)
	b.storm.strike(T, 3.2, 1.1, GiantBoss.DMG.strike)
	if i >= int(rain.n): rain = {}
## before the charge: the current gathers on him, more and more of it, up out of the floor and over his back
func _gather(dt: float, k: float) -> void:
	if b.rng.randf() < dt * lerpf(5.0, 34.0, k * k): b.spark_off(1, lerpf(7.0, 13.0, k))
	if b.rng.randf() < dt * 22.0 * k: var a := b.rng.randf() * TAU; var r := lerpf(16.0, 8.0, k); var g := b.e.pos + Vector3(sin(a) * r, 0.3, cos(a) * r); b.fx.bolt(g, b.rig.pose.P[[GiantBones.B_FTL, GiantBones.B_FTR, GiantBones.B_SHL, GiantBones.B_SHR][b.rng.randi() % 4]], 0.16, 0.30, 0.2, 1)
	b.flash(0.10 + 0.25 * k * k, b.rig.pose.P[GiantBones.B_CHEST])
func _dashing(dt: float) -> void:
	dashing.t += dt; var at := b.e.pos; var fx := b.fx; var R := b.rng; var u := ((dashing.to as Vector3) - (dashing.a as Vector3)).normalized(); var p := b.you()
	dashing.z -= dt
	if dashing.z <= 0.0: dashing.z = 0.05; b.spark_off(2, 20.0)
	fx.dust(at + Vector3(0, 0.6, 0), 2, 9.0, 5.0, Color(0.95, 0.93, 0.90, 0.3), 1.3, 0.3); fx.spark(at + Vector3(0, 1.5, 0), 8, 18.0, 0.18, 0.6, -u)
	if not dashing.hit:
		var A: Vector3 = dashing.a; var z := (p - A).dot(u); var x := (p - A).dot(Vector3(u.z, 0, -u.x))   # (what the way on the floor showed, and no more: GiantBlows.dash)
		if p.y < 7.0 and absf(x) < GiantBlows.WAY.x + 0.3 and z > maxf(((dashing.at as Vector3) - A).dot(u) - 1.0, GiantBlows.WAY.y - 0.3) and z < (at - A).dot(u) + GiantBlows.WAY.z + 0.3: dashing.hit = true; b.hurt(GiantBoss.DMG.dash, A + u * (z - 2.0), 15.0, 9.0, "dash")
	if not dashing.tower and b.tf.en.tower != null and at.distance_to(dashing.to) < (dashing.a as Vector3).distance_to(dashing.to) and b.tf.en.tower.gap(at) < GiantBlows.WAY.x: dashing.tower = true; b.smash(b.tf.en.tower.pos, 2.0, GiantBoss.DMG.dash, 2.0)   # (your giant turret in his way)
	dashing.at = at
## his arm goes round: you are struck as it comes to where you are
func _sweeping() -> void:
	var w := sweeping; var m: Vector3 = w.m; var p := b.you(); var h := b.rig.pose.P[GiantBones.B_HANDL if int(w.s) == 0 else GiantBones.B_HANDR]; var d := Vector2(p.x - m.x, p.z - m.z).length(); var y := atan2(p.x - m.x, p.z - m.z); var a := wrapf(atan2(h.x - m.x, h.z - m.z) - y, -PI, PI); var g := 1.0 if int(w.s) == 1 else -1.0
	_sweeps_tower(w, h)
	if b.rng.randf() < 0.5: b.fx.dust(Vector3(h.x, float(w.y) + 0.5, h.z), 1, 5.0, 4.0, Color(0.95, 0.93, 0.90, 0.26), 1.0, 0.3)
	if w.has("you"): return   # (you it strikes once; what is behind you it goes on to)
	if absf(a) < 0.16 or (w.has("was") and signf(float(w.was)) != signf(a) and absf(a) < 0.8 and absf(float(w.was)) < 0.8):
		if d > float(w.r0) and d < float(w.r1) + 0.3 and absf(wrapf(y - float(w.c), -PI, PI)) < float(w.ha) + 0.05 and p.y - float(w.y) < 3.2 and p.y - float(w.y) > -2.0:
			b.hurt(GiantBoss.DMG.sweep, p - Vector3(cos(y), 0, -sin(y)) * g * 3.0, 13.0, 6.0, "sweep"); w.you = true; return
	w.was = a
func _sweeps_tower(w: Dictionary, h: Vector3) -> void:   # (his arm against your giant turret, once a sweep: along it from the elbow to the hand)
	var t := b.tf.en.tower
	if t == null or w.has("tower"): return
	var el := b.rig.pose.P[GiantBones.B_FAL if int(w.s) == 0 else GiantBones.B_FAR]; var c := Geometry2D.get_closest_point_to_segment(Vector2(t.pos.x, t.pos.z), Vector2(el.x, el.z), Vector2(h.x, h.z)); var y := lerpf(el.y, h.y, Vector2(el.x, el.z).distance_to(c) / maxf(Vector2(el.x, el.z).distance_to(Vector2(h.x, h.z)), 0.01))
	if t.gap(Vector3(c.x, 0, c.y)) < 1.6 and y < t.pos.y + t.top() + 1.4: w.tower = true; b.smash(t.pos, 2.0, GiantBoss.DMG.sweep, 2.0)
