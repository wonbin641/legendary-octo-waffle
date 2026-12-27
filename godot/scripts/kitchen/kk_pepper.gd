class_name KkPepper
extends KkBase
## The kitchen's pepper pots (1.101.0): eight, on the table and the floor. One tips up and shakes its pepper out at where you
## stand: a cloud that hangs there, and in it you sneeze and your aim jumps (KitchenHaze). Fire in a cloud sets it off, on
## whoever stands in it: yours to use when they crowd round. Its pepper gets up its own nose too: after three clouds it
## sneezes itself off its feet and sits there dizzy. Water clogs its holes. Broken, what was in it hangs where it stood

const PARTS := [{"id": "body", "o": Vector3(0.0, 0.85, 0.0), "o2": Vector3(0.0, 1.35, 0.0), "r": 0.52, "mult": 1.0}, {"id": "top", "o": Vector3(0.0, 2.05, 0.0), "r": 0.44, "mult": 1.8, "weak": true}]
const SHAKE := {"far": 17.0, "high": 11.0, "wind": 1.0, "pour": 0.55, "r": 3.0, "rest": 1.7}   # (high: how far over or under you it may stand)
const BUTT := {"far": 2.7, "wind": 0.5, "reach": 2.3, "dmg": 24.0, "kb": 7.0, "after": 0.4, "rest": 1.2}
const THREE := 3                  # clouds before its own nose goes
const ITCH := 1.0; const DIZZY := 2.8   # it feels it coming, and how long it sits there after
const CLOG := 4.5                 # wet, nothing comes out of it this long
const CLOUDS := 8                 # as many in the room at once
const HIPS := 0.36

static func variants() -> Array:
	var out: Array = []
	for i in PepperArt.N: out.push_back({"look": i})
	return out
static func far_key(e: Enemies.Foe) -> String: return PepperArt.key(e.k.look)
static func extras() -> void:
	for i: int in [2, 3, 4, 6]: for j in 3: KeepsakeArt.mesh("kk_pepper_shard%d_%d" % [i, j], func(k: ArtKit) -> void: PepperArt.shard(k, i, j), 1)

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var i := posmod(int(opts.get("look", 0)), PepperArt.N); k.look = i; var L: Dictionary = PepperArt.LOOKS[i]; var key := PepperArt.key(i)
	k.root = KeepsakeArt.joint(e.g, Vector3.ZERO); k.bod = KeepsakeArt.joint(k.root, Vector3(0.0, HIPS, 0.0)); k.body_mi = KeepsakeArt.part(e, k.bod, key + "_body", func(a: ArtKit) -> void: PepperArt.body(a, i))
	if str(L.stuff) == "glass": k.gl = KeepsakeArt.part(e, k.bod, key + "_glass", func(a: ArtKit) -> void: PepperArt.glass(a, i), Transform3D.IDENTITY, false, CandyArt.glass_mat()); (k.gl as MeshInstance3D).set_meta("no_cast", true); (k.gl as MeshInstance3D).set_meta("no_far", true)
	k.top = KeepsakeArt.joint(k.bod, Vector3(0.0, float(L.neck), 0.0)); k.top_mi = KeepsakeArt.part(e, k.top, key + "_top", func(a: ArtKit) -> void: PepperArt.top(a, i))
	var q := PepperArt.on(i, 0.0, float(L.fy) - 0.06); k.nose = KeepsakeArt.joint(k.bod, (q[0] as Vector3) - Vector3(0.0, 0.0, 0.02)); KeepsakeArt.part(e, k.nose, "kk_pepper_nose", PepperArt.nose)
	k.arms = []; k.legs = []
	for s: float in [-1.0, 1.0]:
		var j := KeepsakeArt.joint(k.bod, Vector3(s * (PepperArt.wide(i, 0.78) - 0.02), 0.78, 0.04)); KeepsakeArt.part(e, j, "kk_pepper_arm%d" % (0 if s < 0.0 else 1), func(a: ArtKit) -> void: PepperArt.arm(a, s)); (k.arms as Array).push_back(j)
		var l := KeepsakeArt.joint(k.root, Vector3(s * 0.2, HIPS, 0.0)); KeepsakeArt.part(e, l, "kk_pepper_leg_" + str(L.shoe), func(a: ArtKit) -> void: PepperArt.leg(a, str(L.shoe))); (k.legs as Array).push_back(l)
	k.n = 0; k.clog = 0.0; k.gait = float(k.ph); k.pace = 0.0; k.itch = 0.0; k.tip = 0.0; k.grind = 0.0; k.sq = 0.0; k.lean = 0.0; k.aim = Vector3.ZERO
	e.parts = PARTS.duplicate(true); e.eye_h = 1.6; e.muzzle = Vector3(0.0, 1.9, 0.6)
