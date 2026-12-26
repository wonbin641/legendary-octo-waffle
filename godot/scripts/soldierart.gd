class_name SoldierArt
extends RefCounted
## The final chapter's two airmen who work the Singung together (1.110.0, the owner's: "옆에서 2인1조로 운용하는 군인들도 만들어.",
## with five pictures to go by): the gunner on its seat, both hands on the grips and an eye at the sight, and his mate standing
## by him, a hand on his shoulder and the radio at his mouth, who takes up his binoculars to look for himself. Both wear a white
## mask, as in the pictures (the owner's: "씌워"). The faces are nobody's (tools/singung makes the two meshes and their pictures in art/singung out of MakeHuman's free bodies).
## One skinned mesh a man, 43 bones posed here and given to the shader in a uniform (no Skeleton3D): how each bone lies in every
## pose was worked out beforehand (the mesh's "moves": hands on the grips, the eye at the eyepiece, feet on the ground) and is
## only looked up here; breathing, blinking, a word into the radio, a glance are laid over it. The cloth's folds are real shape;
## its weave and camouflage repeat over it by where the cloth lies flat, so that they stay sharp close by.
## Their frame is the launcher's (SingungArt): +z where it looks at rest, +x to its left, y up, the ground at 0.

const DIR := "res://art/singung/"
const NB := 43
# ---- what each piece is made of: colour (linear), roughness, metal, how deep its grain, how much down lies on it, what kind ----
const CLOTH := 0.0; const CAMO := 1.0; const HARD := 2.0; const LEATHER := 3.0; const SKIN := 4.0; const EYE := 5.0; const HAIR := 6.0; const LCD := 7.0
const MATS := {
	"camo": [[1.0, 1.0, 1.0], 0.90, 0.0, 1.0, 0.55, CAMO], "webcamo": [[0.92, 0.95, 0.90], 0.86, 0.0, 0.8, 0.4, CAMO], "web": [[0.062, 0.070, 0.036], 0.82, 0.0, 1.0, 0.5, CLOTH],
	"strap": [[0.072, 0.080, 0.038], 0.80, 0.0, 0.8, 0.4, CLOTH], "mesh": [[0.045, 0.050, 0.036], 0.92, 0.0, 1.0, 0.5, CLOTH], "shirt": [[0.026, 0.028, 0.024], 0.92, 0.0, 1.0, 0.5, CLOTH],
	"lining": [[0.018, 0.020, 0.016], 0.95, 0.0, 0.8, 0.4, CLOTH], "zip": [[0.018, 0.018, 0.018], 0.80, 0.0, 0.8, 0.3, CLOTH], "red": [[0.34, 0.022, 0.016], 0.74, 0.0, 0.6, 0.4, CLOTH],
	"leather": [[0.0125, 0.0120, 0.0120], 0.40, 0.0, 1.0, 0.0, LEATHER], "sole": [[0.0135, 0.0130, 0.0125], 0.80, 0.0, 0.8, 0.0, LEATHER], "lace": [[0.012, 0.012, 0.012], 0.80, 0.0, 0.3, 0.3, CLOTH],
	"rubber": [[0.0120, 0.0120, 0.0125], 0.55, 0.0, 0.4, 0.0, HARD], "glove": [[0.0150, 0.0150, 0.0155], 0.72, 0.0, 0.8, 0.35, CLOTH], "glove2": [[0.33, 0.34, 0.35], 0.80, 0.0, 0.8, 0.5, CLOTH],
	"plastic": [[0.0165, 0.0170, 0.0145], 0.46, 0.0, 0.3, 0.0, HARD], "black": [[0.0120, 0.0120, 0.0125], 0.42, 0.0, 0.3, 0.0, HARD], "steel_dark": [[0.060, 0.058, 0.054], 0.38, 0.85, 0.2, 0.0, HARD],
	"steel": [[0.42, 0.41, 0.39], 0.28, 1.0, 0.1, 0.0, HARD], "brass": [[0.46, 0.31, 0.115], 0.30, 1.0, 0.1, 0.0, HARD], "snap": [[0.050, 0.052, 0.038], 0.36, 0.5, 0.1, 0.0, HARD],
	"blue": [[0.018, 0.085, 0.40], 0.45, 0.0, 0.0, 0.0, HARD], "white": [[0.60, 0.60, 0.56], 0.55, 0.0, 0.0, 0.0, HARD], "olive": [[0.100, 0.115, 0.055], 0.56, 0.0, 0.5, 0.0, HARD],
	"lcd": [[0.16, 0.19, 0.15], 0.20, 0.0, 0.0, 0.0, LCD], "lens": [[0.006, 0.009, 0.018], 0.05, 0.0, 0.0, 0.0, HARD], "glass": [[0.02, 0.02, 0.02], 0.05, 0.0, 0.0, 0.0, HARD],
	"frame": [[0.020, 0.018, 0.022], 0.24, 0.0, 0.0, 0.0, HARD], "lash": [[0.010, 0.008, 0.007], 0.6, 0.0, 0.0, 0.0, HAIR], "skin": [[0.84, 0.81, 0.77], 0.50, 0.0, 1.0, 0.0, SKIN], "eye": [[1.0, 1.0, 1.0], 0.07, 0.0, 0.0, 0.0, EYE],
	"mask": [[0.70, 0.71, 0.72], 0.88, 0.0, 0.6, 0.35, CLOTH]}

