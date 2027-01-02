class_name MiteArt
extends RefCounted
## 응애, 4-3's boss (1.39.0), drawn after the owner's three pictures: its giant robot (a dome of rusted bronze bristling with
## spikes, two clusters of three red eyes, fangs, eight thick armoured legs, cables hanging under it); the saucer it flies once the robot is gone (white over a yellow band over violet, a glass dome with the mite at its
## wheel, short wings with cones, round lit portholes, jets behind); the mite itself (a fluffy brown body, big glossy eyes, pink
## cheeks, a wide smile, small dark arms and legs) with its faces; its robot young; the spikes it shoots, and its star bullets.
## Shapes are ArtKit's in RaceArt's art material (worn bronze, hammered iron, cloth for its fur), each made once and kept.

# ---- the giant robot's measures (metres, over the ground under its middle) ----
const BODY_Y := 4.8                         # the shell's rim over the ground, standing
const SHELL_R := 5.25                       # the shell's half-width (its half-length 0.82 of it)
const SHELL_Z := 0.82
const L1 := 5.4                             # a leg's upper part (hip to knee) ...
const L2 := 6.4                             # ... and its lower part (knee to the claw's point)
const REACH := 9.4                          # how far out from its middle its feet stand
## its eight legs: the hip's angle from straight ahead (+ to its right), and how far out (x REACH) the foot stands
const LEGS := [[0.5, 0.92], [1.08, 1.0], [1.68, 1.0], [2.3, 0.94], [-0.5, 0.92], [-1.08, 1.0], [-1.68, 1.0], [-2.3, 0.94]]
## the back's spikes (the missiles it shoots): [angle round from ahead, how far up the dome (0 rim .. 1 top)]
const SPIKES := [[2.6, 0.18], [-2.6, 0.18], [1.95, 0.2], [-1.95, 0.2], [1.25, 0.24], [-1.25, 0.24], [PI, 0.3], [2.25, 0.5], [-2.25, 0.5], [1.5, 0.52], [-1.5, 0.52],
	[2.85, 0.72], [-2.85, 0.72], [0.0, 0.86]]

const BRONZE := Color("9a5d2b"); const DARK := Color("5a361a"); const RUST := Color("7c3c1c"); const IRON := Color("3c3936"); const STEEL := Color("8e8a84")
const EYE := Color("ff2a14"); const FANG := Color("c8c0b0"); const CABLE := Color("161618")
## the saucer's white, its yellow band and its lavender collar, as dark as paint in full lamplight is: any lighter and the hall's
## warm lamps burnt them out, and from 높음 up the whole hull glowed (1.107.0, the owner's: "비행접시 흰 몸통도 번지지 않게 고쳐").
## The white a little blue, so that it is white in that warm light; darker (9a9998) it looked grey. (abacaf till 1.121.0: the light on
## whoever moves in the hall is stronger and whiter since, so its paint is that much darker, and it looks as it did)
const HULL := Color("a3a4a7"); const BAND := Color("dda722"); const COLLAR := Color("8d72c4")

## the dome's outline (radius, height over the rim) from its rim to its top
const DOME := [[5.25, 0.0], [5.15, 0.55], [4.75, 1.25], [4.05, 1.95], [3.05, 2.5], [1.9, 2.85], [0.7, 3.02], [0.0, 3.05]]

static var _mats := {}
## the robot's material: worn bronze and hammered iron in the place's light; its eyes and the spikes' points glow in group 1
static func robot_mat() -> ShaderMaterial:
	if not _mats.has("robot"):
		var m := RaceArt.mat(false, {1: [EYE, 1.6]}); m.set_shader_parameter("pscale", 0.85); m.set_shader_parameter("far", 90.0); m.set_shader_parameter("env_k", 0.5); m.set_shader_parameter("lift", 4.4)   # (its lift 1.121.0: in the hall's softer light its dark legs went into the stairs behind them; from afar more of the sky on their iron lifts them off)
		_mats.robot = m
	return _mats.robot
## the saucer's: glossy paint; its portholes glow (group 0), its jets' mouths in group 2
static func saucer_mat() -> ShaderMaterial:
	if not _mats.has("saucer"):
		var m := RaceArt.mat(false, {2: [Color("7ff0ff"), 1.2]}); m.set_shader_parameter("pscale", 2.0); m.set_shader_parameter("far", 70.0); m.set_shader_parameter("env_k", 0.45)
		_mats.saucer = m
	return _mats.saucer
## the mite's: fur (cloth's pattern, fine), its eyes glossy
static func fur_mat() -> ShaderMaterial:
	if not _mats.has("fur"):
		var m := RaceArt.mat(false); m.set_shader_parameter("pscale", 9.0); m.set_shader_parameter("far", 40.0); m.set_shader_parameter("env_k", 0.6); m.set_shader_parameter("amb_k", 0.25)
		_mats.fur = m
	return _mats.fur
static func glass_mat() -> ShaderMaterial:
	if not _mats.has("glass"): _mats.glass = RaceArt.glass(Color(0.78, 0.92, 1.0, 0.1))
	return _mats.glass
## the glow of the jets and the stars: added light
static func _add_mat(key: String, c: Color, tex: Texture2D = null, vcol := false) -> Material:
	if not _mats.has(key):
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = c; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		if tex != null: m.albedo_texture = tex
		if vcol: m.vertex_color_use_as_albedo = true
		_mats[key] = Gfx.see_through(m)
	return _mats[key]

