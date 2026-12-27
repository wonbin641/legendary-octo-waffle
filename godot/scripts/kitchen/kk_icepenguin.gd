class_name KkIcepenguin
extends KkBase
## The kitchen's ice penguins (1.101.0): ten, in two lines on top of the fridge. When one line sees you it goes, one after the
## other, on their bellies over the edge and down at you, and what they slide over is ice (KitchenHaze: your feet hardly
## hold on it). Down, each flops onto its belly and slides at you again and again; where you stand higher or lower it leaps
## there. Fire melts one at once. The water gun freezes over it: bigger, tougher, twice at most

const PARTS := [{"id": "body", "o": Vector3(0.0, 0.55, 0.0), "r": 0.44, "mult": 1.0}, {"id": "head", "o": Vector3(0.0, 1.14, 0.02), "r": 0.31, "mult": 2.0, "weak": true}]
const LYING := [Vector3(0.0, 0.36, 0.05), Vector3(0.0, 0.5, 0.62)]   # ...and where they are when it lies on its belly
const SLIDE := {"far": 17.0, "wind": 0.55, "sp": 11.5, "secs": 1.7, "turn": 0.8, "dmg": 28.0, "kb": 8.0, "rest": 1.0}
const COAST := {"far": 19.0, "till": 14.0, "secs": 1.9, "turn": 2.6, "rest": 0.35, "ice": 30.0}   # farther than its run at you it comes on its belly too, till it is this near: no blow in it, and no ice till it is near
const LEAP := {"wind": 0.7, "g": 26.0, "over": 2.2, "rest": 1.0}
const GAP := 0.36                 # from one of a line going to the next
const SIZES := [1.0, 1.4, 1.8]; const MORE := 60.0   # frozen over: how big, how much more it takes
const MELT := 4.0                 # what fire does to it, of its full

static var go := {}               # line -> when its first goes
static var busy := 0              # how many are at it now (AT_ONCE: the rest keep off and wait their turn)
const AT_ONCE := 4; const NEAR := 6.0; const FAR := 12.0
const LATER := 9.0                 # the second line goes this long after the first

static func variants() -> Array:
	var out: Array = []
	for i in PenguinArt.N: out.push_back({"look": i})
	return out
static func far_key(_e: Enemies.Foe) -> String: return ""
static func reset() -> void: go = {}; busy = 0
static func room(t: ToyFoes, _dt: float) -> void:
	busy = 0
	for e in t.en.list:
		if e.alive and e.type == "icepenguin" and str(e.k.mode) == "down" and str(e.k.verb) not in ["", "coast"]: busy += 1
