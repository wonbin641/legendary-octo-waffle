class_name PotionArt
extends Node3D
## 작아지는 약 and 돌아오는 약 seen ((다음 버전), Potion; as in the owner's video, C-ㄹ-11): the round flask of blue with stars in it and the
## square bottle of gold, and how the 주인공 drinks them, from your own eye and from behind.
## - The flask is 14 cm tall whoever drinks it: it stays on the ground where you put it down, and there it is nearly as tall as
##   what you have become. The gold bottle is one of the giant's own for when he was small: 4 cm, a jar you take in both arms.
## - From your own eye the bottles and your hands are in the view's own space (fp), as big as if you had not changed
##   (View3.hand_k); from behind they go with the hero (body), who drinks with his head back, stoops to put the bottle down,
##   looks at his hands as he shrinks, and spreads his arms as he grows.
## - The times are seconds since the key (Potion.t). PotionFx is the smoke and the light.

const BLUE_UI := Color("a99bff"); const GOLD_UI := Color("ffc95e")
const R := 0.042                   # the flask's ball: its radius; its foot is FOOT under the middle, its lip TOP over it
const FOOT := 0.0385; const TOP := 0.0905
const W := 0.076                   # the gold bottle: half as wide as it is (as big as it is to one a tenth as tall: Potion.TINY)
const G_FOOT := 0.130; const G_TOP := 0.185
const POP := 0.36; const LIFT := Vector2(0.55, 0.86); const SIP := Vector2(0.86, 1.66); const LOWER := Vector2(1.66, 1.90); const SET := 2.12   # the cork out, to the lips, drunk, away from them, on the ground
const LEFT_T := 12.0               # how long an empty one stays there

# =====================================================================================================================
# the glass and what is in it
# =====================================================================================================================
## the light that shows as the colour c (0..1 as you see it), whatever the stage's exposure and tone (Gfx.UNSHOW_GLSL's, with the stage's white)
const SHOW := """
global uniform float yard_exposure; global uniform float yard_tone_k;
const mat3 PO_RRT = mat3(vec3(0.980411651, -0.375432043, -0.0494240521), vec3(-0.08168214, 0.644584173, -0.0073464776), vec3(-0.0201871278, -0.090242465, 0.665985148));
const mat3 PO_ODT = mat3(vec3(0.643038249, 0.311186752, 0.0457754574), vec3(0.0592686904, 0.931436487, 0.00929491568), vec3(0.00596190125, 0.0639290157, 0.930118384));
vec3 show(vec3 s) {
	s = clamp(s, 0.0, 1.0); vec3 t = clamp(mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)) / yard_tone_k * PO_ODT, 0.0, 1.0);
	vec3 a = 0.983729 * t - 1.0, b = 0.432951 * t - 0.0245786, c = 0.238081 * t + 0.000090537;
	return albedo_of(max(((-b - sqrt(max(b * b - 4.0 * a * c, vec3(0.0)))) / (2.0 * a)) * PO_RRT, vec3(0.0)) / yard_exposure);
}
"""
const GLASS := """
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_back, fog_disabled, shadows_disabled;
uniform vec3 tone = vec3(0.80, 0.90, 1.0); uniform float power = 1.0;
//ALBEDO
float pane(vec3 r, vec3 d, vec3 s, float soft) { vec3 q = abs(r - normalize(d)) / s; float m = max(q.x, max(q.y, q.z)); return 1.0 - smoothstep(1.0 - soft, 1.0 + soft, m); }
void fragment() {
	vec3 n = normalize(NORMAL); float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 r = reflect(-VIEW, n);
	float rim = pow(1.0 - nv, 2.4); float line = smoothstep(0.62, 0.94, 1.0 - nv);
	float w = pane(r, vec3(-0.62, 0.55, 0.52), vec3(0.17, 0.34, 0.5), 0.16) * 0.95 + pane(r, vec3(0.80, 0.18, 0.30), vec3(0.10, 0.42, 0.5), 0.3) * 0.42 + pane(r, vec3(0.30, 0.93, 0.05), vec3(0.4, 0.2, 0.3), 0.5) * 0.30;
	vec3 c = tone * (rim * 0.34 + line * 0.34 + 0.015) + vec3(1.0) * w; float a = clamp(rim * 0.30 + line * 0.38 + w * 0.92 + 0.03, 0.0, 1.0);
	ALBEDO = albedo_of(c * power); ALPHA = a * power;
}
"""
## what is in it: up to a level that stays level however it is turned; swirling, full of stars at all depths
const JUICE := """
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 level = vec4(0.0, 1.0, 0.0, 1.0); uniform float unit = 0.04; uniform float clock = 0.0; uniform float slosh = 0.0;
uniform vec3 deep = vec3(0.13, 0.08, 0.55); uniform vec3 mid = vec3(0.45, 0.34, 0.98); uniform vec3 high = vec3(0.95, 0.96, 1.0); uniform vec3 other = vec3(0.18, 0.52, 1.0);
varying vec3 lp; varying vec3 lv; varying flat float lvl; varying flat float own;
//ALBEDO
vec3 hash3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
void vertex() {
	lp = VERTEX / unit; lv = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz / unit - lp; lvl = level.w; own = 0.0;
#ifdef MANY
	lvl = INSTANCE_CUSTOM.x; own = INSTANCE_CUSTOM.y;
#endif
}
void fragment() {
	float h = dot(lp * unit, level.xyz) - lvl + (sin(lp.x * 5.0 + clock * 13.0) + sin(lp.z * 6.0 - clock * 11.0)) * 0.02 * unit * slosh;
	if (h > 0.0) discard;
	vec3 v = normalize(lv); float t = clock * 0.11 + own * 9.0;
	float a = texture(noise_tex, lp.xy * 0.17 + vec2(t, -t * 0.7) + lp.z * 0.09).r; float b = texture(noise_tex, lp.zy * 0.23 + vec2(a * 0.35, -t)).b;
	float sw = smoothstep(0.22, 0.80, a * 0.62 + b * 0.50); float nv = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	vec3 c = mix(deep, mid, sw * 0.85); c = mix(c, other, smoothstep(0.55, 0.95, b) * 0.45); c += mix(mid, other, 0.4) * pow(1.0 - nv, 2.2) * 0.55;
	float st = 0.0;
	for (int i = 0; i < 4; i++) {
		float f = float(i); vec3 p = (lp - v * (0.06 + 0.26 * f)) * (3.6 + 1.5 * f) + own * 17.0; vec3 id = floor(p); vec3 q = hash3(id + f * 7.0); float d = length(fract(p) - 0.5 - (q - 0.5) * 0.56);
		st += (1.0 - smoothstep(0.015, 0.13, d)) * step(0.42, q.z) * (0.45 + 0.55 * sin(clock * (1.5 + 5.0 * q.x) + q.y * 40.0)) * (1.0 - 0.17 * f);
	}
#ifdef MANY
	st *= 1.0 - smoothstep(20.0, 70.0, -VERTEX.z); c *= 1.28;   // (far down the shelves they would only flicker)
#endif
	c += high * st * 1.25;
	if (!FRONT_FACING) c = mix(mix(mid, high, 0.30), c, 0.35);   // (its top, seen into)
	c += high * (1.0 - smoothstep(0.0, 0.045 * unit, -h)) * 0.35;
	ALBEDO = show(c);
}
"""
const CORK := Color("b98a57")
static var _sh := {}
## (the light renderer adds a light to the finished picture, not to the light in it: the same one is about twice as much there)
const LIGHTER := "#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\n	ALBEDO *= 0.50;\n#endif"
static func _shader(n: String, code: String) -> Shader:
	if not _sh.has(n): var s := Shader.new(); s.code = code.replace("//ALBEDO", Gfx.ALBEDO_GLSL + SHOW).replace("//LIGHTER", LIGHTER); _sh[n] = s
	return _sh[n]
