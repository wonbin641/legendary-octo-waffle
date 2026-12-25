class_name TurretArt
## The dwarves' giant rune turret, three times a person's height (the owner's four pictures of a missile turret, made the
## dwarves' own): what the dwarf's ultimate sets down in stage 6 and what his reward lets you build. A stepped base of steel
## with a row of vents on each face, four corner feet in black and yellow stripes, a bent pipe into a toothed plate, a tool
## chest and a boiler beside it; over its collar a turning table ringed with pegs; on that an iron dwarf (a rune automaton,
## brass beard and all) sits in a cage of tubes, his feet to the front, a sight of runes hung in the air before him, two
## great shields at his sides, and at either hand a tall launcher leaning out, three mouths one over another in each.
## Its side's colour (BODY_TEAM: yours blue, theirs red) is on the launchers' frames, the pegs, the collar and his plates.
## Built facing +z, metres, its foot at y 0. The numbers of the fight are Races'; this is only what is seen, and where its
## mouths are.

const PERSON := 1.8                  # a person's height here (Enemies.ETYPES)
const H := 5.4                       # its own: three people one on another
const HALF := 1.7                    # its body for whoever walks into it: a square this far either way of its middle
const R := 1.5                       # its body for what is shot at it: a pillar this wide, H tall
const EYE := 3.6                     # how high it looks and shoots from
const POD := Vector3(0.98, 3.32, -0.2)   # where the right launcher hangs from the axle
const MOUTHS := [Vector3(0.21, -0.42, 1.0), Vector3(0.36, 0.28, 1.0), Vector3(0.51, 0.98, 1.0)]   # its three mouths, from there
const LEAN := 0.21                   # how far the launchers lean out
const GROW := 0.6; const FOLD := 0.55; const WRECK := 2.6   # seconds: to build itself up, to fold away, to lie broken

const STEEL := "7f8690"; const STEEL2 := "616771"; const IRON := "3c4047"; const BODY := "666c76"; const DARK := "1b1d21"; const PALE := "b9bec4"
const BRONZE := "b67c3c"; const BRASS := "d9aa4a"; const COPPER := "c56f3e"; const RUST := "a5602a"; const YELLOW := "e0a81c"
const AMBER := "ffab2e"

# ---------------- shapes the whole of it is made of ----------------
## a square with its corners cut, at height y: h half across, c the cut
static func _oct(h: float, c: float, y: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(h - c, y, h), Vector3(-h + c, y, h), Vector3(-h, y, h - c), Vector3(-h, y, -h + c), Vector3(-h + c, y, -h), Vector3(h - c, y, -h), Vector3(h, y, -h + c), Vector3(h, y, h - c)])

## such squares one over another, flat-sided, the top closed: rows of [h, c, y]
static func _tiers(k: ArtKit, rows: Array, top := true) -> void:
	var rings: Array = []
	for r: Array in rows: rings.push_back(_oct(r[0], r[1], r[2]))
	k.grid(rings, true, false)
	if top: k.cap(rings[rings.size() - 1], Vector3(0, float(rows[0][2]) - 1.0, 0))

## the frame of a sloping side (side 0 the front, then the right, the back, the left) from half-width h0 at y0 to h1 at y1:
## x to the right as you face it, y up along it, z out of it, its middle the origin; returns how long it is up along itself
static func _face(k: ArtKit, side: int, h0: float, y0: float, h1: float, y1: float) -> float:
	var up := Vector3(0, y1 - y0, h1 - h0); var L := up.length(); up /= L
	var b := Basis(Vector3.RIGHT, up, Vector3.RIGHT.cross(up)); var turn := Basis(Vector3.UP, side * PI * 0.5)
	k.push(Transform3D(turn * b, turn * Vector3(0, (y0 + y1) * 0.5, (h0 + h1) * 0.5)))
	return L

## black and yellow stripes over a four-sided face (bottom left, bottom right, top right, top left; n its normal), meeting in
## its middle as arrows do. Each stripe is a piece of its own: nothing lies over anything, so nothing flickers far off
static func _hazard(k: ArtKit, p: Array, n: Vector3, bands := 5, slant := 0.55) -> void:
	var unit := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	var mid0: Vector3 = (p[0] + p[1]) * 0.5; var mid1: Vector3 = (p[3] + p[2]) * 0.5
	for half in 2:
		var e0: Vector3 = p[1] if half == 0 else p[0]; var e1: Vector3 = p[2] if half == 0 else p[3]
		var w := 1.0 / bands
		for i in range(0, int(ceil((1.0 + slant) / w))):
			var c0 := i * w; var c1 := c0 + w
			var band := PackedVector2Array([Vector2(c0, 0), Vector2(c1, 0), Vector2(c1 - slant, 1), Vector2(c0 - slant, 1)])
			for q: PackedVector2Array in Geometry2D.intersect_polygons(band, unit):
				if q.size() < 3: continue
				k.paint(DARK if i % 2 == 0 else YELLOW, 0.1, 0.62, ArtKit.WORN)
				var o := k.corners()
				for v in q: k._v(mid0.lerp(e0, v.x).lerp(mid1.lerp(e1, v.x), v.y), n)
				for j in range(1, q.size() - 1): k._tri(o, o + j, o + j + 1)

## a round thing lying along z (a lathe's outline as (radius, how far forward))
static func _along(k: ArtKit, p: Vector3, prof: PackedVector2Array, n := 14, smooth := true, turn := 0.0) -> void:
	var d := k.detail
	if n == 8: k.detail = 1.0   # (eight-sided is eight-sided, however finely the rest is cut)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, turn), p)); k.lathe(prof, n, 0.0, TAU, smooth); k.pop(); k.detail = d
