class_name Mite
extends RefCounted
## 응애, 4-3's boss (1.39.0, the owner's design and story): the mite that lives in bee larvae and worked the bees of the ship (4-2's
## queen and her drones) from behind them, the ship's last boss. Three forms, one health bar:
## - its giant robot (picture 3), down in the main hall's pit, going round the gravity device at its bottom on eight legs. It drops
##   its robot young out of its belly (they run up the steps at you and bite), fires the spikes off its back (they climb, then home
##   on you) and stomps (1.42.0, the owner's, in place of its roll): it rears up and brings its front feet down on the floor, one,
##   the other, then both together, and each time a shock runs out along the floor from where they came down, up the pit's steps
##   and across the walkway to the walls. On your feet when it reaches you, it throws you up and hurts (the last the most); in the
##   air, a jump, it passes under you. At 30% of its health nothing more gets through: it falters, turns on the gravity device,
##   rears up high and brings both front feet down on it, and blows up with it;
## - the device wrecked, the hall has no gravity (Ship.break_gravity): the mite flies out of the wreck in its saucer (picture 2),
##   steering by bursts of its jets, its flames showing which way it pushes, one hand on the wheel and its laser rifle in the other,
##   out through the glass, which it shoots at you (1.102.0, the owner's: LASER); it fires star bullets: big spirals of stars
##   turning as they spread at you (1.57.0, the owner's; a gap between their arms is the way out), a turning spray of them, all
##   bursting on what they meet (1.102.0, the owner's: _strikes); or it dashes into you;
## - its health gone, the saucer breaks, its glass dome flies off, and the mite itself (picture 1) floats up to you, its eyes wet,
##   its hands together, and begs: the question (Game.ask_mite). Spared, it thanks you and comes to your side, your friend
##   from now on (1.77.0, the owner's: MitePal, in stages 1 to 4; Store.save.mite; until then it got away through a hatch in the
##   floor); finished, it vanishes and leaves the boss's chest, its laser rifle in it (1.54.0). Either way the emergency gravity
##   comes on and the stage is won.
## The robot's legs are placed each frame (each foot planted till its place has moved a stride on, then stepping there; a two-bone
## bend at the knee to reach it); the robot itself never collides with anything (you are pushed out of its body).

var R   # the Robots that owns this (its en, player, game, world, fx)
func _init(robots) -> void: R = robots

# ---- phase 1: the giant robot ----
const SPLIT := 0.3              # its robot down to this much of its health; the saucer has the rest
const TRACK := 10.5             # how far from the gravity device it keeps, going round it at the bottom of the pit
const WALK := [3.0, 5.0]        # its speed whole, and nearly down to the split
const STRIDE := 2.6             # a foot steps once its place has moved this far from it
const STEP_T := 0.34
const CD := [3.0, 4.6]          # between its attacks (x0.7 near the split)
const HASTE := 1.4              # ...so many times sooner there than whole
const BABIES := {"n": [4, 6], "max": 12, "gap": 0.3, "bite": 18.0, "every": 0.9, "speed": 6.6, "reach": 1.35}
const SPIKE := {"n": [6, 9], "gap": 0.12, "windup": 0.9, "speed": 17.0, "turn": 1.6, "hold": 0.5, "dmg": 60.0, "blast": 2.6, "life": 7.0, "regrow": 5.5}
## its stomp (1.42.0): when its front feet come down, s after it starts (one, the other, then both), how long a foot takes to come
## down, the rest after; its shocks' speed along the floor, what each does to you on your feet, how far behind its front one still
## meets you, how far off the floor you must be for it to pass under you (a jump: about 0.6 s over that), how hard it throws you up,
## how high it stands; where a foot comes down (this far ahead of its place) and how high it is lifted first
const STOMP := {"hits": [0.95, 1.9, 2.95], "fall": 0.14, "rest": 1.0, "speed": 12.0, "dmg": [90.0, 90.0, 150.0], "band": 0.8, "hop": 0.3, "toss": 4.2,
	"h": [0.9, 0.9, 1.5], "ahead": 1.4, "up": 4.6}
const STOMP_LEGS := {4: [0, 2], 0: [1, 2]}   # which of the stomp's beats each front leg comes down on (MiteArt.LEGS: 4 and 0)
## its end at 30%: turning on the gravity device, its front feet up, down on the device's dais (either side of its column, this far)
const SMASH := {"turn": 0.8, "lift": 1.75, "hit": 1.95, "side": 2.3, "up": 5.5}
const RING_BAND := 1.1          # a shock's glow on the floor behind its front
## a shock's mesh between two points along it (each four vertices: the glow's back on the floor, the front, the wall's middle and
## top): the glow, the wall's lower and upper parts, two triangles each (+4: the next point's)
const RING_QUADS := [0, 1, 5, 0, 5, 4, 1, 2, 6, 1, 6, 5, 2, 3, 7, 2, 7, 6]
# ---- phase 2: the saucer, without gravity ----
const FLY := {"thrust": 12.0, "top": 13.0, "drag": 0.35, "near": 11.0, "far": 22.0, "cd": [2.2, 3.4], "bump": 35.0, "rise": 2.4, "dash": 20.0, "dash_t": 1.2}   # (dash_t: how long a dash goes on)
## its laser rifle, the one its chest gives you (1.102.0, the owner's: "응애 2페이즈에서 응애가 레이저라이플을 가지고 쏘게하고"), in its
## hand all through this phase, pointed at you as far as it turns (MiteArt.hold). Its attack with it (the first once it is up, then
## one of its four): the pointer's green beam finds you and stays on, `aim` s, the rifle whining up: get behind something, or keep
## moving; then `bursts` bursts of `shots` bolts, one each `every` s, `gap` s between two bursts, `rest` s after the last. A bolt goes
## where the beam points, `spread` off it at most, no farther than what stands in its way (it burns there), and is `r` wide to you.
## What the beam points at comes after you `lag` s behind: the bolts go by you while you move, and find you standing still
const LASER := {"aim": 1.0, "bursts": 3, "shots": 4, "every": 0.09, "gap": 0.5, "rest": 0.4, "dmg": 15.0, "lag": 0.22, "spread": 0.02, "r": 0.1, "reach": 160.0}
const DIP := 0.9   # how far the saucer tips its nose down (or up) at you, for its rifle to look over its rim (rad)
const STAR := {"speed": 14.0, "dmg": 12.0, "r": 0.55, "life": 6.5, "waves": 3, "gap": 0.6, "max": 420, "size": 0.9}   # (a wave's shape: SPIRAL)
const SPRAY := {"t": 2.6, "every": 0.09, "arms": 5, "slow": 0.85}   # its turning spray: how long, how often each arm lets one go, how many arms, how fast of STAR's
# ---- the end ----
const BEG_T := 2.2              # the bare mite comes up to you; then the question
const BREAK_SIZE := 0.7

var spikes: Array = []          # spikes in flight: {p, v, life, hold, sees, see_t}
var stars: Array = []           # star bullets: {p, v, life, c}
var rings: Array = []           # the stomps' shocks running out along the floor: {c, r, prev, dmg, h, big, hit, rumble, t}
var floaters: Array = []        # pieces floating in the hall: {n, v, w, r}
var _spike_mm: MultiMeshInstance3D = null
var _star_mm: MultiMeshInstance3D = null
var _ring_mi: MeshInstance3D = null
var ending := ""                # after the question: "spared" / "killed", and how long since
var end_t := 0.0
var _hall_wreck: Array = []     # the hall's other robots, breaking one after another as the gravity goes: [foe, when]

func rnd(a: float, b: float) -> float: return randf_range(a, b)
func clear() -> void:
	spikes.clear(); stars.clear(); splats.clear(); rings.clear(); ending = ""; end_t = 0.0; _hall_wreck.clear(); shot_down = 0
	for f in floaters:
		if is_instance_valid(f.n): (f.n as Node3D).queue_free()
	floaters.clear()
	for n in [_spike_mm, _star_mm, _ring_mi]:
		if n != null and is_instance_valid(n): n.queue_free()
	_spike_mm = null; _star_mm = null; _ring_mi = null

# ================= building =================
func build(e: Enemies.Foe) -> void:
	e.k.art = MiteArt.robot(e.g); e.k.form = "robot"
	e.no_far = true; e.giant = true; e.boss_guard = true; e.fly = false
	e.eye_h = MiteArt.BODY_Y + 0.3; e.bar_y = MiteArt.BODY_Y + 4.2; e.parts = robot_parts()

## the saucer's meshes and shaders, and its rifle's, made ready as the stage begins (Game's begin, Fx.unseen, as DroneArt.warm): made
## as the robot blew up they held that frame up by an eighth of a second and more
func warm() -> Array:
	var h := Node3D.new(); MiteArt.saucer(h); var had := {}; var what := []
	for m: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or m.mesh.get_surface_count() == 0 or had.has([m.mesh, m.material_override]): continue
		had[[m.mesh, m.material_override]] = true; what.push_back([m.mesh, m, m.layers])
	var l := RhinoArt.tiny(what); h.free(); return l

## the look through the door (Cut): it turns to face you and rears up, its eyes flaring
func intro(e: Enemies.Foe, dt: float, t: float, from: Vector3) -> void:
	if not e.k.has("mode"): update(e, 0.0, 99.0, Vector2.ZERO, e.yaw)
	var want := atan2(from.x - e.pos.x, from.z - e.pos.z); R._turn(e, want, 1.2, dt)
	var up := _ease(clampf((t - 0.6) / 0.9, 0.0, 1.0)); _stand(e, dt, {}, up * 1.4, up * 0.28)
	_eyes(1.6 + 4.0 * up * (0.75 + 0.25 * sin(t * 20.0)))

## its legs stood on the floor where it was put (it is not updated till it wakes: the look through the door before)
func pose(e: Enemies.Foe) -> void:
	if not e.k.has("mode"): update(e, 0.0, 99.0, Vector2.ZERO, e.yaw)
	_eyes(1.6)
	for i in 3: _stand(e, 0.05)

