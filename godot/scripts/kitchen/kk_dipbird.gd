class_name KkDipbird
extends KkBase
## The kitchen's dipping birds (1.101.0): three, by the sink, each before its cup. Its red draught climbs its neck; when it is
## up at its head it comes down on you, its neck stretching, beak first. Farther off it turns to its cup, drinks and flings the
## water at you. It lives on that cup: break it and the bird rocks to a stop, and everything hurts it twice

const PARTS := [{"id": "bulb", "o": Vector3(0.0, 0.78, 0.0), "r": 0.54, "mult": 1.0}, {"id": "neck", "o": Vector3(0.0, 1.9, 0.0), "o2": Vector3(0.0, 3.3, 0.0), "r": 0.2, "mult": 1.0}, {"id": "head", "o": Vector3(0.0, 3.75, 0.05), "r": 0.52, "mult": 2.0, "weak": true}, {"id": "cup", "o": Vector3(0.0, 0.75, 1.72), "r": 0.72, "mult": 1.0}]
const PECK := {"far": 4.6, "wind": 1.0, "reach": 3.4, "r": 1.7, "dmg": 55.0, "kb": 9.0, "after": 0.75, "rest": 1.2}
const FLICK := {"far": 44.0, "dip": 1.0, "wind": 0.55, "drops": 7, "dmg": 13.0, "after": 0.4, "rest": 1.2}
const CUP_HP := 150.0
const DRY := 2.0                  # its cup gone: what every hit does to it
const TURN := 1.9                 # how fast it goes round on its feet

static func variants() -> Array:
	var out: Array = []
	for i in DipArt.N: out.push_back({"look": i})
	return out
static func far_key(_e: Enemies.Foe) -> String: return ""
static func extras() -> void: for j in 3: KeepsakeArt.mesh("kk_dip_shard%d" % j, func(k: ArtKit) -> void: DipArt.shard(k, j), 1)

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var i := posmod(int(opts.get("look", 0)), DipArt.N); k.look = i; var key := DipArt.key(i); k.red = DipArt.red_mat()
	k.root = KeepsakeArt.joint(e.g, Vector3.ZERO); k.stand_mi = KeepsakeArt.part(e, k.root, key + "_stand", func(a: ArtKit) -> void: DipArt.stand(a, i))
	k.sw = KeepsakeArt.joint(k.root, Vector3(0.0, DipArt.P, 0.0)); k.swing_mi = KeepsakeArt.part(e, k.sw, key + "_swing", func(a: ArtKit) -> void: DipArt.swing(a, i)); KeepsakeArt.part(e, k.sw, "kk_dip_draught", DipArt.draught, Transform3D.IDENTITY, false, k.red)
	k.col = KeepsakeArt.joint(k.sw, Vector3(0.0, DipArt.BULB + 0.3, 0.0)); KeepsakeArt.part(e, k.col, "kk_dip_column", DipArt.column, Transform3D.IDENTITY, false, k.red)
	k.nk = KeepsakeArt.joint(k.sw, Vector3.ZERO); var g1 := KeepsakeArt.part(e, k.nk, "kk_dip_neck", DipArt.neck, Transform3D.IDENTITY, false, DipArt.neck_mat()); var g2 := KeepsakeArt.part(e, k.sw, "kk_dip_bulb", DipArt.bulb, Transform3D.IDENTITY, false, DipArt.glass_mat())
	k.hd = KeepsakeArt.joint(k.sw, Vector3(0.0, DipArt.LONG, 0.0)); k.head_mi = KeepsakeArt.part(e, k.hd, key + "_head", func(a: ArtKit) -> void: DipArt.head(a, i))
	k.cup = KeepsakeArt.joint(e.g, Vector3.ZERO); var at := Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, DipArt.CUP_AT)); var g3 := KeepsakeArt.part(e, k.cup, "kk_dip_cupw", DipArt.cup_water, at, false, DipArt.water_mat()); k.things_mi = KeepsakeArt.part(e, k.cup, "kk_dip_cupt", DipArt.cup_things, at); var g4 := KeepsakeArt.part(e, k.cup, "kk_dip_cupg", DipArt.cup_glass, at, false, DipArt.glass_mat())
	for g: MeshInstance3D in [g1, g2, g3, g4]: g.set_meta("no_cast", true)
	k.glass = [g1, g2]; k.water_mi = g3; k.cupg_mi = g4; k.front = float(opts.get("yaw", 0.0)); k.cup_hp = CUP_HP; k.dry = false; k.th = 0.1; k.len = DipArt.LONG; k.fill = 0.25; k.rock = 1.0; k.dips = 0.0; k.reach = 3.6
	e.parts = PARTS.duplicate(true); e.eye_h = 3.6; e.muzzle = Vector3(0.0, 3.5, 0.9)
