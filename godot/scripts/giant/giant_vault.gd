class_name GiantVault
extends RefCounted
## 거인의 약 보관소 ((다음 버전), the owner's: "욕실 벽면의 거대한 문이 열리면서 거인의 약 보관소가 드러나는데"): the hall behind the door in
## 5-2's south wall, a set for GiantSecret. Everything in it is as big as he is (a man is 1.7 m, he is 43): on the left as you come in, shelf over
## shelf of round flasks of 작아지는 약, blue (x over nought); on the right as many square bottles of 돌아오는 약, gold; a floor so polished that both
## stand on their heads in it, a night sky painted on its vault, brass lamps, and at its end his workbench with the still that
## makes them, under a blackboard on which he worked out what he did with them.
## The bottles are PotionArt's, as they are in your hand, twenty-five times as big. What light there is comes out of them: all the
## rest is drawn by one shader (HALL) that works out, for any place in the hall, how much of the blue wall and of the gold one it
## sees, what the nearest bottles throw on their own shelf, and what a polished thing mirrors of it all. So it is the same in both
## renderers, needs no lamp of the game's (one more would have every shader made anew on the web) and casts no shadow maps.
## Its own measure: x across, y up, z on from the doorway (root stands on the threshold's far edge).

const FRONT := 14.0                    # the shelves' front edges (x), and the walls behind them
const WALL := 18.6
const FOOT := 1.6; const PITCH := 5.2; const ROWS := 7; const TOP := FOOT + PITCH * ROWS   # the lowest shelf, from one to the next, how many, and the top of the last
const BAY := 11.0; const BAYS := 9; const POST := 0.6; const GAP := 2.6; const FROM := 2.0  # a stretch of shelf between two posts, how many, the post, from one bottle to the next, where the first begins
const LEN := FROM + BAY * BAYS + POST; const END := 106.0
const SPRING := 41.0; const APEX := 54.0   # where the vault begins, how high it goes
const K := 25.5                        # how many times as big as in your hand
const DEPTH := 1.55                    # how far behind the front edge the bottles stand
const LAMPS := [Vector3(0, 38.5, 24.0), Vector3(0, 38.5, 52.0), Vector3(0, 38.5, 80.0)]
const BOARD := Rect2(-10.5, 29.2, 21.0, 12.6)   # the blackboard on the end wall (x, y)
const BENCH := 22.0                    # the workbench's top

var root: Node3D; var mats: Array[ShaderMaterial] = []; var juices: Array[ShaderMaterial] = []; var clock := 0.0; var phone := false; var parts := {}

