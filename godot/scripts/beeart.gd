class_name BeeArt
extends RefCounted
## The drone bees of 4-2 (수컷벌 드론) as the owner's pictures draw them (1.29.0): archers in a great helm (a gold cross on its
## face, an eye slit with sleepy eyes, breathing holes, rivets), furred yellow and black, white gloves, a longbow, a leather
## strap and a quiver of arrows on the back, four veined wings and a sting; furred as their pictures are (the art shader's
## cloth). Shapes are ArtKit's, kept once built; each bee's moving parts are nodes of their own (Bees poses them).
## (Their queen was drawn here too, as a flat cartoon with a dark outline, until 1.102.0: she is QueenArt's now.)

static var _mesh := {}
static var _tex := {}

## a mesh built once by `make` and kept under `key`
static func built(key: String, make: Callable) -> ArrayMesh:
	if not _mesh.has(key): var k := ArtKit.new(); make.call(k); _mesh[key] = k.mesh()
	return _mesh[key]

static func _mi(parent: Node3D, mesh: Mesh, mat: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat; mi.position = at; mi.set_meta("body", true); parent.add_child(mi); return mi   # (body: a hit's flash shows on it)

## a frame on a surface: at p, its +z out along n, its +y as near up as can be
static func _face(k: ArtKit, p: Vector3, n: Vector3) -> void: k.toward(p, -n.normalized())

## a band of a lathe outline: the outline f(u) -> (radius, height) from u0 to u1 in n steps, bottom up
static func _band(k: ArtKit, f: Callable, u0: float, u1: float, n := 5, sides := 22) -> void:
	var p := PackedVector2Array()
	for i in n + 1: p.push_back(f.call(lerpf(u0, u1, float(i) / n)))
	k.lathe(p, sides)

## a unit limb along -z (scaled to its length where it is used)
static func limb_mesh(key: String, r: float, c: Color, pat := 0) -> ArrayMesh:
	return built(key, func(k: ArtKit) -> void:
		k.paint(c, 0.0, 0.85, pat); k.tube(PackedVector3Array([Vector3.ZERO, Vector3(0.0, 0.0, -1.0)]), r, 10, false))

# ---------------- the wings ----------------
## a wing's picture, its root at the left: clear, with golden veins in cells
static func wing_tex() -> ImageTexture:
	if _tex.has("wd"): return _tex.wd
	var w := 256; var h := 128; var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(Color(0, 0, 0, 0))
	Gfx.fellipse(img, 130, 64, 124, 58, 0.0, Color(0.86, 0.74, 0.46, 0.7))
	Gfx.fellipse(img, 130, 64, 121, 55, 0.0, Color(0.93, 0.96, 1.0, 0.1))
	var vein := Color(0.88, 0.76, 0.5, 0.62)   # (veins from the root out, crossed into cells)
	for r in [[Vector2(10, 64), Vector2(250, 52)], [Vector2(10, 64), Vector2(232, 24)], [Vector2(10, 64), Vector2(236, 92)], [Vector2(10, 64), Vector2(160, 112)], [Vector2(10, 64), Vector2(150, 14)]]: Gfx.fline(img, r[0], r[1], vein, 2.0)
	for q in [[Vector2(70, 40), Vector2(80, 88)], [Vector2(118, 26), Vector2(126, 104)], [Vector2(166, 22), Vector2(176, 100)], [Vector2(210, 30), Vector2(214, 84)], [Vector2(96, 58), Vector2(150, 38)], [Vector2(140, 74), Vector2(200, 92)]]: Gfx.fline(img, q[0], q[1], vein, 1.6)
	img.generate_mipmaps(); _tex.wd = ImageTexture.create_from_image(img)
	return _tex.wd

static func wing_mat() -> Material:
	if not _tex.has("md"):
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = wing_tex()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.disable_fog = true
		_tex.md = Gfx.see_through(m)
	return _tex.md

## four wings on pivots at the back: [{g, sx, base (its rest turn), up}]; size: the big pair's length
static func wings(parent: Node3D, roots: Array, size: float) -> Array:
	var out := []; var mat := wing_mat()
	for q in roots:   # [root, side, length, tilt up, sweep back]
		var s: float = q[1]; var L: float = float(q[2]) * size; var g := Node3D.new(); g.position = q[0]; g.rotation_order = EULER_ORDER_YXZ; parent.add_child(g)
		var mi := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(L, L * 0.46); mi.mesh = qm; mi.material_override = mat
		mi.position = Vector3(s * L * 0.47, 0.0, 0.0); mi.scale = Vector3(s, 1.0, 1.0); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(mi)
		var base := Vector3(0.0, s * float(q[4]), s * float(q[3])); g.rotation = base
		out.push_back({"g": g, "sx": s, "base": base})
	return out

## the wings beating: k how fast (0 still), t the clock, amp how far they sweep
static func beat(W: Array, t: float, rate: float, amp := 0.38) -> void:
	for w in W:
		var b: Vector3 = w.base; var s: float = w.sx
		(w.g as Node3D).rotation = Vector3(b.x, b.y + s * sin(t * rate) * amp, b.z + s * sin(t * rate + 1.2) * amp * 0.35)

## lays an arm from its shoulder to the hand at h (in the body's frame), the elbow bent toward pole; the glove's fist
## along `fist` (its palm's up as near up as can be)
static func lay_arm(A: Dictionary, h: Vector3, pole: Vector3, fist: Vector3) -> void:
	var s: Vector3 = A.sh; var a: float = A.len[0]; var b: float = A.len[1]
	var d := h - s; var L := clampf(d.length(), absf(a - b) + 0.01, a + b - 0.005); var dir := d.normalized() if d.length() > 0.0001 else Vector3.DOWN
	var along := (a * a - b * b + L * L) / (2.0 * L); var hh := sqrt(maxf(0.0, a * a - along * along))
	var pp := pole - dir * pole.dot(dir)
	if pp.length() < 0.001: pp = Vector3.DOWN - dir * dir.y
	var e := s + dir * along + pp.normalized() * hh; var w := s + dir * L
	RaceArt.stretch(A.up, s, e); RaceArt.stretch(A.fore, e, w); (A.elbow as Node3D).position = e
	var z := -fist.normalized(); var x := Vector3.UP.cross(z)
	if x.length() < 0.001: x = Vector3.RIGHT
	x = x.normalized(); (A.hand as Node3D).transform = Transform3D(Basis(x, z.cross(x), z), w)

# ---------------- the drone bee ----------------
const D_YEL := Color("e9ac12"); const D_BLACK := Color("171513"); const D_STEEL := Color("c3c7cb"); const D_GOLD := Color("c79b2c")
const D_LEATHER := Color("6f4526"); const D_WOOD := Color("845530"); const D_FEATHER := Color("d8d4cc"); const D_GLOVE := Color("efefec")
const D_HELM := Vector3(0.0, 0.5, 0.1)
const D_ABD := Vector3(0.0, -0.42, -0.6)
const D_SH := [Vector3(-0.21, 0.1, 0.07), Vector3(0.21, 0.1, 0.07)]
const D_ARM := [0.26, 0.26]
## the bow in its own frame: the grip at the origin, its tips, the string's rest
const BOW_TOP := Vector3(0.0, 0.7, -0.14); const BOW_BOT := Vector3(0.0, -0.7, -0.14)

static func art() -> ShaderMaterial:
	if not _tex.has("art"): _tex.art = RaceArt.mat(false)
	return _tex.art

## the drone's body: thorax, the fur at its neck, the waist's rings, the striped abdomen, the sting, the strap, the quiver
static func _d_body(k: ArtKit) -> void:
	k.paint(D_BLACK, 0.25, 0.3); k.ball(Vector3.ZERO, Vector3(0.26, 0.29, 0.25), 20, 14)
	k.paint(D_YEL, 0.0, 0.95, ArtKit.CLOTH); k.ball(Vector3(0.0, 0.25, 0.08), Vector3(0.18, 0.09, 0.17), 16, 8)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.2, 0.1, 0.07), Vector3.ONE * 0.075, 12, 8)
	var ax := Vector3(0.0, -0.45, -0.89).normalized()
	for q in [[0.3, 0.17], [0.37, 0.155]]:
		k.paint(D_YEL, 0.1, 0.45); k.toward(ax * float(q[0]) + Vector3(0.0, -0.05, 0.0), ax); k.at(Vector3.ZERO, Vector3(PI / 2.0, 0.0, 0.0)); k.torus(float(q[1]), 0.05, 20, 8); k.pop(); k.pop()
	# the abdomen: along ax, bands from its tail up: black, yellow, black, yellow, black, yellow; the sting at its tail
	k.toward(D_ABD, -ax); k.at(Vector3.ZERO, Vector3(-PI / 2.0, 0.0, 0.0))
	var f := func(u: float) -> Vector2: return Vector2(0.36 * pow(sin(PI * (0.08 + 0.84 * u)), 0.8), -0.52 + 1.04 * u)
	var bands := [0.0, 0.2, 0.38, 0.56, 0.74, 0.88, 1.0]
	for i in 6: k.paint(D_BLACK if i % 2 == 0 else D_YEL, 0.0, 0.95, ArtKit.CLOTH); _band(k, f, bands[i], bands[i + 1], 5, 22)
	k.paint(D_BLACK, 0.3, 0.25); k.lathe(PackedVector2Array([Vector2(0.0, -0.86), Vector2(0.05, -0.62), Vector2(0.09, -0.54), Vector2(0.092, -0.52)]), 12)
	k.pop(); k.pop()
	# the strap over its right shoulder to its left hip, a buckle on its chest; the quiver on its back with arrows in it
	k.paint(D_LEATHER, 0.0, 0.7, ArtKit.LEATHER); k.at(Vector3(0.0, 0.02, 0.0), Vector3(0.0, 0.0, -0.72), Vector3(1.0, 1.0, 0.98)); k.torus(0.285, 0.024, 26, 6); k.pop()
	k.paint(D_GOLD, 1.0, 0.35, ArtKit.WORN); k.at(Vector3(0.05, 0.05, 0.255), Vector3(0.0, 0.0, -0.72)); k.rbox(Vector3(0.07, 0.05, 0.02), Vector3.ZERO, 0.004); k.pop()
	var q0 := Vector3(0.12, -0.2, -0.27); var q1 := Vector3(-0.12, 0.36, -0.31); var qd := (q1 - q0).normalized()
	k.paint(D_LEATHER, 0.0, 0.72, ArtKit.LEATHER); k.toward(q0, -qd); k.at(Vector3.ZERO, Vector3(PI / 2.0, 0.0, 0.0))
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.08, 0.3), Vector2(0.085, (q1 - q0).length())]), 14)
	k.paint(D_LEATHER.darkened(0.3), 0.0, 0.7, ArtKit.LEATHER); k.at(Vector3(0.0, (q1 - q0).length(), 0.0)); k.torus(0.083, 0.012, 14, 5); k.pop()
	for j in 6:   # arrows standing out of it
		var o := Vector3(cos(j * 2.4) * 0.04, (q1 - q0).length() - 0.12, sin(j * 2.4) * 0.04); var tilt := Vector3(cos(j * 2.4) * 0.12, 1.0, sin(j * 2.4) * 0.12).normalized()
		k.toward(o, -tilt); _arrow(k, false); k.pop()
	k.pop(); k.pop()