func build_baby(e: Enemies.Foe) -> void:
	e.k.art = MiteArt.baby(e.g); e.eye_h = 0.4; e.bar_y = 1.0
	e.parts = [{"o": Vector3(0, 0.45, 0.05), "r": 0.5, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, 0.45, 0.45), "r": 0.17, "mult": 1.0, "weak": true, "bomb": false}]

## what bullets strike, standing: the dome and belly in one, the face (its eyes: the weak spot)
static func robot_parts(by := MiteArt.BODY_Y) -> Array:
	return [{"o": Vector3(0, by + 0.9, -0.3), "r": 4.7, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, by - 0.55, 4.2), "r": 1.7, "mult": 1.0, "weak": true, "bomb": false}]
## the saucer: its disc as a middle and a ring of six, the dome (the mite at its wheel: the weak spot)
static func saucer_parts() -> Array:
	var p := [{"o": Vector3.ZERO, "r": 1.9, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, 1.1, 0), "r": 1.45, "mult": 1.0, "weak": true, "bomb": false}]
	for i in 6: var a := TAU * i / 6.0; p.push_back({"o": Vector3(sin(a) * 2.4, -0.1, cos(a) * 2.4), "r": 1.0, "mult": 1.0, "weak": false, "bomb": false})
	return p

func _set_form(e: Enemies.Foe, form: String) -> void:
	e.k.form = form
	match form:
		"robot": e.parts = robot_parts(); e.R = 5.0; e.H = 8.6; e.bar_y = MiteArt.BODY_Y + 4.2; e.eye_h = MiteArt.BODY_Y + 0.3; _foot(e, 5.2)
		"saucer": e.parts = saucer_parts(); e.R = 3.4; e.H = 2.0; e.bar_y = 2.7; e.eye_h = 0.8; e.fly = true; _foot(e, 3.4)
		"mite": e.parts = [{"o": Vector3(0, 0.55, 0), "r": 0.7, "mult": 1.0, "weak": false, "bomb": false}]; e.R = 0.7; e.H = 1.1; e.bar_y = 1.7; e.eye_h = 0.7; _foot(e, 0.7)
func _foot(e: Enemies.Foe, r: float) -> void: e.foot = {"x0": -r, "x1": r, "z0": -r, "z1": r}; e.foot_r = r * 1.42

# ================= what gets through =================
## the robot is held at 30% of its health (then it smashes the gravity device); nothing gets through while it changes or rises in
## its saucer; the saucer is held above nothing (then the mite begs)
func guard(e: Enemies.Foe, dmg: float) -> float:
	var k := e.k
	if not k.has("form"): return dmg
	var mode: String = k.get("mode", "")
	if mode in ["smash", "blowup", "rise", "break", "beg", "ask", "thanks", "join", "poof"] or k.get("p2_due", false) or k.form == "mite": return 0.0
	if k.form != "saucer":
		var floor_hp := e.max_hp * SPLIT
		if e.hp - dmg <= floor_hp: e.hp = floor_hp; k.p2_due = true; R.tell(e, "due"); return 0.0
		return dmg
	if e.hp - dmg <= 0.0: e.hp = 1.0; _start_break(e); return 0.0
	return dmg

