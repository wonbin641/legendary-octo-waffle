class_name Bees
extends RefCounted
## 4-2's bees (1.29.0, the owner's design; their looks are BeeArt's).
## The queen bee drone (여왕벌드론) has three ways, one after another with a pause between:
##   1. a charge: she couches her spear, shakes as she winds up (angry), then flies straight at where you stood; a hit is 220 and a
##      hard shove, a wall stops her, and she hangs there a second
##   2. drone bees out of her hive: she holds it up toward you and three come out of its hole one after another, small as they
##      come out and growing to their size as they fly clear (only while that keeps them at QUEEN.cap or fewer)
##   3. honey: only once she is down to QUEEN.honey_below of her health and not again for QUEEN.honey_cd s; she lifts the hive and
##      pours its honey into her mouth: half her health back over five seconds (a tenth a second), and fifteen seconds a third
##      quicker, a green aura round her while it lasts
## The drone bees (수컷벌 드론) are archers: they keep their distance above you, draw (you see the arrow on the string), loose,
## reach over their shoulder for the next arrow from the quiver. Their arrows fly as arrows do (a little drop), aimed true (1.37.0),
## and stick where they hit.

## the queen (1.32.0, the owner's: she was too strong): each of her ways takes longer from its start to its end, so there is
## time to see it coming and get out of its way, and she goes on to the next less often. wind: the charge's wind-up (was 0.75 s),
## dash_speed (was 26 m/s), go_t: the longest a charge flies, rest_t: the stop after it (was 1 s); call_at: the hive held up before
## the first drone bee comes out (was 0.55 s), call_gap: between them (was 0.32 s), call_t: the least the call lasts (was 2 s);
## drink: the honey drunk (was 1.6 s), honey_cd (was 30 s); gap: how long she moves about between two ways (was 3.5 to 5 s),
## first: before her first (was 3 s). cap: three more drone bees only while that keeps them at 11 or fewer
const QUEEN := {"dash_dmg": 220.0, "dash_speed": 20.0, "wind": 1.3, "go_t": 1.5, "rest_t": 1.5, "call_n": 3, "call_at": 1.0, "call_gap": 0.55, "call_t": 3.0,
	"cap": 11, "grow": 0.9, "honey_below": 0.6, "honey_cd": 40.0, "heal": 0.1, "heal_t": 5.0, "buff": 1.3, "buff_t": 15.0, "drink": 2.5,
	"gap": [6.0, 8.0], "first": 4.0}
const DRONE := {"draw": 0.9, "loose": 0.18, "reach": 0.55, "rest": [1.2, 2.0], "near": 11.0, "far": 22.0}
const ARROW := {"speed": 46.0, "grav": 6.0, "dmg": 35.0, "life": 2.6, "stick": 3.0}
const MAX_ARROWS := 80

var _rw: WeakRef = null   # (the robots hold their bees: a weak way back, so the two never keep each other alive)
var R: Robots:
	get:
		return _rw.get_ref() as Robots if _rw != null else null
	set(v):
		_rw = weakref(v)
var arrows: Array = []   # {p, v, life, stuck, dmg}
var _mm: MultiMeshInstance3D = null

func clear() -> void:
	arrows.clear()
	if _mm != null and is_instance_valid(_mm): _mm.multimesh.visible_instance_count = 0

# ---------------- building ----------------
func build_queen(e: Enemies.Foe) -> void:
	var Q := BeeArt.queen(e.g); e.k.Q = Q; e.k.wings = Q.wings
	e.k.pose = {"rh": Vector3(-0.62, -0.06, 0.1), "lh": Vector3(0.62, -0.32, 0.08), "pitch": 0.0, "spear": 0.0, "hive": Vector3.ZERO}
	e.k.mode = "move"; e.k.t = 0.0; e.k.honey_cd = 0.0; e.k.heal_t = 0.0; e.k.buff_t = 0.0
	_pose_queen(e, 1.0)
	e.no_far = true; e.fly = true; e.eye_h = 0.0; e.bar_y = 1.6; e.muzzle = Vector3.ZERO
	e.parts = [R._part(BeeArt.Q_HEAD, 0.31, true), R._part(Vector3(0.0, 0.0, 0.0), 0.26), R._part(BeeArt.Q_ABD, 0.45)]

