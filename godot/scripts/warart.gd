class_name WarArt
## The models of stage 8's war (1.117.0, the owner's: "작은 비행기 모형 만들고"): what stands on the map of Korea, at a toy's size. The two
## armies' soldiers, tanks, guns, rocket launchers, anti-aircraft missiles and missile carriers (each in two parts where a part of it turns:
## the hull and what is aimed), the aeroplanes, and what is fired. Every one looks to -z and stands on y 0 (an aeroplane, a
## missile: its middle at the origin). All are ArtKit's, drawn by KoreaArt.mat; mesh(name, side) makes each once and keeps it.
## side: 0 the South's (olive), 1 the North's (brown-green)

const PAINT := [["66703f", "4c5631", "3a4126"], ["7a7350", "5c5a3a", "454229"]]   # a side's body, its darker blots, its cloth
const MARK := ["2f6fe0", "d8322a"]                                           # ...and its colour on the map
const COATS := ["d8574a", "efe6d2", "4d7fc4", "e2b04a", "5f9a6a", "e08aa0", "4a5566", "8a6fb0"]
static var _kept := {}
static func forget() -> void: _kept = {}

static func mesh(name: String, side := 0) -> ArrayMesh:
	var key := "%s%d" % [name, side]
	if not _kept.has(key): var k := ArtKit.new(); _make(k, name, side); _kept[key] = k.mesh()
	return _kept[key]

## a flat shape with thickness, its outline (x, z) at the height y
static func plate(k: ArtKit, pts: Array, y: float, t: float) -> void:
	var a := PackedVector3Array(); var b := PackedVector3Array()
	for p: Vector2 in pts: a.push_back(Vector3(p.x, y - t * 0.5, p.y)); b.push_back(Vector3(p.x, y + t * 0.5, p.y))
	k.grid([a, b], true, false); var m := (a[0] + b[0]) * 0.5; k.cap(a, m + Vector3.UP); k.cap(b, m - Vector3.UP)
## the same on both sides of the middle
static func wings(k: ArtKit, pts: Array, y: float, t: float) -> void:
	plate(k, pts, y, t); plate(k, pts.map(func(p: Vector2) -> Vector2: return Vector2(-p.x, p.y)), y, t)
## a fin standing up: its outline (z, y) at x, leaning out by lean
static func fin(k: ArtKit, pts: Array, x: float, lean: float, t := 0.03) -> void:
	var a := PackedVector3Array(); var b := PackedVector3Array()
	for p: Vector2 in pts: var q := x + (p.y - (pts[0] as Vector2).y) * lean; a.push_back(Vector3(q - t * 0.5, p.y, p.x)); b.push_back(Vector3(q + t * 0.5, p.y, p.x))
	k.grid([a, b], true, false); var m := (a[0] + b[0]) * 0.5; k.cap(a, m + Vector3.RIGHT * 9.0); k.cap(b, m - Vector3.RIGHT * 9.0)
## a body turned about the z axis: [z, radius] from the nose; squash: how high against how wide
static func hull(k: ArtKit, pts: Array, y := 0.0, squash := 1.0, n := 14, x := 0.0) -> void:
	k.at(Vector3(x, y, 0), Vector3(PI * 0.5, 0, 0), Vector3(1, 1, squash)); var o := PackedVector2Array()   # (the lathe's y to z)
	for p: Array in pts: o.push_back(Vector2(maxf(0.002, p[1]), p[0]))
	k.lathe(o, n); k.pop()
static func box(k: ArtKit, x: float, y: float, z: float, w: float, h: float, d: float) -> void: k.slab(x - w * 0.5, y - h * 0.5, z - d * 0.5, x + w * 0.5, y + h * 0.5, z + d * 0.5, true)
static func wheels(k: ArtKit, x: float, zs: Array, r: float, w: float) -> void:
	k.paint("22231f", 0.0, 0.95)
	for z: float in zs:
		for s: float in [-1.0, 1.0]: k.at(Vector3(s * x - w * 0.5, r, z), Vector3(0, 0, -PI * 0.5)); k.cyl(r, r, w, 10); k.pop()
