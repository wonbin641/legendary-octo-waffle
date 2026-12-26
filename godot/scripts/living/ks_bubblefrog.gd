class_name KsBubblefrog
extends KsBase
## 비눗방울 개구리 (1.90.0, the owner's guide §6.10). A lime tin wind-up frog 2.2 m long (a6e22e, lighter along its back, its
## belly pale yellow): the two halves of its tin pressed together along a seam that runs right round it, riveted, the seam's
## front its mouth (painted dark red, curling up at its corners); dark green spots, two gold lines down its back, big glossy
## yellow eyes up on their turrets (a black bar of a pupil, a glint, a darker lid round each); folded hind legs (a fat thigh
## with a big rivet at its hip, a shin, a long foot with five webbed toes and pale pads), one front hand flat on the floor,
## the other holding up a blue wand with a brass hoop (a soap film in it). On its back a blue soap tank in a brass cradle
## strapped over its flanks (two darker bands, a white label printed with bubbles, a brass collar and a ribbed cap); a brass
## butterfly key in its left flank, turning. Its throat sac swells pale yellow and see-through.
## Its rule: it lives on the downbeat. It hops on it (HOP: 3 m, 1.5 m high, 0.6 s; near you away, far nearer, between round
## you), and when it does not hop it blows: 9 small bubbles in a fan from its wand (FAN: 6 each, slow, step out of them), or,
## every 5-8 bars, a giant one: its throat swells over beats 2 and 3 (the sac: a weak spot, x2.5; shot then, it goes down)
## and on the downbeat the giant bubble comes from its hoop (SAC: 1.6 m, 5 m/s; 40 pops it). Reaching you it shuts you in:
## you float up 2 m a second for up to 2.5 s (the room's sounds muffled, a rainbow film round the edge of your view, clear in
## its middle); three of your shots or a swing of the ruler pop it (your shots go out through it), and you come down unhurt.
## Its tank takes TANK_HP and bursts (flying off, the soap wetting the paper cranes near it): no more bubbles, only its
## tongue (20, 1.5 m) when you are near, and it comes for you.
## Broken, it flips over (onto its tank, or right onto its back without it), legs kicking as its spring runs down (its key
## spinning to a stop, its ratchet ticking slower and slower), bubbles streaming from its tank up to the ceiling.

const HOP := {"len": 3.0, "high": 1.5, "beat": 0}
const FAN := {"n": 9, "dmg": 6.0, "speed": 6.0, "spread": 50.0}
const SAC := {"swell_beats": 2, "r": 1.6, "speed": 5.0, "hp": 40.0}
const TRAP := {"rise": 2.0, "max": 2.5, "shots": 3}
const TANK_HP := 60.0
const TONGUE := {"dmg": 20.0, "reach": 1.5, "wind": 0.75}
const PARTS := [
	{"id": "body", "o": Vector3(0, 0.8, 0.2), "r": 0.9, "mult": 1.0, "weak": false},
	{"id": "sac", "o": Vector3(0, 0.6, 0.95), "r": 0.5, "mult": 2.5, "weak": true},
	{"id": "tank", "o": Vector3(0, 1.45, -0.4), "r": 0.45, "mult": 1.8, "weak": false},
]
const HOP_T := 0.6                  # a hop's time in the air (s)...
const HOP_G := 33.3                 # ...falling at this (m/s²)...
const HOP_VY := 10.0                # ...from this up: 1.5 m high
const SAFE_DROP := 3.5              # it never hops off anything higher than this (a frog on the window seat stays on it)
const FAN_R := 9.0                  # it blows its fan at you nearer than this (the bubbles go about 8 m)
const SAC_R := Vector2(4.0, 24.0)   # ...its giant bubble between these
const SAC_BARS := Vector2(5.0, 8.0) # bars between two giant bubbles
const NEAR := 6.0; const FAR := 15.0   # nearer it hops away from you, further it hops nearer, between it goes round you

# its paint (the guide's lime and blue)
const LIME := "a6e22e"; const LIME_DK := "6f9e1a"; const LIME_LT := "c8f070"; const BELLY := "eef5a4"; const BELLY_DK := "d8e67e"
const SPOT := "4f8a12"; const WEB := "b8dc5a"; const TANK_C := "3fa7e0"; const TANK_DK := "2a78b0"; const SAC_C := "fff2a0"
const MOUTH_C := "7a1f2b"; const TONGUE_C := "e8607a"; const EYE_C := "f4d23c"; const IRIS_C := "c9a012"; const RIVET := "c8ccd2"
const BRASS := "c9a44c"; const BRASS_DK := "9a7a2e"; const GOLD := "e0b44c"; const INK := "1e1b1a"; const WHITE := "f4f1e8"

# its tin body: each row (z, half its width, its top, its belly), tail to snout, the two halves parted at PART of its height
const BODY := [
	Vector4(-0.99, 0.0, 0.72, 0.72), Vector4(-0.975, 0.12, 0.82, 0.60), Vector4(-0.93, 0.27, 0.93, 0.48), Vector4(-0.85, 0.40, 1.04, 0.37),
	Vector4(-0.70, 0.56, 1.16, 0.27), Vector4(-0.45, 0.70, 1.24, 0.22), Vector4(-0.20, 0.76, 1.22, 0.22), Vector4(0.05, 0.75, 1.14, 0.25),
	Vector4(0.30, 0.71, 1.06, 0.31), Vector4(0.50, 0.66, 1.02, 0.37), Vector4(0.70, 0.58, 0.97, 0.43), Vector4(0.88, 0.46, 0.90, 0.49),
	Vector4(1.00, 0.33, 0.83, 0.53), Vector4(1.09, 0.20, 0.77, 0.575), Vector4(1.135, 0.10, 0.72, 0.61), Vector4(1.15, 0.0, 0.665, 0.665),
]
const PART := 0.42
const MOUTH_Z := 0.72               # the mouth's corners
# where its pieces are (its own frame: x its right, y up, z ahead; the right side's, the left mirrored)
const SOCKET := Vector3(0.34, 0.98, 0.60); const EYE_P := Vector3(0.36, 1.09, 0.63)
const HIP := Vector3(0.56, 0.62, -0.56); const KNEE := Vector3(0.88, 0.46, 0.14); const ANKLE := Vector3(0.82, 0.16, -0.62); const TOE := Vector3(0.98, 0.03, 0.08)
const SH_R := Vector3(0.5, 0.58, 0.62)   # its wand arm's shoulder
const ARM_L := 0.66; const STICK_L := 0.5; const HOOP_R := 0.2
const SAC_P := Vector3(0.0, 0.5, 0.92); const TONGUE_P := Vector3(0.0, 0.62, 1.12)
const TANK_P := Vector3(0.0, 1.16, -0.42); const TANK_TILT := -0.18
const KEY_P := Vector3(-0.69, 0.95, -0.22); const KEY_TILT := -0.49
# its wand arm held at rest (the wand up beside its face) and blowing (the hoop before its mouth): where its hand is, which way
# its wand points and which way the hoop faces
const REST := {"hand": Vector3(0.83, 0.2, 1.04), "stick": Vector3(0.15, 0.95, 0.27), "face": Vector3(-0.04, -0.27, 0.96)}
const BLOW := {"hand": Vector3(0.34, 0.38, 1.22), "stick": Vector3(-0.61, 0.61, 0.5), "face": Vector3(0.0, 0.0, 1.0)}
# its spots: (row, angle round it, size), clear of its eyes, its tank's straps and the gold lines
const SPOTS := [Vector3(3.2, 0.55, 0.09), Vector3(4.4, 1.0, 0.075), Vector3(5.7, 0.42, 0.1), Vector3(6.7, 0.82, 0.08), Vector3(7.8, 0.55, 0.085),
	Vector3(8.7, 0.3, 0.06), Vector3(6.2, 1.38, 0.05), Vector3(3.6, PI - 0.8, 0.08), Vector3(4.9, PI - 0.5, 0.095), Vector3(6.0, PI - 0.78, 0.07),
	Vector3(7.2, PI - 0.45, 0.09), Vector3(8.3, PI - 0.78, 0.07), Vector3(2.6, PI - 1.2, 0.05), Vector3(5.6, PI - 1.36, 0.05)]

static var _giants: Array = []      # the giant bubbles in the air: {e (its frog), n, p, v, t, hp, r, d (how far), wob}
static var _rise: Array = []        # the bubbles streaming from a broken frog's tank: {n, p, t, ph, s}
static var _gpool: Array = []
static var _in: MeshInstance3D = null   # the film round you seen from inside (LivingFx.film_inside)
static var _sac_m: StandardMaterial3D = null
static var _posed := false
static var _qs_rest := Quaternion.IDENTITY; static var _qw_rest := Quaternion.IDENTITY
static var _qs_blow := Quaternion.IDENTITY; static var _qw_blow := Quaternion.IDENTITY
static var _hoop_blow := Vector3(0.0, 0.8, 1.5)

# ---------------- its tin ----------------
## a row of its body between two of BODY (f: 0 its tail .. 15 its snout), smoothly
static func _sec(f: float) -> Vector4:
	var n := BODY.size(); var i := clampi(int(floor(f)), 0, n - 2); var t := clampf(f - float(i), 0.0, 1.0)
	var p0: Vector4 = BODY[maxi(i - 1, 0)]; var p1: Vector4 = BODY[i]; var p2: Vector4 = BODY[i + 1]; var p3: Vector4 = BODY[mini(i + 2, n - 1)]
	var t2 := t * t; var t3 := t2 * t
	var r: Vector4 = 0.5 * ((2.0 * p1) + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (3.0 * p1 - p0 - 3.0 * p2 + p3) * t3)
	r.y = maxf(r.y, 0.0); r.z = maxf(r.z, r.w)
	return r
