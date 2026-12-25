class_name TitleArt
## The 초기화면's look (1.75.0, the owner's pick of its mockup: "어 이 시안대로 만들어"). The yard's own things: each mode's box a
## container's ribbed steel (이지모드 green, 하드모드 red, 게임시작 green) with a dangerous-goods placard stuck on it, 로그인 the
## riveted zinc data plate off a container's door, the game's name painted on a container the gantry crane holds up over them,
## and who a mode is for on a manila cargo tag. Drawn by the graphics card as the screen is (three small shaders and the
## CanvasItem's own calls): nothing is painted on the CPU as the game starts, and every size stays sharp.
## The numbers are the mockup's (its build script, kept in the session's scratch: the SVG it drew is turned into the shaders
## here line by line: the ribs, rust, streaks, grime, rails, corner castings and the light of Gfx._side's container sides).

const GREEN := Color("356b45"); const RED := Color("8c3a2b"); const BLUE := Color("2c4f7c"); const ZINC := Color("454c57")
const CRANE := Color("a89868")   # (c9a227 until the yard's cranes grew old behind it, (다음 버전), C-ㅁ-13: YardUltra.CRANE as the lamps show it)
const CREAM := Color("ece6d6")   # the placards' face
const TAG_TOP := Color("e2cc98"); const TAG_FOOT := Color("cdb279"); const TAG_EDGE := Color("8d7444"); const TAG_INK := Color("2a2116")
const STICKER := Color("e9e3d3"); const STICKER_INK := Color("1d2229")
const WHO := Color("c3c9d2")   # 로그인's line under its word

