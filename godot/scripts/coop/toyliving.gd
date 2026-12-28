class_name CrewLiving
extends CrewToys
## Stage 5-3's living room in 협동 (1.113.0), over what every toy has (CrewToys):
##   tops            how fast each still spins, once a second; one spun out falls by its keeper's word
##   paper cranes    a flock goes for one of us, all of it. Who of it comes down, when, and along which line: its keeper's word
##   nutcrackers     a squad goes for one of us. Where it is and which way it faces, once a second; its volleys by its keeper
##   marionettes     what each is at, and where it hangs from where it is
##   ballerinas      shut, or run down, as her keeper has her
##   bubble frogs    a hop by its being in the air; a friend held in a giant bubble is seen in it
##   the matryoshka  asleep till as many more are broken as there are more of us. Each leap of hers, each shell parted and each move
##                   of the shell game by the word of the copy that keeps her: the others only do it as it comes

const EVERY := 1.0
var _every := 0.0; var _seat_t := 0.0
var _seats := {}                 # a flock ("f0") or a squad ("s0") -> the one of us it goes for (the host's to say)
var _films := {}                 # a seat -> the bubble drawn round a friend held in one
var _slot := 0; var _frac := 0.0; var _hang := 8.0   # what room found, for twinned

func end() -> void:
	for s: int in _films: if is_instance_valid(_films[s]): (_films[s] as Node).queue_free()
	_films.clear(); _seats.clear(); super()

# ---------------- more of them ----------------
## a squad's stand in a row behind their own; the cranes sit by theirs, or hang on a thread of the same garland; a marionette on the
## same rail. The mantel's line and the drummers are what they are (others make up the number)
func room(e: Enemies.Foe, R: World.Rng) -> Vector3:
	match e.type:
		"nutcracker":
			var sq := KsNutcracker._squad_of(e)
			if sq.is_empty() or bool(sq.high) or str(e.k.role) == "drum": return Vector3.INF
			_slot = int(e.k.slot) + KsNutcracker.SQUAD.size()
			while KsNutcracker._man(sq, _slot) != null: _slot += KsNutcracker.SQUAD.size()
			var p := KsNutcracker._line_at(sq, _slot); p.y = Phys.ground_at(p.x, e.pos.y + 0.5, p.z, 0.4)
			return p if absf(p.y - e.pos.y) < 0.4 and _free(e, p) else Vector3.INF
		"marionette":
			var k := e.k; var L := float(k.rlen)
			for i in 10:
				var s := R.next() * L; var ok := true
				for o: Enemies.Foe in KsMarionette._all: if str(o.k.rail) == str(k.rail) and absf(KsMarionette._rail_d(k, s, float(o.k.rs0))) < KsMarionette.BAR_GAP + 0.5: ok = false; break
				if not ok: continue
				_frac = s / L; _hang = lerpf(float(KsMarionette.HANG[0]), float(KsMarionette.HANG[1]), R.next())
				var pt := KsMarionette._rail_at(bool(k.rr), k.ra, k.rb, L, s); return Vector3(pt.x, pt.y - KsMarionette.HOOK - _hang - KsMarionette.TIP_H, pt.z)
			return Vector3.INF
		"origami":
			if bool(e.k.hang):
				var a := KsOrigami._strand_spots(1)
				return (a[0] as Vector3) - Vector3(0.0, 0.4 * KsOrigami.HANG_S, 0.0) if not a.is_empty() else Vector3.INF
			for i in 30:
				var x := e.pos.x + (R.next() - 0.5) * 24.0; var z := e.pos.z + (R.next() - 0.5) * 24.0; var y := Phys.ground_at(x, e.pos.y + 0.5, z, 0.3)
				if absf(y - e.pos.y) < 0.3 and _free(e, Vector3(x, y, z), 2.2): return Vector3(x, y, z)
			return Vector3.INF
	for i in 24:
		var a := R.next() * TAU; var r := 2.0 * e.R + 0.3 + R.next() * 2.5 + 0.12 * i; var p := Vector3(e.pos.x + sin(a) * r, e.pos.y, e.pos.z + cos(a) * r)
		p.y = Phys.ground_at(p.x, e.pos.y + 0.5, p.z, 0.3)
		if absf(p.y - e.pos.y) < 0.4 and _free(e, p) and Phys.line_of_sight(e.pos + Vector3(0.0, 1.2, 0.0), p + Vector3(0.0, 1.2, 0.0)): return p
	return Vector3.INF
