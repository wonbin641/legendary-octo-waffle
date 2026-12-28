class_name WarFx
extends Node3D
## The smoke, fire and dust of stage 8's war, its tracers and sparks, and the light of its bursts (1.117.0). Everything here is told
## once, as it begins, and the graphics card moves it from then on by the war's own clock (`now`: slow motion and a pause hold it
## too): a puff is a ball that swells, drifts, cools and is eaten away by noise, solid to the eye, so that hundreds of them need
## no sorting; a streak is a shot's light or a spark. The places are taken in turn, the oldest first.

const PUFFS := 2600; const STREAKS := 1100; const LAMPS := 5
## where a multimesh's copy would keep its turn and size, a puff keeps these: x (size at first, at last, born), y its speed,
## z (life, drag, how it rises); a streak: x (length, width, born), y its speed, z (life, fall, 0)
const PUFF := """
shader_type spatial;
render_mode skip_vertex_transform, diffuse_burley, specular_disabled, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float now = 0.0; uniform vec2 wind = vec2(0.5, 0.12);
varying vec3 lp; varying float age; varying vec4 cu; varying vec3 tint;
%s
void vertex() {
	vec3 a = MODEL_MATRIX[0].xyz; vec3 v = MODEL_MATRIX[1].xyz; vec3 b = MODEL_MATRIX[2].xyz; vec3 p = MODEL_MATRIX[3].xyz;
	float t = now - a.z; age = t / max(b.x, 0.001); cu = INSTANCE_CUSTOM; tint = COLOR.rgb; lp = VERTEX; float s = 0.0;
	if (age >= 0.0 && age < 1.0) {
		s = mix(a.x, a.y, 1.0 - pow(1.0 - age, 2.6)); float d = max(b.y, 0.01); p += v * (1.0 - exp(-d * t)) / d; p.y += b.z * t; p.xz += wind * t * smoothstep(0.0, 4.0, t) * cu.z;
	}
	float q = cu.y * 40.0; float w = 1.0 + 0.20 * sin(VERTEX.x * 2.6 + q) * sin(VERTEX.y * 2.9 + q * 1.7) + 0.08 * sin(VERTEX.z * 7.3 + q * 0.6 + t * 0.7) * sin(VERTEX.x * 8.1 - q);
	VERTEX = (VIEW_MATRIX * vec4(p + VERTEX * s * w, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	if (age < 0.0 || age >= 1.0) discard;
	float n = texture(noise_tex, lp.xy * 0.42 + cu.yy * 3.1 + age * 0.15).b * 0.6 + texture(noise_tex, lp.zy * 0.9 + cu.yy).b * 0.4;
	vec2 e = vec2(0.05, 0.0); vec2 uv = lp.xy * 0.42 + cu.yy * 3.1; float n0 = texture(noise_tex, uv).b; vec3 nn = normalize(NORMAL);
	if (n < smoothstep(0.45, 1.0, age) * 0.95 || dot(nn, normalize(VIEW)) < texture(noise_tex, lp.zy * 0.9 + lp.x * 0.4 + cu.yy * 5.0).b * 0.5) discard;   // (a ragged edge, not the ball's)
	NORMAL = normalize(nn + vec3(n0 - texture(noise_tex, uv + e.xy).b, n0 - texture(noise_tex, uv + e.yx).b, 0.0) * 1.1);
	float h = clamp(cu.x * exp(-age * mix(9.0, 4.0, n)) * (0.55 + n), 0.0, 1.0);
	vec3 c = tint * (0.55 + 0.75 * n); ALBEDO = albedo_of(c * (1.0 - h)); ROUGHNESS = 1.0;
	EMISSION = albedo_of(mix(vec3(0.9, 0.09, 0.01), vec3(1.0, 0.62, 0.22), smoothstep(0.15, 0.8, h)) * h * 3.4 * smoothstep(0.05, 0.3, h));
}
"""
const STREAK := """
shader_type spatial;
render_mode skip_vertex_transform, unshaded, fog_disabled, cull_disabled, shadows_disabled;
uniform float now = 0.0; varying vec3 tint; varying float age;
%s
void vertex() {
	vec3 a = MODEL_MATRIX[0].xyz; vec3 v = MODEL_MATRIX[1].xyz; vec3 b = MODEL_MATRIX[2].xyz; vec3 p = MODEL_MATRIX[3].xyz;
	float t = now - a.z; age = t / max(b.x, 0.001); tint = COLOR.rgb; vec3 w = p;
	if (age >= 0.0 && age < 1.0) {
		vec3 u = v - vec3(0.0, b.y * t, 0.0); p += v * t - vec3(0.0, 0.5 * b.y * t * t, 0.0); vec3 f = normalize(u + vec3(0.0001)); vec3 s = normalize(cross(f, INV_VIEW_MATRIX[3].xyz - p));
		w = p + f * VERTEX.z * a.x + s * VERTEX.x * a.y * (1.0 - 0.7 * age);
	} else { w = vec3(0.0, -900.0, 0.0); }
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
}
void fragment() { if (age < 0.0 || age >= 1.0) discard; ALBEDO = albedo_of(tint * 3.0); }
"""
var now := 0.0
var _p: MultiMesh; var _s: MultiMesh; var _pm: ShaderMaterial; var _sm: ShaderMaterial; var _pi := 0; var _si := 0
var _lamps: Array[OmniLight3D] = []; var _lk := PackedFloat32Array(); var _li := 0
var rng := RandomNumberGenerator.new()   # (the pictures' own: the war's chances are War.R's)
var told := 0

