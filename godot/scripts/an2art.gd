class_name An2Art
extends RefCounted
## The final chapter's AN-2 (1.102.0, the owner's: "일단 이 복엽기인 AN-2기 최고화질로 3D모델링부터 만들어. … 낙하산으로 북한군
## 2명씩 내려보내고, 기관총을 양쪽에 1개,총 2개씩 달고있지.", with six pictures and a film to go by): the biplane to look at, its
## shape and its paint taken from the owner's pictures (tools/an2 builds the meshes and the pictures in art/an2). The two guns
## at its cabin windows are outward shapes of no real kind. What it does in the stage is not here yet: only how it looks and moves.
## One mesh, one material, one call for the whole of it, every piece on one of 30 bones posed here and given to the shader in a
## uniform (no Skeleton3D); its panes, the blur of its propeller and the light mesh that casts its shadow are three more.
## Its skin is not one great picture: where a point lies on it (UV2) is a place on a chart 15 mm to the cell (tools/an2/form.py's
## AREA) that says which of the five paints is there (an2_camo), how far the nearest seam, rivet row or rib is and of what kind
## (an2_lines) and which marking lies there (an2_index); the shader draws them from that, sharp with your eye right up to it. The
## shade in its corners, its worn paint, mud and oil are baked in one more (an2_mask), the grain is the Vulcan's.
## Its own frame: +z where its nose points, +x its left, y up, level as it flies; on the ground it sits nose up (stand()).

const DIR := "res://art/an2/"
# ---- the bones (tools/an2/rig.py's names, in its order; the mesh carries where each one turns) ----
const NB := 30
const BODY := 0; const PROP := 1; const RUDDER := 2; const ELEV := 3; const AIL := 5; const FLAPU := 7; const FLAPL := 9; const SLAT := 11   # (these in pairs: the left's, then the right's)
const LEG := 13; const OLEO := 15; const ROD := 17; const WHEEL := 19; const TFORK := 21; const TWHEEL := 22; const DOOR := 23; const GUNY := 24; const GUNP := 26; const HEAD := 28
const BLADES := 1.80                          # how far out its propeller reaches (m), and where it turns
const HUB := Vector3(0, 0, 3.90)
const MOUTH := 0.90                           # from a side gun's ball to the end of its barrel (m)

# ---- what each piece is made of: colour (linear), roughness, metal, how deep its grain, how easily it wears, what kind ----
const SKIN := 0.0; const EDGE := 1.0; const PAINT := 2.0; const METAL := 3.0; const RUBBER := 4.0; const CLOTH := 5.0; const LAMP := 6.0; const HOT := 7.0; const BLADE := 8.0; const FLESH := 9.0; const DARK := 10.0
const LG := [0.130, 0.205, 0.056]             # its light green: the paint of what is stuck on the skin
const GB := [0.0400, 0.0480, 0.0430]          # its grey-black
const BLUE := [0.076, 0.262, 0.385]           # its underside's
const PAINTS := [LG, [0.248, 0.114, 0.034], GB, BLUE, [0.0520, 0.0880, 0.0360]]    # light green, brown, grey-black, blue, dark green: an2_camo's red, green, blue, alpha, and what is left
const MATS := {
	"skin": [[1.0, 1.0, 1.0], 0.52, 0.0, 0.008, 0.8, SKIN], "skin_edge": [[1.0, 1.0, 1.0], 0.52, 0.0, 0.010, 0.8, EDGE], "skin_rivet": [[0.92, 0.92, 0.92], 0.50, 0.0, 0.01, 0.6, EDGE],
	"skin_green": [LG, 0.52, 0.0, 0.02, 0.8, PAINT], "skin_dark": [GB, 0.52, 0.0, 0.02, 0.8, PAINT], "frame": [[0.112, 0.176, 0.050], 0.42, 0.0, 0.02, 0.6, PAINT],
	"blue": [BLUE, 0.42, 0.0, 0.03, 0.9, PAINT], "olive": [[0.050, 0.065, 0.034], 0.48, 0.0, 0.05, 0.8, PAINT], "olive_green": [[0.084, 0.132, 0.044], 0.44, 0.0, 0.03, 0.7, PAINT], "tstrut": [[0.072, 0.115, 0.040], 0.44, 0.0, 0.03, 0.7, PAINT],
	"mast": [[0.020, 0.024, 0.022], 0.42, 0.0, 0.03, 0.5, PAINT], "pod": [[0.030, 0.100, 0.150], 0.38, 0.0, 0.03, 0.5, PAINT], "grey": [[0.20, 0.21, 0.21], 0.48, 0.0, 0.04, 0.7, PAINT], "ochre": [[0.42, 0.20, 0.05], 0.48, 0.0, 0.04, 0.8, PAINT],
	"lining": [[0.200, 0.230, 0.190], 0.62, 0.0, 0.05, 0.3, PAINT], "floor": [[0.095, 0.095, 0.085], 0.62, 0.0, 0.10, 0.9, PAINT], "lamp": [[0.70, 0.70, 0.64], 0.30, 0.0, 0.0, 0.0, LAMP], "gap": [[0.0045, 0.0045, 0.0045], 0.90, 0.0, 0.0, 0.0, DARK],
	"wire": [[0.075, 0.075, 0.075], 0.42, 0.7, 0.02, 0.0, METAL], "propeller": [[0.040, 0.050, 0.032], 0.36, 0.0, 0.02, 1.0, BLADE], "yellow": [[0.62, 0.42, 0.028], 0.42, 0.0, 0.02, 0.8, BLADE], "engine": [[0.024, 0.024, 0.025], 0.44, 0.35, 0.10, 0.4, PAINT],
	"enblue": [[0.030, 0.090, 0.140], 0.36, 0.0, 0.05, 0.7, PAINT], "exhaust": [[0.150, 0.085, 0.055], 0.58, 0.7, 0.14, 0.0, HOT], "soot": [[0.009, 0.0085, 0.008], 0.95, 0.0, 0.0, 0.0, DARK], "chrome": [[0.60, 0.60, 0.59], 0.14, 1.0, 0.01, 0.0, METAL],
	"steel": [[0.30, 0.295, 0.28], 0.36, 1.0, 0.05, 0.0, METAL], "steel_dark": [[0.070, 0.072, 0.075], 0.40, 0.8, 0.04, 0.3, METAL], "brass": [[0.46, 0.31, 0.115], 0.30, 1.0, 0.03, 0.0, METAL], "pipe": [[0.095, 0.095, 0.098], 0.30, 0.85, 0.02, 0.0, METAL],
	"dark": [[0.0070, 0.0070, 0.0072], 0.80, 0.0, 0.0, 0.0, DARK], "black": [[0.0120, 0.0120, 0.0125], 0.46, 0.0, 0.05, 0.4, PAINT], "rubber": [[0.0120, 0.0120, 0.0120], 0.56, 0.0, 0.05, 0.0, RUBBER], "tyre": [[0.0190, 0.0186, 0.0178], 0.84, 0.0, 0.20, 0.0, RUBBER],
	"lampglass": [[0.30, 0.32, 0.33], 0.05, 0.0, 0.0, 0.0, LAMP], "lampback": [[0.62, 0.62, 0.62], 0.16, 1.0, 0.0, 0.0, METAL], "navred": [[0.42, 0.010, 0.008], 0.08, 0.0, 0.0, 0.0, LAMP], "navgreen": [[0.010, 0.300, 0.075], 0.08, 0.0, 0.0, 0.0, LAMP],
	"white": [[0.62, 0.62, 0.58], 0.46, 0.0, 0.03, 0.5, PAINT], "strap": [[0.150, 0.135, 0.085], 0.88, 0.0, 0.40, 0.0, CLOTH], "leather": [[0.052, 0.030, 0.018], 0.48, 0.0, 0.10, 0.0, PAINT], "fur": [[0.160, 0.105, 0.062], 0.98, 0.0, 0.60, 0.0, CLOTH],
	"glove": [[0.034, 0.022, 0.014], 0.54, 0.0, 0.10, 0.0, PAINT], "cloth": [[0.090, 0.080, 0.048], 0.92, 0.0, 0.45, 0.0, CLOTH], "face": [[0.42, 0.235, 0.155], 0.52, 0.0, 0.04, 0.0, FLESH], "helmet": [[0.072, 0.088, 0.044], 0.52, 0.0, 0.06, 0.9, PAINT],
	"panel": [[0.034, 0.037, 0.039], 0.58, 0.0, 0.06, 0.4, PAINT], "dial": [[0.010, 0.010, 0.011], 0.16, 0.0, 0.0, 0.0, LAMP], "gunring": [[0.080, 0.115, 0.048], 0.46, 0.0, 0.04, 0.8, PAINT], "lip": [[0.300, 0.128, 0.096], 0.42, 0.0, 0.02, 0.0, FLESH]}

