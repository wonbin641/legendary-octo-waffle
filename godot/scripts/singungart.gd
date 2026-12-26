class_name SingungArt
extends RefCounted
## The final chapter's Singung, as the air force has it on a stand (1.110.0, the owner's: "한국 공군 신궁도 만들어.3D모델로 최고화질로
## 만들고 옆에서 2인1조로 운용하는 군인들도 만들어.", with five pictures to go by): a model to look at, its shape and paint made by eye from
## the pictures (tools/singung builds the mesh and the pictures in art/singung). Outside faces only: it holds nothing of how a real
## one works, and every word on it is made up. The two airmen who work it are SoldierArt's.
## Drawn as the Vulcan is (VulcanArt's shader): one mesh, one material, one call, its pieces riding the five bones posed here.
## Its own frame: +z where the tube looks at rest, +x its left (the gunner's seat), y up, the ground at 0, its post at the middle.

const DIR := "res://art/singung/"
const BASE := 0; const TURN := 1; const TILT := 2; const TUBE := 3; const SPARE := 4; const NB := 5    # the bones (tools/singung/rig.py's, in its order)
const GROUND := Rect2(-2.4, -2.4, 4.8, 4.8)    # where the shade of it all lies on the ground (pictures.py's)

# ---- what each piece is made of: colour (linear), roughness, metal, how deep its grain, how easily it wears, what kind (VulcanArt's) ----
const GREEN := [0.0245, 0.0372, 0.0262]
const MATS := {
	"paint": [GREEN, 0.44, 0.0, 0.055, 0.85, VulcanArt.PAINT], "cast": [[0.0258, 0.0380, 0.0275], 0.52, 0.0, 0.15, 0.9, VulcanArt.PAINT], "weld": [[0.0245, 0.0365, 0.0262], 0.48, 0.0, 0.26, 0.6, VulcanArt.PAINT],
	"steel": [[0.42, 0.41, 0.39], 0.34, 1.0, 0.08, 0.0, VulcanArt.METAL], "steel_dark": [[0.075, 0.073, 0.070], 0.40, 0.9, 0.08, 0.0, VulcanArt.METAL], "black": [[0.0125, 0.0125, 0.0130], 0.46, 0.0, 0.10, 0.45, VulcanArt.PAINT],
	"rubber": [[0.0120, 0.0120, 0.0122], 0.62, 0.0, 0.12, 0.0, VulcanArt.RUBBER], "lens": [[0.0035, 0.0045, 0.0100], 0.04, 0.0, 0.0, 1.0, VulcanArt.GLASS], "window": [[0.016, 0.018, 0.016], 0.24, 0.0, 0.02, 0.0, VulcanArt.GLASS],
	"red": [[0.36, 0.024, 0.016], 0.44, 0.0, 0.08, 0.5, VulcanArt.PAINT], "green": [[0.052, 0.075, 0.040], 0.48, 0.0, 0.10, 0.6, VulcanArt.PAINT], "strap": [[0.060, 0.066, 0.036], 0.90, 0.0, 0.50, 0.0, VulcanArt.CLOTH],
	"crate": [[0.0300, 0.0420, 0.0290], 0.56, 0.0, 0.14, 0.9, VulcanArt.PAINT], "vinyl": [[0.0105, 0.0105, 0.0108], 0.52, 0.0, 0.42, 0.0, VulcanArt.RUBBER], "label": [GREEN, 0.44, 0.0, 0.04, 0.0, VulcanArt.LABEL],
	"round": [[0.060, 0.078, 0.052], 0.42, 0.0, 0.05, 0.3, VulcanArt.PAINT], "white": [[0.58, 0.58, 0.53], 0.55, 0.0, 0.08, 0.4, VulcanArt.PAINT], "yellow": [[0.52, 0.33, 0.035], 0.55, 0.0, 0.08, 0.4, VulcanArt.PAINT],
	"flame": [[0.50, 0.28, 0.12], 0.60, 0.0, 0.0, 0.0, VulcanArt.LAMP]}

