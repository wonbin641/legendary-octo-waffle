class_name PotionFx
extends Node3D
## What goes on round whoever has drunk 작아지는 약 or 돌아오는 약 ((다음 버전); as in the owner's video, C-ㄹ-11). The blue one: azure
## smoke comes up round him from his feet, its heads curling over (a real fluid's, tools/potion/smoke.py), ribbons of white and
## violet light climb round him from his feet to over his head, small round stars drift off. The gold one: a glow in the belly,
## ribbons with frayed ends like flames, four-pointed sparkles, a shaft of light at his feet.
## All of it is worked out in the shaders from how long ago the change began (age, seconds), so it can be shown at any moment of
## it (a film's: GiantSecret) and costs the processor nothing; nothing in here lights anything (GiantFx says why). It is made for a
## body 1.7 m tall standing at its foot; put() places it and says how big it is.

const FROM := -0.7                 # the first of it (the gold one's sparks off the head) and the last
const TILL := 3.7
const BLUE := [Color(0.05, 0.25, 0.98), Color(0.22, 0.60, 1.0), Color(0.88, 0.95, 1.0)]
const GOLD := [Color(0.80, 0.42, 0.06), Color(1.0, 0.74, 0.26), Color(1.0, 0.95, 0.74)]
const RUBY := [Color(0.62, 0.02, 0.05), Color(1.0, 0.20, 0.15), Color(1.0, 0.86, 0.68)]   # (커지는 약's, in the film: GiantSecret)

var blue := true; var age := 99.0
var mats: Array[ShaderMaterial] = []   # smoke, bands, stars, shaft, glow
var parts := {}

static var _sh := {}
static func shader(name: String, code: String) -> Shader:
	if not _sh.has(name): var s := Shader.new(); s.code = code.replace("//HEAD", HEAD).replace("//ALBEDO", Gfx.ALBEDO_GLSL); _sh[name] = s
	return _sh[name]

const HEAD := """shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled//MODE;
uniform float age = 99.0; uniform float power = 1.0;
uniform vec3 deep = vec3(0.05, 0.30, 0.95); uniform vec3 mid = vec3(0.22, 0.66, 1.0); uniform vec3 high = vec3(0.88, 0.96, 1.0);
uniform float eye_off = 0.35;   // nearer to the eye than about this (of the body's own metres) it is hardly there
//ALBEDO
vec3 ramp(float x) { return mix(mix(deep, mid, smoothstep(0.0, 0.55, x)), high, smoothstep(0.55, 1.15, x)); }
"""

# ---------------- the smoke ----------------
const SMOKE := """//HEAD
uniform sampler2D puff : filter_linear_mipmap, repeat_disable;   // two puffs, thirty-two pictures of each
varying flat vec3 fr; varying float al; varying float up;
void vertex() {
	vec4 q = INSTANCE_CUSTOM; float life = COLOR.y * 4.0; float t = (age - q.x) / life; float on = step(0.0, t) * step(t, 1.0); float k = length(MODEL_MATRIX[1].xyz);
	float tt = t * life; vec3 c = vec3(cos(q.y + 0.35 * tt) * q.z * (1.0 + 0.30 * tt), q.w + 0.36 * tt, sin(q.y + 0.35 * tt) * q.z * (1.0 + 0.30 * tt));
	float s = COLOR.x * 2.0 * (0.62 + 0.38 * t) * k * on; vec2 p = VERTEX.xy; p.y += 0.30; p.x *= COLOR.w > 0.5 ? 1.0 : -1.0;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4((MODEL_MATRIX * vec4(c, 1.0)).xyz, 1.0));
	VERTEX = vec3(p * s, 0.0); float f = min(sqrt(t) * 31.0, 30.99); fr = vec3(floor(f) + (COLOR.z > 0.5 ? 32.0 : 0.0), fract(f), 0.0);
	up = ((INV_VIEW_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).y - MODEL_MATRIX[3].y) / k;
	float z = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z / k; al = smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.45, 1.0, t)) * smoothstep(eye_off * 0.7, eye_off * 2.6, z);
}
float at(float i, vec2 uv) { return texture(puff, (vec2(mod(i, 8.0), floor(i / 8.0)) + clamp(uv, 0.012, 0.988)) * 0.125).r; }
void fragment() {
	float x = mix(at(fr.x, UV), at(fr.x + 1.0, UV), fr.y); x = smoothstep(0.012, 1.10, x) * 1.05; float a = al * power * smoothstep(0.0, 0.14, up);   // (soft where it meets the ground)
	ALBEDO = albedo_of(ramp(x * 0.94) * (x + 0.10 * smoothstep(0.0, 0.2, x)) * a * 1.10); ALPHA = clamp(x * a * 1.45, 0.0, 1.0);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO *= 0.78;   // (PotionArt.LIGHTER)
#endif
}
"""

