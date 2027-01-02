class_name MarchArt
## What the march north (최종장3, (다음 버전)) is painted with: the ground with its road, the trees near and far, the rocks, the river and
## the sky of each of its seven stretches. The pictures are made by tools/march (photographed surfaces and twigs: Poly Haven, CC0).
const DIR := "res://art/march/"
## the ground's surfaces, in the order they lie in the picture (tools/march/ground.py), and how rough each is
const LEAVES := 0; const MOSSY := 1; const EARTH := 2; const TRAIL := 3; const PEBBLES := 4; const GRAVEL := 5; const MUD := 6; const SAND := 7; const DIRT := 8; const SNOW := 9; const TROD := 10; const ROCK := 11; const CLIFF := 12; const MEADOW := 13; const CRAGS := 14; const MIRE := 15
## ...and its mean colour in light (linear), by which the tints of LOOK are reckoned: there a surface is given the colour it is to have
const MEAN := [[0.194, 0.107, 0.0472], [0.212, 0.182, 0.0887], [0.141, 0.102, 0.0591], [0.241, 0.183, 0.124], [0.202, 0.174, 0.141], [0.229, 0.198, 0.155], [0.0706, 0.0564, 0.0372], [0.274, 0.153, 0.0717], [0.199, 0.123, 0.0706], [0.837, 0.837, 0.836], [0.737, 0.737, 0.736], [0.222, 0.140, 0.0805], [0.206, 0.0897, 0.033], [0.127, 0.0931, 0.0195], [0.153, 0.110, 0.0459], [0.083, 0.0661, 0.0433]]
## how much of a picture's own hues is kept
const HUES := 0.45
const ROUGH := [0.76, 0.94, 0.90, 0.72, 0.62, 0.80, 0.90, 0.86, 0.86, 0.66, 0.70, 0.82, 0.86, 0.88, 0.86, 0.58]
## of each stretch. Light and air as World's stages have them (fog: the haze's colour as shown; density; hemi: light from above and below;
## moon: the sun or the moon; its way comes from the land's own file, as its baked shadows do). glow: what the haze has of the sun when
## one looks towards it, and how narrow that is; mist: what lies low: how high it reaches over the road, how much thicker it is there.
## a, b: the ground's two surfaces (which, how many metres a picture is wide), r: the road's, c: where it is too steep for earth,
## v: what grows along the edges; ta, tb, tr, tc, tv: the colour each is to come to (linear; taken from what films of such places show); has: what its shader is made with
const LOOK := {
	"pine": {"sky": 1, "gain": 1.22, "fog": [0.600, 0.640, 0.655], "density": 0.0052, "glow": [0.93, 0.88, 0.76, 5.0], "mist": [10.0, 0.0040], "hemi": ["cfdbe2", "767062", 1.28], "moon": ["ffe0b4", 3.0], "exposure": 1.0, "disc": 0.35, "shadowFar": 110.0,
		"a": [LEAVES, 2.3], "b": [MOSSY, 2.6], "r": [DIRT, 2.9], "c": [ROCK, 5.0], "v": [MOSSY, 2.2], "ta": [0.110, 0.094, 0.074], "tb": [0.084, 0.090, 0.056], "tr": [0.215, 0.188, 0.150], "tc": [0.140, 0.128, 0.112], "tv": [0.088, 0.090, 0.056], "strip": 0.55, "has": []},
	"river": {"sky": 2, "gain": 1.36, "mute": 0.30, "fog": [0.640, 0.690, 0.740], "density": 0.00060, "glow": [0.86, 0.88, 0.90, 4.0], "mist": [0.0, 0.0], "hemi": ["c2d4ea", "6e6c56", 0.86], "moon": ["fff0d6", 2.9], "exposure": 0.95, "disc": 1.0, "shadowFar": 120.0,
		"a": [MEADOW, 9.0], "b": [PEBBLES, 2.1], "r": [PEBBLES, 2.4], "c": [CRAGS, 14.0], "v": [MOSSY, 2.4], "ta": [0.062, 0.073, 0.034], "tb": [0.195, 0.186, 0.162], "tr": [0.205, 0.188, 0.157], "tc": [0.105, 0.106, 0.084], "tv": [0.072, 0.082, 0.038], "strip": 0.35, "has": ["STREAM"]},
	"pass": {"sky": 3, "gain": 1.12, "fog": [0.690, 0.655, 0.595], "density": 0.00066, "glow": [1.0, 0.86, 0.58, 6.0], "mist": [0.0, 0.0], "hemi": ["b4c0d6", "7a6852", 0.74], "moon": ["ffd092", 3.3], "exposure": 0.95, "disc": 1.0, "shadowFar": 120.0,
		"a": [MEADOW, 9.0], "b": [GRAVEL, 2.4], "r": [DIRT, 2.8], "c": [ROCK, 5.0], "v": [MOSSY, 2.4], "ta": [0.098, 0.088, 0.050], "tb": [0.125, 0.110, 0.086], "tr": [0.158, 0.137, 0.108], "tc": [0.128, 0.110, 0.088], "tv": [0.104, 0.092, 0.050], "strip": 0.25, "has": ["CRAGGY"]},
	"sand": {"sky": 4, "gain": 1.02, "fog": [0.590, 0.430, 0.370], "density": 0.00070, "glow": [1.0, 0.72, 0.40, 5.0], "mist": [6.0, 0.0012], "hemi": ["c0a4a4", "a8764e", 1.02], "moon": ["ffae66", 3.6], "exposure": 1.0, "disc": 1.0, "shadowFar": 110.0,
		"a": [SAND, 2.6], "b": [SAND, 5.0], "r": [SAND, 2.0], "c": [CLIFF, 9.0], "v": [SAND, 2.0], "ta": [0.500, 0.322, 0.190], "tb": [0.540, 0.332, 0.178], "tr": [0.440, 0.296, 0.186], "tc": [0.350, 0.216, 0.134], "tv": [0.480, 0.312, 0.186], "strip": 0.0, "has": ["DUNES", "CRAGGY"]},
	"night": {"sky": 5, "gain": 0.60, "fog": [0.085, 0.112, 0.130], "density": 0.00150, "glow": [0.130, 0.160, 0.185, 3.0], "mist": [7.0, 0.0030], "hemi": ["4c6672", "24282c", 1.10], "moon": ["b4cbe6", 1.05], "exposure": 1.0, "disc": 1.0, "shadowFar": 90.0,
		"a": [LEAVES, 2.3], "b": [MOSSY, 2.6], "r": [DIRT, 2.6], "c": [ROCK, 5.0], "v": [MOSSY, 2.2], "ta": [0.100, 0.088, 0.070], "tb": [0.072, 0.078, 0.048], "tr": [0.180, 0.164, 0.140], "tc": [0.140, 0.130, 0.120], "tv": [0.078, 0.082, 0.050], "strip": 0.4, "has": ["WET", "NIGHT"]},
	"mud": {"sky": 6, "gain": 1.26, "fog": [0.560, 0.585, 0.580], "density": 0.0029, "glow": [0.62, 0.64, 0.62, 2.0], "mist": [22.0, 0.0022], "hemi": ["c6ced0", "706c60", 1.62], "moon": ["e6e4da", 0.80], "exposure": 1.0, "disc": 0.0, "shadowFar": 90.0,
		"a": [EARTH, 2.8], "b": [MOSSY, 2.6], "r": [MIRE, 2.4], "c": [ROCK, 5.0], "v": [MOSSY, 2.2], "ta": [0.100, 0.085, 0.064], "tb": [0.060, 0.070, 0.038], "tr": [0.128, 0.104, 0.077], "tc": [0.090, 0.088, 0.080], "tv": [0.060, 0.072, 0.038], "strip": 0.3, "has": ["WET", "RAIN"]},
	"snow": {"sky": 7, "gain": 1.24, "fog": [0.700, 0.730, 0.765], "density": 0.00105, "glow": [1.0, 0.92, 0.80, 4.0], "mist": [14.0, 0.0008], "hemi": ["c4d2ea", "8c96a6", 0.60], "moon": ["ffe3bf", 1.75], "exposure": 0.92, "disc": 0.5, "shadowFar": 110.0,
		"a": [SNOW, 3.4], "b": [TROD, 2.4], "r": [TROD, 2.2], "c": [ROCK, 5.0], "v": [SNOW, 2.6], "ta": [0.735, 0.765, 0.815], "tb": [0.690, 0.722, 0.780], "tr": [0.455, 0.450, 0.448], "tc": [0.112, 0.117, 0.127], "tv": [0.720, 0.750, 0.800], "strip": 0.5, "has": ["SNOWY", "CRAGGY"]},
}
## the green of it: how much of its colour the leaves keep, and what they are tinted with
const PALE := {"pine": [0.62, Vector3(1.02, 1.0, 1.02)], "river": [0.66, Vector3(0.92, 0.94, 0.92)], "pass": [0.62, Vector3(1.04, 1.0, 0.90)], "sand": [0.50, Vector3(1.15, 0.98, 0.84)], "night": [0.5, Vector3(0.94, 0.98, 1.02)], "mud": [0.58, Vector3(0.92, 0.96, 0.96)], "snow": [0.50, Vector3(0.80, 0.86, 0.90)]}
static var _m := {}; static var _n := {}

static func forget() -> void: _m.clear(); _n.clear()
static func pic(k: String) -> Texture2D: return load(DIR + k + ".webp") if k.begins_with("sky") else Gfx.pic(DIR + k + ".webp")
## the ground's sheets: sixteen pictures in one (an array of them: no one of them bleeds into the next)
static func sheet(k: String) -> TextureLayered: return load(DIR + k + ("_s.webp" if Gfx.light_pics else ".webp"))
static func _mat(name: String, code: String, set := {}) -> ShaderMaterial:
	if not _m.has(name):
		var sh := Shader.new(); sh.code = code; var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
		for k: String in set: m.set_shader_parameter(k, set[k])
		_m[name] = m
	return _m[name]

