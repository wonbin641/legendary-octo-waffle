class_name Bees
extends RefCounted
## 4-2's bees (1.29.0, the owner's design; the drone bees' looks are BeeArt's, the queen's QueenArt's since 1.102.0).
## The queen bee drone (여왕벌드론) has three ways, one after another with a pause between:
##   1. a charge: she gathers light round her and her spear as the owner's film shows, turning after you; then her aim is fast, her
##      wind-up as ever, a shout, and she flies straight at where you stood; a hit is 220 and a hard shove, a wall stops her, and she
##      hangs there a second
##   2. drone bees out of her hive: she holds it up toward you and three come out of its hole one after another, small as they
##      come out and growing to their size as they fly clear (only while that keeps them at QUEEN.cap or fewer)
##   3. honey: only once she is down to QUEEN.honey_below of her health and not again for QUEEN.honey_cd s; she opens the hive and
##      drinks from its rim, as the owner's film shows: half her health back over five seconds (a tenth a second), and fifteen
##      seconds a third quicker, a green light about her while it lasts
## The drone bees (수컷벌 드론) are archers: they keep their distance above you, draw (you see the arrow on the string), loose,
## reach over their shoulder for the next arrow from the quiver. Their arrows fly as arrows do (a little drop), aimed true (1.37.0),
## and stick where they hit.

## the queen (1.32.0, the owner's: she was too strong): each of her ways takes longer from its start to its end, so there is
## time to see it coming and get out of its way, and she goes on to the next less often. wind: the charge's wind-up (was 0.75 s),
## dash_speed (was 26 m/s), go_t: the longest a charge flies, rest_t: the stop after it (was 1 s); call_at: the hive held up before
## the first drone bee comes out (was 0.55 s), call_gap: between them (was 0.32 s), call_t: the least the call lasts (was 2 s);
## drink: the honey drunk (was 1.6 s), honey_cd (was 30 s); gap: how long she moves about between two ways (was 3.5 to 5 s),
## first: before her first (was 3 s). cap: three more drone bees only while that keeps them at 11 or fewer.
## 1.102.0, the owner's films of two of her ways: gather: before the wind-up, what the film shows first (light round her waist, her
## eyes, her spear); she only hovers and turns after you, and where you are at its end is where she aims, so the 1.3 s to get out of
## her way are as they were. drink: the honey drunk as long as the film has it (was 2.5 s). What the two add to her ways is taken off
## the time to her next one (sup: how long the honey took before), so she comes at you no less often and no more
const QUEEN := {"dash_dmg": 220.0, "dash_speed": 20.0, "gather": 1.7, "wind": 1.3, "go_t": 1.5, "rest_t": 1.5, "call_n": 3, "call_at": 1.0, "call_gap": 0.55, "call_t": 3.0,
	"cap": 11, "grow": 0.9, "honey_below": 0.6, "honey_cd": 40.0, "heal": 0.1, "heal_t": 5.0, "buff": 1.3, "buff_t": 15.0, "drink": 5.7, "sup": 2.5,
	"gap": [6.0, 8.0], "first": 4.0, "keep": [9.0, 16.0], "alarm": 75.0}   # (keep: nearer than this she backs away, further off she comes; alarm: how far off her robots still hear it)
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

var fx: QueenFx = null   # what shows round the queen as she does her ways (one for the ship)
func show() -> QueenFx:
	if fx == null or not is_instance_valid(fx): fx = QueenFx.new(); R.en.add_child(fx)
	return fx

func clear() -> void:
	if fx != null and is_instance_valid(fx): fx.clear()
	arrows.clear()
	if _mm != null and is_instance_valid(_mm): _mm.multimesh.visible_instance_count = 0

# ---------------- building ----------------
func build_queen(e: Enemies.Foe) -> void:
	e.k.mode = "move"; e.k.t = 0.0; e.k.honey_cd = 0.0; e.k.heal_t = 0.0; e.k.buff_t = 0.0
	e.no_far = true; e.fly = true; e.eye_h = 0.0; e.bar_y = 1.6; e.muzzle = Vector3.ZERO
	e.parts = [R._part(QueenArt.SKULL, 0.31, true), R._part(Vector3(0.0, 0.0, 0.0), 0.26), R._part(QueenArt.Rig.ABD, 0.45)]
	e.art = QueenArt.make(e.g, e, R); e.art.phone = R.en.phone; e.art.fx = show()   # (how she looks and moves: from e.k.mode and e.k.t below)

