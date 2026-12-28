class_name CoastArt
extends RefCounted
## 최종장2's coast as it is drawn ((다음 버전), the owner's: "발칸 야간사격", "해안가 맵을 다시 새로 만들거야"): a bluff over the
## East Sea on a night without a moon. tools/coast builds it and bakes what does not change: at every corner how much of the sky
## it sees, how much of the seaward sky (where the flares hang), what the few red lamps give, what comes back off its
## surroundings of a light over the sea. How bright each of these is just now is the night's own (NightSky): the flares, the
## burning planes and the bursts are one short list of lights, the strongest first, and every material of the coast reckons
## with all of them at every point; the first also throws the live shadows, as the stage's moon.

const DIR := "res://art/coast/"
const LAYERS := 16
const MOST := 8            # the most lights at once
const SPAN := [2.0, 2.6, 2.4, 2.4, 2.6, 2.2, 1.9, 1.9, 2.2, 1.8, 2.4, 3.6, 2.6, 1.6, 1.6, 0.8]        # how many metres one picture of each surface covers on the ground (set by eye)
static var _m := {}
static var _col: Texture2DArray = null; static var _nor: Texture2DArray = null; static var _fine := -1

static func low() -> bool: return FieldArt.low()
## the photographed surfaces (tools/coast/surfaces.py), each its own layer; half as wide at 낮음
static func sheets(lo: bool) -> void:
	if _fine == int(lo) and _col != null: return
	if _fine >= 0: _m.clear(); _flat.clear()
	_fine = int(lo); _col = _sheet("surfaces", 512 if lo else 1024); _nor = _sheet("surfaces_n", 128 if lo else 512)
static func _sheet(n: String, size: int) -> Texture2DArray:
	var im: Image = load(DIR + n + ".webp"); var c := im.get_width() / 4; var list: Array[Image] = []
	for i in LAYERS:
		var q := im.get_region(Rect2i(i % 4 * c, i / 4 * c, c, c))
		if size < c: q.resize(size, size, Image.INTERPOLATE_BILINEAR)
		q.generate_mipmaps(); list.push_back(q)
	var t := Texture2DArray.new(); t.create_from_images(list); return t
static var _flat := {}
static func flat(n: String, mips := true) -> ImageTexture:
	if not _flat.has(n):
		var im: Image = (load(DIR + n + ".webp") as Image).duplicate()
		if low() and im.get_width() > 1024: im.shrink_x2()
		if mips: im.generate_mipmaps()
		_flat[n] = ImageTexture.create_from_image(im)
	return _flat[n]
## how far the water's edge is from every place (metres; minus: out in the water), 4 m a pixel (tools/coast/land.py)
static func shore() -> ImageTexture:
	if not _flat.has("shore"): _flat["shore"] = ImageTexture.create_from_image(load(DIR + "shore.res"))
	return _flat["shore"]

static func _mat(key: String, code: String, set := {}) -> ShaderMaterial:
	if not _m.has(key):
		var sh := Shader.new(); sh.code = code; var m := ShaderMaterial.new(); m.shader = sh
		if _col == null: sheets(low())
		m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("surf", _col); m.set_shader_parameter("relief", _nor)
		for k: String in set: m.set_shader_parameter(k, set[k])
		for k: String in _told: m.set_shader_parameter(k, _told[k])
		_m[key] = m
	return _m[key]
static func forget() -> void: _m.clear(); _flat.clear(); _col = null; _nor = null; _fine = -1; _told.clear()
## a value every one of them reads, those not made yet too
static var _told := {}
static func tell(k: String, v: Variant) -> void:
	_told[k] = v
	for q: String in _m: (_m[q] as ShaderMaterial).set_shader_parameter(k, v)

# ---------------- the light of the night ----------------
## what every one of these shaders starts with. A corner's four numbers: how open to the sky, what the red lamps give, what comes
## back off the ground of a light over the sea, how open to the sky over the sea
const NIGHT := """
render_mode ambient_light_disabled, specular_schlick_ggx;
uniform sampler2DArray surf : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray relief : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float exposure = 1.0; uniform float fine = 1.0; uniform float shade_far = 60.0;
uniform vec3 l_at[8]; uniform vec3 l_col[8]; uniform int l_n = 0; uniform float key_shade = 1.0;      // the lights, the strongest first: where, and what each throws on a white wall a metre off that faces it; how black the first one's shadow is just now
uniform vec3 sky_now = vec3(0.03); uniform vec3 lamp_now = vec3(0.0); uniform vec3 back_now = vec3(0.0);
varying float v_open; varying vec3 key_l; varying vec3 key_e;
// (+ 0.25 and not 0.5: past 2^23 a float has no halves, and q + 0.5 goes to the even neighbour)
vec4 light_of(int q, float l) { int i = int(l + 0.25); return vec4(float(i >> 16), float((i >> 8) & 255), float(i & 255), float((q >> 16) & 255)) / 255.0; }
vec3 dim(vec3 e) { return sky_now * (0.16 + 0.84 * e.r) + lamp_now * e.g + back_now * e.b; }
vec3 baked(vec4 l) { return dim(l.rgb * l.rgb * vec3(1.25, 1.5, 0.5)); }
// all the lights but the first, on a face turned n
vec3 others(vec3 p, vec3 n) { vec3 e = vec3(0.0); for (int i = 1; i < l_n; i++) { vec3 d = l_at[i] - p; float q = inversesqrt(dot(d, d)); e += l_col[i] * (q * q * max(dot(n, d) * q, 0.0)); } return e; }
// ...and their shine on something smooth
vec3 glints(vec3 p, vec3 n, vec3 v, float rough, vec3 f0) {
	vec3 e = vec3(0.0); float a = max(rough * rough, 0.004); float a2 = a * a; float nv = max(dot(n, v), 0.05);
	for (int i = 1; i < l_n; i++) {
		vec3 d = l_at[i] - p; float q = inversesqrt(dot(d, d)); vec3 l = d * q; float nl = dot(n, l); if (nl <= 0.0) continue;
		vec3 h = normalize(l + v); float nh = max(dot(n, h), 0.0); float k = nh * nh * (a2 - 1.0) + 1.0; vec3 f = f0 + (1.0 - f0) * pow(clamp(1.0 - dot(l, h), 0.0, 1.0), 5.0);
		e += l_col[i] * (q * q * nl) * f * min(a2 / (k * k) * 0.25 / max(mix(2.0 * nl * nv, nl + nv, a) * 0.5, 0.02), 24.0);
	}
	return e;
}
// the dark sky as something smooth shows it: the low cloud, lit from under by what burns beneath it
vec3 cloud_at(vec3 p, vec3 d) {
	float y = max(d.y, 0.03); vec2 q = p.xz + d.xz * (440.0 / y); vec3 e = sky_now * 0.55;
	for (int i = 0; i < l_n; i++) { vec2 r = q - l_at[i].xz; float h = max(460.0 - l_at[i].y, 40.0); float s = dot(r, r) + h * h; e += l_col[i] * (0.035 * h / (s * sqrt(s))); }
	return e;
}
vec3 raised(vec3 n, vec3 v, vec2 t, vec2 s) {      // the relief of a surface, from its picture's slopes, laid on the face by how u and v run over it
	vec3 px = dFdx(v); vec3 py = dFdy(v); vec2 tx = dFdx(t); vec2 ty = dFdy(t); vec3 a = cross(py, n); vec3 b = cross(n, px);
	vec3 T = a * tx.x + b * ty.x; vec3 B = a * tx.y + b * ty.y; float k = max(dot(T, T), dot(B, B)); if (k <= 0.0) return n;
	return normalize(n + (T * s.x - B * s.y) * inversesqrt(k));
}
// where the first of them is from here and how bright: for light() below, where the stage's own lamp, which throws the shadows, stands for it
#define KEY(P, OPEN) { v_open = OPEN; key_l = vec3(0.0, 0.0, 1.0); key_e = vec3(0.0); if (l_n > 0) { vec3 kd = l_at[0] - (P); float kq = inversesqrt(dot(kd, kd)); key_l = (VIEW_MATRIX * vec4(kd * kq, 0.0)).xyz; key_e = l_col[0] * (kq * kq); } }
"""
## the stage's two sky lamps, straight up and down, are left out: what they stand for is baked. The moon is the first flare; what is
## near by and small (a muzzle's flash, a fire) comes as Godot's own lamps
const LIT := """
void light() {
	vec3 l = LIGHT; vec3 e;
	if (LIGHT_IS_DIRECTIONAL) {
		if (abs(dot(LIGHT, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)) > 0.9995) e = vec3(0.0);
		else { l = key_l; e = key_e * mix(1.0, ATTENUATION, key_shade) * v_open; }
	} else e = LIGHT_COLOR / PI * ATTENUATION;
	float nl = dot(NORMAL, l);
	if (nl > 0.0 && max(e.r, max(e.g, e.b)) > 0.0) {
		vec3 lc = e * nl; DIFFUSE_LIGHT += lc;
		vec3 h = normalize(l + VIEW); float nh = max(dot(NORMAL, h), 0.0); float nv = max(dot(NORMAL, VIEW), 0.05); float a = max(ROUGHNESS * ROUGHNESS, 0.004); float a2 = a * a;
		float q = nh * nh * (a2 - 1.0) + 1.0; vec3 f0 = mix(vec3(0.08 * SPECULAR_AMOUNT), ALBEDO, METALLIC); vec3 f = f0 + (1.0 - f0) * pow(clamp(1.0 - dot(l, h), 0.0, 1.0), 5.0);
		SPECULAR_LIGHT += lc * f * min(a2 / (q * q) * 0.25 / max(mix(2.0 * nl * nv, nl + nv, a) * 0.5, 0.02), 24.0);
	}
}
"""
## leaves let some of it through: seen against a flare they glow
const LEAFLIT := """
varying float leafy;
void light() {
	vec3 l = LIGHT; vec3 e;
	if (LIGHT_IS_DIRECTIONAL) {
		if (abs(dot(LIGHT, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)) > 0.9995) e = vec3(0.0);
		else { l = key_l; e = key_e * mix(1.0, ATTENUATION, key_shade) * v_open; }
	} else e = LIGHT_COLOR / PI * ATTENUATION;
	float nl = dot(NORMAL, l); DIFFUSE_LIGHT += e * (max(nl, 0.0) * (1.0 - 0.3 * leafy) + leafy * (0.30 * max(-nl, 0.0) + 0.22 * pow(clamp(dot(-l, VIEW), 0.0, 1.0), 4.0)));
}
"""

