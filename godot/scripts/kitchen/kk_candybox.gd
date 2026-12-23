class_name KkCandybox
extends KkBase
## The kitchen's candy dispenser soldiers (1.101.0): sixteen, an animal's head on each (CandyArt). It keeps its distance, throws
## its head back and shoots four candies from its neck, then four more: twelve to a case, and through the case's clear front
## and sides you see how many are left. Empty, it stands with its head back while the case fills: then it is hurt half as
## much again. Fire melts the candies together: it cannot shoot till they have set and come apart

const PARTS := [{"id": "case", "o": Vector3(0.0, 0.42, 0.0), "o2": Vector3(0.0, 1.5, 0.0), "r": 0.4, "mult": 1.0}, {"id": "head", "o": Vector3(0.0, 2.2, 0.05), "r": 0.5, "mult": 1.6, "weak": true}]
const BURST := {"wind": 0.55, "n": 4, "gap": 0.13, "speed": 42.0, "lead": Vector2(0.4, 1.1), "spread": 0.02, "rest": Vector2(0.5, 1.0)}
const LOAD := {"wait": 0.5, "each": 0.24}   # empty: a moment, then a candy every ... s
const JAM := 5.0; const OPEN := 1.5         # how long melted candies hold it up; how much more it is hurt with its head back, loading
const NEAR := 9.0; const FAR := 32.0        # it keeps between these from you

static func variants() -> Array:
	var out: Array = []
	for i in CandyArt.N: out.push_back({"look": i})
	return out
static func far_key(_e: Enemies.Foe) -> String: return ""
static func _stack(n: int) -> Array: return ["kk_candy_stack%d" % n, func(k: ArtKit) -> void: CandyArt.stack(k, n)]
static func extras() -> void:
	for n in CandyArt.MAG + 1:
		var s := _stack(n)
		for l in 3: KeepsakeArt.mesh(s[0], s[1], l)
		KeepsakeArt.pick(s[0], s[1], 1); KeepsakeArt.pick(s[0], s[1], 2)
	for l in 3: KeepsakeArt.mesh("kk_candy_melted", CandyArt.melted, l)
	KeepsakeArt.pick("kk_candy_melted", CandyArt.melted, 1); KeepsakeArt.pick("kk_candy_melted", CandyArt.melted, 2)
	for i in 6: KeepsakeArt.mesh("kk_candy_bit%d" % i, func(k: ArtKit) -> void: k.paint(KitchenShots.CANDY[i], 0.0, 0.6).rbox(Vector3(0.4, 0.095, 0.27), Vector3.ZERO, 0.022, 1), 1)

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var i := posmod(int(opts.get("look", 0)), CandyArt.N); k.look = i
	k.root = KeepsakeArt.joint(e.g, Vector3.ZERO); k.bod = KeepsakeArt.joint(k.root, Vector3.ZERO)
	KeepsakeArt.part(e, k.bod, CandyArt.key(i) + "_case", func(a: ArtKit) -> void: CandyArt.frame(a, i))
	var s := _stack(CandyArt.MAG); k.st_mi = KeepsakeArt.part(e, k.bod, s[0], s[1]); k.st_at = (k.lparts as Array).size() - 1
	k.neck = KeepsakeArt.joint(k.bod, CandyArt.NECK); k.head_mi = KeepsakeArt.part(e, k.neck, CandyArt.key(i) + "_head", func(a: ArtKit) -> void: CandyArt.head(a, i))
	k.gl = KeepsakeArt.part(e, k.bod, "kk_candy_glass", CandyArt.glass, Transform3D.IDENTITY, false, CandyArt.glass_mat()); (k.gl as MeshInstance3D).set_meta("no_cast", true)
	k.mag = CandyArt.MAG; k.jam = 0.0; k.left = 0; k.next = 0.0; k.back = 0.0; k.sq = 0.0; k.gait = 0.0; k.pace = 0.0; k.loading = false
	e.parts = PARTS.duplicate(true); e.eye_h = 2.2; e.muzzle = Vector3(0.0, 1.78, 0.34)