static func _pts(a: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for q: Array in a: o.push_back(Vector2(q[0], q[1]))
	return o

## wear on a painted face w x h (in x, y, its middle the origin, z out of it): scratches down to the metal, more along its
## edges, and a few smears of soot; the same for the same number
static func _wear(k: ArtKit, w: float, h: float, z: float, seed_n: int, n := 12) -> void:
	var r := RandomNumberGenerator.new(); r.seed = seed_n * 7919 + 5
	for i in n:
		var edge := i % 3 != 0; var x := r.randf_range(-0.46, 0.46) * w; var y := r.randf_range(-0.46, 0.46) * h
		if edge and r.randf() < 0.5: x = signf(x) * w * r.randf_range(0.42, 0.49)
		elif edge: y = signf(y) * h * r.randf_range(0.42, 0.49)
		var a := r.randf_range(-0.5, 0.5) + (PI * 0.5 if edge and absf(x) > w * 0.41 else 0.0); var len := r.randf_range(0.04, 0.16) * minf(1.0, maxf(w, h)); var d := Vector3(cos(a), sin(a), 0.0) * len * 0.5
		k.paint("c9ced4" if i % 4 != 1 else "17181b", 0.8 if i % 4 != 1 else 0.1, 0.4); k.strip_line(Vector3(x, y, z) - d, Vector3(x, y, z) + d, r.randf_range(0.006, 0.018), Vector3.BACK)

## a small box, flat-sided (what is too small for its edges to be seen rounded)
static func _bx(k: ArtKit, size: Vector3, c: Vector3) -> void: var h := size * 0.5; k.slab(c.x - h.x, c.y - h.y, c.z - h.z, c.x + h.x, c.y + h.y, c.z + h.z, true)

## a bolt's head on a face
static func _bolt(k: ArtKit, p: Vector3, n: Vector3, r := 0.03) -> void: k.dome(p, n, r, r * 0.7, 6)

# ---------------- the base ----------------
static func _base(k: ArtKit, tc: Color) -> void:
	# the ground plate and the three steps of steel
	k.paint(IRON, 0.7, 0.6, ArtKit.IRON); _tiers(k, [[1.36, 0.42, 0.0], [1.36, 0.42, 0.1], [1.29, 0.4, 0.17]])
	k.paint(STEEL2, 0.65, 0.52, ArtKit.IRON); _tiers(k, [[1.24, 0.36, 0.16], [1.2, 0.35, 0.6], [1.08, 0.31, 0.74]])
	k.paint(STEEL, 0.65, 0.48, ArtKit.IRON); _tiers(k, [[1.0, 0.27, 0.73], [0.97, 0.26, 0.8], [0.7, 0.19, 1.36], [0.62, 0.17, 1.44]])
	for s in 4:
		# the slope's row of vents, warm inside, a lip over each
		var L := _face(k, s, 0.97, 0.8, 0.7, 1.36)
		for i in 5:
			var x := (i - 2) * 0.215
			k.paint("0c0d0f", 0.1, 0.8); k.quad(Vector3(x - 0.06, -L * 0.33, 0.006), Vector3(x + 0.06, -L * 0.33, 0.006), Vector3(x + 0.05, L * 0.3, 0.006), Vector3(x - 0.05, L * 0.3, 0.006), Vector3.BACK)
			k.paint(AMBER, 0.0, 0.5, ArtKit.PLAIN, 5, 0.75); k.quad(Vector3(x - 0.045, -L * 0.3, 0.012), Vector3(x + 0.045, -L * 0.3, 0.012), Vector3(x + 0.043, -L * 0.2, 0.012), Vector3(x - 0.043, -L * 0.2, 0.012), Vector3.BACK)
			k.paint(PALE, 0.7, 0.4, ArtKit.WORN); _bx(k, Vector3(0.13, 0.035, 0.05), Vector3(x, L * 0.32, 0.015)); _bx(k, Vector3(0.022, L * 0.62, 0.035), Vector3(x - 0.07, 0.0, 0.01))
		k.pop()
		# the upright step: bolts along it, a panel with its seam
		_face(k, s, 1.24, 0.16, 1.2, 0.6)
		k.paint(STEEL, 0.65, 0.5, ArtKit.IRON); k.rbox(Vector3(1.1, 0.3, 0.05), Vector3(0, 0.0, 0.0), 0.02, 1)
		k.paint(PALE, 0.8, 0.35)
		for x: float in [-0.48, 0.48]: _bolt(k, Vector3(x, 0.09, 0.025), Vector3.BACK); _bolt(k, Vector3(x, -0.09, 0.025), Vector3.BACK)
		_wear(k, 1.06, 0.28, 0.028, 11 + s, 9); k.pop()
	# the front: a bar of light along the foot of the slope, runes to either side of it
	_face(k, 0, 1.0, 0.73, 0.97, 0.8); k.paint(AMBER, 0.0, 0.4, ArtKit.PLAIN, 5, 1.0); _bx(k, Vector3(0.95, 0.032, 0.02), Vector3(0, 0.01, 0.01)); k.pop()
	# the corner feet, striped
	for c in 4: _foot(k, PI * 0.25 + c * PI * 0.5)
	# the collar the table turns in: its side's colour, runes round it, bronze above and below
	k.paint(tc, 0.35, 0.45, ArtKit.WORN); _tiers(k, [[0.7, 0.22, 1.43], [0.77, 0.24, 1.48], [0.77, 0.24, 1.62], [0.7, 0.22, 1.67]])
	k.paint(BRONZE, 1.0, 0.34, ArtKit.WORN)
	for y: float in [1.455, 1.65]:
		var ring := _oct(0.755, 0.235, y); ring.push_back(ring[0]); k.sweep(ring, ArtKit.circle(5, 0.022), Vector2.ONE, Vector3.UP, true, false)
	for s in 4:
		_face(k, s, 0.77, 1.48, 0.77, 1.62)
		k.paint(AMBER, 0.0, 0.4, ArtKit.PLAIN, 5, 1.0)
		for i in 5: k.at(Vector3((i - 2) * 0.19, 0, 0.0)); k.rune(40 + s * 5 + i, 0.075, 0.013, 0.006); k.pop()
		_wear(k, 1.0, 0.13, 0.004, 31 + s, 9); k.pop()
	_pipe(k); _chest(k); _boiler(k); _ladder(k)
	# behind: two copper pipes from the base up under the table, a red valve wheel between them
	for sx: float in [1.0, -1.0]:
		k.paint(COPPER, 1.0, 0.3, ArtKit.WORN); k.tube(ArtKit.spline([Vector3(sx * 0.32, 0.3, -1.2), Vector3(sx * 0.34, 0.45, -1.42), Vector3(sx * 0.34, 0.95, -1.36), Vector3(sx * 0.3, 1.3, -0.95), Vector3(sx * 0.26, 1.42, -0.6)], 4), 0.07, 9)
		k.paint(BRASS, 1.0, 0.28, ArtKit.WORN); k.at(Vector3(sx * 0.34, 0.72, -1.41)); k.torus(0.078, 0.02, 12, 5); k.pop()
	k.paint("b8241c", 0.3, 0.45); k.at(Vector3(0, 0.62, -1.33), Vector3(PI * 0.5, 0, 0)); k.torus(0.13, 0.022, 16, 5)
	for i in 3: var a := i * PI / 3.0; k.tube(PackedVector3Array([Vector3(cos(a), 0, sin(a)) * 0.13, Vector3(cos(a), 0, sin(a)) * -0.13]), 0.012, 5, false)
	k.pop()

## a foot at a corner, out along the way `a`: a wedge down to the ground, its slope striped, pale steel along its edges
static func _foot(k: ArtKit, a: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
	var z0 := 1.3; var z1 := 2.12; var z2 := 2.2; var w0 := 0.29; var w1 := 0.52; var y0 := 0.84; var y1 := 0.17
	var tl := Vector3(-w0, y0, z0); var tr := Vector3(w0, y0, z0); var bl := Vector3(-w1, y1, z1); var br := Vector3(w1, y1, z1)
	var n := (br - bl).cross(tl - bl).normalized()
	if n.y < 0.0: n = -n
	_hazard(k, [bl, br, tr, tl], n)
	k.paint(STEEL2, 0.6, 0.55, ArtKit.IRON)   # (its sides, its top, down to the ground)
	for sx: float in [1.0, -1.0]:
		var sn := Vector3(sx * 0.96, 0.1, 0.27).normalized()
		k.quad(Vector3(sx * w0, y0, z0), Vector3(sx * w1, y1, z1), Vector3(sx * w1, 0.0, z1), Vector3(sx * w0 * 1.25, 0.0, z0), sn)
		k.quad(Vector3(sx * w0, y0, z0), Vector3(sx * w0 * 1.25, 0.0, z0), Vector3(sx * 0.2, 0.0, 0.95), Vector3(sx * 0.2, y0, 0.95), Vector3(sx, 0.0, 0.0))
	k.quad(tl, tr, Vector3(0.2, y0, 0.95), Vector3(-0.2, y0, 0.95), Vector3.UP)
	k.paint(PALE, 0.75, 0.38, ArtKit.WORN)   # (the trim: along both edges, and a lip at the foot)
	for sx: float in [1.0, -1.0]: k.tube(PackedVector3Array([Vector3(sx * w0, y0 + 0.01, z0 - 0.02), Vector3(sx * w1, y1 + 0.01, z1 + 0.01), Vector3(sx * (w1 + 0.01), 0.0, z2)]), 0.042, 5, true, Vector3.UP, false)
	k.quad(bl + Vector3(0, 0.02, 0), br + Vector3(0, 0.02, 0), Vector3(w1, 0.1, z2), Vector3(-w1, 0.1, z2), Vector3(0, 0.75, 0.66)); k.quad(Vector3(-w1, 0.1, z2), Vector3(w1, 0.1, z2), Vector3(w1, 0.0, z2 + 0.01), Vector3(-w1, 0.0, z2 + 0.01), Vector3.BACK)
	k.quad(bl + Vector3(0, 0.02, -0.03), br + Vector3(0, 0.02, -0.03), br + Vector3(0, 0.02, 0), bl + Vector3(0, 0.02, 0), Vector3.UP)
	k.rbox(Vector3(w0 * 2.0 + 0.06, 0.05, 0.07), Vector3(0, y0 + 0.005, z0 - 0.01), 0.015, 1)
	k.paint(BRONZE, 1.0, 0.35, ArtKit.WORN); for sx: float in [1.0, -1.0]: _bolt(k, Vector3(sx * 0.13, y0 + 0.0, z0 - 0.16), Vector3.UP, 0.045)
	k.pop()

## the front, to the left: a bent pipe with a yellow collar, down into a toothed plate on the ground
static func _pipe(k: ArtKit) -> void:
	var x := -0.44
	k.paint(YELLOW, 0.2, 0.5, ArtKit.WORN); _along(k, Vector3(x, 0.46, 1.18), _pts([[0.0, 0.0], [0.235, 0.0], [0.245, 0.03], [0.245, 0.1], [0.215, 0.13], [0.0, 0.13]]), 14)
	k.paint(PALE, 0.85, 0.34, ArtKit.WORN); k.tube(ArtKit.spline([Vector3(x, 0.46, 1.25), Vector3(x, 0.47, 1.47), Vector3(x, 0.36, 1.66), Vector3(x, 0.03, 1.7)], 5), 0.165, 12)
	k.paint(BRONZE, 1.0, 0.36, ArtKit.WORN); k.at(Vector3(x, 0.13, 1.7)); k.torus(0.172, 0.03, 14, 5); k.pop()
	k.paint(PALE, 0.7, 0.45, ArtKit.IRON); k.at(Vector3(x, 0.0, 1.7)); k.lathe(_pts([[0.33, 0.0], [0.33, 0.05], [0.29, 0.075], [0.0, 0.075]]), 16)
	for i in 10: k.push(Transform3D(Basis(Vector3.UP, i * TAU / 10.0), Vector3.ZERO)); _bx(k, Vector3(0.11, 0.05, 0.1), Vector3(0, 0.026, 0.35)); k.pop()
	k.pop()

## the front, to the right: his tool chest, a yellow lid and handle on it
static func _chest(k: ArtKit) -> void:
	k.at(Vector3(0.52, 0.0, 1.47))
	k.paint(IRON, 0.5, 0.55, ArtKit.IRON); k.rbox(Vector3(0.46, 0.54, 0.46), Vector3(0, 0.27, 0), 0.03, 1)
	k.paint(STEEL, 0.6, 0.45, ArtKit.IRON); k.rbox(Vector3(0.52, 0.12, 0.52), Vector3(0, 0.58, 0), 0.035, 1)
	for x: float in [-0.17, 0.17]: _bx(k, Vector3(0.06, 0.5, 0.5), Vector3(x, 0.27, 0))
	k.paint(YELLOW, 0.2, 0.5, ArtKit.WORN); k.rbox(Vector3(0.22, 0.07, 0.15), Vector3(0, 0.67, 0.02), 0.02, 1)
	k.paint(BRASS, 1.0, 0.28, ArtKit.WORN); k.rbox(Vector3(0.11, 0.12, 0.03), Vector3(0, 0.42, 0.245), 0.012, 1)
	k.paint(AMBER, 0.0, 0.4, ArtKit.PLAIN, 5, 1.0); k.at(Vector3(0, 0.22, 0.232)); k.rune(7, 0.16, 0.024, 0.002); k.pop()
	k.pop()

## the left: a boiler under a pale dome, banded in bronze, its dial to the front, its pipe into the base
static func _boiler(k: ArtKit) -> void:
	k.at(Vector3(-1.52, 0.0, -0.05))
	k.paint(STEEL, 0.75, 0.42, ArtKit.IRON); k.lathe(_pts([[0.36, 0.0], [0.38, 0.05], [0.38, 1.1]]), 18)
	k.paint("d6dade", 0.55, 0.3, ArtKit.WORN); k.lathe(_pts([[0.42, 1.08], [0.43, 1.13], [0.41, 1.2], [0.36, 1.32], [0.24, 1.43], [0.1, 1.48], [0.0, 1.49]]), 18)
	k.paint(BRONZE, 1.0, 0.34, ArtKit.WORN)
	for y: float in [0.12, 0.6, 1.06]: k.at(Vector3(0, y, 0)); k.torus(0.385, 0.026, 18, 5); k.pop()
	k.at(Vector3(0, 1.48, 0)); k.cyl(0.07, 0.05, 0.12, 10); k.pop()
	k.paint(BRASS, 1.0, 0.28, ArtKit.WORN); _along(k, Vector3(-0.1, 0.84, 0.36), _pts([[0.0, 0.0], [0.115, 0.0], [0.115, 0.05], [0.095, 0.06]]), 14)
	k.paint("efe6cf", 0.0, 0.5, ArtKit.PLAIN, 5, 0.12); _along(k, Vector3(-0.1, 0.84, 0.36), _pts([[0.1, 0.045], [0.0, 0.046]]), 14)
	k.paint("c0302a", 0.0, 0.5); k.strip_line(Vector3(-0.1, 0.84, 0.412), Vector3(-0.04, 0.9, 0.412), 0.016, Vector3.BACK)
	k.paint(COPPER, 1.0, 0.3, ArtKit.WORN); k.tube(ArtKit.spline([Vector3(0.1, 1.3, -0.1), Vector3(0.24, 1.5, -0.12), Vector3(0.5, 1.45, -0.12), Vector3(0.62, 1.2, -0.12)], 4), 0.05, 8)
	k.pop()

## the right: an iron ladder up to the table
static func _ladder(k: ArtKit) -> void:
	k.paint(YELLOW, 0.25, 0.55, ArtKit.WORN)
	var p := [Vector3(1.42, 0.0, 0.0), Vector3(1.36, 0.62, 0.0), Vector3(1.1, 0.86, 0.0), Vector3(0.82, 1.42, 0.0)]
	for sz: float in [0.21, -0.21]:
		var q := PackedVector3Array()
		for v: Vector3 in p: q.push_back(v + Vector3(0, 0, sz))
		k.tube(q, 0.03, 6)
	k.paint(PALE, 0.8, 0.4, ArtKit.IRON)
	for i in 6:
		var t := 0.12 + i * 0.25; var y := t * 1.0; var x := 0.0
		for j in 3:
			if y <= (p[j + 1] as Vector3).y: x = lerpf((p[j] as Vector3).x, (p[j + 1] as Vector3).x, (y - (p[j] as Vector3).y) / ((p[j + 1] as Vector3).y - (p[j] as Vector3).y)); break
		if x > 0.0: k.tube(PackedVector3Array([Vector3(x, y, -0.21), Vector3(x, y, 0.21)]), 0.022, 5, false)

# ---------------- what turns: the table, the iron dwarf, his cage and shields ----------------
static func _table(k: ArtKit, tc: Color) -> void:
	k.paint(IRON, 0.7, 0.5, ArtKit.IRON); k.lathe(_pts([[0.62, 1.66], [0.64, 1.7], [0.64, 1.79], [0.56, 1.86], [0.36, 1.92], [0.3, 2.04], [0.32, 2.2], [0.46, 2.36], [0.5, 2.44], [0.0, 2.45]]), 20)
	k.paint(BRONZE, 1.0, 0.34, ArtKit.WORN)
	k.at(Vector3(0, 1.75, 0)); k.torus(0.645, 0.028, 22, 5); k.pop(); k.at(Vector3(0, 2.12, 0)); k.torus(0.32, 0.03, 16, 5); k.pop()
	for i in 12:   # the pegs round it
		k.push(Transform3D(Basis(Vector3.UP, i * TAU / 12.0) * Basis(Vector3.RIGHT, 0.16), Vector3.ZERO))
		k.paint(tc, 0.3, 0.42, ArtKit.WORN); k.rbox(Vector3(0.12, 0.34, 0.11), Vector3(0, 2.04, 0.24), 0.025, 1)
		k.paint(PALE, 0.8, 0.35, ArtKit.WORN); _bx(k, Vector3(0.13, 0.05, 0.12), Vector3(0, 2.2, 0.24)); k.pop()
	# the deck he sits on, out to a foot rest before him
	k.paint(STEEL2, 0.65, 0.5, ArtKit.IRON); k.rbox(Vector3(1.0, 0.12, 1.15), Vector3(0, 2.48, -0.12), 0.03, 1); k.rbox(Vector3(0.84, 0.1, 0.66), Vector3(0, 2.42, 0.72), 0.03, 1)
	k.paint(PALE, 0.75, 0.38, ArtKit.WORN); k.rbox(Vector3(0.92, 0.13, 0.08), Vector3(0, 2.42, 1.07), 0.02, 1)
	k.paint(DARK, 0.3, 0.6); for i in 4: _bx(k, Vector3(0.62, 0.012, 0.05), Vector3(0, 2.478, 0.5 + i * 0.13))
	# the engine at his back: a dark block, warm vents in its back, two tall chimneys, the axle through it
	k.paint(IRON, 0.65, 0.5, ArtKit.IRON); k.rbox(Vector3(0.92, 1.24, 0.6), Vector3(0, 3.12, -0.62), 0.07, 1)
	k.paint(tc, 0.35, 0.45, ArtKit.WORN); k.rbox(Vector3(0.7, 0.2, 0.66), Vector3(0, 3.74, -0.62), 0.05, 1)
	for i in 4: k.paint(AMBER, 0.0, 0.5, ArtKit.PLAIN, 5, 0.8); _bx(k, Vector3(0.5, 0.05, 0.02), Vector3(0, 2.8 + i * 0.16, -0.925)); k.paint(STEEL, 0.6, 0.5, ArtKit.IRON); _bx(k, Vector3(0.58, 0.035, 0.07), Vector3(0, 2.86 + i * 0.16, -0.93))
	for sx: float in [1.0, -1.0]:
		k.paint(COPPER, 1.0, 0.32, ArtKit.WORN); k.at(Vector3(sx * 0.26, 3.7, -0.74)); k.lathe(_pts([[0.12, 0.0], [0.12, 0.1], [0.09, 0.14], [0.09, 1.38], [0.13, 1.46], [0.14, 1.66], [0.115, 1.68], [0.08, 1.5]]), 12); k.pop()
		k.paint(BRASS, 1.0, 0.28, ArtKit.WORN); for y: float in [4.2, 4.75]: k.at(Vector3(sx * 0.26, y, -0.74)); k.torus(0.098, 0.02, 12, 4); k.pop()
	k.paint(BRONZE, 1.0, 0.34, ArtKit.WORN); k.tube(PackedVector3Array([Vector3(-1.02, POD.y, POD.z), Vector3(1.02, POD.y, POD.z)]), 0.13, 12)
	for sx: float in [1.0, -1.0]:
		k.paint(STEEL, 0.75, 0.4, ArtKit.IRON); k.at(Vector3(sx * 0.62, POD.y, POD.z), Vector3(0, 0, PI * 0.5)); k.cyl(0.21, 0.21, 0.13, 12); k.pop()
		k.paint(PALE, 0.9, 0.25); k.tube(PackedVector3Array([Vector3(sx * 0.4, 2.56, -0.3), Vector3(sx * 0.86, 3.12, POD.z)]), 0.045, 8)   # (a ram under the axle)
		k.paint(IRON, 0.7, 0.5, ArtKit.IRON); k.tube(PackedVector3Array([Vector3(sx * 0.4, 2.56, -0.3), Vector3(sx * 0.64, 2.85, -0.25)]), 0.075, 8)
	_dwarf(k, tc); _cage(k)
	for sx: float in [1.0, -1.0]: _shield(k, sx, tc)

## the iron dwarf in his seat: pale plates, a ribbed neck, a helm with a slit of light, a beard of brass; his side's colour on
## his shoulders and knees; his hands on two levers, his boots to the front
static func _dwarf(k: ArtKit, tc: Color) -> void:
	k.at(Vector3(0, 2.62, -0.1), Vector3.ZERO, Vector3.ONE * 1.6)
	k.paint("2e2620", 0.1, 0.75, ArtKit.LEATHER); k.rbox(Vector3(0.44, 0.12, 0.34), Vector3(0, -0.02, 0.0), 0.03, 1); k.rbox(Vector3(0.4, 0.42, 0.1), Vector3(0, 0.24, -0.2), 0.03, 1)   # (the seat)
	k.paint(IRON, 0.7, 0.5, ArtKit.IRON); k.ball(Vector3(0, 0.1, 0.02), Vector3(0.19, 0.13, 0.16), 12, 6)
	k.paint(PALE, 0.75, 0.36, ArtKit.WORN); k.ball(Vector3(0, 0.29, 0.03), Vector3(0.235, 0.2, 0.19), 14, 8)   # (his breastplate)
	k.paint(BRONZE, 1.0, 0.34, ArtKit.WORN); k.at(Vector3(0, 0.15, 0.025)); k.torus(0.2, 0.022, 16, 5); k.pop()
	k.paint(AMBER, 0.0, 0.4, ArtKit.PLAIN, 5, 1.0); k.at(Vector3(0, 0.29, 0.215)); k.gem(0.035, 0.05, 0.05, 6); k.pop()
	for i in 4: k.paint(STEEL2 if i % 2 == 0 else PALE, 0.8, 0.4, ArtKit.IRON); k.at(Vector3(0, 0.47 + i * 0.03, 0.03)); k.torus(0.1 - i * 0.004, 0.018, 14, 5); k.pop()
	# the helm: a rounded cap, a ridge of bronze over it, cheeks, the slit
	k.paint(PALE, 0.8, 0.32, ArtKit.WORN); k.ball(Vector3(0, 0.67, 0.03), Vector3(0.13, 0.125, 0.135), 14, 9)
	k.paint("14161a", 0.6, 0.35, ArtKit.IRON); k.rbox(Vector3(0.21, 0.085, 0.08), Vector3(0, 0.672, 0.13), 0.025, 1)
	k.paint("ffd23a", 0.0, 0.4, ArtKit.PLAIN, 6, 1.0); k.rbox(Vector3(0.165, 0.032, 0.02), Vector3(0, 0.68, 0.166), 0.008, 1)
	k.paint(BRONZE, 1.0, 0.32, ArtKit.WORN); k.rbox(Vector3(0.022, 0.085, 0.03), Vector3(0, 0.665, 0.172), 0.008, 1)
	k.paint(BRONZE, 1.0, 0.32, ArtKit.WORN); k.tube(ArtKit.spline([Vector3(0, 0.7, 0.18), Vector3(0, 0.79, 0.11), Vector3(0, 0.815, 0.02), Vector3(0, 0.76, -0.09), Vector3(0, 0.66, -0.12)], 3), 0.02, 6)
	k.at(Vector3(0, 0.615, 0.03)); k.torus(0.128, 0.014, 16, 5); k.pop()
	# the beard: a broad one beaten out of brass, its locks ridges down it to one point, a band round it; two plaits at its sides
	var rows: Array = []
	for j in 5:
		var u := j / 4.0; var y := lerpf(0.6, 0.31, u); var w := [0.085, 0.1, 0.088, 0.058, 0.012][j] as float; var row := PackedVector3Array()
		for q in 9:
			var a := (q / 8.0 - 0.5) * PI * 0.92; row.push_back(Vector3(sin(a) * w, y, 0.115 + sin(u * PI) * 0.03 + u * 0.075 + cos(a) * (0.055 + (0.012 if q % 2 == 0 else -0.004) * (1.0 - u * 0.6))))
		rows.push_back(row)
	k.paint(BRASS, 1.0, 0.3, ArtKit.WORN); k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3.BACK)
	k.paint(COPPER, 1.0, 0.3, ArtKit.WORN); k.rbox(Vector3(0.12, 0.022, 0.03), Vector3(0, 0.4, 0.238), 0.008, 1)
	for sx: float in [1.0, -1.0]:
		k.paint(BRASS, 1.0, 0.3, ArtKit.WORN); k.tube(PackedVector3Array([Vector3(sx * 0.085, 0.6, 0.12), Vector3(sx * 0.115, 0.5, 0.15), Vector3(sx * 0.11, 0.38, 0.19)]), PackedFloat32Array([0.022, 0.024, 0.008]), 6)
	for sx: float in [1.0, -1.0]:
		k.paint(tc, 0.35, 0.4, ArtKit.WORN); k.ball(Vector3(sx * 0.29, 0.44, 0.0), Vector3(0.135, 0.105, 0.135), 12, 7)   # (his shoulders)
		k.paint(BRONZE, 1.0, 0.34, ArtKit.WORN); k.at(Vector3(sx * 0.29, 0.415, 0.0)); k.torus(0.132, 0.013, 14, 4); k.pop()
		k.paint(STEEL2, 0.7, 0.45, ArtKit.IRON); k.tube(ArtKit.spline([Vector3(sx * 0.3, 0.4, 0.0), Vector3(sx * 0.345, 0.2, 0.06), Vector3(sx * 0.29, 0.13, 0.2), Vector3(sx * 0.235, 0.15, 0.33)], 3), PackedFloat32Array([0.062, 0.062, 0.06, 0.056, 0.058, 0.058, 0.055, 0.05, 0.046, 0.044]), 8)
		k.paint(PALE, 0.8, 0.35, ArtKit.WORN); k.ball(Vector3(sx * 0.23, 0.155, 0.345), Vector3(0.05, 0.055, 0.05), 8, 5)
		k.paint(IRON, 0.7, 0.45, ArtKit.IRON); k.tube(PackedVector3Array([Vector3(sx * 0.225, -0.06, 0.37), Vector3(sx * 0.225, 0.23, 0.33)]), 0.017, 6)
		k.paint(AMBER, 0.0, 0.4, ArtKit.PLAIN, 5, 1.0); k.ball(Vector3(sx * 0.225, 0.245, 0.328), Vector3.ONE * 0.026, 7, 5)
		# the legs: to the front, knees up, big pale boots
		k.paint(STEEL2, 0.7, 0.48, ArtKit.IRON); k.tube(PackedVector3Array([Vector3(sx * 0.1, 0.03, 0.08), Vector3(sx * 0.17, 0.085, 0.36)]), PackedFloat32Array([0.085, 0.07]), 9); k.tube(PackedVector3Array([Vector3(sx * 0.17, 0.085, 0.36), Vector3(sx * 0.19, -0.03, 0.6)]), PackedFloat32Array([0.066, 0.06]), 9)
		k.paint(tc, 0.35, 0.4, ArtKit.WORN); k.ball(Vector3(sx * 0.172, 0.1, 0.385), Vector3(0.08, 0.075, 0.08), 10, 6)
		k.paint(PALE, 0.8, 0.34, ArtKit.WORN); k.tube(PackedVector3Array([Vector3(sx * 0.18, 0.04, 0.46), Vector3(sx * 0.19, -0.03, 0.6)]), PackedFloat32Array([0.076, 0.082]), 9)
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(sx * 0.195, -0.045, 0.67))); k.rbox(Vector3(0.15, 0.22, 0.13), Vector3.ZERO, 0.035, 2); k.paint(BRONZE, 1.0, 0.36, ArtKit.WORN); k.rbox(Vector3(0.155, 0.07, 0.14), Vector3(0, 0.09, 0.0), 0.02, 1); k.pop()
	k.pop()