static var _glass := {}
## the glass: in your hands after everything else, as the gun's (Gfx.PRIO_HAND)
static func glass_mat(hand := false) -> ShaderMaterial:
	if not _glass.has(hand): var m := ShaderMaterial.new(); m.shader = _shader("glass", GLASS); m.render_priority = Gfx.PRIO_HAND if hand else 6; _glass[hand] = m
	return _glass[hand]
## what is in one (each its own: its level); in your hands it is marked as the gun is (MoonShadow.HAND); many: a shelf of them
## (MultiMesh: custom data its level, its own number)
static func juice_mat(blue: bool, hand := false, many := false) -> ShaderMaterial:
	var m := ShaderMaterial.new(); var code := JUICE
	if many: code = code.replace("shader_type spatial;", "shader_type spatial;\n#define MANY")
	if hand: code = code.replace("shadows_disabled;", "shadows_disabled;\nstencil_mode write, compare_always, %d;" % MoonShadow.HAND)
	m.shader = _shader("juice%d%d" % [int(hand), int(many)], code); m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	m.set_shader_parameter("unit", 0.04 if blue else 0.08)
	if not blue:
		m.set_shader_parameter("deep", Vector3(0.66, 0.32, 0.03)); m.set_shader_parameter("mid", Vector3(0.96, 0.62, 0.12)); m.set_shader_parameter("high", Vector3(1.0, 0.96, 0.78)); m.set_shader_parameter("other", Vector3(1.0, 0.80, 0.30))
	return m

static func _line(p: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for q: Array in p: o.push_back(Vector2(q[0], q[1]))
	return o
static func _arc(r: float, a: float, b: float, n: int) -> Array:
	var o := []
	for i in n + 1: var g := deg_to_rad(lerpf(a, b, float(i) / n)); o.push_back([cos(g) * r, sin(g) * r])
	return o
static func flask_glass(k: ArtKit) -> void:
	k.lathe(_line([[0.0004, -FOOT + 0.0012], [0.012, -FOOT + 0.0008], [0.0150, -FOOT], [0.0180, -FOOT + 0.0008]] + _arc(R, -62.0, 69.0, 26) + [[0.0135, 0.0418], [0.0128, 0.0455], [0.0125, 0.0520], [0.0125, 0.0780], [0.0134, 0.0800], [0.0156, 0.0820], [0.0166, 0.0845], [0.0163, 0.0875], [0.0148, TOP], [0.0122, TOP - 0.0004], [0.0108, 0.0880], [0.0106, 0.0800]]), 48)
static func flask_juice(k: ArtKit) -> void:
	k.lathe(_line([[0.0003, -FOOT + 0.0032], [0.0150, -FOOT + 0.0032]] + _arc(R - 0.0026, -64.0, 72.0, 24) + [[0.0106, 0.0440], [0.0104, 0.0560], [0.0104, 0.0840], [0.0003, 0.0842]]), 40)
static func flask_cork(k: ArtKit) -> void: k.paint(CORK, 0.0, 0.92); k.lathe(_line([[0.0003, 0.0730], [0.0098, 0.0732], [0.0104, 0.0745], [0.0109, 0.0890], [0.0121, 0.1000], [0.0117, 0.1020], [0.0100, 0.1032], [0.0003, 0.1034]]), 24)
## a rounded square, as many points as any other (w half its side, c its corners' radius: w is a circle)
static func _sq(w: float, c: float, y: float, n := 9) -> PackedVector3Array:
	var o := PackedVector3Array(); c = minf(c, w)
	for q in 4:
		var m := Vector2(w - c, 0).rotated(q * PI * 0.5 + PI * 0.25) * sqrt(2.0)
		for i in n: var a := (q + float(i) / (n - 1)) * PI * 0.5; o.push_back(Vector3(m.x + cos(a) * c, y, m.y + sin(a) * c))
	return o
static func _tower(k: ArtKit, sections: Array) -> void:
	var rs := []
	for s: Array in sections: rs.push_back(_sq(s[0], s[1], s[2]))
	k.grid(rs)
static func bottle_glass(k: ArtKit) -> void:
	_tower(k, [[0.001, 0.001, -G_FOOT + 0.006], [0.050, 0.020, -G_FOOT + 0.004], [0.062, 0.024, -G_FOOT], [0.071, 0.026, -G_FOOT + 0.003], [W, 0.028, -G_FOOT + 0.012], [W, 0.028, -0.05], [W, 0.028, 0.040], [W, 0.028, 0.068], [0.0742, 0.031, 0.082], [0.0685, 0.036, 0.096], [0.0590, 0.041, 0.107], [0.0470, 0.041, 0.115],
		[0.0385, 0.0385, 0.121], [0.0350, 0.0350, 0.129], [0.0340, 0.0340, 0.140], [0.0340, 0.0340, 0.158], [0.0375, 0.0375, 0.162], [0.0440, 0.0440, 0.167], [0.0450, 0.0450, 0.174], [0.0432, 0.0432, 0.182], [0.0390, 0.0390, G_TOP], [0.0315, 0.0315, G_TOP - 0.002], [0.0300, 0.0300, 0.165]])
static func bottle_juice(k: ArtKit) -> void:
	_tower(k, [[0.001, 0.001, -G_FOOT + 0.012], [0.060, 0.020, -G_FOOT + 0.012], [W - 0.006, 0.024, -G_FOOT + 0.020], [W - 0.006, 0.024, 0.060], [W - 0.009, 0.028, 0.082], [0.054, 0.036, 0.103], [0.032, 0.032, 0.119], [0.0285, 0.0285, 0.135], [0.0285, 0.0285, 0.172], [0.001, 0.001, 0.173]])
static func bottle_cork(k: ArtKit) -> void: k.paint(CORK, 0.0, 0.92); k.lathe(_line([[0.001, 0.146], [0.0270, 0.147], [0.0285, 0.150], [0.0300, 0.185], [0.0335, 0.212], [0.0320, 0.218], [0.0270, 0.221], [0.001, 0.222]]), 28)

## one of them: its glass, what is in it, its cork; hand: in your own hands before your eye
static func build(blue: bool, hand := false) -> Node3D:
	var g := Node3D.new(); g.name = "Flask" if blue else "Bottle"; g.set_meta("blue", blue); var n := "po_f" if blue else "po_b"
	BottleArt._mi(g, n + "_juice", flask_juice if blue else bottle_juice, juice_mat(blue, hand), "juice"); BottleArt._mi(g, n + "_glass", flask_glass if blue else bottle_glass, glass_mat(hand), "glass").layers = 1 << (Gfx.MAIN_ONLY - 1); BottleArt._mi(g, n + "_cork", flask_cork if blue else bottle_cork, ThrowArt.mat(hand), "cork")
	return g
## how full it is (0..1), what is up being up; how much it moves about
static func fill(g: Node3D, k: float, clock: float, slosh := 0.0) -> void:
	var j: MeshInstance3D = g.get_node("juice"); j.visible = k > 0.004
	if not j.visible: return
	var m: ShaderMaterial = j.material_override; var up := (g.global_transform.basis.orthonormalized().transposed() * Vector3.UP).normalized(); var w := 0.0
	if g.has_meta("ruby"): w = 0.056 * up.y + lerpf(-0.050, 0.050, k) * (absf(up.y) + (absf(up.x) + absf(up.z)) * 0.56)
	elif g.get_meta("blue"): w = lerpf(-R + 0.0035, 0.0165, k)
	else: var e := (absf(up.x) + absf(up.z)) * (W - 0.012) + absf(up.y) * 0.100; w = -0.017 * up.y + lerpf(-e, e * 0.72, k)
	m.set_shader_parameter("level", Vector4(up.x, up.y, up.z, w)); m.set_shader_parameter("clock", clock); m.set_shader_parameter("slosh", slosh)

# =====================================================================================================================
# 커지는 약 (the story's own, C-ㄹ-16: GiantSecret; the last drop of it is long drunk): ruby red, its bottle cut like a stone and
# wider the higher, 15 cm tall, its foot at 0, its label toward +z
# =====================================================================================================================
const RUBY_CORK := Vector3(0.0, 0.1335, 0.0)
static func _oct(w: float, c: float, y: float) -> PackedVector3Array:
	var o := PackedVector3Array(); c = minf(c, w)
	for q in 8:
		var m := Vector2((w - c) / cos(PI / 8.0), 0).rotated((q + 0.5) * PI / 4.0)
		for i in 6: var a := (q + i / 5.0) * PI / 4.0; o.push_back(Vector3(m.x + cos(a) * c, y, m.y + sin(a) * c))
	return o
static func _cut(k: ArtKit, sections: Array) -> void:
	var rs := []
	for s: Array in sections: rs.push_back(_oct(s[0], s[1], s[2]))
	k.grid(rs)
const RUBY_GLASS := [[0.0008, 0.0008, 0.0040], [0.0150, 0.0069, 0.0034], [0.0182, 0.0084, 0.0], [0.0206, 0.0095, 0.0008], [0.0216, 0.0099, 0.0040], [0.0226, 0.0104, 0.0090], [0.0340, 0.0156, 0.0950], [0.0354, 0.0163, 0.0998], [0.0352, 0.0162, 0.1030], [0.0310, 0.0143, 0.1090], [0.0180, 0.0083, 0.1192], [0.0134, 0.0120, 0.1236],
		[0.0122, 0.0122, 0.1290], [0.0119, 0.0119, 0.1392], [0.0142, 0.0142, 0.1412], [0.0154, 0.0154, 0.1440], [0.0151, 0.0151, 0.1482], [0.0137, 0.0137, 0.1500], [0.0108, 0.0108, 0.1497], [0.0101, 0.0101, 0.1440]]   # (its outline: half as broad as so much, how much of a side, how high; from under its foot up, and in over its lip)
static func ruby_glass(k: ArtKit) -> void: _cut(k, RUBY_GLASS)
static func ruby_juice(k: ArtKit) -> void:
	_cut(k, [[0.0008, 0.0008, 0.0066], [0.0180, 0.0083, 0.0066], [0.0202, 0.0093, 0.0100], [0.0314, 0.0144, 0.0950], [0.0326, 0.0150, 0.0998], [0.0276, 0.0127, 0.1080], [0.0146, 0.0067, 0.1184], [0.0102, 0.0100, 0.1240], [0.0098, 0.0098, 0.1320], [0.0008, 0.0008, 0.1322]])
static func ruby_cork(k: ArtKit) -> void: k.paint(CORK, 0.0, 0.92); k.lathe(_line([[0.0003, 0.1336], [0.0094, 0.1338], [0.0099, 0.1352], [0.0104, 0.1500], [0.0118, 0.1622], [0.0114, 0.1645], [0.0098, 0.1656], [0.0003, 0.1658]]), 24)
## its label: paper stuck over three of its sides
const LABEL := """
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D board : filter_linear_mipmap_anisotropic; uniform vec3 lit = vec3(0.92, 0.84, 0.72); uniform vec3 way = vec3(-0.4, 0.5, 0.75); varying vec3 wn;
//ALBEDO
void vertex() { wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() { vec3 c = FRONT_FACING ? texture(board, UV).rgb : vec3(0.80, 0.73, 0.60); ALBEDO = show(c * lit * (0.52 + 0.48 * max(dot(normalize(wn), normalize(way)) * (FRONT_FACING ? 1.0 : -1.0), 0.0))); }
"""
static func _ruby_label() -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); const N := 48; const LO := 0.0400; const HI := 0.0660
	for i in N + 1:
		var a := deg_to_rad(lerpf(-64.0, 64.0, float(i) / N)); var d := fposmod(a, PI / 4.0); d = minf(d, PI / 4.0 - d); d = PI / 8.0 - d   # (from the nearest corner's side: 0 at a corner, 22.5 degrees in a side's middle)
		for j in 2:
			var y := HI if j == 0 else LO; var w := lerpf(0.0226, 0.0340, (y - 0.009) / 0.086) + 0.00035; var r := w / cos(PI / 8.0 - d) - 0.0011 * (1.0 - smoothstep(0.0, 0.22, d))
			vs.push_back(Vector3(sin(a) * r, y, cos(a) * r)); var q := roundf(a / (PI / 4.0)) * PI / 4.0; var t := lerpf(q, a, 0.35); ns.push_back(Vector3(sin(t), -0.13, cos(t)).normalized()); uv.push_back(Vector2(0.004 + 0.492 * i / N, 0.813 + 0.184 * j))
		if i < N: var b := i * 2; ix.append_array([b, b + 2, b + 1, b + 1, b + 2, b + 3])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m