## a container's side (or, zinc 1, the zinc data plate), as Gfx._side paints the yard's: the ribs light and dark in turn, rust
## running down from the top rail, streaks and grime, the rails and corner posts, the corner castings with their oval holes,
## warm light at the top and dark at the foot; under a lamp (lit) its pool. Then the mockup's CSS filters: brightness,
## saturation, and grey for a box that cannot be pressed
const STEEL_GLSL := """shader_type canvas_item;
uniform vec3 col = vec3(0.208, 0.42, 0.271);
uniform vec2 wh = vec2(400.0, 86.0);
uniform float rib = 10.0;
uniform float lit = 0.0;
uniform float bright = 1.0;
uniform float sat = 1.0;
uniform float grey = 0.0;
uniform float seed = 1.0;
uniform float zinc = 0.0;
uniform float glow_up = 0.0;

float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) { float s = 0.0; float a = 0.5; for (int i = 0; i < 3; i++) { s += a * vn(p); p = p * 2.03 + vec2(17.1, 9.3); a *= 0.5; } return s / 0.875; }
// (as narrow about its middle as the SVG's fractal noise the mockup used: its spread 0.119, this one's 0.141)
float tn(vec2 p) { return 0.5 + (fbm(p) - 0.5) * 0.845; }
float band(float x, float a, float b, float w) { return clamp((x - a) / w + 0.5, 0.0, 1.0) * clamp((b - x) / w + 0.5, 0.0, 1.0); }
float rrect(vec2 p, vec2 c, vec2 hs, float r) { vec2 q = abs(p - c) - hs + r; return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r; }
float line(float d, float lw, float w) { return clamp((lw * 0.5 - abs(d)) / w + 0.5, 0.0, 1.0); }

void fragment() {
	vec2 px = UV * wh; vec2 aa = max(fwidth(px), vec2(0.001)); float w = aa.x; float wy = aa.y;
	vec3 c; float alpha = 1.0;
	if (zinc < 0.5) {
		float rail = max(4.0, round(wh.y * 0.07)); float post = max(4.0, round(wh.y * 0.075));
		float rx = mod(px.x, rib);
		c = col;
		c = mix(c, col * 1.16, band(rx, 0.0, rib * 0.28, w));
		c = mix(c, col * 0.74, band(rx, rib * 0.5, rib * 0.78, w));
		c = mix(c, vec3(0.0), 0.10 * band(rx, rib * 0.28, rib * 0.28 + 0.8, w));
		float cell = floor(px.x / 34.0);
		float r1 = h21(vec2(cell, seed)); float r2 = h21(vec2(cell + 7.3, seed * 1.7)); float r3 = h21(vec2(cell * 1.3, seed + 3.1)); float r4 = h21(vec2(cell + 2.1, seed + 9.4));
		float x0 = cell * 34.0 + r2 * 28.0;
		if (r1 < 0.9 && x0 > post + 2.0 && x0 < wh.x - post - 6.0) {
			float rw = mix(1.6, 4.5, r3); float rl = mix(0.25, 0.8, r4) * (wh.y - 2.0 * rail);
			float t = clamp((px.y - rail) / rl, 0.0, 1.0);
			c = mix(c, vec3(0.353, 0.157, 0.078), 0.62 * (1.0 - t) * band(px.x, x0, x0 + rw, w) * band(px.y, rail, rail + rl, wy));
		}
		// (the streaks' and the grime's colours as the mockup's filters drew them: worked out in linear light, shown as these)
		c = mix(c, vec3(0.527, 0.381, 0.272), clamp(0.80 - 2.0 * tn(vec2(px.x * 0.3, px.y * 0.012) + seed * 7.1), 0.0, 1.0));
		c = mix(c, vec3(0.293, 0.248, 0.221), clamp(0.85 - 2.0 * tn(px * 0.85 + seed * 3.3), 0.0, 1.0));
		vec3 rails = col * 0.55;
		float ps = max(band(px.x, -1.0, post, w), band(px.x, wh.x - post, wh.x + 1.0, w));
		c = mix(c, rails, max(max(band(px.y, -1.0, rail, wy), band(px.y, wh.y - rail, wh.y + 1.0, wy)), ps));
		c = mix(c, vec3(0.0), 0.35 * band(px.y, rail - 1.0, rail, wy) * (1.0 - ps));
		c = mix(c, vec3(1.0), 0.10 * band(px.y, wh.y - rail, wh.y - rail + 1.0, wy) * (1.0 - ps));
		float cw = max(9.0, round(wh.y * 0.17)); float ch = max(7.0, round(wh.y * 0.13));
		bool top = px.y < wh.y * 0.5;
		vec2 q = vec2(px.x < wh.x * 0.5 ? px.x : wh.x - px.x, top ? px.y : wh.y - px.y);
		float inC = band(q.x, -1.0, cw, w) * band(q.y, -1.0, ch, wy);
		c = mix(c, col * 0.40, inC);
		c = mix(c, vec3(1.0), 0.16 * inC * band(top ? px.y : px.y - (wh.y - ch), 0.0, 1.0, wy));
		float hh = max(2.5, ch * 0.34);
		c = mix(c, vec3(0.027, 0.035, 0.051), inC * clamp(0.5 - rrect(q, vec2(cw * 0.5, ch * 0.5), vec2(cw * 0.25, hh * 0.5), hh * 0.5) / w, 0.0, 1.0));
		float v = UV.y;
		vec4 lt = v < 0.45 ? mix(vec4(1.0, 0.835, 0.604, 0.10 + 0.12 * lit), vec4(1.0, 0.835, 0.604, 0.02 + 0.06 * lit), v / 0.45)
			: mix(vec4(1.0, 0.835, 0.604, 0.02 + 0.06 * lit), vec4(0.0, 0.0, 0.0, 0.34 - 0.12 * lit), (v - 0.45) / 0.55);
		c = mix(c, lt.rgb, lt.a);
		c = mix(c, vec3(1.0, 0.753, 0.408), 0.28 * lit * clamp(1.0 - length(px - vec2(wh.x * 0.5, 0.0)) / (0.75 * wh.x), 0.0, 1.0));
		c = mix(c, vec3(1.0, 0.659, 0.314), glow_up * clamp(1.0 - (1.0 - v) / 0.45, 0.0, 1.0));
	} else {
		c = UV.y < 0.5 ? mix(col * 1.25, col, UV.y * 2.0) : mix(col, col * 0.72, UV.y * 2.0 - 1.0);
		c = mix(c, vec3(1.0), 0.3 * clamp(0.9 * tn(vec2(px.x * 0.004, px.y * 0.9) + seed) - 0.38, 0.0, 1.0));
		c = mix(c, vec3(0.248, 0.221, 0.190), clamp(0.85 - 2.0 * tn(px * 0.7 + seed * 5.1), 0.0, 1.0));
		float inset = max(4.0, round(wh.y * 0.11));
		c = mix(c, vec3(0.0), 0.45 * line(rrect(px, wh * 0.5, wh * 0.5 - inset, 2.0), 1.4, w));
		c = mix(c, vec3(1.0), 0.16 * line(rrect(px, wh * 0.5 + 1.0, wh * 0.5 - inset, 2.0), 1.0, w));
		c = mix(c, vec3(1.0), 0.22 * line(rrect(px, wh * 0.5, wh * 0.5 - 0.5, 3.0), 1.0, w));
		alpha = clamp(0.5 - rrect(px, wh * 0.5, wh * 0.5, 3.0) / w, 0.0, 1.0);
		float rv = max(2.4, wh.y * 0.055);
		vec2 rc = vec2(px.x < wh.x * 0.5 ? inset * 0.5 : wh.x - inset * 0.5, px.y < wh.y * 0.5 ? inset * 0.5 : wh.y - inset * 0.5);
		vec2 rp = px - rc; float rd = length(rp);
		vec3 rcol = mix(vec3(0.851, 0.867, 0.89), vec3(0.29, 0.314, 0.353), clamp(length(rp + vec2(0.3 * rv)) / (1.4 * rv), 0.0, 1.0));
		c = mix(c, vec3(0.106, 0.118, 0.141), clamp((rv + 0.4 - rd) / w + 0.5, 0.0, 1.0));
		c = mix(c, rcol, clamp((rv - 0.4 - rd) / w + 0.5, 0.0, 1.0));
	}
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c = mix(c, vec3(l), grey);
	c *= bright;
	l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c = mix(vec3(l), c, sat);
	COLOR = vec4(clamp(c, 0.0, 1.0), alpha);
}
"""

