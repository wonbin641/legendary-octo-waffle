class_name JetNear
## The light fighter parked on 최종장1's apron ((다음 버전)): what the opening film's first picture has ten metres from the lens, so with what
## one sees of it from there: its intakes under their red covers, a seat under the glass, the joints of its skin, the air force's mark and words, its legs
## and their doors, the tank under its belly, chocks and a ladder. Its outside only, by eye, its number made up. +z the nose, +x its left, y up, its wheels
## at 0. Further off than FAR (the gunner's seat is) the same aeroplane plainly made stands in for it (`plain`). What it keeps the sun off is drawn
## beforehand (`shade`), and the ground's shader lays that under each.

const FAR := 128.0
const BOX := AABB(Vector3(-4.2, -0.1, -7.1), Vector3(8.4, 4.3, 15.2))      # (the same for all that is drawn of it: how far off a thing is, is reckoned to the middle of its box, and one goes just as the other comes)
const P := AirbaseArt.PLAIN; const SK := AirbaseArt.SKIN; const MK := AirbaseArt.MARK
const UP := Color("7d878e"); const DN := Color("a9b1b5"); const H := 1.62
## its body: [z, y, half wide, half high, how square (2: an ellipse)]
const BODY := [[7.20, -0.12, 0.012, 0.012, 2.0], [6.95, -0.12, 0.092, 0.086, 2.0], [6.30, -0.10, 0.215, 0.205, 2.0], [5.50, -0.07, 0.335, 0.330, 2.0], [4.70, -0.05, 0.430, 0.430, 2.1], [4.00, -0.04, 0.480, 0.500, 2.2], [3.20, -0.03, 0.510, 0.550, 2.3], [2.40, 0.00, 0.545, 0.585, 2.4], [1.60, 0.04, 0.610, 0.635, 2.5],
	[0.80, 0.06, 0.730, 0.645, 2.7], [0.00, 0.05, 0.850, 0.620, 2.9], [-1.40, 0.03, 0.880, 0.585, 3.0], [-2.60, 0.03, 0.835, 0.555, 2.9], [-4.00, 0.05, 0.835, 0.535, 2.9], [-5.40, 0.07, 0.745, 0.475, 2.7], [-6.45, 0.08, 0.640, 0.395, 2.7]]
## the glass: [z, half wide, its sill, its top]; and the hump behind it, down to its back
const DOME := [[4.74, 0.040, 0.380, 0.400], [4.45, 0.205, 0.390, 0.570], [4.05, 0.300, 0.410, 0.790], [3.60, 0.340, 0.430, 0.950], [3.10, 0.352, 0.455, 1.025], [2.60, 0.345, 0.490, 1.015], [2.05, 0.310, 0.540, 0.930]]
const HUMP := [[2.05, 0.310, 0.540, 0.930], [1.60, 0.275, 0.590, 0.860], [1.00, 0.215, 0.640, 0.785], [0.30, 0.130, 0.640, 0.710], [-0.30, 0.040, 0.640, 0.655]]
## the intakes' trunks, each against a side of it, as its body is given; and how far out
const TRUNK := [[2.32, 0.0, 0.185, 0.345, 3.0], [1.70, 0.0, 0.210, 0.385, 3.0], [1.00, 0.01, 0.205, 0.420, 3.0], [0.30, 0.02, 0.165, 0.440, 3.0], [-0.50, 0.03, 0.060, 0.420, 3.0]]; const OUT := Vector3(0.745, -0.02, 0.0)
## its wing (and its fin): where its leading edge begins at the root and the tip, how deep it is there, how thick; from, to
const WING := [1.05, -0.75, 3.45, 0.95, 0.165, 0.050, 0.80, 4.00]; const FIN := [-2.70, -5.05, 3.30, 1.15, 0.150, 0.050, 0.55, 2.45]
const PROF := [[0.0, 0.0], [0.03, 0.34], [0.12, 0.76], [0.32, 1.0], [0.62, 0.72], [1.0, 0.03]]
const FONT := "res://fonts/ibmplexsanskr_IBMPlexSansKR-Bold.ttf"
const LADDER_Z := 3.30
const LADDER := [Vector3(1.28, 0, 3.11), Vector3(0.53, 1.98, 3.11), Vector3(1.28, 0, 3.49), Vector3(0.53, 1.98, 3.49), Vector3(1.21, 0.19, 3.11), Vector3(1.21, 0.19, 3.49), Vector3(1.11, 0.46, 3.11), Vector3(1.11, 0.46, 3.49), Vector3(1.01, 0.72, 3.11), Vector3(1.01, 0.72, 3.49), Vector3(0.91, 0.99, 3.11), Vector3(0.91, 0.99, 3.49), Vector3(0.80, 1.26, 3.11), Vector3(0.80, 1.26, 3.49), Vector3(0.70, 1.53, 3.11), Vector3(0.70, 1.53, 3.49), Vector3(0.60, 1.79, 3.11), Vector3(0.60, 1.79, 3.49)]      # (its shade: two by two)
static var _m := {}; static var _glass: Shader = null
static func forget() -> void: _m.clear()