static func build_ruby() -> Node3D:
	var g := Node3D.new(); g.name = "Ruby"; g.set_meta("blue", false); g.set_meta("ruby", true); var jm := juice_mat(true); jm.set_shader_parameter("unit", 0.034)
	jm.set_shader_parameter("deep", Vector3(0.40, 0.015, 0.045)); jm.set_shader_parameter("mid", Vector3(0.90, 0.10, 0.13)); jm.set_shader_parameter("high", Vector3(1.0, 0.84, 0.70)); jm.set_shader_parameter("other", Vector3(1.0, 0.33, 0.10))
	BottleArt._mi(g, "po_r_juice", ruby_juice, jm, "juice"); BottleArt._mi(g, "po_r_glass", ruby_glass, glass_mat(), "glass").layers = 1 << (Gfx.MAIN_ONLY - 1); BottleArt._mi(g, "po_r_cork", ruby_cork, ThrowArt.mat(), "cork")
	var lm := ShaderMaterial.new(); lm.shader = _shader("label", LABEL); lm.set_shader_parameter("board", load("res://art/potion/vault.webp")); var mi := MeshInstance3D.new(); mi.name = "label"; mi.mesh = _ruby_label(); mi.material_override = lm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(mi)
	return g

# =====================================================================================================================
# your hands (as those that throw stage 5's things: ThrowArt)
# =====================================================================================================================
const BALL_W0 := Vector3(0.0350, -0.0130, 0.0660)
static func ball_hand(k: ArtKit) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, ThrowArt.GLOVE); var band: Array = []
	for q: Array in [[44.0, 0.0, 0.023, 0.078], [26.0, 0.0, 0.025, 0.084], [8.0, -0.001, 0.026, 0.087], [-10.0, -0.002, 0.026, 0.086], [-28.0, -0.004, 0.026, 0.082], [-44.0, -0.006, 0.025, 0.074], [-57.0, -0.009, 0.023, 0.062]]:
		band.push_back([ThrowArt._round(q[0], q[1], R + 0.0141 + maxf(0.0, -float(q[0]) - 18.0) / 39.0 * 0.006), q[2], q[3]])
	CapArt._band(k, band, Vector3.UP); var gap := func(p: Vector3) -> float: return p.length() - R
	for f in 4:
		var y: float = ThrowArt.SODA_Y[f]; var kn := ThrowArt._round(42.5 + f * 1.5, y, R + 0.0126); var a := deg_to_rad(44.0)
		ThrowArt._finger(k, ThrowArt._bones(kn, Vector3(-sin(a), -0.04, -cos(a)), Vector3.UP, ThrowArt.LENS[f], ThrowArt.FINGER_R[f], gap, ThrowArt.MOST), ThrowArt.FINGER_R[f], Vector3(0.0, y, 0.0))
	ThrowArt._thumb(k, [Vector3(0.0500, 0.0040, 0.0360), Vector3(0.0400, 0.0220, 0.0530), Vector3(0.0150, 0.0300, 0.0490), Vector3(-0.0090, 0.0290, 0.0435)], Vector3.ZERO)
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, ThrowArt.GLOVE); k.ball(BALL_W0 + Vector3(-0.002, 0.004, -0.008), Vector3(0.0235, 0.0255, 0.0235), 18, 10)
## flat on the bottle's right side, the fingers round its far edge, the thumb over the near one
const SIDE_W0 := Vector3(W + 0.0265, -0.012, 0.078)
static func side_hand(k: ArtKit) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, ThrowArt.GLOVE); var x := W + 0.0141
	CapArt._band(k, [[Vector3(x, 0.0, -0.030), 0.023, 0.078], [Vector3(x, 0.0, -0.014), 0.025, 0.084], [Vector3(x, -0.001, 0.004), 0.026, 0.087], [Vector3(x, -0.002, 0.022), 0.026, 0.086], [Vector3(x + 0.004, -0.004, 0.040), 0.025, 0.080], [Vector3(x + 0.009, -0.008, 0.059), 0.023, 0.064]], Vector3.UP)
	var gap := func(p: Vector3) -> float: var q := Vector2(absf(p.x), absf(p.z)) - Vector2.ONE * (W - 0.028); return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - 0.028
	for f in 4:
		var y: float = ThrowArt.SODA_Y[f]
		ThrowArt._finger(k, ThrowArt._bones(Vector3(x - 0.0015, y, -0.033), Vector3(0.0, -0.04, -1.0), Vector3.UP, ThrowArt.LENS[f], ThrowArt.FINGER_R[f], gap, ThrowArt.MOST), ThrowArt.FINGER_R[f], Vector3(0.0, y, 0.0))
	ThrowArt._thumb(k, [Vector3(x - 0.002, 0.004, 0.036), Vector3(x - 0.003, 0.021, 0.066), Vector3(W - 0.012, 0.034, 0.0895), Vector3(W - 0.038, 0.041, 0.0868)], Vector3(0.0, 0.03, 0.0))
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, ThrowArt.GLOVE); k.ball(SIDE_W0 + Vector3(-0.002, 0.004, -0.008), Vector3(0.0235, 0.0255, 0.0235), 18, 10)
## open and easy: its fingers toward -z, its palm toward -x, its thumb up
const OPEN_W0 := Vector3(0.0170, -0.0060, 0.0500)
static func open_hand(k: ArtKit) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, ThrowArt.GLOVE); var none := func(_p: Vector3) -> float: return 1.0
	CapArt._band(k, [[Vector3(0.0200, -0.001, -0.0300), 0.021, 0.080], [Vector3(0.0215, -0.001, -0.0150), 0.024, 0.086], [Vector3(0.0220, -0.002, 0.0030), 0.026, 0.088], [Vector3(0.0215, -0.003, 0.0190), 0.027, 0.086], [Vector3(0.0190, -0.004, 0.0340), 0.026, 0.078], [Vector3(0.0170, -0.005, 0.0480), 0.024, 0.062]], Vector3.UP)
	for f in 4:
		var y: float = [0.0300, 0.0095, -0.0110, -0.0305][f]
		ThrowArt._finger(k, ThrowArt._bones(Vector3(0.0205, y, -0.0310 + f * 0.0016), Vector3(-0.04, [0.13, 0.03, -0.08, -0.20][f], -1.0), Vector3.UP, ThrowArt.LENS[f], ThrowArt.FINGER_R[f], none, ThrowArt.MOST, [[0.20, 0.30, 0.20], [0.24, 0.36, 0.24], [0.30, 0.42, 0.28], [0.38, 0.46, 0.32]][f]), ThrowArt.FINGER_R[f], Vector3(-0.06, y, -0.03))
	ThrowArt._thumb(k, [Vector3(0.0190, 0.0080, 0.0270), Vector3(0.0100, 0.0300, 0.0170), Vector3(0.0000, 0.0540, 0.0040), Vector3(-0.0080, 0.0720, -0.0070)], Vector3(-0.05, 0.03, -0.03))
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, ThrowArt.GLOVE); k.ball(OPEN_W0 + Vector3(0.0, 0.002, -0.006), Vector3(0.0225, 0.0245, 0.0225), 18, 10)
const M := Vector3(-1, 1, 1)
static func _flip(make: Callable) -> Callable: return func(k: ArtKit) -> void: k.push(Transform3D(Basis.from_scale(M), Vector3.ZERO)); make.call(k); k.pop()
static func mirrored(x: Transform3D) -> Transform3D: var b := x.basis; return Transform3D(Basis(Vector3(b.x.x, -b.x.y, -b.x.z), Vector3(-b.y.x, b.y.y, b.y.z), Vector3(-b.z.x, b.z.y, b.z.z)), x.origin * M)