## the great helm: steel, a flat top with rivets round it, the eye slit with sleepy eyes in it, breathing holes, a gold cross
static func _d_helm(k: ArtKit) -> void:
	k.at(D_HELM, Vector3(0.12, 0.0, 0.0))
	k.paint(D_STEEL, 0.9, 0.3)
	k.lathe(PackedVector2Array([Vector2(0.268, -0.24), Vector2(0.272, -0.1), Vector2(0.268, 0.1), Vector2(0.256, 0.2), Vector2(0.246, 0.235)]), 28)
	k.lathe(PackedVector2Array([Vector2(0.246, 0.235), Vector2(0.17, 0.24), Vector2(0.0, 0.242)]), 28)
	k.paint(D_BLACK.lightened(0.05), 0.2, 0.6); k.lathe(PackedVector2Array([Vector2(0.0, -0.225), Vector2(0.262, -0.235)]), 28)
	k.paint(D_STEEL.darkened(0.12), 0.9, 0.35)
	for i in 12: var a := TAU * i / 12.0; k.dome(Vector3(sin(a) * 0.25, 0.215, cos(a) * 0.25), Vector3(sin(a), 0.4, cos(a)), 0.011, -1.0, 6)
	# the slit, dark, and the eyes in it: whites with black pupils under heavy lids
	k.paint(Color("0c0b0a"), 0.0, 0.8); k.lathe(PackedVector2Array([Vector2(0.274, 0.0), Vector2(0.274, 0.055)]), 28, deg_to_rad(40.0), deg_to_rad(140.0))
	for s: float in [-1.0, 1.0]:
		var a := deg_to_rad(90.0 - s * 21.0); var p := Vector3(cos(a) * 0.262, 0.024, sin(a) * 0.262)
		k.paint(Color("f4f2ec"), 0.0, 0.4); k.ball(p, Vector3(0.034, 0.024, 0.02), 10, 6)
		k.paint(Color("0b0a09"), 0.0, 0.3); k.ball(p + Vector3(-s * 0.004, -0.004, 0.016), Vector3(0.013, 0.013, 0.008), 8, 5)
		k.paint(D_STEEL.darkened(0.2), 0.8, 0.4); k.ball(p + Vector3(0.0, 0.017, 0.004), Vector3(0.038, 0.014, 0.024), 10, 5)
	# breathing holes on either side of the cross, below the slit
	k.paint(Color("141312"), 0.0, 0.8)
	for row in 4:
		for col in 4:
			for s: float in [-1.0, 1.0]:
				var a := deg_to_rad(90.0 + s * (13.0 + col * 9.0 + (row % 2) * 4.5)); var y := -0.05 - row * 0.042
				k.dome(Vector3(cos(a) * 0.271, y, sin(a) * 0.271), Vector3(cos(a), 0.0, sin(a)), 0.009, 0.004, 6)
	# the gold cross: a bar down its face and one along the top of the slit, their ends flared
	k.paint(D_GOLD, 1.0, 0.32, ArtKit.WORN)
	k.lathe(PackedVector2Array([Vector2(0.279, 0.058), Vector2(0.279, 0.092)]), 28, deg_to_rad(36.0), deg_to_rad(144.0))
	k.at(Vector3(0.0, -0.01, 0.276)); k.rbox(Vector3(0.05, 0.42, 0.016), Vector3.ZERO, 0.005)
	for y: float in [0.2, -0.22]: k.at(Vector3(0.0, y, 0.004), Vector3.ZERO, Vector3(1.0, 1.0, 0.35)); k.gem(0.042, 0.03, 0.03, 4, PI / 4.0); k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		var a := deg_to_rad(90.0 + s * 54.0); var n := Vector3(cos(a), 0.0, sin(a))
		_face(k, n * 0.279 + Vector3(0.0, 0.075, 0.0), n); k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.35)); k.gem(0.03, 0.03, 0.03, 4, PI / 4.0); k.pop(); k.pop()
	# the feelers out of its top, furred and curling
	k.paint(D_BLACK, 0.0, 0.95, ArtKit.CLOTH)
	for s: float in [-1.0, 1.0]:
		var pts := [Vector3(s * 0.08, 0.235, 0.02), Vector3(s * 0.1, 0.36, 0.0), Vector3(s * 0.12, 0.47, -0.01)]
		var c := Vector3(s * 0.17, 0.48, -0.02)
		for j in 8: var th := deg_to_rad(170.0 - j * 40.0); var r := lerpf(0.055, 0.02, j / 7.0); pts.push_back(c + Vector3(s * cos(th) * r, sin(th) * r, 0.0))
		var path := ArtKit.spline(pts, 3); var rad := PackedFloat32Array()
		for i in path.size(): rad.push_back(lerpf(0.02, 0.013, float(i) / (path.size() - 1)))
		k.tube(path, rad, 6, true)
	k.pop()

