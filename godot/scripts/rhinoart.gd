class_name RhinoArt
extends RefCounted
## Stage 3's rhino (3, 3-1, 3-2), sculpted (1.98.0, the owner's: "이 코뿔소를 최고화질 3D모델로 만들고 뿔로 받는 모션과 달리는
## 모션도 만들어. 스테이지3 종류 에 있는거야.", with five photographs and three films to go by): a white rhinoceros 3.4 m long
## and 1.75 m at the hump, its shape measured from the photographs and its hide painted from them (tools/rhino makes the three
## meshes and the two pictures in art/rhino). One skinned mesh a rhino, by distance one of three; 42 bones posed here every
## frame and given to the shader in a uniform (no Skeleton3D, one call a rhino).
## How it moves: its feet stand where they stand (each print kept in the world until that foot lifts, the leg bent to it by
## its joints), in the order and time of its own speed: a walk, a trot, the gallop of the films. On top of that what it is
## at: the head sunk and a forefoot raking the ground as it gets ready, the horn levelled as it comes, the dip and the hook
## of the horn with its whole forehand behind it, staggering off a wall, grazing, kneeling, falling on its side.
## All of it only shows: where it goes, how fast, when the horn lands and what it does stay with Animals, and nothing here
## draws on the fights' random numbers. (One thing follows the picture: the ball the bullets meet for its head goes with
## the head as it dips and rises.)

# ---- the bones: where each joint is at rest, in the rhino's own frame (+z its front, +x its left), each after its parent ----
const NB := 42
const PELVIS := 0; const LOIN := 1; const CHEST := 2; const NECK1 := 3; const NECK2 := 4; const HEAD := 5; const JAW := 6
const TAIL1 := 7; const TAIL2 := 8; const TAIL3 := 9; const TAIL4 := 10; const BELLY := 11
const EAR := 12; const LID := 13; const SCAP := 14; const HUM := 15; const ELB := 16; const FORE := 17; const CAR := 18; const CAN := 19; const FFOOT := 20
const THIGH := 21; const STIF := 22; const SHANK := 23; const HOCK := 24; const META := 25; const HFOOT := 26   # (these fifteen the left's...)
const RIGHT := 15   # (...and the right's fifteen on)
const PARENT := [-1, 0, 1, 2, 3, 4, 5, 0, 7, 8, 9, 1, 5, 5, 2, 14, 15, 15, 17, 17, 19, 0, 21, 21, 23, 23, 25, 5, 5, 2, 29, 30, 30, 32, 32, 34, 0, 36, 36, 38, 38, 40]
const REST := [Vector3(0, 1.12, -0.86), Vector3(0, 1.16, -0.46), Vector3(0, 1.14, 0.12), Vector3(0, 1.16, 0.8), Vector3(0, 1.15, 1), Vector3(0, 1.16, 1.19),
	Vector3(0, 0.72, 1.3), Vector3(0, 1.375, -1.17), Vector3(0, 1.285, -1.262), Vector3(0, 1.11, -1.395), Vector3(0, 0.925, -1.512), Vector3(0, 0.92, -0.22),
	Vector3(0.16, 1.395, 1.205), Vector3(0.1601, 0.9172, 1.3949), Vector3(0.26, 1.3, 0.46), Vector3(0.285, 0.9, 0.61), Vector3(0.292, 0.64, 0.395), Vector3(0.292, 0.64, 0.395),
	Vector3(0.226, 0.385, 0.48), Vector3(0.226, 0.385, 0.48), Vector3(0.232, 0.12, 0.515), Vector3(0.24, 1.04, -0.9), Vector3(0.27, 0.69, -0.88), Vector3(0.27, 0.69, -0.88),
	Vector3(0.18, 0.345, -1.185), Vector3(0.18, 0.345, -1.185), Vector3(0.19, 0.12, -1.13), Vector3(-0.16, 1.395, 1.205), Vector3(-0.1601, 0.9172, 1.3949), Vector3(-0.26, 1.3, 0.46),
	Vector3(-0.285, 0.9, 0.61), Vector3(-0.292, 0.64, 0.395), Vector3(-0.292, 0.64, 0.395), Vector3(-0.226, 0.385, 0.48), Vector3(-0.226, 0.385, 0.48), Vector3(-0.232, 0.12, 0.515),
	Vector3(-0.24, 1.04, -0.9), Vector3(-0.27, 0.69, -0.88), Vector3(-0.27, 0.69, -0.88), Vector3(-0.18, 0.345, -1.185), Vector3(-0.18, 0.345, -1.185), Vector3(-0.19, 0.12, -1.13)]
## the two eyelids' axes: turned about them a lid comes down over its eye
const LID_AX := Vector3(0, 0.09950372, -0.99503719)
const LID_SHUT := 1.05
const MIDDLE := Vector3(0, 1.05, -0.15)   # what the whole trunk turns about
const SKULL := Vector3(0, 0.93, 1.48)     # the middle of the head (the bullets' ball)
const NOSE := [Vector3(0, 0.427, 1.6), Vector3(0, 0.47, 1.79), Vector3(0, 1.1, 2.178)]   # the head's lowest points: the chin, the lip, the horn
const NEAR_R := 13.0; const MID_R := 30.0

# ---- its paces: at each speed (m/s) how far a foot goes over the ground while it is down, the share of the stride it is
# down, and when in the stride each foot lands: the left and right fore, the left and right hind. The gallop's order and
# times are the films' (the right hind, the left, the right fore, the left fore, then all four in the air) ----
const PACE := [
	[0.0, 0.60, 0.72, 0.25, 0.75, 0.0, 0.5],
	[1.5, 0.84, 0.66, 0.25, 0.75, 0.0, 0.5],
	[2.6, 0.92, 0.58, 0.29, 0.79, 0.0, 0.5],
	[4.6, 0.94, 0.42, 0.48, 0.98, 0.0, 0.5],
	[5.8, 0.94, 0.36, 0.50, 1.00, 0.0, 0.5],
	[7.0, 1.02, 0.33, 0.52, 1.20, 0.13, 0.98],
	[9.5, 1.10, 0.26, 0.52, 1.23, 0.14, 1.0],
	[14.2, 1.16, 0.19, 0.52, 1.24, 0.14, 1.0],
	[19.0, 1.17, 0.155, 0.52, 1.24, 0.14, 1.0]]
## a foot's two ends from its fetlock (the toe it rolls over, how high the fetlock stands), and where it lands beside the middle
const TOE := [0.2, 0.165]; const ANKLE := 0.12
const GLIDE := 0.05                                                 # (m) how far a shoulder blade or a hip goes after a foot its leg is a little short of (1.99.0)
const SWING_H := [[0.09, 0.19, 0.34], [0.07, 0.13, 0.27]]          # how high the fetlock goes in the air: walking, trotting, galloping (fore, hind)
const FOLD := [[0.75, 1.2, 1.85], [0.35, 0.6, 0.95]]               # how far the knee and the hock fold then

# ---- what it is at: the trunk's nod and roll (degrees), up and forward (m), the loin, the chest, the neck's two joints, the
# head, the jaw (degrees; + nose down, the jaw open), the tail up (0..1), the ears back (-1 pricked .. 1), the lids shut,
# the forefeet off the ground, down on its knees (0..1) ----
const NOD := 0; const ROLL := 1; const UP := 2; const ON := 3; const P_LOIN := 4; const P_CHEST := 5; const P_N1 := 6; const P_N2 := 7; const P_HEAD := 8; const P_JAW := 9
const P_TAIL := 10; const P_EAR := 11; const P_LID := 12; const REAR := 13; const KNEEL := 14; const NP := 15
const POSES := {
	"stand": [0, 0, 0, 0, 0, 0, 2, 1, 0, 0, 0.0, -0.2, 0.0, 0, 0],
	"walk": [0, 0, -0.01, 0, 0, 0, 4, 3, 0, 0, 0.0, 0.0, 0.0, 0, 0],
	"trot": [0, 0, -0.02, 0, 0, 0, 3, 2, 0, 0.5, 0.45, 0.1, 0.0, 0, 0],
	"come": [0.5, 0, -0.03, 0, 0, 1, 8, 5, 0, 1, 0.9, 0.2, 0.0, 0, 0],      # (about to charge: the head sinks)
	"rush": [0.5, 0, -0.045, 0, 0, 0, 5, 3, 0, 1.5, 1.0, 0.4, 0.0, 0, 0],     # (the films': the horn forward, the head steady)
	"brace": [2, 0, -0.09, -0.03, 2, 4, 15, 8, -3, 1, 1.0, 0.8, 0.1, 0, 0], # (the dip before the hook: the horn level, low)
	"low": [1.5, 0, -0.03, 0, 0, 5, 18, 10, -5, 0, 1.0, 0.1, 0.0, 0, 0],    # (getting ready: the nose to the ground, a forefoot raking it)
	"graze": [1.5, 0, -0.03, 0, 0, 5, 18, 14, 3, 0, 0.0, 0.0, 0.1, 0, 0],
	"stun": [1.5, 0, -0.07, -0.05, 0, 3, 10, 7, 3, 4.5, 0.0, 0.7, 0.6, 0, 0],
	"kneel": [7, 0, -0.17, 0, 0, 2, 2, 1, 0, 0, 0.0, 0.4, 0.5, 0, 1]}