static var _table := {}; static var _gshader: Shader = null; static var _plain: ImageTexture = null; static var _cast: Shader = null; static var _flame: Shader = null

## the launcher, the round that flies from it, and the light meshes that cast their shadows
static func mesh() -> ArrayMesh: return Gfx.shape(DIR + "singung.res")
static func shade_mesh() -> ArrayMesh: return load(DIR + "singung_shade.res")
static func round_mesh() -> ArrayMesh: return load(DIR + "round.res")
static func round_shade() -> ArrayMesh: return load(DIR + "round_shade.res")

static func _material(mask: Texture2D) -> ShaderMaterial:
	if _table.is_empty():
		var a := PackedVector4Array(); var b := PackedVector4Array()
		for n: String in mesh().get_meta("mats"): var q: Array = MATS[n]; var c: Array = q[0]; a.push_back(Vector4(c[0], c[1], c[2], q[1])); b.push_back(Vector4(q[2], q[3], q[4], q[5]))
		while a.size() < 40: a.push_back(Vector4.ZERO); b.push_back(Vector4.ZERO)
		_table = {"a": a, "b": b}
	var m := ShaderMaterial.new(); m.shader = VulcanArt.shader(); m.set_shader_parameter("mat_a", _table.a); m.set_shader_parameter("mat_b", _table.b); m.set_shader_parameter("mask_tex", mask)
	m.set_shader_parameter("label_tex", Gfx.pic(DIR + "singung_label.webp")); m.set_shader_parameter("grain_tex", load(VulcanArt.DIR + "vulcan_grain.webp")); m.set_shader_parameter("dust", 0.55); m.set_shader_parameter("worn", 0.42)
	if not Gfx.fplus: m.set_shader_parameter("eased", 0.6)
	return m

## a mesh with that material under root, and what casts its shadow, posed by the same bones (as the Vulcan's) -> [body, shade, the shade's material]
static func _shown(root: Node3D, m: Mesh, shade: Mesh, mat: ShaderMaterial, box: AABB) -> Array:
	var mi := MeshInstance3D.new(); mi.name = "Body"; mi.mesh = m; mi.custom_aabb = box; mi.material_override = mat; root.add_child(mi)
	if _cast == null: _cast = Shader.new(); _cast.code = VulcanArt.SHADE_SHADER
	var st := MeshInstance3D.new(); st.name = "Shade"; st.mesh = shade; st.custom_aabb = box; var sm := ShaderMaterial.new(); sm.shader = _cast; st.material_override = sm; root.add_child(st)
	if Gfx.fplus: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	st.layers = 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); return [mi, st, sm]

