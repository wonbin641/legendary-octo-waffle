class_name KkFruit
extends KkBase
## The kitchen's velcro fruit (1.101.0): 28 of them, no two alike (FruitArt), the room's plain foot soldiers. They come at you
## in hops, squash down and throw themselves at you. Shot, one comes apart at its velcro into its two halves, each hopping
## about on its own with one eye: unless both are broken they find each other and stick together again, and a half whose
## other half is gone sticks to any that fits (an apple's left on a carrot's right). A cut of the ruler goes through both
## at once, and so does anything strong enough. A fruit is one of the hundred: its last half counts, not its first

const PARTS := [{"id": "l", "o": Vector3(-0.27, 0.56, 0.0), "r": 0.44, "mult": 1.0}, {"id": "r", "o": Vector3(0.27, 0.56, 0.0), "r": 0.44, "mult": 1.0}]
const HALF_PARTS := [{"id": "h", "o": Vector3(0.0, 0.54, 0.0), "r": 0.45, "mult": 1.0}]
const HP := 115.0; const HALF_HP := 52.0; const JOINED := 72.0   # whole; each half; stuck together again
const HOP_G := 27.0; const HOP := Vector2(6.4, 6.2)   # a hop: along and up (m/s); 0.46 s in the air, 0.7 m high
const RAM := {"far": 4.8, "wind": 0.46, "sp": 9.5, "up": 4.3, "dmg": 20.0, "kb": 3.0, "rest": 0.9}
const APART := 3.2                # how long its halves are apart before they make for each other
const DIZZY := 1.2

static var halves := 0            # halves broken for good in this fight: every second one is a fruit of the hundred
static var _queue: Array = []     # halves to be made at the frame's end: a list being gone through is not added to
static var _pair_t := 0.0
static var joins := 0; static var mixed := 0   # (stuck together again; of two kinds)

static func variants() -> Array:
	var out: Array = []
	for i in FruitArt.N: out.push_back({"look": i})
	return out
static func far_key(_e: Enemies.Foe) -> String: return ""
static func reset() -> void: halves = 0; _queue.clear(); _pair_t = 0.0; joins = 0; mixed = 0

# ---------------- made ----------------
static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var i := int(opts.get("look", 0)); var h := int(opts.get("half", 0))
	k.root = KeepsakeArt.joint(e.g, Vector3.ZERO); k.bod = KeepsakeArt.joint(k.root, Vector3.ZERO)
	k.hl = KeepsakeArt.part(e, k.bod, FruitArt.key(i, false), FruitArt.make(i, false)); k.hr = KeepsakeArt.part(e, k.bod, FruitArt.key(i, true), FruitArt.make(i, true))
	k.l = i if h <= 0 else -1; k.r = i if h >= 0 else -1; k.sq = 0.0; k.tip = 0.0; k.wait = 0.3 * float(int(k.id) % 5); k.side = 1.0 if int(k.id) % 2 == 0 else -1.0
	k.mate = 0; k.with = null; k.apart = 0.0
	e.eye_h = 0.75; e.muzzle = Vector3(0.0, 0.6, 0.6); _dress(e)
static func whole(e: Enemies.Foe) -> bool: return int(e.k.l) >= 0 and int(e.k.r) >= 0
## its halves as they are now: which it has, each where it goes, its hit spheres
static func _dress(e: Enemies.Foe) -> void:
	var k := e.k; var w := whole(e); var lod := int(k.lod); var cy := 0.0
	for s in 2:
		var i: int = int(k.l) if s == 0 else int(k.r); var mi: MeshInstance3D = k.hl if s == 0 else k.hr; mi.visible = i >= 0
		if i < 0: continue
		(k.lparts as Array)[s] = [mi, FruitArt.key(i, s == 1), FruitArt.make(i, s == 1)]; cy = maxf(cy, float(FruitArt.look(i).cy))
		mi.position.x = 0.0 if w else (0.2 if s == 0 else -0.2)
	k.cy = cy; e.parts = (PARTS if w else HALF_PARTS).duplicate(true)
	for p: Dictionary in e.parts: p.o.y = cy + 0.02; p.weak = false   # (said again each time: Enemies.raycast reads it, and the shots at a half went through it)
	k.lod = -1; KeepsakeArt.set_lod(e, maxi(lod, 0))
	e.R = 0.62 if w else 0.42; e.H = cy + 0.65