static var _shaders := {}
static func mesh(who: String) -> ArrayMesh: return Gfx.shape(DIR + who + ".res")
static func shade_mesh(who: String) -> ArrayMesh: return load(DIR + who + "_shade.res")

## the bones, four to a point, and (the mate's) how the cloth lies when he has his binoculars up (TWO)
const BONES_GLSL := """
uniform vec4 bones[129];       // each bone's move from where it lies at rest, three rows of a matrix each
uniform float two = 0.0;       // how far into his second pose: its folds, his fingers
uniform float hung = 0.0;      // and the strap of his binoculars, on its way with them
uniform int strap = -1;
void posed(inout vec3 p, inout vec3 n, ivec4 b, vec4 w) {
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	vec4 v = vec4(p, 1.0); p = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); n = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
}
"""
const BODY := """
shader_type spatial;
render_mode cull_disabled;
stencil_mode write, compare_always, %d;
uniform vec4 mat_a[32];        // colour, roughness
uniform vec4 mat_b[32];        // metal, grain, down, kind
uniform sampler2D mask_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // the cloth's: the shade in its folds, how light it is (0.5 as it is), the dust on it
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;    // the skin's colours, and its shade
uniform sampler2D camo_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cloth_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // small creases: how they lean (r, g); its threads (b)
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // the Vulcan's grain
uniform vec2 tile = vec2(3.6, 7.2);                                               // (how often the camouflage and the threads go into his picture)
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);   // what stands round him, for what shines (around)
uniform vec3 dust_col = vec3(0.235, 0.190, 0.130); uniform float dust = 0.55; uniform float wet = 0.0; uniform float lamps = 0.0;
uniform float eased = 0.0;     // how much of the shade in his folds is left to the game's occlusion (the web's)
uniform vec3 tint = vec3(1.0); uniform float flash = 0.0;   // (a hit's warm glow)
varying vec3 rp; varying vec3 rn; varying flat int mt; varying float occ; varying vec3 f0; varying float flesh; varying float down;
%s
%s
vec3 lin(vec3 s) { return s * (s * (s * 0.305306011 + 0.682171111) + 0.012522878); }
void vertex() {
	int code = int(CUSTOM0.x + 0.5); mt = code >> 6; ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; b.x = (code & 63) * 3;
#ifdef TWO
	float w2 = mt == strap ? hung : two; VERTEX += CUSTOM2.xyz * w2; NORMAL = normalize(mix(NORMAL, CUSTOM3.xyz, w2) + NORMAL * 0.01);
#endif
	rp = VERTEX; rn = NORMAL; posed(VERTEX, NORMAL, b, CUSTOM1);
}
void fragment() {
	vec4 A = mat_a[mt]; vec4 B = mat_b[mt]; int kind = int(B.w + 0.5); vec3 base = A.rgb; float rough = A.a; float metal = B.x; float spec = 0.5; vec3 emis = vec3(0.0);
	vec2 ux = dFdx(UV); vec2 uy = dFdy(UV); bool pic = UV.x >= 0.0; vec3 k = COLOR.rgb; vec3 px = dFdx(VERTEX); vec3 py = dFdy(VERTEX); vec3 N = normalize(NORMAL); vec2 s = vec2(0.0); if (mt == strap && dot(N, VIEW) < 0.0) N = -N;   // (a strap between two bones far apart can lie inside out)
	flesh = 0.0; down = B.z;
	if (kind == 4 || kind == 5) {
		vec4 q = textureGrad(skin_tex, UV, ux, uy); base *= lin(q.rgb); k = vec3(q.a, 0.5, 0.0); if (!FRONT_FACING) { base = vec3(0.030, 0.008, 0.007); k.r *= 0.4; }   // (inside his mouth)
		if (kind == 4) {   // skin: its pores, a shine on the nose and the brow
			vec4 g = textureGrad(grain_tex, UV * 9.0, ux * 9.0, uy * 9.0); s = (g.rg * 2.0 - 1.0) * 0.30; flesh = 1.0; spec = 0.42;
			rough = 0.56 - 0.10 * smoothstep(0.35, 0.65, g.a) + 0.10 * (0.5 - q.g); base *= tint;
		} else { spec = 0.55; }   // (the eyes, wet)
	} else {
		if (pic) {
			k = textureGrad(mask_tex, UV, ux, uy).rgb;
			if (kind == 3) { vec4 g = textureGrad(grain_tex, UV * 11.0, ux * 11.0, uy * 11.0); s = (g.rg * 2.0 - 1.0) * 0.34 * B.y; rough += (g.a - 0.5) * 0.16; base *= 0.80 + 0.40 * g.a; }
			else if (kind != 2) {
				vec2 t = UV * tile.y; vec4 c = textureGrad(cloth_tex, t, ux * tile.y, uy * tile.y); vec4 f = textureGrad(cloth_tex, t.yx * 3.0 + 0.31, ux.yx * tile.y * 3.0, uy.yx * tile.y * 3.0);
				s = (c.rg - 0.5) * 1.1 * B.y;
				if (kind == 1) base *= lin(textureGrad(camo_tex, UV * tile.x, ux * tile.x, uy * tile.x).rgb);
				base *= 0.62 + 0.38 * (c.b + f.b);
			}
		} else {   // (small things, by where they are at rest)
			vec3 a3 = abs(rn); vec2 g2 = a3.x > max(a3.y, a3.z) ? rp.zy : (a3.y > a3.z ? rp.xz : rp.xy); vec4 g = textureLod(grain_tex, g2 * 9.0, 1.5); base *= 0.86 + 0.28 * g.a * B.y + 0.10 * COLOR.a; rough += (g.a - 0.5) * 0.12 * B.y;
			if (kind == 1) base *= lin(textureLod(camo_tex, g2 / 0.6144, 1.0).rgb);
		}
		float up = k.g * 2.0 - 1.0; base *= exp2(up * 1.25);                                      // worn light on its folds, dark down in them and along its seams
		base = mix(base, vec3(dot(base, vec3(0.30, 0.55, 0.15))), clamp(up, 0.0, 1.0) * 0.35);
		if (kind == 3) rough += 0.25 * clamp(up, 0.0, 1.0);
		float d = clamp(k.b * dust * 1.5, 0.0, 0.85); base = mix(base, dust_col, d); rough = mix(rough, 0.95, d); metal *= 1.0 - d;
		if (kind == 7) emis += base * lamps * 2.0;
	}
	if (wet > 0.0) { base *= 1.0 - 0.45 * wet * (1.0 - metal) * (1.0 - flesh * 0.6); rough = mix(rough, 0.22, wet * 0.5); }
	float shade = pow(clamp(k.r, 0.0, 1.0), 1.0 - eased); rough = clamp(rough, 0.05, 1.0);

	// the creases and pores, laid along the picture's own two ways as they lie on him here
	vec3 r1 = cross(py, N); vec3 r2 = cross(N, px); vec3 T = r1 * ux.x + r2 * uy.x; vec3 U = r1 * ux.y + r2 * uy.y; float big = max(dot(T, T), dot(U, U));
	if (big > 0.0) N = normalize(N - (T * s.x + U * s.y) * (inversesqrt(big) * sign(dot(px, r1))));
	NORMAL = N;

	// the sky and the ground in what shines (as the Vulcan's)
	vec3 wn = (INV_VIEW_MATRIX * vec4(N, 0.0)).xyz; vec3 wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; float nv = clamp(dot(N, VIEW), 0.0, 1.0);
	vec3 r = reflect(-wv, wn); float soft = 0.03 + 0.62 * rough; vec3 sky = mix(horizon, zenith, pow(smoothstep(-0.05, 1.0, r.y), 0.62)); vec3 rad = mix(ground, sky, smoothstep(-soft, soft, r.y));
	f0 = mix(vec3(0.16 * spec * spec), base, metal); occ = shade;
	vec4 q4 = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04); float a4 = min(q4.x * q4.x, exp2(-9.28 * nv)) * q4.x + q4.y; vec2 ab = vec2(-1.04, 1.04) * a4 + q4.zw;
	float so = clamp(pow(nv + shade, exp2(-16.0 * rough - 1.0)) - 1.0 + shade, 0.0, 1.0);
	emis += rad * (f0 * ab.x + ab.y * clamp(50.0 * f0.g, 0.0, 1.0)) * so * (down > 0.0 ? 0.45 : 1.0) + vec3(0.6, 0.35, 0.2) * flash;
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; AO = shade; AO_LIGHT_AFFECT = 0.0; EMISSION = albedo_of(emis);
}
void light() {
	float raw = dot(NORMAL, LIGHT); float nl = clamp(raw, 0.0, 1.0); bool lamp = SPECULAR_AMOUNT >= 0.001; float o = lamp ? mix(1.0, occ, 0.35) : occ; vec3 d = vec3(nl);
	if (lamp && flesh > 0.0) { vec3 w = vec3(0.34, 0.12, 0.07); d = clamp((raw + w) / ((1.0 + w) * (1.0 + w)), 0.0, 1.0); o = mix(1.0, occ, 0.22); }   // (light goes a little way through skin, the red farthest)
	DIFFUSE_LIGHT += d * ATTENUATION * LIGHT_COLOR * o / PI;
	if (lamp && nl > 0.0) {
		float nv = max(abs(dot(NORMAL, VIEW)), 1e-3);
		if (down > 0.0) DIFFUSE_LIGHT += pow(1.0 - nv, 3.0) * nl * down * 0.55 * ATTENUATION * LIGHT_COLOR * o / PI;   // (the down on cloth, bright where it is seen aslant)
		vec3 h = normalize(VIEW + LIGHT); float nh = clamp(dot(NORMAL, h), 0.0, 1.0); float lh = clamp(dot(LIGHT, h), 0.0, 1.0);
		float a = max(ROUGHNESS * ROUGHNESS, 0.0025); float g = (nh * a * a - nh) * nh + 1.0; vec3 F = f0 + (clamp(50.0 * f0.g, 0.0, 1.0) - f0) * pow(1.0 - lh, 5.0);
		SPECULAR_LIGHT += F * (nl * (a * a / (PI * g * g)) * (0.5 / max(mix(2.0 * nl * nv, nl + nv, a), 1e-4))) * ATTENUATION * LIGHT_COLOR * SPECULAR_AMOUNT * o * (down > 0.0 ? 0.5 : 1.0);
	}
}
"""
const SHADE := """
shader_type spatial;
render_mode cull_disabled, unshaded;
%s
void vertex() {
	vec3 n = vec3(0.0, 1.0, 0.0);
#ifdef TWO
	VERTEX += CUSTOM2.xyz * two;
#endif
	posed(VERTEX, n, ivec4(CUSTOM0 + 0.5) * 3, CUSTOM1);
}
void fragment() { ALBEDO = vec3(0.0); }
"""
## the gunner's glasses: the sky caught in them, and what lies behind a little dimmed
const GLASS := """
shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);
%s
%s
void vertex() { posed(VERTEX, NORMAL, ivec4(CUSTOM0 + 0.5) * 3, CUSTOM1); }
void fragment() {
	vec3 N = normalize(NORMAL); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, N), 0.0)).xyz; float nv = clamp(dot(N, VIEW), 0.0, 1.0); float f = 0.045 + 0.90 * pow(1.0 - nv, 5.0);
	vec3 rad = mix(ground, mix(horizon, zenith, smoothstep(0.0, 1.0, r.y)), smoothstep(-0.06, 0.06, r.y)); float a = f + 0.05;
	ALBEDO = albedo_of(rad * f / a); ALPHA = a;
}
"""

