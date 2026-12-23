class_name PepperArt
extends RefCounted
## The kitchen's pepper pots (1.101.0): eight shakers and mills off a table, each on hose legs in shoes of its own, with gloves,
## cross eyes and a nose red from its own pepper: a turned walnut mill, a striped tower, a glass mill, a diner's shaker, a
## painted china pot, a brass mill with a crank, a little china cook and a spice tin

const N := 8
const LOOKS := [
	{"id": "walnut", "name": "호두나무 그라인더", "stuff": "wood", "c": "6b3a1e", "c2": "8a5230", "shoe": "d8392f", "neck": 1.42, "fy": 1.06, "mill": true},
	{"id": "stripe", "name": "줄무늬 그라인더", "stuff": "wood", "c": "f4e4c6", "c2": "d8392f", "shoe": "2f6fb8", "neck": 1.46, "fy": 1.02, "mill": true},
	{"id": "glass", "name": "유리 그라인더", "stuff": "glass", "c": "b9c2cc", "c2": "d6eef2", "shoe": "3a3f48", "neck": 1.36, "fy": 0.86, "mill": true},
	{"id": "diner", "name": "식당 후추통", "stuff": "glass", "c": "d2d8de", "c2": "e2f4f6", "shoe": "f0a92a", "neck": 1.34, "fy": 0.82, "mill": false},
	{"id": "china", "name": "도자기 후추통", "stuff": "china", "c": "fbf8f0", "c2": "2f62b8", "shoe": "2f62b8", "neck": 1.3, "fy": 0.92, "mill": false},
	{"id": "crank", "name": "손잡이 그라인더", "stuff": "metal", "c": "c9923a", "c2": "8a5c20", "shoe": "5a3420", "neck": 1.44, "fy": 1.04, "mill": true},
	{"id": "chef", "name": "주방장 후추통", "stuff": "china", "c": "fffaf2", "c2": "d8392f", "shoe": "26262b", "neck": 1.34, "fy": 1.02, "mill": false},
	{"id": "tin", "name": "양철 후추통", "stuff": "metal", "c": "c22a20", "c2": "f4c63a", "shoe": "3f9a57", "neck": 1.42, "fy": 0.98, "mill": false}]

static func key(i: int) -> String: return "kk_pepper_" + str(LOOKS[posmod(i, N)].id)
## its body's outline: how wide at each height, from its foot up to its neck
static func prof(i: int) -> Array:
	match str(LOOKS[i].id):
		"walnut": return [[0.5, 0.0], [0.535, 0.05], [0.5, 0.12], [0.42, 0.17], [0.4, 0.21], [0.355, 0.36], [0.35, 0.56], [0.4, 0.74], [0.475, 0.92], [0.505, 1.07], [0.475, 1.24], [0.37, 1.36], [0.3, 1.42]]
		"stripe": return [[0.5, 0.0], [0.52, 0.06], [0.47, 0.13], [0.43, 0.2], [0.455, 0.5], [0.46, 0.8], [0.455, 1.1], [0.42, 1.32], [0.33, 1.4], [0.3, 1.46]]
		"glass": return [[0.5, 0.0], [0.51, 0.06], [0.5, 0.22], [0.45, 0.27], [0.44, 0.7], [0.44, 1.12], [0.48, 1.16], [0.47, 1.28], [0.38, 1.36]]
		"diner": return [[0.44, 0.0], [0.49, 0.05], [0.5, 0.3], [0.47, 0.75], [0.43, 1.18], [0.42, 1.34]]
		"china": return [[0.34, 0.0], [0.42, 0.05], [0.53, 0.26], [0.56, 0.5], [0.53, 0.76], [0.45, 1.02], [0.37, 1.2], [0.34, 1.3]]
		"crank": return [[0.48, 0.0], [0.5, 0.05], [0.47, 0.12], [0.43, 0.15], [0.43, 1.28], [0.47, 1.31], [0.47, 1.4], [0.42, 1.44]]
		"chef": return [[0.5, 0.0], [0.55, 0.07], [0.55, 0.3], [0.5, 0.56], [0.43, 0.76], [0.42, 0.84], [0.45, 1.0], [0.44, 1.18], [0.38, 1.3], [0.34, 1.34]]
	return [[0.46, 0.0], [0.46, 1.42]]