static func tracks(k: ArtKit, x: float, l: float, h: float, w: float) -> void:
	for s: float in [-1.0, 1.0]:
		k.paint("26261f", 0.1, 0.9); var ring := []
		for q: Array in [[-0.5, 0.45], [-0.36, 0.0], [0.36, 0.0], [0.5, 0.45], [0.44, 1.0], [-0.44, 1.0]]: ring.push_back(Vector2(float(q[0]) * l, float(q[1]) * h))
		fin(k, ring, s * x, 0.0, w)

## a man of the end's scenes, 0.5 m tall as the war's soldiers are, but whose legs and arms are where he needs them (WarWin): cloth, dark: his
## colours; leg: how far his legs are apart (+: the left ahead); l, r: which way his arms point, each its length; hat: a helmet, or hair
static func man(k: ArtKit, cloth, dark, leg: float, l: Vector3, r: Vector3, hat := true, skirt := false) -> void:
	for s: float in [-1.0, 1.0]:
		k.paint(dark, 0.0, 0.95); k.at(Vector3(s * 0.05, 0.25, 0), Vector3(PI + leg * s, 0, 0)); k.cyl(0.046, 0.034, 0.235, 6); k.paint("201f1c", 0.0, 0.8); k.ball(Vector3(0, 0.232, 0.018), Vector3(0.036, 0.022, 0.056), 7, 5); k.pop()
	k.paint(cloth, 0.0, 0.95); k.ball(Vector3(0, 0.30, 0), Vector3(0.088, 0.12, 0.062), 9, 7)
	if skirt: k.at(Vector3(0, 0.13, 0)); k.cyl(0.115, 0.07, 0.15, 10); k.pop()
	for q: Array in [[-1.0, l], [1.0, r]]:
		var d: Vector3 = q[1]; var n := d.length(); var a := Vector3(float(q[0]) * 0.088, 0.355, 0); k.paint(cloth, 0.0, 0.95); k.toward(a, d); k.slab(-0.021, -0.021, -n, 0.021, 0.021, 0.02, true); k.pop(); k.paint("d2a27f", 0.0, 0.8); k.ball(a + d, Vector3.ONE * 0.025, 6, 4)
	k.paint("d2a27f", 0.0, 0.8); k.ball(Vector3(0, 0.445, 0), Vector3(0.044, 0.052, 0.046), 8, 6)
	if hat: k.paint(dark, 0.0, 0.8); k.ball(Vector3(0, 0.467, 0.004), Vector3(0.06, 0.05, 0.064), 9, 5)
	else: k.paint("1f1a17", 0.0, 0.9); k.ball(Vector3(0, 0.468, 0.012), Vector3(0.049, 0.043, 0.047), 8, 5)
static func rifle(k: ArtKit, at: Vector3, to: Vector3) -> void: k.paint("1d1d1b", 0.4, 0.5); k.toward(at, to, Vector3.BACK if absf(to.normalized().y) > 0.95 else Vector3.UP); k.slab(-0.012, -0.02, -0.17, 0.012, 0.016, 0.15, true); k.pop()