## a hand and its forearm: right, or left
class Hand:
	var g := Node3D.new(); var w0: Vector3; var left: bool; var arm: MeshInstance3D; var hand: MeshInstance3D
	func _init(parent: Node3D, key: String, make: Callable, w: Vector3, left_: bool) -> void:
		left = left_; w0 = w; g.name = key; parent.add_child(g); hand = BottleArt._mi(g, key, PotionArt._flip(make) if left else make, ThrowArt.mat(true), "hand"); arm = BottleArt._mi(g, "rl_arm", RulerArt.forearm, ThrowArt.mat(true), "arm")
	## x: where it is (a right hand's; a left one is its mirror), el: where its elbow is
	func put(x: Transform3D, el: Vector3) -> void:
		var d := x.basis.inverse() * (el - x * w0).normalized(); var a := Transform3D(Basis.looking_at(d, Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.UP), w0)
		g.transform = PotionArt.mirrored(x) if left else x; arm.transform = PotionArt.mirrored(a) if left else a
	func light(m: Material) -> void: hand.material_overlay = m; arm.material_overlay = m

# =====================================================================================================================
# how it is done: keys (seconds, where, the way its own y looks, the way its own z looks, the elbow), eased from one to the next
# =====================================================================================================================
static func key(K: Array, t: float, c: int) -> Vector3:
	var n := K.size(); t = clampf(t, float(K[0][0]), float(K[n - 1][0])); var i := 0
	while i < n - 2 and t > float(K[i + 1][0]): i += 1
	var t0: float = K[i][0]; var t1: float = K[i + 1][0]; var a: Vector3 = K[i][c]; var b: Vector3 = K[i + 1][c]; var s := (t - t0) / (t1 - t0); var h := t1 - t0
	var va := Vector3.ZERO if i == 0 else (b - (K[i - 1][c] as Vector3)) / (t1 - float(K[i - 1][0])); var vb := Vector3.ZERO if i + 2 >= n else ((K[i + 2][c] as Vector3) - a) / (float(K[i + 2][0]) - t0)
	if a.is_equal_approx(b): return a   # (held still)
	var s2 := s * s; var s3 := s2 * s
	return a * (2.0 * s3 - 3.0 * s2 + 1.0) + va * h * (s3 - 2.0 * s2 + s) + b * (3.0 * s2 - 2.0 * s3) + vb * h * (s3 - s2)
static func frame_at(K: Array, t: float, xs := 1.0) -> Transform3D:
	var y := key(K, t, 2).normalized(); var z := key(K, t, 3); z = (z - y * z.dot(y)).normalized(); var p := key(K, t, 1); p.x *= xs; return Transform3D(Basis(y.cross(z), y, z), p)

