class_name CarArt
extends RefCounted
## What every vehicle of the final chapter's last stage is drawn by ((다음 버전), the owner's: "두돈반 한대가 아니라 한 부대가 같이 이동하니까 두돈반
## 수십대는 되겠지"): one mesh, one material, every piece on a bone posed by its own script (K511Art, ArmorArt) and given to the shader in a
## uniform. tools/car builds the meshes. Where a point lies on the chart of its pattern is its UV2, its shade, wear and dirt are baked in
## <name>_mask; grain and scuffs are the Vulcan's and the 비호's.
## Besides what the 비호's does, the shader knows what a road does to a car (mud, dust, snow, rain) and what a hit does (burn: char, rust
## and ash, cloth eaten by holes), and how dark it is in a covered bed.

const CAMO := 0.0; const PAINT := 2.0; const METAL := 3.0; const RUBBER := 4.0; const CLOTH := 5.0; const LAMP := 6.0; const HOT := 7.0; const WELD := 9.0; const DARK := 10.0; const GLASS := 11.0
const LETTERS := 12.0; const LABEL := 13.0; const NUMBER := 14.0; const LATTICE := 15.0; const WOOD := 16.0
static var _shader := {}; static var _cast: Shader = null; static var _under: Shader = null; static var _tables := {}

static func shader(bones: int) -> Shader:
	if not _shader.has(bones):
		var s := Shader.new(); _shader[bones] = s
		s.code = BODY % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND if Gfx.fplus else "", bones * 3, Gfx.ALBEDO_GLSL + AirbaseArt.HAZE_GLSL, "LIGHT_IS_DIRECTIONAL ? 1.0 :" if Gfx.fplus else ""]
	return _shader[bones]

