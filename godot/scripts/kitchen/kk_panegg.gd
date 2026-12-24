class_name KkPanegg
extends KkBase
## The kitchen's egg knights (1.101.0): eight, on the counter by the hob. It comes at you behind a frying pan that turns every
## shot from the front, and strikes with its utensil or with the pan itself: as it strikes the pan is out of the way. From
## behind, or with the pan down, one hit cracks it. Fire on the pan for a moment makes it too hot to hold: it lets go of it.
## A blast goes round a pan. Broken it is a fried egg

const PARTS := [{"id": "egg", "o": Vector3(0.0, 0.85, 0.0), "o2": Vector3(0.0, 1.2, 0.0), "r": 0.46, "mult": 1.0}, {"id": "helmet", "o": Vector3(0.0, 1.5, 0.0), "r": 0.36, "mult": 1.2, "weak": true}]
const HOLD := Vector3(-0.1, 0.17, 0.6)   # where it holds its pan before it (from its middle): its eyes look over it
const HALF := 1.25                # the pan guards this far round to either side of where it faces (radians)
const HOT := 1.15                 # the seconds of flame on the pan before it lets go of it
const LANCE := {"far": 3.0, "wind": 0.6, "reach": 2.5, "dmg": 34.0, "kb": 4.0, "after": 0.55, "rest": 0.8}
const BASH := {"far": 2.1, "wind": 0.5, "reach": 1.9, "dmg": 26.0, "kb": 10.0, "after": 0.5, "rest": 1.0}
const OW := 1.3                   # its hands burnt: it hops about this long

static func variants() -> Array:
	var out: Array = []
	for i in EggArt.N: out.push_back({"look": i})
	return out
static func far_key(e: Enemies.Foe) -> String: return EggArt.key(e.k.look)
static func extras() -> void:
	KeepsakeArt.mesh("kk_egg_fried", EggArt.fried, 0)
	for i in EggArt.N: for j in 2: KeepsakeArt.mesh("kk_egg_bit%d_%d" % [i, j], func(k: ArtKit) -> void: EggArt.bit(k, i, j), 1)

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var i := posmod(int(opts.get("look", 0)), EggArt.N); k.look = i; var key := EggArt.key(i)
	k.root = KeepsakeArt.joint(e.g, Vector3.ZERO); k.bod = KeepsakeArt.joint(k.root, Vector3(0.0, 0.42, 0.0))
	k.egg_mi = KeepsakeArt.part(e, k.bod, key + "_egg", func(a: ArtKit) -> void: EggArt.egg(a, i), Transform3D(Basis.IDENTITY, Vector3(0.0, -0.42, 0.0)))
	KeepsakeArt.part(e, k.bod, key + "_cape", func(a: ArtKit) -> void: EggArt.cape(a, i), Transform3D(Basis.IDENTITY, Vector3(0.0, -0.42, 0.0)), true)
	k.legs = []
	for s: float in [-1.0, 1.0]: var j := KeepsakeArt.joint(k.root, Vector3(s * 0.19, 0.43, 0.0)); KeepsakeArt.part(e, j, "kk_egg_leg", EggArt.leg); (k.legs as Array).push_back(j)
	k.arm = KeepsakeArt.joint(k.bod, Vector3(0.43, 0.5, 0.06)); k.arm_mi = KeepsakeArt.part(e, k.arm, key + "_arm", func(a: ArtKit) -> void: EggArt.arm(a, i))
	k.sh = KeepsakeArt.joint(k.bod, Vector3(-0.42, 0.48, 0.1)); KeepsakeArt.part(e, k.sh, "kk_egg_sharm", EggArt.shield_arm)
	k.pan_m = EggArt.pan_mat(); k.pan_j = KeepsakeArt.joint(k.bod, HOLD); k.pan_mi = KeepsakeArt.part(e, k.pan_j, key + "_pan", func(a: ArtKit) -> void: EggArt.pan(a, i), Transform3D.IDENTITY, false, k.pan_m)
	var st := KeepsakeArt.part(e, k.pan_j, key + "_pan", func(a: ArtKit) -> void: EggArt.pan(a, i)); st.visible = false; st.set_meta("far_only", true)   # (the pan of its far mesh)
	k.pan = true; k.heat = 0.0; k.cool = 0.0; k.guard = 1.0; k.gait = 0.0; k.pace = 0.0; k.sq = 0.0; k.ow = 0.0; k.shown = -1.0
	e.parts = PARTS.duplicate(true); e.eye_h = 1.2; e.muzzle = Vector3(0.0, 1.0, 0.6)
