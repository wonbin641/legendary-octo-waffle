class_name KitchenShots
extends RefCounted
## The kitchen's toys' shots (다음 버전): a candy dispenser's candies, a saucer's peas, the word 불's fireballs, the cooker's rice
## balls, what a jelly bear spits back and the drops a dipping bird splashes. As the living room's (LivingShots): each flies
## slow enough to watch and to step out of, is a mesh made once and kept in a pool (none made or freed in a fight), hits you
## once, is stopped by the room's walls and furniture, and goes with the fight

## how each kind flies and hits: r its radius, g how it falls, life, dmg, kb how hard it throws you back; opts of fire() win
const KINDS := {
	"candy": {"r": 0.13, "g": 2.0, "life": 2.4, "dmg": 6.0, "kb": 0.0},
	"pea": {"r": 0.17, "g": 0.0, "life": 3.2, "dmg": 7.0, "kb": 0.0},
	"fireball": {"r": 0.42, "g": 1.5, "life": 4.5, "dmg": 15.0, "kb": 2.5},
	"rice": {"r": 0.5, "g": 15.0, "life": 6.0, "dmg": 18.0, "kb": 3.5},
	"back": {"r": 0.13, "g": 1.0, "life": 2.6, "dmg": 6.0, "kb": 0.0},
	"drop": {"r": 0.22, "g": 13.0, "life": 4.0, "dmg": 8.0, "kb": 0.0},
	"jet": {"r": 0.3, "g": 1.5, "life": 1.6, "dmg": 3.0, "kb": 0.0},   # (the word 물: a drop of its jet)
}
const MAX := 140                  # in the air at once at most (past it a new one is not thrown)
const CANDY := ["ff7fb2", "ffd545", "84dba0", "8cc4ff", "ffa264", "c9a0ff"]   # the candies' six colours: strawberry, lemon, melon, soda, orange, grape

static var list: Array = []       # each {k (kind), key, n (its mesh), p, v, t, from (the Foe or null), dmg, r, g, life, kb, ...}
static var root: Node3D = null
static var _pool := {}

static func clear() -> void:
	for s: Dictionary in list:
		if is_instance_valid(s.n): (s.n as Node3D).queue_free()
	list.clear(); _pool.clear()
	if root != null and is_instance_valid(root): root.queue_free()
	root = null
static func _root() -> Node3D:
	if root == null or not is_instance_valid(root):
		root = Node3D.new(); root.name = "KitchenShots"; KitchenFoes.tf.en.add_child(root); _pool.clear()
	return root
## every shot's mesh and material made now, and a few of each kind ready (behind the loading card)
static func warm() -> void:
	for key: String in ["candy0", "candy1", "candy2", "candy3", "candy4", "candy5", "pea", "fireball", "rice", "back", "drop", "jet"]:
		var made: Array = []
		for i in ({"jet": 34, "back": 14, "drop": 14, "pea": 12, "rice": 10}.get(key, 6)): made.push_back(_take(key))
		for n: MeshInstance3D in made: _give(key, n)

# ---------------- the meshes ----------------
static var _fire_m: ShaderMaterial = null
## the fireball's own paint: its group 0 glows by its vertices' `lit`
static func fire_mat() -> ShaderMaterial:
	if _fire_m == null: _fire_m = RaceArt.mat(false, {1: [Color("ff7a1e"), 2.6], 2: [Color("ffd23c"), 3.4]})
	return _fire_m
static func _mesh(key: String) -> Mesh:
	match key:
		"pea": return KeepsakeArt.mesh("kk_shot_pea", _pea, 1)
		"fireball": return KeepsakeArt.mesh("kk_shot_fire", _fireball, 1)
		"rice": return KeepsakeArt.mesh("kk_shot_rice", _rice, 0)
		"back": return KeepsakeArt.mesh("kk_shot_back", _back, 1)
		"drop", "jet": return KeepsakeArt.mesh("kk_shot_drop", _drop, 1)
	var i := clampi(int(key.substr(5)), 0, CANDY.size() - 1)
	return KeepsakeArt.mesh("kk_shot_candy%d" % i, func(k: ArtKit) -> void: _candy(k, CANDY[i]), 1)
