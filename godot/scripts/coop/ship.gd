class_name CrewShip
extends CrewPart
## The ship of stage 4 in 협동 (after 1.112.0). Where each robot is, and whom it goes for, is Crew's own; here is what else there is
## to agree about:
##   more of them    a camera along its own wall, a mine as far from the others as they were laid, a patrol with a beat of its own beside
##                   its fellow's, the queen's swarm each with a place of its own round her
##   what each is at a patrol's string of blows and flying kick, a mine's waking are begun by the copy that keeps it and by the others
##                   as that word comes (placed)
##   the doors       whoever of us stands against the door that is to be gone in at opens it for all of us: everybody is put inside, side
##                   by side, and it shuts (let_in). 4-1 is won there by the first of us
##   the queen, 응애 each of their ways is begun by the copy that keeps them, and told with what it needs (Bees.told, Mite.told); her
##                   drones and its young come from that copy alone (Crew.born)
##   its end         응애 comes to the host, whose answer it is; whoever has fallen by then is on his feet again: the fight is over

var sh: Ship; var ro: Robots
var _asked := -9.0; var _lanes := {}
var over_ := false               # (4-3: its saucer broken, nothing left that harms anybody)

func _init(crew: Crew) -> void: super(crew); sh = c.game.world.ship; ro = c.en.robots
func end() -> void: sh = null; ro = null; super()

# ---------------- more of them ----------------
func room(e: Enemies.Foe, R: World.Rng) -> Vector3:
	match e.type:
		"cctv": return _by_wall(e, R)
		"mine": return _buried(e, R)
	return super(e, R)
## a camera: along the wall it hangs by (the ceiling is flat only there), clear of the others and of the corridor's ends
func _by_wall(e: Enemies.Foe, R: World.Rng) -> Vector3:
	var along := Vector3(absf(cos(e.yaw)), 0.0, absf(sin(e.yaw))).round(); var Rm := Ship.room_at(e.pos.x, e.pos.z); var d := 1.0 if R.next() < 0.5 else -1.0
	for k in 22:
		var p := e.pos + along * d * (2.3 + 0.5 * floorf(k / 2.0)) * (1.0 if k % 2 == 0 else -1.0)
		if Rm.is_empty() or p.x < Rm[0] + 1.6 or p.x > Rm[2] - 1.6 or p.z < Rm[1] + 1.6 or p.z > Rm[3] - 1.6: continue
		if not c.en.list.any(func(o: Enemies.Foe) -> bool: return o.type == "cctv" and o.pos.distance_to(p) < 2.2): return p
	return Vector3.INF
## a mine: somewhere about on the same open floor, by the rules the others were laid by (Ship._populate_41, _mines)
func _buried(e: Enemies.Foe, R: World.Rng) -> Vector3:
	var Rm := Ship.room_at(e.pos.x, e.pos.z); var hall := sh.part == "hall"; var gap := 3.0 if hall else 4.0; var best := Vector3.INF
	if Rm.is_empty(): return best
	for k in 60:
		var a := R.next() * TAU; var r := 4.0 + R.next() * (22.0 if hall else 14.0); var x := e.pos.x + cos(a) * r; var z := e.pos.z + sin(a) * r
		if x < Rm[0] + 1.5 or x > Rm[2] - 1.5 or z < Rm[1] + 1.5 or z > Rm[3] - 1.5: continue
		var y := Phys.ground_at(x, 1.0, z, 0.05)
		if [[0.8, 0.0], [-0.8, 0.0], [0.0, 0.8], [0.0, -0.8]].any(func(q: Array) -> bool: return absf(Phys.ground_at(x + q[0], 1.0, z + q[1], 0.05) - y) > 0.01): continue
		if Phys.collide_at(x, y + 0.05, z, 0.5 if hall else 1.6, 0.6) != null: continue
		if hall and absf(x - Ship.HALL_C.x) < Ship.MITE_YARD and absf(z - Ship.HALL_C.y) < Ship.MITE_YARD: continue
		if hall and Ship.HATCHES.any(func(q: Array) -> bool: return Vector2(q[0] - x, q[1] - z).length() < 2.2): continue
		if hall and Ship.DOORS.any(func(D: Dictionary) -> bool: return Ship.door_mid(D).distance_to(Vector2(x, z)) < float(Robots.ROBOTS.mine.sight) + 3.0): continue
		if not hall and (Vector2(x - Ship.START.x, z - Ship.START.z).length() < 18.0 or x > float(Ship.DOORS[0].x) - 6.0): continue
		var near := INF
		for o in c.en.list: if o.type == "mine": near = minf(near, Vector2(o.pos.x - x, o.pos.z - z).length())
		if near >= gap: return Vector3(x, y - 0.16, z)
	return best
