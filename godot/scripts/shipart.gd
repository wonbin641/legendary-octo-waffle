class_name ShipArt
extends RefCounted
## The spaceship's insides (1.107.0, the owner's: "전체적으로 우주선 내부를 이런 테마로 바꿔" with a corridor of their own): an octagon in
## amber gold, ribs of dark brown metal round it, leather, brass, two bright strips along a dark ceiling, a line of light at the foot
## of each wall, windows onto the stars with a bench before them. Its meshes, their light and the pictures of what shines in them are
## made by tools/ship (every surface's light traced once and kept in a picture: the ship's lamps do not light it again); this file
## draws them, puts them where they stand and thins them out at a lower picture quality. What you walk into, hide behind and shoot at
## is Ship's own, as before.

const E_MAX := 6.0        # (tools/ship/build.py's) the brightest a light map holds,
const SHINE_MAX := 16.0   # and a picture of what shines
const DIR := "res://art/ship/"

## the materials, in tools/ship/kit.py's order: colour (sRGB), how much metal, how rough, its square of mats.webp, metres a square, how
## much its picture darkens and lightens it, how much of its relief, the colour worn through at its edges and how much of that
const MATS := [["gold", "c8922e", 0.22, 0.44, 0, 2.0, 1.0, 1.0, "e2bd72", 0.45], ["frame", "3b2516", 0.75, 0.40, 1, 1.0, 1.0, 1.0, "7a5636", 0.55], ["floor", "6f5038", 0.0, 0.42, 2, 1.0, 1.0, 1.0, "7a5a3c", 0.35],
	["leather", "8a4b20", 0.0, 0.50, 3, 0.8, 1.0, 1.0, "a8683a", 0.35], ["brass", "d9a441", 0.92, 0.26, 5, 0.5, 0.8, 1.0, "f0cf86", 0.30], ["ceil", "2c1b10", 0.45, 0.50, 6, 1.0, 1.0, 1.0, "4a3220", 0.40],
	["copper", "b9825a", 0.92, 0.32, 5, 0.5, 1.0, 1.0, "e0a878", 0.30], ["dark", "0a0604", 0.0, 0.85, 1, 1.0, 0.5, 0.5, "0a0604", 0.0], ["glow", "000000", 0.0, 0.40, 0, 2.0, 0.0, 0.0, "000000", 0.0], ["screen", "0c0906", 0.0, 0.18, 0, 2.0, 0.0, 0.0, "000000", 0.0],
	["runner", "5e4430", 0.0, 0.85, 7, 0.5, 1.0, 1.0, "5c3d26", 0.2], ["cream", "e8d8b0", 0.0, 0.45, 0, 2.0, 1.0, 1.0, "ffffff", 0.2], ["face", "ffffff", 0.30, 0.38, 0, 2.0, 0.5, 1.0, "ffffff", 0.0], ["space", "05070c", 0.0, 0.1, 0, 2.0, 0.0, 0.0, "000000", 0.0], ["wood", "8f5c30", 0.0, 0.62, 1, 0.8, 1.6, 1.2, "b98550", 0.55]]
const PAD := 4   # the padded door's square
const RELIEF := [40.0, 6.0, 3.0, 12.0, 1.0, 40.0, 2.5, 2.0]   # how many times as steep as it is each square is drawn (tools/ship/paint.py's)

static var _shaders := {}
static var _mats := {}
static var _tx := {}
static var _res := {}
static var _screens: Array[ShaderMaterial] = []   # (the materials with screens on them)

## how finely it is drawn, by the picture quality: 0 (낮음): no relief on the materials, no picture of the room in what shines (its own light
## stands for it); 1 (보통): both, its pictures read more simply; 2 (from 높음 up): all of it. And how far off the lighter meshes begin
static var fine := 2
const NEAR := [0.3, 0.6, 1.0]
static func fineness(level: int) -> bool:   # (true: it changed)
	var f := clampi(level, 0, 2)
	if f == fine: return false
	fine = f
	for m: Material in _mats.values():
		if m.has_meta("kind"): (m as ShaderMaterial).shader = shader(m.get_meta("kind")); m.set_shader_parameter("mats", mats_tex())
	for n in pieces(): if is_instance_valid(n): (n as GeometryInstance3D).lod_bias = NEAR[fine]
	return true

## 최고 chosen by hand on the computer's own renderer (Finest, 1.107.0): the floors show who stands on them too, as the plates before
## them did (1.106.0). What a floor mirrors is a picture of the bare room, made beforehand; there the engine is handed that picture and
## the light on the floor, and puts what your own eye sees standing on it in its place
static var mirror := false
static func mirrors(on: bool) -> void:
	if on == mirror: return
	mirror = on
	for m: Material in _mats.values():
		if m.has_meta("kind"): (m as ShaderMaterial).shader = shader(m.get_meta("kind"))
const MIRROR_GLSL := """float spec = 0.0; IRRADIANCE = vec4(0.0, 0.0, 0.0, 1.0); RADIANCE = vec4(0.0, 0.0, 0.0, 1.0);
	if (metal < 0.01 && rough < 0.65 && gw.y > 0.7 && m != 8 && m != 9) {   // (the engine lets the less be mirrored the less light falls there; that much is given back)
		spec = 0.5; IRRADIANCE.rgb = soft(base * ld) / max(base, vec3(1e-4)); RADIANCE.rgb = seen * SOFT * so / clamp(dot(ld, vec3(0.3, 0.59, 0.11)) * 8.0, 0.02, 1.0); o = vec3(0.0); mi = vec3(0.0);
	}"""

static func mesh(nm: String) -> ArrayMesh:
	if not _res.has(nm): _res[nm] = load(DIR + nm + ".res")
	return _res[nm]
static func tex(nm: String) -> Texture2D:
	if not _tx.has(nm): _tx[nm] = load(DIR + nm + ".webp")
	return _tx[nm]
## the eight close-up materials, each a picture of its own in one stack
static func mats_tex() -> TextureLayered:   # (at 낮음 one of half the size, a quarter of the video memory: how light and how worn; nothing leans there)
	var nm := "mats" if fine > 0 and ResourceLoader.exists(DIR + "mats.webp") else "mats_low"   # (the web version and the app hold the small one only, 1.107.0)
	if not _tx.has(nm): _tx.erase("mats"); _tx.erase("mats_low"); _tx[nm] = load(DIR + nm + ".webp")
	return _tx[nm]
## a picture of what shines, from the strip its levels lie in (the sharpest on top, each softer one beside the last under it: blurred
## as light, so a lamp stays as bright as it is however rough what mirrors it)
static func shine_tex(nm: String) -> ImageTexture:
	var key := nm + "+"
	if not _tx.has(key):
		var src: Image = (load(DIR + nm + ".webp") as Texture2D).get_image()
		if src.is_compressed(): src.decompress()
		src.convert(Image.FORMAT_RGB8); var w := src.get_width(); var h := src.get_height() * 2 / 3; var bytes := PackedByteArray(); var lw := w; var lh := h; var x := 0; var y := 0
		while true:
			bytes.append_array(src.get_region(Rect2i(x, y, lw, lh)).get_data())
			if lw == 1 and lh == 1: break
			if y == 0: y = h
			else: x += lw
			lw = maxi(1, lw / 2); lh = maxi(1, lh / 2)
		_tx[key] = ImageTexture.create_from_image(Image.create_from_data(w, h, true, Image.FORMAT_RGB8, bytes))
	return _tx[key]

