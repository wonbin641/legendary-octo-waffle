class_name KsTumbler
extends KsBase
## 오뚝이 (1.90.0, the owner's guide §6.3). An egg of glossy orange lacquer, 3.2 m, with a cream face: round eyes, blushing
## cheeks, a smile, black hair and a little topknot with a gold pin; a medallion of a red plum blossom on its belly; two
## places where the paint has worn to the wood (an old, loved toy); a felt disc under it; a brass bell inside that rings at
## each end of its swing. It cannot walk: it rocks itself along, 0.9 m a bar, rolling on its round bottom (it turns about
## the middle of that bowl, RB over the floor, and rolls as far as the bowl's arc: what it leans it also travels).
## Its rule: rock it to hurt it. Its painted wood takes x0.35; its base x1.8, but only leaning past 32 degrees with the base
## turned to you. Every hit pushes it (an impulse on a spring tuned to its own rocking, one swing a bar), so shots in time with
## its swing add up (resonance) and a stream of them only leans it a few degrees. Its headbutt's warning is the opening: it
## leans back and shows you its base.

const OMEGA := TAU / WaltzClock.BAR      # its own rocking: one swing a bar
const ZETA := 0.05                       # dry: its swing x0.73 a bar
const ZETA_WET := 0.02                   # ...for WET_T after the water gun's hit: it rocks longer
const WET_T := 4.0
const ZETA_DEAD := 0.12                  # its lower half, alone, settles sooner
const KICK := 0.03                       # rad/s of swing for each point of a hit (the gun's own damage), times the lever
const RULER_KICK := 3.0                  # the 30 cm ruler pushes three times as hard
const BARE := 0.5585                     # 32 degrees: past this its base shows...
const BASE_FACE := 0.5                   # ...if turned to the shooter (within 60 degrees)
const MAX_TILT := 1.25                   # 72 degrees: no further (its shoulder meets the floor: a knock, and back)
const MAX_TV := 6.0
const RB := 1.5                          # its round bottom's radius (a bowl about (0, RB, 0))
const SEAM := 1.5                        # where its halves meet (a gold band): where it splits
const STEP_KICK := 0.3                   # each bar it rolls on, a push forward: its rocking walk (about 10 degrees)
const PARTS := [   # o: at rest; it leans with the swing every frame (turned about (0, RB, 0) and rolled: _parts)
	{"id": "head", "o": Vector3(0, 2.6, 0), "r": 0.95, "mult": 0.35, "weak": false},
	{"id": "body", "o": Vector3(0, 1.4, 0), "r": 1.45, "mult": 0.35, "weak": false},
	{"id": "base", "o": Vector3(0, 0.35, 0), "r": 1.1, "mult": 1.8, "weak": true, "off": true},
]
const BUTT := {"r": 3.5, "half": 0.8727, "back": 0.6283, "fwd": 0.7854, "dmg": 45.0, "kb": 8.0}   # 3.5 m, ±50°: back 36°, then 45°
const SLAM := {"near": 3.5, "far": 9.0, "wait": 4.0, "r": 6.0, "dmg": 25.0, "down": 1.2217}         # 4 bars at 3.5..9 m: r 6, 70°
const SLAM_AMP := [0.2094, 0.4189, 0.6981]   # its three swings before it: 12, 24, 40 degrees
const ROLL := {"dmg": 10.0, "kb": 4.0, "gap": 1.0}
const SLAM_FALL := 0.12                  # its fall starts this long before the beat, so its shoulder meets the floor on it
const HAIR := "2a1f1c"
const INSIDE := "d9c4a0"                 # the shell's inside: bare papier-mache
const WORN := "c79a63"

static var _dense_p := PackedVector2Array()

# ---------------- its shape ----------------
## its outline (radius, height) from the floor up: a bowl of radius RB (it rolls on it) under a rounded head on a soft neck
static func _outline(det: float) -> PackedVector2Array:
	var out := PackedVector2Array(); var nb := maxi(4, int(round(12.0 * det)))
	for i in nb + 1:
		var f := PI * 0.5 * float(i) / nb; out.push_back(Vector2(RB * sin(f), RB - RB * cos(f)))
	var key := [Vector3(1.5, 1.5, 0), Vector3(1.485, 1.68, 0), Vector3(1.44, 1.86, 0), Vector3(1.35, 2.03, 0), Vector3(1.2, 2.18, 0),
		Vector3(1.06, 2.31, 0), Vector3(0.985, 2.44, 0), Vector3(0.965, 2.58, 0), Vector3(0.95, 2.72, 0), Vector3(0.9, 2.86, 0),
		Vector3(0.8, 2.98, 0), Vector3(0.64, 3.08, 0), Vector3(0.42, 3.15, 0), Vector3(0.2, 3.19, 0), Vector3(0.0, 3.2, 0)]
	var sp := ArtKit.spline(key, maxi(1, int(round(3.0 * det))))
	for i in range(1, sp.size()): out.push_back(Vector2(maxf(0.0, sp[i].x), sp[i].y))
	return out
