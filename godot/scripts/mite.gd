class_name Mite
extends RefCounted
## 응애, 4-3's boss (1.39.0, the owner's design and story): the mite that lives in bee larvae and worked the bees of the ship (4-2's
## queen and her drones) from behind them, the ship's last boss. Three forms, one health bar:
## - its giant robot (picture 3), down in the main hall's pit, going round the gravity device at its bottom on eight legs. It drops
##   its robot young out of its belly (they run up the steps at you and bite), fires the spikes off its back (they climb, then home
##   on you) and curls up into a spiked ball to roll at you like Rammus: a red path on the floor first, then it rolls along it up
##   out of the pit and on until something stops it, crushing whatever is on the path (you: the end). Where it hits, the wall
##   is dented for good, and dented deeper the next time; the crash leaves it dazed a moment (hits count half as much again), then it
##   uncurls and walks back down into its pit. At 30% of its health nothing more gets through: it curls up a last time and rams the
##   gravity device, and blows up against it;
## - the device wrecked, the hall has no gravity (Ship.break_gravity): the mite flies out of the wreck in its saucer (picture 2),
##   steering by bursts of its jets, its flames showing which way it pushes, and fires star bullets: stars of stars spreading at you
##   (a gap between their arms is the way out), a turning spiral of them, or it dashes into you;
## - its health gone, the saucer breaks, its glass dome flies off, and the mite itself (picture 1) floats up to you, its eyes wet,
##   its hands together, and begs: the question (Game.ask_mite). Let go, it thanks you and gets away through a hatch in the floor
##   (to come back in another stage: Store.save.mite); finished, it vanishes and leaves the boss's chest (the owner's reward is to
##   come). Either way the emergency gravity comes on and the stage is won.
## The robot's legs are placed each frame (each foot planted till its place has moved a stride on, then stepping there; a two-bone
## bend at the knee to reach it); the robot itself never collides with anything but what its ball runs into.

var R   # the Robots that owns this (its en, player, game, world, fx)
func _init(robots) -> void: R = robots

# ---- phase 1: the giant robot ----
const SPLIT := 0.3              # its robot down to this much of its health; the saucer has the rest
const TRACK := 10.5             # how far from the gravity device it keeps, going round it at the bottom of the pit
const WALK := [3.0, 5.0]        # its speed whole, and nearly down to the split
const STRIDE := 2.6             # a foot steps once its place has moved this far from it
const STEP_T := 0.34
const CD := [3.0, 4.6]          # between its attacks (x0.7 near the split)
const BABIES := {"n": [4, 6], "max": 12, "gap": 0.3, "bite": 18.0, "every": 0.9, "speed": 6.6, "reach": 1.35}
const SPIKE := {"n": [6, 9], "gap": 0.12, "windup": 0.9, "speed": 17.0, "turn": 1.6, "hold": 0.5, "dmg": 60.0, "blast": 2.6, "life": 7.0, "regrow": 5.5}
const ROLL := {"curl": 0.7, "warn": 1.3, "top": 24.0, "accel": 28.0, "daze": 2.4, "uncurl": 0.8, "climb": 1.1}
const DAZED := 1.5              # hits on it while it is dazed after a crash
# ---- phase 2: the saucer, without gravity ----
const FLY := {"thrust": 12.0, "top": 13.0, "drag": 0.35, "near": 11.0, "far": 22.0, "cd": [2.2, 3.4], "bump": 35.0, "rise": 2.4, "dash": 20.0}
const STAR := {"speed": 14.0, "dmg": 12.0, "r": 0.55, "life": 6.5, "spread": 0.3, "waves": 3, "gap": 0.6, "max": 420, "size": 0.9}
# ---- the end ----
const BEG_T := 2.2              # the bare mite comes up to you; then the question
const BREAK_SIZE := 0.7

var spikes: Array = []          # spikes in flight: {p, v, life, hold, sees, see_t}
var stars: Array = []           # star bullets: {p, v, life, c}
var floaters: Array = []        # pieces floating in the hall: {n, v, w, r}
var _spike_mm: MultiMeshInstance3D = null
var _star_mm: MultiMeshInstance3D = null
var path_mi: MeshInstance3D = null   # the red path laid before a roll
var _path_mat: StandardMaterial3D = null
var ending := ""                # after the question: "spared" / "killed", and how long since
var end_t := 0.0
var _hall_wreck: Array = []     # the hall's other robots, breaking one after another as the gravity goes: [foe, when]

func rnd(a: float, b: float) -> float: return randf_range(a, b)
func clear() -> void:
	spikes.clear(); stars.clear(); ending = ""; end_t = 0.0; _hall_wreck.clear(); shot_down = 0
	for f in floaters:
		if is_instance_valid(f.n): (f.n as Node3D).queue_free()
	floaters.clear()
	for n in [_spike_mm, _star_mm, path_mi]:
		if n != null and is_instance_valid(n): n.queue_free()
	_spike_mm = null; _star_mm = null; path_mi = null

# ================= building =================
func build(e: Enemies.Foe) -> void:
	e.k.art = MiteArt.robot(e.g); e.k.form = "robot"
	e.no_far = true; e.giant = true; e.boss_guard = true; e.fly = false
	e.eye_h = MiteArt.BODY_Y + 0.3; e.bar_y = MiteArt.BODY_Y + 4.2; e.parts = robot_parts()

## the look through the door (Cut): it turns to face you and rears up, its eyes flaring
func intro(e: Enemies.Foe, dt: float, t: float, from: Vector3) -> void:
	if not e.k.has("mode"): update(e, 0.0, 99.0, Vector2.ZERO, e.yaw)
	var want := atan2(from.x - e.pos.x, from.z - e.pos.z); R._turn(e, want, 1.2, dt)
	_stand(e, dt, 0.0); var body: Node3D = e.k.art.body
	var up := _ease(clampf((t - 0.6) / 0.9, 0.0, 1.0)); body.position.y = float(e.k.body_y) + up * 1.4; body.rotation.x = -up * 0.28
	_eyes(1.6 + 4.0 * up * (0.75 + 0.25 * sin(t * 20.0)))

## its legs stood on the floor where it was put (it is not updated till it wakes: the look through the door before)
func pose(e: Enemies.Foe) -> void:
	if not e.k.has("mode"): update(e, 0.0, 99.0, Vector2.ZERO, e.yaw)
	_eyes(1.6)
	for i in 3: _stand(e, 0.05, 0.0)

func build_baby(e: Enemies.Foe) -> void:
	e.k.art = MiteArt.baby(e.g); e.eye_h = 0.4; e.bar_y = 1.0
	e.parts = [{"o": Vector3(0, 0.45, 0.05), "r": 0.5, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, 0.45, 0.45), "r": 0.17, "mult": 1.0, "weak": true, "bomb": false}]

## what bullets strike, standing: the dome and belly in one, the face (its eyes: the weak spot)
static func robot_parts(by := MiteArt.BODY_Y) -> Array:
	return [{"o": Vector3(0, by + 0.9, -0.3), "r": 4.7, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, by - 0.55, 4.2), "r": 1.7, "mult": 1.0, "weak": true, "bomb": false}]
static func ball_parts() -> Array: return [{"o": Vector3(0, MiteArt.BALL_R, 0), "r": MiteArt.BALL_R, "mult": 1.0, "weak": false, "bomb": false}]
## the saucer: its disc as a middle and a ring of six, the dome (the mite at its wheel: the weak spot)
static func saucer_parts() -> Array:
	var p := [{"o": Vector3.ZERO, "r": 1.9, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, 1.1, 0), "r": 1.45, "mult": 1.0, "weak": true, "bomb": false}]
	for i in 6: var a := TAU * i / 6.0; p.push_back({"o": Vector3(sin(a) * 2.4, -0.1, cos(a) * 2.4), "r": 1.0, "mult": 1.0, "weak": false, "bomb": false})
	return p

func _set_form(e: Enemies.Foe, form: String) -> void:
	e.k.form = form
	match form:
		"ball": e.parts = ball_parts(); e.R = MiteArt.BALL_R; e.H = MiteArt.BALL_R * 2.0; e.bar_y = MiteArt.BALL_R * 2.0 + 0.9; e.eye_h = MiteArt.BALL_R; _foot(e, MiteArt.BALL_R)
		"robot": e.parts = robot_parts(); e.R = 5.0; e.H = 8.6; e.bar_y = MiteArt.BODY_Y + 4.2; e.eye_h = MiteArt.BODY_Y + 0.3; _foot(e, 5.2)
		"saucer": e.parts = saucer_parts(); e.R = 3.4; e.H = 2.0; e.bar_y = 2.7; e.eye_h = 0.8; e.fly = true; _foot(e, 3.4)
		"mite": e.parts = [{"o": Vector3(0, 0.55, 0), "r": 0.7, "mult": 1.0, "weak": false, "bomb": false}]; e.R = 0.7; e.H = 1.1; e.bar_y = 1.7; e.eye_h = 0.7; _foot(e, 0.7)
func _foot(e: Enemies.Foe, r: float) -> void: e.foot = {"x0": -r, "x1": r, "z0": -r, "z1": r}; e.foot_r = r * 1.42

