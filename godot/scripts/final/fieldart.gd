class_name FieldArt
extends RefCounted
## The base on foot as it is drawn (1.110.0; Store.ST_FIELD; made for the 최종장2 of then, the owner's: "그래 최종장2 그렇게 만들고"): the same air base, walked through, so
## every wall is looked at from an arm's length. tools/field builds and bakes it: the shapes as meshes in the world's own
## places, sixteen photographed surfaces (Poly Haven, CC0) in two sheets, and at every corner of every face the light it gets
## from the sky, from what lies round it and from the lamps (so a room is dark at its back and a canopy's underside has the
## warmth of the yard on it), worked out beforehand and therefore the same at every 그래픽 setting. The sun is the game's own,
## with its live shadow near by; further off its shadow is the baked one too.

const DIR := "res://art/field/"
const HALF := 180.0        # the ground's two pictures reach so far from the middle each way
const FULL := 2.5          # the strongest light a corner's colour can hold (tools/field/bake.py's own)
const LAYERS := 16
static var _m := {}
static var _col: Texture2DArray = null; static var _nor: Texture2DArray = null; static var _fine := -1

## how the place is drawn: 0 at 낮음 and on phones, 2 at 최고 chosen by hand (the thickest grass: a quarter of a picture's work, so where
## Finest's own things are and nowhere else), 1 between. (By the ladder's step: the size of the moon's shadow picture, which this went by
## at first, never changes on a computer, so neither end was ever drawn)
static func grade() -> int: return 0 if Gfx.step <= 0 or World.shadow_map_size < 2048 else 2 if Finest.on else 1
static func low() -> bool: return grade() == 0
## the photographed surfaces, each its own layer: `size` pixels across (1024 as they are; half of it where memory is short), and their relief
static func sheets(low: bool) -> void:
	if _fine == int(low) and _col != null: return
	if _fine >= 0: _m.clear(); _flat.clear()       # (they hold the other grade's pictures: made anew as they are asked for)
	_fine = int(low); _col = _sheet("surfaces", 512 if low else 1024); _nor = _sheet("surfaces_n", 128 if low else 512)
	for k: String in _m: var m: ShaderMaterial = _m[k]; m.set_shader_parameter("surf", _col); m.set_shader_parameter("relief", _nor); m.set_shader_parameter("fine", 0.0 if low else 1.0)
static func _sheet(n: String, size: int) -> Texture2DArray:
	var im: Image = load(DIR + n + ".webp"); var c := im.get_width() / 4; var list: Array[Image] = []
	for i in LAYERS:
		var q := im.get_region(Rect2i(i % 4 * c, i / 4 * c, c, c))
		if size < c: q.resize(size, size, Image.INTERPOLATE_BILINEAR)
		q.generate_mipmaps(); list.push_back(q)
	var t := Texture2DArray.new(); t.create_from_images(list); return t
## a picture of its own, once for all who show it; half as wide where memory is short
static var _flat := {}
static func flat(n: String, mips := true) -> ImageTexture:
	if not _flat.has(n):
		var im: Image = (load(DIR + n + ".webp") as Image).duplicate()
		if low() and im.get_width() > 1024: im.shrink_x2()
		if mips: im.generate_mipmaps()
		_flat[n] = ImageTexture.create_from_image(im)
	return _flat[n]

static func _mat(key: String, code: String, set := {}) -> ShaderMaterial:
	if not _m.has(key):
		var sh := Shader.new(); sh.code = code; var m := ShaderMaterial.new(); m.shader = sh
		if _col == null: sheets(low())
		m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("surf", _col); m.set_shader_parameter("relief", _nor); m.set_shader_parameter("fine", 0.0 if _fine == 1 else 1.0)
		for k: String in set: m.set_shader_parameter(k, set[k])
		for k: String in _told: m.set_shader_parameter(k, _told[k])
		_m[key] = m
	return _m[key]
static func forget() -> void: _m.clear(); _flat.clear(); _col = null; _nor = null; _fine = -1
## a value every one of them reads, those not made yet too
static var _told := {}
static func tell(k: String, v: Variant) -> void:
	_told[k] = v
	for q: String in _m: (_m[q] as ShaderMaterial).set_shader_parameter(k, v)