static func _dense() -> PackedVector2Array:
	if _dense_p.is_empty(): _dense_p = _outline(1.0)
	return _dense_p
## its outline at height y: [radius, the outward normal (out, up)]
static func _at(y: float) -> Array:
	var P := _dense(); var i := 1
	while i < P.size() - 1 and P[i].y < y: i += 1
	var a := P[i - 1]; var b := P[i]; var f := clampf((y - a.y) / maxf(b.y - a.y, 1e-5), 0.0, 1.0)
	var d := (b - a).normalized()
	return [lerpf(a.x, b.x, f), Vector2(d.y, -d.x)]
## a point of its skin: round the upright at angle a (PI/2 its front), at height y, `lift` out along the skin's normal
static func _on(a: float, y: float, lift := 0.0) -> Vector3:
	var q := _at(y); var r: float = q[0]; var n: Vector2 = q[1]
	return Vector3(cos(a) * (r + n.x * lift), y + n.y * lift, sin(a) * (r + n.x * lift))
static func _normal(a: float, y: float) -> Vector3:
	var n: Vector2 = _at(y)[1]; return Vector3(cos(a) * n.x, n.y, sin(a) * n.x).normalized()
## a frame on its skin (its +z the skin's normal, +y up) for a painted thing drawn flat (an eye, a cheek): pop it after
static func _skin_at(k: ArtKit, a: float, y: float, lift: float) -> void:
	k.toward(_on(a, y, lift), -_normal(a, y), Vector3.UP)
## an oval painted on its skin round (a, y): w metres across, h up, turned `rot`, lifted `lift` off it
static func _patch(k: ArtKit, a: float, y: float, w: float, h: float, lift := 0.004, rot := 0.0, n := 18) -> void:
	var m := k.sides(n); var q := maxi(2, int(round(4.0 * k.detail))); var R := maxf(float(_at(y)[0]), 0.25)
	var rings: Array = []
	for j in range(1, q + 1):
		var s := float(j) / q; var ring := PackedVector3Array()
		for i in m:
			var th := TAU * float(i) / m; var u := cos(th) * w * s; var v := sin(th) * h * s
			var uu := u * cos(rot) - v * sin(rot); var vv := u * sin(rot) + v * cos(rot)
			ring.push_back(_on(a - uu / R, y + vv, lift))
		rings.push_back(ring)
	k.grid(rings, true, true, [], PackedFloat32Array(), false, _normal(a, y))
	k.cap(rings[0], Vector3(0.0, y, 0.0))

## the shell's inside (seen once it has split): its outline again 0.07 m in, facing in, and the cut edge at the seam
static func _inside(k: ArtKit, prof: PackedVector2Array, lower: bool) -> void:
	var inn := PackedVector2Array(); var T := 0.07
	for p in prof:
		var n: Vector2 = _at(clampf(p.y, 0.001, 3.199))[1]
		inn.push_back(Vector2(maxf(0.0, p.x - n.x * T), p.y - n.y * T))
	inn.reverse()
	k.paint(INSIDE, 0.0, 0.85, ArtKit.WOOD).lathe(inn, 30)
	var rim := PackedVector2Array([Vector2(RB, SEAM), Vector2(RB - T, SEAM)]) if lower else PackedVector2Array([Vector2(RB - T, SEAM), Vector2(RB, SEAM)])
	k.paint("e2cfae", 0.0, 0.8).lathe(rim, 30)

