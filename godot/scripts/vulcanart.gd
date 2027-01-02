class_name VulcanArt
extends RefCounted
## The final chapter's towed Vulcan (1.102.0, the owner's: "일단 모형 발칸을 최고화질 3D모델링으로만들어. 최대한 현실과
## 근접하게말이야.", with five photographs to go by): a model to look at, its shape and paint made by eye from the photographs
## (tools/vulcan builds the mesh and the pictures in art/vulcan). It holds nothing of how a real one works: outside faces only,
## and what no eye can reach is not there at all.
## One mesh, one material, one call: every piece rides one of 48 bones posed here and given to the shader in a uniform (no
## Skeleton3D). Every piece's paint, bare steel, rubber, glass or brass is a row of MATS; the shade in its corners, the paint
## worn off its edges and the dust, rain marks and grease lying on it are baked in one picture (vulcan_mask), and a fine
## grain (vulcan_grain) laid over it all by where a point is at rest keeps it sharp with your eye right up to it.
## Its own frame: +z where the gun looks and the tow bar goes, +x its left (the ammunition box), y up, the ground at 0.

const DIR := "res://art/vulcan/"
# ---- the bones (tools/vulcan/rig.py's names, in its order; the mesh carries where each one turns) ----
const NB := 48
const BASE := 0; const LEG := 1; const FOOT := 3; const AXLE := 5; const WHEEL := 7          # (these four: the left's, then the right's)
const TURN := 9; const LID := 10; const DOOR := 13; const FRONT := 14; const GRIP := 15; const CRADLE := 16; const ROTOR := 17
const EQIN := 18; const EQOUT := 20; const SIGHT := 22; const LINK := 23; const RADAR := 25; const BELT := 26; const SEGS := 22
const GROUND := Rect2(-2.5, -2.1, 5.0, 6.2)   # where its shade lies on the ground (pictures.py's)

