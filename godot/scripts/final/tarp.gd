class_name Tarp
extends RefCounted
## The tarpaulin over a gun that nobody has bought yet (최종장1, (다음 버전)): a sheet laid over it as it hangs by its own weight
## (tools/airbase/cover.py lays it over the gun's own shape), tied round the bottom. Bought, the gun is uncovered: the rope goes, the
## sheet runs back over it from the barrels and falls in a heap behind it (pull), which stays there.

const PULL_T := 1.15
var mi: MeshInstance3D = null; var mat: ShaderMaterial = null; var k := 0.0; var on := true; var moving := false
static var _mesh: Mesh = null; static var _shader: Shader = null
static func mesh() -> Mesh:
	if _mesh == null: _mesh = load("res://art/airbase/cover.res")
	return _mesh

## k: how far it has been pulled (0 over the gun, 1 in its heap). Each point goes later the nearer it is to the back, up over what is under
## it and down to the ground; COLOR.r: the fold's shade, COLOR.g: the rope
const CLOTH := """
shader_type spatial;
render_mode cull_disabled;
uniform float k = 0.0; uniform vec3 heap = vec3(0.0, 0.0, -3.15); uniform vec3 hue : source_color = vec3(0.300, 0.325, 0.215);
varying vec3 vP;
%s
float h31(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
void vertex() {
	vP = VERTEX; float late = clamp((3.6 - VERTEX.z) / 6.6, 0.0, 1.0); float u = clamp(k * 1.75 - late * 0.75, 0.0, 1.0); float s = u * u * (3.0 - 2.0 * u);
	vec3 q = vec3(sin(VERTEX.x * 5.1 + VERTEX.z * 3.3) * 0.9 + VERTEX.x * 0.34, 0.0, cos(VERTEX.z * 4.7 + VERTEX.x * 2.1) * 0.42); vec3 to = heap + q; to.y = 0.03 + 0.24 * exp(-dot(q.xz, q.xz) * 1.7) * (0.55 + 0.45 * sin(VERTEX.x * 9.0 + VERTEX.z * 7.0));
	vec3 p = mix(VERTEX, to, s); p.y += sin(s * 3.14159) * (0.55 + 0.25 * sin(VERTEX.x * 3.0)) * smoothstep(0.2, 1.4, VERTEX.y); VERTEX = p;
	NORMAL = normalize(mix(NORMAL, normalize(vec3(sin(VERTEX.x * 9.0), 1.6, cos(VERTEX.z * 8.0))), s));
}
void fragment() {
	float rope = COLOR.g * (1.0 - step(0.02, k)); vec3 q = vP * 420.0; float weave = 0.93 + 0.07 * sin(q.x) * sin(q.z + q.y);
	vec3 c = mix(hue, vec3(0.42, 0.36, 0.22), rope) * weave * (0.80 + 0.35 * h31(floor(vP * 2.3))) * (0.45 + 0.55 * COLOR.r); c = mix(c, vec3(0.33, 0.29, 0.21), 0.28 * smoothstep(0.45, 0.0, vP.y));
	ALBEDO = albedo_of(c); ROUGHNESS = 0.92; SPECULAR = 0.25; if (!FRONT_FACING) NORMAL = -NORMAL;
}
"""
func make(G: Node3D, at: Vector3) -> void:
	if _shader == null: _shader = Shader.new(); _shader.code = CLOTH % Gfx.ALBEDO_GLSL
	mat = ShaderMaterial.new(); mat.shader = _shader; mi = MeshInstance3D.new(); mi.name = "Tarp"; mi.mesh = mesh(); mi.material_override = mat; mi.position = at + Vector3(0, 0.03, 0); mi.rotation.y = PI
	mi.custom_aabb = AABB(Vector3(-3, -0.2, -4.5), Vector3(6, 3.2, 9.5)); G.add_child(mi); MoonShadow.caster(mi)
func lay() -> void: k = 0.0; moving = false; mat.set_shader_parameter("k", k)
func pull(show: bool) -> void:
	if not show: k = 1.0; moving = false; mat.set_shader_parameter("k", k); return
	k = 0.0; moving = true; Snd.play("f1_tarp", 0.8, null, true)
func step(dt: float) -> void:
	if not moving: return
	k = minf(1.0, k + dt / PULL_T); moving = k < 1.0; mat.set_shader_parameter("k", k)