func build_drone(e: Enemies.Foe) -> void:
	var D := BeeArt.drone(e.g); e.k.D = D; e.k.wings = D.wings
	e.k.bow_m = "rest"; e.k.bow_t = randf_range(0.6, 1.6); e.k.draw = 0.0
	_pose_drone(e)
	e.no_far = true; e.fly = true; e.eye_h = 0.0; e.bar_y = 1.05; e.muzzle = Vector3(0.05, 0.12, 0.62)
	e.parts = [R._part(BeeArt.D_HELM, 0.28, true), R._part(Vector3.ZERO, 0.28), R._part(BeeArt.D_ABD, 0.37)]

# ---------------- the queen ----------------
## where her hands and what they hold go for each of her ways (her body's frame), eased toward each frame
const Q_POSES := {
	"idle": {"rh": Vector3(-0.62, -0.06, 0.1), "lh": Vector3(0.62, -0.32, 0.08), "pitch": 0.0, "spear": 0.0, "hive": Vector3.ZERO},
	"charge": {"rh": Vector3(-0.36, -0.04, 0.38), "lh": Vector3(0.56, -0.3, -0.04), "pitch": 0.22, "spear": 1.0, "hive": Vector3(0.0, 0.0, 0.25)},
	"call": {"rh": Vector3(-0.62, -0.02, 0.12), "lh": Vector3(0.34, 0.1, 0.5), "pitch": 0.1, "spear": 0.0, "hive": Vector3(0.45, 0.0, 0.0)},
	"honey": {"rh": Vector3(-0.6, -0.04, 0.1), "lh": Vector3(0.42, 0.62, 0.22), "pitch": -0.18, "spear": 0.0, "hive": Vector3(1.75, 0.0, 0.55)},
}

func _pose_queen(e: Enemies.Foe, k: float) -> void:
	var Q: Dictionary = e.k.Q; var P: Dictionary = e.k.pose; var want: Dictionary = Q_POSES[e.k.get("pose_name", "idle")]
	for key in ["rh", "lh", "pitch", "spear", "hive"]: P[key] = lerp(P[key], want[key], k)
	(Q.body as Node3D).rotation.x = float(P.pitch)
	var rh: Vector3 = P.rh; var lh: Vector3 = P.lh; var sp: float = P.spear
	# the right hand round the spear: upright at rest, couched forward for the charge
	var fist_r := Vector3(-0.25, 0.0, 1.0).lerp(Vector3(0.0, -1.0, 0.15), sp).normalized()
	BeeArt.lay_arm(Q.arms[0], rh, Vector3(-1.0, -1.0, -0.4), fist_r)
	var grip := rh + fist_r * 0.075
	var spear: Node3D = Q.spear; spear.transform = Transform3D(Basis(Vector3.RIGHT, sp * 1.45) * Basis(Vector3.FORWARD, sp * 0.12), grip)
	# the left hand by the hive's handle; the hive turned as the pose says (x tips it, y turns it, z leans it)
	var hv: Vector3 = P.hive; var fist_l := Vector3(0.2, 0.0, 1.0).normalized()
	BeeArt.lay_arm(Q.arms[1], lh, Vector3(1.0, -1.0, -0.4), fist_l)
	(Q.hive as Node3D).transform = Transform3D(Basis.from_euler(Vector3(hv.x, hv.y, hv.z)), lh + fist_l * 0.075)

func _set_pose(e: Enemies.Foe, name: String) -> void: e.k.pose_name = name

## the hive's hole where it is now, and the way out of it
func hole(e: Enemies.Foe) -> Array:
	var h: Node3D = e.k.Q.hole; var t := h.global_transform
	return [t.origin, t.basis.z.normalized()]