# ================= what gets through =================
## the robot is held at 30% of its health (then it rams the gravity device); nothing gets through while it changes or rises in its
## saucer; the saucer is held above nothing (then the mite begs). Dazed, a hit counts half as much again
func guard(e: Enemies.Foe, dmg: float) -> float:
	var k := e.k
	if not k.has("form"): return dmg
	var mode: String = k.get("mode", "")
	if mode in ["blowup", "rise", "break", "beg", "ask", "thanks", "flee", "poof"] or k.get("p2_due", false) or k.form == "mite": return 0.0
	if mode == "daze": dmg *= DAZED
	if k.form != "saucer":
		var floor_hp := e.max_hp * SPLIT
		if e.hp - dmg <= floor_hp: e.hp = floor_hp; k.p2_due = true; return 0.0
		return dmg
	if e.hp - dmg <= 0.0: e.hp = 1.0; _start_break(e); return 0.0
	return dmg

# ================= each frame =================
func update(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k
	if not k.has("mode"): k.merge({"mode": "idle", "t": 0.0, "cd": 2.5, "last": "", "body_y": MiteArt.BODY_Y, "tilt": Vector2.ZERO, "gy": e.pos.y, "wander": 0.0, "wander_t": 0.0, "v": Vector3.ZERO, "spin": 0.0})
	k.t = float(k.t) + dt; k.spin = float(k.spin) + dt
	match str(k.form):
		"robot", "ball": _robot(e, dt, dist, face_yaw)
		"saucer": _saucer(e, dt, dist, face_yaw)
		"mite": _bare(e, dt)
	var P = R.player
	if P != null and str(k.form) in ["robot", "ball"]: _shove(e, P)

## the robot's own bulk: you are pushed out of its body (or its ball), never through it
func _shove(e: Enemies.Foe, P) -> void:
	var c: Vector3 = e.pos + Vector3(0, MiteArt.BALL_R if str(e.k.form) == "ball" else float(e.k.body_y) + 0.6, 0); var r: float = MiteArt.BALL_R if str(e.k.form) == "ball" else 4.9
	var you: Vector3 = P.pos + Vector3(0, 0.9, 0); var d := you - c
	if d.length() < r + Player.R and d.length() > 0.01:
		var out := d.normalized() * (r + Player.R - d.length())
		P.pos = Phys.move_xz(P.pos, out.x, out.z, Player.R, Player.HEIGHT, 0.0)[0]

# ---------------- phase 1 ----------------
func _robot(e: Enemies.Foe, dt: float, dist: float, face_yaw: float) -> void:
	var k := e.k; var A: Dictionary = k.art; var mode: String = k.mode
	_regrow(e, dt)
	if mode == "idle":
		_stand(e, dt, 0.0); _breathe(e, k.spin)
		if e.sealed: return
		k.mode = "walk"; k.cd = 2.2; Snd.play("mite_roar", 1.0, e.pos + Vector3(0, 5, 0)); return
	if k.get("p2_due", false) and mode in ["walk", "babies", "spikes"]:   # at 30%: a last roll, into the gravity device (from its pit)
		_eyes(1.6); _start_curl(e, "ram"); return
	match mode:
		"walk":
			var frac := clampf((e.hp / e.max_hp - SPLIT) / (1.0 - SPLIT), 0.0, 1.0); var sp := lerpf(WALK[1], WALK[0], frac)
			k.wander_t = float(k.wander_t) - dt
			if float(k.wander_t) <= 0.0: k.wander_t = rnd(2.0, 4.0); k.wander = rnd(-0.7, 0.7)
			var C := Vector3(Ship.REACTOR.x, e.pos.y, Ship.REACTOR.z); var P: Vector3 = R.player.pos
			var ta := atan2(P.z - C.z, P.x - C.x) + float(k.wander); var ra := atan2(e.pos.z - C.z, e.pos.x - C.x)
			var na := ra + clampf(angle_difference(ra, ta), -sp / TRACK * dt, sp / TRACK * dt)
			var goal := C + Vector3(cos(na), 0, sin(na)) * TRACK
			var step := sp * dt; var dv := Vector3(goal.x - e.pos.x, 0, goal.z - e.pos.z)
			if dv.length() > 0.05: dv = dv.limit_length(step); e.pos.x += dv.x; e.pos.z += dv.z
			R._turn(e, face_yaw, 1.3, dt); _stand(e, dt, 0.0); _breathe(e, k.spin)
			k.cd = float(k.cd) - dt * lerpf(1.4, 1.0, frac)
			if float(k.cd) <= 0.0: _choose(e)
		"babies":
			_stand(e, dt, 0.0); R._turn(e, face_yaw, 0.8, dt)
			while int(k.born) < int(k.n) and float(k.t) >= 0.5 + int(k.born) * float(BABIES.gap): _baby_out(e); k.born = int(k.born) + 1
			if float(k.t) >= 0.9 + int(k.n) * float(BABIES.gap): k.mode = "walk"; k.cd = rnd(CD[0], CD[1])
		"spikes":
			_stand(e, dt, 0.0); R._turn(e, face_yaw, 1.0, dt); var wu: float = SPIKE.windup
			_eyes(1.6 + 4.0 * minf(1.0, float(k.t) / wu)); (A.body as Node3D).position.y = float(k.body_y) - 0.35 * minf(1.0, float(k.t) / wu)
			if float(k.t) >= wu:
				while int(k.fired) < int(k.n) and float(k.t) >= wu + int(k.fired) * float(SPIKE.gap):
					if not _fire_spike(e): k.fired = int(k.n); break
					k.fired = int(k.fired) + 1
				if int(k.fired) >= int(k.n) and float(k.t) >= wu + int(k.n) * float(SPIKE.gap) + 0.3: _eyes(1.6); k.mode = "walk"; k.cd = rnd(CD[0], CD[1])
		"curl":
			var f := minf(1.0, float(k.t) / float(ROLL.curl))
			_stand(e, dt, f); (A.body as Node3D).position.y = lerpf(float(k.body_y), MiteArt.BALL_R, f)
			if f >= 0.6 and not (A.ball as Node3D).visible: _show_ball(e, true)
			if f >= 1.0: _aim(e)
		"aim":   # the ball revving on the spot while the red path glows on the floor
			(A.ball as Node3D).rotation.x += dt * 4.0; _pulse_path(k.t)
			if float(k.t) >= float(ROLL.warn): k.mode = "roll"; k.t = 0.0; k.speed = 0.0; k.went = 0.0; Snd.play("mite_roll", 1.0, e.pos + Vector3(0, 4, 0))
		"roll": _roll(e, dt)
		"daze":
			_eyes(0.6 + 2.0 * absf(sin(float(k.t) * 9.0)))
			if R.fx and randf() < dt * 8.0: R.fx.sparks(e.pos + Vector3(rnd(-3, 3), MiteArt.BALL_R + rnd(-2, 3), rnd(-3, 3)), 5, [1.0, 0.7, 0.3], 4.0)
			if float(k.t) >= float(ROLL.daze): _eyes(1.6); k.mode = "uncurl"; k.t = 0.0; _show_ball(e, false)
		"uncurl":
			var f2 := 1.0 - minf(1.0, float(k.t) / float(ROLL.uncurl))
			_stand(e, dt, f2); (A.body as Node3D).position.y = lerpf(float(k.body_y), MiteArt.BALL_R, f2)
			if f2 <= 0.0: k.mode = "return"; k.t = 0.0
		"return":   # back down into its pit, to its track round the device
			var C2 := Vector3(Ship.REACTOR.x, e.pos.y, Ship.REACTOR.z); var off := Vector3(e.pos.x - C2.x, 0, e.pos.z - C2.z)
			var goal2 := C2 + (off.normalized() if off.length() > 0.1 else Vector3(0, 0, 1)) * TRACK; var dv2 := Vector3(goal2.x - e.pos.x, 0, goal2.z - e.pos.z)
			var dl := dv2.length()
			if dl > 0.05: dv2 = dv2.limit_length(4.6 * dt); e.pos.x += dv2.x; e.pos.z += dv2.z
			R._turn(e, atan2(dv2.x, dv2.z) if dl > 2.0 else face_yaw, 1.6, dt); _stand(e, dt, 0.0); _breathe(e, k.spin)
			if dl < 0.6: k.mode = "walk"; k.cd = rnd(1.0, 2.0)
		"ram":   # (curled and aimed at the device: the roll does the rest)
			pass
		"blowup": _blowup(e, dt)

func _choose(e: Enemies.Foe) -> void:
	var k := e.k
	var opts: Array = ["babies", "spikes", "roll"].filter(func(s): return s != k.last)
	if _babies() >= int(BABIES.max): opts.erase("babies")
	if not e.los or _core_between(e.pos, R.player.pos): opts.erase("roll")
	if not _spikes_ready(e): opts.erase("spikes")
	var s: String = opts[randi() % opts.size()] if not opts.is_empty() else "babies"
	k.last = s; k.t = 0.0
	match s:
		"babies": k.mode = "babies"; k.n = mini(randi_range(BABIES.n[0], BABIES.n[1]), int(BABIES.max) - _babies()); k.born = 0; Snd.play("mite_roar", 0.8, e.pos + Vector3(0, 5, 0))
		"spikes": k.mode = "spikes"; k.n = randi_range(SPIKE.n[0], SPIKE.n[1]); k.fired = 0; Snd.play("mite_charge", 1.0, e.pos + Vector3(0, 6, 0))
		_: _start_curl(e, "player")

## the gravity device's column in the way to you (no roll then: it would only run into the column)
static func _core_between(a: Vector3, b: Vector3) -> bool:
	var c := Vector2(Ship.REACTOR.x, Ship.REACTOR.z); var p := Vector2(a.x, a.z); var d := Vector2(b.x, b.z) - p
	var t := clampf((c - p).dot(d) / maxf(d.length_squared(), 1e-6), 0.0, 1.0)
	return (p + d * t).distance_to(c) < float(Ship.REACTOR.r) + MiteArt.BALL_R + 0.3

## the robot standing (or folding its legs up to curl: fold 0..1): its body's height and lean from where its feet stand, its legs
func _stand(e: Enemies.Foe, dt: float, fold: float) -> void:
	var k := e.k; var A: Dictionary = k.art; var legs: Array = A.legs
	var bas := Basis(Vector3.UP, e.yaw); var gt := Transform3D(bas, e.pos)
	# the ground under its middle and under each foot's place: its feet's average height is its own
	var ys := 0.0; var front := 0.0; var back := 0.0; var left := 0.0; var right := 0.0
	var stepping := 0; var grp_busy := [false, false]
	for L: Dictionary in legs:
		if float(L.t) >= 0.0: stepping += 1; grp_busy[_grp(legs.find(L))] = true
	for i in legs.size():
		var L: Dictionary = legs[i]; var a: float = L.a
		var rest: Vector3 = gt * Vector3(sin(a) * float(L.reach), 0.0, cos(a) * float(L.reach) * 0.92)
		rest.y = Phys.ground_at(rest.x, e.pos.y + 7.0, rest.z, 0.3)
		if not L.set: L.foot = rest; L.set = true
		if float(L.t) >= 0.0:
			L.t = float(L.t) + dt / STEP_T; var s := minf(1.0, float(L.t))
			L.foot = (L.from as Vector3).lerp(L.to, s) + Vector3(0, sin(PI * s) * 1.3, 0)
			if s >= 1.0:
				L.t = -1.0; L.foot = L.to; stepping -= 1
				if randf() < 0.35: Snd.play("mite_step", 0.6, L.foot)
		elif (L.foot as Vector3).distance_to(rest) > STRIDE and stepping < 4 and not grp_busy[1 - _grp(i)] and fold <= 0.0:
			var ahead := Vector3(rest.x - (L.foot as Vector3).x, 0, rest.z - (L.foot as Vector3).z).normalized() * 0.7
			var to: Vector3 = rest + ahead; to.y = Phys.ground_at(to.x, e.pos.y + 7.0, to.z, 0.3)
			L.from = L.foot; L.to = to; L.t = 0.0; stepping += 1; grp_busy[_grp(i)] = true
		var fy: float = rest.y; ys += fy
		if cos(a) > 0.2: front += fy
		elif cos(a) < -0.2: back += fy
		if sin(a) > 0.0: right += fy
		else: left += fy
	var gy := ys / legs.size()
	k.gy = lerpf(float(k.gy), gy, 1.0 - exp(-dt * 6.0)); e.pos.y = float(k.gy)
	var tilt := Vector2(clampf(atan2(back - front, 4.0 * MiteArt.REACH * 0.9), -0.22, 0.22), clampf(atan2(left - right, 4.0 * MiteArt.REACH), -0.18, 0.18))
	k.tilt = (k.tilt as Vector2).lerp(tilt, 1.0 - exp(-dt * 4.0))
	var body: Node3D = A.body; body.rotation = Vector3((k.tilt as Vector2).x * 0.5, 0, (k.tilt as Vector2).y * 0.5)
	if k.mode != "spikes" and k.mode != "curl" and k.mode != "uncurl": body.position.y = float(k.body_y)
	# the legs: each from its hip to its foot, bent at the knee
	var inv := gt.affine_inverse(); var bt := gt * body.transform
	for i in legs.size():
		var L: Dictionary = legs[i]; var h: Vector3 = bt * MiteArt.hip(float(L.a)); var f: Vector3 = L.foot
		if fold > 0.0: f = f.lerp(h + (h - bt.origin).normalized() * 1.8 + Vector3(0, 1.6, 0), fold)
		_ik(L, inv, h, f, (h - bt.origin).normalized())

## the two groups of legs that step in turn (as an insect's: front and back on one side with the middle on the other)
static func _grp(i: int) -> int: return (i % 2) ^ (1 if i >= 4 else 0)

## a leg from hip h to foot f: the knee up and out, where both parts reach
func _ik(L: Dictionary, inv: Transform3D, h: Vector3, f: Vector3, out: Vector3) -> void:
	var d := f - h; var dl := maxf(d.length(), 0.001); var u := d / dl
	dl = clampf(dl, absf(MiteArt.L1 - MiteArt.L2) + 0.3, MiteArt.L1 + MiteArt.L2 - 0.05)
	var b := Vector3.UP + Vector3(out.x, 0, out.z) * 0.45; b = (b - u * b.dot(u))
	b = b.normalized() if b.length() > 0.01 else Vector3.UP
	var a := (MiteArt.L1 * MiteArt.L1 - MiteArt.L2 * MiteArt.L2 + dl * dl) / (2.0 * dl); var hh := sqrt(maxf(MiteArt.L1 * MiteArt.L1 - a * a, 0.0))
	var kn := h + u * a + b * hh; var ft := h + u * dl
	var side := u.cross(b).normalized()   # (across the leg's plane: square to both its parts)
	(L.up as Node3D).transform = inv * Transform3D(_along(kn - h, side), h)
	(L.low as Node3D).transform = inv * Transform3D(_along(ft - kn, side), kn)
	(L.knee as Node3D).transform = inv * Transform3D(Basis.IDENTITY, kn)

## a frame whose -z runs along d, its x along `side` (square to d)
static func _along(d: Vector3, side: Vector3) -> Basis:
	var z := -d.normalized(); var y := z.cross(side); return Basis(side, y, z)

func _breathe(e: Enemies.Foe, t: float) -> void:
	var body: Node3D = e.k.art.body; body.position.y = float(e.k.body_y) + sin(t * 1.6) * 0.12

## its eyes' (and the spikes' points') glow
func _eyes(k: float) -> void: RaceArt.set_glow(MiteArt.robot_mat(), 1, MiteArt.EYE, k)

func _babies() -> int:
	var n := 0
	for o in R.en.list:
		if o.alive and o.type == "babymite": n += 1
	return n

## one of its young out of the hatch in its belly, dropping to the floor
func _baby_out(e: Enemies.Foe) -> void:
	var A: Dictionary = e.k.art; var at: Vector3 = Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (A.body as Node3D).transform * Vector3(0, -1.45, -0.6)
	var b = R.en.spawn("babymite", at.x, at.z, {"y": at.y, "yaw": e.yaw + rnd(-1.0, 1.0)})
	b.extra = true; b.alert = true; b.awake = true; b.lod = 0.0; b.bs = "drop"; b.vy = 0.0; b.k.bite = 0.4
	Snd.play("mite_chitter", 0.8, at); Snd.play("clank", 0.5, at)
	if R.fx: R.fx.puff(at, 2, 0.35, 0.5)

func _spikes_ready(e: Enemies.Foe) -> bool:
	for s in e.k.art.spikes:
		if s.out: return true
	return false

## a spike off its back: it leaves along its own line, climbs a moment, then turns after you
func _fire_spike(e: Enemies.Foe) -> bool:
	var A: Dictionary = e.k.art; var ready: Array = (A.spikes as Array).filter(func(s): return s.out)
	if ready.is_empty(): return false
	var s: Dictionary = ready[randi() % ready.size()]; s.out = false; s.grow = 0.0; (s.n as Node3D).visible = false
	var bt := Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (A.body as Node3D).transform
	var p: Vector3 = bt * ((s.at as Vector3) + (s.dir as Vector3) * 1.6); var d: Vector3 = (bt.basis * (s.dir as Vector3)).normalized()
	spikes.push_back({"p": p, "v": d * 9.0 + Vector3(0, 4.0, 0), "life": float(SPIKE.life), "hold": float(SPIKE.hold), "sees": true, "see_t": randf() * 0.15})
	Snd.play("mite_spike", 1.0, p)
	if R.fx: R.fx.puff(p, 2, 0.3, 0.6); R.fx.sparks(p, 6, [1.0, 0.5, 0.2], 4.0)
	return true

## spikes grow back where they were shot off
func _regrow(e: Enemies.Foe, dt: float) -> void:
	if not e.k.has("art") or not e.k.art.has("spikes"): return
	for s in e.k.art.spikes:
		if s.out: continue
		s.grow = float(s.grow) + dt / float(SPIKE.regrow); var n: Node3D = s.n
		if float(s.grow) >= 1.0: s.out = true; n.visible = true; n.scale = Vector3.ONE
		elif float(s.grow) > 0.15: n.visible = true; n.scale = Vector3.ONE * float(s.grow)

# ---- the roll ----
func _start_curl(e: Enemies.Foe, why: String, curled := false) -> void:
	var k := e.k; k.why = why; k.t = 0.0
	if curled: _aim(e); return
	k.mode = "curl"; Snd.play("mite_curl", 1.0, e.pos + Vector3(0, 4, 0))

func _show_ball(e: Enemies.Foe, on: bool) -> void:
	var A: Dictionary = e.k.art
	(A.ball as Node3D).visible = on; (A.body as Node3D).visible = not on
	for L in A.legs: (L.up as Node3D).visible = not on; (L.low as Node3D).visible = not on; (L.knee as Node3D).visible = not on
	_set_form(e, "ball" if on else "robot")
	if on: (A.ball as Node3D).scale = Vector3.ONE
	else:
		for L in A.legs: L.set = false; L.t = -1.0   # (its feet find their places afresh where it stands now)

## the way it will roll: at you (or, the last time, at the gravity device), on until something stops it; laid on the floor in red
func _aim(e: Enemies.Foe) -> void:
	var k := e.k; k.mode = "aim"; k.t = 0.0
	var tgt: Vector3 = R.player.pos if k.why != "ram" else Vector3(Ship.REACTOR.x, e.pos.y, Ship.REACTOR.z)
	var d := Vector3(tgt.x - e.pos.x, 0, tgt.z - e.pos.z); d = d.normalized() if d.length() > 0.5 else Vector3(sin(e.yaw), 0, cos(e.yaw))
	k.dir = d; e.yaw = atan2(d.x, d.z)
	# where it will stop: walked along the way it will roll
	var pts := PackedVector3Array(); var c := e.pos; var y := e.pos.y; var stop := c
	for i in 160:
		var nx := c + d * 0.75; var ny := Phys.ground_at(nx.x, y + float(ROLL.climb), nx.z, MiteArt.BALL_R * 0.55)
		if _blocked(Vector3(nx.x, ny + MiteArt.BALL_R, nx.z)) != null: break
		c = Vector3(nx.x, ny, nx.z); y = ny
		pts.push_back(c); stop = c
	pts.push_back(stop); k.path_end = stop
	_lay_path(e.pos, pts, d)
	Snd.play("mite_warn", 1.0, e.pos + Vector3(0, 4, 0))

## a box the ball would run into, its middle at c (null: none). It rolls up onto the pit's steps and anything else under ROLL.climb,
## and through crates (they break)
func _blocked(c: Vector3):
	var r := MiteArt.BALL_R
	for b: Phys.Box in Phys.query_near(c.x - r, c.z - r, c.x + r, c.z + r):
		if b.step or b.maxy <= c.y - r + float(ROLL.climb) or b.miny >= c.y + r: continue
		var qx := clampf(c.x, b.minx, b.maxx); var qz := clampf(c.z, b.minz, b.maxz)
		if Vector2(c.x - qx, c.z - qz).length() >= r * 0.92: continue
		if b.kind == "wood" and b.ref is Dictionary: continue   # (a crate: it breaks as it is rolled over)
		return b
	return null

func _roll(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var A: Dictionary = k.art; var d: Vector3 = k.dir
	k.speed = minf(float(ROLL.top), float(k.speed) + float(ROLL.accel) * dt)
	var c0 := e.pos + Vector3(0, MiteArt.BALL_R, 0); var steps := maxi(1, ceili(float(k.speed) * dt / 0.5)); var hit = null
	for s in steps:
		var nx: Vector3 = e.pos + d * (float(k.speed) * dt / steps); var ny := Phys.ground_at(nx.x, e.pos.y + float(ROLL.climb), nx.z, MiteArt.BALL_R * 0.55)
		var c := Vector3(nx.x, ny + MiteArt.BALL_R, nx.z)
		hit = _blocked(c)
		if hit != null: break
		e.pos = Vector3(nx.x, lerpf(e.pos.y, ny, 0.6), nx.z); k.went = float(k.went) + float(k.speed) * dt / steps
		_crush(e, c)
	(A.ball as Node3D).rotate(Vector3.UP.cross(d).normalized().rotated(Vector3.UP, -e.yaw), float(k.speed) * dt / MiteArt.BALL_R)
	var c1 := e.pos + Vector3(0, MiteArt.BALL_R, 0)
	var P = R.player; var pa: Vector3 = P.pos + Vector3(0, 0.25, 0); var pb: Vector3 = P.pos + Vector3(0, Player.HEIGHT, 0)
	if Robots.seg_dist(c0, c1, pa, pb) < MiteArt.BALL_R + Player.R - 0.15: R.game.crush(e)
	if R.fx and randf() < dt * 14.0: R.fx.puff(Vector3(e.pos.x, e.pos.y + 0.3, e.pos.z) - d * 3.0, 1, 0.45, 0.9)
	P.shake = maxf(P.shake, clampf(0.25 - c1.distance_to(P.pos) * 0.006, 0.0, 0.25))
	if hit != null or float(k.went) > 160.0: _crash(e, hit)

## what is on the ball's path when it comes: the hall's other robots and its own young are crushed too (nobody is paid for them)
func _crush(e: Enemies.Foe, c: Vector3) -> void:
	for o in R.en.list.duplicate():
		if o == e or not o.alive: continue
		if Vector3(o.pos.x - c.x, (o.pos.y + o.H * 0.5) - c.y, o.pos.z - c.z).length() < MiteArt.BALL_R + o.R:
			o.no_pay = true; R.en.damage(o, 1e6, o.pos, e.k.dir, false, true)
	for cr in R.world.crates.duplicate():
		if not cr.dead and Vector3(cr.x - c.x, cr.y + 0.6 - c.y, cr.z - c.z).length() < MiteArt.BALL_R + 0.8: R.world.damage_crate(cr, 999.0, Vector3(cr.x, cr.y + 0.6, cr.z))

## it runs into something: a crash that shakes the hall, a dent in the wall it hit (for good), and it lies dazed a moment. The last
## roll's crash is into the gravity device: it blows up
func _crash(e: Enemies.Foe, b) -> void:
	var k := e.k; var d: Vector3 = k.dir; var c := e.pos + Vector3(0, MiteArt.BALL_R, 0); var at := c + d * MiteArt.BALL_R; var n := -d
	if b != null:
		if c.x < b.minx: n = Vector3(-1, 0, 0); at.x = b.minx
		elif c.x > b.maxx: n = Vector3(1, 0, 0); at.x = b.maxx
		elif c.z < b.minz: n = Vector3(0, 0, -1); at.z = b.minz
		elif c.z > b.maxz: n = Vector3(0, 0, 1); at.z = b.maxz
		at.y = clampf(c.y, b.miny + 0.5, b.maxy - 0.5)
	_hide_path(); Snd.play("mite_crash", 1.0, at)
	var P = R.player; P.shake = maxf(P.shake, clampf(1.1 - at.distance_to(P.pos) * 0.015, 0.25, 1.1))
	if R.fx: R.fx.explode(at, false, [0.9, 0.75, 0.55]); R.fx.chunks(at, 22, 0.32, "metal"); R.fx.sparks(at, 30, [1.0, 0.7, 0.35], 8.0); R.fx.puff(at, 6, 0.4, 1.4)
	e.pos -= d * 1.2
	if k.why == "ram": k.mode = "blowup"; k.t = 0.0; k.boom_n = 0; Snd.play("mite_overload", 1.0, c); return
	if R.world.ship != null and b != null and not b.door and b != R.world.ship.core_col: R.world.ship.dent(at, n, 2.3)   # (a door slides away and the device's column is light: neither keeps a dent)
	k.mode = "daze"; k.t = 0.0; Snd.play("mite_daze", 1.0, c)

# ---- the red path on the floor ----
func _lay_path(from: Vector3, pts: PackedVector3Array, d: Vector3) -> void:
	if path_mi == null or not is_instance_valid(path_mi):
		path_mi = MeshInstance3D.new(); path_mi.name = "MitePath"; path_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; R.en.add_child(path_mi)
		_path_mat = StandardMaterial3D.new(); _path_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _path_mat.albedo_texture = path_tex(); _path_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_path_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; _path_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; _path_mat.disable_fog = true; _path_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		path_mi.material_override = Gfx.see_through(_path_mat)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var side := Vector3(-d.z, 0, d.x) * MiteArt.BALL_R * 0.95; var v := 0.0; var prev := from
	var all := PackedVector3Array([from]); all.append_array(pts)
	for i in all.size() - 1:
		var a := all[i]; var b2 := all[i + 1]; var va := v; v += a.distance_to(b2) / 3.0
		var ya := maxf(Phys.ground_at(a.x, a.y + 0.5, a.z, 0.3), Phys.ground_at(b2.x, b2.y + 0.5, b2.z, 0.3)) + 0.05; var yb := ya   # (level, over the higher of its two ends: a step's riser never hides it)
		var q := [Vector3(a.x, ya, a.z) - side, Vector3(a.x, ya, a.z) + side, Vector3(b2.x, yb, b2.z) + side, Vector3(b2.x, yb, b2.z) - side]; var uv := [Vector2(0, va), Vector2(1, va), Vector2(1, v), Vector2(0, v)]
		for t in [[0, 1, 2], [0, 2, 3]]:
			for j: int in t: st.set_uv(uv[j]); st.add_vertex(q[j])
		prev = b2
	path_mi.mesh = st.commit(); path_mi.visible = true; _pulse_path(0.0)
func _pulse_path(t: float) -> void:
	if _path_mat != null: Gfx.set_alpha(path_mi.material_override, 0.55 + 0.4 * absf(sin(t * 9.0)))
func _hide_path() -> void:
	if path_mi != null and is_instance_valid(path_mi): path_mi.visible = false
## the path's picture: red, brighter at its edges, chevrons pointing along it
static var _path_tex: ImageTexture = null
static func path_tex() -> ImageTexture:
	if _path_tex == null:
		var w := 64; var h := 64; var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var u := (x + 0.5) / w; var v := (y + 0.5) / h; var edge := maxf(0.0, 1.0 - minf(u, 1.0 - u) / 0.08)
				var chev := absf(fposmod(v * 2.0 + absf(u - 0.5) * 1.4, 1.0) - 0.5) < 0.12
				var a := 0.28 + 0.6 * edge + (0.45 if chev else 0.0)
				img.set_pixel(x, y, Color(1.0, 0.16, 0.08, clampf(a, 0.0, 1.0)))
		img.generate_mipmaps(); _path_tex = ImageTexture.create_from_image(img)
	return _path_tex

# ---- 30%: it blows up against the gravity device ----
func _blowup(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var A: Dictionary = k.art; var t: float = k.t; var c := e.pos + Vector3(0, MiteArt.BALL_R, 0)
	if str(k.form) == "ball":
		(A.ball as Node3D).position = Vector3(rnd(-0.15, 0.15), MiteArt.BALL_R + rnd(-0.1, 0.1), rnd(-0.15, 0.15))
		while int(k.boom_n) < 10 and t >= int(k.boom_n) * 0.12:
			k.boom_n = int(k.boom_n) + 1; var p := c + Vector3(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)).normalized() * MiteArt.BALL_R
			if R.fx: R.fx.explode(p, false); R.fx.sparks(p, 8, [1.0, 0.6, 0.3], 6.0)
			Snd.play("boom_small", 0.8, p)
		if t >= 0.5 and R.world.ship != null and not R.world.ship.gravity_broken: R.world.ship.break_gravity(); R.player.vel.y = maxf(R.player.vel.y, 1.1)
		if t >= 1.25:   # the robot bursts: its pieces float off; its young and the hall's robots break down as the gravity goes
			if R.fx: R.fx.explode(c, true); R.fx.explode(c + Vector3(2, 1, 0), true); R.fx.explode(c + Vector3(-2, -1, 1), true); R.fx.chunks(c, 30, 0.45, "metal")
			Snd.play("boom", 1.0, c); R.player.shake = maxf(R.player.shake, 0.9)
			_wreck_robot(e, c); _wreck_hall(e)
			var S := MiteArt.saucer(e.g); k.art2 = S; MiteArt.face(S.mite, "angry")
			(A.ball as Node3D).visible = false; _set_form(e, "saucer"); e.pos = c + Vector3(0, 1.0, 0); k.v = Vector3(0, 2.5, 0); k.mode = "rise"; k.t = 0.0; k.p2_due = false
			R.game.say_banner("응애 · 2페이즈", "비행접시를 탄 응애가 날아오릅니다 · 무중력에서 싸웁니다 · " + Player.zg_hint(), 3.4)
			Snd.play("mite_saucer", 1.0, e.pos)

## the robot in pieces, floating out from where it burst: its shell's plates, its legs, its spikes
func _wreck_robot(e: Enemies.Foe, c: Vector3) -> void:
	var A: Dictionary = e.k.art; var m := MiteArt.robot_mat(); var G: Node = R.world.group if R.world.group != null else R.en
	var add := func(mesh: Mesh, at: Vector3, sc := 1.0) -> void:
		var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; G.add_child(mi); mi.global_position = at; mi.scale = Vector3.ONE * sc; mi.rotation = Vector3(rnd(0, TAU), rnd(0, TAU), rnd(0, TAU))
		var away := (at - c).normalized() if at.distance_to(c) > 0.2 else Vector3(rnd(-1, 1), rnd(0, 1), rnd(-1, 1)).normalized()
		float_off(mi, away * rnd(2.5, 6.0) + Vector3(0, rnd(0.5, 2.0), 0), 1.2 * sc)
	for L in A.legs:
		add.call((L.up as MeshInstance3D).mesh, c + Vector3(rnd(-3, 3), rnd(-2, 2), rnd(-3, 3)))
		add.call((L.low as MeshInstance3D).mesh, c + Vector3(rnd(-3, 3), rnd(-2, 2), rnd(-3, 3)))
	for s in A.spikes: add.call((s.n as MeshInstance3D).mesh, c + Vector3(rnd(-4, 4), rnd(-3, 3), rnd(-4, 4)))
	for i in 6: add.call(_plate_mesh(), c + Vector3(rnd(-3, 3), rnd(-2, 3), rnd(-3, 3)))
	for n in [A.body, A.ball]: (n as Node3D).visible = false
	for L in A.legs: (L.up as Node3D).visible = false; (L.low as Node3D).visible = false; (L.knee as Node3D).visible = false

static var _plate: ArrayMesh = null
static func _plate_mesh() -> ArrayMesh:   # a piece of its shell: a curved bronze plate
	if _plate == null:
		var k := ArtKit.new(); k.paint(MiteArt.BRONZE, 0.7, 0.52, ArtKit.WORN)
		k.lathe(PackedVector2Array([Vector2(2.6, 0.0), Vector2(2.3, 0.7), Vector2(1.6, 1.3)]), 8, 0.0, 1.1, true, false)
		k.paint(MiteArt.IRON, 0.7, 0.5, ArtKit.IRON); k.lathe(PackedVector2Array([Vector2(1.55, 1.25), Vector2(2.25, 0.65), Vector2(2.55, -0.05)]), 8, 0.0, 1.1, true, false)
		_plate = k.mesh()
	return _plate

## the hall's other robots (its patrols and buried mines) and the robot's young: thrown about as the gravity goes, they break
## down one after another (nobody is paid for them)
func _wreck_hall(e: Enemies.Foe) -> void:
	for o in R.en.list:
		if o == e or not o.alive: continue
		if o.type == "babymite":
			R.en.vanish(o)
			if R.fx: R.fx.sparks(o.pos + Vector3(0, 0.4, 0), 8, [1.0, 0.6, 0.3], 4.0)
		else: _hall_wreck.push_back([o, rnd(0.3, 2.6)])

func float_off(n: Node3D, v: Vector3, r: float) -> void:
	floaters.push_back({"n": n, "v": v, "w": Vector3(rnd(-1.5, 1.5), rnd(-1.5, 1.5), rnd(-1.5, 1.5)), "r": r})
	while floaters.size() > 60:
		var f: Dictionary = floaters.pop_front()
		if is_instance_valid(f.n): (f.n as Node3D).queue_free()

# ---------------- phase 2: the saucer ----------------
func _saucer(e: Enemies.Foe, dt: float, dist: float, face_yaw: float) -> void:
	var k := e.k; var S: Dictionary = k.art2; var g: Node3D = S.g; var M: Dictionary = S.mite
	MiteArt.move(M, float(k.spin), "")
	var acc := Vector3.ZERO
	if k.mode == "rise":   # up out of the wreck, nothing getting through yet
		acc = Vector3(0, 3.0, 0) if e.pos.y < maxf(Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, 2.0) + 9.0, 7.0) else Vector3.ZERO
		if float(k.t) >= float(FLY.rise): k.mode = "fly"; k.cd = 1.2; k.burst = 0.0; k.coast = 0.0; k.last = ""
	elif k.mode == "break": _break(e, dt); return
	else:
		k.burst = float(k.get("burst", 0.0)) - dt
		if float(k.burst) <= 0.0:
			k.coast = float(k.get("coast", 0.0)) - dt
			if float(k.coast) <= 0.0: k.goal = _fly_goal(e); k.burst = rnd(0.5, 1.0); k.coast = rnd(0.6, 1.4); Snd.play("mite_jet", 0.7, e.pos)
		if float(k.burst) > 0.0 and k.has("goal"): acc = ((k.goal as Vector3) - e.pos).normalized() * float(FLY.thrust)
		if k.mode == "dash": acc = Vector3.ZERO
		_attack(e, dt, dist)
	var v: Vector3 = k.v; v += acc * dt
	if k.mode != "dash": v *= exp(-dt * float(FLY.drag)); v = v.limit_length(float(FLY.top))
	e.pos += v * dt; k.v = v; _keep_in(e)
	# its jets: the flames behind when it pushes forward, a puff from the side it pushes away from otherwise
	var fwd := Vector3(sin(e.yaw), 0, cos(e.yaw)); var push := acc.dot(fwd) / float(FLY.thrust) if acc.length() > 0.1 else 0.0
	if k.mode == "dash" or k.mode == "windup": push = 1.4 if k.mode == "dash" else 0.5 + 0.5 * sin(float(k.t) * 30.0)
	for f: MeshInstance3D in S.jets: f.visible = push > 0.05; f.scale = Vector3(1.0, maxf(0.01, push) * (0.9 + 0.2 * randf()), 1.0)
	if acc.length() > 0.1 and push < 0.5 and R.fx and randf() < dt * 20.0:
		var side := e.pos - acc.normalized() * 3.4; R.fx.glow(side, -acc.normalized() * 6.0, 0.25, 0.5, 0.15, Color(0.6, 0.95, 1.0, 0.8), 0.0, 2.0)
	# it leans into its push and turns to face you
	var la := Basis(Vector3.UP, -e.yaw) * acc / float(FLY.thrust)
	g.rotation.x = lerpf(g.rotation.x, clampf(la.z * 0.35, -0.4, 0.4), 1.0 - exp(-dt * 4.0)); g.rotation.z = lerpf(g.rotation.z, clampf(-la.x * 0.35, -0.4, 0.4), 1.0 - exp(-dt * 4.0))
	g.position.y = sin(float(k.spin) * 2.2) * 0.12
	if k.mode != "dash": R._turn(e, face_yaw, 2.6, dt)
	var y_to := atan2(R.player.pos.y + 1.4 - e.pos.y, dist); (M.g as Node3D).rotation.x = clampf(-y_to * 0.4, -0.4, 0.4)

## where the saucer heads next: round you at its own distance, inside the hall, under the roof, clear of the device's column
func _fly_goal(e: Enemies.Foe) -> Vector3:
	var P: Vector3 = R.player.pos; var best := e.pos
	for i in 12:
		var a := rnd(0, TAU); var r := rnd(float(FLY.near), float(FLY.far)); var q := Vector3(P.x + cos(a) * r, P.y + rnd(-4.0, 9.0), P.z + sin(a) * r)
		if _inside(q, 5.0): best = q; break
	return best
func _inside(q: Vector3, m: float) -> bool:
	var H: Array = Ship.ROOMS[2]
	if q.x < H[0] + m or q.x > H[2] - m or q.z < H[1] + m or q.z > H[3] - m: return false
	if q.y < Phys.ground_at(q.x, q.y, q.z, 3.0) + 3.0 or q.y > Ship.hall_roof(q.x, q.z) - 4.0: return false
	return Vector2(q.x - Ship.REACTOR.x, q.z - Ship.REACTOR.z).length() > Ship.REACTOR.r + m
## kept inside the hall: off its walls, its floor and roof, the device's column and the pillars, bouncing softly
func _keep_in(e: Enemies.Foe) -> void:
	var H: Array = Ship.ROOMS[2]; var v: Vector3 = e.k.v; var m := 3.6
	if e.pos.x < H[0] + m: e.pos.x = H[0] + m; v.x = absf(v.x) * 0.5
	if e.pos.x > H[2] - m: e.pos.x = H[2] - m; v.x = -absf(v.x) * 0.5
	if e.pos.z < H[1] + m: e.pos.z = H[1] + m; v.z = absf(v.z) * 0.5
	if e.pos.z > H[3] - m: e.pos.z = H[3] - m; v.z = -absf(v.z) * 0.5
	var lo := Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, 3.0) + 2.2; var hi := Ship.hall_roof(e.pos.x, e.pos.z) - 3.0
	if e.pos.y < lo: e.pos.y = lo; v.y = absf(v.y) * 0.5
	if e.pos.y > hi: e.pos.y = hi; v.y = -absf(v.y) * 0.5
	var rv := Vector2(e.pos.x - Ship.REACTOR.x, e.pos.z - Ship.REACTOR.z); var need: float = Ship.REACTOR.r + 3.6
	if rv.length() < need: var rn := rv.normalized() if rv.length() > 0.01 else Vector2(1, 0); e.pos.x = Ship.REACTOR.x + rn.x * need; e.pos.z = Ship.REACTOR.z + rn.y * need; v = Vector3(rn.x, 0, rn.y) * v.length() * 0.5
	for q in Ship.pillars():
		if e.pos.y - 1.0 > float(q[4]): continue
		var qv := Vector2(e.pos.x - q[0], e.pos.z - q[1]); var nd := float(q[2]) * 1.42 + 3.4
		if qv.length() < nd: var qn := qv.normalized() if qv.length() > 0.01 else Vector2(1, 0); e.pos.x = q[0] + qn.x * nd; e.pos.z = q[1] + qn.y * nd
	e.k.v = v