# ---------------- its shape ----------------
## the sections of a body with `per` for each one given, smoothly from one to the next
static func fair(secs: Array, per: int) -> Array:
	var out: Array = []
	for i in secs.size() - 1:
		var a: Array = secs[maxi(i - 1, 0)]; var b: Array = secs[i]; var c: Array = secs[i + 1]; var d: Array = secs[mini(i + 2, secs.size() - 1)]
		for j in per:
			var t := float(j) / per; var dz: float = c[0] - b[0]; var q := [lerpf(b[0], c[0], t)]
			for k in range(1, b.size()): q.push_back(hermite(b[k], (c[k] - a[k]) / (c[0] - a[0]) * dz, c[k], (d[k] - b[k]) / (d[0] - b[0]) * dz, t))
			out.push_back(q)
	out.push_back(secs[-1]); return out
static func hermite(p: float, m: float, q: float, n: float, t: float) -> float:
	var t2 := t * t; var t3 := t2 * t; return (2.0 * t3 - 3.0 * t2 + 1.0) * p + (t3 - 2.0 * t2 + t) * m + (3.0 * t2 - 2.0 * t3) * q + (t3 - t2) * n
static func cut(L: Array, z: float) -> Array:
	for i in L.size() - 1:
		if z <= L[i][0] and z >= L[i + 1][0]:
			var t := inverse_lerp(L[i][0], L[i + 1][0], z); var q := [z]; for k in range(1, L[i].size()): q.push_back(lerpf(L[i][k], L[i + 1][k], t))
			return q
	return L[0] if z > L[0][0] else L[-1]
## a place on its side (s: +1 its left), at z and as high as y, a little off the skin; and the way out from there
static func side(L: Array, z: float, y: float, s: float, off := 0.006) -> Array:
	var f := func(zz: float, yy: float) -> Vector3: var q := cut(L, zz); var v := clampf(absf(yy - q[1]) / q[3], 0.0, 0.999); return Vector3(s * q[2] * pow(1.0 - pow(v, q[4]), 1.0 / q[4]), yy, zz)
	var p: Vector3 = f.call(z, y); var n: Vector3 = ((f.call(z + 0.02, y) as Vector3) - p).cross((f.call(z, y + 0.02) as Vector3) - p).normalized(); if n.x * s < 0.0: n = -n
	return [p + n * off, n]
## how thick a wing is `d` metres behind its leading edge, `u` (0..1) of the way out along it (half of it: from its middle to its skin)
static func skin(W: Array, u: float, d: float) -> float:
	var f := clampf(d / lerpf(W[2], W[3], u), 0.0, 1.0); var h := 0.0
	for i in PROF.size() - 1: if f >= PROF[i][0]: h = lerpf(PROF[i][1], PROF[i + 1][1], inverse_lerp(PROF[i][0], PROF[i + 1][0], f))
	return h * lerpf(W[4], W[5], u) * 0.5
## an arch from sill to sill
static func arch(q: Array, n: int, out := 0.0) -> PackedVector3Array:
	var r := PackedVector3Array()
	for j in n + 1: var a := PI * j / n; r.push_back(Vector3(signf(cos(a)) * pow(absf(cos(a)), 0.86) * (q[1] + out), q[2] + pow(sin(a), 0.86) * (q[3] - q[2] + out), q[0]))
	return r
## a chock on the ground, its slope to the wheel (`to`: +1 the wheel is behind it)
static func _wedge(k: ArtKit, at: Vector3, w: float, to: float) -> void:
	var p := func(x: float, y: float, z: float) -> Vector3: return at + Vector3(x * w * 0.5, y, z * to)
	k.quad(p.call(-1, 0, -0.10), p.call(1, 0, -0.10), p.call(1, 0.14, 0.03), p.call(-1, 0.14, 0.03), Vector3(0, 0.68, -0.73 * to)); k.quad(p.call(-1, 0.14, 0.03), p.call(1, 0.14, 0.03), p.call(1, 0.14, 0.07), p.call(-1, 0.14, 0.07), Vector3.UP)
	k.quad(p.call(-1, 0.14, 0.07), p.call(1, 0.14, 0.07), p.call(1, 0, 0.09), p.call(-1, 0, 0.09), Vector3(0, 0.14, 0.99 * to)); for x: float in [-1.0, 1.0]: k.quad(p.call(x, 0, -0.10), p.call(x, 0.14, 0.03), p.call(x, 0.14, 0.07), p.call(x, 0, 0.09), Vector3(x, 0, 0))
static func plate(k: ArtKit, at: Vector3, size: Vector3, turn := Vector3.ZERO) -> void: k.at(at, turn); k.rbox(size, Vector3.ZERO, 0.004, 1); k.pop()
static func wheel(k: ArtKit, at: Vector3, r: float, w: float, fine: bool) -> void:
	k.at(at, Vector3(0, 0, PI / 2)); k.paint("17181a", 0.0, 0.88, P)
	if fine:
		var e := w * 0.5; k.lathe(PackedVector2Array([Vector2(r * 0.60, -e * 0.92), Vector2(r * 0.80, -e), Vector2(r * 0.95, -e * 0.72), Vector2(r, -e * 0.25), Vector2(r, e * 0.25), Vector2(r * 0.95, e * 0.72), Vector2(r * 0.80, e), Vector2(r * 0.60, e * 0.92)]), 30)
		k.paint("c4c8c8", 0.4, 0.42, P); k.at(Vector3(0, -e * 0.86, 0)); k.cyl(r * 0.61, r * 0.61, w * 0.86, 22); k.pop(); k.paint("6b7073", 0.5, 0.45, P); k.at(Vector3(0, -e * 1.05, 0)); k.cyl(r * 0.20, r * 0.20, w * 1.05, 14); k.pop()
		k.paint("3a3d40", 0.3, 0.6, P)
		for i in 8: var a := TAU * i / 8.0; k.at(Vector3(cos(a) * r * 0.42, -e * 0.90, sin(a) * r * 0.42)); k.cyl(r * 0.055, r * 0.055, w * 0.90, 6); k.pop()
	else: k.at(Vector3(0, -w * 0.5, 0)); k.cyl(r, r, w, 12); k.pop()
	k.pop()