func _ready() -> void:
	var ball := SphereMesh.new(); ball.radius = 1.0; ball.height = 2.0; ball.radial_segments = 12; ball.rings = 6
	var strip := QuadMesh.new(); strip.orientation = PlaneMesh.FACE_Y; strip.size = Vector2.ONE
	_pm = _mat(PUFF); _pm.set_shader_parameter("noise_tex", RaceArt.noise_tex()); _sm = _mat(STREAK)
	_p = _mm(ball, PUFFS, _pm, true); _s = _mm(strip, STREAKS, _sm, false)
	for i in LAMPS: var l := OmniLight3D.new(); l.visible = false; l.omni_attenuation = 1.2; l.light_specular = 0.2; add_child(l); _lamps.push_back(l); _lk.push_back(0.0)
static func _mat(code: String) -> ShaderMaterial: var sh := Shader.new(); sh.code = code % Gfx.ALBEDO_GLSL; var m := ShaderMaterial.new(); m.shader = sh; return m
func _mm(mesh: Mesh, n: int, m: Material, cast: bool) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, Transform3D(Basis(Vector3(0, 0, -99), Vector3.ZERO, Vector3(0.001, 1, 0)), Vector3(0, -900, 0)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-600, -50, -800), Vector3(1200, 600, 1500)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	if cast: MoonShadow.caster(mi); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return mm

func step(dt: float) -> void:
	now += dt; _pm.set_shader_parameter("now", now); _sm.set_shader_parameter("now", now)
	for i in LAMPS:
		if _lk[i] > 0.0: _lk[i] = maxf(0.0, _lk[i] - dt * _lamps[i].get_meta("fall")); _lamps[i].light_energy = _lk[i] * _lk[i] * float(_lamps[i].get_meta("e")); _lamps[i].visible = _lk[i] > 0.0

func puff(at: Vector3, v: Vector3, s0: float, s1: float, life: float, col: Color, heat := 0.0, rise := 0.3, drag := 1.6, wind := 1.0, wait := 0.0) -> void:
	var i := _pi; _pi = (_pi + 1) % PUFFS; told += 1
	_p.set_instance_transform(i, Transform3D(Basis(Vector3(s0, s1, now + wait), v, Vector3(life, drag, rise)), at)); _p.set_instance_color(i, col); _p.set_instance_custom_data(i, Color(heat, rng.randf(), wind, 0))
func streak(at: Vector3, v: Vector3, l: float, w: float, life: float, col: Color, fall := 0.0, wait := 0.0) -> void:
	var i := _si; _si = (_si + 1) % STREAKS
	_s.set_instance_transform(i, Transform3D(Basis(Vector3(l, w, now + wait), v, Vector3(life, fall, 0)), at)); _s.set_instance_color(i, col)