func queen(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var Q: Dictionary = k.Q; var en := R.en; var player := R.player; var game = R.game
	if not k.has("baseY"): k.baseY = e.pos.y
	var buff := float(k.buff_t) > 0.0
	BeeArt.beat(Q.wings, float(k.spin), 46.0 if e.alert else 30.0, 0.4)
	BeeArt.set_aura(Q, clampf(float(k.buff_t), 0.0, 1.0) * (0.75 + 0.25 * sin(float(k.spin) * 6.0)))
	_pose_queen(e, 1.0 - exp(-dt * 8.0))
	# the honey's work, whatever else she does: her health coming back, her speed
	if float(k.heal_t) > 0.0:
		var hd := minf(dt, float(k.heal_t)); k.heal_t = float(k.heal_t) - hd; e.hp = minf(e.max_hp, e.hp + e.max_hp * float(QUEEN.heal) * hd)
		if R.fx and randf() < dt * 12.0: R.fx.glow(e.pos + Vector3(randf_range(-0.8, 0.8), randf_range(-0.6, 1.2), randf_range(-0.8, 0.8)) * e.scale, Vector3(0, 1.4, 0), 0.6, 0.35, 0.06, Color(0.4, 1.0, 0.45, 0.85), 0.0, 1.0)
	if float(k.buff_t) > 0.0: k.buff_t = maxf(0.0, float(k.buff_t) - dt)
	k.honey_cd = maxf(0.0, float(k.honey_cd) - dt)
	if e.sealed or not e.alert:
		e.pos.y = float(k.baseY) + sin(float(k.spin) * 1.2) * 0.15; e.g.rotation.z = sin(float(k.spin) * 0.8) * 0.03
		if e.sealed: return
		if (e.los and dist < e.T.sight) or dist < 10.0: en.alarm(e)
		else: return
	if not k.get("roused", false):   # the first sight of you: her hive's alarm, every robot about her comes for you
		k.roused = true; Snd.play("alarm"); var n := 0
		for o in en.list:
			if o.robot and not o.alert and o != e and not o.boss and o.type != "mine" and not o.sealed and Vector2(o.pos.x - e.pos.x, o.pos.z - e.pos.z).length() < 75.0: en.alarm(o); n += 1
		if n > 0: game.say_feed("%s이 경보를 울렸습니다 · 로봇 %d대가 몰려옵니다" % [e.name, n])
	var Rm: Array = Ship.ROOMS[0]
	k.t = float(k.t) + dt
	match str(k.mode):
		"wind":   # the charge's wind-up: shaking, turning to you, the spear couched
			e.pos.x += randf_range(-1, 1) * 0.04; e.pos.y = _fly_y(e, e.pos.y + randf_range(-1, 1) * 0.03); R._turn(e, atan2(k.dash.at.x - e.pos.x, k.dash.at.z - e.pos.z), 6.0, dt)
			if float(k.t) >= float(QUEEN.wind): k.mode = "go"; k.dash.mode = "go"; k.t = 0.0; k.dash.v = (k.dash.at - e.pos).normalized(); Snd.play("swoosh", 1.0, e.pos)
			return
		"go":
			var sp: float = float(QUEEN.dash_speed) * (float(QUEEN.buff) if buff else 1.0); var v: Vector3 = k.dash.v
			var res := Phys.move_xz(e.pos, v.x * sp * dt, v.z * sp * dt, e.R * 0.8, 1.0, 0.0); e.pos = res[0]
			var gy := clampf(e.pos.y + v.y * sp * dt, 1.6, Ship.ceil_at(e.pos.x, e.pos.z) - 1.4); e.pos.y = _fly_y(e, gy)
			if absf(e.pos.y - gy) > 1e-4: res[1] = true   # (down onto the gallery's floor, or up under it: as into a wall)
			var pdx := player.pos.x - e.pos.x; var pdz := player.pos.z - e.pos.z; var py := clampf(e.pos.y, player.pos.y + 0.3, player.pos.y + Player.HEIGHT - 0.2)
			if not k.dash.hit and Vector3(pdx, e.pos.y - py, pdz).length() < e.R + 0.7:
				k.dash.hit = true
				if not player.slip(e.pos):
					player.hurt(float(QUEEN.dash_dmg), e.pos, "body", true); Snd.play("thud", 1.0, player.pos); Snd.play("metal", 1.0, player.pos); Snd.buzz(160)
					var l := maxf(sqrt(pdx * pdx + pdz * pdz), 0.001); player.vel.x += pdx / l * 13.0; player.vel.z += pdz / l * 13.0; player.vel.y = 4.5; player.grounded = false; player.shake = maxf(player.shake, 0.7)
			if res[1] or k.dash.hit or float(k.t) > float(QUEEN.go_t):
				k.mode = "rest"; k.dash.mode = "rest"; k.t = 0.0
				if res[1]:
					Snd.play("thud", 1.0, e.pos); player.shake = maxf(player.shake, 0.25 if dist < 20.0 else 0.0)
					if R.fx: R.fx.sparks(e.pos, 14, [1.0, 0.8, 0.4], 4.0)
			return
		"rest":   # after the charge: a sitting target for a moment
			if float(k.t) < float(QUEEN.rest_t): return
			k.mode = "move"; k.erase("dash"); _set_pose(e, "idle"); BeeArt.mood(Q, false)
		"call":   # the hive held up toward you; its drone bees out of the hole one after another
			R._turn(e, face_yaw, 4.0, dt)
			k.next = float(k.next) - dt
			if float(k.t) > float(QUEEN.call_at) and int(k.left) > 0 and float(k.next) <= 0.0: _bee_out(e); k.left = int(k.left) - 1; k.next = float(QUEEN.call_gap)
			if int(k.left) <= 0 and float(k.t) > float(QUEEN.call_t): k.mode = "move"; _set_pose(e, "idle")
			return
		"honey":   # the hive lifted, its honey poured into her mouth
			_honey_stream(e, true)
			if float(k.t) >= float(QUEEN.drink): k.mode = "move"; _set_pose(e, "idle"); BeeArt.mood(Q, false); _honey_stream(e, false)
			return
	# about you: keeping off at a middle distance, sliding from side to side, up over your head
	e.strafe_t -= dt
	if e.strafe_t <= 0.0: e.strafe *= -1.0; e.strafe_t = randf_range(1.6, 3.2)
	var f := to / dist; var fwd := 0.6 if not e.los else (0.8 if dist > 16.0 else (-0.8 if dist < 9.0 else 0.0)); var sp2: float = e.T.speed * (float(QUEEN.buff) if buff else 1.0)
	var was_out: bool = e.pos.x < Rm[0] + 2.2   # (in the doorway to the corridor, or out in its mouth)
	e.pos = Phys.move_xz(e.pos, (f.x * fwd - f.y * e.strafe * 0.9) * sp2 * dt, (f.y * fwd + f.x * e.strafe * 0.9) * sp2 * dt, e.R, 1.0, 0.0)[0]
	# kept in the control room, but for out through its door (in its west wall, by the stairs' feet) into the corridor's mouth, not
	# through its walls. (Until 1.57.0 these were the bounds of the room before it was turned round to face its door in 1.37.0, the
	# door then at its east end: by the window wall she was put out at z -11..-4, far outside the ship, and was lost to the fight)
	var D: Dictionary = Ship.DOORS[0]; var mz0: float = float(D.z0) + 1.5; var mz1: float = float(D.z1) - 1.5
	if was_out: e.pos.z = clampf(e.pos.z, mz0, mz1)
	else: e.pos.z = clampf(e.pos.z, Rm[1] + 2.2, Rm[3] - 2.2)
	e.pos.x = clampf(e.pos.x, (Rm[0] - 5.0) if (e.pos.z >= mz0 and e.pos.z <= mz1) else (Rm[0] + 2.2), Rm[2] - 2.2)
	var ty := clampf(player.pos.y + 3.2 + sin(float(k.spin) * 0.9) * 0.6, 2.8, (float(D.h) if e.pos.x < Rm[0] + 1.0 else float(Rm[4])) - 2.0)
	e.pos.y = _fly_y(e, e.pos.y + (ty - e.pos.y) * (1.0 - exp(-dt * 1.5))); R._turn(e, face_yaw, 3.0, dt); e.g.rotation.z = lerpf(e.g.rotation.z, -e.strafe * 0.1, 1.0 - exp(-dt * 3.0))
	# her next way
	k.skillT = float(k.get("skillT", float(QUEEN.first))) - dt
	if float(k.skillT) > 0.0 or dist > 45.0: return
	k.skillT = randf_range(float(QUEEN.gap[0]), float(QUEEN.gap[1])); var last: String = k.get("last", "")
	if e.hp <= e.max_hp * float(QUEEN.honey_below) and float(k.honey_cd) <= 0.0: _honey(e); return
	var bees := en.list.filter(func(o): return o.alive and o.type == "mbee").size()
	var can_call: bool = bees + int(QUEEN.call_n) <= int(QUEEN.cap)
	var want := "dash" if (last == "call" or not can_call) else ("call" if last == "dash" else ("call" if randf() < 0.5 else "dash"))
	if want == "call" and can_call:
		k.last = "call"; k.mode = "call"; k.t = 0.0; k.left = int(QUEEN.call_n); k.next = 0.0; _set_pose(e, "call"); Snd.play("rd_wake", 0.8, e.pos)
	elif e.los and dist > 4.0:
		k.last = "dash"; k.mode = "wind"; k.t = 0.0; k.dash = {"mode": "wind", "at": Vector3(player.pos.x, player.pos.y + 1.2, player.pos.z), "hit": false, "v": Vector3.ZERO}
		_set_pose(e, "charge"); BeeArt.mood(Q, true); Snd.play("charge", 1.0, e.pos); Snd.play("rage", 0.6, e.pos)

## a height for her kept out of what is over and under her (the gallery's floor, a console): she rises or sinks only as far as the
## nearest, and goes round its edge (bug, 1.57.0: sunk into the gallery's floor, Phys.move_xz put her out at its edge the next frame,
## as much as 15 m away)
func _fly_y(e: Enemies.Foe, y: float) -> float:
	var lo := Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, e.R) + 0.02; var hi := Phys.ceil_at(e.pos.x, e.pos.y, e.pos.z, e.R, 1.0) - 1.02
	return clampf(y, minf(lo, e.pos.y), maxf(hi, e.pos.y))