# ---------------- what is built ----------------
## walls, bags, boards, rails, the breakwater, boats, the road (tools/coast/places.py): of each corner its colour and soot (COLOR),
## which surface, what kind (0 plain, 1 a window, 2 a lamp, 3 cloth, 4 paint on the ground), how rough, how much metal and how
## open to the sea's sky (CUSTOM0), its light (CUSTOM1); each packed into one number (tools/coast/build.py's put)
const STONE := """
shader_type spatial;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying flat int layer; varying flat int kind; varying vec2 rm; varying vec4 lit; varying vec3 wp; varying vec3 wn;
%s
void vertex() {
	int q = int(CUSTOM0.x + 0.25); kind = q & 7; layer = (q >> 3) & 15; rm = vec2(float((q >> 7) & 63) / 42.0, float((q >> 13) & 7) / 7.0); lit = light_of(q, CUSTOM1.x); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	if (kind == 4) VERTEX += (CAMERA_POSITION_WORLD - wp) * 0.0012;     // (paint: a hair nearer, however far off it is)
}
void fragment() {
	vec3 n = normalize(wn); vec3 V = normalize(CAMERA_POSITION_WORLD - wp); float far = length(VERTEX); float nk = 1.0 - smoothstep(12.0, 40.0, far);
	vec3 base = lin(COLOR.rgb); vec3 em = vec3(0.0); float rough = 0.9; float metal = rm.y; vec3 nn = NORMAL; float nv = clamp(dot(V, n), 0.0, 1.0); vec3 LI = baked(lit) + others(wp, n) * lit.a;
	bool lies = abs(n.y) > 0.6; vec2 al = normalize(vec2(n.z, -n.x) + vec2(1e-5, 0.0)); vec2 w = lies ? wp.xz : vec2(dot(wp.xz, al), wp.y);      // (along the face)
	vec4 b = texture(noise_tex, w * 0.29 + 0.3);
	if (kind == 1) { base = vec3(0.012, 0.013, 0.014); rough = 0.10; metal = 0.0; em = cloud_at(wp, reflect(-V, n)) * (0.05 + 0.95 * pow(1.0 - nv, 5.0)) + glints(wp, n, V, 0.16, vec3(0.05)); }
	else if (kind == 2) { em = base * (rm.x > 0.5 ? 3.2 : 0.0) + base * LI * 0.5; base *= 0.3; rough = 0.3; }
	else {
		vec4 t = texture(surf, vec3(UV, float(layer))); vec4 a = texture(noise_tex, w * 0.043); vec3 r = texture(relief, vec3(UV, float(layer))).rgb;
		base *= 4.0 * t.rgb * t.rgb; base *= 0.80 + 0.24 * a.b + 0.16 * b.b;
		if (!lies && layer < 5) {      // the rain's streaks down a wall
			float run = smoothstep(0.50, 0.78, texture(noise_tex, vec2(w.x * 0.11, w.y * 0.011 + 0.3)).b * 0.5 + texture(noise_tex, vec2(w.x * 0.63 + 0.2, w.y * 0.03)).b * 0.5); base = mix(base, base * vec3(0.58, 0.575, 0.55), run * 0.55);
		}
		rough = clamp(rm.x * (0.30 + 0.75 * r.b), 0.08, 1.0);
		if (layer >= 12 && layer <= 13) { float rust = smoothstep(0.62, 0.76, b.b * 0.6 + a.b * 0.2 + t.g * 0.25) * (rm.y > 0.9 ? 0.25 : 1.0); base = mix(base, lin(vec3(0.34, 0.225, 0.155)) * (0.6 + 0.8 * t.g), rust * 0.8); metal *= 1.0 - rust; rough = mix(rough, 0.92, rust); }
		if (kind == 4) base = mix(vec3(0.085, 0.085, 0.082) * 4.0 * t.g * t.g, base, smoothstep(0.30, 0.52, b.b * 0.45 + t.g * 0.55) * 0.9);
		float so = COLOR.a > 0.004 ? smoothstep(0.22, 0.80, COLOR.a + (b.b - 0.5) * 0.8 + (a.b - 0.5) * 0.4) : 0.0; base = mix(base, vec3(0.013, 0.012, 0.0115), so * 0.94); rough = mix(rough, 0.96, so); metal *= 1.0 - so;
		// the night's wet: what lies flat holds a film of it here and there, and shows the flares
		float damp = (lies && n.y > 0.0 && kind == 0 && layer != 15) ? smoothstep(0.40, 0.76, a.b * 0.45 + b.b * 0.35 + (1.0 - r.b) * 0.25) * lit.r : 0.0; base *= 1.0 - 0.42 * damp; rough = mix(rough, 0.36, damp * 0.9);
		if (fine > 0.5) nn = normalize(mix(NORMAL, raised(NORMAL, VERTEX, UV, (r.rg - 0.5) * 2.0), nk * (1.0 - 0.55 * damp)));
		vec3 wn2 = normalize((INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz); vec3 rv = reflect(-V, wn2); vec3 f0 = mix(vec3(0.035), base, metal); vec3 f = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
		LI = baked(lit) + others(wp, wn2) * lit.a; em = base * (1.0 - metal) * LI + cloud_at(wp, vec3(rv.x, abs(rv.y), rv.z)) * f * lit.r * (1.0 - 0.7 * rough);
		if (rough < 0.62) em += glints(wp, wn2, V, max(rough, 0.16), f0) * lit.a;
	}
	KEY(wp, mix(1.0, lit.a, smoothstep(0.72, 0.96, far / shade_far))) NORMAL = nn;
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = 0.4; EMISSION = albedo_of(em); HAZE
}
"""
static func _head() -> String: return AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + NIGHT
static func stone() -> ShaderMaterial: return _mat("stone", STONE % [_head(), LIT])

