class_name KkCooker
extends KkBase
## The kitchen's pressure cooker king (1.101.0), the room's middle boss: asleep on the island till you come near, hurt it or
## have broken WAKE_KILLS toys. Whatever hits it puts its pressure up (the gauge on its belly; the HUD's), and it creeps up by
## itself. From half way the weight on its lid rattles, and from then on water cools it: enough, and the lid flies open on its
## soft heart, a few seconds worth twice as much. Left to fill, it blows: steam all round, stopped only by what you stand
## behind. It never leaves the island: near, it stamps, smacks with its rice paddle and breathes steam; far off it throws
## rice balls with the paddle

const S := 1.25                   # as big as this times the model's own metres
const PARTS := [{"id": "pot", "o": Vector3(0.0, 1.5, 0.0), "r": 2.0, "mult": 1.0}, {"id": "lid", "o": Vector3(0.0, 2.72, 0.2), "r": 1.75, "mult": 1.0}, {"id": "crown", "o": Vector3(0.0, 3.9, 0.0), "r": 0.95, "mult": 1.0},
	{"id": "core", "o": Vector3(0.0, 3.15, 0.45), "r": 0.84, "mult": 2.0, "weak": true}]
const WAKE_R := 16.0; const WAKE_KILLS := 60
const FULL := 900.0               # taken with the lid shut, this much fills the gauge
const SHUT := 0.55                # what gets through with the lid shut
const CREEP := 0.012              # the gauge by itself, a second
const HALF := 0.5                 # from here it rattles, and water counts
const NEED := [14, 18, 22]        # drops of the water gun that open the lid, the first time, the next, from then on (9 a shot)
const OPEN := 6.5                 # s the lid stays up
const ANGRY := 0.45               # under this much health it rests less and throws more
const HURRY := 0.65               # ...so much of a rest left, and half as much off a warning; it walks and its gauge creeps up as many times quicker
const BLOW := {"wind": 1.6, "r": 12.0, "dmg": 45.0, "kb": 15.0, "rest": 2.6}
const SMACK := {"far": 6.2, "wind": 0.6, "half": 1.05, "dmg": 26.0, "kb": 14.0, "after": 0.45, "rest": 1.0}
const BREATH := {"far": 10.5, "wind": 0.95, "secs": 1.3, "half": 0.42, "dmg": 8.0, "every": 0.22, "turn": 0.55, "rest": 1.2}
const STOMP := {"far": 17.0, "wind": 0.7, "air": 0.85, "g": 26.0, "r": 4.8, "dmg": 30.0, "rest": 1.3}
const RICE := {"far": 44.0, "wind": 0.95, "n": 8, "more": 11, "every": 0.075, "r": 1.6, "near": 12.0, "rest": 1.5}
const EDGE := Rect2(-18.6, -12.4, 37.2, 22.8)   # its middle keeps to this, on the island

static var me: Enemies.Foe = null
static var _shown := false         # his name's card seen (a retry: the banner)

static func far_key(_e: Enemies.Foe) -> String: return ""
static func reset() -> void: me = null
static func extras() -> void: KeepsakeArt.mesh("kk_ck_grain", CookerArt.grain, 1)
const HOME := Vector3(0.0, 15.0, 7.0)   # (ToyKitchen.COUNTER_Y: the island's top)
static func place(_t: ToyFoes, put: Callable, _at: Callable) -> void: put.call("cooker", {"x": HOME.x, "z": HOME.z, "y": HOME.y}, {"yaw": 0.0})
## the room he takes on the island, as places already taken (ToyFoes._spots): the others are put down before him, and none in him
static func taken() -> Array: return [HOME] + range(8).map(func(i: int) -> Vector3: return HOME + Vector3(cos(TAU * i / 8.0), 0.0, sin(TAU * i / 8.0)) * 2.4)
static func sees(_t: ToyFoes, _e: Enemies.Foe, _dist: float) -> bool: return false   # (it wakes in its own way: _doze)

