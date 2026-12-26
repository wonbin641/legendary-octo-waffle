class_name WifeArt
extends WifeBones
## The giant's wife, "거인의 부인" (the owner's: the wise one who made the potions; her husband drank himself into a giant, lost
## himself to the strength of it and locked her in his potion store; made tiny she sits in the hero's ear and tells the way). A woman
## of about forty, 1.65 m, calm and clever: chestnut hair with a streak of silver in a low bun, round brass glasses, a long teal dress,
## a linen apron, a knitted mustard shawl, a belt with three small vials. Newly designed and made here (tools/wife), her body, eyes and
## skin begun from MakeHuman's free ones; hers is an adult's figure and no one else's likeness.
## She has the giant's 57 bones (WifeBones) and is posed by the same words as he (GiantPose, GiantMoves), and like him she is one
## skinned mesh whose bones go to the shader in a uniform. Her clothes were hung on her by a cloth's own reckoning, once for each way
## she holds herself (standing, sitting, a stride with either leg, a storm, her arms forward); how much of each the shader mixes
## follows from her pose. She is built in the giant's size; `make` puts her in the world as big as asked.

const TALL_M := 1.645   # (her height in metres, without her shoes; the model is K times as big)
static var _mesh: Array = []; static var _hair: Array = []; static var _fine := false; static var _sh := {}; static var _body: GiantPose.Body
static func meshes() -> Array:
	if _mesh.is_empty() or _fine != GiantArt.fine():
		_fine = GiantArt.fine(); _mesh = []; _hair = []
		for i in 3: var k := i if _fine or i > 0 else 1; _mesh.push_back(load("res://art/wife/wife_%d.res" % k)); _hair.push_back(load("res://art/wife/wife_hair_%d.res" % k))
	return _mesh
static func body() -> GiantPose.Body:
	if _body == null:
		_body = GiantPose.Body.new(REST, HAND_L, HAND_R, CURL_L, CURL_R, []); _body.reach = REACH; _body.hip = (REST[GiantBones.B_THL] as Vector3) - (REST[0] as Vector3); _body.ball = BALL; _body.heel = HEEL; _body.gaze = [Vector3(0, 0, 1), Vector3(0, 0, 1)]; _body.jaw = 0.0
	return _body