static func _make(k: ArtKit, name: String, side: int) -> void:
	var P: Array = PAINT[side]; var body := Color(P[0]); var dark := Color(P[1]); var W := KoreaArt.PLAIN
	match name:
		"inf":   # a soldier 0.5 m tall, rifle across the chest
			k.paint(P[2], 0.0, 0.95)
			for s: float in [-0.05, 0.05]: k.at(Vector3(s, 0, 0.02 if s > 0.0 else -0.03)); k.cyl(0.034, 0.045, 0.22, 6); k.pop()
			k.paint(body, 0.0, 0.95); k.ball(Vector3(0, 0.29, 0), Vector3(0.088, 0.12, 0.062), 8, 6)
			for s: float in [-1.0, 1.0]: k.toward(Vector3(s * 0.085, 0.33, -0.03), Vector3(-s * 0.35, -0.5, -0.8)); k.slab(-0.022, -0.022, -0.13, 0.022, 0.022, 0.02, true); k.pop()
			k.paint("d2a27f", 0.0, 0.8); k.ball(Vector3(0, 0.44, 0), Vector3(0.044, 0.052, 0.046), 8, 6); k.paint(dark, 0.0, 0.8); k.ball(Vector3(0, 0.462, 0.004), Vector3(0.06, 0.05, 0.064), 9, 5)
			k.paint("1d1d1b", 0.4, 0.5); k.toward(Vector3(0.03, 0.29, -0.12), Vector3(-0.12, 0.05, -1.0)); k.slab(-0.012, -0.02, -0.17, 0.012, 0.016, 0.13, true); k.pop()
			k.paint(MARK[side], 0.0, 0.7); box(k, 0.0, 0.33, 0.075, 0.1, 0.1, 0.05)
		"march0", "march1", "march2", "march3", "march4", "march5", "march6", "march7":   # in step, his rifle on his shoulder; eight of them make the two steps
			var a := sin(TAU * int(name.right(1)) / 8.0) * 0.55; man(k, body, P[2], a, Vector3(-0.02, -0.125, 0.125 * sin(a * 1.5)), Vector3(-0.015, -0.06, -0.10)); rifle(k, Vector3(0.082, 0.42, 0.02), Vector3(0.05, 1.0, 0.35)); k.paint(MARK[side], 0.0, 0.7); box(k, 0.0, 0.33, 0.075, 0.1, 0.1, 0.05)
		"inf_up": man(k, body, P[2], 0.12, Vector3(-0.09, 0.12, -0.03), Vector3(0.05, 0.145, -0.02)); rifle(k, Vector3(0.135, 0.52, -0.02), Vector3(0.25, 1.0, -0.1)); k.paint(MARK[side], 0.0, 0.7); box(k, 0.0, 0.33, 0.075, 0.1, 0.1, 0.05)
		"yield": man(k, body, P[2], 0.1, Vector3(-0.055, 0.145, -0.02), Vector3(0.055, 0.145, -0.02), false)
		"civ0", "civ1", "civ2", "civ3", "civ4", "civ5", "civ6", "civ7":   # who looks on: a coat of each colour, men and women in turn, an arm up
			var q := int(name.right(1)); var up := Vector3(0.07, 0.135, -0.03); var low := Vector3(0.05, -0.12, -0.03); var f := Vector3(-1, 1, 1)
			man(k, COATS[q], "c9a184" if q % 2 else "3c3f47", 0.08, (up if q % 4 < 2 else low) * f, low if q % 4 < 2 else up, false, q % 2 == 1)
		"white":   # a white flag on a stick, held up: its foot in the hand
			k.paint("8a6a45", 0.0, 0.9); k.cyl(0.012, 0.010, 0.62, 6); k.paint("fbfbf7", 0.0, 0.9, W, 0, 0.12); var rows := [PackedVector3Array(), PackedVector3Array()]
			for i in 9: var x := i * 0.055; var z := sin(i * 0.95) * 0.022 * minf(1.0, i * 0.4); for q in 2: var y := 0.61 - q * 0.30 - x * x * 0.25; rows[q].push_back(Vector3(x, y, z))
			k.sheet(rows, Vector3.BACK)
		"tank":
			tracks(k, 0.31, 1.35, 0.22, 0.16); k.paint(body, 0.1, 0.8); fin(k, [Vector2(-0.68, 0.2), Vector2(-0.56, 0.33), Vector2(0.62, 0.36), Vector2(0.66, 0.16), Vector2(-0.52, 0.1)], 0.0, 0.0, 0.6)
			k.paint(dark, 0.1, 0.85); box(k, 0.0, 0.365, 0.42, 0.5, 0.03, 0.36); box(k, 0.33, 0.27, 0.0, 0.07, 0.08, 1.1); box(k, -0.33, 0.27, 0.0, 0.07, 0.08, 1.1)
		"tank_t":
			k.paint(body, 0.1, 0.8)
			if side == 0: plate(k, [Vector2(-0.1, -0.36), Vector2(0.1, -0.36), Vector2(0.27, -0.12), Vector2(0.25, 0.4), Vector2(-0.25, 0.4), Vector2(-0.27, -0.12)], 0.46, 0.18)
			else: k.at(Vector3(0, 0.36, 0)); k.lathe(PackedVector2Array([Vector2(0.3, 0), Vector2(0.27, 0.1), Vector2(0.14, 0.2), Vector2(0.0, 0.21)]), 12); k.pop()
			k.paint(dark, 0.2, 0.7); k.at(Vector3(0, 0.46, -0.3), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.03, 0.026, 0.78, 8); k.pop(); k.at(Vector3(0, 0.46, -0.72), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.042, 0.042, 0.12, 8); k.pop()
			k.paint(MARK[side], 0.0, 0.7); box(k, 0.0, 0.58 if side == 0 else 0.55, 0.12, 0.2, 0.05, 0.2)
		"spg":
			tracks(k, 0.32, 1.45, 0.22, 0.16); k.paint(body, 0.1, 0.8); box(k, 0, 0.28, 0, 0.62, 0.22, 1.36); k.paint(dark, 0.1, 0.8); box(k, 0, 0.4, -0.5, 0.5, 0.03, 0.3)
		"spg_t":
			k.paint(body, 0.1, 0.8); fin(k, [Vector2(-0.3, 0.38), Vector2(-0.2, 0.7), Vector2(0.6, 0.72), Vector2(0.62, 0.38)], 0.0, 0.0, 0.58); k.paint(dark, 0.2, 0.7); k.at(Vector3(0, 0.55, -0.24), Vector3(-PI * 0.5 + 0.0, 0, 0)); k.cyl(0.042, 0.034, 1.15, 8); k.pop(); k.at(Vector3(0, 0.55, -1.3), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.06, 0.06, 0.14, 8); k.pop()
			k.paint(MARK[side], 0.0, 0.7); box(k, 0, 0.735, 0.35, 0.22, 0.04, 0.22)
		"mlrs", "sam", "tel":   # a lorry of eight wheels
			var l := 2.3 if name == "tel" else 1.6; var zs := [-0.36, -0.2, 0.16, 0.34] if l < 2.0 else [-0.42, -0.3, 0.0, 0.14, 0.28, 0.4]; wheels(k, 0.24, zs.map(func(q: float) -> float: return q * l), 0.12, 0.1)
			k.paint(body, 0.1, 0.8); box(k, 0, 0.24, 0, 0.44, 0.1, l); box(k, 0, 0.42, -l * 0.42, 0.46, 0.34, l * 0.16); k.paint("27333b", 0.3, 0.2); box(k, 0, 0.48, -l * 0.42 - l * 0.081, 0.4, 0.13, 0.01); k.paint(MARK[side], 0.0, 0.7); box(k, 0, 0.605, -l * 0.42, 0.2, 0.03, 0.18)
		"mlrs_t":
			k.paint(dark, 0.1, 0.8); box(k, 0, 0.1, -0.1, 0.46, 0.26, 0.86); k.paint("15150f", 0.0, 0.9)
			for a in 4:
				for b in 3: k.at(Vector3(-0.165 + a * 0.11, 0.02 + b * 0.08, -0.535), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.034, 0.034, 0.02, 7); k.pop()
		"sam_t":
			k.paint(dark, 0.1, 0.8); box(k, 0, 0.04, 0.0, 0.42, 0.06, 0.9); k.paint(body, 0.1, 0.7)
			for x: float in [-0.13, 0.13]:
				for y: float in [0.13, 0.31]: k.at(Vector3(x, y, 0.45), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.082, 0.082, 1.0, 10); k.pop()
		"tel_t": hull(k, [[-1.35, 0.0], [-1.1, 0.08], [-0.85, 0.13], [0.75, 0.13], [0.85, 0.1]], 0.16, 1.0, 12); k.paint(dark, 0.2, 0.7); box(k, 0, 0.0, 0.1, 0.16, 0.06, 1.5)
		"shell": k.paint("ffd08a", 0.0, 0.5, W, 0, 1.0); hull(k, [[-0.3, 0.0], [-0.1, 0.05], [0.5, 0.0]], 0.0, 1.0, 6)
		"rocket": k.paint("5b5f50", 0.2, 0.6); hull(k, [[-0.34, 0.0], [-0.22, 0.035], [0.3, 0.035]], 0.0, 1.0, 6); k.paint("ffb050", 0.0, 0.5, W, 0, 1.0); hull(k, [[0.3, 0.045], [0.75, 0.0]], 0.0, 1.0, 6)
		"missile":
			k.paint("e4e6e4", 0.1, 0.5); hull(k, [[-0.5, 0.0], [-0.36, 0.05], [0.4, 0.05]], 0.0, 1.0, 8); k.paint("8b9094", 0.2, 0.5); wings(k, [Vector2(0.04, 0.2), Vector2(0.18, 0.36), Vector2(0.18, 0.42), Vector2(0.04, 0.42)], 0.0, 0.015); fin(k, [Vector2(0.2, 0.04), Vector2(0.36, 0.17), Vector2(0.42, 0.17), Vector2(0.42, 0.04)], 0.0, 0.0, 0.015)
			k.paint("ffd890", 0.0, 0.5, W, 0, 1.0); hull(k, [[0.4, 0.05], [0.95, 0.0]], 0.0, 1.0, 6)
		"bomb": k.paint("4d5a43", 0.2, 0.6); hull(k, [[-0.3, 0.0], [-0.2, 0.06], [0.05, 0.075], [0.25, 0.03], [0.3, 0.03]], 0.0, 1.0, 9); wings(k, [Vector2(0.02, 0.18), Vector2(0.1, 0.3), Vector2(0.02, 0.32)], 0.0, 0.012); k.paint("e0b030"); hull(k, [[-0.2, 0.063], [-0.17, 0.067]], 0.0, 1.0, 9)
		"ballistic":   # the North's: long, its warhead black and white
			k.paint("6c7550", 0.1, 0.7); hull(k, [[-0.75, 0.15], [1.2, 0.15], [1.25, 0.12]], 0.0, 1.0, 14); k.paint("ece8dc", 0.1, 0.5); hull(k, [[-1.15, 0.1], [-0.75, 0.15]], 0.0, 1.0, 14); k.paint("1c1c1c", 0.1, 0.5); hull(k, [[-1.6, 0.0], [-1.45, 0.04], [-1.15, 0.1]], 0.0, 1.0, 14); k.paint("c8342a", 0.0, 0.6); hull(k, [[-0.7, 0.153], [-0.62, 0.153]], 0.0, 1.0, 14)
			k.paint(P[1], 0.1, 0.7); wings(k, [Vector2(0.13, 0.8), Vector2(0.34, 1.12), Vector2(0.34, 1.25), Vector2(0.13, 1.25)], 0.0, 0.03); fin(k, [Vector2(0.8, 0.13), Vector2(1.12, 0.34), Vector2(1.25, 0.34), Vector2(1.25, 0.13)], 0.0, 0.0); fin(k, [Vector2(0.8, -0.13), Vector2(1.12, -0.34), Vector2(1.25, -0.34), Vector2(1.25, -0.13)], 0.0, 0.0)
			k.paint("ffe6b0", 0.0, 0.5, W, 0, 1.0); hull(k, [[1.25, 0.12], [1.6, 0.15], [2.7, 0.0]], 0.0, 1.0, 10)
		"abomb":   # the bomb: fat, a box of fins, a yellow band
			k.paint("4f5b52", 0.35, 0.45); hull(k, [[-0.85, 0.0], [-0.8, 0.16], [-0.55, 0.32], [-0.1, 0.36], [0.35, 0.26], [0.75, 0.1]], 0.0, 1.0, 18); k.paint("e8b92e", 0.1, 0.5); hull(k, [[-0.34, 0.352], [-0.24, 0.362]], 0.0, 1.0, 18); k.paint("c03028", 0.1, 0.5); hull(k, [[-0.82, 0.12], [-0.78, 0.18]], 0.0, 1.0, 18)
			k.paint("6a746c", 0.35, 0.45)
			for s: float in [-0.27, 0.27]: box(k, s, 0, 0.78, 0.02, 0.56, 0.3); box(k, 0, s, 0.78, 0.56, 0.02, 0.3)
			for r: float in [0.7854, -0.7854]: k.at(Vector3(0, 0, 0.7), Vector3(0, 0, r)); box(k, 0, 0, 0, 0.74, 0.02, 0.34); k.pop()
		"chute": k.paint("cfcab0" if side else "dfe3dc", 0.0, 0.9); k.at(Vector3(0, 0.75, 0)); k.lathe(PackedVector2Array([Vector2(0.42, 0), Vector2(0.38, 0.14), Vector2(0.22, 0.27), Vector2(0.0, 0.32)]), 12); k.lathe(PackedVector2Array([Vector2(0.0, 0.31), Vector2(0.21, 0.26), Vector2(0.37, 0.13), Vector2(0.41, 0)]), 12); k.pop()
		_:
			if name in WarSeaArt.NAMES: WarSeaArt.make(k, name, side)
			else: _plane(k, name, side)

