class_name KkGummy
extends KkBase
## The kitchen's jelly bears (1.101.0): eight, round the cookie jar. A shot sticks in its jelly and does it little harm, and you
## see it there; when it has ten it swells and spits them all back at you at once. Near you it leaps and comes down belly
## first (a ring: jump away). Fire melts it, a blast shakes it, the ruler cuts it

const PARTS := [{"id": "body", "o": Vector3(0.0, 0.55, 0.05), "o2": Vector3(0.0, 1.0, 0.0), "r": 0.62, "mult": 1.0}, {"id": "head", "o": Vector3(0.0, 1.72, 0.05), "r": 0.5, "mult": 1.0}]
const SOFT := 0.4                 # a shot stuck in it does this much of what it would
const SPIT := {"wind": 0.8, "speed": 23.0, "fan": 0.3, "dmg": 10.0, "rest": 1.6}
const FLOP := {"far": 5.2, "wind": 0.5, "up": 8.5, "r": 3.0, "dmg": 36.0, "kb": 7.0, "rest": 1.5}
const FIRE := 0.6                 # what fire does to it, of its full (it is seen to melt)
const SHOTS := ["pistol", "smg", "lmg", "rifle", "sniper"]   # what sticks in it (the water gun's jet washes over it)

static func variants() -> Array:
	var out: Array = []
	for i in GummyArt.N: out.push_back({"look": i})
	return out
static func far_key(_e: Enemies.Foe) -> String: return ""
static func extras() -> void:
	for a: Array in [["kk_gummy_dart", GummyArt.dart], ["kk_gummy_pool", GummyArt.pool], ["kk_gummy_cub", GummyArt.cub]]: KeepsakeArt.mesh(a[0], a[1], 1)

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var i := posmod(int(opts.get("look", 0)), GummyArt.N); k.look = i; k.jm = GummyArt.mat(i) if not k.has("warm") else GummyArt.shared(i); var m: ShaderMaterial = k.jm
	k.root = KeepsakeArt.joint(e.g, Vector3.ZERO); k.bod = KeepsakeArt.joint(k.root, Vector3.ZERO); KeepsakeArt.part(e, k.bod, "kk_gummy_body", GummyArt.body, Transform3D.IDENTITY, false, m)
	k.arms = []
	for s: float in [-1.0, 1.0]: var j := KeepsakeArt.joint(k.bod, Vector3(s * 0.5, 1.12, 0.12)); KeepsakeArt.part(e, j, "kk_gummy_arm%d" % (0 if s < 0.0 else 1), func(a: ArtKit) -> void: GummyArt.arm(a, s), Transform3D.IDENTITY, false, m); (k.arms as Array).push_back(j)
	k.head = KeepsakeArt.joint(k.bod, Vector3(0.0, 1.3, 0.02)); KeepsakeArt.part(e, k.head, "kk_gummy_head", GummyArt.head, Transform3D.IDENTITY, false, m); k.face_mi = KeepsakeArt.part(e, k.head, "kk_gummy_face_%d" % i, func(a: ArtKit) -> void: GummyArt.face(a, i))
	k.n = 0; k.darts = []; k.sq = 0.0; k.sway = 0.0; k.nod = 0.0; k.swell = 0.0; k.melt = 0.0; k.hop_t = 0.0; k.hot = 0.0
	e.parts = PARTS.duplicate(true); e.eye_h = 1.75; e.muzzle = Vector3(0.0, 1.1, 0.7)
	if k.has("warm"): return
	for j in GummyArt.HOLDS: var d := MeshInstance3D.new(); d.mesh = KeepsakeArt.mesh("kk_gummy_dart", GummyArt.dart, 1); d.material_override = KeepsakeArt.mat(); d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; d.visible = false; k.bod.add_child(d); (k.darts as Array).push_back(d)
