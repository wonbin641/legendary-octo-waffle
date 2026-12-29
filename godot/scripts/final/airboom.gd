class_name AirBoom
extends Node3D
## What goes up in 최종장1 (1.110.0): bombs on the field, drones blown out of the air, the smoke over what burns, flak
## puffs, the trails behind missiles and falling planes, the flash at the gun. Every puff is one card of one MultiMesh that
## is told once where it starts, how it flies and when, and goes its way by itself on the graphics card (its transform's
## twelve numbers say it: MOVE), so a whole bombing costs no work a frame. `now` is its own clock: it stands while the fight
## does. Soft (blend) and glowing (add) ones apart, and the clods of earth, which are solid. You sit in the middle of it: the wind
## takes the smoke of what burns north of you away from you, what drifts right before your eyes thins out (and is not drawn), and
## no flash, however near, is wider than a third of what you see.

const FIRE := 0; const SMOKE := 1; const EARTH := 2; const FLAK := 3; const SPRAY := 4; const TRAIL := 5; const FLAME := 6; const DUST := 7; const JET := 8; const REEK := 9; const PALL := 20; const WAKE := 21; const FUME := 22      # the soft ones (10 more: over and over, from its beginning on; PALL: the haze that hangs over it all; WAKE, FUME: what tracks raise off the ground and an engine's smoke, without an edge and little brighter than the ground)
const FLASH := 0; const SPARK := 1; const RING := 2; const GLOW := 3                                                          # the glowing ones
var now := 100.0; var gleam := 1.0
var soft: MultiMesh; var glow: MultiMesh; var clod: MultiMesh; var stay: MultiMesh
var mats: Array[ShaderMaterial] = []
var _i := {"soft": 0, "glow": 0, "clod": 0}
var _n := {}
var R := RandomNumberGenerator.new()
var fires := {}                # what burns: key -> its place in `stay` (PER of them each)
const SMOKES := 15             # a fire's puffs of smoke (at a height five or six of them lie one over the other: more is only more to draw)
const PER := SMOKES + 9        # ...and nine of flame
const FIRES := 16
const NONE := Transform3D(Basis(Vector3.ZERO, Vector3(0, -1, 0), Vector3.ZERO), Vector3.ZERO)

