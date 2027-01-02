class_name BihoArt
extends RefCounted
## The final chapter's 비호 복합 ((다음 버전), the owner's: "이걸보고 비호복합대공포를 최고화질3d모델로 만들어줘.", with ten pictures and a
## film to go by): the tracked anti-air gun to look at, its shape and its paint taken by eye from those pictures (tools/biho builds the
## meshes and the pictures in art/biho). An outward shape, no drawing: nothing inside it is made. Who puts four of them on the road is Rescue.
## One mesh and one material, every piece on one of 44 bones posed here and given to the shader in a uniform (no Skeleton3D); its two
## tracks are a second call, 176 links of one small mesh which the shader lays along the way they run; the light mesh that casts its
## shadow and the shade on the ground under it are two more.
## Its paint is not one great picture: where a point lies on it (UV2) is a place on a chart 10 mm to the cell (tools/biho/form.py's
## AREA) that says how much of each of the four paints is there (biho_camo), and the shader draws the sprayed edge. The shade in its
## corners, its worn paint, dust and oil are baked in one more (biho_mask), the grain is the Vulcan's.
## What moves is shaded as it stands: the hull is baked without its turret and the shade the turret throws on the deck turns with it
## (biho_camo's fourth number); what rolls is baked by itself, and how dark it is under the skirts goes by how high it is.
## Its own frame: +z the way it drives, +x its left, y up, its tracks on 0.

const DIR := "res://art/biho/"
# ---- the bones (tools/biho/rig.py's names, in its order; the mesh carries where each one turns) ----
const NB := 44
const HULL := 0; const TUR := 1; const GUNS := 2; const BAR := 3; const PODS := 5; const RADAR := 6; const LOOK := 7; const WHIP := 8   # (BAR and WHIP in pairs: the left's, then the right's)
const ARM := 10; const WHEEL := 22; const SPR := 34; const IDL := 36; const ROL := 38   # (six, six, one, one and three a side: the left's, then the right's)
# ---- what each piece is made of: colour (linear), roughness, metal, how deep its grain, how easily it wears, what kind ----
const CAMO := 0.0; const GRIP := 1.0; const PAINT := 2.0; const METAL := 3.0; const RUBBER := 4.0; const CLOTH := 5.0; const LAMP := 6.0; const HOT := 7.0; const TREAD := 8.0; const WELD := 9.0; const DARK := 10.0; const GLASS := 11.0
const LEAN := 16.0        # (degrees)
const LETTERS := 12.0; const LABEL := 13.0; const NUMBER := 14.0
const GREEN := [0.0703, 0.0830, 0.0554]; const BROWN := [0.1482, 0.0970, 0.0518]; const BLACK := [0.0347, 0.0380, 0.0406]; const SAND := [0.3700, 0.2980, 0.1770]      # (measured on the plates of the owner's side pictures, in the same light: biho_show --studio)
const PAINTS := [BROWN, BLACK, SAND, GREEN]      # biho_camo's red, green, blue, and what is left
const MATS := {
	"skin": [[1.0, 1.0, 1.0], 0.60, 0.0, 0.012, 0.55, CAMO], "grip": [[0.95, 0.95, 0.95], 0.80, 0.0, 0.05, 0.5, GRIP], "grip2": [[0.90, 0.90, 0.90], 0.80, 0.0, 0.04, 0.7, TREAD], "fit": [[0.93, 0.93, 0.93], 0.55, 0.0, 0.015, 0.8, CAMO],
	"low": [[0.88, 0.88, 0.88], 0.64, 0.0, 0.03, 0.4, CAMO], "belly": [[0.80, 0.80, 0.80], 0.70, 0.0, 0.03, 0.2, CAMO], "under": [[0.030, 0.035, 0.028], 0.75, 0.0, 0.03, 0.2, PAINT], "weld": [[1.02, 1.02, 1.02], 0.54, 0.0, 0.03, 0.6, WELD],
	"wheel_g": [[0.0610, 0.0825, 0.0550], 0.56, 0.0, 0.02, 0.6, PAINT], "wheel_b": [[0.1500, 0.0940, 0.0500], 0.56, 0.0, 0.02, 0.6, PAINT], "brown": [[0.1480, 0.0920, 0.0510], 0.56, 0.0, 0.02, 0.6, PAINT], "tooth": [[0.0900, 0.0950, 0.0700], 0.46, 0.35, 0.04, 1.3, PAINT],
	"red": [[0.380, 0.012, 0.009], 0.30, 0.0, 0.01, 0.3, PAINT], "white": [[0.600, 0.600, 0.540], 0.60, 0.0, 0.03, 0.4, PAINT], "can": [[0.0220, 0.0250, 0.0235], 0.60, 0.0, 0.05, 0.4, PAINT], "sign": [[0.480, 0.460, 0.340], 0.50, 0.0, 0.02, 0.2, PAINT],
	"panel": [[0.0800, 0.1050, 0.1200], 0.42, 0.0, 0.02, 0.3, PAINT], "crate": [[0.1500, 0.0920, 0.0450], 0.82, 0.0, 0.12, 0.3, PAINT], "lampin": [[0.0120, 0.0140, 0.0110], 0.60, 0.0, 0.02, 0.0, PAINT], "black": [[0.0140, 0.0140, 0.0150], 0.48, 0.0, 0.04, 0.3, PAINT],
	"gun": [[0.0360, 0.0370, 0.0400], 0.40, 0.70, 0.03, 0.4, METAL], "boot": [[0.0160, 0.0160, 0.0170], 0.62, 0.0, 0.08, 0.0, RUBBER], "antenna": [[0.0330, 0.0400, 0.0290], 0.52, 0.0, 0.02, 0.3, PAINT],
	"steel": [[0.330, 0.320, 0.300], 0.38, 1.0, 0.05, 0.0, METAL], "steel_dark": [[0.0700, 0.0720, 0.0750], 0.42, 0.8, 0.04, 0.3, METAL], "pin": [[0.200, 0.185, 0.165], 0.42, 0.9, 0.05, 0.0, METAL], "link": [[0.0820, 0.0720, 0.0620], 0.58, 0.50, 0.14, 0.6, METAL], "guide": [[0.160, 0.150, 0.135], 0.44, 0.8, 0.06, 0.0, METAL],
	"exhaust": [[0.0300, 0.0280, 0.0260], 0.76, 0.3, 0.10, 0.0, HOT], "tyre": [[0.0120, 0.0119, 0.0118], 0.86, 0.0, 0.15, 0.0, RUBBER], "pad": [[0.0200, 0.0198, 0.0192], 0.86, 0.0, 0.18, 0.0, RUBBER], "skirt": [[0.0165, 0.0170, 0.0182], 0.56, 0.0, 0.06, 1.0, RUBBER], "cable": [[0.0140, 0.0140, 0.0140], 0.50, 0.0, 0.02, 0.0, RUBBER],
	"tarp": [[0.0850, 0.0900, 0.0500], 0.92, 0.0, 0.40, 0.0, CLOTH], "strap": [[0.0450, 0.0500, 0.0320], 0.86, 0.0, 0.30, 0.0, CLOTH], "mesh": [[0.0420, 0.0470, 0.0370], 0.60, 0.2, 0.03, 0.3, PAINT],
	"headlamp": [[0.620, 0.640, 0.640], 0.12, 0.5, 0.0, 0.0, LAMP], "amber": [[0.620, 0.190, 0.010], 0.20, 0.0, 0.0, 0.0, LAMP], "lampred": [[0.220, 0.018, 0.014], 0.25, 0.0, 0.0, 0.0, LAMP], "taillamp": [[0.250, 0.010, 0.010], 0.16, 0.0, 0.0, 0.0, LAMP],
	"lens": [[0.0110, 0.0170, 0.0280], 0.05, 0.0, 0.0, 0.0, GLASS], "mirror": [[0.700, 0.720, 0.740], 0.06, 1.0, 0.0, 0.0, METAL], "periscope": [[0.0070, 0.0140, 0.0160], 0.06, 0.0, 0.0, 0.0, GLASS], "pane_blue": [[0.0080, 0.0100, 0.1500], 0.07, 0.0, 0.0, 0.0, GLASS], "pane_grey": [[0.1100, 0.1650, 0.2200], 0.10, 0.0, 0.0, 0.0, GLASS],
	"dark": [[0.0110, 0.0110, 0.0105], 0.80, 0.0, 0.0, 0.0, DARK], "gap": [[0.0040, 0.0040, 0.0040], 0.90, 0.0, 0.0, 0.0, DARK],
	"letters": [[1.0, 1.0, 1.0], 0.60, 0.0, 0.012, 0.55, LETTERS], "number": [[1.0, 1.0, 1.0], 0.60, 0.0, 0.012, 0.55, NUMBER], "label": [[1.0, 1.0, 1.0], 0.46, 0.0, 0.006, 0.3, LABEL]}