# =====================================================================================================================
# the shaders
# =====================================================================================================================
## how much of the light traced for it is shown (1.121.0, the owner's: "지금 우주선 화면이 너무 눈부셔. 그래서 적이 잘 안보여. 개선해줘"). As it was made it
## filled the screen with strong orange, rows of lamps burnt out white in it, and neither a white robot nor a dark drone stood out of
## that. Its red is taken down the most (so gold stays gold: less of all three alike and it goes rusty), the brightest of it a little
## more than the rest; the big rooms, lit from more sides, more than the corridor (SOFT_BY). A gun's flash and an explosion light the
## walls less than who stands before them (FLARE): with each shot of a burst the whole corridor used to flare up
const SOFT_GLSL := """const vec3 SOFT = vec3(0.52, 0.68, 0.95) * $BY; const float FLARE = 0.45;
vec3 soft(vec3 o) { o *= SOFT; return o / (1.0 + 0.25 * max(o.r, max(o.g, o.b))); }
"""
const SOFT_BY := {"room": "0.9", "hall": "0.85"}   # (the corridor, its corner: 1)
static func _soft(kind: String) -> String: return SOFT_GLSL.replace("$BY", str(SOFT_BY.get(kind, "1.0")))

## the corridor as seen from anywhere in it: which spot of its octagon a line runs into, off the picture of it (tools/ship's shine_tube:
## all round it across, two bays down); p, d: the corridor's own place and way (across from its middle, up, back along it)
const TUBE_GLSL := """
float tube_end(vec3 p, vec3 d) {   // how far on a line leaves it
	vec4 nd = vec4(d.x + d.y, d.y - d.x, d.x - d.y, -d.x - d.y);
	vec4 c = max(vec4(9.7, 9.7, 4.55, 4.55) - vec4(p.x + p.y, p.y - p.x, p.x - p.y, -p.x - p.y), vec4(0.0));
	vec4 t4 = mix(vec4(400.0), c / max(nd, vec4(1e-4)), step(vec4(1e-4), nd));
	float t = min(min(t4.x, t4.y), min(t4.z, t4.w));
	t = min(t, max(d.x > 0.0 ? 5.0 - p.x : p.x + 5.0, 0.0) / max(abs(d.x), 1e-4));
	return min(t, max(d.y > 0.0 ? 6.0 - p.y : p.y, 0.0) / max(abs(d.y), 1e-4));
}
vec3 seen_at(sampler2D pic, vec3 p, vec3 d, float r, float px) {
	float t = tube_end(p, d); $TURN
	vec3 q = p + d * t; float w = 0.03 + t * max(r * r * 1.3, px);
	vec3 s = textureLod(pic, vec2(atan(q.y - 3.0, q.x) / 6.2831853, (q.z + 2.0) / 8.0), clamp(log2(w / 0.06), 0.0, 8.0)).rgb;
	return s * s * 16.0;
}
vec3 lamps_way(vec3 p) { $WAY return vec3(-p.x * 0.55, max(6.2 - p.y, 0.6), 0.0); }   // (towards the lamps overhead)
"""
## where it turns, its two legs run into each other: a line out of the one goes on in the other until it leaves that too; there the west leg ends on the north wall and
## the east leg on the west wall. p, d are the west leg's own (WEST); pe, de the same in the east leg's (EAST)
const TURN_GLSL := """vec3 pe = vec3(p.z + 87.0, p.y, 9.75 - p.x * 0.95); vec3 de = vec3(d.z, d.y, -d.x * 0.95);
	float north = de.x < 0.0 ? max(pe.x + 5.0, 0.0) / -de.x : 400.0; float west = d.x < 0.0 ? max(p.x + 5.0, 0.0) / -d.x : 400.0; t = min(t, north); float te = min(tube_end(pe, de), west); bool east = te >= t;
	if (abs(p.x) > 5.05) east = east || abs(p.x + d.x * te) > 5.0; else if (abs(pe.x) > 5.05) east = east && abs(pe.x + de.x * t) < 5.0;
	if (east) t = te; if (east ? te < west : t >= north) { p = pe; d = de; }"""
const TURN_WAY := "if (p.x > 5.0) return vec3(0.0, max(6.2 - p.y, 0.6), -0.55 * (p.z + 87.0));"

## the same for the big rooms, boxes as they are: where on its walls a line ends, off a picture of all that is seen from its middle
## (tools/ship's shine_room: about the upright across, from overhead to underfoot down)
const ROOM_GLSL := """
uniform vec3 box_lo; uniform vec3 box_hi; uniform vec3 eye_at;
vec3 seen_at(sampler2D pic, vec3 p, vec3 d, float r, float px) {
	vec3 k = mix(vec3(-1.0), vec3(1.0), step(vec3(0.0), d)) * max(abs(d), vec3(1e-4)); vec3 t3 = max((mix(box_lo, box_hi, step(vec3(0.0), d)) - p) / k, vec3(0.0)); float t = min(t3.x, min(t3.y, t3.z));
	vec3 q = p + d * t - eye_at; float l = max(length(q), 0.5);
	vec3 s = textureLod(pic, vec2(atan(q.z, q.x) / 6.2831853, acos(clamp(q.y / l, -1.0, 1.0)) / 3.14159265), clamp(log2((0.004 + t * max(r * r * 1.3, px)) / l / 0.00614), 0.0, 9.0)).rgb;
	return s * s * 16.0;
}
vec3 lamps_way(vec3 p) { vec3 m = (box_lo + box_hi) * 0.5; return vec3((m.x - p.x) * 0.25, max(box_hi.y - p.y, 1.0), (m.z - p.z) * 0.25); }
"""