# ---------------- the ribbons of light ----------------
## a strip along each: CUSTOM0 the angle it starts at, how many times round, from how high, to how high; CUSTOM1 how far out at its
## start, at its end, how wide, its own number; UV2 when it starts, how long its head takes; COLOR.r how long its tail is
const BAND := """//HEAD
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float fray = 0.0; uniform vec3 tint = vec3(0.62, 0.42, 1.0);
varying float d; varying vec2 sv; varying flat float no; varying float al; varying float ends;
vec3 way(float s, vec4 a, vec4 b) {
	float g = a.x + a.y * TAU * s + age * 0.9 * sign(a.y); float r = mix(b.x, b.y, s) * (1.0 + 0.10 * sin(s * 11.0 + b.w * 6.0 + age * 1.7));
	return vec3(cos(g) * r, mix(a.z, a.w, s) + 0.10 * sin(g + b.w * 4.0), sin(g) * r);
}
void vertex() {
	float s = UV.x; float v = UV.y * 2.0 - 1.0; float k = length(MODEL_MATRIX[1].xyz); float tail = COLOR.r * 2.0;
	float head = (age - UV2.x) / UV2.y; head = clamp(1.0 - pow(1.0 - clamp(head, 0.0, 1.0), 1.5), 0.0, 1.0) + max(head - 1.0, 0.0) * 0.55; head *= 1.0 + tail * 0.4;
	d = (head - s) / tail; ends = smoothstep(0.0, 0.05, s) * (1.0 - smoothstep(0.88, 1.0, s)); no = CUSTOM1.w; sv = vec2(s * abs(CUSTOM0.y) * TAU * CUSTOM1.x, v);   // (metres along it)
	vec3 p = (MODEL_MATRIX * vec4(way(s, CUSTOM0, CUSTOM1), 1.0)).xyz; vec3 p2 = (MODEL_MATRIX * vec4(way(s + 0.004, CUSTOM0, CUSTOM1), 1.0)).xyz;
	vec3 T = normalize(p2 - p); vec3 V = CAMERA_POSITION_WORLD - p; float z = length(V) / k; vec3 side = normalize(cross(T, V) + vec3(1e-6));
	float w = CUSTOM1.z * (0.62 + 0.38 * sin(s * 7.0 + no * 5.0 + age)) * mix(1.0, 0.45 + 1.5 * clamp(d, 0.0, 1.0), fray) * smoothstep(-0.02, 0.10, d);
	VERTEX = p + side * v * w * k; NORMAL = normalize(V);
	al = step(0.0, UV2.y) * smoothstep(eye_off * 0.12, eye_off * 0.8, z);
}
void fragment() {
	if (d < -0.02 || d > 1.0) discard;
	float v = sv.y; float s = sv.x; float x = 0.0; float vio = 0.0; vec4 nz = texture(noise_tex, vec2(s * 0.30 - age * 0.20, v * 0.10 + no * 0.37)); vec4 nf = texture(noise_tex, vec2(s * 0.42 - age * 0.45, v * 0.62 + no * 0.61 + nz.r * 0.25));
	v += (nz.r - 0.5) * mix(0.25, 1.5, fray) * smoothstep(0.05, 0.8, d);
	for (int i = 0; i < 6; i++) {   // (its threads)
		float f = float(i); float o = (0.18 + 0.50 * smoothstep(0.0, 0.6, d)) * sin(s * (1.9 + 0.83 * f) + f * 2.1 + no * 3.0 + age * (0.6 + 0.3 * f)); float w = 0.05 + 0.035 * mod(f, 3.0);
		float l = exp(-pow((v - o) / w, 2.0)) * (0.42 + 0.30 * mod(f + 1.0, 3.0)); x += l; vio += l * step(3.5, f);
	}
	float halo = exp(-v * v * 5.0) * 0.42; float hot = exp(-pow(d / 0.10, 2.0));
	float along = smoothstep(-0.02, 0.015, d) * (1.0 - smoothstep(0.40, 1.0, d)) * ends; float tear = mix(1.0, mix(1.0, smoothstep(0.10, 0.95, nf.b * 0.6 + nf.r * 0.5 + 0.42 - d * 0.50), smoothstep(0.05, 0.45, d)), fray);
	x = (x * 0.80 + halo + hot * exp(-v * v * 9.0) * 0.9) * along * tear; float a = al * power * (1.0 - smoothstep(0.82, 1.0, abs(sv.y)));
	vec3 c = ramp(x * 0.92); c = mix(c, tint * (0.8 + 0.5 * min(x, 1.0)), clamp(vio * 0.9 + 0.35 * smoothstep(0.35, 0.9, abs(sv.y)), 0.0, 0.75) * (1.0 - fray));
	ALBEDO = albedo_of(c * min(x * 1.15, 1.6) * a); ALPHA = clamp(x * a * 1.25, 0.0, 1.0);
}
"""

