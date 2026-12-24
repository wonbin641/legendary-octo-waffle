class_name BaseKit
## What stands on the air base of 최종장1 ((다음 버전)), each built into an ArtKit in its own frame (x along the runway, -z
## toward it, its foot at 0), whole and as the bombs leave it: the control tower, hangars, shelters for one jet each, the
## radar in its dome, fuel tanks, the store of ammunition, offices, masts, parked jets, the sandbags. AirbaseArt.solid() is
## what they wear. By eye from what such places look like; nothing measured from a real one.

const C := AirbaseArt.CONC; const ST := AirbaseArt.STEEL; const CR := AirbaseArt.CORR; const PN := AirbaseArt.PANE; const P := AirbaseArt.PLAIN; const TF := AirbaseArt.TURF; const CH := AirbaseArt.CHAR; const GL := AirbaseArt.GLASS

static func ngon(n: int, r: float, y: float, a0 := 0.0) -> PackedVector3Array:
	var o := PackedVector3Array()
	for i in n: var a := a0 + TAU * i / n; o.push_back(Vector3(cos(a) * r, y, sin(a) * r))
	return o
## an upright prism of n sides, from ring to ring (radius, height), flat-faced
static func prism(k: ArtKit, n: int, prof: Array, a0 := 0.0, top := true) -> void:
	var rings: Array = []
	for p: Array in prof: rings.push_back(ngon(n, p[0], p[1], a0))
	k.grid(rings, true, false)
	if top: k.cap(rings[-1], (rings[-1] as PackedVector3Array)[0] * Vector3(0, 1, 0) + Vector3.DOWN)
## a rod from a to b
static func rod(k: ArtKit, a: Vector3, b: Vector3, r: float, n := 5) -> void: k.tube(PackedVector3Array([a, b]), r, n, false)
## a railing round a ring of points
static func rail(k: ArtKit, pts: PackedVector3Array, h := 1.05, closed := true) -> void:
	k.paint("c9c9c2", 0.4, 0.5, ST); var n := pts.size()
	for i in n:
		rod(k, pts[i], pts[i] + Vector3(0, h, 0), 0.03, 4)
		if closed or i < n - 1:
			for y: float in [h, h * 0.5]: rod(k, pts[i] + Vector3(0, y, 0), pts[(i + 1) % n] + Vector3(0, y, 0), 0.025, 4)

# ---------------- what is left of things ----------------
## a heap of what fell down: a lumpy mound with blocks and bars sticking out of it
static func heap(k: ArtKit, c: Vector3, rx: float, rz: float, h: float, R: RandomNumberGenerator, blocks := 14, col := Color("77736a")) -> void:
	k.paint(col.darkened(0.35), 0.0, 0.95, CH); var rings: Array = []; var n := 18; var ph := R.randf() * 9.0
	for i in 6:
		var t := i / 5.0; var ring := PackedVector3Array()
		for j in n:
			var a := TAU * j / n; var w := 1.0 + 0.22 * sin(a * 3.0 + ph) + 0.14 * sin(a * 7.0 + ph * 2.0 + t * 4.0)
			ring.push_back(c + Vector3(cos(a) * rx * (1.0 - t) * w, h * (1.0 - pow(1.0 - t, 1.7)) * (0.86 + 0.14 * sin(a * 5.0 + ph)) - 0.1, sin(a) * rz * (1.0 - t) * w))
		rings.push_back(ring)
	k.grid(rings, true, true)
	for i in blocks:
		var a := R.randf() * TAU; var d := sqrt(R.randf()) * 1.05; var s := R.randf_range(0.35, 1.0) * minf(2.2, h * 0.5 + 0.5)
		k.paint(col.darkened(R.randf_range(0.0, 0.5)), 0.0, 0.94, C if R.randf() < 0.5 else CH)
		k.at(c + Vector3(cos(a) * rx * d, h * maxf(0.0, 1.0 - d) * 0.8 + s * 0.15, sin(a) * rz * d), Vector3(R.randf_range(-0.7, 0.7), R.randf() * TAU, R.randf_range(-0.7, 0.7)))
		k.slab(-s, -s * 0.16, -s * 0.6, s, s * 0.16, s * 0.6, true); k.pop()
	k.paint("4a3c33", 0.4, 0.8, ST)
	for i in blocks / 2:
		var a := R.randf() * TAU; var d := R.randf() * 0.8; var b := c + Vector3(cos(a) * rx * d, h * (1.0 - d) * 0.6, sin(a) * rz * d)
		rod(k, b, b + Vector3(R.randf_range(-1.6, 1.6), R.randf_range(0.6, 2.2), R.randf_range(-1.6, 1.6)), 0.05, 4)
## a wall standing broken along x from x0 to x1 at z, its top torn between lo and hi, thick through
static func torn(k: ArtKit, x0: float, x1: float, z: float, lo: float, hi: float, thick: float, R: RandomNumberGenerator, step := 1.1) -> void:
	var o := PackedVector2Array([Vector2(x0, -0.05), Vector2(x1, -0.05)]); var x := x1; var y := R.randf_range(lo, hi)
	while x > x0 + step * 0.6:
		o.push_back(Vector2(x, y)); x -= step * R.randf_range(0.5, 1.2); y = clampf(y + R.randf_range(-1.0, 1.0) * (hi - lo) * 0.55, lo, hi)
	o.push_back(Vector2(x0, y)); k.at(Vector3(0, 0, z)); k.extrude(o, thick, 0.0, 1); k.pop()
## the four walls of a box so broken
static func shell(k: ArtKit, w: float, d: float, lo: float, hi: float, thick: float, R: RandomNumberGenerator, step := 1.1) -> void:
	torn(k, -w / 2, w / 2, -d / 2, lo, hi, thick, R, step); torn(k, -w / 2, w / 2, d / 2, lo, hi, thick, R, step)
	for s: float in [-1.0, 1.0]:
		k.at(Vector3(s * w / 2, 0, 0), Vector3(0, PI / 2, 0)); torn(k, -d / 2, d / 2, 0.0, lo, hi, thick, R, step); k.pop()

