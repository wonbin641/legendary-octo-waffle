class_name RaiderArt
## The enemy's jet over 최종장2's coast (1.121.0): a twin-engined fighter of the East's, two fins and wide roots to its wings.
## Its outward shape by eye, nothing of any real one's inside; it is seen for a few seconds at a time, by a flare's light or as two
## fires going away. +z the nose, +x its left, y up. And the fires alone, for our own four that fly out at the night's end (JetNear).

const P := AirbaseArt.PLAIN; const ST := AirbaseArt.STEEL
const PIPES := [Vector3(1.02, -0.36, -7.35), Vector3(-1.02, -0.36, -7.35)]
static var _m := {}
static var _sh: Shader = null
static func forget() -> void: _m.clear(); _sh = null

class Rig extends RefCounted:
	var root: Node3D; var mi: MeshInstance3D; var fires: Array[MeshInstance3D] = []; var mat: ShaderMaterial
	var power := 0.8; var spin := 0.0; var gear := 0.0; var _was := -1.0      # (power: 0 none, 0.75 its engines, 1 the fires behind them lit)
	func around(_horizon, _zenith, _ground) -> void: pass
	func parts() -> Array: return [mi, fires[0]]
	func pose() -> void:
		if absf(power - _was) < 0.004: return
		_was = power; for f in fires: f.visible = power > 0.2
		mat.set_shader_parameter("power", power)

static func make(G: Node3D, at: Transform3D) -> Rig:
	var r := Rig.new(); r.root = Node3D.new(); r.root.name = "Raider"; r.root.transform = at; G.add_child(r.root); r.mi = MeshInstance3D.new(); r.mi.mesh = body(); r.mi.material_override = AirbaseArt.solid(true); r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.root.add_child(r.mi)
	r.mat = fire(); for p: Vector3 in PIPES: r.fires.push_back(lit(r.root, r.mat, p))
	r.pose(); return r

## the fire behind an engine: a long pale cone in an orange one, lit in rings
static func fire() -> ShaderMaterial:
	if _sh == null: _sh = Shader.new(); _sh.code = FIRE % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _sh; m.render_priority = 11; m.set_shader_parameter("seed", 0.0); return m
static func lit(root: Node3D, m: ShaderMaterial, p: Vector3) -> MeshInstance3D:
	if not _m.has("cone"): var c := CylinderMesh.new(); c.top_radius = 1.0; c.bottom_radius = 1.0; c.height = 1.0; c.radial_segments = 14; c.rings = 10; c.cap_top = false; c.cap_bottom = false; _m.cone = c
	var mi := MeshInstance3D.new(); mi.mesh = _m.cone; mi.material_override = m; mi.position = p; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.layers = 1 << (Gfx.MAIN_ONLY - 1); mi.custom_aabb = AABB(Vector3(-2, -2, -12), Vector3(4, 4, 14)); root.add_child(mi); return mi