## from your own eye: the flask in your right hand
const FP_BLUE := [
	[0.00, Vector3(0.27, -0.48, -0.30), Vector3(0.20, 0.96, 0.20), Vector3(-0.10, -0.20, 0.97), Vector3(0.38, -0.66, 0.02)],
	[0.30, Vector3(0.070, -0.085, -0.285), Vector3(-0.10, 0.985, 0.12), Vector3(0.52, -0.06, 0.85), Vector3(0.44, -0.36, -0.04)],
	[0.55, Vector3(0.060, -0.075, -0.275), Vector3(-0.07, 0.985, 0.14), Vector3(0.50, -0.08, 0.86), Vector3(0.44, -0.34, -0.04)],
	[0.86, Vector3(0.012, -0.094, -0.165), Vector3(-0.05, -0.02, 0.99), Vector3(-0.10, -0.99, 0.02), Vector3(0.34, -0.26, -0.02)],
	[1.25, Vector3(0.008, -0.066, -0.155), Vector3(-0.04, -0.38, 0.92), Vector3(-0.10, -0.92, -0.38), Vector3(0.34, -0.20, -0.04)],
	[1.62, Vector3(0.008, -0.048, -0.148), Vector3(-0.04, -0.60, 0.80), Vector3(-0.10, -0.80, -0.60), Vector3(0.34, -0.17, -0.05)],
	[1.86, Vector3(0.12, -0.20, -0.27), Vector3(0.05, 0.80, 0.60), Vector3(-0.15, -0.60, 0.78), Vector3(0.36, -0.46, 0.0)],
	[2.14, Vector3(0.26, -0.56, -0.30), Vector3(0.10, 0.98, 0.15), Vector3(-0.10, -0.15, 0.98), Vector3(0.38, -0.78, 0.02)]]
## ...the gold bottle in both
const FP_GOLD := [
	[0.00, Vector3(0.0, -0.66, -0.42), Vector3(0.0, 0.98, 0.20), Vector3(0.0, -0.20, 0.98), Vector3(0.36, -0.80, 0.0)],
	[0.30, Vector3(0.0, -0.215, -0.49), Vector3(0.0, 0.975, 0.22), Vector3(0.0, -0.22, 0.975), Vector3(0.40, -0.50, 0.0)],
	[0.55, Vector3(0.0, -0.200, -0.48), Vector3(0.0, 0.970, 0.24), Vector3(0.0, -0.24, 0.970), Vector3(0.40, -0.48, 0.0)],
	[0.86, Vector3(0.0, -0.165, -0.275), Vector3(0.0, 0.18, 0.98), Vector3(0.0, -0.98, 0.18), Vector3(0.42, -0.36, -0.06)],
	[1.25, Vector3(0.0, -0.105, -0.275), Vector3(0.0, -0.12, 0.99), Vector3(0.0, -0.99, -0.12), Vector3(0.42, -0.30, -0.08)],
	[1.62, Vector3(0.0, -0.075, -0.268), Vector3(0.0, -0.30, 0.95), Vector3(0.0, -0.95, -0.30), Vector3(0.42, -0.27, -0.10)],
	[1.86, Vector3(0.0, -0.33, -0.42), Vector3(0.0, 0.85, 0.52), Vector3(0.0, -0.52, 0.85), Vector3(0.40, -0.60, 0.0)],
	[2.14, Vector3(0.0, -0.72, -0.42), Vector3(0.0, 0.98, 0.20), Vector3(0.0, -0.20, 0.98), Vector3(0.36, -0.86, 0.0)]]
## ...your two hands held up before you as you shrink (you look at them), as you grow (thrown out to the sides, then closed)
const FP_LOOK := [
	[2.20, Vector3(0.20, -0.52, -0.34), Vector3(0.90, 0.10, -0.40), Vector3(0.10, -0.80, 0.55), Vector3(0.34, -0.80, -0.06)],
	[2.62, Vector3(0.150, -0.135, -0.37), Vector3(0.93, 0.22, -0.28), Vector3(0.30, -0.93, 0.12), Vector3(0.36, -0.52, -0.10)],
	[3.30, Vector3(0.135, -0.115, -0.36), Vector3(0.96, 0.14, -0.22), Vector3(0.22, -0.95, 0.20), Vector3(0.35, -0.50, -0.10)],
	[4.10, Vector3(0.150, -0.130, -0.37), Vector3(0.93, 0.24, -0.26), Vector3(0.32, -0.92, 0.16), Vector3(0.36, -0.52, -0.10)],
	[4.62, Vector3(0.22, -0.54, -0.34), Vector3(0.90, 0.10, -0.40), Vector3(0.10, -0.80, 0.55), Vector3(0.36, -0.82, -0.06)]]
const FP_WIDE := [
	[2.20, Vector3(0.20, -0.52, -0.34), Vector3(0.90, 0.10, 0.20), Vector3(0.05, -0.85, 0.50), Vector3(0.34, -0.80, -0.06)],
	[2.70, Vector3(0.250, -0.165, -0.42), Vector3(0.80, -0.12, 0.48), Vector3(-0.38, -0.74, 0.55), Vector3(0.30, -0.56, -0.10)],
	[3.40, Vector3(0.320, -0.120, -0.44), Vector3(0.76, -0.22, 0.56), Vector3(-0.52, -0.68, 0.50), Vector3(0.33, -0.54, -0.10)],
	[4.15, Vector3(0.280, -0.145, -0.43), Vector3(0.80, -0.16, 0.50), Vector3(-0.44, -0.72, 0.54), Vector3(0.31, -0.55, -0.10)],
	[4.62, Vector3(0.22, -0.54, -0.34), Vector3(0.90, 0.10, 0.20), Vector3(0.05, -0.85, 0.50), Vector3(0.36, -0.82, -0.06)]]

## from behind: in the hero's own space (its feet at 0, ahead -z, a man's 1.7 m). The bottle's way between the places it is put
const TP_BLUE := [[0.00, Vector3(0.27, 0.92, -0.06), Vector3(0.10, 0.99, 0.0), Vector3(0, 0, 1)], [0.32, Vector3(0.15, 1.20, -0.33), Vector3(-0.06, 0.99, 0.10), Vector3(0, 0, 1)], [0.55, Vector3(0.14, 1.22, -0.33), Vector3(-0.05, 0.99, 0.12), Vector3(0, 0, 1)],
	[1.72, Vector3(0.16, 1.24, -0.32), Vector3(0.0, 0.98, 0.20), Vector3(0, -0.2, 1)], [1.90, Vector3(0.30, 0.66, -0.40), Vector3(0.0, 1.0, 0.0), Vector3(0, 0, 1)], [SET, Vector3(0.32, FOOT, -0.38), Vector3(0.0, 1.0, 0.0), Vector3(0, 0, 1)]]
const TP_GOLD := [[0.00, Vector3(0.0, 0.72, -0.24), Vector3(0.0, 0.99, 0.1), Vector3(0, 0, 1)], [0.32, Vector3(0.0, 1.12, -0.37), Vector3(0.0, 0.985, 0.16), Vector3(0, 0, 1)], [0.55, Vector3(0.0, 1.14, -0.37), Vector3(0.0, 0.98, 0.20), Vector3(0, 0, 1)],
	[1.72, Vector3(0.0, 1.12, -0.38), Vector3(0.0, 0.97, 0.24), Vector3(0, -0.2, 1)], [1.92, Vector3(0.0, 0.56, -0.50), Vector3(0.0, 1.0, 0.0), Vector3(0, 0, 1)], [SET, Vector3(0.0, G_FOOT, -0.52), Vector3(0.0, 1.0, 0.0), Vector3(0, 0, 1)]]
## its right hand after that (the left one is its mirror): where the palm is, the way the knuckles point, the way the palm faces
const TP_LOOK := [[2.12, Vector3(0.34, 0.80, -0.30), Vector3(0.05, -0.75, -0.65), Vector3(-0.9, 0.1, -0.1)], [2.60, Vector3(0.23, 1.10, -0.36), Vector3(-0.10, 0.35, -0.95), Vector3(-0.15, 0.95, 0.35)], [3.60, Vector3(0.21, 1.13, -0.36), Vector3(-0.12, 0.45, -0.90), Vector3(-0.15, 0.90, 0.45)],
	[4.25, Vector3(0.24, 1.09, -0.34), Vector3(-0.10, 0.35, -0.95), Vector3(-0.20, 0.95, 0.30)], [4.70, Vector3(0.22, 1.12, -0.32), Vector3(-0.10, 0.15, -0.98), Vector3(-0.95, 0.10, 0.0)]]
