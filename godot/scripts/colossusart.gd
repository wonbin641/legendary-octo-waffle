class_name ColossusArt
extends ColossusBones
## Stage 2-2's giant (1.102.0, the owner's: "이 거대 좀비 보스가 스테이지2-2의 보스이고 굉장히 세. 최고화질 3d모델링으로 만들어.
## 울부짖을때 온 몸의 좀비들이 같이 울부짖어서 무리의 울부짖음이 되게해.", with seven pictures of him): twelve metres of the dead grown
## into one, 101 bodies, 200 heads and 362 arms, his own head a dome of sixty heads over a mouth full of fangs. tools/colossus
## makes him: the flesh is one skinned mesh of 143,614 triangles (13,860 of them what hangs off him in threads) with what a sculpture of ten million wears painted on it; the 200
## heads and the 171 arms that are not grown fast are two meshes more, each head and arm turned by itself in the shader about its own
## neck or shoulder, its jaw or elbow about its own hinge. So one number, `roar`, opens every mouth on him and throws up every arm.
## 43 bones posed here and given to the shaders in a uniform (as ElderArt's).

const NEAR_R := 34.0; const MID_R := 58.0          # (metres: the finest meshes, the middle ones)
const HEADS := 200; const ARMS := 171
const FOLK := {"h": HEADS, "a": ARMS}

static var _raw := PackedByteArray(); static var _at := {}; static var _pic := {}; static var _mesh := {}; static var _tab := {}; static var _res: Resource = null
static var _skin: Shader = null; static var _folk := {}

## the one file he is in, opened: all the meshes' numbers
static func _open() -> void:
	if not _raw.is_empty() or _at.size() > 0: return
	_res = load("res://art/colossus/colossus.res"); _at = _res.get_meta("at"); _raw = (_res.get_meta("data") as PackedByteArray).decompress(_res.get_meta("size"), FileAccess.COMPRESSION_ZSTD)
static func _part(k: String) -> PackedByteArray: var a: Vector2i = _at[k]; return _raw.slice(a.x, a.x + a.y)

## a mesh: "f" the flesh, "h" the heads, "a" the arms; lv 0 (the finest) to 2
static func mesh(k: String, lv: int) -> ArrayMesh:
	var id := "%s%d" % [k, lv]
	if not _mesh.has(id):
		_open(); var a := []; a.resize(Mesh.ARRAY_MAX); var custom := 0
		a[Mesh.ARRAY_VERTEX] = _part(id + "V").to_vector3_array(); a[Mesh.ARRAY_NORMAL] = _part(id + "N").to_vector3_array(); a[Mesh.ARRAY_TANGENT] = _part(id + "T").to_float32_array(); a[Mesh.ARRAY_TEX_UV] = _part(id + "U").to_vector2_array(); a[Mesh.ARRAY_COLOR] = _part(id + "C").to_color_array(); a[Mesh.ARRAY_INDEX] = _part(id + "I").to_int32_array()
		if k == "f": a[Mesh.ARRAY_CUSTOM0] = _part(id + "B").to_float32_array(); custom = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		else: a[Mesh.ARRAY_TEX_UV2] = _part(id + "P").to_vector2_array()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, custom); _mesh[id] = m
	return _mesh[id]

## where each head or arm grows out of him: a row of five spots each (three rows of its frame, its bones, what it is)
static func table(k: String) -> ImageTexture:
	if not _tab.has(k): _open(); _tab[k] = ImageTexture.create_from_image(Image.create_from_data(5, FOLK[k], false, Image.FORMAT_RGBAF, _part(k + "T")))
	return _tab[k]
static func rows_of(k: String) -> PackedVector4Array: _open(); return _part(k + "T").to_vector4_array()
## of each of the eight heads: the hinge of its jaw and how far it is open, its eyes and its top, its mouth and its width; of the six arms: elbow, wrist, palm
static func library(k: String) -> PackedVector4Array: _open(); return _part(k + "L").to_vector4_array()

