class_name GiantHill
extends RefCounted
## The hill he grew up out of ((다음 버전), the owner's: "거인이 원래 인간이었는데 커지는 약을 먹고 거인이 되어서 강한 힘을 얻게 되어서 곳곳의 도시들을 부수고"): the
## cottage the two of them lived and worked in, alone at the top of a path, a storm coming up behind it. 커지는 약 does its work
## in there: its windows go ruby, it bursts, and he stands up out of it. A set for GiantSecret, up for five seconds; its house, its
## sky and what flies are the city's (GiantCity). Its own measure is the world's: the lens stands about (0, 0, 0) and looks toward -z.

const AT := Vector3(1.5, 0.0, -60.0)       # where the cottage stands, and he (y: high)
const HER := Vector3(-0.72, 0.0, -3.3)     # where she has run to
const AIR := Vector3(0.105, 0.080, 0.088)  # the dusk between you and what is far (light)
var root: Node3D; var fx: GiantFx; var city: GiantCity; var house: MeshInstance3D; var clock := 0.0; var gust := 0.35; var R := RandomNumberGenerator.new()
var walls: ShaderMaterial; var dome: ShaderMaterial; var _soil: ShaderMaterial; var _blades: ShaderMaterial; var cloth: GiantFx.Bits

## how high the ground is: up from her to the cottage, down again behind it
static func high(x: float, z: float) -> float:
	var up := smoothstep(1.0, -50.0, z); return 7.2 * up * exp(-pow(x / 74.0, 2.0)) - 0.010 * absf(x) * (1.0 - up) - 24.0 * smoothstep(-74.0, -170.0, z) + 0.34 * sin(x * 0.19 + 0.6) * sin(z * 0.15) + 0.13 * sin(x * 0.61 + z * 0.37)
## the path's middle, as far down it as z
static func path(z: float) -> float: return 1.5 + 2.6 * sin((z + 60.0) * 0.062) * smoothstep(-60.0, -34.0, z) - 0.8 * smoothstep(-20.0, 0.0, z)

const GROUND := """
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform vec3 air; uniform float haze = 0.0060; uniform float now = 0.0; uniform vec4 blow = vec4(0.3, 0.0, 1.0, 0.35);
varying vec3 wp; varying float way; varying float tip;
//ALBEDO
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() {
	way = COLOR.r; tip = 0.0;
//BLADE
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 u = wp.xz; float n1 = vn(u * 0.21); float n2 = vn(u * 1.3 + 7.0); float n3 = vn(u * 6.1); vec3 c = mix(vec3(0.050, 0.060, 0.022), vec3(0.150, 0.132, 0.052), n1 * 0.65 + n2 * 0.45) * (0.55 + 0.75 * n3);
	//HUE
	float a = 1.0 - exp(-max(length(VERTEX) - 12.0, 0.0) * haze); ALBEDO = albedo_of(c * (1.0 - a)); EMISSION = albedo_of(air * a); ROUGHNESS = 0.92; SPECULAR = 0.18 * (1.0 - a);
}
"""
const SOIL := "float w = smoothstep(0.32, 0.62, way + (n2 - 0.5) * 0.45 + (n3 - 0.5) * 0.22); vec3 e = vec3(0.165, 0.112, 0.068) * (0.50 + 0.55 * n3 + 0.45 * vn(u * 17.0)); c = mix(c * 0.62, e, w);"
## a blade: it leans with the gusts that run over the hill from him, the more the higher up it
const BLADE := """	vec3 o = MODEL_MATRIX[3].xyz; float q = UV.y; float g = blow.w * (0.62 + 0.38 * sin(dot(o.xz, blow.xz) * 0.42 - now * 9.0 + o.x * 0.3)) + 0.10 * blow.w * sin(now * 23.0 + INSTANCE_CUSTOM.x * 40.0); float len = VERTEX.y; vec3 lean = (inverse(mat3(MODEL_MATRIX)) * vec3(blow.x, 0.0, blow.z)) * length(MODEL_MATRIX[1].xyz);
	VERTEX += normalize(vec3(lean.x, 0.0, lean.z) + 1e-5) * len * min(g, 1.25) * q * 0.92; VERTEX.y -= len * q * min(g * g, 1.2) * 0.46; tip = q; way = INSTANCE_CUSTOM.y; NORMAL = normalize(vec3(0.0, 1.0, 0.0) + NORMAL * 0.35);
"""
const LEAF := "c = mix(c, vec3(0.215, 0.176, 0.080) * (0.7 + 0.5 * n3), way * 0.75) * mix(0.34, 1.75, tip * tip);"
static func _code(blade: bool) -> String: return GROUND.replace("//BLADE\n", BLADE if blade else "").replace("//HUE", LEAF if blade else SOIL).replace("cull_back", "cull_disabled" if blade else "cull_back")