func build_drone(e: Enemies.Foe) -> void:
	var D := BeeArt.drone(e.g); e.k.D = D; e.k.wings = D.wings
	e.k.bow_m = "rest"; e.k.bow_t = randf_range(0.6, 1.6); e.k.draw = 0.0
	_pose_drone(e)
	e.no_far = true; e.fly = true; e.eye_h = 0.0; e.bar_y = 1.05; e.muzzle = Vector3(0.05, 0.12, 0.62)
	e.parts = [R._part(BeeArt.D_HELM, 0.28, true), R._part(Vector3.ZERO, 0.28), R._part(BeeArt.D_ABD, 0.37)]

# ---------------- the queen ----------------
## her ways are heard on her rig's clock since 1.102.0 (QueenFx.HEARD). The sounds they had here before each drew its take from the
## fight's random numbers (none with the sound off): drawn still, so that all that follows them comes as it did
func _drew(n: int) -> void:
	if Snd.volume > 0.0: for i in n: randi()
## her open hive's mouth where it is now, and the way out of it
func hole(e: Enemies.Foe) -> Array: return e.art.hole()

func queen(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var en := R.en; var player := R.player; var game = R.game
	if not k.has("baseY"): k.baseY = e.pos.y
	var buff := float(k.buff_t) > 0.0
	# the honey's work, whatever else she does: her health coming back, her speed
	if float(k.heal_t) > 0.0:
		var hd := minf(dt, float(k.heal_t)); k.heal_t = float(k.heal_t) - hd; e.hp = minf(e.max_hp, e.hp + e.max_hp * float(QUEEN.heal) * hd)
		if R.fx and randf() < dt * 12.0: R.fx.glow(e.pos + Vector3(randf_range(-0.8, 0.8), randf_range(-0.6, 1.2), randf_range(-0.8, 0.8)) * e.scale, Vector3(0, 1.4, 0), 0.6, 0.35, 0.06, Color(0.4, 1.0, 0.45, 0.85), 0.0, 1.0)
	if float(k.buff_t) > 0.0: k.buff_t = maxf(0.0, float(k.buff_t) - dt)
	k.honey_cd = maxf(0.0, float(k.honey_cd) - dt)
	if e.sealed or not e.alert:
		e.pos.y = float(k.baseY) + sin(float(k.spin) * 1.2) * 0.15
		if e.sealed: return
		if (e.los and dist < e.T.sight) or dist < 10.0: en.alarm(e)
		else: return
	if not k.get("roused", false):   # the first sight of you: her hive's alarm, every robot about her comes for you
		k.roused = true; Snd.play("alarm"); var n := 0
		for o in en.list:
			if o.robot and not o.alert and o != e and not o.boss and o.type != "mine" and not o.sealed and Vector2(o.pos.x - e.pos.x, o.pos.z - e.pos.z).length() < float(QUEEN.alarm): en.alarm(o); n += 1
		if n > 0: game.say_feed("%s이 경보를 울렸습니다 · 로봇 %d대가 몰려옵니다" % [e.name, n])
	var Rm: Array = Ship.ROOMS[0]
	k.t = float(k.t) + dt
	var led := R.led(e)   # (협동: what she does next is told by the copy that keeps her: told, below)
	match str(k.mode):
		"wind":   # the charge: gathering first (until 0), turning after you; then the wind-up, shaking, her aim fast
			if float(k.t) < 0.0:
				k.skillT = float(k.skillT) - dt; R._turn(e, face_yaw, 4.0, dt)
				if e.los: k.dash.at = Vector3(player.pos.x, player.pos.y + 1.2, player.pos.z)
				return
			e.pos.x += randf_range(-1, 1) * 0.04; e.pos.y = _fly_y(e, e.pos.y + randf_range(-1, 1) * 0.03); R._turn(e, atan2(k.dash.at.x - e.pos.x, k.dash.at.z - e.pos.z), 6.0, dt)
			if float(k.t) >= float(QUEEN.wind) + (LATE if led else 0.0): _go(e, (k.dash.at - e.pos).normalized())
			return
		"go":
			var sp: float = float(QUEEN.dash_speed) * (float(QUEEN.buff) if buff else 1.0); var v: Vector3 = k.dash.v
			var res := Phys.move_xz(e.pos, v.x * sp * dt, v.z * sp * dt, _room(e, e.R * 0.8), 1.0, 0.0); e.pos = res[0]
			var gy := clampf(e.pos.y + v.y * sp * dt, 1.6, Ship.ceil_at(e.pos.x, e.pos.z) - 1.4); e.pos.y = _fly_y(e, gy)
			if absf(e.pos.y - gy) > 1e-4: res[1] = true   # (down onto the gallery's floor, or up under it: as into a wall)
			if not k.dash.hit and en.crew != null and en.crew.meets(e.pos, e.R + 0.7): player = R.player   # (협동: you in her way to a friend)
			var pdx := player.pos.x - e.pos.x; var pdz := player.pos.z - e.pos.z; var py := clampf(e.pos.y, player.pos.y + 0.3, player.pos.y + Player.HEIGHT - 0.2)
			if not k.dash.hit and Vector3(pdx, e.pos.y - py, pdz).length() < e.R + 0.7:
				k.dash.hit = true
				if not player.slip(e.pos):
					player.hurt(float(QUEEN.dash_dmg), e.pos, "body", true); Snd.play("thud", 1.0, player.pos); Snd.play("metal", 1.0, player.pos); Snd.buzz(160)
					var l := maxf(sqrt(pdx * pdx + pdz * pdz), 0.001); player.vel.x += pdx / l * 13.0; player.vel.z += pdz / l * 13.0; player.vel.y = 4.5; player.grounded = false; player.shake = maxf(player.shake, 0.7)
			if float(k.t) > float(QUEEN.go_t) + LATE if led else (res[1] or k.dash.hit or float(k.t) > float(QUEEN.go_t)): _stop(e, res[1], dist)
			return
		"rest":   # after the charge: a sitting target for a moment
			if float(k.t) < float(QUEEN.rest_t): return
			k.mode = "move"; k.erase("dash")
		"call":   # the hive held out open; its drone bees out of it one after another
			R._turn(e, face_yaw, 4.0, dt)
			k.next = float(k.next) - dt
			if float(k.t) > float(QUEEN.call_at) and int(k.left) > 0 and float(k.next) <= 0.0: _bee_out(e); k.left = int(k.left) - 1; k.next = float(QUEEN.call_gap) / _more()
			if int(k.left) <= 0 and float(k.t) > float(QUEEN.call_t): k.mode = "move"
			return
		"honey":   # the hive open on her palm, its honey drunk from the rim
			if float(k.t) > float(QUEEN.sup): k.skillT = float(k.skillT) - dt
			if float(k.t) >= float(QUEEN.drink): k.mode = "move"
			return
	# about you: keeping off at a middle distance, sliding from side to side, up over your head
	e.strafe_t -= dt
	if e.strafe_t <= 0.0: e.strafe *= -1.0; e.strafe_t = randf_range(1.6, 3.2)
	var f := to / dist; var fwd := 0.6 if not e.los else (0.8 if dist > float(QUEEN.keep[1]) else (-0.8 if dist < float(QUEEN.keep[0]) else 0.0)); var sp2: float = e.T.speed * (float(QUEEN.buff) if buff else 1.0)
	var D: Dictionary = Ship.DOORS[0]; var was := e.pos; var off := 2.5 * dt
	var was_out: bool = e.pos.x < Rm[0] or (e.pos.x < Rm[0] + 2.2 and e.pos.z > float(D.z0) and e.pos.z < float(D.z1))   # (in the doorway to the corridor, or out in its mouth; not by the wall beside it, where a charge may end)
	e.pos = Phys.move_xz(e.pos, (f.x * fwd - f.y * e.strafe * 0.9) * sp2 * dt, (f.y * fwd + f.x * e.strafe * 0.9) * sp2 * dt, _room(e, e.R), 1.0, 0.0)[0]
	# kept in the control room, but for out through its door (in its west wall, by the stairs' feet) into the corridor's mouth, not
	# through its walls. (Until 1.57.0 these were the bounds of the room before it was turned round to face its door in 1.37.0, the
	# door then at its east end: by the window wall she was put out at z -11..-4, far outside the ship, and was lost to the fight.)
	# From nearer a wall than these, where a charge ended, she comes away at her own pace (off)
	var mz0: float = float(D.z0) + 1.5; var mz1: float = float(D.z1) - 1.5
	var lo_z: float = mz0 if was_out else Rm[1] + 2.2; var hi_z: float = mz1 if was_out else Rm[3] - 2.2
	e.pos.z = clampf(e.pos.z, minf(lo_z, was.z + off), maxf(hi_z, was.z - off))
	var lo_x: float = Rm[0] - 5.0 if was_out or (e.pos.z >= mz0 and e.pos.z <= mz1) else Rm[0] + 2.2
	e.pos.x = clampf(e.pos.x, minf(lo_x, was.x + off), maxf(Rm[2] - 2.2, was.x - off))
	var ty := clampf(player.pos.y + 3.2 + sin(float(k.spin) * 0.9) * 0.6, 2.8, (float(D.h) if e.pos.x < Rm[0] + 1.0 else float(Rm[4])) - 2.0)
	e.pos.y = _fly_y(e, e.pos.y + (ty - e.pos.y) * (1.0 - exp(-dt * 1.5))); R._turn(e, face_yaw, 3.0, dt)
	# her next way
	k.skillT = float(k.get("skillT", float(QUEEN.first))) - dt
	if float(k.skillT) > 0.0 or dist > 45.0 or led: return
	k.skillT = randf_range(float(QUEEN.gap[0]), float(QUEEN.gap[1])); var last: String = k.get("last", "")
	if e.hp <= e.max_hp * float(QUEEN.honey_below) and float(k.honey_cd) <= 0.0: _honey(e); return
	var bees := en.list.filter(func(o): return o.alive and o.type == "mbee").size()
	var can_call: bool = bees + roundi(int(QUEEN.call_n) * _more()) <= roundi(int(QUEEN.cap) * _more())
	var want := "dash" if (last == "call" or not can_call) else ("call" if last == "dash" else ("call" if randf() < 0.5 else "dash"))
	if want == "call" and can_call: _call(e)
	elif e.los and dist > 4.0: _wind(e)

## each of her ways begun: by herself, or on the other copies by the word of the one that keeps her (협동, after 1.112.0)
const LATE := 0.7   # (so long past its time that word is waited for)
func _more() -> float: return R.en.crew.more if R.en.crew != null else 1.0   # (협동: as many more of her drones as of everybody)
func _wind(e: Enemies.Foe) -> void:
	var k := e.k; var P := R.player; k.last = "dash"; k.mode = "wind"; k.t = -float(QUEEN.gather); k.dash = {"mode": "wind", "at": Vector3(P.pos.x, P.pos.y + 1.2, P.pos.z), "hit": false, "v": Vector3.ZERO}; _drew(2); _tell(e, "wind")
func _go(e: Enemies.Foe, v: Vector3) -> void: var k := e.k; k.mode = "go"; k.dash.mode = "go"; k.t = 0.0; k.dash.v = v; _drew(1); _tell(e, "go", [v])
func _stop(e: Enemies.Foe, wall: bool, dist: float) -> void:
	var k := e.k; k.mode = "rest"; k.dash.mode = "rest"; k.t = 0.0; _tell(e, "rest", [wall])
	if wall:
		Snd.play("thud", 1.0, e.pos); R.player.shake = maxf(R.player.shake, 0.25 if dist < 20.0 else 0.0)
		if R.fx: R.fx.sparks(e.pos, 14, [1.0, 0.8, 0.4], 4.0)
func _call(e: Enemies.Foe) -> void: var k := e.k; k.last = "call"; k.mode = "call"; k.t = 0.0; k.left = roundi(int(QUEEN.call_n) * _more()); k.next = 0.0; Snd.play("rd_wake", 0.8, e.pos); _tell(e, "call")
var _told := false
func _tell(e: Enemies.Foe, what: String, l := []) -> void: if not _told and R.en.crew != null and not R.led(e): R.tell(e, what, l)
func told(e: Enemies.Foe, what: String, l: Array) -> void:
	var k := e.k; _told = true
	if what in ["go", "rest"] and not k.has("dash"): k.dash = {"mode": "wind", "at": R.player.pos, "hit": false, "v": Vector3.ZERO}
	match what:
		"wind": _wind(e)
		"go": _go(e, l[0])
		"rest": _stop(e, bool(l[0]), e.dist)
		"call": _call(e)
		"honey": _honey(e)
	if what in ["wind", "call", "honey"]: k.skillT = randf_range(float(QUEEN.gap[0]), float(QUEEN.gap[1]))
	_told = false

## how wide she can be taken to be where she is: `most`, or less where something is nearer than that. A charge ends nearer a wall, a
## console or a crate than she keeps when she flies about, and moved as wider than there is room for Phys.move_xz puts her out at the
## far side of it: through the wall beside the door into the corridor, or from one end of a wall to the other (bug, put right in
## 1.102.0: nearly every charge that ended at something was followed by such a leap, of as much as 44 m)
func _room(e: Enemies.Foe, most: float) -> float:
	var r := most
	while r > 0.3 and Phys.collide_at(e.pos.x, e.pos.y, e.pos.z, r, 1.0) != null: r -= 0.2
	return r

## a height for her kept out of what is over and under her (the gallery's floor, a console): she rises or sinks only as far as the
## nearest, and goes round its edge (bug, 1.57.0: sunk into the gallery's floor, Phys.move_xz put her out at its edge the next frame,
## as much as 15 m away)
func _fly_y(e: Enemies.Foe, y: float) -> float:
	var lo := Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, e.R) + 0.02; var hi := Phys.ceil_at(e.pos.x, e.pos.y, e.pos.z, e.R, 1.0) - 1.02
	return clampf(y, minf(lo, e.pos.y), maxf(hi, e.pos.y))