static func place(_t: ToyFoes, put: Callable, at: Callable) -> void:
	# (as the plastic soldiers stood: some of them wherever you are, from the first floor tile to the cupboards' tops)
	var C := ToyKitchen.COUNTER_Y; var I: Array = ToyKitchen.ISLAND; var down := [-40.0, 40.0, -44.0, 32.0, 0.0]; var table := [-15.0, 15.0, 31.0, 45.0, ToyKitchen.TABLE_Y]; var isle := [I[0] + 1.5, I[2] - 1.5, I[1] + 1.5, I[3] - 1.5, C]
	var west := [-68.0, -50.0, -12.0, 22.0, C]; var east := [52.0, 68.0, 2.0, 23.0, C]; var ne := [46.0, 68.0, -58.0, -37.0, C]; var north := [-66.0, -36.0, -69.0, -54.0, C]; var tops := [-44.0, 44.0, -66.0, -59.0, ToyKitchen.UPPER_Y]
	var at_: Array = [[-34.0, -12.0, 14.0, 32.0, 0.0], [12.0, 34.0, 12.0, 32.0, 0.0], [-34.0, -10.0, -30.0, 6.0, 0.0], [10.0, 40.0, -40.0, -4.0, 0.0], table, table, isle, isle, isle, west, east, ne, north, tops, tops, tops]
	for i in 16: KitchenFoes.put_in(put, at, "candybox", [at_[i], down], {"look": (i * 5) % 16}, 5.0 if i < 13 else 9.0, 0.6)

## how many candies show in its case (jammed: the melted lump)
static func _show(e: Enemies.Foe) -> void:
	var k := e.k; var s: Array = ["kk_candy_melted", CandyArt.melted] if float(k.jam) > 0.0 else _stack(int(k.mag))
	if str((k.lparts as Array)[k.st_at][1]) == str(s[0]): return
	(k.lparts as Array)[k.st_at] = [k.st_mi, s[0], s[1]]; (k.st_mi as MeshInstance3D).mesh = KeepsakeArt.pick(s[0], s[1], maxi(int(k.lod), 0))

# ---------------- its mind ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; k.pace = 0.0
	if float(k.jam) > 0.0:
		k.jam = float(k.jam) - dt
		if float(k.jam) <= 0.0: _show(e); LivingFx.sfx_near("toy_k_candy_load", e.pos, 0.6)
		elif KitchenFoes.fx_rng.randf() < dt * 5.0: KitchenHaze.puff(KitchenFoes.world_of(e, Vector3(0.0, 1.8, 0.25)), Vector3(0.0, 0.9, 0.0), 0.8, 0.15, 0.6, Color(0.96, 0.8, 0.88, 0.32))
	if not e.alert: KitchenFoes.stroll(e, dt, 0.7, 3.0); return
	KitchenFoes.turn(e, face_yaw, 5.5, dt)
	if bool(k.loading):   # empty: head back, the case filling from below, a candy at a time
		KitchenFoes.ground(e, 0.0, 0.0, dt)
		if float(k.jam) <= 0.0 and KitchenFoes.now() >= float(k.next):
			k.next = KitchenFoes.now() + float(LOAD.each); k.mag = int(k.mag) + 1; _show(e); LivingFx.sfx_near("toy_k_candy_load", e.pos, 0.4, 0.05, 0.9 + 0.03 * int(k.mag))
			if int(k.mag) >= CandyArt.MAG: k.loading = false; KitchenFoes.done(e, 0.6)
		return
	if KitchenFoes.doing(e, "fire"):
		KitchenFoes.ground(e, 0.0, 0.0, dt)
		if KitchenFoes.due(e) and KitchenFoes.now() >= float(k.next): _shoot(t, e)
		return
	if KitchenFoes.able(e) and e.los and dist < float(e.T.sight) and float(k.jam) <= 0.0 and LivingFoes.faces(e, to, 0.35):
		KitchenFoes.start(e, "fire", BURST.wind, "glint", KitchenFoes.world_of(e, e.muzzle), 0.8); k.left = int(BURST.n); k.next = 0.0; k.lead = KitchenFoes.rng.randf_range((BURST.lead as Vector2).x, (BURST.lead as Vector2).y); LivingFx.sfx_near("toy_k_candy_cock", e.pos, 0.6); return
	KitchenFoes.circle(e, to, dist, NEAR if float(k.jam) <= 0.0 else NEAR * 1.8, FAR, e.speed, dt)

static func _shoot(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var at := KitchenFoes.world_of(e, e.muzzle); var aim := KitchenFoes.you() - at; var r := KitchenFoes.rng
	k.next = KitchenFoes.now() + float(BURST.gap); k.left = int(k.left) - 1
	aim += Vector3(t.player.vel.x, 0.0, t.player.vel.z) * (aim.length() / float(BURST.speed)) * float(k.lead)   # (a little ahead of you)
	var d := aim.normalized(); d = (d + Vector3(r.randf_range(-1, 1), r.randf_range(-0.7, 0.9), r.randf_range(-1, 1)) * float(BURST.spread)).normalized()
	KitchenShots.fire("candy", e, at + d * 0.2, d * float(BURST.speed), {"col": (CandyArt.MAG - int(k.mag)) % 6, "spin": 9.0})
	k.mag = int(k.mag) - 1; k.sq_v = -2.2; _show(e); LivingFx.sfx_near("toy_k_candy", at, 0.7, 0.03)
	if int(k.mag) <= 0: KitchenFoes.done(e, 0.0); k.loading = true; k.next = KitchenFoes.now() + float(LOAD.wait); KitchenFoes.note("candy empty")
	elif int(k.left) <= 0: KitchenFoes.done(e, r.randf_range((BURST.rest as Vector2).x, (BURST.rest as Vector2).y))

static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, _part: Dictionary, cause: String) -> float:
	var k := e.k
	if KitchenFoes.fire(e, cause):
		if float(k.jam) <= 0.0:
			k.jam = JAM; _show(e); KitchenFoes.note("jam"); LivingFx.sfx_near("toy_k_sizzle", e.pos, 0.8)
			if KitchenFoes.doing(e, "fire"): KitchenFoes.cancel(e)
			KitchenBreak.burst(KitchenFoes.tf.brk, KitchenFoes.world_of(e, e.muzzle), Color("ffb0d0"), 6, 2.0, 0.05)
		k.jam = maxf(float(k.jam), JAM * 0.8)
	return dmg * (OPEN if bool(k.loading) else 1.0)