static func _mesh(key: String, make: Callable, detail := 1.0) -> ArrayMesh: return RaceArt.built("mite_" + key, make, detail)
static func _piece(parent: Node3D, key: String, make: Callable, m: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = _mesh(key, make); mi.material_override = m; mi.position = at; mi.set_meta("body", true); parent.add_child(mi)
	return mi

## a point on the dome: round from ahead by a (to its right), u of the way up (0 rim .. 1 top), in the body's frame (its rim at y 0)
static func dome_at(a: float, u: float) -> Vector3:
	var i := clampi(int(floor(u * (DOME.size() - 1))), 0, DOME.size() - 2); var f: float = u * (DOME.size() - 1) - i
	var r := lerpf(DOME[i][0], DOME[i + 1][0], f); var y := lerpf(DOME[i][1], DOME[i + 1][1], f)
	return Vector3(sin(a) * r, y, cos(a) * r * SHELL_Z)
## the dome's outward way there
static func dome_n(a: float, u: float) -> Vector3:
	var p := dome_at(a, u); return Vector3(p.x, (p.y + 1.6) * 1.4, p.z / (SHELL_Z * SHELL_Z)).normalized()

# ================= the giant robot =================
## the body: the dome (its rim at y 0 here: the node stands at BODY_Y), armour ridges, the belly, the face with its six eyes and fangs,
## the hips, the cables under it. Eyes in glow group 1
static func _body(k: ArtKit) -> void:
	var prof := PackedVector2Array(); for q in DOME: prof.push_back(Vector2(q[0], q[1]))
	k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, SHELL_Z))
	k.paint(BRONZE, 0.7, 0.52, ArtKit.WORN); k.lathe(prof, 40)
	for q in [[0.18, 0.16], [0.42, 0.14], [0.66, 0.12]]:   # ridges across the dome, darker
		var p := dome_at(0.0, q[0]); k.paint(DARK, 0.75, 0.45, ArtKit.WORN); k.at(Vector3(0, p.y, 0)); k.torus(Vector2(p.x, p.z / SHELL_Z).length(), q[1], 40, 8); k.pop()
	k.paint(DARK, 0.75, 0.48, ArtKit.WORN); k.at(Vector3(0, -0.05, 0)); k.torus(SHELL_R + 0.02, 0.2, 40, 8); k.pop()   # the rim's lip
	var belly := PackedVector2Array([Vector2(0.0, -1.35), Vector2(1.8, -1.32), Vector2(3.3, -1.12), Vector2(4.5, -0.68), Vector2(5.1, -0.25), Vector2(5.24, 0.0)])
	k.paint(IRON, 0.65, 0.55, ArtKit.IRON); k.lathe(belly, 36)
	k.pop()
	# a spine down the middle of the back, rivets in rows, rust in patches
	var sp := PackedVector3Array()   # (from low on its back, over the top, to over its face)
	for i in 11: var u2 := 0.22 + 0.78 * (1.0 - absf(float(i) - 5.0) / 5.0); var p2 := dome_at(PI if i < 5 else 0.0, u2); sp.push_back(p2 + Vector3(0, 0.12, 0))
	k.paint(DARK, 0.75, 0.45, ArtKit.WORN); k.tube(sp, 0.22, 8)
	for ring in [[0.3, 22], [0.55, 16]]:
		for i in int(ring[1]):
			var a := TAU * float(i) / int(ring[1]); var p3 := dome_at(a, float(ring[0])); k.paint(STEEL, 0.85, 0.35); k.dome(p3, dome_n(a, float(ring[0])), 0.1, 0.06, 6)
	for q in [[0.8, 0.35, 0.9], [-1.9, 0.5, 0.8], [2.4, 0.62, 0.7], [-0.6, 0.7, 0.6], [1.6, 0.1, 0.8]]:
		var p4 := dome_at(q[0], q[1]); k.paint(RUST, 0.4, 0.85, ArtKit.WORN); k.dome(p4, dome_n(q[0], q[1]), q[2], 0.05, 10)
	# the face under the front of the dome: a broad plate, two clusters of three red eyes in dark sockets, the fangs and the palps
	k.paint(DARK, 0.7, 0.5, ArtKit.WORN); k.ball(FACE_C, FACE_R, 22, 10)
	for sx: float in [-1.0, 1.0]:
		for e in [[1.05, -0.2, 0.36], [1.62, -0.6, 0.3], [0.98, -0.87, 0.28]]:
			var c := Vector3(sx * e[0], e[1], face_z(e[0], e[1]) - float(e[2]) * 0.3)
			k.paint(Color("0d0b0a"), 0.3, 0.6); k.ball(c - Vector3(0, 0, float(e[2]) * 0.75), Vector3.ONE * (float(e[2]) + 0.07), 12, 6)   # (its socket: well behind the eye's face)
			k.paint(EYE, 0.1, 0.25, ArtKit.PLAIN, 1, 1.0); k.ball(c, Vector3.ONE * float(e[2]), 16, 10)
		var fang := ArtKit.bezier(Vector3(sx * 0.62, -1.4, SHELL_R * SHELL_Z + 0.2), Vector3(sx * 0.75, -2.3, SHELL_R * SHELL_Z + 0.9), Vector3(sx * 0.5, -3.0, SHELL_R * SHELL_Z + 1.2), Vector3(sx * 0.22, -3.35, SHELL_R * SHELL_Z + 0.85), 10)
		k.paint(FANG, 0.8, 0.32, ArtKit.IRON); k.tube(fang, [0.34, 0.33, 0.3, 0.27, 0.24, 0.2, 0.16, 0.12, 0.08, 0.05, 0.02], 10)
		var palp := ArtKit.bezier(Vector3(sx * 1.6, -1.1, SHELL_R * SHELL_Z - 0.2), Vector3(sx * 2.1, -1.6, SHELL_R * SHELL_Z + 0.4), Vector3(sx * 2.0, -2.3, SHELL_R * SHELL_Z + 0.7), Vector3(sx * 1.75, -2.7, SHELL_R * SHELL_Z + 0.95), 8)
		k.paint(IRON, 0.7, 0.5, ArtKit.IRON); k.tube(palp, [0.26, 0.25, 0.24, 0.22, 0.2, 0.18, 0.15, 0.12, 0.09], 8)
	# the hips: a big ball joint and a bronze collar where each leg comes out under the rim
	for L in LEGS:
		var h := hip(float(L[0]))
		k.paint(IRON, 0.7, 0.45, ArtKit.IRON); k.ball(h, Vector3.ONE * 0.78, 14, 8)
		k.paint(BRONZE, 0.7, 0.5, ArtKit.WORN); k.dome(h, (h - Vector3(0, -0.8, 0)).normalized(), 0.95, 0.45, 10)
	# cables hanging under the belly, sagging between two points, two hanging loose
	for q in [[-2.6, 1.6, -1.2, -2.1, 1.3], [1.9, 2.0, 2.9, -1.0, 1.5], [-0.6, -2.4, 1.4, -2.9, 1.1], [-3.4, -0.6, -2.2, 2.2, 1.7]]:
		var a2 := Vector3(q[0], -1.2, q[1]); var b2 := Vector3(q[2], -1.2, q[3]); var mid := (a2 + b2) * 0.5 - Vector3(0, q[4], 0)
		k.paint(CABLE, 0.3, 0.7); k.tube(ArtKit.bezier(a2, a2.lerp(mid, 0.7), b2.lerp(mid, 0.7), b2, 14), 0.1, 6)
	for q in [[0.9, 1.2, 2.4], [-1.8, -1.0, 2.9]]:
		var a3 := Vector3(q[0], -1.25, q[1]); k.paint(CABLE, 0.3, 0.7); k.tube(ArtKit.bezier(a3, a3 + Vector3(0.2, -1.0, 0.1), a3 + Vector3(0.5, -1.8, -0.2), a3 + Vector3(0.6, -q[2], 0.1), 10), 0.09, 6)
		k.paint(STEEL, 0.9, 0.3); k.at(a3 + Vector3(0.6, -q[2] - 0.15, 0.1)); k.cyl(0.16, 0.12, 0.3, 8); k.pop()
	# the belly's hatch, where its young drop out
	k.paint(Color("231f1c"), 0.6, 0.5, ArtKit.IRON); k.at(Vector3(0, -1.36, -0.6), Vector3(PI, 0, 0)); k.cyl(1.05, 1.0, 0.08, 20); k.pop()
	k.paint(Color("ffb02a"), 0.0, 0.5, ArtKit.PLAIN, 0, 0.6); k.at(Vector3(0, -1.4, -0.6)); k.torus(1.05, 0.05, 24, 5); k.pop()