static func wide(i: int, y: float) -> float:
	var p := prof(i)
	for j in p.size() - 1:
		if y <= float(p[j + 1][1]): return lerpf(float(p[j][0]), float(p[j + 1][0]), clampf((y - float(p[j][1])) / maxf(float(p[j + 1][1]) - float(p[j][1]), 0.001), 0.0, 1.0))
	return float(p[-1][0])
## a place on it and its way out: `a` round from its face, y up it (the tin is flat in front)
static func on(i: int, a: float, y: float) -> Array:
	if str(LOOKS[i].id) == "tin": return [Vector3(a * 0.42, y, 0.31), Vector3(0.0, 0.0, 1.0)]
	var r := wide(i, y); var sl := (wide(i, y + 0.02) - wide(i, y - 0.02)) / 0.04; var d := Vector3(sin(a), 0.0, cos(a)); return [Vector3(0.0, y, 0.0) + d * r, (d - Vector3(0.0, sl, 0.0)).normalized()]
static func _turned(k: ArtKit, i: int, y0 := -1.0, y1 := 9.0, n := 26) -> void:   # (its outline turned, from y0 to y1; closed at both ends)
	var pts := PackedVector2Array()
	for q: Array in prof(i):
		if float(q[1]) >= y0 - 0.001 and float(q[1]) <= y1 + 0.001: pts.push_back(Vector2(q[0], q[1]))
	var out := PackedVector2Array([Vector2(0.0, pts[0].y)]); out.append_array(pts); out.push_back(Vector2(0.0, pts[pts.size() - 1].y)); k.lathe(out, n)
static func _ring(k: ArtKit, y: float, R: float, r: float, n := 26) -> void: k.at(Vector3(0.0, y, 0.0)); k.torus(R, r, n, 6); k.pop()
static func corns(k: ArtKit, r: float, y0: float, y1: float, n: int) -> void:   # (peppercorns seen through the glass)
	k.paint("1d1611", 0.0, 0.85).cyl(r - 0.05, r - 0.05, 0.02, 12)
	k.at(Vector3(0.0, y0, 0.0)); k.cyl(r - 0.045, r - 0.045, y1 - y0 - 0.05, 14); k.pop()
	for j in n:
		var a := 2.399 * j; var u := (j + 0.5) / n; k.paint(["2b2018", "3d2c20", "1c1510", "4a3527"][j % 4], 0.0, 0.8)
		if u < 0.8: k.ball(Vector3(cos(a) * (r - 0.05), lerpf(y0 + 0.03, y1 - 0.03, u / 0.8), sin(a) * (r - 0.05)), Vector3.ONE * 0.05, 7, 5)
		else: var q := sqrt((u - 0.8) / 0.2) * (r - 0.07); k.ball(Vector3(cos(a) * q, y1 - 0.04, sin(a) * q), Vector3.ONE * 0.05, 7, 5)