# ---------------- how it is lit ----------------
## (tags, in a corner's alpha: what it is of)
const P := 1.0 / 8.0
const PAINT := 0.0                     # (painted: the door's leaf)
const WOOD := 1.0 * P; const BRASS := 2.0 * P; const STONE := 3.0 * P; const SKY := 4.0 * P; const PAPER := 5.0 * P; const COPPER := 6.0 * P; const SLATE := 7.0 * P; const LIT := 1.0
const LIGHT := """
uniform vec3 home; uniform float lit = 1.0; uniform float clock = 0.0; uniform vec4 who = vec4(0.0, 0.0, -99.0, 1.7);   // (who: the 주인공's feet, and how tall)
const float FX = 14.0; const float Y0 = 1.6; const float PITCH = 5.2; const float YT = 38.0; const float BAY = 11.0; const float Z0 = 2.0; const float Z1 = 101.6;
const vec3 BLUE = vec3(0.150, 0.170, 1.00); const vec3 GOLD = vec3(1.00, 0.520, 0.110); const vec3 LAMP = vec3(1.0, 0.70, 0.40);
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y); }
// how much light a face takes of a wall of it at x: from the lowest shelf to the top one, as if it had no ends
float strip(vec3 p, vec3 n, float x) {
	float s = sign(x); float dx = x - p.x; dx = s * max(s * dx, 0.05); vec2 a = normalize(vec2(dx, Y0 - p.y)); vec2 b = normalize(vec2(dx, YT - p.y));
	float e = 0.5 * s * dot(n.xy, vec2(b.y - a.y, a.x - b.x)); float w = acos(clamp(dot(a, b), -1.0, 1.0)) / 3.1416;
	return max(e, 0.0) + 0.30 * abs(n.z) * w;
}
// the middle (z) of the nearest bottle's place on its shelf, and which it is
float place(float z, float off) { float b = floor((z - Z0) / BAY); float u = z - Z0 - b * BAY; float i = clamp(floor((u - 0.6) / 2.6) + off, 0.0, 3.0); return Z0 + b * BAY + 0.6 + 2.6 * (i + 0.5); }
// what the bottles on the same shelf throw on what is near them
float near(vec3 p, vec3 n, float side) {
	vec3 q = p + n * 0.06; float base = Y0 + floor((q.y - Y0) / PITCH) * PITCH; float e = 0.0;
	for (int i = -1; i < 2; i++) { vec3 d = vec3(side * (FX + 1.55), base + 1.35, place(q.z, float(i))) - p; float r2 = dot(d, d); e += max(dot(n, d) / sqrt(r2), 0.0) / (0.55 + r2 * 0.62); }
	return e;
}
// the wall of bottles itself, as something that shines sees it: at a height and a place along it, so much out of focus
vec3 shelf(float side, float y, float z, float soft) {
	vec3 c = side > 0.0 ? BLUE : GOLD; float v = mod(y - Y0, PITCH); float zc = place(z, 0.0); float d = side > 0.0 ? length(vec2(z - zc, v - 1.07)) - 1.05 : max(abs(z - zc) - 0.95, abs(v - 1.35) - 1.35);
	float on = 1.0 - smoothstep(-soft, soft, d); float neck = 1.0 - smoothstep(0.25, 0.45 + soft, max(abs(z - zc), 0.0)); on = max(on, neck * step(v, 3.0) * 0.35);
	float win = smoothstep(Y0 - 0.5 - soft, Y0 + soft, y) * (1.0 - smoothstep(YT - 0.6 - soft, YT + 0.4 + soft, y)) * smoothstep(Z0 - 3.0 - soft * 2.0, Z0 + 1.0 + soft, z) * (1.0 - smoothstep(Z1 - 1.0 - soft, Z1 + 3.0 + soft * 2.0, z));
	return c * mix(on, 0.42, smoothstep(0.8, 3.4, soft)) * win;
}
// all that comes to a place from there: the way r, how blurred
vec3 mirror(vec3 p, vec3 r, float rough) {
	vec3 o = vec3(0.012, 0.013, 0.022); float s = r.x < 0.0 ? -1.0 : 1.0; float t = (s * FX - p.x) / (abs(r.x) < 0.0005 ? s * 0.0005 : r.x);
	if (t > 0.0) { vec3 h = p + r * t; o += shelf(s, h.y, h.z, 0.10 + rough * t) * exp(-t * 0.006) * 1.15; }
	o += LAMP * pow(max(r.y, 0.0), 6.0) * 0.10; return o;
}
vec3 lamps(vec3 p, vec3 n) {
	vec3 e = vec3(0.0);
	for (int i = 0; i < 3; i++) { vec3 d = vec3(0.0, 38.5, 24.0 + 28.0 * float(i)) - p; float r2 = dot(d, d); e += LAMP * max(dot(n, d) / sqrt(r2) * 0.85 + 0.15, 0.0) * 105.0 / (40.0 + r2); }
	return e;
}
// the candle in the cage (GiantCage), and the shadows of its bars: they go out over the floor all round it, softer the further they go
uniform vec4 candle = vec4(0.0); uniform vec4 cage = vec4(0.0, 24.0, 4.6, 100.0);   // (where it burns and how brightly; the ring of bars: its middle, how wide, how many)
vec3 wick(vec3 p, vec3 n) {
	vec3 d = candle.xyz - p; float r2 = dot(d, d); float l = candle.w * max(dot(n, d) / sqrt(r2) * 0.88 + 0.12, 0.0) / (0.70 + r2 * 0.20); vec2 a = candle.xz - cage.xy; vec2 b = p.xz - cage.xy;
	if (dot(b, b) > cage.z * cage.z * 1.03) {
		vec2 g = b - a; float A = dot(g, g); float B = dot(a, g); float t = (-B + sqrt(max(B * B - A * (dot(a, a) - cage.z * cage.z), 0.0))) / A; vec2 h = a + g * t; float u = atan(h.x, h.y) / 6.28318 * cage.w; float off = abs(fract(u + 0.5) - 0.5) * 6.28318 * cage.z / cage.w;
		float s = 0.012 + 0.052 * max(1.0 - t, 0.0) / max(t, 0.05); l *= mix(smoothstep(0.036 - s, 0.036 + s, off), 0.75, smoothstep(0.09, 0.20, s)); }
	return vec3(1.0, 0.56, 0.22) * l;
}
// the lamps and the candle themselves, small and bright in what is polished
vec3 gleam(vec3 p, vec3 r, float rough) {
	vec3 o = vec3(0.0); float k = 1.6 / (rough * rough); for (int i = 0; i < 3; i++) { vec3 d = vec3(0.0, 38.5, 24.0 + 28.0 * float(i)) - p; float l2 = dot(d, d); o += LAMP * pow(max(dot(r, d) / sqrt(l2), 0.0), k) * 1500.0 / (900.0 + l2); }
	if (candle.w > 0.0) { vec3 d = candle.xyz - p; float l2 = dot(d, d); o += vec3(1.0, 0.60, 0.26) * pow(max(dot(r, d) / sqrt(l2), 0.0), k * 0.6) * candle.w * 1.6 / (0.6 + l2 * 0.10); }
	return o;
}
// the air: what it holds of the light on either side
vec3 air(vec3 p, float dist, out float a) {
	a = 1.0 - exp(-max(dist - 10.0, 0.0) * 0.0050); float s = clamp(p.x / FX, -1.0, 1.0); return mix(GOLD * 0.44 + vec3(0.02), BLUE * 0.60 + vec3(0.02), smoothstep(-1.0, 1.0, s)) * 0.46;
}
// how it shows: bright things roll off softly
vec3 film(vec3 c) { c = max(c, vec3(0.0)); c = c * (1.0 + c / 5.0) / (1.0 + c); return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c)); }
"""
const HALL := """
shader_type spatial;
render_mode unshaded, cull_back, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform sampler2D board : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D board0 : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float past = 0.0;   // (as it was when it was their workshop: its lamps lit for two, warm, the bottles no brighter than bottles; and what stood on its blackboard then, board0)
varying vec3 wp; varying vec3 wn; varying vec3 eye;
//ALBEDO
//LIGHT
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - home; wn = mat3(MODEL_MATRIX) * NORMAL; eye = CAMERA_POSITION_WORLD - home; }
void fragment() {
	float kind = floor(COLOR.a * 8.0 + 0.5); vec3 c = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2)); vec3 n = normalize(wn); vec3 v = normalize(eye - wp); vec3 p = wp; vec2 u = UV; vec3 em = vec3(0.0);
	float in_ = step(FX - 0.02, abs(p.x)) * step(p.y, YT + 0.6) * step(Z0 - 0.1, p.z) * step(p.z, Z1); float side = p.x < 0.0 ? -1.0 : 1.0; vec3 own = side > 0.0 ? BLUE : GOLD;
	vec3 e = (BLUE * strip(p, n, FX) * 1.5 + GOLD * strip(p, n, -FX) * 1.15) * (1.0 - in_ * 0.78) * smoothstep(-26.0, 12.0, p.z) + lamps(p, n) * (1.0 - in_ * 0.62);
	if (past > 0.0) { e = mix(e, (BLUE * strip(p, n, FX) * 0.10 + GOLD * strip(p, n, -FX) * 0.30) + lamps(p, n) * 1.25 + vec3(1.0, 0.72, 0.44) * (0.34 + 0.70 * max(dot(n, vec3(-0.45, 0.55, -0.70)), 0.0)), past); }
	e += in_ * own * near(p, n, side) * 2.6 * (1.0 - 0.72 * past); e += vec3(0.010, 0.011, 0.016); vec3 gl = vec3(0.0);
	if (candle.w > 0.0) { vec2 q = p.xz - cage.xy; float in_cage = (1.0 - smoothstep(cage.z * 0.93, cage.z * 0.985, length(q))) * step(p.y, 13.5); e *= 1.0 - 0.66 * in_cage; vec3 w = wick(p, n); e += w; if (kind > 2.5 && kind < 3.5) em += w * vec3(0.105, 0.085, 0.070); } float shine = 0.0; float rough = 0.3; vec3 spec = vec3(1.0);
	if (kind < 0.5) { shine = 0.05; rough = 0.45; }   // painted
	else if (kind < 1.5) {   // walnut
		vec4 g = texture(noise_tex, u * vec2(0.020, 0.20)); float f = g.r * 0.6 + texture(noise_tex, u * vec2(0.05, 0.9) + 0.3).b * 0.5; c *= 0.52 + 0.78 * f; shine = 0.045; rough = 0.50;
		if (in_ > 0.5 && n.y > 0.5) { float zc = place(p.z, 0.0); float r = length(vec2(p.z - zc, abs(p.x) - FX - 1.55)); e += own * (exp(-pow((r - 0.62) / 0.20, 2.0)) * 1.0 + exp(-r * r / 0.12) * 1.7) * 1.3; } }   // (the light a round of glass gathers under itself)
	else if (kind < 2.5 || abs(kind - 6.0) < 0.5) { bool cu = kind > 5.0; shine = 1.0; rough = cu ? 0.30 : 0.16; spec = c * 1.7; c *= cu ? 0.30 : 0.11; float d = texture(noise_tex, u * 0.31).b; rough += 0.10 * d; spec *= 0.75 + 0.45 * d; gl = gleam(p, reflect(-v, n), rough) * (cu ? 0.8 : 1.5); }   // brass, copper
	else if (kind < 3.5) {   // the floor: slabs of black marble with gold run through them, a line of brass between
		vec2 q = p.xz / 7.0 + vec2(0.0, 0.2); vec2 f = abs(fract(q) - 0.5); float px = fwidth(q.x) + fwidth(q.y); float edge = max(f.x, f.y); float line = smoothstep(0.4915 - px, 0.4925 + px * 0.2, edge) * clamp(1.4 - px * 14.0, 0.25, 1.0); float id = h1(floor(q));
		vec4 g = texture(noise_tex, p.xz * 0.021 + id * 3.0); float vein = pow(1.0 - abs(g.r * 2.0 - 1.0), 7.0) * 0.7 + pow(texture(noise_tex, p.xz * 0.06 + g.b * 0.12 + id).r, 5.0) * 0.5; c = c * (0.75 + 0.45 * id) + vec3(0.055, 0.045, 0.030) * vein; c = mix(c, vec3(0.42, 0.26, 0.09), line); shine = mix(0.10, 0.8, line); rough = 0.016 + 0.020 * g.b;
		float o = 1.0; for (int s = 0; s < 2; s++) { float sg = s == 0 ? 1.0 : -1.0; vec2 d = p.xz - who.xz; float al = d.x * sg; float ac = exp(-pow(d.y / (0.26 + 0.10 * max(al, 0.0)), 2.0)); float sh = ac * smoothstep(-0.25, 0.15, al) * exp(-max(al, 0.0) / (who.w * 1.3)); e -= (s == 0 ? GOLD : BLUE) * strip(p, n, -sg * FX) * 1.1 * sh * 0.85; }
		float t = clamp((abs(p.x) - FX + 3.2) / 3.2, 0.0, 1.0); e *= 1.0 - 0.45 * t * t; }
	else if (kind < 4.5) {   // the vault: a night sky, gold stars on it
		vec2 q = u / 2.6; vec2 i = floor(q); vec2 o = vec2(h1(i), h1(i + 7.7)) * 0.6 + 0.2; vec2 d = fract(q) - o; float sz = 0.045 + 0.075 * h1(i + 3.3) * h1(i + 1.9); float an = atan(d.y, d.x); float star = 1.0 - smoothstep(sz * 0.55, sz * 1.05 + fwidth(q.x) * 1.5, length(d) * (1.0 + 0.55 * cos(an * 5.0 + 6.0 * h1(i + 5.0))));
		star *= step(0.30, h1(i + 9.1)); c *= 0.75 + 0.5 * texture(noise_tex, u * 0.02).b; c = mix(c, vec3(0.95, 0.62, 0.22), star); shine = 0.02 + star * 0.35; rough = 0.3; }
	else if (kind < 5.5) { c = texture(board, u + vec2(side > 0.0 ? 0.0 : 0.5, 0.0)).rgb; rough = 0.4; }   // paper: his labels
	else if (kind < 7.5) { c = past > 0.5 ? texture(board0, u / vec2(1.0, 0.6)).rgb : texture(board, u).rgb; float l = max(c.r, max(c.g, c.b)); c *= mix(0.55, 2.3, smoothstep(0.05, 0.45, l)); e = e * 0.55 + vec3(0.62, 0.58, 0.55); shine = 0.02; rough = 0.45; }   // the blackboard (dark, the chalk on it white)
	else { em = c * 2.2 * (0.55 + 0.45 * clamp(dot(n, v), 0.0, 1.0)); c = vec3(0.0); }   // what gives light
	vec3 r = reflect(-v, n); float fr = shine + (1.0 - shine) * pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 5.0) * (kind < 3.5 ? 0.85 : 0.25);
	vec3 o = c * e * (1.0 - fr * 0.5) + (mirror(p, r, rough) * (1.0 - in_ * 0.55) + gl) * spec * fr + em; float a; vec3 f = air(p, length(eye - p), a); if (kind > 6.5 && kind < 7.5) a *= 0.35; f = mix(f, vec3(0.095, 0.062, 0.036), past); o = mix(o, f, a);
	ALBEDO = show(film(o * lit));
}
"""
## the light round each bottle, seen from anywhere: soft, over what is behind it
const HALO := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 tint; uniform float lit = 1.0; uniform float clock = 0.0; varying float al;
//ALBEDO
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[0].xyz); MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(c, 1.0)); VERTEX = vec3(VERTEX.xy * s, 0.0);
	float z = -(MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).z; al = smoothstep(2.0, 14.0, z) * (0.86 + 0.14 * sin(clock * (0.7 + INSTANCE_CUSTOM.y) + INSTANCE_CUSTOM.y * 40.0));
}
void fragment() {
	float r = length(UV * 2.0 - 1.0); float k = pow(max(1.0 - r, 0.0), 2.4); ALBEDO = show(tint * k * al * lit);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO *= 0.42;   // (added to the finished picture there: a whole wall of them, one before the other, went from gold to a pale yellow)
#endif
}
"""
## dust in the air: each its own slow way, lit by the side it is nearer to
const MOTE := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 home; uniform float lit = 1.0; uniform float clock = 0.0; varying vec3 col;
//ALBEDO
void vertex() {
	vec4 q = INSTANCE_CUSTOM; vec3 c = MODEL_MATRIX[3].xyz + vec3(sin(clock * 0.21 + q.x * 40.0) * 1.6, mod(clock * (0.10 + 0.30 * q.y) + q.z * 30.0, 30.0) - 15.0, cos(clock * 0.17 + q.y * 50.0) * 1.8);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(c, 1.0)); float z = -(MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).z; float s = mix(0.035, 0.10, q.w); s = max(s, z * 0.0011); VERTEX = vec3(VERTEX.xy * s, 0.0);
	col = mix(vec3(1.0, 0.72, 0.30), vec3(0.45, 0.50, 1.0), smoothstep(-9.0, 9.0, c.x - home.x)) * smoothstep(0.4, 3.0, z) * (1.0 - smoothstep(45.0, 80.0, z)) * (0.35 + 0.65 * pow(0.5 + 0.5 * sin(clock * (0.6 + q.x) + q.z * 60.0), 2.0));
}
void fragment() { float r = length(UV * 2.0 - 1.0); ALBEDO = show(col * pow(max(1.0 - r, 0.0), 1.6) * lit); }
"""
static var _sh := {}
static func shader(n: String, code: String) -> Shader:
	if not _sh.has(n): var s := Shader.new(); s.code = code.replace("//ALBEDO", Gfx.ALBEDO_GLSL + PotionArt.SHOW).replace("//LIGHT", LIGHT); _sh[n] = s
	return _sh[n]