const BODY := """
shader_type spatial;
render_mode cull_back$AMBIENT;
const int FINE = $FINE;            // (how fine: ShipArt.fine)
uniform sampler2DArray mats : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D light_map : filter_linear, repeat_disable;
uniform sampler2D shine : filter_linear_mipmap, repeat_enable;
uniform mat4 into;               // from the world to the corridor's own measure
uniform float screens = 1.0;      // how bright the screens are now
$SOFT$CORE
varying flat vec4 v_base; varying flat vec4 v_worn; varying flat vec4 v_par; varying flat vec2 v_gain; varying flat ivec2 v_id; varying float v_tint; varying float v_wear; varying vec3 wp;
varying vec3 v_light;
$ALBEDO
$TABLE
$SEEN
void vertex() {
	int m = int(COLOR.r * 255.0 + 0.5) / 16; int k = int(COLOR.a * 255.0 + 0.5) / 8; v_id = ivec2(m, k);
	v_base = BASE[m]; v_worn = WORN[m]; v_par = PAR[m]; v_gain = GAIN[m]; v_tint = COLOR.g * 255.0 / 128.0; v_wear = COLOR.b;
	if (m == 3 && k == 1) { v_par.y = 4.0; v_par.z = 1.0; v_gain.y *= PAD_K; }   // (the padded door has a square of its own)
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; $SPOT
}
vec3 glow_of(int k, vec2 uv) {   // a light's own look: brightest along its middle, amber at its edges. Only as bright as it takes to look lit (until 1.121.0 two to three times what the screen can show: white bars with a haze round them)
	float e = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y)); float c = smoothstep(0.0, 0.5, e);
	if (k == 1) return vec3(0.46, 0.245, 0.095);   // (the lines at the walls' feet and along the steps: there are hundreds)
	if (k == 5) return vec3(1.0, 0.042, 0.016) * (1.5 + 0.5 * c);
	return mix(vec3(0.46, 0.250, 0.095), vec3(0.86, 0.545, 0.270), c) * (k == 3 || k == 4 ? 0.9 : 1.0);
}
float box_(vec2 p, vec2 a, vec2 b, float s) { vec2 q = smoothstep(a - s, a + s, p) * (1.0 - smoothstep(b - s, b + s, p)); return q.x * q.y; }
float ring_(vec2 p, float r, float w) { return smoothstep(w, w * 0.4, abs(length(p) - r)); }
float line_(vec2 p, vec2 a, vec2 b, float w) { vec2 e = b - a; float h = clamp(dot(p - a, e) / dot(e, e), 0.0, 1.0); return smoothstep(w, w * 0.5, length(p - a - e * h)); }
float rows_(vec2 uv, vec2 a, vec2 b, float n, float seed, float s) {   // lines of writing in a box, n to its height
	if (uv.x < a.x || uv.x > b.x || uv.y < a.y || uv.y > b.y) return 0.0;
	vec2 q = (uv - a) / (b - a); float row = floor(q.y * n); float w = fract(sin(row * 12.98 + seed) * 437.5); return box_(vec2(q.x, fract(q.y * n)), vec2(0.0, 0.3), vec2(0.35 + 0.6 * w, 0.64), s * n / (b.y - a.y)) * 0.55;
}
vec3 screen_of(int k, vec2 uv) {   // a cream screen with its lines of brown writing, faint from afar; k: which picture
	vec3 paper = vec3(0.41, 0.300, 0.130); float s = 0.5 * fwidth(uv.y) + 0.002; float ink = 0.0; float lw = max(0.006, 0.8 * fwidth(uv.y));
	if (k == 1) {   // a long one: a dial, a curve over its grid, bars
		vec2 p = uv * vec2(4.4, 1.0); ink = max(ink, ring_(p - vec2(0.52, 0.5), 0.36, lw * 3.0) * 0.8); ink = max(ink, ring_(p - vec2(0.52, 0.5), 0.22, lw * 2.0) * 0.5); ink = max(ink, line_(p, vec2(0.52, 0.5), vec2(0.76, 0.28), lw * 2.0) * 0.8);
		vec2 g = p - vec2(1.15, 0.12); if (g.x > 0.0 && g.x < 1.7 && g.y > 0.0 && g.y < 0.76) { vec2 c = abs(fract(g / vec2(0.17, 0.19)) - 0.5) * vec2(0.17, 0.19); ink = max(ink, 0.25 * (1.0 - smoothstep(0.0, lw, min(0.085 - c.x, 0.095 - c.y)))); float y = 0.40 + 0.20 * sin(g.x * 5.2 + 0.4) * sin(g.x * 2.1 + 1.0) + 0.05 * sin(g.x * 23.0); ink = max(ink, smoothstep(lw * 5.0, lw * 2.0, abs(g.y - y)) * 0.85); }
		float bx = (p.x - 3.05) / 0.12; float bi = floor(bx); if (bi >= 0.0 && bi < 9.0) { float hh = 0.18 + 0.56 * fract(sin(bi * 7.7 + 2.0) * 91.7); ink = max(ink, step(abs(fract(bx) - 0.5), 0.33) * step(0.88 - hh, p.y) * step(p.y, 0.88) * 0.7); }
	} else if (k == 2) {   // a wall's: lists on both sides of a chart of the way
		vec2 p = uv * vec2(2.67, 1.0); ink = max(ink, box_(uv, vec2(0.04, 0.07), vec2(0.30, 0.14), s) * 0.8); ink = max(ink, rows_(uv, vec2(0.04, 0.22), vec2(0.27, 0.92), 8.0, 3.0, s)); ink = max(ink, rows_(uv, vec2(0.76, 0.10), vec2(0.96, 0.92), 10.0, 9.0, s));
		vec2 c = p - vec2(1.36, 0.52); for (int i = 0; i < 3; i++) ink = max(ink, ring_(c, 0.13 + 0.125 * float(i), lw * 1.6) * 0.5);
		ink = max(ink, line_(p, vec2(0.86, 0.80), vec2(1.30, 0.46), lw * 2.2) * 0.8); ink = max(ink, line_(p, vec2(1.30, 0.46), vec2(1.84, 0.26), lw * 2.2) * 0.8); ink = max(ink, smoothstep(0.045, 0.030, length(c)) * 0.9); ink = max(ink, smoothstep(0.035, 0.022, length(p - vec2(1.84, 0.26))) * 0.9);
	} else if (k == 3) {   // the board over the door: the ship's own plan (its bow to the right), its stars, its state
		vec2 p = uv * vec2(3.46, 1.0) * 100.0; vec2 q = vec2(p.x - 20.0, p.y);   // (the plan on its side: 1 m of the ship 0.42 of these)
		float w = 0.55 + 60.0 * fwidth(uv.y); float a = 0.0; a = max(a, line_(q, vec2(12.0, 84.0), vec2(12.0, 47.0), w)); a = max(a, line_(q, vec2(15.0, 84.0), vec2(15.0, 50.0), w)); a = max(a, line_(q, vec2(12.0, 84.0), vec2(15.0, 84.0), w)); a = max(a, line_(q, vec2(12.0, 47.0), vec2(56.0, 47.0), w)); a = max(a, line_(q, vec2(15.0, 50.0), vec2(56.0, 50.0), w));
		vec2 r0 = abs(q - vec2(62.5, 48.5)) - vec2(6.5, 8.6); a = max(a, smoothstep(w, w * 0.5, abs(max(r0.x, r0.y)))); vec2 r1 = abs(q - vec2(62.0, 20.0)) - vec2(19.5, 19.0); a = max(a, smoothstep(w, w * 0.5, abs(max(r1.x, r1.y)))); a = max(a, smoothstep(w, w * 0.5, abs(abs(q.x - 62.0) + abs(q.y - 20.0) - 9.0)) * 0.7); a = max(a, smoothstep(2.0, 1.3, length(q - vec2(62.0, 20.0))));
		ink = max(ink, a * 0.85); ink = max(ink, smoothstep(2.6, 1.8, length(q - vec2(62.5, 48.5))));
		ink = max(ink, box_(uv, vec2(0.36, 0.10), vec2(0.60, 0.20), s) * 0.85); ink = max(ink, rows_(uv, vec2(0.36, 0.30), vec2(0.56, 0.90), 7.0, 5.0, s)); vec2 c = p - vec2(262.0, 50.0); for (int i = 0; i < 4; i++) ink = max(ink, ring_(c, 10.0 + 10.0 * float(i), w * 1.1) * 0.5);
		ink = max(ink, line_(p, vec2(222.0, 50.0), vec2(302.0, 50.0), w * 0.8) * 0.4); ink = max(ink, line_(p, vec2(262.0, 10.0), vec2(262.0, 90.0), w * 0.8) * 0.4); ink = max(ink, line_(p, vec2(262.0, 50.0), vec2(289.0, 25.0), w * 1.4) * 0.8); ink = max(ink, smoothstep(2.6, 1.8, length(p - vec2(243.0, 36.0)))); ink = max(ink, smoothstep(2.0, 1.3, length(p - vec2(275.0, 71.0)))); ink = max(ink, rows_(uv, vec2(0.90, 0.12), vec2(0.985, 0.90), 9.0, 1.0, s));
	} else {   // the corridor's: a heading, writing, a dial
		ink = max(ink, box_(uv, vec2(0.05, 0.07), vec2(0.42, 0.13), s) * 0.8); ink = max(ink, box_(uv, vec2(0.80, 0.07), vec2(0.95, 0.13), s) * 0.5); ink = max(ink, box_(uv, vec2(0.05, 0.175), vec2(0.95, 0.182), s) * 0.8);
		ink = max(ink, rows_(uv, vec2(0.05, 0.25), vec2(0.50, 0.88), 10.0, 0.0, s));
		vec2 g = (uv - vec2(0.74, 0.56)) * vec2(1.66, 1.0); float a = atan(g.y, g.x); ink = max(ink, ring_(g, 0.27, 0.018) * 0.75); ink = max(ink, ring_(g, 0.19, 0.05) * step(sin(a + 0.8), 0.35) * 0.6); ink = max(ink, smoothstep(0.03, 0.02, length(g)) * 0.8);
	}
	float v = 0.92 + 0.08 * smoothstep(0.0, 0.12, min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y)));
	return paper * v * mix(vec3(1.0), vec3(0.34, 0.14, 0.03), ink * 0.9) * (k > 1 ? 0.55 : 1.0) * screens;   // (the big ones on the high walls dimmer)
}
void fragment() {
	int m = v_id.x; int k = v_id.y; vec3 emis = vec3(0.0); vec3 e0 = texture(light_map, UV2).rgb; vec3 li = e0 * e0 * 6.0; $CORE_LI vec3 base = v_base.rgb; float metal = v_base.a; float rough = v_par.x;
	vec3 ng = normalize(NORMAL); vec3 n = ng; vec3 iv = INV_VIEW_MATRIX[3].xyz; v_light = vec3(0.0);
	if (m == 8) { emis = glow_of(k & 7, UV) * v_tint; base = vec3(0.0); }
	else {
		vec3 dt = texture(mats, vec3(UV * v_par.z, v_par.y)).rgb; if (FINE > 0) { vec2 sl = (dt.rg * 2.0 - 1.0) * v_gain.y; n = normalize(ng - TANGENT * sl.x - BINORMAL * sl.y); }
		float d = (dt.b - 0.5) * v_gain.x;
		if (m == 9) emis = screen_of(k / 8, UV);
		float wr = smoothstep(0.55, 1.0, v_wear * 0.85 + d * 3.0) * v_worn.a; base = mix(base, v_worn.rgb, wr) * v_tint * max(1.0 + d * 1.9, 0.12); rough = clamp(rough - d * 0.9 - wr * 0.08, 0.12, 1.0);
	}
	// the light on it, out of its map; it leans with the surface's relief towards the lamps overhead
	vec3 nw = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz); vec3 gw = normalize((INV_VIEW_MATRIX * vec4(ng, 0.0)).xyz); vec3 v = normalize(iv - wp); vec3 p = (into * vec4(wp, 1.0)).xyz;
	vec3 L = normalize(inverse(mat3(into)) * lamps_way(p)); float lean = (dot(nw, L) + 0.62) / max(dot(gw, L) + 0.62, 0.3); vec3 ld = li * clamp(lean, 0.25, 2.0);
	vec3 o = base * (1.0 - metal * 0.55) * ld;   // (of metal, what its broad sheen gives back of the lamps near it)
	// what it mirrors (at 낮음 nothing: a share of the light that falls there in its place, as much as leaves each place as bright as with it)
	float nv = clamp(dot(nw, v), 0.02, 1.0); vec3 f0 = mix(vec3(0.04), base, metal); vec4 r4 = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04); float a004 = min(r4.x * r4.x, exp2(-9.28 * nv)) * r4.x + r4.y; vec2 brdf = vec2(-1.04, 1.04) * a004 + r4.zw;
	vec3 rd = reflect(-v, nw); float px = length(fwidth(rd)); float lit = dot(li, vec3(0.3, 0.59, 0.11)); float so = clamp(lit * 3.2, 0.0, 1.0);
	vec3 sd = mat3(into) * rd; vec3 seen = li * $LOW; if (FINE > 0) { seen = seen_at(shine, p, sd, rough, px); } $CORE_SEEN
	vec3 mi = seen * (f0 * brdf.x + brdf.y) * so; $MIRROR
	o = soft(o + mi);
	NORMAL = n; ALBEDO = albedo_of(base * (1.0 - metal * 0.7)); METALLIC = 0.0; ROUGHNESS = rough; SPECULAR = $SPEC; EMISSION = albedo_of(o + emis); v_light = li * SOFT;
}
void light() {   // only what is not the ship's own: a gun's flash, an explosion; and (Forward+) the shade of what moves in the overhead light
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT -= v_light * ($SHADE * max(dot(NORMAL, LIGHT), 0.0) * (1.0 - ATTENUATION)); }
	else {
		float nl = max(dot(NORMAL, LIGHT), 0.0); DIFFUSE_LIGHT += LIGHT_COLOR * (nl * ATTENUATION * 0.31831 * FLARE);
		float s = exp2(10.0 - 8.0 * ROUGHNESS); SPECULAR_LIGHT += LIGHT_COLOR * (pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), s) * nl * ATTENUATION * (s + 8.0) * 0.0016 * SPECULAR_AMOUNT * FLARE);
	}
}
"""
## the main hall's own: many of its pieces stand in several places, each copy with a patch of the light map of its own (how far from the
## first one's is with each copy: put_many); the gravity device's light is a picture of its own, times what its column shines with now;
## and its column in what shines, from anywhere: how near the line passes it
const CORE_GLSL := """
uniform sampler2D core_map : filter_linear, repeat_disable;
uniform vec3 core_col = vec3(1.0, 0.70, 0.34);
uniform float lamps = 1.0;        // how much of the hall's lamps is left
vec3 column_in(vec3 p, vec3 d, float r, float px) {   // (1.2 m round, from -10.7 to 44.4 up the middle)
	float a = dot(d.xz, d.xz); float t = max(-dot(p.xz, d.xz) / max(a, 1e-5), 0.0); vec3 q = p + d * t; float w = 0.03 + t * max(r * r * 1.3, px);
	float k = smoothstep(1.2 + w, 1.2 - w, length(q.xz)) * min(1.0, 1.2 / w) * smoothstep(-10.7 - w, -10.7 + w, q.y) * smoothstep(44.4 + w, 44.4 - w, q.y) * step(0.2, t);
	return core_col * (k * 3.0);
}
"""
## what is beyond the ship's windows: stars and a faint haze, worked out from where you look (they do not move as you walk); and in the
## glass a little of the corridor behind you
const SPACE := """
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
stencil_mode write, compare_always, 2;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D shine : filter_linear_mipmap, repeat_enable;
uniform mat4 into;
uniform vec4 globe = vec4(0.0, -1.0, 0.0, 0.0);        // which way a planet lies, how many radians across its half (0: none)
uniform vec3 globe_sun = vec3(0.35, 0.80, 0.48);        // where its light comes from
uniform vec2 gloss = vec2(0.7, 0.10);   // how much of the room behind you is in the glass, how blurred
varying vec3 wp;
$ALBEDO
$SOFT$SEEN
$SPACE
vec4 world_at(vec3 d) {   // a blue world: seas, dun lands, cloud, its thin air bright along the rim on its day side
	float dd = dot(d, globe.xyz); vec3 o = (d - globe.xyz * dd) / sin(globe.w); float q = length(o); if (dd <= 0.0 || q > 1.6) return vec4(0.0);
	vec3 sun = normalize(globe_sun); float day0 = smoothstep(-0.35, 0.45, dot(o / max(q, 1e-3), sun)); vec3 air = vec3(0.10, 0.34, 1.0);
	if (q >= 1.0) return vec4(air * exp(-(q - 1.0) * 26.0) * day0 * 0.75 + air * exp(-(q - 1.0) * 6.0) * day0 * 0.07, 0.0);
	vec3 n = o - globe.xyz * sqrt(1.0 - q * q); float day = smoothstep(-0.10, 0.55, dot(n, sun)); vec4 a = tri(n * 0.62 + 0.2, n); vec4 b = tri(n * 2.3 + 0.6, n); vec4 c = tri(n * vec3(1.1, 2.0, 1.1) + 3.1 + (b.b - 0.5) * 0.10, n);
	float land = smoothstep(0.50, 0.55, a.b * 0.75 + b.b * 0.25); float cloud = smoothstep(0.46, 0.78, c.b * 0.72 + b.b * 0.28); vec3 col = mix(vec3(0.010, 0.060, 0.190), mix(vec3(0.12, 0.10, 0.05), vec3(0.05, 0.10, 0.045), b.r), land);
	col = mix(col, vec3(0.80, 0.86, 0.95), cloud * 0.85) * (day * 1.05 + 0.004); float rim = pow(q, 7.0); col = mix(col, air * 1.15 * day0, rim * 0.72 * (0.25 + 0.75 * day)); return vec4(col, 1.0);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 eye = INV_VIEW_MATRIX[3].xyz; vec3 d = normalize(wp - eye); vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec4 nz = tri(d * 1.2, d); vec4 nz2 = tri(d * 3.1 + 0.5, d); vec3 c = vec3(0.0055, 0.0085, 0.0165) + mix(vec3(0.030, 0.045, 0.095), vec3(0.060, 0.034, 0.030), nz.g) * smoothstep(0.42, 0.95, nz.b) * (0.4 + 0.6 * nz2.r) * 0.55;
	c += (stars(d, 210.0, 0.08, 0.0, 0.9) + stars(d, 420.0, 0.10, 11.0, 0.6) + stars(d, 76.0, 0.035, 23.0, 1.5)) * vec3(0.78, 0.90, 1.0);
	if (globe.w > 0.0) { vec4 g = world_at(d); c = c * (1.0 - g.a) + g.rgb; }
	float nv = max(dot(n, -d), 0.0); float fr = 0.035 + 0.965 * pow(1.0 - nv, 5.0); vec3 rd = reflect(d, n);
	c += seen_at(shine, (into * vec4(wp, 1.0)).xyz, mat3(into) * rd, gloss.y, length(fwidth(rd))) * SOFT * (fr * gloss.x);
	ALBEDO = albedo_of(c);
}
"""
## a place's own measure: a Transform3D for what lies along the corridor (TUBE_GLSL), TURN for where it turns, or one of the rooms below (ROOM_GLSL)
static func _measure(m: ShaderMaterial, space: Variant) -> void:
	var at: Transform3D = space.at if space is Dictionary else space; m.set_shader_parameter("into", Projection(at.affine_inverse())); m.set_shader_parameter("shine", shine_tex(str(space.shine) if space is Dictionary else "shine"))
	if space is Dictionary and space.has("lo"): m.set_shader_parameter("box_lo", space.lo); m.set_shader_parameter("box_hi", space.hi); m.set_shader_parameter("eye_at", space.eye)