# ---------------- the light ----------------
## the sun alone lights here as a light does (and a muzzle's flash, a fire); the stage's two sky lights, straight up and down,
## are left out: what they stand for is baked, corner by corner. v_sun: how much of the sun gets here by what was baked
const LIGHT := """
varying float v_sun;
void light() {
	float nl = dot(NORMAL, LIGHT); float at = ATTENUATION;
	if (LIGHT_IS_DIRECTIONAL) { if (abs(dot(LIGHT, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)) > 0.999) nl = 0.0; at *= v_sun; }
	if (nl > 0.0 && at > 0.0) {
		vec3 lc = LIGHT_COLOR / PI * at * nl; DIFFUSE_LIGHT += lc;
		vec3 h = normalize(LIGHT + VIEW); float nh = max(dot(NORMAL, h), 0.0); float nv = max(dot(NORMAL, VIEW), 0.05); float a = max(ROUGHNESS * ROUGHNESS, 0.004); float a2 = a * a;
		float q = nh * nh * (a2 - 1.0) + 1.0; float k = (ROUGHNESS + 1.0) * (ROUGHNESS + 1.0) * 0.125;
		vec3 f0 = mix(vec3(0.08 * SPECULAR_AMOUNT), ALBEDO, METALLIC); vec3 f = f0 + (1.0 - f0) * pow(clamp(1.0 - dot(LIGHT, h), 0.0, 1.0), 5.0);
		SPECULAR_LIGHT += lc * f * min(a2 / (q * q) * 0.25 / ((nl * (1.0 - k) + k) * (nv * (1.0 - k) + k)), 24.0);
	}
}
"""
## what every one of these shaders starts with
const TOP := "uniform float exposure = 1.0;\n" + Gfx.UNSHOW_GLSL + """
render_mode ambient_light_disabled, specular_schlick_ggx;
uniform sampler2DArray surf : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray relief : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sky_tex : filter_linear, repeat_disable;
uniform float fine = 1.0; uniform float shade_far = 60.0;
// a corner's light, out of its two numbers: three bytes of it in the second, how much of the sun gets there in the first's last
// (+ 0.25 and not 0.5: past 2^23 a float has no halves, and q + 0.5 goes to the even neighbour: cloth in the sun became paint)
vec4 light_of(int q, float l) { int i = int(l + 0.25); return vec4(float(i >> 16), float((i >> 8) & 255), float(i & 255), float((q >> 16) & 255)) / 255.0; }
const vec3 UP = vec3(0.678, 0.761, 0.859); const vec3 DOWN = vec3(0.393, 0.375, 0.296); const float FULL = 2.5;
// the relief of a surface, from its picture's slopes (x along u, y up its picture), laid on the face by how u and v run over it
vec3 raised(vec3 n, vec3 v, vec2 t, vec2 s) {
	vec3 px = dFdx(v); vec3 py = dFdy(v); vec2 tx = dFdx(t); vec2 ty = dFdy(t); vec3 a = cross(py, n); vec3 b = cross(n, px);
	vec3 T = a * tx.x + b * ty.x; vec3 B = a * tx.y + b * ty.y; float k = max(dot(T, T), dot(B, B)); if (k <= 0.0) return n;
	return normalize(n + (T * s.x - B * s.y) * inversesqrt(k));
}
// the light as an eye used to the place sees it: what is dark, a room, lifted, so that it is dim and not black
vec3 seen(vec3 e) { return e * (1.0 + 1.7 * exp(-dot(e, vec3(3.2)))); }
vec3 sky_at(vec3 d) {
	float az = atan(d.x, -d.z) * 57.29578; float el = asin(clamp(d.y, -1.0, 1.0)) * 57.29578; float v = 1.0 - pow(clamp((el + 2.0) / 92.0, 0.0, 1.0), 0.7);
	float u = (az + 90.0) / 180.0; float half_ = 0.0; if (u >= 1.0) { u -= 1.0; half_ = 0.5; } else if (u < 0.0) { u += 1.0; half_ = 0.5; }
	return textureLod(sky_tex, vec2(clamp(u, 0.0002, 0.9998), clamp(v, 0.001, 0.999) * 0.5 + half_), 0.0).rgb;
}
"""