## the face plate under the front of the dome (an egg: its middle and half-sizes), and how far forward its face is at (x, y)
const FACE_C := Vector3(0, -0.55, 3.7)
const FACE_R := Vector3(2.3, 1.25, 1.35)
static func face_z(x: float, y: float) -> float:
	var q := 1.0 - pow(x / FACE_R.x, 2.0) - pow((y - FACE_C.y) / FACE_R.y, 2.0)
	return FACE_C.z + FACE_R.z * sqrt(maxf(q, 0.0))
## where hip `a` is on the body (its rim at y 0)
static func hip(a: float) -> Vector3: return Vector3(sin(a) * SHELL_R * 0.84, -0.85, cos(a) * SHELL_R * SHELL_Z * 0.84)

## a back spike (the missile it shoots): a bronze collar, an iron shaft, its point glowing red (group 1); up its +y, 2.2 m
static func _spike(k: ArtKit) -> void:
	k.paint(BRONZE, 0.7, 0.5, ArtKit.WORN); k.torus(0.46, 0.12, 14, 6)
	k.paint(IRON, 0.75, 0.42, ArtKit.IRON); k.lathe(PackedVector2Array([Vector2(0.44, 0.0), Vector2(0.4, 0.3), Vector2(0.3, 0.9), Vector2(0.18, 1.5), Vector2(0.1, 1.8)]), 12)
	k.paint(EYE, 0.1, 0.3, ArtKit.PLAIN, 1, 0.85); k.lathe(PackedVector2Array([Vector2(0.1, 1.8), Vector2(0.05, 2.05), Vector2(0.0, 2.2)]), 12)

## a leg's upper part, out along -z from its hip: armoured, a bronze plate along its top, a piston under it
static func _upper(k: ArtKit) -> void:
	k.paint(IRON, 0.7, 0.45, ArtKit.IRON); k.tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.15, -L1 * 0.5), Vector3(0, 0, -L1)]), [0.66, 0.6, 0.48], 12)
	k.paint(BRONZE, 0.7, 0.5, ArtKit.WORN)
	for i in 3: k.rbox(Vector3(0.95, 0.28, 1.3), Vector3(0, 0.6, -0.9 - i * 1.5), 0.08)
	k.paint(STEEL, 0.9, 0.25); k.tube(PackedVector3Array([Vector3(0, -0.55, -0.4), Vector3(0, -0.6, -L1 * 0.75)]), 0.13, 8)
	k.paint(DARK, 0.7, 0.5, ArtKit.WORN); k.at(Vector3(0, 0, -L1 * 0.5)); k.at(Vector3.ZERO, Vector3(PI / 2, 0, 0)); k.torus(0.66, 0.1, 16, 5); k.pop(); k.pop()
## its lower part, out along -z from the knee to the claw's point, tapering; bronze bands
static func _lower(k: ArtKit) -> void:
	k.paint(IRON, 0.7, 0.45, ArtKit.IRON); k.tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.0, -L2 * 0.45), Vector3(0, 0, -L2 + 1.0)]), [0.5, 0.38, 0.22], 12)
	k.paint(BRONZE, 0.7, 0.5, ArtKit.WORN)
	for z: float in [-1.0, -2.6, -4.0]: k.at(Vector3(0, 0, z), Vector3(PI / 2, 0, 0)); k.torus(lerpf(0.5, 0.24, -z / L2) + 0.03, 0.09, 14, 5); k.pop()
	k.paint(STEEL, 0.85, 0.3, ArtKit.IRON); k.tube(PackedVector3Array([Vector3(0, 0, -L2 + 1.05), Vector3(0, -0.1, -L2 + 0.4), Vector3(0, -0.05, -L2)]), [0.24, 0.13, 0.02], 10)