# ---------------- signs, and marks left on the ground ----------------
const SIGN := """
shader_type spatial;
%s
uniform sampler2D sign_tex : filter_linear_mipmap_anisotropic, repeat_disable;
varying vec4 lit; varying vec3 wp; varying vec3 wn;
%s
void vertex() { lit = light_of(int(CUSTOM0.x + 0.25), CUSTOM1.x); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; VERTEX += (CAMERA_POSITION_WORLD - wp) * 0.0012; }
void fragment() {
	vec4 t = texture(sign_tex, UV); vec3 c = lin(t.rgb); float far = length(VERTEX); vec3 LI = baked(lit) + others(wp, normalize(wn)) * lit.a;
	KEY(wp, mix(1.0, lit.a, smoothstep(0.72, 0.96, far / shade_far))) ALBEDO = albedo_of(c); EMISSION = albedo_of(c * LI); ROUGHNESS = 0.62; SPECULAR = 0.4; %s HAZE
}
"""
static func sign(soft: bool) -> ShaderMaterial:
	var m := _mat("sign%s" % soft, SIGN % [_head(), LIT, "ALPHA = t.a;" if soft else "ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = 0.5;"], {"sign_tex": flat("signs")})
	if soft: m.render_priority = Gfx.PRIO_SHADOW + 1
	return m

# ---------------- things that stand and lie about, and the rocks ----------------
## each a photographed model, made light (tools/coast/props.py), drawn many at a time: of each one the light where it stands, from
## above (INSTANCE_CUSTOM) and from the sides (COLOR), and at its corners what it takes from itself (COLOR.a). By the water it is wet
const PROP := """
shader_type spatial;
%s
uniform sampler2D prop_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D prop_nor : filter_linear_mipmap, repeat_disable; uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec4 up; varying vec4 side; varying vec3 wn; varying vec3 wp;
%s
void vertex() { up = INSTANCE_CUSTOM; side = COLOR; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = lin(texture(prop_tex, UV).rgb); vec3 r = texture(prop_nor, UV).rgb; float far = length(VERTEX); float nk = 1.0 - smoothstep(26.0, 90.0, far); vec3 V = normalize(CAMERA_POSITION_WORLD - wp); vec3 n = normalize(wn);
	float b = texture(noise_tex, wp.xz * 0.11 + wp.y * 0.07).b; float wet = smoothstep(3.4, 0.8, wp.y + (b - 0.5) * 2.4); c *= 1.0 - 0.52 * wet; float rough = mix(clamp(r.b, 0.12, 1.0), 0.20, wet * 0.85);
	if (fine > 0.5) NORMAL = normalize(mix(NORMAL, raised(NORMAL, VERTEX, UV, (r.rg - 0.5) * 2.0), nk)); vec3 n2 = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 LI = dim(mix(side.rgb, up.rgb, clamp(n.y, 0.0, 1.0))) + others(wp, n2) * up.a; vec3 em = c * LI * side.a; if (rough < 0.6) em += glints(wp, n2, V, max(rough, 0.18), vec3(0.036)) * up.a * side.a;
	KEY(wp, mix(1.0, up.a, smoothstep(0.72, 0.96, far / shade_far)) * side.a) ALBEDO = albedo_of(c); EMISSION = albedo_of(em); ROUGHNESS = rough; SPECULAR = 0.45; HAZE
}
"""
static func prop() -> ShaderMaterial: return _mat("prop", PROP % [_head(), LIT], {"prop_tex": flat("props"), "prop_nor": flat("props_n")})
## the breakwater's four-legged blocks: concrete, black with wet and weed low down
const POD := """
shader_type spatial;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; varying vec3 wp; varying vec3 wn; varying float own;
%s
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); own = COLOR.r; }
void fragment() {
	vec3 n = normalize(wn); float b = texture(noise_tex, wp.xz * 0.21 + wp.y * 0.17).b; float wet = smoothstep(3.0, 0.4, wp.y + (b - 0.5) * 2.0); vec3 c = mix(vec3(0.20, 0.195, 0.18) * (0.7 + 0.6 * b), vec3(0.035, 0.040, 0.030), wet); float open = clamp(0.35 + 0.65 * n.y, 0.0, 1.0) * clamp(0.4 + wp.y * 0.2, 0.3, 1.0);
	vec3 LI = dim(vec3(open, 0.0, 0.0)) + others(wp, n) * (0.3 + 0.7 * open); vec3 em = c * LI + glints(wp, n, normalize(CAMERA_POSITION_WORLD - wp), 0.34, vec3(0.035)) * wet; KEY(wp, 0.35 + 0.65 * open) ALBEDO = albedo_of(c); EMISSION = albedo_of(em); ROUGHNESS = mix(0.9, 0.35, wet); SPECULAR = 0.4; HAZE
}
"""
static func pod() -> ShaderMaterial: return _mat("pod", POD % [_head(), LIT])

# ---------------- the fence's wire ----------------
const WIRE := """
shader_type spatial;
%s
render_mode cull_disabled, depth_draw_never;
varying vec4 lit; varying vec3 wp;
%s
float lines(float x) { float w = 0.062; float f = fwidth(x); float d = clamp(w, f, 0.5); float g = 1.0 - abs(fract(x) * 2.0 - 1.0); float aa = f * 1.5; return mix(smoothstep(d + aa, d - aa, g) * clamp(w / d, 0.0, 1.0), w, clamp(f * 2.0 - 1.0, 0.0, 1.0)); }
void vertex() { lit = light_of(int(CUSTOM0.x + 0.25), CUSTOM1.x); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = UV / 0.0707; float a = lines(q.x + q.y); float b = lines(q.x - q.y); vec3 c = lin(COLOR.rgb) * 0.7; vec3 LI = baked(lit); for (int i = 0; i < l_n; i++) { vec3 d = l_at[i] - wp; LI += l_col[i] * (0.45 / dot(d, d)) * (0.3 + 0.7 * lit.a); }      // (round wires: some of it from wherever it comes)
	KEY(wp, 0.0) ALBEDO = albedo_of(c * 0.35); EMISSION = albedo_of(c * LI); ROUGHNESS = 0.5; SPECULAR = 0.15; ALPHA = 1.0 - (1.0 - a) * (1.0 - b); HAZE      // (what a gun's flash gives it, less: a net lit all at once is a pane of glass to the eye)
}
"""
static func wire() -> ShaderMaterial: var m := _mat("wire", WIRE % [_head(), LIT]); m.render_priority = Gfx.PRIO_SHADOW + 2; return m

