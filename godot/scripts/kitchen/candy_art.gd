class_name CandyArt
extends RefCounted
## The kitchen's candy dispenser soldiers (1.101.0): sixteen, each with another animal's head on a hinge at the back of its
## neck, a clear case with a tin soldier's gold trim, and in the case the candies it has left, pushed up by a spring: what
## you can count from outside. Its head's own middle is its hinge

const HEADS := [
	{"id": "bear", "name": "곰", "case": "c8402f", "trim": "f3c64a"}, {"id": "rabbit", "name": "토끼", "case": "f29bb8", "trim": "ffffff"}, {"id": "cat", "name": "고양이", "case": "3f6fb5", "trim": "ffd35a"}, {"id": "dog", "name": "강아지", "case": "3f9a57", "trim": "f3c64a"},
	{"id": "panda", "name": "판다", "case": "2f3338", "trim": "e94f5a"}, {"id": "pig", "name": "돼지", "case": "8a5bb0", "trim": "ffd8e4"}, {"id": "tiger", "name": "호랑이", "case": "1f4f86", "trim": "ff9a2e"}, {"id": "lion", "name": "사자", "case": "9a2436", "trim": "f3c64a"},
	{"id": "elephant", "name": "코끼리", "case": "f0b429", "trim": "4f7fb0"}, {"id": "monkey", "name": "원숭이", "case": "2f8f8a", "trim": "ffe07a"}, {"id": "fox", "name": "여우", "case": "35603a", "trim": "ffb35a"}, {"id": "frog", "name": "개구리", "case": "e8743a", "trim": "ffffff"},
	{"id": "koala", "name": "코알라", "case": "5a8fd0", "trim": "eef2f5"}, {"id": "mouse", "name": "생쥐", "case": "e8c23a", "trim": "d8483a"}, {"id": "cow", "name": "젖소", "case": "3aa0c8", "trim": "ffffff"}, {"id": "chick", "name": "병아리", "case": "d8483a", "trim": "fff2b0"}]
const N := 16
const MAG := 12                   # candies in a full case
const NECK := Vector3(0.0, 1.76, -0.17)   # its hinge
const W := 0.6; const D := 0.46; const Y0 := 0.24; const Y1 := 1.7   # its case: wide, deep, from here up to here
const STEP := 0.104               # one candy's height in the stack

const C := Vector3(0.0, 0.43, 0.2); const R := Vector3(0.46, 0.42, 0.42)   # its head's ball

static func key(i: int) -> String: return "kk_candy_" + str(HEADS[posmod(i, N)].id)

