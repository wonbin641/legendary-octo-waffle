class_name AirbaseArt
## What stage 최종장1's air base is made of (1.110.0, the owner's: "강릉 공군 기지에서 적 항공기들이 관찰되고 대규모
## 폭격 후 드론공습이 시작되는것"): the early morning's sky with its mountains (painted beforehand: tools/airbase/sky.py), the
## sea under it (its waves: sea.py), the field with its runway, taxiway and apron, the earth ridge the guns stand on, pines
## (trees.py), and the shader all that is built there wears. The base is made up: not the real one's lie, nor its number.
##
## Its own reckoning (u, v): u along the runway, v across it, away from the sea; turned by TURN about your gun, which stands
## at the middle of both. A(u, v) says where that is in the world (x right, -z out to sea).

const DIR := "res://art/airbase/"
const PLAIN := 0; const CONC := 1; const STEEL := 2; const CORR := 3; const PANE := 4; const CANVAS := 5; const SACK := 6; const TURF := 7; const CHAR := 8; const GLASS := 9; const PLANK := 10; const SKIN := 11; const MARK := 12
const TURNED := 0.22
static var TURN := TURNED     # (on foot it is the same base laid straight along the world's own axes, as what stops you there is: Field)
const HILL := 15.0; const TOP_R := 8.5; const FOOT_R := 42.0      # the ridge: how high, how wide its flat top, how far its foot (from its middle line)
const RIDGE := 21.0                                               # half of that line, which lies along x
const PLACES := [0.0, -10.5, 10.5, -21.0, 21.0]                   # the five Vulcans' places along it: yours, and the four that can be bought, the nearest first
const PAD := 0.5; const PAD_R := 3.3                              # ...the pad of earth and planks each stands on, over it
const NOOK := [-11.0, -10.6, 3.4, 13.1]                           # the ledge cut into its slope for the Singung and its two: where, how wide, how high
const RUN_V := -210.0; const RUN_W := 22.5; const RUN_U := [-1100.0, 700.0]     # the runway: its middle, half its width, its two ends
const TAXI_V := -145.0; const LINKS := [-900.0, -480.0, -90.0, 330.0, 620.0]      # the taxiway beside it, and the ways between the two
const SCAR := [-520.0, -330.0, 1040.0, 560.0]     # what the picture of the bombs' marks covers: from (u, v), how far each way
const SUN := Vector3(0.8066, 0.4067, -0.4289)     # where the morning's sun stands: tools/airbase/sky.py's own

static var _m := {}       # the materials, made once
static var _bag: Array = [null, null]

static func A(u: float, v: float, y := 0.0) -> Vector3: return Vector3(u * cos(TURN) - v * sin(TURN), y, u * sin(TURN) + v * cos(TURN))
static func uv(p: Vector3) -> Vector2: return Vector2(p.x * cos(TURN) + p.z * sin(TURN), -p.x * sin(TURN) + p.z * cos(TURN))
## the yaw of what faces along +u (its -Z), or `a` further round to the left
static func yaw(a := 0.0) -> float: return -TURN - PI / 2.0 + a

## where the water begins (v), for a place along the shore
static func shore(u: float) -> float: return -398.0 - 17.0 * sin(u / 173.0) - 8.0 * sin(u / 61.0 + 1.0)
## how far from the ridge's middle line a place is, and from the middle of the nearest gun's place
static func ridge(x: float, z: float) -> float: return Vector2(maxf(0.0, absf(x) - RIDGE), z).length()
static func post(x: float, z: float) -> float: return Vector2(x - clampf(roundf(x / 10.5), -2.0, 2.0) * 10.5, z).length()
## how high the ground is: the guns' ridge (pad: with the pads they stand on), the dune behind the beach, the beach going down
## into the water; the rest is flat
static func lay(x: float, z: float, pad := true) -> float:
	var r := ridge(x, z)
	if r < FOOT_R:
		var t := clampf((r - TOP_R) / (FOOT_R - TOP_R), 0.0, 1.0); var h := HILL * (1.0 - (0.45 * t + 0.55 * t * t * (3.0 - 2.0 * t)))
		if pad and r < PAD_R + 0.5: h += PAD * smoothstep(PAD_R + 0.5, PAD_R, post(x, z))
		return lerpf(h, NOOK[3], smoothstep(NOOK[2] + 1.1, NOOK[2], Vector2(x - NOOK[0], z - NOOK[1]).length()))
	var q := uv(Vector3(x, 0, z)); var d := q.y - shore(q.x)
	if d > 62.0: return 0.0
	if d < 26.0: return maxf(-6.0, -1.25 + d * 0.062)
	var k := sin(clampf((d - 26.0) / 36.0, 0.0, 1.0) * PI)
	return lerpf(0.36, 0.0, (d - 26.0) / 36.0) + k * (1.5 + 0.7 * sin(q.x / 23.0) + 0.5 * sin(q.x / 9.7 + 2.0))

static func tex(n: String) -> Texture2D: return Gfx.pic(DIR + n + ".webp") if n == "sky" else load(DIR + n + ".webp")
static func _mat(key: String, code: String, set := {}) -> ShaderMaterial:
	if not _m.has(key):
		var sh := Shader.new(); sh.code = code; var m := ShaderMaterial.new(); m.shader = sh
		m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
		for k: String in set: m.set_shader_parameter(k, set[k])
		_m[key] = m
	return _m[key]
static func forget() -> void: _m.clear()

## the haze over what is solid. On the web the stage's fog layer lays it over the finished picture (Gfx.FOG_SHADER, by the depth
## of each pixel). On Forward+ the depth a layer can read is an average over the pixel's samples (4x smoothing): at an edge
## against the sky that of something a mile off, so every thin wing and mast stood in a line of white there. So on Forward+ the
## materials of this chapter mix the haze in themselves (their last word: HAZE), and the layer is off (World._set_fog). The power:
## the layer mixes the colours as shown and this the light, and with 1.8 the two look the same (0.03 apart, on the mean, of 1)
const HAZE_GLSL := """
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode fog_disabled;
#define HAZE
#else
global uniform float yard_fog_density; global uniform vec3 yard_fog_scene;
""" + Gfx.AIR_GLSL + """
vec4 haze_of(vec3 v, mat4 inv) {
	float q = yard_fog_density * v.z; if (yard_haze_sun.w <= 0.0) return vec4(yard_fog_scene, pow(1.0 - exp(-q * q), 1.8));
	vec3 w = mat3(inv) * v; float l = length(w); float e = inv[3].y; return vec4(air_col(yard_fog_scene, w / l), pow(1.0 - exp(-q * q - air_low(e, e + w.y, l)), 1.8));      // (the march north: the sun in it, and what lies low)
}
#define HAZE FOG = haze_of(VERTEX, INV_VIEW_MATRIX);
#endif
"""
const HEAD := HAZE_GLSL + """
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
"""
## the bump of a height h over the face, as every one of these shaders lays it on (dx, dy of the place and of h)
const BUMP := """
vec3 bumped(vec3 n0, vec3 v, float h, float k) {
	vec3 dpx = dFdx(v); vec3 dpy = dFdy(v); float hx = dFdx(h); float hy = dFdy(h);
	vec3 r1 = cross(dpy, n0); vec3 r2 = cross(n0, dpx); float det = dot(dpx, r1);
	vec3 gr = sign(det) * (hx * r1 + hy * r2);
	return normalize(mix(n0, normalize(abs(det) * n0 - gr), k));
}
"""