# ---- what each piece is made of: colour (linear), roughness, metal, how deep its grain, how easily it wears, what kind ----
const PAINT := 0.0; const METAL := 1.0; const RUBBER := 2.0; const CLOTH := 3.0; const GLASS := 4.0; const LAMP := 5.0; const SCREEN := 6.0; const LABEL := 7.0; const WOOD := 8.0; const BARREL := 9.0
const OLIVE := [0.0272, 0.0288, 0.0220]
const MATS := {
	"paint": [OLIVE, 0.42, 0.0, 0.055, 1.0, PAINT], "cast": [[0.0285, 0.0300, 0.0230], 0.50, 0.0, 0.16, 1.0, PAINT], "weld": [[0.0272, 0.0288, 0.0222], 0.48, 0.0, 0.26, 0.6, PAINT],
	"wheel": [[0.0275, 0.0286, 0.0232], 0.48, 0.0, 0.09, 0.9, PAINT], "tyre": [[0.0200, 0.0195, 0.0185], 0.86, 0.0, 0.30, 0.0, RUBBER], "rubber": [[0.0125, 0.0125, 0.0125], 0.58, 0.0, 0.12, 0.0, RUBBER],
	"steel": [[0.30, 0.29, 0.27], 0.40, 1.0, 0.10, 0.0, METAL], "gun": [[0.062, 0.059, 0.055], 0.38, 0.85, 0.05, 0.7, BARREL], "chrome": [[0.62, 0.62, 0.61], 0.16, 1.0, 0.02, 0.0, METAL],
	"glass": [[0.010, 0.014, 0.018], 0.05, 0.0, 0.0, 0.0, GLASS], "lens_red": [[0.13, 0.008, 0.006], 0.16, 0.0, 0.0, 0.0, GLASS], "lens": [[0.0035, 0.0045, 0.0100], 0.04, 0.0, 0.0, 1.0, GLASS],
	"black": [[0.0115, 0.0115, 0.0120], 0.46, 0.0, 0.10, 0.5, PAINT], "brass": [[0.46, 0.31, 0.115], 0.30, 1.0, 0.03, 0.0, METAL], "tip": [[0.33, 0.22, 0.10], 0.36, 0.55, 0.03, 0.0, METAL],
	"tipband": [[0.40, 0.075, 0.020], 0.46, 0.0, 0.03, 0.0, RUBBER], "link": [[0.055, 0.053, 0.050], 0.42, 0.85, 0.08, 0.0, METAL], "plank": [[0.25, 0.185, 0.115], 0.74, 0.0, 0.30, 0.0, WOOD],
	"rust": [[0.105, 0.062, 0.040], 0.74, 0.35, 0.34, 0.0, METAL], "red": [[0.36, 0.022, 0.014], 0.42, 0.0, 0.08, 0.7, PAINT], "orange": [[0.55, 0.13, 0.03], 0.60, 0.0, 0.08, 0.3, PAINT],
	"white": [[0.58, 0.58, 0.53], 0.58, 0.0, 0.08, 0.5, PAINT], "canvas": [[0.050, 0.055, 0.034], 0.92, 0.0, 0.55, 0.0, CLOTH], "plate_red": [[0.15, 0.028, 0.022], 0.42, 0.0, 0.05, 0.6, PAINT],
	"plate_light": [[0.38, 0.38, 0.34], 0.44, 0.3, 0.05, 0.4, METAL], "screen": [[0.010, 0.022, 0.014], 0.12, 0.0, 0.0, 0.0, SCREEN], "strap": [[0.040, 0.041, 0.028], 0.90, 0.0, 0.50, 0.0, CLOTH],
	"panel": [[0.0105, 0.0105, 0.0120], 0.46, 0.0, 0.16, 0.5, PAINT], "amber": [[0.36, 0.19, 0.055], 0.28, 0.0, 0.0, 0.0, LAMP], "green": [[0.066, 0.094, 0.046], 0.44, 0.0, 0.10, 0.7, PAINT],
	"dial": [[0.026, 0.026, 0.030], 0.35, 0.0, 0.04, 0.0, RUBBER], "tan": [[0.36, 0.285, 0.17], 0.62, 0.0, 0.08, 0.3, PAINT], "radome": [[0.0275, 0.0280, 0.0238], 0.44, 0.0, 0.03, 0.35, PAINT],
	"label": [OLIVE, 0.42, 0.0, 0.04, 0.0, LABEL], "label_panel": [[0.0105, 0.0105, 0.0120], 0.46, 0.0, 0.10, 0.0, LABEL], "label_tyre": [[0.0200, 0.0195, 0.0185], 0.86, 0.0, 0.20, 0.0, LABEL]}

static var _shader: Shader = null; static var _gshader: Shader = null; static var _table := {}

## the mesh (its finest, with the lighter ones the engine takes by distance in it), and the light one that casts its shadow
static func mesh() -> ArrayMesh: return Gfx.shape(DIR + "vulcan.res")
static func shade_mesh() -> ArrayMesh: return Gfx.shape(DIR + "vulcan_shade.res")      # (at 낮음 one of a tenth of the triangles: four guns' shadows were most of what the shadow picture drew, 1.121.0)

static func shader() -> Shader:
	# (on the computer it marks its pixels as the gun in hand does, and the game's occlusion leaves them be: its own corners are
	# shaded in its picture, and twice would be black. On the web the mark would keep the sun's shadow off it as well: there its
	# own shade is eased instead, `eased`)
	if _shader == null: _shader = Shader.new(); _shader.code = BODY_SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND if Gfx.fplus else "", Gfx.ALBEDO_GLSL]
	return _shader