static func place(_t: ToyFoes, put: Callable, at: Callable) -> void:
	var T := ToyKitchen.TABLE_Y
	for i in 3: KitchenFoes.put_in(put, at, "pepper", [[-14.5 + 11.0 * i, -7.0 + 9.0 * i, 31.0, 35.0, T], [-15.0, 15.0, 31.0, 40.0, T]], {"look": [4, 6, 0][i]}, 3.0, 0.7)
	for i in 5: KitchenFoes.put_in(put, at, "pepper", [[-34.0 + 15.0 * i, -26.0 + 15.0 * i, [6.0, 22.0, -22.0, 20.0, 2.0][i], [16.0, 28.0, -8.0, 27.0, 14.0][i], 0.0], [-40.0, 40.0, -40.0, 28.0, 0.0]], {"look": [1, 2, 3, 5, 7][i]}, 5.0, 0.8)

# ---------------- its mind ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; k.pace = 0.0; k.clog = maxf(0.0, float(k.clog) - dt)
	if KitchenFoes.up(e): KitchenFoes.flight(e, dt, 26.0, 0.3); return
	if not e.alert: KitchenFoes.stroll(e, dt, 0.7, 4.0); return
	if str(k.verb) != "" and str(k.verb) != "butt": KitchenFoes.ground(e, 0.0, 0.0, dt)
	match str(k.verb):
		"shake":   # leaning back with it
			var d: Vector3 = (k.aim as Vector3) - e.pos; KitchenFoes.turn(e, atan2(d.x, d.z), 5.0, dt)
			if KitchenFoes.due(e): k.verb = "pour"; k.from = KitchenFoes.now(); k.strike = KitchenFoes.now() + float(SHAKE.pour); LivingFx.sfx_near("toy_k_shake", e.pos, 1.0, 0.02, 0.92 + 0.04 * int(k.look))
			return
		"pour":
			_stream(e, dt)
			if KitchenFoes.due(e):
				KitchenHaze.pepper(k.aim, SHAKE.r); k.n = int(k.n) + 1; KitchenFoes.done(e, SHAKE.rest)
				if int(k.n) >= THREE: k.n = 0; KitchenFoes.start(e, "itch", ITCH); LivingFx.sfx_near("toy_k_sniff", e.pos, 0.9, 0.05, 1.3)
			return
		"itch":
			if KitchenFoes.due(e): _sneeze(e)
			return
		"butt":
			if not KitchenFoes.due(e): KitchenFoes.turn(e, face_yaw, 5.0, dt); KitchenFoes.ground(e, 0.0, 0.0, dt); return
			if not bool(k.get("hitdone", false)):
				k.hitdone = true; LivingFx.sfx_near("toy_k_whoosh", e.pos, 0.7, 0.03, 0.8)
				if KitchenFoes.strikes(e, dist, to, float(BUTT.reach) + Player.R, 0.8, 1.7) and KitchenFoes.hit_you(e, BUTT.dmg, e.pos, BUTT.kb): KitchenFoes.note("butt"); LivingFx.sfx_near("toy_k_bonk", e.pos, 0.9)
			KitchenFoes.walk(e, Vector2(sin(e.yaw), cos(e.yaw)), 3.0 if KitchenFoes.now() < float(k.strike) + 0.12 else 0.0, dt, 0.6)
			if KitchenFoes.now() > float(k.strike) + float(BUTT.after): KitchenFoes.done(e, BUTT.rest); k.hitdone = false
			return
	KitchenFoes.turn(e, face_yaw, 4.5, dt); var dy := t.player.pos.y - e.pos.y
	if KitchenFoes.able(e) and e.los:
		if dist < float(BUTT.far) and absf(dy) < 1.7: k.hitdone = false; KitchenFoes.start(e, "butt", BUTT.wind, "glint", KitchenFoes.world_of(e, Vector3(0.0, 1.9, 0.5)), 0.8); return
		var at := t.player.pos + Vector3(0.0, 1.2, 0.0)
		if dist < float(SHAKE.far) and absf(dy) < float(SHAKE.high) and float(k.clog) <= 0.0 and KitchenHaze.clouds.size() < CLOUDS and not KitchenHaze.in_pepper(at, 0.5):
			k.aim = at; KitchenFoes.start(e, "shake", SHAKE.wind, "ring", Vector3(at.x, KitchenFoes.under(t.player.pos), at.z), SHAKE.r); LivingFx.sfx_near("toy_k_uncap", e.pos, 0.7); return
	if KitchenFoes.after(e, to, dist, e.speed, dt): return   # (down off the table, or up on it, after you)
	var way := KitchenFoes.way(e, to)
	if e.los or e.pos.y > 1.0: KitchenFoes.circle(e, to, dist, 5.0, 9.0, e.speed, dt)
	else: KitchenFoes.walk(e, way, e.speed * KitchenFoes.run(dist), dt); k.pace = e.speed * KitchenFoes.run(dist)
