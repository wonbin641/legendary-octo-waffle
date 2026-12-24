class_name QueenArt
extends RefCounted
## 4-2's queen bee drone (여왕벌드론), modelled (1.102.0, the owner's: "여왕벌이 지금 2d 모델인데 최고화질3d모델로 첨부파일을 이용해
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
## how much of that is drawn at each step of the computer's quality ladder (1.102.0, the owner's: lighter as the quality goes down;
## World.GFX_LEVELS): the finest of her meshes; how far off LOD_R's lines are, a share of it; the share of her fur's layers (four
## at the least); how light the skin is under it (a thin coat shows it between the hairs: 0 as dark as under a thick one). Below
## 낮음 (World.gfx_under) her lightest mesh and four layers; 낮음 a quarter of the fur; 보통 half, and none of the finest mesh (as on
## a phone); 높음 three quarters; 매우 높음 and 최고 all of her
const WEIGHT := [[2, 1.0, 0.0, 1.0], [1, 0.5, 0.25, 0.75], [1, 0.7, 0.5, 0.0], [0, 0.7, 0.75, 0.0], [0, 1.0, 1.0, 0.0]]
static func weight(step: int) -> Array: return WEIGHT[0 if step < 0 else (step + 1 if step < 2 else (3 if step < 6 else 4))]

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
// (the ship's blue light and the game's tone curve take the gold out of yellow: how much of each is put back, measured on the owner's film of her in a ship)
const vec3 WAX_IN = vec3(1.04, 0.70, 0.31); const vec3 FUR_IN = vec3(1.08, 0.715, 0.46); const vec3 GOLD_IN = vec3(1.02, 0.77, 0.56);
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
float lip_steep(float s, float o, float side) { float k = (side > 0.0 ? m1.z : m1.w) * s / (max(o, 0.02) * (s > 0.0 ? m0.z : m0.w)); return min(sqrt(1.0 + k * k), 2.6); }   // (as the mouth opens its edges run up to the corners: as thick there across as they are upright)
vec3 lips(float t, float w, float side) {
	float s = sin(t * 1.5707963); float o = sqrt(max(1.0 - s * s, 0.0)); vec3 q = mouth_at(s, side);
	float c = s / 0.13; float h = (abs(s) - 0.28) / 0.16;
	float T = (side > 0.0 ? m2.x * pow(o + 1e-5, 1.15) * (1.0 - 0.30 * exp(-c * c) + 0.07 * exp(-h * h)) : m2.y * pow(o + 1e-5, 1.2)) + 0.0018;
	float a = -0.95 + 3.95 * w; float y = q.y + q.z + side * T * lip_steep(s, o, side) * (1.0 - cos(a)) * 0.5; float z = head_z(q.x, y);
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
uniform float aura = 0.0;                // the honey's strength in her: green light along her edges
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
		if (kind == MOUTH) { p.y = mix(p.y + s * 0.006 * o, q.y + (m1.z - m1.w) * 0.5 * o, r * r); p.z -= 0.008 + 0.12 * sqrt(r) * o; n = normalize(vec3(0.0, -s * (1.0 - r), 0.6)); }
		else {   // (the arch of her teeth, narrower than her lips: a band of one height to near the corners)
			float h = min((m1.z + m1.w) * 0.60, s > 0.0 ? 0.030 : 0.017) * m2.w * pow(o + 1e-4, 0.45); p.x = m0.x + (p.x - m0.x) * 0.93; float e = q.y + q.z; p.y = s > 0.0 ? mix(e + 0.010 * o, e - h, r) : mix(e - 0.010 * o, e + h, r) - 0.030 * (1.0 - min(m2.w * 4.0, 1.0)); p.z = head_z(p.x, clamp(p.y, -0.25, 0.0)) - 0.020 - (s > 0.0 ? 0.0 : 0.007); n = normalize(vec3(p.x * 5.0, 0.0, 1.0));
		}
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
	else if (kind == BELT) { base = lin(vec3(0.900, 0.705, 0.140)) * WAX_IN; base = mix(base * vec3(0.72, 0.52, 0.30), base, smoothstep(0.35, 0.95, ao)); rough = 0.42; soft = vec3(0.052, 0.022, 0.0008); }
	else if (kind == STING) { base = vec3(0.0075, 0.0072, 0.0085); rough = 0.24 + 0.08 * texture(noise_tex, vec2(atan(rp.z, rp.x) * 0.6, rp.y * 0.7)).r; }
	else if (kind == GLOVE) {
		base = lin(vec3(0.905, 0.895, 0.885)); rough = 0.62; soft = vec3(0.022, 0.020, 0.019); base *= mix(vec3(0.80, 0.77, 0.76), vec3(1.0), smoothstep(0.3, 0.9, ao));
		if (fine > 0.5) { vec4 z = round3(noise_tex, rp * 9.0, rn); vec4 y = round3(noise_tex, rp * 3.1 + 0.4, rn); vn = bumped(NORMAL, VERTEX, (z.g * 0.00030 + z.r * 0.00016 + y.b * 0.00030) * length(MODEL_MATRIX[0].xyz)); base *= 0.95 + 0.07 * z.g; }
	}
	else if (kind == GOLD) { vec4 z = texture(noise_tex, vec2(lp.x * 3.0, lp.y * 0.5)); base = lin(vec3(0.905, 0.735, 0.285)) * GOLD_IN; rough = 0.27 + 0.10 * z.r; metal = 0.82; soft = vec3(0.047, 0.020, 0.0022); }
	else if (kind == GEM) {   // cut glass: dark, deep, a light running over its faces as she turns
		vec3 v = normalize(VIEW); float f = pow(1.0 - clamp(dot(v, NORMAL), 0.0, 1.0), 3.0); base = mix(lin(vec3(0.33, 0.29, 0.05)), lin(vec3(0.60, 0.53, 0.13)), COLOR.b) * 0.8; rough = 0.08; spec = 0.9; float s = fract(dot(reflect(-v, NORMAL), vec3(3.1, 4.3, 2.7)) + COLOR.b); emis = vec3(0.34, 0.28, 0.04) * (0.10 + 0.9 * smoothstep(0.72, 0.98, s)) * 0.30 + vec3(0.25, 0.22, 0.08) * f;
		emis += vec3(2.4, 0.80, 0.07) * heat;
	}
	else if (kind == WOOD) {
		float a = lp.x; float y = lp.y; vec4 g = texture(noise_tex, vec2(a * 0.32, y * 0.16 + 0.3)); vec4 f = texture(noise_tex, vec2(a * 1.9 + g.b * 0.25, y * 0.24)); vec4 k = texture(noise_tex, vec2(a * 0.16 + 0.5, y * 0.55));
		float r = 0.5 + 0.5 * sin((a * 5.0 + g.b * 9.0 + k.b * 3.0) * 2.0); float line = smoothstep(0.35, 0.75, f.r) * 0.6 + r * 0.4;
		base = mix(lin(vec3(0.335, 0.215, 0.140)), lin(vec3(0.635, 0.465, 0.330)), line * 0.85 + 0.12 * k.g); rough = 0.62 - 0.12 * line; spec = 0.35; if (fine > 0.5) vn = bumped(NORMAL, VERTEX, line * 0.0009 * length(MODEL_MATRIX[0].xyz));
		if (abs(rn.y) > 0.9) base = mix(lin(vec3(0.36, 0.24, 0.16)), lin(vec3(0.60, 0.44, 0.31)), 0.5 + 0.5 * sin(length(rp.xz - vec2(-1.3, 0.0)) * 900.0));
	}
	else if (kind == RED) { vec4 z = texture(noise_tex, rp.xy * 1.7); base = lin(vec3(0.735, 0.090, 0.095)) * (0.94 + 0.10 * z.b); rough = 0.27 + 0.08 * z.b; soft = vec3(0.030, 0.0, 0.0); emis = mix(vec3(2.4, 0.46, 0.02), vec3(4.2, 2.0, 0.24), heat) * heat * (0.25 + 0.75 * smoothstep(0.62, 1.15, lp.y)); }
	else if (kind == HIVE) { vec4 z = round3(noise_tex, rp * 2.3, rn); base = mix(lin(vec3(0.62, 0.395, 0.06)), lin(vec3(0.925, 0.755, 0.205)), smoothstep(0.25, 0.92, ao)) * WAX_IN * (0.95 + 0.09 * z.b); rough = 0.36 + 0.07 * z.b; soft = vec3(0.088, 0.032, 0.0012); }
	else if (kind == HANDLE) { base = lin(vec3(0.93, 0.665, 0.130)) * WAX_IN; rough = 0.34; soft = vec3(0.083, 0.025, 0.0006); }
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
		float k = eyes.y; if (k > 0.0) { base = mix(base, vec3(0.12, 0.03, 0.0), k); soft *= 1.0 - k; mirror = 1.0 - 0.7 * k; emis = mix(emis, mix(vec3(1.25, 0.36, 0.022), vec3(3.6, 1.75, 0.16), smoothstep(1.10, 0.35, r)) * (0.82 + 0.36 * z.b) * mix(1.0, 0.62, exp(-pow((r - 0.98) / 0.07, 2.0))), k); }
	}
	else if (kind == LIDS) { vec3 z = texture(fur_tex, lp / 0.115).rgb; float w = lp.y / 0.1392; base = mix(lin(vec3(0.915, 0.745, 0.215)), lin(vec3(0.965, 0.850, 0.390)), 0.5 * z.r) * FUR_IN * mix(vec3(1.0), vec3(0.84, 0.72, 0.54), smoothstep(0.24, 0.44, w) * COLOR.b) * (0.95 + 0.14 * (z.g - 0.5)); rough = 0.80; spec = 0.2; mirror = 0.25; ao = mix(1.0, ao, 0.35); soft = vec3(0.048, 0.019, 0.0018); }
	else if (kind == LINER) { base = vec3(0.0045); rough = 0.42; mirror = 0.7; }
	else if (kind == BROW) { vec4 z = round3(noise_tex, rp * 11.0, rn); base = vec3(0.0095, 0.0085, 0.0080) * (0.7 + 0.8 * z.g); rough = 0.55; if (fine > 0.5) vn = bumped(NORMAL, VERTEX, (z.g * 0.0011 + z.r * 0.0008) * length(MODEL_MATRIX[0].xyz)); }
	else if (kind == LIP) { float s = lp.x; vec4 z = texture(noise_tex, vec2(s * 1.6, lp.y * 0.10)); base = mix(lin(vec3(0.300, 0.270, 0.050)), lin(COLOR.b > 0.5 ? vec3(0.500, 0.455, 0.125) : vec3(0.585, 0.540, 0.170)), smoothstep(0.02, 0.24, lp.y)) * (0.92 + 0.12 * z.r); rough = 0.36 + 0.08 * z.r; ao = smoothstep(0.0, 0.16, lp.y) * 0.6 + 0.4; soft = vec3(0.012, 0.010, 0.001);
		base = mix(base, lin(vec3(0.80, 0.50, 0.05)), wet * 0.5); rough = mix(rough, 0.12, wet); }
	else if (kind == MOUTH) { base = mix(lin(vec3(0.40, 0.125, 0.105)), lin(vec3(0.085, 0.016, 0.018)), smoothstep(0.0, 0.55, lp.y)); rough = 0.75; spec = 0.1; ao = 1.0 - 0.85 * lp.y; mirror = 0.05; soft = vec3(0.020, 0.003, 0.003) * (1.0 - lp.y); }
	else if (kind == TEETH) { float s = sin(lp.x * 1.5707963); float g = abs(fract(s * 5.0 + 0.5) - 0.5) * 2.0; base = lin(vec3(0.945, 0.930, 0.890)) * mix(0.86, 1.0, smoothstep(0.02, 0.14, g)) * mix(1.0, 0.50, s * s) * (COLOR.b > 0.5 ? 1.0 : 0.72) * mix(0.55, 1.0, smoothstep(0.1, 0.62, lp.y)); rough = 0.18; ao = 0.9; soft = vec3(0.05); }
	else if (kind == TONGUE) { vec4 z = texture(noise_tex, rp.xz * 9.0); base = lin(vec3(0.84, 0.42, 0.42)) * (0.92 + 0.14 * z.g) * mix(0.74, 1.0, smoothstep(0.0, 0.010, abs(rp.x - 0.010))); rough = 0.30; ao = 0.9; soft = vec3(0.04, 0.006, 0.006); }
	else { base = lin(vec3(0.55, 0.31, 0.03)); rough = 0.3; soft = vec3(0.03, 0.014, 0.0); }
	NORMAL = vn; ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; AO = ao; AO_LIGHT_AFFECT = 0.4;
	// the ship in what shines on her (as DroneArt's metal: Godot's own reflections are off everywhere)
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(vn, 0.0)).xyz); vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = mix(vec3(0.08 * spec), base, metal); vec4 r4 = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04);
	float a004 = min(r4.x * r4.x, exp2(-9.28 * nv)) * r4.x + r4.y; vec2 brdf = vec2(-1.04, 1.04) * a004 + r4.zw; vec3 d = reflect(-v, n);
	float so = clamp(pow(nv + ao, exp2(-16.0 * rough - 1.0)) - 1.0 + ao, 0.0, 1.0);
	emis += (hall_at(d, wp, rough) + fill * (0.75 + 0.45 * d.y)) * (f0 * brdf.x + brdf.y) * so * mirror;
	emis += soft * fill * 4.0 * (0.6 + 0.4 * n.y) * ao;   // (light that goes in and comes out again: her gloves, the wax, the rubber)
	emis += vec3(0.319, 0.1, 0.033) * flash + vec3(0.05, 0.80, 0.10) * (aura * pow(1.0 - nv, 4.0) * (0.75 + 0.5 * texture(noise_tex, vec2(rp.x * 0.9 + rp.z, rp.y * 0.7 - TIME * 0.35)).r));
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
uniform float layers = 16.0; uniform float thin = 0.0;   // (thin: WEIGHT's last)
uniform vec3 blow = vec3(0.0);           // which way the air lays her fur as she flies (her own frame, 0..1)
uniform float flash = 0.0; uniform float aura = 0.0;
uniform vec3 fill = vec3(0.10, 0.12, 0.16);
uniform vec3 eye_c[2]; uniform mat3 eye_b[2]; uniform vec4 open = vec4(0.54, 0.47, -0.63, -0.63); uniform float slant = 0.0;   // (how high each upper lid stands, and each lower one: nothing of her head between them; and how far they are turned)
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
		int i = rp.x > 0.0 ? 0 : 1; vec3 q = rp - eye_c[i]; float zf = dot(q, eye_b[i][2]); if (zf > 0.0 && dot(q, q) < 0.0225) { float sl = i == 0 ? -slant : slant; vec3 ea = eye_b[i][0] * cos(sl) + eye_b[i][1] * sin(sl); vec3 eu = eye_b[i][1] * cos(sl) - eye_b[i][0] * sin(sl); float el = atan(dot(q, eu), zf); float sd = dot(q, ea) / length(q); float ac = max(abs(sd) - ((sd > 0.0) == (i == 0) ? 0.67 : 0.70), 0.0) / 0.205; float k = sqrt(max(1.0 - ac * ac, 0.0)); if (el < open[i] * k - 0.02 && el > open[i + 2] * k + 0.02) discard; }   // (rounded off to the corners, the outer one a little sooner)
	}
	if (way == 1 && rp.z > 0.1) {   // the mouth: nothing of her head across it when it opens
		vec3 q = rp - SKULL; float s = (q.x - m0.x) / (q.x > m0.x ? m0.z : m0.w);
		if (abs(s) < 1.0) { vec3 a = mouth_at(s, 1.0); vec3 b = mouth_at(s, -1.0); float o = sqrt(1.0 - s * s); float up = a.y + a.z; float dn = b.y + b.z; float k = min((up - dn) / 0.015, 1.0); float tu = (m2.x * o + 0.0018) * lip_steep(s, o, 1.0) * 0.45 * k; float tl = (m2.y * o + 0.0018) * lip_steep(s, o, -1.0) * 0.5 * k;   // (to beneath the middle of each lip)
			if (q.y < up + max(0.012 * o, tu) && q.y > dn - max(0.012 * o, tl)) { if (t > 0.001 || (q.y < up + tu && q.y > dn - tl && up - dn > 0.004)) discard; } }
	}
	vec4 z = texture(noise_tex, rp.xy * 1.3 + rp.z * vec2(0.7, 1.1)); float own = f.g - 0.5; float tuft = f.b - 0.5;
	int c = kind;
	if (kind == 2) { float y = rp.y + own * 0.018 + tuft * 0.010; c = y > -0.522 ? 1 : (y > -0.697 ? 0 : (y > -0.842 ? 1 : (y > -0.971 ? 0 : 1))); }   // the abdomen's bands, black and yellow in turn, each hair the colour of where it grows
	float h = clamp(mix(t, 0.55, far * step(0.001, t)), 0.0, 1.0); h = mix(h, max(h, 0.5), thin); h = mix(0.74, h, clamp(len / 0.014, 0.12, 1.0));   // (how far up the hair we are; the short nap of her face is nearly all tips)
	vec3 base; vec3 rim;
	if (c == 1) { base = mix(vec3(0.0018, 0.0017, 0.0017), vec3(0.0150, 0.0145, 0.0140), h * h) * (1.0 + 0.9 * own); rim = vec3(0.10, 0.105, 0.11); }
	else {
		base = mix(lin(vec3(0.690, 0.470, 0.070)), lin(vec3(0.930, 0.755, 0.215)), smoothstep(0.0, 0.55, h)); base = mix(base, lin(vec3(0.975, 0.870, 0.440)), smoothstep(0.45, 1.0, h) * 0.75);
		base *= FUR_IN * (1.0 + mix(0.10, 0.34, clamp(len / 0.014, 0.0, 1.0)) * own + 0.10 * tuft + 0.08 * (z.b - 0.5)); base.g *= 1.0 + 0.06 * own;
		if (way == 1) { vec3 q = (rp - SKULL - vec3(0.0, -0.096, 0.335)) / vec3(0.034, 0.026, 0.05); base *= mix(vec3(1.0), vec3(0.80, 0.62, 0.42), exp(-dot(q, q)) * 0.75); }   // (her nose, browner beneath)
		rim = vec3(0.64, 0.31, 0.046);
	}
	float ao = COLOR.g * mix(c == 1 ? 0.40 : 0.56, 1.0, smoothstep(0.0, 0.62, h)); float nv = clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0);
	ALBEDO = albedo_of(base); ROUGHNESS = 0.85; AO = ao; AO_LIGHT_AFFECT = 0.72;
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; vec3 e = rim * fill * (pow(1.0 - nv, 2.0) * 1.5 * h * (0.65 + 0.35 * n.y)) * ao;   // (light caught in the fuzz along her edges)
	EMISSION = albedo_of(e + vec3(0.319, 0.1, 0.033) * flash + vec3(0.05, 0.80, 0.10) * (aura * pow(1.0 - nv, 3.8) * (c == 1 ? 1.1 : 0.75) * (0.35 + 0.65 * h)));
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
uniform vec3 fill = vec3(0.10, 0.12, 0.16); uniform float glow = 0.0; uniform float aura = 0.0; uniform vec4 bend = vec4(0.0);   // (how far its tip lags the beat; twisted)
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
	a *= 1.0 - ghost; ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = 0.4; BACKLIGHT = base * 0.55;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALPHA = a;