## an arrow along +z (its head forward): a wooden shaft, a steel head, three grey vanes, a nock; built where k stands
static func _arrow(k: ArtKit, big: bool) -> void:
	var sc := 1.25 if big else 1.0
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * sc), Vector3.ZERO))
	k.paint(D_WOOD.lightened(0.15), 0.0, 0.7, ArtKit.WOOD); k.tube(PackedVector3Array([Vector3(0, 0, -0.42), Vector3(0, 0, 0.33)]), 0.009, 6, true)
	k.paint(Color("9aa0a6"), 0.9, 0.3); k.at(Vector3(0.0, 0.0, 0.34), Vector3(PI / 2.0, 0.0, 0.0), Vector3(1.0, 1.0, 0.3)); k.gem(0.03, 0.12, 0.015, 4, PI / 4.0); k.pop()
	k.paint(D_FEATHER, 0.0, 0.9, ArtKit.CLOTH)
	for j in 3:
		var a := TAU * j / 3.0; k.at(Vector3.ZERO, Vector3(0.0, 0.0, a))
		k.at(Vector3(0.0, 0.009, -0.34), Vector3(0.0, PI / 2.0, 0.0)); k.extrude(PackedVector2Array([Vector2(-0.075, 0.0), Vector2(0.06, 0.0), Vector2(0.075, 0.03), Vector2(-0.05, 0.035)]), 0.003); k.pop()
		k.pop()
	k.paint(Color("2a2420"), 0.0, 0.6); k.ball(Vector3(0.0, 0.0, -0.425), Vector3.ONE * 0.012, 6, 4)
	k.pop()