static func _shape(k: ArtKit, fine: bool, flies := false) -> void:
	var L := fair(BODY, 4 if fine else 1); var n := 40 if fine else 18; var from := k.vs.size(); JetArt.body(k, L, UP, DN, n); _skin(k, from, 0)
	# the hump behind the glass
	k.paint(UP, 0.12, 0.5, SK); var rings: Array = []
	for q: Array in fair(HUMP, 3 if fine else 1): rings.push_back(arch(q, 16 if fine else 8))
	k.grid(rings, false, true, [], PackedFloat32Array(), false, Vector3.UP)
	for s: float in [-1.0, 1.0]:
		# the intakes: a trunk against its side, open in front
		from = k.vs.size(); k.at(Vector3(s * OUT.x, OUT.y, 0))
		var T := fair(TRUNK, 3 if fine else 1); rings = []; var m := 28 if fine else 12
		for q: Array in T: rings.push_back(_ring(q, m))
		k.paint(UP, 0.12, 0.5, SK); k.grid(rings, true, true)
		for i in range(from, k.vs.size()): if k.ns[i].y < -0.12: k.cs[i] = Color(DN, 0.0)
		if fine:       # (its lip turned in, dark inside, and the cover in it)
			k.paint("8d969b", 0.25, 0.4, P); k.grid([_ring([2.32, 0, 0.185, 0.345, 3.0], m), _ring([2.345, 0, 0.176, 0.336, 3.0], m), _ring([2.33, 0, 0.164, 0.324, 3.0], m)], true, true); k.paint("14171a", 0.0, 0.9, P); rings = []
			for q: Array in [[2.33, 0, 0.164, 0.324, 3.0], [2.10, 0, 0.158, 0.318, 3.0]]: rings.push_back(_ring(q, m))
			var N: Array = []
			for r: PackedVector3Array in rings: var row := PackedVector3Array(); for v in r: row.push_back(-Vector3(v.x, v.y, 0).normalized()); N.push_back(row)
			k.grid(rings, true, true, N)
			k.paint("b02a1f", 0.0, 0.82, P); k.cap(_ring([2.235, 0, 0.158, 0.318, 3.0], m), Vector3(0, 0, -9)); k.paint("e6e2d6", 0.0, 0.8, P); k.quad(Vector3(-0.13, 0.03, 2.24), Vector3(0.13, 0.03, 2.24), Vector3(0.13, 0.085, 2.24), Vector3(-0.13, 0.085, 2.24), Vector3.BACK)
			k.paint("b8281c", 0.0, 0.85, P); var rib: Array = []
			for i in 7: var t := i / 6.0; var bz := 2.345 + 0.05 * sin(t * 4.2) + 0.015; rib.push_back(PackedVector3Array([Vector3(-0.030 + 0.03 * sin(t * 3.0), -0.27 - t * 0.52, bz), Vector3(0.030 + 0.03 * sin(t * 3.0), -0.27 - t * 0.52, bz + 0.012 * sin(t * 6.0))]))
			k.sheet(rib, Vector3.BACK)
		else: k.paint("7a221b", 0.0, 0.85, P); k.cap(rings[0], Vector3(0, 0, -9))
		k.pop()
		if fine: k.paint(UP, 0.15, 0.5, P); plate(k, Vector3(s * 0.548, -0.02, 2.24), Vector3(0.014, 0.62, 0.56))
		# wings, the strake before each, tailplanes
		from = k.vs.size(); JetArt.wing(k, [Vector3(s * WING[6], -0.19, WING[0]), WING[2], WING[4]], [Vector3(s * WING[7], -0.20, WING[1]), WING[3], WING[5]], UP, DN); _skin(k, from, 1)
		JetArt.wing(k, [Vector3(s * 0.88, -0.180, 1.98), 1.5, 0.05], [Vector3(s * 1.46, -0.190, 0.66), 0.3, 0.03], UP, DN); from = k.vs.size(); JetArt.wing(k, [Vector3(s * 0.74, -0.02, -4.55), 1.95, 0.11], [Vector3(s * 2.15, -0.13, -5.90), 0.80, 0.04], UP, DN); _skin(k, from, 3)
		k.at(Vector3(s * 4.05, -0.20, 0)); JetArt.body(k, [[0.75, 0, 0.012, 0.012], [0.45, 0, 0.055, 0.060], [-1.75, 0, 0.055, 0.060], [-2.05, 0, 0.012, 0.012]], DN, DN, 12 if fine else 6); k.pop()
		# the nozzles
		k.paint("4a4540", 0.75, 0.36, P); k.at(Vector3(s * 0.33, 0.08, -6.35), Vector3(-PI / 2, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.300, -0.10), Vector2(0.305, 0.12), Vector2(0.275, 0.42), Vector2(0.235, 0.66)]), 24 if fine else 10)
		k.paint("0b0b0c", 0.0, 0.95, P); k.at(Vector3(0, 0.60, 0)); k.cyl(0.236, 0.236, 0.002, 20 if fine else 10); k.pop(); k.pop()
	k.paint("2a2b2c", 0.5, 0.5, P); k.cap(_ring(BODY[-1], n), Vector3(0, 0, 9))
	from = k.vs.size(); JetArt.wing(k, [Vector3(0, FIN[6], FIN[0]), FIN[2], FIN[4]], [Vector3(0, FIN[7], FIN[1]), FIN[3], FIN[5]], UP, UP, Vector3.RIGHT); _skin(k, from, 2); JetArt.wing(k, [Vector3(0, 0.50, -1.30), 2.2, 0.10], [Vector3(0, 0.98, -3.25), 0.4, 0.05], UP, UP, Vector3.RIGHT)
	# the squadron's band and the dark cap of its fin
	for q: Array in [[2.02, 2.16, Color("23406e")], [2.17, 2.215, Color("d9b13a")], [2.36, 2.462, Color("33393c")]]:
		var a: float = inverse_lerp(FIN[6], FIN[7], q[0]); var b: float = inverse_lerp(FIN[6], FIN[7], q[1])
		JetArt.wing(k, [Vector3(0, q[0], lerpf(FIN[0], FIN[1], a) + 0.006), lerpf(FIN[2], FIN[3], a) + 0.012, lerpf(FIN[4], FIN[5], a) + 0.010], [Vector3(0, q[1], lerpf(FIN[0], FIN[1], b) + 0.006), lerpf(FIN[2], FIN[3], b) + 0.012, lerpf(FIN[4], FIN[5], b) + 0.010], q[2], q[2], Vector3.RIGHT)
	if not flies: _legs(k, fine)
	# the tank under its belly
	k.at(Vector3(0, -0.965, 0)); JetArt.body(k, fair([[2.70, 0, 0.012, 0.012, 2.0], [2.35, 0, 0.120, 0.120, 2.0], [1.55, 0, 0.245, 0.245, 2.0], [0.60, 0, 0.280, 0.280, 2.0], [-0.60, 0, 0.275, 0.275, 2.0], [-1.70, 0, 0.175, 0.175, 2.0], [-2.30, 0, 0.030, 0.030, 2.0]], 3 if fine else 1), Color("b9bfc1"), Color("b9bfc1"), 22 if fine else 8, 0.45)
	if fine: for a: float in [PI * 0.25, PI * 0.75, -PI * 0.5]: k.at(Vector3.ZERO, Vector3(0, 0, a)); JetArt.wing(k, [Vector3(0.12, 0, -1.55), 0.62, 0.02], [Vector3(0.44, 0, -1.90), 0.34, 0.01], Color("b9bfc1"), Color("b9bfc1")); k.pop()
	k.pop(); k.paint(DN, 0.12, 0.5, P); plate(k, Vector3(0, -0.62, 0.35), Vector3(0.07, 0.20, 1.25))