#else
	ALPHA = pow(a, 2.05);   // (Forward+ mixes light, not what is shown of it: as clear against the dark as the web's)
#endif
	vec3 e = (hall_at(reflect(-v, n), wp, rough) + fill * 0.7) * (0.035 + 0.5 * pow(1.0 - nv, 5.0)) + base * vec3(0.33, 0.265, 0.175) * (dot(fill, vec3(1.0)) * 2.6); EMISSION = albedo_of(e + vec3(1.6, 1.0, 0.25) * glow * (0.2 + 0.8 * u) + vec3(0.02, 0.26, 0.035) * aura * (0.15 + 0.85 * u));
}
"""

# =====================================================================================================================
# how she holds herself: one row of numbers for the body, one for the face
# =====================================================================================================================
## the body: leaning forward, to her right (degrees), the belt's and the abdomen's bend back; the head's nod, turn and tilt and the wrists
## (from the middle of her torso), these in a frame that stays upright however she leans, the spear's way and how far up the shaft she holds it, the hive (leaning, turned,
## tipped; 0 hung from her fist .. 1 standing on her palm), her fists, her wings swept back, the hive's lid open, the feelers forward, each elbow's way up (-1 down)
const PITCH := 0; const LEAN := 1; const BEND := 2; const TAIL := 3; const NOD := 4; const TURN := 5; const TILT := 6; const RX := 7; const RY := 8; const RZ := 9; const LX := 10; const LY := 11; const LZ := 12
const SPX := 13; const SPY := 14; const SPZ := 15; const SPG := 16; const HVX := 17; const HVY := 18; const HVZ := 19; const PALM := 20; const FISTR := 21; const FISTL := 22; const SWEEP := 23; const OPEN := 24; const FEELS := 25; const ELR := 26; const ELL := 27; const NP := 28
const HOVER := [18, 0, 4, 4, 2, 0, 0, -0.60, -0.15, 0.22, 0.65, -0.23, 0.06, -0.17, 1.0, 0.10, 0.0, 0, 40, 0, 0, 1, 1, 0, 0, 0, -1, 1]
const POSES := {   # (what is not named: as in HOVER)
	"hover": {},
	"picture": {PITCH: 53, BEND: 3, TAIL: 2, NOD: 3, TURN: 38, TILT: 8, RX: -0.54, RY: -0.08, RZ: 0.36, LX: 0.62, LY: 0.04, LZ: -0.25, SPZ: 0.15, HVY: 46},   # the owner's picture of her from her left
	"calm": {PITCH: 15, RY: -0.20, LY: -0.28, NOD: 5},
	"proud": {PITCH: 8, NOD: -3, RX: -0.64, RY: -0.02, RZ: 0.20, SPX: -0.10, SPZ: 0.04, TAIL: 8, LX: 0.62, FEELS: 6},
	# the charge
	"gather": {PITCH: 12, TAIL: 8, NOD: 7, RX: -0.66, RY: -0.12, RZ: 0.20, SPX: -0.32, SPY: 0.95, SPZ: 0.05, LX: 0.67, LY: -0.20, LZ: 0.05, FEELS: 10},
	"raise": {PITCH: 6, TAIL: 12, NOD: 2, RX: -0.68, RY: 0.04, RZ: 0.22, SPX: -0.40, SPY: 0.92, SPZ: 0.05, LX: 0.68, LY: -0.16, LZ: 0.06, FEELS: -6, SWEEP: -6},
	"wheel": {PITCH: 8, TAIL: 10, NOD: 0, RX: -0.50, RY: 0.10, RZ: 0.36, SPX: 0.10, SPY: 1.0, SPZ: 0.20, LX: 0.68, LY: -0.16, LZ: 0.04},
	"across": {PITCH: 14, LEAN: -5, NOD: 6, TURN: -4, RX: -0.10, RY: -0.04, RZ: 0.46, SPX: 0.90, SPY: 0.43, SPZ: 0.12, LX: 0.66, LY: -0.24, LZ: 0.0, ELR: -0.6},
	"sweep": {PITCH: 14, LEAN: 2, NOD: 4, RX: -0.58, RY: 0.06, RZ: 0.34, SPX: 0.02, SPY: 0.16, SPZ: 1.0, LX: 0.68, LY: -0.20, LZ: 0.02, ELR: -0.4},
	"draw": {PITCH: -4, LEAN: 5, BEND: 8, TAIL: 12, NOD: -2, TURN: -4, RX: -0.735, RY: 0.12, RZ: 0.11, SPX: -0.48, SPY: 0.40, SPZ: 0.78, LX: 0.70, LY: -0.12, LZ: 0.12, FEELS: -12, ELR: -0.3},
	"cry": {PITCH: 2, BEND: 2, TAIL: 4, NOD: -8, RX: -0.76, RY: 0.02, RZ: 0.14, SPX: -0.42, SPY: 0.10, SPZ: 0.90, LX: 0.76, LY: -0.04, LZ: 0.10, SWEEP: -10, FEELS: -18, ELR: -0.5},
	"couch": {PITCH: 36, BEND: -2, TAIL: -4, NOD: 6, RX: -0.29, RY: -0.02, RZ: -0.04, SPX: 0.04, SPY: 0.03, SPZ: 1.0, SPG: -0.36, LX: 0.46, LY: -0.26, LZ: 0.30, SWEEP: 14, FEELS: -20, ELR: 0.6},
	"dash": {PITCH: 52, BEND: -6, TAIL: -8, NOD: 5, RX: -0.28, RY: 0.01, RZ: 0.0, SPX: 0.03, SPY: 0.02, SPZ: 1.0, SPG: -0.38, LX: 0.38, LY: -0.28, LZ: 0.30, SWEEP: 26, FEELS: -34, ELR: 0.6},
	"spent": {PITCH: 27, BEND: 6, TAIL: 10, NOD: 18, TILT: 6, RX: -0.56, RY: -0.27, RZ: 0.24, SPX: -0.14, SPY: 0.92, SPZ: 0.38, LX: 0.58, LY: -0.34, LZ: 0.12, FEELS: 16},
	# the drone bees out of her hive
	"hold_out": {PITCH: 14, NOD: 6, TURN: 6, RX: -0.62, RY: 0.12, RZ: 0.16, SPX: -0.14, SPY: 1.0, SPZ: 0.05, LX: 0.42, LY: -0.26, LZ: 0.38, HVX: 6, HVY: -66, PALM: 1, FISTL: 0.42, ELL: -1},
	"let_out": {PITCH: 20, NOD: 2, TURN: 4, RX: -0.66, RY: 0.08, RZ: 0.26, SPX: 0.14, SPY: 0.08, SPZ: 1.0, SPG: -0.15, LX: 0.42, LY: -0.16, LZ: 0.42, HVX: 30, HVY: -66, PALM: 1, FISTL: 0.42, OPEN: 1.22, ELL: -1, ELR: -0.5},
	# the honey
	"catch": {PITCH: 16, NOD: 6, RX: -0.56, RY: -0.10, RZ: 0.20, LX: 0.34, LY: -0.35, LZ: 0.30, HVX: 4, HVY: -66, PALM: 1, FISTL: 0.42, ELL: -1},
	"see": {PITCH: 13, NOD: 13, TURN: 15, TILT: 4, RX: -0.62, RY: -0.10, RZ: 0.18, LX: 0.33, LY: -0.36, LZ: 0.31, HVX: 4, HVY: -66, HVZ: 6, PALM: 1, FISTL: 0.42, OPEN: 1.25, ELL: -1, FEELS: 10},
	"lift": {PITCH: 11, NOD: 9, TURN: 15, TILT: 6, RX: -0.64, RY: -0.10, RZ: 0.16, LX: 0.29, LY: -0.30, LZ: 0.33, HVX: 0, HVY: -66, HVZ: 9, PALM: 1, FISTL: 0.42, OPEN: 1.3, ELL: -1, FEELS: 6},
	"gasp": {PITCH: 6, NOD: 1, TURN: 12, TILT: 6, RX: -0.66, RY: -0.06, RZ: 0.14, LX: 0.27, LY: -0.27, LZ: 0.34, HVX: -3, HVY: -66, HVZ: 11, PALM: 1, FISTL: 0.42, OPEN: 1.3, ELL: -1, FEELS: -10},
	"sip": {PITCH: 13, NOD: 12, TURN: 14, TILT: 8, RX: -0.64, RY: -0.10, RZ: 0.14, LX: 0.262, LY: -0.262, LZ: 0.285, HVX: -5, HVY: -66, HVZ: 14, PALM: 1, FISTL: 0.42, OPEN: 1.3, ELL: -1, FEELS: 4},
	"gulp": {PITCH: 8, NOD: 11, TURN: 13, TILT: 10, RX: -0.66, RY: -0.08, RZ: 0.12, LX: 0.258, LY: -0.235, LZ: 0.262, HVX: -8, HVY: -66, HVZ: 20, PALM: 1, FISTL: 0.42, OPEN: 1.3, ELL: -1, FEELS: 10},
	"lower": {PITCH: 13, NOD: 6, TURN: 4, TILT: 5, RX: -0.62, RY: -0.12, RZ: 0.18, LX: 0.38, LY: -0.35, LZ: 0.29, HVX: 2, HVY: -66, HVZ: 4, PALM: 1, FISTL: 0.42, OPEN: 1.3, ELL: -1, FEELS: 4},
	"yum": {PITCH: 9, NOD: 8, TURN: -4, TILT: -10, RX: -0.60, RY: -0.10, RZ: 0.18, LX: 0.41, LY: -0.36, LZ: 0.27, HVX: 2, HVY: -66, PALM: 1, FISTL: 0.42, OPEN: 1.3, ELL: -1, FEELS: 14},
	"sigh": {PITCH: 8, NOD: -9, TURN: 16, TILT: 6, RX: -0.62, RY: -0.10, RZ: 0.18, LX: 0.42, LY: -0.37, LZ: 0.26, HVX: 2, HVY: -66, PALM: 1, FISTL: 0.42, OPEN: 1.1, ELL: -1, FEELS: -6},
	# struck down
	"limp": {PITCH: -6, LEAN: 6, BEND: -14, TAIL: -16, NOD: -22, TILT: 14, RX: -0.62, RY: 0.12, RZ: 0.16, LX: 0.62, LY: 0.16, LZ: 0.20, FISTR: 0.35, FISTL: 0.35, SWEEP: 20, FEELS: 20}}

# ---- the face: each upper lid's height and each lower one's (degrees; her left, her right), the brows' inner end, middle and
# outer end up (mm; left, right), the mouth (its middle x, y; width to her left, right; the corners' lift; the lips parted up,
# down; how thick; how far out; the teeth), the tongue (how far out, to her left), the pupils, the eyes aglow, honey on her lips,
# how much she looks at you (0..1; below 0, how much into her hive), where her eyes go otherwise (about, up), and how far her
# eyes are turned, the inner corners up (degrees: gentler; below 0, fiercer)
const FL := 0; const FB := 4; const FM := 10; const UP := 16; const DN := 17; const FT := 22; const FP := 24; const FG := 25; const FW := 26; const LK := 27; const GX := 28; const GY := 29; const SL := 30; const NF := 31
const SMIRK := [31, 27, -36, -36, 0, 0, 0, 0, 0, 0, 0.012, -0.170, 0.128, 0.120, 0.056, 0.016, 0.0, 0.0, 0.027, 0.033, 0.0, 0.0, 0, 0, 1.0, 0, 0, 1, 0, 0, 0]
const FACES := {   # (as POSES: what is not named is the smirk's)
	"smirk": {},
	"calm": {0: 25, 1: 25, 12: 0.110, 13: 0.110, 14: 0.030, 15: 0.030, LK: 0.4, 4: 14, 5: 5, 6: 0, 7: 14, 8: 5, 9: 0, SL: 4},
	"smile": {0: 35, 1: 35, 2: -33, 3: -33, 12: 0.125, 13: 0.125, 14: 0.056, 15: 0.054, UP: 0.010, DN: 0.018, 21: 1.0, 4: 20, 5: 8, 6: 0, 7: 20, 8: 8, 9: 0, SL: 9},
	"keen": {0: 29, 1: 28, 4: -20, 5: -9, 6: 8, 7: -20, 8: -9, 9: 8, 12: 0.112, 13: 0.112, 14: 0.022, 15: 0.018, SL: -2},
	"lit": {0: 33, 1: 32, 4: -22, 5: -10, 6: 9, 7: -22, 8: -10, 9: 9, 12: 0.108, 13: 0.108, 14: 0.016, 15: 0.014, FG: 1.0, SL: -2},
	"oh": {0: 38, 1: 38, 4: -14, 5: 6, 6: 10, 7: -14, 8: 6, 9: 10, 10: 0.0, 11: -0.176, 12: 0.052, 13: 0.052, 14: 0.0, 15: 0.0, UP: 0.026, DN: 0.046, 18: 0.026, 19: 0.028, 20: 0.012, 22: -2.0, FG: 1.0, SL: 4},
	"grin": {0: 34, 1: 32, 4: -20, 5: -6, 6: 10, 7: -20, 8: -6, 9: 10, 12: 0.130, 13: 0.128, 14: 0.056, 15: 0.050, UP: 0.018, DN: 0.026, 21: 1.0},
	"yell": {0: 41, 1: 40, 4: -20, 5: -2, 6: 14, 7: -20, 8: -2, 9: 14, 11: -0.166, 12: 0.118, 13: 0.116, 14: 0.040, 15: 0.036, UP: 0.034, DN: 0.074, 21: 0.8, 22: 0.18, SL: 1},
	"fierce": {0: 30, 1: 29, 4: -22, 5: -8, 6: 10, 7: -22, 8: -8, 9: 10, 12: 0.128, 13: 0.122, 14: 0.050, 15: 0.036, UP: 0.006, DN: 0.010, 21: 1.0, FG: 0.55, LK: 0.7, SL: -3},
	"spent": {0: 6, 1: 3, 2: -35, 3: -35, 12: 0.070, 13: 0.070, 14: -0.004, 15: -0.004, UP: 0.010, DN: 0.030, 21: 0.4, LK: 0.3, GX: 0.1, GY: -0.2, 4: 26, 5: 4, 6: -14, 7: 26, 8: 4, 9: -14, SL: 8},
	"order": {0: 33, 1: 32, 4: -18, 5: -4, 6: 10, 7: -18, 8: -4, 9: 10, 12: 0.105, 13: 0.105, 14: 0.034, 15: 0.030, UP: 0.024, DN: 0.048, 21: 0.9, 22: 0.1},
	"hum": {0: -27, 1: -27, 2: -30, 3: -30, 12: 0.128, 13: 0.126, 14: 0.060, 15: 0.058, LK: 0, 4: 26, 5: 12, 6: -2, 7: 26, 8: 12, 9: -2, SL: 8},
	"look_in": {0: 20, 1: 20, 12: 0.122, 13: 0.118, 14: 0.050, 15: 0.044, UP: 0.004, DN: 0.008, 21: 1.0, LK: -1, GX: 0.20, GY: -0.28, 4: 24, 5: 10, 6: -2, 7: 24, 8: 10, 9: -2, SL: 8},
	"wide": {0: 44, 1: 44, 2: -40, 3: -40, 11: -0.166, 12: 0.108, 13: 0.106, 14: 0.042, 15: 0.040, UP: 0.030, DN: 0.068, 21: 0.8, 22: 0.16, FP: 1.16, LK: 0.45, GX: 0.10, GY: -0.10, 4: 38, 5: 24, 6: 8, 7: 38, 8: 24, 9: 8, SL: 11},
	"sip": {0: 24, 1: 24, 10: 0.022, 11: -0.172, 12: 0.078, 13: 0.074, 14: 0.022, 15: 0.020, UP: 0.006, DN: 0.012, 20: 0.016, 21: 0.7, FW: 0.6, LK: -0.8, GX: 0.12, GY: -0.24, 4: 28, 5: 14, 6: 0, 7: 28, 8: 14, 9: 0, SL: 9},
	"gulp": {0: -28, 1: -28, 2: -30, 3: -30, 10: 0.022, 11: -0.172, 12: 0.076, 13: 0.072, 14: 0.026, 15: 0.024, UP: 0.005, DN: 0.012, 20: 0.018, 21: 0.5, FW: 1.0, LK: 0, 4: 30, 5: 16, 6: -2, 7: 30, 8: 16, 9: -2, SL: 9},
	"sated": {0: 13, 1: 13, 2: -34, 3: -34, 12: 0.110, 13: 0.106, 14: 0.040, 15: 0.032, FW: 1.0, 4: 18, 5: 8, 6: -4, 7: 18, 8: 8, 9: -4, SL: 8},
	"lick": {0: 24, 1: 22, 2: -34, 3: -34, 10: 0.020, 12: 0.120, 13: 0.100, 14: 0.050, 15: 0.030, UP: 0.010, DN: 0.022, 21: 0.6, 22: 1.0, 23: 1.0, FW: 0.7, 4: 14, 5: 12, 6: 4, 7: 20, 8: 6, 9: -4, SL: 7},
	"content": {0: 27, 1: 26, 2: -32, 3: -32, 12: 0.120, 13: 0.116, 14: 0.056, 15: 0.044, FW: 0.25, LK: 0, GX: 0.30, GY: 0.22, 4: 30, 5: 16, 6: 2, 7: 30, 8: 16, 9: 2, SL: 10},
	"hurt": {0: -12, 1: -12, 2: -16, 3: -16, 4: -16, 5: -10, 6: 2, 7: -16, 8: -10, 9: 2, 12: 0.110, 13: 0.110, 14: 0.010, 15: 0.010, UP: 0.018, DN: 0.034, 21: 1.0, LK: 0, SL: -4},
	"faint": {0: -27, 1: -26, 2: -32, 3: -32, 11: -0.168, 12: 0.074, 13: 0.074, 14: -0.006, 15: -0.006, UP: 0.012, DN: 0.034, 21: 0.4, LK: 0, 4: 28, 5: 6, 6: -12, 7: 28, 8: 6, 9: -12, SL: 7}}

static var _pose := {}; static var _face := {}
static func _row(base: Array, over: Dictionary) -> PackedFloat32Array:
	var r := PackedFloat32Array(base)
	for i: int in over: r[i] = over[i]
	return r
static func pose(name: String) -> PackedFloat32Array:
	if not _pose.has(name): _pose[name] = _row(HOVER, POSES[name])
	return _pose[name]
static func face(name: String) -> PackedFloat32Array:
	if not _face.has(name): _face[name] = _row(SMIRK, FACES[name])
	return _face[name]

# ---- her ways, as the films show them: [seconds from the start, the pose, the face], eased from one to the next ----
const GO := 3.0      # she is away with her spear (Bees.QUEEN's gather and wind)
const CHARGE := [[0.0, "hover", "smirk"], [0.40, "gather", "keen"], [0.85, "gather", "lit"], [1.30, "raise", "lit"], [1.54, "raise", "lit"], [1.66, "wheel", "lit"], [1.84, "across", "lit"], [1.96, "across", "lit"], [2.12, "sweep", "lit"], [2.28, "draw", "oh"], [2.38, "draw", "grin"],
	[2.47, "cry", "yell"], [2.76, "cry", "yell"], [2.94, "couch", "fierce"], [3.06, "dash", "fierce"], [9.0, "dash", "fierce"]]
const SPENT := [[0.0, "dash", "hurt"], [0.22, "spent", "spent"], [1.15, "spent", "spent"], [1.5, "hover", "keen"]]
const CALL := [[0.0, "hover", "smirk"], [0.40, "hold_out", "smirk"], [0.62, "hold_out", "keen"], [0.88, "let_out", "order"], [2.25, "let_out", "order"], [2.55, "hold_out", "smirk"], [2.70, "hold_out", "smirk"], [3.0, "hover", "smirk"]]
const HONEY := [[0.0, "hover", "smile"], [0.10, "hover", "hum"], [0.52, "catch", "hum"], [0.70, "see", "look_in"], [1.05, "see", "look_in"], [1.42, "lift", "look_in"], [1.60, "gasp", "wide"], [1.78, "gasp", "wide"], [2.05, "sip", "sip"], [2.32, "gulp", "gulp"], [3.36, "gulp", "gulp"],
	[3.68, "lower", "sated"], [3.88, "lower", "sated"], [4.06, "lower", "lick"], [4.36, "lower", "lick"], [4.56, "yum", "hum"], [4.92, "yum", "hum"], [5.16, "sigh", "content"], [5.42, "sigh", "content"], [5.75, "hover", "smile"]]
const TWIRL := Vector2(0.06, 0.60)   # (the honey begins with a turn right round)

# =====================================================================================================================
# one queen
# =====================================================================================================================
static func make(root: Node3D, e = null, crew_: Robots = null) -> Rig:
	ready_made(); var r := Rig.new(); _made += 1; r.rng.seed = 73009 + _made * 7919; r.e = e; r.crew = crew_
	r.body = Node3D.new(); r.body.name = "Queen"; root.add_child(r.body); var room := AABB(Vector3(-2.6, -2.2, -2.6), Vector3(5.2, 4.6, 5.2))   # (what the bones, the spear and the wings can reach)
	r.skin = ShaderMaterial.new(); r.skin.shader = shader("skin"); r.fur = ShaderMaterial.new(); r.fur.shader = shader("fur"); r.fur1 = ShaderMaterial.new(); r.fur1.shader = r.fur.shader
	for m: ShaderMaterial in [r.skin, r.fur, r.fur1]: m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("fur_tex", load("res://art/queen/fur.webp")); m.set_shader_parameter("eye_c", PackedVector3Array(eye_c)); m.set_shader_parameter("eye_b", eye_b)
	r.fur1.set_shader_parameter("layers", 1.0)
	r.mi = MeshInstance3D.new(); r.mi.name = "QueenBody"; r.mi.mesh = _skin[2]; r.mi.material_override = r.skin; r.mi.custom_aabb = room; r.mi.set_meta("body", true); r.body.add_child(r.mi)
	r.mm = MultiMesh.new(); r.mm.transform_format = MultiMesh.TRANSFORM_3D; r.mm.use_custom_data = true; r.mm.use_colors = true; r.mm.mesh = _fur[2]; r.mm.instance_count = FURL
	for i in FURL: r.mm.set_instance_transform(i, Transform3D.IDENTITY); r.mm.set_instance_color(i, Color.WHITE); r.mm.set_instance_custom_data(i, Color(i / 64.0, 0, 0, 0))
	r.hair = MultiMeshInstance3D.new(); r.hair.name = "QueenFur"; r.hair.multimesh = r.mm; r.hair.material_override = r.fur; r.hair.custom_aabb = room; r.hair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.body.add_child(r.hair)
	# her shadow is cast from the lightest meshes, moved by the same numbers (as DroneArt's)
	for i in 2:
		var q := MeshInstance3D.new(); q.name = "QueenShade%d" % i; q.mesh = [_skin[2], _fur[2]][i]; q.material_override = [r.skin, r.fur1][i]; q.custom_aabb = room; q.visible = false; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if Gfx.fplus else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.body.add_child(q); r.stand.push_back(q)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 4:
		var g := MeshInstance3D.new(); g.name = "Wing%d" % i; g.mesh = _wing[1][i]; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = shader("wing"); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); g.material_override = m; r.body.add_child(g); r.wings.push_back(g)
	r.setup(); return r

## the shaders and meshes made ready as the stage begins, not at the first sight of her (as DroneArt.warm); the rest of what her ways show: QueenFx.warm
static func warm(r: Rig) -> Array:
	var shade := 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); var what := []
	for i in 3: what.push_back([_skin[i], r.mi, r.mi.layers])
	for i in 2:
		what.push_back([[_skin[2], _fur[2]][i], r.stand[i], shade])
		for w in 4: what.push_back([_wing[i][w], r.wings[w], r.wings[w].layers])
	var l := RhinoArt.tiny(what)
	for i in 3: l.push_back(r.tiny_fur(i))   # (her fur is drawn in layers: its own way of drawing)
	if r.fx != null and r.e != null: r.fx.warm(r.e.pos)
	Snd.hum_ready(); return l

class Rig:
	var _ew: WeakRef = null   # (her Enemies.Foe holds her: a weak way back, so the two never keep each other alive, as DroneArt.Rig's)
	var e:
		get: return _ew.get_ref() if _ew != null else null
		set(v): _ew = weakref(v) if v != null else null
	var crew: Robots = null
	var body: Node3D; var mi: MeshInstance3D; var hair: MultiMeshInstance3D; var mm: MultiMesh; var skin: ShaderMaterial; var fur: ShaderMaterial; var fur1: ShaderMaterial; var wings: Array[MeshInstance3D] = []; var stand: Array[MeshInstance3D] = []
	var rng := RandomNumberGenerator.new()   # its own: how she looks never draws on the fights' numbers
	var lp := PackedVector3Array(); var g: Array[Transform3D] = []; var rows := PackedVector4Array(); var row := PackedFloat32Array(); var to := PackedFloat32Array(); var to_f := PackedFloat32Array()
	var cur := PackedFloat32Array(); var look := PackedFloat32Array(); var face_now := PackedFloat32Array(); var clock := 0.0; var lod := -1; var hairs := 0; var thin := 0.0; var hair_n := 0; var tick := 0; var phone := false; var flash_on := false; var hall := Vector4.ZERO

	func setup() -> void:
		rows.resize(NB * 3); clock = rng.randf() * 40.0
		for b in NB: g.push_back(Transform3D.IDENTITY); lp.push_back(QueenArt.rest[b] if QueenArt.parent[b] < 0 else QueenArt.rest[b] - QueenArt.rest[QueenArt.parent[b]])
		hold("hover", "calm"); _hall(true)
	## held just so (the studio's; and how she is first seen)
	func hold(p: String, f: String) -> void: cur = QueenArt.pose(p).duplicate(); look = QueenArt.face(f).duplicate(); row = cur.duplicate(); face_now = look.duplicate(); to = cur.duplicate(); to_f = look.duplicate(); put(); show_face()

	## which mesh, and how many layers of hair, for someone this far off (and at this quality: WEIGHT; a phone has one of its own)
	func near(d: float) -> void:
		var l := 0; var W: Array = QueenArt.weight(crew.en.gfx if crew != null and not phone else World.TOP)
		while l < 2 and d > float(LOD_R[l]) * float(W[1]) * (1.0 if l < lod else 1.06): l += 1   # (the finer one kept till she is 6% past the line: no going to and fro on it)
		l = maxi(l, 1 if phone else int(W[0]))
		if l != lod: lod = l; mi.mesh = QueenArt._skin[l]; mm.mesh = QueenArt._fur[l]; skin.set_shader_parameter("fine", 1.0 if l == 0 else 0.0); for i in 4: wings[i].mesh = QueenArt._wing[mini(l, 1)][i]
		var n := 0
		while d > float(LAYERS[n][0]) * (1.0 if n < hair_n else 1.06): n += 1
		hair_n = n; var h: int = LAYERS[n][1]; h = maxi(4, h / 2 if phone else ceili(h * float(W[2])))
		if float(W[3]) != thin: thin = W[3]; fur.set_shader_parameter("thin", thin)
		if h != hairs: hairs = h; mm.visible_instance_count = h; fur.set_shader_parameter("layers", float(h))
	func tiny_fur(i: int) -> Node3D:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.use_colors = true; m.mesh = QueenArt._fur[i]; m.instance_count = 2; var n := MultiMeshInstance3D.new(); n.multimesh = m; n.material_override = fur; n.layers = hair.layers; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3.ONE * -0.5, Vector3.ONE); n.scale = Vector3.ONE * 0.0001
		for j in 2: m.set_instance_transform(j, Transform3D.IDENTITY); m.set_instance_color(j, Color.WHITE); m.set_instance_custom_data(j, Color(0, 0, 0, 0))
		return n

	## what casts her shadow: the stand-ins while she casts at all (Enemies.cast_shadow), her own body never (as DroneArt.Rig.shade)
	func shade() -> void:
		if e == null: return
		var on: bool = e.casts == 1 and tick > 1
		for n: GeometryInstance3D in [mi, hair] + wings:
			if n.get_layer_mask_value(MoonShadow.CASTER): n.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := (1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)) if on else 0
		for n in stand:
			if n.layers != want: n.layers = want
			if n.visible != on: n.visible = on
	func glow(kind: String) -> void:
		var f := kind == "flash"
		if f != flash_on:
			flash_on = f
			for m: ShaderMaterial in [skin, fur]: m.set_shader_parameter("flash", 1.0 if f else 0.0)

	func aura(k: float) -> void:   # (the green of the honey's strength, 0..1)
		if k == aura_k: return
		aura_k = k
		for m: ShaderMaterial in [skin, fur, wings[0].material_override, wings[1].material_override, wings[2].material_override, wings[3].material_override]: m.set_shader_parameter("aura", k)
	var aura_k := 0.0

	## where she is in the ship, for what shines on her (DroneArt.HALL_GLSL), and the light from all round
	func _hall(first := false) -> void:
		var p: Vector3 = e.pos if e != null else Vector3(74, 6, -65); var h := Vector4(1.0, -65.0, 16.0, 0.0); var w := Vector2(20.0, 1.6)
		if p.x < 57.0: h = Vector4(1.0, -65.0, 5.97, 2.0) if p.z < -60.0 else Vector4(0.0, -41.75, 5.97, 2.0); w = Vector2(5.0, 1.0)
		if h == hall and not first: return
		hall = h
		for m: ShaderMaterial in [skin, wings[0].material_override, wings[1].material_override, wings[2].material_override, wings[3].material_override]: m.set_shader_parameter("hall", h); m.set_shader_parameter("hall_w", w)

	# ---- the bones ----
	func _bone(b: int, r: Basis, m := Vector3.ZERO) -> void:
		g[b] = g[QueenArt.parent[b]] * Transform3D(r, lp[b] + m)
	static func _x(d: float) -> Basis: return Basis(Vector3.RIGHT, deg_to_rad(d))
	static func _z(d: float) -> Basis: return Basis(Vector3(0, 0, 1), deg_to_rad(d))
	## the least turn that lays a on b
	static func _arc(a: Vector3, b: Vector3) -> Basis:
		var c := a.dot(b)
		if c > 0.99999: return Basis.IDENTITY
		if c < -0.99999: return Basis(Vector3.UP, PI)
		return Basis(a.cross(b).normalized(), acos(c))
	## an arm (0 her left, 1 her right): the wrist at h, the elbow out along pole, the hand turned so (all upright, as she stands). What
	## she holds runs along the hand's z, and the hand rolls about it as far as the wrist needs so that it never bends past WRIST (flat:
	## 1 when something stands on her palm: it does not roll)
	func _arm(i: int, h: Vector3, pole: Vector3, hand: Basis, curl: float, flat := 0.0) -> void:
		var o := ARM + i * A_N; var s := 1.0 if i == 0 else -1.0; var sh := g[TORSO] * lp[o]; var d := h - sh; var l := minf(d.length(), LONG * 1.985); var u := d.normalized(); var w := sh + u * l
		var p := (pole - u * pole.dot(u)).normalized(); var el := sh + u * (l * 0.5) + p * sqrt(maxf(LONG * LONG - l * l * 0.25, 0.0)); var ax := g[TORSO].basis * Vector3(s, 0, 0)
		var au := (el - sh).normalized(); var af := (w - el).normalized(); var ru := _arc(ax, au) * g[TORSO].basis; var rf := _arc(au, af) * ru
		var fl := af - hand.z * af.dot(hand.z)
		if fl.length() > 0.2: var a := hand.x * s; var off := a.signed_angle_to(fl.normalized(), hand.z); hand = Basis(hand.z, (off - clampf(off, -WRIST, WRIST)) * (1.0 - flat)) * hand
		var hx := hand.x * s; var over := hx.angle_to(af) - WRIST   # (and the hive's handle, being an arch, lets the fist lean on it)
		if over > 0.0 and GIVE[i] > 0.0 and flat < 1.0: hand = Basis(hx.cross(af).normalized(), minf(over, GIVE[i]) * (1.0 - flat)) * hand
		var tw := atan2(af.dot(rf.z.cross(hand.z)), rf.z.dot(hand.z) - af.dot(rf.z) * af.dot(hand.z)); ru = Basis(au, tw) * ru; rf = Basis(af, tw) * rf   # (the whole arm turned about itself with the hand, so the glove's cuff is never wrung)
		var half := Basis(ru.get_rotation_quaternion().slerp(rf.get_rotation_quaternion(), 0.5))
		g[o] = Transform3D(ru, sh); g[o + A_ELB] = Transform3D(half, el); g[o + A_FORE] = Transform3D(rf, el); var H := Transform3D(hand, w); g[o + A_HAND] = H; var k := clampf(curl, 0.0, 1.0); var sh_k := k * (1.0 - flat)
		for f in 3:   # (each finger's three joints bent and the finger a little longer the tighter it shuts, side by side)
			var q := o + A_FING + f * 3; var R := H.basis; var S := Basis(Vector3.UP, s * deg_to_rad(float(SPREAD[f]) * sh_k)); var at := H * lp[q]
			for j in 3:
				R = R * Basis(Vector3(0, 0, 1), -s * deg_to_rad(curl * float(GRIP[i][j]))); var a := lp[q + j + 1].normalized() if j < 2 else Basis(Vector3(0, 0, 1), -s * 0.35) * lp[q + 2].normalized()
				g[q + j] = Transform3D(R * S * _stretch(a, lerpf(1.0, REACH[i], sh_k)), at)
				if j < 2: at = g[q + j] * lp[q + j + 1]
		for j in 2:   # (the thumb, longer too as it reaches over her fingers)
			var a := _mir(THUMB[j], s); var r := Basis.IDENTITY.slerp(_arc(a, _mir(THUMB_ON[j], s)), sh_k); var at := H * lp[o + A_THUMB] if j == 0 else g[o + A_THUMB] * lp[o + A_THUMB + 1]; g[o + A_THUMB + j] = Transform3D(H.basis * r * _stretch(a, lerpf(1.0, 1.30, sh_k)), at)
	const WRIST := 0.60; const GIVE := [0.30, 0.0]; const GRIP := [[39.5, 65.8, 44.0], [37.2, 57.2, 40.0]]; const REACH := [1.10, 1.22]; const SPREAD := [4.5, 0.0, -5.0]   # (degrees more than at rest: her left shut on the hive's handle, her right on the shaft)
	const THUMB := [Vector3(0.58, -0.30, 0.76), Vector3(0.80, -0.38, 0.45)]; const THUMB_ON := [Vector3(0.06, -0.86, 0.50), Vector3(0.30, -0.72, -0.62)]   # (her left thumb's two halves at rest, and shut over her fingers)
	static func _mir(v: Vector3, s: float) -> Vector3: return Vector3(v.x * s, v.y, v.z).normalized()
	static func _stretch(a: Vector3, k: float) -> Basis: var q := a * (k - 1.0); return Basis(Vector3(1, 0, 0) + q * a.x, Vector3(0, 1, 0) + q * a.y, Vector3(0, 0, 1) + q * a.z)

	## every bone from the row of numbers
	func put() -> void:
		var c := row; var T := Transform3D(_x(c[PITCH]) * _z(c[LEAN]), Vector3.ZERO); g[TORSO] = T
		var hd := Basis(Vector3.UP, deg_to_rad(c[TURN])) * _x(c[NOD]) * _z(c[TILT])   # (her head turns in the upright frame, and her neck halfway)
		g[NECK] = Transform3D(Basis(T.basis.get_rotation_quaternion().slerp(hd.get_rotation_quaternion(), 0.45)), T * (lp[NECK] + Vector3(0, -0.045, 0))); g[HEAD] = Transform3D(hd, g[NECK] * lp[HEAD])
		_bone(BELT, _x(c[BEND]) * _z(sway.y * 0.4)); _bone(ABD1, _x(c[TAIL]) * _z(sway.y)); _bone(ABD2, _x(c[TAIL] * 0.9) * _z(sway.y * 0.8))
		if loose & 4 == 0: _bone(CROWN, Basis.IDENTITY)
		for i in 6: _bone(FEEL + i, _x(c[FEELS] * (1.0 if i % 3 > 0 else 0.6) + feel.x) * _z(feel.y * (1.0 if i % 3 > 0 else 0.6)))
		# her hands and what they hold: the spear stands in her right fist, the hive hangs from her left or stands on its palm
		var way := Vector3(c[SPX], c[SPY], c[SPZ]).normalized(); var rh := Vector3(c[RX], c[RY], c[RZ]); var out := rh - T * lp[ARM + A_N]; out = (out - way * way.dot(out)).normalized()
		_arm(1, rh, Vector3(-0.35, c[ELR], -0.3), Basis(-out, way.cross(-out), way), c[FISTR])   # (the fingers out along the arm, round the shaft; the thumb up it)
		var rw := g[ARM + A_N + A_HAND]
		if loose & 1 == 0: g[SPEAR] = Transform3D(Basis(out, way, out.cross(way)), rw * GRIP_R - way * c[SPG])
		var pk := clampf(c[PALM], 0.0, 1.0); var hb := Basis.from_euler(Vector3(deg_to_rad(c[HVX]) + swing.x * (1.0 - pk), deg_to_rad(c[HVY]), deg_to_rad(c[HVZ]) + swing.y * (1.0 - pk))); var bar := Basis(Vector3.UP, deg_to_rad(c[HVY])).x
		var hold_b := Basis(Vector3(0, -1, 0), Vector3(0, -1, 0).cross(bar), -bar)
		if pk > 0.0: var up := hb.y; var f := Vector3(0.30, 0, 0.95); f = (f - up * f.dot(up)).normalized(); hold_b = Basis(hold_b.get_rotation_quaternion().slerp(Basis(f, -up, f.cross(-up)).get_rotation_quaternion(), pk))
		_arm(0, Vector3(c[LX], c[LY], c[LZ]), Vector3(0.3, c[ELL], 0.1), hold_b, c[FISTL], pk); var lh := g[ARM + A_HAND]
		if loose & 2 == 0:
			var hung := lh * GRIP_L - hb * Vector3(0, 0.385, 0); g[HIVE] = Transform3D(hb, hung if pk <= 0.0 else hung.lerp(lh * PALM_AT + hb.y * 0.268, pk) + Vector3(0, 0.13 * sin(pk * PI), 0.05 * sin(pk * PI)))   # (tossed up a little from the one to the other)
		_bone(HLID, _x(-c[OPEN] * 100.0)); _bone(HANDLE, _x(-14.0 * minf(c[OPEN], 1.0)))
		_face_bones(); _rows(); _wings()
	const GRIP_R := Vector3(-0.128, -0.073, 0.0); const GRIP_L := Vector3(0.1333, -0.057, 0.0); const PALM_AT := Vector3(0.112, -0.052, 0.0)
	func _rows() -> void:
		for b in NB:
			var t := g[b]; var o := t.origin - t.basis * QueenArt.rest[b]; var B := t.basis; var k := b * 3
			rows[k] = Vector4(B.x.x, B.y.x, B.z.x, o.x); rows[k + 1] = Vector4(B.x.y, B.y.y, B.z.y, o.y); rows[k + 2] = Vector4(B.x.z, B.y.z, B.z.z, o.z)
		skin.set_shader_parameter("bones", rows); fur.set_shader_parameter("bones", rows)
		if stand[1].visible: fur1.set_shader_parameter("bones", rows)

	# ---- the face ----
	func _face_bones() -> void:
		var f := face_now
		for i in 2:
			var ax: Vector3 = QueenArt.eye_b[i].x; var sl := Basis(QueenArt.eye_b[i].z, deg_to_rad(-f[SL] if i == 0 else f[SL])); _bone(LID + i * 2, sl * Basis(ax, -deg_to_rad(f[FL + i]))); _bone(LID + i * 2 + 1, sl * Basis(ax, -deg_to_rad(f[FL + 2 + i])))
			for j in 3: _bone(BROW + i * 3 + j, Basis.IDENTITY, Vector3(0, f[FB + i * 3 + j] * 0.001, 0))
		var o := f[FT]; var l := f[FT + 1]; var jaw := f[DN] * (1.0 - clampf(o, 0.0, 1.0))   # (down with the jaw as the mouth opens, or out and round to the corner of her lips)
		_bone(TONGUE, Basis(Vector3.UP, deg_to_rad(l * 42.0)) * _x(-l * 20.0 - jaw * 160.0), Vector3(0.021 * l, 0.023 * l - 0.012 * o - jaw * 0.6, 0.085 * o - 0.05 - 0.003 * l - jaw * 0.35))
	func show_face() -> void:
		var f := face_now; fur.set_shader_parameter("open", Vector4(deg_to_rad(f[FL]), deg_to_rad(f[FL + 1]), deg_to_rad(f[FL + 2]), deg_to_rad(f[FL + 3]))); fur.set_shader_parameter("slant", deg_to_rad(f[SL])); var a := Vector4(f[FM], f[FM + 1], f[FM + 2], f[FM + 3]); var b := Vector4(f[FM + 4], f[FM + 5], f[FM + 6], f[FM + 7]); var c := Vector4(f[FM + 8], f[FM + 9], f[FM + 10], f[FM + 11])
		for m: ShaderMaterial in [skin, fur]: m.set_shader_parameter("m0", a); m.set_shader_parameter("m1", b); m.set_shader_parameter("m2", c)
		skin.set_shader_parameter("eyes", Vector4(f[FP], f[FG], deg_to_rad(f[FL]), deg_to_rad(f[FL + 1]))); skin.set_shader_parameter("wet", f[FW])
	func see(l: Vector2, r: Vector2) -> void: skin.set_shader_parameter("gaze", Vector4(l.x, l.y, r.x, r.y))
	## how far each eye turns to look at p (her own frame): about and up from straight ahead of it, no further than an eye goes
	func toward(p: Vector3) -> Array:
		var o := []
		for i in 2: var q := (g[HEAD].basis * QueenArt.eye_b[i]).inverse() * (p - g[LID + i * 2].origin); o.push_back(Vector2(clampf(atan2(q.x, maxf(q.z, 0.01)), -0.52, 0.52), clampf(atan2(q.y, Vector2(q.x, q.z).length()), -0.30, 0.34)))
		return o

	# ---- the wings ----
	const WING_AT := [Vector3(0.075, 0.17, -0.205), Vector3(-0.075, 0.17, -0.205), Vector3(0.070, 0.10, -0.215), Vector3(-0.070, 0.10, -0.215)]; const WING_UP := [10.0, 10.0, -27.0, -27.0]; const RISE := [24.0, 24.0, 19.0, 19.0]
	var beat := PackedFloat32Array([0, 0, 0, 0])
	func _wings() -> void:
		var up := clampf(1.0 - row[PITCH] / 53.0, 0.0, 1.15)   # (held higher the more upright she stands: they stay where they are in the air)
		for i in 4:
			var s := 1.0 if i % 2 == 0 else -1.0; var w := wings[i]; var sw := deg_to_rad(50.0 - 8.0 * up + row[SWEEP])
			# (along the wing: out, up by its own slope, swept back; beating about the body's own long axis)
			var b := Basis(Vector3(0, 0, 1), s * deg_to_rad(float(WING_UP[i]) + float(RISE[i]) * up)); b = Basis(Vector3.UP, s * (sw + beat[i])) * b
			w.transform = g[TORSO] * Transform3D(b, WING_AT[i])

	# =================================================================================================================
	# how she moves in the fight
	# =================================================================================================================
	var act := ""; var T := 0.0         # which of her ways she is at (Bees' own modes), and how long since it began
	var mood := -1.0                    # (a scene's own: 0 calm .. 1 her eyes on you, proud)
	var last := Vector3.INF; var vel := Vector3.ZERO; var acc := Vector3.ZERO; var shown := Vector3.INF   # how she goes (own axes: x her left, z her front)
	var lean := Vector2.ZERO; var lean_v := Vector2.ZERO; var tail := Vector2.ZERO; var tail_v := Vector2.ZERO; var swing := Vector2.ZERO; var swing_v := Vector2.ZERO; var feel := Vector2.ZERO; var feel_v := Vector2.ZERO; var sway := Vector2.ZERO   # the springs: her body, her abdomen, the hive on its handle, her feelers
	var turn := Vector2.ZERO; var gaze := [Vector2.ZERO, Vector2.ZERO]; var dart := Vector2.ZERO; var dart_t := 0.0; var blink := 0.0; var blink_t := 2.0; var ouch := 0.0; var beat_t := 0.0; var beat_k := 1.0
	var fx: QueenFx = null; var loose := 0   # (what has left her hands: 1 the spear, 2 the hive, 4 the crown)

	static func _spring(x: Vector2, v: Vector2, want: Vector2, w: float, z: float, h: float) -> Array:
		var n := ceili(h / 0.012)
		for i in n: v += ((want - x) * w * w - v * 2.0 * z * w) * (h / n); x += v * (h / n)
		return [x, v]

	## which of her ways she is at, and where in it (from the fight's own words: Bees.queen)
	func _doing() -> Array:
		var k: Dictionary = e.k
		match str(k.get("mode", "move")):
			"wind": return ["charge", float(k.t) + float(Bees.QUEEN.gather)]
			"go": return ["charge", GO + float(k.t)]
			"rest": return ["spent", float(k.t)]
			"call": return ["call", float(k.t)]
			"honey": return ["honey", float(k.t)]
		return ["", 0.0]
	func _keyed(K: Array, t: float) -> void:
		var i := 0
		while i < K.size() - 2 and t >= float(K[i + 1][0]): i += 1
		var k := clampf((t - float(K[i][0])) / maxf(float(K[i + 1][0]) - float(K[i][0]), 0.001), 0.0, 1.0); k = k * k * (3.0 - 2.0 * k)
		var a := QueenArt.pose(K[i][1]); var b := QueenArt.pose(K[i + 1][1]); var c := QueenArt.face(K[i][2]); var d := QueenArt.face(K[i + 1][2])
		for n in NP: to[n] = lerpf(a[n], b[n], k)
		for n in NF: to_f[n] = lerpf(c[n], d[n], k)
	func _mix(p: String, f: String, k: float) -> void:   # (what she is going to, some of the way to another pose and face)
		if k <= 0.0: return
		var a := QueenArt.pose(p); var b := QueenArt.face(f)
		for n in NP: to[n] = lerpf(to[n], a[n], k)
		for n in NF: to_f[n] = lerpf(to_f[n], b[n], k)

	## each frame she is drawn (Enemies.update; in the scenes, Cutscene)
	func sync(dt: float, cam: Transform3D) -> void:
		if e == null: return
		tick += 1; clock += dt; shade(); var h := clampf(dt, 0.0, 0.1); var p: Vector3 = e.pos; var yaw: float = e.yaw; var c := cos(yaw); var s := sin(yaw); near(cam.origin.distance_to(p) * (crew.near if crew != null else 1.0))
		if tick % 24 == 1: _hall()
		var d := (p - last) / maxf(dt, 0.001) if last.is_finite() else Vector3.ZERO
		if d.length_squared() > 1600.0: d = Vector3.ZERO; shown = p   # (moved in one go)
		last = p; var v := vel; vel = vel.lerp(Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c), 1.0 - exp(-h * 8.0)); if h > 0.0: acc = acc.lerp((vel - v) / h, 1.0 - exp(-h * 10.0))
		var q := _doing(); var new: bool = q[0] != act; act = q[0]; T = q[1]
		# what she is going to
		var free := 1.0; var rate := 9.0
		match act:
			"charge": _keyed(CHARGE, T); rate = 26.0; free = 0.15 if T > 1.5 else 0.5
			"spent": _keyed(SPENT, T); rate = 14.0; free = 0.4
			"call": _keyed(CALL, T); rate = 20.0; free = 0.5
			"honey": _keyed(HONEY, T); rate = 22.0; free = 0.35
			_:
				var calm: bool = not e.alert and mood < 0.0; _keyed(HOVER_K, 0.0)
				if calm: _mix("calm", "calm", 1.0)
				elif e.hp < e.max_hp * 0.35: _mix("hover", "keen", 0.7)
				if mood >= 0.0: _mix("calm", "calm", 1.0 - mood); _mix("proud", "keen", clampf(mood * 1.4 - 0.2, 0.0, 1.0)); to_f[FG] = 0.55 * clampf(mood * 2.0 - 1.0, 0.0, 1.0)
				to[RY] += sin(clock * 1.7) * 0.018; to[RX] += sin(clock * 1.1 + 1.0) * 0.012; to[LY] += sin(clock * 1.5 + 2.0) * 0.016; to[LZ] += clampf(vel.z * 0.012, -0.05, 0.08); to[FEELS] += sin(clock * 0.9) * 5.0
		if new and act != "" and T < 0.3 and act != "spent": rate = 14.0
		var k := 1.0 - exp(-h * rate)
		for n in NP: cur[n] += (to[n] - cur[n]) * k
		k = 1.0 - exp(-h * (rate if act != "" else 12.0))
		for n in NF: look[n] += (to_f[n] - look[n]) * k
		_springs(h, free); _turns(h, cam); _beats(h); _small(h)
		# where she is drawn: a little behind the trembling of the wind-up, bobbing; turned right round as the honey begins
		shown = shown.lerp(p, 1.0 - exp(-h * (60.0 if act == "charge" and T > GO else 22.0))) if shown.is_finite() else p
		var off := (shown - p).limit_length(0.25); body.position = Vector3(off.x * c - off.z * s, off.y, off.x * s + off.z * c) / float(e.scale) + Vector3(sin(clock * 1.3) * 0.012, sin(clock * 2.7) * 0.022, sin(clock * 1.9 + 1.0) * 0.010) * (1.0 if act == "" else 0.5)
		var tw := smoothstep(TWIRL.x, TWIRL.y, T) * TAU if act == "honey" else 0.0; var dy := 0.0
		if act == "charge" and T > GO - 0.35: var w: Vector3 = (e.k.dash.at - p).normalized() if T < GO else e.k.dash.v; dy = -asin(clampf(w.y, -0.9, 0.9)) * smoothstep(GO - 0.35, GO, T)   # (her spear along the way she goes)
		pit = lerpf(pit, dy, 1.0 - exp(-h * 14.0)); body.rotation = Vector3(pit, tw, 0.0)
		put(); show_face(); _balls()
		if fx != null: fx.step(dt, self)
	const HOVER_K := [[0.0, "hover", "smirk"], [1.0, "hover", "smirk"]]
	var pit := 0.0

	## leaning into the way she goes, her abdomen, the hive and her feelers after her
	func _springs(h: float, free: float) -> void:
		if h <= 0.0: return
		var q := _spring(lean, lean_v, Vector2(clampf(vel.z * 4.6, -13.0, 24.0) + sin(clock * 1.9) * 1.3, clampf(-vel.x * 3.6, -16.0, 16.0) + sin(clock * 1.3) * 1.2) * free, 7.0, 0.55, h); lean = q[0]; lean_v = q[1]
		q = _spring(tail, tail_v, Vector2(clampf(vel.z * 2.6 + acc.z * 0.5 - vel.y * 1.5, -16.0, 20.0) * free - lean.x * 0.35 + sin(clock * 2.7 + 0.8) * 2.0, clampf(vel.x * 3.0 + acc.x * 0.4, -16.0, 16.0) - lean.y * 0.5), 6.0, 0.38, h); tail = q[0]; tail_v = q[1]; sway = Vector2(0.0, tail.y * 0.55)
		q = _spring(swing, swing_v, Vector2(clampf(vel.z * 0.055 + acc.z * 0.028, -0.9, 1.05), clampf(-vel.x * 0.05 - acc.x * 0.026, -0.8, 0.8)), 6.4, 0.16, h); swing = q[0]; swing_v = q[1]
		q = _spring(feel, feel_v, Vector2(clampf(-vel.z * 2.2 - acc.z * 0.6, -22.0, 16.0), clampf(vel.x * 2.0 + acc.x * 0.5, -14.0, 14.0)), 11.0, 0.24, h); feel = q[0]; feel_v = q[1]

	## her head and her eyes on you; now and then a glance aside, a blink
	func _turns(h: float, cam: Transform3D) -> void:
		var eye: Vector3 = body.global_transform.affine_inverse() * (e.eyes(cam.origin) as Vector3); var hd := g[HEAD] * (SKULL - QueenArt.rest[HEAD]); var q := eye - hd; var lk := maxf(look[LK], 0.0); var into := maxf(-look[LK], 0.0)
		var want := Vector2(clampf(rad_to_deg(atan2(q.x, q.z)) * 0.85, -58.0, 58.0), clampf(-rad_to_deg(atan2(q.y, Vector2(q.x, q.z).length())) * 0.75, -26.0, 34.0))
		if act == "honey" and T < TWIRL.y + 0.1: want = Vector2.ZERO
		if mood < 0.0 and not e.alert: want = Vector2(sin(clock * 0.5) * 34.0, 4.0 + sin(clock * 0.37) * 6.0)
		turn = turn.lerp(want, 1.0 - exp(-h * (9.0 if e.alert or mood >= 0.0 else 2.0)))
		for n in NP: row[n] = cur[n]
		row[TURN] = cur[TURN] * (1.0 - lk) + (cur[TURN] * 0.3 + turn.x) * lk; row[NOD] = cur[NOD] + turn.y * lk; row[TILT] = cur[TILT] + lean.y * 0.25 + 3.0 * sin(clock * 0.7) * lk
		row[PITCH] = cur[PITCH] + lean.x; row[LEAN] = cur[LEAN] + lean.y; row[TAIL] = cur[TAIL] + tail.x; row[SWEEP] = cur[SWEEP] + clampf(vel.z * 2.0, -8.0, 10.0)
		dart_t -= h
		if dart_t <= 0.0: dart_t = rng.randf_range(0.5, 1.9); dart = Vector2(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.03, 0.03)) * (1.0 if rng.randf() < 0.8 else 2.6)
		var to_you := toward(eye) if mood >= 0.0 or e.alert else [Vector2(turn.x * 0.006, -0.05), Vector2(turn.x * 0.006, -0.05)]; var g_k := 1.0 - exp(-h * 26.0); var own := toward(g[HEAD] * (SKULL - QueenArt.rest[HEAD] + Vector3(sin(look[GX]) * cos(look[GY]), sin(look[GY]), cos(look[GX]) * cos(look[GY])) * 1.4)); var pot := toward(g[HIVE] * Vector3(0, 0.16, 0.02)) if into > 0.0 else own
		for i in 2: gaze[i] = (gaze[i] as Vector2).lerp((own[i] as Vector2).lerp(to_you[i], lk).lerp(pot[i], into) + dart, g_k)
		see(gaze[0], gaze[1]); blink_t -= h
		if blink_t <= 0.0: blink_t = rng.randf_range(1.8, 4.8) if rng.randf() < 0.85 else 0.24; blink = 1.0
		blink = maxf(0.0, blink - h / 0.17); ouch = maxf(0.0, ouch - h / 0.30); var b := sin(blink * PI) if look[FG] < 0.3 else 0.0
		for n in NF: face_now[n] = look[n]
		if ouch > 0.0 and act != "honey": var o := QueenArt.face("hurt"); var u := minf(1.0, ouch * 2.0) * 0.9; for n in FG: face_now[n] = lerpf(look[n], o[n], u)
		if b > 0.0: for i in 2: face_now[FL + i] = lerpf(face_now[FL + i], face_now[FL + 2 + i] + 2.0, b)

	## her wings: two pairs, the lower a little behind the upper, their tips after them, harder as she climbs or charges
	func _beats(h: float) -> void:
		var hard := 1.0
		match act:
			"charge": hard = 1.45 if T > GO else 1.0 + 0.25 * smoothstep(0.8, 2.4, T)
			"spent": hard = 0.75
			"honey": hard = 0.8
			"": hard = 0.85 + clampf(vel.length() * 0.05 + vel.y * 0.08, 0.0, 0.4) if e.alert else 0.75
		beat_k = lerpf(beat_k, hard, 1.0 - exp(-h * 6.0)); beat_t = fmod(beat_t + h * 13.0 * beat_k * TAU, TAU * 64.0); var am := 0.40 * lerpf(1.0, 0.7, clampf(beat_k - 1.0, 0.0, 1.0))
		for i in 4:
			var ph := beat_t - (0.75 if i > 1 else 0.0); beat[i] = sin(ph) * am * (1.0 if i < 2 else 0.8); var sp := cos(ph); var m: ShaderMaterial = wings[i].material_override
			m.set_shader_parameter("bend", Vector4(-sp * 0.10, -sin(ph) * 0.05, 0, 0)); m.set_shader_parameter("ghost", 0.34 * absf(sp))

	## what is too small for a key: how she trembles with what she gathers, swallows, hums, wobbles when it is spent
	func _small(_h: float) -> void:
		match act:
			"charge":
				if T < GO: var u := smoothstep(0.7, 2.3, T) * (1.0 - smoothstep(2.46, 2.6, T)); row[PITCH] += sin(clock * 83.0) * 0.8 * u; row[LEAN] += sin(clock * 71.0 + 1.0) * 0.8 * u; row[RY] += sin(clock * 97.0) * 0.004 * u; row[LY] += sin(clock * 89.0 + 2.0) * 0.004 * u; row[NOD] += sin(clock * 67.0) * 0.5 * u; feel.x += sin(clock * 61.0) * 1.2 * u
				else: row[LEAN] += sin(clock * 9.0) * 2.0; row[TAIL] += sin(clock * 21.0) * 2.0; row[SPX] += sin(clock * 47.0) * 0.004; row[SPY] += sin(clock * 53.0) * 0.004
			"spent": var u := 1.0 - smoothstep(0.8, 1.4, T); row[TILT] += sin(T * 7.0) * 9.0 * u; row[LEAN] += sin(T * 5.2) * 6.0 * u
			"honey":
				if T > 2.2 and T < 3.4: var u := smoothstep(2.2, 2.4, T) * (1.0 - smoothstep(3.25, 3.4, T)); var w := maxf(0.0, sin((T - 2.30) * TAU / GULP)); row[NOD] -= 4.5 * w * u; row[HVZ] += 4.0 * w * u; row[LY] += 0.012 * w * u; row[PITCH] -= 1.5 * w * u; face_now[DN] += 0.007 * w * u; face_now[20] += 0.006 * w * u
				elif T > 4.45 and T < 5.1: var u := sin(clampf((T - 4.45) / 0.65, 0.0, 1.0) * PI); row[TILT] += sin(T * 11.0) * 4.0 * u; row[LEAN] += sin(T * 11.0) * 3.0 * u; row[RY] += 0.03 * u
	const GULP := 0.34   # (from one swallow to the next)

	## the balls a shot meets go with her head and her abdomen as she leans (their sizes as they always were)
	const ABD := Vector3(0.0, -0.86, 0.0)
	func _balls() -> void:
		var P: Array = e.parts
		if P.size() < 3 or how != "": return
		var B := body.basis; P[0].o = body.position + B * (g[HEAD] * (SKULL - QueenArt.rest[HEAD])); P[1].o = body.position; P[2].o = body.position + B * (g[ABD1] * (ABD - QueenArt.rest[ABD1]))

	## a shot struck her: she rocks with it, her eyes shut on it. Gives back where on her it was (as the others')
	func hit(at: Vector3, dir, weak: bool, dmg: float, _fx) -> Vector3:
		var k := clampf(dmg / 60.0, 0.35, 2.2); ouch = 1.0; var w: Vector3 = dir if dir != null else Vector3.ZERO; var c := cos(e.yaw); var s := sin(e.yaw); var l := Vector3(w.x * c - w.z * s, w.y, w.x * s + w.z * c); var high := 1.0 if at.y > e.pos.y else -1.0
		lean_v += Vector2(l.z * 46.0 * high, -l.x * 40.0 * high) * k; tail_v += Vector2(-l.z * 60.0, l.x * 40.0) * k * (0.4 if high > 0.0 else 1.0); swing_v += Vector2(l.z, -l.x) * 1.6 * k; feel_v += Vector2(rng.randf_range(-90, 90), rng.randf_range(-60, 60)) * (2.0 if weak else 1.0)
		return at
	func fired() -> void: pass
	## what is heard of her as she flies (Robots._hum): the sound, how loud, how high. Her wings, in step with how fast they beat; away
	## with her spear the fire she flies on, which dies down as she is stopped; nothing once she is shot down
	func voice() -> Array:
		if how != "": return []
		if act == "charge" and T >= GO: return ["queen_jet", 1.6, 0.95 + 0.08 * minf(T - GO, 1.0)]
		if act == "spent" and T < 0.35: return ["queen_jet", 1.6 * (1.0 - T / 0.35), 0.98 - 0.8 * T]
		return ["queen_wings", (0.75 * (1.0 - smoothstep(GO - 0.12, GO, T)) if act == "charge" else (0.65 if act == "honey" else 1.1)), beat_k]   # (under her music as she does what it is for)
	func where() -> Vector3: return e.pos

	## a point of hers (a bone's own frame, by where it lies at rest) out in the world; the spearhead; the hive's mouth and the way out of it; her lips
	func out_at(b: int, p := Vector3.ZERO) -> Vector3: return body.global_transform * (g[b] * p)
	func spear_at(y: float) -> Vector3: return body.global_transform * (g[SPEAR] * Vector3(0, y, 0))
	func hole() -> Array: var t := body.global_transform * g[HIVE]; return [t * Vector3(0, 0.20, 0), t.basis.y.normalized()]
	func lips_out() -> Vector3: return body.global_transform * (g[HEAD] * (SKULL - QueenArt.rest[HEAD] + Vector3(look[FM], look[FM + 1], 0.325 + look[20])))

	# =================================================================================================================
	# how she falls: shot down, her wings stop; she goes over with the shot and tumbles to the floor, and her spear, her hive and
	# her crown fall each by itself
	# =================================================================================================================
	var how := ""; var fell_t := 0.0; var floor_hit := 0
	class Piece:
		var p := Vector3.ZERO; var b := Basis.IDENTITY; var v := Vector3.ZERO; var w := Vector3.ZERO; var pts: Array = []; var last := PackedVector3Array(); var reach := 1.0; var k2 := 0.1; var still := 0.0; var hits := 0; var snd := ""; var round_ := false   # (pts: balls of it, [where, how big]; last: where they were)
	var pieces: Array = []   # herself, the spear, the hive, the crown

	func die(_weak: bool, dir) -> bool:
		if crew != null: DroneArt.spend(crew.fx)
		if fx != null: fx.stop()
		how = "down"; fell_t = 0.0; act = ""; glow(""); var push: Vector3 = (dir as Vector3) if dir != null else Vector3.ZERO; push.y = 0.0; var sc: float = e.scale; var B := body.global_transform; var R := B.basis.orthonormalized(); var c := cos(e.yaw); var s := sin(e.yaw); var v := Vector3(vel.x * c + vel.z * s, vel.y, -vel.x * s + vel.z * c).limit_length(6.0)
		loose = 7; pieces.clear()
		var her := Piece.new(); her.p = B.origin; her.b = R; her.v = v * 0.6 + push * 2.6 + Vector3(0, 2.3, 0); her.w = Vector3.UP.cross(push).normalized() * 2.6 + Vector3(0, rng.randf_range(-1.4, 1.4), 0) if push.length() > 0.1 else R.x * -2.4; her.k2 = 0.22 * sc * sc; her.reach = 1.45 * sc; her.snd = "queen_down"
		her.pts = [[Vector3.ZERO, 0.32], [Vector3.ZERO, 0.23], [Vector3.ZERO, 0.36], [Vector3.ZERO, 0.24], [Vector3.ZERO, 0.075], [Vector3.ZERO, 0.075]]; pieces.push_back(her); _lies()
		for i in 3:
			var t := B * g[[SPEAR, HIVE, CROWN][i]]; var q := Piece.new(); q.p = t.origin; q.b = t.basis.orthonormalized(); q.snd = ["queen_spear", "queen_pot", "queen_crown"][i]; q.v = v * 0.5 + push * [1.2, 1.6, 2.4][i] + Vector3(rng.randf_range(-0.8, 0.8), [2.4, 1.8, 4.2][i], rng.randf_range(-0.8, 0.8)) + R.x * [-1.5, 1.6, 0.0][i]; q.w = Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized() * [3.0, 4.0, 9.0][i]; q.k2 = [0.36, 0.030, 0.020][i] * sc * sc; q.reach = [1.2, 0.42, 0.28][i] * sc; q.round_ = i > 0
			q.pts = [[[Vector3(0.09, 0.80, 0), 0.02], [Vector3(-0.09, 0.80, 0), 0.02]] + range(8).map(func(j: int) -> Array: return [Vector3(0, lerpf(-0.92, 1.15, j / 7.0), 0), 0.03]), [[Vector3(0, 0.0, 0), 0.235], [Vector3(0, 0.12, 0), 0.19], [Vector3(0, -0.14, 0), 0.19], [Vector3(0, 0.36, 0), 0.03]], [[Vector3(0.17, 0, 0), 0.02], [Vector3(-0.17, 0, 0), 0.02], [Vector3(0, 0, 0.17), 0.02], [Vector3(0, 0, -0.17), 0.02], [Vector3(0.12, 0.20, 0.1), 0.03], [Vector3(-0.12, 0.20, -0.1), 0.03]]][i]; pieces.push_back(q)
		Snd.play("queen_fall", 1.0, e.pos, true)
		if fx != null: fx.fell(self)
		return true
	## each frame once she is down (Enemies.update_dying)
	func fall(dt: float, cam: Transform3D) -> void:
		if how == "": return
		tick += 1; clock += dt; fell_t += dt; shade(); near(cam.origin.distance_to(pieces[0].p)); var h := clampf(dt, 0.0, 0.06); var sc: float = e.scale; var n := ceili(h / 0.012)
		_lies()
		for q: Piece in pieces:
			if q.still > 0.35: continue
			var by := _by(q, h)
			for i in n: _drop(q, h / n, sc, by)
		var end := clampf((float(e.dead_t) - 4.0) / 0.7, 0.0, 1.0); end = end * end * (3.0 - 2.0 * end)   # (at the last she is gone in a glitter)
		e.g.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sc), pieces[0].p); var hs := maxf(0.001, 1.0 - end); body.transform = Transform3D(pieces[0].b.scaled(Vector3.ONE * hs), Vector3.ZERO); var inv := body.global_transform.affine_inverse()
		for i in 3: var q: Piece = pieces[i + 1]; g[[SPEAR, HIVE, CROWN][i]] = inv * Transform3D(q.b.scaled(Vector3.ONE * sc * hs), q.p)
		var L := QueenArt.pose("limp"); var F := QueenArt.face("faint" if fell_t > 0.35 else "hurt"); var k := 1.0 - exp(-h * 7.0); var fl := clampf(her_speed() * 0.10, 0.0, 1.0)
		for j in NP: cur[j] += (L[j] - cur[j]) * k; row[j] = cur[j]
		for j in NF: look[j] += (F[j] - look[j]) * (1.0 - exp(-h * 14.0)); face_now[j] = look[j]
		row[RY] += sin(clock * 9.0) * 0.12 * fl; row[LY] += sin(clock * 8.0 + 1.0) * 0.12 * fl; row[TAIL] += sin(clock * 7.0) * 8.0 * fl; row[NOD] += sin(clock * 6.0 + 2.0) * 8.0 * fl; lean *= exp(-h * 5.0); swing = Vector2.ZERO; feel = feel.lerp(Vector2(sin(clock * 11.0) * 12.0 * fl, 0.0), 1.0 - exp(-h * 9.0))
		beat_k *= exp(-h * 3.4); beat_t += h * 13.0 * beat_k * TAU
		for i in 4: beat[i] = lerpf(0.45, sin(beat_t - (0.75 if i > 1 else 0.0)) * 0.4, clampf(beat_k, 0.0, 1.0)); var m: ShaderMaterial = wings[i].material_override; m.set_shader_parameter("ghost", 0.2 * beat_k); m.set_shader_parameter("bend", Vector4.ZERO)
		see(Vector2.ZERO, Vector2.ZERO); put(); show_face()
		if fx != null: fx.step(dt, self)
	func her_speed() -> float: return (pieces[0] as Piece).v.length()
	## what of her meets the floor, where her limbs have it now: her head, her chest, the two halves of her abdomen, her hands
	func _lies() -> void:
		var P: Array = (pieces[0] as Piece).pts; P[0][0] = g[HEAD] * (SKULL - QueenArt.rest[HEAD]); P[1][0] = g[TORSO].origin; P[2][0] = g[ABD1] * (Vector3(0, -0.72, 0) - QueenArt.rest[ABD1]); P[3][0] = g[ABD2] * (Vector3(0, -1.0, 0) - QueenArt.rest[ABD2]); P[4][0] = g[ARM + A_HAND] * Vector3(0.06, 0, 0); P[5][0] = g[ARM + A_N + A_HAND] * Vector3(-0.06, 0, 0)
	## the boxes one of them can come to in the next h seconds
	func _by(q: Piece, h: float) -> Array:
		var r := Vector3.ONE * (q.reach + q.v.length() * h + 0.2); var a := q.p - r; var b := q.p + r; var l := []
		for o in Phys.query_near(a.x, a.z, b.x, b.z):
			if o.minx < b.x and o.maxx > a.x and o.minz < b.z and o.maxz > a.z and o.miny < b.y and o.maxy > a.y: l.push_back([Vector3(o.minx, o.miny, o.minz), Vector3(o.maxx, o.maxy, o.maxz)])
		return l
	## one of them falling, h seconds on: each ball of it against each box and the floor, put out of it the shortest way (a top, a side, an edge), the blow
	## turning the whole about where it struck: so it rolls, tips over, or comes to lie across a step
	func _drop(q: Piece, h: float, sc: float, by: Array) -> void:
		q.v.y -= 9.8 * h; q.v *= exp(-0.15 * h); q.p += q.v * h; var l := q.w.length(); var on := 0
		if l > 1e-4: q.b = (Basis(q.w / l, l * h) * q.b).orthonormalized()
		if q.last.size() != q.pts.size(): q.last.resize(q.pts.size()); for i in q.pts.size(): q.last[i] = q.p + q.b * (q.pts[i][0] as Vector3) * sc
		for i in q.pts.size():
			var r := q.b * (q.pts[i][0] as Vector3) * sc; var big := float(q.pts[i][1]) * sc; var was := q.last[i]; var held := false
			for j in by.size() + 1:
				var at := q.p + r; var n := Vector3.UP; var deep := 0.0
				if j == by.size(): deep = big - at.y + Phys.floor_y(at.x, at.z)
				else:
					var lo: Vector3 = by[j][0]; var hi: Vector3 = by[j][1]; var out := at - at.clamp(lo, hi); var o2 := out.length_squared()
					if o2 >= (big + 0.015) * (big + 0.015): continue
					if o2 > 1e-8: n = out.normalized(); deep = big - sqrt(o2)
					elif was.y >= hi.y - 0.03 or (was == was.clamp(lo, hi) and hi.y - at.y < 0.5): deep = big + hi.y - at.y   # (its middle in it: out the way it came)
					else:
						var ways := [[at.x - lo.x, Vector3.LEFT], [hi.x - at.x, Vector3.RIGHT], [at.z - lo.z, Vector3.FORWARD], [hi.z - at.z, Vector3.BACK]]; ways.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); n = ways[0][1]; deep = big + float(ways[0][0])
				held = held or (n.y > 0.5 and deep > -0.015)   # (as good as on it)
				if deep <= 0.0: continue
				q.p += n * minf(deep, 0.05); var rc := r - n * big; var vc := q.v + q.w.cross(rc); var vn := vc.dot(n)
				if vn >= 0.0: continue
				var x := rc.cross(n); var hit := -(1.28 if vn < -0.8 else 1.0) * vn / (1.0 + x.length_squared() / q.k2); q.v += n * hit; q.w += x * (hit / q.k2)
				if vn < -1.6 and q.hits < 4: q.hits += 1; Snd.play(q.snd, clampf(-vn / 6.0, 0.15, 1.0) * (1.0 if q.hits == 1 else 0.6), q.p, true); if fx != null: fx.thump(q.p + rc, -vn, q == pieces[0])
				var t := vc - n * vn; var tl := t.length()
				if tl > 1e-3: t /= tl; var m := rc.cross(t); var f := minf(0.45 * hit, tl / (1.0 + m.length_squared() / q.k2)); q.v -= t * f; q.w -= m * (f / q.k2)
			q.last[i] = q.p + r; on += 1 if held else 0
		if on > 0: q.v.x *= exp(-2.2 * h); q.v.z *= exp(-2.2 * h); q.w *= exp(-(3.4 if on > 1 or q.round_ else 0.4) * h)   # (on one end only, she and her spear topple over as they would)
		q.still = q.still + h if on > (0 if q.round_ else 1) and q.v.length() < 0.25 and q.w.length() < 0.5 else 0.0
