class_name YardUltra
extends RefCounted
## Stage 1 as the owner's file draws it (1.82.0, B-69, the owner's "스테이지1맵 이 첨부파일대로 해. 최고화질로 해.", with
## Stage1_Map_Ultra.md: a three.js page of the same yard, drawn at its best). The yard is the browser game's to the last
## container (seed 7: the same numbers in the same order, so every stack, crate, lamp and barrier stands where it stood
## and every collider is the same); only the way it is drawn is the file's, in its default mood, "눈 오는 밤" (a snowy
## night): its pictures (godot/art/stage1, baked from its canvases by tools/stage1_ultra), each with its bump map (made
## into a normal map here) and its roughness map; new container colours, snow on the roofs, barriers, crates and walls;
## ten lamp lights, a cone of light under each lamp and a glow round each bulb; red halos round the beacons; a sky with
## clouds and the moon's glow; the lit city, the stars, the sea and a ship; two layers of falling snow; and its own
## finishing pass (bloom, grading, occlusion: STAGE_STYLE[1] "post" and "ao"). World builds it where a stage's style
## asks ("ultra").
## (1.83.0, B-70, the owner's "1-1,1-2는 각각 푸른새벽,비온뒤밤으로 만들어") 1-1 and 1-2 too, each its own yard as before
## (seeds 19 and 11) drawn in another of the file's moods (its style's "mood"): 1-1 "푸른 새벽" (a blue dawn) and 1-2
## "비 온 뒤 밤" (a night after the rain). Those two have no snow: the ground is the file's wet asphalt (its own picture,
## bump and roughness maps), the roofs, barriers, crates and walls their own colours without it, the stars brighter or
## fainter, and the file's mist motes drift where the snow falls (motes()); their light and air are their moods' numbers.
## (1.85.0, B-73, the owner's "1-1,1-2는 푸른새벽,비온뒤 밤에서 '일반'으로 바꿔") both now in the file's plain mood, "원본 밤"
## (its original night, no weather of its own: mood "night"), drawn as the other moods without snow are

const DIR := "res://art/stage1/"
## the file's container colours (its CONT_COLORS), the browser game's order: a container's colour number is the same
const COLORS := ["963a2b", "1f4b7a", "2d6342", "cf6b24", "6e7884", "1f6e78", "6b2638", "b5a684"]
## the file's lamps: three.js point lights reaching 34 m with (1 - d/34)^1.85. Godot's falloff K (1 - (d/R)^4)^2 d^-a
## fitted to it from 6 to 34 m: within 0.046, and 0.020 from 8 to 30 m. [K, R, a] (World.LAMP_K and the rest for the rest)
const LAMP := [2.7058, 30.565, 0.7189]
const LIGHTS := 10   # the file's real lights: the ten lamps nearest you (the browser game had six)

# ---------------- pictures ----------------
static var _tx := {}
static func tex(n: String) -> Resource:
	if not _tx.has(n): _tx[n] = load(DIR + n)
	return _tx[n]
## a bump map's slopes as a normal map. three.js tilts the surface by bumpScale times the height's change per metre (the
## height in the picture's 0..1); per texel that is bumpScale over the metres a texel covers, which is `s` here. Made once
## and kept (the bump maps come in as pictures, Godot's "Image" importer: see tools/stage1_ultra/pack.py)
static func normal(bump: String, s: float) -> Texture2D:
	var k := "%s@%.2f" % [bump, s]
	if not _tx.has(k):
		var img := (tex(bump) as Image).duplicate() as Image
		img.bump_map_to_normal_map(s); img.generate_mipmaps()
		_tx[k] = ImageTexture.create_from_image(img)
	return _tx[k]
## the pictures let go (another kind of place is built: see World.forget_textures), and the materials made with them
static func forget() -> void: _tx.clear(); _cont.clear(); _old.clear()
static func _v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])

## a MeshStandardMaterial of the file's: its picture, colour (three.js numbers), roughness and metalness, a bump map (and
## its scale per texel, `s`), a roughness map, and the picture's repeat
static func mat(map: String, color: Color, rough: float, metal: float, bump := "", s := 0.0, rough_map := "", rep := Vector3.ONE) -> StandardMaterial3D:
	var m := Gfx.std(World.lin(color), rough, metal, tex(map) as Texture2D if map != "" else null)
	m.uv1_scale = rep
	if bump != "": m.normal_enabled = true; m.normal_texture = normal(bump, s)
	if rough_map != "": m.roughness_texture = tex(rough_map) as Texture2D; m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	return m