## the knee: a ball joint
static func _knee(k: ArtKit) -> void:
	k.paint(IRON, 0.7, 0.45, ArtKit.IRON); k.ball(Vector3.ZERO, Vector3.ONE * 0.7, 14, 8)
	k.paint(BRONZE, 0.7, 0.5, ArtKit.WORN); k.dome(Vector3.ZERO, Vector3.UP, 0.78, 0.5, 10)

## the robot: {g: the body's node (BODY_Y up, tilted), legs: [{up, low, knee}], spikes: [{n, a, u}]}
static func robot(parent: Node3D) -> Dictionary:
	var m := robot_mat(); var R := {}
	var body := Node3D.new(); body.name = "MiteBody"; body.position.y = BODY_Y; parent.add_child(body); R.body = body
	_piece(body, "body", _body, m)
	R.spikes = []
	for q in SPIKES:
		var a: float = q[0]; var u: float = q[1]; var p := dome_at(a, u); var n := (dome_n(a, u) + Vector3(0, 0.6, 0)).normalized()
		var s := _piece(body, "spike", _spike, m); s.transform = Transform3D(_up_to(n), p - n * 0.1)
		R.spikes.push_back({"n": s, "at": p, "dir": n, "out": true, "grow": 1.0})
	R.legs = []
	for L in LEGS:
		var up := _piece(parent, "upper", _upper, m); var low := _piece(parent, "lower", _lower, m); var kn := _piece(parent, "knee", _knee, m)
		R.legs.push_back({"up": up, "low": low, "knee": kn, "a": float(L[0]), "reach": float(L[1]) * REACH, "foot": Vector3.ZERO, "from": Vector3.ZERO, "to": Vector3.ZERO, "t": -1.0, "set": false})
	return R

## a basis whose +y is along n
static func _up_to(n: Vector3) -> Basis:
	var x := n.cross(Vector3.FORWARD if absf(n.z) < 0.95 else Vector3.RIGHT).normalized(); return Basis(x, n, x.cross(n).normalized())

# ================= its young =================
## a robot mite the size of a dog: a little dome of the same bronze, three and three red eyes, fangs; its eight legs are its own nodes
static func _baby_body(k: ArtKit) -> void:
	var prof := PackedVector2Array(); for q in DOME: prof.push_back(Vector2(q[0], q[1]) * 0.105)
	k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1.25, SHELL_Z)); k.paint(BRONZE, 0.7, 0.5, ArtKit.WORN); k.lathe(prof, 16)
	k.paint(IRON, 0.65, 0.55, ArtKit.IRON); k.lathe(PackedVector2Array([Vector2(0.0, -0.13), Vector2(0.35, -0.12), Vector2(0.55, 0.0)]), 16); k.pop()
	for i in 3: var a := float(i) * 2.1 + 0.4; k.paint(IRON, 0.8, 0.4); k.dome(Vector3(sin(a) * 0.32, 0.22, cos(a) * 0.26), Vector3(sin(a) * 0.4, 1.0, cos(a) * 0.4).normalized(), 0.06, 0.16, 6)
	for sx: float in [-1.0, 1.0]:
		for e in [[0.12, 0.04], [0.2, -0.03], [0.11, -0.07]]: k.paint(EYE, 0.1, 0.3, ArtKit.PLAIN, 1, 1.0); k.ball(Vector3(sx * e[0], e[1], 0.46), Vector3.ONE * 0.045, 8, 5)
		k.paint(FANG, 0.8, 0.35); k.tube(ArtKit.bezier(Vector3(sx * 0.07, -0.08, 0.45), Vector3(sx * 0.09, -0.18, 0.55), Vector3(sx * 0.05, -0.26, 0.58), Vector3(sx * 0.02, -0.28, 0.52), 6), [0.04, 0.035, 0.03, 0.022, 0.014, 0.008, 0.003], 6)
static func _baby_leg(k: ArtKit) -> void:   # out along +x from its hip, up and then down to the floor
	k.paint(IRON, 0.7, 0.45, ArtKit.IRON); k.tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0.28, 0.2, 0), Vector3(0.55, 0.05, 0), Vector3(0.7, -0.42, 0)]), [0.06, 0.05, 0.04, 0.015], 6)
static func baby(parent: Node3D) -> Dictionary:
	var m := robot_mat(); var B := {}
	var body := Node3D.new(); body.position.y = 0.42; parent.add_child(body); B.body = body
	_piece(body, "baby", _baby_body, m); B.legs = []
	for i in 8:
		var side := 1.0 if i < 4 else -1.0; var j := i % 4; var a := (-0.75 + j * 0.5) * side
		var lg := Node3D.new(); lg.position = Vector3(side * 0.3, 0.0, 0.2 - j * 0.14); lg.rotation.y = a if side > 0 else PI + a; body.add_child(lg)
		_piece(lg, "baby_leg", _baby_leg, m); B.legs.push_back(lg)
	return B