func make(parent: Node3D, fx_: GiantFx, city_: GiantCity, phone := false) -> void:
	fx = fx_; city = city_; R.seed = 77; root = Node3D.new(); root.name = "GiantHill"; parent.add_child(root)
	_soil = ShaderMaterial.new(); _soil.shader = GiantFx.shader("hill", _code(false)); _blades = ShaderMaterial.new(); _blades.shader = GiantFx.shader("blades", _code(true))
	for m in [_soil, _blades]: m.set_shader_parameter("air", AIR)
	_put("Hill", _ground(), _soil); 
	for q: Array in [["Grass", 9, 3, 700 if phone else 2600, 1.2, -15.0, 1.35, 0.24, 0.52], ["GrassFar", 6, 2, 1500 if phone else 9000, -13.0, -66.0, 1.0, 0.34, 0.74]]: var gr := MultiMeshInstance3D.new(); gr.name = q[0]; gr.multimesh = _grass(q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8]); gr.material_override = _blades; gr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; gr.custom_aabb = AABB(Vector3(-80, -5, -80), Vector3(160, 40, 100)); root.add_child(gr)
	walls = GiantCity.mat(); walls.set_shader_parameter("air", AIR); walls.set_shader_parameter("haze", 0.0046)
	house = _put("Cottage", GiantCity.house(7.4, 8.6, 5.7, 4.6, 2), walls); house.position = Vector3(AT.x, high(AT.x, AT.z) - 0.25, AT.z); house.rotation.y = 0.42
	_put("Fence", _fence(), walls); _put("Trees", _trees(), walls)
	var s := SphereMesh.new(); s.radius = 420.0; s.height = 840.0; s.radial_segments = 48; s.rings = 24; dome = ShaderMaterial.new(); dome.shader = GiantFx.shader("dome", GiantCity.DOME); dome.set_shader_parameter("sky", Gfx.pic("res://art/giant/giant_sky.webp")); dome.set_shader_parameter("gain", 0.62); var mi := _put("Sky", s, dome); mi.position.y = -30.0; mi.rotation.y = 0.55; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloth = GiantFx.Bits.new(fx, "Rags", GiantRoom.sheet_mesh(), 60, 0.9, {"paper": true, "two": true, "g": 15.0})
func _put(nm: String, mesh: Mesh, m: Material) -> MeshInstance3D: var mi := MeshInstance3D.new(); mi.name = nm; mi.mesh = mesh; mi.material_override = m; root.add_child(mi); return mi