## a point of its tin: row f, angle a round it (0 its right side at the seam, PI/2 its back, PI its left, 3PI/2 its belly).
## Its top half a rounded box (a super-ellipse), its belly rounder still
static func _at(f: float, a: float) -> Vector3:
	var s := _sec(f); var cy := s.w + (s.z - s.w) * PART
	var c := cos(a); var sn := sin(a); var pe := 2.4 if sn >= 0.0 else 2.8
	var x := s.y * signf(c) * pow(absf(c), 2.0 / pe)
	var y := cy + (s.z - cy) * pow(sn, 2.0 / pe) if sn >= 0.0 else cy - (cy - s.w) * pow(-sn, 2.0 / pe)
	return Vector3(x, y, s.x)
## its outward normal there
static func _nrm(f: float, a: float) -> Vector3:
	var e := 0.01; var top := float(BODY.size() - 1)
	var df := _at(minf(f + e, top), a) - _at(maxf(f - e, 0.0), a); var da := _at(f, a + e) - _at(f, a - e)
	var p := _at(f, a); var s := _sec(f); var out := p - Vector3(0.0, s.w + (s.z - s.w) * PART, s.x)
	var n := da.cross(df)
	if n.length_squared() < 1e-12: n = out if out.length_squared() > 1e-8 else Vector3(0.0, 0.0, -1.0 if f < top * 0.5 else 1.0)
	n = n.normalized()
	if n.dot(out) < 0.0: n = -n
	return n
## the row whose z is z
static func _f_of_z(z: float) -> float:
	var lo := 0.0; var hi := float(BODY.size() - 1)
	for i in 26:
		var m := (lo + hi) * 0.5
		if _sec(m).x < z: lo = m
		else: hi = m
	return (lo + hi) * 0.5
## a basis whose y is y (a ring round it: ArtKit.torus is round its y)
static func _ybasis(y: Vector3) -> Basis:
	var yy := y.normalized(); var x := Vector3.RIGHT - yy * yy.x
	if x.length_squared() < 1e-6: x = Vector3.BACK - yy * yy.z
	x = x.normalized(); return Basis(x, yy, x.cross(yy))
## a limb along a smooth path through pts, its radius from radii (one each)
static func _limb(k: ArtKit, pts: Array, radii: Array, n := 4, sides := 12) -> void:
	var path := ArtKit.spline(pts, n); var rr: Array = []
	for i in path.size():
		var seg := mini(i / n, radii.size() - 2); var f := float(i - seg * n) / n
		rr.push_back(lerpf(float(radii[seg]), float(radii[seg + 1]), clampf(f, 0.0, 1.0)))
	k.tube(path, rr, sides)
## a flat painted mark on its tin (a spot, a nostril): an oval lying on the surface at p, its normal n
static func _mark(k: ArtKit, p: Vector3, n: Vector3, rx: float, ry: float, col: String, rough := 0.4) -> void:
	k.toward(p, -n); k.paint(col, 0.15, rough).ball(Vector3(0.0, 0.0, -0.002), Vector3(rx, ry, 0.012), 12, 4); k.pop()

## its body: the tin's two halves (each corner its own colour: lighter along its back, its belly paler toward its middle),
## the seam's bead and its rivets, its mouth, its spots, its gold lines, its nostrils, its left hand on the floor, its
## tank's cradle and straps
static func _body(k: ArtKit) -> void:
	var n := BODY.size(); var sub := maxi(1, int(round(3.0 * k.detail)))
	var fs: Array[float] = []
	for i in n - 1:
		for j in sub: fs.push_back(float(i) + float(j) / float(sub))
	fs.push_back(float(n - 1))
	var lime := Color(LIME); var lime_lt := Color(LIME_LT); var belly := Color(BELLY); var belly_dk := Color(BELLY_DK)
	k.paint(LIME, 0.25, 0.34)
	for half in 2:
		var m := k.sides(26) if half == 0 else k.sides(20); var a0 := 0.0 if half == 0 else PI
		var base: Array[int] = []
		for f: float in fs:
			base.push_back(k.vs.size())
			for j in m + 1:
				var a := a0 + PI * float(j) / float(m); var s := sin(a)
				if half == 0: k.col = lime.lerp(lime_lt, 0.28 * smoothstep(0.55, 1.0, s)); k.surf = Vector2(0.25, 0.34)
				else: k.col = belly.lerp(belly_dk, 1.0 - smoothstep(0.0, 0.55, -s)); k.surf = Vector2(0.08, 0.45)
				k._v(_at(f, a), _nrm(f, a))
		for i in fs.size() - 1:
			for j in m:
				var i0 := base[i] + j; var i1 := base[i + 1] + j
				k._tri(i0, i1, i1 + 1); k._tri(i0, i1 + 1, i0 + 1)
	var top := float(n - 1); var fm := _f_of_z(MOUTH_Z); var ns := maxi(10, int(28 * k.detail))
	# the seam: from its mouth's right corner back round its tail to the left corner, a bead of darker lime
	var seam := PackedVector3Array()
	for i in ns + 1: var f := lerpf(fm, 0.0, float(i) / ns); seam.push_back(_at(f, 0.0) + _nrm(f, 0.0) * 0.012)
	for i in range(1, ns + 1): var f := lerpf(0.0, fm, float(i) / ns); seam.push_back(_at(f, PI) + _nrm(f, PI) * 0.012)
	k.paint(LIME_DK, 0.3, 0.32).tube(seam, 0.02, 6, true)
	# ...and its rivets along it
	for f: float in [1.6, 3.0, 4.4, 5.8, 7.2, 8.6]:
		for a: float in [0.0, PI]:
			var nn := _nrm(f, a); k.paint(RIVET, 0.9, 0.24).dome(_at(f, a) + nn * 0.01, nn, 0.032, 0.03, 8)
	# its mouth: the seam's front, dark red, round its snout, its corners curling up and back
	var mouth := PackedVector3Array(); var fc0 := _f_of_z(0.56); var fc1 := _f_of_z(0.65)
	mouth.push_back(_at(fc0, PI - 0.3) + _nrm(fc0, PI - 0.3) * 0.014); mouth.push_back(_at(fc1, PI - 0.12) + _nrm(fc1, PI - 0.12) * 0.014)
	for i in ns + 1: var f := lerpf(fm, top, float(i) / ns); mouth.push_back(_at(f, PI) + _nrm(f, PI) * 0.014)
	for i in range(1, ns + 1): var f := lerpf(top, fm, float(i) / ns); mouth.push_back(_at(f, 0.0) + _nrm(f, 0.0) * 0.014)
	mouth.push_back(_at(fc1, 0.12) + _nrm(fc1, 0.12) * 0.014); mouth.push_back(_at(fc0, 0.3) + _nrm(fc0, 0.3) * 0.014)
	k.paint(MOUTH_C, 0.1, 0.4).tube(mouth, 0.026, 6, true)
	# its spots, its gold lines (from behind its eyes to its hips), its nostrils
	for s: Vector3 in SPOTS: _mark(k, _at(s.x, s.y), _nrm(s.x, s.y), s.z, s.z * 0.78, SPOT)
	for sd: float in [1.0, -1.0]:
		var gl := PackedVector3Array()
		for i in 21:
			var u := float(i) / 20.0; var f := lerpf(9.2, 3.4, u); var a := lerpf(1.22, 0.98, u)
			if sd < 0.0: a = PI - a
			gl.push_back(_at(f, a) + _nrm(f, a) * 0.006)
		k.paint(GOLD, 0.7, 0.3).tube(gl, 0.016, 5, true)
		var na := PI * 0.5 - sd * 0.55
		_mark(k, _at(13.3, na), _nrm(13.3, na), 0.024, 0.014, INK, 0.5)
	_hand(k)
	# the tank's cradle: a brass ring round its foot, and two straps down over its flanks to the seam, riveted
	k.at(TANK_P + Vector3(0.0, 0.0, 0.0), Vector3(TANK_TILT, 0.0, 0.0))
	k.paint(BRASS, 0.85, 0.28).torus(0.335, 0.035, 24, 6)
	k.pop()
	var ft := _f_of_z(TANK_P.z); var band := PackedVector2Array([Vector2(-0.008, -0.036), Vector2(0.008, -0.036), Vector2(0.008, 0.036), Vector2(-0.008, 0.036)])
	for sd: float in [1.0, -1.0]:
		var sp := PackedVector3Array()
		for i in 13:
			var a := lerpf(1.12, 0.07, float(i) / 12.0)
			if sd < 0.0: a = PI - a
			sp.push_back(_at(ft, a) + _nrm(ft, a) * 0.012)
		k.paint(BRASS, 0.8, 0.3).sweep(sp, band, Vector2.ONE, Vector3.BACK, false, true)
		for a0: float in [1.0, 0.16]:
			var a := a0 if sd > 0.0 else PI - a0; var nn := _nrm(ft, a)
			k.paint(RIVET, 0.9, 0.24).dome(_at(ft, a) + nn * 0.02, nn, 0.026, 0.02, 8)