# ---------------- what grows ----------------
## the pines near by (tools/field/plants.py): photographed needles on cards, bark. COLOR: the colour with the tree's own shade; its a: how the wind moves it
const LEAF := """
shader_type spatial;
%s
render_mode cull_disabled%s;
uniform sampler2D leaf_tex : filter_linear_mipmap_anisotropic, repeat_disable;
varying vec3 wn; varying vec3 wp;
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); leafy = step(0.09, COLOR.a);
	float t = TIME * 1.7 + o.x * 0.31 + o.z * 0.17; vec3 w = mat3(MODEL_MATRIX) * VERTEX; float g = COLOR.a * COLOR.a;      // (a night of wind: twice as much as by day)
	VERTEX += (vec3(0.2 * sin(t) + 0.3 * sin(t * 2.3 + w.y), 0.0, 0.9 + sin(t * 0.8)) * 0.052 + vec3(sin(t * 4.1 + w.x * 3.0), sin(t * 5.3 + w.z * 3.0), cos(t * 4.7 + w.y * 3.0)) * 0.017) * g / max(length(MODEL_MATRIX[1].xyz), 0.01);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec4 t = texture(leaf_tex, UV); vec2 px = UV * vec2(2048.0, 1024.0); float lod = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px))))); vec3 n = normalize(wn);
	vec3 c = lin(t.rgb) * COLOR.rgb; c = mix(vec3(dot(c, vec3(0.3, 0.5, 0.2))), c, 0.75) * 0.8; vec3 LI = sky_now * (0.55 + 0.45 * n.y) + others(wp, n) * 0.8; KEY(wp, 1.0) NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = albedo_of(c); EMISSION = albedo_of(c * LI); ROUGHNESS = 1.0; SPECULAR = 0.0; ALPHA = clamp(t.a * (1.0 + lod * 0.24), 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = 0.42; %s HAZE
}
"""
static func _leafy(code: String) -> String: return code if Gfx.fplus else code.replace("shader_type spatial;", "shader_type spatial;\nstencil_mode write, compare_always, 2;")
const EDGE := "ALPHA_ANTIALIASING_EDGE = 0.32; ALPHA_TEXTURE_COORDINATE = px;"
static func leaf() -> ShaderMaterial:
	return _mat("leaf", _leafy(LEAF % [_head(), ", alpha_to_coverage" if Gfx.fplus else "", LEAFLIT, EDGE if Gfx.fplus else ""]), {"leaf_tex": flat("plants")})
## the woods: each tree a picture that turns to you (최종장1's, AirbaseArt.TREE)
const TREE := """
shader_type spatial;
%s
render_mode cull_disabled, skip_vertex_transform;
uniform sampler2D tree_tex : filter_linear_mipmap, repeat_disable; uniform float near_by = 0.0;
varying vec3 cs; varying vec3 rt; varying vec3 fw; varying vec3 mid; varying float tall;
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec3 to = CAMERA_POSITION_WORLD - o; to.y = 0.0; to = normalize(to + vec3(1e-5)); vec3 r = vec3(to.z, 0.0, -to.x);
	float s = length(MODEL_MATRIX[1].xyz); if (INSTANCE_CUSTOM.a > 0.5 && distance(CAMERA_POSITION_WORLD, o + vec3(0.0, 0.49 * s, 0.0)) < near_by) s = 0.0;
	float sw = sin(TIME * 1.1 + o.x * 0.13 + o.z * 0.21) * 0.010 + 0.012; vec3 w = o + (r * VERTEX.x + vec3(0.0, 1.0, 0.0) * VERTEX.y + vec3(0.0, 0.0, sw * VERTEX.y * VERTEX.y)) * s; mid = o + vec3(0.0, 0.5 * s, 0.0); tall = VERTEX.y;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz; NORMAL = (VIEW_MATRIX * vec4(to, 0.0)).xyz; cs = INSTANCE_CUSTOM.xyz; rt = r; fw = to; leafy = 0.35;
}
void fragment() {
	float x = cs.z > 0.5 ? 1.0 - UV.x : UV.x; vec2 t = vec2((floor(cs.x + 0.5) + clamp(x, 0.01, 0.99)) / 6.0, UV.y * 0.5);
	vec4 c = texture(tree_tex, t); float lod = max(0.0, log2(max(length(dFdx(UV) * vec2(256.0, 512.0)), length(dFdy(UV) * vec2(256.0, 512.0)))));
	vec3 n = texture(tree_tex, t + vec2(0.0, 0.5)).rgb * 2.0 - 1.0; if (cs.z > 0.5) n.x = -n.x; vec3 wn = normalize(rt * n.x + vec3(0.0, 1.0, 0.0) * n.y + fw * max(n.z, 0.05));
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz); vec3 a = lin(c.rgb); a = mix(vec3(dot(a, vec3(0.3, 0.5, 0.2))), a, 0.62) * mix(vec3(0.56, 0.60, 0.56), vec3(0.76, 0.70, 0.56), cs.y); float sh = 0.35 + 0.65 * smoothstep(0.0, 0.8, tall);
	float off = smoothstep(350.0, 1100.0, length(VERTEX)); a = mix(a, vec3(0.075, 0.062, 0.040), 0.6 * off); c.a *= mix(1.0, smoothstep(0.62, 0.30, length((UV - vec2(0.5, 0.56)) * vec2(1.15, 1.0))), off);      // (a kilometre off: a round tuft on the hill and not a black square)
	KEY(mid, sh) ALBEDO = albedo_of(a); EMISSION = albedo_of(a * (sky_now * (0.45 + 0.4 * wn.y) + others(mid, wn)) * sh); ROUGHNESS = 1.0;
	ALPHA = clamp(c.a * (1.0 + lod * 0.28), 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = 0.42; HAZE
}
"""
static func trees(from: float) -> ShaderMaterial: return _mat("trees", TREE % [_head(), LEAFLIT], {"tree_tex": AirbaseArt.tex("trees"), "near_by": from})
static func trees_shade() -> ShaderMaterial: return _mat("trees_shade", "shader_type spatial; render_mode cull_disabled, unshaded; uniform sampler2D tree_tex : filter_linear_mipmap, repeat_disable; void fragment() { ALBEDO = vec3(0.0); ALPHA = texture(tree_tex, UV).a; ALPHA_SCISSOR_THRESHOLD = 0.4; }", {"tree_tex": AirbaseArt.tex("trees")})
## dry winter grass, a tuft of three cards (FieldArt.tuft): INSTANCE_CUSTOM: which kind, how pale, how open to the sky, how open to the sea's
const GRASS := """
shader_type spatial;
%s
render_mode cull_disabled, skip_vertex_transform%s;
uniform sampler2D leaf_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform float reach = 46.0;
varying vec3 wp; varying vec4 cu; varying float foot; varying float wide;
const vec4 CELL[7] = vec4[7](vec4(1024.0, 512.0, 256.0, 256.0), vec4(512.0, 768.0, 256.0, 256.0), vec4(768.0, 768.0, 256.0, 256.0), vec4(1024.0, 768.0, 256.0, 256.0), vec4(1280.0, 512.0, 384.0, 512.0), vec4(1664.0, 512.0, 384.0, 256.0), vec4(1664.0, 768.0, 384.0, 256.0));
const vec2 SIZE[7] = vec2[7](vec2(0.40, 0.26), vec2(0.40, 0.24), vec2(0.40, 0.25), vec2(0.40, 0.23), vec2(0.60, 0.72), vec2(0.44, 0.25), vec2(0.40, 0.26));
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; cu = INSTANCE_CUSTOM; int k = int(cu.x + 0.5); vec4 q = CELL[k]; float d = distance(CAMERA_POSITION_WORLD, o); float s = smoothstep(reach, reach * 0.75, d + fract(o.x * 7.3) * reach * 0.4);
	vec3 v = mat3(MODEL_MATRIX) * (VERTEX * vec3(SIZE[k].x, SIZE[k].y, SIZE[k].x)) * s; float t = TIME * 2.6 + o.x * 0.8 + o.z * 0.5; float gust = 0.7 + 0.5 * sin(TIME * 0.6 + o.z * 0.09 + o.x * 0.05);
	v.xz += (vec2(0.10, 0.62) + vec2(sin(t) + 0.4 * sin(t * 2.7), cos(t * 0.9)) * 0.22) * gust * UV.y * UV.y * SIZE[k].y * 0.55 * s;      // (blown from the sea, all night)
	foot = UV.y; wide = UV.x * 2.0 - 1.0; UV = (q.xy + 2.0 + (q.zw - 4.0) * vec2(UV.x, 1.0 - UV.y)) / vec2(2048.0, 1024.0); wp = o + v; leafy = 0.35; VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz; NORMAL = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
}
void fragment() {
	vec4 t = texture(leaf_tex, UV); vec2 px = UV * vec2(2048.0, 1024.0); float lod = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px))))); float g = dot(t.rgb, vec3(0.3, 0.5, 0.2)); vec3 c = lin(mix(vec3(g), t.rgb, 0.35) * vec3(1.02, 0.95, 0.78)) * (0.72 + 0.46 * cu.y) * mix(0.42, 1.05, smoothstep(0.0, 0.7, foot));
	vec3 n = normalize(vec3(0.0, 0.8, -0.6)); vec3 LI = sky_now * (0.16 + 0.84 * cu.z) + others(wp, n) * cu.w; float stem = 1.0 - smoothstep(0.0, 0.16, abs(wide) - 0.40 - foot * 2.2 + 0.22 * abs(fract(wide * 6.5) - 0.5)); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	KEY(wp, cu.w) ALBEDO = albedo_of(c); EMISSION = albedo_of(c * LI); ROUGHNESS = 0.95; SPECULAR = 0.0; ALPHA = clamp(t.a * (1.0 + lod * 0.24), 0.0, 1.0) * stem; ALPHA_SCISSOR_THRESHOLD = 0.42; %s HAZE
}
"""
static func grass(reach: float) -> ShaderMaterial:
	var code := (GRASS % [_head(), ", alpha_to_coverage" if Gfx.fplus else "", LEAFLIT, EDGE if Gfx.fplus else ""]).replace("shader_type spatial;", "shader_type spatial;\nstencil_mode write, compare_always, %d;" % MoonShadow.GRASS)
	var m := _mat("grass", code, {"leaf_tex": flat("plants")}); m.set_shader_parameter("reach", reach); return m

