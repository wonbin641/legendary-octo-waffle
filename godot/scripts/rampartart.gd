class_name RampartArt
## What stage 2-1 is made of (1.102.0, the owner's video of a wall and the dead heaping up at it): cast concrete with its
## streaks and rust, blue paint flaking off the steel, planks, canvas, burlap, the earth-filled baskets the firing step is
## built of, the tan earth of the field, the razor wire, the overcast sky. Shapes are an ArtKit's (its paint says a colour, how
## metal and rough, and one of the patterns below), standing where they stand in the world: the patterns go by the place.

const PLAIN := 0; const CONC := 1; const STEEL := 2; const DECK := 4; const CANVAS := 5; const SACK := 6; const HESCO := 7; const LEAF := 8; const GLASS := 9

static var _mat: ShaderMaterial = null
static var _ground: ShaderMaterial = null
static var _sky: ShaderMaterial = null
static var _wire: ArrayMesh = null

const SOLID := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, fog_disabled%s;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 wp; varying vec3 wn;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
global uniform float yard_plain;
vec4 tri(vec3 p, vec3 n) {
	if (yard_plain > 0.5) {   // (낮음: read once, on the plane the surface faces most: World.gfx_apply, 1.105.0)
		vec3 a = abs(n); vec2 q = a.y >= max(a.x, a.z) ? p.xz + 0.37 : (a.x > a.z ? p.yz : p.xy + 0.71); return texture(noise_tex, q);
	}
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float spec = 0.4; float h = 0.0;
	int pat = int(UV2.x + 0.5); int grp = int(UV2.y + 0.5);
	float nk = 1.0 - smoothstep(14.0, 42.0, length(VERTEX));
	vec3 n = normalize(wn); float side = 1.0 - smoothstep(0.35, 0.75, abs(n.y));
	float u = abs(n.x) > abs(n.z) ? wp.z : wp.x;   // (along the face)
	if (pat == 1) {   // cast concrete: clouded, water run down it, rust off the steel, pores, earth splashed up its foot
		vec4 a = tri(wp * 0.19, n); vec4 b = tri(wp * 1.3, n); vec4 c = tri(wp * 5.0, n);
		base *= 0.98 + (a.b - 0.5) * 0.6 + (b.b - 0.5) * 0.3 + (c.b - 0.5) * 0.16 * nk;
		float s1 = texture(noise_tex, vec2(u * 0.37, wp.y * 0.021 + 0.3)).b; float s2 = texture(noise_tex, vec2(u * 1.9 + 0.2, wp.y * 0.05)).b;
		float run = smoothstep(0.5, 0.74, s1 * 0.6 + s2 * 0.4) * side;
		base = mix(base, base * vec3(0.56, 0.57, 0.55), run * 0.75);
		float ru = smoothstep(0.66, 0.8, texture(noise_tex, vec2(u * 0.83 + 0.61, wp.y * 0.017 + 0.1)).b + (s2 - 0.5) * 0.2) * side;
		base = mix(base, lin(vec3(0.44, 0.29, 0.18)), ru * 0.42);
		float pore = (1.0 - smoothstep(0.05, 0.13, c.g)) * step(0.45, b.b) * nk;
		base *= 1.0 - pore * 0.45; h -= pore * 0.004;
		float cr = (1.0 - smoothstep(0.004, 0.016, tri(wp * 0.41, n).a)) * smoothstep(0.52, 0.66, a.b) * nk;
		base *= 1.0 - cr * 0.55; h -= cr * 0.004;
		float foot = smoothstep(0.9, 0.0, wp.y + (b.b - 0.5) * 0.7) * side;
		base = mix(base, lin(vec3(0.47, 0.4, 0.29)), foot * 0.6);
		h += (b.b - 0.5) * 0.008 + (c.r - 0.5) * 0.0016;
		rough = clamp(rough - run * 0.12, 0.3, 1.0);
	} else if (pat == 2) {   // painted steel, the paint flaking off rust
		vec4 a = tri(wp * 0.45, n); vec4 b = tri(wp * 3.1, n);
		float r = smoothstep(0.54, 0.66, a.b * 0.7 + b.b * 0.3);
		vec3 rust = mix(lin(vec3(0.27, 0.175, 0.12)), lin(vec3(0.41, 0.285, 0.2)), b.b);
		float edge = r * (1.0 - r) * 4.0;
		base = mix(base * (0.86 + 0.3 * b.b), rust, r); base = mix(base, base * 0.6, edge * 0.5 * nk);
		float s2 = texture(noise_tex, vec2(u * 2.3, wp.y * 0.06)).b;
		base = mix(base, rust * 0.8, smoothstep(0.58, 0.76, s2) * side * 0.35);
		metal *= 1.0 - r * 0.8; rough = mix(rough, 0.88, r); h += r * 0.0016 * nk + (b.b - 0.5) * 0.002 * r;
	} else if (pat == 4) {   // planks: the grain along x (group 0), up (1) or z (2)
		vec3 q = grp == 1 ? wp.yxz : (grp == 2 ? wp.zxy : wp.xyz);
		vec3 m = grp == 1 ? n.yxz : (grp == 2 ? n.zxy : n);
		vec4 g = tri(q * vec3(0.35, 4.2, 4.2), m); vec4 b = tri(wp * 0.8, n);
		base *= 0.74 + 0.46 * g.b + (b.b - 0.5) * 0.35;
		base = mix(base, base * vec3(0.55, 0.52, 0.5), smoothstep(0.55, 0.75, g.r) * 0.6 * nk);
		h += (g.b - 0.5) * 0.004;
	} else if (pat == 5) {   // canvas: soft folds, faded where the sun has been at it
		vec4 a = tri(wp * 0.33, n); vec4 b = tri(wp * vec3(2.4, 0.7, 2.4), n);
		base *= 0.92 + (a.b - 0.5) * 0.4 + (b.b - 0.5) * 0.22;
		base = mix(base, base * vec3(1.2, 1.16, 1.06), smoothstep(0.3, 1.0, n.y) * 0.35);
		h += (b.b - 0.5) * 0.02; spec = 0.2;
	} else if (pat == 6) {   // burlap: its weave, stained
		vec4 a = tri(wp * 1.1, n); float w = sin(u * 420.0) * sin((wp.y + wp.z * n.y) * 420.0);
		base *= 0.92 + (a.b - 0.5) * 0.6 + w * 0.05 * nk; h += w * 0.0008 * nk + (a.b - 0.5) * 0.006; spec = 0.15;
	} else if (pat == 7) {   // the baskets of earth: felt behind a welded mesh, bulging
		vec4 a = tri(wp * 0.6, n); vec4 b = tri(wp * 3.0, n);
		base *= 0.9 + (a.b - 0.5) * 0.5 + (b.b - 0.5) * 0.2;
		base = mix(base, base * vec3(0.7, 0.66, 0.6), smoothstep(0.5, 0.75, texture(noise_tex, vec2(u * 0.6, wp.y * 0.05)).b) * side * 0.6);
		vec2 c = abs(fract(vec2(u, side > 0.5 ? wp.y : wp.z) / 0.1) - 0.5);
		float near_k = 1.0 - smoothstep(7.0, 20.0, length(VERTEX));
		float line = max(smoothstep(0.455, 0.475, c.x), smoothstep(0.455, 0.475, c.y)) * near_k;
		base = mix(base, lin(vec3(0.5, 0.5, 0.48)), line * 0.75); metal = line * 0.5; h += line * 0.004 + (a.b - 0.5) * 0.03; spec = 0.25;
	} else if (pat == 8) {   // leaves
		vec4 a = tri(wp * 0.5, n); vec4 b = tri(wp * 2.2, n);
		base *= 0.62 + 0.5 * a.b + 0.45 * b.b; base *= 0.75 + 0.25 * n.y; spec = 0.1;
	} else if (pat == 9) { rough = 0.08; spec = 0.6; base *= 0.8 + 0.4 * texture(noise_tex, wp.xy * 0.3).b; }
	else { vec4 a = tri(wp * 1.4, n); base *= 0.92 + (a.b - 0.5) * 0.3; base = mix(base, lin(vec3(0.45, 0.38, 0.28)), smoothstep(0.55, 0.0, wp.y) * step(0.0, wp.y) * side * 0.35); }
	base *= 0.72 + 0.28 * smoothstep(-0.05, 0.5, n.y + 0.6);   // (a little darker underneath)
	vec3 dpx = dFdx(VERTEX); vec3 dpy = dFdy(VERTEX); float hx = dFdx(h); float hy = dFdy(h);
	vec3 r1 = cross(dpy, NORMAL); vec3 r2 = cross(NORMAL, dpx); float det = dot(dpx, r1);
	vec3 gr = sign(det) * (hx * r1 + hy * r2);
	NORMAL = normalize(mix(NORMAL, normalize(abs(det) * NORMAL - gr), nk));
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec;
}
"""

## everything solid here wears this one material (its colours and patterns are the corners' own)
static func mat() -> ShaderMaterial:
	if _mat == null:
		var sh := Shader.new(); sh.code = SOLID % ["", Gfx.ALBEDO_GLSL]
		_mat = ShaderMaterial.new(); _mat.shader = sh; _mat.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return _mat
## the same for what moves (2-N's gates, (다음 버전)): its patterns are its own, not the place's, so they go with it
## the same with some of it left out, dot by dot (a roof the camera from behind you looks in through, 2-N): cut, 0 (all of it there) to 1
static func cut_mat() -> ShaderMaterial:
	if _cut == null:
		_cut = Shader.new(); _cut.code = (SOLID % ["", Gfx.ALBEDO_GLSL]).replace("void fragment() {", """uniform float cut = 0.0;