## room for one like e at p: nothing of the room's in it, the floor under the whole of it, no other within reach (gap: or so near)
func _free(e: Enemies.Foe, p: Vector3, gap := 0.0) -> bool:
	var lim := Phys.HALF - e.R - 0.2
	if absf(p.x) > lim or absf(p.z) > lim or Phys.collide_at(p.x, p.y + 0.05, p.z, e.R + 0.05, maxf(e.H - 0.1, 0.6)) != null: return false
	for i in 4:
		var a := i * PI * 0.5
		if absf(Phys.ground_at(p.x + sin(a) * e.R * 0.8, p.y + 0.4, p.z + cos(a) * e.R * 0.8, 0.1) - p.y) > 0.4: return false
	for o: Enemies.Foe in c.en.list:
		if absf(o.pos.y - p.y) < 3.0 and Vector2(o.pos.x - p.x, o.pos.z - p.z).length() < maxf(gap, o.R + e.R + 0.1): return false
	return true
func twinned(e: Enemies.Foe, t: Enemies.Foe) -> void:
	match e.type:
		"nutcracker": t.yaw = e.yaw; t.k.slot = _slot; t.k.home = t.pos; (KsNutcracker._squad_of(e).men as Array).push_back(t)
		"marionette": t.yaw = 0.0; t.g.rotation.y = 0.0; KsMarionette._hung(tf, t, str(e.k.rail), _frac, _hang)
		"origami":
			var f := KsOrigami._flock_of(e); var k := t.k
			k.slot = (f.birds as Array).size(); k.home = t.pos; k.hang = e.k.hang; k.yaw0 = t.yaw; k.sw = e.k.sw; (f.birds as Array).push_back(t); f.n = (f.birds as Array).size()

# ---------------- whom they go for ----------------
func whom(e: Enemies.Foe) -> int:
	if e.type == "origami": return _seats.get("f%d" % int(e.k.fl), -1)
	return _seats.get("s%d" % int(e.k.squad), -1) if e.type == "nutcracker" else -1
func _groups(dt: float) -> void:
	_seat_t -= dt
	if _seat_t > 0.0: return
	_seat_t = 0.5
	for i in LivingFoes.flocks.size():
		var f: Dictionary = LivingFoes.flocks[i]; var g := "f%d" % i; var s := int(_seats.get(g, 0))
		if (f.birds as Array).is_empty() or (stands(s) and (f.birds as Array).any(func(e: Enemies.Foe) -> bool: return str(e.k.cst) in ["aim", "dive"])): continue
		_seats[g] = near(KsOrigami._centre(f), s)
	for i in LivingFoes.squads.size():
		var sq: Dictionary = LivingFoes.squads[i]; var g := "s%d" % i; var s := int(_seats.get(g, 0)); var men := KsNutcracker._men(sq)
		if men.is_empty() or (stands(s) and men.any(func(e: Enemies.Foe) -> bool: return str(e.k.verb) != "")): continue
		_seats[g] = near(sq.c, s)
func busy(e: Enemies.Foe) -> bool:
	if e.type == "marionette": return str(e.k.mst) in ["drop", "fall", "slack", "whirl"]
	return e.type == "matryoshka" and (str(e.k.st) in ["enter", "split", "emerge"] or not (str(e.k.mv) in ["", "hide", "run", "still", "wait"]))