## a drone bee out of her hive's hole: small at first, growing to its size as it flies out along the hole's way
func _bee_out(e: Enemies.Foe) -> void:
	if R.led(e): return   # (협동: out of her where she is kept, and told: CrewShip.made)
	var h := hole(e); var at: Vector3 = h[0]; var out: Vector3 = h[1]
	var b := R.en.spawn("mbee", at.x, at.z, {"y": at.y, "yaw": e.yaw, "scale": 1.0})
	b.from_bee = true; b.alert = true; b.awake = true; b.lod = 0.0
	fly_out(b, at, (out + Vector3(randf_range(-0.35, 0.35), randf_range(-0.1, 0.25), randf_range(-0.35, 0.35))).normalized())
func fly_out(b: Enemies.Foe, at: Vector3, way: Vector3) -> void:
	b.k.grow = 0.0; b.k.grow_from = at; b.k.grow_way = way
	_grow(b, 0.0)
	R.game.goal += 1
	Snd.play("toy_pop", 1.0, at); if R.fx: R.fx.puff(at, 3, 0.9, 0.3)

## a new drone bee's size on its way out of the hive (0 just out of the hole, 1 its own size)
func _grow(b: Enemies.Foe, k: float) -> void:
	var s := lerpf(0.14, 1.0, k * k * (3.0 - 2.0 * k)); b.scale = s; b.R = b.T.r * s; b.H = b.T.h * s; b.g.scale = Vector3.ONE * s
	var fr: Vector3 = b.k.grow_from; var way: Vector3 = b.k.grow_way; b.pos = fr + way * (2.6 * (1.0 - pow(1.0 - k, 2.0)))