## its attacks: stars of stars, a turning spiral of them, or a dash into you
func _attack(e: Enemies.Foe, dt: float, dist: float) -> void:
	var k := e.k; var M: Dictionary = k.art2.mite
	match str(k.mode):
		"stars":
			while int(k.waves) < int(STAR.waves) and float(k.t) >= int(k.waves) * float(STAR.gap): _star_wave(e, int(k.waves)); k.waves = int(k.waves) + 1
			if float(k.t) >= int(STAR.waves) * float(STAR.gap) + 0.5: k.mode = "fly"; k.cd = rnd(FLY.cd[0], FLY.cd[1])
		"spiral":
			k.emit = float(k.emit) - dt
			while float(k.emit) <= 0.0 and float(k.t) < 2.6: k.emit = float(k.emit) + 0.09; _spiral(e, float(k.t))
			if float(k.t) >= 3.0: k.mode = "fly"; k.cd = rnd(FLY.cd[0], FLY.cd[1])
		"windup":
			MiteArt.face(M, "angry")
			if float(k.t) >= 0.8:
				var aim: Vector3 = (R.player.pos + Vector3(0, 1.0, 0) - e.pos).normalized(); k.mode = "dash"; k.t = 0.0; k.v = aim * float(FLY.dash); k.hit = false
				Snd.play("mite_dash", 1.0, e.pos)
		"dash":
			var P = R.player
			if not k.hit and e.pos.distance_to(P.pos + Vector3(0, 0.9, 0)) < 3.6:
				k.hit = true; P.hurt(float(FLY.bump), e.pos, "body"); var push: Vector3 = ((P.pos + Vector3(0, 0.9, 0)) - e.pos).normalized()
				P.vel += push * 9.0; P.shake = maxf(P.shake, 0.5); Snd.play("mite_bump", 1.0, e.pos)
			if float(k.t) >= 1.2: k.mode = "fly"; k.cd = rnd(FLY.cd[0], FLY.cd[1]); k.v = (k.v as Vector3) * 0.3
		_:
			k.cd = float(k.cd) - dt
			if float(k.cd) <= 0.0 and e.los:
				var opts: Array = ["stars", "spiral", "dash"].filter(func(s): return s != k.last); var s: String = opts[randi() % opts.size()]
				k.last = s; k.mode = "windup" if s == "dash" else s; k.t = 0.0; k.waves = 0; k.emit = 0.0
				if s != "dash": Snd.play("mite_charge", 0.8, e.pos)