func _mat(n: String, code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = shader(n, code); m.set_shader_parameter("home", root.global_position); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); mats.push_back(m); return m

# ---------------- what is in it ----------------
static func _c(c: Color, k: float) -> Color: return Color(c.r, c.g, c.b, k)
const WALNUT := Color("5a3a26"); const DARK := Color("3a2417"); const GILT := Color("d9a441"); const CU := Color("c8703c"); const NIGHT := Color("1d2a52"); const MARBLE := Color("17181d")
## a stretch of the left-hand shelves, its post at its near end: z from 0 to BAY (the right-hand ones: turned about)
static func bay() -> ArrayMesh:
	var k := RoomKit.new(); var w := _c(WALNUT, WOOD); var d := _c(DARK, WOOD); var b := _c(GILT, BRASS); var F := -FRONT; var B := -WALL
	k.quad(Vector3(B, 0, 0), Vector3(B, 0, BAY), Vector3(B, TOP + 0.6, BAY), Vector3(B, TOP + 0.6, 0), Vector3.RIGHT, d, Vector2(0, 0), Vector2(0, BAY), Vector2(TOP, BAY), Vector2(TOP, 0))
	k.box(Vector3(B, 0.0, 0.0), Vector3(F + 0.5, FOOT - 0.35, BAY), w, 2, 0.08, Vector2(3, 1), 2 | 8 | 16 | 32); k.box(Vector3(F + 0.5, 0.0, 0.0), Vector3(F + 0.62, 0.5, BAY), d, 2, 0.0, Vector2.ZERO, 2 | 8 | 16 | 32)
	for r in ROWS + 1:
		var y := FOOT + PITCH * r; var o := Vector2(r * 2.7, r * 5.1); k.box(Vector3(B, y - 0.36, POST), Vector3(F, y, BAY), w, 2, 0.05, o, 2 | 16 | 32)
		k.box(Vector3(F, y - 0.30, POST), Vector3(F + 0.07, y - 0.06, BAY), b, 2, 0.0, o, 2 | 16 | 32)
		if r < ROWS: k.tube(PackedVector3Array([Vector3(F - 0.22, y + 0.72, POST), Vector3(F - 0.22, y + 0.72, BAY)]), 0.055, b, 6)   # (a rail: nothing rolls off)
		if r < ROWS and r % 2 == 0:
			var z := POST + (BAY - POST) * 0.5; k.box(Vector3(F + 0.02, y - 0.98, z - 1.72), Vector3(F + 0.11, y - 0.08, z + 1.72), b, 2, 0.03, Vector2.ZERO, 2); var x := F + 0.125   # (his label, in a frame of brass: which one, the picture says)
			k.quad(Vector3(x, y - 0.90, z + 1.60), Vector3(x, y - 0.90, z - 1.60), Vector3(x, y - 0.16, z - 1.60), Vector3(x, y - 0.16, z + 1.60), Vector3.RIGHT, _c(Color.WHITE, PAPER), Vector2(0.0, 0.80), Vector2(0.5, 0.80), Vector2(0.5, 0.61), Vector2(0.0, 0.61))
	_post(k)
	# the cornice over them, a line of brass in it
	k.box(Vector3(B, TOP, 0.0), Vector3(F + 0.45, TOP + 0.9, BAY), w, 2, 0.08, Vector2(9, 2), 2 | 16 | 32); k.box(Vector3(B, TOP + 0.9, 0.0), Vector3(F + 0.95, TOP + 1.5, BAY), w, 2, 0.10, Vector2(4, 7), 2 | 16 | 32); k.box(Vector3(F + 0.45, TOP + 0.38, 0.0), Vector3(F + 0.52, TOP + 0.56, BAY), b, 2, 0.0, Vector2.ZERO, 2 | 16 | 32)
	return k.mesh()

