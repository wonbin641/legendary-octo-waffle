class_name SaetbyolArt
extends RefCounted
## The final chapter's two drones (1.102.0, the owner's: "이건 북한의 샛별-4 드론이야. 최고화질 3d 모델을 만들고 비행하는 소리도 만들어.
## 초장거리 정찰용이야.", "이건 북한의 샛별-9드론이야. 공격형 무인기이고 미국의 MQ-9 리퍼와 흡사한 모습이다. 최고화질 3d 모델을 만들어.
## 얘는 공대지 미사일 총 8발을 발사할 수 있지.", with five pictures of each and a film to go by): the reconnaissance drone (S4) and
## the one that attacks (S9), to look at and to move; tools/saetbyol builds the meshes and the pictures in art/saetbyol. The missiles
## under the second's wings are outward shapes of no real kind. What the two do in the stage is not here yet.
## Each is one mesh, one material, one call, every piece on one of some 34 bones posed here and given to the shader in a uniform (no
## Skeleton3D); the blur of its fan or propeller and the light mesh that casts its shadow are two more. Their skins are drawn as the
## AN-2's is (An2Art): where a point lies on them (UV2) is a place on a chart 15 mm to the cell (tools/saetbyol/form.py) that says how
## far the nearest seam and rivet row is, of what kind, and which marking lies there; the shade in their corners, their worn paint and
## their dirt are baked in one picture more, the grain is the Vulcan's. The markings are in one picture for both.
## Their own frame: +z where the nose points, +x their left, y up, level as they fly; on the ground they stand on their wheels (stand()).

enum {S4, S9}
const DIR := "res://art/saetbyol/"
const KEY := ["s4", "s9"]
const NMAT := 44; const NMARK := 32; const NBONE := 34
const ROUNDS := 8                             # how many missiles the second carries

# ---- what each piece is made of: colour (linear), roughness, metal, how deep its grain, how easily it wears, what kind ----
const SKIN := 0.0; const EDGE := 1.0; const PAINT := 2.0; const METAL := 3.0; const RUBBER := 4.0; const TURNED := 5.0; const LAMP := 6.0; const HOT := 7.0; const BLADE := 8.0; const GLASS := 9.0; const DARK := 10.0
const BLUE := [0.0650, 0.0785, 0.0940]        # the first's body, a blue-grey
const PALE := [0.405, 0.416, 0.430]           # its wings, nearly white
const HAZE := [0.226, 0.250, 0.273]           # the second, all of it: a light blue-grey
const MATS := {
	"skin": [BLUE, 0.46, 0.0, 0.006, 0.5, SKIN], "skin_edge": [BLUE, 0.46, 0.0, 0.008, 0.5, EDGE], "skin_rivet": [BLUE, 0.44, 0.0, 0.008, 0.4, EDGE], "lip": [BLUE, 0.42, 0.0, 0.006, 0.7, EDGE], "radome": [BLUE, 0.52, 0.0, 0.010, 0.3, EDGE],
	"wing": [PALE, 0.44, 0.0, 0.006, 0.5, SKIN], "wing_edge": [PALE, 0.44, 0.0, 0.008, 0.5, EDGE], "wing_rivet": [PALE, 0.42, 0.0, 0.008, 0.4, EDGE], "missile": [[0.044, 0.049, 0.047], 0.44, 0.0, 0.012, 0.4, EDGE],
	"gap": [[0.0055, 0.0058, 0.0062], 0.90, 0.0, 0.0, 0.0, DARK], "white": [[0.560, 0.570, 0.575], 0.44, 0.0, 0.02, 0.4, PAINT], "grey": [[0.200, 0.210, 0.212], 0.48, 0.0, 0.03, 0.5, PAINT], "black": [[0.0120, 0.0122, 0.0128], 0.44, 0.0, 0.04, 0.4, PAINT],
	"dark": [[0.0062, 0.0063, 0.0066], 0.80, 0.0, 0.0, 0.0, DARK], "well": [[0.290, 0.302, 0.255], 0.58, 0.0, 0.03, 0.3, PAINT], "duct": [[0.400, 0.435, 0.115], 0.46, 0.0, 0.03, 0.2, PAINT], "soot": [[0.0080, 0.0072, 0.0064], 0.95, 0.0, 0.0, 0.0, DARK],
	"fan": [[0.130, 0.130, 0.132], 0.32, 0.8, 0.02, 0.0, METAL], "fanblade": [[0.170, 0.170, 0.172], 0.30, 0.8, 0.02, 0.0, METAL], "steel": [[0.300, 0.295, 0.285], 0.36, 1.0, 0.05, 0.0, METAL], "steel_dark": [[0.062, 0.064, 0.067], 0.42, 0.75, 0.04, 0.3, METAL],
	"hot": [[0.118, 0.110, 0.101], 0.46, 0.8, 0.12, 0.0, HOT], "titan": [[0.350, 0.334, 0.314], 0.40, 0.9, 0.06, 0.0, HOT], "bronze": [[0.160, 0.125, 0.060], 0.42, 0.6, 0.05, 0.2, METAL], "spinner": [[0.400, 0.394, 0.384], 0.40, 1.0, 0.03, 0.0, TURNED],
	"lens": [[0.0075, 0.0085, 0.0140], 0.045, 0.0, 0.0, 0.0, GLASS], "lensgrey": [[0.050, 0.058, 0.052], 0.08, 0.0, 0.0, 0.0, GLASS], "seeker": [[0.016, 0.022, 0.034], 0.05, 0.0, 0.0, 0.0, GLASS],
	"navred": [[0.420, 0.010, 0.008], 0.10, 0.0, 0.0, 0.0, LAMP], "navgreen": [[0.010, 0.300, 0.075], 0.10, 0.0, 0.0, 0.0, LAMP], "lampwhite": [[0.620, 0.640, 0.650], 0.10, 0.0, 0.0, 0.0, LAMP],
	"gear": [[0.480, 0.490, 0.492], 0.38, 0.0, 0.03, 0.5, PAINT], "hub": [[0.460, 0.462, 0.440], 0.40, 0.0, 0.03, 0.6, PAINT], "tyre": [[0.0190, 0.0186, 0.0178], 0.84, 0.0, 0.20, 0.0, RUBBER], "chrome": [[0.600, 0.600, 0.590], 0.14, 1.0, 0.01, 0.0, METAL],
	"red": [[0.350, 0.020, 0.015], 0.42, 0.0, 0.02, 0.4, PAINT], "panel": [[0.052, 0.059, 0.067], 0.48, 0.0, 0.015, 0.4, PAINT], "tan": [[0.240, 0.170, 0.118], 0.58, 0.0, 0.03, 0.3, PAINT], "rack": [[0.030, 0.031, 0.031], 0.44, 0.0, 0.03, 0.5, PAINT], "band": [[0.430, 0.430, 0.385], 0.48, 0.0, 0.02, 0.4, PAINT],
	"propeller": [[0.0175, 0.0176, 0.0182], 0.34, 0.0, 0.02, 1.0, BLADE], "yellow": [[0.600, 0.430, 0.030], 0.46, 0.0, 0.02, 0.8, BLADE]}