static func place(_t: ToyFoes, put: Callable, at: Callable) -> void:
	var T := ToyKitchen.TABLE_Y; var C := ToyKitchen.COUNTER_Y; var I: Array = ToyKitchen.ISLAND
	var south := [-44.0, 44.0, 18.0, 46.0, 0.0]; var under := [I[0] + 2.0, I[2] - 2.0, I[1] + 2.0, I[3] - 2.0, 0.0]; var north := [-40.0, 42.0, -48.0, -20.0, 0.0]; var top := [I[0] + 1.5, I[2] - 1.5, I[1] + 1.5, I[3] - 1.5, C]; var table := [-15.0, 15.0, 31.0, 45.0, T]
	for i in 28:
		var j := (i * 11) % 28   # (their kinds mixed about the room, the round among the long)
		var where: Array = [south, top] if i < 8 else ([under, north] if i < 12 else ([north, south] if i < 16 else ([table, top] if i < 21 else [top, table])))
		KitchenFoes.put_in(put, at, "fruit", where, {"look": j}, 3.0, 0.75)

# ---------------- its mind ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var w := whole(e)
	if KitchenFoes.up(e): _air(t, e, dt); return
	KitchenFoes.ground(e, 0.0, 0.0, dt); k.wait = float(k.wait) - dt
	if not w: k.apart = float(k.apart) + dt
	if not e.alert:   # before it has seen you: a small hop now and then
		if float(k.wait) <= 0.0:
			k.wait = KitchenFoes.rng.randf_range(1.4, 4.2); k.turn = e.yaw + KitchenFoes.rng.randf_range(-1.4, 1.4); var back := (k.home as Vector3) - e.pos
			if Vector2(back.x, back.z).length() > 3.0: k.turn = atan2(back.x, back.z)
			var d := Vector2(sin(k.turn), cos(k.turn)); var on := KitchenFoes.safe(e, d, 0.8, 1.2); _hop(e, d, 0.38 if on else 0.0, 0.62)
		KitchenFoes.turn(e, float(k.get("turn", e.yaw)), 5.0, dt); return
	if KitchenFoes.doing(e, "ram"):
		KitchenFoes.turn(e, face_yaw, 7.0, dt)
		if KitchenFoes.due(e): _ram(t, e, dist, to)
		return
	var mate: Enemies.Foe = _mate(e)
	if mate != null and float(k.apart) > APART:   # to its other half
		var d := Vector2(mate.pos.x - e.pos.x, mate.pos.z - e.pos.z); KitchenFoes.turn(e, atan2(d.x, d.y), 9.0, dt)
		if float(k.wait) <= 0.0: _hop(e, d.normalized(), clampf(d.length() / 2.4, 0.2, 1.1)); k.wait = 0.08
		return
	KitchenFoes.turn(e, face_yaw, 6.0, dt)
	if KitchenFoes.resting(e): return
	var dy := t.player.pos.y - e.pos.y
	if dist < float(RAM.far) and absf(dy) < 1.7 and KitchenFoes.able(e):
		KitchenFoes.start(e, "ram", float(RAM.wind), "glint", e.pos + Vector3(0.0, float(k.cy), 0.0), 0.7); LivingFx.sfx_near("toy_k_squeak", e.pos, 0.6, 0.05, 1.25 if not w else 1.0); return
	if float(k.wait) > 0.0: return
	# a hop your way, a little to one side or the other; one that cannot come up to you keeps going round under you
	var way := KitchenFoes.way(e, to); var off := KitchenFoes.rng.randf_range(-0.32, 0.32)
	if dy > 2.0 and dist < 9.0: off = float(k.side) * 1.5
	elif bool(k.get("bumped", false)): k.side = -float(k.side); off = float(k.side) * KitchenFoes.rng.randf_range(0.8, 1.7)
	_hop(e, way.rotated(off), (0.75 + 0.25 * KitchenFoes.run(dist)) if dist > float(RAM.far) else 0.5); k.wait = KitchenFoes.rng.randf_range(0.06, 0.2)

