class_name GiantDen
extends RefCounted
## Where the giant drank his medicines ((다음 버전); the owner's film, C-ㄹ-11: a dark studio, the light from above, a great empty jar):
## and beside him the 장난감 집 he drank them for, its front open, its four rooms lit: they are stage 5's own four, the toy room and the
## bathroom upstairs, the kitchen and the living room below, a hundredth of the work and in the same places and colours. As he is
## (43 m) it comes to his thigh; a tenth of that and he walks about in it. A set for GiantSecret.
## The rooms are laid out in the stages' own measure (x, z from -70 to 70, y from 0 to 46) and drawn ten times smaller (_room), a
## little less deep. One shader for all of it (DEN): the game's sun and fill light it, as they light him, and so his shadow falls on it;
## the house's lamps are worked out in it.

const HOUSE := Vector3(19.5, 0.0, -5.0); const TURN := -0.30     # where the house stands, how it is turned
const W := 15.0; const D := 6.4                                 # half as wide, half as deep as it is
const F0 := 0.8; const STOREY := 5.3; const CLEAR := 4.75        # its lower floor, from one floor to the next, how high a room is
const EAVES := F0 + STOREY * 2.0; const RIDGE := 19.4
const JAR := Vector3(-33.0, 0.0, -4.0)
const SOFA := Vector2(-4.0, 6.0)                                 # the living room's: the middle of its seat (x, z), its back to the fire

var root: Node3D; var house: Node3D; var mat: ShaderMaterial; var clock := 0.0; var jar: MeshInstance3D; var pile: Node3D; var last: MeshInstance3D

const P := 1.0 / 8.0
const PAINT := 1.0 * P; const WOOD := 2.0 * P; const SHINGLE := 3.0 * P; const TILE := 4.0 * P; const CHECK := 5.0 * P; const GLOSS := 6.0 * P; const LIT := 7.0 * P; const GROUND := 1.0
const DEN := """
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform mat4 house_inv; uniform float lamps = 1.0; uniform float clock = 0.0; uniform vec2 pool = vec2(4.0, -2.0); uniform vec3 dusk = vec3(0.066, 0.068, 0.066);
varying vec3 wp; varying vec3 q; varying vec3 qn;
//ALBEDO
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; q = (house_inv * vec4(wp, 1.0)).xyz; qn = mat3(house_inv) * (mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	float kind = floor(COLOR.a * 8.0 + 0.5); vec3 c = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2)); vec2 u = UV; float rough = 0.8; float sp = 0.3; vec3 em = vec3(0.0); float px = max(length(fwidth(u)), 0.0001);
	if (kind < 1.5) { c *= 0.92 + 0.12 * texture(noise_tex, u * 0.05).b; }
	else if (kind < 2.5) { vec4 g = texture(noise_tex, u * vec2(0.03, 0.42)); c *= 0.66 + 0.62 * (g.r * 0.6 + texture(noise_tex, u * vec2(0.09, 1.6)).b * 0.4); rough = 0.5; sp = 0.4; }
	else if (kind < 3.5) { float row = floor(u.y / 0.72); vec2 f = vec2(fract(u.x / 0.62 + 0.5 * mod(row, 2.0)), fract(u.y / 0.72)); float id = h1(vec2(floor(u.x / 0.62 + 0.5 * mod(row, 2.0)), row)); float x = f.x - 0.5; float lip = f.y - 0.16 * (1.0 - 4.0 * x * x) + 0.02; float fine = clamp(1.5 - px * 1.6, 0.0, 1.0);
		c *= mix(0.80, (0.74 + 0.42 * id) * mix(0.45, 1.0, smoothstep(-0.02, 0.18, lip)) * (1.0 - 0.35 * smoothstep(0.42, 0.5, abs(x))), fine); rough = 0.62; }
	else if (kind < 4.5) { vec2 f = abs(fract(u / 1.0) - 0.5); float line = smoothstep(0.465 - px * 0.5, 0.485 + px * 0.5, max(f.x, f.y)) * clamp(1.5 - px * 2.4, 0.0, 1.0); c *= (0.90 + 0.16 * h1(floor(u))) * (1.0 - 0.32 * line); rough = 0.28; sp = 0.5; }
	else if (kind < 5.5) { vec2 f = step(0.5, fract(u / 0.62)); float s = f.x + f.y; c = mix(vec3(0.86), c, clamp(mix(0.55, s * 0.5, clamp(1.6 - px * 2.0, 0.0, 1.0)) + 0.02, 0.0, 1.0)); }
	else if (kind < 6.5) { rough = 0.25; sp = 0.55; }
	else if (kind < 7.5) { em = c * (1.6 + 0.10 * sin(clock * 9.0 + wp.x * 3.0) * step(0.5, fract(COLOR.r * 7.0))); c = vec3(0.02); }
	else {   // the studio's floor, dark all round the pool of light he stands in
		float d = length((wp.xz - pool) * vec2(0.86, 1.25)); float k = exp(-pow(d / 44.0, 2.0)); vec4 g = texture(noise_tex, wp.xz * 0.012); c = vec3(0.115, 0.113, 0.112) * (0.86 + 0.20 * g.b) * k; em = dusk * (1.0 - k) * mix(1.0, 0.72, smoothstep(40.0, 200.0, d)); rough = 0.55 + 0.2 * g.r; sp = 0.35 * k; }
	// the house's own lamps: one under each room's ceiling
	if (kind < 7.5) {
		float in_ = step(abs(q.x), 14.9) * step(abs(q.z), 6.45) * step(0.55, q.y) * step(q.y, 11.0);
		if (in_ > 0.5) {
			float fl = floor((q.y - 0.55) / 5.3); vec3 at = vec3(q.x < 0.0 ? -7.4 : 7.4, 0.8 + fl * 5.3 + 4.1, 0.6); vec3 d = at - q; float r2 = dot(d, d); float e = (max(dot(normalize(qn), d) / sqrt(r2), 0.0) * 0.86 + 0.14) * 15.0 / (7.0 + r2);
			float foot = smoothstep(0.0, 0.5, q.y - 0.8 - fl * 5.3) * 0.35 + 0.65; em += c * vec3(1.0, 0.80, 0.56) * e * foot * lamps; }
	}
	ALBEDO = albedo_of(c); EMISSION = albedo_of(em); ROUGHNESS = rough; SPECULAR = sp;
}
"""
## the dark all round, a little lighter low down behind him
const BACK := """
shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, shadows_disabled;
uniform vec3 dusk = vec3(0.066, 0.068, 0.066); varying vec3 way;
//ALBEDO
void vertex() { way = normalize(VERTEX); }
void fragment() { float k = exp(-pow(max(way.y, 0.0) / 0.42, 2.0)); ALBEDO = albedo_of(dusk * mix(0.16, 0.72, k)); }
"""
static func _c(c: Color, k: float) -> Color: return Color(c.r, c.g, c.b, k)