# ---------------- the stars ----------------
const STAR := """//HEAD
uniform float cross_k = 0.0;
varying float al; varying flat vec2 how;
void vertex() {
	vec4 q = INSTANCE_CUSTOM; float life = COLOR.y * 4.0; float t = (age - q.x) / life; float on = step(0.0, t) * step(t, 1.0); float k = length(MODEL_MATRIX[1].xyz); float tt = t * life;
	float g = q.y + tt * (0.5 + 0.9 * COLOR.w); float r = q.z * (1.0 + 0.28 * tt); vec3 c = vec3(cos(g) * r, q.w + tt * (0.16 + 0.42 * fract(COLOR.w * 7.3)) - 0.05 * tt * tt, sin(g) * r);
	float tw = 0.62 + 0.38 * sin(age * (7.0 + 9.0 * COLOR.w) + COLOR.w * 40.0); how = vec2(COLOR.z, cross_k > 0.5 && fract(COLOR.w * 3.7) < 0.66 ? 1.0 : 0.0);
	float s = COLOR.x * 0.12 * mix(1.0, 2.6, how.y) * tw * k * on;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4((MODEL_MATRIX * vec4(c, 1.0)).xyz, 1.0)); VERTEX = vec3(VERTEX.xy * s, 0.0);
	float z = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z / k; al = smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.55, 1.0, t)) * smoothstep(eye_off * 0.3, eye_off * 1.1, z);
}
void fragment() {
	vec2 p = abs(UV - 0.5) * 2.0; float r = length(p); float core = 1.0 - smoothstep(0.10, 0.34, r); float x = core * 1.3 + pow(max(1.0 - r, 0.0), 3.0) * 0.55;
	if (how.y > 0.5) x = (pow(max(1.0 - p.x, 0.0), 1.6) * exp(-p.y * 26.0) + pow(max(1.0 - p.y, 0.0), 1.6) * exp(-p.x * 26.0)) * 1.1 + exp(-r * r * 60.0) + pow(max(1.0 - r, 0.0), 4.0) * 0.35;
	x *= al * power; vec3 c = mix(ramp(x), how.x < 0.34 ? vec3(0.72, 0.52, 1.0) : how.x < 0.6 ? vec3(0.42, 0.74, 1.0) : high, (1.0 - cross_k) * (1.0 - core * 0.55));
	ALBEDO = albedo_of(c * x); ALPHA = clamp(x * 1.1, 0.0, 1.0);
}
"""

