class_name SaberArt
extends SaberBones
## The light-saber man (1.102.0, the owner's; their words are in the README; with three pictures of him, from the
## front, behind and the side, and two films of him fighting): with a single red blade held in both hands he is 1-1's boss (the
## kit "saber"), with a blue one in each hand 1-3's (the kit "duel": Duelist; with "saber2", as one of the crowd, he is in no stage
## since 1.107.0, the owner's). A light grey linen festival coat (a hanten) with black lettering
## and squares, a pink sash, light shorts, bare legs, white split-toed boots. His shape and what he wears are measured from the
## pictures; his face is a man's of our own (tools/saber makes the four meshes, the hilts and the two pictures in art/saber).
## One skinned mesh a man, by distance one of four; 60 bones posed here and given to the shader in a uniform (no Skeleton3D).
## How he moves: his cuts and his running are recordings of people (the CMU motion capture database, free for any use) laid on
## his own bones (tools/saber/moves.py), his stances the films'. Whatever he turns to next, the way he was moving dies away into it
## (_settle), so that nothing he does begins or ends with a jerk; his feet stand where they stand till they lift.
## The blades: white hot, their light round them and on him, threads of lightning, the fan a cut leaves in the air.
## All of it only shows: when he swings, how long it takes, how far it reaches and what it costs you, his speed, his health and
## the balls the bullets meet are Enemies' as ever, and nothing here draws on the fights' random numbers.
## The other men of 1-2 are he as well, each with a weapon of his own (the owner's): what they hold and how is WieldArt's.

const BANDS := [5.5, 15.0, 34.0]      # (metres: how near the finest mesh is, the next, the third; the plainest beyond)
const LONG := 0.92                    # the blade
const MOUTH := [0.094, 0.080]         # where it leaves the hilt, from the middle of the hand: the red one's, the blue one's
const LOW := -0.098                   # the left hand's middle under the right one's, on the red one's long hilt
const HUE := [Vector3(1.0, 0.085, 0.10), Vector3(0.13, 0.40, 1.0)]          # their colours as the screen shows them
const LIGHT := [Vector3(1.0, 0.055, 0.045), Vector3(0.075, 0.26, 1.0)]      # and as light
const ROW := 39; const RROW := 51; const HZ := 60.0      # (moves.py: a frame's numbers, a running one's with the feet; frames a second)
const HIST := 12                      # how many of a blade's last places its fan is drawn through

static var _meshes: Array = []; static var _hilts: Array = []; static var _blade: Mesh = null; static var _fan: Mesh = null; static var _pool: Mesh = null
static var _shaders := {}; static var _made := 0
static var _off := PackedVector3Array()      # each joint from its parent's, at rest
static var _fr: Array[Basis] = []            # each limb's two bones' frames at rest (undone): the arms' (left, right), the legs'
static var _len := PackedFloat32Array()      # and how long the two are
static var _hilt0: Array[Transform3D] = []   # a hilt in the right hand, in the left one, at rest, from that hand's joint
static var _slv0: Array[Basis] = []          # how the sleeves lie at rest (undone): the upper arm's, the forearm's, left then right
static var _d := PackedFloat32Array(); static var _t := {}      # the moves: their numbers, and where each is
static var _hang: Array[Projection] = []     # how the coat's helper bones go with an arm (tools/saber/learn.py: hang.bin): for each of five, for each row of its matrix, eight pieces of four features
static var _st := {}                         # the stances, read once: [hips, right wrist, elbow, left wrist, elbow], [hips, chest, right collar, hand, left collar, hand]

static func meshes() -> Array:
	if _meshes.is_empty():
		for i in 4: _meshes.push_back(load("res://art/saber/saber_%d.res" % i))
		for c in ["red", "blue"]: _hilts.push_back([load("res://art/saber/hilt_%s_0.res" % c), load("res://art/saber/hilt_%s_1.res" % c)])
		_blade = _strip(1); _fan = _strip(32); var p := PlaneMesh.new(); p.size = Vector2(3.6, 3.6); _pool = p
	return _meshes

## two strips (one for each blade) of n steps along, for the shaders to put where the blades are: UV across and along, UV2.x which
static func _strip(n: int) -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); var ix := PackedInt32Array()
	for b in 2:
		for i in n + 1:
			for x in 2: v.push_back(Vector3(x, i, b) * 0.001); u.push_back(Vector2(x, float(i) / n)); u2.push_back(Vector2(b, 0))
			if i < n: var o := (b * (n + 1) + i) * 2; ix.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TEX_UV2] = u2; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

const LIMBS := [[B_UAL, B_FAL, B_HANDL], [B_UAR, B_FAR, B_HANDR], [B_THL, B_SHL, B_FTL], [B_THR, B_SHR, B_FTR]]
static func _ready_made() -> void:
	if not _off.is_empty(): return
	for b in NB: _off.push_back(REST[b] if PARENT[b] < 0 else (REST[b] as Vector3) - (REST[PARENT[b]] as Vector3))
	for i in 4:
		var a: Vector3 = REST[LIMBS[i][0]]; var m: Vector3 = REST[LIMBS[i][1]]; var w: Vector3 = REST[LIMBS[i][2]]; var u := (w - a).normalized(); var pole := m - (a + u * (m - a).dot(u)) if i < 2 else Vector3.BACK
		_fr.push_back(ElderArt.frame(m - a, pole).transposed()); _fr.push_back(ElderArt.frame(w - m, pole).transposed()); _len.push_back(a.distance_to(m)); _len.push_back(m.distance_to(w))
	for h: Array in [HAND_R, HAND_L]: _hilt0.push_back(Transform3D(_hilt_axes(h[3], h[1]), (h[2] as Vector3) - (REST[B_HANDR if h == HAND_R else B_HANDL] as Vector3)))
	for i in 2:
		var sg := 1.0 if i == 0 else -1.0
		for k in 2: var d: Vector3 = ARM_L[k]; d.x *= sg; _slv0.push_back(hang(d, sg).transposed())
	var r: Resource = load("res://art/saber/moves.res"); _d = r.get_meta("d"); var h := r.get_meta("h") as PackedFloat32Array
	for o in 15:      # (60 rows of 32: the outputs four by four, the features four by four)
		for k in 8:
			var c: Array[Vector4] = []
			for i in 4: c.push_back(Vector4(h[(o * 4) * 32 + k * 4 + i], h[(o * 4 + 1) * 32 + k * 4 + i], h[(o * 4 + 2) * 32 + k * 4 + i], h[(o * 4 + 3) * 32 + k * 4 + i]))
			_hang.push_back(Projection(c[0], c[1], c[2], c[3]))
	for k: String in r.get_meta("t"): var q: Array = r.get_meta("t")[k]; _t[k] = [int(q[0]), int(q[1])] + q.slice(2)
	for k: String in ["idle1", "guard1", "run1", "idle2", "guard2", "run2"]: var o: int = _t[k][0]; _st[k] = [[v3(_d, o), v3(_d, o + 15), v3(_d, o + 22), v3(_d, o + 29), v3(_d, o + 36)], [qt(_d, o + 3), qt(_d, o + 7), qt(_d, o + 11), qt(_d, o + 18), qt(_d, o + 25), qt(_d, o + 32)]]
static func v3(d: PackedFloat32Array, i: int) -> Vector3: return Vector3(d[i], d[i + 1], d[i + 2])
static func qt(d: PackedFloat32Array, i: int) -> Quaternion: return Quaternion(d[i], d[i + 1], d[i + 2], d[i + 3]).normalized()
## a hilt's three axes: y up the blade, z the way the palm that holds it faces
static func _hilt_axes(d: Vector3, p: Vector3) -> Basis: var z := (p - d * p.dot(d)).normalized(); return Basis(d.cross(z), d, z)
## a sleeve on an arm that goes along d: its under side hangs down, whichever way the arm is turned
static func hang(d: Vector3, sg: float) -> Basis: return ElderArt.frame(d, up_side(d, sg))
static func up_side(d: Vector3, sg: float) -> Vector3: return Vector3(0.40 * sg * -d.y, 1.0, 0.48 * -d.y)   # (hanging straight down its upper side is out and ahead)

# ---- how it is drawn ----
static func _shader(k: String) -> Shader:
	if not _shaders.has(k):
		var s := Shader.new(); var see := "#define SHOWN_ADD\n" + Gfx.ALBEDO_GLSL + "uniform float exposure = 1.0;\n" + Gfx.UNSHOW_GLSL + Gfx.SHOWN_GLSL + SEEN_GLSL
		match k:
			"body": s.code = BODY_SHADER % [", shadows_disabled" if Gfx.fplus else "", Gfx.ALBEDO_GLSL + LINE_GLSL]
			"hilt": s.code = HILT_SHADER % [", shadows_disabled" if Gfx.fplus else "", Gfx.ALBEDO_GLSL + LINE_GLSL]
			"blade": s.code = BLADE_SHADER % see
			"fan": s.code = FAN_SHADER % see
			"pool": s.code = POOL_SHADER % [LINE_GLSL, see]
		_shaders[k] = s
	return _shaders[k]

## the light a blade (the line from a to b; a.w how bright) throws on p, which faces n: from the part of it that is nearest
const LINE_GLSL := """
float line_light(vec3 p, vec3 n, vec4 a, vec4 b) {
	vec3 ab = b.xyz - a.xyz; vec3 l = a.xyz + ab * clamp(dot(p - a.xyz, ab) / max(dot(ab, ab), 1e-5), 0.0, 1.0) - p; float d2 = dot(l, l) + 1e-5;
	return a.w * max(dot(n, l) * inversesqrt(d2) * 0.8 + 0.2, 0.0) / (d2 * 4.0 + 0.12);
}
"""
## added to the picture as it is shown, the same on both renderers: c, 0..1 a channel
const SEEN_GLSL := """
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
#define ADD(c) { vec4 sh_ = shown(min(c, vec3(1.0)), 1.0, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = sh_.rgb; ALPHA = sh_.a; }
#else
#define ADD(c) { ALBEDO = albedo_of(unshow(min(c, vec3(1.0)))); ALPHA = 1.0; }
#endif
float h1(float n) { n = fract(n * 0.1031); n *= n + 33.33; n *= n + n; return fract(n); }
float n1(float x) { float i = floor(x); return mix(h1(i), h1(i + 1.0), x - i); }   // (straight from one to the next: a zigzag)
"""

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;   // (people take no moon shadow: MoonShadow.UNSHADOWED, as the other men's material)
uniform vec4 bones[180];       // each bone's move from where it lies at rest, three rows of a matrix each
uniform vec4 was[180];         // ... and in the pose before; he is so far on from that one to this (ManRig)
uniform float mixed = 1.0;
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // his colours
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the surface leans (r, g), and the shade down in its folds (b)
uniform vec3 tint = vec3(1.0);
uniform float flash = 0.0;         // a hit's warm glow
uniform vec4 seg[4];               // his blades, one after the other: where each begins (w: how bright), where it ends (his own space)
uniform vec3 light = vec3(0.0);    // the colour of their light
uniform vec3 arms[6];              // his shoulder, elbow and wrist now, the left ones and then the right (his own space)
uniform vec3 ups[4];               // the upper side of what hangs on each upper arm and forearm
uniform vec3 pits[2];              // how far the cloth under each arm is drawn in between it and his side
uniform vec3 arms_was[6]; uniform vec3 ups_was[4];   // (the arms', in the pose before)
varying flat vec4 a0; varying flat vec4 b0; varying flat vec4 a1; varying flat vec4 b1;
%s
vec3 arm(int i) { return mix(arms_was[i], arms[i], mixed); }
// how far p is from an arm's part from a to b in its sleeve, which hangs a hand's length under it
float off_arm(vec3 p, vec3 a, vec3 b) { vec3 ab = b - a; vec3 d = p - a - ab * clamp(dot(p - a, ab) / max(dot(ab, ab), 1e-5), 0.0, 1.0); d.y = d.y > 0.0 ? d.y : min(d.y + 0.12, 0.0); return length(d); }
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	vec3 n = NORMAL; vec3 t = TANGENT; vec4 v = vec4(VERTEX, 1.0);
	ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1;
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	if (mixed < 1.0) {
		vec4 q0 = was[b.x] * w.x; vec4 q1 = was[b.x + 1] * w.x; vec4 q2 = was[b.x + 2] * w.x;
		if (w.y > 0.0) { q0 += was[b.y] * w.y; q1 += was[b.y + 1] * w.y; q2 += was[b.y + 2] * w.y; }
		if (w.z > 0.0) { q0 += was[b.z] * w.z; q1 += was[b.z + 1] * w.z; q2 += was[b.z + 2] * w.z; }
		if (w.w > 0.0) { q0 += was[b.w] * w.w; q1 += was[b.w + 1] * w.w; q2 += was[b.w + 2] * w.w; }
		r0 = mix(q0, r0, mixed); r1 = mix(q1, r1, mixed); r2 = mix(q2, r2, mixed);
	}
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v));
	NORMAL = normalize(vec3(dot(cross(r1.xyz, r2.xyz), n), dot(cross(r2.xyz, r0.xyz), n), dot(cross(r0.xyz, r1.xyz), n)));   // (right for cloth that is squeezed too)
	TANGENT = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t)));
	BINORMAL = cross(NORMAL, TANGENT) * bw;
	VERTEX += pits[v.x > 0.0 ? 0 : 1] * (1.0 - COLOR.a); float give = COLOR.b;
	if (give > 0.1 && give < 0.42) {   // the sleeve: nowhere in the arm that is in it (its lining close round the arm, its outside round that), pushed out from a line a little under the middle of the arm, so that its upper side lies on the arm
		int o = v.x > 0.0 ? 0 : 3; int q = v.x > 0.0 ? 0 : 2;
		for (int i = 0; i < 2; i++) {
			vec3 a = arm(o + i); vec3 ab = arm(o + i + 1) - a; float t = clamp(dot(VERTEX - a, ab) / max(dot(ab, ab), 1e-5), 0.0, 1.0); vec3 d = VERTEX - a - ab * t + mix(ups_was[q + i], ups[q + i], mixed) * 0.014; float l = max(length(d), 1e-4);
			float r = i == 0 ? 0.052 * smoothstep(0.3, 0.8, t) : mix(0.052, 0.058, smoothstep(0.0, 0.3, t)) - 0.013 * smoothstep(0.4, 0.9, t); r += give > 0.3 ? 0.006 : 0.001;
			float by = 0.5 * (r - l + sqrt((l - r) * (l - r) + 6e-5)); VERTEX += d / l * by; NORMAL = normalize(mix(NORMAL, d / l * (dot(NORMAL, d) < 0.0 ? -1.0 : 1.0), clamp(by * 30.0 - 0.1, 0.0, 0.6)));
		}
	}
	if (give > 0.42 && PROJECTION_MATRIX[3][3] < 0.5) {   // what an arm in its sleeve is pressed into gives way to it, and the arm to the sleeve: each a little farther from the eye, at the same place of the picture, so that the sleeve is what one sees
		float far = 0.012;
		if (give > 0.58) { float d = min(min(off_arm(VERTEX, arm(0), arm(1)), off_arm(VERTEX, arm(1), arm(2))), min(off_arm(VERTEX, arm(3), arm(4)), off_arm(VERTEX, arm(4), arm(5)))); far = 0.055 * (1.0 - smoothstep(0.06, 0.18, d)) * clamp(give * 2.5 - 1.5, 0.0, 1.0); }
		vec3 eye = transpose(mat3(MODEL_MATRIX)) * (CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz); VERTEX += normalize(VERTEX - eye) * far;
	}
	a0 = vec4((MODELVIEW_MATRIX * vec4(seg[0].xyz, 1.0)).xyz, seg[0].w); b0 = MODELVIEW_MATRIX * vec4(seg[1].xyz, 1.0);
	a1 = vec4((MODELVIEW_MATRIX * vec4(seg[2].xyz, 1.0)).xyz, seg[2].w); b1 = MODELVIEW_MATRIX * vec4(seg[3].xyz, 1.0);
}
void fragment() {
	vec3 k = texture(bump_tex, UV).rgb; vec2 s = k.rg * 2.0 - 1.0;
	NORMAL = normalize(NORMAL + TANGENT * s.x + BINORMAL * s.y);
	vec3 base = lin(texture(skin_tex, UV).rgb); float kind = COLOR.g; float rough = 0.94; float spec = 0.22;
	float shade = clamp(k.b * 1.18, 0.0, 1.0); float wet = 0.0;
	if (kind < 0.1) base *= tint;                                             // cloth
	else if (kind < 0.3) { rough = 0.82; spec = 0.3; }                        // the boots
	else if (kind < 0.5) { rough = 0.5; spec = 0.40; wet = 0.08; BACKLIGHT = vec3(0.05, 0.014, 0.008); }   // skin
	else if (kind < 0.8) { rough = 0.5; spec = 0.4; wet = 0.22; }             // hair
	else if (kind < 0.95) { rough = 0.26; spec = 0.5; wet = 0.35; }           // his teeth, his tongue
	else { rough = 0.07; spec = 0.6; wet = 0.9; }                             // the eyes, wet
	base *= mix(1.0, 0.6 + 0.4 * shade, 0.85);
	float e = 0.0;
	if (a0.w > 0.0) e += line_light(VERTEX, NORMAL, a0, b0);
	if (a1.w > 0.0) e += line_light(VERTEX, NORMAL, a1, b1);
	e *= 1.1 * e / ((1.0 + 0.24 * e) * (e + 0.3));   // (it stays near the blade, so that the coat is grey a little way off; and right before his face it must not burn it away)
	vec3 glint = vec3(0.0);
	if (wet > 0.0 && a0.w > 0.0) {   // (the blade seen again in what is wet: the point of it nearest the way the light leaves for the eye)
		vec3 r = reflect(normalize(VERTEX), NORMAL); vec3 ab = b0.xyz - a0.xyz; vec3 l0 = a0.xyz - VERTEX; float rl = dot(r, ab); float q = clamp((dot(r, l0) * rl - dot(l0, ab)) / max(dot(ab, ab) - rl * rl, 1e-4), 0.0, 1.0);
		vec3 l = normalize(l0 + ab * q); glint = mix(light, vec3(1.0), 0.3) * (a0.w * wet * pow(max(dot(r, l), 0.0), mix(60.0, 10.0, rough)) * smoothstep(-0.1, 0.3, dot(NORMAL, l)));
	}
	float open = COLOR.r * COLOR.r; ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec * (0.12 + 0.88 * open); METALLIC = 0.0; AO = COLOR.r * shade; AO_LIGHT_AFFECT = 0.42;
	EMISSION = albedo_of(vec3(0.6, 0.35, 0.2) * flash + (base * light * e * (0.25 + 0.75 * COLOR.r) + glint * open) * shade);   // (a hit lights him as brightly as it does every other man: Enemies._glow)
}
"""

const HILT_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;
uniform float mouth = 0.09; uniform float lit = 1.0; uniform vec3 light = vec3(0.0); uniform float flash = 0.0;
varying float up;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() { up = VERTEX.y; }
void fragment() {
	float steel = COLOR.a; vec3 c = lin(COLOR.rgb); float near = exp(-max(mouth - up, 0.0) * 34.0) * lit;
	ALBEDO = albedo_of(c); METALLIC = steel * 0.62; ROUGHNESS = mix(0.74, 0.3, steel); SPECULAR = mix(0.35, 0.6, steel);
	EMISSION = albedo_of(vec3(0.6, 0.35, 0.2) * flash + light * near * (0.10 + c * 1.6));
}
"""