## a drone bee out of her hive's hole: small at first, growing to its size as it flies out along the hole's way
func _bee_out(e: Enemies.Foe) -> void:
	var h := hole(e); var at: Vector3 = h[0]; var out: Vector3 = h[1]
	var b := R.en.spawn("mbee", at.x, at.z, {"y": at.y, "yaw": e.yaw, "scale": 1.0})
	b.from_bee = true; b.alert = true; b.awake = true; b.lod = 0.0
	b.k.grow = 0.0; b.k.grow_from = at; b.k.grow_way = (out + Vector3(randf_range(-0.35, 0.35), randf_range(-0.1, 0.25), randf_range(-0.35, 0.35))).normalized()
	_grow(b, 0.0)
	R.game.goal += 1
	Snd.play("toy_pop", 1.0, at); if R.fx: R.fx.puff(at, 3, 0.9, 0.3)

## a new drone bee's size on its way out of the hive (0 just out of the hole, 1 its own size)
func _grow(b: Enemies.Foe, k: float) -> void:
	var s := lerpf(0.14, 1.0, k * k * (3.0 - 2.0 * k)); b.scale = s; b.R = b.T.r * s; b.H = b.T.h * s; b.g.scale = Vector3.ONE * s
	var fr: Vector3 = b.k.grow_from; var way: Vector3 = b.k.grow_way; b.pos = fr + way * (2.6 * (1.0 - pow(1.0 - k, 2.0)))