# ---------------- what is built ----------------
## walls, floors, roofs, rubble, sacks. Of each corner: the colour it is painted and how sooty it is (COLOR), which surface, what
## kind (0 plain, 1 a window, 2 a lamp, 3 cloth, 4 paint on the ground), how rough, how much metal and how much of the sun comes
## there (CUSTOM0), the light on it (CUSTOM1); each packed into one number (UNPACK; tools/field/build.py's put)
const STONE := """
shader_type spatial;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float inside = 0.0; uniform float by_bake = 1.0; uniform float power = 1.0;      // (by_bake: in a room the sun comes by what was baked alone, and not by the live shadow: where that is laid over the finished picture)
varying flat int layer; varying flat int kind; varying vec2 rm; varying vec4 lit; varying vec3 wp; varying vec3 wn;
%s
void vertex() {
	int q = int(CUSTOM0.x + 0.25); kind = q & 7; layer = (q >> 3) & 15; rm = vec2(float((q >> 7) & 63) / 42.0, float((q >> 13) & 7) / 7.0); lit = light_of(q, CUSTOM1.x); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL;
	if (kind == 4) VERTEX += (CAMERA_POSITION_WORLD - VERTEX) * 0.0012;     // (paint: a hair nearer, however far off it is)
}
void fragment() {
	vec3 n = normalize(wn); vec3 V = normalize(CAMERA_POSITION_WORLD - wp); vec3 LI = seen(lit.rgb * lit.rgb * FULL); float far = length(VERTEX); float nk = 1.0 - smoothstep(12.0, 40.0, far);
	vec3 base = lin(COLOR.rgb); vec3 em = vec3(0.0); float rough = 0.9; float metal = rm.y; float spec = 0.4; vec3 nn = NORMAL; float nv = clamp(dot(V, n), 0.0, 1.0);
	bool lies = abs(n.y) > 0.6; vec2 al = normalize(vec2(n.z, -n.x) + vec2(1e-5, 0.0)); vec2 w = lies ? wp.xz : vec2(dot(wp.xz, al), wp.y);      // (along the face)
	vec4 b = texture(noise_tex, w * 0.29 + 0.3);
	if (kind == 1) {          // a window: the room behind it, its blind, the sky in the pane
		float id = rm.x / 1.5; vec3 rt = vec3(n.z, 0.0, -n.x); vec3 d = vec3(dot(-V, rt), -V.y, max(dot(V, n), 0.02)); vec3 R = vec3(4.4, 2.9, 4.2);
		vec3 p = vec3(mod(dot(wp, rt), R.x), clamp(mod(wp.y - 0.3, 3.3), 0.0, R.y), 0.0); vec3 iv = 1.0 / (d + vec3(d.x < 0.0 ? -1e-4 : 1e-4, d.y < 0.0 ? -1e-4 : 1e-4, 1e-4));
		vec3 t = (vec3(d.x > 0.0 ? R.x : 0.0, d.y > 0.0 ? R.y : 0.0, R.z) - p) * iv; float q = min(t.x, min(t.y, t.z)); vec3 h = p + d * q;
		vec3 c = q == t.z ? vec3(0.42, 0.41, 0.36) : (q == t.y ? (d.y > 0.0 ? vec3(0.60, 0.60, 0.57) : vec3(0.17, 0.16, 0.14)) : vec3(0.38, 0.37, 0.33));
		float box_ = q == t.z ? step(h.y, 0.9 + 0.9 * step(0.45, fract(h.x * 0.31 + id * 7.0))) * step(0.18, fract(h.x * 0.62 + id * 3.0)) : 0.0; c = mix(c, vec3(0.13, 0.12, 0.11), box_ * 0.75);
		vec3 room = c * LI * (0.42 * exp(-h.z * 0.55) + 0.035); if (id > 0.86) room += c * vec3(0.55, 0.52, 0.43) * power;
		float down = id < 0.32 ? 0.0 : (id < 0.68 ? 0.22 + 0.5 * fract(id * 17.0) : 0.93); float sl = UV.y * 27.0; float fw = fwidth(sl);
		if (UV.y > 1.0 - down) { float s = mix(0.5 + 0.5 * smoothstep(0.0, 0.8, fract(sl)), 0.78, smoothstep(0.25, 0.7, fw)); room = mix(room, vec3(0.47, 0.465, 0.42) * LI * s, 1.0 - 0.7 * smoothstep(0.86, 0.94, fract(sl)) * (1.0 - smoothstep(0.25, 0.7, fw))); }
		vec3 r = reflect(-V, n); r.xy += (texture(noise_tex, wp.xy * 0.13 + wp.z * 0.13).bg - 0.5) * 0.035; r = normalize(r); float fr = 0.045 + 0.955 * pow(1.0 - nv, 5.0);
		vec3 env = r.y > 0.012 ? unshow(sky_at(r)) : vec3(0.17, 0.175, 0.125); env = mix(vec3(0.10, 0.105, 0.075), env, smoothstep(0.02, 0.14, r.y + (b.b - 0.5) * 0.10));      // (trees and roofs stand before the sky's foot)
		float dirt = smoothstep(0.45, 0.8, b.b * 0.7 + (1.0 - UV.y) * 0.3); em = mix(room * 0.86, env, fr + 0.10) + LI * vec3(0.30, 0.27, 0.22) * dirt * 0.10; base = vec3(0.012); rough = 0.07; metal = 0.0; spec = 0.5;
	} else if (kind == 2) {   // a lamp: burning if its roughness says so
		em = base * (rm.x > 0.5 ? 2.6 * power : 0.0) + base * LI * 0.5; base *= 0.3; rough = 0.3;
	} else {
		vec4 t = texture(surf, vec3(UV, float(layer))); vec4 a = texture(noise_tex, w * 0.043); vec3 r = texture(relief, vec3(UV, float(layer))).rgb; bool wall = !lies && inside < 0.5;
		base *= 4.0 * t.rgb * t.rgb; base *= 0.80 + 0.24 * a.b + 0.16 * b.b;
		if (wall) {
			float run = smoothstep(0.50, 0.78, texture(noise_tex, vec2(w.x * 0.11, w.y * 0.011 + 0.3)).b * 0.5 + texture(noise_tex, vec2(w.x * 0.63 + 0.2, w.y * 0.03)).b * 0.5);      // the rain's streaks; earth splashed up at the foot
			base = mix(base, base * vec3(0.58, 0.575, 0.55), run * (layer < 4 ? 0.62 : 0.3)); base = mix(base, base * vec3(0.60, 0.52, 0.42), exp(-max(wp.y, 0.0) * 2.4) * (0.35 + 0.65 * b.b));
		}
		rough = clamp(rm.x * (0.30 + 0.75 * r.b), 0.08, 1.0);
		if (layer >= 12 && layer <= 13) { float rust = smoothstep(0.62, 0.76, b.b * 0.6 + a.b * 0.2 + t.g * 0.25); base = mix(base, lin(vec3(0.34, 0.225, 0.155)) * (0.6 + 0.8 * t.g), rust * 0.8); metal *= 1.0 - rust; rough = mix(rough, 0.92, rust); }
		if (kind == 4) base = mix(vec3(0.085, 0.085, 0.082) * 4.0 * t.g * t.g, base, smoothstep(0.30, 0.52, b.b * 0.45 + t.g * 0.55) * 0.9);
		float so = COLOR.a > 0.004 ? smoothstep(0.22, 0.80, COLOR.a + (b.b - 0.5) * 0.8 + (a.b - 0.5) * 0.4) : 0.0; base = mix(base, vec3(0.013, 0.012, 0.0115), so * 0.94); rough = mix(rough, 0.96, so); metal *= 1.0 - so;
		if (fine > 0.5) nn = normalize(mix(NORMAL, raised(NORMAL, VERTEX, UV, (r.rg - 0.5) * 2.0), nk));
		vec3 rv = reflect(-V, normalize((INV_VIEW_MATRIX * vec4(nn, 0.0)).xyz)); vec3 f0 = mix(vec3(0.035), base, metal); vec3 f = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
		vec3 env = mix(vec3(0.20, 0.20, 0.16), mix(vec3(0.95, 1.0, 1.05), vec3(0.42, 0.60, 0.92), clamp(rv.y * 1.6, 0.0, 1.0)), smoothstep(-0.12 - rough * 0.5, 0.12 + rough * 0.5, rv.y));
		em = base * (1.0 - metal) * LI + env * f * clamp(dot(LI, vec3(0.45)), 0.0, 1.0) * (1.0 - 0.55 * rough);
	}
	v_sun = mix(1.0, lit.a, max(smoothstep(0.72, 0.96, far / shade_far), inside * by_bake)); if (inside > 0.5) v_sun *= smoothstep(0.0, 0.03, lit.a); NORMAL = nn;
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; EMISSION = albedo_of(em); HAZE
}
"""
static func stone(inside := false) -> ShaderMaterial:
	var code := STONE % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + TOP, LIGHT]
	# (inside a room the baked shade is all there is where the stage's shadow is a layer over the picture: it would darken what is dark already)
	if inside and not Gfx.fplus: code = code.replace("shader_type spatial;", "shader_type spatial;\nstencil_mode write, compare_always, 2;")
	return _mat("stone%s" % inside, code, {"sky_tex": AirbaseArt.tex("sky"), "inside": 1.0 if inside else 0.0, "by_bake": 0.0 if Gfx.fplus else 1.0})