## its pepper on its way: a stream of it from its top to where the cloud is to hang
static func _stream(e: Enemies.Foe, dt: float) -> void:
	var from := KitchenFoes.world_of(e, Vector3(0.0, 1.5, 1.6)); var d: Vector3 = (e.k.aim as Vector3) - from
	e.k.out = float(e.k.get("out", 0.0)) + dt * 46.0
	while float(e.k.out) >= 1.0:
		e.k.out = float(e.k.out) - 1.0; var g := KitchenFoes.fx_rng.randf_range(0.34, 0.5); var j := Vector3(KitchenFoes.fx_rng.randf_range(-0.9, 0.9), KitchenFoes.fx_rng.randf_range(-0.5, 0.9), KitchenFoes.fx_rng.randf_range(-0.9, 0.9))
		KitchenHaze.puff(from, d / 0.42 + j * 2.0, 0.55, 0.3, 1.5, Color(g * 1.12, g, g * 0.84, 0.55), 0.0, 1.2, -1, 1.0)
## its own pepper: it sneezes itself over backward and sits there
static func _sneeze(e: Enemies.Foe) -> void:
	var k := e.k; var f := Vector3(sin(e.yaw), 0.0, cos(e.yaw)); k.itch = 0.0; KitchenFoes.stun(e, DIZZY); LivingFx.sfx_near("toy_k_achoo", e.pos, 1.0, 0.0, 1.35); KitchenFoes.note("own sneeze")
	var back := Vector2(-f.x, -f.z); KitchenFoes.leap(e, -f * (5.0 if KitchenFoes.safe(e, back, 0.8, 2.6) else 0.5) + Vector3(0.0, 4.5, 0.0)); k.sq_v = -9.0
	for i in 8: KitchenHaze.puff(KitchenFoes.world_of(e, Vector3(0.0, 1.35, 0.7)), f * KitchenFoes.fx_rng.randf_range(4.0, 8.0) + Vector3(KitchenFoes.fx_rng.randf_range(-1.2, 1.2), KitchenFoes.fx_rng.randf_range(-0.5, 1.0), KitchenFoes.fx_rng.randf_range(-1.2, 1.2)), 0.6, 0.2, 1.0, Color(0.9, 0.93, 0.98, 0.35))