# ---------------- the shaft of light at the feet, the glow within ----------------
const SHAFT := """//HEAD
varying float al;
void vertex() {
	float k = length(MODEL_MATRIX[1].xyz); vec3 o = MODEL_MATRIX[3].xyz; vec3 V = CAMERA_POSITION_WORLD - o; V.y = 0.0; V = normalize(V + vec3(1e-5)); vec3 X = vec3(V.z, 0.0, -V.x);
	VERTEX = o + X * VERTEX.x * k + vec3(0.0, VERTEX.y * k, 0.0) - V * 0.10 * k; al = smoothstep(eye_off * 0.6, eye_off * 2.0, length(CAMERA_POSITION_WORLD - VERTEX) / k); NORMAL = V;
}
void fragment() {
	float x = (UV.x - 0.5) * 2.0; float y = 1.0 - UV.y; float t = clamp(age / 2.2, 0.0, 1.0); float a = smoothstep(0.02, 0.25, t) * (1.0 - smoothstep(0.72, 1.0, t));
	float w = mix(0.13, 0.34, y); float l = exp(-pow(x / w, 2.0)) * pow(1.0 - y, 1.3) * 0.85 + exp(-pow(x / 0.34, 2.0) - pow((y - 0.012) / 0.05, 2.0)) * 0.75; l *= smoothstep(0.0, 0.02, y) * (1.0 - smoothstep(0.6, 1.0, abs(x))); l *= a * al * power * (0.92 + 0.08 * sin(age * 21.0));
	ALBEDO = albedo_of(ramp(l * 0.9) * l); ALPHA = clamp(l * 0.6, 0.0, 1.0);
}
"""
const GLOW := """//HEAD
uniform vec4 where = vec4(0.0, 1.3, 0.0, 0.3);   // the middle of it, how big; brought this side of the body it is in
uniform float lit = 0.0;
varying float al;
void vertex() {
	float k = length(MODEL_MATRIX[1].xyz); vec3 c = (VIEW_MATRIX * MODEL_MATRIX * vec4(where.xyz, 1.0)).xyz; float z = -c.z; float near_ = max(z - 0.30 * k, z * 0.35); vec3 q = c * (near_ / z);
	MODELVIEW_MATRIX = mat4(1.0); VERTEX = q + vec3(VERTEX.xy * where.w * 2.0 * k * (near_ / z), 0.0); al = smoothstep(eye_off * 0.6, eye_off * 2.0, z / k);
}
void fragment() {
	float r = length(UV - 0.5) * 2.0; float x = (pow(max(1.0 - r, 0.0), 2.4) * 0.85 + exp(-r * r * 26.0) * 0.55) * lit * al * power;
	ALBEDO = albedo_of(ramp(x * 1.2) * x); ALPHA = clamp(x * 0.45, 0.0, 1.0);
}
"""