# ---------------- signs, and marks left on walls ----------------
const SIGN := """
shader_type spatial;
%s
uniform sampler2D sign_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform float power = 1.0;
varying vec4 lit; varying float glow;
%s
void vertex() { int q = int(CUSTOM0.x + 0.25); lit = light_of(q, CUSTOM1.x); glow = float(q & 1); VERTEX += (CAMERA_POSITION_WORLD - VERTEX) * 0.0012; }
void fragment() {
	vec4 t = texture(sign_tex, UV); vec3 c = lin(t.rgb); vec3 LI = seen(lit.rgb * lit.rgb * FULL); float far = length(VERTEX);
	v_sun = mix(1.0, lit.a, smoothstep(0.72, 0.96, far / shade_far)); ALBEDO = albedo_of(c * (1.0 - glow)); EMISSION = albedo_of(c * LI * (1.0 - glow) + c * glow * 1.5 * power); ROUGHNESS = 0.7; SPECULAR = 0.35; %s HAZE
}
"""
static func sign(soft: bool) -> ShaderMaterial:
	var m := _mat("sign%s" % soft, SIGN % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + TOP, LIGHT, "ALPHA = t.a;" if soft else "ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = 0.5;"], {"sign_tex": flat("signs")})
	if soft: m.render_priority = Gfx.PRIO_SHADOW + 1
	return m

## a flag in the wind: a net of points from the pole outwards (UV.x), its picture one of the signs'
const FLAG := """
shader_type spatial;
%s
render_mode cull_disabled;
uniform sampler2D sign_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform vec4 cell;
varying vec3 wn; varying float leafy;
%s
void vertex() {
	float x = UV.x; float a = x * 6.4 - TIME * 5.0 + UV.y * 0.9; float b = x * 14.0 - TIME * 8.3 - UV.y * 2.2; float s = length(MODEL_MATRIX[0].xyz);
	VERTEX.z += (0.105 * sin(a) + 0.028 * sin(b)) * x; VERTEX.y -= 0.085 * x * x - 0.018 * x * sin(a * 0.7 + 1.0); VERTEX.x *= 0.965;
	float dz = 0.105 * sin(a) + 0.028 * sin(b) + x * (0.67 * cos(a) + 0.39 * cos(b)); wn = normalize(mat3(MODEL_MATRIX) * normalize(vec3(-dz, 0.10 * cos(a) * x, 1.0))); leafy = 0.75; UV = cell.xy + cell.zw * (0.004 + 0.992 * UV);
}
void fragment() {
	vec3 n = normalize(wn); if (dot(n, normalize(CAMERA_POSITION_WORLD - (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz)) < 0.0) n = -n;
	vec3 c = lin(texture(sign_tex, UV).rgb) * 0.92; v_sun = 1.0; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ALBEDO = albedo_of(c); EMISSION = albedo_of(c * seen(mix(DOWN, UP, n.y * 0.5 + 0.5))); ROUGHNESS = 0.9; SPECULAR = 0.1; HAZE
}
"""
static func flag(cell: Array) -> ShaderMaterial: return _mat("flag", FLAG % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + TOP, LEAFLIGHT], {"sign_tex": flat("signs"), "cell": Vector4(cell[0], cell[1], cell[2], cell[3])})
## the net it is drawn on, 1 long and two thirds high, hung from its upper corner at the pole
static func flag_net() -> ArrayMesh:
	var nx := 26; var ny := 10; var vs := PackedVector3Array(); var uv := PackedVector2Array(); var ns := PackedVector3Array(); var ix := PackedInt32Array()
	for j in ny + 1: for i in nx + 1: var q := Vector2(float(i) / nx, float(j) / ny); vs.push_back(Vector3(q.x, -q.y * 0.667, 0)); uv.push_back(q); ns.push_back(Vector3.BACK)
	for j in ny: for i in nx: var a := j * (nx + 1) + i; ix.append_array([a, a + 1, a + nx + 2, a, a + nx + 2, a + nx + 1])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.custom_aabb = AABB(Vector3(-0.1, -0.9, -0.3), Vector3(1.2, 1.1, 0.6)); return m

# ---------------- things that stand and lie about ----------------
## each a photographed model, made light (tools/field/props.py), drawn many at a time: of each one the light where it stands, from
## above (INSTANCE_CUSTOM, with the sun) and from the sides (COLOR), and at its corners what it takes from itself (COLOR.a)
const PROP := """
shader_type spatial;
%s
uniform sampler2D prop_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D prop_nor : filter_linear_mipmap, repeat_disable; uniform float by_bake = 0.0;
varying vec4 up; varying vec4 side; varying float ny;
%s
void vertex() { up = INSTANCE_CUSTOM; side = COLOR; ny = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
void fragment() {
	vec3 c = lin(texture(prop_tex, UV).rgb); vec3 r = texture(prop_nor, UV).rgb; float far = length(VERTEX); float nk = 1.0 - smoothstep(8.0, 26.0, far);
	vec3 LI = seen(mix(side.rgb * side.rgb * (0.70 + 0.30 * min(ny + 1.0, 1.0)), up.rgb * up.rgb, clamp(ny, 0.0, 1.0)) * FULL) * side.a;
	if (fine > 0.5) NORMAL = normalize(mix(NORMAL, raised(NORMAL, VERTEX, UV, (r.rg - 0.5) * 2.0), nk));
	v_sun = mix(1.0, up.a, max(smoothstep(0.72, 0.96, far / shade_far), by_bake)); ALBEDO = albedo_of(c); EMISSION = albedo_of(c * LI); ROUGHNESS = clamp(r.b, 0.12, 1.0); SPECULAR = 0.45; HAZE
}
"""
## (inside: what stands in a room where the stage's shadow is a layer over the picture, for the reason stone() gives)
static func prop(inside := false) -> ShaderMaterial:
	var code := PROP % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + TOP, LIGHT]
	if inside: code = code.replace("shader_type spatial;", "shader_type spatial;\nstencil_mode write, compare_always, 2;")
	return _mat("prop%s" % ("_in" if inside else ""), code, {"prop_tex": flat("props"), "prop_nor": flat("props_n"), "by_bake": 1.0 if inside else 0.0})

