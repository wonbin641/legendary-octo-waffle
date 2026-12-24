class_name JetArt
## The jets of 최종장1 ((다음 버전)), all of them seen from afar: the light fighters parked on the apron, whole and burnt out;
## the twin-engined bombers and delta fighters that come over the sea in the film, and what falls from them. Outward shapes by
## eye. +z the nose, +x its left, y up; parked ones stand with their wheels at 0. AirbaseArt.solid(true) is what they wear.

const P := AirbaseArt.PLAIN; const ST := AirbaseArt.STEEL; const CH := AirbaseArt.CHAR; const GL := AirbaseArt.GLASS
static var _m := {}
static func forget() -> void: _m.clear()

## a body lofted through sections [z, y, half wide, half high, how square (2: an ellipse)]; paint: the colour above, below
static func body(k: ArtKit, secs: Array, up: Color, dn: Color, n := 24, rough := 0.5) -> void:
	var rings: Array = []
	for s: Array in secs:
		var r := PackedVector3Array(); var pw: float = 2.0 / (s[4] if s.size() > 4 else 2.0)
		for j in n: var a := TAU * j / n; var c := cos(a); var q := sin(a); r.push_back(Vector3(signf(c) * pow(absf(c), pw) * s[2], s[1] + signf(q) * pow(absf(q), pw) * s[3], s[0]))
		rings.push_back(r)
	k.paint(up, 0.15, rough, P); var from := k.vs.size(); k.grid(rings, true, true)
	for i in range(from, k.vs.size()):
		var ny := k.ns[i].y; if ny < -0.12: k.cs[i] = Color(dn, 0.0)
## a wing or a fin from its root to its tip: each [leading edge at (x, y, z), chord back from there, how thick]
static func wing(k: ArtKit, root: Array, tip: Array, up: Color, dn: Color, flat := Vector3.UP) -> void:
	var prof := [[0.0, 0.0], [0.03, 0.34], [0.12, 0.76], [0.32, 1.0], [0.62, 0.72], [1.0, 0.03]]; var rings: Array = []
	for s: Array in [root, tip]:
		var r := PackedVector3Array(); var le: Vector3 = s[0]
		for q: Array in prof: r.push_back(le + Vector3(0, 0, -float(q[0]) * s[1]) + flat * float(q[1]) * s[2] * 0.5)
		for i in range(prof.size() - 1, 0, -1): var q: Array = prof[i]; r.push_back(le + Vector3(0, 0, -float(q[0]) * s[1]) - flat * float(q[1]) * s[2] * 0.5)
		rings.push_back(r)
	k.paint(up, 0.15, 0.5, P); var from := k.vs.size(); k.grid(rings, true, true); k.cap(rings[1], rings[0][0])
	for i in range(from, k.vs.size()): if k.ns[i].dot(flat) < -0.1: k.cs[i] = Color(dn, 0.0)
static func disc(k: ArtKit, c: Vector3, r: float, n: Vector3, col: Color) -> void:      # a flat mark laid on a face
	k.paint(col, 0.0, 0.6, P); var x := n.cross(Vector3.FORWARD if absf(n.z) < 0.9 else Vector3.UP).normalized(); var y := n.cross(x); var pts := PackedVector3Array()
	for i in 14: var a := TAU * i / 14.0; pts.push_back(c + (x * cos(a) + y * sin(a)) * r)
	k.cap(pts, c - n)
static func star(k: ArtKit, c: Vector3, r: float, n: Vector3) -> void:
	disc(k, c, r * 1.12, n, Color("d9d9d2")); k.paint("b3261e", 0.0, 0.6, P); var x := n.cross(Vector3.FORWARD if absf(n.z) < 0.9 else Vector3.UP).normalized(); var y := n.cross(x); var up := c + n * 0.012
	for i in 5:
		var a := TAU * i / 5.0; var p := up + (x * cos(a) + y * sin(a)) * r; var l := up + (x * cos(a + 0.628) + y * sin(a + 0.628)) * r * 0.4; var q := up + (x * cos(a - 0.628) + y * sin(a - 0.628)) * r * 0.4
		k._tri(k._v(up, n), k._v(p, n), k._v(l, n)); k._tri(k._v(up, n), k._v(p, n), k._v(q, n))