static func extras() -> void:
	KeepsakeArt.mesh("kk_peng_puddle", PenguinArt.puddle, 1)
	for j in 4: KeepsakeArt.mesh("kk_peng_lump%d" % j, func(k: ArtKit) -> void: PenguinArt.lump(k, j), 1)

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var i := posmod(int(opts.get("look", 0)), PenguinArt.N); k.look = i; var m := PenguinArt.shared() if k.has("warm") else PenguinArt.mat(); k.im = m
	k.root = KeepsakeArt.joint(e.g, Vector3.ZERO); k.bod = KeepsakeArt.joint(k.root, Vector3(0.0, 0.5, 0.0)); var low := Transform3D(Basis.IDENTITY, Vector3(0.0, -0.5, 0.0))
	KeepsakeArt.part(e, k.bod, "kk_peng_body", PenguinArt.body, low, false, m)
	if str(PenguinArt.LOOKS[i].id) in ["scarf", "bow", "ring", "captain"]: k.worn_mi = KeepsakeArt.part(e, k.bod, "kk_peng_worn%d" % i, func(a: ArtKit) -> void: PenguinArt.worn(a, i), low)
	k.head = KeepsakeArt.joint(k.bod, PenguinArt.NECK - Vector3(0.0, 0.5, 0.0)); KeepsakeArt.part(e, k.head, "kk_peng_head", PenguinArt.head, Transform3D.IDENTITY, false, m); k.face_mi = KeepsakeArt.part(e, k.head, "kk_peng_face%d" % i, func(a: ArtKit) -> void: PenguinArt.face(a, i))
	k.crust = KeepsakeArt.part(e, k.bod, "kk_peng_crust", PenguinArt.crust, low, false, m); (k.crust as Node3D).visible = false; k.fl = []; k.ft = []
	for s: float in [-1.0, 1.0]:
		var j := KeepsakeArt.joint(k.bod, Vector3(s * 0.38, 0.36, 0.0)); KeepsakeArt.part(e, j, "kk_peng_flip", PenguinArt.flipper, Transform3D.IDENTITY, false, m); (k.fl as Array).push_back(j)
		var f := KeepsakeArt.joint(k.bod, Vector3(s * 0.17, -0.47, 0.06)); KeepsakeArt.part(e, f, "kk_peng_foot", PenguinArt.foot); (k.ft as Array).push_back(f)
	k.line = int(opts.get("line", 9)); k.seat = int(opts.get("seat", 0)); k.mode = "perch" if opts.has("line") else "down"; k.lie = 0.0; k.step = 0; k.size = 1.0; k.froze = -9.0; k.hot = 0.0; k.gait = 0.0; k.pace = 0.0; k.trail = Vector3.INF; k.sq = 0.0
	e.parts = PARTS.duplicate(true); e.eye_h = 1.15; e.muzzle = Vector3(0.0, 1.1, 0.3)
static func place(_t: ToyFoes, put: Callable, _at: Callable) -> void:
	for i in 10: put.call("icepenguin", {"x": -44.75 - 1.65 * (i % 5), "z": -28.2 if i < 5 else -21.0, "y": ToyKitchen.UPPER_Y}, {"look": i, "line": i / 5, "seat": i % 5, "yaw": PI / 2.0})