const BODY := """
shader_type spatial;
render_mode cull_back;
%s
uniform vec4 bones[%d];         // where each bone has gone from where it lies at rest: three rows of a matrix each
uniform vec4 mat_a[52];         // colour, roughness
uniform vec4 mat_b[52];         // metal, grain, wear, kind
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // how the surface leans (r, g), the pattern paint chips in (b), clouds (a)
uniform sampler2D wear_tex : filter_linear_mipmap_anisotropic, repeat_enable;     // thin scratches and specks of light (r), dark ones (g), what the rain has left running down (b; 0.5 nothing)
uniform sampler2D mask_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // the shade in its corners, how worn, what lies on it (0.5 nothing, up dust, down oil)
uniform sampler2D camo_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // which paint, each one's share spread soft (the edge is drawn below)
uniform sampler2D mark_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // letters, numbers and labels (colours as on the screen)
uniform vec3 paints[4];
uniform vec2 number = vec2(0.0);   // which of the numbers it wears: how far that lies from the first
uniform vec3 lift = vec3(0.0); uniform float amb = 1.0;
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);   // what stands round it, for its shine
uniform vec3 dust_col = vec3(0.215, 0.165, 0.108); uniform float dust = 0.6;      // dry, all over where it is thrown or settles
uniform vec3 mud_col = vec3(0.075, 0.052, 0.033); uniform float mud = 0.0;        // wet, thrown up by the wheels
uniform float snow = 0.0; uniform float wet = 0.0; uniform float worn = 0.5; uniform float lamps = 0.0; uniform float stops = 0.0; uniform float eased = 0.0;
uniform float burn = 0.0; uniform float glow = 0.0;   // burnt out, and how much of it still glows
uniform vec4 bed = vec4(0.0); uniform vec2 bed_z = vec2(0.0); uniform float covered = 0.0;      // its covered bed: half its width, its floor, its roof, where it is open (z) and where it ends
uniform float tint = 1.0;       // (each a little lighter or darker than the next)
const float WEAR = 0.78125;
varying vec3 rp; varying vec3 rn; varying vec3 bx; varying vec3 by; varying flat int mt; varying flat int bn;
varying float occ; varying vec3 f0; varying vec3 here; varying vec3 way;
%s
""" + An2Art.ROUND_GLSL + """
void vertex() {
	int code = int(CUSTOM0.x + 0.5); int b = code & 63; mt = (code >> 6) & 63; bn = b; b *= 3;
	vec4 r0 = bones[b]; vec4 r1 = bones[b + 1]; vec4 r2 = bones[b + 2];
	rp = VERTEX; rn = NORMAL; vec4 v = vec4(VERTEX, 1.0); vec3 n = NORMAL;
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)) + vec3(0.0, 1e-6, 0.0)); here = VERTEX; way = NORMAL;
	bx = (MODELVIEW_MATRIX * vec4(r0.x, r1.x, r2.x, 0.0)).xyz; by = (MODELVIEW_MATRIX * vec4(r0.y, r1.y, r2.y, 0.0)).xyz;   // (which way its own x and y go, seen from the eye)
}
void fragment() {
	vec4 A = mat_a[mt]; vec4 B = mat_b[mt]; int kind = int(B.w + 0.5); float off = length(VERTEX);
	vec3 base = A.rgb; float rough = A.a; float metal = B.x; float spec = 0.5; vec3 emis = vec3(0.0);
	bool inked = kind == 12 || kind == 14; vec3 k = texture(mask_tex, UV).rgb; if (inked || kind == 13) { k = vec3(0.92, 0.0, 0.5); }      // (letters lie on the paint of the plate they are on: their first place is that plate's, not one of this picture)
	// (held in: at an edge drawn in part a colour can run past its ends, and the power of a number under nothing is a black dot)
	float shade = clamp(k.r * COLOR.r, 0.0, 1.0); float wear = max(k.g, COLOR.b); float dirt = k.b + COLOR.g - 0.5; vec3 fn = normalize(way);
	shade *= mix(0.30, 1.0, smoothstep(0.08, 0.60, shade));     // (deep in a corner it is darker than the share of the sky seen from there: what comes in has been thrown back by dark paint)
	if (covered > 0.0 && abs(rp.x) < bed.x + 0.06 && rp.y > bed.y - 0.03 && rp.y < bed.z + 0.02 && rp.z > bed_z.x - 0.1 && rp.z < bed_z.y + 0.05) {    // (under its canvas: by how far in, and which way it looks)
		vec2 in_ = vec2(bed.x - abs(rp.x), bed.z - rp.y); float wall = smoothstep(0.03, 0.10, in_.x) + step(bed.w, rp.y) * 0.0; float d = max(rp.z - bed_z.x, 0.0);
		float open = 1.0 / (1.0 + d * d * 1.9) * clamp(0.62 - 0.55 * rn.z, 0.10, 1.0); float in2 = step(dot(vec2(rp.x, rp.y - bed.w), vec2(rn.x, rn.y)), 0.0);     // (looks inward)
		shade *= mix(1.0, clamp(open + 0.02, 0.0, 1.0), covered * max(in2, wall * step(rp.y, bed.z - 0.1)));
	}

	// the grain, laid on from the side of the box this point looks out of (from two of them where it turns from one to the other). From farther than it can be seen from, it is left out
	vec3 nr = normalize(rn); vec3 dx = dFdx(rp); vec3 dy = dFdy(rp); vec3 w8 = nr * nr; w8 *= w8; w8 *= w8; w8 = max(w8 - max(w8.x, max(w8.y, w8.z)) * 0.05, vec3(0.0)); w8 /= w8.x + w8.y + w8.z;
	vec4 fine = vec4(0.5); vec4 wide = vec4(0.0); vec3 lean = vec3(0.0); vec3 mark = vec3(0.10, 0.06, 0.5); bool close = off < 46.0; bool marked = close && kind != 6 && kind != 10 && kind != 11;
	if (close) { fine = vec4(0.0); mark = vec3(0.0); }
	for (int i = 0; i < 3; i++) {
		float q = i == 0 ? w8.x : (i == 1 ? w8.y : w8.z); if (q <= 0.0) { continue; }
		vec2 g = i == 0 ? rp.zy : (i == 1 ? rp.xz : rp.xy); vec2 gx = i == 0 ? dx.zy : (i == 1 ? dx.xz : dx.xy); vec2 gy = i == 0 ? dy.zy : (i == 1 ? dy.xz : dy.xy); float px = length(gx) + length(gy);
		wide += textureGrad(grain_tex, g.yx * 0.37 + 0.37, gx.yx * 0.37, gy.yx * 0.37) * q; if (!close) { continue; }
		vec4 t = textureGrad(grain_tex, g * 2.6, gx * 2.6, gy * 2.6); fine += t * q; if (marked) { mark += textureGrad(wear_tex, g * WEAR + 0.31, gx * WEAR, gy * WEAR).rgb * q; }
		vec2 s = (t.rg * 2.0 - 1.0) * B.y;
		if (kind == 5) { vec2 w = g * 620.0; float far = clamp(1.0 - px * 380.0, 0.0, 1.0); s += vec2(cos(w.x) * step(0.0, sin(w.y)), cos(w.y) * step(sin(w.y), 0.0)) * 0.30 * far; }   // (cloth: its weave)
		else if (kind == 9) { s += vec2(sin((g.x + g.y) * 1150.0), sin((g.x - g.y) * 1150.0)) * 0.30 * clamp(1.2 - px * 460.0, 0.0, 1.0); }      // (a weld's ripples)
		else if (kind == 16) { vec4 r = textureGrad(grain_tex, vec2(g.x * 0.5, g.y * 9.0), vec2(gx.x * 0.5, gx.y * 9.0), vec2(gy.x * 0.5, gy.y * 9.0)); s += vec2(0.0, r.g * 2.0 - 1.0) * 0.5; fine.a = mix(fine.a, r.a, 0.7); }     // (wood: its grain runs along)
		lean += (i == 0 ? vec3(0.0, s.y, s.x) : (i == 1 ? vec3(s.x, 0.0, s.y) : vec3(s, 0.0))) * q;
	}
	float cloud = wide.a * 0.65 + fine.a * 0.35; bool camo = kind == 0 || kind == 9 || inked; float gone = 0.0;
	if (kind == 15) {     // (expanded metal before its radiator: diamonds of a hand's breadth, seen from near; from afar what they come to)
		vec2 g = rp.xy / vec2(0.030, 0.013); vec2 d = abs(fract(vec2(g.x + g.y, g.x - g.y) * 0.5) - 0.5); float e = min(d.x, d.y); float w = fwidth(e) + 1e-4; float wire = mix(1.0 - smoothstep(0.09, 0.09 + w, e), 0.38, clamp(w * 2.6 - 0.25, 0.0, 1.0)); base *= mix(0.045, 1.0, wire); shade *= mix(0.55, 1.0, wire); lean *= wire;
	}
	// ---- its paints, and what is written on it ----
	vec2 at = (inked ? UV : UV2) + (vec2(fine.a, wide.a) - 0.5) * 0.00035; vec4 ink = kind >= 12 && kind <= 14 ? texture(mark_tex, UV2 + (kind == 14 ? number : vec2(0.0))) : vec4(0.0);
	if (camo) {
		vec3 c = texture(camo_tex, at).rgb; float left = clamp(1.0 - c.r - c.g - c.b, 0.0, 1.0); c *= c * c; left *= left * left;     // (sprayed by hand: an edge some 3 cm soft)
		base *= (paints[0] * c.r + paints[1] * c.g + paints[2] * c.b + paints[3] * left) / max(c.r + c.g + c.b + left, 1e-5); spec = 0.40;    // (flat paint: it does not turn white against the sun)
	}
	if (kind >= 12 && kind <= 14) { vec3 q = ink.rgb; q *= q * (q * 0.305306011 + 0.682171111) + 0.012522878; if (kind == 13) { base = q; } else { base = mix(base, q, ink.a * (0.90 - 0.22 * smoothstep(0.50, 0.90, fine.b))); } }
	shade = pow(clamp(shade, 0.0, 1.0), 1.0 - eased); float run = (mark.b - 0.5) * (1.0 - smoothstep(0.35, 0.80, abs(fn.y)));
	mark.r *= 0.30 + 0.95 * smoothstep(0.30, 0.70, wide.b * 0.6 + wide.a * 0.4);     // (here more, there less: so that the same scratch is not seen again 1.28 m on)

	// ---- what it is ----
	if (camo || kind == 2 || kind == 13 || kind == 15) {   // paint: a little different each piece, bleached where the sun gets at it
		base *= (0.93 + 0.13 * cloud + 0.05 * (wide.b - 0.5) + 0.10 * (fine.b - 0.5)) * tint; if (kind == 2) { base *= 0.94 + 0.12 * COLOR.a; }
		base = mix(base, base * vec3(1.18, 1.16, 1.12) + 0.002, smoothstep(0.3, 0.95, fn.y) * 0.40);
		rough += (fine.a - 0.5) * 0.05 + (wide.b - 0.5) * 0.05;
		base *= (1.0 + 0.07 * run) * (1.0 - 0.42 * mark.g); base = mix(base, base * 1.40 + vec3(0.036, 0.032, 0.025), mark.r * 0.85);     // (rain, grime, and what has scraped along it or been thrown at it)
		base = mix(base, base * 1.32 + 0.008, smoothstep(0.16, 0.70, wear) * 0.42);     // (its edges, rubbed paler)
		float c = clamp(wear * wear * B.z * worn * 1.15, 0.0, 1.0) * 0.72; float n = fine.b * 0.60 + wide.b * 0.40;
		float chip = c > 0.004 ? smoothstep(1.0 - c, 1.035 - c, n) : 0.0; float rim = c > 0.004 ? smoothstep(0.84 - c, 1.0 - c, n) * (1.0 - chip) : 0.0;
		base = mix(base, mix(base * 1.5 + 0.005, vec3(0.110, 0.066, 0.044), 0.50), rim * 0.55);                                      // (rubbed to the red-brown under it first)
		base = mix(base, vec3(0.205, 0.195, 0.180), chip); metal = mix(metal, 0.55, chip); rough = mix(rough, 0.46, chip);          // (then to the steel, dulled by the weather)
	} else if (kind == 3) { base *= 0.74 + 0.42 * cloud; rough += (cloud - 0.5) * 0.22 - wear * 0.05; }   // bare metal: handled, a little tarnished
	else if (kind == 7) { base *= 0.70 + 0.55 * cloud; base = mix(base, vec3(0.090, 0.055, 0.034), smoothstep(0.45, 0.75, wide.b) * 0.40); rough += (cloud - 0.5) * 0.3; }   // the exhaust: burnt, rusty, sooted
	else if (kind == 4) { base *= (0.90 + 0.22 * cloud) * (1.0 + 0.14 * run); base = mix(base, vec3(0.052, 0.050, 0.046), wear * 0.12 + 0.08 * wide.a); base = mix(base, vec3(0.092, 0.085, 0.074), mark.r * 0.55); }      // rubber: greyed where the weather gets at it
	else if (kind == 5) { base *= (0.76 + 0.50 * cloud) * (0.96 + 0.08 * COLOR.a) * tint; base = mix(base, base * 1.55 + 0.004, smoothstep(0.1, 0.6, wear) * 0.40); base *= 1.0 + 0.16 * run; base = mix(base, base * 1.25, smoothstep(0.4, 1.0, fn.y) * 0.5); }      // canvas: faded on top, rubbed pale over the bows
	else if (kind == 16) { base *= 0.62 + 0.75 * fine.a; base = mix(base, base * 1.8 + 0.01, wear * 0.5); }
	else if (kind == 6) { emis += base * lamps * (B.x > 0.3 ? 9.0 : 3.0) + (A.r > 0.15 && A.g < 0.03 ? base * stops * 7.0 : vec3(0.0)); }

	// ---- what lies on it: dust, mud, oil, snow ----
	if (kind != 6 && kind != 10 && kind != 11) {
		float in_ = clamp(dirt * 2.0 - 1.0, 0.0, 1.0); float du = in_ * dust; float oi = clamp(1.0 - dirt * 2.0, 0.0, 1.0); if (kind == 4) { du *= 0.45; }
		float cl = fine.a * 0.45 + wide.a * 0.55; float d = max(du * (0.62 + 0.40 * cl) * 0.66, smoothstep(0.52, 0.95, du + (cl - 0.5) * 0.62) * (kind == 4 ? 0.30 : 0.84));
		base = mix(base, dust_col * (0.76 + 0.40 * fine.a), d); rough = mix(rough, 0.94, d); metal *= 1.0 - 0.9 * d; spec = mix(spec, 0.22, d); lean *= 1.0 - 0.4 * d;
		if (mud > 0.0) {
			float low = smoothstep(1.75, 0.55, here.y) * 0.60; float m = (in_ * 0.85 + low * (0.35 + 0.8 * in_)) * mud; m = smoothstep(0.34, 0.50, m + (wide.b * 0.5 + fine.b * 0.5 - 0.5) * 0.75);
			base = mix(base, mud_col * (0.70 + 0.60 * fine.a), m); rough = mix(rough, 0.42, m); metal *= 1.0 - m; spec = mix(spec, 0.45, m); lean += (vec3(fine.rg, 0.5) * 2.0 - 1.0) * 0.16 * m;
		}
		base *= mix(vec3(1.0), vec3(0.42, 0.38, 0.33), oi); rough = mix(rough, 0.27, smoothstep(0.22, 0.75, oi) * 0.50);
		if (snow > 0.0) {
			float up = fn.y + (wide.a - 0.5) * 0.9 + (fine.a - 0.5) * 0.35; float s = smoothstep(0.52, 0.72, up) * smoothstep(0.25, 0.60, shade); s = max(s, smoothstep(0.55, 0.75, in_ * 0.9 + (wide.b - 0.5) * 0.9 + 0.08) * 0.85); s *= snow;
			base = mix(base, vec3(0.78, 0.81, 0.86), s); rough = mix(rough, 0.72, s); metal *= 1.0 - s; spec = mix(spec, 0.35, s); lean *= 1.0 - 0.6 * s;
		}
	}
	// ---- and what a fire leaves ----
	if (burn > 0.0) {
		float n = wide.a * 0.55 + fine.b * 0.45; float c = smoothstep(0.0, 0.45, burn * 1.45 - n * 0.45);
		if (kind == 5 && burn * 1.6 - n > 0.55) { gone = 1.0; }
		vec3 ash = mix(vec3(0.012, 0.011, 0.010), vec3(0.115, 0.050, 0.022), smoothstep(0.46, 0.66, wide.b * 0.6 + fine.a * 0.4) * step(float(kind == 4 || kind == 5), 0.5)); ash = mix(ash, vec3(0.20, 0.19, 0.18), smoothstep(0.62, 0.80, fine.a * 0.5 + wide.a * 0.5) * 0.5);
		base = mix(base, ash, c); metal *= 1.0 - 0.8 * c; rough = mix(rough, 0.92, c); spec = mix(spec, 0.25, c); if (kind == 6 || kind == 11) { emis *= 1.0 - c; }
		float em = smoothstep(0.66, 0.90, fine.b * 0.45 + wide.a * 0.55 + 0.16 * (1.0 - shade)) * glow * c; emis += vec3(1.9, 0.30, 0.03) * em * em;
	}
	if (gone > 0.5) { discard; }
	if (kind == 6 || kind == 11) { spec = 0.62; shade = mix(shade, 1.0, 0.5); }
	if (kind == 10) { spec = 0.12; }
	if (wet > 0.0) { base *= 1.0 - 0.35 * wet * (1.0 - metal); rough = mix(rough, 0.13, wet * (0.45 + 0.5 * max(fn.y, 0.0)) * (kind == 5 ? 0.6 : 1.0)); }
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

## what casts its shadow: places alone, by the same bones
const SHADE_SHADER := """
shader_type spatial;
render_mode cull_back, unshaded;
uniform vec4 bones[%d];
void vertex() { int b = int(CUSTOM0.x + 0.5) * 3; vec4 v = vec4(VERTEX, 1.0); VERTEX = vec3(dot(bones[b], v), dot(bones[b + 1], v), dot(bones[b + 2], v)); }
void fragment() { ALBEDO = vec3(0.0); }
"""
static var _casts := {}
static func cast_shader(bones: int) -> Shader:
	if not _casts.has(bones): var s := Shader.new(); s.code = SHADE_SHADER % (bones * 3); _casts[bones] = s
	return _casts[bones]

## a vehicle's table of what its pieces are made of, as the shader takes it, in the order of the mesh's own list
static func rows(who: String, m: Mesh, mats: Dictionary, paints: Array) -> Dictionary:
	if not _tables.has(who):
		var a := PackedVector4Array(); var b := PackedVector4Array(); var p := PackedVector3Array()
		for n: String in m.get_meta("mats"):
			var q: Array = mats[n]; var c: Array = q[0]; a.push_back(Vector4(c[0], c[1], c[2], q[1])); b.push_back(Vector4(q[2], q[3], q[4], q[5]))
		while a.size() < 52: a.push_back(Vector4.ZERO); b.push_back(Vector4.ZERO)
		for c: Array in paints: p.push_back(Vector3(c[0], c[1], c[2]))
		_tables[who] = {"mat_a": a, "mat_b": b, "paints": p}
	return _tables[who]

## how much farther off its lighter meshes begin, by the stage's grade (FieldArt.grade: 낮음, between, 최고)
const NEAR := [1.0, 1.0, 3.0]

## what stands in the world of one of them. Each vehicle's own class is an heir: it knows its bones (names) and how they stand (_bones)
class Rig:
	var root: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D; var smat: ShaderMaterial; var under: MeshInstance3D; var umat: ShaderMaterial
	var g: Array[Transform3D] = []; var rows := PackedVector4Array(); var lamp := {}; var names: PackedStringArray; var nb := 0
	var fly := {}             # bones that have come off: where each is now, in its own frame (Transform3D)
	var gone := {}            # bones that are not there (true)
	var _p := PackedVector3Array(); var _d := PackedVector3Array(); var mid := PackedVector3Array(); var _was := PackedVector4Array()
	const NONE := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3(0, -50, 0))

	## dir: its folder; who: its name; mats, paints: its tables
	func build(parent: Node3D, where: Transform3D, dir: String, who: String, mats: Dictionary, paints: Array, bones: int) -> void:
		nb = bones; root = Node3D.new(); root.name = who; root.transform = where; parent.add_child(root)
		var m: ArrayMesh = Gfx.shape(dir + who + ".res"); var box: AABB = (m.get_meta("box") as AABB).grow(0.3); var t := CarArt.rows(who, m, mats, paints)
		names = m.get_meta("names"); lamp = m.get_meta("lamp"); mid = m.get_meta("middle"); var a: PackedFloat32Array = m.get_meta("axes")
		for b in nb: _p.push_back(Vector3(a[b * 6], a[b * 6 + 1], a[b * 6 + 2])); _d.push_back(Vector3(a[b * 6 + 3], a[b * 6 + 4], a[b * 6 + 5])); g.push_back(Transform3D.IDENTITY)
		rows.resize(nb * 3)
		mi = MeshInstance3D.new(); mi.name = "Body"; mi.mesh = m; mi.custom_aabb = box; mat = ShaderMaterial.new(); mat.shader = CarArt.shader(nb); mi.material_override = mat; root.add_child(mi)
		for k: String in ["mask", "camo", "mark"]: mat.set_shader_parameter(k + "_tex", Gfx.pic(dir + who + "_%s.webp" % k))
		mat.set_shader_parameter("grain_tex", load(VulcanArt.DIR + "vulcan_grain.webp")); mat.set_shader_parameter("wear_tex", Gfx.pic(BihoArt.DIR + "biho_wear.webp"))
		for k: String in t: mat.set_shader_parameter(k, t[k])
		if not Gfx.fplus: mat.set_shader_parameter("eased", 0.6)
		stand = MeshInstance3D.new(); stand.name = "Shade"; stand.mesh = Gfx.shape(dir + who + "_shade.res"); stand.custom_aabb = box; smat = ShaderMaterial.new(); smat.shader = CarArt.cast_shader(nb); stand.material_override = smat; root.add_child(stand)
		if Gfx.fplus: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		else: stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stand.layers = 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)
		if CarArt._under == null: CarArt._under = Shader.new(); CarArt._under.code = VulcanArt.GROUND_SHADER
		under = MeshInstance3D.new(); under.name = "Ground"; var pm := PlaneMesh.new(); pm.size = m.get_meta("ground"); under.mesh = pm; under.position.y = 0.03; under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		umat = ShaderMaterial.new(); umat.shader = CarArt._under; umat.render_priority = -1; umat.set_shader_parameter("tex", load(dir + who + "_ground.webp")); under.material_override = umat; root.add_child(under)
		near(CarArt.NEAR[FieldArt.grade()])

	func near(k: float) -> void: mi.lod_bias = k
	## a turn about an axis that goes through a point
	func _turn(b: int, deg: float) -> Transform3D: var q := Basis(_d[b], deg_to_rad(deg)); return Transform3D(q, _p[b] - q * _p[b])
	func _bones() -> void: pass
	## the parts put where its numbers say, and the shaders told
	func pose() -> void:
		_bones()
		for b in nb:
			var x := NONE if gone.has(b) else (fly[b] as Transform3D if fly.has(b) else g[b]); var s := x.basis; var c := x.origin; var w := b * 3
			rows[w] = Vector4(s.x.x, s.y.x, s.z.x, c.x); rows[w + 1] = Vector4(s.x.y, s.y.y, s.z.y, c.y); rows[w + 2] = Vector4(s.x.z, s.y.z, s.z.z, c.z)
		if rows != _was: mat.set_shader_parameter("bones", rows); smat.set_shader_parameter("bones", rows); _was = rows.duplicate()
	func bone(n: String) -> int: return names.find(n)
	## a place given at rest, where it is now (in the world)
	func at(b: int, p: Vector3) -> Vector3: return root.global_transform * (g[b] * p)
	func around(horizon: Color, zenith: Color, ground: Color) -> void:
		mat.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b)); mat.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b)); mat.set_shader_parameter("ground", Vector3(ground.r, ground.g, ground.b))
	func dress(k: String, v: Variant) -> void: mat.set_shader_parameter(k, v)