## paint sprayed through a stencil and worn: a word's letters (and their shadow) with chips out of them here and there (the
## mockup's spray filter: noise at 0.6 a point, its upper fifth let through less and less)
const SPRAY_GLSL := """shader_type canvas_item;
uniform float seed = 4.0;
varying vec2 lp;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}
void vertex() { lp = VERTEX; }
void fragment() {
	float n = (0.5 * vn(lp * 0.6 + seed) + 0.25 * vn(lp * 1.21 + seed * 2.3 + 11.0)) / 0.75;
	n = 0.5 + (n - 0.5) * 0.725;   // (as narrow as the mockup's SVG noise: its spread 0.116, this one's 0.160)
	COLOR.a *= clamp(3.4 - 4.0 * n, 0.0, 1.0);
}
"""

## the air over the yard behind the 초기화면 (in place of 1.68.0's even dim): its edges and its foot darker (a vignette, the
## mockup's: an ellipse 70 x 75 % of the screen about (50 %, 46 %), clear inside 55 % of it; the lower 42 % going down to
## rgba(6, 9, 18, .55); a tenth over all), and a thin mist drifting over the ground (t: its time, still with 움직임 줄이기)
const AIR_GLSL := """shader_type canvas_item;
uniform vec2 wh = vec2(1280.0, 720.0);
uniform float t = 0.0;
uniform float mist = 1.0;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}
void fragment() {
	vec2 uv = UV;
	float r = length(vec2((uv.x - 0.5) / 0.70, (uv.y - 0.46) / 0.75));
	float a1 = 0.5 * clamp((r - 0.55) / 0.45, 0.0, 1.0);
	float a2 = 0.55 * clamp((uv.y - 0.58) / 0.42, 0.0, 1.0);
	float av = 1.0 - (1.0 - a1) * (1.0 - a2) * 0.9;
	vec2 p = uv * wh;
	float m = 0.6 * vn(vec2(p.x / 240.0 + t * 0.035, p.y / 70.0 - t * 0.008)) + 0.4 * vn(vec2(p.x / 110.0 - t * 0.05, p.y / 38.0 + 3.7));
	float am = mist * 0.075 * smoothstep(0.42, 0.9, m) * smoothstep(0.48, 0.95, uv.y);
	vec3 vc = vec3(0.0235, 0.0353, 0.0706); vec3 mc = vec3(0.62, 0.64, 0.66);
	float a = 1.0 - (1.0 - am) * (1.0 - av);
	COLOR = vec4((vc * av + mc * am * (1.0 - av)) / max(a, 0.001), a);
}
"""