const FIRE := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform float power = 0.8; uniform float seed = 0.0; varying float vL; varying vec3 vN; varying vec3 vP;
%s
void vertex() {
	float l = clamp(0.5 - VERTEX.y, 0.0, 1.0); vL = l; float full = smoothstep(0.80, 1.0, power); float far = mix(1.1, 7.5, full) * (1.0 + 0.05 * sin(TIME * 71.0 + seed)); float w = mix(0.40, 0.05, pow(l, 0.75)) * (1.0 + 0.10 * sin(l * 21.0 - 0.6) * full);
	vec3 r = vec3(VERTEX.x, VERTEX.z, 0.0); VERTEX = vec3(r.xy * w, -l * far); vN = normalize((MODELVIEW_MATRIX * vec4(r, 0.0)).xyz); NORMAL = vN; vP = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float rim = abs(dot(normalize(vN), normalize(-vP))); float full = smoothstep(0.80, 1.0, power); float ring = 0.75 + 0.45 * pow(0.5 + 0.5 * sin(vL * 26.0 - 1.0), 3.0);
	vec3 c = mix(vec3(1.0, 0.52, 0.20), vec3(0.62, 0.60, 1.0), smoothstep(0.0, 0.5, vL) * full) * pow(1.0 - vL, 1.7) * (0.25 + rim) * ring; ALBEDO = albedo_of(c * mix(0.55, 2.6, full));
}
"""

static func body() -> ArrayMesh:
	if _m.has("body"): return _m.body
	var k := ArtKit.new(); var up := Color("5f6b66"); var dn := Color("8d999e"); var dk := Color("2b302f"); var nose := Color("3c4543")
	JetArt.body(k, [[8.85, -0.30, 0.012, 0.012], [8.5, -0.28, 0.085, 0.085], [7.9, -0.23, 0.20, 0.20], [7.0, -0.16, 0.345, 0.35]], nose, nose, 26, 0.4)
	JetArt.body(k, [[7.0, -0.16, 0.35, 0.355], [5.9, -0.08, 0.47, 0.50], [4.6, 0.02, 0.55, 0.63], [3.2, 0.10, 0.60, 0.70], [1.8, 0.15, 0.70, 0.64, 2.2], [0.2, 0.16, 0.98, 0.50, 2.5], [-2.0, 0.15, 1.16, 0.42, 2.7], [-4.4, 0.13, 1.02, 0.36, 2.6], [-6.4, 0.10, 0.56, 0.25, 2.4], [-7.6, 0.08, 0.18, 0.12]], up, dn, 34)
	JetArt.body(k, [[3.35, 0.60, 0.36, 0.30], [1.9, 0.58, 0.40, 0.30], [-0.6, 0.47, 0.42, 0.22, 2.3], [-3.2, 0.36, 0.30, 0.14]], up, up, 18)
	for s: float in [-1.0, 1.0]:
		JetArt.wing(k, [Vector3(s * 0.46, 0.05, 5.05), 6.0, 0.11], [Vector3(s * 1.62, 0.06, 1.75), 2.9, 0.12], up, dn)      # (the wide root, before the wing)
		JetArt.wing(k, [Vector3(s * 1.05, 0.06, 1.95), 5.5, 0.26], [Vector3(s * 5.68, 0.0, -2.85), 1.28, 0.05], up, dn)
		JetArt.wing(k, [Vector3(s * 1.25, -0.10, -4.75), 3.0, 0.14], [Vector3(s * 3.90, -0.12, -7.05), 1.05, 0.04], up, dn)
		JetArt.wing(k, [Vector3(s * 1.60, 0.25, -3.15), 3.35, 0.15], [Vector3(s * 2.06, 2.95, -5.55), 1.30, 0.04], up, up, Vector3(1.0, -0.17 * s, 0.0).normalized())
		k.at(Vector3(s * 1.02, -0.52, 0.0)); JetArt.body(k, [[2.75, 0.02, 0.45, 0.42, 4.5], [1.2, 0.0, 0.50, 0.50, 4.0], [-1.6, 0.03, 0.54, 0.54, 3.0], [-4.6, 0.10, 0.53, 0.53, 2.2], [-6.5, 0.15, 0.47, 0.47]], up, dn, 24); JetArt.disc(k, Vector3(0, 0.02, 2.77), 0.40, Vector3.BACK, Color("050606")); k.pop()
		k.paint("3a3634", 0.75, 0.42, ST); k.at(Vector3(s * 1.02, -0.36, -6.45), Vector3(PI / 2, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.31, -0.95), Vector2(0.40, -0.45), Vector2(0.47, 0.05)]), 22); k.pop(); JetArt.disc(k, Vector3(s * 1.02, -0.36, -6.62), 0.40, Vector3.FORWARD, Color("0a0908"))
		for q: Array in [[2.55, 0.35], [3.75, -0.75]]:      # (what hangs under the wing: a rail, and something long and thin on it)
			k.paint(dn, 0.1, 0.5, P); k.slab(s * float(q[0]) - 0.035, -0.32, float(q[1]) - 1.5, s * float(q[0]) + 0.035, -0.02, float(q[1]) + 0.35, true); k.at(Vector3(s * float(q[0]), -0.43, float(q[1]) - 0.55)); JetArt.body(k, [[1.62, 0, 0.01, 0.01], [1.45, 0, 0.065, 0.065], [1.1, 0, 0.082, 0.082], [-1.45, 0, 0.082, 0.082]], Color("c9ccc6"), Color("c9ccc6"), 10); k.pop()
		JetArt.star(k, Vector3(s * 3.5, 0.17, -1.55), 0.46, Vector3.UP); JetArt.star(k, Vector3(s * 3.5, -0.13, -1.55), 0.46, Vector3.DOWN); JetArt.star(k, Vector3(s * 1.99, 1.75, -5.45), 0.40, Vector3(s, 0.17, 0).normalized())
	k.paint(dk, 0.2, 0.5, P); BaseKit.rod(k, Vector3(0, -0.30, 8.8), Vector3(0, -0.30, 9.75), 0.022, 6)
	k.paint("151c20", 0.1, 0.08, P); k.ball(Vector3(0, 0.60, 4.35), Vector3(0.36, 0.44, 1.45), 22, 12); k.paint(up, 0.15, 0.5, P); BaseKit.rod(k, Vector3(0, 1.02, 4.85), Vector3(0, 0.62, 5.72), 0.03, 6)
	_m.body = k.mesh(); return _m.body