static func body(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; var id := str(L.id)
	match id:
		"walnut":
			k.paint(L.c, 0.0, 0.32, ArtKit.WOOD); _turned(k, i); k.paint(L.c2, 0.0, 0.35, ArtKit.WOOD); _ring(k, 0.05, 0.505, 0.045); _ring(k, 0.19, 0.4, 0.03); _ring(k, 0.45, 0.342, 0.022); k.paint("d8b25a", 0.85, 0.25); _ring(k, 1.41, 0.3, 0.028)
		"stripe":
			var ys := [0.0, 0.2, 0.42, 0.64, 0.86, 1.08, 1.3, 1.46]
			for j in 7:
				var pts := PackedVector2Array([Vector2(0.0, ys[j])]); for q in 5: var y := lerpf(ys[j], ys[j + 1], q / 4.0); pts.push_back(Vector2(wide(i, y), y))
				pts.push_back(Vector2(0.0, ys[j + 1])); k.paint(L.c if j % 2 == 0 else L.c2, 0.0, 0.3).lathe(pts, 26)
			k.paint("c9ced6", 0.85, 0.25); _ring(k, 1.45, 0.3, 0.028)
		"glass":
			k.paint(L.c, 0.85, 0.24); _turned(k, i, 0.0, 0.27); _turned(k, i, 1.12, 1.36); corns(k, 0.42, 0.28, 0.72, 60); k.paint("c9ced6", 0.85, 0.25)
			for a in 4: k.at(Vector3.ZERO, Vector3(0.0, TAU * a / 4.0 + PI / 4.0, 0.0)); k.tube(PackedVector3Array([Vector3(0.0, 0.22, 0.46), Vector3(0.0, 1.18, 0.46)]), 0.022, 6); k.pop()
		"diner":
			k.paint(L.c, 0.85, 0.22); k.at(Vector3(0.0, 1.2, 0.0)); k.cyl(0.445, 0.445, 0.15, 26); k.pop(); corns(k, 0.44, 0.07, 0.66, 44)
			for j in 4: k.paint("eef6f8", 0.85, 0.2); _ring(k, 1.22 + 0.035 * j, 0.447, 0.012)
		"china":
			k.paint(L.c, 0.0, 0.12); _turned(k, i); k.paint(L.c2, 0.0, 0.12); _ring(k, 0.07, 0.45, 0.02); _ring(k, 0.3, 0.541, 0.012); _ring(k, 1.22, 0.362, 0.018)
			for j in 9:   # (little flowers round its foot)
				var a := TAU * j / 9.0 + 0.35; var q := on(i, a, 0.44)
				for m in 5: var b := TAU * m / 5.0; var x := (q[1] as Vector3).cross(Vector3.UP).normalized(); KkBase.mark(k, (q[0] as Vector3) + x * cos(b) * 0.05 + Vector3(0.0, sin(b) * 0.05, 0.0), q[1], 0.027, 0.027, L.c2, 0.15, 0.008)
				KkBase.mark(k, q[0], q[1], 0.02, 0.02, "f0b02a", 0.2, 0.014)
		"crank":
			k.paint(L.c, 0.85, 0.26); _turned(k, i); k.paint(L.c2, 0.75, 0.4)
			for y: float in [0.2, 0.26, 0.62, 1.2, 1.26]: _ring(k, y, 0.43, 0.012)
			for j in 14: var a := TAU * j / 14.0; k.at(Vector3(sin(a) * 0.428, 0.43, cos(a) * 0.428), Vector3(0.0, a, PI / 4.0)); k.rbox(Vector3(0.11, 0.11, 0.016), Vector3.ZERO, 0.004, 1); k.pop()   # (its chased band)
		"chef":
			k.paint(L.c, 0.0, 0.14); _turned(k, i, 0.0, 0.84); k.paint("f3c9a4", 0.0, 0.18); _turned(k, i, 0.84, 1.34); k.paint(L.c2, 0.0, 0.3); _ring(k, 0.82, 0.415, 0.05)
			for s: float in [-1.0, 1.0]: k.at(Vector3(s * 0.09, 0.73, 0.44), Vector3(0.0, 0.0, s * 0.5)); k.ball(Vector3.ZERO, Vector3(0.06, 0.12, 0.03), 9, 6); k.pop()
			for j in 3: for s: float in [-1.0, 1.0]: var q := on(i, s * 0.24, 0.56 - 0.15 * j); KkBase.mark(k, q[0], q[1], 0.032, 0.032, "26262b", 0.2, 0.016)
		"tin":
			k.paint(L.c, 0.25, 0.3); k.rbox(Vector3(0.92, 1.4, 0.6), Vector3(0.0, 0.71, 0.0), 0.07, 2); k.paint(L.c2, 0.6, 0.3)
			for y: float in [0.1, 1.32]: k.rbox(Vector3(0.94, 0.035, 0.62), Vector3(0.0, y, 0.0), 0.012, 1)
			k.paint("fff3d6", 0.0, 0.5); k.rbox(Vector3(0.74, 0.4, 0.02), Vector3(0.0, 0.4, 0.3), 0.008, 1); k.rbox(Vector3(0.74, 1.0, 0.02), Vector3(0.0, 0.7, -0.3), 0.008, 1)
			for j in 9: var a := 2.399 * j; k.paint(["26201b", "3d2c20"][j % 2], 0.0, 0.5).ball(Vector3(-0.12 + cos(a) * 0.035 * sqrt(j), 0.42 + sin(a) * 0.035 * sqrt(j), 0.312), Vector3(0.036, 0.036, 0.018), 8, 4)
			for s: float in [-1.0, 1.0]: k.at(Vector3(0.12 + 0.05 * s, 0.42 + 0.05 * s, 0.311), Vector3(0.0, 0.0, 0.7 + 0.5 * s)); k.paint("3f9a57", 0.0, 0.5).ball(Vector3.ZERO, Vector3(0.11, 0.04, 0.01), 10, 4); k.pop()
	face(k, i)
static func face(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; var y := float(L.fy); var lid := Color(str(L.c)).darkened(0.35) if str(L.id) != "chef" else Color("d9a67c")
	for s: float in [-1.0, 1.0]: var q := on(i, s * 0.4, y + 0.09); KkBase.toon_eye(k, (q[0] as Vector3) - (q[1] as Vector3) * 0.012, q[1], 0.118, Vector2(-s * 0.16, -0.06), 0.5, lid, s)
	if str(L.id) == "chef":
		for s: float in [-1.0, 1.0]: k.paint("3a2418", 0.0, 0.6); KkBase.limb(k, [(on(i, 0.05 * s, y - 0.15)[0] as Vector3) + Vector3(0.0, 0.0, 0.02), (on(i, 0.4 * s, y - 0.17)[0] as Vector3) + Vector3(0.0, 0.0, 0.03), (on(i, 0.72 * s, y - 0.09)[0] as Vector3) + Vector3(s * 0.05, 0.02, 0.05)], [0.05, 0.042, 0.006], 4, 7)
	else: k.paint("3a1712", 0.0, 0.5).tube(PackedVector3Array([(on(i, -0.26, y - 0.24)[0] as Vector3), (on(i, -0.08, y - 0.205)[0] as Vector3) + Vector3(0.0, 0.0, 0.008), (on(i, 0.08, y - 0.225)[0] as Vector3) + Vector3(0.0, 0.0, 0.008), (on(i, 0.26, y - 0.2)[0] as Vector3)]), 0.016, 5)
static func nose(k: ArtKit) -> void: k.paint("e8584a", 0.0, 0.22).ball(Vector3(0.0, 0.0, 0.08), Vector3(0.12, 0.105, 0.115), 14, 9); k.paint("ffb4a6", 0.0, 0.15).ball(Vector3(-0.035, 0.045, 0.165), Vector3(0.03, 0.022, 0.015), 7, 4)
## what turns on its neck (a mill's head) or rattles there (a shaker's lid): about the neck
static func top(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; var holes := func(y: float, r: float, slope: float) -> void:
		for j in 7: var a := TAU * j / 6.0; var q := r if j < 6 else 0.0; k.toward(Vector3(cos(a) * q, y - slope * q * q, sin(a) * q), -Vector3(cos(a) * q * slope * 2.0, 1.0, sin(a) * q * slope * 2.0).normalized(), Vector3.BACK); k.paint("1b1512", 0.0, 0.8).ball(Vector3.ZERO, Vector3(0.036, 0.036, 0.012), 8, 3); k.pop()
	match str(L.id):
		"walnut":
			k.paint(L.c, 0.0, 0.32, ArtKit.WOOD).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.3, 0.0), Vector2(0.42, 0.05), Vector2(0.48, 0.18), Vector2(0.45, 0.34), Vector2(0.33, 0.48), Vector2(0.16, 0.55), Vector2(0.0, 0.56)]), 26); k.paint("d8b25a", 0.85, 0.22).ball(Vector3(0.0, 0.64, 0.0), Vector3(0.1, 0.1, 0.1), 13, 9); k.at(Vector3(0.0, 0.54, 0.0)); k.cyl(0.07, 0.05, 0.05, 12); k.pop(); k.paint(L.c2, 0.0, 0.35, ArtKit.WOOD); _ring(k, 0.18, 0.472, 0.022)
		"stripe":
			k.paint(L.c2, 0.0, 0.28).ball(Vector3(0.0, 0.36, 0.0), Vector3(0.4, 0.38, 0.4), 24, 15); k.at(Vector3(0.0, 0.0, 0.0)); k.paint(L.c, 0.0, 0.3).cyl(0.31, 0.27, 0.08, 22); k.pop(); k.paint("c9ced6", 0.85, 0.22).ball(Vector3(0.0, 0.77, 0.0), Vector3(0.075, 0.07, 0.075), 11, 7)
		"glass":
			k.paint(L.c, 0.85, 0.22).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.38, 0.0), Vector2(0.44, 0.04), Vector2(0.44, 0.16), Vector2(0.36, 0.3), Vector2(0.2, 0.38), Vector2(0.0, 0.4)]), 26); k.at(Vector3(0.0, 0.38, 0.0)); k.cyl(0.05, 0.05, 0.1, 10); k.pop(); k.paint("26262b", 0.0, 0.3).ball(Vector3(0.0, 0.54, 0.0), Vector3(0.12, 0.1, 0.12), 13, 8)
			for j in 18: var a := TAU * j / 18.0; k.paint("8d96a2", 0.8, 0.35); k.at(Vector3(cos(a) * 0.442, 0.1, sin(a) * 0.442), Vector3(0.0, -a, 0.0)); k.rbox(Vector3(0.014, 0.1, 0.03), Vector3.ZERO, 0.004, 1); k.pop()   # (its milled grip)
		"diner":
			k.paint(L.c, 0.88, 0.16).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.45, 0.0), Vector2(0.455, 0.06), Vector2(0.42, 0.2), Vector2(0.32, 0.33), Vector2(0.17, 0.41), Vector2(0.0, 0.43)]), 26); holes.call(0.428, 0.16, 0.75)
		"china":
			k.paint(L.c, 0.0, 0.12).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.33, 0.0), Vector2(0.37, 0.05), Vector2(0.385, 0.16), Vector2(0.34, 0.3), Vector2(0.2, 0.4), Vector2(0.0, 0.43)]), 26); k.paint(L.c2, 0.0, 0.12); _ring(k, 0.05, 0.362, 0.022); holes.call(0.425, 0.15, 1.2)
		"crank":
			k.paint(L.c, 0.85, 0.24).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.42, 0.0), Vector2(0.4, 0.09), Vector2(0.28, 0.2), Vector2(0.1, 0.25), Vector2(0.0, 0.25)]), 26); k.at(Vector3(0.0, 0.24, 0.0)); k.cyl(0.05, 0.05, 0.14, 10); k.pop()
			k.at(Vector3(0.0, 0.38, 0.0)); k.rbox(Vector3(0.62, 0.035, 0.09), Vector3(0.25, 0.0, 0.0), 0.012, 1); k.ball(Vector3.ZERO, Vector3(0.075, 0.05, 0.075), 10, 6); k.pop(); k.at(Vector3(0.51, 0.39, 0.0)); k.cyl(0.025, 0.025, 0.1, 8); k.pop(); k.paint("7a3420", 0.0, 0.25).ball(Vector3(0.51, 0.55, 0.0), Vector3(0.09, 0.1, 0.09), 12, 8)
		"chef":
			k.paint("ffffff", 0.0, 0.2); k.cyl(0.36, 0.37, 0.24, 26)
			for j in 7: var a := TAU * j / 7.0; k.ball(Vector3(cos(a) * 0.25, 0.4, sin(a) * 0.25), Vector3(0.2, 0.19, 0.2), 13, 9)
			k.ball(Vector3(0.0, 0.46, 0.0), Vector3(0.3, 0.17, 0.3), 16, 9); k.paint(L.c2, 0.0, 0.3); _ring(k, 0.03, 0.365, 0.02); holes.call(0.628, 0.13, 0.9)
		"tin":
			k.paint(L.c2, 0.75, 0.26); k.rbox(Vector3(0.94, 0.11, 0.62), Vector3(0.0, 0.055, 0.0), 0.03, 2); k.rbox(Vector3(0.6, 0.07, 0.42), Vector3(0.0, 0.14, 0.0), 0.02, 1); k.at(Vector3(0.0, 0.0, 0.0)); holes.call(0.178, 0.14, 0.0); k.pop()
			k.at(Vector3(0.0, 0.18, -0.2), Vector3(-0.9, 0.0, 0.0)); k.rbox(Vector3(0.58, 0.035, 0.4), Vector3(0.0, 0.0, -0.19), 0.014, 1); k.pop()   # (its flap, open)