func lamp(at: Vector3, reach: float, e: float, secs: float, col := Color(1.0, 0.66, 0.32)) -> void:
	var l := _lamps[_li]; _lk[_li] = 1.0; _li = (_li + 1) % LAMPS; l.position = at; l.omni_range = reach; l.light_color = col; l.set_meta("e", e); l.set_meta("fall", 1.0 / secs); l.light_energy = e; l.visible = true

func rnd(a: float, b: float) -> float: return rng.randf_range(a, b)
func ball_dir() -> Vector3: return Vector3(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)).normalized()
const SMOKE := Color(0.10, 0.095, 0.09); const DUST := Color(0.36, 0.31, 0.24); const PALE := Color(0.62, 0.63, 0.64); const FOAM := Color(0.86, 0.91, 0.93)
## a burst, r metres across: fire in the middle, dark smoke over it, dust thrown along the ground, sparks
func burst(at: Vector3, r: float, light := true) -> void:
	var n := clampi(int(5 + r * 3.0), 6, 22)
	for i in n:
		var d := ball_dir(); d.y = absf(d.y); puff(at + d * r * 0.18, d * r * rnd(1.2, 2.6), r * 0.16, r * rnd(0.34, 0.6), rnd(0.9, 1.7) + r * 0.22, SMOKE * rnd(0.8, 1.5), 1.0, 0.5 + r * 0.12, 2.6)
	for i in n / 2: var a := rnd(0, TAU); puff(at + Vector3(0, 0.1, 0), Vector3(cos(a), 0.12, sin(a)) * r * rnd(1.4, 2.6), r * 0.1, r * rnd(0.22, 0.4), rnd(1.0, 1.8) + r * 0.15, DUST * rnd(0.8, 1.2), 0.0, 0.1, 2.4)
	for i in mini(18, 4 + int(r * 4.0)): var d := ball_dir(); d.y = absf(d.y) + 0.3; streak(at, d * rnd(4.0, 9.0) * sqrt(r), 0.35 * sqrt(r), 0.05 * sqrt(r), rnd(0.4, 1.0), Color(1.0, 0.62, 0.22), 9.0)
	if light: lamp(at + Vector3(0, r * 0.4, 0), r * 6.0 + 3.0, 2.2, 0.35 + r * 0.05)
## a small one, in the air or on armour
func pop(at: Vector3, r: float) -> void:
	for i in 4: puff(at, ball_dir() * r * 1.6, r * 0.3, r * rnd(0.6, 1.0), rnd(0.5, 1.0), SMOKE * 1.6, 0.9, 0.3, 3.0)
	for i in 4: streak(at, ball_dir() * rnd(3.0, 6.0), 0.2, 0.03, rnd(0.2, 0.5), Color(1.0, 0.7, 0.3), 6.0)
## a shell in the sea: a column of white water thrown up, falling back, and the ring it leaves
func splash(at: Vector3, r: float) -> void:
	var n := clampi(int(5 + r * 4.0), 6, 16)
	for i in n: var k := float(i) / n; puff(at, Vector3(rnd(-0.5, 0.5), rnd(4.0, 8.5) * (0.5 + k * 0.6), rnd(-0.5, 0.5)) * sqrt(r), r * 0.10, r * rnd(0.20, 0.36), rnd(0.9, 1.5) + r * 0.12, FOAM * rnd(0.85, 1.05), 0.0, -2.2, 2.6, 0.3)
	for i in n: var a := rnd(0, TAU); puff(at + Vector3(0, 0.05, 0), Vector3(cos(a), 0.10, sin(a)) * r * rnd(1.2, 2.0), r * 0.08, r * rnd(0.14, 0.24), rnd(0.8, 1.4), FOAM * 0.95, 0.0, -0.1, 2.2, 0.0)
func dust(at: Vector3, r: float, n := 6) -> void:
	for i in n: var a := rnd(0, TAU); puff(at + Vector3(cos(a), 0.1, sin(a)) * r * 0.4, Vector3(cos(a) * r, rnd(0.2, 1.0), sin(a) * r) * rnd(0.6, 1.3), r * 0.3, r * rnd(0.6, 1.0), rnd(2.0, 4.0), Color(0.42, 0.39, 0.35) * rnd(0.8, 1.15), 0.0, 0.25, 1.8)
