class_name AirBoom
extends Node3D
## What goes up in 최종장1 ((다음 버전)): bombs on the field, drones blown out of the air, the smoke over what burns, flak
## puffs, the trails behind missiles and falling planes, the flash at the gun. Every puff is one card of one MultiMesh that
## is told once where it starts, how it flies and when, and goes its way by itself on the graphics card (its transform's
## twelve numbers say it: MOVE), so a whole bombing costs no work a frame. `now` is its own clock: it stands while the fight
## does. Soft (blend) and glowing (add) ones apart, and the clods of earth, which are solid.

const FIRE := 0; const SMOKE := 1; const EARTH := 2; const FLAK := 3; const SPRAY := 4; const TRAIL := 5; const FLAME := 6; const DUST := 7      # the soft ones (10 more: over and over, from its beginning on)
const FLASH := 0; const SPARK := 1; const RING := 2; const GLOW := 3                                                          # the glowing ones
var now := 100.0
var soft: MultiMesh; var glow: MultiMesh; var clod: MultiMesh; var stay: MultiMesh
var mats: Array[ShaderMaterial] = []
var _i := {"soft": 0, "glow": 0, "clod": 0}
var _n := {}
var R := RandomNumberGenerator.new()
var fires := {}                # what burns: key -> its place in `stay` (PER of them each)
const PER := 34                # a fire's puffs: 24 of smoke, 10 of flame
const FIRES := 16
const NONE := Transform3D(Basis(Vector3.ZERO, Vector3(0, -1, 0), Vector3.ZERO), Vector3.ZERO)