# ---------------- the rooms ----------------
class Room:
	var k: RoomKit
	static func _c(c: Color, tag: float) -> Color: return Color(c.r, c.g, c.b, tag)
	func box(a: Vector3, b: Vector3, c: Color, tag := PAINT, grain := 0, bev := 0.0) -> void: k.box(a, b, _c(c, tag), grain, bev)
	func legs(a: Vector3, b: Vector3, t: float, c: Color, tag := WOOD) -> void:
		for x: float in [a.x, b.x - t]:
			for z: float in [a.z, b.z - t]: box(Vector3(x, a.y, z), Vector3(x + t, b.y, z + t), c, tag, 1)
	func cyl(at: Vector3, r: float, h: float, c: Color, tag := PAINT, r1 := -1.0, n := 14) -> void: k.cyl(at, r, r if r1 < 0.0 else r1, h, _c(c, tag), n)
	func ball(at: Vector3, r: Vector3, c: Color, tag := PAINT) -> void: k.ball(at, r, _c(c, tag), 14, 9)
	func books(a: Vector3, b: Vector3, rows: int, sd: int) -> void:   # (shelves of them, their backs to the front)
		var r := RandomNumberGenerator.new(); r.seed = sd; var hh := (b.y - a.y) / rows; var cs := [Color("c23a2e"), Color("2f6fb5"), Color("2f8f5a"), Color("e0b03a"), Color("7a4aa0"), Color("e8e2d2"), Color("d4702c"), Color("274a6b")]
		for i in rows:
			var x := a.x
			while x < b.x - 1.2: var w := r.randf_range(1.1, 2.2); var h := hh * r.randf_range(0.62, 0.86); box(Vector3(x, a.y + hh * i + 0.6, a.z), Vector3(minf(x + w - 0.12, b.x), a.y + hh * i + 0.6 + h, b.z), cs[r.randi() % cs.size()], PAINT, 1); x += w
	func window(x: float, y: float, z: float, w: float, h: float, on_x: bool, sky: Color, cur: Color) -> void:   # (in the back wall, or in a side one)
		var f := func(a: Vector2, b: Vector2, o0: float, o1: float, c: Color, tag: float) -> void:
			if on_x: box(Vector3(minf(x + o0, x + o1), a.y, z + a.x), Vector3(maxf(x + o0, x + o1), b.y, z + b.x), c, tag)
			else: box(Vector3(x + a.x, a.y, z + o0), Vector3(x + b.x, b.y, z + o1), c, tag)
		var s := -signf(x) if on_x else 1.0; f.call(Vector2(-w, y), Vector2(w, y + h), 0.0, 0.25 * s, sky, LIT); var t := Color("f4efe4")
		for q: Array in [[-w - 1.4, y - 1.4, w + 1.4, y], [-w - 1.4, y + h, w + 1.4, y + h + 1.4], [-w - 1.4, y, -w, y + h], [w, y, w + 1.4, y + h], [-0.4, y, 0.4, y + h], [-w, y + h * 0.5 - 0.35, w, y + h * 0.5 + 0.35]]: f.call(Vector2(q[0], q[1]), Vector2(q[2], q[3]), 0.0, 0.7 * s, t, PAINT)
		for sx: float in [-1.0, 1.0]: f.call(Vector2(minf(sx * (w + 0.6), sx * (w + 5.0)), y - 6.0), Vector2(maxf(sx * (w + 0.6), sx * (w + 5.0)), y + h + 2.5), 0.4 * s, 1.6 * s, cur, PAINT)
	func shell(wall: Color, floor_: Color, ftag: float, band: Color, band_y: float, btag: float, ceil_ := Color("f1ece0")) -> void:
		k.quad(Vector3(-70, 0, -70), Vector3(70, 0, -70), Vector3(70, 0, 78), Vector3(-70, 0, 78), Vector3.UP, _c(floor_, ftag), Vector2(0, 0), Vector2(24, 0), Vector2(24, 25), Vector2(0, 25)); k.quad(Vector3(-70, 47.0, -70), Vector3(70, 47.0, -70), Vector3(70, 47.0, 78), Vector3(-70, 47.0, 78), Vector3.DOWN, _c(ceil_, PAINT))
		for s: Array in [[Vector3(-70, 0, -70), Vector3(70, 0, -70), Vector3.BACK], [Vector3(-70, 0, 78), Vector3(-70, 0, -70), Vector3.RIGHT], [Vector3(70, 0, -70), Vector3(70, 0, 78), Vector3.LEFT]]:
			var a: Vector3 = s[0]; var b: Vector3 = s[1]; var n: Vector3 = s[2]; var l := a.distance_to(b) / 5.0; var u := Vector3.UP
			if band_y > 0.0: k.quad(a, b, b + u * band_y, a + u * band_y, n, _c(band, btag), Vector2(0, 0), Vector2(l, 0), Vector2(l, band_y / 5.0), Vector2(0, band_y / 5.0))
			k.quad(a + u * band_y, b + u * band_y, b + u * 47.0, a + u * 47.0, n, _c(wall, PAINT), Vector2(0, 0), Vector2(l, 0), Vector2(l, 8), Vector2(0, 8)); var o := n * 0.8
			for y: Array in [[0.0, 2.2], [44.4, 47.0], [band_y - 0.5, band_y + 0.7]]:
				if y[1] > 1.0: k.quad(a + o + u * y[0], b + o + u * y[0], b + o + u * y[1], a + o + u * y[1], n, _c(Color("f4efe4"), PAINT)); k.quad(a + o + u * y[1], b + o + u * y[1], b + u * y[1], a + u * y[1], Vector3.UP, _c(Color("f4efe4"), PAINT))

