class_name LivingShots
extends RefCounted
## The living room's toys' shots (1.90.0, the owner's guide 6.7, 6.8, 6.10, 6.11): a nutcracker's cork on its string, a
## marionette's juggling balls, a bubble frog's small bubbles and the matryoshka's painted wooden flowers. None is a bullet you
## cannot see: each flies slow enough to watch and to step out of. Each is a mesh made once and kept in a pool (none made or
## freed in a fight); each hits you once, is stopped by the room's walls and furniture (Phys.raycast_static from where it was
## to where it is: never through a thin board, the skill's 11), and all of them go with the fight (clear)

const CORK := {"speed": 28.0, "range": 18.0, "dmg": 18.0, "back": 0.25, "r": 0.16}   # out to 18 m and yanked back over 0.25 s
const BALL := {"dmg": 18.0, "r": 0.3, "g": 16.0, "life": 5.0}
const BUBBLE := {"dmg": 6.0, "r": 0.24, "life": 4.5, "rise": 0.45}
const FLOWER := {"dmg": 20.0, "r": 0.5, "speed": 12.0, "out": 18.0}
const MAX := 120                  # in the air at once at most (past it a new one is not thrown)
const BALL_COLS := ["e63946", "f4c430", "2a9d8f"]   # the juggling balls' three (red, yellow, teal), each with a white seam
const STRING_C := "efe6d2"

static var list: Array = []       # each {k (kind), n (its mesh), p, v, t, from (the Foe), dmg, ...}
static var root: Node3D = null
static var _pool := {}
static var _ids := 0

## a new fight: none in the air (their meshes go with the room's nodes)
static func clear() -> void:
	for s: Dictionary in list:
		if is_instance_valid(s.n): (s.n as Node3D).queue_free()
		if s.has("str") and is_instance_valid(s.str): (s.str as Node3D).queue_free()
	list.clear(); _pool.clear(); _ids = 0
	if root != null and is_instance_valid(root): root.queue_free()
	root = null

static func _root() -> Node3D:
	if root == null or not is_instance_valid(root):
		root = Node3D.new(); root.name = "LivingShots"; LivingFoes.tf.en.add_child(root); _pool.clear()
	return root

## every shot's mesh and material made now, and a few of each kind ready (behind the loading card)
static func warm() -> void:
	var r := _root()
	for key: String in ["cork", "string", "bubble", "flower", "ball0", "ball1", "ball2"]:
		var made: Array = []
		for i in (16 if key == "bubble" else 6): made.push_back(_take(key))
		for n: MeshInstance3D in made: _give(key, n)
	r.visible = true
	film_warm()

static func film_warm() -> void: LivingFx.film_mat()

# ---------------- the meshes ----------------
static func _mesh(key: String) -> Mesh:
	match key:
		"cork": return KeepsakeArt.mesh("shot_cork", _cork_mesh, 1)
		"string": return KeepsakeArt.mesh("shot_string", _string_mesh, 1)
		"bubble": return KeepsakeArt.mesh("shot_bubble", _bubble_mesh, 0)
		"flower": return KeepsakeArt.mesh("shot_flower", _flower_mesh, 1)
		"ball0": return KeepsakeArt.mesh("shot_ball0", func(k: ArtKit) -> void: _ball_mesh(k, BALL_COLS[0]), 1)
		"ball1": return KeepsakeArt.mesh("shot_ball1", func(k: ArtKit) -> void: _ball_mesh(k, BALL_COLS[1]), 1)
		"ball2": return KeepsakeArt.mesh("shot_ball2", func(k: ArtKit) -> void: _ball_mesh(k, BALL_COLS[2]), 1)
	return null

## a cork: tan, tapering to its nose (+z), a dark ring where it sits in the barrel, the string's eye at its back
static func _cork_mesh(k: ArtKit) -> void:
	k.at(Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0))
	k.paint("c9a26b", 0.0, 0.92, ArtKit.WORN).lathe(PackedVector2Array([Vector2(0.0, -0.11), Vector2(0.085, -0.11), Vector2(0.1, -0.06), Vector2(0.118, 0.1), Vector2(0.11, 0.12), Vector2(0.0, 0.125)]), 12, 0.0, TAU, true, false)
	k.paint("6b4a2b", 0.0, 0.8).torus(0.112, 0.012, 12, 4)
	k.pop()
	k.paint("8a8070", 0.6, 0.4).torus(0.025, 0.008, 8, 4)