# ---------------- the sky ----------------
## the painted morning: two halves one over the other (tools/airbase/sky.py says how they lie), as it is shown; under the
## horizon the haze things far off are lost in. A thin veil of it lies along the horizon, the stage's own fog
const SKY := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, shadows_disabled;
#else
render_mode unshaded, fog_disabled, cull_front, shadows_disabled;
#endif
uniform sampler2D sky_tex : filter_linear, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 haze; uniform vec3 sun_dir; uniform float exposure = 1.0; uniform float smoke = 0.0; uniform vec3 flash = vec3(0.0);
varying vec3 dir;
%s
%s
void vertex() {
	dir = VERTEX;
%s}
vec3 painted(vec3 d) {
	float az = atan(d.x, -d.z) * 57.29578; float el = asin(clamp(d.y, -1.0, 1.0)) * 57.29578;
	float v = 1.0 - pow(clamp((el + 2.0) / 92.0, 0.0, 1.0), 0.7);
	float u = (az + 90.0) / 180.0; float half_ = 0.0; if (u >= 1.0) { u -= 1.0; half_ = 0.5; } else if (u < 0.0) { u += 1.0; half_ = 0.5; }
	return textureLod(sky_tex, vec2(clamp(u, 0.0002, 0.9998), clamp(v, 0.001, 0.999) * 0.5 + half_), 0.0).rgb;
}
void fragment() {
	vec3 d = normalize(dir); vec3 c = painted(d); float el = d.y * 57.3;
	c = mix(haze, c, smoothstep(-0.3, 2.6, el) * 0.75 + 0.25 * smoothstep(1.0, 9.0, el));
	float s = dot(d, sun_dir);
	c = mix(c, vec3(1.0, 0.985, 0.94), smoothstep(0.99955, 0.99982, s)); c += vec3(0.42, 0.36, 0.26) * pow(max(s, 0.0), 900.0) + vec3(0.10, 0.08, 0.05) * pow(max(s, 0.0), 60.0);
	if (smoke > 0.0) {   // the smoke of the burning base hanging in the sky over it
		vec2 q = d.xz / (max(d.y, 0.0) + 0.22) * 0.16 + vec2(TIME * 0.0016, 0.0);
		float n = texture(noise_tex, q).b * 0.62 + texture(noise_tex, q * 2.3 + 0.4).b * 0.38;
		float k = smoothstep(0.40, 0.72, n + 0.06) * smoothstep(0.55, 0.05, d.y) * smoothstep(-0.01, 0.06, d.y) * smoke;
		c = mix(c, vec3(0.30, 0.285, 0.275) * (0.75 + 0.5 * n), k * 0.55);
	}
	c = min(c + flash, vec3(1.0));
	ALBEDO = albedo_of(unshow(c));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALPHA = 1.0;
#endif
}
"""
static func sky(S: Dictionary) -> ShaderMaterial:
	var m := _mat("sky", SKY % [Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL, Gfx.SKY_BACK], {"sky_tex": tex("sky"), "sun_dir": SUN.normalized()})
	m.render_priority = Gfx.PRIO_SKY; m.set_shader_parameter("haze", Vector3(S.fog[0], S.fog[1], S.fog[2])); m.set_shader_parameter("exposure", Gfx.exposure(float(S.get("exposure", 1.15))))
	return m

# ---------------- the ground ----------------
## the whole field in one: every place knows from where it is what lies there. scar: where the bombs fell (R burnt, B earth
## thrown up, G when in the bombing, `now`: how far that has got, 0 to 1); shade: what stands there keeps the sun off (R)
const GROUND := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scar_tex : filter_linear_mipmap, repeat_disable, hint_default_black;
uniform sampler2D shade_tex : filter_linear_mipmap, repeat_disable, hint_default_black;
uniform sampler2D jet_tex : filter_linear_mipmap, repeat_disable, hint_default_black; uniform vec4 jet_box = vec4(0.0, 0.0, 1.0, 1.0); uniform vec2 jets[8]; uniform float jet_v = 1e6;
uniform vec4 scar_box; uniform float now = 0.0; uniform vec2 turn;
varying vec3 wp;
%s
%s
%s
// how much of a pixel a band 2 hw wide covers, d from its middle: true however far off it is
float cov(float d, float hw) { float w = fwidth(d) + 1e-4; return clamp((hw + 0.5 * w - abs(d)) / w, 0.0, 1.0) * min(1.0, 2.0 * hw / w); }
float every(float x, float p) { return abs(fract(x / p + 0.5) - 0.5) * p; }
float edge(float d, float w) { float f = max(fwidth(d), w); return smoothstep(-f, f, d); }
float shore(float u) { return -398.0 - 17.0 * sin(u / 173.0) - 8.0 * sin(u / 61.0 + 1.0); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; vec2 q = vec2(p.x * turn.x + p.y * turn.y, -p.x * turn.y + p.y * turn.x); float u = q.x; float v = q.y;
	float far = length(VERTEX); float nk = 1.0 - smoothstep(16.0, 60.0, far); float mk = 1.0 - smoothstep(120.0, 420.0, far);
	vec4 a = texture(noise_tex, q * 0.0041); vec4 b = texture(noise_tex, q * 0.023 + 0.31); vec4 c = texture(noise_tex, q * 0.17 + 0.7); vec4 d = texture(noise_tex, q * 1.3);
	float h = 0.0; float rough = 0.95; float spec = 0.22; float r = length(vec2(max(abs(p.x) - RIDGE, 0.0), p.y)); float pr = length(vec2(p.x - clamp(floor(p.x / 10.5 + 0.5), -2.0, 2.0) * 10.5, p.y));     // (from the ridge's middle line; from the nearest gun's place)
	// ---- grass: mown on the field, longer and yellower on the banks
	vec4 a2 = texture(noise_tex, q * 0.0117 + 0.17);
	vec3 col = mix(lin(vec3(0.300, 0.350, 0.185)), lin(vec3(0.415, 0.435, 0.250)), smoothstep(0.20, 0.80, a.b * 0.42 + a2.b * 0.33 + b.b * 0.15 + c.b * 0.10));
	col = mix(col, lin(vec3(0.485, 0.450, 0.305)), smoothstep(0.50, 0.80, a2.b * 0.35 + b.b * 0.30 + c.b * 0.20 + a.g * 0.15) * 0.42);
	col *= 0.80 + 0.40 * mix(0.5, c.b, mk) + (d.b - 0.5) * 0.30 * nk;
	h += (c.b - 0.5) * 0.05 + (d.b - 0.5) * 0.012 * nk;
	float mown = step(v, 40.0) * step(-360.0, v) * step(FOOT, r);
	col *= 1.0 + 0.05 * mown * (smoothstep(0.45, 0.55, abs(fract(u / 11.0) - 0.5) * 2.0) - 0.5) * mk;
	float pave = 0.0;     // how paved it is: nothing grows there
	vec3 pc = vec3(0.0);
	float rv = v - RUNV; float in_u = min(u - RUN0, RUN1 - u);
	// ---- beyond the fence: fields, some of them flooded for the rice, dykes between
	float out_ = max(smoothstep(258.0, 262.0, v), max(smoothstep(-1190.0, -1196.0, u), smoothstep(1010.0, 1016.0, u))) * smoothstep(75.0, 80.0, v - shore(u));
	if (out_ > 0.0) {
		vec2 g = vec2(u * 0.94 + v * 0.34, -u * 0.34 + v * 0.94); vec2 id = floor(g / vec2(96.0, 42.0)); vec2 f = fract(g / vec2(96.0, 42.0));
		float k = fract(sin(dot(id, vec2(12.99, 78.23))) * 43758.5);
		vec3 fc = k < 0.42 ? lin(vec3(0.40, 0.47, 0.25)) : (k < 0.62 ? lin(vec3(0.47, 0.42, 0.31)) : (k < 0.80 ? lin(vec3(0.53, 0.55, 0.33)) : lin(vec3(0.46, 0.53, 0.60))));
		if (k >= 0.80) { rough = 0.35; }
		float dy = max(cov(min(f.x, 1.0 - f.x) * 96.0, 1.1), cov(min(f.y, 1.0 - f.y) * 42.0, 0.9));
		fc *= 0.85 + 0.3 * b.b; fc = mix(fc, lin(vec3(0.42, 0.44, 0.27)), dy); col = mix(col, fc, out_);
	}
	// ---- the runway: asphalt, patched, rubber laid down where they touch; its shoulders, its paint
	float on = edge(RUNW - abs(rv), 0.02) * edge(in_u, 0.02); float sh = edge(RUNW + 7.5 + (c.b - 0.5) * 0.5 - abs(rv), 0.05) * edge(in_u + 60.0, 0.05);
	if (sh > 0.0) {
		vec3 as = mix(lin(vec3(0.385, 0.385, 0.38)), lin(vec3(0.47, 0.465, 0.45)), b.b * 0.7 + a.r * 0.3); as *= 0.86 + 0.28 * c.b + (d.b - 0.5) * 0.25 * nk;
		float ends = 1.0 - smoothstep(180.0, 184.0, in_u); vec3 cc = lin(vec3(0.62, 0.61, 0.575)) * (0.86 + 0.28 * b.b); cc *= 1.0 - 0.35 * max(cov(every(u, 7.5), 0.05), cov(every(rv, 5.0), 0.05)) * mk;
		vec3 rc = mix(as, cc, ends);
		rc *= 1.0 - 0.30 * cov(every(rv + 2.5, 5.0), 0.06) * mk;
		float gr = texture(noise_tex, vec2(u * 0.0031, rv * 0.045)).b; float strip = exp(-pow(abs(abs(rv) - 3.2) / 3.4, 2.0));
		float rub = strip * smoothstep(60.0, 190.0, in_u) * (1.0 - smoothstep(420.0, 700.0, in_u)) * (0.45 + gr);
		rc = mix(rc, vec3(0.022), clamp(rub * 0.75, 0.0, 0.8));
		vec3 paint = lin(vec3(0.86, 0.86, 0.83)); float w = 0.0;
		w = max(w, cov(rv, 0.46) * smoothstep(-0.5, 0.5, 15.0 - every(u + 25.0, 50.0)) * step(95.0, in_u));
		w = max(w, cov(abs(rv) - RUNW + 1.3, 0.46));
		w = max(w, smoothstep(5.6, 6.0, in_u) * (1.0 - smoothstep(51.0, 51.4, in_u)) * cov(every(abs(rv) + 0.2, 3.5), 0.88) * step(1.4, abs(rv)) * step(abs(rv), 20.6));
		w = max(w, smoothstep(299.6, 300.0, in_u) * (1.0 - smoothstep(345.0, 345.4, in_u)) * cov(abs(rv) - 9.0, 4.3));
		float tz = min(abs(in_u - 161.0), min(abs(in_u - 461.0), abs(in_u - 611.0)));
		w = max(w, (1.0 - smoothstep(11.0, 11.4, tz)) * step(5.6, abs(rv)) * cov(every(abs(rv) - 7.0, 2.6), 0.85) * step(abs(rv), 13.4));
		w *= 0.62 + 0.55 * c.b; w *= 1.0 - 0.6 * clamp(rub, 0.0, 1.0);
		rc = mix(rc, paint, clamp(w, 0.0, 1.0) * on);
		vec3 sc = lin(vec3(0.50, 0.49, 0.455)) * (0.82 + 0.36 * b.b);
		pc = mix(sc, rc, on); pave = sh;
	}
	// ---- the taxiway, the ways across, the apron, the roads
	float tv = abs(v - TAXIV); float lk = 1e4; float du = 0.0;
	for (int i = 0; i < 5; i++) { float x = abs(u - links[i]); if (x < lk) { lk = x; du = u - links[i]; } }
	float bridge = step(RUNV + RUNW - 1.0, v) * step(v, TAXIV); float near_end = min(abs(v - RUNV - RUNW), abs(v - TAXIV + 10.0));
	float lw = 9.0 + 14.0 * exp(-near_end / 6.0);
	float tx = max(edge(10.0 - tv, 0.05) * edge(min(u + 1090.0, 690.0 - u), 0.05), edge(lw - lk, 0.05) * bridge);
	if (tx > 0.0) {
		vec3 tc = mix(lin(vec3(0.42, 0.42, 0.41)), lin(vec3(0.50, 0.495, 0.475)), b.b) * (0.84 + 0.32 * c.b + (d.b - 0.5) * 0.25 * nk);
		tc *= 1.0 - 0.32 * cov(every(u, 6.0), 0.05) * mk;
		float y = max(cov(v - TAXIV, 0.16), cov(du, 0.16) * bridge * step(lk, 1.0)); y = max(y, max(cov(tv - 9.3, 0.08), cov(tv - 8.9, 0.08)) * step(12.0, lk));
		tc = mix(tc, lin(vec3(0.80, 0.62, 0.16)), y * (0.6 + 0.5 * c.b)); pc = mix(pc, tc, tx * (1.0 - pave)); pave = max(pave, tx);
	}
	float side = smoothstep(52.0, 60.0, abs(u)); float ap = edge(v + 135.2, 0.05) * edge(mix(-101.0, -69.0, side) - v, 0.05) * edge(345.0 - abs(u), 0.05);
	if (ap > 0.0) {
		vec2 sl = vec2(u / 7.5, (v + 135.0) / 6.0); vec2 id = floor(sl); float k = fract(sin(dot(id, vec2(41.3, 17.7))) * 3758.5);
		vec3 ac = lin(vec3(0.60, 0.595, 0.565)) * (0.80 + 0.16 * k + 0.26 * b.b); float jn = max(cov(every(u, 7.5), 0.045), cov(every(v + 135.0, 6.0), 0.045));
		ac *= 1.0 - 0.5 * jn * mk; float oil = smoothstep(0.62, 0.80, texture(noise_tex, q * 0.061 + 0.13).b * 0.7 + c.b * 0.3); ac = mix(ac, ac * vec3(0.38, 0.36, 0.34), oil * 0.8);
		float y = cov(v + 122.0, 0.14); float bay = every(u, 26.0); y = max(y, cov(bay, 0.13) * smoothstep(-122.5, -121.5, v) * (1.0 - smoothstep(-91.0, -90.0, v)) * side);
		ac = mix(ac, lin(vec3(0.80, 0.62, 0.16)), y * 0.75); pc = mix(pc, ac, ap * (1.0 - pave)); pave = max(pave, ap);
	}
	float rd = max(edge(3.4 - abs(v - 66.0), 0.05) * edge(420.0 - abs(u), 0.05), edge(3.0 - abs(u + 8.0), 0.05) * edge(v - 36.0, 0.05) * edge(66.0 - v, 0.05));
	rd = max(rd, edge(3.2 - abs(abs(u) - 205.0), 0.05) * edge(min(v + 69.0, 232.0 - v), 0.05)); rd = max(rd, edge(3.0 - abs(v - 232.0), 0.05) * edge(420.0 - abs(u), 0.05));
	if (rd > 0.0) { vec3 rc = lin(vec3(0.34, 0.34, 0.335)) * (0.82 + 0.36 * b.b + (d.b - 0.5) * 0.2 * nk); rc = mix(rc, lin(vec3(0.75, 0.75, 0.72)), cov(v - 66.0, 0.07) * step(4.0, abs(u + 8.0)) * 0.7); pc = mix(pc, rc, rd * (1.0 - pave)); pave = max(pave, rd); }
	float yard = edge(min(r - FOOT - 1.0, min(min(v + 66.0 + 6.0 * b.b, -3.0 - v), min(325.0 - abs(u), abs(u) - 62.0))), 0.8); vec3 yc = lin(vec3(0.53, 0.52, 0.485)) * (0.8 + 0.4 * b.b) * (0.86 + 0.28 * c.b);
	pc = mix(pc, yc, yard * (1.0 - pave)); pave = max(pave, yard);
	//@pave
	col = mix(col, pc, pave); h = mix(h, (d.b - 0.5) * 0.004 + (c.b - 0.5) * 0.004, pave); rough = mix(rough, 0.86, pave); spec = mix(spec, 0.35, pave);
	// ---- the beach and its dune
	float sd = v - shore(u);
	if (sd < 70.0) {
		vec3 sand = mix(lin(vec3(0.77, 0.70, 0.55)), lin(vec3(0.68, 0.60, 0.46)), b.b) * (0.86 + 0.28 * c.b); float wet = 1.0 - smoothstep(3.0, 9.0 + 4.0 * b.b, sd); sand = mix(sand, sand * vec3(0.52, 0.50, 0.48), wet);
		float k = 1.0 - smoothstep(24.0, 40.0, sd + (b.b - 0.5) * 26.0 + (c.b - 0.5) * 8.0); col = mix(col, sand, k); rough = mix(rough, mix(0.95, 0.4, wet), k); h *= 1.0 - 0.6 * k;
	}
	// ---- the guns' ridge: trodden earth on top
	float top = 1.0 - smoothstep(TOP - 1.5, TOP + 2.0, r + (c.b - 0.5) * 3.0 + (b.b - 0.5) * 2.0);
	if (top > 0.0) {
		vec4 e = texture(noise_tex, p * 0.55); vec4 g = texture(noise_tex, p * 3.7);
		vec3 dirt = mix(lin(vec3(0.44, 0.365, 0.265)), lin(vec3(0.575, 0.495, 0.375)), e.b * 0.6 + c.b * 0.4) * (0.90 + 0.20 * g.b);
		float st = (1.0 - smoothstep(0.10, 0.22, g.g)) * step(0.5, e.b) * nk; dirt = mix(dirt, lin(vec3(0.60, 0.58, 0.53)) * (0.7 + 0.5 * e.g), st * 0.8);
		float tuft = smoothstep(0.62, 0.72, e.b * 0.5 + c.b * 0.5) * smoothstep(3.5, 6.0, pr); dirt = mix(dirt, col, tuft * 0.75);
		col = mix(col, dirt, top); h = mix(h, (e.b - 0.5) * 0.030 + (g.b - 0.5) * 0.0030 * nk + st * 0.007, top);
	}
	// ---- what the bombs have done
	vec2 sc = (q - scar_box.xy) / scar_box.zw;
	if (now > 0.0 && sc.x > 0.0 && sc.y > 0.0 && sc.x < 1.0 && sc.y < 1.0) {
		vec4 s = texture(scar_tex, sc); float k = step(s.g, now) * step(0.004, s.g); float n = (b.b - 0.5) * 0.5 + (c.b - 0.5) * 0.7;
		float earth = smoothstep(0.15, 0.62, s.b + n * 0.35 * step(0.02, s.b)) * k; float burnt = smoothstep(0.12, 0.70, s.r + n * 0.4 * step(0.02, s.r)) * k;
		col = mix(col, lin(vec3(0.42, 0.355, 0.27)) * (0.65 + 0.7 * c.b), earth * 0.85); col = mix(col, vec3(0.020, 0.018, 0.017) * (0.6 + 0.9 * c.b), burnt * 0.9);
		h += (c.b - 0.5) * 0.3 * max(earth, burnt); rough = mix(rough, 0.97, max(earth, burnt));
	}
	float shd = (sc.x > 0.0 && sc.y > 0.0 && sc.x < 1.0 && sc.y < 1.0) ? texture(shade_tex, sc).r : 0.0;
	vec2 jgx = dFdx(q) / jet_box.zw; vec2 jgy = dFdy(q) / jet_box.zw;       // the parked aeroplanes', each in its own shape (JetNear.shade; jets: along the apron at jet_v, and turned by how much)
	if (abs(q.y - jet_v) < 15.0) for (int i = 0; i < 8; i++) {
		vec2 d = vec2(q.x - jets[i].x, q.y - jet_v); if (abs(d.x) > 11.0) continue;
		float jc = cos(jets[i].y); float js = sin(jets[i].y); vec2 t = (vec2(js * d.y - jc * d.x, -js * d.x - jc * d.y) - jet_box.xy) / jet_box.zw;
		if (t.x > 0.0 && t.y > 0.0 && t.x < 1.0 && t.y < 1.0) { vec2 o = vec2(0.04, 0.0) / jet_box.zw; vec2 r = vec2(0.0, 0.04) / jet_box.zw; shd = max(shd, 0.23 * (textureGrad(jet_tex, t + o, jgx, jgy).r + textureGrad(jet_tex, t - o, jgx, jgy).r + textureGrad(jet_tex, t + r, jgx, jgy).r + textureGrad(jet_tex, t - r, jgx, jgy).r)); }
	}
	col *= 1.0 - 0.60 * shd;
	//@end
	NORMAL = bumped(NORMAL, VERTEX, h, max(nk, 0.25 * mk));
	ALBEDO = albedo_of(col); ROUGHNESS = rough; SPECULAR = spec; HAZE
}
"""
static func ground_defs() -> String:
	return "const float RUNV = %.1f; const float RUNW = %.1f; const float RUN0 = %.1f; const float RUN1 = %.1f; const float TAXIV = %.1f; const float TOP = %.1f; const float FOOT = %.1f; const float RIDGE = %.1f;\nconst float links[5] = {%s};\n" % [RUN_V, RUN_W, RUN_U[0], RUN_U[1], TAXI_V, TOP_R, FOOT_R, RIDGE, ", ".join(LINKS.map(func(x: float) -> String: return "%.1f" % x))]