# ---------------- what each is at ----------------
func minds(e: Enemies.Foe) -> void:
	super(e)
	if e.type == "marionette" and c.others(e): var k := e.k; k.off = Vector3(e.pos.x - (k.bw as Vector3).x, 0.0, e.pos.z - (k.bw as Vector3).z); k.fy = e.pos.y   # (from where its keeper has it)
func at(e: Enemies.Foe) -> String:
	var k := e.k
	match e.type:
		"spintop": return "fuel" if str(k.verb) == "fuel" else "-"
		"ballerina": return ("s" if KsBallerina._shut(e) else "-") + ("w" if float(k.wound_until) > 0.0 else "-")
		"bubblefrog": return ("a" if bool(k.air) else "-") + ("b" if bool(k.burst) else "-")
		"origami": return str(k.cst)
		"marionette": return str(k.mst)
		"matryoshka":
			if str(k.st) != "fight": return str(k.st)
			return str(k.mv) + str(k.get("hide_i", 0)) if int(k.s) == 4 else "-" if str(k.mv) == "" else str(k.mv)
	return ""
func fix(e: Enemies.Foe, w: String) -> void:
	var k := e.k
	match e.type:
		"spintop":
			if w == "fuel": LivingFoes.cancel(e); k.verb = "fuel"; k.fuel_t = 0.0
			elif str(k.verb) == "fuel": LivingFoes.done(e, 0.5)
		"ballerina":
			var shut := w.begins_with("s"); var down := w.ends_with("w")
			if shut and not KsBallerina._shut(e): KsBallerina._shut_lid(e)
			elif not shut and KsBallerina._shut(e): KsBallerina._open(e)
			if down and float(k.wound_until) <= 0.0: KsBallerina._wind_down(e)
			elif not down and float(k.wound_until) > 0.0: KsBallerina._wind_up(e)
		"bubblefrog":
			if w.ends_with("b") and not bool(k.burst): KsBubblefrog._burst(e)
			if w.begins_with("a") and not bool(k.air): var v := Vector2(e.to_v.x, e.to_v.z); LivingFoes.cancel(e); KsBubblefrog._hop(e, v.normalized() if v.length() > 0.3 else Vector2(sin(e.yaw), cos(e.yaw)))
		"origami": _crane(e, w)
		"marionette": _puppet(e, w)
		"matryoshka": _her(e, w)
func _crane(e: Enemies.Foe, w: String) -> void:
	var k := e.k; var now := str(k.cst)
	match w:
		"fly":
			if now == "perch": k.go_t = WaltzClock.game_t
			elif now in ["fall", "hop"]: k.wet = 0.0; k.cst = "fly"; k.air = true; e.vy = 0.0; k.fv = Vector3(0.0, 4.5, 0.0)
			elif now in ["aim", "dive", "stuck"]: LivingFoes.cancel(e); k.cst = "fly"; k.fv = e.to_v if e.to_v.length() > 1.0 else Vector3(0.0, 5.0, 0.0)
		"stuck": if now == "fly" and k.has("ddir"): LivingFoes.cancel(e); k.cst = "stuck"; k.unstick = WaltzClock.game_t + KsOrigami.STUCK_BARS * WaltzClock.BAR; k.flap = 1.0   # (it has met you here, and nobody there)
		"fall", "hop": if not (now in ["fall", "hop"]): k.wet = maxf(float(k.get("wet", 0.0)), KsOrigami.DRY_AT + 2.0)
func _puppet(e: Enemies.Foe, w: String) -> void:
	var k := e.k; var now := str(k.mst)
	match w:
		"hunt": if now in ["slack", "whirl", "drop", "fall"]: LivingFoes.cancel(e); LivingFoes.done(e, 0.5); k.mst = "hunt"; k.spin_until = -1.0; k.shake = 0.0
		"fall": if now == "drop": k.mst = "fall"; k.shake = 0.0
		"slack":
			if now == "drop": k.mst = "fall"; k.shake = 0.0
			elif now == "hunt": LivingFoes.cancel(e); LivingFoes.done(e, 1.0); k.mst = "slack"; k.slack_until = WaltzClock.game_t + WaltzClock.BAR