## the horn's hook, in the time of the fight (the horn gets there at 0.12 s, Animals._rhino's flick; then its 0.9 s of
## recovering): a last dip, the neck and the whole forehand thrown up, the forefeet off the ground, down again, the head shaken
const TOSS := [
	[0.00, 2, 0, -0.09, -0.03, 2, 4, 15, 8, -3, 1, 1, 0.8, 0.1, 0, 0],
	[0.045, 3, -1, -0.12, 0.05, 3, 5, 16, 9, -2, 1, 1, 0.8, 0, 0, 0],
	[0.085, 0, 1, -0.05, 0.12, 0, 1, 5, 3, -2, 2, 1, 0.6, 0, 0, 0],
	[0.12, -4, 2, 0.01, 0.17, -3, -4, -8, -7, -8, 2.5, 1, 0.4, 0, 0.25, 0],
	[0.17, -8, 3, 0.06, 0.18, -4, -7, -14, -12, -17, 3.5, 1, 0.2, 0, 0.9, 0],
	[0.24, -9, 3, 0.06, 0.15, -4, -7, -14, -12, -18, 4, 1, 0.2, 0, 1, 0],
	[0.35, -7, 2, 0.03, 0.10, -3, -5, -11, -10, -14, 3.5, 1, 0.2, 0, 0.8, 0],
	[0.47, 0, 0, -0.05, 0.04, 0, 0, -4, -4, -6, 2.5, 0.9, 0.3, 0, 0, 0],
	[0.59, 2, -1, -0.07, 0, 2, 2, 4, 3, -1, 2, 0.8, 0.4, 0, 0, 0],
	[0.82, 0.5, 0, -0.02, 0, 0, 0, 4, 3, 0, 1, 0.7, 0.3, 0, 0, 0],
	[1.20, 0, 0, -0.01, 0, 0, 0, 3, 2, 0, 0, 0.6, 0.1, 0, 0, 0]]
const RAKE_T := 0.95   # one rake of the forefoot
## its flesh, for a shot's line to meet (Blood.meet, 1.99.0): each bone's at rest, from, to, how thick; the left's of a pair
const FLESH := [[PELVIS, Vector3(0, 1.18, -1.05), Vector3(0, 1.18, -0.8), 0.46], [LOIN, Vector3(0, 1.2, -0.62), Vector3(0, 1.18, -0.2), 0.5], [CHEST, Vector3(0, 1.12, 0.1), Vector3(0, 1.12, 0.66), 0.49],
	[NECK1, Vector3(0, 1.2, 0.8), Vector3(0, 1.2, 0.95), 0.41], [NECK2, Vector3(0, 1.2, 0.98), Vector3(0, 1.2, 1.12), 0.34], [HEAD, Vector3(0, 1.14, 1.3), Vector3(0, 0.68, 1.78), 0.2],
	[HUM, Vector3(0.4, 0.95, 0.5), Vector3(0.38, 0.7, 0.55), 0.16], [FORE, Vector3(0.29, 0.62, 0.45), Vector3(0.24, 0.42, 0.47), 0.12], [CAN, Vector3(0.23, 0.36, 0.5), Vector3(0.24, 0.1, 0.54), 0.095],
	[THIGH, Vector3(0.3, 1.0, -0.95), Vector3(0.33, 0.72, -0.92), 0.22], [SHANK, Vector3(0.25, 0.68, -1.0), Vector3(0.18, 0.36, -1.17), 0.12], [META, Vector3(0.17, 0.34, -1.2), Vector3(0.19, 0.1, -1.13), 0.095]]
## springs (each a push that settles): the trunk's nod, roll, up, on and turn; the head's nod and turn; the belly; the ears; the tail's side and lift
const SK := [90.0, 80.0, 170.0, 130.0, 90.0, 150.0, 120.0, 260.0, 190.0, 34.0, 40.0]
const SD := [11.0, 9.0, 14.0, 14.0, 11.0, 12.0, 10.0, 8.5, 9.0, 3.4, 4.4]
const S_NOD := 0; const S_ROLL := 1; const S_UP := 2; const S_ON := 3; const S_TURN := 4; const S_HEAD := 5; const S_HYAW := 6; const S_BELLY := 7; const S_EAR := 8; const S_TAIL := 9; const S_LIFT := 10

static var _meshes: Array = []
static var _shader: Shader = null
static var _made := 0
static var _lp := PackedVector3Array()        # each joint from its parent's, at rest
static var _pose := {}                        # POSES in radians
static var _toss: Array[PackedFloat32Array] = []; static var _toss_m: Array[PackedFloat32Array] = []   # TOSS in radians, and its slopes
static var _step_at := 0.0                    # when a footfall was last heard

## the three meshes, near to far
static func meshes() -> Array:
	if _meshes.is_empty():
		for i in 3: _meshes.push_back(load("res://art/rhino/rhino_%d.res" % i))
	return _meshes

static func _ready_made() -> void:
	if not _lp.is_empty(): return
	for b in NB: _lp.push_back(REST[b] if PARENT[b] < 0 else (REST[b] as Vector3) - (REST[PARENT[b]] as Vector3))
	for k: String in POSES: _pose[k] = _rad(POSES[k])
	for row: Array in TOSS: _toss.push_back(_rad(row.slice(1)))
	for i in TOSS.size():   # (the slope through each key from its neighbours: the hook runs through them without a stop)
		var a := maxi(i - 1, 0); var b := mini(i + 1, TOSS.size() - 1); var m := PackedFloat32Array(); m.resize(NP)
		for j in NP: m[j] = (_toss[b][j] - _toss[a][j]) / (float(TOSS[b][0]) - float(TOSS[a][0]))
		_toss_m.push_back(m)
static func _rad(q: Array) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(NP)
	for i in NP: o[i] = deg_to_rad(float(q[i])) if i in [NOD, ROLL, P_LOIN, P_CHEST, P_N1, P_N2, P_HEAD, P_JAW] else float(q[i])
	return o

## the hook as it stands t seconds in
static func toss_at(t: float, out: PackedFloat32Array) -> void:
	var i := 0; var n := TOSS.size()
	while i < n - 2 and float(TOSS[i + 1][0]) < t: i += 1
	var t0: float = TOSS[i][0]; var h: float = float(TOSS[i + 1][0]) - t0; var s := clampf((t - t0) / h, 0.0, 1.0); var s2 := s * s; var s3 := s2 * s
	var a := 2.0 * s3 - 3.0 * s2 + 1.0; var b := (s3 - 2.0 * s2 + s) * h; var c := 3.0 * s2 - 2.0 * s3; var d := (s3 - s2) * h
	var p := _toss[i]; var q := _toss[i + 1]; var mp := _toss_m[i]; var mq := _toss_m[i + 1]
	for j in NP: out[j] = p[j] * a + mp[j] * b + q[j] * c + mq[j] * d

# =====================================================================================================================
# the shader. (Unlike the other animals it takes the stage's shadows, a tree's shade falling across its back, so it leaves
# out the mark they write to be passed by: MoonShadow.UNSHADOWED. It writes another since 1.103.0: MoonShadow.FUR)
# =====================================================================================================================
static func shader() -> Shader:
	if _shader == null:
		_shader = Shader.new(); _shader.code = BODY_SHADER % [Gfx.ALBEDO_GLSL, Blood.WOUND_GLSL]
	return _shader

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
stencil_mode write, compare_always, 5;   // (MoonShadow.FUR: it takes the stage's shadows, not the occlusion)
uniform vec4 bones[126];       // each bone's move from where it lies at rest, three rows of a matrix each
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // the hide, from the photographs, their light taken out
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // its wrinkles: how the skin leans (r, g), and the shade down in the folds (b)
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform vec3 seed = vec3(0.0);     // (its own dust and mud)
uniform float dust = 0.5;
uniform float mud = 0.5;
uniform float breath = 0.0;        // its ribs, out (m)
uniform float flash = 0.0;         // a hit's warm glow
varying vec3 rp;
varying vec3 rn;
%s
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() {
	rp = VERTEX; rn = NORMAL;
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	vec3 n = NORMAL; vec3 t = TANGENT;
	float rib = smoothstep(0.62, 0.9, VERTEX.y) * smoothstep(1.62, 1.3, VERTEX.y) * smoothstep(-0.85, -0.35, VERTEX.z) * smoothstep(0.55, 0.05, VERTEX.z);
	vec4 v = vec4(VERTEX + n * (breath * rib), 1.0);
	ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1;
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v));
	NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
	TANGENT = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t)));
	BINORMAL = cross(NORMAL, TANGENT) * bw;
}
void fragment() {
	vec3 base; float rough = 0.8; float spec = 0.4; float shade = 1.0; vec3 emis = vec3(0.0);
	vec4 nz = texture(noise_tex, vec2(rp.z + rp.x * 0.6, rp.y - rp.x * 0.45) * 0.42 + seed.xy);
	if (COLOR.r < 0.25) {   // the hide, the horns, the toenails
		vec3 k = texture(bump_tex, UV).rgb; vec2 s = k.rg * 2.0 - 1.0; s /= sqrt(max(1.0 - dot(s, s), 0.06));
		NORMAL = normalize(NORMAL - TANGENT * s.x - BINORMAL * s.y);
		base = lin(texture(skin_tex, UV).rgb) * tint; float lum = dot(base, vec3(0.3, 0.59, 0.11)); float horn = COLOR.g; float wet = COLOR.b;
		// dust lying on it in patches, dried mud up its legs and belly
		float d = smoothstep(0.42, 0.72, nz.b) * dust * (1.0 - wet); base = mix(base, lin(vec3(0.62, 0.52, 0.4)) * (0.5 + lum * 1.4), d * 0.4 * (1.0 - horn * 0.6));
		float m = smoothstep(0.62, 0.05, rp.y + (nz.g - 0.5) * 0.7) * mud * (1.0 - wet); base = mix(base, lin(vec3(0.36, 0.28, 0.2)) * (0.45 + lum * 2.0), m * 0.55);
		shade = k.b; base *= mix(1.0, 0.72 + 0.28 * shade, 0.8);
		base *= mix(vec3(1.0), vec3(0.42, 0.36, 0.34), wet);   // (wet: darker; the photographs' own glints on it go with it)
		rough = mix(0.88 - lum * 0.35, 0.46, horn); rough = mix(rough, 0.42, wet); spec = mix(0.3, 0.5, max(horn, wet));
		BACKLIGHT = vec3(0.07, 0.026, 0.016) * COLOR.a;   // (the ears let the sun through)
		wounds(rp, rn, 0.0, nz, base, rough, spec);   // (1.99.0: where the shots went in)
	} else if (COLOR.r < 0.75) {   // hair: the ears' fringe, the lashes, the tail's tuft
		base = lin(mix(vec3(0.13, 0.1, 0.075), vec3(0.5, 0.4, 0.29), COLOR.g)) * (0.75 + 0.5 * COLOR.b); rough = 0.62; spec = 0.35; BACKLIGHT = base * 0.4;
	} else {   // the eyes: a wide dark pupil, a brown iris darker at its rim, the wet over it
		vec2 e = COLOR.gb * 2.0 - 1.0; float ir = length(e * vec2(1.0, 1.06)); float pu = length(e * vec2(0.82, 1.35));
		float ray = texture(noise_tex, vec2(atan(e.y, e.x) * 0.9, ir * 0.25)).r;
		base = mix(vec3(0.034, 0.016, 0.0085) * (0.55 + 0.9 * ray), vec3(0.006, 0.0045, 0.004), smoothstep(0.3, 0.46, ir));
		base = mix(base, vec3(0.02, 0.014, 0.0125), smoothstep(0.5, 0.6, ir)); base = mix(vec3(0.0015), base, smoothstep(0.17, 0.23, pu));
		rough = 0.06; spec = 0.6;
		vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz; vec3 rf = reflect(-VIEW, NORMAL);
		emis = vec3(0.5, 0.6, 0.72) * (0.02 + 0.4 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0)) * smoothstep(0.25, 0.8, dot(rf, up));   // (the light above it, in the wet)
	}
	emis += vec3(0.319, 0.1, 0.033) * flash;
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec; AO = shade; AO_LIGHT_AFFECT = 0.35; EMISSION = albedo_of(emis);
}
"""

## the shade it leaves on the ground right under it: a wide soft one under the trunk, a small dark one under each foot that
## stands, fainter as the foot leaves the ground. (Where the sun throws its shadow aside, or a room's lamps throw none, this
## is what sets its weight on the floor.)
const GROUND_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;
uniform vec4 at[5];         // the trunk: its middle (x, z), how dark, how far over on its side; then each foot: its middle, how dark
uniform float dark = 1.0;
varying vec2 p;
void vertex() { p = VERTEX.xz; }
void fragment() {
	vec2 q = (p - at[0].xy) / vec2(0.52 + 0.3 * at[0].w, 1.3); float a = at[0].z * exp(-1.25 * dot(q, q));
	for (int i = 1; i < 5; i++) { vec2 f = (p - at[i].xy) / vec2(0.2, 0.235); float d = dot(f, f); a = 1.0 - (1.0 - a) * (1.0 - at[i].z * exp(-1.1 * d * d)); }
	vec2 e = abs(p) / vec2(1.7, 2.7); ALBEDO = vec3(0.0); ALPHA = a * dark * smoothstep(1.0, 0.7, max(e.x, e.y));
}
"""
static var _ground: Shader = null; static var _patch: PlaneMesh = null