const HONEY := Color("cf9246"); const TEAL := Color("2f6f69"); const CREAM := Color("f2dfb8"); const RED := Color("c8332a"); const BLUE := Color("2c62c4"); const GREEN := Color("2f9a4e"); const YELLOW := Color("f0bd28"); const WHITE := Color("f3f1ea")
static func _toy_room(r: Room) -> void:
	r.shell(CREAM, Color("b8743a"), WOOD, CREAM, 0.0, PAINT); r.window(70.0, 16.0, 20.0, 12.0, 20.0, true, Color("a9d4ec"), WHITE)
	r.box(Vector3(-46, 0.0, 34), Vector3(40, 0.7, 68), Color("4f9a3c")); r.box(Vector3(-46, 0.7, 48), Vector3(40, 0.9, 54), Color("8c8c88")); r.box(Vector3(-8, 0.7, 34), Vector3(-2, 0.92, 68), Color("8c8c88")); for q: Array in [[-30, 60, "2f7fb0"], [22, 41, "2f7fb0"]]: r.cyl(Vector3(q[0], 0.7, q[1]), 5.0, 0.3, Color(q[2]))
	r.box(Vector3(10, 3.0, -34), Vector3(64, 5.6, 26), HONEY, WOOD, 0, 0.3); r.box(Vector3(11, 5.6, -33), Vector3(63, 8.6, 25), BLUE, CHECK, 0, 0.8); r.box(Vector3(12, 8.6, -32), Vector3(24, 11.0, -14), WHITE, PAINT, 0, 0.8); r.legs(Vector3(9, 0, -35), Vector3(65, 31, 27), 2.8, HONEY)
	r.box(Vector3(10, 25.5, -34), Vector3(64, 28.4, 26), HONEY, WOOD, 0, 0.3); r.box(Vector3(11, 28.4, -33), Vector3(63, 30.6, 25), BLUE, CHECK, 0, 0.6); r.box(Vector3(9, 32.0, 25), Vector3(65, 34.0, 27), HONEY, WOOD, 0); var cs := [RED, BLUE, YELLOW, GREEN]
	for i in 9: r.box(Vector3(11 + i * 6.0, 34.0, 24.2), Vector3(15.4 + i * 6.0, 36.6, 27.6), cs[i % 4], GLOSS, 0, 0.2)
	r.box(Vector3(46, 30.6, -30), Vector3(58, 42.0, -18), Color("b5562f"), PAINT, 0, 0.2); r.k.lathe(Vector3(52, 42.0, -24), PackedVector2Array([Vector2(9.5, 0), Vector2(0.1, 5.0)]), _c(Color("c0482c"), SHINGLE), 4, false, PI / 4.0, TAU + PI / 4.0); r.box(Vector3(50.4, 33, -18.1), Vector3(53.6, 38, -17.7), Color("3a2018"))
	r.k.sweep(PackedVector3Array([Vector3(6, 29.0, 6), Vector3(2, 24, 12), Vector3(-1, 15.0, 20), Vector3(-4, 6.0, 28), Vector3(-7, 2.0, 33), Vector3(-11, 1.4, 37)]), PackedVector2Array([Vector2(-4.4, 2.2), Vector2(-4.4, 0), Vector2(4.4, 0), Vector2(4.4, 2.2), Vector2(4.9, 2.2), Vector2(4.9, -0.6), Vector2(-4.9, -0.6), Vector2(-4.9, 2.2)]), _c(YELLOW, GLOSS), Vector3.UP, true)
	r.box(Vector3(-64, 11.0, -26), Vector3(-24, 13.0, 16), Color("dcb268"), WOOD, 2, 0.3); r.legs(Vector3(-63, 0, -25), Vector3(-25, 11, 15), 2.6, Color("cfa257")); r.ball(Vector3(-54, 18.5, -12), Vector3.ONE * 5.0, Color("2f7fb0"), GLOSS); r.cyl(Vector3(-54, 13.0, -12), 3.0, 1.0, HONEY, WOOD); r.cyl(Vector3(-38, 13, -14), 3.0, 7.0, Color("1f8a8a"), GLOSS); for i in 5: r.cyl(Vector3(-39.6 + i * 0.8, 18, -14 + (i % 2)), 0.45, 6.0 + i % 3, cs[i % 4], PAINT, 0.45, 6)
	r.box(Vector3(-58, 0, -69.5), Vector3(-10, 24, -58), HONEY.darkened(0.08), WOOD, 0, 0.3); r.books(Vector3(-56, 0.6, -58.4), Vector3(-12, 23.2, -57.4), 3, 4); r.box(Vector3(4, 0, -69.5), Vector3(6.5, 0.1, -69), HONEY)
	r.box(Vector3(-66, 0, 24), Vector3(-52, 8, 40), BLUE, GLOSS, 0, 0.4); r.box(Vector3(48, 0, 36), Vector3(64, 8, 52), RED, GLOSS, 0, 0.4); r.ball(Vector3(-40, 4.4, 28), Vector3.ONE * 4.4, Color("d4702c"))