static func place(_t: ToyFoes, put: Callable, at: Callable) -> void:
	var C := ToyKitchen.COUNTER_Y
	for i in 8: KitchenFoes.put_in(put, at, "gummy", [[33.5, 37.0, -68.0, -54.0, C], [42.8, 46.0, -60.0, -53.5, C], [33.0, 47.0, -59.5, -53.5, C]] if i % 2 == 0 else [[33.0, 47.0, -59.5, -53.5, C], [26.0, 34.0, -60.0, -53.5, C]], {"look": i, "yaw": 0.0}, 2.8, 0.95)

# ---------------- its mind ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k
	if KitchenFoes.up(e):
		if KitchenFoes.flight(e, dt, 26.0, 0.3):
			k.sq_v = -7.0; LivingFx.sfx_near("toy_k_boing", e.pos, 0.6, 0.04)
			if bool(k.get("flop", false)): _landed_flop(t, e)
		return
	KitchenFoes.ground(e, 0.0, 0.0, dt)
	if KitchenFoes.doing(e, "spit"):
		KitchenFoes.turn(e, face_yaw, 5.0, dt); k.swell = KitchenFoes.wound(e)
		if KitchenFoes.due(e): _spit(t, e)
		return
	if float(k.swell) > 0.0: k.swell = maxf(0.0, float(k.swell) - dt * 5.0)
	if int(k.n) >= GummyArt.HOLDS and e.alert:
		KitchenFoes.start(e, "spit", SPIT.wind, "cone", e.pos + Vector3(0.0, 0.1, 0.0), 9.0, t.player.pos, 0.45); LivingFx.sfx_near("toy_k_swell", e.pos, 1.0); return
	if not e.alert:
		KitchenFoes.stroll(e, dt, 0.0, 3.0)
		if KitchenFoes.now() > float(k.hop_t): k.hop_t = KitchenFoes.now() + KitchenFoes.rng.randf_range(2.0, 5.0); k.sq_v = -3.0
		return
	KitchenFoes.turn(e, face_yaw, 4.5, dt)
	if absf(t.player.pos.y - e.pos.y) >= 1.6 and float(k.melt) < 0.7 or KitchenFoes.doing(e, "crouch"):   # (up or down to you in one great bounce)
		var was := str(k.verb)
		if KitchenFoes.after(e, to, dist, e.speed, dt):
			if KitchenFoes.up(e): k.sq_v = 7.0
			elif was != "crouch" and KitchenFoes.doing(e, "crouch"): k.sq_v = -6.0
			return
	if KitchenFoes.doing(e, "flop"):
		if KitchenFoes.due(e):
			var v := to.normalized() * clampf(dist, 0.0, 5.0) / 0.72; KitchenFoes.leap(e, Vector3(v.x, FLOP.up, v.y)); k.flop = true; k.sq_v = 6.0; k.verb = "flying"; LivingFx.sfx_near("toy_k_boing", e.pos, 0.9, 0.0, 0.8)
		return
	if KitchenFoes.able(e) and dist < float(FLOP.far) and absf(t.player.pos.y - e.pos.y) < 2.0 and e.los:
		KitchenFoes.start(e, "flop", FLOP.wind, "ring", _aim(e, t, to, dist), FLOP.r); k.sq_v = -5.0; return
	if KitchenFoes.now() > float(k.hop_t) and float(k.melt) < 0.7:   # (it gets about in small bounces)
		k.hop_t = KitchenFoes.now() + KitchenFoes.rng.randf_range(0.4, 0.6); var d := KitchenFoes.way(e, to)
		if dist < 3.4: d = Vector2(-d.y, d.x) * (1.0 if int(k.id) % 2 == 0 else -1.0)
		for a: float in KitchenFoes.TRY:
			var q := d.rotated(a)
			if KitchenFoes.safe(e, q, 0.9, 1.0) and KitchenFoes.safe(e, q, 0.9, 2.2): var sp := e.speed * 1.45 * KitchenFoes.run(dist); KitchenFoes.leap(e, Vector3(q.x * sp, 4.4, q.y * sp)); k.sq_v = 4.0; break