const REPAINT := ["skin", "skin_edge", "skin_rivet", "lip", "radome", "wing", "wing_edge", "wing_rivet"]   # (what is HAZE on the second)

static var _shader: Shader = null; static var _whirl: Shader = null; static var _cast: Shader = null; static var _flame: Shader = null; static var _table := {}

## the meshes (their finest, with the lighter ones the engine takes by distance in them), the light ones that cast their shadows, and the second's missile by itself (its middle at nought)
static func mesh(kind: int) -> ArrayMesh: return Gfx.shape(DIR + "%s.res" % KEY[kind])
static func shade_mesh(kind: int) -> ArrayMesh: return load(DIR + "%s_shade.res" % KEY[kind])
static func round_mesh() -> ArrayMesh: return load(DIR + "s9_round.res")
static func round_shade() -> ArrayMesh: return load(DIR + "s9_round_shade.res")

static func shader() -> Shader:
	# (its own corners are shaded in its picture, as the Vulcan's: on the computer the game's occlusion leaves it be, on the web its shade is eased)
	if _shader == null: _shader = Shader.new(); _shader.code = BODY_SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND if Gfx.fplus else "", Gfx.ALBEDO_GLSL + AirbaseArt.HAZE_GLSL]
	return _shader

## the bones, and the wings' bend: a wing's tip lifts by flex, the square of the way out to it (tools/saetbyol/rig.py's bend)
const BONES_GLSL := """
uniform vec4 bones[102];        // where each bone has gone from where it lies at rest: three rows of a matrix each (all nought: it is not there)
uniform vec3 limber = vec3(0.0, 1.0, 2.0); uniform float flex = 0.0;   // how many bones bend with the wings, from how far out, to the tip; how far the tip has risen (m)
"""

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back;
%s
""" + BONES_GLSL + """
uniform vec4 mat_a[44];         // colour, roughness
uniform vec4 mat_b[44];         // metal, grain, wear, kind
uniform vec4 mark_a[32];        // each marking: from metres on the chart to its place in the picture of them all
uniform vec2 mark_b[32];
uniform vec4 mark_c[32];        // its cell in that picture: middle, half its size
uniform sampler2D mask_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // the shade in its corners, how worn, what lies on it (0.5 nothing, up dust, down oil and soot)
uniform sampler2D lines_tex : filter_nearest, repeat_disable;                     // the seams and rivets, and which marking (tools/saetbyol/skin.py says how it is written)
uniform sampler2D mark_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // (colours as on the screen)
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // how the surface leans (r, g), the pattern paint chips in (b), clouds (a)
uniform vec3 lift = vec3(0.0); uniform float amb = 1.0;   // how much of the light that is all about gets to it (최종장2's night: little; the flares do the rest)
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);   // what stands round it, for its shine (SaetbyolArt.Rig.around)
uniform vec3 dust_col = vec3(0.225, 0.190, 0.140); uniform float dust = 0.55;
uniform float worn = 0.45;
uniform float wet = 0.0;        // rain on it
uniform float lamps = 0.0;      // its lamps, lit
uniform float down = 1.0;       // its wheels, down: a door that stands open has one end up in the dark of the wheels' place
uniform float power = 0.0;      // how hard its engine burns: the first's glows down its pipe
uniform vec4 pipe = vec4(0.0);  // where that pipe ends (y, z), how wide it is
uniform float blur = 0.0;       // its fan or propeller too fast to be seen: at 1 the blades are gone (SaetbyolArt.WHIRL is drawn for them)
uniform vec4 turner = vec4(-1.0, 0.0, 0.0, 0.0);   // which bone turns, its axis (y), how wide its hub
uniform float eased = 0.0;      // how much of its corners' shade is left to the game's occlusion, where that falls on it as well (the web's)
uniform vec3 tint = vec3(1.0);
uniform vec2 chart = vec2(30.72, 15.36); const float CELL = 0.015;   // the chart's size and its cell (m)
varying vec3 rp; varying vec3 rn; varying vec3 bx; varying vec3 by; varying flat int mt; varying flat int turns;
varying float occ; varying vec3 f0; varying float hid;
%s
""" + An2Art.ROUND_GLSL + """
void vertex() {
	int code = int(CUSTOM0.x + 0.5); int bone = code & 63; int b = bone * 3; mt = (code >> 6) & 63; hid = float(code >> 12) / 63.0 * down; turns = bone == int(turner.x + 0.5) && turner.x > -0.5 ? 1 : 0;
	vec4 r0 = bones[b]; vec4 r1 = bones[b + 1]; vec4 r2 = bones[b + 2];
	rp = VERTEX; rn = NORMAL; vec4 v = vec4(VERTEX, 1.0); vec3 n = NORMAL;
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v));
	NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
	bx = (MODELVIEW_MATRIX * vec4(r0.x, r1.x, r2.x, 0.0)).xyz; by = (MODELVIEW_MATRIX * vec4(r0.y, r1.y, r2.y, 0.0)).xyz;   // (which way its own x and y go, seen from the eye)
	if (float(bone) < limber.x && flex != 0.0) {
		float t = max((abs(rp.x) - limber.y) / (limber.z - limber.y), 0.0); float slope = 2.0 * t * flex / (limber.z - limber.y) * sign(rp.x);
		VERTEX.y += t * t * flex; NORMAL = normalize(vec3(NORMAL.x - slope * NORMAL.y, NORMAL.yz)); vec3 up = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz; vec3 side = (MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz; bx += up * slope; by -= side * slope;
	}
}
void fragment() {
	vec4 A = mat_a[mt]; vec4 B = mat_b[mt]; int kind = int(B.w + 0.5);
	if (turns == 1 && blur > 0.0 && length(rp.xy - vec2(0.0, turner.y)) > turner.z && fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) < blur) { discard; }
	vec3 base = A.rgb; float rough = A.a; float metal = B.x; float spec = 0.5; vec3 emis = vec3(0.0);
	vec3 k = texture(mask_tex, UV).rgb;
	// (held in: at an edge drawn in part a colour can run past its ends, and the power of a number under nothing is a black dot)
	float shade = pow(clamp(k.r * COLOR.r, 0.0, 1.0), 1.0 - eased) * (1.0 - hid); float wear = max(k.g, COLOR.b); float dirt = k.b + COLOR.g - 0.5;

	// the grain, laid on from the side of the box this point looks out of (from two of them where it turns from one to the other)
	vec3 nr = normalize(rn); vec3 dx = dFdx(rp); vec3 dy = dFdy(rp); vec3 w8 = nr * nr; w8 *= w8; w8 *= w8; w8 = max(w8 - max(w8.x, max(w8.y, w8.z)) * 0.05, vec3(0.0)); w8 /= w8.x + w8.y + w8.z;
	vec4 fine = vec4(0.0); vec4 wide = vec4(0.0); vec3 lean = vec3(0.0); vec3 sway = vec3(0.0);
	for (int i = 0; i < 3; i++) {
		float q = i == 0 ? w8.x : (i == 1 ? w8.y : w8.z); if (q <= 0.0) { continue; }
		vec2 g = i == 0 ? rp.zy : (i == 1 ? rp.xz : rp.xy); vec2 gx = i == 0 ? dx.zy : (i == 1 ? dx.xz : dx.xy); vec2 gy = i == 0 ? dy.zy : (i == 1 ? dy.xz : dy.xy);
		vec4 t = textureGrad(grain_tex, g * 2.6, gx * 2.6, gy * 2.6); vec4 u = textureGrad(grain_tex, g.yx * 0.37 + 0.37, gx.yx * 0.37, gy.yx * 0.37); fine += t * q; wide += u * q;
		vec2 s = (t.rg * 2.0 - 1.0) * B.y; vec2 o = u.gr * 2.0 - 1.0;
		lean += (i == 0 ? vec3(0.0, s.y, s.x) : (i == 1 ? vec3(s.x, 0.0, s.y) : vec3(s, 0.0))) * q; sway += (i == 0 ? vec3(0.0, o.y, o.x) : (i == 1 ? vec3(o.x, 0.0, o.y) : vec3(o, 0.0))) * q;
	}
	float cloud = wide.a * 0.65 + fine.a * 0.35;

	// ---- its skin: the markings, the sheets it is made of ----
	vec2 m = UV2 * chart; vec2 mx = dFdx(m); vec2 my = dFdy(m);
	if (kind <= 1) {
		vec2 cell = floor(m / CELL); vec4 L = texelFetch(lines_tex, ivec2(cell), 0) * 255.0; int ta = int(L.a + 0.5); int id = ta & 31;
		base *= tint;
		if (id > 0) {
			vec4 M = mark_a[id - 1]; vec4 C = mark_c[id - 1]; vec2 p = vec2(dot(M.xy, m), dot(M.zw, m)) + mark_b[id - 1]; vec2 px = vec2(dot(M.xy, mx), dot(M.zw, mx)); vec2 py = vec2(dot(M.xy, my), dot(M.zw, my));
			vec4 t = textureGrad(mark_tex, p, px, py); vec2 e = clamp((C.zw - abs(p - C.xy)) / max(abs(px) + abs(py), vec2(1e-6)) + 0.5, 0.0, 1.0); t.a *= e.x * e.y;   // (no further than its own cell)
			t.rgb *= t.rgb * (t.rgb * 0.305306011 + 0.682171111) + 0.012522878; base = mix(base, t.rgb, t.a * (0.97 - 0.02 * smoothstep(0.55, 0.9, fine.b)));
		}
		if (kind == 0) {
			float pan = float(ta >> 5) / 7.0 - 0.5; int tb = int(L.b + 0.5);
			base *= 1.0 + pan * 0.055; rough += pan * 0.05;                              // (no two sheets alike)
			lean += sway * 0.0085;                                                      // (thin sheet, drawn in a little at its rivets)
			float det = mx.x * my.y - mx.y * my.x; float id2 = abs(det) > 1e-13 ? 1.0 / det : 0.0;
			vec3 Tu = (dx * my.y - dy * mx.y) * id2; vec3 Tv = (dy * mx.x - dx * my.x) * id2; vec2 s = vec2(length(Tu), length(Tv)); Tu /= max(s.x, 1e-4); Tv /= max(s.y, 1e-4);   // (which way the chart's two axes run on it, and how it is stretched)
			vec2 fw = vec2(length(vec2(mx.x, my.x)), length(vec2(mx.y, my.y))) * s + 2e-5; float cut = 0.0; float pin = 0.0;       // (a pixel's width across each, m)
			if (tb > 0 && id2 != 0.0 && min(fw.x, fw.y) < 0.03) {
				vec2 off = (L.rg - 128.0) * 0.0005 - (m - (cell + 0.5) * CELL);
				for (int i = 0; i < 2; i++) {
					int t = i == 0 ? tb & 15 : tb >> 4; if (t == 0) { continue; }      // 1 two sheets that meet, riveted; 2 a row of rivets; 3 a fine cut; 4 a wide one; 5 a plate held by screws
					float x = i == 0 ? off.x * s.x : off.y * s.y; float f = i == 0 ? fw.x : fw.y; vec3 T = i == 0 ? Tu : Tv; vec3 S = i == 0 ? Tv : Tu; float al = i == 0 ? m.y : m.x; float sa = i == 0 ? s.y : s.x;
					float h = t == 2 ? 0.0 : (t == 4 ? 0.0032 : (t == 3 ? 0.0010 : 0.0012));
					if (h > 0.0) {
						cut = max(cut, clamp((h + f * 0.5 - abs(x)) / f, 0.0, 1.0) * min(1.0, pow(2.0 * h / f, 0.6)) * (t == 4 ? 1.0 : 0.80));
						float e = abs(x) - h; if (e > 0.0) { lean += T * sign(x) * smoothstep(0.0022, 0.0, e) * 0.16 * clamp(1.4 - f / 0.0015, 0.0, 1.0); }   // (the edge of a sheet rounds off into it)
					}
					if (t == 3 || t == 4) { continue; }
					float R = t == 5 ? 0.0046 : 0.0033; float P = (t == 5 ? 0.075 : 0.036) * max(floor(1.0 / max(sa, 0.05) + 0.5), 1.0); float c0 = t == 2 ? 0.0 : (t == 5 ? 0.018 : 0.014) * (x > 0.0 ? 1.0 : -1.0);
					vec2 r = vec2(c0 - x, (fract(al / P) - 0.5) * P * sa); float q = length(r) / R; float see = clamp(1.6 - f / R, 0.0, 1.0);
					if (q < 1.45 && see > 0.0) {   // (flush, but for the ring round each; a screw has its slot)
						if (q < 1.0) { lean -= (T * r.x + S * r.y) / R * (t == 5 ? 0.22 : 0.42) * see; if (t == 5) { pin = max(pin, (abs(r.x + r.y * 0.6) < 0.0007 ? 0.9 : 0.0) * see * clamp(1.5 - f / 0.0012, 0.0, 1.0)); } }
						pin = max(pin, smoothstep(0.40, 0.05, abs(q - 1.02)) * see);
					}
				}
			}
			base *= 1.0 - 0.86 * cut; base *= 1.0 - 0.36 * pin; rough = mix(rough, 0.8, cut * 0.8); shade *= 1.0 - 0.35 * cut;
		}
	}

	// ---- what it is ----
	if (kind <= 2 || kind == 8) {   // paint: a little different each piece, bleached where the sun gets at it
		if (kind <= 1) { spec = 0.45; }
		base *= 0.93 + 0.13 * cloud; if (kind == 2) { base *= 0.95 + 0.10 * COLOR.a; }
		base = mix(base, base * vec3(1.10, 1.09, 1.06) + 0.002, smoothstep(0.3, 0.95, rn.y) * 0.35);
		rough += (fine.a - 0.5) * 0.06 + (wide.b - 0.5) * 0.09;
		float c = clamp(wear * wear * B.z * worn * 1.15, 0.0, 1.0) * 0.72; float n = fine.b * 0.60 + wide.b * 0.40;
		float chip = c > 0.004 ? smoothstep(1.0 - c, 1.035 - c, n) : 0.0; float rim = c > 0.004 ? smoothstep(0.84 - c, 1.0 - c, n) * (1.0 - chip) : 0.0;
		base = mix(base, base * 1.35 + 0.01, rim * 0.5); base = mix(base, vec3(0.33, 0.325, 0.31), chip); metal = mix(metal, 0.45, chip); rough = mix(rough, 0.50, chip);
	} else if (kind == 3) {   // bare metal: handled, a little tarnished
		base *= 0.78 + 0.36 * cloud; rough += (cloud - 0.5) * 0.18 - wear * 0.05;
	} else if (kind == 5) {   // turned on a lathe: fine rings round its axis
		vec2 c = rp.xy - vec2(0.0, turner.y); float g = (rp.z + length(c) * 0.4) * 6.0; float gx = dFdx(g); float gy = dFdy(g); float ring = textureGrad(grain_tex, vec2(g, 0.31), vec2(gx, 0.0), vec2(gy, 0.0)).r + textureGrad(grain_tex, vec2(g * 0.23, 0.77), vec2(gx, 0.0) * 0.23, vec2(gy, 0.0) * 0.23).r - 1.0;
		lean += normalize(cross(vec3(-c.y, c.x, 1e-5), nr) + vec3(0.0, 0.0, 1e-5)) * ring * 0.35; base *= 0.88 + 0.16 * cloud + ring * 0.30; rough += (cloud - 0.5) * 0.10;
	} else if (kind == 7) {   // hot metal: burnt a little brown and blue
		base *= 0.74 + 0.48 * cloud; base = mix(base, base * vec3(0.62, 0.58, 0.66), smoothstep(0.45, 0.78, wide.b) * 0.6); rough += (cloud - 0.5) * 0.24;
	} else if (kind == 4) {   // rubber: greyed where the weather gets at it
		base *= 0.80 + 0.45 * cloud; base = mix(base, vec3(0.052, 0.050, 0.046), wear * 0.12 + 0.08 * wide.a);
	} else if (kind == 6) { emis += base * lamps * 7.0; }
	if (power > 0.0 && pipe.z > 0.0 && kind != 6) {   // (down its pipe: dull red, brighter the deeper)
		float deep = smoothstep(pipe.y - 0.02, pipe.y + 0.75, rp.z) * smoothstep(pipe.y + 1.8, pipe.y + 1.2, rp.z) * step(length(rp.xy - vec2(0.0, pipe.x)), pipe.z); emis += vec3(1.0, 0.30, 0.055) * deep * deep * power * power * 1.3;
	}

	// ---- what lies on it: dust, and oil and soot ----
	if (kind != 6 && kind != 10 && kind != 9) {
		float du = clamp(dirt * 2.0 - 1.0, 0.0, 1.0) * dust; float oi = clamp(1.0 - dirt * 2.0, 0.0, 1.0);
		float cl = fine.a * 0.45 + wide.a * 0.55; float d = max(du * (0.46 + 0.72 * cl) * 0.62, smoothstep(0.55, 0.98, du + (cl - 0.5) * 0.62) * 0.80);   // (a thin film of it, caked where there is much)
		base = mix(base, dust_col * (0.76 + 0.40 * fine.a), d); rough = mix(rough, 0.92, d); metal *= 1.0 - 0.9 * d; spec = mix(spec, 0.22, d); lean *= 1.0 - 0.4 * d;
		base *= mix(vec3(1.0), vec3(0.30, 0.275, 0.25), oi); rough = mix(rough, 0.42, oi * 0.5);
	}
	if (kind == 6) { spec = 0.62; shade = mix(shade, 1.0, 0.5); }
	if (kind == 9) { spec = 0.85; }
	if (kind == 10) { spec = 0.12; }
	if (wet > 0.0) { base *= 1.0 - 0.35 * wet * (1.0 - metal); rough = mix(rough, 0.13, wet * (0.45 + 0.5 * max(rn.y, 0.0))); }
	rough = clamp(rough, 0.04, 1.0);

	// ---- the light on it: what the engine's lamps give (light() below), and the sky and the ground in its shine ----
	lean -= nr * dot(lean, nr); vec3 bz = cross(bx, by);
	vec3 N = normalize(NORMAL - (bx * lean.x + by * lean.y + bz * lean.z)); NORMAL = N;
	vec3 wn = (INV_VIEW_MATRIX * vec4(N, 0.0)).xyz; vec3 wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; float nv = clamp(dot(N, VIEW), 0.0, 1.0);
	vec3 rad = round_about(reflect(-wv, wn), rough);
	f0 = mix(vec3(0.16 * spec * spec), base, metal); if (kind == 9) { f0 = mix(vec3(0.045, 0.050, 0.085), vec3(0.075, 0.045, 0.060), nv); } occ = shade;   // (a lens: bloomed, violet square on and blue aslant)
	vec4 q = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04); float a4 = min(q.x * q.x, exp2(-9.28 * nv)) * q.x + q.y; vec2 ab = vec2(-1.04, 1.04) * a4 + q.zw;
	float so = clamp(pow(nv + shade, exp2(-16.0 * rough - 1.0)) - 1.0 + shade, 0.0, 1.0);
	emis += rad * (f0 * ab.x + ab.y * clamp(50.0 * f0.g, 0.0, 1.0)) * so;
	emis += base * (1.0 - metal) * ground * clamp(0.5 - 0.5 * wn.y, 0.0, 1.0) * shade;   // (what the ground gives back to its underside: the game's own light from round about is the same from above and below)
	emis += base * lift; ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; AO = shade * amb; AO_LIGHT_AFFECT = 0.0; EMISSION = albedo_of(emis); HAZE
}
""" + VulcanArt.LIGHT_GLSL

## the blur of its propeller, or of the fan down its intake: thin, darker toward the hub, what is painted on the blades a ring, two bright fans where the light comes off them
const WHIRL_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, unshaded;
uniform float blur = 0.0; uniform float turn = 0.0; uniform vec3 lit = vec3(0.55, 0.58, 0.60); uniform vec4 size = vec4(1.45, 0.30, 3.0, 0.20);   // how far out, from where, how many blades, how broad
uniform vec4 band = vec4(0.0); uniform vec3 col = vec3(0.02); uniform vec3 ring = vec3(0.60, 0.43, 0.03);
varying vec2 p;
%s
void vertex() { p = VERTEX.xy; }
void fragment() {
	float r = length(p); float a = atan(p.y, p.x); float e = fwidth(r) + 0.004; float inside = smoothstep(size.x + e, size.x - e, r) * smoothstep(size.y - e, size.y + 0.04, r); float t = r / size.x;
	float tip = max(smoothstep(band.x - e, band.x + e, r) * smoothstep(band.y + e, band.y - e, r), smoothstep(band.z - e, band.z + e, r)) * step(0.001, band.x);
	float blade = size.z * size.w * mix(0.60, 1.0, smoothstep(0.2, 0.55, t)) * mix(1.0, 0.45, smoothstep(0.72, 1.0, t)) / (6.2831853 * max(r, size.y));
	float ghost = 0.72 + 0.50 * pow(0.5 + 0.5 * cos(size.z * (a - turn)), 3.0); float fan = pow(0.5 + 0.5 * cos(2.0 * (a - 0.62)), 9.0) * smoothstep(0.10, 0.45, t);
	vec3 c = mix(col, ring, tip) * lit * 1.5 + lit * fan * 0.26;
	ALBEDO = albedo_of(c); ALPHA = clamp(blade * 1.25 * ghost + fan * 0.07, 0.0, 0.90) * inside * smoothstep(0.0, 0.8, blur);
}
"""