## the light fighter of the base, standing on the apron
static func friend() -> ArrayMesh:
	if _m.has("friend"): return _m.friend
	var k := ArtKit.new(); var up := Color("7b858c"); var dn := Color("a7afb3"); k.at(Vector3(0, 1.62, 0))
	body(k, [[7.4, -0.05, 0.02, 0.02], [7.0, -0.05, 0.11, 0.10], [6.0, -0.02, 0.28, 0.27], [4.6, 0.04, 0.44, 0.45], [3.4, 0.10, 0.52, 0.60], [2.0, 0.08, 0.62, 0.64, 2.4], [0.6, 0.04, 0.86, 0.60, 2.8], [-1.4, 0.02, 0.92, 0.56, 3.0], [-3.6, 0.04, 0.86, 0.54, 2.8], [-5.4, 0.06, 0.74, 0.48, 2.4], [-6.6, 0.08, 0.62, 0.38, 2.4]], up, dn)
	for s: float in [-1.0, 1.0]:
		body(k, [[2.35, 0.0, 0.20, 0.34, 3.0], [1.6, 0.0, 0.24, 0.40, 3.0], [-0.6, 0.0, 0.18, 0.40, 3.0]].map(func(q: Array) -> Array: return [q[0], q[1], q[2], q[3], q[4]]), up, dn, 14); k.paint("15181a", 0.0, 0.9, P)
		wing(k, [Vector3(s * 0.8, -0.18, 1.0), 3.5, 0.17], [Vector3(s * 4.05, -0.20, -0.75), 0.95, 0.05], up, dn); wing(k, [Vector3(s * 0.7, -0.17, 3.1), 2.2, 0.06], [Vector3(s * 1.35, -0.18, 0.9), 0.3, 0.03], up, dn)
		wing(k, [Vector3(s * 0.7, -0.02, -4.7), 1.9, 0.10], [Vector3(s * 2.15, -0.06, -5.9), 0.75, 0.04], up, dn); body(k, [[0.5, -0.21, 0.02, 0.02], [0.1, -0.21, 0.07, 0.07], [-1.9, -0.21, 0.07, 0.07], [-2.6, -0.21, 0.02, 0.02]].map(func(q: Array) -> Array: return q), Color("d8d8d4"), Color("d8d8d4"), 8)
		k.paint("2a2c2e", 0.6, 0.45, ST); k.at(Vector3(s * 0.34, 0.08, -6.6), Vector3(PI / 2, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.20, -0.5), Vector2(0.28, 0.0)]), 12); k.pop()
		k.paint("b9bcbc", 0.5, 0.4, ST); BaseKit.rod(k, Vector3(s * 0.9, -0.3, -0.7), Vector3(s * 1.35, -1.32, -0.75), 0.055); k.paint("17181a", 0.0, 0.85, P); k.at(Vector3(s * 1.38, -1.34, -0.75), Vector3(0, 0, PI / 2)); k.cyl(0.27, 0.27, 0.16, 14); k.pop()
	wing(k, [Vector3(0, 0.55, -2.9), 3.2, 0.15], [Vector3(0, 2.42, -5.0), 1.15, 0.05], up, up, Vector3.RIGHT)
	k.paint("b9bcbc", 0.5, 0.4, ST); BaseKit.rod(k, Vector3(0, -0.4, 4.2), Vector3(0, -1.36, 4.4), 0.05); k.paint("17181a", 0.0, 0.85, P); k.at(Vector3(-0.06, -1.40, 4.4), Vector3(0, 0, PI / 2)); k.cyl(0.20, 0.20, 0.12, 12); k.pop()
	k.paint("1c2429", 0.1, 0.10, P); var rings: Array = []      # the canopy
	for q: Array in [[4.75, 0.42, 0.03, 0.03], [4.2, 0.50, 0.26, 0.22], [3.4, 0.62, 0.34, 0.38], [2.5, 0.66, 0.34, 0.36], [1.7, 0.62, 0.24, 0.18], [1.1, 0.58, 0.05, 0.05]]:
		var r := PackedVector3Array(); for j in 14: var a := TAU * j / 14.0; r.push_back(Vector3(cos(a) * q[2], q[1] + sin(a) * q[3], q[0]))
		rings.push_back(r)
	k.grid(rings, true, true)
	for s: float in [-1.0, 1.0]: disc(k, Vector3(s * 2.6, -0.105, -0.55), 0.40, Vector3.UP, Color("d9d9d2")); disc(k, Vector3(s * 2.6, -0.095, -0.55), 0.26, Vector3.UP, Color("a8322c") if s > 0 else Color("2c4f86"))
	k.pop(); _m.friend = k.mesh(); return _m.friend