# ---- how she is drawn ----
const VERTEX := """
uniform vec4 bones[171];       // each bone's move from where it lies at rest, three rows of a matrix each
uniform float looks[14];       // how much of each shift: worry, open, round, smile, blink, wide; sitting, a stride with the left leg, with the right, a storm in two moments; arms forward, a storm in two moments
uniform vec2 arms = vec2(0.0); // (arms forward: how far the left one, how far the right one)
uniform float deep_ = 0.45;    // (UNDER)
uniform sampler2D shifts : filter_nearest, repeat_disable;   // for each point that has any: the shift and the change of its lean, one after the other
uniform vec4 gust = vec4(0.0); // what flutters in a storm: which way (in her own space), how far
uniform float clock_ = 0.0;
varying vec3 still;            // where the point lies at rest
uniform ivec3 of_[3];          // where in the table each group's shifts begin, how many a point has, which is the first of `looks` (the table's own "of")
vec3 shift_at(int i) { return texelFetch(shifts, ivec2(i % 1024, i / 1024), 0).xyz; }
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0; vec3 n = NORMAL; vec3 t = TANGENT; vec4 v = vec4(VERTEX, 1.0); still = VERTEX; int g = int(UV2.y + 0.5);
	if (g > 0 && UV2.x > -0.8) {   // (its row: the mesh keeps places in the picture in 65,536 steps and cuts what is left over, here up to 0.57 of a row)
		ivec3 o = of_[g - 1]; int at = o.x + int(UV2.x + 0.78) * o.y * 2;
		for (int i = 0; i < o.y; i++) { float w = looks[o.z + i]; if (g == 3 && i == 0) w = mix(arms.y, arms.x, smoothstep(-3.5, 3.5, still.x)); if (abs(w) > 0.001) { v.xyz += shift_at(at + i * 2) * w; n += shift_at(at + i * 2 + 1) * w; } }
		if (g > 1 && gust.w > 0.0) {   // (the cloth goes in waves that run away from the wind, the more the lower it hangs)
			float low = g == 2 ? smoothstep(26.0, 4.0, still.y) : smoothstep(37.0, 27.0, still.y) * 0.6; float p = dot(v.xyz, gust.xyz) * 0.62 - clock_ * 11.0 + still.x * 0.35; v.xyz += (vec3(0.0, 0.55, 0.0) + gust.xyz * 0.3) * (sin(p) + 0.45 * sin(p * 2.3 + still.x)) * gust.w * low; n -= gust.xyz * cos(p) * gust.w * low * 0.30;
		}
		n = normalize(n); t = normalize(t - n * dot(n, t));
	}
	ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1;
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	//THIN
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n))); TANGENT = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t))); BINORMAL = cross(NORMAL, TANGENT) * bw;
	//UNDER
}
"""
## what is too fine for a shadow map (the lashes and brows, the wire of her glasses) throws none: it lay in dashes on her cheek
const THIN := {"fringe": "if (IN_SHADOW_PASS) v = vec4(0.0, 40.0, 0.0, 1.0);", "cloth": "if (IN_SHADOW_PASS) v = still.y > 37.6 || (COLOR.g > 0.11 && still.y > 34.0) ? vec4(0.0, 40.0, 0.0, 1.0) : v - vec4(n * 0.075, 0.0);"}   # (the cloth's shadow is cast from three millimetres under it: it is the coarser mesh that casts it, and where that stood over the bottom of a fold of the finest one the fold was a black slit, like a cut. Nor does her brooch cast any: with the light from her left it lay on the other shoulder, a round stain)
## what lies under another cloth (the sleeves and shoulders of the dress under the shawl, the skirt under the apron) is counted as
## lying a little deeper than it is drawn (not quite two centimetres; more in the coarser meshes): as she moves, one cloth now and then
## comes a little way through the other
const UNDER := """
	{
		float x_ = abs(still.x); float deep = COLOR.g < 0.0156 ? max(smoothstep(3.6, 4.6, x_) * smoothstep(27.0, 29.0, still.y), smoothstep(6.4, 4.8, x_) * smoothstep(9.0, 11.0, still.y) * smoothstep(27.6, 26.4, still.y) * smoothstep(0.5, 2.0, still.z)) * deep_ : 0.0;
		vec3 e_ = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; vec4 p_ = PROJECTION_MATRIX * vec4(e_, 1.0); vec4 q_ = PROJECTION_MATRIX * vec4(e_.xy, e_.z - deep * length(MODELVIEW_MATRIX[1].xyz), 1.0); POSITION = vec4(p_.xy, q_.z / q_.w * p_.w, p_.w);
	}
"""
## what is about her, for all that shines: from above, from the side, from below, and one bright thing (where, how bright)
const ROOM := """
uniform vec3 up_ = vec3(0.55, 0.50, 0.44); uniform vec3 side_ = vec3(0.20, 0.17, 0.15); uniform vec3 down_ = vec3(0.07, 0.055, 0.045);
uniform vec3 lamp_at = vec3(-0.45, 0.75, 0.50); uniform vec3 lamp_ = vec3(1.6, 1.25, 0.85);
vec3 about(vec3 d, float rough) {
	vec3 c = mix(mix(side_, down_, smoothstep(0.0, 0.7, -d.y)), up_, smoothstep(-0.05 - rough * 0.4, 0.65 + rough * 0.3, d.y)); float k = max(dot(d, normalize(lamp_at)), 0.0); float e = mix(900.0, 14.0, sqrt(rough)); return c + lamp_ * (pow(k, e) * mix(3.2, 0.7, sqrt(rough)) + pow(k, 8.0) * 0.10);
}
bool lost(vec3 v) { float q = dot(v, v); return isnan(q) || isinf(q) || !(q > 0.01 && q < 100.0); }
bool wild(vec3 v) { float q = v.x + v.y + v.z; return isnan(q) || isinf(q) || q < 0.0 || q > 60.0; }   // (where a small thing is seen edge-on and a pixel has several samples, what lies between its points may be no number at all: black specks)
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
"""
const SKIN := """
shader_type spatial;
render_mode cull_back, fog_disabled;
%s
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the surface leans (r, g), and how much it gleams (b)
uniform sampler2D pore_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // the pores: their lean (r, g), and a little colour (b)
uniform vec3 tone = vec3(0.92, 0.90, 0.90);
varying vec4 wet_; varying float hollow_;
%s
void fragment() {
	if (lost(NORMAL) || lost(VIEW) || lost(TANGENT)) discard;
	vec3 k = texture(bump_tex, UV).rgb; vec2 s = (k.rg * 2.0 - 1.0) * 0.8; vec3 base = lin(texture(skin_tex, UV).rgb) * tone; float ao = clamp(COLOR.r, 0.0, 1.0);
	vec2 q = UV * vec2(23.0, 28.1); vec3 p = texture(pore_tex, q).rgb; float near = clamp(1.25 - length(fwidth(q)) * 2.0, 0.0, 1.0); s += (p.rg - 0.5) * 0.30 * near; base *= mix(vec3(1.0), vec3(0.88, 0.83, 0.81) + vec3(0.24, 0.34, 0.38) * p.b, 0.40 * near);
	float z = sqrt(max(1.0 - dot(s, s), 0.02)); vec3 plain = NORMAL; vec3 n = normalize(TANGENT * s.x + BINORMAL * s.y + NORMAL * z); NORMAL = n; float nv = clamp(dot(n, VIEW), 0.0, 1.0);
	base *= mix(vec3(1.0), vec3(0.88, 0.70, 0.62), (1.0 - ao) * 0.7); ROUGHNESS = mix(0.58, 0.34, k.b); AO = mix(0.30, 1.0, ao); AO_LIGHT_AFFECT = 0.35; SPECULAR = 0.42; hollow_ = smoothstep(0.25, 0.85, ao); wet_ = vec4(0.30, 0.15, 0.11, 0.028);
	vec3 out_ = (INV_VIEW_MATRIX * vec4(plain, 0.0)).xyz; vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; float f = 0.028 + 0.6 * pow(1.0 - nv, 5.0);
	BACKLIGHT = base * vec3(0.34, 0.075, 0.035) * smoothstep(0.55, 0.95, ao) * 0.7; ALBEDO = albedo_of(base); EMISSION = albedo_of(about(r, 0.55) * f * hollow_ * 0.55 + base * vec3(0.055, 0.020, 0.012) * about(out_, 1.0) * ao); if (wild(ALBEDO) || wild(EMISSION)) discard;
}
""" + GiantArt.LIGHT
const PARTS := """
shader_type spatial;
render_mode cull_back, fog_disabled;
%s
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // (the iris lies in the skin's picture)
varying vec4 wet_; varying float hollow_;
%s
void fragment() {
	if (lost(NORMAL) || lost(VIEW) || lost(TANGENT) || wild(COLOR.rgb) || isnan(COLOR.a) || UV.x < -0.01 || UV.x > 1.01) discard;   // (small as they are in the picture, an eye's and a tooth's thin triangles gave dots that were no colour at all, and a lens out of focus made black patches of those)
	vec3 base = clamp(COLOR.rgb, 0.0, 1.0); float kind = COLOR.a; hollow_ = 1.0; wet_ = vec4(0.22, 0.09, 0.06, 0.04); ROUGHNESS = 0.24; SPECULAR = 0.5; vec3 em = vec3(0.0); float ao = 0.8; vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz; float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	if (kind > 0.97) {   // an eye: how far from the middle of the pupil; the iris lies a little behind the clear front of it
		float a = UV.x * 3.14159; float w = UV.y * 6.28318; vec2 d = vec2(cos(w), sin(w)) * a; vec3 tv = vec3(dot(VIEW, TANGENT), dot(VIEW, BINORMAL), nv); float ir = 1.0 - smoothstep(0.455, 0.50, a); vec2 m = d / 0.50; float l = length(m); vec3 iris = lin(texture(skin_tex, (vec2(736.0, 1150.0) + (vec2(m.x, -m.y) * 0.5 + 0.5) * 240.0) / vec2(1152.0, 1408.0)).rgb);
		iris *= 0.85 * (1.0 - 0.75 * smoothstep(0.80, 1.0, l)); iris *= 0.75 + 0.7 * smoothstep(0.9, -0.6, m.y * 0.0 + dot(normalize(vec3(d, 0.3)), vec3(0.0, 0.6, 0.2)));
		vec3 white = mix(vec3(0.62, 0.56, 0.52), vec3(0.50, 0.24, 0.19), smoothstep(0.70, 1.35, a) * (0.65 + 0.35 * sin(w * 31.0 + sin(a * 26.0 + w * 9.0) * 1.7))); base = mix(white, iris, ir); ao = COLOR.r; float lid = smoothstep(0.42, 0.05, d.y) * 0.65 + 0.35; base *= lid * mix(0.55, 1.0, ao); ROUGHNESS = 0.05; wet_ = vec4(0.10, 0.05, 0.04, 0.035); em = about(r, 0.02) * (0.022 + 0.5 * pow(1.0 - nv, 5.0)) * lid * smoothstep(0.1, 0.6, ao);
	} else if (kind > 0.89) { base = mix(vec3(dot(base, vec3(0.3, 0.6, 0.1))), base, 0.6) * vec3(0.92, 0.82, 0.68); wet_ = vec4(0.30, 0.22, 0.16, 0.030); ROUGHNESS = 0.30; ao = 0.6; em = base * vec3(1.08, 1.0, 0.90) * dot(mix(side_, up_, 0.35), vec3(0.33)) * 3.6;   // (a tooth; the gums are in the same colours. Lit well: left to the light that comes in between her lips they were as grey as a stone)
	} else { ROUGHNESS = 0.35; ao = 0.4; wet_.w = 0.025; }
	ALBEDO = albedo_of(base); EMISSION = albedo_of(em); AO = ao; AO_LIGHT_AFFECT = 0.35; if (wild(ALBEDO) || wild(EMISSION) || isnan(ao)) discard;
}
""" + GiantArt.LIGHT
## cloth, leather, brass: light that goes a little round a thread, and the down on wool that catches it at the edge
const CLOTH := """
shader_type spatial;
render_mode %s, fog_disabled;
%s
uniform sampler2D wool_tex : filter_linear_mipmap_anisotropic, repeat_enable;   // the weaves: their lean (r, g), how high (b)
uniform sampler2D linen_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D knit_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float glow = 1.0;      // how the vials at her belt shine of themselves
uniform float soft_ = 0.12;    // how gently the light begins (the web's: more so)
varying vec4 fuzz_; varying vec3 shine_;
%s
vec3 woven(sampler2D t, vec2 q, vec2 dx, vec2 dy, out float near) { near = clamp(1.30 - length(abs(dx) + abs(dy)) * 9.0, 0.0, 1.0); return textureGrad(t, q, dx, dy).rgb; }
void fragment() {
	if (lost(NORMAL) || lost(VIEW)) discard;
	int kind = int(COLOR.g * 32.0 + 0.5); float ao = clamp(COLOR.r, 0.0, 1.0); float hem = clamp(COLOR.b, 0.0, 1.0) * 0.06; vec3 base = vec3(0.4); vec2 s = vec2(0.0); float rough = 0.85; float near = 0.0; vec3 em = vec3(0.0); fuzz_ = vec4(0.0); shine_ = vec3(0.02);
	vec3 face = abs(normalize(cross(dFdx(still), dFdy(still)))); vec2 own = face.y > max(face.x, face.z) ? still.xz : face.x > face.z ? still.zy : still.xy; vec2 at = COLOR.a > 0.5 ? UV : own / 25.5; vec2 dx = dFdx(at); vec2 dy = dFdy(at); float side = FRONT_FACING ? 1.0 : -1.0; vec3 N = NORMAL;   // (turned to the eye already)
	
	float big = texture(grain_tex, at * 1.7).b * 0.5 + texture(grain_tex, at * 0.53 + 0.3).b * 0.5;   // (no cloth is dyed quite even)
	if (kind == 0) {   // the dress: wool, teal; along its hem a woven band
		vec3 w = woven(wool_tex, at * 21.0, dx * 21.0, dy * 21.0, near); s = (w.rg - 0.5) * 1.3; base = vec3(0.0135, 0.082, 0.094) * (0.70 + 0.60 * w.b) * (0.80 + 0.40 * big); rough = 0.88; fuzz_ = vec4(vec3(0.030, 0.100, 0.108) * 1.5, 0.32);
		if (COLOR.a > 0.5 && still.y < 10.0 && hem < 0.0599) {
			float u = fract(at.x / 0.0375) - 0.5; float v = hem; float e = max(fwidth(hem), 0.0002); float l1 = smoothstep(e, 0.0, abs(v - 0.0145) - 0.0012) + smoothstep(e, 0.0, abs(v - 0.0480) - 0.0012); float di = abs(u) * 0.0375 + abs(v - 0.0312) * 0.95; float dm = smoothstep(e, 0.0, abs(di - 0.0118) - 0.0011) + smoothstep(e, 0.0, di - 0.0042); float th = clamp(l1 + dm, 0.0, 1.0) * (0.75 + 0.25 * sin(at.x * 4200.0) * near); base = mix(base, vec3(0.42, 0.24, 0.045) * (0.8 + 0.4 * w.b), th); s += vec2(0.0, 0.25) * th; fuzz_.rgb *= 1.0 - 0.6 * th;
		}
		base *= mix(0.72, 1.0, smoothstep(0.0, 0.004, hem));
	} else if (kind == 1) {   // apron, cuffs, collar: linen
		vec3 w = woven(linen_tex, at * 19.0, dx * 19.0, dy * 19.0, near); s = (w.rg - 0.5) * 1.1; base = vec3(0.545, 0.475, 0.372) * (0.80 + 0.40 * w.b) * (0.86 + 0.28 * big); rough = 0.80; fuzz_ = vec4(vec3(0.24, 0.21, 0.17) * 0.6, 0.40);
		if (COLOR.a > 0.5) { float e = max(fwidth(hem), 0.0002); float st = smoothstep(e, 0.0, abs(hem - 0.021) - 0.0007) * step(0.35, fract((at.x + at.y) * 230.0)); base = mix(base, vec3(0.02, 0.12, 0.13), st * 0.85); s.y += 0.5 * smoothstep(0.0022, 0.0, abs(hem - 0.0225)); base *= mix(0.80, 1.0, smoothstep(0.0, 0.003, hem)); }
	} else if (kind == 2) {   // the shawl: knitted, mustard
		vec3 w = woven(knit_tex, at * 13.5, dx * 13.5, dy * 13.5, near); s = (w.rg - 0.5) * 1.7; base = vec3(0.350, 0.190, 0.036) * (0.52 + 0.96 * w.b) * (0.84 + 0.32 * big); rough = 0.92; fuzz_ = vec4(vec3(0.34, 0.20, 0.05) * 1.1, 0.36); float rib = smoothstep(0.030, 0.027, hem); base *= mix(1.0, 0.80 + 0.35 * step(0.5, fract(hem * 160.0)), rib);
	} else if (kind == 3 || kind == 5) {   // belt, boots, their soles
		vec3 g = texture(grain_tex, at * 34.0).rgb; vec3 g2 = texture(grain_tex, at * 9.0 + 0.2).rgb; near = clamp(1.25 - length(fwidth(at * 34.0)) * 2.0, 0.0, 1.0); s = (g.rg - 0.5) * 0.6 * near + (g2.rg - 0.5) * 0.35; base = (kind == 3 ? vec3(0.072, 0.030, 0.013) : vec3(0.020, 0.013, 0.010)) * (0.55 + 0.9 * g2.b); rough = kind == 3 ? 0.42 + 0.2 * g2.b : 0.7; shine_ = vec3(0.045);
	} else if (kind == 4) { vec3 g = texture(grain_tex, at * 11.0).rgb; s = (g.rg - 0.5) * 0.18; base = vec3(0.03, 0.018, 0.006); shine_ = vec3(0.90, 0.60, 0.22) * mix(0.55, 1.0, ao); rough = 0.24 + 0.16 * g.b;
	} else if (kind >= 8 && kind <= 10) { base = kind == 8 ? vec3(0.008, 0.055, 0.62) : kind == 9 ? vec3(0.80, 0.40, 0.02) : vec3(0.05, 0.42, 0.13); float in_ = pow(clamp(dot(N, VIEW), 0.0, 1.0), 1.5); em = base * (0.25 + 0.75 * in_) * 0.9 * glow; rough = 0.08; shine_ = vec3(0.04); }
	else { vec3 g = texture(grain_tex, at * 40.0).rgb; base = vec3(0.30, 0.165, 0.075) * (0.6 + 0.8 * g.b); s = (g.rg - 0.5) * 0.7; rough = 0.82; }
	if (side < 0.0) { base *= kind == 2 ? 0.85 : 0.62; ao *= kind == 2 ? 0.85 : 0.62; }   // (the wrong side of a cloth, away from the light)
	s *= mix(0.25, 1.0, near); vec3 T = TANGENT; vec3 B = BINORMAL;
	if (COLOR.a < 0.5) { T = normalize(cross(N, vec3(0.31, 0.2, 0.93))); B = cross(N, T); }
	vec3 n = normalize(N + T * s.x + B * s.y); NORMAL = n; float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; vec3 out_ = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	vec3 f = shine_ + (1.0 - shine_) * pow(1.0 - nv, 5.0) * (1.0 - rough) * 0.8; em += about(r, rough) * f * (kind == 4 ? 1.0 : 0.55) * smoothstep(0.05, 0.8, ao); em += fuzz_.rgb * about(out_, 1.0) * pow(1.0 - nv, 3.0) * ao * 0.9; if (kind == 2) em += base * (side < 0.0 ? about(-out_, 1.0) + about(out_, 1.0) * 0.5 : about(out_, 1.0) * 0.55) * vec3(0.62, 0.50, 0.42);   // (what light comes through a knitted thing: behind her neck it stood open like a black hole, and the hollows of its folds were as if drawn in ink)
	base *= mix(vec3(0.55, 0.56, 0.60), vec3(1.0), ao); ROUGHNESS = rough; AO = mix(0.18, 1.0, ao); AO_LIGHT_AFFECT = 0.40; SPECULAR = 0.4; ALBEDO = albedo_of(base); EMISSION = albedo_of(em); if (wild(ALBEDO) || wild(EMISSION) || lost(n)) discard;
}
void light() {
	float nl = dot(NORMAL, LIGHT); float l = clamp(nl, 0.0, 1.0); float at = ATTENUATION; float d = mix(l * smoothstep(0.0, soft_, l), pow(clamp((nl + 0.22) / 1.22, 0.0, 1.0), 1.6), clamp(fuzz_.a, 0.0, 1.0));
	DIFFUSE_LIGHT += d * at * LIGHT_COLOR / PI; vec3 h = normalize(VIEW + LIGHT); float nh = clamp(dot(NORMAL, h), 0.0, 1.0); float vh = max(dot(VIEW, h), 0.0); float nv = max(dot(NORMAL, VIEW), 0.06); float a = ROUGHNESS * ROUGHNESS; float a2 = a * a; float q = nh * nh * (a2 - 1.0) + 1.0;
	float k = (a + 1.0) * 0.5; k = k * k * 0.5; vec3 f = shine_ + (1.0 - shine_) * pow(clamp(1.0 - vh, 0.0, 1.0), 5.0) * (1.0 - ROUGHNESS); SPECULAR_LIGHT += min(a2 / (PI * q * q) * 0.25 / ((nv * (1.0 - k) + k) * (l * (1.0 - k) + k)) * f * l * at * LIGHT_COLOR * 1.4, vec3(9.0));
	float sn = sqrt(max(1.0 - nh * nh, 0.0)); SPECULAR_LIGHT += fuzz_.rgb * pow(sn, 2.6) * 0.73 / (4.0 * max(l + nv - l * nv, 0.08)) * smoothstep(0.0, 0.25, l) * at * LIGHT_COLOR * 0.9;
}
"""
const GLASS := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
%s
%s
void fragment() {
	if (lost(NORMAL) || lost(VIEW)) discard;
	int kind = int(COLOR.g * 32.0 + 0.5); vec3 n = NORMAL; float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; float f = 0.04 + 0.96 * pow(1.0 - nv, 5.0); vec3 c = about(r, 0.03) * f; bool lens = kind == 7; float a = lens ? clamp(f * 0.40, 0.0, 0.30) : clamp(0.06 + pow(1.0 - nv, 2.5) * 0.55, 0.0, 0.8);
	ALBEDO = albedo_of(vec3(0.01)); EMISSION = albedo_of((lens ? c * 0.35 : c * 0.9 + vec3(0.010, 0.014, 0.013)) / max(a, 0.02)); ALPHA = a; ROUGHNESS = 0.06; SPECULAR = 0.5; if (wild(EMISSION) || isnan(a)) discard;
}
void light() { vec3 h = normalize(VIEW + LIGHT); SPECULAR_LIGHT += min(pow(max(dot(NORMAL, h), 0.0), 700.0) * 6.0 * ATTENUATION * LIGHT_COLOR, vec3(9.0)); }
"""
## her hair: strips of strands (their picture: how bright, how deep, a number each, where there is any); the gleam goes along them in two
## parts, the second in their own colour. Twice over: what is solid of them, then their soft ends
const HAIR := """
shader_type spatial;
render_mode cull_disabled, fog_disabled, %s;
#define %s
uniform sampler2D hair_tex : filter_linear_mipmap_anisotropic, repeat_disable;
%s
uniform vec4 gust = vec4(0.0); uniform float clock_ = 0.0; uniform float coarse = 0.0;   // coarse: 낮음, where nothing smooths an edge
%s
varying vec3 way_; varying vec4 col_;
void vertex() {
#ifdef BLOWN
	if (IN_SHADOW_PASS && UV.x > 0.370 && UV.x < 0.519) VERTEX = vec3(0.0, 1.4, -0.4);   // (single hairs and the locks that have come free: too fine for a shadow map, theirs lay in dashes across her cheek like a scar)
	float out_ = smoothstep(2.9, 4.2, length(VERTEX - vec3(0.0, 1.4, -0.4))) + smoothstep(-0.2, -1.4, VERTEX.y) * 0.6; VERTEX += gust.xyz * gust.w * out_ * (1.0 + 0.6 * sin(clock_ * 13.0 + VERTEX.x * 2.0 + VERTEX.y * 3.0));
#endif
}
void fragment() {
	if (lost(NORMAL) || lost(VIEW) || lost(TANGENT) || UV.x < -0.01 || UV.x > 1.01 || UV.y < -0.05 || UV.y > 1.05) discard;
	vec4 col = clamp(COLOR, 0.0, 1.0); vec2 at = UV; vec4 s = texture(hair_tex, at); float a = s.a; float thin_ = 1.0;   // (thin_: how much of a gleam)
#ifdef FRINGE
	a *= UV.y < 0.5 ? 1.0 : still.y < 39.70 ? 0.55 : 0.85;   // (her brows lie in the upper half of the picture, her lashes in the lower: the lower lid's thinner)
#endif
	float far_ = clamp(length(fwidth(UV * vec2(1536.0, 1024.0))) * 0.35 - 0.3, 0.0, 1.0); a = clamp(a * (1.0 + far_ * 0.6), 0.0, 1.0);
#ifdef BLOWN
	if (coarse > 0.5 && at.x > 0.370 && at.x < 0.519 && fwidth(UV.x) * 1536.0 > 1.3) discard;   // (a single hair thinner than a dot of the screen falls apart into black ones there: none of it then)
#endif
#ifdef SOLID
	if (a < 0.52) discard;
#else
	if (a >= 0.52 || a < 0.02) discard; ALPHA = a / 0.52 * 0.9;
#endif
#ifdef FRINGE
	bool brow = UV.y < 0.5; float hairs = sin(dot(UV, vec2(620.0, 1500.0)) + 2.0 * sin(UV.x * 210.0)); vec3 base = (brow ? vec3(0.066, 0.031, 0.0175) : vec3(0.008, 0.005, 0.004)) * (1.0 + 0.35 * hairs); if (brow) a *= 0.74 + 0.16 * hairs; float ao = 0.12; float hoar = 0.0;   // (ao: hardly any gleam on these)
#else
	float root_ = smoothstep(0.0, 0.16, UV.y); bool line_ = UV.x > 0.296 && UV.x < 0.519 || UV.x > 0.593;   // (line_: the thin hairs of the hairline, which the light goes through; the thick ones are dark at their roots)
	thin_ = line_ ? mix(0.15, 1.0, root_) : 1.0; float hoar = col.g; float ao = col.r * mix(0.40, 1.0, s.g) * mix(line_ ? 0.62 : 0.42, 1.0, root_);
	 vec3 base = mix(vec3(0.036, 0.0145, 0.0070), vec3(0.128, 0.056, 0.0245), clamp(col.b * 0.55 + s.b * 0.55 - 0.05, 0.0, 1.0)) * (0.55 + 0.70 * s.r); if (line_) base *= 1.0 + 0.25 * (1.0 - root_); float grey = smoothstep(0.20, 0.62, hoar * 0.95 + (s.b - 0.5) * 0.9) * step(0.02, hoar); base = mix(base, vec3(0.43, 0.42, 0.405) * (0.36 + 0.88 * s.r), grey); hoar = grey;
#endif
	vec3 n = NORMAL; vec3 T = TANGENT - n * dot(n, TANGENT); float tl_ = dot(T, T); T = tl_ > 0.0001 ? T / sqrt(tl_) : normalize(cross(n, vec3(0.31, 0.2, 0.93))); way_ = normalize(T + n * (s.b - 0.5) * 0.22); col_ = vec4(mix(base * 3.2 + 0.02, vec3(0.75), hoar), (ao < 0.2 ? 0.10 : mix(0.25, 1.0, ao)) * thin_);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; vec3 out_ = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz; float tv = dot(way_, VIEW); float gl = pow(max(1.0 - tv * tv, 0.0), 6.0);
	ALBEDO = albedo_of(base); EMISSION = albedo_of(about(r, 0.45) * gl * 0.045 * col_.a + col_.rgb * about(out_, 1.0) * 0.05 * col_.a); AO = mix(0.10, 1.0, ao); AO_LIGHT_AFFECT = 0.55; ROUGHNESS = 0.5; SPECULAR = 0.3;
#ifdef FRINGE
	AO = 1.0;
#endif
	if (wild(ALBEDO) || wild(EMISSION) || lost(way_) || isnan(a)) discard;

}
void light() {
	float nl = dot(NORMAL, LIGHT); float tl = dot(way_, LIGHT); float sl = sqrt(max(1.0 - tl * tl, 0.0)); float wrap = clamp((nl + 0.35) / 1.35, 0.0, 1.0); DIFFUSE_LIGHT += mix(wrap * wrap, wrap * sl, 0.5) * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT); vec3 t1 = normalize(way_ + NORMAL * 0.10); vec3 t2 = normalize(way_ - NORMAL * 0.16); float h1 = dot(t1, h); float h2 = dot(t2, h); float s1 = pow(max(1.0 - h1 * h1, 0.0), 70.0); float s2 = pow(max(1.0 - h2 * h2, 0.0), 16.0); SPECULAR_LIGHT += (s1 * vec3(0.10) + s2 * col_.rgb * 0.24) * wrap * col_.a * ATTENUATION * LIGHT_COLOR;
}
"""
static func shader(which: String) -> Shader:
	if not _sh.has(which):
		var s := Shader.new(); var v := VERTEX.replace("//THIN", THIN.get(which.trim_suffix("_soft"), "")); var r := Gfx.ALBEDO_GLSL + ROOM
		match which:
			"skin": s.code = (SKIN % [v, r]).replace("vec3(40.0)", "vec3(9.0)")   # (no glint brighter than white needs: a lens out of focus makes a blot of whatever is, and she stands a centimetre tall before one)
			"parts": s.code = (PARTS % [v, r]).replace("vec3(40.0)", "vec3(9.0)")
			"cloth": s.code = CLOTH % ["cull_disabled", v.replace("//UNDER", UNDER), r]
			"glass": s.code = GLASS % [v, r]
			"fringe", "fringe_soft": s.code = _strands(which, "FRINGE", v, r)
			_: s.code = _strands(which, "BLOWN", "", r)
		s.code = s.code.replace("SPECULAR_AMOUNT", "1.6"); _sh[which] = s
	return _sh[which]
static func _strands(which: String, kind: String, v: String, r: String) -> String:
	var soft := which.ends_with("_soft"); var c := HAIR % ["blend_mix, depth_draw_never, shadows_disabled" if soft else "depth_draw_opaque", kind + ("\n#define SOFT" if soft else "\n#define SOLID"), r, v]
	if kind == "FRINGE": c = c.replace(c.substr(c.rfind("void vertex()"), c.find("void fragment()") - c.rfind("void vertex()")), "").replace("uniform vec4 gust = vec4(0.0); uniform float clock_ = 0.0; uniform float coarse = 0.0;   // coarse: 낮음, where nothing smooths an edge\n", "")
	return c

const NEAR_R := 3.4; const MID_R := 9.0   # (metres from the lens to her, she 1.65 m tall, seen at 40 degrees: the finest mesh, the middle one)
## her, standing at the origin of `parent`; as tall as `tall` of its metres
static func make(parent: Node3D, tall := TALL_M) -> Rig:
	var r := Rig.new(); r.root = Node3D.new(); r.root.name = "Wife"; parent.add_child(r.root); r.root.scale = Vector3.ONE * (tall / (TALL_M * K)); r.tall = tall; meshes(); var sh: Texture2D = load("res://art/wife/wife_shifts%s.res" % ("" if _fine else "_s")); var pics := {}
	for nm: String in ["skin", "bump", "hair", "wool", "linen", "knit"]: pics[nm + "_tex"] = Gfx.pic("res://art/wife/wife_%s.webp" % nm)
	pics["pore_tex"] = Gfx.pic("res://art/giant/giant_pore.webp"); pics["grain_tex"] = pics["pore_tex"]
	var need := {"skin": ["skin_tex", "bump_tex", "pore_tex"], "parts": ["skin_tex"], "fringe": ["hair_tex"], "cloth": ["wool_tex", "linen_tex", "knit_tex", "grain_tex"], "glass": [], "fringe_soft": ["hair_tex"], "hair": ["hair_tex"], "hair_soft": ["hair_tex"]}
	for nm: String in need:
		var m := ShaderMaterial.new(); m.shader = shader(nm); m.set_shader_parameter("soft_", 0.12 if Gfx.fplus else 0.34)
		for t: String in need[nm]: m.set_shader_parameter(t, pics[t])
		if not nm.begins_with("hair"): m.set_shader_parameter("shifts", sh); m.set_shader_parameter("of_", sh.get_meta("of")); r.mats.push_back(m)
		else: r.locks.push_back(m); m.set_shader_parameter("coarse", float(not _fine))
	r.mats[2].next_pass = r.mats[5]; r.locks[0].next_pass = r.locks[1]; r.mats[5].render_priority = 1; r.mats[4].render_priority = 2; r.locks[1].render_priority = 1
	for i in 4:   # (the last: what casts her shadow)
		var mi := MeshInstance3D.new(); mi.name = ["Near", "Middle", "Far", "Shade"][i]; mi.mesh = _mesh[[0, 1, 2, 1][i]]; mi.custom_aabb = AABB(Vector3(-50, -30, -60), Vector3(100, 100, 120)); mi.visible = i == 3
		for s in mi.mesh.get_surface_count(): mi.set_surface_override_material(s, r.mats[s])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if i == 3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.root.add_child(mi); r.mis.push_back(mi)
	r.head = Node3D.new(); r.head.name = "Head"; r.root.add_child(r.head)
	for i in 4:
		var mi := MeshInstance3D.new(); mi.name = ["Hair", "HairMiddle", "HairFar", "HairShade"][i]; mi.mesh = _hair[[0, 1, 2, 2][i]]; mi.set_surface_override_material(0, r.locks[0]); mi.visible = i == 3
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if i == 3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.head.add_child(mi); r.hairs.push_back(mi)
	r.setup(); return r

class Rig extends GiantArt.Rig:
	var head: Node3D; var hairs: Array[MeshInstance3D] = []; var locks: Array[ShaderMaterial] = []; var tall := TALL_M
	var arms_ := Vector2.ZERO; var storm := 0.0; var wind := Vector3(0.28, 0.0, -1.0).normalized()   # (how hard it blows at her, and which way, in her own space)
	func _init() -> void: pose = GiantPose.new(WifeArt.body())
	func setup() -> void: rows.resize(N57 * 3); pose.solve(); show_lod(0); upload()
	func show_lod(i: int) -> void:
		if i == lod: return
		lod = i
		for k in 3: mis[k].visible = k == i; hairs[k].visible = k == i
		mats[3].set_shader_parameter("deep_", [0.45, 0.9, 1.4][i])
	func frame(dt: float, eye := Vector3.INF, fov := 40.0) -> void:   # (the narrower the lens looks the nearer she is)
		clock += dt; pose.solve()
		if eye != Vector3.INF: var d := eye.distance_to(root.global_transform * pose.P[GiantBones.B_CHEST]) * tan(deg_to_rad(fov * 0.5)) / 0.364 * TALL_M / tall; show_lod(maxi(least, 0 if d < NEAR_R else 1 if d < MID_R else 2))
		upload()
	func upload() -> void:
		var P := pose.P; var G := pose.G; mix_ = looks.duplicate(); mix_.append_array(hung())
		for b in N57: var g := G[b]; var q: Vector3 = WifeBones.REST[b]; var t := P[b] - g * q; var i := b * 3; rows[i] = Vector4(g.x.x, g.y.x, g.z.x, t.x); rows[i + 1] = Vector4(g.x.y, g.y.y, g.z.y, t.y); rows[i + 2] = Vector4(g.x.z, g.y.z, g.z.z, t.z)
		var gs := Vector4(wind.x, wind.y, wind.z, storm * 0.9)
		for m in mats: m.set_shader_parameter("bones", rows); m.set_shader_parameter("looks", mix_); m.set_shader_parameter("gust", gs); m.set_shader_parameter("clock_", clock); m.set_shader_parameter("arms", arms_)
		head.transform = Transform3D(G[GiantBones.B_HEAD], P[GiantBones.B_HEAD]); var w := G[GiantBones.B_HEAD].transposed() * wind
		for m in locks: m.set_shader_parameter("gust", Vector4(w.x, w.y, w.z, storm * 0.8)); m.set_shader_parameter("clock_", clock)
	## how her clothes lie: by how far her thighs are lifted, how far her arms are before her, and how it blows
	func hung() -> PackedFloat32Array:
		var h := pose.G[0].transposed(); var up := [0.0, 0.0]; var ch := pose.G[GiantBones.B_CHEST].transposed(); var arm := [0.0, 0.0]
		for s in 2:
			var b: Array = GiantPose.LIMB[2 + s]; var d := h * (pose.P[b[1]] - pose.P[b[0]]); up[s] = atan2(d.z, -d.y) - THIGH0; var a: Array = GiantPose.LIMB[s]; var e := ch * (pose.P[a[1]] - pose.P[a[0]]); arm[s] = clampf((atan2(e.z, maxf(-e.y, 0.2)) - ARM0) / 0.873, 0.0, 1.12)
		var sit := clampf(minf(up[0], up[1]) / 1.501, 0.0, 1.0); var step := clampf((up[0] - up[1]) / 0.733, -1.25, 1.25) * (1.0 - sit); var sw := 0.5 + 0.5 * sin(clock * 4.3) * (0.7 + 0.3 * sin(clock * 1.7)); var bl := storm * (1.0 - sit)
		arms_ = Vector2(arm[0], arm[1]) * (1.0 - bl)
		return PackedFloat32Array([sit, maxf(step, 0.0) * (1.0 - bl), maxf(-step, 0.0) * (1.0 - bl), bl * (1.0 - sw), bl * sw, (arms_.x + arms_.y) * 0.5, bl * (1.0 - sw), bl * sw])
	const N57 := 57
	const THIGH0 := 0.0783; const ARM0 := -0.0628   # (how far a thigh and an upper arm lean forward as she stands)
	func at(b: int, rest: Vector3) -> Vector3: return root.transform * (pose.P[b] + pose.G[b] * (rest - (WifeBones.REST[b] as Vector3)))   # (WifeBones: plain REST is the giant's in here)
	## what stands about her, for all of her that shines: the light from above, from the side, from below; where its brightest thing is, and that
	func room(up: Vector3, side: Vector3, down: Vector3, lamp_at := Vector3.ZERO, lamp := Vector3.ZERO) -> void:
		for m: ShaderMaterial in mats + locks:
			m.set_shader_parameter("up_", up); m.set_shader_parameter("side_", side); m.set_shader_parameter("down_", down)
			if lamp_at != Vector3.ZERO: m.set_shader_parameter("lamp_at", lamp_at); m.set_shader_parameter("lamp_", lamp)