## a picture of his; a phone takes it at half the size
static func picture(n: String, small := false) -> ImageTexture:
	if not _pic.has(n):
		_open(); var im := Image.new(); im.load_webp_from_buffer(_res.get_meta(n))
		if small: im.resize(im.get_width() / 2, im.get_height() / 2, Image.INTERPOLATE_BILINEAR)
		im.generate_mipmaps(); _pic[n] = ImageTexture.create_from_image(im)
	return _pic[n]
## what was only needed to make the meshes and the pictures is let go
static func made() -> void: _raw = PackedByteArray(); _res = null

const BONES_GLSL := """
uniform vec4 bones[129];       // each bone's move from where it lies as he is made, three rows of a matrix each
uniform float roar = 0.0;      // how far he and all of them are roaring
uniform float clock = 0.0;
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void rows_of(vec4 k, out vec4 r0, out vec4 r1, out vec4 r2) {   // (k: four bones, each one number: which it is, and how much of it in sixtieths over 64)
	ivec4 b = ivec4(k) * 3; vec4 w = fract(k) * (64.0 / 60.0);
	r0 = bones[b.x] * w.x; r1 = bones[b.x + 1] * w.x; r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
}
uniform vec4 blaze[3];         // the fires nearest him: where, and how strong (the game's own lamps leave him alone: Gfx.LAMPLESS)
// what they were, all of it gone grey and wet: the blood left red, what lies deep in him black
vec3 dead(vec3 b, float red, float cav) {
	float g = dot(b, vec3(0.3, 0.59, 0.11)); b = mix(b, g * vec3(1.10, 0.955, 0.875), 0.72 * (1.0 - red)); b = mix(b, b * vec3(0.92, 0.60, 0.60), red);
	return b * mix(0.10, 0.46, smoothstep(0.12, 0.97, cav));
}
// the light comes down on him through the hole in the clouds: what faces the road is in his own shade (and cold in it: the road's
// brown light on it had him look like wood from below)
vec3 shaded(float up) { return mix(vec3(0.43, 0.485, 0.63), vec3(1.12), smoothstep(-0.75, 0.70, up)); }
vec3 lit_by(vec3 at, vec3 n) {
	vec3 s = vec3(0.0);
	for (int i = 0; i < 3; i++) { vec3 l = blaze[i].xyz - at; float d2 = dot(l, l); s += blaze[i].w * max(dot(n, l) / sqrt(d2 + 0.01) * 0.8 + 0.2, 0.0) / (1.0 + d2 * 0.05); }
	return vec3(0.44, 0.29, 0.205) * s;   // (the owner's pictures have the street burning about him, and his flesh as pale and cold as ever)
}
// ...and the rest of the sky's light, from over your left shoulder, where the hole in the clouds is behind him: without it all of
// his front would be one dark as you come up the street to him (n: as you see it; cav: how open it lies; see: from you to there)
uniform vec3 moon_way = vec3(-0.2, 0.6, -0.8);
vec3 storm(vec3 n, float cav, vec3 see) {
	float f = clamp(dot(n, vec3(-0.40, 0.76, 0.51)) * 1.15 - 0.10, 0.0, 1.0); float into = dot(normalize(see.xz + vec2(0.0001)), normalize(moon_way.xz + vec2(0.0001)));
	return vec3(0.90, 0.95, 0.96) * f * mix(0.25, 1.0, cav) * mix(0.06, 0.62, smoothstep(-0.35, 0.60, into));
}
"""
const SKIN_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;   // pores and creases, all over him again and again
uniform float flash = 0.0;
uniform float heat = 1.0;           // how brightly the sores burn
uniform vec3 trail = vec3(0.0);     // which way what hangs off him lags, for each metre of it
varying vec2 how;
%s%s
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	vec3 n = NORMAL; vec3 t = TANGENT; vec3 p = VERTEX; float ph = COLOR.b * 6.2832; vec4 r0; vec4 r1; vec4 r2; rows_of(CUSTOM0, r0, r1, r2);
	if (COLOR.a > 0.25 && COLOR.a < 0.75) {
		// a thread: all its points lie at its root and are let down from there (CUSTOM0: two bones, its width, its length), whatever he does
		float q = COLOR.r; float l = CUSTOM0.w * 0.01; vec4 v = vec4(p, 1.0); vec3 way = vec3(sin(clock * 1.7 + ph * 3.0 - q * 2.4), 0.0, cos(clock * 1.4 + ph * 5.0 - q * 2.0)) * (0.07 + 0.09 * roar) + trail;
		VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)) + vec3(0.0, -l * q, 0.0) + way * (l * q * q) + n * (CUSTOM0.z * 0.001 * (1.0 - 0.75 * q)); VERTEX.y = max(VERTEX.y, 0.01); how = vec2(0.0, 0.5);
	} else {
		// what is loose on him swings, and all of it crawls a little; as he roars it shakes
		p += vec3(sin(clock * 1.3 + ph + p.y * 0.8), 0.25 * sin(clock * 1.9 + ph * 2.0), cos(clock * 1.1 + ph * 1.7)) * COLOR.g * (0.05 + 0.10 * roar) + n * (0.012 * sin(clock * 2.1 + ph * 3.0) + 0.014 * roar * sin(clock * 47.0 + ph * 5.0)) * (1.0 - COLOR.a); vec4 v = vec4(p, 1.0);
		VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); how = COLOR.ra;
		NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
		TANGENT = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t)));
	}
	BINORMAL = cross(NORMAL, TANGENT) * bw;
}
void fragment() {
	vec3 k = texture(bump_tex, UV).rgb; vec3 fine = texture(grain_tex, UV * 34.0).rgb; vec2 s = k.rg * 2.0 - 1.0 + (fine.rg * 2.0 - 1.0) * 0.40; s *= min(1.0, 0.97 / max(length(s), 0.001)); float z = sqrt(max(0.0, 1.0 - dot(s, s)));
	NORMAL = normalize(NORMAL * z + TANGENT * s.x + BINORMAL * s.y);
	vec3 base = lin(texture(skin_tex, UV).rgb) * (0.70 + 0.60 * fine.b); float red = clamp((base.r - base.g * 1.45) * 7.0, 0.0, 1.0); float wet = mix(red, 0.35, how.y);
	vec3 nn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; base = dead(base, red, k.b) * shaded(nn.y); ALBEDO = albedo_of(base); ROUGHNESS = mix(0.50, 0.25, wet); SPECULAR = mix(0.4, 0.6, wet); AO = mix(0.35, 1.0, k.b); AO_LIGHT_AFFECT = 0.5;
	float deep = 1.0 - k.b; vec3 ember = vec3(1.0, 0.055, 0.02) * how.x * how.x * heat * (0.10 + 1.6 * red * (0.35 + deep));
	vec3 at = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	EMISSION = albedo_of(vec3(0.6, 0.35, 0.2) * flash + ember + base * (lit_by(at, nn) + storm(NORMAL, k.b, at - CAMERA_POSITION_WORLD))); BACKLIGHT = vec3(0.05, 0.010, 0.006) * red;
}
"""
const FOLK_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform highp sampler2D table : filter_nearest, repeat_disable;   // where each grows out of him (ColossusArt.table)
uniform vec4 lib[24];                // the eight heads' (six arms') own measures (ColossusArt.library)
uniform vec4 gone[50];               // four of them a row: how much of each is gone (0 there, 1 shot off)
uniform vec3 you = vec3(0.0, 1.7, 30.0);   // where you are, in his space
uniform float heed = 1.0;            // how much they turn to you
uniform float flash = 0.0;
varying vec2 how;
varying vec2 torn;                   // a head shot off: how much of what is seen is the raw end of its neck, and how far out on it
%s%s
mat3 about(vec3 a, float t) { float c = cos(t); float s = sin(t); vec3 k = a * (1.0 - c); return mat3(k * a.x + vec3(c, a.z * s, -a.y * s), k * a.y + vec3(-a.z * s, c, a.x * s), k * a.z + vec3(a.y * s, -a.x * s, c)); }
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	int i = int(UV2.x); vec4 A = texelFetch(table, ivec2(0, i), 0); vec4 B = texelFetch(table, ivec2(1, i), 0); vec4 C = texelFetch(table, ivec2(2, i), 0); vec4 id = texelFetch(table, ivec2(4, i), 0);
	vec4 r0; vec4 r1; vec4 r2; rows_of(texelFetch(table, ivec2(3, i), 0), r0, r1, r2);
	// its own frame, as he stands now: three axes (as long as it is large) and where it is
	vec3 X = A.x * vec3(r0.x, r1.x, r2.x) + B.x * vec3(r0.y, r1.y, r2.y) + C.x * vec3(r0.z, r1.z, r2.z); vec3 Y = A.y * vec3(r0.x, r1.x, r2.x) + B.y * vec3(r0.y, r1.y, r2.y) + C.y * vec3(r0.z, r1.z, r2.z);
	vec3 Z = A.z * vec3(r0.x, r1.x, r2.x) + B.z * vec3(r0.y, r1.y, r2.y) + C.z * vec3(r0.z, r1.z, r2.z); vec4 o4 = vec4(A.w, B.w, C.w, 1.0); vec3 O = vec3(dot(r0, o4), dot(r1, o4), dot(r2, o4));
	int k = int(id.x + 0.5); float ph = id.z * 6.2832; float off = 1.0 - gone[i / 4][i - (i / 4) * 4]; vec3 v = VERTEX; vec3 n = NORMAL; vec3 t = TANGENT; float ls = 1.0 / dot(X, X);
	vec3 d = you - O; d = vec3(dot(d, X), dot(d, Y), dot(d, Z)) * ls;       // (you, as it sees it)
#ifdef ARM
	vec3 el = lib[k * 3].xyz; vec3 wr = lib[k * 3 + 1].xyz; vec3 ax = normalize(cross(el, wr - el)); float hang = id.w;
	float slow = clock * (0.7 + 0.5 * id.z); float wild = clock * (7.0 + 5.0 * id.z);
	float bend = 0.16 * sin(slow * 1.3 + ph * 3.0) + roar * (-0.35 + 0.42 * sin(wild + ph)); mat3 M = about(ax, bend * COLOR.b);
	v = el + M * (v - el); n = M * n; t = M * t;
	vec3 dn = normalize(d + vec3(0.0001)); float see = heed * smoothstep(-0.3, 0.5, dn.x) * (1.0 - 0.6 * hang);     // (an arm lies along its own x: it reaches out to you)
	mat3 S = about(vec3(0.0, 0.0, 1.0), (0.10 * sin(slow + ph) + see * clamp(asin(clamp(dn.y, -1.0, 1.0)), -0.55, 0.55) + roar * (0.30 + 0.38 * sin(wild * 0.83 + ph * 2.0))) * COLOR.g) * about(vec3(0.0, 1.0, 0.0), (0.12 * cos(slow * 0.8 + ph * 2.0) - see * clamp(atan(dn.z, max(dn.x, 0.2)), -0.55, 0.55) + roar * 0.42 * cos(wild * 0.71 + ph)) * COLOR.g);
	v = S * v * off; n = S * n; t = S * t; how = vec2(COLOR.r, 0.0); torn = vec2(0.0);
#else
	vec4 hi = lib[k * 3]; float gape = radians(hi.w); float moan = 0.5 + 0.5 * sin(clock * (0.8 + 0.7 * id.z) + ph); float open = mix(0.18 + 0.42 * moan * moan, 1.12 + 0.10 * sin(clock * 31.0 + ph * 7.0), roar);
	mat3 M = about(vec3(1.0, 0.0, 0.0), gape * (open - 1.0) * COLOR.b); v = hi.xyz + M * (v - hi.xyz); n = M * n; t = M * t;
	float far = length(d.xz); float yaw = atan(d.x, d.z); float see = heed * smoothstep(2.0, 1.1, abs(yaw)) * (id.w > 0.5 ? 0.55 : 1.0); const vec3 root = vec3(0.0, -0.10, -0.03);
	float ty = (see * clamp(yaw, -0.62, 0.62) + 0.07 * sin(clock * 0.9 + ph * 2.0)) * (1.0 - 0.5 * roar) + roar * 0.13 * sin(clock * (11.0 + 5.0 * id.z) + ph); float tx = (see * clamp(-atan(d.y, far), -0.42, 0.42) + 0.06 * sin(clock * 0.7 + ph)) * (1.0 - 0.6 * roar) - roar * (0.30 + 0.09 * sin(clock * (13.0 + 4.0 * id.z) + ph * 3.0));
	mat3 S = about(vec3(0.0, 1.0, 0.0), ty * COLOR.g) * about(vec3(1.0, 0.0, 0.0), tx * COLOR.g); v = root + S * (v - root) * off; n = S * n; t = S * t; how = vec2(COLOR.r, 1.0); torn = vec2(0.0);
	if (off < 1.0) {
		// shot off (1.107.0, or growing again out of it): what is left is the torn end of its neck, the spine's stub in the middle.
		// The skull's top comes down to be the raw end of it, its underside the skin about that; the throat stays where it is
		vec3 u = (VERTEX - vec3(0.0, 0.03, 0.02)) / vec3(0.083, 0.12, 0.108); float s = clamp(1.0 - u.y / max(length(u), 0.01), 0.0, 2.0); float q = min(s, 1.0);
		float fi = atan(VERTEX.z, VERTEX.x + 0.0001); vec2 way = vec2(cos(fi), sin(fi)); float rag = 0.5 + 0.5 * sin(fi * 5.0 + ph * 3.0) * sin(fi * 3.0 - ph); float bone = 1.0 - smoothstep(0.22, 0.30, q);
		float r = 0.070 * q * (1.0 + 0.15 * sin(fi * 4.0 + ph)); vec3 end = vec3(way.x * r, mix(-0.026 + 0.030 * q * q * rag + 0.020 * bone, -0.10, clamp(s - 1.0, 0.0, 1.0)), way.y * r);
		vec3 en = normalize(vec3(way.x, 0.0, way.y) * (s > 1.0 ? 3.0 : 0.55 * q - 0.35 * bone) + vec3(0.0, 1.0, 0.0)); float cap = smoothstep(0.22, 0.50, COLOR.g); float st = smoothstep(0.35, 1.0, 1.0 - off);
		v = mix(v, mix(VERTEX, end, cap), st); n = normalize(mix(n, mix(NORMAL, en, cap), st)); t = normalize(mix(t, mix(TANGENT, normalize(cross(en, vec3(0.31, 0.17, 0.94))), cap), st)); torn = vec2(st * cap, s);
	}
#endif
	VERTEX = X * v.x + Y * v.y + Z * v.z + O; NORMAL = normalize(X * n.x + Y * n.y + Z * n.z); TANGENT = normalize(X * t.x + Y * t.y + Z * t.z); BINORMAL = cross(NORMAL, TANGENT) * bw * (dot(cross(X, Y), Z) < 0.0 ? 1.0 : 1.0);
}
void fragment() {
	vec3 k = texture(bump_tex, UV).rgb; vec3 fine = texture(grain_tex, UV * 13.0).rgb; vec3 base = lin(texture(skin_tex, UV).rgb); float eye = how.y * smoothstep(0.62, 0.80, base.g) * (1.0 - torn.x); vec2 s = k.rg * 2.0 - 1.0 + (fine.rg * 2.0 - 1.0) * 0.45 * (1.0 - eye); s *= min(1.0, 0.97 / max(length(s), 0.001)); float z = sqrt(max(0.0, 1.0 - dot(s, s)));
	NORMAL = normalize(NORMAL * z + TANGENT * s.x + BINORMAL * s.y);
	float red = clamp((base.r - base.g * 1.45) * 7.0, 0.0, 1.0); base *= mix(0.70 + 0.60 * fine.b, 1.0, eye);
	float shade = how.x; base *= mix(0.42, 1.0, shade); vec3 nn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; base = mix(dead(base, red, k.b) * shaded(nn.y), base, eye);
	float raw = torn.x * (1.0 - smoothstep(1.05, 1.25, torn.y));
	if (raw > 0.0) { vec3 meat = mix(mix(vec3(0.50, 0.40, 0.27), vec3(0.10, 0.004, 0.003), smoothstep(0.20, 0.30, torn.y)), vec3(0.27, 0.014, 0.010), smoothstep(0.34, 0.85, torn.y)) * (0.30 + 1.4 * fine.b); base = mix(base, meat, raw); red = mix(red, smoothstep(0.2, 0.3, torn.y), raw); shade = mix(shade, 1.0, raw); }
	ALBEDO = albedo_of(base); ROUGHNESS = mix(mix(0.5, 0.28, red), 0.12, eye); SPECULAR = mix(0.4, 0.6, red); AO = mix(0.35, 1.0, k.b) * (0.3 + 0.7 * shade); AO_LIGHT_AFFECT = 0.5;
	vec3 at = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	EMISSION = albedo_of(vec3(0.6, 0.35, 0.2) * flash + vec3(0.62, 0.60, 0.52) * eye * (0.16 + 0.5 * roar) + base * (lit_by(at, nn) + storm(NORMAL, k.b * shade, at - CAMERA_POSITION_WORLD))); BACKLIGHT = vec3(0.05, 0.010, 0.006) * red;
}
"""
static func skin_shader() -> Shader:
	if _skin == null: _skin = Shader.new(); _skin.code = SKIN_SHADER % [", shadows_disabled" if Gfx.fplus else "", Gfx.ALBEDO_GLSL, BONES_GLSL]
	return _skin