const LIGHT_GLSL := """// the game's sky light is two lamps without gloss, one from above and one (taking away) from below: the shade in the corners
// shuts those out as it does the engine's own ambient light, and the sun and the lamps hardly
#ifndef LET_IN
#define LET_IN 1.0   // (how much of the sun and the lamps gets to a place at all: An2Art's cabin has walls round it)
#endif
void light() {
	float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0); float o = SPECULAR_AMOUNT < 0.001 ? occ : mix(1.0, occ, 0.30) * LET_IN;
	DIFFUSE_LIGHT += nl * ATTENUATION * LIGHT_COLOR * o / PI;
	if (SPECULAR_AMOUNT > 0.0 && nl > 0.0) {
		vec3 h = normalize(VIEW + LIGHT); float nh = clamp(dot(NORMAL, h), 0.0, 1.0); float lh = clamp(dot(LIGHT, h), 0.0, 1.0); float nv = max(abs(dot(NORMAL, VIEW)), 1e-3);
		float a = max(ROUGHNESS * ROUGHNESS, 0.0025); float d = (nh * a * a - nh) * nh + 1.0;
		vec3 F = f0 + (clamp(50.0 * f0.g, 0.0, 1.0) - f0) * pow(1.0 - lh, 5.0);
		SPECULAR_LIGHT += F * (nl * (a * a / (PI * d * d)) * (0.5 / max(mix(2.0 * nl * nv, nl + nv, a), 1e-4))) * ATTENUATION * LIGHT_COLOR * SPECULAR_AMOUNT * o;
	}
}
"""   # (the AN-2 is lit by it as well: An2Art)
const BODY_SHADER := """
shader_type spatial;
render_mode cull_back;
%s
uniform vec4 bones[144];        // where each bone has gone from where it lies at rest: three rows of a matrix each
uniform vec4 mat_a[40];         // colour, roughness
uniform vec4 mat_b[40];         // metal, grain, wear, kind
uniform float feed = 0.0;       // the belt on its way, from one round to the next (0..1)
uniform sampler2D mask_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // the shade in its corners, how worn, what lies on it (0.5 nothing, up dust, down grease)
uniform sampler2D label_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // (its colours as on the screen: made light's own below, the same for both renderers, of which only one would do it by itself)
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // how the surface leans (r, g), the pattern paint chips in (b), clouds (a)
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);   // what stands round it, for its shine (VulcanArt.Rig.around)
uniform vec3 dust_col = vec3(0.235, 0.185, 0.125); uniform float dust = 0.6;
uniform float worn = 0.52;
uniform float wet = 0.0;        // rain on it
uniform float heat = 0.0;       // the barrels, red hot at 1
uniform float lamps = 0.0;      // its instruments' lamps and screen, lit
uniform float eased = 0.0;      // how much of its corners' shade is left to the game's occlusion, where that falls on it as well (the web's)
uniform vec3 tint = vec3(1.0);
varying vec3 rp; varying vec3 rn; varying vec3 bx; varying vec3 by; varying flat int mt;
varying float occ; varying vec3 f0;
%s
void vertex() {
	int code = int(CUSTOM0.x + 0.5); int b = (code & 63) * 3; mt = (code >> 6) & 63;
	vec4 r0 = bones[b]; vec4 r1 = bones[b + 1]; vec4 r2 = bones[b + 2];
	if (code >= 4096) { r0 = mix(r0, bones[b + 3], feed); r1 = mix(r1, bones[b + 4], feed); r2 = mix(r2, bones[b + 5], feed); }   // (a round of the belt: on its way to the next one's place)
	rp = VERTEX; rn = NORMAL; vec4 v = vec4(VERTEX, 1.0); vec3 n = NORMAL;
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v));
	NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
	if (int(mat_b[mt].w + 0.5) == 7) VERTEX += ((inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX) * 0.0008;   // (a label: a hair toward the eye, off what it is stuck to)
	bx = (MODELVIEW_MATRIX * vec4(r0.x, r1.x, r2.x, 0.0)).xyz; by = (MODELVIEW_MATRIX * vec4(r0.y, r1.y, r2.y, 0.0)).xyz;   // (which way its own x and y go, seen from the eye)
}
void fragment() {
	vec4 A = mat_a[mt]; vec4 B = mat_b[mt]; int kind = int(B.w + 0.5);
	vec3 base = A.rgb * tint; float rough = A.a; float metal = B.x; float spec = 0.5; vec3 emis = vec3(0.0);
	vec3 k = kind == 7 ? vec3(1.0, 0.0, 0.5) : texture(mask_tex, UV).rgb;
	// (held in: at an edge drawn in part a colour can run past its ends, and the power of a number under nothing is a black dot)
	float shade = pow(clamp(k.r * COLOR.r, 0.0, 1.0), 1.0 - eased); float wear = max(k.g, COLOR.b); float dirt = k.b + COLOR.g - 0.5;

	// the grain, laid on from the side of the box this point looks out of (from two of them where it turns from one to the other)
	vec3 nr = normalize(rn); vec3 dx = dFdx(rp); vec3 dy = dFdy(rp); vec3 w8 = nr * nr; w8 *= w8; w8 *= w8; w8 = max(w8 - max(w8.x, max(w8.y, w8.z)) * 0.05, vec3(0.0)); w8 /= w8.x + w8.y + w8.z;
	vec4 fine = vec4(0.0); vec4 wide = vec4(0.0); vec3 lean = vec3(0.0);
	for (int i = 0; i < 3; i++) {
		float q = i == 0 ? w8.x : (i == 1 ? w8.y : w8.z); if (q <= 0.0) { continue; }
		vec2 g = i == 0 ? rp.zy : (i == 1 ? rp.xz : rp.xy); vec2 gx = i == 0 ? dx.zy : (i == 1 ? dx.xz : dx.xy); vec2 gy = i == 0 ? dy.zy : (i == 1 ? dy.xz : dy.xy);
		vec4 t = textureGrad(grain_tex, g * 3.1, gx * 3.1, gy * 3.1); fine += t * q; wide += textureGrad(grain_tex, g.yx * 0.63 + 0.37, gx.yx * 0.63, gy.yx * 0.63) * q;
		vec2 s = (t.rg * 2.0 - 1.0) * B.y;
		if (kind == 3) { vec2 w = g * 760.0; float far = clamp(1.0 - (length(gx) + length(gy)) * 456.0, 0.0, 1.0); s += vec2(cos(w.x) * step(0.0, sin(w.y)), cos(w.y) * step(sin(w.y), 0.0)) * 0.35 * far; }   // (cloth: its weave)
		lean += (i == 0 ? vec3(0.0, s.y, s.x) : (i == 1 ? vec3(s.x, 0.0, s.y) : vec3(s, 0.0))) * q;
	}

	// ---- what it is ----
	float cloud = wide.a * 0.65 + fine.a * 0.35; vec4 lab = vec4(0.0);
	if (kind == 7) { lab = texture(label_tex, UV); if (lab.a < 0.02) { discard; } lab.rgb *= lab.rgb * (lab.rgb * 0.305306011 + 0.682171111) + 0.012522878; base = mix(base, lab.rgb, lab.a); rough = mix(rough, 0.56, lab.a); }
	if (kind == 0 || kind == 7) {   // paint: brushed on by hand more than once, a little different each piece, bleached where the sun gets at it
		base *= mix(1.0, 0.80 + 0.36 * cloud, 1.0 - lab.a) * (0.92 + 0.16 * COLOR.a * (1.0 - lab.a));
		base = mix(base, base * vec3(1.32, 1.26, 1.12) + 0.0025, smoothstep(0.3, 0.95, rn.y) * 0.45 * (1.0 - lab.a));
		rough += (fine.a - 0.5) * 0.10 + (wide.b - 0.5) * 0.10;
		float c = clamp(wear * wear * B.z * worn * 1.15, 0.0, 1.0) * 0.72; float n = fine.b * 0.60 + wide.b * 0.40;
		float chip = c > 0.004 ? smoothstep(1.0 - c, 1.035 - c, n) : 0.0; float rim = c > 0.004 ? smoothstep(0.84 - c, 1.0 - c, n) * (1.0 - chip) : 0.0;
		base = mix(base, base * 1.9 + 0.006, rim * 0.55); rough -= rim * 0.07;                       // (rubbed thin first)
		float ru = smoothstep(0.42, 0.72, wide.a + (fine.a - 0.5) * 0.5);
		base = mix(base, mix(vec3(0.145, 0.138, 0.128), vec3(0.088, 0.046, 0.026), ru), chip); metal = mix(metal, mix(0.9, 0.15, ru), chip); rough = mix(rough, mix(0.40, 0.82, ru), chip);   // (then steel, or its rust)
		shade *= 1.0 - 0.12 * chip;
	} else if (kind == 1) {   // bare metal: handled, a little tarnished
		base *= 0.74 + 0.42 * cloud; rough += (cloud - 0.5) * 0.22 - wear * 0.05;
	} else if (kind == 9) {   // the barrels and what holds them: blued steel, rubbed bright on its edges, browned and sooted toward the mouth
		float z = smoothstep(0.7, 2.13, rp.z); base *= 0.82 + 0.36 * cloud; base = mix(base, base * vec3(1.15, 0.98, 0.84), z * 0.6);
		base = mix(base, vec3(0.27, 0.265, 0.255), wear * wear * B.z * worn * smoothstep(0.35, 0.8, fine.b * 0.5 + wide.b * 0.5) * 0.65);
		float soot = smoothstep(1.86, 2.10, rp.z) * (0.35 + 0.5 * wide.a); base *= 1.0 - 0.6 * soot; rough = mix(rough + (cloud - 0.5) * 0.14, 0.78, soot * 0.7); metal *= 1.0 - 0.45 * soot;
		emis += vec3(1.0, 0.13, 0.012) * heat * heat * smoothstep(0.55, 1.5, rp.z) * 1.6;
	} else if (kind == 2) {   // rubber: greyed where the weather gets at it
		base *= 0.80 + 0.45 * cloud; base = mix(base, vec3(0.052, 0.050, 0.046), smoothstep(-0.2, 1.0, rn.y) * 0.10 + wear * 0.10);
	} else if (kind == 3) { base *= 0.70 + 0.65 * cloud; base = mix(base, base * 1.7, wear * 0.35); }
	else if (kind == 8) { float w = sin(rp.x * 260.0 + wide.a * 9.0 + fine.a * 2.5); base *= 0.62 + 0.42 * cloud + 0.10 * w; }
	else if (kind == 5) { emis += base * lamps * 5.0; }
	else if (kind == 6) { emis += vec3(0.10, 0.62, 0.22) * lamps * (0.45 + 0.55 * fine.a) * (0.85 + 0.15 * sin(rp.y * 2600.0)); }

	// ---- what lies on it: dust (mud, lower down), and grease ----
	if (kind != 4) {
		float du = clamp(dirt * 2.0 - 1.0, 0.0, 1.0) * dust; float oi = clamp(1.0 - dirt * 2.0, 0.0, 1.0) * (1.0 - 0.7 * lab.a);
		float cl = fine.a * 0.45 + wide.a * 0.55; float d = max(du * (0.46 + 0.72 * cl) * 0.66, smoothstep(0.52, 0.95, du + (cl - 0.5) * 0.62) * 0.84);   // (a thin film of it, caked where there is much)
		vec3 dc = dust_col * mix(1.0, 0.62, smoothstep(0.50, 0.10, rp.y) * smoothstep(0.35, 0.8, wide.a)) * (0.80 + 0.40 * fine.a);
		base = mix(base, dc, d); rough = mix(rough, 0.94, d); metal *= 1.0 - 0.9 * d; spec = mix(spec, 0.22, d); lean *= 1.0 - 0.4 * d;
		base *= 1.0 - 0.55 * oi; rough = mix(rough, 0.27, oi * 0.65);
	}
	if (kind == 4) { spec = 0.62; shade = mix(shade, 1.0, 0.5); }
	if (wet > 0.0) { base *= 1.0 - 0.35 * wet * (1.0 - metal); rough = mix(rough, 0.13, wet * (0.45 + 0.5 * max(rn.y, 0.0))); }
	rough = clamp(rough, 0.04, 1.0);

	// ---- the light on it: what the engine's lamps give (light() below), and the sky and the ground in its shine ----
	lean -= nr * dot(lean, nr); vec3 bz = cross(bx, by);
	vec3 N = normalize(NORMAL - (bx * lean.x + by * lean.y + bz * lean.z)); NORMAL = N;
	vec3 wn = (INV_VIEW_MATRIX * vec4(N, 0.0)).xyz; vec3 wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; float nv = clamp(dot(N, VIEW), 0.0, 1.0);
	vec3 r = reflect(-wv, wn); float soft = 0.03 + 0.62 * rough;
	vec3 sky = mix(horizon, zenith, pow(smoothstep(-0.05, 1.0, r.y), 0.62)); vec3 rad = mix(ground, sky, smoothstep(-soft, soft, r.y));
	if (rough < 0.36) {   // (what shines sharply shows a line of trees and hills between the two)
		float az = atan(r.x, r.z) * 0.63662; float h = textureLod(grain_tex, vec2(az, 0.13), 1.0).a * 0.13 + textureLod(grain_tex, vec2(az * 3.5, 0.71), 0.0).a * 0.05 - 0.03;
		rad = mix(rad, horizon * vec3(0.20, 0.23, 0.17), smoothstep(h + 0.012 + soft * 0.3, h - 0.012 - soft * 0.3, r.y) * smoothstep(-0.06 - soft * 0.4, 0.0, r.y));
	}
	if (kind == 4) rad *= mix(vec3(1.0), vec3(0.42, 0.36, 1.10), 0.85 * nv * B.z);   // (a lens's coating: violet, straight on)
	f0 = mix(vec3(0.16 * spec * spec), base, metal); occ = shade;
	vec4 q = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04); float a4 = min(q.x * q.x, exp2(-9.28 * nv)) * q.x + q.y; vec2 ab = vec2(-1.04, 1.04) * a4 + q.zw;
	float so = clamp(pow(nv + shade, exp2(-16.0 * rough - 1.0)) - 1.0 + shade, 0.0, 1.0);
	emis += rad * (f0 * ab.x + ab.y * clamp(50.0 * f0.g, 0.0, 1.0)) * so;
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; AO = shade; AO_LIGHT_AFFECT = 0.0; EMISSION = albedo_of(emis);
}
""" + LIGHT_GLSL

