class_name QueenArt
extends RefCounted
## 4-2's queen bee drone (여왕벌드론), modelled ((다음 버전), the owner's: "여왕벌이 지금 2d 모델인데 최고화질3d모델로 첨부파일을 이용해
## 만들고 동영상은 꿀을 먹는 스킬, 창으로 돌진하는 스킬이야. 소리도 반영해. 스킬쓸때 bgm도 동영상처럼 나오게해.", with four pictures and two
## films to go by). Her shape is measured from the pictures (tools/queen makes the meshes and the picture of hairs in art/queen);
## how she drinks her honey and how she charges are the films', put to the fight's own time (HONEY, CHARGE below).
## What she is made of: a mesh of all that is smooth (skin_*: the bodice, the belt, the sting, the gloves, the crown, the spear,
## the hive, her eyes, lids, lashes, brows and lips: each point says which, and the shader draws each stuff from its own rule, so
## nothing blurs however near you come), and one of all that is furry (fur_*: the head, the neck, the arms, the abdomen, the
## feelers), drawn in layers one over another, each showing only the hairs that reach that high; four wings, see-through, their
## veins raised. Three of each by distance. 58 bones posed here every frame and given to the shaders in a uniform (as RhinoArt's).
## All of it only shows: where she flies, what she does and when stay with Bees, and nothing here draws on the fights' random
## numbers. (One thing follows the picture: the balls the bullets meet go with her head and her abdomen as she leans: Rig.balls)

const NB := 58
const TORSO := 0; const BELT := 1; const ABD1 := 2; const ABD2 := 3; const NECK := 4; const HEAD := 5; const CROWN := 6; const FEEL := 7; const LID := 13; const BROW := 17; const TONGUE := 23
const ARM := 24; const SPEAR := 54; const HIVE := 55; const HLID := 56; const HANDLE := 57   # (FEEL: three of the left's, three of the right's; LID: the left's upper and lower, the right's; BROW: three and three; ARM: fifteen and fifteen)
const A_ELB := 1; const A_FORE := 2; const A_HAND := 3; const A_FING := 4; const A_THUMB := 13; const A_N := 15   # (an arm's: the shoulder, half the elbow's bend, the forearm, the hand, three joints of each of three fingers, the thumb's two)
const SKULL := Vector3(0, 0.62, 0.02)      # the middle of her head
const MOUTH := Vector3(0.012, 0.45, 0.30)  # between her lips
const LONG := 0.30                         # each half of an arm
const FURL := 24                           # the most layers of hair
const LOD_R := [6.5, 15.0]                 # how far off each finer mesh is drawn (m)
const LAYERS := [[4.0, 24], [7.0, 18], [11.0, 13], [17.0, 9], [26.0, 6], [1e9, 4]]   # ...and in how many layers her fur

static var _skin: Array = []; static var _fur: Array = []; static var _wing: Array = []
static var _shaders := {}
static var rest := PackedVector3Array(); static var parent := PackedInt32Array(); static var eye_c: Array[Vector3] = []; static var eye_b: Array[Basis] = []
static var _made := 0

static func ready_made() -> void:
	if not _skin.is_empty(): return
	for i in 3: _skin.push_back(load("res://art/queen/skin_%d.res" % i)); _fur.push_back(load("res://art/queen/fur_%d.res" % i))
	for i in 2:
		var l := []
		for p: String in ["ul", "ur", "ll", "lr"]: l.push_back(load("res://art/queen/wing_%s_%d.res" % [p, i]))
		_wing.push_back(l)
	var m: Mesh = _skin[0]; rest = m.get_meta("rest"); parent = m.get_meta("parent"); var ax: PackedVector3Array = m.get_meta("eyes")
	eye_c = [rest[LID], rest[LID + 2]]; eye_b = [Basis(ax[0], ax[1], ax[2]), Basis(ax[3], ax[4], ax[5])]

# =====================================================================================================================
# the shaders
# =====================================================================================================================
static func shader(key: String) -> Shader:
	if not _shaders.has(key):
		var s := Shader.new(); var c: String = {"skin": SKIN_SHADER, "fur": FUR_SHADER, "wing": WING_SHADER}[key]
		s.code = c.replace("$SHADOWS", ", shadows_disabled" if Gfx.fplus else "").replace("$BONES", BONES_GLSL).replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$HALL", DroneArt.HALL_GLSL).replace("$HEAD", HEAD_GLSL).replace("$SHOWN", Gfx.SHOWN_GLSL)
		_shaders[key] = s
	return _shaders[key]

## the bones' moves, four to a corner (as the rhino's)
const BONES_GLSL := """
uniform vec4 bones[174];       // each bone's move from where it lies at rest, three rows of a matrix each
void skin(vec4 at, vec4 by, inout vec3 p, inout vec3 n, inout vec3 t) {
	ivec4 b = ivec4(at + 0.5) * 3; vec4 v = vec4(p, 1.0);
	vec4 r0 = bones[b.x] * by.x; vec4 r1 = bones[b.x + 1] * by.x; vec4 r2 = bones[b.x + 2] * by.x;
	if (by.y > 0.0) { r0 += bones[b.y] * by.y; r1 += bones[b.y + 1] * by.y; r2 += bones[b.y + 2] * by.y; }
	if (by.z > 0.0) { r0 += bones[b.z] * by.z; r1 += bones[b.z + 1] * by.z; r2 += bones[b.z + 2] * by.z; }
	if (by.w > 0.0) { r0 += bones[b.w] * by.w; r1 += bones[b.w + 1] * by.w; r2 += bones[b.w + 2] * by.w; }
	p = vec3(dot(r0, v), dot(r1, v), dot(r2, v));
	n = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
	t = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t)));
}
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
"""

