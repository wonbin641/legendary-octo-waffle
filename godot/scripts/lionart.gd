class_name LionArt
extends RefCounted
## Stage 3's lion (3, 3-1, 3-2), sculpted (1.103.0, the owner's: "스테이지3의 사자이다. 최고화질3d 모델링으로 만들어. 동영상은 사자가
## 스킬인 포효를 쓰는 순간이다.", with five photographs and a film): a grown male, its shape and its coat taken from the photographs
## (the side, the front, the back, above, underneath), its mane some seven thousand tufts of hair laid like tiles the way the
## photographs' hair lies, each in the photograph's own colours (tools/lion makes the meshes and the four pictures in art/lion).
## Two skinned meshes a lion, the body and its hair, by distance one of three; 52 bones posed here every frame and given to both
## shaders in a uniform, as the zebra's (ZebraArt). One without a mane is a lioness: the same body, lighter built.
## How it moves: its feet stand where they stand, each print kept in the world until that foot lifts, in the order and time of its
## speed: a cat's walk, a trot, and a gallop that bends its whole back. On top of that what it is at: stalking, leaping, biting,
## a blow of its paw, on its elbows before another's roar, and its own roar in the time of the owner's film: the mouth opens and
## the eyes close, the head goes up and round to its left, widest at two seconds and a half, and shut again at three.
## All of it only shows: where it goes and how fast stay with Animals, and nothing here draws on the fights' random numbers.
## (One thing follows the picture: the ball the bullets meet for its head goes with the head.)

# ---- the bones: where each joint is at rest, in the lion's own frame (+z its front, +x its left), each after its parent ----
const NB := 52
const PELVIS := 0; const LOIN := 1; const BACK := 2; const CHEST := 3; const NECK1 := 4; const NECK2 := 5; const HEAD := 6; const JAW := 7; const TONG := 8   # (the tongue's two: 8, 9)
const TAIL := 10; const BELLY := 17   # (the tail's seven: 10 to 16)
const EAR := 18; const LIDU := 19; const LIDL := 20; const LIP := 21; const SCAP := 22; const HUM := 23; const ELB := 24; const FORE := 25; const WRI := 26; const PAW := 27; const TOE := 28
const THIGH := 29; const STIF := 30; const SHANK := 31; const HOCK := 32; const META := 33; const HTOE := 34   # (these seventeen the left's...)
const RIGHT := 17   # (...and the right's seventeen on)
const PARENT := [-1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 0, 10, 11, 12, 13, 14, 15, 1, 6, 6, 6, 6, 3, 22, 23, 23, 25, 25, 27, 0, 29, 29, 31, 31, 33, 6, 6, 6, 6, 3, 39, 40, 40, 42, 42, 44, 0, 46, 46, 48, 48, 50]
const REST := [Vector3(0, 1.07, -0.4), Vector3(0, 1.1, -0.15), Vector3(0, 1.08, 0.09), Vector3(0, 1.04, 0.32), Vector3(0, 1.01, 0.57), Vector3(0, 1.165, 0.715),
	Vector3(0, 1.3, 0.835), Vector3(0, 1.222, 0.958), Vector3(0, 1.108, 1.045), Vector3(0, 1.108, 1.14), Vector3(0, 1.0335, -0.5583), Vector3(0, 0.9151, -0.6214),
	Vector3(0, 0.769, -0.6598), Vector3(0, 0.6352, -0.6998), Vector3(0, 0.5414, -0.7798), Vector3(0, 0.4706, -0.8843), Vector3(0, 0.4491, -0.9812), Vector3(0, 0.68, 0.02),
	Vector3(0.135, 1.394, 0.93), Vector3(0.0922, 1.3408, 1.0878), Vector3(0.0922, 1.3408, 1.0878), Vector3(0.072, 1.2, 1.15), Vector3(0.1, 1.17, 0.3), Vector3(0.138, 0.84, 0.515),
	Vector3(0.148, 0.605, 0.4), Vector3(0.148, 0.605, 0.4), Vector3(0.14, 0.215, 0.478), Vector3(0.14, 0.215, 0.478), Vector3(0.142, 0.062, 0.572),
	Vector3(0.108, 0.995, -0.43), Vector3(0.155, 0.69, -0.345), Vector3(0.155, 0.69, -0.345), Vector3(0.138, 0.34, -0.588), Vector3(0.138, 0.34, -0.588), Vector3(0.14, 0.058, -0.528),
	Vector3(-0.135, 1.394, 0.93), Vector3(-0.0922, 1.3408, 1.0878), Vector3(-0.0922, 1.3408, 1.0878), Vector3(-0.072, 1.2, 1.15), Vector3(-0.1, 1.17, 0.3), Vector3(-0.138, 0.84, 0.515),
	Vector3(-0.148, 0.605, 0.4), Vector3(-0.148, 0.605, 0.4), Vector3(-0.14, 0.215, 0.478), Vector3(-0.14, 0.215, 0.478), Vector3(-0.142, 0.062, 0.572),
	Vector3(-0.108, 0.995, -0.43), Vector3(-0.155, 0.69, -0.345), Vector3(-0.155, 0.69, -0.345), Vector3(-0.138, 0.34, -0.588), Vector3(-0.138, 0.34, -0.588), Vector3(-0.14, 0.058, -0.528)]
## the lids' axis (from the eye's outer corner to its inner one, about the eyeball's middle): turned about it the upper lid comes down over the eye, the lower one a little up
const LID_AX := Vector3(0.7285, 0.1697, -0.6637)
const LID_SHUT := [1.40, -0.25]
const SHUT := -4.6                        # (degrees: the jaw was carved a little open; this closes it)
const MIDDLE := Vector3(0, 0.98, -0.02)   # what the whole trunk turns about
const SKULL := Vector3(0, 1.3, 1.05)      # the middle of the head (the bullets' ball)
const CHIN := Vector3(0, 1.08, 1.2); const MANE_AT := Vector3(0, 0.02, 0.0)
const OFF := 0.04                         # its middle lies this far before the fight's: its nose where the bite begins, its head in the head's ball
const NEAR_R := 8.0; const MID_R := 26.0   # (m, times its size: its finest mesh, then the middle one. Past eight its locks are finer than the picture is)

# ---- its paces: at each speed (m/s) how far a foot goes over the ground while it is down, the share of the stride it is
# down, and when in the stride each foot lands: the left and right fore, the left and right hind. The walk goes round (the left
# hind, the left fore, the right hind, the right fore); the trot on two legs at a time; the gallop hind, hind, fore, fore, with
# nothing on the ground twice in a stride: stretched out, and gathered up ----
const PACE := [
	[0.0, 0.42, 0.74, 0.25, 0.75, 0.0, 0.50],
	[0.5, 0.52, 0.70, 0.25, 0.75, 0.0, 0.50],
	[1.3, 0.70, 0.63, 0.25, 0.75, 0.0, 0.50],
	[2.2, 0.74, 0.53, 0.33, 0.83, 0.0, 0.50],
	[3.4, 0.76, 0.43, 0.46, 0.96, 0.0, 0.50],
	[4.5, 0.80, 0.37, 0.50, 1.00, 0.0, 0.50],
	[5.6, 0.85, 0.285, 0.53, 1.34, 0.0, 0.81],
	[9.0, 0.88, 0.240, 0.54, 1.38, 0.0, 0.84],
	[12.5, 0.90, 0.195, 0.55, 1.40, 0.0, 0.85],
	[16.0, 0.92, 0.165, 0.55, 1.40, 0.0, 0.85]]
const BALL := [0.062, 0.058]                                       # how high the ball of a foot stands (fore, hind)
const SWING_H := [[0.085, 0.15, 0.23], [0.06, 0.11, 0.19]]         # how high it goes in the air: walking, trotting, galloping (fore, hind)
const FLICK := [[1.15, 1.55, 2.05], [0.75, 1.05, 1.5]]             # how far the foot is folded back then (radians off how it stands)
const HEEL := [[0.55, 0.85], [0.7, 1.05]]                          # how far it is up over its toes as it leaves the ground: walking, galloping
const GLIDE := 0.08                                                # (m) how far the shoulder blade glides after a foot reaching out

# ---- what it is at: the trunk's nod and roll (degrees), up and forward (m), the loin, the back, the chest, the neck's two joints,
# the head, the jaw (degrees; + nose down, the jaw open), the tongue, the tail up (0..1), its tip curled, the ears back (-1 pricked .. 1),
# the lids shut, the lips drawn up, down on its elbows (0..1) ----
const NOD := 0; const ROLL := 1; const UP := 2; const ON := 3; const P_LOIN := 4; const P_BACK := 5; const P_CHEST := 6; const P_N1 := 7; const P_N2 := 8; const P_HEAD := 9; const P_JAW := 10; const P_TONG := 11
const P_TAIL := 12; const P_TIP := 13; const P_EAR := 14; const P_LID := 15; const P_LIP := 16; const KNEEL := 17; const NP := 18
const POSES := {
	"stand": [0, 0, 0, 0, 0, 0, 0, 2, 2, -3, 0, 0, 0.0, 0.0, -0.15, 0.0, 0, 0],
	"doze": [0.5, 0, -0.012, 0, 0, 0, 0, 9, 6, -5, 5, 0, 0.0, 0.0, 0.3, 0.5, 0, 0],
	"alert": [-0.5, 0, 0.004, 0, 0, 0, -1, -7, -4, 6, 0, 0, 0.1, 0.2, -1.0, -0.12, 0, 0],
	"walk": [0, 0, -0.03, 0, 0, 0, 0, 10, 5, -10, 0, 0, 0.05, 0.1, -0.1, 0.05, 0, 0],
	"trot": [0, 0, -0.045, 0, 0, 0, 0, 8, 4, -9, 3, 0, 0.3, 0.2, 0.1, 0.0, 0, 0],
	"run": [0, 0, -0.065, 0, 0, 0, 0, 14, 8, -20, 8, 0, 0.75, 0.3, 0.55, 0.1, 0.2, 0],
	"stalk": [1, 0, -0.12, 0, 0, 0, 2, 22, 10, -27, 0, 0, 0.0, 0.6, -0.8, 0.0, 0, 0],
	"snarl": [0.5, 0, -0.03, 0, 0, 0, 0, 6, 4, -13, 22, 0, 0.2, 0.8, 0.9, 0.3, 1, 0],
	"gape": [-2.5, 0, -0.03, -0.06, 0, 0, -2, -6, -6, -20, 38, 5, 0.3, 0.6, 1.0, 0.35, 1, 0],
	"snap": [3, 0, -0.05, 0.2, 0, 0, 3, 16, 8, -4, 4, 0, 0.3, 0.6, 1.0, 0.6, 1, 0],
	"leap": [-7, 0, 0, 0, -4, -4, -5, 11, 5, -9, 36, 5, 0.8, 0.1, 0.9, 0.2, 1, 0],
	"flinch": [-1.5, 0, -0.05, -0.03, 3, 2, 0, -6, -4, 8, 12, 0, 0.3, 0.5, 0.9, 0.6, 0.8, 0],
	"kneel": [22, 0, -0.25, -0.02, 0, 0, 2, 12, 6, -10, 0, 0, 0.1, 0.1, 0.7, 0.4, 0, 1]}
## its roar, in the time of the owner's film (whose first second, before the lips part, is left out): when (s), and over its pose the
## neck's two joints, the head and the jaw (degrees), how far round to its left (of 60 degrees), the lids, the lips, the chest (degrees), up (m), the tongue (degrees), the ears
const ROAR := [
	[0.00, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0.0, 0, 0.0],
	[0.14, -2, -2, -2, 5, 0.0, 0.1, 0.25, 0, 0.0, 0, 0.2],
	[0.50, -4, -4, -8, 26, 0.05, 0.85, 0.75, -1, 0.0, 2, 0.7],
	[0.90, -5, -5, -14, 45, 0.1, 1.0, 1.0, -2, 0.0, 6, 1.0],
	[1.50, -8, -9, -20, 47, 0.3, 1.0, 1.0, -3, 0.01, 7, 1.0],
	[2.00, -14, -13, -24, 50, 0.85, 1.0, 1.0, -5, 0.015, 9, 1.0],
	[2.40, -15, -14, -24, 50, 1.0, 1.0, 1.0, -5, 0.015, 9, 1.0],
	[2.62, -14, -13, -20, 38, 1.0, 1.0, 0.7, -4, 0.01, 4, 0.8],
	[2.95, -9, -8, -10, 3, 0.9, 1.0, 0.1, -2, 0.0, 0, 0.4],
	[3.50, 0, 0, 0, 0, 0.3, 0.0, 0.0, 0, 0.0, 0, 0.0]]