## the honey: drunk at once, its health over five seconds, its speed for fifteen
func _honey(e: Enemies.Foe) -> void:
	var k := e.k; k.mode = "honey"; k.t = 0.0; k.honey_cd = float(QUEEN.honey_cd); k.heal_t = float(QUEEN.heal_t); k.buff_t = float(QUEEN.buff_t)
	_set_pose(e, "honey"); BeeArt.mood(k.Q, true)
	Snd.play("gulp", 1.0, e.pos); Snd.play("rd_bless", 0.8, e.pos)
	R.game.say_feed("%s이 꿀을 마셨습니다 · 5초 동안 체력 회복, 15초 동안 30%% 빨라짐" % e.name)

## the stream of honey from the hive's hole into her mouth while she drinks (a golden line, drops at her lips)
func _honey_stream(e: Enemies.Foe, on: bool) -> void:
	var k := e.k
	if not k.has("stream"):
		var n := MeshInstance3D.new(); n.mesh = RaceArt.stick_mesh("b_honey", 0.03, Color("f0a810"), 0, 0.6); n.material_override = BeeArt.queen_honey_mat(); R.en.add_child(n); k.stream = n
	var n2: MeshInstance3D = k.stream; n2.visible = on and float(k.t) > 0.35
	if not n2.visible: return
	var h := hole(e); var Q: Dictionary = k.Q; var mouth: Vector3 = (Q.head as Node3D).global_transform * (BeeArt.Q_MOUTH - BeeArt.Q_HEAD)
	n2.global_transform = Transform3D.IDENTITY; RaceArt.stretch(n2, h[0], mouth)
	if R.fx and randf() < 0.3: R.fx.glow(mouth, Vector3(randf_range(-0.5, 0.5), -0.8, randf_range(-0.5, 0.5)), 0.5, 0.18, 0.04, Color(1.0, 0.72, 0.1, 0.9), 6.0, 0.6)