# ================= the saucer =================
## white over a yellow band over violet; round portholes lit warm (group 0); a lavender collar where the glass dome sits; wings
## with cones; three jets behind (their mouths in group 2); a console and a wheel inside the dome; facing +z
static func _saucer(k: ArtKit) -> void:
	k.paint(Color("8b5cd6"), 0.35, 0.3); k.lathe(PackedVector2Array([Vector2(0.0, -0.95), Vector2(0.95, -0.92), Vector2(1.9, -0.78), Vector2(2.65, -0.5), Vector2(3.18, -0.18)]), 40)
	k.paint(BAND, 0.3, 0.28); k.lathe(PackedVector2Array([Vector2(3.18, -0.18), Vector2(3.38, -0.05), Vector2(3.4, 0.08), Vector2(3.26, 0.2)]), 40)
	k.paint(HULL, 0.25, 0.25); k.lathe(PackedVector2Array([Vector2(3.26, 0.2), Vector2(2.75, 0.38), Vector2(2.15, 0.5), Vector2(1.78, 0.56), Vector2(0.0, 0.57)]), 40)
	k.paint(COLLAR, 0.4, 0.3); k.at(Vector3(0, 0.58, 0)); k.torus(1.74, 0.1, 40, 8); k.pop()
	k.paint(Color("6a3fb8"), 0.35, 0.35); k.at(Vector3(0, -0.95, 0), Vector3(PI, 0, 0)); k.cyl(0.85, 0.55, 0.35, 24); k.pop()
	k.paint(Color("7ff0ff"), 0.0, 0.4, ArtKit.PLAIN, 0, 0.8); k.at(Vector3(0, -1.0, 0)); k.torus(0.72, 0.06, 24, 5); k.pop()
	for i in 12:   # the portholes round the yellow band
		var a := TAU * (float(i) + 0.5) / 12.0; var d := Vector3(sin(a), 0, cos(a)); var c := d * 3.38 + Vector3(0, 0.05, 0)
		k.toward(c, d); k.at(Vector3.ZERO, Vector3(-PI / 2, 0, 0)); k.paint(Color("3b2a6a"), 0.5, 0.4); k.torus(0.17, 0.04, 14, 5)
		k.paint(Color("fff1a8") if i % 2 else Color("9ff6ff"), 0.0, 0.4, ArtKit.PLAIN, 0, 1.0); k.cyl(0.15, 0.15, 0.02, 14); k.pop(); k.pop()
	for sx: float in [-1.0, 1.0]:   # the wings, and a cone on each
		k.paint(HULL, 0.25, 0.25); k.rbox(Vector3(1.6, 0.18, 1.4), Vector3(sx * 3.75, 0.0, -0.35), 0.08)
		k.paint(Color("8b5cd6"), 0.35, 0.3); k.rbox(Vector3(1.62, 0.05, 1.42), Vector3(sx * 3.75, -0.1, -0.35), 0.02)
		k.toward(Vector3(sx * 4.45, 0.12, -0.2), Vector3(0, 0, 1)); k.at(Vector3.ZERO, Vector3(-PI / 2, 0, 0))
		k.paint(HULL, 0.25, 0.25); k.lathe(PackedVector2Array([Vector2(0.28, -0.5), Vector2(0.3, 0.0), Vector2(0.18, 0.55)]), 14)
		k.paint(Color("b48cff"), 0.3, 0.3); k.lathe(PackedVector2Array([Vector2(0.18, 0.55), Vector2(0.08, 0.85), Vector2(0.0, 0.95)]), 14); k.pop(); k.pop()
	for q in [[-1.05, -0.38], [0.0, -0.48], [1.05, -0.38]]:   # the jets behind
		k.toward(Vector3(q[0], q[1], -2.75), Vector3(0, 0, -1)); k.at(Vector3.ZERO, Vector3(-PI / 2, 0, 0))
		k.paint(Color("55585f"), 0.85, 0.35); k.lathe(PackedVector2Array([Vector2(0.3, -0.2), Vector2(0.36, 0.35), Vector2(0.42, 0.7)]), 14, 0.0, TAU, true, false)
		k.paint(Color("7ff0ff"), 0.0, 0.4, ArtKit.PLAIN, 2, 1.0); k.cyl(0.3, 0.3, 0.02, 14); k.pop(); k.pop()
	# inside the dome: a little console with coloured buttons, the wheel on its post
	k.paint(Color("3b2a6a"), 0.4, 0.4); k.rbox(Vector3(1.6, 0.42, 0.5), Vector3(0, 0.78, 0.85), 0.08)
	var cols := [Color("ff4a5a"), Color("4aff8a"), Color("ffd84a"), Color("5ab0ff"), Color("ff8ae0"), Color("ffffff")]
	for i in 6: k.paint(cols[i], 0.0, 0.4, ArtKit.PLAIN, 0, 0.9); k.ball(Vector3(-0.55 + i * 0.22, 1.01, 0.82), Vector3.ONE * 0.06, 8, 5)
	k.paint(Color("6a6f78"), 0.8, 0.3); k.tube(PackedVector3Array([Vector3(0, 0.95, 0.62), Vector3(0, 1.12, 0.45)]), 0.04, 6)
	k.at(Vector3(0, 1.15, 0.42), Vector3(-0.9, 0, 0)); k.paint(Color("5b3fa8"), 0.4, 0.4); k.torus(0.26, 0.04, 20, 6); k.pop()
	k.paint(Color("2a2240"), 0.4, 0.5); k.rbox(Vector3(1.0, 0.18, 0.9), Vector3(0, 0.66, -0.55), 0.06)   # the seat

static func _dome(k: ArtKit) -> void:
	var prof := PackedVector2Array(); for j in 9: var e := PI * 0.5 * float(j) / 8.0; prof.push_back(Vector2(cos(e) * 1.72, 0.58 + sin(e) * 1.5))
	k.paint(Color.WHITE); k.lathe(prof, 32)
static func _flame(k: ArtKit) -> void:   # a jet's flame, out along -z from its mouth
	k.paint(Color.WHITE); k.lathe(PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.22, 0.6), Vector2(0.1, 1.3), Vector2(0.0, 1.8)]), 12)

## the saucer: {g, glass, mite (its own dict, see mite()), jets: [MeshInstance3D], at_wheel}
static func saucer(parent: Node3D) -> Dictionary:
	var S := {}
	var g := Node3D.new(); g.name = "Saucer"; parent.add_child(g); S.g = g
	_piece(g, "saucer", _saucer, saucer_mat())
	S.mite = mite(g, 0.62); (S.mite.g as Node3D).position = Vector3(0, 0.74, -0.45)
	var gl := MeshInstance3D.new(); gl.mesh = _mesh("dome", _dome); gl.material_override = glass_mat(); gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(gl); S.glass = gl
	S.jets = []
	for q in [[-1.05, -0.38], [0.0, -0.48], [1.05, -0.38]]:
		var f := MeshInstance3D.new(); f.mesh = _mesh("flame", _flame); f.material_override = _add_mat("jet", Color(0.5, 0.95, 1.0, 0.85))
		f.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(q[0], q[1], -3.4)); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.scale = Vector3(1, 0.01, 1); f.visible = false; g.add_child(f); S.jets.push_back(f)
	_arm_it(S)
	return S