# ---------------- the case ----------------
static func frame(k: ArtKit, i: int) -> void:
	var H: Dictionary = HEADS[i]; var cs: String = H.case; var tr: String = H.trim; var dark := Color(cs).darkened(0.2)
	# its foot, its boots' toes on it
	k.paint(dark, 0.0, 0.35).rbox(Vector3(W + 0.24, 0.12, D + 0.26), Vector3(0.0, 0.06, 0.02), 0.035, 2)
	for s: float in [-1.0, 1.0]: k.paint("1f1c22", 0.0, 0.16).ball(Vector3(s * 0.19, 0.12, 0.27), Vector3(0.15, 0.1, 0.17), 10, 6)
	k.paint(cs, 0.0, 0.3).rbox(Vector3(W + 0.06, 0.2, D + 0.06), Vector3(0.0, 0.2, 0.0), 0.03, 2)
	k.paint(tr, 0.1, 0.35).rbox(Vector3(W + 0.08, 0.045, D + 0.08), Vector3(0.0, 0.3, 0.0), 0.012, 1)
	k.paint("f2c043", 0.85, 0.28).rbox(Vector3(0.13, 0.085, 0.03), Vector3(0.0, 0.3, D * 0.5 + 0.045), 0.012, 1)   # (its belt's buckle)
	# its back and its four posts: the rest of the case is clear
	k.paint(cs, 0.0, 0.3).rbox(Vector3(W, Y1 - Y0, 0.05), Vector3(0.0, (Y0 + Y1) * 0.5, -D * 0.5 + 0.025), 0.015, 1)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]: k.rbox(Vector3(0.075, Y1 - Y0, 0.075), Vector3(sx * (W * 0.5 - 0.02), (Y0 + Y1) * 0.5, sz * (D * 0.5 - 0.02)), 0.02, 1)
	for j in 3:   # (a soldier's buttons down each front post)
		for sx: float in [-1.0, 1.0]: k.paint("f2c043", 0.85, 0.25).ball(Vector3(sx * (W * 0.5 - 0.02), 0.62 + 0.36 * j, D * 0.5 + 0.02), Vector3(0.026, 0.026, 0.016), 8, 4)
	# its collar, its epaulettes, the slot the candies come out of
	k.paint(cs, 0.0, 0.3).rbox(Vector3(W + 0.06, 0.13, D + 0.04), Vector3(0.0, Y1 + 0.02, 0.0), 0.03, 2)
	k.paint(tr, 0.1, 0.35).rbox(Vector3(W + 0.08, 0.035, D + 0.06), Vector3(0.0, Y1 - 0.03, 0.0), 0.01, 1)
	k.paint("241d22", 0.0, 0.7).rbox(Vector3(0.3, 0.075, 0.2), Vector3(0.0, Y1 + 0.06, D * 0.5 - 0.06), 0.015, 1)
	for s: float in [-1.0, 1.0]:
		k.paint("f2c043", 0.8, 0.3).rbox(Vector3(0.17, 0.045, 0.26), Vector3(s * (W * 0.5 + 0.075), Y1 + 0.07, 0.0), 0.015, 1)
		for j in 5: k.at(Vector3(s * (W * 0.5 + 0.13), Y1 + 0.05, -0.1 + 0.05 * j), Vector3(0.0, 0.0, s * 0.25)); k.paint("ffd76a", 0.6, 0.4).cyl(0.018, 0.02, -0.12, 5); k.pop()
	k.paint("b9bcc4", 0.8, 0.25); k.at(Vector3(-0.2, NECK.y - 0.02, NECK.z), Vector3(0.0, 0.0, -PI / 2.0)); k.cyl(0.03, 0.03, 0.4, 8); k.pop()   # (the hinge's pin)
## the case's clear front and sides
static func glass(k: ArtKit) -> void:
	var h := Y1 - Y0 - 0.06; var y := (Y0 + Y1) * 0.5 + 0.02
	k.paint("ffffff", 0.0, 0.05); k.rbox(Vector3(W - 0.08, h, 0.012), Vector3(0.0, y, D * 0.5 - 0.004), 0.004, 1)
	for s: float in [-1.0, 1.0]: k.rbox(Vector3(0.012, h, D - 0.08), Vector3(s * (W * 0.5 - 0.004), y, 0.0), 0.004, 1)
static var _glass_m: ShaderMaterial = null
static func glass_mat() -> ShaderMaterial:
	if _glass_m == null: _glass_m = RaceArt.glass(Color(0.85, 0.94, 1.0, 0.16))
	return _glass_m
## n candies left: pushed up against the top by the plate under them, and the plate's spring
static func stack(k: ArtKit, n: int) -> void:
	var top := Y1 - 0.06
	for j in n:
		var c: String = KitchenShots.CANDY[(MAG - n + j) % 6]; var y := top - STEP * (j + 0.5)
		k.paint(c, 0.0, 0.6).rbox(Vector3(0.4, STEP * 0.9, 0.27), Vector3(0.0, y, 0.0), 0.022, 1)
	var py := top - STEP * n - 0.03
	k.paint("e8e6df", 0.0, 0.4).rbox(Vector3(0.43, 0.05, 0.3), Vector3(0.0, py, 0.0), 0.012, 1)
	var pts := PackedVector3Array(); var turns := 5; var m := 9 * turns; var y0 := Y0 + 0.09
	for q in m + 1: var u := float(q) / m; pts.push_back(Vector3(cos(TAU * turns * u) * 0.13, lerpf(y0, py - 0.03, u), sin(TAU * turns * u) * 0.1))
	k.paint("c2c6cf", 0.85, 0.3).tube(pts, 0.012, 4)