## the string: a white cord a metre long up +y (scaled to its length each frame)
static func _string_mesh(k: ArtKit) -> void:
	k.paint(STRING_C, 0.0, 0.9, ArtKit.CLOTH).cyl(0.011, 0.011, 1.0, 5, false, true)
## a juggling ball: a painted wooden ball with a white seam round it and a second across
static func _ball_mesh(k: ArtKit, col: String) -> void:
	k.paint(col, 0.0, 0.32).ball(Vector3.ZERO, Vector3.ONE * BALL.r, 16, 10)
	k.paint("f4f1e8", 0.0, 0.35).torus(BALL.r * 1.005, 0.028, 18, 4)
	k.at(Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0)); k.paint("f4f1e8", 0.0, 0.35).torus(BALL.r * 1.005, 0.028, 18, 4); k.pop()
## a bubble: a ball the film's shader draws (bright at its rim, clear in its middle)
static func _bubble_mesh(k: ArtKit) -> void:
	k.paint("ffffff", 0.0, 0.1).ball(Vector3.ZERO, Vector3.ONE * BUBBLE.r, 16, 10)
## a painted wooden flower, flat (it spins about its y as it flies): six red petals tipped in white, a gold heart, two leaves
static func _flower_mesh(k: ArtKit) -> void:
	for i in 6:
		var a := TAU * i / 6.0
		k.at(Vector3(cos(a) * 0.27, 0.0, sin(a) * 0.27), Vector3(0.0, -a, 0.0))
		k.paint("c0242c", 0.0, 0.38, ArtKit.WOOD).ball(Vector3.ZERO, Vector3(0.21, 0.045, 0.12), 12, 6)
		k.paint("f4f1e8", 0.0, 0.4).ball(Vector3(0.14, 0.012, 0.0), Vector3(0.06, 0.04, 0.05), 8, 4)
		k.pop()
	k.paint("e0b040", 0.2, 0.3).ball(Vector3(0.0, 0.015, 0.0), Vector3(0.13, 0.07, 0.13), 14, 7)
	k.paint("a0521d", 0.0, 0.5).ball(Vector3(0.0, 0.07, 0.0), Vector3(0.06, 0.03, 0.06), 10, 5)
	for i in 2:
		var a := PI * 0.5 + PI * i + 0.5
		k.at(Vector3(cos(a) * 0.46, -0.01, sin(a) * 0.46), Vector3(0.0, -a, 0.0))
		k.paint("3e8a3a", 0.0, 0.45).ball(Vector3.ZERO, Vector3(0.16, 0.03, 0.07), 10, 5)
		k.pop()

static func _take(key: String) -> MeshInstance3D:
	var p: Array = _pool.get(key, [])
	var n: MeshInstance3D
	if not p.is_empty(): n = p.pop_back()
	else:
		n = MeshInstance3D.new(); n.mesh = _mesh(key); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.material_override = LivingFx.film_mat() if key == "bubble" else KeepsakeArt.mat()
		_root().add_child(n)
	n.visible = true; n.scale = Vector3.ONE
	return n
static func _give(key: String, n: MeshInstance3D) -> void:
	if not is_instance_valid(n): return
	n.visible = false
	if not _pool.has(key): _pool[key] = []
	(_pool[key] as Array).push_back(n)

# ---------------- thrown ----------------
## a shot of `kind` (cork, ball, bubble, flower) from `from` (the toy that throws it) at `at`, flying at `vel`. opts: dmg,
## range (a cork's: how far out before its string yanks it home), col (a ball's: 0, 1 or 2), curve (a flower's turn,
## radians a second), home (where a flower comes back to)
static func fire(kind: String, from: Enemies.Foe, at: Vector3, vel: Vector3, opts := {}) -> Dictionary:
	if list.size() >= MAX: return {}
	_ids += 1
	var s := {"k": kind, "p": at, "v": vel, "t": 0.0, "from": from, "id": _ids, "o": at, "done": false}
	match kind:
		"cork":
			s.key = "cork"; s.dmg = float(opts.get("dmg", CORK.dmg)); s.back = false; s.str = _take("string"); s.bt = 0.0
			s.range = float(opts.get("range", CORK.range))
		"ball":
			s.key = "ball%d" % clampi(int(opts.get("col", 0)), 0, 2); s.dmg = float(opts.get("dmg", BALL.dmg)); s.bounces = 0
		"bubble":
			s.key = "bubble"; s.dmg = float(opts.get("dmg", BUBBLE.dmg)); s.ph = LivingFoes.rng.randf_range(0.0, TAU)   # (its wobble moves it, its life and size
			s.life = BUBBLE.life * LivingFoes.rng.randf_range(0.8, 1.15); s.sz = LivingFoes.rng.randf_range(0.85, 1.2)   # decide whether it reaches you: the game's numbers, L-33)
		"flower":
			s.key = "flower"; s.dmg = float(opts.get("dmg", FLOWER.dmg)); s.curve = float(opts.get("curve", 0.6)); s.hit = false
			s.out_t = FLOWER.out / maxf(vel.length(), 1.0); s.home = opts.get("home", at); s.spin = LivingFoes.fx_rng.randf_range(0.0, TAU)
	s.n = _take(str(s.key)); (s.n as Node3D).position = at
	list.push_back(s)
	_place(s)
	return s