static func _bathroom(r: Room) -> void:
	var tl := Color("86c6bb"); var tw := Color("f4f4f0"); r.shell(Color("eee6d4"), Color("c9c9c4"), TILE, tl, 17.0, TILE); r.window(70.0, 24.0, -14.0, 9.0, 14.0, true, Color("b8d8e6"), Color("dfeaf0"))
	r.box(Vector3(20, 0, -34), Vector3(66, 9.0, 30), tw, GLOSS, 0, 1.4); r.box(Vector3(24, 9.02, -30), Vector3(62, 9.1, 26), Color("3fb4c4"), GLOSS); r.ball(Vector3(38, 10.6, 8), Vector3(3.0, 2.2, 3.6), YELLOW, GLOSS); r.ball(Vector3(38, 13.4, 9.6), Vector3.ONE * 1.8, YELLOW, GLOSS)
	var fr := RandomNumberGenerator.new(); fr.seed = 52   # (foam on it, thick about where he sits)
	for i in 46: var a := i * 2.4; var d := sqrt(i / 46.0) * 15.0 + 5.0; var at := Vector3(clampf(43.0 + cos(a) * d, 25.0, 61.0), 9.0, clampf(-22.0 + sin(a) * d * 0.8, -29.0, 25.0)); var z := fr.randf_range(1.2, 3.0) * (1.25 - d / 32.0); r.k.ball(at, Vector3(z * 1.25, z * 1.1, z * 1.25), _c(Color("f7f9fb"), PAINT), 8, 5)
	r.cyl(Vector3(63, 9, -8), 0.7, 9.0, Color("c8ccd0"), GLOSS); r.box(Vector3(54, 17.4, -8.6), Vector3(63.6, 18.8, -7.4), Color("c8ccd0"), GLOSS)
	r.box(Vector3(-30, 5.0, -69.5), Vector3(16, 14.0, -54), Color("8d5a33"), WOOD, 0, 0.3); r.box(Vector3(-31, 14.0, -69.5), Vector3(17, 15.6, -53), tw, TILE, 0, 0.2); for x: float in [-20.0, 6.0]: r.cyl(Vector3(x, 15.6, -61), 5.0, 2.0, tw, GLOSS, 6.0); r.cyl(Vector3(x, 15.6, -67.5), 0.6, 6.5, Color("c8ccd0"), GLOSS)
	r.box(Vector3(-28, 21, -69.6), Vector3(14, 38, -68.8), Color("f4f4f0")); r.box(Vector3(-27, 22, -68.8), Vector3(13, 37, -68.6), Color("7fa9b4"), LIT)
	r.box(Vector3(-69.5, 0, -30), Vector3(-46, 11, -26), tl, TILE); r.box(Vector3(-69.5, 11, -30.6), Vector3(-45.4, 12.4, -25.4), tw, GLOSS, 0, 0.2); r.ball(Vector3(-56, 7.4, -17), Vector3(5.6, 3.6, 7.0), tw, GLOSS); r.cyl(Vector3(-56, 0, -18), 3.4, 6.0, tw, GLOSS, 4.4); r.box(Vector3(-61, 9.0, -25.4), Vector3(-51, 19, -21), tw, GLOSS, 0, 0.8); r.box(Vector3(-61, 10.6, -22), Vector3(-51, 11.2, -10), tw, GLOSS, 0, 0.3)
	r.box(Vector3(-52, 0.0, 24), Vector3(-26, 0.9, 44), Color("6fa8c9"), PAINT, 0, 0.3); r.cyl(Vector3(-60, 0, 8), 4.4, 9.0, Color("8a5a34"), WOOD, 5.4); r.box(Vector3(-69.4, 20, 34), Vector3(-68.0, 34, 44), Color("e58aa0")); r.box(Vector3(-69.4, 20, 48), Vector3(-68.0, 34, 58), Color("f0d060")); for q: Array in [[8, 20, "f0c43c"], [-10, 4, "e58aa0"], [2, 52, "7fc0a0"]]: r.box(Vector3(q[0], 0, q[1]), Vector3(float(q[0]) + 7.0, 2.4, float(q[1]) + 5.0), Color(q[2]), PAINT, 0, 0.5)