## what casts its shadow: places alone, by the same bones
const SHADE_SHADER := """
shader_type spatial;
render_mode cull_back, unshaded;
""" + BONES_GLSL + """
void vertex() {
	int bone = int(CUSTOM0.x + 0.5); int b = bone * 3; vec4 v = vec4(VERTEX, 1.0); VERTEX = vec3(dot(bones[b], v), dot(bones[b + 1], v), dot(bones[b + 2], v));
	if (float(bone) < limber.x) { float t = max((abs(v.x) - limber.y) / (limber.z - limber.y), 0.0); VERTEX.y += t * t * flex; }
}
void fragment() { ALBEDO = vec3(0.0); }
"""

## a missile's fire: a cone of it behind, white at its root
const FLAME_SHADER := """
shader_type spatial;
render_mode blend_add, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled, unshaded;
uniform float burn = 1.0;
varying float along;
%s
void vertex() { along = 0.5 - VERTEX.y / 1.5; VERTEX.y = 0.75 - 1.5 * along * burn * (0.86 + 0.14 * sin(TIME * 61.0) * sin(TIME * 37.0 + 1.3)); }
void fragment() {
	float n = abs(dot(normalize(NORMAL), VIEW)); float a = clamp(along, 0.0, 1.0); float core = pow(n, 1.6) * pow(1.0 - a, 1.4);
	vec3 c = mix(vec3(1.0, 0.36, 0.07), vec3(1.0, 0.86, 0.60), smoothstep(0.35, 0.95, core)) * core * 5.0 * burn; ALBEDO = albedo_of(c); ALPHA = 1.0;
}
"""