## a candy: a little pressed-sugar brick with rounded edges, a dip along its top and bottom (its long side along its flight)
static func _candy(k: ArtKit, col: String) -> void:
	k.paint(col, 0.0, 0.62).rbox(Vector3(0.2, 0.11, 0.3), Vector3.ZERO, 0.028, 2)
	k.paint(Color(col).darkened(0.12), 0.0, 0.7).rbox(Vector3(0.1, 0.118, 0.19), Vector3.ZERO, 0.02, 1)
static func _pea(k: ArtKit) -> void:
	k.paint("7cc243", 0.0, 0.3).ball(Vector3.ZERO, Vector3.ONE * 0.17, 12, 8)
	k.paint("a9dd6c", 0.0, 0.25).ball(Vector3(0.05, 0.07, 0.07), Vector3.ONE * 0.09, 8, 5)
## a ball of fire: a bright core, tongues trailing back from it (its flight along +z)
static func _fireball(k: ArtKit) -> void:
	k.paint("ffd23c", 0.0, 0.5, ArtKit.PLAIN, 2, 1.0).ball(Vector3(0.0, 0.0, 0.06), Vector3(0.24, 0.24, 0.26), 12, 8)
	k.paint("ff8a1e", 0.0, 0.5, ArtKit.PLAIN, 1, 1.0).ball(Vector3.ZERO, Vector3(0.36, 0.34, 0.36), 12, 8)
	for i in 6:
		var a := TAU * i / 6.0; var o := Vector3(cos(a) * 0.2, sin(a) * 0.2, -0.12)
		k.paint("ff5a14", 0.0, 0.5, ArtKit.PLAIN, 1, 0.8).tube(PackedVector3Array([o, o * Vector3(1.05, 1.05, 1.0) + Vector3(0.0, 0.03, -0.24), o * Vector3(0.6, 0.6, 1.0) + Vector3(0.0, 0.08, -0.52)]), [0.15, 0.1, 0.012], 6)
## a rice ball: a rounded triangle of rice with a strip of dried laver round its foot
static func _rice(k: ArtKit) -> void:
	var tri := PackedVector2Array()
	for i in 3:
		var c := Vector2(sin(TAU * i / 3.0), cos(TAU * i / 3.0)) * 0.3
		for j in 6:
			var a := PI * 0.5 - TAU * i / 3.0 + (float(j) / 5.0 - 0.5) * TAU / 3.0; tri.push_back(c + Vector2(cos(a), sin(a)) * 0.2)
	k.paint("f7f5ec", 0.0, 0.85, ArtKit.WORN).extrude(tri, 0.34, 0.08, 2)
	k.paint("23301f", 0.0, 0.55).rbox(Vector3(0.36, 0.36, 0.37), Vector3(0.0, -0.17, 0.0), 0.03, 1)
	for i in 14:   # (grains standing out of it)
		var a := 2.399 * i; var r := 0.09 + 0.02 * i; var p := Vector3(cos(a) * r * 0.8, 0.12 + sin(a) * r * 0.5, 0.172 if i % 2 == 0 else -0.172)
		if p.y > 0.03: k.at(p, Vector3(0.0, 0.0, a)); k.paint("ffffff", 0.0, 0.6).ball(Vector3.ZERO, Vector3(0.035, 0.018, 0.014), 6, 4); k.pop()
## a shot a bear had in it, spat out in a blob of its jelly
static func _back(k: ArtKit) -> void:
	k.paint("f2703a", 0.0, 0.5).tube(PackedVector3Array([Vector3(0.0, 0.0, -0.17), Vector3(0.0, 0.0, 0.08)]), 0.055, 8)
	k.paint("f4c430", 0.0, 0.4).ball(Vector3(0.0, 0.0, 0.1), Vector3(0.07, 0.07, 0.06), 8, 5)
	k.paint("ffd6e2", 0.0, 0.2).ball(Vector3(0.0, 0.0, -0.02), Vector3(0.1, 0.1, 0.12), 8, 6)
static func _drop(k: ArtKit) -> void:
	k.paint("9fd8ff", 0.1, 0.08).ball(Vector3.ZERO, Vector3(0.17, 0.17, 0.2), 10, 7)
	k.paint("9fd8ff", 0.1, 0.08).tube(PackedVector3Array([Vector3(0.0, 0.0, -0.1), Vector3(0.0, 0.0, -0.38)]), [0.13, 0.01], 8)
	k.paint("ffffff", 0.0, 0.05).ball(Vector3(-0.06, 0.09, 0.08), Vector3.ONE * 0.04, 6, 4)