static func _kitchen(r: Room) -> void:
	r.shell(Color("f0e8d2"), Color("d8cfbd"), TILE, Color("eeece6"), 0.0, TILE); r.window(70.0, 20.0, 8.0, 10.0, 15.0, true, Color("cfe6ef"), Color("d8504a")); var top := Color("dedbd4"); var wh := Color("ece7d8"); var st := Color("b7bbc0")
	r.box(Vector3(-40, 0, -69.5), Vector3(69.5, 13.0, -50), TEAL, PAINT, 0, 0.3); r.box(Vector3(-41, 13.0, -69.5), Vector3(69.5, 14.6, -49), top, GLOSS, 0, 0.2); r.box(Vector3(50, 0, -50), Vector3(69.5, 13.0, 34), TEAL, PAINT, 0, 0.3); r.box(Vector3(49, 13.0, -49), Vector3(69.5, 14.6, 35), top, GLOSS, 0, 0.2)
	for i in 8: r.box(Vector3(-37 + i * 11.0, 2.0, -50.1), Vector3(-28 + i * 11.0, 11.4, -49.5), TEAL.lightened(0.07), PAINT, 0, 0.2); r.ball(Vector3(-29.4 + i * 11.0, 8.6, -49.2), Vector3.ONE * 0.6, Color("d9a441"), GLOSS)
	r.box(Vector3(-40, 28, -69.5), Vector3(-8, 42, -59), wh, PAINT, 0, 0.3); r.box(Vector3(16, 28, -69.5), Vector3(69, 42, -59), wh, PAINT, 0, 0.3); r.box(Vector3(-6, 26, -69.5), Vector3(14, 30, -53), st, GLOSS, 0, 0.3); r.box(Vector3(0, 30, -69.5), Vector3(8, 47, -61), st, GLOSS)
	r.box(Vector3(-6, 1.0, -50.6), Vector3(14, 14.7, -48.6), Color("26282b"), GLOSS, 0, 0.3); r.box(Vector3(-4, 3, -48.6), Vector3(12, 9.4, -48.3), Color("d06a22"), LIT); for q: Array in [[-1, -64], [9, -64], [-1, -56], [9, -56]]: r.cyl(Vector3(q[0], 14.6, q[1]), 2.8, 0.6, Color("26282b"))
	r.cyl(Vector3(9, 15.2, -56), 3.2, 4.4, RED, GLOSS); r.box(Vector3(-66, 0, -68), Vector3(-44, 30, -46), Color("8fdcc0"), GLOSS, 0, 1.6); r.box(Vector3(-65, 20.4, -46.1), Vector3(-45, 20.9, -45.6), Color("5fae94"), GLOSS); for y: Array in [[10, 17], [22, 27]]: r.box(Vector3(-64, y[0], -45.8), Vector3(-63, y[1], -44.6), Color("e8ecee"), GLOSS)
	r.box(Vector3(-24, 14.0, -26), Vector3(24, 16.4, 2), Color("d79a50"), WOOD, 0, 0.4); r.legs(Vector3(-23, 0, -25), Vector3(23, 14, 1), 3.0, Color("3f8a84"), PAINT); r.ball(Vector3(-6, 17.8, -12), Vector3.ONE * 2.2, RED, GLOSS); r.box(Vector3(4, 16.4, -20), Vector3(16, 17.2, -10), GREEN)
	r.box(Vector3(-60, 11.0, 14), Vector3(-26, 12.6, 46), RED, CHECK, 0, 0.3); r.box(Vector3(-60.2, 6.0, 45.6), Vector3(-25.8, 11.4, 46.4), RED, CHECK); r.legs(Vector3(-57, 0, 17), Vector3(-29, 11, 43), 2.4, WHITE, PAINT); r.cyl(Vector3(-44, 12.6, 30), 4.0, 2.2, WHITE, GLOSS, 6.0); r.ball(Vector3(-45, 15.6, 30), Vector3.ONE * 2.2, RED); r.ball(Vector3(-42, 15.4, 31), Vector3.ONE * 2.0, YELLOW)
	for q: Array in [[-68, 24], [-22, 24], [-48, 52]]: r.box(Vector3(q[0], 7.0, q[1]), Vector3(float(q[0]) + 9.0, 8.2, float(q[1]) + 9.0), WHITE, PAINT, 0, 0.2); r.legs(Vector3(q[0], 0, q[1]), Vector3(float(q[0]) + 9.0, 7, float(q[1]) + 9.0), 1.3, WHITE, PAINT); r.box(Vector3(q[0], 8.2, float(q[1]) + (7.8 if q[1] == 52 else 0.0)), Vector3(float(q[0]) + (9.0 if q[1] == 52 else 1.2), 19, float(q[1]) + 9.0), WHITE, PAINT, 0, 0.2)
	r.cyl(Vector3(0, 40, -6), 0.4, 7.0, Color("222222")); r.k.lathe(Vector3(0, 34, -6), PackedVector2Array([Vector2(8.0, 0), Vector2(7.0, 2.2), Vector2(2.0, 6.0), Vector2(0.4, 6.4)]), _c(Color("0f6b4a"), GLOSS), 18); r.ball(Vector3(0, 34.6, -6), Vector3.ONE * 2.2, Color("ffe2a8"), LIT)