static func _rows(kind: int) -> Dictionary:   # MATS and the markings as the shader's tables, in the order of the mesh's own lists
	if not _table.has(kind):
		var a := PackedVector4Array(); var b := PackedVector4Array(); var ma := PackedVector4Array(); var mb := PackedVector2Array(); var mc := PackedVector4Array()
		for n: String in mesh(kind).get_meta("mats"):
			var m: Array = MATS[n]; var c: Array = HAZE if kind == S9 and n in REPAINT else m[0]; a.push_back(Vector4(c[0], c[1], c[2], m[1])); b.push_back(Vector4(m[2], m[3], m[4], m[5]))
		while a.size() < NMAT: a.push_back(Vector4.ZERO); b.push_back(Vector4.ZERO)
		var q: PackedFloat32Array = mesh(kind).get_meta("marks")
		for i in q.size() / 11: var o := i * 11; ma.push_back(Vector4(q[o], q[o + 1], q[o + 2], q[o + 3])); mb.push_back(Vector2(q[o + 4], q[o + 5])); mc.push_back(Vector4(q[o + 7], q[o + 8], q[o + 9] * 0.5, q[o + 10] * 0.5))
		while ma.size() < NMARK: ma.push_back(Vector4.ZERO); mb.push_back(Vector2.ZERO); mc.push_back(Vector4.ZERO)
		_table[kind] = {"mat_a": a, "mat_b": b, "mark_a": ma, "mark_b": mb, "mark_c": mc}
	return _table[kind]

