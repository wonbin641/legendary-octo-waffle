class_name WifeArt
extends WifeBones
## The giant's wife, "거인의 부인" (the owner's: the wise one who made the potions; her husband drank himself into a giant, lost
## himself to the strength of it and locked her in his potion store; made tiny she sits in the hero's ear and tells the way). She is
## the woman of the owner's eight pictures and three films (C-ㄹ-20): black hair in a high ponytail with bangs down to her brows, brown
## eyes, a black one-piece sports suit with pale seams, ribbed white socks, plain white sneakers, two silver bangles on her left
## wrist; a grown woman, a little over seven heads tall. Her body and face were fitted to the pictures, her colours taken from them with the light
## taken out (tools/wife), begun from MakeHuman's free body (CC0); her hair is drawn strand by strand.
## She has the giant's 77 bones (GiantBones' names, WifeBones' places) and is posed by the same words as he (GiantPose, GiantMoves);
## like him she is one skinned mesh whose bones go to the shader in a uniform, and how her flesh shifts about shoulders, hips, elbows
## and knees was worked out the same way (a body filled with soft matter, moved through thirty-six poses). Her face has sixteen
## shifts. Her hair hangs from fifty-six joints that swing (Rig.sway). She is built in the giant's size; `make` puts her in the world
## as big as asked.

const TALL_M := 1.5845   # (her height in metres, in her shoes; the model is K times as big)
static var _mesh: Array = []; static var _fine := false; static var _sh := {}; static var _body: GiantPose.Body; static var _strand := {}
static func meshes() -> Array:
	if _mesh.is_empty() or _fine != GiantArt.fine():
		_fine = GiantArt.fine(); _mesh = []
		for i in 3: _mesh.push_back(load("res://art/wife/wife_%s.res" % (str(i) if _fine else "s")))   # (the light one at any distance)
	return _mesh
static func body() -> GiantPose.Body:
	if _body == null:
		_body = GiantPose.Body.new(REST, HAND_L, HAND_R, CURL_L, CURL_R, GiantBones.BETWEEN); _body.along = ALONG; _body.flex = FLEX; _body.easy = EASY; _body.droop = 0.22; _body.back = 0.05; _body.fore = 0.20; _body.girth = Vector3(0.198, 0.165, 0.008) * K; _body.reach = REACH; _body.hip = (REST[GiantBones.B_THL] as Vector3) - (REST[0] as Vector3); _body.ball = BALL; _body.heel = HEEL; _body.gaze = [Vector3(-0.1, 0, 1).normalized(), Vector3(0.1, 0, 1).normalized()]; _body.jaw = 0.0
		for s in 2: var x := 1.0 if s == 0 else -1.0; _body.hang[s] = Vector3(x * 0.150, -0.966, 0.130).normalized() * (_body.lens[s * 2] + _body.lens[s * 2 + 1]) * 0.982; _body.elbow[s] = Vector3(x * 0.12, 0.0, -1.0)   # (her arms hang a little bent, the elbows back)
	return _body