## a star of stars aimed at you: its five arms out from the middle and its outline, spreading as they come (the way out: between
## two arms); each wave turned a fifth of a point further
func _star_wave(e: Enemies.Foe, i: int) -> void:
	var P = R.player; var at: Vector3 = P.pos + Vector3(0, 1.1, 0) + P.vel * 0.25; var f: Vector3 = (at - e.pos).normalized()
	var right: Vector3 = f.cross(Vector3.UP).normalized() if absf(f.y) < 0.98 else Vector3.RIGHT; var up: Vector3 = right.cross(f).normalized()
	var turn := i * PI / 5.0; var sp: float = STAR.spread; var col: Color = [Color(1.0, 0.92, 0.35), Color(1.0, 0.55, 0.85), Color(0.5, 0.95, 1.0)][i % 3]
	var shoot := func(u: float, v: float) -> void: _star(e.pos + f * 3.4, (f + (right * u + up * v) * sp).normalized() * float(STAR.speed), col)
	for a in 5:
		var ang := turn + a * TAU / 5.0
		for s in range(0, 6): var rr := float(s) / 5.0; shoot.call(cos(ang) * rr, sin(ang) * rr)   # (an arm, the middle once)
		var b0 := ang; var b1 := ang + PI / 5.0; var tip := Vector2(cos(b0), sin(b0)); var inner := Vector2(cos(b1), sin(b1)) * 0.42
		for s in range(1, 4): var q := tip.lerp(inner, s / 4.0); shoot.call(q.x, q.y)
		var nxt := Vector2(cos(ang + TAU / 5.0), sin(ang + TAU / 5.0))
		for s in range(1, 4): var q2 := inner.lerp(nxt, s / 4.0); shoot.call(q2.x, q2.y)
	Snd.play("mite_stars", 1.0, e.pos)
