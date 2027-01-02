class_name NightLook
extends Node3D
## What is to be seen of the flares over 최종장2's coast (1.121.0, NightSky keeps them): the star itself and the glare round it, the
## parachute it hangs from, lit from below, and the smoke it leaves, a long slanting thread, gold by the flare and grey further up,
## that goes on drifting a while after the flare has gone out. And the lamps the aeroplanes are lit by (FLYER, a render layer of
## their own): one stands where each of the night's lights is, so that a plane gets it from the side it is really on; the stage's
## one moon has the way it comes to the guns.

const FLYER := 9            # the render layer of what flies in the night: lit by the lamps here and not by the stage's moon
const REACH := 1500.0       # how far these lamps reach
const EVEN := 700.0         # ...falling off by the way, not by its square, and as bright as they are so far off (m): beside a flare an aeroplane stood out as if by day
const CHUTE := 9.0; const WIDE := 3.6      # how far over its flare the parachute is, and half how wide (m)
const TRAIL_T := 26.0       # how long a piece of the smoke is seen (s)
const N := 20               # flares, burning ones and those whose smoke still hangs there
const CATCH := 48           # so many of those that fly can catch the light at once

const HEAD := """
uniform float now = 0.0; uniform float gleam = 1.0; uniform vec3 haze_now = vec3(0.01); uniform vec3 sky_now = vec3(0.03); uniform vec3 l_at[8]; uniform vec3 l_col[8]; uniform int l_n = 0;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; global uniform float yard_fog_density;
float clear_air(float d) { return exp(-pow(yard_fog_density * d, 2.0)); }
"""
## INSTANCE_CUSTOM: how bright, its own number, how long it has burned, how long since it went out
const STAR := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
varying vec2 vP; varying flat vec4 vI; varying flat float vS;
%s
%s
void vertex() {
	vec4 mv = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0); float d = length(mv.xyz); vP = UV * 2.0 - 1.0; vI = INSTANCE_CUSTOM; float s = vI.x > 0.0 ? max(64.0, d * 0.085) : 0.0; vS = s / max(d, 1.0);
	mv.xy += vP * s; mv.z += min(4.0, -mv.z * 0.2); VERTEX = mv.xyz; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float r = length(vP); if (r >= 1.0) discard; float px = fwidth(vP.x); float m = 64.0 * r; float a = atan(vP.y, vP.x); float n = texture(noise_tex, vec2(a * 0.35 + vI.y * 7.0, now * 0.9 + vI.y)).b;
	float core = exp(-pow(m / max(1.9, px * 64.0 * 1.2), 2.0)); float near_ = exp(-m / 3.6) * (0.8 + 0.6 * n); float wide = exp(-m / 13.0) * (0.75 + 0.5 * n); float fog_ = exp(-m / 30.0);
	vec3 c = (vec3(1.0, 0.97, 0.88) * core * 9.0 + vec3(1.0, 0.80, 0.46) * near_ * 0.9 + vec3(1.0, 0.62, 0.27) * wide * 0.16 + vec3(1.0, 0.56, 0.24) * fog_ * 0.035) * vI.x * mix(1.0, gleam, 0.5); ALBEDO = albedo_of(c * smoothstep(1.0, 0.7, r));
}
"""
const CANOPY := """
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
varying flat vec4 vI; varying vec3 vN; varying float vD; varying vec2 vU;
%s
%s
void vertex() { vI = INSTANCE_CUSTOM; float sw = sin(vI.z * 0.9 + vI.y * 20.0) * 0.10; if (vI.x <= 0.0 && vI.w > 1.5) VERTEX = vec3(0.0); VERTEX.xz += vec2(sw, cos(vI.z * 0.7 + vI.y * 9.0) * 0.08) * VERTEX.y * step(0.5, VERTEX.y); vN = NORMAL; vU = UV; vD = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }
void fragment() {
	float gore = abs(fract(vU.x * 6.0) - 0.5) * 2.0; float seam = smoothstep(0.90, 1.0, gore); vec3 cloth = mix(vec3(0.92, 0.80, 0.52), vec3(0.74, 0.60, 0.36), seam) * (0.62 + 0.38 * vU.y); if (vU.y > 1.5) cloth = vec3(0.55, 0.45, 0.3);
	float fade_ = clamp(1.0 - vI.w * 1.2, 0.0, 1.0); vec3 c = cloth * (vec3(1.0, 0.80, 0.50) * 1.25 * vI.x * (FRONT_FACING ? 0.62 : 1.0) + sky_now * 0.8); ALBEDO = albedo_of(mix(haze_now, c, clear_air(vD) * (0.4 + 0.6 * fade_)));
}
"""
const TRAIL := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
varying vec2 vU; varying float vA; varying vec3 vE; varying flat vec4 vI; varying float vD; varying float vS;
const float LONG = 26.0; const vec3 REL = vec3(0.35, 5.0, 2.2); const vec3 WITH = vec3(1.25, 0.4, 6.6);      // (how fast the smoke falls behind its flare; how fast it goes with the wind)
%s
%s
vec3 along(vec3 o, float s, float seed) { float g = pow(s, 1.25) * 0.10; return o + REL * s + vec3(sin(s * 0.55 + seed * 30.0) + 0.5 * sin(s * 1.7 + seed * 11.0), 0.3 * sin(s * 0.8 + seed * 5.0), cos(s * 0.47 + seed * 17.0) + 0.5 * cos(s * 1.4 + seed * 23.0)) * g; }
void vertex() {
	vI = INSTANCE_CUSTOM; float end = min(vI.z, LONG); float s = end * UV.y * UV.y; vec3 o = MODEL_MATRIX[3].xyz + WITH * vI.w; vec3 a = along(o, s, vI.y); vec3 b = along(o, s + 0.15, vI.y); vec4 va = VIEW_MATRIX * vec4(a, 1.0); vec4 vb = VIEW_MATRIX * vec4(b, 1.0);
	vec2 dir = normalize(va.xy / -va.z - vb.xy / -vb.z + vec2(1e-7)); float w = 0.55 + 0.62 * pow(s, 0.85) + 0.25 * vI.w; w = max(w, -va.z * 0.0009); va.xy += vec2(-dir.y, dir.x) * (UV.x * 2.0 - 1.0) * w; vD = length(va.xyz); vU = vec2(UV.x * 2.0 - 1.0, s); vS = w;
	float old = s + vI.w; vA = smoothstep(0.0, 0.5, s) * exp(-old / 11.0) * smoothstep(1.0, 0.82, UV.y) * (vI.w > 0.0 ? 0.9 : 1.0) * step(vI.w, LONG) * step(0.05, vI.z);
	vec3 e = sky_now * 1.1; for (int i = 0; i < l_n; i++) { vec3 d = l_at[i] - a; e += l_col[i] / (dot(d, d) + 5200.0) * 0.10; } vE = e; VERTEX = va.xyz; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float n = texture(noise_tex, vec2(vU.x * 0.10 * vS + vI.y * 3.0, vU.y * 0.23 + vI.y * 9.0)).b * 0.55 + texture(noise_tex, vec2(vU.x * 0.30 * vS + vI.y, vU.y * 0.71 - now * 0.02)).b * 0.45; float side = 1.0 - pow(abs(vU.x), 1.6);
	float a = smoothstep(0.24, 0.72, side * 0.62 + (n - 0.42) * 1.15) * vA * 0.62; if (a < 0.004) discard; vec3 c = vec3(0.62, 0.58, 0.53) * vE * (0.75 + 0.5 * n); ALBEDO = albedo_of(mix(haze_now, c, 0.15 + 0.85 * clear_air(vD))); ALPHA = a;
}
"""
## a thing far off that flies in a flare's light: a pale stroke as long as its wings are from here, never thinner than a dot of the
## screen, so that the eye finds it where its body alone would be less than one. x of its place: half its wings; INSTANCE_CUSTOM: how bright, its own number
const GLINT := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
varying vec2 vP; varying flat vec4 vI; varying flat vec2 vL; varying flat float vD;
%s
%s
void vertex() {
	vI = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz; vec3 w = MODEL_MATRIX[0].xyz; vec4 a = VIEW_MATRIX * vec4(o - w, 1.0); vec4 b = VIEW_MATRIX * vec4(o + w, 1.0); vec4 c = 0.5 * (a + b); vD = length(c.xyz);
	float px = -2.0 * c.z / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y); float r = max(px * 0.95, length(w) * 0.045); vec2 to = b.xy - a.xy; float l = 0.5 * length(to); vec2 dir = l > 1e-4 ? to / (2.0 * l) : vec2(1.0, 0.0);
	vL = vec2(l, r); vP = (UV * 2.0 - 1.0) * vec2(l + r * 2.4, r * 2.4) * step(0.001, vI.x); c.xy += dir * vP.x + vec2(-dir.y, dir.x) * vP.y; VERTEX = c.xyz; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec2 q = vec2(max(abs(vP.x) - vL.x, 0.0), vP.y) / vL.y; float hot = pow(max(0.0, sin(now * (1.1 + 0.7 * vI.y) + vI.y * 40.0)), 24.0); float body = 1.0 - 0.45 * smoothstep(0.0, 1.0, abs(vP.x) / max(vL.x, 1e-3));
	ALBEDO = albedo_of(vec3(1.0, 0.83, 0.56) * exp(-dot(q, q) * 1.1) * body * vI.x * (0.8 + 1.1 * hot * gleam) * clear_air(vD));
}
"""
var star: MultiMesh; var canopy: MultiMesh; var trail: MultiMesh; var glint: MultiMesh
var mats: Array[ShaderMaterial] = []
var lamps: Array[OmniLight3D] = []
var _seen: Array = []      # [flare, its last place, its number, its age, power, since it went out (0: burning)]
static var _sh := {}
static func forget() -> void: _sh.clear()

func setup(lo: bool) -> void:
	name = "Night"; var q := QuadMesh.new(); q.size = Vector2(2, 2)
	trail = _pool(_ribbon(14 if lo else 26), TRAIL, 6); canopy = _pool(_chute(), CANOPY, 0); star = _pool(q, STAR, 11); glint = _pool(q, GLINT, 10, CATCH)
	for i in 4 if lo else CoastArt.MOST:
		var l := OmniLight3D.new(); l.omni_range = REACH; l.omni_attenuation = 1.0; l.light_cull_mask = 1 << (FLYER - 1); l.shadow_enabled = false; l.visible = false; add_child(l); lamps.push_back(l)
func _pool(mesh: Mesh, code: String, order: int, most := N) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = most; mm.visible_instance_count = 0      # (colours too, all white: with custom data alone the light renderer reads both as nought)
	for i in most: mm.set_instance_color(i, Color.WHITE)
	if not _sh.has(code): var s := Shader.new(); s.code = code % [Gfx.ALBEDO_GLSL, HEAD]; _sh[code] = s
	var m := ShaderMaterial.new(); m.shader = _sh[code]; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.render_priority = order; mats.push_back(m)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-3000, -100, -3000), Vector3(6000, 1500, 6000)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.layers = 1 << (Gfx.MAIN_ONLY - 1); add_child(mi); return mm

## a strip of n pieces: u across it, v along it
static func _ribbon(n: int) -> ArrayMesh:
	var vs := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for i in n + 1:
		for u in 2: vs.push_back(Vector3(u, float(i) / n, 0)); uv.push_back(Vector2(u, float(i) / n))
		if i < n: var o := i * 2; ix.append_array([o, o + 1, o + 3, o, o + 3, o + 2])
	return _made(vs, uv, ix)
## a round canopy of twelve gores, open at the crown, and its lines down to the flare at the origin
static func _chute() -> ArrayMesh:
	var vs := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var n := 24; var rows := 5
	for j in rows + 1:
		var a := lerpf(0.10, PI * 0.5, float(j) / rows); var r := sin(a) * WIDE; var h := CHUTE + cos(a) * WIDE * 0.62
		for i in n + 1: var t := TAU * i / n; var g := 1.0 - 0.05 * absf(sin(t * 6.0)) * j / rows; vs.push_back(Vector3(cos(t) * r * g, h, sin(t) * r * g)); uv.push_back(Vector2(float(i) / n * 2.0, 1.0 - 0.7 * float(j) / rows))
	for j in rows:
		for i in n: var o := j * (n + 1) + i; ix.append_array([o, o + 1, o + n + 2, o, o + n + 2, o + n + 1])
	for i in 6:
		var t := TAU * i / 6.0; var p := Vector3(cos(t) * WIDE * 0.96, CHUTE, sin(t) * WIDE * 0.96); var s := Vector3(-sin(t), 0, cos(t)) * 0.03; var o := vs.size()
		for v: Vector3 in [p - s, p + s, s, -s]: vs.push_back(v); uv.push_back(Vector2(0.25, 2.0))
		ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	return _made(vs, uv, ix)
static func _made(vs: PackedVector3Array, uv: PackedVector2Array, ix: PackedInt32Array) -> ArrayMesh:
	var ns := PackedVector3Array(); ns.resize(vs.size()); ns.fill(Vector3.UP); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

## the flares as they are now, and the smoke of those gone out; the lamps for what flies
func step(night: NightSky, dt: float) -> void:
	for f in night.flares:
		var had := false
		for q: Array in _seen: if is_same(q[0], f): q[1] = f.at; q[3] = f.age; q[5] = 0.0; q[6] = f.k; had = true; break
		if not had:
			if _seen.size() >= N: _seen.pop_front()
			_seen.push_back([f, f.at, f.seed, f.age, f.power, 0.0, f.k])
	var i := 0
	while i < _seen.size():
		var q: Array = _seen[i]
		if q[0] == null or not night.flares.has(q[0]): q[0] = null; q[5] += dt; q[6] = 0.0
		if q[5] > TRAIL_T: _seen.remove_at(i)
		else: i += 1
	var n := _seen.size()
	for j in n:
		var q: Array = _seen[j]; var t := Transform3D(Basis.IDENTITY, q[1]); var c := Color(q[6] * sqrt(q[4]), q[2], q[3], q[5])
		for mm: MultiMesh in [star, canopy, trail]: mm.set_instance_transform(j, t); mm.set_instance_custom_data(j, c)
	for mm: MultiMesh in [star, canopy, trail]: mm.visible_instance_count = n
	var g := 0.45 if bool(Store.settings.get("flashLess", false)) else 1.0
	for m in mats: m.set_shader_parameter("now", night.tide); m.set_shader_parameter("gleam", g)
	for k: String in ["l_at", "l_col", "l_n", "sky_now", "haze_now"]: for m in mats: m.set_shader_parameter(k, CoastArt._told.get(k))
	for j in lamps.size():
		var l := lamps[j]; l.visible = j < night.list.size()
		if l.visible: var c: Vector3 = night.list[j][1]; var k := maxf(c.x, maxf(c.y, c.z)); l.position = night.list[j][0]; l.light_color = World.lin(Color(c.x / k, c.y / k, c.z / k)); l.light_energy = k / EVEN
func clear() -> void: _seen.clear(); glint.visible_instance_count = 0
## number i of those that catch the light now, and how many they are
func caught(i: int, at: Vector3, wing: Vector3, k: float, own: float) -> void: glint.set_instance_transform(i, Transform3D(Basis(wing, Vector3.UP, Vector3.BACK), at)); glint.set_instance_custom_data(i, Color(k, own, 0.0, 1.0))

## the rounds in the air once more, as the sea shows them: each a red thread in the water, broken by the waves. Every point of a round's streak is
## laid where the eye would see it in a flat sea (W = C + (M - C) * C.y / (C.y + y)), a little over the water, stretched as the swell stretches it
const MIRROR := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform float now; uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; global uniform float yard_fog_density; varying vec2 vP; varying float vK; varying vec3 vW; varying float vF;
%s
vec3 down(vec3 p, vec3 c) { float y = max(p.y, 0.0); vec3 m = vec3(p.x, -y, p.z); return c + (m - c) * (c.y / max(c.y + y, 0.1)); }
void vertex() {
	vec3 P = MODEL_MATRIX[3].xyz; vec3 D = MODEL_MATRIX[0].xyz; vec3 T = MODEL_MATRIX[1].xyz; vec3 S = MODEL_MATRIX[2].xyz; vec3 C = INV_VIEW_MATRIX[3].xyz;
	float age = now - T.x; float on = (T.y > 0.0 && age >= 0.0 && age < T.y && C.y > 0.5) ? 1.0 : 0.0; float s1 = T.z * age; float s0 = max(0.0, s1 - S.x * 1.6);
	vec3 a = down(P + D * s0, C); vec3 b = down(P + D * s1, C); a.y = 0.35; b.y = 0.35; vec3 p = mix(a, b, UV.y); float far = distance(p, C); vec2 side = normalize(vec2(-(p.z - C.z), p.x - C.x)); float w = max(S.y * 3.0, far * 0.0016) * on; p.xz += side * (UV.x * 2.0 - 1.0) * w; p.xz += normalize(p.xz - C.xz) * (UV.y - 0.5) * far * 0.02;
	vP = vec2(UV.x * 2.0 - 1.0, UV.y); vK = S.z; vW = p; vF = exp(-pow(yard_fog_density * far, 2.0)) * on; VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float n = texture(noise_tex, vW.xz * vec2(0.031, 0.047) + now * vec2(0.013, 0.021)).b * 0.6 + texture(noise_tex, vW.xz * 0.17 - now * 0.05).b * 0.4; vec3 hot = vK > 1.5 ? vec3(0.45, 1.0, 0.42) : vec3(1.0, 0.36, 0.11);
	float a = exp(-vP.x * vP.x * 2.2) * smoothstep(0.0, 0.4, vP.y) * smoothstep(1.0, 0.9, vP.y) * smoothstep(0.40, 0.62, n); ALBEDO = albedo_of(hot * a * vF * (vK > 0.5 ? 0.55 : 0.30));
}
"""
func mirror(seat: Flak) -> void:
	if lamps.size() < CoastArt.MOST: return      # (낮음: without)
	if not _sh.has("mirror"): var s := Shader.new(); s.code = MIRROR % Gfx.ALBEDO_GLSL; _sh["mirror"] = s
	var m := ShaderMaterial.new(); m.shader = _sh.mirror; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.render_priority = 3; seat.also.push_back(m)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = seat.tr; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-3000, -200, -3000), Vector3(6000, 2600, 6000)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.layers = 1 << (Gfx.MAIN_ONLY - 1); add_child(mi)