const BLADE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform vec4 seg[4]; uniform vec3 hue = vec3(1.0); uniform float haze = 0.0; uniform float beat = 1.0;
varying flat vec3 v_a; varying flat vec3 v_b; varying flat float v_on; varying flat float v_seed;
%s
const float REACH = 0.19;   // (how far its glow goes, m)
void vertex() {
	int i = int(UV2.x + 0.5) * 2; float on = seg[i].w; v_seed = float(i) * 3.7 + 1.0; v_a = (MODELVIEW_MATRIX * vec4(seg[i].xyz, 1.0)).xyz; v_b = (MODELVIEW_MATRIX * vec4(seg[i + 1].xyz, 1.0)).xyz;
	vec3 p = v_a; vec3 q = v_b; const float N = -0.09;   // (what of it is behind the eye left out)
	if (p.z > N && q.z > N) { on = 0.0; } else if (p.z > N) { p = mix(p, q, (p.z - N) / (p.z - q.z)); } else if (q.z > N) { q = mix(q, p, (q.z - N) / (q.z - p.z)); }
	v_on = on;
	if (on <= 0.0) VERTEX = vec3(0.0, 0.0, 10.0);
	else {
		vec2 p2 = p.xy / -p.z; vec2 q2 = q.xy / -q.z; vec2 al = q2 - p2; float l = length(al); al = l > 1e-4 ? al / l : vec2(0.0, 1.0);
		float px = 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y); float z = mix(p.z, q.z, UV.y); float r = max(REACH / -z, px * 5.0);
		VERTEX = vec3((mix(p2, q2, UV.y) + (vec2(-al.y, al.x) * (UV.x * 2.0 - 1.0) + al * (UV.y * 2.0 - 1.0)) * r) * -z, z);
	}
}
void fragment() {
	vec3 a = v_a; vec3 v = normalize(VERTEX); vec3 ab = v_b - a; float seed = v_seed; float L = max(length(ab), 1e-4); vec3 u = ab / L; float k = dot(v, u);
	float t = clamp((k * dot(v, a) - dot(u, a)) / max(1.0 - k * k, 1e-4), 0.0, L); vec3 q = a + u * t; float s = dot(v, q); vec3 o = v * s - q; float d = length(o);
	float px = s * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y); float r = max(0.0115 * (0.92 + 0.16 * n1(t * 46.0 - TIME * 34.0 + seed)), px * 0.85);
	float core = 1.0 - smoothstep(r * 0.7, r * 1.4, d); float g = exp(-(d * d) / (r + 0.014) / (r + 0.014)); float w = 0.50 * exp(-d / 0.042) * (1.0 - smoothstep(REACH * 0.4, REACH, d));
	vec3 c = vec3(core) + hue * (g * 1.05 + w * beat) + vec3(0.55) * exp(-(d * d) / (r + 0.003) / (r + 0.003));
	float side = dot(o, cross(u, v)) < 0.0 ? -d : d;
	for (int j = 0; j < 2; j++) {   // (threads of lightning, here and there along it, never two moments the same)
		float tk = floor(TIME * 21.0 + float(j) * 0.5) + seed; float y = t * 13.0 + float(j) * 31.0; float at = (n1(y + tk * 7.3) - 0.5) * 0.12 + (n1(y * 2.9 + tk * 3.1) - 0.5) * 0.05;
		c += mix(hue, vec3(1.0), 0.5) * smoothstep(0.52, 0.8, n1(t * 3.1 + tk * 1.7 + float(j) * 9.0)) * smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(L - 0.05, L - 0.005, t)) * (1.0 - smoothstep(0.0, 0.0042 + px * 0.8, abs(side - at))) * 0.85;
	}
	c *= v_on * smoothstep(0.10, 0.42, s) * exp(-s * s * haze * haze);
	if (max(c.r, max(c.g, c.b)) < 0.003) discard;
	ADD(c)
}
"""

## the fan a cut leaves: white hot where the blade has just been, its colour in arcs behind that
const FAN_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform vec4 ha[24]; uniform vec4 hb[24];   // where the blades have been, the latest first: the mouth (w: how long ago, s), the tip (w: how fast it went)
uniform vec3 hue = vec3(1.0);
varying vec3 v_at; varying float v_far;
%s
vec4 through(vec4 p, vec4 q, vec4 r, vec4 s, float t) { return 0.5 * (2.0 * q + (r - p) * t + (2.0 * p - 5.0 * q + 4.0 * r - s) * t * t + (3.0 * q - p - 3.0 * r + s) * t * t * t); }
void vertex() {
	int o = int(UV2.x + 0.5) * 12; float x = UV.y * 11.0; int i = min(int(x), 10); float t = x - float(i); int i0 = o + max(i - 1, 0); int i1 = o + i; int i2 = o + i + 1; int i3 = o + min(i + 2, 11);
	vec4 a = through(ha[i0], ha[i1], ha[i2], ha[i3], t); vec4 b = through(hb[i0], hb[i1], hb[i2], hb[i3], t);
	VERTEX = mix(a.xyz, b.xyz, UV.x); v_at = vec3(UV.x, mix(ha[i1].w, ha[i2].w, t), clamp(mix(hb[i1].w, hb[i2].w, t), 0.0, 1.0)); v_far = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}
void fragment() {
	float x = v_at.x; float age = v_at.y; float edge = smoothstep(0.0, 0.05, x) * (1.0 - smoothstep(0.985, 1.0, x));
	float hot = exp(-pow(age / 0.017, 2.0)) * edge; float body = exp(-age / 0.034) * mix(0.25, 1.0, x * x) * edge;
	float n = n1(x * 23.0 + 4.0 * float(UV2.x > 0.5)) * 0.65 + n1(x * 61.0) * 0.35; float arcs = smoothstep(0.52, 0.86, n) * exp(-age / 0.062) * (0.3 + 0.7 * x) * edge; float rim = exp(-pow((x - 0.972) / 0.013, 2.0)) * exp(-age / 0.075);
	vec3 c = (mix(hue, vec3(1.0), 0.82) * hot * 0.85 + hue * (body * 0.62 + arcs * 0.75 + rim * 0.95) + vec3(0.30) * rim * exp(-age / 0.03)) * v_at.z * smoothstep(0.12, 0.5, v_far);
	if (max(c.r, max(c.g, c.b)) < 0.004) discard;
	ADD(c)
}
"""