static func _living(r: Room) -> void:
	r.shell(Color("eac9a6"), Color("9c5a2e"), WOOD, Color("1f5a48"), 15.0, PAINT, Color("ecd6b8")); r.window(-34.0, 18.0, -70.0, 9.0, 18.0, false, Color("26346e"), Color("7a1f22")); r.window(-70.0, 18.0, 6.0, 9.0, 18.0, true, Color("26346e"), Color("7a1f22"))
	for x: float in [-40.0, 0.0, 40.0]: r.box(Vector3(x - 2.4, 42.4, -70), Vector3(x + 2.4, 46.9, 77), Color("4a2a1a"), WOOD, 2)
	r.box(Vector3(18, 0, -69.5), Vector3(50, 47, -60), Color("7d6a58"), TILE); r.box(Vector3(14, 20, -69.5), Vector3(54, 22.6, -56), Color("e9ddc8"), PAINT, 0, 0.3); r.box(Vector3(17, 0, -62), Vector3(24, 20, -57), Color("e9ddc8"), PAINT, 0, 0.3); r.box(Vector3(44, 0, -62), Vector3(51, 20, -57), Color("e9ddc8"), PAINT, 0, 0.3); r.box(Vector3(24, 0, -60.4), Vector3(44, 14, -59.6), Color("1a0f0a")); for i in 3: r.ball(Vector3(29 + i * 5.0, 4.0 + (i % 2) * 1.4, -58.6), Vector3(3.0, 4.6 + (i % 2) * 1.6, 1.0), Color("ff8a2a"), LIT)
	r.box(Vector3(27, 26, -59.8), Vector3(41, 40, -59.2), Color("b58a3a"), GLOSS); r.box(Vector3(28.4, 27.4, -59.2), Vector3(39.6, 38.6, -59.0), Color("34507a"))
	r.box(Vector3(-20, 0, -69.5), Vector3(12, 36, -60), Color("5a3320"), WOOD, 1, 0.3); r.books(Vector3(-18, 1.0, -60.4), Vector3(10, 35, -59.4), 4, 9); r.box(Vector3(55, 0, -69), Vector3(69, 34, -60), Color("5a3320"), WOOD, 1, 0.3); r.books(Vector3(56, 1.0, -60.4), Vector3(68, 33, -59.4), 4, 12)
	r.k.disc(Vector3(-2, 0.5, 6), 30.0, _c(Color("7a1c22"), PAINT), 36); r.k.disc(Vector3(-2, 0.7, 6), 25.0, _c(Color("1c2438"), PAINT), 36); r.k.disc(Vector3(-2, 0.9, 6), 20.0, _c(Color("96262a"), PAINT), 36)
	var so := Color("a83626"); r.box(Vector3(SOFA.x - 26, 2.0, SOFA.y - 6.0), Vector3(SOFA.x + 26, 9.0, SOFA.y + 12.0), so, PAINT, 0, 1.2); r.box(Vector3(SOFA.x - 26, 2.0, SOFA.y - 12.0), Vector3(SOFA.x + 26, 20.0, SOFA.y - 4.0), so, PAINT, 0, 1.6); for sx: float in [-1.0, 1.0]: r.box(Vector3(minf(SOFA.x + sx * 25.0, SOFA.x + sx * 32.0), 2.0, SOFA.y - 12.0), Vector3(maxf(SOFA.x + sx * 25.0, SOFA.x + sx * 32.0), 13.5, SOFA.y + 12.0), so, PAINT, 0, 1.6)
	r.box(Vector3(-58, 2, 18), Vector3(-40, 8.4, 38), YELLOW.darkened(0.1), PAINT, 0, 1.4); r.box(Vector3(-62, 2, 16), Vector3(-55, 19, 40), YELLOW.darkened(0.1), PAINT, 0, 1.6); r.box(Vector3(-50, 6.0, 48), Vector3(-34, 7.6, 62), Color("4a2a1a"), WOOD, 0, 0.3); r.legs(Vector3(-49, 0.0, 49), Vector3(-35, 6.0, 61), 1.6, Color("3a2014"))
	r.box(Vector3(46, 0, -20), Vector3(69, 17, 20), Color("15110f"), GLOSS, 0, 0.8); r.box(Vector3(38, 10.0, -18), Vector3(47, 12.4, 18), Color("15110f"), GLOSS, 0, 0.3); r.box(Vector3(38.6, 12.4, -16), Vector3(46, 13.0, 16), WHITE, GLOSS); r.box(Vector3(26, 0, -6), Vector3(34, 8, 6), RED.darkened(0.2), PAINT, 0, 0.5)
	r.box(Vector3(-62, 6, -66), Vector3(-46, 8, -58), Color("3a2014"), WOOD); r.cyl(Vector3(-62, 0, 52), 1.0, 26.0, Color("b58a3a"), GLOSS); r.k.lathe(Vector3(-62, 24, 52), PackedVector2Array([Vector2(6.0, 0), Vector2(4.0, 7.0)]), _c(Color("ffd9a0"), LIT), 16)