## the honey: drunk at once, its health over five seconds, its speed for fifteen
func _honey(e: Enemies.Foe) -> void:
	_tell(e, "honey"); var k := e.k; k.mode = "honey"; k.t = 0.0; k.honey_cd = float(QUEEN.honey_cd); k.heal_t = float(QUEEN.heal_t); k.buff_t = float(QUEEN.buff_t); _drew(2)
	R.game.say_feed("%s이 꿀을 마셨습니다 · 5초 동안 체력 회복, 15초 동안 30%% 빨라짐" % e.name)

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
	shoot(from, (aim - from).normalized() * sp, float(ARROW.dmg) * e.dmg_mul, e)
	Snd.play("elf_arrow", 1.0, from)

# ---------------- arrows ----------------
func shoot(from: Vector3, v: Vector3, dmg: float, by = null) -> void:
	if arrows.size() >= MAX_ARROWS: arrows.pop_front()
	arrows.push_back({"p": from, "v": v, "life": float(ARROW.life), "stuck": false, "dmg": dmg, "whiz": false, "by": by, "src": from})

func tick(dt: float) -> void:
	if fx != null and is_instance_valid(fx): fx.run(dt)
	if arrows.is_empty():
		if _mm != null and is_instance_valid(_mm): _mm.multimesh.visible_instance_count = 0
		return
	var player := R.player; var foot := player.pos; var halt: Whisper = R.en.whisper if R.en.whisper != null and R.en.whisper.halts() else null
	for i in range(arrows.size() - 1, -1, -1):
		var a: Dictionary = arrows[i]
		if halt != null and not a.stuck: a.p = halt.still(a, a.p, a.v, dt); continue   # (시간정지, 1.107.0)
		a.life = float(a.life) - dt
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
		if tw >= 0.0: R.en.tower.hurt(float(a.dmg), p + dir * tw, p); arrows.remove_at(i); continue   # (into your giant turret, 1.102.0)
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