static var _shaders := {}
static func shader(key: String) -> Shader:
	if not _shaders.has(key):
		var s := Shader.new(); s.code = {"steel": STEEL_GLSL, "spray": SPRAY_GLSL, "air": AIR_GLSL}[key]; _shaders[key] = s
	return _shaders[key]
static func material(key: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = shader(key); return m

## the steel's colour for a box: 이지모드 and 게임시작 green, 하드모드 red, 로그인 zinc; the name's container the yard's blue in
## the dark (0.62 of it)
static func steel_of(k: String) -> Color:
	match k:
		"hard": return RED
		"login": return ZINC
		"name": return Gfx.shade(BLUE, 0.62)
	return GREEN

## a dangerous-goods placard (a diamond, 56 units across as the mockup drew it) on a mode's box, its middle at c and s across:
## 이지모드 a lock-on sight, 하드모드 a skull and crossbones, 게임시작 go. dim: its light (0.9 on a box not lit)
static func placard(ci: CanvasItem, c: Vector2, s: float, kind: String, dim := 1.0) -> void:
	var k := s / 56.0
	var ink := Gfx.shade(Color("141414") if kind == "hard" else Color("1d5638"), dim)
	var edge := Gfx.shade(Color("a3261c") if kind == "hard" else Color("2b4a37"), dim)
	var face := Gfx.shade(CREAM, dim)
	ci.draw_set_transform_matrix(Transform2D(PI / 4.0, Vector2(k, k), 0.0, c) * Transform2D(0.0, Vector2(-28, -28)))
	var sb := StyleBoxFlat.new(); sb.set_corner_radius_all(3); sb.anti_aliasing_size = 0.6
	sb.bg_color = Color(0, 0, 0, 0.35); ci.draw_style_box(sb, Rect2(10.7, 11.1, 37, 37))
	sb.bg_color = face; ci.draw_style_box(sb, Rect2(9.5, 9.5, 37, 37))
	ci.draw_rect(Rect2(12.6, 12.6, 30.8, 30.8), edge, false, 1.6, true)
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, c - Vector2(28, 28) * k))
	match kind:
		"hard":
			var o := Vector2(16, 15)
			for a: Array in [[Vector2(2.5, 17.5), Vector2(21.5, 25.5)], [Vector2(21.5, 17.5), Vector2(2.5, 25.5)]]:
				ci.draw_line(o + a[0], o + a[1], ink, 3.0, true)
				for e: Vector2 in a: ci.draw_circle(o + e, 1.5, ink)
			for p: Vector2 in [Vector2(1.6, 16.2), Vector2(1.2, 19.4), Vector2(22.4, 16.2), Vector2(22.8, 19.4), Vector2(1.2, 24), Vector2(1.6, 27.2), Vector2(22.8, 24), Vector2(22.4, 27.2)]:
				ci.draw_circle(o + p, 1.9, ink)
			ci.draw_colored_polygon(_skull(o), ink)
			for e: Vector2 in [Vector2(8.4, 10), Vector2(15.6, 10)]: ci.draw_colored_polygon(_ellipse(o + e, 2.5, 2.7), face)
			ci.draw_colored_polygon(PackedVector2Array([o + Vector2(12, 12.4), o + Vector2(13.5, 15), o + Vector2(10.5, 15)]), face)
			for x: float in [9.6, 11.55, 13.5]: ci.draw_rect(Rect2(o + Vector2(x, 16.6), Vector2(0.9, 2.9)), face)
		"start":
			var tri := PackedVector2Array([Vector2(23.2, 18.6), Vector2(37.4, 28), Vector2(23.2, 37.4)])
			ci.draw_colored_polygon(tri, ink); ci.draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), ink, 1.6, true)
		_:   # the lock-on sight: a ring, four ticks, four corners, a dot
			ci.draw_arc(Vector2(28, 28), 6.6, 0.0, TAU, 40, ink, 2.4, true)
			for a: Array in [[Vector2(28, 18.2), Vector2(28, 22.6)], [Vector2(28, 33.4), Vector2(28, 37.8)], [Vector2(18.2, 28), Vector2(22.6, 28)], [Vector2(33.4, 28), Vector2(37.8, 28)]]:
				ci.draw_line(a[0], a[1], ink, 2.4, true)
				for e: Vector2 in a: ci.draw_circle(e, 1.2, ink)
			for pl: Array in [[Vector2(17.6, 22.6), Vector2(17.6, 17.6), Vector2(22.6, 17.6)], [Vector2(33.4, 17.6), Vector2(38.4, 17.6), Vector2(38.4, 22.6)],
				[Vector2(38.4, 33.4), Vector2(38.4, 38.4), Vector2(33.4, 38.4)], [Vector2(22.6, 38.4), Vector2(17.6, 38.4), Vector2(17.6, 33.4)]]:
				ci.draw_polyline(PackedVector2Array(pl), ink, 2.0, true)
			ci.draw_circle(Vector2(28, 28), 1.7, ink)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)