static func _material(kind: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new(); mat.shader = shader(); var t := _rows(kind); for k: String in t: mat.set_shader_parameter(k, t[k])
	mat.set_shader_parameter("mask_tex", Gfx.pic(DIR + "%s_mask.webp" % KEY[kind])); mat.set_shader_parameter("lines_tex", load(DIR + "%s_lines.webp" % KEY[kind]))
	mat.set_shader_parameter("mark_tex", Gfx.pic(DIR + "mark.webp")); mat.set_shader_parameter("grain_tex", load(VulcanArt.DIR + "vulcan_grain.webp")); mat.set_shader_parameter("chart", mesh(kind).get_meta("chart"))
	if not Gfx.fplus: mat.set_shader_parameter("eased", 0.6)
	return mat

## its picture, and the light mesh that casts its shadow: on the computer the engine's own, on the web for the game's picture of what the sun is kept from (MoonShadow)
static func _shown(root: Node3D, m: Mesh, s: Mesh, mat: Material, box: AABB) -> Array:
	var mi := MeshInstance3D.new(); mi.name = "Body"; mi.mesh = m; mi.custom_aabb = box; mi.material_override = mat; root.add_child(mi)
	if _cast == null: _cast = Shader.new(); _cast.code = SHADE_SHADER
	var st := MeshInstance3D.new(); st.name = "Shade"; st.mesh = s; st.custom_aabb = box; var sm := ShaderMaterial.new(); sm.shader = _cast; st.material_override = sm; root.add_child(st)
	if Gfx.fplus: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	st.layers = 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)
	return [mi, st, sm]