func _init() -> void:
	name = "PotionFx"; visible = false
	var q := QuadMesh.new(); q.size = Vector2.ONE
	_many("smoke", SMOKE, q, 34, _smoke_seed); (mats[0]).set_shader_parameter("puff", load("res://art/potion/potion_smoke.webp"))
	for k in 2:   # the blue one's ribbons, the gold one's
		var mi := MeshInstance3D.new(); mi.name = "Bands%d" % k; mi.mesh = _strips(k == 0); mi.material_override = _mat("band", BAND, 4, ", world_vertex_coords"); _add("bands%d" % k, mi)
		(mi.material_override as ShaderMaterial).set_shader_parameter("noise_tex", RaceArt.noise_tex()); (mi.material_override as ShaderMaterial).set_shader_parameter("fray", float(k))
	_many("stars", STAR, q, 190, _star_seed)
	var s := MeshInstance3D.new(); var sq := QuadMesh.new(); sq.size = Vector2(1.7, 2.3); sq.center_offset = Vector3(0, 1.13, 0); s.mesh = sq; s.material_override = _mat("shaft", SHAFT, 1, ", world_vertex_coords"); _add("shaft", s)
	var g := MeshInstance3D.new(); g.mesh = q; g.material_override = _mat("glow", GLOW, 5); _add("glow", g)

static func make(parent: Node) -> PotionFx: var f := PotionFx.new(); parent.add_child(f); return f

func _mat(n: String, code: String, prio: int, mode := "") -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = shader(n, code.replace("//HEAD", HEAD.replace("//MODE", mode))); m.render_priority = prio; mats.push_back(m); return m
func _add(n: String, g: GeometryInstance3D) -> void:
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 6, 6)); g.layers = 1 << (Gfx.MAIN_ONLY - 1); add_child(g); parts[n] = g   # (for your eyes alone: drawn into the occlusion's picture it spoilt it round its edges)
func _many(n: String, code: String, mesh: Mesh, count: int, seed_: Callable) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = count
	var R := RandomNumberGenerator.new(); R.seed = 1107 + count
	for i in count: mm.set_instance_transform(i, Transform3D.IDENTITY); var a: Array = seed_.call(R, i, count); mm.set_instance_custom_data(i, a[0]); mm.set_instance_color(i, a[1])
	var mi := MultiMeshInstance3D.new(); mi.name = n.capitalize(); mi.multimesh = mm; mi.material_override = _mat(n, code, 3 if n == "smoke" else 5); _add(n, mi)

## [when, the angle, how far out, how high], [size / 2, how long / 4, which puff, mirrored or not]: from the feet up
static func _smoke_seed(R: RandomNumberGenerator, i: int, n: int) -> Array:
	var u := float(i) / n; var h := maxf(0.0, u * 1.45 - 0.10 + R.randf_range(-0.12, 0.12))
	return [Color(u * 1.30 + R.randf_range(-0.05, 0.10), i * 2.39996 + R.randf_range(-0.3, 0.3), R.randf_range(0.26, 0.56), h - 0.10), Color(R.randf_range(0.36, 0.66), R.randf_range(1.25, 1.95) / 4.0, float(i % 2), float((i / 2) % 2))]
static func _star_seed(R: RandomNumberGenerator, i: int, n: int) -> Array:
	var u := float(i) / n; var y := R.randf_range(-0.05, 1.75); var t := R.randf_range(0.15, 2.0)
	if i < 26: y = R.randf_range(1.45, 1.75); t = R.randf_range(-0.65, 0.15)   # (off the head first)
	return [Color(t, R.randf() * TAU, (R.randf_range(0.05, 0.16) if i < 26 else R.randf_range(0.28, 0.85)), y), Color(R.randf_range(0.16, 0.42) if u < 0.86 else R.randf_range(0.42, 0.62), R.randf_range(0.8, 1.7) / 4.0, R.randf(), R.randf())]