static func _ring(q: Array, n: int) -> PackedVector3Array:
	var r := PackedVector3Array(); var pw: float = 2.0 / q[4]
	for j in n: var a := TAU * j / n; r.push_back(Vector3(signf(cos(a)) * pow(absf(cos(a)), pw) * q[2], q[1] + signf(sin(a)) * pow(absf(sin(a)), pw) * q[3], q[0]))
	return r
static func _skin(k: ArtKit, from: int, part: int) -> void: for i in range(from, k.u2.size()): k.u2[i] = Vector2(SK, part)

## its legs, wheels and the doors they fold behind
static func _legs(k: ArtKit, fine: bool) -> void:
	for s: float in [-1.0, 1.0]:
		k.paint("c9cdcd", 0.35, 0.42, P); BaseKit.rod(k, Vector3(s * 1.22, -0.26, -0.78), Vector3(s * 1.60, -1.02, -0.84), 0.062)
		if fine:
			k.paint("e3e6e6", 0.85, 0.16, P); BaseKit.rod(k, Vector3(s * 1.59, -1.00, -0.84), Vector3(s * 1.665, -1.27, -0.85), 0.040); k.paint("b7bbbb", 0.35, 0.45, P); BaseKit.rod(k, Vector3(s * 0.86, -0.34, -0.80), Vector3(s * 1.50, -0.88, -0.83), 0.030); BaseKit.rod(k, Vector3(s * 1.655, -1.34, -0.85), Vector3(s * 1.80, -1.34, -0.85), 0.045)
			BaseKit.rod(k, Vector3(s * 1.60, -0.98, -0.74), Vector3(s * 1.64, -1.12, -0.62), 0.016); BaseKit.rod(k, Vector3(s * 1.64, -1.12, -0.62), Vector3(s * 1.67, -1.29, -0.74), 0.016)
			k.paint(DN, 0.12, 0.5, P); plate(k, Vector3(s * 1.565, -0.66, -0.80), Vector3(0.022, 0.70, 0.46), Vector3(0, 0, s * 0.46)); k.paint("26292b", 0.0, 0.9, P); BaseKit.rod(k, Vector3(s * 1.30, -0.36, -0.72), Vector3(s * 1.63, -1.26, -0.78), 0.012)
			k.paint("d8a51c", 0.0, 0.7, P); for z: float in [-0.44, -1.26]: _wedge(k, Vector3(s * 1.79, -H, z), 0.36, 1.0 if z > -0.8 else -1.0)
		wheel(k, Vector3(s * 1.79, -1.34, -0.85), 0.28, 0.175, fine)
	k.paint("c9cdcd", 0.35, 0.42, P); BaseKit.rod(k, Vector3(0, -0.42, 4.12), Vector3(0, -1.06, 4.30), 0.050)
	if fine:
		k.paint("e3e6e6", 0.85, 0.16, P); BaseKit.rod(k, Vector3(0, -1.04, 4.295), Vector3(0, -1.24, 4.35), 0.032); k.paint("b7bbbb", 0.35, 0.45, P); BaseKit.rod(k, Vector3(0, -0.40, 3.45), Vector3(0, -0.90, 4.24), 0.024); for s: float in [-1.0, 1.0]: BaseKit.rod(k, Vector3(s * 0.085, -1.22, 4.34), Vector3(s * 0.085, -1.41, 4.40), 0.020)
		BaseKit.rod(k, Vector3(-0.09, -1.23, 4.34), Vector3(0.09, -1.23, 4.34), 0.026); k.paint(DN, 0.12, 0.5, P); for s: float in [-1.0, 1.0]: plate(k, Vector3(s * 0.185, -0.66, 3.98), Vector3(0.014, 0.34, 0.92), Vector3(0, 0, s * 0.16))
		k.paint("e9edf0", 0.2, 0.15, P); k.at(Vector3(0, -0.86, 4.32), Vector3(PI / 2, 0, 0)); k.cyl(0.075, 0.085, 0.05, 16); k.pop()
	wheel(k, Vector3(0, -1.41, 4.40), 0.21, 0.13, fine)