## how it stands on level ground, its nose wheel and its two main ones all touching (what to put its root at, for a place at + a turn yaw)
static func stand(kind: int, at := Vector3.ZERO, yaw := 0.0) -> Transform3D:
	var q: Dictionary = mesh(kind).get_meta("legs"); var n: Vector3 = q.nwheel; var w: Vector3 = q.wheel; var d := Vector2(n.z - w.z, n.y - w.y)
	var up := asin((float(q.nr) - float(q.r)) / d.length()) - atan2(d.y, d.x); var b := Basis(Vector3.RIGHT, -up)
	return Transform3D(Basis(Vector3.UP, yaw) * b, at + Vector3(0, float(q.nr) - (b * n).y, 0))

## one of them, under parent, its wheels down (gear 0 and pose() for one in the air; stand() for one on the ground)
static func make(parent: Node3D, kind: int, where := Transform3D.IDENTITY) -> Rig:
	var r := Rig.new(); r.kind = kind; r.root = Node3D.new(); r.root.name = "Saetbyol" + ["4", "9"][kind]; r.root.transform = where; parent.add_child(r.root)
	var m := mesh(kind); r.mat = _material(kind); var s := _shown(r.root, m, shade_mesh(kind), r.mat, (m.get_meta("box") as AABB).grow(0.3)); r.mi = s[0]; r.stand = s[1]; r.smat = s[2]
	if _whirl == null: _whirl = Shader.new(); _whirl.code = WHIRL_SHADER % Gfx.ALBEDO_GLSL
	r.whirl = MeshInstance3D.new(); r.whirl.name = "Whirl"; var qm := QuadMesh.new(); r.whirl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.whirl.visible = false; r.wmat = ShaderMaterial.new(); r.wmat.shader = _whirl; r.whirl.mesh = qm; r.whirl.material_override = r.wmat; r.root.add_child(r.whirl)
	r.setup(m)
	var c: Vector3 = r.p[r.bone("fan" if kind == S4 else "prop")]
	if kind == S4:   # (its fan, down the intake: twenty-four blades close together; and the pipe behind)
		r.whirl.position = c; r.wmat.set_shader_parameter("size", Vector4(0.428, 0.112, 24.0, 0.088)); r.wmat.set_shader_parameter("col", Vector3(0.075, 0.075, 0.078)); qm.size = Vector2.ONE * 0.88; r.mat.set_shader_parameter("turner", Vector4(r.bone("fan"), c.y, 0.114, 0.0)); r.mat.set_shader_parameter("pipe", r.legs.pipe)
	else:
		r.whirl.position = c; r.wmat.set_shader_parameter("size", Vector4(1.45, 0.29, 3.0, 0.20)); r.wmat.set_shader_parameter("band", Vector4(1.169, 1.237, 1.305, 0.0)); r.wmat.set_shader_parameter("col", Vector3(0.0175, 0.0176, 0.0182)); qm.size = Vector2.ONE * 2.96; r.mat.set_shader_parameter("turner", Vector4(r.bone("prop"), c.y, 0.326, 0.0))
	r.pose()
	return r

## one missile by itself, its middle at its node, its nose to +z: what launch() lets go of. burn: its fire (0 .. 1)
class Round:
	var root: Node3D; var mat: ShaderMaterial; var smat: ShaderMaterial; var flame: MeshInstance3D; var fmat: ShaderMaterial
	func burn(k: float) -> void: flame.visible = k > 0.01; fmat.set_shader_parameter("burn", k)
	func tail() -> Vector3: return root.global_transform * Vector3(0, 0, -0.89)

