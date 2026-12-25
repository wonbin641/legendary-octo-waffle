class_name KitchenShots
extends RefCounted
## The kitchen's toys' shots (1.101.0): a candy dispenser's candies, a saucer's peas, the word 불's fireballs, the cooker's rice
## balls, what a jelly bear spits back and the drops a dipping bird splashes. As the living room's (LivingShots): each flies
## slow enough to watch and to step out of, is a mesh made once and kept in a pool (none made or freed in a fight), hits you
## once, is stopped by the room's walls and furniture, and goes with the fight

## how each kind flies and hits: r its radius, g how it falls, life, dmg, kb how hard it throws you back; opts of fire() win
const KINDS := {
	"candy": {"r": 0.13, "g": 2.0, "life": 2.4, "dmg": 12.0, "kb": 0.0},
	"pea": {"r": 0.17, "g": 0.0, "life": 3.2, "dmg": 14.0, "kb": 0.0},
	"fireball": {"r": 0.42, "g": 1.5, "life": 4.5, "dmg": 25.0, "kb": 2.5},
	"rice": {"r": 0.5, "g": 15.0, "life": 6.0, "dmg": 18.0, "kb": 3.5},
	"back": {"r": 0.13, "g": 1.0, "life": 2.6, "dmg": 10.0, "kb": 0.0},
	"drop": {"r": 0.22, "g": 13.0, "life": 4.0, "dmg": 13.0, "kb": 0.0},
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
	if hose != null:
		if hose._jet != null and is_instance_valid(hose._jet): hose._jet.queue_free(); hose._wet.queue_free()
		hose = null
	if root != null and is_instance_valid(root): root.queue_free()
	root = null
static func _root() -> Node3D:
	if root == null or not is_instance_valid(root):
		root = Node3D.new(); root.name = "KitchenShots"; KitchenFoes.tf.en.add_child(root); _pool.clear()
	return root
## every shot's mesh and material made now, and a few of each kind ready (behind the loading card)
static func warm() -> void:
	for key: String in ["candy0", "candy1", "candy2", "candy3", "candy4", "candy5", "pea", "fireball", "rice", "back", "drop"]:
		var made: Array = []
		for i in ({"back": 14, "drop": 14, "pea": 12, "rice": 10}.get(key, 6)): made.push_back(_take(key))
		for n: MeshInstance3D in made: _give(key, n)

# ---------------- the meshes ----------------
static var _fire_m: ShaderMaterial = null
## the fireball's own paint: its group 0 glows by its vertices' `lit`
static func fire_mat() -> ShaderMaterial:
	if _fire_m == null: _fire_m = RaceArt.mat(false, {1: [Color("ff4a08"), 1.0], 2: [Color("ffb01e"), 1.5]})
	return _fire_m
static func _mesh(key: String) -> Mesh:
	match key:
		"pea": return KeepsakeArt.mesh("kk_shot_pea", _pea, 0)
		"fireball": return KeepsakeArt.mesh("kk_shot_fire", _fireball, 0)
		"rice": return KeepsakeArt.mesh("kk_shot_rice", _rice, 0)
		"back": return KeepsakeArt.mesh("kk_shot_back", _back, 0)
		"drop": return KeepsakeArt.mesh("kk_shot_drop", _drop, 0)
	var i := clampi(int(key.substr(5)), 0, CANDY.size() - 1)
	return KeepsakeArt.mesh("kk_shot_candy%d" % i, func(k: ArtKit) -> void: _candy(k, CANDY[i]), 0)
## a candy: a little pressed-sugar brick with rounded edges, a dip along its top and bottom (its long side along its flight)
static func _candy(k: ArtKit, col: String) -> void:
	k.paint(col, 0.0, 0.62).rbox(Vector3(0.2, 0.11, 0.3), Vector3.ZERO, 0.028, 2)
	k.paint(Color(col).darkened(0.12), 0.0, 0.7).rbox(Vector3(0.1, 0.118, 0.19), Vector3.ZERO, 0.02, 1)
static func _pea(k: ArtKit) -> void:
	k.paint("7cc243", 0.0, 0.3).ball(Vector3.ZERO, Vector3.ONE * 0.17, 12, 8)
	k.paint("a9dd6c", 0.0, 0.25).ball(Vector3(0.05, 0.07, 0.07), Vector3.ONE * 0.09, 8, 5)
## a ball of fire: a bright core, tongues trailing back from it (its flight along +z)
static func _fireball(k: ArtKit) -> void:
	k.paint("ff6a12", 0.0, 0.7, ArtKit.PLAIN, 1, 1.0).ball(Vector3.ZERO, Vector3(0.34, 0.33, 0.36), 20, 14)
	k.paint("ffc02c", 0.0, 0.7, ArtKit.PLAIN, 2, 1.0).ball(Vector3(0.0, 0.0, 0.1), Vector3(0.29, 0.28, 0.31), 20, 14)   # (hottest in front)
	for i in 8:
		var a := TAU * i / 8.0; var o := Vector3(cos(a) * 0.23, sin(a) * 0.22, -0.1); var l := 0.5 + 0.22 * (i % 3)
		k.paint(["ff5a10", "ff8a1e"][i % 2], 0.0, 0.7, ArtKit.PLAIN, 1, 0.9).tube(PackedVector3Array([o, o * Vector3(1.1, 1.1, 1.0) + Vector3(0.0, 0.04, -0.22), o * Vector3(0.7, 0.7, 1.0) + Vector3(0.0, 0.1, -l)]), [0.14, 0.1, 0.01], 8)
## a rice ball: a rounded triangle of rice with a strip of dried laver round its foot
static func _rice(k: ArtKit) -> void:
	var tri := PackedVector2Array()
	for i in 3:
		var mid := PI * 0.5 + TAU * i / 3.0; var c := Vector2(cos(mid), sin(mid)) * 0.3
		for j in 6:
			var a := mid + (float(j) / 5.0 - 0.5) * TAU / 3.0; tri.push_back(c + Vector2(cos(a), sin(a)) * 0.2)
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
	k.paint("a6dcff", 0.1, 0.06).ball(Vector3.ZERO, Vector3(0.17, 0.17, 0.2), 16, 11)
	k.tube(PackedVector3Array([Vector3(0.0, 0.0, -0.08), Vector3(0.0, 0.0, -0.24), Vector3(0.0, 0.0, -0.4)]), [0.145, 0.075, 0.006], 14)
	k.paint("ffffff", 0.0, 0.05).ball(Vector3(-0.06, 0.09, 0.08), Vector3.ONE * 0.04, 6, 4)

static func _take(key: String) -> MeshInstance3D:
	var p: Array = _pool.get(key, []); var n: MeshInstance3D
	if not p.is_empty(): n = p.pop_back()
	else:
		n = MeshInstance3D.new(); n.mesh = _mesh(key); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.material_override = fire_mat() if key == "fireball" else KeepsakeArt.mat()
		_root().add_child(n)
		if key == "fireball": RaceArt.sprite(Color(1.0, 0.36, 0.06, 0.8), 1.9, n); RaceArt.sprite(Color(1.0, 0.74, 0.22, 0.85), 0.95, n)   # (its glow)
	n.visible = true; n.scale = Vector3.ONE
	return n
static func _give(key: String, n) -> void:
	if not is_instance_valid(n): return
	(n as Node3D).visible = false
	if not _pool.has(key): _pool[key] = []
	(_pool[key] as Array).push_back(n)

# ---------------- thrown ----------------
## a shot of `kind` from `from` (the toy that throws it) at `at`, flying at `vel`. opts: col (a candy's colour), dmg, kb, g,
## life, r, scale, spin (radians a second)
static func fire(kind: String, from: Enemies.Foe, at: Vector3, vel: Vector3, opts := {}) -> Dictionary:
	if list.size() >= MAX: return {}
	var K: Dictionary = KINDS[kind]
	var s := {"k": kind, "key": kind if kind != "candy" else "candy%d" % posmod(int(opts.get("col", 0)), CANDY.size()), "p": at, "v": vel, "t": 0.0, "from": from, "mul": from.dmg_mul if from != null else 1.0,
		"r": float(opts.get("r", K.r)), "g": float(opts.get("g", K.g)), "life": float(opts.get("life", K.life)), "dmg": float(opts.get("dmg", K.dmg)), "kb": float(opts.get("kb", K.kb)),
		"sc": float(opts.get("scale", 1.0)), "spin": float(opts.get("spin", 0.0)), "a": KitchenFoes.fx_rng.randf_range(0.0, TAU)}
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

# ---------------- a jet of water (the word 물) ----------------
## its water is the pump gun's own (Squirts), its stream three times as thick
class Hose extends Squirts:
	func width_at(s: float, p: Vector3) -> float: return maxf(lerpf(0.16, 0.34, s), super.width_at(s, p))
static var hose: Hose = null
## a moment of a jet from `at` along `d` (a unit way): drawn to where it strikes. Whether it is on you
static func jet(t: ToyFoes, at: Vector3, d: Vector3, far: float, half: float) -> bool:
	var l := far; var n := Vector3.ZERO
	if Phys.raycast_static(at, d, far): l = Phys.rh_t; n = Phys.rh_n
	var tw := t.en.tower.ray(at, d, l) if t.en.tower != null and not (t.player is HeroTower.Stand) else -1.0
	if tw >= 0.0: l = tw; n = -d   # (your giant turret stands in its way, 1.102.0)
	var pl := t.en.body(); var on := false; var c := pl.pos + Vector3(0.0, Player.HEIGHT * 0.5, 0.0); var u := clampf((c - at).dot(d), 0.0, l); var q := at + d * u
	if pl.hp > 0.0 and Vector2(q.x - c.x, q.z - c.z).length() < Player.R + half and absf(q.y - c.y) < Player.HEIGHT * 0.5 + half: on = true; l = u; n = -d; t.en.here()   # (you it strikes, seen or not: WindWalk)
	if hose == null: hose = Hose.new()
	hose.root = t.fx; hose.launch(at, at + d * l, n, not on and n != Vector3.ZERO, true, false, true); return on

# ---------------- each frame ----------------
static func tick(t: ToyFoes, dt: float) -> void:
	if hose != null: hose.eye = t.player.pos + Vector3(0.0, Player.EYE, 0.0); hose.update(dt)
	var halt: Whisper = t.en.whisper if t.en.whisper != null and t.en.whisper.halts() else null
	for i in range(list.size() - 1, -1, -1):
		var s: Dictionary = list[i]
		if halt != null: s.p = halt.still(s, s.p, s.v, dt); _place(s); continue   # (시간정지, (다음 버전))
		s.t = float(s.t) + dt
		if _step(t, s, dt): _give(str(s.key), s.n); list.remove_at(i)
		else: _place(s)

static func _step(t: ToyFoes, s: Dictionary, dt: float) -> bool:
	var v: Vector3 = s.v; v.y -= float(s.g) * dt; s.v = v
	var a: Vector3 = s.p; var b := a + v * dt; var r := float(s.r); var d := b - a; var l := d.length()
	var u := _meets_you(t, a, b, r) if not s.has("past") else -1.0
	var wall := l > 1e-6 and Phys.raycast_static(a, d / l, l + r * 0.5); var far := Phys.rh_t; var side := Phys.rh_n
	var tw := t.en.tower.ray(a, d / l, l, r * 0.5) if t.en.tower != null and l > 1e-6 else -1.0
	if tw >= 0.0 and (not wall or tw <= far) and (u < 0.0 or tw < u * l):   # (into your giant turret's pillar, 1.102.0)
		var at := a + d / l * tw; t.en.tower.hurt(float(s.dmg) * float(s.mul), at, a); s.p = at; _end(t, s, at, -d / l, false); return true
	if u >= 0.0 and (not wall or u * l <= far):
		var at := a + d * u; var pl := t.player; var fr: Enemies.Foe = s.from; var by := at - v.normalized() * 2.0; var hit := true
		if fr != null: hit = KitchenFoes.hit_you(fr, float(s.dmg), by, float(s.kb))
		elif pl.slip(by): hit = false
		else: pl.hurt(float(s.dmg) * float(s.mul), by, "body", true)
		if hit: s.p = at; KitchenFoes.note("hit " + str(s.k)); _end(t, s, at, -v.normalized(), true); return true
		s.past = true   # (slipped: it flies on past you)
	if wall:
		var at := a + d / l * maxf(far - r * 0.3, 0.0); s.p = at; _end(t, s, at, side, false); return true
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
	var b := t.brk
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
			if s.from != null and not s.has("past"): KkCooker.splat(s.from, at, on_you)   # (one ball, one throw of 바람걸음's coin: slipped, its burst does not catch you either; landed, it does)
		"back": KitchenBreak.burst(b, at, Color("ffd6e2"), 3, 2.0, 0.04); LivingFx.sfx_near("toy_k_hit_plastic", at, 0.3, 0.05, 1.3)
		"drop":
			KitchenBreak.burst(b, at, Color(0.62, 0.84, 1.0), 6, 2.6, 0.04); LivingFx.sfx_near("toy_k_drip", at, 0.5, 0.05)
			if on_you: KitchenHaze.wet(t)

static func _place(s: Dictionary) -> void:
	var n: Node3D = s.n; var v: Vector3 = s.v; var sc := float(s.sc)
	if float(s.spin) != 0.0:
		var ax := Vector3.UP.cross(v); ax = ax.normalized() if ax.length() > 0.01 else Vector3.RIGHT
		n.transform = Transform3D((Basis(ax, float(s.a) + float(s.spin) * float(s.t)) * LivingShots._face(Vector3(v.x, 0.0, v.z))).scaled(Vector3.ONE * sc), s.p)
	else: n.transform = Transform3D(LivingShots._face(v).scaled_local(Vector3.ONE * sc), s.p)