static func _aim(e: Enemies.Foe, _t: ToyFoes, to: Vector2, dist: float) -> Vector3: var v := to.normalized() * clampf(dist, 0.0, 5.0); return Vector3(e.pos.x + v.x, KitchenFoes.under(e.pos), e.pos.z + v.y)
static func _landed_flop(t: ToyFoes, e: Enemies.Foe) -> void:
	e.k.flop = false; e.k.sq_v = -12.0; LivingFoes.thud(e.pos, 0.45); LivingFx.sfx_near("toy_k_flop", e.pos, 1.0); KitchenFoes.dust(e.pos, 9, 4.0); KitchenFoes.note("flop")
	if KitchenFoes.reaches(e.pos, FLOP.r, 1.0) and t.player.grounded and KitchenFoes.hit_you(e, FLOP.dmg, e.pos, FLOP.kb): KitchenFoes.note("flop hit")
	KitchenFoes.done(e, FLOP.rest)
## all it has taken in, back at you in a fan
static func _spit(_t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var from := KitchenFoes.world_of(e, e.muzzle); var aim := (KitchenFoes.you() - from).normalized(); var n := int(k.n)
	for j in n:
		var a := (float(j) / maxf(n - 1.0, 1.0) - 0.5) * 2.0 * float(SPIT.fan); var d := aim.rotated(Vector3.UP, a) + Vector3(0.0, 0.05 * (j % 3 - 1), 0.0)
		KitchenShots.fire("back", e, from + d * 0.3, d.normalized() * float(SPIT.speed), {"dmg": SPIT.dmg})
	KitchenFoes.note("spat", n); k.n = 0; k.swell = 0.0; k.sq_v = 9.0; LivingFx.sfx_near("toy_k_spit", from, 1.0); _show(e); KitchenFoes.done(e, SPIT.rest)
static func _show(e: Enemies.Foe) -> void: for j in (e.k.darts as Array).size(): (e.k.darts[j] as Node3D).visible = j < int(e.k.n)
static func landed(_t: ToyFoes, e: Enemies.Foe) -> void: e.k.sq_v = -10.0
static func stunned(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	if KitchenFoes.up(e): KitchenFoes.flight(e, dt)
	else: KitchenFoes.ground(e, 0.0, 0.0, dt)

static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, _weak: bool, _part: Dictionary, cause: String) -> float:
	var k := e.k
	if KitchenFoes.fire(e, cause):
		if float(k.hot) <= 0.0: LivingFx.sfx_near("toy_k_sizzle", e.pos, 0.8, 0.4)
		k.hot = 0.5; return dmg * FIRE
	if KitchenFoes.tf.en.blast: k.sq_v = -9.0; return dmg * 0.8
	if cause in SHOTS:
		if int(k.n) < GummyArt.HOLDS and dmg < e.hp / SOFT:
			var d: Node3D = k.darts[int(k.n)]; var into := at + dir * (0.16 + 0.05 * (int(k.n) % 4)); var root: Node3D = k.bod
			if root.is_inside_tree(): d.global_transform = Transform3D(LivingShots._face(dir), into); d.scale = Vector3.ONE
			d.position = d.position.lerp(Vector3(0.0, 0.85, 0.0), 0.22)
			k.n = int(k.n) + 1; _show(e); KitchenFoes.note("stuck")
		return dmg * SOFT
	return dmg
static func stuff(e: Enemies.Foe, _part: Dictionary) -> Array: return ["jelly", Color(str(GummyArt.LOOKS[e.k.look].c))]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void:
	var l := dir.dot(Vector3(cos(e.yaw), 0.0, -sin(e.yaw))); kick(e.k, "sway", signf(l if absf(l) > 0.05 else 1.0) * clampf(dmg * 0.05, 1.0, 4.0)); kick(e.k, "sq", -clampf(dmg * 0.05, 1.0, 5.0))
	if weak: kick(e.k, "nod", -4.0)

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var bod: Node3D = k.bod; k.hot = maxf(0.0, float(k.hot) - dt)
	if float(k.hot) > 0.0 or (e.burn_t > 0.0): k.melt = minf(0.85, maxf(float(k.melt), 1.0 - e.hp / maxf(e.max_hp, 1.0)))
	var sq := clampf(spring(k, "sq", 0.0, 15.0, 0.13, dt), -0.42, 0.42); var sway := clampf(spring(k, "sway", 0.0, 13.0, 0.12, dt), -0.4, 0.4); var nod := clampf(spring(k, "nod", 0.0, 12.0, 0.14, dt), -0.4, 0.4)
	var m := float(k.melt); var sw := float(k.swell); var sh := 0.03 * sin(float(k.t) * 46.0) * sw; var y := (1.0 + sq + 0.12 * sw) * (1.0 - 0.6 * m); var x := (1.0 - sq * 0.45 + 0.24 * sw + sh) * (1.0 + 0.5 * m)
	bod.transform = Transform3D(Basis(Vector3(x, 0.0, 0.0), Vector3(sway * 0.45, y, 0.0), Vector3(0.0, 0.0, x)), Vector3.ZERO)   # (it leans as jelly does: its foot stays)
	var hd: Node3D = k.head; hd.rotation = Vector3(nod + 0.04 * sin(float(k.t) * 2.0 + float(k.ph)), 0.0, -sway * 0.4)
	for s in 2: (k.arms[s] as Node3D).rotation = Vector3(-0.9 * sw - 0.15 * sin(float(k.t) * 2.4 + s), 0.0, (-1.0 if s == 0 else 1.0) * (0.5 * sw + 0.6 * absf(sq)))
	var hot := clampf(float(k.hot) * 2.0, 0.0, 1.0)
	if hot != float(k.get("hs", 0.0)): k.hs = hot; GummyArt.set_on(k.jm, "hot", hot)
	if hot > 0.0 and KitchenFoes.fx_rng.randf() < dt * 14.0: KitchenHaze.puff(KitchenFoes.world_of(e, Vector3(KitchenFoes.fx_rng.randf_range(-0.4, 0.4), 1.2 * y, 0.0)), Vector3(0.0, 1.4, 0.0), 0.8, 0.2, 0.9, Color(0.96, 0.9, 0.94, 0.3))
static func skinned(e: Enemies.Foe, fl: bool, wet: bool, _ch: int) -> void: GummyArt.set_on(e.k.jm, "bright", (1.3 if fl else 1.0) * (0.9 if wet else 1.0))

# ---------------- broken ----------------
static func gone(_t: ToyFoes, e: Enemies.Foe) -> void: GummyArt.set_on(e.k.jm, "hot", 0.0)
## melted: a pool of it; else it bursts into little bears, and what was in it falls out
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var i: int = k.look; var c := Color(str(GummyArt.LOOKS[i].c)); var mid := KitchenFoes.world_of(e, Vector3(0.0, 0.9, 0.0)); var m := GummyArt.shared(i); e.g.visible = false
	if float(k.melt) > 0.55:
		KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_gummy_pool", GummyArt.pool, 1), Transform3D(Basis(Vector3.UP, e.yaw), e.pos + Vector3(0.0, 0.1, 0.0)), Vector3.ZERO, Vector3.ZERO, "cloth", m); KitchenBreak.burst(b, mid - Vector3(0.0, 0.5, 0.0), c, 10, 2.2, 0.07); LivingFx.sfx_near("toy_k_splat", e.pos, 0.9)
	else:
		KitchenBreak.burst(b, mid, c, 22, 4.6, 0.08)
		for j in 6: var a := TAU * j / 6.0; KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_gummy_cub", GummyArt.cub, 1), Transform3D(Basis(Vector3.UP, a), mid + Vector3(cos(a) * 0.4, 0.15 * (j % 3), sin(a) * 0.4)), KitchenBreak.fling(b, d, 1.8, 5.0, 3.4), KitchenBreak.spin(b, 9.0), "cloth", m)
		LivingFx.sfx_near("toy_k_burst", mid, 1.0)
	for j in mini(int(k.n), 6): KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_gummy_dart", GummyArt.dart, 1), Transform3D(Basis(Vector3.UP, j * 1.3), mid + Vector3(0.0, 0.1 * j - 0.3, 0.0)), KitchenBreak.fling(b, d, 1.0, 3.0, 2.0), KitchenBreak.spin(b, 9.0), "plastic")