const MOVE := """
uniform float now; uniform vec2 wind = vec2(2.2, 1.5); uniform float exposure = 1.0; uniform vec3 haze = vec3(0.7); uniform float fogD = 0.001;
"""
const SOFT := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform vec3 sun_dir;
varying vec2 vP; varying vec4 vI; varying float vF; varying float vY; varying vec3 vL;
%s
%s
%s
void vertex() {
	vec3 P = MODEL_MATRIX[3].xyz; vec3 V = MODEL_MATRIX[0].xyz; vec3 D = MODEL_MATRIX[1].xyz; vec3 Q = MODEL_MATRIX[2].xyz;
	float kind = Q.z; float age = now - D.x; float life = D.y; float seed = Q.y;
	if (kind > 9.5) { kind -= 10.0; age -= seed * life; if (age > 0.0) age = mod(age, life); }
	float k = age / max(life, 0.001); float s = D.z;
	if (life <= 0.0 || age < 0.0 || k >= 1.0) { s = 0.0; }
	float drag = kind == 2.0 ? 0.45 : (kind == 6.0 ? 0.6 : 1.5); vec3 p = P + V * (1.0 - exp(-drag * age)) / drag;
	if (kind == 2.0) p.y -= 5.6 * age * age; else if (kind == 0.0) p.y += 5.0 * age; else if (kind == 1.0) p.y += 1.6 * age;
	float wk = kind == 6.0 ? 0.15 : (kind == 2.0 ? 0.2 : 1.0); p.xz += wind * age * wk * min(1.0, 0.25 + age * 0.12);
	p += vec3(sin(seed * 41.0 + age * 0.7), 0.0, cos(seed * 23.0 + age * 0.6)) * 0.12 * s * k;
	s *= 1.0 + Q.x * (1.0 - exp(-2.6 * k)) / 0.926; if (kind == 6.0) s *= 1.0 - 0.65 * k;
	float a = seed * 6.28318 + age * (seed - 0.5) * 0.9; vec2 c = (UV * 2.0 - 1.0); vP = c; if (kind != 6.0) c = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * c;
	vec4 mv = VIEW_MATRIX * vec4(p, 1.0); vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	vY = p.y + dot(vec3(c, 0.0), up) * s; mv.xy += c * s; mv.z += min(s * 0.5, -mv.z * 0.2); vF = exp(-pow(fogD * length(mv.xyz), 2.0));
	vI = vec4(k, seed, kind, age); vL = (VIEW_MATRIX * vec4(sun_dir, 0.0)).xyz; if (kind != 6.0) vL.xy = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))) * vL.xy; VERTEX = mv.xyz;
}
void fragment() {
	vec2 d = vP; float r = length(d); if (r >= 1.0) discard;
	float k = vI.x; float seed = vI.y; float kind = vI.z; float age = vI.w; vec3 col; float a;
	if (kind == 6.0) {   // a tongue of flame, licking up
		float n = texture(noise_tex, vec2(d.x * 0.16 + seed * 3.7, d.y * 0.20 - age * 0.55 + seed)).b * 0.6 + texture(noise_tex, vec2(d.x * 0.40 + seed, d.y * 0.42 - age * 0.95)).b * 0.4;
		float w = 1.0 - abs(d.x) / (0.62 - 0.30 * d.y); float f = w * 0.9 + (n - 0.5) * 1.9 - max(d.y, 0.0) * 0.6; a = smoothstep(0.10, 0.45, f) * smoothstep(-1.0, -0.55, d.y) * (1.0 - smoothstep(0.55, 1.0, k)) * smoothstep(0.0, 0.12, k);
		col = mix(vec3(0.72, 0.16, 0.03), vec3(1.0, 0.55, 0.12), smoothstep(0.15, 0.55, f)); col = mix(col, vec3(1.0, 0.90, 0.60), smoothstep(0.55, 1.05, f));
	} else {
		vec2 q = d * 0.17 + vec2(seed * 5.3, seed * 3.1); float n1 = texture(noise_tex, q + vec2(0.0, -age * 0.010)).b; float n2 = texture(noise_tex, q * 2.7 + 0.4 + vec2(n1 * 0.10, age * 0.016)).b; float n3 = texture(noise_tex, q * 7.0 + n2 * 0.05).b;
		float n = n1 * 0.50 + n2 * 0.32 + n3 * 0.18; float body = 1.0 - r + (n - 0.5) * 1.35;
		float er = kind == 0.0 ? 0.55 * k : 0.42 * k; a = smoothstep(0.06 + er, 0.42 + er, body) * (1.0 - smoothstep(0.88, 1.0, r));
		vec3 nn = normalize(vec3(d + (vec2(n2, n3) - 0.5) * 1.5, sqrt(max(0.02, 1.0 - r * r)) + 0.12)); float lit = clamp(dot(nn, normalize(vL)) * 0.55 + 0.45, 0.0, 1.0); lit *= 0.55 + 0.9 * n;
		vec3 base; float op;
		if (kind == 1.0) { base = mix(vec3(0.105, 0.100, 0.098), vec3(0.34, 0.325, 0.31), smoothstep(0.0, 0.9, k)); op = 0.90 * smoothstep(0.0, 0.05, k) * pow(1.0 - k, 0.9); }
		else if (kind == 2.0) { base = vec3(0.42, 0.335, 0.235); op = 0.95 * (1.0 - smoothstep(0.55, 1.0, k)); }
		else if (kind == 7.0) { base = vec3(0.66, 0.585, 0.47); op = 0.62 * smoothstep(0.0, 0.08, k) * pow(1.0 - k, 1.2); }
		else if (kind == 3.0) { base = vec3(0.24, 0.235, 0.235); op = 0.85 * pow(1.0 - k, 1.3); }
		else if (kind == 4.0) { base = vec3(0.92, 0.95, 0.97); op = 0.8 * pow(1.0 - k, 1.1); }
		else if (kind == 5.0) { base = vec3(0.86, 0.86, 0.86); op = 0.62 * smoothstep(0.0, 0.03, k) * pow(1.0 - k, 1.25); }
		else { base = vec3(0.13, 0.12, 0.115); op = 0.96 * (1.0 - smoothstep(0.62, 1.0, k)); }
		col = base * (0.50 * vec3(0.92, 0.98, 1.08) + 0.95 * lit * vec3(1.10, 0.98, 0.82));
		if (kind == 0.0) { float heat = clamp(1.55 - k * 3.4 + (n - 0.5) * 1.8 - r * 0.35, 0.0, 1.6); vec3 f = mix(vec3(0.55, 0.09, 0.015), vec3(1.0, 0.46, 0.09), smoothstep(0.10, 0.55, heat)); f = mix(f, vec3(1.0, 0.88, 0.55), smoothstep(0.55, 1.10, heat)); f = mix(f, vec3(1.0, 0.985, 0.92), smoothstep(1.1, 1.5, heat)); col = mix(col, f, smoothstep(0.02, 0.34, heat)); }
		if (kind == 1.0) col += vec3(0.42, 0.13, 0.03) * pow(max(0.0, 1.0 - k * 7.0), 2.0) * n;
		a *= op;
	}
	a *= smoothstep(-0.1, 1.6, vY); col = mix(haze, col, 0.12 + 0.88 * vF); if (a <= 0.004) discard;
	ALBEDO = albedo_of(unshow(clamp(col, 0.0, 1.0))); ALPHA = clamp(a, 0.0, 1.0);
}
"""
const ADD := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
varying vec2 vP; varying vec3 vI; varying float vF;
%s
%s
void vertex() {
	vec3 P = MODEL_MATRIX[3].xyz; vec3 V = MODEL_MATRIX[0].xyz; vec3 D = MODEL_MATRIX[1].xyz; vec3 Q = MODEL_MATRIX[2].xyz;
	float age = now - D.x; float k = age / max(D.y, 0.001); float s = D.z; if (D.y <= 0.0 || age < 0.0 || k >= 1.0) s = 0.0;
	vec3 p = P + V * (1.0 - exp(-1.1 * age)) / 1.1; vec2 c = UV * 2.0 - 1.0; vP = c; vec4 mv;
	if (Q.z == 1.0) {   // a spark: drawn out along the way it flies
		p.y -= 4.9 * age * age; vec3 v = V * exp(-1.1 * age) - vec3(0.0, 9.8 * age, 0.0); vec4 a = VIEW_MATRIX * vec4(p, 1.0); vec3 w = (VIEW_MATRIX * vec4(v, 0.0)).xyz; vec2 dir = normalize(w.xy + vec2(1e-4)); float len = s * (1.0 + length(w.xy) * 0.10);
		mv = a; mv.xy += dir * c.y * len + vec2(-dir.y, dir.x) * c.x * s * 0.6;
	} else { mv = VIEW_MATRIX * vec4(p, 1.0); mv.xy += c * s * (1.0 + Q.x * k); mv.z += min(s * 0.3, -mv.z * 0.2); }
	vF = exp(-pow(fogD * length(mv.xyz), 2.0)); vI = vec3(k, Q.y, Q.z); VERTEX = mv.xyz;
}
void fragment() {
	float r = length(vP); float k = vI.x; vec3 c = vec3(0.0);
	if (vI.z == 0.0) c = (vec3(1.0, 0.72, 0.36) * exp(-r * r * 5.0) * 1.1 + vec3(1.0, 0.95, 0.85) * exp(-r * r * 26.0) * 2.2) * pow(1.0 - k, 1.6);
	else if (vI.z == 1.0) c = vec3(1.0, 0.62, 0.24) * exp(-vP.x * vP.x * 5.0) * smoothstep(1.0, 0.2, abs(vP.y)) * (1.0 - k) * 1.6;
	else if (vI.z == 2.0) c = vec3(0.75, 0.80, 0.88) * exp(-pow((r - 0.86) / 0.07, 2.0)) * pow(1.0 - k, 2.0) * 0.34;
	else c = vec3(1.0, 0.66, 0.30) * exp(-r * r * 7.0) * (1.0 - k) * 0.9;
	c *= smoothstep(1.0, 0.92, r) * mix(0.35, 1.0, vF);
	ALBEDO = albedo_of(c);
}
"""
const CLOD := """
shader_type spatial;
render_mode diffuse_burley, specular_disabled, fog_disabled, skip_vertex_transform, cull_disabled;
varying vec3 vC;
%s
%s
void vertex() {
	vec3 P = MODEL_MATRIX[3].xyz; vec3 V = MODEL_MATRIX[0].xyz; vec3 D = MODEL_MATRIX[1].xyz; vec3 Q = MODEL_MATRIX[2].xyz;
	float age = now - D.x; float s = D.z; if (D.y <= 0.0 || age < 0.0 || age >= D.y) s = 0.0; float g = 9.8; float t = age;
	float fl = (V.y + sqrt(max(0.0, V.y * V.y + 2.0 * g * max(P.y - Q.x, 0.0)))) / g; float air = min(t, fl); vec3 p = P + V * air; p.y -= 0.5 * g * air * air;     // (it lies where it falls)
	s *= 1.0 - smoothstep(D.y - 0.8, D.y, age); float a = air * (4.0 + 9.0 * Q.y); vec3 ax = normalize(vec3(sin(Q.y * 40.0), 0.4, cos(Q.y * 71.0))); vec3 v = VERTEX * s; vec3 n = NORMAL;
	v = v * cos(a) + cross(ax, v) * sin(a) + ax * dot(ax, v) * (1.0 - cos(a)); n = n * cos(a) + cross(ax, n) * sin(a) + ax * dot(ax, n) * (1.0 - cos(a));
	VERTEX = (VIEW_MATRIX * vec4(p + v, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); vC = Q.z < 0.5 ? vec3(0.085, 0.062, 0.042) : (Q.z < 1.5 ? vec3(0.045, 0.045, 0.044) : vec3(0.24, 0.235, 0.215));
}
void fragment() { ALBEDO = albedo_of(vC); ROUGHNESS = 1.0; }
"""
static var _sh := {}
static func _mat(key: String) -> ShaderMaterial:
	if not _sh.has(key):
		var s := Shader.new()
		match key:
			"soft": s.code = SOFT % [Gfx.ALBEDO_GLSL, MOVE, Gfx.UNSHOW_GLSL]
			"add": s.code = ADD % [Gfx.ALBEDO_GLSL, MOVE]
			"clod": s.code = CLOD % [Gfx.ALBEDO_GLSL, MOVE]
		_sh[key] = s
	var m := ShaderMaterial.new(); m.shader = _sh[key]; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); return m