static func place(_t: ToyFoes, put: Callable, at: Callable) -> void:
	var C := ToyKitchen.COUNTER_Y; var by := [[56.6, 57.6, -15.6, -14.6, C], [55.6, 56.8, -38.4, -37.2, C], [56.4, 57.6, 3.4, 4.6, C]]
	for i in 3: KitchenFoes.put_in(put, at, "dipbird", [by[i], [54.0, 60.0, [-16.0, -40.0, 2.0][i], [-14.0, -36.0, 10.0][i], C]], {"look": i, "yaw": -PI / 2.0}, 3.0, 1.0)

# ---------------- its mind ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var home: Vector3 = k.home; e.pos.x = home.x; e.pos.z = home.z; KitchenFoes.ground(e, 0.0, 0.0, dt); _cup_out(t.player if t.en.crew == null else t.en.crew.you, e); k.th_to = 0.1; k.len_to = DipArt.LONG; var now := KitchenFoes.now()
	if bool(k.dry): k.rock = maxf(0.0, float(k.rock) - dt * 0.4); k.fill = move_toward(float(k.fill), 0.0, dt * 0.5); return   # (rocking to a stop)
	match str(k.verb):
		"peck":
			if not KitchenFoes.due(e):
				var u := KitchenFoes.wound(e); KitchenFoes.turn(e, atan2((k.spot as Vector3).x - e.pos.x, (k.spot as Vector3).z - e.pos.z), 6.0, dt); k.fill = lerpf(0.25, 1.0, u); k.th_to = -0.45 * smoothstep(0.0, 0.7, u); return
			if not bool(k.get("hitdone", false)): k.hitdone = true; _down(t, e)
			k.th_to = k.th_hit; k.len_to = k.len_hit; k.fill = move_toward(float(k.fill), 0.25, dt * 1.6)
			if now > float(k.strike) + 0.26: k.th_to = 0.1; k.len_to = DipArt.LONG
			if now > float(k.strike) + float(PECK.after): k.hitdone = false; KitchenFoes.done(e, PECK.rest)
			return
		"drink":   # round to its cup, and down into it
			KitchenFoes.turn(e, k.front, TURN * 1.6, dt)
			if absf(angle_difference(e.yaw, k.front)) > 0.12: k.from = now; k.strike = now + float(FLICK.dip); return
			k.th_to = 1.76
			if KitchenFoes.wound(e) > 0.35 and not bool(k.get("sip", false)): k.sip = true; LivingFx.sfx_near("toy_k_drink", e.pos, 0.9); _ripple(e)
			if KitchenFoes.due(e): k.sip = false; KitchenFoes.start(e, "flick", FLICK.wind, "glint", KitchenFoes.world_of(e, Vector3(0.0, 3.8, 0.4)), 1.1)
			return
		"flick":
			if not KitchenFoes.due(e): KitchenFoes.turn(e, face_yaw, 7.0, dt); k.th_to = -0.5; return
			if not bool(k.get("hitdone", false)): k.hitdone = true; _fling(t, e)
			k.th_to = 0.95
			if now > float(k.strike) + float(FLICK.after): k.hitdone = false; KitchenFoes.done(e, FLICK.rest)
			return
	if not e.alert:   # nodding away into its cup, as they do
		KitchenFoes.turn(e, k.front, TURN, dt); k.dips = float(k.dips) + dt
		var c := fmod(float(k.dips) + float(k.ph), 7.0)
		if c > 5.4: k.th_to = 1.76 if c > 5.7 else 0.7
		return
	KitchenFoes.turn(e, face_yaw, TURN, dt); k.fill = move_toward(float(k.fill), 0.25, dt)
	if not KitchenFoes.able(e): return
	if dist < float(PECK.far) and absf(t.player.pos.y - e.pos.y) < 2.4:
		var f := to / maxf(dist, 0.01); var far := clampf(dist, 1.5, PECK.reach); k.spot = Vector3(e.pos.x + f.x * far, e.pos.y, e.pos.z + f.y * far); var hit := aim(far); k.th_hit = hit.x; k.len_hit = hit.y; k.hitdone = false
		KitchenFoes.start(e, "peck", PECK.wind, "ring", (k.spot as Vector3) + Vector3(0.0, 0.05, 0.0), PECK.r); LivingFx.sfx_near("toy_k_gurgle", e.pos, 1.0)
	elif dist < float(FLICK.far) and e.los: k.hitdone = false; k.sip = false; KitchenFoes.start(e, "drink", FLICK.dip)