static func stunned(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	if KitchenFoes.up(e): KitchenFoes.flight(e, dt, 26.0, 0.3)
	else: KitchenFoes.ground(e, 0.0, 0.0, dt)

static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, _part: Dictionary, cause: String) -> float:
	var k := e.k
	if cause == "shotgun":   # wet pepper: nothing comes out
		if float(k.clog) <= 0.0: KitchenFoes.note("clogged"); LivingFx.sfx_near("toy_k_drip", e.pos, 0.6)
		k.clog = CLOG
		if KitchenFoes.doing(e, "shake") or KitchenFoes.doing(e, "pour"): KitchenFoes.done(e, 0.8); KitchenFoes.cancel(e)
	if float(k.stun) > 0.0: dmg *= 1.6
	return dmg * (1.3 if KitchenFoes.fire(e, cause) else 1.0)
static func stuff(e: Enemies.Foe, _part: Dictionary) -> Array: var L: Dictionary = PepperArt.LOOKS[e.k.look]; return [L.stuff, Color(str(L.c))]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void:
	var l := dir.dot(Vector3(cos(e.yaw), 0.0, -sin(e.yaw))); kick(e.k, "lean", signf(l if absf(l) > 0.05 else 1.0) * clampf(dmg * 0.03, 0.6, 2.6)); kick(e.k, "grind", clampf(dmg * 0.12, 2.0, 9.0) * (2.0 if weak else 1.0))

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var bod: Node3D = k.bod; var sp := float(k.pace); var st := float(k.stun) > 0.0; var tt := float(k.t) + float(k.ph)
	k.gait = float(k.gait) + dt * (2.0 + sp * 3.2) * (1.0 if sp > 0.05 else 0.0); var g := float(k.gait); var amp := clampf(sp / 2.0, 0.0, 1.0)
	var u := KitchenFoes.wound(e); var tip := 0.0; var jig := 0.0; var lift := 0.0; var itch := 0.0; var arm := 0.0
	match str(k.verb):
		"shake": tip = -0.42 * sin(minf(1.0, u * 1.4) * PI * 0.5); arm = u; lift = 0.06 * sin(tt * 30.0) * u
		"pour": tip = 1.5; jig = sin(tt * 44.0); arm = 1.0; lift = 0.5
		"itch": tip = -0.5 * u * u; itch = u; lift = 0.05 * sin(tt * 50.0) * u * u
		"butt": tip = -0.45 * u if not KitchenFoes.due(e) else 1.15
		"crouch": lift = -0.24 * u; tip = 0.14 * u
	if st: tip = -0.12; lift = -0.2 if not KitchenFoes.up(e) else 0.0
	k.tip = lerpf(float(k.tip), tip, 1.0 - exp(-dt * (22.0 if tip > 0.9 else 12.0))); k.itch = lerpf(float(k.itch), itch, 1.0 - exp(-dt * 14.0)); k.up_y = lerpf(float(k.get("up_y", 0.0)), lift, 1.0 - exp(-dt * 14.0))
	var sq := clampf(spring(k, "sq", 0.0, 17.0, 0.25, dt), -0.35, 0.35); var lean := clampf(spring(k, "lean", 0.0, 15.0, 0.22, dt), -0.4, 0.4)
	bod.position = Vector3(0.0, HIPS + float(k.up_y) + absf(sin(g)) * 0.07 * amp + jig * 0.1, jig * 0.06); bod.rotation = Vector3(float(k.tip) + jig * 0.12 + (0.1 * sin(tt * 5.0) if st else 0.0), 0.0, sin(g) * 0.12 * amp + lean + (0.16 * cos(tt * 5.0) if st else 0.0))
	bod.scale = Vector3(1.0 - sq * 0.4, 1.0 + sq + 0.012 * sin(tt * 2.2) + 0.1 * float(k.itch), 1.0 - sq * 0.4)
	for s in 2:
		var l: Node3D = k.legs[s]; l.rotation.x = sin(g + PI * s) * 0.6 * amp if not st else -1.35; l.position.y = HIPS + (float(k.up_y) if not st else -0.18)
		var a: Node3D = k.arms[s]; var side := -1.0 if s == 0 else 1.0
		a.rotation = a.rotation.lerp(Vector3(-1.9 * arm - 0.3 * sin(g + PI * s) * amp - (0.5 * float(k.itch)), 0.0, side * (0.1 + 0.5 * arm + 0.6 * float(k.itch) + (0.5 if st else 0.0))), 1.0 - exp(-dt * 14.0))
	var tj: Node3D = k.top; k.grind = float(k.grind); var mill: bool = PepperArt.LOOKS[k.look].mill; k.gv = lerpf(float(k.get("gv", 0.0)), 16.0 if (mill and str(k.verb) == "pour") else 0.0, 1.0 - exp(-dt * 12.0)) + float(k.get("grind_v", 0.0)) * 0.4; k.grind_v = 0.0
	k.grind = fposmod(float(k.grind) + float(k.gv) * dt, TAU); tj.rotation.y = float(k.grind) if mill else 0.08 * sin(float(k.grind) * 3.0)
	var ns := 1.0 + 0.95 * float(k.itch) + (0.16 * maxf(0.0, sin(tt * 1.3) - 0.8) * 5.0 * absf(sin(tt * 23.0)) if itch <= 0.0 else 0.12 * sin(tt * 40.0) * itch); (k.nose as Node3D).scale = Vector3(ns, ns, ns)