# ---------------- what all of them know of the land ----------------
## the heights, as MarchLand reads them: two bytes a place. near: 1024 x 1024 every 2.5 m; far: 512 x 512 every 20 m
const LAND_GLSL := """
uniform sampler2D near_h : filter_nearest, repeat_disable; uniform sampler2D far_h : filter_nearest, repeat_disable; uniform sampler2D way_tex : filter_nearest, repeat_disable;
uniform sampler2D mask_tex : filter_linear, repeat_disable; uniform sampler2D wide_tex : filter_linear, repeat_disable;
uniform vec4 lift = vec4(0.0, 0.03125, 0.0, 0.0417); uniform vec4 form = vec4(0.05, 0.05, 0.1, 0.05); uniform float wide = 2.7; uniform vec3 eye;
float tn(ivec2 p) { return lift.x + dot(texelFetch(near_h, clamp(p, ivec2(0), ivec2(1023)), 0).rg, vec2(65280.0, 255.0)) * lift.y; }
float tf(ivec2 p) { return lift.z + dot(texelFetch(far_h, clamp(p, ivec2(0), ivec2(511)), 0).rg, vec2(65280.0, 255.0)) * lift.w; }
float near_at(vec2 p) { vec2 q = (p + 1280.0) * 0.4 - 0.5; ivec2 i = ivec2(floor(q)); vec2 f = fract(q); return mix(mix(tn(i), tn(i + ivec2(1, 0)), f.x), mix(tn(i + ivec2(0, 1)), tn(i + ivec2(1, 1)), f.x), f.y); }
float far_at(vec2 p) { vec2 q = (p + 5120.0) * 0.05 - 0.5; ivec2 i = ivec2(floor(q)); vec2 f = fract(q); return mix(mix(tf(i), tf(i + ivec2(1, 0)), f.x), mix(tf(i + ivec2(0, 1)), tf(i + ivec2(1, 1)), f.x), f.y); }
float seam(vec2 p) { return smoothstep(1170.0, 1265.0, max(abs(p.x), abs(p.y))); }
float land(vec2 p) { float k = seam(p); float h = 0.0; if (k < 1.0) h = near_at(p); if (k > 0.0) h = mix(h, far_at(p), k); return h; }
// metres right of the road's middle, metres along it (1000: away from it)
vec2 way_at(vec2 p) {
	vec2 q = (p + 1280.0) * 0.4 - 0.5; ivec2 i = ivec2(floor(q)); vec2 f = fract(q); if (min(i.x, i.y) < 0 || max(i.x, i.y) > 1022) return vec2(1000.0, 0.0);
	vec2 a = texelFetch(way_tex, i, 0).rg; vec2 b = texelFetch(way_tex, i + ivec2(1, 0), 0).rg; vec2 c = texelFetch(way_tex, i + ivec2(0, 1), 0).rg; vec2 d = texelFetch(way_tex, i + ivec2(1, 1), 0).rg;
	if (max(max(a.x, b.x), max(c.x, d.x)) > 900.0) return vec2(1000.0, 0.0);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
float ruts(float u, float s) {
	float a = abs(u); float r = (a - 0.915) / 0.27; float b = (a - wide - 0.1) / 0.42; float d = (a - wide - 1.15) / 0.50; float w = 0.5 + 0.28 * sin(s * 0.211) + 0.22 * sin(s * 0.083 + 1.0);
	return -form.x * (0.55 + 0.9 * w) * exp(-r * r) + form.y * exp(-b * b) - form.z * exp(-d * d);
}
float uneven(vec2 p) { return form.w * (sin(p.x * 1.31 + 1.7 * sin(p.y * 0.47)) * sin(p.y * 1.13 + 1.3 * sin(p.x * 0.61)) + 0.6 * sin(p.x * 0.37 + p.y * 0.29)); }
float on_road(float u) { return 1.0 - smoothstep(wide - 0.3, wide + 1.2, abs(u)); }
// of the light: the sun past the hills, the sun through the trees, the open sky, the share of the ground's second surface
vec4 mask_at(vec2 p) { return textureLod(mask_tex, (p + 1280.0) / 2560.0, 0.0); }
vec4 wide_at(vec2 p) { return textureLod(wide_tex, (p + 5120.0) / 10240.0, 0.0); }
"""
## rock where it is steep: it breaks along its layers into ledges, and across them into blocks (metres up or down from the smooth land; how:
## how steep it is there). Only what is seen: nothing stands or drives there
const CRAG_GLSL := """
float crag_of(float h, float a, float b, float st) { return st * ((a - 0.5) * 2.0 + (b - 0.5) * 0.75 + 0.30 * smoothstep(0.34, 0.66, a * 0.4 + b * 0.6) * sin(h * 1.7 + a * 15.0 + b * 3.0) + 0.10 * sin(h * 5.3 + b * 12.0 + a * 5.0)); }
float steepness(vec2 g) { return smoothstep(0.55, 1.05, length(g)); }
"""
## the slope of it, smooth from one place to the next (for its light)
const SLOPE_GLSL := """
vec2 slope_near(vec2 p) {
	vec2 q = (p + 1280.0) * 0.4 - 0.5; ivec2 i = ivec2(floor(q)); vec2 f = fract(q); float d = tn(i); float e = tn(i + ivec2(1, 0)); float j = tn(i + ivec2(0, 1)); float k = tn(i + ivec2(1, 1));
	vec2 a = vec2(e - tn(i + ivec2(-1, 0)), j - tn(i + ivec2(0, -1))); vec2 b = vec2(tn(i + ivec2(2, 0)) - d, k - tn(i + ivec2(1, -1)));
	vec2 c = vec2(k - tn(i + ivec2(-1, 1)), tn(i + ivec2(0, 2)) - d); vec2 g = vec2(tn(i + ivec2(2, 1)) - j, tn(i + ivec2(1, 2)) - e);
	return mix(mix(a, b, f.x), mix(c, g, f.x), f.y) * 0.2;
}
vec2 slope_far(vec2 p) {
	vec2 q = (p + 5120.0) * 0.05 - 0.5; ivec2 i = ivec2(floor(q)); vec2 f = fract(q); float d = tf(i); float e = tf(i + ivec2(1, 0)); float j = tf(i + ivec2(0, 1)); float k = tf(i + ivec2(1, 1));
	vec2 a = vec2(e - tf(i + ivec2(-1, 0)), j - tf(i + ivec2(0, -1))); vec2 b = vec2(tf(i + ivec2(2, 0)) - d, k - tf(i + ivec2(1, -1)));
	vec2 c = vec2(k - tf(i + ivec2(-1, 1)), tf(i + ivec2(0, 2)) - d); vec2 g = vec2(tf(i + ivec2(2, 1)) - j, tf(i + ivec2(1, 2)) - e);
	return mix(mix(a, b, f.x), mix(c, g, f.x), f.y) * 0.025;
}
"""
## the sky's picture, as it is shown (tools/march/sky.py: two halves one over the other)
const PAINTED := """
uniform sampler2D sky_tex : filter_linear, repeat_disable; uniform float gain = 1.0; uniform float mute = 0.0;
vec3 painted(vec3 d) {
	float az = atan(d.x, -d.z) * 57.29578; float el = asin(clamp(d.y, -1.0, 1.0)) * 57.29578; float v = 1.0 - pow(clamp((el + 2.0) / 92.0, 0.0, 1.0), 0.7);
	float u = (az + 90.0) / 180.0; float half_ = 0.0; if (u >= 1.0) { u -= 1.0; half_ = 0.5; } else if (u < 0.0) { u += 1.0; half_ = 0.5; }
	vec3 c = textureLod(sky_tex, vec2(clamp(u, 0.0002, 0.9998), clamp(v, 0.001, 0.999) * 0.5 + half_), 0.0).rgb * gain; return mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))), mute);
}
"""
## how the sun (and the lamps) light what is rough: what the land keeps off is baked (v_sun), what stands near casts its own. occ: the open sky
const LIT := "varying float v_sun; varying float occ; varying float f0;\n"
const LIGHT := """
void light() {
	float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0); float o = 1.0;
	if (SPECULAR_AMOUNT < 0.001) o = occ; else if (LIGHT_IS_DIRECTIONAL) o = v_sun;
	DIFFUSE_LIGHT += nl * ATTENUATION * LIGHT_COLOR * o / PI;
	if (SPECULAR_AMOUNT > 0.0 && nl > 0.0 && f0 > 0.0) {
		vec3 h = normalize(VIEW + LIGHT); float nh = clamp(dot(NORMAL, h), 0.0, 1.0); float lh = clamp(dot(LIGHT, h), 0.0, 1.0); float nv = max(abs(dot(NORMAL, VIEW)), 1e-3);
		float a = max(ROUGHNESS * ROUGHNESS, 0.0025); float d = (nh * a * a - nh) * nh + 1.0; float F = f0 + (max(1.0 - ROUGHNESS, f0) - f0) * pow(1.0 - lh, 5.0);
		SPECULAR_LIGHT += F * (nl * (a * a / (PI * d * d)) * (0.5 / max(mix(2.0 * nl * nv, nl + nv, a), 1e-4))) * ATTENUATION * LIGHT_COLOR * SPECULAR_AMOUNT * o;
	}
}
"""
const DITHER := """
float grain(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
// how much there must be of a leaf for it to be drawn. Near by: nearly half. Further off a point of the picture is many needles and the gaps
// between them at once, and all of it was there or none: whole boughs became plates. So by chance then, each point its own (it lies on the
// picture, not on the screen: it does not crawl)
float chance(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float cut(vec2 px, float lod) { float a = floor(lod); float h = mix(chance(floor(px / exp2(a))), chance(floor(px / exp2(a + 1.0)) + 0.37), fract(lod)); return mix(0.42, 0.10 + 0.80 * h, clamp((lod - 0.4) / 1.4, 0.0, 1.0)); }
float shade_of(vec4 m, float y) { return mix(smoothstep(0.04, 0.80, m.g), 1.0, smoothstep(0.30, 0.72, y)); }      // the sun on a tree at a share y of its height: under the crowns only what comes through them
"""

