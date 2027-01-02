class_name PatrolArt
extends RefCounted
## Stage 4's 격투 순찰 로봇 (1.107.0, the owner's: "순찰로봇을 이렇게 바꿔. 사진을 최고화질로 3D모델로 만들고 동영상처럼
## 이펙트가 나게 해. 이제 이름은 격투 순찰 로봇이다.", with two sheets of pictures and a film to go by): a robot built like a man, in
## white shells over dark joints, bare pistons and hoses, two blue lights for eyes. Its shape and its paint are tools/patrol's
## (measured on the pictures; five meshes by distance and three pictures in art/patrol), how it stands, boxes and kicks are the
## film's, put to the fight's own time (CLIPS below).
## One mesh a robot, posed here: a pose is a row of 44 numbers (where its hips, feet and fists are, how it is turned), and the
## bones between are worked out from it (Rig.put), so that a foot that is down stays where it is. Its pistons are aimed and its
## fingers shut in the shader, from the bones' moves alone. The metal and the paint show the ship's own lamps (DroneArt.HALL_GLSL).
## All of it only shows: where it goes, whom it strikes and when stay with Robots, and nothing here draws on the fights'
## random numbers. (One thing follows the picture: the balls the bullets meet go with its body: Rig.balls)

const NB := 23
const PELVIS := 0; const CHEST := 1; const NECK := 2; const HEAD := 3; const PAD := 5; const UARM := 6; const FARM := 7; const HAND := 8; const THIGH := 9; const KNEE := 10; const SHIN := 11; const FOOT := 12; const TOE := 13; const SIDE := 9   # (the right one's: 9 more)
const LOD_R := [4.0, 10.0, 22.0, 40.0]   # how far off each finer mesh is drawn (m)
const HIP_Y := 1.00425               # how high its hips are as it stands straight
const HEEL := Vector3(0.0, -0.1031, -0.045)   # the back of its heel, from its ankle

# ---- a pose: a row of numbers (metres and degrees, in its own axes: +z ahead, +x its left; a right limb's mirrored: x out) ----
const P := 0       # its hips: x, how high, z; turned (to its left), bent forward, leaning (to its left)
const C := 6       # its chest: turned, bent forward, leaning (not as the hips are, but as you see it)
const H := 9       # its head: the same
const FL := 12     # a foot: where its ankle is (x out, y above where it is as it stands, z), turned out, its heel up (on the ball of the foot; in the air: its toes pointed), tipped out, 1 down on the floor or 0 hanging from the shin, the knee turned out
const FR := 20
const AL := 28     # a hand: where its wrist is from the middle of the shoulders, in the chest's own axes (x out, y, z ahead); the elbow raised out, the fist turned (palm down 90), bent in, shut (0..1)
const AR := 35
const EYES := 42   # how bright its eyes are
const HOT := 43    # how much it steams
const NP := 44

## its skin (the fourth mesh's), a net for each bone that carries some of it: where a bullet meets it (Rig._mark)
static var _skin := {}
static func skin() -> Dictionary:
	if _skin.is_empty():
		var a := (meshes()[3] as ArrayMesh).surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var c: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM0]; var n: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var by := {}
		for k in range(0, n.size(), 3):
			var i := n[k]; var b := int(c[i * 4] + 0.5) if c[i * 4 + 2] < 0.5 else int(c[i * 4 + 1] + 0.5)
			if absf(c[i * 4 + 3]) > 0.5 or b in [HAND, HAND + SIDE]: continue   # (its pistons and its fingers: the shader moves those)
			if not by.has(b): by[b] = PackedVector3Array()
			for j in 3: by[b].push_back(v[n[k + j]])
		for b: int in by:
			var t := TriangleMesh.new()
			if t.create_from_faces(by[b]): _skin[b] = t
	return _skin

## how much of that is drawn at each step of the computer's quality ladder (the owner's: lighter as the quality goes down; as
## QueenArt.WEIGHT): the finest of its meshes, and how far off LOD_R's lines are, a share of it. Below 낮음 and 낮음 (a phone too:
## the fourth, with one colour for each of its pieces, and the lightest from 10 and 20 m on), 보통 and 높음 (the second: beside it no
## eye finds what the first has more), the three steps above it,
## 매우 높음 and 최고
const WEIGHT := [[3, 0.25], [3, 0.5], [1, 0.5], [1, 1.0], [0, 0.5], [0, 1.0]]
static func weight(step: int) -> Array: return WEIGHT[0 if step < 0 else (step + 1 if step < 3 else (4 if step < 6 else 5))]
## what the bullets meet (Rig.balls moves them): its head, its chest, its belly, its thighs, its shins
static func parts() -> Array:
	var l := [{"o": Vector3(0, 1.82, 0), "r": 0.165, "mult": 1.0, "weak": true, "bomb": false}, {"o": Vector3(0, 1.41, 0), "r": 0.275, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, 1.0, 0), "o2": Vector3(0, 1.26, 0), "r": 0.20, "mult": 0.9, "weak": false, "bomb": false}]
	for q: Array in [[1.0, 0.56, 0.115], [0.56, 0.1, 0.095]]:
		for x: float in [0.13, -0.13]: l.push_back({"o": Vector3(x, q[0], 0), "o2": Vector3(x, q[1], 0), "r": q[2], "mult": 0.7, "weak": false, "bomb": false})
	return l

static var rag0: Array[Basis] = []   # (the chest's and the hips' own axes at rest, turned back: Rig.put_rag)
static var _meshes: Array = []; static var _shader: Shader = null; static var _made := 0
static var rest := {}                                    # the joints as it stands (its left side's: tools/patrol/pack.py)
static var L1 := 0.0; static var L2 := 0.0; static var U1 := 0.0; static var U2 := 0.0   # (the thigh's length, the shin's, the upper arm's, the forearm's)
static var hip0: Array[Vector3] = []; static var knee0: Array[Vector3] = []; static var ankle0: Array[Vector3] = []; static var toe0: Array[Vector3] = []; static var sh0: Array[Vector3] = []; static var elb0: Array[Vector3] = []; static var wri0: Array[Vector3] = []
static var th0: Array[Basis] = []; static var sn0: Array[Basis] = []; static var ua0: Array[Basis] = []; static var fa0: Array[Basis] = []; static var hn0: Array[Vector3] = []; static var hd0: Array[Basis] = []   # (each limb's own axes at rest, turned back: Rig.put)

static func meshes() -> Array:
	if _meshes.is_empty():
		for i in 5: var at := "res://art/patrol/patrol_%d.res" % i; _meshes.push_back(load(at if i > 0 or ResourceLoader.exists(at) else "res://art/patrol/patrol_1.res"))   # (the web version and the app hold no finest one, 1.107.0)
	return _meshes
static func ready_made() -> void:
	if not rest.is_empty(): return
	rest = (meshes()[3] as ArrayMesh).get_meta("rig"); var j: Dictionary = rest.joints; var S := Vector3(-1, 1, 1)
	for i in 2:
		var m := Vector3.ONE if i == 0 else S; hip0.push_back(j.hip * m); knee0.push_back(j.knee * m); ankle0.push_back(j.ankle * m); toe0.push_back(j.toe * m); sh0.push_back(j.shoulder * m); elb0.push_back(j.elbow * m); wri0.push_back(j.wrist * m)
		th0.push_back(_ax(Vector3.RIGHT, hip0[i] - knee0[i]).transposed()); sn0.push_back(_ax(Vector3.RIGHT, knee0[i] - ankle0[i]).transposed())
		var u := (wri0[i] - sh0[i]).normalized(); var e := elb0[i] - sh0[i]; e = (e - u * u.dot(e)).normalized(); var n := u.cross(e); var f := (wri0[i] - elb0[i]).normalized()
		ua0.push_back(_ax(n, sh0[i] - elb0[i]).transposed()); fa0.push_back(_ax(n, elb0[i] - wri0[i]).transposed())
		var q: Array = rest.hand; var hn: Vector3 = q[1] * m; hn0.push_back((hn - f * f.dot(hn)).normalized()); hd0.push_back(Basis(q[0] * m, hn, q[2] * m).transposed())
	L1 = hip0[0].distance_to(knee0[0]); L2 = knee0[0].distance_to(ankle0[0]); U1 = sh0[0].distance_to(elb0[0]); U2 = elb0[0].distance_to(wri0[0])
## the axes of a limb that points down -up and bends about x (made square to it)
static func _ax(x: Vector3, up: Vector3) -> Basis:
	var y := up.normalized(); var a := (x - y * y.dot(x)).normalized(); return Basis(a, y, a.cross(y))

# =====================================================================================================================
# the shader
# =====================================================================================================================
static func shader() -> Shader:
	if _shader != null: return _shader
	ready_made(); var v := func(q: Vector3) -> String: return "vec3(%.6f, %.6f, %.6f)" % [q.x, q.y, q.z]
	var pa := []; var pb := []; var fj := []; var fa := []; var fb := []; var hl: Vector3 = rest.hand[0]; var hn: Vector3 = rest.hand[1]; var hd: Vector3 = rest.hand[2]
	for q: Array in rest.pistons: pa.push_back(v.call(q[0])); pb.push_back(v.call(q[1]))
	for i in 5:
		var js: Array = rest.fingers[i]
		for k in 3: fj.push_back(v.call(js[k]))
		if i < 4: var d := ((js[1] as Vector3) - (js[0] as Vector3)).normalized(); var ax := hn.cross(d).normalized(); fa.push_back(v.call(ax)); fa.push_back(v.call(ax)); fa.push_back(v.call(ax)); fb.append_array(SHUT[i])
		else:   # (the thumb folds over them)
			var tip: Vector3 = rest.thumb[0]; var ways := [js[1] - js[0], js[2] - js[1], tip - js[2]]; var spun := Basis.IDENTITY
			for k in 3:
				var a: Vector3 = (spun * ways[k]).normalized(); var w: Vector3 = THUMB[k]; var b := (hl * w.x + hn * w.y + hd * w.z).normalized(); var c := a.cross(b); var an := a.angle_to(b); c = c.normalized() if an > 0.001 else hl
				fa.push_back(v.call(spun.inverse() * c)); fb.push_back(an); spun = Basis(c, an) * spun
	_shader = Shader.new(); _shader.code = BODY.replace("$SHADOWS", ", shadows_disabled" if Gfx.fplus else "").replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$HALL", DroneArt.HALL_GLSL).replace("$HEAD", str(HEAD)) \
		.replace("$PA", ", ".join(pa)).replace("$PB", ", ".join(pb)).replace("$FJ", ", ".join(fj)).replace("$FA", ", ".join(fa)).replace("$FB", ", ".join(fb.map(func(x: float) -> String: return "%.4f" % x)))
	return _shader
const SHUT := [[1.42, 1.72, 1.05], [1.45, 1.75, 1.05], [1.48, 1.75, 1.05], [1.50, 1.75, 1.05]]   # (how far each finger's three joints bend in a fist)
const THUMB := [Vector3(0.12, -0.42, 0.90), Vector3(-0.005, -0.19, 0.98), Vector3(-0.97, 0.03, 0.22)]   # (which way the thumb's three bones point in a fist: toward the forefinger, out of the hand's back, along the fingers)