# ---------------- the control tower ----------------
const TOWER_H := 31.0
static func tower(k: ArtKit) -> void:
	k.paint("cfcdc4", 0.0, 0.86, PN, 2.4); k.slab(-10, 0, -5, 10, 7.4, 6)
	k.paint("b9b7ae", 0.0, 0.88, C); k.slab(-10.3, 7.4, -5.3, 10.3, 8.1, 6.3, true); k.slab(-10.3, 0, -5.3, 10.3, 0.7, 6.3)
	for y: float in [3.3, 3.9]: k.slab(-10.12, y, -5.12, 10.12, y + 0.28, 6.12, true)
	k.paint("8b9094", 0.4, 0.6, ST); k.slab(3, 8.1, 1, 6, 9.6, 3.6); k.slab(7, 8.1, -2.4, 8.8, 9.2, -0.6)
	k.paint("5b6a72", 0.3, 0.5, ST); k.slab(-3.4, 0, -5.5, -0.6, 2.7, -5.0); k.paint("b9b7ae", 0.0, 0.88, C); k.slab(-4.6, 2.9, -7.4, 0.6, 3.2, -5.0, true)
	# the shaft: eight-sided, white, its stair's windows one over the other, a blue band up it
	k.at(Vector3(0, 0, 0.5)); k.paint("dedcd4", 0.0, 0.84, C); prism(k, 8, [[3.5, 0], [3.5, 20.4], [4.4, 21.2], [6.1, 22.6], [6.1, 23.3]], PI / 8)
	k.paint("2c4f86", 0.0, 0.7, P); k.slab(-0.85, 8.1, -3.32, 0.85, 20.2, -3.18, true)
	for i in 5: k.paint("20272c", 0.1, 0.12, GL); k.slab(-0.42, 9.3 + i * 2.35, -3.38, 0.42, 10.6 + i * 2.35, -3.3, true)
	for s: float in [-1.0, 1.0]:
		k.paint("8b9094", 0.5, 0.5, ST); rod(k, Vector3(s * 3.35, 8.2, 1.0), Vector3(s * 3.35, 21.4, 1.0), 0.09)
	rail(k, ngon(16, 5.9, 23.3, PI / 16))
	# the cab: glass all round, leaning out, dark inside
	k.paint("c9c8c1", 0.0, 0.8, P); prism(k, 8, [[4.3, 23.3], [4.35, 24.2]], PI / 8, false)
	k.paint("273338", 0.1, 0.08, GL); prism(k, 8, [[4.33, 24.2], [5.05, 27.4]], PI / 8, false)
	k.paint("d8d7d0", 0.2, 0.6, P); var a := ngon(8, 4.36, 24.2, PI / 8); var b := ngon(8, 5.1, 27.4, PI / 8)
	for i in 8:
		rod(k, a[i], b[i], 0.10, 4); rod(k, (a[i] + a[(i + 1) % 8]) / 2, (b[i] + b[(i + 1) % 8]) / 2, 0.045, 4)
	k.paint("dedcd4", 0.0, 0.84, P); prism(k, 8, [[5.0, 27.4], [6.0, 27.6], [6.0, 28.2], [5.3, 28.6]], PI / 8); k.cap(ngon(8, 5.95, 27.58, PI / 8), Vector3(0, 40, 0))
	k.paint("8b9094", 0.5, 0.5, ST)
	for q: Vector3 in [Vector3(2.4, 4.6, 0.05), Vector3(-2.9, 3.4, 0.04), Vector3(0.4, 6.2, -2.0), Vector3(-1.2, 2.6, 2.8), Vector3(3.4, 2.2, -2.2)]: rod(k, Vector3(q.x, 28.5, q.z), Vector3(q.x, 28.5 + q.y, q.z), 0.05)
	k.paint("e4e3dc", 0.0, 0.5, P); k.ball(Vector3(-1.6, 29.6, -1.4), Vector3(1.0, 1.1, 1.0), 14, 8); k.at(Vector3(1.6, 29.6, 1.6), Vector3(-0.9, 0.5, 0)); k.lathe(PackedVector2Array([Vector2(0.05, 0), Vector2(0.55, 0.10), Vector2(0.95, 0.34)]), 14); k.pop()
	k.paint("c03a2c", 0.0, 0.4, P); k.ball(Vector3(2.4, 33.2, 0.05), Vector3(0.16, 0.2, 0.16), 8, 6)
	k.pop()
static func tower_ruin(k: ArtKit, R: RandomNumberGenerator) -> void:
	k.paint("a9a69c", 0.0, 0.9, CH); shell(k, 20, 11, 1.5, 7.0, 0.35, R)
	k.at(Vector3(0, 0, 0.5)); var n := 16; var rings: Array = []
	for i in 7:
		var ring := PackedVector3Array(); var y := i * 2.0
		for j in n: var a := PI / 8 + TAU * j / n; ring.push_back(Vector3(cos(a) * 3.45, minf(y, 7.5 + 4.6 * absf(sin(a * 1.5 + 0.7)) + 0.9 * sin(a * 5.0)), sin(a) * 3.45))
		rings.push_back(ring)
	k.paint("c6c3b9", 0.0, 0.88, CH); k.grid(rings, true, false); var ins: Array = []
	for r: PackedVector3Array in rings:
		var q := PackedVector3Array()
		for p in r: q.push_back(Vector3(p.x * 0.88, p.y, p.z * 0.88))
		q.reverse(); ins.push_back(q)
	k.paint("2a2724", 0.0, 0.95, CH); k.grid(ins, true, false, [], PackedFloat32Array(), false)
	k.paint("4a3c33", 0.4, 0.8, ST)
	for j in 14: var a := TAU * j / 14.0; var y := 7.5 + 4.6 * absf(sin(a * 1.5 + 0.7)); rod(k, Vector3(cos(a) * 3.3, y - 0.4, sin(a) * 3.3), Vector3(cos(a) * 3.3 + R.randf_range(-0.6, 0.6), y + R.randf_range(0.7, 2.0), sin(a) * 3.3 + R.randf_range(-0.6, 0.6)), 0.05, 4)
	k.pop()
	# the cab where it came down, on its side
	k.at(Vector3(9.5, 2.4, -9.0), Vector3(0.5, 0.7, 1.35)); k.paint("c6c3b9", 0.0, 0.9, CH); prism(k, 8, [[4.3, -2.0], [4.35, -1.1]], PI / 8, true)
	var a2 := ngon(8, 4.36, -1.1, PI / 8); var b2 := ngon(8, 5.1, 2.1, PI / 8); k.paint("57534c", 0.2, 0.9, CH)
	for i in 8:
		if i != 3: rod(k, a2[i], b2[i], 0.12, 4)
	prism(k, 8, [[5.0, 2.1], [6.0, 2.3], [6.0, 2.9], [5.3, 3.3]], PI / 8); k.pop()
	heap(k, Vector3(5.5, 0, -6.0), 9.0, 7.0, 3.0, R, 26); heap(k, Vector3(-5, 0, 2.0), 7.0, 5.0, 2.4, R, 14)