## a mesh with tangents (a normal map needs them): Gfx.box has none
static func tangents(mesh: Mesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for i in mesh.get_surface_count():
		var st := SurfaceTool.new(); st.create_from(mesh, i); st.generate_tangents(); st.commit(out)
	return out
static func box(size: Vector3) -> ArrayMesh: return tangents(Gfx.box(size))

# ---------------- the yard's things, as the file makes them ----------------
## (1.83.0) whether a stage's mood is the file's snowy night (stage 1's): the file's applyMood draws its snow and dusts the
## roofs, barriers, crates and walls with it in that mood alone
static func snowy(S: Dictionary) -> bool: return S.get("mood", "") == "snow"
## the ground, 240 m: in the snowy night the snow, the picture 16 times across (15 m a picture, 1024 texels: bump 0.032,
## metalness 0.02); in the other moods the wet asphalt, 22 times across (10.9 m a picture: bump 0.022, metalness 0.08).
## Its roughness the mood's (the file's asphaltRough: 0.90 under the snow, 0.93 on the plain night of 1-1 and 1-2; 0.84 at
## dawn and 0.78 after the rain in the file's other two)
static func ground(S: Dictionary) -> StandardMaterial3D:
	if snowy(S): return mat("snow_color.webp", Color.WHITE, float(S.rough), 0.02, "snow_bump.png", 0.032 * 1024.0 / 15.0, "snow_rough.png", Vector3(16, 16, 1))
	return mat("asphalt_color.webp", Color.WHITE, float(S.rough), 0.08, "asphalt_bump.png", 0.022 * 1024.0 / (240.0 / 22.0), "asphalt_rough.png", Vector3(22, 22, 1))
## the perimeter walls: concrete 34 times along and once up (4 m and 4.2 m a picture, 512 texels: bump 0.06), a little snow on
## them in the snowy night
static func wall(snow: bool) -> StandardMaterial3D:
	return mat("concrete_color.webp", Color("dde6f2") if snow else Color.WHITE, 0.92, 0.0, "concrete_bump.png", 7.5, "", Vector3(34, 1, 1))
## the quay's curb: the concrete once over its whole length, as the file has it (its bump the walls', near enough there)
static func curb() -> StandardMaterial3D:
	return mat("concrete_color.webp", Color("c9c6bd"), 0.9, 0.0, "concrete_bump.png", 7.5)
static func bollard() -> StandardMaterial3D: return Gfx.std(World.lin("282c33"), 0.45, 0.68)
static func pole() -> StandardMaterial3D: return Gfx.std(World.lin("3b414c"), 0.45, 0.72)
## the barriers: concrete in metres (the picture a metre across, 512 texels: bump 0.04), snow on them. The file makes its
## concrete picture without telling three.js to repeat it (only the bump repeats), and three.js then holds a picture at its
## edges: along a barrier's 3 m the picture runs from 1 down to -2, so two metres of each show its bottom row drawn out
## (the damp base, its streaks running along) and the sloped faces its edge column. A material of Godot's repeats all its
## pictures or none, so this one is a shader of its own, lit as the rest (Lambert, no fog of Godot's: Gfx.three_like):
## 1.82.0, the barriers 16 shades darker than with the picture repeated, as the file's
const JERSEY_SHADER := """
shader_type spatial;
render_mode diffuse_lambert, fog_disabled;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D bump : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
void fragment() {
	ALBEDO = albedo.rgb * texture(tex, UV).rgb;
	ROUGHNESS = 0.9; METALLIC = 0.0; SPECULAR = 0.5;
	NORMAL_MAP = texture(bump, UV).rgb; NORMAL_MAP_DEPTH = 1.0;
}
"""
static var _jersey_sh: Shader = null
## (its colour the file's: eef3fa with snow on it, dedad2 without)
static func jersey(snow: bool) -> ShaderMaterial:
	if _jersey_sh == null: _jersey_sh = Shader.new(); _jersey_sh.code = JERSEY_SHADER
	var m := ShaderMaterial.new(); m.shader = _jersey_sh
	m.set_shader_parameter("albedo", World.lin(Color("eef3fa" if snow else "dedad2"))); m.set_shader_parameter("tex", tex("concrete_color.webp"))
	m.set_shader_parameter("bump", normal("concrete_bump.png", 0.04 * 512.0))
	return m
## The yellow lines and the number on the ground, worn as the owner asked, and the number a 01 ((다음 버전), C-ㅁ-15, "하지만 스테이지1이니까
## 바닥 숫자는01로 바꾸고"). The file's lines were freshly painted and its number, a 07, had a few specks gone. Where they lie and how big they are
## is the file's still; the paint has years of wheels and weather on it now: faded, cracked, gone in flakes and along the wheels' tracks, dirty,
## and under the snow in places (line_worn.webp, stencil_01.webp: tools/stage1_ultra/worn_lines.py). It is solid, not mixed over the picture as the
## file's stencil was: what is bare shows the ground's own picture, bumps and shine (ground()'s: they are handed over), so nothing tells where
## a line's rectangle ends, and the same shader does for both renderers. A line's wear is where it lies, so no two are alike
const LINE := ["776849", "574c31", "6a5e41"]   # (faded; on the snow, where what lies under the lamps is lit past white, darker ones: a line's, the number's)
const LINE_SHADER := """
uniform sampler2D ground : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D dull : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float times = 22.0; uniform float rough = 0.93; uniform float metal = 0.08; uniform float spec = 0.5;   // (how many times the ground's pictures go into its 240 m, and how it shines)
uniform sampler2D worn : filter_linear_mipmap_anisotropic, repeat_enable;   // (no colours: how long the paint holds, how light its face is, how dirty)
uniform sampler2D stencil : filter_linear_mipmap_anisotropic, repeat_disable;   // (how far inside the number's outline: a half on it, 0 and 1 at 0.1 m)
uniform float number = 0.0; uniform float snow = 0.0; uniform vec3 paint = vec3(0.49, 0.42, 0.25);
varying vec3 at; varying vec2 on; varying flat float own;
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; on = VERTEX.xz; own = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.9898, 78.233))) * 4375.8545);
	// it lies in the ground's own plane and is only a hair nearer to the eye: a step of a few millimetres and the layers that work from the depth
	// (the moon's shadow, the occlusion) drew a line round every dash
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); float s = 1.0 - 1e-4 - 1.5e-5 * length(v.xyz); POSITION = PROJECTION_MATRIX * v; POSITION.z = (PROJECTION_MATRIX * vec4(v.xyz * s, 1.0)).z / s;
}
// two wheels' tracks across the number, 1.9 m apart
float wheels(vec2 p, vec2 dir, float off) { float d = abs(abs(dot(p, vec2(-dir.y, dir.x)) - off) - 0.95); return smoothstep(0.21, 0.08, d); }
void fragment() {
	vec2 ax = dFdx(at.xz), ay = dFdy(at.xz); float la = length(ax), lb = length(ay), px = max(min(la, lb), 0.25 * max(la, lb));   // (how much ground a dot of the screen covers, m)
	vec2 uv = at.xz / 2.7 + number * vec2(0.467, 0.0), gv = (at.xz + 120.0) / 240.0 * times; vec3 w = texture(worn, uv).rgb; float big = texture(worn, uv.yx * 0.29 + 0.37).r;   // (the number from where on the picture it can still be read from afar: no stroke of it all gone anywhere)
	float in_ = number > 0.5 ? (texture(stencil, UV).r - 0.5) * 0.2 : min(1.1 - abs(on.x), 0.085 - abs(on.y));   // (how far in from the paint's edge, m)
	float inside = number > 0.5 ? smoothstep(-0.5, 0.5, in_ / max(px, 0.004)) : 1.0; if (inside < 0.01) discard;
	// how much is gone: a line its own share, the number more where the wheels went, both from their edges in
	float gone = number > 0.5 ? 0.34 + 0.22 * max(wheels(at.xz, vec2(0.94, 0.342), 0.55), 0.8 * wheels(at.xz, vec2(0.259, 0.966), -0.75)) : mix(0.30, 0.66, own) - 0.12 * snow;
	gone += 0.30 * exp(-max(in_, 0.0) / (number > 0.5 ? 0.030 : 0.012));
	float soft = mix(0.035, 0.5, smoothstep(0.012, 0.16, px)), hold = 0.74 * w.r + 0.26 * big, k = smoothstep(gone - soft, gone + soft, hold);
	// the flakes' edges stand 2 mm up from the ground (seen from near only)
	float e = max(0.003, px), kx = smoothstep(gone - soft, gone + soft, 0.74 * texture(worn, uv + vec2(e / 2.7, 0.0)).r + 0.26 * big), kz = smoothstep(gone - soft, gone + soft, 0.74 * texture(worn, uv + vec2(0.0, e / 2.7)).r + 0.26 * big);
	vec2 lip = clamp(vec2(kx - k, kz - k) * 0.002 / e, -0.7, 0.7) * (1.0 - smoothstep(0.004, 0.02, px));
	vec3 g = texture(ground, gv).rgb; float lies = snow * smoothstep(0.68, 0.84, dot(g, vec3(0.30, 0.59, 0.11)) + 0.20 * (w.g - 0.5));   // (the snow over it)
	vec3 p = paint * mix(0.66, 1.30, w.g); p = mix(p, vec3(dot(p, vec3(0.30, 0.59, 0.11))) * 1.06, 0.12 + 0.30 * big); p *= 1.0 - 0.46 * w.b * w.b; p *= 1.0 - 1.1 * k * (1.0 - k);   // (its face, faded here more than there, the dirt on it, the dirt along its edges)
	k = max(k * mix(0.70, 1.0, smoothstep(gone, gone + 0.26, hold)), 0.13) * inside * (1.0 - (number > 0.5 ? 0.75 : 0.45) * lies);   // (thin before it goes; a trace of it stays in the ground)
	vec3 b = texture(bumps, gv).xyz * 2.0 - 1.0; vec2 slope = b.xy * (1.0 - 0.55 * k);   // (the ground's own tilt, half filled by the paint)
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(slope.x - lip.x, sqrt(max(1.0 - dot(b.xy, b.xy), 0.05)), -slope.y - lip.y)), 0.0)).xyz);
	ALBEDO = LIT(mix(g, p, k)); ROUGHNESS = mix(rough * texture(dull, gv).r, mix(0.30, 0.92, rough), k); METALLIC = mix(metal, 0.0, k); SPECULAR = mix(spec, 0.30, k);
}
"""
## the lines' material (or the number's), on the ground it is given
static func line(g: StandardMaterial3D, snow: bool, number := false) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Gfx.shader(OLD_GLSL.replace("specular_disabled, ", "") + LINE_SHADER)   # (it shines as the ground does)
	for q: Array in [["ground", g.albedo_texture], ["bumps", g.normal_texture], ["dull", g.roughness_texture], ["times", g.uv1_scale.x], ["rough", g.roughness], ["metal", g.metallic], ["spec", g.metallic_specular],
			["worn", tex("line_worn.webp")], ["paint", _written(LINE[(2 if number else 1) if snow else 0])], ["snow", 1.0 if snow else 0.0], ["number", 1.0 if number else 0.0]]: m.set_shader_parameter(q[0], q[1])
	if number: m.set_shader_parameter("stencil", tex("stencil_01.webp"))
	return m

# ---------------- the containers, grown old ----------------
## (1.107.0, C-ㅁ-11, the owner's "스테이지 1,1-1,1-2 모두 컨테이너 박스가 너무 새것같고 반짝거리고 채도가 너무 높아. 고쳐")
## The file painted them new: full colours, a sheen (roughness 0.6, metalness 0.45), one picture to a colour. Now they have
## years at sea and on the quay behind them. Where each stands, how big it is, the colours' order, what is written on them
## and what a shot or a step meets are as they were.
## The paint each colour has faded to, in COLORS' order (told apart still, a third as strong)
const PAINT := ["6c5753", "535b66", "525f55", "7f6b5b", "6c6e71", "546466", "5d4b4e", "8d887f"]
## A face is put together from: the steel (how light the paint is at each spot, one picture for all colours; what has its own
## colour, castings, lock rods, stickers and plates, where its alpha is low), the paint's colour, the owner's mark and code of
## the batch, and over them what the years left: rust where the paint is gone and what ran down from it, soot, mud, scrapes
## (its colour and its cover). All painted by tools/stage1_ultra/worn.py, which says what each picture holds.
## Hardly two look the same though a batch is still drawn at once: from where a container stands comes which of the two lots
## of wear each leaf of its doors has, and each part of its sides (parted at a weld), and which way about, how much of it, how
## pale and how grey its paint is, and mud on those that stand on the ground. Nothing shines: no metalness, rough all over,
## next to no highlight; none at all on the light renderer (OpenGL: 낮음 and the browser), which is spared the sum. The fine
## renderer adds the grain of the paint close to you.
const CONT_SHADER := """
shader_type spatial;
#define %s
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode diffuse_lambert, specular_disabled, fog_disabled;
// this renderer reckons with colours as they are written and makes light of them at the end, the fine one with light all
// along: the same step is another number in each (the second is the first to the power of 2.2, about)
const float PLAIN = 1.25; const vec2 PALE = vec2(0.903, 0.166); const vec3 MUD = vec3(0.267, 0.240, 0.212);
#else
render_mode diffuse_lambert, fog_disabled;
const float PLAIN = 1.656; const vec2 PALE = vec2(0.80, 0.36); const vec3 MUD = vec3(0.058, 0.047, 0.037);
#endif
uniform sampler2D steel : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D shape : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D wear : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D names : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 paint : source_color = vec3(0.4);
uniform vec3 over : source_color = vec3(1.0);   // the mood's tint on the roofs (snow)
uniform vec2 size = vec2(12.19, 2.59);  // the face's, in metres
varying flat vec4 own;    // this container's: how rusty, how pale, how grey (0 to 1 each), and 1 on the ground
varying flat vec4 lie;    // how the wear lies on this face, its left part and its right: which way about, which of the two (0 or 1 each)
varying flat vec2 bent;   // which way about its dents are, and where the left part ends
void vertex() {
	ivec3 at = ivec3(round(MODEL_MATRIX[3].xyz * 10.0)) + 4096;
	uint h = uint(at.x) * 73856093u ^ uint(at.y) * 19349663u ^ uint(at.z) * 83492791u;
	h = (h ^ (h >> 13u)) * 1274126177u; h ^= h >> 16u;
	own = vec4(float(h & 255u), float((h >> 8u) & 255u), float((h >> 16u) & 255u), 0.0) / 255.0;
	own.w = MODEL_MATRIX[3].y < 2.0 ? 1.0 : 0.0;
	uint f = (h ^ (NORMAL.x + NORMAL.y + NORMAL.z > 0.0 ? 1540483477u : 0u)) * 2654435761u; f ^= f >> 15u;   // (its two ends, or sides, not alike)
	lie = vec4(float(f & 1u), float((f >> 1u) & 1u), float((f >> 2u) & 1u), float((f >> 3u) & 1u));
	if (lie.y == lie.w) lie.z = lie.x;   // (the same lot on both parts goes on over the middle: the other way about it would be its own mirror)
	bent = vec2(float((f >> 4u) & 1u), 0.5);
#ifdef SIDE
	int seam = int((f >> 5u) & 3u);   // (a weld between two of its sheets: worn.py's side_height)
	bent.y = size.x > 9.0 ? vec4(0.2993, 0.4029, 0.5065, 0.5971)[seam] : vec4(0.2381, 0.4215, 0.6048, 0.4215)[seam];
#endif
}
vec2 lot(vec2 how, vec2 uv) { return vec2(how.x > 0.5 ? 1.0 - uv.x : uv.x, (clamp(uv.y, 0.002, 0.998) + how.y) * 0.5); }   // (the two lots one under the other in the picture)
void fragment() {
	vec4 b = texture(steel, UV);
	vec3 shade = b.rgb * PLAIN;           // (the paint's own colour stands at 0.80 in the picture: worn.py's PLAIN)
	vec3 tint = paint * (PALE.x + PALE.y * own.y); tint = mix(tint, vec3(dot(tint, vec3(0.30, 0.59, 0.11))), 0.45 * own.z);
	vec3 c = mix(b.rgb, tint * shade, clamp((b.a - 0.12) * 1.25, 0.0, 1.0));
#ifdef SIDE
	// the owner's mark on the left, the code on the right: two blocks of the one picture, 341.33 by 128 of the side's 384 high
	float len = size.x > 9.0 ? 1536.0 : 768.0; bool right = UV.x > 0.5; vec2 to = vec2(len / 682.6667, 3.0);
	vec2 dx = dFdx(UV) * to; vec2 dy = dFdy(UV) * to;
	vec2 q = (UV * vec2(len, 384.0) - (right ? vec2(len - 374.0, 34.0) : vec2(26.0, 104.0))) / vec2(341.3333, 128.0);
	if (q.x > 0.0 && q.y > 0.0 && q.x < 1.0 && q.y < 1.0) {
		vec4 t = textureGrad(names, vec2((q.x + (right ? 1.0 : 0.0)) * 0.5, q.y), dx, dy);
		c = mix(c, t.rgb * shade, t.a);
	}
#endif
	bool turned = bent.x > 0.5; vec2 w = vec2(turned ? 1.0 - UV.x : UV.x, UV.y);
#ifdef ROOF
	bool over_ = lie.y > 0.5; if (over_) w.y = 1.0 - w.y;
	vec3 n = texture(shape, w).rgb; if (over_) n.y = 1.0 - n.y;
	vec4 v = texture(wear, w);
#else
	// each leaf of the doors, and the sheets on either side of a weld, with wear of their own (there the one fades into the other)
	vec3 n = texture(shape, w).rgb; float past = UV.x - bent.y; vec2 gx = dFdx(UV) * vec2(1.0, 0.5); vec2 gy = dFdy(UV) * vec2(1.0, 0.5);
	vec4 v = textureGrad(wear, lot(past < 0.0 ? lie.xy : lie.zw, UV), gx, gy);
#ifdef SIDE
	if (abs(past) < 0.04 && lie.y != lie.w) {
		vec4 u = textureGrad(wear, lot(past < 0.0 ? lie.zw : lie.xy, UV), gx, gy); float m = 0.5 - 0.5 * smoothstep(0.0, 0.04, abs(past));
		float both = mix(v.a, u.a, m); v = vec4(mix(v.rgb * v.a, u.rgb * u.a, m) / max(both, 0.001), both);
	}
#endif
#endif
	if (turned) n.x = 1.0 - n.x;
	float a = v.a;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	// close to it: flakes, pits and hairlines in the paint, and the rust's edge torn by them
	float near = 1.0 - smoothstep(5.0, 13.0, length(VERTEX));
	vec3 g = mix(vec3(0.5), texture(grain, UV * size * 2.4 + own.xy * 7.0).rgb, near);
	c *= 0.60 + 0.8 * g.r; a += (g.r - 0.5) * 3.0 * a * (1.0 - a); n.xy += (g.gb - 0.5) * (0.12 + 0.14 * a);
#endif
	a = clamp(a * (0.74 + 0.42 * own.x), 0.0, 1.0);
	c = mix(c, v.rgb, a);
#ifndef ROOF
	c = mix(c, MUD, own.w * 0.42 * smoothstep(0.66, 1.06, UV.y + 0.16 * v.a));   // (mud thrown up)
#endif
	ALBEDO = c * over;
	NORMAL_MAP = n; NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = 0.86 + 0.10 * a; METALLIC = 0.0; SPECULAR = 0.18;
}
"""
## a container's three materials (Gfx.box3's surfaces: the doors' ends, top and bottom, the sides): the doors per colour, the
## roofs per colour and length (snow's tint on them in the snowy night, the file's e6effc; none in the other moods), the sides
## with the batch's own mark and code. Kept: the docks' stages share them
static var _cont := {}
static func container(ci: int, long: bool, snow: bool) -> Array:
	var ln := 12.19 if long else 6.06; var L := "long" if long else "short"
	return [_face("DOOR", ci, "door", "door", Vector2(2.44, 2.59), "", false), _face("ROOF", ci, "roof", "roof", Vector2(ln, 2.44), "", snow),
		_face("SIDE", ci, "side_" + L, L, Vector2(ln, 2.59), "cont_name_%d_%d.webp" % [ci, 1 if long else 0], false)]
static func _face(kind: String, ci: int, steel: String, worn: String, size: Vector2, names: String, snow: bool) -> ShaderMaterial:
	var k := "%s%d%s%s" % [kind, ci, size, snow]
	if not _cont.has(k):
		var m := ShaderMaterial.new(); m.shader = Gfx.shader(CONT_SHADER % kind); _cont[k] = m
		m.set_shader_parameter("steel", tex("cont_%s.webp" % steel)); m.set_shader_parameter("shape", tex("cont_%s_n.png" % steel)); m.set_shader_parameter("wear", tex("cont_wear_%s.webp" % worn))
		if names != "": m.set_shader_parameter("names", tex(names))
		if Gfx.fplus: m.set_shader_parameter("grain", tex("cont_grain.webp"))
		m.set_shader_parameter("paint", Color(PAINT[ci])); m.set_shader_parameter("size", size)
		if snow: m.set_shader_parameter("over", Color("e6effc"))
	return _cont[k]

# ---------------- the cranes and the crates, grown old beside them ----------------
## (1.107.0, C-ㅁ-13: the owner's "어", yes, to ageing the yellow cranes and the wooden crates in the same way, as they stood out
## beside the worn containers more than before) The file has the cranes in one flat shining yellow (cfa72c, roughness 0.48, metalness
## 0.42) and the crates in new orange boards. Where they stand, how big they are, what they stop and how a crate breaks are as they were.
## Both shaders reckon with colours as they are written (their pictures and numbers come in so), and make light of them at the
## end for the fine renderer, as the light one does of itself: so one and the same number does for both
const OLD_GLSL := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode diffuse_lambert, specular_disabled, fog_disabled;
#define LIT(c) (c)
#else
render_mode diffuse_lambert, fog_disabled;
#define LIT(c) ((c) * ((c) * ((c) * 0.305306011 + 0.682171111) + 0.012522878))
#endif
const vec3 MUD = vec3(0.220, 0.192, 0.161);
"""
## What the cranes' yellow has faded to. Their steel is a beam at a time (each point says which sheet it is of, where on it, how big it is:
## tools/stage1_ultra/crane_wreck.py): plates bolted over the joints, rust from the edges, the plates, the bolts and the foot, and in patches
## where crane_worn.webp has it (tools/stage1_ultra/worn_yard.py), what ran down from all of it, soot from under the top, mud on the foot.
## ((다음 버전), C-ㅁ-15, the owner's "크레인은 곳곳이 심각하게 찌그러지고 휘어서 곧 쓰러질것처럼 보이게해") And the sheets are bent now (CraneWreck):
## each point says too how shut in it is, how badly the steel was wrenched there, whether it stands out or was driven in, and how freely it
## hangs. Where it was wrenched the paint is off in flakes and it rusts, its ridges are scraped bare, dirt lies in its hollows; what hangs
## swings, and the whole of it stirs a little, more the higher (by the game's clock, as the sea and the snow)
const CRANE := "7a715d"
const CRANE_SHADER := OLD_GLSL + """
stencil_mode write, compare_always, 5;   // (MoonShadow.FUR: it takes the moon's shadow, not the screen's occlusion, which made black holes of its dents; how shut in each of its points is, it knows itself)
uniform sampler2D steel : filter_linear_mipmap_anisotropic, repeat_enable;   // (three measures, no colours: where rust begins first, its torn edge, what ran down)
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 paint = vec3(0.5, 0.45, 0.3);
uniform float time = 0.0;
const vec3 DEEP = vec3(0.200, 0.157, 0.122); const vec3 RUST = vec3(0.290, 0.227, 0.180); const vec3 THIN = vec3(0.357, 0.290, 0.235);   // (the containers')
const vec3 RUN = vec3(0.333, 0.255, 0.184); const vec3 SOOT = vec3(0.125, 0.122, 0.114); const vec3 SCRAPED = vec3(0.470, 0.440, 0.405);
varying flat vec4 own;    // this beam's: where on the picture each of its sheets lies (two), how rusty, how pale
varying flat vec4 face;   // this sheet's: how far across and how far up, in metres, 1 if it stands upright, and what it is of (0 painted, 1 rope, 2 glass, 3 bare)
varying vec4 gone;        // how open to the air, how torn, whether in (0) or out (1), how freely it hangs
varying float high;       // over the ground, m
void vertex() {
	float id = floor(UV2.x * 0.125); float two = abs(UV2.y); float kind = floor(two / 64.0);
	face = vec4(UV2.x - id * 8.0, two - kind * 64.0, UV2.y > 0.0 ? 1.0 : 0.0, kind); gone = COLOR;
	ivec2 at = ivec2(round(MODEL_MATRIX[3].xz)) + 4096; uint h = (uint(id) / 8u) * 73856093u ^ uint(at.x) * 19349663u ^ uint(at.y) * 83492791u;
	h = (h ^ (h >> 13u)) * 1274126177u; h ^= h >> 16u;
	own = vec4(float(h & 255u), float((h >> 8u) & 255u), float((h >> 16u) & 255u), float(h >> 24u)) / 255.0;
	float up = max(0.0, VERTEX.y - 2.3) / 18.7; float w = float(at.x + at.y);
	VERTEX.xz += vec2(sin(time * 0.67 + w), sin(time * 0.49 + w * 1.7)) * 0.020 * up * up + vec2(sin(time * 1.31 + own.x * 6.3), sin(time * 1.07 + own.y * 6.3)) * 0.28 * COLOR.a;
	own.xy += vec2(0.31, 0.57) * mod(id, 8.0); high = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}
void fragment() {
	vec2 p = UV; float len = max(face.x, face.y); float wide = min(face.x, face.y); bool tall = face.y >= face.x; float off = length(VERTEX); float near = 1.0 - smoothstep(5.0, 13.0, off);
	float torn = gone.y; float out_ = gone.z * 2.0 - 1.0; vec3 g = vec3(0.5); vec3 c; vec2 w = vec2(0.0); float on = 1.0; float rough = 0.96;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	g = mix(g, texture(grain, p * 2.4 + own.xy * 7.0).rgb, near);
#endif
	if (face.w > 0.5 && face.w < 1.5) {   // a rope of steel wire: its strands run round it
		float k = p.y * 16.0 + p.x / face.x * 2.0; float s = mix(0.5, abs(fract(k) * 2.0 - 1.0), clamp(1.5 - fwidth(k) * 2.0, 0.0, 1.0)); float r = texture(steel, vec2(own.x, p.y * 0.21 + own.y)).r;
		c = mix(vec3(0.155, 0.145, 0.137), RUST, 0.75 * smoothstep(0.45, 0.8, r)) * (0.55 + 0.75 * s);
	} else if (face.w > 1.5 && face.w < 2.5) {   // a pane of the cab: dusty, cracked from where it was hit, some of it out
		vec2 v = p - face.xy * (0.3 + 0.4 * own.zw); float a = atan(v.y, v.x) / 6.2832 * (7.0 + floor(own.z * 5.0)); float r = length(v); vec2 rim = min(p, face.xy - p);
		float ray = fract(a + 0.35 * sin(r * 9.0 + own.w * 6.0)); float line = min(ray, 1.0 - ray) * r; float ring = abs(fract(r * 3.3 + 0.25 * sin(floor(a) * 2.4)) - 0.5) / 3.3; float px = fwidth(p.x) + fwidth(p.y);
		float hole = step(0.42 + 0.5 * fract(sin(floor(a) * 12.99 + floor(r * 3.3) * 78.2) * 437.5), torn * (1.25 - r)); float dust = texture(steel, p * 0.5 + own.xy).g;
		c = mix(vec3(0.085, 0.090, 0.092), vec3(0.265, 0.258, 0.240), 0.25 + 0.5 * dust); c = mix(c, vec3(0.42), 0.6 * (1.0 - smoothstep(0.004, 0.006 + px, min(line, ring + 0.02 * step(r, 0.12))))); c = mix(c, vec3(0.030), hole);
		c = mix(c, vec3(0.10, 0.095, 0.09), 1.0 - smoothstep(0.035, 0.04 + px, min(rim.x, rim.y))); rough = mix(0.38, 0.9, max(hole, dust)); on = 0.0;
	} else {
	float q = tall ? p.y : p.x; float u = (tall ? p.x : p.y) - wide * 0.5; float px = fwidth(q) + fwidth(u);
	vec2 rim = min(p, face.xy - p); float e = max(0.0, min(rim.x, rim.y));   // (to its nearest edge)
	// the lengths it is made of, a plate over each joint between two of them, bolts through the plate in four rows
	float n = max(1.0, round(len / 4.4)); float k = q / len * n; float j = (k - round(k)) * len / n;
	float at = round(k) > 0.5 && round(k) < n - 0.5 ? 1.0 : 0.0;
	float past = max(abs(j) - 0.26, abs(u) - (wide * 0.5 - 0.05));   // (over the plate's border, under 0 on it)
	float plate = at * (1.0 - smoothstep(-0.5 * px - 0.002, 0.5 * px + 0.002, past)); float close = 1.0 - smoothstep(9.0, 24.0, off);
	float m = max(1.0, floor((wide - 0.16) / 0.15)); float cw = (wide - 0.12) / m;
	vec2 b = vec2((fract(u / cw + 0.5 * m) - 0.5) * cw, (fract(j / 0.13) - 0.5) * 0.13); float bd = length(b); float bolt = plate * close * (1.0 - smoothstep(0.018, 0.024, bd));
	// how old it is here
	vec2 t = p * 0.36 + own.xy; vec3 f = texture(steel, t).rgb; float slow = texture(steel, t * 0.23 + own.yx).r;
	float foot = 1.0 - smoothstep(0.0, 1.9, high);
	float rust = f.r + 0.24 * (f.g - 0.5) - (tall ? 0.975 : 1.05) + 0.34 * exp(-e * 22.0) + (tall ? 0.04 : 0.17) * exp(-e * 5.0)   // (a girder's more from its edges in than in patches of its own)
		+ 0.24 * at * close * exp(-abs(past) * 55.0) + 0.20 * plate * close * exp(-bd * bd * 900.0)
		+ 0.27 * foot * foot + 0.22 * (slow - 0.5) + 0.12 * (own.z - 0.5) + 0.16 * (g.r - 0.5);
	float old = rust; rust += torn * (0.52 + 0.75 * f.g) + (face.w > 2.5 ? 1.0 : 0.0);   // (off where it was wrenched: that rust is young, not as dark)
	// its paint: each length its own, paler where the sun had it longest
	c = paint * (0.86 + 0.24 * slow + 0.08 * fract((floor(k) + own.w * 7.0) * 0.618)) * (0.92 + 0.16 * g.r);
	c = mix(c, vec3(dot(c, vec3(0.30, 0.59, 0.11)) * 1.08), 0.34 * smoothstep(0.40, 0.95, slow) + 0.14 * own.w);
	c *= 1.0 + 0.07 * plate - 0.34 * at * close * exp(-past * past * 9000.0) - 0.30 * plate * close * exp(-abs(bd - 0.027) * 260.0);
	// what ran down it: soot from under its top, rust from there, from the plates and from the patches
	if (face.z > 0.5) {
		float col = texture(steel, vec2(p.x * 0.83 + own.x, own.y)).r; vec2 far = texture(steel, vec2(p.x * 0.37 + own.y, own.x)).rg;
		c = mix(c, SOOT, 0.50 * smoothstep(0.35, 0.95, far.r) * exp(-p.y / (0.30 + 2.2 * col)) * (0.6 + 0.4 * f.g));
		float below = tall && at > 0.5 && j > 0.26 ? exp(-(j - 0.26) / (0.08 + 1.5 * far.g * far.g)) : 0.0;
		c = mix(c, RUN, 0.86 * max(max(below, exp(-p.y / (0.06 + 0.9 * far.g * far.g))) * smoothstep(0.42, 0.85, col), f.b) * (0.6 + 0.4 * f.g));
	}
	// the rust, thin and light at its rim, dark in the middle, its stain in the paint round it
	on = smoothstep(0.0, 0.045, rust); float deep = smoothstep(0.04, 0.36, old + 0.10 * torn + 0.14 * (f.g - 0.5));
	c = mix(c, RUN, 0.40 * smoothstep(-0.13, 0.02, rust) * (0.55 + 0.45 * f.g));
	c = mix(c, mix(mix(THIN, RUST, smoothstep(0.0, 0.35, deep)), DEEP, smoothstep(0.35, 1.0, deep)) * (0.74 + 0.52 * f.g), on * (0.80 + 0.16 * deep));
	// where it was folded and hit: its ridges scraped to the metal, dirt in its hollows
	c = mix(c, SCRAPED * (0.72 + 0.56 * f.g), 0.78 * on * smoothstep(0.30, 0.80, torn) * smoothstep(0.15, 0.75, out_ + 0.5 * (f.r - 0.5)));
	c *= 1.0 - 0.20 * smoothstep(0.05, 0.9, -out_) * smoothstep(0.05, 0.6, torn + 0.3);
	c = mix(c, MUD, 0.55 * (1.0 - smoothstep(0.05, 0.5 + 0.9 * f.g, high)));
	// its edges and the plates' not quite sharp, the bolts round
	w = vec2((1.0 - smoothstep(0.0, 0.03, face.x - p.x)) - (1.0 - smoothstep(0.0, 0.03, p.x)), (1.0 - smoothstep(0.0, 0.03, p.y)) - (1.0 - smoothstep(0.0, 0.03, face.y - p.y))) * 0.5;
	vec2 lie = plate * b / 0.024 * (1.0 - smoothstep(0.016, 0.025, bd)) * 0.75; float lip = at * exp(-past * past * 14000.0) * 0.5;
	if (abs(j) - 0.26 > abs(u) - (wide * 0.5 - 0.05)) lie.y += sign(j) * lip; else lie.x += sign(u) * lip;
	w += tall ? vec2(lie.x, -lie.y) : vec2(lie.y, -lie.x); w *= close * step(0.12, wide);
	}
	vec3 flat_ = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); if (dot(flat_, VERTEX) > 0.0) flat_ = -flat_;
	NORMAL = normalize(mix(NORMAL, flat_, 0.6 * smoothstep(0.08, 0.45, torn) * step(face.w, 0.5)));   // (wrenched steel lies in flats with creases between them)
	c *= sqrt(mix(0.20, 1.0, gone.x));   // (shut in: under a plate, in a fold, inside a tear; the root, as these are colours as they are written)
	w += (g.gb - 0.5) * (0.12 + 0.14 * on);
	ALBEDO = LIT(clamp(c, 0.0, 1.0)); NORMAL_MAP = vec3(clamp(w, -0.9, 0.9) * 0.5 + 0.5, 1.0); NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = min(rough, 0.86 + 0.10 * on); METALLIC = 0.0; SPECULAR = 0.18;
}
"""
## The crates' boards gone grey, cracked and shrunk: one of crate_worn.webp's four sides on each face, either way about, some
## crates paler, some greyer, the foot of all of them damp; snow's tint on them in the snowy night (the file's e6eef8)
const CRATE_SHADER := OLD_GLSL + """
uniform sampler2D wood : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D shape : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 over = vec3(1.0);
varying flat vec4 own;   // this crate's: how light, how grey, how damp (0 to 1 each); and 1 on a face that stands upright
varying flat vec3 lie;   // this face's: which of the four sides (its place in the picture), and which way about
void vertex() {
	ivec3 at = ivec3(round(MODEL_MATRIX[3].xyz * 10.0)) + 4096;
	uint h = uint(at.x) * 73856093u ^ uint(at.y) * 19349663u ^ uint(at.z) * 83492791u;
	h = (h ^ (h >> 13u)) * 1274126177u; h ^= h >> 16u;
	own = vec4(float(h & 255u), float((h >> 8u) & 255u), float((h >> 16u) & 255u), 0.0) / 255.0; own.w = abs(NORMAL.y) < 0.5 ? 1.0 : 0.0;
	uint f = (h ^ uint(int(dot(NORMAL, vec3(1.0, 2.0, 4.0)) + 8.5)) * 1540483477u) * 2654435761u; f ^= f >> 15u;
	lie = vec3(float(f & 1u), float((f >> 1u) & 1u), float((f >> 2u) & 1u));
}
void fragment() {
	bool turned = lie.z > 0.5; vec2 at = (clamp(vec2(turned ? 1.0 - UV.x : UV.x, UV.y), 0.0015, 0.9985) + lie.xy) * 0.5;
	vec3 c = texture(wood, at).rgb; vec3 n = texture(shape, at).rgb; if (turned) n.x = 1.0 - n.x;
	float l = dot(c, vec3(0.30, 0.59, 0.11)); c = mix(c, vec3(l), 0.45 * own.y) * (0.88 + 0.24 * own.x);
	float damp = own.w * smoothstep(0.70, 1.02, UV.y + 0.34 * (0.42 - l) + 0.10 * own.z); c = mix(c, c * 0.42 + MUD * 0.16, 0.85 * damp);
	ALBEDO = LIT(c * over); NORMAL_MAP = n; NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = 0.94; METALLIC = 0.0; SPECULAR = 0.15;
}
"""
static var _old := {}
## a colour as it is written (given to the fine renderer as a Color it would be made light of on the way)
static func _written(c: String) -> Vector3: var q := Color(c); return Vector3(q.r, q.g, q.b)
static func crane() -> ShaderMaterial:
	if not _old.has("crane"):
		var m := ShaderMaterial.new(); m.shader = Gfx.shader(CRANE_SHADER); _old["crane"] = m
		m.set_shader_parameter("steel", tex("crane_worn.webp")); m.set_shader_parameter("paint", _written(CRANE))
		if Gfx.fplus: m.set_shader_parameter("grain", tex("cont_grain.webp"))
	return _old["crane"]
static func crate(snow: bool) -> ShaderMaterial:
	var k := "crate_snow" if snow else "crate"
	if not _old.has(k):
		var m := ShaderMaterial.new(); m.shader = Gfx.shader(CRATE_SHADER); _old[k] = m
		m.set_shader_parameter("wood", tex("crate_worn.webp")); m.set_shader_parameter("shape", tex("crate_worn_n.webp"))
		if snow: m.set_shader_parameter("over", _written("e6eef8"))
	return _old[k]
## the jersey barrier as three.js's ExtrudeGeometry makes it from the browser game's profile: 3 m long with a bevel 0.02 m
## deep and 0.015 m out in two steps at each end, flat-shaded, textured in metres (its WorldUVGenerator), centred
static func jersey_mesh() -> ArrayMesh:
	var prof := PackedVector2Array([Vector2(-0.32, 0), Vector2(0.32, 0), Vector2(0.3, 0.08), Vector2(0.12, 0.3), Vector2(0.1, 0.82), Vector2(-0.1, 0.82), Vector2(-0.12, 0.3), Vector2(-0.3, 0.08)])
	var n := prof.size()
	# the bevel's rings: each point pushed out along its corner's mitre (three.js getBevelVec: one unit off both edges, at
	# most the square root of 2), by the step's size; the steps at a quarter circle, as three.js lays them
	var mv := PackedVector2Array()
	for i in n:
		var e0 := (prof[i] - prof[(i - 1 + n) % n]).normalized(); var e1 := (prof[(i + 1) % n] - prof[i]).normalized()
		var o0 := Vector2(e0.y, -e0.x); var o1 := Vector2(e1.y, -e1.x)   # (outward: the profile runs anticlockwise)
		var m := o0 + o1; m = m / maxf(m.dot(o1), 1e-4)
		if m.length_squared() > 2.0: m = m.normalized() * sqrt(2.0)
		mv.push_back(m)
	var q := PI / 4.0
	var layers := [[-0.02, 0.0], [-0.02 * cos(q), 0.015 * sin(q)], [0.0, 0.015], [3.0, 0.015], [3.0 + 0.02 * cos(q), 0.015 * sin(q)], [3.02, 0.0]]
	var rings: Array[PackedVector3Array] = []
	for L: Array in layers:
		var r := PackedVector3Array()
		for i in n: var p := prof[i] + mv[i] * float(L[1]); r.push_back(Vector3(p.x, p.y, float(L[0])))
		rings.push_back(r)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for li in layers.size() - 1:
		var r0 := rings[li]; var r1 := rings[li + 1]
		for i in n:
			var j := (i + 1) % n
			var a := r0[i]; var b := r0[j]; var c := r1[j]; var d := r1[i]
			var ed := prof[j] - prof[i]; var out := Vector3(ed.y, -ed.x, 0.0)
			var flat := absf(a.y - b.y) < absf(a.x - b.x)   # (WorldUVGenerator: across along x or along y, and along the length)
			_jtri(st, [a, b, d], flat, out); _jtri(st, [b, c, d], flat, out)
	var caps := Geometry2D.triangulate_polygon(prof)
	for z: float in [-0.02, 3.02]:
		for t in range(0, caps.size(), 3):
			var pts := []
			for k in 3: pts.push_back(Vector3(prof[caps[t + k]].x, prof[caps[t + k]].y, z))
			_jtri(st, pts, true, Vector3(0, 0, signf(z - 1.5)), true)
	st.generate_tangents()
	return st.commit()
## one of its triangles, turned to face `out` (Godot's front faces turn clockwise), flat, with three.js's texture coordinates
## as Godot reads a picture: three.js turns a picture upside down as it takes it in (flipY), so its v is 1 - v here. With
## the picture repeated that only mirrored it; held at its edges (jersey()) it picks the row drawn out: the bottom one
static func _jtri(st: SurfaceTool, p: Array, flat: bool, out: Vector3, cap := false) -> void:
	var fn: Vector3 = (p[1] - p[0]).cross(p[2] - p[0])
	if fn.length_squared() < 1e-14: return
	if fn.dot(out) > 0.0: p = [p[0], p[2], p[1]]; fn = -fn
	st.set_normal(-fn.normalized())
	for v: Vector3 in p:
		st.set_uv(Vector2(v.x, 1.0 - v.y) if cap else Vector2(v.x if flat else v.y, v.z)); st.add_vertex(v + Vector3(0, 0, -1.5))

# ---------------- light: cones, pools, glows, halos ----------------
## a glow facing you (a three.js Sprite, additive, without fog): the bulbs' and the beacons'
static func glow(map: String, size: float, opacity := 1.0) -> Array:
	var q := QuadMesh.new(); q.size = Vector2(size, size)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = tex(map) as Texture2D; m.albedo_color = Color(1, 1, 1, opacity)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.disable_fog = true
	return [q, ao_aware(Gfx.see_through(m))]
static func halo(at: Node3D, size: float) -> MeshInstance3D:
	var g := glow("glow_red.webp", size); var h := MeshInstance3D.new(); h.mesh = g[0]; h.material_override = g[1]
	h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; at.add_child(h)   # (on the beacon: it blinks with it)
	return h
## the pool of light under a lamp: the file's picture in the lamp's colour, added, with fog; drawn first of the see-through
## things on the ground (Gfx.PRIO_POOL, 1.85.0), so a boot print drawn after it is as dark in its light as out of it
static func pool(lamp: Color, opacity: float) -> Material:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = tex("glow_pool.webp") as Texture2D
	var c := World.lin(lamp); m.albedo_color = Color(c.r, c.g, c.b, opacity)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.render_priority = Gfx.PRIO_POOL   # (1.85.0) before the other see-through things: the boot prints after it darken its light (BootPrints)
	return ao_aware(Gfx.see_through(m))
## (1.82.0) the file multiplies its whole picture by its occlusion after these, as the AO layer here multiplies what shows
## on stage 1 (World): a see-through thing of this stage's own writes for that (Gfx.SHOWN_GLSL's sh_ao; Forward+ only)
static func ao_aware(m: Material) -> Material:
	if m is ShaderMaterial: (m as ShaderMaterial).set_shader_parameter("sh_ao", 1.0)
	return m

## the cone of light under a lamp (the file's coneMat, a three.js ShaderMaterial not tone mapped): strongest a little
## below the lamp, gone at the ground and at the lamp, brightest where you look through its side square on. It writes
## the lamp's colour times alpha with alpha, additively: alpha squared of the colour is added to the screen
const CONE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform vec3 col; uniform float op; uniform float exposure = 1.0;
varying float h;
#define SHOWN_ADD
%s
%s
%s
void vertex() { h = (VERTEX.y + 7.7) / 15.4; }   // (1 at the tip by the lamp, 0 at the ground)
void fragment() {
	float vert = pow(smoothstep(0.0, 0.96, h), 1.45) * (1.0 - smoothstep(0.92, 1.0, h));
	float edge = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.75);
	float a = vert * edge * op;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(unshow(col * a)); ALPHA = a;
#else
	ALBEDO = shown(col, a * a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX).rgb; ALPHA = 1.0;   // (added as shown: Gfx.SHOWN_GLSL)
#endif
}
"""
static var _cone_sh: Shader = null
static func cone(lamp: Color, opacity: float, exposure: float) -> ShaderMaterial:
	if _cone_sh == null: _cone_sh = Shader.new(); _cone_sh.code = CONE_SHADER % [Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL, Gfx.SHOWN_GLSL]
	var m := ShaderMaterial.new(); m.shader = _cone_sh
	m.set_shader_parameter("col", Vector3(lamp.r, lamp.g, lamp.b)); m.set_shader_parameter("op", opacity); m.set_shader_parameter("exposure", Gfx.exposure(exposure))
	ao_aware(m); return m