# =====================================================================================================================
# one rhino
# =====================================================================================================================
## the body for a rhino just built (Animals.build). lab: it stands on a clean floor (3, 3-2), not on the savanna's dust
static func make(e, parent: Node3D, fx_, lab: bool) -> Rig:
	_ready_made()
	if fx_ != null: fx_.dust_ready()
	var r := Rig.new(); r.e = e; r.fx = fx_; r.lab = lab; _made += 1; r.rng.seed = 41003 + _made * 6151
	r.mi = MeshInstance3D.new(); r.mi.name = "Rhino"; r.mi.mesh = meshes()[2]; r.mi.set_meta("body", true)
	r.mi.custom_aabb = AABB(Vector3(-2.6, -1.2, -2.8), Vector3(5.2, 4.4, 5.8))   # (what the bones can reach, lying on its side too)
	r.mat = ShaderMaterial.new(); r.mat.shader = shader(); var m := r.mat; var rg := r.rng
	m.set_shader_parameter("skin_tex", load("res://art/rhino/rhino_skin.webp")); m.set_shader_parameter("bump_tex", Gfx.pic("res://art/rhino/rhino_bump.webp")); m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	var tone := rg.randf_range(0.7, 0.84) if lab else rg.randf_range(0.9, 1.08); var warm := rg.randf_range(-0.035, 0.035)   # (each its own grey, a little warmer or colder; under the laboratory's bright lamps a darker one, as the photographs have it)
	m.set_shader_parameter("tint", Vector3(tone * (1.0 + warm), tone, tone * (1.0 - warm * 1.3)))
	m.set_shader_parameter("seed", Vector3(rg.randf() * 10.0, rg.randf() * 10.0, rg.randf() * 10.0))
	m.set_shader_parameter("dust", rg.randf_range(0.05, 0.3) if lab else rg.randf_range(0.35, 1.0)); m.set_shader_parameter("mud", rg.randf_range(0.05, 0.3) if lab else rg.randf_range(0.3, 1.0))
	r.mi.material_override = m; parent.add_child(r.mi)
	# its shadow is cast from the middle mesh, posed by the same bones (as ZombieArt's: the fine one drawn once more for a
	# shadow shows nothing of its detail)
	r.stand = MeshInstance3D.new(); r.stand.name = "RhinoShade"; r.stand.mesh = meshes()[2]; r.stand.custom_aabb = r.mi.custom_aabb
	r.stand.material_override = m; r.stand.visible = false; parent.add_child(r.stand)
	if Gfx.fplus:
		r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _ground == null: _ground = Shader.new(); _ground.code = GROUND_SHADER; _patch = PlaneMesh.new(); _patch.size = Vector2(3.4, 5.4)
	r.under = MeshInstance3D.new(); r.under.name = "RhinoGround"; r.under.mesh = _patch; r.under.position = Vector3(0, 0.02, 0); r.under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.umat = ShaderMaterial.new(); r.umat.shader = _ground; r.umat.render_priority = -1; r.under.material_override = r.umat; r.under.visible = false; parent.add_child(r.under)
	r.setup(); r.mi.tree_exiting.connect(r.gone)
	return r

## as a stage with rhinos in it begins: each thing a rhino is drawn with, too small to see, for the first frames (Fx.unseen),
## once within every lamp's reach and once where none reaches (the engine makes a shader for each). Without it the frame in
## which the first of them came into sight took 0.9 s more on the desktop's renderer here
static func warm(r: Rig) -> Array:
	var shade := 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); var M := meshes()
	var what := [[M[0], r.mi, r.mi.layers], [M[1], r.mi, r.mi.layers], [M[2], r.mi, r.mi.layers], [M[1], r.stand, shade], [M[2], r.stand, shade], [_patch, r.under, r.under.layers]]
	if r.phone: what = what.filter(func(q: Array) -> bool: return q[0] != M[0] and q[1] != r.stand)   # (a phone draws neither the finest nor a shadow)
	return tiny(what)
## [mesh, like what it is drawn, its layers] each, too small to see (the zebra's too: ZebraArt.warm, 1.99.0)
static func tiny(what: Array) -> Array:
	var l: Array = []
	for lit: bool in [true, false]:
		for q: Array in what:
			var like: MeshInstance3D = q[1]; var m := MeshInstance3D.new(); m.mesh = q[0]; m.material_override = like.material_override; m.layers = q[2]; m.cast_shadow = like.cast_shadow; m.scale = Vector3.ONE * 0.001
			if lit: m.extra_cull_margin = 16384.0
			else: m.position.y = -600.0; RenderingServer.instance_set_ignore_culling(m.get_instance(), true)
			l.push_back(m)
	return l