## the cage of tubes about him: up before him, over his head, back to the engine; a collar at each joint
static func _cage(k: ArtKit) -> void:
	var P := [Vector3(0.45, 2.44, 1.06), Vector3(0.48, 3.02, 1.16), Vector3(0.42, 4.2, 0.5), Vector3(0.38, 4.06, -0.5)]
	k.paint(RUST, 0.85, 0.42, ArtKit.WORN)
	for sx: float in [1.0, -1.0]:
		var q := PackedVector3Array()
		for v: Vector3 in P: q.push_back(Vector3(v.x * sx, v.y, v.z))
		k.tube(q, 0.05, 8)
	for i in 3: k.tube(PackedVector3Array([Vector3(-P[i].x, P[i].y, P[i].z), P[i]]), 0.046, 8)
	k.tube(PackedVector3Array([Vector3(-0.4, 4.13, 0.0), Vector3(0.4, 4.13, 0.0)]), 0.04, 7)
	k.paint(BRASS, 1.0, 0.3, ArtKit.WORN)
	for sx: float in [1.0, -1.0]:
		for i in 3: k.ball(Vector3(P[i].x * sx, P[i].y, P[i].z), Vector3.ONE * 0.075, 9, 6)

## a great shield at his side (sx 1 the right): a curved plate, its rim pale, the inner panel his side's colour, four slits of light
static func _shield(k: ArtKit, sx: float, tc: Color) -> void:
	# its outline as (forward, up), from the axle's side; it stands between the cage and the launcher, turned a little to the front
	var out := _pts([[-0.02, -0.72], [0.62, -0.86], [0.98, -0.5], [1.0, 0.2], [0.72, 0.72], [0.12, 0.84], [-0.1, 0.5]]); var inn := PackedVector2Array(); var c := Vector2(0.46, -0.02)
	for q in out: inn.push_back(c + (q - c) * 0.74)
	# (x of the outline forward, y up; the slab's own z across: outward for the right one)
	var b := Basis(Vector3(-sx * 0.22, 0.0, 0.975), Vector3.UP, Vector3(sx * 0.975, 0.0, 0.22))
	if sx > 0.0: b = Basis(b.x, b.y, b.z)
	k.push(Transform3D(b, Vector3(sx * 0.8, 3.24, 0.12)))
	k.paint(PALE, 0.75, 0.36, ArtKit.WORN); k.extrude(out, 0.12, 0.035, 1)
	k.paint(tc, 0.35, 0.45, ArtKit.WORN); k.extrude(inn, 0.165, 0.02, 1)
	for s: float in [1.0, -1.0]:
		k.push(Transform3D(Basis(Vector3(s, 0, 0), Vector3.UP, Vector3(0, 0, s)), Vector3(0.46, 0.06, 0))); _wear(k, 0.66, 1.05, 0.085, 71 + int(s), 14); k.pop()
	k.paint(AMBER, 0.0, 0.45, ArtKit.PLAIN, 5, 0.9)
	for i in 4:
		var y := -0.42 + i * 0.11
		for s: float in [1.0, -1.0]: _bx(k, Vector3(0.36, 0.035, 0.012), Vector3(0.46, y, s * 0.086))
	k.pop()

