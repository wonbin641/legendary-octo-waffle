class_name ThrowArt
## Stage 5's three things to throw (1.61.0), as the owner's pictures and films show them, each at its own size, in your
## right hand as you throw it (your hand round it, your forearm toward your elbow) and on its own in the room once it has
## left your hand:
## - the 콩알탄 (a snap): a pinch of gravel twisted up in white tissue paper, 15 mm across its bulb, its tail twisted to a
##   point and flared and torn at its end, 30 mm in all; the gravel seen through the paper as grey grit
## - the 탄산음료 캔 폭탄 (a soda can bomb): a 355 ml can, glossy red, cold and beaded with water; its aluminium foot, neck
##   and lid; a wick of braided cotton through a hole by its rim; a black plastic lever clipped over its rim and down its
##   side, a steel split key ring through the eye on the lever's top (a grenade's pin and lever)
## - the 분필 가루 지우개 (a chalk board eraser): an oak block, its edges rounded off, chalk rubbed into it; under it its
##   felt in three strips along it, beige and grey layers seen from the side, grey and chalky underneath; chalk crumbs
## Each is one mesh (the can in three: its body, its lid with the wick, its lever with the ring: they part as it goes off),
## your hand round it another, your hand opened as you let go another, and your forearm (RulerArt's); drawn by one shader
## (SHADER) that reads each corner's surface as WaterArt's does

const SNAP := "snap"; const SODA := "soda"; const CHALK := "chalk"
const KINDS := [SNAP, SODA, CHALK]

# ---------------- the surfaces ----------------
## the patterns the shader knows (UV2.x; COLOR.a: each one's own extra), and the colours
const PLAIN := 0; const PAPER := 1; const PAINT := 2; const ALU := 3; const WICK := 4; const BLACK := 5; const STEEL := 6
const GLOVE := 7; const SKIN := 8; const OAK := 9; const FELT := 10; const DARK := 11
const C_PAPER := Color("f3efe5"); const C_RED := Color("c3101b"); const C_ALU := Color("c6c9cd"); const C_LID := Color("bcc0c5")
const C_WICK := Color("ece4d0"); const C_BLACK := Color("18181a"); const C_STEEL := Color("bcc0c5"); const C_OAK := Color("cfa676")
const C_FELT := Color("b6aa95"); const C_CHALK := Color("f2f0ea"); const C_DARK := Color("0b0b0c")

## the can's wall: its beads of water as a sheet round it (metres; DROPS: the noise's repeats a metre, five times round
## the can, so they meet where they go round: its cells about 3 mm apart)
const DROPS := 5.0 / (TAU * 0.0331)
const LAYER := 0.0014    # the eraser's felt: its layers' thickness, from its foot up
const FELT_Y0 := -0.0140