static func _kind(space: Variant) -> String: return "tube" if not space is Dictionary else ("hall" if space.has("core") else ("room" if space.has("lo") else "turn"))
static func _seen(kind: String) -> String: return ROOM_GLSL if kind in ["hall", "room"] else TUBE_GLSL.replace("$TURN", TURN_GLSL if kind == "turn" else "").replace("$WAY", TURN_WAY if kind == "turn" else "")
static func space_mat(space: Variant, globe := Vector4(0, -1, 0, 0)) -> ShaderMaterial:
	var key := "space %s %s" % [space, globe]
	if not _mats.has(key):
		var kind := "space " + ("tube" if _kind(space) == "tube" else "room")
		if not _shaders.has(kind): var s := Shader.new(); s.code = SPACE.replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$SOFT", _soft("" if kind == "space tube" else "hall")).replace("$SEEN", _seen(kind.trim_prefix("space "))).replace("$SPACE", Ship.STARS_GLSL); _shaders[kind] = s
		var m := ShaderMaterial.new(); m.shader = _shaders[kind]; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); var gd := Vector3(globe.x, globe.y, globe.z).normalized(); m.set_shader_parameter("globe", Vector4(gd.x, gd.y, gd.z, globe.w)); _measure(m, space); _mats[key] = m
	return _mats[key]