static func cone_mesh() -> CylinderMesh:
	var cm := CylinderMesh.new(); cm.top_radius = 0.0; cm.bottom_radius = 7.8; cm.height = 15.4; cm.radial_segments = 36; cm.rings = 0; cm.cap_top = false; cm.cap_bottom = false
	return cm

# ---------------- the sky ----------------
## the file's sky: from the horizon to the zenith, the city's glow low down, the moon's glow round it, and thin clouds
## drifting across, lit from the moon's side. Seen from where you stand (the dome stays round the middle of the map, as
## the browser game's; this one looks along the line from your eye), tone mapped as the rest
const SKY_SHADER := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, shadows_disabled;
#else
render_mode unshaded, fog_disabled, cull_front, shadows_disabled;
#endif
uniform vec3 horizon; uniform vec3 zenith; uniform vec3 glow; uniform vec3 cloud;
uniform vec3 moon_dir = vec3(-0.498161, 0.613121, -0.613121);   // (-130, 160, -160), where the moon hangs
uniform float time = 0.0;
%s
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0, a = 0.5;
	mat2 m = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	for (int i = 0; i < 4; i++) { v += a * noise(p); p = m * p * 2.03; a *= 0.5; }
	return v;
}
void vertex() {
%s}
void fragment() {
	vec3 d = normalize(mat3(INV_VIEW_MATRIX) * VERTEX);
	float h = d.y;
	vec3 col = mix(horizon, zenith, smoothstep(0.0, 0.58, max(h, 0.0)));
	col += glow * exp(-max(h, 0.0) * 9.0) * smoothstep(-0.08, 0.02, h);
	float md = max(dot(d, moon_dir), 0.0);
	col += vec3(0.055, 0.075, 0.13) * pow(md, 12.0) * smoothstep(-0.05, 0.12, h);
	col += vec3(0.09, 0.11, 0.18) * pow(md, 64.0);
	if (h > 0.02) {
		vec2 cuv = d.xz / (h + 0.16) * 1.45 + vec2(time * 0.0045, time * 0.0018);
		float c = fbm(cuv);
		float mask = smoothstep(0.46, 0.78, c) * smoothstep(0.02, 0.22, h) * (1.0 - smoothstep(0.25, 0.95, h));
		col = mix(col, cloud * (pow(md, 4.0) * 0.9 + 0.35) + glow * 0.35 * (1.0 - h), mask * 0.42);
	}
	ALBEDO = albedo_of(col);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALPHA = 1.0;
#endif
}
"""

# ---------------- the sea ----------------
## the file's harbour water (a ShaderMaterial of its own): waves that lift the plane, ripples that tilt its light, the sky
## in it at a glance, the moon's glints, the quay lamps' warm streaks, the ship's red beacon, and its own fog mixed in
## before tone mapping (so the far sea goes paler than the yard's fog). Drawn after the fog layer, which would fog it twice
const WATER_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_back, fog_disabled, shadows_disabled;
uniform float time = 0.0; uniform float fog_density = 0.0152;
uniform vec3 deep; uniform vec3 spec; uniform vec3 fog_col;
uniform vec3 moon_dir = vec3(-0.486664, 0.811107, -0.324443);
varying vec3 world;
%s
float wave(vec2 p, float t) {
	return sin(p.x * 0.35 + p.y * 0.22 + t * 1.35) * 0.45 + sin(p.x * -0.28 + p.y * 0.44 + t * 1.05) * 0.30
		+ sin(p.x * 0.85 - p.y * 0.65 + t * 2.15) * 0.15 + sin(p.x * 1.7 + p.y * 1.3 - t * 2.8) * 0.08;
}
void vertex() {
	// (Godot's plane lies in x and z; three.js's lay in x and y, its y our -z, and the waves lifted it along its z, our y)
	VERTEX.y += sin(VERTEX.x * 0.14 + time * 1.1) * 0.16 + cos(-VERTEX.z * 0.11 - time * 0.85) * 0.12;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 uv = world.xz; float e = 0.22;
	float h = wave(uv, time);
	float hx = wave(uv + vec2(e, 0.0), time) - h;
	float hz = wave(uv + vec2(0.0, e), time) - h;
	vec3 N = normalize(vec3(-hx * 1.6, 1.0, -hz * 1.6));
	vec3 V = normalize(CAMERA_POSITION_WORLD - world);
	float fres = pow(1.0 - max(dot(N, V), 0.0), 4.0);
	vec3 col = mix(deep, vec3(0.045, 0.075, 0.13), fres * 0.85);
	vec3 H = normalize(moon_dir + V);
	col += vec3(0.65, 0.78, 1.0) * pow(max(dot(N, H), 0.0), 96.0) * 0.85;
	for (int i = -1; i <= 1; i++) {
		vec3 lp = vec3(40.0, 15.0, float(i) * 22.0);
		vec3 L = normalize(lp - world); float d = length(lp - world);
		float att = clamp(1.0 - d / 120.0, 0.0, 1.0);
		col += spec * pow(max(dot(N, normalize(L + V)), 0.0), 42.0) * att * att * 0.52;
	}
	float rd = length(world.xz - vec2(96.0, 88.0));
	col += vec3(0.6, 0.08, 0.06) * exp(-rd * 0.045) * (0.35 + 0.65 * fres) * 0.25;
	float dist = length(CAMERA_POSITION_WORLD - world);
	col = mix(col, fog_col, clamp(1.0 - exp(-pow(fog_density * dist, 2.0)), 0.0, 1.0));
	ALBEDO = albedo_of(col); ALPHA = 1.0;
}
"""