const TP_WIDE := [[2.12, Vector3(0.24, 0.72, -0.44), Vector3(0.10, -0.60, -0.80), Vector3(-0.9, 0.1, -0.1)], [2.55, Vector3(0.52, 1.08, -0.24), Vector3(0.75, -0.10, -0.65), Vector3(0.10, 0.95, -0.30)], [3.20, Vector3(0.63, 1.16, -0.12), Vector3(0.88, -0.02, -0.45), Vector3(0.05, 0.92, -0.38)],
	[3.95, Vector3(0.61, 1.14, -0.13), Vector3(0.88, -0.05, -0.45), Vector3(0.05, 0.92, -0.38)], [4.35, Vector3(0.36, 1.02, -0.26), Vector3(0.25, -0.05, -0.95), Vector3(-0.75, 0.60, 0.0)], [4.70, Vector3(0.22, 1.12, -0.32), Vector3(-0.10, 0.15, -0.98), Vector3(-0.95, 0.10, 0.0)]]

# =====================================================================================================================
# the whole of it, as you play
# =====================================================================================================================
var main_ = null; var fx: PotionFx; var fp := Node3D.new(); var veil: MeshInstance3D; var _veil_m: ShaderMaterial; var _aura: ShaderMaterial
var flask: Node3D; var bottle: Node3D; var hold_r: Hand; var side_r: Hand; var side_l: Hand; var open_r: Hand; var open_l: Hand   # from your own eye
var prop: Array[Node3D] = []       # from behind: the flask, the bottle
var left: Array = []               # put down empty: [the bottle, how long ago]
var clock := 0.0; var age := 99.0; var _blue := true; var _set_down := false; var light := 0.0; var within := 0.0   # (how bright the change is now, and what has been drunk, within you)