# ---------------- the drone bees ----------------
## its hands: the left forward with the bow, the right at the string (drawn back to its cheek, or over its shoulder at the quiver)
const D_BOW := Vector3(0.05, 0.12, 0.62)
const D_REST := Vector3(-0.02, 0.1, 0.5)
const D_CHEEK := Vector3(-0.07, 0.3, 0.16)
const D_QUIVER := Vector3(-0.2, 0.44, -0.2)

func _pose_drone(e: Enemies.Foe) -> void:
	var D: Dictionary = e.k.D; var m: String = e.k.bow_m; var t: float = e.k.bow_t
	var bowp := D_BOW; var hand := D_REST; var nocked := true
	match m:
		"draw": hand = D_REST.lerp(D_CHEEK, clampf(e.k.draw, 0.0, 1.0))
		"loose": hand = D_CHEEK + Vector3(-0.05, 0.02, -0.1) * clampf(1.0 - t / float(DRONE.loose), 0.0, 1.0); nocked = false
		"reach":
			var f := 1.0 - t / float(DRONE.reach); var u := sin(PI * clampf(f, 0.0, 1.0))
			hand = D_CHEEK.lerp(D_QUIVER, u) if f < 0.5 else D_QUIVER.lerp(D_REST, (f - 0.5) * 2.0); nocked = f > 0.75
	BeeArt.lay_arm(D.arms[1], bowp, Vector3(1.0, -0.6, -0.4), Vector3(-0.15, 0.0, 1.0))
	var bow: Node3D = D.bow; bow.position = bowp + Vector3(-0.01, 0.0, 0.075)
	BeeArt.lay_arm(D.arms[0], hand, Vector3(-0.5, 0.15, -1.0), (bowp - hand).normalized())   # (the drawing elbow out behind)
	var nk := hand + (bowp - hand).normalized() * 0.07
	var on_string := m == "draw" or m == "rest"
	BeeArt.string_to(D, bow.transform.affine_inverse() * nk if on_string else BeeArt.BOW_TOP.lerp(BeeArt.BOW_BOT, 0.5))
	var na: Node3D = D.nock; na.visible = nocked and m != "loose"
	if na.visible: var dir := (bow.position - nk).normalized(); na.transform = Transform3D(Basis.looking_at(-dir, Vector3.UP), nk + dir * 0.42)