## the shots a toy has out are let go (it is broken): a flower falls where it is, a cork drops on its string
static func drop(e: Enemies.Foe) -> void:
	for s: Dictionary in list:
		if s.from == e: s.from = null

## whether `from` has a shot of `kind` in the air
static func out(e: Enemies.Foe, kind := "") -> int:
	var n := 0
	for s: Dictionary in list:
		if s.from == e and (kind == "" or str(s.k) == kind): n += 1
	return n

# ---------------- each frame ----------------
static func tick(t: ToyFoes, dt: float) -> void:
	var halt: Whisper = t.en.whisper if t != null and t.en.whisper != null and t.en.whisper.halts() else null
	for i in range(list.size() - 1, -1, -1):
		var s: Dictionary = list[i]
		if halt != null: s.p = halt.still(s, s.p, s.v, dt); _place(s); continue   # (시간정지, 1.107.0)
		s.t = float(s.t) + dt
		var over := false
		match str(s.k):
			"cork": over = _cork(s, dt)
			"ball": over = _ball(s, dt)
			"bubble": over = _bubble(s, dt)
			"flower": over = _flower(s, dt)
		if over:
			_give(str(s.key), s.n)
			if s.has("str"): _give("string", s.str)
			list.remove_at(i)
		else: _place(s)

## the cork: straight out at 28 m/s; a wall, you, or 18 m from the muzzle (the mantel's: 30), and the string yanks it home
static func _cork(s: Dictionary, dt: float) -> bool:
	var e: Enemies.Foe = s.from
	var mz: Vector3 = LivingFoes.world_of(e, e.muzzle) if e != null else s.o
	if e == null:   # (its gun fell: the cork drops on its string and is gone)
		s.v = (s.v as Vector3) * exp(-dt * 3.0) + Vector3(0.0, -14.0 * dt, 0.0); s.p = (s.p as Vector3) + (s.v as Vector3) * dt
		return float(s.t) > 0.9
	if not bool(s.back):
		var p0: Vector3 = s.p; var p1: Vector3 = p0 + (s.v as Vector3) * dt
		if _wall(p0, p1, CORK.r):
			s.p = p0 + (p1 - p0).normalized() * maxf(Phys.rh_t - CORK.r, 0.0); _yank(s, true)
		elif not s.has("past") and _turret(p0, p1, CORK.r, float(s.dmg) * e.dmg_mul): s.p = p1; _yank(s, true)
		elif not s.has("past") and _on_you(p1, CORK.r):
			s.p = p1
			if LivingFoes.hit_you(e, float(s.dmg), mz, 2.0): _yank(s, false)
			else: s.past = true   # (slipped: it goes on past you to the end of its string, as a ball, a bubble and a flower do)
		else:
			s.p = p1
			if (p1 - (s.o as Vector3)).length() >= float(s.get("range", CORK.range)): _yank(s, false)
		return false
	s.bt = float(s.bt) + dt; var u := clampf(float(s.bt) / CORK.back, 0.0, 1.0)
	s.p = (s.pb as Vector3).lerp(mz, u * u)
	return u >= 1.0
static func _yank(s: Dictionary, thunk: bool) -> void:
	s.back = true; s.bt = 0.0; s.pb = s.p
	if thunk: LivingFx.sfx("toy_lv_hit_wood", 0.35, s.p, 1.6)
	LivingFx.sfx("toy_nut_string_yank", 0.6, s.p)