const MOVE := """
uniform float now; uniform vec2 wind = vec2(2.0, -1.6); uniform bool night = false; uniform vec3 l_at[8]; uniform vec3 l_col[8]; uniform int l_n = 0; uniform vec3 sky_now = vec3(0.03); uniform float gleam = 1.0; uniform float exposure = 1.0; uniform vec3 haze = vec3(0.7); uniform float fogD = 0.001;
"""
const SOFT := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform vec3 sun_dir;
varying vec2 vP; varying flat vec4 vI; varying float vF; varying float vY; varying vec3 vL; varying flat float vN; varying flat vec3 vS; varying flat vec3 vK;     // (vS, vK: what the sky and what the sun give, as shown; vI: how far on, its own number, its kind, its age: flat, or a pixel here and there gets a kind a millionth off, and is another's colour)
%s
%s
%s
// what smoke takes of a light close by: as it comes up to 0.8, never over 1.4, and whiter the more there is of it, but always with more red than green
// (cut off channel by channel it was white, and at its edges, which the tone curve cannot show, an acid green)
// what it throws back of the lights of the night: a good part of one flare's, hardly more of eight, and a flame's own when that is right beside it
// (all of it, and with eight flares up white smoke was brighter than the snow, and orange where it was thin: a wall of fire behind every missile)
vec3 murk(vec3 e) { float m = max(e.r, max(e.g, e.b)); float by = max(0.0, m - 2.5); return e * (0.17 / (0.25 + m) + 0.02 * by * by / (0.01 + m)); }
vec3 soft_top(vec3 e) { float m = max(e.r, max(e.g, e.b)); if (m < 0.8) return e; e = mix(e / m, vec3(1.0, 0.80, 0.56), smoothstep(1.0, 40.0, m)); return e * (0.8 + (m - 0.8) / (1.0 + (m - 0.8) / 0.6)); }
void vertex() {
	vec3 P = MODEL_MATRIX[3].xyz; vec3 V = MODEL_MATRIX[0].xyz; vec3 D = MODEL_MATRIX[1].xyz; vec3 Q = MODEL_MATRIX[2].xyz;
	float kind = Q.z; float age = now - D.x; float life = D.y; float seed = Q.y;
	bool loop = kind > 9.5 && kind < 19.5; if (loop) { kind -= 10.0; age -= seed * life; if (age > 0.0) age = mod(age, life); }
	if (loop && kind == 1.0 && age > 0.0) age = life * pow(age / life, 1.6);     // (a fire's smoke gathers over it, slow, and quickens as it goes up: puffs a second apart from the first would be balls with sky between them)
	float k = age / max(life, 0.001); float s = D.z;
	if (life <= 0.0 || age < 0.0 || k >= 1.0) { s = 0.0; }
	float drag = kind == 2.0 ? 0.45 : (kind == 6.0 ? 0.6 : 1.5); vec3 p = P + V * (1.0 - exp(-drag * age)) / drag;
	if (kind == 2.0) p.y -= 5.6 * age * age; else if (kind == 0.0) p.y += 5.0 * age; else if (kind == 1.0) p.y += (loop ? 3.9 : 1.6) * age; else if (kind == 9.0) p.y += 1.9 * age;
	float wk = kind == 6.0 ? 0.15 : (kind == 2.0 ? 0.2 : 1.0); p.xz += wind * age * wk * min(1.0, 0.25 + age * 0.12);
	p += vec3(sin(seed * 41.0 + age * 0.7), 0.0, cos(seed * 23.0 + age * 0.6)) * 0.12 * s * k;
	s *= 1.0 + Q.x * (1.0 - exp(-2.6 * k)) / 0.926; if (kind == 6.0) s *= 1.0 - 0.65 * k;
	vN = kind == 20.0 ? 1.0 : smoothstep(0.40, 1.15, length((VIEW_MATRIX * vec4(p, 1.0)).xyz) / max(s, 0.01)); if (vN < 0.02 && kind != 8.0) s = 0.0;
	vec2 c = (UV * 2.0 - 1.0); vP = c; vec3 sun = sun_dir; vS = vec3(0.92, 0.98, 1.08); vK = vec3(1.10, 0.98, 0.82);
	if (night) {      // (최종장2: no sun; what burns out there, each from where it is, NightSky)
		vec3 a = sky_now * 1.2; vec3 b = vec3(0.0); vec3 to = vec3(0.0, 0.001, 0.0); for (int i = 0; i < l_n; i++) { vec3 q = l_at[i] - p; float r2 = dot(q, q) + 60.0; vec3 e = l_col[i] / r2; b += e; to += q * (inversesqrt(r2) * (e.r + e.g)); } b = murk(b); a += b * 0.22;
		sun = normalize(to); vS = 2.0 * pow(soft_top(a), vec3(0.4545)); vK = pow(soft_top(b), vec3(0.4545));
	}
	vL = (VIEW_MATRIX * vec4(sun, 0.0)).xyz;
	if (kind == 8.0) {   // earth thrown up in a jet: from the ground it left to where its head has got
		float f = (1.0 - exp(-1.15 * age)) / 1.15; vec3 head = P + V * f; head.y -= 3.4 * age * age; vec3 foot = P + V * f * 0.05; float t = c.y * 0.54 + 0.5; vec4 fa = VIEW_MATRIX * vec4(foot, 1.0); vec4 fb = VIEW_MATRIX * vec4(head, 1.0);
		vec2 ax = fb.xy - fa.xy; float len = length(ax); vec2 dir = len > 0.02 ? ax / len : vec2(0.0, 1.0); vec2 pr = vec2(dir.y, -dir.x); float wd = D.z * (0.30 + 0.95 * (1.0 - exp(-1.6 * age))) * (s > 0.0 ? 1.0 : 0.0); vN = smoothstep(0.5, 1.6, length(mix(fa.xyz, fb.xyz, 0.4)) / max(wd, 0.01));
		vec4 mj = mix(fa, fb, t); mj.xy += pr * c.x * wd; vY = mix(foot.y, head.y, t); vF = exp(-pow(fogD * length(mj.xyz), 2.0)); vI = vec4(k, seed, kind, age); vL = vec3(dot(vL.xy, pr), dot(vL.xy, dir), vL.z); VERTEX = s > 0.0 ? mj.xyz : vec3(0.0); 
	} else {
	float a = seed * 6.28318 + age * (seed - 0.5) * 0.9; if (kind != 6.0) c = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * c;
	vec4 mv = VIEW_MATRIX * vec4(p, 1.0); vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	vY = p.y + dot(vec3(c, 0.0), up) * s; mv.xy += c * s; mv.z += min(s * 0.5, -mv.z * 0.2); vF = exp(-pow(fogD * length(mv.xyz), 2.0));
	vI = vec4(k, seed, kind, age); if (kind != 6.0) vL.xy = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))) * vL.xy; VERTEX = mv.xyz;
	}
}
void fragment() {
	vec2 d = vP; float r = length(d); float k = vI.x; float seed = vI.y; float kind = vI.z; float age = vI.w; vec3 col; float a; if (r >= 1.0 && kind != 8.0) discard;
	if (kind == 8.0) {   // (streaks along the way it flew, a ragged head, falling apart as it hangs)
		float t = d.y * 0.5 + 0.5; float st = texture(noise_tex, vec2(d.x * 0.23 + seed * 7.3, t * 0.055 - age * 0.012 + seed * 3.0)).b; float fi = texture(noise_tex, vec2(d.x * 0.62 + seed * 2.1, t * 0.34 - age * 0.05 + seed)).b; float f2 = texture(noise_tex, vec2(d.x * 1.7 + seed, t * 1.1 - age * 0.03)).b;
		float w = mix(0.30, 0.98, smoothstep(0.0, 0.8, t)); float side = 1.0 - smoothstep(w * 0.35, w, abs(d.x) + (fi - 0.5) * 0.9); float tip = 0.50 + 1.05 * (st - 0.30); float end = 1.0 - smoothstep(tip - 0.22, tip + 0.05, t + (f2 - 0.5) * 0.25);
		float n = st * 0.42 + fi * 0.36 + f2 * 0.22; float er = 0.24 + 0.42 * k; a = side * end * smoothstep(er, er + 0.24, n + 0.16) * (1.0 - smoothstep(0.50, 1.0, k));
		vec3 nn = normalize(vec3(d.x + (fi - 0.5) * 2.2, (f2 - 0.5) * 1.6 + 0.2, sqrt(max(0.05, 1.0 - d.x * d.x)))); float lit = clamp(dot(nn, normalize(vL)) * 0.6 + 0.42, 0.0, 1.0) * (0.45 + 1.1 * n);
		col = mix(vec3(0.155, 0.122, 0.088), vec3(0.40, 0.325, 0.235), smoothstep(0.1, 0.8, k) * 0.6 + 0.25 * t) * (0.42 * vS + 1.05 * lit * vK);
		col += vec3(1.0, 0.44, 0.10) * pow(max(0.0, 1.0 - k * 6.0), 2.0) * (1.0 - t) * 1.1; a *= 0.97;
	} else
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
		if (kind == 1.0) { base = mix(vec3(0.105, 0.100, 0.098), vec3(0.34, 0.325, 0.31), smoothstep(0.0, 0.9, k)); op = 0.92 * smoothstep(0.0, 0.025, k) * pow(1.0 - k, 1.35); }
		else if (kind == 2.0) { base = vec3(0.42, 0.335, 0.235); op = 0.95 * (1.0 - smoothstep(0.55, 1.0, k)); }
		else if (kind == 9.0) { base = mix(vec3(0.165, 0.140, 0.115), vec3(0.50, 0.455, 0.395), smoothstep(0.0, 0.75, k)); op = 0.88 * smoothstep(0.0, 0.05, k) * pow(1.0 - k, 1.05); }
		else if (kind == 20.0) { base = vec3(0.47, 0.445, 0.415); op = 0.36 * smoothstep(0.0, 0.22, k) * (1.0 - smoothstep(0.55, 1.0, k)); a = smoothstep(1.0, 0.25, r) * (0.35 + 1.1 * n); lit = 0.55 * lit + 0.25; }
		else if (kind > 20.5) { base = kind < 21.5 ? vec3(0.250, 0.193, 0.135) : vec3(0.200, 0.198, 0.200); op = (kind < 21.5 ? 0.62 : 0.48) * smoothstep(0.0, 0.10, k) * pow(1.0 - k, 1.4); a = smoothstep(1.0, 0.10, r) * (0.25 + 1.25 * n); lit = 0.55 * lit + 0.25; }
		else if (kind == 7.0) { base = vec3(0.66, 0.585, 0.47); op = 0.62 * smoothstep(0.0, 0.08, k) * pow(1.0 - k, 1.2); }
		else if (kind == 3.0) { base = vec3(0.24, 0.235, 0.235); op = 0.85 * pow(1.0 - k, 1.3); }
		else if (kind == 4.0) { base = vec3(0.92, 0.95, 0.97); op = 0.8 * pow(1.0 - k, 1.1); }
		else if (kind == 5.0) { base = vec3(0.86, 0.86, 0.86); op = 0.62 * smoothstep(0.0, 0.03, k) * pow(1.0 - k, 1.25); }
		else { base = vec3(0.13, 0.12, 0.115); op = 0.96 * (1.0 - smoothstep(0.62, 1.0, k)); }
		col = base * (0.50 * vS + 0.95 * lit * vK);
		if (kind == 0.0) { float heat = clamp(1.55 - k * 3.4 + (n - 0.5) * 1.8 - r * 0.35, 0.0, 1.6); vec3 f = mix(vec3(0.55, 0.09, 0.015), vec3(1.0, 0.46, 0.09), smoothstep(0.10, 0.55, heat)); f = mix(f, vec3(1.0, 0.88, 0.55), smoothstep(0.55, 1.10, heat)); f = mix(f, vec3(1.0, 0.985, 0.92), smoothstep(1.1, 1.5, heat)); col = mix(col, f, smoothstep(0.02, 0.34, heat)); }
		if (kind == 1.0) col += vec3(0.42, 0.13, 0.03) * pow(max(0.0, 1.0 - k * 7.0), 2.0) * n;
		a *= op;
	}
	a *= smoothstep(-0.1, 1.6, vY) * vN; col = mix(haze, col, 0.12 + 0.88 * vF); if (a <= 0.004) discard; if (night) col *= min(1.0, 0.96 / max(col.r, max(col.g, col.b)));
	ALBEDO = albedo_of(unshow(clamp(col, 0.0, 1.0))); ALPHA = clamp(a, 0.0, 1.0);
}
"""
const ADD := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; varying vec2 vP; varying flat vec3 vI; varying float vF;
%s
%s
void vertex() {
	vec3 P = MODEL_MATRIX[3].xyz; vec3 V = MODEL_MATRIX[0].xyz; vec3 D = MODEL_MATRIX[1].xyz; vec3 Q = MODEL_MATRIX[2].xyz;
	float age = now - D.x; float k = age / max(D.y, 0.001); float s = D.z; if (D.y <= 0.0 || age < 0.0 || k >= 1.0) s = 0.0;
	vec3 p = P + V * (1.0 - exp(-1.1 * age)) / 1.1; vec2 c = UV * 2.0 - 1.0; vP = c; vec4 mv; if (Q.z == 0.0 || Q.z == 3.0) s = min(s, length((VIEW_MATRIX * vec4(p, 1.0)).xyz) * 0.42);
	if (Q.z == 1.0) {   // a spark: drawn out along the way it flies
		p.y -= 4.9 * age * age; vec3 v = V * exp(-1.1 * age) - vec3(0.0, 9.8 * age, 0.0); vec4 a = VIEW_MATRIX * vec4(p, 1.0); vec3 w = (VIEW_MATRIX * vec4(v, 0.0)).xyz; vec2 dir = normalize(w.xy + vec2(1e-4)); float len = s * (1.0 + length(w.xy) * 0.10);
		mv = a; mv.xy += dir * c.y * len + vec2(-dir.y, dir.x) * c.x * s * 0.6;
	} else { mv = VIEW_MATRIX * vec4(p, 1.0); mv.xy += c * s * (1.0 + Q.x * k); mv.z += min(s * 0.3, -mv.z * 0.2); }
	vF = exp(-pow(fogD * length(mv.xyz), 2.0)); vI = vec3(k, Q.y, Q.z); VERTEX = mv.xyz;
}
void fragment() {
	float r = length(vP); float k = vI.x; vec3 c = vec3(0.0);
	if (vI.z == 0.0) {   // (ragged: tongues of it further out than others)
		vec2 u = vP / max(r, 0.001); float n = texture(noise_tex, u * 0.13 + vP * 0.12 + vI.y * 5.0).b * 0.6 + texture(noise_tex, u * 0.20 + vP * 0.42 + vI.y * 9.0).b * 0.4; float q = r * (0.45 + 1.35 * n); c = (vec3(1.0, 0.62, 0.26) * exp(-q * q * 7.5) * 1.0 + vec3(1.0, 0.90, 0.72) * exp(-q * q * 34.0) * 1.7) * pow(1.0 - k, 1.5) * gleam * smoothstep(1.0, 0.6, r);
	}
	else if (vI.z == 1.0) c = vec3(1.0, 0.62, 0.24) * exp(-vP.x * vP.x * 5.0) * smoothstep(1.0, 0.2, abs(vP.y)) * (1.0 - k) * 1.6;
	else if (vI.z == 2.0) c = vec3(0.75, 0.80, 0.88) * exp(-pow((r - 0.84) / 0.09, 2.0)) * pow(1.0 - k, 2.0) * 0.13;
	else c = vec3(1.0, 0.60, 0.26) * exp(-r * r * 6.0) * pow(1.0 - k, 1.4) * 0.42 * gleam;
	c *= smoothstep(1.0, 0.92, r) * mix(0.35, 1.0, vF);
	ALBEDO = albedo_of(c);
}
"""
const CLOD := """
shader_type spatial;
render_mode diffuse_burley, specular_disabled, skip_vertex_transform, cull_disabled;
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
void fragment() { ALBEDO = albedo_of(vC); ROUGHNESS = 1.0; HAZE }
"""
static var _sh := {}
static func _mat(key: String) -> ShaderMaterial:
	if not _sh.has(key):
		var s := Shader.new()
		match key:
			"soft": s.code = SOFT % [Gfx.ALBEDO_GLSL, MOVE, Gfx.UNSHOW_GLSL]
			"add": s.code = ADD % [Gfx.ALBEDO_GLSL, MOVE]
			"clod": s.code = CLOD % [Gfx.ALBEDO_GLSL + AirbaseArt.HAZE_GLSL, MOVE]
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
## on 최종장2's coast ((다음 버전)): the wind from the sea, and no sun: every puff lit by what burns in the night (NightSky tells it each step)
var dark := false
## whoever wants to know of all that goes off: (where, how big, how long from now). NightRaid: it lights up the sea
var told := Callable()
func by_night(wind: Vector2) -> void:
	dark = true
	for m in mats: m.set_shader_parameter("night", true); m.set_shader_parameter("wind", wind)
func lights(at: PackedVector3Array, col: PackedVector3Array, n: int, sky: Vector3) -> void:
	for m in mats: m.set_shader_parameter("l_at", at); m.set_shader_parameter("l_col", col); m.set_shader_parameter("l_n", n); m.set_shader_parameter("sky_now", sky)
func air(col: Vector3) -> void: for m in mats: m.set_shader_parameter("haze", col)
func _pool(n: int, mesh: Mesh, key: String, order: int) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, NONE)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var m := _mat(key); m.render_priority = order; mi.material_override = m; mats.push_back(m); mi.custom_aabb = AABB(Vector3(-3000, -200, -3000), Vector3(6000, 2400, 6000)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if key != "clod": mi.layers = 1 << (Gfx.MAIN_ONLY - 1)
	add_child(mi); return mm
func _tick() -> void:
	var g := 0.45 if bool(Store.settings.get("flashLess", false)) else 1.0      # (번쩍임 줄이기, as every flash of the game)
	for m in mats:
		m.set_shader_parameter("now", now)
		if g != gleam: m.set_shader_parameter("gleam", g)
	gleam = g
func step(dt: float) -> void: now += dt; _tick()
func clear() -> void:
	for e: Array in [[soft, _n.soft], [glow, _n.glow], [clod, _n.clod], [stay, FIRES * PER]]:
		for i in int(e[1]): (e[0] as MultiMesh).set_instance_transform(i, NONE)
	fires.clear()

## what is in the air or on its way taken back, the fires left burning (a film left in the middle)
func quiet() -> void:
	for e: Array in [[soft, _n.soft], [glow, _n.glow], [clod, _n.clod]]:
		for i in int(e[1]): (e[0] as MultiMesh).set_instance_transform(i, NONE)

## one card: where, how fast, how long it lasts, how big at first and by how much it grows (times over), its kind; `after`
## seconds from now
func soft_at(p: Vector3, v: Vector3, life: float, size: float, grow: float, kind: int, after := 0.0) -> void:
	soft.set_instance_transform(_i.soft, Transform3D(Basis(v, Vector3(now + after, life, size), Vector3(grow, R.randf(), kind)), p)); _i.soft = (_i.soft + 1) % int(_n.soft)
func glow_at(p: Vector3, v: Vector3, life: float, size: float, grow: float, kind: int, after := 0.0) -> void:
	glow.set_instance_transform(_i.glow, Transform3D(Basis(v, Vector3(now + after, life, size), Vector3(grow, R.randf(), kind)), p)); _i.glow = (_i.glow + 1) % int(_n.glow)
func clod_at(p: Vector3, v: Vector3, life: float, size: float, floor_y: float, kind: int, after := 0.0) -> void:
	clod.set_instance_transform(_i.clod, Transform3D(Basis(v, Vector3(now + after, life, size), Vector3(floor_y, R.randf(), kind)), p)); _i.clod = (_i.clod + 1) % int(_n.clod)
func _dir(up := 0.0) -> Vector3: var a := R.randf() * TAU; var y := R.randf_range(up, 1.0); var c := sqrt(maxf(0.0, 1.0 - y * y)); return Vector3(cos(a) * c, y, sin(a) * c)

## a bomb on the ground: its flash, earth thrown up in jets out of a ball of fire, dust rolling out along the ground, and a pillar
## of brown smoke that goes on rising out of the hole. (`rich`: of how many puffs: fewer where they come one after another)
func bomb(p: Vector3, big := 1.0, after := 0.0, fiery := 1.0, rich := 1.0) -> void:
	var few := (0.6 if int(_n.soft) < 1000 else 1.0) * rich; var q := sqrt(big); if told.is_valid(): told.call(p + Vector3(0, 4, 0) * big, big, after)
	glow_at(p + Vector3(0, 3, 0) * big, Vector3.ZERO, 0.13, 15.0 * big, 0.5, FLASH, after); glow_at(p + Vector3(0, 5, 0) * big, Vector3.ZERO, 0.42, 20.0 * big, 0.2, GLOW, after + 0.02); glow_at(p + Vector3(0, 2, 0), Vector3.ZERO, 0.36, 9.0 * big, 5.0, RING, after)
	for i in int(5 * few * fiery): soft_at(p + _dir(0.1) * 1.6 * big, _dir(0.3) * R.randf_range(6, 14) * big, R.randf_range(0.6, 1.1), R.randf_range(3.0, 4.8) * big, 1.0, FIRE, after + R.randf() * 0.05)
	_jets(p, big, 9 if few == 1.0 else 6, after)      # (at least six: a fan)
	for i in int(5 * few): var d := _dir(0.72); soft_at(p + Vector3(d.x, 0.4, d.z) * 1.6 * big, d * R.randf_range(10, 22) * q, R.randf_range(1.8, 2.8), R.randf_range(2.4, 3.8) * big, 1.3, EARTH, after + R.randf() * 0.05)
	for i in int(9 * few): var a := TAU * i / 9.0 + R.randf(); soft_at(p + Vector3(cos(a), 0.35, sin(a)) * 2.6 * big, Vector3(cos(a), 0.10, sin(a)) * R.randf_range(12, 26) * big, R.randf_range(3.6, 6.2), R.randf_range(3.0, 4.8) * big, 2.2, DUST, after + 0.05)
	for i in int(9 * few): var h := (i + R.randf()) / 9.0; soft_at(p + _dir(0.2) * 1.8 * big, Vector3(R.randf_range(-2.2, 2.2), lerpf(27.0, 9.0, h) * q, R.randf_range(-2.2, 2.2)), R.randf_range(6.0, 9.5), lerpf(3.0, 4.4, R.randf()) * big, 2.1, REEK, after + 0.10 + 1.7 * h * h)
	for i in int(10 * few): glow_at(p + Vector3(0, 1, 0), _dir(0.2) * R.randf_range(18, 46) * big, R.randf_range(0.5, 1.2), 0.26 * big, 0.0, SPARK, after)
	for i in int(13 * few): clod_at(p + Vector3(0, 0.4, 0), _dir(0.45) * R.randf_range(9, 30) * q, R.randf_range(4.0, 7.0), R.randf_range(0.2, 0.75) * big, 0.05, 0 if R.randf() < 0.7 else 2, after)
## n jets of earth in a fan, the steepest the highest
func _jets(p: Vector3, big: float, n: int, after: float) -> void:
	var turn := R.randf() * TAU
	for i in n:
		var lean := deg_to_rad(lerpf(4.0, 58.0, pow(float(i) / (n - 1), 1.25)) + R.randf_range(-4, 4)); var a := turn + 2.39996 * i; var d := Vector3(cos(a) * sin(lean), cos(lean), sin(a) * sin(lean))
		soft_at(p + Vector3(d.x, 0.0, d.z) * 1.2 * big, d * lerpf(56.0, 27.0, float(i) / (n - 1)) * R.randf_range(0.8, 1.15) * sqrt(big), R.randf_range(2.1, 3.1), R.randf_range(4.2, 6.6) * big, 0.0, JET, after + R.randf() * 0.04)
## one a long way off, of fewer cards
func far_bomb(p: Vector3, big := 1.0) -> void:
	if told.is_valid(): told.call(p + Vector3(0, 6, 0) * big, big, 0.0)
	glow_at(p + Vector3(0, 4, 0) * big, Vector3.ZERO, 0.13, 16.0 * big, 0.5, FLASH); glow_at(p + Vector3(0, 5, 0) * big, Vector3.ZERO, 0.4, 20.0 * big, 0.2, GLOW, 0.02); _jets(p, big * 1.1, 4, 0.0); soft_at(p + Vector3(0, 3, 0), Vector3(0, 9, 0) * big, 0.9, 5.0 * big, 1.0, FIRE)
	for i in 3: var a := TAU * i / 3.0 + R.randf(); soft_at(p + Vector3(cos(a), 0.35, sin(a)) * 3.0 * big, Vector3(cos(a), 0.10, sin(a)) * R.randf_range(10, 18) * big, R.randf_range(3.5, 5.5), 5.0 * big, 1.9, DUST, 0.05)
	for i in 4: soft_at(p + _dir(0.2) * 1.8 * big, Vector3(R.randf_range(-2, 2), lerpf(26.0, 11.0, i / 3.0), R.randf_range(-2, 2)) * sqrt(big), R.randf_range(6.0, 9.0), 4.2 * big, 2.2, REEK, 0.12 + 0.45 * i)
## a thing blown out of the air (or on the ground, floor_y: where its pieces come to lie)
func burst(p: Vector3, v: Vector3, big := 1.0, floor_y := 0.0) -> void:
	var few := 0.6 if int(_n.soft) < 1000 else 1.0; var w := v * 0.35; if told.is_valid(): told.call(p, big * 0.45, 0.0)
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
		var at := slot * PER + i; var seed := (i % SMOKES + R.randf_range(0.1, 0.9)) / SMOKES
		if i < SMOKES: stay.set_instance_transform(at, Transform3D(Basis(Vector3(R.randf_range(-1, 1), R.randf_range(8.0, 11.0), R.randf_range(-1, 1)) * sqrt(big), Vector3(now - since, 16.0, R.randf_range(2.8, 4.2) * big), Vector3(3.1, seed, 10 + SMOKE)), p + Vector3(R.randf_range(-2, 2), 0.2, R.randf_range(-2, 2)) * big))
		else: stay.set_instance_transform(at, Transform3D(Basis(Vector3(0, R.randf_range(2.0, 4.6), 0) * big, Vector3(now - since, R.randf_range(0.8, 1.3), R.randf_range(1.6, 3.0) * big), Vector3(0.2, R.randf(), 10 + FLAME)), p + Vector3(R.randf_range(-3, 3), R.randf_range(0.6, 1.8), R.randf_range(-3, 3)) * big))
func quench(key: String) -> void:
	if not fires.has(key): return
	for i in PER: stay.set_instance_transform(int(fires[key]) * PER + i, NONE)
	fires.erase(key)