# ---- its laser rifle in there (1.102.0, the owner's: "응애 2페이즈에서 응애가 레이저라이플을 가지고 쏘게하고"): the one its
# chest holds (LaserArt, 1.54.0), one hand on its grip, the other on the wheel, the barrel out through the dome by a ball joint
# that slides on the glass as it aims ----
const GUN_K := 3.4                          # how big it is in there (2.4 m long: read from across the hall)
const GUN_AT := Vector3(0.5, 1.14, 0.5)     # its grip, in the saucer's frame
const GUN_MITE := Vector3(-0.08, 0.98, 0.06)   # where the mite stands with it (its foot), at the wheel
const WHEEL_HAND := Vector3(-0.22, 1.19, 0.4)  # its other hand, on the wheel
const DOME_C := Vector3(0, 0.58, 0); const DOME_R := Vector3(1.72, 1.5, 1.72)   # the dome's middle and half-sizes (_dome)
const GUN_YAW := 0.6                        # how far it turns to a side in its hand, up and down (rad): the saucer does the rest
const GUN_UP := 0.7; const GUN_DOWN := -0.3
static func _joint(k: ArtKit) -> void:   # the ball joint, its way out along +y: a rubber ball in a collar of the saucer's violet and gold
	k.paint(Color("17151c"), 0.1, 0.55); k.ball(Vector3(0, -0.03, 0), Vector3(0.165, 0.14, 0.165), 24, 12)
	k.paint(Color("8b5cd6"), 0.35, 0.3); k.torus(0.178, 0.038, 28, 8)
	k.paint(Color("ffcf33"), 0.3, 0.28); k.at(Vector3(0, 0.03, 0)); k.torus(0.155, 0.014, 28, 6); k.pop()
