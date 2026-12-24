class_name SaucerArt
extends RefCounted
## The kitchen's washing-up saucers (1.101.0): a dinner plate, its pattern on its rim above and below (you see it from below),
## a ring of coloured lights round its foot, a clear mug upside down on it for a dome, and in the mug a pea from elsewhere
## at its stick. Ten plates, ten pilots. The saucer's own middle is its foot's

const N := 10
const NAMES := ["빨간 물방울", "파란 체크", "들국화", "물고기", "무지개", "딸기", "별밤", "청화", "하트", "수박"]
## each: its plate, the pattern's two colours, its mug's lip and handle, its pilot's eyes and what it wears
const LOOKS := [
	{"id": "dots", "base": "fbf8f1", "a": "e0352c", "b": "e0352c", "mug": "e0352c", "eyes": 2, "hat": "ant"}, {"id": "check", "base": "f6fbff", "a": "2f6fd0", "b": "86b4ee", "mug": "2f6fd0", "eyes": 1, "hat": "leaf"},
	{"id": "daisy", "base": "8fcf8a", "a": "ffffff", "b": "ffc928", "mug": "ffc928", "eyes": 3, "hat": "ant"}, {"id": "fish", "base": "fff6e2", "a": "2b7fb8", "b": "f08a3c", "mug": "2b7fb8", "eyes": 2, "hat": "cap"},
	{"id": "rings", "base": "ffffff", "a": "e8483a", "b": "3f8fe0", "mug": "ff8a1e", "eyes": 1, "hat": "ant"}, {"id": "berry", "base": "ffd9e2", "a": "e2364a", "b": "4fa04a", "mug": "4fa04a", "eyes": 2, "hat": "leaf"},
	{"id": "stars", "base": "1f2f6b", "a": "ffd84a", "b": "ffffff", "mug": "ffd84a", "eyes": 3, "hat": "cap"}, {"id": "willow", "base": "fdfdfb", "a": "26489c", "b": "26489c", "mug": "26489c", "eyes": 1, "hat": "ant"},
	{"id": "hearts", "base": "ff9dbb", "a": "ffffff", "b": "e0315a", "mug": "e0315a", "eyes": 2, "hat": "ant"}, {"id": "melon", "base": "e9404a", "a": "26221f", "b": "3f9a45", "mug": "3f9a45", "eyes": 2, "hat": "leaf"}]
const PLATE_R := 1.5
const DOME := Vector3(0.0, 0.44, 0.0)   # where the mug stands on it
const PILOT := Vector3(0.0, 0.5, -0.04)

static func key(i: int) -> String: return "kk_saucer_" + str(LOOKS[posmod(i, N)].id)

# ---------------- the plate ----------------
## a place on the plate's rim: r out at angle a, on its upper face or its under one: [the place, the way out of it]
static func _on(a: float, r: float, up: bool) -> Array:
	var u := (r - 0.9) / 0.4; var y := (0.5 + 0.183 * u) if up else (0.4 + 0.2 * u); var n := Vector3(-0.42, 0.91, 0.0) if up else Vector3(0.447, -0.894, 0.0)
	var b := Basis(Vector3.UP, -a); return [b * Vector3(r, y, 0.0), (b * n).normalized()]
## a thin painted shape there, its up out along the rim
static func _put(k: ArtKit, a: float, r: float, up: bool, poly: PackedVector2Array, col, spin := 0.0) -> void:
	var q := _on(a, r, up); var out := Basis(Vector3.UP, -a) * Vector3.RIGHT; k.toward((q[0] as Vector3) + (q[1] as Vector3) * 0.002, -(q[1] as Vector3), out)
	if spin != 0.0: k.at(Vector3.ZERO, Vector3(0.0, 0.0, spin))
	k.paint(col, 0.0, 0.16).extrude(poly, 0.012, 0.0, 1, true, false)
	if spin != 0.0: k.pop()
	k.pop()