static func _shader(what: String, two: bool) -> Shader:
	var key := what + ("2" if two else "")
	if not _shaders.has(key):
		var bones := ("#define TWO\n" if two else "") + BONES_GLSL; var s := Shader.new()
		match what:
			# (on the computer his pixels are marked as the gun in hand's are, and the game's occlusion leaves them be: his folds are shaded in his
			# picture. On the web, as every man there: he takes no shadow out of the shadow picture; his own shade is eased instead)
			"body": s.code = BODY % [MoonShadow.HAND if Gfx.fplus else MoonShadow.UNSHADOWED, Gfx.ALBEDO_GLSL, bones]
			"shade": s.code = SHADE % bones
			"glass": s.code = GLASS % [Gfx.ALBEDO_GLSL, bones]
		_shaders[key] = s
	return _shaders[key]

## one of the two ("gunner", "helper") under parent
static func make(parent: Node3D, who: String) -> Rig:
	var r := Rig.new(); r.who = who; var m := mesh(who); var two := m.surface_get_format(0) & Mesh.ARRAY_FORMAT_CUSTOM2 != 0; var box := AABB(Vector3(-1.2, -0.1, -1.6), Vector3(2.6, 2.3, 2.8))
	r.mi = MeshInstance3D.new(); r.mi.name = who.capitalize(); r.mi.mesh = m; r.mi.custom_aabb = box; r.mat = ShaderMaterial.new(); r.mat.shader = _shader("body", two)
	var a := PackedVector4Array(); var b := PackedVector4Array()
	for n: String in m.get_meta("mats"): var q: Array = MATS[n]; var c: Array = q[0]; a.push_back(Vector4(c[0], c[1], c[2], q[1])); b.push_back(Vector4(q[2], q[3], q[4], q[5]))
	while a.size() < 32: a.push_back(Vector4.ZERO); b.push_back(Vector4.ZERO)
	r.mat.set_shader_parameter("mat_a", a); r.mat.set_shader_parameter("mat_b", b); var t: PackedFloat32Array = m.get_meta("tile"); r.mat.set_shader_parameter("tile", Vector2(t[0], t[1])); r.mat.set_shader_parameter("strap", (m.get_meta("mats") as PackedStringArray).find("strap"))
	for k: String in ["mask", "skin"]: r.mat.set_shader_parameter(k + "_tex", Gfx.pic(DIR + "%s_%s.webp" % [who, k]))
	for k: String in ["camo", "cloth"]: r.mat.set_shader_parameter(k + "_tex", load(DIR + "%s.webp" % k))
	r.mat.set_shader_parameter("grain_tex", load(VulcanArt.DIR + "vulcan_grain.webp")); if not Gfx.fplus: r.mat.set_shader_parameter("eased", 0.45)
	r.mi.set_surface_override_material(0, r.mat); parent.add_child(r.mi); r.mats = [r.mat]
	if m.get_surface_count() > 1: r.glass = ShaderMaterial.new(); r.glass.shader = _shader("glass", false); r.mi.set_surface_override_material(1, r.glass); r.mats.push_back(r.glass)
	# his shadow from the light mesh, posed by the same bones (as the Vulcan's)
	r.stand = MeshInstance3D.new(); r.stand.name = who.capitalize() + "Shade"; r.stand.mesh = shade_mesh(who); r.stand.custom_aabb = box; r.smat = ShaderMaterial.new(); r.smat.shader = _shader("shade", two); r.stand.material_override = r.smat; parent.add_child(r.stand); r.mats.push_back(r.smat)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.stand.layers = 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)
	r.setup(m); return r