static func _mate(e: Enemies.Foe) -> Enemies.Foe:
	var m: Enemies.Foe = e.k.with
	return m if m != null and m.alive and not whole(m) else null
## off it goes: along d, `far` of a full hop, `high` of its height
static func _hop(e: Enemies.Foe, d: Vector2, far := 1.0, high := 1.0) -> void:
	var sp := HOP.x * far * e.speed / 5.2; KitchenFoes.leap(e, Vector3(d.x * sp, HOP.y * high * (0.9 if whole(e) else 1.0), d.y * sp)); e.k.sq_v = 3.2
static func _ram(_t: ToyFoes, e: Enemies.Foe, dist: float, to: Vector2) -> void:
	var f := to / maxf(dist, 0.01); KitchenFoes.done(e, RAM.rest); e.k.ram = true
	KitchenFoes.leap(e, Vector3(f.x * RAM.sp, RAM.up, f.y * RAM.sp)); e.k.sq_v = 6.0; LivingFx.sfx_near("toy_k_boing", e.pos, 0.7, 0.05)
static func _air(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if bool(k.get("ram", false)) and KitchenFoes.reaches(e.pos + Vector3(0.0, 0.2, 0.0), e.R + 0.35, 1.4):
		var v: Vector3 = k.v; k.ram = false
		if KitchenFoes.hit_you(e, float(RAM.dmg) * (1.0 if whole(e) else 0.55), e.pos, RAM.kb):   # (slipped: it flies on past you)
			KitchenFoes.note("ram"); LivingFx.sfx_near("toy_k_bonk", e.pos, 0.9); k.v = Vector3(-v.x * 0.45, 4.5, -v.z * 0.45); k.sq_v = -7.0
	if KitchenFoes.flight(e, dt, HOP_G, 0.35): k.ram = false; k.sq_v = -4.6; LivingFx.sfx_near("toy_k_hop", e.pos, 0.32, 0.06, KitchenFoes.fx_rng.randf_range(0.9, 1.15) * (1.0 if whole(e) else 1.3))
static func landed(_t: ToyFoes, e: Enemies.Foe) -> void: e.k.ram = false; e.k.sq_v = -8.0   # (let go of by a saucer, down again)
static func stunned(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	if KitchenFoes.up(e): _air(t, e, dt)
	else: KitchenFoes.ground(e, 0.0, 0.0, dt)
	if not whole(e): e.k.apart = float(e.k.apart) + dt

# ---------------- hit ----------------
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, _weak: bool, _part: Dictionary, cause: String) -> float:
	if cause == "ruler": return maxf(dmg, e.hp + 1.0)   # (one cut goes through it, whole or half)
	if not whole(e) or dmg < e.hp: return dmg
	var over := dmg - e.hp
	if over >= half_hp(): return dmg
	var cr = KitchenFoes.tf.en.crew
	if cr != null and cr.lives and cr.there > dmg - half_hp() * 0.5: return dmg   # (협동: a blow told of, by which it lost its health there and did not come apart: one of ours met it on its way. The two together break it whole, on every copy; till 1.115.0 it came apart by it on both, and nobody made its other half)
	_split(e, half_hp() - over, at, dir); return -1.0
## (협동: as much more as there are more of us, as the whole of it)
static func half_hp() -> float: return HALF_HP * (KitchenFoes.tf.en.crew.more if KitchenFoes.tf.en.crew != null else 1.0)
## it comes apart: this one goes on as its left half, its right is made at the frame's end (room), each thrown its own way
static func _split(e: Enemies.Foe, hp: float, at: Vector3, dir: Vector3) -> void:
	var k := e.k; var r: int = k.r; var out := Vector3(cos(e.yaw), 0.0, -sin(e.yaw)); var d := Vector3(dir.x, 0.0, dir.z) * 1.6; KitchenFoes.cancel(e)
	KitchenFoes.note("split"); LivingFx.sfx("toy_k_rip", 0.9, e.pos)
	var b := KitchenFoes.tf.brk; var mid := e.pos + Vector3(0.0, float(k.cy), 0.0)
	KitchenBreak.burst(b, mid, Color(FruitArt.look(k.l).juice), 9, 3.4, 0.06); KitchenBreak.burst(b, mid, Color(FruitArt.look(r).juice), 9, 3.4, 0.06); KitchenBreak.burst(b, mid, Color("f4f2ea"), 6, 2.2, 0.03, 5.0, 1.0)
	KitchenBreak.knock("plastic", at)
	var cr = KitchenFoes.tf.en.crew
	if cr != null: cr.own.split(e, hp)   # (협동: on every copy; its other half is made by the one that dealt it, CrewKitchen)
	if cr == null or not cr.applying: _queue.push_back({"look": r, "half": 1, "hp": hp, "p": e.pos + out * 0.3, "yaw": e.yaw, "v": out * 3.6 + d + Vector3(0.0, 5.0, 0.0), "of": e, "mul": e.dmg_mul, "name": e.name, "burn": e.burn_t})
	k.r = -1; e.hp = hp; e.max_hp = half_hp(); _dress(e); _loose(e); KitchenFoes.leap(e, -out * 3.6 + d + Vector3(0.0, 5.0, 0.0))
static func _loose(e: Enemies.Foe) -> void:
	var k := e.k; k.apart = 0.0; k.with = null; k.stun = DIZZY; k.wait = 0.0; k.sq_v = 7.0; k.ram = false; e.alert = true; e.awake = true; e.react = 0.0
static func stuff(e: Enemies.Foe, _part: Dictionary) -> Array:
	var i: int = int(e.k.l) if int(e.k.l) >= 0 else int(e.k.r); return ["plastic", Color(FruitArt.RIM[FruitArt.look(i).id][0])]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, _dir: Vector3, _weak: bool, _dmg: float) -> void: e.k.sq_v = float(e.k.get("sq_v", 0.0)) - 2.6