func _her(e: Enemies.Foe, w: String) -> void:
	var k := e.k; var now := str(k.mv)
	if str(k.st) != "fight": return
	if int(k.s) == 4:
		if w.length() == 4 or w.length() == 5: k.hide_i = int(w.right(1)); k.mv = w.left(-1); k.stuck_t = 0.0; k.wob = 0.0
		return
	match w:
		"rise": if now in ["lean", "roll"]: KsMatryoshka._rise(e)
		"dizzy": if now in ["spin", "spinup"]: KsMatryoshka._dizzy(e)
		"stop": if now in ["spin", "spinup", "dizzy"]: KsMatryoshka._stop(e)

# ---------------- a move by a door of its own ----------------
func enter(e: Enemies.Foe, verb: String) -> bool:
	match e.type:
		"jackbox": if verb == "out": KsJackbox._pop(tf, e); return true
		"matryoshka": if up_(e): still(e)
	return false
func follow(e: Enemies.Foe, verb: String) -> void:
	if e.type != "nutcracker" or verb != "aim": return
	var sq := KsNutcracker._squad_of(e)
	if sq.is_empty() or bool(sq.ragged) or float(sq.fire_at) >= WaltzClock.game_t: return
	sq.fire_at = float(e.k.strike); sq.roll_at = float(sq.fire_at) - WaltzClock.BAR; sq.rolled = false   # (their drum rolls for it here too)

# ---------------- the paper cranes ----------------
## one of ours folds its wings to come down; and is on its way, from there to there
func armed(e: Enemies.Foe, left: float) -> void: if c.live and c.keeps(e): say(["arm", e.nid, left])
func dived(e: Enemies.Foe, body: Vector3, you: Vector3) -> void: if c.live and c.keeps(e): say(["dive", e.nid, body, you])
func _arm(e: Enemies.Foe, left: float) -> void:
	if not (str(e.k.cst) in ["fly", "stuck"]): return
	var now := WaltzClock.game_t; c.turn(e); KsOrigami._arm(e, now + left, now); c.back(); KsOrigami._busy = maxf(KsOrigami._busy, now + left + 0.5)
	LivingFx.sfx_near("toy_crane_rustle", e.pos, 0.6, 0.05, 0.92)
func _dive(e: Enemies.Foe, body: Vector3, you: Vector3) -> void:
	var k := e.k; var on := str(k.cst) == "dive"; var run := float(k.drun) if on else 0.0; var had := on and bool(k.dhit)
	if not (str(k.cst) in ["fly", "aim", "dive"]): return
	KsOrigami._launch(e, body, you, 0.0, on); k.drun = minf(run, float(k.dlen)); k.dhit = had   # (already on its way here: the same way, as far along it)

# ---------------- each frame, and the letters ----------------
func step(dt: float) -> void:
	super(dt)
	if c.host: _groups(dt)
	_round_friends(); _every -= dt
	if _every > 0.0: return
	_every = EVERY; var tops := PackedFloat32Array()
	for e in c.en.list: if e.type == "spintop" and e.alert and e.nid > 0 and c.keeps(e): tops.push_back(e.nid); tops.push_back(e.k.spin)
	if not tops.is_empty(): say(["spins", tops])
	for i in LivingFoes.squads.size():
		var sq: Dictionary = LivingFoes.squads[i]; var men := KsNutcracker._men(sq)
		if not men.is_empty() and str(sq.st) != "post" and c.keeps(men[0]): say(["squad", i, sq.c, sq.head, sq.st, float(sq.next) - WaltzClock.game_t])