# ---------------- its mind ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; k.pace = 0.0
	if KitchenFoes.up(e): _air(t, e, dt); return
	if str(k.mode) == "perch": _perch(t, e, dt); return
	if str(k.mode) == "run": _run(t, e, dt, face_yaw); return
	if not e.alert: k.lie_to = 0.0; KitchenFoes.stroll(e, dt, 0.8, 4.0); return
	match str(k.verb):
		"flop":
			KitchenFoes.turn(e, face_yaw, 7.0, dt); KitchenFoes.ground(e, 0.0, 0.0, dt); k.lie_to = 1.0 if KitchenFoes.wound(e) > 0.45 else 0.0
			if KitchenFoes.due(e): _slide(e)
			return
		"slide": _sliding(t, e, dt, to, face_yaw); return
		"coast": _coasting(e, dt, dist, to); return
		"crouch":
			KitchenFoes.turn(e, face_yaw, 7.0, dt); KitchenFoes.ground(e, 0.0, 0.0, dt); k.sq_to = -0.28 * KitchenFoes.wound(e)
			if KitchenFoes.due(e): _leap(e, k.land, float(LEAP.over)); k.verb = ""; k.rest = KitchenFoes.now() + 0.2
			return
	k.lie_to = 0.0; KitchenFoes.turn(e, face_yaw, 4.5, dt); var dy := t.player.pos.y - e.pos.y
	if KitchenFoes.able(e) and absf(dy) < 1.4 and dist > float(COAST.far):
		KitchenFoes.start(e, "coast", COAST.secs); k.lie_to = 1.0; LivingFx.sfx_near("toy_k_slide", e.pos, 0.5, 0.06, 1.1 / sqrt(float(k.size))); return
	if KitchenFoes.able(e) and busy < AT_ONCE:
		if e.los and absf(dy) < 1.4 and dist < float(SLIDE.far) and (dist > 4.5 or KitchenFoes.now() > float(k.rest) + 2.0):   # (it takes a run at you: from right by you only when it cannot get off)
			busy += 1; var ln := minf(dist - 1.6, 9.0)   # (the mark on the floor stops short of you: at your feet it would be all you see)
			if ln >= 2.0: KitchenFoes.start(e, "flop", SLIDE.wind, "line", e.pos + Vector3(0.0, 0.06, 0.0), 1.5 * float(k.size), e.pos + Vector3(to.x, 0.06, to.y) * (ln / maxf(dist, 0.01)))   # (as wide as it is; r is a line's width)
			else: KitchenFoes.start(e, "flop", SLIDE.wind, "glint", KitchenFoes.world_of(e, Vector3(0.0, 1.5 * float(k.size), 0.2)), 0.7)
			LivingFx.sfx_near("toy_k_squawk", e.pos, 0.7, 0.05, 1.0 / sqrt(float(k.size))); return
		if absf(dy) >= 1.4 and dist < 26.0 and (dy < 0.0 or Phys.ceil_at(e.pos.x, e.pos.y, e.pos.z, 0.3, e.H) > e.pos.y + dy + 3.4):   # (it need not see you, up there: only the open air over it)
			var at = KitchenFoes.beside_you(e, to, dist)
			if at == null: at = _spot(t, e, to, dist)
			busy += 1; k.land = at; KitchenFoes.start(e, "crouch", LEAP.wind, "ring", (k.land as Vector3) + Vector3(0.0, 0.05, 0.0), 1.2); return
	# waddling: your way; from right under you, out to where it can see you to leap
	var d := KitchenFoes.way(e, to); k.pace = 2.6
	if dy > 2.0: var out := Vector2(e.pos.x - t.player.pos.x, e.pos.z - t.player.pos.z) + Vector2(-e.pos.x, 18.0 - e.pos.z) * 0.4; d = out.normalized() if out.length() > 0.5 and dist < 20.0 else to / maxf(dist, 0.01)
	elif e.los: KitchenFoes.circle(e, to, dist, NEAR, FAR, 3.4 if dist < NEAR else 2.6, dt); return
	KitchenFoes.walk(e, d, 2.6, dt, 0.8)
## where it means to come down: short of you, on what you stand on if there is any there
static func _spot(t: ToyFoes, _e: Enemies.Foe, to: Vector2, dist: float) -> Vector3:
	var p := t.player.pos; var gy := KitchenFoes.under(p); var d := to / maxf(dist, 0.01)
	for back: float in [4.0, 2.5, 1.2]:
		var x := p.x - d.x * back; var z := p.z - d.y * back; var g := Phys.ground_at(x, gy + 0.4, z, 0.3)
		if absf(g - gy) < 0.6: return Vector3(x, g, z)
	return Vector3(p.x, gy, p.z)
## up and over and down at `at`, clearing the higher of the two by `over`
static func _leap(e: Enemies.Foe, at: Vector3, over: float) -> void:
	var g := float(LEAP.g); var top := maxf(e.pos.y, at.y) + over; var vy := sqrt(2.0 * g * (top - e.pos.y)); var tt := vy / g + sqrt(2.0 * (top - at.y) / g)
	var v := Vector2(at.x - e.pos.x, at.z - e.pos.z) / tt; v = v.limit_length(19.0); e.k.sq_v = 7.0; e.k.lie_to = 1.0; e.k.hit1 = false; e.k.sq_to = 0.0
	KitchenFoes.leap(e, Vector3(v.x, vy, v.y)); LivingFx.sfx_near("toy_k_whoosh", e.pos, 0.6, 0.06, 1.2)