# ---------------- what stands on the apron ----------------
## the aeroplane as it is seen from near by
static func mesh() -> ArrayMesh:
	if _m.has("near"): return _m.near
	var k := ArtKit.new(); k.at(Vector3(0, H, 0)); _shape(k, true); var L := fair(BODY, 4); var T := fair(TRUNK, 3)
	# under the glass: its sill's coaming, the seat, the panel's hood
	k.paint("15181a", 0.0, 0.85, P); var rows: Array = []
	for i in 15:
		var z := lerpf(4.66, 2.02, i / 14.0); var q := cut(fair(DOME, 2), z); var r := PackedVector3Array()
		for j in 9: var x := lerpf(-0.96, 0.96, j / 8.0) * float(q[1]); var b := cut(L, z); r.push_back(Vector3(x, b[1] + b[3] * pow(1.0 - pow(absf(x) / b[2], b[4]), 1.0 / b[4]) + 0.010, z))
		rows.push_back(r)
	k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3.UP); k.ball(Vector3(0, 0.50, 3.92), Vector3(0.245, 0.185, 0.30), 18, 8)
	k.paint("22272a", 0.2, 0.6, P); k.at(Vector3(0, 0.70, 2.46), Vector3(-0.24, 0, 0)); k.rbox(Vector3(0.40, 0.42, 0.13), Vector3.ZERO, 0.03, 2); k.paint("4a4b3c", 0.0, 0.9, P); k.rbox(Vector3(0.30, 0.36, 0.05), Vector3(0, -0.02, 0.075), 0.02, 2); k.paint("2c3033", 0.15, 0.65, P); k.rbox(Vector3(0.24, 0.13, 0.13), Vector3(0, 0.215, 0.02), 0.03, 2)
	k.paint("d8b21f", 0.0, 0.6, P); for s: float in [-1.0, 1.0]: k.at(Vector3(s * 0.05, 0.265, 0.095), Vector3(PI / 2 - 0.3, 0, 0)); k.torus(0.036, 0.009, 14, 6); k.pop()
	k.pop(); k.paint("3b4043", 0.3, 0.5, P); for z: float in [4.05, 2.05]: k.tube(arch(cut(DOME, z), 18, 0.004), 0.021 if z > 3.0 else 0.030, 6)
	for s: float in [-1.0, 1.0]:
		var rail := PackedVector3Array(); for q: Array in fair(DOME, 2): rail.push_back(Vector3(s * (q[1] + 0.004), q[2] + 0.004, q[0]))
		k.tube(rail, 0.017, 6)
	k.at(Vector3(-0.13, 0.80, 3.86)); k.rbox(Vector3(0.05, 0.05, 0.10), Vector3.ZERO, 0.01, 1); k.pop()
	# probe, aerials, lamps
	k.paint("c2c7c8", 0.4, 0.4, P); k.tube(PackedVector3Array([Vector3(0, -0.12, 7.16), Vector3(0, -0.12, 7.62), Vector3(0, -0.12, 8.02)]), [0.022, 0.015, 0.010], 8); k.paint("30363a", 0.0, 0.6, P); JetArt.wing(k, [Vector3(0, 0.66, 0.15), 0.36, 0.03], [Vector3(0, 0.98, -0.12), 0.20, 0.015], Color("e4e6e2"), Color("e4e6e2"), Vector3.RIGHT); JetArt.wing(k, [Vector3(0, -0.56, 3.55), 0.26, 0.03], [Vector3(0, -0.72, 3.45), 0.16, 0.015], Color("3a4044"), Color("3a4044"), Vector3.RIGHT)
	k.paint("b3221a", 0.1, 0.15, P); k.ball(Vector3(0, 0.625, -0.95), Vector3(0.055, 0.07, 0.08), 12, 6); k.ball(Vector3(4.06, -0.13, -0.15), Vector3(0.025, 0.025, 0.06), 8, 5); k.paint("1f8a4c", 0.1, 0.15, P); k.ball(Vector3(-4.06, -0.13, -0.15), Vector3(0.025, 0.025, 0.06), 8, 5)
	# the marks: on both sides, and one wing above and one below
	for s: float in [-1.0, 1.0]:
		k.paint("23282b", 0.0, 0.6, P); _words(k, "대한민국 공군", 0.190, func(q: Vector2) -> Array: var g := side(T, 1.36 - s * q.x, 0.150 + q.y, s, 0.004); return [g[0] + Vector3(s * OUT.x, OUT.y, 0), g[1]])
		k.paint("c5281c", 0.0, 0.6, P); var tri: Array = []; for q: Vector2 in [Vector2(-0.10, 0.075), Vector2(0.10, 0.075), Vector2(0, -0.085)]: tri.push_back(side(L, 2.62 - s * q.x, 0.21 + q.y, s, 0.004))
		k._tri(k._v(tri[0][0], tri[0][1]), k._v(tri[1][0], tri[1][1]), k._v(tri[2][0], tri[2][1])); k.paint("e8e4d8", 0.0, 0.6, P); tri = []; for q: Vector2 in [Vector2(-0.055, 0.045), Vector2(0.055, 0.045), Vector2(0, -0.045)]: tri.push_back(side(L, 2.62 - s * q.x, 0.21 + q.y, s, 0.008))
		k._tri(k._v(tri[0][0], tri[0][1]), k._v(tri[1][0], tri[1][1]), k._v(tri[2][0], tri[2][1]))
		k.paint("cfd98f", 0.0, 0.5, P); for q: Array in [[4.35, -0.02, 0.62, 0.055], [-4.55, 0.10, 0.80, 0.055]]: _strip(k, L, s, q[0], q[1], q[2], q[3])      # (the pale strips that glow at night)
	_marks(k, L, true)
	# a ladder at its left
	k.paint("d3a11b", 0.15, 0.55, P); var foot := Vector3(1.28, -H, LADDER_Z); var head := Vector3(0.53, 0.36, LADDER_Z)
	for z: float in [-0.19, 0.19]: k.tube(PackedVector3Array([foot + Vector3(0, 0, z), head + Vector3(0, 0, z), head + Vector3(-0.10, 0.085, z), head + Vector3(-0.19, 0.03, z)]), 0.020, 8)
	for i in 7: var p := foot.lerp(head, (i + 0.7) / 7.4); BaseKit.rod(k, p + Vector3(0, 0, -0.19), p + Vector3(0, 0, 0.19), 0.015)
	k.pop(); _m.near = k.mesh(); return _m.near