## what casts its shadow: places alone, by the same bones
const SHADE_SHADER := """
shader_type spatial;
render_mode cull_back, unshaded;
uniform vec4 bones[144]; uniform float feed = 0.0;
void vertex() {
	int code = int(CUSTOM0.x + 0.5); int b = (code & 63) * 3; vec4 r0 = bones[b]; vec4 r1 = bones[b + 1]; vec4 r2 = bones[b + 2];
	if (code >= 4096) { r0 = mix(r0, bones[b + 3], feed); r1 = mix(r1, bones[b + 4], feed); r2 = mix(r2, bones[b + 5], feed); }
	vec4 v = vec4(VERTEX, 1.0); VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v));
}
void fragment() { ALBEDO = vec3(0.0); }
"""

## the shade on the ground right under it (its picture baked from the model, the sky shut out by what stands over it)
const GROUND_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;
uniform sampler2D tex : filter_linear_mipmap, repeat_disable; uniform float dark = 0.8;
void fragment() { ALBEDO = vec3(0.0); ALPHA = texture(tex, UV).r * dark; }
"""

static func _rows() -> Array:   # MATS as the shader's two tables, in the order of the mesh's own list
	if _table.is_empty():
		var a := PackedVector4Array(); var b := PackedVector4Array()
		for n: String in mesh().get_meta("mats"):
			var m: Array = MATS[n]; var c: Array = m[0]; a.push_back(Vector4(c[0], c[1], c[2], m[1])); b.push_back(Vector4(m[2], m[3], m[4], m[5]))
		while a.size() < 40: a.push_back(Vector4.ZERO); b.push_back(Vector4.ZERO)
		_table = {"a": a, "b": b}
	return [_table.a, _table.b]

## one of them, under parent, as it stands to fire: its parts at rest, the gun level
static func make(parent: Node3D, at := Vector3.ZERO, yaw := 0.0) -> Rig:
	var r := Rig.new(); r.root = Node3D.new(); r.root.name = "Vulcan"; r.root.position = at; r.root.rotation.y = yaw; parent.add_child(r.root)
	var box: AABB = (mesh().get_meta("box") as AABB).grow(0.25)
	r.mi = MeshInstance3D.new(); r.mi.name = "Body"; r.mi.mesh = mesh(); r.mi.custom_aabb = box
	r.mat = ShaderMaterial.new(); r.mat.shader = shader(); var t := _rows(); r.mat.set_shader_parameter("mat_a", t[0]); r.mat.set_shader_parameter("mat_b", t[1])
	for k: String in ["mask", "label"]: r.mat.set_shader_parameter(k + "_tex", Gfx.pic(DIR + "vulcan_%s.webp" % k))
	r.mat.set_shader_parameter("grain_tex", load(DIR + "vulcan_grain.webp"))
	if not Gfx.fplus: r.mat.set_shader_parameter("eased", 0.6)
	r.mi.material_override = r.mat; r.root.add_child(r.mi)
	# its shadow from the light mesh, posed by the same bones (as the rhino's): on the computer the engine's own, on the web
	# for the game's picture of what the sun is kept from (MoonShadow)
	r.stand = MeshInstance3D.new(); r.stand.name = "Shade"; r.stand.mesh = shade_mesh(); r.stand.custom_aabb = box
	r.smat = ShaderMaterial.new(); r.smat.shader = Shader.new(); r.smat.shader.code = SHADE_SHADER; r.stand.material_override = r.smat; r.root.add_child(r.stand)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.stand.layers = 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)
	if _gshader == null: _gshader = Shader.new(); _gshader.code = GROUND_SHADER
	r.under = MeshInstance3D.new(); r.under.name = "Ground"; var pm := PlaneMesh.new(); pm.size = GROUND.size; r.under.mesh = pm; var mid := GROUND.get_center(); r.under.position = Vector3(mid.x, 0.012, mid.y)
	var um := ShaderMaterial.new(); um.shader = _gshader; um.render_priority = -1; um.set_shader_parameter("tex", load(DIR + "vulcan_ground.webp")); r.under.material_override = um
	r.under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.root.add_child(r.under)
	r.setup(mesh()); r.pose()
	return r

class Rig:
	var root: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D; var smat: ShaderMaterial; var under: MeshInstance3D
	# where its parts stand: degrees, but for lift and kick (m)
	var turn := 0.0        # the turret, + to its left
	var elev := 0.0        # the gun, + up (LOW .. HIGH)
	var spin := 0.0        # the barrels
	var lids := PackedFloat32Array([0, 0, 0])   # the ammunition box's three lids (0 shut .. 100)
	var door := 0.0        # the door at its back (0 shut .. -115)
	var front := 0.0       # the round cover at its front (0 shut .. 95)
	var grip := 0.0        # the gunner's grips
	var wheel := 0.0       # the road wheels
	var lift := 0.0        # the whole of it raised on its wheels, to be towed (0 .. 0.33)
	var kick := 0.0        # the barrels' jolt back
	var feed := 0.0        # the belt, from one round to the next (0..1)
	var low := -5.0; var high := 80.0; var radar_top := 60.0
	var g: Array[Transform3D] = []; var rows := PackedVector4Array()
	var _piv := PackedVector3Array(); var _el := PackedFloat32Array(); var _belt := PackedFloat32Array()

	func setup(m: Mesh) -> void:
		_piv = m.get_meta("pivots"); _el = m.get_meta("elev"); _belt = m.get_meta("belt"); var l: PackedFloat32Array = m.get_meta("limits"); low = l[0]; high = l[1]; radar_top = l[2]
		rows.resize(NB * 3); g.resize(NB)
		for b in NB: g[b] = Transform3D.IDENTITY

	## a turn about c (its own frame): the gun's way up (+z rises), round, and about the barrels
	static func _about(c: Vector3, q: Basis) -> Transform3D: return Transform3D(q, c - q * c)
	static func _up(a: float) -> Basis: return Basis(Vector3.RIGHT, -deg_to_rad(a))

	## the parts put where the numbers above say, and the shader told
	func pose() -> void:
		var base := Transform3D(Basis.IDENTITY, Vector3(0, lift, 0)); elev = clampf(elev, low, high)
		for b: int in [BASE, LEG, LEG + 1, FOOT, FOOT + 1]: g[b] = base
		# the wheels' arms swing down as it is raised, and the wheels stay on the ground
		var arm := _piv[WHEEL] - _piv[AXLE]; var r := Vector2(arm.y, arm.z).length(); var down := rad_to_deg(asin(arm.y / r) - asin(maxf(-0.99, (arm.y - lift) / r)))
		for i in 2: g[AXLE + i] = base * _about(_piv[AXLE + i], _up(down)); g[WHEEL + i] = g[AXLE + i] * _about(_piv[WHEEL + i], _up(wheel))
		var t := base * Transform3D(Basis(Vector3.UP, deg_to_rad(turn)), Vector3.ZERO); g[TURN] = t
		for i in 3: g[LID + i] = t * _about(_piv[LID + i], Basis(Vector3.BACK, deg_to_rad(lids[i])))
		g[DOOR] = t * _about(_piv[DOOR], Basis(Vector3.UP, deg_to_rad(door))); g[FRONT] = t * _about(_piv[FRONT], _up(front)); g[GRIP] = t * _about(_piv[GRIP], _up(grip))
		var e := _about(_piv[CRADLE], _up(elev)); g[CRADLE] = t * e
		g[ROTOR] = t * e * _about(_piv[ROTOR], Basis(Vector3.BACK, deg_to_rad(spin))) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -kick))
		# the two struts under the gun: one end on the turret, one on the gun, each sliding in the other
		var B := _piv[EQIN]; var A := _piv[EQOUT]; var A2 := e * A; var da := rad_to_deg(atan2(A2.y - B.y, A2.z - B.z) - atan2(A.y - B.y, A.z - B.z)); var y := e * _piv[LINK] - _piv[LINK]
		for i in 2: g[EQIN + i] = t * _about(B, _up(da)); g[EQOUT + i] = t * Transform3D(Basis.IDENTITY, A2 - A) * _about(A, _up(da)); g[LINK + i] = t * Transform3D(Basis.IDENTITY, y)
		g[SIGHT] = t * _about(_piv[SIGHT], _up(elev)); g[RADAR] = t * _about(_piv[RADAR], _up(minf(elev, radar_top)))
		# the belt's way from the box to the gun, bent as the gun rises: between the two nearest of the ways worked out beforehand
		var k := clampf((elev - _el[0]) / (_el[1] - _el[0]), 0.0, _el.size() - 1.001); var i0 := int(k); var f := k - i0; var o := i0 * SEGS * 12; var o2 := o + SEGS * 12
		for j in SEGS:
			var q := o + j * 12; var u := o2 + j * 12; var m := PackedFloat32Array(); m.resize(12)
			for n in 12: m[n] = lerpf(_belt[q + n], _belt[u + n], f)
			g[BELT + j] = t * Transform3D(Basis(Vector3(m[0], m[4], m[8]), Vector3(m[1], m[5], m[9]), Vector3(m[2], m[6], m[10])), Vector3(m[3], m[7], m[11]))
		for b in NB:
			var x := g[b]; var s := x.basis; var c := x.origin; var w := b * 3
			rows[w] = Vector4(s.x.x, s.y.x, s.z.x, c.x); rows[w + 1] = Vector4(s.x.y, s.y.y, s.z.y, c.y); rows[w + 2] = Vector4(s.x.z, s.y.z, s.z.z, c.z)
		for m: ShaderMaterial in [mat, smat]: m.set_shader_parameter("bones", rows); m.set_shader_parameter("feed", feed)

	## a place given at rest, where it is now (in the world): the barrels' mouth, the seat, the eyepiece
	func at(bone: int, p: Vector3) -> Vector3: return root.global_transform * (g[bone] * p)

	## what stands round it, for its shine: the sky at the horizon and overhead, the ground (the light that comes off each)
	func around(horizon: Color, zenith: Color, ground: Color) -> void:
		mat.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b)); mat.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b)); mat.set_shader_parameter("ground", Vector3(ground.r, ground.g, ground.b))
