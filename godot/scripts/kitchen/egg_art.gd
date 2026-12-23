class_name EggArt
extends RefCounted
## The kitchen's egg knights (1.101.0): eight eggs in boots, each its own shell, a helmet out of the kitchen's drawers, a
## utensil for a lance, a cape cut from a dish cloth, and a frying pan of its own colour for a shield

const N := 8
const LOOKS := [
	{"id": "shell", "name": "달걀 껍데기 투구", "egg": "fff4e4", "arm": "fork", "pan": "2b2c31", "rim": "8a9098", "cape": "d8392f", "cape2": "fff6ea", "face": "stache"},
	{"id": "sieve", "name": "차 거름망 투구", "egg": "c98a5a", "arm": "spoon", "pan": "c23326", "rim": "f3e6d2", "cape": "2f6fb8", "cape2": "eaf4ff", "face": "brow"},
	{"id": "thimble", "name": "골무 투구", "egg": "fdfbf5", "arm": "whisk", "pan": "b8662f", "rim": "e09a56", "cape": "3f9a57", "cape2": "f0ffe8", "face": "scar"},
	{"id": "cap", "name": "병뚜껑 투구", "egg": "e8c49a", "arm": "knife", "pan": "2f5fa8", "rim": "e8eef6", "cape": "f0a92a", "cape2": "fff3d0", "face": "stache"},
	{"id": "cup", "name": "계량컵 투구", "egg": "bfe0dc", "arm": "sticks", "pan": "4a4e57", "rim": "c4cad2", "cape": "8a4fb8", "cape2": "f3e8ff", "face": "brow"},
	{"id": "muffin", "name": "머핀컵 투구", "egg": "f3dcc0", "arm": "turner", "pan": "2f8f6a", "rim": "e6fff2", "cape": "e8638c", "cape2": "ffeaf2", "face": "beard"},
	{"id": "crown", "name": "은박지 왕관", "egg": "f6ead6", "arm": "skewer", "pan": "26262b", "rim": "d9b04a", "cape": "a02438", "cape2": "f6d9a0", "face": "beard"},
	{"id": "mould", "name": "푸딩 틀 투구", "egg": "9c6238", "arm": "masher", "pan": "e2b52e", "rim": "fff6d8", "cape": "1f8f9a", "cape2": "e2fbff", "face": "brow"}]
const C := Vector3(0.0, 0.96, 0.0); const R := 0.46; const H := 0.58   # the egg: its middle, how wide, how high
const PAN_R := 0.53

static func key(i: int) -> String: return "kk_egg_" + str(LOOKS[posmod(i, N)].id)
## the shell's width at height y; a place on it, its way out: a the angle round (0 its face), y up it
static func wide(y: float) -> float: var s := clampf((y - C.y) / H, -1.0, 1.0); return R * sqrt(maxf(0.0, 1.0 - s * s)) * (1.0 - 0.13 * s)
static func on(a: float, y: float) -> Array:
	var r := wide(y); var dy := 0.01; var sl := (wide(y + dy) - wide(y - dy)) / (2.0 * dy); var d := Vector3(sin(a), 0.0, cos(a)); return [Vector3(0.0, y, 0.0) + d * r, (d + Vector3(0.0, -sl, 0.0)).normalized()]