static func _take(key: String) -> MeshInstance3D:
	var p: Array = _pool.get(key, []); var n: MeshInstance3D
	if not p.is_empty(): n = p.pop_back()
	else:
		n = MeshInstance3D.new(); n.mesh = _mesh(key); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.material_override = fire_mat() if key == "fireball" else KeepsakeArt.mat()
		_root().add_child(n)
	n.visible = true; n.scale = Vector3.ONE
	return n
static func _give(key: String, n) -> void:
	if not is_instance_valid(n): return
	(n as Node3D).visible = false
	if not _pool.has(key): _pool[key] = []
	(_pool[key] as Array).push_back(n)

# ---------------- thrown ----------------
## a shot of `kind` from `from` (the toy that throws it) at `at`, flying at `vel`. opts: col (a candy's colour), dmg, kb, g,
## life, r, scale, spin (radians a second), land (Callable(at): it met the room or its time ran out)
static func fire(kind: String, from: Enemies.Foe, at: Vector3, vel: Vector3, opts := {}) -> Dictionary:
	if list.size() >= MAX: return {}
	var K: Dictionary = KINDS[kind]
	var s := {"k": kind, "key": kind if kind != "candy" else "candy%d" % posmod(int(opts.get("col", 0)), CANDY.size()), "p": at, "v": vel, "t": 0.0, "from": from, "mul": from.dmg_mul if from != null else 1.0,
		"r": float(opts.get("r", K.r)), "g": float(opts.get("g", K.g)), "life": float(opts.get("life", K.life)), "dmg": float(opts.get("dmg", K.dmg)), "kb": float(opts.get("kb", K.kb)),
		"sc": float(opts.get("scale", 1.0)), "spin": float(opts.get("spin", 0.0)), "a": KitchenFoes.fx_rng.randf_range(0.0, TAU), "land": opts.get("land", Callable()), "push": float(opts.get("push", 0.0))}
	s.n = _take(str(s.key)); list.push_back(s); _place(s); KitchenFoes.note("shot " + kind)
	return s
## how fast to throw something that falls at g from a so that it comes down on b in t seconds
static func lob(a: Vector3, b: Vector3, t: float, g: float) -> Vector3:
	return Vector3((b.x - a.x) / t, (b.y - a.y) / t + 0.5 * g * t, (b.z - a.z) / t)
static func count(kind := "") -> int:
	if kind == "": return list.size()
	var n := 0
	for s: Dictionary in list:
		if str(s.k) == kind: n += 1
	return n

# ---------------- each frame ----------------
static func tick(t: ToyFoes, dt: float) -> void:
	for i in range(list.size() - 1, -1, -1):
		var s: Dictionary = list[i]; s.t = float(s.t) + dt
		if _step(t, s, dt): _give(str(s.key), s.n); list.remove_at(i)
		else: _place(s)

static func _step(t: ToyFoes, s: Dictionary, dt: float) -> bool:
	var v: Vector3 = s.v; v.y -= float(s.g) * dt; s.v = v
	var a: Vector3 = s.p; var b := a + v * dt; var r := float(s.r); var d := b - a; var l := d.length()
	var u := _meets_you(t, a, b, r)
	var wall := l > 1e-6 and Phys.raycast_static(a, d / l, l + r * 0.5)
	if u >= 0.0 and (not wall or u * l <= Phys.rh_t):
		var at := a + d * u; s.p = at
		var pl := t.player; var fr: Enemies.Foe = s.from
		if fr != null: KitchenFoes.hit_you(fr, float(s.dmg), at - v.normalized() * 2.0, float(s.kb))
		else: pl.hurt(float(s.dmg) * float(s.mul), at - v.normalized() * 2.0, "body")
		if float(s.push) > 0.0 and not pl.held and pl.invuln <= 0.0: pl.vel += Vector3(v.x, 0.0, v.z).normalized() * float(s.push)
		KitchenFoes.note("hit " + str(s.k)); _end(t, s, at, -v.normalized(), true); return true
	if wall:
		var at := a + d / l * maxf(Phys.rh_t - r * 0.3, 0.0); s.p = at; _end(t, s, at, Phys.rh_n, false); return true
	s.p = b
	if str(s.k) == "fireball":
		if KitchenHaze.spark(b, 0.4): _end(t, s, b, Vector3.UP, false); return true
		KitchenHaze.flame(b, v * 0.2, 0.3)
	return float(s.t) > float(s.life) or b.y < -2.0