const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
uniform float soot = 0.0;
varying vec3 opos; varying vec3 onrm;
%s
const float CAN_R = %.5f; const float DROPS = %.3f; const float LAYER = %.5f; const float FELT_Y0 = %.5f;
const vec3 S_TOP = vec3(0.86, 0.84, 0.8); const vec3 S_MID = vec3(0.34, 0.31, 0.28); const vec3 S_BOT = vec3(0.06, 0.055, 0.05);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
float panel(vec3 d, vec3 P, float w, float soft) {
	float dist = length(P); vec3 n = P / dist; float c = dot(d, n);
	if (c <= 0.0) return 0.0;
	vec3 z = -n; vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), z)); vec3 y = cross(z, x); vec3 h = d * (dist / c) - P; float e = soft * dist;
	return (1.0 - smoothstep(w * 0.5 - e, w * 0.5 + e, abs(dot(h, x)))) * (1.0 - smoothstep(w * 0.2 - e, w * 0.2 + e, abs(dot(h, y))));
}
vec3 studio(vec3 d, float r) {
	float soft = 0.02 + r * 0.35; vec3 c = sky(d);
	c = mix(c, vec3(1.25), panel(d, vec3(5.0, 6.0, 2.0), 6.0, soft));
	c = mix(c, vec3(1.1, 0.95, 0.75), panel(d, vec3(-6.0, 4.0, -3.0), 4.0, soft));
	c = mix(c, vec3(1.15), panel(d, vec3(0.0, 8.0, -6.0), 8.0, soft));
	c = mix(c, vec3(0.62, 0.78, 1.0), panel(d, vec3(3.0, -2.0, 7.0), 5.0, soft));
	return c;
}
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec4 tri(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
float hash1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
// the surface's normal as a height over it (metres) moves it (from how the height changes from one pixel to the next)
vec3 bump(vec3 N, vec3 P, float h) {
	vec3 dpdx = dFdx(P); vec3 dpdy = dFdy(P); float dhdx = dFdx(h); float dhdy = dFdy(h);
	vec3 r1 = cross(dpdy, N); vec3 r2 = cross(N, dpdx); float det = dot(dpdx, r1);
	vec3 g = sign(det) * (dhdx * r1 + dhdy * r2);
	return normalize(abs(det) * N - g);
}
// beads of water on a sheet (uv in metres; their gradients for the texture's detail): big ones and small, the big ones
// bigger where they gather; their height, 0 to 1
float beads(vec2 uv, vec2 gx, vec2 gy) {
	float big = textureGrad(noise_tex, uv * DROPS, gx * DROPS, gy * DROPS).g;
	float small = textureGrad(noise_tex, uv * DROPS * 3.0 + vec2(0.37, 0.11), gx * DROPS * 3.0, gy * DROPS * 3.0).g;
	float where = textureGrad(noise_tex, uv * DROPS * 0.2 + vec2(0.71, 0.29), gx * DROPS * 0.2, gy * DROPS * 0.2).b;
	float rb = mix(0.025, 0.12, smoothstep(0.3, 0.8, where));
	float hb = clamp(1.0 - big / rb, 0.0, 1.0); float hs = clamp(1.0 - small / 0.055, 0.0, 1.0);
	return max(sqrt(hb), sqrt(hs) * 0.6);
}
void vertex() {
	opos = VERTEX; onrm = NORMAL;
}
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec3 on = normalize(onrm);
	vec4 nz = tri(opos * 16.0, on); vec4 fz = tri(opos * 70.0, on); vec4 sz = tri(opos * 190.0, on);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	float nv0 = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 glow = vec3(0.0); float h = 0.0;   // (a height over the surface, metres: its bumps)
	vec3 f0x = vec3(-1.0);
	if (pat == 1) {   // tissue paper: its fibres and creases, the light through it; the gravel in it seen through it as grey grit (extra)
		float fib = tri(opos * vec3(900.0, 260.0, 900.0), on).b;
		float grit = 1.0 - smoothstep(0.07, 0.16, tri(opos * 330.0, on).g);
		base *= 0.93 + 0.09 * fib;
		base = mix(base, base * vec3(0.58, 0.56, 0.53), grit * extra * 0.6);
		h = (fz.r - 0.5) * 0.00012 + (fib - 0.5) * 0.00002 + grit * extra * 0.00010;
		glow += lin(vec3(1.0, 0.97, 0.9)) * (0.04 + 0.16 * pow(1.0 - nv0, 2.0)) * (1.0 - extra * 0.4);
		rough = 0.86; f0x = vec3(0.03);
	} else if (pat == 2 || pat == 3) {   // the can: its red paint (a clear coat over it, the aluminium in it) or its bare aluminium; cold, beaded with water (extra: how many)
		bool top = on.y > 0.6;
		vec2 uvA = top ? opos.xz : vec2(atan(opos.z, opos.x) * CAN_R, opos.y);
		vec2 uvB = top ? opos.xz : vec2(atan(-opos.z, -opos.x) * CAN_R, opos.y);
		vec2 gx = dFdx(uvA); vec2 gy = dFdy(uvA); vec2 gxb = dFdx(uvB); vec2 gyb = dFdy(uvB);
		if (abs(gx.x) + abs(gy.x) > abs(gxb.x) + abs(gyb.x)) { gx = gxb; gy = gyb; }   // (round the seam where the angle wraps)
		if (pat == 2) {
			base *= 0.95 + 0.06 * nz.b;
			rough = clamp(rough + (fz.g - 0.5) * 0.05, 0.08, 0.4);
			h = (sz.b - 0.5) * 0.000012;   // (the coat's faint orange peel)
		} else {   // the aluminium: turned (fine rings round it, on its lid round its middle)
			float rr = (top ? length(opos.xz) : opos.y) * 900.0;
			vec2 cA = vec2(rr, atan(opos.z, opos.x) * 0.477465); vec2 cB = vec2(rr, atan(-opos.z, -opos.x) * 0.477465);   // (three times round the texture)
			vec2 dx = dFdx(cA); vec2 dy = dFdy(cA); vec2 dxb = dFdx(cB); vec2 dyb = dFdy(cB);
			if (abs(dx.y) + abs(dy.y) > abs(dxb.y) + abs(dyb.y)) { dx = dxb; dy = dyb; }
			float ln = textureGrad(noise_tex, cA, dx, dy).b;
			base *= 0.92 + 0.1 * ln;
			rough = clamp(rough + (ln - 0.5) * 0.12, 0.12, 0.6);
		}
		float b = beads(uvA, gx, gy) * extra;
		float wet = smoothstep(0.02, 0.14, b);
		float mist = smoothstep(0.25, 0.7, textureGrad(noise_tex, uvA * DROPS * 0.5 + vec2(0.13, 0.57), gx * DROPS * 0.5, gy * DROPS * 0.5).b) * extra;   // (the finest mist of it: a frost on the gloss)
		rough = mix(rough, rough + 0.16, mist); base = mix(base, base * 1.06 + vec3(0.015), mist * 0.5);
		h += b * 0.00024;
		base = mix(base, base * 0.7, wet * 0.6);   // (through a bead: a little darker)
		rough = mix(rough, 0.035, wet); metal = mix(metal, 0.15, wet * 0.8);
	} else if (pat == 4) {   // braided cotton: its threads; burnt black from its tip once lit (soot: how far down; extra: how far along it this is)
		float th = tri(opos * 1400.0, on).b;
		base *= 0.85 + 0.2 * th;
		float burnt = smoothstep(1.0 - soot - 0.04, 1.0 - soot + 0.02, extra) * step(0.001, soot);
		base = mix(base, vec3(0.012), burnt * 0.92);
		h = (th - 0.5) * 0.00006;
		rough = 0.95; f0x = vec3(0.025);
	} else if (pat == 5) {   // black plastic: satin, its moulding's faint texture
		base *= 0.9 + 0.2 * nz.b;
		rough = clamp(rough + (fz.r - 0.5) * 0.14, 0.2, 0.7);
		base = mix(base, base * 2.6, edge * 0.5);
		h = (sz.g - 0.5) * 0.000015;
	} else if (pat == 6) {   // polished steel
		base *= 0.9 + 0.12 * nz.b;
		rough = clamp(rough + (fz.g - 0.5) * 0.1, 0.08, 0.5);
	} else if (pat == 7) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 8) {   // skin (a nail: extra)
		base *= 0.92 + 0.14 * nz.b + 0.06 * fz.g * near_k;
		base = mix(base, base * vec3(1.08, 0.9, 0.88), smoothstep(0.55, 0.8, nz.r) * 0.45);
		if (extra > 0.5) { rough = 0.26; base *= 1.04; }
	} else if (pat == 9) {   // oak: its grain along the block (lines across its top and up its sides; its rings' arcs at its ends), the pale flecks of its rays; chalk rubbed into it (extra)
		vec3 w = pow(abs(on), vec3(6.0)); w /= (w.x + w.y + w.z + 1e-5);
		float wv = texture(noise_tex, vec2(opos.x * 3.0, 0.31)).b * 0.003 + texture(noise_tex, vec2(opos.x * 11.0, 0.77)).r * 0.0007;   // (the grain's wander along it)
		float rt = (opos.z + 0.071 + wv) * 290.0;            // its top: the rings cut through flat, lines along it
		float rs = (opos.y + 0.043 + wv) * 290.0;            // its sides: up them
		float re = length(vec2(opos.y + 0.043, opos.z + 0.071)) * 290.0;   // its ends: the rings' arcs
		float ring = rt * w.y + rs * w.z + re * w.x;
		float jit = texture(noise_tex, vec2(opos.x * 3.0 + 0.1, ring * 0.031)).r * 1.4 + texture(noise_tex, vec2(opos.x * 9.0, ring * 0.11)).b * 0.35;
		float rv = ring + jit; float ph = fract(rv); float yr = hash1(floor(rv));
		float late = smoothstep(0.42 + 0.3 * yr, 0.62 + 0.25 * yr, ph) * (1.0 - smoothstep(0.93, 1.0, ph));   // (the dark latewood of each year's ring: wider in some years)
		float pore = (1.0 - smoothstep(0.04, 0.1, texture(noise_tex, vec2(opos.x * 34.0, ring * 0.41)).g)) * (1.0 - smoothstep(0.0, 0.3, ph));   // (the open pores of its earlywood)
		float fleck = smoothstep(0.62, 0.9, texture(noise_tex, vec2(opos.x * 48.0 + 0.2, ring * 0.06)).a) * (w.y + w.z);   // (its rays' pale flecks)
		base *= 0.93 + 0.12 * texture(noise_tex, vec2(opos.x * 1.5, ring * 0.004)).b;
		base = mix(base, base * vec3(0.66, 0.55, 0.43), late * 0.7);
		base *= 1.0 - pore * 0.3;
		base = mix(base, min(base * 1.18, vec3(1.0)), fleck * 0.5);
		float smudge = smoothstep(0.66, 0.86, nz.b * 0.75 + fz.r * 0.3) * extra;
		base = mix(base, lin(vec3(0.88, 0.87, 0.84)), smudge * 0.35);
		rough = clamp(0.42 + late * 0.12 + pore * 0.2 + smudge * 0.35, 0.3, 0.95);
		h = -late * 0.00004 - pore * 0.00004 + fleck * 0.00001;
		base = mix(base, base * 1.25, edge * 0.3);
	} else if (pat == 10) {   // felt: its layers beige and grey up its sides, grey underneath with the chalk dust in it (extra)
		float fuzz = tri(opos * 700.0, on).b;
		float dust = smoothstep(0.38, 0.8, tri(opos * 2.5, on).b + tri(opos * 9.0, on).r * 0.22 - 0.08);   // (the chalk dust: soft smears)
		if (on.y < -0.6) {
			base = lin(vec3(0.46, 0.45, 0.43)) * (0.96 + 0.08 * nz.r);
			base = mix(base, lin(vec3(0.86, 0.85, 0.82)), dust * 0.55 * extra);
		} else {
			float lv = (opos.y - FELT_Y0) / LAYER; float li = floor(lv);
			float tone = hash1(li * 1.7 + 3.0);
			vec3 beige = lin(vec3(0.77, 0.71, 0.61)); vec3 grey = lin(vec3(0.46, 0.45, 0.43));
			base = mix(beige, grey, step(0.5, tone)) * (0.92 + 0.1 * hash1(li + 9.0));
			base *= 1.0 - 0.3 * (1.0 - smoothstep(0.0, 0.14, fract(lv)));   // (the line where two layers meet)
			base = mix(base, lin(vec3(0.88, 0.87, 0.84)), smoothstep(0.5, 0.9, dust) * 0.3 * extra);
			h = -(1.0 - smoothstep(0.0, 0.14, fract(lv))) * 0.00008;
		}
		base *= 0.97 + 0.05 * fuzz * near_k + 0.025 * (1.0 - near_k);
		rough = 0.98; f0x = vec3(0.02);
	} else if (pat == 11) {   // the dark of a hole
		rough = 0.9; f0x = vec3(0.02);
	}
	NORMAL = bump(NORMAL, VERTEX, h * near_k);
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough;
	vec3 n = NORMAL; vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = f0x.x >= 0.0 ? f0x : max(mix(vec3(0.04), base, metal), vec3(0.06));
	vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) + glow);
}
"""
static var _mats := {}
## the material: in your hand (it writes the hand's stencil, as the toys in your hands do; the room's light in it brighter)
## or in the room
static func mat(hand := true) -> ShaderMaterial:
	if not _mats.has(hand):
		var sh := Shader.new()
		sh.code = SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND if hand else "", Gfx.ALBEDO_GLSL, CAN_R, DROPS, LAYER, FELT_Y0]
		var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.9 if hand else 0.6)
		_mats[hand] = m
	return _mats[hand]
## ...a can's own in the room (its wick burns down on its own)
static func can_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = mat(false).shader; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.6)
	return m

# ---------------- the snap ----------------
## its outline: [height, radius] from its bulb's foot up its tail to its torn end (metres; the bulb's middle at 0)
const SNAP_PROFILE := [[-0.0077, 0.0005], [-0.0074, 0.0023], [-0.0067, 0.0041], [-0.0055, 0.0057], [-0.0037, 0.0069], [-0.0017, 0.0076], [0.0004, 0.0077],
	[0.0024, 0.0073], [0.0040, 0.0063], [0.0053, 0.0048], [0.0063, 0.0032], [0.0071, 0.0023], [0.0084, 0.0019], [0.0105, 0.0017], [0.0130, 0.0016],
	[0.0155, 0.0018], [0.0177, 0.0022], [0.0196, 0.0029], [0.0211, 0.0034], [0.0222, 0.0032]]
const SNAP_NECK := 0.0063       # where its tail is twisted from: so many radians a metre up it
const SNAP_TWIST := 650.0
const SNAP_PLEATS := 9          # the folds the paper is gathered in
const SNAP_R := 0.0077
static func snap(k: ArtKit, n := 40) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 6101
	var lumps: Array = []   # (the gravel under the paper)
	for j in 9: lumps.push_back([rng.randf_range(0.0, TAU), rng.randf_range(-0.0060, 0.0035), rng.randf_range(0.04, 0.09)])
	var rings: Array = []; var aval := PackedFloat32Array(); var m := SNAP_PROFILE.size()
	for i in m:
		var y: float = SNAP_PROFILE[i][0]; var r0: float = SNAP_PROFILE[i][1]
		var pl := clampf((y + 0.001) / 0.007, 0.0, 1.0) * 0.30 + clampf((y - 0.0165) / 0.0055, 0.0, 1.0) * 0.2   # (no folds round its foot; deeper up to its neck, deeper again where it flares)
		var tw := maxf(0.0, y - SNAP_NECK) * SNAP_TWIST
		var ring := PackedVector3Array()
		for j in n:
			var a := TAU * j / n; var f := cos(SNAP_PLEATS * (a + tw) + 0.7 * sin(3.0 * a + 1.3))
			var r := r0 * (1.0 + pl * signf(f) * pow(absf(f), 0.7) * (0.8 + 0.3 * sin(5.0 * a + 0.4)))
			if y < 0.004:
				for lp: Array in lumps:
					var da := wrapf(a - float(lp[0]), -PI, PI) * r0; var dd := sqrt(da * da + pow(y - float(lp[1]), 2.0))
					r *= 1.0 + float(lp[2]) * pow(maxf(0.0, 1.0 - dd / 0.0032), 2.0)
			if i == m - 1: r *= 1.0 + 0.28 * sin(7.0 * a + 2.0) * cos(3.0 * a)   # (its torn end)
			ring.push_back(Vector3(cos(a) * r, y + (0.0006 * sin(5.0 * a + 1.0) if i == m - 1 else 0.0), sin(a) * r))
		rings.push_back(ring); aval.push_back(clampf(1.0 - (y - 0.0035) / 0.0025, 0.0, 1.0))
	k.paint(C_PAPER, 0.0, 0.86, PAPER)
	k.grid(rings, true, true, [], aval)
	k.paint(C_PAPER, 0.0, 0.86, PAPER, 0, 1.0); k.cap(rings[0], Vector3(0.0, 0.0, 0.0))
	k.paint(C_PAPER, 0.0, 0.86, PAPER, 0, 0.0); k.cap(rings[m - 1], Vector3(0.0, 0.0, 0.0))

# ---------------- the can ----------------
## a 355 ml can (66 mm across, 122 mm high), its middle at 0, its axis up: its outline [radius, height from its foot] in
## four (its foot's aluminium, its red wall, its aluminium neck and the rim's double seam, its lid sunk inside the rim)
const CAN_R := 0.0331
const CAN_H := 0.1222
const CAN_FOOT := [[0.0, 0.0100], [0.0060, 0.0098], [0.0120, 0.0090], [0.0170, 0.0075], [0.0205, 0.0055], [0.0228, 0.0032], [0.0243, 0.0012], [0.0252, 0.0002],
	[0.0258, 0.0], [0.0265, 0.0002], [0.0278, 0.0012], [0.0296, 0.0034], [0.0310, 0.0055], [0.0316, 0.0066]]
const CAN_WALL := [[0.0316, 0.0066], [0.0322, 0.0080], [0.0327, 0.0095], [0.0330, 0.0110], [0.0331, 0.0125], [0.0331, 0.0400], [0.0331, 0.0700], [0.0331, 0.1040],
	[0.0329, 0.1056], [0.0325, 0.1070]]
const CAN_NECK := [[0.0325, 0.1070], [0.0318, 0.1090], [0.0308, 0.1115], [0.0298, 0.1140], [0.0289, 0.1162], [0.0283, 0.1180], [0.0281, 0.1192], [0.0285, 0.1197],
	[0.0290, 0.1202], [0.0292, 0.1210], [0.0290, 0.1218], [0.0284, 0.1222], [0.0277, 0.1221], [0.0272, 0.1215], [0.0268, 0.1200], [0.0265, 0.1180], [0.0262, 0.1165],
	[0.0257, 0.1158], [0.0250, 0.1157], [0.0243, 0.1160]]
const CAN_LID := [[0.0243, 0.1160], [0.0235, 0.1166], [0.0222, 0.1168], [0.0212, 0.1172], [0.0202, 0.1169], [0.0185, 0.1167], [0.0150, 0.1167], [0.0100, 0.1168],
	[0.0050, 0.1169], [0.0, 0.1169]]
const LID_Y := 0.1169 - CAN_H * 0.5
const HOLE := Vector3(0.0, LID_Y, -0.0135)   # the wick's hole in its lid, its radius
const HOLE_R := 0.0031
static func _prof(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Array in pts: out.push_back(Vector2(float(q[0]), float(q[1]) - CAN_H * 0.5))
	return out
## its body: its foot, its wall, its neck (the beads of water: extra)
static func can_body(k: ArtKit, n := 64) -> void:
	k.paint(C_ALU, 1.0, 0.36, ALU, 0, 0.45); k.lathe(_prof(CAN_FOOT), n)
	k.paint(C_RED, 0.35, 0.15, PAINT, 0, 1.0); k.lathe(_prof(CAN_WALL), n)
	k.paint(C_ALU, 1.0, 0.34, ALU, 0, 0.6); k.lathe(_prof(CAN_NECK), n)
## its lid (with the rim's seam's inside), the wick's hole with a little ring round it, the wick
static func can_lid(k: ArtKit, n := 64) -> void:
	k.paint(C_LID, 1.0, 0.28, ALU, 0, 0.3); k.lathe(_prof(CAN_LID), n)
	k.paint(C_LID, 1.0, 0.3, ALU, 0, 0.2); k.at(HOLE); k.torus(HOLE_R + 0.0005, 0.00055, 22, 6); k.pop()
	k.paint(C_DARK, 0.0, 0.9, DARK); k.at(HOLE + Vector3(0.0, 0.00012, 0.0)); k.cyl(HOLE_R, HOLE_R, 0.0001, 22); k.pop()
	wick(k)
## the wick: braided cotton out of its hole, up and over toward the rim, its end frayed (extra: how far along it)
const WICK_PTS := [Vector3(0.0, LID_Y - 0.0030, -0.0135), Vector3(0.0, LID_Y + 0.0030, -0.0137), Vector3(0.0012, LID_Y + 0.0092, -0.0156),
	Vector3(0.0030, LID_Y + 0.0142, -0.0202), Vector3(0.0044, LID_Y + 0.0170, -0.0264), Vector3(0.0050, LID_Y + 0.0177, -0.0326)]
const WICK_R := 0.0021
static func wick_path() -> PackedVector3Array: return ArtKit.spline(WICK_PTS, 8)
static func wick(k: ArtKit, n := 12) -> void:
	var path := wick_path(); var m := path.size(); var L := 0.0; var acc := PackedFloat32Array([0.0])
	for i in range(1, m): L += path[i].distance_to(path[i - 1]); acc.push_back(L)
	var shape := PackedVector2Array()
	for j in n * 2: var a := TAU * j / (n * 2); shape.push_back(Vector2(cos(a), sin(a)) * (1.0 + 0.17 * cos(4.0 * a)))
	var sc: Array = []; var aval := PackedFloat32Array()
	for i in m: var u := acc[i] / L; sc.push_back(Vector2.ONE * WICK_R * (1.0 + 0.3 * smoothstep(0.88, 1.0, u))); aval.push_back(u)
	k.paint(C_WICK, 0.0, 0.95, WICK)
	k.sweep(path, shape, sc, Vector3.UP, true, true, true, L / 0.011 * TAU, aval)
	var tip := path[m - 1]; var d := (path[m - 1] - path[m - 2]).normalized(); var s := d.cross(Vector3.UP).normalized(); var u2 := s.cross(d)
	k.paint(C_WICK, 0.0, 0.95, WICK, 0, 1.0)
	for j in 7:   # (its frayed threads)
		var a := TAU * j / 7.0 + 0.4; var o := (s * cos(a) + u2 * sin(a))
		k.tube(PackedVector3Array([tip - d * 0.0012 + o * WICK_R * 0.6, tip + d * 0.0012 + o * WICK_R * 1.0, tip + d * (0.0028 + 0.0008 * sin(a * 3.0)) + o * WICK_R * 1.7]),
			[0.00042, 0.00036, 0.0002], 5, true)
## the lever: black plastic clipped over the rim at its right (+x), down its side; the eye on its top; the split ring
const LEVER := [[0.03335, -0.0360], [0.03335, 0.0429], [0.0329, 0.0450], [0.0322, 0.0475], [0.0310, 0.0505], [0.0300, 0.0530], [0.0292, 0.0555], [0.0288, 0.0575],
	[0.0294, 0.0590], [0.0296, 0.0603], [0.0292, 0.0613], [0.0284, 0.0617], [0.0276, 0.0614], [0.0271, 0.0605], [0.0269, 0.0594], [0.0262, 0.0594], [0.0261, 0.0612],
	[0.0267, 0.0625], [0.0281, 0.0633], [0.0300, 0.0633], [0.0314, 0.0625], [0.0321, 0.0611], [0.0322, 0.0591], [0.0317, 0.0573], [0.0321, 0.0552], [0.0331, 0.0525],
	[0.0343, 0.0495], [0.0352, 0.0468], [0.0358, 0.0445], [0.0361, 0.0420], [0.0361, -0.0330], [0.0358, -0.0350], [0.0351, -0.0362], [0.0342, -0.0366]]
const LEVER_W := 0.011
const EYE := Vector3(0.0290, 0.0652, 0.0)   # the eye on its top (its hole along z), and the ring through it
const RING_C := Vector3(0.0369, 0.0583, 0.0)
const RING_R := 0.0105
const RING_D := Vector3(0.75, -0.66, 0.0)   # (the way it hangs from the eye: the ring's plane holds this and z)
static func lever(k: ArtKit) -> void:
	var poly := PackedVector2Array()
	for q: Array in LEVER: poly.push_back(Vector2(float(q[0]), float(q[1])))
	k.paint(C_BLACK, 0.0, 0.36, BLACK)
	k.extrude(poly, LEVER_W, 0.0007, 2)
	k.at(EYE + Vector3(0.0, -0.0006, 0.0), Vector3(PI * 0.5, 0.0, 0.0)); k.torus(0.0023, 0.0008, 20, 8); k.pop()
	key_ring(k)
## ...the split ring: two turns of flat steel wire
static func key_ring(k: ArtKit) -> void:
	var d := RING_D.normalized(); var z := Vector3.BACK; var nn := d.cross(z).normalized()
	var path := PackedVector3Array(); var turns := 1.93; var m := 130
	for i in m + 1:
		var a := TAU * turns * i / m
		path.push_back(RING_C - (d * cos(a) + z * sin(a)) * RING_R + nn * (0.0011 * (a / TAU - turns * 0.5)))
	var shape := PackedVector2Array()
	for j in 10: var a := TAU * j / 10.0; shape.push_back(Vector2(cos(a) * 0.00085, sin(a) * 0.00048))
	k.paint(C_STEEL, 1.0, 0.16, STEEL)
	k.sweep(path, shape, Vector2.ONE, nn, true, true)

# ---------------- the eraser ----------------
## a board eraser (127 x 52 mm, along x): its oak block on top (y 0 up), its felt under it in three strips along it
const ER_L := 0.127
const ER_W := 0.052
const OAK_H := 0.016
const FELT_H := 0.014
const STRIP_W := 0.0145
const STRIP_Z := [-0.0163, 0.0, 0.0163]
static func _rbox(k: ArtKit, size: Vector3, c: Vector3, r: float, n := 4) -> void:
	k.at(c); k.extrude(ArtKit.rrect(size.x, size.y, r, n), size.z, r, n); k.pop()
static func eraser(k: ArtKit) -> void:
	k.paint(C_OAK, 0.0, 0.5, OAK, 0, 1.0); _rbox(k, Vector3(ER_L, OAK_H, ER_W), Vector3(0.0, OAK_H * 0.5, 0.0), 0.0028, 4)
	k.paint(C_FELT, 0.0, 0.98, FELT, 0, 1.0)
	for zc: float in STRIP_Z: _rbox(k, Vector3(ER_L - 0.006, FELT_H + 0.0006, STRIP_W), Vector3(0.0, -FELT_H * 0.5 + 0.0003, zc), 0.0013, 3)
	var rng := RandomNumberGenerator.new(); rng.seed = 6131
	k.paint(C_CHALK, 0.0, 0.95, PLAIN)
	for i in 7:   # (chalk crumbs caught in the felt: in the gaps between its strips, a few underneath)
		var zc: float = STRIP_Z[rng.randi() % 2]; var x := rng.randf_range(-0.055, 0.055); var r := rng.randf_range(0.0004, 0.0008)
		var p := Vector3(x, -FELT_H - r * 0.1, zc + rng.randf_range(-0.005, 0.005)) if i < 2 else Vector3(x, rng.randf_range(-0.013, -0.006), zc + STRIP_W * 0.5 + 0.0009)
		k.ball(p, Vector3(r * 1.3, r * 0.8, r), 7, 4)

# ---------------- your hand ----------------
## a finger from its knuckle: its joints, each bone turned in about `ax` (right-handed) by `bend`, or (none given) as far
## as it goes before it meets what is held (`gap`: a point's distance from it; the finger's radius r kept off it)
static func _bones(k0: Vector3, d0: Vector3, ax: Vector3, lens: Array, r: float, gap: Callable, most: Array, bend: Array = []) -> Array:
	var pts: Array = [k0]; var d := d0.normalized(); var p := k0; var axn := ax.normalized()
	for i in lens.size():
		var L: float = lens[i]; var a: float = float(bend[i]) if not bend.is_empty() else float(most[i])
		if bend.is_empty():
			var b := -0.25
			while b < float(most[i]):
				var e := d.rotated(axn, b)
				if float(gap.call(p + e * L)) <= r or float(gap.call(p + e * (L * 0.5))) <= r * 0.92: a = b; break
				b += 0.012
		d = d.rotated(axn, a); p += d * L; pts.push_back(p)
	return pts
## ...drawn (CapArt's: gloved to its middle, bare on to its nail): each bone's middle too, so it bends at its joints
static func _finger(k: ArtKit, joints: Array, r0: float, c: Vector3, edge := 0.44) -> void:
	var pts: Array = []; var rs: Array = []; var m := joints.size() - 1
	for i in joints.size():
		pts.push_back(joints[i]); rs.push_back(r0 * (1.0 - 0.2 * float(i) / m))
		if i < m: pts.push_back(((joints[i] as Vector3) + (joints[i + 1] as Vector3)) * 0.5); rs.push_back(r0 * (1.0 - 0.2 * (i + 0.5) / m))
	CapArt._finger(k, pts, rs, edge, c)
## the four fingers' bones (first to little: metres) and thicknesses
const LENS := [[0.040, 0.025, 0.020], [0.044, 0.028, 0.021], [0.041, 0.026, 0.020], [0.032, 0.020, 0.018]]
const FINGER_R := [0.0098, 0.0101, 0.0095, 0.0083]
const MOST := [1.75, 1.95, 1.45]   # (how far a joint bends, at most)

## round the can: your palm round its right side over the lever (you hold the lever down, as a grenade's), the back of
## your hand to the right, its heel toward you (+z); the four fingers round its far side, their tips back round its left;
## the thumb across its near side under its neck. Opened (as you let go): the fingers out straight, the thumb out
const SODA_ARC := 0.0472          # the palm's middle: this far from its axis (round from where the fingers start toward you)
const SODA_KNUCKLE := 44.0        # the knuckles: so far round from +x toward -z (degrees)
const SODA_Y := [0.0265, 0.0080, -0.0105, -0.0280]   # each finger's height
const SODA_W0 := Vector3(0.0290, -0.0130, 0.0560)   # your wrist
static func _round(deg: float, y: float, r: float) -> Vector3: var a := deg_to_rad(deg); return Vector3(cos(a) * r, y, -sin(a) * r)
static func _can_gap(p: Vector3) -> float: return Vector2(p.x, p.z).length() - CAN_R
static func soda_hand(k: ArtKit, open := false) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	var band: Array = []
	for q: Array in [[SODA_KNUCKLE, 0.0, 0.023, 0.078], [26.0, 0.0, 0.025, 0.084], [8.0, -0.001, 0.026, 0.087], [-10.0, -0.002, 0.026, 0.086], [-28.0, -0.004, 0.026, 0.082],
			[-44.0, -0.006, 0.025, 0.074], [-57.0, -0.009, 0.023, 0.062]]:
		var deg: float = q[0]; var r := SODA_ARC + maxf(0.0, -deg - 18.0) / 39.0 * 0.006
		band.push_back([_round(deg, q[1], r), q[2], q[3]])
	CapArt._band(k, band, Vector3.UP)
	var a0 := deg_to_rad(SODA_KNUCKLE)
	for f in 4:
		var y: float = SODA_Y[f]; var kn := _round(SODA_KNUCKLE - 1.5 + f * 1.5, y, SODA_ARC - 0.0015); var d0 := Vector3(-sin(a0), -0.04, -cos(a0))
		var bones := _bones(kn, d0, Vector3.UP, LENS[f], FINGER_R[f], _can_gap, MOST, [0.12, 0.10, 0.06] if open else [])
		_finger(k, bones, FINGER_R[f], Vector3(0.0, y, 0.0))
	var th: Array = [Vector3(0.0420, 0.0040, 0.0300), Vector3(0.0330, 0.0230, 0.0450), Vector3(0.0110, 0.0330, 0.0440), Vector3(-0.0100, 0.0310, 0.0400)]
	if open: th = [Vector3(0.0420, 0.0040, 0.0300), Vector3(0.0330, 0.0240, 0.0460), Vector3(0.0180, 0.0420, 0.0560), Vector3(0.0020, 0.0560, 0.0600)]
	_thumb(k, th, Vector3(0.0, 0.03, 0.0))
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE); k.ball(SODA_W0 + Vector3(-0.002, 0.004, -0.008), Vector3(0.0235, 0.0255, 0.0235), 18, 10)
## a thumb through its joints (from its root in the ball of your thumb to its tip)
static func _thumb(k: ArtKit, joints: Array, c: Vector3) -> void:
	var pts: Array = []; var rs: Array = []; var R := [0.0135, 0.0124, 0.0114, 0.0102]
	for i in joints.size():
		pts.push_back(joints[i]); rs.push_back(R[i])
		if i < joints.size() - 1: pts.push_back(((joints[i] as Vector3) + (joints[i + 1] as Vector3)) * 0.5); rs.push_back((float(R[i]) + float(R[i + 1])) * 0.5)
	CapArt._finger(k, pts, rs, 0.30, c)

## the snap pinched between the pads of your first finger and your thumb (the first finger curled round to it, the
## others curled into your palm), its tail up out of the pinch
const SNAP_W0 := Vector3(0.0170, -0.0240, 0.0480)
const SNAP_Y := [0.0255, 0.0070, -0.0110, -0.0285]
const PINCH := [0.62, 0.92, 0.48]   # the first finger's joints, bent round to the pinch
static func _fist_gap(p: Vector3) -> float: return Vector2(p.x + 0.002, p.z + 0.004).length() - 0.0075
static func _snap_fingers(open: bool) -> Array:
	var out: Array = []
	for f in 4:
		var y: float = SNAP_Y[f]; var kn := Vector3(0.0215, y, -0.0290 + f * 0.0012)
		var bend: Array = [0.25, 0.3, 0.15] if open else (PINCH if f == 0 else [])
		out.push_back(_bones(kn, Vector3(-0.08, -0.03, -1.0), Vector3.UP, LENS[f], FINGER_R[f], _fist_gap, MOST, bend))
	return out
## where the snap is held (its frame: its bulb's middle, its tail up its y): against the first finger's pad, the thumb's
## pad on its other side
static func snap_at() -> Transform3D:
	var ix: Array = _snap_fingers(false)[0]; var tip: Vector3 = ix[3]; var d := (tip - (ix[2] as Vector3)).normalized()
	var inward := Vector3.UP.cross(d).normalized()
	var p := tip - d * 0.0035 + inward * (float(FINGER_R[0]) * 0.8 + SNAP_R * 0.95) + Vector3(0.0, 0.0035, 0.0)
	var up := (Vector3.UP * 0.85 - d * 0.35 + inward * 0.2).normalized()
	var x := up.cross(inward).normalized(); return Transform3D(Basis(x, up, x.cross(up)), p)
static func snap_hand(k: ArtKit, open := false) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	CapArt._band(k, [[Vector3(0.0200, -0.001, -0.0280), 0.021, 0.078], [Vector3(0.0225, -0.001, -0.0140), 0.024, 0.085], [Vector3(0.0230, -0.002, 0.0030), 0.026, 0.088],
		[Vector3(0.0220, -0.003, 0.0190), 0.027, 0.087], [Vector3(0.0190, -0.005, 0.0330), 0.026, 0.082], [Vector3(0.0110, -0.006, 0.0420), 0.024, 0.068]], Vector3.UP)
	var fs := _snap_fingers(open)
	for f in 4: _finger(k, fs[f], FINGER_R[f], Vector3(0.0, SNAP_Y[f], 0.0) if f > 0 else Vector3(-0.030, SNAP_Y[0], -0.030))
	var sx := snap_at(); var sp := sx.origin; var ix: Array = fs[0]; var d := ((ix[3] as Vector3) - (ix[2] as Vector3)).normalized(); var inward := Vector3.UP.cross(d).normalized()
	var tp := sp + inward * (SNAP_R * 0.9 + 0.0095) - Vector3(0.0, 0.002, 0.0)   # (the thumb's tip, its pad on the snap)
	var th: Array = [Vector3(0.0210, 0.0000, 0.0290), Vector3(0.0120, 0.0150, 0.0270), tp + inward * 0.012 + Vector3(0.010, -0.004, 0.012), tp]
	if open: th = [Vector3(0.0210, 0.0000, 0.0290), Vector3(0.0120, 0.0170, 0.0300), Vector3(-0.0060, 0.0300, 0.0260), Vector3(-0.0230, 0.0400, 0.0160)]
	_thumb(k, th, tp - inward * 0.03)
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE); k.ball(SNAP_W0 + Vector3(0.0, 0.004, -0.006), Vector3(0.0235, 0.025, 0.0235), 18, 10)

## on the eraser: your palm on its block, the heel of your hand toward you (+z), the four fingers over its far edge and
## down its far side, their tips under its felt; the thumb on its near side
const CHALK_AT := 0.025   # (your hand toward its right end: more of it seen past your hand)
const CHALK_W0 := Vector3(-0.0010 + CHALK_AT, 0.0420, 0.0640)
const CHALK_X := [-0.0255, -0.0060, 0.0135, 0.0310]   # each finger along it (your thumb's side: -x)
static func _er_gap(p: Vector3) -> float:   # (across it: its outline seen from its end, rounded)
	var q := Vector2(absf(p.z) - ER_W * 0.5 + 0.003, absf(p.y - (OAK_H - FELT_H) * 0.5) - (OAK_H + FELT_H) * 0.5 + 0.003)
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - 0.003
static func chalk_hand(k: ArtKit, open := false) -> void:
	k.at(Vector3(CHALK_AT, 0.0, 0.0)); k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	CapArt._band(k, [[Vector3(0.0030, 0.0290, -0.0180), 0.022, 0.080], [Vector3(0.0030, 0.0295, -0.0040), 0.025, 0.086], [Vector3(0.0020, 0.0300, 0.0110), 0.026, 0.088],
		[Vector3(0.0010, 0.0315, 0.0260), 0.027, 0.086], [Vector3(0.0000, 0.0345, 0.0400), 0.026, 0.080], [Vector3(-0.0010, 0.0380, 0.0520), 0.024, 0.068]], Vector3.RIGHT)
	for f in 4:
		var x: float = CHALK_X[f]; var kn := Vector3(x, 0.0285, -0.0190 + absf(f - 1.3) * 0.0012)
		var bones := _bones(kn, Vector3(0.0, -0.12, -1.0), Vector3.LEFT, LENS[f], FINGER_R[f], _er_gap, MOST, [0.10, 0.08, 0.04] if open else [])
		_finger(k, bones, FINGER_R[f], Vector3(x, 0.0, 0.0))
	var th: Array = [Vector3(-0.0300, 0.0300, 0.0420), Vector3(-0.0390, 0.0200, 0.0480), Vector3(-0.0420, 0.0060, 0.0405), Vector3(-0.0370, -0.0045, 0.0375)]
	if open: th = [Vector3(-0.0300, 0.0300, 0.0420), Vector3(-0.0400, 0.0230, 0.0480), Vector3(-0.0560, 0.0200, 0.0380), Vector3(-0.0700, 0.0180, 0.0260)]
	_thumb(k, th, Vector3(-0.01, 0.0, 0.0))
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE); k.ball(CHALK_W0 - Vector3(CHALK_AT, 0.0, 0.0) + Vector3(0.0, -0.004, -0.008), Vector3(0.0255, 0.0235, 0.0235), 18, 10); k.pop()

# ---------------- in your hand ----------------
const W0 := {SNAP: SNAP_W0, SODA: SODA_W0, CHALK: CHALK_W0}
static func _hand(kind: String, open: bool) -> Callable:
	match kind:
		SNAP: return func(k: ArtKit) -> void: snap_hand(k, open)
		SODA: return func(k: ArtKit) -> void: soda_hand(k, open)
	return func(k: ArtKit) -> void: chalk_hand(k, open)
## the thing in your hand: its parts as nodes (pose shows your hand round it until you let go, then opened), your forearm
static func build(kind: String) -> Node3D:
	var g := Node3D.new(); g.name = kind; g.set_meta("kind", kind); var art := mat(true)
	var item := Node3D.new(); item.name = "item"; g.add_child(item)
	match kind:
		SNAP: BottleArt._mi(item, "th_snap", snap, art, "snap"); item.transform = snap_at()
		SODA:
			BottleArt._mi(item, "th_can_body", can_body, art, "body"); BottleArt._mi(item, "th_can_lid", can_lid, art, "lid")
			BottleArt._mi(item, "th_can_lever", lever, art, "lever")
		_: BottleArt._mi(item, "th_eraser", eraser, art, "eraser")
	BottleArt._mi(g, "th_%s_hold" % kind, _hand(kind, false), art, "hold")
	BottleArt._mi(g, "th_%s_open" % kind, _hand(kind, true), art, "open").visible = false
	BottleArt._mi(g, "rl_arm", RulerArt.forearm, art, "arm")
	pose(g, kind, 0.15)
	return g

# ---------------- the throw ----------------
## how long each throw takes (seconds), and when it leaves your hand (of that)
const T := {SNAP: 0.5, SODA: 1.0, CHALK: 0.6}
const REL := {SNAP: 0.5, SODA: 0.72, CHALK: 0.55}
const SWING := {SNAP: 0.38, SODA: 0.60, CHALK: 0.43}   # (when your arm starts forward, past your ear: its whoosh)
## each throw's keys: when (of T), where the thing is (metres from your eye; main scales x as the toys' for a narrow
## screen), the way its own y looks, the way its own z looks, where your elbow is (your forearm goes toward it). Each comes up from under the view at your right, is held
## before you, drawn back past your right ear (out of sight) and thrown forward, leaving your hand before you, your hand
## going on down to your left. The can is shaken first (SHAKE)
const KEYS := {
	SNAP: [[0.00, Vector3(0.28, -0.50, -0.30), Vector3(0.20, 0.90, 0.40), Vector3(-0.10, -0.40, 0.91), Vector3(0.36, -0.62, 0.02)],
		[0.18, Vector3(0.15, -0.13, -0.31), Vector3(0.10, 0.92, 0.38), Vector3(-0.15, -0.36, 0.92), Vector3(0.30, -0.46, 0.02)],
		[0.38, Vector3(0.24, 0.03, -0.20), Vector3(0.25, 0.40, 0.88), Vector3(0.00, -0.91, 0.42), Vector3(0.36, -0.08, 0.06)],
		[0.50, Vector3(0.10, -0.04, -0.50), Vector3(0.05, 0.55, -0.83), Vector3(0.00, 0.83, 0.55), Vector3(0.22, -0.24, -0.16)],
		[0.66, Vector3(0.02, -0.22, -0.46), Vector3(-0.20, 0.10, -0.97), Vector3(0.00, 0.99, 0.10), Vector3(0.12, -0.44, -0.08)],
		[1.00, Vector3(-0.06, -0.60, -0.32), Vector3(-0.30, -0.20, -0.93), Vector3(0.00, 0.98, -0.21), Vector3(0.05, -0.72, 0.0)]],
	SODA: [[0.00, Vector3(0.30, -0.52, -0.30), Vector3(0.20, 0.90, 0.40), Vector3(-0.10, -0.40, 0.91), Vector3(0.36, -0.64, 0.02)],
		[0.12, Vector3(0.155, -0.135, -0.32), Vector3(0.08, 0.92, 0.38), Vector3(-0.12, -0.37, 0.92), Vector3(0.31, -0.47, 0.02)],
		[0.46, Vector3(0.155, -0.135, -0.32), Vector3(0.08, 0.92, 0.38), Vector3(-0.12, -0.37, 0.92), Vector3(0.31, -0.47, 0.02)],
		[0.60, Vector3(0.27, 0.03, -0.17), Vector3(0.25, 0.45, 0.86), Vector3(-0.05, -0.88, 0.47), Vector3(0.38, -0.08, 0.06)],
		[0.72, Vector3(0.12, -0.01, -0.52), Vector3(0.05, 0.55, -0.83), Vector3(0.00, 0.83, 0.55), Vector3(0.24, -0.24, -0.16)],
		[0.84, Vector3(0.00, -0.22, -0.48), Vector3(-0.20, 0.20, -0.96), Vector3(0.00, 0.98, 0.20), Vector3(0.12, -0.44, -0.08)],
		[1.00, Vector3(-0.10, -0.62, -0.30), Vector3(-0.30, -0.10, -0.95), Vector3(0.00, 1.00, -0.10), Vector3(0.04, -0.74, 0.0)]],
	CHALK: [[0.00, Vector3(0.30, -0.50, -0.30), Vector3(0.10, 0.80, 0.60), Vector3(0.00, -0.60, 0.80), Vector3(0.36, -0.62, 0.02)],
		[0.20, Vector3(0.16, -0.14, -0.33), Vector3(0.05, 0.82, 0.57), Vector3(0.00, -0.57, 0.82), Vector3(0.30, -0.46, 0.02)],
		[0.43, Vector3(0.24, 0.03, -0.20), Vector3(0.20, 0.30, 0.93), Vector3(0.00, -0.95, 0.31), Vector3(0.37, -0.08, 0.06)],
		[0.55, Vector3(0.10, -0.03, -0.50), Vector3(0.00, 0.70, -0.71), Vector3(0.00, 0.71, 0.70), Vector3(0.23, -0.24, -0.16)],
		[0.75, Vector3(0.00, -0.22, -0.46), Vector3(-0.15, 0.20, -0.97), Vector3(0.00, 0.98, 0.20), Vector3(0.12, -0.44, -0.08)],
		[1.00, Vector3(-0.10, -0.60, -0.30), Vector3(-0.30, -0.10, -0.95), Vector3(0.00, 1.00, -0.10), Vector3(0.04, -0.72, 0.0)]]}
const SHAKE := Vector4(0.13, 0.45, 9.0, 0.022)   # the can shaken: from, to (of T), how often (a second), how far (metres, up and down it)
static func _key(kind: String, u: float, col: int) -> Vector3:
	var K: Array = KEYS[kind]; var n := K.size(); var t := clampf(u, 0.0, 1.0); var i := 0
	while i < n - 2 and t > float(K[i + 1][0]): i += 1
	var t0: float = K[i][0]; var t1: float = K[i + 1][0]; var a: Vector3 = K[i][col]; var b: Vector3 = K[i + 1][col]
	var pa: Vector3; var pt: float; var pb: Vector3; var qt: float
	if i > 0: pa = K[i - 1][col]; pt = float(K[i - 1][0]) - t0
	else: pa = a - (b - a); pt = -(t1 - t0)
	if i + 2 < n: pb = K[i + 2][col]; qt = float(K[i + 2][0]) - t0
	else: pb = b + (b - a); qt = 2.0 * (t1 - t0)
	return a.cubic_interpolate_in_time(b, pa, pb, (t - t0) / (t1 - t0), t1 - t0, pt, qt)
## the thing's turn at u (of T)
static func basis_at(kind: String, u: float) -> Basis:
	var y := _key(kind, u, 2).normalized(); var z := _key(kind, u, 3); z = (z - y * z.dot(y)).normalized(); return Basis(y.cross(z), y, z)
## how far the can is shaken along its own up at u (metres)
static func shake(kind: String, u: float) -> float:
	if kind != SODA or u <= SHAKE.x or u >= SHAKE.y: return 0.0
	var s := (u - SHAKE.x) * float(T[SODA]); var env := sin(PI * (u - SHAKE.x) / (SHAKE.y - SHAKE.x))
	return sin(TAU * SHAKE.z * s) * SHAKE.w * minf(1.0, env * 2.5)
## [where it is (the thing's own frame: as main sets the view's), its turn (Euler)]
static func swing(kind: String, u: float) -> Array:
	var b := basis_at(kind, u); return [_key(kind, u, 1) + b.y * shake(kind, u), b.get_euler()]
## your hand round it until it leaves your hand (then opened), your forearm turned toward your elbow from your wrist
static func pose(g: Node3D, kind: String, u: float, x_scale := 1.0) -> void:
	var gone := u >= float(REL[kind])
	(g.get_node("item") as Node3D).visible = not gone; (g.get_node("hold") as Node3D).visible = not gone; (g.get_node("open") as Node3D).visible = gone
	var b := basis_at(kind, u); var p := _key(kind, u, 1) + b.y * shake(kind, u); p.x *= x_scale
	var w0: Vector3 = W0[kind]; var wv := p + b * w0; var el := _key(kind, u, 4); el.x *= x_scale; var d := b.inverse() * (el - wv).normalized()
	var up := Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.UP
	(g.get_node("arm") as Node3D).transform = Transform3D(Basis.looking_at(d, up), w0)
## where the thing is as it leaves your hand (in the view's frame: its middle), and its turn
static func release_xf(kind: String) -> Transform3D:
	var u := float(REL[kind]) - 0.0001; var b := basis_at(kind, u); var p := _key(kind, u, 1)
	var item := snap_at() if kind == SNAP else Transform3D.IDENTITY
	return Transform3D(b, p) * item