## the post at its near end; the two that stand at the ends of all the shelves
static func _post(k: RoomKit) -> void:
	var w := _c(WALNUT, WOOD); var d := _c(DARK, WOOD); var F := -FRONT; k.box(Vector3(-WALL, 0.0, 0.0), Vector3(F + 0.12, TOP + 0.6, POST), w, 1, 0.07, Vector2(1, 0), 2 | 8); k.box(Vector3(F + 0.12, 0.0, -0.10), Vector3(F + 0.34, 2.2, POST + 0.10), w, 1, 0.05, Vector2(5, 0), 2 | 8)
	k.box(Vector3(F + 0.12, 2.2, 0.08), Vector3(F + 0.20, TOP - 0.4, POST - 0.08), d, 1, 0.03, Vector2(7, 0), 2); k.lathe(Vector3(F + 0.20, TOP - 0.7, POST * 0.5), PackedVector2Array([Vector2(0.12, 0), Vector2(0.34, 0.14), Vector2(0.22, 0.36), Vector2(0.44, 0.62), Vector2(0.44, 0.80), Vector2(0.1, 0.82)]), _c(GILT, BRASS), 12)
static func posts() -> ArrayMesh:
	var k := RoomKit.new()
	for q: Array in [[0.0, FROM + BAY * BAYS], [PI, FROM + POST]]: k.set_xf(Transform3D(Basis(Vector3.UP, q[0]), Vector3(0, 0, q[1]))); _post(k); k.box(Vector3(-WALL, TOP, 0.0), Vector3(-FRONT + 0.45, TOP + 0.9, POST), _c(WALNUT, WOOD), 2, 0.08, Vector2(9, 2), 2); k.box(Vector3(-WALL, TOP + 0.9, 0.0), Vector3(-FRONT + 0.95, TOP + 1.5, POST), _c(WALNUT, WOOD), 2, 0.10, Vector2(4, 7), 2)
	k.set_xf(Transform3D.IDENTITY)
	for s: float in [-1.0, 1.0]:   # (the walls before the first and past the last)
		for q: Array in [[0.0, FROM + 0.1], [LEN - 0.1, END]]: k.quad(Vector3(s * WALL, 0, q[0]), Vector3(s * WALL, 0, q[1]), Vector3(s * WALL, TOP, q[1]), Vector3(s * WALL, TOP, q[0]), Vector3(-s, 0, 0), _c(DARK, WOOD), Vector2(0, q[0]), Vector2(0, q[1]), Vector2(TOP, q[1]), Vector2(TOP, q[0]))
	return k.mesh()