## their light on the ground round his feet
const POOL_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, fog_disabled, shadows_disabled;
uniform vec4 seg[4]; uniform vec3 hue = vec3(1.0); uniform vec3 place = vec3(0.0);
varying vec3 v_p;
%s
%s
void vertex() { v_p = VERTEX + place; }
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float f = 1.0 - smoothstep(0.35, 1.0, length(q)); float e = 0.0; vec3 p = v_p;
	if (seg[0].w > 0.0) e += line_light(p, vec3(0.0, 1.0, 0.0), seg[0], seg[1]);
	if (seg[2].w > 0.0) e += line_light(p, vec3(0.0, 1.0, 0.0), seg[2], seg[3]);
	vec3 c = hue * (1.0 - exp(-e * 0.30)) * f * 0.62;
	if (max(c.r, max(c.g, c.b)) < 0.004) discard;
	ADD(c)
}
"""

static func _put(parent: Node3D, nm: String, m: Mesh, mt: Material, casts := false) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.name = nm; n.mesh = m; n.material_override = mt
	if not casts: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n); return n
static func _mat(k: String, hue: int, haze := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = _shader(k)
	if k == "body" or k == "hilt": m.set_shader_parameter("light", LIGHT[hue])
	else: m.set_shader_parameter("hue", HUE[hue]); m.set_shader_parameter("exposure", Gfx.exposure(Fx.exposure)); m.render_priority = {"pool": -1, "blade": 2, "fan": 1}[k]
	if k == "blade": m.set_shader_parameter("haze", haze)
	return m

## the body for one of them just built (Enemies._build): with the kits "saber2" and "duel" a blue blade in each hand, else a red one in both
static func make(e, parent: Node3D, fx_) -> Rig:
	_ready_made()
	if fx_ != null: fx_.dust_ready()
	var M := meshes(); var r: Rig = Duelist.new() if e.K.get("duel", false) else Rig.new() if e.K.get("blade", false) else WieldArt.Rig.new(); r.e = e; r.fx = fx_; r.two = bool(e.K.get("dual", false)); _made += 1; r.rng.seed = 12007 + _made * 7919; var h := 1 if r.two else 0
	r.mat = _mat("body", h); r.mat.set_shader_parameter("skin_tex", load("res://art/saber/saber_skin.webp")); r.mat.set_shader_parameter("bump_tex", Gfx.pic("res://art/saber/saber_bump.webp"))
	r.mat.set_shader_parameter("tint", Vector3.ONE * r.rng.randf_range(0.94, 1.05))   # (each one's coat washed a little more or less)
	r.mi = _put(parent, "Saber", M[3], r.mat, true); r.mi.set_meta("body", true); r.mi.custom_aabb = AABB(Vector3(-1.6, -0.4, -1.7), Vector3(3.2, 2.8, 3.4))   # (what the bones can reach, lying down too)
	# his shadow is cast from the plainest mesh, posed by the same bones (as ZombieArt's)
	r.stand = _put(parent, "SaberShade", M[3], r.mat, true); r.stand.custom_aabb = r.mi.custom_aabb; r.stand.visible = false
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.dress(parent)
	r.setup(); r.mi.tree_exiting.connect(r.gone)
	return r

## as the stage begins: each thing he is drawn with, too small to see, for the first frames (Fx.unseen), so that no frame
## waits for a shader as the first of him comes into sight (as RhinoArt.warm)
static func warm(r: Rig) -> Array:
	var shade := 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); var M := meshes(); var L: int = r.mi.layers
	var what := [[M[0], r.mi, L], [M[1], r.mi, L], [M[2], r.mi, L], [M[3], r.mi, L], [M[3], r.stand, shade]] + r.things(L)
	if r.hat != null: what.push_back([r.hat.mesh, r.hat, L])   # (his helmet: stage 1-1)
	if r.phone: what = what.filter(func(q: Array) -> bool: return q[0] != M[0] and q[1] != r.stand and q[1] != r.pool)   # (a phone draws none of these)
	return RhinoArt.tiny(what)

# ---- how he goes: a round of two steps at s m/s, and between what speeds his jog turns into his run ----
static func stride(s: float) -> float: return 0.55 + 0.52 * s
static func fast(s: float) -> float: return smoothstep(2.9, 4.4, s)

# ---- the cuts: from his right (a fresh one, or after one that ended there), and from his left ----
const FROM_R := ["kesa", "kesa", "flatL", "chop"]; const FROM_L := ["gyaku", "flatR"]
const BLOW := 0.28; const WIND := 0.34      # (Enemies: a swing is so long before it lands; and so long before that he raises it)

# ---- springs (each a twitch that settles): the chest back (rad), its turn, its roll; the head's nod and turn; the skirt; the sash;
# ---- his hands jerked in to him; the tips of his blades up and aside (rad); his knees giving (m) ----
# ---- a shot of his own: the gun back along itself (m), its muzzle up (rad) ----
const SK := [150.0, 130.0, 130.0, 210.0, 190.0, 110.0, 120.0, 150.0, 120.0, 110.0, 130.0, 340.0, 230.0]; const SD := [13.0, 12.0, 12.0, 15.0, 14.0, 9.0, 6.0, 14.0, 11.0, 10.0, 15.0, 24.0, 17.0]
const S_BACK := 0; const S_TURN := 1; const S_ROLL := 2; const S_NOD := 3; const S_HTURN := 4; const S_SKIRT := 5; const S_SASH := 6; const S_HANDS := 7; const S_TIPX := 8; const S_TIPZ := 9; const S_KNEES := 10; const S_KICK := 11; const S_RISE := 12

## one cut he makes: which recording, and where in it he is (c: seconds from the blow, before it less than 0)
class Swing:
	var o := 0; var n := 1; var t0 := 0.0; var t1 := 0.0; var c := 9.0; var on := false; var id := 0; var swung := false; var fore := true; var rest := 9.0; var half := 0.07; var kind := ""; var r := 0.0; var to := 0.0   # (r: how fast that clock goes, 1: as it was recorded; to: where it should be)

class Rig extends ManRig:
	var fx = null; var two := false; var phone := false   # (two: whether he has a blade in each hand)
	var mi: MeshInstance3D; var stand: MeshInstance3D = null; var hmat: ShaderMaterial; var bmat: ShaderMaterial; var fmat: ShaderMaterial; var pmat: ShaderMaterial
	var hilts: Array[MeshInstance3D] = []; var blade: MeshInstance3D; var fan: MeshInstance3D; var pool: MeshInstance3D
	var rng := RandomNumberGenerator.new()   # his own: how he looks never draws on the fights' numbers
	var bare: Array[MeshInstance3D] = []; var grip0: Array[Transform3D] = []; var st: Array = []   # (what of him casts no shadow; what is in each hand, from that hand's joint; his stances: waiting, on his guard, running)
	var blow := BLOW; var late := 0.0; var wind := WIND; var pad := 0.9; var from_r: Array = FROM_R; var from_l: Array = FROM_L; var in_run := "kesa"; var yell := 0.0; var aim := 0.0   # (Enemies' numbers for his weapon: from a swing's start to its blow, how much of it is left then, how far beyond stop_dist it begins; which cuts are his. yell: his mouth open for something else; aim: how far his gun is on you, WieldArt)
	var _off := SaberArt._off; var _len := SaberArt._len; var _fr := SaberArt._fr; var _hilt0 := SaberArt._hilt0; var _slv0 := SaberArt._slv0   # (one table for all of them)
	var lod := -1; var hlod := -1; var tick := 0; var clock := 0.0; var nearer := 1.0
	var P := PackedVector3Array(); var G: Array[Basis] = []; var rows := PackedVector4Array()   # (each bone: where it is, how it is turned from rest)
	var sx := PackedFloat32Array(); var sv := PackedFloat32Array()
	# how he goes
	var last := Vector3.ZERO; var ro := Vector3.ZERO; var rov := Vector3.ZERO; var went_v := Vector3.ZERO; var ry := 0.0; var ryv := 0.0; var yaw0 := 0.0; var yaw_v := 0.0   # (ro, ry: how far his body is behind the man who fights, in the world, and in turning; rov, ryv: how fast that changes)
	var vel := Vector3.ZERO; var was_vel := Vector3.ZERO; var moving := false; var back := false; var ph := 0.0; var run_k := 0.0; var run_v := 0.0; var pace := 0.0; var hip_y := 0.0; var stood := 0.0; var drop := 0.0
	var at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var turned := PackedFloat32Array([0, 0]); var tilt := PackedFloat32Array([0, 0]); var lift := PackedFloat32Array([0, 0]); var on := [true, true]   # (each foot, the left first: where it is in the world, how it is turned, its heel up, how high it is, whether it stands)
	var put := false; var from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var fturn := PackedFloat32Array([0, 0]); var ftilt := PackedFloat32Array([0, 0]); var flift := PackedFloat32Array([0, 0]); var own := PackedFloat32Array([1, 1]); var gait := 0.0; var heel := PackedFloat32Array([0, 0])   # (where it left the ground; own: how far on it is in the air, 0..1; heel: how far a stretched leg lifts its heel)
	var foot := PackedVector4Array([Vector4.ZERO, Vector4.ZERO]); var fvel := PackedVector4Array([Vector4.ZERO, Vector4.ZERO]); var fE := PackedVector4Array([Vector4.ZERO, Vector4.ZERO]); var fEv := PackedVector4Array([Vector4.ZERO, Vector4.ZERO])   # (each foot: x, z, height, heel, now, and how fast; and what is left of the way it was going before he changed his mind)
	# what he does: five places and six turns (V: the hips, the right wrist and elbow, the left ones; Q: the hips, the chest, the right collar bone and hand, the left ones)
	var cut: Array[Swing] = [Swing.new(), Swing.new()]; var src := PackedInt32Array([0, 0, 0]); var al := 0.0; var al_v := 0.0; var cw := 0.0; var cw_v := 0.0; var far := 99.0; var was_d := 99.0; var near := 0.0   # (far: how far off you are this moment, was_d: a moment ago, near: how fast that shrinks, m/s)
	var sV := PackedVector3Array(); var sQ: Array[Quaternion] = []; var V := PackedVector3Array(); var Q: Array[Quaternion] = []
	var oV := PackedVector3Array(); var dV := PackedVector3Array(); var oQ := PackedVector3Array(); var dQ := PackedVector3Array(); var vV := PackedVector3Array(); var vQ := PackedVector3Array(); var dy := PackedFloat32Array([12, 12, 12])
	# where he looks, his face
	var look := 0.0; var nod := 0.0; var gaze := 0.0; var gaze_t := 0.0; var blink := 9.0; var blink_t := 2.0; var shout := 0.0; var ouch := 0.0   # (ouch: how much of a hit still shows in his face)
	# the sleeves (upper arm, forearm; left, then right), and the twist of each arm's parts
	var sz := PackedVector3Array(); var sw := PackedFloat32Array(); var smid := PackedVector3Array(); var sgo := PackedVector3Array(); var tws := PackedFloat32Array([0, 0]); var flat := 0.0; var hg := PackedVector4Array(); var hn := 0; var pits := PackedVector3Array([Vector3.ZERO, Vector3.ZERO])   # (hg: the helper bones as learnt, fifteen rows an arm; flat: how far the sleeves lie spread on the ground)
	# the blades
	var seg := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]); var lit := 1.0; var out := 1.0   # (how bright, how much of it is out)
	var hm: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]; var ht: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]; var hs: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array()]; var hw := PackedFloat32Array(); var tip0: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var fa := PackedVector4Array(); var fb := PackedVector4Array()
	# falling
	var fell := -1.0; var way := -1.0; var over := 0.0; var struck := Vector3.ZERO; var thud := false; var p0 := PackedVector3Array(); var g0: Array[Quaternion] = []; var hx: Array[Transform3D] = []; var hx0: Array[Transform3D] = []; var am0 := PackedVector3Array(); var up0 := PackedVector3Array(); var hv: Array[Vector3] = []; var ha: Array[Vector3] = []; var loose := false; var down := [false, false]
	var flash_on := false

	## what he holds: his hilts, their blades, the fan those leave, their light on the ground
	func dress(parent: Node3D) -> void:
		var h := 1 if two else 0; var box := AABB(Vector3(-2.3, -0.5, -2.3), Vector3(4.6, 3.6, 4.6)); var F := SaberArt._st; st = [F.idle2, F.guard2, F.run2] if two else [F.idle1, F.guard1, F.run1]; grip0 = _hilt0
		hmat = SaberArt._mat("hilt", h); hmat.set_shader_parameter("mouth", MOUTH[h] + 0.012)
		for i in (2 if two else 1): hilts.push_back(SaberArt._put(parent, "Hilt%d" % i, SaberArt._hilts[h][1], hmat))
		bmat = SaberArt._mat("blade", h, float(World.STAGE_STYLE.get(e.stage if "stage" in e else 5, {}).get("density", 0.016)) * 0.7); blade = SaberArt._put(parent, "Blades", SaberArt._blade, bmat); blade.custom_aabb = box
		fmat = SaberArt._mat("fan", h); fan = SaberArt._put(parent, "Fan", SaberArt._fan, fmat); fan.custom_aabb = box; fan.visible = false
		pmat = SaberArt._mat("pool", h); pool = SaberArt._put(parent, "Pool", SaberArt._pool, pmat); bare = [mi, blade, fan, pool]; bare.append_array(hilts)
	## ... and that again for `warm`: [a mesh, what it is drawn as, its layers]
	func things(L: int) -> Array: var h: Array = SaberArt._hilts[1 if two else 0]; return [[h[0], hilts[0], L], [h[1], hilts[0], L], [SaberArt._blade, blade, L], [SaberArt._fan, fan, L], [SaberArt._pool, pool, L]]

	func setup() -> void:
		P.resize(NB); rows.resize(NB * 3); sx.resize(SK.size()); sv.resize(SK.size()); sz.resize(4); sw.resize(4); smid.resize(4); sgo.resize(4); hw.resize(HIST); fa.resize(HIST * 2); fb.resize(HIST * 2)
		for b in NB: G.push_back(Basis.IDENTITY); P[b] = REST[b]
		for a: PackedVector3Array in [sV, V, oV, dV, vV]: a.resize(5)
		sV.resize(5); V.resize(5); oV.resize(5); dV.resize(5); vV.resize(5); oQ.resize(6); dQ.resize(6); vQ.resize(6)
		for i in 6: sQ.push_back(Quaternion.IDENTITY); Q.push_back(Quaternion.IDENTITY)
		for k in 2: hm[k].resize(HIST); ht[k].resize(HIST); hs[k].resize(HIST); hx.push_back(Transform3D.IDENTITY); hx0.push_back(Transform3D.IDENTITY); hv.push_back(Vector3.ZERO); ha.push_back(Vector3.ZERO)
		clock = rng.randf() * 20.0; ph = rng.randf(); gaze_t = rng.randf_range(0.5, 4.0); blink_t = rng.randf_range(0.5, 4.0); last = e.pos; stood = e.yaw
		_afresh(); _pose(0.016, Vector3.ZERO, false); _skin(0.016, 0.0); fresh = true; acc = rng.randf() * 0.1

	## his body is taken away: the man and it let go of each other (each held the other in memory for good)
	func gone() -> void: e = null

	## how near he is seen, 0 (close) to 3: by his distance, and through a scope by how near that makes him look
	func band() -> int:
		var d: float = far_off() * nearer * Gfx.seem / float(e.scale)
		for i in 3:
			if d < BANDS[i]: return i
		return 3
	func want_lod() -> int: return maxi(band(), 1 if phone else 0)

	## what casts his shadow: the stand-in while he casts at all (Enemies.cast_shadow), nothing else of him (as ZombieArt.Rig.shade)
	func _skull() -> Array: return [Vector3(0.0, 1.675, 0.028), [B_HEAD, B_JAW, B_EYEL, B_EYER, B_LIDS, B_BROW], []]
	func shade() -> void:
		var cast: bool = e.casts == 1 and tick > 1
		if mi.get_layer_mask_value(MoonShadow.CASTER):   # (MoonShadow.caster has just put all of him there: his blades, their trail and the light on the ground too)
			for n in bare: n.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := (1 << (MoonShadow.CASTER - 1) if cast else 0) | (1 << (Gfx.STAND_IN - 1)) if Gfx.fplus else (1 << (Gfx.STAND_IN - 1) if cast else 0)   # (Forward+: on some layer always. With none at all the engine forgets to part it from the lamps near it, and says so at the end)
		if stand.layers != want: stand.layers = want
		if stand.visible != cast: stand.visible = cast

	func glow(kind: String) -> void:
		var f := kind == "flash"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 1.0 if f else 0.0); hmat.set_shader_parameter("flash", 1.0 if f else 0.0)

	## each frame he is drawn (Enemies.update): his mesh by distance, and his bones when it is time for them (ManRig.due).
	## seen: whether any of him can be in the picture (Enemies.in_picture)
	func sync(dt: float, cam: Transform3D, seen := true) -> void:
		tick += 1; clock += dt; var to: Vector3 = (e.pos as Vector3) - cam.origin; var you: Player = (e.g.get_parent() as Enemies).player
		var eye: Vector3 = e.eyes(you.pos + Vector3(0.0, Player.EYE, 0.0)); far = Vector2(eye.x - e.pos.x, eye.z - e.pos.z).length()   # (as the fight measures it: e.dist is looked at only now and then, too seldom to see you come; to where he takes you to be, Foe.gaze, 1.107.0)
		nearer = ElderArt.lens_k(e.g)
		if nearer < 1.0 and to.dot(-cam.basis.z) < 0.9 * to.length(): nearer = 1.0   # (only whom the scope is on)
		if e.lens < 1.0: nearer = e.lens   # (in the elf's scope, as near as it brings him: Enemies.lensed, 1.101.0)
		shade()
		if not due(dt, seen): return
		var real := acc; acc = 0.0; var st := minf(real, 0.1)
		_mesh(); _feet(st, real); _cuts(st); _springs(st); _pose(st, eye, true); _skin(st, real)

	func _mesh() -> void:
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = SaberArt.meshes()[lod]
		var hl := 0 if lw == 0 else 1
		if hl != hlod:
			hlod = hl
			for h in hilts: h.mesh = SaberArt._hilts[1 if two else 0][hl]
		var p: bool = lit > 0.02 and not phone and _away() < 24.0
		if pool.visible != p: pool.visible = p

	func _springs(dt: float) -> void:
		var n := int(ceil(dt / 0.02)); var h := dt / maxf(1.0, n)
		for k in n:
			for i in sx.size(): sv[i] += (-SK[i] * sx[i] - SD[i] * sv[i]) * h; sx[i] += sv[i] * h
		var a := (vel - was_vel) / maxf(dt, 0.001); var y: float = e.yaw; var af := clampf(a.x * sin(y) + a.z * cos(y), -20.0, 20.0)
		sv[S_SKIRT] -= af * dt * 0.8; sv[S_SASH] -= af * dt * 1.3

	## x on its way to goal, evenly begun and evenly ended (a critically damped spring; half: how long half of it takes) -> [x, its speed]
	static func _to(x: float, v: float, goal: float, half: float, dt: float) -> Vector2:
		var y := 1.3863 / half; var a := x - goal; var b := v + a * y; var k := exp(-y * dt); return Vector2(goal + (a + b * dt) * k, (v - b * y * dt) * k)

	# ---- his feet ----
	func _own(p: Vector3) -> Vector3:
		var y: float = e.yaw; var c := cos(y); var s := sin(y); var o: Vector3 = e.g.position; var d := (p - Vector3(o.x, e.pos.y, o.z)) / float(e.scale)
		return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c)
	func _world(p: Vector3) -> Vector3:
		var y: float = e.yaw; var c := cos(y); var s := sin(y); var k: float = e.scale; var o: Vector3 = e.g.position
		return Vector3(o.x, e.pos.y, o.z) + Vector3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c) * k

	## where a foot stands when he does (his own space): under him while he waits, wide as he fights (the films')
	func _stance(i: int) -> Vector3:
		if two: return Vector3(0.175, 0, 0.02).lerp(Vector3(0.31, 0, 0.09), al) if i == 0 else Vector3(-0.175, 0, -0.02).lerp(Vector3(-0.31, 0, -0.09), al)
		return Vector3(0.21, 0, -0.02).lerp(Vector3(0.29, 0, -0.12), al) if i == 0 else Vector3(-0.20, 0, 0.03).lerp(Vector3(-0.24, 0, 0.17), al)
	func _afresh() -> void:
		stood = e.yaw; moving = false; vel = Vector3.ZERO; was_vel = Vector3.ZERO; was_d = far; near = 0.0; ro = Vector3.ZERO; rov = Vector3.ZERO; went_v = Vector3.ZERO; ry = 0.0; ryv = 0.0; yaw0 = e.yaw; yaw_v = 0.0
		for i in 2: at[i] = _world(_stance(i)); turned[i] = e.yaw; tilt[i] = 0.0; lift[i] = 0.0; on[i] = true; own[i] = 1.0; tws[i] = 0.0; heel[i] = 0.0; foot[i] = Vector4(at[i].x, at[i].z, 0.0, 0.0); fvel[i] = Vector4.ZERO; fE[i] = Vector4.ZERO; fEv[i] = Vector4.ZERO
		for i in 5: oV[i] = Vector3.ZERO; dV[i] = Vector3.ZERO; vV[i] = Vector3.ZERO
		for i in 6: oQ[i] = Vector3.ZERO; dQ[i] = Vector3.ZERO; vQ[i] = Vector3.ZERO
		src = PackedInt32Array([-1, -1, -1]); sz.fill(Vector3.ZERO); sw.fill(0.0); hw.fill(-9.0)

	## a running foot q of the way round (0: it comes down), the left one's: across, ahead (of the way a round goes), how high, its heel up
	func _step(q: float, f: float) -> Vector4:
		var d := SaberArt._d; var r: Array = SaberArt._t.run; var j: Array = SaberArt._t.jog; var x := q * 32.0; var i := int(x); var t := x - i; var a: int = r[0] + i * RROW + 39; var b: int = j[0] + i * RROW + 39
		var A := Vector4(d[a], d[a + 1] / r[2], d[a + 2], d[a + 3]).lerp(Vector4(d[a + RROW], d[a + RROW + 1] / r[2], d[a + RROW + 2], d[a + RROW + 3]), t)
		var B := Vector4(d[b], d[b + 1] / j[2], d[b + 2], d[b + 3]).lerp(Vector4(d[b + RROW], d[b + RROW + 1] / j[2], d[b + RROW + 2], d[b + RROW + 3]), t); return B.lerp(A, f)

	## come upon as he runs (ManRig.going, unseen till now): in the middle of a stride, his guard up, as if you had seen him come all the way
	func _going() -> bool:
		al = 1.0 if e.alert else 0.0; al_v = 0.0; hg.clear(); run_k = 0.0; run_v = 0.0; hip_y = 0.0
		var v := Vector3(going.x, 0.0, going.z); var sc: float = e.scale; var s := v.length() / sc
		if s < 0.6: return false
		vel = v; was_vel = v; went_v = v; moving = true; run_k = clampf((s - 0.4) / 2.2, 0.0, 1.0); gait = s; ph = rng.randf(); var wd := v.normalized(); var w := wrapf(atan2(wd.x, wd.z) - float(e.yaw), -PI, PI); back = absf(w) > 1.85
		var t := wrapf(w + PI, -PI, PI) if back else w; hip_y = clampf(t * 0.72, -0.85, 0.85); var hy: float = e.yaw + hip_y; var left := Basis(Vector3.UP, hy).x; var c := _round(s, back)
		for i in 2:
			var q := fposmod(ph + 0.5 * i, 1.0); var sg := 1.0 if i == 0 else -1.0; turned[i] = hy; fturn[i] = hy; from[i] = Vector3.ZERO; ftilt[i] = 0.3
			if q >= float(c[0]): on[i] = false; own[i] = (q - float(c[0])) / (1.0 - float(c[0])); continue
			var f := _step(q / float(c[0]) * float(c[1]), c[2]); var p := (e.g.position as Vector3) + (wd * lerpf(lerpf(0.46, -0.54, q / float(c[0])) * float(c[0]) * float(c[4]), f.y * float(c[4]), c[3]) + left * lerpf(0.085, f.x + 0.02, c[3]) * sg) * sc
			at[i] = Vector3(p.x, e.pos.y, p.z); foot[i] = Vector4(p.x, p.z, 0.0, 0.0)
		return true
	## a round of his legs at s m/s: [how much of it a foot is down (0..1), the same in the recordings, how much of the fast one, how much a run at all, how far a round takes him (m)]
	static func _round(s: float, back_: bool) -> Array:
		var fr := 0.0 if back_ else SaberArt.fast(s); var rn := 0.0 if back_ else smoothstep(1.9, 3.1, s); var dt_ := lerpf(SaberArt._t.jog[3], SaberArt._t.run[3], fr)
		return [lerpf(lerpf(0.66, 0.54, clampf(s / 2.5, 0.0, 1.0)), dt_, rn), dt_, fr, rn, SaberArt.stride(s)]

	const HALF := 0.095   # (half of what his body is behind by is made up in so long, s)
	## his body goes after the man who fights: Enemies gives him his whole speed or none from one frame to the next (and both by
	## turns while you back away from him), and turns him as fast; a body takes that up little by little. False: put down afresh
	func _after(real: float) -> bool:
		var g: Vector3 = e.g.position; var d := Vector3(g.x - last.x, 0.0, g.z - last.z); last = g; var yaw: float = e.yaw
		if not put or d.length_squared() > 2.25 or real > 0.5: put = true; _afresh(); return _going()   # (just put down, moved in one go, or unseen a while)
		var v := d / maxf(real, 0.001); rov -= v - went_v; went_v = v; var y := 1.3863 / HALF; var k := exp(-y * real); var b := rov + ro * y; var r0 := ro; ro = ((ro + b * real) * k).limit_length(0.22); rov = (rov - b * y * real) * k
		var w := wrapf(yaw - yaw0, -PI, PI) / maxf(real, 0.001); yaw0 = yaw; ryv -= w - yaw_v; yaw_v = w; y = 1.3863 / 0.06; k = exp(-y * real); var c := ryv + ry * y; ry = clampf((ry + c * real) * k, -0.35, 0.35); ryv = (ryv - c * y * real) * k
		was_vel = vel; vel = vel.lerp((d + ro - r0) / maxf(real, 0.001), 1.0 - exp(-real * 24.0)); return true

	## a foot in the air: to where it should be by now (D; D1 a moment on), and what is left of another way it was going, dying away
	func _air(i: int, D: Vector4, D1: Vector4, new: bool, dt: float) -> void:
		if new: fE[i] = foot[i] + fvel[i] * dt - D; fEv[i] = fvel[i] - (D1 - D) / dt
		var y := 27.7; var k := exp(-y * dt); var b := fEv[i] + fE[i] * y
		if not new: fE[i] = (fE[i] + b * dt) * k; fEv[i] = (fEv[i] - b * y * dt) * k
		var n := D + fE[i]; fvel[i] = (n - foot[i]) / dt; foot[i] = n; at[i].x = n.x; at[i].z = n.y; lift[i] = maxf(n.z, 0.0); tilt[i] = n.w

	func _feet(dt: float, real: float) -> void:
		if not _after(real): return
		var yaw: float = e.yaw; var sc: float = e.scale; var pos := Vector3(e.g.position.x + ro.x, e.pos.y, e.g.position.z + ro.z); var s := vel.length() / sc; pace = s
		var went := moving; moving = s > (0.3 if moving else 0.55)
		var k2 := _to(run_k, run_v, clampf((s - 0.4) / 2.2, 0.0, 1.0) if moving else 0.0, 0.085, dt); run_k = clampf(k2.x, 0.0, 1.0); run_v = k2.y
		if moving:
			var wd := vel.normalized(); var w := wrapf(atan2(wd.x, wd.z) - yaw, -PI, PI)   # (the way he goes from the way he faces: + to his left)
			back = absf(w) > (1.5 if back else 1.85); var t := wrapf(w + PI, -PI, PI) if back else w
			hip_y = lerpf(hip_y, clampf(t * 0.72, -0.85, 0.85), 1.0 - exp(-dt * 8.0)); stood = yaw
			gait = lerpf(gait if went else 0.6, s, 1.0 - exp(-dt * 12.0)); var R := _round(gait, back); var du: float = R[0]; var dt_: float = R[1]; var fr: float = R[2]; var rn: float = R[3]
			var st: float = R[4]; var c := du * st; var hy := yaw + hip_y; var left := Basis(Vector3.UP, hy).x; var fw := 0.0 if back else clampf(cos(t), 0.0, 1.0); var a0 := -0.54 * c; var a1 := 0.46 * c; var away := (1.0 - du) * st
			var fly := func(i: int, u: float) -> Vector4:   # (x, z, height, heel of a foot so far on in the air)
				var sg := 1.0 if i == 0 else -1.0; var f := _step(minf(dt_ + u * (1.0 - dt_), 0.9999), fr); var u2 := u * u; var u3 := u2 * u; var along := lerpf(a0, a1, 3.0 * u2 - 2.0 * u3) - away * ((u3 - 2.0 * u2 + u) * 0.5 + (u3 - u2) * 0.55); var gone_ := 1.0 - smoothstep(0.0, 0.7, u)
				var p := pos + wd * (lerpf(along, f.y * st, rn) * sc) + left * lerpf(0.085 * sg * sc, (f.x + 0.02) * sg * sc, rn) + from[i] * gone_
				return Vector4(p.x, p.z, lerpf((0.04 + 0.03 * gait) * pow(sin(PI * pow(u, 0.8)), 1.2), f.z, rn), lerpf(ftilt[i], lerpf(lerpf((0.35 + 0.17 * gait) * fw, -0.17 * fw, smoothstep(0.35, 0.95, u)), f.w * fw, rn), smoothstep(0.0, 0.3, u)))
			var turns := not went
			if not went:   # (off from standing: a foot in the air already goes on as its step; else the one that is behind goes first)
				var up := 0 if not on[0] and (on[1] or own[0] > own[1]) else 1
				if on[up]: var r := 0 if (at[0] - at[1]).dot(wd) < 0.0 else 1; ph = fposmod(du - 0.02 - 0.5 * r, 1.0)
				else: ph = fposmod(du + (1.0 - du) * 0.35 - 0.5 * up, 1.0)
				for i in 2:
					if not on[i]: own[i] = 0.35; from[i] = Vector3.ZERO; ftilt[i] = tilt[i]; fturn[i] = hy + wrapf(turned[i] - hy, -PI, PI) * 2.0
			var haste := 1.0 + 1.3 * smoothstep(0.05, 0.2, drop) * (1.0 - rn); ph = fposmod(ph + s * dt / st * haste, 1.0)   # (his legs far apart: he takes quick steps till they are under him again)
			for i in 2:
				var q := fposmod(ph + 0.5 * i, 1.0); var new: bool = turns and not on[i]; var fo := _own(at[i]); var hj := P[B_THL if i == 0 else B_THR]; var out := Vector2(fo.x - hj.x, fo.z - hj.z).length()
				if on[i] and (on[1 - i] or own[1 - i] > 0.6) and out > maxf(0.42, 0.54 * c + 0.06) and rn < 0.5 and q < du: ph = fposmod(du - 0.5 * i, 1.0); q = du   # (left behind: its step is now, the other one's after it)
				if on[i] and ((q >= du and q < 0.96) or out > 0.7):   # (its time to go, or left too far behind)
					on[i] = false; own[i] = 0.0; from[i] = Vector3.ZERO; ftilt[i] = tilt[i] + heel[i]; heel[i] = 0.0; foot[i].w = ftilt[i]; fturn[i] = turned[i]; var f0: Vector4 = fly.call(i, 0.0); from[i] = Vector3(at[i].x - f0.x, 0.0, at[i].z - f0.y); new = true
				if on[i]:
					lift[i] = 0.0; at[i].y = pos.y; var g := minf(q / du, 1.0)
					var a := (0.62 * smoothstep(0.52, 1.0, g) * 0.8 - 0.17 * (1.0 - smoothstep(0.0, 0.22, g))) * fw + (0.3 * (1.0 - smoothstep(0.0, 0.35, g)) if back else 0.0)
					tilt[i] = lerpf(tilt[i], lerpf(a, _step(g * dt_, fr).w * fw, rn), 1.0 - exp(-dt * 30.0)); foot[i] = Vector4(at[i].x, at[i].z, 0.0, tilt[i]); fvel[i] = Vector4.ZERO
				else:
					var rem := (1.0 - q) * st / (maxf(s, 0.1) * haste) if q >= du * 0.4 else 0.0; var by := minf(dt * (1.0 - own[i]) / maxf(rem, dt), dt * 7.0); var u := minf(1.0, own[i] + by); own[i] = u
					var D: Vector4 = fly.call(i, u); var D1 := D
					if new: D1 = fly.call(i, minf(u + by, 1.0)); D1.x += vel.x * dt; D1.y += vel.z * dt
					_air(i, D, D1, new, dt); at[i].y = pos.y; turned[i] = lerp_angle(fturn[i], hy, smoothstep(0.0, 0.7, u))
					if u >= 0.999: on[i] = true; lift[i] = 0.0
			return
		# standing: the feet stay as he turns, and step round one after the other once he has turned too far for them
		var other := went
		if absf(wrapf(yaw - stood, -PI, PI)) > 0.5: stood = yaw; other = true   # (another place for his feet)
		hip_y = lerpf(hip_y, clampf(wrapf(stood - yaw, -PI, PI), -0.6, 0.6), 1.0 - exp(-dt * 7.0))
		var c2 := cos(stood); var s2 := sin(stood); var worst := -1; var most := 1.0
		for i in 2:
			var q := _stance(i); var to := pos + Vector3(q.x * c2 + q.z * s2, 0.0, -q.x * s2 + q.z * c2) * sc; var ty := stood + (0.10 if i == 0 else -0.10) * al; at[i].y = pos.y
			if not on[i]:   # (in the air: a step taken standing, or the last one of his run)
				if went: from[i] = at[i]; fturn[i] = turned[i]; ftilt[i] = tilt[i]; flift[i] = lift[i]; own[i] = 0.0
				var step_ := func(u: float) -> Vector4: var k := smoothstep(0.0, 1.0, u); return Vector4(lerpf(from[i].x, to.x, k), lerpf(from[i].z, to.z, k), 0.05 * sin(PI * u) + (1.0 - k) * flift[i], ftilt[i] * (1.0 - k) + 0.28 * sin(PI * u))
				var by := dt / 0.20; own[i] = minf(1.0, own[i] + by); var new: bool = other or own[i] <= by; var D: Vector4 = step_.call(own[i]); _air(i, D, step_.call(minf(own[i] + by, 1.0)) if new else D, new, dt)
				turned[i] = lerp_angle(fturn[i], ty, smoothstep(0.0, 1.0, own[i])); on[i] = own[i] >= 1.0
			else:
				tilt[i] = lerpf(tilt[i], 0.0, 1.0 - exp(-dt * 14.0)); lift[i] = 0.0; foot[i] = Vector4(at[i].x, at[i].z, 0.0, tilt[i]); fvel[i] = Vector4.ZERO
				var far_ := Vector2(at[i].x - to.x, at[i].z - to.z).length() / (0.09 * sc) + absf(wrapf(turned[i] - ty, -PI, PI)) / 0.5
				if far_ > most: most = far_; worst = i
		if worst >= 0 and (on[1 - worst] or own[1 - worst] > 0.7): own[worst] = 0.0; from[worst] = at[worst]; fturn[worst] = turned[worst]; ftilt[worst] = tilt[worst] + heel[worst]; heel[worst] = 0.0; foot[worst].w = ftilt[worst]; flift[worst] = 0.0; on[worst] = false

	# ---- his cuts ----
	## Enemies says when he swings and how far a blade reaches (swing_cd, swing_t, stop_dist): he raises it so long before, that
	## the blow falls as that swing ends; and with nothing to cut he comes back to his guard
	func _cuts(dt: float) -> void:
		var d := far; near = lerpf(near, clampf((was_d - d) / maxf(dt, 0.001), -4.0, 9.0), 1.0 - exp(-dt * 9.0)); was_d = d
		var swing: float = e.swing_t - late; var arm := 0; var lead := 9.0; var fights: bool = e.alive and e.alert and e.state == "engage" and float(e.hold_t) <= 0.0
		if two: arm = (1 if e.swing_l else 0) if swing > 0.0 else (0 if e.swing_l else 1)
		if swing > 0.0: lead = swing
		elif fights:
			var gap: float = d - (float(e.foot.z1) + Player.R + Enemies.KEEP_PAD + pad)   # (Enemies.stop_dist)
			if gap <= 0.0: lead = maxf(e.swing_cd, 0.0) + blow
			elif near > 0.6: lead = maxf(e.swing_cd, gap / near) + blow
		for k in (2 if two else 1):
			var q := cut[k]; var l := lead if k == arm else lead + 0.62
			if q.on and q.c < 0.0:   # going up, or coming down
				if k == arm and swing > 0.0: q.swung = true; _clock(q, -swing, dt)
				elif q.swung: q.c = maxf(q.c + dt, 0.0)
				elif l > 1.4: q.on = false; q.rest = 0.0; q.fore = not q.fore   # (you are out of reach again)
				else: _clock(q, minf(q.t0 + 0.045 * log(1.0 + exp(clampf((-l - q.t0) / 0.045, -20.0, 20.0))), maxf(q.c, -blow - 0.005)), dt)   # (he waits with it raised till it is time)
			elif q.on:   # (through, and at its end on to where the next one begins, if there is one to come)
				q.r = lerpf(1.0, 0.5, smoothstep(0.14, q.t1, q.c)); q.c += dt * q.r
				if q.c >= q.t1:
					if l < 1.4: _begin(q, l)
					else: q.on = false; q.rest = 0.0
			else: q.rest += dt
			if (not q.on or q.c > 0.1) and k == arm and l < blow + wind: _begin(q, l)
		var k3 := _to(al, al_v, 1.0 if e.alert or cut[0].on or cut[1].on else 0.0, 0.11, dt); al = clampf(k3.x, 0.0, 1.0); al_v = k3.y

	## a cut's clock on to `to`: it neither sets off nor stops from one frame to the next
	static func _clock(q: Swing, to: float, dt: float) -> void:
		q.r = lerpf(q.r, clampf(clampf((to - q.to) / dt, 0.0, 1.0) + (to - q.c) * 20.0, 0.0, 2.6), 1.0 - exp(-dt * 40.0)); q.to = to; q.c = minf(q.c + q.r * dt, 0.0) if to < 0.0 else q.c + q.r * dt

	func _begin(q: Swing, lead: float) -> void:
		if not q.on and q.rest > 0.9: q.fore = true   # (from his guard: from his right)
		var l: Array = from_r if q.fore else from_l; q.kind = in_run if q.fore and run_k > 0.5 and in_run != "" else l[rng.randi() % l.size()]; q.fore = not q.fore
		var m: Array = SaberArt._t[q.kind]; q.o = m[0]; q.n = m[1]; q.t0 = m[2]; q.t1 = q.t0 + (q.n - 1) / HZ; q.c = maxf(q.t0, -lead); q.r = 0.0 if q.c <= q.t0 else 1.0; q.to = q.c; q.on = true; q.swung = false; q.id += 1; q.half = clampf(0.055 + 0.2 * (lead - blow), 0.055, 0.16)

	static func rv(d: PackedFloat32Array, a: int, b: int, t: float, m: float) -> Vector3: return Vector3(lerpf(d[a], d[b], t) * m, lerpf(d[a + 1], d[b + 1], t), lerpf(d[a + 2], d[b + 2], t))
	static func rq(d: PackedFloat32Array, a: int, b: int, t: float, m: float) -> Quaternion:
		var x := d[b]; var y := d[b + 1]; var z := d[b + 2]; var w := d[b + 3]; var k := t if d[a] * x + d[a + 1] * y + d[a + 2] * z + d[a + 3] * w >= 0.0 else -t; var r := 1.0 - t
		return Quaternion(d[a] * r + x * k, (d[a + 1] * r + y * k) * m, (d[a + 2] * r + z * k) * m, d[a + 3] * r + w * k).normalized()

	## a group of what he does (0 his body, 1 his right arm, 2 his left) from a cut c seconds from its blow (l: the left hand's, the right one's mirrored)
	func _read(q: Swing, c: float, g: int, l: bool) -> void:
		var f := clampf((c - q.t0) * HZ, 0.0, q.n - 1.001); var i := int(f); var t := f - i; var a := q.o + i * ROW; var b := a + ROW; var m := -1.0 if l else 1.0; var d := SaberArt._d
		if g == 0: sV[0] = rv(d, a, b, t, m); sQ[0] = rq(d, a + 3, b + 3, t, m); sQ[1] = rq(d, a + 7, b + 7, t, m); return
		var h := 11 if g == 1 or l else 25; a += h; b += h; sV[g * 2 - 1] = rv(d, a + 4, b + 4, t, m); sV[g * 2] = rv(d, a + 11, b + 11, t, m); sQ[g * 2] = rq(d, a, b, t, m); sQ[g * 2 + 1] = rq(d, a + 7, b + 7, t, m)
	## ... or from his stances: waiting, on his guard, running (without one for that: his arms as the recorded runner's)
	func _stands(g: int, ago: float) -> void:
		var vi: Array = [[0], [1, 2], [3, 4]][g]; var qi: Array = [[0, 1], [2, 3], [4, 5]][g]; var rk := run_k * (1.0 - aim) if g > 0 else 0.0
		for i: int in vi: sV[i] = (st[0][0][i] as Vector3).lerp(st[1][0][i], al)
		for i: int in qi: sQ[i] = (st[0][1][i] as Quaternion).slerp(st[1][1][i], al)
		if rk <= 0.0: return
		if st[2] != null:
			for i: int in vi: sV[i] = sV[i].lerp(st[2][0][i], rk)
			for i: int in qi: sQ[i] = sQ[i].slerp(st[2][1][i], rk)
			return
		var d := SaberArt._d; var fr := SaberArt.fast(pace); var x := fposmod(ph - ago * pace / SaberArt.stride(pace), 1.0) * 32.0; var i := mini(int(x), 31); var t := x - i; var o := 11 if g == 1 else 25; var a: int = SaberArt._t.run[0] + i * RROW + o; var b: int = SaberArt._t.jog[0] + i * RROW + o
		sV[vi[0]] = sV[vi[0]].lerp(rv(d, b + 4, b + 4 + RROW, t, 1.0).lerp(rv(d, a + 4, a + 4 + RROW, t, 1.0), fr), rk); sV[vi[1]] = sV[vi[1]].lerp(rv(d, b + 11, b + 11 + RROW, t, 1.0).lerp(rv(d, a + 11, a + 11 + RROW, t, 1.0), fr), rk)
		for k in 2: var j := k * 7; sQ[qi[k]] = sQ[qi[k]].slerp(rq(d, b + j, b + j + RROW, t, 1.0).slerp(rq(d, a + j, a + j + RROW, t, 1.0), fr), rk)

	static func _log(q: Quaternion) -> Vector3:
		var v := Vector3(q.x, q.y, q.z); var w := q.w
		if w < 0.0: v = -v; w = -w
		var l := v.length(); return v * (2.0 * atan2(l, w) / l) if l > 1e-6 else v * 2.0
	static func _exp(v: Vector3) -> Quaternion: var a := v.length(); return Quaternion(v / a, a) if a > 1e-6 else Quaternion.IDENTITY

	## what a group of him should do now, or a moment ago (sV, sQ). With a cut of each hand under way his body goes over from the
	## one's to the other's little by little: it winds up for the next while the last still goes through
	func _source(g: int, ago: float) -> void:
		var k := g - 1 if two and g > 0 else (1 if two and cut[1].on and not cut[0].on else 0); var q := cut[k]
		if g > 0 or not (two and cut[0].on and cut[1].on):
			if q.on: _read(q, q.c - ago * q.r, g, k == 1)
			else: _stands(g, ago)
			return
		var a := q.c - ago * q.r; var b := cut[1].c - ago * cut[1].r; var w := smoothstep(-0.28, 0.28, absf(a) - absf(b))
		_read(q, a, 0, false); var v := sV[0]; var q0 := sQ[0]; var q1 := sQ[1]; _read(cut[1], b, 0, true); sV[0] = v.lerp(sV[0], w); sQ[0] = q0.slerp(sQ[0], w); sQ[1] = q1.slerp(sQ[1], w)

	## what a group of him follows now (any number that is another for another thing), and how soon what is left of the last thing is half gone
	var half := 0.13
	func _doing(g: int) -> int:
		var id := 0; half = 0.13
		for k in (2 if two else 1):
			if cut[k].on and (g == 0 or not two or k == g - 1): id = id * 4096 + cut[k].id * 2 + k + 1; half = cut[k].half if id < 4096 else maxf(half, cut[k].half)
		return id
	## what he does now (V, Q). As he turns to something else, the way he was moving goes on and dies away into it: nothing jumps, nothing stops dead
	func _settle(dt: float) -> void:
		for g in 3:
			var id := _doing(g); var vi: Array = [[0], [1, 2], [3, 4]][g]; var qi: Array = [[0, 1], [2, 3], [4, 5]][g]
			if id != src[g] and src[g] >= 0:   # (where it would have been a moment ago, for its speed)
				_source(g, dt)
				for i: int in vi: oV[i] = V[i] - sV[i]; dV[i] = sV[i]
				for i: int in qi: oQ[i] = _log(Q[i] * sQ[i].inverse()); vQ[i] = vQ[i].limit_length(22.0)
				var was: Array[Quaternion] = []
				for i: int in qi: was.push_back(sQ[i])
				_source(g, 0.0)
				for i: int in vi: dV[i] = vV[i].limit_length(12.0) - (sV[i] - dV[i]) / dt
				for j in qi.size(): var i: int = qi[j]; dQ[i] = vQ[i] - _log(sQ[i] * was[j].inverse()) / dt
				dy[g] = 1.3863 / half
			else: _source(g, 0.0)
			src[g] = id; var y := dy[g]; var ex := exp(-y * dt)
			for i: int in vi:
				var b := dV[i] + oV[i] * y; oV[i] = (oV[i] + b * dt) * ex; dV[i] = (dV[i] - b * y * dt) * ex; var n := sV[i] + oV[i]; vV[i] = (n - V[i]) / dt; V[i] = n
			for i: int in qi:
				var b := dQ[i] + oQ[i] * y; oQ[i] = (oQ[i] + b * dt) * ex; dQ[i] = (dQ[i] - b * y * dt) * ex; var n := (_exp(oQ[i]) * sQ[i]).normalized(); vQ[i] = _log(n * Q[i].inverse()) / dt; Q[i] = n
		var k4 := _to(cw, cw_v, 1.0 if cut[0].on or cut[1].on else 0.0, 0.06, dt); cw = clampf(k4.x, 0.0, 1.0); cw_v = k4.y

	# ---- every bone, for this moment ----
	func _on(b: int, turn: Basis) -> void:
		var a: int = PARENT[b]; P[b] = P[a] + G[a] * _off[b]; G[b] = G[a] * turn

	## a limb (LIMBS: 0, 1 the arms, 2, 3 the legs) from where its top joint is to w, its middle joint out toward `pole`
	func _limb(i: int, w: Vector3, pole: Vector3, y0 := -9.0) -> void:
		var L: Array = LIMBS[i]; var s := P[L[0]]; var l1 := _len[i * 2]; var l2 := _len[i * 2 + 1]; var to := w - s; var d := clampf(to.length(), absf(l1 - l2) + 0.02, l1 + l2 - 0.0012); var u := to.normalized()
		var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d); var h := sqrt(maxf(0.0, l1 * l1 - a * a)); var pp := pole - u * pole.dot(u); pp = pp.normalized() if pp.length_squared() > 1e-8 else Vector3.BACK
		var m := s + u * a + pp * h; var n := s + u * d
		if m.y < y0: m = Hero.off_floor(s, m, n, y0); pp = m - s - u * (m - s).dot(u); pp = pp if pp.length_squared() > 1e-6 else pole   # (lying down: the elbow or the knee kept off the ground)
		P[L[1]] = m; P[L[2]] = n; G[L[0]] = ElderArt.frame(m - s, pp) * _fr[i * 2]; G[L[1]] = ElderArt.frame(n - m, pp) * _fr[i * 2 + 1]

	const SINK := 0.16; const REACH := 0.804   # (so far his feet may pull him down; and so far a leg goes before he does, m: a knee never quite straight, for one that is snaps as it bends)
	const HEAD := Vector3(0.0, 1.70, 0.02)   # (his head's middle at rest: where the bullets find it, Enemies' ball)
	static func _soft(x: float, a: float, b: float) -> float: return b * tanh(x / b) if x > 0.0 else a * tanh(x / a)   # (x, eased to a stop at -a and b)

	func _pose(dt: float, eye: Vector3, aimed: bool) -> void:
		_settle(dt); var go := run_k; var br := sin(clock * 1.7) * 0.010 * (1.0 - 0.6 * go); var hq := Q[0]; var cq := Q[1]; var hp := V[0]
		var f0 := _own(at[0]); var f1 := _own(at[1])
		if go > 0.002:   # as he runs: the recorded runner's hips and chest (less of them while he cuts)
			var d := SaberArt._d; var fr := SaberArt.fast(pace); var x := ph * 32.0; var i := mini(int(x), 31); var t := x - i; var a: int = SaberArt._t.run[0] + i * RROW; var b: int = SaberArt._t.jog[0] + i * RROW; var k := go * lerpf(0.55, 1.0, smoothstep(1.2, 3.0, pace)) * (0.35 if back else 1.0)
			var rp := rv(d, b, b + RROW, t, 1.0).lerp(rv(d, a, a + RROW, t, 1.0), fr); rp.z -= 0.075; var hr := rq(d, b + 3, b + 3 + RROW, t, 1.0).slerp(rq(d, a + 3, a + 3 + RROW, t, 1.0), fr); var cr := rq(d, b + 7, b + 7 + RROW, t, 1.0).slerp(rq(d, a + 7, a + 7 + RROW, t, 1.0), fr)
			hp = hp.lerp(rp, k); hq = hq.slerp(hr, k * (1.0 - 0.4 * cw)); cq = cq.slerp(Quaternion(Vector3.RIGHT, -0.07) * cr, k * (1.0 - 0.8 * cw))
		var yw: float = e.yaw; var rl := Vector3(ro.x * cos(yw) - ro.z * sin(yw), 0.0, ro.x * sin(yw) + ro.z * cos(yw)) / float(e.scale); var rr := Basis(Vector3.UP, ry); hp = rr * hp   # (rl: the way his body is behind)
		var stl := 1.0 - go; hp.x += ((f0.x + f1.x) * 0.5 - rl.x) * stl; hp.z += ((f0.z + f1.z) * 0.5 - rl.z) * stl; hp += Vector3(0.012 * sin(clock * 0.61), 0.004 * sin(clock * 1.7 + 0.6), 0.010 * sin(clock * 0.47)) * stl * (1.0 - cw)
		cq = Quaternion(Vector3.RIGHT, -clampf((drop - 0.06) * 1.8, 0.0, 0.2)) * cq   # (lower on his feet he holds himself straighter)
		var hb := Basis(Vector3.UP, hip_y + ry) * Basis(hq); var ch := rr * Basis.from_euler(Vector3(-sx[S_BACK] - br, sx[S_TURN], sx[S_ROLL])) * Basis(cq)
		P[B_HIPS] = hp; G[B_HIPS] = hb; P[B_SPINE] = hp + hb * _off[B_SPINE]; G[B_SPINE] = Basis(hb.get_rotation_quaternion().slerp(ch.get_rotation_quaternion(), 0.5)); P[B_CHEST] = P[B_SPINE] + G[B_SPINE] * _off[B_CHEST]; G[B_CHEST] = ch
		_head(dt, eye, aimed)
		# his head stays where the bullets meet it: whatever the rest of him does goes round it
		var o := P[B_HEAD] + G[B_HEAD] * (HEAD - (REST[B_HEAD] as Vector3)) - HEAD; var sh := o - Vector3(_soft(o.x, 0.05, 0.05), _soft(o.y, 0.09, 0.03), _soft(o.z, 0.11, 0.13)); hp += rl - sh; hp.y -= clampf(sx[S_KNEES], 0.0, 0.14)
		# down as far as a planted leg asks
		var ank: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var need := 0.0
		for i in 2:
			var sg := 1.0 if i == 0 else -1.0; var p := f0 if i == 0 else f1; var fy := wrapf(turned[i] - float(e.yaw), -PI, PI) - sg * TOE_OUT * 0.65 * go; var a := tilt[i] + heel[i]; var ca := cos(a); var sa := sin(a); var fd := Basis(Vector3.UP, fy + sg * TOE_OUT).z
			var ahead := BALL - BALL * ca + ANKLE * sa if a > 0.0 else -0.055 + 0.055 * ca + ANKLE * sa; var high := ANKLE * ca + (BALL * sa if a > 0.0 else -0.055 * sa)
			ank[i] = Vector3(p.x, maxf(p.y, 0.0) + lift[i] + high, p.z) + fd * ahead; var ax := Vector3(cos(sg * TOE_OUT), 0.0, -sin(sg * TOE_OUT))
			G[B_FTL if i == 0 else B_FTR] = Basis(Vector3.UP, fy) * Basis(ax, a)
			G[B_TOEL if i == 0 else B_TOER] = Basis(Vector3.UP, fy) * Basis(ax, minf(a, 0.0) + (a * 0.75 * clampf(lift[i] / 0.05, 0.0, 1.0) if not on[i] and a > 0.0 else 0.0))
			var j := hp + hb * _off[B_THL if i == 0 else B_THR]; var out := Vector2(j.x - ank[i].x, j.z - ank[i].z); var lack := j.y - ank[i].y - sqrt(maxf(REACH * REACH - out.length_squared(), 0.04))
			if lack > SINK and (on[i] or own[i] > 0.9):   # (it can not reach: the foot drags after him)
				var l := out.length(); var by := Vector3(out.x, 0.0, out.y) * maxf(0.0, 1.0 - sqrt(maxf(REACH * REACH - pow(j.y - SINK - ank[i].y, 2.0), 0.01)) / l); ank[i] += by; at[i] += Vector3(by.x * cos(yw) + by.z * sin(yw), 0.0, -by.x * sin(yw) + by.z * cos(yw)) * float(e.scale); foot[i].x = at[i].x; foot[i].y = at[i].z; lack = SINK
			need = maxf(need, minf(lack, SINK) * (1.0 if on[i] else smoothstep(0.55, 1.0, own[i])))
			if not on[i]:   # (in the air a leg comes to its full length little by little)
				var v := ank[i] - j; var d := v.length(); var a0 := REACH - 0.05
				if d > a0: ank[i] = j + v * lerpf(1.0, (a0 + 0.05 * (1.0 - exp((a0 - d) / 0.05))) / d, smoothstep(0.0, 0.35, own[i]) * (1.0 - smoothstep(0.65, 1.0, own[i])))
			# (a leg left behind goes up on the ball of its foot before he sinks for it)
			if on[i]: heel[i] = lerpf(heel[i], clampf(heel[i] + (lack + 0.01) * 6.0, 0.0, 0.8) * smoothstep(-0.05, 0.25, out.x * fd.x + out.y * fd.z) * stl, 1.0 - exp(-dt * 20.0))
		drop = maxf(need, lerpf(drop, need, 1.0 - exp(-dt * 12.0))); hp.y -= drop; var mv := hp - P[B_HIPS]
		for b: int in [B_HIPS, B_SPINE, B_CHEST, B_NECK, B_HEAD]: P[b] += mv
		_arms(dt); _legs(ank); _sleeves(dt); _cloth(); _face(dt)

	## his head: on you as he fights, whichever way his chest is turned; now here, now there while he waits
	func _head(dt: float, eye: Vector3, aimed: bool) -> void:
		var want := 0.0; var wp := 0.0
		if aimed:
			var to := _own(eye); var fl := Vector2(to.x, to.z).length()
			if e.alert and fl > 0.3: want = clampf(atan2(to.x, to.z), -1.2, 1.2); wp = clampf(-atan2(to.y - 1.66, fl), -0.6, 0.6)
			else:
				gaze_t -= dt
				if gaze_t <= 0.0: gaze_t = rng.randf_range(1.4, 5.0); gaze = rng.randf_range(-0.7, 0.7)
				want = gaze
		look = lerpf(look, want, 1.0 - exp(-dt * 6.0)); nod = lerpf(nod, wp + 0.03 * al, 1.0 - exp(-dt * 8.0))
		var C := G[B_CHEST]; var rel := (C.transposed() * Basis.from_euler(Vector3(nod, look, 0.0), EULER_ORDER_YXZ)).get_rotation_quaternion(); var v := _log(rel); rel = _exp(v.normalized() * _soft(v.length(), 1.3, 1.3))
		P[B_NECK] = P[B_CHEST] + C * _off[B_NECK]; G[B_NECK] = C * Basis(Quaternion.IDENTITY.slerp(rel, 0.42)); P[B_HEAD] = P[B_NECK] + G[B_NECK] * _off[B_HEAD]
		G[B_HEAD] = C * Basis(rel) * Basis.from_euler(Vector3(sx[S_NOD], sx[S_HTURN], 0.0))

	## his arms: the wrists where the moves have them (as his chest sees them); a hilt held in both hands goes with the right one, the left one on it whatever comes
	func _arms(dt: float) -> void:
		var C := G[B_CHEST]; var c := P[B_CHEST]; var go := run_k; var jolt := Vector3(0.0, 0.020 * sin(2.0 * TAU * ph + 0.9), 0.012 * sin(2.0 * TAU * ph)) * go * (1.0 - cw); var sway := cos(TAU * (ph - 0.06)) * go * (1.0 - cw) * (0.0 if back else 1.0)
		_on(B_CLAVR, Basis(Q[2])); _on(B_CLAVL, Basis(Q[4])); P[B_UAL] = P[B_CLAVL] + G[B_CLAVL] * _off[B_UAL]; P[B_UAR] = P[B_CLAVR] + G[B_CLAVR] * _off[B_UAR]
		var hurt := 1.0 - 0.7 * cw; var jerk := Vector3(0.0, 0.10, -0.30) * clampf(sx[S_HANDS], -0.1, 0.4) * hurt; var tip := Basis.from_euler(Vector3(-sx[S_TIPX], 0.0, sx[S_TIPZ]) * hurt); jolt += jerk   # (a shot that has struck him goes through his arms to the tips of his blades)
		var wr := c + C * (V[1] + jolt + Vector3(0.0, 0.02, 0.085 if two else 0.02) * -sway); var wl := c + C * (V[3] + jolt + Vector3(0.0, 0.02, 0.085) * sway); var HR := C * tip * Basis(Q[3]); var HL := C * (tip.transposed() if two else tip) * Basis(Q[5]); var hold := 0.0 if two else smoothstep(0.30, 0.90, maxf(al, go))
		if hold > 0.0:
			var T := HR * _hilt0[0].basis; var y := T.y; var ly := (HL * _hilt0[1].basis).y; var on_ := Basis(Quaternion(ly, y)) * HL if ly.dot(y) > -0.95 else HL; var grip := wr + HR * _hilt0[0].origin + y * LOW; var lw := grip - on_ * _hilt0[1].origin
			var far := lw - P[B_UAL]; var most := _len[0] + _len[1] - 0.006   # (out of the left hand's reach: both of them nearer)
			if far.length() > most and hold > 0.98: var by := far.normalized() * (most - far.length()); wr += by; lw += by
			wl = wl.lerp(lw, hold); HL = Basis(HL.get_rotation_quaternion().slerp(on_.get_rotation_quaternion(), hold))
		_limb(1, wr, C * V[2]); _limb(0, wl, C * V[4]); G[B_HANDR] = HR; G[B_HANDL] = HL
		var o := (1.0 - hold) * (0.0 if two else 0.55); var ax := (HAND_L[0] as Vector3).cross(HAND_L[1]).normalized()   # (his free hand: half open)
		_on(B_F1L, Basis(ax, -o)); _on(B_F2L, Basis(ax, -o * 1.3)); _on(B_THBL, Basis(ax, -o * 0.4)); _on(B_F1R, Basis.IDENTITY); _on(B_F2R, Basis.IDENTITY); _on(B_THBR, Basis.IDENTITY)

	## how far b is turned about x0 from a (both take x0 the same way), the nearest to what it was
	static func _twist(a: Basis, b: Basis, x0: Vector3, was: float) -> float:
		var q := (a.transposed() * b).get_rotation_quaternion(); var t := 2.0 * atan2(Vector3(q.x, q.y, q.z).dot(x0), q.w); t = was + wrapf(t - was, -PI, PI); return t if absf(t) < 4.2 else wrapf(t, -PI, PI)

	## what goes with an arm: its shoulder's cap half way, the forearm's twist, and the sleeve, whose under side hangs from it as a
	## weight does (a pendulum round the arm), left behind as the arm goes
	func _sleeves(dt: float) -> void:
		hn += 1
		var yw: float = e.yaw; var me := Vector3(vel.x * cos(yw) - vel.z * sin(yw), 0.0, vel.x * sin(yw) + vel.z * cos(yw)) / float(e.scale); var n := int(ceil(dt / 0.017)); var h := dt / n; var ds := PackedVector3Array([Vector3.ZERO, Vector3.ZERO]); var zs := PackedVector3Array([Vector3.ZERO, Vector3.ZERO])
		for i in 2:
			var sg := 1.0 if i == 0 else -1.0; var L: Array = LIMBS[i]; var c := B_CLAVL if i == 0 else B_CLAVR; var add := 0 if i == 0 else B_CLAVR - B_CLAVL
			for k in 2:
				var j := i * 2 + k; var a := P[L[k]]; var z1 := P[L[k + 1]]; var d := (z1 - a).normalized(); var mid := a.lerp(z1, 0.6); var going := (mid - smid[j]) / dt + me if sz[j] != Vector3.ZERO else Vector3.ZERO; smid[j] = mid; sgo[j] = sgo[j].lerp(going.limit_length(9.0), 1.0 - exp(-dt * 22.0))
				var pole := SaberArt.up_side(d, sg) + sgo[j] * 0.09
				if flat > 0.0: pole = pole.lerp(d.cross(Vector3.UP) * (sg * 1.0) + Vector3(0.0, 0.25, 0.0), flat)   # (lying: spread on the ground beside it)
				var z := sz[j]
				if z == Vector3.ZERO: z = pole; sw[j] = 0.0
				z -= d * z.dot(d); z = z.normalized() if z.length_squared() > 1e-6 else ElderArt.frame(d, pole).z
				var p := pole - d * pole.dot(d); var pl := minf(p.length(), 1.4); var w := sw[j]
				for m in n: w += (130.0 * pl * clampf(atan2(z.cross(p).dot(d), z.dot(p)), -1.2, 1.2) - 13.0 * w) * h; w = clampf(w, -22.0, 22.0); z = z.rotated(d, w * h)
				sz[j] = z; sw[j] = w; ds[k] = d; zs[k] = z
			# what lies on the arm turns from the shoulder to the elbow little by little, not all of it in the bend
			var hz := zs[0]; var C := G[B_CHEST]; _learnt(i, sg, C, ds[0], ds[1], dt); pits[i] = C * Vector3(-0.045 * sg, 0.02, 0.0) * smoothstep(0.25, 0.75, -C.y.dot(ds[0])) * (1.0 - flat)
			if ds[0].dot(ds[1]) > -0.98: var zt := Quaternion(ds[1], ds[0]) * zs[1]; var t := atan2(hz.cross(zt).dot(ds[0]), hz.dot(zt)); zs[0] = hz.rotated(ds[0], t * 0.55 * (1.0 - smoothstep(2.2, 3.1, absf(t))))
			for k in 2:
				var b: int = L[k]; var j := i * 2 + k; var a := P[b]; var d := ds[k]; var x0 := ((REST[L[k + 1]] as Vector3) - (REST[b] as Vector3)).normalized(); var F := G[b]
				var H0 := Basis(d, zs[k].cross(d), zs[k]) * _slv0[j]; var tw := _twist(H0, F, x0, 0.0); G[b] = H0 * Basis(x0, tw * 0.25)
				if k == 0:
					P[B_UATL + add] = a + F * _off[B_UATL + add]; G[B_UATL + add] = F
					_helper(B_SHOL + add, 0, i, sg, G[c], a, Vector3.ZERO); _helper(B_PITL + add, 1, i, sg, C, P[B_CHEST] + C * _off[B_PITL + add], Vector3.ZERO); _helper(B_UAHL + add, 2, i, sg, Basis(d, hz.cross(d), hz) * _slv0[j], a, _off[B_UAHL + add])
				else:
					tws[i] = _twist(F, G[L[2]], x0, tws[i]); P[B_FATL + add] = a + F * _off[B_FATL + add]; G[B_FATL + add] = F * Basis(x0, tws[i] * 0.5)
					_helper(B_SLVL + add, 3, i, sg, H0, a, Vector3.ZERO); _helper(B_CUFL + add, 4, i, sg, Basis(d, clampf(-sw[j] * 0.03, -0.4, 0.4)) * H0, a, _off[B_CUFL + add])

	## the coat's helper bones as the cloth itself lay with an arm like this (learn.py; a right arm as a left one in a mirror): u, f:
	## the ways the upper arm and the forearm go. A little behind the arm, as cloth is; lying on the ground each is as it was cut
	func _learnt(i: int, sg: float, C: Basis, u: Vector3, f: Vector3, dt: float) -> void:
		if hg.is_empty(): hg.resize(30)
		var new := hg[i * 15] == Vector4.ZERO   # (each arm by itself: the right one had been taken for one already begun, its sleeve growing out of nothing as he was first seen)
		if not new and band() > 1 and (hn + i) % 3 > 0: return
		var T := C.transposed(); var m := Vector3(sg, 1, 1); u = (T * u) * m; f = (T * f) * m; var g := (T * Vector3.DOWN) * m; var o := i * 15; var by := 1.0 if new else 1.0 - exp(-dt * (24.0 if band() < 2 else 60.0))
		var q := [Vector4(1, u.x, u.y, u.z), Vector4(f.x, f.y, f.z, g.x), Vector4(g.y, g.z, u.x * f.x, u.x * f.y), Vector4(u.x * f.z, u.y * f.x, u.y * f.y, u.y * f.z), Vector4(u.z * f.x, u.z * f.y, u.z * f.z, u.x * u.x), Vector4(u.y * u.y, u.x * u.y, u.x * u.z, u.y * u.z), Vector4(f.x * f.x, f.y * f.y, f.x * f.y, f.x * f.z), Vector4(f.y * f.z, u.dot(g), f.dot(g), u.cross(f).dot(g))]
		var M := SaberArt._hang
		for r in 15:
			var v := Vector4.ZERO; var k := r * 8
			for a: Vector4 in q: v += M[k] * a; k += 1
			if flat > 0.0: var c := Vector4.ZERO; c[r % 3] = 1.0; v = v.lerp(c, flat)
			hg[o + r] = hg[o + r].lerp(v, by)
	## one of them (n) put where it is: turned as H, about at; its own joint from there at rest: off
	func _helper(b: int, n: int, i: int, sg: float, H: Basis, at_: Vector3, off: Vector3) -> void:
		var o := i * 15 + n * 3; var x := hg[o]; var y := hg[o + 1]; var z := hg[o + 2]
		if sg < 0.0: x = Vector4(x.x, -x.y, -x.z, -x.w); y.x = -y.x; z.x = -z.x
		var A := Basis(Vector3(x.x, y.x, z.x), Vector3(x.y, y.y, z.y), Vector3(x.z, y.z, z.z)); P[b] = at_ + H * (Vector3(x.w, y.w, z.w) + A * off); G[b] = H * A

	func _legs(ank: Array[Vector3]) -> void:
		for i in 2:
			var th: int = LIMBS[i + 2][0]; var sh: int = LIMBS[i + 2][1]; var ft: int = LIMBS[i + 2][2]; var hi := B_HIPL if i == 0 else B_HIPR; var kn := B_KNEEL if i == 0 else B_KNEER; var toe := B_TOEL if i == 0 else B_TOER
			var tf := G[ft]; var tt := G[toe]; P[th] = P[B_HIPS] + G[B_HIPS] * _off[th]; var fz := Vector3(tf.z.x, 0.0, tf.z.z)
			_limb(i + 2, ank[i], G[B_HIPS].z + fz * 0.7 + G[B_HIPS].x * ((0.16 if i == 0 else -0.16) + (0.22 if i == 0 else -0.22) * al * (1.0 - run_k))); G[ft] = tf; G[toe] = tt; P[toe] = P[ft] + tf * _off[toe]
			P[hi] = P[th]; G[hi] = Basis(G[B_HIPS].get_rotation_quaternion().slerp(G[th].get_rotation_quaternion(), 0.5)); P[kn] = P[sh]; G[kn] = Basis(G[th].get_rotation_quaternion().slerp(G[sh].get_rotation_quaternion(), 0.5))

	## the coat's skirt: each of its corners pushed out by the thigh under it, and swinging after him; the sash's loops and ends
	func _cloth() -> void:
		var I := G[B_HIPS].transposed(); var f := sx[S_SKIRT] * 0.6; var lean := asin(clampf(G[B_HIPS].z.y, -1.0, 1.0)); var side := asin(clampf(G[B_HIPS].x.y, -1.0, 1.0))
		for i in 2:
			var d := I * (P[LIMBS[i + 2][1]] - P[LIMBS[i + 2][0]]); var a := atan2(-d.z, -d.y); var sg := 1.0 if i == 0 else -1.0; var o := clampf(atan2(d.x * sg, -d.y) - 0.08, 0.0, 0.7) * 0.75 * sg
			_on(B_SKFL if i == 0 else B_SKFR, Basis.from_euler(Vector3(minf(a * 0.76 + 0.02, 0.05) + clampf(f, -0.25, 0.10), 0.0, o * 0.8)))
			_on(B_SKBL if i == 0 else B_SKBR, Basis.from_euler(Vector3(maxf(a * 0.76 - 0.02, -0.05) + clampf(f, -0.10, 0.3), 0.0, o * 0.8)))
			_on(B_SKSL if i == 0 else B_SKSR, Basis.from_euler(Vector3(clampf(a * 0.3 + f, -0.4, 0.4), 0.0, o)))
		var s := sx[S_SASH]; var fa_ := minf(0.0, atan2(-(I * (P[B_SHL] - P[B_THL])).z, 0.4) * 0.8)   # (the ends over his left thigh)
		_on(B_BOWO, Basis.from_euler(Vector3(-s * 0.4, 0.0, 0.0))); _on(B_BOWI, Basis.from_euler(Vector3(-s * 0.4, 0.0, 0.0)))
		_on(B_ENDO, Basis.from_euler(Vector3(clampf(minf(lean - s, 0.02) + fa_ * 0.7, -1.2, 0.05), 0.0, clampf(-side + s * 0.25, -0.5, 0.5)))); _on(B_ENDI, Basis.from_euler(Vector3(clampf(minf(lean * 0.9 - s * 1.2, 0.02) + fa_ * 0.75, -1.2, 0.05), 0.0, clampf(-side * 0.8 - s * 0.2, -0.5, 0.5))))

	const LIDS := 0.66   # (how far his lids turn to shut his eyes)
	## his face: his eyes on you, a blink now and then, his brow down and his teeth bared as he strikes
	func _face(dt: float) -> void:
		blink_t -= dt; blink += dt
		if blink_t <= 0.0: blink_t = rng.randf_range(1.6, 5.5); blink = 0.0
		var bl := smoothstep(0.0, 0.06, blink) * (1.0 - smoothstep(0.09, 0.19, blink)); var on_ := maxf(1.0 - absf(cut[0].c + 0.02) / 0.2 if cut[0].on else 0.0, 1.0 - absf(cut[1].c + 0.02) / 0.2 if cut[1].on else 0.0); shout = lerpf(shout, clampf(maxf(maxf(on_, yell), ouch * 0.8), 0.0, 1.0), 1.0 - exp(-dt * 22.0)); ouch = maxf(0.0, ouch - dt * 3.2)
		bl = maxf(bl, smoothstep(0.25, 0.9, ouch) * 0.85)   # (his eyes screwed up as a shot strikes him)
		_on(B_JAW, Basis(Vector3.RIGHT, 0.19 * shout - 0.022 if band() < 2 else 0.0)); _on(B_LIDS, Basis(Vector3.RIGHT, LIDS * bl)); _on(B_BROW, Basis.IDENTITY); P[B_BROW] += G[B_HEAD] * Vector3(0.0, -0.0035 * maxf(shout, al * 0.5), 0.0)
		_on(B_EYEL, Basis.IDENTITY); _on(B_EYER, Basis.IDENTITY)

	# ---- out to the screen ----
	func _skin(_dt: float, real: float) -> void:
		for b in NB:
			var bs := G[b]; var X := bs.x; var Y := bs.y; var Z := bs.z; var o := P[b] - bs * (REST[b] as Vector3); var k := b * 3
			rows[k] = Vector4(X.x, Y.x, Z.x, o.x); rows[k + 1] = Vector4(X.y, Y.y, Z.y, o.y); rows[k + 2] = Vector4(X.z, Y.z, Z.z, o.z)
		var am := PackedVector3Array([P[B_UAL], P[B_FAL], P[B_HANDL], P[B_UAR], P[B_FAR], P[B_HANDR]])
		mat.set_shader_parameter("arms_was", am0 if not am0.is_empty() else am); mat.set_shader_parameter("arms", am); mat.set_shader_parameter("ups_was", up0 if not up0.is_empty() else sz); mat.set_shader_parameter("ups", sz); mat.set_shader_parameter("pits", pits); am0 = am; up0 = sz.duplicate()
		for k in hilts.size():
			hx0[k] = hx[k]
			if not loose: hx[k] = Transform3D(G[B_HANDR if k == 0 else B_HANDL], P[B_HANDR if k == 0 else B_HANDL]) * grip0[k]
		send(rows, real)
	func _between(dt: float) -> void: _blades(dt)

	## the hilts in his hands (or where they fell), the blades from them, and the fan of where they have just been
	func _blades(dt: float) -> void:
		var W: Transform3D = e.g.transform; var mouth: float = MOUTH[1 if two else 0]; var most := 0.0; var fill := hw[1] < clock - 0.35
		var step := clock - hw[1] >= 0.014 or fill
		for k in hilts.size():
			var T := hx[k] if mixed >= 1.0 else hx0[k].interpolate_with(hx[k], mixed); hilts[k].transform = T; var m := T * Vector3(0.0, mouth, 0.0); var t := T * Vector3(0.0, mouth + LONG * out, 0.0)
			seg[k * 2] = Vector4(m.x, m.y, m.z, lit if out > 0.01 else 0.0); seg[k * 2 + 1] = Vector4(t.x, t.y, t.z, 0.0)
			var sp := (t - tip0[k]).length() / maxf(dt, 0.001); tip0[k] = t; var s := smoothstep(3.0, 8.5, sp) * lit if not fill else 0.0; var M := hm[k]; var N := ht[k]; var S := hs[k]
			if step:
				for i in range(HIST - 1, 1, -1): M[i] = M[i - 1]; N[i] = N[i - 1]; S[i] = S[i - 1]
				M[1] = M[0]; N[1] = N[0]; S[1] = S[0]
			M[0] = W * m; N[0] = W * t; S[0] = s
			if fill: M.fill(M[0]); N.fill(N[0]); S.fill(0.0)
			hm[k] = M; ht[k] = N; hs[k] = S
			for i in HIST: most = maxf(most, S[i])
		if step:
			for i in range(HIST - 1, 1, -1): hw[i] = hw[i - 1]
			hw[1] = hw[0] if not fill else clock - 0.001
		hw[0] = clock
		if fill:
			for i in HIST: hw[i] = clock - 0.02 * i
		mat.set_shader_parameter("seg", seg); bmat.set_shader_parameter("seg", seg); hmat.set_shader_parameter("lit", lit * smoothstep(0.0, 0.1, out))
		var b := lit > 0.01 and out > 0.01
		if blade.visible != b: blade.visible = b
		if pool.visible: pmat.set_shader_parameter("seg", seg); var mid := Vector3((seg[0].x + seg[1].x) * 0.5, 0.0, (seg[0].z + seg[1].z) * 0.5); mid = mid.lerp(Vector3((seg[2].x + seg[3].x) * 0.5, 0.0, (seg[2].z + seg[3].z) * 0.5), 0.5) if two else mid; mid.y = 0.018; pool.position = mid; pmat.set_shader_parameter("place", mid)
		var f := most > 0.02
		if fan.visible != f: fan.visible = f
		if not f: return
		var I := W.affine_inverse()
		for k in 2:
			for i in HIST:
				if k >= hilts.size(): fa[HIST + i] = Vector4(0, 0, 0, 9.0); fb[HIST + i] = Vector4.ZERO; continue
				var m := I * hm[k][i]; var t := I * ht[k][i]; fa[k * HIST + i] = Vector4(m.x, m.y, m.z, clock - hw[i]); fb[k * HIST + i] = Vector4(t.x, t.y, t.z, hs[k][i])
		fmat.set_shader_parameter("ha", fa); fmat.set_shader_parameter("hb", fb)

	## a shot has struck him (Enemies.damage): he starts away from it, his head thrown back if it was that
	func hit(p: Vector3, dir: Vector3, weak: bool, dmg: float, _fx) -> void:
		var k := clampf(dmg / 45.0, 0.35, 1.3); var y: float = e.yaw; var dl := dir.x * cos(y) - dir.z * sin(y); var df := dir.x * sin(y) + dir.z * cos(y); var o := _own(p); struck = Vector3(dl, 0.0, df)
		sv[S_BACK] -= df * 5.2 * k; sv[S_ROLL] -= dl * 3.4 * k; sv[S_TURN] += (dl * signf(o.z + 0.01) * 2.4 + df * -clampf(o.x / 0.2, -1.0, 1.0) * 4.4) * k
		if weak: sv[S_NOD] += df * 8.5 * k; sv[S_HTURN] += dl * 7.0 * k
		else: sv[S_NOD] -= df * 2.6 * k
		sv[S_HANDS] += 5.0 * k; sv[S_TIPX] += (rng.randf_range(1.5, 4.5) if df < 0.0 else -3.0) * k; sv[S_TIPZ] += rng.randf_range(-4.0, 4.0) * k; sv[S_KNEES] += (0.75 if o.y > 1.1 else 1.15) * k; ouch = minf(1.0, ouch + 0.5 + 0.5 * k)
		for i in sv.size(): sv[i] = clampf(sv[i], -11.0, 11.0)

	# ---- his death ----
	const FOOT := [Vector3(0, -0.092, -0.062), Vector3(0, -0.092, 0.180), Vector3(0, -0.050, 0.197), Vector3(0, 0.016, 0.05)]   # (a boot's corners from its ankle)
	const ENDS := [0.105, -0.175]   # (a hilt's two ends, from the middle of the hand)
	## he goes down (Enemies.update_dying, each frame): struck from the front his knees give and he goes over backwards; from
	## behind, down on his knees and on to his face; his blades go out, their hilts slip from his hands. He lies there till he sinks
	func fall(dt: float) -> void:
		clock += dt; tick += 1; shade(); _mesh(); lag = 0.0
		if fell < 0.0:
			_never_seen(); fell = 0.0; way = e.fall_dir; p0 = P.duplicate(); g0.clear(); loose = false; cut[0].on = false; cut[1].on = false
			for b in NB: g0.push_back(G[b].get_rotation_quaternion())
			over = clampf(struck.x * 1.2, -1.0, 1.0) * 0.5 + rng.randf_range(-0.3, 0.3)
		if fell > 2.0: return
		fell += dt; _springs(minf(dt, 0.05)); lit = clampf(1.15 - fell / 0.34, 0.0, 1.0) * (0.55 + 0.45 * absf(sin(fell * 71.0)) if fell > 0.1 else 1.0); out = 1.0 - smoothstep(0.12, 0.36, fell)
		_lie(fell, minf(dt, 0.05)); _drop_hilts(dt); _skin(dt, 0.0)

	## where he is t seconds into his fall
	func _lie(t: float, dt: float) -> void:
		var bk := way < 0.0; var T := 0.62 if bk else 0.74; var u := clampf(t / T, 0.0, 1.0); var dn := u * u * (1.6 - 0.6 * u); var end := clampf((t - T) / 0.3, 0.0, 1.0); var jar := 0.035 * sin(PI * end) * (1.0 - end)
		if u >= 1.0 and not thud:
			thud = true
			if fx != null and _away() < 40.0:
				for j in (3 if phone else 8): fx.dust(_world(Vector3(rng.randf_range(-0.4, 0.4), 0.05, way * rng.randf_range(0.0, 1.1))), Vector3(rng.randf_range(-0.9, 0.9), rng.randf_range(0.15, 0.6), rng.randf_range(-0.9, 0.9)), rng.randf_range(0.5, 0.9), 0.15, rng.randf_range(0.4, 0.7), Color(0.74, 0.77, 0.82, 0.22), rng.randf() * TAU)
		var h0 := p0[B_HIPS]; var kn := smoothstep(0.0, 0.42, t); var hp: Vector3; var lean := 0.0
		if bk: hp = Vector3(h0.x + over * 0.10 * dn, lerpf(h0.y, 0.150, dn) + jar, h0.z - 0.50 * smoothstep(0.0, 1.0, u)); lean = -1.50 * smoothstep(0.10, 1.0, u)
		else:   # first down on the knees
			hp = h0.lerp(Vector3(h0.x, 0.47, h0.z + 0.10), kn * kn); var v := smoothstep(0.36, 1.0, u); v = v * v; hp = hp.lerp(Vector3(h0.x + over * 0.12, 0.170, h0.z + 0.50), v); hp.y += jar; lean = 0.22 * kn + 1.27 * v
		var fin := Quaternion(Basis.from_euler(Vector3(lean, over * 0.35 * dn, over * (0.30 if bk else 0.22) * dn), EULER_ORDER_YXZ)); var tq := g0[B_HIPS].slerp(Quaternion.IDENTITY, dn); var hb := Basis(fin * tq); P[B_HIPS] = hp; G[B_HIPS] = hb
		var loc := func(b: int) -> Quaternion: return g0[PARENT[b]].inverse() * g0[b]
		var lp := smoothstep(0.0, 0.8, u); var arch := sin(PI * minf(u * 1.15, 1.0))
		_on(B_SPINE, Basis((loc.call(B_SPINE) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3((-0.10 if bk else 0.05) * arch - (0.0 if bk else 0.05), 0.0, over * 0.12))), lp)) * Basis(Vector3.RIGHT, -sx[S_BACK] * 0.6)); _on(B_CHEST, Basis((loc.call(B_CHEST) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3((0.20 if bk else -0.05) * arch - 0.02, over * 0.10, over * 0.12))), lp)))
		var hn := smoothstep(0.55, 1.0, u); var hr := signf(over + 0.001)
		_on(B_NECK, Basis((loc.call(B_NECK) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3(0.45 * arch - 0.10 * hn, hr * 0.25 * hn, 0.0) if bk else Vector3(0.30 * arch - 0.28 * hn, hr * 0.45 * hn, 0.0))), lp))); _on(B_HEAD, Basis((loc.call(B_HEAD) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3(0.45 * arch - 0.12 * hn + jar * 2.0, hr * 0.42 * hn, 0.0) if bk else Vector3(0.25 * arch - 0.18 * hn, hr * 0.75 * hn, 0.0))), lp)) * Basis(Vector3.RIGHT, sx[S_NOD] * 0.6))
		_on(B_CLAVL, Basis((loc.call(B_CLAVL) as Quaternion).slerp(Quaternion.IDENTITY, lp))); _on(B_CLAVR, Basis((loc.call(B_CLAVR) as Quaternion).slerp(Quaternion.IDENTITY, lp))); _on(B_UAL, Basis.IDENTITY); _on(B_UAR, Basis.IDENTITY)
		# the legs: the feet slide out from under him; or stay behind, the toes laid back
		var ank: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
		for i in 2:
			var ft: int = LIMBS[i + 2][2]; var toe := B_TOEL if i == 0 else B_TOER; var sg := 1.0 if i == 0 else -1.0; var bent := (i == 0) == (over > 0.0); var a := p0[ft]; var q := g0[ft]; var to: Vector3; var tq2: Quaternion; var w := smoothstep(0.30, 1.0, u)
			if bk: to = Vector3(hp.x + sg * (0.20 if bent else 0.15), 0.092, h0.z - 0.50 + (0.50 if bent else 0.73)); tq2 = Quaternion(Basis.from_euler(Vector3(0.0 if bent else -0.75, sg * 0.45, 0.0), EULER_ORDER_YXZ))
			else: to = Vector3(hp.x + sg * (0.19 if bent else 0.13), 0.105, h0.z + 0.50 - (0.70 if bent else 0.785)); tq2 = Quaternion(Basis.from_euler(Vector3(2.45, sg * 0.35, 0.0), EULER_ORDER_YXZ)); w = smoothstep(0.05, 0.85, u)
			ank[i] = a.lerp(to, w) + Vector3(0.0, 0.07 * sin(PI * w) * (1.0 if bk else 0.4), 0.0); G[ft] = Basis(q.slerp(tq2, w)); G[toe] = G[ft]; ank[i].y = maxf(ank[i].y, -ElderArt.lowest(G[ft], FOOT))
			var th: int = LIMBS[i + 2][0]; P[th] = P[B_HIPS] + G[B_HIPS] * _off[th]; var tf := G[ft]
			_limb(i + 2, ank[i], (Vector3(sg * (0.35 if bent else 0.12), 1.0, 0.5) if bk else Vector3(sg * 0.4, -0.35, 1.0)).lerp(Vector3(sg * 0.1, 0.0, 1.0), 1.0 - u), 0.055 if u > 0.3 else -9.0); G[ft] = tf; G[toe] = tf; P[toe] = P[ft] + tf * _off[toe]
			var hi := B_HIPL if i == 0 else B_HIPR; var kb := B_KNEEL if i == 0 else B_KNEER; var sh: int = LIMBS[i + 2][1]
			P[hi] = P[th]; G[hi] = Basis(G[B_HIPS].get_rotation_quaternion().slerp(G[th].get_rotation_quaternion(), 0.5)); P[kb] = P[sh]; G[kb] = Basis(G[th].get_rotation_quaternion().slerp(G[sh].get_rotation_quaternion(), 0.5))
		# the arms: thrown up as he goes, then down where they fall
		var al2 := smoothstep(0.0, 1.0, u); var sp := P[B_CHEST]
		for i in 2:
			var sg := 1.0 if i == 0 else -1.0; var hd: int = LIMBS[i][2]; var wide := (i == 0) == (over > 0.0); var sh := P[LIMBS[i][0]]; var to: Vector3; var f: Vector3; var p: Vector3; var H: Array = HAND_L if i == 0 else HAND_R
			if bk: to = Vector3(sh.x + sg * (0.44 if wide else 0.33), 0.060, sh.z + (-0.18 if wide else 0.34)); f = Vector3(sg * 0.8, 0.0, -0.5 if wide else 0.6); p = Vector3(0.1 * sg, 1.0, 0.1)
			else: to = Vector3(sh.x + sg * (0.20 if wide else 0.30), 0.080, sh.z + (0.42 if wide else -0.26)); f = Vector3(-0.25 * sg, 0.0, 0.95 if wide else -0.9); p = Vector3(0.1 * sg, -1.0, 0.1)
			var q1 := Quaternion(ElderArt.Rig._axes2(f, p) * ElderArt.Rig._axes2(H[0], H[1]).transposed())
			var rel := p0[hd] - p0[B_CHEST]; var fly := sp + G[B_CHEST] * (g0[B_CHEST].inverse() * rel); fly = fly.lerp(sh + Vector3(sg * 0.32, 0.25, 0.25), 0.7 * arch); fly.y = maxf(fly.y, 0.05)
			_limb(i, fly.lerp(to, al2 * al2), Vector3(sg * 0.6, -0.5, 0.0) if bk else Vector3(sg * 1.0, 0.3, -0.2), (0.112 if bk else 0.065) if u > 0.3 else -9.0); G[hd] = Basis((G[B_CHEST].get_rotation_quaternion() * g0[B_CHEST].inverse() * g0[hd]).slerp(q1, al2))
			var ax := (H[0] as Vector3).cross(H[1]).normalized(); var o := smoothstep(0.10, 0.30, t)   # (his hands come open)
			_on(B_F1L if i == 0 else B_F1R, Basis(ax, -o * (0.75 if bk else 0.95))); _on(B_F2L if i == 0 else B_F2R, Basis(ax, -o * (0.9 if bk else 1.2))); _on(B_THBL if i == 0 else B_THBR, Basis(ax, -0.5 * o))
		flat = smoothstep(0.45, 1.0, u); _sleeves(dt); _cloth(); shout = lerpf(shout, 0.45 * (1.0 - end), 0.2); _face_down(end)

	## his eyes close as he comes to rest
	func _face_down(k: float) -> void:
		_on(B_JAW, Basis(Vector3.RIGHT, 0.17 * shout + 0.07 * k - 0.022 if band() < 2 else 0.0)); _on(B_LIDS, Basis(Vector3.RIGHT, LIDS * k)); _on(B_BROW, Basis.IDENTITY); _on(B_EYEL, Basis.IDENTITY); _on(B_EYER, Basis.IDENTITY)

	## the hilts out of his hands: a little way through the air, turning, down on the ground, where they roll to a stop
	func _drop_hilts(dt: float) -> void:
		if fell < 0.14: return
		if not loose:
			loose = true
			for k in hilts.size(): hv[k] = Vector3((-1.0 if k == 0 else 1.0) * rng.randf_range(0.3, 1.1), rng.randf_range(0.6, 1.6), (0.4 if way < 0.0 else 1.3) * rng.randf_range(0.5, 1.2)); ha[k] = Vector3(rng.randf_range(-7, 7), rng.randf_range(-6, 6), rng.randf_range(-5, 5))
		for k in hilts.size():
			var T := hx[k]; var mid := T * Vector3(0.0, -0.035, 0.0); var y := T.basis.y; var low := INF
			if not down[k]:
				hv[k].y -= 9.8 * dt; mid += hv[k] * dt; var w := ha[k].length(); T.basis = (Basis(ha[k] / maxf(w, 0.001), w * dt) * T.basis).orthonormalized(); y = T.basis.y
				for q: float in ENDS: low = minf(low, mid.y + y.y * (q + 0.035) - 0.022)
				if low < 0.0:
					mid.y -= low
					if hv[k].y < -1.2: hv[k] = Vector3(hv[k].x * 0.6, -hv[k].y * 0.32, hv[k].z * 0.6); ha[k] = ha[k] * -0.5 + Vector3(y.z, 0.0, -y.x) * -3.0 * signf(y.y)
					else: down[k] = true
			else:   # (tipping down flat, rolling on a little)
				var fl := Vector3(y.x, 0.0, y.z); fl = fl.normalized() if fl.length_squared() > 0.001 else Vector3.BACK; var q := Quaternion(y, fl); var a := 2.0 * acos(clampf(q.w, -1.0, 1.0)); var ax := Vector3(q.x, q.y, q.z)
				if a > 0.001 and ax.length_squared() > 1e-9: T.basis = Basis(ax.normalized(), a * (1.0 - exp(-dt * 16.0))) * T.basis
				var v := Vector3(hv[k].x, 0.0, hv[k].z); var across := v - fl * v.dot(fl); mid += across * dt; hv[k] *= exp(-dt * 3.0); T.basis = (Basis(fl, across.dot(Vector3.UP.cross(fl)) * -dt / 0.022) * T.basis).orthonormalized(); y = T.basis.y
				for q2: float in ENDS: low = minf(low, mid.y + y.y * (q2 + 0.035) - 0.022)
				mid.y -= low
			T.origin = mid + T.basis.y * 0.035; hx[k] = T