# ---------------- the launchers ----------------
## the right launcher, from where it hangs on the axle: a tall box leaning out, a thick frame of its side's colour round its
## face, three eight-sided mouths in it one over another with a rune crystal down each, a drum and a fin at its back
static func _pod(k: ArtKit, tc: Color) -> void:
	k.push(Transform3D(Basis(Vector3.BACK, -LEAN), Vector3(0.3, 0.0, 0.0)))   # (leaning: its top out)
	var cy := 0.3; var w := 0.74; var h := 2.16; var f := 0.78
	k.paint(BODY, 0.65, 0.48, ArtKit.IRON); k.at(Vector3(0, cy, 0.2)); k.extrude(_cut(w, h, 0.13), 1.14, 0.03, 1); k.pop()
	k.paint(STEEL2, 0.65, 0.5, ArtKit.IRON); k.at(Vector3(0, cy, -0.5)); k.extrude(_cut(w * 0.8, h * 0.72, 0.12), 0.5, 0.04, 1); k.pop()
	# the frame round its face, the plates round its mouths
	var loop := PackedVector3Array()
	for q in _cut(w + 0.02, h + 0.02, 0.16): loop.push_back(Vector3(q.x, cy + q.y, f))
	k.paint(tc, 0.35, 0.42, ArtKit.WORN); k.sweep(loop, ArtKit.circle(k.sides(8), 0.07), Vector2.ONE, Vector3.BACK, true, false, true, 0.0, PackedFloat32Array(), true)
	for i in 3:
		var y := cy + (i - 1) * 0.68
		k.paint(tc, 0.35, 0.45, ArtKit.WORN); _along(k, Vector3(0, y, f - 0.02), _pts([[0.32, 0.0], [0.32, 0.05], [0.275, 0.1], [0.0, 0.1]]), 8, false, PI / 8.0)
		k.paint(PALE, 0.8, 0.34, ArtKit.WORN); _along(k, Vector3(0, y, f + 0.06), _pts([[0.2, 0.0], [0.255, 0.1], [0.255, 0.17], [0.2, 0.19]]), 8, false, PI / 8.0)
		k.paint(STEEL2, 0.75, 0.42, ArtKit.IRON); _bore(k, Vector3(0, y, f + 0.06), 0.2, 0.19, 0.12, 0.03)   # (narrowing in to the bore)
		k.paint(AMBER, 0.1, 0.15, ArtKit.CRYSTAL, 1, 1.0); k.at(Vector3(0, y, f + 0.075), Vector3(PI * 0.5, 0, 0)); k.gem(0.085, 0.06, 0.01, 8, PI / 8.0); k.pop()
		k.paint(BRONZE, 1.0, 0.34, ArtKit.WORN)
		for sx: float in [1.0, -1.0]: _bolt(k, Vector3(sx * 0.295, y + 0.3, f + 0.02), Vector3.BACK, 0.032)
	k.at(Vector3(0, cy, f + 0.004)); _wear(k, w * 0.9, h * 0.96, 0.0, 57, 16); k.pop()
	# its outer side: warm slats, a rune
	k.push(Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3.RIGHT), Vector3(w * 0.5, cy, 0.2)))
	for i in 4:
		k.at(Vector3(-0.22 + i * 0.12, -0.5, 0.004), Vector3(0, 0, -0.35)); k.paint(DARK, 0.3, 0.6); _bx(k, Vector3(0.085, 0.42, 0.016), Vector3.ZERO); k.paint(AMBER, 0.0, 0.5, ArtKit.PLAIN, 5, 0.85); _bx(k, Vector3(0.045, 0.36, 0.02), Vector3(0, 0, 0.004)); k.pop()
	k.paint(tc, 0.35, 0.45, ArtKit.WORN); k.extrude(_cut(0.66, 0.74, 0.12), 0.05, 0.015, 1)
	k.paint(AMBER, 0.0, 0.4, ArtKit.PLAIN, 5, 1.0); k.rune(12, 0.44, 0.05, 0.032); _wear(k, 0.62, 0.7, 0.028, 61, 14)
	k.at(Vector3(0, 0.78, 0.0)); _wear(k, 1.0, 0.5, 0.004, 63, 8); k.pop()
	k.paint(PALE, 0.8, 0.35); for sx: float in [1.0, -1.0]: for sy: float in [1.0, -1.0]: _bolt(k, Vector3(sx * 0.27, sy * 0.31, 0.022), Vector3.BACK, 0.028)
	k.pop()
	# behind: the drum it loads from, a round disc in its back; over it a fin
	k.paint(DARK, 0.5, 0.5, ArtKit.IRON); _along(k, Vector3(0, cy, -1.0), _pts([[0.0, 0.0], [0.33, 0.0], [0.38, 0.05], [0.38, 0.36], [0.0, 0.36]]), 16)
	k.paint(BRONZE, 1.0, 0.34, ArtKit.WORN); _along(k, Vector3(0, cy, -1.03), _pts([[0.0, 0.0], [0.2, 0.0], [0.22, 0.05]]), 14)
	k.paint(IRON, 0.65, 0.48, ArtKit.IRON); k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(0, cy, 0)))
	k.extrude(_pts([[0.45, 1.06], [0.1, 1.42], [-0.32, 1.52], [-0.26, 1.06]]), 0.13, 0.03, 1); k.extrude(_pts([[0.3, -1.06], [-0.1, -1.3], [-0.45, -1.3], [-0.3, -1.02]]), 0.13, 0.03, 1); k.pop()
	k.paint(tc, 0.35, 0.45, ArtKit.WORN); k.rbox(Vector3(0.5, 0.1, 0.72), Vector3(0, cy + h * 0.5 + 0.02, 0.32), 0.03, 1)
	k.pop()