## how far over it goes and how long its neck grows for the tip of its beak to come down `far` before it: [angle, length]
static func aim(far: float) -> Vector2:
	var a := 1.75; var b := 2.7; var ln := 0.0
	for i in 18:
		var th := (a + b) * 0.5; ln = (DipArt.P - DipArt.BEAK * sin(th)) / -cos(th)
		if ln * sin(th) + DipArt.BEAK * cos(th) > far: a = th
		else: b = th
	return Vector2((a + b) * 0.5, clampf(ln, 1.2, 4.6))
static func _down(_t: ToyFoes, e: Enemies.Foe) -> void:
	var at: Vector3 = e.k.spot; LivingFoes.thud(at, 0.6); LivingFx.sfx_near("toy_k_peck", at, 1.0, 0.03); KitchenFoes.dust(at, 9, 3.6); KitchenFoes.note("peck")
	if KitchenFoes.reaches(at, PECK.r, 1.6) and KitchenFoes.hit_you(e, PECK.dmg, e.pos, PECK.kb, "head"): KitchenFoes.note("peck hit")
## the water off its beak at you, in drops
static func _fling(t: ToyFoes, e: Enemies.Foe) -> void:
	var from := KitchenFoes.world_of(e, Vector3(0.0, 3.5, 1.1)); var at := t.player.pos + Vector3(0.0, 1.0, 0.0) + t.player.vel * Vector3(0.45, 0.0, 0.45); LivingFx.sfx_near("toy_k_flick", from, 1.0); KitchenFoes.note("flick")
	for j in int(FLICK.drops):
		var o := Vector3(KitchenFoes.rng.randf_range(-1.0, 1.0), KitchenFoes.rng.randf_range(-0.3, 0.6), KitchenFoes.rng.randf_range(-1.0, 1.0)) * (0.15 if j == 0 else 1.5); var q := at + o
		KitchenShots.fire("drop", e, from + Vector3(o.x, 0.0, o.z) * 0.15, KitchenShots.lob(from, q, clampf(from.distance_to(q) / 17.0, 0.35, 1.5), 13.0), {"dmg": FLICK.dmg})
	KitchenBreak.burst(t.brk, from, Color(0.7, 0.88, 1.0), 10, 3.4, 0.05)
static func cup_at(e: Enemies.Foe) -> Vector3: var y := float(e.k.front); return e.pos + Vector3(sin(y) * DipArt.CUP_AT, 0.75, cos(y) * DipArt.CUP_AT)
## you do not stand in its cup, which stays where it is whichever way the bird has turned (Enemies._keep_out: out of the bird)
static func _cup_out(pl: Player, e: Enemies.Foe) -> void:
	if bool(e.k.dry) or pl.pos.y > e.pos.y + DipArt.CUP_H * 0.92 or pl.pos.y + Player.HEIGHT < e.pos.y: return
	var c := cup_at(e); var d := Vector2(pl.pos.x - c.x, pl.pos.z - c.z); var r := DipArt.CUP_R + Player.R + Enemies.KEEP_PAD
	if d.length() >= r: return
	var out := (d.normalized() if d.length() > 0.01 else Vector2(sin(float(e.k.front)), cos(float(e.k.front)))) * (r - d.length())
	pl.pos = Phys.move_xz(pl.pos, out.x, out.y, Player.R, Player.HEIGHT, 0.0)[0]