## its candies melted together (fire): one lump, run down the inside of the case
static func melted(k: ArtKit) -> void:
	var top := Y1 - 0.07
	for j in 7:
		var c: String = KitchenShots.CANDY[j % 6]; var y := top - 0.1 - 0.15 * j; var s := 1.0 + 0.12 * sin(j * 2.1)
		k.paint(c, 0.0, 0.12).ball(Vector3(0.05 * sin(j * 1.7), y, 0.02 * cos(j * 2.3)), Vector3(0.22 * s, 0.115, 0.17), 11, 7)
	for j in 6:
		var x := -0.2 + 0.08 * j; var l := 0.18 + 0.16 * absf(sin(j * 1.9)); k.paint(KitchenShots.CANDY[(j * 2) % 6], 0.0, 0.1)
		k.tube(PackedVector3Array([Vector3(x, 0.98 - 0.1 * (j % 3), 0.15), Vector3(x, 0.98 - 0.1 * (j % 3) - l, 0.17)]), [0.028, 0.04], 6); k.ball(Vector3(x, 0.96 - 0.1 * (j % 3) - l, 0.17), Vector3.ONE * 0.045, 7, 5)
	k.paint("e8a9c4", 0.0, 0.1).ball(Vector3(0.0, Y0 + 0.13, 0.0), Vector3(0.24, 0.06, 0.18), 12, 5)

# ---------------- the heads ----------------
static func _on(x: float, y: float, c := C, r := R) -> Array:
	var u := x / r.x; var v := (y - c.y) / r.y; var z := c.z + r.z * sqrt(maxf(0.0, 1.0 - u * u - v * v))
	return [Vector3(c.x + x, y, z), Vector3(x / (r.x * r.x), (y - c.y) / (r.y * r.y), (z - c.z) / (r.z * r.z)).normalized()]
static func _eyes(k: ArtKit, x: float, y: float, r: float, lid: float, col, c := C, rr := R) -> void:
	for s: float in [-1.0, 1.0]: var q := _on(s * x, y, c, rr); KkBase.toon_eye(k, (q[0] as Vector3) - (q[1] as Vector3) * r * 0.1, q[1], r, Vector2(-s * 0.12, -0.08), lid, col, s)
static func _mark(k: ArtKit, x: float, y: float, rx: float, ry: float, col, thick := 0.014) -> void: var q := _on(x, y); KkBase.mark(k, q[0], q[1], rx, ry, col, 0.5, thick)
static func _round_ear(k: ArtKit, s: float, p: Vector3, r: float, col, inner, flat := 0.4) -> void:
	k.paint(col, 0.0, 0.45).ball(Vector3(s * p.x, p.y, p.z), Vector3(r, r, r * flat), 12, 8); k.paint(inner, 0.0, 0.6).ball(Vector3(s * p.x, p.y, p.z + r * flat * 0.5), Vector3(r * 0.62, r * 0.62, r * flat * 0.62), 10, 6)
static func _tri_ear(k: ArtKit, s: float, p: Vector3, h: float, w: float, lean: float, col, inner) -> void:
	k.at(Vector3(s * p.x, p.y, p.z), Vector3(-0.1, 0.0, -s * lean)); k.paint(col, 0.0, 0.45).lathe(PackedVector2Array([Vector2(w, 0.0), Vector2(w * 0.86, h * 0.3), Vector2(w * 0.5, h * 0.7), Vector2(w * 0.14, h * 0.96), Vector2(0.0, h)]), 10)
	k.at(Vector3(0.0, 0.02, w * 0.45), Vector3(-0.12, 0.0, 0.0), Vector3(0.62, 0.74, 0.6)); k.paint(inner, 0.0, 0.6).lathe(PackedVector2Array([Vector2(w, 0.0), Vector2(w * 0.8, h * 0.35), Vector2(w * 0.4, h * 0.75), Vector2(0.0, h)]), 8); k.pop(); k.pop()