static func folk_shader(k: String) -> Shader:
	if not _folk.has(k): var s := Shader.new(); s.code = (FOLK_SHADER % [", shadows_disabled" if Gfx.fplus else "", Gfx.ALBEDO_GLSL, BONES_GLSL]).replace("shader_type spatial;", "shader_type spatial;\n" + ("#define ARM\n" if k == "a" else "")); _folk[k] = s
	return _folk[k]

# ---------------- him, as he is drawn ----------------
## his three meshes on a rig of bones (ColossusRig), and what casts his shadow
class Body:
	var g: Node3D; var rig: ColossusRig; var part := {}; var mats := {}; var stand: MeshInstance3D = null; var phone := false; var lod := -1; var tick := 0
	var gone := {"h": PackedFloat32Array(), "a": PackedFloat32Array()}; var _gone := {"h": PackedVector4Array(), "a": PackedVector4Array()}; var _going := {"h": {}, "a": {}}; var _new := {"h": false, "a": false}; var _back := {"h": {}, "a": {}}; var _tr := Vector3.ZERO
	var flash := 0.0; var _fl := -1.0; var heat := 1.0; var heed := 1.0; var dist := 20.0; var casts := true
	func _init(parent: Node3D, on_phone: bool) -> void:
		phone = on_phone; g = parent; rig = ColossusRig.new(); rig.phone = phone; var box := AABB(Vector3(-10.0, -1.5, -10.0), Vector3(20.0, 17.0, 24.0))
		for k: String in ["f", "h", "a"]:
			var m := ShaderMaterial.new(); m.shader = ColossusArt.skin_shader() if k == "f" else ColossusArt.folk_shader(k); mats[k] = m
			m.set_shader_parameter("skin_tex", ColossusArt.picture("skin" if k == "f" else "folk", phone)); m.set_shader_parameter("bump_tex", ColossusArt.picture("bump" if k == "f" else "folkbump", phone)); m.set_shader_parameter("grain_tex", ColossusArt.picture("grain", phone))
			if k != "f":
				m.set_shader_parameter("table", ColossusArt.table(k)); var l := ColossusArt.library(k); l.resize(24); m.set_shader_parameter("lib", l)
				var g1 := PackedFloat32Array(); g1.resize(FOLK[k]); gone[k] = g1; var g4 := PackedVector4Array(); g4.resize(50); _gone[k] = g4; m.set_shader_parameter("gone", g4)   # (made here and put in: one resized where it lies in a dictionary is a copy)
			var mi := MeshInstance3D.new(); mi.name = {"f": "Flesh", "h": "Heads", "a": "Arms"}[k]; mi.material_override = m; mi.custom_aabb = box; mi.set_meta("body", true); mi.layers = 1 << (Gfx.LAMPLESS - 1); part[k] = mi; g.add_child(mi)
			if Gfx.fplus: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stand = MeshInstance3D.new(); stand.name = "Shade"; stand.mesh = ColossusArt.mesh("f", 2); stand.material_override = mats.f; stand.custom_aabb = box; stand.visible = false; g.add_child(stand)
		stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if Gfx.fplus else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_lod(1 if phone else 0); sync(0.0)
	func _lod(l: int) -> void:
		if l == lod: return
		lod = l
		for k: String in part: (part[k] as MeshInstance3D).mesh = ColossusArt.mesh(k, l)
	## which meshes he is drawn with at d metres (as he looks through a scope); at 낮음 on a computer never the finest, 340,000 triangles
	## that look the same there as the middle ones' 124,000 (1.107.0)
	func want(d: float) -> int: var n := d * Gfx.seem / rig.size; return maxi(0 if n < NEAR_R else (1 if n < MID_R else 2), 1 if phone or Gfx.seem > 1.5 else 0)
	## everything the shaders ask for, once the rig has been moved on
	func sync(dt: float) -> void:
		tick += 1; g.position = rig.pos; g.rotation.y = rig.yaw; g.scale = Vector3.ONE * rig.size; _lod(want(dist))
		var sh := casts and not phone and tick > 1
		if stand.visible != sh: stand.visible = sh; stand.layers = Gfx.stand_layers(sh)
		flash = maxf(0.0, flash - dt); var fl := 1.0 if flash > 0.0 else 0.0
		_tr = _tr.lerp((Basis(Vector3.UP, -rig.yaw) * rig.vel * (-0.11 / rig.size)).limit_length(0.55), 1.0 - exp(-dt * 5.0)); (mats.f as ShaderMaterial).set_shader_parameter("trail", _tr)   # (his threads and rags hang back as he goes)
		for k: String in mats:
			var m: ShaderMaterial = mats[k]; m.set_shader_parameter("bones", rig.rows); m.set_shader_parameter("roar", rig.roar * (rig.roar_k if k != "f" else 1.0)); m.set_shader_parameter("clock", rig.clock)
			if fl != _fl: m.set_shader_parameter("flash", fl)
			if k == "f": m.set_shader_parameter("heat", heat); continue
			m.set_shader_parameter("you", rig.you); m.set_shader_parameter("heed", heed)
			var go: Dictionary = _going[k]
			for i: int in go.keys():
				var v := minf(1.0, float(go[i]) + dt / 0.09); go[i] = v; gone[k][i] = v; _off(k, i, v)
				if v >= 1.0: go.erase(i)
			var bk: Dictionary = _back[k]
			for i: int in bk.keys():
				var v := maxf(0.0, float(bk[i]) - dt / 2.4); bk[i] = v; gone[k][i] = v; _off(k, i, v)
				if v <= 0.0: bk.erase(i)
			if _new[k]: _new[k] = false; m.set_shader_parameter("gone", _gone[k])
		_fl = fl
	func _off(k: String, i: int, v: float) -> void: var q: Vector4 = _gone[k][i / 4]; q[i % 4] = v; _gone[k][i / 4] = q; _new[k] = true
	## a head or an arm of his is off
	func lose(k: String, i: int) -> bool:
		if (_going[k] as Dictionary).has(i): return false
		if (_back[k] as Dictionary).has(i): _going[k][i] = _back[k][i]; (_back[k] as Dictionary).erase(i); return true
		if float(gone[k][i]) > 0.0: return false
		_going[k][i] = 0.0; return true
	## and grows again (he has eaten)
	func regrow(k: String, i: int) -> bool:
		if float(gone[k][i]) < 1.0 or (_back[k] as Dictionary).has(i): return false
		_back[k][i] = 1.0; return true