## windows' panes, their upper corners cut: each [x, z, half its width, its foot, its top, the corners' cut], facing the middle from its side
static func panes(list: Array) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var idx := PackedInt32Array()
	for q: Array in list:
		var o := vs.size(); var x: float = q[0]; var z: float = q[1]; var u: float = q[2]; var y0: float = q[3]; var y1: float = q[4]; var c: float = q[5]; var s := signf(x)
		for p: Vector2 in [Vector2(-u, y0), Vector2(u, y0), Vector2(u, y1 - c), Vector2(u - c, y1), Vector2(c - u, y1), Vector2(-u, y1 - c)]: vs.push_back(Vector3(x, p.y, z + p.x * s)); ns.push_back(Vector3(-s, 0, 0))
		for i in range(1, 5): idx.append_array([o, o + i + 1, o + i])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_INDEX] = idx; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
static func pane(G: Node3D, nm: String, m: Mesh, at: Transform3D, space: Variant, globe := Vector4(0, -1, 0, 0)) -> MeshInstance3D:
	var p := MeshInstance3D.new(); p.name = nm; p.mesh = m; p.transform = at; p.material_override = space_mat(space, globe); p.layers = 1 << (Gfx.BAKED - 1); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(p); skin(p, m); return p
static func _table() -> String:   # the materials for the shader: BASE (colour, metal), WORN (colour, how much), PAR (rough, square, squares a metre), GAIN (darkens, relief)
	var b := PackedStringArray(); var w := PackedStringArray(); var p := PackedStringArray(); var g := PackedStringArray()
	for q: Array in MATS:
		var c := Color(str(q[1])).srgb_to_linear(); var c2 := Color(str(q[8])).srgb_to_linear()
		b.push_back("vec4(%.5f, %.5f, %.5f, %.3f)" % [c.r, c.g, c.b, q[2]]); w.push_back("vec4(%.5f, %.5f, %.5f, %.3f)" % [c2.r, c2.g, c2.b, q[9]]); p.push_back("vec4(%.3f, %.1f, %.4f, 0.0)" % [q[3], q[4], 1.0 / float(q[5])]); g.push_back("vec2(%.3f, %.5f)" % [q[6], float(q[7]) / RELIEF[q[4]]])
	var n := MATS.size(); return "const vec4 BASE[%d] = {%s};\nconst vec4 WORN[%d] = {%s};\nconst vec4 PAR[%d] = {%s};\nconst vec2 GAIN[%d] = {%s};\nconst float PAD_K = %.3f;\n" % [n, ", ".join(b), n, ", ".join(w), n, ", ".join(p), n, ", ".join(g), RELIEF[3] / RELIEF[PAD]]
static func shader(kind := "tube") -> Shader:
	var key := "%s %d%s" % [kind, fine, " mirror" if mirror else ""]
	if not _shaders.has(key):
		var hall := kind == "hall"; var s := Shader.new(); s.code = BODY.replace("$FINE", str(fine)).replace("$SOFT", _soft(kind)).replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$TABLE", _table()).replace("$SEEN", _seen(kind)).replace("$SHADE", "0.5").replace("$AMBIENT", "" if mirror else ", ambient_light_disabled").replace("$MIRROR", MIRROR_GLSL if mirror else "").replace("$SPEC", "spec" if mirror else "0.0").replace("SPECULAR_AMOUNT", "0.25").replace("$LOW", {"hall": "0.85", "room": "0.7"}.get(kind, "0.4")) \
			.replace("$CORE_LI", "vec3 e1 = texture(core_map, UV2).rgb; li = li * lamps + e1 * e1 * 6.0 * core_col;" if hall else "").replace("$CORE_SEEN", "if (FINE > 0) { seen = seen * lamps + column_in(p, sd, rough, px); } emis *= 0.35 + 0.65 * lamps;" if hall else "").replace("$CORE", CORE_GLSL if hall else "").replace("$SPOT", "UV2 += (INSTANCE_CUSTOM.xy * 64.0 + INSTANCE_CUSTOM.zw) / vec2(textureSize(light_map, 0));" if hall else "")
		if fine < 2: s.code = s.code.replace("linear_mipmap_anisotropic", "linear_mipmap")
		_shaders[key] = s
	return _shaders[key]

