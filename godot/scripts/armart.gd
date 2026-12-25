class_name ArmArt
extends RefCounted
## Your own two arms on the eight real guns (1.106.0, the owner's C-23: "최고그래픽은 화질과 그래픽을 사양상관없이 최고로"): a tactical glove
## with its knuckle guard, strap and seams and a jacket's sleeve, in place of the browser game's plain boxes. Every gun has its
## own two hands, their fingers bent round that gun (a man's hand of 22 bones, solved to lie on it: tools/arms/), and the one
## sleeve, laid along each forearm (its place is a meta of the hand's mesh). The four nodes of GunModels' M.hands stay as they
## were, at the same places, and move as they did (reloading, pumping, the bolt): these hang under them.
## Fine ones from 보통 up on the installed game, light ones (a sixth of the corners, a quarter of the picture) at 낮음 and on the web.

const DIR := "res://art/arms/"
const GROUP := "arm_art"
static var fine := true
static var _mats: Array[ShaderMaterial] = []   # the sleeves' one, then each hand's own (its wrist bends its own way)
static var _of := {}   # name -> its mesh, once read

## (follow: how the forearm has turned from where it lies, about the wrist; Cloak's glass over the arms bends by it too)
const BEND_GLSL := """uniform mat3 bend = mat3(1.0); uniform vec3 wrist = vec3(0.0);
// COLOR.r: how open it lies; COLOR.g: how far it goes with the forearm (the glove's end stays in its sleeve as the wrist bends)
void vertex() {
	if (COLOR.g > 0.003) {
		VERTEX = mix(VERTEX, wrist + bend * (VERTEX - wrist), COLOR.g); NORMAL = normalize(mix(NORMAL, bend * NORMAL, COLOR.g));
		TANGENT = normalize(mix(TANGENT, bend * TANGENT, COLOR.g)); BINORMAL = normalize(mix(BINORMAL, bend * BINORMAL, COLOR.g));
	}
}"""
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
stencil_mode write, compare_always, 4;
uniform sampler2D col_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // colour, and how glossy (alpha)
uniform sampler2D nrm_tex : filter_linear_mipmap_anisotropic, repeat_disable;                 // the way it faces (rg), what lies in a fold's shade (b)
uniform float env_k = 0.9;
%s
%s
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void fragment() {
	vec4 c = texture(col_tex, UV); vec3 t = texture(nrm_tex, UV).xyz; vec2 d = t.xy * 2.0 - 1.0;
	vec3 n = normalize(TANGENT * d.x + BINORMAL * d.y + NORMAL * sqrt(max(0.05, 1.0 - dot(d, d))));
	float open = COLOR.r * t.z; float rough = clamp(1.0 - c.a, 0.3, 1.0); vec3 base = lin(c.rgb) * mix(0.34, 1.0, open);
	NORMAL = n; ALBEDO = albedo_of(base); METALLIC = 0.0; ROUGHNESS = rough; SPECULAR = 0.5 * open;
	vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0); vec3 F = vec3(0.04) + vec3(max(1.0 - rough, 0.04) - 0.04) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) * open);
}
"""

static func mat(own := false) -> ShaderMaterial:
	if own or _mats.is_empty():
		var m := ShaderMaterial.new(); m.shader = Gfx.shader(SHADER % [Gfx.ALBEDO_GLSL, M4Art.STUDIO_GLSL, BEND_GLSL]); _pictures(m)
		if own: return m
		_mats.push_back(m)
	return _mats[0]

static func _pictures(m: ShaderMaterial) -> void:
	var s := "" if fine and ResourceLoader.exists(DIR + "arm_nrm.webp") else "_s"
	m.set_shader_parameter("col_tex", load(DIR + "arm_col%s.webp" % s)); m.set_shader_parameter("nrm_tex", load(DIR + "arm_nrm%s.webp" % s))

static func mesh(name: String) -> ArrayMesh:
	var full := name if fine and ResourceLoader.exists(DIR + name + ".res") else name + "_low"
	if not _of.has(full): _of[full] = load(DIR + full + ".res")
	return _of[full]

## a gun just built (GunModels.build): its four boxes go, and the arms hang where they were
static func dress(id: String, M: Dictionary) -> void:
	for i in 4:
		var at: MeshInstance3D = M.hands[i]; var side := "r" if i < 2 else "l"; var hand := "%s_%s" % [id, side]; at.mesh = null
		var o := MeshInstance3D.new(); o.name = "arm_%d" % i; o.set_meta("arm", hand if i % 2 == 0 else "sleeve_" + side); o.mesh = mesh(str(o.get_meta("arm"))); o.material_override = mat(i % 2 == 0); o.set_meta("own", o.material_override)   # (its own look, whatever lies over it: Cloak)
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.set_meta("no_clear", true)
		var lies := Transform3D.IDENTITY if i % 2 == 0 else (mesh(hand).get_meta("sleeve") as Transform3D)
		if i % 2 == 0: (o.material_override as ShaderMaterial).set_shader_parameter("wrist", (mesh(hand).get_meta("sleeve") as Transform3D).origin)
		at.set_meta("arm0", at.transform); o.set_meta("lies", lies); o.transform = at.transform.affine_inverse() * lies
		at.add_child(o); o.add_to_group(GROUP)

## a hand taken off its place (a reload, the bolt: GunModels moves M.hands every frame): its forearm turns about the wrist to
## come from the elbow, which itself follows the hand by a third of the way, or lies at `elbow` as far as `reach` says; and a
## wrist bends BEND at the most: past that the hand turns with the arm, about what it holds. `turn`: the hand turned over, about
## its forearm (radians: palm down to work a handle from above)
const FORE := 0.27
const BEND := 0.7
static func follow(M: Dictionary, right: bool, elbow := Vector3.ZERO, reach := 0.0, turn := 0.0) -> void:
	var hand: Node3D = M.hands[0 if right else 2]; var arm: Node3D = M.hands[1 if right else 3]
	if not hand.has_meta("arm0") or hand.get_child_count() == 0: return
	var h: Node3D = hand.get_child(0); var s: Node3D = arm.get_child(0); var h0: Transform3D = hand.get_meta("arm0"); var s0: Transform3D = s.get_meta("lies")
	var off := hand.position - h0.origin; var d0 := -s0.basis.z.normalized(); var hold := h0.origin; var wrist := s0.origin
	var el := (wrist + d0 * FORE + off * 0.35).lerp(elbow, reach); var q := Basis(d0, turn) if turn != 0.0 else Basis.IDENTITY
	var w := hold + off + q * (wrist - hold); var d := (el - w).normalized(); var bent := (q * d0).angle_to(d)
	if bent > BEND: q = Basis(_axis(q * d0, d), bent - BEND) * q; w = hold + off + q * (wrist - hold); d = (el - w).normalized()
	var way := q * s0.basis; var from := q * d0; var a := from.angle_to(d)
	if a > 0.0005: way = Basis(_axis(from, d), a) * way
	h.transform = hand.transform.affine_inverse() * Transform3D(q, hold + off - q * hold); s.transform = arm.transform.affine_inverse() * Transform3D(way, w)
	var bend := (q.inverse() * way * s0.basis.inverse()).orthonormalized(); (h.get_meta("own") as ShaderMaterial).set_shader_parameter("bend", bend)
	if h.material_override != h.get_meta("own"): (h.material_override as ShaderMaterial).set_shader_parameter("bend", bend)
static func _axis(a: Vector3, b: Vector3) -> Vector3:
	var c := a.cross(b); return c.normalized() if c.length_squared() > 1e-10 else Vector3.UP

## the fine ones or the light ones (World.gfx_apply)
static func set_fine(tree: SceneTree, on: bool) -> void:
	if on == fine: return
	fine = on; _of.clear()
	if not _mats.is_empty(): _pictures(_mats[0])
	if tree == null: return
	for o: MeshInstance3D in tree.get_nodes_in_group(GROUP):
		o.mesh = mesh(str(o.get_meta("arm")))
		if o.get_meta("own") != _mats[0]: _pictures(o.get_meta("own") as ShaderMaterial)