# ---------------- hangars ----------------
const HANGAR := Vector3(52.0, 15.5, 44.0)
static func _vault(x: float, w := 26.0, eave := 8.6, top := 15.0) -> float: return eave + (top - eave) * sqrt(maxf(0.0, 1.0 - pow(absf(x) / w, 2.2)))
static func hangar(k: ArtKit, tint := Color("93a3ab"), open := 0.4) -> void:
	var z0 := -22.0; var z1 := 22.0; var prof: Array[Vector2] = []
	for i in 21: var x := -26.0 + 2.6 * i; prof.push_back(Vector2(x, _vault(x)))
	k.paint(tint.darkened(0.12), 0.15, 0.62, CR); var rows: Array = []
	for z: float in [z0 - 0.8, -11.0, 0.0, 11.0, z1 + 0.8]:
		var r := PackedVector3Array()
		for q in prof: r.push_back(Vector3(q.x * 1.015, q.y + 0.12, z))
		rows.push_back(r)
	k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3.UP)
	for s: float in [-1.0, 1.0]:
		k.paint(tint, 0.1, 0.68, CR); k.quad(Vector3(s * 26, 0, z0), Vector3(s * 26, 0, z1), Vector3(s * 26, 8.8, z1), Vector3(s * 26, 8.8, z0), Vector3(s, 0, 0))
		k.paint("b8bab4", 0.0, 0.8, PN, 2.0); k.slab(minf(s * 26.12, s * 25.9), 5.2, z0 + 2, maxf(s * 26.12, s * 25.9), 6.7, z1 - 2, true)
		for z in 5: k.paint("6f7d84", 0.4, 0.6, ST); k.slab(minf(s * 26.0, s * 26.5), 0, z0 + 1 + z * 10.4, maxf(s * 26.0, s * 26.5), 8.8, z0 + 1.45 + z * 10.4)
	# its back and front walls: filled up to the vault; before, a doorway 40 m wide with its leaves on rails
	for z: float in [z0, z1]:
		var o := PackedVector2Array(); var door := 20.0 if z == z0 else 0.0; var dh := 10.6
		if door > 0.0: o.append_array([Vector2(-26, 0), Vector2(-door, 0), Vector2(-door, dh), Vector2(door, dh), Vector2(door, 0), Vector2(26, 0)])
		else: o.append_array([Vector2(-26, 0), Vector2(26, 0)])
		for i in 21: o.push_back(prof[20 - i])
		k.paint(tint.lightened(0.08), 0.1, 0.68, CR); k.at(Vector3(0, 0, z)); k.extrude(o, 0.3, 0.0, 1); k.pop()
	var sl := 40.0 / 8.0; var leaf := 0
	for i in 8:
		var x := -20.0 + sl * (i + 0.5); var q := x if absf(x) > 20.0 * open else signf(x) * (20.0 - sl * 0.5 - 0.25 * (i % 4))
		k.paint(tint.darkened(0.25) if leaf % 2 == 0 else tint.darkened(0.18), 0.2, 0.6, CR); k.slab(q - sl / 2 + 0.05, 0.1, z0 - 0.75 - 0.2 * (i % 2), q + sl / 2 - 0.05, 10.5, z0 - 0.62 - 0.2 * (i % 2), true); leaf += 1
	k.paint("22262a", 0.0, 0.95, P); k.slab(-25.5, 0.02, z0 + 0.4, 25.5, 0.06, z1 - 0.4); k.quad(Vector3(-25.6, 0, 6), Vector3(25.6, 0, 6), Vector3(25.6, 13.0, 6), Vector3(-25.6, 13.0, 6), Vector3(0, 0, -1))
	k.paint("d8d6cd", 0.0, 0.8, P)
	for x: float in [-23.6, 23.6]: k.slab(x - 1.3, 5.6, z0 - 0.28, x + 1.3, 8.2, z0 - 0.16, true)
	for i in 4: k.paint("7d8a90", 0.4, 0.6, ST); k.at(Vector3(0, 15.0, -16.5 + i * 11.0)); k.cyl(0.75, 0.75, 0.9, 10); k.at(Vector3(0, 0.95, 0)); k.cyl(1.05, 0.2, 0.45, 10); k.pop(); k.pop()