# ---- how she is drawn ----
const VERTEX := """
uniform vec4 bones[231];       // each bone's move from where it lies at rest, three rows of a matrix each
uniform float looks[64];       // how much of each shift: eight of the face; eight for each shoulder and each hip; three for each elbow and each knee; eight more of the face; one for the cap of each shoulder, one for what lies behind each armpit
uniform ivec3 of_[11];         // where in the table each group's shifts begin, how many a point has, which is the first of `looks` (the table's own "of")
uniform sampler2D shifts : filter_nearest, repeat_disable;   // for each point that has any: the shift and the change of its lean, one after the other
varying vec3 still;            // where the point lies at rest
varying vec3 seat;             // where it is as the head has it (the eyes: how the lids shade them)
vec3 shift_at(int i) { return texelFetch(shifts, ivec2(i % 1024, i / 1024), 0).xyz; }
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0; vec3 n = NORMAL; vec3 t = TANGENT; vec4 v = vec4(VERTEX, 1.0); still = VERTEX; bool moved = false;
	for (int j = 0; j < 2; j++) {   // (CUSTOM2: its row in the table, of one group and of a second; UV2: which groups)
		float row = j == 0 ? CUSTOM2.x : CUSTOM2.y; if (row < -0.5) continue;
		ivec3 o = of_[int((j == 0 ? UV2.x : UV2.y) + 0.5)]; int at = o.x + int(row + 0.5) * o.y * 2; moved = true;
		for (int i = 0; i < o.y; i++) { float w = looks[o.z + i]; if (abs(w) > 0.0005) { v.xyz += shift_at(at + i * 2) * w; n += shift_at(at + i * 2 + 1) * w; } }
	}
	if (moved) { n = normalize(n); t = normalize(t - n * dot(n, t)); }
	ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1;
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	vec3 q = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); vec4 h0 = bones[15]; vec4 h1 = bones[16]; vec4 h2 = bones[17]; vec3 e = q - vec3(h0.w, h1.w, h2.w); seat = vec3(h0.x * e.x + h1.x * e.y + h2.x * e.z, h0.y * e.x + h1.y * e.y + h2.y * e.z, h0.z * e.x + h1.z * e.y + h2.z * e.z);
	if (IN_SHADOW_PASS) q -= normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n))) * 0.055;   // (what casts her shadow lies two millimetres in: it never shades the skin it is made of)
	VERTEX = q; NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n))); TANGENT = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t))); BINORMAL = cross(NORMAL, TANGENT) * bw;
	//MORE
}
"""
## (her skin is drawn as if it lay a millimetre further from the eye than it does: where it touches the edge of what she wears as an arm goes up, the cloth is before it)
const UNDER := "float arm = smoothstep(3.8, 4.9, abs(still.x)) * step(10.0, still.y); neck_ = vec3(under_jaw(still, n), arm * (1.0 - smoothstep(6.4, 8.0, abs(still.x)))); near_ = 1.0; if (!IN_SHADOW_PASS) { if (arm > 0.0) { float o = body_open(q, NORMAL); near_ = mix(1.0, o * (2.0 - o), arm); } near_ *= tail_open(q, NORMAL); } if (!IN_SHADOW_PASS) { mat3 m = mat3(MODELVIEW_MATRIX); VERTEX += normalize(VERTEX + (MODELVIEW_MATRIX[3].xyz * m) / dot(m[0], m[0])) * 0.0255; }"
## how much of what is about her an arm of hers sees past her own body: six rounds (her chest, her waist, her belly, her hips, her thighs: from where to where at rest, how thick, which bone) shut off so much each.
## At rest her arms stand off from her; hung down they lie along the black suit, and it is dark there: the pictures' arms are round by it. So her tail of hair does for her nape
const NEAR := """
varying float near_; varying vec3 neck_; uniform vec4 tail_[5];   // (her tail of hair, five places down it and how thick it is there: it shades her nape and her shoulders, wherever it swings)
const vec4 PART_A[6] = { vec4(-0.9, 30.6, 1.15, 2.37), vec4(-0.5, 27.0, 1.43, 2.12), vec4(-1.3, 22.9, 0.77, 2.55), vec4(-2.3, 20.1, 0.38, 2.30), vec4(2.44, 19.4, 0.51, 1.95), vec4(-2.44, 19.4, 0.51, 1.95) };
const vec4 PART_B[6] = { vec4(0.9, 30.6, 1.15, 2.0), vec4(0.5, 27.0, 1.43, 2.0), vec4(1.3, 22.9, 0.77, 0.0), vec4(2.3, 20.1, 0.38, 0.0), vec4(3.19, 12.8, 1.15, 26.0), vec4(-3.19, 12.8, 1.15, 50.0) };
"""
const LEFT_OPEN := """
float shut_off(vec3 a, vec3 b, float r, vec3 q, vec3 n) {   // (the share of the half round over a place that a ball shuts off: worked out by Inigo Quilez; of a rod, the ball in it that is nearest)
	b -= a; vec3 d = a + b * clamp(dot(q - a, b) / max(dot(b, b), 0.0001), 0.0, 1.0) - q; float l = max(length(d), 0.001); float h = max(l / r, 1.03); float c = clamp(dot(n, d) / l, -0.999, 0.999); float h2 = h * h; float k2 = 1.0 - h2 * c * c; float o = max(c, 0.0) / h2;
	if (k2 > 0.0) o = ((c * acos(clamp(-c * sqrt((h2 - 1.0) / (1.0 - c * c)), -1.0, 1.0)) - sqrt(k2 * (h2 - 1.0))) / h2 + atan(sqrt(k2 / (h2 - 1.0)))) / PI;
	return clamp(o, 0.0, 1.0);
}
float body_open(vec3 q, vec3 n) {
	float left = 1.0;
	for (int i = 0; i < 6; i++) { int k = int(PART_B[i].w + 0.5) * 3; vec4 p = vec4(PART_A[i].xyz, 1.0); vec4 e = vec4(PART_B[i].xyz, 1.0); left *= 1.0 - shut_off(vec3(dot(bones[k], p), dot(bones[k + 1], p), dot(bones[k + 2], p)), vec3(dot(bones[k], e), dot(bones[k + 1], e), dot(bones[k + 2], e)), PART_A[i].w, q, n); }
	return left;
}
vec2 under_jaw(vec3 s, vec3 n) { float d = s.y - 35.35 - 0.45 * min(abs(s.x), 2.0); return vec2(max(1.0 - smoothstep(-0.9, -0.1, d), (1.0 - smoothstep(-0.80, -0.45, n.y)) * (1.0 - smoothstep(0.0, 0.3, d))) * (1.0 - smoothstep(2.6, 3.6, abs(s.x))) * smoothstep(31.2, 32.2, s.y), 0.12 + 0.60 * smoothstep(0.0, 2.6, -d)); }   // (her neck, up to under her jaw; and how far below it)
float tail_open(vec3 q, vec3 n) { float left = 1.0; if (still.y > 27.0) for (int i = 0; i < 4; i++) if (tail_[i].w > 0.0) left *= 1.0 - shut_off(tail_[i].xyz, tail_[i + 1].xyz, tail_[i].w, q, n); return left; }
"""
## the folds of her armpits: with an arm down it lies against her, and a dark line runs up from the edge of the suit between the two, in front and behind
## (where it runs, how dark and how red it is: read off five of the owner's pictures, the middle between them)
const FOLDS := """
uniform vec4 folds_ = vec4(0.0);   // (her left armpit's, her right one's: how deep they lie; how high her left arm is up, her right one)
const vec4 FOLD[10] = { vec4(3.74, 30.80, 1.68, 1.0), vec4(3.66, 31.25, 1.80, 1.0), vec4(3.52, 31.70, 1.87, 0.95), vec4(3.37, 32.12, 1.92, 0.55), vec4(3.26, 32.52, 1.95, 0.0), vec4(3.46, 30.88, -0.24, 1.0), vec4(3.41, 31.10, -0.47, 1.0), vec4(3.46, 31.33, -0.63, 0.95), vec4(3.54, 31.55, -0.76, 0.6), vec4(3.66, 31.87, -0.90, 0.0) };
vec3 fold_dark(vec3 p) {
	float deep = p.x > 0.0 ? folds_.x : folds_.y; p.x = abs(p.x); if (deep < 0.01 || p.x < 2.6 || p.x > 5.0 || p.y < 29.7 || p.y > 33.1) return vec3(1.0);
	vec3 left = vec3(1.0);
	for (int c = 0; c < 2; c++) {
		float best = 9.0; float dark = 0.0; float arm = 0.0;   // (how far the line is, how dark it is there, on which side of it: her arm's, her body's)
		for (int i = c * 5; i < c * 5 + 4; i++) { vec3 a = FOLD[i].xyz; vec3 b = FOLD[i + 1].xyz - a; float t = clamp(dot(p - a, b) / dot(b, b), 0.0, 1.0); vec3 e = p - a - b * t; float d = length(e); if (d < best) { best = d; dark = mix(FOLD[i].w, FOLD[i + 1].w, t); arm = dot(e, vec3(0.94, 0.34, 0.0)); } }
		left *= 1.0 - deep * dark * vec3(0.84, 0.95, 0.98) * exp(-best / mix(vec3(0.075, 0.115, 0.135), vec3(0.155, 0.215, 0.250), smoothstep(-0.05, 0.05, arm)));
	}
	return left;
}
"""
## which thing it is, one for a whole face: told from between its points, in a sliver seen edge-on it ran on past them, and specks of the pale tape lay on the black suit
const KIND := "varying flat int kind_;\n"
## (her two bangles throw no shadow: so thin a bar's falls to pieces in the lamps' shadow maps, a row of dots on her wrist; their soft shade is in the skin's own picture)
const LIGHT_BARS := "kind_ = int(COLOR.g * 32.0 + 0.5); if (IN_SHADOW_PASS && int(COLOR.g * 32.0 + 0.5) == 16) VERTEX = vec3(0.0, 40.0, 0.0);"
## what is about her, for all that shines: from above, from the side, from below, and one bright thing (where, how bright)
const ROOM := """
uniform vec3 up_ = vec3(0.55, 0.50, 0.44); uniform vec3 side_ = vec3(0.20, 0.17, 0.15); uniform vec3 down_ = vec3(0.07, 0.055, 0.045);
uniform vec3 lamp_at = vec3(-0.45, 0.75, 0.50); uniform vec3 lamp_ = vec3(1.6, 1.25, 0.85);
vec3 sky(vec3 d, float rough) { return mix(mix(side_, down_, smoothstep(0.0, 0.7, -d.y)), up_, smoothstep(-0.05 - rough * 0.4, 0.65 + rough * 0.3, d.y)); }
vec3 about(vec3 d, float rough) {
	vec3 c = sky(d, rough); float k = max(dot(d, normalize(lamp_at)), 0.0); float e = mix(900.0, 14.0, sqrt(rough)); return c + lamp_ * (pow(k, e) * mix(3.2, 0.7, sqrt(rough)) + pow(k, 8.0) * 0.10);
}
bool lost(vec3 v) { float q = dot(v, v); return isnan(q) || isinf(q) || !(q > 0.01 && q < 100.0); }
bool wild(vec3 v) { float q = v.x + v.y + v.z; return isnan(q) || isinf(q) || q < 0.0 || q > 60.0; }   // (where a small thing is seen edge-on and a pixel has several samples, what lies between its points may be no number at all: black specks. Thrown away, one saw what is behind her there, light specks on her dark clothes: so something sane is drawn instead)
vec3 sane(vec3 n, vec3 v, vec3 to) { if (!lost(n)) return normalize(n); vec3 g = cross(dFdx(v), dFdy(v)); float l = length(g); if (!(l > 0.000000001) || isinf(l)) return to; g /= l; return dot(g, to) < 0.0 ? -g : g; }   // (how a place leans, or else its face, or else toward the eye; never longer than one: at an outline, told from beside the thing, it was, and what is about her shone there as a white speck, at the corners of her eyes, along her lips and her chin)
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
"""
## light on her skin: the red of it goes round the shape's own turn, the blue follows each pore; what grazes her catches the down on it
const LIGHT := """
uniform float soft_ = 0.12;        // how gently the light begins (the web's: more so)
void light() {
	float ln = dot(NORMAL, LIGHT); float lp = dot(plain_, LIGHT); { float lf = dot(flat_, LIGHT); float q = (lf - lp) * clamp(front_.x * 1.5, 0.0, 1.0) * mix(0.70, 0.0, smoothstep(0.35, 0.80, lf)); ln += q; lp += q; } { float q = 0.10 * front_.x * (1.0 - smoothstep(0.45, 0.80, lp)); ln -= q; lp -= q; } vec3 w = wet_.xyz * vec3(0.88, 1.14, 1.55); vec3 k = clamp((vec3(mix(ln, lp, 0.85), mix(ln, lp, 0.60), mix(ln, lp, 0.45)) + w) / (vec3(1.0) + w) / (vec3(1.0) + w * 0.5), 0.0, 1.0); float at = ATTENUATION; if (LIGHT_IS_DIRECTIONAL) at = mix(1.0, at, smoothstep(mix(0.02, -0.12, neck_.x) + 0.10 * neck_.z, mix(0.34, 0.08, neck_.x) + 0.50 * neck_.z, lp) * (1.0 - 0.85 * lift_) * (1.0 - mix(0.25, 0.70, smoothstep(0.26, 0.60, neck_.y)) * front_.z)); vec3 at3 = LIGHT_IS_DIRECTIONAL ? pow(vec3(at), vec3(1.0) - wet_.xyz * vec3(0.45, 0.15, 0.0)) : vec3(at);   // (and into the edges of what shades her; where the lamp only grazes her, along her jaw, her own cheek casts no edge on it; on her neck the shade of her chin lies whole; on her upper arms the folds of the armpit draw no edge: a wide lamp's shade is soft there, and nearly none on an arm that is lifted; the front of her neck lies half in the light again below the shade right under her chin: front_; and where a lamp comes at it from the side the lines there are drawn a third as deep: they were read under a broad soft lamp, and a hard one made pleats of them)
	DIFFUSE_LIGHT += pow(k, vec3(1.0) - wet_.xyz) * smoothstep(vec3(0.0), vec3(soft_), k) * at3 * mix(vec3(1.0), mix(vec3(1.05, 0.95, 0.89), vec3(0.965, 1.03, 1.045), smoothstep(0.10, 0.75, lp * at)), min(wet_.x * 4.0, 1.0)) * LIGHT_COLOR / PI;
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += (1.0 - at) * mix(smoothstep(-0.25, 0.45, lp), neck_.y * mix(1.0, mix(0.40, 1.15, smoothstep(-0.10, 0.75, lp)), front_.y), neck_.x * 0.85) * wet_.x * open_air * mix(vec3(1.45, 0.60, 0.38), vec3(1.10, 1.10, 0.78), front_.y) * LIGHT_COLOR / PI;   // (in what shades her a little red still comes through her: her skin is no grey stone there; down her neck evenly, whatever its small hollows face; in front paler than elsewhere, as the pictures and the films have it)
	float l = clamp(ln, 0.0, 1.0); vec3 h = normalize(VIEW + LIGHT); float nh = max(dot(NORMAL, h), 0.0); float vh = max(dot(VIEW, h), 0.0); float nv = max(dot(NORMAL, VIEW), 0.06);
	float a = ROUGHNESS * ROUGHNESS; float a2 = a * a; float q1 = nh * nh * (a2 - 1.0) + 1.0; float g1 = a2 / (PI * q1 * q1); float b = min(a * 2.6, 1.0); float b2 = b * b; float q2 = nh * nh * (b2 - 1.0) + 1.0; float g2 = b2 / (PI * q2 * q2);
	float u = clamp(1.0 - vh, 0.0, 1.0); float f = wet_.w + (1.0 - wet_.w) * u * u * u * u * u * (1.0 - 0.85 * neck_.x * (1.0 - smoothstep(0.25, 0.60, neck_.y))); float c = (a + 1.0) * 0.5; c = c * c * 0.5; float vis = 0.25 / ((nv * (1.0 - c) + c) * (l * (1.0 - c) + c));
	SPECULAR_LIGHT += min((g1 * 0.50 + g2 * 0.50) * vis * f * l * at * mix(hollow_, 1.0, smoothstep(0.10, 0.50, nv)) * LIGHT_COLOR * 1.5, vec3(1.6));   // (no glint brighter than white needs: a lens out of focus makes a blot of whatever is, and she stands a centimetre tall before one)
}
"""
const SKIN := """
shader_type spatial;
render_mode cull_disabled, fog_disabled;
%s
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // her colours
uniform sampler2D aux_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // the head's: how wet (the lips), the dark of the lids, the eyes' inner corners; the rest: how much it gleams, blood, nails
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the surface leans
uniform sampler2D pore_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // the pores: their lean (r, g), and a little colour (b)
// the lines of her neck, read off two of the owner's pictures and three moments of the first film: the two tendons that run down to the pit of her throat (they stand out more with her arms up), the pit, and her collar bones; how high each stands, in the game's units
float neck_lines(vec3 s, float strain) {
	float a = abs(s.x); float u = s.y - 33.30; float d = (a - 0.34 - 0.30 * u - 0.07 * u * u) / 0.20; float front = smoothstep(0.25, 0.75, s.z); float up = smoothstep(-0.10, 0.22, u) * (1.0 - smoothstep(1.05, 1.75, u)); float h = 0.046 * strain * (exp(-d * d) - 0.35 * exp(-(d + 1.7) * (d + 1.7))) * up * front;
	h -= 0.045 * strain * exp(-(s.x * s.x) / 0.055 - (s.y - 33.27) * (s.y - 33.27) / 0.045) * front;
	float c = s.y - 33.40 - 0.17 * smoothstep(0.4, 1.4, a); float along = smoothstep(0.30, 0.55, a) * (1.0 - smoothstep(1.7, 2.7, a)); h += 0.030 * (exp(-(c + 0.13) * (c + 0.13) / 0.018) - 0.8 * exp(-(c - 0.10) * (c - 0.10) / 0.020)) * along; return h; }
// the soft red line along the upper edge of her collar bones
float bone_line(vec3 s) { float a = abs(s.x); float c = (s.y - 33.44 - 0.17 * smoothstep(0.4, 1.4, a)) / 0.075; return exp(-c * c) * smoothstep(0.28, 0.50, a) * (1.0 - smoothstep(1.5, 2.4, a)); }
const vec3 MOUTH = vec3(0.0, 35.828, 3.473);   // (the middle of her mouth, where her lips meet)
uniform vec3 tone = vec3(0.895, 1.11, 1.20); uniform vec3 dusk_ = vec3(0.97, 0.75, 0.66);   // (her colour where the lamp does not reach: warmer, as light comes through flesh)
varying vec4 wet_; varying float hollow_; varying vec3 plain_; varying vec3 flat_; varying float open_air; varying float lift_; varying vec3 front_;
%s
void fragment() {
	NORMAL = sane(NORMAL, VERTEX, VIEW); if (lost(TANGENT) || lost(BINORMAL)) { TANGENT = normalize(cross(NORMAL, vec3(0.31, 0.2, 0.93))); BINORMAL = cross(NORMAL, TANGENT); }
	open_air = clamp(near_, 0.0, 1.0); if (!FRONT_FACING) NORMAL = -NORMAL;   // (in the fold of an armpit a face or two lies turned over: skin all the same, not a slit one sees through)
	{ float away = dot(NORMAL, VIEW); if (away < 0.0) NORMAL = normalize(NORMAL - VIEW * (away - 0.02)); }   // (and what leans away from the eye at her outline leans no further than the outline: a dot of her far side, lit from behind, sparkled there)
	float deep_ = 0.0; float open_ = clamp((looks[1] + looks[2] + looks[6] + looks[56]) * 4.0, 0.0, 1.0); float dry_ = 1.0; bool in_ = COLOR.g > 0.0156; float ao = clamp(COLOR.r, 0.0, 1.0); vec3 base = lin(texture(skin_tex, UV).rgb) * tone; vec3 x = texture(aux_tex, UV).rgb; vec2 s = vec2(0.0); ao *= open_air; float roots = clamp(COLOR.b, 0.0, 1.0); float nv0 = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
#ifdef FACE
	lift_ = 0.85 * max(looks[60], looks[61]) * (1.0 - smoothstep(37.35, 37.95, still.y)); const float pale_ = 0.0; const float strain_ = 1.0;   // (her arms up, a hand before the lamp leaves hardly a shade on her cheeks: a broad lamp goes round it. Her fringe's on her brow stays)
	float shut_ = COLOR.a < 0.998 && UV.y < 0.64 ? clamp(looks[4] + (still.x > 0.0 ? looks[59] : 0.0), 0.0, 1.0) : 0.0;
	if (shut_ > 0.01) {   // (a lid that comes down is drawn out of a narrow fold: the dark painted along its edge stays as broad as it is, bare skin comes after it. COLOR.a: how far from the edge, two centimetres to one, 0.5 the edge)
		float dn = (COLOR.a - 0.5) * 20.0 * (0.25 + 0.75 * shut_); float m = smoothstep(0.02, 0.30, shut_); float k = m * smoothstep(0.02, 0.30, x.g) * step(0.5, COLOR.a) * (1.0 - smoothstep(8.0, 9.8, (COLOR.a - 0.5) * 20.0)); { float w = abs(still.x); k *= 1.0 - max(smoothstep(1.11, 1.215, w), smoothstep(1.06, 1.19, w) * (1.0 - smoothstep(0.6, 3.2, dn))); }   // (the tail her liner runs out in stays where it is)
		base = mix(base, lin(textureLod(skin_tex, UV - vec2(0.0, 0.0176), 3.0).rgb) * tone * mix(vec3(1.0), vec3(0.86, 0.76, 0.73), smoothstep(0.0, 0.55, k)), k); ao = mix(ao, 1.0, k * 0.70); x.g *= 1.0 - k;
		float line = m * (1.0 - smoothstep(0.7, 1.7, dn)); base = mix(base, vec3(0.0135, 0.0100, 0.0088), line); x.g = max(x.g, line); }
	float lip = in_ ? 0.0 : x.r; dry_ = 1.0 - 0.9 * x.g; float gleam = mix(0.36, 0.60, lip) * (1.0 - x.g); gleam = mix(gleam, 0.104, neck_.x * (1.0 - lip)); float smooth_ = clamp(lip + x.g + x.b, 0.0, 1.0); vec2 q = UV * vec2(31.0, 15.5); float blood = 0.35;   // (under her jaw no smoother than her neck, and no lamp from behind glares along it: seen from below, her face ended in a pale band there)
	{ vec2 m = UV * vec2(4096.0, 2048.0); float c = texture(pore_tex, m * vec2(0.0125, 0.0012)).b * 0.6 + texture(pore_tex, m * vec2(0.031, 0.0021) + 0.3).b * 0.4; s.x += (c - 0.5) * 0.055 * lip * clamp(1.3 - length(fwidth(m)) * 0.35, 0.0, 1.0); base *= 1.0 - 0.045 * lip * smoothstep(0.42, 0.62, c); }   // (the fine creases across her lips)
#else
	{ float a = abs(still.x); lift_ = smoothstep(2.9, 3.7, a) * step(a > 5.2 ? 10.0 : 28.5, still.y) * (1.0 - (still.x > 0.0 ? folds_.x : folds_.y)); } float pale_ = lift_ * (still.x > 0.0 ? folds_.z : folds_.w); float strain_ = 1.0 + 0.8 * max(folds_.z, folds_.w); base *= mix(vec3(1.0), vec3(0.960, 0.975, 0.935), pale_);   // (an arm that leaves her side: what shades it draws no edge on it; and the higher it goes the paler and yellower it is, as the films have it: no red of her own shade in it any more)
	float gleam = x.r * mix(0.25, 1.0, x.b); float smooth_ = x.b; float blood = 0.25 + 0.6 * x.g; roots = 0.0; ao *= 1.0 - 0.50 * exp(-COLOR.b * 25.0 / 2.6); vec2 q = UV * vec2(54.0, 44.0); s += (texture(bump_tex, UV).rg * 2.0 - 1.0) * 0.5; { vec3 dark = fold_dark(still); base *= dark; ao *= mix(1.0, dark.g, 0.25); ao = mix(ao, 1.0, 0.5 * lift_); }
	lift_ = max(lift_, 0.85 * max(folds_.z, folds_.w) * (1.0 - smoothstep(32.7, 33.4, still.y)) * (1.0 - smoothstep(2.6, 3.4, abs(still.x))) * smoothstep(29.0, 29.6, still.y));   // (nor on her below the collar bones)
#endif
	float near = clamp(1.25 - length(fwidth(q)) * 2.0, 0.0, 1.0); vec3 p = texture(pore_tex, q).rgb; vec3 p2 = texture(pore_tex, q * 0.31 + 0.37).rgb; s += ((p.rg - 0.5) * 0.16 * near + (p2.rg - 0.5) * 0.02) * (1.0 - smooth_); base *= mix(vec3(1.0), vec3(0.93, 0.90, 0.89) + vec3(0.14, 0.20, 0.22) * mix(0.5, p.b, near), 0.55 * (1.0 - smooth_)); base *= 1.0 + (p2.b - 0.5) * vec3(0.02, 0.035, 0.04) * (1.0 - smooth_);
#ifdef FACE
	if (UV.y > 0.64) { float slit = x.b * (in_ ? 0.0 : 1.0) * (1.0 - open_ * 0.8); float soft_line = textureLod(aux_tex, UV, 3.6).b * (in_ ? 0.0 : 1.0) * (1.0 - open_ * 0.8); base *= mix(vec3(1.0), vec3(0.62, 0.40, 0.39), smoothstep(0.02, 0.55, soft_line) * (1.0 - slit)); base *= mix(vec3(1.0), vec3(0.48, 0.21, 0.17), slit); ao = mix(ao, 1.0, lip * 0.45) * (1.0 - 0.45 * slit); deep_ = slit; gleam *= 1.0 - slit; dry_ *= 1.0 - slit; } else gleam *= 1.0 - 0.7 * x.b;   // (the line where her lips shut)
#endif
	if (in_) { base = mix(vec3(0.150, 0.034, 0.029), vec3(0.26, 0.060, 0.050), open_); gleam = mix(0.10, 0.70, open_); ao *= mix(0.62, 0.5, open_); blood = 0.0; }   // (shut, no light comes in between her lips)
	float glad_ = 0.0; float dim_ = 0.0; float far_ = abs(still.x) / 0.0255;   // (how much she smiles; how dark it is where no light comes in; how far from the middle of her mouth, millimetres)
#ifdef FACE
	if (in_ || (UV.y > 0.64 && x.r > 0.01)) {   // (as the films show it: her upper lip, drawn thin, less red, where her teeth show light at its upper border and dark along the line; the lower one a little darker; toward the corners the red ends before the mouth does, and what stands open there is nearly black, and so is the dark behind her lip when she laughs out)
		glad_ = clamp(looks[3] * 0.9 + looks[6] * 0.4, 0.0, 1.0); float bare_ = clamp(looks[6] * 1.5, 0.0, 1.0); float up_t = (still.y - MOUTH.y) / 0.0255 - 0.074 * far_; float over_ = smoothstep(-0.8, 0.8, up_t); float end_ = glad_ * smoothstep(12.5, 16.5, far_);
		if (in_) { float laugh_ = glad_ * smoothstep(0.25, 0.60, looks[1]); dim_ = max(end_, clamp(glad_ * 1.3, 0.0, 1.0) * open_ * smoothstep(mix(2.0, -1.5, clamp(looks[1] * 2.0, 0.0, 1.0)) - 2.5 * laugh_, mix(7.0, 1.5, clamp(looks[1] * 2.0, 0.0, 1.0)) - 2.0 * laugh_, (MOUTH.z - still.z) / 0.0255 - 0.020 * far_ * far_)); base = mix(base, vec3(0.018, 0.0042, 0.0022), dim_); gleam *= 1.0 - dim_; }
		else { base *= mix(vec3(1.0), mix(mix(vec3(1.0), vec3(1.05, 1.18, 1.18), over_), mix(mix(vec3(0.76, 0.78, 0.82), vec3(0.95, 0.90, 0.97), smoothstep(3.0, 9.0, -up_t)), vec3(0.76, 1.06, 1.06), over_), bare_), lip * glad_ * (1.0 - deep_)); base = mix(base, vec3(0.47, 0.285, 0.217), 0.85 * lip * (1.0 - deep_) * glad_ * smoothstep(mix(10.5, 13.0, over_), mix(15.5, 17.5, over_), far_)); base *= mix(vec3(1.0), vec3(0.24, 0.15, 0.11), x.b * end_); float roll_ = lip * glad_ * bare_ * over_ * (1.0 - deep_) * (1.0 - smoothstep(8.0, 15.0, far_)); base = mix(base, vec3(0.47, 0.275, 0.224), 0.85 * roll_ * smoothstep(0.8, 6.8, up_t)); base *= mix(1.0, 0.66, roll_ * (1.0 - smoothstep(0.5, 3.0, up_t))); base *= mix(vec3(1.0), vec3(0.72, 0.60, 0.62), lip * glad_ * (1.0 - deep_) * (1.0 - over_) * smoothstep(0.25, 0.60, looks[1])); base *= mix(vec3(1.0), vec3(0.74, 1.05, 1.45), x.b * open_ * (1.0 - glad_) * (1.0 - over_)); }
	}
#endif
	{ float k = roots * 0.97; base = pow(max(base, vec3(0.0001)), vec3(1.0 - k)) * pow(vec3(0.0160, 0.0083, 0.0058), vec3(k)); }   // (as ink lies on skin: red brown on the way to black)
	gleam *= 1.0 - roots;
	front_ = smoothstep(-0.9, 0.1, still.z) * clamp(neck_.x, 0.0, 1.0) * vec3(1.0, mix(0.25, 1.0, smoothstep(-1.1, -0.1, still.x)), smoothstep(-1.0, -0.1, still.x)); if (!(front_.x >= 0.0 && front_.y >= 0.0 && front_.z >= 0.0)) front_ = vec3(0.0);   // (the front of her neck; the same, less on her right, where the lamp hardly comes; the same, not there. Beside her outline what lies between her points may lie outside them, or be no number at all)
	flat_ = NORMAL; { float near_enough = clamp(1.5 - length(fwidth(still)) * 6.0, 0.0, 1.0); float h = front_.x > 0.01 ? neck_lines(still, strain_) * (front_.x - 0.01) * near_enough : 0.0; float big_ = max(length(MODEL_MATRIX[1].xyz), 1e-6); vec3 px = dFdx(VERTEX) / big_; vec3 py = dFdy(VERTEX) / big_; vec3 r1 = cross(py, NORMAL); vec3 r2 = cross(NORMAL, px); float det = dot(px, r1); vec3 g = (dFdx(h) * r1 + dFdy(h) * r2) * sign(det) / max(abs(det), 1e-7); float steep = length(g); if (steep > 0.0 && steep < 1e6) NORMAL = normalize(NORMAL - g * min(1.0, 0.7 / steep) * smoothstep(0.06, 0.30, nv0)); }   // (it leans as its lines rise and fall, as much whatever size she stands at: told in her own units, for in the films she is a twenty-fifth of what she is here, and each line was a cliff there; not at her outline, where two dots side by side lie on different sides of her)
	if (front_.x > 0.0) base *= mix(vec3(1.0), vec3(0.91, 0.79, 0.74), bone_line(still) * front_.x) * mix(vec3(1.0), vec3(1.03, 1.07, 1.07), front_.y);   // (and is a little paler than the rest of her)
	plain_ = NORMAL; float z = sqrt(max(1.0 - dot(s, s), 0.02)); vec3 n = normalize(TANGENT * s.x + BINORMAL * s.y + NORMAL * z); NORMAL = n; float nv = clamp(dot(n, VIEW), 0.0, 1.0);
	base *= mix(vec3(1.0), mix(mix(vec3(0.90, 0.72, 0.65), vec3(0.92, 0.85, 0.81), front_.y), vec3(0.88, 0.82, 0.79), pale_), (1.0 - ao) * 0.7 * (1.0 - roots)); ROUGHNESS = mix(0.60, 0.30, gleam); AO = mix(0.30, 1.0, ao) * mix(0.3, 1.0, open_air); AO_LIGHT_AFFECT = 0.85 - 0.50 * open_air; SPECULAR = 0.42; hollow_ = smoothstep(0.25, 0.85, ao); wet_ = vec4(mix(mix(vec3(0.25, 0.14, 0.09), vec3(0.195, 0.150, 0.112), pale_), vec3(0.02), roots), 0.028 * mix(0.15, 1.0, dry_) * (1.0 - 0.75 * roots));
	vec3 out_ = (INV_VIEW_MATRIX * vec4(plain_, 0.0)).xyz; float dusk = max(0.45 - 0.45 * smoothstep(-0.20, 0.58, dot(out_, normalize(lamp_at))), 0.7 * smoothstep(0.80, 0.25, ao)); base *= mix(vec3(1.0), mix(mix(dusk_, vec3(0.98, 0.87, 0.79), front_.y), vec3(0.98, 0.835, 0.76), pale_), clamp(dusk, 0.0, 1.0) * (1.0 - roots) * dry_); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; float f = 0.028 + 0.10 * pow(1.0 - nv, 5.0) * ao;
	BACKLIGHT = base * vec3(0.40, 0.085, 0.040) * smoothstep(0.55, 0.95, ao) * blood * (1.0 - roots); 
#ifdef FACE
	vec3 shine = about(r, ROUGHNESS * 0.9); vec3 through = about(out_, 1.0);
#else
	vec3 shine = sky(r, 1.0); vec3 through = sky(out_, 1.0);   // (no streak of lamplight runs down her arms: that is for what is round every way, as her face is)
#endif
	vec3 em = shine * f * hollow_ * 0.60 * (1.0 - roots) * mix(0.30, 1.0, smoothstep(-0.75, 0.0, out_.y)) * dry_ + base * vec3(0.095, 0.028, 0.014) * through * ao + base * through * pow(1.0 - nv0, 3.0) * 0.10 * ao * ao + vec3(0.066, 0.0062, 0.0036) * deep_ * about(out_, 1.0);   // (deep_: the red that comes through her lips where they shut on each other)
	em += base * mix(mix(vec3(0.25, 0.10, 0.065), vec3(0.34, 0.205, 0.135), front_.y), vec3(0.36, 0.22, 0.17), smoothstep(34.8, 35.5, still.y)) * about(vec3(0.0, 1.0, 0.0), 1.0) * smoothstep(0.10, 0.80, -out_.y) * smoothstep(32.6, 33.8, still.y) * (1.0 - smoothstep(35.7, 36.3, still.y)) * mix(0.4, 1.0, ao) * (1.0 - roots);   // (her shoulders throw light back up under her chin: warm, as her skin is)
	if (in_) { em += base * about(out_, 1.0) * 0.18 * open_; base *= mix(1.0, 0.55, open_); em *= 1.0 - 0.9 * dim_; }   // (open, the light that comes in goes round in there: the shade of her teeth is no black hole)
	ALBEDO = albedo_of(base); EMISSION = albedo_of(em * open_air); if (wild(ALBEDO)) ALBEDO = albedo_of(vec3(0.42, 0.26, 0.18)); if (wild(EMISSION)) EMISSION = vec3(0.0);
}
""" + LIGHT
## her eyes (the iris lies behind the clear front of them), her teeth, gums, tongue
const PARTS := """
shader_type spatial;
render_mode cull_back, fog_disabled;
%s
uniform sampler2D eye_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 lids_ = vec4(0.0);    // how far each eye is shut (left, right), how wide open, how far the lower lids are up in a smile
varying vec4 wet_; varying float hollow_; varying vec3 plain_; varying vec3 flat_; varying float open_air; varying float lift_; varying vec3 front_; varying vec3 neck_;
const vec3 EYE = vec3(0.80427, 37.46987, 2.93273); const float RB = 0.354748;   // (where the left one is, how big)
%s
void fragment() {
	NORMAL = sane(NORMAL, VERTEX, VIEW); if (lost(TANGENT) || lost(BINORMAL)) { TANGENT = normalize(cross(NORMAL, vec3(0.31, 0.2, 0.93))); BINORMAL = cross(NORMAL, TANGENT); }
	int kind = kind_; vec4 own = clamp(COLOR, 0.0, 1.0); plain_ = NORMAL; flat_ = NORMAL; vec3 base = vec3(own.a); hollow_ = 1.0; open_air = 1.0; lift_ = 0.0; front_ = vec3(0.0); neck_ = vec3(0.0); wet_ = vec4(0.22, 0.09, 0.06, 0.04); ROUGHNESS = 0.24; SPECULAR = 0.5; vec3 em = vec3(0.0); float ao = clamp(COLOR.r, 0.0, 1.0); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz; float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float smiles_ = clamp((looks[3] + looks[6]) * 1.3, 0.0, 1.0); float lit_ = mix(0.05, 1.0, smoothstep(0.10 * (1.0 - smiles_), mix(0.48, 0.20, smiles_), looks[1] + looks[2] + looks[6] + looks[56])); float far_ = abs(seat.x) / 0.0255; float bright_ = 1.0;   // (lit_: shut, no light comes in between her lips, and as she speaks but little while they are not a millimetre apart: there her teeth were a row of white dots; far_: how far from her middle, millimetres)
	if (kind == 3) { float to = dot(normalize(lamp_at), normalize((MODEL_MATRIX * vec4(bones[15].x, bones[16].x, bones[17].x, 0.0)).xyz)); float laugh_ = smoothstep(0.25, 0.60, looks[1]) * clamp((looks[3] + looks[6]) * 1.3, 0.0, 1.0); bright_ = mix(1.0, 0.14, smoothstep(5.0, mix(29.0, 20.0, laugh_), abs(seat.x / 0.0255 - clamp(to * 10.0, -5.0, 5.0) * (1.0 - laugh_)))) * mix(0.02, 1.0, 1.0 - smoothstep(17.5, 21.5, far_)) * mix(1.0, 0.56, laugh_); }   // (her row of teeth: brightest a little toward the lamp, less and less to the sides, and behind the corners of her mouth in the dark; with her mouth wide open they lie deeper in its shade)
	if (kind == 2) {   // an eye
		vec2 d = (clamp(UV, 0.0, 1.0) - 0.5) * 2.08; float l0 = length(d); float ir0 = 1.0 - smoothstep(0.58, 0.70, l0); vec3 tv = vec3(dot(VIEW, TANGENT), dot(VIEW, BINORMAL), max(nv, 0.25)); vec2 m = d - tv.xy / tv.z * 0.17 * ir0 * (1.0 - l0 * l0 * 1.8);   // (the iris lies a little behind the clear front)
		const float IR = 0.575; float k = length(m) / IR; float kp = k; vec2 at = m * (k > 0.001 ? kp / k : 1.0) * mix(0.545 / IR, 1.0, smoothstep(1.08, 1.35, k)); base = lin(texture(eye_tex, at / 2.08 + 0.5).rgb); float ir = 1.0 - smoothstep(1.015, 1.06, k); base *= mix(vec3(0.82, 0.69, 0.63), mix(vec3(0.31, 0.185, 0.110), vec3(0.50, 0.405, 0.350), smoothstep(0.34, 0.86, k)), ir);
		// the lids' shade, told where the lids are now
		float sd = COLOR.b > 0.5 ? 1.0 : -1.0; float shut = COLOR.b > 0.5 ? lids_.x : lids_.y; vec2 e = vec2(seat.x * sd - EYE.x, seat.y - EYE.y) / 25.5; float a = e.x * 100.0; float up = (((-0.302 * a + 0.491) * a - 3.168) * a + 1.182) * a + 3.900; float lo = (((0.208 * a + 0.225) * a + 0.897) * a - 0.584) * a - 6.904; up += lids_.z * 1.2 - lids_.w * 0.35; lo += lids_.w * 1.9 * clamp(1.0 - (a - 0.15) * (a - 0.15) / 1.9, 0.0, 1.0); up = mix(up, lo, clamp(shut, 0.0, 1.0)); float y = e.y * 1000.0;
		float shade = mix(0.24, 1.0, smoothstep(0.0, 5.4, up - y)) * mix(0.66, 1.0, smoothstep(-0.2, 1.8, y - lo)) * mix(a > 0.2 ? 0.62 : 0.84, 1.0, smoothstep(12.5, 6.0, abs(a * 10.0 - 2.0))); base = mix(base, vec3(0.42, 0.215, 0.165), smoothstep(-0.70, -1.12, a) * (1.0 - ir)); base *= mix(vec3(1.0), vec3(0.92, 0.70, 0.60), 1.0 - shade) * max(shade, mix(0.30, 0.62, smoothstep(-0.55, -1.0, a)));   // (the little red corner by her nose)
		base *= 1.0 + 0.55 * ir * smoothstep(-0.10, 0.42, m.y) * smoothstep(0.42, 0.66, k); base *= 1.0 - 0.66 * ir * smoothstep(0.24, -0.34, m.y);   // (the light that falls in from above lights the iris on its far side)
		ROUGHNESS = 0.05; ao = 1.0; wet_ = vec4(0.10, 0.05, 0.04, 0.0); vec3 rv = reflect(-VIEW, NORMAL); vec3 lq = normalize(vec3(0.33, 0.30, 0.88)); vec3 lx = normalize(vec3(0.90, -0.42, -0.106)); float g = 1.0 - smoothstep(0.10, 1.35, length(vec2(dot(rv - lq, lx) / 0.27, dot(rv - lq, cross(lq, lx)) / 0.18)) + step(dot(rv, lq), 0.0)); vec3 li = (up_ + side_) * 0.5 + lamp_ * 0.5;
		em = min(about(r, 0.25), vec3(1.5)) * (0.007 + 0.25 * pow(1.0 - nv, 5.0)) * smoothstep(0.15, 0.7, shade) + li * g * 0.82 * smoothstep(0.20, 0.42, shade);
		float wet = smoothstep(0.9, 0.2, abs(y - lo - 0.45)) * step(shut, 0.6); em += about(r, 0.10) * 0.06 * wet; base = mix(base, base * vec3(0.95, 0.80, 0.76), wet * 0.6);   // (what stands along the lower lid)
	} else if (kind == 3) { float g = own.b; ao = mix(ao, 0.90, 0.80); base = lin(vec3(own.a, own.a * g, own.a * g * g * 0.98)); base = mix(vec3(dot(base, vec3(0.3, 0.6, 0.1))), base, 0.70) * vec3(0.67, 0.625, 0.565); base *= bright_ * vec3(1.0, pow(bright_, 0.35), pow(bright_, 0.5)) * mix(0.66, 1.0, smoothstep(35.62, 35.76, seat.y)) * mix(1.0, 0.55, smoothstep(35.80, 36.04, seat.y)); wet_ = vec4(0.30, 0.22, 0.16, 0.040 * bright_); ROUGHNESS = 0.20; base += vec3(0.014, 0.0040, 0.0021) * (1.0 - smoothstep(0.0, 0.25, bright_)); em = base * vec3(1.05, 1.0, 0.94) * dot(mix(side_, up_, 0.35), vec3(0.33)) * 1.25 * ao + about(r, 0.15) * 0.05 * ao * bright_; base *= lit_; em *= lit_;   // (a tooth; lit a little of itself: left to the light that comes in between her lips it was as grey as a stone)
	} else if (kind == 18) { base = mix(vec3(0.225, 0.130, 0.103), vec3(0.450, 0.235, 0.180), own.a); ROUGHNESS = 0.45; wet_ = vec4(0.30, 0.12, 0.08, 0.020); ao = 0.62;   // (the flesh in the corners of her eyes)
	} else { float g = own.b; base = lin(vec3(own.a, own.a * g, own.a * g)); base *= vec3(1.35, 0.80, 0.78) * (kind == 5 ? 0.35 : 0.7) * mix(0.05, 1.0, 1.0 - smoothstep(14.0, 20.0, far_)); ROUGHNESS = 0.55; ao *= 0.6; wet_.w = 0.006; em = base * dot(mix(side_, up_, 0.3), vec3(0.33)) * (0.28 * ao + 0.16); base *= lit_ * 0.50; em *= lit_ * 0.62; }   // (gums, palate, tongue: a little of the light goes round in there)
	ALBEDO = albedo_of(base); EMISSION = albedo_of(em); AO = ao; AO_LIGHT_AFFECT = 0.35; if (wild(ALBEDO)) ALBEDO = albedo_of(vec3(0.20, 0.11, 0.08)); if (wild(EMISSION)) EMISSION = vec3(0.0);
}
""" + LIGHT
## her lashes, each a thin tapering thread. None is drawn thinner than a dot of the screen, but as faint as it then is (`thin_`): drawn whole, those under her eyes were a scatter of black dots
const LASH := """
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
varying float thin_;
%s
%s
void fragment() { ALBEDO = albedo_of(mix(vec3(0.060, 0.030, 0.022), vec3(0.0125, 0.0070, 0.0050), UV.y) * (0.35 + dot(up_ + side_, vec3(0.4)))); ALPHA = 1.0 - sqrt(clamp(1.0 - thin_, 0.0, 1.0)); }   // (nothing is taken from between their points: thinner than a dot of the screen, what lies there may be no number at all, and they sparkled white)
"""
## (`open` is made for her laugh, where her upper lip hangs far over her teeth: as she speaks, and does not smile, it is lifted off them, or only specks of them would show under it)
const SPEAK := "{ float s_ = clamp(looks[1], 0.0, 1.0) * (1.0 - clamp((looks[3] + looks[6]) * 1.3, 0.0, 1.0)); if (s_ > 0.002) { vec3 m = (still - vec3(0.0, 35.828, 3.473)) / 0.0255; float x = abs(m.x); float t = m.y - 0.074 * x; s_ *= 3.1 * (1.0 - smoothstep(9.0, 21.5, x)) * smoothstep(-0.45, 0.05, t) * (1.0 - smoothstep(0.0, mix(7.9, 0.8, smoothstep(6.0, 21.5, x)), t)) * (1.0 - smoothstep(10.0, 30.0, -m.z)); VERTEX += vec3(r0.y, r1.y, r2.y) * s_ * 0.0255; } }"
## (her teeth stand 8.5 mm behind the edge of her lip: seen from above, as she speaks with her head bowed, that edge hides all of them but the tips, and these were a row of white dashes; so they go down as far as the eye looks down on them, and show as much as from before her. Not as she smiles: then her lip is clear of them)
const TOOTH := "kind_ = int(COLOR.g * 32.0 + 0.5); if (kind_ >= 3 && kind_ <= 5 && !IN_SHADOW_PASS) { mat3 m_ = mat3(MODELVIEW_MATRIX); vec3 hi_ = vec3(r0.y, r1.y, r2.y); vec3 to_ = -(VERTEX + (MODELVIEW_MATRIX[3].xyz * m_) / dot(m_[0], m_[0])); float y_ = dot(to_, hi_); VERTEX -= hi_ * (1.0 - clamp((looks[3] + looks[6]) * 1.3, 0.0, 1.0)) * 0.217 * clamp(y_ / max(length(to_ - hi_ * y_), 0.001), 0.0, 0.4); } if (kind_ == 3) { vec3 a = normalize(vec3(still.x, 0.0, still.z - 2.67)); NORMAL = normalize(mix(NORMAL, normalize(vec3(dot(r0.xyz, a), dot(r1.xyz, a), dot(r2.xyz, a))), 0.65)); }"   # (her teeth take the light as one row, more than each by itself: near by each stood alone, like pegs)
const THREAD := "if (IN_SHADOW_PASS) VERTEX = vec3(0.0, 40.0, 0.0); else { vec3 vp_ = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; float dot_ = -vp_.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y) / length(MODELVIEW_MATRIX[1].xyz); float real_ = mix(0.00133, 0.0018, UV.y) * clamp(1.05 - pow(UV.x, 1.6), 0.10, 1.0); float wide_ = max(real_, dot_ * 0.62); VERTEX += NORMAL * min(wide_ - real_, 0.05); thin_ = max(real_, dot_ * mix(0.29, 0.36, UV.y) * (1.0 - UV.x * 0.55)) / wide_; }"   # (each is seen from both its sides, one over the other: hence the root in its `ALPHA`)
## what she wears: the suit (6), its bound edges (7), its pale seams (8) and its dark ones (9), socks (10), leather (11), lining (12), soles (13), laces (14), tongues (15), silver (16), the band in her hair (17)
const CLOTH := """
shader_type spatial;
render_mode cull_disabled, fog_disabled;
%s
uniform sampler2D shoe_tex : filter_linear_mipmap_anisotropic, repeat_enable;   // how the panels of her shoes lean
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float soft_ = 0.12;    // how gently the light begins (the web's: more so)
varying vec4 fuzz_; varying vec3 shine_;
%s
float fade(vec2 q) { return clamp(1.5 - length(fwidth(q)) * 1.9, 0.0, 1.0); }
float over(float x, float a, float b, float h) { return (clamp(x + h, a, b) - clamp(x - h, a, b)) / (2.0 * h); }   // (how much of what lies within h of x lies between a and b: a groove thinner than a dot of the screen is drawn as faint as it then looks, instead of sparkling)
void fragment() {
	int kind = kind_; float ao = clamp(COLOR.r, 0.0, 1.0); vec3 base = vec3(0.4); vec2 s = vec2(0.0); float rough = 0.85; vec3 em = vec3(0.0); fuzz_ = vec4(0.0); shine_ = vec3(0.028); vec3 plain = sane(NORMAL, VERTEX, VIEW); vec3 N = plain; vec2 at = UV; float metal = 0.0;
	if (kind <= 7) {   // the suit: a close black knit, matt; its bound edges a little smoother, told by how far in from the hem it is (millimetres: COLOR.b)
		float hm = COLOR.b * 25.0; float px = length(vec2(dFdx(hm), dFdy(hm))); vec3 dx = dFdx(VERTEX); vec3 dy = dFdy(VERTEX); vec3 c1 = cross(dy, N); vec3 c2 = cross(N, dx); float det = dot(dx, c1); vec3 g_ = (c1 * dFdx(hm) + c2 * dFdy(hm)) * sign(det); float gl = length(g_); float edge = 1.0 - smoothstep(7.8, 8.3, hm); float h = max(0.22, px * 0.8);
		if (gl > 1e-6 && hm < 11.0) { float sl = 0.95 * over(hm, 0.17, 0.80, h) - 0.75 * over(hm, 7.35, 7.95, h) + 0.35 * over(hm, 8.15, 8.95, h); N = normalize(N - g_ / gl * sl); }
		ao *= (1.0 - 0.55 * over(hm, 7.65, 8.28, h)) * (1.0 - 0.25 * over(hm, 5.88, 6.32, h));
		float big = texture(grain_tex, at * 2.3).b * 0.5 + texture(grain_tex, at * 0.7 + 0.3).b * 0.5; vec2 q = at * vec2(1850.0, 2300.0); float nr = fade(q); vec2 w = vec2(sin(q.x * 6.2832) * 0.5, sin(q.y * 6.2832 + sin(q.x * 6.2832) * 1.2) * 0.35); s = w * 0.42 * nr;
		base = vec3(0.0042, 0.0042, 0.0043) * (0.86 + 0.28 * big) * (1.0 + 0.22 * nr * sin(q.x * 6.2832) * sin(q.y * 6.2832)); rough = mix(0.52, 0.47, edge); fuzz_ = vec4(vec3(0.0044), -3.25); shine_ = vec3(mix(0.0027, 0.0042, edge));   // (as black as in the owner's pictures, measured there: what the lamp gives back is 3.25 times what comes from all round)
	} else if (kind == 8) {   // a flat grey tape over the seam, finely woven
		float u = at.x * 2.0 - 1.0; float v = at.y / 0.00080; float a = u * 2.5; float nr = fade(vec2(v, a)); float e = smoothstep(1.0, 0.80, abs(u)); base = mix(vec3(0.012), vec3(0.272, 0.270, 0.274) * (1.0 + 0.20 * nr * sin(v * 6.2832) * cos(a * 6.2832)), e); s = vec2(u * 0.50 * smoothstep(0.55, 1.0, abs(u)) + cos(a * 6.2832) * 0.10 * nr, cos(v * 6.2832) * 0.16 * nr); rough = 0.62; fuzz_ = vec4(vec3(0.04), 0.35);
	} else if (kind == 9) { base = vec3(0.0052); rough = 0.8; fuzz_ = vec4(vec3(0.012), 0.3);
	} else if (kind == 10) {   // ribbed cotton
		float a = at.x * 76.0; float nr = fade(vec2(a, 0.0)); float rib = cos(a * 6.2832); float edge = smoothstep(0.0078, 0.0070, at.y); vec2 q = vec2(at.x * 152.0, at.y * 900.0); float n2 = fade(q); s.x = sin(a * 6.2832) * 0.52 * nr * (1.0 - edge * 0.4); s.y = sin(q.y * 6.2832) * 0.16 * n2; base = vec3(0.413, 0.416, 0.404) * (0.80 + 0.20 * mix(0.5, rib * 0.5 + 0.5, nr)); base *= 1.0 - 0.18 * smoothstep(0.0007, 0.0, abs(at.y - 0.0076)); rough = 0.92; fuzz_ = vec4(vec3(0.05), 1.80); ao = mix(0.90, 1.0, ao);
	} else if (kind == 11) {   // smooth white leather, its panels and stitches. (What is white about her feet gives back what it gives back in the owner's four pictures, measured there face by face: hardly any gleam, and the light goes some way round it: `fuzz_.a` over 1)
		vec2 k = texture(shoe_tex, vec2(at.x, at.y / 0.7)).rg * 2.0 - 1.0; s = k * 0.95; vec2 q = at * vec2(38.0, 13.0); vec3 g = texture(grain_tex, q).rgb; s += (g.rg - 0.5) * 0.15 * clamp(1.25 - length(fwidth(q)) * 2.0, 0.0, 1.0); base = vec3(0.422, 0.427, 0.421) * (0.95 + 0.10 * g.b); rough = 0.70; shine_ = vec3(0.008); fuzz_.a = 1.32; ao = mix(0.76, 1.0, ao); base *= 1.0 - 0.46 * smoothstep(0.18, 0.85, length(k));   // (a dark line under the edge of each piece laid on another)
	} else if (kind == 12) { base = vec3(0.49, 0.496, 0.480); vec2 q = at * vec2(420.0, 900.0); s = vec2(sin(q.x * 6.2832), sin(q.y * 6.2832)) * 0.18 * fade(q); rough = 0.95; fuzz_ = vec4(vec3(0.10), 0.4);
	} else if (kind == 13) { vec3 g = texture(grain_tex, at * vec2(60.0, 9.0)).rgb; s = (g.rg - 0.5) * 0.12; base = vec3(0.385, 0.389, 0.383) * (0.95 + 0.10 * g.b); rough = 0.70; shine_ = vec3(0.010); fuzz_.a = 1.19; ao = mix(0.90, 1.0, ao); float st = still.y; base *= mix(0.80, 1.0, smoothstep(0.02, 0.18, st));
	} else if (kind == 14) { float a = at.y * 16.0; vec2 q = vec2(at.x * 7.0, a * 26.0); float nr = fade(q); float w = sin(q.x * 6.2832 + step(0.5, fract(q.y * 0.5)) * 3.1416) * sin(q.y * 6.2832); s = vec2(cos(q.x * 6.2832), cos(q.y * 6.2832)) * 0.30 * nr; base = vec3(0.398, 0.402, 0.394) * (0.88 + 0.16 * w * nr); rough = 0.85; fuzz_ = vec4(vec3(0.04), 2.20); ao = mix(0.50, 1.0, ao);
	} else if (kind == 15) { vec2 q = at * vec2(110.0, 150.0); s = vec2(cos(q.x * 6.2832), cos(q.y * 6.2832)) * 0.14 * fade(q); base = vec3(0.373, 0.377, 0.370); rough = 0.80; fuzz_ = vec4(vec3(0.03), 1.90); ao = mix(0.50, 1.0, ao);
	} else if (kind == 16) { vec3 g = texture(grain_tex, at * vec2(9.0, 1.0)).rgb; s = (g.rg - 0.5) * 0.012; base = vec3(0.020, 0.017, 0.014); vec3 v_ = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; vec3 rr = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, N), 0.0)).xyz; float q = dot((INV_VIEW_MATRIX * vec4(N, 0.0)).xyz, normalize(v_ * 1.5 + vec3(0.2, 0.87, 0.1))); float az = sin(rr.x * 5.0 + rr.z * 2.0 + 0.6); float band = min((0.22 + 0.10 * smoothstep(-0.2, 0.9, q) + 0.10 * smoothstep(0.35, -0.5, q) + 1.25 * smoothstep(-0.55, 0.7, az) * smoothstep(0.80, 0.975, q)) * (0.62 + 0.38 * smoothstep(-0.9, 0.2, az)), 1.15); shine_ = vec3(band, pow(band, 1.12) * 0.965, pow(band, 1.27) * 0.90) * mix(0.35, 1.0, ao); rough = 0.20; metal = 1.0;
	} else if (kind == 19) { base = vec3(0.76, 0.70, 0.60) * COLOR.a; ao = max(ao, 0.45); rough = 1.0; shine_ = vec3(0.0); fuzz_ = vec4(0.0, 0.0, 0.0, 0.6);   // (a line of her scalp: the parting)
	} else { vec2 q = vec2(at.x * 120.0, at.y * 14.0); float nr = fade(q); s = vec2(cos(q.x * 6.2832) * 0.5, 0.0) * nr; base = vec3(0.0034, 0.0033, 0.0030) * (1.0 + 0.4 * sin(q.x * 6.2832) * nr); rough = 0.8; fuzz_ = vec4(vec3(0.0055, 0.0053, 0.0049), 0.35); }
	if (!FRONT_FACING) { base *= 0.45; ao *= 0.6; }
	if (lost(N)) N = plain; vec3 n = normalize(N + TANGENT * s.x + BINORMAL * s.y); if (lost(TANGENT) || lost(n)) n = N; NORMAL = n; float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; vec3 out_ = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	if (kind <= 7) base *= 1.0 + smoothstep(27.0, 31.0, still.y) * (0.48 * smoothstep(-0.25, 0.60, out_.y) + 0.32 * smoothstep(0.30, 0.80, out_.y)) + 0.28 * smoothstep(25.5, 28.0, still.y) * (1.0 - smoothstep(-0.25, 0.10, out_.y)) * (1.0 - smoothstep(2.2, 3.1, abs(still.x)));   // (what of her top faces up is a dark grey rather than black, in the owner's pictures and both films, and under her chest it is no blacker than over it; below her waist it is as it was)
	vec3 f = kind <= 7 ? vec3(0.0) : shine_ + (1.0 - shine_) * pow(1.0 - nv, 5.0) * (1.0 - rough) * 0.8; em += about(r, rough) * f * mix(0.55, 1.0, metal) * smoothstep(0.05, 0.8, ao); em += fuzz_.rgb * about(out_, 1.0) * pow(1.0 - nv, 3.0) * ao * 0.9;
	base *= mix(vec3(0.62, 0.60, 0.60), vec3(1.0), ao); ROUGHNESS = rough; AO = mix(0.18, 1.0, ao); AO_LIGHT_AFFECT = 0.40; SPECULAR = kind <= 9 || kind == 19 ? 0.0 : 0.4; ALBEDO = albedo_of(base); EMISSION = albedo_of(em); if (wild(ALBEDO)) ALBEDO = albedo_of(vec3(kind <= 9 ? 0.0044 : 0.30)); if (wild(EMISSION)) EMISSION = vec3(0.0);
}
void light() {
	float nl = dot(NORMAL, LIGHT); float l = clamp(nl, 0.0, 1.0); float at = ATTENUATION; if (fuzz_.a > 1.0) at = mix(at, 1.0, 0.8 * (1.0 - smoothstep(0.0, 0.35, nl))); float d = fuzz_.a < 0.0 ? l * smoothstep(0.0, soft_, l) * -fuzz_.a : fuzz_.a > 1.0 ? clamp((nl + fuzz_.a - 1.0) / fuzz_.a, 0.0, 1.0) : mix(l * smoothstep(0.0, soft_, l), pow(clamp((nl + 0.22) / 1.22, 0.0, 1.0), 1.6), clamp(fuzz_.a, 0.0, 1.0));   // (below nought: the suit; over one: white leather and cotton, where the light goes round into the faces turned away)
	DIFFUSE_LIGHT += d * at * LIGHT_COLOR / PI; vec3 h = normalize(VIEW + LIGHT); float nh = clamp(dot(NORMAL, h), 0.0, 1.0); float vh = max(dot(VIEW, h), 0.0); float nv = max(dot(NORMAL, VIEW), 0.06); float a = ROUGHNESS * ROUGHNESS; float a2 = a * a; float q = nh * nh * (a2 - 1.0) + 1.0;
	float k = (a + 1.0) * 0.5; k = k * k * 0.5; vec3 f = shine_ + (1.0 - shine_) * pow(clamp(1.0 - vh, 0.0, 1.0), 5.0) * (fuzz_.a < 0.0 ? 0.18 : 1.0 - ROUGHNESS); SPECULAR_LIGHT += min(a2 / (PI * q * q) * 0.25 / ((nv * (1.0 - k) + k) * (l * (1.0 - k) + k)) * f * l * at * LIGHT_COLOR * 1.4, vec3(9.0));
	float sn = sqrt(max(1.0 - nh * nh, 0.0)); SPECULAR_LIGHT += fuzz_.rgb * pow(sn, 2.6) * 0.73 / (4.0 * max(l + nv - l * nv, 0.08)) * smoothstep(0.0, 0.25, l) * at * LIGHT_COLOR * 0.9;
}
"""
## her hair, strand by strand: each lock is a curve with a breadth and a depth (a row of the picture `locks_tex`), a mesh of so many ribbons is
## drawn once for each lock, and every ribbon finds its own place in it. Those that hang follow the joints. The light runs along them in two gleams
const HAIR := """
shader_type spatial;
render_mode cull_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D locks_tex : filter_nearest, repeat_disable;   // sixteen places and the joint each hangs from; sixteen ways out and half breadths; four numbers of its own, twice; four half depths; how long it is, how much askew the parting lies to it, whether its start is seen on her skin, so that its strands rise one by one (1), or all of it lies there (2), or it hangs free from there (3); then how much light gets to each of its places: at its left, its middle, its right, and widely about it (locks.py)
uniform vec4 turn_[56]; uniform vec4 move_[56];   // how each joint is turned and moved from where it lies at rest
uniform vec4 neck_[3];   // where her neck brings what lies on it, told from her head (three rows)
uniform sampler3D over_tex : filter_linear, repeat_disable; uniform vec3 over_lo; uniform vec3 over_k; uniform vec3 over_n;   // how far each place about her head is from her skin (pack.py): where that box begins, how many of its places to a length, how many it has
uniform float many = 48.0;       // how many strands the mesh has
uniform float thick = 0.0026;    // half a strand's breadth
uniform float least = 1.0;       // no thinner than so many dots of the screen
uniform float broad = 0.0;       // (what casts the shadow: each strand so much of its lock's breadth)
uniform vec4 gust = vec4(0.0); uniform float clock_ = 0.0;
varying float high_; varying float soft_; varying vec4 sheen_; varying vec3 way_; varying vec4 look_;   // (look_: how bright a strand is of its own, how strong its gleam, how far along it the gleam is moved, how much light gets to it)
%s
vec4 row(int l, int x) { return texelFetch(locks_tex, ivec2(x, l), 0); }
float rnd(int a, int b) { uint h = uint(a) * 1973u + uint(b) * 9277u + 26699u; h = (h << 13u) ^ h; h = h * (h * h * 15731u + 789221u) + 1376312589u; return float(h & 0xffffffu) / 16777215.0; }
vec3 rot(vec4 q, vec3 p) { return p + 2.0 * cross(q.xyz, cross(q.xyz, p) + q.w * p); }
float over(vec3 p) { vec3 q = (p - over_lo) * over_k; return any(lessThan(q, vec3(0.0))) || any(greaterThan(q, over_n - 1.0)) ? 9.0 : textureLod(over_tex, (q + 0.5) / over_n, 0.0).r; }
void vertex() {
	int l = int(INSTANCE_CUSTOM.x + 0.5); int s = int(VERTEX.x + 0.5); float side = VERTEX.y; float t = VERTEX.z; vec4 a = row(l, 32); vec4 b = row(l, 33); vec4 g = row(l, 35); float q1 = rnd(l, s * 4 + 1); float q2 = rnd(l, s * 4 + 2); float q3 = rnd(l, s * 4 + 3); float q4 = rnd(l, s * 4 + 4);
	float rad = sqrt(q1); float u = rad * cos(q2 * 6.28318); float v = rad * sin(q2 * 6.28318); if (broad > 0.0) { u = many > 1.5 ? (float(s) / (many - 1.0) * 2.0 - 1.0) * (1.0 - broad) : 0.0; v = 0.0; }
	float e = 1.0 - (a.y < 0.5 ? 0.0 : a.y > 3.5 ? 0.30 : a.y < 2.5 ? 0.07 : 0.20) * pow(q3, 1.6); float e0 = a.y < 0.5 ? mix(0.09 * q3 * q3, 0.30 * q3, g.z) : 0.0; float x = (e0 + t * (e - e0)) * 15.0; int i = min(int(x), 14); float f = x - float(i);
	vec4 p1 = row(l, i); vec4 p2 = row(l, i + 1); vec3 p0 = i > 0 ? row(l, i - 1).xyz : 2.0 * p1.xyz - p2.xyz; vec3 p3 = i < 14 ? row(l, i + 2).xyz : 2.0 * p2.xyz - p1.xyz; vec3 k1 = p2.xyz - p0; vec3 k2 = 2.0 * p0 - 5.0 * p1.xyz + 4.0 * p2.xyz - p3; vec3 k3 = 3.0 * p1.xyz - p0 - 3.0 * p2.xyz + p3;
	vec3 p = p1.xyz + 0.5 * (k1 + (k2 + k3 * f) * f) * f; vec3 T = normalize(k1 + (2.0 * k2 + 3.0 * k3 * f) * f); vec4 n1 = row(l, 16 + i); vec4 n2 = row(l, 17 + i); vec3 n = normalize(mix(n1.xyz, n2.xyz, f)); float w = mix(n1.w, n2.w, f); vec4 hs = row(l, 34); float hx = x / 5.0; float h = hx < 1.0 ? mix(hs.x, hs.y, hx) : hx < 2.0 ? mix(hs.y, hs.z, hx - 1.0) : mix(hs.z, hs.w, hx - 2.0);
	vec3 ac = normalize(cross(T, n)); float wv = b.y * 0.01275; float s1 = sin(t * 7.0 + q3 * 6.283) * wv * sin(3.14159 * min(t * 1.3, 1.0)); float s2 = sin(t * 5.0 + q4 * 6.283) * wv; if (broad > 0.0) { s1 = 0.0; s2 = 0.0; }
	float pt = a.y > 0.5 && broad == 0.0 ? (a.y < 2.5 ? 1.0 - 0.97 * smoothstep(0.68, 1.0, t) : 1.0 - 0.94 * smoothstep(0.62, 1.0, t)) : 1.0; p += ac * (u * w + s1) * pt + n * (v * h + s2 * 0.5) * pt + T * (g.y * u * w * (1.0 - smoothstep(0.02, 0.12, t))); float root_ = a.y < 0.5 ? smoothstep(-0.08, 0.20, t) : a.y < 2.5 ? 0.68 + 0.32 * smoothstep(0.0, 1.0, t * g.x) : 1.0; bool long_ = a.y > 2.5 && a.y < 3.5; float halo_ = 1.0; if (a.y > 0.5 && a.y < 2.5) { float over_brow = p.y - 1.4; halo_ = 1.0 - 0.45 * (1.0 - smoothstep(0.55, 1.25, over_brow)) * smoothstep(-0.55, -0.05, over_brow) + 1.2 * (1.0 - smoothstep(-1.6, -0.3, over_brow)); } vec3 N = normalize(n * (0.75 + 0.35 * v) + ac * u * (a.y < 0.5 ? 0.50 : long_ ? 0.42 : 0.75));   // (its roots stand along the parting; near it her hair is darker, and where the combed-back hair rises from her skin dark and smooth; halo_: as in the pictures, whichever way she turns, her front hair is darkest just over her brows and lighter again beside her cheeks)
	if (p1.w > -0.5) { float nd = clamp(mix(p1.w, p2.w, f), 0.0, 55.0); int j = int(nd); int j2 = min(j + 1, 55); float k = nd - float(j); float free = a.y < 2.5 || a.y > 3.5 ? over(p) : 9.0; p = mix(rot(turn_[j], p) + move_[j].xyz, rot(turn_[j2], p) + move_[j2].xyz, k); ac = rot(turn_[j], ac); T = normalize(mix(rot(turn_[j], T), rot(turn_[j2], T), k)); N = normalize(mix(rot(turn_[j], N), rot(turn_[j2], N), k));
		float in_ = free > 8.0 ? 0.0 : min(free, 0.075 + 0.030 * v) - over(p); if (in_ > 0.0) { const vec2 h_ = vec2(0.12, 0.0); vec3 up = normalize(vec3(over(p + h_.xyy) - over(p - h_.xyy), over(p + h_.yxy) - over(p - h_.yxy), over(p + h_.yyx) - over(p - h_.yyx)) + vec3(0.0, 0.0, 0.0001)); p += up * in_; float fl = smoothstep(0.0, 0.10, in_); T = normalize(T - up * dot(T, up) * fl); N = normalize(mix(N, up, 0.6 * fl)); ac = normalize(ac - up * dot(ac, up) * fl + vec3(0.00001, 0.0, 0.0)); } }   // (a lock that swings against her face slides over it: none of it nearer to her skin than three millimetres, or than it lies at rest)
	else if (p1.w < -1.5) { vec4 h4 = vec4(p, 1.0); mat3 r_ = mat3(neck_[0].xyz, neck_[1].xyz, neck_[2].xyz); vec3 go = vec3(dot(neck_[0], h4), dot(neck_[1], h4), dot(neck_[2], h4)) - p; float own_ = -2.0 - mix(p1.w, p2.w, f); p += go * own_; T = normalize(mix(T, T * r_, own_) * max(distance(p1.xyz, p2.xyz), 0.0001) + go * (p1.w - p2.w)); N = normalize(mix(N, N * r_, own_)); ac = normalize(mix(ac, ac * r_, own_)); }   // (a fine hair on her neck stays on its skin as her head turns: else it lay half in it, in dashes; and so does her combed-back hair where it rises from her neck: else the skin slid nearly four centimetres along under it, and out came her bare nape)
	else if (gust.w > 0.0 && a.y > 0.5) p += gust.xyz * gust.w * t * t * (0.6 + 0.5 * sin(clock_ * (11.0 + q3 * 5.0) + float(l)));
	vec3 pv = (MODELVIEW_MATRIX * vec4(p, 1.0)).xyz; vec3 tv = normalize((MODELVIEW_MATRIX * vec4(T, 0.0)).xyz); float size = length(MODELVIEW_MATRIX[1].xyz); bool level = abs(PROJECTION_MATRIX[3][3]) > 0.5; vec3 to = level ? vec3(0.0, 0.0, 1.0) : normalize(-pv); vec3 cv = cross(tv, to); vec3 av = (MODELVIEW_MATRIX * vec4(ac, 0.0)).xyz; av = normalize(av - to * dot(av, to) + vec3(0.00001, 0.0, 0.0)); float cl = length(cv); vec3 side_v = normalize(mix(av, cv / max(cl, 0.0001) * (dot(cv, av) < 0.0 ? -1.0 : 1.0), smoothstep(0.03, 0.22, cl)));   // (a strand that runs along one's line of sight has no side of its own: there the lock's; and never does a ribbon cross itself)
	float px = (level ? 1.0 : max(-pv.z, 0.0001)) * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y); float taper = (0.25 + 0.75 * smoothstep(1.0, 0.70, t)) * smoothstep(-0.006, a.y < 0.5 ? 0.045 : 0.014, t); float hw = thick * size * taper * (a.y > 3.5 ? 0.5 : 1.0); if (broad > 0.0) hw = w * broad * size * 1.1; else hw = max(hw, least * 0.5 * px * (0.75 + 0.25 * taper) * smoothstep(-0.004, 0.012, t));
	if ((float(s) + 0.5) / many > b.x && s > 0) hw = 0.0; if (broad > 0.0 && a.y > 0.5 && (a.y < 2.5 || a.y > 3.5)) hw = 0.0;   // (her bangs throw no comb of shadows on her brow, nor the long locks before her ears bars on her jaw: their shade is worked out softly beforehand)
	float fine_ = clamp(0.0011 * size / max(hw, 0.00001), 0.0, 1.0); float wide_ = broad > 0.0 ? 0.0 : 1.0 - clamp(thick * size * taper / max(hw, 0.00001), 0.0, 1.0); if (g.z > 1.5 && fine_ < (g.z > 2.5 ? 0.08 : 0.22)) hw = 0.0; if (g.z > 1.5 && g.z < 2.5) hw *= smoothstep(0.12, 0.36, dot(normalize((MODELVIEW_MATRIX * vec4(N, 0.0)).xyz), to));   // (nor at her neck's own outline: past it there is no skin beside such a hair, and it hung there as a line of the skin's colour)
	VERTEX = pv + side_v * side * hw + to * (broad > 0.0 || a.y < 0.5 ? 0.0 : size * 0.065 * smoothstep(0.30, 0.70, t)); NORMAL = normalize((MODELVIEW_MATRIX * vec4(N, 0.0)).xyz); way_ = tv; soft_ = g.z > 1.5 ? (1.0 - fine_) * smoothstep(-0.10, 0.12, t) * (g.z > 2.5 ? -1.0 : 1.0) : a.y < 0.5 ? 0.28 * g.z * wide_ * (1.0 - smoothstep(0.004, 0.034, t)) * (1.0 - smoothstep(0.04, 0.11, e0)) : 0.0;   // (soft_: where a fine hair on her neck is thinner than a dot her skin is seen beside it, from its very root on, for they all stand a little outside of her hairline: black there, each was a dash a whole dot broad; and from afar it is not seen at all (below nought: one that hangs free); so too, from afar, where the first strands of her combed-back hair rise from her skin; the ends of her loose locks are drawn as if they lay two millimetres nearer: where one dips into a smiling cheek it is seen on it whole, not as dots)
	vec4 op = max(mix(row(l, 36 + i), row(l, 37 + i), f), 0.02); float uc = clamp(u / 0.75, -1.0, 1.0); float open_ = pow(mix(op.y, uc < 0.0 ? op.x : op.z, abs(uc)), 0.45) * op.w * op.w; float tone = clamp(a.w, -1.5, 0.95) * mix(0.4, 1.0, root_); float o1 = rnd(l, 9001) * 6.283; float o2 = rnd(l, 9002) * 6.283;   // (what lies between two locks or under others is dark; and each lock gleams at a place of its own, a little further on than the next, in streaks)
	sheen_ = a.y < 0.5 ? vec4(2.2, 0.9, 4.0, 17.0) : long_ ? vec4(2.5, 1.0, 4.0, 17.0) : a.y < 2.5 ? vec4(1.0, 0.5, 0.51, 8.0) : vec4(1.0, 1.0, 0.51, 17.0);   // (how strong its narrow gleam is, its broad one, the soft sheen of a lamp behind her, and how narrow the broad one is: fitted to how bright her combed-back hair, her tail and her front hair are in the pictures)
	look_ = vec4(exp(tone * 0.16 + (q4 - 0.5) * mix(0.26, 0.10, wide_) * mix(0.5, 1.0, root_)) * (a.y < 0.5 ? 0.72 : long_ ? 0.76 : halo_) * mix(0.60, 1.0, root_), exp(tone * 0.30 + (0.55 * sin(u * 11.0 + o1) + 0.45 * sin(u * 23.0 + o2)) * 0.12 + (q4 - 0.5) * 0.30 * (1.0 - wide_)), (a.y > 0.5 && a.y < 2.5 ? -0.11 : 0.0) + (rnd(l, 9003) - 0.5) * 0.10 + (0.6 * sin(u * 7.0 + o2) + 0.4 * sin(u * 15.0 + o1)) * 0.010 + (q3 - 0.5) * 0.05 * (1.0 - wide_), mix(mix(0.42, 0.62, wide_), 1.0, smoothstep(-0.9, 0.6, v)) * (1.0 - 0.06 * u * u) * mix(0.17, 1.0, root_) * (a.y > 0.5 && a.y < 1.5 ? 0.62 : 1.0) * open_);
}
void fragment() {
	vec3 T = lost(way_) ? vec3(0.0, 1.0, 0.0) : normalize(way_); vec3 n = lost(NORMAL) ? VIEW : FRONT_FACING ? NORMAL : -NORMAL; NORMAL = n; vec3 out_ = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz; vec3 rv = reflect(-VIEW, normalize(n - T * dot(n, T) * 0.6)); vec3 r = (INV_VIEW_MATRIX * vec4(rv, 0.0)).xyz; float tv = dot(T, VIEW); float gl = pow(max(1.0 - tv * tv, 0.0), 3.0); high_ = mix(0.66, 1.0, smoothstep(-0.65, 0.45, out_.y));   // (what looks down gets little of the light that comes from above)
	float so = abs(soft_); ALBEDO = albedo_of(mix(vec3(0.00100, 0.00093, 0.00076) * look_.x, soft_ < 0.0 ? vec3(0.150, 0.125, 0.105) : vec3(0.60, 0.36, 0.25), so)); EMISSION = albedo_of(about(r, 0.40) * vec3(0.00202, 0.00182, 0.00156) * gl * look_.x * look_.w * look_.w * high_ * (1.0 - so)); AO = look_.w; AO_LIGHT_AFFECT = 0.55; ROUGHNESS = 0.5; SPECULAR = 0.3; if (wild(ALBEDO)) ALBEDO = albedo_of(vec3(0.0009)); if (wild(EMISSION)) EMISSION = vec3(0.0);
}
void light() {
	vec3 T = lost(way_) ? vec3(0.0, 1.0, 0.0) : normalize(way_); float nl = dot(NORMAL, LIGHT); float wrap = clamp((nl + 0.35) / 1.35, 0.0, 1.0); vec3 h = normalize(VIEW + LIGHT); float th = dot(T, h); float a1 = th + 0.17 + look_.z; float a2 = th + 0.11 + look_.z; float s1 = pow(max(1.0 - a1 * a1, 0.0), 75.0); float s2 = pow(max(1.0 - a2 * a2, 0.0), sheen_.w); vec3 at = mix(ATTENUATION, 1.0, 0.28 * wrap) * LIGHT_COLOR / PI;
	DIFFUSE_LIGHT += wrap * at; float back_ = dot(-VIEW, LIGHT); float thru = pow(max(back_, 0.0), 5.0); float rim = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 2.0) * smoothstep(0.0, 0.7, nl) * smoothstep(-0.2, 0.5, back_); SPECULAR_LIGHT += (rim * vec3(0.224, 0.202, 0.174) * mix(1.0, 0.8 / max(look_.x * look_.w * look_.w, 0.05), 0.6) + (1.0 + 4.5 * smoothstep(0.0, 0.5, back_)) * look_.y * (s1 * sheen_.x * smoothstep(0.10, 0.85, nl) * vec3(0.0504, 0.0455, 0.0391) + s2 * sheen_.y * wrap * vec3(0.0314, 0.0283, 0.0243)) + sheen_.z * smoothstep(0.0, 0.5, back_) * wrap * vec3(0.0504, 0.0455, 0.0391) + thru * vec3(0.040, 0.026, 0.020)) * look_.x * look_.w * look_.w * high_ * (1.0 - abs(soft_)) * at;   // (rim: a lamp behind her draws a light edge along her hair)
}
"""
static func shader(which: String) -> Shader:
	if not _sh.has(which):
		var s := Shader.new(); var r := Gfx.ALBEDO_GLSL + ROOM
		match which:
			"face": s.code = (SKIN % [NEAR + VERTEX.replace("void vertex() {", LEFT_OPEN + "void vertex() {").replace("//MORE", "near_ = IN_SHADOW_PASS ? 1.0 : tail_open(q, NORMAL); neck_ = vec3(under_jaw(still, n), 0.0); " + SPEAK), r]).replace("render_mode cull_disabled, fog_disabled;", "render_mode cull_disabled, fog_disabled;\n#define FACE")
			"skin": s.code = SKIN % [NEAR + VERTEX.replace("void vertex() {", LEFT_OPEN + "void vertex() {").replace("//MORE", UNDER), r + FOLDS]
			"parts": s.code = PARTS % [KIND + VERTEX.replace("//MORE", TOOTH), r]
			"lash": s.code = LASH % [VERTEX.replace("//MORE", THREAD), r]
			"cloth": s.code = CLOTH % [KIND + VERTEX.replace("//MORE", LIGHT_BARS), r]
			"hair": s.code = HAIR % r
		_sh[which] = s
	return _sh[which]