## where the arrow leaves from (the bow's grip, out in the world)
func _bow_at(e: Enemies.Foe) -> Vector3:
	var bow: Node3D = e.k.D.bow; return bow.global_position

func drone(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var player := R.player; var en := R.en
	BeeArt.beat(k.D.wings, float(k.spin) + float(k.seed), 48.0 if e.alert else 34.0, 0.42)
	if k.has("grow") and float(k.grow) < 1.0:   # just out of the queen's hive: growing, flying clear
		k.grow = minf(1.0, float(k.grow) + dt / float(QUEEN.grow)); _grow(e, float(k.grow)); R._turn(e, face_yaw, 6.0, dt); _pose_drone(e); return
	var ceil := Ship.ceil_at(e.pos.x, e.pos.z) - 1.2
	if e.sealed or not e.alert:
		if not k.has("baseY"): k.baseY = e.pos.y
		e.pos.y = float(k.baseY) + sin(float(k.spin) * 1.6 + float(k.seed)) * 0.12; _pose_drone(e)
		if e.sealed: return
		if (e.los and dist < e.T.sight) or dist < 8.0: en.alarm(e); R.call_near(e, 18.0)
		return
	# above you at a distance, sliding side to side; the walking grid's way when it cannot see you
	var lo := Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, e.R) + 2.0
	var ty := minf(maxf(player.pos.y + 3.6 + sin(float(k.spin) * 1.1 + float(k.seed)) * 0.8, lo), ceil)
	e.pos.y += (ty - e.pos.y) * (1.0 - exp(-dt * 1.4))
	e.strafe_t -= dt
	if e.strafe_t <= 0.0: e.strafe *= -1.0; e.strafe_t = randf_range(1.4, 3.0)
	var f := to / dist; var fd := Phys.flow_dir(e.pos.x, e.pos.z)
	if not e.los and fd != Vector2.ZERO: f = fd
	var fwd := 1.0 if (not e.los or dist > float(DRONE.far)) else (-0.8 if dist < float(DRONE.near) else 0.0); var side := 0.7 if e.los else 0.0
	var drawing: bool = k.bow_m == "draw"
	var sp: float = e.T.speed * (0.45 if drawing else 1.0)
	var res := Phys.move_xz(e.pos, (f.x * fwd - f.y * e.strafe * side) * sp * dt, (f.y * fwd + f.x * e.strafe * side) * sp * dt, e.R, e.H, 0.8); e.pos = res[0]
	if res[1]: e.strafe *= -1.0
	R._turn(e, face_yaw, 5.0, dt)
	e.g.rotation.x = lerpf(e.g.rotation.x, clampf(atan2(e.pos.y - (player.pos.y + 1.2), dist) * 0.6, -0.4, 0.5), 1.0 - exp(-dt * 4.0))
	# the bow: rest, draw (slowly, the arrow on the string), loose, reach for the next
	k.bow_t = float(k.bow_t) - dt
	match str(k.bow_m):
		"rest":
			if float(k.bow_t) <= 0.0 and e.los and dist < e.T.range: k.bow_m = "draw"; k.draw = 0.0; Snd.play("rm_xbow_charge", 0.5, e.pos)
		"draw":
			k.draw = minf(1.0, float(k.draw) + dt / float(DRONE.draw))
			if float(k.draw) >= 1.0 and e.los: k.bow_m = "loose"; k.bow_t = float(DRONE.loose); _loose(e, dist)
			elif float(k.draw) >= 1.0 and float(k.bow_t) < -2.0: k.bow_m = "rest"; k.bow_t = 0.5   # (lost you while drawn: lets it down)
		"loose":
			if float(k.bow_t) <= 0.0: k.bow_m = "reach"; k.bow_t = float(DRONE.reach)
		"reach":
			if float(k.bow_t) <= 0.0: k.bow_m = "rest"; k.bow_t = randf_range(DRONE.rest[0], DRONE.rest[1])
	_pose_drone(e)