static func stuff(e: Enemies.Foe, part: Dictionary) -> Array:
	return ["plastic", Color(CandyArt.HEADS[e.k.look].trim if str(part.get("id", "")) == "head" else CandyArt.HEADS[e.k.look].case)]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, _dir: Vector3, weak: bool, _dmg: float) -> void: kick(e.k, "nod", -5.0 if weak else -2.0)

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var body: Node3D = k.bod; var neck: Node3D = k.neck; var sp := float(k.pace); var open := 0.0
	(k.gl as Node3D).visible = int(k.lod) < 2
	if KitchenFoes.doing(e, "fire"): open = smoothstep(0.0, 0.6, KitchenFoes.wound(e))
	elif bool(k.loading): open = 1.15
	k.back = lerpf(float(k.back), open, 1.0 - exp(-dt * 18.0)); k.gait = float(k.gait) + dt * (3.4 + sp * 1.7) * (1.0 if sp > 0.05 else 0.0)
	var sway := sin(float(k.gait)); var amp := clampf(sp / 2.0, 0.0, 1.0)   # (it has no legs: it walks on the edges of its foot, left, right, as a toy soldier is walked)
	if float(k.stun) > 0.0: amp = 1.0; sway = sin(float(k.t) * 12.0)
	var sq := clampf(spring(k, "sq", 0.0, 34.0, 0.3, dt), -0.2, 0.2); var nod := clampf(spring(k, "nod", 0.0, 22.0, 0.22, dt), -0.4, 0.4)
	body.rotation = Vector3(-0.05 * float(k.back), 0.0, sway * 0.11 * amp); body.position = Vector3(0.0, absf(sway) * 0.055 * amp, 0.0); body.scale = Vector3(1.0 - sq * 0.4, 1.0 + sq, 1.0 - sq * 0.4)
	neck.rotation = Vector3(-0.95 * float(k.back) + nod + 0.02 * sin(float(k.t) * 2.1 + float(k.ph)), 0.0, 0.0)

# ---------------- broken ----------------
## its head flies off its hinge, the case goes over, and every candy left in it spills
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var mid := KitchenFoes.world_of(e, Vector3(0.0, 1.2, 0.0)); (k.gl as Node3D).visible = false; (k.st_mi as Node3D).visible = false
	KitchenBreak.piece(b, k.head_mi, KitchenBreak.fling(b, d, 2.6, 6.0, 1.2), KitchenBreak.spin(b, 9.0), "plastic")
	for j in mini(int(k.mag), 9):
		var c := (CandyArt.MAG - int(k.mag) + j) % 6; var at := KitchenFoes.world_of(e, Vector3(0.0, 1.6 - 0.12 * j, 0.0))
		KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_candy_bit%d" % c, func(a: ArtKit) -> void: a.paint(KitchenShots.CANDY[c], 0.0, 0.6).rbox(Vector3(0.4, 0.095, 0.27), Vector3.ZERO, 0.022, 1), 1), Transform3D(Basis(Vector3.UP, e.yaw), at), KitchenBreak.fling(b, d, 1.6, 3.2, 2.4), KitchenBreak.spin(b, 12.0), "brick")
	KitchenBreak.burst(b, mid, Color("e8f6ff"), 12, 3.4, 0.04); KitchenBreak.burst(b, mid, Color(CandyArt.HEADS[k.look].case), 6, 3.0, 0.05)
	KitchenBreak.piece(b, k.bod, d * b.rnd(1.0, 2.0) + Vector3(0.0, b.rnd(1.2, 2.2), 0.0), Vector3(b.rnd(-3, 3), b.rnd(-2, 2), b.rnd(-3, 3)), "plastic")
	LivingFx.sfx_near("toy_k_candy_break", mid, 1.0, 0.04)