## a juggling ball: lobbed in an arc, it bounces once or twice and rolls to a stop (and hits you once)
static func _ball(s: Dictionary, dt: float) -> bool:
	var v: Vector3 = s.v; var p0: Vector3 = s.p
	v.y -= BALL.g * dt
	var p1 := p0 + v * dt
	var h := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	if h.length() > 1e-5 and Phys.raycast_static(Vector3(p0.x, p0.y, p0.z), h.normalized(), h.length() + BALL.r):
		var nrm := Phys.rh_n; v = v - 2.0 * v.dot(nrm) * nrm; v.x *= 0.55; v.z *= 0.55; p1 = Vector3(p0.x, p1.y, p0.z)
		LivingFx.sfx("toy_mar_juggle", 0.4, p0, 0.8)
	var gy := Phys.ground_at(p1.x, p0.y + 0.2, p1.z, 0.1)
	if p1.y - BALL.r <= gy and v.y <= 0.0:
		p1.y = gy + BALL.r
		if v.y < -3.0:
			v.y = -v.y * 0.42; v.x *= 0.8; v.z *= 0.8; s.bounces = int(s.bounces) + 1
			LivingFx.sfx("toy_mar_juggle", clampf(0.25 + absf(v.y) * 0.06, 0.25, 0.7), p1, 0.9)
		else:
			v.y = 0.0; var slow := exp(-dt * 1.6); v.x *= slow; v.z *= slow
	s.v = v; s.p = p1
	if not s.has("hit") and s.from != null and _turret(p0, p1, BALL.r, float(s.dmg) * (s.from as Enemies.Foe).dmg_mul):
		s.hit = true; LivingFx.sfx("toy_mar_clack", 0.6, p0); s.p = p0; s.v = Vector3(-v.x * 0.3, absf(v.y) * 0.3 + 1.5, -v.z * 0.3)
	if not s.has("hit") and _on_you(p1, BALL.r) and s.from != null:
		s.hit = true
		if LivingFoes.hit_you(s.from, float(s.dmg), p0, 3.0):
			LivingFx.sfx("toy_mar_clack", 0.6, p1); s.v = Vector3(-v.x * 0.3, absf(v.y) * 0.3 + 1.5, -v.z * 0.3)
	var hs := Vector2(v.x, v.z).length()
	if hs > 0.01: (s.n as Node3D).rotate(Vector3(v.z, 0.0, -v.x).normalized(), hs / BALL.r * dt)
	return float(s.t) > BALL.life or (int(s.bounces) > 0 and hs < 0.35 and absf(v.y) < 0.01)

## a small bubble: slow, slowing, rising a little and wobbling; it pops on a wall, on you, or in its time
static func _bubble(s: Dictionary, dt: float) -> bool:
	var v: Vector3 = s.v; v.x *= exp(-dt * 0.7); v.z *= exp(-dt * 0.7); v.y += (BUBBLE.rise - v.y) * (1.0 - exp(-dt * 1.2))
	var t := float(s.t); var ph := float(s.ph)
	var wob := Vector3(sin(t * 2.3 + ph), 0.0, cos(t * 1.9 + ph * 1.3)) * 0.6
	var p0: Vector3 = s.p; var p1 := p0 + (v + wob) * dt
	s.v = v
	if _wall(p0, p1, BUBBLE.r * 0.5) or t > float(s.life) or _turret(p0, p1, BUBBLE.r, float(s.dmg)): _pop(p0); return true
	s.p = p1
	if not s.has("past") and _on_you(p1, BUBBLE.r * float(s.sz)):
		if s.from == null or LivingFoes.hit_you(s.from, float(s.dmg), p0, 0.0): _pop(p1); return true
		s.past = true
	return false
static func _pop(at: Vector3) -> void:
	LivingFx.sfx("toy_bub_pop", 0.45, at)
	var b: ToyBreak = LivingFoes.tf.brk if LivingFoes.tf != null else null
	if b != null and b._made < ToyBreak.BURST:
		for i in 5: b.bit(at, Color(0.8, 0.92, 1.0, 0.7), b.rnd(0.25, 0.45), Vector3(b.rnd(-1.6, 1.6), b.rnd(-0.6, 1.6), b.rnd(-1.6, 1.6)), 0.025, 0.012, 6.0, true)