## its left hand flat on the floor: its arm down from its shoulder, the hand, four fingers spread with pale pads
static func _hand(k: ArtKit) -> void:
	var S := Vector3(-0.5, 0.58, 0.62); var E := Vector3(-0.76, 0.36, 0.78); var W := Vector3(-0.8, 0.1, 0.97)
	k.paint(LIME, 0.25, 0.34); _limb(k, [S, E, W], [0.12, 0.09, 0.07], 4, 12)
	k.paint(RIVET, 0.9, 0.24).dome(E + Vector3(-0.085, 0.02, 0.0), Vector3(-1.0, 0.25, 0.0), 0.035, 0.022, 8)
	var palm := W + Vector3(0.0, -0.045, 0.07)
	k.paint(LIME, 0.25, 0.34).ball(palm, Vector3(0.1, 0.045, 0.11), 12, 8)
	for i in 4:
		var a := lerpf(-0.55, 0.75, float(i) / 3.0); var ln := float([0.17, 0.21, 0.22, 0.18][i])
		var d := Vector3(sin(a), 0.0, cos(a)); var tip := palm + d * float(ln); tip.y = 0.035
		k.paint(LIME, 0.25, 0.34).tube(PackedVector3Array([palm + d * 0.04, palm + d * float(ln) * 0.55 + Vector3(0.0, 0.01, 0.0), tip]), 0.028, 6, false)
		k.paint(BELLY, 0.05, 0.45).ball(tip + Vector3(0.0, -0.004, 0.0), Vector3(0.042, 0.028, 0.042), 8, 5)

## its eyes: a lime turret each, a glossy yellow eye on it looking out and forward, a ring of darker gold round a black bar
## of a pupil, a white glint, a darker lid round it
static func _eyes(k: ArtKit) -> void:
	for sd: float in [1.0, -1.0]:
		var sock := Vector3(SOCKET.x * sd, SOCKET.y, SOCKET.z); var c := Vector3(EYE_P.x * sd, EYE_P.y, EYE_P.z)
		k.paint(LIME, 0.25, 0.34).ball(sock, Vector3(0.24, 0.22, 0.24), 18, 12)
		var dir := Vector3(0.5 * sd, 0.25, 0.83).normalized()
		k.toward(c, -dir)
		k.paint(EYE_C, 0.15, 0.12).ball(Vector3.ZERO, Vector3.ONE * 0.19, 20, 14)
		k.paint(IRIS_C, 0.1, 0.2).ball(Vector3(0.0, 0.0, 0.162), Vector3(0.118, 0.118, 0.04), 18, 6)
		k.paint(INK, 0.0, 0.15).ball(Vector3(0.0, 0.0, 0.192), Vector3(0.085, 0.034, 0.022), 14, 6)
		k.paint(WHITE, 0.0, 0.1).ball(Vector3(-0.045 * sd, 0.06, 0.2), Vector3(0.028, 0.022, 0.012), 8, 4)
		k.pop()
		var ax := Vector3(0.28 * sd, 1.0, 0.3).normalized()
		k.push(Transform3D(_ybasis(ax), c - ax * 0.03)); k.paint(LIME_DK, 0.3, 0.32).torus(0.178, 0.034, 24, 6); k.pop()

## a hind leg's thigh (its hip's frame), fat and bulging out, its big rivet at the hip, its seam along its top, two spots
static func _thigh(k: ArtKit, sd: float) -> void:
	var kn := Vector3((KNEE.x - HIP.x) * sd, KNEE.y - HIP.y, KNEE.z - HIP.z); var mid := kn * 0.5 + Vector3(0.07 * sd, 0.05, 0.0)
	k.paint(LIME, 0.25, 0.34); _limb(k, [Vector3(-0.08 * sd, 0.02, -0.06), Vector3.ZERO, mid, kn], [0.19, 0.25, 0.22, 0.15], 5, 16)
	k.paint(LIME_DK, 0.3, 0.32).tube(ArtKit.spline([Vector3(0.02 * sd, 0.245, 0.0), mid + Vector3(0.0, 0.215, 0.0), kn + Vector3(0.0, 0.145, 0.0)], 5), 0.012, 5, true)
	k.paint(RIVET, 0.9, 0.24).dome(Vector3(0.235 * sd, 0.03, 0.0), Vector3(sd, 0.25, 0.0).normalized(), 0.07, 0.045, 10)
	_mark(k, mid + Vector3(0.1 * sd, 0.18, -0.06), Vector3(0.4 * sd, 1.0, 0.0).normalized(), 0.07, 0.055, SPOT)
	_mark(k, kn * 0.78 + Vector3(0.12 * sd, 0.08, 0.0), Vector3(sd, 0.5, 0.0).normalized(), 0.05, 0.04, SPOT)
## its shin (its knee's frame), the knee's rivet
static func _shin(k: ArtKit, sd: float) -> void:
	var an := Vector3((ANKLE.x - KNEE.x) * sd, ANKLE.y - KNEE.y, ANKLE.z - KNEE.z)
	k.paint(LIME, 0.25, 0.34); _limb(k, [Vector3(0.0, 0.02, 0.07), Vector3.ZERO, an * 0.5 + Vector3(0.03 * sd, 0.03, 0.0), an], [0.13, 0.145, 0.12, 0.085], 5, 14)
	k.paint(RIVET, 0.9, 0.24).dome(Vector3(0.14 * sd, 0.0, 0.0), Vector3(sd, 0.1, 0.0).normalized(), 0.045, 0.03, 8)
	_mark(k, an * 0.45 + Vector3(0.115 * sd, 0.05, 0.0), Vector3(sd, 0.6, 0.0).normalized(), 0.045, 0.035, SPOT)
## its foot (its ankle's frame): the heel, the long foot, five toes fanned ahead on the floor, pale pads, webs between
static func _foot(k: ArtKit, sd: float) -> void:
	var to := Vector3((TOE.x - ANKLE.x) * sd, TOE.y - ANKLE.y, TOE.z - ANKLE.z); var base := to * 0.62
	k.paint(LIME, 0.25, 0.34).ball(Vector3.ZERO, Vector3(0.1, 0.09, 0.11), 12, 8)
	_limb(k, [Vector3.ZERO, base * 0.5 + Vector3(0.0, 0.02, 0.0), base], [0.085, 0.075, 0.06], 4, 12)
	var fw := Vector3(to.x, 0.0, to.z).normalized(); var floor_y := -ANKLE.y + 0.03
	var toes: Array = []
	for i in 5:
		var a := lerpf(-0.62, 0.62, float(i) / 4.0); var ln := float([0.3, 0.38, 0.44, 0.4, 0.32][i])
		var d := fw.rotated(Vector3.UP, a); var tip := base + d * ln; tip.y = floor_y
		var mid := base.lerp(tip, 0.5) + Vector3(0.0, 0.025, 0.0)
		k.paint(LIME, 0.25, 0.34).tube(PackedVector3Array([base, mid, tip]), 0.03, 6, false)
		k.paint(BELLY, 0.05, 0.45).ball(tip + Vector3(0.0, -0.002, 0.0), Vector3(0.046, 0.03, 0.046), 8, 5)
		toes.push_back([base, mid, tip])
	k.paint(WEB, 0.1, 0.5)
	for i in 4:
		var A: Array = toes[i]; var B: Array = toes[i + 1]; var rows: Array = []
		for j in 4:
			var u := float(j) / 3.0 * 0.78
			var pa: Vector3 = (A[0] as Vector3).lerp(A[2], u) + Vector3(0.0, 0.025 * sin(PI * u), 0.0)
			var pb: Vector3 = (B[0] as Vector3).lerp(B[2], u) + Vector3(0.0, 0.025 * sin(PI * u), 0.0)
			var pm := pa.lerp(pb, 0.5) - fw * (0.05 * u) + Vector3(0.0, 0.004, 0.0)
			rows.push_back(PackedVector3Array([pa, pm, pb]))
		k.sheet(rows, Vector3.UP)

## its wand arm (its shoulder's frame, along +z): upper arm and forearm, the elbow out to its right
static func _arm(k: ArtKit) -> void:
	k.paint(LIME, 0.25, 0.34); _limb(k, [Vector3(0.0, 0.0, -0.08), Vector3.ZERO, Vector3(0.1, 0.0, ARM_L * 0.5), Vector3(0.0, 0.0, ARM_L)], [0.1, 0.12, 0.095, 0.07], 5, 12)
	k.paint(RIVET, 0.9, 0.24).dome(Vector3(0.112, 0.0, 0.0), Vector3.RIGHT, 0.04, 0.026, 8)
## its fist round the wand (its wrist's frame: the wand along +z, the hoop's face +y): the stick, a brass ferrule, the hoop
static func _wand(k: ArtKit) -> void:
	k.paint(LIME, 0.25, 0.34).ball(Vector3(0.0, 0.02, 0.02), Vector3(0.095, 0.08, 0.1), 14, 10)
	for i in 4: k.paint(BELLY if i == 3 else LIME, 0.1, 0.4).ball(Vector3(0.0, -0.06, -0.045 + 0.032 * i), Vector3(0.05, 0.034, 0.018), 8, 5)
	k.paint(LIME, 0.25, 0.34).ball(Vector3(0.065, 0.02, 0.07), Vector3(0.03, 0.03, 0.05), 8, 5)   # (its thumb)
	k.at(Vector3(0.0, 0.0, -0.09), Vector3(PI * 0.5, 0.0, 0.0)); k.paint(TANK_C, 0.15, 0.3).cyl(0.025, 0.022, STICK_L + 0.09, 10); k.pop()
	k.paint(TANK_C, 0.15, 0.3).ball(Vector3(0.0, 0.0, -0.095), Vector3.ONE * 0.03, 8, 5)
	k.at(Vector3(0.0, 0.0, STICK_L - 0.04), Vector3(PI * 0.5, 0.0, 0.0)); k.paint(BRASS, 0.85, 0.26).cyl(0.032, 0.03, 0.06, 12); k.pop()
	k.at(Vector3(0.0, 0.0, STICK_L + HOOP_R)); k.paint(BRASS, 0.85, 0.24).torus(HOOP_R, 0.018, 30, 6); k.pop()
## the soap film in the hoop
static func _film(k: ArtKit) -> void:
	k.paint("ffffff", 0.0, 0.1).ball(Vector3(0.0, 0.0, STICK_L + HOOP_R), Vector3(HOOP_R - 0.012, 0.004, HOOP_R - 0.012), 20, 4)