func twinned(e: Enemies.Foe, t: Enemies.Foe) -> void:
	t.sealed = e.sealed; t.from_bee = e.from_bee
	match e.type:
		"cctv": t.yaw = e.yaw; t.g.rotation.y = t.yaw
		"mine": t.bs = "hidden"; t.k.baseY = t.pos.y + 0.16; t.k.cover = -1
		"patrol": if e.k.has("wp"): _beat(e, t)
		"droneA": if e.k.has("swarm"): _swarm(e, t)
## a beat beside his fellow's, clear all along it, and the other way round
func _beat(e: Enemies.Foe, t: Enemies.Foe) -> void:
	var a: Vector2 = e.k.wp[0]; var b: Vector2 = e.k.wp[1]; var l := a.distance_to(b); var u := (b - a) / maxf(l, 0.01); var side := Vector2(-u.y, u.x); var key := str(a) + str(b); var had: Array = _lanes.get_or_add(key, []); var off := 0.0
	for s: float in [1.1, -1.1, 1.8, -1.8, 0.7, -0.7]:
		if had.has(s): continue
		var ok := true; var i := 0.0
		while i <= l + 0.01 and ok:
			var q := a + u * i + side * s; ok = Phys.collide_at(q.x, e.pos.y + 0.1, q.y, 0.45, 1.8) == null and absf(Phys.ground_at(q.x, e.pos.y + 0.5, q.y, 0.3) - e.pos.y) < 0.1; i += 0.7
		if ok: off = s; had.push_back(s); break
	t.k.wp = [a + side * off, b + side * off]; t.k.wi = 1 - int(e.k.wi); t.k.waitT = fposmod(t.pos.x * 7.3 + t.pos.z * 3.1, 2.0)
## a place of its own in the shell round her: between two of theirs, and farther out
func _swarm(e: Enemies.Foe, t: Enemies.Foe) -> void:
	var S: Dictionary = e.k.swarm; var key := "s%.3f" % float(S.a); var had: Array = _lanes.get_or_add(key, []); var i := had.size(); had.push_back(i)
	var a := float(S.a) + deg_to_rad(14.0) * (0.5 if i == 0 else -0.5); var b := clampf(-float(S.b) + 0.15 * i, -0.45, 0.5); var r := float(S.r) + 0.9 + 0.6 * i
	t.k.swarm = {"r": r, "a": a, "b": b, "w": S.w}; var q = c.game.mid
	if q != null: t.pos = q.pos + Vector3(cos(a) * cos(b), sin(b), sin(a) * cos(b)) * r; t.g.position = t.pos

# ---------------- the doors ----------------
## you stand against the door that is to be gone in at (Ship.update)
func at_door(i: int) -> void:
	if not c.live or c.fell or c.gone or c.clock - _asked < 0.4: return
	_asked = c.clock
	if c.host: _open(i)
	else: c.ask("door:%d" % i)
func asked(_from: int, what: String) -> void: if what.begins_with("door:"): _open(int(what.substr(5)))
func _open(i: int) -> void:
	if i < 0 or i >= sh.doors.size() or c.ended: return
	var D: Dictionary = sh.doors[i]
	if sh.part == "corr" and D.room == "bridge": sh._reach_bridge()
	elif D.part == sh.part and D.mode == "shut": say(["in", i]); sh.enter(D)

