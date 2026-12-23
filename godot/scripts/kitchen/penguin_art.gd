class_name PenguinArt
extends RefCounted
## The kitchen's ice penguins (1.101.0): ten, cut out of ice (cracks and frost seen in it, its facets catching the light), each
## with one thing of its own on: a scarf, ear muffs, a bobble hat, goggles, a bow tie, a top hat, a swim ring, a captain's
## cap, headphones, an ice-cream cone. Frozen over by the water gun they grow, and spikes of ice stand out of them

const N := 10
const LOOKS := [
	{"id": "scarf", "name": "목도리 펭귄", "c": "d8392f", "c2": "fff4e6"}, {"id": "muffs", "name": "귀마개 펭귄", "c": "ff7fb2", "c2": "ffd6e6"}, {"id": "bobble", "name": "방울 모자 펭귄", "c": "2f6fd0", "c2": "ffffff"},
	{"id": "goggles", "name": "고글 펭귄", "c": "f28a1e", "c2": "2a3038"}, {"id": "bow", "name": "나비넥타이 펭귄", "c": "8a2fb8", "c2": "ffd42a"}, {"id": "tophat", "name": "신사 모자 펭귄", "c": "26262b", "c2": "d8392f"},
	{"id": "ring", "name": "튜브 펭귄", "c": "ffd02e", "c2": "ff5a4a"}, {"id": "captain", "name": "선장 펭귄", "c": "1f3f7a", "c2": "ffffff"}, {"id": "phones", "name": "헤드폰 펭귄", "c": "2fb87a", "c2": "26262b"}, {"id": "cone", "name": "아이스크림 모자 펭귄", "c": "ffb0c8", "c2": "e0a45a"}]
const NECK := Vector3(0.0, 0.98, 0.0)

## ice: solid, its facets flat to the light, cracks at two depths in it that slide as you go by, frost at its edges
const ICE := """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_back;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float bright = 1.0; uniform float hot = 0.0; uniform float rime = 0.0;
%s
varying vec3 op; varying vec3 on;
void vertex() { op = VERTEX; on = NORMAL; }
void fragment() {
	vec3 fn = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); if (dot(fn, VIEW) < 0.0) fn = -fn;
	vec3 n = normalize(mix(NORMAL, fn, 0.7)); vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	float nv = clamp(dot(n, VIEW), 0.0, 1.0); float up = wn.y * 0.5 + 0.5; float edge = pow(1.0 - nv, 2.2);
	vec3 base = pow(COLOR.rgb, vec3(2.2)); vec3 an = abs(on); vec2 q = an.y > max(an.x, an.z) ? op.xz : (an.x > an.z ? op.zy : op.xy);
	float a = texture(noise_tex, q * 0.62 + VIEW.xy * 0.10).a; float b = texture(noise_tex, q * 1.15 + vec2(0.37, 0.71) + VIEW.xy * 0.24).a; float f = texture(noise_tex, q * 0.5 + 0.2).b;
	float crack = smoothstep(0.10, 0.0, a) * 0.55 + smoothstep(0.08, 0.0, b) * 0.3; float frost = smoothstep(0.55, 0.85, f + edge * 0.4 + rime * 0.22);
	vec3 c = base * mix(0.34, 0.92, up); c = mix(c, vec3(0.62, 0.82, 0.95) * mix(0.75, 1.0, up), clamp(crack * 0.85 + frost * 0.42 + edge * 0.5, 0.0, 0.85));
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; float hi = smoothstep(0.93, 0.985, dot(r, normalize(vec3(0.45, 0.75, 0.3)))) + 0.5 * smoothstep(0.93, 0.98, dot(r, normalize(vec3(-0.6, 0.35, 0.5))));
	c += vec3(0.95, 1.0, 1.0) * hi * 0.75; c = mix(c, vec3(1.0, 0.72, 0.5), hot * 0.4);
	ALBEDO = albedo_of(c * bright);
}
"""
static var _sh: Shader = null
static func mat() -> ShaderMaterial:
	if _sh == null: _sh = Shader.new(); _sh.code = ICE % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); return m
static var _m: ShaderMaterial = null
static func shared() -> ShaderMaterial:
	if _m == null: _m = mat()
	return _m

const BACK := "3f93dc"; const PALE := "cfe9fa"
static func body(k: ArtKit) -> void:   # (from its feet up)
	k.paint(BACK).ball(Vector3(0.0, 0.58, 0.0), Vector3(0.41, 0.53, 0.37), 15, 10); k.paint(PALE).ball(Vector3(0.0, 0.53, 0.1), Vector3(0.325, 0.45, 0.31), 14, 9)
	k.paint(BACK); KkBase.limb(k, [Vector3(0.0, 0.22, -0.26), Vector3(0.0, 0.1, -0.42), Vector3(0.0, 0.05, -0.56)], [0.13, 0.08, 0.02], 2, 6)