## the house round them: its base, its floors and walls, the roof with its chimney and its round window, the white trim of its open front, a
## step up to it
static func house_mesh() -> ArrayMesh:
	var k := RoomKit.new(); var out := Color("f3e6c6"); var tr := Color("fbf8ef"); var roof := Color("3a6c86"); var ds := D * 2.0 / 148.0
	for q: Array in [[-1.0, 1, _toy_room], [1.0, 1, _bathroom], [-1.0, 0, _kitchen], [1.0, 0, _living]]:
		k.set_xf(Transform3D(Basis.from_scale(Vector3(7.2 / 70.0, CLEAR / 47.0, ds)), Vector3(q[0] * (W * 0.5 - 0.1), F0 + STOREY * q[1], -D + 70.0 * ds))); var r := Room.new(); r.k = k; (q[2] as Callable).call(r)
	k.set_xf(Transform3D.IDENTITY); var b := func(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, c: Color, t := PAINT, g := 0, e := 0.06) -> void: k.box(Vector3(x0, y0, z0), Vector3(x1, y1, z1), _c(c, t), g, e)
	b.call(-W - 1.6, 0.0, -D - 1.6, W + 1.6, F0 - 0.25, D + 2.6, Color("8a5a34"), WOOD, 0, 0.12); b.call(-W - 0.3, F0 - 0.25, -D - 0.4, W + 0.3, F0 - 0.002, D + 0.30, tr)
	b.call(-W - 0.3, F0, -D - 0.45, W + 0.3, EAVES, -D - 0.01, out)
	for s: float in [-1.0, 1.0]:
		b.call(minf(s * W, s * (W + 0.42)), F0, -D - 0.45, maxf(s * W, s * (W + 0.42)), EAVES, D, out); b.call(minf(s * (W - 0.05), s * (W + 0.5)), F0, D - 0.5, maxf(s * (W - 0.05), s * (W + 0.5)), EAVES, D + 0.12, tr)
		for y: float in [F0 + 1.6, F0 + STOREY + 1.6]:   # (windows in its sides, their shutters)
			var x := s * (W + 0.42); var x1 := s * (W + 0.52); b.call(minf(x, x1), y, -1.6, maxf(x, x1), y + 2.2, 1.0, Color("ffd9a0"), LIT); b.call(minf(x, s * (W + 0.6)), y - 0.2, -1.8, maxf(x, s * (W + 0.6)), y, 1.2, tr); b.call(minf(x, s * (W + 0.6)), y + 2.2, -1.8, maxf(x, s * (W + 0.6)), y + 2.4, 1.2, tr)
			for z: float in [-2.7, 1.2]: b.call(minf(x, s * (W + 0.56)), y - 0.1, z, maxf(x, s * (W + 0.56)), y + 2.3, z + 0.9, roof.lightened(0.05))
	b.call(-0.14, F0, -D, 0.14, EAVES, D, out); b.call(-0.30, F0, D - 0.3, 0.30, EAVES, D + 0.14, tr)
	b.call(-W, F0 + CLEAR + 0.02, -D, W, F0 + STOREY - 0.002, D, out); b.call(-W - 0.4, F0 + CLEAR, D - 0.3, W + 0.4, F0 + STOREY + 0.05, D + 0.22, tr); b.call(-W - 0.8, EAVES - 0.55, -D - 0.9, W + 0.8, EAVES, D + 0.7, tr); b.call(-W, EAVES - 0.57, -D, W, EAVES - 0.55, D, out)
	for i in 31: b.call(-W + 0.2 + i * 0.98, EAVES - 0.95, D + 0.22, -W + 0.62 + i * 0.98, EAVES - 0.5, D + 0.5, tr, PAINT, 0, 0.0)   # (a row of little blocks under the eaves)
	# the roof: its front gable open to no room, a round window lit in it, slates down its slopes (its ridge along x)
	var zr := D + 1.1; var hh := RIDGE - EAVES; var sl := sqrt(zr * zr + hh * hh); var xw := W + 1.3
	for s: float in [-1.0, 1.0]:
		var n := Vector3(0, zr, s * hh).normalized(); k.quad(Vector3(-xw, EAVES - 0.1, s * zr), Vector3(xw, EAVES - 0.1, s * zr), Vector3(xw, RIDGE, 0), Vector3(-xw, RIDGE, 0), n, _c(roof, SHINGLE), Vector2(0, 0), Vector2(xw * 2, 0), Vector2(xw * 2, sl), Vector2(0, sl)); b.call(-xw, EAVES - 0.35, s * zr - 0.12, xw, EAVES - 0.05, s * zr + 0.12, tr)
		k.quad(Vector3(-xw, EAVES - 0.35, s * zr), Vector3(xw, EAVES - 0.35, s * zr), Vector3(xw, EAVES - 0.35, 0), Vector3(-xw, EAVES - 0.35, 0), Vector3.DOWN, _c(tr, PAINT)); var e := s * (W + 0.42); k.tri(Vector3(e, EAVES, -D - 0.4), Vector3(e, EAVES, D + 0.4), Vector3(e, RIDGE - 0.6, 0), Vector3(s, 0, 0), _c(out, PAINT))
		for t: float in [-1.0, 1.0]:   # (its edge boards, up from either eave to the ridge)
			k.set_xf(Transform3D(Basis(Vector3.RIGHT, t * atan2(hh, zr)), Vector3(s * xw, EAVES - 0.1, t * zr))); k.box(Vector3(-0.16, -0.32, minf(-t * (sl + 0.1), 0.0)), Vector3(0.16, 0.16, maxf(-t * (sl + 0.1), 0.0)), _c(tr, PAINT), 2, 0.04); k.set_xf(Transform3D.IDENTITY)
	b.call(-xw, RIDGE - 0.12, -0.22, xw, RIDGE + 0.22, 0.22, tr); b.call(8.2, EAVES + 3.0, -3.4, 10.4, RIDGE + 2.6, -1.4, Color("a5523a"), TILE); b.call(7.95, RIDGE + 2.3, -3.65, 10.65, RIDGE + 2.8, -1.15, tr)
	# a dormer over the front, its round window
	var dz := D - 0.2; var dy := EAVES + 0.9; b.call(-2.6, dy, dz - 5.0, 2.6, dy + 3.2, dz, out); k.quad(Vector3(-3.1, dy + 3.0, dz + 0.35), Vector3(0, dy + 5.3, dz + 0.35), Vector3(0, dy + 5.3, dz - 6.0), Vector3(-3.1, dy + 3.0, dz - 6.0), Vector3(-0.6, 0.8, 0).normalized(), _c(roof, SHINGLE), Vector2(0, 0), Vector2(0, 3.8), Vector2(6, 3.8), Vector2(6, 0))
	k.quad(Vector3(3.1, dy + 3.0, dz + 0.35), Vector3(0, dy + 5.3, dz + 0.35), Vector3(0, dy + 5.3, dz - 6.0), Vector3(3.1, dy + 3.0, dz - 6.0), Vector3(0.6, 0.8, 0).normalized(), _c(roof, SHINGLE), Vector2(0, 0), Vector2(0, 3.8), Vector2(6, 3.8), Vector2(6, 0)); k.tri(Vector3(-2.6, dy + 3.2, dz), Vector3(2.6, dy + 3.2, dz), Vector3(0, dy + 5.1, dz), Vector3.BACK, _c(out, PAINT))
	for i in 24:
		var a := TAU * i / 24.0; var a1 := TAU * (i + 1) / 24.0; var c := Vector3(0, dy + 1.9, dz + 0.02); var p0 := Vector3(cos(a), sin(a), 0); var p1 := Vector3(cos(a1), sin(a1), 0); k.tri(c, c + p0 * 1.15, c + p1 * 1.15, Vector3.BACK, _c(Color("ffd9a0"), LIT)); var f := Vector3(0, 0, 0.14); k.quad(c + p0 * 1.1 + f, c + p1 * 1.1 + f, c + p1 * 1.45 + f, c + p0 * 1.45 + f, Vector3.BACK, _c(tr, PAINT))
	b.call(-0.08, dy + 0.8, dz + 0.04, 0.08, dy + 3.0, dz + 0.16, tr, PAINT, 0, 0.0); b.call(-1.1, dy + 1.82, dz + 0.04, 1.1, dy + 1.98, dz + 0.16, tr, PAINT, 0, 0.0)
	for i in 2: b.call(1.7 + i * 0.5, 0.0, D + 2.6, 8.1 - i * 0.5, 0.27 * (i + 1), D + 4.2 - i * 0.8, Color("9c6a40"), WOOD, 0, 0.05)
	return k.mesh()