const NEAR_R := 3.4; const MID_R := 9.0   # (metres from the lens to her, she as tall as she is, seen at 40 degrees: the finest mesh, the middle one)
const STRANDS := [[48, 30, 0.0036, 1.0], [22, 10, 0.0060, 1.0], [8, 7, 0.0080, 1.2], [5, 12, 0.0, 0.0]]   # (her hair near, further off, far, and what casts its shadow: how many strands a lock has, of how many pieces, half a strand's breadth, how many dots at the least)
const FEWER := [[48, 30, 0.0036, 1.0], [14, 8, 0.0072, 1.0], [8, 7, 0.0080, 1.2], [3, 7, 0.0, 0.0]]   # (the same in her light form, which begins at the second)
const SPARE := [28, 14, 0.0050]; const SPARE_UNDER := 500.0   # (her nearest hair where her head stands lower than so many dots on the picture: a hair is thinner than a dot there and drawn as broad as one, so 28 of them fill a lock as 48 do, and nearly half of what a picture of her costs is spared. At 최고 it is always the 48)
## the mesh each lock is drawn with: so many ribbons (VERTEX: which one, which edge of it, how far along)
static func strand(n: int, k: int) -> ArrayMesh:
	var key := n * 100 + k
	if not _strand.has(key):
		var v := PackedVector3Array(); var ix := PackedInt32Array()
		for s in n:
			for j in k + 1:
				var o := v.size(); var t := float(j) / k; t *= 0.62 + 0.38 * t; v.push_back(Vector3(s, -1, t)); v.push_back(Vector3(s, 1, t))
				if j < k: ix.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _strand[key] = m
	return _strand[key]