static func _whiskers(k: ArtKit, y: float, col := "2a2222") -> void:
	for s: float in [-1.0, 1.0]:
		for j in 3: k.paint(col, 0.0, 0.5).tube(PackedVector3Array([Vector3(s * 0.2, y - 0.04 * j, 0.6), Vector3(s * 0.52, y + 0.05 - 0.075 * j, 0.55)]), [0.012, 0.005], 4)
static func _muzzle(k: ArtKit, p: Vector3, r: Vector3, col, nose, nr := Vector3(0.075, 0.055, 0.05)) -> void:
	k.paint(col, 0.0, 0.5).ball(p, r, 14, 8); k.paint(nose, 0.0, 0.15).ball(p + Vector3(0.0, r.y * 0.62, r.z * 0.82), nr, 9, 6)
	k.paint("2a1a18", 0.0, 0.5).tube(PackedVector3Array([p + Vector3(0.0, r.y * 0.3, r.z * 0.98), p + Vector3(0.0, -r.y * 0.25, r.z * 1.0)]), 0.012, 5)
	for s: float in [-1.0, 1.0]: k.tube(PackedVector3Array([p + Vector3(0.0, -r.y * 0.25, r.z * 1.0), p + Vector3(s * r.x * 0.35, -r.y * 0.45, r.z * 0.9), p + Vector3(s * r.x * 0.62, -r.y * 0.28, r.z * 0.76)]), 0.012, 5)