static func missile(parent: Node3D, where := Transform3D.IDENTITY) -> Round:
	var r := Round.new(); r.root = Node3D.new(); r.root.name = "Missile"; r.root.transform = where; parent.add_child(r.root); var m := round_mesh(); r.mat = _material(S9)
	var s := _shown(r.root, m, round_shade(), r.mat, m.get_aabb().grow(0.05)); r.smat = s[2]; var rows := PackedVector4Array([Vector4(1, 0, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0, 1, 0)]); rows.resize(NBONE * 3)
	for q: ShaderMaterial in [r.mat, r.smat]: q.set_shader_parameter("bones", rows); q.set_shader_parameter("limber", Vector3(0, 1, 2))
	if _flame == null: _flame = Shader.new(); _flame.code = FLAME_SHADER % Gfx.ALBEDO_GLSL
	r.flame = MeshInstance3D.new(); r.flame.name = "Flame"; var c := CylinderMesh.new(); c.top_radius = 0.062; c.bottom_radius = 0.015; c.height = 1.5; c.radial_segments = 20; c.rings = 8; c.cap_top = false; c.cap_bottom = false; r.flame.mesh = c; r.fmat = ShaderMaterial.new(); r.fmat.shader = _flame; r.flame.material_override = r.fmat
	r.flame.transform = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)), Vector3(0, 0, -0.88 - 0.75)); r.flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.root.add_child(r.flame); r.burn(0.0)
	return r