const BODY := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx$SHADOWS;
stencil_mode write, compare_always, 2;   // (robots take no moon shadow: MoonShadow.UNSHADOWED)
uniform sampler2D col_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // its paint (sRGB)
uniform sampler2D nrm_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the skin leans (r, g: its true shape, seams, screws; finer steps for the small leans), the shade in its corners (b)
uniform sampler2D mat_tex : filter_linear_mipmap, repeat_disable;               // how rough, how much metal, what glows (its eyes)
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 bones[69];            // each bone's move from where it is at rest, three rows of a matrix each
uniform vec2 grip = vec2(0.25);    // how far its left hand is shut, and its right
uniform float eye = 1.0;           // the light in its eyes
uniform vec3 eye_c = vec3(0.02, 0.25, 0.62);
uniform float shell = 0.35;        // how much of its white is left: aboard, where the lamps are strong and there is no shade of one thing on another, the pictures' own white has no shape left in it
uniform float flash = 0.0;         // a hit's warm glow
uniform float char_k = 0.0;        // burnt black
uniform float heat = 0.0;          // ...and glowing at the edges still
uniform vec4 wounds[6];            // where it has been hit (its own place at rest, how big; 0: none)
uniform float seed = 0.0;
$HALL
varying vec3 rp; varying vec3 wp; varying float lamp;   // (lamp: its head, all of it that shines; its far mesh's edges run a little over their own part of the pictures)
$ALBEDO
const vec3 PA[7] = {$PA};          // the pistons: each one's two ends (its left side's)
const vec3 PB[7] = {$PB};
const vec3 FJ[15] = {$FJ};         // the fingers' joints from the forefinger's root on, the thumb's last; about what each bends, and how far in a fist
const vec3 FA[15] = {$FA};
const float FB[15] = {$FB};
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec3 at(int b, vec3 p) { vec4 q = vec4(p, 1.0); return vec3(dot(bones[b * 3], q), dot(bones[b * 3 + 1], q), dot(bones[b * 3 + 2], q)); }
vec3 way(int b, vec3 d) { return vec3(dot(bones[b * 3].xyz, d), dot(bones[b * 3 + 1].xyz, d), dot(bones[b * 3 + 2].xyz, d)); }
vec3 spin(vec3 v, vec3 a, float c, float s) { return v * c + cross(a, v) * s + a * (dot(a, v) * (1.0 - c)); }
void vertex() {
	int a = int(CUSTOM0.x + 0.5); int b = int(CUSTOM0.y + 0.5); float w = CUSTOM0.z; int k = int(abs(CUSTOM0.w) + 0.5); vec3 m = vec3(CUSTOM0.w < 0.0 ? -1.0 : 1.0, 1.0, 1.0);
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0; vec3 p = VERTEX; vec3 n = NORMAL; vec3 t = TANGENT; rp = p; lamp = a == $HEAD ? 1.0 : 0.0;
	if (k >= 32) {   // a finger: its joints bent one after another, from its tip's to its root's
		int j = k - 32; int f = (j / 3) * 3; float g = m.x > 0.0 ? grip.x : grip.y; p *= m; n *= m; t *= m;
		for (int i = j; i >= f; i--) { float an = FB[i] * g; float c = cos(an); float s = sin(an); p = FJ[i] + spin(p - FJ[i], FA[i], c, s); n = spin(n, FA[i], c, s); t = spin(t, FA[i], c, s); }
		p = at(a, p * m); n = way(a, n * m); t = way(a, t * m);
	} else if (k >= 1) {   // one end of a piston: about its own pin, turned until it points at the other's
		vec3 e0 = PA[k - 1] * m; vec3 e1 = PB[k - 1] * m; vec3 q0 = at(a, e0); vec3 q1 = at(b, e1); int o = w > 0.5 ? b : a;
		vec3 u = normalize(way(o, normalize(e1 - e0))); vec3 v = normalize(q1 - q0); vec3 x = cross(u, v); float c = dot(u, v); float h = 1.0 / (1.0 + max(c, -0.99)); vec3 pin = w > 0.5 ? e1 : e0;
		p = way(o, p - pin); n = way(o, n); t = way(o, t);
		p = p * c + cross(x, p) + x * (dot(x, p) * h); n = n * c + cross(x, n) + x * (dot(x, n) * h); t = t * c + cross(x, t) + x * (dot(x, t) * h); p += w > 0.5 ? q1 : q0;
	} else if (w > 0.001 && a != b) { p = mix(at(a, rp), at(b, rp), w); n = mix(way(a, n), way(b, n), w); t = mix(way(a, TANGENT), way(b, TANGENT), w); }
	else { p = at(a, p); n = way(a, n); t = way(a, t); }
	VERTEX = p; NORMAL = normalize(n + vec3(0.0, 1e-7, 0.0)); TANGENT = normalize(t + vec3(1e-7, 0.0, 0.0)); BINORMAL = cross(NORMAL, TANGENT) * bw; wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz;
}
void fragment() {
	vec3 k = texture(nrm_tex, UV).rgb; vec2 sl = (k.rg * 255.0 - 128.0) / 127.0; sl = sl * abs(sl) * 1.5;
	NORMAL = normalize(NORMAL + TANGENT * sl.x + BINORMAL * sl.y);
	vec3 base = lin(texture(col_tex, UV).rgb); vec3 m = texture(mat_tex, UV).rgb; m.b *= lamp; float rough = m.r; float metal = m.g; float ao = k.b; vec3 emis = vec3(0.0);
	base *= mix(1.0, shell * (1.0 + 0.6 * smoothstep(5.0, 22.0, length(VERTEX))), smoothstep(0.25, 0.55, base.g) * (1.0 - metal)) * (1.0 - 0.9 * m.b);   // (its white shells whiter from afar (다음 버전): a few points on the screen, half of them its dark joints, they went grey into the gold behind them)
	for (int i = 0; i < 6; i++) {   // where bullets have struck: the paint gone, a dent of bare metal in a ring of soot
		vec4 q = wounds[i]; if (q.w <= 0.0) continue;
		float d = distance(rp, q.xyz) / q.w; if (d > 3.0) continue;
		float r = d + (texture(noise_tex, rp.xy * 9.0 + rp.zz * 7.0 + float(i) * 0.37).r - 0.5) * 0.9; float soot = smoothstep(2.6, 0.7, r) * 0.80; float bare = smoothstep(1.05, 0.75, r);
		base = mix(base * (1.0 - soot), vec3(0.22, 0.215, 0.21), bare * (1.0 - smoothstep(0.55, 0.15, r) * 0.9)); metal = mix(metal, 0.9, bare); rough = mix(mix(rough, 0.8, soot), 0.38, bare); ao *= 1.0 - 0.6 * smoothstep(0.6, 0.1, r);
	}
	if (char_k > 0.0) {   // burnt: soot over the paint, thick in patches, embers along their edges
		vec4 nz = texture(noise_tex, rp.xz * 1.9 + rp.y * vec2(1.3, 2.1) + seed); float s = clamp(char_k * 1.5 - 0.75 + nz.b * 1.1 + (1.0 - ao) * 0.3, 0.0, 1.0) * char_k;
		base = mix(base, vec3(0.010, 0.0095, 0.009) * (0.6 + nz.g), s * 0.94); rough = mix(rough, 0.92, s); metal *= 1.0 - s * 0.85;
		vec4 nf = texture(noise_tex, rp.xz * 5.3 + rp.y * vec2(3.1, 4.7) - seed); float h = heat * smoothstep(0.66, 0.95, nz.r * 0.55 + nf.r * 0.62); emis += mix(vec3(0.6, 0.045, 0.004), vec3(2.2, 0.62, 0.09), h) * h;
	}
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = 0.5; AO = ao; AO_LIGHT_AFFECT = 0.35;
	// the ship in its metal and its paint (Godot's own reflections are off everywhere: as DroneArt's)
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = mix(vec3(0.04), base, metal); vec4 r4 = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04);
	float a004 = min(r4.x * r4.x, exp2(-9.28 * nv)) * r4.x + r4.y; vec2 brdf = vec2(-1.04, 1.04) * a004 + r4.zw; vec3 d = reflect(-v, n);
	float so = clamp(pow(nv + ao, exp2(-16.0 * rough - 1.0)) - 1.0 + ao, 0.0, 1.0);   // (what the corners' shade leaves of a reflection)
	emis += hall_at(d, wp, rough) * (f0 * brdf.x + brdf.y) * so;
	emis += eye_c * (m.b * eye * 2.6); emis += vec3(0.319, 0.1, 0.033) * flash;
	EMISSION = albedo_of(emis);
}
"""

# =====================================================================================================================
# how it stands and moves
# =====================================================================================================================
## the poses: what is not said of one is as in the one it is made from ("of"). lh, rh: a hand in the chest's axes; lw, rw: the
## same hand by where it is in front of it (x to its left, how high over the floor, z), its elbow's and its fist's turn as you see
## them (the elbow out from straight down; 0 a thumb up, 90 a palm down), worked out as the table is made
const POSES := {
	"rest": {"hips": [0, HIP_Y, 0.0195, 0, 0, 0], "chest": [0, 0, 0], "head": [0, 0, 0], "lf": [0.163, 0, -0.035, 0, 0, 0, 1, 0], "rf": [0.163, 0, -0.035, 0, 0, 0, 1, 0], "lh": [0.4541, -0.4777, 0.1198, 0, 0, 0, 0.0], "rh": [0.4541, -0.4777, 0.1198, 0, 0, 0, 0.0], "eyes": 1.0, "hot": 0.0},
	"stand": {"of": "rest", "hips": [0, 0.992, 0.01, 0, 0, 0], "chest": [0, 1, 0], "lf": [0.150, 0, 0.0, 9, 0, 0, 1, 0], "rf": [0.150, 0, -0.05, 14, 0, 0, 1, 0], "lh": [0.285, -0.535, 0.045, 8, 14, 0, 0.5], "rh": [0.285, -0.535, 0.045, 8, 14, 0, 0.5]},
	"reel": {"of": "guard", "hips": [0, 0.880, -0.10, -26, -9, 0], "chest": [-20, -20, 4], "head": [0, -8, 0], "lf": [0.16, 0.05, 0.40, 0, -16, 0, 0.7, 0], "rf": [0.18, 0, -0.46, 40, 30, 0, 1, 0], "lw": [0.52, 1.40, 0.34, 40, 60, 0, 0.5], "rw": [-0.56, 1.36, 0.10, 40, 60, 0, 0.5]},
	"guard": {"of": "rest", "hips": [0, 0.868, -0.05, -42, 4, 0], "chest": [-37, 9, 0], "head": [0, 4, 0], "lf": [0.10, 0, 0.36, -8, 0, 0, 1, 0], "rf": [0.15, 0, -0.42, 50, 12, 0, 1, 0],
		"lw": [0.05, 1.36, 0.44, 22, 25, 0, 1], "rw": [-0.09, 1.39, 0.17, 22, 25, 0, 1]},
	# one, two, one: the left straight out with half a step, the right with the whole body behind it, the left again
	"jab": {"of": "guard", "hips": [0, 0.862, 0.02, -46, 6, 0], "chest": [-64, 10, 0], "head": [0, 5, 0], "lf": [0.09, 0.03, 0.47, -6, -10, 0, 0.6, 0], "rf": [0.15, 0, -0.42, 50, 22, 0, 1, 0], "lw": [0.01, 1.42, 0.88, 30, 88, 0, 1], "rw": [-0.10, 1.38, 0.14, 18, 25, 0, 1]},
	"cross": {"of": "guard", "hips": [0, 0.850, 0.08, 2, 8, 0], "chest": [38, 13, -2], "head": [0, 6, 0], "lf": [0.10, 0, 0.47, -6, 0, 0, 1, 0], "rf": [0.13, 0, -0.42, 18, 38, 0, 1, 0], "lw": [0.12, 1.36, 0.27, 16, 25, 0, 1], "rw": [-0.01, 1.43, 0.86, 34, 88, 0, 1]},
	"jab2": {"of": "guard", "hips": [0, 0.862, 0.06, -44, 6, 0], "chest": [-64, 9, 0], "head": [0, 5, 0], "lf": [0.10, 0, 0.47, -6, 0, 0, 1, 0], "rf": [0.15, 0, -0.42, 48, 24, 0, 1, 0], "lw": [0.01, 1.42, 0.93, 30, 88, 0, 1], "rw": [-0.10, 1.36, 0.16, 18, 25, 0, 1]},
	# the front kick: the back foot up beside the other, the left knee up, the shin thrown out, on up over head height, held, brought down straight (as on the film) in front
	"switch": {"of": "guard", "hips": [-0.03, 0.905, 0.03, -36, 4, 0], "chest": [-24, 4, 0], "head": [0, 5, 0], "lf": [0.10, 0, 0.30, -6, 26, 0, 1, 0], "rf": [0.12, 0.02, -0.02, 52, 6, 0, 0.8, 0], "lw": [0.12, 1.42, 0.34, 22, 25, 0, 1], "rw": [-0.16, 1.28, 0.10, 20, 25, 0, 1]},
	"knee": {"of": "guard", "hips": [-0.07, 0.985, -0.03, -38, -8, 2], "chest": [-28, -10, 0], "head": [0, 5, 0], "lf": [0.09, 0.50, 0.42, 0, 12, 0, 0, 0], "rf": [0.10, 0, -0.04, 56, 0, 0, 1, 0], "lw": [0.24, 1.38, 0.34, 30, 40, 0, 1], "rw": [-0.34, 1.06, -0.12, 26, 30, 0, 0.9]},
	"front": {"of": "guard", "hips": [-0.07, 1.0, 0.0, -40, -14, 3], "chest": [-32, -24, 2], "head": [0, 6, 0], "lf": [0.02, 1.10, 0.95, 0, -4, 0, 0, 0], "rf": [0.10, 0, -0.04, 60, 0, 0, 1, 0], "lw": [0.28, 1.24, 0.36, 36, 50, 0, 0.9], "rw": [-0.42, 0.98, -0.34, 30, 30, 0, 0.8]},
	"high": {"of": "guard", "hips": [-0.07, 1.0, 0.02, -42, -20, 3], "chest": [-36, -32, 2], "head": [0, 4, 0], "lf": [0.01, 1.44, 0.80, 0, -4, 0, 0, 0], "rf": [0.10, 0, -0.04, 62, 0, 0, 1, 0], "lw": [0.24, 1.22, 0.42, 40, 60, 0, 0.9], "rw": [-0.30, 1.04, -0.22, 40, 40, 0, 0.9]},
	"level": {"of": "guard", "hips": [-0.06, 0.990, 0.025, -41, -14, 2], "chest": [-35, -22, 2], "head": [0, 5, 0], "lf": [0.04, 0.94, 1.01, 0, -4, 0, 0, 0], "rf": [0.10, 0, -0.05, 61, 0, 0, 1, 0], "lw": [0.20, 1.23, 0.42, 34, 54, 0, 0.9], "rw": [-0.34, 1.05, -0.23, 40, 40, 0, 0.85]},
	"lower": {"of": "guard", "hips": [-0.05, 0.965, 0.032, -40, -8, 2], "chest": [-34, -14, 2], "head": [0, 5, 0], "lf": [0.07, 0.46, 0.91, 0, 0, 0, 0.1, 0], "rf": [0.10, 0, -0.06, 60, 0, 0, 1, 0], "lw": [0.18, 1.24, 0.42, 30, 50, 0, 0.9], "rw": [-0.36, 1.06, -0.24, 40, 40, 0, 0.8]},
	"down": {"of": "guard", "hips": [0.0, 0.800, 0.06, -30, 8, 0], "chest": [-18, 13, 0], "head": [0, 5, 0], "lf": [0.12, 0, 0.36, 0, 0, 0, 1, 6], "rf": [0.13, 0, -0.30, 56, 10, 0, 1, 0], "lw": [0.40, 1.02, 0.46, 26, 50, 0, 0.6], "rw": [-0.50, 1.04, 0.10, 20, 50, 0, 0.6]},
	# the side kick: round on the front foot, the right leg swung low over the floor and up in an arc (as on the film, not knee first), the heel out sideways and held
	"lunge": {"of": "guard", "hips": [0.02, 0.850, 0.16, 26, 12, 0], "chest": [48, 16, 0], "head": [0, 6, 0], "lf": [0.10, 0, 0.18, 46, 4, 0, 1, 0], "rf": [0.12, 0, -0.42, 20, 46, 0, 1, 0], "lw": [0.40, 1.22, -0.06, 24, 40, 0, 0.9], "rw": [-0.06, 1.22, 0.66, 26, 70, 0, 0.7]},
	"chamber": {"of": "guard", "hips": [0.03, 0.965, -0.02, 84, 8, 10], "chest": [70, 10, 16], "head": [4, 6, 0], "lf": [0.06, 0, 0.0, 84, 8, 0, 1, 0], "rf": [-0.12, 0.34, 0.50, 0, -4, 0, 0, 0], "lw": [0.38, 1.30, -0.04, 24, 40, 0, 1], "rw": [0.12, 1.24, 0.42, 30, 60, 0, 1]},
	"side": {"of": "guard", "hips": [0.02, 0.990, -0.06, 92, 6, 27], "chest": [72, 4, 42], "head": [2, 4, 4], "lf": [0.06, 0, 0.0, 98, 0, 0, 1, 0], "rf": [-0.02, 1.24, 0.94, 0, -8, 0, 0, 0], "lw": [0.34, 1.20, -0.30, 30, 40, 0, 1], "rw": [0.06, 1.20, 0.40, 22, 70, 0, 0.9]},
	"fold": {"of": "guard", "hips": [0.03, 0.960, -0.03, 70, 8, 8], "chest": [50, 9, 12], "head": [0, 5, 0], "lf": [0.07, 0, 0.02, 76, 4, 0, 1, 0], "rf": [-0.12, 0.48, 0.20, 0, 10, 0, 0, 0], "lw": [0.32, 1.30, 0.06, 24, 40, 0, 1], "rw": [-0.06, 1.26, 0.36, 26, 50, 0, 1]},
	"back": {"of": "guard", "hips": [0.01, 0.880, -0.02, -4, 7, 0], "chest": [-6, 11, 0], "head": [0, 5, 0], "lf": [0.09, 0, 0.18, 14, 0, 0, 1, 0], "rf": [0.14, 0.04, -0.34, 40, 34, 0, 0.8, 0], "lw": [0.14, 1.32, 0.34, 26, 30, 0, 1], "rw": [-0.14, 1.28, 0.20, 26, 30, 0, 1]},
	# the flying kick: off one foot with the knee up, both drawn in as it turns its side to you, the left leg shot out, down on three points
	"drive": {"of": "guard", "hips": [0, 1.02, 0.06, -14, 10, 0], "chest": [10, 12, 0], "head": [0, 0, 0], "lf": [0.10, 0.52, 0.34, 0, 20, 0, 0, 0], "rf": [0.09, 0, -0.34, 10, 52, 0, 1, 0], "lw": [0.26, 1.10, -0.16, 30, 20, 0, 1], "rw": [-0.16, 1.44, 0.42, 30, 20, 0, 1]},
	"tuck": {"of": "guard", "hips": [0, 1.26, 0.0, -62, 14, -8], "chest": [-38, 26, -8], "head": [0, 0, 0], "lf": [0.04, 0.86, 0.38, 0, 10, 0, 0, 0], "rf": [0.02, 0.66, -0.12, 0, 26, 0, 0, 0], "lw": [0.20, 1.52, 0.30, 30, 40, 0, 1], "rw": [-0.42, 1.30, 0.02, 40, 40, 0, 1]},
	"fly": {"of": "guard", "hips": [0, 1.30, 0.02, -86, 10, -24], "chest": [-60, 22, -34], "head": [-4, 6, -6], "lf": [0.02, 1.14, 0.98, 0, -8, 0, 0, 0], "rf": [0.0, 0.76, -0.10, 0, 30, 0, 0, 0], "lw": [0.16, 1.40, 0.24, 40, 50, 0, 1], "rw": [-0.46, 1.36, -0.26, 44, 40, 0, 1]},
	"fall": {"of": "guard", "hips": [0, 1.02, -0.02, -52, 4, -6], "chest": [-40, 8, -6], "head": [0, 6, 0], "lf": [0.06, 0.24, 0.52, 0, 14, 0, 0.1, 0], "rf": [0.12, 0.16, -0.24, 0, 20, 0, 0.2, 0], "lw": [0.30, 1.46, 0.36, 50, 60, 0, 0.8], "rw": [-0.48, 1.10, -0.14, 40, 40, 0, 0.7]},
	"three": {"of": "guard", "hips": [-0.02, 0.400, -0.16, -50, 22, 4], "chest": [-34, 44, 4], "head": [0, 2, 0], "lf": [0.10, 0, 0.56, -10, 0, 0, 1, 8], "rf": [0.16, 0, -0.26, 62, 26, 0, 1, 22], "lw": [0.58, 0.98, -0.06, 60, 60, 0, 0.8], "rw": [-0.24, 0.10, 0.16, 10, 40, -60, 0.35], "eyes": 2.2, "hot": 1.0},
}
## what it does, as the film shows it, in the fight's time: [seconds from the start, the pose]
const COMBO := [[0.0, "guard"], [0.17, "jab"], [0.23, "jab"], [0.48, "cross"], [0.55, "cross"], [0.84, "jab2"], [0.91, "jab2"], [1.22, "switch"], [1.42, "knee"], [1.60, "front"], [1.76, "high"], [1.90, "high"], [2.01, "level"], [2.12, "lower"], [2.28, "down"], [2.42, "down"], [2.72, "lunge"], [3.02, "chamber"], [3.20, "side"], [3.50, "side"], [3.72, "fold"], [4.0, "back"], [4.3, "guard"]]
const FLYING := [[0.0, "drive"], [0.16, "tuck"], [0.30, "fly"], [0.46, "fly"], [0.60, "fall"], [0.72, "three"], [1.35, "three"], [1.9, "guard"]]
static var _rows := {}
static func pose(name: String) -> PackedFloat32Array:
	if _rows.has(name): return _rows[name]
	ready_made(); var d: Dictionary = POSES[name]; var r := pose(d.of).duplicate() if d.has("of") else PackedFloat32Array(); r.resize(NP)
	for k: Array in [["hips", P], ["chest", C], ["head", H], ["lf", FL], ["rf", FR], ["lh", AL], ["rh", AR]]:
		if d.has(k[0]):
			for i in (d[k[0]] as Array).size(): r[int(k[1]) + i] = d[k[0]][i]
	r[EYES] = d.get("eyes", r[EYES]); r[HOT] = d.get("hot", r[HOT])
	for i in 2:
		var w: Array = d.get(["lw", "rw"][i], [])
		if not w.is_empty():
			var at := Rig.chest_of(r).affine_inverse() * Vector3(w[0], w[1], w[2]) - Vector3(0, sh0[0].y, sh0[0].z); var o := AL + i * 7; r[o] = at.x * (1.0 - 2.0 * i); r[o + 1] = at.y; r[o + 2] = at.z
			var g3 := r[o + 3]; var g4 := r[o + 4]; var said := _elbow(r, i, Vector3(w[0], w[1], w[2]), w[3], w[4])
			for j in range(5, w.size()): r[o + j] = w[j]
			r[o + 3] = g3 + wrapf(said.x - g3, -180.0, 180.0); r[o + 4] = g4 + wrapf(said.y - g4, -180.0, 180.0)
	_rows[name] = r; return r

## what the row says of an arm whose wrist is there, its elbow so many degrees out from straight down and its fist turned so many from
## thumb up toward palm down, as you see it from in front: both told from how the arm hangs from its chest (Rig._arm)
static func _elbow(r: PackedFloat32Array, i: int, wr: Vector3, out: float, palm: float) -> Vector2:
	var s := 1.0 - 2.0 * i; var ch := Rig.chest_of(r); var sh := ch * sh0[i]; var u := (wr - sh).normalized(); var l := clampf(wr.distance_to(sh), 0.12, (U1 + U2) * 0.9995); var was := ch.basis * (Rig.arc(Vector3.DOWN, ch.basis.inverse() * u) * Vector3(0, 0, -1)); was = (was - u * u.dot(was)).normalized()
	var low := Vector3.DOWN + ch.basis.z * -0.02; low = Basis(u, deg_to_rad(s * out)) * (low - u * u.dot(low)).normalized(); var a := (U1 * U1 - U2 * U2 + l * l) / (2.0 * l); var el := sh + u * a + low * sqrt(maxf(U1 * U1 - a * a, 0.0)); wr = sh + u * l; var f := (wr - el).normalized()
	var n := _ax(u.cross(low).normalized(), el - wr) * fa0[i] * hn0[i]; var up := Vector3.UP + ch.basis.z * 0.02; var to := Basis(f, deg_to_rad(s * palm)) * (up.cross(f).normalized() * s)
	return Vector2(rad_to_deg(atan2(u.dot(was.cross(low)), was.dot(low))) * s, rad_to_deg(atan2(f.dot(n.cross(to)), n.dot(to))) * s)

## poses one after another, eased through (never past one: a monotone cubic through the times, each number by itself)
class Clip:
	var t := PackedFloat32Array(); var rows: Array[PackedFloat32Array] = []; var by: Array[PackedFloat32Array] = []; var at := 0
	func _init(keys: Array, round := false) -> void:   # (round: a stride, its last pose its first)
		for k: Array in keys: t.push_back(k[0]); rows.push_back(PatrolArt.pose(k[1]) if k[1] is String else k[1])
		for k in t.size():
			var m := PackedFloat32Array(); m.resize(NP); by.push_back(m)
			var last := t.size() - 1; var ends := k == 0 or k == last
			if ends and not round: continue
			var a := last - 1 if ends else k - 1; var b := 1 if ends else k + 1; var c := last if ends else k; var h0 := t[c] - t[a]; var h1 := t[b] - t[0 if ends else k]
			for i in NP:
				var d0 := (rows[k][i] - rows[a][i]) / h0; var d1 := (rows[b][i] - rows[k][i]) / h1
				if d0 * d1 > 0.0: m[i] = 3.0 * (h0 + h1) / ((2.0 * h1 + h0) / d0 + (h1 + 2.0 * h0) / d1)
	func end() -> float: return t[-1]
	func sample(x: float, out: PackedFloat32Array) -> void:
		var n := t.size(); at = clampi(at, 0, n - 2)
		while at > 0 and x < t[at]: at -= 1
		while at < n - 2 and x >= t[at + 1]: at += 1
		var h := t[at + 1] - t[at]; var u := clampf((x - t[at]) / h, 0.0, 1.0); var u2 := u * u; var u3 := u2 * u; var a := rows[at]; var b := rows[at + 1]; var ma := by[at]; var mb := by[at + 1]
		var ka := 2.0 * u3 - 3.0 * u2 + 1.0; var kb := 1.0 - ka; var ca := (u3 - 2.0 * u2 + u) * h; var cb := (u3 - u2) * h
		for i in NP: out[i] = a[i] * ka + b[i] * kb + ma[i] * ca + mb[i] * cb
static var _clips := {}
static func clip(name: String) -> Clip:
	if not _clips.has(name):
		if name == "walk" or name == "run": _clips[name] = Clip.new(range(25).map(func(i: int) -> Array: return [i / 24.0, stride(name == "run", fmod(i / 24.0, 1.0))]), true)
		else: _clips[name] = Clip.new({"combo": COMBO, "flying": FLYING}[name])
	return _clips[name]

## a stride of its walk (its beat) or its run, u of the way through it (0: the left foot comes down): worked out, not drawn. The feet
## go back under it as fast as it goes forward, so they stay where they are
const WALK_L := 1.36; const RUN_L := 2.90   # (m in a stride: two steps)
static func stride(run: bool, u: float) -> PackedFloat32Array:
	var r := pose("rest").duplicate(); var w := TAU * u
	for i in 2:
		var o := FL + i * 8; var p := fmod(u + 0.5 * i, 1.0); var on := 0.30 if run else 0.62; var z0 := 0.34 if run else 0.38; var z1 := z0 - on * (RUN_L if run else WALK_L); r[o] = 0.075 if run else 0.095; r[o + 3] = 4.0 if run else 7.0
		if p < on:   # on the floor: heel first (its run: on the ball), then up on the ball
			var q := p / on; r[o + 2] = lerpf(z0, z1, q); r[o + 1] = 0.0; r[o + 6] = 1.0; r[o + 4] = (lerpf(8.0, 0.0, smoothstep(0.0, 0.3, q)) + 62.0 * smoothstep(0.42, 1.0, q)) if run else (lerpf(-17.0, 0.0, smoothstep(0.0, 0.16, q)) + 40.0 * smoothstep(0.55, 1.0, q))
		else:
			var q := (p - on) / (1.0 - on)
			if run:   # up behind it, through under it with the knee bent, out in front
				r[o + 2] = _along([z1, z1 - 0.10, -0.30, 0.10, 0.44, 0.52, z0], q); r[o + 1] = _along([0.0, 0.34, 0.60, 0.50, 0.33, 0.16, 0.0], q); r[o + 6] = _along([1.0, 0.0, 0.0, 0.0, 0.0, 0.25, 1.0], q); r[o + 4] = _along([62.0, 40.0, 24.0, 10.0, -6.0, -2.0, 8.0], q)
			else: r[o + 2] = lerpf(z1, z0, smoothstep(0.0, 1.0, q) * 0.7 + q * 0.3); r[o + 1] = 0.075 * sin(PI * pow(q, 0.8)); r[o + 6] = 1.0; r[o + 4] = _along([40.0, 46.0, 18.0, -4.0, -16.0, -17.0], q)
		var a := AL + i * 7; var c := cos(TAU * p)   # (the arm goes back as its own leg goes forward)
		if run: r[a] = lerpf(0.27, 0.13, 0.5 - 0.5 * c); r[a + 1] = lerpf(-0.33, -0.16, 0.5 - 0.5 * c); r[a + 2] = lerpf(-0.10, 0.35, 0.5 - 0.5 * c); r[a + 3] = 12.0; r[a + 4] = 10.0; r[a + 6] = 1.0
		else: r[a] = 0.275; r[a + 1] = -0.525 + 0.02 * absf(c); r[a + 2] = 0.075 - 0.20 * c; r[a + 3] = 8.0; r[a + 4] = 14.0; r[a + 5] = 4.0; r[a + 6] = 0.55
	if run: _put6(r, [0.012 * cos(w - 0.3 * TAU), 0.898 - 0.034 * cos(2.0 * (w - 0.15 * TAU)), 0.0, -11.0 * cos(w), 13.0, 3.0 * sin(w)], [17.0 * cos(w), 17.0 + 2.0 * sin(2.0 * w), -2.0 * sin(w)])
	else: _put6(r, [0.024 * cos(w - 0.31 * TAU), 0.956 + 0.021 * cos(2.0 * (w - 0.31 * TAU)), 0.0, -6.0 * cos(w), 2.0, -2.6 * cos(w - 0.31 * TAU)], [7.0 * cos(w), 3.5, 1.4 * cos(w - 0.31 * TAU)])
	return r
static func _put6(r: PackedFloat32Array, a: Array, b: Array) -> void:
	for i in 6: r[P + i] = a[i]
	for i in 3: r[C + i] = b[i]
static func _along(v: Array, q: float) -> float: var x := q * (v.size() - 1); var i := mini(int(x), v.size() - 2); return lerpf(v[i], v[i + 1], smoothstep(0.0, 1.0, x - i) * 0.35 + (x - i) * 0.65)

# =====================================================================================================================
# one robot
# =====================================================================================================================
## the shaders and meshes made ready as the stage begins, not at the first sight of one (as RhinoArt.warm)
static func warm(r: Rig) -> Array:
	var shade := 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); var l := []; skin(); clip("combo"); clip("flying"); clip("walk"); clip("run")
	for m: ArrayMesh in meshes(): l.push_back([m, r.mi, r.mi.layers])
	l.push_back([meshes()[4], r.stand, shade])
	if r.phone: l = [[meshes()[3], r.mi, r.mi.layers], [meshes()[4], r.mi, r.mi.layers]]
	return RhinoArt.tiny(l)
static func make(e, root: Node3D, crew_: Robots) -> Rig:
	ready_made(); var r := Rig.new(); r.e = e; r.crew = crew_; _made += 1; r.nth = _made; r.rng.seed = 91009 + _made * 7919; var room := AABB(Vector3(-1.6, -0.6, -1.6), Vector3(3.2, 3.6, 3.2))   # (what its limbs can reach)
	r.body = Node3D.new(); r.body.name = "Patrol"; root.add_child(r.body); r.mat = ShaderMaterial.new(); r.mat.shader = shader(); var m := r.mat
	m.set_shader_parameter("col_tex", Gfx.pic("res://art/patrol/patrol_col.webp")); m.set_shader_parameter("nrm_tex", Gfx.pic("res://art/patrol/patrol_nrm.webp")); m.set_shader_parameter("mat_tex", Gfx.pic("res://art/patrol/patrol_mat.webp")); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("seed", r.rng.randf() * 7.0)
	r.mi = MeshInstance3D.new(); r.mi.name = "PatrolBody"; r.mi.mesh = meshes()[3]; r.mi.material_override = m; r.mi.custom_aabb = room; r.mi.set_meta("body", true); r.body.add_child(r.mi)
	# its shadow is cast from the lightest mesh, moved by the same numbers (as DroneArt's)
	r.stand = MeshInstance3D.new(); r.stand.name = "PatrolShade"; r.stand.mesh = meshes()[4]; r.stand.material_override = m; r.stand.custom_aabb = room; r.stand.visible = false; r.body.add_child(r.stand)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.setup(); return r

class Rig:
	var _ew: WeakRef = null   # (its Enemies.Foe holds it: a weak way back, so the two never keep each other alive, as DroneArt.Rig's)
	var e:
		get: return _ew.get_ref() if _ew != null else null
		set(v): _ew = weakref(v) if v != null else null
	var crew: Robots = null; var nth := 0; var phone := false
	var body: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D
	var rng := RandomNumberGenerator.new()   # its own: how it looks never draws on the fights' numbers
	var M: Array[Transform3D] = []; var rows := PackedVector4Array(); var row := PackedFloat32Array(); var lod := -1; var flash_on := false; var hall := Vector4.ZERO

	var tick := 0; var acc := 0.0; var clock := 0.0; var last := Vector3.INF; var last_yaw := 0.0; var vel := Vector3.ZERO; var sp := 0.0; var phase := 0.0   # (how it goes: its speed over the floor, how far through its stride)
	var act := ""; var goal := PackedFloat32Array(); var off := PackedFloat32Array(); var off_t := 1.0; var off_n := 0.2; var shown := PackedFloat32Array()   # what it is at; the row that is at; how far what was shown was from that as it began, and how long till none of it is left
	var at_w: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var at_y := PackedFloat32Array([0.0, 0.0]); var held := [false, false]; var go_t := PackedFloat32Array([-1.0, -1.0]); var from_w: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var from_y := PackedFloat32Array([0.0, 0.0]); var carry: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]   # its feet: where each stands in the world and how it is turned, whether it is down, how long it has been stepping and from where; in the air: how far from where the pose has it
	var sway := Vector3.ZERO; var sway_v := Vector3.ZERO; var look := Vector2.ZERO; var hall_w := Vector2.ZERO

	func setup() -> void:
		rows.resize(NB * 3); M.resize(NB); M.fill(Transform3D.IDENTITY); goal.resize(NP); off.resize(NP); clock = rng.randf() * 40.0; hold("guard" if e == null else "stand")
		if e != null: _hall(true)
	## held just so (the studio's; and how it is first seen)
	func hold(p: String) -> void: row = PatrolArt.pose(p).duplicate(); shown = row.duplicate(); put()

	func want_lod() -> int:
		var W: Array = PatrolArt.weight(crew.en.gfx if not phone else 0); var d: float = e.dist * crew.near; var l := 0   # (through a sight it looks nearer)
		while l < LOD_R.size() and d > float(LOD_R[l]) * float(W[1]) * (1.0 if l < lod else 1.06): l += 1   # (the finer one kept till it is 6% past the line: no going to and fro on it)
		return maxi(l, int(W[0]))
	## what casts its shadow: the stand-in while it casts at all (Enemies.cast_shadow), its own body never (as DroneArt.Rig.shade)
	func shade() -> void:
		if e == null: return
		var on: bool = e.casts == 1 and tick > 1
		if mi.get_layer_mask_value(MoonShadow.CASTER): mi.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := Gfx.stand_layers(on)
		if stand.layers != want: stand.layers = want
		if stand.visible != on: stand.visible = on
	func glow(kind: String) -> void:
		var f := kind == "flash"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 1.0 if f else 0.0)
	## where it is in the ship, for what its metal shows (DroneArt.HALL_GLSL)
	func _hall(first := false) -> void:
		var p: Vector3 = e.pos; var h := Vector4(0.0, -41.75, 5.97, 2.0); var w := Vector2(4.75, 1.0)
		if p.z < -100.0: h = Vector4(1.0, -146.5, 26.0, 0.0); w = Vector2(40.0, 1.6)
		elif p.z < -60.0 and p.x < 58.0 and p.z > -70.5: h = Vector4(1.0, -65.0, 5.97, 0.0); w.x = 5.0
		elif p.x >= 58.0: h = Vector4(1.0, -65.0, 16.0, 0.0); w = Vector2(20.0, 1.6)
		if h == hall and not first: return
		hall = h; mat.set_shader_parameter("hall", h); mat.set_shader_parameter("hall_w", w)

	## each frame it is drawn (Enemies.update): its mesh by distance, what it is at, its feet on the floor, its bones (every frame up
	## close or in a fight, less often further off)
	func sync(dt: float, cam: Transform3D) -> void:
		tick += 1; acc += dt; shade(); var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = PatrolArt.meshes()[lod]
		var at: bool = e.k.get("mode", "") != ""; var d_: float = e.dist * crew.near; var every := 1 if tick < 4 or d_ < (6.0 if phone or crew.en.gfx < 1 else 10.0) else (2 if d_ < 22.0 or at else 3)
		if tick >= 4 and ((e.pos as Vector3) - cam.origin).dot(cam.basis.z) > 1.5 or tick >= 40 and not e.los and e.dist > 9.0: every = 3 if at else 6   # (behind you, or behind a wall: next to nothing of it is seen)
		if (tick + nth) % every != 0: return
		var st := minf(acc, 0.1); var real := maxf(acc, 0.0005); acc = 0.0; clock += st; var p: Vector3 = e.pos; var d := (p - last) / real if last.is_finite() else Vector3.ZERO
		if d.length_squared() > 400.0: d = Vector3.ZERO; held = [false, false]   # (moved in one go)
		last = p; d.y = 0.0; vel = vel.lerp(d, 1.0 - exp(-st * 14.0)); sp = vel.length(); if (tick + nth) % 16 < 3: _hall()
		_pick(); _goal(st); _stand(st, cam); put(); balls(); _shows(st)
	## what it is at now, from what Robots has it do; the change eased over off_n seconds
	func _pick() -> void:
		var k: Dictionary = e.k; var m: String = k.get("mode", ""); var want := m
		if e.hold_t > 0.0: want = "reel"
		elif m == "": want = ("run" if sp > (2.8 if act == "run" else 3.6) else "guard") if e.alert else ("walk" if sp > 0.35 else "stand")
		if want == act: return
		var was := act; act = want; _row(); off_n = 0.12 if want == "combo" or want == "leap" else (0.34 if was == "leap" or want == "stand" or was == "stand" else 0.24)
		if was == "": shown = goal.duplicate(); off.fill(0.0); off_t = 1.0; return
		for i in NP: off[i] = shown[i] - goal[i]
		off_t = 0.0
	func _row() -> void:
		match act:
			"walk", "run", "dash": PatrolArt.clip("walk" if act == "walk" else "run").sample(phase, goal)
			"combo": PatrolArt.clip("combo").sample(float(e.k.t), goal)
			"leap": PatrolArt.clip("flying").sample(float(e.k.t), goal)
			"reel": goal = PatrolArt.pose("reel").duplicate()
			"stand": goal = PatrolArt.pose("stand").duplicate()
			_: goal = PatrolArt.pose("guard").duplicate()
	func _goal(st: float) -> void:
		if act == "walk": phase = fmod(phase + sp * st / WALK_L, 1.0)
		elif act == "run" or act == "dash": phase = fmod(phase + maxf(sp, 1.0) * st / RUN_L, 1.0)
		_row(); var c := clock + nth
		if act == "guard":   # never quite still: up and down on its toes, its fists going round
			goal[P] += 0.020 * sin(c * 2.6); goal[P + 1] += 0.014 * sin(c * 7.4) - 0.006; goal[P + 2] += 0.022 * sin(c * 1.9 + 1.0); goal[C] += 3.0 * sin(c * 2.6 + 0.6); goal[C + 1] += 1.5 * sin(c * 3.7)
			for i in 2: var o := AL + i * 7; goal[o + 1] += 0.016 * sin(c * 7.4 + 0.9 + i * 0.7); goal[o + 2] += 0.022 * sin(c * 3.7 + i * 2.1)
		elif act == "stand": goal[C + 1] += 0.7 * sin(c * 1.5); goal[P] += 0.006 * sin(c * 0.8); goal[C] += 2.0 * sin(c * 0.43)
		if off_t < 1.0:
			off_t = minf(1.0, off_t + st / off_n); var f := 1.0 - smoothstep(0.0, 1.0, off_t)
			for i in NP: goal[i] += off[i] * f
		# thrown about by what hits it: a spring
		if sway_v != Vector3.ZERO or sway != Vector3.ZERO:
			var n := ceili(st / 0.02)
			for i in n: sway_v += (-420.0 * sway - 19.0 * sway_v) * (st / n); sway += sway_v * (st / n)
			if sway.length_squared() < 1e-5 and sway_v.length_squared() < 1e-3: sway = Vector3.ZERO; sway_v = Vector3.ZERO
			goal[C] += sway.y; goal[C + 1] += sway.x; goal[C + 2] += sway.z; goal[P + 1] -= 0.0012 * absf(sway.x); goal[P + 3] += sway.y * 0.35; goal[P + 4] += sway.x * 0.35; goal[P + 5] += sway.z * 0.4; goal[H + 1] += sway.x * 1.5; goal[H + 2] += sway.z * 1.3
	## its head turned to you, its feet kept where they stand
	func _stand(st: float, cam: Transform3D) -> void:
		for i in NP: row[i] = goal[i]
		var yaw: float = e.yaw; var p: Vector3 = e.pos; var c := cos(yaw); var s := sin(yaw); var want := Vector2(sin(clock * 0.6 + nth) * 34.0 * smoothstep(-0.2, 0.5, sin(clock * 0.31 + nth * 1.7)), 4.0)
		if e.alert: var q := cam.origin - p; var lx := q.x * c - q.z * s; var lz := q.x * s + q.z * c; want = Vector2(rad_to_deg(atan2(lx, lz)), clampf(rad_to_deg(atan2(row[P + 1] + 0.72 - q.y, maxf(Vector2(lx, lz).length(), 0.3))), -30.0, 35.0))
		want.x = clampf(want.x, row[C] - 72.0, row[C] + 72.0); look += (want - look) * (1.0 - exp(-st * (13.0 if e.alert else 2.2))); row[H] = look.x; row[H + 1] += look.y - 4.0
		var turned := yaw - last_yaw; last_yaw = yaw; var strides := act == "walk" or act == "run" or act == "dash"
		for i in 2:
			var o := FL + i * 8; var m := 1.0 - 2.0 * i; var x := m * row[o]; var z := row[o + 2]; var w := Vector3(p.x + x * c + z * s, row[o + 1], p.z - x * s + z * c); var wy := yaw + deg_to_rad(m * row[o + 3]); var down := row[o + 6] > 0.75 and row[o + 1] < 0.02; var at := w; var ay := wy
			if not down:   # in the air: from where it left the floor over to where the pose has it
				if held[i] or go_t[i] >= 0.0: carry[i] = Vector3(at_w[i].x - w.x, 0.0, at_w[i].z - w.z) if held[i] else Vector3.ZERO; held[i] = false; go_t[i] = -1.0
				carry[i] *= exp(-st * 11.0); at = w + carry[i]
			elif go_t[i] >= 0.0:   # stepping over to where it should stand
				go_t[i] += st; var u := minf(1.0, go_t[i] / STEP_T); var h := smoothstep(0.0, 1.0, u); var to := w + vel * STEP_T * 0.5 * (1.0 - u); at = from_w[i].lerp(to, h); at.y = 0.055 * sin(PI * u); ay = lerp_angle(from_y[i], wy, h); row[o + 4] += 16.0 * sin(PI * u)
				if u >= 1.0: go_t[i] = -1.0; held[i] = true
			else:
				if not held[i]: held[i] = true; at_w[i] = w + carry[i]; at_y[i] = wy; carry[i] = Vector3.ZERO; fell(i, at_w[i])
				var gap := Vector2(w.x - at_w[i].x, w.z - at_w[i].z); var l := gap.length(); var far := 0.30 if strides else 0.42; var twist := angle_difference(at_y[i], wy)
				if l > far: at_w[i] += Vector3(gap.x, 0, gap.y) * (1.0 - far / l)   # (dragged)
				if absf(twist) > 0.9: at_y[i] = wy - signf(twist) * 0.9
				if not strides and (l > 0.13 or absf(twist) > 0.42) and go_t[1 - i] < 0.0 and (held[1 - i] or l > 0.3): go_t[i] = 0.0; from_w[i] = at_w[i]; from_y[i] = at_y[i]
				at = at_w[i]; ay = at_y[i]
			at_w[i] = Vector3(at.x, 0.0, at.z); at_y[i] = ay; var dx := at.x - p.x; var dz := at.z - p.z; row[o] = m * (dx * c - dz * s); row[o + 1] = at.y; row[o + 2] = dx * s + dz * c; row[o + 3] = m * rad_to_deg(angle_difference(yaw, ay))
		if absf(turned) > 1.0: held = [false, false]   # (turned in one go)
		for i in NP: shown[i] = row[i]
	const STEP_T := 0.17
	var hit_l := Vector3.ZERO; var hit_f := -1; var hit_k := 0.0; var wounds := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]); var wound_n := 0; var wound_f := -1
	## where on its skin a bullet going d met it near p, and the mark of it there (the last six; one a frame, a shotgun's too)
	func _mark(p: Vector3, d: Vector3) -> void:
		if wound_f == hit_f: return
		wound_f = hit_f; d = d.normalized(); var best := INF; var at := Vector3.ZERO
		for b: int in PatrolArt.skin():
			var x := M[b].affine_inverse(); var o := x * (p - d * 0.35); var v := x.basis * d; var q: Dictionary = (PatrolArt._skin[b] as TriangleMesh).intersect_ray(o, v)
			if q.is_empty(): continue
			var t: float = ((q.position as Vector3) - o).dot(v)
			if t < best: best = t; at = q.position
		if best < INF: wounds[wound_n % 6] = Vector4(at.x, at.y, at.z, rng.randf_range(0.013, 0.019)); wound_n += 1; mat.set_shader_parameter("wounds", wounds)

	# ---- what shows round it as it fights (PatrolFx), by the time of what it is at ----
	## whose foot draws a trail from when till when (0 its left, 1 its right); what shows when
	const DRAWN := {"combo": [[1.24, 1.88, 0], [1.93, 2.24, 0], [2.76, 3.32, 1]], "leap": [[0.08, 0.42, 0]]}
	const SHOWN := {"combo": [[1.27, "lift", 0], [1.63, "flick", 0], [2.25, "stomp", 0], [2.86, "swing", 1], [3.19, "kick", 1], [4.02, "lift", 1]], "leap": [[0.0, "spring", 1], [0.30, "fly", 0], [0.72, "land", 0]]}
	var at_t := -1.0; var at_act := ""; var flown := false; var steam := 0.0
	func heel(i: int) -> Vector3: return body.global_transform * (M[FOOT + i * SIDE] * (PatrolArt.ankle0[i] + HEEL))
	func toes(i: int) -> Vector3: return body.global_transform * (M[TOE + i * SIDE] * (PatrolArt.toe0[i] + Vector3(0, 0, 0.075)))
	## which way that leg goes, from its hip to its ankle
	func leg_way(i: int) -> Vector3: return (body.global_transform.basis * (M[FOOT + i * SIDE] * PatrolArt.ankle0[i] - M[THIGH + i * SIDE] * PatrolArt.hip0[i])).normalized()
	func _shows(st: float) -> void:
		if e == null or crew == null: return
		var fx := crew.kicks(); var t: float = e.k.t if act == "combo" or act == "leap" else -1.0; var from := at_t if act == at_act and at_t <= t else -0.001
		if from < 0.0: flown = false
		if t >= 0.0:
			for q: Array in DRAWN[act]:
				if t >= q[0] and t < q[1]: var tr := fx.trail(self, q[2]); if tr != null: fx.feed(tr, heel(q[2]), toes(q[2]))
			for q: Array in SHOWN[act]:
				if q[0] > from and q[0] <= t and t - q[0] < 0.2: _show(q[1], q[2], fx)
		at_act = act; at_t = t
		if row[HOT] > 0.2:   # steam off the back of its neck
			steam += st * 17.0 * row[HOT] * fx.share
			while steam >= 1.0: steam -= 1.0; fx.steam(body.global_transform * (M[NECK] * Vector3(rng.randf_range(-0.05, 0.05), 1.67, -0.09)), Vector3.ZERO)
		if row[EYES] > 1.2: var x := body.global_transform * M[HEAD]; fx.eyes(nth, x * Vector3(0.036, 1.80, 0.105), x * Vector3(-0.036, 1.80, 0.105), minf(row[EYES] - 1.0, 1.5))
	func _show(what: String, i: int, fx: PatrolFx) -> void:
		var p: Vector3 = e.pos; var h := heel(i); var t := toes(i); var mid := (h + t) * 0.5; fx.floor_at(p.y)
		match what:
			"lift": fx.dust(Vector3(mid.x, p.y, mid.z), 4.0, 0.5, 0.24, 0.42)
			"flick": fx.flick(t, Vector3(0, 0.8, 0) + body.global_transform.basis.z * 0.55)
			"stomp": for j in 2: var q := (heel(j) + toes(j)) * 0.5; fx.dust(Vector3(q.x, p.y, q.z), 8.0, 1.25, 0.40)
			"swing": fx.burst(mid + Vector3(0, 0.05, 0), (body.global_transform.basis.z + Vector3(0, 0.25, 0)).normalized(), 0.55)
			"kick": var d := leg_way(i); fx.burst(h + d * 0.07, d, 1.0)
			"spring": fx.dust(Vector3(mid.x, p.y, mid.z), 9.0, 1.15, 0.38); for j in 3: fx.puff(Vector3(mid.x, p.y + 0.08, mid.z), Vector3(0, 0.9 + 0.4 * j, 0), 1.0, 0.14, 0.42, 2.0, 0.5, 0.5, 0.6)
			"fly": if not flown: _fly(fx)
			"land": var m := body.global_transform * Vector3(-0.10, 0.0, 0.14); fx.land(Vector3(m.x, p.y, m.z))
	func _fly(fx: PatrolFx) -> void: flown = true; var d := leg_way(0); fx.floor_at(e.pos.y); fx.burst((heel(0) + toes(0)) * 0.5 + d * 0.06, d, 1.55, true)
	## a blow of its has met you (Robots): which
	func struck(what: String) -> void:
		if crew == null or not e.g.visible: return
		var fx := crew.kicks(); var d: Vector3 = Vector3(sin(e.yaw), 0.0, cos(e.yaw)); fx.floor_at(e.pos.y)
		match what:
			"punch": var i := 1 if int(e.k.n) == 2 else 0; fx.tap(body.global_transform * (M[HAND + i * SIDE] * PatrolArt.wri0[i]) + d * 0.12, d)
			"front": fx.ring((heel(0) + toes(0)) * 0.5, leg_way(0), 0.62, 0.32, 0.85)
			"fly": if not flown: _fly(fx)
	## a foot has just come down there
	func fell(_i: int, at: Vector3) -> void:
		if crew == null: return
		var fast := act == "run" or act == "dash"
		if e.dist < (26.0 if fast else 13.0) and Snd.spare() > 5: Snd.play("patrol_step", 1.0 if fast else 0.45, at, true)
		if (act == "run" or act == "dash") and e.dist < 26.0: var fx := crew.kicks(); fx.floor_at(e.pos.y); fx.dust(Vector3(at.x, e.pos.y, at.z), 2.6, 0.5, 0.26, 0.36, vel * 0.12)

	## where a bullet meets it: its head (its weak spot), its trunk, its thighs and its shins, as its bones are now (as big a target in all as the four balls of the boxes it takes the place of)
	func balls() -> void:
		if e == null or e.parts.size() < 7: return
		var j: Dictionary = PatrolArt.rest.joints; e.parts[0].o = M[HEAD] * Vector3(0, 1.815, 0.02); e.parts[1].o = M[CHEST] * Vector3(0, 1.41, 0.0); e.parts[2].o = M[PELVIS] * Vector3(0, 1.02, 0.0); e.parts[2].o2 = M[CHEST] * (j.waist as Vector3)
		for i in 2: var q := i * SIDE; e.parts[3 + i].o = M[THIGH + q] * PatrolArt.hip0[i]; e.parts[3 + i].o2 = M[THIGH + q] * PatrolArt.knee0[i]; e.parts[5 + i].o = M[SHIN + q] * PatrolArt.knee0[i]; e.parts[5 + i].o2 = M[SHIN + q] * PatrolArt.ankle0[i]

	## it is hit: thrown about by it (a big one more), and marked where a bullet went in
	func hit(at: Vector3, dir, weak: bool, dmg: float, _fx) -> Vector3:
		if dir == null or e == null: return at
		hit_l = body.global_transform.affine_inverse() * at; hit_f = Engine.get_process_frames(); hit_k = dmg
		if e.hit_at == hit_f and not phone and not crew.en.blast: _mark(hit_l, body.global_transform.basis.inverse() * (dir as Vector3))
		var c := cos(e.yaw); var s := sin(e.yaw); var d := Vector3(dir.x * c - dir.z * s, dir.y, dir.x * s + dir.z * c); var r := at - (e.pos as Vector3); var rx := r.x * c - r.z * s; var rz := r.x * s + r.z * c; var f := clampf(dmg / 34.0, 0.25, 1.6) * (1.3 if weak else 1.0)
		sway_v += Vector3(d.z * 150.0, clampf((rz * d.x - rx * d.z) * 5.0, -1.0, 1.0) * 120.0, d.x * 110.0) * f; sway_v = sway_v.limit_length(420.0); return at

	# ---- its end ----
	var how := ""; var age := 0.0; var rag: Rag = null; var at0 := Vector3.ZERO; var pole: Array[Vector3] = [Vector3.BACK, Vector3.BACK, Vector3.FORWARD, Vector3.FORWARD]
	## it is shot down: its power goes, and it falls as it was going, thrown the way the shot went. True: nothing more is made of it (Enemies.kill)
	func die(weak: bool, dir) -> bool:
		var known := hit_f == Engine.get_process_frames(); var push: Vector3 = (dir as Vector3) if dir != null else Vector3.ZERO; var big: bool = crew.en.blast; how = "blown" if big else ("head" if weak else "shot"); age = 0.0; at0 = e.pos
		if flash_on: glow("")
		var turned := Basis(Vector3.UP, e.yaw)
		for b in NB: M[b] = Transform3D(turned) * M[b]
		e.g.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * e.scale), at0); mi.custom_aabb = AABB(Vector3.ONE * -7.0, Vector3.ONE * 14.0); stand.custom_aabb = mi.custom_aabb
		if lod < 0: lod = want_lod(); mi.mesh = PatrolArt.meshes()[lod]
		rag = Rag.new(); rag.begin(self, vel.limit_length(9.0), push, turned * hit_l if known else Vector3(0, 1.2, 0), hit_k, big); put_rag()
		var fx := crew.kicks(); fx.floor_at(at0.y); fx.short_out(at0 + (turned * hit_l if known else Vector3(0, 1.2, 0)), push, big)
		Snd.play("patrol_die", 1.0, e.pos + Vector3(0, 1.0, 0), true); return true
	## each frame once it is down (Enemies.update_dying)
	func fall(dt: float, cam: Transform3D) -> void:
		if how == "": return
		tick += 1; clock += dt; age += dt; e.dist = cam.origin.distance_to(at0 + rag.p[Rag.WA]); shade(); var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = PatrolArt.meshes()[lod]
		if rag.run(dt): put_rag()
		_smoulder(dt)
		row[EYES] = (2.4 if fmod(age * 17.0 + nth * 0.3, 1.0) < 0.5 else 0.15) * clampf(1.4 - age * 1.9, 0.0, 1.0); mat.set_shader_parameter("eye", row[EYES])
		var down := smoothstep(3.3, 4.7, float(e.dead_t)) * 0.75; e.g.position = at0 - Vector3(0, down, 0)
	## as it goes down and lies there: smoke out of its trunk, sparks and little arcs, fewer and fewer; dust as it comes down
	var smoke_t := 0.0; var spit_t := 0.15; var knock_t := 0.0; var knocks := 0
	func _smoulder(dt: float) -> void:
		var fx := crew.kicks(); knock_t -= dt; smoke_t -= dt; spit_t -= dt; var p := at0 + rag.p[Rag.WA].lerp(rag.p[Rag.NK], 0.6)
		if rag.knock > 1.1 and knock_t <= 0.0 and knocks < 3:
			knock_t = 0.16; fx.dust(Vector3(p.x, rag.floor_y, p.z), 7.0 if rag.knock > 2.0 else 4.0, 0.9, 0.34, 0.42)
			if knocks == 0 or rag.knock > 2.4: Snd.play("patrol_fall", clampf(rag.knock / 3.0, 0.5, 1.0) * (1.0 if knocks == 0 else 0.6), p, true)
			knocks += 1
		if knock_t <= 0.0: rag.knock = 0.0
		if smoke_t <= 0.0 and age < 3.2: smoke_t = (0.07 + age * 0.05) / fx.share; fx.puff(p + fx._dir() * 0.07, Vector3(0, 0.45, 0) + fx._dir() * 0.12, rng.randf_range(0.9, 1.7), 0.09, rng.randf_range(0.34, 0.58), 1.6, 0.4, 0.44 * clampf(1.3 - age * 0.35, 0.0, 1.0), 0.05)
		if spit_t <= 0.0 and age < 2.6:
			spit_t = rng.randf_range(0.10, 0.34) * (1.0 + age); var q := at0 + rag.p[[Rag.NK, Rag.WA, Rag.SH, Rag.HI + 1][rng.randi() % 4]]; fx.arc(q, q + fx._dir() * rng.randf_range(0.12, 0.26))
			for i in fx._n(5.0): fx.spark(0, q, (fx._dir() + Vector3(0, 0.6, 0)).normalized() * rng.randf_range(0.8, 3.0), rng.randf_range(0.2, 0.5), 0.004, 0.0, 1.8, 9.0, (PatrolFx.BLUE if i % 2 else PatrolFx.GOLD) * rng.randf_range(0.8, 1.3))
	## its bones from where the fall's points are
	func put_rag() -> void:
		var q := rag.p; var j: Dictionary = PatrolArt.rest.joints; var cb := Rag.frame(q[Rag.SH] - q[Rag.SH + 1], q[Rag.NK] - q[Rag.WA]) * PatrolArt.rag0[0]; var mh := (q[Rag.HI] + q[Rag.HI + 1]) * 0.5; var pb := Rag.frame(q[Rag.HI] - q[Rag.HI + 1], q[Rag.WA] - mh) * PatrolArt.rag0[1]
		M[CHEST] = about(cb, j.waist, q[Rag.WA]); M[4] = M[CHEST]; M[PELVIS] = about(pb, (PatrolArt.hip0[0] + PatrolArt.hip0[1]) * 0.5, mh); var hb := arc((cb * (Rag.HEAD_AT - (j.neck as Vector3))).normalized(), (q[Rag.HC] - q[Rag.NK]).normalized()) * cb
		M[NECK] = about(mid(cb, hb, 0.45), j.neck, M[CHEST] * (j.neck as Vector3)); M[HEAD] = about(hb, j.head, M[NECK] * (j.head as Vector3))
		for i in 2:
			var sh := M[CHEST] * PatrolArt.sh0[i]; var x := _pin(i, sh, q[Rag.EL + i], q[Rag.WR + i], -cb.z); _forearm(i, sh, q[Rag.EL + i], q[Rag.WR + i], x, 10.0, 6.0)
			var hip := M[PELVIS] * PatrolArt.hip0[i]; x = -_pin(2 + i, hip, q[Rag.KN + i], q[Rag.AN + i], pb.z); var bs := _shin(i, hip, q[Rag.KN + i], q[Rag.AN + i], x); var bf := arc((bs * (PatrolArt.toe0[i] - PatrolArt.ankle0[i])).normalized(), (q[Rag.TO + i] - q[Rag.AN + i]).normalized()) * bs
			_foot(i, bf, M[SHIN + i * SIDE] * PatrolArt.ankle0[i], bf)
		row[AL + 6] = 0.35; row[AR + 6] = 0.35; _send()
	## the way a joint's pin lies, from the three points of its limb (nearly straight: as it last was)
	func _pin(n: int, a: Vector3, b: Vector3, c: Vector3, like: Vector3) -> Vector3:
		var u := (c - a).normalized(); var k := b - a; k -= u * u.dot(k)
		if k.length_squared() > 0.0004: pole[n] = k.normalized()
		k = pole[n] - u * u.dot(pole[n])
		if k.length_squared() < 0.01: k = like - u * u.dot(like)
		return u.cross(k).normalized()

	# ---- the bones ----
	static func turn(yaw: float, pitch: float, roll: float) -> Basis: return Basis(Vector3.UP, deg_to_rad(yaw)) * Basis(Vector3.RIGHT, deg_to_rad(pitch)) * Basis(Vector3(0, 0, 1), deg_to_rad(-roll))
	static func about(b: Basis, pivot: Vector3, to: Vector3) -> Transform3D: return Transform3D(b, to - b * pivot)   # (a bone turned so, its joint brought there)
	static func mid(a: Basis, b: Basis, k: float) -> Basis: return Basis(a.get_rotation_quaternion().slerp(b.get_rotation_quaternion(), k))
	## the least turn that lays a on b
	static func arc(a: Vector3, b: Vector3) -> Basis:
		var c := a.dot(b)
		if c > 0.99999: return Basis.IDENTITY
		if c < -0.99999: return Basis(Vector3.RIGHT, PI)
		return Basis(a.cross(b).normalized(), acos(c))
	static func hips_of(r: PackedFloat32Array) -> Transform3D: return about(turn(r[P + 3], r[P + 4], r[P + 5]), Vector3(0, HIP_Y, 0.0195), Vector3(r[P], r[P + 1], r[P + 2]))
	## the chest on the hips: two hinges, one at the belly's foot and one at its top, each taking half
	static func chest_of(r: PackedFloat32Array) -> Transform3D:
		var h := hips_of(r); var c := turn(r[C], r[C + 1], r[C + 2]); var a: Vector3 = PatrolArt.rest.joints.pelvis; var b: Vector3 = PatrolArt.rest.joints.waist; return about(c, b, h * a + mid(h.basis, c, 0.5) * (b - a))

	## every bone from the row of numbers
	func put() -> void:
		var r := row; M[PELVIS] = hips_of(r); var low := 0.0; var most := (PatrolArt.L1 + PatrolArt.L2) * 0.998
		for i in 2:   # (let down until its feet reach where they stand)
			var o := FL + i * 8
			if r[o + 6] < 0.6: continue
			var h := M[PELVIS] * PatrolArt.hip0[i]; var dx := (1.0 - 2.0 * i) * r[o] - h.x; var dz := r[o + 2] - h.z + 0.05 * sin(deg_to_rad(maxf(r[o + 4], 0.0))); var up := PatrolArt.ankle0[i].y + r[o + 1] + 0.14 * sin(deg_to_rad(maxf(r[o + 4], 0.0))); low = maxf(low, h.y - up - sqrt(maxf(most * most - dx * dx - dz * dz, 0.04)))
		if low > 0.0: r[P + 1] -= minf(low, 0.3); M[PELVIS] = hips_of(r)
		M[CHEST] = chest_of(r); var j: Dictionary = PatrolArt.rest.joints
		var hd := turn(r[H], r[H + 1], r[H + 2]); M[NECK] = about(mid(M[CHEST].basis, hd, 0.45), j.neck, M[CHEST] * (j.neck as Vector3)); M[HEAD] = about(hd, j.head, M[NECK] * (j.head as Vector3)); M[4] = M[CHEST]
		for i in 2: _leg(i); _arm(i)
		_send()
	func _leg(i: int) -> void:
		var r := row; var o := FL + i * 8; var s := 1.0 - 2.0 * i; var B := M[PELVIS].basis; var hip := M[PELVIS] * PatrolArt.hip0[i]; var w := clampf(r[o + 6], 0.0, 1.0); var flat := Basis(Vector3.UP, deg_to_rad(s * r[o + 3]))
		var ank := Vector3(s * r[o], PatrolArt.ankle0[i].y + r[o + 1], r[o + 2]); var ball := PatrolArt.toe0[i] - PatrolArt.ankle0[i]; var foot := flat * Basis(Vector3.RIGHT, deg_to_rad(r[o + 4])) * Basis(Vector3(0, 0, 1), deg_to_rad(-s * r[o + 5]))
		var pin := ball if r[o + 4] >= 0.0 else HEEL; ank += (flat * pin - foot * pin) * w; var d := ank - hip; var l := minf(d.length(), (PatrolArt.L1 + PatrolArt.L2) * 0.9995); var u := d.normalized()   # (pin: it turns on its ball as the heel comes up, on its heel as the toes do)
		var k := B * (arc(Vector3.DOWN, B.inverse() * u) * Vector3(0, 0, 1)); k = k.lerp(flat.z, 0.8 * w); k = Basis(u, deg_to_rad(s * r[o + 7])) * k; k = (k - u * u.dot(k)).normalized()
		var a := (PatrolArt.L1 * PatrolArt.L1 - PatrolArt.L2 * PatrolArt.L2 + l * l) / (2.0 * l); var kn := hip + u * a + k * sqrt(maxf(PatrolArt.L1 * PatrolArt.L1 - a * a, 0.0)); ank = hip + u * l; var bs := _shin(i, hip, kn, ank, k.cross(u).normalized())
		var air := bs * Basis(Vector3.RIGHT, deg_to_rad(r[o + 4])) * Basis(Vector3(0, 0, 1), deg_to_rad(-s * r[o + 5])); var bf := foot if w >= 1.0 else mid(air, foot, w)
		_foot(i, bf, ank, bf * Basis(Vector3.RIGHT, -deg_to_rad(clampf(r[o + 4], 0.0, 60.0)) * w - 0.12 * (1.0 - w)))   # (the toes stay down as the heel comes up)
	## a thigh and its shin from where the hip, the knee and the ankle are (x: the way the knee's pin lies); the shin's turn
	func _shin(i: int, hip: Vector3, kn: Vector3, ank: Vector3, x: Vector3) -> Basis:
		var q := i * SIDE; var bt := PatrolArt._ax(x, hip - kn) * PatrolArt.th0[i]; var bs := PatrolArt._ax(x, kn - ank) * PatrolArt.sn0[i]; M[THIGH + q] = about(bt, PatrolArt.hip0[i], hip); M[SHIN + q] = about(bs, PatrolArt.knee0[i], kn); M[KNEE + q] = about(mid(bt, bs, 0.5), PatrolArt.knee0[i], kn); return bs
	func _foot(i: int, bf: Basis, ank: Vector3, toes: Basis) -> void: var q := i * SIDE; M[FOOT + q] = about(bf, PatrolArt.ankle0[i], ank); M[TOE + q] = about(toes, PatrolArt.toe0[i], M[FOOT + q] * PatrolArt.toe0[i])
	func _arm(i: int) -> void:
		var r := row; var o := AL + i * 7; var s := 1.0 - 2.0 * i; var Ch := M[CHEST]; var B := Ch.basis; var sh := Ch * PatrolArt.sh0[i]; var wr := Ch * (Vector3(0, PatrolArt.sh0[0].y, PatrolArt.sh0[0].z) + Vector3(s * r[o], r[o + 1], r[o + 2]))
		var d := wr - sh; var l := clampf(d.length(), 0.12, (PatrolArt.U1 + PatrolArt.U2) * 0.9995); var u := d.normalized(); var ed := Basis(u, deg_to_rad(s * r[o + 3])) * (B * (arc(Vector3.DOWN, B.inverse() * u) * Vector3(0, 0, -1))); ed = (ed - u * u.dot(ed)).normalized()
		var a := (PatrolArt.U1 * PatrolArt.U1 - PatrolArt.U2 * PatrolArt.U2 + l * l) / (2.0 * l); var el := sh + u * a + ed * sqrt(maxf(PatrolArt.U1 * PatrolArt.U1 - a * a, 0.0)); _forearm(i, sh, el, sh + u * l, u.cross(ed).normalized(), r[o + 4], r[o + 5])
	## an upper arm, its forearm and its hand from where the shoulder, the elbow and the wrist are (x: the way the elbow's pin lies); the fist turned, and bent in (degrees)
	func _forearm(i: int, sh: Vector3, el: Vector3, wr: Vector3, x: Vector3, twist: float, bend: float) -> void:
		var q := i * SIDE; var s := 1.0 - 2.0 * i; var bu := PatrolArt._ax(x, sh - el) * PatrolArt.ua0[i]; var bf := PatrolArt._ax(x, el - wr) * PatrolArt.fa0[i]; M[UARM + q] = about(bu, PatrolArt.sh0[i], sh); M[FARM + q] = about(bf, PatrolArt.elb0[i], el); M[PAD + q] = about(mid(M[CHEST].basis, bu, 0.5), PatrolArt.sh0[i], sh)
		var f := (wr - el).normalized(); var n := Basis(f, deg_to_rad(s * twist)) * (bf * PatrolArt.hn0[i]); var ax := n.cross(f) * -s; var be := Basis(ax, deg_to_rad(-s * bend)); f = be * f; n = be * n   # (ax: toward the forefinger)
		M[HAND + q] = about(Basis(ax, n, f) * PatrolArt.hd0[i], PatrolArt.wri0[i], wr)
	func _send() -> void:
		for b in NB:
			var B := M[b].basis; var t := M[b].origin; var k := b * 3; rows[k] = Vector4(B.x.x, B.y.x, B.z.x, t.x); rows[k + 1] = Vector4(B.x.y, B.y.y, B.z.y, t.y); rows[k + 2] = Vector4(B.x.z, B.y.z, B.z.z, t.z)
		mat.set_shader_parameter("bones", rows); mat.set_shader_parameter("grip", Vector2(row[AL + 6], row[AR + 6])); mat.set_shader_parameter("eye", row[EYES])

# =====================================================================================================================
## its fall: seventeen points tied to one another as its frame ties its joints, each let fall by itself (as a cloth's threads are
## worked out), coming down on the floor and off what stands about. Stiff at first, as its joints lose their power, then limp
# =====================================================================================================================
class Rag:
	const HC := 0; const NK := 1; const WA := 2; const SH := 3; const HI := 5; const EL := 7; const WR := 9; const KN := 11; const AN := 13; const TO := 15; const N := 17   # (its head, its neck, its waist; the shoulders, the hips, the elbows, the wrists, the knees, the ankles, the toes: the left one first)
	const HEAD_AT := Vector3(0.0, 1.80, 0.015)
	const ROUND := [0.115, 0.07, 0.11, 0.095, 0.095, 0.10, 0.10, 0.055, 0.055, 0.05, 0.05, 0.065, 0.065, 0.055, 0.055, 0.035, 0.035]   # (how thick it is there: m)
	const TIES := [[SH, SH + 1], [SH, NK], [SH + 1, NK], [SH, WA], [SH + 1, WA], [NK, WA], [HI, HI + 1], [HI, WA], [HI + 1, WA], [HC, NK], [SH, EL], [SH + 1, EL + 1], [EL, WR], [EL + 1, WR + 1], [HI, KN], [HI + 1, KN + 1], [KN, AN], [KN + 1, AN + 1], [AN, TO], [AN + 1, TO + 1]]
	const BENDS := [[HC, WA, 0.56], [HC, SH, 0.24], [HC, SH + 1, 0.24], [NK, HI, 0.44], [NK, HI + 1, 0.44], [SH, HI, 0.36], [SH + 1, HI + 1, 0.36], [SH, WR, 0.22], [SH + 1, WR + 1, 0.22], [HI, AN, 0.36], [HI + 1, AN + 1, 0.36], [KN, TO, 0.40], [KN + 1, TO + 1, 0.40], [KN, KN + 1, 0.13], [AN, AN + 1, 0.12], [EL, HI, 0.16], [EL + 1, HI + 1, 0.16]]   # no nearer to one another than this
	const STEP := 1.0 / 60.0
	var p := PackedVector3Array(); var o := PackedVector3Array(); var at := Vector3.ZERO; var ties := PackedFloat32Array(); var was := PackedFloat32Array(); var walls: Array[AABB] = []; var wall_t := 0.0; var t := 0.0; var acc := 0.0; var still := 0.0; var floor_y := 0.0; var knock := 0.0; var down := false; var g := 9.8; var slack := 7.0   # (slack: how soon its joints give)
	static func frame(x: Vector3, y: Vector3) -> Basis: var a := x.normalized(); var b := (y - a * a.dot(y)).normalized(); return Basis(a, b, a.cross(b))
	## from its bones as they are (r.M, turned as the world is): how it goes, which way the shot threw it, where that met it, how hard, whether a blast did
	func begin(r: Rig, v: Vector3, push: Vector3, hit: Vector3, dmg: float, big: bool) -> void:
		at = r.at0; p.resize(N); o.resize(N); var j: Dictionary = PatrolArt.rest.joints; p[HC] = r.M[HEAD] * HEAD_AT; p[NK] = r.M[CHEST] * (j.neck as Vector3); p[WA] = r.M[CHEST] * (j.waist as Vector3)
		for i in 2:
			var q := i * SIDE; p[SH + i] = r.M[CHEST] * PatrolArt.sh0[i]; p[HI + i] = r.M[PELVIS] * PatrolArt.hip0[i]; p[EL + i] = r.M[FARM + q] * PatrolArt.elb0[i]; p[WR + i] = r.M[HAND + q] * PatrolArt.wri0[i]; p[KN + i] = r.M[SHIN + q] * PatrolArt.knee0[i]; p[AN + i] = r.M[FOOT + q] * PatrolArt.ankle0[i]; p[TO + i] = r.M[FOOT + q] * PatrolArt.toe0[i]
		if PatrolArt.rag0.is_empty(): PatrolArt.rag0 = [frame(PatrolArt.sh0[0] - PatrolArt.sh0[1], (j.neck as Vector3) - (j.waist as Vector3)).transposed(), frame(PatrolArt.hip0[0] - PatrolArt.hip0[1], (j.waist as Vector3) - (PatrolArt.hip0[0] + PatrolArt.hip0[1]) * 0.5).transposed()]
		for q: Array in TIES: ties.push_back(p[q[0]].distance_to(p[q[1]]))
		for q: Array in BENDS: was.push_back(p[q[0]].distance_to(p[q[1]]))
		var f := clampf(dmg / 34.0, 0.6, 2.2) * (2.6 if not big else 3.6); var rng := r.rng; var spin := rng.randf_range(-0.8, 0.8); var u := Vector3(push.x, 0.0, push.z).normalized(); var over := Vector3.ZERO; var limb: Array[Vector3] = []
		if big: slack = 18.0; over = Vector3(-u.z, 0.0, u.x) * rng.randf_range(2.5, 5.5) + Vector3(0.0, spin * 2.5, 0.0)   # (a blast throws it over, its feet first, each of its limbs its own way)
		for i in 4: limb.push_back(Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.3, 1.0), rng.randf_range(-1.0, 1.0)) * (3.2 if big else 0.5))
		for i in N:
			var d := p[i] - hit; var k := 0.30 + 0.9 * exp(-d.length_squared() / 0.10) if not big else rng.randf_range(0.8, 1.15); var w := v * (0.9 if i < AN else 0.6) + push * f * k + Vector3(p[i].z, 0.0, -p[i].x) * spin
			if big: w += over.cross(p[i] - p[WA]); w.y += 3.0
			if i >= EL: w += limb[(0 if i < KN else 2) + (i - EL) % 2] * (0.5 if i < WR or (i >= KN and i < AN) else 1.0)
			o[i] = p[i] - w * STEP
		floor_y = Phys.ground_at(at.x, at.y + 0.3, at.z, 0.2); _look()
	## what stands about it (looked at anew as it goes)
	func _look() -> void:
		walls.clear(); var c := at + p[WA]; var f := floor_y + 0.08; wall_t = 0.15
		for b in Phys.query_near(c.x - 1.8, c.z - 1.8, c.x + 1.8, c.z + 1.8):
			if b.maxy > f and b.miny < c.y + 1.5: var y := minf(b.miny, floor_y - 1.0) if b.miny < f else b.miny; walls.push_back(AABB(Vector3(b.minx, y, b.minz) - at, Vector3(b.maxx - b.minx, b.maxy - y, b.maxz - b.minz)))
	## dt seconds on: false once it lies still
	func run(dt: float) -> bool:
		if still > 0.3: return false
		acc = minf(acc + dt, STEP * 4.0); var moved := false
		while acc >= STEP: acc -= STEP; _step(); moved = true
		return moved
	func _step() -> void:
		t += STEP; wall_t -= STEP
		if wall_t <= 0.0: _look()
		var gone := 0.0; var fall := Vector3(0, -g * STEP * STEP, 0); var stiff := 0.5 * exp(-t * slack)
		for i in N:   # (gone: whether anything still moves; its feet left out, one of which may go on turning on the floor, slowly, till its ankle is content)
			var v := (p[i] - o[i]) * 0.996; o[i] = p[i]; p[i] += v + fall
			if i < AN: gone = maxf(gone, v.length_squared())
		for n in 4:
			for k in TIES.size():
				var a: int = TIES[k][0]; var b: int = TIES[k][1]; var d := p[b] - p[a]; var l := maxf(d.length(), 1e-4); d *= (l - ties[k]) / l * 0.5; p[a] += d; p[b] -= d
			for k in BENDS.size():
				var a: int = BENDS[k][0]; var b: int = BENDS[k][1]; var d := p[b] - p[a]; var l := maxf(d.length(), 1e-4); var to := maxf(lerpf(l, was[k], stiff), float(BENDS[k][2]))
				if to != l: d *= (l - to) / l * 0.5; p[a] += d; p[b] -= d
			_joints()
			if n % 2 == 1: _meet()
		still = still + STEP if gone < 1.1e-5 and t > 0.6 else 0.0   # (0.2 m/s)
	## its knees go forward and its elbows back, no other way
	func _joints() -> void:
		var x := p[HI] - p[HI + 1]; var z := x.cross(p[WA] - (p[HI] + p[HI + 1]) * 0.5).normalized(); var cz := (p[SH] - p[SH + 1]).cross(p[NK] - p[WA]).normalized()
		for i in 2:
			var k := (p[KN + i] - (p[HI + i] + p[AN + i]) * 0.5).dot(z)
			if k < 0.01: var d := z * (0.01 - k) * 0.5; p[KN + i] += d; p[HI + i] -= d * 0.5; p[AN + i] -= d * 0.5
			k = (p[EL + i] - (p[SH + i] + p[WR + i]) * 0.5).dot(cz)
			if k > 0.10: var d := cz * (0.10 - k) * 0.4; p[EL + i] += d; p[WR + i] -= d * 0.6
			k = (p[TO + i] - p[AN + i]).dot(z)
			if k < 0.02: p[TO + i] += z * (0.02 - k) * 0.5
	func _meet() -> void:
		var fl := floor_y - at.y
		for i in N:
			var r: float = ROUND[i]; var q := p[i]
			if q.y < fl + r:
				var v := (q - o[i]) / STEP; q.y = fl + r; knock = maxf(knock, -v.y * (1.0 if i < EL else 0.35)); down = down or (i < EL and v.y < -0.4); p[i] = q; o[i] = Vector3(lerpf(o[i].x, q.x, 0.42), q.y + minf(v.y, 0.0) * STEP * 0.16, lerpf(o[i].z, q.z, 0.42))
			for b in walls:
				var lo := b.position; var hi := b.end; var c := q.clamp(lo, hi); var d := q - c; var l := d.length_squared()
				if l >= r * r: continue
				if l > 1e-8:   # (it touches it; come down on top of it: heard as on the floor)
					q = c + d * (r / sqrt(l))
					if d.y > 0.0 and d.y * d.y > l * 0.5: knock = maxf(knock, (o[i].y - p[i].y) / STEP * (1.0 if i < EL else 0.35))
				else:   # in it: out the way it came
					var w := o[i]; var n := 1; var deep := INF
					for k in 3:
						var up := hi[k] - q[k] + r; var dn := q[k] - lo[k] + r; var m := up if w[k] > (lo[k] + hi[k]) * 0.5 else dn
						if m < deep: deep = m; n = k
					q[n] = hi[n] + r if w[n] > (lo[n] + hi[n]) * 0.5 else lo[n] - r
				p[i] = q; o[i] = o[i].lerp(q, 0.4)