## ...and burnt where it stood
static func wreck() -> ArrayMesh:
	if _m.has("wreck"): return _m.wreck
	var k := ArtKit.new(); var R := RandomNumberGenerator.new(); R.seed = 11; var a := Color("39352f"); var b := Color("211e1b")
	k.at(Vector3(0.4, 0.75, 1.2), Vector3(0.10, 0.25, 0.22)); body(k, [[5.6, -0.1, 0.05, 0.05], [4.4, 0, 0.36, 0.34], [2.6, 0.08, 0.52, 0.58], [1.0, 0.0, 0.70, 0.42, 2.6]], a, b, 16, 0.95); k.pop()
	k.at(Vector3(-0.5, 0.62, -2.2), Vector3(-0.06, -0.18, -0.12)); body(k, [[1.4, 0.0, 0.76, 0.30, 2.6], [-1.0, 0.02, 0.84, 0.50, 2.8], [-3.2, 0.06, 0.62, 0.42, 2.4]], b, b, 16, 0.95); wing(k, [Vector3(0, 0.42, -0.2), 2.7, 0.13], [Vector3(0.4, 1.7, -1.9), 1.2, 0.05], a, b, Vector3.RIGHT); k.pop()
	k.at(Vector3(1.4, 0.35, -0.4), Vector3(0.05, 0.15, -0.16)); wing(k, [Vector3(0, 0, 1.2), 3.2, 0.15], [Vector3(2.9, 0, -0.4), 1.0, 0.05], a, b); k.pop(); k.at(Vector3(-2.6, 0.25, 0.8), Vector3(-0.08, 0.9, 0.1)); wing(k, [Vector3(0, 0, 1.2), 2.6, 0.12], [Vector3(-2.2, 0, -0.2), 0.9, 0.05], b, b); k.pop()
	for i in range(0, k.u2.size()): k.u2[i] = Vector2(CH, 0)
	BaseKit.heap(k, Vector3(0, 0, 0), 2.6, 3.4, 0.5, R, 12, Color("4a4640")); _m.wreck = k.mesh(); return _m.wreck

## the raid's bomber: straight wings, an engine under each, a glazed nose, a swept tail
static func bomber() -> ArrayMesh:
	if _m.has("bomber"): return _m.bomber
	var k := ArtKit.new(); var up := Color("68705f"); var dn := Color("93a3ad")
	body(k, [[8.9, -0.05, 0.05, 0.05], [8.6, -0.05, 0.38, 0.40], [7.6, 0.0, 0.70, 0.74], [5.6, 0.04, 0.90, 0.93], [2.0, 0.05, 0.93, 0.95], [-3.0, 0.10, 0.90, 0.90], [-6.2, 0.28, 0.62, 0.66], [-8.2, 0.42, 0.42, 0.46], [-8.9, 0.46, 0.30, 0.32]], up, dn, 28)
	for s: float in [-1.0, 1.0]:
		wing(k, [Vector3(s * 0.8, 0.45, 2.3), 3.9, 0.44], [Vector3(s * 10.7, 0.50, 1.55), 1.7, 0.16], up, dn); wing(k, [Vector3(s * 0.4, 0.85, -5.9), 2.3, 0.22], [Vector3(s * 3.5, 1.15, -7.2), 1.2, 0.09], up, dn)
		k.at(Vector3(s * 3.9, -0.18, 0)); body(k, [[4.5, 0, 0.50, 0.50], [3.6, 0, 0.62, 0.62], [1.0, 0, 0.70, 0.74], [-2.4, 0.05, 0.60, 0.62], [-4.4, 0.10, 0.36, 0.38]], up, dn, 20); k.paint("101214", 0.0, 0.9, P); k.cap(PackedVector3Array(BaseKit.ngon(14, 0.42, 0.0)).duplicate(), Vector3(0, -9, 0)); k.pop()
		star(k, Vector3(s * 8.0, 0.66, 0.6), 0.75, Vector3.UP); star(k, Vector3(s * 8.0, 0.33, 0.6), 0.75, Vector3.DOWN)
		k.at(Vector3(s * 3.9, -0.18, 4.51)); disc(k, Vector3.ZERO, 0.44, Vector3.BACK, Color("0d0f10")); k.pop()
	wing(k, [Vector3(0, 0.8, -4.6), 3.7, 0.30], [Vector3(0, 3.9, -7.3), 1.7, 0.10], up, up, Vector3.RIGHT); star(k, Vector3(0.12, 2.4, -7.3), 0.62, Vector3.RIGHT); star(k, Vector3(-0.12, 2.4, -7.3), 0.62, Vector3.LEFT)
	k.paint("232b2f", 0.1, 0.12, P); k.ball(Vector3(0, -0.02, 7.95), Vector3(0.60, 0.58, 0.88), 16, 10); k.ball(Vector3(0, 0.82, 5.3), Vector3(0.42, 0.42, 1.3), 14, 8); k.ball(Vector3(0, 0.62, -8.5), Vector3(0.28, 0.30, 0.5), 10, 6)
	k.paint("2a2c2c", 0.6, 0.4, ST); for s: float in [-1.0, 1.0]: BaseKit.rod(k, Vector3(s * 0.14, 0.42, -8.8), Vector3(s * 0.14, 0.42, -9.9), 0.035); k.at(Vector3(s * 3.9, -0.08, -4.3), Vector3(PI / 2, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.24, -0.35), Vector2(0.33, 0.2)]), 14); k.pop()
	_m.bomber = k.mesh(); return _m.bomber