# ---------------- the land ----------------
## the bluff, the beach, the rocky point and all behind them, one material: what lies where is the corners' (COLOR: sand, rock, bare
## earth, how open to the sky; UV.x: to the sea's sky), and near the guns a finer picture of it (near.webp: R sky, G sea's sky, B the
## red lamps, A trodden earth). The surf's last reach runs up the sand by how far each place is from the water's edge
const WASH := """
uniform sampler2D shore_map : filter_linear, repeat_disable; uniform vec4 shore_box; uniform float tide = 0.0;
float away(vec2 p) { return textureLod(shore_map, (p - shore_box.xy) / shore_box.zw, 0.0).r; }
// how far up the sand the water has run just now, and what is still wet of its last runs
float run_up(vec2 p, float t, vec4 n) { float ph = n.r * 5.0 + n.b * 4.0; return 2.6 + 2.3 * sin(t * 0.83 + ph) + 1.0 * sin(t * 0.51 + ph * 1.7 + p.x * 0.02); }
"""
const LAND := """
shader_type spatial;
%s
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform sampler2D near_map : filter_linear_mipmap, repeat_disable; uniform vec4 near_box; uniform float span[16]; uniform float snow = 1.0;
varying vec4 mk; varying float op; varying vec3 wp; varying vec3 wn;
%s
vec3 photo(int l, vec2 q, vec2 gx, vec2 gy) { float s = 1.0 / span[l]; vec3 t = textureGrad(surf, vec3(q * s, float(l)), gx * s, gy * s).rgb; return 4.0 * t * t; }
vec3 rise(int l, vec2 q, vec2 gx, vec2 gy) { float s = 1.0 / span[l]; vec3 r = textureGrad(relief, vec3(q * s, float(l)), gx * s, gy * s).rgb; return vec3((r.rg - 0.5) * 2.0, r.b); }
void vertex() { mk = COLOR; op = UV.x; wp = VERTEX; wn = NORMAL; }
void fragment() {
	vec2 p = wp.xz; float far = length(VERTEX); vec3 n = normalize(wn); vec3 V = normalize(CAMERA_POSITION_WORLD - wp);
	vec2 nb = (p - near_box.xy) / near_box.zw; float in_ = smoothstep(0.0, 0.04, min(min(nb.x, 1.0 - nb.x), min(nb.y, 1.0 - nb.y))); vec4 nr = in_ > 0.0 ? texture(near_map, nb) : vec4(0.0);
	float sky = mix(mk.a * 1.25, nr.r * 1.25, in_); float open = mix(op, nr.g, in_); float lamp = nr.b * 1.25 * in_; float trod = nr.a * in_;
	vec4 a = texture(noise_tex, p * 0.0041); vec4 a2 = texture(noise_tex, p * 0.0117 + 0.17); vec4 b = texture(noise_tex, p * 0.031 + 0.31); vec4 c = texture(noise_tex, p * 0.17 + 0.7); float rag = (c.b - 0.5) * 0.55 + (b.b - 0.5) * 0.35;
	float rock = smoothstep(0.38, 0.62, mk.g + rag * 0.7); float sand = smoothstep(0.36, 0.64, mk.r + rag * 0.9) * (1.0 - rock); float bare = clamp(max(smoothstep(0.35, 0.70, mk.b + rag * 0.8), trod), 0.0, 1.0) * (1.0 - sand) * (1.0 - rock); float turf = clamp(1.0 - sand - rock - bare, 0.0, 1.0);
	// the sand by the water: dark and shining where the last waves ran, the one that is running now a thin film with its foam before it
	float wet = 0.0; float film = 0.0; float lace = 0.0;
	if (wp.y < 3.5) {
		float w = away(p); float t = tide; float R = run_up(p, t, b); wet = smoothstep(9.0, 5.0, w + rag * 2.0) * (1.0 - rock * 0.4); film = smoothstep(R + 0.05, R - 0.5, w + (c.b - 0.5) * 0.9) * step(w, 12.0); float e = R - w;
		float net = texture(noise_tex, p * 0.42 + vec2(0.0, t * 0.03)).g; lace = film * clamp(exp(-max(e, 0.0) * 2.2) * 1.3 + smoothstep(0.34, 0.60, net + 0.18 * c.b) * exp(-max(e, 0.0) * 0.30) * 0.8, 0.0, 1.0);
	}
	vec3 col = lin(vec3(0.600, 0.520, 0.395)) * (0.82 + 0.36 * a2.b) * sand + lin(vec3(0.400, 0.385, 0.365)) * (0.72 + 0.56 * b.b) * rock + lin(vec3(0.430, 0.355, 0.265)) * (0.76 + 0.48 * b.b) * bare
		+ mix(lin(vec3(0.440, 0.400, 0.255)), lin(vec3(0.560, 0.480, 0.320)), smoothstep(0.30, 0.70, a2.b * 0.5 + b.b * 0.5)) * (0.78 + 0.44 * c.b) * turf;
	// far off the hills are woods, as along that coast: crowns some metres wide, the light on their tops and dark between them; here and there a clearing
	float wood = smoothstep(180.0, 260.0, length(p)) * smoothstep(5.0, 13.0, wp.y + rag * 8.0) * mix(0.55, 1.0, smoothstep(0.30, 0.38, a.b * 0.72 + a2.b * 0.28)) * clamp(turf + bare * 0.8, 0.0, 1.0);
	if (wood > 0.01) { vec2 q = p * 0.034; float h = texture(noise_tex, q).b; n = normalize(n + vec3(texture(noise_tex, q - vec2(0.02, 0.0)).b - texture(noise_tex, q + vec2(0.02, 0.0)).b, 0.0, texture(noise_tex, q - vec2(0.0, 0.02)).b - texture(noise_tex, q + vec2(0.0, 0.02)).b) * 2.6 * wood); col = mix(col, lin(vec3(0.262, 0.268, 0.178)) * mix(0.28, 1.35, smoothstep(0.30, 0.70, h)), wood); }
	vec2 gx = dFdx(p); vec2 gy = dFdy(p); float rough = 0.93; vec3 sl = vec3(0.0); float pk = 1.0 - smoothstep(60.0, 170.0, far);
	if (pk > 0.0) {
		vec3 det = vec3(0.0); vec3 rs = vec3(0.0); float sum = 0.0;
		if (sand > 0.02) { det += photo(1, p, gx, gy) * sand; rs += rise(1, p, gx, gy) * sand; sum += sand; }
		if (rock > 0.02) {      // (a cliff's face: its picture up the wall and not from above)
			vec2 al = normalize(vec2(n.z, -n.x) + vec2(1e-5, 0.0)); vec2 q = vec2(dot(p, al), wp.y); float st = smoothstep(0.80, 0.55, n.y); vec3 r1 = photo(11, p, gx, gy); if (st > 0.01) r1 = mix(r1, photo(11, q, dFdx(q), dFdy(q)), st); det += r1 * rock; if (fine > 0.5) rs += rise(11, p, gx, gy) * rock; sum += rock;
		}
		if (bare > 0.02) { det += mix(photo(8, p, gx, gy), photo(9, p, gx, gy), smoothstep(0.46, 0.62, c.b)) * bare; if (fine > 0.5) rs += rise(8, p, gx, gy) * bare; sum += bare; }
		if (turf > 0.02) { vec2 p2 = vec2(p.x * 0.80 + p.y * 0.60, -p.x * 0.60 + p.y * 0.80) * 0.73 + 3.7; vec3 g = fine > 0.5 ? mix(photo(7, p, gx, gy), photo(7, p2, gx * 0.73, gy * 0.73), smoothstep(0.40, 0.60, b.b)) : photo(7, p, gx, gy); det += g * turf; if (fine > 0.5) rs += rise(7, p, gx, gy) * turf; sum += turf; }
		det /= max(sum, 0.01); col *= mix(vec3(1.0), det, pk * 0.92); rough = mix(rough, clamp(rs.b / max(sum, 0.01) + 0.2, 0.4, 1.0), pk * fine); sl = vec3(rs.rg / max(sum, 0.01) * (1.0 - smoothstep(14.0, 48.0, far)) * (1.0 - film), 0.0);
	}
	// what is left of the last snow, in the lee and among the grass
	float dust = texture(noise_tex, p * 0.83 + 0.4).b * 0.6 + texture(noise_tex, p * 2.7 + 0.1).b * 0.4; float cover = smoothstep(0.535, 0.68, a2.b * 0.42 + b.b * 0.34 + c.b * 0.24) * smoothstep(0.80, 0.95, n.y) * (1.0 - 0.9 * trod) * (1.0 - wet) * (1.0 - 0.6 * sand) * (1.0 - 0.8 * wood);
	float sn = snow * smoothstep(-0.12, 0.42, cover * 1.45 - dust * 1.15); col = mix(col, vec3(0.42, 0.45, 0.50) * (0.80 + 0.34 * c.b), sn * 0.86); sl *= 1.0 - 0.5 * sn;
	col *= mix(1.0, 0.46, wet); rough = mix(rough, 0.30, wet * 0.85); rough = mix(rough, 0.09, film); col = mix(col, vec3(0.62, 0.66, 0.68), lace); rough = mix(rough, 0.8, lace);
	vec3 nw = normalize(n + vec3(sl.x, 0.0, -sl.y)); vec3 LI = dim(vec3(sky, lamp, 0.10 * open)) + others(wp, nw) * open; vec3 em = col * LI;
	if (rough < 0.7) { vec3 rv = reflect(-V, nw); float f = 0.03 + 0.97 * pow(1.0 - max(dot(nw, V), 0.0), 5.0); em += cloud_at(wp, vec3(rv.x, abs(rv.y), rv.z)) * f * (1.0 - rough) + glints(wp, nw, V, max(rough, 0.14), vec3(0.03)) * open; }
	KEY(wp, mix(1.0, open, smoothstep(0.72, 0.96, far / shade_far))) NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz); ALBEDO = albedo_of(col); EMISSION = albedo_of(em); ROUGHNESS = rough; SPECULAR = 0.35; HAZE
}
"""
static func _box(q: Array) -> Vector4: return Vector4(q[0], q[1], float(q[2]) - float(q[0]), float(q[3]) - float(q[1]))
static func land(info: Dictionary) -> ShaderMaterial:
	return _mat("land", LAND % [_head(), WASH, LIT], {"near_map": flat("near"), "near_box": _box(info.near), "shore_map": shore(), "shore_box": _box(info.shore), "span": PackedFloat32Array(SPAN)})