static func _on_wing(x: float, z: float) -> float: var u := clampf((absf(x) - WING[6]) / (WING[7] - WING[6]), 0.0, 1.0); return skin(WING, u, lerpf(WING[0], WING[1], u) - z)
static func _strip(k: ArtKit, L: Array, s: float, z: float, y: float, long: float, high: float) -> void:
	var a: Array = []; var b: Array = []; var from := k.vs.size()
	for i in 7: var zz := z - long * i / 6.0; a.push_back(side(L, zz, y, s, 0.004)); b.push_back(side(L, zz, y + high, s, 0.004))
	for i in 7: k._v(a[i][0], a[i][1]); k._v(b[i][0], b[i][1])
	for i in 6: var o := from + i * 2; k._tri(o, o + 1, o + 3); k._tri(o, o + 3, o + 2)
static func _marks(k: ArtKit, L: Array, fine: bool) -> void:
	var off := 0.006 if fine else 0.022
	for s: float in [-1.0, 1.0]: _roundel(k, 0.330, fine, func(q: Vector2) -> Array: return side(L, -2.45 - s * q.x, 0.06 + q.y, s, off))
	_roundel(k, 0.440, fine, func(q: Vector2) -> Array: return [Vector3(2.55 - q.x, -0.195 + _on_wing(2.55 - q.x, -1.05 - q.y) + off, -1.05 - q.y), Vector3.UP])
	_roundel(k, 0.440, fine, func(q: Vector2) -> Array: return [Vector3(-2.55 + q.x, -0.195 - _on_wing(2.55 - q.x, -1.05 - q.y) - off, -1.05 - q.y), Vector3.DOWN])