# ---------------- the room's: halves made, halves found, halves stuck together ----------------
static func room(t: ToyFoes, dt: float) -> void:
	for q: Dictionary in _queue:
		var e := t.en.spawn("fruit", (q.p as Vector3).x, (q.p as Vector3).z, {"look": q.look, "half": q.half, "hp": q.hp, "y": (q.p as Vector3).y, "yaw": q.yaw, "dmgMul": q.mul, "name": q.name})
		e.max_hp = half_hp(); e.hp = float(q.hp); e.k.home = e.pos; _loose(e); KitchenFoes.leap(e, q.v); e.burn_t = q.burn; e.g.visible = true
		var o: Enemies.Foe = q.of; e.k.mate = int(o.k.id); o.k.mate = int(e.k.id)
	_queue.clear(); _pair_t -= dt
	if _pair_t > 0.0: return
	_pair_t = 0.15; var L: Array = []; var R: Array = []
	for e in t.en.list:
		if e.type != "fruit" or not e.alive or whole(e): continue
		if float(e.k.apart) < APART * 0.8 or e.k.has("held") or e.k.has("fall"): continue
		if _mate(e) == null: e.k.with = null; (L if int(e.k.l) >= 0 else R).push_back(e)
		elif _touching(e, e.k.with) and (t.en.crew == null or t.en.crew.host):
			if t.en.crew != null: t.en.crew.own.joined(e, e.k.with)
			_join(t, e, e.k.with); return
	for own in 2:   # each to its own other half first, then to the nearest that fits
		for a: Enemies.Foe in L:
			if a.k.with != null: continue
			var best: Enemies.Foe = null; var bd := 34.0
			for b: Enemies.Foe in R:
				if b.k.with != null or (own == 0 and int(a.k.mate) != int(b.k.id)) or absf(a.pos.y - b.pos.y) > 2.5: continue
				var d := a.pos.distance_to(b.pos)
				if d < bd: bd = d; best = b
			if best != null: a.k.with = best; best.k.with = a
static func _touching(a: Enemies.Foe, b: Enemies.Foe) -> bool:
	return a.pos.distance_to(b.pos) < 1.3 and float(a.k.apart) > APART and float(b.k.apart) > APART and float(a.k.stun) <= 0.0 and float(b.k.stun) <= 0.0