static func ground() -> ShaderMaterial:
	var defs := ground_defs()
	var m := _mat("ground", GROUND % [Gfx.ALBEDO_GLSL, HEAD + BUMP, defs], {"turn": Vector2(cos(TURN), sin(TURN)), "scar_box": Vector4(SCAR[0], SCAR[1], SCAR[2], SCAR[3])})
	m.set_shader_parameter("now", 0.0); m.set_shader_parameter("turn", Vector2(cos(TURN), sin(TURN)))
	return m

# ---------------- the sea ----------------
## the East Sea in a light wind: the painted waves (sea.py) laid over each other three times over and drifting, the sky in
## them by how flat you look at them, the sun's glitter, breakers and foam along the shore
const SEA := """
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_mix;
uniform sampler2D sea_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec2 turn; uniform vec3 sun_dir; uniform vec3 lo; uniform vec3 hi; uniform vec3 sun_col; uniform float exposure = 1.0;
varying vec3 wp;
%s
%s
%s
float shore(float u) { return -398.0 - 17.0 * sin(u / 173.0) - 8.0 * sin(u / 61.0 + 1.0); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; float far = length(VERTEX); vec3 V = normalize(CAMERA_POSITION_WORLD - wp); float t = TIME;
	vec3 a = texture(sea_tex, p / 151.0 + vec2(0.009, 0.013) * t * 0.55).rgb; vec3 b = texture(sea_tex, mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p / 47.0 + vec2(-0.021, 0.016) * t).rgb; vec3 c = texture(sea_tex, mat2(vec2(0.6, -0.8), vec2(0.8, 0.6)) * p / 17.0 + vec2(0.03, 0.05) * t).rgb;
	float k1 = 1.0 - smoothstep(500.0, 1700.0, far); float k2 = 1.0 - smoothstep(180.0, 700.0, far);
	vec2 s = (a.rg - 0.5) * 0.62 + (b.rg - 0.5) * 0.5 * k1 + (c.rg - 0.5) * 0.36 * k2; vec3 n = normalize(vec3(-s.x, 1.0, -s.y));
	float nv = max(dot(n, V), 0.02); float F = 0.02 + 0.98 * pow(1.0 - nv, 5.0); F = min(F, 0.62 + 0.2 * smoothstep(300.0, 2000.0, far));
	vec3 r = reflect(-V, n); r.y = abs(r.y); vec3 sk = mix(lin(lo), lin(hi), pow(clamp(r.y * 1.55, 0.0, 1.0), 0.55));
	vec2 q = vec2(p.x * turn.x + p.y * turn.y, -p.x * turn.y + p.y * turn.x); float d = shore(q.x) - q.y; float n1 = texture(noise_tex, q * 0.012).b; float n2 = texture(noise_tex, q * 0.09 + vec2(0.0, t * 0.01)).b;
	float shal = exp(-max(d, 0.0) / 46.0);
	vec3 deep = mix(vec3(0.010, 0.048, 0.072), vec3(0.030, 0.135, 0.135), shal * 0.9 + 0.12 * n1); deep += vec3(0.018, 0.066, 0.062) * a.b * (0.5 + n1);
	vec3 col = mix(deep, sk, F);
	vec3 H = normalize(V + sun_dir); float nh = max(dot(n, H), 0.0); float sp = pow(nh, mix(420.0, 90.0, smoothstep(100.0, 1500.0, far))) * mix(5.0, 1.6, smoothstep(100.0, 1500.0, far));
	col += sun_col * sp * (0.4 + 1.6 * b.b) * F * 2.4;
	// whitecaps far out, breakers rolling in, foam left on the sand
	float cap = smoothstep(0.80, 0.97, a.b * 0.72 + b.b * 0.40) * smoothstep(0.44, 0.60, n1) * step(60.0, d); 
	float ph = d / 13.0 + t * 0.16 + (n1 - 0.5) * 2.2; float roll = pow(1.0 - abs(fract(ph) - 0.5) * 2.0, 7.0) * smoothstep(52.0, 14.0, d + (n1 - 0.5) * 26.0);
	float wash = smoothstep(7.0 + 2.5 * sin(t * 0.5 + q.x * 0.05), 0.0, d) ; float foam = clamp(cap * 0.75 + roll * smoothstep(0.30, 0.62, n2 + 0.1) * 1.1 + wash * smoothstep(0.35, 0.7, n2 + 0.16), 0.0, 1.0);
	col = mix(col, vec3(0.80, 0.83, 0.85) * 0.9, foam * 0.85);
	ALBEDO = albedo_of(col); HAZE
}
"""
static func sea(S: Dictionary) -> ShaderMaterial:
	var m := _mat("sea", SEA % [Gfx.ALBEDO_GLSL, HEAD, ""], {"sea_tex": tex("sea"), "turn": Vector2(cos(TURN), sin(TURN)), "sun_dir": SUN.normalized(), "sun_col": Vector3(1.0, 0.86, 0.62)})
	m.set_shader_parameter("turn", Vector2(cos(TURN), sin(TURN))); m.set_shader_parameter("lo", Vector3(S.fog[0], S.fog[1], S.fog[2]) * 0.98); m.set_shader_parameter("hi", Vector3(0.235, 0.375, 0.585))
	return m