## an arrow off the string at you: led for how you move and lifted for its drop, aimed true (1.37.0, the owner's: until then a
## little off on purpose, so that from 15 m an arrow at you standing still hit about half the time)
func _loose(e: Enemies.Foe, _dist: float) -> void:
	var player := R.player; var from := _bow_at(e); var sp: float = ARROW.speed
	var chest := Vector3(player.pos.x, player.pos.y + 1.2, player.pos.z); var t := from.distance_to(chest) / sp
	var aim := chest + Vector3(player.vel.x, 0.0, player.vel.z) * t * 0.8 + Vector3(0.0, 0.5 * float(ARROW.grav) * t * t, 0.0)
	shoot(from, (aim - from).normalized() * sp, float(ARROW.dmg) * e.dmg_mul)
	Snd.play("elf_arrow", 1.0, from)

# ---------------- arrows ----------------
func shoot(from: Vector3, v: Vector3, dmg: float) -> void:
	if arrows.size() >= MAX_ARROWS: arrows.pop_front()
	arrows.push_back({"p": from, "v": v, "life": float(ARROW.life), "stuck": false, "dmg": dmg, "whiz": false})

func tick(dt: float) -> void:
	if arrows.is_empty():
		if _mm != null and is_instance_valid(_mm): _mm.multimesh.visible_instance_count = 0
		return
	var player := R.player; var foot := player.pos
	for i in range(arrows.size() - 1, -1, -1):
		var a: Dictionary = arrows[i]; a.life = float(a.life) - dt
		if a.stuck:
			if float(a.life) <= 0.0: arrows.remove_at(i)
			continue
		if float(a.life) <= 0.0: arrows.remove_at(i); continue
		var p: Vector3 = a.p; var v: Vector3 = a.v; v.y -= float(ARROW.grav) * dt; a.v = v
		var step := v * dt; var L := step.length(); var dir := step / L
		# you: the arrow's path past the line from your ankles to the top of your head
		var c := _seg_near(p, p + step, Vector3(foot.x, foot.y + 0.25, foot.z), Vector3(foot.x, foot.y + Player.HEIGHT - 0.1, foot.z))
		if c < 0.42 and not R.game.ended and not a.has("past"):
			if player.slip(p): a["past"] = true   # (slipped: it flies on past you)
			else: player.hurt(float(a.dmg), p, "body", true); Snd.play("hit", 0.8, player.pos); arrows.remove_at(i); continue
		if not a.whiz and c < 2.2: a.whiz = true; Snd.play("whiz", 0.8, p)
		var tw := R.en.tower.ray(p, dir, L) if R.en.tower != null else -1.0
		if tw >= 0.0: R.en.tower.hurt(float(a.dmg), p + dir * tw, p); arrows.remove_at(i); continue   # (into your giant turret, (다음 버전))
		if Phys.raycast_static(p, dir, L):   # into a wall or the floor: it stays there, quivering, a few seconds
			var lo := 0.0; var hi := L
			for j in 5:
				var mid := (lo + hi) * 0.5
				if Phys.raycast_static(p, dir, mid): hi = mid
				else: lo = mid
			a.p = p + dir * hi; a.stuck = true; a.life = float(ARROW.stick); a.v = dir; Snd.play("thud", 0.5, a.p)
			continue
		a.p = p + step
	_draw()

## the nearest the segment a-b comes to the segment c-d
func _seg_near(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> float:
	return Robots.seg_dist(a, b, c, d)

func _draw() -> void:
	if _mm == null or not is_instance_valid(_mm):
		_mm = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = BeeArt.arrow_mesh(); mm.instance_count = MAX_ARROWS
		_mm.multimesh = mm; _mm.material_override = BeeArt.art(); _mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; R.en.add_child(_mm)
	var M := _mm.multimesh; var n := 0
	for a: Dictionary in arrows:
		var v: Vector3 = a.v; var d := v.normalized() if v.length() > 0.001 else Vector3.FORWARD
		var tip: Vector3 = a.p
		var b := Basis.looking_at(-d, Vector3.UP if absf(d.y) < 0.98 else Vector3.RIGHT)
		M.set_instance_transform(n, Transform3D(b, tip - d * 0.55)); n += 1
	M.visible_instance_count = n