## the inside of a mouth: eight sides narrowing from radius r0 at depth z0 in to r1 at z1, closed at the bottom
static func _bore(k: ArtKit, p: Vector3, r0: float, z0: float, r1: float, z1: float) -> void:
	k.at(p)
	for i in 8:
		var a := (i + 0.5) * TAU / 8.0; var b := (i + 1.5) * TAU / 8.0; var u := Vector3(cos(a), sin(a), 0); var v := Vector3(cos(b), sin(b), 0); var n := (-(u + v).normalized() + Vector3(0, 0, 0.5)).normalized()
		k.quad(u * r0 + Vector3(0, 0, z0), v * r0 + Vector3(0, 0, z0), v * r1 + Vector3(0, 0, z1), u * r1 + Vector3(0, 0, z1), n)
	k.paint("0c0d0f", 0.2, 0.7); var o := k.corners()
	for i in 8: var a := (i + 0.5) * TAU / 8.0; k._v(Vector3(cos(a) * r1, sin(a) * r1, z1), Vector3.BACK)
	for i in range(1, 7): k._tri(o, o + i, o + i + 1)
	k.pop()
static func _cut(w: float, h: float, c: float) -> PackedVector2Array:
	var a := w * 0.5; var b := h * 0.5
	return PackedVector2Array([Vector2(a - c, b), Vector2(-a + c, b), Vector2(-a, b - c), Vector2(-a, -b + c), Vector2(-a + c, -b), Vector2(a - c, -b), Vector2(a, -b + c), Vector2(a, b - c)])