## the fighters over them: a delta wing, the air taken in at the nose
static func delta() -> ArrayMesh:
	if _m.has("delta"): return _m.delta
	var k := ArtKit.new(); var up := Color("8d9494"); var dn := Color("a9b1b3")
	body(k, [[6.6, 0, 0.44, 0.44], [5.4, 0, 0.55, 0.56], [2.0, 0.03, 0.64, 0.68], [-3.0, 0.02, 0.64, 0.66], [-6.4, 0.0, 0.48, 0.48]], up, dn, 22); k.paint("2c3a2f", 0.2, 0.5, P); k.at(Vector3(0, 0, 6.55), Vector3(PI / 2, 0, 0)); k.cyl(0.30, 0.02, 0.95, 14); k.pop(); disc(k, Vector3(0, 0, 6.56), 0.41, Vector3.BACK, Color("0d0f10")); body(k, [[5.0, 0.42, 0.10, 0.10], [3.6, 0.66, 0.36, 0.34], [1.6, 0.70, 0.30, 0.30], [-3.4, 0.62, 0.20, 0.16]], up, up, 12)
	for s: float in [-1.0, 1.0]:
		wing(k, [Vector3(s * 0.55, -0.05, 1.9), 5.3, 0.22], [Vector3(s * 3.55, -0.08, -2.75), 0.55, 0.04], up, dn); wing(k, [Vector3(s * 0.45, -0.05, -4.4), 1.9, 0.12], [Vector3(s * 1.85, -0.05, -6.3), 0.7, 0.04], up, dn); star(k, Vector3(s * 1.9, 0.055, -1.9), 0.42, Vector3.UP); star(k, Vector3(s * 1.9, -0.20, -1.9), 0.42, Vector3.DOWN)
	wing(k, [Vector3(0, 0.55, -2.2), 3.9, 0.2], [Vector3(0, 2.35, -5.4), 1.25, 0.05], up, up, Vector3.RIGHT); wing(k, [Vector3(0, -0.55, -3.6), 2.2, 0.08], [Vector3(0, -1.05, -4.9), 1.2, 0.04], dn, dn, Vector3.RIGHT); k.paint("1c2429", 0.1, 0.10, P); k.ball(Vector3(0, 0.66, 3.7), Vector3(0.30, 0.34, 0.95), 14, 8)
	k.paint("3a3634", 0.7, 0.45, ST); k.at(Vector3(0, 0, -6.3), Vector3(PI / 2, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.38, -0.5), Vector2(0.46, 0.1)]), 16); k.pop(); star(k, Vector3(0.10, 1.35, -4.6), 0.40, Vector3.RIGHT); star(k, Vector3(-0.10, 1.35, -4.6), 0.40, Vector3.LEFT)
	_m.delta = k.mesh(); return _m.delta
## what falls from them: a blunt body with fins at its end
static func bomb() -> ArrayMesh:
	if _m.has("bomb"): return _m.bomb
	var k := ArtKit.new(); body(k, [[1.15, 0, 0.03, 0.03], [1.0, 0, 0.15, 0.15], [0.55, 0, 0.24, 0.24], [-0.4, 0, 0.23, 0.23], [-1.05, 0, 0.10, 0.10]], Color("4c5244"), Color("4c5244"), 12, 0.7)
	for i in 4: k.at(Vector3.ZERO, Vector3(0, 0, PI / 4 + PI / 2 * i)); wing(k, [Vector3(0.08, 0, -0.55), 0.6, 0.03], [Vector3(0.34, 0, -0.85), 0.36, 0.02], Color("4c5244"), Color("4c5244")); k.pop()
	_m.bomb = k.mesh(); return _m.bomb