## the spiral: five streams turning about the way to you
func _spiral(e: Enemies.Foe, t: float) -> void:
	var P = R.player; var f: Vector3 = (P.pos + Vector3(0, 1.1, 0) - e.pos).normalized()
	var right: Vector3 = f.cross(Vector3.UP).normalized() if absf(f.y) < 0.98 else Vector3.RIGHT; var up: Vector3 = right.cross(f).normalized()
	for a in 5:
		var ang := t * 2.3 + a * TAU / 5.0; var cone := 0.42
		_star(e.pos + f * 3.4, (f + (right * cos(ang) + up * sin(ang)) * cone).normalized() * float(STAR.speed) * 0.85, Color(1.0, 0.85, 0.4) if a % 2 else Color(1.0, 0.6, 0.9))
	if int(t / 0.09) % 4 == 0: Snd.play("mite_star", 0.7, e.pos)
func _star(p: Vector3, v: Vector3, c: Color) -> void:
	if stars.size() >= int(STAR.max): return
	stars.push_back({"p": p, "v": v, "life": float(STAR.life), "c": c})

# ---------------- the end ----------------
## its health gone: the saucer sputters, its dome flies off, and the mite comes out
func _start_break(e: Enemies.Foe) -> void:
	var k := e.k; k.mode = "break"; k.t = 0.0; stars.clear(); Snd.play("mite_sputter", 1.0, e.pos)
	R.game.say_banner("응애 · 체력 0", "비행접시가 부서집니다", 2.0)