class Rig:
	var who := ""; var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D; var smat: ShaderMaterial; var glass: ShaderMaterial = null; var mats: Array[ShaderMaterial] = []
	var rows := PackedVector4Array()          # where every bone has gone from where it lies at rest (three rows of a matrix each), in the frame that turns with the launcher
	var bone := {}; var joint := PackedVector3Array(); var tab := {}      # the bones by name, where each turns, and the poses worked out beforehand (tools/singung/moves.py), P3 rows each
	var limbs: Array[PackedInt32Array] = []   # his arms and then his legs, the left first: two bones above the elbow or knee, two below it, and the hand or foot
	const P3 := NB * 3
	const CLIP := 2.125                       # the mate's radio put away and his binoculars up (s)
	const FACE := -9.17                       # which way he faces as he stands there (degrees)
	# ---- what he is about: the launcher's rig sets these ----
	var looks := 0.0       # the gunner: his eye at the sight (0) or over it (1)
	var takes := 0.0       # the mate: the radio at his mouth (0) .. his binoculars at his eyes (CLIP, s)
	var yaw := 0.0; var pitch := 8.0          # and where he looks, from the way he faces (degrees)
	var says := 0.0        # for how long he goes on talking (s)
	var jolt := 0.0        # ducked, as the round goes (0 .. 1)
	var calm := 0.0        # his breath held
	var push := Vector3.ZERO                  # the gunner: how far his shoulder has gone from where the poses have it (his breath, a start); the mate: his hand on it goes along
	var age := 0.0; var _blink := 1.5; var _shut := 0.0; var _eye := Vector2.ZERO; var _dart := 0.0; var _dip := 0.0; var feet: Feet; var boots := PackedVector4Array([Vector4.ZERO, Vector4.ZERO])     # (boots: where each is on the ground: x, z, which way it points, how far off it)

	func setup(m: Mesh) -> void:
		rows.resize(P3); var b: PackedFloat32Array = m.get_meta("bind"); joint = m.get_meta("joint"); tab = m.get_meta("moves"); var n: PackedStringArray = m.get_meta("bones")
		for i in n.size(): bone[n[i]] = i
		for q: Array in [["upperarm", "lowerarm", "wrist"], ["upperleg", "lowerleg", "foot"]]: for e: String in [".L", ".R"]: limbs.push_back(PackedInt32Array([bone[q[0] + "01" + e], bone[q[0] + "02" + e], bone[q[1] + "01" + e], bone[q[1] + "02" + e], bone[q[2] + e]]))
		for i in P3: rows[i] = Vector4(b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3])
		feet = Feet.new(); feet.setup(who); tell()

	func tell() -> void:
		for m: ShaderMaterial in mats: m.set_shader_parameter("bones", rows)

	## what stands round him, for what shines on him: the sky at the horizon and overhead, the ground
	func around(horizon: Color, zenith: Color, ground: Color) -> void:
		for m: ShaderMaterial in [mat, glass]:
			if m != null: m.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b)); m.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b)); m.set_shader_parameter("ground", Vector3(ground.r, ground.g, ground.b))

	func at(b: int) -> Transform3D:
		var x := rows[b * 3]; var y := rows[b * 3 + 1]; var z := rows[b * 3 + 2]; return Transform3D(Vector3(x.x, y.x, z.x), Vector3(x.y, y.y, z.y), Vector3(x.z, y.z, z.z), Vector3(x.w, y.w, z.w))
	func put(b: int, t: Transform3D) -> void:
		var s := t.basis; var o := t.origin; rows[b * 3] = Vector4(s.x.x, s.y.x, s.z.x, o.x); rows[b * 3 + 1] = Vector4(s.x.y, s.y.y, s.z.y, o.y); rows[b * 3 + 2] = Vector4(s.x.z, s.y.z, s.z.z, o.z)
	## where a bone's joint is now, in the world
	func place(n: String) -> Vector3: var b: int = bone[n]; return mi.global_transform * (at(b) * joint[b])

	# ---- the poses: one between two of a table, and what of another is laid over it ----
	func _lay(t: PackedVector4Array, i: int, f: float) -> void:
		var a := i * P3; var b := a + P3 if f > 0.0 else a
		for k in P3: rows[k] = t[a + k].lerp(t[b + k], f)
	## + w of (t between i and i + 1, less u's pose o)
	func _over(t: PackedVector4Array, i: int, f: float, u: PackedVector4Array, o: int, w: float) -> void:
		if w < 0.002: return
		var a := i * P3; var b := a + P3 if f > 0.0 else a; var c := o * P3
		for k in P3: rows[k] += (t[a + k].lerp(t[b + k], f) - u[c + k]) * w
	## + w of (t's pose where he looks, out of a grid of them, less u's pose o)
	func _where(t: PackedVector4Array, xs: PackedFloat32Array, ys: PackedFloat32Array, u: PackedVector4Array, o: int, w: float) -> void:
		if w < 0.002: return
		var i := _find(xs, yaw); var j := _find(ys, pitch); var f := i - floorf(i); var g := j - floorf(j); var n := xs.size(); var a := (int(j) * n + int(i)) * P3; var dx := P3 if f > 0.0 else 0; var dy := n * P3 if g > 0.0 else 0; var c := o * P3
		for k in P3: rows[k] += (t[a + k].lerp(t[a + dx + k], f).lerp(t[a + dy + k].lerp(t[a + dx + dy + k], f), g) - u[c + k]) * w
	static func _find(xs: PackedFloat32Array, x: float) -> float: return clampf((x - xs[0]) / (xs[1] - xs[0]), 0.0, xs.size() - 1.0)

	## he goes on: the launcher's angles (degrees), how fast it turns
	func work(dt: float, turn: float, rate: float, elev: float) -> void:
		age += dt; mi.rotation.y = deg_to_rad(turn); stand.rotation.y = mi.rotation.y; var e: PackedFloat32Array = tab.elevs; var x := _find(e, elev); var i := int(x); var f := x - i; var air := _breath()
		if who == "gunner":
			_lay(tab.aim, i, f); var was := _shoulder(); _over(tab.breath, i, f, tab.aim, i, air * (1.0 - 0.7 * calm)); _over(tab.up, i, f, tab.aim, i, smoothstep(0.0, 1.0, looks)); _over(tab.flinch, 1, 0.0, tab.flinch, 0, jolt); push = _shoulder() - was
		else:
			var step: float = tab.step[0]; var clip: PackedVector4Array = tab.clip; var last := clip.size() / P3 - 1; var c := clampf(takes / step, 0.0, last); var r := 1.0 - smoothstep(0.0, 0.35, takes); var l := smoothstep(CLIP - 0.5, CLIP, takes); var home := _find(e, 22.0)
			_lay(clip, int(c), c - floorf(c)); _where(tab.glance, tab.yaws, tab.pitches, clip, 0, r); _over(tab.radio, i, f, tab.radio, int(home), r * (1.0 - home + floorf(home))); _over(tab.radio, i, f, tab.radio, int(home) + 1, r * (home - floorf(home))); _over(tab.breath, 1, 0.0, tab.breath, 0, air * r)
			_where(tab.look, tab.lyaws, tab.lpitches, clip, last, l); _over(tab.breath2, 1, 0.0, tab.breath2, 0, air * l); _over(tab.flinch, 1, 0.0, tab.flinch, 0, jolt * r); _over(tab.flinch2, 1, 0.0, tab.flinch2, 0, jolt * l); for m: ShaderMaterial in [mat, smat]: m.set_shader_parameter("two", smoothstep(0.40, 1.15, takes)); m.set_shader_parameter("hung", smoothstep(0.86, 1.92, takes))
		_face(dt); _legs(dt, turn, rate); tell()

	func _shoulder() -> Vector3: return (at(bone["upperarm01.L"]) * joint[bone["upperarm01.L"]]).lerp(at(bone.neck01) * joint[bone.neck01], 0.34)
	func _breath() -> float: var t := fposmod(age / (4.3 if who == "gunner" else 3.7), 1.0); return smoothstep(0.0, 0.42, t) * (1.0 - smoothstep(0.46, 0.92, t))

	## his face: he blinks, looks about, talks (his lids, eyes and jaw go with his head in the poses)
	func _face(dt: float) -> void:
		_blink -= dt; if _blink <= 0.0: _blink = randf_range(1.8, 5.5); _shut = 1.0
		_shut = maxf(_shut - dt / 0.20, 0.0); var lid := maxf(sin(minf(_shut * 1.25, 1.0) * PI), smoothstep(0.1, 0.5, jolt)); _dart -= dt
		if _dart <= 0.0: _dart = randf_range(0.5, 2.6); _eye = Vector2(randf_range(-0.10, 0.10), randf_range(-0.05, 0.05)) if who != "gunner" or looks > 0.5 else Vector2.ZERO
		var h := at(bone.head); says = maxf(says - dt, 0.0)
		for s: String in [".L", ".R"]:
			var c: Vector3 = joint[bone["eye" + s]]; var shut := maxf(lid, 0.45 * (1.0 - looks)) if s == ".L" and who == "gunner" else lid   # (the gunner's other eye, screwed up a little while he aims)
			_turn(h, "orbicularis03" + s, c, Vector3(0.40 * shut + _eye.y * 0.6, 0, 0)); _turn(h, "orbicularis04" + s, c, Vector3(-0.08 * shut, 0, 0)); _turn(h, "eye" + s, c, Vector3(_eye.y, _eye.x, 0))
		var j := 0.0; if says > 0.0: j = (0.030 + 0.030 * sin(age * 23.0) + 0.018 * sin(age * 13.7 + 1.0)) * minf(says * 6.0, 1.0)
		_turn(h, "jaw", joint[bone.jaw], Vector3(maxf(j, 0.0), 0, 0))
	func _turn(h: Transform3D, n: String, c: Vector3, a: Vector3) -> void: var q := Basis.from_euler(a); put(bone[n], h * Transform3D(q, c - q * c))

	# ---- his feet: they stay where they stand while the launcher turns, and step after it ----
	func _legs(dt: float, turn: float, rate: float) -> void:
		feet.go(deg_to_rad(turn), deg_to_rad(rate), dt); var mate := who != "gunner"; var to: Array[Transform3D] = []; var want := 0.0; var hand := at(limbs[1][4]).translated(push * (1.0 - smoothstep(0.0, 0.2, takes))); var round_ := Basis(Vector3.UP, deg_to_rad(turn))
		for s in 2:
			var l := limbs[2 + s]; var b := l[4]; var d := angle_difference(deg_to_rad(turn), feet.at[s]); var q := Basis(Vector3.UP, d); var up := feet.lift(s); var m := Transform3D(q, Vector3.ZERO) * at(b)
			var a := m * joint[b]; var tip := Basis(m.basis.x.normalized(), 2.4 * up * (1.0 - feet.k[s])); m = Transform3D(tip, a - tip * a + Vector3(0, up, 0)) * m; to.push_back(m)   # (his heel comes up first)
			a = round_ * a; var z := round_ * m.basis.z; boots[s] = Vector4(a.x, a.z, atan2(z.x, z.z), up)
			if mate: var h := at(l[0]) * joint[l[0]]; a = m * joint[b]; var far := Vector2(h.x - a.x, h.z - a.z).length(); want = maxf(want, h.y - a.y - sqrt(maxf(feet.reach * feet.reach - far * far, 0.01)))
		if mate:   # (he gives at the knees for as far as his feet are apart; the hand on the gunner's shoulder stays on it)
			_dip = maxf(lerpf(_dip, clampf(want, 0.0, 0.12), 1.0 - exp(-dt * 14.0)), want); if _dip > 0.001: for b in NB: rows[b * 3 + 1].w -= _dip
			if takes < 0.2: _limb(1, hand, 0.0, 1.0)
		if mate or jolt > 0.01 or looks > 0.0: for i in 2: if not (mate and i == 1 and takes < 0.2): _limb(i, at(limbs[i][4]), 0.0, 1.0)   # (two poses laid over one another: the arms kept as long as they are)
		for s in 2: _limb(2 + s, to[s], angle_difference(deg_to_rad(turn), feet.at[s]) * 0.5, 0.5)

	## a limb bent anew so that its end lies at `to`: its first bone takes `part` of the turn, its middle keeps to its side (swung about the upright)
	func _limb(which: int, to: Transform3D, swing: float, part: float) -> void:
		var l := limbs[which]; var bu := l[0]; var bl := l[2]; var be := l[4]; var a := at(be) * joint[be]; var p0 := at(bu) * joint[bu]
		for i in 4: var b := l[i]; var m := at(b).basis.orthonormalized(); var t := Transform3D(m, p0 - m * joint[b]); put(b, t); p0 = t * joint[l[i + 1]]   # (each bone a turn and no more, end to end)
		var mu := at(bu); var ml := at(bl); var h := mu * joint[bu]; var k := ml * joint[bl]; var a2 := to * joint[be]; put(be, to); a = p0
		if a.distance_squared_to(a2) < 1e-8 and absf(swing) < 1e-4: return
		var x1 := h.distance_to(k); var x2 := k.distance_to(a); var d := a2 - h; var r := clampf(d.length(), absf(x1 - x2) + 0.01, x1 + x2 - 0.001); d = d.normalized(); var x := (x1 * x1 - x2 * x2 + r * r) / (2.0 * r); var y := sqrt(maxf(x1 * x1 - x * x, 0.0))
		var n := (a - h).normalized(); var side := (k - h) - n * (k - h).dot(n); if side.length_squared() < 1e-8: return
		side = side.normalized(); var side2 := Basis(Vector3.UP, swing) * side; side2 = (side2 - d * side2.dot(d)).normalized(); var k2 := h + d * x + side2 * y
		var q := _frame(k2 - h, side2) * _frame(k - h, side).transposed(); var p := _frame(a2 - k2, side2) * _frame(a - k, side).transposed(); var half := q if part >= 1.0 else Basis(Quaternion.IDENTITY.slerp(q.get_rotation_quaternion(), part))
		put(l[1], Transform3D(q, h - q * h) * at(l[1])); put(bu, Transform3D(half, h - half * h) * mu); var low := Transform3D(p, k2 - p * k); put(bl, low * ml); put(l[3], low * at(l[3]))
	static func _frame(y: Vector3, side: Vector3) -> Basis: var v := y.normalized(); var x := (side - v * side.dot(v)).normalized(); return Basis(x, v, x.cross(v))