static func _ripple(e: Enemies.Foe) -> void: KitchenBreak.burst(KitchenFoes.tf.brk, cup_at(e) + Vector3(0.0, 0.5, 0.0), Color(0.7, 0.88, 1.0), 6, 2.0, 0.04)
## its cup goes: water and glass over the counter, and it has nothing to live on
static func _smash(e: Enemies.Foe) -> void:
	var k := e.k; k.dry = true; KitchenFoes.cancel(e); KitchenFoes.note("cup broken"); var c := cup_at(e); var b: ToyBreak = KitchenFoes.tf.brk; (k.cup as Node3D).visible = false; e.parts[3].off = true
	if KitchenFoes.tf.fx != null: KitchenFoes.tf.fx.splash(c)
	LivingFx.sfx_near("toy_k_glassbreak", c, 1.0); KitchenBreak.burst(b, c, Color(0.62, 0.85, 1.0), 22, 4.0, 0.06); KitchenBreak.burst(b, c, Color("eefaff"), 14, 4.6, 0.045)
	if b.on() and e.g.visible:
		for j in 6: var a := TAU * j / 6.0; KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_dip_shard%d" % (j % 3), func(kk: ArtKit) -> void: DipArt.shard(kk, j % 3), 1), Transform3D(Basis(Vector3(cos(a), 0.0, sin(a)), 1.2), c + Vector3(cos(a), 0.3 * (j % 3) - 0.2, sin(a)) * 0.5), Vector3(cos(a) * 2.6, 2.8 + j % 3, sin(a) * 2.6), KitchenBreak.spin(b, 9.0), "brick", DipArt.glass_mat())
		KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_peng_puddle", PenguinArt.puddle, 1), Transform3D(Basis().scaled(Vector3(2.0, 1.0, 2.0)), Vector3(c.x, e.pos.y + 0.04, c.z)), Vector3.ZERO, Vector3.ZERO, "cloth")

static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, _dir: Vector3, _weak: bool, part: Dictionary, _cause: String) -> float:
	var k := e.k; var blast: bool = KitchenFoes.tf.en.blast
	if not bool(k.dry) and (str(part.get("id", "")) == "cup" or (blast and at.distance_to(cup_at(e)) < 3.2)):
		k.cup_hp = float(k.cup_hp) - dmg; LivingFx.sfx_near("toy_k_hit_glass", at, 0.8, 0.05); KitchenBreak.chips(KitchenFoes.tf.brk, at, Vector3.UP, "glass", Color("e4f6ff"), false, dmg)
		if float(k.cup_hp) <= 0.0: _smash(e)
		if not blast: return -1.0
	return dmg * (DRY if bool(k.dry) else 1.0)