## a friend held in a giant bubble: it is round him, and the one that caught him is no longer about
func _round_friends() -> void:
	for f: Friend in c.pals.values():
		var on := f.here and f.up() and f.flags & Friend.HELD != 0; var n: MeshInstance3D = _films.get(f.seat)
		if on and (n == null or not is_instance_valid(n)):
			n = MeshInstance3D.new(); n.mesh = KeepsakeArt.mesh("frog_giant", KsBubblefrog._giant_mesh, 0); n.material_override = LivingFx.film_mat(); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			LivingShots._root().add_child(n); n.visible = false; _films[f.seat] = n
		if n == null or not is_instance_valid(n): continue
		if on and not n.visible: _caught(f.pos)
		n.visible = on
		if on: var u := WaltzClock.game_t * 7.0; n.transform = Transform3D(Basis.from_scale(Vector3(1.0 + 0.05 * sin(u), 1.0 - 0.05 * sin(u), 1.0 + 0.05 * sin(u)) * float(KsBubblefrog.SAC.r)), f.pos + Vector3(0.0, 0.95, 0.0))
func _caught(p: Vector3) -> void:
	var best := -1; var bd := 5.0
	for i in KsBubblefrog._giants.size():
		var d := (KsBubblefrog._giants[i].p as Vector3).distance_to(p)
		if d < bd: bd = d; best = i
	if best < 0: return
	var g: Dictionary = KsBubblefrog._giants[best]; KsBubblefrog._giant_back(g.n); KsBubblefrog._giants.remove_at(best); KsBubblefrog._part_off(g.e)

func word(from: int, what: String, l: Array) -> void:
	match what:
		"spins":
			var a: PackedFloat32Array = l[0]
			for i in range(0, a.size() - 1, 2):
				var e: Enemies.Foe = c.by.get(int(a[i]))
				if e != null and e.alive and e.type == "spintop" and e.whom == from and from != c.me: e.k.spin = a[i + 1]
		"squad":
			var i := int(l[0]); if i < 0 or i >= LivingFoes.squads.size(): return
			var sq: Dictionary = LivingFoes.squads[i]; var men := KsNutcracker._men(sq)
			if men.is_empty() or c.keeps(men[0]): return
			if str(sq.st) == "post": KsNutcracker._rouse(tf, sq, men)
			if str(sq.st) != str(l[3]) and str(l[3]) in ["march", "hold"]: KsNutcracker._go(sq, str(l[3]))
			sq.c = l[1]; sq.head = float(l[2]); sq.next = WaltzClock.game_t + float(l[4])
		_: super(from, what, l)
func told(from: int, e: Enemies.Foe, what: String, l: Array) -> void:
	if from == c.me or (e.whom == c.me and not (what in ["wake", "due"])): return   # (since then it has turned to you: it is yours to say)
	match what:
		"arm": _arm(e, float(l[0]))
		"dive": _dive(e, l[0], l[1])
		"wake":
			var slept := str(e.k.st) == "sleep"; c.applying = true; KsMatryoshka.wake_up(e, str(l[0])); c.applying = false
			if str(e.k.st) == "enter" and (slept or from == 0): e.k.b0 = WaltzClock.game_t + float(l[1]); e.k.retry = bool(l[2])
		"due": if int(e.k.s) == int(l[0]) and int(e.k.s) < 4 and up_(e): _due = int(e.k.s); e.k.split_due = true; settled(e)
		"leap": _leap(e, l[0], float(l[1]), float(l[2]), str(l[3]))
		"part": if up_(e) and int(e.k.s) == int(l[1]): still(e); e.hp = minf(e.hp, KsMatryoshka._floor(e, int(e.k.s))); c.turn(e); KsMatryoshka._split(tf, e, l[0]); c.back()
		"game": _game(e, str(l[0]), l.slice(1))