class Rig:
	var kind := S4; var root: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D; var smat: ShaderMaterial; var whirl: MeshInstance3D; var wmat: ShaderMaterial
	# where its parts stand: degrees, but where it says otherwise (tools/saetbyol/s4_rig.py and s9_rig.py reckon them the same)
	var spin := 0.0           # the first's fan, the second's propeller
	var blur := 0.0           # it too fast to be seen (0 .. 1: the blades gone, a disc in their place)
	var ail := 0.0            # the ailerons, + it rolls to its left
	var flap := 0.0           # the flaps (0 .. 30)
	var spoil := 0.0          # the first's spoilers (0 .. 50)
	var pitch := 0.0          # the tail's two planes together, + its nose goes up
	var yaw := 0.0            # and against one another (with the second's lower fin), + its nose goes to its left
	var gear := 1.0           # its wheels (0 folded away, the doors shut .. 1 down)
	var steer := 0.0          # the nose wheel turned
	var roll := 0.0           # its wheels, rolling
	var pan := 0.0            # the second's camera: round, and down
	var tilt := 0.0
	var flex := 0.0           # how far the tips of its wings have risen (m): 0 on the ground, REST in the air
	var power := 0.0          # how hard its engine burns (0 .. 1: the glow down the first's pipe)
	var gone: Array[bool] = []        # which of the second's missiles have left: from the outermost in, the left one of each pair first
	var bones := {}; var legs := {}; var g: Array[Transform3D] = []; var rows := PackedVector4Array(); var p := PackedVector3Array(); var d := PackedVector3Array(); var limber := Vector3.ZERO
	const REST := [0.6, 0.35]
	const MIRROR := Vector3(-1, 1, 1)

	func setup(m: Mesh) -> void:
		var a: PackedFloat32Array = m.get_meta("axes"); var n: PackedStringArray = m.get_meta("names"); legs = m.get_meta("legs"); limber = m.get_meta("limber")
		for b in n.size(): bones[n[b]] = b; p.push_back(Vector3(a[b * 6], a[b * 6 + 1], a[b * 6 + 2])); d.push_back(Vector3(a[b * 6 + 3], a[b * 6 + 4], a[b * 6 + 5])); g.push_back(Transform3D.IDENTITY)
		rows.resize(NBONE * 3); if kind == S9: gone.resize(ROUNDS)
		for q: ShaderMaterial in [mat, smat]: q.set_shader_parameter("limber", limber)

	func bone(n: String) -> int: return bones[n]
	## a turn about an axis that goes through a point
	static func _about(o: Vector3, v: Vector3, deg: float) -> Transform3D: var q := Basis(v, deg_to_rad(deg)); return Transform3D(q, o - q * o)
	func _turn(b: int, deg: float) -> Transform3D: return _about(p[b], d[b], deg)
	static func _move(v: Vector3) -> Transform3D: return Transform3D(Basis.IDENTITY, v)
	## what looked from a to b looking from a to c, turned about o
	static func _aim(o: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Transform3D:
		var u := (b - a).normalized(); var v := (c - a).normalized(); var x := u.cross(v); var s := x.length()
		return Transform3D.IDENTITY if s < 1e-9 else _about(o, x / s, rad_to_deg(atan2(s, u.dot(v))))
	static func _soft(t: float) -> float: return t * t * (3.0 - 2.0 * t)

	## the parts put where the numbers above say, and the shaders told
	func pose() -> void:
		if kind == S4: _pose4()
		else: _pose9()
		for b in g.size():
			var x := g[b]; var s := x.basis; var c := x.origin; var w := b * 3
			rows[w] = Vector4(s.x.x, s.y.x, s.z.x, c.x); rows[w + 1] = Vector4(s.x.y, s.y.y, s.z.y, c.y); rows[w + 2] = Vector4(s.x.z, s.y.z, s.z.z, c.z)
		for i in gone.size():
			if gone[i]: for k in 3: rows[(6 + i) * 3 + k] = Vector4.ZERO   # (its missiles are bones 6 to 13)
		for q: ShaderMaterial in [mat, smat]: q.set_shader_parameter("bones", rows); q.set_shader_parameter("flex", flex)
		mat.set_shader_parameter("blur", blur); mat.set_shader_parameter("power", power); mat.set_shader_parameter("down", clampf(gear * 3.0, 0.0, 1.0)); whirl.visible = blur > 0.02; wmat.set_shader_parameter("blur", blur); wmat.set_shader_parameter("turn", deg_to_rad(spin))

	func _both(n: String, deg: float, twin := -1.0) -> void:   # a pair: the left's turn, and the right's (twin: -1 the same seen in a mirror, 1 the same way about)
		var b: int = bones[n + "_l"]; g[b] = _turn(b, deg); b = bones[n + "_r"]; g[b] = _turn(b, deg * twin)

	func _pose4() -> void:
		g[bones.fan] = _turn(bones.fan, spin)
		# the doors open first, the legs come down after them
		var dr := minf(1.0, gear / 0.35); var lg := _soft(clampf((gear - 0.25) / 0.75, 0.0, 1.0)); var o: Dictionary = legs.open
		var nl: int = bones.nleg; var q := _turn(nl, -92.5 * (1.0 - lg)); g[nl] = q; g[bones.nfork] = q * _turn(bones.nfork, steer); g[bones.nwheel] = g[bones.nfork] * _turn(bones.nwheel, roll * 1.62)
		var kn: Vector3 = legs.nknee; var an: Vector3 = legs.nanch; var k := q * kn; g[bones.nbrace] = _aim(an, an, kn, k); g[bones.nrod] = _move(k - kn) * _aim(kn, kn, an, kn + (an - k))
		_both("ail", ail, 1.0); _both("flap", -flap); _both("spoil", spoil); _both("ndoor", float(o.ndoor) * dr); _both("mdoor", -float(o.mdoor) * dr); _both("odoor", -float(o.odoor) * dr)
		for i in 2:
			var s := 1.0 - 2.0 * i; var e: String = ["_l", "_r"][i]; var m := Vector3(s, 1, 1); var b: int = bones["rud" + e]; g[b] = _turn(b, pitch * s - yaw)
			b = bones["mleg" + e]; q = _turn(b, -90.0 * (1.0 - lg) * s); g[b] = q; b = bones["mwheel" + e]; g[b] = q * _turn(b, roll * s)
			kn = legs.knee * m; an = legs.anch * m; k = q * kn; g[bones["mbrace" + e]] = _aim(an, an, kn, k); g[bones["mrod" + e]] = _move(k - kn) * _aim(kn, kn, an, kn + (an - k))
			b = bones["mfold" + e]; g[b] = g[bones["mdoor" + e]] * _turn(b, -float(o.mfold) * dr * s)

	func _pose9() -> void:
		g[bones.prop] = _turn(bones.prop, spin); g[bones.vrud] = _turn(bones.vrud, yaw); g[bones.cam] = _turn(bones.cam, pan); g[bones.eye] = g[bones.cam] * _turn(bones.eye, tilt)
		var dr := minf(1.0, gear / 0.3); var f := 1.0 - _soft(clampf((gear - 0.2) / 0.8, 0.0, 1.0)); var o: Dictionary = legs.open
		var nl: int = bones.nleg; var q := _turn(nl, float(legs.fold) * f); g[nl] = q; g[bones.nfork] = q * _turn(bones.nfork, steer * (1.0 - f)); g[bones.nwheel] = g[bones.nfork] * _turn(bones.nwheel, roll * float(legs.r) / float(legs.nr))
		_both("ail", ail, 1.0); _both("flap", -flap); _both("ndoor", float(o.ndoor) * dr); _both("mdoor", float(o.mdoor) * dr)
		var k0: Vector3 = legs.k0; var p0: Vector3 = legs.p0; var k1: Vector3 = legs.k1; var w0: Vector3 = legs.w0; var hid := (legs.w1 as Vector3) - p0 - (k1 - p0).normalized() * k0.distance_to(p0)   # (from the folded leg's end to the folded wheel)
		for i in 2:
			var s := 1.0 - 2.0 * i; var e: String = ["_l", "_r"][i]; var m := Vector3(s, 1, 1); var b: int = bones["rud" + e]; g[b] = _turn(b, pitch * s - yaw)
			b = bones["mleg" + e]; q = _about(p0 * m, d[bones.mleg_l] * m, float(legs.swing) * f * s); g[b] = q; var kn := k0 * m; var k := q * kn
			g[bones["mfoot" + e]] = _move(k - kn) * _about(kn, Vector3.RIGHT, 35.0 * f) * _about(kn, Vector3.UP, 90.0 * f * s)
			var c := k + ((w0 - k0) * (1.0 - f) + hid * f) * m; g[bones["mwheel" + e]] = _move(c - w0 * m) * _about(w0 * m, Vector3.RIGHT, 90.0 * f + roll)

	## how far the wings have bent up at x (from its middle): what hangs on them goes with them
	func bend(x: float) -> float: var t := maxf((absf(x) - limber.y) / (limber.z - limber.y), 0.0); return t * t * flex
	## a place given at rest, on a bone, where it is now (in its own frame, and in the world)
	func on(what: String, v: Vector3) -> Vector3: var b: int = bones[what]; return g[b] * v + (Vector3(0, bend(v.x), 0) if b < int(limber.x) else Vector3.ZERO)
	func at(what: String, v: Vector3) -> Vector3: return root.global_transform * on(what, v)

	## the second's missiles: how many are left, where the i-th hangs (its middle), and the next to go (-1 when none is left: the outermost pair first, one side and then the other, so that it stays level)
	func left() -> int: return gone.count(false)
	func hung(i: int) -> Transform3D: var a: PackedFloat32Array = legs.ms; var o := (i / 2) * 3; var c := Vector3(a[o], a[o + 1], a[o + 2]) * (Vector3.ONE if i % 2 == 0 else MIRROR); return Transform3D(Basis.IDENTITY, c + Vector3(0, bend(c.x), 0))
	func next() -> int: return gone.find(false)
	## the next one let go under parent, where it hung and as it hung (null when all eight have gone): what flies it from there is the stage's
	func launch(parent: Node3D) -> Round:
		var i := next(); if i < 0: return null
		gone[i] = true; pose(); var r := SaetbyolArt.missile(parent); r.root.global_transform = root.global_transform * hung(i); return r
	func reload() -> void: gone.fill(false); pose()

	## what stands round it, for its shine: the sky at the horizon and overhead, the ground (the light that comes off each)
	func around(horizon: Color, zenith: Color, ground: Color) -> void:
		SaetbyolArt.surround(mat, horizon, zenith, ground); wmat.set_shader_parameter("lit", Vector3(horizon.r, horizon.g, horizon.b) * (0.85 if kind == S9 else 0.30))

static func surround(m: ShaderMaterial, horizon: Color, zenith: Color, ground: Color) -> void:
	m.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b)); m.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b)); m.set_shader_parameter("ground", Vector3(ground.r, ground.g, ground.b))