# ---------------- the sea ----------------
## the night sea, the face of this stage: a long swell out of the north-east that steepens on the bar, breaks and runs in as foam
## (the net's corners rise and fall with it), the wind's small waves over it (최종장1's picture of their slopes, three times over),
## and in them every flare drawn down into a long column of light: each light's share of the little faces that are turned just so
## (after Cox and Munk: how the slopes of a sea are spread at a wind of 8 m/s). What the net or a pixel cannot show of the slopes any
## more, far out, is given back as width
const SEA := """
shader_type spatial;
render_mode unshaded, shadows_disabled;
%s
%s
uniform sampler2D sea_tex : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 l_at[8]; uniform vec3 l_col[8]; uniform int l_n = 0; uniform vec3 sky_now = vec3(0.03); uniform float fine = 1.0; uniform vec3 dawn_now = vec3(0.0); uniform vec3 haze_now = vec3(0.02);
varying vec3 wp; varying vec2 tilt; varying float crest;
const vec4 SW[4] = vec4[4](vec4(0.15, 0.989, 0.1162, 0.50), vec4(-0.34, 0.940, 0.1963, 0.30), vec4(0.47, 0.883, 0.3307, 0.17), vec4(-0.10, 0.995, 0.5712, 0.085));      // (which way it goes, how many of it in 6.28 m, how high)
// the breakers: where between two crests a place is (0 on one, growing out to sea), and how high they stand so far from the edge
vec2 comber(vec2 p, float w, float t) { float n = textureLod(noise_tex, p * 0.0031 + 0.2, 0.0).b + 0.35 * textureLod(noise_tex, p * 0.011, 0.0).b; return vec2(fract(log(1.0 + max(w, 0.0) * 0.0095) * 10.5 + t * 0.145 + n * 3.4), 1.15 * smoothstep(1.0, 34.0, w) * smoothstep(105.0, 44.0, w) * (0.45 + 0.75 * textureLod(noise_tex, p * 0.007 + 0.6, 0.0).b)); }
float shape(float s) { return max(exp(-s * 5.5), exp(-(1.0 - s) * 15.0)); }
float high(vec2 p, float t, out float cr) {
	float w = -away(p); float k = smoothstep(4.0, 90.0, w); float h = 0.0; for (int i = 0; i < 4; i++) { float a = dot(p, SW[i].xy) * SW[i].z - sqrt(9.81 * SW[i].z) * t; float s = sin(a); h += SW[i].w * (s + 0.22 * s * abs(s)); }
	vec2 c = comber(p, w, t); cr = shape(c.x) * c.y; return h * k + (cr - 0.16 * c.y) + 0.10 * sin(t * 0.8 + p.x * 0.05) * (1.0 - k);
}
void vertex() {
	vec2 p = VERTEX.xz; float t = tide; float c0; float c1; float e = clamp(length(p) * 0.006, 0.35, 6.0); float h = high(p, t, c0); tilt = vec2(high(p + vec2(e, 0.0), t, c1) - h, high(p + vec2(0.0, e), t, c1) - h) / e; float f = smoothstep(2600.0, 900.0, length(p)); VERTEX.y = h * f; tilt *= f; crest = c0; wp = VERTEX;
}
void fragment() {
	vec2 p = wp.xz; float far = length(VERTEX); vec3 V = normalize(CAMERA_POSITION_WORLD - wp); float t = tide; float w = -away(p);
	vec3 a = texture(sea_tex, p / 151.0 + vec2(-0.004, -0.016) * t).rgb; vec3 b = texture(sea_tex, mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p / 47.0 + vec2(-0.016, -0.026) * t).rgb; vec3 c = texture(sea_tex, mat2(vec2(0.6, -0.8), vec2(0.8, 0.6)) * p / 15.0 + vec2(0.03, -0.055) * t).rgb;
	float k0 = 1.0 - smoothstep(900.0, 2600.0, far); float k1 = 1.0 - smoothstep(260.0, 1100.0, far); float k2 = 1.0 - smoothstep(70.0, 420.0, far); float in_ = smoothstep(-1.0, 40.0, w);
	vec2 s = ((a.rg - 0.5) * 0.78 * k0 + (b.rg - 0.5) * 0.66 * k1 + (c.rg - 0.5) * 0.56 * k2) * (0.45 + 0.55 * in_) + tilt; float s2 = 0.0035 + 0.026 * (0.75 * (1.0 - k0) + 0.60 * (1.0 - k1) + 0.45 * (1.0 - k2));
	vec3 n = normalize(vec3(-s.x, 1.0, -s.y)); float nv = max(dot(n, V), 0.02); float F = 0.02 + 0.98 * pow(1.0 - nv, 5.0); F = min(F, 0.55 + 0.25 * smoothstep(300.0, 2000.0, far));
	// the low sky in it, and what little comes up out of the water
	vec3 r = reflect(-V, n); r.y = abs(r.y); vec2 q = p + r.xz * (440.0 / max(r.y, 0.05)); vec3 sk = sky_now * 0.50 + dawn_now * pow(max(dot(normalize(r.xz + 1e-5), vec2(0.766, -0.643)), 0.0), 6.0) * exp(-r.y * 5.0); vec3 up = sky_now * 0.9; vec3 gl = vec3(0.0); float vy = V.y + 0.035;
	for (int i = 0; i < l_n; i++) {
		vec3 d = l_at[i] - wp; float r2 = dot(d, d); float ir = inversesqrt(r2); vec3 L = d * ir; vec3 e = l_col[i] * (ir * ir); up += e * max(dot(n, L), 0.0);
		vec2 rc = q - l_at[i].xz; float h = max(460.0 - l_at[i].y, 40.0); float sc = dot(rc, rc) + h * h; sk += l_col[i] * (0.035 * h / (sc * sqrt(sc)));
		vec3 H = normalize(L + V); float hy = max(H.y, 0.08); vec2 g = -H.xz / hy - s; float P = exp(-dot(g, g) / s2) / s2; float fr = 0.02 + 0.98 * pow(1.0 - clamp(dot(V, H), 0.0, 1.0), 5.0);
		gl += e * (P * fr * 0.25 / (vy * hy * hy * hy * hy));      // (E F P / 4 cos cos^4; e is E / pi, P holds 1 / pi: they fall out)
	}
	vec3 body = vec3(0.0050, 0.0118, 0.0112) + vec3(0.004, 0.012, 0.010) * smoothstep(60.0, 10.0, w) + vec3(0.006, 0.022, 0.018) * crest; float gm = max(gl.r, max(gl.g, gl.b)); gl *= 1.0 / (1.0 + 0.95 * gm); gl = mix(gl * vec3(1.0, 0.86, 0.62), gl, smoothstep(2.0, 14.0, gm)); vec3 dull = up / (1.0 + 1.4 * max(up.r, max(up.g, up.b))); vec3 col = mix(body * dull, sk, F) + gl;
	// white water: the breakers' faces and the rags they trail, the sheet that runs up the sand, whitecaps out where the wind tears a crest
	float n1 = texture(noise_tex, p * 0.012).b; float n2 = texture(noise_tex, p * 0.10 + vec2(0.0, 0.02) * t).b; float n3 = texture(noise_tex, p * 0.37 - vec2(0.0, 0.05) * t).g; vec2 cb = comber(p, w, t); float broke = smoothstep(52.0, 30.0, w + (n1 - 0.5) * 30.0) * step(0.0, w + 6.0);
	float n4 = texture(noise_tex, p * 1.31 + vec2(0.03, -0.09) * t).b; float rag = smoothstep(0.34, 0.70, n2 * 0.58 + n3 * 0.34 + n4 * 0.26); float roll = broke * (smoothstep(0.90, 0.985, cb.x) + smoothstep(0.10, 0.0, cb.x)) * (0.55 + 0.45 * rag); float trail = broke * exp(-cb.x * 3.2) * rag * 0.85; float sheet = smoothstep(9.0, 0.0, w) * rag * 0.75;
	float cap = smoothstep(0.80, 0.98, a.b * 0.70 + b.b * 0.42) * smoothstep(0.46, 0.62, n1) * k1 * smoothstep(50.0, 90.0, w) * 0.8; float foam = clamp(max(max(roll, trail), max(sheet, cap)), 0.0, 1.0); foam *= 0.35 + 0.65 * fine;
	// the last few metres are a skin of water over wet sand, and one sees the sand through it
	// (the same sand, the same film with the same foam on it as the beach has there: LAND. Else a line showed where the one ends and the other begins)
	float thin = smoothstep(9.0, 0.5, w + (n2 - 0.5) * 5.0) * 0.85; vec3 bed = vec3(0.034, 0.024, 0.015);
	if (w < 9.0) {
		float edge = smoothstep(9.0, 0.0, w); vec4 nb = texture(noise_tex, p * 0.031 + 0.31); vec4 nc = texture(noise_tex, p * 0.17 + 0.7); float e = max(run_up(p, t, nb) + w, 0.0); float net = texture(noise_tex, p * 0.42 + vec2(0.0, t * 0.03)).g;
		foam = mix(foam, clamp(exp(-e * 2.2) * 1.3 + smoothstep(0.34, 0.60, net + 0.18 * nc.b) * exp(-e * 0.30) * 0.8, 0.0, 1.0) * 1.13, smoothstep(0.0, 0.8, edge)); bed = mix(bed, vec3(0.147, 0.107, 0.060) * (0.82 + 0.36 * texture(noise_tex, p * 0.0117 + 0.17).b), edge * edge); thin = max(thin, smoothstep(0.3, 0.9, edge));
	}
	col = mix(col, bed * up + sk * F * 0.6 + gl * 0.5, thin);
	col = mix(col, vec3(0.60, 0.64, 0.66) * up, foam * 0.88);
	col = mix(col, haze_now, smoothstep(1700.0, 2700.0, far));      // (all of it haze before it ends: without, its last row was a line along the sky)
	ALBEDO = albedo_of(col); HAZE
}
"""
static func sea(info: Dictionary) -> ShaderMaterial:
	return _mat("sea", SEA % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL, WASH], {"sea_tex": AirbaseArt.tex("sea"), "shore_map": shore(), "shore_box": _box(info.shore)})