## a flower: out on a curve, then back to whoever threw it; it hits you once on its way out or back
static func _flower(s: Dictionary, dt: float) -> bool:
	var e: Enemies.Foe = s.from; var v: Vector3 = s.v; var p0: Vector3 = s.p
	if e == null:   # (she is broken: it drops to the floor and is gone)
		v *= exp(-dt * 1.2); v.y -= 14.0 * dt; s.v = v; s.p = p0 + v * dt
		return Phys.ground_at(p0.x, p0.y + 0.2, p0.z, 0.1) >= p0.y - 0.1 or float(s.t) > 4.0
	var t := float(s.t)
	if t < float(s.out_t): v = v.rotated(Vector3.UP, float(s.curve) * dt)
	else:
		var home: Vector3 = e.pos + Vector3(0.0, e.H * 0.6, 0.0); var to := home - p0
		if to.length() < 1.5 or t > float(s.out_t) * 2.0 + 4.0: return true
		v = v.lerp(to.normalized() * FLOWER.speed * 1.15, 1.0 - exp(-dt * 2.6))
	var p1 := p0 + v * dt
	if _wall(p0, p1, FLOWER.r * 0.6) and Phys.rh_n != Vector3.ZERO:   # (no side of it: thrown from within a piece of furniture she stood against, it flies on out of it; it hung there spinning)
		v = v.bounce(Phys.rh_n) * 0.8; p1 = p0; s.t = maxf(t, float(s.out_t)); LivingFx.sfx("toy_lv_hit_lacquer", 0.4, p0, 1.3)
	s.v = v; s.p = p1
	if not bool(s.hit) and _turret(p0, p1, FLOWER.r, float(s.dmg) * e.dmg_mul): s.hit = true; s.t = maxf(t, float(s.out_t))
	if not bool(s.hit) and _on_you(p1, FLOWER.r):
		s.hit = true
		if LivingFoes.hit_you(e, float(s.dmg), p0, 3.0): s.t = maxf(t, float(s.out_t))
	s.spin = float(s.spin) + dt * 16.0
	return false

## each shot's mesh where it is now (a cork nose first and its string from the muzzle; a flower spinning flat; a bubble
## breathing)
static func _place(s: Dictionary) -> void:
	var n: Node3D = s.n; var p: Vector3 = s.p
	match str(s.k):
		"cork":
			var v: Vector3 = s.v if not bool(s.get("back", false)) else ((s.o as Vector3) - p)
			n.transform = Transform3D(_face(v), p)
			var e: Enemies.Foe = s.from; var a: Vector3 = LivingFoes.world_of(e, e.muzzle) if e != null else p + Vector3(0.0, 0.6, 0.0)
			_span(s.str, a, p)
		"ball": n.position = p
		"bubble":
			var t := float(s.t); var q := 1.0 + 0.07 * sin(t * 9.0 + float(s.ph)); var sz := float(s.sz)
			n.transform = Transform3D(Basis.from_scale(Vector3(q, 1.0 / q, q) * sz), p)
		"flower": n.transform = Transform3D(Basis(Vector3.UP, float(s.spin)).rotated(Vector3.RIGHT, 0.18), p)

## a basis whose +z looks along d
static func _face(d: Vector3) -> Basis:
	var l := d.length()
	if l < 1e-5: return Basis.IDENTITY
	var z := d / l; var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	var x := up.cross(z).normalized(); return Basis(x, z.cross(x), z)
## a string's mesh from a to b
static func _span(n: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a; var l := d.length()
	if l < 0.01: n.visible = false; return
	n.visible = true
	var y := d / l; var ref := Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT
	var x := ref.cross(y).normalized(); var z := x.cross(y)
	n.transform = Transform3D(Basis(x, y * l, z), a)

## whether a shot at p (of radius r) is on you: within your width on the floor plan and within your height
static func _on_you(p: Vector3, r: float) -> bool:
	var pl: Player = LivingFoes.tf.player if LivingFoes.tf != null else null
	if pl == null or pl.hp <= 0.0: return false
	return Vector2(p.x - pl.pos.x, p.z - pl.pos.z).length() < r + Player.R and p.y > pl.pos.y - r and p.y < pl.pos.y + Player.HEIGHT + r
## whether a shot going from a to b strikes your giant turret's pillar (1.102.0, Enemies.tower): then dmg is done to that
static func _turret(a: Vector3, b: Vector3, r: float, dmg: float) -> bool:
	var tw: RuneTower.Body = LivingFoes.tf.en.tower if LivingFoes.tf != null else null
	var d := b - a; var l := d.length()
	if tw == null or l < 1e-6: return false
	var u := tw.ray(a, d / l, l, r * 0.5)
	if u < 0.0: return false
	tw.hurt(dmg, a + d / l * u, a); return true
## whether the room stops a shot going from a to b (Phys.rh_t, rh_n: where, and which way the face looks)
static func _wall(a: Vector3, b: Vector3, r: float) -> bool:
	var d := b - a; var l := d.length()
	if l < 1e-6: return false
	return Phys.raycast_static(a, d / l, l + r)