static func hangar_ruin(k: ArtKit, R: RandomNumberGenerator) -> void:
	var tint := Color("7b8388")
	# its ribs, some of them down; sheets hanging from them
	for i in 9:
		var z := -21.0 + i * 5.25; var down := R.randf(); var kk := 1.0 if down < 0.45 else R.randf_range(0.35, 0.85); var lean := R.randf_range(-0.05, 0.05) + (0.0 if kk == 1.0 else R.randf_range(-0.25, 0.25)); var a := PackedVector3Array(); var cut := 21 if down < 0.6 else R.randi_range(8, 15)
		for j in cut:
			var x := -26.0 + 2.6 * j; var y := _vault(x); var sag := (1.0 - kk) * smoothstep(0.0, 1.0, 1.0 - absf(x) / 26.0); a.push_back(Vector3(x, y * (1.0 - sag * 0.8), z + lean * y))
		k.paint("4b4540", 0.4, 0.85, CH); k.tube(a, 0.22, 5, true)
		for s: float in [-1.0, 1.0]: rod(k, Vector3(s * 26, 0, z), Vector3(s * 26, 8.6 * (1.0 if kk == 1.0 else R.randf_range(0.6, 1.0)), z + lean * 8.0), 0.2, 5)
	for i in 34:
		var x := R.randf_range(-25, 23); var z := R.randf_range(-21, 17); var y := _vault(x) + 0.1; k.paint(tint.darkened(R.randf_range(0.1, 0.6)), 0.15, 0.85, CH if R.randf() < 0.7 else CR); var sag := R.randf_range(-1.6, 0.0)
		k.sheet([PackedVector3Array([Vector3(x, y, z), Vector3(x + 2.6, _vault(x + 2.6) + 0.1, z)]), PackedVector3Array([Vector3(x, y + sag * 0.4, z + 2.4), Vector3(x + 2.6, _vault(x + 2.6) + sag * 0.7, z + 2.4)]), PackedVector3Array([Vector3(x + 0.2, y + sag, z + R.randf_range(3.8, 5.2)), Vector3(x + 2.4, _vault(x + 2.4) + sag * R.randf_range(0.6, 1.8), z + R.randf_range(3.8, 5.2))])], Vector3.UP)
	k.paint(tint, 0.1, 0.8, CH); torn(k, -26, -19.5, -22, 3.0, 9.5, 0.3, R); torn(k, 19.5, 26, -22, 3.0, 9.0, 0.3, R); torn(k, -26, 26, 22, 1.5, 8.0, 0.3, R, 1.8)
	for s: float in [-1.0, 1.0]: k.at(Vector3(s * 26, 0, 0), Vector3(0, PI / 2, 0)); torn(k, -22, 22, 0, 1.0, 7.4, 0.25, R, 1.8); k.pop()
	k.at(Vector3(-13.0, 4.6, -25.5), Vector3(-1.1, 0.3, 0.1)); k.paint(tint.darkened(0.4), 0.2, 0.8, CR); k.slab(-2.4, -5, -0.08, 2.4, 5, 0.08, true); k.pop()
	heap(k, Vector3(-9, 0, 2), 13.0, 12.0, 2.6, R, 30, Color("5d5a55")); heap(k, Vector3(13, 0, -6), 10.0, 9.0, 2.0, R, 22, Color("5d5a55")); heap(k, Vector3(6, 0, 12), 12.0, 8.0, 3.0, R, 20, Color("5d5a55"))

# ---------------- the shelter for one jet ----------------
static func _arch(s: float, w := 9.6, h := 8.2) -> Vector2: var a := PI * s; return Vector2(-cos(a) * w, pow(sin(a), 0.82) * h)
static func shelter(k: ArtKit) -> void:
	var z0 := -15.0; var z1 := 16.0; var rows: Array = []; var ins: Array = []
	for z: float in [z0 + 3.0, -6.0, 0.0, 8.0, z1]:
		var r := PackedVector3Array(); var q := PackedVector3Array(); var sw := 1.0 + 0.12 * smoothstep(z0, 4.0, z)
		for i in 17: var p := _arch(i / 16.0, 11.6 * sw, 9.5); r.push_back(Vector3(p.x, p.y, z)); var p2 := _arch(i / 16.0); q.push_back(Vector3(p2.x, p2.y, z))
		rows.push_back(r); ins.push_back(q)
	k.paint("6f7a4a", 0.0, 0.95, TF); k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3.UP); k.paint("4a4a46", 0.0, 0.92, C); k.grid(ins, false, true, [], PackedFloat32Array(), false, Vector3.DOWN)
	# the portal: a thick arch of concrete with a lip, its two steel leaves rolled part open
	k.paint("a3a096", 0.0, 0.9, C)
	for f: Array in [[z0, 11.0, 9.1, 9.6, 8.2, 3.2], [z0 - 0.5, 10.4, 8.8, 9.6, 8.2, 0.6]]:
		var o := PackedVector2Array(); for i in 17: o.push_back(_arch(1.0 - i / 16.0, f[1], f[2]))
		for i in 17: o.push_back(_arch(i / 16.0, f[3], f[4]))
		k.at(Vector3(0, 0, f[0] + f[5] / 2)); k.extrude(o, f[5], 0.0, 1); k.pop()
	var back := PackedVector2Array(); for i in 17: back.push_back(_arch(1.0 - i / 16.0, 12.6, 9.4))
	k.at(Vector3(0, 0, z1)); k.extrude(back, 0.8, 0.0, 1); k.pop(); k.paint("5c6350", 0.3, 0.6, ST)
	for s: float in [-1.0, 1.0]:
		k.slab(minf(s * 5.4, s * 14.2), 0.1, z0 - 1.35, maxf(s * 5.4, s * 14.2), 7.6, z0 - 0.95, true)
		k.paint("4e5545", 0.3, 0.6, ST)
		for x in 5: k.slab(s * (5.9 + x * 1.95) - 0.1, 0.1, z0 - 1.5, s * (5.9 + x * 1.95) + 0.1, 7.6, z0 - 1.35, true)
		k.paint("5c6350", 0.3, 0.6, ST)
	k.paint("8d8b82", 0.0, 0.9, C); k.slab(-15, 0, z0 - 1.7, 15, 0.14, z0 - 0.6); k.paint("c9a227", 0.0, 0.7, P); k.slab(-5.2, 0.14, z0 - 1.7, 5.2, 0.17, z0 - 1.4)
	k.paint("1a1c1d", 0.0, 0.95, P); k.quad(Vector3(-9.4, 0, 9), Vector3(9.4, 0, 9), Vector3(9.4, 8.2, 9), Vector3(-9.4, 8.2, 9), Vector3(0, 0, -1))