const VEIL := """
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform vec3 col = vec3(0.3, 0.5, 1.0); uniform float k = 0.0; uniform float low = 0.0; uniform float clock = 0.0;   // k: the light all round you; low: what shines up from your chest once it is drunk
//ALBEDO
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0); }
void fragment() {
	vec2 p = (SCREEN_UV - 0.5) * 2.0; float r = length(p * vec2(0.86, 0.98));   // (down is +)
	 float g = atan(p.y, p.x); float n = texture(noise_tex, vec2(g * 0.318 + clock * 0.05, r * 0.35 - clock * 0.22)).r;
	float x = smoothstep(0.62, 1.40, r + (n - 0.5) * 0.45) * k; x += low * exp(-dot(vec2(p.x * 0.9, p.y - 1.12), vec2(p.x * 0.9, p.y - 1.12)) * 5.5) * (0.8 + 0.4 * n); x = min(x, 1.0); ALBEDO = albedo_of(col * x); ALPHA = x * 0.8;
//LIGHTER
}
"""
## the light of it on your hands and the glass: at their edges
const AURA := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled;
uniform vec3 col = vec3(0.4, 0.6, 1.0); uniform float k = 0.0;
//ALBEDO
void fragment() { float x = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 1.8); ALBEDO = albedo_of(col * (x * 0.62 + 0.05) * k); ALPHA = 1.0;
//LIGHTER
}
"""

static func make(m) -> PotionArt: var a := PotionArt.new(); a.name = "PotionArt"; a.main_ = m; m.add_child(a); a._build(); return a
func _build() -> void:
	fx = PotionFx.make(self); fp.name = "PotionHands"; fp.visible = false; main_.cam.add_child(fp)
	flask = build(true, true); fp.add_child(flask); bottle = build(false, true); fp.add_child(bottle)
	hold_r = Hand.new(fp, "po_ball", ball_hand, BALL_W0, false); side_r = Hand.new(fp, "po_side", side_hand, SIDE_W0, false); side_l = Hand.new(fp, "po_side_l", side_hand, SIDE_W0, true); open_r = Hand.new(fp, "po_open", open_hand, OPEN_W0, false); open_l = Hand.new(fp, "po_open_l", open_hand, OPEN_W0, true)
	_aura = ShaderMaterial.new(); _aura.shader = _shader("aura", AURA); _aura.render_priority = Gfx.PRIO_HAND
	for h: Hand in [open_r, open_l]: h.light(_aura)
	for n: VisualInstance3D in fp.find_children("*", "VisualInstance3D", true, false): n.layers = 1 << (Gfx.IN_HAND - 1)
	var q := QuadMesh.new(); q.size = Vector2.ONE; veil = MeshInstance3D.new(); veil.name = "PotionVeil"; veil.mesh = q; _veil_m = ShaderMaterial.new(); _veil_m.shader = _shader("veil", VEIL); _veil_m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); _veil_m.render_priority = Gfx.PRIO_HAND; veil.material_override = _veil_m
	veil.custom_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18)); veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; veil.layers = 1 << (Gfx.MAIN_ONLY - 1); veil.visible = false; main_.cam.add_child(veil)
	for b: bool in [true, false]: var n := build(b); n.visible = false; add_child(n); prop.push_back(n)
	for i in 4: var e := build(i % 2 == 0); e.visible = false; (e.get_node("cork") as Node3D).visible = false; add_child(e); left.push_back([e, 99.0])

func _p() -> Potion: return main_.game.potion if main_.game != null else null
## the weapon out of sight for it
func busy() -> bool: var p := _p(); return p != null and p.on and not p.back and p.t > 0.16 and p.t < Potion.T - 0.30
## how far down it is on its way there and back
func low() -> float:
	var p := _p()
	if p == null or not p.on or p.back: return 0.0
	return smoothstep(0.0, 0.20, p.t) * (1.0 - smoothstep(Potion.T - 0.34, Potion.T, p.t))
static func full(t: float) -> float: return 1.0 - 0.985 * smoothstep(SIP.x + 0.02, SIP.y - 0.02, t + 0.035 * sin(t * TAU / 0.30))
static func at_lips(t: float) -> float: return smoothstep(LIFT.x, LIFT.y, t) * (1.0 - smoothstep(LOWER.x, LOWER.y, t))
func hide_all() -> void:
	fp.visible = false; veil.visible = false; fx.hide_(); age = 99.0; light = 0.0
	for n in prop: n.visible = false
	for l: Array in left: (l[0] as Node3D).visible = false; l[1] = 99.0

## once a frame, after the weapon has been posed and before the hero is (Main._pose_you)
func pose(dt: float) -> void:
	clock += dt; var p := _p(); light = 0.0
	if p == null:
		if age < 90.0 or fp.visible: hide_all()
		return
	var pl: Player = main_.player; var S := pl.size; var third: bool = main_.v3.k >= 0.5; var t := p.t
	for l: Array in left:
		if l[1] < LEFT_T: _stand(l, dt)
	if p.on and t < 0.2 and age > 0.0: _blue = p.to_small; fx.start(_blue); _set_down = false; age = -9.0
	if p.on and not p.back: age = t - Potion.GROW.x
	elif age < PotionFx.TILL: age += dt
	var on := p.on and not p.back; var drinking := on and t < SET
	fp.visible = on and not third; veil.visible = false; if not _blue: (fx.parts.shaft as Node3D).visible = third   # (you stand in it)
	for i in 2: prop[i].visible = third and drinking and (i == 0) == _blue and t > 0.20
	if on and t >= SET and not _set_down: _set_down = true; _put_down()
	if on: _from_eye(t, S) if not third else _from_behind(t)
	# the light of it
	var k := pow(S, 0.55) if _blue else lerpf(pow(S, 0.8), 1.0, 0.0); var u := clampf(age / (Potion.GROW.y - Potion.GROW.x), 0.0, 1.0); var br := 1.0
	if p.back: br = clampf(1.0 - age / 0.4, 0.0, 1.0)
	fx.put(pl.pos, k, age, 0.62 if third else 0.17, br)
	if fx.visible:
		fx.glow(Vector3.ZERO, 0.3, 0.0)
		light = smoothstep(0.0, 0.15, u) * (1.0 - smoothstep(0.75, 1.0, u)) * br * (0.86 + 0.14 * sin(clock * 23.0) * sin(clock * 9.0))
	within = (smoothstep(-1.45, -0.9, age) * (1.0 - smoothstep(-0.05, 0.75, age))) * (0.86 + 0.14 * sin(clock * 17.0)) if on else 0.0
	if not third and maxf(light, within) > 0.01:
		veil.visible = true; _veil_m.set_shader_parameter("k", light * 0.5); _veil_m.set_shader_parameter("low", within * 0.55); _veil_m.set_shader_parameter("clock", clock); _veil_m.set_shader_parameter("col", Vector3(0.24, 0.50, 1.0) if _blue else Vector3(1.0, 0.66, 0.20))
	_aura.set_shader_parameter("k", light); _aura.set_shader_parameter("col", Vector3(0.45, 0.58, 1.0) if _blue else Vector3(1.0, 0.72, 0.28))

func _cork(g: Node3D, t: float) -> void:   # (out with a pop, up and away)
	var c: Node3D = g.get_node("cork"); var u := t - POP; c.visible = u < 0.5; var s := 1.0 if g.get_meta("blue") else 1.9
	c.transform = Transform3D.IDENTITY if u <= 0.0 else Transform3D(Basis.from_euler(Vector3(-u * 9.0, 0.0, u * 13.0)), Vector3(-0.16 * u, 0.62 * u - 1.7 * u * u, -0.10 * u) * s)

func _from_eye(t: float, S: float) -> void:
	var g := View3.hand_k(S); fp.transform = Transform3D(Basis.from_scale(Vector3.ONE * g), Vector3.ZERO); var z: Vector2 = main_.hud.size; var xs := clampf((z.x / maxf(1.0, z.y)) / 1.5, 0.55, 1.0); var dr := t < SET + 0.02
	flask.visible = dr and _blue; hold_r.g.visible = dr and _blue; bottle.visible = dr and not _blue; side_r.g.visible = bottle.visible; side_l.g.visible = bottle.visible
	var gulp := at_lips(t) * maxf(0.0, sin((t - SIP.x) * TAU / 0.30)) * 0.004
	if flask.visible:
		var x := frame_at(FP_BLUE, t, xs); x.origin.y += gulp; var el := key(FP_BLUE, t, 4); el.x *= xs; flask.transform = x; hold_r.put(x, el); _cork(flask, t); fill(flask, full(t), clock, at_lips(t))
	if bottle.visible:
		var x := frame_at(FP_GOLD, t, xs); x.origin.y += gulp * 1.6; var el := key(FP_GOLD, t, 4); bottle.transform = x; side_r.put(x, el); side_l.put(x, el); _cork(bottle, t); fill(bottle, full(t), clock, at_lips(t))
	var op := t > 2.20 and t < 4.62; open_r.g.visible = op; open_l.g.visible = op
	if op:
		var K: Array = FP_LOOK if _blue else FP_WIDE; var sh := light * 0.0022
		for i in 2: var x := frame_at(K, t + (0.05 if i == 1 else 0.0), xs); x.origin += Vector3(sin(clock * 61.0 + i), sin(clock * 53.0 + i * 2.0), 0.0) * sh; (open_l if i == 1 else open_r).put(x, key(K, t, 4))

## the hero's own space (its feet, the way it faces, its size)
func _space() -> Transform3D: var h: Hero = main_.v3.hero; var pl: Player = main_.player; return Transform3D(Basis(Vector3.UP, h.yaw) * Basis.from_scale(Vector3.ONE * pl.size), pl.pos)
var _at_lips := Transform3D.IDENTITY; var _now := Transform3D.IDENTITY
## where the bottle is from behind, in the hero's own space: on its way, at the lips meanwhile
func _way(t: float) -> Transform3D:
	var h: Hero = main_.v3.hero; var K: Array = TP_BLUE if _blue else TP_GOLD; var x := frame_at(K, t); x.origin *= Vector3(1.0, lerpf(float(h.L.k), 1.0, smoothstep(1.75, SET, t)), 1.0); var k := at_lips(t)
	if k <= 0.0: return x
	var u := smoothstep(SIP.x - 0.1, SIP.y, t); var y := Vector3(-0.10 if _blue else 0.0, lerpf(0.05, -0.62, u), lerpf(0.99, 0.75, u)).normalized(); var z := Vector3(0, -1, 0); z = (z - y * z.dot(y)).normalized()
	var b := Basis(y.cross(z), y, z); var l := Transform3D(b, h.lips() - y * ((TOP - 0.004) if _blue else (G_TOP - 0.012)))
	return Transform3D(Basis(x.basis.get_rotation_quaternion().slerp(l.basis.get_rotation_quaternion(), k)), x.origin.lerp(l.origin, k))
func _from_behind(t: float) -> void:
	if t >= SET or main_.v3.hero == null: return
	_now = _way(t); var g := prop[0 if _blue else 1]; g.global_transform = _space() * _now; _cork(g, t); fill(g, full(t), clock, at_lips(t))
## ...once the hero has its bearing for the frame: what shines in its throat, and lower down (the gold one: in its belly)
func shine() -> void:
	var h: Hero = main_.v3.hero
	if h == null or main_.v3.k < 0.5 or within <= 0.01: return
	var u := smoothstep(-1.2, -0.3, age); var a := h.P[Hero.NECK].lerp(h.P[Hero.CHEST], u) if _blue else h.P[Hero.CHEST].lerp(h.P[Hero.HIPS], 0.62); var b: Basis = h.G[Hero.CHEST]
	fx.visible = true
	if age <= PotionFx.FROM: fx.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * main_.player.size), main_.player.pos)
	for n: String in fx.parts: (fx.parts[n] as Node3D).visible = fx.shows(n) and (n == "glow" or age > PotionFx.FROM)
	fx.glow(fx.global_transform.affine_inverse() * (_space() * (a + b * Vector3(0.0, 0.03 if _blue else 0.0, -0.13))), (0.26 if _blue else 0.36) * main_.player.size / fx.global_transform.basis.y.length(), within * 0.9)
## the hero's bearing for it, and its hands: [left, right] as View3.grips has them; empty: not now
func bear(h: Hero) -> void:
	var p := _p(); h.stoop = 0.0; h.chin = 0.0
	if p == null or not p.on or p.back: return
	var t := p.t; var s := smoothstep(1.66, 2.02, t) * (1.0 - smoothstep(2.20, 2.62, t)); var u := smoothstep(2.45, 2.9, t) * (1.0 - smoothstep(4.15, 4.6, t))
	h.stoop = s * (1.12 if _blue else 1.22) + (0.10 if _blue else -0.12) * u; h.dip += s * (0.15 if _blue else 0.19) + (0.02 if _blue else 0.0) * u
	h.chin = at_lips(t) * 0.42 + (-0.26 if _blue else 0.34) * u; h.guard = 0.0
const IN_HAND := Vector3(0.014, 0.050, 0.020)
## the hero's right hand round the flask's ball: where its palm has to be (Hero.grips), its knuckles along d, facing n. Their hands
## are half closed and stay so: any nearer and the fingertips are in the glass (measured on both of them: 2 mm at the most)
static func round_it(ball: Vector3, d: Vector3, n: Vector3) -> Vector3:
	d = d.normalized(); n = (n - d * n.dot(d)).normalized(); return ball - d * IN_HAND.x - n * IN_HAND.y - d.cross(n) * IN_HAND.z
func grips() -> Array:
	var p := _p()
	if not busy() or main_.v3.hero == null: return []
	var t := p.t; var X := _space(); var B := X.basis.orthonormalized(); var out: Array = [null, null]
	if t < SET:
		var c := _way(t); var lip := at_lips(t)
		if _blue:
			var dn := smoothstep(1.78, 2.0, t)   # (put down: held by its neck, from above)
			var d := B * Vector3(-0.20, 0.18 + 0.35 * lip, -0.96).lerp(Vector3(-0.15, -0.72, -0.68), dn); var n := B * Vector3(-0.96, 0.20, -0.10).lerp(Vector3(-0.95, 0.05, 0.1), dn)
			out[1] = [round_it(X * c.origin, d, n).lerp(X * (c.origin + c.basis * Vector3(0.022, 0.066, 0.02)), dn), d, n, "potion", Vector3(0.75, -0.75 + 0.45 * lip, 0.25)]
			if t < POP + 0.26: out[0] = [X * (c.origin + c.basis * Vector3(-0.045, 0.085 + 0.10 * smoothstep(POP - 0.03, POP + 0.12, t), 0.0)), B * Vector3(0.75, 0.10, -0.65), B * Vector3(0.45, -0.85, 0.1), "cork", Vector3(-0.6, -0.8, 0.2)]
		else:
			for i in 2:
				var sx := -1.0 if i == 0 else 1.0
				out[i] = [X * (c.origin + c.basis * Vector3((W + 0.006) * sx, -0.03, 0.0)), B * Vector3(-0.12 * sx, 0.15 + 0.3 * lip, -0.98), B * Vector3(-sx, 0.0, 0.05), "potion", Vector3(0.8 * sx, -0.6 + 0.3 * lip, 0.2)]
	if out[1] == null or (not _blue and t >= SET) or (t >= SET):
		var K: Array = TP_LOOK if _blue else TP_WIDE; var sh := light * 0.006
		for i in 2:
			var sx := -1.0 if i == 0 else 1.0; var m := Vector3(sx, 1, 1); var o := key(K, t, 1) * m + Vector3(sin(clock * 57.0 + i), sin(clock * 49.0 + 2.0 * i), 0) * sh; o.y *= float(main_.v3.hero.L.k)
			out[i] = [X * o, B * (key(K, t, 2) * m), B * (key(K, t, 3) * m), "potion", Vector3(0.7 * sx, -0.8, 0.35)]
	return out

# ---------------- the empty one on the ground ----------------
func _put_down() -> void:
	var pl: Player = main_.player; var S := pl.size if _blue else pl.size; var third: bool = main_.v3.k >= 0.5; var K: Array = TP_BLUE if _blue else TP_GOLD; var yaw: float = main_.v3.hero.yaw if third and main_.v3.hero != null else pl.yaw
	var at := pl.pos + Basis(Vector3.UP, yaw) * ((K[K.size() - 1][1] as Vector3) * Vector3(S, 0.0, S)); var h := pl.pos + Vector3(0, 0.3 * S, 0); var d := Vector3(at.x - h.x, 0, at.z - h.z); var l := d.length()
	if Phys.raycast_static(h, d / l, l + 0.06 * S): at = h + d / l * maxf(0.0, Phys.rh_t - 0.06 * S)
	at.y = Phys.ground_at(at.x, pl.pos.y + 0.25 * S, at.z, 0.02 * S)
	if at.y < pl.pos.y - 0.6 * S: return   # (over an edge: gone)
	var best: Array = []
	for i in left.size():
		if (i % 2 == 0) == _blue and (best.is_empty() or left[i][1] > best[1]): best = left[i]
	var n: Node3D = best[0]; best[1] = 0.0; n.visible = true; n.set_meta("k", S); n.global_transform = Transform3D(Basis(Vector3.UP, clock) * Basis.from_scale(Vector3.ONE * S), at + Vector3(0, (FOOT if _blue else G_FOOT) * S, 0)); _stand(best, 0.0)
func _stand(l: Array, dt: float) -> void:
	l[1] += dt; var n: Node3D = l[0]; var a: float = l[1]; fill(n, 0.05, clock)
	if a >= LEFT_T: n.visible = false; return
	var k := 1.0 - smoothstep(LEFT_T - 0.5, LEFT_T, a); var S: float = n.get_meta("k"); n.transform.basis = Basis(Vector3.UP, n.transform.basis.get_euler().y) * Basis.from_scale(Vector3.ONE * maxf(S * k, 0.0005))

## its shaders and meshes made ready as a stage begins (Fx.unseen), not as the first is drunk
static func warm() -> Array:
	var out: Array = []; var from: Array = [PotionFx.new()]; var hand := Node3D.new(); BottleArt._mi(hand, "po_open", open_hand, ThrowArt.mat(true), "hand"); from.push_back(hand)
	var am := ShaderMaterial.new(); am.shader = _shader("aura", AURA); BottleArt._mi(hand, "po_open", open_hand, am, "aura")
	var q := QuadMesh.new(); q.size = Vector2.ONE; var vm := ShaderMaterial.new(); vm.shader = _shader("veil", VEIL); var v := MeshInstance3D.new(); v.mesh = q; v.material_override = vm; hand.add_child(v)
	for b: bool in [true, false]:
		for h: bool in [true, false]: from.push_back(build(b, h))
	for g: Node3D in from:
		for n: GeometryInstance3D in g.get_children():
			g.remove_child(n); n.scale = Vector3.ONE * 0.001; n.custom_aabb = AABB(Vector3.ONE * -4e5, Vector3.ONE * 8e5); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; out.push_back(n)
		g.free()
	return out

## the bottle on a button: the round flask, or the square one; at: its middle, r: half its height
static func icon(ci: CanvasItem, at: Vector2, r: float, blue: bool) -> void:
	var glass := Color(1, 1, 1, 0.85); var liq := BLUE_UI if blue else GOLD_UI; var cork := Color("c79a63"); var w := maxf(1.0, r * 0.12)
	if blue:
		var c := at + Vector2(0, r * 0.34); var r1 := r * 0.64; var n := r * 0.2; var pts := PackedVector2Array(); var a0 := deg_to_rad(-12.0)
		for i in 21: var a := lerpf(a0, PI - a0, i / 20.0); pts.push_back(c + Vector2(cos(a), sin(a)) * (r1 - w))
		ci.draw_colored_polygon(pts, liq); ci.draw_circle(c + Vector2(-r1 * 0.34, r1 * 0.1), r1 * 0.14, Color(1, 1, 1, 0.9))
		var g := asin(n / r1); ci.draw_arc(c, r1, -PI / 2.0 + g, PI * 1.5 - g, 32, glass, w * 1.4, true)
		for s: float in [-1.0, 1.0]: ci.draw_line(c + Vector2(s * n, -r1 * cos(g)), at + Vector2(s * n, -r * 0.62), glass, w * 1.4, true)
		ci.draw_rect(Rect2(at + Vector2(-n * 0.9, -r), Vector2(n * 1.8, r * 0.34)), cork)
	else:
		var h := r * 0.52; var top := -r * 0.28; ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-h, r * 0.05), at + Vector2(h, r * 0.05), at + Vector2(h, r), at + Vector2(-h, r)]), liq)
		ci.draw_circle(at + Vector2(-h * 0.35, r * 0.5), r * 0.09, Color(1, 1, 1, 0.9)); var n := r * 0.22
		ci.draw_polyline(PackedVector2Array([at + Vector2(-n, -r * 0.62), at + Vector2(-n, top - r * 0.1), at + Vector2(-h, top + r * 0.12), at + Vector2(-h, r), at + Vector2(h, r), at + Vector2(h, top + r * 0.12), at + Vector2(n, top - r * 0.1), at + Vector2(n, -r * 0.62)]), glass, w * 1.4, true)
		ci.draw_rect(Rect2(at + Vector2(-n * 0.95, -r), Vector2(n * 1.9, r * 0.36)), cork)