## its throat sac (its own see-through material: _sac_mat)
static func _sac(k: ArtKit) -> void:
	k.paint(SAC_C, 0.0, 0.2).ball(Vector3(0.0, -0.04, 0.1), Vector3(0.42, 0.34, 0.38), 22, 14)
## its tongue, a metre long (stretched to its length), and its round tip
static func _tongue(k: ArtKit) -> void:
	var path := PackedVector3Array(); var rr: Array = []
	for i in 9: var u := float(i) / 8.0; path.push_back(Vector3(0.0, -0.04 * sin(PI * u), u)); rr.push_back(lerpf(0.075, 0.055, u))
	k.paint(TONGUE_C, 0.0, 0.35).tube(path, rr, 10, false)
static func _tip(k: ArtKit) -> void:
	k.paint(TONGUE_C, 0.0, 0.3).ball(Vector3(0.0, 0.0, 0.04), Vector3(0.12, 0.08, 0.11), 14, 8)
## its soap tank (its own frame, standing on its foot): blue tin, two darker bands, a white label round it printed with
## bubbles, a brass collar and a ribbed brass cap
static func _tank(k: ArtKit) -> void:
	var prof := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.22, 0.0), Vector2(0.285, 0.015), Vector2(0.312, 0.05), Vector2(0.32, 0.1),
		Vector2(0.32, 0.56), Vector2(0.312, 0.61), Vector2(0.28, 0.66), Vector2(0.21, 0.7), Vector2(0.14, 0.72), Vector2(0.125, 0.73), Vector2(0.125, 0.79)])
	k.paint(TANK_C, 0.35, 0.22).lathe(prof, 28)
	for y: float in [0.12, 0.54]: k.at(Vector3(0.0, y, 0.0)); k.paint(TANK_DK, 0.4, 0.25).torus(0.321, 0.013, 28, 5); k.pop()
	k.paint(WHITE, 0.0, 0.45).lathe(PackedVector2Array([Vector2(0.3245, 0.2), Vector2(0.3245, 0.46)]), 28, -PI * 0.5 + 0.4, PI * 1.5 - 0.4)
	for i in 7:
		var a := -PI * 0.5 + 0.75 + 0.78 * i; var y := 0.27 if i % 2 == 0 else 0.385; var r := float([0.045, 0.034, 0.05, 0.03, 0.042, 0.036, 0.048][i])
		var nn := Vector3(cos(a), 0.0, sin(a)); var p := nn * 0.326 + Vector3(0.0, y, 0.0)
		k.push(Transform3D(_ybasis(nn), p)); k.paint(TANK_C, 0.2, 0.3).torus(float(r), 0.006, 16, 4); k.pop()
		k.toward(p + nn * 0.002 + Vector3(0.0, float(r) * 0.4, 0.0), -nn); k.paint("ffffff", 0.0, 0.2).ball(Vector3(-float(r) * 0.35, 0.0, 0.0), Vector3(float(r) * 0.28, float(r) * 0.18, 0.004), 8, 3); k.pop()
	k.at(Vector3(0.0, 0.745, 0.0)); k.paint(BRASS, 0.85, 0.28).torus(0.13, 0.02, 20, 6); k.pop()
	k.at(Vector3(0.0, 0.78, 0.0)); k.paint(BRASS, 0.85, 0.3).cyl(0.15, 0.15, 0.09, 20); k.pop()
	for i in 14:
		var a := TAU * i / 14.0
		k.at(Vector3(cos(a) * 0.151, 0.825, sin(a) * 0.151), Vector3(0.0, -a, 0.0)); k.paint(BRASS, 0.85, 0.3).rbox(Vector3(0.016, 0.075, 0.022), Vector3.ZERO, 0.003, 1); k.pop()
	k.paint(BRASS, 0.85, 0.28).dome(Vector3(0.0, 0.87, 0.0), Vector3.UP, 0.13, 0.04, 14)
## its wind-up key (its own frame: the shaft out along -x): the escutcheon on its flank, the shaft, a collar, two beveled
## lobes and their hub, a pressed dimple in each lobe
static func _key(k: ArtKit) -> void:
	k.at(Vector3.ZERO, Vector3(0.0, 0.0, PI * 0.5))   # (its y now along -x)
	k.paint(BRASS, 0.85, 0.28).lathe(PackedVector2Array([Vector2(0.0, -0.02), Vector2(0.1, -0.02), Vector2(0.112, 0.0), Vector2(0.1, 0.016), Vector2(0.06, 0.026), Vector2(0.0, 0.026)]), 18)
	k.paint(BRASS, 0.85, 0.28).cyl(0.034, 0.032, 0.22, 12)
	k.at(Vector3(0.0, 0.09, 0.0)); k.paint(BRASS_DK, 0.85, 0.3).torus(0.044, 0.014, 14, 5); k.pop()
	k.at(Vector3(0.0, 0.26, 0.0), Vector3(0.0, PI * 0.5, 0.0))   # (its plate: across along z, thick along x)
	for s: float in [1.0, -1.0]:
		var lobe := PackedVector2Array()
		for i in 22: var a := TAU * i / 22.0; lobe.push_back(Vector2(s * 0.16 + cos(a) * 0.14, 0.07 + sin(a) * 0.1))
		k.paint(BRASS, 0.85, 0.26).extrude(lobe, 0.04, 0.012, 2)
		for z: float in [0.021, -0.021]: k.paint(BRASS_DK, 0.85, 0.34).ball(Vector3(s * 0.17, 0.08, z), Vector3(0.07, 0.045, 0.004), 12, 3)
	k.paint(BRASS, 0.85, 0.26).extrude(PackedVector2Array(ArtKit.circle(16, 0.06)), 0.05, 0.01, 2)
	k.pop(); k.pop()
static func _giant_mesh(k: ArtKit) -> void:
	k.paint("ffffff", 0.0, 0.1).ball(Vector3.ZERO, Vector3.ONE, 28, 18)

## its throat sac's own material: pale yellow, see-through, glossy
static func _sac_mat() -> StandardMaterial3D:
	if _sac_m == null:
		var m := StandardMaterial3D.new(); m.albedo_color = Color(1.0, 0.95, 0.62, 0.62); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.18; m.metallic_specular = 0.7; m.rim_enabled = true; m.rim = 0.6; m.rim_tint = 0.3
		_sac_m = m
	return _sac_m

## its wand arm's two poses as turns: the shoulder's (its arm along +z to its hand, the elbow out to its right) and the
## wrist's under it (the wand along +z, the hoop facing +y); and the hoop's middle as it blows (where its bubbles come from)
static func _pose_q(P: Dictionary) -> Array:
	var z := ((P.hand as Vector3) - SH_R).normalized(); var x := (Vector3.RIGHT - z * z.x).normalized(); var bs := Basis(x, z.cross(x), z)
	var sz := (P.stick as Vector3).normalized(); var fy := (P.face as Vector3) - sz * (P.face as Vector3).dot(sz); fy = fy.normalized()
	var bw := Basis(fy.cross(sz), fy, sz)
	return [bs.get_rotation_quaternion(), (bs.inverse() * bw).get_rotation_quaternion()]
static func _poses() -> void:
	if _posed: return
	_posed = true
	var r := _pose_q(REST); var b := _pose_q(BLOW)
	_qs_rest = r[0]; _qw_rest = r[1]; _qs_blow = b[0]; _qw_blow = b[1]
	var bs := Basis(_qs_blow); var bw := bs * Basis(_qw_blow)
	_hoop_blow = SH_R + bs * Vector3(0.0, 0.0, ARM_L) + bw * Vector3(0.0, 0.0, STICK_L + HOOP_R)
## where its bubbles come from (its own frame)
static func hoop() -> Vector3:
	_poses(); return _hoop_blow