static func glass(k: ArtKit, i: int) -> void:
	k.paint("ffffff", 0.0, 0.05); var ys := [0.27, 0.7, 1.12] if str(LOOKS[i].id) == "glass" else [0.02, 0.05, 0.3, 0.75, 1.18]; var rings: Array = []; var n := 26 if str(LOOKS[i].id) == "glass" else 10
	for y: float in ys:
		var ring := PackedVector3Array(); var r := wide(i, y)
		for q in n: var a := TAU * (q + 0.5) / n; ring.push_back(Vector3(sin(a) * r, y, cos(a) * r))
		rings.push_back(ring)
	k.grid(rings, true, n > 12)
static func arm(k: ArtKit, s: float) -> void:
	k.paint("2a2320", 0.0, 0.4); KkBase.limb(k, [Vector3.ZERO, Vector3(s * 0.2, -0.1, 0.04), Vector3(s * 0.2, -0.36, 0.14)], [0.045, 0.042, 0.042], 4, 8)
	k.paint("ffffff", 0.0, 0.6).ball(Vector3(s * 0.2, -0.45, 0.17), Vector3(0.105, 0.115, 0.095), 12, 8); k.ball(Vector3(s * 0.115, -0.42, 0.23), Vector3(0.04, 0.065, 0.045), 8, 5); k.at(Vector3(s * 0.2, -0.365, 0.145), Vector3(-0.35, 0.0, 0.0)); k.torus(0.062, 0.024, 12, 5); k.pop()