static func _dot(k: ArtKit, a: float, r: float, up: bool, rx: float, ry: float, col) -> void: var q := _on(a, r, up); k.toward(q[0], -(q[1] as Vector3), Basis(Vector3.UP, -a) * Vector3.RIGHT); k.paint(col, 0.0, 0.16).ball(Vector3.ZERO, Vector3(rx, ry, 0.01), 12, 3); k.pop()
static func star(r0: float, r1: float, n := 5) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n * 2: var a := PI * 0.5 + PI * i / n; out.push_back(Vector2(cos(a), sin(a)) * (r0 if i % 2 == 0 else r1))
	return out
static func heart(s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 18: var a := TAU * i / 18.0; out.push_back(Vector2(-0.8 * pow(sin(a), 3.0), 0.65 * cos(a) - 0.25 * cos(2.0 * a) - 0.1 * cos(3.0 * a)) * s)
	return out
static func plate(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; var id: String = L.id; var ca: String = L.a; var cb: String = L.b
	k.paint(L.base, 0.0, 0.14).lathe(PackedVector2Array([Vector2(0.0, 0.3), Vector2(0.5, 0.3), Vector2(0.53, 0.23), Vector2(0.6, 0.23), Vector2(0.64, 0.31), Vector2(0.9, 0.4), Vector2(1.3, 0.6), Vector2(1.47, 0.7), Vector2(1.5, 0.745), Vector2(1.46, 0.765), Vector2(1.3, 0.683), Vector2(0.9, 0.5), Vector2(0.72, 0.45), Vector2(0.0, 0.45)]), 44)
	k.paint("e8a01e" if id in ["willow", "stars"] else (cb if id != "rings" else "8a4fc0"), 0.5 if id in ["willow", "stars"] else 0.0, 0.2); k.at(Vector3(0.0, 0.738, 0.0)); k.torus(1.482, 0.024, 44, 6); k.pop()   # (its edge's band)
	for up: bool in [true, false]:
		match id:
			"dots":
				for j in 12: _dot(k, TAU * j / 12.0, 1.24, up, 0.1, 0.1, ca); _dot(k, TAU * (j + 0.5) / 12.0, 0.98, up, 0.065, 0.065, ca)
			"check":
				for j in 24:
					for q in 3: if (j + q) % 2 == 0: _put(k, TAU * j / 24.0, 0.94 + 0.15 * q, up, PackedVector2Array([Vector2(-0.12 - 0.02 * q, -0.07), Vector2(0.12 + 0.02 * q, -0.07), Vector2(0.13 + 0.02 * q, 0.07), Vector2(-0.13 - 0.02 * q, 0.07)]), ca if q == 1 else cb)
			"daisy":
				for j in 8:
					var a := TAU * j / 8.0; var q := _on(a, 1.12, up); k.toward(q[0], -(q[1] as Vector3), Basis(Vector3.UP, -a) * Vector3.RIGHT)
					for f in 7: var b := TAU * f / 7.0; k.at(Vector3(cos(b) * 0.095, sin(b) * 0.095, 0.0), Vector3(0.0, 0.0, b)); k.paint(ca, 0.0, 0.16).ball(Vector3.ZERO, Vector3(0.08, 0.042, 0.01), 8, 3); k.pop()
					k.paint(cb, 0.0, 0.16).ball(Vector3.ZERO, Vector3(0.052, 0.052, 0.018), 9, 4); k.pop()
			"fish":
				for j in 7:
					var a := TAU * j / 7.0; var q := _on(a, 1.12, up); var c: String = ca if j % 2 == 0 else cb; k.toward(q[0], -(q[1] as Vector3), Basis(Vector3.UP, -a) * Vector3.RIGHT)
					k.paint(c, 0.0, 0.16).ball(Vector3(0.03, 0.0, 0.0), Vector3(0.17, 0.09, 0.011), 14, 3); k.at(Vector3(-0.17, 0.0, 0.0)); k.extrude(PackedVector2Array([Vector2(0.05, 0.0), Vector2(-0.09, 0.09), Vector2(-0.06, 0.0), Vector2(-0.09, -0.09)]), 0.012, 0.0, 1, true, false); k.pop()
					k.paint("ffffff", 0.0, 0.16).ball(Vector3(0.12, 0.02, 0.006), Vector3(0.026, 0.026, 0.01), 8, 3); k.paint(c, 0.0, 0.3).ball(Vector3(0.126, 0.02, 0.012), Vector3(0.012, 0.012, 0.007), 6, 3); k.paint("ffffff", 0.0, 0.16).ball(Vector3(0.0, 0.0, 0.007), Vector3(0.012, 0.06, 0.008), 6, 3); k.pop()
			"rings":
				var cs := ["e8483a", "ff9a2e", "ffd83a", "4fb850", "3f8fe0", "8a4fc0"]
				for j in 6: var r := 0.93 + 0.085 * j; k.paint(cs[5 - j], 0.0, 0.16); k.at(Vector3(0.0, (_on(0.0, r, up)[0] as Vector3).y, 0.0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0)); k.torus(r, 0.034, 40, 5); k.pop()
			"berry":
				for j in 8:
					var a := TAU * j / 8.0; _put(k, a, 1.11, up, PackedVector2Array([Vector2(0.0, -0.13), Vector2(0.075, -0.05), Vector2(0.105, 0.05), Vector2(0.06, 0.105), Vector2(0.0, 0.09), Vector2(-0.06, 0.105), Vector2(-0.105, 0.05), Vector2(-0.075, -0.05)]), ca)
					var q := _on(a, 1.11, up); k.toward(q[0], -(q[1] as Vector3), Basis(Vector3.UP, -a) * Vector3.RIGHT)
					k.at(Vector3(0.0, 0.1, 0.006)); k.paint(cb, 0.0, 0.2).extrude(star(0.085, 0.035), 0.014, 0.0, 1, true, false); k.pop()
					for s in 5: k.paint("ffe28a", 0.0, 0.3).ball(Vector3([-0.045, 0.045, 0.0, -0.025, 0.028][s], [0.03, 0.03, -0.005, -0.055, -0.055][s], 0.01), Vector3(0.008, 0.012, 0.006), 5, 3)
					k.pop()
			"stars":
				for j in 9: _put(k, TAU * j / 9.0, 1.18, up, star(0.14, 0.06), ca, 0.2 * j); _put(k, TAU * (j + 0.5) / 9.0, 0.97, up, star(0.06, 0.025), cb)
				for j in 22: _dot(k, TAU * j / 22.0 + 0.1, 1.02 + 0.3 * absf(sin(j * 2.3)), up, 0.013, 0.013, "ffffff")
			"willow":
				for j in 6:
					var a := TAU * j / 6.0; var q := _on(a, 1.12, up); k.toward(q[0], -(q[1] as Vector3), Basis(Vector3.UP, -a) * Vector3.RIGHT); k.paint(ca, 0.0, 0.16)
					for s: float in [-1.0, 1.0]:
						var pts := PackedVector3Array()
						for m in 12: var u := m / 11.0; var b := u * 4.4; pts.push_back(Vector3(s * (0.05 + (0.26 - 0.2 * u) * sin(b * 0.62 + 0.2)), -0.12 + 0.2 * u + 0.05 * cos(b), 0.0))
						k.tube(pts, 0.013, 4)
						for m in 3: k.at(Vector3(s * (0.1 + 0.075 * m), 0.11 - 0.06 * m, 0.0), Vector3(0.0, 0.0, -s * 0.7)); k.ball(Vector3.ZERO, Vector3(0.018, 0.05, 0.01), 7, 3); k.pop()
					for f in 5: var b := TAU * f / 5.0; k.ball(Vector3(cos(b) * 0.04, -0.02 + sin(b) * 0.04, 0.0), Vector3(0.03, 0.03, 0.012), 7, 3)
					k.pop()
				for r: float in [0.93, 1.31]: k.paint(ca, 0.0, 0.16); k.at(Vector3(0.0, (_on(0.0, r, up)[0] as Vector3).y, 0.0), Vector3.ZERO, Vector3(1.0, 0.5, 1.0)); k.torus(r, 0.014, 40, 4); k.pop()
			"hearts":
				for j in 10: _put(k, TAU * j / 10.0, 1.13, up, heart(0.15 if j % 2 == 0 else 0.1), ca if j % 2 == 0 else cb)
			"melon":
				k.paint("fdf6e6", 0.0, 0.16); k.at(Vector3(0.0, (_on(0.0, 1.27, up)[0] as Vector3).y, 0.0), Vector3.ZERO, Vector3(1.0, 0.35, 1.0)); k.torus(1.27, 0.05, 40, 5); k.pop()
				k.paint(cb, 0.0, 0.16); k.at(Vector3(0.0, (_on(0.0, 1.385, up)[0] as Vector3).y, 0.0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0)); k.torus(1.385, 0.075, 40, 5); k.pop()
				for j in 14: _dot(k, TAU * j / 14.0, 1.12 - 0.14 * (j % 2), up, 0.022, 0.042, ca)
## what turns under it: the lights round its foot and the light it lifts things with (a sink strainer)
static func lamps(k: ArtKit) -> void:
	for j in 10:
		var a := TAU * j / 10.0; var p := Vector3(cos(a) * 0.76, 0.345, sin(a) * 0.76)
		k.paint(["ff5a4a", "ffd23c", "5ae07a", "58b8ff", "ff8ad0"][j % 5], 0.0, 0.3, ArtKit.PLAIN, 1 + j % 5, 1.0).ball(p, Vector3(0.075, 0.05, 0.075), 10, 6)
	k.paint("c6ccd6", 0.85, 0.25); k.at(Vector3(0.0, 0.29, 0.0), Vector3(PI, 0.0, 0.0)); k.lathe(PackedVector2Array([Vector2(0.44, 0.0), Vector2(0.4, 0.05), Vector2(0.3, 0.07), Vector2(0.0, 0.07)]), 20); k.pop()
	for j in 7: var a := TAU * j / 6.0; k.paint("bff4ff", 0.0, 0.3, ArtKit.PLAIN, 6, 1.0).ball(Vector3(cos(a) * (0.2 if j < 6 else 0.0), 0.222, sin(a) * (0.2 if j < 6 else 0.0)), Vector3(0.06, 0.02, 0.06), 9, 4)
static var _lamp_m: ShaderMaterial = null
static func lamp_mat() -> ShaderMaterial:
	if _lamp_m == null: _lamp_m = RaceArt.mat(false, {1: [Color("ff3a28"), 1.3], 2: [Color("ffc01e"), 1.3], 3: [Color("30d858"), 1.2], 4: [Color("2f9cff"), 1.4], 5: [Color("ff5ab8"), 1.3], 6: [Color("7feaff"), 1.6]})
	return _lamp_m

# ---------------- the mug ----------------
## what of the mug is not clear: its lip's band down on the plate, its handle, a band of its colour near its foot (its top now)
static func mug(k: ArtKit, i: int) -> void:
	var c: String = LOOKS[i].mug
	k.paint(c, 0.0, 0.2); k.at(Vector3(0.0, 0.03, 0.0)); k.torus(0.62, 0.035, 26, 7); k.pop()
	KkBase.limb(k, [Vector3(0.58, 0.72, 0.0), Vector3(0.8, 0.76, 0.0), Vector3(0.95, 0.5, 0.0), Vector3(0.84, 0.22, 0.0), Vector3(0.6, 0.2, 0.0)], [0.06, 0.055, 0.05, 0.055, 0.06], 4, 9)
	k.paint("ffffff", 0.0, 0.2); k.at(Vector3(0.0, 0.985, 0.0)); k.torus(0.44, 0.025, 24, 6); k.pop()
static func dome(k: ArtKit) -> void:
	k.paint("ffffff", 0.0, 0.05).lathe(PackedVector2Array([Vector2(0.625, 0.02), Vector2(0.62, 0.3), Vector2(0.6, 0.7), Vector2(0.57, 0.88), Vector2(0.5, 0.97), Vector2(0.38, 1.0), Vector2(0.0, 1.0)]), 26)
static var _dome_m: ShaderMaterial = null
static func dome_mat() -> ShaderMaterial:
	if _dome_m == null: _dome_m = RaceArt.glass(Color(0.84, 0.95, 1.0, 0.17))
	return _dome_m

# ---------------- its pilot ----------------
static func pilot(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; var g: String = ["78c442", "8fd04a", "6db83c", "84cc52"][i % 4]
	# half its pod for a seat, its stick
	k.at(Vector3(0.0, 0.12, -0.1), Vector3(0.35, 0.0, 0.0), Vector3(1.0, 1.0, 1.0)); k.paint("3f7f2c", 0.0, 0.4).lathe(PackedVector2Array([Vector2(0.0, -0.1), Vector2(0.24, -0.08), Vector2(0.36, 0.04), Vector2(0.39, 0.2), Vector2(0.36, 0.2), Vector2(0.32, 0.06), Vector2(0.0, -0.02)]), 18); k.pop()
	k.paint("3a3f48", 0.4, 0.4).tube(PackedVector3Array([Vector3(0.0, 0.0, 0.32), Vector3(0.0, 0.2, 0.36)]), 0.022, 6); k.paint("e8352c", 0.0, 0.2).ball(Vector3(0.0, 0.23, 0.365), Vector3.ONE * 0.052, 9, 6)
	k.paint(g, 0.0, 0.3).ball(Vector3(0.0, 0.43, -0.02), Vector3(0.33, 0.31, 0.3), 20, 13)
	for s: float in [-1.0, 1.0]: k.paint(g, 0.0, 0.35); KkBase.limb(k, [Vector3(s * 0.27, 0.34, 0.08), Vector3(s * 0.26, 0.22, 0.26), Vector3(s * 0.05, 0.22, 0.35)], [0.04, 0.034, 0.042], 3, 7)
	var c := Vector3(0.0, 0.43, -0.02); var r := Vector3(0.33, 0.31, 0.3)
	match int(L.eyes):
		1: KkBase.toon_eye(k, c + Vector3(0.0, 0.07, r.z * 0.93), Vector3(0.0, 0.15, 1.0).normalized(), 0.15, Vector2(0.0, -0.12), 0.45, Color(g).darkened(0.3), 0.0)
		2: for s: float in [-1.0, 1.0]: KkBase.toon_eye(k, c + Vector3(s * 0.12, 0.08, r.z * 0.88), Vector3(s * 0.35, 0.15, 1.0).normalized(), 0.1, Vector2(-s * 0.1, -0.12), 0.5, Color(g).darkened(0.3), s)
		3:
			for s: float in [-1.0, 1.0]: KkBase.toon_eye(k, c + Vector3(s * 0.15, 0.02, r.z * 0.86), Vector3(s * 0.45, 0.0, 1.0).normalized(), 0.08, Vector2(-s * 0.1, -0.12), 0.5, Color(g).darkened(0.3), s)
			KkBase.toon_eye(k, c + Vector3(0.0, 0.17, r.z * 0.78), Vector3(0.0, 0.5, 1.0).normalized(), 0.09, Vector2(0.0, -0.12), 0.35, Color(g).darkened(0.3), 0.0)
	k.paint("2c4a14", 0.0, 0.5).tube(PackedVector3Array([Vector3(-0.1, 0.29, 0.235), Vector3(-0.03, 0.305, 0.262), Vector3(0.03, 0.305, 0.262), Vector3(0.1, 0.28, 0.235)]), 0.012, 5)
	match str(L.hat):
		"ant":
			for s: float in [-1.0, 1.0]: k.paint(g, 0.0, 0.35); KkBase.limb(k, [c + Vector3(s * 0.1, 0.28, 0.0), c + Vector3(s * 0.15, 0.38, 0.03), c + Vector3(s * 0.2, 0.42, 0.06)], [0.016, 0.013, 0.012], 3, 5); k.paint(L.mug, 0.0, 0.2).ball(c + Vector3(s * 0.205, 0.43, 0.065), Vector3.ONE * 0.042, 8, 6)
		"leaf":
			k.paint("4f9a34", 0.0, 0.4); KkBase.limb(k, [c + Vector3(0.0, 0.29, 0.0), c + Vector3(0.02, 0.4, -0.02)], [0.02, 0.012], 2, 5)
			for s: float in [-1.0, 1.0]: k.at(c + Vector3(s * 0.09, 0.4, 0.0), Vector3(0.0, 0.0, s * 0.35)); k.paint("5fb040", 0.0, 0.4).ball(Vector3.ZERO, Vector3(0.11, 0.022, 0.055), 9, 4); k.pop()
		"cap":
			k.at(c + Vector3(0.0, 0.2, 0.0)); k.paint(L.mug, 0.0, 0.35).lathe(PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.23, 0.07), Vector2(0.16, 0.15), Vector2(0.0, 0.19)]), 16); k.paint(Color(str(L.mug)).darkened(0.25), 0.0, 0.4).ball(Vector3(0.0, 0.01, 0.19), Vector3(0.17, 0.016, 0.12), 12, 4); k.paint("ffffff", 0.0, 0.3).ball(Vector3(0.0, 0.19, 0.0), Vector3.ONE * 0.03, 7, 5); k.pop()