func _break(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var S: Dictionary = k.art2; var g: Node3D = S.g
	k.v = (k.v as Vector3) * exp(-dt * 2.0); e.pos += (k.v as Vector3) * dt; _keep_in(e)
	g.rotation.z = sin(float(k.t) * 25.0) * 0.12 * (1.0 - minf(1.0, float(k.t)))
	if R.fx and randf() < dt * 20.0: R.fx.sparks(e.pos + Vector3(rnd(-3, 3), rnd(-0.5, 1), rnd(-3, 3)), 6, [1.0, 0.6, 0.3], 5.0); R.fx.puff(e.pos + Vector3(rnd(-2, 2), 0.5, rnd(-2, 2)), 1, 0.25, 0.9)
	if float(k.t) >= 0.9:   # the dome pops off, the saucer drifts away, the mite floats out
		var gl: MeshInstance3D = S.glass; var M: Dictionary = S.mite; var mg: Node3D = M.g; var at := mg.global_position
		Snd.play("mite_glass", 1.0, at)
		if R.fx: R.fx.sparks(at + Vector3(0, 1.0, 0), 40, [0.75, 0.9, 1.0], 6.0)
		var G: Node = R.world.group if R.world.group != null else R.en
		var xf := g.global_transform; g.get_parent().remove_child(g); G.add_child(g); g.global_transform = xf; float_off(g, (k.v as Vector3) * 0.4 + Vector3(rnd(-1, 1), -0.6, rnd(-1, 1)), 3.4)
		var gx := gl.global_transform; gl.get_parent().remove_child(gl); G.add_child(gl); gl.global_transform = gx; float_off(gl, Vector3(rnd(-2, 2), 4.0, rnd(-2, 2)), 1.7)
		mg.get_parent().remove_child(mg); e.g.add_child(mg); mg.transform = Transform3D.IDENTITY; mg.scale = Vector3.ONE * 0.62
		k.art3 = M; MiteArt.face(M, "beg"); _set_form(e, "mite"); e.pos = at; k.mode = "beg"; k.t = 0.0; k.from = at
		Snd.play("mite_beg", 1.0, at)

## the bare mite: up to you, begging; then the question. After it: thanking you and away to a hatch, or gone
func _bare(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var M: Dictionary = k.art3; var mg: Node3D = M.g; var P = R.player
	var eye: Vector3 = P.pos + Vector3(0, Player.EYE, 0); var fwd := Vector3(-sin(P.yaw) * cos(P.pitch), sin(P.pitch), -cos(P.yaw) * cos(P.pitch))
	mg.scale = Vector3.ONE * lerpf(0.62, 1.0, minf(1.0, float(k.t) / 1.0)) if k.mode == "beg" else mg.scale
	match str(k.mode):
		"beg", "ask":
			var want := eye + Vector3(fwd.x, 0, fwd.z).normalized() * 2.7 + Vector3(0, -0.75, 0)
			e.pos = (k.from as Vector3).lerp(want, _ease(minf(1.0, float(k.t) / 1.6))) + Vector3(0, sin(float(k.spin) * 2.0) * 0.06, 0)
			e.yaw = atan2(eye.x - e.pos.x, eye.z - e.pos.z); MiteArt.move(M, float(k.spin), "beg")
			if k.mode == "beg" and float(k.t) >= BEG_T: k.mode = "ask"; R.game.ask_mite(e)
		"thanks":   # spared: it brightens, waves, and is off to the nearest hatch
			MiteArt.move(M, float(k.spin), "wave"); e.pos += Vector3(0, sin(float(k.spin) * 5.0) * 0.004, 0)
			if float(k.t) >= 1.4:
				var sh: Ship = R.world.ship; k.hatch = sh.near_hatch(e.pos); sh.open_hatch(int(k.hatch)); k.mode = "flee"; k.t = 0.0; Snd.play("mite_yay", 1.0, e.pos)
		"flee":
			var sh2: Ship = R.world.ship; var Hh: Dictionary = sh2.hatches[int(k.hatch)]; var to := Vector3(Hh.x, float(Hh.y) + 0.2, Hh.z)
			var d := to - e.pos; var l := d.length(); e.pos += d.limit_length(7.5 * dt); e.yaw = atan2(d.x, d.z)
			MiteArt.move(M, float(k.spin), "cheer")
			if l < 2.0: mg.scale = Vector3.ONE * maxf(0.05, l / 2.0)
			if l < 0.4 or float(k.t) > 12.0: mg.visible = false; ending = "spared"; end_t = 0.0; end_hatch = int(k.hatch); R.en.vanish(e)
		"poof":   # finished: it cries a moment, then is gone in a puff of sparkles
			MiteArt.move(M, float(k.spin), "")
			if float(k.t) >= 0.9:
				if R.fx: R.fx.sparks(e.pos + Vector3(0, 0.5, 0), 40, [1.0, 0.85, 0.95], 5.0); R.fx.puff(e.pos + Vector3(0, 0.5, 0), 4, 0.8, 0.8)
				Snd.play("mite_poof", 1.0, e.pos); mg.visible = false; ending = "killed"; end_t = 0.0
				e.k.poof = true; R.en.kill(e, false, null)
static func _ease(t: float) -> float: return t * t * (3.0 - 2.0 * t)

var end_hatch := -1
## the answer to the question (Game.mite_answer): let it go, or finish it
func answer(e: Enemies.Foe, spare: bool) -> void:
	var k := e.k; var M: Dictionary = k.art3; k.t = 0.0
	Store.save.mite = "spared" if spare else "killed"; Store.persist()
	if spare: k.mode = "thanks"; MiteArt.face(M, "happy"); Snd.play("mite_thanks", 1.0, e.pos)
	else: k.mode = "poof"; MiteArt.face(M, "cry"); Snd.play("mite_cry", 1.0, e.pos)

## while the question is up, the fight holds still; the mite goes on begging, the pieces go on floating
func idle(dt: float, e) -> void:
	if e != null and e.alive and e.k.has("art3"):
		e.k.spin = float(e.k.spin) + dt; MiteArt.move(e.k.art3, float(e.k.spin), "beg")
		e.g.position = e.pos; e.g.rotation.y = e.yaw
	_floaters(dt)

# ================= the boss's young: run at you and bite =================
func baby(e: Enemies.Foe, dt: float, dist: float, to: Vector2) -> void:
	var k := e.k; var B: Dictionary = k.art
	if e.bs == "drop":   # out of its parent's belly, onto the floor
		e.vy -= 18.0 * dt; e.pos.y += e.vy * dt; var gy := Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, 0.3)
		if e.pos.y <= gy: e.pos.y = gy; e.bs = "run"; Snd.play("metal", 0.5, e.pos)
		return
	var d: Vector2 = R._dir(e, dist, to, 14.0); var sp: float = BABIES.speed * (0.25 if dist < float(BABIES.reach) else 1.0)
	R.en._ground_move(e, d.x * sp, d.y * sp, dt); R._turn(e, atan2(to.x, to.y) if dist < 6.0 else atan2(d.x, d.y), 9.0, dt)
	e.walk += dt * sp * 3.0
	for i in (B.legs as Array).size(): (B.legs[i] as Node3D).rotation.z = sin(e.walk + i * 1.3) * 0.35
	(B.body as Node3D).position.y = 0.42 + absf(sin(e.walk * 2.0)) * 0.04
	k.bite = float(k.bite) - dt
	if dist < float(BABIES.reach) and absf(R.player.pos.y - e.pos.y) < 1.4 and float(k.bite) <= 0.0:
		k.bite = float(BABIES.every); R.player.hurt(float(BABIES.bite) * e.dmg_mul, e.pos, "body"); Snd.play("mite_bite", 1.0, e.pos)
		(B.body as Node3D).position.z = 0.15

# ================= what flies, each frame (Robots.tick) =================
func tick(dt: float) -> void:
	var P = R.player
	# the hall's robots breaking down as the gravity goes
	for i in range(_hall_wreck.size() - 1, -1, -1):
		var q: Array = _hall_wreck[i]; q[1] = float(q[1]) - dt
		if float(q[1]) > 0.0: continue
		_hall_wreck.remove_at(i); var o: Enemies.Foe = q[0]
		if o.alive:
			var at := o.pos + Vector3(0, o.H * 0.5, 0); R.en.vanish(o)
			if R.fx: R.fx.explode(at, false, [0.6, 0.85, 1.0]); R.fx.chunks(at, 6, 0.14, "metal")
			Snd.play("boom_small", 0.7, at)
	# the spikes: climbing a moment, then turning after you while they see you; they burst on what they meet, or on you
	var target: Vector3 = P.pos + Vector3(0, 1.0, 0) if P != null else Vector3.ZERO
	for i in range(spikes.size() - 1, -1, -1):
		var s: Dictionary = spikes[i]; s.life = float(s.life) - dt; s.hold = float(s.hold) - dt
		var p: Vector3 = s.p; var v: Vector3 = s.v
		if float(s.hold) > 0.0: v = v.lerp(v.normalized() * float(SPIKE.speed), 1.0 - exp(-dt * 2.0))
		else:
			s.see_t = float(s.see_t) - dt
			if float(s.see_t) <= 0.0: s.see_t = 0.15; s.sees = Phys.line_of_sight(p, target)
			var sp := maxf(v.length(), float(SPIKE.speed)); var vn := v / maxf(v.length(), 0.001)
			if s.sees:
				var want := (target - p).normalized(); var ang := vn.angle_to(want); var mx := float(SPIKE.turn) * dt
				if ang > 1e-4: vn = vn.slerp(want, minf(1.0, mx / ang))
			v = vn * sp
		s.v = v; var step := v.length() * dt; var vd := v / maxf(v.length(), 0.001)
		var hit := Phys.raycast_static(p, vd, step); p += vd * (Phys.rh_t if hit else step); s.p = p
		if hit or p.distance_to(target) < 1.1 or float(s.life) <= 0.0: _spike_burst(p); spikes.remove_at(i); continue
		if R.fx and randf() < dt * 25.0: R.fx.glow(p - vd * 1.2, Vector3.ZERO, 0.3, 0.35, 0.08, Color(1, 0.45, 0.2, 0.85))
	# the stars
	for i in range(stars.size() - 1, -1, -1):
		var t: Dictionary = stars[i]; t.life = float(t.life) - dt; var p2: Vector3 = t.p + (t.v as Vector3) * dt; t.p = p2
		if P != null and Robots.seg_dist(p2, p2, P.pos + Vector3(0, 0.2, 0), P.pos + Vector3(0, Player.HEIGHT, 0)) < float(STAR.r) + Player.R:
			P.hurt(float(STAR.dmg), p2, "body"); stars.remove_at(i); Snd.play("mite_star_hit", 0.8, p2); continue
		if float(t.life) <= 0.0 or Phys.collide_at(p2.x, p2.y - 0.15, p2.z, 0.15, 0.3) != null or p2.y < Phys.floor_y(p2.x, p2.z):
			if R.fx and float(t.life) > 0.0: R.fx.sparks(p2, 3, [t.c.r, t.c.g, t.c.b], 2.0)
			stars.remove_at(i)
	_floaters(dt)
	_draw_spikes(); _draw_stars()
	# after the answer: the hatch shut behind it, the gravity back, and the stage won
	if ending != "":
		end_t += dt
		if ending == "spared" and end_t >= 0.7 and end_hatch >= 0 and R.world.ship != null: R.world.ship.shut_hatch(end_hatch); end_hatch = -1
		if end_t >= 0.8 and R.world.ship != null and R.world.ship.zero_g: R.world.ship.restore_gravity()
		if ending == "spared" and end_t >= 0.8 + Ship.GRAV_BACK + 0.6 and not R.game.ended: R.game.spared_done(); ending = "done"

# ---- the spikes shot down (1.40.0, the owner's) ----
const SPIKE_HIT_R := 0.55   # a spike's body, to a shot: spheres this wide along it, from its point back to its collar
## a shot along o + d·t (t up to max_t) meets a spike in flight: it is shot down there (its pieces and a pop: no harm done; with
## down false it is only looked for). The place on the shot of the nearest one met, or null
func shoot_spike(o: Vector3, d: Vector3, max_t: float, down := true):
	var best := -1; var bt := max_t
	for i in spikes.size():
		var s: Dictionary = spikes[i]; var p: Vector3 = s.p; var v: Vector3 = s.v; var sd := v / maxf(v.length(), 0.001)
		for j in 4:   # (its point 0.6 m before p, its collar 1.6 m behind: MiteArt's spike, drawn from p - 1.6 along its way)
			var c := p + sd * (0.4 - j * 0.6); var tc := (c - o).dot(d)
			if tc < 0.0 or tc > bt + SPIKE_HIT_R: continue
			var miss := (o + d * tc).distance_to(c)
			if miss > SPIKE_HIT_R: continue
			var t := maxf(0.0, tc - sqrt(SPIKE_HIT_R * SPIKE_HIT_R - miss * miss))
			if t < bt: bt = t; best = i
	if best < 0: return null
	if down: _spike_down((spikes[best] as Dictionary).p); spikes.remove_at(best); _draw_spikes()
	return o + d * bt
## a blast of yours (a grenade, a rocket) takes the spikes near it down with it
func blast_spikes(c: Vector3, r: float) -> void:
	for i in range(spikes.size() - 1, -1, -1):
		var p: Vector3 = spikes[i].p
		if p.distance_to(c) < r + 0.6: _spike_down(p); spikes.remove_at(i)
	_draw_spikes()
func _spike_down(p: Vector3) -> void:
	if R.fx: R.fx.explode(p, false, [1.0, 0.7, 0.4]); R.fx.sparks(p, 16, [1.0, 0.6, 0.3], 6.0); R.fx.chunks(p, 6, 0.14, "metal")
	Snd.play("metal", 1.0, p); Snd.play("boom_small", 0.55, p)
	shot_down += 1
var shot_down := 0   # (how many spikes you have shot down)

func _spike_burst(c: Vector3) -> void:
	if R.fx: R.fx.explode(c, false)
	Snd.play("boom_small", 0.9, c)
	var P = R.player; var d: float = c.distance_to(P.pos + Vector3(0, 0.9, 0))
	P.shake = maxf(P.shake, clampf(0.45 - d * 0.03, 0.0, 0.45))
	var rr: float = SPIKE.blast
	if d < rr and Phys.line_of_sight(c, P.pos + Vector3(0, 1.0, 0)): P.hurt(float(SPIKE.dmg) * (1.0 if d < 1.0 else 1.0 - (d - 1.0) / (rr - 1.0) * 0.6), c, "body")

## the pieces floating about the hall: drifting, turning, bouncing off its walls; once the gravity is back they fall and lie
func _floaters(dt: float) -> void:
	var g := 0.0; var sh = R.world.ship if R.world != null else null
	if sh != null and not sh.zero_g: g = 9.8 * float(sh.grav)
	var H: Array = Ship.ROOMS[2]
	for f in floaters:
		var n: Node3D = f.n
		if not is_instance_valid(n): continue
		var v: Vector3 = f.v; v.y -= g * dt
		if g == 0.0: v *= exp(-dt * 0.08)
		var p := n.global_position + v * dt; var r: float = f.r
		if p.x < H[0] + r or p.x > H[2] - r: v.x = -v.x * 0.5; p.x = clampf(p.x, H[0] + r, H[2] - r)
		if p.z < H[1] + r or p.z > H[3] - r: v.z = -v.z * 0.5; p.z = clampf(p.z, H[1] + r, H[3] - r)
		var gy := Phys.ground_at(p.x, p.y + r, p.z, 0.2) + r * 0.4; var top := Ship.hall_roof(p.x, p.z) - 1.0 - r
		if p.y < gy: p.y = gy; v.y = absf(v.y) * (0.5 if g == 0.0 else 0.2); v.x *= 0.7 if g > 0.0 else 1.0; v.z *= 0.7 if g > 0.0 else 1.0
		if p.y > top: p.y = top; v.y = -absf(v.y) * 0.5
		f.v = v; n.global_position = p
		var w: Vector3 = f.w
		if g > 0.0 and p.y <= gy + 0.01: w *= exp(-dt * 3.0); f.w = w
		n.rotate_x(w.x * dt); n.rotate_y(w.y * dt); n.rotate_z(w.z * dt)

func _draw_spikes() -> void:
	if spikes.is_empty() and _spike_mm == null: return
	if _spike_mm == null or not is_instance_valid(_spike_mm):
		_spike_mm = MultiMeshInstance3D.new(); _spike_mm.material_override = MiteArt.robot_mat(); _spike_mm.custom_aabb = AABB(Vector3(-200, -40, -300), Vector3(400, 120, 400)); _spike_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; R.en.add_child(_spike_mm)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = MiteArt.spike_mesh(); mm.instance_count = spikes.size()
	for i in spikes.size():
		var s: Dictionary = spikes[i]; var d: Vector3 = (s.v as Vector3).normalized()
		mm.set_instance_transform(i, Transform3D(MiteArt._up_to(d), (s.p as Vector3) - d * 1.6))
	_spike_mm.multimesh = mm

func _draw_stars() -> void:
	if stars.is_empty() and _star_mm == null: return
	if _star_mm == null or not is_instance_valid(_star_mm):
		_star_mm = MultiMeshInstance3D.new(); _star_mm.material_override = MiteArt.star_mat(); _star_mm.custom_aabb = AABB(Vector3(-200, -40, -300), Vector3(400, 120, 400)); _star_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; R.en.add_child(_star_mm)
		var q := QuadMesh.new(); q.size = Vector2.ONE * float(STAR.size); _star_mm.set_meta("quad", q)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = _star_mm.get_meta("quad"); mm.instance_count = stars.size()
	var cam: Camera3D = R.en.cam; var cb := cam.global_basis if cam != null else Basis.IDENTITY; var spin := Time.get_ticks_msec() / 1000.0 * 4.0
	for i in stars.size():
		var t: Dictionary = stars[i]
		mm.set_instance_transform(i, Transform3D(cb * Basis(Vector3.BACK, spin + i * 0.7), t.p)); mm.set_instance_color(i, t.c)
	_star_mm.multimesh = mm