func _ground() -> ArrayMesh:
	var xs := PackedFloat32Array(); var zs := PackedFloat32Array(); var x := -120.0
	while x <= 120.0: xs.push_back(x); x += 0.7 if absf(x) < 9.0 else 2.4 if absf(x) < 40.0 else 9.0
	var z := 9.0
	while z >= -175.0: zs.push_back(z); z -= 0.6 if z > -16.0 else 1.6 if z > -72.0 else 9.0
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var w := xs.size()
	for q in zs:
		for p in xs:
			var way := 1.0 - smoothstep(0.35, 1.35, absf(p - path(q))) if q > -60.0 else 0.0; way = maxf(way, 1.0 - smoothstep(5.0, 7.6, Vector2(p - AT.x, q - AT.z).length())); V.push_back(Vector3(p, high(p, q) - 0.05 * way, q)); C.push_back(Color(way, 0, 0))
			N.push_back(Vector3(high(p - 0.3, q) - high(p + 0.3, q), 0.6, high(p, q - 0.3) - high(p, q + 0.3)).normalized())
	for j in zs.size() - 1:
		for i in w - 1: var a := j * w + i; I.append_array([a, a + w, a + 1, a + 1, a + w, a + w + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return am
## tufts of so many blades, each so many pieces long: n of them from z0 to z1, thinner the farther (thin), so high; none on the path
func _grass(blades: int, long_: int, n: int, z0: float, z1: float, thin: float, h0: float, h1: float) -> MultiMesh:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array()
	for i in blades:
		var a := TAU * i / blades + R.randf(); var d := Vector3(cos(a), 0, sin(a)); var o := d * R.randf_range(0.02, 0.15); var h := R.randf_range(0.55, 1.0); var side := d.cross(Vector3.UP) * (0.042 / long_); var out_ := d * R.randf_range(0.05, 0.28); var b := V.size()
		for j in long_ + 1: var q := float(j) / long_; var c := o + out_ * q * q + Vector3(0, h * q, 0); for s: float in [-1.0, 1.0]: V.push_back(c + side * s * (1.0 - q * 0.92)); N.push_back(d); U.push_back(Vector2(s, q))
		for j in long_: var k := b + j * 2; I.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var at: Array[Transform3D] = []
	for i in n:
		var u := float(i) / n; var z := lerpf(z0, z1, pow(u, thin)); var x := R.randf_range(-1.0, 1.0) * (4.0 + 0.92 * absf(z)); var off := absf(x - path(z)); if off < 0.75 + 0.5 * R.randf() or Vector2(x - AT.x, z - AT.z).length() < 6.5: continue
		if Vector2(x, z).length() < 1.1: continue   # (none in the lens itself)
		var s := R.randf_range(h0, h1); at.push_back(Transform3D(Basis(Vector3.UP, R.randf() * TAU) * Basis.from_scale(Vector3(s * 1.15, s, s * 1.15)), Vector3(x, high(x, z) - 0.03, z)))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = am; mm.instance_count = at.size()
	for i in at.size(): mm.set_instance_transform(i, at[i]); mm.set_instance_custom_data(i, Color(R.randf(), pow(R.randf(), 1.6), 0, 0))
	return mm
func _fence() -> ArrayMesh:
	var k := RoomKit.new(); var wd := GiantCity._c(Color("6b533c"), GiantCity.W); var last := [Vector3.ZERO, Vector3.ZERO]; var n := 0; var z := -7.0
	while z > -52.0:
		for s in 2:
			if s == 1 and z > -19.0: continue   # (on the right only from further up)
			var x := path(z) + (1.75 if s == 1 else -1.9) + R.randf_range(-0.08, 0.08); var p := Vector3(x, high(x, z), z); var lean := Vector3(R.randf_range(-0.08, 0.08), 0, R.randf_range(-0.06, 0.06)); k.tube(PackedVector3Array([p - Vector3(0, 0.2, 0), p + Vector3(0, 1.12, 0) + lean]), 0.065, wd, 6, true, Vector3.RIGHT)
			if (last[s] as Vector3) != Vector3.ZERO: for h: float in [0.45, 0.88]: k.tube(PackedVector3Array([(last[s] as Vector3) + Vector3(0, h + R.randf_range(-0.04, 0.04), -0.0), p + Vector3(0, h + R.randf_range(-0.05, 0.05), 0) + lean * h]), 0.04, wd, 5, true, Vector3.UP)
			last[s] = p
		z -= 2.6; n += 1
	return k.mesh()
## two bare trees, bent by all the winds before this one
func _trees() -> ArrayMesh:
	var k := RoomKit.new()
	for q: Array in [[Vector3(15.5, 0, -52.0), 9.5, 0.22], [Vector3(-17.0, 0, -58.0), 8.0, 0.16], [Vector3(9.6, 0, -21.0), 5.6, 0.30]]: var p: Vector3 = q[0]; p.y = high(p.x, p.z) - 0.3; _branch(k, p, Vector3(q[2], 1.0, 0.10).normalized(), q[1] * 0.40, q[1] * 0.034, 0)
	return k.mesh()
func _branch(k: RoomKit, a: Vector3, d: Vector3, l: float, r: float, lv: int) -> void:
	var path_ := PackedVector3Array([a]); var rad := PackedFloat32Array([r]); var p := a; var w := d
	for i in 4: w = (w + Vector3(R.randf_range(-0.22, 0.30), R.randf_range(-0.05, 0.16), R.randf_range(-0.22, 0.22)) * (0.6 + 0.3 * lv)).normalized(); p += w * l * 0.25; path_.push_back(p); rad.push_back(r * (1.0 - 0.13 * (i + 1)))
	k.tube(path_, rad, GiantCity._c(Color("3a2e26"), GiantCity.W), [8, 6, 5, 4][lv], false, Vector3(0.7, 0.0, 0.71))
	if lv < 3:
		for i in [4, 4, 3][lv]: var side := Vector3(R.randfn(), R.randf_range(0.0, 0.6), R.randfn()).normalized(); _branch(k, path_[4] if i < 2 else path_[2 + i % 3], (w * 0.75 + side * 0.85).normalized(), l * R.randf_range(0.52, 0.78), rad[3 if i > 1 else 4] * 0.72, lv + 1)

# ---------------- what happens to it ----------------
func _v(a: float, b: float) -> float: return R.randf_range(a, b)
func frame(dt: float) -> void:
	clock += dt
	for m in [_soil, _blades]: m.set_shader_parameter("now", clock)
	_blades.set_shader_parameter("blow", Vector4(0.22, 0.0, 0.97, gust))
func flash(k: float, at: Vector3) -> void: dome.set_shader_parameter("glow", k); dome.set_shader_parameter("at_", at)
## what is in the house shines through its windows (0: as they always were)
func glow(k: float) -> void: walls.set_shader_parameter("inside", Vector4(1.0, 0.10, 0.08, k))
func whole() -> void: house.visible = true
## it bursts: roof, beams and walls all ways, and some of it at you; and what he had on
func burst() -> void:
	house.visible = false; var o := house.position; var X := house.global_transform.basis; var any := func() -> Basis: return Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6)))
	for i in 150:
		var p := X * Vector3(_v(-4.4, 4.4), _v(5.4, 10.0), _v(-5.0, 5.0)); var d := Vector3(p.x, (p.y - 3.0) * 1.2, p.z).normalized(); (city.bits.tile as GiantFx.Bits).throw(Transform3D(any.call() * Basis.from_scale(Vector3(_v(0.35, 1.3), 0.10, _v(0.35, 1.0))), o + p), d * _v(9, 34) + Vector3(_v(-5, 5), _v(4, 16), _v(0, 14)), Color("9d6c58").darkened(_v(0.0, 0.4)), 2.0)
	for i in 70:
		var p := X * Vector3(_v(-3.8, 3.8), _v(0.5, 9.0), _v(-4.4, 4.4)); var d := Vector3(p.x, p.y * 0.5, p.z).normalized(); (city.bits.beam as GiantFx.Bits).throw(Transform3D(any.call() * Basis.from_scale(Vector3(_v(0.2, 0.34), _v(0.2, 0.3), _v(1.6, 5.6))), o + p), d * _v(8, 28) + Vector3(_v(-4, 4), _v(5, 17), _v(0, 13)), Color("4a3222").lightened(_v(0.0, 0.16)), 2.0)
	for i in 90: var p := X * Vector3(_v(-3.8, 3.8), _v(0.3, 5.6), _v(-4.4, 4.4)); var d := Vector3(p.x, p.y * 0.4, p.z).normalized(); (city.bits.stone as GiantFx.Bits).throw(Transform3D(any.call() * Basis.from_scale(Vector3.ONE * _v(0.35, 1.15)), o + p), d * _v(6, 24) + Vector3(_v(-6, 6), _v(3, 14), _v(-4, 4)), Color("d2c4a8").darkened(_v(0.0, 0.42)), 2.0)
	# (a few come all the way down to her)
	for i in 7: var to := Vector3([5.2, -7.5, 8.5, -5.0, 3.4, 11.0, -12.0][i], 0, [-9.0, -14.0, -20.0, -24.0, -30.0, -12.0, -20.0][i]); var p := o + Vector3(_v(-2, 2), 8.0, 3.0); var tm := _v(1.5, 2.1); var v := (to - p) / tm; v.y = (high(to.x, to.z) - p.y) / tm + 0.5 * 15.0 * tm; (city.bits.beam as GiantFx.Bits).throw(Transform3D(any.call() * Basis.from_scale(Vector3(_v(0.2, 0.32), _v(0.2, 0.3), _v(1.4, 3.4))), p), v, Color("4a3222").lightened(_v(0.0, 0.2)), maxf(high(to.x, to.z), 0.0))
	for i in 46: var linen := i % 5 > 1; cloth.throw(Transform3D(any.call() * Basis.from_scale(Vector3.ONE * _v(0.25, 1.1)), o + Vector3(_v(-2.5, 2.5), _v(4, 14), _v(-1, 3))), Vector3(_v(-12, 12), _v(8, 26), _v(3, 20)), Color("ece3cf").darkened(_v(0.0, 0.2)) if linen else Color("5a3d2a").lightened(_v(0.0, 0.12)), 3.0)
	fx.dust(o + Vector3(0, 3, 0), 22, 22.0, 13.0, Color(0.46, 0.36, 0.34, 0.80), 3.6, 0.35, Vector3(0, 0.25, 0.25)); fx.dust(o + Vector3(0, 5, 0), 14, 15.0, 10.0, Color(0.62, 0.20, 0.18, 0.78), 3.0, 0.9, Vector3(0, 0.7, 0.1), 0.9)
	for d: Vector3 in [Vector3(-24, 26, 6), Vector3(-10, 36, 8), Vector3(8, 38, 9), Vector3(24, 28, 6), Vector3(-34, 10, 14), Vector3(34, 12, 14)]: fx.jet(o + Vector3(0, 4, 1), d, 12, 4.2, Color(0.66, 0.36, 0.32, 0.60))
	fx.spark(o + Vector3(0, 6, 1), 80, 34.0, 0.26, 1.1, Vector3(0, 0.5, 0.3))
func free_() -> void:
	if root != null: root.queue_free(); root = null