# ---------------- the light it lifts with ----------------
## a cone of light a metre deep, down from its foot: 0.34 wide there, 1 at its end (stretched to where it reaches)
static var _beam: ArrayMesh = null
static func beam_mesh() -> ArrayMesh:
	if _beam != null: return _beam
	var vs := PackedVector3Array(); var cs := PackedColorArray(); var ix := PackedInt32Array(); var n := 28
	for i in n + 1:
		var a := TAU * i / n; var q := Vector3(cos(a), 0.0, sin(a)); vs.push_back(q * 0.34); cs.push_back(Color(0.5, 0.95, 1.0, 0.62)); vs.push_back(q * 0.72 + Vector3(0.0, -0.55, 0.0)); cs.push_back(Color(0.45, 0.9, 1.0, 0.3)); vs.push_back(q + Vector3(0.0, -1.0, 0.0)); cs.push_back(Color(0.4, 0.85, 1.0, 0.1))
	for i in n:
		for j in 2: var o := i * 3 + j; ix.append_array(PackedInt32Array([o, o + 1, o + 3, o + 1, o + 4, o + 3]))
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = vs; A[Mesh.ARRAY_COLOR] = cs; A[Mesh.ARRAY_INDEX] = ix
	_beam = ArrayMesh.new(); _beam.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return _beam
static var _beam_m: Material = null
static func beam_mat() -> Material:
	if _beam_m == null:
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true; m.albedo_color = Color(0.55, 0.9, 1.0, 0.55); _beam_m = m   # (light added as light on either renderer: Gfx.see_through took its colour from it on the computer's)
	return _beam_m
static func hoop(k: ArtKit) -> void: k.paint("c8fbff", 0.0, 0.4, ArtKit.PLAIN, 6, 1.0).torus(1.0, 0.03, 30, 5)