static func rig(_t: ToyFoes, e: Enemies.Foe, _opts: Dictionary) -> void:
	var k := e.k; var A := CookerArt; k.root = KeepsakeArt.joint(e.g, Vector3.ZERO); (k.root as Node3D).scale = Vector3.ONE * S; k.bod = KeepsakeArt.joint(k.root, Vector3.ZERO)
	k.pot_mi = KeepsakeArt.part(e, k.bod, "kk_ck_pot", A.pot); k.nd = KeepsakeArt.joint(k.bod, A.DIAL + Vector3(0.0, 0.0, 0.05)); KeepsakeArt.part(e, k.nd, "kk_ck_needle", A.needle)
	k.hm = A.heat_mat(); k.hot_mi = KeepsakeArt.part(e, k.bod, "kk_ck_hot", A.hot, Transform3D.IDENTITY, false, k.hm); (k.hot_mi as Node).set_meta("no_cast", true); (k.hot_mi as Node3D).visible = false
	k.rice_mi = KeepsakeArt.part(e, k.bod, "kk_ck_rice", A.rice); (k.rice_mi as Node3D).visible = false
	k.cm = A.core_mat(); k.core = KeepsakeArt.joint(k.bod, Vector3(0.0, A.RIM + 0.1, 0.4)); KeepsakeArt.part(e, k.core, "kk_ck_core", A.core, Transform3D.IDENTITY, false, k.cm); (k.core as Node3D).visible = false
	k.lid_j = KeepsakeArt.joint(k.bod, A.HINGE); k.lid_mi = KeepsakeArt.part(e, k.lid_j, "kk_ck_lid", A.lid); k.shut_mi = KeepsakeArt.part(e, k.lid_j, "kk_ck_shut", A.eyelids)
	k.crown = KeepsakeArt.joint(k.lid_j, Vector3(0.0, A.TOP + 0.08, A.MID)); k.crown_mi = KeepsakeArt.part(e, k.crown, "kk_ck_crown", A.crown); k.wt = KeepsakeArt.joint(k.lid_j, Vector3(0.0, A.TOP + 0.68, A.MID)); k.wt_mi = KeepsakeArt.part(e, k.wt, "kk_ck_weight", A.weight)
	k.cape = KeepsakeArt.joint(k.bod, Vector3(0.0, 2.05, 0.0)); k.cape_mi = KeepsakeArt.part(e, k.cape, "kk_ck_cape", A.cape, Transform3D.IDENTITY, true)
	k.sh = []; k.el = []; k.lg = []; k.mitts = []; k.legs = []; k.arm = [Vector3(0.0, 0.0, 0.3), Vector3(0.0, 0.0, 0.3)]; k.fore = [0.3, 0.3]
	for s: float in [-1.0, 1.0]:
		var sh := KeepsakeArt.joint(k.bod, Vector3(s * A.SHOULDER.x, A.SHOULDER.y, A.SHOULDER.z)); KeepsakeArt.part(e, sh, "kk_ck_up", func(a: ArtKit) -> void: A.hose(a, A.UP_ARM)); (k.sh as Array).push_back(sh)
		var el := KeepsakeArt.joint(sh, Vector3(0.0, -A.UP_ARM, 0.0)); KeepsakeArt.part(e, el, "kk_ck_fore", func(a: ArtKit) -> void: A.hose(a, A.FORE_ARM)); (k.el as Array).push_back(el)
		(k.mitts as Array).push_back(KeepsakeArt.part(e, el, "kk_ck_mitt%d" % int(s), func(a: ArtKit) -> void: A.mitt(a, -s), Transform3D(Basis.IDENTITY, Vector3(0.0, -A.FORE_ARM, 0.0))))
		if s > 0.0: k.paddle_mi = KeepsakeArt.part(e, el, "kk_ck_paddle", A.paddle, Transform3D(Basis(Vector3.RIGHT, PI / 2.0 - 0.2), Vector3(0.0, -A.FORE_ARM - 0.5, 0.18)))
		var lg := KeepsakeArt.joint(k.root, Vector3(s * 0.85, 0.78, 0.0)); (k.legs as Array).push_back(KeepsakeArt.part(e, lg, "kk_ck_leg", A.leg, Transform3D(Basis.IDENTITY, Vector3(0.0, -0.78, 0.0)))); (k.lg as Array).push_back(lg)
	k.mode = "doze"; k.p = 0.12; k.hot = false; k.cool = 0.0; k.opened = 0; k.lid = 0.0; k.gait = 0.0; k.pace = 0.0; k.was = ""; k.laugh = 0.0; k.swell = 0.0
	e.parts = PARTS.duplicate(true)
	for q: Dictionary in e.parts: q.o = (q.o as Vector3) * S; q.r = float(q.r) * S
	(k.nd as Node3D).rotation.z = -lerpf(-A.HAND, A.HAND, float(k.p)); e.parts[3].off = true; e.eye_h = 3.4 * S; e.muzzle = Vector3(0.0, 2.4, 2.4) * S
	if not k.has("warm"): me = e

# ---------------- its mind ----------------
static func on_top(p: Vector3) -> bool: return p.y > ToyKitchen.COUNTER_Y - 1.0 and p.y < ToyKitchen.COUNTER_Y + 5.0 and absf(p.x) < 23.0 and p.z > -17.0 and p.z < 15.0
static func hurry(e: Enemies.Foe) -> float: return HURRY if e.hp < e.max_hp * ANGRY else 1.0
static func room(t: ToyFoes, _dt: float) -> void:   # (it hears how many have been broken, wherever you are)
	if me != null and me.alive and str(me.k.mode) == "doze" and KitchenFoes.kills >= roundi(WAKE_KILLS * _more(t)): _wake(t, me)