## a side's mark on both wings
static func _roundels(k: ArtKit, side: int, x: float, z: float, r: float, y := 0.035) -> void:
	for s: float in [-1.0, 1.0]:
		for q: Array in ([["f0f0f0", 1.0, 0.0], ["c8202c", 0.8, 0.004], ["f0f0f0", 0.55, 0.008], ["c8202c", 0.34, 0.012]] if side else [["f0f0f0", 1.0, 0.0], ["c8202c", 0.8, 0.004], ["1c49a0", 0.45, 0.008]]):
			k.paint(q[0], 0.0, 0.6); k.at(Vector3(s * x, y + float(q[2]), z)); k.cyl(r * float(q[1]), r * float(q[1]), 0.006, 14); k.pop()
		if side == 0: k.paint("1c49a0", 0.0, 0.6); k.at(Vector3(s * x, y, z)); box(k, 0, 0.004, 0, r * 3.6, 0.006, r * 0.5); k.pop()
static func _jet(k: ArtKit, x: float, z: float, r: float, y := 0.0) -> void:   # a nozzle and its fire
	k.paint("3a3a3c", 0.6, 0.4); hull(k, [[z - 0.25, r], [z, r * 0.85]], y, 1.0, 10, x); k.paint("ff9a4a", 0.0, 0.5, KoreaArt.PLAIN, 0, 1.0); hull(k, [[z, r * 0.7], [z + 0.45, 0.0]], y, 1.0, 8, x)