# ---------------- the matryoshka ----------------
## (KsMatryoshka's own places tell of it: she has woken; is off the floor; has parted; a turn of the shell game)
func woken(e: Enemies.Foe, why: String) -> void: if c.live and not c.applying: say(["wake", e.nid, why, float(e.k.b0) - WaltzClock.game_t, e.k.retry])
func leapt(e: Enemies.Foe, q: Vector3, dur: float, h: float, then: String) -> void: if c.live and c.keeps(e): say(["leap", e.nid, q, dur, h, then])
func parted(e: Enemies.Foe, to: Vector3) -> void: if c.live and c.keeps(e): say(["part", e.nid, to, int(e.k.s)])
func game(e: Enemies.Foe, l: Array) -> void: if c.live and c.keeps(e): say(["game", e.nid] + l)
## her shell's share is gone by a blow dealt here: she is to part on every copy, though a hair of her health were left there
var _due := -1
func struck(e: Enemies.Foe) -> void: if e.type == "matryoshka" and bool(e.k.split_due) and _due != int(e.k.s): _due = int(e.k.s); say(["due", e.nid, _due])
func life(e: Enemies.Foe) -> int: return int(e.k.s) if e.type == "matryoshka" else -1   # (1.118.0: till then a friend's shot at the last doll, told as she had parted here, came off the next)
func settled(e: Enemies.Foe) -> void: if e.type == "matryoshka" and int(e.k.s) < 4: e.hp = maxf(e.hp, KsMatryoshka._floor(e, int(e.k.s))) if not bool(e.k.split_due) else KsMatryoshka._floor(e, int(e.k.s))
## whether she is up and fighting here; still coming to it (awaking, climbing out of the last), she is there now: her keeper's copy is past it
func up_(e: Enemies.Foe) -> bool:
	match str(e.k.st):
		"enter": KsMatryoshka._go(tf, e)
		"emerge": e.k.at0 = WaltzClock.game_t - float(e.k.dur) - 0.001; KsMatryoshka._air(tf, e)
	return str(e.k.st) == "fight"
## what she is in the middle of here is over: her keeper has gone on to the next thing
func still(e: Enemies.Foe) -> void:
	var k := e.k
	match str(k.mv):
		"air": if str(k.then) != "emerge": k.at0 = WaltzClock.game_t - float(k.dur) - 0.001; KsMatryoshka._air(tf, e)
		"lean", "roll", "rise": k.phi = 0.0; k.psi = 0.0; k.rock = 0.0; KsMatryoshka._stats(e, int(k.s))
		"spin", "spinup", "dizzy", "stop": k.spin_w = 0.0; k.spin_a = 0.0; k.wob = 0.0; k.rock = 0.0
	k.mv = ""
func _leap(e: Enemies.Foe, q: Vector3, dur: float, h: float, then: String) -> void:
	var k := e.k
	if str(k.mv) == "air" and str(k.then) == then: k.p1 = Vector3(q.x, (k.p1 as Vector3).y, q.z); return   # (off by itself here: to where she lands there)
	if then == "emerge":
		if str(k.st) != "split": return
		KsMatryoshka._out(e, q, dur, h); return
	if up_(e): still(e); KsMatryoshka._leap(e, q, dur, h, then)
func _game(e: Enemies.Foe, what: String, l: Array) -> void:
	var k := e.k
	if int(k.s) != 3 or not up_(e): return
	match what:
		"out":
			for i in KsMatryoshka._fakes.size(): KsMatryoshka._crack(i)
			KsMatryoshka._game_out(e, l)
		"next":
			if not k.has("C"): return
			KsMatryoshka._game_end_move(e); k.mv = "shuffle"; k.m0 = WaltzClock.game_t; k.moves = int(l[0]); var F := KsMatryoshka._fakes
			for m: Array in l[1]: if int(m[0]) == 3 or int(m[0]) < F.size(): KsMatryoshka._mover(e, int(m[0]), int(m[1]), m[2])
			for i in F.size(): if int(F[i].slot) != int(l[2][i]): F[i].slot = int(l[2][i]); F[i].at = KsMatryoshka._slot_at(k, int(l[2][i])); F[i].moving = false   # (stands elsewhere there)
			LivingFx.sfx_near("toy_lv_hit_wood", (k.C as Vector3) + Vector3(0.0, 1.0, 0.0), 0.35, 0.05, 1.25)
		"still": KsMatryoshka._game_end_move(e); k.mv = "still"; k.m0 = WaltzClock.game_t
		"wait": k.mv = "wait"; k.g0 = WaltzClock.game_t + float(l[0])