static func _arm_it(S: Dictionary) -> void:
	var g: Node3D = S.g; var L := LaserArt.build(); L.name = "Rifle"; g.add_child(L); S.rifle = L
	for nm: String in ["rhand", "rindex", "lhand", "trigger", "bolt", "spent", "case", "cases"]: (L.get_node(nm) as Node3D).visible = false   # (your hands on it, and what is too small to see in there)
	for n in L.find_children("*", "GeometryInstance3D", true, false): (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	S.joint = _piece(g, "joint", _joint, saucer_mat()); hold(S, 0.0, 0.0)
## the rifle as it holds it: turned yaw to its left and pitch up from straight ahead (the saucer's frame), kicked back (kick, 0 to 1)
## by a shot s seconds ago, mag of its 30 lights lit; its hands, and the joint where the barrel goes out through the glass
static func hold(S: Dictionary, yaw: float, pitch: float, kick := 0.0, s := 9.0, mag := 30.0) -> void:
	var L: Node3D = S.rifle; var M: Dictionary = S.mite; var mg: Node3D = M.g
	var b := Basis(Vector3.UP, clampf(yaw, -GUN_YAW, GUN_YAW)) * Basis(Vector3.RIGHT, -clampf(pitch, GUN_DOWN, GUN_UP)) * Basis(Vector3.UP, PI)
	L.transform = Transform3D(b * GUN_K, GUN_AT + b * Vector3(0, 0, 0.1 * kick)); LaserArt.pose(L, -1.0, mag, 30.0, s)
	for nm: String in ["case", "cases"]: (L.get_node(nm) as Node3D).visible = false
	mg.position = GUN_MITE + b * Vector3(0, 0, 0.04 * kick); var inv := mg.transform.affine_inverse()   # (to the mite's own frame)
	MitePal._reach(M.arms[1], MitePal.SHOULDER_R, inv * (L.transform * (LaserArt.G_O + Vector3(0, -0.005, 0))), 2.4); MitePal._reach(M.arms[0], MitePal.SHOULDER_L, inv * WHEEL_HAND)
	var at := on_dome(L.transform * Vector3(0, LaserArt.BORE_Y, 0), -b.z); (S.joint as Node3D).transform = Transform3D(_up_to(((at - DOME_C) / (DOME_R * DOME_R)).normalized()), at)
## where a line from o (inside the dome) along d leaves it
static func on_dome(o: Vector3, d: Vector3) -> Vector3:
	var p := (o - DOME_C) / DOME_R; var q := d / DOME_R; var a := q.dot(q); var h := p.dot(q)
	return o + d * ((-h + sqrt(maxf(0.0, h * h - a * (p.dot(p) - 1.0)))) / a)
## its hands let go (the saucer broken: it begs with them): its arms as mite() makes them
static func let_go(M: Dictionary) -> void:
	for i in 2: (M.arms[i] as Node3D).transform = Transform3D(Basis(Vector3.UP, 0.0 if i == 1 else PI), Vector3(0.52 if i == 1 else -0.52, 0.48, 0.14))

# ================= the mite =================
const FUR := Color("8a5a2c"); const FUR_LIGHT := Color("b07b47"); const LIMB := Color("3a2418")
## its body: a fluffy brown ball, a lighter front, tufts all over; its six little legs under it
static func _fluff(k: ArtKit) -> void:
	_fur(k)
	for i in 6:   # its little legs
		var side := -1.0 if i < 3 else 1.0; var j := i % 3; var z := 0.18 - j * 0.2
		k.paint(LIMB, 0.0, 0.8, ArtKit.SKIN); k.tube(ArtKit.bezier(Vector3(side * 0.3, 0.22, z), Vector3(side * 0.48, 0.18, z), Vector3(side * 0.56, 0.05, z), Vector3(side * 0.6, -0.02, z + 0.04), 6), [0.06, 0.055, 0.05, 0.045, 0.04, 0.04, 0.04], 6)
		k.paint(LIMB, 0.0, 0.8, ArtKit.SKIN); k.ball(Vector3(side * 0.61, -0.02, z + 0.06), Vector3(0.07, 0.04, 0.09), 8, 5)
## ...the ball alone (its legs their own: walking, MitePal 1.85.0)
static func _fur(k: ArtKit) -> void:
	k.paint(FUR, 0.0, 0.95, ArtKit.CLOTH); k.ball(Vector3(0, 0.55, 0), Vector3(0.64, 0.5, 0.54), 26, 14)
	k.paint(FUR_LIGHT, 0.0, 0.95, ArtKit.CLOTH); k.ball(Vector3(0, 0.45, 0.2), Vector3(0.46, 0.34, 0.36), 20, 10)
	var R := World.Rng.new(907)
	for i in 70:   # tufts
		var y := R.rng(-0.6, 1.0); var a := R.rng(0, TAU); var rr := sqrt(maxf(0.0, 1.0 - y * y))
		var d := Vector3(cos(a) * rr, y, sin(a) * rr); var p := Vector3(0, 0.55, 0) + d * Vector3(0.64, 0.5, 0.54) * 0.97
		if d.z > 0.25 and d.y < 0.75: continue   # (none on its face: its eyes, cheeks and mouth show)
		k.paint(FUR if i % 3 else FUR_LIGHT.darkened(0.1), 0.0, 0.95, ArtKit.CLOTH); k.dome(p, d, R.rng(0.08, 0.13), R.rng(0.07, 0.16), 6)
## one of its little legs out from its hip (at the origin) on its right (side 1) or left (-1), as _fluff has them
static func _leg(k: ArtKit, side: float) -> void:
	k.paint(LIMB, 0.0, 0.8, ArtKit.SKIN); k.tube(ArtKit.bezier(Vector3.ZERO, Vector3(side * 0.18, -0.04, 0), Vector3(side * 0.26, -0.17, 0), Vector3(side * 0.3, -0.24, 0.04), 6), [0.06, 0.055, 0.05, 0.045, 0.04, 0.04, 0.04], 6)
	k.paint(LIMB, 0.0, 0.8, ArtKit.SKIN); k.ball(Vector3(side * 0.31, -0.24, 0.06), Vector3(0.07, 0.04, 0.09), 8, 5)
## where each leg's hip is (left three, then right three, front to back): _fluff's legs
static func hip_of(i: int) -> Vector3: return Vector3((-1.0 if i < 3 else 1.0) * 0.3, 0.22, 0.18 - (i % 3) * 0.2)
static func _eye_white(k: ArtKit) -> void: k.paint(Color("ffffff"), 0.0, 0.12); k.ball(Vector3.ZERO, Vector3(0.2, 0.22, 0.12), 16, 10)
static func _pupil(k: ArtKit) -> void:
	k.paint(Color("1b0f0c"), 0.0, 0.08); k.ball(Vector3.ZERO, Vector3(0.14, 0.16, 0.05), 16, 10)
	k.paint(Color("ffffff"), 0.0, 0.1, ArtKit.PLAIN, 0, 1.0); k.ball(Vector3(-0.045, 0.06, 0.045), Vector3.ONE * 0.045, 8, 5); k.ball(Vector3(0.05, -0.05, 0.045), Vector3.ONE * 0.022, 6, 4)
static func _cheek(k: ArtKit) -> void: k.paint(Color("ff8fb0"), 0.0, 0.7, ArtKit.PLAIN, 0, 0.25); k.ball(Vector3.ZERO, Vector3(0.12, 0.075, 0.03), 12, 6)
static func _brow(k: ArtKit) -> void: k.paint(LIMB, 0.0, 0.8); k.rbox(Vector3(0.2, 0.045, 0.04), Vector3.ZERO, 0.02)
static func _smile(k: ArtKit) -> void:   # wide open, a pink tongue in it
	var pts := PackedVector2Array(); for i in 13: var a := PI + PI * float(i) / 12.0; pts.push_back(Vector2(cos(a) * 0.17, sin(a) * 0.12))
	k.paint(Color("6a1622"), 0.0, 0.6); k.extrude(pts, 0.04, 0.01, 1)
	k.paint(Color("ff7a96"), 0.0, 0.6); k.ball(Vector3(0, -0.075, 0.01), Vector3(0.08, 0.035, 0.02), 10, 5)
static func _frown(k: ArtKit) -> void:   # cross: a hard line bent down
	k.paint(Color("3a0c12"), 0.0, 0.6); k.tube(PackedVector3Array([Vector3(-0.13, -0.05, 0), Vector3(-0.06, 0.01, 0), Vector3(0.06, 0.01, 0), Vector3(0.13, -0.05, 0)]), 0.022, 6)
static func _wobble(k: ArtKit) -> void:   # pitiful: a small wavering mouth
	k.paint(Color("3a0c12"), 0.0, 0.6); k.tube(PackedVector3Array([Vector3(-0.09, -0.03, 0), Vector3(-0.045, 0.0, 0), Vector3(0.0, -0.03, 0), Vector3(0.045, 0.0, 0), Vector3(0.09, -0.03, 0)]), 0.016, 6)
static func _tear(k: ArtKit) -> void: k.paint(Color("4fb4ff"), 0.0, 0.05, ArtKit.PLAIN, 0, 0.15); k.ball(Vector3.ZERO, Vector3(0.045, 0.065, 0.03), 8, 5)
static func _arm(k: ArtKit) -> void:   # out along +x from the shoulder, a little round hand at its end
	k.paint(LIMB, 0.0, 0.8, ArtKit.SKIN); k.tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0.14, -0.04, 0), Vector3(0.28, -0.02, 0)]), [0.065, 0.06, 0.055], 6)
	k.paint(LIMB, 0.0, 0.8, ArtKit.SKIN); k.ball(Vector3(0.33, -0.01, 0), Vector3.ONE * 0.075, 10, 6)