static func arrow_mesh() -> ArrayMesh: return built("d_arrow", _arrow_big)
static func _arrow_big(k: ArtKit) -> void: _arrow(k, true)
static func _arrow_small(k: ArtKit) -> void: _arrow(k, false)
static func _d_elbow(k: ArtKit) -> void: k.paint(D_YEL, 0.0, 0.95, ArtKit.CLOTH); k.ball(Vector3.ZERO, Vector3.ONE * 0.048, 10, 6)

## the longbow in its own frame (grip at the origin, its belly toward -z): limbs of wood tapering to the tips, a leather grip
static func _d_bow(k: ArtKit) -> void:
	for s: float in [1.0, -1.0]:
		var pts := [Vector3(0.0, 0.0, 0.0), Vector3(0.0, s * 0.24, -0.025), Vector3(0.0, s * 0.48, -0.09), Vector3(0.0, s * 0.64, -0.15), Vector3(0.0, s * 0.7, -0.14)]
		var path := ArtKit.spline(pts, 4); var rad := PackedFloat32Array()
		for i in path.size(): rad.push_back(lerpf(0.03, 0.012, float(i) / (path.size() - 1)))
		k.paint(D_WOOD, 0.0, 0.6, ArtKit.WOOD); k.tube(path, rad, 8, true)
		k.paint(D_WOOD.darkened(0.3), 0.0, 0.6); k.ball(Vector3(0.0, s * 0.7, -0.14), Vector3.ONE * 0.016, 6, 4)
	k.paint(D_LEATHER.darkened(0.15), 0.0, 0.75, ArtKit.LEATHER); k.tube(PackedVector3Array([Vector3(0, -0.08, 0.0), Vector3(0, 0.08, 0.0)]), 0.036, 10, true)