## her, standing at the origin of `parent`; as tall as `tall` of its metres
static func make(parent: Node3D, tall := TALL_M) -> Rig:
	var r := Rig.new(); r.root = Node3D.new(); r.root.name = "Wife"; parent.add_child(r.root); r.root.scale = Vector3.ONE * (tall / (TALL_M * K)); r.tall = tall; meshes(); var sh: Texture2D = load("res://art/wife/wife_shifts%s.res" % ("" if _fine else "_s")); var pics := {}
	for nm: String in ["face", "face_aux", "body", "body_aux", "body_bump", "eye", "shoe"]: pics[nm] = Gfx.pic("res://art/wife/wife_%s.webp" % nm)
	pics["pore"] = Gfx.pic("res://art/giant/giant_pore.webp"); var need := {"face": {"skin_tex": "face", "aux_tex": "face_aux", "pore_tex": "pore"}, "skin": {"skin_tex": "body", "aux_tex": "body_aux", "bump_tex": "body_bump", "pore_tex": "pore"}, "parts": {"eye_tex": "eye"}, "lash": {}, "cloth": {"shoe_tex": "shoe", "grain_tex": "pore"}}
	for nm: String in need:
		var m := ShaderMaterial.new(); m.shader = shader(nm); m.set_shader_parameter("soft_", (0.30 if nm in ["face", "skin", "parts"] else 0.12) if Gfx.fplus else 0.40); m.set_shader_parameter("shifts", sh); m.set_shader_parameter("of_", sh.get_meta("of")); r.mats.push_back(m)
		for t: String in need[nm]: m.set_shader_parameter(t, pics[need[nm][t]])
	for i in 4:   # (the last: what casts her shadow)
		var mi := MeshInstance3D.new(); mi.name = ["Near", "Middle", "Far", "Shade"][i]; mi.mesh = _mesh[[0, 1, 2, 1][i]]; mi.custom_aabb = AABB(Vector3(-50, -30, -60), Vector3(100, 100, 120)); mi.visible = i == 3
		for s in mi.mesh.get_surface_count(): mi.set_surface_override_material(s, r.mats[s])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if i == 3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.root.add_child(mi); r.mis.push_back(mi)
	r.head = Node3D.new(); r.head.name = "Head"; r.root.add_child(r.head); var lt: Texture2D = load("res://art/wife/wife_locks%s.res" % ("" if _fine else "_s")); var nl := lt.get_height()
	for i in 4:
		var q: Array = STRANDS[i] if _fine else FEWER[i]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = strand(q[0], q[1]); mm.instance_count = nl
		for k in nl: mm.set_instance_transform(k, Transform3D()); mm.set_instance_custom_data(k, Color(k, 0, 0, 0))
		var m := ShaderMaterial.new(); m.shader = shader("hair"); m.set_shader_parameter("locks_tex", lt); m.set_shader_parameter("many", float(q[0])); m.set_shader_parameter("thick", q[2]); m.set_shader_parameter("least", q[3]); m.set_shader_parameter("broad", 0.0 if i < 3 else 0.30); r.locks.push_back(m)
		var mi := MultiMeshInstance3D.new(); mi.name = ["Hair", "HairMiddle", "HairFar", "HairShade"][i]; mi.multimesh = mm; mi.material_override = m; mi.visible = i == 3; mi.custom_aabb = AABB(Vector3(-25, -25, -25), Vector3(50, 50, 50))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if i == 3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.head.add_child(mi); r.hairs.push_back(mi)
	var many: Vector3i = lt.get_meta("skin_n"); var box: AABB = lt.get_meta("skin_at"); var per := Vector3(many - Vector3i.ONE) / box.size
	for m in r.locks: m.set_shader_parameter("over_tex", over(lt)); m.set_shader_parameter("over_lo", box.position); m.set_shader_parameter("over_k", per); m.set_shader_parameter("over_n", Vector3(many))
	r.over_n = many; r.over_lo = box.position; r.over_k = per; r.over_ = _over_in; r.nodes = lt.get_meta("nodes"); r.chains = lt.get_meta("chains"); r.setup(); return r