## the sight of runes in the air before him: two broken rings, runes between them, a mark in the middle
static func _sight(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 1.0)
	for ring: Array in [[0.3, 0.018, 5, 0.78], [0.2, 0.014, 3, 0.7]]:
		for i in int(ring[2]):
			var a0 := i * TAU / float(ring[2]); var a1 := a0 + TAU / float(ring[2]) * float(ring[3]); var m := 6
			for j in m:
				var b0 := lerpf(a0, a1, float(j) / m); var b1 := lerpf(a0, a1, float(j + 1) / m); var r0 := float(ring[0]) - float(ring[1]); var r1 := float(ring[0])
				k.quad(Vector3(cos(b0) * r0, sin(b0) * r0, 0), Vector3(cos(b0) * r1, sin(b0) * r1, 0), Vector3(cos(b1) * r1, sin(b1) * r1, 0), Vector3(cos(b1) * r0, sin(b1) * r0, 0), Vector3.BACK)
	for i in 6: k.push(Transform3D(Basis(Vector3.BACK, i * TAU / 6.0), Vector3.ZERO)); k.at(Vector3(0, 0.243, 0)); k.rune(70 + i, 0.055, 0.011, 0.0); k.pop(); k.pop()
	k.rune(7, 0.15, 0.022, 0.0)

## what it fires: a short shell of steel with fins, a rune of light round its brass nose, a tongue of flame behind. Its nose
## toward -z (what flies is turned by look_at)
static func _shell(k: ArtKit) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	k.paint(STEEL2, 0.7, 0.45, ArtKit.IRON); _along(k, Vector3.ZERO, _pts([[0.045, -0.24], [0.062, -0.2], [0.07, 0.1]]), 10)
	k.paint(AMBER, 0.0, 0.4, ArtKit.PLAIN, 1, 1.0); _along(k, Vector3.ZERO, _pts([[0.072, 0.1], [0.072, 0.135]]), 10)
	k.paint(BRASS, 1.0, 0.28, ArtKit.WORN); _along(k, Vector3.ZERO, _pts([[0.07, 0.135], [0.055, 0.2], [0.03, 0.26], [0.0, 0.285]]), 10)
	k.paint(COPPER, 1.0, 0.34, ArtKit.WORN)
	for i in 4: k.push(Transform3D(Basis(Vector3.BACK, i * PI * 0.5 + PI * 0.25), Vector3.ZERO)); _bx(k, Vector3(0.014, 0.1, 0.14), Vector3(0, 0.1, -0.17)); k.pop()
	k.paint("ffd68a", 0.0, 0.5, ArtKit.PLAIN, 1, 1.0); _along(k, Vector3.ZERO, _pts([[0.0, -0.5], [0.03, -0.36], [0.04, -0.24]]), 8)
	k.pop()
static var _shell_m: ShaderMaterial = null
static func shell() -> MeshInstance3D:
	if _shell_m == null: _shell_m = RaceArt.mat(false, {1: [Color(AMBER), 3.2]})
	var m := MeshInstance3D.new(); m.mesh = RaceArt.built("turret_shell", func(q: ArtKit) -> void: _shell(q)); m.material_override = _shell_m; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