## the two legs' own measures: across from the middle, up, back along the leg from its first bay
const WEST := Transform3D(Basis(Vector3(0.95, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)), Vector3(-41.75, 0, 22.0))
const EAST := Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), Vector3(-32.0, 0, -65.0))
const TURN := {"at": WEST, "shine": "shine"}   # (where they meet: TURN_GLSL)
## the big rooms' (ROOM_GLSL): where their axes stand, their boxes, and where the picture of what shines in them was made from
const BRIDGE := {"at": Transform3D(Basis.IDENTITY, Vector3(58.0, 0, -65.0)), "lo": Vector3(0, 0, -20.5), "hi": Vector3(31, 16, 20.5), "eye": Vector3(15.5, 6, 0), "shine": "shine_br"}
const HALL := {"at": Transform3D(Basis.IDENTITY, Vector3(66.5, 0, -146.5)), "lo": Vector3(-46.5, -12, -47), "hi": Vector3(46.5, 46, 47), "eye": Vector3(21, 3, 25), "shine": "shine_hl", "core": "hall_core"}
static func mat(space: Variant, map: String) -> ShaderMaterial:
	var key := "%s %s" % [map, space]
	if not _mats.has(key):
		var kind := _kind(space); var m := ShaderMaterial.new(); m.set_meta("kind", kind); m.shader = shader(kind); m.set_shader_parameter("mats", mats_tex()); m.set_shader_parameter("light_map", tex(map)); _measure(m, space)
		if space is Dictionary and space.has("core"): m.set_shader_parameter("core_map", tex(space.core))
		_mats[key] = m; _screens.push_back(m)
	return _mats[key]
static func forget() -> void: _mats.clear(); _tx.clear(); _res.clear(); _screens.clear(); _skins.clear(); _faces.clear()

## a piece put down as at says (a big one's further cells: its children)
static func put(G: Node3D, nm: String, at: Transform3D, m: Material, moves := false) -> GeometryInstance3D:
	var n: GeometryInstance3D = null
	for q: ArrayMesh in cells(nm): var c := MeshInstance3D.new(); c.mesh = q; _dress(c, m); skin(c, q, Transform3D.IDENTITY, moves); n = _with(n, c)
	n.transform = at; G.add_child(n); return n
## several copies of a piece at once, drawn together: each [where, how far its patch of the light map is from the first one's (of the
## whole map)]. In whole points of the map, a high and a low part each, as the web's renderer keeps these in half-size numbers
static func put_many(G: Node3D, nm: String, list: Array, m: ShaderMaterial, moves := false) -> GeometryInstance3D:
	var n: GeometryInstance3D = null; var size: Vector2 = (m.get_shader_parameter("light_map") as Texture2D).get_size()
	for q: ArrayMesh in cells(nm):
		var c := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = list.size()   # (colours too: without them the web's renderer takes the one for the other)
		for i in list.size(): var s := ((list[i][1] as Vector2) * size).round(); var hi := (s / 64.0).floor(); mm.set_instance_transform(i, list[i][0]); mm.set_instance_color(i, Color.WHITE); mm.set_instance_custom_data(i, Color(hi.x, hi.y, s.x - hi.x * 64.0, s.y - hi.y * 64.0)); skin(c, q, list[i][0], moves)
		c.multimesh = mm; _dress(c, m); n = _with(n, c)
	G.add_child(n); return n
static func cells(nm: String) -> Array: return [mesh(nm)] + (mesh(nm).get_meta("cut", []) as Array)
static func _dress(c: GeometryInstance3D, m: Material) -> void: c.material_override = m; c.layers = 1 << (Gfx.BAKED - 1); c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.lod_bias = NEAR[fine]
static func _with(n: GeometryInstance3D, c: GeometryInstance3D) -> GeometryInstance3D:
	if n == null: return c
	n.add_child(c); return n

# =====================================================================================================================
# what a shot leaves its mark on
# =====================================================================================================================
## the walls you are stopped by are flat (Phys), what is drawn of them is not: a window's pane lies half a metre behind them, the slope at
## their foot, the cut under the ceiling and the ribs stand out of them. So a shot's mark goes where its line meets what is drawn there:
## the pieces near it, by their lightest level (2 cm from the finest for nineteen lines in twenty)
static var _skins: Array[Dictionary] = []   # n: the piece, m: its mesh, at: where in it, moves: a door's; xf, box: how it stands, what it fills
static var _faces := {}                     # by mesh: its triangles, sorted for a line to find (made when a shot first comes near)
static func skin(n: Node3D, m: Mesh, at := Transform3D.IDENTITY, moves := false) -> void: _skins.push_back({"n": n, "m": m, "at": at, "moves": moves})
static func pieces() -> Array: return _skins.map(func(q: Dictionary) -> Node3D: return q.n)   # (every one that is drawn)
static func _faces_of(m: Mesh) -> TriangleMesh:
	if not _faces.has(m):
		var fs := PackedVector3Array(); var s := RenderingServer.mesh_get_surface(m.get_rid(), 0) if m is ArrayMesh else {}; var lods: Array = s.get("lods", [])
		if lods.is_empty(): fs = m.get_faces()
		else:
			var ib: PackedByteArray = (lods[-1] as Dictionary).index_data; var v: PackedVector3Array = m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]; var two := int(s.vertex_count) <= 65535; fs.resize(ib.size() / (2 if two else 4))
			for i in fs.size(): fs[i] = v[ib.decode_u16(i * 2) if two else ib.decode_u32(i * 4)]
		var tm := TriangleMesh.new(); tm.create_from_faces(fs); _faces[m] = tm
	return _faces[m]
## a line from o along d stopped t on: how far on it meets what is drawn there, and the way out of that; [] if nothing is, close by
static func struck(o: Vector3, d: Vector3, t: float) -> Array:
	var a := o + d * maxf(0.02, t - 1.5); var b := o + d * (t + 1.0); var best := INF; var out := Vector3.ZERO
	for q in _skins:
		if q.moves or not q.has("box"):
			if not is_instance_valid(q.n) or not (q.n as Node3D).is_inside_tree(): continue
			q.xf = (q.n as Node3D).global_transform * (q.at as Transform3D); q.box = q.xf * (q.m as Mesh).get_aabb()
		if not (q.box as AABB).intersects_segment(a, b): continue
		var into := (q.xf as Transform3D).affine_inverse(); var h: Dictionary = _faces_of(q.m).intersect_segment(into * a, into * b)
		if h.is_empty(): continue
		var l: float = (q.xf * (h.position as Vector3) - o).dot(d)
		if l < best: best = l; out = (into.basis.transposed() * (h.normal as Vector3)).normalized()
	return [] if best == INF else [best, out if out.dot(d) < 0.0 else -out]