# ---------------- the ground ----------------
## rings round the one who looks, each of cells twice as wide as the one inside it (MarchView): a ring's outer corners slide onto the next
## ring's as they come to its edge, so that there is no seam. UV.x: the width of a cell; UV2: which corners stand on the inner ring's edge
const GROUND := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
%s
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray ground_tex : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2DArray ground_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 la; uniform vec2 lb; uniform vec2 lr; uniform vec2 lc; uniform vec2 lv; uniform vec3 ta[2]; uniform vec3 tb[2]; uniform vec3 tr[2]; uniform vec3 tc[2]; uniform vec3 tv[2]; uniform vec4 rough_; uniform float strip = 0.4;
uniform vec2 canopy = vec2(430.0, 620.0); uniform float shade_far = 100.0; uniform float cells = 128.0; uniform float fine = 1.0; uniform vec3 woods_col = vec3(0.05, 0.075, 0.03); uniform vec3 woods_col2 = vec3(0.08, 0.10, 0.035);
uniform vec3 puffs[12];     // (where wheels throw up dust or water just now: not drawn here)
varying vec3 wp; varying float high;
%s
%s
%s
void vertex() {
	float c = UV.x; vec2 mid = MODEL_MATRIX[3].xz; vec2 p = mid + VERTEX.xz;
	vec2 core = floor(eye.xz / c) * c; if (abs(UV2.x) > 0.5) p.x = core.x + UV2.x * c * cells * 0.25; if (abs(UV2.y) > 0.5) p.y = core.y + UV2.y * c * cells * 0.25;
	vec2 r = abs(p - mid) / (c * cells * 0.5); float m = smoothstep(0.72, 0.94, max(r.x, r.y)); p -= mod(floor(p / c + 0.5), 2.0) * c * m;
	float far = distance(p, eye.xz); float h = land(p); high = 0.0;
	if (c < 2.1) { vec2 w = way_at(p); float k = 1.0 - smoothstep(30.0, 70.0, far); if (abs(w.x) < 8.0) h += ruts(w.x, w.y) * k; h += uneven(p) * (1.0 - 0.72 * on_road(w.x)) * k; }
#ifdef CRAGGY
	if (c < 4.1 && far < 420.0) { vec2 g = slope_near(p); float st = steepness(g) * (1.0 - smoothstep(260.0, 400.0, far)) * smoothstep(wide + 0.9, wide + 3.0, abs(way_at(p).x)); if (st > 0.0) h += crag_of(h, textureLod(noise_tex, p * 0.027 + 0.31, 0.0).b, textureLod(noise_tex, p * 0.19 + 0.7, 0.0).b, st); }
#endif
	if (c > 3.0) { float d = smoothstep(0.10, 0.42, wide_at(p).g) * smoothstep(canopy.x, canopy.y, far); high = d; h += d * (8.0 + 7.0 * textureLod(noise_tex, p * 0.0137, 0.0).b); }
	wp = vec3(p.x, h, p.y); VERTEX = wp - MODEL_MATRIX[3].xyz; NORMAL = vec3(0.0, 1.0, 0.0);
}
vec4 lay(vec2 id, vec2 p, vec2 dx, vec2 dy, float more, out vec2 bump) {
	float s = id.y * more; vec3 q = vec3(p / s, id.x); vec4 c; c.rgb = lin(textureGrad(ground_tex, q, dx / s, dy / s).rgb); vec3 t = textureGrad(ground_nrm, q, dx / s, dy / s).rgb; bump = t.rg * 2.0 - 1.0; c.a = t.b; return c;
}
// a surface's own colour brought to the one it is to have: what is light and dark in it stays, of its hues a half (all of them: grey stones in the
// grass came out blue when the grass was made green)
vec3 hue(vec3 c, vec3 t[2]) { return t[0] * dot(c, vec3(0.2126, 0.7152, 0.0722)) + t[1] * c; }
vec3 tone(vec2 id, vec2 p, vec2 dx, vec2 dy, float more) { float s = id.y * more; return lin(textureGrad(ground_tex, vec3(p / s, id.x), dx / s, dy / s).rgb); }
// one surface, seen near by with its relief and from further off at a wider scale, turned, so that it does not repeat
vec4 spread(vec2 id, vec2 p, vec2 dx, vec2 dy, float far, float n, out vec2 bump) {
	vec4 c = lay(id, p, dx, dy, 1.0, bump); mat2 T = mat2(vec2(0.829, 0.559), vec2(-0.559, 0.829)); vec3 w = tone(id, T * p + 7.3, T * dx, T * dy, 5.3);
	float k = clamp(0.30 + 0.25 * n + smoothstep(8.0, 70.0, far) * 0.5, 0.0, 0.92); c.rgb = mix(c.rgb, w, k); bump *= 1.0 - 0.6 * k; return c;
}
void over(inout vec4 c, inout vec2 b, inout float r, vec4 c2, vec2 b2, float r2, float w) { float k = smoothstep(0.34, 0.66, w + (c2.a - c.a) * 1.1 * w * (1.0 - w) * 2.0); c = mix(c, c2, k); b = mix(b, b2, k); r = mix(r, r2, k); }
void fragment() {
	vec2 p = wp.xz; vec3 to = wp - CAMERA_POSITION_WORLD; float far = length(to); vec2 dx = dFdx(p); vec2 dy = dFdy(p); float kf = seam(p);
	vec2 g = vec2(0.0); if (kf < 1.0) g = slope_near(p); if (kf > 0.0) g = mix(g, slope_far(p), kf);
	vec4 n0 = texture(noise_tex, p * 0.0043); vec4 n1 = texture(noise_tex, p * 0.027 + 0.31); vec4 n2 = texture(noise_tex, p * 0.19 + 0.7); vec4 n3 = texture(noise_tex, p * 1.37);
	vec4 mk = mask_at(p); vec4 wd = wide_at(p); mk = mix(mk, vec4(wd.r, 1.0, wd.b, 0.25), kf); float nk = 1.0 - smoothstep(20.0, 75.0, far); float second = mk.a;
	vec2 us = kf < 1.0 && far < 900.0 ? way_at(p) : vec2(1000.0, 0.0); float u = us.x; float s = us.y; float au = abs(u); float road = 0.0; vec2 rg = vec2(0.0);
	if (au < 9.0) {
		vec2 e = vec2(1.0, 0.0); vec2 q = vec2(way_at(p + e.xy).x - u, way_at(p + e.yx).x - u); q = abs(q.x) + abs(q.y) < 3.0 ? normalize(q + 1e-5) : vec2(1.0, 0.0);
		rg = q * (ruts(u + 0.06, s) - ruts(u - 0.06, s)) / 0.12; road = 1.0 - smoothstep(wide - 0.5, wide + 0.65, au + (n2.b - 0.5) * 1.5 + (n1.b - 0.5) * 1.3);
	}
	float un = (1.0 - 0.72 * on_road(u)) * nk; rg += vec2(uneven(p + vec2(0.1, 0.0)) - uneven(p - vec2(0.1, 0.0)), uneven(p + vec2(0.0, 0.1)) - uneven(p - vec2(0.0, 0.1))) * 5.0 * un;
	vec3 face = normalize(vec3(-g.x, 1.0, -g.y)); float crack = 1.0;
#ifdef CRAGGY
	{ float st = steepness(g) * (1.0 - smoothstep(260.0, 400.0, far)) * smoothstep(wide + 0.9, wide + 3.0, au); if (st > 0.0) { float h = wp.y; float e = 0.30; vec2 ga = g; float a = n1.b; float b = n2.b; float c0 = crag_of(h, a, b, st);
		float cx = crag_of(h + ga.x * e, texture(noise_tex, (p + vec2(e, 0.0)) * 0.027 + 0.31).b, texture(noise_tex, (p + vec2(e, 0.0)) * 0.19 + 0.7).b, st); float cz = crag_of(h + ga.y * e, texture(noise_tex, (p + vec2(0.0, e)) * 0.027 + 0.31).b, texture(noise_tex, (p + vec2(0.0, e)) * 0.19 + 0.7).b, st);
		vec2 cg = vec2(cx - c0, cz - c0) / e; rg += cg * min(1.0, 1.25 / max(length(cg), 0.01)); crack = mix(1.0, 0.66 + 0.34 * smoothstep(-0.7, 0.5, sin(h * 1.7 + a * 15.0 + b * 3.0) + 0.4 * sin(h * 5.3 + b * 12.0 + a * 5.0)), st); face = normalize(vec3(-g.x - rg.x * 0.55, 1.0, -g.y - rg.y * 0.55)); } }
#endif
	g += rg; vec3 n = normalize(vec3(-g.x, 1.0, -g.y));
	// ---- the two surfaces of the ground, one into the other where the land says so and by their own relief
	vec2 b1; vec4 c = spread(la, p, dx, dy, far, n1.b - 0.5, b1); c.rgb = hue(c.rgb, ta); float rough = rough_.x; vec2 b2;
	float w2 = smoothstep(0.30, 0.70, second + (n1.b - 0.5) * 0.55 + (n2.b - 0.5) * 0.25);
	if (w2 > 0.01) { vec4 c2 = spread(lb, p, dx, dy, far, n0.b - 0.5, b2); c2.rgb = hue(c2.rgb, tb); over(c, b1, rough, c2, b2, rough_.y, w2); }
#ifdef DUNES
	{   // wind ripples on the sand, across the wind, and the long soft colours of dunes
		vec2 w = vec2(p.x * 0.94 + p.y * 0.34, -p.x * 0.34 + p.y * 0.94); float ph = w.x * 46.0 + 5.0 * (n2.b + n2.g * 0.3) + 9.0 * n1.b + sin(w.y * 1.9 + n1.g * 4.0) * 1.1; float a = (1.0 - smoothstep(10.0, 42.0, far)) * (1.0 - road) * (0.35 + 0.65 * smoothstep(0.3, 0.65, n0.b + n1.b * 0.4));
		float rp = cos(ph) + 0.3 * cos(ph * 2.0 + 0.6); b1 += vec2(0.94, -0.34) * rp * 0.34 * a; c.rgb *= 1.0 + 0.07 * sin(ph) * a; c.rgb *= mix(vec3(0.94, 0.90, 0.88), vec3(1.10, 1.03, 0.94), n0.b * 0.6 + n1.b * 0.4);
	}
#endif
	// ---- where it is steep: rock, seen from its two sides
	float steep = smoothstep(0.84, 0.70, face.y + (n1.b - 0.5) * 0.14 + (n2.b - 0.5) * 0.05); vec3 bw = vec3(0.0);
	if (steep > 0.01) {
		float kx = smoothstep(0.35, 0.65, abs(face.x) / (abs(face.x) + abs(face.z) + 1e-4)); vec2 pa = vec2(p.x, -wp.y); vec2 pb = vec2(p.y, -wp.y); vec2 ba; vec2 bb; float m = far > 260.0 ? 5.0 : 1.0;
		vec4 a = lay(lc, pa, dFdx(pa), dFdy(pa), m, ba); vec4 b = lay(lc, pb, dFdx(pb), dFdy(pb), m, bb); vec4 rk = mix(a, b, kx); vec3 r2 = mix(tone(lc, pa * 1.01 + 3.1, dFdx(pa), dFdy(pa), 7.0), tone(lc, pb * 1.01 + 3.1, dFdx(pb), dFdy(pb), 7.0), kx);
		rk.rgb = hue(mix(rk.rgb, r2, 0.42), tc) * (0.80 + 0.45 * n1.b); float k = smoothstep(0.30, 0.70, steep + (rk.a - c.a) * 0.5 * steep * (1.0 - steep) * 4.0); c = mix(c, rk, k); rough = mix(rough, rough_.w, k); b1 *= 1.0 - k;
		bw = mix(vec3(ba.x, ba.y, 0.0), vec3(0.0, bb.y, bb.x), kx) * k;
#ifdef SNOWY
		float sn = smoothstep(0.46, 0.66, face.y + (rk.a - 0.5) * 0.35 + bw.y * 0.25 + (n1.b - 0.5) * 0.2); c.rgb = mix(c.rgb, vec3(0.80, 0.83, 0.88), sn * k); rough = mix(rough, 0.7, sn * k); bw *= 1.0 - 0.6 * sn;
#endif
		steep = k;
	}
	// ---- the road: its stones, packed down where the wheels go, and what grows along its edges and between the ruts
	float lane = exp(-pow((au - 0.915) / 0.36, 2.0)); float pool = 0.0; float worn = 0.0;
	if (au < 9.0) {
		float ve = (smoothstep(wide + 0.3, wide + 1.0, au) * (1.0 - smoothstep(wide + 2.2, wide + 4.6, au))) * smoothstep(0.30, 0.62, n1.b + n2.b * 0.5 - 0.1); vec2 b3;
#ifdef STREAM
		ve *= smoothstep(0.35, 1.3, wp.y + (n2.b - 0.5) * 0.6);
#endif
		if (ve > 0.01) { vec4 c3 = lay(lv, p * 1.07, dx, dy, 1.0, b3); c3.rgb = hue(c3.rgb, tv); over(c, b1, rough, c3, b3, 0.94, ve * 0.9); }
		if (road > 0.01) {
			vec4 cr = spread(lr, p, dx, dy, far, n2.b - 0.5, b3); cr.rgb = hue(cr.rgb, tr); float st = strip * (1.0 - smoothstep(0.18, 0.62, au + (n2.b - 0.5) * 0.5)) * smoothstep(0.36, 0.60, n1.b * 0.7 + n2.b * 0.5);
			worn = lane * (0.55 + 0.45 * n1.b); cr.rgb *= mix(1.0, 0.92, worn) * (0.90 + 0.2 * n2.b); b3 *= 1.0 - 0.55 * worn; cr.a *= 1.0 - 0.6 * worn;
			over(c, b1, rough, cr, b3, mix(rough_.z, rough_.z * 0.92, worn), road * (1.0 - st * 0.9));
		}
	}
	float hh = c.a; vec3 col = c.rgb; col *= 0.84 + 0.20 * n0.b + 0.16 * mix(0.5, n1.b, 1.0 - smoothstep(300.0, 900.0, far));
#ifdef WET
	{   // wet earth, and water standing in the ruts and hollows
		float line_ = -form.x * (0.62 + 0.30 * sin(s * 0.047 + step(0.0, u) * 1.9) + 0.25 * sin(s * 0.131)) ; float lie = ruts(u, s) + (hh - 0.5) * 0.05 + (n2.b - 0.5) * 0.05; if (au < 2.4) pool = smoothstep(0.014, -0.010, lie - line_) * road;
		float off = smoothstep(0.66, 0.72, n1.b * 0.6 + n2.b * 0.25 + n0.b * 0.25) * smoothstep(0.985, 0.998, face.y) * (1.0 - step(au, wide + 0.4)) * smoothstep(0.2, 0.5, form.x * 8.0); pool = max(pool, off * 0.9);
		float wt = mix(0.62, 0.30, pool); col *= mix(1.0, wt, smoothstep(0.02, 0.15, form.x)); rough = mix(rough, 0.34 + 0.30 * (1.0 - hh), 0.75 * smoothstep(0.02, 0.15, form.x));
	}
#endif
	n = normalize(n + (vec3(b1.x, 0.0, -b1.y) * 0.95 + bw * 1.1) * mix(1.0, 0.45, smoothstep(40.0, 260.0, far)) * (1.0 - pool));
	// ---- further off than single trees are drawn: the wood as one
	float can = high; if (can > 0.003) { float l = n1.b * 0.6 + n0.b * 0.4; float cr = texture(noise_tex, p * 0.071).a; vec3 w = mix(woods_col, woods_col2, smoothstep(0.35, 0.7, wd.a * 0.7 + l * 0.4)) * (0.55 + 0.9 * cr);
#ifdef SNOWY
		w = mix(w, vec3(0.62, 0.66, 0.72), 0.34 + 0.25 * cr);
#endif
		float k = smoothstep(0.25, 0.75, can + (l - 0.5) * 0.5); col = mix(col, w, k); rough = mix(rough, 1.0, k); vec2 q = vec2(texture(noise_tex, p * 0.031 + vec2(0.012, 0.0)).b - texture(noise_tex, p * 0.031 - vec2(0.012, 0.0)).b, texture(noise_tex, p * 0.031 + vec2(0.0, 0.012)).b - texture(noise_tex, p * 0.031 - vec2(0.0, 0.012)).b);
		n = normalize(mix(n, normalize(n + vec3(-q.x, 0.0, -q.y) * 2.4), k)); hh = mix(hh, cr, k); }
	// ---- light
	float through = mix(1.0, smoothstep(0.04, 0.80, mk.g + (n2.b - 0.5) * 0.30 + (n1.b - 0.5) * 0.22), 1.0 - kf);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	through = mix(1.0, through, smoothstep(shade_far * 0.72, shade_far * 0.98, far));      // (near by the trees cast their own)
#endif
	v_sun = mk.r * through; occ = mk.b * crack * (0.72 + 0.28 * smoothstep(0.1, 0.6, hh)) * (1.0 - 0.10 * lane * road); f0 = 0.0; vec3 up = vec3(0.0);
#ifdef SNOWY
	float gl = step(0.985, n3.g * 0.55 + texture(noise_tex, p * 3.1 + to.xz * 0.02).g * 0.55) * nk; f0 = 0.03 + gl * 0.4; rough = mix(rough, 0.35, gl);
#endif
#ifdef WET
	f0 = 0.02;
#endif
	if (pool > 0.0) {
		vec3 wn = vec3(0.0, 1.0, 0.0);
#ifdef RAIN
		for (int i = 0; i < 2; i++) { vec2 q = p * (5.0 + 2.3 * float(i)) + float(i) * 3.7; vec2 id = floor(q); vec2 r = texture(noise_tex, id * 0.0137 + 0.2).gb; float t = fract(TIME * 1.1 + r.x * 5.0 + r.y * 3.0); vec2 d = fract(q) - 0.5 - (r - 0.5) * 0.5; float l = length(d); float w = sin((l - t * 0.5) * 50.0) * smoothstep(0.10, 0.0, abs(l - t * 0.5)) * (1.0 - t); wn.xz += d / max(l, 0.02) * w * 0.22 * (1.0 - smoothstep(10.0, 40.0, far)); }
#endif
		wn = normalize(wn); vec3 v = normalize(to); float fr = 0.02 + 0.98 * pow(1.0 - clamp(-dot(v, wn), 0.0, 1.0), 5.0); vec3 r = reflect(v, wn); r.y = abs(r.y); up = unshow(min(painted(r), vec3(1.0))) * fr * pool * (0.35 + 0.65 * mk.g); n = normalize(mix(n, wn, pool)); rough = mix(rough, 0.07, pool); occ = mix(occ, mk.b, pool); col *= 1.0 - 0.5 * pool;
	}
#ifdef STREAM
	{ float wl = smoothstep(0.55, 0.05, wp.y + (n2.b - 0.5) * 0.25); col *= mix(1.0, 0.50, wl); rough = mix(rough, 0.32, wl); f0 = 0.02 * wl; }     // (wet by the river, and under it)
#endif
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ALBEDO = albedo_of(col); EMISSION = albedo_of(up); ROUGHNESS = clamp(rough, 0.05, 1.0); SPECULAR = 0.3; AO = occ; HAZE
}
"""
static func ground(key: String) -> ShaderMaterial:
	var L: Dictionary = LOOK[key]; var has := ""
	for h: String in L.has: has += "#define " + h + "\n"
	var code := GROUND % [has + AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + "uniform float exposure = 1.0;\n" + Gfx.UNSHOW_GLSL + LIT, LAND_GLSL + CRAG_GLSL, SLOPE_GLSL, PAINTED] + LIGHT
	var m := _mat("ground_" + key, code, {"ground_tex": sheet("ground"), "ground_nrm": sheet("ground_n"), "sky_tex": pic("sky%d" % int(L.sky)), "gain": float(L.gain), "mute": float(L.get("mute", 0.0)), "exposure": Gfx.exposure(float(L.exposure)), "strip": float(L.strip)})
	for k: String in ["a", "b", "r", "c", "v"]: m.set_shader_parameter("l" + k, Vector2(L[k][0], L[k][1]))
	for k: Array in [["ta", "a"], ["tb", "b"], ["tr", "r"], ["tc", "c"], ["tv", "v"]]:
		var mean: Array = MEAN[L[k[1]][0]]; var w: Array = L[k[0]]; var l := float(mean[0]) * 0.2126 + float(mean[1]) * 0.7152 + float(mean[2]) * 0.0722; m.set_shader_parameter(k[0], PackedVector3Array([Vector3(w[0], w[1], w[2]) / l * (1.0 - HUES), Vector3(w[0] / mean[0], w[1] / mean[1], w[2] / mean[2]) * HUES]))
	m.set_shader_parameter("rough_", Vector4(ROUGH[L.a[0]], ROUGH[L.b[0]], ROUGH[L.r[0]], ROUGH[L.c[0]])); m.set_shader_parameter("shade_far", float(L.shadowFar))
	return m

# ---------------- the trees ----------------
## near by: every branch (tools/march/trees.py). band: from where to where it comes and goes (each tree at once dissolves into its next shape)
const TREE := """
shader_type spatial;
render_mode cull_disabled%s;
%s
uniform sampler2D leaf_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 band = vec4(-2.0, -1.0, 1e6, 2e6); uniform float snow = 0.0; uniform vec3 dye = vec3(1.0); uniform float pale = 1.0; uniform float wind = 1.0; uniform float near_shade = 1e6;
varying vec3 wn; varying float leafy; varying float fade; varying float tint; varying float occ; varying float v_sun; varying vec3 wp;
%s
%s
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float d = distance(o.xz, eye.xz); float a = smoothstep(band.x, band.y, d); float b = 1.0 - smoothstep(band.z, band.w, d); fade = a < 1.0 ? -a : b;
	leafy = COLOR.b; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); tint = fract(o.x * 0.137 + o.z * 0.271) * 0.6 + COLOR.g * 0.4; occ = COLOR.r;
	vec4 m = mask_at(o.xz); v_sun = m.r * mix(0.35, 1.0, smoothstep(0.1, 0.7, COLOR.r)) * (d > near_shade ? shade_of(m, VERTEX.y / 16.5) : 1.0); occ *= mix(1.0, m.b, 0.5) * mix(mix(0.62, 1.0, m.b), 1.0, smoothstep(0.0, 9.0, VERTEX.y));
	float t = TIME * 1.3 + o.x * 0.11 + o.z * 0.07; vec3 w = mat3(MODEL_MATRIX) * VERTEX; float g = COLOR.a * COLOR.a * wind;
	VERTEX += (vec3(sin(t) + 0.5 * sin(t * 2.3 + w.y * 0.3), 0.0, 0.7 * cos(t * 0.8)) * 0.16 + vec3(sin(t * 4.1 + w.x * 1.7), sin(t * 5.3 + w.z * 1.7), cos(t * 4.7 + w.y * 1.3)) * 0.035) * g;
	if (a <= 0.0 || b <= 0.0) VERTEX = vec3(0.0, -50.0, 0.0);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 px = UV * vec2(textureSize(leaf_tex, 0)); float gr = leafy > 0.5 ? chance(floor(px * 0.25) + 0.7) : grain(FRAGCOORD.xy); if (fade < 0.0 ? 1.0 - gr > -fade : gr > fade) discard;
	vec4 t = texture(leaf_tex, UV); float lod = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px))))); vec3 n = normalize(wn); vec3 c = lin(t.rgb); float a = 1.0;
	if (leafy > 0.5) {
		c = mix(vec3(dot(c, vec3(0.3, 0.6, 0.1))), c, pale) * mix(vec3(0.82, 0.90, 0.92), vec3(1.26, 1.14, 0.84), tint) * dye; a = t.a;
		vec3 fx = normalize(cross(dFdx(wp), dFdy(wp))); float side = abs(dot(fx, normalize(CAMERA_POSITION_WORLD - wp))); a *= smoothstep(0.03, 0.20, side);      // (a card seen on its edge is not there)
		if (snow > 0.0) { float k = smoothstep(0.42, 0.95, n.y * 0.80 + occ * 0.42 - 0.10 + (t.g - 0.35) * 0.9 + (texture(noise_tex, wp.xz * 0.21 + wp.y * 0.13).b - 0.5) * 0.7) * snow; c = mix(c, vec3(0.78, 0.81, 0.86), k); }
	} else {
		float h = t.a; n = normalize((INV_VIEW_MATRIX * vec4(bumped(normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz), VERTEX, h * 0.022, 1.0), 0.0)).xyz);
		c *= mix(vec3(1.0), vec3(1.62, 0.98, 0.66), COLOR.g) * (0.55 + 0.6 * h); if (snow > 0.0) c = mix(c, vec3(0.78, 0.81, 0.86), snow * smoothstep(0.1, 0.6, n.y + n.x * 0.45 - 0.05 + (h - 0.5) * 0.3));
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ALBEDO = albedo_of(c); ROUGHNESS = 0.9; SPECULAR = 0.0; AO = occ; ALPHA = a; ALPHA_SCISSOR_THRESHOLD = leafy > 0.5 ? cut(px, lod) : 0.42; %s HAZE
}
void light() {
	float nl = dot(NORMAL, LIGHT); if (SPECULAR_AMOUNT < 0.001) { DIFFUSE_LIGHT += max(nl, 0.0) * ATTENUATION * LIGHT_COLOR * occ / PI; }
	else { float at = ATTENUATION * (LIGHT_IS_DIRECTIONAL ? v_sun : 1.0); DIFFUSE_LIGHT += LIGHT_COLOR / PI * at * mix(max(nl, 0.0), max(nl, 0.0) * 0.75 + 0.30 * max(-nl, 0.0) + 0.42 * pow(clamp(dot(-LIGHT, VIEW), 0.0, 1.0), 5.0) + 0.06, leafy); }
}
"""
static func tree(name: String, key: String, near: bool) -> ShaderMaterial:
	var L: Dictionary = LOOK[key]; var fp := Gfx.fplus and near
	var code := TREE % [", alpha_to_coverage" if fp else "", AirbaseArt.HEAD + Gfx.ALBEDO_GLSL, LAND_GLSL, DITHER, AirbaseArt.BUMP, "ALPHA_ANTIALIASING_EDGE = 0.32; ALPHA_TEXTURE_COORDINATE = px;" if fp else ""]
	if not Gfx.fplus: code = code.replace("shader_type spatial;", "shader_type spatial;\nstencil_mode write, compare_always, 2;")
	return _mat("tree_%s_%s" % [name, key], code, {"leaf_tex": pic("trees"), "pale": PALE[key][0], "dye": PALE[key][1], "near_shade": float(L.shadowFar) * 0.9 if Gfx.fplus else 0.0, "snow": 1.0 if L.has.has("SNOWY") else 0.0, "wind": 1.7 if L.has.has("RAIN") else 1.0})
## what they throw shadows with (never seen)
const SHADE := """
shader_type spatial; render_mode cull_disabled, unshaded; uniform sampler2D leaf_tex : filter_linear_mipmap, repeat_disable; varying float leafy;
void vertex() { leafy = COLOR.b; }
void fragment() { ALBEDO = vec3(0.0); ALPHA = leafy > 0.5 ? texture(leaf_tex, UV).a * 1.25 : 1.0; ALPHA_SCISSOR_THRESHOLD = 0.40; }
"""
static func shade() -> ShaderMaterial: return _mat("shade", SHADE, {"leaf_tex": pic("trees")})

## further off: each a picture that turns to you. Of the instance's matrix only some numbers are read: its size, which picture (x's second
## column), and where it stands. woods: a stand of thirty trees in one picture, 48 m wide
const CARD := """
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, specular_disabled;
%s
uniform sampler2D tree_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform vec4 band = vec4(-2.0, -1.0, 1e6, 2e6); uniform float snow = 0.0; uniform vec3 dye = vec3(1.0); uniform float pale = 1.0; uniform float stand = 0.0; uniform float grid = 0.25;      // (stand: how far the finest ring of ground reaches, grid: how wide its cells are)
varying vec3 rt; varying vec3 fw; varying float fade; varying float tint; varying vec2 v_lit; varying float v_low; varying vec2 cell;
%s
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float s = MODEL_MATRIX[0].x; float which = MODEL_MATRIX[1].x; float d = distance(o.xz, eye.xz); float a = smoothstep(band.x, band.y, d); float b = 1.0 - smoothstep(band.z, band.w, d); fade = a < 1.0 ? -a : b;
	vec3 to = CAMERA_POSITION_WORLD - o; to.y = 0.0; to = normalize(to + vec3(1e-5)); vec3 r = vec3(to.z, 0.0, -to.x); float flip = fract(o.x * 0.37 + o.z * 0.61) > 0.5 ? -1.0 : 1.0;
	if (stand > 0.0) { vec2 q = abs(o.xz - eye.xz); float c = exp2(ceil(log2(max(max(q.x, q.y) / stand, 1.0)))) * grid; for (int i = 0; i < 2; i++) { vec2 g = o.xz / c; vec2 g0 = floor(g); vec2 f = g - g0; o.y = min(o.y, mix(mix(land(g0 * c), land((g0 + vec2(1.0, 0.0)) * c), f.x), mix(land((g0 + vec2(0.0, 1.0)) * c), land((g0 + vec2(1.0, 1.0)) * c), f.x), f.y)); c *= 2.0; } o.y -= 1.2; }
	vec3 w = o + (r * VERTEX.x * %s + vec3(0.0, 1.0, 0.0) * VERTEX.y * %s) * s; if (a <= 0.0 || b <= 0.0) w = vec3(0.0, -1e4, 0.0);
	cell = vec2(which, flip); rt = r; fw = to; tint = fract(o.x * 0.137 + o.z * 0.271); vec4 m = mask_at(o.xz); vec4 f = wide_at(o.xz); float k = seam(o.xz); v_lit = vec2(mix(m.r, f.r, k), mix(1.0, mix(m.b, f.b, k), 0.5)); v_low = shade_of(mix(m, vec4(1.0, 0.45, 1.0, 0.0), k), 0.0);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz; NORMAL = (VIEW_MATRIX * vec4(to, 0.0)).xyz;
}
void fragment() {
	float gr = grain(FRAGCOORD.xy); if (fade < 0.0 ? 1.0 - gr > -fade : gr > fade) discard;
	float x = cell.y < 0.0 ? 1.0 - UV.x : UV.x; x = clamp(x, 0.006, 0.994); float y = clamp(UV.y, 0.004, 0.996); vec2 t; vec2 t2; %s
	vec4 c = texture(tree_tex, t); vec4 q = texture(tree_tex, t2); vec2 px = UV * %s; float lod = max(0.0, log2(max(length(dFdx(px)), length(dFdy(px))))); vec3 n; n.xy = q.rg * 2.0 - 1.0; n.z = sqrt(max(0.05, 1.0 - dot(n.xy, n.xy))); if (cell.y < 0.0) n.x = -n.x;
	vec3 w = normalize(rt * n.x + vec3(0.0, 1.0, 0.0) * n.y + fw * n.z); vec3 col = lin(c.rgb); col = mix(vec3(dot(col, vec3(0.3, 0.6, 0.1))), col, pale) * mix(vec3(0.86, 0.92, 0.93), vec3(1.16, 1.08, 0.90), tint) * dye;
	if (snow > 0.0) col = mix(col, vec3(0.78, 0.81, 0.86), snow * smoothstep(0.42, 0.95, w.y * 0.80 + q.b * 0.42 - 0.06 + (c.g - 0.35) * 0.9 + (texture(noise_tex, UV * 2.3 + tint).b - 0.5) * 0.6));
	NORMAL = normalize((VIEW_MATRIX * vec4(w, 0.0)).xyz); occ = v_lit.y * q.b; f0 = 0.0; v_sun = v_lit.x * mix(0.35, 1.0, smoothstep(0.1, 0.7, q.b)) * mix(v_low, 1.0, smoothstep(0.30, 0.72, 1.0 - UV.y)); occ *= mix(mix(0.62, 1.0, v_low), 1.0, smoothstep(0.0, 0.55, 1.0 - UV.y)); ALBEDO = albedo_of(col); ROUGHNESS = 1.0; AO = occ; ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = cut(px, lod); HAZE
}
void light() {
	float nl = dot(NORMAL, LIGHT); if (SPECULAR_AMOUNT < 0.001) { DIFFUSE_LIGHT += max(nl, 0.0) * ATTENUATION * LIGHT_COLOR * occ / PI; }
	else { float at = ATTENUATION * (LIGHT_IS_DIRECTIONAL ? v_sun : 1.0); DIFFUSE_LIGHT += LIGHT_COLOR / PI * at * (max(nl, 0.0) * 0.75 + 0.30 * max(-nl, 0.0) + 0.42 * pow(clamp(dot(-LIGHT, VIEW), 0.0, 1.0), 5.0) + 0.06); }
}
"""
static func far_trees(key: String) -> ShaderMaterial:
	return _mat("far_" + key, CARD % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + LIT, LAND_GLSL, DITHER, "9.6", "19.2", "float k = floor(cell.x + 0.5); t = vec2((mod(k, 8.0) + x) / 8.0, (floor(k / 8.0) + y) * 0.25); t2 = t + vec2(0.0, 0.5);", "vec2(256.0, 512.0) * %s" % ("0.5" if Gfx.light_pics else "1.0")], {"tree_tex": pic("far"), "pale": PALE[key][0], "dye": PALE[key][1], "snow": 1.0 if LOOK[key].has.has("SNOWY") else 0.0})
static func woods(key: String) -> ShaderMaterial:
	return _mat("woods_" + key, CARD % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + LIT, LAND_GLSL, DITHER, "48.0", "24.0", "float k = floor(cell.x + 0.5); t = vec2((mod(k, 2.0) + x) * 0.5, (floor(k / 2.0) * 2.0 + y) * 0.25); t2 = t + vec2(0.0, 0.25);", "vec2(1024.0, 512.0) * %s" % ("0.5" if Gfx.light_pics else "1.0")], {"tree_tex": pic("woods"), "pale": PALE[key][0], "dye": PALE[key][1], "snow": 1.0 if LOOK[key].has.has("SNOWY") else 0.0})
## a card 1 wide and 1 high, standing on its foot
static func card() -> ArrayMesh:
	if not _n.has("card"):
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.5, 1, 0), Vector3(-0.5, 1, 0)]); a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
		a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _n["card"] = m
	return _n["card"]
## the shape of one of MarchLand.KINDS, `lod` 0 the finest
static func plant(name: String, lod: int) -> ArrayMesh:
	var rocky := MarchLand.KINDS.find(name) >= MarchLand.LOW; var r: Resource = load(DIR + ("rocks.res" if rocky else "trees.res")); return r.get_meta("%s_%d" % [name, mini(lod, 2 if rocky else 1)])

# ---------------- what is low: grass, ferns, cones, loose stones ----------------
## none of them is anywhere: the same square of them is laid over and over round the one who looks (as Lawn does), and the shader asks the
## land at each place how high it is and whether such a thing is to be there. how: 0 blades of grass (VERTEX across the blade, y 0 to 1 up it,
## bent outward by NORMAL), 1 leaves of the trees' picture, 2 stones and cones
const SPRIG := """
shader_type spatial;
render_mode cull_disabled%s;
#define HOW %d
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform sampler2D grow_tex : filter_linear, repeat_disable; uniform sampler2D leaf_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float reach = 12.0; uniform float from = 0.0; uniform float tall = 0.4; uniform float broad = 0.006; uniform vec3 foot = vec3(0.03, 0.035, 0.012); uniform vec3 tip = vec3(0.12, 0.15, 0.05); uniform vec3 straw = vec3(0.22, 0.17, 0.08); uniform float dry = 0.3; uniform float thick = 1.0;
uniform vec4 where = vec4(1.0, 1.0, 0.0, 0.0);      // how many of a hundred: where things grow, along the road's edges, on the road, everywhere
uniform float snow = 0.0; uniform float wind = 1.0; uniform float shade_far = 100.0;
varying vec3 v_col; varying vec3 wn; varying float v_cut; varying vec2 v_lit; varying vec3 wp;
%s
%s
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() {
	vec2 o = MODEL_MATRIX[3].xz; float tile = reach * 2.0; vec2 c = floor((eye.xz - o) / tile + 0.5); vec2 p = o + c * tile; float d = distance(p, eye.xz); float r = h2(o + c * 3.7); float r2 = h2(o.yx + c * 7.1 + 0.3);
	vec2 w = way_at(p); float au = abs(w.x); vec4 g = textureLod(grow_tex, (p + 1280.0) / 2560.0, 0.0); float drift = textureLod(noise_tex, p * 0.041, 0.0).b; float drift2 = textureLod(noise_tex, p * 0.173 + 0.4, 0.0).b;
	float low = clamp(g.b * 1.0625, 0.0, 1.0); float edge = smoothstep(wide + 0.15, wide + 0.9, au) * (1.0 - smoothstep(wide + 2.4, wide + 5.5, au)); float away = smoothstep(wide + 0.1, wide + 1.0, au); float road = 1.0 - away;
	float k = max(where.w, max(low * where.x * smoothstep(0.30, 0.62, drift * 0.55 + drift2 * 0.45 + low * 0.18), edge * where.y * smoothstep(0.28, 0.55, drift2 * 0.6 + drift * 0.4)) ) * away + road * where.z;
	vec2 sl = vec2(near_at(p + vec2(1.0, 0.0)) - near_at(p - vec2(1.0, 0.0)), near_at(p + vec2(0.0, 1.0)) - near_at(p - vec2(0.0, 1.0))) * 0.5; k *= 1.0 - smoothstep(0.8, 1.15, length(sl)); float h = near_at(p); k *= smoothstep(level - 0.02, level + 0.25, h);
	float last = reach * (0.80 + 0.20 * r2); float here = step(r, k) * (1.0 - smoothstep(last * 0.86, last, d)) * smoothstep(from * 0.80, from, d + r2 * from * 0.2);
	if (here < 0.02) { VERTEX = vec3(0.0, -5000.0, 0.0); v_col = vec3(0.0); wn = vec3(0.0, 1.0, 0.0); v_cut = 1.0; v_lit = vec2(0.0); wp = vec3(0.0); }
	else {
		if (au < 8.0) h += ruts(w.x, w.y); h += uneven(p) * (1.0 - 0.72 * on_road(w.x)); vec3 up = normalize(vec3(-sl.x, 1.0, -sl.y)); vec4 m = mask_at(p); v_lit = m.rb; v_cut = 1.0; vec3 v;
		float gust = sin(TIME * 1.35 + p.x * 0.27 + p.y * 0.19) * 0.6 + sin(TIME * 2.7 + p.x * 0.8 - p.y * 0.63 + r * 6.3) * 0.4;
#if HOW == 0
		float t = VERTEX.y; float size = tall * (0.45 + 0.75 * r2) * (0.55 + 0.75 * drift2) * mix(0.55, 1.0, max(low, edge)) * here; mat3 T = mat3(MODEL_MATRIX); vec3 lean = T * NORMAL;
		v = vec3(0.0, t * size, 0.0) + lean * (t * t * size * (0.25 + 0.5 * UV2.x)) + T * vec3(UV2.y, 0.0, UV2.x - 0.5) * 0.10; v.y -= t * t * size * 0.16 * UV2.x; float px = 2.0 * d / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
		v += T * vec3(VERTEX.x, 0.0, VERTEX.z) * max(broad * thick * (1.0 - 0.85 * t), px * 0.55); v.xz += vec2(0.8, 0.6) * (0.10 + 0.20 * gust) * t * t * size * wind;
		float q = fract(r * 7.3 + UV2.x * 3.1); vec3 cb = mix(foot, tip, t) * (0.72 + 0.56 * q); cb = mix(cb, straw * (0.45 + 0.75 * t) * (0.75 + 0.5 * q), smoothstep(1.0 - dry, 1.0 - dry * 0.4, q * 0.55 + drift * 0.45)); v_col = mix(cb, vec3(0.78, 0.81, 0.86), snow * smoothstep(0.1, 0.9, q) * 0.7);
		wn = normalize(up + lean * 0.55); v_lit.y *= mix(0.45, 1.0, t);
#elif HOW == 1
		v = mat3(MODEL_MATRIX) * VERTEX * here * tall * (0.7 + 0.6 * r2); v.xz += vec2(0.8, 0.6) * (0.04 + 0.05 * gust) * COLOR.a * COLOR.a * wind; wn = normalize(mat3(MODEL_MATRIX) * NORMAL + up * 0.4); v_col = mix(tip, straw, smoothstep(1.0 - dry, 1.0, fract(r * 9.1))); v_lit.y *= COLOR.r;
#else
		v = mat3(MODEL_MATRIX) * VERTEX * tall * (0.35 + 1.3 * r2 * r2 * r2) * here; v.y += 0.15 * tall * r2; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); v_col = mix(foot, tip, r2) * (0.8 + 0.4 * fract(r * 5.7)); v_lit.y *= smoothstep(-0.6, 0.5, NORMAL.y + 0.3);
		float sn = snow * smoothstep(0.2, 0.7, wn.y); v_col = mix(v_col, vec3(0.80, 0.83, 0.88), sn);
#endif
		float thr = smoothstep(0.04, 0.80, m.g);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
		thr = mix(1.0, thr, smoothstep(shade_far * 0.72, shade_far * 0.98, d));
#endif
		v_lit.x *= thr; wp = vec3(p.x, h, p.y) + v; VERTEX = wp - MODEL_MATRIX[3].xyz; VERTEX = transpose(mat3(MODEL_MATRIX)) * VERTEX / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 1e-6);
	}
}
void fragment() {
	if (v_cut < 0.5) discard; vec3 c = v_col; vec3 n = normalize(wn); float rough = 0.9;
#if HOW == 1
	vec4 t = texture(leaf_tex, UV); vec2 px = UV * vec2(textureSize(leaf_tex, 0)); float lod = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px))))); c *= mix(vec3(dot(lin(t.rgb), vec3(0.3, 0.6, 0.1))), lin(t.rgb), 0.42) * 1.7; ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = 0.36;
	if (snow > 0.0) c = mix(c, vec3(0.78, 0.81, 0.86), snow * smoothstep(0.2, 0.7, n.y + (t.g - 0.3) * 0.6));