## up on the fridge: standing in line till one of the line sees you; then it goes when its turn comes
static func _perch(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; KitchenFoes.ground(e, 0.0, 0.0, dt); k.lie_to = 0.0
	if not go.has(k.line):
		if not e.alert:
			if KitchenFoes.now() > float(k.get("fid", 0.0)): k.fid = KitchenFoes.now() + KitchenFoes.rng.randf_range(1.5, 5.0); k.look_y = KitchenFoes.rng.randf_range(-0.8, 0.8); k.sq_v = 4.0 if KitchenFoes.rng.randf() < 0.3 else 0.0
			KitchenFoes.turn(e, PI / 2.0 + float(k.get("look_y", 0.0)) * 0.4, 2.0, dt); return
		var first := KitchenFoes.now() + maxf(e.react, 0.1) + 0.35
		for l: int in go: first = maxf(first, float(go[l]) + LATER)
		_line(t, k.line, first, e.pos)
		if t.en.crew != null: t.en.crew.own.goes(k.line, first)   # (협동: on every copy, CrewKitchen)
	var due := float(go[k.line]) + GAP * int(k.seat); KitchenFoes.turn(e, PI / 2.0, 6.0, dt)
	if KitchenFoes.now() > due - 0.3: k.lie_to = 1.0
	if KitchenFoes.now() >= due: k.mode = "run"; k.run = 0.0; LivingFx.sfx_near("toy_k_slide", e.pos, 0.8, 0.05)
static func _line(t: ToyFoes, line: int, first: float, at: Vector3) -> void:
	go[line] = first; LivingFx.sfx_near("toy_k_squawk", at, 1.0); KitchenFoes.note("line goes")
	for o in t.en.list:
		if o.alive and o.type == "icepenguin" and str(o.k.mode) == "perch" and int(o.k.line) == line and not o.alert: KitchenFoes.wake(t, o)
## ...along the top on its belly to the edge, and off it at you
static func _run(t: ToyFoes, e: Enemies.Foe, dt: float, _face: float) -> void:
	var k := e.k; k.lie_to = 1.0; k.run = float(k.run) + dt; var d := Vector2(sin(e.yaw), cos(e.yaw)); var sp := minf(float(k.run) * 26.0, 11.0)
	var hit := KitchenFoes.ground(e, d.x * sp, d.y * sp, dt); _trail(e)
	if not KitchenFoes.safe(e, d, 0.8, 0.1) or hit or float(k.run) > 2.0:
		k.mode = "down"; var p := t.player.pos; var gy := KitchenFoes.under(p); var o := Vector2(p.x - e.pos.x, p.z - e.pos.z); var l := o.length(); var f := o / maxf(l, 0.01)
		if f.dot(d) < 0.2: f = (f + d * 1.2).normalized()   # (out over the edge first)
		var far := clampf(l - 6.0, 5.0, 30.0); var at := Vector3(e.pos.x + f.x * far, 0.0, e.pos.z + f.y * far); at.y = Phys.ground_at(at.x, maxf(gy, 0.0) + 1.0, at.z, 0.3); k.dive = true; _leap(e, at, 1.6)
static func _air(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; k.lie_to = 1.0; var v: Vector3 = k.v; e.yaw = atan2(v.x, v.z) if Vector2(v.x, v.z).length() > 1.0 else e.yaw
	if not bool(k.get("hit1", false)) and KitchenFoes.reaches(e.pos, e.R + 0.4, 1.4):
		k.hit1 = true
		if KitchenFoes.hit_you(e, float(SLIDE.dmg) * sqrt(float(k.size)), e.pos, SLIDE.kb): KitchenFoes.note("penguin hit"); LivingFx.sfx_near("toy_k_bonk", e.pos, 0.9)
	if KitchenFoes.flight(e, dt, LEAP.g, 0.25):
		k.sq_v = -5.0; LivingFx.sfx_near("toy_k_iceland", e.pos, 0.7, 0.04); KitchenFoes.dust(e.pos, 5, 2.0, 0.6)
		if e.alert and float(k.stun) <= 0.0 and Vector2(v.x, v.z).length() > 2.0: _slide(e)   # (down on its belly, and on it goes)
static func _slide(e: Enemies.Foe) -> void:
	var k := e.k; KitchenFoes.start(e, "slide", SLIDE.secs); k.hit1 = false; k.lie_to = 1.0; LivingFx.sfx_near("toy_k_slide", e.pos, 0.8, 0.05, 1.0 / sqrt(float(k.size))); KitchenFoes.note("slide")
static func _sliding(_t: ToyFoes, e: Enemies.Foe, dt: float, _to: Vector2, face_yaw: float) -> void:
	var k := e.k; k.lie_to = 1.0; var u := KitchenFoes.wound(e); KitchenFoes.turn(e, face_yaw, float(SLIDE.turn), dt); var d := Vector2(sin(e.yaw), cos(e.yaw)); var sp := float(SLIDE.sp) * (1.0 - 0.55 * u * u * u)
	if not KitchenFoes.safe(e, d, 0.8, 0.1): KitchenFoes.cancel(e); KitchenFoes.leap(e, Vector3(d.x * sp, 2.5, d.y * sp)); k.hit1 = false; return   # (off an edge, and on)
	var hit := KitchenFoes.ground(e, d.x * sp, d.y * sp, dt); _trail(e)
	if not bool(k.hit1) and KitchenFoes.reaches(e.pos, e.R + 0.4, 1.3):
		if KitchenFoes.hit_you(e, float(SLIDE.dmg) * sqrt(float(k.size)), e.pos, SLIDE.kb): KitchenFoes.note("penguin hit"); LivingFx.sfx_near("toy_k_bonk", e.pos, 0.9); KitchenHaze.freeze(_t.player.pos, 1.35)
		k.hit1 = true; k.strike = clampf(float(k.strike), KitchenFoes.now() + 0.35, KitchenFoes.now() + 0.6)   # (on past you: the ice under your feet)
	if hit and u > 0.08: k.sq_v = -6.0; LivingFx.sfx_near("toy_k_bonk", e.pos, 0.5, 0.05, 1.2); KitchenFoes.done(e, float(SLIDE.rest) + 0.5); k.lie_to = 0.0; return
	if KitchenFoes.due(e): KitchenFoes.done(e, float(SLIDE.rest) * KitchenFoes.rng.randf_range(0.8, 1.4)); k.lie_to = 0.0
## on its belly over the floor to where you are, round what stands between: how it gets about, once down there
static func _coasting(e: Enemies.Foe, dt: float, dist: float, to: Vector2) -> void:
	var k := e.k; k.lie_to = 1.0; var u := KitchenFoes.wound(e); var w := KitchenFoes.way(e, to); KitchenFoes.turn(e, atan2(w.x, w.y), float(COAST.turn), dt); var d := Vector2(sin(e.yaw), cos(e.yaw)); var sp := float(SLIDE.sp) * (1.0 - 0.45 * u * u * u)
	if not KitchenFoes.safe(e, d, 0.8, 0.1): KitchenFoes.cancel(e); KitchenFoes.leap(e, Vector3(d.x * sp, 2.5, d.y * sp)); k.hit1 = true; return
	var hit := KitchenFoes.ground(e, d.x * sp, d.y * sp, dt)
	if dist < float(COAST.ice): _trail(e)
	if KitchenFoes.due(e) or dist < float(COAST.till) or (hit and u > 0.08): KitchenFoes.done(e, float(COAST.rest) + (0.4 if hit else 0.0)); k.lie_to = 0.0
static func _trail(e: Enemies.Foe) -> void:
	var k := e.k
	if (k.trail as Vector3).is_finite() and (k.trail as Vector3).distance_to(e.pos) < 1.05: return
	k.trail = e.pos; KitchenHaze.freeze(e.pos + Vector3(sin(e.yaw), 0.0, cos(e.yaw)) * 1.0, 0.95 * sqrt(float(k.size)))   # (from its beak on: whoever it shoves along is on it)
static func stunned(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	e.k.lie_to = 1.0
	if str(e.k.mode) != "down": e.k.mode = "down"
	if KitchenFoes.up(e): _air(t, e, dt)
	else: KitchenFoes.ground(e, 0.0, 0.0, dt)
static func landed(_t: ToyFoes, e: Enemies.Foe) -> void: e.k.mode = "down"

# ---------------- hit ----------------
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, _part: Dictionary, cause: String) -> float:
	var k := e.k
	if cause == "shotgun":   # water: it freezes on it (once a jet)
		if KitchenFoes.now() > float(k.froze) + 0.4: k.froze = KitchenFoes.now(); _freeze(e)
		return -1.0
	if KitchenFoes.fire(e, cause): k.hot = 0.6; return dmg * MELT
	return dmg
static func _freeze(e: Enemies.Foe) -> void:
	var k := e.k; LivingFx.sfx_near("toy_k_freeze", e.pos, 0.9, 0.05, 1.1 - 0.12 * int(k.step))
	var b: ToyBreak = KitchenFoes.tf.brk; KitchenBreak.burst(b, KitchenFoes.world_of(e, Vector3(0.0, 0.8, 0.0)), Color("e4f7ff"), 12, 3.0, 0.05)
	if int(k.step) >= SIZES.size() - 1: return
	k.step = int(k.step) + 1; e.max_hp += MORE; e.hp += MORE; var was := float(k.size); k.size = float(SIZES[k.step]); e.R *= float(k.size) / was; e.H *= float(k.size) / was; e.eye_h *= float(k.size) / was; k.sq_v = 5.0; KitchenFoes.note("grown"); KitchenHaze.freeze(e.pos, 1.3 * float(k.size))
	var c: Node3D = k.crust; c.visible = true; c.scale = Vector3.ONE * (0.9 + 0.12 * int(k.step)); (k.im as ShaderMaterial).set_shader_parameter("rime", 0.45 * int(k.step))
static func stuff(_e: Enemies.Foe, _part: Dictionary) -> Array: return ["ice", Color("a8dcff")]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, _dir: Vector3, _weak: bool, dmg: float) -> void: kick(e.k, "sq", -clampf(dmg * 0.05, 1.0, 5.0))

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var bod: Node3D = k.bod; var hd: Node3D = k.head; var sp := float(k.pace); var tt := float(k.t) + float(k.ph); k.hot = maxf(0.0, float(k.hot) - dt)
	k.lie = move_toward(float(k.lie), float(k.get("lie_to", 0.0)), dt * 5.5); var l := smoothstep(0.0, 1.0, float(k.lie)); k.gait = float(k.gait) + dt * (9.0 if sp > 0.05 else 0.0); var g := float(k.gait); var w := (1.0 - l) * (1.0 if sp > 0.05 else 0.0)
	var sq := clampf(spring(k, "sq", float(k.get("sq_to", 0.0)), 18.0, 0.28, dt), -0.4, 0.4); k.shown = lerpf(float(k.get("shown", 1.0)), float(k.size), 1.0 - exp(-dt * 9.0)); (k.root as Node3D).scale = Vector3.ONE * float(k.shown)
	var pitch := 1.42 * l
	if KitchenFoes.up(e): var v: Vector3 = k.v; pitch -= clampf(atan2(v.y, maxf(Vector2(v.x, v.z).length(), 3.0)), -1.1, 1.1) * l   # (nose along its way)
	bod.position = Vector3(0.0, lerpf(0.5, 0.37, l) + absf(sin(g)) * 0.05 * w, -0.1 * l); bod.rotation = Vector3(pitch, 0.0, sin(g) * 0.24 * w + 0.1 * sin(tt * 9.0) * l * (1.0 if str(k.verb) == "slide" else 0.3)); bod.scale = Vector3(1.0 - sq * 0.4, 1.0 + sq, 1.0 - sq * 0.4)
	hd.rotation = Vector3(-1.05 * l + 0.05 * sin(tt * 2.1), (0.35 * sin(tt * 0.9) if not e.alert else 0.0) * (1.0 - l), -sin(g) * 0.16 * w)
	for s in 2:
		var side := -1.0 if s == 0 else 1.0; (k.fl[s] as Node3D).rotation = Vector3(0.75 * l, 0.0, side * (0.22 + 0.12 * sin(g * 2.0) * w + 0.85 * l + 0.25 * absf(sin(tt * 14.0)) * (1.0 if KitchenFoes.up(e) else 0.0)))
		(k.ft[s] as Node3D).rotation = Vector3(maxf(0.0, sin(g + PI * s)) * -0.6 * w + 1.1 * l, side * 0.2, 0.0); (k.ft[s] as Node3D).position = Vector3(side * 0.17, -0.47 + maxf(0.0, sin(g + PI * s)) * 0.07 * w, 0.06 - 0.12 * l)
	for i in 2: e.parts[i].o = (PARTS[i].o as Vector3).lerp(LYING[i], l) * float(k.size); e.parts[i].r = float(PARTS[i].r) * float(k.size)
	var hot := clampf(float(k.hot) * 2.0, 0.0, 1.0)
	if hot != float(k.get("hs", 0.0)): k.hs = hot; (k.im as ShaderMaterial).set_shader_parameter("hot", hot)
	if hot > 0.0 and KitchenFoes.fx_rng.randf() < dt * 20.0: KitchenHaze.steam(KitchenFoes.world_of(e, Vector3(0.0, 0.8, 0.0)), Vector3.UP, 1.4, 1, 0.6, 0.4)
static func skinned(e: Enemies.Foe, fl: bool, _wet: bool, _ch: int) -> void: (e.k.im as ShaderMaterial).set_shader_parameter("bright", 1.35 if fl else 1.0)

# ---------------- broken ----------------
## melted: a puddle and steam; broken: lumps of ice, and what it had on
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var s := float(k.size); var mid := KitchenFoes.world_of(e, Vector3(0.0, 0.6 * s, 0.0)); e.g.visible = false
	if float(k.hot) > 0.0:
		KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_peng_puddle", PenguinArt.puddle, 1), Transform3D(Basis(Vector3.UP, e.yaw).scaled(Vector3.ONE * s), Vector3(e.pos.x, e.pos.y + 0.05, e.pos.z)), Vector3.ZERO, Vector3.ZERO, "cloth"); KitchenHaze.steam(mid, Vector3.UP, 2.0, 8, 0.9 * s, 0.5); KitchenBreak.burst(b, mid, Color("bfe4fa"), 12, 2.6, 0.05); LivingFx.sfx_near("toy_k_melt", e.pos, 0.9, 0.03)
	else:
		KitchenBreak.burst(b, mid, Color("e2f5ff"), 20, 4.6, 0.055)
		for j in int(8 * s): var a := 2.399 * j; KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_peng_lump%d" % (j % 4), func(kk: ArtKit) -> void: PenguinArt.lump(kk, j % 4), 1), Transform3D(Basis(Vector3(cos(a), 0.0, sin(a)), a).scaled(Vector3.ONE * s), mid + Vector3(cos(a) * 0.25, 0.09 * (j % 5) - 0.2, sin(a) * 0.25) * s), KitchenBreak.fling(b, d, 2.0, 4.4, 2.8), KitchenBreak.spin(b, 12.0), "brick", PenguinArt.shared())
		LivingFx.sfx_near("toy_k_icebreak", mid, 1.0, 0.03, 1.0 / sqrt(s))
	KitchenBreak.piece(b, k.face_mi, KitchenBreak.fling(b, d, 1.4, 4.6, 1.2), KitchenBreak.spin(b, 7.0), "plastic")
	if k.has("worn_mi"): KitchenBreak.piece(b, k.worn_mi, KitchenBreak.fling(b, d, 1.4, 3.6, 1.4), KitchenBreak.spin(b, 7.0), "cloth"); (k.worn_mi as Node3D).visible = true