static func head(k: ArtKit) -> void:   # (about its neck)
	k.paint(BACK).ball(Vector3(0.0, 0.17, 0.0), Vector3(0.29, 0.28, 0.28), 14, 9); k.paint(PALE)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.1, 0.17, 0.1), Vector3(0.165, 0.175, 0.2), 11, 7)
static func flipper(k: ArtKit) -> void: k.paint(BACK).ball(Vector3(0.0, -0.27, 0.0), Vector3(0.05, 0.32, 0.135), 8, 7)
## what is not ice: its eyes, its beak, and what it has on
static func face(k: ArtKit, i: int) -> void:
	for s: float in [-1.0, 1.0]: KkBase.toon_eye(k, Vector3(s * 0.115, 0.215, 0.265), Vector3(s * 0.32, 0.12, 1.0).normalized(), 0.072, Vector2(-s * 0.12, -0.06), 0.5, "3f86c4", s)
	k.paint("ff9a1e", 0.0, 0.3); KkBase.limb(k, [Vector3(0.0, 0.12, 0.24), Vector3(0.0, 0.115, 0.36), Vector3(0.0, 0.085, 0.47)], [0.085, 0.06, 0.01], 3, 9); k.paint("d9700e", 0.0, 0.4).ball(Vector3(0.0, 0.075, 0.3), Vector3(0.06, 0.022, 0.1), 9, 5)
	var L: Dictionary = LOOKS[i]; var c := str(L.c); var c2 := str(L.c2)
	match str(L.id):
		"muffs":
			k.paint(c2, 0.0, 0.5); k.at(Vector3(0.0, 0.17, 0.0), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(0.31, 0.022, 26, 6, PI, TAU); k.pop()
			for s: float in [-1.0, 1.0]:
				k.paint(c, 0.0, 0.9).ball(Vector3(s * 0.31, 0.15, 0.0), Vector3(0.09, 0.14, 0.14), 13, 9)
				for j in 9: var a := 2.399 * j; var r := 0.035 * sqrt(j); k.ball(Vector3(s * 0.375, 0.15 + sin(a) * r, cos(a) * r), Vector3.ONE * 0.045, 6, 4)
		"bobble":
			k.paint(c, 0.0, 0.85).lathe(PackedVector2Array([Vector2(0.0, 0.52), Vector2(0.09, 0.515), Vector2(0.2, 0.45), Vector2(0.275, 0.35), Vector2(0.302, 0.26), Vector2(0.0, 0.26)]), 22); k.paint(c2, 0.0, 0.9); k.at(Vector3(0.0, 0.265, 0.0)); k.torus(0.292, 0.045, 24, 7); k.pop()
			k.at(Vector3(0.0, 0.38, 0.0)); k.torus(0.262, 0.02, 24, 5); k.pop()
			for j in 14: var a := 2.399 * j; var y := 1.0 - 2.0 * (j + 0.5) / 14.0; var r := sqrt(1.0 - y * y); k.ball(Vector3(cos(a) * r * 0.05, 0.57 + y * 0.05, sin(a) * r * 0.05), Vector3.ONE * 0.05, 7, 5)
		"goggles":
			k.paint(c2, 0.0, 0.6); k.at(Vector3(0.0, 0.28, 0.0), Vector3(-0.1, 0.0, 0.0)); k.torus(0.287, 0.035, 26, 6); k.pop(); k.at(Vector3(0.0, 0.345, 0.225), Vector3(-0.5, 0.0, 0.0)); k.paint(c, 0.0, 0.35).rbox(Vector3(0.38, 0.17, 0.09), Vector3.ZERO, 0.045, 3); k.paint("ffd86a", 0.75, 0.08).rbox(Vector3(0.31, 0.115, 0.03), Vector3(0.0, 0.0, 0.04), 0.014, 2); k.paint("ffffff", 0.0, 0.1); k.at(Vector3(-0.07, 0.015, 0.057), Vector3(0.0, 0.0, -0.6)); k.rbox(Vector3(0.02, 0.07, 0.006), Vector3.ZERO, 0.003, 1); k.pop(); k.pop()
		"tophat":
			k.at(Vector3(0.05, 0.38, -0.02), Vector3(-0.08, 0.0, -0.2)); k.paint(c, 0.0, 0.35).cyl(0.27, 0.27, 0.028, 24); k.lathe(PackedVector2Array([Vector2(0.18, 0.02), Vector2(0.165, 0.16), Vector2(0.185, 0.33), Vector2(0.18, 0.345), Vector2(0.0, 0.345)]), 22); k.paint(c2, 0.0, 0.4); k.at(Vector3(0.0, 0.055, 0.0)); k.cyl(0.181, 0.176, 0.06, 22); k.pop(); k.pop()
			k.paint("e8c24a", 0.8, 0.2); k.at(Vector3(0.115, 0.215, 0.33), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(0.085, 0.011, 20, 5); k.pop()   # (his monocle)
		"captain":
			k.paint(c2, 0.0, 0.5).lathe(PackedVector2Array([Vector2(0.0, 0.54), Vector2(0.2, 0.545), Vector2(0.335, 0.49), Vector2(0.32, 0.45), Vector2(0.255, 0.42), Vector2(0.0, 0.42)]), 24); k.paint(c, 0.0, 0.5); k.at(Vector3(0.0, 0.33, 0.0)); k.cyl(0.258, 0.262, 0.1, 24); k.pop(); k.paint("e8c24a", 0.7, 0.25); k.at(Vector3(0.0, 0.345, 0.0)); k.torus(0.264, 0.013, 26, 5); k.pop()
			k.at(Vector3(0.0, 0.39, 0.265)); k.torus(0.045, 0.012, 12, 4); k.ball(Vector3.ZERO, Vector3(0.04, 0.045, 0.015), 8, 5); k.pop(); k.paint("16181c", 0.0, 0.15); k.at(Vector3(0.0, 0.325, 0.2), Vector3(0.35, 0.0, 0.0)); k.ball(Vector3.ZERO, Vector3(0.21, 0.02, 0.17), 16, 5); k.pop()
		"phones":
			k.paint(c2, 0.0, 0.4); k.at(Vector3(0.0, 0.17, -0.02), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(0.325, 0.026, 26, 6, PI, TAU); k.pop()
			for s: float in [-1.0, 1.0]: k.at(Vector3(s * 0.3, 0.16, -0.01), Vector3(0.0, 0.0, -s * PI / 2.0)); k.paint(c, 0.0, 0.3).cyl(0.13, 0.115, 0.085, 18); k.paint("ffffff", 0.0, 0.3); k.at(Vector3(0.0, 0.085, 0.0)); k.cyl(0.06, 0.055, 0.012, 14); k.pop(); k.pop()
		"cone":
			k.at(Vector3(0.0, 0.41, 0.0), Vector3(-0.12, 0.0, 0.16)); k.paint(c, 0.0, 0.35).ball(Vector3(0.0, 0.0, 0.0), Vector3(0.24, 0.15, 0.24), 17, 9)
			for j in 8: var a := TAU * j / 8.0; k.ball(Vector3(cos(a) * 0.2, -0.07, sin(a) * 0.2), Vector3(0.07, 0.055 + 0.02 * (j % 3), 0.07), 8, 6)
			k.paint(c2, 0.0, 0.7).lathe(PackedVector2Array([Vector2(0.2, 0.06), Vector2(0.215, 0.09), Vector2(0.2, 0.12), Vector2(0.015, 0.55), Vector2(0.0, 0.55)]), 18); k.paint("b87a34", 0.0, 0.8)
			for j in 6: var a := TAU * j / 6.0; k.tube(PackedVector3Array([Vector3(cos(a) * 0.202, 0.12, sin(a) * 0.202), Vector3(cos(a + 0.9) * 0.11, 0.33, sin(a + 0.9) * 0.11), Vector3(cos(a + 1.8) * 0.02, 0.54, sin(a + 1.8) * 0.02)]), 0.009, 4)
			k.pop()
## ...round its neck or its middle (from its feet up)
static func worn(k: ArtKit, i: int) -> void:
	var L: Dictionary = LOOKS[i]; var c := str(L.c); var c2 := str(L.c2)
	match str(L.id):
		"scarf":
			k.paint(c, 0.0, 0.9); k.at(Vector3(0.0, 0.96, 0.01), Vector3(0.1, 0.0, 0.0)); k.torus(0.275, 0.065, 24, 8); k.pop()
			for j in 7: var a := TAU * j / 7.0; k.paint(c2, 0.0, 0.9); k.at(Vector3(cos(a) * 0.275, 0.962 - 0.028 * sin(a), 0.01 + sin(a) * 0.275), Vector3(0.0, -a, 0.0)); k.rbox(Vector3(0.137, 0.134, 0.045), Vector3.ZERO, 0.05, 1); k.pop()
			k.at(Vector3(0.13, 0.92, 0.27), Vector3(0.16, 0.2, 0.16))
			for j in 5: k.paint(c if j % 2 == 0 else c2, 0.0, 0.9).rbox(Vector3(0.13, 0.082, 0.04), Vector3(0.0, -0.06 - 0.08 * j, 0.04 + 0.008 * j), 0.012, 1)
			k.pop()
		"bow":
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(s * 0.13, 0.93, 0.31), Vector3(0.0, 0.0, s * 0.12)); k.paint(c, 0.0, 0.55).extrude(PackedVector2Array([Vector2(-s * 0.11, -0.03), Vector2(s * 0.12, -0.12), Vector2(s * 0.145, 0.0), Vector2(s * 0.12, 0.12), Vector2(-s * 0.11, 0.03)]), 0.06, 0.014, 1); k.paint(c2, 0.0, 0.5)
				for j in 4: k.ball(Vector3(s * (-0.01 + 0.035 * j), 0.05 * (j % 2) - 0.025, 0.032), Vector3(0.014, 0.014, 0.006), 6, 3)
				k.pop()
			k.paint(c, 0.0, 0.5).ball(Vector3(0.0, 0.93, 0.325), Vector3(0.04, 0.05, 0.035), 9, 6)
		"ring":
			k.at(Vector3(0.0, 0.5, 0.02), Vector3(0.12, 0.0, 0.0))
			for j in 8:
				var rings: Array = []
				for q in 5:
					var a := TAU * (j + q / 4.0) / 8.0; var ring := PackedVector3Array(); var m := Vector3(cos(a), 0.0, sin(a))
					for w in 12: var b := TAU * w / 12.0; ring.push_back(m * (0.44 + 0.115 * cos(b)) + Vector3(0.0, 0.115 * sin(b), 0.0))
					rings.push_back(ring)
				k.paint(c if j % 2 == 0 else c2, 0.0, 0.16).grid(rings, true, true)
			k.pop()
		"captain":
			k.paint("e8c24a", 0.7, 0.25)
			for j in 3: k.ball(Vector3(0.0, 0.8 - 0.14 * j, 0.41 - 0.01 * absf(j - 1.0)), Vector3(0.03, 0.03, 0.014), 9, 5)
static func foot(k: ArtKit) -> void:
	k.paint("ff9a1e", 0.0, 0.4).ball(Vector3(0.0, 0.0, 0.05), Vector3(0.1, 0.04, 0.13), 10, 5)
	for s: float in [-1.0, 0.0, 1.0]: k.ball(Vector3(s * 0.062, -0.003, 0.16), Vector3(0.036, 0.034, 0.06), 7, 5)
## the spikes that stand out of one frozen over (from its feet up)
static func crust(k: ArtKit) -> void:
	k.paint("9fd2f4")
	for j in 15:
		var a := 2.399 * j; var y := 0.3 + 0.95 * (j / 14.0); var r := 0.36 * sqrt(maxf(0.05, 1.0 - pow((y - 0.6) / 0.75, 2.0))); var d := Vector3(cos(a), 0.55 + 0.5 * (j % 3) * 0.5, sin(a) - 0.35).normalized(); var l := 0.18 + 0.07 * (j % 3)
		if d.z > 0.55 and y > 0.85: continue
		var p := Vector3(cos(a) * r, y, sin(a) * r * 0.9); k.tube(PackedVector3Array([p - d * 0.05, p + d * l * 0.4, p + d * l]), [0.085, 0.07, 0.004], 5)
static func lump(k: ArtKit, j: int) -> void:   # (a piece of a broken one)
	k.paint(BACK if j % 2 == 0 else PALE); var n := 6; var a := PackedVector3Array(); var b := PackedVector3Array(); var c := PackedVector3Array()
	for q in n: var t := TAU * q / n; var r := 0.15 + 0.05 * sin(q * 2.3 + j); a.push_back(Vector3(cos(t) * r * 0.6, 0.1, sin(t) * r * 0.6)); b.push_back(Vector3(cos(t + 0.3) * r, 0.01, sin(t + 0.3) * r)); c.push_back(Vector3(cos(t) * r * 0.65, -0.09, sin(t) * r * 0.65))
	k.grid([a, b, c], true, false); k.cap(a, Vector3.DOWN); k.cap(c, Vector3.UP)
static func puddle(k: ArtKit) -> void:
	var n := 24; var e := PackedVector3Array(); var t := PackedVector3Array()
	for q in n: var a := TAU * q / n; var r := 0.62 + 0.12 * sin(a * 3.0 + 0.5) + 0.07 * sin(a * 5.0); e.push_back(Vector3(cos(a) * r, 0.0, sin(a) * r)); t.push_back(Vector3(cos(a) * r * 0.86, 0.035, sin(a) * r * 0.86))
	k.paint("9fd4f2", 0.2, 0.04).grid([e, t], true, true); k.cap(t, Vector3.DOWN)