# ---------------- made ----------------
static func rig(_t: ToyFoes, e: Enemies.Foe, _opts: Dictionary) -> void:
	var k := e.k
	_poses()
	e.parts = PARTS.duplicate(true); (e.parts[1] as Dictionary).off = true   # (its sac: there to hit only while it swells)
	e.parts.push_back({"id": "bubble", "o": Vector3.ZERO, "r": 0.5, "mult": 1.0, "weak": false, "off": true})   # (its giant bubble, out where it flies)
	e.eye_h = 1.2; e.muzzle = _hoop_blow
	var root := KeepsakeArt.joint(e.g, Vector3.ZERO); k.root = root
	KeepsakeArt.part(e, root, "frog_body", func(a: ArtKit) -> void: _body(a))
	KeepsakeArt.part(e, root, "frog_eyes", func(a: ArtKit) -> void: _eyes(a))
	var hips: Array = []; var knees: Array = []; var ankles: Array = []
	for sd: float in [1.0, -1.0]:
		var hip := KeepsakeArt.joint(root, Vector3(HIP.x * sd, HIP.y, HIP.z))
		KeepsakeArt.part(e, hip, "frog_thigh_r" if sd > 0.0 else "frog_thigh_l", func(a: ArtKit) -> void: _thigh(a, sd))
		var knee := KeepsakeArt.joint(hip, Vector3((KNEE.x - HIP.x) * sd, KNEE.y - HIP.y, KNEE.z - HIP.z))
		KeepsakeArt.part(e, knee, "frog_shin_r" if sd > 0.0 else "frog_shin_l", func(a: ArtKit) -> void: _shin(a, sd))
		var ankle := KeepsakeArt.joint(knee, Vector3((ANKLE.x - KNEE.x) * sd, ANKLE.y - KNEE.y, ANKLE.z - KNEE.z))
		KeepsakeArt.part(e, ankle, "frog_foot_r" if sd > 0.0 else "frog_foot_l", func(a: ArtKit) -> void: _foot(a, sd))
		hips.push_back(hip); knees.push_back(knee); ankles.push_back(ankle)
	k.hips = hips; k.knees = knees; k.ankles = ankles
	var arm := KeepsakeArt.joint(root, SH_R); arm.basis = Basis(_qs_rest); k.arm = arm
	KeepsakeArt.part(e, arm, "frog_arm", func(a: ArtKit) -> void: _arm(a))
	var wrist := KeepsakeArt.joint(arm, Vector3(0.0, 0.0, ARM_L)); wrist.basis = Basis(_qw_rest); k.wrist = wrist
	KeepsakeArt.part(e, wrist, "frog_wand", func(a: ArtKit) -> void: _wand(a))
	var film := KeepsakeArt.part(e, wrist, "frog_film", func(a: ArtKit) -> void: _film(a), Transform3D.IDENTITY, false, LivingFx.film_mat())
	film.set_meta("no_cast", true); film.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; k.film = film
	var sac := KeepsakeArt.joint(root, SAC_P); sac.scale = Vector3.ONE * 0.28; k.sac = sac
	var sm := KeepsakeArt.part(e, sac, "frog_sac", func(a: ArtKit) -> void: _sac(a), Transform3D.IDENTITY, false, _sac_mat())
	sm.set_meta("no_cast", true); sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tng := KeepsakeArt.joint(root, TONGUE_P); tng.visible = false; k.tongue = tng
	k.tongue_m = KeepsakeArt.part(e, tng, "frog_tongue", func(a: ArtKit) -> void: _tongue(a))
	var tip := KeepsakeArt.joint(tng, Vector3(0.0, 0.0, 0.5)); k.tip = tip
	KeepsakeArt.part(e, tip, "frog_tongue_tip", func(a: ArtKit) -> void: _tip(a))
	var tank := KeepsakeArt.joint(root, TANK_P, Vector3(TANK_TILT, 0.0, 0.0)); k.tank = tank
	KeepsakeArt.part(e, tank, "frog_tank", func(a: ArtKit) -> void: _tank(a))
	var tilt := KeepsakeArt.joint(root, KEY_P, Vector3(0.0, 0.0, KEY_TILT))
	var key := KeepsakeArt.joint(tilt, Vector3.ZERO); k.key = key
	KeepsakeArt.part(e, key, "frog_key", func(a: ArtKit) -> void: _key(a))
	var warm := bool(k.get("warm", false))
	k.air = false; k.h_v = Vector2.ZERO; k.hop_t = 0.0; k.hop_yaw = 0.0; k.hops = 0; k.side = 1; k.sac_at = -1.0; k.swelled = false
	k.sqz = 0.0; k.sqz_v = 0.0; k.crouch = 0.0; k.blow = 0.0; k.puff = 0.0; k.swell = 0.0; k.tng_t = -1.0; k.tng_l = 0.5
	k.tank_hp = 0.0; k.burst = false; k.jolt = 0.0; k.ph = LivingFoes.fx_rng.randf_range(0.0, TAU) if not warm else 0.0; k.key_a = float(k.ph)

static func stuff(_e: Enemies.Foe, part: Dictionary) -> Array:
	match str(part.get("id", "")):
		"tank": return ["tin", Color(TANK_C)]
		"sac": return ["tin", Color(SAC_C)]
	return ["tin", Color(LIME)]
## a hit on its swollen sac squelches
static func struck(_b: ToyBreak, e: Enemies.Foe, at: Vector3, _dir: Vector3, _weak: bool, _dmg: float) -> void:
	if str((e.k.get("hit", {}) as Dictionary).get("id", "")) == "sac": LivingFx.sfx_near("toy_frog_tongue", at, 0.5, 0.05, 1.3)

## the materials and meshes made ahead (behind the loading card): its giant bubble's, the films', its sac's
static func looks() -> Array: return [LivingFx.film_inside()]   # (the bubble round you, seen from in it)
static func extras() -> void:
	KeepsakeArt.mesh("frog_giant", _giant_mesh, 0); LivingFx.film_mat(); LivingFx.film_inside(); _sac_mat()

## a new fight (LivingFoes.clear: before the trap is let go): you out of any bubble, nothing in the air (their meshes went
## with LivingShots' node), the sounds clear again
static func reset() -> void:
	if not LivingFoes.trap.is_empty() and LivingFoes.tf != null and is_instance_valid(LivingFoes.tf.player): LivingFoes.tf.player.held = false
	_giants.clear(); _rise.clear(); _gpool.clear(); _in = null
	Snd.sfx_lowpass(20000.0)

# ---------------- what it does ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, _to: Vector2, _face_yaw: float) -> void:
	var k := e.k
	if not e.alive: return
	# (every frame, so the bar it sees is always this one; woken, or come near again, in the middle of a bar it waits for the
	# next downbeat: it decides, and hops, only in a bar's first quarter)
	var nb := LivingFoes.new_bar(e) and fposmod(WaltzClock.now(), WaltzClock.BAR) < 0.25 * WaltzClock.BAR
	if bool(k.air): _flight(e, dt); _parts(e); return
	LivingFoes.ground(e, 0.0, 0.0, dt)
	var p := t.player; var verb := str(k.verb)
	var yaw_to := atan2(p.pos.x - e.pos.x, p.pos.z - e.pos.z)
	if verb != "":
		LivingFoes.turn(e, yaw_to, 3.2 * LivingFoes.quick(e), dt)
		if int(k.tel) >= 0:
			if verb == "sac": LivingFx.tel_move(int(k.tel), LivingFoes.world_of(e, _hoop_blow), LivingFoes.you())
			else: LivingFx.tel_move(int(k.tel), e.pos, p.pos)
		if verb == "sac" and not bool(k.swelled) and LivingFoes.left(e) < float(SAC.swell_beats) * WaltzClock.BEAT:   # (beats 2 and 3: its throat swells)
			k.swelled = true; LivingFx.sfx_near("toy_bub_blow", LivingFoes.world_of(e, SAC_P), 0.7, 0.05, 0.75)
		if LivingFoes.due(e):
			match verb:
				"fan": _fan(e)
				"sac": _giant(e)
				"tongue": _slap(t, e)
	elif e.alert: LivingFoes.turn(e, yaw_to, 2.5, dt)
	if nb and e.alert and str(k.verb) == "" and not LivingFoes.resting(e): _decide(t, e, dist)
	_parts(e)

## on the downbeat, sitting: what it does this bar
static func _decide(t: ToyFoes, e: Enemies.Foe, dist: float) -> void:
	var k := e.k; var p := t.player; var now := WaltzClock.game_t; var dy := p.pos.y - e.pos.y
	if float(k.sac_at) < 0.0: k.sac_at = now + LivingFoes.rng.randf_range(1.0, 4.0) * WaltzClock.BAR   # (its first giant bubble)
	if bool(k.burst):   # no soap left: its tongue when you are near, else it comes for you
		if dist < TONGUE_P.z + float(TONGUE.reach) + 0.6 and absf(dy) < 1.5:
			LivingFoes.start(e, "tongue", 0, float(TONGUE.wind), "cone", e.pos, 2.9, p.pos, 0.6)
		else: _hop_to(t, e, dist, true)
		return
	if int(k.hops) > 0 and _hop_to(t, e, dist): return
	if e.los and dist < float(e.T.sight):
		if now >= float(k.sac_at) and LivingFoes.trap.is_empty() and not _has_giant(e) and dist > SAC_R.x and dist < SAC_R.y:
			k.swelled = false
			LivingFoes.start(e, "sac", 0, 0.75, "line", LivingFoes.world_of(e, _hoop_blow), SAC.r * 2.0, LivingFoes.you()); return
		if dist < FAN_R and absf(dy) < 4.0:
			LivingFoes.start(e, "fan", 0, 0.75, "cone", e.pos, FAN_R, p.pos, deg_to_rad(float(FAN.spread) * 0.5)); return
	_hop_to(t, e, dist)

## a hop: away from you near, nearer far (or out of sight), round you between (each side in turn); tried a little either way
## and back if that way is shut or drops off something high. False if every way is (it stays where it is)
static func _hop_to(t: ToyFoes, e: Enemies.Foe, dist: float, chase := false) -> bool:
	var k := e.k; var p := t.player; var r := LivingFoes.rng
	var to := Vector2(p.pos.x - e.pos.x, p.pos.z - e.pos.z)
	var tn := to / to.length() if to.length() > 0.05 else Vector2(sin(e.yaw), cos(e.yaw))
	var round_you := not chase and e.los and dist >= NEAR and dist <= FAR
	var want: Vector2
	if chase or dist > FAR or not e.los: want = tn.rotated(r.randf_range(-0.35, 0.35))
	elif dist < NEAR: want = (-tn).rotated(r.randf_range(-0.7, 0.7))
	else: want = tn.rotated(float(k.side) * r.randf_range(1.1, 1.6))
	for off: float in [0.0, 0.6, -0.6, 1.2, -1.2, 2.2, -2.2]:
		var d := want.rotated(off)
		if _lands(e, d):
			if round_you and absf(off) > 1.0: k.side = -int(k.side)   # (its way round you shut: the other way next time)
			_hop(e, d); return true
	k.side = -int(k.side); return false
## whether a hop that way is clear (nothing in its way at its height) and lands on something no more than SAFE_DROP below
static func _lands(e: Enemies.Foe, d: Vector2) -> bool:
	var L := float(HOP.len) * LivingFoes.quick(e)
	var res: Array = Phys.move_xz(Vector3(e.pos.x, e.pos.y + 0.9, e.pos.z), d.x * L, d.y * L, e.R * 0.8, e.H * 0.8, 0.0)
	var q: Vector3 = res[0]
	if Vector2(q.x - e.pos.x, q.z - e.pos.z).length() < L * 0.6: return false
	if absf(q.x) > Phys.HALF - e.R or absf(q.z) > Phys.HALF - e.R: return false
	return e.pos.y - Phys.ground_at(q.x, e.pos.y + 1.5, q.z, e.R * 0.7) <= SAFE_DROP