## the skull's outline (the mockup's path, its curves cut into short lines), moved by o
static func _skull(o: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for cv: Array in [[Vector2(12, 1.2), Vector2(6.6, 1.2), Vector2(3.2, 4.9), Vector2(3.2, 9.6)], [Vector2(3.2, 9.6), Vector2(3.2, 12.7), Vector2(4.8, 14.9), Vector2(7.0, 16.1)]]:
		for i in 8: pts.push_back(o + _bez(cv, i / 8.0))
	pts.push_back(o + Vector2(7.0, 16.1)); pts.push_back(o + Vector2(7.2, 19.5)); pts.push_back(o + Vector2(16.8, 19.5)); pts.push_back(o + Vector2(17.0, 16.1))
	for i in range(1, 9): pts.push_back(o + _bez([Vector2(17.0, 16.1), Vector2(19.2, 14.9), Vector2(20.8, 12.7), Vector2(20.8, 9.6)], i / 8.0))
	for i in range(1, 8): pts.push_back(o + _bez([Vector2(20.8, 9.6), Vector2(20.8, 4.9), Vector2(17.4, 1.2), Vector2(12, 1.2)], i / 8.0))   # (its end is where the outline began)
	return pts
static func _bez(c: Array, t: float) -> Vector2:
	var u := 1.0 - t
	return (c[0] as Vector2) * u * u * u + (c[1] as Vector2) * 3.0 * u * u * t + (c[2] as Vector2) * 3.0 * u * t * t + (c[3] as Vector2) * t * t * t
static func _ellipse(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 20: pts.push_back(c + Vector2(cos(TAU * i / 20.0) * rx, sin(TAU * i / 20.0) * ry))
	return pts

## 로그인's key (24 units across as the mockup drew it), its middle at c and s across, with the shadow under it
static func key_icon(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	var k := s / 24.0
	for pass_i in 2:
		var shade := pass_i == 0
		var cc := Color(0, 0, 0, 0.7 * col.a) if shade else col
		ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, c - Vector2(12, 12) * k + (Vector2(0, 1) if shade else Vector2.ZERO)))
		ci.draw_arc(Vector2(7.5, 12), 4.2, 0.0, TAU, 32, cc, 2.0, true)
		for a: Array in [[Vector2(11.7, 12), Vector2(21.5, 12)], [Vector2(18.2, 12), Vector2(18.2, 15.4)], [Vector2(21, 12), Vector2(21, 14.6)]]:
			ci.draw_line(a[0], a[1], cc, 2.0, true)
			for e: Vector2 in a: ci.draw_circle(e, 1.0, cc)
		if not shade: ci.draw_circle(Vector2(7.5, 12), 1.2, Color(CREAM, col.a))
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)