static func place(_t: ToyFoes, put: Callable, at: Callable) -> void:
	var C := ToyKitchen.COUNTER_Y
	var by := [[-20.0, -11.5, -61.0, -53.5, C], [11.5, 20.0, -61.0, -53.5, C], [-9.5, 9.5, -55.0, -52.8, C]]
	for i in 8: KitchenFoes.put_in(put, at, "panegg", [by[[0, 1, 2, 0, 1, 0, 1, 2][i]], by[(i + 1) % 2]], {"look": i, "yaw": 0.0}, 2.6, 0.7)

# ---------------- its mind ----------------
static func act(_t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; k.pace = 0.0; k.cool = float(k.cool) + dt
	if KitchenFoes.up(e): _air(e, dt); return
	if float(k.cool) > 0.5 and bool(k.pan): k.heat = maxf(0.0, float(k.heat) - dt * 0.35)
	if float(k.ow) > 0.0:   # (blowing on its hands, hopping)
		k.ow = float(k.ow) - dt; e.yaw += dt * 5.0 * sin(float(k.t) * 5.0); KitchenFoes.walk(e, Vector2(sin(e.yaw), cos(e.yaw)), 1.6, dt); return
	if not e.alert: KitchenFoes.stroll(e, dt, 0.6, 2.5); return
	if KitchenFoes.doing(e, "lance") or KitchenFoes.doing(e, "bash"):
		var A: Dictionary = LANCE if KitchenFoes.doing(e, "lance") else BASH
		if not KitchenFoes.due(e): KitchenFoes.turn(e, face_yaw, 4.0, dt); KitchenFoes.ground(e, 0.0, 0.0, dt); return
		if not bool(k.get("hitdone", false)):   # (the strike: a step in, its reach before it)
			k.hitdone = true; k.after = KitchenFoes.now() + float(A.after); LivingFx.sfx_near("toy_k_whoosh", e.pos, 0.7, 0.03, 1.0 if A == LANCE else 0.8)
			if dist < float(A.reach) + Player.R and LivingFoes.faces(e, to, 0.75) and absf(KitchenFoes.tf.player.pos.y - e.pos.y) < 1.6:
				if KitchenFoes.hit_you(e, A.dmg, e.pos, A.kb):
					KitchenFoes.note("knight hit")
					if A == BASH: LivingFx.sfx_near("toy_k_pan", e.pos, 1.0, 0.03)
		var u := (KitchenFoes.now() - float(k.strike)) / float(A.after)
		KitchenFoes.walk(e, Vector2(sin(e.yaw), cos(e.yaw)), 5.0 * maxf(0.0, 1.0 - u * 3.0), dt, 0.6)
		if KitchenFoes.now() >= float(k.after): KitchenFoes.done(e, A.rest); k.hitdone = false
		return
	KitchenFoes.turn(e, face_yaw, 3.4 if bool(k.pan) else 6.0, dt)   # (slow to turn behind its pan: go round it)
	if KitchenFoes.after(e, to, dist, e.speed, dt): return
	var level := absf(KitchenFoes.tf.player.pos.y - e.pos.y) < 1.6
	if KitchenFoes.able(e) and level and e.los:
		if bool(k.pan) and dist < float(BASH.far) and KitchenFoes.rng.randf() < 0.5: k.hitdone = false; KitchenFoes.start(e, "bash", BASH.wind, "glint", KitchenFoes.world_of(e, Vector3(0.0, 1.0, 0.7)), 0.9); return
		if dist < float(LANCE.far): k.hitdone = false; KitchenFoes.start(e, "lance", LANCE.wind, "glint", KitchenFoes.world_of(e, Vector3(0.4, 0.9, 1.2)), 0.8); return
	if dist > 2.0:
		var sp := e.speed * (0.8 if bool(k.pan) else 1.5) * KitchenFoes.run(dist); k.pace = sp
		KitchenFoes.walk(e, KitchenFoes.way(e, to), sp, dt)
	else: KitchenFoes.ground(e, 0.0, 0.0, dt)
## through the air after you, and down with a clang
static func _air(e: Enemies.Foe, dt: float) -> void:
	if KitchenFoes.flight(e, dt, KitchenFoes.JUMP.g, 0.2): LivingFx.sfx_near("toy_k_pan", e.pos, 0.7, 0.05, 1.15); KitchenFoes.dust(e.pos, 6, 2.4, 0.7)
static func stunned(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	if KitchenFoes.up(e): _air(e, dt)
	else: KitchenFoes.ground(e, 0.0, 0.0, dt)
static func guarding(e: Enemies.Foe) -> bool: return bool(e.k.pan) and float(e.k.guard) > 0.5 and float(e.k.stun) <= 0.0
## too hot to hold: the pan goes down, and it dances
static func _let_go(e: Enemies.Foe) -> void:
	var k := e.k; k.pan = false; KitchenFoes.cancel(e); k.ow = OW; KitchenFoes.note("pan dropped"); k.v = Vector3.ZERO; LivingFx.sfx_near("toy_k_sizzle", e.pos, 1.0); LivingFx.sfx_near("toy_k_pan", e.pos, 0.9)
	var b: ToyBreak = KitchenFoes.tf.brk; var f := Vector3(sin(e.yaw), 0.0, cos(e.yaw)); KitchenFoes.tf.near(e)
	if b.on() and e.g.visible: KitchenBreak.piece(b, k.pan_mi, f * 2.2 + Vector3(0.0, 3.4, 0.0), Vector3(-5.0, 2.0, 0.0), "metal")
	else: (k.pan_mi as Node3D).visible = false
	KitchenHaze.steam(KitchenFoes.world_of(e, Vector3(0.0, 1.0, 0.6)), Vector3.UP, 1.6, 6, 0.6, 0.5)

static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, _weak: bool, _part: Dictionary, cause: String) -> float:
	var k := e.k; var blast: bool = KitchenFoes.tf.en.blast; var fire := KitchenFoes.fire(e, cause)
	if guarding(e) and not blast and cause != "dust":
		if cause == "": e.burn_t = 0.0; return -1.0 if fire else dmg   # (what its pan kept off it does not burn it)
		if LivingFoes.from_front(e, dir, HALF):
			var pt := KitchenFoes.world_of(e, Vector3(-0.08, 0.8, 0.68))
			if fire:
				k.heat = float(k.heat) + dmg / (400.0 * HOT); k.cool = 0.0; e.burn_t = 0.0   # (the whole of its flame is 400 a second)
				if float(k.heat) >= 1.0: _let_go(e)
				return -1.0
			if cause == "shotgun":
				if float(k.heat) > 0.25: KitchenHaze.steam(pt, Vector3.UP, 1.4, 3, 0.5, 0.45); LivingFx.sfx_near("toy_k_sizzle", pt, 0.5, 0.2)
				k.heat = maxf(0.0, float(k.heat) - 0.12)
			var hard := clampf(dmg / 60.0, 0.4, 1.6); kick(k, "push", 5.0 * hard); KitchenFoes.note("turned"); var p := at if at.distance_to(pt) < 1.4 else pt
			LivingFx.sfx_near("toy_k_ricochet", p, clampf(0.4 + dmg / 130.0, 0.4, 1.0), 0.05, KitchenFoes.fx_rng.randf_range(0.92, 1.1))
			if _t.fx != null: _t.fx.sparks(p, 7, [1.0, 0.85, 0.5], 4.0)
			if cause == "ruler": KitchenFoes.stun(e, 0.7); k.guard = 0.0   # (a good whack on the pan: it reels, its pan aside)
			return -1.0
	if fire: return dmg * 1.4
	return maxf(dmg, e.hp + 1.0) if dmg >= 9.0 else dmg   # (nothing before it: one hit cracks it)
static func stuff(e: Enemies.Foe, _part: Dictionary) -> Array: return ["shell", Color(str(EggArt.LOOKS[e.k.look].egg))]

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var sp := float(k.pace); var bod: Node3D = k.bod; var arm: Node3D = k.arm; var pj: Node3D = k.pan_j; var sh: Node3D = k.sh; var ow := float(k.ow) > 0.0
	k.gait = float(k.gait) + dt * (3.0 + sp * 2.6) * (1.0 if sp > 0.05 else (4.0 if ow else 0.0)); var g := float(k.gait); var amp := clampf(sp / 2.5, 0.0, 1.0) if not ow else 1.0
	for s in 2: (k.legs[s] as Node3D).rotation.x = sin(g + PI * s) * 0.6 * amp
	var stunned_ := float(k.stun) > 0.0; bod.position = Vector3(0.0, 0.42 + absf(sin(g)) * (0.05 if not ow else 0.22) * amp, 0.0); bod.rotation = Vector3(0.05 * amp, 0.0, sin(g) * 0.09 * amp + (0.2 * sin(float(k.t) * 14.0) if stunned_ else 0.0))
	# where the pan and the lance are: guarding, winding up, struck out
	var u := KitchenFoes.wound(e); var lance := KitchenFoes.doing(e, "lance"); var bash := KitchenFoes.doing(e, "bash"); var out := KitchenFoes.due(e) and (lance or bash); var want := 1.0
	if (lance and u > 0.55) or out or stunned_: want = 0.0
	k.guard = move_toward(float(k.guard), want, dt * (7.0 if want < 0.5 else 3.2)); var gd := float(k.guard); var push := clampf(spring(k, "push", 0.0, 30.0, 0.3, dt), -0.3, 0.3)
	var hold := HOLD.lerp(Vector3(-0.72, 0.16, 0.2), 1.0 - gd); var turn := Vector3(0.0, -1.15 * (1.0 - gd), 0.12 * sin(float(k.t) * 2.0 + float(k.ph)))
	if bash: hold = Vector3(-0.1, 0.3, 0.62 - 0.34 * u if not out else 1.05); turn = Vector3(-0.35 * u if not out else 0.25, 0.0, 0.0)
	pj.position = pj.position.lerp(hold - Vector3(0.0, 0.0, push), 1.0 - exp(-dt * 20.0)); pj.rotation = pj.rotation.lerp(turn + Vector3(push * 0.8, 0.0, 0.0), 1.0 - exp(-dt * 16.0)); pj.visible = bool(k.pan)
	sh.rotation = sh.rotation.lerp(Vector3(0.0, -0.9 * (1.0 - gd), 0.0) if bool(k.pan) else Vector3(-1.2 - 0.3 * sin(float(k.t) * 9.0) if ow else 0.5, 0.0, 0.0), 1.0 - exp(-dt * 12.0))
	var ar := Vector3(-0.35 + 0.05 * sin(float(k.t) * 2.3), 0.0, 0.0)
	if ow: ar = Vector3(-1.4 - 0.4 * sin(float(k.t) * 11.0), 0.4, 0.0)
	elif lance: ar = Vector3(-0.75 * u, 0.25 * u, 0.0) if not out else Vector3(0.06, -0.12, 0.0)
	arm.rotation = arm.rotation.lerp(ar, 1.0 - exp(-dt * (26.0 if out else 14.0))); arm.position = Vector3(0.43, 0.5, 0.06 + (-0.2 * u if lance and not out else (0.42 if lance and out else 0.0)))
	# the pan as hot as it is
	var h := clampf(float(k.heat), 0.0, 1.0); var hh := snappedf(h, 0.05)
	if bool(k.pan) and hh != float(k.shown): k.shown = hh; RaceArt.set_glow(k.pan_m, 1, Color("ff1a02").lerp(Color("ff5a10"), hh * hh), 1.15 * hh)
	if h > 0.4 and bool(k.pan) and KitchenFoes.fx_rng.randf() < dt * 7.0 * h: KitchenHaze.puff(KitchenFoes.world_of(e, Vector3(-0.1, 1.3, 0.62)), Vector3(0.0, 1.1, 0.0), 0.8, 0.15, 0.6, Color(0.85, 0.85, 0.88, 0.28))
static func skinned(e: Enemies.Foe, fl: bool, _wet: bool, _ch: int) -> void: (e.k.pan_m as ShaderMaterial).set_shader_parameter("skin_mul", Vector3.ONE * (1.25 if fl else 1.0))

# ---------------- broken ----------------
## the shell in pieces, its things about it, and a fried egg where it stood
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var i: int = k.look; var mid := KitchenFoes.world_of(e, Vector3(0.0, 0.95, 0.0)); var ec := Color(str(EggArt.LOOKS[i].egg))
	KitchenBreak.burst(b, mid, ec, 14, 3.6, 0.07); KitchenBreak.burst(b, mid, Color("ffb01e"), 8, 3.0, 0.06)
	for j in 4: var a := TAU * j / 4.0 + 0.4; KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_egg_bit%d_%d" % [i, j % 2], func(kk: ArtKit) -> void: EggArt.bit(kk, i, j % 2), 1), Transform3D(Basis(Vector3(cos(a), 0.0, sin(a)), 1.2), mid + Vector3(cos(a), 0.2 * j - 0.2, sin(a)) * 0.35), KitchenBreak.fling(b, d, 2.2, 4.0, 2.6), KitchenBreak.spin(b, 9.0), "plastic")
	KitchenBreak.piece(b, k.arm_mi, KitchenBreak.fling(b, d, 2.0, 4.6, 1.6), KitchenBreak.spin(b, 7.0), "metal")
	if bool(k.pan): KitchenBreak.piece(b, k.pan_mi, KitchenBreak.fling(b, d, 2.4, 3.6, 1.4), KitchenBreak.spin(b, 6.0), "metal")
	KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_egg_fried", EggArt.fried, 0), Transform3D(Basis(Vector3.UP, e.yaw), e.pos + Vector3(0.0, 0.5, 0.0)), Vector3(d.x * 0.8, 2.6, d.z * 0.8), Vector3(0.0, 2.5, 0.0), "cloth")
	e.g.visible = false; LivingFx.sfx_near("toy_k_egg_crack", mid, 1.0, 0.03)