## the shade on the ground under it all, three in one picture: what stands (red), what turns with the tube (green), and its crew, who go round with it (blue)
const GROUND_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;
uniform sampler2D tex : filter_linear_mipmap, repeat_disable; uniform float dark = 0.8; uniform vec3 on = vec3(1.0); uniform float turn = 0.0;
uniform vec4 feet[4];   // the four boots, each where it is set down: x, z, which way it points, how far off the ground
varying vec2 p;
const float HALF = 2.4;
void vertex() { p = VERTEX.xz; }
vec3 shade(vec2 q) { return max(abs(q.x), abs(q.y)) >= HALF ? vec3(0.0) : texture(tex, q / (2.0 * HALF) + 0.5).rgb; }
void fragment() {
	float c = cos(turn); float s = sin(turn); float still = shade(p).r * on.x; vec3 round = shade(vec2(p.x * c - p.y * s, p.x * s + p.y * c)) * on;
	float light = (1.0 - still) * (1.0 - round.g) * (1.0 - round.b);
	for (int i = 0; i < 4 && on.z > 0.0; i++) {
		vec2 q = p - feet[i].xy; float fc = cos(feet[i].z); float fs = sin(feet[i].z); q = vec2(q.x * fc - q.y * fs, q.x * fs + q.y * fc); float d = length(vec2(q.x, q.y - clamp(q.y, -0.045, 0.135))) - 0.044;
		light *= 1.0 - 0.80 * exp(-max(d, 0.0) / (0.030 + feet[i].w)) * exp(-feet[i].w * 22.0);
	}
	ALBEDO = vec3(0.0); ALPHA = (1.0 - light) * dark;
}
"""

## one of them under parent, the tube level; with its crew of two or without
static func make(parent: Node3D, at := Vector3.ZERO, yaw := 0.0, crew := true) -> Rig:
	var r := Rig.new(); r.root = Node3D.new(); r.root.name = "Singung"; r.root.position = at; r.root.rotation.y = yaw; parent.add_child(r.root); var m := mesh()
	r.mat = _material(Gfx.pic(DIR + "singung_mask.webp")); var s := _shown(r.root, m, shade_mesh(), r.mat, (m.get_meta("box") as AABB).grow(0.2)); r.mi = s[0]; r.stand = s[1]; r.smat = s[2]
	if _gshader == null: _gshader = Shader.new(); _gshader.code = GROUND_SHADER
	r.under = MeshInstance3D.new(); r.under.name = "Ground"; var pm := PlaneMesh.new(); pm.size = GROUND.size * 1.42; r.under.mesh = pm; r.under.position.y = 0.012; r.gmat = ShaderMaterial.new(); r.gmat.shader = _gshader; r.gmat.render_priority = -1
	r.gmat.set_shader_parameter("tex", load(DIR + "singung_ground.webp")); r.gmat.set_shader_parameter("on", Vector3(1, 1, 1 if crew else 0)); r.under.material_override = r.gmat; r.under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.root.add_child(r.under)
	if crew: r.gunner = SoldierArt.make(r.root, "gunner"); r.helper = SoldierArt.make(r.root, "helper")
	r.setup(m); r.tick(1.0 / 60.0); return r

## the round by itself, as it flies (+z its nose, its middle at 0): root, its flame lit by burn(0 .. 1)
class Round:
	var root: Node3D; var mat: ShaderMaterial; var smat: ShaderMaterial; var flame: MeshInstance3D; var fmat: ShaderMaterial
	func burn(k: float) -> void: flame.visible = k > 0.01; fmat.set_shader_parameter("burn", k); mat.set_shader_parameter("lamps", k)
	func tail() -> Vector3: return root.global_transform * Vector3(0, 0, -0.71)

static func missile(parent: Node3D, where := Transform3D.IDENTITY) -> Round:
	var r := Round.new(); r.root = Node3D.new(); r.root.name = "Round"; r.root.transform = where; parent.add_child(r.root); var m := round_mesh()
	if _plain == null: var im := Image.create(1, 1, false, Image.FORMAT_RGB8); im.set_pixel(0, 0, Color(1, 0, 0.5)); _plain = ImageTexture.create_from_image(im)   # (its shade is in its points, not in a picture)
	r.mat = _material(_plain); r.smat = _shown(r.root, m, round_shade(), r.mat, m.get_aabb().grow(0.05))[2]; var rows := PackedVector4Array([Vector4(1, 0, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0, 1, 0)]); rows.resize(144)
	for q: ShaderMaterial in [r.mat, r.smat]: q.set_shader_parameter("bones", rows)
	if _flame == null: _flame = Shader.new(); _flame.code = SaetbyolArt.FLAME_SHADER % Gfx.ALBEDO_GLSL   # (the drone's missiles': drawn for a flame a metre and a half long)
	r.flame = MeshInstance3D.new(); r.flame.name = "Flame"; var c := CylinderMesh.new(); c.top_radius = 0.045; c.bottom_radius = 0.014; c.height = 1.5; c.radial_segments = 16; c.rings = 8; c.cap_top = false; c.cap_bottom = false; r.flame.mesh = c; r.fmat = ShaderMaterial.new(); r.fmat.shader = _flame; r.flame.material_override = r.fmat
	r.flame.transform = Transform3D(Basis(Vector3(0.62, 0, 0), Vector3(0, 0, 0.62), Vector3(0, -0.62, 0)), Vector3(0, 0, -0.70 - 0.75 * 0.62)); r.flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.root.add_child(r.flame); r.burn(0.0)
	return r

class Rig:
	var root: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D; var smat: ShaderMaterial; var under: MeshInstance3D; var gmat: ShaderMaterial
	var gunner: SoldierArt.Rig = null; var helper: SoldierArt.Rig = null     # the crew
	# where its parts stand: degrees, but for kick and out (m)
	var turn := 0.0        # the seat, the sight and the tube round the post, + to its left
	var elev := 0.0        # the tube, + up (low .. high)
	var kick := 0.0        # its jolt back as it fires
	var out := 0.0         # the tube drawn forward off its rest, to be changed
	var low := -10.0; var high := 65.0; var pivot := Vector3.ZERO; var axis := PackedFloat32Array()     # (axis: where the tube lies at rest: x, y, its back end and its mouth)
	var g: Array[Transform3D] = []; var rows := PackedVector4Array()
	# ---- the crew at work: the stage says these, and turns the tube ----
	var aiming := true               # the gunner's eye at the sight; or up over it, looking round
	var glasses := false             # the mate's binoculars up (he puts his radio away first); or the radio at his mouth
	var spot := Vector3.INF          # what the mate looks at (in the world); INF: he looks round by himself
	var full := true                 # a round in the tube
	var _was := 0.0; var _rate := 0.0; var _idle := 0.0; var _look := Vector2(0, 8); var _go := Vector2.ZERO; var _jolt := 0.0

	func setup(m: Mesh) -> void:
		var l: PackedFloat32Array = m.get_meta("limits"); low = l[0]; high = l[1]; pivot = m.get_meta("pivot"); axis = m.get_meta("axis"); rows.resize(144); g.resize(NB)

	## the parts put where the numbers above say, and the shader told (tools/singung/rig.py reckons them the same)
	func pose() -> void:
		elev = clampf(elev, low, high); g[BASE] = Transform3D.IDENTITY; g[SPARE] = Transform3D.IDENTITY; g[TURN] = Transform3D(Basis(Vector3.UP, deg_to_rad(turn)), Vector3.ZERO)
		var q := Basis(Vector3.RIGHT, -deg_to_rad(elev)); g[TILT] = g[TURN] * Transform3D(q, pivot - q * pivot) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -kick)); g[TUBE] = g[TILT] * Transform3D(Basis.IDENTITY, Vector3(0, 0, out))
		for b in NB: var x := g[b]; var s := x.basis; var c := x.origin; var w := b * 3; rows[w] = Vector4(s.x.x, s.y.x, s.z.x, c.x); rows[w + 1] = Vector4(s.x.y, s.y.y, s.z.y, c.y); rows[w + 2] = Vector4(s.x.z, s.y.z, s.z.z, c.z)
		for m: ShaderMaterial in [mat, smat]: m.set_shader_parameter("bones", rows)
		gmat.set_shader_parameter("turn", deg_to_rad(turn))

	## once a frame, after turn and elev are set: the launcher put there, and the crew going on with it
	func tick(dt: float) -> void:
		kick *= exp(-dt * 16.0); pose(); if gunner == null or dt <= 0.0: return
		var rate := wrapf(turn - _was, -180.0, 180.0) / dt; _was = turn; _rate = lerpf(_rate, rate, 1.0 - exp(-dt * 12.0)); _jolt = maxf(_jolt - dt / 0.75, 0.0)
		var duck := smoothstep(0.0, 0.10, 0.80 - _jolt * 0.80) * smoothstep(0.0, 0.75, _jolt) if _jolt > 0.0 else 0.0
		gunner.looks = move_toward(gunner.looks, 0.0 if aiming else 1.0, dt / 0.55); gunner.calm = 1.0 if aiming else 0.0; gunner.jolt = duck; gunner.work(dt, turn, _rate, elev)
		helper.takes = move_toward(helper.takes, SoldierArt.Rig.CLIP if glasses else 0.0, dt); helper.jolt = duck; helper.push = gunner.push; _watch(dt); helper.work(dt, turn, _rate, elev)
		gmat.set_shader_parameter("feet", PackedVector4Array([gunner.boots[0], gunner.boots[1], helper.boots[0], helper.boots[1]]))

	## where the mate looks: at the spot, or round the sky by himself, his head following as a head does
	func _watch(dt: float) -> void:
		var to := _look
		if spot.is_finite():
			var d := Basis(Vector3.UP, -deg_to_rad(turn)) * (root.global_transform.affine_inverse() * spot) - Vector3(0.56, 1.66, -0.68); to = Vector2(wrapf(rad_to_deg(atan2(d.x, d.z)) - SoldierArt.Rig.FACE, -180.0, 180.0), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length())))
		else:
			_idle -= dt; if _idle <= 0.0: _idle = randf_range(1.4, 3.6); _go = Vector2(randf_range(-34.0, 34.0), randf_range(-4.0, 30.0) if not glasses else randf_range(8.0, 40.0))
			to = _go
		var lim := Vector2(45, 55) if glasses else Vector2(45, 50); to = to.clamp(Vector2(-lim.x, -20.0 if not glasses else -5.0), lim); _look = _look.lerp(to, 1.0 - exp(-dt * (3.2 if glasses else 5.0))); helper.yaw = _look.x; helper.pitch = _look.y

	## he speaks into the radio for so long (s)
	func say(t: float) -> void: if helper != null: helper.says = t

	## the round goes: it is given back where it leaves the tube (under the launcher's own parent), its flame lit, for the stage to fly on; the tube is empty then
	func launch() -> Round:
		var r := SingungArt.missile(root.get_parent(), Transform3D.IDENTITY); r.root.global_transform = muzzle() * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.80)); r.burn(1.0); kick = 0.014; _jolt = 1.0; load_up(false); return r
	## a full tube on its rest again, or the empty one (its front cover gone: dark inside)
	func load_up(on := true) -> void:
		full = on; var a: PackedVector4Array = (SingungArt._table.a as PackedVector4Array).duplicate(); var b: PackedVector4Array = (SingungArt._table.b as PackedVector4Array).duplicate(); var i := (SingungArt.mesh().get_meta("mats") as PackedStringArray).find("window")
		if not on: a[i] = Vector4(0.0012, 0.0012, 0.0012, 1.0); b[i] = Vector4(0.0, 0.0, 0.0, VulcanArt.RUBBER)
		mat.set_shader_parameter("mat_a", a); mat.set_shader_parameter("mat_b", b)

	## a place given at rest, where it is now (in the world)
	func at(b: int, p: Vector3) -> Vector3: return root.global_transform * (g[b] * p)
	## the tube's mouth and where it looks, in the world
	func muzzle() -> Transform3D: return root.global_transform * g[TUBE] * Transform3D(Basis.IDENTITY, Vector3(axis[0], axis[1], axis[3]))

	## what stands round it, for its shine and its crew's: the sky at the horizon and overhead, the ground (the light that comes off each)
	func around(horizon: Color, zenith: Color, ground: Color) -> void:
		mat.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b)); mat.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b)); mat.set_shader_parameter("ground", Vector3(ground.r, ground.g, ground.b))
		for m: SoldierArt.Rig in [gunner, helper]: if m != null: m.around(horizon, zenith, ground)