# ================= each frame =================
func update(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k
	if not k.has("mode"): k.merge({"mode": "idle", "t": 0.0, "cd": 2.5, "last": "", "body_y": MiteArt.BODY_Y, "tilt": Vector2.ZERO, "gy": e.pos.y, "wander": 0.0, "wander_t": 0.0, "v": Vector3.ZERO, "spin": 0.0, "up": 0.0})
	k.t = float(k.t) + dt; k.spin = float(k.spin) + dt
	match str(k.form):
		"robot": _robot(e, dt, dist, face_yaw)
		"saucer": _saucer(e, dt, dist, face_yaw)
		"mite": _bare(e, dt)
	var P = _you()
	if P != null and str(k.form) == "robot": _shove(e, P)
func _you(): return R.player if R.en.crew == null else R.en.crew.you   # (협동: you, whomever it goes for)

## the robot's own bulk: you are pushed out of its body, never through it
func _shove(e: Enemies.Foe, P) -> void:
	var c: Vector3 = e.pos + Vector3(0, float(e.k.body_y) + float(e.k.get("up", 0.0)) + 0.6, 0); var r := 4.9
	var you: Vector3 = P.pos + Vector3(0, 0.9, 0); var d := you - c
	if d.length() < r + Player.R and d.length() > 0.01:
		var out := d.normalized() * (r + Player.R - d.length())
		P.pos = Phys.move_xz(P.pos, out.x, out.z, Player.R, Player.HEIGHT, 0.0)[0]

# ---------------- phase 1 ----------------
func _robot(e: Enemies.Foe, dt: float, dist: float, face_yaw: float) -> void:
	var k := e.k; var mode: String = k.mode
	_regrow(e, dt)
	if mode == "idle":
		_stand(e, dt, {}, _breath(k))
		if e.sealed: return
		k.mode = "walk"; k.cd = 2.2; Snd.play("mite_roar", 1.0, e.pos + Vector3(0, 5, 0)); return
	if k.get("p2_due", false) and mode in ["walk", "babies", "spikes"] and not R.led(e):   # at 30%: it turns on the gravity device and smashes it
		_start_smash(e); return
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
			R._turn(e, face_yaw, 1.3, dt); _stand(e, dt, {}, _breath(k))
			k.cd = float(k.cd) - dt * lerpf(HASTE, 1.0, frac)
			if float(k.cd) <= 0.0 and not R.led(e): _choose(e)
		"babies":
			R._turn(e, face_yaw, 0.8, dt); _stand(e, dt)
			var gap := float(BABIES.gap) / _more()
			while int(k.born) < int(k.n) and float(k.t) >= 0.5 + int(k.born) * gap: _baby_out(e); k.born = int(k.born) + 1
			if float(k.t) >= 0.9 + int(k.n) * gap: k.mode = "walk"; k.cd = rnd(CD[0], CD[1])
		"spikes":
			var wu: float = SPIKE.windup; var f := minf(1.0, float(k.t) / wu)
			R._turn(e, face_yaw, 1.0, dt); _stand(e, dt, {}, -0.35 * f); _eyes(1.6 + 4.0 * f)
			if float(k.t) >= wu:
				while int(k.fired) < int(k.n) and float(k.t) >= wu + int(k.fired) * float(SPIKE.gap):
					if not _fire_spike(e): k.fired = int(k.n); break
					k.fired = int(k.fired) + 1
				if int(k.fired) >= int(k.n) and float(k.t) >= wu + int(k.n) * float(SPIKE.gap) + 0.3: _eyes(1.6); k.mode = "walk"; k.cd = rnd(CD[0], CD[1])
		"stomp": _stomp(e, dt)
		"smash": _smash(e, dt)
		"blowup": _blowup(e, dt)

func _choose(e: Enemies.Foe) -> void:
	var k := e.k
	var opts: Array = ["babies", "spikes", "stomp"].filter(func(s): return s != k.last); var most := roundi(int(BABIES.max) * _more())
	if _babies() >= most: opts.erase("babies")
	if not _spikes_ready(e): opts.erase("spikes")
	var s: String = opts[randi() % opts.size()] if not opts.is_empty() else "stomp"
	var n := 0
	match s:
		"babies": n = mini(roundi(randi_range(BABIES.n[0], BABIES.n[1]) * _more()), most - _babies())
		"spikes": n = randi_range(SPIKE.n[0], SPIKE.n[1])
	_start(e, s, n)
func _more() -> float: return R.en.crew.more if R.en.crew != null else 1.0   # (협동: as many more of its young as of everybody)
## one of its ways begun: its own choice, or (협동) what the copy that keeps it says (told)
func _start(e: Enemies.Foe, s: String, n: int) -> void:
	var k := e.k; k.last = s; k.t = 0.0
	match s:
		"babies": k.mode = "babies"; k.n = n; k.born = 0; Snd.play("mite_roar", 0.8, e.pos + Vector3(0, 5, 0))
		"spikes": k.mode = "spikes"; k.n = n; k.fired = 0; Snd.play("mite_charge", 1.0, e.pos + Vector3(0, 6, 0))
		_: _start_stomp(e)
	if not R.led(e): R.tell(e, s, [n, _shot, k.slam if s == "stomp" else {}])

## the robot standing: its body's height and lean from where its feet stand (lifted `up` more, its nose tipped up by `nose`), and its
## legs, each foot planted till its place has moved a stride on and then stepping there. The feet in `held` (a leg's index: where)
## are put where they are told instead: a stomp's
func _stand(e: Enemies.Foe, dt: float, held := {}, up := 0.0, nose := 0.0) -> void:
	var k := e.k; var A: Dictionary = k.art; var legs: Array = A.legs
	var bas := Basis(Vector3.UP, e.yaw); var gt := Transform3D(bas, e.pos)
	# the ground under its middle and under each foot's place: its feet's average height is its own
	var ys := 0.0; var front := 0.0; var back := 0.0; var left := 0.0; var right := 0.0
	var stepping := 0; var grp_busy := [false, false]
	for i in legs.size():
		var L: Dictionary = legs[i]
		if held.has(i) and float(L.t) >= 0.0: L.t = -1.0   # (a foot taken up for a stomp stops stepping)
		if float(L.t) >= 0.0: stepping += 1; grp_busy[_grp(i)] = true
	for i in legs.size():
		var L: Dictionary = legs[i]; var a: float = L.a
		var rest: Vector3 = gt * Vector3(sin(a) * float(L.reach), 0.0, cos(a) * float(L.reach) * 0.92)
		rest.y = Phys.ground_at(rest.x, e.pos.y + 7.0, rest.z, 0.3)
		if not L.set: L.foot = rest; L.set = true
		if held.has(i): L.foot = held[i]
		elif float(L.t) >= 0.0:
			L.t = float(L.t) + dt / STEP_T; var s := minf(1.0, float(L.t))
			L.foot = (L.from as Vector3).lerp(L.to, s) + Vector3(0, sin(PI * s) * 1.3, 0)
			if s >= 1.0:
				L.t = -1.0; L.foot = L.to; stepping -= 1
				if randf() < 0.35: Snd.play("mite_step", 0.6, L.foot)
		elif (L.foot as Vector3).distance_to(rest) > STRIDE and stepping < 4 and not grp_busy[1 - _grp(i)]:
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
	var body: Node3D = A.body; body.rotation = Vector3((k.tilt as Vector2).x * 0.5 - nose, 0, (k.tilt as Vector2).y * 0.5)
	body.position = Vector3(0, float(k.body_y) + up, 0); k.up = up
	# the legs: each from its hip to its foot, bent at the knee
	var inv := gt.affine_inverse(); var bt := gt * body.transform
	for i in legs.size():
		var L: Dictionary = legs[i]; var h: Vector3 = bt * MiteArt.hip(float(L.a))
		_ik(L, inv, h, L.foot, (h - bt.origin).normalized())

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

## its body rising and sinking a little as it stands or walks
static func _breath(k: Dictionary) -> float: return sin(float(k.spin) * 1.6) * 0.12

## its eyes' (and the spikes' points') glow
func _eyes(k: float) -> void: RaceArt.set_glow(MiteArt.robot_mat(), 1, MiteArt.EYE, k)

func _babies() -> int:
	var n := 0
	for o in R.en.list:
		if o.alive and o.type == "babymite": n += 1
	return n

## one of its young out of the hatch in its belly, dropping to the floor
func _baby_out(e: Enemies.Foe) -> void:
	if R.led(e): return   # (협동: born where it is kept, and told: Crew.born)
	var A: Dictionary = e.k.art; var at: Vector3 = Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (A.body as Node3D).transform * Vector3(0, -1.45, -0.6)
	var b = R.en.spawn("babymite", at.x, at.z, {"y": at.y, "yaw": e.yaw + rnd(-1.0, 1.0)})
	b.extra = true; b.alert = true; b.awake = true; b.lod = 0.0; b.bs = "drop"; dropped(b, at)
func dropped(b: Enemies.Foe, at: Vector3) -> void:
	b.vy = 0.0; b.k.bite = 0.4
	Snd.play("mite_chitter", 0.8, at); Snd.play("clank", 0.5, at)
	if R.fx: R.fx.puff(at, 2, 0.35, 0.5)

var _shot := 0   # (how many it has shot off: 협동 knows one by its number, and whom it was shot at: "who")
func _spikes_ready(e: Enemies.Foe) -> bool:
	for s in e.k.art.spikes:
		if s.out: return true
	return false

## a spike off its back: it leaves along its own line, climbs a moment, then turns after you
func _fire_spike(e: Enemies.Foe) -> bool:
	var A: Dictionary = e.k.art; var ready: Array = (A.spikes as Array).filter(func(s): return s.out)
	if ready.is_empty(): return false
	_shot += 1; var s: Dictionary = ready[randi() % ready.size()]; s.out = false; s.grow = 0.0; (s.n as Node3D).visible = false
	var bt := Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (A.body as Node3D).transform
	var p: Vector3 = bt * ((s.at as Vector3) + (s.dir as Vector3) * 1.6); var d: Vector3 = (bt.basis * (s.dir as Vector3)).normalized()
	spikes.push_back({"p": p, "v": d * 9.0 + Vector3(0, 4.0, 0), "life": float(SPIKE.life), "hold": float(SPIKE.hold), "sees": true, "see_t": randf() * 0.15, "no": _shot, "who": e.whom})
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

# ---- the stomp (1.42.0, the owner's) ----
## it stops, beeps its warning and rears up: a front foot lifted high and brought down on the floor, then the other, then both
## together, each where it stood a little further on; a shock out along the floor from each (Mite._strike)
func _start_stomp(e: Enemies.Foe) -> void:
	var k := e.k; k.mode = "stomp"; k.t = 0.0; k.struck = 0; k.slam = {}; k.lift0 = {}
	var gt := Transform3D(Basis(Vector3.UP, e.yaw), e.pos); var fwd := Vector3(sin(e.yaw), 0, cos(e.yaw)); var legs: Array = k.art.legs
	for i: int in STOMP_LEGS:
		var L: Dictionary = legs[i]; var a: float = L.a
		var p: Vector3 = gt * Vector3(sin(a) * float(L.reach), 0.0, cos(a) * float(L.reach) * 0.92) + fwd * float(STOMP.ahead)
		p.y = Phys.ground_at(p.x, e.pos.y + 7.0, p.z, 0.3); k.slam[i] = p; k.lift0[i] = L.foot
	Snd.play("mite_rear", 1.0, e.pos + Vector3(0, 5, 0)); Snd.play("mite_warn", 1.0, e.pos + Vector3(0, 4, 0))

func _stomp(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var t: float = k.t; var beats: Array = STOMP.hits; var legs: Array = k.art.legs
	var bt := Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (k.art.body as Node3D).transform; var held := {}
	for i: int in STOMP_LEGS:
		var mine: Array = STOMP_LEGS[i]; var slam: Vector3 = k.slam[i]
		var top := slam.lerp(bt * MiteArt.hip(float(legs[i].a)), 0.3) + Vector3(0, float(STOMP.up), 0)
		var from: Vector3 = k.lift0[i] if t < float(beats[mine[0]]) - float(STOMP.fall) else slam   # (lifted from where it stood, brought down where it strikes)
		held[i] = from.lerp(top, stomp_lift(t, mine))
	var rear := stomp_rear(t)
	_stand(e, dt, held, rear * 1.1, rear * 0.22); _eyes(1.6 + 2.6 * clampf(rear, 0.0, 1.3))
	while int(k.struck) < beats.size() and t >= float(beats[int(k.struck)]): _strike(e, int(k.struck)); k.struck = int(k.struck) + 1
	if t >= float(beats[-1]) + float(STOMP.rest): _eyes(1.6); k.mode = "walk"; k.cd = rnd(CD[0], CD[1])

## how high a front foot is, t s into a stomp (0 down, 1 at the top of its swing), that comes down on the beats `mine`: lifted after
## the beat before (the first time, from the start), held up a moment, then brought down hard
static func stomp_lift(t: float, mine: Array) -> float:
	var beats: Array = STOMP.hits; var fall: float = STOMP.fall
	for i: int in mine:
		var s: float = beats[i]; var r0 := 0.0 if i == 0 else float(beats[i - 1]) + 0.2; var r1 := minf(r0 + 0.7, s - fall - 0.05)
		if t < r0: return 0.0
		if t < s - fall: return _ease(clampf((t - r0) / maxf(r1 - r0, 0.01), 0.0, 1.0))
		if t < s: var q := (t - (s - fall)) / fall; return 1.0 - q * q
	return 0.0

## how far it rears up, t s into a stomp (0: as it stands): a little for one foot, high for both; it dips as they come down
static func stomp_rear(t: float) -> float:
	var beats: Array = STOMP.hits
	var r := maxf(stomp_lift(t, STOMP_LEGS[4]), stomp_lift(t, STOMP_LEGS[0])) * (1.3 if t > float(beats[1]) else 0.45)
	for i in beats.size():
		var d := t - float(beats[i])
		if d >= 0.0 and d < 0.4: r -= (0.6 if i == beats.size() - 1 else 0.3) * sin(PI * d / 0.4)
	return r

## a foot down (or both): a boom, dust, sparks and bits where it came down, the hall shaken, and its shock sent out along the floor
func _strike(e: Enemies.Foe, i: int) -> void:
	var k := e.k; var feet: Array = [k.slam[4]] if i == 0 else ([k.slam[0]] if i == 1 else [k.slam[4], k.slam[0]])
	var c: Vector3 = ((feet[0] as Vector3) + (feet[-1] as Vector3)) / 2.0; c.y = Ship.hall_floor(c.x, c.z); var big := feet.size() > 1
	rings.push_back({"c": c, "r": 0.0, "prev": 0.0, "dmg": float(STOMP.dmg[i]), "h": float(STOMP.h[i]), "big": big, "hit": false, "rumble": false, "t": 0.0})
	for f: Vector3 in feet:
		Snd.play("mite_stomp", 1.0, f)
		if R.fx: R.fx.puff(f + Vector3(0, 0.3, 0), 5 if big else 3, 0.5, 1.3); R.fx.sparks(f + Vector3(0, 0.2, 0), 14, [1.0, 0.7, 0.35], 6.0); R.fx.chunks(f + Vector3(0, 0.2, 0), 8, 0.2, "metal")
	if big: Snd.play("mite_quake", 1.0, c)
	var P = _you()
	if P != null: P.shake = maxf(P.shake, clampf((1.0 if big else 0.75) - c.distance_to(P.pos) * 0.012, 0.25, 1.0))
	_draw_rings()

## the shocks, each frame: running out along the floor till they are past the hall's farthest corner, shaking the hall as they come.
## One meets you where its front passes if you stand there (or are less than STOMP.hop off the floor): it throws you up and hurts, once
func _rings(dt: float) -> void:
	if rings.is_empty(): return
	var P = R.player; var H: Array = Ship.ROOMS[2]
	for i in range(rings.size() - 1, -1, -1):
		var g: Dictionary = rings[i]; var c: Vector3 = g.c
		g.prev = g.r; g.r = float(g.r) + float(STOMP.speed) * dt; g.t = float(g.t) + dt; var r: float = g.r
		if r > _ring_far(c) + 1.0: rings.remove_at(i); continue
		if P != null and not P.zero_g:
			var to := Vector2(P.pos.x - c.x, P.pos.z - c.z); var d := to.length()
			P.shake = maxf(P.shake, clampf((0.55 if g.big else 0.35) - absf(d - r) * 0.03, 0.0, 0.55))
			if not g.rumble and r < d and d - r < 6.0:
				g.rumble = true; var dn := to / maxf(d, 0.01); Snd.play("mite_quake", 1.0 if g.big else 0.75, Vector3(c.x + dn.x * r, P.pos.y, c.z + dn.y * r))
			if not g.hit and float(g.prev) - float(STOMP.band) < d + Player.R and r > d - Player.R:
				var gy := Phys.ground_at(P.pos.x, P.pos.y + 0.5, P.pos.z, Player.R * 0.5)
				if P.grounded or P.pos.y - gy < float(STOMP.hop):
					g.hit = true; var by := Vector3(c.x, P.pos.y + 0.3, c.z)
					if not P.slip(by): P.hurt(float(g.dmg), by, "body", true); P.vel.y = maxf(P.vel.y, float(STOMP.toss)); P.grounded = false; P.shake = maxf(P.shake, 0.7)
		if R.fx and randf() < dt * (18.0 if g.big else 12.0):   # dust thrown up where it runs
			var a := randf() * TAU; var q := Vector3(c.x + cos(a) * r, 0.0, c.z + sin(a) * r)
			if q.x > H[0] + 0.5 and q.x < H[2] - 0.5 and q.z > H[1] + 0.5 and q.z < H[3] - 0.5: q.y = Ship.hall_floor(q.x, q.z) + 0.25; R.fx.puff(q, 1, 0.4, 0.9)
	_draw_rings()
## how far from c the hall's farthest corner is
static func _ring_far(c: Vector3) -> float:
	var H: Array = Ship.ROOMS[2]; return Vector2(maxf(c.x - H[0], H[2] - c.x), maxf(c.z - H[1], H[3] - c.z)).length()

## the shocks drawn, all in one mesh made again each frame: each a wall of light standing on the floor along its front (leaning out,
## fading upwards, flickering), and a glow on the floor behind it; cut off at the hall's walls
static func ring_mat() -> Material:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return Gfx.see_through(m)
func _draw_rings() -> void:
	if rings.is_empty():
		if _ring_mi != null and is_instance_valid(_ring_mi): _ring_mi.visible = false
		return
	if _ring_mi == null or not is_instance_valid(_ring_mi):
		_ring_mi = MeshInstance3D.new(); _ring_mi.name = "MiteShocks"; _ring_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; R.en.add_child(_ring_mi)
		_ring_mi.material_override = ring_mat()
	var H: Array = Ship.ROOMS[2]; var ns: Array[int] = []; var tot := 0
	for g: Dictionary in rings: var n := clampi(int(float(g.r) * 1.4) + 24, 24, 112); ns.push_back(n); tot += n + 1
	var vs := PackedVector3Array(); vs.resize(tot * 4); var cs := PackedColorArray(); cs.resize(tot * 4); var ix := PackedInt32Array(); ix.resize(tot * 18)
	var vi := 0; var ii := 0
	for gi in rings.size():
		var g: Dictionary = rings[gi]; var c: Vector3 = g.c; var r: float = g.r; var h: float = g.h; var n: int = ns[gi]; var big: bool = g.big
		var a0 := (1.0 if big else 0.8) * clampf((_ring_far(c) - r) / 8.0, 0.0, 1.0) * minf(1.0, 0.4 + float(g.t) * 6.0)
		var col := Color(1.0, 0.45, 0.22) if big else Color(1.0, 0.62, 0.3); var rb := maxf(0.0, r - RING_BAND); var tt := float(g.t) * 23.0
		var was_in := false
		for j in n + 1:
			var th := TAU * float(j) / n; var dx := cos(th); var dz := sin(th); var px := c.x + dx * r; var pz := c.z + dz * r
			var inside: bool = px > H[0] + 0.2 and px < H[2] - 0.2 and pz > H[1] + 0.2 and pz < H[3] - 0.2
			var y := (Ship.hall_floor(px, pz) if inside else c.y) + 0.05; var a := a0 * (0.78 + 0.22 * sin(th * 11.0 + tt))
			vs[vi] = Vector3(c.x + dx * rb, y, c.z + dz * rb); cs[vi] = Color(col, 0.0)
			vs[vi + 1] = Vector3(px, y, pz); cs[vi + 1] = Color(col, a)
			vs[vi + 2] = Vector3(px + dx * 0.08, y + h * 0.32, pz + dz * 0.08); cs[vi + 2] = Color(col, a * 0.7)
			vs[vi + 3] = Vector3(px + dx * 0.25, y + h, pz + dz * 0.25); cs[vi + 3] = Color(col, 0.0)
			if j > 0 and inside and was_in:
				for o: int in RING_QUADS: ix[ii] = vi - 4 + o; ii += 1
			was_in = inside; vi += 4
	ix.resize(ii)
	var am := ArrayMesh.new()
	if ii > 0:
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_INDEX] = ix
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_ring_mi.mesh = am; _ring_mi.visible = ii > 0

# ---- 30%: it smashes the gravity device, and blows up with it ----
## nothing more gets through: it falters (its eyes flickering, sparks off it), turns on the gravity device, rears up high with both
## front feet up and brings them down on the device's dais either side of its column
func _start_smash(e: Enemies.Foe) -> void:
	if not R.led(e): R.tell(e, "smash")
	var k := e.k; k.mode = "smash"; k.t = 0.0; k.lift0 = {}; k.slam = {}; k.held = {}
	Snd.play("mite_falter", 1.0, e.pos + Vector3(0, 5, 0)); _eyes(1.6)

func _smash(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var t: float = k.t; var legs: Array = k.art.legs; var C := Vector3(Ship.REACTOR.x, Ship.REACTOR.base, Ship.REACTOR.z)
	_eyes(1.6 + 3.0 * absf(sin(t * 17.0)) * (1.0 - minf(1.0, t / float(SMASH.hit))) + 2.5 * minf(1.0, t / float(SMASH.hit)))
	if R.fx and randf() < dt * 10.0: R.fx.sparks(e.pos + Vector3(rnd(-3, 3), float(k.body_y) + rnd(-1, 2), rnd(-3, 3)), 5, [1.0, 0.7, 0.3], 4.0)
	if t < float(SMASH.turn):   # it sags a moment, and turns on the device
		R._turn(e, atan2(C.x - e.pos.x, C.z - e.pos.z), 2.4, dt); _stand(e, dt, {}, -0.3 * sin(PI * t / float(SMASH.turn))); return
	if k.slam.is_empty():   # where its feet will come down: on the dais, either side of the column
		var bas := Basis(Vector3.UP, e.yaw); var fwd := bas.z
		for i: int in STOMP_LEGS:
			var sx := signf(sin(float(legs[i].a))); k.slam[i] = C + bas.x * sx * float(SMASH.side) - fwd * 0.6; k.lift0[i] = legs[i].foot
		Snd.play("mite_rear", 1.0, e.pos + Vector3(0, 5, 0))
	var bt := Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (k.art.body as Node3D).transform; var held := {}
	var fall: float = STOMP.fall; var hit: float = SMASH.hit
	var lift := _ease(clampf((t - float(SMASH.turn)) / (float(SMASH.lift) - float(SMASH.turn)), 0.0, 1.0)) if t < hit - fall else 1.0 - pow((t - (hit - fall)) / fall, 2.0)
	for i: int in STOMP_LEGS:
		var slam: Vector3 = k.slam[i]; var top := slam.lerp(bt * MiteArt.hip(float(legs[i].a)), 0.3) + Vector3(0, float(SMASH.up), 0)
		held[i] = (k.lift0[i] if t < hit - fall else slam).lerp(top, clampf(lift, 0.0, 1.0))
	_stand(e, dt, held, 1.6 * clampf(lift, 0.0, 1.0), 0.32 * clampf(lift, 0.0, 1.0))
	if t >= hit:   # down on it: the device takes the blow, and it is the end of both
		k.held = k.slam.duplicate(); var at := C + Vector3(0, 0.6, 0)
		Snd.play("mite_crash", 1.0, at); Snd.play("mite_stomp", 1.0, at); Snd.play("mite_overload", 1.0, at)
		var P = _you(); P.shake = maxf(P.shake, clampf(1.2 - at.distance_to(P.pos) * 0.012, 0.35, 1.2))
		if R.fx:
			R.fx.explode(at, false, [0.9, 0.75, 0.55]); R.fx.sparks(at + Vector3(0, 2.0, 0), 40, [0.6, 0.9, 1.0], 9.0); R.fx.chunks(at, 22, 0.32, "metal")
			for f: Vector3 in k.slam.values(): R.fx.puff(f + Vector3(0, 0.3, 0), 5, 0.5, 1.4); R.fx.sparks(f, 16, [1.0, 0.7, 0.35], 7.0)
		k.mode = "blowup"; k.t = 0.0; k.boom_n = 0

## the device and the robot going up together: blasts over both, the gravity gone (0.5 s), then the robot bursts (1.25 s) and its
## saucer comes up out of the wreck
func _blowup(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var A: Dictionary = k.art; var t: float = k.t; var body: Node3D = A.body
	var c := e.pos + Vector3(0, float(k.body_y) + 0.4, 0); var dev := Vector3(Ship.REACTOR.x, Ship.REACTOR.base + 1.5, Ship.REACTOR.z)
	_stand(e, dt, k.get("held", {}), -0.45 + rnd(-0.1, 0.1), -0.12); body.position.x = rnd(-0.15, 0.15); body.position.z = rnd(-0.15, 0.15)
	_eyes(1.6 + 4.0 * absf(sin(t * 31.0)))
	while int(k.boom_n) < 10 and t >= int(k.boom_n) * 0.12:
		k.boom_n = int(k.boom_n) + 1; var on_it := int(k.boom_n) % 2 == 0
		var p := (dev if on_it else c) + Vector3(rnd(-1, 1), rnd(-0.6, 1), rnd(-1, 1)).normalized() * (2.0 if on_it else 4.0)
		if R.fx: R.fx.explode(p, false); R.fx.sparks(p, 8, [1.0, 0.6, 0.3], 6.0)
		Snd.play("boom_small", 0.8, p)
	if t >= 0.5 and R.world.ship != null and not R.world.ship.gravity_broken:
		R.en.here(); R.world.ship.break_gravity(); R.player.vel.y = maxf(R.player.vel.y, 1.1); rings.clear(); _draw_rings()   # (no floor to shake any more)
	if t >= 1.25:   # the robot bursts: its pieces float off; its young and the hall's robots break down as the gravity goes
		if R.fx: R.fx.explode(c, true); R.fx.explode(c + Vector3(2, 1, 0), true); R.fx.explode(c + Vector3(-2, -1, 1), true); R.fx.chunks(c, 30, 0.45, "metal")
		Snd.play("boom", 1.0, c); R.en.here(); R.player.shake = maxf(R.player.shake, 0.9)
		_wreck_robot(e, c); _wreck_hall(e)
		var S := MiteArt.saucer(e.g); k.art2 = S; MiteArt.face(S.mite, "angry")
		_set_form(e, "saucer"); e.pos = c + Vector3(0, 1.0, 0); k.v = Vector3(0, 2.5, 0); k.mode = "rise"; k.t = 0.0; k.p2_due = false
		var how := ("제트백팩으로 어느 쪽으로든 날 수 있습니다" if (R.player != null and R.player.jet_on) else ("제트백팩 · 점프를 두 번 누르면 어느 쪽으로든 날 수 있습니다" if Meta.has("jet") else Player.zg_hint()))   # (1.57.0)
		R.game.say_banner("응애 · 2페이즈", "레이저 라이플을 든 응애 · 무중력에서 싸웁니다 · " + how, 3.4)   # (one line of 13 px, not cut: a phone lying down is 740 px wide or so)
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
	(A.body as Node3D).visible = false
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
	for o in R.en.list.duplicate():   # (a copy walked: the young taken off the list as it went skipped every other one, and two of five lived on in the zero-g, 1.76.1, the review's D-1)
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
	if k.mode == "laser": k.burst = minf(float(k.get("burst", 0.0)), 0.6)   # (steadier as it aims)
	if k.mode == "rise":   # up out of the wreck, nothing getting through yet
		acc = Vector3(0, 3.0, 0) if e.pos.y < maxf(Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, 2.0) + 9.0, 7.0) else Vector3.ZERO
		if float(k.t) >= float(FLY.rise): k.mode = "fly"; k.cd = 1.2; k.burst = 0.0; k.coast = 0.0; k.last = ""; k.next = "laser"
	elif k.mode == "break": _break(e, dt); return
	else:
		k.burst = float(k.get("burst", 0.0)) - dt
		if float(k.burst) <= 0.0:
			k.coast = float(k.get("coast", 0.0)) - dt
			if float(k.coast) <= 0.0 and not R.led(e): k.goal = _fly_goal(e); k.burst = rnd(0.5, 1.0); k.coast = rnd(0.6, 1.4); Snd.play("mite_jet", 0.7, e.pos); R.tell(e, "goal", [k.goal, k.burst])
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
	# it leans into its push, its nose tipped at you above or below it (1.102.0: its rifle), and turns to face you
	var la := Basis(Vector3.UP, -e.yaw) * acc / float(FLY.thrust); var dip := clampf(atan2(e.pos.y - R.player.pos.y, dist) * 0.85, -DIP, DIP)
	g.rotation.x = lerpf(g.rotation.x, clampf(clampf(la.z * 0.35, -0.4, 0.4) + dip, -1.0, 1.0), 1.0 - exp(-dt * 4.0)); g.rotation.z = lerpf(g.rotation.z, clampf(-la.x * 0.35, -0.4, 0.4), 1.0 - exp(-dt * 4.0))
	g.position.y = sin(float(k.spin) * 2.2) * 0.12
	if k.mode != "dash": R._turn(e, face_yaw, 2.6, dt)
	var y_to := atan2(R.player.pos.y + 1.4 - e.pos.y, dist); (M.g as Node3D).rotation.x = clampf(-y_to * 0.2, -0.2, 0.2)
	if not k.has("parts0"): k.parts0 = e.parts.map(func(p: Dictionary) -> Vector3: return p.o)
	for i in e.parts.size(): e.parts[i].o = g.transform * (k.parts0[i] as Vector3)   # (what your shots strike leans with it, 1.102.0: its dome where it is seen)
	_gun(e, dt)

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
	if Phys.collide_at(q.x, q.y - WIDE.y, q.z, WIDE.x, WIDE.y * 2.0) != null: return false   # (nor in the cargo on the walkway, 1.102.0)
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
	e.k.v = _off_boxes(e, v)

const WIDE := Vector2(3.3, 1.0)   # how wide the saucer is to what stands in the hall, and how much of it is over and under its middle
## ...and off whatever else stands in the hall (1.102.0: the cargo on the walkway and the pit's steps; until then it flew
## through them, and fired its stars out of the middle of a stack): out of the side it is least far in, or up over it; what of
## its speed went into it turned back softly
func _off_boxes(e: Enemies.Foe, v: Vector3) -> Vector3:
	var H: Array = Ship.ROOMS[2]
	for n in 3:
		if Phys.collide_at(e.pos.x, e.pos.y - WIDE.y, e.pos.z, WIDE.x, WIDE.y * 2.0) == null: break
		var most := 0.01; var push := Vector3.ZERO
		for b: Phys.Box in Phys.query_near(e.pos.x - WIDE.x, e.pos.z - WIDE.x, e.pos.x + WIDE.x, e.pos.z + WIDE.x):
			if e.pos.y + WIDE.y <= b.miny or e.pos.y - WIDE.y >= b.maxy: continue
			var dx := e.pos.x - clampf(e.pos.x, b.minx, b.maxx); var dz := e.pos.z - clampf(e.pos.z, b.minz, b.maxz); var l := Vector2(dx, dz).length(); var out := Vector3.ZERO; var deep := WIDE.x - l
			if deep <= 0.0: continue
			if l > 1e-4: out = Vector3(dx, 0, dz) / l * deep
			else:   # (its middle over the box: to the nearest of its sides that has room for it before the hall's wall)
				deep = INF
				for q: Vector3 in [Vector3(b.minx - WIDE.x - e.pos.x, 0, 0), Vector3(b.maxx + WIDE.x - e.pos.x, 0, 0), Vector3(0, 0, b.minz - WIDE.x - e.pos.z), Vector3(0, 0, b.maxz + WIDE.x - e.pos.z)]:
					var to := e.pos + q
					if q.length() < deep and to.x > H[0] + WIDE.x and to.x < H[2] - WIDE.x and to.z > H[1] + WIDE.x and to.z < H[3] - WIDE.x: deep = q.length(); out = q
			var up := b.maxy + WIDE.y - e.pos.y
			if up < deep: deep = up; out = Vector3(0, up, 0)
			if deep > most and deep < INF: most = deep; push = out
		if push == Vector3.ZERO: break
		e.pos += push; var pn := push.normalized(); var into := v.dot(pn)
		if into < 0.0: v -= pn * into * 1.5
	return v

## its attacks: big spirals of stars (1.57.0; stars of stars before), a turning spray of them, or a dash into you
func _attack(e: Enemies.Foe, dt: float, dist: float) -> void:
	var k := e.k; var M: Dictionary = k.art2.mite
	match str(k.mode):
		"stars":
			while int(k.waves) < int(STAR.waves) and float(k.t) >= int(k.waves) * float(STAR.gap): _star_wave(e, int(k.waves)); k.waves = int(k.waves) + 1
			if float(k.t) >= int(STAR.waves) * float(STAR.gap) + 0.5: k.mode = "fly"; k.cd = rnd(FLY.cd[0], FLY.cd[1])
		"spiral":
			k.emit = float(k.emit) - dt
			while float(k.emit) <= 0.0 and float(k.t) < float(SPRAY.t): k.emit = float(k.emit) + float(SPRAY.every); _spiral(e, float(k.t))
			if float(k.t) >= 3.0: k.mode = "fly"; k.cd = rnd(FLY.cd[0], FLY.cd[1])
		"laser":   # (its bolts: _gun)
			MiteArt.face(M, "angry")
			if float(k.t) >= bolt_time(int(LASER.bursts) * int(LASER.shots) - 1) + float(LASER.rest): k.mode = "fly"; k.cd = rnd(FLY.cd[0], FLY.cd[1])
		"windup":
			MiteArt.face(M, "angry")
			if float(k.t) >= 0.8 + (0.7 if R.led(e) else 0.0): _dash(e, (R.player.pos + Vector3(0, 1.0, 0) - e.pos).normalized())   # (협동: told, or if that word does not come, so)
		"dash":
			if not k.hit and R.en.crew != null: R.en.crew.meets(e.pos, 3.6)   # (협동: you in its way to a friend: you it strikes)
			var P = R.player
			if not k.hit and e.pos.distance_to(P.pos + Vector3(0, 0.9, 0)) < 3.6:
				k.hit = true; var push: Vector3 = ((P.pos + Vector3(0, 0.9, 0)) - e.pos).normalized()
				if not P.slip(e.pos): P.hurt(float(FLY.bump), e.pos, "body", true); P.vel += push * 9.0; P.shake = maxf(P.shake, 0.5); Snd.play("mite_bump", 1.0, e.pos)
			if float(k.t) >= float(FLY.dash_t): k.mode = "fly"; k.cd = rnd(FLY.cd[0], FLY.cd[1]); k.v = (k.v as Vector3) * 0.3
		_:
			k.cd = float(k.cd) - dt
			if float(k.cd) <= 0.0 and e.los and not R.led(e):
				var opts: Array = ["stars", "spiral", "dash", "laser"].filter(func(s): return s != k.last); var s: String = opts[randi() % opts.size()]
				if k.has("next"): s = k.next   # (just risen: its rifle first, for you to see what it holds)
				_strike_at(e, s)
func _strike_at(e: Enemies.Foe, s: String) -> void:
	var k := e.k; k.erase("next"); k.last = s; k.mode = "windup" if s == "dash" else s; k.t = 0.0; k.waves = 0; k.emit = 0.0; k.n = 0
	if s == "laser": Snd.play("mite_laser", 1.0, e.pos, true)
	elif s != "dash": Snd.play("mite_charge", 0.8, e.pos)
	if not R.led(e): R.tell(e, "at", [s])
func _dash(e: Enemies.Foe, aim: Vector3) -> void:
	var k := e.k; k.mode = "dash"; k.t = 0.0; k.v = aim * float(FLY.dash); k.hit = false
	Snd.play("mite_dash", 1.0, e.pos)
	if not R.led(e): R.tell(e, "dash", [aim])

## 협동 (after 1.112.0): what the copy that keeps it says it is at now, begun here as well (CrewShip)
func told(e: Enemies.Foe, what: String, l: Array) -> void:
	var k := e.k
	if not k.has("mode"): update(e, 0.0, 99.0, Vector2.ZERO, e.yaw)
	match what:
		"due", "smash":
			if str(k.form) != "robot" or str(k.mode) in ["smash", "blowup"]: return
			k.p2_due = true; e.hp = minf(e.hp, e.max_hp * SPLIT)
			if what == "smash": _start_smash(e)
		"babies", "spikes", "stomp":
			if str(k.form) != "robot" or str(k.mode) in ["smash", "blowup"]: return
			_start(e, what, int(l[0])); _shot = int(l[1])
			for i: int in l[2]: k.slam[i] = l[2][i]
		"goal", "at", "dash":
			_risen(e)
			if str(k.form) != "saucer" or str(k.mode) == "break": return
			match what:
				"goal": k.goal = l[0]; k.burst = l[1]; k.coast = 1.0; Snd.play("mite_jet", 0.7, e.pos)
				"at": _strike_at(e, str(l[0]))
				"dash": _dash(e, l[0])
		"break":
			_risen(e)
			if str(k.form) == "saucer" and str(k.mode) != "break": e.hp = 1.0; _start_break(e)
		"answer": k.said = bool(l[0])
## a spike a friend has shot down
func lost_spike(no: int) -> void:
	for i in spikes.size():
		if int(spikes[i].get("no", -1)) == no: _spike_down(spikes[i].p); spikes.remove_at(i); return
## (a copy that has fallen behind: its robot goes up now, and its saucer is out)
func _risen(e: Enemies.Foe) -> void:
	var k := e.k
	if str(k.form) != "robot": return
	if str(k.mode) != "blowup": k.mode = "blowup"; k.boom_n = 9
	k.t = 1.3; _blowup(e, 0.0)

## when its j-th bolt (from 0) leaves, from the start of its attack
static func bolt_time(j: int) -> float:
	var n := int(LASER.shots); return float(LASER.aim) + (j / n) * (n * float(LASER.every) + float(LASER.gap)) + (j % n) * float(LASER.every)
## its rifle this frame: pointed at you as far as it turns, what it points at coming after you; in its attack the pointer's beam
## out to where it falls, then the bolts as they are due
func _gun(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var S: Dictionary = k.art2; var you: Vector3 = R.player.pos + Vector3(0, 1.0, 0); var on: bool = k.mode == "laser"
	if not k.has("aim"): k.aim = you; k.since = 9.0; k.kick = 0.0
	k.aim = (k.aim as Vector3).lerp(you, 1.0 - exp(-dt / float(LASER.lag))); k.since = float(k.since) + dt; k.kick = maxf(0.0, float(k.kick) - dt * 9.0)
	var body := Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (S.g as Node3D).transform   # (where it is drawn this frame)
	var d: Vector3 = body.affine_inverse() * (k.aim as Vector3) - MiteArt.GUN_AT - Vector3(0, LaserArt.BORE_Y * MiteArt.GUN_K, 0)
	MiteArt.hold(S, atan2(d.x, d.z), atan2(d.y, Vector2(d.x, d.z).length()), float(k.kick), float(k.since), 30.0 - 2.0 * int(k.n) if on else 30.0)
	if not on: return
	var gun := body * (S.rifle as Node3D).transform; var mz := gun * LaserArt.EXIT; var way := -gun.basis.z.normalized(); var want := ((k.aim as Vector3) - mz).normalized()
	way = way.slerp(want, minf(1.0, 0.05 / maxf(way.angle_to(want), 1e-4)))   # (at what it points at, unless that is past how far it turns)
	while int(k.n) < int(LASER.bursts) * int(LASER.shots) and float(k.t) >= bolt_time(int(k.n)): k.n = int(k.n) + 1; _bolt(e, mz, way)
	if R.fx == null: return
	var t := float(k.t); var u := minf(1.0, t / float(LASER.aim)); var at := gun * LaserArt.BEAM_AT; var end := _light(mz, way); var on_you := lit_you
	var eye: Vector3 = R.en.cam.global_position if R.en.cam != null else you; var blink := 1.0 if u < 0.6 or u >= 1.0 or fmod(t, 0.09) < 0.055 or bool(Store.settings.get("flashLess", false)) else 0.35   # (blinking just before it fires; 번쩍임 줄이기: only brightening)
	var ray := end - at
	if Phys.raycast_static(at, ray.normalized(), ray.length() - 0.02): end = at + ray.normalized() * Phys.rh_t; on_you = false   # (it leaves the rifle a little to a side of the barrel: a corner may stand in its way alone)
	R.fx.aim_beam(at, end, (0.35 + 0.65 * u) * blink, 1.0 - smoothstep(0.02, 0.12, way.angle_to(eye - at)), on_you)
var lit_n := Vector3.ZERO; var lit_you := false   # (_light: the way out of what of the hall it falls on, or whether it falls on you)
## how far the rifle's light goes from o along d: to what of the hall stands in its way, or to you before it
func _light(o: Vector3, d: Vector3) -> Vector3:
	var t := float(LASER.reach); lit_n = Vector3.ZERO; lit_you = false
	if Phys.raycast_static(o, d, t): t = Phys.rh_t; lit_n = Phys.rh_n
	var P: Vector3 = R.en.body().pos; var h := Enemies.ray_capsule(o, d, P + Vector3(0, 0.2, 0), P + Vector3(0, Player.HEIGHT, 0), Player.R + float(LASER.r))   # (light falls on whoever stands there, seen or not: 바람걸음, 1.107.0)
	if h >= 0.0 and h < t: t = h; lit_n = Vector3.ZERO; lit_you = true
	if R.en.crew != null and R.en.crew.turned:   # (협동: or on the friend it is meant for)
		var Q: Vector3 = R.player.pos; h = Enemies.ray_capsule(o, d, Q + Vector3(0, 0.2, 0), Q + Vector3(0, Player.HEIGHT, 0), Player.R + float(LASER.r))
		if h >= 0.0 and h < t: t = h; lit_n = Vector3.ZERO; lit_you = false
	return o + d * t
## one bolt: out of its rifle; and on its way (from mz along d: the muzzle, or where 시간정지 held it): it hurts you, or burns where it falls on the hall
func _bolt(e: Enemies.Foe, mz: Vector3, way: Vector3) -> void:
	var k := e.k; k.since = 0.0; k.kick = 1.0; Snd.play("shot_laser", 0.8, mz)
	var d := (way + Vector3(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)) * float(LASER.spread)).normalized()
	if R.en.whisper != null and R.en.whisper.halts(): R.en.whisper.hang(e, mz, d); return   # (it stands before the muzzle till time goes on, 1.107.0)
	go(e, mz, d)
func go(e: Enemies.Foe, mz: Vector3, d: Vector3) -> void:
	var P: Player = R.en.body(); var at := _light(mz, d); var hit := lit_you
	if hit and P.slip(mz):   # (slipped: it goes on past you)
		hit = false; lit_n = Vector3.ZERO; at = mz + d * float(LASER.reach)
		if Phys.raycast_static(mz, d, float(LASER.reach)): at = mz + d * Phys.rh_t; lit_n = Phys.rh_n
	if hit and R.en.whisper != null and R.en.whisper.balled():   # (악마의 속삭임: it goes back from the ball round you, 1.107.0)
		at = R.en.whisper.ray(e, mz, at, float(LASER.dmg))
		if R.fx != null: R.fx.laser_bolt(mz, at, false, true)
		return
	if hit: P.hurt(float(LASER.dmg), mz, "body", true)
	if hit or lit_n != Vector3.ZERO: Snd.play("laser_hit", 0.8 if hit else 0.4, at)
	if R.fx == null: return
	R.fx.laser_bolt(mz, at, false, hit)
	if lit_n != Vector3.ZERO: R.fx.burn(at, lit_n, true, true)   # (nothing burns, sparks or shines where one finds you: half a metre from your eyes it hid the hall)

## the star barrage (1.57.0, the owner's: a big spiral; until then a star of 60 stars, its five arms and outline, 0.3 wide): a flat
## spiral of stars aimed at you, its arms wound a turn and a quarter from its middle out to a rim twice as wide as the star's was,
## all coming on at the stars' speed and spreading as they come, and the whole of it turning slowly about its middle as it flies,
## its arms seeming to flow outward (the way out: between two arms, moving with them); each wave turned a sixth further
const SPIRAL := {"arms": 3, "per": 22, "turns": 1.25, "spread": 0.62, "swirl": 0.6}
func _star_wave(e: Enemies.Foe, i: int) -> void:
	var P = R.player; var at: Vector3 = P.pos + Vector3(0, 1.1, 0) + P.vel * 0.25; var f: Vector3 = (at - e.pos).normalized()
	var right: Vector3 = f.cross(Vector3.UP).normalized() if absf(f.y) < 0.98 else Vector3.RIGHT; var up: Vector3 = right.cross(f).normalized()
	var turn := i * TAU / 6.0; var col: Color = [Color(1.0, 0.92, 0.35), Color(1.0, 0.55, 0.85), Color(0.5, 0.95, 1.0)][i % 3]
	var n := int(SPIRAL.arms); var per := int(SPIRAL.per); var o := _mouth(e, f)
	for a in n:
		for s in per:
			var rr := (float(s) + 1.0) / float(per); var ang := turn + a * TAU / n + rr * float(SPIRAL.turns) * TAU   # (out along its arm)
			# (all at the same speed along the way to you, the rim's faster across it: a flat disc that grows as it comes; turned
			# about the way to you, a positive turn takes `up` towards `right`, against the arms' winding: they seem to flow out)
			_star(o, (f + (right * cos(ang) + up * sin(ang)) * rr * float(SPIRAL.spread)) * float(STAR.speed), col, f, float(SPIRAL.swirl))
	Snd.play("mite_stars", 1.0, e.pos)
## the spiral: five streams turning about the way to you
func _spiral(e: Enemies.Foe, t: float) -> void:
	var P = R.player; var f: Vector3 = (P.pos + Vector3(0, 1.1, 0) - e.pos).normalized()
	var right: Vector3 = f.cross(Vector3.UP).normalized() if absf(f.y) < 0.98 else Vector3.RIGHT; var up: Vector3 = right.cross(f).normalized()
	var o := _mouth(e, f)
	for a in int(SPRAY.arms):
		var ang := t * 2.3 + a * TAU / float(SPRAY.arms); var cone := 0.42
		_star(o, (f + (right * cos(ang) + up * sin(ang)) * cone).normalized() * float(STAR.speed) * float(SPRAY.slow), Color(1.0, 0.85, 0.4) if a % 2 else Color(1.0, 0.6, 0.9))
	if int(t / float(SPRAY.every)) % 4 == 0: Snd.play("mite_star", 0.7, e.pos)
## a star bullet from p at v; one of a big spiral (1.57.0) turns at w rad/s about the line from p along ax, with the rest of its wave
func _star(p: Vector3, v: Vector3, c: Color, ax := Vector3.ZERO, w := 0.0) -> void:
	if stars.size() >= int(STAR.max): return
	var t := {"p": p, "v": v, "life": float(STAR.life), "c": c}
	if w != 0.0: t.merge({"o": p, "ax": ax, "w": w})
	stars.push_back(t)

# ---- a star and the hall (1.102.0, the owner's: "별 공격이 벽을 통과하지못하게 해") ----
# Until then only the place a star came to each frame was looked at, and you before the walls: at 20 frames a second it went up to a
# metre into a wall, there hit you on its other side, now and then came out behind a thin one; and at any frame rate it went out
# unseen inside the wall, as if it flew on through. Now its whole way from the last frame's place is looked along: it stops on the
# face of what it meets and bursts there, seen and heard, and what hits you has nothing between it and you.
const STAR_NOSE := 0.25   # its bright middle goes this far ahead of its place: it bursts as that touches
const STAR_SIDE := 0.15   # ...and this far to its sides
const STAR_OFF := 0.05    # its burst, off the face it struck
const SPLAT_T := 0.3     # how long the burst is seen: a star spreading flat on the wall, going out
const SPLATS := 90        # ...how many at once (the oldest go)
var splats: Array = []    # the bursts on the walls: [at, the way out of the wall, colour, how old, how it is turned]
var struck_at := Vector3.ZERO; var struck_n := Vector3.UP; var struck_p := Vector3.ZERO   # (_strikes: where on its face, the way out of what it struck, and the star's own last place, clear of it)
var _pop_t := 0           # (the last burst's sound, ms: a wave of them crackles, no more)
## whether a star on its way from a to b meets something of the hall (struck_at, struck_n). The cheap question first, for the
## hundreds of them in the air: is any box near its way at all; only then the ray along it
func _strikes(a: Vector3, b: Vector3) -> bool:
	var hx := absf(b.x - a.x) * 0.5; var hy := absf(b.y - a.y) * 0.5 + STAR_NOSE; var hz := absf(b.z - a.z) * 0.5; var m := (a + b) * 0.5
	if m.y - hy > Phys.floor_y(b.x, b.z) and Phys.collide_at(m.x, m.y - hy, m.z, maxf(hx, hz) + STAR_NOSE, hy * 2.0) == null: return false
	var d := b - a; var l := d.length(); d = d / l if l > 1e-5 else Vector3.DOWN
	if Phys.raycast_static(a, d, l + STAR_NOSE):
		struck_at = a + d * Phys.rh_t; struck_n = Phys.rh_n if Phys.rh_n != Vector3.ZERO else -d   # (no face: it was born inside something)
		struck_p = struck_at + struck_n * STAR_OFF; return true
	var side := Phys.collide_at(b.x, b.y - STAR_SIDE, b.z, STAR_SIDE, STAR_SIDE * 2.0)   # (nothing ahead: along a wall, brushing it?)
	if side == null: return false
	struck_at = Vector3(clampf(b.x, side.minx, side.maxx), clampf(b.y, side.miny, side.maxy), clampf(b.z, side.minz, side.maxz))
	var out := b - struck_at; struck_n = out.normalized() if out.length_squared() > 1e-8 else -d
	struck_p = b; return true
## whether a star at p touches you, with nothing of the hall between the two
func _star_at_you(p: Vector3) -> bool:
	var P = R.player; var c := Vector3(P.pos.x, clampf(p.y, P.pos.y + 0.2, P.pos.y + Player.HEIGHT), P.pos.z)
	return p.distance_to(c) < float(STAR.r) + Player.R and Phys.line_of_sight(p, c)
## a star bursts on what it struck: it spreads on its face and goes out, sparks thrown off it, a small pop
func _star_burst(at: Vector3, n: Vector3, c: Color) -> void:
	if splats.size() >= SPLATS: splats.pop_front()
	splats.push_back([at + n * STAR_OFF, n, c, 0.0, at.x * 3.1 + at.y * 5.3 + at.z * 4.7])
	if R.fx: R.fx.sparks(at + n * 0.12, 3, [c.r, c.g, c.b], 2.0)
	var now := Time.get_ticks_msec()
	if now - _pop_t >= 70: _pop_t = now; Snd.play("mite_star_wall", 0.6, at, true)
## where its stars leave it: 3.4 m ahead on the way to you, or this side of whatever of the hall is nearer
func _mouth(e: Enemies.Foe, f: Vector3) -> Vector3:
	return e.pos + f * (maxf(0.0, Phys.rh_t - STAR_NOSE) if Phys.raycast_static(e.pos, f, 3.4 + STAR_NOSE) else 3.4)

# ---------------- the end ----------------
## its health gone: the saucer sputters, its dome flies off, and the mite comes out
func _start_break(e: Enemies.Foe) -> void:
	if R.en.crew != null and R.en.crew.own != null: R.en.crew.own.say(["break", e.nid]); (R.en.crew.own as CrewShip).broken(e)   # (협동: whoever's shot it was)
	var k := e.k; k.mode = "break"; k.t = 0.0; stars.clear(); Snd.play("mite_sputter", 1.0, e.pos)
	if k.has("art2"): LaserArt.pose(k.art2.rifle, -1.0, 0.0, 30.0, 9.0)   # (its rifle silent, no flash left on it)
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
		var L: Node3D = S.rifle; var lx := L.global_transform; g.remove_child(L); G.add_child(L); L.global_transform = lx; float_off(L, Vector3(rnd(-1, 1), 1.4, rnd(-1, 1)), 0.8); k.gun = L; g.remove_child(S.joint); gl.add_child(S.joint)   # (its rifle out of its hand, 1.102.0; the joint goes with the glass)
		var gx := gl.global_transform; gl.get_parent().remove_child(gl); G.add_child(gl); gl.global_transform = gx; float_off(gl, Vector3(rnd(-2, 2), 4.0, rnd(-2, 2)), 1.7)
		mg.get_parent().remove_child(mg); e.g.add_child(mg); mg.transform = Transform3D.IDENTITY; mg.scale = Vector3.ONE * 0.62
		k.art3 = M; MiteArt.let_go(M); MiteArt.face(M, "beg"); _set_form(e, "mite"); e.pos = at; k.mode = "beg"; k.t = 0.0; k.from = at
		Snd.play("mite_beg", 1.0, at)

## the bare mite: up to you, begging; then the question. After it: thanking you and to your side (1.77.0), or gone
func _bare(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var M: Dictionary = k.art3; var mg: Node3D = M.g; var P = R.player
	var eye: Vector3 = P.pos + Vector3(0, Player.EYE, 0); var fwd := Vector3(-sin(P.yaw) * cos(P.pitch), sin(P.pitch), -cos(P.yaw) * cos(P.pitch))
	mg.scale = Vector3.ONE * lerpf(0.62, 1.0, minf(1.0, float(k.t) / 1.0)) if k.mode == "beg" else mg.scale
	match str(k.mode):
		"beg", "ask":
			var want := eye + Vector3(fwd.x, 0, fwd.z).normalized() * 2.7 + Vector3(0, -0.75, 0)
			e.pos = (k.from as Vector3).lerp(want, _ease(minf(1.0, float(k.t) / 1.6))) + Vector3(0, sin(float(k.spin) * 2.0) * 0.06, 0)
			e.yaw = atan2(eye.x - e.pos.x, eye.z - e.pos.z); MiteArt.move(M, float(k.spin), "beg")
			if k.has("said"): var y: bool = k.said; k.erase("said"); answer(e, y); return   # (협동: the host's answer)
			if k.mode == "beg" and float(k.t) >= BEG_T: k.mode = "ask"; R.game.ask_mite(e)   # (...it is he who is asked)
		"thanks":   # spared: it brightens, waves, and comes to your side (1.77.0, the owner's: your friend from now on; until then it got away through a hatch)
			MiteArt.move(M, float(k.spin), "wave"); e.pos += Vector3(0, sin(float(k.spin) * 5.0) * 0.004, 0)
			if float(k.t) >= 1.4: k.mode = "join"; k.t = 0.0; k.from = e.pos; Snd.play("mite_yay", 1.0, e.pos); _call_gun(k)
		"join":   # to its place on your right (MitePal.spot), shrinking to a friend's size as it comes, cheering; there MitePal takes over
			var want: Vector3 = MitePal.spot(R.en.cam, P) - Vector3(0, MitePal.MID * MitePal.SCALE, 0); var u := _ease(minf(1.0, float(k.t) / JOIN_T))
			e.pos = (k.from as Vector3).lerp(want, u); mg.scale = Vector3.ONE * lerpf(1.0, MitePal.SCALE, u)
			e.yaw = lerp_angle(e.yaw, atan2(eye.x - e.pos.x, eye.z - e.pos.z), minf(1.0, dt * 6.0)); MiteArt.move(M, float(k.spin), "cheer")
			if k.has("gun_from"):   # (its rifle comes to where MitePal holds it, 1.102.0)
				var sc := mg.scale.x; var home := Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * Transform3D(Basis(Vector3.UP, PI) * (MitePal.RIFLE_K * sc), MitePal.GRIP * sc)
				(k.gun as Node3D).global_transform = (k.gun_from as Transform3D).interpolate_with(home, u)
				if u >= 1.0: (k.gun as Node3D).queue_free(); k.erase("gun_from")
			if u >= 1.0:
				mg.visible = false; ending = "spared"; end_t = 0.0
				if Coop.host_only(): R.game.pal_join(e.pos + Vector3(0, MitePal.MID * MitePal.SCALE, 0), e.yaw)   # (협동: it is the host's alone)
				R.en.vanish(e)
		"poof":   # finished: it cries a moment, then is gone in a puff of sparkles
			MiteArt.move(M, float(k.spin), "")
			if float(k.t) >= 0.9:
				if R.fx: R.fx.sparks(e.pos + Vector3(0, 0.5, 0), 40, [1.0, 0.85, 0.95], 5.0); R.fx.puff(e.pos + Vector3(0, 0.5, 0), 4, 0.8, 0.8)
				Snd.play("mite_poof", 1.0, e.pos); mg.visible = false; ending = "killed"; end_t = 0.0; _call_gun(k)
				if k.has("gun_from"):   # (and the rifle that floated off: it lies in its chest now, 1.102.0)
					if R.fx: R.fx.sparks((k.gun as Node3D).global_position, 12, [1.0, 0.85, 0.95], 3.0)
					(k.gun as Node3D).queue_free(); k.erase("gun_from")
				e.k.poof = true; R.en.kill(e, false, null)
static func _ease(t: float) -> float: return t * t * (3.0 - 2.0 * t)
## the rifle that floated off as its saucer broke, no longer left to float (1.102.0)
func _call_gun(k: Dictionary) -> void:
	if not is_instance_valid(k.get("gun")): return
	floaters = floaters.filter(func(f: Dictionary) -> bool: return f.n != k.gun); k.gun_from = (k.gun as Node3D).global_transform
const JOIN_T := 1.1   # (spared: how long it takes to come to your side)

## the answer to the question (Game.mite_answer): let it go, or finish it
func answer(e: Enemies.Foe, spare: bool) -> void:
	var k := e.k; var M: Dictionary = k.art3; k.t = 0.0
	if not Store.away: Store.save.mite = "spared" if spare else "killed"; Store.persist()   # (협동: the host's game, and his word: told)
	if R.en.crew != null and R.en.crew.host: R.tell(e, "answer", [spare])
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
		e.vy -= 18.0 * dt; e.pos.y += e.vy * dt; var gy := Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, e.R)   # (as wide as it is: beside one of the pit's steps it came down with its side in it, and the next move had it at the far end of the hall: after 1.112.0)
		if e.pos.y <= gy: e.pos.y = gy; e.bs = "run"; Snd.play("metal", 0.5, e.pos)
		return
	var d: Vector2 = R._dir(e, dist, to, 14.0); var sp: float = BABIES.speed * (0.25 if dist < float(BABIES.reach) else 1.0)
	R.en._ground_move(e, d.x * sp, d.y * sp, dt); R._turn(e, atan2(to.x, to.y) if dist < 6.0 else atan2(d.x, d.y), 9.0, dt)
	e.walk += dt * sp * 3.0
	for i in (B.legs as Array).size(): (B.legs[i] as Node3D).rotation.z = sin(e.walk + i * 1.3) * 0.35
	(B.body as Node3D).position.y = 0.42 + absf(sin(e.walk * 2.0)) * 0.04
	k.bite = float(k.bite) - dt
	if dist < float(BABIES.reach) and absf(R.player.pos.y - e.pos.y) < 1.4 and float(k.bite) <= 0.0:
		k.bite = float(BABIES.every)
		if not R.player.slip(e.pos): R.player.hurt(float(BABIES.bite) * e.dmg_mul, e.pos, "body", true); Snd.play("mite_bite", 1.0, e.pos)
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
	var target: Vector3 = P.pos + Vector3(0, 1.0, 0) if P != null else Vector3.ZERO; var crew: Crew = R.en.crew; var halt: Whisper = R.en.whisper if R.en.whisper != null and R.en.whisper.halts() else null
	for i in range(spikes.size() - 1, -1, -1):
		var s: Dictionary = spikes[i]
		if crew != null: target = crew.one(int(s.who)).pos + Vector3(0, 1.0, 0)   # (협동: after whom it was shot at)
		if halt != null: s.p = halt.still(s, s.p, s.v, dt); continue   # (시간정지, 1.107.0)
		s.life = float(s.life) - dt; s.hold = float(s.hold) - dt
		var p: Vector3 = s.p; var v: Vector3 = s.v
		if float(s.hold) > 0.0: v = v.lerp(v.normalized() * float(SPIKE.speed), 1.0 - exp(-dt * 2.0))
		else:
			s.see_t = float(s.see_t) - dt
			if float(s.see_t) <= 0.0: s.see_t = 0.15; s.sees = not (R.en.unseen() and (crew == null or int(s.who) == crew.me)) and Phys.line_of_sight(p, target)
			var sp := maxf(v.length(), float(SPIKE.speed)); var vn := v / maxf(v.length(), 0.001)
			if s.sees:
				var want := (target - p).normalized(); var ang := vn.angle_to(want); var mx := float(SPIKE.turn) * dt
				if ang > 1e-4: vn = vn.slerp(want, minf(1.0, mx / ang))
			v = vn * sp
		s.v = v; var step := v.length() * dt; var vd := v / maxf(v.length(), 0.001)
		var hit := Phys.raycast_static(p, vd, step); p += vd * (Phys.rh_t if hit else step); s.p = p
		if hit or p.distance_to(target) < 1.1 or float(s.life) <= 0.0: _spike_burst(p); spikes.remove_at(i); continue
		if R.fx and randf() < dt * 25.0: R.fx.glow(p - vd * 1.2, Vector3.ZERO, 0.3, 0.35, 0.08, Color(1, 0.45, 0.2, 0.85))
	# the stars: what of the hall stands in a star's way this step is looked for first, then you (_strikes, _star_at_you)
	var near := float(STAR.r) + Player.R; var px: float = P.pos.x if P != null else INF; var pz: float = P.pos.z if P != null else INF
	for i in range(stars.size() - 1, -1, -1):
		var t: Dictionary = stars[i]; var p1: Vector3 = t.p; var p2 := p1
		if halt != null: t.p = halt.still(t, p1, t.v, dt); continue
		t.life = float(t.life) - dt
		if t.has("w"):   # (a big spiral's: its whole wave turning about its middle line as it comes, 1.57.0)
			var q := Quaternion(t.ax as Vector3, float(t.w) * dt); p2 = (t.o as Vector3) + q * (p1 - (t.o as Vector3)); t.v = q * (t.v as Vector3)
		p2 += (t.v as Vector3) * dt
		var struck := _strikes(p1, p2)
		if struck: p2 = struck_p
		t.p = p2
		if absf(p2.x - px) < near and absf(p2.z - pz) < near and not t.has("past") and _star_at_you(p2):
			if P.slip(p2): t["past"] = true   # (slipped: it goes on past you)
			else: P.hurt(float(STAR.dmg), p2, "body", true); stars.remove_at(i); Snd.play("mite_star_hit", 0.8, p2); continue
		if struck: _star_burst(struck_at, struck_n, t.c); stars.remove_at(i)
		elif float(t.life) <= 0.0: stars.remove_at(i)
	for i in range(splats.size() - 1, -1, -1):
		var b: Array = splats[i]; b[3] = float(b[3]) + dt
		if float(b[3]) >= SPLAT_T: splats.remove_at(i)
	_rings(dt)
	_floaters(dt)
	_draw_spikes(); _draw_stars()
	# after the answer: the gravity back, and the stage won
	if ending != "":
		end_t += dt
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
	if down: _gone(best); _draw_spikes()
	return o + d * bt
## a blast of yours (a grenade, a rocket) takes the spikes near it down with it
func blast_spikes(c: Vector3, r: float) -> void:
	for i in range(spikes.size() - 1, -1, -1):
		var p: Vector3 = spikes[i].p
		if p.distance_to(c) < r + 0.6: _gone(i)
	_draw_spikes()
func _gone(i: int) -> void:   # (협동: down on every copy)
	var s: Dictionary = spikes[i]; _spike_down(s.p); spikes.remove_at(i)
	if R.en.crew != null and R.en.crew.own != null: R.en.crew.own.say(["down", 0, s.no])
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
	if stars.is_empty() and splats.is_empty() and _star_mm == null: return
	if _star_mm == null or not is_instance_valid(_star_mm):
		_star_mm = MultiMeshInstance3D.new(); _star_mm.material_override = MiteArt.star_mat(); _star_mm.custom_aabb = AABB(Vector3(-200, -40, -300), Vector3(400, 120, 400)); _star_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; R.en.add_child(_star_mm)
		var q := QuadMesh.new(); q.size = Vector2.ONE * float(STAR.size); _star_mm.set_meta("quad", q)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = _star_mm.get_meta("quad"); mm.instance_count = stars.size() + splats.size()
	var cam: Camera3D = R.en.seer(); var cb := cam.global_basis if cam != null else Basis.IDENTITY; var spin := Time.get_ticks_msec() / 1000.0 * 4.0
	for i in stars.size():
		var t: Dictionary = stars[i]
		mm.set_instance_transform(i, Transform3D(cb * Basis(Vector3.BACK, spin + i * 0.7), t.p)); mm.set_instance_color(i, t.c)
	for i in splats.size():   # (those that burst on a wall: flat on it, spreading, going out: added light, dimmed by its colour)
		var b: Array = splats[i]; var n: Vector3 = b[1]; var u := float(b[3]) / SPLAT_T; var fade := pow(1.0 - u, 1.6) * 1.7; var c: Color = b[2]
		var face := Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.99 else Vector3.FORWARD) * Basis(Vector3.BACK, float(b[4]))
		mm.set_instance_transform(stars.size() + i, Transform3D(face.scaled(Vector3.ONE * (0.9 + 1.0 * sqrt(u))), b[0])); mm.set_instance_color(stars.size() + i, Color(c.r, c.g, c.b, minf(1.0, fade)))
	_star_mm.multimesh = mm