# ---------------- the sky ----------------
## low snow clouds from edge to edge, no moon: seen only by what burns under them. `day`: the first light, low in the east (right of
## the way the guns look), when the night is over
const SKY := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, shadows_disabled;
#else
render_mode unshaded, fog_disabled, cull_front, shadows_disabled;
#endif
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform vec3 l_at[8]; uniform vec3 l_col[8]; uniform int l_n = 0; uniform vec3 sky_now = vec3(0.03); uniform vec3 haze_now = vec3(0.01); uniform float tide = 0.0; uniform float day = 0.0; uniform float fine = 1.0;
varying vec3 dir;
%s
void vertex() {
	dir = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD;
%s}
float heap(vec2 q, float s) {      // (s: how flat one looks along it; the small heaps run into one another far off instead of drawing lines)
	float l = log2(max(s * s * 0.0016, 1e-4)); float a = textureLod(noise_tex, q / 3100.0, max(0.0, l + 0.4)).b; float b = textureLod(noise_tex, q / 1070.0 + 0.37, max(0.0, l + 1.9)).b; float c = textureLod(noise_tex, q / 330.0 + 0.11, max(0.0, l + 3.6)).b; return a * 0.48 + b * 0.33 + c * 0.19;
}
void fragment() {
	vec3 d = normalize(dir); vec3 eye = CAMERA_POSITION_WORLD; float y = max(d.y, 0.0); float s = 1.0 / (y + 0.030); vec2 q = eye.xz + d.xz * (460.0 * s); vec2 go = vec2(1.5, 11.0) * tide;
	float c = heap(q - go, s); float c2 = fine > 0.5 ? heap(q - go + vec2(0.0, 90.0), s) : c; float thick = smoothstep(0.30, 0.72, c); float edge = clamp((c - c2) * 5.0, -0.5, 0.5);
	vec3 e = sky_now * (0.42 + 0.34 * (1.0 - thick)); float base = 430.0 + 90.0 * c;
	for (int i = 0; i < l_n; i++) { vec2 r = q - l_at[i].xz; float h = max(base - l_at[i].y, 40.0); float k = dot(r, r) + h * h; e += l_col[i] * (0.060 * h / (k * sqrt(k))) * (0.62 + 0.46 * thick + 0.7 * edge); }
	// the first light: grey over all of it, and a strip of clear sky low down, orange, where the sun will come
	if (day > 0.0) { float az = dot(normalize(d.xz + 1e-5), vec2(0.766, -0.643)); float low_ = exp(-y * 7.0); vec3 g = vec3(0.10, 0.125, 0.165) * (0.75 + 0.5 * (1.0 - thick)) + vec3(0.95, 0.42, 0.16) * pow(max(az, 0.0), 5.0) * low_ * (0.35 + 0.65 * smoothstep(0.62, 0.40, c)) + vec3(0.30, 0.22, 0.20) * pow(max(az * 0.5 + 0.5, 0.0), 3.0) * low_ * 0.5; e = mix(e, g, day); }
	vec3 col = mix(haze_now, e, smoothstep(0.0, 1.0, exp(-0.055 / max(y, 0.004))));
	ALBEDO = albedo_of(col);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALPHA = 1.0;
#endif
}
"""
static func sky() -> ShaderMaterial:
	var m := _mat("sky", SKY % [Gfx.ALBEDO_GLSL, Gfx.SKY_BACK]); m.render_priority = Gfx.PRIO_SKY; return m

# ---------------- snow on the wind ----------------
## a few hundred flakes in a box that goes with the eye, each coming in again on the other side; seen near by and against a light
const FLAKE := """
shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, depth_draw_never, shadows_disabled, blend_add, fog_disabled;
uniform vec3 l_at[8]; uniform vec3 l_col[8]; uniform int l_n = 0; uniform vec3 sky_now = vec3(0.03); uniform float much = 1.0; uniform float tide = 0.0; varying vec3 tint; varying float fade;
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; const vec3 B = vec3(34.0, 18.0, 34.0); vec3 v = vec3(1.2 + sin(tide * 0.9 + o.y * 3.0) * 1.1, -1.25, 6.2 + cos(tide * 0.7 + o.x * 2.0) * 1.0); vec3 q = o + v * tide; vec3 at = CAMERA_POSITION_WORLD + (fract((q - CAMERA_POSITION_WORLD) / B) - 0.5) * B;
	vec4 c = VIEW_MATRIX * vec4(at, 1.0); float d = length(c.xyz); float s = 0.011 + 0.010 * fract(o.x * 13.7); s = max(s, d * 0.0011); c.xy += VERTEX.xy * s; vec3 e = sky_now * 0.6; for (int i = 0; i < l_n; i++) { vec3 r = l_at[i] - at; float k = dot(r, r); e += l_col[i] / k * (0.30 + 1.5 * pow(max(dot(normalize(r), normalize(at - CAMERA_POSITION_WORLD)), 0.0), 6.0)); }
	tint = e; fade = smoothstep(0.5, 2.5, d) * smoothstep(17.0, 9.0, d) * step(INSTANCE_CUSTOM.x, much) * min(1.0, 0.02 / (d * 0.0011 + 0.011)); VERTEX = c.xyz; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() { float r = length(UV * 2.0 - 1.0); ALBEDO = albedo_of(min(tint, vec3(2.0)) * 0.55) * fade; ALPHA = smoothstep(1.0, 0.2, r); }
"""
static func flakes() -> ShaderMaterial: var m := _mat("flakes", FLAKE % Gfx.ALBEDO_GLSL); m.render_priority = Gfx.PRIO_SHADOW + 3; return m