static func egg(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; var ec := Color(str(L.egg)); var prof := PackedVector2Array()
	for j in 19: var a := -PI / 2.0 + PI * j / 18.0; prof.push_back(Vector2(maxf(0.0, R * cos(a) * (1.0 - 0.13 * sin(a))), C.y + H * sin(a)))
	k.paint(ec, 0.0, 0.42).lathe(prof, 26)
	if i in [3, 5, 7]:   # (a freckled one)
		for j in 34: var q := on(2.399 * j, C.y - 0.5 + 1.0 * fmod(j * 0.618, 1.0)); KkBase.mark(k, q[0], q[1], 0.012 + 0.014 * fmod(j * 0.37, 1.0), 0.012 + 0.012 * fmod(j * 0.71, 1.0), ec.darkened(0.38), 0.5, 0.006)
	# its face: cross eyes, a mouth, and what grows on it
	var lid := ec.darkened(0.18)
	for s: float in [-1.0, 1.0]: var q := on(s * 0.34, 1.17); KkBase.toon_eye(k, (q[0] as Vector3) - (q[1] as Vector3) * 0.01, q[1], 0.092, Vector2(-s * 0.14, -0.1), 0.55, lid, s)
	var m := on(0.0, 1.0)
	match str(L.face):
		"stache":
			for s: float in [-1.0, 1.0]: k.paint("4a2f1c", 0.0, 0.7); KkBase.limb(k, [on(s * 0.03, 1.045)[0], (on(s * 0.3, 1.03)[0] as Vector3) + Vector3(0.0, 0.0, 0.02), (on(s * 0.52, 1.09)[0] as Vector3) + Vector3(s * 0.05, 0.02, 0.03)], [0.045, 0.036, 0.006], 4, 7)
		"beard":
			k.paint("e9e2d6", 0.0, 0.85)
			for j in 9: var a := -0.62 + 0.155 * j; var q := on(a, 0.93 - 0.05 * cos(a * 2.4)); k.ball(q[0], Vector3(0.062, 0.1, 0.05), 8, 6)
			k.paint("5a2a22", 0.0, 0.5).ball((on(0.0, 1.0)[0] as Vector3) + Vector3(0.0, 0.0, 0.02), Vector3(0.05, 0.02, 0.015), 8, 4)
		_:
			k.paint("5a2a22", 0.0, 0.5).tube(PackedVector3Array([on(-0.24, 0.985)[0], (m[0] as Vector3) + Vector3(0.0, 0.03, 0.0), on(0.24, 0.985)[0]]), 0.013, 5)
			if str(L.face) == "scar":   # (a crack mended with a plaster)
				var q := on(-0.75, 1.12); k.toward(q[0], -(q[1] as Vector3)); k.at(Vector3.ZERO, Vector3(0.0, 0.0, 0.5)); k.paint("f0b88a", 0.0, 0.7).rbox(Vector3(0.22, 0.07, 0.016), Vector3.ZERO, 0.007, 1); k.paint("ffe2c4", 0.0, 0.7).rbox(Vector3(0.07, 0.066, 0.02), Vector3.ZERO, 0.006, 1); k.pop(); k.pop()
	for s: float in [-1.0, 1.0]: var q := on(s * 0.62, 1.05); KkBase.mark(k, q[0], q[1], 0.055, 0.035, Color(ec).lerp(Color("ff6a5a"), 0.45), 0.6, 0.008)
	# its belt, the buckle a medal
	k.paint("5b3a22", 0.0, 0.5); k.at(Vector3(0.0, 0.72, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 1.0)); k.torus(wide(0.72) + 0.006, 0.036, 26, 6); k.pop()
	k.paint("e2b03a", 0.85, 0.28); k.at((on(0.0, 0.72)[0] as Vector3) + Vector3(0.0, 0.0, 0.035), Vector3(PI / 2.0, 0.0, 0.0)); k.cyl(0.085, 0.085, 0.03, 14); k.pop()
	# the cape's collar and its clasp
	k.paint(L.cape, 0.0, 0.8); k.at(Vector3(0.0, 0.9, 0.0), Vector3(0.12, 0.0, 0.0)); k.torus(wide(0.9) + 0.012, 0.045, 26, 6); k.pop()
	helmet(k, i)
static func cape(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; var rings: Array = []; var nu := 13
	for j in 9:
		var v := j / 8.0; var y := 0.92 - 0.72 * v; var ring := PackedVector3Array()
		for q in nu: var u := float(q) / (nu - 1) - 0.5; var a := PI + u * (1.9 + 0.5 * v); var r := maxf(wide(y), 0.3) + 0.05 + 0.16 * v + 0.022 * sin(u * 26.0) * v; ring.push_back(Vector3(sin(a) * r, y, cos(a) * r - 0.05 * v))
		rings.push_back(ring)
	for j in 8: k.paint(L.cape if j % 2 == 0 else L.cape2, 0.0, 0.85); k.grid([rings[j], rings[j + 1]], false, true, [], PackedFloat32Array(), false, Vector3(0.0, 0.0, -1.0))
	for q in [2, 6, 10]:   # (the cloth's stripes the other way)
		var a0 := PackedVector3Array(); var a1 := PackedVector3Array()
		for j in 9: var p0: Vector3 = (rings[j] as PackedVector3Array)[q]; var p1: Vector3 = (rings[j] as PackedVector3Array)[q + 1]; a0.push_back(p0 * Vector3(1.012, 1.0, 1.012)); a1.push_back(p0.lerp(p1, 0.55) * Vector3(1.012, 1.0, 1.012))
		k.paint(Color(str(L.cape)).darkened(0.25), 0.0, 0.85); k.grid([a0, a1], false, true, [], PackedFloat32Array(), false, Vector3(0.0, 0.0, -1.0))
static func helmet(k: ArtKit, i: int) -> void:
	var y := 1.29; var r := wide(y) + 0.03
	match str(LOOKS[i].id):
		"shell":   # the half of another egg's shell, its broken edge
			var n := 22; var rings: Array = []
			for j in 7:
				var a := (PI / 2.0) * j / 6.0; var ring := PackedVector3Array()
				for q in n: var b := TAU * q / n; var z := (0.055 if q % 2 == 0 else -0.03) * (1.0 - j / 6.0) + (0.03 * sin(q * 2.3)) * (1.0 - j / 6.0); ring.push_back(Vector3(cos(b) * (r + 0.02) * cos(a), y - 0.02 + 0.42 * sin(a) - z, sin(b) * (r + 0.02) * cos(a)))
				rings.push_back(ring)
			k.paint("f3c79a", 0.0, 0.5).grid(rings, true, true)
		"sieve":
			k.paint("b9c0ca", 0.85, 0.28); k.at(Vector3(0.0, y - 0.03, 0.0)); k.torus(r + 0.015, 0.032, 26, 7); k.pop()
			for j in 7:
				var a := PI * j / 7.0; var pts := PackedVector3Array()
				for q in 11: var b := PI * q / 10.0; pts.push_back(Vector3(cos(a) * cos(b) * r, y - 0.02 + sin(b) * 0.34, sin(a) * cos(b) * r))
				k.tube(pts, 0.009, 4)
			for j in 4: var v := 0.2 + 0.2 * j; k.at(Vector3(0.0, y - 0.02 + 0.34 * sin(v * PI / 2.0), 0.0)); k.torus(r * cos(v * PI / 2.0), 0.009, 22, 4); k.pop()
			k.paint("b9c0ca", 0.85, 0.28).tube(PackedVector3Array([Vector3(0.0, y - 0.03, -r), Vector3(0.0, y + 0.02, -r - 0.3)]), 0.022, 6); k.paint("26262b", 0.0, 0.5).tube(PackedVector3Array([Vector3(0.0, y + 0.01, -r - 0.24), Vector3(0.0, y + 0.06, -r - 0.52)]), 0.034, 7)
		"thimble":
			k.paint("c9ced6", 0.85, 0.25).lathe(PackedVector2Array([Vector2(r + 0.05, y - 0.06), Vector2(r + 0.05, y - 0.015), Vector2(r + 0.01, y), Vector2(r - 0.01, y + 0.2), Vector2(r - 0.05, y + 0.36), Vector2(r - 0.13, y + 0.43), Vector2(0.0, y + 0.45)]), 24)
			for j in 4: for q in 14: var a := TAU * (q + 0.5 * (j % 2)) / 14.0; k.paint("8a909a", 0.8, 0.4).ball(Vector3(cos(a) * (r - 0.004 - 0.012 * j), y + 0.07 + 0.08 * j, sin(a) * (r - 0.004 - 0.012 * j)), Vector3.ONE * 0.017, 6, 4)
			k.paint("e0463a", 0.0, 0.7); KkBase.limb(k, [Vector3(0.0, y + 0.44, 0.0), Vector3(0.0, y + 0.64, -0.06), Vector3(0.0, y + 0.66, -0.28), Vector3(0.0, y + 0.5, -0.4)], [0.03, 0.075, 0.08, 0.02], 4, 8)   # (a red plume)
		"cap":
			var n := 42; var rings: Array = []
			for j in 3:
				var ring := PackedVector3Array()
				for q in n: var a := TAU * q / n; var w: float = (0.022 if q % 2 == 0 else -0.012) * [1.0, 0.6, 0.0][j]; var rr: float = r + [0.09, 0.04, -0.01][j] + w; ring.push_back(Vector3(cos(a) * rr, y + [-0.03, 0.09, 0.17][j], sin(a) * rr))
				rings.push_back(ring)
			k.paint("d23a30", 0.35, 0.28).grid(rings, true, true); k.cap(rings[2], Vector3.DOWN); k.at(Vector3(0.0, y + 0.17, 0.0)); k.paint("ffffff", 0.1, 0.3).cyl(r * 0.72, r * 0.72, 0.012, 24); k.paint("d23a30", 0.1, 0.3); k.at(Vector3(0.0, 0.012, 0.0), Vector3(-PI / 2.0, 0.0, 0.0)); k.extrude(SaucerArt.star(0.19, 0.08), 0.02, 0.0, 1); k.pop(); k.pop()
		"cup":
			k.paint("c9ced6", 0.85, 0.24).lathe(PackedVector2Array([Vector2(r + 0.045, y - 0.05), Vector2(r + 0.02, y - 0.02), Vector2(r - 0.02, y + 0.33), Vector2(r - 0.05, y + 0.36), Vector2(0.0, y + 0.36)]), 24)
			for j in 4: k.paint("c23326", 0.0, 0.4).rbox(Vector3(0.12 if j % 2 == 0 else 0.075, 0.016, 0.02), Vector3(0.0, y + 0.05 + 0.07 * j, r - 0.004 * j), 0.004, 1)
			k.paint("c9ced6", 0.85, 0.24); KkBase.limb(k, [Vector3(r, y + 0.27, 0.0), Vector3(r + 0.2, y + 0.29, 0.0), Vector3(r + 0.24, y + 0.13, 0.0), Vector3(r + 0.02, y + 0.06, 0.0)], [0.026, 0.026, 0.026, 0.026], 4, 6)
		"muffin":
			var n := 40; var rings: Array = []
			for j in 3:
				var ring := PackedVector3Array()
				for q in n: var a := TAU * q / n; var w: float = (0.028 if q % 2 == 0 else -0.028) * [1.0, 0.8, 0.5][j]; var rr: float = r + [0.1, 0.03, -0.03][j] + w; ring.push_back(Vector3(cos(a) * rr, y + [-0.05, 0.13, 0.3][j], sin(a) * rr))
				rings.push_back(ring)
			k.paint("ff9ec0", 0.0, 0.7).grid(rings, true, false); k.cap(rings[2], Vector3.DOWN)
			k.paint("fff2f6", 0.0, 0.6); k.at(Vector3(0.0, y + 0.31, 0.0)); k.torus(r * 0.5, 0.075, 18, 7); k.pop(); k.ball(Vector3(0.0, y + 0.37, 0.0), Vector3(0.15, 0.11, 0.15), 12, 7); k.paint("d8233a", 0.0, 0.15).ball(Vector3(0.0, y + 0.5, 0.0), Vector3.ONE * 0.075, 11, 8)
		"crown":
			var n := 35; var up := PackedVector3Array(); var lo := PackedVector3Array(); var iu := PackedVector3Array()
			for q in n: var a := TAU * q / n; var t := 1.0 - absf(fmod(q, 5.0) / 2.5 - 1.0); up.push_back(Vector3(cos(a) * (r + 0.05), y + 0.1 + 0.2 * t, sin(a) * (r + 0.05))); lo.push_back(Vector3(cos(a) * (r + 0.03 + 0.008 * (q % 2)), y - 0.05, sin(a) * (r + 0.03))); iu.push_back(Vector3(cos(a) * (r - 0.02), y - 0.02, sin(a) * (r - 0.02)))
			k.paint("d6dbe2", 0.9, 0.3).grid([lo, up], true, false); k.grid([up, iu], true, false)
			for q in 7: var a := TAU * (q * 5 + 2.5) / n; k.paint(["d8233a", "2f7fd0", "f0b02a"][q % 3], 0.1, 0.12).ball(Vector3(cos(a) * (r + 0.05), y + 0.33, sin(a) * (r + 0.05)), Vector3.ONE * 0.042, 8, 6); k.ball(Vector3(cos(a) * (r + 0.05), y + 0.04, sin(a) * (r + 0.05)), Vector3.ONE * 0.03, 7, 5)
		"mould":
			var n := 36; var rings: Array = []
			for j in 6:
				var ring := PackedVector3Array()
				for q in n: var a := TAU * q / n; var w: float = 0.03 * sin(a * 9.0) * [0.0, 1.0, 1.0, 0.8, 0.4, 0.0][j]; var rr: float = [r + 0.07, r + 0.02, r - 0.02, r - 0.07, r - 0.18, 0.05][j] + w; ring.push_back(Vector3(cos(a) * rr, y + [-0.05, -0.01, 0.16, 0.29, 0.38, 0.4][j], sin(a) * rr))
				rings.push_back(ring)
			k.paint("c8733a", 0.85, 0.28).grid(rings, true, true); k.cap(rings[5], Vector3.DOWN); k.paint("e8a05a", 0.85, 0.25).ball(Vector3(0.0, y + 0.43, 0.0), Vector3.ONE * 0.055, 9, 6)
static func leg(k: ArtKit) -> void:   # (from its hip at the top down)
	k.paint("e9b98a", 0.0, 0.6).tube(PackedVector3Array([Vector3(0.0, 0.03, 0.0), Vector3(0.0, -0.22, 0.0)]), 0.06, 8)
	k.paint("4a2f20", 0.0, 0.35).tube(PackedVector3Array([Vector3(0.0, -0.16, 0.0), Vector3(0.0, -0.33, 0.0)]), [0.088, 0.09], 10); k.ball(Vector3(0.0, -0.36, 0.05), Vector3(0.105, 0.075, 0.17), 11, 6); k.paint("d9b04a", 0.6, 0.35); k.at(Vector3(0.0, -0.17, 0.0)); k.torus(0.09, 0.018, 14, 5); k.pop()

# ---------------- in its hands ----------------
## its lance arm: the hand at the end of the arm, the utensil standing out of it along +z
static func arm(k: ArtKit, i: int) -> void:
	k.paint("e9b98a", 0.0, 0.6); KkBase.limb(k, [Vector3.ZERO, Vector3(0.09, -0.08, 0.14), Vector3(0.05, -0.08, 0.34)], [0.055, 0.05, 0.05], 3, 8); k.paint("f4f1ea", 0.0, 0.6).ball(Vector3(0.05, -0.08, 0.38), Vector3(0.088, 0.085, 0.095), 11, 7)
	k.at(Vector3(0.05, -0.08, 0.38), Vector3(-0.1, 0.0, 0.0)); var st := "ccd2da"; var wood := "c89a62"
	match str(LOOKS[i].arm):
		"fork":
			k.paint(st, 0.9, 0.22).tube(PackedVector3Array([Vector3(0, 0, -0.45), Vector3(0, 0, 0.62)]), [0.045, 0.026], 8); k.rbox(Vector3(0.2, 0.035, 0.16), Vector3(0.0, 0.0, 0.7), 0.014, 1)
			for j in 4: k.tube(PackedVector3Array([Vector3(-0.075 + 0.05 * j, 0.0, 0.76), Vector3(-0.075 + 0.05 * j, 0.02, 0.94), Vector3(-0.075 + 0.05 * j, 0.0, 1.06)]), [0.016, 0.014, 0.004], 5)
		"spoon": k.paint(wood, 0.0, 0.6).tube(PackedVector3Array([Vector3(0, 0, -0.45), Vector3(0, 0, 0.72)]), [0.036, 0.03], 8); k.ball(Vector3(0.0, 0.0, 0.9), Vector3(0.15, 0.06, 0.21), 14, 7); k.paint("8a5f34", 0.0, 0.7).ball(Vector3(0.0, 0.035, 0.91), Vector3(0.11, 0.035, 0.16), 12, 5)
		"whisk":
			k.paint("26262b", 0.0, 0.45).tube(PackedVector3Array([Vector3(0, 0, -0.42), Vector3(0, 0, 0.34)]), 0.045, 9); k.paint(st, 0.9, 0.22)
			for j in 5:
				var a := PI * j / 5.0; var pts := PackedVector3Array()
				for q in 13: var b := TAU * q / 12.0; pts.push_back(Vector3(cos(a) * sin(b) * 0.17, sin(a) * sin(b) * 0.17, 0.68 - cos(b) * 0.36))
				k.tube(pts, 0.011, 4)
		"knife": k.paint("3a2a20", 0.0, 0.5).rbox(Vector3(0.05, 0.075, 0.5), Vector3(0.0, 0.0, -0.18), 0.018, 1); k.paint(st, 0.92, 0.16); k.at(Vector3(0.0, 0.0, 0.08), Vector3(0.0, -PI / 2.0, 0.0)); k.extrude(PackedVector2Array([Vector2(0.0, -0.05), Vector2(0.78, -0.05), Vector2(0.95, 0.0), Vector2(0.9, 0.06), Vector2(0.78, 0.075), Vector2(0.0, 0.05)]), 0.022, 0.006, 1); k.pop()
		"sticks": for s: float in [-1.0, 1.0]: k.paint("a8322c", 0.0, 0.3).tube(PackedVector3Array([Vector3(s * 0.035, s * 0.01, -0.5), Vector3(s * 0.022, 0.0, 1.05)]), [0.034, 0.013], 7); k.paint("e2b03a", 0.6, 0.3); k.at(Vector3(s * 0.034, 0.0, -0.34), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(0.034, 0.008, 10, 4); k.pop()
		"turner":
			k.paint("2b2c31", 0.0, 0.5).tube(PackedVector3Array([Vector3(0, 0, -0.45), Vector3(0, 0, 0.3)]), 0.042, 8); k.paint(st, 0.9, 0.22).tube(PackedVector3Array([Vector3(0, 0, 0.28), Vector3(0, 0.05, 0.62)]), 0.02, 6)
			for j in 4: k.rbox(Vector3(0.062, 0.018, 0.36), Vector3(-0.123 + 0.082 * j, 0.05, 0.84), 0.006, 1)
			for z: float in [0.66, 1.02]: k.rbox(Vector3(0.31, 0.02, 0.05), Vector3(0.0, 0.05, z), 0.006, 1)
		"skewer":
			k.paint("d9b27a", 0.0, 0.6).tube(PackedVector3Array([Vector3(0, 0, -0.45), Vector3(0, 0, 1.1)]), [0.024, 0.006], 7); k.paint("6f8f2a", 0.0, 0.25).ball(Vector3(0, 0, 0.42), Vector3(0.09, 0.09, 0.12), 11, 7); k.paint("e2342a", 0.0, 0.25).ball(Vector3(0, 0, 0.62), Vector3.ONE * 0.1, 11, 8); k.paint("f6d36a", 0.0, 0.4).rbox(Vector3(0.15, 0.15, 0.1), Vector3(0, 0, 0.78), 0.02, 1); k.paint("d8233a", 0.0, 0.2).ball(Vector3(0, 0, 0.42), Vector3(0.03, 0.03, 0.125), 7, 4)
		"masher":
			k.paint(wood, 0.0, 0.6).tube(PackedVector3Array([Vector3(0, 0, -0.42), Vector3(0, 0, 0.4)]), [0.05, 0.042], 9); k.paint(st, 0.9, 0.22)
			for s: float in [-1.0, 1.0]: k.tube(PackedVector3Array([Vector3(0, 0, 0.38), Vector3(s * 0.16, 0.0, 0.58), Vector3(s * 0.17, 0.0, 0.84)]), 0.02, 6)
			var pts := PackedVector3Array()
			for q in 17: pts.push_back(Vector3(-0.2 + 0.025 * q, 0.09 * sin(q * PI / 2.0), 0.86))
			k.tube(pts, 0.02, 5)
	k.pop()
## its shield arm and the pan: held out before it by its handle, the pan's foot to you. The pan is group 1, to glow when hot
static func pan(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; k.at(Vector3.ZERO, Vector3(PI / 2.0, 0.0, 0.0))   # (its y is the way out)
	k.paint(L.pan, 0.55, 0.36, ArtKit.PLAIN, 1, 1.0).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.4, 0.0), Vector2(0.43, -0.012), Vector2(PAN_R - 0.02, -0.15), Vector2(PAN_R, -0.17), Vector2(PAN_R - 0.025, -0.178), Vector2(0.41, -0.05), Vector2(0.38, -0.035), Vector2(0.0, -0.035)]), 32)
	k.paint(L.rim, 0.5, 0.3, ArtKit.PLAIN, 1, 0.6); k.at(Vector3(0.0, -0.168, 0.0)); k.torus(PAN_R - 0.004, 0.018, 32, 5); k.pop()
	for r: float in [0.13, 0.24, 0.35]: k.at(Vector3(0.0, 0.002, 0.0)); k.torus(r, 0.009, 28, 4); k.pop()   # (the rings on its foot)
	k.pop()
	k.paint(L.pan, 0.55, 0.36, ArtKit.PLAIN, 1, 0.7).tube(PackedVector3Array([Vector3(-0.3, 0.36, -0.14), Vector3(-0.44, 0.52, -0.2)]), [0.05, 0.04], 7); k.paint("7a4a28", 0.0, 0.5).tube(PackedVector3Array([Vector3(-0.42, 0.5, -0.19), Vector3(-0.68, 0.78, -0.22)]), [0.046, 0.055], 8); k.paint("c9ced6", 0.8, 0.3); k.at(Vector3(-0.69, 0.79, -0.22), Vector3(0.0, 0.0, 0.7)); k.torus(0.035, 0.012, 12, 4); k.pop()