## [angle, times round, from, to (height), out at its start, at its end, width, when, how long, its tail]
const STRANDS := [
	[[0.4, 2.45, 0.06, 1.95, 0.50, 0.42, 0.16, 0.10, 1.25, 0.95], [3.3, 2.15, 0.12, 2.05, 0.44, 0.54, 0.12, 0.38, 1.3, 0.80], [1.9, 2.8, 0.03, 1.70, 0.58, 0.46, 0.08, 0.60, 1.2, 0.70], [5.2, 1.9, 0.45, 2.15, 0.48, 0.38, 0.10, 0.95, 1.05, 0.80]],
	[[0.2, 1.15, 0.98, 1.12, 0.50, 0.62, 0.15, -0.10, 0.80, 0.85], [2.6, -1.25, 0.42, 0.20, 0.52, 0.60, 0.14, 0.10, 0.85, 0.80], [4.4, 1.45, 0.75, 1.62, 0.46, 0.50, 0.17, 0.45, 0.90, 0.75], [1.2, 1.35, 1.15, 2.02, 0.50, 0.40, 0.14, 0.75, 0.95, 0.75],
		[3.6, -1.30, 0.15, 0.62, 0.58, 0.50, 0.15, 0.85, 0.90, 0.75], [5.6, 1.7, 0.30, 1.90, 0.55, 0.46, 0.12, 1.05, 1.00, 0.65]]]
static func _strips(blue_: bool) -> ArrayMesh:
	const N := 128; const W := 6
	var vs := PackedVector3Array(); var uv := PackedVector2Array(); var u2 := PackedVector2Array(); var cs := PackedColorArray(); var c0 := PackedFloat32Array(); var c1 := PackedFloat32Array(); var ix := PackedInt32Array(); var no := 0
	for q: Array in STRANDS[0 if blue_ else 1]:
		var b := vs.size()
		for i in N + 1:
			for j in W + 1:
				vs.push_back(Vector3.ZERO); uv.push_back(Vector2(float(i) / N, float(j) / W)); u2.push_back(Vector2(q[7], q[8])); cs.push_back(Color(float(q[9]) * 0.5, 0, 0, 1))
				c0.append_array([q[0], q[1], q[2], q[3]]); c1.append_array([q[4], q[5], q[6], float(no)])
				if i < N and j < W: var a := b + i * (W + 1) + j; ix.append_array([a, a + 1, a + W + 1, a + 1, a + W + 2, a + W + 1])
		no += 1
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = u2; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_CUSTOM0] = c0; arr[Mesh.ARRAY_CUSTOM1] = c1; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); return m

## which of the two it is
func start(blue_: bool, ruby := false) -> void:
	blue = blue_; var c: Array = RUBY if ruby else BLUE if blue else GOLD
	(parts.bands0.material_override as ShaderMaterial).set_shader_parameter("tint", Vector3(1.0, 0.58, 0.24) if ruby else Vector3(0.62, 0.42, 1.0))
	for m in mats:
		for i in 3: m.set_shader_parameter(["deep", "mid", "high"][i], Vector3((c[i] as Color).r, (c[i] as Color).g, (c[i] as Color).b))
	for n: String in parts: (parts[n] as Node3D).visible = shows(n)
	(parts.stars.material_override as ShaderMaterial).set_shader_parameter("cross_k", 0.0 if blue else 1.0)
func shows(n: String) -> bool: return blue if n in ["smoke", "bands0"] else (not blue if n in ["bands1", "shaft"] else true)

## where the feet are, how big (1: a man's 1.7 m), how long since the change began; eye_off: how near the eye it may come (of its
## own metres); power: how bright
func put(at: Vector3, k: float, age_: float, eye_off := 0.35, power := 1.0) -> void:
	age = age_; visible = age > FROM and age < TILL and power > 0.0
	if not visible: return
	global_transform = Transform3D(Basis.from_scale(Vector3.ONE * k), at)
	for m in mats: m.set_shader_parameter("age", age); m.set_shader_parameter("eye_off", eye_off); m.set_shader_parameter("power", power)
## the glow within: where (the body's own metres), how big, how bright
func glow(at: Vector3, r: float, lit: float) -> void:
	var m: ShaderMaterial = parts.glow.material_override; m.set_shader_parameter("where", Vector4(at.x, at.y, at.z, r)); m.set_shader_parameter("lit", lit)
func hide_() -> void: age = 99.0; visible = false