static func shelter_ruin(k: ArtKit, R: RandomNumberGenerator) -> void:
	var z0 := -15.0; var rows: Array = []
	k.paint("5c5d48", 0.0, 0.95, CH)
	for z: float in [4.0, 9.0, 16.0]:
		var r := PackedVector3Array(); var sw := 1.1
		for i in 17: var p := _arch(i / 16.0, 11.6 * sw, 9.5); r.push_back(Vector3(p.x, p.y * (0.78 if z == 4.0 and i > 5 and i < 12 else 1.0), z + (R.randf_range(-1.5, 1.5) if z == 4.0 else 0.0)))
		rows.push_back(r)
	k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3.UP); k.paint("2b2926", 0.0, 0.95, CH); k.grid(rows.map(func(r: PackedVector3Array) -> PackedVector3Array:
		var q := PackedVector3Array(); for p in r: q.push_back(Vector3(p.x * 0.86, p.y * 0.88, p.z))
		return q), false, true, [], PackedFloat32Array(), false, Vector3.DOWN)
	k.paint("8f8c83", 0.0, 0.92, CH)
	for f: Array in [[0.0, 0.36], [0.70, 1.0]]:      # what stands of the portal
		var o := PackedVector2Array(); for i in 9: o.push_back(_arch(1.0 - lerpf(f[0], f[1], i / 8.0), 11.0, 9.1))
		for i in 9: o.push_back(_arch(1.0 - lerpf(f[1], f[0], i / 8.0), 9.4, 8.0))
		k.at(Vector3(0, 0, z0 + 1.6)); k.extrude(o, 3.0, 0.0, 1); k.pop()
	for i in 9: k.paint(Color("8f8c83").darkened(R.randf_range(0, 0.4)), 0.0, 0.92, CH); k.at(Vector3(R.randf_range(-8, 8), R.randf_range(0.6, 2.6), R.randf_range(-12, 3)), Vector3(R.randf_range(-0.8, 0.8), R.randf() * TAU, R.randf_range(-0.8, 0.8))); k.slab(-2.4, -0.4, -1.8, 2.4, 0.4, 1.8, true); k.pop()
	k.paint("4e5545", 0.3, 0.8, CH); k.at(Vector3(-7.5, 1.6, z0 - 4.5), Vector3(-1.25, 0.3, 0.1)); k.slab(-4.2, -3.7, -0.2, 4.2, 3.7, 0.2, true); k.pop(); k.slab(5.4, 0.1, z0 - 1.35, 11.5, 6.6, z0 - 0.95, true)
	heap(k, Vector3(1, 0, -5), 10.0, 9.0, 2.8, R, 26); heap(k, Vector3(-9, 0, -12), 5.0, 5.0, 1.8, R, 10)

# ---------------- the radar in its dome ----------------
static func _ico(sub: int) -> Array:      # a ball of triangles: [corners on the unit ball, faces]
	var t := (1.0 + sqrt(5.0)) / 2.0; var v: Array[Vector3] = []; for q: Array in [[-1, t, 0], [1, t, 0], [-1, -t, 0], [1, -t, 0], [0, -1, t], [0, 1, t], [0, -1, -t], [0, 1, -t], [t, 0, -1], [t, 0, 1], [-t, 0, -1], [-t, 0, 1]]: v.push_back(Vector3(q[0], q[1], q[2]).normalized())
	var f: Array = [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	for s in sub:
		var g: Array = []; var mid := {}
		var m := func(a: int, b: int) -> int:
			var key := mini(a, b) * 100000 + maxi(a, b)
			if not mid.has(key): mid[key] = v.size(); v.push_back(((v[a] + v[b]) / 2.0).normalized())
			return mid[key]
		for q: Array in f:
			var a: int = m.call(q[0], q[1]); var b: int = m.call(q[1], q[2]); var c: int = m.call(q[2], q[0]); g.append_array([[q[0], a, c], [q[1], b, a], [q[2], c, b], [a, b, c]])
		f = g
	return [v, f]
static func radar(k: ArtKit) -> void:
	k.paint("c2c0b6", 0.0, 0.86, PN, 2.6); k.slab(-6.5, 0, -6.5, 6.5, 9.2, 6.5); k.paint("a9a79d", 0.0, 0.9, C); k.slab(-7.4, 9.2, -7.4, 7.4, 9.9, 7.4, true); k.slab(-6.8, 0, -6.8, 6.8, 0.8, 6.8); for y: float in [3.0, 6.1]: k.slab(-6.62, y, -6.62, 6.62, y + 0.3, 6.62, true)
	rail(k, PackedVector3Array([Vector3(-7.2, 9.9, -7.2), Vector3(-2.4, 9.9, -7.2), Vector3(2.4, 9.9, -7.2), Vector3(7.2, 9.9, -7.2), Vector3(7.2, 9.9, -2.4), Vector3(7.2, 9.9, 2.4), Vector3(7.2, 9.9, 7.2), Vector3(2.4, 9.9, 7.2), Vector3(-2.4, 9.9, 7.2), Vector3(-7.2, 9.9, 7.2), Vector3(-7.2, 9.9, 2.4), Vector3(-7.2, 9.9, -2.4)]))
	k.paint("8d8f8c", 0.3, 0.6, ST); k.at(Vector3(0, 9.9, 0)); k.cyl(4.6, 4.6, 1.2, 20); k.pop()
	var ic := _ico(2); var c := Vector3(0, 15.6, 0); var R := RandomNumberGenerator.new(); R.seed = 4
	for f: Array in ic[1]:
		var a: Vector3 = ic[0][f[0]]; var b: Vector3 = ic[0][f[1]]; var d: Vector3 = ic[0][f[2]]; var n := (a + b + d).normalized()
		if n.y < -0.82: continue
		var g := R.randf_range(0.80, 0.90); k.paint(Color(g, g, g * 0.975), 0.0, 0.55, P); var p := (a + b + d) / 3.0
		var q: Array = [a, b, d].map(func(x: Vector3) -> Vector3: return c + (p + (x - p) * 0.965) * 6.3)
		var i0 := k._v(q[0], n); var i1 := k._v(q[1], n); var i2 := k._v(q[2], n); k._tri(i0, i1, i2)
	k.paint("8f918c", 0.2, 0.7, P); k.ball(c, Vector3.ONE * 6.2, 22, 16)
static func radar_ruin(k: ArtKit, R: RandomNumberGenerator) -> void:
	k.paint("9b988e", 0.0, 0.9, CH); shell(k, 13, 13, 4.5, 9.6, 0.4, R); k.slab(-6.3, 5.6, -6.3, 6.3, 6.0, 6.3, true); var ic := _ico(2); var c := Vector3(1.6, 11.2, -1.0)
	for f: Array in ic[1]:
		var a: Vector3 = ic[0][f[0]]; var b: Vector3 = ic[0][f[1]]; var d: Vector3 = ic[0][f[2]]; var n := (a + b + d).normalized(); var h := n.y + 0.35 * sin(atan2(n.x, n.z) * 3.0) + R.randf_range(-0.15, 0.15)
		if n.y < -0.8 or h > 0.10: continue
		k.paint(Color(0.55, 0.54, 0.51).darkened(R.randf_range(0, 0.6)), 0.0, 0.8, CH); var i0 := k._v(c + a * 6.3, n); var i1 := k._v(c + b * 6.3, n); var i2 := k._v(c + d * 6.3, n); k._tri(i0, i1, i2); i0 = k._v(c + a * 6.22, -n); i1 = k._v(c + b * 6.22, -n); i2 = k._v(c + d * 6.22, -n); k._tri(i0, i1, i2)
	k.paint("4a423b", 0.4, 0.85, CH); k.at(Vector3(0.6, 6.0, -0.4), Vector3(0.2, 0.4, 0.35)); rod(k, Vector3.ZERO, Vector3(0, 5.0, 0), 0.4, 8); k.at(Vector3(0, 5.2, 0), Vector3(0.9, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.2, 0), Vector2(2.0, 0.5), Vector2(3.2, 1.5)]), 16); k.pop(); k.pop()
	heap(k, Vector3(5.5, 0, -7.0), 7.0, 5.0, 2.4, R, 20); heap(k, Vector3(-6, 0, 5), 5.0, 4.0, 1.8, R, 10)