# ---------------- the fence's wire ----------------
## chain link: two sets of thin lines across one another, reckoned from where on the panel (in metres) a point is, and as far off as
## the meshes run together no more than a grey veil
const WIRE := """
shader_type spatial;
%s
render_mode cull_disabled, depth_draw_never;
varying vec4 lit;
%s
float lines(float x) { float w = 0.062; float f = fwidth(x); float d = clamp(w, f, 0.5); float g = 1.0 - abs(fract(x) * 2.0 - 1.0); float aa = f * 1.5; return mix(smoothstep(d + aa, d - aa, g) * clamp(w / d, 0.0, 1.0), w, clamp(f * 2.0 - 1.0, 0.0, 1.0)); }
void vertex() { lit = light_of(int(CUSTOM0.x + 0.25), CUSTOM1.x); }
void fragment() {
	vec2 q = UV / 0.0707; float a = lines(q.x + q.y); float b = lines(q.x - q.y); vec3 c = lin(COLOR.rgb); vec3 LI = seen(lit.rgb * lit.rgb * FULL); float far = length(VERTEX);
	v_sun = mix(1.0, lit.a, smoothstep(0.72, 0.96, far / shade_far)); ALBEDO = albedo_of(c); EMISSION = albedo_of(c * LI); ROUGHNESS = 0.6; SPECULAR = 0.4; ALPHA = 1.0 - (1.0 - a) * (1.0 - b); HAZE
}
"""
static func wire() -> ShaderMaterial: var m := _mat("wire", WIRE % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + TOP, LIGHT]); m.render_priority = Gfx.PRIO_SHADOW + 2; return m

# ---------------- what grows ----------------
## leaves let some of the sun through: seen against it they glow
const LEAFLIGHT := """
varying float v_sun;
void light() {
	float nl = dot(NORMAL, LIGHT); float at = ATTENUATION;
	if (LIGHT_IS_DIRECTIONAL) { if (abs(dot(LIGHT, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)) > 0.999) at = 0.0; at *= v_sun; }
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * at * (max(nl, 0.0) * (1.0 - 0.3 * leafy) + leafy * (0.34 * max(-nl, 0.0) + 0.22 * pow(clamp(dot(-LIGHT, VIEW), 0.0, 1.0), 4.0)));
	//@sheen
}
"""
## the trees near by and the clipped hedges (tools/field/plants.py): photographed needles and leaves on cards, bark. Of each corner the
## colour, with what the tree takes of its own light, and how much the wind moves it (COLOR.a; nought: bark, and a hedge's heart)
const LEAF := """
shader_type spatial;
%s
render_mode cull_disabled%s;
uniform sampler2D leaf_tex : filter_linear_mipmap_anisotropic, repeat_disable;
varying vec3 wn; varying float leafy;
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); leafy = step(0.09, COLOR.a);
	float t = TIME * 1.3 + o.x * 0.31 + o.z * 0.17; vec3 w = mat3(MODEL_MATRIX) * VERTEX; float g = COLOR.a * COLOR.a;
	VERTEX += (vec3(sin(t) + 0.5 * sin(t * 2.3 + w.y), 0.0, 0.7 * cos(t * 0.8)) * 0.030 + vec3(sin(t * 4.1 + w.x * 3.0), sin(t * 5.3 + w.z * 3.0), cos(t * 4.7 + w.y * 3.0)) * 0.010) * g / max(length(MODEL_MATRIX[1].xyz), 0.01);
}
void fragment() {
	vec4 t = texture(leaf_tex, UV); vec2 px = UV * vec2(2048.0, 1024.0); float lod = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px))))); vec3 n = normalize(wn);
	vec3 c = lin(t.rgb) * COLOR.rgb; vec3 LI = seen(mix(DOWN, UP, n.y * 0.5 + 0.5)); v_sun = 1.0; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = albedo_of(c); EMISSION = albedo_of(c * LI); ROUGHNESS = 1.0; SPECULAR = 0.0; ALPHA = clamp(t.a * (1.0 + lod * 0.24), 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = 0.42; %s HAZE
}
"""
## (stay: in the picture OpenGL lays its shadows from, a leaf takes none: it would be dark or light card by card)
static func _leafy(code: String) -> String: return code if Gfx.fplus else code.replace("shader_type spatial;", "shader_type spatial;\nstencil_mode write, compare_always, 2;")
static func leaf() -> ShaderMaterial:
	return _mat("leaf", _leafy(LEAF % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + TOP, ", alpha_to_coverage" if Gfx.fplus else "", LEAFLIGHT, "ALPHA_ANTIALIASING_EDGE = 0.32; ALPHA_TEXTURE_COORDINATE = px;" if Gfx.fplus else ""]), {"leaf_tex": flat("plants")})
## the same trees from further off, each a picture that turns to you (as 최종장1's, AirbaseArt.TREE): those that have a near one (INSTANCE_CUSTOM.a)
## are not drawn while that is
static func trees(from: float) -> ShaderMaterial:
	var code := AirbaseArt.TREE.replace("float s = length(MODEL_MATRIX[1].xyz);", "float s = length(MODEL_MATRIX[1].xyz); if (INSTANCE_CUSTOM.a > 0.5 && distance(CAMERA_POSITION_WORLD, o + vec3(0.0, 0.49 * s, 0.0)) < near_by) s = 0.0;").replace("varying vec3 cs;", "uniform float near_by = 0.0; varying vec3 cs;")
	assert(code != AirbaseArt.TREE); return _mat("trees", code % [Gfx.ALBEDO_GLSL, AirbaseArt.HEAD], {"tree_tex": flat("trees"), "near_by": from})

## a tree's shadow where it must cost little: its picture on two cards (Field._crossed), which nobody sees
static func trees_shade() -> ShaderMaterial: return _mat("trees_shade", "shader_type spatial; render_mode cull_disabled, unshaded; uniform sampler2D tree_tex : filter_linear_mipmap, repeat_disable; void fragment() { ALBEDO = vec3(0.0); ALPHA = texture(tree_tex, UV).a; ALPHA_SCISSOR_THRESHOLD = 0.4; }", {"tree_tex": flat("trees")})

