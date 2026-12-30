class_name GiantMan
extends GiantBones
## The giant as the man he was: the husband of the woman who made the potions (WifeArt), before he drank the growing one to its last
## drop (GiantSecret's past). The same man to be known again: the giant's own body and face (GiantArt), posed by the same words
## (GiantPose, GiantMoves), but slimmer (ManBones.THIN), warmer of skin, with short brown hair and a short beard, in a linen shirt
## with its sleeves rolled up, braces, wool trousers and a belt. What the clothes cover of him is not drawn. He is as big as the
## giant is: the past is filmed at the giant's own scale, his wife made as big beside him.
## The clothes were sewn on his body and hung by a cloth's own reckoning (tools/man/man.py); the hair is MakeHuman's (CC0).

const HEAD_K := 1.08   # (the giant's head is small on him; a man's is not)
static var _sh := {}; static var _mesh: Array = []; static var _fine := false

const VERTEX := """
uniform vec4 bones[231];       // each bone's move from where it lies at rest, three rows of a matrix each
varying vec3 still;            // where the point lies at rest
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0; vec4 v = vec4(VERTEX, 1.0); still = VERTEX; ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1;
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); NORMAL = normalize(vec3(dot(r0.xyz, NORMAL), dot(r1.xyz, NORMAL), dot(r2.xyz, NORMAL))); TANGENT = normalize(vec3(dot(r0.xyz, TANGENT), dot(r1.xyz, TANGENT), dot(r2.xyz, TANGENT))); BINORMAL = cross(NORMAL, TANGENT) * bw; kind_ = int(COLOR.g * 32.0 + 0.5);
}
"""
## his shirt (off-white linen), his trousers (dark brown wool), his braces, his buttons of horn; belt and brass are as hers
const KINDS := """	else if (kind == 12) { vec3 w = woven(linen_tex, at * 21.0, dx * 21.0, dy * 21.0, near); s = (w.rg - 0.5) * 0.9; base = vec3(0.600, 0.545, 0.440) * (0.82 + 0.36 * w.b) * (0.88 + 0.24 * big); rough = 0.82; fuzz_ = vec4(vec3(0.24, 0.22, 0.18) * 0.6, 0.42); }
	else if (kind == 13) { vec3 w = woven(wool_tex, at * 19.0, dx * 19.0, dy * 19.0, near); s = (w.rg - 0.5) * 1.3; base = vec3(0.046, 0.030, 0.021) * (0.66 + 0.68 * w.b) * (0.80 + 0.40 * big); rough = 0.90; fuzz_ = vec4(vec3(0.075, 0.055, 0.042) * 1.4, 0.32); }
	else if (kind == 14) { vec3 g = texture(grain_tex, at * 34.0).rgb; vec3 g2 = texture(grain_tex, at * 9.0 + 0.2).rgb; near = clamp(1.25 - length(fwidth(at * 34.0)) * 2.0, 0.0, 1.0); s = (g.rg - 0.5) * 0.6 * near + (g2.rg - 0.5) * 0.35; base = vec3(0.108, 0.036, 0.015) * (0.55 + 0.9 * g2.b); rough = 0.46 + 0.2 * g2.b; shine_ = vec3(0.045); }
	else if (kind == 15) { base = vec3(0.060, 0.034, 0.018); rough = 0.30; shine_ = vec3(0.05); }
"""
## what of him shows: his head and his throat down to the collar, his arms from the rolled sleeves on, his feet; and on these the hair cropped
## close on his jaw and at the edge of the hair above, and warmer blood than the giant has
const SHOWN := """
	vec3 mq = still / 23.80; float mt = abs(atan(mq.x, mq.z - 0.045)) * 57.29578; float line_ = 1.508 + 0.084 * smoothstep(10.0, 92.0, mt) - 0.030 * smoothstep(100.0, 170.0, mt); vec3 am = vec3(abs(mq.x), mq.yz) - vec3(0.3211, 1.1728, -0.0129); vec3 fd = vec3(0.1168, -0.9443, 0.3083); float fa = dot(am, fd); vec3 ud = vec3(0.4042, -0.8965, -0.1812); float ua = dot(am, ud);
	bool shown = (mq.y > line_ - 0.030 && (mq.y > 1.600 || (mq.y > 1.545 && mq.z > 0.06) || length(mq.xz - vec2(0.0, 0.045)) < 0.15)) || (fa > 0.0 && length(am - fd * fa) < 0.16) || (ua > -0.072 && ua < 0.06 && length(am - ud * ua) < 0.10) || mq.y < 0.13; if (!shown) discard;
"""
## and behind his collar, under his shirt and in his rolled sleeves he is drawn in by eight millimetres, so that no arm he lifts or bends brings his skin through the linen
const TUCKED := """	{ vec3 mq = still / 23.80; float mt = abs(atan(mq.x, mq.z - 0.045)) * 57.29578; float line_ = 1.508 + 0.084 * smoothstep(10.0, 92.0, mt) - 0.030 * smoothstep(100.0, 170.0, mt); v.xyz -= n * 0.20 * smoothstep(0.070, 0.030, mq.y - line_) * step(1.45, mq.y); vec3 am = vec3(abs(mq.x), mq.yz) - vec3(0.3211, 1.1728, -0.0129); vec3 ud = vec3(0.4042, -0.8965, -0.1812); float ua = dot(am, ud); v.xyz -= n * 0.20 * smoothstep(-0.038, -0.056, ua) * step(-0.12, ua) * step(length(am - ud * ua), 0.10); }
	ivec4 b = ivec4(CUSTOM0 + 0.5);"""