# ---------------- the whole of it, alive ----------------
## One turret standing: rig.root goes where it stands; update() each frame. aim() turns the table and the launchers toward a
## point, fire() gives the next mouth (its place in the world) and jolts its launcher, struck()/mended() are a blow and a
## hammer's stroke on it, state() its health (its lights and soot by it), fold() puts it away, ruin() breaks it; it is over
## (done) when nothing of it is left
class Rig:
	var root := Node3D.new(); var base: MeshInstance3D; var top := Node3D.new(); var pods: Array[Node3D] = []; var sight: MeshInstance3D
	var mat: ShaderMaterial; var sight_mat: StandardMaterial3D; var fx: Fx = null
	var size := 1.0; var yaw := 0.0; var pitch := 0.0; var want_yaw := 0.0; var want_pitch := 0.0
	var age := 0.0; var going := ""; var gone_t := 0.0; var done := false; var health := 1.0; var home := 0.0
	var _next := 0; var _kick := [0.0, 0.0]; var _hot := 0.0; var _flash := 0.0; var _fly: Array = []; var _smoke := 0.0; var _lock := 0.0

	## stood at a place, facing a way (yaw): its base squared to the world, so that it fills the box it stands in
	## (RuneTower.stand), and what turns on it facing that way
	func place(at: Vector3, way: float) -> void:
		root.position = at; root.rotation.y = snappedf(way, PI * 0.5); home = wrapf(way - root.rotation.y, -PI, PI); yaw = home; want_yaw = home; top.rotation.y = yaw

	func aim(at: Vector3) -> void:
		var from := root.global_position + Vector3(0, EYE * size, 0); var d := at - from
		want_yaw = atan2(d.x, d.z) - root.rotation.y; want_pitch = clampf(-atan2(d.y, Vector2(d.x, d.z).length()), -0.9, 0.6); _lock = 0.6

	## whether its launchers point (nearly) at what it was told to aim at
	func on_target() -> bool: return absf(wrapf(want_yaw - yaw, -PI, PI)) < 0.35

	## the mouths left and right in turn, from the bottom up
	func mouth(i := -1) -> Vector3:
		var j := _next if i < 0 else i; var p := pods[j % 2]; var m: Vector3 = MOUTHS[(j / 2) % 3]
		return p.global_transform * Vector3(m.x * (1.0 if j % 2 == 0 else -1.0), m.y, m.z)
	func fire() -> Vector3:
		var at := mouth(); _kick[_next % 2] = 1.0; _hot = 1.0; _next = (_next + 1) % 6
		if fx != null:
			var d := pods[0].global_transform.basis.z.normalized()
			fx.glow(at, d * 1.5, 0.12, 0.5 * size, 0.1, Color(1.0, 0.75, 0.35, 0.95)); fx.puff(at - d * 0.4, 2, 0.5 * size, 0.5)
		return at
	func struck(at: Vector3) -> void:
		_flash = maxf(_flash, 0.35)
		if fx != null: fx.sparks(at, 4, [1.0, 0.75, 0.4], 3.0)
	func mended() -> void: _flash = 1.0
	func state(h: float) -> void: health = clampf(h, 0.0, 1.0)
	func fold() -> void:
		if going == "": going = "fold"; gone_t = 0.0; _steam(8)
	func ruin() -> void:
		if going != "": return
		going = "ruin"; gone_t = 0.0; health = 0.0; mat.set_shader_parameter("skin_char", 0.62)
		RaceArt.set_glow(mat, 1, Color(AMBER), 0.0); RaceArt.set_glow(mat, 5, Color("ff5a1a"), 0.35); RaceArt.set_glow(mat, 6, Color(AMBER), 0.0); sight.visible = false
		for i in 2:   # (the launchers fly off, the rest of what turns tips over)
			var s := 1.0 if i == 0 else -1.0; var side := top.global_transform.basis.x * s
			_fly.push_back({"n": pods[i], "v": side.normalized() * 3.4 + Vector3(0, 5.2, 0), "w": Vector3(randf_range(-2, 2), randf_range(-2, 2), -s * randf_range(2.0, 3.6)), "down": false})
		if fx != null:
			var c := root.global_position
			for y: float in [1.0, 2.4, 3.8]: fx.puff(c + Vector3(0, y * size, 0), 7, 1.7 * size, 0.9)
			fx.chunks(c + Vector3(0, 2.4 * size, 0), 16, 0.26 * size, "metal"); fx.sparks(c + Vector3(0, 3.0 * size, 0), 22, [1.0, 0.65, 0.25], 7.0)
			for i in 10: var a := i * TAU / 10.0; fx.glow(c + Vector3(cos(a) * 0.6, 2.4 * size, sin(a) * 0.6), Vector3(cos(a) * 5.0, randf_range(0.5, 4.0), sin(a) * 5.0), 0.5, 1.1 * size, 0.1, Color(1.0, 0.5, 0.12, 0.9), 0.0, 1.5)
	func _steam(n: int) -> void:
		if fx == null: return
		var c := root.global_position
		for i in n: var a := i * TAU / n; fx.glow(c + Vector3(cos(a) * 1.5 * size, 0.2, sin(a) * 1.5 * size), Vector3(cos(a) * 1.8, 1.4, sin(a) * 1.8), 0.8, 0.7 * size, 1.3 * size, Color(0.9, 0.95, 1.0, 0.4), 0.0, 1.2)

	func update(dt: float) -> void:
		if done: return
		age += dt; _hot = maxf(0.0, _hot - dt * 3.0); _flash = maxf(0.0, _flash - dt * 2.6); _lock = maxf(0.0, _lock - dt)
		if going == "ruin": _ruined(dt); return
		var g := minf(1.0, age / GROW)
		if going == "fold": gone_t += dt; g = 1.0 - minf(1.0, gone_t / FOLD); if gone_t >= FOLD: _away(); return
		if age - dt <= 0.0: _steam(12)
		# building up: the base out of the ground, then what turns, then the launchers swing out (and back again when it folds)
		var b := _ease(g / 0.5); var t := _ease((g - 0.28) / 0.5); var o := _ease((g - 0.55) / 0.45)
		base.scale = Vector3(lerpf(0.7, 1.0, b), maxf(0.02, b), lerpf(0.7, 1.0, b)); top.scale = Vector3.ONE * maxf(0.02, t); top.position.y = lerpf(-1.2, 0.0, t) * (1.0 if t < 1.0 else 0.0); top.visible = t > 0.02
		# it turns: the table round, the launchers up and down; at rest it looks about
		if _lock <= 0.0: want_yaw = home + sin(age * 0.5) * 0.7; want_pitch = 0.0
		yaw += clampf(wrapf(want_yaw - yaw, -PI, PI), -dt * 5.5, dt * 5.5); pitch += clampf(want_pitch - pitch, -dt * 3.0, dt * 3.0)
		top.rotation.y = yaw
		for i in 2:
			_kick[i] = maxf(0.0, float(_kick[i]) - dt * 4.5); var kk: float = _kick[i] * _kick[i]; var s := 1.0 if i == 0 else -1.0
			pods[i].rotation = Vector3(pitch + (1.0 - o) * 1.5 - kk * 0.05, 0.0, 0.0); pods[i].position = Vector3(POD.x * s * lerpf(0.55, 1.0, o), POD.y, POD.z - kk * 0.16)
		sight.visible = o >= 1.0; sight.rotation.z = age * 0.6; sight.scale = Vector3.ONE * (1.0 + 0.08 * sin(age * 5.0) + _hot * 0.2)
		sight_mat.albedo_color.a = (0.85 if _lock > 0.0 else 0.45) * (0.6 + 0.4 * minf(1.0, health * 1.6)) * (0.35 if health < 0.3 and sin(age * 31.0) > 0.4 else 1.0)
		# its lights by its health (they falter when it is low), brighter as it shoots or is mended; soot on it below half
		var fail := 1.0 if health > 0.35 else (0.35 + 0.65 * absf(sin(age * 9.0 + sin(age * 23.0))))
		RaceArt.set_glow(mat, 1, Color(AMBER), 0.55 + (0.5 if _lock > 0.0 else 0.0) + _hot * 3.0 + _flash * 1.5); RaceArt.set_glow(mat, 5, Color(AMBER).lerp(Color("fff1c4"), _flash * 0.5), (1.3 + _flash * 3.0) * fail * o + 0.15); RaceArt.set_glow(mat, 6, Color("ffd23a"), 2.6 * fail * o)
		mat.set_shader_parameter("skin_char", clampf((0.55 - health) * 0.9, 0.0, 0.42))
		if fx != null and going == "":
			_smoke -= dt
			if _smoke <= 0.0:
				_smoke = 0.11 if health < 0.5 else 0.3
				var c := top.global_transform * Vector3(0.26 if randf() < 0.5 else -0.26, 5.35, -0.74)
				fx.glow(c, Vector3(randf_range(-0.2, 0.2), 1.6, randf_range(-0.2, 0.2)), 1.0, 0.22 * size, 0.6 * size, Color(0.92, 0.95, 1.0, 0.4) if health >= 0.5 else Color(0.12, 0.11, 0.11, 0.55), 0.0, 0.6)
				if health < 0.35 and randf() < 0.5: fx.sparks(top.global_transform * Vector3(randf_range(-1.1, 1.1), randf_range(2.6, 4.4), randf_range(-0.6, 0.6)), 3, [1.0, 0.7, 0.3], 2.4)

	func _ease(u: float) -> float: var q := clampf(u, 0.0, 1.0); return 1.0 - pow(1.0 - q, 3.0)
	func _ruined(dt: float) -> void:
		gone_t += dt
		var floor_y := root.global_position.y
		for q: Dictionary in _fly:
			if q.down: continue
			var n: Node3D = q.n; var v: Vector3 = q.v; v.y -= 14.0 * dt; q.v = v; n.global_position += v * dt; n.rotation += (q.w as Vector3) * dt
			if n.global_position.y < floor_y + 0.42 * size and v.y < 0.0: q.down = true; if fx != null: fx.puff(n.global_position, 4, 1.0 * size, 0.7)
		var tip := minf(1.0, gone_t / 0.7); var hold := Vector3.ZERO   # (the pods stay in the world as the top tips: they were lifted out of it)
		top.rotation.x = tip * tip * 0.42; top.position.y = hold.y - tip * tip * 0.5 * size
		_smoke -= dt
		if fx != null and _smoke <= 0.0 and gone_t < WRECK - 0.6: _smoke = 0.09; fx.glow(root.global_position + Vector3(randf_range(-0.7, 0.7), randf_range(1.2, 2.8) * size, randf_range(-0.7, 0.7)), Vector3(0, 1.8, 0), 1.3, 0.5 * size, 1.4 * size, Color(0.08, 0.07, 0.07, 0.6), 0.0, 0.6)
		var left := clampf((WRECK - gone_t) / 0.6, 0.0, 1.0)
		if left < 1.0: root.scale = Vector3(size, size * maxf(0.02, left), size)
		if gone_t >= WRECK: _away()
	func _away() -> void: done = true; root.visible = false; root.queue_free()