class Rig:
	var e = null   # (its Enemies.Foe)
	var fx = null; var lab := false
	var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D = null   # (stand: what casts its shadow)
	var under: MeshInstance3D = null; var umat: ShaderMaterial = null; var spots := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])   # (the shade on the ground)
	var rng := RandomNumberGenerator.new()   # its own: how it looks never draws on the fights' numbers
	var lod := -1; var tick := 0; var shift := 0; var acc := 0.0; var clock := 0.0; var fresh := true   # (shift: not everyone further off is worked out in the same frame, 1.105.0)
	var phone := false   # (drawn on a phone: Enemies.phone)
	# the bones
	var lp := RhinoArt._lp   # (each joint from its parent's, at rest)
	var rot := PackedVector3Array(); var mov := PackedVector3Array(); var g: Array[Transform3D] = []; var rows := PackedVector4Array()
	var wound := Blood.Wounds.new()   # where the shots went in (1.99.0)
	# how it goes
	var last := Vector3.ZERO; var last_yaw := 0.0; var pace := 0.0; var fwd := 0.0; var push := 0.0; var turn := 0.0; var ph := 0.0
	var print_at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var print_yaw := PackedFloat32Array([0, 0, 0, 0]); var down := PackedFloat32Array([0, 0, 0, 0])   # (each foot's print, and how long it has stood, of a stride)
	var air := PackedFloat32Array([0, 0, 0, 0]); var air0 := PackedFloat32Array([1, 1, 1, 1]); var from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]   # (what is left of its swing, of a stride; where it left the ground)
	var gap := PackedFloat32Array([0, 0, 0, 0])   # (how far each leg is short of its foot)
	var foot: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var heel := PackedFloat32Array([0, 0, 0, 0]); var fold := PackedFloat32Array([0, 0, 0, 0]); var hang := PackedFloat32Array([0, 0, 0, 0])
	# what it is at
	var cur := PackedFloat32Array(); var tmp := PackedFloat32Array(); var mode := "stand"; var was_bs := ""; var was_st := ""; var was_wind := 0.0
	var hook := -1.0; var hook_k := 1.0; var rake := -1.0; var rake_leg := 0; var rakes := 0; var next_rake := 0.0; var shook := 0.0; var bump := 0.0
	var knelt := false; var skid := 0.0; var look := 0.0; var gaze := 0.0; var gaze_t := 0.0; var blink := -1.0; var next_blink := 1.0; var ear := PackedFloat32Array([0, 0, 0, 0]); var ear_to := PackedFloat32Array([0, 0]); var ear_t := 0.0
	var flick_tail := 0.0; var flick_side := 1.0; var next_flick := 2.0; var wind := 0.0; var lungs := 0.0; var chew := 0.0
	var sx := PackedFloat32Array(); var sv := PackedFloat32Array()
	# falling dead
	var fell := -1.0; var side := 1.0; var slide := Vector3.ZERO; var thud := false; var struck := Vector3.ZERO; var lie: Array[Vector3] = []
	var flash_on := false

	func gone() -> void: e = null
	func setup() -> void:
		rot.resize(NB); mov.resize(NB); rows.resize(NB * 3)
		for b in NB: g.push_back(Transform3D.IDENTITY)
		sx.resize(SK.size()); sv.resize(SK.size()); cur = (RhinoArt._pose.stand as PackedFloat32Array).duplicate(); tmp.resize(NP)
		clock = rng.randf() * 20.0; ph = rng.randf(); next_blink = rng.randf_range(0.5, 4.0); next_flick = rng.randf_range(0.5, 5.0); next_rake = rng.randf_range(0.5, 5.0)
		last = e.pos; last_yaw = e.yaw
		_afresh(); _put(0.0); _skin()

	## how far off it is: 0 close, 1, 2 far; and how finely it is drawn there (a phone never its finest mesh, as the toys')
	func band() -> int:
		var s: float = e.scale
		var d: float = e.dist * e.lens * Gfx.seem; return 0 if d < NEAR_R * s else (1 if d < MID_R * s else 2)
	func want_lod() -> int: return maxi(band(), 1 if phone else 0)

	## what casts its shadow: the stand-in while it casts at all (Enemies.cast_shadow), its own body never (as ZombieArt.Rig.shade),
	## nor the shade on the ground under it
	func shade() -> void:
		var on: bool = e.casts == 1 and tick > 1
		if mi.get_layer_mask_value(MoonShadow.CASTER): mi.set_layer_mask_value(MoonShadow.CASTER, false)
		if under.get_layer_mask_value(MoonShadow.CASTER): under.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := Gfx.stand_layers(on)
		if stand.layers != want: stand.layers = want
		if stand.visible != on: stand.visible = on

	func glow(kind: String) -> void:
		var f := kind == "flash"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 1.0 if f else 0.0)

	## each frame it is drawn (Enemies.update): its mesh by distance, and its bones (every frame up close, every other further
	## off, every third far off; not while it is well behind you)
	func sync(dt: float, cam: Transform3D) -> void:
		tick += 1; acc += dt; clock += dt
		shade()
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = RhinoArt.meshes()[lod]; stand.mesh = RhinoArt.meshes()[1 if lod == 0 else 2]
		if (tick + shift) % (band() + 1) != 0: return
		var to: Vector3 = (e.pos as Vector3) - cam.origin
		if to.dot(-cam.basis.z) < -5.0 and not fresh: return   # (behind you: it waits)
		fresh = false
		var real := acc; acc = 0.0; var st := minf(real, 0.1)
		_go(st, real); _mind(st, e.eyes(cam.origin)); _springs(st); _put(st); _skin(); _shade_ground(0.0); wound.age(mat, st)   # (eyes: Foe.gaze, 1.107.0)

	# ---- how it goes: the prints of its feet, and the feet in the air ----
	## where a foot stands beside the middle at this pace: nearer the middle line the faster it goes, and the hind feet under
	## the hips as soon as it goes (standing they are out behind them: the leg could not reach a print left further back)
	func _under(i: int) -> Vector2:
		var k := smoothstep(4.0, 12.0, pace)
		var s := 1.0 if i % 2 == 0 else -1.0
		return Vector2(s * lerpf(0.232, 0.15, k), lerpf(0.525, 0.545, k)) if i < 2 else Vector2(s * lerpf(0.19, 0.13, k), lerpf(lerpf(-1.12, -0.97, smoothstep(0.3, 2.2, pace)), -0.965, k))

	func _to_world(p: Vector3) -> Vector3:
		var c := cos(last_yaw) * float(e.scale); var s := sin(last_yaw) * float(e.scale)
		return Vector3(last.x + p.x * c + p.z * s, last.y + p.y * float(e.scale), last.z - p.x * s + p.z * c)
	func _to_own(p: Vector3) -> Vector3:
		var c := cos(last_yaw) / float(e.scale); var s := sin(last_yaw) / float(e.scale); var d := p - last
		return Vector3(d.x * c - d.z * s, d.y / float(e.scale), d.x * s + d.z * c)

	## all four feet put down where it stands (just made, moved in one go, or not seen for a while)
	func _afresh() -> void:
		for i in 4:
			var u := _under(i); print_at[i] = _to_world(Vector3(u.x, 0.0, u.y)); print_yaw[i] = last_yaw; air[i] = 0.0; down[i] = 0.0
			foot[i] = Vector3(u.x, ANKLE, u.y); heel[i] = 0.0; fold[i] = 0.0; hang[i] = 0.0

	func _go(dt: float, real: float) -> void:
		var p: Vector3 = e.pos; var yaw: float = float(e.yaw) + float(e.yaw_off); var sc: float = e.scale
		var d := p - last; var dy := wrapf(yaw - last_yaw, -PI, PI); last = p; last_yaw = yaw
		var c := cos(yaw); var s := sin(yaw); var r := maxf(real, 0.001) * sc
		var vf := (d.x * s + d.z * c) / r; var vl := (d.x * c - d.z * s) / r; var sp := sqrt(vf * vf + vl * vl); var w := dy / maxf(real, 0.001)
		if real > 0.4 or d.length_squared() > 9.0 or sp > 40.0:   # (moved in one go, or unseen a while)
			pace = 0.0 if sp > 40.0 else sp; fwd = 0.0 if sp > 40.0 else vf; push = 0.0; turn = 0.0; _afresh(); return
		pace = lerpf(pace, sp, 1.0 - exp(-dt * (20.0 if sp > pace else 9.0)))
		var f0 := fwd; fwd = lerpf(fwd, vf, 1.0 - exp(-dt * 16.0)); push = lerpf(push, (fwd - f0) / maxf(dt, 0.001), 1.0 - exp(-dt * 14.0)); turn = lerpf(turn, w, 1.0 - exp(-dt * 8.0))
		# its pace: the row of PACE it is at
		var k := 0
		while k < PACE.size() - 2 and float(PACE[k + 1][0]) < pace: k += 1
		var A: Array = PACE[k]; var B: Array = PACE[k + 1]; var t := clampf((pace - float(A[0])) / (float(B[0]) - float(A[0])), 0.0, 1.0)
		var reach := lerpf(A[1], B[1], t); var share := lerpf(A[2], B[2], t); var stride := reach / share
		var go := sp + absf(w) * 0.9; var moving := go > 0.12; var dph := go * dt / stride if moving else 0.0
		if not moving:   # standing: a foot left out of its place steps back under it
			for i in 4:
				if air[i] > 0.0: dph = dt / 0.95; break
				var u := _under(i); var q := _to_own(print_at[i])
				if Vector2(q.x - u.x, q.z - u.y).length() > 0.06: dph = dt / 0.95; break
		ph = fposmod(ph + dph, 1.0)
		var walk := 1.0 - smoothstep(2.6, 4.6, pace); var gal := smoothstep(5.8, 8.0, pace); var trot := 1.0 - walk - gal
		var lead := reach / (2.0 * maxf(go, 0.35))   # (half of how long a foot stands: it lands so far ahead)
		var raised := cur[REAR]
		# pulling up out of a run: all four feet out ahead of it, dug in and sliding, the dust flying on past them
		skid = lerpf(skid, 1.0 if mode == "brace" and vf > 2.6 else 0.0, 1.0 - exp(-dt * (22.0 if mode == "brace" and vf > 2.6 else 14.0)))
		if skid > 0.06 and raised < 0.04:
			for i in 4:
				var u := _under(i); var k2 := 1.0 - exp(-dt * 20.0)
				var to := Vector3(u.x * 1.25, ANKLE + 0.02, u.y + (0.30 if i == 0 else 0.20)) if i < 2 else Vector3(u.x * 1.35, ANKLE + 0.02, u.y + (0.42 if i == 2 else 0.30))
				foot[i] = foot[i].lerp(to, k2); heel[i] = lerpf(heel[i], -0.16, k2); fold[i] = lerpf(fold[i], 0.0, k2); hang[i] = lerpf(hang[i], 0.0, k2)
				print_at[i] = _to_world(Vector3(foot[i].x, 0.0, foot[i].z)); print_yaw[i] = yaw; air[i] = 0.0; down[i] = 0.0
				if fx != null and foot[i].y < ANKLE + 0.06 and rng.randf() < dt * 5.0 * minf(vf, 12.0): _dust(_to_world(Vector3(foot[i].x + rng.randf_range(-0.1, 0.1), 0.05, foot[i].z + 0.15)), Vector3(rng.randf_range(-0.9, 0.9), rng.randf_range(0.5, 1.5), rng.randf_range(0.2, 0.6) * vf), 1.1)
			ph = 0.86   # (the hind feet go first when it sets off again)
			return
		for i in 4:
			var kind := 0 if i < 2 else 1; var u := _under(i); var toe: float = TOE[kind]
			var land := Vector3(u.x + (vl + w * u.y) * lead, 0.0, u.y + (vf - w * u.x) * lead)
			if raised > 0.04 and kind == 0:   # the forehand thrown up with the horn: the forefeet hang under it, and come down with it
				if air[i] <= 0.0: air[i] = 1.0; air0[i] = 1.0; from[i] = foot[i]
				var hx := Vector3(u.x * 1.05, ANKLE + 0.27 * raised, u.y + 0.06 + (0.05 if i == 0 else -0.04)); foot[i] = from[i].lerp(hx, smoothstep(0.0, 0.35, raised)); from[i] = from[i].lerp(hx, 1.0 - exp(-dt * 10.0))
				fold[i] = 0.75 * raised * (1.0 if i == 0 else 0.8); hang[i] = smoothstep(0.0, 0.4, raised); heel[i] = 0.35 * raised
				if raised < 0.5 and hook > 0.3: air[i] = 0.001   # (coming down)
				continue
			if cur[KNEEL] > 0.03 and kind == 0:   # down on its knees: the forefeet folded back under it
				var kn := smoothstep(0.0, 0.85, cur[KNEEL]); var at := Vector3(u.x, ANKLE, u.y).lerp(Vector3(u.x * 0.96, 0.10, u.y + (-0.25 if i == 0 else -0.31)), kn); at.y += 0.10 * sin(PI * kn)
				foot[i] = foot[i].lerp(at, 1.0 - exp(-dt * 26.0)); fold[i] = 1.68 * kn; hang[i] = kn; heel[i] = 0.0; air[i] = 0.0; down[i] = 0.0; print_at[i] = _to_world(Vector3(foot[i].x, 0.0, foot[i].z)); print_yaw[i] = yaw
				if kn > 0.9 and not knelt: knelt = true; _tread(i, 0.8)
				continue
			if kind == 0: knelt = false
			if air[i] <= 0.0:
				var own := _to_own(print_at[i]); down[i] += dph
				var off := Vector2(own.x - u.x, own.z - u.y); var pr := fposmod(ph - lerpf(A[3 + i], B[3 + i], t), 1.0)
				if not moving: down[i] = maxf(down[i], 0.5)   # (stood a while: it may go as soon as its turn comes)
				var due := pr >= share and pr < 0.97 and (down[i] > share * 0.45 or pr > 0.8 and down[i] > share * 0.15) and (moving or off.length() > 0.05)
				var short := moving and gap[i] > 0.03 and own.z < u.y - 0.2   # (left so far behind that its leg does not reach it: it comes up, 1.99.0)
				if due or short or off.length() > reach * 0.72:   # (in the air till it is its turn to come down; much too early for that, a quick step, and the next one finds its turn: before 1.99.0 some never did)
					air[i] = clampf(1.0 - pr, 0.12, 1.0) if due or 1.0 - pr < (1.0 - share) * 1.6 else maxf(0.12, (1.0 - share) * 0.7); air0[i] = air[i]; from[i] = foot[i]
				else:   # standing: over its flat sole, then up over the toe as the leg goes behind
					var st := clampf(down[i] / maxf(share, 0.05), 0.0, 1.0) if moving else 0.0
					var a := smoothstep(0.55, 1.0, st) * lerpf(0.5, 0.95, gal) * clampf((u.y - own.z) / (reach * 0.4), 0.0, 1.0)
					a -= (1.0 - smoothstep(0.0, 0.16, st)) * 0.12 * clampf(pace / 3.0, 0.0, 1.0) if moving else 0.0
					heel[i] = a; hang[i] = 0.0; fold[i] = 0.0
					var ca := cos(a); var sa := sin(a)
					foot[i] = Vector3(own.x, maxf(0.0, own.y) + ANKLE * ca + toe * maxf(sa, 0.0) - 0.13 * minf(sa, 0.0), own.z + (toe + ANKLE * sa - toe * ca if a > 0.0 else 0.0))
					continue
			# in the air: on from where it left the ground, forward under the body, reaching out, and back to meet the ground
			air[i] -= maxf(dph, dt * 0.9)
			var q := clampf(1.0 - air[i] / air0[i], 0.0, 1.0)
			var h: float = SWING_H[kind][0] * walk + SWING_H[kind][1] * trot + SWING_H[kind][2] * gal; var fo: float = FOLD[kind][0] * walk + FOLD[kind][1] * trot + FOLD[kind][2] * gal
			if not moving: h *= 0.6; fo *= 0.6
			var back := minf(sp * air0[i] * stride / maxf(go, 0.35), 2.6) * signf(vf) if moving else 0.0
			var q2 := q * q; var q3 := q2 * q
			var h1 := 3.0 * q2 - 2.0 * q3; var m0 := (q3 - 2.0 * q2 + q) * -back * 0.45; var m1 := (q3 - q2) * -back * 0.5
			var lift := sin(PI * pow(q, 0.82))
			foot[i] = Vector3(lerpf(from[i].x, land.x, h1), lerpf(from[i].y, ANKLE + 0.012, h1) + h * lift, lerpf(from[i].z, land.z, h1) + m0 + m1)
			fold[i] = fo * pow(maxf(0.0, sin(PI * pow(q, 0.72))), 1.25)
			hang[i] = smoothstep(0.0, 0.18, q) * (1.0 - smoothstep(0.72, 1.0, q)); heel[i] = lerpf(heel[i], -0.12, smoothstep(0.5, 1.0, q)) if q > 0.5 else heel[i]
			if air[i] <= 0.0:   # down
				air[i] = 0.0; down[i] = 0.0; print_at[i] = _to_world(Vector3(foot[i].x, 0.0, foot[i].z)); print_yaw[i] = yaw
				_tread(i, 1.5 if hook > 0.3 and hook < 0.7 and kind == 0 else clampf(pace / 11.0, 0.0, 1.0))
		if rake >= 0.0: _rake(dt)

	## a forefoot raking the ground: up and forward, down, hard back along it, and home (the films' getting ready)
	func _rake(dt: float) -> void:
		rake += dt / RAKE_T; var i := rake_leg; var u := _under(i); var t := rake
		if air[i] > 0.0 or pace > 1.6 or mode in ["rush", "toss", "stun"]: rake = -1.0; return
		if t >= 1.0:
			rake = -1.0; heel[i] = 0.0; hang[i] = 0.0; fold[i] = 0.0; rakes -= 1
			if rakes > 0: rake = 0.0
			return
		var z := 0.0; var y := 0.0; var fo := 0.0; var hl := 0.0; var ha := 0.0
		if t < 0.3: var a := smoothstep(0.0, 0.3, t); z = 0.3 * a; y = 0.2 * sin(PI * a * 0.62); fo = 0.9 * sin(PI * a * 0.7); ha = sin(PI * a * 0.8)
		elif t < 0.4: var b := (t - 0.3) / 0.1; z = 0.3 - 0.04 * b; y = 0.187 * (1.0 - b * b); fo = 0.73 * (1.0 - b); hl = 0.2 * b
		elif t < 0.68:
			var c := (t - 0.4) / 0.28; c = c * c * (3.0 - 2.0 * c); z = 0.26 - 0.66 * c; y = 0.0; hl = 0.2 + 0.45 * c
			if fx != null and rng.randf() < dt * 26.0: _dust(_to_world(Vector3(u.x, 0.03, u.y + z + 0.1)), Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(0.5, 1.3), -rng.randf_range(1.4, 3.0)), 0.7)
		else: var h := (t - 0.68) / 0.32; z = lerpf(-0.4, 0.0, smoothstep(0.0, 1.0, h)); y = 0.13 * sin(PI * h); fo = 0.7 * sin(PI * h); ha = sin(PI * h); hl = 0.65 * (1.0 - h)
		var k := 1.0; var toe: float = TOE[0]
		foot[i] = Vector3(u.x, y + ANKLE * cos(hl) + toe * sin(hl), u.y + z + toe + ANKLE * sin(hl) - toe * cos(hl)) * Vector3(1.0, 1.0, k); heel[i] = hl; fold[i] = fo; hang[i] = ha

	## a foot come down: the dust, and the sound of it
	func _tread(i: int, k: float) -> void:
		if k < 0.3 or lod == 2 and e.dist > 60.0: return
		var at := _to_world(Vector3(foot[i].x, 0.04, foot[i].z + 0.08))
		if fx != null and k > 0.42:
			var drawn := 0.42 * maxf(fwd, 0.0)   # (some of it drawn along after it, so that at a gallop one cloud trails into the next: the films')
			var herd := 1.0 if fx.dust_live() < 180 else 0.45   # (many at once: each throws up less, the cloud over all of them as thick)
			for j in maxi(1, int((1.0 + (6.5 if i > 1 else 4.0) * k) * herd * (1.0 if lod == 0 else (0.7 if lod == 1 else 0.3)))): _dust(at + Vector3(rng.randf_range(-0.12, 0.12), 0.0, rng.randf_range(-0.12, 0.12)), Vector3(rng.randf_range(-0.9, 0.9), rng.randf_range(0.35, 1.2) * k, rng.randf_range(-0.9, 0.9) + rng.randf() * drawn), k)
		sv[S_UP] -= 0.16 * k; sv[S_BELLY] -= 1.1 * k; sv[S_EAR] -= 2.2 * k
		if e.dist < 34.0: RhinoArt.tread("rhino_step", minf(1.0, 0.25 + 0.75 * k), at)

	## a puff of the ground thrown up: on the savanna a tan cloud that swells and hangs behind it (the films'), on the
	## laboratory's floor a little pale dust
	func _dust(at: Vector3, own_v: Vector3, k: float) -> void:
		var c := cos(last_yaw); var s := sin(last_yaw); var v := Vector3(own_v.x * c + own_v.z * s, own_v.y, -own_v.x * s + own_v.z * c)
		var a := rng.randf_range(0.86, 1.0)
		if lab: fx.dust(at, v * 0.7, rng.randf_range(0.45, 0.9), 0.2, rng.randf_range(0.6, 1.0) * k, Color(0.72 * a, 0.72 * a, 0.7 * a, 0.2), rng.randf() * TAU)
		else: fx.dust(at, v, rng.randf_range(1.0, 2.0), 0.4, rng.randf_range(1.3, 2.5) * minf(k, 1.3), Color(0.8 * a, 0.67 * a, 0.48 * a, 0.36), rng.randf() * TAU, -0.14)

	# ---- what it is at ----
	## what the fight has it doing, as a pose to go to and how quickly; the hook begun as the horn goes up (Animals._rhino's
	## flick, a blow struck, the planks met)
	func _mind(dt: float, eye: Vector3) -> void:
		var bs: String = e.bs; var st: String = e.state; var rate := 5.0; var near: float = e.dist; var m := "stand"; var see := 0.0
		if hook >= 0.0:
			hook += dt
			if hook >= float(TOSS[TOSS.size() - 1][0]): hook = -1.0
		if e.fury and not e.caged:
			match bs:
				"rush": m = "rush"; rate = 7.0
				"brake": m = "brace"; rate = 11.0
				"flick", "recover":
					m = "trot"
					if bs == "flick" and was_bs != "flick": hook = 0.0; hook_k = 1.0; shook = 0.0
				"stun": m = "stun"; rate = 14.0
				"sback": m = "low"; rate = 5.0
				"sram": m = "rush"; rate = 7.0
				"swait": m = "trot" if pace > 3.0 else ("walk" if pace > 0.4 else "stand"); see = 0.4
				_:
					m = "trot" if pace > 3.2 else ("walk" if pace > 0.4 else "stand"); see = 0.8
					if e.los and e.charge_cd < 0.7 and near > 6.0 and near < 40.0 and bs == "seek": m = "come"; rate = 4.0   # (about to charge)
			if bs == "stun" and was_bs != "stun": _crash(1.0)
			if was_bs == "sram" and bs == "sgo" and pace > 2.0: _crash(0.5); hook = 0.045; hook_k = 0.55
		elif e.caged:
			if e.cstate == "lunge": m = "rush"; rate = 7.0
			elif pace > 0.4: m = "walk"
			else: see = 1.0 if near < 22.0 else 0.0
			if was_st == "lunge" and e.cstate != "lunge" and push < -6.0: _crash(0.45); hook = 0.06; hook_k = 0.45
			st = e.cstate
		elif e.release_t > 0.0: m = "low"; rate = 6.0; see = 0.5
		else:
			match st:
				"wander":
					if e.graze > 0.0 and pace < 0.5: m = "graze"; rate = 1.8
					else: m = "walk" if pace > 0.4 else "stand"
					if e.angry: see = 0.6
				"charge": m = "rush"; rate = 7.0
				"stun": m = "stun"; rate = 14.0
				"recover": m = "trot"
				_: m = "rush" if pace > 7.0 else ("trot" if pace > 3.2 else ("walk" if pace > 0.4 else "stand")); see = 0.8
			if st == "stun" and was_st != "stun": _crash(1.0)
			if e.windup > 0.0 and st != "charge": m = "brace"; rate = 16.0
			if was_wind > 0.0 and e.windup <= 0.0: hook = 0.045; hook_k = 0.75; shook = 0.0
			if st == "charge" and e.hit_done and not was_hit: hook = 0.06; hook_k = 0.85; shook = 0.0
		if e.kneel_t > 0.0: m = "kneel"; rate = 11.0
		if e.hold_t > 0.0: m = "stun"; rate = 10.0
		was_bs = bs; was_st = st; was_wind = e.windup; was_hit = e.hit_done; mode = m
		# getting ready: a forefoot rakes the ground, and the head sinks for it (let out, shut in and you near, waiting at the tower)
		if m in ["stand", "low"] and rake < 0.0 and pace < 0.3 and hook < 0.0:
			next_rake -= dt * (6.0 if m == "low" else (1.0 if (near < 11.0 and (e.caged or e.fury)) else 0.0))
			if next_rake <= 0.0: next_rake = rng.randf_range(4.0, 9.0); rake = 0.0; rake_leg = rng.randi() % 2; rakes = rng.randi_range(1, 3); RhinoArt.tread("rhino_snort", 0.8, _to_world(Vector3(0, 0.6, 2.0)))
		if rake >= 0.0 and m == "stand": m = "low"; rate = 4.0
		var P: PackedFloat32Array = RhinoArt._pose[m]; var k := 1.0 - exp(-dt * rate)
		for i in NP: cur[i] += (P[i] - cur[i]) * k
		cur[P_TAIL] += (P[P_TAIL] - cur[P_TAIL]) * k * -0.5   # (the tail goes up and comes down slower)
		if hook >= 0.0:   # the hook takes over, and lets go again at its end
			RhinoArt.toss_at(hook, tmp); var w := hook_k * smoothstep(-0.02, 0.05, hook) * (1.0 - smoothstep(0.75, 1.2, hook)); var full := w if hook_k < 1.0 else minf(1.0, w)
			for i in NP: cur[i] = lerpf(cur[i], tmp[i], full)
			if hook > 0.5 and shook == 0.0: shook = 1.0
		shook = maxf(0.0, shook - dt * 1.5) if shook > 0.0 and hook > 0.5 or hook < 0.0 else shook
		# where it looks: at you once it minds you, else about
		gaze_t -= dt
		if gaze_t <= 0.0: gaze_t = rng.randf_range(1.5, 5.0); gaze = rng.randf_range(-0.35, 0.35) if m == "stand" else rng.randf_range(-0.12, 0.12)
		var to := eye - last; var want := gaze
		if see > 0.0: want = lerpf(gaze, clampf(wrapf(atan2(to.x, to.z) - last_yaw, -PI, PI), -0.62, 0.62), see)
		if m in ["rush", "brace", "come"] or hook >= 0.0: want = clampf(wrapf(atan2(to.x, to.z) - last_yaw, -PI, PI), -0.16, 0.16)
		if m == "graze": want = 0.12 * sin(clock * 0.7)
		look = lerpf(look, want + clampf(turn * 0.1, -0.22, 0.22), 1.0 - exp(-dt * 3.2))
		# blinking; the ears turning about; the tail swung at flies
		next_blink -= dt
		if next_blink <= 0.0: next_blink = rng.randf_range(1.6, 5.5); blink = 0.0
		if blink >= 0.0: blink += dt / 0.2; blink = -1.0 if blink >= 1.0 else blink
		ear_t -= dt
		if ear_t <= 0.0: ear_t = rng.randf_range(0.4, 2.2); var j := rng.randi() % 2; ear_to[j] = rng.randf_range(-0.55, 0.45); ear_to[1 - j] = lerpf(ear_to[1 - j], ear_to[j], 0.3)
		for j in 2: ear[j] = lerpf(ear[j], ear_to[j] * (1.0 - absf(cur[P_EAR])), 1.0 - exp(-dt * 9.0))
		next_flick -= dt
		if next_flick <= 0.0: next_flick = rng.randf_range(1.0, 4.5); flick_tail = 1.0; flick_side = -flick_side
		flick_tail = maxf(0.0, flick_tail - dt * 1.4)
		# its breath: slow at rest, deep and quick after a run
		wind = lerpf(wind, clampf(pace / 10.0, 0.0, 1.0), 1.0 - exp(-dt * (1.2 if pace > 3.0 else 0.25))); lungs += dt * lerpf(1.7, 7.0, wind); chew += dt * 8.5
	var was_hit := false

	## run into something that does not give: it stops dead, the neck driven in, the dust jumping off it
	func _crash(k: float) -> void:
		sv[S_ON] -= 2.6 * k; sv[S_NOD] += 2.2 * k; sv[S_HEAD] += 6.5 * k; sv[S_HYAW] += rng.randf_range(2.5, 4.5) * k * (1.0 if rng.randf() < 0.5 else -1.0); sv[S_ROLL] += rng.randf_range(-1.6, 1.6) * k; sv[S_EAR] += 6.0 * k; sv[S_BELLY] += 1.6 * k

	func _springs(dt: float) -> void:
		var n := int(ceil(dt / 0.017)); var h := dt / maxf(1.0, n)
		var push_n := clampf(-push * 0.0036, -0.075, 0.06); var lean := clampf(-turn * pace * 0.011, -0.11, 0.11)   # (setting off lifts the forehand, braking drops it; leaning into a turn)
		for k in n:
			for i in SK.size():
				var to := push_n if i == S_NOD else (lean if i == S_ROLL else 0.0)
				sv[i] += (SK[i] * (to - sx[i]) - SD[i] * sv[i]) * h; sx[i] += sv[i] * h

	# ---- the bones ----
	func _b(b: int) -> void:
		g[b] = g[PARENT[b]] * Transform3D(Basis.from_euler(rot[b], EULER_ORDER_ZYX), lp[b] + mov[b])

	func _put(_dt: float) -> void:
		var walk := smoothstep(0.2, 1.4, pace) * (1.0 - smoothstep(2.8, 4.8, pace)); var gal := smoothstep(5.8, 8.0, pace); var trot := smoothstep(2.8, 4.8, pace) * (1.0 - gal)
		var a := TAU * ph; var br := sin(lungs)
		var nod := cur[NOD] + sx[S_NOD] + gal * -0.05 * cos(a - 0.75) + trot * 0.008 * sin(2.0 * a)
		var up := cur[UP] + sx[S_UP] + walk * -0.010 * cos(2.0 * (a - 0.9)) + trot * -0.03 * cos(2.0 * (a - 1.15)) + gal * -0.045 * cos(a - 2.15) + 0.002 * br
		var roll := cur[ROLL] + sx[S_ROLL] + walk * 0.022 * sin(a + 0.4) + trot * 0.012 * sin(a)
		var yaw := sx[S_TURN] + walk * 0.024 * sin(a) + gal * 0.012 * sin(a)
		var bend := gal * cos(a + 0.4)   # (+ gathered, the hind feet reaching in under it; - stretched out)
		if mode == "stun": roll += 0.05 * sin(clock * 9.0) * cur[P_LID]
		var B := Basis.from_euler(Vector3(nod, yaw, roll), EULER_ORDER_YXZ)
		var root := Transform3D(B, MIDDLE + Vector3(walk * 0.014 * sin(a + 0.4), up, cur[ON] + sx[S_ON]) - B * MIDDLE)
		g[PELVIS] = root * Transform3D(Basis(Vector3.RIGHT, -0.055 * bend), REST[PELVIS])
		rot[LOIN] = Vector3(cur[P_LOIN] + 0.085 * bend, walk * -0.02 * sin(a), 0.0); rot[CHEST] = Vector3(cur[P_CHEST] + 0.055 * bend, walk * -0.024 * sin(a), walk * -0.02 * sin(a + 0.4)); _b(LOIN); _b(CHEST)
		# the neck and head: what the trunk does is mostly taken back, so the head goes on level (the films')
		var give := (nod + rot[LOIN].x + rot[CHEST].x - 0.055 * bend - cur[NOD] - cur[P_LOIN] - cur[P_CHEST]) * -0.8
		var bob := walk * 0.035 * cos(2.0 * (a - 0.5)) + trot * 0.022 * cos(2.0 * (a - 0.9)) + gal * 0.05 * cos(a - 3.3)
		var chewing := 1.0 if mode == "graze" else 0.0
		var shake := shook * shook * sin(clock * 23.0) * 0.17
		rot[NECK1] = Vector3(cur[P_N1] + give * 0.45 + bob * 0.5 + sx[S_HEAD] * 0.35 + 0.004 * br, look * 0.34 + sx[S_HYAW] * 0.3 - yaw * 0.5, 0.0)
		rot[NECK2] = Vector3(cur[P_N2] + give * 0.35 + bob * 0.3 + sx[S_HEAD] * 0.3, look * 0.33 + sx[S_HYAW] * 0.3 + shake * 0.35, shake * 0.4)
		rot[HEAD] = Vector3(cur[P_HEAD] + give * 0.2 + bob * 0.2 + sx[S_HEAD] * 0.35, look * 0.33 + sx[S_HYAW] * 0.4 + shake * 0.65, shake * 0.9 - roll * 0.7)
		rot[JAW] = Vector3(clampf(cur[P_JAW] + chewing * 0.04 * (1.0 + sin(chew)) + 0.012 * wind * (1.0 + br), 0.0, 0.14), chewing * 0.05 * sin(chew + 0.8), 0.0)
		for b in [NECK1, NECK2, HEAD]: _b(b)
		var under := 0.0; var h: Transform3D = g[HEAD]   # (its nose, chin and horn never into the ground: the neck gives as much as it must)
		for q: Vector3 in NOSE:
			var w := h * (q - (REST[HEAD] as Vector3)); var deep := 0.03 - w.y
			if deep > 0.0: under = maxf(under, deep / maxf(0.5, w.z - g[NECK1].origin.z))
		if under > 0.0: rot[NECK1].x -= under * 1.04; _b(NECK1); _b(NECK2); _b(HEAD)
		_b(JAW)
		# the belly swings after the trunk
		rot[BELLY] = Vector3(sx[S_BELLY] * 0.5, 0.0, clampf(-sx[S_ROLL] * 0.6, -0.1, 0.1)); mov[BELLY] = Vector3(0.0, clampf(sx[S_BELLY], -0.07, 0.07), 0.0); _b(BELLY)
		_tail(a, walk + trot, gal); _face()
		for i in 4: _leg(i)

	func _tail(a: float, trot: float, gal: float) -> void:
		var up := cur[P_TAIL]; var fl := flick_tail * flick_tail * (3.0 - 2.0 * flick_tail); var sw := sx[S_TAIL] + 0.06 * sin(clock * 1.3) + trot * 0.12 * sin(a) + gal * 0.10 * sin(a)
		var w := fl * flick_side * sin((1.0 - flick_tail) * 9.0) * 0.75; var lift := sx[S_LIFT]
		# hanging: it follows the rump; up: out behind and curled over
		rot[TAIL1] = Vector3(1.0 * up + lift * 0.4 + 0.03 * gal * cos(a), (sw * 0.5 + w * 0.5) * up, (sw * 0.5 + w * 0.45) * (1.0 - up)); rot[TAIL2] = Vector3(1.05 * up + lift * 0.3, (sw * 0.4 + w * 0.4) * up, (sw * 0.45 + w * 0.5) * (1.0 - up))
		rot[TAIL3] = Vector3(1.0 * up + lift * 0.3 + 0.08 * gal * cos(a - 0.8), 0.0, sw * 0.4 + w * 0.6); rot[TAIL4] = Vector3(0.85 * up + lift * 0.3 + 0.14 * gal * cos(a - 1.5), 0.0, sw * 0.4 + w * 0.7)
		for b in [TAIL1, TAIL2, TAIL3, TAIL4]: _b(b)

	func _face() -> void:
		var bk := cur[P_EAR]; var shut := cur[P_LID]
		if blink >= 0.0: shut = maxf(shut, sin(PI * blink))
		for j in 2:
			var s := 1.0 if j == 0 else -1.0; var b := EAR + RIGHT * j
			# (pricked: turned to the front; back: laid along the neck, its mouth turned out and down)
			rot[b] = Vector3((-0.62 * maxf(bk, 0.0) + 0.14 * maxf(-bk, 0.0)) + sx[S_EAR] * 0.12, s * (0.55 * maxf(bk, 0.0) - 0.18 * maxf(-bk, 0.0)) + s * ear[j], s * (-0.1 * maxf(bk, 0.0) + sx[S_EAR] * 0.05)); _b(b)
			var l := LID + RIGHT * j
			g[l] = g[HEAD] * Transform3D(Basis(LID_AX * Vector3(1.0, s, s), LID_SHUT * shut), lp[l])

	## one leg: from its top joint to where its fetlock is (foot[i], in the body's frame), the elbow or the stifle bent as the
	## distance asks, the knee or the hock folded by the step
	func _leg(i: int) -> void:
		var hind := i >= 2; var o := RIGHT * (i % 2); var F := foot[i]; var k := fold[i]
		var top: int; var mid: int; var low: int; var ft: int; var h1: int; var h2: int; var base: Transform3D
		if hind: top = THIGH + o; mid = SHANK + o; low = META + o; ft = HFOOT + o; h1 = STIF + o; h2 = HOCK + o; base = g[PELVIS]; mov[top] = Vector3.ZERO
		else:
			top = HUM + o; mid = FORE + o; low = CAN + o; ft = FFOOT + o; h1 = ELB + o; h2 = CAR + o
			var sc := SCAP + o; var z := F.z - 0.515   # the shoulder blade swings with the leg, and rides up over a foot that stands
			rot[sc] = Vector3(clampf(-z * 0.3, -0.2, 0.2), 0.0, 0.0); mov[sc] = Vector3(0.0, 0.018 * (1.0 - hang[i]) * clampf(pace, 0.0, 1.0) - 0.01 * hang[i], 0.0); _b(sc); base = g[sc]
		var d := base.affine_inverse() * F - lp[top] - mov[top]
		var A: Vector3 = lp[mid]; var B: Vector3 = lp[low]; var C: Vector3 = lp[ft]
		var rx := A.x + B.x + C.x; var dx := d.x - rx; var y := -sqrt(d.y * d.y + dx * dx); var z2 := d.z
		if hind: k = -k
		var ck := cos(k); var sk := sin(k); var by := B.y + C.y * ck - C.z * sk; var bz := B.z + C.y * sk + C.z * ck
		var l1 := sqrt(A.y * A.y + A.z * A.z); var l2 := sqrt(by * by + bz * bz); var short := sqrt(y * y + z2 * z2) - (l1 + l2) * 0.998
		if short > 0.0 and cur[KNEEL] < 0.03:   # (a leg a little short of its foot: the shoulder blade, or the hip, goes after it, 1.99.0)
			var jo := top if hind else SCAP + o; mov[jo] += (g[PELVIS if hind else CHEST].basis.inverse() * (F - base * lp[top])).normalized() * minf(short, GLIDE)
			if not hind: _b(jo); base = g[jo]
			d = base.affine_inverse() * F - lp[top] - mov[top]; dx = d.x - rx; y = -sqrt(d.y * d.y + dx * dx); z2 = d.z
		var t := clampf(sqrt(y * y + z2 * z2), absf(l1 - l2) + 0.02, (l1 + l2) * 0.998)
		var gam := acos(clampf((t * t - l1 * l1 - l2 * l2) / (2.0 * l1 * l2), -1.0, 1.0)) * (1.0 if hind else -1.0)
		var up_a := atan2(A.z, A.y); var th2 := wrapf(up_a + gam - atan2(bz, by), -PI, PI)
		var c2 := cos(th2); var s2 := sin(th2); var ey := A.y + by * c2 - bz * s2; var ez := A.z + by * s2 + bz * c2
		var th1 := wrapf(atan2(z2, y) - atan2(ez, ey), -PI, PI)
		rot[top] = Vector3(th1, 0.0, atan2(dx, -d.y)); rot[h1] = Vector3(th2 * 0.5, 0.0, 0.0); rot[mid] = Vector3(th2, 0.0, 0.0); rot[h2] = Vector3(k * 0.5, 0.0, 0.0); rot[low] = Vector3(k, 0.0, 0.0)
		_b(top); _b(h1); _b(mid); _b(h2); _b(low)
		# the foot: flat on the ground as it stands (rolling up over its toe), hanging back from the leg in the air
		var bb := g[low].basis; var lean := atan2(-bb.z.y, bb.z.z); var turned := clampf(wrapf(print_yaw[i] - last_yaw, -PI, PI), -0.5, 0.5) if air[i] <= 0.0 else 0.0
		var droop := 0.42 - 0.25 * k if hind else lerpf(0.42 + 0.25 * k, wrapf(2.6 - lean, -PI, PI), cur[KNEEL])   # (knelt: the foot laid back on its front, the sole up)
		rot[ft] = Vector3(lerpf(wrapf(heel[i] - lean, -PI, PI), droop, hang[i]), turned, 0.0); _b(ft); gap[i] = g[ft].origin.distance_to(F)

	## the bones' matrices out to the shader, and the bullets' ball for its head to where the head is
	func _skin() -> void:
		for b in NB:
			var q: Transform3D = g[b]; var bs := q.basis; var X := bs.x; var Y := bs.y; var Z := bs.z; var o := q.origin - bs * (REST[b] as Vector3); var k := b * 3
			rows[k] = Vector4(X.x, Y.x, Z.x, o.x); rows[k + 1] = Vector4(X.y, Y.y, Z.y, o.y); rows[k + 2] = Vector4(X.z, Y.z, Z.z, o.z)
		mat.set_shader_parameter("bones", rows)
		mat.set_shader_parameter("breath", lerpf(0.006, 0.016, wind) * (0.5 + 0.5 * sin(lungs)) if fell < 0.0 else 0.0)
		if fell < 0.0 and not (e.parts as Array).is_empty(): e.parts[0].o = g[HEAD] * (SKULL - (REST[HEAD] as Vector3))

	## the shade on the ground under its trunk and its feet (over: how far it lies on its side, 0..1)
	func _shade_ground(over: float) -> void:
		var far: float = float(e.dist) * float(e.lens) / float(e.scale); var on: bool = far < MID_R and tick > 1
		if under.visible != on: under.visible = on
		if not on: return
		var a: Vector3 = g[PELVIS].origin; var b: Vector3 = g[CHEST].origin; var m := (a + b) * 0.5
		spots[0] = Vector4(m.x, m.z + 0.12, (0.5 if lab else 0.42) * clampf(1.75 - 0.7 * m.y, 0.6, 1.3), over)
		for i in 4:
			var ft: Vector3 = g[(FFOOT if i < 2 else HFOOT) + RIGHT * (i % 2)].origin
			spots[i + 1] = Vector4(ft.x, ft.z + 0.05, 0.62 * clampf(1.0 - (ft.y - ANKLE - 0.01) / 0.2, 0.0, 1.0) * (1.0 - over), 0.0)
		umat.set_shader_parameter("at", spots); umat.set_shader_parameter("dark", 1.0 - smoothstep(MID_R * 0.72, MID_R, far))

	## a shot has struck it (Enemies.damage): it starts, its head jerks away, the skin shivers
	## (1.99.0: and the wound where the shot's line meets its hide; gives back where that is, in the world: the blood leaves it there)
	func hit(at: Vector3, dir: Vector3, weak: bool, dmg: float, _fx) -> Vector3:
		var k := clampf(dmg / 60.0, 0.25, 1.0); var own := _to_own(at); var c := cos(last_yaw); var s := sin(last_yaw); var dl := dir.x * c - dir.z * s; var df := dir.x * s + dir.z * c
		struck = Vector3(dl, 0.0, df)
		sv[S_ROLL] += -dl * 0.5 * k; sv[S_TURN] += dl * signf(own.z) * 0.45 * k; sv[S_ON] += df * 0.3 * k; sv[S_BELLY] += rng.randf_range(-0.7, 0.7) * k; sv[S_EAR] += rng.randf_range(-3.0, 3.0) * k
		if weak or own.z > 1.0: sv[S_HEAD] -= 2.6 * k; sv[S_HYAW] += dl * 3.4 * k; blink = 0.0
		else: sv[S_HEAD] -= 0.9 * k
		var way := Vector3(dl, dir.y, df)
		if way.length_squared() < 0.5: return at
		var q := Blood.meet(FLESH, EAR, RIGHT, REST, g, own - way * 1.6, way)
		if q.is_empty(): return at
		var b: int = q[0]; var inv: Transform3D = g[b].affine_inverse()
		wound.add(mat, inv * (q[1] as Vector3) + (REST[b] as Vector3), (inv.basis * way).normalized(), clampf(0.026 + 0.0004 * dmg, 0.03, 0.058))
		return _to_world(q[1])

	# ---- its death ----
	## it goes down on its side (Enemies.update_dying, each frame): its forelegs give, it ploughs on if it was running, rolls
	## over away from the shot, its head last; and lies there till it sinks
	func fall(dt: float, cam: Transform3D) -> void:
		clock += dt; tick += 1; shade(); wound.age(mat, dt)
		if fell < 0.0:
			fell = 0.0; rake = -1.0; hook = -1.0; thud = false
			side = -signf(struck.x) if absf(struck.x) > 0.25 else (1.0 if rng.randf() < 0.5 else -1.0)   # (+: down on its right side, its left up)
			var c := cos(last_yaw); var s := sin(last_yaw); var v := clampf(fwd, -2.0, 9.5) * 0.85; slide = Vector3(s * v, 0.0, c * v); slid = v
			lie.clear()
			for b in NB: lie.push_back(rot[b])
			lod = -1
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = RhinoArt.meshes()[lod]; stand.mesh = RhinoArt.meshes()[1 if lod == 0 else 2]
		fell += dt
		if slide.length_squared() > 0.01:   # ploughing on, the walls and crates in its way as ever
			var sp := slide.length(); var on := maxf(0.0, sp - (6.0 if fell < 0.35 else 17.0) * dt); slide *= on / sp
			e.pos = Phys.move_xz(e.pos, slide.x * dt, slide.z * dt, float(e.R) * 0.8, e.H, 0.0)[0]
			if fx != null and rng.randf() < dt * 34.0 and fell > 0.12: last = e.pos; _dust(_to_world(Vector3(rng.randf_range(-0.6, 0.6), 0.05, rng.randf_range(0.2, 1.5))), Vector3(rng.randf_range(-1.6, 1.6), rng.randf_range(0.6, 1.8), rng.randf_range(-0.5, 1.6)), 1.2)
		last = e.pos; e.g.position = e.pos; e.g.rotation = Vector3(0, last_yaw, 0)
		if fell > 1.75:   # (it lies still, till it sinks)
			if fell > 2.6 and under.visible: umat.set_shader_parameter("dark", 1.0 - smoothstep(2.6, 3.15, fell)); under.visible = fell < 3.15
			return
		var give := smoothstep(0.0, 0.3, fell); var t := clampf((fell - 0.16) / 0.5, 0.0, 1.0); var over := t * t
		if t >= 1.0: over = 1.0 - 0.05 * sin(clampf((fell - 0.66) / 0.24, 0.0, 1.0) * PI)
		if t >= 1.0 and not thud:   # the ground meets it
			thud = true; RhinoArt.tread("rhino_fall", 1.0, e.pos); sv[S_BELLY] += 1.4
			if fx != null:
				for j in 14: var z := rng.randf_range(-1.3, 1.6); _dust(_to_world(Vector3(-side * rng.randf_range(0.6, 1.2), 0.06, z)), Vector3(-side * rng.randf_range(0.6, 2.6), rng.randf_range(0.3, 1.1), rng.randf_range(-0.7, 0.7)), 1.25)
		_springs(dt)
		var nod := 0.16 * give * (1.0 - over) + 0.05 * clampf(slid / 9.0, 0.0, 1.0) * give
		var B := Basis.from_euler(Vector3(nod, 0.10 * side * over, side * 1.5 * over), EULER_ORDER_YXZ)
		var mid := MIDDLE + Vector3(-side * 0.52 * over, lerpf(-0.30 * give, 0.615 - MIDDLE.y, over) + absf(sx[S_BELLY]) * 0.1, 0.0)
		g[PELVIS] = Transform3D(B, mid - B * MIDDLE) * Transform3D(Basis.IDENTITY, REST[PELVIS])
		var k := smoothstep(0.0, 0.62, fell); var late := smoothstep(0.35, 1.05, fell); var flop := smoothstep(0.5, 0.95, fell)
		for b in NB:
			if b == PELVIS: continue
			var r: Vector3 = lie[b]; rot[b] = r.lerp(_lying(b), k if b >= SCAP and b != EAR + RIGHT and b != LID + RIGHT else late); mov[b] = mov[b] * (1.0 - k)
		# the head comes down last, and rolls to rest
		rot[NECK1] += Vector3(0.0, -side * 0.16 * flop, 0.0); rot[NECK2] += Vector3(0.0, -side * 0.15 * flop, 0.0); rot[HEAD] += Vector3(0.05 * flop, -side * 0.12 * flop, side * 0.10 * flop)
		mov[BELLY] = Vector3(-side * clampf(0.03 * over + sx[S_BELLY] * 0.5, -0.05, 0.06), 0.0, 0.0)
		for b in range(1, NB):
			if b == LID or b == LID + RIGHT: var sg := 1.0 if b == LID else -1.0; g[b] = g[HEAD] * Transform3D(Basis(LID_AX * Vector3(1.0, sg, sg), LID_SHUT * smoothstep(0.3, 1.0, fell)), lp[b])
			else: _b(b)
		_skin(); _shade_ground(over)

	## how each bone lies on the ground: the legs out from it, the upper pair let down toward the ground
	func _lying(b: int) -> Vector3:
		var o := b - RIGHT if b >= EAR + RIGHT else b; var s := 1.0 if b < EAR + RIGHT else -1.0; var upper := s * side > 0.0
		match o:
			LOIN: return Vector3(0.03, 0.0, 0.0)
			CHEST: return Vector3(0.05, 0.0, 0.0)
			NECK1: return Vector3(-0.06, 0.0, 0.0)
			NECK2: return Vector3(-0.08, 0.0, 0.0)
			HEAD: return Vector3(-0.10, 0.0, 0.0)
			JAW: return Vector3(0.08, 0.0, 0.0)
			TAIL1: return Vector3(0.25, 0.0, -side * 0.35)
			TAIL2, TAIL3, TAIL4: return Vector3(0.1, 0.0, -side * 0.25)
			EAR: return Vector3(-0.3, s * 0.2, 0.0)
			SCAP: return Vector3(-0.05, 0.0, -s * 0.05 if upper else 0.0)
			HUM: return Vector3(-0.12, 0.0, -s * 0.24) if upper else Vector3(-0.34, 0.0, s * 0.03)
			ELB: return Vector3(-0.14, 0.0, 0.0) if upper else Vector3(-0.05, 0.0, 0.0)
			FORE: return Vector3(-0.28, 0.0, 0.0) if upper else Vector3(-0.1, 0.0, 0.0)
			CAR: return Vector3(0.28, 0.0, 0.0) if upper else Vector3(0.12, 0.0, 0.0)
			CAN: return Vector3(0.56, 0.0, 0.0) if upper else Vector3(0.24, 0.0, 0.0)
			FFOOT: return Vector3(0.35, 0.0, 0.0)
			THIGH: return Vector3(-0.1, 0.0, -s * 0.26) if upper else Vector3(0.14, 0.0, s * 0.03)
			STIF: return Vector3(0.1, 0.0, 0.0)
			SHANK: return Vector3(0.2, 0.0, 0.0)
			HOCK: return Vector3(-0.1, 0.0, 0.0)
			META: return Vector3(-0.2, 0.0, 0.0)
			HFOOT: return Vector3(0.3, 0.0, 0.0)
		return Vector3.ZERO
	var slid := 0.0

## a footfall, a snort, the fall: played with their own takes (nothing from the fights' random numbers); footfalls no closer
## together than the ear parts them however many rhinos run, and only while half the voices are free: never at a shot's cost
static func tread(name: String, gain: float, at: Vector3) -> void:
	if name == "rhino_step":
		var now := Time.get_ticks_msec() * 0.001
		if now - _step_at < 0.055 or Snd.spare() < 6: return
		_step_at = now
	Snd.play(name, gain, at, true)