# ---------------- the fuel ----------------
const TANKS := [Vector3(-11, 0, 0), Vector3(8, 0, -8), Vector3(8, 0, 11)]
static func fuel(k: ArtKit) -> void:
	k.paint("a19e94", 0.0, 0.9, C); for s: float in [-1.0, 1.0]: k.slab(-22, 0, s * 21 - 0.2, 20, 1.25, s * 21 + 0.2); k.slab(minf(s * 21, s * 21 + 0.4) - 1.0, 0, -21, maxf(s * 21, s * 21 + 0.4) - 1.0, 1.25, 21)
	for c: Vector3 in TANKS:
		k.at(c); k.paint("d9d8d1", 0.1, 0.55, ST); k.lathe(PackedVector2Array([Vector2(7.2, 0), Vector2(7.2, 3.2), Vector2(7.2, 6.4), Vector2(7.2, 9.4)]), 40); k.lathe(PackedVector2Array([Vector2(7.3, 9.4), Vector2(7.3, 9.6), Vector2(4.0, 10.5), Vector2(0.01, 10.9)]), 40)
		k.paint("2c4f86", 0.1, 0.55, P); k.lathe(PackedVector2Array([Vector2(7.23, 7.4), Vector2(7.23, 8.2)]), 40)
		k.paint("8b8d88", 0.5, 0.5, ST)
		for i in 26: var a := 0.4 + i * 0.075; var y := 0.35 + i * 0.36; k.at(Vector3(cos(a) * 7.65, y, sin(a) * 7.65), Vector3(0, -a, 0)); k.slab(-0.42, -0.03, -0.32, 0.42, 0.03, 0.32, true); k.pop(); rod(k, Vector3(cos(a) * 8.05, y, sin(a) * 8.05), Vector3(cos(a) * 8.05, y + 1.0, sin(a) * 8.05), 0.025, 4)
		rail(k, ngon(24, 7.1, 9.5)); k.pop()
	k.paint("b9b7ae", 0.4, 0.45, ST)
	for y: float in [0.6, 1.1]: k.tube(PackedVector3Array([Vector3(-11, y, -8), Vector3(-11, y, -14.5), Vector3(-2, y, -16.5), Vector3(8, y, -16.5)]), 0.18, 8)
	k.paint("bfbdb3", 0.0, 0.86, PN, 2.2); k.slab(-19, 0, -30, -11, 3.6, -25); k.paint("4f6f8e", 0.1, 0.6, CR); k.slab(-19.4, 3.6, -30.4, -10.6, 3.9, -24.6, true)
	k.paint("b8452f", 0.1, 0.5, P); k.slab(-4, 0.2, -27, -3, 1.6, -26.3, true); k.slab(-2, 0.2, -27, -1, 1.6, -26.3, true)
static func fuel_ruin(k: ArtKit, R: RandomNumberGenerator) -> void:
	k.paint("7d7a72", 0.0, 0.92, CH); torn(k, -22, 20, -21, 0.4, 1.25, 0.4, R, 2.0); torn(k, -22, 20, 21, 0.6, 1.25, 0.4, R, 2.0)
	for c: Vector3 in TANKS:
		k.at(c); var n := 40; var rings: Array = []; var ph := R.randf() * TAU
		for i in 6:
			var ring := PackedVector3Array(); var t := i / 5.0
			for j in n:
				var a := TAU * j / n; var cr := pow(0.5 + 0.5 * cos(a - ph), 3.0); var top := 9.0 * (1.0 - 0.62 * cr) - 1.1 * absf(sin(a * 4.0 + ph)); var rr := 7.2 - (1.7 * cr + 0.5 * sin(a * 6.0 + t * 3.0)) * t * t * 1.5
				ring.push_back(Vector3(cos(a) * rr, top * t, sin(a) * rr))
			rings.push_back(ring)
		k.paint("6d655c", 0.3, 0.85, CH); k.grid(rings, true, true); var ins: Array = []
		for r: PackedVector3Array in rings:
			var q := PackedVector3Array(); for p in r: q.push_back(Vector3(p.x * 0.985, p.y, p.z * 0.985))
			q.reverse(); ins.push_back(q)
		k.paint("231f1c", 0.2, 0.95, CH); k.grid(ins, true, true, ins.map(func(r: PackedVector3Array) -> PackedVector3Array:
			var q := PackedVector3Array(); for p in r: q.push_back(Vector3(-p.x, 0, -p.z).normalized())
			return q)); k.paint("0f0d0c", 0.0, 0.95, CH); k.at(Vector3(0, 0.6, 0)); k.cap(ngon(24, 7.0, 0.0), Vector3(0, -3, 0)); k.pop(); k.pop()
	heap(k, Vector3(-15, 0, -27), 6, 4, 1.8, R, 14)