#elif HOW == 2
	vec4 q = texture(noise_tex, wp.xz * 2.3 + wp.y * 1.7); c *= 0.62 + 0.76 * q.b; n = normalize(n + (q.rgb - 0.5) * 0.35);
#endif
	v_sun = v_lit.x; occ = v_lit.y; f0 = 0.0; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ALBEDO = albedo_of(c); ROUGHNESS = rough; SPECULAR = 0.0; AO = occ; HAZE
}
void light() {
	float nl = dot(NORMAL, LIGHT); if (SPECULAR_AMOUNT < 0.001) { DIFFUSE_LIGHT += max(nl, 0.0) * ATTENUATION * LIGHT_COLOR * occ / PI; }
	else { float at = ATTENUATION * (LIGHT_IS_DIRECTIONAL ? v_sun : 1.0); float soft = HOW == 2 ? 0.0 : 1.0; DIFFUSE_LIGHT += LIGHT_COLOR / PI * at * mix(max(nl, 0.0), max(nl, 0.0) * 0.65 + 0.22 + 0.55 * pow(clamp(dot(-LIGHT, VIEW), 0.0, 1.0), 4.0), soft); }
}
"""
static func sprig(name: String, key: String, how: int, set: Dictionary) -> ShaderMaterial:
	var L: Dictionary = LOOK[key]; var m := _mat("sprig_%s_%s" % [name, key], SPRIG % ["" if how < 2 else ", specular_disabled", how, AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + LIT + "uniform float level = -1e6;\n", LAND_GLSL, ""], {"leaf_tex": pic("trees"), "snow": 1.0 if L.has.has("SNOWY") else 0.0, "wind": 1.6 if L.has.has("RAIN") else 1.0, "shade_far": float(L.shadowFar)})
	for k: String in set: m.set_shader_parameter(k, set[k])
	return m
## a tuft: `n` blades of `seg` parts each, standing round its middle (UV2.x: the blade's own chance, UV2.y: how far out it stands)
static func tuft(n: int, seg: int) -> ArrayMesh:
	var key := "tuft%d_%d" % [n, seg]
	if _n.has(key): return _n[key]
	var R := RandomNumberGenerator.new(); R.seed = 77 + n; var v := PackedVector3Array(); var nn := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for b in n:
		var a := TAU * (b + R.randf() * 0.8) / n; var out := Vector3(cos(a), 0, sin(a)); var side := Vector3(-sin(a), 0, cos(a)); var r := R.randf(); var far := R.randf() * 0.9
		for i in seg:
			var t := float(i) / seg
			for s: float in [-1.0, 1.0]: v.push_back(Vector3(side.x * s, t, side.z * s)); nn.push_back(out); uv.push_back(Vector2(r, far * signf(R.randf() - 0.5)))
		v.push_back(Vector3(0, 1, 0)); nn.push_back(out); uv.push_back(Vector2(r, uv[uv.size() - 1].y)); var o := v.size() - seg * 2 - 1
		for i in seg * 2: uv[o + i] = Vector2(r, uv[v.size() - 1].y)
		for i in seg - 1: ix.append_array([o + i * 2, o + i * 2 + 1, o + i * 2 + 3, o + i * 2, o + i * 2 + 3, o + i * 2 + 2])
		ix.append_array([o + seg * 2 - 2, o + seg * 2 - 1, o + seg * 2])
	var m := ArrayMesh.new(); var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = nn; ar[Mesh.ARRAY_TEX_UV] = uv; ar[Mesh.ARRAY_TEX_UV2] = uv; ar[Mesh.ARRAY_INDEX] = ix; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); _n[key] = m; return m
## a fern (or a low leafy bush): fronds of the trees' picture leaning out round its middle. cell: where in it (x, y, w, h of 4096 x 2048); 1 m across
static func frond(name: String, cell: Rect2, n: int, up: float, wide_: float) -> ArrayMesh:
	if _n.has("frond_" + name): return _n["frond_" + name]
	var R := RandomNumberGenerator.new(); R.seed = hash(name); var v := PackedVector3Array(); var nn := PackedVector3Array(); var uv := PackedVector2Array(); var col := PackedColorArray(); var ix := PackedInt32Array(); var u := Rect2(cell.position / Vector2(4096, 2048), cell.size / Vector2(4096, 2048))
	for b in n:
		var a := TAU * (b + R.randf() * 0.7) / n; var out := Vector3(cos(a), 0, sin(a)); var side := Vector3(-sin(a), 0, cos(a)) * wide_ * 0.5; var l := R.randf_range(0.42, 0.56); var rise := up * R.randf_range(0.7, 1.2); var o := v.size()
		for i in 4:
			var t := i / 3.0; var p := out * l * t + Vector3.UP * rise * l * (sin(t * 2.2) * 0.95)
			for s: float in [-1.0, 1.0]: v.push_back(p + side * s - Vector3.UP * 0.02); nn.push_back((Vector3.UP * 0.8 + out * 0.4 * t).normalized()); uv.push_back(u.position + Vector2((s * 0.5 + 0.5) * u.size.x, (1.0 - t) * u.size.y)); col.push_back(Color(0.45 + 0.55 * t, 0.5, 1.0, t))
		for i in 3: ix.append_array([o + i * 2, o + i * 2 + 1, o + i * 2 + 3, o + i * 2, o + i * 2 + 3, o + i * 2 + 2])
	var m := ArrayMesh.new(); var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = nn; ar[Mesh.ARRAY_TEX_UV] = uv; ar[Mesh.ARRAY_COLOR] = col; ar[Mesh.ARRAY_INDEX] = ix; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); _n["frond_" + name] = m; return m
## a pebble (flat: 0.6) or a cone (long: 1.5), 1 m big
static func lump(name: String, tall: float, n: int) -> ArrayMesh:
	if _n.has("lump_" + name): return _n["lump_" + name]
	var sm := SphereMesh.new(); sm.radius = 0.5; sm.height = tall; sm.radial_segments = n; sm.rings = maxi(2, n / 2 - 1); var a := sm.get_mesh_arrays(); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in v.size(): var p := v[i]; v[i] = p * (1.0 + 0.16 * sin(p.x * 9.0 + 1.3) * sin(p.z * 8.0) + 0.12 * sin(p.y * 11.0 + p.x * 5.0))
	a[Mesh.ARRAY_VERTEX] = v; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _n["lump_" + name] = m; return m
## what each stretch has of them: grass (how tall, foot, tip and dry colours, how many dry; where: of a hundred places where things grow, along the edges), ferns, cones, stones
const LOWS := {
	"pine": {"grass": [0.30, [0.060, 0.058, 0.026], [0.205, 0.200, 0.098], [0.330, 0.270, 0.150], 0.50, [0.50, 0.98]], "fern": [0.85, [0.50, 0.56, 0.34], [0.72, 0.56, 0.32], 0.22, [0.34, 0.05]], "cone": [0.042, [0.055, 0.040, 0.028], [0.135, 0.095, 0.064], [0.05, 0.60, 0.10, 0.10]], "stone": [0.075, [0.16, 0.148, 0.125], [0.29, 0.265, 0.23], [0.02, 0.45, 0.24, 0.02]]},
	"river": {"grass": [0.40, [0.040, 0.056, 0.017], [0.165, 0.215, 0.065], [0.285, 0.250, 0.115], 0.20, [0.98, 0.92]], "stone": [0.16, [0.16, 0.155, 0.14], [0.37, 0.36, 0.33], [0.05, 0.35, 0.30, 0.16]]},
	"pass": {"grass": [0.34, [0.085, 0.073, 0.033], [0.255, 0.220, 0.105], [0.370, 0.290, 0.155], 0.60, [0.88, 0.80]], "stone": [0.15, [0.18, 0.152, 0.12], [0.36, 0.305, 0.245], [0.10, 0.60, 0.30, 0.10]]},
	"sand": {"grass": [0.38, [0.120, 0.088, 0.045], [0.310, 0.245, 0.125], [0.420, 0.310, 0.170], 0.75, [0.35, 0.05]], "stone": [0.09, [0.25, 0.165, 0.105], [0.42, 0.275, 0.175], [0.10, 0.12, 0.03, 0.020]]},
	"night": {"grass": [0.32, [0.052, 0.056, 0.026], [0.165, 0.180, 0.088], [0.265, 0.225, 0.130], 0.35, [0.60, 0.97]], "fern": [0.85, [0.46, 0.54, 0.34], [0.66, 0.54, 0.32], 0.15, [0.34, 0.05]], "stone": [0.085, [0.14, 0.134, 0.122], [0.27, 0.26, 0.235], [0.02, 0.50, 0.28, 0.02]]},
	"mud": {"grass": [0.46, [0.022, 0.036, 0.011], [0.090, 0.140, 0.038], [0.190, 0.170, 0.078], 0.15, [0.97, 0.98]], "fern": [1.0, [0.34, 0.48, 0.24], [0.50, 0.50, 0.26], 0.12, [0.55, 0.22]], "stone": [0.08, [0.08, 0.078, 0.07], [0.18, 0.175, 0.16], [0.02, 0.35, 0.10, 0.03]]},
	"snow": {"grass": [0.28, [0.150, 0.118, 0.064], [0.330, 0.262, 0.142], [0.420, 0.330, 0.190], 0.80, [0.10, 0.16]], "stone": [0.11, [0.10, 0.10, 0.11], [0.22, 0.22, 0.235], [0.02, 0.20, 0.05, 0.02]]},
}

# ---------------- rocks, stumps, fallen trunks ----------------
const ROCKS := """
shader_type spatial;
%s
uniform sampler2D rock_tex : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D rock_nrm : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 band = vec4(-2.0, -1.0, 1e6, 2e6); uniform float snow = 0.0; uniform float moss = 1.0; uniform vec3 dye = vec3(1.0); uniform float wet = 0.0; uniform float level = -1e6;
varying vec3 wp; varying float fade; varying vec2 v_lit; varying float foot;
%s
%s
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float d = distance(o.xz, eye.xz); float a = smoothstep(band.x, band.y, d); float b = 1.0 - smoothstep(band.z, band.w, d); fade = a < 1.0 ? -a : b; if (a <= 0.0 || b <= 0.0) VERTEX = vec3(0.0, -50.0, 0.0);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; foot = wp.y - o.y; vec4 m = mask_at(o.xz); v_lit = m.rb;
}
void fragment() {
	float gr = grain(FRAGCOORD.xy); if (fade < 0.0 ? 1.0 - gr > -fade : gr > fade) discard;
	vec3 c = lin(texture(rock_tex, UV).rgb) * 1.55; vec3 q = texture(rock_nrm, UV).rgb; NORMAL_MAP = vec3(q.rg, 1.0); vec3 n = normalize((INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz); vec4 n1 = texture(noise_tex, wp.xz * 0.31 + wp.y * 0.23); vec4 n2 = texture(noise_tex, wp.xz * 1.9 + wp.yy * 1.3);
	float lum = dot(c, vec3(0.3, 0.55, 0.15)); c = mix(vec3(lum) * vec3(1.06, 1.0, 0.92), c, moss) * dye * (0.82 + 0.36 * n2.b); float rough = mix(q.b, 0.9, 0.3); c *= mix(0.74, 1.0, smoothstep(-0.05, 0.25, foot + (n1.b - 0.5) * 0.2));
	if (snow > 0.0) { float k = smoothstep(0.35, 0.62, n.y + (n1.b - 0.5) * 0.5 + (q.g - 0.5) * 0.4) * snow; c = mix(c, vec3(0.80, 0.83, 0.88), k); rough = mix(rough, 0.7, k); }
	float w = max(wet, smoothstep(0.35, 0.0, wp.y - level)); c *= 1.0 - 0.42 * w; rough = mix(rough, 0.34, w); f0 = 0.03;
	ALBEDO = albedo_of(c); ROUGHNESS = rough; SPECULAR = 0.3; v_sun = v_lit.x; occ = v_lit.y * mix(0.55, 1.0, smoothstep(-0.05, 0.35, foot)); AO = occ; HAZE
}
"""
static func rocks(name: String, key: String) -> ShaderMaterial:
	var L: Dictionary = LOOK[key]; var code := ROCKS % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + LIT, LAND_GLSL, DITHER] + LIGHT
	return _mat("rocks_%s_%s" % [name, key], code, {"rock_tex": pic("rocks"), "rock_nrm": pic("rocks_n"), "snow": 1.0 if L.has.has("SNOWY") else 0.0, "moss": {"sand": 0.15, "pass": 0.35, "snow": 0.2, "river": 0.5}.get(key, 1.0), "wet": 0.8 if L.has.has("RAIN") else 0.0,
		"dye": {"sand": Vector3(1.5, 1.02, 0.72), "pass": Vector3(1.16, 1.04, 0.92), "mud": Vector3(0.9, 0.95, 0.9)}.get(key, Vector3.ONE)})

# ---------------- the sky ----------------
const SKY := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, shadows_disabled;
#else
render_mode unshaded, fog_disabled, cull_front, shadows_disabled;
#endif
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float exposure = 1.0;
uniform vec3 haze; uniform vec4 glow; uniform vec3 sun_dir; uniform vec3 sun_col = vec3(1.0, 0.97, 0.88); uniform float disc = 1.0; uniform float night = 0.0; uniform vec3 flash = vec3(0.0); uniform float sink = 2.6;
varying vec3 dir;
%s
%s
%s
void vertex() {
	dir = VERTEX;
%s}
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void fragment() {
	vec3 d = normalize(dir); vec3 c = painted(d); float el = d.y * 57.3; float s = dot(d, sun_dir); vec3 hz = mix(haze, glow.rgb, pow(clamp(s * 0.5 + 0.5, 0.0, 1.0), glow.a * 2.0));
	if (night > 0.0) {   // stars by chance on a cube's faces, and the moon with its ring of light
		vec3 a = abs(d); vec2 q = a.x > a.y && a.x > a.z ? d.yz / a.x : (a.y > a.z ? d.xz / a.y : d.xy / a.z); float st = 0.0;
		for (int i = 0; i < 2; i++) { vec2 g = q * (70.0 + 60.0 * float(i)) + float(i) * 17.0; vec2 id = floor(g); float r = h21(id); vec2 o = fract(g) - 0.5 - (vec2(h21(id + 3.1), h21(id + 7.7)) - 0.5) * 0.7; float m = pow(h21(id + 1.7), 9.0 - 2.0 * float(i)); st += step(0.72, r) * (0.20 + 1.6 * m) * smoothstep(0.085, 0.0, length(o)) * (0.8 + 0.2 * sin(TIME * (2.0 + 5.0 * r) + r * 40.0)); }
		c += vec3(0.86, 0.92, 1.0) * st * smoothstep(0.02, 0.35, d.y) * (1.0 - smoothstep(0.30, 0.62, dot(c, vec3(0.5)))) * night;
		float md = acos(clamp(s, -1.0, 1.0)) * 57.3; vec3 up = abs(sun_dir.y) > 0.98 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0); vec3 rx = normalize(cross(up, sun_dir)); vec2 mp = vec2(dot(d, rx), dot(d, cross(sun_dir, rx))) * 57.3 / 0.62; float cr = texture(noise_tex, mp * 0.13 + 0.4).b * 0.6 + texture(noise_tex, mp * 0.31 + 0.1).g * 0.4;
		c = mix(c, vec3(0.94, 0.95, 0.90) * (0.72 + 0.42 * cr), smoothstep(0.64, 0.58, md)); c += vec3(0.20, 0.24, 0.32) * (exp(-md * 0.9) * 0.9 + exp(-md * 0.16) * 0.30) * night;
	} else if (disc > 0.0) {
		float ps = max(s, 0.0); c += sun_col * (0.34 * pow(ps, 900.0) + 0.16 * pow(ps, 90.0) + 0.07 * pow(ps, 12.0)) * disc; c = mix(c, mix(c, vec3(1.0, 0.985, 0.93), 0.35 + 0.65 * disc), smoothstep(0.99945, 0.99978, s) * step(0.01, disc));
	}
	c = mix(hz, c, smoothstep(-0.4, sink, el) * 0.72 + 0.28 * smoothstep(sink * 0.4, sink * 3.6, el)); c = clamp(c + flash + (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 160.0, vec3(0.0), vec3(1.0)); ALBEDO = albedo_of(unshow(c));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALPHA = 1.0;
#endif
}
"""
static func sky(key: String) -> ShaderMaterial:
	var L: Dictionary = LOOK[key]
	var m := _mat("sky_" + key, SKY % [Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL, PAINTED, Gfx.SKY_BACK], {"sky_tex": pic("sky%d" % int(L.sky)), "gain": float(L.gain), "mute": float(L.get("mute", 0.0)), "exposure": Gfx.exposure(float(L.exposure)), "haze": Vector3(L.fog[0], L.fog[1], L.fog[2]), "glow": Vector4(L.glow[0], L.glow[1], L.glow[2], L.glow[3]), "disc": float(L.disc), "night": 1.0 if L.has.has("NIGHT") else 0.0,
		"sink": 9.0 if key in ["pine", "mud"] else (5.0 if key == "snow" else 2.6)})
	m.render_priority = Gfx.PRIO_SKY; return m

# ---------------- the river ----------------
## clear, over its own pebbles: what is under it is seen through it, less the deeper it is; the sky and the sun in its ripples, and foam where
## it runs over stones and round the wheels (wakes: where something wades, x z, how fast, how wide)
const WATER := """
shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
%s
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable; uniform vec4 wakes[16]; uniform float level = 0.0; uniform vec3 deep = vec3(0.020, 0.060, 0.055);
varying vec3 wp;
%s
%s
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 wave(vec2 p, float t) { vec2 a = texture(noise_tex, p * 0.11 + vec2(t * 0.055, 0.0)).ba; vec2 b = texture(noise_tex, p * 0.27 + vec2(t * 0.12, t * 0.02)).br; vec2 c = texture(noise_tex, p * 0.83 + vec2(t * 0.22, -t * 0.03)).bg; return (a - 0.5) * 0.5 + (b - 0.5) * 0.32 + (c - 0.5) * 0.18; }
void fragment() {
	vec2 p = wp.xz; float depth = level - land(p); if (depth < -0.04) discard; vec3 to = wp - CAMERA_POSITION_WORLD; float far = length(to); vec3 v = to / far; float e = 0.06; float rush = smoothstep(0.55, 0.10, depth);
	float h = wave(p, TIME).x + wave(p, TIME).y * 0.5; float hx = wave(p + vec2(e, 0.0), TIME).x + wave(p + vec2(e, 0.0), TIME).y * 0.5; float hz = wave(p + vec2(0.0, e), TIME).x + wave(p + vec2(0.0, e), TIME).y * 0.5; vec2 g = vec2(hx - h, hz - h) / e * (0.10 + 0.14 * rush); float foam = 0.0;
	for (int i = 0; i < 16; i++) { vec2 d = p - wakes[i].xy; float l = length(d); if (wakes[i].w <= 0.0 || l > 14.0) continue; float r = l - wakes[i].w; float k = exp(-max(r, 0.0) * 0.55) * min(wakes[i].z * 0.25, 1.0); g += d / max(l, 0.1) * sin(r * 5.5 - TIME * 11.0) * 0.20 * k; foam += k * smoothstep(0.42, 0.75, texture(noise_tex, p * 0.7 + d * 0.1 - TIME * 0.2).b + 0.35 * exp(-max(r, 0.0) * 1.2)); }
	g *= 1.0 - smoothstep(60.0, 500.0, far) * 0.75; vec3 n = normalize(vec3(-g.x, 1.0, -g.y)); vec4 nn = texture(noise_tex, p * 0.9 + vec2(TIME * 0.28, 0.0)); foam += smoothstep(0.22, 0.02, depth) * smoothstep(0.46, 0.74, nn.b * 0.7 + texture(noise_tex, p * 0.23 + vec2(TIME * 0.10, 0.0)).b * 0.5) * 0.8 + rush * smoothstep(0.70, 0.84, nn.b + h * 0.6) * 0.7; foam = clamp(foam, 0.0, 1.0);
	float fr = 0.02 + 0.98 * pow(1.0 - clamp(-dot(v, n), 0.0, 1.0), 5.0); vec3 r = reflect(v, n); r.y = abs(r.y) + 0.02; r = normalize(r); vec4 mk = mix(mask_at(p), vec4(1.0, 1.0, 1.0, 0.0), seam(p));
	// what stands on the far bank, in it: the hills as the heights have them, along the way the look goes on
	vec3 sk = unshow(min(painted(r), vec3(1.0))); float hit = 0.0; vec3 hc = vec3(0.0); float t = 6.0; for (int i = 0; i < 12; i++) { vec3 q = wp + r * t; float l = land(q.xz) + 9.0 * smoothstep(0.1, 0.4, wide_at(q.xz).g); if (q.y < l) { hit = 1.0; vec4 w = wide_at(q.xz); hc = mix(vec3(0.085, 0.10, 0.040), vec3(0.030, 0.050, 0.020), smoothstep(0.1, 0.4, w.g)) * (0.35 + 0.9 * w.r); break; } t *= 1.45; } sk = mix(sk, hc, hit * 0.9);
	float murk = 1.0 - exp(-max(depth, 0.0) / max(-v.y, 0.12) * 0.55); vec3 body = deep * (0.5 + 0.8 * mk.r);
	v_sun = mk.r * mk.g; f0 = 0.02; occ = 1.0; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ROUGHNESS = mix(0.06, 0.6, foam) + smoothstep(100.0, 900.0, far) * 0.12; SPECULAR = 0.3;
	float a = clamp(max(max(fr, murk * 0.92), foam), 0.0, 1.0) * smoothstep(-0.03, 0.05, depth); ALBEDO = albedo_of(vec3(0.80, 0.83, 0.84) * foam / max(a, 0.05)); EMISSION = albedo_of((sk * fr + body * murk * (1.0 - fr)) * (1.0 - foam) / max(a, 0.05)); ALPHA = a; HAZE
}
"""
static func water(key: String) -> ShaderMaterial:
	var L: Dictionary = LOOK[key]; return _mat("water_" + key, WATER % [AirbaseArt.HEAD + Gfx.ALBEDO_GLSL + "uniform float exposure = 1.0;\n" + Gfx.UNSHOW_GLSL + LIT, LAND_GLSL, PAINTED] + LIGHT, {"sky_tex": pic("sky%d" % int(L.sky)), "gain": float(L.gain), "mute": float(L.get("mute", 0.0)), "exposure": Gfx.exposure(float(L.exposure))})