## her head's roundness, and her mouth on it (tools/queen/model.py's lips_at, the same sums): lips from corner to corner, their
## inner edges parted by up and dn, the corners' lift, how full each lip is, how far they push out
const HEAD_GLSL := """
uniform vec4 m0 = vec4(0.012, -0.170, 0.128, 0.120);   // the mouth: its middle (x, y), how wide to her left and to her right
uniform vec4 m1 = vec4(0.056, 0.016, 0.0, 0.0);        // her left corner's lift, her right one's; the upper lip raised, the lower one dropped
uniform vec4 m2 = vec4(0.027, 0.033, 0.0, 0.0);        // how thick the upper and the lower lip are, how far out they push, her teeth showing
const vec3 SKULL = vec3(0.0, 0.62, 0.02);
float hk(float y) { return 1.0 - 0.055 * clamp(y / 0.310, -1.0, 1.0); }
float head_z(float x, float y) { float k = hk(y); return 0.335 * k * sqrt(max(1.0 - y * y / 0.0961 - x * x / (0.119025 * k * k), 0.02)); }
vec3 head_n(float x, float y, float z) { float k = hk(y); return normalize(vec3(x / (0.119025 * k * k), y / 0.0961, z / (0.112225 * k * k))); }
// along the mouth: s -1..1 (her right, her left): x; the line between the lips; how far the edge of this side's lip is from it
vec3 mouth_at(float s, float side) { float o = sqrt(max(1.0 - s * s, 0.0)); return vec3(m0.x + s * (s > 0.0 ? m0.z : m0.w), m0.y + (s > 0.0 ? m1.x : m1.y) * s * s, (side > 0.0 ? m1.z : -m1.w) * o); }
vec3 lips(float t, float w, float side) {
	float s = sin(t * 1.5707963); float o = sqrt(max(1.0 - s * s, 0.0)); vec3 q = mouth_at(s, side);
	float c = s / 0.13; float h = (abs(s) - 0.28) / 0.16;
	float T = (side > 0.0 ? m2.x * pow(o + 1e-5, 1.15) * (1.0 - 0.30 * exp(-c * c) + 0.07 * exp(-h * h)) : m2.y * pow(o + 1e-5, 1.2)) + 0.0018;
	float a = -0.95 + 3.95 * w; float y = q.y + q.z + side * T * (1.0 - cos(a)) * 0.5; float z = head_z(q.x, y);
	return vec3(q.x, y, z) + head_n(q.x, y, z) * ((0.60 * T + 0.0025) * sin(a) + 0.004 + m2.z * o);
}
"""