## its top half (the seam up): the lacquer, the face, the hair and topknot, a worn place, the hollow inside
static func _upper(k: ArtKit) -> void:
	var up := PackedVector2Array()
	for p in _outline(k.detail):
		if p.y >= SEAM - 0.0001: up.push_back(p)
	k.paint(KeepsakeArt.LACQUER, 0.0, 0.16).lathe(up, 44)
	_inside(k, up, false)
	k.paint(KeepsakeArt.CREAM, 0.0, 0.34, ArtKit.SKIN); _patch(k, PI * 0.5, 2.6, 0.62, 0.36, 0.004, 0.0, 30)
	k.paint(HAIR, 0.0, 0.32, ArtKit.CLOTH); _hair(k)
	k.ball(Vector3(0.0, 3.32, 0.0), Vector3(0.2, 0.17, 0.2), 14, 8)
	k.paint(KeepsakeArt.GOLD, 0.8, 0.3); k.at(Vector3(0.0, 3.215, 0.0)); k.torus(0.15, 0.03, 16, 6); k.pop()
	k.tube(PackedVector3Array([Vector3(-0.34, 3.33, 0.03), Vector3(0.34, 3.33, 0.03)]), 0.022, 8)
	k.ball(Vector3(-0.36, 3.33, 0.03), Vector3.ONE * 0.042, 8, 5); k.ball(Vector3(0.36, 3.33, 0.03), Vector3.ONE * 0.042, 8, 5)
	for s: float in [-1.0, 1.0]:
		_skin_at(k, PI * 0.5 + s * 0.3, 2.7, 0.006); KeepsakeArt.eye(k, Vector3.ZERO, 0.085); k.pop()
		_skin_at(k, PI * 0.5 + s * 0.3, 2.86, 0.01); _brow(k, s); k.pop()
		_skin_at(k, PI * 0.5 + s * 0.52, 2.5, 0.006); KeepsakeArt.cheek(k, Vector3.ZERO, 0.12); k.pop()
	_skin_at(k, PI * 0.5, 2.58, 0.006); k.paint("eecaa8", 0.0, 0.4).ball(Vector3(0.0, 0.0, 0.02), Vector3(0.05, 0.04, 0.045), 8, 5); k.pop()
	_skin_at(k, PI * 0.5, 2.44, 0.014); KeepsakeArt.smile(k, Vector3.ZERO, 0.15, 0.07, 0.022, "a3282e"); k.pop()
	k.paint(WORN, 0.0, 0.7, ArtKit.WOOD); _patch(k, -PI * 0.5 + 0.7, 2.15, 0.16, 0.1, 0.003, 0.4, 14)
## a brow: a short arc of ink over an eye (s: which side, so the two tilt as a pair)
static func _brow(k: ArtKit, s: float) -> void:
	var pts := PackedVector3Array()
	for i in 6:
		var u := -1.0 + 2.0 * i / 5.0
		pts.push_back(Vector3(u * 0.085, 0.025 * (1.0 - u * u) + s * u * 0.012, 0.0))
	k.paint(KeepsakeArt.INK, 0.0, 0.4).tube(pts, 0.014, 6)
## its hair: a black cap from a hairline (low at the back, arched over its face) up to its crown
static func _hair(k: ArtKit) -> void:
	var m := k.sides(40); var q := maxi(3, int(round(7.0 * k.detail))); var rings: Array = []
	for j in q + 1:
		var s := float(j) / q; var ring := PackedVector3Array()
		for i in m:
			var a := TAU * float(i) / m
			var y0 := 2.66 - 0.1 * pow(maxf(0.0, -sin(a)), 2.0) + 0.33 * pow(maxf(0.0, sin(a)), 1.6)
			ring.push_back(_on(a, lerpf(y0, 3.185, s), 0.006))
		rings.push_back(ring)
	k.grid(rings, true, true)
	k.cap(rings[q], Vector3(0.0, 2.6, 0.0))