const BEARD := """
	{ float ma = abs(atan(mq.x, mq.z - 0.075)) * 57.29578; float h1 = texture(pore_tex, vec2(ma * 0.055, mq.y * 9.0)).b; float h2 = texture(pore_tex, vec2(ma * 0.21 + mq.y * 3.0, mq.y * 23.0)).b; float hairs_ = h1 * 0.45 + h2 * 0.55;
	  float up_ = MOUTH + 0.019 - 0.016 * smoothstep(9.0, 26.0, ma) + 0.010 * smoothstep(40.0, 62.0, ma) + 0.050 * smoothstep(62.0, 84.0, ma); vec2 lp = vec2(mq.x / 0.027, (mq.y - MOUTH) / 0.0078); float lips_ = 1.0 - smoothstep(0.80, 1.20, length(lp));
	  float bd = smoothstep(0.009, -0.013, mq.y - up_ - (hairs_ - 0.5) * 0.016) * smoothstep(-0.012, 0.012, mq.y + (hairs_ - 0.5) * 0.02 - (MOUTH - 0.064 + max(0.165 - mq.z, 0.0) * 0.48)) * (1.0 - smoothstep(86.0, 97.0, ma)) * (1.0 - lips_) * step(0.02, mq.z) * (1.0 - inside);
	  base = mix(base, vec3(0.046, 0.0225, 0.0130) * (0.70 + 0.60 * hairs_), bd * (0.80 + 0.16 * smoothstep(0.35, 0.65, hairs_)));
	  k.b *= 1.0 - 0.9 * bd;
	  float sock = (1.0 - smoothstep(0.35, 1.25, length(vec2((abs(mq.x) - 0.035) / 0.034, (mq.y - BROW + 0.016) / 0.024)))) * step(0.08, mq.z) * (1.0 - inside); base = mix(base, vec3(0.50, 0.285, 0.205), sock * 0.50);   // (the giant's eyes lie in shadow, sleepless; his do not)
	  float cap = smoothstep(CROWN - 0.010, CROWN + 0.012, mq.y + (mq.z - 0.12) * 0.55 + (hairs_ - 0.5) * 0.010); base = mix(base, vec3(0.020, 0.0100, 0.0060), cap * 0.94); base = mix(base, base * vec3(0.92, 0.60, 0.55), lips_ * 0.55 * (1.0 - inside) * step(0.02, mq.z));
	  float brow_ = (1.0 - smoothstep(0.55, 1.05, length(vec2((abs(mq.x) - 0.036) / 0.026, (mq.y - BROW + (abs(mq.x) - 0.036) * 0.10) / 0.0075)))) * step(0.08, mq.z); base = mix(base, vec3(0.030, 0.0145, 0.0085) * (0.6 + 0.8 * h2), brow_ * 0.80 * (1.0 - inside)); }
"""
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
	int kind = kind_; float ao = clamp(COLOR.r, 0.0, 1.0); float hem = clamp(COLOR.b, 0.0, 1.0) * 0.06; vec3 base = vec3(0.4); vec2 s = vec2(0.0); float rough = 0.85; float near = 0.0; vec3 em = vec3(0.0); fuzz_ = vec4(0.0); shine_ = vec3(0.02);
	vec3 face = abs(normalize(cross(dFdx(still), dFdy(still)))); vec2 own = face.y > max(face.x, face.z) ? still.xz : face.x > face.z ? still.zy : still.xy; vec2 at = COLOR.a > 0.5 ? UV : own / 25.5; vec2 dx = dFdx(at); vec2 dy = dFdy(at); float side = FRONT_FACING ? 1.0 : -1.0; vec3 plain = sane(NORMAL, VERTEX, VIEW); vec3 N = plain;   // (turned to the eye already)
	
	float big = texture(grain_tex, at * 1.7).b * 0.5 + texture(grain_tex, at * 0.53 + 0.3).b * 0.5;   // (no cloth is dyed quite even)
	if (kind == 3 || kind == 5) {   // belt, boots, their soles
		vec3 g = texture(grain_tex, at * 34.0).rgb; vec3 g2 = texture(grain_tex, at * 9.0 + 0.2).rgb; near = clamp(1.25 - length(fwidth(at * 34.0)) * 2.0, 0.0, 1.0); s = (g.rg - 0.5) * 0.6 * near + (g2.rg - 0.5) * 0.35; base = (kind == 3 ? vec3(0.072, 0.030, 0.013) : vec3(0.020, 0.013, 0.010)) * (0.55 + 0.9 * g2.b); rough = kind == 3 ? 0.42 + 0.2 * g2.b : 0.7; shine_ = vec3(0.045);
	} else if (kind == 4) { vec3 g = texture(grain_tex, at * 11.0).rgb; s = (g.rg - 0.5) * 0.18; base = vec3(0.03, 0.018, 0.006); shine_ = vec3(0.90, 0.60, 0.22) * mix(0.55, 1.0, ao); rough = 0.24 + 0.16 * g.b;
	}
	else { vec3 g = texture(grain_tex, at * 40.0).rgb; base = vec3(0.30, 0.165, 0.075) * (0.6 + 0.8 * g.b); s = (g.rg - 0.5) * 0.7; rough = 0.82; }
	if (side < 0.0) { base *= kind == 2 ? 0.85 : 0.62; ao *= kind == 2 ? 0.85 : 0.62; }   // (the wrong side of a cloth, away from the light)
	s *= mix(0.25, 1.0, near); vec3 T = TANGENT; vec3 B = BINORMAL;
	if (COLOR.a < 0.5) { T = normalize(cross(N, vec3(0.31, 0.2, 0.93))); B = cross(N, T); }
	vec3 n = normalize(N + T * s.x + B * s.y); if (lost(n)) n = plain; NORMAL = n; float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; vec3 out_ = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	vec3 f = shine_ + (1.0 - shine_) * pow(1.0 - nv, 5.0) * (1.0 - rough) * 0.8; em += about(r, rough) * f * (kind == 4 ? 1.0 : 0.55) * smoothstep(0.05, 0.8, ao); em += fuzz_.rgb * about(out_, 1.0) * pow(1.0 - nv, 3.0) * ao * 0.9; if (kind == 2) em += base * (side < 0.0 ? about(-out_, 1.0) + about(out_, 1.0) * 0.5 : about(out_, 1.0) * 0.55) * vec3(0.62, 0.50, 0.42);   // (what light comes through a knitted thing: behind her neck it stood open like a black hole, and the hollows of its folds were as if drawn in ink)
	base *= mix(vec3(0.55, 0.56, 0.60), vec3(1.0), ao); ROUGHNESS = rough; AO = mix(0.18, 1.0, ao); AO_LIGHT_AFFECT = 0.40; SPECULAR = 0.4; ALBEDO = albedo_of(base); EMISSION = albedo_of(em); if (wild(ALBEDO)) ALBEDO = albedo_of(vec3(0.10)); if (wild(EMISSION)) EMISSION = vec3(0.0);
}
void light() {
	float nl = dot(NORMAL, LIGHT); float l = clamp(nl, 0.0, 1.0); float at = ATTENUATION; float d = mix(l * smoothstep(0.0, soft_, l), pow(clamp((nl + 0.22) / 1.22, 0.0, 1.0), 1.6), clamp(fuzz_.a, 0.0, 1.0));
	DIFFUSE_LIGHT += d * at * LIGHT_COLOR / PI; vec3 h = normalize(VIEW + LIGHT); float nh = clamp(dot(NORMAL, h), 0.0, 1.0); float vh = max(dot(VIEW, h), 0.0); float nv = max(dot(NORMAL, VIEW), 0.06); float a = ROUGHNESS * ROUGHNESS; float a2 = a * a; float q = nh * nh * (a2 - 1.0) + 1.0;
	float k = (a + 1.0) * 0.5; k = k * k * 0.5; vec3 f = shine_ + (1.0 - shine_) * pow(clamp(1.0 - vh, 0.0, 1.0), 5.0) * (1.0 - ROUGHNESS); SPECULAR_LIGHT += min(a2 / (PI * q * q) * 0.25 / ((nv * (1.0 - k) + k) * (l * (1.0 - k) + k)) * f * l * at * LIGHT_COLOR * 1.4, vec3(9.0));
	float sn = sqrt(max(1.0 - nh * nh, 0.0)); SPECULAR_LIGHT += fuzz_.rgb * pow(sn, 2.6) * 0.73 / (4.0 * max(l + nv - l * nv, 0.08)) * smoothstep(0.0, 0.25, l) * at * LIGHT_COLOR * 0.9;
}
"""
## his hair: strips of strands (their picture: how bright, how deep, a number each, where there is any); the gleam goes along them in two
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
	vec3 n = normalize(NORMAL); vec3 T = TANGENT - n * dot(n, TANGENT); float tl_ = dot(T, T); T = tl_ > 0.0001 ? T / sqrt(tl_) : normalize(cross(n, vec3(0.31, 0.2, 0.93))); way_ = normalize(T + n * (s.b - 0.5) * 0.22); col_ = vec4(mix(base * 3.2 + 0.02, vec3(0.75), hoar), (ao < 0.2 ? 0.10 : mix(0.25, 1.0, ao)) * thin_);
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
static func _strands(which: String, r: String) -> String: var soft := which.ends_with("_soft"); return HAIR % ["blend_mix, depth_draw_never, shadows_disabled" if soft else "depth_draw_opaque", "BLOWN" + ("\n#define SOFT" if soft else "\n#define SOLID"), r, ""]
## the giant's skin is weathered in patches; his was a man's who lived indoors
const CALM := "vec3 base = lin(texture(skin_tex, UV).rgb); { vec3 calm_ = lin(textureLod(skin_tex, UV, 5.0).rgb); base = calm_ * pow(max(base, vec3(0.0005)) / max(calm_, vec3(0.002)), vec3(0.38)); s *= 0.82; }"
static func shader(which: String) -> Shader:
	if not _sh.has(which):
		var s := Shader.new(); var r := Gfx.ALBEDO_GLSL + WifeArt.ROOM
		match which:
			"skin": s.code = (GiantArt.SKIN % [GiantArt.VERTEX.replace("	ivec4 b = ivec4(CUSTOM0 + 0.5);", TUCKED), Gfx.ALBEDO_GLSL]).replace("//ASH\n", SHOWN).replace("vec3 base = lin(texture(skin_tex, UV).rgb);", CALM).replace("	vec3 ember = vec3(0.0);\n", BEARD.replace("MOUTH", "1.6365").replace("CROWN", "1.802").replace("BROW", "1.7365") + "	vec3 ember = vec3(0.0);\n")
			"cloth": var c := CLOTH; var k := c.find("	else { vec3 g = texture(grain_tex, at * 40.0)"); s.code = (c.substr(0, k) + KINDS + c.substr(k)) % ["cull_disabled", WifeArt.KIND + VERTEX, r]
			_: s.code = _strands(which, r).replace(" * mix(0.42, 1.0, smoothstep(0.0, 0.16, UV.y))", "").replace("vec3(0.036, 0.0145, 0.0070), vec3(0.128, 0.056, 0.0245)", "vec3(0.0135, 0.0066, 0.0038), vec3(0.066, 0.0315, 0.0165)").replace("(0.55 + 0.70 * s.r)", "(0.30 + 1.15 * s.r)").replace("s1 * vec3(0.10) + s2 * col_.rgb * 0.24", "s1 * vec3(0.022) + s2 * col_.rgb * 0.11").replace("about(r, 0.45) * gl * 0.045", "about(r, 0.45) * gl * 0.016")
		s.code = s.code.replace("SPECULAR_AMOUNT", "1.6"); _sh[which] = s
	return _sh[which]

static func make(parent: Node3D) -> Rig:
	var g := GiantArt.make(parent); var r := Rig.new(); r.root = g.root; r.root.name = "Husband"; r.mats = g.mats; r.mis = g.mis
	for i in 2: var m: ShaderMaterial = r.mats[i]; m.shader = shader("skin"); m.set_shader_parameter("tone", Vector3(0.78, 0.785, 0.83)); m.set_shader_parameter("pale", 0.16); m.set_shader_parameter("rim", Vector3(0.05, 0.04, 0.03))
	if _mesh.is_empty() or _fine != GiantArt.fine(): _fine = GiantArt.fine(); _mesh = ["0" if _fine else "1", "1", "hair"].map(func(nm: String) -> Mesh: return load("res://art/giant/man_%s.res" % nm))
	var c := ShaderMaterial.new(); c.shader = shader("cloth"); c.set_shader_parameter("soft_", 0.12 if Gfx.fplus else 0.34); c.set_shader_parameter("grain_tex", Gfx.pic("res://art/giant/giant_pore.webp"))
	for nm: String in ["wool", "linen", "knit"]: c.set_shader_parameter(nm + "_tex", Gfx.pic("res://art/wife/wife_%s.webp" % nm))
	r.cloth = c
	for i in 2:
		var mi := MeshInstance3D.new(); mi.name = ["Clothes", "ClothesFar"][i]; mi.mesh = _mesh[i]; mi.material_override = c; mi.custom_aabb = AABB(Vector3(-60, -30, -60), Vector3(120, 110, 120)); mi.visible = i == 0; r.root.add_child(mi); r.wear.push_back(mi)
	r.head = Node3D.new(); r.head.name = "Head"; r.root.add_child(r.head); var hs: Array[ShaderMaterial] = []
	for nm: String in ["hair", "hair_soft"]: var m := ShaderMaterial.new(); m.shader = shader(nm); m.set_shader_parameter("hair_tex", Gfx.pic("res://art/giant/man_hair.webp")); hs.push_back(m)
	hs[0].next_pass = hs[1]; hs[1].render_priority = 1; r.locks = hs; var h := MeshInstance3D.new(); h.name = "Hair"; h.mesh = _mesh[2]; h.material_override = hs[0]; r.head.add_child(h)
	r.setup(); return r

class Rig extends GiantArt.Rig:
	var cloth: ShaderMaterial; var locks: Array[ShaderMaterial] = []; var wear: Array[MeshInstance3D] = []; var head: Node3D; var thin: Array[Basis] = []; var bare := PackedVector4Array()   # (bare: the bones for his skin, which is slimmer than the giant's)
	func setup() -> void:
		bare.resize(NB * 3)
		for b in NB: thin.push_back(Basis.IDENTITY)
		for b: int in ManBones.THIN: var t: Array = ManBones.THIN[b]; thin[b] = Basis(t[0], t[1], t[2])
		for q: Array in BETWEEN: thin[q[0]] = thin[q[2]]
		super.setup()
	func show_lod(i: int) -> void:
		super.show_lod(i)
		for k in wear.size(): wear[k].visible = k == mini(i, 1)
	func upload() -> void:
		super.upload(); cloth.set_shader_parameter("bones", rows); var P := pose.P; var G := pose.G; var hd: Vector3 = P[B_HEAD]
		for b in NB:
			var top := b == B_HEAD or b == B_JAW or b == B_JAW + 1 or b == B_JAW + 2; var g := (G[b] as Basis) * thin[b]; var p: Vector3 = P[b]
			if top: g = (G[b] as Basis) * Basis.from_scale(Vector3.ONE * HEAD_K); p = hd + (p - hd) * HEAD_K
			var t := p - g * (REST[b] as Vector3); var i := b * 3; bare[i] = Vector4(g.x.x, g.y.x, g.z.x, t.x); bare[i + 1] = Vector4(g.x.y, g.y.y, g.z.y, t.y); bare[i + 2] = Vector4(g.x.z, g.y.z, g.z.z, t.z)
		for m in mats: m.set_shader_parameter("bones", bare)
		head.transform = Transform3D((G[B_HEAD] as Basis) * Basis.from_scale(Vector3.ONE * HEAD_K), hd)
	func at(b: int, rest: Vector3) -> Vector3:
		if b < B_JAW and b != B_HEAD: return super.at(b, rest)
		var hd: Vector3 = pose.P[B_HEAD]; return root.transform * (hd + ((pose.P[b] as Vector3) - hd + (pose.G[b] as Basis) * (rest - (REST[b] as Vector3))) * HEAD_K)
	## what stands about him, for all of him that shines (WifeArt.Rig.room)
	func room(up: Vector3, side: Vector3, down: Vector3, lamp_at := Vector3.ZERO, lamp := Vector3.ZERO) -> void:
		for m: ShaderMaterial in [cloth] + locks:
			m.set_shader_parameter("up_", up); m.set_shader_parameter("side_", side); m.set_shader_parameter("down_", down)
			if lamp_at != Vector3.ZERO: m.set_shader_parameter("lamp_at", lamp_at); m.set_shader_parameter("lamp_", lamp)