const ROAR_T := 3.5
## springs (each a push that settles): the trunk's nod, roll, up, on and turn; the head's nod and turn; the belly; the ears; the tail's side and lift; the mane's: aside, up, on
const SK := [120.0, 110.0, 210.0, 120.0, 110.0, 170.0, 140.0, 300.0, 210.0, 30.0, 40.0, 95.0, 120.0, 95.0]
const SD := [12.0, 10.5, 15.0, 13.0, 12.0, 13.0, 11.0, 10.0, 10.0, 3.0, 4.4, 7.0, 8.0, 7.0]
const S_NOD := 0; const S_ROLL := 1; const S_UP := 2; const S_ON := 3; const S_TURN := 4; const S_HEAD := 5; const S_HYAW := 6; const S_BELLY := 7; const S_EAR := 8; const S_TAIL := 9; const S_LIFT := 10; const S_MX := 11; const S_MY := 12; const S_MZ := 13

## its flesh, for a shot's line to meet (Animals' balls are the fight's; this only says where on the hide the wound shows and the
## blood leaves it): the bone, the two ends at rest and how thick
const FLESH := [[PELVIS, Vector3(0, 0.98, -0.52), Vector3(0, 1.0, -0.3), 0.18], [LOIN, Vector3(0, 0.95, -0.22), Vector3(0, 0.93, 0.0), 0.2], [BACK, Vector3(0, 0.92, 0.05), Vector3(0, 0.91, 0.25), 0.22], [CHEST, Vector3(0, 0.92, 0.3), Vector3(0, 0.94, 0.54), 0.23],
	[NECK1, Vector3(0, 1.02, 0.58), Vector3(0, 1.14, 0.7), 0.17], [NECK2, Vector3(0, 1.18, 0.74), Vector3(0, 1.27, 0.86), 0.15], [HEAD, Vector3(0, 1.32, 0.98), Vector3(0, 1.22, 1.17), 0.105],
	[HUM, Vector3(0.14, 0.86, 0.5), Vector3(0.148, 0.62, 0.41), 0.085], [FORE, Vector3(0.147, 0.58, 0.41), Vector3(0.141, 0.25, 0.47), 0.055], [PAW, Vector3(0.14, 0.2, 0.48), Vector3(0.142, 0.07, 0.56), 0.045],
	[THIGH, Vector3(0.115, 0.95, -0.44), Vector3(0.15, 0.71, -0.36), 0.125], [SHANK, Vector3(0.15, 0.66, -0.37), Vector3(0.139, 0.37, -0.57), 0.06], [META, Vector3(0.138, 0.32, -0.587), Vector3(0.14, 0.08, -0.535), 0.035]]

## the points of its trunk that meet the ground first as it rolls over: a bone and where on its left
const RIBS := [[CHEST, Vector3(0.19, 0.63, 0.58)], [CHEST, Vector3(0.14, 0.65, 0.6)], [HUM, Vector3(0.21, 0.63, 0.53)], [HUM, Vector3(0.22, 0.77, 0.53)], [HUM, Vector3(0.23, 0.77, 0.39)], [BACK, Vector3(0.2, 0.78, 0.15)], [PELVIS, Vector3(0.17, 0.85, -0.45)]]

static var _meshes: Array = []; static var _hair := {}
static var _shader: Shader = null; static var _fur: Shader = null; static var _ground: Shader = null; static var _patch: PlaneMesh = null
static var _made := 0
static var _lp := PackedVector3Array()        # each joint from its parent's, at rest
static var _pose := {}                        # POSES in radians
static var _step_at := 0.0                    # when a paw was last heard
static var _hum_at := 0.0                     # ...and one at rest

## the three meshes of the body, near to far; and of the hair: a male's (mane) or a lioness's (tuft: the ears', the chin's and the tail's)
static func meshes() -> Array:
	if _meshes.is_empty():
		for i in 3: _meshes.push_back(load("res://art/lion/lion_%d.res" % i))
	return _meshes
static func hairs(mane: bool) -> Array:
	var k := "mane" if mane else "tuft"
	if not _hair.has(k): _hair[k] = [0, 1, 2].map(func(i: int): return load("res://art/lion/%s_%d.res" % [k, i]))
	return _hair[k]

static func _ready_made() -> void:
	if not _lp.is_empty(): return
	for b in NB: _lp.push_back(REST[b] if PARENT[b] < 0 else (REST[b] as Vector3) - (REST[PARENT[b]] as Vector3))
	for k: String in POSES: _pose[k] = _rad(POSES[k])
static func _rad(q: Array) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(NP)
	for i in NP: o[i] = deg_to_rad(float(q[i])) if i in [NOD, ROLL, P_LOIN, P_BACK, P_CHEST, P_N1, P_N2, P_HEAD, P_JAW, P_TONG] else float(q[i])
	return o

# =====================================================================================================================
# the shaders
# =====================================================================================================================
static func shader() -> Shader:
	if _shader == null: _shader = Shader.new(); _shader.code = BODY_SHADER % [ZebraArt.SKIN_GLSL.replace("bones[144]", "bones[156]"), Gfx.ALBEDO_GLSL, Blood.WOUND_GLSL]
	return _shader
static func fur() -> Shader:
	if _fur == null: _fur = Shader.new(); _fur.code = HAIR_SHADER % [ZebraArt.SKIN_GLSL.replace("bones[144]", "bones[156]"), Gfx.ALBEDO_GLSL, JAW, HEAD]
	return _fur

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
stencil_mode write, compare_always, 5;   // (MoonShadow.FUR: it takes the stage's shadows, not the occlusion)
uniform sampler2D coat_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // the coat, from the photographs, their light taken out; in its corners the eye, the mouth, the teeth, the claws
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the hide leans (r, g), and the shade between its limbs (b)
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform vec3 seed = vec3(0.0);     // (its own dust)
uniform float dust = 0.3;
uniform float breath = 0.0;        // its ribs, out (m)
uniform float flash = 0.0;         // a hit's warm glow
varying vec3 rp;
varying vec3 rn;
%s
%s
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() {
	rp = VERTEX; rn = NORMAL;
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	vec3 p = VERTEX; vec3 n = NORMAL; vec3 t = TANGENT;
	if (COLOR.r < 0.1) p += n * (breath * smoothstep(0.5, 0.72, p.y) * smoothstep(1.2, 1.0, p.y) * smoothstep(-0.36, -0.05, p.z) * smoothstep(0.5, 0.2, p.z));
	skin(CUSTOM0, CUSTOM1, p, n, t);
	VERTEX = p; NORMAL = n; TANGENT = t; BINORMAL = cross(n, t) * bw;
	if (COLOR.r > 0.5 && COLOR.r < 0.7 && -2.0 * MODELVIEW_MATRIX[3].z > 0.007 * PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y) VERTEX = vec3(0.0, 0.8, 0.3);   // (its whiskers, 4 mm: not where they are half a pixel and only scattered dots of them would be left)
}
void fragment() {
	vec3 base = lin(texture(coat_tex, UV, -0.4).rgb); float rough = 0.8; float spec = 0.3; float shade = 1.0; vec3 emis = vec3(0.0); float kind = COLOR.r;
	if (kind < 0.3) {   // the hide; the lids
		vec3 k = texture(bump_tex, UV).rgb; float fz = COLOR.g;
		if (kind < 0.1) { vec2 s = k.rg * 2.0 - 1.0; s /= sqrt(max(1.0 - dot(s, s), 0.06)); NORMAL = normalize(NORMAL - TANGENT * s.x - BINORMAL * s.y); shade = k.b; }
		vec4 nz = texture(noise_tex, vec2(rp.z + rp.x * 0.6, rp.y - rp.x * 0.45) * 0.5 + seed.xy); float fine = texture(noise_tex, vec2(rp.z * 1.4 + rp.x * 3.0, rp.y * 9.0 - rp.z * 2.0) * 2.4).r - 0.5;
		base *= tint * (1.0 + 0.16 * fine * fz);
		float d = (smoothstep(0.6, 0.03, rp.y + (nz.g - 0.5) * 0.4) * 0.5 + smoothstep(0.5, 0.8, nz.b) * 0.25) * dust;   // the ground's dust: up its legs, and where it has rolled
		base = mix(base, vec3(0.34, 0.24, 0.145) * (0.55 + 0.5 * dot(base, vec3(0.3, 0.59, 0.11))), d * fz);
		base *= 0.6 + 0.4 * shade; float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		base *= 1.0 + 0.45 * rim * rim * fz;   // (seen along it, the short hair stands in the light)
		rough = mix(0.45, 0.82, fz); spec = mix(0.45, 0.24, fz); BACKLIGHT = base * 0.12 * fz;
		wounds(rp, rn, fine * 2.0, nz, base, rough, spec);
	} else if (kind < 0.5) { rough = 0.3; spec = 0.5; base *= 0.95; }   // wet: the mouth, the tongue, the nose
	else if (kind < 0.7) { base *= 1.2; rough = 0.6; BACKLIGHT = base * 0.4; }   // the whiskers
	else if (kind < 0.9) { rough = 0.38; spec = 0.45; }   // the teeth, the claws
	else {   // the eyes: the picture's iris, the wet over it
		rough = 0.05; spec = 0.6;
		vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz; vec3 rf = reflect(-VIEW, NORMAL);
		emis = vec3(0.5, 0.6, 0.72) * (0.03 + 0.5 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0)) * smoothstep(0.25, 0.8, dot(rf, up));   // (the light above it, in the wet)
	}
	emis += vec3(0.319, 0.1, 0.033) * flash;
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec; AO = shade; AO_LIGHT_AFFECT = 0.35; EMISSION = albedo_of(emis);
}
"""

## its hair: each tuft wears the photograph (UV) and is cut out by a picture of strands (UV2: red how far it covers, green how light each
## strand is); left of that picture the solid mass under the tufts. A corner's colour: how light its tuft, how far from the roots
## (dark down there), how far along the hair (what moves)
const HAIR_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, alpha_to_coverage;
stencil_mode write, compare_always, 5;
uniform sampler2D mane_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D strands_tex : filter_linear_mipmap, repeat_disable;
uniform vec3 tint = vec3(1.0);
uniform float dark = 0.0;          // a darker mane
uniform vec4 sway = vec4(0.0);     // what has moved it: aside, up, on (m); the clock
uniform vec4 stir = vec4(0.0);     // the air in it: aside, back (m), how quick; a shiver (m)
uniform float flash = 0.0;
varying vec3 rp;
varying vec3 inj;   // where it is to the lower jaw, as that lies at rest; and to the head
varying vec2 inh;
%s
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec3 from(int b, vec3 p) { vec4 a = bones[b * 3]; vec4 c = bones[b * 3 + 1]; vec4 d = bones[b * 3 + 2]; return a.xyz * (p.x - a.w) + c.xyz * (p.y - c.w) + d.xyz * (p.z - d.w); }
float lips(float x, float z) { return 1.1205 + 0.033 * (1.0 - smoothstep(0.004, 0.07, abs(x))) * smoothstep(1.195, 1.27, z) + 0.0065 * (1.0 - smoothstep(1.11, 1.16, z)); }   // (the line the lips shut on: tools/lion/body.py lipy)
void vertex() {
	rp = VERTEX; vec3 p = VERTEX; vec3 n = NORMAL; vec3 t = vec3(1.0, 0.0, 0.0); float h = COLOR.b * COLOR.b;
	float w = sway.w * stir.z;
	p += (sway.xyz + vec3(stir.x * sin(w + p.z * 6.0 + p.y * 3.0) + 0.4 * stir.x * sin(w * 2.3 + p.z * 17.0), 0.3 * stir.x * sin(w * 1.4 + p.x * 9.0), -stir.y * (0.8 + 0.4 * sin(w * 1.7 + p.y * 8.0)))
		+ stir.w * vec3(sin(sway.w * 71.0 + p.y * 40.0), sin(sway.w * 83.0 + p.z * 37.0), 0.0)) * h;
	skin(CUSTOM0, CUSTOM1, p, n, t);
	VERTEX = p; NORMAL = n; inj = from(%d, p); inh = from(%d, p).yz;
}
void fragment() {
	float in_ = 1.0 - smoothstep(1.17, 1.2, inj.z);   // (behind the front teeth the mouth is deeper than its lips: down to the tongue's root and up to the palate)
	if (inj.z > 0.93 && abs(inj.x) < 0.064 && inj.y > lips(inj.x, inj.z) + 0.004 - 0.036 * in_ && inh.x < lips(inj.x, inh.y) - 0.004 + 0.03 * in_) discard;   // (none of the throat's hair in the open mouth)
	float L = 0.35; float solid = 1.0; float cover = 1.0; float cut = 0.42;
	if (UV2.x >= 0.0) {
		vec2 k = texture(strands_tex, UV2).rg; vec2 q = UV2 * vec2(1024.0, 512.0); float lv = log2(max(max(length(dFdx(q)), length(dFdy(q))), 1e-4));
		solid = 0.0; L = k.g; cover = k.r; cut = mix(0.42, 0.34, clamp(lv * 0.4, 0.0, 1.0));   // (further off the picture's smaller copies thin the strands out: a little more of what is left counts)
	}
	ALPHA = cover; ALPHA_SCISSOR_THRESHOLD = cut * 0.5; ALPHA_ANTIALIASING_EDGE = cut * 0.5; ALPHA_TEXTURE_COORDINATE = UV2 * vec2(1024.0, 512.0);   // (a strand's edge covers part of a pixel: the smoothing of edges shows that part)
	vec3 base = lin(texture(mane_tex, UV, -0.4).rgb) * tint; float back = smoothstep(0.75, 0.1, rp.z);
	base *= mix(1.0, 0.45, dark * back) * (0.55 + 0.90 * L) * (0.7 + 0.6 * COLOR.r) * (0.72 + 0.28 * clamp(COLOR.g * 2.2, 0.0, 1.0)); base += vec3(0.016, 0.0118, 0.0088) * (0.3 + 1.4 * L);   // (even its blackest hair has a sheen)
	if (!FRONT_FACING) NORMAL = -NORMAL;   // (a tuft has the light of the mass it lies on, on both its sides)
	if (solid < 0.5) {   // (each strand is turned a little along its own way: the light breaks up along the hair instead of lying on it as on a cloth)
		vec3 way = dFdx(VERTEX) * dFdy(UV2.x) - dFdy(VERTEX) * dFdx(UV2.x); float l = length(way); if (l > 1e-9) NORMAL = normalize(NORMAL + way / l * (L - 0.5) * 0.4);
	}
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); base *= 1.0 + 0.3 * rim * rim;
	ALBEDO = albedo_of(base); ROUGHNESS = 0.6; SPECULAR = 0.22; BACKLIGHT = base * 0.35 * (1.0 - solid); AO = 0.55 + 0.45 * clamp(COLOR.g * 2.2, 0.0, 1.0); AO_LIGHT_AFFECT = 0.2;
	EMISSION = albedo_of(vec3(0.319, 0.1, 0.033) * flash);
}
"""