## on a phone fewer at once
func setup(S: Dictionary, phone: bool) -> void:
	R.seed = 77; name = "AirBoom"; _n = {"soft": 620 if phone else 1300, "glow": 220 if phone else 460, "clod": 120 if phone else 300}
	var q := QuadMesh.new(); q.size = Vector2(2, 2); var st := SphereMesh.new(); st.radius = 0.5; st.height = 0.8; st.radial_segments = 5; st.rings = 2
	stay = _pool(FIRES * PER, q, "soft", 5); soft = _pool(_n.soft, q, "soft", 8); glow = _pool(_n.glow, q, "add", 10); clod = _pool(_n.clod, st, "clod", 0)
	for m in mats:
		m.set_shader_parameter("sun_dir", AirbaseArt.SUN.normalized()); m.set_shader_parameter("haze", Vector3(S.fog[0], S.fog[1], S.fog[2])); m.set_shader_parameter("fogD", float(S.density)); m.set_shader_parameter("exposure", Gfx.exposure(float(S.get("exposure", 1.15))))
	_tick()
func _pool(n: int, mesh: Mesh, key: String, order: int) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, NONE)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var m := _mat(key); m.render_priority = order; mi.material_override = m; mats.push_back(m); mi.custom_aabb = AABB(Vector3(-3000, -200, -3000), Vector3(6000, 2400, 6000)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if key != "clod": mi.layers = 1 << (Gfx.MAIN_ONLY - 1)
	add_child(mi); return mm
func _tick() -> void: for m in mats: m.set_shader_parameter("now", now)
func step(dt: float) -> void: now += dt; _tick()
func clear() -> void:
	for e: Array in [[soft, _n.soft], [glow, _n.glow], [clod, _n.clod], [stay, FIRES * PER]]:
		for i in int(e[1]): (e[0] as MultiMesh).set_instance_transform(i, NONE)
	fires.clear()

## one card: where, how fast, how long it lasts, how big at first and by how much it grows (times over), its kind; `after`
## seconds from now
func soft_at(p: Vector3, v: Vector3, life: float, size: float, grow: float, kind: int, after := 0.0) -> void:
	soft.set_instance_transform(_i.soft, Transform3D(Basis(v, Vector3(now + after, life, size), Vector3(grow, R.randf(), kind)), p)); _i.soft = (_i.soft + 1) % int(_n.soft)
func glow_at(p: Vector3, v: Vector3, life: float, size: float, grow: float, kind: int, after := 0.0) -> void:
	glow.set_instance_transform(_i.glow, Transform3D(Basis(v, Vector3(now + after, life, size), Vector3(grow, R.randf(), kind)), p)); _i.glow = (_i.glow + 1) % int(_n.glow)
func clod_at(p: Vector3, v: Vector3, life: float, size: float, floor_y: float, kind: int, after := 0.0) -> void:
	clod.set_instance_transform(_i.clod, Transform3D(Basis(v, Vector3(now + after, life, size), Vector3(floor_y, R.randf(), kind)), p)); _i.clod = (_i.clod + 1) % int(_n.clod)
func _dir(up := 0.0) -> Vector3: var a := R.randf() * TAU; var y := R.randf_range(up, 1.0); var c := sqrt(maxf(0.0, 1.0 - y * y)); return Vector3(cos(a) * c, y, sin(a) * c)

## a bomb on the ground: its flash, the ball of fire, earth thrown up in a fountain, dust rolling out, black smoke after
func bomb(p: Vector3, big := 1.0, after := 0.0, fiery := 1.0) -> void:
	var few := 0.6 if int(_n.soft) < 1000 else 1.0
	glow_at(p + Vector3(0, 4, 0) * big, Vector3.ZERO, 0.20, 24.0 * big, 0.6, FLASH, after); glow_at(p + Vector3(0, 2, 0), Vector3.ZERO, 0.42, 8.0 * big, 5.0, RING, after)
	for i in int(7 * few * fiery): soft_at(p + _dir(0.1) * 1.8 * big, _dir(0.25) * R.randf_range(7, 17) * big, R.randf_range(1.0, 1.7), R.randf_range(3.6, 5.6) * big, 1.1, FIRE, after + R.randf() * 0.06)
	for i in int(11 * few):
		var d := _dir(0.72); soft_at(p + Vector3(d.x, 0.4, d.z) * 2.2 * big, d * R.randf_range(16, 40) * sqrt(big), R.randf_range(2.0, 3.3), R.randf_range(1.7, 3.4) * big, 1.5, EARTH, after + R.randf() * 0.05)
	for i in int(8 * few): var a := TAU * i / 8.0 + R.randf(); soft_at(p + Vector3(cos(a), 0.35, sin(a)) * 3.0 * big, Vector3(cos(a), 0.10, sin(a)) * R.randf_range(12, 22) * big, R.randf_range(2.6, 4.4), R.randf_range(3.0, 4.6) * big, 1.9, DUST, after + 0.05)
	for i in int(7 * few): soft_at(p + _dir(0.2) * 2.4 * big, Vector3(R.randf_range(-2, 2), R.randf_range(7, 15), R.randf_range(-2, 2)) * big, R.randf_range(5.0, 9.0), R.randf_range(3.6, 5.6) * big, 2.3, SMOKE, after + R.randf_range(0.2, 0.7))
	for i in int(12 * few): glow_at(p + Vector3(0, 1, 0), _dir(0.2) * R.randf_range(18, 46) * big, R.randf_range(0.5, 1.2), 0.26 * big, 0.0, SPARK, after)
	for i in int(13 * few): clod_at(p + Vector3(0, 0.4, 0), _dir(0.45) * R.randf_range(9, 30) * sqrt(big), R.randf_range(4.0, 7.0), R.randf_range(0.2, 0.75) * big, 0.05, 0 if R.randf() < 0.7 else 2, after)
## a thing blown out of the air (or on the ground, floor_y: where its pieces come to lie)
func burst(p: Vector3, v: Vector3, big := 1.0, floor_y := 0.0) -> void:
	var few := 0.6 if int(_n.soft) < 1000 else 1.0; var w := v * 0.35
	glow_at(p, w, 0.16, 9.0 * big, 0.5, FLASH); glow_at(p, w, 0.30, 3.0 * big, 5.0, RING)
	for i in int(6 * few): soft_at(p + _dir(-1.0) * 0.7 * big, w + _dir(-1.0) * R.randf_range(3, 9) * big, R.randf_range(0.7, 1.2), R.randf_range(1.2, 2.2) * big, 1.2, FIRE, R.randf() * 0.04)
	for i in int(5 * few): soft_at(p + _dir(-1.0) * 0.9 * big, w * 0.6 + _dir(-0.6) * R.randf_range(1, 4) * big, R.randf_range(2.6, 4.6), R.randf_range(1.5, 2.6) * big, 1.9, SMOKE, 0.05 + R.randf() * 0.2)
	for i in int(10 * few): glow_at(p, w + _dir(-1.0) * R.randf_range(10, 34) * big, R.randf_range(0.4, 1.0), 0.17 * big, 0.0, SPARK)
	for i in int(7 * few): clod_at(p, v * 0.7 + _dir(-0.3) * R.randf_range(4, 16) * big, 6.0, R.randf_range(0.18, 0.5) * big, floor_y, 1)
## a hit that does not bring it down
func spark(p: Vector3, v: Vector3) -> void:
	glow_at(p, v, 0.09, 1.5, 0.3, FLASH); soft_at(p, v * 0.8, 0.7, 0.45, 2.0, FLAK)
	for i in 3: glow_at(p, v * 0.6 + _dir(-1.0) * R.randf_range(8, 22), R.randf_range(0.2, 0.45), 0.09, 0.0, SPARK)
func flak(p: Vector3, big := 1.0) -> void: soft_at(p, Vector3.ZERO, R.randf_range(1.2, 2.0), 0.7 * big, 1.9, FLAK); glow_at(p, Vector3.ZERO, 0.07, 1.7 * big, 0.0, FLASH)
func trail(p: Vector3, size: float, life: float, dark := false) -> void: soft_at(p, Vector3(R.randf_range(-0.6, 0.6), R.randf_range(-0.2, 0.6), R.randf_range(-0.6, 0.6)), life, size, 2.4, SMOKE if dark else TRAIL)
func splash(p: Vector3, big := 1.0) -> void:
	for i in 7: var d := _dir(0.75); soft_at(p + Vector3(d.x, 0.2, d.z) * big, d * R.randf_range(7, 17) * big, R.randf_range(1.0, 1.7), R.randf_range(0.8, 1.6) * big, 1.6, SPRAY)

## something burns there from now on (or no more): a pillar of black smoke, flames at its foot. big: how wide; since: it has
## burnt so long already
func burn(key: String, p: Vector3, big := 1.0, since := 0.0) -> void:
	if fires.has(key) or fires.size() >= FIRES: return
	var used: Array = fires.values(); var slot := 0
	while used.has(slot): slot += 1
	fires[key] = slot
	for i in PER:
		var at := slot * PER + i; var seed := (i % 24 + R.randf_range(0.1, 0.9)) / 24.0
		if i < 24: stay.set_instance_transform(at, Transform3D(Basis(Vector3(R.randf_range(-1, 1), R.randf_range(8.0, 11.0), R.randf_range(-1, 1)) * sqrt(big), Vector3(now - since, 17.0, R.randf_range(2.6, 4.2) * big), Vector3(4.2, seed, 10 + SMOKE)), p + Vector3(R.randf_range(-2, 2), 1.5, R.randf_range(-2, 2)) * big))
		else: stay.set_instance_transform(at, Transform3D(Basis(Vector3(0, R.randf_range(2.0, 4.6), 0) * big, Vector3(now - since, R.randf_range(0.8, 1.3), R.randf_range(1.6, 3.0) * big), Vector3(0.2, R.randf(), 10 + FLAME)), p + Vector3(R.randf_range(-3, 3), R.randf_range(0.6, 1.8), R.randf_range(-3, 3)) * big))
func quench(key: String) -> void:
	if not fires.has(key): return
	for i in PER: stay.set_instance_transform(int(fires[key]) * PER + i, NONE)
	fires.erase(key)