## two feet round the launcher's post: how far round each has been set down (radians), one stepping at a time after the launcher as it turns
class Feet:
	var at := PackedFloat32Array([0, 0]); var from := PackedFloat32Array([0, 0]); var to := PackedFloat32Array([0, 0]); var k := PackedFloat32Array([1, 1]); var high := PackedFloat32Array([0, 0]); var still := 9.0
	var wide := 0.15; var took := 0.30; var reach := 0.879; var way := []      # way: for each foot, where it stands round the post, and how near a leg of the stand may come to it, behind and before
	func setup(who: String) -> void:
		if who == "gunner": wide = 0.21; took = 0.26; way = [[1.292, 0.41, 0.31], [-1.056, 0.44, 0.44]]
	func lift(i: int) -> float: return 0.0 if k[i] >= 1.0 else high[i] * sin(PI * pow(k[i], 0.8))

	func go(turn: float, rate: float, dt: float) -> void:
		var up := false
		for i in 2:
			if k[i] < 1.0: k[i] = minf(k[i] + dt / took, 1.0); at[i] = from[i] + (to[i] - from[i]) * smoothstep(0.08, 0.92, k[i]); up = up or k[i] < 1.0
		still = 0.0 if absf(rate) > 0.02 else still + dt
		if up: return
		var e := [angle_difference(at[0], turn), angle_difference(at[1], turn)]; var i := 0 if absf(e[0]) >= absf(e[1]) else 1
		for n in 2:   # (the one that lags the more; and the other, if that one is where it can be)
			var need := absf(e[i]) > wide or still > 0.30 and absf(e[i]) > 0.03
			if need:
				var goal := _clear(i, turn + clampf(rate * (took + 0.12), -wide, wide)); var d := angle_difference(at[i], goal)
				if absf(d) > 0.02: from[i] = at[i]; to[i] = at[i] + d; k[i] = 0.0; high[i] = 0.045 + _over(i, from[i], to[i]); return
			i = 1 - i
	## where a foot may be set down: not on a leg of the stand
	func _clear(i: int, a: float) -> float:
		if way.is_empty(): return a
		for n in 3:
			var u := angle_difference(way[i][0] + a, TAU / 3.0 * n)
			if u > -way[i][1] and u < way[i][2]: return a + u + way[i][1] if u + way[i][1] < way[i][2] - u else a + u - way[i][2]
		return a
	func _over(i: int, a: float, b: float) -> float:   # how much higher it must go, over a leg of the stand
		if way.is_empty(): return 0.0
		for n in 3:
			var u := angle_difference(way[i][0] + a, TAU / 3.0 * n); var v := angle_difference(way[i][0] + b, TAU / 3.0 * n)
			if u * v < 0.0 and absf(u) + absf(v) < 2.0: return 0.075 if i == 0 else 0.12
		return 0.0