static func leg(k: ArtKit, col: String) -> void:
	k.paint("2a2320", 0.0, 0.4).tube(PackedVector3Array([Vector3(0.0, 0.05, 0.0), Vector3(0.0, -0.26, 0.0)]), 0.05, 8)
	k.paint(col, 0.0, 0.25).ball(Vector3(0.0, -0.275, 0.07), Vector3(0.13, 0.09, 0.2), 13, 7); k.paint("ffffff", 0.0, 0.4); k.at(Vector3(0.0, -0.33, 0.07), Vector3.ZERO, Vector3(1.0, 1.0, 1.5)); k.cyl(0.128, 0.128, 0.035, 14); k.pop()
## a piece of a broken one
static func shard(k: ArtKit, i: int, j: int) -> void:
	var c := Color(str(LOOKS[i].c if str(LOOKS[i].stuff) == "china" else LOOKS[i].c2)); var n := 7; var a := PackedVector3Array(); var b := PackedVector3Array()
	for q in n: var t := TAU * q / n; var r := 0.2 + 0.09 * sin(q * 2.9 + j * 1.7); var p := Vector3(cos(t) * r, 0.05 * cos(t * 1.0), sin(t) * r * 1.25); a.push_back(p + Vector3(0.0, 0.022, 0.0)); b.push_back(p - Vector3(0.0, 0.022, 0.0))
	k.paint(c, 0.0, 0.12).grid([a, b], true, false); k.cap(a, Vector3.DOWN); k.cap(b, Vector3.UP)