## where he worked: a bench under the blackboard; on blue's side of it the copper still, its flame, the coil the vapour cools in and the
## flask it runs into; on gold's a press of brass, honey in its bowl; a balance between them, books, tubes of every shade between the
## two. Glass: what of it is glass (another mesh). And two ladders on rails along the shelves
const STILL := Vector3(12.0, BENCH, 97.6); const PRESS := Vector3(-11.6, BENCH, 98.0); const ON := 0.66   # (as drawn; all that stands on the bench is drawn this much smaller, about its middle)
static func bench(glass: bool) -> ArrayMesh:
	var k := RoomKit.new(); var w := _c(WALNUT, WOOD); var d := _c(DARK, WOOD); var b := _c(GILT, BRASS); var cu := _c(CU, COPPER); var bl := _c(Color("5a62ff"), LIT); var go := _c(Color("ffab2c"), LIT); var v := func(a: Array) -> PackedVector2Array:
		var o := PackedVector2Array()
		for q: Array in a: o.push_back(Vector2(q[0], q[1]))
		return o
	var coil := PackedVector3Array(); var cc := STILL + Vector3(-5.6, 0, 0)
	for i in 73: var a := TAU * i / 12.0; coil.push_back(cc + Vector3(cos(a) * 1.05, 7.4 - i / 72.0 * 5.2, sin(a) * 1.05))
	var set_ := Transform3D(Basis.from_scale(Vector3.ONE * ON), Vector3(0, BENCH, 97.0) * (1.0 - ON))
	if glass:
		k.set_xf(set_); var g := Color(1, 1, 1, 1); k.lathe(cc, _round([[0.5, 1.5], [1.35, 1.58], [1.62, 1.95], [1.63, 4.6], [1.62, 7.5], [1.35, 8.0], [0.6, 8.2]]), g, 40); k.tube(coil, 0.17, g, 8)
		for i in 6: k.lathe(Vector3(-2.9 + i * 0.95, BENCH + 0.6, 93.0), v.call([[0.01, 0.0], [0.22, 0.08], [0.30, 0.34], [0.30, 2.9], [0.36, 3.0]]), g, 12)
		k.lathe(PRESS + Vector3(4.0, 0.0, -2.6), v.call([[0.01, 0.1], [1.25, 0.1], [1.3, 0.4], [0.18, 2.3], [0.18, 2.6], [1.3, 4.5], [1.25, 4.8], [0.01, 4.8]]), g, 20)
		return k.mesh()
	k.box(Vector3(-13.0, BENCH - 1.3, 90.0), Vector3(13.0, BENCH, 104.6), w, 1, 0.16); k.box(Vector3(-12.2, BENCH - 5.2, 91.0), Vector3(12.2, BENCH - 1.3, 104.0), d, 1, 0.08, Vector2(3, 0), 4)
	for i in 3:   # (drawers, their rings)
		var x := -12.0 + i * 8.1; k.box(Vector3(x + 0.2, BENCH - 4.8, 90.8), Vector3(x + 7.7, BENCH - 1.8, 91.1), w, 1, 0.10, Vector2(i * 3.0, 1), 32); k.ball(Vector3(x + 3.95, BENCH - 3.2, 90.6), Vector3(0.34, 0.34, 0.30), b, 12, 8); k.tube(_ring(Vector3(x + 3.95, BENCH - 3.9, 90.45), 0.62), 0.08, b, 6)
	for x: float in [-12.0, 10.6]:
		for z: float in [91.4, 102.4]: k.lathe(Vector3(x + 0.7, 0, z + 0.7), v.call([[0.55, 0.0], [0.62, 0.8], [0.42, 1.4], [0.72, 2.6], [0.80, 7.0], [0.50, 8.4], [0.72, 9.0], [0.78, BENCH - 5.0]]), w, 16)
	k.box(Vector3(-11.4, 5.0, 92.0), Vector3(11.4, 5.8, 103.6), w, 1, 0.12, Vector2(0, 4)); for q: Array in [[-9.5, 2.6, "7a2f2a"], [-6.4, 3.4, "2f4a6b"], [-3.0, 2.2, "4a5a34"], [3.4, 3.0, "6b4a2a"], [6.8, 2.4, "553a5c"]]: k.box(Vector3(q[0], 5.8, 94.0), Vector3(float(q[0]) + 2.6, 5.8 + float(q[1]), 101.0), _c(Color(q[2]), WOOD), 1, 0.12)
	# the still: a flame under a round pot of copper, its helmet, the long neck over to the coil
	k.set_xf(set_); k.lathe(STILL, _round([[1.5, 0.0], [1.6, 0.16], [0.62, 0.42], [0.42, 0.8], [0.52, 1.02], [0.8, 1.15], [0.7, 1.35]], 3), b, 28); k.lathe(STILL + Vector3(0, 1.3, 0), _round([[0.42, 0.0], [0.60, 0.30], [0.42, 0.85], [0.16, 1.35], [0.01, 1.8]]), _c(Color("7f9dff"), LIT), 24)
	for i in 3: var a := TAU * i / 3.0 + 0.5; k.tube(PackedVector3Array([STILL + Vector3(cos(a) * 2.7, 0, sin(a) * 2.7), STILL + Vector3(cos(a) * 2.1, 2.9, sin(a) * 2.1)]), 0.16, b, 8)
	k.tube(_ring(STILL + Vector3(0, 2.9, 0), 2.2, false), 0.16, b, 8); k.lathe(STILL, _round([[0.01, 2.6], [1.5, 2.75], [2.7, 3.5], [3.05, 4.6], [2.9, 5.6], [2.1, 6.6], [1.25, 7.1], [1.0, 7.6], [1.0, 8.0]]), cu, 40); k.lathe(STILL, v.call([[1.12, 7.72], [1.24, 7.84], [1.12, 7.96]]), b, 24); k.lathe(STILL, _round([[1.0, 8.0], [1.7, 8.5], [1.95, 9.3], [1.6, 10.2], [0.7, 10.9], [0.55, 11.4]]), cu, 36)
	var neck := PackedVector3Array(); var nr := PackedFloat32Array()
	for i in 21: var t := i / 20.0; neck.push_back(STILL + Vector3(0, 11.2, 0).bezier_interpolate(Vector3(0.0, 13.6, 0), Vector3(-3.6, 13.4, 0), Vector3(-4.55, 7.4, 0.0), t)); nr.push_back(lerpf(0.55, 0.20, t))
	k.tube(neck, nr, cu, 14); k.tube(coil, 0.115, bl, 6); k.tube(PackedVector3Array([coil[72], cc + Vector3(1.0, 1.9, -0.5), cc + Vector3(-0.2, 2.6, -2.2), cc + Vector3(-0.4, 2.7, -2.6)]), 0.13, cu, 8); k.lathe(cc, _round([[1.75, 0.0], [1.8, 0.2], [1.05, 0.5], [0.85, 0.9], [1.1, 1.25], [1.7, 1.45], [1.7, 1.75]], 3), b, 32)
	k.tube(PackedVector3Array([cc + Vector3(-0.4, 2.62, -2.62), cc + Vector3(-0.4, 1.2, -2.62)]), 0.045, bl, 6)
	# the press: two pillars, a screw between them with its bar, the bowl and what runs out of it
	k.box(PRESS + Vector3(-3.2, 0, -2.2), PRESS + Vector3(3.2, 0.7, 2.2), w, 0, 0.14); for s: float in [-1.0, 1.0]: k.lathe(PRESS + Vector3(s * 2.5, 0.7, 0), _round([[0.62, 0.0], [0.60, 0.22], [0.36, 0.55], [0.32, 1.2], [0.32, 6.4], [0.36, 7.1], [0.56, 7.4], [0.56, 7.7]], 3), b, 20)
	k.box(PRESS + Vector3(-3.2, 7.4, -0.8), PRESS + Vector3(3.2, 8.7, 0.8), b, 0, 0.32); k.lathe(PRESS, v.call([[0.42, 4.6], [0.46, 4.7], [0.42, 4.8], [0.46, 5.0], [0.42, 5.2], [0.46, 5.4], [0.42, 5.6], [0.46, 5.8], [0.42, 6.0], [0.46, 6.2], [0.42, 6.4], [0.46, 6.6], [0.42, 10.4], [0.7, 10.6], [0.7, 11.2], [0.01, 11.4]]), b, 16); k.tube(PackedVector3Array([PRESS + Vector3(-3.0, 10.9, 0.5), PRESS + Vector3(3.0, 10.9, -0.5)]), 0.22, b, 16); for s: float in [-1.0, 1.0]: k.ball(PRESS + Vector3(s * 3.0, 10.9, -s * 0.5), Vector3.ONE * 0.44, b, 20, 14)
	k.lathe(PRESS, v.call([[1.75, 4.0], [1.8, 4.2], [1.75, 4.6], [0.4, 4.7]]), b, 22); k.lathe(PRESS, _round([[1.2, 0.7], [1.75, 0.95], [2.0, 1.6], [2.05, 2.6], [2.04, 3.55], [2.17, 3.78], [1.95, 3.8]]), cu, 40); k.disc(PRESS + Vector3(0, 3.6, 0), 1.96, go, 24); k.tube(PackedVector3Array([PRESS + Vector3(0.0, 1.5, -2.0), PRESS + Vector3(0.0, 1.5, -3.0), PRESS + Vector3(0.0, 1.2, -3.3)]), 0.26, cu, 20)
	k.box(PRESS + Vector3(-0.9, -0.02, -4.2), PRESS + Vector3(0.9, 0.05, -2.6), go, 0, 0.0)
	# the balance, the rack of tubes, his book lying open, the hourglass's ends
	var ba := Vector3(-0.6, BENCH, 99.5); k.lathe(ba, v.call([[1.5, 0.0], [1.55, 0.25], [0.5, 0.55], [0.26, 1.2], [0.22, 6.2], [0.4, 6.5], [0.01, 7.1]]), b, 18); k.tube(PackedVector3Array([ba + Vector3(-3.3, 6.0, 0), ba + Vector3(0, 6.5, 0), ba + Vector3(3.3, 6.9, 0)]), 0.13, b, 8)
	for q: Array in [[-3.3, 6.0], [3.3, 6.9]]:
		for i in 3: var a := TAU * i / 3.0; k.tube(PackedVector3Array([ba + Vector3(q[0], q[1], 0), ba + Vector3(float(q[0]) + cos(a) * 1.2, float(q[1]) - 3.2, sin(a) * 1.2)]), 0.03, b, 4)
		k.lathe(ba + Vector3(q[0], float(q[1]) - 3.55, 0), v.call([[0.01, 0.0], [0.8, 0.08], [1.25, 0.38], [1.22, 0.42], [0.01, 0.14]]), b, 20)
	k.box(Vector3(-3.4, BENCH, 92.6), Vector3(2.4, BENCH + 0.4, 93.4), w, 0, 0.08); k.box(Vector3(-3.4, BENCH + 2.2, 92.7), Vector3(2.4, BENCH + 2.4, 93.3), w, 0, 0.05); for x: float in [-3.4, 2.1]: k.box(Vector3(x, BENCH + 0.4, 92.7), Vector3(x + 0.3, BENCH + 2.4, 93.3), w, 1, 0.05)
	for i in 6: k.cyl(Vector3(-2.9 + i * 0.95, BENCH + 0.7, 93.0), 0.20, 0.24, 1.5 + 0.35 * sin(i * 2.3), _c(Color("5a62ff").lerp(Color("ff9c1c"), 1.0 - i / 5.0) if i != 2 and i != 3 else Color("e8d8ff").lerp(Color("ffe2b0"), 1.0 - (i - 2)), LIT), 10)
	for s: float in [-1.0, 1.0]: k.quad(Vector3(4.2 + s * 1.5 - 1.5, BENCH + 0.34, 91.0), Vector3(4.2 + s * 1.5 + 1.5, BENCH + 0.34, 91.0), Vector3(4.2 + s * 1.5 + 1.5, BENCH + 0.34, 95.0), Vector3(4.2 + s * 1.5 - 1.5, BENCH + 0.34, 95.0), Vector3.UP, _c(Color("d9cdb0"), WOOD), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
	k.box(Vector3(1.1, BENCH, 90.9), Vector3(7.3, BENCH + 0.33, 95.1), _c(Color("4a2320"), WOOD), 0, 0.06); for y: float in [0.0, 4.9]: k.cyl(PRESS + Vector3(4.0, y, -2.6), 1.55, 1.55, 0.24, b, 20, true, true)
	k.set_xf(Transform3D.IDENTITY)
	# the ladders: a rail of brass along either side, high up, and one leaning on it
	for s: float in [-1.0, 1.0]:
		var x := s * (FRONT - 0.75); k.tube(PackedVector3Array([Vector3(x, TOP - 1.0, FROM), Vector3(x, TOP - 1.0, LEN)]), 0.14, b, 8)
		for i in BAYS + 1: var z := FROM + BAY * i + POST * 0.5; k.tube(PackedVector3Array([Vector3(s * (FRONT - 0.1), TOP - 1.0, z), Vector3(x, TOP - 1.0, z)]), 0.10, b, 6)
		var z0 := 47.0 if s > 0.0 else 69.5; var ft := Vector3(s * 8.6, 0.0, z0); var hd := Vector3(s * (FRONT - 1.1), TOP + 1.4, z0); var u := (hd - ft).normalized(); var n := Vector3(-u.y * s, u.x * s, 0) * -1.0
		for zz: float in [-1.7, 1.7]: k.set_xf(Transform3D(Basis(n, u, n.cross(u)), ft + Vector3(0, 0, zz))); k.box(Vector3(-0.42, 0.2, -0.22), Vector3(0.42, (hd - ft).length(), 0.22), w, 1, 0.08); k.set_xf(Transform3D.IDENTITY); k.cyl(ft + Vector3(-0.0, 0.0, zz), 0.42, 0.42, 0.5, b, 12); k.tube(PackedVector3Array([hd - u * 2.2 + Vector3(0, 0, zz), Vector3(x, TOP - 0.86, z0 + zz)]), 0.14, b, 6)
		for i in 15: var c := ft + u * (2.3 + i * 2.45); k.box(c + Vector3(-0.34, -0.12, -1.6), c + Vector3(0.34, 0.12, 1.6), w, 2, 0.05)
	return k.mesh()
static func _round(a: Array, n := 4) -> PackedVector2Array:   # (a line through these, rounded)
	var o := PackedVector2Array()
	for i in a.size() - 1:
		var p1 := Vector2(a[i][0], a[i][1]); var p2 := Vector2(a[i + 1][0], a[i + 1][1]); var p0 := Vector2(a[i - 1][0], a[i - 1][1]) if i > 0 else p1; var p3 := Vector2(a[i + 2][0], a[i + 2][1]) if i + 2 < a.size() else p2
		for j in n: var q := p1.cubic_interpolate(p2, p0, p3, float(j) / n); o.push_back(Vector2(maxf(q.x, 0.01), q.y))
	o.push_back(Vector2(a[-1][0], a[-1][1])); return o
static func _ring(c: Vector3, r: float, up := true) -> PackedVector3Array:   # (a ring: standing in x and y, or lying)
	var o := PackedVector3Array()
	for i in 17: var a := TAU * i / 16.0; o.push_back(c + (Vector3(cos(a) * r, sin(a) * r, 0) if up else Vector3(cos(a) * r, 0, sin(a) * r)))
	return o

## the floor, the vault with its ribs, the wall the door is in, the wall at the end with the blackboard, the lamps
static func shell() -> ArrayMesh:
	var k := RoomKit.new(); var w := _c(WALNUT, WOOD); var d := _c(DARK, WOOD); var b := _c(GILT, BRASS); var W := WALL; var st := _c(MARBLE, STONE); var sk := _c(NIGHT, SKY)
	for i in 16:
		var z := -0.05 + i * 7.0; k.quad(Vector3(-W, 0, z), Vector3(W, 0, z), Vector3(W, 0, z + 7.0), Vector3(-W, 0, z + 7.0), Vector3.UP, st)
	var arc := PackedVector3Array(); var nn := 28; var l := 0.0; var us := PackedFloat32Array()
	for i in nn + 1:
		var a := PI * i / nn; arc.push_back(Vector3(-cos(a) * W, SPRING + sin(a) * (APEX - SPRING), 0)); if i > 0: l += arc[i].distance_to(arc[i - 1])
		us.push_back(l)
	for i in nn:
		var m := (arc[i] + arc[i + 1]) * 0.5; var n := Vector3(-m.x / (W * W), -(m.y - SPRING) / pow(APEX - SPRING, 2.0), 0).normalized(); var z := Vector3(0, 0, END)
		k.quad(arc[i], arc[i + 1], arc[i + 1] + z, arc[i] + z, n, sk, Vector2(us[i], 0), Vector2(us[i + 1], 0), Vector2(us[i + 1], END), Vector2(us[i], END))
	for s: float in [-1.0, 1.0]: k.quad(Vector3(s * W, TOP, 0), Vector3(s * W, TOP, END), Vector3(s * W, SPRING, END), Vector3(s * W, SPRING, 0), Vector3(-s, 0, 0), d, Vector2(0, 0), Vector2(0, END), Vector2(4, END), Vector2(4, 0))
	for j in BAYS + 1:   # (a rib over each post, gilt at its edge)
		var z := FROM + BAY * j; var path := PackedVector3Array()
		for i in nn + 1: path.push_back(arc[i] + Vector3(0, 0, z + 0.3))
		k.sweep(path, PackedVector2Array([Vector2(-0.45, 0.0), Vector2(-0.45, -0.7), Vector2(0.45, -0.7), Vector2(0.45, 0.0)]), w, Vector3.BACK)
		k.sweep(path, PackedVector2Array([Vector2(-0.14, -0.70), Vector2(-0.14, -0.80), Vector2(0.14, -0.80), Vector2(0.14, -0.70)]), b, Vector3.BACK)
	# the wall with the door in it, as seen from in here: panelled, a frame round the doorway
	for q: Array in [[-W, -9.0, 0.0, SPRING], [9.0, W, 0.0, SPRING], [-9.0, 9.0, 32.0, SPRING]]: k.quad(Vector3(q[0], q[2], 0), Vector3(q[1], q[2], 0), Vector3(q[1], q[3], 0), Vector3(q[0], q[3], 0), Vector3.BACK, d, Vector2(q[0], q[2]), Vector2(q[1], q[2]), Vector2(q[1], q[3]), Vector2(q[0], q[3]))
	_moon(k, 0.0, Vector3.BACK, d); _moon(k, END, Vector3.FORWARD, d)
	for q: Array in [[-10.4, -9.0, 0.0, 33.4], [9.0, 10.4, 0.0, 33.4], [-9.0, 9.0, 32.0, 33.4]]: k.box(Vector3(q[0], q[2], 0.0), Vector3(q[1], q[3], 0.35), w, 1, 0.12, Vector2(q[0], 0), 32)
	# the end wall: panels, the blackboard in its frame, a rail with chalk on it
	k.quad(Vector3(-W, 0, END), Vector3(W, 0, END), Vector3(W, SPRING, END), Vector3(-W, SPRING, END), Vector3.FORWARD, d, Vector2(-W, 0), Vector2(W, 0), Vector2(W, SPRING), Vector2(-W, SPRING)); var R := BOARD; var z := END - 0.6
	k.quad(Vector3(R.end.x, R.position.y, z), Vector3(R.position.x, R.position.y, z), Vector3(R.position.x, R.end.y, z), Vector3(R.end.x, R.end.y, z), Vector3.FORWARD, _c(Color.WHITE, SLATE), Vector2(0, 0.6), Vector2(1, 0.6), Vector2(1, 0), Vector2(0, 0))
	for q: Array in [[R.position.x - 0.9, R.position.y - 0.9, R.end.x + 0.9, R.position.y], [R.position.x - 0.9, R.end.y, R.end.x + 0.9, R.end.y + 0.9], [R.position.x - 0.9, R.position.y, R.position.x, R.end.y], [R.end.x, R.position.y, R.end.x + 0.9, R.end.y]]: k.box(Vector3(q[0], q[1], z - 0.35), Vector3(q[2], q[3], END), w, 0, 0.10, Vector2(q[0], q[1]), 16)
	k.box(Vector3(R.position.x, R.position.y - 0.9, z - 1.1), Vector3(R.end.x, R.position.y - 0.62, z - 0.3), w, 0, 0.06); for i in 3: k.box(Vector3(-4.0 + i * 1.7, R.position.y - 0.62, z - 0.85), Vector3(-3.0 + i * 1.7, R.position.y - 0.42, z - 0.65), _c([Color("6d77e8"), Color("e8e6dd"), Color("e6b04a")][i], WOOD), 0, 0.06)
	return k.mesh()
## the door's leaf shut, as it is seen from in here: BathArt.door's own four panels on this side too, its lever. (Only where he locks her
## in is it looked at: everywhere else the leaf is open, and the bathroom's own is what is seen)
static func leaf() -> ArrayMesh:
	var k := RoomKit.new(); var c := _c(BathArt.TRIM_C, PAINT); var b := _c(GILT, BRASS); var h := 32.0; var f := -0.35
	k.quad(Vector3(-9.0, 0.0, f), Vector3(9.0, 0.0, f), Vector3(9.0, h, f), Vector3(-9.0, h, f), Vector3.BACK, _c(BathArt.TRIM_C.darkened(0.10), PAINT))
	for q: Array in [[-8.9, -6.9, 0.15, h - 0.1], [6.9, 8.9, 0.15, h - 0.1], [-6.9, 6.9, h - 2.1, h - 0.1], [-6.9, 6.9, 14.6, 16.6], [-6.9, 6.9, 0.15, 3.4], [-1.0, 1.0, 3.4, 14.6], [-1.0, 1.0, 16.6, h - 2.1]]: k.box(Vector3(q[0], q[2], f), Vector3(q[1], q[3], f + 0.16), c, 0, 0.07)
	for q: Array in [[-6.9, -1.0, 3.4, 14.6], [1.0, 6.9, 3.4, 14.6], [-6.9, -1.0, 16.6, h - 2.1], [1.0, 6.9, 16.6, h - 2.1]]: k.box(Vector3(q[0] + 0.9, q[2] + 0.9, f), Vector3(q[1] - 0.9, q[3] - 0.9, f + 0.10), c, 0, 0.09)
	k.box(Vector3(7.6, 14.2, f + 0.16), Vector3(8.3, 18.4, f + 0.28), b, 0, 0.06); k.box(Vector3(5.6, 15.25, f + 0.75), Vector3(8.1, 15.62, f + 1.05), b, 0, 0.10); k.box(Vector3(7.75, 15.2, f + 0.2), Vector3(8.12, 15.66, f + 0.9), b, 0, 0.05)
	return k.mesh()
## (a part of their own: they hang where the heads of those as big as he is are, in the film of what once was)
static func lights() -> ArrayMesh:
	var k := RoomKit.new(); var b := _c(GILT, BRASS)
	for at: Vector3 in LAMPS:
		k.cyl(at + Vector3(0, 1.7, 0), 0.07, 0.07, APEX - at.y - 1.7, b, 8); k.lathe(at, PackedVector2Array([Vector2(0.05, 3.0), Vector2(0.35, 2.5), Vector2(0.5, 1.9), Vector2(1.25, 1.35), Vector2(1.30, 1.15)]), b, 20); k.lathe(at, PackedVector2Array([Vector2(1.30, 1.15), Vector2(1.34, 1.02), Vector2(1.30, 0.90)]), b, 20)
		k.ball(at + Vector3(0, 0.1, 0), Vector3(1.22, 1.22, 1.22), _c(Color("ffdca8"), LIT), 20, 12)
	return k.mesh()
static func _moon(k: RoomKit, z: float, n: Vector3, c: Color) -> void:   # (the half round of wall under the vault)
	var o := Vector3(0, SPRING, z)
	for i in 20:
		var a := PI * i / 20; var b := PI * (i + 1) / 20; var p := o + Vector3(-cos(a) * WALL, sin(a) * (APEX - SPRING), 0); var q := o + Vector3(-cos(b) * WALL, sin(b) * (APEX - SPRING), 0); k.tri(o, p, q, n, c, Vector2(0, 0), Vector2(p.x, p.y - SPRING), Vector2(q.x, q.y - SPRING))

func make(parent: Node3D, at: Vector3, phone_ := false) -> void:
	phone = phone_; root = Node3D.new(); root.name = "GiantVault"; parent.add_child(root); root.global_position = at; var m := _mat("hall", HALL); m.set_shader_parameter("board", load("res://art/potion/vault.webp"))
	_put("Shell", shell(), m); _put("Lamps", lights(), m); _put("Leaf", leaf(), m).visible = false; var bm := MultiMesh.new(); bm.transform_format = MultiMesh.TRANSFORM_3D; bm.mesh = bay(); bm.instance_count = BAYS * 2
	for i in BAYS:
		var z := FROM + BAY * i; bm.set_instance_transform(i, Transform3D(Basis(), Vector3(0, 0, z))); bm.set_instance_transform(BAYS + i, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, z + BAY + POST)))
	_many("Bays", bm, m); _put("Posts", posts(), m); _put("Bench", bench(false), m); _put("BenchGlass", bench(true), PotionArt.glass_mat()).layers = 1 << (Gfx.MAIN_ONLY - 1); _bottles(true); _bottles(false); _row(); _motes()