static func _hop(e: Enemies.Foe, d: Vector2) -> void:
	var k := e.k; var L := float(HOP.len) * LivingFoes.quick(e)
	k.air = true; k.h_v = d * (L / HOP_T); e.vy = HOP_VY; k.hop_t = 0.0; k.hop_yaw = atan2(d.x, d.y); k.hops = maxi(0, int(k.hops) - 1)
	LivingFx.sfx_near("toy_frog_hop", e.pos + Vector3(0.0, 0.5, 0.0), 0.8, 0.04)
## in the air: on along its hop (a wall or a leg of the furniture stops it), up and down, turned to where it goes; it lands
## on whatever it comes down on with a clank, squashed
static func _flight(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; k.hop_t = float(k.hop_t) + dt
	var hv: Vector2 = k.h_v; var y0 := e.pos.y; var was := e.pos
	var res: Array = Phys.move_xz(e.pos, hv.x * dt, hv.y * dt, e.R * 0.8, e.H * 0.8, 0.0); e.pos = res[0]; LivingFoes.kept(e, was, hv.x * dt, hv.y * dt)
	if bool(res[1]): k.h_v = hv * 0.3
	e.vy -= HOP_G * dt; e.pos.y += e.vy * dt
	var c := Phys.ceil_at(e.pos.x, y0, e.pos.z, e.R * 0.7, e.H)
	if e.pos.y + e.H > c: e.pos.y = c - e.H; e.vy = minf(e.vy, 0.0)
	var gy := Phys.ground_at(e.pos.x, maxf(y0, e.pos.y), e.pos.z, e.R * 0.7)
	if e.vy <= 0.0 and e.pos.y <= gy:
		e.pos.y = gy; e.vy = 0.0; k.air = false; k.h_v = Vector2.ZERO; k.sqz_v = float(k.sqz_v) - 5.5
		LivingFx.sfx_near("toy_lv_hit_tin", e.pos + Vector3(0.0, 0.3, 0.0), 0.35, 0.05, 0.75)
	e.pos.x = clampf(e.pos.x, -Phys.HALF + e.R, Phys.HALF - e.R); e.pos.z = clampf(e.pos.z, -Phys.HALF + e.R, Phys.HALF - e.R)
	LivingFoes.turn(e, float(k.hop_yaw), 6.0, dt)

## its fan: 9 small bubbles across 50 degrees from its hoop, at you
static func _fan(e: Enemies.Foe) -> void:
	var k := e.k; var at := LivingFoes.world_of(e, _hoop_blow); var aim := LivingFoes.you() - at
	var base := atan2(aim.x, aim.z); var el := clampf(atan2(aim.y, maxf(Vector2(aim.x, aim.z).length(), 0.1)), -0.45, 0.35)
	var n := int(FAN.n); var half := deg_to_rad(float(FAN.spread) * 0.5)
	for i in n:
		var a := base + lerpf(-half, half, float(i) / float(n - 1))
		var v := Vector3(sin(a) * cos(el), sin(el), cos(a) * cos(el)) * float(FAN.speed)
		LivingShots.fire("bubble", e, at + v * 0.03, v, {"dmg": float(FAN.dmg)})
	LivingFx.sfx_near("toy_bub_blow", at, 0.9, 0.05)
	LivingFoes.done(e, 0.5); k.hops = 1 + LivingFoes.rng.randi() % 2; k.puff = 1.0
## its giant bubble, from its hoop straight at you
static func _giant(e: Enemies.Foe) -> void:
	var k := e.k; var at := LivingFoes.world_of(e, _hoop_blow); var aim := LivingFoes.you() - at
	var dir := aim.normalized() if aim.length() > 0.1 else Vector3(sin(e.yaw), 0.0, cos(e.yaw))
	var g := {"e": e, "n": _giant_node(), "p": at + dir * 0.5, "v": dir * float(SAC.speed), "t": 0.0, "hp": float(SAC.hp), "r": float(SAC.r) * 0.3, "d": 0.0, "wob": 0.0}
	(g.n as Node3D).transform = Transform3D(Basis.from_scale(Vector3.ONE * float(g.r)), g.p)
	_giants.push_back(g)
	LivingFx.sfx_near("toy_bub_giant", at, 1.0, 0.1)
	LivingFoes.done(e, 1.5); k.hops = 1 + LivingFoes.rng.randi() % 2; k.puff = 1.0
	k.sac_at = WaltzClock.game_t + LivingFoes.rng.randf_range(SAC_BARS.x, SAC_BARS.y) * WaltzClock.BAR
## its tongue (its tank burst): out to you and back; it hits within reach in front of it on your level
static func _slap(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var p := t.player
	var to := Vector2(p.pos.x - e.pos.x, p.pos.z - e.pos.z); var d := to.length()
	k.tng_t = 0.0; k.tng_l = clampf(d - TONGUE_P.z - Player.R * 0.5, 0.5, float(TONGUE.reach) + 0.3)
	LivingFx.sfx_near("toy_frog_tongue", LivingFoes.world_of(e, TONGUE_P), 1.0, 0.05)
	if LivingFoes.strikes(e, d, to, TONGUE_P.z + float(TONGUE.reach) + Player.R, 0.6, 1.5):
		LivingFoes.hit_you(e, float(TONGUE.dmg), e.pos, 2.5)
	LivingFoes.done(e, 1.0)
## shot in its sac while it swells: it goes down, no giant bubble this time
static func _deflate(e: Enemies.Foe) -> void:
	var k := e.k; LivingFoes.cancel(e); LivingFoes.done(e, 1.0)
	k.sac_at = WaltzClock.game_t + 3.0 * WaltzClock.BAR; k.hops = 1
	LivingFx.sfx_near("toy_bub_pop", LivingFoes.world_of(e, SAC_P), 0.8, 0.05, 0.6)
## its tank has taken TANK_HP: it bursts off its back (a piece of its own), soap everywhere, a few harmless bubbles; no more
## bubbles from it (its wand's film gone), the paper cranes near it wet
static func _burst(e: Enemies.Foe) -> void:
	var t := LivingFoes.tf; var k := e.k; k.burst = true; (e.parts[2] as Dictionary).off = true
	if str(k.verb) == "fan" or str(k.verb) == "sac": LivingFoes.cancel(e); LivingFoes.done(e, 1.0)
	var tank: Node3D = k.tank
	var at := LivingFoes.world_of(e, Vector3(0.0, 1.55, -0.45))
	if t != null: t.near(e)   # (its far mesh was made with its tank on: none from now on)
	if t != null and t.brk != null and is_instance_valid(tank):
		var back := Vector3(-sin(e.yaw), 0.0, -cos(e.yaw)); var b := t.brk
		LivingBreak.piece(b, tank, back * 1.8 + Vector3(0.0, 6.5, 0.0), Vector3(b.rnd(-6.0, 6.0), b.rnd(-3.0, 3.0), b.rnd(-6.0, 6.0)), "metal")
	elif is_instance_valid(tank): tank.visible = false
	(k.film as Node3D).visible = false
	_film_bits(t, at, 1.3, 16)
	for i in 8:
		var a := TAU * i / 8.0
		LivingShots.fire("bubble", null, at + Vector3(cos(a) * 0.3, 0.1, sin(a) * 0.3), Vector3(cos(a) * 1.6, 1.2 + 0.25 * (i % 3), sin(a) * 1.6), {"dmg": 0.0})
	LivingFx.sfx_near("toy_lv_hit_tin", at, 1.0, 0.05, 0.8); LivingFx.sfx_near("toy_bub_pop", at, 0.9, 0.05, 0.75)
	if t != null and t.brk != null:
		for o: Enemies.Foe in t.en.list:
			if o.alive and o.toy and o.type == "origami" and o.pos.distance_to(e.pos) < 5.0: t.brk.wet(o)

## what can be hit where: its sac only while it swells, its tank till it bursts (its giant bubble's: trap_tick)
static func _parts(e: Enemies.Foe) -> void:
	(e.parts[1] as Dictionary).off = float(e.k.swell) < 0.15 or not e.alive
	(e.parts[2] as Dictionary).off = bool(e.k.burst)

# ---------------- its poses ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var now := WaltzClock.game_t; var verb := str(k.verb)
	# the squash of a landing, on a spring
	var sq := float(k.sqz); var sv := float(k.sqz_v)
	sv += (-180.0 * sq - 2.0 * 0.45 * sqrt(180.0) * sv) * dt; sq += sv * dt; k.sqz = sq; k.sqz_v = sv
	# a hop: legs flung out behind and drawn in again, nose up then down; sitting, a crouch on the bar's last beat (in
	# time with the waltz: it bobs on every downbeat, hop or not)
	var ext := 0.0; var pitch := 0.0
	var cr := smoothstep(0.86, 0.99, WaltzClock.bar_f()) if (e.alert and verb == "" and not bool(k.air)) else 0.0
	k.crouch = move_toward(float(k.crouch), cr, dt * 8.0)
	if bool(k.air):
		var u := clampf(float(k.hop_t) / HOP_T, 0.0, 1.0)
		ext = smoothstep(0.0, 0.18, u) * (1.0 - 0.75 * smoothstep(0.45, 0.95, u)); pitch = lerpf(-0.32, 0.22, smoothstep(0.1, 0.9, u))
	else: pitch = 0.07 * float(k.crouch)
	_legs(k, ext, ext)
	# its arm up to blow (fan and giant alike), down again; a puff after it blows
	var bl_to := 1.0 if (verb == "fan" or verb == "sac") else 0.0
	k.blow = move_toward(float(k.blow), bl_to, dt * (5.0 if bl_to > float(k.blow) else 3.0))
	k.puff = maxf(0.0, float(k.puff) - dt * 3.0)
	var bl := smoothstep(0.0, 1.0, float(k.blow))
	(k.arm as Node3D).basis = Basis(_qs_rest.slerp(_qs_blow, bl))
	(k.wrist as Node3D).basis = Basis(_qw_rest.slerp(_qw_blow, bl)) * Basis(Vector3.RIGHT, 0.25 * float(k.puff) * sin(now * 30.0))
	# its throat: breathing, swelling over beats 2 and 3 (before its giant bubble), down again
	var sw_to := 0.0
	if verb == "sac": sw_to = smoothstep(0.0, 1.0, 1.0 - LivingFoes.left(e) / (float(SAC.swell_beats) * WaltzClock.BEAT))
	k.swell = move_toward(float(k.swell), sw_to, dt * (3.0 if sw_to > float(k.swell) else 6.0))
	var br := 0.5 + 0.5 * sin(now * 2.4 + float(k.ph))
	(k.sac as Node3D).scale = Vector3.ONE * lerpf(0.25 + 0.09 * br, 1.0, float(k.swell))
	# its tongue
	_tongue_step(k, dt)
	# a hit: a jolt; its key turning; the whole of it squashed, pitched, crouched
	k.jolt = maxf(0.0, float(k.jolt) - dt * 4.0); var j := float(k.jolt)
	k.key_a = float(k.key_a) + 1.6 * dt; (k.key as Node3D).rotation.x = float(k.key_a)
	var sy := 1.0 - 0.18 * sq - 0.07 * float(k.crouch) + 0.012 * br; var sxz := 1.0 + 0.09 * sq + 0.03 * float(k.crouch)
	var rb := Basis.from_euler(Vector3(pitch + 0.05 * j * sin(now * 41.0), 0.0, 0.07 * j * sin(now * 37.0))) * Basis.from_scale(Vector3(sxz, sy, sxz))
	(k.root as Node3D).transform = Transform3D(rb, Vector3(0.0, -0.03 * float(k.crouch), 0.0))
## its legs: 0 folded as it sits, 1 straight out behind it (each its own: kicking when it is broken)
static func _legs(k: Dictionary, r: float, l: float) -> void:
	for i in 2:
		var x := r if i == 0 else l
		((k.hips as Array)[i] as Node3D).rotation.x = 2.28 * x
		((k.knees as Array)[i] as Node3D).rotation.x = -2.54 * x
		((k.ankles as Array)[i] as Node3D).rotation.x = 2.68 * x
static func _tongue_step(k: Dictionary, dt: float) -> void:
	var tl := 0.0
	if float(k.tng_t) >= 0.0:
		k.tng_t = float(k.tng_t) + dt; var tt := float(k.tng_t); var L := float(k.tng_l)
		if tt < 0.08: tl = L * tt / 0.08
		elif tt < 0.18: tl = L
		elif tt < 0.38: tl = L * (1.0 - (tt - 0.18) / 0.2)
		else: k.tng_t = -1.0
	var tn: Node3D = k.tongue; tn.visible = tl > 0.02
	if tn.visible: (k.tongue_m as Node3D).scale = Vector3(1.0, 1.0, tl); (k.tip as Node3D).position = Vector3(0.0, 0.0, tl)

# ---------------- hit ----------------
## its giant bubble (out where it flies, one of its parts): SAC.hp pops it, a shot wobbles it, nothing of the frog's; its sac
## while it swells: it goes down; its tank: TANK_HP bursts it
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, _dir: Vector3, _weak: bool, part: Dictionary, _cause: String) -> float:
	var k := e.k; var id := str(part.get("id", ""))
	if id == "bubble":
		k.flash = 0.0
		for g: Dictionary in _giants:
			if is_same(g.e, e): g.hp = float(g.hp) - dmg; g.wob = 1.0
		LivingFx.sfx_near("toy_bub_blow", at, 0.3, 0.06, 1.7)
		return -1.0
	if id == "sac" and str(k.verb) == "sac" and float(k.swell) >= 0.15: _deflate(e)
	elif id == "tank" and not bool(k.burst):
		k.tank_hp = float(k.tank_hp) + dmg
		if float(k.tank_hp) >= TANK_HP and e.hp - dmg > 0.0: _burst(e)
	k.jolt = minf(1.0, float(k.jolt) + 0.3 + dmg / 90.0)
	return dmg

## broken or gone: its giant bubbles pop, its small ones are harmless
static func gone(t: ToyFoes, e: Enemies.Foe) -> void:
	for i in range(_giants.size() - 1, -1, -1):
		var g: Dictionary = _giants[i]
		if is_same(g.e, e): _pop_giant(t, g); _giants.remove_at(i)
	(e.parts[3] as Dictionary).off = true; e.k.reach = 0.0
	LivingShots.drop(e)

# ---------------- broken ----------------
## it flips over away from the shot (onto its tank, or right onto its back without it), its legs kicking as its spring runs
## down, its key spinning to a stop (its ratchet ticking slower and slower), bubbles streaming from its tank to the ceiling
static func fell(_b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "flip"
	var lo := LivingFoes.local_of(e, e.pos + d); var sx := 1.0 if lo.x >= 0.0 else -1.0
	var phi := -sx * (2.3 if not bool(k.burst) else 2.9)
	var pts: Array = [Vector3(0.0, 1.24, -0.45), Vector3(0.76, 0.62, -0.2), Vector3(-0.76, 0.62, -0.2), Vector3(0.36, 1.28, 0.63), Vector3(-0.36, 1.28, 0.63),
		Vector3(0.98, 0.46, 0.14), Vector3(-0.98, 0.46, 0.14), Vector3(0.0, 0.83, 1.0)]
	if not bool(k.burst): pts.push_back(Vector3(0.0, 1.97, -0.58)); pts.push_back(Vector3(0.3, 1.5, -0.45)); pts.push_back(Vector3(-0.3, 1.5, -0.45))
	var low := 0.0
	for q: Vector3 in pts: low = minf(low, q.x * sin(phi) + q.y * cos(phi))
	k.flip = phi; k.lift = -low; k.flip_x = sx * 0.45; k.tick_at = 0.0; k.tick_gap = 0.07; k.rises = 0; k.rise_at = 0.35; k.landed = false
	k.tng_t = -1.0; (k.tongue as Node3D).visible = false; (k.sac as Node3D).scale = Vector3.ONE * 0.25
	LivingFx.sfx_near("toy_lv_hit_tin", e.pos + Vector3(0.0, 0.6, 0.0), 0.9, 0.05, 0.9)
	LivingFx.sfx_near("toy_frog_hop", e.pos + Vector3(0.0, 0.6, 0.0), 0.6, 0.05, 0.8)

static func dying(b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; var t := float(k.dt)
	var u := clampf(t / 0.55, 0.0, 1.0); var s := u * u * (3.0 - 2.0 * u)
	var rock := 0.0 if t < 0.55 else 0.18 * exp(-2.5 * (t - 0.55)) * sin(9.0 * (t - 0.55))
	var phi := float(k.flip) * s + rock * signf(float(k.flip))
	(k.root as Node3D).transform = Transform3D(Basis(Vector3.BACK, phi), Vector3(float(k.flip_x) * s, float(k.lift) * s + 0.9 * sin(PI * u), 0.0))
	if t >= 0.55 and not bool(k.landed):
		k.landed = true; LivingFx.sfx_near("toy_lv_hit_tin", e.pos + Vector3(0.0, 0.5, 0.0), 0.8, 0.05, 0.7)
	# its legs kicking, out of step, slower and slower; its arm flailing
	var kick := exp(-0.55 * t)
	_legs(k, 0.35 + 0.35 * sin(TAU * 5.5 * t) * kick, 0.35 + 0.35 * sin(TAU * 5.5 * t + PI) * kick)
	(k.arm as Node3D).basis = Basis(_qs_rest.slerp(_qs_blow, 0.5 + 0.5 * sin(t * 13.0) * kick))
	# its key spinning down, its ratchet's ticks further and further apart
	k.key_a = float(k.key_a) + 14.0 * exp(-0.9 * t) * dt; (k.key as Node3D).rotation.x = float(k.key_a)
	if t >= float(k.tick_at) and t < 3.6:
		LivingFx.sfx_near("toy_mar_clack", e.pos + Vector3(0.0, 0.9, 0.0), 0.4, 0.02, 1.8)
		k.tick_gap = float(k.tick_gap) * 1.18; k.tick_at = t + float(k.tick_gap)
	# bubbles from its tank (if it still has it), up to the ceiling
	if not bool(k.burst) and int(k.rises) < 14 and t >= float(k.rise_at) and is_instance_valid(k.tank as Node3D) and (k.tank as Node3D).is_inside_tree():
		k.rises = int(k.rises) + 1; k.rise_at = t + 0.18
		var top := (k.tank as Node3D).global_transform * Vector3(0.0, 0.95, 0.0)
		var n := LivingShots._take("bubble"); var sz := b.rnd(0.6, 1.3)
		n.transform = Transform3D(Basis.from_scale(Vector3.ONE * sz), top)
		_rise.push_back({"n": n, "p": top, "t": 0.0, "ph": b.rnd(0.0, TAU), "s": sz})
		if int(k.rises) % 4 == 1: LivingFx.sfx_near("toy_bub_blow", top, 0.35, 0.1, 0.8)
	if t > 4.5: LivingBreak.rest(e); return true
	return false

# ---------------- the room's bubbles each frame (LivingFoes.tick) ----------------
## the giant bubbles flying (each one its frog's part where it is, for your shots), the bubble holding you, the bubbles from
## broken frogs' tanks rising
static func trap_tick(t: ToyFoes, dt: float) -> void:
	if not _giants.is_empty(): _giants_step(t, dt)
	if not LivingFoes.trap.is_empty(): _trap_step(t, dt)
	if not _rise.is_empty(): _rise_step(t, dt)

static func _has_giant(e: Enemies.Foe) -> bool:
	for g: Dictionary in _giants:
		if is_same(g.e, e): return true
	return false
static func _giant_node() -> MeshInstance3D:
	var n: MeshInstance3D = null
	while n == null and not _gpool.is_empty():
		var c = _gpool.pop_back()
		if is_instance_valid(c): n = c
	if n == null:
		n = MeshInstance3D.new(); n.mesh = KeepsakeArt.mesh("frog_giant", _giant_mesh, 0); n.material_override = LivingFx.film_mat()
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; LivingShots._root().add_child(n)
	n.visible = true; return n
static func _giant_back(n) -> void:
	if n != null and is_instance_valid(n): (n as Node3D).visible = false; _gpool.push_back(n)

static func _giants_step(t: ToyFoes, dt: float) -> void:
	var p := t.player
	for i in range(_giants.size() - 1, -1, -1):
		var g: Dictionary = _giants[i]; var e: Enemies.Foe = g.e
		g.t = float(g.t) + dt; g.wob = maxf(0.0, float(g.wob) - dt * 3.0)
		var r := float(SAC.r) * lerpf(0.3, 1.0, smoothstep(0.0, 0.3, float(g.t))); g.r = r
		var v: Vector3 = g.v; var p0: Vector3 = g.p; var p1 := p0 + v * dt
		g.d = float(g.d) + v.length() * dt
		var out := float(g.hp) <= 0.0 or float(g.t) > 7.0 or float(g.d) > 34.0 or not e.alive or e.g == null or not is_instance_valid(e.g)
		if not out and LivingShots._wall(p0, p1, r * 0.7): out = true
		if not out and p != null and _touch(p, p1, r):
			if LivingFoes.trap.is_empty() and p.hp > 0.0 and not p.held and not p.out and p.invuln <= 0.0 and not p.slip(p1) and not p.resists("거품"):   # (slipped, or 룬 갑주 on: it bursts beside you)
				_catch(t, g); _giants.remove_at(i); _part_off(e); continue
			out = true
		if out: _pop_giant(t, g); _giants.remove_at(i); _part_off(e); continue
		g.p = p1
		var n: MeshInstance3D = g.n
		if is_instance_valid(n):
			var q := 1.0 + 0.05 * sin(float(g.t) * 7.0) + 0.12 * float(g.wob) * sin(float(g.t) * 31.0)
			n.transform = Transform3D(Basis.from_scale(Vector3(q, 1.0 / q, q) * r), p1)
		var bp: Dictionary = e.parts[3]; bp.off = false; bp.o = LivingFoes.local_of(e, p1); bp.r = r / maxf(e.scale, 0.01)
		e.k.reach = Vector2(p1.x - e.pos.x, p1.z - e.pos.z).length() + r + 1.0
static func _part_off(e: Enemies.Foe) -> void:
	if e == null or e.parts.size() < 4: return
	(e.parts[3] as Dictionary).off = true; e.k.reach = 0.0
## whether a bubble at at (radius r) reaches you: your body a capsule
static func _touch(p: Player, at: Vector3, r: float) -> bool:
	var ry := clampf(at.y, p.pos.y + Player.R, p.pos.y + Player.HEIGHT - Player.R)
	return Vector3(at.x - p.pos.x, at.y - ry, at.z - p.pos.z).length() < r * 0.8 + Player.R
static func _pop_giant(t: ToyFoes, g: Dictionary) -> void:
	var at: Vector3 = g.p
	LivingFx.sfx_near("toy_bub_pop", at, 0.95, 0.05, 0.7)
	_film_bits(t, at, float(g.r), 18)
	_giant_back(g.n)
## the film's specks when a bubble pops, every colour of it
static func _film_bits(t: ToyFoes, at: Vector3, spd: float, n: int) -> void:
	var b: ToyBreak = t.brk if t != null else null
	if b == null or b._made >= ToyBreak.BURST: return
	for i in n:
		var c := Color.from_hsv(b.rnd(0.0, 1.0), 0.35, 1.0, 0.75)
		var o := Vector3(b.rnd(-1.0, 1.0), b.rnd(-0.6, 1.0), b.rnd(-1.0, 1.0))
		b.bit(at + o * 0.3 * spd, c, b.rnd(0.3, 0.6), o * 1.6 * spd, 0.03, 0.012, 5.0, true)

## the giant bubble reaches you: you are in it (Player.held: you only look about, and shoot)
static func _catch(t: ToyFoes, g: Dictionary) -> void:
	var p := t.player; var guns = t.game.guns if t.game != null else null
	p.held = true; p.vel = Vector3.ZERO
	LivingFoes.trap = {"t": 0.0, "shots0": int(guns.shots) if guns != null else 0, "melee": bool(guns.melee_on) if guns != null else false, "by": g.e}
	_giant_back(g.n)
	LivingFx.sfx("toy_bub_trap", 1.0, p.pos + Vector3(0.0, 1.0, 0.0))
## held in it: up TRAP.rise m a second (the ceiling or something over you pops it) for up to TRAP.max s; TRAP.shots of your
## shots or a swing of the ruler pop it; the room's sounds muffled, its film round the edge of your view
static func _trap_step(t: ToyFoes, dt: float) -> void:
	var tr: Dictionary = LivingFoes.trap; var p := t.player
	if p == null: _release(t); return
	tr.t = float(tr.t) + dt
	var guns = t.game.guns if t.game != null else null
	var shots := int(guns.shots) if guns != null else 0; var melee := bool(guns.melee_on) if guns != null else false
	var free := p.hp <= 0.0 or not p.held or float(tr.t) >= float(TRAP.max) or shots - int(tr.shots0) >= int(TRAP.shots) or (melee and not bool(tr.melee))
	tr.melee = melee
	if not free:
		var up := float(TRAP.rise) * dt
		var top := minf(Phys.ceil_at(p.pos.x, p.pos.y, p.pos.z, Player.R, Player.HEIGHT), ToyLiving.WALL_H)
		if p.pos.y + Player.HEIGHT + 0.3 + up >= top: free = true
		else: p.pos.y += up
	if free: _release(t); return
	p.vel = Vector3.ZERO
	Snd.sfx_lowpass(900.0)
	var n := _inside(); var cam := t.en.get_viewport().get_camera_3d() if t.en.is_inside_tree() else null
	n.visible = true; n.global_position = cam.global_position if cam != null else p.pos + Vector3(0.0, Player.EYE, 0.0)
	LivingFx.film_inside().set_shader_parameter("k", minf(1.0, float(tr.t) / 0.15) * (0.6 if (LivingFx.cur != null and LivingFx.cur.flash_less) else 1.0))
## out of it: down you come (unhurt), its film in specks round you
static func _release(t: ToyFoes) -> void:
	var tr: Dictionary = LivingFoes.trap
	LivingFoes.trap = {}
	if _in != null and is_instance_valid(_in): _in.visible = false
	Snd.sfx_lowpass(20000.0)
	var p: Player = t.player if t != null else null
	if p == null or tr.is_empty(): return
	p.held = false; p.vel = Vector3.ZERO; p.grounded = false
	var at := p.pos + Vector3(0.0, 1.0, 0.0)
	LivingFx.sfx("toy_bub_pop", 1.0, at, 0.7)
	_film_bits(t, at, 1.4, 18)
static func _inside() -> MeshInstance3D:
	if _in == null or not is_instance_valid(_in):
		var sm := SphereMesh.new(); sm.radius = 0.4; sm.height = 0.8; sm.radial_segments = 24; sm.rings = 12
		_in = MeshInstance3D.new(); _in.mesh = sm; _in.material_override = LivingFx.film_inside()
		_in.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; LivingShots._root().add_child(_in)
	return _in
## the bubble round you now (Hud): {shots (of yours still to pop it), left (seconds)}, or {} if none
static func trap_left(t: ToyFoes) -> Dictionary:
	var tr: Dictionary = LivingFoes.trap
	if tr.is_empty(): return {}
	var guns = t.game.guns if (t != null and t.game != null) else null
	var shots := int(guns.shots) if guns != null else 0
	return {"shots": maxi(0, int(TRAP.shots) - (shots - int(tr.shots0))), "left": maxf(0.0, float(TRAP.max) - float(tr.t))}

## the bubbles from a broken frog's tank: up, wobbling, popping on the ceiling or on what is over them
static func _rise_step(t: ToyFoes, dt: float) -> void:
	for i in range(_rise.size() - 1, -1, -1):
		var b: Dictionary = _rise[i]; b.t = float(b.t) + dt
		var p0: Vector3 = b.p; var tt := float(b.t); var ph := float(b.ph)
		var p1 := p0 + Vector3(sin(tt * 2.1 + ph) * 0.35, 2.6, cos(tt * 1.7 + ph) * 0.35) * dt
		if p1.y > ToyLiving.WALL_H - 0.6 or tt > 20.0 or LivingShots._wall(p0, p1, 0.15):
			LivingFx.sfx_near("toy_bub_pop", p0, 0.3, 0.09, 1.2); _film_bits(t, p0, 0.5, 3)
			LivingShots._give("bubble", b.n); _rise.remove_at(i); continue
		b.p = p1
		var n: MeshInstance3D = b.n
		if is_instance_valid(n):
			var q := 1.0 + 0.06 * sin(tt * 8.0 + ph); n.transform = Transform3D(Basis.from_scale(Vector3(q, 1.0 / q, q) * float(b.s)), p1)