const DOORS_W := {8: "r", 15: "r", 5: "l", 12: "l"}   # the bays with a sealed side door, by leg: on the right or the left
const DOORS_E := {7: "l", 13: "l", 10: "r", 16: "r"}
## the corridor's two legs, bay by bay: windows and screens by turns along the right wall, leather stores along the left
static func legs(G: Node3D) -> void:   # (the first of the ship's to be built)
	_skins.clear(); var R := Node3D.new(); R.name = "Corridor"; G.add_child(R)
	for leg in 2:
		var sp := WEST if leg == 0 else EAST; var side: Dictionary = DOORS_W if leg == 0 else DOORS_E; var m := mat(sp, "kit"); var zs := []
		for i in (21 if leg == 0 else 22):
			var at := sp * Transform3D(Basis.IDENTITY, Vector3(0, 0, -4.0 * i)); var w := i % 2 == 0; var d: String = side.get(i, "")
			if w and d != "r": zs.push_back([5.5, -4.0 * i, 1.5, 0.48, 4.3, 0.42])
			if d == "": put(R, "bay_w" if w else "bay_s", at, m); continue   # (most of them, in one piece)
			put(R, "shell_w" if w else "shell_s", at, m); put(R, "left_d" if d == "l" else "left_p", at, m); put(R, "right_d" if d == "r" else ("right_w" if w else "right_s"), at, m)
		pane(R, "Windows%s" % ["W", "E"][leg], panes(zs), sp, sp)

## the corridor's other places: the corner where it turns, its end about the control room's door, the airlock and the wall about its
## door, the passage from the control room to the main hall (tools/ship/rooms.py); and where their middles stand
const CORNER := Transform3D(Basis.IDENTITY, Vector3(-41.75, 0, -65.0))
const END := Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), Vector3(56.0, 0, -65.0))
const LOCK := Transform3D(Basis.IDENTITY, Vector3(-41.75, 0, 27.25))
const WAY := Transform3D(Basis.IDENTITY, Vector3(71.5, 0, -92.5))
const WAY_SPACE := Transform3D(Basis(Vector3(0.4, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)), Vector3(71.5, 0, -92.5))   # (its walls 2 m from its middle, the corridor's 5)
static func rooms(G: Node3D) -> void:
	var R := G.get_node("Corridor") as Node3D
	put(R, "turn", CORNER, mat(TURN, "rooms")).name = "Corner"; put(R, "lock", LOCK, mat(WEST, "rooms")).name = "Airlock"; put(R, "end", END, mat(EAST, "rooms")).name = "CorridorEnd"; put(R, "passage", WAY, mat(WAY_SPACE, "rooms")).name = "Passage"
	pane(R, "CornerWindow", panes([[-5.25, 0.0, 2.03, 0.62, 4.4, 0.55]]), CORNER, EAST); pane(R, "HatchWindow", Ship._disc(1.31, 40), LOCK * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 2.2, 2.24)), WEST)
## the control room (tools/ship/bridge.py): its walls between their arches, its gallery and stairs, its consoles (the row out in the
## room and the one under the gallery, those along the walls below and above, those before the windows), the world beyond its windows
const DESKS := [[21.5, 6.0], [21.5, 11.5], [21.5, -6.0], [21.5, -11.5], [26.5, 6.0], [26.5, 11.5], [26.5, -6.0], [26.5, -11.5]]
const WALL_DESKS := [[19.0, 0.0, -20.1], [24.0, 0.0, -20.1], [19.0, 0.0, 20.1], [24.0, 0.0, 20.1], [19.0, 7.0, -20.1], [25.0, 7.0, -20.1], [19.0, 7.0, 20.1], [25.0, 7.0, 20.1]]
static func bridge(G: Node3D, blocks: Array) -> void:
	var R := Node3D.new(); R.name = "Bridge"; R.transform = BRIDGE.at; G.add_child(R); var m := mat(BRIDGE, "bridge"); var at := func(x: float, y: float, z: float, a := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, a), Vector3(x, y, z))
	for nm: String in ["br_shell", "br_n", "br_s", "br_w", "br_e", "br_gal", "br_stairs", "br_deck"]: put(R, nm, Transform3D.IDENTITY, m).name = nm
	for q: Array in DESKS: put(R, "br_console" if q[0] < 25.0 else "br_console2", at.call(q[0], 0.0, q[1]), m)
	for q: Array in WALL_DESKS: put(R, "br_wallcon" if q[1] < 1.0 else "br_wallcon2", at.call(q[0], q[1], q[2], 0.0 if q[2] < 0.0 else PI), m)
	for z: float in [3.5, 11.5, -3.5, -11.5]: put(R, "br_wincon", at.call(30.6, 7.0, z, -PI / 2), m)
	for q: Vector3 in blocks: put(R, "br_block", Transform3D(Basis.IDENTITY, q), m)   # (4-2: the steps built up under the crates on the stairs)
	pane(R, "BridgeWindow", panes([[31.57, 0.0, 13.5, 2.5, 13.5, 2.2]]), Transform3D.IDENTITY, BRIDGE, Vector4(0.86, -0.42, 0.29, 0.62))
## the main hall (tools/ship/hall.py): its plan says what stands where and which patch of its light each copy has; the panes of its
## windows, each with a world beyond it low over its sill; the gravity device's column of light. Returns what the game moves itself:
## the two rings of light, the hatches' leaves ([a, b] each, as Ship.HATCHES), the column and its material
const HALL_WORLDS := {"n": Vector4(0.30, 0.02, -0.95, 0.42), "w": Vector4(-0.93, 0.13, 0.34, 0.20), "e": Vector4(0.95, -0.10, -0.30, 0.34)}   # (each side's: which way it lies, how many radians across its half)
static func hall_plan() -> Dictionary:
	if not _res.has("plan"): _res.plan = (load(DIR + "hall_plan.res") as Resource).get_meta("plan")
	return _res.plan
static func hall(G: Node3D) -> Dictionary:
	var R := Node3D.new(); R.name = "Hall"; R.transform = HALL.at; G.add_child(R); var m := mat(HALL, "hall"); var plan := hall_plan(); var out := {"lids": []}; var y180 := Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	for nm: String in plan:
		var rows := {}   # (the walls' bays drawn a side of a kind at a time, the pilasters and the beacons all at once, the rest one by one)
		for q: Array in plan[nm]:
			if q[2]: (rows.get_or_add(0 if nm in ["hl_pilaster", "hl_beacon"] else (Vector3i(((q[0] as Transform3D).basis.z * 9.0).round()) if nm in ["hl_a", "hl_b", "hl_n", "hl_w"] else rows.size()), []) as Array).push_back(q)
			elif nm == "hl_ring1" or nm == "hl_ring2": out["ring" if nm == "hl_ring1" else "ring2"] = put(G, nm, HALL.at * (q[0] as Transform3D), m, true)
			elif nm == "hl_lid":
				var two := []
				for s: float in [-1.0, 1.0]: var l := put_many(G, nm, [[Transform3D.IDENTITY if s < 0.0 else y180, q[1]]], m, true); l.transform = HALL.at * (q[0] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0.6 * s, 0, 0)); two.push_back(l)
				(out.lids as Array).push_back(two)
		for k in rows: (put(R, nm, rows[k][0][0], m) if (rows[k] as Array).size() == 1 and rows[k][0][1] == Vector2.ZERO else put_many(R, nm, rows[k], m)).name = nm
	# the windows: four a side, on three sides
	for sd: Array in [["n", 0.0, 46.5, 47.0, 7.62, 17.52, 2.3], ["w", PI / 2, 47.0, 46.5, 7.92, 15.0, 1.8], ["e", -PI / 2, 47.0, 46.5, 7.92, 15.0, 1.8]]:
		var list := []
		for i in 4: list.push_back([(i - 1.5) * float(sd[2]) / 4.0, 4.72 * float(sd[2]) / 46.5, sd[4], sd[5], sd[6]])
		var pn := pane(R, "HallWindow" + str(sd[0]).to_upper(), ports(list), Transform3D(Basis(Vector3.UP, float(sd[1])), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -float(sd[3]) - 0.62)), HALL, HALL_WORLDS[sd[0]]); (pn.material_override as ShaderMaterial).set_shader_parameter("gloss", Vector2(0.3, 0.42))
	var c := MeshInstance3D.new(); c.name = "Core"; var cm := CylinderMesh.new(); cm.top_radius = 1.2; cm.bottom_radius = 1.2; cm.height = 56.05; cm.radial_segments = 32; cm.rings = 0; cm.cap_top = false; cm.cap_bottom = false; c.mesh = cm
	var sh := Shader.new(); sh.code = COLUMN.replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$SPACE", Ship.STARS_GLSL); var q2 := ShaderMaterial.new(); q2.shader = sh; q2.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	c.material_override = q2; c.position = (HALL.at as Transform3D).origin + Vector3(0, 16.375, 0); c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(c); skin(c, cm); out.core_mat = q2; return out