static func _pods(k: ArtKit, xs: Array, z: float, y := -0.09) -> void:
	for x: float in xs:
		for s: float in [-1.0, 1.0]: k.paint("dfe2e0", 0.1, 0.5); hull(k, [[z - 0.36, 0.0], [z - 0.25, 0.035], [z + 0.3, 0.035]], y, 1.0, 6, s * x)

static func _plane(k: ArtKit, name: String, side: int) -> void:
	match name:
		"kf21":   # 보라매: grey, canted twin tails
			k.paint("8d959c", 0.2, 0.55); hull(k, [[-1.6, 0.0], [-1.35, 0.08], [-0.9, 0.16], [-0.3, 0.21], [0.7, 0.2], [1.25, 0.15]], 0.0, 0.8); box(k, 0, -0.01, 0.35, 0.62, 0.2, 1.5); k.paint("7a828a", 0.2, 0.55)
			wings(k, [Vector2(0.28, -0.35), Vector2(1.1, 0.55), Vector2(1.1, 0.75), Vector2(0.28, 0.85)], 0.02, 0.035); wings(k, [Vector2(0.24, 0.9), Vector2(0.72, 1.3), Vector2(0.72, 1.48), Vector2(0.24, 1.42)], 0.0, 0.03)
			for s: float in [-1.0, 1.0]: fin(k, [Vector2(0.65, 0.1), Vector2(1.1, 0.62), Vector2(1.32, 0.62), Vector2(1.25, 0.1)], s * 0.27, s * 0.45)
			k.paint("2b3b48", 0.4, 0.12); k.ball(Vector3(0, 0.15, -0.72), Vector3(0.1, 0.11, 0.34), 10, 7); _jet(k, -0.14, 1.4, 0.12); _jet(k, 0.14, 1.4, 0.12); _pods(k, [0.55, 0.85], 0.35); _roundels(k, side, 0.72, 0.5, 0.11, 0.045)
		"f15":   # heavier, darker, its tails upright, bombs under it
			k.paint("5b6269", 0.2, 0.6); hull(k, [[-1.9, 0.0], [-1.6, 0.1], [-1.0, 0.18], [-0.3, 0.22], [0.8, 0.2], [1.2, 0.14]], 0.02, 0.9); box(k, 0, 0, 0.3, 0.8, 0.24, 1.9); k.paint("535a61", 0.2, 0.6)
			wings(k, [Vector2(0.38, -0.35), Vector2(1.35, 0.6), Vector2(1.38, 0.85), Vector2(0.38, 0.95)], 0.08, 0.04); wings(k, [Vector2(0.36, 1.05), Vector2(0.9, 1.45), Vector2(0.9, 1.68), Vector2(0.36, 1.6)], 0.0, 0.03)
			for s: float in [-1.0, 1.0]: fin(k, [Vector2(0.75, 0.1), Vector2(1.2, 0.78), Vector2(1.42, 0.78), Vector2(1.45, 0.1)], s * 0.38, 0.0)
			k.paint("2b3b48", 0.4, 0.12); k.ball(Vector3(0, 0.2, -0.95), Vector3(0.11, 0.13, 0.42), 10, 7); _jet(k, -0.18, 1.5, 0.15); _jet(k, 0.18, 1.5, 0.15); _pods(k, [0.24, 0.6, 0.9], 0.3, -0.12); _roundels(k, side, 0.95, 0.6, 0.12, 0.105)
		"mig29":   # 미그: two greens, its nose drooping, round intakes
			k.paint("7d8b78", 0.15, 0.65); hull(k, [[-1.55, 0.0], [-1.3, 0.08], [-0.85, 0.15], [-0.2, 0.17], [0.7, 0.1], [1.2, 0.05]], 0.07, 1.0); k.paint("8f9a86", 0.15, 0.65); wings(k, [Vector2(0.0, -0.9), Vector2(0.24, -0.35), Vector2(1.02, 0.5), Vector2(1.02, 0.7), Vector2(0.3, 0.85), Vector2(0.0, 0.9)], 0.03, 0.05)
			for s: float in [-1.0, 1.0]:
				k.paint("6d7a66", 0.15, 0.65); hull(k, [[-0.35, 0.12], [0.5, 0.14], [1.2, 0.12]], -0.08, 1.0, 10, s * 0.24); fin(k, [Vector2(0.55, 0.06), Vector2(1.05, 0.6), Vector2(1.28, 0.6), Vector2(1.2, 0.06)], s * 0.33, s * 0.12); _jet(k, s * 0.24, 1.35, 0.12, -0.08)
			k.paint("5c6a50", 0.15, 0.65); wings(k, [Vector2(0.3, 0.95), Vector2(0.75, 1.3), Vector2(0.75, 1.45), Vector2(0.3, 1.4)], 0.0, 0.03); wings(k, [Vector2(0.5, 0.15), Vector2(0.95, 0.5), Vector2(0.95, 0.68), Vector2(0.5, 0.72)], 0.058, 0.008)
			k.paint("33434a", 0.4, 0.12); k.ball(Vector3(0, 0.2, -0.72), Vector3(0.09, 0.1, 0.28), 10, 7); _pods(k, [0.6, 0.85], 0.35); _roundels(k, side, 0.72, 0.42, 0.1, 0.064)
		"su25":   # 수호이: straight wings, thick, brown and green
			k.paint("8a7a55", 0.1, 0.8); hull(k, [[-1.35, 0.03], [-1.2, 0.1], [-0.7, 0.17], [0.5, 0.17], [1.5, 0.06]], 0.0, 1.15); k.paint("66703f", 0.1, 0.8); wings(k, [Vector2(0.1, -0.3), Vector2(1.35, -0.02), Vector2(1.35, 0.25), Vector2(0.1, 0.45)], 0.12, 0.05); wings(k, [Vector2(0.05, 1.15), Vector2(0.55, 1.3), Vector2(0.55, 1.46), Vector2(0.05, 1.5)], 0.12, 0.03)
			fin(k, [Vector2(0.85, 0.1), Vector2(1.25, 0.72), Vector2(1.5, 0.72), Vector2(1.5, 0.1)], 0.0, 0.0, 0.04)
			for s: float in [-1.0, 1.0]: k.paint("756a48", 0.1, 0.8); hull(k, [[-0.55, 0.11], [0.3, 0.13], [0.85, 0.09]], 0.02, 1.0, 10, s * 0.22); _jet(k, s * 0.22, 0.95, 0.08, 0.02)
			k.paint("33434a", 0.4, 0.12); k.ball(Vector3(0, 0.2, -0.72), Vector3(0.09, 0.09, 0.22), 9, 6); _pods(k, [0.45, 0.7, 0.95], 0.0, 0.02); _roundels(k, side, 0.95, 0.12, 0.11, 0.15)
		"stealth":   # the allies' bomber: one wing, black, its tail a saw
			k.paint("33383e", 0.25, 0.6); wings(k, [Vector2(0.0, -1.25), Vector2(3.1, 0.95), Vector2(2.75, 1.3), Vector2(1.95, 0.75), Vector2(1.2, 1.3), Vector2(0.6, 0.85), Vector2(0.0, 1.35)], 0.0, 0.09); k.paint("2b3036", 0.25, 0.55); k.ball(Vector3(0, 0.05, -0.15), Vector3(0.38, 0.2, 0.95), 14, 8)
			for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.68, 0.06, 0.1), Vector3(0.24, 0.13, 0.6), 10, 6)
			k.paint("6d5a2c", 0.6, 0.15); k.ball(Vector3(0, 0.17, -0.62), Vector3(0.24, 0.07, 0.18), 10, 5)
		"il28":   # the North's bomber: straight wings, an engine under each, a glass nose
			k.paint("8f9893", 0.25, 0.55); hull(k, [[-2.0, 0.1], [-1.7, 0.2], [-0.8, 0.24], [0.8, 0.22], [2.0, 0.08]], 0.0, 1.0); k.paint("37505c", 0.4, 0.12); hull(k, [[-2.2, 0.0], [-2.13, 0.08], [-1.95, 0.14]], 0.0, 1.0); k.ball(Vector3(0, 0.22, -1.1), Vector3(0.11, 0.11, 0.36), 10, 6)
			k.paint("858e89", 0.25, 0.55); wings(k, [Vector2(0.1, -0.45), Vector2(2.4, -0.15), Vector2(2.4, 0.2), Vector2(0.1, 0.45)], 0.08, 0.06); wings(k, [Vector2(0.03, 1.55), Vector2(0.85, 1.85), Vector2(0.85, 2.08), Vector2(0.03, 2.1)], 0.18, 0.03); fin(k, [Vector2(1.2, 0.1), Vector2(1.75, 0.85), Vector2(2.1, 0.85), Vector2(2.05, 0.1)], 0.0, 0.0, 0.04)
			for s: float in [-1.0, 1.0]: k.paint("767f7a", 0.3, 0.5); hull(k, [[-0.95, 0.13], [-0.4, 0.18], [0.5, 0.16], [0.95, 0.1]], -0.02, 1.0, 12, s * 0.8); _jet(k, s * 0.8, 1.05, 0.1, -0.02)
			_roundels(k, side, 1.65, 0.0, 0.16, 0.115)
		"an2":   # the biplane that brings the parachutists
			k.paint("6d7a4c", 0.0, 0.85); hull(k, [[-1.0, 0.16], [-0.85, 0.21], [0.1, 0.22], [1.25, 0.05]], 0.0, 1.15); k.paint("5d6a40", 0.0, 0.85); wings(k, [Vector2(0.0, -0.6), Vector2(1.6, -0.6), Vector2(1.66, -0.35), Vector2(1.6, -0.08), Vector2(0.0, -0.08)], 0.36, 0.045); wings(k, [Vector2(0.1, -0.5), Vector2(1.25, -0.5), Vector2(1.28, -0.12), Vector2(0.1, -0.12)], -0.14, 0.04)
			wings(k, [Vector2(0.0, 0.95), Vector2(0.55, 1.0), Vector2(0.55, 1.28), Vector2(0.0, 1.3)], 0.12, 0.03); fin(k, [Vector2(0.75, 0.1), Vector2(1.0, 0.62), Vector2(1.32, 0.6), Vector2(1.32, 0.05)], 0.0, 0.0)
			k.paint("2b2b28", 0.2, 0.7)
			for s: float in [-1.0, 1.0]: RampartArt.bar(k, Vector3(s * 1.05, -0.13, -0.4), Vector3(s * 1.2, 0.35, -0.45), 0.03); RampartArt.bar(k, Vector3(s * 1.05, -0.13, -0.2), Vector3(s * 1.2, 0.35, -0.2), 0.03); RampartArt.bar(k, Vector3(s * 0.15, -0.15, -0.6), Vector3(s * 0.32, -0.45, -0.65), 0.03); k.at(Vector3(s * 0.32 - 0.03, -0.46, -0.65), Vector3(0, 0, -PI * 0.5)); k.cyl(0.1, 0.1, 0.06, 10); k.pop()
			hull(k, [[-1.12, 0.05], [-1.0, 0.13]], 0.0, 1.0, 10); k.paint("8a8d80", 0.1, 0.4); k.at(Vector3(0, 0, -1.1), Vector3(-PI * 0.5, 0, 0)); k.cyl(0.46, 0.46, 0.008, 20); k.pop(); k.paint("33434a", 0.4, 0.15); box(k, 0, 0.2, -0.66, 0.28, 0.14, 0.24); _roundels(k, side, 1.2, -0.34, 0.13, 0.385)