static var _shader: Shader = null; static var _pane: Shader = null; static var _whirl: Shader = null; static var _cast: Shader = null; static var _table := {}

## the mesh (its finest, with the lighter ones the engine takes by distance in it), its panes, and the light one that casts its shadow
static func mesh() -> ArrayMesh: return Gfx.shape(DIR + "an2.res")
static func pane_mesh() -> ArrayMesh: return load(DIR + "an2_pane.res")
static func shade_mesh() -> ArrayMesh: return load(DIR + "an2_shade.res")

static func shader() -> Shader:
	# (its own corners are shaded in its picture, as the Vulcan's: on the computer the game's occlusion leaves it be, on the web its shade is eased)
	if _shader == null: _shader = Shader.new(); _shader.code = BODY_SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND if Gfx.fplus else "", Gfx.ALBEDO_GLSL + AirbaseArt.HAZE_GLSL]
	return _shader

## the sky and the ground as a thing shows them back, no matter which renderer (its panes and its body both): needs horizon, zenith, ground and grain_tex
const ROUND_GLSL := """
vec3 round_about(vec3 r, float rough) {
	float soft = 0.03 + 0.62 * rough; vec3 sky = mix(horizon, zenith, pow(smoothstep(-0.05, 1.0, r.y), 0.62)); vec3 rad = mix(ground, sky, smoothstep(-soft, soft, r.y));
	if (rough < 0.36) {   // (what shines sharply shows a line of trees and hills between the two)
		float az = atan(r.x, r.z) * 0.63662; float h = textureLod(grain_tex, vec2(az, 0.13), 1.0).a * 0.13 + textureLod(grain_tex, vec2(az * 3.5, 0.71), 0.0).a * 0.05 - 0.03;
		rad = mix(rad, horizon * vec3(0.20, 0.23, 0.17), smoothstep(h + 0.012 + soft * 0.3, h - 0.012 - soft * 0.3, r.y) * smoothstep(-0.06 - soft * 0.4, 0.0, r.y));
	}
	return rad;
}
"""

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back;
%s
uniform vec4 bones[90];         // where each bone has gone from where it lies at rest: three rows of a matrix each
uniform vec4 mat_a[52];         // colour, roughness
uniform vec4 mat_b[52];         // metal, grain, wear, kind
uniform vec3 paints[5];         // its five paints
uniform vec4 mark_a[32];        // each marking: from metres to its place in the picture of them all
uniform vec3 mark_b[32];        // (z: whose metres, 0 the chart's; else those of its side seen square on: a round star stays round where the body tapers)
uniform sampler2D mask_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // the shade in its corners, how worn, what lies on it (0.5 nothing, up dust, down oil)
uniform sampler2D camo_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // which paint, each one's share spread soft: the edge is drawn below
uniform sampler2D lines_tex : filter_nearest, repeat_disable;                     // the seams, rivets and ribs (tools/an2/skin.py says how it is written)
uniform sampler2D index_tex : filter_nearest, repeat_disable;                     // which marking
uniform sampler2D mark_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // (colours as on the screen)
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // how the surface leans (r, g), the pattern paint chips in (b), clouds (a)
uniform vec3 lift = vec3(0.0); uniform float amb = 1.0;   // how much of the light that is all about gets to it (최종장2's night: little; the flares do the rest)
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);   // what stands round it, for its shine (An2Art.Rig.around)
uniform vec3 dust_col = vec3(0.225, 0.175, 0.115); uniform float dust = 0.6;
uniform float worn = 0.5;
uniform float wet = 0.0;        // rain on it
uniform float lamps = 0.0;      // its lamps, lit
uniform float blur = 0.0;       // its propeller too fast to be seen: at 1 the blades are gone (An2Art.WHIRL is drawn for them)
uniform float eased = 0.0;      // how much of its corners' shade is left to the game's occlusion, where that falls on it as well (the web's)
uniform vec3 tint = vec3(1.0);
uniform float gloom = 0.30;     // how much of the light from all round gets into its cabin, behind the cockpit
uniform vec4 doorway;           // the way out of its left side: the middle of it (y, z), half its height and width; and how far open its door is
uniform float open = 0.0;
const vec2 CHART = vec2(30.72, 15.36); const float CELL = 0.015;   // the chart's size and its cell (m)
varying vec3 rp; varying vec3 rn; varying vec3 bx; varying vec3 by; varying flat int mt;
varying float occ; varying vec3 f0; varying flat int cabin; varying vec3 here;
%s
""" + ROUND_GLSL + """
// its cabin is lit by its open door alone: the sun's way in from a place there, back along the light (all in the plane's own frame). The game's
// shadows end some way off and the web draws none, and from there the doorway is to be a dark hole too, not a pale wall in the sun
float let_in(vec3 at, vec3 l) {
	if (l.x < 0.02) { return 0.0; }
	vec2 q = abs(at.yz + l.yz * ((0.93 - at.x) / l.x) - doorway.xy) - doorway.zw; vec2 e = smoothstep(vec2(0.025), vec2(-0.025), q); return e.x * e.y * open;
}
#define LET_IN (cabin == 0 ? 1.0 : let_in(here, LIGHT * mat3(VIEW_MATRIX * MODEL_MATRIX)))
void vertex() {
	int code = int(CUSTOM0.x + 0.5); int b = (code & 63) * 3; mt = (code >> 6) & 63; cabin = code >> 12;
	vec4 r0 = bones[b]; vec4 r1 = bones[b + 1]; vec4 r2 = bones[b + 2];
	rp = VERTEX; rn = NORMAL; vec4 v = vec4(VERTEX, 1.0); vec3 n = NORMAL;
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); here = VERTEX;
	NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
	if (blur > 0.995 && int(mat_b[mt].w + 0.5) == 8) VERTEX = vec3(0.0, 0.0, 3.9);
	bx = (MODELVIEW_MATRIX * vec4(r0.x, r1.x, r2.x, 0.0)).xyz; by = (MODELVIEW_MATRIX * vec4(r0.y, r1.y, r2.y, 0.0)).xyz;   // (which way its own x and y go, seen from the eye)
}
void fragment() {
	vec4 A = mat_a[mt]; vec4 B = mat_b[mt]; int kind = int(B.w + 0.5);
	if (kind == 8 && blur > 0.0 && fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) < blur) { discard; }
	vec3 base = A.rgb; float rough = A.a; float metal = B.x; float spec = 0.5; vec3 emis = vec3(0.0);
	vec3 k = texture(mask_tex, UV).rgb;
	// (held in: at an edge drawn in part a colour can run past its ends, and the power of a number under nothing is a black dot)
	float shade = pow(clamp(k.r * COLOR.r, 0.0, 1.0), 1.0 - eased) * (cabin == 0 ? 1.0 : gloom); float wear = max(k.g, COLOR.b); float dirt = k.b + COLOR.g - 0.5;

	// the grain, laid on from the side of the box this point looks out of (from two of them where it turns from one to the other)
	vec3 nr = normalize(rn); vec3 dx = dFdx(rp); vec3 dy = dFdy(rp); vec3 w8 = nr * nr; w8 *= w8; w8 *= w8; w8 = max(w8 - max(w8.x, max(w8.y, w8.z)) * 0.05, vec3(0.0)); w8 /= w8.x + w8.y + w8.z;
	vec4 fine = vec4(0.0); vec4 wide = vec4(0.0); vec3 lean = vec3(0.0); vec3 sway = vec3(0.0);
	for (int i = 0; i < 3; i++) {
		float q = i == 0 ? w8.x : (i == 1 ? w8.y : w8.z); if (q <= 0.0) { continue; }
		vec2 g = i == 0 ? rp.zy : (i == 1 ? rp.xz : rp.xy); vec2 gx = i == 0 ? dx.zy : (i == 1 ? dx.xz : dx.xy); vec2 gy = i == 0 ? dy.zy : (i == 1 ? dy.xz : dy.xy);
		vec4 t = textureGrad(grain_tex, g * 2.6, gx * 2.6, gy * 2.6); vec4 u = textureGrad(grain_tex, g.yx * 0.37 + 0.37, gx.yx * 0.37, gy.yx * 0.37); fine += t * q; wide += u * q;
		vec2 s = (t.rg * 2.0 - 1.0) * B.y; vec2 o = u.gr * 2.0 - 1.0;
		if (kind == 5) { vec2 w = g * 760.0; float far = clamp(1.0 - (length(gx) + length(gy)) * 456.0, 0.0, 1.0); s += vec2(cos(w.x) * step(0.0, sin(w.y)), cos(w.y) * step(sin(w.y), 0.0)) * 0.35 * far; }   // (cloth: its weave)
		lean += (i == 0 ? vec3(0.0, s.y, s.x) : (i == 1 ? vec3(s.x, 0.0, s.y) : vec3(s, 0.0))) * q; sway += (i == 0 ? vec3(0.0, o.y, o.x) : (i == 1 ? vec3(o.x, 0.0, o.y) : vec3(o, 0.0))) * q;
	}
	float cloud = wide.a * 0.65 + fine.a * 0.35; float cloth = 0.0;

	// ---- its skin: the five paints, the markings, the sheets it is made of ----
	vec2 m = UV2 * CHART; vec2 mx = dFdx(m); vec2 my = dFdy(m);
	if (kind <= 1) {
		vec4 c = texture(camo_tex, UV2 + (vec2(fine.a, wide.a) - 0.5) * vec2(0.00026, 0.00052)); float left = clamp(1.0 - dot(c, vec4(1.0)), 0.0, 1.0);
		c *= c * c; left *= left * left; vec3 col = (paints[0] * c.r + paints[1] * c.g + paints[2] * c.b + paints[3] * c.a + paints[4] * left) / max(dot(c, vec4(1.0)) + left, 1e-5);   // (sprayed by hand: an edge some 4 cm soft)
		vec2 cell = floor(m / CELL); ivec2 at = ivec2(cell);
		int id = int(texelFetch(index_tex, at, 0).r * 255.0 + 0.5);
		if (id > 0) {
			vec4 M = mark_a[id - 1]; vec3 O = mark_b[id - 1]; bool flank = O.z != 0.0; vec2 q = flank ? rp.zy : m; vec2 qx = flank ? dx.zy : mx; vec2 qy = flank ? dy.zy : my;
			vec4 t = textureGrad(mark_tex, vec2(dot(M.xy, q), dot(M.zw, q)) + O.xy, vec2(dot(M.xy, qx), dot(M.zw, qx)), vec2(dot(M.xy, qy), dot(M.zw, qy)));
			t.rgb *= t.rgb * (t.rgb * 0.305306011 + 0.682171111) + 0.012522878; col = mix(col, t.rgb, t.a * (0.94 - 0.10 * smoothstep(0.55, 0.9, fine.b)));
		}
		if (kind == 0) {
			vec4 L = texelFetch(lines_tex, at, 0) * 255.0; int tb = int(L.b + 0.5); int ta = int(L.a + 0.5); cloth = ta >= 128 ? 1.0 : 0.0; float pan = float((ta >> 4) & 7) / 7.0 - 0.5; float str = float(ta & 15) / 15.0;
			col *= 1.0 + pan * mix(0.10, 0.03, cloth); rough += pan * 0.07 * (1.0 - cloth) + 0.05 * cloth;   // (no two sheets alike)
			lean += sway * mix(0.022, 0.014, cloth);                                    // (thin sheet, drawn in at its rivets)
			float det = mx.x * my.y - mx.y * my.x; float id2 = abs(det) > 1e-13 ? 1.0 / det : 0.0;
			vec3 Tu = (dx * my.y - dy * mx.y) * id2; vec3 Tv = (dy * mx.x - dx * my.x) * id2; vec2 s = vec2(length(Tu), length(Tv)); Tu /= max(s.x, 1e-4); Tv /= max(s.y, 1e-4);   // (which way the chart's two axes run on it, and how it is stretched)
			vec2 fw = vec2(length(vec2(mx.x, my.x)), length(vec2(mx.y, my.y))) * s + 2e-5; float cut = 0.0; float pin = 0.0;       // (a pixel's width across each, m)
			if (tb > 0 && id2 != 0.0 && min(fw.x, fw.y) < 0.03) {
				vec2 off = (L.rg - 128.0) * 0.0005 - (m - (cell + 0.5) * CELL);
				for (int i = 0; i < 2; i++) {
					int t = i == 0 ? tb & 15 : tb >> 4; if (t == 0) { continue; }
					float x = i == 0 ? off.x * s.x : off.y * s.y; float f = i == 0 ? fw.x : fw.y; vec3 T = i == 0 ? Tu : Tv; vec3 S = i == 0 ? Tv : Tu; float al = i == 0 ? m.y : m.x; float sa = i == 0 ? s.y : s.x;
					if (t == 4 || t == 8) {        // a bead pressed in the sheet
						float w = t == 4 ? 0.014 : 0.0105; float a = clamp(x / w, -1.0, 1.0); float see = clamp(1.4 - f / w, 0.0, 1.0) * str;
						lean += T * sin(3.14159 * a) * (t == 4 ? 0.50 : 0.60) * see; cut = max(cut, (t == 4 ? 0.10 : 0.30) * str * (f < w ? 1.0 - a * a : clamp((w + f * 0.5 - abs(x)) / f, 0.0, 1.0) * min(1.0, 1.33 * w / f)));
					} else if (t == 3) {            // a tape doped over a rib, stitched
						float e = abs(x) - 0.0172; float see = clamp(1.4 - f / 0.003, 0.0, 1.0); lean += T * sign(x) * smoothstep(0.0016, 0.0, abs(e)) * 0.36 * see; cut = max(cut, 0.17 * clamp((0.0016 + f * 0.5 - abs(e)) / f, 0.0, 1.0) * min(1.0, 0.0032 / f));   // (dirt along its edge)
						float in_ = clamp((0.0180 - abs(x)) / f + 0.5, 0.0, 1.0); col *= 1.0 - 0.045 * in_; vec2 r = vec2(-x, (fract(al / 0.055) - 0.5) * 0.055 * sa); float q = length(r * vec2(1.0, 0.45)) / 0.0042;
						if (q < 1.0) { lean -= (T * r.x + S * r.y * 0.4) / 0.0042 * 0.55 * clamp(1.4 - f / 0.004, 0.0, 1.0); }
					} else {
						float h = t == 6 ? 0.0024 : (t == 2 ? 0.0 : 0.00075);      // the cut between two sheets
						if (h > 0.0) { cut = max(cut, clamp((h + f * 0.5 - abs(x)) / f, 0.0, 1.0) * min(1.0, 2.0 * h / f)); }
						if (t == 5) { lean += T * smoothstep(-0.0005, 0.0, x) * smoothstep(0.0035, 0.0005, x) * 0.45 * clamp(1.4 - f / 0.002, 0.0, 1.0); }   // (one lapped over the other)
						float R = t == 7 ? 0.0050 : 0.0036; float P = t == 7 ? 0.090 : 0.034; float c0 = t == 2 ? 0.0 : (t == 7 ? 0.012 : (x > 0.0 ? 0.014 : -0.014));
						vec2 r = vec2(c0 - x, (fract(al / P) - 0.5) * P * sa); float q = length(r) / R; float see = clamp(1.6 - f / R, 0.0, 1.0);
						if (q < 1.45 && see > 0.0) { if (q < 1.0) { lean -= (T * r.x + S * r.y) / R * (t == 7 ? 0.35 : 0.80) * see; } pin = max(pin, smoothstep(0.42, 0.05, abs(q - 1.02)) * see); }
					}
				}
			}
			col *= 1.0 - 0.82 * cut; col *= 1.0 - 0.40 * pin; rough = mix(rough, 0.8, cut * 0.8); shade *= 1.0 - 0.35 * cut;
		}
		// the exhaust's soot, along its right side
		float s = 1.52 - rp.z;
		if (s > 0.0 && rp.x < -0.3 && kind == 0) {
			float w = 0.13 + 0.085 * s; float y = (rp.y + 0.44 + 0.018 * s) / w; float st = texture(grain_tex, vec2(rp.z * 0.055, rp.y * 0.95)).a;
			float so = exp(-y * y) * smoothstep(0.0, 0.5, s) * exp(-s * 0.42) * (0.55 + 0.9 * st) * smoothstep(-1.30, -1.05, rp.x); col = mix(col, vec3(0.0115, 0.0105, 0.0095), clamp(so * 1.05, 0.0, 0.86)); rough = mix(rough, 0.86, clamp(so, 0.0, 1.0));
		}
		base = col * A.rgb;
	}
	base *= tint;

	// ---- what it is ----
	if (kind <= 2 || kind == 8) {   // paint: a little different each piece, bleached where the sun gets at it
		if (kind <= 1) { spec = 0.40; }                                             // (its camouflage is flat paint: it does not turn white against the sun)
		base *= 0.86 + 0.26 * cloud; if (kind == 2) { base *= 0.93 + 0.14 * COLOR.a; }
		base = mix(base, base * vec3(1.20, 1.17, 1.12) + 0.002, smoothstep(0.3, 0.95, rn.y) * 0.40);
		rough += (fine.a - 0.5) * 0.08 + (wide.b - 0.5) * 0.10;
		float c = clamp(wear * wear * B.z * worn * 1.15, 0.0, 1.0) * 0.72; float n = fine.b * 0.60 + wide.b * 0.40;
		float chip = c > 0.004 ? smoothstep(1.0 - c, 1.035 - c, n) : 0.0; float rim = c > 0.004 ? smoothstep(0.84 - c, 1.0 - c, n) * (1.0 - chip) : 0.0;
		base = mix(base, mix(base * 1.6 + 0.006, vec3(0.175, 0.185, 0.070), 0.55), rim * 0.55 * (1.0 - 0.6 * cloth)); chip *= 1.0 - cloth;                     // (rubbed to the yellow-green under it first)
		base = mix(base, vec3(0.33, 0.325, 0.31), chip); metal = mix(metal, 0.45, chip); rough = mix(rough, 0.50, chip);                                        // (then to the bare metal, dulled by the weather: it is no mirror for the sky)
	} else if (kind == 3) {   // bare metal: handled, a little tarnished
		base *= 0.74 + 0.42 * cloud; rough += (cloud - 0.5) * 0.22 - wear * 0.05;
	} else if (kind == 7) {   // the exhaust: burnt brown and blue, sooted at its mouth
		base *= 0.70 + 0.55 * cloud; base = mix(base, vec3(0.095, 0.085, 0.105), smoothstep(0.45, 0.75, wide.b) * 0.55); base = mix(base, vec3(0.012), smoothstep(1.85, 1.60, rp.z) * 0.75); rough += (cloud - 0.5) * 0.3;
	} else if (kind == 4) {   // rubber: greyed where the weather gets at it
		base *= 0.80 + 0.45 * cloud; base = mix(base, vec3(0.052, 0.050, 0.046), wear * 0.12 + 0.08 * wide.a);
	} else if (kind == 5) { base *= 0.70 + 0.65 * cloud; base = mix(base, base * 1.7, wear * 0.35); }
	else if (kind == 9) { base *= 0.86 + 0.28 * cloud; base = mix(base, base * vec3(1.12, 0.82, 0.76), smoothstep(0.55, 0.8, wide.b) * 0.5); }
	else if (kind == 6) { emis += base * lamps * 7.0; }

	// ---- what lies on it: mud and dust, and oil ----
	if (kind != 6 && kind != 10) {
		float du = clamp(dirt * 2.0 - 1.0, 0.0, 1.0) * dust; float oi = clamp(1.0 - dirt * 2.0, 0.0, 1.0);
		float cl = fine.a * 0.45 + wide.a * 0.55; float d = max(du * (0.46 + 0.72 * cl) * 0.66, smoothstep(0.52, 0.95, du + (cl - 0.5) * 0.62) * 0.84);   // (a thin film of it, caked where there is much)
		base = mix(base, dust_col * (0.76 + 0.40 * fine.a), d); rough = mix(rough, 0.94, d); metal *= 1.0 - 0.9 * d; spec = mix(spec, 0.22, d); lean *= 1.0 - 0.4 * d;
		base *= mix(vec3(1.0), vec3(0.42, 0.38, 0.33), oi); rough = mix(rough, 0.27, oi * 0.55);
	}
	if (kind == 6) { spec = 0.62; shade = mix(shade, 1.0, 0.5); }
	if (kind == 10) { spec = 0.12; }
	if (wet > 0.0) { base *= 1.0 - 0.35 * wet * (1.0 - metal); rough = mix(rough, 0.13, wet * (0.45 + 0.5 * max(rn.y, 0.0))); }
	rough = clamp(rough, 0.04, 1.0);

	// ---- the light on it: what the engine's lamps give (light() below), and the sky and the ground in its shine ----
	lean -= nr * dot(lean, nr); vec3 bz = cross(bx, by);
	vec3 N = normalize(NORMAL - (bx * lean.x + by * lean.y + bz * lean.z)); NORMAL = N;
	vec3 wn = (INV_VIEW_MATRIX * vec4(N, 0.0)).xyz; vec3 wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; float nv = clamp(dot(N, VIEW), 0.0, 1.0);
	vec3 rad = round_about(reflect(-wv, wn), rough);
	f0 = mix(vec3(0.16 * spec * spec), base, metal); occ = shade;
	vec4 q = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04); float a4 = min(q.x * q.x, exp2(-9.28 * nv)) * q.x + q.y; vec2 ab = vec2(-1.04, 1.04) * a4 + q.zw;
	float so = clamp(pow(nv + shade, exp2(-16.0 * rough - 1.0)) - 1.0 + shade, 0.0, 1.0);
	emis += rad * (f0 * ab.x + ab.y * clamp(50.0 * f0.g, 0.0, 1.0)) * so;
	emis += base * (1.0 - metal) * ground * clamp(0.5 - 0.5 * wn.y, 0.0, 1.0) * shade;   // (what the ground gives back to its underside: the game's own light from round about is the same from above and below)
	emis += base * lift; ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; AO = shade * amb; AO_LIGHT_AFFECT = 0.0; EMISSION = albedo_of(emis); HAZE
}
""" + VulcanArt.LIGHT_GLSL

## its panes: what is behind them, a little darkened, under the sky they show back
const PANE_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 bones[90];
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);
varying vec3 rp;
%s
""" + ROUND_GLSL + """
void vertex() {
	int b = int(CUSTOM0.x + 0.5) * 3; vec4 v = vec4(VERTEX, 1.0); vec3 n = NORMAL; rp = VERTEX;
	VERTEX = vec3(dot(bones[b], v), dot(bones[b + 1], v), dot(bones[b + 2], v)); NORMAL = normalize(vec3(dot(bones[b].xyz, n), dot(bones[b + 1].xyz, n), dot(bones[b + 2].xyz, n)));
}
void fragment() {
	vec4 g = texture(grain_tex, rp.zy * 0.9 + rp.x * 0.31); vec3 N = normalize(NORMAL); if (dot(N, VIEW) < 0.0) { N = -N; } N = normalize(N + (g.rgr - 0.5) * 0.0035); NORMAL = N;
	float nv = clamp(dot(N, VIEW), 0.0, 1.0); float f = 0.045 + 0.955 * pow(1.0 - nv, 5.0); f = min(1.0, f * 1.9);   // (two faces to a pane)
	vec3 r = reflect(-(INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, (INV_VIEW_MATRIX * vec4(N, 0.0)).xyz);
	float grey = 0.10 + 0.10 * smoothstep(0.35, 0.9, g.a); float a = 1.0 - (1.0 - f) * (1.0 - grey);
	ALBEDO = albedo_of(vec3(0.020, 0.026, 0.026) * (1.0 - f)); EMISSION = albedo_of(round_about(r, 0.04) * f / max(a, 0.01)); ROUGHNESS = 0.07; SPECULAR = 0.5; ALPHA = a;
}
"""