func _put(nm: String, mesh: Mesh, m: Material) -> MeshInstance3D: var mi := MeshInstance3D.new(); mi.name = nm; mi.mesh = mesh; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(mi); parts[nm] = mi; return mi
func _many(nm: String, mm: MultiMesh, m: Material, clear := false) -> MultiMeshInstance3D:
	var mi := MultiMeshInstance3D.new(); mi.name = nm; mi.multimesh = mm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; if clear: mi.layers = 1 << (Gfx.MAIN_ONLY - 1)
	mi.custom_aabb = AABB(Vector3(-20, 0, -2), Vector3(40, 56, 112)); root.add_child(mi); parts[nm] = mi; return mi

## where each bottle stands: [place, how it is turned, how big, how full, its own number], the nearest to the door first
static func stands(blue: bool) -> Array:
	var o := []; var r := RandomNumberGenerator.new(); r.seed = 41 if blue else 42; var s := 1.0 if blue else -1.0
	for b in BAYS:
		for i in 4:
			for row in ROWS: o.push_back([Vector3(s * (FRONT + DEPTH), FOOT + PITCH * row, FROM + BAY * b + POST + GAP * (i + 0.5)), r.randf() * TAU if blue else (r.randf_range(-0.22, 0.22) + PI * 0.5), r.randf_range(0.92, 1.06), r.randf(), r.randf()])
	return o