# =====================================================================================================================
# one lion
# =====================================================================================================================
## the body for a lion just built (Animals.build). mane: a male; lab: it stands on a clean floor (3, 3-2), not on the savanna's dust
static func make(e, parent: Node3D, fx_, lab: bool, mane: bool) -> Rig:
	_ready_made()
	if fx_ != null: fx_.dust_ready()
	var r := Rig.new(); r.e = e; r.fx = fx_; r.lab = lab; r.mane = mane; _made += 1; r.rng.seed = 61007 + _made * 7919
	var rg := r.rng; r.size = (rg.randf_range(1.0, 1.05) if e.type == "lionM" else rg.randf_range(0.95, 1.0)) if mane else rg.randf_range(0.88, 0.93)
	r.hull = Node3D.new(); r.hull.name = "Lion"; r.hull.position = Vector3(0, 0, OFF); r.hull.scale = Vector3.ONE * r.size; parent.add_child(r.hull)
	var room := AABB(Vector3(-2.2, -1.0, -2.2), Vector3(4.4, 3.6, 4.6))   # (what the bones can reach, lying on its side too)
	var tone := rg.randf_range(0.8, 0.92) if lab else rg.randf_range(0.93, 1.06); var warm_ := rg.randf_range(-0.03, 0.04); var hue := Vector3(tone * (1.0 + warm_), tone, tone * (1.0 - warm_ * 1.5))   # (each a little paler or redder; the laboratory's lamps are bright)
	r.mat = ShaderMaterial.new(); r.mat.shader = shader(); r.hmat = ShaderMaterial.new(); r.hmat.shader = fur()
	r.mat.set_shader_parameter("coat_tex", load("res://art/lion/lion_coat.webp")); r.mat.set_shader_parameter("bump_tex", load("res://art/lion/lion_bump.webp")); r.mat.set_shader_parameter("noise_tex", RaceArt.noise_tex()); r.mat.set_shader_parameter("tint", hue)
	r.mat.set_shader_parameter("seed", Vector3(rg.randf() * 10.0, rg.randf() * 10.0, rg.randf() * 10.0)); r.mat.set_shader_parameter("dust", rg.randf_range(0.0, 0.1) if lab else rg.randf_range(0.2, 0.7))
	r.hmat.set_shader_parameter("mane_tex", load("res://art/lion/lion_mane.webp")); r.hmat.set_shader_parameter("strands_tex", load("res://art/lion/lion_strands.webp")); r.hmat.set_shader_parameter("tint", hue); r.hmat.set_shader_parameter("dark", rg.randf_range(0.0, 0.7))
	r.mi = _part("LionBody", meshes()[2], r.mat, room, r.hull); r.mi.set_meta("body", true); r.hair = _part("LionHair", hairs(mane)[2], r.hmat, room, r.hull)
	# its shadow is cast from the coarser meshes, posed by the same bones (as the rhino's)
	r.stand = _part("LionShade", meshes()[2], r.mat, room, r.hull); r.stand2 = _part("LionHairShade", hairs(mane)[2], r.hmat, room, r.hull); r.stand.visible = false; r.stand2.visible = false
	for q: MeshInstance3D in [r.mi, r.hair]: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if Gfx.fplus else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for q: MeshInstance3D in [r.stand, r.stand2]: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if Gfx.fplus else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _ground == null:
		_ground = Shader.new(); _ground.code = RhinoArt.GROUND_SHADER.replace("0.52 + 0.3 * at[0].w, 1.3", "0.4 + 0.3 * at[0].w, 0.95").replace("vec2(0.2, 0.235)", "vec2(0.115, 0.15)"); _patch = PlaneMesh.new(); _patch.size = Vector2(3.4, 5.4)
	r.under = _part("LionGround", _patch, null, AABB(), r.hull); r.under.position = Vector3(0, 0.02, 0); r.under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.umat = ShaderMaterial.new(); r.umat.shader = _ground; r.umat.render_priority = -1; r.under.material_override = r.umat; r.under.visible = false
	r.setup(); r.mi.tree_exiting.connect(r.gone)
	return r
static func _part(n: String, m: Mesh, mt: Material, room: AABB, on: Node3D) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.name = n; o.mesh = m; o.material_override = mt; on.add_child(o)
	if room.has_volume(): o.custom_aabb = room
	return o

## each thing a lion is drawn with, too small to see, for a stage's first frames (Game's start, Fx.unseen, as RhinoArt.warm)
static func warm(r: Rig) -> Array:
	var shade := 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); var seen: int = r.mi.layers; var what := []
	for i in 3: what.append_array([[meshes()[i], r.mi, seen], [hairs(r.mane)[i], r.hair, seen]])
	for i in [1, 2]: what.append_array([[meshes()[i], r.stand, shade], [hairs(r.mane)[2], r.stand2, shade]])
	what.push_back([_patch, r.under, seen])
	if r.phone: what = what.filter(func(q: Array) -> bool: return q[0] != meshes()[0] and q[0] != hairs(r.mane)[0] and q[1] != r.stand and q[1] != r.stand2)   # (a phone draws neither the finest nor a shadow)
	return RhinoArt.tiny(what)