## a turret for a side ("us", "them"), its foot at the origin of rig.root, facing +z; k its size (1: H tall)
static func make(team: String, k := 1.0, fx: Fx = null) -> Rig:
	var r := Rig.new(); r.size = k; r.root.name = "RuneTurret"; r.root.scale = Vector3.ONE * k
	var tc := Color(str(RaceArt.BODY_TEAM.get(team, RaceArt.BODY_TEAM.us))); var d := 0.7
	r.mat = RaceArt.mat(false, {1: [Color(AMBER), 1.5], 5: [Color(AMBER), 1.3], 6: [Color("ffd23a"), 2.6]}); r.mat.set_shader_parameter("pscale", 1.6); r.mat.set_shader_parameter("far", 40.0)
	r.base = _part(r.root, RaceArt.built("turret_base_" + team, func(q: ArtKit) -> void: _base(q, tc), d), r.mat)
	r.root.add_child(r.top); _part(r.top, RaceArt.built("turret_top_" + team, func(q: ArtKit) -> void: _table(q, tc), d), r.mat)
	for i in 2:
		var p := Node3D.new(); r.top.add_child(p); p.position = Vector3(POD.x if i == 0 else -POD.x, POD.y, POD.z); r.pods.push_back(p)
		_part(p, RaceArt.built("turret_pod_%s_%d" % [team, i], func(q: ArtKit) -> void:
			if i == 1: q.push(Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO))
			_pod(q, tc)
			if i == 1: q.pop(), d), r.mat)
	r.sight = MeshInstance3D.new(); r.sight.mesh = RaceArt.built("turret_sight", func(q: ArtKit) -> void: _sight(q)); r.sight.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := Gfx.unlit(Color(1.0, 0.66, 0.2, 0.85) if team == "us" else Color(1.0, 0.24, 0.12, 0.85), false); sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.cull_mode = BaseMaterial3D.CULL_DISABLED; sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	r.sight_mat = sm; r.sight.material_override = Gfx.see_through(sm); r.top.add_child(r.sight); r.sight.position = Vector3(0, 3.08, 1.24)
	r.update(0.0); r.fx = fx   # (its smoke and sparks once it is in the world)
	return r
## its parts, its shell and its wall as they are drawn, to be made ready behind the briefing (Rehearsal, 1.105.0): [a mesh, a
## look]; and its meshes are made by this, not as the first one is built in the middle of the fight
static func first(team: String) -> Array:
	var l: Array = []; var rig := make(team); var s := shell(); var w := wall()
	for n: MeshInstance3D in rig.root.find_children("*", "MeshInstance3D", true, false) + [s, w]: l.push_back([n.mesh, n.material_override])
	rig.root.free(); s.free(); w.free(); return l
static func _part(parent: Node3D, m: Mesh, mt: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = mt; parent.add_child(mi)
	return mi

# ---------------- what goes with it, in stage 6 (RealmLook) and at the 주인공's side (HeroTower) ----------------
## a missile's motor as it flies (v: its way): its flame, and the smoke it leaves behind it
static func trail(fx: Fx, at: Vector3, v: Vector3) -> void:
	if fx == null: return
	var back := -v.normalized() * 0.28
	fx.glow(at + back, back * 4.0, 0.12, 0.24, 0.05, Color(1.0, 0.72, 0.3, 0.9)); fx.glow(at + back * 2.0, Vector3(0, 0.25, 0), 0.7, 0.14, 0.42, Color(0.75, 0.76, 0.8, 0.3))
## ...bursting: small, for one of them does what a rifle's shot does (k: the turret's size)
static func burst(fx: Fx, at: Vector3, k: float) -> void:
	if fx == null: return
	fx.glow(at, Vector3.ZERO, 0.1, 0.9 * k, 0.3, Color(1.0, 0.82, 0.5, 0.95)); fx.sparks(at, 6, [1.0, 0.75, 0.35], 4.0); fx.puff(at, 2, 0.35, 0.45)
	for i in 5: fx.glow(at, Vector3(randf_range(-1, 1), randf_range(-0.2, 1), randf_range(-1, 1)).normalized() * 2.6, 0.28, 0.34 * k, 0.06, Color(1.0, 0.5, 0.15, 0.85), 0.0, 3.0)
## a stroke of the hammer on it (at) that gave it `back` of its health: sparks off the plate it struck, runes of light running
## up all of it (foot: where it stands, k: its size)
static func mend(fx: Fx, foot: Vector3, k: float, at: Vector3, back: float) -> void:
	if fx == null: return
	fx.sparks(at, 12 if back > 0.0 else 5, [1.0, 0.8, 0.4], 4.5)
	fx.glow(at, Vector3.ZERO, 0.14, 0.7, 0.2, Color(1.0, 0.86, 0.5, 0.95))
	if back <= 0.0: return
	for i in 14: var a := i * TAU / 14.0; fx.glow(foot + Vector3(cos(a) * 1.55 * k, randf_range(0.2, 1.0), sin(a) * 1.55 * k), Vector3(0, randf_range(2.6, 4.4), 0), 0.7, 0.2, 0.04, Color(1.0, 0.78, 0.32, 0.9), 0.0, 0.6)
## the steam along the rim of its wall (c: its middle, r: how far out), now and then
static func steam(fx: Fx, c: Vector3, r: float, dt: float) -> void:
	if fx == null or randf() >= dt * 12.0: return
	var a := randf() * TAU; fx.glow(c + Vector3(cos(a) * r, randf_range(0.2, 2.0), sin(a) * r), Vector3(0, 0.6, 0), 0.8, 0.5, 0.8, Color(0.9, 0.97, 1.0, 0.3))
## the wall itself: half a ball of thin steam, a metre across its middle either way (scaled to how far it reaches)
const WALL := Color(0.72, 0.9, 1.0, 0.2)
static func wall() -> MeshInstance3D:
	var s := SphereMesh.new(); s.radius = 1.0; s.height = 1.0; s.is_hemisphere = true; s.radial_segments = 20; s.rings = 8
	var m := Gfx.unlit(WALL, false); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new(); mi.mesh = s; mi.material_override = Gfx.see_through(m); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi
