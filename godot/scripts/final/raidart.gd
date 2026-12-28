class_name RaidArt
## What comes in numbers in 최종장1 (1.110.0): the small drones (a delta wing that dives on what it is aimed at, a slender one
## with crossed wings, a six-armed one that carries bomblets under it), the men who jump, and their parachutes. Outward shapes
## by eye. Each kind is one mesh drawn many times over (Crowd: one MultiMesh of a kind), so a sky full of them is a handful of
## draw calls; the turning propellers of all of them are another one (their discs). +z ahead, +x its left, y up.

const P := AirbaseArt.PLAIN
static var _m := {}
static var _sh := {}
static func forget() -> void: _m.clear()

## the shader of all of them. Its custom: how much it glows white where it was just hit, its own phase, what it is doing (a man:
## 0 hanging from his parachute, 1 running, 2 falling over, 3 kneeling), how much of it is left (1 whole, 0 gone). UV2: what it is
## made of (0 paint, 1 cloth in patches, 2 rubber or leather, 3 a parachute's cloth) and, a man's, which limb
const SKIN := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx%s;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float men = 0.0; uniform vec3 sun_dir = vec3(0.8, 0.4, -0.43);
varying vec4 vX; varying vec3 vO;
%s
vec3 lin(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c)); }
mat3 rx(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, c, s), vec3(0.0, -s, c)); }
mat3 rz(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(c, s, 0.0), vec3(-s, c, 0.0), vec3(0.0, 0.0, 1.0)); }
void vertex() {
	vX = INSTANCE_CUSTOM; vO = VERTEX;
	if (men > 0.5) {
		int limb = int(UV2.y + 0.5); float ph = INSTANCE_CUSTOM.y; float mode = INSTANCE_CUSTOM.z; vec3 p = VERTEX; vec3 n = NORMAL; float sd = p.x >= 0.0 ? 1.0 : -1.0;
		float hang = 1.0 - clamp(mode, 0.0, 1.0); float run = clamp(1.0 - abs(mode - 1.0), 0.0, 1.0); float fall = clamp(1.0 - abs(mode - 2.0), 0.0, 1.0); float kneel = clamp(mode - 2.0, 0.0, 1.0);
		float leg = sin(ph + (sd > 0.0 ? 0.0 : 3.14159)); float hip = -0.75 * leg * run - 0.35 * hang + (-0.10 - 0.10 * sd * sin(ph * 1.7)) * hang - 1.35 * kneel * step(0.0, sd) + 0.1 * kneel;
		float knee = (0.35 + 0.95 * max(0.0, cos(ph + (sd > 0.0 ? 0.0 : 3.14159)))) * run + 0.55 * hang + 0.5 * fall + 1.5 * kneel;
		float sho = 0.85 * leg * run - 2.75 * hang - 1.9 * fall - 0.6 * kneel; float elb = -1.25 * run - 0.35 * hang - 0.3 * fall - 0.9 * kneel;
		if (limb >= 1 && limb <= 4) { vec3 kn = vec3(sd * 0.105, 0.50, 0.01); vec3 hp = vec3(sd * 0.10, 0.93, 0.0);
			if (limb == 2 || limb == 4) { mat3 m = rx(knee); p = m * (p - kn) + kn; n = m * n; } mat3 m = rx(hip); p = m * (p - hp) + hp; n = m * n; }
		else if (limb >= 5) { vec3 el = vec3(sd * 0.255, 1.13, 0.0); vec3 sh = vec3(sd * 0.205, 1.42, 0.0);
			if (limb == 6 || limb == 8) { mat3 m = rx(elb); p = m * (p - el) + el; n = m * n; } mat3 m = rz(sd * (0.10 + 0.22 * hang + 0.5 * fall)) * rx(sho); p = m * (p - sh) + sh; n = m * n; }
		mat3 lean = rx(0.22 * run); p.y -= 0.42 * kneel; p = lean * p; n = lean * n; p.y += abs(sin(ph)) * 0.06 * run;
		if (fall > 0.0) { mat3 m = rx(1.45 * fall); p = m * p; n = m * n; p.y += 0.16 * fall; }
		VERTEX = p; NORMAL = n;
	}
}
void fragment() {
	if (vX.w < 0.99) { float d = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); if (d > vX.w) discard; }
	vec3 base = lin(COLOR.rgb); int pat = int(UV2.x + 0.5); float a = texture(noise_tex, vO.xy * 0.35 + vO.z * 0.21).b; float b = texture(noise_tex, vO.zy * 1.7 + vO.x * 0.9).b; vec3 em = vec3(0.0); float sp = 0.4;
	if (pat == 1) { float c = texture(noise_tex, vO.xy * 0.75 + vO.z * 0.6).b; float e = texture(noise_tex, vO.zy * 1.25 + 0.4 + vO.x).b; base = mix(base, base * vec3(0.52, 0.55, 0.50), smoothstep(0.50, 0.54, c)); base = mix(base, base * vec3(1.42, 1.34, 1.12), smoothstep(0.58, 0.61, e)); base *= 0.86 + 0.28 * b; sp = 0.15; }
	else if (pat == 3) { base *= 0.90 + 0.2 * a; em = base * 0.42 * clamp(dot(-NORMAL, normalize((VIEW_MATRIX * vec4(sun_dir, 0.0)).xyz)), 0.0, 1.0); sp = 0.1; }
	else base *= 0.88 + 0.16 * a + 0.10 * b;
	ALBEDO = albedo_of(base); ROUGHNESS = UV.y; METALLIC = UV.x; SPECULAR = sp; EMISSION = em + vec3(1.0, 0.86, 0.66) * vX.x * 1.6 + albedo_of(base * vec3(1.0, 0.80, 0.52) * vX.y * step(men, 0.5)); HAZE
}
"""
const DISC := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform float exposure = 1.0; uniform vec3 haze = vec3(0.7); uniform float fogD = 0.001; uniform float now = 0.0;
varying vec2 vP; varying float vF; varying float vS;
%s
%s
void vertex() { vP = UV * 2.0 - 1.0; vec4 mv = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vF = exp(-pow(fogD * length(mv.xyz), 2.0)); vS = float(INSTANCE_ID) * 1.7; }
void fragment() {
	float r = length(vP); if (r > 1.0) discard; float an = atan(vP.y, vP.x) + now * 47.0 + vS; float bl = pow(abs(cos(an)), 24.0);
	float a = (0.16 + 0.40 * bl) * smoothstep(1.0, 0.94, r) * smoothstep(0.06, 0.16, r); vec3 c = mix(haze, vec3(0.13, 0.13, 0.135), vF);
	ALBEDO = albedo_of(unshow(c)); ALPHA = a;
}
"""
static func skin(men := false, two := false) -> ShaderMaterial:
	var key := "skin%s" % two
	if not _sh.has(key): var s := Shader.new(); s.code = SKIN % [", cull_disabled" if two else "", Gfx.ALBEDO_GLSL + AirbaseArt.HAZE_GLSL]; _sh[key] = s
	var m := ShaderMaterial.new(); m.shader = _sh[key]; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("men", 1.0 if men else 0.0); m.set_shader_parameter("sun_dir", AirbaseArt.SUN.normalized()); return m
static func disc_mat(S: Dictionary) -> ShaderMaterial:
	if not _sh.has("disc"): var s := Shader.new(); s.code = DISC % [Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL]; _sh["disc"] = s
	var m := ShaderMaterial.new(); m.shader = _sh.disc; m.render_priority = 4; m.set_shader_parameter("haze", Vector3(S.fog[0], S.fog[1], S.fog[2])); m.set_shader_parameter("fogD", float(S.density)); m.set_shader_parameter("exposure", Gfx.exposure(float(S.get("exposure", 1.15)))); return m

# ---------------- the drones ----------------
## the delta wing: 2.7 m long, a fin at each wing's end, its propeller behind it. HUB: where the propeller turns, how wide
const HUB := {"dart": [[Vector3(0, 0.02, -1.42), 0.42, 0]], "cross": [[Vector3(0, 0, -0.98), 0.27, 0]]}
static func dart() -> ArrayMesh:
	if _m.has("dart"): return _m.dart
	var k := ArtKit.new(); var up := Color("a4aa9f"); var dn := Color("b9c1c4"); var dk := Color("3b403c")
	JetArt.body(k, [[1.36, 0.0, 0.015, 0.015], [1.31, 0.0, 0.07, 0.07], [1.16, 0.0, 0.125, 0.125], [0.80, 0.0, 0.155, 0.155]], dk, dk, 16, 0.45)
	JetArt.body(k, [[0.80, 0.0, 0.158, 0.158], [0.10, 0.01, 0.165, 0.165], [-0.80, 0.02, 0.15, 0.15], [-1.10, 0.02, 0.115, 0.115]], up, dn, 16, 0.55)
	for s: float in [-1.0, 1.0]:
		JetArt.wing(k, [Vector3(s * 0.12, -0.02, 0.86), 1.86, 0.11], [Vector3(s * 1.16, -0.02, -0.62), 0.44, 0.05], up, dn); JetArt.wing(k, [Vector3(s * 1.16, -0.02, -0.58), 0.52, 0.035], [Vector3(s * 1.18, 0.34, -0.80), 0.28, 0.02], dk, dk, Vector3.RIGHT); JetArt.wing(k, [Vector3(s * 1.16, -0.02, -0.58), 0.52, 0.035], [Vector3(s * 1.18, -0.26, -0.78), 0.28, 0.02], dk, dk, Vector3.RIGHT)
		JetArt.star(k, Vector3(s * 0.62, 0.045, -0.40), 0.13, Vector3.UP); k.paint(dk, 0.0, 0.6, P); k.slab(s * 0.55 - 0.32, -0.035, -1.06, s * 0.55 + 0.32, -0.005, -0.985, true)
		k.paint("52565a", 0.6, 0.4, P); k.at(Vector3(s * 0.12, 0.05, -1.16), Vector3(0, 0, PI / 2 * -s)); k.cyl(0.055, 0.05, 0.13, 8); k.pop()
	k.paint("2d3032", 0.5, 0.5, P); k.at(Vector3(0, 0.02, -1.10), Vector3(-PI / 2, 0, 0)); k.cyl(0.095, 0.08, 0.24, 12); k.pop(); k.ball(Vector3(0, 0.02, -1.42), Vector3(0.055, 0.055, 0.11), 8, 6); k.paint("23272a", 0.2, 0.2, P); k.ball(Vector3(0, -0.12, 0.96), Vector3(0.06, 0.06, 0.08), 8, 6)
	_m.dart = k.mesh(); return _m.dart
## the slender one: a tube with two crosses of straight wings, quicker, off to one side then the other as it comes
static func cross() -> ArrayMesh:
	if _m.has("cross"): return _m.cross
	var k := ArtKit.new(); var up := Color("5d6457"); var dn := Color("6e7569"); var dk := Color("26292a")
	JetArt.body(k, [[1.02, 0, 0.02, 0.02], [0.98, 0, 0.055, 0.055], [0.86, 0, 0.082, 0.082], [0.62, 0, 0.088, 0.088]], dk, dk, 12, 0.2); JetArt.body(k, [[0.62, 0, 0.092, 0.092], [-0.72, 0, 0.092, 0.092], [-0.92, 0, 0.06, 0.06]], up, dn, 12, 0.6)
	for i in 4:
		k.push(Transform3D(Basis(Vector3.BACK, PI / 4 + PI / 2 * i), Vector3.ZERO)); JetArt.wing(k, [Vector3(0.07, 0, 0.36), 0.20, 0.022], [Vector3(0.78, 0, 0.32), 0.15, 0.014], up, dn); JetArt.wing(k, [Vector3(0.07, 0, -0.58), 0.22, 0.022], [Vector3(0.56, 0, -0.62), 0.15, 0.014], up, dn); k.pop()
	k.paint("b3261e", 0.0, 0.6, P); k.at(Vector3(0, 0, 0.50), Vector3(PI / 2, 0, 0)); k.cyl(0.094, 0.094, 0.05, 12, false); k.pop(); k.paint(dk, 0.3, 0.4, P); k.ball(Vector3(0, 0, -0.97), Vector3(0.035, 0.035, 0.07), 8, 5)
	_m.cross = k.mesh(); return _m.cross
## six arms, a motor on each, legs of tube, bomblets hung under it (hexa_load: them alone, while it still has some)
const ARM := 0.86
static func hexa() -> ArrayMesh:
	if _m.has("hexa"): return _m.hexa
	var k := ArtKit.new(); var dk := Color("2f3335"); var md := Color("565c5a")
	k.paint(md, 0.1, 0.5, P); k.lathe(PackedVector2Array([Vector2(0.0, 0.17), Vector2(0.16, 0.165), Vector2(0.27, 0.11), Vector2(0.31, 0.03), Vector2(0.29, -0.06), Vector2(0.18, -0.10), Vector2(0.0, -0.105)]), 18); k.paint(dk, 0.2, 0.4, P); k.rbox(Vector3(0.24, 0.10, 0.36), Vector3(0, 0.19, -0.02), 0.02, 1)
	k.at(Vector3(0, 0.255, 0)); k.pop(); JetArt.star(k, Vector3(0, 0.262, -0.02), 0.085, Vector3.UP); hubs()
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0; var d := Vector3(sin(a), 0, cos(a)); k.paint(dk, 0.2, 0.45, P); BaseKit.rod(k, d * 0.24 + Vector3(0, 0.02, 0), d * ARM + Vector3(0, 0.05, 0), 0.026, 7); k.paint("17191a", 0.5, 0.35, P); k.at(d * ARM + Vector3(0, 0.02, 0)); k.cyl(0.055, 0.055, 0.12, 10); k.pop()
		k.paint("c23b2a" if i % 3 == 0 else "d8dad4", 0.0, 0.3, P, 0, 0.0); k.ball(d * ARM + Vector3(0, -0.005, 0), Vector3(0.028, 0.02, 0.028), 6, 4)
	k.paint(dk, 0.2, 0.5, P)
	for s: float in [-1.0, 1.0]: BaseKit.rod(k, Vector3(s * 0.20, -0.06, 0.12), Vector3(s * 0.36, -0.46, 0.16), 0.014, 6); BaseKit.rod(k, Vector3(s * 0.20, -0.06, -0.12), Vector3(s * 0.36, -0.46, -0.16), 0.014, 6); BaseKit.rod(k, Vector3(s * 0.36, -0.46, -0.34), Vector3(s * 0.36, -0.46, 0.34), 0.017, 6)
	k.paint("191b1c", 0.3, 0.2, P); k.ball(Vector3(0, -0.16, 0.20), Vector3(0.07, 0.07, 0.07), 10, 7); _m.hexa = k.mesh(); return _m.hexa
static func hubs() -> Array:
	if not HUB.has("hexa") and not _m.has("hubs"):
		var l := []; for i in 6: var a := TAU * (i + 0.5) / 6.0; l.push_back([Vector3(sin(a) * ARM, 0.155, cos(a) * ARM), 0.36, 1])
		_m.hubs = l
	return _m.hubs
static func bomblet() -> ArrayMesh:
	if _m.has("bomblet"): return _m.bomblet
	var k := ArtKit.new(); JetArt.body(k, [[0.20, 0, 0.01, 0.01], [0.17, 0, 0.055, 0.055], [0.05, 0, 0.072, 0.072], [-0.08, 0, 0.055, 0.055], [-0.13, 0, 0.03, 0.03]], Color("4b5142"), Color("4b5142"), 10, 0.7)
	for i in 4: k.push(Transform3D(Basis(Vector3.BACK, PI / 2 * i), Vector3.ZERO)); JetArt.wing(k, [Vector3(0.02, 0, -0.09), 0.13, 0.008], [Vector3(0.085, 0, -0.12), 0.11, 0.006], Color("6d7262"), Color("6d7262")); k.pop()
	_m.bomblet = k.mesh(); return _m.bomblet

# ---------------- the men who jump ----------------
## a paratrooper, 1.78 m: helmet, masked face, patched uniform, a rifle across his chest, the satchel on his back. Limbs: 0 the
## body and head, 1 and 3 the thighs, 2 and 4 the shins, 5 and 7 the upper arms, 6 and 8 the forearms (the shader bends them)
static func man() -> ArrayMesh:
	if _m.has("man"): return _m.man
	var k := ArtKit.new(); var cl := Color("7d7452"); var web := Color("3f3d2c"); var bk := Color("23211e")
	var tub := func(c: Color, pat: int, limb: int, pts: Array, n := 10) -> void:      # [y, z, half wide, half deep, x]
		var rings: Array = []
		for q: Array in pts:
			var r := PackedVector3Array(); for j in n: var a := TAU * j / n; r.push_back(Vector3(float(q[4]) + cos(a) * q[2], q[0], q[1] + sin(a) * q[3]))
			rings.push_back(r)
		k.paint(c, 0.0, 0.92, pat, limb); k.grid(rings, true, true, [], PackedFloat32Array(), false, Vector3.ZERO)
		k.cap(rings[0], rings[1][0]); k.cap(rings[-1], rings[-2][0])
	tub.call(cl, 1, 0, [[0.86, 0.0, 0.150, 0.110, 0.0], [0.98, 0.0, 0.158, 0.115, 0.0], [1.10, 0.0, 0.145, 0.108, 0.0], [1.28, 0.005, 0.175, 0.125, 0.0], [1.42, -0.005, 0.185, 0.115, 0.0], [1.49, -0.01, 0.11, 0.08, 0.0], [1.53, -0.005, 0.062, 0.062, 0.0]], 14)
	tub.call(Color("b98f6d"), 0, 0, [[1.50, 0.0, 0.055, 0.058, 0.0], [1.58, 0.01, 0.055, 0.060, 0.0]], 10)
	k.paint(bk, 0.0, 0.9, 1, 0); k.ball(Vector3(0, 1.635, 0.015), Vector3(0.082, 0.105, 0.098), 14, 10); k.paint("b98f6d", 0.0, 0.7, 0, 0); k.ball(Vector3(0, 1.655, 0.052), Vector3(0.058, 0.022, 0.066), 10, 6); k.paint("14100d", 0.0, 0.3, 0, 0); for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.028, 1.655, 0.112), Vector3(0.010, 0.007, 0.008), 6, 4)
	k.paint("6c6547", 0.0, 0.85, 1, 0); k.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.665, 0.0))); k.lathe(PackedVector2Array([Vector2(0.0, 0.128), Vector2(0.055, 0.118), Vector2(0.10, 0.082), Vector2(0.122, 0.030), Vector2(0.128, -0.018), Vector2(0.140, -0.034), Vector2(0.126, -0.030)]), 18); k.pop()
	for s: float in [-1.0, 1.0]:
		var l := 1 if s > 0 else 3; var ar := 5 if s > 0 else 7
		tub.call(cl, 1, l, [[0.96, 0.0, 0.085, 0.098, s * 0.088], [0.84, 0.0, 0.088, 0.098, s * 0.098], [0.62, 0.005, 0.070, 0.078, s * 0.104], [0.50, 0.01, 0.062, 0.066, s * 0.105], [0.46, 0.01, 0.05, 0.05, s * 0.105]])
		tub.call(cl, 1, l + 1, [[0.54, 0.01, 0.055, 0.058, s * 0.105], [0.40, -0.006, 0.062, 0.070, s * 0.106], [0.22, 0.0, 0.052, 0.056, s * 0.106]]); tub.call(bk, 2, l + 1, [[0.26, 0.0, 0.055, 0.060, s * 0.106], [0.10, 0.005, 0.050, 0.062, s * 0.106], [0.06, 0.02, 0.052, 0.08, s * 0.106]])
		k.paint(bk, 0.0, 0.7, 2, l + 1); k.rbox(Vector3(0.098, 0.085, 0.27), Vector3(s * 0.108, 0.043, 0.055), 0.025, 2)
		tub.call(cl, 1, ar, [[1.45, 0.0, 0.055, 0.060, s * 0.196], [1.36, 0.0, 0.062, 0.064, s * 0.218], [1.20, 0.0, 0.050, 0.054, s * 0.248], [1.11, 0.0, 0.046, 0.048, s * 0.256]]); tub.call(cl, 1, ar + 1, [[1.15, 0.0, 0.045, 0.047, s * 0.255], [1.02, 0.0, 0.045, 0.046, s * 0.258], [0.89, 0.0, 0.034, 0.036, s * 0.258]])
		k.paint("2a2723", 0.0, 0.8, 2, ar + 1); k.ball(Vector3(s * 0.258, 0.84, 0.008), Vector3(0.036, 0.058, 0.044), 10, 6)
		k.paint(web, 0.0, 0.9, 0, 0); k.rbox(Vector3(0.045, 0.40, 0.026), Vector3(s * 0.085, 1.28, 0.118), 0.008, 1); k.rbox(Vector3(0.095, 0.13, 0.06), Vector3(s * 0.10, 1.05, 0.125), 0.014, 1)
	k.paint(web, 0.0, 0.9, 0, 0); k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.96, 0))); k.lathe(PackedVector2Array([Vector2(0.162, 0.03), Vector2(0.166, 0.0), Vector2(0.160, -0.03)]), 16); k.pop(); k.paint("57523a", 0.0, 0.95, 1, 0); k.rbox(Vector3(0.30, 0.40, 0.17), Vector3(0, 1.24, -0.20), 0.035, 2)
	k.push(Transform3D(Basis(Vector3.BACK, 0.62), Vector3(0.0, 1.20, 0.175))); k.paint("4a2f1e", 0.0, 0.6, 2, 0); k.rbox(Vector3(0.26, 0.075, 0.035), Vector3(-0.27, -0.01, 0), 0.010, 1); k.rbox(Vector3(0.17, 0.045, 0.04), Vector3(0.17, 0.0, 0), 0.010, 1); k.paint("1a1b1c", 0.5, 0.45, 2, 0); k.rbox(Vector3(0.25, 0.06, 0.036), Vector3(-0.03, 0.0, 0), 0.008, 1); k.rbox(Vector3(0.05, 0.16, 0.026), Vector3(0.03, -0.10, 0), 0.008, 1); BaseKit.rod(k, Vector3(0.24, 0.008, 0), Vector3(0.46, 0.008, 0), 0.010, 6); k.pop()
	_m.man = k.mesh(); return _m.man
## his parachute, over him: a round one of eighteen gores, its lines down to his shoulders
static func canopy() -> ArrayMesh:
	if _m.has("canopy"): return _m.canopy
	var k := ArtKit.new(); var n := 36; var rows: Array = []
	for j in 9:
		var t := j / 8.0; var a := lerpf(0.10, 1.62, t); var r := PackedVector3Array()
		for i in n: var q := TAU * i / n; var puff := 1.0 + 0.045 * (0.5 - 0.5 * cos(q * 18.0)) * sin(a); var rr := 3.15 * sin(a) * puff; r.push_back(Vector3(cos(q) * rr, 5.0 + 2.25 * cos(a) - 0.10 * (0.5 + 0.5 * cos(q * 18.0)) * t, sin(q) * rr))
		rows.push_back(r)
	k.paint("8d8a68", 0.0, 0.95, 3); var from := k.vs.size(); k.grid(rows, true, true)
	for i in range(from, k.vs.size()):
		if int(floor((atan2(k.vs[i].z, k.vs[i].x) / TAU + 1.0) * 18.0 + 0.01)) % 2 == 0: k.cs[i] = Color(Color("6f7053"), 0.0)
	k.paint("4a4a40", 0.0, 0.9, 3)
	for i in 18: var q := TAU * i / 18.0; var s := 1.0 if cos(q) > 0 else -1.0; k.tube(PackedVector3Array([Vector3(cos(q) * 3.14, 4.80, sin(q) * 3.14), Vector3(s * 0.17, 1.62, 0.02)]), 0.011, 3, false)
	_m.canopy = k.mesh(); return _m.canopy

# ---------------- many of one kind ----------------
## `n` of a mesh, each with its own custom if `custom`. Their colours are then on as well, and white: the web's renderer takes a
## colour that is not on for nought as soon as there is a custom, and what was painted corner by corner came out black there
static func many(mesh: Mesh, n: int, custom := true) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = custom; mm.use_colors = custom; mm.mesh = mesh; mm.instance_count = n
	if custom: for i in n: mm.set_instance_color(i, Color.WHITE)
	return mm
class Crowd extends RefCounted:
	var mm: MultiMesh; var mi := MultiMeshInstance3D.new(); var n := 0; var cap := 0; var mat: ShaderMaterial
	func _init(parent: Node3D, mesh: Mesh, m: ShaderMaterial, cap_: int, custom := true) -> void:
		cap = cap_; mat = m; mm = RaidArt.many(mesh, cap, custom); mm.visible_instance_count = 0
		mi.multimesh = mm; mi.material_override = mat; mi.custom_aabb = AABB(Vector3(-3000, -100, -3000), Vector3(6000, 2500, 6000)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(mi)
	## room for more of them (협동)
	func wide(k: int) -> void:
		cap = k; mm.instance_count = k; mm.visible_instance_count = 0
		if mm.use_colors: for i in k: mm.set_instance_color(i, Color.WHITE)
	func begin() -> void: n = 0
	func put(t: Transform3D, c := Color(0, 0, 0, 1)) -> void:
		if n >= cap: return
		mm.set_instance_transform(n, t)
		if mm.use_custom_data: mm.set_instance_custom_data(n, c)
		n += 1
	func end() -> void: mm.visible_instance_count = n