# ---------------- snow ----------------
## the file's snow: flakes falling at their own speed, swaying on two slow waves and blown east at 0.55 m/s, wrapping
## round a square over the yard; one that lands is let go again from the top at a new place. The file moves each flake
## on the CPU every frame; here each one's place is worked out from the time alone (its fall so far: which fall this is
## gives it its place, and the sway and the wind are summed from when it was let go), so they cost nothing to move. A
## three.js PointsMaterial with its size shrinking with distance (size × the picture's height / 2 / depth), fog on
const SNOW_SHADER := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
#else
render_mode unshaded, fog_disabled, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
#endif
uniform vec4 col : source_color;
uniform sampler2D flake : source_color, filter_linear_mipmap, hint_default_white;
uniform float size = 0.36; uniform float time = 0.0;
uniform float spread = 72.0; uniform float height = 34.0; uniform float sway = 0.95; uniform float vmin = 1.5; uniform float vmax = 2.8;
varying float dist; varying float depth;
#define FOG
%s
float hash12(vec2 p) { vec3 p3 = fract(vec3(p.xyx) * 0.1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
void vertex() {
	// each flake's own numbers: VERTEX x and z (where it first falls, 0..1), y (its sway's phase, 0..1); UV its speed and
	// how far into its first fall it is, UV2 where it is let go from (height - 1 to height + 2)
	float vel = mix(vmin, vmax, UV.x), ph = VERTEX.y * 6.2831853;
	float top = height - 1.0 + 3.0 * UV2.x, span = top - 0.05;
	float c = time * vel / span + UV.y, k = floor(c);
	float ts = (k - UV.y) * span / vel;   // when this fall began
	vec2 p0 = k < 0.5 ? VERTEX.xz : vec2(hash12(vec2(VERTEX.x * 113.1 + k * 1.618, VERTEX.z * 71.7 + k * 0.737)), hash12(vec2(VERTEX.z * 97.3 - k * 1.414, VERTEX.x * 53.9 + k * 2.236)));
	float x = (p0.x * 2.0 - 1.0) * spread + 0.55 * (time - ts) + sway * (cos(0.9 * ts + ph) - cos(0.9 * time + ph)) / 0.9;
	float z = (p0.y * 2.0 - 1.0) * spread + sway * 0.7 * (sin(0.75 * time + 1.3 * ph) - sin(0.75 * ts + 1.3 * ph)) / 0.75;
	VERTEX = vec3(mod(x + spread, 2.0 * spread) - spread, top - fract(c) * span, mod(z + spread, 2.0 * spread) - spread);
	vec3 vp = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dist = length(vp); depth = -vp.z;
	POINT_SIZE = size * VIEWPORT_SIZE.y * 0.5 / max(-vp.z, 0.01);
}
void fragment() {
	vec4 c = col * texture(flake, vec2(POINT_COORD.x, 1.0 - POINT_COORD.y));
	if (c.a <= 0.002) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = c.rgb; ALPHA = c.a;
#else
	vec4 s = shown(sh_show_fog(c.rgb, dist, depth), c.a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#endif
}
"""
static var _snow_sh: Shader = null
## a layer of snow: so many flakes of this size, falling at speeds between these, swaying so much, so opaque, over a
## square so wide, let go from about so high
static func snow(count: int, size: float, vmin: float, vmax: float, sway: float, opacity: float, spread: float, height: float) -> MeshInstance3D:
	if _snow_sh == null: _snow_sh = Shader.new(); _snow_sh.code = SNOW_SHADER % Gfx.SHOWN_GLSL
	var vs := PackedVector3Array(); var u1 := PackedVector2Array(); var u2 := PackedVector2Array()
	var rr := RandomNumberGenerator.new(); rr.seed = FX_SEED + count   # (its own numbers: the game's own draws, and so the fights, untouched)
	for i in count:
		vs.push_back(Vector3(rr.randf(), rr.randf(), rr.randf())); u2.push_back(Vector2(rr.randf(), 0.0))
		# (into its fall as the file starts them, anywhere from 0.2 m to the top: the top's share)
		var top := height - 1.0 + 3.0 * u2[i].x; u1.push_back(Vector2(rr.randf(), clampf((top - rr.randf_range(0.2, height)) / (top - 0.05), 0.0, 0.999)))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_TEX_UV] = u1; a[Mesh.ARRAY_TEX_UV2] = u2
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, a)
	var sm := ShaderMaterial.new(); sm.shader = _snow_sh
	var c := World.lin("f0f6ff"); sm.set_shader_parameter("col", Color(c.r, c.g, c.b, opacity)); sm.set_shader_parameter("flake", tex("glow_flake.webp")); ao_aware(sm)
	for kv: Array in [["size", size], ["spread", spread], ["height", height], ["sway", sway], ["vmin", vmin], ["vmax", vmax]]: sm.set_shader_parameter(kv[0], kv[1])
	var n := MeshInstance3D.new(); n.name = "Snow"; n.mesh = m; n.material_override = sm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 500, 800)); n.layers = 1 << (Gfx.MAIN_ONLY - 1)   # (not in the occlusion's depth picture)
	return n

# ---------------- mist ----------------
## (1.83.0) the file's mist in its moods without snow (1-1 and 1-2; since 1.85.0 its plain night): 340 warm motes drifting on the sea breeze over the
## yard, each at its own slow pace (to 0.22 m/s across, 0.08 up or down), wrapping round the yard's 128 m and from 0.6 to
## 15 m up. The file moves them every frame; here each one's place is worked out from the time. A three.js PointsMaterial
## with no picture: squares, their size shrinking with distance (0.16 × the picture's height / 2 / depth), added to the
## picture at 0.34, fogged (three.js fogs it before adding it, so a far mote adds a little of the fog's colour)
const MOTES_SHADER := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
#else
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
#endif
uniform vec4 col : source_color;
uniform float size = 0.16; uniform float time = 0.0;
varying float dist; varying float depth;
#define SHOWN_ADD
%s
void vertex() {
	// each mote's own numbers: VERTEX where it starts, UV its speed across (x, z) and UV2.x up
	vec3 p = VERTEX + vec3(UV.x, UV2.x, UV.y) * time;
	VERTEX = vec3(mod(p.x + 64.0, 128.0) - 64.0, 0.6 + mod(p.y - 0.6, 14.4), mod(p.z + 64.0, 128.0) - 64.0);
	vec3 vp = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dist = length(vp); depth = -vp.z;
	POINT_SIZE = size * VIEWPORT_SIZE.y * 0.5 / max(-vp.z, 0.01);
}
void fragment() {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = col.rgb; ALPHA = col.a;
#else
	ALBEDO = shown(sh_show_fog(col.rgb, dist, depth), col.a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX).rgb; ALPHA = 1.0;   // (added as shown)
#endif
}
"""
static var _motes_sh: Shader = null
## the mist's motes, from the file's own generator where it drew them (FX_AT "motes": straight after its ship's lit
## windows; the generator ends where the file's did, kept as the node's "fx_ok")
static func motes() -> MeshInstance3D:
	if _motes_sh == null: _motes_sh = Shader.new(); _motes_sh.code = MOTES_SHADER % Gfx.SHOWN_GLSL
	var fx := fx_at(FX_AT.motes)
	var vs := PackedVector3Array(); var u1 := PackedVector2Array(); var u2 := PackedVector2Array()
	for i in 340:
		vs.push_back(Vector3(fx.rng(-64, 64), fx.rng(0.6, 15.0), fx.rng(-64, 64)))
		var vx := fx.rng(-0.22, 0.22); var vy := fx.rng(-0.08, 0.08); var vz := fx.rng(-0.22, 0.22)
		u1.push_back(Vector2(vx, vz)); u2.push_back(Vector2(vy, 0.0))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_TEX_UV] = u1; a[Mesh.ARRAY_TEX_UV2] = u2
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, a)
	var sm := ShaderMaterial.new(); sm.shader = _motes_sh
	var c := World.lin("ffdfa8"); sm.set_shader_parameter("col", Color(c.r, c.g, c.b, 0.34)); ao_aware(sm)
	var n := MeshInstance3D.new(); n.name = "Motes"; n.mesh = m; n.material_override = sm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-66, 0, -66), Vector3(132, 16, 132)); n.layers = 1 << (Gfx.MAIN_ONLY - 1)   # (not in the occlusion's depth picture)
	n.set_meta("fx_ok", fx.s == fx_at(FX_AT.motes_end).s)
	return n