## the air force's mark, `r` its disc's radius, laid where `on` puts a place across and up from its middle
static func _roundel(k: ArtKit, r: float, fine: bool, on: Callable) -> void:
	k.paint(Color.WHITE, 0.0, 0.55, MK); var put := func(q: Vector2) -> int: var g: Array = on.call(q * r); var i: int = k._v(g[0], g[1]); k.u1[i] = q; return i
	var c: int = put.call(Vector2.ZERO); var was: Array = []; var rs := 4 if fine else 2; var m := 44 if fine else 14; var bx := 5 if fine else 1; var by := 3 if fine else 1
	for j in range(1, rs + 1):
		var now: Array = []; for i in m: var a := TAU * i / m; now.push_back(put.call(Vector2(cos(a), sin(a)) * j / rs))
		for i in m:
			var n := (i + 1) % m
			if was.is_empty(): k._tri(c, now[i], now[n])
			else: k._tri(was[i], now[i], now[n]); k._tri(was[i], now[n], was[n])
		was = now
	for s: float in [-1.0, 1.0]:
		var g: Array = []
		for i in bx + 1: for j in by + 1: g.push_back(put.call(Vector2(s * lerpf(0.955, 1.95, float(i) / bx), lerpf(-0.30, 0.30, float(j) / by))))
		for i in bx: for j in by: var o := i * (by + 1) + j; k._tri(g[o], g[o + by + 1], g[o + by + 2]); k._tri(g[o], g[o + by + 2], g[o + 1])
## words painted on it, `h` high, laid as the mark is: cut small enough to lie on a round side
static func _words(k: ArtKit, what: String, h: float, on: Callable) -> void:
	var tm := TextMesh.new(); tm.text = what; tm.font = load(FONT); tm.font_size = 64; tm.pixel_size = h / 48.0; tm.depth = 0.0; tm.curve_step = 2.0
	var a := tm.get_mesh_arrays(); if a.is_empty() or a[Mesh.ARRAY_VERTEX] == null: return
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size())); var had := {}
	var put := func(q: Vector2) -> int:
		if not had.has(q): var g: Array = on.call(q); had[q] = k._v(g[0], g[1])
		return had[q]
	var todo: Array = []; for i in range(0, ix.size() - 2, 3): todo.push_back([Vector2(vs[ix[i]].x, vs[ix[i]].y), Vector2(vs[ix[i + 1]].x, vs[ix[i + 1]].y), Vector2(vs[ix[i + 2]].x, vs[ix[i + 2]].y)])
	while not todo.is_empty():
		var t: Array = todo.pop_back(); var far := 0; var d := PackedFloat32Array(); for i in 3: d.push_back((t[i] as Vector2).distance_to(t[(i + 1) % 3]))
		for i in 3: if d[i] > d[far]: far = i
		if d[far] < 0.075: k._tri(put.call(t[0]), put.call(t[1]), put.call(t[2])); continue
		var p: Vector2 = t[far]; var q: Vector2 = t[(far + 1) % 3]; var o: Vector2 = t[(far + 2) % 3]; var m := (p + q) * 0.5; todo.push_back([p, m, o]); todo.push_back([m, q, o])
## the number on its fin and its nose: each its own
static func number(i: int) -> ArrayMesh:
	var key := "no%d" % i; if _m.has(key): return _m[key]
	var k := ArtKit.new(); k.at(Vector3(0, H, 0)); k.paint("23282b", 0.0, 0.6, P); var L := fair(BODY, 4)
	for s: float in [-1.0, 1.0]:
		_words(k, "07-%03d" % (101 + i), 0.230, func(q: Vector2) -> Array:
			var y := 1.50 + q.y; var z := -4.72 - s * q.x; var u := inverse_lerp(FIN[6], FIN[7], y); return [Vector3(s * (skin(FIN, u, lerpf(FIN[0], FIN[1], u) - z) + 0.005), y, z), Vector3(s, 0, 0)])
		_words(k, "%03d" % (101 + i), 0.190, func(q: Vector2) -> Array: return side(L, 5.55 - s * q.x, -0.06 + q.y, s, 0.004))
	k.pop(); _m[key] = k.mesh(); return _m[key]
## its glass
static func dome() -> ArrayMesh:
	if _m.has("dome"): return _m.dome
	var k := ArtKit.new(); k.at(Vector3(0, H, 0)); var rings: Array = []; for q: Array in fair(DOME, 3): rings.push_back(arch(q, 20))
	k.paint(Color.WHITE, 0.0, 0.05, P); k.grid(rings, false, true, [], PackedFloat32Array(), false, Vector3.UP)
	for i in k.vs.size(): var v := k.vs[i] - Vector3(0, H + 0.45, 0); if k.ns[i].dot(Vector3(v.x, v.y, 0)) < 0.0: k.ns[i] = -k.ns[i]
	k.pop(); _m.dome = k.mesh(); return _m.dome
## ...as it is from the gunner's seat: an eighth of the corners
static func plain() -> ArrayMesh:
	if _m.has("plain"): return _m.plain
	var k := ArtKit.new(); k.at(Vector3(0, H, 0)); _shape(k, false); k.paint("1c2429", 0.1, 0.10, P); var rings: Array = []; for q: Array in DOME: rings.push_back(arch(q, 8))
	k.grid(rings, false, true, [], PackedFloat32Array(), false, Vector3.UP)
	_marks(k, fair(BODY, 1), false); k.pop(); _m.plain = k.mesh(); return _m.plain