## the crane's rig over the name's container (w x h, its top left at the origin): the four ropes from the trolley's underside
## (hook: where it is, in these units) down to the head block, the head block on the spreader, the spreader's twistlocks in the
## container's top corners. The ropes only where the trolley is above the head block
static func rig(ci: CanvasItem, w: float, h: float, hook: Vector2) -> void:
	var sp := maxf(7.0, roundf(h * 0.095)); var hb := maxf(8.0, roundf(h * 0.13)); var hbw := roundf(w * 0.2)
	var spy := -sp; var hby := spy - hb
	if is_finite(hook.x) and hook.y < hby - 2.0:
		for f: float in [-0.32, -0.12, 0.12, 0.32]:
			var top := hook + Vector2(f * hbw, 0.0); var foot := Vector2(w / 2.0 + f * hbw, hby)
			ci.draw_line(top, foot, Color("15171c"), 2.2, true)
			ci.draw_line(top + Vector2(-0.6, 0.0), foot + Vector2(-0.6, 0.0), Color(Color("8d8f96"), 0.7), 0.7, true)
	var hx := (w - hbw) / 2.0
	ci.draw_rect(Rect2(hx, hby, hbw, hb), Gfx.shade(CRANE, 0.72)); ci.draw_rect(Rect2(hx, hby, hbw, 2), Color(1, 1, 1, 0.25)); ci.draw_rect(Rect2(hx, hby + hb - 2.0, hbw, 2), Color(0, 0, 0, 0.3))
	ci.draw_rect(Rect2(-8.0, spy, w + 16.0, sp), Gfx.shade(CRANE, 0.82)); ci.draw_rect(Rect2(-8.0, spy, w + 16.0, 1.5), Color(1, 1, 1, 0.28)); ci.draw_rect(Rect2(-8.0, spy + sp - 2.0, w + 16.0, 2), Color(0, 0, 0, 0.35))
	var ew := maxf(12.0, roundf(sp * 1.6))
	for x: float in [-12.0, w + 12.0 - ew]: ci.draw_rect(Rect2(x, spy - 2.0, ew, sp + 4.0), Gfx.shade(CRANE, 0.6))
## how far above the container its rig reaches: the spreader and the head block
static func rig_h(h: float) -> float: return maxf(7.0, roundf(h * 0.095)) + maxf(8.0, roundf(h * 0.13))

## a manila cargo tag s across (who a mode is for is written on it): its left corners cut, an eyelet on the left; from a mouse,
## a bit of twine from the eyelet to the pointer (to: where it is, in these units). Its soft shadow under it
static func tag(ci: CanvasItem, s: Vector2, to := Vector2.INF) -> void:
	var w := s.x; var h := s.y; var cut := h * 0.32; var eye := Vector2(h * 0.42, h / 2.0)
	var shape := PackedVector2Array([Vector2(cut, 0), Vector2(w, 0), Vector2(w, h), Vector2(cut, h), Vector2(0, h - cut), Vector2(0, cut)])
	for i in 3:
		var g := 1.0 + i * 2.0; var sh := PackedVector2Array()
		for p in shape: sh.push_back(p + Vector2(0, 5) + (p - Vector2(w / 2.0, h / 2.0)).sign() * g)
		ci.draw_colored_polygon(sh, Color(0, 0, 0, [0.2, 0.12, 0.07][i]))
	if is_finite(to.x):
		var mid := Vector2((to.x + eye.x) / 2.0 - 6.0, maxf(to.y, eye.y) + 10.0); var tw := PackedVector2Array()
		for i in 13:
			var t := i / 12.0; tw.push_back(to * (1.0 - t) * (1.0 - t) + mid * 2.0 * (1.0 - t) * t + eye * t * t)
		ci.draw_polyline(tw, Color("c9b27a"), 1.3, true)
	var cols := PackedColorArray()
	for p in shape: cols.push_back(TAG_TOP.lerp(TAG_FOOT, p.y / h))
	ci.draw_polygon(shape, cols)
	ci.draw_polyline(PackedVector2Array(Array(shape) + [shape[0]]), TAG_EDGE, 1.2, true)
	ci.draw_circle(eye, h * 0.2, Color("b5975c")); ci.draw_arc(eye, h * 0.2, 0.0, TAU, 24, Color("7d6538"), 1.0, true); ci.draw_circle(eye, h * 0.09, Color("1c1a16"))