## where along a to b (0 to 1) a ball of radius r first touches you: below 0 if it does not
static func _meets_you(t: ToyFoes, a: Vector3, b: Vector3, r: float) -> float:
	var pl := t.player
	if pl == null or pl.hp <= 0.0: return -1.0
	var ax := a.x - pl.pos.x; var az := a.z - pl.pos.z; var dx := b.x - a.x; var dz := b.z - a.z; var rr := r + Player.R
	var dd := dx * dx + dz * dz; var u := 0.0
	if ax * ax + az * az > rr * rr:
		if dd < 1e-9: return -1.0
		var bb := ax * dx + az * dz; var disc := bb * bb - dd * (ax * ax + az * az - rr * rr)
		if disc < 0.0: return -1.0
		u = (-bb - sqrt(disc)) / dd
		if u < 0.0 or u > 1.0: return -1.0
	var y := lerpf(a.y, b.y, u)
	return u if y > pl.pos.y - r and y < pl.pos.y + Player.HEIGHT + r else -1.0

## it is over: on you, or on what it met (n: the way that faces)
static func _end(t: ToyFoes, s: Dictionary, at: Vector3, n: Vector3, on_you: bool) -> void:
	var b := t.brk; var land: Callable = s.land
	match str(s.k):
		"candy":
			KitchenBreak.burst(b, at, Color(CANDY[posmod(int(str(s.key).substr(5)), CANDY.size())]), 3, 2.6, 0.035); LivingFx.sfx_near("toy_k_hit_sugar", at, 0.35, 0.04)
		"pea": KitchenBreak.burst(b, at, Color("8fd050"), 4, 2.6, 0.04); LivingFx.sfx_near("toy_k_pea_hit", at, 0.4, 0.04)
		"fireball":
			for i in 7: KitchenHaze.flame(at + n * 0.2, n * 1.5 + Vector3(b.rnd(-2.4, 2.4), b.rnd(0.4, 3.0), b.rnd(-2.4, 2.4)), 0.55)
			if t.fx != null: t.fx.sparks(at, 8, [1.0, 0.6, 0.2], 4.0)
			LivingFx.sfx_near("toy_k_fire_hit", at, 0.7, 0.05); KitchenHaze.spark(at, 1.2)
		"rice":
			KitchenBreak.burst(b, at, Color("fbf9f0"), 12, 3.2, 0.055); LivingFx.sfx_near("toy_k_splat", at, 0.7, 0.05)
		"back": KitchenBreak.burst(b, at, Color("ffd6e2"), 3, 2.0, 0.04); LivingFx.sfx_near("toy_k_hit_plastic", at, 0.3, 0.05, 1.3)
		"drop", "jet":
			KitchenBreak.burst(b, at, Color(0.62, 0.84, 1.0), 6 if s.k == "drop" else 3, 2.6, 0.04); LivingFx.sfx_near("toy_k_drip", at, 0.5, 0.05)
			if on_you and KitchenHaze.on_wet.is_valid(): KitchenHaze.on_wet.call()
	if land.is_valid(): land.call(at)

static func _place(s: Dictionary) -> void:
	var n: Node3D = s.n; var v: Vector3 = s.v; var sc := float(s.sc)
	if float(s.spin) != 0.0:
		var ax := Vector3.UP.cross(v); ax = ax.normalized() if ax.length() > 0.01 else Vector3.RIGHT
		n.transform = Transform3D((Basis(ax, float(s.a) + float(s.spin) * float(s.t)) * LivingShots._face(Vector3(v.x, 0.0, v.z))).scaled(Vector3.ONE * sc), s.p)
	else: n.transform = Transform3D(LivingShots._face(v).scaled_local(Vector3.ONE * sc), s.p)