## tufts of grass and weeds. One and the same square of them is laid all over the base (Field._grass), and each tuft, by the map of what
## grows where (tools/field/plants.py's grow), by the land's height and by chance, is there or not, is one kind or another, taller at a
## wall's foot, greener or drier as the ground is there: it takes the ground's own colour (AirbaseArt.GROUND's grass) and the light
## baked on it, and shrinks into it further off. INSTANCE_CUSTOM: four numbers by chance
## a tuft has the lawn's own sheen (LIGHT), half of it: with the sun before you the lawn is pale with it, and tufts without any stood
## about on it as dark spots. (In the grass's shader alone: a varying that a shader does not write makes it black in the light renderer)
const SHEEN := """if (nl > 0.0 && sheen.g > 0.0) {
		vec3 h = normalize(LIGHT + VIEW); float nh = max(dot(NORMAL, h), 0.0); float nv = max(dot(NORMAL, VIEW), 0.05); float a = ROUGHNESS * ROUGHNESS; float a2 = a * a; float q = nh * nh * (a2 - 1.0) + 1.0; float k = (ROUGHNESS + 1.0) * (ROUGHNESS + 1.0) * 0.125;
		float f = 0.0176 + 0.9824 * pow(clamp(1.0 - dot(LIGHT, h), 0.0, 1.0), 5.0); SPECULAR_LIGHT += sheen * LIGHT_COLOR / PI * at * nl * f * a2 / (q * q) * 0.25 / ((nl * (1.0 - k) + k) * (nv * (1.0 - k) + k));
	}"""
const GRASS := """
shader_type spatial;
%s
render_mode cull_disabled%s;
uniform sampler2D leaf_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D light_map : filter_linear, repeat_disable; uniform sampler2D grow_map : filter_linear, repeat_disable; uniform sampler2D land_map : filter_linear, repeat_disable; uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float reach = 40.0; uniform float lawn = 1.0;      // (lawn 0: only where it stands tall; the few tufts 낮음 can afford on a mown lawn look like cabbages)
varying vec3 wn; varying vec4 lt; varying vec3 dye; varying float leafy; varying float foot; varying float wide; varying float own; varying vec3 sheen;
const vec4 CELL[9] = vec4[9](vec4(512.0, 512.0, 256.0, 256.0), vec4(768.0, 512.0, 256.0, 256.0), vec4(1024.0, 512.0, 256.0, 256.0), vec4(512.0, 768.0, 256.0, 256.0), vec4(768.0, 768.0, 256.0, 256.0), vec4(1024.0, 768.0, 256.0, 256.0), vec4(1280.0, 512.0, 384.0, 512.0), vec4(1664.0, 512.0, 384.0, 256.0), vec4(1664.0, 768.0, 384.0, 256.0));
const vec4 KIND[7] = vec4[7](vec4(0.37, 0.155, 0.0, 1.0), vec4(0.34, 0.125, 1.0, 2.0), vec4(0.38, 0.175, 3.0, 2.0), vec4(0.35, 0.140, 4.0, 5.0), vec4(0.54, 0.64, 6.0, 6.0), vec4(0.40, 0.20, 7.0, 7.0), vec4(0.36, 0.22, 8.0, 8.0));
%s
float high(vec2 p) { return textureLod(land_map, (p + 180.0) / 360.0, 0.0).r; }
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec2 at_ = (o.xz + 180.0) / 360.0; vec3 p3 = fract(vec3(o.xzx) * vec3(0.1031, 0.1030, 0.0973)); p3 += dot(p3, p3.yzx + 33.33); vec3 r = fract((p3.xxy + p3.yzz) * p3.zyx); vec4 gw = textureLod(grow_map, at_, 0.0);
	vec4 a = textureLod(noise_tex, o.xz * 0.0041, 0.0); vec4 a2 = textureLod(noise_tex, o.xz * 0.0117 + 0.17, 0.0); vec4 b = textureLod(noise_tex, o.xz * 0.023 + 0.31, 0.0); vec4 c = textureLod(noise_tex, o.xz * 0.17 + 0.7, 0.0);
	o.y = high(o.xz); float d = distance(CAMERA_POSITION_WORLD, o); vec3 up = normalize(vec3(high(o.xz - vec2(0.7, 0.0)) - high(o.xz + vec2(0.7, 0.0)), 1.4, high(o.xz - vec2(0.0, 0.7)) - high(o.xz + vec2(0.0, 0.7))));
	// what it is
	float dry = smoothstep(0.42, 0.66, a2.b * 0.5 + b.b * 0.5) + (INSTANCE_CUSTOM.g - 0.5) * 0.5; int k = dry > 0.62 ? (r.z < 0.5 ? 2 : 3) : (r.z < 0.5 ? 0 : 1); float w = gw.g; own = 0.0;
	if (r.y < 0.004 + 0.30 * w * w) { k = 4; own = 1.0; } else if (r.y < 0.014 + 0.40 * w * w) { k = 5; own = 1.0; } else if (r.y < 0.022 + 0.48 * w * w) { k = 6; own = 1.0; }
	vec4 kd = KIND[k]; float ci = int(COLOR.r * 2.0 + 0.5) == 1 ? kd.w : kd.z; vec4 q = CELL[int(ci + 0.5)]; own = step(5.5, ci); float lush = smoothstep(0.30, 0.70, c.b * 0.6 + b.g * 0.4);
	float s = step(r.x, gw.r * (0.30 + 0.80 * lush) * lawn + 0.5 * w) * step(0.06, gw.r) * smoothstep(reach, reach * 0.78, d + r.z * reach * 0.50) * (0.62 + 0.70 * INSTANCE_CUSTOM.b) * (0.85 + 0.30 * lush + 0.35 * w * (1.0 - own));
	// the ground's own colour there
	vec3 col = mix(lin(vec3(0.300, 0.350, 0.185)), lin(vec3(0.415, 0.435, 0.250)), smoothstep(0.20, 0.80, a.b * 0.42 + a2.b * 0.33 + b.b * 0.15 + c.b * 0.10));
	col = mix(col, lin(vec3(0.485, 0.450, 0.305)), smoothstep(0.50, 0.80, a2.b * 0.35 + b.b * 0.30 + c.b * 0.20 + a.g * 0.15) * 0.42) * (0.80 + 0.40 * c.b);
	lt = textureLod(light_map, at_, 0.0); dye = (own > 0.5 ? vec3(0.95) : col / 0.20) * (0.92 + 0.36 * INSTANCE_CUSTOM.a) * (1.0 - 0.75 * smoothstep(0.1, 0.6, lt.b));
	foot = UV.y; wide = UV.x * 2.0 - 1.0; float t = TIME * 1.9 + o.x * 0.8 + o.z * 0.5; vec3 v = mat3(MODEL_MATRIX) * (VERTEX * vec3(kd.x, kd.y, kd.x)) * s; v.y -= dot(up.xz, v.xz) / up.y;
	v.xz += vec2(sin(t) + 0.4 * sin(t * 2.7), cos(t * 0.9)) * 0.022 * UV.y * UV.y * (0.5 + kd.y * 2.0) * s; wn = up; leafy = 0.22;
	UV = (q.xy + 2.0 + (q.zw - 4.0) * vec2(UV.x, 1.0 - UV.y)) / vec2(2048.0, 1024.0); VERTEX = (VIEW_MATRIX * vec4(o + v, 1.0)).xyz; NORMAL = (VIEW_MATRIX * vec4(up, 0.0)).xyz;
}
void fragment() {
	vec4 t = texture(leaf_tex, UV); vec2 px = UV * vec2(2048.0, 1024.0); float lod = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px)))));
	vec3 c = lin(t.rgb) * dye * mix(0.50 + 0.38 * smoothstep(5.0, 20.0, length(VERTEX)), 1.12, smoothstep(0.0, 0.7, foot)); vec3 LI = seen(mix(DOWN, UP, 0.5 + 0.5 * wn.y) * min(lt.r * 2.0, 1.06)); v_sun = %s; NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	float stem = 1.0 - smoothstep(0.0, 0.16, abs(wide) - 0.40 - foot * 2.2 + 0.22 * abs(fract(wide * 6.5 + own * 0.3) - 0.5));      // (a tuft comes out of the ground narrower than it is: no straight card's foot to be seen)
	ALBEDO = albedo_of(c); EMISSION = albedo_of(c * LI); ROUGHNESS = 0.93; SPECULAR = 0.0; sheen = vec3(0.50, 0.52, 0.34) * (1.0 - own) * smoothstep(0.0, 0.9, foot); ALPHA = clamp(t.a * (1.0 + lod * 0.24), 0.0, 1.0) * stem; ALPHA_SCISSOR_THRESHOLD = 0.42; %s HAZE
}
"""
static func grass(reach: float) -> ShaderMaterial:
	var code := (GRASS % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + TOP + "render_mode skip_vertex_transform;\n", ", alpha_to_coverage" if Gfx.fplus else "", LEAFLIGHT.replace("//@sheen", SHEEN), "mix(1.0, lt.g, smoothstep(0.72, 0.96, length(VERTEX) / shade_far))" if Gfx.fplus else "lt.g", "ALPHA_ANTIALIASING_EDGE = 0.32; ALPHA_TEXTURE_COORDINATE = px;" if Gfx.fplus else ""]).replace("shader_type spatial;", "shader_type spatial;\nstencil_mode write, compare_always, %d;" % MoonShadow.GRASS)
	return _mat("grass%d" % int(reach), code, {"leaf_tex": flat("plants"), "light_map": flat("light"), "grow_map": flat("grow", false), "land_map": ImageTexture.create_from_image(load(DIR + "land.res")), "reach": reach, "lawn": 0.0 if low() else 1.0})