## its bottom half: the lacquer bowl, the gold band at the seam, the felt under it, the plum-blossom medallion, a worn place
static func _lower(k: ArtKit) -> void:
	var lo := PackedVector2Array()
	for p in _outline(k.detail):
		if p.y <= SEAM + 0.0001: lo.push_back(p)
	k.paint(KeepsakeArt.LACQUER, 0.0, 0.16).lathe(lo, 44)
	_inside(k, lo, true)
	k.paint(KeepsakeArt.GOLD, 0.75, 0.32); k.at(Vector3(0.0, SEAM, 0.0)); k.torus(RB + 0.012, 0.04, 48, 6); k.pop()
	var felt := PackedVector2Array()
	for i in 7:
		var f := 0.42 * float(i) / 6.0; felt.push_back(Vector2((RB + 0.004) * sin(f), RB - (RB + 0.004) * cos(f)))
	k.paint(KeepsakeArt.FELT, 0.0, 0.95, ArtKit.CLOTH).lathe(felt, 36)
	k.paint(KeepsakeArt.GOLD, 0.7, 0.35); _patch(k, PI * 0.5, 1.02, 0.4, 0.4, 0.004, 0.0, 26)
	k.paint(KeepsakeArt.CREAM, 0.0, 0.35); _patch(k, PI * 0.5, 1.02, 0.34, 0.34, 0.007, 0.0, 26)
	k.paint(KeepsakeArt.BLUSH, 0.0, 0.4)
	for i in 5:
		var th := TAU * i / 5.0 + PI * 0.5
		_patch(k, PI * 0.5 - cos(th) * 0.13 / 1.45, 1.02 + sin(th) * 0.13, 0.075, 0.1, 0.01, th - PI * 0.5, 12)
	k.paint(KeepsakeArt.GOLD, 0.7, 0.3); _patch(k, PI * 0.5, 1.02, 0.05, 0.05, 0.013, 0.0, 10)
	k.paint(WORN, 0.0, 0.7, ArtKit.WOOD); _patch(k, PI * 0.5 + 1.75, 0.72, 0.2, 0.12, 0.003, -0.3, 14)

## the brass bell that lives inside it (it rolls out when it splits)
static func _bell(k: ArtKit) -> void:
	k.paint(KeepsakeArt.BRASS, 0.9, 0.22).ball(Vector3.ZERO, Vector3.ONE * 0.3, 18, 12)
	k.paint("2b2118", 0.2, 0.6).ball(Vector3(0.0, -0.1, 0.0), Vector3(0.292, 0.025, 0.292), 18, 4)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.15, -0.2, 0.15), Vector3.ONE * 0.04, 8, 5)
	k.paint(KeepsakeArt.BRASS, 0.9, 0.3); k.at(Vector3(0.0, 0.33, 0.0), Vector3(PI * 0.5, 0.0, 0.0)); k.torus(0.07, 0.02, 12, 5); k.pop()

# ---------------- made ----------------
static func extras() -> void: KeepsakeArt.mesh("tumb_bell", func(a: ArtKit) -> void: _bell(a), 0)

static func rig(_t: ToyFoes, e: Enemies.Foe, _opts: Dictionary) -> void:
	var k := e.k
	e.parts = PARTS.duplicate(true)
	for p: Dictionary in e.parts: p.o0 = p.o
	e.eye_h = 2.7; e.muzzle = Vector3(0.0, 2.6, 0.9)
	var root := KeepsakeArt.joint(e.g, Vector3(0.0, RB, 0.0)); k.root = root
	var off := Transform3D(Basis.IDENTITY, Vector3(0.0, -RB, 0.0))
	k.low = KeepsakeArt.part(e, root, "tumb_low", func(a: ArtKit) -> void: _lower(a), off)
	k.up = KeepsakeArt.part(e, root, "tumb_up", func(a: ArtKit) -> void: _upper(a), off)
	k.tilt = Vector2.ZERO; k.tv = Vector2.ZERO; k.drive = Vector2.ZERO; k.lean = Vector2.ZERO
	k.amp = 0.0; k.rise = false; k.damp_t = 0.0; k.band = 0.0; k.roll_t = -9.0; k.hit_done = false; k.idle_t = 2.0

static func stuff(_e: Enemies.Foe, part: Dictionary) -> Array:
	if str(part.get("id", "")) == "base": return ["wood", Color(INSIDE)]
	return ["lacquer", Color(KeepsakeArt.LACQUER)]

# ---------------- its swing ----------------
## a lean (x: to its right, y: forward; its size the angle) as a turn: its top moves that way
static func lean_basis(L: Vector2) -> Basis:
	var ang := L.length()
	if ang < 0.0001: return Basis.IDENTITY
	return Basis(Vector3(L.y, 0.0, -L.x) / ang, ang)
## where a point of it (at rest, in its frame) is with this lean: turned about the bowl's middle and rolled along the floor
static func leaned(L: Vector2, o: Vector3) -> Vector3:
	return Vector3(L.x * RB, RB, L.y * RB) + lean_basis(L) * (o - Vector3(0.0, RB, 0.0))