## builds a drone bee under root: {head, arms (left with the bow, right drawing), bow, string (two sticks), nock (the arrow
## on the string), wings}
static func drone(root: Node3D) -> Dictionary:
	var A := art(); var body := Node3D.new(); body.rotation_order = EULER_ORDER_YXZ; root.add_child(body)
	_mi(body, built("d_body", _d_body), A); _mi(body, built("d_helm", _d_helm), A)
	var arms := []
	for i in 2:
		arms.push_back({"up": _mi(body, limb_mesh("d_arm", 0.046, D_YEL, ArtKit.CLOTH), A), "fore": _mi(body, limb_mesh("d_arm", 0.046, D_YEL, ArtKit.CLOTH), A),
			"elbow": _mi(body, built("d_elbow", _d_elbow), A), "hand": _mi(body, built("d_glove", _d_glove), A), "sh": D_SH[i], "len": D_ARM})
	var bow := Node3D.new(); body.add_child(bow); _mi(bow, built("d_bow", _d_bow), A)
	var sm := RaceArt.stick_mesh("d_string", 0.0045, Color("e8e4da"), 0, 0.0)
	var s1 := _mi(bow, sm, A); var s2 := _mi(bow, sm, A)
	var nock := Node3D.new(); body.add_child(nock); _mi(nock, built("d_arrow1", _arrow_small), A)
	var W := wings(body, [[Vector3(-0.08, 0.2, -0.14), -1.0, 1.0, 0.5, 0.75], [Vector3(0.08, 0.2, -0.14), 1.0, 1.0, 0.5, 0.75],
		[Vector3(-0.08, 0.1, -0.2), -1.0, 0.76, 0.15, 0.95], [Vector3(0.08, 0.1, -0.2), 1.0, 0.76, 0.15, 0.95]], 0.82)
	return {"body": body, "arms": arms, "bow": bow, "strings": [s1, s2], "nock": nock, "wings": W}

## the drone's glove: puffy white, its wrist at the origin, the fist along -z
static func _d_glove(k: ArtKit) -> void:
	var r := 0.075
	k.paint(D_GLOVE, 0.0, 0.85, ArtKit.CLOTH)
	k.ball(Vector3(0.0, 0.0, -r * 1.05), Vector3(r * 1.0, r * 0.9, r * 0.95), 14, 10)
	for j in 3: k.ball(Vector3((j - 1) * r * 0.55, -r * 0.35, -r * 1.75), Vector3(r * 0.32, r * 0.42, r * 0.36), 8, 6)
	k.ball(Vector3(r * 0.62, r * 0.5, -r * 1.25), Vector3(r * 0.36, r * 0.3, r * 0.48), 8, 6)
	k.at(Vector3(0.0, 0.0, -r * 0.1), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(r * 0.66, r * 0.3, 16, 6); k.pop()

## the string from the bow's top tip to the nock point n and down to its bottom tip (n in the bow's frame)
static func string_to(D: Dictionary, n: Vector3) -> void:
	RaceArt.stretch(D.strings[0], BOW_TOP, n); RaceArt.stretch(D.strings[1], n, BOW_BOT)
