class_name Tele
extends RefCounted
## The game's one warning language (1.74.0, the skill's "consequences read before they land: the same warning language
## everywhere, and the warning code in one place so every source of danger uses it"): the colours a danger is drawn in
## and the ground ring of a blast to come. The ring fills from its middle to its rim in exactly the time left, so its
## timing is the real one, and it beats faster as it runs out. What uses it (1.74.0): a grenade's ring on the ground
## (Proj), the arrow toward one off the screen (Hud), the "!" over a man as he sees you and a gunman's glint before he
## fires (Enemies). Never colour alone: the ring is a ring, the arrow a bomb's, the mark a "!".
## (The bosses' own rings, the gorilla's, the fiends' and the wind-up robots' missiles', keep their colours: each is its
## boss's own look.)

const DANGER := Color("ff5260")    # what is about to hurt you: the HUD's own alarm red
const NOTICE := Color("ffd23a")    # what has just seen you: yellow
const RIM := 0.05                  # the ring's rim, of its radius

static var _rim_mesh: ArrayMesh
static var _fill_mesh: ArrayMesh
static var _mat: StandardMaterial3D

## how strongly a warning beats at u (0 as it begins, 1 as it goes off): a slow beat that quickens, 2 a second to 7
static func beat(u: float, t: float) -> float:
	var f := lerpf(2.0, 7.0, clampf(u, 0.0, 1.0))
	return 0.5 + 0.5 * cos(TAU * f * t)

## a ring on the ground for a blast of radius r (ring_step moves and draws it each frame; free it with the danger)
static func ring(root: Node, r: float) -> Node3D:
	var n := Node3D.new(); n.scale = Vector3(r, 1.0, r); n.set_meta("tele", true)
	for mesh: ArrayMesh in [_rim(), _fill()]:
		var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = _material(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	root.add_child(n); return n

## where the ring is (on the ground under the danger) and how much of its time is left: its fill out to where the time has
## gone (left / total: 1 as it begins, 0 as it goes off), the rim beating faster as it runs out (t: a clock)
static func ring_step(n: Node3D, at: Vector3, left: float, total: float, t: float) -> void:
	var u := clampf(1.0 - left / maxf(0.01, total), 0.0, 1.0)
	n.position = at + Vector3(0, 0.035, 0)
	var rim: GeometryInstance3D = n.get_child(0); var fill: GeometryInstance3D = n.get_child(1)
	rim.transparency = 1.0 - lerpf(0.45, 1.0, beat(u, t))   # (a material's own alpha times this: 0.45 to all of it)
	fill.scale = Vector3(maxf(0.001, u), 1.0, maxf(0.001, u)); fill.transparency = 0.72

static func _material() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new(); _mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _mat.albedo_color = Color(DANGER, 0.85)
		_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _mat.cull_mode = BaseMaterial3D.CULL_DISABLED; _mat.no_depth_test = false
		_mat.render_priority = 1
	return _mat

static func _rim() -> ArrayMesh:
	if _rim_mesh == null: _rim_mesh = _annulus(1.0 - RIM, 1.0, 64)
	return _rim_mesh

static func _fill() -> ArrayMesh:
	if _fill_mesh == null: _fill_mesh = _annulus(0.0, 1.0 - RIM, 48)
	return _fill_mesh

## a flat ring in the ground's plane from radius r0 to r1 (r0 0: a disc)
static func _annulus(r0: float, r1: float, n: int) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var a0 := TAU * i / n; var a1 := TAU * (i + 1) / n
		var p0 := Vector3(cos(a0), 0, sin(a0)); var p1 := Vector3(cos(a1), 0, sin(a1))
		st.set_normal(Vector3.UP); st.add_vertex(p0 * r0); st.set_normal(Vector3.UP); st.add_vertex(p0 * r1); st.set_normal(Vector3.UP); st.add_vertex(p1 * r1)
		if r0 > 0.0: st.set_normal(Vector3.UP); st.add_vertex(p0 * r0); st.set_normal(Vector3.UP); st.add_vertex(p1 * r1); st.set_normal(Vector3.UP); st.add_vertex(p1 * r0)
	return st.commit()