## all that is smooth. COLOR: which stuff (ten times its number), the shade in its corners, two more by the part
const SKIN_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx$SHADOWS;
stencil_mode write, compare_always, 2;   // (robots take no moon shadow: MoonShadow.UNSHADOWED)
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fur_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 gaze = vec4(0.0);           // where her left eye looks, and her right (about, up: radians from straight ahead of it)
uniform vec4 eyes = vec4(1.0, 0.0, 0.54, 0.54);   // her pupils' size, her eyes aglow (0..1), how high each upper lid stands (its shade)
uniform vec3 eye_c[2]; uniform mat3 eye_b[2];     // each eye's middle, and its own axes (across, up, ahead)
uniform float fine = 1.0;                // (near: the grain in leather and wood)
uniform float heat = 0.0;                // the spearhead and the gems aglow
uniform float wet = 0.0;                 // honey on her lips
uniform float flash = 0.0;               // a hit's warm glow
uniform vec3 fill = vec3(0.10, 0.12, 0.16);   // the light of the place on her from all round, for what mirrors it
$BONES
$ALBEDO
$HALL
$HEAD
varying vec3 rp; varying vec3 rn; varying vec3 wp; varying flat int kind; varying vec2 lp;
const int BODICE = 0; const int BELT = 1; const int STING = 2; const int GLOVE = 3; const int GOLD = 4; const int GEM = 5; const int WOOD = 6; const int RED = 7; const int HIVE = 8; const int HANDLE = 9; const int EYE = 10;
const int LIDS = 11; const int LINER = 12; const int BROW = 13; const int LIP = 14; const int MOUTH = 15; const int TEETH = 16; const int TONGUE = 17; const int WAX = 18;
void vertex() {
	kind = int(COLOR.r * 25.5 + 0.5); vec3 p = VERTEX; vec3 n = NORMAL; lp = UV;
	if (kind == LIP) {   // the lips, where the mouth has them now
		float s = COLOR.b > 0.5 ? 1.0 : -1.0; p = lips(UV.x, UV.y, s); vec3 a = lips(min(UV.x + 0.01, 1.0), UV.y, s) - lips(max(UV.x - 0.01, -1.0), UV.y, s); vec3 b = lips(UV.x, UV.y + 0.01, s) - lips(UV.x, UV.y - 0.01, s);
		n = normalize(cross(a, b)) * s; p += SKULL;
	} else if (kind == MOUTH || kind == TEETH) {   // inside: from the lips' edges back and in to the middle; the teeth behind each lip
		float s = COLOR.b > 0.5 ? 1.0 : -1.0; float r = UV.y; p = lips(UV.x, 0.0, s); vec3 q = mouth_at(sin(UV.x * 1.5707963), s); float o = cos(UV.x * 1.5707963);
		if (kind == MOUTH) { p.y = mix(p.y, q.y + (m1.z - m1.w) * 0.5 * o, r * r); p.z -= 0.010 + 0.11 * sqrt(r) * o; n = normalize(vec3(0.0, -s * (1.0 - r), 0.6)); }
		else { float h = min((m1.z + m1.w) * 0.62, 0.030) * o * m2.w; p.y -= s * h * r; p.z -= 0.012 + 0.006 * r; n = normalize(vec3(p.x * 3.0, 0.0, 1.0)); }
		p += SKULL;
	}
	rp = p; rn = n; vec3 t = cross(abs(n.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0), n);
	skin(CUSTOM0, CUSTOM1, p, n, t); VERTEX = p; NORMAL = n; wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz;
}
// a height as a lean of the surface (from how it changes across the screen)
vec3 bumped(vec3 n, vec3 p, float h) {
	vec3 dx = dFdx(p); vec3 dy = dFdy(p); vec3 a = cross(dy, n); vec3 b = cross(n, dx); float d = dot(dx, a);
	return normalize(abs(d) * n - sign(d) * (dFdx(h) * a + dFdy(h) * b));
}
vec4 round3(sampler2D s, vec3 p, vec3 n) { vec3 w = pow(abs(n), vec3(6.0)); w /= w.x + w.y + w.z; return texture(s, p.yz) * w.x + texture(s, p.xz) * w.y + texture(s, p.xy) * w.z; }
void fragment() {
	vec3 base = vec3(0.5); float rough = 0.5; float metal = 0.0; float spec = 0.5; float ao = COLOR.g; vec3 emis = vec3(0.0); float mirror = 1.0; vec3 soft = vec3(0.0); vec3 vn = NORMAL;
	if (kind == BODICE) { vec4 z = texture(noise_tex, rp.xy * 2.1); base = vec3(0.0052, 0.0050, 0.0048) * (0.9 + 0.3 * z.b); rough = 0.40 + 0.05 * z.g; }
	else if (kind == BELT) { base = lin(vec3(0.900, 0.705, 0.140)); base = mix(base * vec3(0.72, 0.52, 0.30), base, smoothstep(0.35, 0.95, ao)); rough = 0.42; soft = vec3(0.050, 0.030, 0.002); }
	else if (kind == STING) { base = vec3(0.0075, 0.0072, 0.0085); rough = 0.24 + 0.08 * texture(noise_tex, vec2(atan(rp.z, rp.x) * 0.6, rp.y * 0.7)).r; }
	else if (kind == GLOVE) {
		base = lin(vec3(0.905, 0.895, 0.885)); rough = 0.62; soft = vec3(0.022, 0.020, 0.019); base *= mix(vec3(0.80, 0.77, 0.76), vec3(1.0), smoothstep(0.3, 0.9, ao));
		if (fine > 0.5) { vec4 z = round3(noise_tex, rp * 9.0, rn); vec4 y = round3(noise_tex, rp * 3.1 + 0.4, rn); vn = bumped(NORMAL, VERTEX, (z.g * 0.00030 + z.r * 0.00016 + y.b * 0.00030) * length(MODEL_MATRIX[0].xyz)); base *= 0.95 + 0.07 * z.g; }
	}
	else if (kind == GOLD) { vec4 z = texture(noise_tex, vec2(lp.x * 3.0, lp.y * 0.5)); base = lin(vec3(0.905, 0.735, 0.285)); rough = 0.27 + 0.10 * z.r; metal = 0.82; soft = vec3(0.045, 0.026, 0.004); }
	else if (kind == GEM) {   // cut glass: dark, deep, a light running over its faces as she turns
		vec3 v = normalize(VIEW); float f = pow(1.0 - clamp(dot(v, NORMAL), 0.0, 1.0), 3.0); base = mix(lin(vec3(0.33, 0.29, 0.05)), lin(vec3(0.60, 0.53, 0.13)), COLOR.b) * 0.8; rough = 0.08; spec = 0.9; float s = fract(dot(reflect(-v, NORMAL), vec3(3.1, 4.3, 2.7)) + COLOR.b); emis = vec3(0.34, 0.28, 0.04) * (0.10 + 0.9 * smoothstep(0.72, 0.98, s)) * 0.30 + vec3(0.25, 0.22, 0.08) * f;
		emis += vec3(3.4, 2.3, 0.62) * heat;
	}
	else if (kind == WOOD) {
		float a = lp.x; float y = lp.y; vec4 g = texture(noise_tex, vec2(a * 0.32, y * 0.16 + 0.3)); vec4 f = texture(noise_tex, vec2(a * 1.9 + g.b * 0.25, y * 0.24)); vec4 k = texture(noise_tex, vec2(a * 0.16 + 0.5, y * 0.55));
		float r = 0.5 + 0.5 * sin((a * 5.0 + g.b * 9.0 + k.b * 3.0) * 2.0); float line = smoothstep(0.35, 0.75, f.r) * 0.6 + r * 0.4;
		base = mix(lin(vec3(0.335, 0.215, 0.140)), lin(vec3(0.635, 0.465, 0.330)), line * 0.85 + 0.12 * k.g); rough = 0.62 - 0.12 * line; spec = 0.35; if (fine > 0.5) vn = bumped(NORMAL, VERTEX, line * 0.0009 * length(MODEL_MATRIX[0].xyz));
		if (abs(rn.y) > 0.9) base = mix(lin(vec3(0.36, 0.24, 0.16)), lin(vec3(0.60, 0.44, 0.31)), 0.5 + 0.5 * sin(length(rp.xz - vec2(-1.3, 0.0)) * 900.0));
	}
	else if (kind == RED) { vec4 z = texture(noise_tex, rp.xy * 1.7); base = lin(vec3(0.735, 0.090, 0.095)) * (0.94 + 0.10 * z.b); rough = 0.27 + 0.08 * z.b; soft = vec3(0.030, 0.0, 0.0); emis = mix(vec3(3.6, 1.5, 0.22), vec3(4.2, 3.4, 1.9), heat) * heat * (0.25 + 0.75 * smoothstep(0.62, 1.15, lp.y)); }
	else if (kind == HIVE) { vec4 z = round3(noise_tex, rp * 2.3, rn); base = mix(lin(vec3(0.62, 0.395, 0.06)), lin(vec3(0.925, 0.755, 0.205)), smoothstep(0.25, 0.92, ao)) * (0.95 + 0.09 * z.b); rough = 0.36 + 0.07 * z.b; soft = vec3(0.085, 0.045, 0.004); }
	else if (kind == HANDLE) { base = lin(vec3(0.93, 0.665, 0.130)); rough = 0.34; soft = vec3(0.08, 0.035, 0.002); }
	else if (kind == EYE) {
		int i = COLOR.b > 0.5 ? 0 : 1; vec3 d = normalize(rp - eye_c[i]); vn = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(dot(bones[15].xyz, d), dot(bones[16].xyz, d), dot(bones[17].xyz, d), 0.0)).xyz);   // (5: her head's three rows)
 vec3 q = vec3(dot(d, eye_b[i][0]), dot(d, eye_b[i][1]), dot(d, eye_b[i][2]));
		vec2 g = i == 0 ? gaze.xy : gaze.zw; vec3 o = vec3(sin(g.x) * cos(g.y), sin(g.y), cos(g.x) * cos(g.y)); vec3 ox = normalize(vec3(o.z, 0.0, -o.x)); vec3 oy = cross(o, ox); vec2 e = vec2(dot(q, ox), dot(q, oy)) / 0.418; float r = dot(q, o) > 0.0 ? length(e) : 9.0;
		float w = max(fwidth(r), 0.02); vec4 z = texture(noise_tex, vec2(atan(e.y, e.x) * 0.955, r * 0.11)); vec4 z2 = texture(noise_tex, vec2(atan(e.y, e.x) * 2.546, r * 0.06 + 0.5));
		vec3 white = lin(vec3(0.900, 0.890, 0.885)); vec3 blue = mix(lin(vec3(0.665, 0.880, 0.965)), lin(vec3(0.285, 0.520, 0.690)), smoothstep(0.42, 0.98, r)); blue *= 0.72 + 0.55 * z.r * z2.r + 0.25 * z.b; blue = mix(blue, lin(vec3(0.10, 0.215, 0.32)), smoothstep(0.80, 0.98, r)); blue = mix(lin(vec3(0.33, 0.55, 0.66)), blue, smoothstep(0.0, 0.2, r - 0.40 * eyes.x));
		base = mix(blue, white, smoothstep(1.0 - w * 0.5, 1.0 + w * 0.5 + 0.03, r)); float pu = 0.425 * eyes.x; base = mix(vec3(0.0015), base, smoothstep(pu - w * 0.5, pu + w * 0.5 + 0.02, r));
		float el = asin(clamp(q.y / max(length(q.yz), 0.001), -1.0, 1.0)); float up = i == 0 ? eyes.z : eyes.w; float sh = mix(0.42, 1.0, smoothstep(0.0, 0.42, up - el + 0.05)); base *= sh * mix(0.6, 1.0, ao);   // (the lid's shade on it)
		rough = 0.05; spec = 0.6; soft = white * 0.06 * sh * smoothstep(0.9, 1.1, r);
		vec3 v = normalize(VIEW); vec3 l = normalize(vec3(-0.40, 0.52, 0.76)); float h = dot(vn, normalize(v + l)); vec3 l2 = normalize(vec3(0.55, -0.35, 0.75)); emis = vec3(1.25, 1.25, 1.3) * smoothstep(0.9920, 0.9945, h) * sh + vec3(0.05, 0.08, 0.10) * smoothstep(0.965, 1.0, dot(vn, normalize(v + l2)));
		float k = eyes.y; if (k > 0.0) { base = mix(base, vec3(0.9, 0.8, 0.5), k); emis = mix(emis, mix(vec3(5.2, 3.0, 0.72), vec3(7.5, 6.6, 4.6), smoothstep(1.15, 0.15, r)) * (0.9 + 0.2 * z.b), k); }
	}
	else if (kind == LIDS) { vec3 z = texture(fur_tex, lp / 0.115).rgb; float w = lp.y / 0.1392; base = mix(lin(vec3(0.915, 0.745, 0.215)), lin(vec3(0.965, 0.850, 0.390)), 0.5 * z.r) * mix(vec3(1.0), vec3(0.84, 0.72, 0.54), smoothstep(0.24, 0.44, w) * COLOR.b) * (0.95 + 0.14 * (z.g - 0.5)); rough = 0.80; spec = 0.2; mirror = 0.25; ao = mix(1.0, ao, 0.35); soft = vec3(0.045, 0.026, 0.004); }
	else if (kind == LINER) { base = vec3(0.0045); rough = 0.42; mirror = 0.7; }
	else if (kind == BROW) { vec4 z = round3(noise_tex, rp * 11.0, rn); base = vec3(0.0095, 0.0085, 0.0080) * (0.7 + 0.8 * z.g); rough = 0.55; if (fine > 0.5) vn = bumped(NORMAL, VERTEX, (z.g * 0.0011 + z.r * 0.0008) * length(MODEL_MATRIX[0].xyz)); }
	else if (kind == LIP) { float s = lp.x; vec4 z = texture(noise_tex, vec2(s * 1.6, lp.y * 0.10)); base = mix(lin(vec3(0.300, 0.270, 0.050)), lin(COLOR.b > 0.5 ? vec3(0.500, 0.455, 0.125) : vec3(0.585, 0.540, 0.170)), smoothstep(0.02, 0.24, lp.y)) * (0.92 + 0.12 * z.r); rough = 0.36 + 0.08 * z.r; ao = smoothstep(0.0, 0.16, lp.y) * 0.6 + 0.4; soft = vec3(0.012, 0.010, 0.001);
		base = mix(base, lin(vec3(0.80, 0.50, 0.05)), wet * 0.5); rough = mix(rough, 0.12, wet); }
	else if (kind == MOUTH) { base = mix(lin(vec3(0.44, 0.13, 0.12)), lin(vec3(0.10, 0.018, 0.022)), smoothstep(0.0, 0.7, lp.y)); rough = 0.35; ao = 1.0 - 0.75 * lp.y; mirror = 0.2; }
	else if (kind == TEETH) { base = lin(vec3(0.93, 0.915, 0.87)); rough = 0.2; ao = 0.85; soft = vec3(0.06); }
	else if (kind == TONGUE) { vec4 z = texture(noise_tex, rp.xz * 9.0); base = lin(vec3(0.84, 0.42, 0.42)) * (0.92 + 0.14 * z.g); rough = 0.30; ao = 0.9; soft = vec3(0.04, 0.006, 0.006); }
	else { base = lin(vec3(0.55, 0.31, 0.03)); rough = 0.3; soft = vec3(0.03, 0.014, 0.0); }
	NORMAL = vn; ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; AO = ao; AO_LIGHT_AFFECT = 0.4;
	// the ship in what shines on her (as DroneArt's metal: Godot's own reflections are off everywhere)
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(vn, 0.0)).xyz); vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = mix(vec3(0.08 * spec), base, metal); vec4 r4 = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04);
	float a004 = min(r4.x * r4.x, exp2(-9.28 * nv)) * r4.x + r4.y; vec2 brdf = vec2(-1.04, 1.04) * a004 + r4.zw; vec3 d = reflect(-v, n);
	float so = clamp(pow(nv + ao, exp2(-16.0 * rough - 1.0)) - 1.0 + ao, 0.0, 1.0);
	emis += (hall_at(d, wp, rough) + fill * (0.75 + 0.45 * d.y)) * (f0 * brdf.x + brdf.y) * so * mirror;
	emis += soft * fill * 4.0 * (0.6 + 0.4 * n.y) * ao;   // (light that goes in and comes out again: her gloves, the wax, the rubber)
	emis += vec3(0.319, 0.1, 0.033) * flash;
	EMISSION = albedo_of(emis);
}
"""

## her fur: one mesh drawn in layers, from the tips in to the skin. CUSTOM2: which way the hair lies there, and how long it is.
## COLOR: yellow, black or the abdomen's bands (ten times its number), the shade, and how it finds its place in the picture of hairs
const FUR_SHADER := """
shader_type spatial;
render_mode cull_back$SHADOWS;
stencil_mode write, compare_always, 2;
uniform sampler2D fur_tex : filter_linear_mipmap, repeat_enable;     // how high the hair here reaches; its own shade; the tufts
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float layers = 16.0;
uniform vec3 blow = vec3(0.0);           // which way the air lays her fur as she flies (her own frame, 0..1)
uniform float flash = 0.0;
uniform vec3 fill = vec3(0.10, 0.12, 0.16);
uniform vec3 eye_c[2]; uniform mat3 eye_b[2]; uniform vec4 open = vec4(0.54, 0.47, -0.63, -0.63);   // (how high each upper lid stands, and each lower one: nothing of her head between them)
$BONES
$ALBEDO
$HEAD
const float TILE = 0.2;                  // (tools/queen/model.py's)
varying vec3 rp; varying vec3 rn; varying float t; varying float len; varying flat int kind; varying flat int way; varying float px;
void vertex() {
	kind = int(COLOR.r * 25.5 + 0.5); way = int(COLOR.b * 3.0 + 0.5); rp = VERTEX; rn = NORMAL; len = CUSTOM2.w;
	t = clamp(1.0 - INSTANCE_CUSTOM.x * 64.0 / max(layers - 1.0, 1.0), 0.0, 1.0); if (layers < 1.5) t = 0.0;
	vec3 p = VERTEX; vec3 n = NORMAL; vec3 c = CUSTOM2.xyz + (blow - n * dot(blow, n)); float l = length(c); if (l > 1.0) { c /= l; l = 1.0; }
	p += (n * (t * (1.0 - 0.38 * l * t)) + c * (t * (0.26 + 0.52 * t))) * len;
	vec3 q = cross(abs(n.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0), n); n = normalize(n + c * 0.35 * t);
	skin(CUSTOM0, CUSTOM1, p, n, q); VERTEX = p; NORMAL = n;
}
vec2 face_uv(vec3 d, vec3 a, float r) {   // the cube's side that d is nearest, a straight ahead of it: how far round, in the picture's own measure
	vec2 q = a.x > 0.5 ? vec2(-d.z * sign(d.x), d.y) / abs(d.x) : (a.y > 0.5 ? vec2(d.x, -d.z * sign(d.y)) / abs(d.y) : vec2(d.x * sign(d.z), d.y) / abs(d.z)); return atan(q) * r + vec2(dot(a, vec3(0.37, 0.71, 0.13)), dot(a, vec3(0.53, 0.19, 0.83))) + step(0.0, dot(d, a)) * 0.29;
}
void fragment() {
	float m = max(length(dFdx(rp)), length(dFdy(rp))); float lod = max(log2(m * 512.0 / TILE), 0.0); vec3 f;
	if (way == 0) f = textureLod(fur_tex, UV / TILE * 1.5, lod + 0.58).rgb;
	else {   // round things: a side of a cube each way, and where two sides meet the hairs of both
		float TL = way == 1 ? 0.115 : TILE; lod = max(log2(m * 512.0 / TL), 0.0);
		vec3 d = rp - (way == 1 ? SKULL : vec3(0.0, -0.70, 0.0)); float R = way == 1 ? 0.33 : 0.38; vec3 a = abs(d); vec3 x = a.x >= a.y && a.x >= a.z ? vec3(1.0, 0.0, 0.0) : (a.y >= a.z ? vec3(0.0, 1.0, 0.0) : vec3(0.0, 0.0, 1.0)); f = textureLod(fur_tex, face_uv(d, x, R) / TL, lod).rgb;
		vec3 b = a * (1.0 - x); vec3 y = b.x >= b.y && b.x >= b.z ? vec3(1.0, 0.0, 0.0) : (b.y >= b.z ? vec3(0.0, 1.0, 0.0) : vec3(0.0, 0.0, 1.0)); float k = smoothstep(0.82, 1.0, dot(b, y) / dot(a, x));
		if (k > 0.0) { vec3 g = textureLod(fur_tex, face_uv(d, y, R) / TL, lod).rgb; g.r *= k; if (g.r > f.r) f = g; }
	}
	float far = clamp(lod / 5.0, 0.0, 1.0);
	if (t > 0.001 && (f.r < t * mix(1.0, 0.52, far) || len < 0.0015)) discard;
	if (way == 1 && rp.z > 0.05) {   // the eyes: nothing of her head between the lids
		int i = rp.x > 0.0 ? 0 : 1; vec3 q = rp - eye_c[i]; float zf = dot(q, eye_b[i][2]); if (zf > 0.0 && dot(q, q) < 0.0225) { float el = atan(dot(q, eye_b[i][1]), zf); float ac = max(abs(dot(q, eye_b[i][0])) / length(q) - 0.70, 0.0) / 0.205; float k = sqrt(max(1.0 - ac * ac, 0.0)); if (el < open[i] * k - 0.02 && el > open[i + 2] * k + 0.02) discard; }   // (rounded off to the corners)
	}
	if (way == 1 && rp.z > 0.1) {   // the mouth: nothing of her head across it when it opens
		vec3 q = rp - SKULL; float s = (q.x - m0.x) / (q.x > m0.x ? m0.z : m0.w);
		if (abs(s) < 1.0) { vec3 a = mouth_at(s, 1.0); vec3 b = mouth_at(s, -1.0); float o = sqrt(1.0 - s * s); float up = a.y + a.z; float dn = b.y + b.z; if (q.y < up + 0.012 * o && q.y > dn - 0.012 * o) { if (t > 0.001 || (q.y < up && q.y > dn && up - dn > 0.004)) discard; } }
	}
	vec4 z = texture(noise_tex, rp.xy * 1.3 + rp.z * vec2(0.7, 1.1)); float own = f.g - 0.5; float tuft = f.b - 0.5;
	int c = kind;
	if (kind == 2) { float y = rp.y + own * 0.018 + tuft * 0.010; c = y > -0.522 ? 1 : (y > -0.697 ? 0 : (y > -0.842 ? 1 : (y > -0.971 ? 0 : 1))); }   // the abdomen's bands, black and yellow in turn, each hair the colour of where it grows
	float h = clamp(mix(t, 0.55, far * step(0.001, t)), 0.0, 1.0); h = mix(0.74, h, clamp(len / 0.014, 0.12, 1.0));   // (how far up the hair we are; the short nap of her face is nearly all tips)
	vec3 base; vec3 rim;
	if (c == 1) { base = mix(vec3(0.0018, 0.0017, 0.0017), vec3(0.0150, 0.0145, 0.0140), h * h) * (1.0 + 0.9 * own); rim = vec3(0.10, 0.105, 0.11); }
	else {
		base = mix(lin(vec3(0.690, 0.470, 0.070)), lin(vec3(0.930, 0.755, 0.215)), smoothstep(0.0, 0.55, h)); base = mix(base, lin(vec3(0.975, 0.870, 0.440)), smoothstep(0.45, 1.0, h) * 0.75);
		base *= 1.0 + mix(0.10, 0.34, clamp(len / 0.014, 0.0, 1.0)) * own + 0.10 * tuft + 0.08 * (z.b - 0.5); base.g *= 1.0 + 0.06 * own;
		if (way == 1) { vec3 q = (rp - SKULL - vec3(0.0, -0.096, 0.335)) / vec3(0.034, 0.026, 0.05); base *= mix(vec3(1.0), vec3(0.80, 0.62, 0.42), exp(-dot(q, q)) * 0.75); }   // (her nose, browner beneath)
		rim = vec3(0.60, 0.42, 0.10);
	}
	float ao = COLOR.g * mix(c == 1 ? 0.40 : 0.56, 1.0, smoothstep(0.0, 0.62, h)); float nv = clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0);
	ALBEDO = albedo_of(base); ROUGHNESS = 0.85; AO = ao; AO_LIGHT_AFFECT = 0.72;
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 e = rim * fill * (pow(1.0 - nv, 2.0) * 1.5 * h * (0.65 + 0.35 * n.y)) * ao;   // (light caught in the fuzz along her edges)
	EMISSION = albedo_of(e + vec3(0.319, 0.1, 0.033) * flash);
}
void light() {   // (fur: the light goes a little round it, and through its edge from behind)
	float nl = dot(NORMAL, LIGHT); float w = clamp((nl + 0.30) / 1.30, 0.0, 1.0); float r = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); float b = clamp(dot(-LIGHT, VIEW) * 0.5 + 0.5, 0.0, 1.0);
	DIFFUSE_LIGHT += (w * w * (3.0 - 2.0 * w) * 0.55 + w * 0.45 + r * r * r * b * 0.35) * ATTENUATION * LIGHT_COLOR / PI;
}
"""

## her wings: a thin skin you see through, clearer in the middle of each cell, browner by the root, the veins raised on it
const WING_SHADER := """
shader_type spatial;
render_mode cull_disabled, depth_draw_never, diffuse_lambert_wrap, specular_schlick_ggx, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 fill = vec3(0.10, 0.12, 0.16); uniform float glow = 0.0; uniform vec4 bend = vec4(0.0);   // (how far its tip lags the beat; twisted)
uniform float ghost = 0.0;
$BONES
$ALBEDO
$HALL
varying vec3 wp; varying flat int kind;
void vertex() {
	kind = int(COLOR.r * 25.5 + 0.5); float u = COLOR.b; VERTEX.z += bend.x * u * u; VERTEX.z += bend.y * VERTEX.y * u; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec4 z = texture(noise_tex, UV * 2.6); vec4 y = texture(noise_tex, UV * 0.8); float u = COLOR.b; vec3 base; float a; float rough = 0.30;
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float nv = clamp(abs(dot(n, v)), 0.0, 1.0);
	if (kind == 0) { base = mix(lin(vec3(0.74, 0.62, 0.42)), lin(vec3(0.905, 0.880, 0.845)), smoothstep(0.02, 0.42, u)) * (0.94 + 0.10 * y.b); a = mix(0.80, 0.56, smoothstep(0.0, 0.5, u)) + 0.10 * (1.0 - COLOR.a) + 0.05 * (z.b - 0.5); a = mix(a, 0.95, pow(1.0 - nv, 3.0)); }
	else { base = lin(kind == 1 ? vec3(0.735, 0.635, 0.480) : vec3(0.80, 0.72, 0.60)); a = 0.96; rough = 0.42; }
	a *= 1.0 - ghost; ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = 0.4; ALPHA = a; BACKLIGHT = base * 0.55;
	vec3 e = (hall_at(reflect(-v, n), wp, rough) + fill * 0.7) * (0.035 + 0.5 * pow(1.0 - nv, 5.0)) + base * fill * 0.55; EMISSION = albedo_of(e + vec3(1.6, 1.0, 0.25) * glow * (0.2 + 0.8 * u));
}
"""

# =====================================================================================================================
# how she holds herself: one row of numbers for the body, one for the face
# =====================================================================================================================
## the body: leaning forward, to her left (degrees), the belt's and the abdomen's bend back; the head's nod, turn and tilt and the hands
## (from the middle of her torso), these in a frame that stays upright however she leans, the spear's way and how far down the shaft she holds it, the hive (leaning, turned,
## tipped; 0 hung from her fist .. 1 sitting on her palm), her fists, her wings swept back, the hive's lid open, the feelers forward, each elbow's way up (-1 down)
const PITCH := 0; const LEAN := 1; const BEND := 2; const TAIL := 3; const NOD := 4; const TURN := 5; const TILT := 6; const RX := 7; const RY := 8; const RZ := 9; const LX := 10; const LY := 11; const LZ := 12
const SPX := 13; const SPY := 14; const SPZ := 15; const SPG := 16; const HVX := 17; const HVY := 18; const HVZ := 19; const PALM := 20; const FISTR := 21; const FISTL := 22; const SWEEP := 23; const OPEN := 24; const FEELS := 25; const ELR := 26; const ELL := 27; const NP := 28
const POSES := {
	"idle": [53, 0, 3, 2, 3, 38, 8, -0.54, -0.08, 0.36, 0.62, 0.04, -0.25, -0.17, 1.0, 0.15, 0.0, 0, 46, 0, 0, 1, 1, 0, 0, 0, -1, 1]}

# ---- the face: each upper lid's height and each lower one's (degrees; her left, her right), the brows' inner end, middle and
# outer end up (mm; left, right), the mouth (its middle x, y; width to her left, right; the corners' lift; the lips parted up,
# down; how thick; how far out; the teeth), the tongue (how far out, to her left), the pupils, the eyes aglow, honey on her lips
const FL := 0; const FB := 4; const FM := 10; const FT := 22; const FP := 24; const FG := 25; const FW := 26; const NF := 27
const FACES := {
	"smirk": [31, 27, -36, -36, 0, 0, 0, 0, 0, 0, 0.012, -0.170, 0.128, 0.120, 0.056, 0.016, 0.0, 0.0, 0.027, 0.033, 0.0, 0.0, 0, 0, 1.0, 0, 0]}

static var _pose := {}; static var _face := {}
static func pose(name: String) -> PackedFloat32Array:
	if not _pose.has(name): _pose[name] = PackedFloat32Array(POSES[name])
	return _pose[name]
static func face(name: String) -> PackedFloat32Array:
	if not _face.has(name): _face[name] = PackedFloat32Array(FACES[name])
	return _face[name]

# =====================================================================================================================
# one queen
# =====================================================================================================================
static func make(root: Node3D) -> Rig:
	ready_made(); var r := Rig.new(); _made += 1; r.rng.seed = 73009 + _made * 7919
	r.body = Node3D.new(); r.body.name = "Queen"; root.add_child(r.body); var room := AABB(Vector3(-2.6, -2.2, -2.6), Vector3(5.2, 4.6, 5.2))   # (what the bones, the spear and the wings can reach)
	r.skin = ShaderMaterial.new(); r.skin.shader = shader("skin"); r.fur = ShaderMaterial.new(); r.fur.shader = shader("fur")
	for m: ShaderMaterial in [r.skin, r.fur]: m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("fur_tex", load("res://art/queen/fur.webp")); m.set_shader_parameter("eye_c", PackedVector3Array(eye_c)); m.set_shader_parameter("eye_b", eye_b)
	r.mi = MeshInstance3D.new(); r.mi.name = "QueenBody"; r.mi.mesh = _skin[2]; r.mi.material_override = r.skin; r.mi.custom_aabb = room; r.mi.set_meta("body", true); r.body.add_child(r.mi)
	r.mm = MultiMesh.new(); r.mm.transform_format = MultiMesh.TRANSFORM_3D; r.mm.use_custom_data = true; r.mm.use_colors = true; r.mm.mesh = _fur[2]; r.mm.instance_count = FURL
	for i in FURL: r.mm.set_instance_transform(i, Transform3D.IDENTITY); r.mm.set_instance_color(i, Color.WHITE); r.mm.set_instance_custom_data(i, Color(i / 64.0, 0, 0, 0))
	r.hair = MultiMeshInstance3D.new(); r.hair.name = "QueenFur"; r.hair.multimesh = r.mm; r.hair.material_override = r.fur; r.hair.custom_aabb = room; r.hair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.body.add_child(r.hair)
	for i in 4:
		var g := MeshInstance3D.new(); g.name = "Wing%d" % i; g.mesh = _wing[1][i]; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = shader("wing"); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); g.material_override = m; r.body.add_child(g); r.wings.push_back(g)
	r.setup(); return r

class Rig:
	var body: Node3D; var mi: MeshInstance3D; var hair: MultiMeshInstance3D; var mm: MultiMesh; var skin: ShaderMaterial; var fur: ShaderMaterial; var wings: Array[MeshInstance3D] = []
	var rng := RandomNumberGenerator.new()   # its own: how she looks never draws on the fights' numbers
	var lp := PackedVector3Array(); var g: Array[Transform3D] = []; var rows := PackedVector4Array(); var rot: Array[Basis] = []; var mov := PackedVector3Array()
	var cur := PackedFloat32Array(); var look := PackedFloat32Array(); var gaze := Vector2.ZERO; var clock := 0.0; var lod := -1; var hairs := 0

	func setup() -> void:
		rows.resize(NB * 3); mov.resize(NB)
		for b in NB: g.push_back(Transform3D.IDENTITY); rot.push_back(Basis.IDENTITY); lp.push_back(QueenArt.rest[b] if QueenArt.parent[b] < 0 else QueenArt.rest[b] - QueenArt.rest[QueenArt.parent[b]])
		cur = QueenArt.pose("idle").duplicate(); look = QueenArt.face("smirk").duplicate(); put(); show_face()

	## which mesh, and how many layers of hair, for someone this far off
	func near(d: float) -> void:
		var l := 0
		while l < 2 and d > float(LOD_R[l]) * (1.06 if l < lod else 1.0): l += 1
		if l != lod: lod = l; mi.mesh = QueenArt._skin[l]; mm.mesh = QueenArt._fur[l]; skin.set_shader_parameter("fine", 1.0 if l == 0 else 0.0); for i in 4: wings[i].mesh = QueenArt._wing[mini(l, 1)][i]
		var n := 0
		while d > float(LAYERS[n][0]): n += 1
		var h: int = LAYERS[n][1]
		if h != hairs: hairs = h; mm.visible_instance_count = h; fur.set_shader_parameter("layers", float(h))

	# ---- the bones ----
	func _bone(b: int, r: Basis, m := Vector3.ZERO) -> void:
		g[b] = g[QueenArt.parent[b]] * Transform3D(r, lp[b] + m)
	func _free(b: int, t: Transform3D) -> void: g[b] = t
	static func _x(d: float) -> Basis: return Basis(Vector3.RIGHT, deg_to_rad(d))
	## the least turn that lays a on b
	static func _arc(a: Vector3, b: Vector3) -> Basis:
		var c := a.dot(b)
		if c > 0.99999: return Basis.IDENTITY
		if c < -0.99999: return Basis(Vector3.UP, PI)
		return Basis(a.cross(b).normalized(), acos(c))
	## an arm (0 her left, 1 her right): the wrist at h, the elbow out along pole, the hand turned so (all upright, as she stands). What
	## she holds runs along the hand's z, and the hand rolls about it as far as the wrist needs so that it never bends past WRIST
	func _arm(i: int, h: Vector3, pole: Vector3, hand: Basis, curl: float) -> void:
		var o := ARM + i * A_N; var s := 1.0 if i == 0 else -1.0; var sh := g[TORSO] * lp[o]; var d := h - sh; var l := minf(d.length(), LONG * 1.985); var u := d.normalized(); var w := sh + u * l
		var p := (pole - u * pole.dot(u)).normalized(); var e := sh + u * (l * 0.5) + p * sqrt(maxf(LONG * LONG - l * l * 0.25, 0.0)); var ax := g[TORSO].basis * Vector3(s, 0, 0)
		var au := (e - sh).normalized(); var af := (w - e).normalized(); var ru := _arc(ax, au) * g[TORSO].basis; var rf := _arc(au, af) * ru
		var flat := af - hand.z * af.dot(hand.z)
		if flat.length() > 0.2: var a := hand.x * s; var off := a.signed_angle_to(flat.normalized(), hand.z); hand = Basis(hand.z, off - clampf(off, -WRIST, WRIST)) * hand
		var hx := hand.x * s; var over := hx.angle_to(af) - WRIST   # (and the hive's handle, being an arch, lets the fist lean on it)
		if over > 0.0 and GIVE[i] > 0.0: hand = Basis(hx.cross(af).normalized(), minf(over, GIVE[i])) * hand
		var tw := atan2(af.dot(rf.z.cross(hand.z)), rf.z.dot(hand.z) - af.dot(rf.z) * af.dot(hand.z)); ru = Basis(au, tw) * ru; rf = Basis(af, tw) * rf   # (the whole arm turned about itself with the hand, so the glove's cuff is never wrung)
		var half := Basis(ru.get_rotation_quaternion().slerp(rf.get_rotation_quaternion(), 0.5))
		g[o] = Transform3D(ru, sh); g[o + A_ELB] = Transform3D(half, e); g[o + A_FORE] = Transform3D(rf, e); var H := Transform3D(hand, w); g[o + A_HAND] = H; var k := clampf(curl, 0.0, 1.0)
		for f in 3:   # (each finger's three joints bent and the finger a little longer the tighter it shuts, side by side)
			var q := o + A_FING + f * 3; var R := H.basis; var S := Basis(Vector3.UP, s * deg_to_rad(float(SPREAD[f]) * k)); var at := H * lp[q]
			for j in 3:
				R = R * Basis(Vector3(0, 0, 1), -s * deg_to_rad(curl * float(GRIP[i][j]))); var a := lp[q + j + 1].normalized() if j < 2 else Basis(Vector3(0, 0, 1), -s * 0.35) * lp[q + 2].normalized()
				g[q + j] = Transform3D(R * S * _stretch(a, lerpf(1.0, REACH[i], k)), at)
				if j < 2: at = g[q + j] * lp[q + j + 1]
		for j in 2:   # (the thumb, longer too as it reaches over her fingers)
			var a := _mir(THUMB[j], s); var r := Basis.IDENTITY.slerp(_arc(a, _mir(THUMB_ON[j], s)), k); var at := H * lp[o + A_THUMB] if j == 0 else g[o + A_THUMB] * lp[o + A_THUMB + 1]; g[o + A_THUMB + j] = Transform3D(H.basis * r * _stretch(a, lerpf(1.0, 1.30, k)), at)
	const WRIST := 0.60; const GIVE := [0.30, 0.0]; const GRIP := [[39.5, 65.8, 44.0], [37.2, 57.2, 40.0]]; const REACH := [1.10, 1.22]; const SPREAD := [4.5, 0.0, -5.0]   # (degrees more than at rest: her left shut on the hive's handle, her right on the shaft)
	const THUMB := [Vector3(0.58, -0.30, 0.76), Vector3(0.80, -0.38, 0.45)]; const THUMB_ON := [Vector3(0.06, -0.86, 0.50), Vector3(0.30, -0.72, -0.62)]   # (her left thumb's two halves at rest, and shut over her fingers)
	static func _mir(v: Vector3, s: float) -> Vector3: return Vector3(v.x * s, v.y, v.z).normalized()
	static func _stretch(a: Vector3, k: float) -> Basis: var q := a * (k - 1.0); return Basis(Vector3(1, 0, 0) + q * a.x, Vector3(0, 1, 0) + q * a.y, Vector3(0, 0, 1) + q * a.z)

	## every bone from the rows of numbers
	func put() -> void:
		var c := cur; var T := Transform3D(_x(c[PITCH]) * Basis(Vector3(0, 0, 1), deg_to_rad(c[LEAN])), Vector3.ZERO); g[TORSO] = T
		var hd := Basis(Vector3.UP, deg_to_rad(c[TURN])) * _x(c[NOD]) * Basis(Vector3(0, 0, 1), deg_to_rad(c[TILT]))   # (her head turns in the upright frame, and her neck halfway)
		g[NECK] = Transform3D(Basis(T.basis.get_rotation_quaternion().slerp(hd.get_rotation_quaternion(), 0.45)), T * (lp[NECK] + Vector3(0, -0.045, 0))); g[HEAD] = Transform3D(hd, g[NECK] * lp[HEAD])
		_bone(BELT, _x(c[BEND])); _bone(ABD1, _x(c[TAIL])); _bone(ABD2, _x(c[TAIL] * 0.9)); _bone(CROWN, Basis.IDENTITY)
		for i in 6: _bone(FEEL + i, _x(c[FEELS]))
		# her hands and what they hold: the spear stands in her right fist, the hive hangs from her left
		var way := Vector3(c[SPX], c[SPY], c[SPZ]).normalized(); var rh := Vector3(c[RX], c[RY], c[RZ]); var out := rh - T * lp[ARM + A_N]; out = (out - way * way.dot(out)).normalized()
		_arm(1, rh, Vector3(-0.35, c[ELR], -0.3), Basis(-out, way.cross(-out), way), c[FISTR])   # (the fingers out along the arm, round the shaft; the thumb up it)
		var rw := g[ARM + A_N + A_HAND]; g[SPEAR] = Transform3D(Basis(out, way, out.cross(way)), rw * GRIP_R - way * c[SPG])
		var hb := Basis.from_euler(Vector3(deg_to_rad(c[HVX]), deg_to_rad(c[HVY]), deg_to_rad(c[HVZ]))); var bar := Basis(Vector3.UP, deg_to_rad(c[HVY])).x
		_arm(0, Vector3(c[LX], c[LY], c[LZ]), Vector3(0.3, c[ELL], 0.1), Basis(Vector3(0, -1, 0), Vector3(0, -1, 0).cross(bar), -bar), c[FISTL])
		g[HIVE] = Transform3D(hb, g[ARM + A_HAND] * GRIP_L - hb * Vector3(0, 0.385, 0)); _bone(HLID, _x(-c[OPEN] * 100.0)); _bone(HANDLE, Basis.IDENTITY)
		_face_bones(); _rows(); _wings()
	const GRIP_R := Vector3(-0.128, -0.073, 0.0); const GRIP_L := Vector3(0.1333, -0.057, 0.0)
	func _rows() -> void:
		for b in NB:
			var t := g[b]; var o := t.origin - t.basis * QueenArt.rest[b]; var B := t.basis; var k := b * 3
			rows[k] = Vector4(B.x.x, B.y.x, B.z.x, o.x); rows[k + 1] = Vector4(B.x.y, B.y.y, B.z.y, o.y); rows[k + 2] = Vector4(B.x.z, B.y.z, B.z.z, o.z)
		skin.set_shader_parameter("bones", rows); fur.set_shader_parameter("bones", rows)

	# ---- the face ----
	func _face_bones() -> void:
		var f := look
		for i in 2:
			var ax: Vector3 = QueenArt.eye_b[i].x; _bone(LID + i * 2, Basis(ax, -deg_to_rad(f[FL + i]))); _bone(LID + i * 2 + 1, Basis(ax, -deg_to_rad(f[FL + 2 + i])))
			for j in 3: _bone(BROW + i * 3 + j, Basis.IDENTITY, Vector3(0, f[FB + i * 3 + j] * 0.001, 0))
		_bone(TONGUE, Basis(Vector3.UP, deg_to_rad(f[FT + 1] * 30.0)), Vector3(0.02 * f[FT + 1], -0.012 * f[FT], 0.085 * f[FT] - 0.05))
	func show_face() -> void:
		fur.set_shader_parameter("open", Vector4(deg_to_rad(look[FL]), deg_to_rad(look[FL + 1]), deg_to_rad(look[FL + 2]), deg_to_rad(look[FL + 3]))); var f := look; var a := Vector4(f[FM], f[FM + 1], f[FM + 2], f[FM + 3]); var b := Vector4(f[FM + 4], f[FM + 5], f[FM + 6], f[FM + 7]); var c := Vector4(f[FM + 8], f[FM + 9], f[FM + 10], f[FM + 11])
		for m: ShaderMaterial in [skin, fur]: m.set_shader_parameter("m0", a); m.set_shader_parameter("m1", b); m.set_shader_parameter("m2", c)
		skin.set_shader_parameter("eyes", Vector4(f[FP], f[FG], deg_to_rad(f[FL]), deg_to_rad(f[FL + 1]))); skin.set_shader_parameter("wet", f[FW])
	func see(l: Vector2, r: Vector2) -> void: skin.set_shader_parameter("gaze", Vector4(l.x, l.y, r.x, r.y))
	## how far each eye turns to look at p (her own frame): about and up from straight ahead of it, no further than an eye goes
	func toward(p: Vector3) -> Array:
		var o := []
		for i in 2: var q := (g[HEAD].basis * QueenArt.eye_b[i]).inverse() * (p - g[LID + i * 2].origin); o.push_back(Vector2(clampf(atan2(q.x, maxf(q.z, 0.01)), -0.52, 0.52), clampf(atan2(q.y, Vector2(q.x, q.z).length()), -0.30, 0.34)))
		return o

	# ---- the wings ----
	const WING_AT := [Vector3(0.075, 0.17, -0.205), Vector3(-0.075, 0.17, -0.205), Vector3(0.070, 0.10, -0.215), Vector3(-0.070, 0.10, -0.215)]; const WING_UP := [10.0, 10.0, -27.0, -27.0]
	var beat := PackedFloat32Array([0, 0, 0, 0])
	func _wings() -> void:
		for i in 4:
			var s := 1.0 if i % 2 == 0 else -1.0; var w := wings[i]; var sw := deg_to_rad(50.0 + cur[SWEEP])
			# (along the wing: out, up by its own slope, swept back; beating about the body's own long axis)
			var b := Basis(Vector3(0, 0, 1), s * deg_to_rad(WING_UP[i])); b = Basis(Vector3.UP, s * (sw + beat[i])) * b
			w.transform = g[TORSO] * Transform3D(b, WING_AT[i])