## the blur of its propeller: thin, darker toward the hub, its yellow tips a ring, two bright fans where the light comes off the blades
const WHIRL_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, unshaded;
uniform float blur = 0.0; uniform float turn = 0.0; uniform vec3 lit = vec3(0.55, 0.58, 0.60);
varying vec2 p;
%s
void vertex() { p = VERTEX.xy; }
void fragment() {
	float r = length(p); float a = atan(p.y, p.x); float e = fwidth(r) + 0.004; float inside = smoothstep(1.80 + e, 1.80 - e, r) * smoothstep(0.10, 0.17, r);
	float tip = smoothstep(1.665, 1.690, r); float blade = 4.0 * 0.21 * mix(0.75, 1.0, smoothstep(0.2, 0.9, r)) * mix(1.0, 0.62, smoothstep(1.2, 1.8, r)) / (6.2831853 * max(r, 0.2));
	float ghost = 0.70 + 0.55 * pow(0.5 + 0.5 * cos(4.0 * (a - turn)), 3.0); float fan = pow(0.5 + 0.5 * cos(2.0 * (a - 0.62)), 9.0) * smoothstep(0.15, 0.7, r);
	vec3 c = mix(vec3(0.050, 0.058, 0.046), vec3(0.62, 0.42, 0.03), tip) * lit * 1.5 + lit * fan * 0.30;
	ALBEDO = albedo_of(c); ALPHA = clamp(blade * 1.25 * ghost + fan * 0.075, 0.0, 0.55) * inside * smoothstep(0.0, 0.8, blur);
}
"""

## what casts its shadow: places alone, by the same bones
const SHADE_SHADER := """
shader_type spatial;
render_mode cull_back, unshaded;
uniform vec4 bones[90];
void vertex() { int b = int(CUSTOM0.x + 0.5) * 3; vec4 v = vec4(VERTEX, 1.0); VERTEX = vec3(dot(bones[b], v), dot(bones[b + 1], v), dot(bones[b + 2], v)); }
void fragment() { ALBEDO = vec3(0.0); }
"""

static func _rows() -> Dictionary:   # MATS and the markings as the shader's tables, in the order of the mesh's own lists
	if _table.is_empty():
		var a := PackedVector4Array(); var b := PackedVector4Array(); var ma := PackedVector4Array(); var mb := PackedVector3Array(); var p := PackedVector3Array()
		for n: String in mesh().get_meta("mats"):
			var m: Array = MATS[n]; var c: Array = m[0]; a.push_back(Vector4(c[0], c[1], c[2], m[1])); b.push_back(Vector4(m[2], m[3], m[4], m[5]))
		while a.size() < 52: a.push_back(Vector4.ZERO); b.push_back(Vector4.ZERO)
		var q: PackedFloat32Array = mesh().get_meta("marks")
		for i in q.size() / 7: var o := i * 7; ma.push_back(Vector4(q[o], q[o + 1], q[o + 2], q[o + 3])); mb.push_back(Vector3(q[o + 4], q[o + 5], q[o + 6]))
		while ma.size() < 32: ma.push_back(Vector4.ZERO); mb.push_back(Vector3.ZERO)
		for c: Array in PAINTS: p.push_back(Vector3(c[0], c[1], c[2]))
		_table = {"mat_a": a, "mat_b": b, "mark_a": ma, "mark_b": mb, "paints": p}
	return _table

## how it stands on level ground: nose up, its two main wheels and its tail wheel all touching (what to put its root at, for a place at + a turn yaw)
static func stand(at := Vector3.ZERO, yaw := 0.0, squat := 0.0) -> Transform3D:
	var q: Dictionary = mesh().get_meta("gear"); var w := q.wheel as Vector3 + Vector3(0, squat, 0); var t: Vector3 = q.tail
	var d := Vector2(w.z - t.z, w.y - t.y); var up := asin((float(q.r) - float(q.tr)) / d.length()) - atan2(d.y, d.x)
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -up); return Transform3D(b, at + Vector3(0, float(q.r) - (Basis(Vector3.RIGHT, -up) * w).y, 0))

## one of them, under parent, level as it flies (stand() for one on the ground)
static func make(parent: Node3D, where := Transform3D.IDENTITY) -> Rig:
	var r := Rig.new(); r.root = Node3D.new(); r.root.name = "An2"; r.root.transform = where; parent.add_child(r.root)
	var box: AABB = (mesh().get_meta("box") as AABB).grow(0.3); var grain: Texture2D = load(VulcanArt.DIR + "vulcan_grain.webp")
	r.mi = MeshInstance3D.new(); r.mi.name = "Body"; r.mi.mesh = mesh(); r.mi.custom_aabb = box
	r.mat = ShaderMaterial.new(); r.mat.shader = shader(); var t := _rows(); for k: String in t: r.mat.set_shader_parameter(k, t[k])
	for k: String in ["mask", "camo", "lines", "index", "mark"]: r.mat.set_shader_parameter(k + "_tex", load(DIR + "an2_%s.webp" % k) if k in ["lines", "index"] else Gfx.pic(DIR + "an2_%s.webp" % k))
	var way: PackedFloat32Array = mesh().get_meta("door"); r.mat.set_shader_parameter("doorway", Vector4((way[2] + way[3]) / 2.0, (way[0] + way[1]) / 2.0, absf(way[3] - way[2]) / 2.0, absf(way[0] - way[1]) / 2.0))
	r.mat.set_shader_parameter("grain_tex", grain); if not Gfx.fplus: r.mat.set_shader_parameter("eased", 0.6)
	r.mi.material_override = r.mat; r.root.add_child(r.mi)
	# its shadow from the light mesh, posed by the same bones: on the computer the engine's own, on the web for the game's picture of what the sun is kept from (MoonShadow)
	if _cast == null: _cast = Shader.new(); _cast.code = SHADE_SHADER
	r.stand = MeshInstance3D.new(); r.stand.name = "Shade"; r.stand.mesh = shade_mesh(); r.stand.custom_aabb = box
	r.smat = ShaderMaterial.new(); r.smat.shader = _cast; r.stand.material_override = r.smat; r.root.add_child(r.stand)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.stand.layers = 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)
	if _pane == null: _pane = Shader.new(); _pane.code = PANE_SHADER % Gfx.ALBEDO_GLSL
	r.panes = MeshInstance3D.new(); r.panes.name = "Panes"; r.panes.mesh = pane_mesh(); r.panes.custom_aabb = box; r.panes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.pmat = ShaderMaterial.new(); r.pmat.shader = _pane; r.pmat.set_shader_parameter("grain_tex", grain); r.panes.material_override = r.pmat; r.root.add_child(r.panes)
	if _whirl == null: _whirl = Shader.new(); _whirl.code = WHIRL_SHADER % Gfx.ALBEDO_GLSL
	r.whirl = MeshInstance3D.new(); r.whirl.name = "Whirl"; var qm := QuadMesh.new(); qm.size = Vector2.ONE * (BLADES * 2.0 + 0.06); r.whirl.mesh = qm; r.whirl.position = HUB; r.whirl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.whirl.visible = false
	r.wmat = ShaderMaterial.new(); r.wmat.shader = _whirl; r.whirl.material_override = r.wmat; r.root.add_child(r.whirl)
	r.setup(mesh()); r.pose()
	return r

class Rig:
	var root: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D; var smat: ShaderMaterial; var panes: MeshInstance3D; var pmat: ShaderMaterial; var whirl: MeshInstance3D; var wmat: ShaderMaterial
	# where its parts stand: degrees, but where it says otherwise. A pair is the left's, then the right's
	var spin := 0.0           # the propeller
	var blur := 0.0           # it too fast to be seen (0 .. 1: the blades gone, a disc in their place)
	var rud := 0.0            # the rudder, + its trailing edge to the right
	var elev := 0.0           # the elevators, + down (the nose goes down)
	var ail := 0.0            # the ailerons, + the left one down (it rolls to its right)
	var flap := 0.0           # the flaps (0 .. 40; the ailerons droop with them)
	var slat := 0.0           # the slats before its upper wing (0 shut .. 1 out)
	var squat := Vector2.ZERO # how far its legs are pressed in (m; below nothing: hanging, in the air)
	var roll := 0.0           # its wheels
	var tail := 0.0           # the tail wheel pressed in (m), turned about its post, and rolling
	var cast := 0.0
	var troll := 0.0
	var door := 0.0           # the door in its left side (0 shut .. 1 open, inward)
	var gun: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]   # its side guns: round (+ toward its tail), up, and the jolt back (m)
	var head := Vector2.ZERO  # the two pilots' heads
	var g: Array[Transform3D] = []; var rows := PackedVector4Array()
	var _p := PackedVector3Array(); var _d := PackedVector3Array(); var _low := Vector3.ZERO; var _top := Vector3.ZERO; var _piv := Vector3.ZERO; var _whl := Vector3.ZERO

	func setup(m: Mesh) -> void:
		var a: PackedFloat32Array = m.get_meta("axes"); var q: Dictionary = m.get_meta("gear"); _low = q.low; _top = q.top; _piv = q.piv; _whl = q.wheel
		for b in NB: _p.push_back(Vector3(a[b * 6], a[b * 6 + 1], a[b * 6 + 2])); _d.push_back(Vector3(a[b * 6 + 3], a[b * 6 + 4], a[b * 6 + 5]))
		rows.resize(NB * 3); g.resize(NB)
		for b in NB: g[b] = Transform3D.IDENTITY

	## a turn about an axis that goes through a point
	static func _about(p: Vector3, d: Vector3, deg: float) -> Transform3D: var q := Basis(d, deg_to_rad(deg)); return Transform3D(q, p - q * p)
	func _turn(b: int, deg: float) -> Transform3D: return _about(_p[b], _d[b], deg)
	## what looked from a to b looking from a to c, turned about p
	static func _aim(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Transform3D:
		var u := (b - a).normalized(); var v := (c - a).normalized(); var x := u.cross(v); var s := x.length()
		return Transform3D.IDENTITY if s < 1e-9 else _about(p, x / s, rad_to_deg(atan2(s, u.dot(v))))

	## the parts put where the numbers above say, and the shaders told
	func pose() -> void:
		g[BODY] = Transform3D.IDENTITY; g[PROP] = _turn(PROP, spin); g[RUDDER] = _turn(RUDDER, rud)
		for i in 2:
			var s := 1.0 - 2.0 * i; var m := Vector3(s, 1, 1)   # (a right-hand axis is the left's seen in a mirror: it runs the other way)
			g[ELEV + i] = _turn(ELEV + i, -elev * s); g[AIL + i] = _turn(AIL + i, -(ail * s + flap * 0.45) * s); g[FLAPU + i] = _turn(FLAPU + i, -flap * s); g[FLAPL + i] = _turn(FLAPL + i, -flap * s)
			g[SLAT + i] = Transform3D(Basis.IDENTITY, Vector3(0, -0.030, 0.085) * slat) * _turn(SLAT + i, -9.0 * slat * s)
			# a leg: it swings about its pins under the belly until its wheel has come up by squat; the strut's two halves stay on both their pins, the rod sliding in the tube
			var r := Vector2(_whl.x - _piv.x, _whl.y - _piv.y); var deg := rad_to_deg(asin(clampf((r.y + squat[i]) / r.length(), -1.0, 1.0)) - atan2(r.y, r.x)); var low := _low * m; var top := _top * m
			g[LEG + i] = _turn(LEG + i, deg * s); var lo: Vector3 = g[LEG + i] * low
			g[OLEO + i] = _aim(top, top, low, lo); g[ROD + i] = Transform3D(Basis.IDENTITY, lo - low) * _aim(low, low, top, low + (top - lo)); g[WHEEL + i] = g[LEG + i] * _turn(WHEEL + i, roll * s)
			g[GUNY + i] = _turn(GUNY + i, gun[i].x * s); g[GUNP + i] = g[GUNY + i] * _turn(GUNP + i, gun[i].y * s) * Transform3D(Basis.IDENTITY, Vector3(-gun[i].z * s, 0, 0)); g[HEAD + i] = _turn(HEAD + i, head[i])
		g[TFORK] = Transform3D(Basis.IDENTITY, _d[TFORK] * tail) * _turn(TFORK, cast); g[TWHEEL] = g[TFORK] * _turn(TWHEEL, troll); g[DOOR] = _turn(DOOR, -96.0 * door)
		for b in NB:
			var x := g[b]; var s := x.basis; var c := x.origin; var w := b * 3
			rows[w] = Vector4(s.x.x, s.y.x, s.z.x, c.x); rows[w + 1] = Vector4(s.x.y, s.y.y, s.z.y, c.y); rows[w + 2] = Vector4(s.x.z, s.y.z, s.z.z, c.z)
		for m: ShaderMaterial in [mat, smat, pmat]: m.set_shader_parameter("bones", rows)
		mat.set_shader_parameter("blur", blur); mat.set_shader_parameter("open", door); whirl.visible = blur > 0.02; wmat.set_shader_parameter("blur", blur); wmat.set_shader_parameter("turn", deg_to_rad(spin))

	## a place given at rest, where it is now (in the world)
	func at(bone: int, p: Vector3) -> Vector3: return root.global_transform * (g[bone] * p)
	## where a side gun's barrel ends and which way it looks (0 the left's, 1 the right's), and the sill of its door
	func mouth(i: int) -> Vector3: return at(GUNP + i, _p[GUNP + i] + Vector3(MOUTH if i == 0 else -MOUTH, 0, 0))
	func aim(i: int) -> Vector3: return (root.global_basis * (g[GUNP + i].basis * Vector3(1.0 if i == 0 else -1.0, 0, 0))).normalized()
	func sill() -> Vector3: var d: PackedFloat32Array = mi.mesh.get_meta("door"); return root.global_transform * Vector3(0.97, d[2] + 0.05, (d[0] + d[1]) / 2.0)

	## what stands round it, for its shine: the sky at the horizon and overhead, the ground (the light that comes off each)
	func around(horizon: Color, zenith: Color, ground: Color) -> void:
		for m: ShaderMaterial in [mat, pmat]: m.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b)); m.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b)); m.set_shader_parameter("ground", Vector3(ground.r, ground.g, ground.b))
		wmat.set_shader_parameter("lit", Vector3(horizon.r, horizon.g, horizon.b) * 0.85)