# ---------------- what is built ----------------
## one material for all that is solid (its colours and patterns are the corners' own, as an ArtKit's paint says them). `own`:
## the patterns go with the thing, not with the place it stands at (for what moves)
const SOLID := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx%s;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float own = 0.0; uniform vec3 lo = vec3(0.70, 0.78, 0.86); uniform vec3 hi = vec3(0.22, 0.36, 0.58);
varying vec3 wp; varying vec3 wn;
%s
%s
vec4 tri(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
void vertex() { if (own > 0.5) { wp = VERTEX; wn = NORMAL; } else { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); } }
float cov(float d, float hw) { float w = fwidth(d) + 1e-4; return clamp((hw + 0.5 * w - abs(d)) / w, 0.0, 1.0) * min(1.0, 2.0 * hw / w); }
float every(float x, float p) { return abs(fract(x / p + 0.5) - 0.5) * p; }
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float spec = 0.4; float h = 0.0;
	int pat = int(UV2.x + 0.5); float grp = UV2.y;
	float far = length(VERTEX); float nk = 1.0 - smoothstep(20.0, 70.0, far);
	vec3 n = normalize(wn); float side = 1.0 - smoothstep(0.35, 0.75, abs(n.y)); vec3 em = vec3(0.0);
	vec2 al = normalize(vec2(-n.z, n.x) + vec2(1e-5, 0.0)); float u = dot(wp.xz, al);       // (along the face)
	vec4 a = tri(wp * 0.045, n); vec4 b = tri(wp * 0.31, n); vec4 c = tri(wp * 2.1, n);
	float run = smoothstep(0.50, 0.76, texture(noise_tex, vec2(u * 0.11, wp.y * 0.007 + 0.3)).b * 0.55 + texture(noise_tex, vec2(u * 0.63 + 0.2, wp.y * 0.02)).b * 0.45) * side;
	if (pat == 1) {          // concrete: clouded, streaked by the rain, the joints of its forms
		base *= 0.84 + 0.18 * a.b + 0.2 * b.b + (c.b - 0.5) * 0.16 * nk; base = mix(base, base * vec3(0.60, 0.61, 0.59), run * 0.65);
		float jn = max(cov(every(wp.y, 2.4), 0.02), cov(every(u, 3.6), 0.02)) * side; base *= 1.0 - 0.35 * jn; h += (b.b - 0.5) * 0.02 + (c.b - 0.5) * 0.004;
	} else if (pat == 2) {   // painted steel, a little rust
		float r = smoothstep(0.60, 0.72, b.b * 0.65 + c.b * 0.35); base *= 0.86 + 0.28 * b.b; base = mix(base, lin(vec3(0.36, 0.245, 0.17)), r * 0.65); base = mix(base, base * 0.6, run * 0.3); metal *= 1.0 - r * 0.8; rough = mix(rough, 0.88, r);
	} else if (pat == 3) {   // corrugated sheet: its ribs, a joint each four metres, streaks and faded places
		float rb = sin(u * 25.13) * (1.0 - smoothstep(45.0, 130.0, far)); base *= 0.86 + 0.16 * a.b + 0.16 * b.b + rb * 0.10 * side; base = mix(base, base * vec3(0.60, 0.54, 0.49), run * 0.6);
		float jn = max(cov(every(wp.y, 4.2), 0.03), cov(every(u, 6.0), 0.03)) * side; base *= 1.0 - 0.4 * jn; h += rb * 0.012 * side;
	} else if (pat == 4) {   // a wall with a row of windows in it (grp: how wide each bay is); its glass has the sky in it
		float bay = max(grp, 1.0); float x = every(u, bay); float gl = 1.0 - cov(x, bay * 0.14); float mull = cov(every(u + bay * 0.5, bay), 0.035);
		vec3 wall = base * (0.84 + 0.18 * a.b + 0.2 * b.b); wall = mix(wall, wall * 0.62, run * 0.5);
		float id = fract(sin(floor(u / bay + 0.5) * 12.98 + floor(wp.y / 3.0) * 78.2) * 43758.5); vec3 room = vec3(0.022, 0.027, 0.031) * (0.7 + 1.3 * id); if (id > 0.72) room = vec3(0.20, 0.19, 0.165);
		vec3 r = reflect(-normalize(CAMERA_POSITION_WORLD - wp), n); float fr = 0.05 + 0.95 * pow(1.0 - clamp(dot(normalize(CAMERA_POSITION_WORLD - wp), n), 0.0, 1.0), 4.0);
		if (own < 0.5) em = mix(lin(lo), lin(hi), clamp(r.y * 1.8 + (b.b - 0.5) * 0.4, 0.0, 1.0)) * (fr + 0.10) * gl * (1.0 - mull) * 0.9;
		base = mix(wall, mix(room, vec3(0.5), mull), gl); rough = mix(0.9, 0.15, gl); spec = 0.5;
	} else if (pat == 5) {   // canvas
		base *= 0.86 + 0.28 * b.b + (c.b - 0.5) * 0.2 * nk; h += (b.b - 0.5) * 0.05; spec = 0.2;
	} else if (pat == 6) {   // sacking: its weave, stained, darker low down
		vec4 e = tri(wp * 1.1, n); float w = sin(u * 330.0) * sin((wp.y + wp.z * n.y) * 330.0); base *= 0.86 + (e.b - 0.5) * 0.7 + w * 0.06 * nk; h += w * 0.0010 * nk + (e.b - 0.5) * 0.012; spec = 0.12;
	} else if (pat == 7) {   // turf laid over earth
		base = mix(base, lin(vec3(0.52, 0.49, 0.30)), smoothstep(0.5, 0.72, b.b * 0.6 + a.b * 0.4) * 0.6); base *= 0.68 + 0.42 * b.b + 0.24 * c.b; h += (b.b - 0.5) * 0.12 + (c.b - 0.5) * 0.03; spec = 0.12;
	} else if (pat == 8) {   // burnt: soot over what it was, ash, the red of scaled iron
		float k = smoothstep(0.30, 0.62, a.b * 0.35 + b.b * 0.45 + c.b * 0.2); base = mix(base * 0.35, vec3(0.016, 0.0145, 0.0135), k); base = mix(base, lin(vec3(0.37, 0.25, 0.18)) * 0.7, smoothstep(0.60, 0.74, b.g * 0.4 + c.b * 0.6) * 0.5); base = mix(base, vec3(0.20, 0.195, 0.19), smoothstep(0.66, 0.80, b.b) * smoothstep(0.2, 0.8, n.y) * 0.6);
		rough = 0.95; metal = 0.0; spec = 0.15; h += (b.b - 0.5) * 0.06 + (c.b - 0.5) * 0.02;
	} else if (pat == 9) {   // glass, tinted, the sky in it
		vec3 r = reflect(-normalize(CAMERA_POSITION_WORLD - wp), n); float fr = 0.05 + 0.95 * pow(1.0 - clamp(dot(normalize(CAMERA_POSITION_WORLD - wp), n), 0.0, 1.0), 4.0);
		if (own < 0.5) em = mix(lin(lo), lin(hi), clamp(r.y * 1.8, 0.0, 1.0)) * (fr + 0.12); rough = 0.07; spec = 0.6;
	} else if (pat == 10) {  // boards lying along z: their grain, worn grey, muddy
		float bd = floor(wp.x * 2.0 + 0.5); vec4 g = texture(noise_tex, vec2(wp.x * 2.6 + bd * 0.37, wp.z * 0.16 + bd * 0.71)); vec4 g2 = texture(noise_tex, vec2(wp.x * 9.0, wp.z * 0.5 + bd)); base *= 0.66 + 0.40 * g.b + 0.26 * g2.b; base = mix(base, lin(vec3(0.47, 0.40, 0.30)), smoothstep(0.50, 0.72, c.b * 0.5 + b.b * 0.5) * 0.6); h += (g2.b - 0.5) * 0.003; spec = 0.15;
	} else if (pat == 11) {  // an aeroplane's skin (grp: 0 its body, 1 a wing, 2 its fin, 3 a tailplane): two greys in soft patches, the joints of its panels, what has run back from them, soot behind
		vec3 q = wp; float x = abs(q.x); float y = q.y - 1.62; int part = int(grp + 0.5); bool body = part == 0; bool fin = part == 2; bool tail = part == 3; float across = body || fin ? y : x;
		float pz = (q.z + float(part) * 2.3) * 1.35; float pa = across * 1.6 + float(part) * 1.9; float pt = sin(pz * 1.02 + 1.35 * sin(pa * 1.9 + 0.7)) + sin(pa * 2.2 + 1.7 * sin(pz * 0.68 + 2.0)) + 0.45 * sin(pz * 2.3 - pa * 1.6); base = mix(base, base * vec3(0.60, 0.64, 0.69), smoothstep(-0.07, 0.07, pt + 0.12) * (fin ? 1.0 : smoothstep(-0.75, -0.30, n.y)));
		float j = 0.0; float fine = 0.0030;
		if (body) { j = max(cov(every(q.z + 0.30, 1.30), fine), max(cov(y - 0.285, fine), cov(y + 0.285, fine)) * step(q.z, 5.1)); j = max(j, cov(every(q.z + 0.95, 1.30), fine) * step(abs(y), 0.285) * 0.8); j = max(j, cov(q.x, fine) * step(0.5, n.y) * step(q.z, 0.0)); }
		else {
			float s = fin ? clamp((y - 0.55) / 1.90, 0.0, 1.0) : (tail ? clamp((x - 0.74) / 1.41, 0.0, 1.0) : clamp((x - 0.80) / 3.20, 0.0, 1.0)); vec4 w = fin ? vec4(-2.70, -5.05, 3.30, 1.15) : (tail ? vec4(-4.55, -5.90, 1.95, 0.80) : vec4(1.05, -0.75, 3.45, 0.95));
			float d = mix(w.x, w.y, s) - q.z; float ch = mix(w.z, w.w, s); float hinge = tail ? 9.0 : 0.735; j = max(cov(d - hinge * ch, 0.0075), cov(d - 0.135 * ch, 0.0045) * (part == 1 ? 1.0 : 0.0)); j = max(j, cov(every(across - (fin ? 0.55 : 0.80), fin ? 0.475 : 0.64), fine) * step(d, hinge * ch) * 0.9); j = max(j, cov(d - 0.42 * ch, fine) * 0.7);
		}
		float back = smoothstep(0.50, 0.78, texture(noise_tex, vec2(q.z * 0.045, across * 1.7 + 0.2)).b * 0.6 + texture(noise_tex, vec2(q.z * 0.16 + 0.5, across * 5.1)).b * 0.4); base *= (0.93 + 0.09 * a.b + 0.06 * b.b) * (1.0 - 0.20 * back); base *= 1.0 - 0.60 * j; h -= j * 0.0022;
		if (body) { base = mix(base, base * vec3(0.40, 0.37, 0.34), smoothstep(-4.9, -6.4, q.z) * 0.85); base = mix(base, base * vec3(0.55, 0.52, 0.48), smoothstep(0.55, 0.74, b.b * 0.6 + c.b * 0.4) * smoothstep(-0.25, -0.50, y) * 0.6); }
		rough = clamp(0.40 + 0.18 * b.b + 0.14 * back, 0.0, 1.0); metal = 0.12; spec = 0.45;
	} else if (pat == 12) {  // the air force's mark (UV: across and up from its middle, in its disc's radius)
		vec2 q = UV; float r = length(q); float w = fwidth(r) + 1e-4; metal = 0.0; rough = 0.55; vec3 blue = lin(vec3(0.125, 0.235, 0.455)); vec3 red = lin(vec3(0.745, 0.165, 0.160)); vec3 white = lin(vec3(0.905, 0.905, 0.885));
		if (r <= 1.0) {
			vec2 t = mat2(vec2(0.832, 0.555), vec2(-0.555, 0.832)) * q / 0.66; float up = max(t.y, 0.5 - length(t - vec2(-0.5, 0.0))); up = min(up, length(t - vec2(0.5, 0.0)) - 0.5); float e = fwidth(t.y) + 1e-4;
			base = mix(mix(blue, red, smoothstep(-e, e, up)), white, smoothstep(0.66 - w, 0.66 + w, r)); base = mix(base, blue, smoothstep(0.88 - w, 0.88 + w, r));
		} else { float e = fwidth(q.y) + 1e-4; float o = max(abs(q.y) - 0.225, abs(q.x) - 1.875); base = mix(white, blue, smoothstep(-e, e, o)); base = mix(red, base, smoothstep(0.075 - e, 0.075 + e, abs(q.y))); base = mix(base, blue, smoothstep(1.875 - e, 1.875 + e, abs(q.x))); }
		base *= 0.90 + 0.10 * b.b;
	} else { base *= 0.90 + 0.12 * a.b + 0.10 * b.b + (c.b - 0.5) * 0.10 * nk; base = mix(base, base * 0.68, run * 0.35 * (1.0 - own)); }
	base *= 0.72 + 0.28 * smoothstep(-0.05, 0.5, n.y + 0.6);
	if (own < 0.5) base *= 1.0 - 0.35 * exp(-max(wp.y, 0.0) * 1.3) * side * step(wp.y, 9.0);       // (what is near the ground gets less of the sky)
	NORMAL = bumped(NORMAL, VERTEX, h, nk);
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; EMISSION = albedo_of(em); HAZE
}
"""
static func solid(own := false, two := false) -> ShaderMaterial:
	var m := _mat("solid%s%s" % [own, two], SOLID % [", cull_disabled" if two else "", Gfx.ALBEDO_GLSL, HEAD + BUMP], {"own": 1.0 if own else 0.0})
	return m

# ---------------- trees ----------------
## the painted trees (trees.py): each a card that turns to you about its trunk, lit afresh from the way its needles face.
## Its custom: which of the six (x), how light or yellow (y), mirrored or not (z)
const TREE := """
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, specular_disabled;
uniform sampler2D tree_tex : filter_linear_mipmap, repeat_disable;
varying vec3 cs; varying vec3 rt; varying vec3 fw;
%s
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec3 to = CAMERA_POSITION_WORLD - o; to.y = 0.0; to = normalize(to + vec3(1e-5)); vec3 r = vec3(to.z, 0.0, -to.x);
	float s = length(MODEL_MATRIX[1].xyz); vec3 w = o + (r * VERTEX.x + vec3(0.0, 1.0, 0.0) * VERTEX.y) * s;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz; NORMAL = (VIEW_MATRIX * vec4(to, 0.0)).xyz; cs = INSTANCE_CUSTOM.xyz; rt = r; fw = to;
}
void fragment() {
	float x = cs.z > 0.5 ? 1.0 - UV.x : UV.x; vec2 t = vec2((floor(cs.x + 0.5) + clamp(x, 0.01, 0.99)) / 6.0, UV.y * 0.5);
	vec4 c = texture(tree_tex, t); float lod = max(0.0, log2(max(length(dFdx(UV) * vec2(256.0, 512.0)), length(dFdy(UV) * vec2(256.0, 512.0)))));
	vec3 n = texture(tree_tex, t + vec2(0.0, 0.5)).rgb * 2.0 - 1.0; if (cs.z > 0.5) n.x = -n.x;
	NORMAL = normalize((VIEW_MATRIX * vec4(rt * n.x + vec3(0.0, 1.0, 0.0) * n.y + fw * max(n.z, 0.05), 0.0)).xyz);
	ALBEDO = albedo_of(lin(c.rgb) * mix(vec3(0.80, 0.90, 0.86), vec3(1.30, 1.18, 0.86), cs.y)); ROUGHNESS = 1.0;
	ALPHA = clamp(c.a * (1.0 + lod * 0.28), 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = 0.42; HAZE
}
"""
static func trees() -> ShaderMaterial: return _mat("trees", TREE % [Gfx.ALBEDO_GLSL, HEAD], {"tree_tex": tex("trees")})
## a card 1 high and half as wide, standing on its foot
static func card() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.25, -0.012, 0), Vector3(0.25, -0.012, 0), Vector3(0.25, 0.988, 0), Vector3(-0.25, 0.988, 0)]); a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

# ---------------- shapes ----------------
## a filled sandbag lying along x: slumped, its ends gathered, a seam along its side (plain: as it is seen from further off)
static func bag(plain := false) -> ArrayMesh:
	if _bag[int(plain)] != null: return _bag[int(plain)]
	var k := ArtKit.new(); k.paint(Color("a08d68"), 0.0, 0.95, SACK); var rings: Array = []; var L := 0.30; var n := 8 if plain else 14; var m := 6 if plain else 12
	for i in m + 1:
		var t := -1.0 + 2.0 * i / m; var e := pow(maxf(0.0, 1.0 - pow(absf(t), 3.6)), 0.5); var ring := PackedVector3Array()
		for j in n:
			var a := TAU * j / n; var c := cos(a); var s := sin(a); var y := signf(s) * pow(absf(s), 0.72) * 0.088 * (0.32 + 0.68 * e); var z := signf(c) * pow(absf(c), 0.80) * 0.172 * (0.50 + 0.50 * e)
			if absf(t) > 0.9: y *= 0.55
			y -= 0.012 * (1.0 - t * t) * (1.0 if s < 0.0 else -0.5); ring.push_back(Vector3(t * L, y + 0.088, z))
		rings.push_back(ring)
	k.grid(rings); k.cap(rings[0], Vector3(0, 0.09, 0)); k.cap(rings[m], Vector3(0, 0.09, 0))
	_bag[int(plain)] = k.mesh(); return _bag[int(plain)]