# ---------------- what each is at ----------------
const HOLD := 0.5
const LONG := ["wind", "go", "call", "honey"]                       # the queen, in the middle of something
const EASY := ["", "idle", "walk", "fly", "beg", "ask", "thanks", "join", "poof"]   # 응애, between two things
func at(e: Enemies.Foe) -> String:
	match e.type:
		"patrol": return "-" if e.k.mode == "" else str(e.k.mode)
		"mine": return e.bs
	return ""
func busy(e: Enemies.Foe) -> bool:
	if e.type == "gdrone": return str(e.k.get("mode", "")) in LONG
	return e.type == "mite" and not str(e.k.get("mode", "")) in EASY
func whom(e: Enemies.Foe) -> int: return 0 if over_ and e.type == "mite" else -1
func minds(e: Enemies.Foe) -> void:
	if e.type == "patrol": e.k.look_t = maxf(e.k.look_t, HOLD); e.k.rest = maxf(e.k.rest, 0.1)
func placed(e: Enemies.Foe) -> void:
	if e.sealed or e.to_bs == "" or not e.type in ["patrol", "mine"]: return
	var now := at(e)
	if e.to_bs == e.to_was and (now == e.to_bs or c.clock - e.odd_t < 0.45):
		if now == e.to_bs: e.odd_t = c.clock
		return
	e.to_was = e.to_bs; e.odd_t = c.clock
	if now == e.to_bs: return
	if e.type == "mine": _mine(e, e.to_bs)
	elif e.to_bs == "-": e.k.mode = ""; e.k.v = 0.0; e.swing_t = 0.0
	else:
		ro._begin(e, e.to_bs)
		if e.to_bs == "leap": var v := Vector2(e.to_v.x, e.to_v.z); e.k.went = Vector3(sin(e.to_yaw), 0.0, cos(e.to_yaw)) * (clampf(v.length(), 4.0, 9.5) if v.length() > 1.0 else 7.0); e.yaw = e.to_yaw
func _mine(e: Enemies.Foe, w: String) -> void:
	match w:
		"wake":
			if e.bs == "hidden": e.bs = "wake"; e.bt = 0.3; Snd.play("chirp", 1.0, e.pos)
		"run":
			if e.bs == "hidden": Snd.play("chirp", 1.0, e.pos)
			e.bs = "run"; e.bt = 7.0; e.alert = true
		"hidden": e.bs = "hidden"; ro._light(e, "401010")

# ---------------- one who comes later ----------------
func about(e: Enemies.Foe) -> Array: return [e.k.grow_from, e.k.grow_way] if e.k.has("grow_way") else []
func made(e: Enemies.Foe, a: Array) -> void:
	e.lod = 0.0
	if e.type == "mbee" and a.size() > 1: ro._bees().fly_out(e, a[0], a[1])
	elif e.type == "babymite": ro._mite().dropped(e, e.pos)

# ---------------- 응애's end ----------------
## nothing of it harms anybody any more: whoever of us is down gets up, and it goes to the host with what it has to ask
func broken(_e: Enemies.Foe) -> void:
	if over_: return
	over_ = true
func step(_dt: float) -> void: if over_ and (c.fell or c.gone): c.stand()   # (one who went down in that very moment as well)

func word(from: int, what: String, l: Array) -> void:
	match what:
		"in": if from == 0 and int(l[0]) >= 0 and int(l[0]) < sh.doors.size() and sh.doors[int(l[0])].mode == "shut": sh.enter(sh.doors[int(l[0])])
		"down": ro._mite().lost_spike(int(l[1]))
		_:
			var e: Enemies.Foe = c.by.get(int(l[0]))
			if e == null or not e.alive: return
			if e.type == "gdrone": ro._bees().told(e, what, l.slice(1))
			elif e.type == "mite": ro._mite().told(e, what, l.slice(1))
func won() -> void: if sh.part == "corr": sh.clear_out()