static func head(k: ArtKit, i: int) -> void:
	var id: String = HEADS[i].id; var base := {"bear": "9a6238", "rabbit": "fbf6f4", "cat": "f2a44a", "dog": "e8c088", "panda": "fbfbf8", "pig": "ffaec2", "tiger": "ff9a2e", "lion": "f2bb55", "elephant": "8fa6b8", "monkey": "7d4f30", "fox": "f07a2c", "frog": "5fb544", "koala": "a3adb5", "mouse": "b9bcc4", "cow": "fcfaf6", "chick": "ffdc3a"}[id] as String
	k.paint(base, 0.0, 0.4).ball(C, R, 22, 14)
	k.paint(Color(base).darkened(0.12), 0.0, 0.5); k.at(Vector3(0.0, 0.03, 0.17)); k.cyl(0.3, 0.33, 0.1, 16); k.pop()   # (its neck, over the slot)
	match id:
		"bear":
			for s: float in [-1.0, 1.0]: _round_ear(k, s, Vector3(0.33, 0.8, 0.16), 0.16, base, "d9a878")
			_muzzle(k, Vector3(0.0, 0.32, 0.56), Vector3(0.2, 0.15, 0.13), "e8c9a0", "2a1a18"); _eyes(k, 0.17, 0.54, 0.095, 0.5, "7a4a28")
		"rabbit":
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(s * 0.17, 0.78, 0.12), Vector3(-0.12, 0.0, -s * 0.16)); k.paint(base, 0.0, 0.45).ball(Vector3(0.0, 0.32, 0.0), Vector3(0.115, 0.4, 0.07), 12, 9); k.paint("ff9db4", 0.0, 0.6).ball(Vector3(0.0, 0.32, 0.035), Vector3(0.065, 0.31, 0.045), 9, 7); k.pop()
				_mark(k, s * 0.27, 0.36, 0.075, 0.05, "ffb8c8")
			_muzzle(k, Vector3(0.0, 0.33, 0.57), Vector3(0.16, 0.11, 0.09), "ffffff", "ff7f9c", Vector3(0.05, 0.038, 0.035)); k.paint("fffdf6", 0.0, 0.2).rbox(Vector3(0.13, 0.12, 0.03), Vector3(0.0, 0.2, 0.64), 0.012, 1); k.paint("c9b9b0", 0.0, 0.6).rbox(Vector3(0.008, 0.11, 0.034), Vector3(0.0, 0.2, 0.64), 0.002, 1)
			_eyes(k, 0.18, 0.53, 0.1, 0.55, "e2ccd0"); _whiskers(k, 0.36, "b9a7a7")
		"cat":
			for s: float in [-1.0, 1.0]:
				_tri_ear(k, s, Vector3(0.27, 0.72, 0.18), 0.3, 0.15, 0.22, base, "ffc4b0")
				for j in 2: _mark(k, s * (0.36 - 0.03 * j), 0.46 - 0.12 * j, 0.07, 0.018, "b8621c")
			for x: float in [-0.1, 0.0, 0.1]: _mark(k, x, 0.74 - absf(x) * 0.3, 0.02, 0.075, "b8621c")
			_muzzle(k, Vector3(0.0, 0.33, 0.56), Vector3(0.17, 0.11, 0.1), "fff0dc", "e8707c", Vector3(0.045, 0.032, 0.035)); _eyes(k, 0.18, 0.53, 0.105, 0.6, "c9781f"); _whiskers(k, 0.36)
		"dog":
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(s * 0.42, 0.62, 0.16), Vector3(0.1, 0.0, s * 0.28)); k.paint("7a4a2a", 0.0, 0.5).ball(Vector3(0.0, -0.15, 0.0), Vector3(0.09, 0.27, 0.15), 11, 8); k.pop()
			_mark(k, 0.2, 0.55, 0.17, 0.16, "9a6438", 0.02); _muzzle(k, Vector3(0.0, 0.32, 0.58), Vector3(0.18, 0.13, 0.15), "fdf1dc", "231a18", Vector3(0.085, 0.06, 0.055))
			k.paint("ff7f8e", 0.0, 0.35).ball(Vector3(0.06, 0.17, 0.66), Vector3(0.05, 0.085, 0.025), 8, 5); _eyes(k, 0.18, 0.56, 0.095, 0.45, "a8733e")
		"panda":
			for s: float in [-1.0, 1.0]:
				_round_ear(k, s, Vector3(0.34, 0.8, 0.14), 0.15, "26262a", "3a3a40"); var q := _on(s * 0.19, 0.5); k.toward(q[0], -(q[1] as Vector3)); k.at(Vector3.ZERO, Vector3(0.0, 0.0, s * 0.5)); k.paint("26262a", 0.0, 0.5).ball(Vector3.ZERO, Vector3(0.13, 0.17, 0.02), 12, 5); k.pop(); k.pop()
			_muzzle(k, Vector3(0.0, 0.31, 0.56), Vector3(0.16, 0.11, 0.1), "ffffff", "1f1c1e", Vector3(0.062, 0.042, 0.04)); _eyes(k, 0.18, 0.52, 0.08, 0.5, "101012")
		"pig":
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(s * 0.28, 0.78, 0.22), Vector3(0.75, 0.0, -s * 0.3)); k.paint("ff9ab2", 0.0, 0.45).lathe(PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.11, 0.1), Vector2(0.05, 0.2), Vector2(0.0, 0.24)]), 9); k.pop()
				_mark(k, s * 0.29, 0.34, 0.075, 0.055, "ff8aa6")
			k.at(Vector3(0.0, 0.36, 0.58), Vector3(PI / 2.0, 0.0, 0.0)); k.paint("ff8fab", 0.0, 0.35).lathe(PackedVector2Array([Vector2(0.17, -0.02), Vector2(0.175, 0.06), Vector2(0.15, 0.1), Vector2(0.0, 0.105)]), 16); k.pop()
			for s: float in [-1.0, 1.0]: k.paint("a03a58", 0.0, 0.5).ball(Vector3(s * 0.06, 0.36, 0.68), Vector3(0.028, 0.042, 0.012), 8, 4)
			_eyes(k, 0.18, 0.56, 0.09, 0.55, "e87f9c")
		"tiger":
			for s: float in [-1.0, 1.0]:
				_round_ear(k, s, Vector3(0.33, 0.79, 0.16), 0.14, base, "fff0dc")
				for j in 3: _mark(k, s * (0.38 - 0.02 * j), 0.56 - 0.12 * j, 0.09 - 0.012 * j, 0.022, "231a18")
			for j in 3: _mark(k, 0.0, 0.8 - 0.065 * j, 0.1 - 0.025 * j, 0.018, "231a18")
			_mark(k, 0.0, 0.7, 0.018, 0.085, "231a18"); _muzzle(k, Vector3(0.0, 0.32, 0.56), Vector3(0.2, 0.13, 0.11), "fff6ea", "e06a72", Vector3(0.062, 0.042, 0.04)); _eyes(k, 0.18, 0.53, 0.1, 0.68, "d0701a", C, R); _whiskers(k, 0.35)
			for s: float in [-1.0, 1.0]: k.paint("fffef6", 0.0, 0.2); k.at(Vector3(s * 0.07, 0.24, 0.65), Vector3(PI, 0.0, 0.0)); k.cyl(0.018, 0.002, 0.07, 6); k.pop()
		"lion":
			for j in 15:
				var a := TAU * j / 15.0; k.at(Vector3(cos(a) * 0.4, 0.44 + sin(a) * 0.38, 0.12), Vector3(0.0, 0.0, a - PI / 2.0)); k.paint(["b8641f", "a04f18"][j % 2], 0.0, 0.6).ball(Vector3(0.0, 0.08, 0.0), Vector3(0.12, 0.2, 0.14), 9, 6); k.pop()
			for s: float in [-1.0, 1.0]: _round_ear(k, s, Vector3(0.27, 0.82, 0.24), 0.11, base, "ffe0b0")
			_muzzle(k, Vector3(0.0, 0.32, 0.57), Vector3(0.19, 0.13, 0.12), "fff0d4", "7a3a20", Vector3(0.08, 0.05, 0.045)); _eyes(k, 0.17, 0.53, 0.095, 0.65, "d0963a")
		"elephant":
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(s * 0.5, 0.5, 0.06), Vector3(0.0, -s * 0.35, s * 0.1)); k.paint(base, 0.0, 0.5).ball(Vector3(s * 0.12, 0.0, 0.0), Vector3(0.27, 0.34, 0.05), 14, 8); k.paint("f0a9b8", 0.0, 0.6).ball(Vector3(s * 0.12, -0.01, 0.03), Vector3(0.2, 0.26, 0.04), 12, 7); k.pop()
				k.paint("fffaf0", 0.0, 0.2); KkBase.limb(k, [Vector3(s * 0.14, 0.22, 0.52), Vector3(s * 0.17, 0.13, 0.64), Vector3(s * 0.17, 0.17, 0.76)], [0.035, 0.03, 0.008], 3, 6)
			k.paint(base, 0.0, 0.5); KkBase.limb(k, [Vector3(0.0, 0.4, 0.54), Vector3(0.0, 0.26, 0.74), Vector3(0.0, 0.06, 0.8), Vector3(0.0, 0.0, 0.95), Vector3(0.0, 0.08, 1.04)], [0.13, 0.11, 0.085, 0.07, 0.075], 4, 10)
			for j in 4: k.paint("7a90a2", 0.0, 0.6); k.at(Vector3(0.0, 0.33 - 0.075 * j, 0.66 + 0.04 * j), Vector3(0.9, 0.0, 0.0)); k.torus(0.115 - 0.008 * j, 0.01, 12, 4); k.pop()
			_eyes(k, 0.19, 0.55, 0.085, 0.5, "7389a0")
		"monkey":
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(s * 0.47, 0.46, 0.18), Vector3(0.0, -s * 0.3, 0.0)); k.paint(base, 0.0, 0.5).ball(Vector3.ZERO, Vector3(0.15, 0.16, 0.06), 11, 7); k.paint("f0c79a", 0.0, 0.6).ball(Vector3(0.0, 0.0, 0.03), Vector3(0.1, 0.11, 0.05), 10, 6); k.pop()
				_mark(k, s * 0.15, 0.53, 0.17, 0.17, "f0c79a", 0.03)
			k.paint("f0c79a", 0.0, 0.5).ball(Vector3(0.0, 0.31, 0.53), Vector3(0.24, 0.17, 0.13), 14, 8)
			for s: float in [-1.0, 1.0]: k.paint("6b3a22", 0.0, 0.5).ball(Vector3(s * 0.03, 0.38, 0.655), Vector3(0.014, 0.02, 0.01), 6, 4)
			k.paint("4a1f18", 0.0, 0.5).tube(PackedVector3Array([Vector3(-0.14, 0.27, 0.635), Vector3(0.0, 0.22, 0.665), Vector3(0.14, 0.27, 0.635)]), 0.014, 5)
			for j in 3: k.at(Vector3(-0.05 + 0.05 * j, 0.83, 0.2), Vector3(0.0, 0.0, 0.4 - 0.4 * j)); k.paint(base, 0.0, 0.6).cyl(0.03, 0.008, 0.16, 6); k.pop()
			_eyes(k, 0.15, 0.54, 0.09, 0.55, "5e3820", C, R + Vector3(0.0, 0.0, 0.025))
		"fox":
			for s: float in [-1.0, 1.0]:
				_tri_ear(k, s, Vector3(0.28, 0.72, 0.16), 0.36, 0.15, 0.2, base, "fff0e0"); k.at(Vector3(s * 0.352, 1.0, 0.13)); k.paint("2a1c1a", 0.0, 0.5).ball(Vector3.ZERO, Vector3(0.05, 0.09, 0.05), 7, 5); k.pop(); _mark(k, s * 0.27, 0.3, 0.17, 0.13, "fff6ec", 0.02)
			k.at(Vector3(0.0, 0.34, 0.5), Vector3(PI / 2.0 + 0.12, 0.0, 0.0)); k.paint("fff6ec", 0.0, 0.5).lathe(PackedVector2Array([Vector2(0.18, 0.0), Vector2(0.14, 0.12), Vector2(0.075, 0.24), Vector2(0.03, 0.3), Vector2(0.0, 0.31)]), 12); k.pop()
			k.paint("231a18", 0.0, 0.15).ball(Vector3(0.0, 0.32, 0.81), Vector3(0.05, 0.04, 0.04), 8, 5); _eyes(k, 0.18, 0.54, 0.09, 0.72, "c65a16")
		"frog":
			for s: float in [-1.0, 1.0]:
				k.paint(base, 0.0, 0.3).ball(Vector3(s * 0.24, 0.8, 0.26), Vector3(0.17, 0.17, 0.17), 12, 8); KkBase.toon_eye(k, Vector3(s * 0.25, 0.83, 0.39), Vector3(s * 0.1, 0.05, 1.0).normalized(), 0.115, Vector2(-s * 0.12, -0.1), 0.5, "3f8a2c", s); _mark(k, s * 0.3, 0.34, 0.06, 0.045, "f58a8a")
			k.paint("dff0b0", 0.0, 0.4).ball(Vector3(0.0, 0.24, 0.32), Vector3(0.36, 0.2, 0.3), 14, 7)
			k.paint("2c4a1c", 0.0, 0.5).tube(PackedVector3Array([_on(-0.36, 0.42)[0], _on(-0.2, 0.33)[0], _on(0.0, 0.31)[0], _on(0.2, 0.33)[0], _on(0.36, 0.42)[0]]), 0.017, 5)
			for s: float in [-1.0, 1.0]: _mark(k, s * 0.045, 0.47, 0.014, 0.02, "2c4a1c")
		"koala":
			for s: float in [-1.0, 1.0]:
				_round_ear(k, s, Vector3(0.45, 0.68, 0.14), 0.22, base, "f3d5dc", 0.35)
				for j in 5: var a := -0.4 + 0.45 * j; k.paint("eef1f3", 0.0, 0.8).ball(Vector3(s * (0.45 + cos(a) * 0.2), 0.68 + sin(a) * 0.2, 0.17), Vector3.ONE * 0.055, 7, 5)
			k.paint("2b2a30", 0.0, 0.16).ball(Vector3(0.0, 0.41, 0.62), Vector3(0.1, 0.15, 0.09), 12, 8); k.paint("ffffff", 0.0, 0.5).ball(Vector3(0.0, 0.2, 0.42), Vector3(0.2, 0.12, 0.17), 11, 6); _eyes(k, 0.2, 0.53, 0.085, 0.5, "8b969f")
			k.paint("4a3c44", 0.0, 0.5).tube(PackedVector3Array([Vector3(-0.09, 0.22, 0.575), Vector3(0.0, 0.2, 0.6), Vector3(0.09, 0.22, 0.575)]), 0.012, 5)
		"mouse":
			for s: float in [-1.0, 1.0]: _round_ear(k, s, Vector3(0.4, 0.82, 0.12), 0.24, base, "ffb6c4", 0.22)
			k.at(Vector3(0.0, 0.35, 0.52), Vector3(PI / 2.0 + 0.1, 0.0, 0.0)); k.paint("dcdfe4", 0.0, 0.5).lathe(PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.12, 0.1), Vector2(0.05, 0.2), Vector2(0.0, 0.22)]), 11); k.pop()
			k.paint("ff6f8c", 0.0, 0.2).ball(Vector3(0.0, 0.33, 0.74), Vector3.ONE * 0.05, 9, 6); _whiskers(k, 0.36); _eyes(k, 0.17, 0.54, 0.095, 0.4, "9b9fa8")
			k.paint("fffdf6", 0.0, 0.2).rbox(Vector3(0.09, 0.08, 0.02), Vector3(0.0, 0.22, 0.62), 0.008, 1)
		"cow":
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(s * 0.48, 0.6, 0.14), Vector3(0.0, 0.0, -s * 0.35)); k.paint(base if s < 0.0 else "26221f", 0.0, 0.5).ball(Vector3(s * 0.06, 0.0, 0.0), Vector3(0.17, 0.08, 0.05), 10, 6); k.paint("ffb8c0", 0.0, 0.6).ball(Vector3(s * 0.07, -0.005, 0.03), Vector3(0.11, 0.05, 0.03), 9, 5); k.pop()
				k.paint("e8d9b8", 0.0, 0.35); KkBase.limb(k, [Vector3(s * 0.19, 0.79, 0.16), Vector3(s * 0.27, 0.92, 0.16), Vector3(s * 0.23, 1.04, 0.18)], [0.055, 0.04, 0.012], 3, 7)
			_mark(k, 0.2, 0.58, 0.17, 0.19, "26221f", 0.02); _mark(k, -0.3, 0.72, 0.1, 0.09, "26221f", 0.02)
			k.paint("ffb8c0", 0.0, 0.4).ball(Vector3(0.0, 0.29, 0.53), Vector3(0.25, 0.15, 0.15), 14, 8)
			for s: float in [-1.0, 1.0]: k.paint("b86a78", 0.0, 0.5).ball(Vector3(s * 0.1, 0.33, 0.67), Vector3(0.028, 0.02, 0.012), 7, 4)
			k.paint("8a4552", 0.0, 0.5).tube(PackedVector3Array([Vector3(-0.12, 0.24, 0.66), Vector3(0.0, 0.215, 0.685), Vector3(0.12, 0.24, 0.66)]), 0.011, 5); _eyes(k, 0.18, 0.55, 0.095, 0.5, "d9d0c4")
		"chick":
			for j in 3: k.at(Vector3(-0.05 + 0.05 * j, 0.82, 0.18), Vector3(-0.2, 0.0, 0.45 - 0.45 * j)); k.paint("ffc81e", 0.0, 0.6).ball(Vector3(0.0, 0.09, 0.0), Vector3(0.035, 0.12, 0.03), 7, 5); k.pop()
			k.at(Vector3(0.0, 0.42, 0.56), Vector3(PI / 2.0 - 0.12, 0.0, 0.0), Vector3(1.0, 1.0, 0.62)); k.paint("ff8a1e", 0.0, 0.3).lathe(PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.09, 0.1), Vector2(0.03, 0.2), Vector2(0.0, 0.22)]), 10); k.pop()
			k.at(Vector3(0.0, 0.35, 0.56), Vector3(PI / 2.0 + 0.2, 0.0, 0.0), Vector3(1.0, 1.0, 0.45)); k.paint("e8701a", 0.0, 0.35).lathe(PackedVector2Array([Vector2(0.1, 0.0), Vector2(0.06, 0.09), Vector2(0.0, 0.15)]), 9); k.pop()
			for s: float in [-1.0, 1.0]: _mark(k, s * 0.29, 0.38, 0.065, 0.05, "ff9e4a")
			_eyes(k, 0.18, 0.55, 0.1, 0.6, "e8b51e")