## stuck together: the one goes on whole, the other is gone from the list without having fallen (Enemies.vanish)
static func _join(t: ToyFoes, a: Enemies.Foe, b: Enemies.Foe) -> void:
	var k := a.k; joins += 1; KitchenFoes.note("join")
	if int(k.l) >= 0: k.r = b.k.r
	else: k.l = b.k.l
	if int(k.l) != int(k.r): mixed += 1; KitchenFoes.note("mixed")
	a.pos = (a.pos + b.pos) * 0.5 + Vector3(0.0, 0.05, 0.0); a.max_hp = HP * half_hp() / HALF_HP; a.hp = JOINED * half_hp() / HALF_HP; a.burn_t = 0.0; k.with = null; k.apart = 0.0; b.g.visible = false; t.en.vanish(b)
	_dress(a); KitchenFoes.leap(a, Vector3(0.0, 4.2, 0.0)); k.sq_v = -9.0; k.wait = 0.5; KitchenFoes.done(a, 0.7); LivingFx.sfx_near("toy_k_stick", a.pos, 1.0)
	for i in 8: var an := TAU * i / 8.0; KitchenHaze.puff(a.pos + Vector3(cos(an) * 0.4, 0.55, sin(an) * 0.4), Vector3(cos(an) * 2.4, 0.4, sin(an) * 2.4), 0.45, 0.15, 0.55, Color(1.0, 0.98, 0.9, 0.45))

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var root: Node3D = k.root; var body: Node3D = k.bod; var w := whole(e)
	var rest := 0.0; var tip := 0.0; var roll := 0.0
	if KitchenFoes.doing(e, "ram"): var u := KitchenFoes.wound(e); rest = -0.34 * smoothstep(0.0, 0.7, u); tip = -0.3 * u
	elif KitchenFoes.up(e): var v: Vector3 = k.v; tip = clampf(v.y * 0.05, -0.3, 0.3) * (-1.0) + (0.45 if bool(k.get("ram", false)) else 0.0)
	else: rest = 0.02 * sin(float(k.t) * 3.0 + float(k.ph))
	if not w: roll = (-0.22 if int(k.l) >= 0 else 0.22) + 0.1 * sin(float(k.t) * 5.0)
	if float(k.stun) > 0.0: roll += 0.35 * sin(float(k.t) * 13.0); tip += 0.12 * cos(float(k.t) * 11.0)
	var sq := clampf(spring(k, "sq", rest, 26.0, 0.34, dt), -0.5, 0.5); k.tip = lerpf(float(k.tip), tip, 1.0 - exp(-dt * 16.0))
	root.scale = Vector3(1.0 - sq * 0.55, 1.0 + sq, 1.0 - sq * 0.55); body.position.y = float(k.cy); body.rotation = Vector3(float(k.tip), 0.0, roll)

# ---------------- broken ----------------
## its halves counted as they are broken: the hundred is of fruit, so every second half is one of them, the first is not
static func gone(_t: ToyFoes, e: Enemies.Foe) -> void:
	if whole(e): halves += 2; return
	halves += 1; e.extra = halves % 2 == 1
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var out := Vector3(cos(e.yaw), 0.0, -sin(e.yaw)); var mid := e.pos + Vector3(0.0, float(k.cy), 0.0); var cut := b.tf.en.cause == "ruler"
	for s in 2:
		var i: int = int(k.l) if s == 0 else int(k.r)
		if i < 0: continue
		var side := out * (-1.0 if s == 0 else 1.0)
		KitchenBreak.burst(b, mid + side * 0.2, Color(FruitArt.look(i).juice), 12, 4.0, 0.07)
		KitchenBreak.piece(b, k.hl if s == 0 else k.hr, side * b.rnd(2.0, 3.4) + (d * b.rnd(0.6, 1.4) if cut else d * b.rnd(2.0, 4.0)) + Vector3(0.0, b.rnd(3.2, 5.0), 0.0), KitchenBreak.spin(b, 6.0 if cut else 10.0), "plastic")
	LivingFx.sfx_near("toy_k_slice" if cut else "toy_k_splat", mid, 0.9, 0.04)