## (협동: as many more as there are more of us)
static func _more(t: ToyFoes) -> float: return t.en.crew.more if t.en.crew != null else 1.0
static func _wake(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k
	if str(k.mode) != "doze": return
	k.mode = "up"; KitchenFoes.wake(t, e); e.react = 0.0; e.alert = true; KitchenFoes.start(e, "rise", 1.5); LivingFx.sfx_near("toy_k_kingup", e.pos, 1.0); KitchenFoes.note("king up"); k.lid_v = 5.0

## awake: his name (the first time a short look at him, after that a banner), as 5-3's matryoshka
static func _named(t: ToyFoes, e: Enemies.Foe) -> void:
	if t.game == null: return
	if not _shown: t.game.boss_card(str(e.T.name), Color("ff5a3c"), e.pos, e.H)
	else: t.game.say_banner(str(e.T.name), "김이 차오르면 물로 식혀 뚜껑을 여세요", 1.6)
	_shown = true

## his middle kept on his island, whoever leans on him
static func _keep(e: Enemies.Foe) -> void: e.pos.x = clampf(e.pos.x, EDGE.position.x, EDGE.end.x); e.pos.z = clampf(e.pos.z, EDGE.position.y, EDGE.end.y)
static func stunned(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void: KitchenFoes.ground(e, 0.0, 0.0, dt); _keep(e)
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; k.pace = 0.0; var now := KitchenFoes.now()
	if KitchenFoes.up(e): _air(t, e, dt); return
	if str(k.mode) == "doze":
		var home: Vector3 = k.home; e.pos.x = home.x; e.pos.z = home.z; KitchenFoes.ground(e, 0.0, 0.0, dt)   # (those who come over the island after you shoved it, asleep, off the island's edge)
		if now > float(k.get("zz", 0.0)): k.zz = now + 2.4; KitchenHaze.steam(_vent(e), Vector3.UP, 1.6, 2, 0.9, 0.35); LivingFx.sfx_near("toy_k_snore", e.pos, 0.7, 0.5)
		if e.los and dist < WAKE_R and absf(t.player.pos.y - e.pos.y) < 6.0: _wake(t, e)
		return
	_keep(e); var w := 1.0 / hurry(e)
	if str(k.verb) != "open" and str(k.verb) != "blow": k.p = minf(1.0, float(k.p) + CREEP * w * dt)
	if float(k.p) >= HALF and not bool(k.hot) and str(k.verb) != "open": k.hot = true; k.cool = 0.0; KitchenFoes.note("hot")
	if bool(k.hot): _rattle(e, dt)
	if float(k.p) >= 1.0 and str(k.verb) not in ["blow", "open"] and (t.en.crew == null or t.en.crew.keeps(e)):   # (협동: by the word of the copy that keeps him)
		KitchenFoes.start(e, "blow", BLOW.wind, "ring", e.pos + Vector3(0.0, 0.05, 0.0), BLOW.r); k.did = false; LivingFx.sfx_near("toy_k_whistle", e.pos, 1.0); KitchenFoes.note("full")
	match str(k.verb):
		"rise":
			KitchenFoes.turn(e, face_yaw, 2.5, dt); KitchenFoes.ground(e, 0.0, 0.0, dt)
			if KitchenFoes.due(e): k.mode = "fight"; KitchenFoes.done(e, 0.6); _named(t, e)
			return
		"blow":
			KitchenFoes.ground(e, 0.0, 0.0, dt); KitchenFoes.turn(e, face_yaw, 1.6, dt)
			if KitchenFoes.due(e) and not bool(k.did): k.did = true; _blow(t, e)
			if now > float(k.strike) + 0.7: KitchenFoes.done(e, float(BLOW.rest) * hurry(e))
			return
		"open":
			KitchenFoes.ground(e, 0.0, 0.0, dt); k.p = move_toward(float(k.p), 0.05, dt * 1.2)
			if KitchenHaze._r(0.0, 1.0) < dt * 9.0: KitchenHaze.steam(KitchenFoes.world_of(e, Vector3(KitchenHaze._r(-1.2, 1.2), 2.5, KitchenHaze._r(-1.2, 1.2)) * S), Vector3.UP, 2.4, 1, 1.5, 0.35)
			if KitchenFoes.due(e): _shut(e)
			return
		"smack":
			KitchenFoes.ground(e, 0.0, 0.0, dt)
			if not KitchenFoes.due(e): KitchenFoes.turn(e, face_yaw, 2.2, dt); return
			if not bool(k.did):
				k.did = true; LivingFx.sfx_near("toy_k_smack", e.pos, 1.0); KitchenFoes.note("smack")
				if KitchenFoes.strikes(e, dist, to, float(SMACK.far) + 0.4, float(SMACK.half) + 0.1, 2.6) and KitchenFoes.hit_you(e, SMACK.dmg, e.pos, SMACK.kb): KitchenFoes.note("smacked"); _laugh(e, 0.9)
			if now > float(k.strike) + float(SMACK.after): KitchenFoes.done(e, float(SMACK.rest) * hurry(e))
			return
		"breath":
			KitchenFoes.ground(e, 0.0, 0.0, dt); KitchenFoes.turn(e, face_yaw, 2.0 if not KitchenFoes.due(e) else float(BREATH.turn), dt)
			if KitchenFoes.due(e): _breathe(t, e, dist, to)
			if now > float(k.strike) + float(BREATH.secs): KitchenFoes.done(e, float(BREATH.rest) * hurry(e))
			return
		"crouch":
			KitchenFoes.ground(e, 0.0, 0.0, dt); KitchenFoes.turn(e, atan2((k.land as Vector3).x - e.pos.x, (k.land as Vector3).z - e.pos.z), 5.0, dt)
			if KitchenFoes.due(e):
				var T := float(STOMP.air); var at: Vector3 = k.land; k.verb = "jump"
				KitchenFoes.leap(e, Vector3((at.x - e.pos.x) / T, (at.y - e.pos.y) / T + 0.5 * float(STOMP.g) * T, (at.z - e.pos.z) / T)); LivingFx.sfx_near("toy_k_whoosh", e.pos, 1.0, 0.05, 0.7)
			return
		"rice":
			KitchenFoes.ground(e, 0.0, 0.0, dt); KitchenFoes.turn(e, face_yaw, 3.0, dt)
			if KitchenFoes.due(e): _throw(t, e)
			return
	_choose(t, e, dt, dist, to, face_yaw)
## nothing on: what next, by where you are; between, it comes at you along the island
static func _choose(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; KitchenFoes.turn(e, face_yaw, 2.4, dt); var p := t.player.pos; var by := on_top(p); var h := hurry(e)
	if KitchenFoes.able(e) and t.player.hp > 0.0:
		var r := KitchenFoes.rng.randf(); var pick := ""
		if by and dist < float(SMACK.far) - 0.6: pick = "smack" if r < 0.6 or str(k.was) == "stomp" else "stomp"
		elif by and dist < float(BREATH.far) - 1.0: pick = "breath" if r < 0.5 and str(k.was) != "breath" else "stomp"
		elif by and dist < float(STOMP.far): pick = "stomp" if r < 0.6 and str(k.was) != "stomp" else "rice"
		elif dist < float(RICE.far) and (e.los or Phys.line_of_sight(_paddle(e), KitchenFoes.you())): pick = "rice"
		k.did = false
		match pick:
			"smack": KitchenFoes.start(e, "smack", float(SMACK.wind) * lerpf(h, 1.0, 0.5), "cone", e.pos + Vector3(0.0, 0.06, 0.0), SMACK.far, p, SMACK.half); LivingFx.sfx_near("toy_k_swell", e.pos, 0.7, 0.05, 0.8)
			"breath": k.puffs = 0; k.next = 0.0; KitchenFoes.start(e, "breath", float(BREATH.wind) * lerpf(h, 1.0, 0.5), "cone", e.pos + Vector3(0.0, 0.06, 0.0), BREATH.far, p, BREATH.half); LivingFx.sfx_near("toy_k_suck", e.pos, 1.0)
			"stomp":
				var at := p + t.player.vel * Vector3(0.6, 0.0, 0.6); at.x = clampf(at.x, EDGE.position.x, EDGE.end.x); at.z = clampf(at.z, EDGE.position.y, EDGE.end.y); at.y = Phys.ground_at(at.x, ToyKitchen.COUNTER_Y + 0.6, at.z, 1.0); k.land = at
				KitchenFoes.start(e, "crouch", STOMP.wind); k.tel = LivingFx.telegraph(at + Vector3(0.0, 0.05, 0.0), STOMP.r, float(STOMP.wind) + float(STOMP.air), "ring")
			"rice": k.left = int(RICE.more) if h < 1.0 else int(RICE.n); k.next = 0.0; k.thrown = 0; KitchenFoes.start(e, "rice", float(RICE.wind) * lerpf(h, 1.0, 0.5), "glint", _paddle(e), 1.8); LivingFx.sfx_near("toy_k_scoop", e.pos, 0.9)
		if pick != "": k.was = pick; KitchenFoes.ground(e, 0.0, 0.0, dt); return
	var d := to / maxf(dist, 0.01)
	if by and dist < 5.0: KitchenFoes.ground(e, 0.0, 0.0, dt)
	else: k.pace = float(e.T.speed) / h; KitchenFoes.walk(e, d, k.pace, dt, 0.6)
	_keep(e)
	if (by and dist < 5.0) or (Vector2(e.pos.x, e.pos.z) - Vector2(clampf(p.x, EDGE.position.x, EDGE.end.x), clampf(p.z, EDGE.position.y, EDGE.end.y))).length() < 0.3: k.pace = 0.0

static func _vent(e: Enemies.Foe) -> Vector3: return KitchenFoes.world_of(e, Vector3(0.0, 4.55, 0.0) * S)
static func _paddle(e: Enemies.Foe) -> Vector3: return KitchenFoes.world_of(e, Vector3(1.9, 4.6, -0.3) * S)
## from half way: the weight hopping on its vent, a hiss with each hop, faster the fuller it is
static func _rattle(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var p := float(k.p); k.rt = float(k.get("rt", 0.0)) - dt
	if float(k.rt) > 0.0: return
	k.rt = lerpf(0.3, 0.09, clampf((p - HALF) / (1.0 - HALF), 0.0, 1.0)); LivingFx.sfx_near("toy_k_rattle", e.pos, 0.45 + 0.4 * p, 0.06, 0.92 + 0.25 * p); kick(k, "hop", 1.6 + 1.6 * p)
	KitchenHaze.steam(_vent(e), Vector3(KitchenHaze._r(-0.5, 0.5), 1.0, KitchenHaze._r(-0.5, 0.5)).normalized(), 3.0 + 4.0 * p, 1, 1.0 + 0.6 * p, 0.45)
## full: steam out of it every way, along the island and off it. Whoever has something as high as his middle between (a
## sponge, a crate) is spared
static func _blow(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var c := KitchenFoes.world_of(e, Vector3(0.0, 1.9, 0.0) * S); k.p = 0.1; k.hot = false; k.cool = 0.0; k.lid_v = 9.0; KitchenFoes.note("blow"); LivingFx.sfx_near("toy_k_blow", c, 1.0); LivingFoes.thud(e.pos, 1.0, 30.0)
	for i in 46: var a := TAU * i / 46.0; var d := Vector3(cos(a), KitchenHaze._r(-0.06, 0.34), sin(a)); KitchenHaze.puff(c + d * 2.4, d * KitchenHaze._r(13.0, 21.0), KitchenHaze._r(0.8, 1.3), 0.9, 4.2, Color(0.97, 0.98, 1.0, 0.5), -0.9, 1.9)
	for i in 12: KitchenHaze.puff(_vent(e), Vector3(KitchenHaze._r(-2.0, 2.0), KitchenHaze._r(7.0, 14.0), KitchenHaze._r(-2.0, 2.0)), KitchenHaze._r(0.9, 1.5), 0.7, 3.4, Color(0.97, 0.98, 1.0, 0.5), -0.6, 1.6)
	t.en.here(); var you := KitchenFoes.you(); var o := you - c   # (whoever really is by it: WindWalk)
	if Vector2(o.x, o.z).length() < float(BLOW.r) + 0.3 and absf(o.y) < 6.0:
		if not _open_to(e.pos + Vector3(0.0, 1.0, 0.0), t.player.pos + Vector3(0.0, 0.9, 0.0)): KitchenFoes.note("behind cover")
		elif KitchenFoes.hit_you(e, BLOW.dmg, e.pos, BLOW.kb): KitchenFoes.note("scalded"); _laugh(e, 1.2)
## he has got you: he laughs, his lid jigging
static func _laugh(e: Enemies.Foe, secs: float) -> void: e.k.laugh = secs; LivingFx.sfx_near("toy_k_kinglaugh", e.pos, 0.9, 1.2)
static func _open_to(a: Vector3, b: Vector3) -> bool: return Phys.line_of_sight(a, b)
## its breath: a cone of steam out of its mouth, turning after you slowly
static func _breathe(_t: ToyFoes, e: Enemies.Foe, dist: float, to: Vector2) -> void:
	var k := e.k; var now := KitchenFoes.now(); var m := KitchenFoes.world_of(e, e.muzzle); var f := Vector3(sin(e.yaw), -0.14, cos(e.yaw))
	if now < float(k.next): return
	if float(k.next) <= 0.0: LivingFx.sfx_near("toy_k_steam", m, 1.0); KitchenFoes.note("breath")
	k.next = now + 0.05; k.puffs = int(k.puffs) + 1
	for i in 2: var s := KitchenHaze._r(-0.36, 0.36); KitchenHaze.puff(m, (f.rotated(Vector3.UP, s) + Vector3(0.0, KitchenHaze._r(-0.1, 0.1), 0.0)) * KitchenHaze._r(13.0, 18.0), KitchenHaze._r(0.6, 0.85), 0.5, 2.9, Color(0.97, 0.98, 1.0, 0.5), -0.8, 1.3)
	if int(k.puffs) % int(round(float(BREATH.every) / 0.05)) == 0 and KitchenFoes.strikes(e, dist, to, float(BREATH.far), float(BREATH.half) + 0.06, 3.0) and _open_to(m, KitchenFoes.you()) and KitchenFoes.hit_you(e, BREATH.dmg, e.pos, 2.0): KitchenFoes.note("breathed on")
## in the air, and down: everything on the island by it jumps
static func _air(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if not KitchenFoes.flight(e, dt, STOMP.g, 0.0): return
	_keep(e); kick(k, "sq", -4.0)
	LivingFoes.thud(e.pos, 1.0, 26.0); LivingFx.sfx_near("toy_k_stomp", e.pos, 1.0); KitchenFoes.dust(e.pos, 18, 7.0, 1.5)
	if str(k.verb) == "open": return   # (its lid flew up while it was in the air: its jump was called off, and the lid stays up)
	KitchenFoes.note("stomp")
	if KitchenFoes.reaches(e.pos, STOMP.r, 1.0) and KitchenFoes.hit_you(e, STOMP.dmg, e.pos, 9.0): KitchenFoes.note("stomped")
	KitchenFoes.done(e, float(STOMP.rest) * hurry(e))
	if t.player.hp <= 0.0: _laugh(e, 1.5)
## rice balls off its paddle, one after the other: the first where you will be, the rest round you, each with its ring
static func _throw(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var now := KitchenFoes.now()
	if now < float(k.next): return
	if int(k.left) <= 0: KitchenFoes.done(e, float(RICE.rest) * hurry(e)); return
	k.next = now + float(RICE.every); k.left = int(k.left) - 1; var j := int(k.thrown); k.thrown = j + 1; var from := _paddle(e); var p := t.player.pos; var T := clampf(from.distance_to(p) / 17.0, 0.95, 2.1)
	var o := Vector2.ZERO if j == 0 else Vector2.from_angle(2.399 * j + KitchenFoes.rng.randf_range(-0.3, 0.3)) * (1.6 + 0.62 * j); var at := p + t.player.vel * Vector3(0.7, 0.0, 0.7) + Vector3(o.x, 0.0, o.y); at.y = Phys.ground_at(at.x, p.y + 0.5, at.z, 0.2)
	if at.y < p.y - 3.0: at = p + Vector3(o.x, 0.0, o.y) * 0.4; at.y = KitchenFoes.under(p)   # (off an edge: nearer you)
	LivingFx.telegraph(at + Vector3(0.0, 0.05, 0.0), RICE.r, T, "ring"); KitchenShots.fire("rice", e, from, KitchenShots.lob(from, at + Vector3(0.0, 0.35, 0.0), T, float(KitchenShots.KINDS.rice.g)), {"spin": 7.0})
	LivingFx.sfx_near("toy_k_ricethrow", from, 0.8, 0.05, 0.95 + 0.03 * j); k.flick = 1.0
## one of them down at q (KitchenShots._end): it bursts on who stands by it (on_you: on you, whom it has struck)
static func splat(e: Enemies.Foe, q: Vector3, on_you := false) -> void:
	if not e.alive or not KitchenFoes.reaches(q - Vector3(0.0, 0.3, 0.0), RICE.r, 1.5) or KitchenFoes.now() <= float(e.k.get("spl", 0.0)): return
	e.k.spl = KitchenFoes.now() + 0.25
	if KitchenFoes.hit_you(e, RICE.near, q, 2.0, "body", on_you): KitchenFoes.note("rice near")

# ---------------- hit ----------------
static func took(t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, _dir: Vector3, _weak: bool, part: Dictionary, cause: String) -> float:
	var k := e.k
	if str(k.mode) == "doze": _wake(t, e)
	if str(k.verb) == "open": return dmg if not part.is_empty() else dmg * 1.3   # (a blast reaches its heart too)
	if cause == "shotgun": _water(e, at); return dmg * SHUT
	if str(k.verb) != "blow": k.p = minf(1.0, float(k.p) + dmg * SHUT / (FULL * _more(t)) * (1.5 if KitchenFoes.fire(e, cause) else 1.0))
	return dmg * SHUT
## water on it: cooler; once it rattles, so many drops and the lid flies up
static func _water(e: Enemies.Foe, at: Vector3) -> void:
	var k := e.k
	if not bool(k.hot): k.p = maxf(0.0, float(k.p) - 0.012); return
	k.cool = float(k.cool) + 1.0; k.p = maxf(HALF, float(k.p) - 0.01); LivingFx.sfx_near("toy_k_sizzle", at, 0.8, 0.12); KitchenHaze.steam(at, Vector3.UP, 2.6, 1, 1.4, 0.5)
	if float(k.cool) >= float(need(e)) and (KitchenFoes.tf.en.crew == null or KitchenFoes.tf.en.crew.keeps(e)): _open(e)
static func need(e: Enemies.Foe) -> int: return int(NEED[mini(int(e.k.opened), NEED.size() - 1)])
static func _open(e: Enemies.Foe) -> void:
	var k := e.k; KitchenFoes.cancel(e); KitchenFoes.start(e, "open", OPEN); k.opened = int(k.opened) + 1; k.hot = false; k.cool = 0.0; k.lid_v = 11.0; k.laugh = 0.0; e.parts[3].off = false; KitchenFoes.note("opened")
	LivingFx.sfx_near("toy_k_lidopen", e.pos, 1.0); LivingFoes.thud(e.pos, 0.5, 20.0)
	for i in 14: KitchenHaze.puff(KitchenFoes.world_of(e, Vector3(KitchenHaze._r(-1.3, 1.3), 2.6, KitchenHaze._r(-1.3, 1.3)) * S), Vector3(KitchenHaze._r(-2.0, 2.0), KitchenHaze._r(4.0, 9.0), KitchenHaze._r(-2.0, 2.0)), KitchenHaze._r(0.8, 1.4), 0.7, 3.2, Color(0.97, 0.98, 1.0, 0.5), -0.6, 1.5)
static func _shut(e: Enemies.Foe) -> void:
	var k := e.k; e.parts[3].off = true; k.p = 0.05; k.lid_v = -9.0; KitchenFoes.done(e, 0.9 * hurry(e)); LivingFx.sfx_near("toy_k_lidshut", e.pos, 1.0); kick(k, "sq", -2.0); KitchenFoes.note("shut")
static func stuff(e: Enemies.Foe, part: Dictionary) -> Array:
	if str(part.get("id", "")) == "core": return ["jelly", Color("ffb23a")]
	return ["metal", Color("ffd27a")] if str(e.k.verb) != "open" or str(part.get("id", "")) != "" else ["jelly", Color("ffffff")]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, _dir: Vector3, weak: bool, dmg: float) -> void: kick(e.k, "sq", -clampf(dmg * 0.012, 0.15, 1.6)); e.k.ow = 0.16 if not weak else 0.3

# ---------------- its pose ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var tt := float(k.t); var v := str(k.verb); var due := KitchenFoes.due(e); var u := KitchenFoes.wound(e); var asleep := str(k.mode) == "doze"; var p := float(k.p); var A := CookerArt
	k.laugh = maxf(0.0, float(k.laugh) - dt); k.ow = maxf(0.0, float(k.get("ow", 0.0)) - dt); k.flick = maxf(0.0, float(k.get("flick", 0.0)) - dt * 9.0); var air := KitchenFoes.up(e); var pace := float(k.pace)
	# the lid: shut, rattling, laughing, breathing, thrown open
	var rest := 0.0
	if v == "open": rest = 1.12 + 0.05 * sin(tt * 9.0)
	elif v == "breath" and due: rest = 0.42
	elif v == "blow": rest = (0.07 + 0.05 * absf(sin(tt * 47.0))) * u if not due else 0.3
	elif float(k.laugh) > 0.0: rest = 0.26 * absf(sin(tt * 13.0))
	elif asleep: rest = 0.035 + 0.035 * sin(tt * 2.6)
	elif bool(k.hot): rest = 0.022 * absf(sin(tt * 39.0)) * (p - 0.3)
	elif v == "rise": rest = 0.3 * sin(PI * u)
	var lid := clampf(spring(k, "lid", rest, 15.0, 0.42, dt), 0.0, 1.45); (k.lid_j as Node3D).rotation.x = -lid; var open := clampf(lid / 1.12, 0.0, 1.0)
	(k.rice_mi as Node3D).visible = lid > 0.04; var core: Node3D = k.core; core.visible = lid > 0.2
	if core.visible: core.position = Vector3(0.03 * sin(tt * 23.0) * open, A.RIM + lerpf(-0.25, 0.86, open) + 0.05 * sin(tt * 7.0), 0.4); core.scale = Vector3.ONE * (1.0 + 0.06 * sin(tt * 10.0)); core.rotation.z = 0.09 * sin(tt * 5.0)
	# the weight hopping, the crown with it
	var hop := maxf(0.0, spring(k, "hop", 0.0, 24.0, 0.18, dt)); (k.wt as Node3D).position.y = A.TOP + 0.68 + minf(hop, 0.35); (k.wt as Node3D).rotation = Vector3(0.0, tt * 2.0 * float(bool(k.hot)), 0.0) + Vector3(sin(tt * 31.0), 0.0, cos(tt * 27.0)) * 0.16 * minf(1.0, hop * 6.0); (k.crown as Node3D).rotation = Vector3(sin(tt * 29.0), 0.0, cos(tt * 25.0)) * 0.02 * float(bool(k.hot)) + Vector3(0.0, 0.0, 0.06 * sin(tt * 1.3))
	# the pot: its step, its squash, swelling as it fills up
	k.gait = float(k.gait) + dt * (5.4 if pace > 0.05 else 0.0); var g := float(k.gait); var w := 1.0 if pace > 0.05 else 0.0; k.walk = lerpf(float(k.get("walk", 0.0)), w, 1.0 - exp(-dt * 8.0)); w = float(k.walk)
	var sq := clampf(spring(k, "sq", -0.12 * smoothstep(0.0, 0.8, u) if v == "crouch" else 0.0, 13.0, 0.3, dt), -0.2, 0.2); k.swell = lerpf(float(k.swell), (0.09 * u + 0.012 * sin(tt * 50.0) if not due else 0.0) if v == "blow" else 0.0, 1.0 - exp(-dt * 12.0)); var br := 0.012 * sin(tt * (1.7 if asleep else 2.8)); var sw := float(k.swell)
	var bod: Node3D = k.bod; bod.scale = Vector3(1.0 - sq * 0.45 + sw + br, 1.0 + sq + sw * 0.6 - br, 1.0 - sq * 0.45 + sw + br); bod.position = Vector3((0.035 * sin(tt * 61.0) if v == "blow" and not due else 0.0), absf(sin(g)) * 0.13 * w, 0.0)
	var lean := 0.0
	if v == "smack": lean = -0.14 * u if not due else 0.2
	elif v == "rice": lean = -0.16 * u if not due else 0.08
	elif v == "breath": lean = -0.12 * u if not due else 0.13
	elif air: lean = 0.16
	k.lean = lerpf(float(k.get("lean", 0.0)), lean, 1.0 - exp(-dt * 11.0)); bod.rotation = Vector3(float(k.lean), 0.0, sin(g) * 0.07 * w + 0.05 * sin(tt * 11.0) * float(v == "open"))
	for i in 2: var s := -1.0 if i == 0 else 1.0; (k.lg[i] as Node3D).rotation.x = s * sin(g) * 0.42 * w + (0.5 if air else 0.0)
	(k.cape as Node3D).rotation.x = 0.04 * sin(tt * 1.9) + 0.09 * w + (0.42 if air else 0.0)
	_arms(k, v, due, u, tt, air, asleep, dt)
	# the gauge, the heat in its steel
	var hand := lerpf(-A.HAND, A.HAND, clampf(p, 0.0, 1.0)) + (0.05 * sin(tt * 43.0) if bool(k.hot) else 0.0); k.hand = lerpf(float(k.get("hand", -A.HAND)), hand, 1.0 - exp(-dt * 9.0)); (k.nd as Node3D).rotation.z = -float(k.hand)
	var heat := snappedf(clampf(1.0 if v == "blow" and not due else p * 0.95 - 0.12, 0.0, 1.0), 0.02); (k.hot_mi as Node3D).visible = heat > 0.03
	if heat != float(k.get("hs", -1.0)): k.hs = heat; (k.hm as ShaderMaterial).set_shader_parameter("amount", heat)
	(k.shut_mi as Node3D).visible = asleep or float(k.ow) > 0.0 or fmod(tt + 0.7, 4.3) < 0.13 or (v == "open" and fmod(tt, 0.9) < 0.45)
	# where it is to be hit, the lid up or down
	var a := lid; var q: Array = e.parts
	q[0].o = Vector3(0.0, lerpf(1.5, 1.1, open), 0.0) * S; q[0].r = lerpf(2.0, 1.62, open) * S
	q[1].o = (A.HINGE + Vector3(0.0, cos(a) * 0.37 + sin(a) * 2.1, cos(a) * 2.1 - sin(a) * 0.37)) * S; q[2].o = (A.HINGE + Vector3(0.0, cos(a) * 1.55 + sin(a) * A.MID, cos(a) * A.MID - sin(a) * 1.55)) * S; q[1].r = lerpf(1.75, 1.5, open) * S; q[3].o = (core.position + Vector3(0.0, 0.05, 0.0)) * S
## its two arms: [shoulder, elbow] for what it is at, each side; the right one (+x) has the paddle
static func _arms(k: Dictionary, v: String, due: bool, u: float, tt: float, air: bool, asleep: bool, dt: float) -> void:
	var L := [Vector3(-0.25 + 0.06 * sin(tt * 1.6), 0.0, 0.42), -0.7]; var R := [Vector3(-0.35 + 0.06 * sin(tt * 1.6 + 1.0), 0.0, 0.46), -1.15]; var fast := 9.0; var w := float(k.get("walk", 0.0)); L[0].x += 0.4 * sin(float(k.gait)) * w; R[0].x -= 0.25 * sin(float(k.gait)) * w
	if asleep: L = [Vector3(0.0, 0.0, 0.2), -0.25]; R = [Vector3(0.0, 0.0, 0.24), -0.5]; fast = 4.0
	elif air: L = [Vector3(-2.7, 0.0, 0.7), -0.2]; R = [Vector3(-2.7, 0.0, 0.7), -0.2]
	else:
		match v:
			"rise": L = [Vector3(-2.8, 0.0, 0.8), -0.2]; R = [Vector3(-2.8, 0.0, 0.6), -0.1]
			"smack":
				L = [Vector3(0.5, 0.0, 0.7), -0.8]
				if due: R = [Vector3(-1.0, -1.15, 0.1), -0.05]; fast = 30.0
				else: R = [Vector3(-2.2, 0.5, 1.1), -0.6]
			"rice":
				L = [Vector3(-1.3, 0.0, 0.5), -0.5]
				if due: R = [Vector3(-2.9 + 1.5 * float(k.get("flick", 0.0)), 0.0, 0.35), -1.0 + 0.8 * float(k.get("flick", 0.0))]; fast = 40.0
				else: R = [Vector3(-2.9, 0.0, 0.3), -1.0 - 0.7 * sin(PI * u)]
			"breath": L = [Vector3(-0.3, 0.0, 1.0), -1.9]; R = [Vector3(-0.3, 0.0, 1.0), -1.7]
			"crouch": L = [Vector3(0.9, 0.0, 0.6), -0.3]; R = [Vector3(0.9, 0.0, 0.6), -0.3]
			"blow":
				var j := 0.16 * sin(tt * 44.0); L = [Vector3(-2.6 + j, 0.0, 0.9), -0.7]; R = [Vector3(-2.6 - j, 0.0, 0.9), -0.7]
			"open":
				var j := 0.55 * sin(tt * 12.0); L = [Vector3(-2.6 + j, 0.0, 0.7), -0.8]; R = [Vector3(-2.6 - j, 0.0, 0.7), -0.8]; fast = 16.0
	var m := 1.0 - exp(-dt * fast)
	for i in 2:
		var q: Array = L if i == 0 else R; var s := -1.0 if i == 0 else 1.0; var a: Vector3 = (k.arm[i] as Vector3).lerp(q[0], m); k.arm[i] = a; k.fore[i] = lerpf(float(k.fore[i]), float(q[1]), m)
		(k.sh[i] as Node3D).rotation = Vector3(a.x, a.y * s, a.z * s); (k.el[i] as Node3D).rotation.x = float(k.fore[i])
static func skinned(e: Enemies.Foe, fl: bool, _wet: bool, _ch: int) -> void: (e.k.cm as ShaderMaterial).set_shader_parameter("skin_mul", Vector3.ONE * (1.3 if fl else 1.0))

# ---------------- broken ----------------
static func gone(_t: ToyFoes, e: Enemies.Foe) -> void: e.parts[3].off = true
## it swells, whistling, and then goes up: the lid and the crown to the ceiling, rice all over the island
static func fell(_b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "swell"; k.fd = d; k.lid = 0.0; LivingFx.sfx_near("toy_k_whistle", e.pos, 1.0, 0.0, 1.25); (k.shut_mi as Node3D).visible = false; (k.core as Node3D).visible = false; (k.hot_mi as Node3D).visible = true
static func dying(b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k
	if str(k.dead) != "swell": return true
	var u := clampf(float(k.dt) / 1.25, 0.0, 1.0); var tt := float(k.dt); var bod: Node3D = k.bod
	bod.scale = Vector3.ONE * (1.0 + 0.2 * u * u + 0.02 * sin(tt * 70.0)) * Vector3(1.0, 0.86, 1.0); bod.position = Vector3(sin(tt * 73.0), 0.0, cos(tt * 61.0)) * 0.06 * u; (k.lid_j as Node3D).rotation.x = -0.12 * u * absf(sin(tt * 40.0)); (k.nd as Node3D).rotation.z = -CookerArt.HAND - 0.2 * sin(tt * 50.0); (k.hm as ShaderMaterial).set_shader_parameter("amount", 0.5 + 0.5 * u); (k.wt as Node3D).position.y = CookerArt.TOP + 0.68 + 0.25 * absf(sin(tt * 38.0))
	for i in 2: var s := -1.0 if i == 0 else 1.0; (k.sh[i] as Node3D).rotation = Vector3(-2.6 + 0.3 * sin(tt * 40.0 + i), 0.0, s * 0.8)
	k.ps = float(k.get("ps", 0.0)) + dt
	if float(k.ps) > 0.03: k.ps = 0.0; var a := KitchenHaze._r(0.0, TAU); KitchenHaze.puff(KitchenFoes.world_of(e, Vector3(cos(a) * 2.1, 2.35, sin(a) * 2.1) * S), Vector3(cos(a) * 5.0, 2.5, sin(a) * 5.0) * (0.5 + u), 0.7, 0.4, 2.2, Color(0.97, 0.98, 1.0, 0.5), -0.8, 1.5)
	if u < 1.0: return false
	_pop(b, e); return true
static func _pop(b: ToyBreak, e: Enemies.Foe) -> void:
	var k := e.k; var d: Vector3 = k.fd; var c := KitchenFoes.world_of(e, Vector3(0.0, 2.4, 0.0) * S); k.dead = "gone"; LivingFx.sfx_near("toy_k_kingboom", c, 1.0); LivingFoes.thud(e.pos, 1.0, 45.0); KitchenFoes.note("king gone")
	if b.tf.fx != null: b.tf.fx.explode(c, true, [1.0, 0.86, 0.66]); b.tf.fx.sparks(c, 26, [1.0, 0.85, 0.5], 8.0)
	for i in 44: var a := 2.399 * i; var up := KitchenHaze._r(0.0, 1.0); KitchenHaze.puff(c, Vector3(cos(a) * (1.1 - up), up * 1.2, sin(a) * (1.1 - up)) * KitchenHaze._r(8.0, 17.0), KitchenHaze._r(1.0, 1.9), 1.0, 4.4, Color(0.98, 0.98, 1.0, 0.5), -0.5, 1.7)
	KitchenBreak.piece(b, k.crown_mi, Vector3(b.rnd(-2.0, 2.0), 17.0, b.rnd(-2.0, 2.0)), KitchenBreak.spin(b, 6.0), "metal"); KitchenBreak.piece(b, k.wt_mi, Vector3(b.rnd(-3.0, 3.0), 21.0, b.rnd(-3.0, 3.0)), KitchenBreak.spin(b, 12.0), "metal"); KitchenBreak.piece(b, k.lid_mi, d * 3.0 + Vector3(0.0, 13.0, 0.0), Vector3(d.z, 0.3, -d.x) * 4.5, "metal")
	KitchenBreak.piece(b, k.pot_mi, d * 1.6 + Vector3(0.0, 2.6, 0.0), Vector3(d.z, 0.0, -d.x) * 1.5, "metal"); KitchenBreak.piece(b, k.cape_mi, KitchenBreak.fling(b, -d, 2.0, 6.0, 2.0), KitchenBreak.spin(b, 2.0), "cloth"); KitchenBreak.piece(b, k.paddle_mi, KitchenBreak.fling(b, d, 3.0, 11.0, 3.0), KitchenBreak.spin(b, 9.0), "plastic")
	for i in 2: KitchenBreak.piece(b, k.mitts[i], KitchenBreak.fling(b, d, 2.0, 8.0, 5.0), KitchenBreak.spin(b, 6.0), "cloth"); KitchenBreak.piece(b, k.legs[i], KitchenBreak.fling(b, d, 1.0, 4.0, 4.0), KitchenBreak.spin(b, 5.0), "plastic")
	var gm := KeepsakeArt.mesh("kk_ck_grain", CookerArt.grain, 1)
	for i in 26: var a := 2.399 * i; KitchenBreak.piece_mesh(b, gm, Transform3D(Basis(Vector3(cos(a), 0.4, sin(a)).normalized(), a).scaled(Vector3.ONE * b.rnd(1.5, 2.6)), c + Vector3(cos(a), 0.2, sin(a)) * 0.8), Vector3(cos(a) * b.rnd(2.0, 8.0), b.rnd(5.0, 12.0), sin(a) * b.rnd(2.0, 8.0)), KitchenBreak.spin(b, 10.0), "plastic")
	KitchenBreak.burst(b, c, Color("fdfbf2"), 40, 8.0, 0.09, 13.0, 1.2); KitchenBreak.burst(b, c, Color("ffb23a"), 24, 6.0, 0.1, 13.0, 0.9); KitchenBreak.burst(b, c, Color("5b2740"), 8, 6.0, 0.1, 13.0, 1.0)
	e.g.visible = false

# ---------------- for the HUD ----------------
## the king's bar (ToyHud): {} with none to show; {dead} once it has gone up; hp its share, p its pressure, hot (water counts
## now), cool how far the water has come (0 to 1), open what is left of its lid's being up (0 to 1), blow (about to)
static func boss_ctx() -> Dictionary:
	var e := me
	if e == null or not is_instance_valid(e.g): return {}
	if not e.alive or e.k.has("dead"): return {"dead": true}
	var k := e.k
	if str(k.mode) != "fight": return {}   # (asleep, or getting up: after his name's card)
	var v := str(k.verb)
	return {"hp": clampf(e.hp / maxf(e.max_hp, 1.0), 0.0, 1.0), "p": float(k.p), "hot": bool(k.hot), "cool": clampf(float(k.cool) / float(need(e)), 0.0, 1.0), "open": 1.0 - KitchenFoes.wound(e) if v == "open" else 0.0, "blow": v == "blow" and not KitchenFoes.due(e)}