## the gravity device now: its column's colour, the light it sheds all over the hall (and its image in what shines), and how much of
## their light the hall's lamps give (all of it until the device is wrecked)
static func core_glow(col: Color, shed: Color, lamps: float, column: ShaderMaterial) -> void:
	var m := mat(HALL, "hall"); m.set_shader_parameter("core_col", Vector3(shed.r, shed.g, shed.b)); m.set_shader_parameter("lamps", lamps)
	if column != null: column.set_shader_parameter("col", Vector3(col.r, col.g, col.b))
## its column: a rope of light going up, brightest down its middle, seen through nothing
const COLUMN := """
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 col = vec3(1.0, 0.70, 0.34);
varying vec3 at;
$ALBEDO
void vertex() { at = VERTEX; }
void fragment() {
	float nv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0); float a = atan(at.z, at.x) / 6.2831853;
	float n1 = texture(noise_tex, vec2(a * 2.0 + at.y * 0.021, at.y * 0.055 - TIME * 0.16)).b; float n2 = texture(noise_tex, vec2(a * 4.0 - at.y * 0.043, at.y * 0.13 - TIME * 0.43)).b;
	float v = 0.72 + 0.46 * smoothstep(0.30, 0.75, n1 * 0.6 + n2 * 0.4); float hot = pow(nv, 2.5);
	ALBEDO = albedo_of(mix(col * vec3(0.95, 0.60, 0.30), (col * 0.75 + max(col.r, max(col.g, col.b)) * 0.25) * vec3(1.45, 1.05, 0.62), hot) * (v * 0.5));   // (half as bright since 1.121.0: a white bar down the middle of the hall, and 응애 before it)
}
"""
## upright panes with all their corners cut: each [x, half its width, its foot, its top, the corners' cut], facing +z
static func ports(list: Array) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var idx := PackedInt32Array()
	for q: Array in list:
		var o := vs.size(); var x: float = q[0]; var u: float = q[1]; var y0: float = q[2]; var y1: float = q[3]; var c: float = q[4]
		for p: Vector2 in [Vector2(c - u, y0), Vector2(u - c, y0), Vector2(u, y0 + c), Vector2(u, y1 - c), Vector2(u - c, y1), Vector2(c - u, y1), Vector2(-u, y1 - c), Vector2(-u, y0 + c)]: vs.push_back(Vector3(x + p.x, p.y, 0)); ns.push_back(Vector3(0, 0, 1))
		for i in range(1, 7): idx.append_array([o, o + i + 1, o + i])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_INDEX] = idx; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
## a leaf ("a" or "b") of the ship's door i (Ship.DOORS): the face you come to and, on it, the one its other side has, each lit as it hangs shut
static func leaf(i: int, side: String) -> GeometryInstance3D:
	var out: Material = [mat(EAST, "rooms"), mat(WAY_SPACE, "rooms"), mat(BRIDGE, "bridge")][i]; var back: Material = [mat(BRIDGE, "bridge"), mat(HALL, "hall"), mat(WAY_SPACE, "rooms")][i]
	var P := Node3D.new(); var n := put(P, "d%d%s_out" % [i, side], Transform3D.IDENTITY, out, true); P.remove_child(n); P.free()
	put(n, "d%d%s_in" % [i, side], Transform3D.IDENTITY, back, true); return n
## the board a sign hangs on (its middle; the sign itself SIGN_OUT before it), from the ceiling on two rods, or on a wall
const SIGN_OUT := 0.056
static func board(G: Node3D, at: Transform3D, on_wall: bool) -> void: put(G, "br_board" if on_wall else "board", at, mat(BRIDGE, "bridge") if on_wall else mat(WAY_SPACE if at.origin.z < -85.0 else EAST, "rooms"))
## the airlock's inner door, its name and stripes laid on both its faces
static func hatch(G: Node3D, face: Texture2D) -> Node3D:
	var n := put(G, "hatch", Transform3D.IDENTITY, mat(WEST, "rooms"), true); n.name = "AirlockDoor"; var q := QuadMesh.new(); q.size = Vector2(4.5, 4.5)
	var fm := Gfx.unlit(Color(0.62, 0.62, 0.62)); fm.albedo_texture = face; fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; fm.alpha_scissor_threshold = 0.5
	for s: float in [1.0, -1.0]: var f := MeshInstance3D.new(); f.name = "Face"; f.mesh = q; f.material_override = fm; f.position.z = s * 0.127; f.rotation.y = 0.0 if s > 0.0 else PI; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(f); MoonShadow.no_receive(f)
	return n
## the corridor's barricades (Ship.BARS_41: x, z, whether it lies along the east leg), each with its back to the wall it is by, and the shade
## each leaves on the floor (the floor's light is every bay's own, traced without them)
const SHADE := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D pic : source_color, filter_linear, repeat_disable;
void fragment() { vec3 k = texture(pic, UV).rgb; float s = dot(k, vec3(0.3, 0.59, 0.11)); ALBEDO = vec3(0.0); ALPHA = 1.0 - pow(clamp(s, 0.0, 1.0), OUTPUT_IS_SRGB ? 0.4545 : 1.0); }
"""
static func bars(G: Node3D, list: Array) -> void:
	if not _mats.has("shade"): var s := Shader.new(); s.code = SHADE; var sm := ShaderMaterial.new(); sm.shader = s; sm.set_shader_parameter("pic", tex("bar_shade")); sm.render_priority = Gfx.PRIO_POOL; _mats.shade = sm
	var pl := PlaneMesh.new(); pl.size = Vector2(4.6, 2.4)
	for q: Array in list:
		var lies: bool = q[2]; var a := (0.0 if q[1] < EAST.origin.z else PI) if lies else (PI / 2 if q[0] < WEST.origin.x else -PI / 2)
		var n := put(G, "bar", Transform3D(Basis(Vector3.UP, a), Vector3(q[0], 0, q[1])), mat(EAST if lies else WEST, "rooms")); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; MoonShadow.caster(n)
		var f := MeshInstance3D.new(); f.mesh = pl; f.material_override = _mats.shade; f.position.y = 0.006; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(f)
## the supply crates' mesh and material (World._place_crates), for the part played: 4-2's lit as one on the control room's floor, 4-3's as one in the hall
static func crate(hall: bool) -> Array: return [mesh("hl_crate"), mat(HALL, "hall")] if hall else [mesh("br_crate"), mat(BRIDGE, "bridge")]
## the ship's screens, all of them, as bright as k now
static func flicker(k: float) -> void:
	for m: ShaderMaterial in _screens: m.set_shader_parameter("screens", k)