# ---------------- offices, barracks, the store of ammunition ----------------
static func office(k: ArtKit) -> void:
	k.paint("c8c4b6", 0.0, 0.86, PN, 2.8); k.slab(-22, 0, -6.5, 22, 11.2, 6.5); k.paint("b0ada1", 0.0, 0.88, C); k.slab(-22.4, 11.2, -6.9, 22.4, 12.1, 6.9, true); k.slab(-22.2, 0, -6.7, 22.2, 0.8, 6.7); for y: float in [3.5, 7.2]: k.slab(-22.15, y, -6.65, 22.15, y + 0.45, 6.65, true)
	k.paint("8a6a4c", 0.0, 0.8, P); k.slab(-3.6, 0, -7.0, 3.6, 11.2, -6.4, true); k.paint("22282c", 0.1, 0.1, GL); k.slab(-2.6, 0.2, -7.15, 2.6, 3.0, -7.0, true); for y: float in [4.4, 8.0]: k.slab(-2.8, y, -7.15, 2.8, y + 2.0, -7.0, true)
	k.paint("b0ada1", 0.0, 0.88, C); k.slab(-4.6, 3.2, -11.0, 4.6, 3.6, -6.4, true); for x: float in [-4.0, 4.0]: k.slab(x - 0.25, 0, -10.6, x + 0.25, 3.2, -10.1)
	k.paint("9aa0a2", 0.4, 0.6, ST); for x: float in [-15.0, -8.0, 9.0, 16.0]: k.slab(x - 1.1, 12.1, -1.2, x + 1.1, 13.5, 1.4)
	rod(k, Vector3(19, 12.1, 0), Vector3(19, 22, 0), 0.09); for i in 4: rod(k, Vector3(19, 14.5 + i * 2.0, 0), Vector3(20.6 - i * 0.2, 14.5 + i * 2.0, 0), 0.03, 4)
	k.paint("d8d8d4", 0.6, 0.35, ST); for x: float in [-3.0, 0.0, 3.0]: rod(k, Vector3(x, 0, -17), Vector3(x, 12.5 if x == 0.0 else 11.2, -17), 0.07, 6); k.paint("a9a69c", 0.0, 0.9, C); k.slab(-4.4, 0, -18, 4.4, 0.45, -16)
static func office_ruin(k: ArtKit, R: RandomNumberGenerator) -> void:
	k.paint("a39f93", 0.0, 0.9, CH); k.at(Vector3(-11, 0, 0)); shell(k, 22, 13, 6.0, 11.4, 0.4, R, 1.6); k.pop(); k.at(Vector3(11, 0, 0)); shell(k, 22, 13, 1.2, 6.0, 0.4, R, 1.4); k.pop()
	for y: float in [3.6, 7.3]: k.at(Vector3(-13, y, 0), Vector3(0, 0, R.randf_range(-0.05, 0.02))); k.slab(-8.6, -0.2, -6.3, 7.0, 0.2, 6.3, true); k.pop()
	k.at(Vector3(4, 2.4, 1), Vector3(0.06, 0.1, -0.42)); k.slab(-7, -0.2, -6, 7, 0.2, 6, true); k.pop(); heap(k, Vector3(10, 0, 0), 12, 8, 3.4, R, 34); heap(k, Vector3(2, 0, -9), 9, 5, 1.8, R, 18)
static func barrack(k: ArtKit, roof: Color, w := 34.0) -> void:
	k.paint("c4bfae", 0.0, 0.86, PN, 3.0); k.slab(-w / 2, 0, -5, w / 2, 6.8, 5); k.paint("a7a498", 0.0, 0.9, C); k.slab(-w / 2 - 0.1, 0, -5.1, w / 2 + 0.1, 0.8, 5.1); k.slab(-w / 2 - 0.1, 3.3, -5.1, w / 2 + 0.1, 3.7, 5.1, true); k.paint(roof, 0.1, 0.62, CR); var e := w / 2 + 0.7; var r := w / 2 - 4.5
	k.quad(Vector3(-e, 6.7, -5.8), Vector3(e, 6.7, -5.8), Vector3(r, 9.6, 0), Vector3(-r, 9.6, 0), Vector3(0, 0.9, -0.45)); k.quad(Vector3(-e, 6.7, 5.8), Vector3(e, 6.7, 5.8), Vector3(r, 9.6, 0), Vector3(-r, 9.6, 0), Vector3(0, 0.9, 0.45))
	for s: float in [-1.0, 1.0]: k.quad(Vector3(s * e, 6.7, -5.8), Vector3(s * e, 6.7, 5.8), Vector3(s * r, 9.6, 0), Vector3(s * r, 9.6, 0), Vector3(s * 0.55, 0.8, 0))
	k.quad(Vector3(-e, 6.7, -5.8), Vector3(e, 6.7, -5.8), Vector3(e, 6.7, 5.8), Vector3(-e, 6.7, 5.8), Vector3.DOWN)
static func store(k: ArtKit) -> void:
	for x: float in [-13.0, 13.0]:
		k.at(Vector3(x, 0, 0)); var rows: Array = []
		for z: float in [-8.0, -2.0, 6.0, 13.0]:
			var r := PackedVector3Array(); var kk := 1.0 - 0.55 * smoothstep(6.0, 13.0, z); for i in 13: var a := PI * i / 12.0; r.push_back(Vector3(-cos(a) * 11.0, pow(sin(a), 0.9) * 6.4 * kk - 0.05, z))
			rows.push_back(r)
		k.paint("6d7a48", 0.0, 0.95, TF); k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3.UP)
		var o := PackedVector2Array([Vector2(-11.6, 0), Vector2(11.6, 0), Vector2(8.6, 4.4), Vector2(5.0, 6.9), Vector2(-5.0, 6.9), Vector2(-8.6, 4.4)]); k.paint("a3a096", 0.0, 0.9, C); k.at(Vector3(0, 0, -8.2)); k.extrude(o, 0.7, 0.0, 1); k.pop()
		k.paint("5c6350", 0.3, 0.6, ST); k.slab(-2.4, 0.1, -8.75, -0.05, 4.0, -8.5, true); k.slab(0.05, 0.1, -8.75, 2.4, 4.0, -8.5, true); k.paint("c9a227", 0.0, 0.7, P); k.slab(-0.6, 4.6, -8.7, 0.6, 5.6, -8.5, true); k.paint("7b8186", 0.4, 0.6, ST); rod(k, Vector3(0, 5.5, 3), Vector3(0, 7.4, 3), 0.25, 8); k.pop()