## its spring a step on: its own rocking (and what the hits put in), damped
static func _spring(e: Enemies.Foe, dt: float, zeta: float) -> void:
	var k := e.k; var L: Vector2 = k.tilt; var V: Vector2 = k.tv
	V += (-OMEGA * OMEGA * L - 2.0 * zeta * OMEGA * V) * dt
	V = V.limit_length(MAX_TV); L += V * dt
	var tot := L + (k.drive as Vector2)
	if tot.length() > MAX_TILT:   # its shoulder on the floor: no further, a knock and back
		var n := tot.normalized(); var over := tot.length() - MAX_TILT; L -= n * over
		var vn := V.dot(n)
		if vn > 0.0: V -= n * vn * 1.5; LivingFx.sfx_near("toy_tumb_knock", e.pos, 0.6, 0.15)
	k.tilt = L; k.tv = V

## its parts where its lean has them, and its base shown or not (leaning past BARE with the base to you)
static func _parts(e: Enemies.Foe, L: Vector2) -> void:
	for p: Dictionary in e.parts: p.o = leaned(L, p.o0)
	var base: Dictionary = e.parts[2]; var show := false
	if L.length() > BARE and LivingFoes.tf != null and LivingFoes.tf.player != null:
		var me := LivingFoes.local_of(e, LivingFoes.tf.player.pos); var to := Vector2(me.x, me.z)
		show = to.length() > 0.1 and (-L.normalized()).dot(to.normalized()) > BASE_FACE
	base.off = not show

## the bell rings at each end of its swing, as loud as it swung
static func _bell_ring(e: Enemies.Foe, L: Vector2) -> void:
	var k := e.k; var a := L.length(); var was: float = k.amp
	if a > was: k.rise = true
	elif bool(k.rise) and was > 0.06:
		k.rise = false; LivingFx.sfx_near("toy_tumb_bell", e.pos, clampf(was / 0.7, 0.08, 1.0), 0.12)
	elif a < was: k.rise = false
	k.amp = a

# ---------------- what it does ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k
	if not e.alive: return
	k.damp_t = maxf(0.0, float(k.damp_t) - dt)
	_spring(e, dt, ZETA_WET if float(k.damp_t) > 0.0 else ZETA)
	var q := LivingFoes.quick(e); var verb := str(k.verb)
	if verb == "butt": _butt(t, e, dt, dist, to)
	elif verb == "slam": _slam(t, e, dt)
	else:
		k.drive = (k.drive as Vector2).lerp(Vector2.ZERO, 1.0 - exp(-4.0 * dt))
		if e.alert:
			LivingFoes.turn(e, face_yaw, 1.1 * q, dt)
			if dist > 2.6:
				var sp := e.speed * q * (1.0 + 0.7 * sin(TAU * WaltzClock.bar_f()))   # (it surges as it rocks forward)
				LivingFoes.ground(e, sin(e.yaw) * sp, cos(e.yaw) * sp, dt)
			else: LivingFoes.ground(e, 0.0, 0.0, dt)
			if LivingFoes.new_bar(e): k.tv = (k.tv as Vector2) + Vector2(0.0, STEP_KICK)
			if dist >= SLAM.near and dist <= SLAM.far: k.band = float(k.band) + dt
			else: k.band = maxf(0.0, float(k.band) - 2.0 * dt)
			if not LivingFoes.resting(e):
				if dist < BUTT.r and e.los and LivingFoes.faces(e, to, BUTT.half):
					LivingFoes.start(e, "butt", 0, 0.75, "cone", e.pos, BUTT.r, LivingFoes.world_of(e, Vector3(0.0, 0.0, BUTT.r))); k.hit_done = false
				elif float(k.band) >= SLAM.wait and e.los:
					LivingFoes.start(e, "slam", 0, 3.0, "ring", e.pos, SLAM.r); k.hit_done = false; k.band = 0.0
			if WaltzClock.game_t - float(k.roll_t) > ROLL.gap and LivingFoes.strikes(e, dist, to, e.R + Player.R + 0.2):   # rolled into you
				k.roll_t = WaltzClock.game_t; LivingFoes.hit_you(e, ROLL.dmg, e.pos, ROLL.kb); LivingFx.sfx_near("toy_tumb_knock", e.pos, 0.7, 0.1)
		else:
			LivingFoes.ground(e, 0.0, 0.0, dt)
			k.idle_t = float(k.idle_t) - dt
			if float(k.idle_t) <= 0.0:   # (a little life where it sits: a nudge now and then. From the game's numbers: its lean moves its parts and bares its base, L-33)
				k.idle_t = LivingFoes.rng.randf_range(2.5, 5.0); var a := LivingFoes.rng.randf() * TAU
				k.tv = (k.tv as Vector2) + Vector2(cos(a), sin(a)) * 0.16
	var L: Vector2 = (k.tilt as Vector2) + (k.drive as Vector2); k.lean = L
	_parts(e, L); _bell_ring(e, L)
	if e.is_far and e.far != null: e.far.transform = _xf(L) * Transform3D(Basis.IDENTITY, Vector3(0.0, -RB, 0.0))

static func _xf(L: Vector2) -> Transform3D: return Transform3D(lean_basis(L), Vector3(L.x * RB, RB, L.y * RB))

## the headbutt: it leans back (its base to you: shoot it) till the downbeat, then throws itself 45 degrees forward
static func _butt(_t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2) -> void:
	var k := e.k; var drive: Vector2 = k.drive
	if not LivingFoes.due(e):
		var tremble := sin(WaltzClock.game_t * 38.0) * 0.012
		k.drive = drive.lerp(Vector2(tremble, -BUTT.back), 1.0 - exp(-7.0 * dt)); LivingFoes.ground(e, 0.0, 0.0, dt); return
	k.vt = float(k.vt) + dt
	if not bool(k.hit_done):
		k.hit_done = true; LivingFx.sfx_near("toy_tumb_knock", e.pos, 1.0, 0.05, 0.85)
		if LivingFoes.strikes(e, dist, to, BUTT.r + 0.4, BUTT.half + 0.15) and LivingFoes.tf.player.pos.y < e.pos.y + 3.2:
			LivingFoes.hit_you(e, BUTT.dmg, e.pos, BUTT.kb); LivingFoes.thud(e.pos, 0.2)
	if float(k.vt) < 0.3: k.drive = drive.lerp(Vector2(0.0, BUTT.fwd), 1.0 - exp(-22.0 * dt))
	else: k.drive = drive.lerp(Vector2.ZERO, 1.0 - exp(-4.0 * dt))
	LivingFoes.ground(e, 0.0, 0.0, dt)
	if float(k.vt) > 1.0: LivingFoes.done(e, 1.2)

## three swings, bigger each bar, the bell louder each time; on the fourth bar's downbeat it falls 70 degrees toward you and
## the floor shakes round it (r 6: only for those standing on it: jump on the beat). Its fall begins SLAM_FALL before the beat,
## so that it strikes the floor on it (the guide's L-18: a strike within a frame of its warning's beat)
static func _slam(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var drive: Vector2 = k.drive
	LivingFoes.ground(e, 0.0, 0.0, dt)
	if LivingFoes.left(e) > SLAM_FALL:
		var n := clampi(ceili(LivingFoes.left(e) / WaltzClock.BAR - 0.001), 1, 3)
		var amp: float = SLAM_AMP[3 - n]
		k.drive = drive.lerp(Vector2(0.0, amp * sin(TAU * WaltzClock.bar_f())), 1.0 - exp(-14.0 * dt)); return
	k.vt = float(k.vt) + dt   # (from its fall's start)
	if float(k.vt) < 0.45: k.drive = drive.lerp(Vector2(0.0, SLAM.down), 1.0 - exp(-18.0 * dt))
	else: k.drive = drive.lerp(Vector2.ZERO, 1.0 - exp(-3.0 * dt))
	if not bool(k.hit_done) and LivingFoes.due(e):
		k.hit_done = true; LivingFx.sfx_near("toy_tumb_slam", e.pos, 1.0, 0.1); LivingFoes.thud(e.pos, 0.28, 16.0)
		if LivingFoes.reaches(e.pos, SLAM.r, 1.2) and t.player.grounded: LivingFoes.hit_you(e, SLAM.dmg, e.pos, 2.5)
		for i in 16:
			var a := TAU * i / 16.0; var d := Vector3(cos(a), 0.0, sin(a))
			t.brk.bit(e.pos + d * 1.7 + Vector3(0.0, 0.08, 0.0), Color("d8cbb8"), LivingFoes.fx_rng.randf_range(0.5, 0.8), d * 6.0 + Vector3(0.0, 0.8, 0.0), 0.12, 0.34, -0.4, false, 3.0)
	if float(k.vt) > 1.4: LivingFoes.done(e, 2.0)

static func pose(_t: ToyFoes, e: Enemies.Foe, _dt: float) -> void:
	(e.k.root as Node3D).transform = _xf(e.k.lean)

# ---------------- hit ----------------
## a hit pushes it: the gun's own damage (before its part's multiplier) times KICK, times how high it struck (its lever);
## the ruler three times; the water gun leaves it rocking longer
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, dir: Vector3, _weak: bool, part: Dictionary, cause: String) -> float:
	var k := e.k; var mult := float(part.get("mult", 1.0)) if not part.is_empty() else 1.0
	var raw := dmg / maxf(mult, 0.01)
	var y := float((part.get("o0", Vector3(0.0, 1.4, 0.0)) as Vector3).y) if not part.is_empty() else 1.4
	var cy := cos(e.yaw); var sy := sin(e.yaw); var d := Vector2(dir.x * cy - dir.z * sy, dir.x * sy + dir.z * cy)
	if d.length() > 0.01:
		var kick := KICK * raw * clampf(y / 2.6, 0.1, 1.2) * (RULER_KICK if cause == "ruler" else 1.0)
		k.tv = (k.tv as Vector2) + d.normalized() * kick
	if cause == "shotgun": k.damp_t = WET_T
	return dmg