static func _jar(k: ArtKit) -> void: k.lathe(PackedVector2Array([Vector2(0.01, 0.35), Vector2(6.2, 0.30), Vector2(6.9, 0.0), Vector2(7.6, 0.25), Vector2(7.9, 1.2), Vector2(7.9, 18.6), Vector2(7.5, 20.4), Vector2(6.3, 21.9), Vector2(5.2, 22.6), Vector2(4.9, 23.4), Vector2(4.9, 25.4), Vector2(5.5, 25.7), Vector2(5.9, 26.4), Vector2(5.8, 27.2), Vector2(5.3, 27.5), Vector2(4.6, 27.3), Vector2(4.4, 26.0)]), 56)

func make(parent: Node3D) -> void:
	root = Node3D.new(); root.name = "GiantDen"; parent.add_child(root); mat = ShaderMaterial.new(); mat.shader = GiantFx.shader("den", DEN); mat.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	house = Node3D.new(); house.name = "House"; root.add_child(house); house.transform = Transform3D(Basis(Vector3.UP, TURN), HOUSE); var hm := MeshInstance3D.new(); hm.mesh = house_mesh(); hm.material_override = mat; house.add_child(hm); mat.set_shader_parameter("house_inv", house.global_transform.affine_inverse())
	var gk := RoomKit.new()
	for i in 12:
		for j in 12: var a := Vector3(-240 + i * 40, 0, -240 + j * 40); gk.quad(a, a + Vector3(40, 0, 0), a + Vector3(40, 0, 40), a + Vector3(0, 0, 40), Vector3.UP, _c(Color.WHITE, GROUND))
	var g := MeshInstance3D.new(); g.name = "Ground"; g.mesh = gk.mesh(); g.material_override = mat; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(g)
	var b := MeshInstance3D.new(); b.name = "Dark"; var sm := SphereMesh.new(); sm.radius = 230.0; sm.height = 460.0; sm.radial_segments = 32; sm.rings = 24; b.mesh = sm; var bm := ShaderMaterial.new(); bm.shader = GiantFx.shader("den_back", BACK); b.material_override = bm; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(b)
	var jm := PotionArt.glass_mat().duplicate() as ShaderMaterial; jm.set_shader_parameter("power", 0.42); jar = BottleArt._mi(root, "giant_jar", _jar, jm, "Jar"); jar.position = JAR; jar.layers = 1 << (Gfx.MAIN_ONLY - 1)
	# what he plays with in his toy room here: the castle of the big one (GiantRoom.CASTLE), at the size he is in it, all but its last block
	pile = Node3D.new(); pile.name = "Castle"; root.add_child(pile); var ck := RoomKit.new(); var n := GiantRoom.CASTLE.size()
	for i in n - 1: _block(ck, block_at(i), PAINTS[GiantRoom.CASTLE[i][2]])
	var cm := MeshInstance3D.new(); cm.mesh = ck.mesh(); cm.material_override = mat; pile.add_child(cm); var lk := RoomKit.new(); _block(lk, Vector3.ZERO, PAINTS[GiantRoom.CASTLE[n - 1][2]]); last = MeshInstance3D.new(); last.name = "Last"; last.mesh = lk.mesh(); last.material_override = mat; last.position = block_at(n - 1); pile.add_child(last)
const PAINTS := {"e63946": RED, "3d7dca": BLUE, "f4d35e": YELLOW, "5fbf8f": GREEN, "f77f00": Color("d4702c")}   # (its colours, in this house's paints)
static func block_at(i: int) -> Vector3: var c: Array = GiantRoom.CASTLE[i]; return Vector3(c[0], GiantRoom.BLOCK.y * (0.5 + float(c[1])), GiantRoom.CASTLE_Z)
static func _block(k: RoomKit, at: Vector3, c: Color) -> void:
	var h := GiantRoom.BLOCK * 0.5; k.box(at - h + Vector3(0.03, 0, 0.03), at + Vector3(h.x - 0.03, h.y - 0.36, h.z - 0.03), _c(c, GLOSS), 0, 0.22)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]: k.cyl(at + Vector3(x * 1.05, h.y - 0.36, z * 1.05), 0.66, 0.62, 0.34, _c(c, GLOSS), 14)
func frame(dt: float) -> void: clock += dt; mat.set_shader_parameter("clock", clock)
## the house's place in the world for something in its room (0 toy room, 1 bathroom, 2 kitchen, 3 living room), given in the stage's own metres
func inside(room: int, p: Vector3) -> Vector3:
	var ds := D * 2.0 / 148.0; var x := -1.0 if room % 2 == 0 else 1.0; return house.global_transform * (Vector3(x * (W * 0.5 - 0.1), F0 + STOREY * (1.0 if room < 2 else 0.0), -D + 70.0 * ds) + p * Vector3(7.2 / 70.0, CLEAR / 47.0, ds))
func free_() -> void: if is_instance_valid(root): root.queue_free()