static var _over: ImageTexture3D; static var _over_in := PackedFloat32Array()
## how far each place about her head is from her skin, as a picture in depth (pack.py's `about`)
static func over(lt: Texture2D) -> ImageTexture3D:
	if _over == null:
		var n: Vector3i = lt.get_meta("skin_n"); var b: PackedByteArray = lt.get_meta("skin"); var a: Array[Image] = []; var k := n.x * n.y * 2
		for z in n.z: a.push_back(Image.create_from_data(n.x, n.y, false, Image.FORMAT_RH, b.slice(z * k, (z + 1) * k)))
		_over = ImageTexture3D.new(); _over.create(Image.FORMAT_RH, n.x, n.y, n.z, false, a); var im := Image.create_from_data(n.x, n.y * n.z, false, Image.FORMAT_RH, b); im.convert(Image.FORMAT_RF); _over_in = im.get_data().to_float32_array()
	return _over

class Rig extends GiantArt.Rig:
	var head: Node3D; var hairs: Array[MultiMeshInstance3D] = []; var locks: Array[ShaderMaterial] = []; var tall := TALL_M
	var storm := 0.0; var wind := Vector3(0.28, 0.0, -1.0).normalized()   # (how hard it blows at her, and which way, in her own space)
	var _tail := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
	var flung := Vector2.ZERO   # (in a take: what flings her tail of hair besides, as the film has it (tools/wife/swing.py): to her left and forward as her head faces, shares of what pulls it down)
	var nodes := PackedVector3Array(); var chains := PackedInt32Array()   # (her hair's joints as they lie at rest, from the head's own joint; where each chain begins, how many it has)
	var over_ := PackedFloat32Array(); var over_n := Vector3i.ZERO; var over_lo := Vector3.ZERO; var over_k := Vector3.ONE; var _least := PackedFloat32Array()   # (how far each place about her head is from her skin; how near each joint of a short lock may come to it)
	var hp := PackedVector3Array(); var hv := PackedVector3Array(); var turns := PackedVector4Array(); var moves := PackedVector4Array(); var _was := Transform3D(); var _size := 0.0; var _hung := false; var _hq := Quaternion.IDENTITY; var _ho := Vector3.ZERO   # (where they are now, how fast; what the shader gets; where her root was, how big; how her head stood)
	func _init() -> void: pose = GiantPose.new(WifeArt.body()); looks.resize(16)
	func setup() -> void: rows.resize(NB * 3); turns.resize(56); moves.resize(56); turns.fill(Vector4(0, 0, 0, 1)); moves.fill(Vector4.ZERO); _rope(); pose.solve(); show_lod(0); upload()
	func show_lod(i: int) -> void:
		if i == lod: return
		lod = i; mis[3].mesh = WifeArt._mesh[0 if i == 0 and Gfx.fplus and WifeArt._fine else 1]   # (near by, the finest casts her shadow too: a coarse one's facets show where the light just leaves her)
		var h := i if WifeArt._fine else mini(i + 1, 2)   # (her light form: fewer, broader hairs)
		for k in 3: mis[k].visible = k == i; hairs[k].visible = k == h
	var spare := false
	func thin(on: bool) -> void:   # (her nearest hair with fewer hairs to a lock, or with all of them)
		if on == spare: return
		spare = on; var q: Array = SPARE if on else STRANDS[0]; hairs[0].multimesh.mesh = WifeArt.strand(q[0], q[1]); locks[0].set_shader_parameter("many", float(q[0])); locks[0].set_shader_parameter("thick", q[2])
	func frame(dt: float, eye := Vector3.INF, fov := 40.0) -> void:   # (the narrower the lens looks the nearer she is)
		clock += dt; pose.solve(); sway(dt)
		if eye != Vector3.INF: var d := eye.distance_to(root.global_transform * pose.P[GiantBones.B_CHEST]) * tan(deg_to_rad(fov * 0.5)) / 0.364 * TALL_M / tall; show_lod(maxi(least, 0 if d < NEAR_R else 1 if d < MID_R else 2)); if lod == 0 and WifeArt._fine: var v := root.get_viewport(); thin(not Finest.on and 0.33 / d * v.get_texture().get_height() * v.scaling_3d_scale < SPARE_UNDER)   # (her head with its hair: 24 cm)
		upload()
	func upload() -> void:
		var P := pose.P; var G := pose.G; var f := face(); mix_ = f.slice(0, 8); mix_.append_array(pose.flex()); mix_.append_array(f.slice(8, 16))
		var down := Vector4.ZERO
		for i in 2: var b: int = [GiantBones.B_UAL, GiantBones.B_UAR][i]; var y := (G[GiantBones.B_CHEST].transposed() * (G[b] * (WifeBones.ALONG[b] as Vector3))).y; mix_.push_back(smoothstep(-0.80, -0.20, y)); down[i] = 1.0 - smoothstep(-0.92, -0.66, y); down[i + 2] = smoothstep(-0.85, -0.30, y)   # (the caps of her shoulders are drawn a little high, as she stands with her arms down: that goes as an arm goes up; and so, sooner, do the folds of her armpits, and the hollow behind them fills)
		mix_.push_back(1.0 - down.x); mix_.push_back(1.0 - down.y)
		for b in NB: var g := G[b]; var q: Vector3 = WifeBones.REST[b]; var t := P[b] - g * q; var i := b * 3; rows[i] = Vector4(g.x.x, g.y.x, g.z.x, t.x); rows[i + 1] = Vector4(g.x.y, g.y.y, g.z.y, t.y); rows[i + 2] = Vector4(g.x.z, g.y.z, g.z.z, t.z)
		for m in mats: m.set_shader_parameter("bones", rows); m.set_shader_parameter("looks", mix_)
		if not nodes.is_empty(): for i in 5: var j := mini([1, 4, 7, 10, 13][i], chains[1] - 1); var t := Quaternion(turns[j].x, turns[j].y, turns[j].z, turns[j].w); var c := P[GiantBones.B_HEAD] + G[GiantBones.B_HEAD] * (t * nodes[j] + Vector3(moves[j].x, moves[j].y, moves[j].z)); _tail[i] = Vector4(c.x, c.y, c.z, [0.52, 0.92, 1.05, 0.90, 0.0][i])   # (its places, and how thick it is between them)
		for i in 2: mats[i].set_shader_parameter("tail_", _tail)
		mats[1].set_shader_parameter("folds_", down)
		mats[2].set_shader_parameter("lids_", Vector4(f[4] + f[15], f[4], f[5], f[7])); head.transform = Transform3D(G[GiantBones.B_HEAD], P[GiantBones.B_HEAD]); var w := G[GiantBones.B_HEAD].transposed() * wind
		var hr: Vector3 = WifeBones.REST[GiantBones.B_HEAD]; var gn := G[GiantBones.B_HEAD].transposed() * G[GiantBones.B_NECK]; var pn := G[GiantBones.B_HEAD].transposed() * (G[GiantBones.B_NECK] * (hr - (WifeBones.REST[GiantBones.B_NECK] as Vector3)) + P[GiantBones.B_NECK] - P[GiantBones.B_HEAD]); var on_neck := PackedVector4Array([Vector4(gn.x.x, gn.y.x, gn.z.x, pn.x), Vector4(gn.x.y, gn.y.y, gn.z.y, pn.y), Vector4(gn.x.z, gn.y.z, gn.z.z, pn.z)])
		for m in locks: m.set_shader_parameter("neck_", on_neck); m.set_shader_parameter("turn_", turns); m.set_shader_parameter("move_", moves); m.set_shader_parameter("gust", Vector4(w.x, w.y, w.z, storm * 0.8)); m.set_shader_parameter("clock_", clock)
	# ---- her hair swings. Each chain is a rope that hangs from her head (rig units, in her root's space): a hanging rope's own forces pull every joint toward
	# where it lies at rest, that way turned with her only as she faces (the first joints, stiff, go with her whole head); the rest is weight, air and what is behind it
	const STEP := 1.0 / 120.0; const G_ := 250.0; const HEAVE := 0.5; const MOST := 0.25   # (how fine the swing is worked out, a second's share; what pulls it down; how much further than its own weight would the tail is thrown as her head moves: so it is in the owner's films; and no more than so much of its weight, for when she is pushed. The same numbers stand in tools/wife/swing.py)
	const STIFF := 3.2; const WITH := 10.0; const NEAREST := 0.13   # (her bangs and the locks before her ears: how much stiffer than a hanging rope, how fast they take on the way her head goes, a second's share; no joint of theirs nearer to her skin than five millimetres, or than it lies at rest)
	const SHUT := [[GiantBones.B_NECK, Vector3(0, 0.471, 0.0), Vector3(0, 0.560, 0.030), 0.052], [GiantBones.B_CHEST, Vector3(-0.137, 0.393, 0.022), Vector3(0.137, 0.393, 0.022), 0.062], [GiantBones.B_CHEST, Vector3(-0.055, 0.40, 0.020), Vector3(-0.055, 0.22, 0.040), 0.070], [GiantBones.B_CHEST, Vector3(0.055, 0.40, 0.020), Vector3(0.055, 0.22, 0.040), 0.070], [GiantBones.B_UAL, Vector3(0.137, 0.393, 0.022), Vector3(0.270, 0.248, 0.025), 0.044], [GiantBones.B_UAR, Vector3(-0.137, 0.393, 0.022), Vector3(-0.270, 0.248, 0.025), 0.044], [GiantBones.B_HEAD, Vector3(0, 0.612, 0.022), Vector3(0, 0.618, 0.030), 0.088]]   # (what it cannot go through: which bone, from where to where (metres, as she was made, the ground at -0.8712), how thick)
	var _seg := PackedVector3Array(); var _long := PackedFloat32Array(); var _off := PackedFloat32Array(); var _fix := PackedFloat32Array(); var _of := PackedInt32Array()   # (each joint from the one before it, at rest; how long that is; how near it may come to each thing; how much it goes with the head; its chain)
	func _rope() -> void:
		var n := nodes.size(); hp.resize(n); hv.resize(n); _seg.resize(n); _long.resize(n); _fix.resize(n); _of.resize(n); _least.resize(n); _off.resize(n * SHUT.size()); var hd: Vector3 = WifeBones.REST[GiantBones.B_HEAD]
		for c in chains.size() / 2:
			var b := chains[c * 2]; var k := chains[c * 2 + 1]
			for i in k:
				var j := b + i; _of[j] = c; _seg[j] = nodes[j] - nodes[j - 1] if i > 0 else Vector3.ZERO; _long[j] = _seg[j].length(); _fix[j] = 1.0 - smoothstep(0.5, 6.0, i) * 0.97 if c == 0 else 1.0 - 0.55 * smoothstep(0.0, 1.0, float(i) / (k - 1)); _least[j] = minf(_above(nodes[j]), NEAREST) if c > 0 else -9.0
				for q in SHUT.size(): var s: Array = SHUT[q]; var a := _place(s[1]); var e := _place(s[2]); var at_ := nodes[j] + hd; var t := clampf((at_ - a).dot(e - a) / maxf((e - a).length_squared(), 1e-6), 0.0, 1.0); _off[j * SHUT.size() + q] = minf(float(s[3]) * WifeBones.K + (0.75 if c == 0 else 0.12), at_.distance_to(a.lerp(e, t)) - 0.02)
	## how far a place about her head (told from its joint) is from her skin
	func _above(p: Vector3) -> float:
		var q := (p - over_lo) * over_k; var w := over_n.x; var u := w * over_n.y; if q.x < 0.0 or q.y < 0.0 or q.z < 0.0 or q.x >= w - 1.001 or q.y >= over_n.y - 1.001 or q.z >= over_n.z - 1.001: return 9.0
		var i := int(q.x); var j := int(q.y); var k := int(q.z); var a := i + w * j + u * k; var x := q.x - i; var y := q.y - j; return lerpf(lerpf(lerpf(over_[a], over_[a + 1], x), lerpf(over_[a + w], over_[a + w + 1], x), y), lerpf(lerpf(over_[a + u], over_[a + u + 1], x), lerpf(over_[a + u + w], over_[a + u + w + 1], x), y), q.z - k)
	static func _place(m: Vector3) -> Vector3: return (m + Vector3(0, 0.8712, 0)) * WifeBones.K   # (in this class a bare K is the giant's)
	## hung anew as it lies at rest (after a cut of the film: what was swinging was another moment's)
	func hang() -> void: _hung = false
	var _fresh := false; var _went := Vector3.ZERO; var _flung := Vector2.ZERO   # (just hung; how fast the root of her tail went a moment ago, and how it was flung)
	func sway(dt: float) -> void:
		if nodes.is_empty() or (dt <= 0.0 and _hung): return
		var h := GiantBones.B_HEAD; var hq := pose.G[h].get_rotation_quaternion(); var ho := pose.P[h]; var sc := root.scale.x; var now := Transform3D(root.basis.orthonormalized(), root.position / maxf(sc, 1e-9)); var same := absf(sc / maxf(_size, 1e-9) - 1.0) < 0.0005; var n := nodes.size(); var nc := chains.size() / 2
		var rel := now.affine_inverse() * _was if same and _hung else Transform3D(); var ho0 := rel * _ho; var hq0 := (rel.basis.get_rotation_quaternion() * _hq).normalized(); var jump := ho0.distance_to(ho) > maxf(2.5, 230.0 * dt) or hq0.angle_to(hq) > maxf(0.6, 14.0 * dt)
		var going := Vector3.INF; var A := PackedVector3Array(); var E := PackedVector3Array()
		for s: Array in SHUT: var b: int = s[0]; var r: Vector3 = WifeBones.REST[b]; A.push_back(pose.P[b] + pose.G[b] * (_place(s[1]) - r)); E.push_back(pose.P[b] + pose.G[b] * (_place(s[2]) - r))
		if _hung and not jump:
			for j in n: hp[j] = rel * hp[j]; hv[j] = rel.basis * hv[j]
			_went = rel.basis * _went
			if _fresh:   # (the moment after a cut: if she is on her way her hair already goes with her)
				var by := ho - ho0; for j in n: hp[j] += by; hv[j] = by / dt
				ho0 = ho; going = by / dt
		else:   # (put down where it would hang)
			var y0 := _yaw(hq)
			for j in n: hv[j] = Vector3.ZERO; hp[j] = ho + hq * nodes[j] if _long[j] == 0.0 else _out(j, hp[j - 1] + _way(j, hq, y0), A, E)
			ho0 = ho; hq0 = hq; _went = Vector3.ZERO
		var anew := not _hung or jump; var even := anew or _fresh; _fresh = anew; if anew: _flung = flung
		_was = now; _size = sc; _hq = hq; _ho = ho; var steps := clampi(ceili(dt / STEP - 0.01), 1, 12); var dh := dt / steps if not anew else STEP; var calm := 1.0; var to_ := Vector3.ZERO; var spin := Vector3.ZERO
		if not anew: var dq := (hq * hq0.inverse()).normalized(); to_ = (ho - ho0) / dt; spin = (dq if dq.w >= 0.0 else -dq).get_axis() * (dq if dq.w >= 0.0 else -dq).get_angle() / dt if absf(dq.w) < 0.9999999 else Vector3.ZERO   # (how her head goes and turns)
		if anew: steps = 90; calm = 1.0 if storm > 0.05 else 0.93   # (in a storm it is already streaming; else it has come to rest on what it lies against)
		_hung = true
		var blow := wind.normalized() * storm * G_ * 2.1; var across := wind.cross(Vector3.UP).normalized() * storm * G_ * 0.8; var gl := PackedFloat32Array(); gl.resize(n); var eq := PackedVector3Array(); eq.resize(n)
		for s in steps:
			var k := float(s + 1) / steps; var q := hq0.slerp(hq, k); var o := ho0.lerp(ho, k); var y := _yaw(q); var tm := clock - dt + dh * (s + 1)
			for c in nc:
				var b := chains[c * 2]; var m := chains[c * 2 + 1]; var stiff := 1.0 if c == 0 else STIFF; var drag := exp(-(2.0 if c == 0 else WITH if storm < 0.05 else 5.0) * dh) * calm; var hard := 1.0 if c == 0 else STIFF / 1.7; var rub := 14.0 if c == 0 else 9.0; var thrown := Vector3.ZERO; var by := Vector3.ZERO; eq[b] = o + q * nodes[b]
				if c == 0: var go := (eq[b] - hp[b]) / dh; thrown = ((go - _went) * (0.0 if even else HEAVE)).limit_length(G_ * MOST * dt); _went = go; var fl := _flung.lerp(flung, k); by = y * Vector3(fl.x, 0.0, fl.y) * G_
				hp[b] = eq[b]
				for i in range(1, m): var j := b + i; eq[j] = eq[j - 1] + _way(j, q, y)
				# the forces of a hanging rope, on how far each joint is from where it would hang
				var u0 := Vector3.ZERO
				for i in range(1, m):
					var j := b + i; var u := hp[j] - eq[j]; var g := G_ * stiff / _long[j]; var a := (u0 - u) * (g * (m - i))
					if i < m - 1: a -= (u - (hp[j + 1] - eq[j + 1])) * (g * (m - i - 1))
					a += ((hv[j - 1] if i > 1 else Vector3.ZERO) + (hv[j + 1] if i < m - 1 else hv[j]) - hv[j] * 2.0) * rub
					if c == 0: var f := minf(i * 0.25, 1.0); a += by * f; hv[j] -= thrown * f
					if storm > 0.0: var f := float(i) / m; a += hard * blow * (0.74 + 0.26 * sin(tm * 5.3 + c * 2.1 - f * 3.0) + 0.16 * sin(tm * 11.7 + c * 1.3 - f * 5.0)) + hard * across * (sin(tm * 6.9 + c * 1.7 - f * 4.0) * 0.6 + sin(tm * 13.1 - f * 6.0) * 0.3) * f
					var with_ := Vector3.ZERO if c == 0 else to_ + spin.cross(hp[j] - o)   # (the air about a short lock goes with her head)
					hv[j] = with_ + (hv[j] + a * dh - with_) * drag; u0 = u
				# moved; no joint further from the one before than it is; out of what it runs into
				for i in range(1, m):
					var j := b + i; var was := hp[j]; var p := was + hv[j] * dh; var d := (p - hp[j - 1]).normalized()
					if c == 0 and i > 1: var way := (hp[j - 1] - hp[j - 2]) / _long[j - 1]; var co := d.dot(way); d = (d + way * ((0.64 - co) * 1.5)).normalized() if co < 0.64 else d   # (no joint of the tail bends by more than some fifty degrees)
					elif c > 0 and storm < 0.05: var way := (eq[j] - eq[j - 1]) / _long[j]; var co := d.dot(way); d = (d + way * ((0.88 - co) * 2.5)).normalized() if co < 0.88 else d   # (nor does a short lock fly further than some thirty from how it hangs)
					var free := hp[j - 1] + d * _long[j]; p = _out(j, free, A, E)
					var v := (free - was) / dh; var out := p - free   # (what it runs into stops it, and does not throw it back)
					if out.length_squared() > 1e-10: out = out.normalized(); v -= out * minf(v.dot(out), 0.0); v *= 0.96
					hv[j] = v.limit_length(220.0 if not anew else 40.0); hp[j] = p   # (newly hung it settles slowly: out of a shoulder it lay in it would leap up like a spring)
		_flung = flung; if going != Vector3.INF: _went = going
		var inv := hq.inverse()
		for c in range(1, nc if not over_.is_empty() else 0):   # (a short lock slides over her face, and grows no longer for it)
			var b := chains[c * 2]; var put := false
			for j in range(b + 1, b + chains[c * 2 + 1]):
				if put: hp[j] = hp[j - 1] + (hp[j] - hp[j - 1]).normalized() * _long[j]
				for t in 4:
					var p := inv * (hp[j] - ho); var in_ := _least[j] - _above(p); var e := 0.12
					if in_ < 0.004: break
					var up := hq * Vector3(_above(p + Vector3(e, 0, 0)) - _above(p - Vector3(e, 0, 0)), _above(p + Vector3(0, e, 0)) - _above(p - Vector3(0, e, 0)), _above(p + Vector3(0, 0, e)) - _above(p - Vector3(0, 0, e))).normalized(); put = true
					hp[j] += up * in_ * 1.1; hp[j] = hp[j - 1] + (hp[j] - hp[j - 1]).normalized() * _long[j]; hv[j] -= up * minf((hv[j] - to_ - spin.cross(hp[j] - ho)).dot(up), 0.0)
		# what the shader needs of it: how each joint is turned and moved from where it lies on her head at rest
		for c in nc:
			var b := chains[c * 2]; var m := chains[c * 2 + 1]; var t := Quaternion.IDENTITY; turns[b] = Vector4(0, 0, 0, 1); moves[b] = Vector4.ZERO
			for i in range(1, m):
				var j := b + i; var j1 := mini(j + 1, b + m - 1); var d0 := (nodes[j1] - nodes[j - 1]).normalized(); var d1 := (inv * (hp[j1] - hp[j - 1])).normalized(); var from := t * d0
				if from.dot(d1) > -0.9995: t = (Quaternion(from, d1) * t).normalized()
				var pl := inv * (hp[j] - ho); turns[j] = Vector4(t.x, t.y, t.z, t.w); var mv := pl - t * nodes[j]; moves[j] = Vector4(mv.x, mv.y, mv.z, 0)
	## out of what a joint has run into (the small locks: her head and her neck only)
	func _out(j: int, p: Vector3, A: PackedVector3Array, E: PackedVector3Array) -> Vector3:
		var ns := SHUT.size()
		for z in ns:
			if _of[j] > 0 and z > 1 and z < 6: continue
			var ea := E[z] - A[z]; var w := p - (A[z] + ea * clampf((p - A[z]).dot(ea) / maxf(ea.length_squared(), 1e-6), 0.0, 1.0)); var r := _off[j * ns + z]; var wl := w.length()
			if wl < r and wl > 1e-4: p += w * ((r - wl) / wl)
		return p
	static func _yaw(q: Quaternion) -> Quaternion: var f := q * Vector3.BACK; return Quaternion(Vector3.UP, atan2(f.x, f.z)) if f.x * f.x + f.z * f.z > 0.01 else q
	## the way from the joint before to this one, as it would hang with her head turned so
	func _way(j: int, q: Quaternion, y: Quaternion) -> Vector3:
		var k := _fix[j] if _of[j] == 0 else lerpf(_fix[j], 1.0, smoothstep(0.05, 0.50, (q * Vector3.BACK).y))   # (as she looks up what lies before her brow lies back on it: hung from there it stood out like a visor)
		var d := q * _seg[j] * k + y * _seg[j] * (1.0 - k); return d * (_long[j] / maxf(d.length(), 1e-5))
	## how much of each of her face's shifts (WifeBones.FACE): what `looks` says, and what follows from that
	func face() -> PackedFloat32Array:
		var f := looks.duplicate(); f.resize(16); var b := clampf(f[4], 0.0, 1.0); f[14] += 4.0 * b * (1.0 - b); return f   # (a lid goes round the eye, not straight through it)
	func at(b: int, rest: Vector3) -> Vector3: return root.transform * (pose.P[b] + pose.G[b] * (rest - (WifeBones.REST[b] as Vector3)))   # (WifeBones: plain REST is the giant's in here)
	## what stands about her, for all of her that shines: the light from above, from the side, from below; where its brightest thing is, and that
	func room(up: Vector3, side: Vector3, down: Vector3, lamp_at := Vector3.ZERO, lamp := Vector3.ZERO) -> void:
		for m: ShaderMaterial in mats + locks:
			m.set_shader_parameter("up_", up); m.set_shader_parameter("side_", side); m.set_shader_parameter("down_", down)
			if lamp_at != Vector3.ZERO: m.set_shader_parameter("lamp_at", lamp_at); m.set_shader_parameter("lamp_", lamp)