static var SHAPES: Array = [{"juice": PotionArt.flask_juice, "glass": PotionArt.flask_glass, "cork": PotionArt.flask_cork}, {"juice": PotionArt.bottle_juice, "glass": PotionArt.bottle_glass, "cork": PotionArt.bottle_cork}]
static var FAR: Array = [{"juice": _f_juice, "glass": _f_glass, "cork": _f_cork}, {"juice": _b_juice, "glass": _b_glass, "cork": _b_cork}]
static func _f_glass(k: ArtKit) -> void: k.lathe(PotionArt._line([[0.0004, -PotionArt.FOOT], [0.0165, -PotionArt.FOOT]] + PotionArt._arc(PotionArt.R, -62.0, 69.0, 8) + [[0.0127, 0.0465], [0.0125, 0.0790], [0.0166, 0.0850], [0.0120, PotionArt.TOP]]), 18)
static func _f_juice(k: ArtKit) -> void: k.lathe(PotionArt._line([[0.0003, -PotionArt.FOOT + 0.0032]] + PotionArt._arc(PotionArt.R - 0.0026, -64.0, 72.0, 7) + [[0.0105, 0.0450], [0.0003, 0.0500]]), 16)
static func _f_cork(k: ArtKit) -> void: k.paint(PotionArt.CORK, 0.0, 0.92); k.lathe(PotionArt._line([[0.0098, 0.0800], [0.0121, 0.1000], [0.0003, 0.1034]]), 10)
static func _sqs(k: ArtKit, T: Array, n: int) -> void:   # (PotionArt._tower, with fewer points to a corner)
	var R: Array = []
	for t: Array in T: R.push_back(PotionArt._sq(t[0], t[1], t[2], n))
	k.grid(R)