## the mite: {g, eyes: [white, pupil] x2, brows: [l, r], mouths: {smile, frown, wobble}, tears: [l, r], arms: [l, r]} at scale s.
## walks: its six legs as their own nodes, to step with (legs: left three then right three, front to back; MitePal, 1.85.0)
static func mite(parent: Node3D, s := 1.0, walks := false) -> Dictionary:
	var m := fur_mat(); var M := {}
	var g := Node3D.new(); g.name = "Mite"; g.scale = Vector3.ONE * s; parent.add_child(g); M.g = g
	M.body = _piece(g, "fur" if walks else "fluff", _fur if walks else _fluff, m); M.legs = []
	if walks:
		for i in 6:
			var side := -1.0 if i < 3 else 1.0
			M.legs.push_back(_piece(g, "leg_r" if side > 0.0 else "leg_l", func(k: ArtKit) -> void: _leg(k, side), m, hip_of(i)))
	M.eyes = []; M.brows = []; M.tears = []; M.arms = []
	for sx: float in [-1.0, 1.0]:
		var w := _piece(g, "eye_white", _eye_white, m, Vector3(sx * 0.21, 0.7, 0.44)); var p := _piece(g, "pupil", _pupil, m, Vector3(sx * 0.21, 0.69, 0.53)); M.eyes.push_back([w, p])
		_piece(g, "cheek", _cheek, m, Vector3(sx * 0.41, 0.52, 0.4)).rotation.y = sx * 0.6
		var b := _piece(g, "brow", _brow, m, Vector3(sx * 0.22, 0.93, 0.34)); b.rotation.x = -0.5; M.brows.push_back(b)
		var t := _piece(g, "tear", _tear, m, Vector3(sx * 0.3, 0.6, 0.5)); t.visible = false; M.tears.push_back(t)
		var arm := Node3D.new(); arm.position = Vector3(sx * 0.52, 0.48, 0.14); arm.rotation.y = 0.0 if sx > 0 else PI; g.add_child(arm); _piece(arm, "arm", _arm, m); M.arms.push_back(arm)
	M.mouths = {"smile": _piece(g, "smile", _smile, m, Vector3(0, 0.47, 0.52)), "frown": _piece(g, "frown", _frown, m, Vector3(0, 0.45, 0.54)), "wobble": _piece(g, "wobble", _wobble, m, Vector3(0, 0.46, 0.54))}
	face(M, "happy")
	return M

## its face: "happy" (the picture's wide smile), "angry" (fighting: brows down, a hard frown), "beg" (pitiful: brows up, a wavering
## mouth, tears, its eyes wide and shining), "cry" (as beg, more tears)
static func face(M: Dictionary, mood: String) -> void:
	M.mood = mood
	for k: String in M.mouths: (M.mouths[k] as Node3D).visible = k == {"happy": "smile", "angry": "frown"}.get(mood, "wobble")
	for i in 2:
		var b: Node3D = M.brows[i]; var sx := -1.0 if i == 0 else 1.0
		b.rotation.z = {"happy": 0.0, "angry": 0.45 * sx, "beg": -0.42 * sx, "cry": -0.5 * sx}.get(mood, 0.0)   # (its inner ends down as it fights, up as it begs: the other way round until 1.102.0)
		b.position.y = {"angry": 0.9, "beg": 0.96, "cry": 0.97}.get(mood, 0.93)
		(M.tears[i] as Node3D).visible = mood == "beg" or mood == "cry"
		var e: Array = M.eyes[i]; var big := 1.15 if (mood == "beg" or mood == "cry") else (0.85 if mood == "angry" else 1.0)
		(e[1] as Node3D).scale = Vector3.ONE * big; (e[0] as Node3D).scale = Vector3(1, 0.8 if mood == "angry" else 1.0, 1)

## a moment of its face moving: tears running, the arms (waving one, begging with both held out in front, cheering with both up,
## or at its sides), and a tremble while it begs or cries
static func move(M: Dictionary, t: float, arms: String) -> void:
	for i in 2:
		var tr: Node3D = M.tears[i]
		if tr.visible: var f := fmod(t * 0.9 + i * 0.4, 1.0); tr.position.y = 0.62 - f * 0.34; tr.scale = Vector3.ONE * (1.0 - f * 0.4)
		var arm: Node3D = M.arms[i]; var right := i == 1; var base := 0.0 if right else PI
		match arms:
			"wave": arm.rotation = Vector3(0, base, (1.1 + 0.45 * sin(t * 12.0)) if right else 0.2)
			"beg": arm.rotation = Vector3(0, base + (-1.9 if right else 1.9), 0.35 + 0.06 * sin(t * 20.0))
			"cheer": arm.rotation = Vector3(0, base, 1.35 + 0.25 * sin(t * 14.0 + i))
			_: arm.rotation = Vector3(0, base, 0.15 * sin(t * 3.0 + i))
	(M.g as Node3D).rotation.z = 0.04 * sin(t * 31.0) if (arms == "beg" or str(M.get("mood", "")) == "cry") else 0.0

# ================= what it shoots =================
## a spike fired off its back (the missile): the spike, flying point first along +y
static func spike_mesh() -> ArrayMesh: return _mesh("spike", _spike)
## a star bullet's picture: a five-pointed star, bright in the middle, a soft glow round it
static var _star_tex: ImageTexture = null
static func star_tex() -> ImageTexture:
	if _star_tex == null:
		var w := 128; var img := Image.create(w, w, false, Image.FORMAT_RGBA8); img.fill(Color(0, 0, 0, 0)); var c := w / 2.0
		for y in w:
			for x in w:
				var d := Vector2(x + 0.5 - c, y + 0.5 - c); var r := d.length() / c; var a := atan2(d.y, d.x) + PI / 2.0
				var k := fposmod(a, TAU / 5.0) / (TAU / 5.0); var edge := lerpf(0.42, 0.95, absf(k - 0.5) * 2.0)   # (the star's outline: 0.42 in, 0.95 at its points)
				var star := clampf((1.0 - r / edge) * 6.0, 0.0, 1.0); var glow := clampf(1.0 - r, 0.0, 1.0); glow *= glow * 0.45
				var core := clampf(1.0 - r / 0.35, 0.0, 1.0)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, maxf(star * (0.75 + 0.25 * core), glow)))
		img.generate_mipmaps(); _star_tex = ImageTexture.create_from_image(img)
	return _star_tex
static func star_mat() -> Material: return _add_mat("star", Color(1, 1, 1, 1), star_tex(), true)