static func struck(_b: ToyBreak, _e: Enemies.Foe, at: Vector3, _dir: Vector3, weak: bool, dmg: float) -> void:
	if dmg >= 20.0 or weak: LivingFx.sfx_near("toy_tumb_knock", at, clampf(dmg / 80.0, 0.3, 0.9), 0.1)

# ---------------- broken ----------------
## it splits along its seam like an egg: the top half thrown off, the bell rolling out ringing, the bowl left rocking on its
## own till it stands
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "split"; k.g_taken = true
	(e.k.root as Node3D).transform = _xf(k.lean)
	LivingFx.sfx_near("toy_tumb_crack", e.pos, 1.0, 0.05)
	var up: MeshInstance3D = k.up
	if is_instance_valid(up):
		LivingBreak.piece(b, up, d * 2.2 + Vector3(0.0, 5.2, 0.0), Vector3(b.rnd(-1, 1), b.rnd(-1, 1), b.rnd(-1, 1)).normalized() * 3.5, "plastic")
	var at := (e.k.root as Node3D).global_transform.origin + Vector3(0.0, 0.2, 0.0)
	var bell := LivingBreak.piece_mesh(b, KeepsakeArt.mesh("tumb_bell", func(a: ArtKit) -> void: _bell(a), 0), Transform3D(Basis.IDENTITY, at), d * 3.2 + Vector3(0.0, 2.6, 0.0), Vector3(1.0, 0.0, 0.3) * 6.0, "metal")
	bell.roll = 0.3; bell.life = 20.0; k.bell = bell
	for i in 18:   # (lacquer chips along the seam)
		var a := TAU * i / 18.0; var r := Vector3(cos(a), 0.0, sin(a))
		b.bit(at + r * RB + Vector3(0.0, SEAM - 0.2, 0.0), Color(KeepsakeArt.LACQUER) if i % 3 else Color(KeepsakeArt.GOLD), b.rnd(0.5, 0.9), r * b.rnd(2.0, 4.5) + Vector3(0.0, b.rnd(1.0, 3.0), 0.0), 0.04, 0.02, 12.0)
	var cy := cos(e.yaw); var sy := sin(e.yaw)
	k.tilt = k.lean; k.drive = Vector2.ZERO; k.tv = (k.tv as Vector2) + Vector2(d.x * cy - d.z * sy, d.x * sy + d.z * cy) * 2.0
	k.rolled = false

static func dying(_b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k
	_spring(e, dt, ZETA_DEAD); k.lean = k.tilt
	(k.root as Node3D).transform = _xf(k.tilt)
	var bell = k.get("bell")
	if not bool(k.rolled) and float(k.dt) > 0.55 and bell != null and is_instance_valid((bell as ToyBreak.Piece).n):
		k.rolled = true; LivingFx.sfx_near("toy_tumb_roll", (bell as ToyBreak.Piece).n.global_position, 0.8, 0.1)
	return float(k.dt) > 8.0 or (float(k.dt) > 3.0 and (k.tilt as Vector2).length() < 0.01 and (k.tv as Vector2).length() < 0.03)