# ---------------- the night round the yard: built once ----------------
var root: Node3D
var sky: ShaderMaterial
var water: ShaderMaterial
var mast: MeshInstance3D
var stars: Array[MeshInstance3D] = []
var _t := 0.0

## the file draws its city, stars and ship from its own generator (mulberry32 from 20261217, the one that paints its
## textures), so the night has its own shape; these are how many numbers it had drawn when each part began (bake.js
## counts them: tools/stage1_ultra/bake.json "night"). Its state only steps by 0x6D2B79F5 a draw, so the game starts
## each part where the file did without drawing what came before (the textures in between are baked). Its mist's motes
## next (1.83.0: 340 of them, six numbers each)
const FX_SEED := 20261217
const FX_AT := {"city": 560010, "moon": 564683, "deck": 564795, "bridge": 565262, "end": 565547, "motes": 565547, "motes_end": 567587}
## the generator as the file had it after so many draws
static func fx_at(n: int) -> World.Rng:
	var r := World.Rng.new(0); r.s = (FX_SEED + n * 0x6D2B79F5) & 0xFFFFFFFF
	return r
var fx_ok := {}   # (each part drew as many numbers as the file's did: the generator ends where the next part begins)

## the file's backdrop: the city round the yard (64 blocks, their lit windows warm and cool), the stars in three colours,
## the moon, the sea and the container ship at the quay with its bridge lit and its red beacon. As the browser game's
## night: the city, its windows, the stars and the moon take no fog (after the fog layer); the ship and its windows do
func _init(w: World) -> void:
	root = Node3D.new(); root.name = "UltraNight"; root.visible = false; w.add_child(root)
	sky = ShaderMaterial.new(); var ssh := Shader.new(); ssh.code = SKY_SHADER % [Gfx.ALBEDO_GLSL, Gfx.SKY_BACK]; sky.shader = ssh; sky.render_priority = Gfx.PRIO_SKY
	var sil_a := Gfx.backdrop(Gfx.unlit(World.lin(Color(0.006, 0.009, 0.018)), false)); var sil_b := Gfx.backdrop(Gfx.unlit(World.lin(Color(0.011, 0.015, 0.029)), false))
	var st_a := SurfaceTool.new(); st_a.begin(Mesh.PRIMITIVE_TRIANGLES); var st_b := SurfaceTool.new(); st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var warm := PackedVector3Array(); var cool := PackedVector3Array()
	var fx := fx_at(FX_AT.city)
	for i in 64:
		var a := (i / 64.0) * TAU; var r := fx.rng(195, 245); var h := fx.rng(10, 58); var bw := fx.rng(10, 24)
		if cos(a) > 0.55: continue   # (the sea side stays open)
		var pos := Vector3(cos(a) * r, h / 2 - 2, sin(a) * r)
		var bm := BoxMesh.new(); bm.size = Vector3(bw, h, fx.rng(10, 22))
		(st_b if i % 3 else st_a).append_from(bm, 0, Transform3D(Basis.IDENTITY, pos).looking_at(Vector3(0, h / 2, 0), Vector3.UP))
		for k in ceili(h / 3.2):
			if fx.next() < 0.34:
				var warm_one := fx.next() < 0.72
				(warm if warm_one else cool).push_back(Vector3(pos.x + fx.rng(-bw / 2, bw / 2) * 0.8, fx.rng(1.5, h - 2), pos.z + fx.rng(-3, 3)))
	for pair in [[st_a, sil_a], [st_b, sil_b]]:
		var mi := MeshInstance3D.new(); mi.mesh = pair[0].commit(); mi.material_override = pair[1]; root.add_child(mi)
	root.add_child(Gfx.points(warm, World.lin("ffc67d"), 2.2)); root.add_child(Gfx.points(cool, World.lin("bcd8ff"), 1.8))
	var sp: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for i in 1100:
		var a := fx.rng(0, TAU); var e := fx.rng(0.10, 1.45); var t := fx.next()
		sp[0 if t < 0.35 else (1 if t < 0.78 else 2)].push_back(Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e)) * 340.0)
	for k in 3:
		var s := Gfx.points(sp[k], World.lin([Color(0.72, 0.82, 1.0), Color(0.95, 0.96, 1.0), Color(1.0, 0.88, 0.70)][k]), 1.5, 0.42); root.add_child(s); stars.push_back(s)
	fx_ok.city = fx.s == fx_at(FX_AT.moon).s   # (then the file paints its moon from the same numbers: baked)
	var mq := QuadMesh.new(); mq.size = Vector2(68, 68)
	var mm := StandardMaterial3D.new(); mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.albedo_texture = tex("moon.webp") as Texture2D; mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mm.disable_fog = true; mm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var ms := MeshInstance3D.new(); ms.name = "Moon"; ms.mesh = mq; ms.material_override = Gfx.see_through(mm); ms.position = Vector3(-130, 160, -160); root.add_child(ms)
	# the sea: 340 by 520 m in 64 by 64 squares, east of the quay
	var wp := PlaneMesh.new(); wp.size = Vector2(340, 520); wp.subdivide_width = 63; wp.subdivide_depth = 63
	water = ShaderMaterial.new(); var wsh := Shader.new(); wsh.code = WATER_SHADER % Gfx.ALBEDO_GLSL; water.shader = wsh; water.render_priority = Gfx.PRIO_BACKDROP
	var wm := MeshInstance3D.new(); wm.name = "Sea"; wm.mesh = wp; wm.material_override = water; wm.position = Vector3(67 + 170, -2.4, 0); wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wm.custom_aabb = AABB(Vector3(-180, -5, -270), Vector3(360, 10, 540)); root.add_child(wm)
	# the ship
	var hull := MeshInstance3D.new(); hull.mesh = Gfx.merge_boxes([[32, 15, 230, 0, 5, 0], [26, 4, 20, 0, 4, 118], [24, 26, 18, 0, 25, 88], [18, 8, 12, 0, 42, 88]])
	hull.material_override = Gfx.std(World.lin("2c1f22"), 0.72, 0.35); hull.position = Vector3(96, 0, 0); root.add_child(hull)
	var xf := []; var cols := []
	fx = fx_at(FX_AT.deck)
	var z := -100.0
	while z < 75 and xf.size() < 360:
		var x := -13.0
		while x <= 13 and xf.size() < 360:
			for k in 2 + int(fx.next() * 4):
				if xf.size() >= 360: break
				xf.push_back(Transform3D(Basis.IDENTITY, Vector3(96 + x, 13.8 + k * 2.6, z)))
				# (faded as the yard's are, a third of their colour left, as light as they were: 1.107.0, C-ㅁ-11; an instance colour is read as a screen colour)
				var c := Color(COLORS[int(fx.next() * 8)]); var grey := c.r * 0.30 + c.g * 0.59 + c.b * 0.11; c = c.lerp(Color(grey, grey, grey), 0.65); cols.push_back(World.lin(Color(c.r * 0.62, c.g * 0.62, c.b * 0.62)))
			x += 2.5
		z += 12.6
	fx_ok.deck = fx.s == fx_at(FX_AT.bridge).s
	var bm2 := BoxMesh.new(); bm2.size = Vector3(2.44, 2.59, 12.19)
	var deck := Gfx.multimesh(bm2, xf, cols); var dm := Gfx.std(World.lin("6b453d"), 0.95); dm.vertex_color_use_as_albedo = true; dm.vertex_color_is_srgb = true; deck.material_override = dm; root.add_child(deck)
	var bw2 := PackedVector3Array()
	for i in 95: bw2.push_back(Vector3(96 + fx.rng(-11.5, 11.5), fx.rng(15, 36.5), 78.8 - fx.rng(0, 0.3)))
	fx_ok.bridge = fx.s == fx_at(FX_AT.end).s
	root.add_child(Gfx.points(bw2, World.lin("fff1c9"), 2.6, 1.0, true))   # (the ship's windows do take fog)
	mast = MeshInstance3D.new(); mast.name = "Mast"; var sm := SphereMesh.new(); sm.radius = 0.75; sm.height = 1.5; sm.radial_segments = 12; sm.rings = 8
	mast.mesh = sm; mast.material_override = Gfx.backdrop(Gfx.unlit(World.lin("ff3b3b"), false)); mast.position = Vector3(96, 47, 88); root.add_child(mast)
	halo(mast, 9.0)