## a tuft's three cards, 1 wide and 1 high; which of them it is in COLOR.r (0, a half, 1)
static func tuft() -> ArrayMesh:
	var vs := PackedVector3Array(); var uv := PackedVector2Array(); var col := PackedColorArray(); var ns := PackedVector3Array(); var ix := PackedInt32Array()
	for i in 3:
		var a: float = PI * i / 3.0 + [0.10, -0.14, 0.05][i]; var s := Vector3(cos(a), 0, sin(a)) * 0.5; var up: Vector3 = Vector3(0, 1, 0) + Vector3(-sin(a), 0, cos(a)) * float([0.34, -0.28, 0.20][i]); var o := i * 4
		for q: Array in [[-1.0, 0.0], [1.0, 0.0], [1.0, 1.0], [-1.0, 1.0]]: vs.push_back(s * q[0] + up * q[1] - Vector3(0, 0.04, 0)); uv.push_back(Vector2(q[0] * 0.5 + 0.5, q[1])); col.push_back(Color(i * 0.5, 0, 0)); ns.push_back(Vector3.UP)
		ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_COLOR] = col; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

# ---------------- the ground ----------------
## the base's own ground (AirbaseArt.GROUND: runway, taxiway, apron, roads, fields, beach), and over it, where you walk, what the
## two pictures say lies there, the photographed surfaces and the baked light
const G_DEFS := """
uniform sampler2D cover_map : filter_linear, repeat_disable, hint_default_black; uniform sampler2D light_map : filter_linear_mipmap, repeat_disable; const float HALF = 180.0;
uniform float span[16];
vec3 photo(int l, vec2 q, vec2 gx, vec2 gy) { float s = 1.0 / span[l]; vec3 t = textureGrad(surf, vec3(q * s, float(l)), gx * s, gy * s).rgb; return 4.0 * t * t; }
vec3 rise(int l, vec2 q, vec2 gx, vec2 gy) { float s = 1.0 / span[l]; vec3 r = textureGrad(relief, vec3(q * s, float(l)), gx * s, gy * s).rgb; return vec3((r.rg - 0.5) * 2.0, r.b); }
"""
const G_PAVE := """
	vec2 bx = (p + HALF) / (2.0 * HALF); bool here = max(abs(p.x), abs(p.y)) < HALF; vec4 cv = here ? texture(cover_map, bx) * 2.0 - 1.0 : vec4(-1.0); float rag = (c.b - 0.5) * 0.5 + (d.b - 0.5) * 0.12;
	float wa = edge(cv.r, 0.03); float wc = edge(cv.g, 0.03); float wt = edge(cv.a, 0.03); float wd = smoothstep(-0.35, 0.35, cv.b + rag * 1.4) * step(-0.95, cv.b); float old = pave;
	pc = mix(pc, lin(vec3(0.505, 0.435, 0.325)) * (0.78 + 0.44 * b.b), wd * (1.0 - pave)); float earthy = wd * (1.0 - pave); pave = max(pave, wd);
	pc = mix(pc, lin(vec3(0.345, 0.345, 0.34)) * (0.84 + 0.32 * b.b), wa); pave = max(pave, wa); pc = mix(pc, lin(vec3(0.575, 0.565, 0.525)) * (0.84 + 0.32 * b.b), wc); pave = max(pave, wc); pc = mix(pc, lin(vec3(0.52, 0.485, 0.43)) * (0.86 + 0.28 * b.b), wt); pave = max(pave, wt);
	earthy *= (1.0 - wa) * (1.0 - wc) * (1.0 - wt); float black = max(wa, max(rd, max(on * (1.0 - step(180.0, 0.0)), 0.0)) * (1.0 - wc)) * (1.0 - wt); black *= 1.0 - wc;
"""
const G_END := """
	vec4 lt = here ? texture(light_map, bx) : vec4(0.5, 1.0, 0.0, 0.0); vec2 gx = dFdx(p); vec2 gy = dFdy(p); vec2 sl = vec2(0.0);
	float dug = smoothstep(0.12, 0.60, lt.a + rag * 0.5 * step(0.01, lt.a)); float burnt2 = smoothstep(0.14, 0.72, lt.b + rag * 0.7 * step(0.01, lt.b));
	col = mix(col, lin(vec3(0.47, 0.395, 0.295)) * (0.75 + 0.5 * c.b), dug * 0.9);
	float pk = 1.0 - smoothstep(50.0, 110.0, far);
	if (pk > 0.0) {
		float ge = clamp(max(max(dug, earthy * (1.0 - dug)), top), 0.0, 1.0); float gp = clamp(pave - earthy, 0.0, 1.0) * (1.0 - dug) * (1.0 - top); float gg = clamp(1.0 - ge - gp, 0.0, 1.0); vec3 det = vec3(0.0); vec3 rs = vec3(0.0); float sum = 0.0;
		if (gg > 0.01) {      // grass: two looks at it, turned, so that no one patch comes back; drier here and there
			float dr = smoothstep(0.42, 0.66, a2.b * 0.5 + b.b * 0.5); vec2 p2 = vec2(p.x * 0.80 + p.y * 0.60, -p.x * 0.60 + p.y * 0.80) * 0.73 + 3.7; vec2 g2x = vec2(gx.x * 0.80 + gx.y * 0.60, -gx.x * 0.60 + gx.y * 0.80) * 0.73; vec2 g2y = vec2(gy.x * 0.80 + gy.y * 0.60, -gy.x * 0.60 + gy.y * 0.80) * 0.73;
			vec3 g1 = mix(photo(6, p, gx, gy), photo(6, p2, g2x, g2y), smoothstep(0.40, 0.60, b.b)); vec3 gd = photo(7, p, gx, gy); vec3 gl = mix(g1, gd, dr); float lm = dot(gl, vec3(0.30, 0.59, 0.11)); det += mix(vec3(lm), gl, 0.45) * gg; if (fine > 0.5) rs += rise(6, p, gx, gy) * gg; sum += gg;
		}
		if (gp > 0.01) {
			vec3 q3 = wt > 0.5 ? photo(5, p, gx, gy) : mix(photo(2, p, gx, gy), photo(4, p, gx, gy), black); det += q3 * gp; if (fine > 0.5) rs += (wt > 0.5 ? rise(5, p, gx, gy) : (black > 0.5 ? rise(4, p, gx, gy) : rise(2, p, gx, gy))) * gp; sum += gp;
		}
		if (ge > 0.01) { det += mix(photo(8, p, gx, gy), photo(9, p, gx, gy), smoothstep(0.45, 0.62, c.b)) * ge; if (fine > 0.5) rs += rise(8, p, gx, gy) * ge; sum += ge; }
		det /= max(sum, 0.01); col *= mix(vec3(1.0), det, pk * 0.92); sl = rs.rg / max(sum, 0.01) * (1.0 - smoothstep(10.0, 34.0, far)); if (fine > 0.5) rough = mix(rough, clamp(rs.b / max(sum, 0.01) + 0.15, 0.3, 1.0), pk * 0.8);
	}
	col = mix(col, vec3(0.016, 0.0145, 0.0135) * (0.6 + 0.9 * c.b), burnt2 * 0.88);
	vec3 nw = normalize(wn + vec3(sl.x, 0.0, -sl.y)); vec3 LI = seen(mix(DOWN, UP, nw.y * 0.5 + 0.5) * min(lt.r * 2.0, 1.06)); v_sun = mix(1.0, lt.g, smoothstep(0.72, 0.96, far / shade_far)) * (1.0 - shd);
	EMISSION = albedo_of(col * LI); h *= 0.5;
"""
static func ground(span: Array) -> ShaderMaterial:
	var defs := AirbaseArt.ground_defs(); var c := AirbaseArt.GROUND.replace("render_mode diffuse_burley, specular_schlick_ggx;", "").replace("//@pave", G_PAVE).replace("//@end", G_END)
	c = c.replace("NORMAL = bumped(NORMAL,", "NORMAL = bumped((VIEW_MATRIX * vec4(nw, 0.0)).xyz,").replace("varying vec3 wp;", "varying vec3 wp; varying vec3 wn;").replace("col *= 1.0 - 0.60 * shd;", "").replace("void vertex() {", "void vertex() { wn = NORMAL;")
	c = c % [Gfx.ALBEDO_GLSL, AirbaseArt.HEAD + TOP + AirbaseArt.BUMP, defs + G_DEFS + LIGHT]
	var m := _mat("ground", c, {"turn": Vector2(1, 0), "scar_box": Vector4(AirbaseArt.SCAR[0], AirbaseArt.SCAR[1], AirbaseArt.SCAR[2], AirbaseArt.SCAR[3]), "cover_map": flat("cover", false), "light_map": flat("light"), "span": PackedFloat32Array(span), "sky_tex": AirbaseArt.tex("sky")})
	m.set_shader_parameter("now", 0.0); return m