## one in the air, its wheels up (최종장2: two of ours go over; Assault)
static func flying() -> ArrayMesh:
	if _m.has("flies"): return _m.flies
	var k := ArtKit.new(); _shape(k, false, true); k.paint("1c2429", 0.1, 0.10, P); var rings: Array = []; for q: Array in DOME: rings.push_back(arch(q, 8))
	k.grid(rings, false, true, [], PackedFloat32Array(), false, Vector3.UP); _marks(k, fair(BODY, 1), false); _m.flies = k.mesh(); return _m.flies
## what it keeps the sun off, on the ground: a picture (white: in its shade) over the box SHADE, its own x and z: from where, how far
const SHADE := [-2.8, -13.0, 10.6, 20.0]; const DOTS := Vector2i(208, 392)
static func shade() -> ImageTexture:
	if _m.has("shade"): return _m.shade
	var a := plain().surface_get_arrays(0); var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var w := DOTS.x; var h := DOTS.y; var run := PackedInt32Array(); run.resize((w + 1) * h)
	var s := AirbaseArt.uv(AirbaseArt.SUN) / AirbaseArt.SUN.y; var px := PackedVector2Array(); px.resize(vs.size() + LADDER.size() * 2)      # (parked, its x runs against the base's u, its z against v)
	for i in vs.size(): var v := vs[i]; px[i] = Vector2((v.x + s.x * v.y - SHADE[0]) / SHADE[2] * w, (v.z + s.y * v.y - SHADE[1]) / SHADE[3] * h)
	for i in LADDER.size(): var v: Vector3 = LADDER[i]; var p := Vector2((v.x + s.x * v.y - SHADE[0]) / SHADE[2] * w, (v.z + s.y * v.y - SHADE[1]) / SHADE[3] * h); px[vs.size() + i * 2] = p; px[vs.size() + i * 2 + 1] = p + Vector2(0.5, 0.5)
	for i in range(0, LADDER.size(), 2): var o := vs.size() + i * 2; ix.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	for i in range(0, ix.size() - 2, 3):      # (each row of dots a face crosses: where it goes in, where it comes out)
		var p := px[ix[i]]; var q := px[ix[i + 1]]; var r := px[ix[i + 2]]; var y1 := mini(h - 1, int(maxf(p.y, maxf(q.y, r.y))))
		for y in range(maxi(0, int(minf(p.y, minf(q.y, r.y)))), y1 + 1):
			var yy := y + 0.5; var x0 := 1e9; var x1 := -1e9
			if (p.y <= yy) != (q.y <= yy): var x := p.x + (q.x - p.x) * (yy - p.y) / (q.y - p.y); x0 = minf(x0, x); x1 = maxf(x1, x)
			if (q.y <= yy) != (r.y <= yy): var x := q.x + (r.x - q.x) * (yy - q.y) / (r.y - q.y); x0 = minf(x0, x); x1 = maxf(x1, x)
			if (r.y <= yy) != (p.y <= yy): var x := r.x + (p.x - r.x) * (yy - r.y) / (p.y - r.y); x0 = minf(x0, x); x1 = maxf(x1, x)
			if x1 < 0.0 or x0 >= w or x1 < x0: continue
			run[y * (w + 1) + maxi(0, int(x0))] += 1; run[y * (w + 1) + mini(w, int(x1) + 1)] -= 1
	var out := PackedByteArray(); out.resize(w * h)
	for y in h:
		var n := 0; var o := y * (w + 1); var u := y * w
		for x in w: n += run[o + x]; if n > 0: out[u + x] = 255
	var img := Image.create_from_data(w, h, false, Image.FORMAT_L8, out); img.generate_mipmaps(); _m.shade = ImageTexture.create_from_image(img); return _m.shade

## the glass over the seat: what is behind it, a little darkened, under the sky it shows back
const GLASS_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, shadows_disabled;
uniform vec3 horizon = vec3(0.47, 0.57, 0.68); uniform vec3 zenith = vec3(0.05, 0.12, 0.31); uniform vec3 ground = vec3(0.17, 0.17, 0.16); uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
%s
void fragment() {
	vec3 N = normalize(NORMAL); float nv = clamp(dot(N, VIEW), 0.0, 1.0); float f = min(1.0, (0.045 + 0.955 * pow(1.0 - nv, 4.0)) * 1.7);
	vec3 r = reflect(-(INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, (INV_VIEW_MATRIX * vec4(N, 0.0)).xyz);
	vec3 sky = mix(horizon, zenith, smoothstep(0.02, 0.75, r.y)); sky = mix(ground, sky, smoothstep(-0.06, 0.05, r.y)); sky += vec3(1.0, 0.92, 0.78) * pow(max(dot(r, sun_dir), 0.0), 900.0) * 9.0;
	float a = 1.0 - (1.0 - f) * 0.86; ALBEDO = albedo_of(vec3(0.018, 0.024, 0.024) * (1.0 - f)); EMISSION = albedo_of(sky * f / max(a, 0.01)); ROUGHNESS = 0.06; SPECULAR = 0.5; ALPHA = a;
}
"""
static func glass() -> ShaderMaterial:
	if _glass == null: _glass = Shader.new(); _glass.code = GLASS_SHADER % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _glass; m.set_shader_parameter("sun_dir", AirbaseArt.SUN.normalized()); return m