class Rig:
	var e = null   # (its Enemies.Foe)
	var fx = null; var lab := false; var mane := true; var size := 1.0
	var hull: Node3D; var mi: MeshInstance3D; var hair: MeshInstance3D; var mat: ShaderMaterial; var hmat: ShaderMaterial; var stand: MeshInstance3D = null; var stand2: MeshInstance3D = null   # (stand: what casts its shadow)
	var under: MeshInstance3D = null; var umat: ShaderMaterial = null; var spots := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])   # (the shade on the ground)
	var rng := RandomNumberGenerator.new()   # its own: how it looks never draws on the fights' numbers
	var lod := -1; var tick := 0; var shift := 0; var acc := 0.0; var clock := 0.0; var fresh := true   # (shift: not everyone further off is worked out in the same frame, 1.105.0)
	var phone := false   # (drawn on a phone: Enemies.phone)
	# the bones
	var lp := LionArt._lp   # (each joint from its parent's, at rest)
	var rot := PackedVector3Array(); var mov := PackedVector3Array(); var g: Array[Transform3D] = []; var rows := PackedVector4Array()
	# how it goes
	var last := Vector3.ZERO; var last_yaw := 0.0; var pace := 0.0; var fwd := 0.0; var push := 0.0; var turn := 0.0; var ph := 0.0
	var print_at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var print_yaw := PackedFloat32Array([0, 0, 0, 0]); var down := PackedFloat32Array([0, 0, 0, 0])   # (each foot's print, and how long it has stood, of a stride)
	var air := PackedFloat32Array([0, 0, 0, 0]); var air0 := PackedFloat32Array([1, 1, 1, 1]); var from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var from_l := PackedFloat32Array([0, 0, 0, 0])   # (what is left of its swing, of a stride; where it left the ground, and how far up over its toes)
	var foot: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var gap := PackedFloat32Array([0, 0, 0, 0])   # (the ball of each foot; how far its leg is short of it)
	var lean := PackedFloat32Array([0, 0, 0, 0]); var tip := PackedFloat32Array([0, 0, 0, 0]); var splay := PackedFloat32Array([0, 0, 0, 0])   # (how far the foot is tipped from how it stands, + up over its toes or folded back; its toes; in the air)
	var stance := PackedFloat32Array([0, 0, 0, 0]); var stance_t := 0.0   # (standing: each foot a little before or behind its place)
	# what it is at
	var cur := PackedFloat32Array(); var mode := "stand"; var was_bs := ""; var was_st := ""; var idle := ""; var idle_t := 0.0; var was_angry := false; var was_wind := 0.0; var snarl := 0.0; var snarl_t := 0.0
	var roar := -1.0; var act := PackedFloat32Array(); var act_k := 0.0   # its roar: how long it has gone on; and what it adds (a row of ROAR but its time)
	var call_t := -1.0; var ca := 0.0; var roars := 0; var draw := 0.0; var roar_side := 1.0; var loud := 0.0; var gape := 0.0; var yawn := -1.0; var next_yawn := 20.0   # (the side its head goes round to; how loud it is just now; how far its mouth is open)
	var swat := -1.0; var swat_leg := 0; var swatted := false; var leapt := 0.0; var aloft := 0.0; var floor_y := 0.0   # a blow of its paw; a leap (and the ground it left)
	var look := 0.0; var nod_to := 0.0; var gaze := 0.0; var gaze_t := 0.0; var blink := -1.0; var next_blink := 1.0; var ear := PackedFloat32Array([0, 0]); var ear_to := PackedFloat32Array([0, 0]); var ear_t := 0.0
	var swish := 0.0; var swish_side := 1.0; var next_swish := 2.0; var twitch := 0.0; var next_twitch := 1.0; var wind := 0.0; var lungs := 0.0; var toss := 0.0; var next_toss := 9.0; var lash := 0.0; var lash_at := 0.0
	var sx := PackedFloat32Array(); var sv := PackedFloat32Array(); var mane_was := Vector3.ZERO; var mane_v := Vector3.ZERO; var mane_t := 0.0
	# its wounds
	var wound := Blood.Wounds.new()
	# falling dead
	var fell := -1.0; var side := 1.0; var slide := Vector3.ZERO; var slid := 0.0; var thud := false; var struck := Vector3.ZERO; var lie: Array[Vector3] = []; var lie_at: Array[Vector3] = []
	var flash_on := false

	func gone() -> void: e = null
	func setup() -> void:
		rot.resize(NB); mov.resize(NB); rows.resize(NB * 3); act.resize(ROAR[0].size() - 1)
		for b in NB: g.push_back(Transform3D.IDENTITY)
		sx.resize(SK.size()); sv.resize(SK.size()); cur = (LionArt._pose.stand as PackedFloat32Array).duplicate()
		clock = rng.randf() * 20.0; ph = rng.randf(); next_blink = rng.randf_range(0.5, 4.0); next_swish = rng.randf_range(0.5, 5.0); next_toss = rng.randf_range(5.0, 18.0); next_yawn = rng.randf_range(6.0, 45.0)
		last = e.pos; last_yaw = e.yaw; _shuffle(0.06)
		_afresh(); _put(); _skin()

	## how far off it is: 0 close, 1, 2 far; and how finely it is drawn there (a phone never its finest mesh, as the rhino's)
	func band() -> int:
		var s: float = e.scale
		var d: float = e.dist * e.lens * Gfx.seem; return 0 if d < NEAR_R * s else (1 if d < MID_R * s else 2)
	func want_lod() -> int: return maxi(band(), 1 if phone else 0)
	func _meshed() -> void:
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = LionArt.meshes()[lod]; stand.mesh = LionArt.meshes()[1 if lod == 0 else 2]; hair.mesh = LionArt.hairs(mane)[lod]

	## what casts its shadow: the stand-ins while it casts at all (Enemies.cast_shadow), its own body never (as the rhino's)
	func shade() -> void:
		var on: bool = e.casts == 1 and tick > 1
		for q: MeshInstance3D in [mi, hair, under]:
			if q.get_layer_mask_value(MoonShadow.CASTER): q.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := Gfx.stand_layers(on)
		for q: MeshInstance3D in [stand, stand2]:
			if q.layers != want: q.layers = want
			if q.visible != on: q.visible = on

	func glow(kind: String) -> void:
		var f := kind == "flash"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 1.0 if f else 0.0); hmat.set_shader_parameter("flash", 0.6 if f else 0.0)

	## each frame it is drawn (Enemies.update): its mesh by distance, and its bones (every frame up close, every other further
	## off, every third far off; not while it is well behind you)
	func sync(dt: float, cam: Transform3D) -> void:
		tick += 1; acc += dt; clock += dt
		shade(); _meshed()
		if (tick + shift) % (band() + 1) != 0: return
		var to: Vector3 = (e.pos as Vector3) - cam.origin
		if to.dot(-cam.basis.z) < -4.0 and not fresh and roar < 0.0: return   # (behind you: it waits)
		fresh = false
		var real := acc; acc = 0.0; var st := minf(real, 0.1)
		_go(st, real); _mind(st, e.eyes(cam.origin)); _springs(st); _put(); _skin(); _shade_ground(0.0); wound.age(mat, st)   # (eyes: Foe.gaze, 1.107.0)

	# ---- how it goes: the prints of its feet, and the feet in the air ----
	## where a foot stands beside the middle at this pace: nearer the middle line the faster it goes (a cat's prints lie almost in a line)
	func _under(i: int) -> Vector2:
		var k := smoothstep(4.5, 9.5, pace); var mv := smoothstep(0.15, 1.2, pace); var s := 1.0 if i % 2 == 0 else -1.0; var kn := cur[KNEEL]
		if i < 2: return Vector2(s * lerpf(0.142 - 0.052 * mv, 0.07, k), lerpf(0.572 + stance[i], 0.5, mv) + 0.3 * kn)
		return Vector2(s * lerpf(0.14 - 0.05 * mv, 0.085, k), lerpf(-0.528 + stance[i], -0.5, mv) + 0.06 * kn)

	## a new stance: which feet stand before the others, k metres
	func _shuffle(k: float) -> void:
		var s := 1.0 if stance[0] < stance[1] else -1.0
		stance[0] = s * k * rng.randf_range(0.6, 1.1); stance[1] = -s * k * rng.randf_range(0.5, 1.0)
		var h := minf(k * 1.6, 0.12) * rng.randf_range(0.5, 1.0) * (1.0 if rng.randf() < 0.5 else -1.0); stance[2] = h; stance[3] = -h

	func _to_world(p: Vector3) -> Vector3:
		var es: float = e.scale; var c := cos(last_yaw); var s := sin(last_yaw); var x := p.x * size * es; var z := (p.z * size + OFF) * es
		return Vector3(last.x + x * c + z * s, last.y + p.y * size * es, last.z - x * s + z * c)
	func _to_own(p: Vector3) -> Vector3:
		var es: float = e.scale; var c := cos(last_yaw); var s := sin(last_yaw); var d := (p - last) / es
		return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c - OFF) / size
	func _way_own(d: Vector3) -> Vector3:
		var c := cos(last_yaw); var s := sin(last_yaw); return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c)

	## all four feet put down where it stands (just made, moved in one go, or not seen for a while)
	func _afresh() -> void:
		for i in 4:
			var u := _under(i); print_at[i] = _to_world(Vector3(u.x, 0.0, u.y)); print_yaw[i] = last_yaw; air[i] = 0.0; down[i] = 0.0
			foot[i] = Vector3(u.x, BALL[i / 2], u.y); lean[i] = 0.0; tip[i] = 0.0; splay[i] = 0.0

	func _go(dt: float, real: float) -> void:
		var p: Vector3 = e.pos; var yaw: float = float(e.yaw) + float(e.yaw_off); var sc: float = float(e.scale) * size
		var d := p - last; var dy := wrapf(yaw - last_yaw, -PI, PI); last = p; last_yaw = yaw
		var c := cos(yaw); var s := sin(yaw); var r := maxf(real, 0.001) * sc
		var vf := (d.x * s + d.z * c) / r; var vl := (d.x * c - d.z * s) / r; var sp := sqrt(vf * vf + vl * vl); var w := dy / maxf(real, 0.001)
		if real > 0.4 or d.length_squared() > 9.0 or sp > 40.0:   # (moved in one go, or unseen a while)
			pace = 0.0 if sp > 40.0 else sp; fwd = 0.0 if sp > 40.0 else vf; push = 0.0; turn = 0.0; _afresh(); return
		pace = lerpf(pace, sp, 1.0 - exp(-dt * (16.0 if sp > pace else 9.0)))
		if fwd > 5.0 and vf < fwd * 0.4 and not e.airborne: _pull_up(clampf((fwd - vf) / 13.0, 0.0, 1.0))   # (stopped in its tracks)
		var f0 := fwd; fwd = lerpf(fwd, vf, 1.0 - exp(-dt * 16.0)); push = lerpf(push, (fwd - f0) / maxf(dt, 0.001), 1.0 - exp(-dt * 14.0)); turn = lerpf(turn, w, 1.0 - exp(-dt * 8.0))
		if e.airborne: _leap(dt, vf); return
		if leapt > 0.0: _land()
		# its pace: the row of PACE it is at
		var k := 0
		while k < PACE.size() - 2 and float(PACE[k + 1][0]) < pace: k += 1
		var A: Array = PACE[k]; var B: Array = PACE[k + 1]; var t := clampf((pace - float(A[0])) / (float(B[0]) - float(A[0])), 0.0, 1.0)
		var reach := lerpf(A[1], B[1], t); var share := lerpf(A[2], B[2], t); var stride := reach / share
		var go := sp + absf(w) * 0.6; var moving := go > 0.1; var dph := go * dt / stride if moving else 0.0
		var held := roar >= 0.0 and roar < 2.7 and not moving   # (its feet stay where they are while it roars, as in the film)
		if not moving:   # standing: a foot left out of its place steps back under it
			for i in 4:
				if air[i] > 0.0: dph = dt / 1.2; break
				if held: continue
				var u := _under(i); var q := _to_own(print_at[i])
				if Vector2(q.x - u.x, q.z - u.y).length() > 0.08: dph = dt / 1.2; break
			if cur[KNEEL] > 0.05 or mode == "kneel": dph *= 2.6
		ph = fposmod(ph + dph, 1.0)
		var walk := 1.0 - smoothstep(1.9, 3.2, pace); var gal := smoothstep(4.5, 5.6, pace); var trot := 1.0 - walk - gal
		var lead := reach / (2.0 * maxf(go, 0.3))   # (half of how long a foot stands: it lands so far ahead)
		for i in 4:
			var hind := i > 1; var kind := 1 if hind else 0; var u := _under(i); var ball: float = BALL[kind]
			var land := Vector3(u.x + (vl + w * u.y) * lead, 0.0, u.y + (vf - w * u.x) * lead)
			if i == swat_leg and swat >= 0.0: _swat(dt, u); continue
			if air[i] <= 0.0:
				var own := _to_own(print_at[i]); down[i] += dph
				var off := Vector2(own.x - u.x, own.z - u.y); var pr := fposmod(ph - lerpf(A[3 + i], B[3 + i], t), 1.0)
				if not moving: down[i] = maxf(down[i], 0.5)   # (stood a while: it may go as soon as its turn comes)
				var due := not held and pr >= share and pr < 0.97 and (down[i] > share * 0.45 or pr > 0.8 and down[i] > share * 0.15) and (moving or off.length() > 0.06)
				var short := gap[i] > 0.012 and (own.z < u.y - 0.2 if moving else off.length() > 0.2)   # (left so far behind that its leg does not reach it: it comes up)
				if due or short or off.length() > reach * 0.7:   # (in the air till it is its turn to come down; much too early for that, a quick step, and the next one finds its turn)
					air[i] = clampf(1.0 - pr, 0.12, 1.0) if due or 1.0 - pr < (1.0 - share) * 1.6 else maxf(0.12, (1.0 - share) * 0.7); air0[i] = air[i]; from[i] = foot[i]; from_l[i] = lean[i]
				else:   # standing: flat on its toes, the wrist giving under its weight, then up over the toes as the leg goes behind
					var st := clampf(down[i] / maxf(share, 0.05), 0.0, 1.0) if moving else 0.0
					var up := smoothstep(0.5, 1.0, st) * lerpf(HEEL[kind][0], HEEL[kind][1], gal) * clampf((u.y - own.z) / (reach * 0.4), 0.0, 1.0)
					var give := pow(maxf(0.0, sin(PI * clampf(st * 1.2, 0.0, 1.0))), 0.8) * (0.05 * walk + 0.13 * trot + 0.24 * gal) if moving else 0.0
					var kn := cur[KNEEL] if not hind else 0.0   # (down on its elbows: its wrists on the ground, its toes hanging down to it)
					lean[i] = lerpf(lean[i], up - give - 0.85 * kn, 1.0 - exp(-dt * 30.0)); tip[i] = 0.4 * kn; splay[i] = 0.0
					foot[i] = Vector3(own.x, maxf(0.0, own.y) + ball + 0.052 * kn, own.z)
					continue
			# in the air: on from where it left the ground, folded back under it, reaching out, and down onto the toes
			air[i] -= maxf(dph, dt * 0.7)
			var q := clampf(1.0 - air[i] / air0[i], 0.0, 1.0)
			var h: float = SWING_H[kind][0] * walk + SWING_H[kind][1] * trot + SWING_H[kind][2] * gal; var fl: float = FLICK[kind][0] * walk + FLICK[kind][1] * trot + FLICK[kind][2] * gal
			if not moving: h *= 0.6; fl *= 0.6
			var back := minf(sp * air0[i] * stride / maxf(go, 0.3), 2.4) * signf(vf) if moving else 0.0
			var q2 := q * q; var q3 := q2 * q
			var h1 := 3.0 * q2 - 2.0 * q3; var m0 := (q3 - 2.0 * q2 + q) * -back * 0.42; var m1 := (q3 - q2) * -back * 0.5
			foot[i] = Vector3(lerpf(from[i].x, land.x, h1), lerpf(from[i].y, ball + 0.004, h1) + h * sin(PI * pow(q, 0.8)), lerpf(from[i].z, land.z, h1) + m0 + m1)
			var bump := pow(maxf(0.0, sin(PI * pow(q, 0.72))), 1.2)
			lean[i] = lerpf(from_l[i], -0.1, smoothstep(0.2, 1.0, q)) + (fl - 0.5 * from_l[i]) * bump
			splay[i] = smoothstep(0.0, 0.16, q) * (1.0 - smoothstep(0.68, 1.0, q)); tip[i] = lerpf(-0.12 * smoothstep(0.6, 0.95, q) * (1.0 - smoothstep(0.95, 1.0, q)), lean[i] + 0.35, splay[i])
			if air[i] <= 0.0:   # down
				air[i] = 0.0; down[i] = 0.0; print_at[i] = _to_world(Vector3(foot[i].x, 0.0, foot[i].z)); print_yaw[i] = yaw
				_tread(i, clampf(pace / 10.0, 0.0, 1.0))

	## a leap at you (Animals' pounce): off its hind legs, its forepaws out before it, the hind ones drawn up under it to land
	func _leap(dt: float, vf: float) -> void:
		if leapt <= 0.0:
			for i in 4: from[i] = foot[i]; from_l[i] = lean[i]
			floor_y = last.y; swat = -1.0; sv[S_NOD] -= 1.6; sv[S_LIFT] += 5.0
			if fx != null and e.dist < 40.0: for j in 7: _dust(_to_world(Vector3(rng.randf_range(-0.25, 0.25), 0.04, rng.randf_range(-0.8, -0.3))), Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(0.4, 1.2), -rng.randf_range(0.8, 2.6)), 0.8)
		leapt += dt; var t := leapt; var k := smoothstep(0.0, 0.16, t); var in_ := smoothstep(0.22, 0.5, t); var rush := clampf(vf * 0.02, 0.0, 0.2)
		for i in 4:
			var s := 1.0 if i % 2 == 0 else -1.0; var to: Vector3; var l: float
			if i < 2: to = Vector3(s * 0.15, lerpf(0.72, 0.42, in_), lerpf(1.02, 0.98, in_) + rush * 0.4 + 0.05 * s); l = -0.75 + 0.35 * in_
			else: to = Vector3(s * 0.13, lerpf(0.36, 0.24, in_), lerpf(-1.12, -0.12, in_) + 0.05 * s); l = lerpf(1.15, 0.2, in_)
			foot[i] = from[i].lerp(to, k); lean[i] = lerpf(from_l[i], l, k); splay[i] = k; tip[i] = lean[i] + (0.35 if i > 1 else -0.25)
	func _land() -> void:
		leapt = 0.0
		for i in 4: print_at[i] = _to_world(Vector3(foot[i].x, 0.0, foot[i].z)); print_yaw[i] = last_yaw; air[i] = 0.0; down[i] = 0.0; lean[i] = 0.0; tip[i] = 0.0; splay[i] = 0.0; foot[i].y = BALL[i / 2]
		sv[S_UP] -= 1.1; sv[S_NOD] += 1.3; sv[S_HEAD] += 1.5; sv[S_BELLY] -= 1.2; sv[S_MY] -= 1.6; sv[S_MZ] += 1.2; _tread(0, 1.0)
		if fx != null and e.dist < 40.0: for j in 9: _dust(_to_world(Vector3(rng.randf_range(-0.3, 0.3), 0.04, rng.randf_range(0.2, 0.9))), Vector3(rng.randf_range(-1.1, 1.1), rng.randf_range(0.3, 1.0), rng.randf_range(0.2, 1.9)), 0.9)

	## a blow of its paw: up and out to the side with the claws bared, round and down before it, and back under it (0.55 s)
	func _swat(dt: float, u: Vector2) -> void:
		swat += dt / 0.55; var i := swat_leg; var s := 1.0 if i == 0 else -1.0; var t := swat
		if t >= 1.0:
			swat = -1.0; air[i] = 0.0; down[i] = 0.0; lean[i] = 0.0; tip[i] = 0.0; splay[i] = 0.0; foot[i] = Vector3(u.x, BALL[0], u.y); print_at[i] = _to_world(Vector3(u.x, 0.0, u.y)); print_yaw[i] = last_yaw; _tread(i, 0.5); return
		var a := smoothstep(0.0, 0.36, t); var b := smoothstep(0.34, 0.6, t); var c := smoothstep(0.62, 1.0, t)
		var up := Vector3(s * 0.29, 0.93, 1.12); var hit_ := Vector3(-s * 0.10, 0.5, 1.2); var home := Vector3(u.x, BALL[0], u.y)
		foot[i] = from[i].lerp(up, a).lerp(hit_ + Vector3(0, 0.12 * sin(PI * b), 0.05 * sin(PI * b)), b).lerp(home, c)
		lean[i] = lerpf(lerpf(lerpf(from_l[i], -0.55, a), 0.55, b), 0.0, c); splay[i] = 1.0 - c; tip[i] = lean[i] + lerpf(-0.5, 0.5, b) * (1.0 - c)
		if t > 0.36 and not swatted: swatted = true; sv[S_TURN] += -s * 1.5; sv[S_ROLL] += s * 0.8; sv[S_MX] -= s * 1.6

	## stopped dead out of a run: its hindquarters come under it, its head goes up and its weight on past its feet
	func _pull_up(k: float) -> void:
		sv[S_ON] += 1.4 * k; sv[S_NOD] += 1.2 * k; sv[S_HEAD] -= 3.0 * k; sv[S_LIFT] += 4.0 * k; sv[S_MZ] += 2.2 * k; fwd *= 0.3
		if fx != null and k > 0.5 and e.dist < 40.0:
			for j in 6: _dust(_to_world(Vector3(rng.randf_range(-0.25, 0.25), 0.05, rng.randf_range(-0.6, 0.8))), Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(0.4, 1.1), rng.randf_range(1.0, 3.2)), 0.8)

	## a paw come down: its dust, and the soft sound of it
	func _tread(i: int, k: float) -> void:
		sv[S_UP] -= 0.05 * k; sv[S_BELLY] -= 0.4 * k; sv[S_MY] -= 0.5 * k
		if e.dist > (34.0 if k > 0.5 else 14.0): return
		var at := _to_world(Vector3(foot[i].x, 0.03, foot[i].z + 0.03))
		if fx != null and k > 0.3:
			var drawn := 0.34 * maxf(fwd, 0.0); var herd := 1.0 if fx.dust_live() < 170 else 0.4   # (many at once: each throws up less)
			for j in maxi(1, int((0.4 + 2.6 * k) * herd * (1.0 if lod == 0 else 0.6))): _dust(at + Vector3(rng.randf_range(-0.07, 0.07), 0.0, rng.randf_range(-0.07, 0.07)), Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(0.3, 0.9) * k, rng.randf_range(-0.8, 0.4) + rng.randf() * drawn), 0.6 * k)
		LionArt.tread("lion_step", clampf(0.1 + 0.9 * k, 0.0, 1.0), at)

	## a puff of the ground thrown up (as the rhino's, less of it)
	func _dust(at: Vector3, own_v: Vector3, k: float) -> void:
		var c := cos(last_yaw); var s := sin(last_yaw); var v := Vector3(own_v.x * c + own_v.z * s, own_v.y, -own_v.x * s + own_v.z * c); var a := rng.randf_range(0.86, 1.0)
		if lab: fx.dust(at, v * 0.6, rng.randf_range(0.35, 0.7), 0.1, rng.randf_range(0.35, 0.6) * k, Color(0.72 * a, 0.72 * a, 0.7 * a, 0.13), rng.randf() * TAU)
		else: fx.dust(at, v, rng.randf_range(0.8, 1.5), 0.2, rng.randf_range(1.1, 2.0) * minf(k, 1.2), Color(0.8 * a, 0.67 * a, 0.48 * a, 0.32), rng.randf() * TAU, -0.12)

	# ---- what it is at ----
	## what the fight has it doing, as a pose to go to and how quickly
	func _mind(dt: float, eye: Vector3) -> void:
		var near: float = e.dist if not e.gaze.is_finite() else 99.0; var see := 0.0; var rate := 5.0; var hot := false; var bs: String = "" if e.caged else e.bs; var st: String = e.cstate if e.caged else e.state   # (hot: it is after you; near: nobody is, while it cannot see you: 바람걸음)
		var by := "run" if pace > 5.0 else ("trot" if pace > 2.3 else ("walk" if pace > 0.3 else "stand")); var m := by; var still := by == "stand"
		if e.caged: see = 1.0 if near < 22.0 else 0.0; hot = st == "lunge"
		elif e.release_t > 0.0: m = "alert"; see = 1.0; rate = 7.0; hot = e.release_t < 0.5
		elif e.tamed: see = 0.5 if near < 7.0 else 0.0
		elif e.fury or e.angry:
			hot = true; see = 1.0
			match bs:
				"gape": m = "gape"; rate = 13.0
				"snap": m = "snap"; rate = 36.0
				"sbite": m = "gape" if e.bt > 0.18 else "snap"; rate = 20.0
		else: see = 0.8 if near < 45.0 and e.los else 0.0
		if e.airborne: m = "leap"; rate = 16.0
		# standing about: looking up, half asleep, down in the grass when it has seen you; its feet shifted now and then
		idle_t -= dt
		if still and m == "stand" and hot: m = "snarl"; rate = 8.0
		elif still and m == "stand":
			if was_bs != bs or was_st != st or idle == "" or idle_t <= 0.0:
				var r := rng.randf(); idle_t = rng.randf_range(2.2, 6.5)
				idle = "stand" if r < 0.45 else ("doze" if r < 0.7 and see < 0.6 else "alert")
				if see > 0.6 and not e.caged and rng.randf() < 0.6: idle = "stalk"
			m = idle; rate = 3.5; stance_t -= dt
			if stance_t <= 0.0: stance_t = rng.randf_range(3.0, 8.0); _shuffle(rng.randf_range(0.02, 0.09))
		elif not still: idle = ""; stance_t = minf(stance_t, 0.3)
		if e.kneel_t > 0.0: m = "kneel"; rate = 9.0; hot = false; see = 0.0
		if e.hold_t > 0.0: m = "flinch"; rate = 11.0
		# its roar: the film's, from its first moment on, however the fight goes on meanwhile
		if bs == "roar" and was_bs != "roar": roar = 0.0; draw = 0.1; roar_side = 1.0 if roars == 0 or rng.randf() < 0.65 else -1.0; roars += 1; sv[S_NOD] -= 0.3; yawn = -1.0
		if roar >= 0.0:
			if draw > 0.0: draw -= dt   # (it draws breath: its voice comes 0.4 s after the fight has it roar, 0.3 s after its lips part)
			else: roar += dt
			if roar > ROAR_T or e.airborne or e.hold_t > 0.0 or e.kneel_t > 0.0 or (roar > 2.4 and bs in ["gape", "snap"]): roar = -1.0
			elif bs == "roar": m = "stand"; hot = false; see = 0.0; rate = 6.0
		var hold := 0.0
		if roar >= 0.0:
			var t := minf(roar + 0.05, ROAR_T); var k := 0
			while k < ROAR.size() - 2 and float(ROAR[k + 1][0]) < t: k += 1
			var A: Array = ROAR[k]; var B: Array = ROAR[k + 1]; var u := clampf((t - float(A[0])) / (float(B[0]) - float(A[0])), 0.0, 1.0); hold = 1.0 - smoothstep(2.9, ROAR_T, roar)
			for i in act.size(): var v: float = lerpf(A[i + 1], B[i + 1], u); act[i] = lerpf(act[i], deg_to_rad(v) if i < 4 or i == 7 or i == 9 else v, 1.0 - exp(-dt * 20.0))
		else: for i in act.size(): act[i] *= exp(-dt * 9.0)
		act_k = lerpf(act_k, hold, 1.0 - exp(-dt * 9.0)); loud = lerpf(loud, smoothstep(0.28, 0.8, roar) * (1.0 - smoothstep(2.6, 2.98, roar)) * (1.0 - 0.55 * exp(-pow((roar - 1.45) / 0.07, 2.0))) if roar >= 0.0 else 0.0, 1.0 - exp(-dt * 18.0))
		if loud > 0.3 and fx != null and e.dist < 40.0 and rng.randf() < dt * 16.0: var w := rng.randf() * TAU; _dust(_to_world(Vector3(cos(w) * 0.7, 0.04, 0.55 + sin(w) * 0.6)), Vector3(cos(w) * 1.6, rng.randf_range(0.1, 0.4), sin(w) * 1.6), 0.7)   # (the dust runs from under it)
		# a blow of its paw as the fight has it strike, or at a tower's planks; a growl as it turns on you
		if e.windup > 0.0 and was_wind <= 0.0 or bs == "sbite" and was_bs != "sbite" and rng.randf() < 0.6: _blow()
		if swat >= 0.0 and bs == "sbite": m = "snarl"; rate = 12.0
		if (e.angry or hot) and not was_angry: snarl_t = 1.1; sv[S_HEAD] += 1.4
		was_angry = e.angry or hot; was_wind = e.windup; was_bs = bs; was_st = st; mode = m; snarl_t -= dt
		snarl = lerpf(snarl, 0.0 if act_k > 0.1 or yawn >= 0.0 or e.kneel_t > 0.0 else (1.0 if snarl_t > 0.0 or (hot and near < 9.0 and pace < 6.5) else (0.4 if hot else 0.0)), 1.0 - exp(-dt * 7.0))
		var P: PackedFloat32Array = LionArt._pose[m]; var k2 := 1.0 - exp(-dt * rate)
		for i in NP: cur[i] += (P[i] - cur[i]) * k2
		aloft = lerpf(aloft, 1.0 if leapt > 0.0 else 0.0, 1.0 - exp(-dt * 16.0))
		# where it looks: at you once it minds you, else about
		gaze_t -= dt
		if gaze_t <= 0.0: gaze_t = rng.randf_range(1.6, 5.0); gaze = rng.randf_range(-0.8, 0.8) if m in ["stand", "alert"] else rng.randf_range(-0.15, 0.15)
		var to := eye - last; var want := gaze; var high := 0.0
		if see > 0.0: want = lerpf(gaze, clampf(wrapf(atan2(to.x, to.z) - last_yaw, -PI, PI), -1.1, 1.1), see); high = clampf(-atan2(to.y - 1.2 * float(e.scale), maxf(1.0, Vector2(to.x, to.z).length())), -0.5, 0.35) * see
		if pace > 2.3 and see < 0.5: want = clampf(turn * 0.16, -0.4, 0.4)
		if m in ["kneel", "leap"]: want = 0.0
		look = lerpf(look, want * (1.0 - act_k), 1.0 - exp(-dt * (3.0 if not hot else 7.0))); nod_to = lerpf(nod_to, high * (1.0 - act_k), 1.0 - exp(-dt * 5.0))
		# a yawn now and then; blinking; the ears turning about; the tail lashing when it is angry, else only its tip
		next_yawn -= dt
		if next_yawn <= 0.0: next_yawn = rng.randf_range(18.0, 60.0); if still and not hot and see < 0.9 and m in ["stand", "doze"]: yawn = 0.0
		if call_t >= 0.0: call_t += dt / 1.3; call_t = -1.0 if call_t >= 1.0 or act_k > 0.1 else call_t
		ca = lerpf(ca, pow(maxf(0.0, sin(PI * call_t)), 0.6) if call_t >= 0.0 else 0.0, 1.0 - exp(-dt * 14.0))
		if yawn >= 0.0: yawn += dt / 2.3; yawn = -1.0 if yawn >= 1.0 or hot or e.kneel_t > 0.0 else yawn
		next_blink -= dt
		if next_blink <= 0.0: next_blink = rng.randf_range(1.6, 6.0); blink = 0.0
		if blink >= 0.0: blink += dt / 0.22; blink = -1.0 if blink >= 1.0 else blink
		ear_t -= dt
		if ear_t <= 0.0: ear_t = rng.randf_range(0.5, 2.6); var j := rng.randi() % 2; ear_to[j] = rng.randf_range(-0.6, 0.5); ear_to[1 - j] = lerpf(ear_to[1 - j], ear_to[j], 0.5)
		for j in 2: ear[j] = lerpf(ear[j], ear_to[j] * (1.0 - 0.8 * absf(cur[P_EAR])), 1.0 - exp(-dt * 10.0))
		lash = lerpf(lash, 1.0 if hot and pace < 4.0 else (0.45 if m == "stalk" else 0.0), 1.0 - exp(-dt * 3.0)); lash_at += dt * lerpf(2.0, 7.5, lash)
		next_swish -= dt
		if next_swish <= 0.0: next_swish = rng.randf_range(1.5, 5.0); swish = 1.0; swish_side = -swish_side
		swish = maxf(0.0, swish - dt * 0.95)
		next_toss -= dt
		if next_toss <= 0.0: next_toss = rng.randf_range(12.0, 34.0); toss = 1.0 if still and not hot and m != "stalk" and act_k < 0.1 else 0.0; if toss > 0.0 and e.dist < 14.0: LionArt.murmur("lion_huff", 0.7, _to_world(g[HEAD].origin))
		toss = maxf(0.0, toss - dt * 1.15)
		# its breath: slow at rest, deep and quick after a run, and all of it out in a roar
		wind = lerpf(wind, clampf(pace / 9.0, 0.0, 1.0), 1.0 - exp(-dt * (0.9 if pace > 3.0 else 0.16))); lungs += dt * lerpf(1.7, 10.0, wind)

	## its mouth with its voice (Animals.cry): a call, its head low and on; a growl; the short one of a bite
	func cry(how: String) -> void:
		if how == "call": call_t = 0.0
		else: snarl_t = maxf(snarl_t, 1.1 if how == "growl" else 0.5)

	## its paw lifted for a blow: the one that bears less just now
	func _blow() -> void:
		if swat >= 0.0 or e.airborne: return
		swat_leg = 0 if air[0] > 0.0 or (air[1] <= 0.0 and rng.randf() < 0.5) else 1; swat = 0.0; swatted = false; from[swat_leg] = foot[swat_leg]; from_l[swat_leg] = lean[swat_leg]

	func _springs(dt: float) -> void:
		var n := int(ceil(dt / 0.017)); var h := dt / maxf(1.0, n)
		var push_n := clampf(-push * 0.0036, -0.075, 0.07); var into := clampf(-turn * pace * 0.012, -0.17, 0.17)   # (setting off lifts the forehand, braking drops it; leaning into a turn)
		for k in n:
			for i in SK.size():
				var to := push_n if i == S_NOD else (into if i == S_ROLL else 0.0)
				sv[i] += (SK[i] * (to - sx[i]) - SD[i] * sv[i]) * h; sx[i] += sv[i] * h
		for i in [S_MX, S_MY, S_MZ]: sx[i] = clampf(sx[i], -0.11, 0.11)

	# ---- the bones ----
	func _b(b: int) -> void:
		g[b] = g[PARENT[b]] * Transform3D(Basis.from_euler(rot[b], EULER_ORDER_ZYX), lp[b] + mov[b])

	func _put() -> void:
		var on := 1.0 - aloft; var walk := smoothstep(0.12, 0.7, pace) * (1.0 - smoothstep(1.9, 3.2, pace)) * on; var gal := smoothstep(4.5, 5.6, pace) * on; var trot := smoothstep(1.9, 3.2, pace) * (1.0 - smoothstep(4.5, 5.6, pace)) * on
		var a := TAU * ph; var br := sin(lungs)
		# the walk: its shoulders and hips rising in their turns, its middle swaying; the trot: up between its two beats; the gallop: its whole back bent
		# and stretched, all four feet gathered under it and then flung out before and behind, off the ground both times. A leap is one such stretch
		var bend := gal * cos(a - 5.2) * lerpf(0.72, 1.0, smoothstep(5.5, 10.0, pace)) + aloft * lerpf(-0.9, 0.75, smoothstep(0.12, 0.5, leapt))   # (+ gathered, the hind feet reaching in under it; - stretched out)
		var nod := cur[NOD] + sx[S_NOD] + walk * 0.014 * cos(2.0 * a - 3.6) - gal * 0.07 * cos(a - 0.3) + trot * 0.008 * sin(2.0 * a)
		var up := cur[UP] + sx[S_UP] + act[8] + walk * 0.007 * cos(2.0 * (a - 0.95)) + trot * (-0.014 - 0.018 * cos(2.0 * (a - 0.72))) + gal * (-0.05 * maxf(bend, 0.0) + 0.03 * cos(2.0 * (a - TAU * 0.3))) + 0.0012 * br
		var roll := cur[ROLL] + sx[S_ROLL] + walk * 0.022 * sin(a + 0.4) + trot * 0.012 * sin(a) + gal * 0.02 * sin(a - 0.9)
		var yaw := sx[S_TURN] + walk * 0.03 * sin(a) + gal * 0.015 * sin(a)
		if mode == "flinch": roll += 0.02 * sin(clock * 21.0)
		var B := Basis.from_euler(Vector3(nod, yaw, roll), EULER_ORDER_YXZ); var tilt := -0.14 * gal - 0.31 * bend
		var root := Transform3D(B, MIDDLE + Vector3(walk * 0.012 * sin(a + 0.4), up, cur[ON] + sx[S_ON]) - B * MIDDLE)
		g[PELVIS] = root * Transform3D(Basis.from_euler(Vector3(tilt, walk * 0.03 * sin(a), walk * 0.03 * sin(a + 0.4))), REST[PELVIS])
		var puff := loud * (0.6 + 0.4 * sin(clock * 9.0))   # (the roar out of its chest and belly)
		rot[LOIN] = Vector3(cur[P_LOIN] + 0.09 * gal + 0.23 * bend, walk * -0.03 * sin(a) + turn * 0.02, walk * -0.03 * sin(a + 0.4)); rot[BACK] = Vector3(cur[P_BACK] + 0.07 * gal + 0.21 * bend, walk * -0.026 * sin(a) + turn * 0.02, walk * -0.014 * sin(a + 0.4))
		rot[CHEST] = Vector3(cur[P_CHEST] + act[7] + 0.035 * gal + 0.17 * bend - 0.012 * puff, walk * -0.02 * sin(a) + turn * 0.02, walk * -0.02 * sin(a + 0.4)); _b(LOIN); _b(BACK); _b(CHEST)
		# the neck and head: what the trunk does is mostly taken back, so the head goes on level, but for the nod of each pace
		var give := (nod - cur[NOD] + tilt + rot[LOIN].x + rot[BACK].x + rot[CHEST].x - cur[P_LOIN] - cur[P_BACK] - cur[P_CHEST] - act[7]) * -0.78
		var bob := walk * 0.035 * cos(2.0 * (a - 1.1)) + trot * 0.016 * cos(2.0 * (a - 0.9)) + gal * 0.05 * cos(a - 2.4)
		var shake := toss * sin(clock * 21.0) * 0.2 * smoothstep(0.0, 0.25, 1.0 - toss) * smoothstep(0.0, 0.3, toss); var tremble := loud * 0.012 * sin(clock * 61.0)
		var ya := pow(maxf(0.0, sin(PI * clampf(yawn, 0.0, 1.0))), 0.8) if yawn >= 0.0 else 0.0; var side_ := act[4] * deg_to_rad(60.0) * roar_side; var turned := side_ + look + shake
		rot[NECK1] = Vector3(cur[P_N1] + act[0] + give * 0.4 + bob * 0.4 + sx[S_HEAD] * 0.3 + nod_to * 0.3 - ya * 0.05 + 0.07 * ca + 0.004 * br, turned * 0.26 + sx[S_HYAW] * 0.3 - yaw * 0.6, 0.0)
		rot[NECK2] = Vector3(cur[P_N2] + act[1] + give * 0.3 + bob * 0.3 + sx[S_HEAD] * 0.3 + nod_to * 0.3 - ya * 0.07, turned * 0.36 + sx[S_HYAW] * 0.35, shake * 0.3 + side_ * 0.06)
		rot[HEAD] = Vector3(cur[P_HEAD] + act[2] + give * 0.3 + bob * 0.3 + sx[S_HEAD] * 0.4 + nod_to * 0.4 - ya * 0.3 - 0.1 * snarl - 0.14 * ca + tremble, turned * 0.38 + sx[S_HYAW] * 0.35 + tremble * 0.6, shake * 0.8 + side_ * 0.1 - roll * 0.7)
		var pant := wind * wind * (0.13 + 0.05 * br) * (1.0 - act_k); gape = maxf(cur[P_JAW], maxf(act[3], maxf(ya * 0.82, maxf(snarl * (0.17 + 0.02 * sin(clock * 13.0)), maxf(pant, ca * 0.46))))) + loud * 0.03 * sin(clock * 47.0)
		rot[JAW] = Vector3(deg_to_rad(SHUT) + clampf(gape, 0.0, 0.93), 0.0, 0.0)
		for b in [NECK1, NECK2, HEAD]: _b(b)
		var under_ := 0.0; var h: Transform3D = g[HEAD]   # (its chin never into the ground: the neck gives as much as it must)
		var chin := h * (CHIN - (REST[HEAD] as Vector3)); var deep := 0.05 - chin.y
		if deep > 0.0: under_ = deep / maxf(0.3, chin.z - g[NECK1].origin.z); rot[NECK1].x -= under_ * 1.04; _b(NECK1); _b(NECK2); _b(HEAD)
		_b(JAW); rot[TONG] = Vector3(cur[P_TONG] * 0.5 + act[9] * 0.5 + ya * 0.05 - 0.12 * snarl, 0.0, 0.0); rot[TONG + 1] = Vector3(act[9] * 0.6 - ya * 0.5 - 0.1 * loud * sin(clock * 33.0) - 0.1 * snarl, 0.0, 0.0); mov[TONG] = Vector3(0, 0.015 * smoothstep(0.25, 0.75, gape), 0.018 * pant / 0.18); _b(TONG); _b(TONG + 1)
		rot[BELLY] = Vector3(sx[S_BELLY] * 0.4, 0.0, clampf(-sx[S_ROLL] * 0.5, -0.08, 0.08)); mov[BELLY] = Vector3(0.0, clampf(sx[S_BELLY] + 0.03 * puff - 0.02 * maxf(bend, 0.0), -0.04, 0.05), 0.0); _b(BELLY)
		_tail(a, walk + trot, gal); _face(ya)
		for i in 4: _leg(i)

	func _tail(a: float, trot: float, gal: float) -> void:
		var up := maxf(cur[P_TAIL], maxf(0.95 * aloft, 0.22 * act_k)); var fl := swish * swish * (3.0 - 2.0 * swish); var lift := sx[S_LIFT]; var tipped := maxf(cur[P_TIP], 0.8 * act_k)
		var sw := sx[S_TAIL] + 0.045 * sin(clock * 0.9) + trot * 0.08 * sin(a) + gal * 0.1 * sin(a)
		for j in 7:   # (hanging, it follows the rump, its tip curled up a little and never quite still; angry it lashes; at a run it goes out behind)
			var late := float(j) * 0.5; var w: float = fl * swish_side * sin((1.0 - swish) * 7.0 - late) * [0.0, 0.02, 0.06, 0.14, 0.24, 0.34, 0.4][j] + lash * sin(lash_at - late * 0.8) * [0.16, 0.18, 0.18, 0.18, 0.2, 0.22, 0.22][j]; var hangs := 1.0 - 0.7 * up
			rot[TAIL + j] = Vector3([0.75, 0.42, 0.16, -0.05, -0.1, -0.1, -0.05][j] * up + [0.0, 0.0, 0.03, 0.10, 0.17, 0.2, 0.2][j] * tipped + lift * 0.1 + gal * 0.07 * cos(a - 0.6 - late) + absf(w) * 0.1, (sw * 0.2 + w * 0.8) * up, (sw * 0.25 + w) * hangs); _b(TAIL + j)

	func _face(ya: float) -> void:
		var bk := clampf(maxf(maxf(cur[P_EAR], act[10]), maxf(ya * 0.8, snarl * 0.8)), 0.0, 1.0); var fw := maxf(-cur[P_EAR], 0.0) * (1.0 - bk); var shut := maxf(maxf(cur[P_LID], act[5]), maxf(smoothstep(0.1, 0.6, ya), maxf(snarl * 0.28, ca * 0.5))); var lip := maxf(maxf(cur[P_LIP], act[6]), maxf(snarl, maxf(ya, ca) * 0.5))
		if blink >= 0.0: shut = maxf(shut, sin(PI * blink))
		for j in 2:
			var s := 1.0 if j == 0 else -1.0; var o := RIGHT * j
			# (pricked: turned to the front; back: laid flat, their backs to the front)
			rot[EAR + o] = Vector3(-0.55 * bk + 0.1 * fw + sx[S_EAR] * 0.08, s * (0.85 * bk - 0.22 * fw - ear[j] * 0.8), s * (-0.5 * bk + 0.06 * fw)); _b(EAR + o)
			var ax := LID_AX * Vector3(1.0, s, s)
			g[LIDU + o] = g[HEAD] * Transform3D(Basis(ax, LID_SHUT[0] * shut), lp[LIDU + o]); g[LIDL + o] = g[HEAD] * Transform3D(Basis(ax, LID_SHUT[1] * maxf(shut, 0.55 * lip)), lp[LIDL + o])
			mov[LIP + o] = Vector3(s * 0.004, 0.016, -0.007) * lip; rot[LIP + o] = Vector3(-0.16 * lip, 0.0, 0.0); _b(LIP + o)

	## one leg: from its top joint to where the ball of its foot is (foot[i], in the body's frame), the foot tipped by lean[i]. The
	## elbow points behind, the stifle before
	func _leg(i: int) -> void:
		var hind := i >= 2; var o := RIGHT * (i % 2); var F := foot[i]; var top: int; var mid: int; var low: int; var toe: int; var up_: int
		if hind: up_ = PELVIS; top = THIGH + o; mid = SHANK + o; low = META + o; toe = HTOE + o
		else:
			up_ = SCAP + o; top = HUM + o; mid = FORE + o; low = PAW + o; toe = TOE + o
			var z := F.z - 0.5; var own := air[i] <= 0.0   # the shoulder blade swings with the leg, and rides up over a foot that stands under it
			rot[up_] = Vector3(clampf(-z * (0.42 if z > 0.0 else 0.55), -0.3, 0.3), 0.0, 0.0); mov[up_] = Vector3(0.0, (0.03 * (1.0 - smoothstep(0.02, 0.3, absf(z))) if own else -0.008) * clampf(pace * 0.8, 0.0, 1.0) * (1.0 - cur[KNEEL]), 0.0); _b(up_)
		var yw := clampf(wrapf(print_yaw[i] - last_yaw, -PI, PI), -0.5, 0.5) if air[i] <= 0.0 and swat_of(i) < 0.0 and leapt <= 0.0 else 0.0
		var ft := Basis.from_euler(Vector3(lean[i], yw, 0.0), EULER_ORDER_YXZ); var W := F - ft * lp[toe]   # (where the wrist or the hock must be for that)
		var A: Vector3 = lp[mid]; var Bv: Vector3 = lp[low]; var l1 := sqrt(A.y * A.y + A.z * A.z); var l2 := sqrt(Bv.y * Bv.y + Bv.z * Bv.z); var rx := A.x + Bv.x
		var d := g[up_].affine_inverse() * W - lp[top]; var dx := d.x - rx
		if not hind and fell < 0.0 and cur[KNEEL] < 0.03:   # (...and glides down the chest after one that reaches out further than the leg is long)
			var short := sqrt(d.y * d.y + dx * dx + d.z * d.z) - (l1 + l2) * 0.997
			if short > 0.0: mov[up_] += (g[CHEST].basis.inverse() * (W - g[up_] * lp[top])).normalized() * minf(short, GLIDE); _b(up_); d = g[up_].affine_inverse() * W - lp[top]; dx = d.x - rx
		var y := -sqrt(d.y * d.y + dx * dx); var t := clampf(sqrt(y * y + d.z * d.z), absf(l1 - l2) + 0.02, (l1 + l2) * 0.9985)
		var gam := acos(clampf((t * t - l1 * l1 - l2 * l2) / (2.0 * l1 * l2), -1.0, 1.0)) * (1.0 if hind else -1.0); var th2 := wrapf(atan2(A.z, A.y) + gam - atan2(Bv.z, Bv.y), -PI, PI)
		var c2 := cos(th2); var s2 := sin(th2); var ey := A.y + Bv.y * c2 - Bv.z * s2; var ez := A.z + Bv.y * s2 + Bv.z * c2
		rot[top] = Vector3(wrapf(atan2(d.z, y) - atan2(ez, ey), -PI, PI), 0.0, atan2(dx, -d.y)); rot[mid] = Vector3(th2, 0.0, 0.0); rot[mid - 1] = Vector3(th2 * 0.5, 0.0, 0.0); _b(top); _b(mid - 1); _b(mid)
		# the foot: turned to stand as it should whatever the leg above it does (the half joint by half as much)
		var r := (g[mid].basis.inverse() * ft).get_euler(EULER_ORDER_ZYX); r.x = clampf(r.x, -1.5, 2.2); rot[low] = r; rot[low - 1] = r * 0.5; _b(low - 1); _b(low)
		gap[i] = g[low].origin.distance_to(W); rot[toe] = Vector3(tip[i] - lean[i], 0.0, 0.0); _b(toe)
	func swat_of(i: int) -> float: return swat if i == swat_leg else -1.0

	## the bones' matrices out to the shaders, what has moved the mane, and the bullets' ball for its head to where the head is
	func _skin() -> void:
		for b in NB:
			var q: Transform3D = g[b]; var bs := q.basis; var X := bs.x; var Y := bs.y; var Z := bs.z; var o := q.origin - bs * (REST[b] as Vector3); var k := b * 3
			rows[k] = Vector4(X.x, Y.x, Z.x, o.x); rows[k + 1] = Vector4(X.y, Y.y, Z.y, o.y); rows[k + 2] = Vector4(X.z, Y.z, Z.z, o.z)
		mat.set_shader_parameter("bones", rows); hmat.set_shader_parameter("bones", rows)
		mat.set_shader_parameter("breath", (lerpf(0.004, 0.012, wind) * (0.5 + 0.5 * sin(lungs)) - 0.012 * loud) if fell < 0.0 else 0.0)
		# the mane lags behind what the neck does, is blown back at a run and stands off in a roar
		var at := g[NECK2] * MANE_AT; var dt := maxf(clock - mane_t, 0.001); var v := (at - mane_was) / dt; mane_was = at; mane_t = clock
		if dt < 0.12: var dv := (v - mane_v).limit_length(2.5); for i in 3: sv[S_MX + i] -= dv[i] * 0.55
		mane_v = v if dt < 0.12 else Vector3.ZERO
		var inv := g[NECK2].basis.inverse(); var sway := inv * Vector3(sx[S_MX], sx[S_MY], sx[S_MZ]); var fast := clampf(pace / 13.0, 0.0, 1.0)
		hmat.set_shader_parameter("sway", Vector4(sway.x, sway.y + 0.02 * loud, sway.z, clock)); hmat.set_shader_parameter("stir", Vector4(0.006 + 0.012 * fast, 0.07 * fast * (1.0 - aloft * 0.3) - 0.02 * loud, lerpf(1.6, 11.0, fast), 0.006 * loud))
		if fell < 0.0 and not (e.parts as Array).is_empty(): e.parts[0].o = (g[HEAD] * (SKULL - (REST[HEAD] as Vector3))) * size + Vector3(0, 0, OFF)

	## the shade on the ground under its trunk and its feet (over: how far it lies on its side, 0..1)
	func _shade_ground(over: float) -> void:
		var far: float = float(e.dist) * float(e.lens) / float(e.scale); var on: bool = far < MID_R and tick > 1
		if under.visible != on: under.visible = on
		if not on: return
		var high := maxf(0.0, last.y - floor_y) if leapt > 0.0 else 0.0; under.position.y = 0.02 - high / (float(e.scale) * size)   # (in a leap it stays on the ground, fainter)
		var a: Vector3 = g[PELVIS].origin; var b: Vector3 = g[CHEST].origin; var m := (a + b) * 0.5
		spots[0] = Vector4(m.x, m.z + 0.12, (0.4 if lab else 0.34) * clampf(1.75 - 0.8 * m.y, 0.5, 1.3) * (1.0 - 0.7 * smoothstep(0.0, 0.7, high)), over)
		for i in 4:
			var ft: Vector3 = g[(TOE if i < 2 else HTOE) + RIGHT * (i % 2)].origin
			spots[i + 1] = Vector4(ft.x, ft.z + 0.02, 0.62 * clampf(1.0 - (ft.y - float(BALL[i / 2])) / 0.16, 0.0, 1.0) * (1.0 - over), 0.0)
		umat.set_shader_parameter("at", spots); umat.set_shader_parameter("dark", 1.0 - smoothstep(MID_R * 0.72, MID_R, far))

	## a shot has struck it (Enemies.damage): it starts, its head jerks away, its lips go up; the wound shows where the shot's line
	## meets its hide. Gives back where that is, in the world (the blood leaves it there: Blood.hit)
	func hit(at: Vector3, dir: Vector3, weak: bool, dmg: float, _fx) -> Vector3:
		var k := clampf(dmg / 45.0, 0.3, 1.2); var own := _to_own(at); var dl := _way_own(dir)
		struck = Vector3(dl.x, 0.0, dl.z); snarl_t = maxf(snarl_t, 0.7); yawn = -1.0; toss = 0.0
		sv[S_ROLL] += -dl.x * 0.9 * k; sv[S_TURN] += dl.x * signf(own.z) * 0.7 * k; sv[S_ON] += dl.z * 0.45 * k; sv[S_UP] -= 0.35 * k; sv[S_BELLY] += rng.randf_range(-0.7, 0.7) * k; sv[S_EAR] += rng.randf_range(2.0, 5.0) * k; sv[S_LIFT] += 2.5 * k
		if weak or own.z > 0.9: sv[S_HEAD] -= 3.6 * k; sv[S_HYAW] += dl.x * 4.5 * k; blink = 0.0
		else: sv[S_HEAD] -= 1.6 * k; sv[S_HYAW] -= dl.x * 1.2 * k
		if dl.length_squared() < 0.5: return at
		var q := Blood.meet(FLESH, EAR, RIGHT, REST, g, own - dl * 1.2, dl)
		if q.is_empty(): return at
		var b: int = q[0]; var inv: Transform3D = g[b].affine_inverse(); var rest: Vector3 = inv * (q[1] as Vector3) + (REST[b] as Vector3); var rd := (inv.basis * dl).normalized()
		wound.add(mat, rest, rd, clampf(0.022 + 0.0004 * dmg, 0.026, 0.052) * (0.75 if b >= SCAP and b != THIGH and b != THIGH + RIGHT else 1.0))
		return _to_world(q[1])

	# ---- its death ----
	## it goes down on its side (Enemies.update_dying, each frame): its forelegs give, it slides on if it was running, rolls over
	## away from the shot, its neck and head last, its mane under it; and lies there till it sinks
	func fall(dt: float, _cam: Transform3D) -> void:
		clock += dt; tick += 1; shade(); _meshed(); wound.age(mat, dt)
		if fell < 0.0:
			if roar >= 0.0 and roar < 2.8: Snd.hush("lion_roar")   # (cut short)
			fell = 0.0; swat = -1.0; thud = false; roar = -1.0; yawn = -1.0; gape = clampf(rot[JAW].x - deg_to_rad(SHUT), 0.0, 0.9)
			side = -signf(struck.x) if absf(struck.x) > 0.25 else (1.0 if rng.randf() < 0.5 else -1.0)   # (+: down on its right side, its left up)
			var c := cos(last_yaw); var s := sin(last_yaw); var v := clampf(fwd, -2.0, 11.0) * 0.8; slide = Vector3(s * v, 0.0, c * v); slid = v
			lie.clear(); lie_at.assign(foot)
			for b in NB: lie.push_back(rot[b])
		fell += dt
		if slide.length_squared() > 0.01:   # sliding on, the walls and crates in its way as ever
			var sp := slide.length(); var on := maxf(0.0, sp - (7.0 if fell < 0.35 else 15.0) * dt); slide *= on / sp
			e.pos = Phys.move_xz(e.pos, slide.x * dt, slide.z * dt, float(e.R) * 0.8, e.H, 0.0)[0]
			if fx != null and rng.randf() < dt * 26.0 and fell > 0.15: last = e.pos; _dust(_to_world(Vector3(rng.randf_range(-0.4, 0.4), 0.05, rng.randf_range(-0.2, 0.9))), Vector3(rng.randf_range(-1.2, 1.2), rng.randf_range(0.5, 1.4), rng.randf_range(-0.4, 1.4)), 0.85)
		last = e.pos; e.g.position = e.pos; e.g.rotation = Vector3(0, last_yaw, 0)
		if fell > 1.9:   # (it lies still, till it sinks)
			if fell > 2.6 and under.visible: umat.set_shader_parameter("dark", 1.0 - smoothstep(2.6, 3.15, fell)); under.visible = fell < 3.15
			return
		var give := smoothstep(0.0, 0.26, fell); var t := clampf((fell - 0.12) / 0.46, 0.0, 1.0); var over := t * t
		if t >= 1.0: over = 1.0 - 0.04 * sin(clampf((fell - 0.58) / 0.2, 0.0, 1.0) * PI)
		if t >= 1.0 and not thud:   # the ground meets it
			thud = true; LionArt.tread("lion_fall", 1.0, e.pos); sv[S_BELLY] += 0.9; sv[S_MY] -= 1.0
			if fx != null:
				for j in 9: _dust(_to_world(Vector3(-side * rng.randf_range(0.3, 0.7), 0.05, rng.randf_range(-0.8, 1.0))), Vector3(-side * rng.randf_range(0.4, 1.8), rng.randf_range(0.3, 0.9), rng.randf_range(-0.6, 0.6)), 0.9)
		_springs(dt)
		var nod := 0.22 * give * (1.0 - over) + 0.05 * clampf(slid / 9.0, 0.0, 1.0) * give * (1.0 - over)
		var B := Basis.from_euler(Vector3(nod, 0.12 * side * over, side * 1.5 * over), EULER_ORDER_YXZ)
		var mid := MIDDLE + Vector3(-side * 0.42 * over, lerpf(-0.34 * give, 0.234 - MIDDLE.y, over) + absf(sx[S_BELLY]) * 0.06, 0.0)
		g[PELVIS] = Transform3D(B, mid - B * MIDDLE) * Transform3D(Basis.IDENTITY, REST[PELVIS])
		var k := smoothstep(0.0, 0.6, fell); var late := smoothstep(0.3, 0.95, fell); var flop := smoothstep(0.42, 0.92, fell)
		for b in NB:
			if b == PELVIS: continue
			rot[b] = lie[b].lerp(_lying(b), late); mov[b] = mov[b] * (1.0 - k)
		# the neck and head come down last: from over the shoulder to the ground, and a last small bounce
		var bounce := 0.05 * sin(clampf((fell - 0.92) / 0.25, 0.0, 1.0) * PI) * side
		for b in [NECK1, NECK2, HEAD]: rot[b] += Vector3(0.0, -side * [0.06, 0.08, 0.06][b - NECK1] * flop + side * 0.16 * (1.0 - flop) * over + bounce, 0.0)
		mov[BELLY] = Vector3(-side * clampf(0.02 * over + sx[S_BELLY] * 0.4, -0.03, 0.04), 0.0, 0.0)
		for b in range(1, NB):
			var q := b - RIGHT if b >= EAR + RIGHT else b
			if q == LIDU or q == LIDL: var sg := 1.0 if b == q else -1.0; g[b] = g[HEAD] * Transform3D(Basis(LID_AX * Vector3(1.0, sg, sg), float(LID_SHUT[q - LIDU]) * 0.85 * smoothstep(0.5, 1.3, fell)), lp[b])
			else: _b(b)
		if t < 1.0:   # its legs give under it before they go out from under it
			var out := smoothstep(0.12, 0.8, t)
			for i in 4:
				var o := RIGHT * (i % 2); var u := lie_at[i]; lean[i] = lerpf(lean[i], -0.3, give * 0.5); tip[i] = 0.0; foot[i] = Vector3(u.x, lerpf(u.y, 0.075, give), u.z + (0.12 if i < 2 else 0.08) * give); _leg(i)
				for b in (range(SCAP + o, TOE + o + 1) if i < 2 else range(THIGH + o, HTOE + o + 1)): rot[b] = rot[b].lerp(_lying(b), out); _b(b)
		var deep := 0.0   # (rolling over its breast and its shoulder it is so much higher: no rib of it goes into the ground)
		for q: Array in RIBS:
			for sg: float in [1.0, -1.0]: var b: int = q[0] if sg > 0.0 or q[0] < EAR else int(q[0]) + RIGHT; deep = minf(deep, (g[b] * ((q[1] as Vector3) * Vector3(sg, 1.0, 1.0) - (REST[b] as Vector3))).y)
		if deep < 0.0: for b in NB: g[b].origin.y -= deep
		_out_of_the_ground(); _skin(); _shade_ground(over)

	## going down, what would go through the ground turned up out of it: each leg out to the side its feet are on, the neck and
	## the tail up
	func _out_of_the_ground() -> void:
		var long := g[CHEST].basis.z; long = Vector3(long.x, 0.0, long.z).normalized() * side
		for i in 4:
			var o := RIGHT * (i % 2); var fore := i < 2; var L: Array = [PAW, TOE] if fore else [META, HTOE]; var R: Vector3 = REST[L[1] + o]
			_clear(range(HUM + o, TOE + o + 1) if fore else range(THIGH + o, HTOE + o + 1), long, [[L[0] + o, REST[L[0] + o], 0.05], [L[0] + o, Vector3(REST[L[0] + o].x, 0.02, REST[L[0] + o].z - 0.05), 0.012], [L[1] + o, R, 0.09], [L[1] + o, R + Vector3(0, -0.02, 0.08), 0.06]])
		var h: Vector3 = g[HEAD].origin - g[NECK1].origin; h.y = 0.0
		if h.length() > 0.05: _clear([NECK1, NECK2, HEAD, JAW, TONG, TONG + 1, EAR, LIDU, LIDL, LIP, EAR + RIGHT, LIDU + RIGHT, LIDL + RIGHT, LIP + RIGHT], h.normalized().cross(Vector3.UP), [[HEAD, SKULL + Vector3(0.1, 0.0, 0.0), 0.04], [HEAD, SKULL + Vector3(-0.1, 0.0, 0.0), 0.04], [HEAD, Vector3(0.05, 1.24, 1.26), 0.02], [HEAD, Vector3(-0.05, 1.24, 1.26), 0.02], [JAW, CHIN, 0.03], [EAR, Vector3(0.26, 1.46, 0.93), 0.008], [EAR + RIGHT, Vector3(-0.26, 1.46, 0.93), 0.008]])
		h = g[TAIL + 6].origin - g[TAIL].origin; h.y = 0.0
		if h.length() > 0.05: _clear(range(TAIL, TAIL + 7), h.normalized().cross(Vector3.UP), [[TAIL + 2, REST[TAIL + 2], 0.03], [TAIL + 3, REST[TAIL + 3], 0.03], [TAIL + 4, REST[TAIL + 4], 0.03], [TAIL + 5, REST[TAIL + 5], 0.03], [TAIL + 6, REST[TAIL + 6], 0.03], [TAIL + 6, Vector3(0, 0.46, -1.09), 0.03]])
	## a chain of bones turned about where it begins, round the level line a (what hangs from there swings out to UP x a), as far as
	## it takes to have each of its points as high as it must be: [a bone, a point of it at rest, how high]
	func _clear(chain: Array, a: Vector3, pts: Array) -> void:
		var c := g[chain[0]].origin; var out := Vector3.UP.cross(a); var by := 0.0
		for q: Array in pts:
			var v := g[q[0]] * ((q[1] as Vector3) - (REST[q[0]] as Vector3)) - c; var x := v.dot(out); var r := sqrt(x * x + v.y * v.y)
			if v.y + c.y < float(q[2]) and r > 0.02: by = maxf(by, acos(clampf((c.y - float(q[2])) / r, -1.0, 1.0)) - atan2(x, -v.y))
		if by <= 0.0: return
		var T := Transform3D(Basis(a, minf(by, 2.5)), c) * Transform3D(Basis.IDENTITY, -c)
		for b: int in chain: g[b] = T * g[b]

	## how each bone lies on the ground: the legs out from it, the upper pair let down toward the ground
	func _lying(b: int) -> Vector3:
		var o := b - RIGHT if b >= EAR + RIGHT else b; var s := 1.0 if b < EAR + RIGHT else -1.0; var upper := s * side > 0.0
		match o:
			LOIN: return Vector3(0.05, 0.0, 0.0)
			BACK: return Vector3(0.05, 0.0, 0.0)
			CHEST: return Vector3(0.05, 0.0, 0.0)
			NECK1: return Vector3(0.12, 0.0, 0.0)
			NECK2: return Vector3(0.08, 0.0, 0.0)
			HEAD: return Vector3(-0.2, 0.0, 0.0)
			JAW: return Vector3(deg_to_rad(SHUT) + maxf(0.12, gape * 0.25), 0.0, 0.0)
			10, 11, 12, 13, 14, 15, 16: return Vector3(0.22 if o == TAIL else 0.08, 0.0, -side * [0.34, 0.26, 0.05, -0.15, -0.25, -0.2, -0.1][o - TAIL])   # (down to the ground, and along it)
			EAR: return Vector3(-0.2, s * 0.3, 0.0)
			SCAP: return Vector3(-0.04, 0.0, -s * 0.06 if upper else 0.0)
			HUM: return Vector3(-0.12, 0.0, -s * 0.22) if upper else Vector3(-0.36, 0.0, s * 0.02)
			ELB: return Vector3(-0.1, 0.0, 0.0) if upper else Vector3(-0.04, 0.0, 0.0)
			FORE: return Vector3(-0.2, 0.0, 0.0) if upper else Vector3(-0.08, 0.0, 0.0)
			WRI: return Vector3(0.22, 0.0, 0.0) if upper else Vector3(0.12, 0.0, 0.0)
			PAW: return Vector3(0.44, 0.0, 0.0) if upper else Vector3(0.24, 0.0, 0.0)
			TOE: return Vector3(0.35, 0.0, 0.0)
			THIGH: return Vector3(-0.1, 0.0, -s * 0.22) if upper else Vector3(0.18, 0.0, s * 0.02)
			STIF: return Vector3(0.1, 0.0, 0.0)
			SHANK: return Vector3(0.2, 0.0, 0.0)
			HOCK: return Vector3(-0.08, 0.0, 0.0)
			META: return Vector3(-0.16, 0.0, 0.0)
			HTOE: return Vector3(0.3, 0.0, 0.0)
		return Vector3.ZERO

## what it is heard at when it is at rest, huffing: now and then, and only while most of the voices are free
static func murmur(name: String, gain: float, at: Vector3) -> void:
	var now := Time.get_ticks_msec() * 0.001
	if now - _hum_at < 0.7 or Snd.spare() < 8: return
	_hum_at = now; Snd.play(name, gain, at, true)
## a paw's fall, the fall of the whole of it: played with their own takes (nothing from the fights' random numbers); paws no
## closer together than the ear parts them however many run, and only while half the voices are free: never at a shot's cost
static func tread(name: String, gain: float, at: Vector3) -> void:
	if name != "lion_fall":
		var now := Time.get_ticks_msec() * 0.001
		if now - _step_at < 0.05 or Snd.spare() < 6: return
		_step_at = now
	Snd.play(name, gain, at, true)