void fragment() {
	if (cut > 0.004) {
		ivec2 px = ivec2(FRAGCOORD.xy) % 4; int bx = px.x ^ px.y; int bay = ((bx & 1) << 3) | ((px.y & 1) << 2) | (bx & 2) | ((px.y & 2) >> 1);
		if ((float(bay) + 0.5) / 16.0 < cut) discard;
	}""")
	var m := ShaderMaterial.new(); m.shader = _cut; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); return m
static var _cut: Shader = null

static var _own: ShaderMaterial = null
static func own_mat() -> ShaderMaterial:
	if _own == null:
		var sh := Shader.new(); sh.code = (SOLID % ["", Gfx.ALBEDO_GLSL]).replace("wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);", "wp = VERTEX; wn = NORMAL;")
		_own = ShaderMaterial.new(); _own.shader = sh; _own.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return _own

## the earth of the field (north of the wall, z below 0): tan and trampled, wheel ruts, dry grass in patches, stones, dark and
## damp along the wall's foot, and the blood that soaks into it where they fall (soak: one for each place they heap up at);
## south of it the yard's gravel
const GROUND := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 soak = vec4(0.0);
uniform vec4 zones = vec4(-27.0, -9.0, 9.0, 27.0);
varying vec3 wp;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float rut(float d) { return exp(-pow((abs(abs(d) - 0.86) - 0.0) / 0.17, 2.0)); }
void fragment() {
	vec2 p = wp.xz; float far = length(VERTEX); float nk = 1.0 - smoothstep(12.0, 40.0, far);
	vec4 a = texture(noise_tex, p * 0.021); vec4 b = texture(noise_tex, p * 0.13 + 0.31); vec4 c = texture(noise_tex, p * 0.83 + 0.7); vec4 d = texture(noise_tex, p * 2.9);
	vec3 col = mix(lin(vec3(0.545, 0.475, 0.37)), lin(vec3(0.665, 0.595, 0.485)), smoothstep(0.3, 0.7, a.b * 0.6 + b.b * 0.4));
	col *= 0.86 + 0.28 * c.b + (d.b - 0.5) * 0.24 * nk;
	float h = (b.b - 0.5) * 0.03 + (c.b - 0.5) * 0.02 + (d.b - 0.5) * 0.006 * nk;
	float stone = (1.0 - smoothstep(0.1, 0.2, d.g)) * step(0.52, c.b) * nk;
	col = mix(col, lin(vec3(0.6, 0.57, 0.52)) * (0.7 + 0.6 * a.g), stone * 0.7); h += stone * 0.01;
	float rough = 0.95;
	if (p.y < 0.2) {
		// the ruts of what drove here: along the wall, and in from the road
		float r = max(rut(p.y + 13.5 + 1.6 * sin(p.x * 0.06) + (b.b - 0.5) * 0.4), rut(p.x - 6.0 - 7.0 * sin(p.y * 0.045) + (b.b - 0.5) * 0.4));
		r = max(r, 0.7 * rut(p.x + 31.0 + 0.12 * p.y + (b.b - 0.5) * 0.5));
		col = mix(col, col * vec3(0.7, 0.67, 0.62), r * 0.65); h -= r * 0.03;
		// dry grass: in patches, more of it far out and by the wall
		float g = smoothstep(0.5, 0.68, a.b * 0.45 + b.b * 0.4 + c.b * 0.15 + 0.1 * smoothstep(-50.0, -85.0, p.y) + 0.05 * smoothstep(-6.0, -2.0, p.y));
		col = mix(col, mix(lin(vec3(0.42, 0.43, 0.25)), lin(vec3(0.56, 0.53, 0.33)), c.b), g * 0.7 * (1.0 - r * 0.8));
		float foot = exp(p.y * 0.9); col *= 1.0 - 0.45 * foot;   // (the damp shade under the wall)
		vec4 dz = vec4(p.x) - zones; vec4 q = exp(-(dz * dz) / 14.0) * soak;
		float s = (q.x + q.y + q.z + q.w) * smoothstep(-9.0, -2.0, p.y + (b.b - 0.5) * 6.0);
		s = smoothstep(0.25, 0.75, s + (b.b - 0.5) * 0.5 + (c.b - 0.5) * 0.3) * min(1.0, s * 2.0);
		col = mix(col, vec3(0.055, 0.006, 0.004), s * 0.82); rough = mix(rough, 0.42, s);
	} else {   // the yard: gravel, driven grey
		vec3 gv = mix(lin(vec3(0.47, 0.455, 0.42)), lin(vec3(0.6, 0.58, 0.53)), c.b) * (0.8 + 0.4 * d.g);
		float dust = smoothstep(0.35, 0.65, a.b * 0.5 + b.b * 0.5);
		col = mix(gv, col * 0.92, dust * 0.65); h += (d.g - 0.5) * 0.012 * nk;
		float r = rut(p.y - 13.0 + 0.8 * sin(p.x * 0.09)); col *= 1.0 - r * 0.22;
		col *= 1.0 - 0.4 * exp(-(p.y - 4.0) * 1.1) * step(4.0, p.y);
	}
	vec3 dpx = dFdx(VERTEX); vec3 dpy = dFdy(VERTEX); float hx = dFdx(h); float hy = dFdy(h);
	vec3 r1 = cross(dpy, NORMAL); vec3 r2 = cross(NORMAL, dpx); float det = dot(dpx, r1);
	vec3 gr = sign(det) * (hx * r1 + hy * r2);
	NORMAL = normalize(mix(NORMAL, normalize(abs(det) * NORMAL - gr), nk));
	ALBEDO = albedo_of(col); ROUGHNESS = rough; SPECULAR = 0.25;
}
"""
static func ground() -> ShaderMaterial:
	if _ground == null:
		var sh := Shader.new(); sh.code = GROUND % Gfx.ALBEDO_GLSL
		_ground = ShaderMaterial.new(); _ground.shader = sh; _ground.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	_ground.set_shader_parameter("soak", Vector4.ZERO)
	return _ground

## an overcast sky: grey cloud in layers, thin and bright toward the sun; behind everything, as every sky is (Gfx.SKY_BACK)
const SKY := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, shadows_disabled;
#else
render_mode unshaded, fog_disabled, cull_front, shadows_disabled;
#endif
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 horizon; uniform vec3 zenith; uniform vec3 glow; uniform vec3 sun_dir = vec3(0.3, 0.7, 0.6);
varying vec3 dir;
%s
void vertex() {
	dir = VERTEX;
%s}
void fragment() {
	vec3 d = normalize(dir); float h = max(d.y, 0.0);
	vec3 c = mix(horizon, zenith, smoothstep(0.0, 0.5, h));
	vec2 q = d.xz / (h + 0.13) * 0.055 + vec2(TIME * 0.0006, TIME * 0.0002);
	float a = texture(noise_tex, q).b; float b = texture(noise_tex, q * 2.7 + 0.3 + a * 0.05).b; float e = texture(noise_tex, q * 0.43 + 0.6).b;
	float n = e * 0.5 + a * 0.34 + b * 0.16;
	float k = smoothstep(0.02, 0.2, h);
	float sun = pow(max(dot(d, normalize(sun_dir)), 0.0), 5.0);
	c = mix(c, c * mix(0.7, 1.32, smoothstep(0.36, 0.64, n)), k);          // the undersides darker, thin places brighter
	c += glow * (sun * (0.35 + 0.9 * smoothstep(0.42, 0.62, n)) + 0.25 * exp(-h * 14.0));
	ALBEDO = albedo_of(c);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALPHA = 1.0;
#endif
}
"""
static func sky(S: Dictionary) -> ShaderMaterial:
	if _sky == null:
		var sh := Shader.new(); sh.code = SKY % [Gfx.ALBEDO_GLSL, Gfx.SKY_BACK]
		_sky = ShaderMaterial.new(); _sky.shader = sh; _sky.render_priority = Gfx.PRIO_SKY; _sky.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	for k: String in ["zenith", "glow"]: _sky.set_shader_parameter(k, Vector3(S[k][0], S[k][1], S[k][2]))
	var H: Array = S.get("horizon", S.fog); _sky.set_shader_parameter("horizon", Vector3(H[0], H[1], H[2]))
	var O: Array = S.sunOff; _sky.set_shader_parameter("sun_dir", Vector3(O[0], O[1], O[2]).normalized())
	return _sky

# ---------------- shapes ----------------
## a rolled steel beam from a to b, its web's edge toward `up`: h tall, w wide (an H when they are the same)
static func ibeam(k: ArtKit, a: Vector3, b: Vector3, h: float, w: float, up := Vector3.UP, tf := 0.022, tw := 0.016) -> void:
	var d := b - a; var l := d.length()
	if l < 0.001: return
	k.toward((a + b) * 0.5, d / l, up)
	var hz := l * 0.5; var hh := h * 0.5; var hw := w * 0.5
	k.slab(-hw, hh - tf, -hz, hw, hh, hz, true); k.slab(-hw, -hh, -hz, hw, -hh + tf, hz, true)
	k.quad(Vector3(tw, -hh + tf, -hz), Vector3(tw, -hh + tf, hz), Vector3(tw, hh - tf, hz), Vector3(tw, hh - tf, -hz), Vector3.RIGHT)
	k.quad(Vector3(-tw, -hh + tf, -hz), Vector3(-tw, -hh + tf, hz), Vector3(-tw, hh - tf, hz), Vector3(-tw, hh - tf, -hz), Vector3.LEFT)
	k.quad(Vector3(-tw, -hh, -hz), Vector3(tw, -hh, -hz), Vector3(tw, hh, -hz), Vector3(-tw, hh, -hz), Vector3.FORWARD)
	k.quad(Vector3(-tw, -hh, hz), Vector3(tw, -hh, hz), Vector3(tw, hh, hz), Vector3(-tw, hh, hz), Vector3.BACK)
	k.pop()

## a square bar from a to b
static func bar(k: ArtKit, a: Vector3, b: Vector3, t: float, up := Vector3.UP) -> void:
	var d := b - a; var l := d.length()
	if l < 0.001: return
	k.toward((a + b) * 0.5, d / l, up); k.slab(-t * 0.5, -t * 0.5, -l * 0.5, t * 0.5, t * 0.5, l * 0.5, true); k.pop()

## one length of razor wire (2.5 m of it, round the x axis through the origin): two coils wound against each other, the way a
## concertina of it opens, with its blades. Where they have gone over, the horde has it trodden flat (Rampart.wire_down)
const COIL_R := 0.29
static func wire() -> ArrayMesh:
	if _wire != null: return _wire
	var k := ArtKit.new(); k.paint(Color("9aa0a2"), 0.75, 0.42, PLAIN)
	var L := 2.5; var turns := 7.0; var per := 14
	for w in 2:
		var path := PackedVector3Array(); var n := int(turns * per)
		for i in n + 1:
			var t := float(i) / n; var a := (t * turns * TAU + w * PI) * (1.0 if w == 0 else -1.0)
			var r := COIL_R * (1.0 + 0.06 * sin(t * 23.0 + w))
			path.push_back(Vector3((t - 0.5) * L + 0.035 * sin(a * 2.0), sin(a) * r, cos(a) * r))
		k.tube(path, 0.0036, 3, false)
		for i in range(0, n, 2):   # the blades: a flat little bow tie across the wire
			var p := (path[i] + path[i + 1]) * 0.5; var d := (path[i + 1] - path[i]).normalized(); var o := Vector3(0, p.y, p.z).normalized(); var s := d.cross(o)
			for q: Vector3 in [o, s]:
				var e := q * 0.021; var f := d * 0.013
				k.quad(p - e - f, p + e + f, p + e - f, p - e + f, d.cross(q))
	_wire = k.mesh()
	return _wire

## a tuft of dry grass, its foot at the origin
static func tuft(blades := 9, seed_n := 1) -> ArrayMesh:
	var k := ArtKit.new(); var R := RandomNumberGenerator.new(); R.seed = 4400 + seed_n
	for i in blades:
		var a := R.randf() * TAU; var lean := R.randf_range(0.1, 0.5); var hh := R.randf_range(0.16, 0.42); var w := R.randf_range(0.008, 0.014)
		var d := Vector3(cos(a), 0, sin(a)); var s := Vector3(-d.z, 0, d.x) * w; var b := d * R.randf_range(0.0, 0.1)
		k.paint(Color("8b8450").lerp(Color("6d7442"), R.randf()).darkened(R.randf() * 0.15), 0.0, 0.9)
		var m := b + d * lean * hh * 0.4 + Vector3.UP * hh * 0.55; var t := b + d * lean * hh * 1.2 + Vector3.UP * hh
		var up := Vector3(0, 1, 0)   # (lit as the ground is: from above, whichever way it faces)
		for sgn: float in [1.0, -1.0]:
			var i0 := k._v(b - s, up); var i1 := k._v(b + s, up); var i2 := k._v(m + s * 0.7, up); var i3 := k._v(m - s * 0.7, up); var i4 := k._v(t, up)
			if sgn > 0.0: k.idx.append_array([i0, i1, i2, i0, i2, i3, i3, i2, i4])
			else: k.idx.append_array([i0, i2, i1, i0, i3, i2, i3, i4, i2])
	return k.mesh()

## a tree far off: a trunk and a crown of a few lumps of leaves, `h` tall
static func tree(k: ArtKit, x: float, z: float, h: float, R: RandomNumberGenerator) -> void:
	k.paint(Color("4a4036"), 0.0, 0.95, DECK, 1); k.at(Vector3(x, 0, z)); k.cyl(h * 0.022, h * 0.012, h * 0.5, 5, false); k.pop()
	var c := Color("4c5b3a").lerp(Color("5f6a3f"), R.randf()).darkened(R.randf() * 0.2); k.paint(c, 0.0, 0.95, LEAF)
	for i in R.randi_range(3, 5):
		var r := h * R.randf_range(0.17, 0.27); var a := R.randf() * TAU; var o := h * R.randf_range(0.02, 0.16)
		k.ball(Vector3(x + cos(a) * o, h * R.randf_range(0.42, 0.84), z + sin(a) * o), Vector3(r, r * R.randf_range(0.7, 0.95), r), 7, 5)