## the stage's mood on the sky, the sea and the stars (its style: STAGE_STYLE[1], [6] or [5]). The stars as the file's
## moods show them: 0.42 through the snow, 0.82 on the plain night (1-1 and 1-2) as after the rain, 0.18 fading at dawn
## ("stars")
func tune(S: Dictionary) -> void:
	sky.set_shader_parameter("horizon", _v3(S.horizon)); sky.set_shader_parameter("zenith", _v3(S.zenith))
	sky.set_shader_parameter("glow", _v3(S.glow)); sky.set_shader_parameter("cloud", _v3(S.cloud))
	water.set_shader_parameter("deep", _v3(S.water[0])); water.set_shader_parameter("spec", _v3(S.water[1]))
	water.set_shader_parameter("fog_col", _v3(S.fog)); water.set_shader_parameter("fog_density", float(S.density))
	for s in stars:
		var sm := s.material_override as ShaderMaterial; var c: Color = sm.get_shader_parameter("col"); c.a = float(S.stars); sm.set_shader_parameter("col", c)

## the time the sky's clouds, the sea and what drifts in the air (the snow, or the mist's motes) move by (the game's
## clock, as the beacons blink by)
func update(t: float, air: Array) -> void:
	_t = fmod(t, 36000.0)
	sky.set_shader_parameter("time", _t); water.set_shader_parameter("time", _t); crane().set_shader_parameter("time", _t)
	for s in air:
		if is_instance_valid(s): ((s as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("time", _t)