static func stuff(e: Enemies.Foe, part: Dictionary) -> Array: return ["cloth", Color(str(DipArt.LOOKS[e.k.look].head))] if str(part.get("id", "")) == "head" else ["glass", Color("ff8a94")]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void: kick(e.k, "nod", clampf(dmg * 0.035, 0.5, 3.0) * signf(dir.dot(Vector3(sin(e.yaw), 0.0, cos(e.yaw))) + 0.001) * (1.4 if weak else 1.0))

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var tt := float(k.t) + float(k.ph); var to := float(k.get("th_to", 0.1)); var fast := 34.0 if KitchenFoes.doing(e, "peck") and KitchenFoes.due(e) and to > 1.0 else (15.0 if str(k.verb) != "" else 5.0); var rock := float(k.rock)
	k.th = lerpf(float(k.th), to if not bool(k.dry) else 0.34, 1.0 - exp(-dt * fast)); k.len = lerpf(float(k.len), float(k.get("len_to", DipArt.LONG)), 1.0 - exp(-dt * (30.0 if fast > 20.0 else 9.0)))
	var nod := clampf(spring(k, "nod", 0.0, 7.0, 0.12, dt), -0.5, 0.5); var th := float(k.th) + nod + 0.13 * sin(tt * 2.6) * rock * (1.0 if str(k.verb) == "" else 0.25); var ln := float(k.len)
	(k.sw as Node3D).rotation.x = th; (k.nk as Node3D).scale = Vector3(1.0 - 0.09 * (ln - DipArt.LONG), ln, 1.0 - 0.09 * (ln - DipArt.LONG)); (k.hd as Node3D).position.y = ln; (k.cup as Node3D).rotation.y = float(k.front) - e.yaw
	var fl := clampf(float(k.fill), 0.0, 1.0); (k.col as Node3D).scale = Vector3(1.0, maxf(0.02, (ln - DipArt.BULB - 0.35) * fl), 1.0); var hot := snappedf(clampf((fl - 0.3) / 0.7, 0.0, 1.0), 0.05)
	if hot != float(k.get("hs", -1.0)): k.hs = hot; RaceArt.set_glow(k.red, 1, Color("ff1a2c"), 0.12 + 0.9 * hot)
	(k.hd as Node3D).rotation.x = -0.25 * sin(th) if bool(k.dry) or th < 1.0 else 0.0; (k.root as Node3D).position.x = 0.03 * sin(tt * 31.0) * hot
	var c := cos(th); var s := sin(th); var q: Array = e.parts; q[0].o = Vector3(0.0, DipArt.P + DipArt.BULB * c, DipArt.BULB * s); q[1].o2 = Vector3(0.0, DipArt.P + (ln - 0.35) * c, (ln - 0.35) * s); q[2].o = Vector3(0.0, DipArt.P + (ln + 0.1) * c - 0.05 * s, (ln + 0.1) * s + 0.05 * c)
	var y := float(k.front) - e.yaw; q[3].o = Vector3(sin(y) * DipArt.CUP_AT, 0.75, cos(y) * DipArt.CUP_AT)
static func skinned(e: Enemies.Foe, fl: bool, _wet: bool, _ch: int) -> void: (e.k.red as ShaderMaterial).set_shader_parameter("skin_mul", Vector3.ONE * (1.25 if fl else 1.0))

# ---------------- broken ----------------
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var P := DipArt.P; var mid := KitchenFoes.world_of(e, Vector3(0.0, P, 0.0)); var bulb := KitchenFoes.world_of(e, e.parts[0].o)
	KitchenBreak.burst(b, bulb, Color(DipArt.RED), 34, 5.0, 0.075); KitchenBreak.burst(b, mid, Color("eefaff"), 26, 5.4, 0.05); LivingFx.sfx_near("toy_k_glassbreak", mid, 1.0, 0.0, 0.8)
	KitchenBreak.piece(b, k.head_mi, KitchenBreak.fling(b, d, 2.6, 7.0, 1.6), KitchenBreak.spin(b, 7.0), "plastic"); KitchenBreak.piece(b, k.stand_mi, d * 1.4 + Vector3(0.0, 1.6, 0.0), Vector3(d.z, 0.0, -d.x) * 2.4, "plastic"); KitchenBreak.piece(b, k.swing_mi, KitchenBreak.fling(b, d, 1.6, 3.4, 2.0), KitchenBreak.spin(b, 6.0), "metal")
	for j in 9: var a := TAU * j / 9.0; KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_dip_shard%d" % (j % 3), func(kk: ArtKit) -> void: DipArt.shard(kk, j % 3), 1), Transform3D(Basis(Vector3(cos(a), 0.3, sin(a)).normalized(), 1.7).scaled(Vector3.ONE * 1.4), bulb + Vector3(cos(a), 0.25 * (j % 4), sin(a)) * 0.6), KitchenBreak.fling(b, d, 2.0, 4.2, 3.6), KitchenBreak.spin(b, 10.0), "brick", DipArt.glass_mat())
	if not bool(k.dry):   # (its cup, with nobody to drink from it, tips over)
		KitchenBreak.piece(b, k.things_mi, KitchenBreak.fling(b, d, 1.0, 2.6, 1.0), KitchenBreak.spin(b, 4.0), "plastic"); KitchenBreak.burst(b, cup_at(e), Color(0.62, 0.85, 1.0), 14, 3.0, 0.06)
	e.g.visible = false