static var _shader: Array = [null, null]; static var _cast: Shader = null; static var _under: Shader = null; static var _table := {}

## the mesh (its finest, with the lighter ones the engine takes by distance in it), one link of its tracks, and the light one that casts its shadow
static func mesh() -> ArrayMesh: return Gfx.shape(DIR + "biho.res")
static func link_mesh() -> ArrayMesh: return Gfx.shape(DIR + "biho_link.res")
static func shade_mesh() -> ArrayMesh: return Gfx.shape(DIR + "biho_shade.res")

## (its own corners are shaded in its picture, as the Vulcan's: on the computer the game's occlusion leaves it be, on the web its shade is eased)
static func shader(track := false) -> Shader:
	var i := int(track)
	if _shader[i] == null: _shader[i] = Shader.new(); _shader[i].code = BODY_SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND if Gfx.fplus else "", "#define TRACK\n" if track else "", Gfx.ALBEDO_GLSL + AirbaseArt.HAZE_GLSL, "LIGHT_IS_DIRECTIONAL ? 1.0 :" if Gfx.fplus else ""]
	return _shader[i]

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back;
%s
%s
uniform vec4 mat_a[52];         // colour, roughness
uniform vec4 mat_b[52];         // metal, grain, wear, kind
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // how the surface leans (r, g), the pattern paint chips in (b), clouds (a)
uniform vec3 lift = vec3(0.0); uniform float amb = 1.0;   // how much of the light that is all about gets to it (최종장2's night: little; the flares do the rest)
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);   // what stands round it, for its shine (BihoArt.Rig.around)
uniform vec3 dust_col = vec3(0.215, 0.165, 0.108); uniform float dust = 0.6;
uniform float worn = 0.5;
uniform sampler2D wear_tex : filter_linear_mipmap_anisotropic, repeat_enable;     // fine wear laid over its paint: thin scratches and specks of light (r), dark ones (g), what the rain has left running down (b; 0.5 nothing)
const float WEAR = 0.78125;     // (one of it covers 1.28 m: tools/biho/form.py)
uniform float wet = 0.0;        // rain on it
uniform float lamps = 0.0;      // its lamps, lit
uniform float eased = 0.0;      // how much of its corners' shade is left to the game's occlusion, where that falls on it as well (the web's)
#ifdef TRACK
uniform vec4 path[128];         // the way a track runs: 256 places evenly along it, (z, y) each; along the ground it goes to the rear
uniform float around_; uniform vec2 half_; uniform float tx; uniform int links; uniform vec2 roll;    // how long the way is, half the length of a link's two parts, how far out it lies, how many links, how far each has gone (m)
uniform float knots[8]; uniform float sag[16];    // where its wheels stand along it (the ends' and the six between), and how far each has come up
#else
uniform vec4 bones[132];        // where each bone has gone from where it lies at rest: three rows of a matrix each
uniform vec3 paints[4];         // its four paints
uniform sampler2D mask_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // the shade in its corners, how worn, what lies on it (0.5 nothing, up dust, down oil)
uniform sampler2D camo_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // which paint, each one's share spread soft (the edge is drawn below); and the shade its turret throws on the deck
uniform sampler2D mark_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // letters, numbers and labels (colours as on the screen)
uniform float number = 0.0; uniform float row = 0.24609;     // which of the numbers it wears, and how far one lies under another
uniform vec2 aim = vec2(1.0, 0.0); uniform float span = 7.2; const float TZ = -0.450;    // how its turret is turned (cosine, sine), how wide the shade's picture is, where it turns
#endif
varying vec3 rp; varying vec3 rn; varying vec3 bx; varying vec3 by; varying flat int mt; varying flat int part;
varying float occ; varying vec3 f0; varying vec3 here; varying vec3 way; varying float each;
%s
""" + An2Art.ROUND_GLSL + """
// how much light gets in under the skirts, by how high a place is and which way it looks (traced over the whole of it: tools/biho/README.md)
float under(vec3 p, vec3 n) {
	float o = n.x * sign(p.x); vec3 q = n * n; float y = p.y; float e = max(smoothstep(2.75, 3.15, abs(p.z + 0.05)), 0.0);
	float a = o > 0.0 ? mix(0.96, 0.08, smoothstep(0.68, 1.08, y)) : mix(0.64, 0.03, smoothstep(0.30, 0.72, y));
	float b = n.y > 0.0 ? mix(0.42, 0.05, smoothstep(0.42, 0.95, y)) : 0.50; float c = mix(0.46, 0.13, smoothstep(0.45, 1.0, y));
	return mix(a * q.x + b * q.y + c * q.z, 1.0, 0.35 * e);
}
#ifdef TRACK
vec2 along(float s) { float u = fract(s / around_) * 256.0; int i = int(u) & 255; int j = (i + 1) & 255; vec4 a = path[i >> 1]; vec4 b = path[j >> 1]; return mix((i & 1) == 0 ? a.xy : a.zw, (j & 1) == 0 ? b.xy : b.zw, fract(u)); }
vec2 laid(float s, int k) {   // (its lower run goes up and down with the wheels)
	vec2 p = along(s); if (p.y > 0.62) { return p; }
	for (int i = 0; i < 7; i++) { if (p.x >= knots[i + 1]) { p.y += mix(sag[k + i + 1], sag[k + i], clamp((p.x - knots[i + 1]) / (knots[i] - knots[i + 1]), 0.0, 1.0)); break; } }
	return p;
}
void vertex() {
	int code = int(CUSTOM0.x + 0.5); mt = code & 63; int horn = (code >> 6) & 1; int side = INSTANCE_ID < links ? 0 : 1; int n = INSTANCE_ID - side * links; float st = around_ / float(links); part = 2;
	float s = float(n) * st + (side == 0 ? roll.x : roll.y) + float(horn) * st * 0.5; float h = horn == 1 ? half_.y : half_.x; vec2 a = laid(s - h, side * 8); vec2 c = laid(s + h, side * 8);
	vec2 d = normalize(c - a); vec2 m = (a + c) * 0.5; vec2 u = vec2(d.y, -d.x); vec3 v = VERTEX; rn = NORMAL; rp = v + vec3(0.0, 0.0, float(INSTANCE_ID) * 0.737); each = fract(sin(float(INSTANCE_ID) * 12.9898) * 43758.5453);
	VERTEX = vec3((side == 0 ? tx : -tx) + v.x, m.y - d.y * v.z + u.y * v.y, m.x - d.x * v.z + u.x * v.y); NORMAL = vec3(rn.x, u.y * rn.y - d.y * rn.z, u.x * rn.y - d.x * rn.z);
	here = VERTEX; way = NORMAL; bx = (MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz; by = (MODELVIEW_MATRIX * vec4(0.0, u.y, u.x, 0.0)).xyz;
}
#else
void vertex() {
	int code = int(CUSTOM0.x + 0.5); int b = code & 63; mt = (code >> 6) & 63; part = b == 0 || b >= 10 && b < 22 ? 0 : (b < 10 ? 1 : 2); b *= 3; each = 0.5;
	vec4 r0 = bones[b]; vec4 r1 = bones[b + 1]; vec4 r2 = bones[b + 2];
	rp = VERTEX; rn = NORMAL; vec4 v = vec4(VERTEX, 1.0); vec3 n = NORMAL;
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n))); here = VERTEX; way = NORMAL;
	bx = (MODELVIEW_MATRIX * vec4(r0.x, r1.x, r2.x, 0.0)).xyz; by = (MODELVIEW_MATRIX * vec4(r0.y, r1.y, r2.y, 0.0)).xyz;   // (which way its own x and y go, seen from the eye)
}
#endif
void fragment() {
	vec4 A = mat_a[mt]; vec4 B = mat_b[mt]; int kind = int(B.w + 0.5);
	vec3 base = A.rgb; float rough = A.a; float metal = B.x; float spec = 0.5; vec3 emis = vec3(0.0);
#ifdef TRACK
	vec3 k = vec3(1.0, 0.0, 0.5);
#else
	bool inked = kind == 12 || kind == 14; vec3 k = texture(mask_tex, UV).rgb; if (inked || kind == 13) { k = vec3(0.92, 0.0, 0.5); }      // (letters lie on the paint of the plate they are on: their first place is that plate's, not one of this picture)
#endif
	// (held in: at an edge drawn in part a colour can run past its ends, and the power of a number under nothing is a black dot)
	float shade = clamp(k.r * COLOR.r, 0.0, 1.0); float wear = max(k.g, COLOR.b); float dirt = k.b + COLOR.g - 0.5; vec3 fn = normalize(way);
	if (part == 2) { shade *= under(here, fn); }
	shade *= mix(0.30, 1.0, smoothstep(0.08, 0.60, shade));     // (deep in a corner it is darker than the share of the sky seen from there: what comes in has been thrown back by dark paint)

	// the grain, laid on from the side of the box this point looks out of (from two of them where it turns from one to the other)
	vec3 nr = normalize(rn); vec3 dx = dFdx(rp); vec3 dy = dFdy(rp); vec3 w8 = nr * nr; w8 *= w8; w8 *= w8; w8 = max(w8 - max(w8.x, max(w8.y, w8.z)) * 0.05, vec3(0.0)); w8 /= w8.x + w8.y + w8.z;
	vec4 fine = vec4(0.0); vec4 wide = vec4(0.0); vec3 lean = vec3(0.0); vec3 sway = vec3(0.0); float bump = 0.0; vec3 mark = vec3(0.0); bool marked = kind <= 5 || kind == 8 || kind == 9 || kind >= 12;
	for (int i = 0; i < 3; i++) {
		float q = i == 0 ? w8.x : (i == 1 ? w8.y : w8.z); if (q <= 0.0) { continue; }
		vec2 g = i == 0 ? rp.zy : (i == 1 ? rp.xz : rp.xy); vec2 gx = i == 0 ? dx.zy : (i == 1 ? dx.xz : dx.xy); vec2 gy = i == 0 ? dy.zy : (i == 1 ? dy.xz : dy.xy); float px = length(gx) + length(gy);
		vec4 t = textureGrad(grain_tex, g * 2.6, gx * 2.6, gy * 2.6); vec4 u = textureGrad(grain_tex, g.yx * 0.37 + 0.37, gx.yx * 0.37, gy.yx * 0.37); fine += t * q; wide += u * q; if (marked) { mark += textureGrad(wear_tex, g * WEAR + 0.31, gx * WEAR, gy * WEAR).rgb * q; }
		vec2 s = (t.rg * 2.0 - 1.0) * B.y; vec2 o = u.gr * 2.0 - 1.0;
		if (kind == 5) { vec2 w = g * 760.0; float far = clamp(1.0 - px * 456.0, 0.0, 1.0); s += vec2(cos(w.x) * step(0.0, sin(w.y)), cos(w.y) * step(sin(w.y), 0.0)) * 0.35 * far; }   // (cloth: its weave)
		else if (kind == 1) { vec4 r = textureGrad(grain_tex, g * 9.7 + 0.21, gx * 9.7, gy * 9.7); s += (r.rg * 2.0 - 1.0) * 0.62 * clamp(1.3 - px * 90.0, 0.0, 1.0); bump += (r.a - 0.5) * q * 0.4 * clamp(1.2 - px * 240.0, 0.0, 1.0); }      // (sand in the paint, to stand on: from a few metres it is seen no more. Left in, its flecks made the plates look like felt)
		else if (kind == 8) {   // (tread plate: short bars, each other one across)
			vec2 c = g / 0.034; vec2 id = floor(c); vec2 f = fract(c) - 0.5; bool odd = mod(id.x + id.y, 2.0) > 0.5; if (odd) { f = f.yx; } f = vec2(f.x * 0.94 + f.y * 0.34, f.y * 0.94 - f.x * 0.34); vec2 e = f / vec2(0.40, 0.13); float d = dot(e, e);
			float far = clamp(1.5 - px / 0.012, 0.0, 1.0); vec2 r = d < 1.0 ? vec2(e.x * 0.45, e.y) * 0.85 * smoothstep(1.0, 0.75, d) : vec2(0.0); r = vec2(r.x * 0.94 - r.y * 0.34, r.y * 0.94 + r.x * 0.34); if (odd) { r = r.yx; } s += r * far; bump += (d < 1.0 ? 0.18 : -0.05) * q * far;
		} else if (kind == 9) { s += vec2(sin((g.x + g.y) * 1150.0), sin((g.x - g.y) * 1150.0)) * 0.30 * clamp(1.2 - px * 460.0, 0.0, 1.0); }      // (a weld's ripples)
		lean += (i == 0 ? vec3(0.0, s.y, s.x) : (i == 1 ? vec3(s.x, 0.0, s.y) : vec3(s, 0.0))) * q; sway += (i == 0 ? vec3(0.0, o.y, o.x) : (i == 1 ? vec3(o.x, 0.0, o.y) : vec3(o, 0.0))) * q;
	}
	float cloud = wide.a * 0.65 + fine.a * 0.35; bool camo = false;

#ifndef TRACK
	// ---- its four paints, and what is written on it ----
	camo = kind <= 1 || kind == 8 || kind == 9 || inked; vec2 at = (inked ? UV : UV2) + (vec2(fine.a, wide.a) - 0.5) * 0.00035; vec4 c4 = texture(camo_tex, at); vec4 ink = texture(mark_tex, UV2 + vec2(0.0, kind == 14 ? number * row : 0.0));
	if (camo) {
		vec3 c = c4.rgb; float left = clamp(1.0 - c.r - c.g - c.b, 0.0, 1.0); c *= c * c; left *= left * left;     // (sprayed by hand: an edge some 3 cm soft)
		base *= (paints[0] * c.r + paints[1] * c.g + paints[2] * c.b + paints[3] * left) / max(c.r + c.g + c.b + left, 1e-5); spec = 0.40;    // (flat paint: it does not turn white against the sun)
		lean += sway * 0.006; base *= 1.0 + 0.30 * bump;
	}
	if (kind >= 12) { vec3 q = ink.rgb; q *= q * (q * 0.305306011 + 0.682171111) + 0.012522878; if (kind == 13) { base = q; } else { base = mix(base, q, ink.a * (0.90 - 0.22 * smoothstep(0.50, 0.90, fine.b))); } }
	// the shade its turret throws on the deck: its picture is laid as the turret stands now
	if (part == 0 && here.y > 1.50) {
		vec2 p = vec2(here.x, here.z - TZ); vec2 q = vec2(p.x * aim.y + p.y * aim.x, p.x * aim.x - p.y * aim.y) / span + 0.5; vec2 e = min(q, 1.0 - q); float s = textureLod(camo_tex, q, 1.0).a;
		if (min(e.x, e.y) > 0.0) { shade *= mix(1.0, s, smoothstep(1.50, 1.86, here.y) * clamp(0.35 + 0.65 * fn.y, 0.0, 1.0)); }
	}
#endif
	shade = pow(clamp(shade, 0.0, 1.0), 1.0 - eased); float run = (mark.b - 0.5) * (1.0 - smoothstep(0.35, 0.80, abs(fn.y)));
	mark.r *= 0.30 + 0.95 * smoothstep(0.30, 0.70, wide.b * 0.6 + wide.a * 0.4);     // (here more, there less: so that the same scratch is not seen again 1.28 m on)

	// ---- what it is ----
	if (camo || kind == 2 || kind == 13) {   // paint: a little different each piece, bleached where the sun gets at it
		base *= 0.93 + 0.13 * cloud + 0.05 * (wide.b - 0.5) + 0.10 * (fine.b - 0.5); if (kind == 2) { base *= 0.94 + 0.12 * COLOR.a; }
		base = mix(base, base * vec3(1.18, 1.16, 1.12) + 0.002, smoothstep(0.3, 0.95, fn.y) * 0.40);
		rough += (fine.a - 0.5) * 0.05 + (wide.b - 0.5) * 0.05;
		base *= (1.0 + 0.07 * run) * (1.0 - 0.42 * mark.g); base = mix(base, base * 1.40 + vec3(0.036, 0.032, 0.025), mark.r * 0.85);     // (rain, grime, and what has scraped along it or been thrown at it)
		base = mix(base, base * 1.32 + 0.008, smoothstep(0.16, 0.70, wear) * 0.42);     // (its edges, rubbed paler)
		float c = clamp(wear * wear * B.z * worn * 1.15, 0.0, 1.0) * 0.72; float n = fine.b * 0.60 + wide.b * 0.40;
		float chip = c > 0.004 ? smoothstep(1.0 - c, 1.035 - c, n) : 0.0; float rim = c > 0.004 ? smoothstep(0.84 - c, 1.0 - c, n) * (1.0 - chip) : 0.0;
		base = mix(base, mix(base * 1.5 + 0.005, vec3(0.110, 0.066, 0.044), 0.50), rim * 0.55);                                      // (rubbed to the red-brown under it first)
		base = mix(base, vec3(0.205, 0.195, 0.180), chip); metal = mix(metal, 0.55, chip); rough = mix(rough, 0.46, chip);          // (then to the steel, dulled by the weather)
	} else if (kind == 3) {   // bare metal: handled, a little tarnished; the links' rusty between the places that rub
		base *= 0.74 + 0.42 * cloud; rough += (cloud - 0.5) * 0.22 - wear * 0.05;
#ifdef TRACK
		base *= 0.86 + 0.28 * each; float ru = smoothstep(0.42, 0.72, wide.b * 0.55 + fine.a * 0.45) * (1.0 - 0.8 * wear) * (1.0 - smoothstep(0.6, 0.85, B.x)); base = mix(base, vec3(0.100, 0.055, 0.030), ru * 0.38); metal *= 1.0 - 0.7 * ru; rough = mix(rough, 0.85, ru);
		float edge = smoothstep(0.76, 0.86, wear) * (1.0 - smoothstep(0.6, 0.85, B.x)); base = mix(base, vec3(0.265, 0.250, 0.225), edge * 0.62); metal = mix(metal, 0.80, edge * 0.7); rough = mix(rough, 0.42, edge * 0.7);     // (its corners, ground bright)
#endif
	} else if (kind == 7) { base *= 0.70 + 0.55 * cloud; base = mix(base, vec3(0.090, 0.055, 0.034), smoothstep(0.45, 0.75, wide.b) * 0.40); rough += (cloud - 0.5) * 0.3; }   // the exhaust: burnt, rusty, sooted
	else if (kind == 4) { base *= (0.90 + 0.22 * cloud) * (1.0 + 0.14 * run); base = mix(base, vec3(0.052, 0.050, 0.046), wear * 0.12 + 0.08 * wide.a); base = mix(base, vec3(0.092, 0.085, 0.074), mark.r * 0.55); }                                          // rubber: greyed where the weather gets at it
	else if (kind == 5) { base *= 0.70 + 0.65 * cloud; base = mix(base, base * 1.7, wear * 0.35); }
	else if (kind == 6) { emis += base * lamps * (B.x > 0.3 ? 9.0 : 3.0); }

	// ---- what lies on it: mud and dust, and oil ----
	if (kind != 6 && kind != 10 && kind != 11) {
		float du = clamp(dirt * 2.0 - 1.0, 0.0, 1.0) * dust;
#ifndef TRACK
		if (kind == 4) { du *= B.z > 0.5 ? mix(0.10, 1.30, smoothstep(0.36, 0.80, wide.a * 0.72 + wide.b * 0.12 + fine.a * 0.10 + 0.30 * smoothstep(1.02, 0.78, here.y))) : 0.22; }      // (on its skirts in patches, more of it lower down; a tyre's side is wiped by the mud it runs through)
#endif
		float oi = clamp(1.0 - dirt * 2.0, 0.0, 1.0);
		float cl = fine.a * 0.45 + wide.a * 0.55; float d = max(du * (0.62 + 0.40 * cl) * 0.66, smoothstep(0.52, 0.95, du + (cl - 0.5) * 0.62) * (kind == 4 ? 0.22 : 0.84));   // (a thin film of it, caked where there is much: rubber gives, and it falls off)
		base = mix(base, dust_col * (0.76 + 0.40 * fine.a), d); rough = mix(rough, 0.94, d); metal *= 1.0 - 0.9 * d; spec = mix(spec, 0.22, d); lean *= 1.0 - 0.4 * d;
		base *= mix(vec3(1.0), vec3(0.42, 0.38, 0.33), oi); rough = mix(rough, 0.27, smoothstep(0.22, 0.75, oi) * 0.50);
	}
	if (kind == 6 || kind == 11) { spec = 0.62; shade = mix(shade, 1.0, 0.5); }
	if (kind == 10) { spec = 0.12; }
	if (wet > 0.0) { base *= 1.0 - 0.35 * wet * (1.0 - metal); rough = mix(rough, 0.13, wet * (0.45 + 0.5 * max(fn.y, 0.0))); }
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
// what no shadow falls from (the flares, and at 낮음 the sun and the moon too) would shine through its skirts: deep in a corner that much less of it gets there
#define LET_IN (%s smoothstep(0.20, 0.80, occ))
""" + VulcanArt.LIGHT_GLSL

## what casts its shadow: places alone, by the same bones (its tracks lie still in it)
const SHADE_SHADER := """
shader_type spatial;
render_mode cull_back, unshaded;
uniform vec4 bones[132];
void vertex() { int b = int(CUSTOM0.x + 0.5) * 3; vec4 v = vec4(VERTEX, 1.0); VERTEX = vec3(dot(bones[b], v), dot(bones[b + 1], v), dot(bones[b + 2], v)); }
void fragment() { ALBEDO = vec3(0.0); }
"""

static func _rows() -> Dictionary:   # MATS as the shader's tables, in the order of the mesh's own list
	if _table.is_empty():
		var a := PackedVector4Array(); var b := PackedVector4Array(); var p := PackedVector3Array()
		for n: String in mesh().get_meta("mats"):
			var m: Array = MATS[n]; var c: Array = m[0]; a.push_back(Vector4(c[0], c[1], c[2], m[1])); b.push_back(Vector4(m[2], m[3], m[4], m[5]))
		while a.size() < 52: a.push_back(Vector4.ZERO); b.push_back(Vector4.ZERO)
		for c: Array in PAINTS: p.push_back(Vector3(c[0], c[1], c[2]))
		_table = {"mat_a": a, "mat_b": b, "paints": p}
	return _table

## how much farther off its lighter meshes begin, by the stage's grade (FieldArt.grade: 낮음, between, 최고): at 최고 whatever you stand close to is drawn with the finest there is, down to where a facet is under a third of a dot
const NEAR := [1.0, 1.0, 3.5]

## one of them, under parent, standing where it is told with +z the way it drives; number (0 .. 3) is the one it wears on its nose
static func make(parent: Node3D, where := Transform3D.IDENTITY, number := 0) -> Rig:
	var r := Rig.new(); r.root = Node3D.new(); r.root.name = "Biho"; r.root.transform = where; parent.add_child(r.root)
	var m := mesh(); var box: AABB = (m.get_meta("box") as AABB).grow(0.2); var grain: Texture2D = load(VulcanArt.DIR + "vulcan_grain.webp"); var t := _rows()
	r.mi = MeshInstance3D.new(); r.mi.name = "Body"; r.mi.mesh = m; r.mi.custom_aabb = box; r.mat = ShaderMaterial.new(); r.mat.shader = shader(); r.mi.material_override = r.mat; r.root.add_child(r.mi)
	for k: String in ["mask", "camo", "mark"]: r.mat.set_shader_parameter(k + "_tex", Gfx.pic(DIR + "biho_%s.webp" % k))
	var scuffs := Gfx.pic(DIR + "biho_wear.webp")
	r.mat.set_shader_parameter("paints", t.paints); r.mat.set_shader_parameter("number", float(number)); r.mat.set_shader_parameter("row", m.get_meta("num")); r.mat.set_shader_parameter("span", m.get_meta("span"))
	# its tracks: the links all lie in one place, and the shader takes each to its own
	var n: int = m.get_meta("links"); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = link_mesh(); mm.instance_count = n * 2; for i in n * 2: mm.set_instance_transform(i, Transform3D.IDENTITY)
	r.belts = MultiMeshInstance3D.new(); r.belts.name = "Tracks"; r.belts.multimesh = mm; r.belts.custom_aabb = AABB(Vector3(-1.55, -0.2, -3.4), Vector3(3.1, 1.5, 6.6)); r.belts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.bmat = ShaderMaterial.new(); r.bmat.shader = shader(true); r.belts.material_override = r.bmat; r.root.add_child(r.belts)
	for q: Array in [["path", "path"], ["around_", "length"], ["half_", "half"], ["tx", "tx"], ["links", "links"], ["knots", "knots"]]: r.bmat.set_shader_parameter(q[0], m.get_meta(q[1]))
	for s: ShaderMaterial in [r.mat, r.bmat]:
		s.set_shader_parameter("mat_a", t.mat_a); s.set_shader_parameter("mat_b", t.mat_b); s.set_shader_parameter("grain_tex", grain); s.set_shader_parameter("wear_tex", scuffs); if not Gfx.fplus: s.set_shader_parameter("eased", 0.6)
	# its shadow from the light mesh, posed by the same bones: on the computer the engine's own, on the web for the game's picture of what the sun is kept from (MoonShadow)
	if _cast == null: _cast = Shader.new(); _cast.code = SHADE_SHADER
	r.stand = MeshInstance3D.new(); r.stand.name = "Shade"; r.stand.mesh = shade_mesh(); r.stand.custom_aabb = box
	r.smat = ShaderMaterial.new(); r.smat.shader = _cast; r.stand.material_override = r.smat; r.root.add_child(r.stand)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.stand.layers = 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)
	# the shade on the ground right under it
	if _under == null: _under = Shader.new(); _under.code = VulcanArt.GROUND_SHADER
	r.under = MeshInstance3D.new(); r.under.name = "Ground"; var pm := PlaneMesh.new(); pm.size = m.get_meta("ground"); r.under.mesh = pm; r.under.position.y = 0.02; r.under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.umat = ShaderMaterial.new(); r.umat.shader = _under; r.umat.render_priority = -1; r.umat.set_shader_parameter("tex", load(DIR + "biho_ground.webp")); r.under.material_override = r.umat; r.root.add_child(r.under)
	r.setup(m); r.pose(); r.near(NEAR[FieldArt.grade()])
	return r

## what there is to be drawn of one, too small to be seen: for a stage to draw once before the first of them comes into sight (Fx.unseen)
static func warm(r: Rig) -> Array:
	var out := RhinoArt.tiny([[r.mi.mesh, r.mi, r.mi.layers], [r.stand.mesh, r.stand, r.stand.layers], [r.under.mesh, r.under, r.under.layers]])
	for lit: bool in [true, false]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = r.belts.multimesh.mesh; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D.IDENTITY)
		var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = r.bmat; m.layers = r.belts.layers; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.scale = Vector3.ONE * 0.001
		if lit: m.extra_cull_margin = 16384.0
		else: m.position.y = -600.0; RenderingServer.instance_set_ignore_culling(m.get_instance(), true)
		out.push_back(m)
	return out

class Rig:
	var root: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var belts: MultiMeshInstance3D; var bmat: ShaderMaterial; var stand: MeshInstance3D; var smat: ShaderMaterial; var under: MeshInstance3D; var umat: ShaderMaterial
	# where its parts stand: degrees, but where it says otherwise. A pair is the left's, then the right's
	var turn := 0.0           # the turret, + to its left
	var up := 0.0             # the guns (low .. high), and the boxes beside them, which go no higher than top: their rear corners would touch what stands on the deck
	var pod := 0.0
	var radar := 0.0          # the radar on its mast, and the sight on its roof, both as the turret sees it
	var look := 0.0
	var kick := Vector2.ZERO  # the barrels' jolt back (m)
	var roll := Vector2.ZERO  # how far each track has gone (m)
	var sag := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])   # how far each wheel has come up (m): the left's six from the front, then the right's
	var sway := Vector2(LEAN, LEAN)  # its two whip aerials, + to the rear (they stand a little back by themselves)
	var low := -5.0; var high := 47.0; var top := 34.0
	var g: Array[Transform3D] = []; var rows := PackedVector4Array(); var lamp := {}
	var _p := PackedVector3Array(); var _d := PackedVector3Array(); var _w := {}; var _mouth := Vector3.ZERO; var _ran := false; var _roll := Vector2.ZERO; var _sag := PackedFloat32Array()

	func setup(m: Mesh) -> void:
		var a: PackedFloat32Array = m.get_meta("axes"); var l: Vector2 = m.get_meta("limits"); low = l.x; high = l.y; top = m.get_meta("boxes"); _w = m.get_meta("wheel"); _mouth = m.get_meta("mouth"); lamp = m.get_meta("lamp")
		for b in NB: _p.push_back(Vector3(a[b * 6], a[b * 6 + 1], a[b * 6 + 2])); _d.push_back(Vector3(a[b * 6 + 3], a[b * 6 + 4], a[b * 6 + 5]))
		rows.resize(NB * 3); g.resize(NB)
		for b in NB: g[b] = Transform3D.IDENTITY

	## a turn about an axis that goes through a point
	func _turn(b: int, deg: float) -> Transform3D: var q := Basis(_d[b], deg_to_rad(deg)); return Transform3D(q, _p[b] - q * _p[b])

	## the parts put where the numbers above say, and the shaders told
	func near(k: float) -> void: mi.lod_bias = k; belts.lod_bias = k

	func pose() -> void:
		up = clampf(up, low, high); pod = clampf(pod, low, top); var t := _turn(TUR, turn); g[TUR] = t; g[GUNS] = t * _turn(GUNS, up); g[PODS] = t * _turn(PODS, pod); g[RADAR] = t * _turn(RADAR, radar); g[LOOK] = t * _turn(LOOK, look)
		for i in 2: g[BAR + i] = g[GUNS] * Transform3D(Basis.IDENTITY, Vector3(0, 0, -kick[i])); g[WHIP + i] = t * _turn(WHIP + i, sway[i])
		var rolled := not _ran or roll != _roll or sag != _sag
		if rolled: _ran = true; _roll = roll; _sag = sag.duplicate(); _run()
		for b in (NB if rolled else ARM):
			var x := g[b]; var s := x.basis; var c := x.origin; var w := b * 3
			rows[w] = Vector4(s.x.x, s.y.x, s.z.x, c.x); rows[w + 1] = Vector4(s.x.y, s.y.y, s.z.y, c.y); rows[w + 2] = Vector4(s.x.z, s.y.z, s.z.z, c.z)
		mat.set_shader_parameter("bones", rows); smat.set_shader_parameter("bones", rows); mat.set_shader_parameter("aim", Vector2(cos(deg_to_rad(turn)), sin(deg_to_rad(turn))))
	# what rolls: a wheel hangs behind its arm's pin and goes up and down round it; all turn as far as the track has gone
	func _run() -> void:
		var y0 := float(_w.y) - float(_w.arm_y); var z0 := -float(_w.arm); var l := Vector2(y0, z0).length(); var a0 := atan2(y0, z0); var q := PackedFloat32Array(); q.resize(16)
		for i in 2:
			for j in 6:
				var k := i * 6 + j; var a1 := PI - asin(clampf((y0 + sag[k]) / l, -1.0, 1.0)); var arm := _turn(ARM + k, rad_to_deg(a0 - (a1 - TAU if a1 > PI else a1))); g[ARM + k] = arm; q[i * 8 + 1 + j] = sag[k]
				var c := _p[WHEEL + k]; g[WHEEL + k] = Transform3D(Basis.IDENTITY, arm * c - c) * _turn(WHEEL + k, rad_to_deg(roll[i] / float(_w.r)))
			g[SPR + i] = _turn(SPR + i, rad_to_deg(roll[i] / float(_w.spr))); g[IDL + i] = _turn(IDL + i, rad_to_deg(roll[i] / float(_w.idl)))
			for j in 3: g[ROL + i * 3 + j] = _turn(ROL + i * 3 + j, rad_to_deg(roll[i] / float(_w.rol)))
		bmat.set_shader_parameter("roll", roll); bmat.set_shader_parameter("sag", q)

	## a place given at rest, where it is now (in the world)
	func at(bone: int, p: Vector3) -> Vector3: return root.global_transform * (g[bone] * p)
	## where a barrel ends (0 the left's, 1 the right's), and which way they look
	func mouth(i: int) -> Vector3: return at(BAR + i, Vector3(_mouth.x * (1.0 - 2.0 * i), _mouth.y, _mouth.z))
	func aim() -> Vector3: return (root.global_basis * (g[GUNS].basis * Vector3(0, 0, 1))).normalized()
	## how its turret and its guns would have to stand to look at a place in the world: (turn, up), degrees
	func toward(to: Vector3) -> Vector2: var d := root.global_transform.affine_inverse() * to - Vector3(0, _p[GUNS].y, _p[TUR].z); return Vector2(rad_to_deg(atan2(d.x, d.z)), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length())))
	## what stands round it, for its shine: the sky at the horizon and overhead, the ground (the light that comes off each)
	func around(horizon: Color, zenith: Color, ground: Color) -> void:
		for m: ShaderMaterial in [mat, bmat]: m.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b)); m.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b)); m.set_shader_parameter("ground", Vector3(ground.r, ground.g, ground.b))
	## a number of both its materials (dust, worn, wet, lamps, lift, amb, eased)
	func dress(k: String, v: Variant) -> void: mat.set_shader_parameter(k, v); bmat.set_shader_parameter(k, v)