static func store_ruin(k: ArtKit, R: RandomNumberGenerator) -> void:
	for x: float in [-13.0, 13.0]:
		var n := 26; var rings: Array = []; var ph := R.randf() * 9.0
		for i in 6:      # what the store's going up leaves: a hole with a rim thrown up round it
			var ring := PackedVector3Array(); var t: float = [1.0, 0.82, 0.62, 0.45, 0.25, 0.04][i]; var hh: float = [-0.05, 1.7, 3.0, 1.8, 0.5, 0.2][i]
			for j in n: var a := TAU * j / n; var w := 1.0 + 0.10 * sin(a * 4.0 + ph) + 0.07 * sin(a * 9.0 + ph); ring.push_back(Vector3(x + cos(a) * 13.0 * t * w, hh * (0.8 + 0.3 * sin(a * 3.0 + ph * 1.7)), 1.0 + sin(a) * 12.0 * t * w))
			rings.push_back(ring)
		k.paint("5a5040", 0.0, 0.96, CH); k.grid(rings, true, true); k.paint("8f8c83", 0.0, 0.92, CH); k.at(Vector3(x, 0, 0)); torn(k, -11, -4, -8.2, 1.0, 4.4, 0.7, R); torn(k, 5, 11, -8.2, 0.8, 4.0, 0.7, R); k.pop()
	heap(k, Vector3(0, 0, -6), 7, 5, 1.8, R, 22); heap(k, Vector3(17, 0, -13), 5, 4, 1.4, R, 12)

# ---------------- masts, a water tower, houses far off ----------------
static func mast(k: ArtKit, h := 22.0) -> void:
	k.paint("9da2a3", 0.5, 0.5, ST); var c: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]; var w := func(y: float) -> float: return lerpf(0.9, 0.35, y / h)
	for q in c: rod(k, Vector3(q.x * 0.9, 0, q.y * 0.9), Vector3(q.x * 0.35, h, q.y * 0.35), 0.06, 4)
	for i in 9:
		var y0 := h * i / 9.0; var y1 := h * (i + 1) / 9.0
		for j in 4: var a := c[j]; var b := c[(j + 1) % 4]; if (i + j) % 2 == 0: rod(k, Vector3(a.x * w.call(y0), y0, a.y * w.call(y0)), Vector3(b.x * w.call(y1), y1, b.y * w.call(y1)), 0.035, 3)
	k.paint("5d666b", 0.4, 0.5, ST); k.slab(-2.4, h, -0.6, 2.4, h + 0.15, 0.6, true); k.paint("dfe3e3", 0.2, 0.25, P); for x in 4: k.at(Vector3(-1.8 + x * 1.2, h + 0.55, -0.4), Vector3(-0.35, 0, 0)); k.slab(-0.45, -0.32, -0.16, 0.45, 0.32, 0.12, true); k.pop()
	k.paint("c03a2c", 0.0, 0.5, P); k.ball(Vector3(0, h + 1.15, 0), Vector3.ONE * 0.14, 6, 4)
static func water(k: ArtKit) -> void:
	k.paint("8d9396", 0.4, 0.55, ST); for i in 6: var a := TAU * i / 6.0; rod(k, Vector3(cos(a) * 4.0, 0, sin(a) * 4.0), Vector3(cos(a) * 2.9, 18, sin(a) * 2.9), 0.16, 6)
	rod(k, Vector3.ZERO, Vector3(0, 18, 0), 0.5, 10); k.at(Vector3(0, 18, 0)); k.paint("d2d1ca", 0.1, 0.55, ST); k.lathe(PackedVector2Array([Vector2(0.6, -0.6), Vector2(3.6, 0.2), Vector2(4.6, 1.6), Vector2(4.6, 5.0), Vector2(3.4, 6.3), Vector2(0.01, 7.0)]), 24); k.paint("b23b2b", 0.1, 0.55, P); k.lathe(PackedVector2Array([Vector2(4.63, 2.6), Vector2(4.63, 4.0)]), 24); k.pop()
static func house(k: ArtKit, R: RandomNumberGenerator) -> void:
	var w := R.randf_range(8, 13); var d := R.randf_range(7, 9); var h := R.randf_range(3.0, 6.4); k.paint(Color(["cbc6b8", "c9b79c", "d5d3cb", "b9b3a5"][R.randi() % 4]), 0.0, 0.88, PN, 3.2); k.slab(-w / 2, 0, -d / 2, w / 2, h, d / 2); k.paint(Color(["3f6187", "7c4a38", "4a5a52", "8a5a3c", "3a4a63"][R.randi() % 5]), 0.1, 0.65, CR); var e := w / 2 + 0.5; var r := R.randf_range(1.4, 2.4)
	k.quad(Vector3(-e, h, -d / 2 - 0.5), Vector3(e, h, -d / 2 - 0.5), Vector3(e, h + r, 0), Vector3(-e, h + r, 0), Vector3(0, 0.9, -0.5)); k.quad(Vector3(-e, h, d / 2 + 0.5), Vector3(e, h, d / 2 + 0.5), Vector3(e, h + r, 0), Vector3(-e, h + r, 0), Vector3(0, 0.9, 0.5)); k.paint("cbc6b8", 0.0, 0.88, C)
	for s: float in [-1.0, 1.0]: k.quad(Vector3(s * w / 2, h, -d / 2), Vector3(s * w / 2, h, d / 2), Vector3(s * w / 2, h + r * 0.94, 0), Vector3(s * w / 2, h + r * 0.94, 0), Vector3(s, 0, 0))