static func shield_arm(k: ArtKit) -> void:
	k.paint("e9b98a", 0.0, 0.6); KkBase.limb(k, [Vector3.ZERO, Vector3(-0.12, -0.06, 0.12), Vector3(0.05, -0.05, 0.27)], [0.055, 0.05, 0.05], 3, 8); k.paint("f4f1ea", 0.0, 0.6).ball(Vector3(0.09, -0.05, 0.3), Vector3(0.09, 0.09, 0.085), 11, 7)
static func pan_mat() -> ShaderMaterial: return RaceArt.mat(false, {1: [Color("ff4a12"), 0.0]})

# ---------------- what is left ----------------
static func fried(k: ArtKit) -> void:
	var n := 30; var edge := PackedVector3Array(); var top := PackedVector3Array(); var mid := PackedVector3Array()
	for q in n: var a := TAU * q / n; var r := 0.58 + 0.1 * sin(a * 3.0 + 0.6) + 0.055 * sin(a * 7.0) + 0.03 * sin(a * 11.0 + 1.0); edge.push_back(Vector3(cos(a) * r, 0.0, sin(a) * r)); top.push_back(Vector3(cos(a) * (r - 0.03), 0.045, sin(a) * (r - 0.03))); mid.push_back(Vector3(cos(a) * 0.3, 0.07, sin(a) * 0.3))
	k.paint("d9a860", 0.0, 0.5).grid([edge, top], true, true); k.paint("fffdf6", 0.0, 0.25).grid([top, mid], true, true); k.cap(mid, Vector3.DOWN)
	k.paint("ffb01e", 0.0, 0.1).ball(Vector3(0.03, 0.06, 0.0), Vector3(0.24, 0.17, 0.24), 20, 10)
	for j in 8: var a := 2.4 * j; k.paint("fff6e6", 0.0, 0.2).ball(Vector3(cos(a) * 0.45, 0.05, sin(a) * 0.45), Vector3(0.05, 0.02, 0.05), 7, 4)
static func bit(k: ArtKit, i: int, j: int) -> void:   # (a piece of its shell)
	var ec := Color(str(LOOKS[i].egg)); var n := 9; var rings: Array = []
	for q in 4:
		var a := 0.95 * (1.0 - q / 3.0); var ring := PackedVector3Array()
		for m in n: var b := TAU * m / n; var w := 1.0 + (0.18 * sin(m * 2.7 + j) if q == 0 else 0.0); ring.push_back(Vector3(sin(a) * cos(b) * 0.42 * w, cos(a) * 0.42 - 0.32, sin(a) * sin(b) * 0.42 * w))
		rings.push_back(ring)
	k.paint(ec, 0.0, 0.42).grid(rings, true, true); var inn: Array = []
	for r: PackedVector3Array in rings:
		var o := PackedVector3Array()
		for p in r: o.push_back(p * 0.94 + Vector3(0.0, -0.012, 0.0))
		o.reverse(); inn.push_back(o)
	k.paint("fffaf0", 0.0, 0.5).grid(inn, true, true)