static func _b_glass(k: ArtKit) -> void: var g := PotionArt.G_FOOT; var w := PotionArt.W; _sqs(k, [[0.001, 0.001, -g], [0.071, 0.026, -g], [w, 0.028, -g + 0.012], [w, 0.028, 0.068], [0.0685, 0.036, 0.096], [0.0385, 0.0385, 0.121], [0.0340, 0.0340, 0.150], [0.0450, 0.0450, 0.171], [0.0390, 0.0390, PotionArt.G_TOP]], 4)
static func _b_juice(k: ArtKit) -> void: var g := PotionArt.G_FOOT; var w := PotionArt.W - 0.006; _sqs(k, [[0.001, 0.001, -g + 0.012], [w, 0.024, -g + 0.016], [w, 0.024, 0.060], [0.054, 0.036, 0.103], [0.001, 0.001, 0.106]], 4)
static func _b_cork(k: ArtKit) -> void: k.paint(PotionArt.CORK, 0.0, 0.92); k.lathe(PotionArt._line([[0.0270, 0.165], [0.0335, 0.212], [0.001, 0.222]]), 10)
## (deeper than what is in your hand: a whole wall of them shines through itself)
const JUICE := [[Vector3(0.08, 0.04, 0.46), Vector3(0.21, 0.23, 0.92), Vector3(0.03, 0.52, 1.0)], [Vector3(0.58, 0.24, 0.02), Vector3(0.93, 0.50, 0.06), Vector3(1.0, 0.70, 0.18)]]
func _juice(blue: bool) -> ShaderMaterial:
	var m := PotionArt.juice_mat(blue, false, true); juices.push_back(m); m.set_meta("blue", blue)
	var C: Array = JUICE[0 if blue else 1]
	m.set_shader_parameter("deep", C[0]); m.set_shader_parameter("mid", C[1]); m.set_shader_parameter("other", C[2]); return m
## the same bottle many times over: its glass, what is in it, its cork; finely turned near the door, where the lens goes by, and plainly
## further on; and the light round each
func _bottles(blue: bool) -> void:
	var S := stands(blue); var near_n := (1 if phone else 2) * 4 * ROWS; var nm := "Blue" if blue else "Gold"; var f0 := PotionArt.FOOT if blue else PotionArt.G_FOOT; var tall := PotionArt.FOOT + PotionArt.TOP; var k0 := K if blue else K * tall / (PotionArt.G_FOOT + PotionArt.G_TOP)
	var jm := _juice(blue)
	for far: bool in [false, true]:
		var A := S.slice(near_n) if far else S.slice(0, near_n); var det := (0.7 if phone else 1.0) if far else (0.5 if phone else 0.72)
		for part: String in ["juice", "glass", "cork"]:
			var ak := ArtKit.new(); ak.detail = det; ((FAR if far else SHAPES)[0 if blue else 1][part] as Callable).call(ak); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = part == "juice"; mm.mesh = ak.mesh(); mm.instance_count = A.size()
			for i in A.size():
				var q: Array = A[i]; var k: float = k0 * q[2]; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, q[1]).scaled(Vector3.ONE * k), (q[0] as Vector3) + Vector3(0, f0 * k, 0)))
				if part == "juice": mm.set_instance_custom_data(i, Color(lerpf(0.018, 0.040, q[3]) if blue else lerpf(0.045, 0.092, q[3]), q[4], 0, 0))
			_many(nm + part.capitalize() + ("Far" if far else ""), mm, jm if part == "juice" else (PotionArt.glass_mat() if part == "glass" else ThrowArt.mat()), part == "glass")
	var hm := MultiMesh.new(); hm.transform_format = MultiMesh.TRANSFORM_3D; hm.use_custom_data = true; var qm := QuadMesh.new(); qm.size = Vector2(2, 2); hm.mesh = qm; hm.instance_count = S.size()
	for i in S.size(): hm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 3.1), (S[i][0] as Vector3) + Vector3(-0.9 if blue else 0.9, 1.3, 0))); hm.set_instance_custom_data(i, Color(0, S[i][4], 0, 0))
	var m := _mat("halo", HALO); m.set_shader_parameter("tint", Vector3(0.08, 0.13, 0.42) if blue else Vector3(0.34, 0.19, 0.05)); m.render_priority = 7; _many(nm + "Halo", hm, m, true)
## a row for the small on the edge of the lowest shelf, each less than the one before, down to what a man can hold: the last of them,
## and beside it a gold one no bigger than his thumb, are the 주인공's to take (GiantSecret puts them there: LAST, THUMB)
const ROW := [[7.00, 5.4], [7.45, 3.9], [7.79, 2.8], [8.05, 2.05], [8.25, 1.5], [8.41, 1.2]]
const LAST := Vector3(FRONT + 0.075, FOOT, 8.555); const THUMB := Vector3(FRONT + 0.060, FOOT, 8.665)
func _row() -> void:
	var jm := _juice(true)
	for part: String in ["juice", "glass", "cork"]:
		var ak := ArtKit.new(); ak.detail = 0.7 if phone else 1.0; (SHAPES[0][part] as Callable).call(ak); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = part == "juice"; mm.mesh = ak.mesh(); mm.instance_count = ROW.size()
		for i in ROW.size():
			var k: float = ROW[i][1]; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.7).scaled(Vector3.ONE * k), Vector3(FRONT + 0.035 + PotionArt.R * k, FOOT + PotionArt.FOOT * k, ROW[i][0])))
			if part == "juice": mm.set_instance_custom_data(i, Color(0.030, i * 0.137, 0, 0))
		_many("Row" + part.capitalize(), mm, jm if part == "juice" else (PotionArt.glass_mat() if part == "glass" else ThrowArt.mat()), part == "glass")
func _motes() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 77; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2(2, 2); mm.mesh = q; mm.instance_count = 240 if phone else 520
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(r.randf_range(-13, 13), r.randf_range(4, 36), r.randf_range(0, 80)))); mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
	var m := _mat("mote", MOTE); m.render_priority = 8; _many("Motes", mm, m, true)

func frame(dt: float) -> void:
	clock += dt
	for m in mats: m.set_shader_parameter("clock", clock)
	for m in juices: m.set_shader_parameter("clock", clock)
func light(k: float) -> void:
	for m in mats: m.set_shader_parameter("lit", k)
## as it was once (GiantSecret's past): warm, its bottles hardly shining, its lamps out of the way of who stands in it
var old := false
func past(on_: bool) -> void:
	old = on_
	var m: ShaderMaterial = mats[0]
	if on_ and m.get_shader_parameter("board0") == null: m.set_shader_parameter("board0", load("res://art/potion/past.webp"))
	m.set_shader_parameter("past", 1.0 if on_ else 0.0); parts.Lamps.visible = not on_
	for nm: String in ["BlueHalo", "GoldHalo"]: parts[nm].visible = not on_
	for j in juices: for q in 3: j.set_shader_parameter(["deep", "mid", "other"][q], (JUICE[0 if j.get_meta("blue") else 1][q] as Vector3) * (Vector3(0.52, 0.50, 0.48) if on_ else Vector3.ONE))
## where the 주인공 stands in it (the soft shadows at the feet)
func stand(at: Vector3, tall := 1.7) -> void: var p := at - root.global_position; for m in mats: m.set_shader_parameter("who", Vector4(p.x, p.y, p.z, tall))
func free_() -> void: mats.clear(); juices.clear(); parts.clear(); if is_instance_valid(root): root.queue_free()