# ---------------- broken ----------------
## what was left in it hangs where it stood; one that burnt (or went up with another) goes off at once
static func gone(_t: ToyFoes, e: Enemies.Foe) -> void:
	if e.vanish: return
	var cause: String = KitchenFoes.tf.en.cause; var c := KitchenHaze.pepper(e.pos + Vector3(0.0, 1.2, 0.0), 2.4, 5.0)
	if not c.is_empty() and (KitchenFoes.fire(e, cause) or cause == "dust"):
		var crew := KitchenFoes.tf.en.crew; c.t = 0.3
		if crew != null and crew.applying: return   # (협동: broken on a friend's copy, which tells when it goes off)
		c.lit = 0.16; KitchenFoes.note("pot goes off")
		if cause != "dust" or KitchenHaze.yours: c.yours = true
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var i: int = k.look; var L: Dictionary = PepperArt.LOOKS[i]; var mid := KitchenFoes.world_of(e, Vector3(0.0, 1.1, 0.0)); var c := Color(str(L.c)); var soft: bool = str(L.stuff) in ["glass", "china"]
	KitchenBreak.piece(b, k.top_mi, KitchenBreak.fling(b, d, 2.0, 7.0, 1.4), KitchenBreak.spin(b, 9.0), "metal" if str(L.stuff) in ["glass", "metal"] else "plastic"); KitchenBreak.burst(b, mid, Color("2b2119"), 16, 3.8, 0.045); KitchenBreak.burst(b, mid, c, 12, 4.0, 0.06)
	if soft:
		for j in 7: var a := TAU * j / 7.0; KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_pepper_shard%d_%d" % [i, j % 3], func(kk: ArtKit) -> void: PepperArt.shard(kk, i, j % 3), 1), Transform3D(Basis(Vector3(cos(a), 0.0, sin(a)), 1.4), mid + Vector3(cos(a) * 0.35, 0.18 * (j % 4) - 0.3, sin(a) * 0.35)), KitchenBreak.fling(b, d, 1.6, 3.8, 3.0), KitchenBreak.spin(b, 11.0), "brick")
		e.g.visible = false
	else: KitchenBreak.piece(b, k.bod, d * b.rnd(1.2, 2.4) + Vector3(0.0, b.rnd(1.4, 2.4), 0.0), Vector3(b.rnd(-3.0, 3.0), b.rnd(-2.0, 2.0), b.rnd(-3.0, 3.0)), "metal" if str(L.stuff) == "metal" else "plastic"); e.g.visible = false
	LivingFx.sfx_near("toy_k_pot_break", mid, 1.0, 0.03, {"wood": 0.85, "metal": 1.0, "china": 1.1, "glass": 1.2}.get(str(L.stuff), 1.0))
