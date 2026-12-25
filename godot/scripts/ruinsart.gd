class_name RuinsArt
## What stage 2-2 is made of (1.102.0, the owner's picture of the giant over a ruined city and the video of him eating the dead
## in its street): the storm's sky with the one bright place in it, wet asphalt that gives back the fires and the sky, soot and
## rain on concrete, burnt cars, tanks, the flames, the smoke leaning in the wind, the rain, the sparks on the air.
## The solids wear one material (their colours and patterns are the corners' own, as RampartArt's), the patterns by the place.

const PLAIN := 0; const CONC := 1; const STEEL := 2; const CAR := 3; const GLASS := 4; const TOWER := 5; const BRICK := 6; const RUBBLE := 7; const ROAD := 8; const WOOD := 9; const ARMOR := 10; const SACK := 11; const HAZARD := 13; const STORE := 14; const TRACK := 12
const FIRES := 14          # as many fires as the shaders are told of
## where the cloud is thin: a cold light through it, from behind him as he comes (the picture's)
const PATCH := Vector3(-0.42, 0.52, -0.74)

static var _mat: ShaderMaterial = null; static var _own: ShaderMaterial = null
static var _ground: ShaderMaterial = null
static var _sky: ShaderMaterial = null

## the storm overhead: d the way looked, fine how much of its small cloud (0: none, for what the wet road gives back). Its dark
## bellies, their edges lit from the bright place, the haze over the city; and lightning in it (flash, about flash_dir)
const STORM := """
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 patch_dir = vec3(-0.42, 0.52, -0.74);
uniform vec3 haze = vec3(0.16, 0.19, 0.2);
uniform vec4 storm_flash = vec4(0.0);   // (lightning: about which way, how bright)
float ch(vec2 p) { vec3 p3 = fract(vec3(p.xyx) * 0.1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
float cn(vec2 p) {   // (worked out, not looked up: a picture's 256 steps would show as stairs, spread so wide over the sky)
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(ch(i), ch(i + vec2(1.0, 0.0)), f.x), mix(ch(i + vec2(0.0, 1.0)), ch(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec3 storm(vec3 d, float fine) {
	float h = max(d.y, 0.0); vec3 pd = normalize(patch_dir);
	vec2 e = d.xz / (h + 0.22); vec2 q = e * 1.15 + vec2(TIME * 0.011, TIME * 0.005) + 40.0; vec2 to = normalize(pd.xz / (pd.y + 0.22) - e + 1e-4);
	float w = cn(q * 0.62 + 3.0); float a = cn(q * 1.3 + (w - 0.5) * 1.1 + 11.0); float n = w * 0.5 + a * 0.5; float rim = 0.0; float lump = 0.0;
	if (fine > 0.0) {   // its bellies: rounded, creased between them, each lit on the side toward the bright place
		mat2 tw = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)); vec2 p = tw * q; vec2 o = tw * to;
		float b = cn(p * 2.7 + a * 0.9); float c = cn(p * 5.9 + b * 0.7 + 7.0); float g = cn(p * 12.7 + c * 0.6 + 3.0); float k = cn(p * 27.0 + g * 0.5);
		float b2 = cn((p + o * 0.13) * 2.7 + a * 0.9); float c2 = cn((p + o * 0.065) * 5.9 + b * 0.7 + 7.0); float g2 = cn((p + o * 0.03) * 12.7 + c * 0.6 + 3.0);
		lump = (abs(b * 2.0 - 1.0) * 0.55 + abs(c * 2.0 - 1.0) * 0.3 + abs(g * 2.0 - 1.0) * 0.15);
		n = w * 0.34 + a * 0.3 + b * 0.17 + c * 0.1 + g * 0.06 + k * 0.03;
		rim = clamp((b2 - b) * 1.5 + (c2 - c) * 1.0 + (g2 - g) * 0.6, -0.7, 1.0);
	}
	float thin = smoothstep(0.4, 0.68, n); float near = max(dot(d, pd), 0.0); float nr = pow(near, 5.0);
	vec3 c0 = mix(vec3(0.0135, 0.0195, 0.0225), vec3(0.075, 0.1, 0.112), thin * thin);
	c0 *= 1.0 + rim * (0.7 + 1.5 * nr) + (lump - 0.35) * 1.5 * (1.0 - thin);
	c0 += vec3(0.05, 0.068, 0.076) * nr * (0.25 + 1.1 * thin);
	c0 += vec3(0.68, 0.8, 0.84) * pow(near, 34.0) * smoothstep(0.42, 0.66, n + 0.12 * pow(near, 60.0) + rim * 0.12);
	c0 = mix(haze, c0, smoothstep(-0.02, 0.34, h + (n - 0.5) * 0.22));
	float f = storm_flash.w * (0.12 + pow(max(dot(d, normalize(storm_flash.xyz + vec3(0.0, 1e-4, 0.0))), 0.0), 3.0));
	return c0 + vec3(0.62, 0.74, 1.0) * f * (0.25 + 1.2 * thin + max(rim, 0.0));
}
"""
const SKY := """
shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, shadows_disabled;
#else
render_mode unshaded, fog_disabled, cull_front, shadows_disabled;
#endif
varying vec3 dir;
%s
%s
void vertex() {
	dir = VERTEX;
%s}
void fragment() {
	ALBEDO = albedo_of(storm(normalize(dir), 1.0));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALPHA = 1.0;
#endif
}
"""
static func sky(S: Dictionary) -> ShaderMaterial:
	if _sky == null:
		var sh := Shader.new(); sh.code = SKY % [Gfx.ALBEDO_GLSL, STORM, Gfx.SKY_BACK]
		_sky = ShaderMaterial.new(); _sky.shader = sh; _sky.render_priority = Gfx.PRIO_SKY
	_weather(_sky, S); return _sky
static func _weather(m: ShaderMaterial, S: Dictionary) -> void:
	m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("patch_dir", PATCH)
	m.set_shader_parameter("haze", Gfx.scene_for(Vector3(S.fog[0], S.fog[1], S.fog[2]), float(S.exposure)))   # (as the fog layer shows it over what is far off)

## the light of the fires on what stands round them (those the game's own lamps are not at just now: fire[i].w how strong), and
## what of the storm the wet gives back
const LIT := """
uniform vec4 fire[14]; uniform float flick = 1.0;
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
float hash(vec2 p) { vec3 p3 = fract(vec3(p.xyx) * 0.1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
vec3 warm(vec3 p, vec3 n) {
	float s = 0.0;
	for (int i = 0; i < 14; i++) {
		if (fire[i].w <= 0.0) continue;
		vec3 l = fire[i].xyz - p; float d2 = dot(l, l);
		s += fire[i].w * max(dot(n, l) / sqrt(d2 + 0.01) * 0.75 + 0.25, 0.0) / (1.0 + d2 * 0.075);
	}
	return vec3(1.0, 0.4, 0.115) * s * flick;
}
"""

const SOLID := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, fog_disabled;
varying vec3 wp; varying vec3 wn; varying vec3 at; varying vec3 an;
%s
%s
%s
global uniform float yard_plain;
vec4 tri(vec3 p, vec3 n) {
	if (yard_plain > 0.5) {   // (낮음: read once, on the plane the surface faces most: World.gfx_apply, 1.105.0)
		vec3 a = abs(n); vec2 q = a.y >= max(a.x, a.z) ? p.xz + 0.37 : (a.x > a.z ? p.yz : p.xy + 0.71); return texture(noise_tex, q);
	}
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	at = %s; an = %s;   // (where the patterns go by: the place, or, on what moves about, the thing's own)
}
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float spec = 0.45; float h = 0.0; float wet = 1.0; vec3 emis = vec3(0.0);
	int pat = int(UV2.x + 0.5); int grp = int(UV2.y + 0.5);
	float far = length(VERTEX); float nk = 1.0 - smoothstep(16.0, 48.0, far);
	vec3 n = normalize(an); float side = 1.0 - smoothstep(0.35, 0.75, abs(n.y));
	float u = abs(n.x) > abs(n.z) ? at.z : at.x; vec4 a = tri(at * 0.17, n); vec4 b = tri(at * 1.2, n);
	// (its relief: the small of it by the screen, near; the large by the noise a little way to either side, G, on the plane it
	// faces most: by the screen alone it was drawn in rows of dashes a few metres off)
	vec3 aw = abs(n); bool lies = aw.y >= max(aw.x, aw.z) * 0.85; bool sideways = !lies && aw.x > aw.z; vec2 q = lies ? at.xz : (sideways ? at.zy : at.xy); vec2 sl = vec2(0.0);
	float px = far * 0.0014 / max(abs(dot(NORMAL, VIEW)), 0.22); float close = 1.0 - smoothstep(3.0, 11.0, far);
	if (pat == 1) {   // concrete: clouded, black where the rain has run down it and the fire been at it
		vec4 c = tri(at * 4.7, n);
		base *= 0.9 + (a.b - 0.5) * 0.75 + (b.b - 0.5) * 0.4 + (c.b - 0.5) * 0.22 * nk;
		float s1 = texture(noise_tex, vec2(u * 0.33, at.y * 0.018 + 0.3)).b; float s2 = texture(noise_tex, vec2(u * 1.7 + 0.2, at.y * 0.045)).b;
		float run = smoothstep(0.46, 0.7, s1 * 0.6 + s2 * 0.4) * side;
		base = mix(base, base * vec3(0.4, 0.42, 0.43), run * 0.85);
		float soot = smoothstep(0.46, 0.86, a.b * 0.8 + b.b * 0.2 + COLOR.a * 0.6);
		base = mix(base, base * 0.22, soot * 0.85);
		float cr = (1.0 - smoothstep(0.004, 0.02, tri(at * 0.37, n).a)) * smoothstep(0.46, 0.6, b.b) * nk;
		float pore = (1.0 - smoothstep(0.05, 0.14, c.g)) * step(0.45, b.b) * nk;
		base *= (1.0 - cr * 0.6) * (1.0 - pore * 0.45); h -= cr * 0.005 + pore * 0.004;
		h += (c.r - 0.5) * 0.002; rough = clamp(rough - run * 0.25, 0.25, 1.0);
		float el = max(0.012, px); float ll = log2(max(px * 307.0, 1.0)); float k0 = textureLod(noise_tex, q * 1.2, ll).b; sl = vec2(textureLod(noise_tex, (q + vec2(el, 0.0)) * 1.2, ll).b - k0, textureLod(noise_tex, (q + vec2(0.0, el)) * 1.2, ll).b - k0) / el * 0.009;
	} else if (pat == 2) {   // painted steel gone to rust
		vec4 c = tri(at * 3.1, n);
		float r = smoothstep(0.44, 0.58, b.b * 0.65 + c.b * 0.35);
		vec3 rust = mix(lin(vec3(0.2, 0.12, 0.08)), lin(vec3(0.38, 0.23, 0.14)), c.b);
		base = mix(base * (0.7 + 0.5 * c.b), rust, r); metal *= 1.0 - r * 0.8; rough = mix(rough, 0.85, r); h += r * 0.0016 * nk;
	} else if (pat == 3) {   // a car burnt out: rust, grey where the ash lies, black where it burned longest, and a sheet or two of its paint left (each as wide as a door: in small specks they made granite of it)
		vec4 c = tri(at * 3.7, n); vec4 e = tri(at * 11.0, n); vec4 z1 = tri(at * 0.13 + 0.4, n); vec4 z2 = tri(at * 0.31 + 0.1, n); float lo = 1.0 - smoothstep(0.25, 0.8, at.y);
		float pk = z1.r * 0.72 + z2.r * 0.2 - lo * 0.12 + (b.b - 0.5) * 0.1 + (c.b - 0.5) * 0.13 + (e.b - 0.5) * 0.12 * nk; float left = smoothstep(0.63, 0.645, pk); float rim = smoothstep(0.5, 0.63, pk) * (1.0 - left);   // (its edge flaked, and scorched round about)
		vec3 rust = mix(lin(vec3(0.21, 0.135, 0.1)), lin(vec3(0.37, 0.225, 0.14)), smoothstep(0.3, 0.72, z2.r * 0.5 + b.b * 0.3 + c.b * 0.2)) * (0.86 + 0.28 * e.b);
		float ash = smoothstep(0.2, 0.9, n.y) * smoothstep(0.35, 0.7, b.b * 0.5 + z2.r * 0.5); rust = mix(rust, lin(vec3(0.34, 0.33, 0.32)) * (0.7 + 0.5 * c.b), max(ash * 0.55, smoothstep(0.6, 0.8, z2.b * 0.4 + a.r * 0.6) * 0.4));
		float blk = smoothstep(0.42, 0.66, (1.0 - z1.r) * 0.62 + (1.0 - z2.r) * 0.24 + b.b * 0.14 + lo * 0.12);
		vec3 burnt = mix(rust, vec3(0.013) + rust * 0.14, clamp(blk * 0.88 + rim * 0.5, 0.0, 0.92));
		float drip = smoothstep(0.52, 0.75, texture(noise_tex, vec2(u * 0.9, at.y * 0.05)).b) * side;
		base = mix(burnt, base * (0.5 + 0.2 * c.b) * (1.0 - 0.4 * drip), left); metal = mix(0.15, 0.3, left); rough = mix(0.72 - 0.1 * blk, 0.46, left); h += (c.b - 0.5) * 0.0022 * nk * (1.0 - left) + left * 0.001 * nk;
	} else if (pat == 4) {   // glass: what is left of it, giving back the sky
		rough = 0.06; spec = 0.7; base *= 0.6 + 0.6 * b.b; wet = 2.0;
	} else if (pat == 5) {   // a tower far off: rows of holes where its windows were, some with fire behind them
		vec2 g = vec2(u / 3.3, at.y / 3.5); vec2 c = floor(g); vec2 f = fract(g); float r = hash(c + float(grp) * 17.0);
		float win = step(0.16, f.x) * step(f.x, 0.84) * step(0.22, f.y) * step(f.y, 0.86) * side;
		base *= 0.75 + (a.b - 0.5) * 0.8 + (b.b - 0.5) * 0.3;
		float run = smoothstep(0.45, 0.75, texture(noise_tex, vec2(u * 0.12, at.y * 0.01)).b) * side; base *= 1.0 - run * 0.55;
		base = mix(base, vec3(0.006, 0.008, 0.01) + 0.03 * step(0.75, r), win * smoothstep(0.02, 0.08, r));
		vec2 fw = vec2((f.x - 0.16) / 0.68, (f.y - 0.22) / 0.64); float fl = textureLod(noise_tex, vec2(fw.x * 0.11 + r, fw.y * 0.07 - TIME * 0.05), 1.0).b * 1.3 + textureLod(noise_tex, vec2(fw.x * 0.29 + r * 3.0, fw.y * 0.17 - TIME * 0.13), 1.0).b * 0.7;   // (what burns in one: high in its middle, licking up)
		float hot = smoothstep(0.1, 0.62, fl - 0.42 - fw.y * 0.62 - abs(fw.x - 0.5) * 0.5); emis += mix(vec3(0.5, 0.07, 0.012), vec3(1.0, 0.42, 0.09), hot) * win * step(0.978, hash(c + float(grp) * 5.0 + 3.0)) * (0.1 + hot * 0.95) * (0.85 + 0.15 * sin(TIME * 7.0 + r * 40.0));
		wet = 0.0; rough = 0.9;
	} else if (pat == 6) {   // brick, with plaster left on it here and there
		vec2 g = vec2(u, side > 0.5 ? at.y : at.z) / vec2(0.235, 0.075); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 f = fract(g); float r = hash(floor(g));
		float joint = max(1.0 - smoothstep(0.03, 0.07, min(f.x, 1.0 - f.x)), 1.0 - smoothstep(0.1, 0.2, min(f.y, 1.0 - f.y)));
		float bk = 1.0 - smoothstep(9.0, 26.0, far);
		vec4 c = tri(at * 5.1, n); vec4 m = tri(at * 0.047 + 0.21, n); vec3 brick = mix(lin(vec3(0.36, 0.265, 0.225)), lin(vec3(0.5, 0.375, 0.315)), r) * (0.75 + 0.5 * c.b);
		vec3 c1 = mix(brick, lin(vec3(0.34, 0.33, 0.31)), mix(0.28, joint, bk)); float pl0 = m.b * 0.84 + b.b * 0.13 + c.b * 0.03; float pl = smoothstep(0.462, 0.478, pl0); float lip = smoothstep(0.44, 0.464, pl0) * (1.0 - pl);   // (great sheets of it, metres across: small spots of it looked like a soldier's cloth)
		vec3 dirt = base * (0.62 + 0.5 * b.b + 0.25 * (c.b - 0.5)); float run = smoothstep(0.45, 0.72, texture(noise_tex, vec2(u * 0.31, at.y * 0.03 + 0.4)).b * 0.7 + b.b * 0.3) * side; dirt *= 1.0 - 0.34 * run;
		base = mix(c1 * (1.0 - 0.45 * lip), dirt * 0.86, pl); h += (1.0 - pl) * (-joint * 0.006 * bk) * side + pl * 0.008 * bk + (c.b - 0.5) * 0.002 * nk; wet = mix(0.3, 1.0, side);
		base = mix(base, base * 0.24, smoothstep(0.46, 0.92, tri(at * 0.041 + 0.6, n).b * 0.9 + b.b * 0.1 + COLOR.a * 0.4) * 0.8); rough = 0.85;
	} else if (pat == 7) {   // broken concrete: lumps with edges, a hand to a head across, the dark between them, dust over them; a brick here and there
		vec4 c = tri(at * 3.3, n); float mid = 1.0 - smoothstep(7.0, 22.0, far); float dust = smoothstep(0.4, 0.64, tri(at * 0.29 + 0.2, n).r);
		float l1 = log2(max(px * 107.0, 1.0)); float l2 = log2(max(px * 320.0, 1.0)); float e1 = max(0.02, px); float e2 = max(0.008, px); vec2 q1 = q * 0.42; vec2 q2 = q * 1.25 + 0.3;
		float k1 = textureLod(noise_tex, q1, l1).a; float k2 = textureLod(noise_tex, q2, l2).a;
		sl = vec2(textureLod(noise_tex, q1 + vec2(e1 * 0.42, 0.0), l1).a - k1, textureLod(noise_tex, q1 + vec2(0.0, e1 * 0.42), l1).a - k1) / e1 * 0.15 * (1.0 - 0.75 * dust);
		sl += vec2(textureLod(noise_tex, q2 + vec2(e2 * 1.25, 0.0), l2).a - k2, textureLod(noise_tex, q2 + vec2(0.0, e2 * 1.25), l2).a - k2) / e2 * 0.05 * mid * (1.0 - 0.5 * dust);
		float g1 = 1.0 - smoothstep(0.015, 0.11, k1); float g2 = (1.0 - smoothstep(0.02, 0.12, k2)) * mid;
		base *= 0.5 + 0.42 * tri(at * 0.21 + 0.5, n).r + (b.b - 0.5) * 0.3 + (c.b - 0.5) * 0.22 * mid; base = mix(base, base * vec3(1.12, 0.74, 0.62), smoothstep(0.62, 0.68, tri(at * 0.16 + 0.8, n).r) * 0.75);
		base *= (1.0 - 0.68 * g1 * (1.0 - 0.85 * dust)) * (1.0 - 0.45 * g2 * (1.0 - 0.6 * dust)); base = mix(base, base * vec3(1.06, 0.96, 0.86), dust);
		rough = 0.92; wet = 0.45;   // (dust and splinters drink the rain: they do not shine grain by grain)
	} else if (pat == 8) {   // asphalt up on the highway
		vec4 c = tri(at * 2.7, n); base *= 0.8 + (b.b - 0.5) * 0.5 + (c.b - 0.5) * 0.5 * nk;
		float pud = smoothstep(0.5, 0.6, a.b * 0.6 + b.b * 0.4); rough = mix(0.45, 0.06, pud); base *= 1.0 - 0.5 * pud; wet = 1.0 + pud; h += (c.b - 0.5) * 0.003 * (1.0 - pud) * nk;
	} else if (pat == 9) {   // timber, grey with weather
		vec4 g = tri(at * vec3(4.2, 0.35, 4.2), n); base *= 0.6 + 0.8 * g.b; h += (g.b - 0.5) * 0.004;
	} else if (pat == 10) {   // a tank's paint: faded in broad clouds, a long run of the rain here and there, mud up its sides, chips (streaked all over it was a thing of planks)
		vec4 c = tri(at * 2.9, n); vec4 e = tri(at * 9.0, n); base *= 0.8 + (a.b - 0.5) * 0.9 + (b.b - 0.5) * 0.3 + (c.b - 0.5) * 0.16 * nk;
		float run = smoothstep(0.58, 0.74, texture(noise_tex, vec2(u * 0.6, at.y * 0.04 + 0.2)).b * 0.8 + b.b * 0.2) * side; base = mix(base, base * vec3(0.5, 0.48, 0.45), run * 0.7);
		float mud = 1.0 - smoothstep(0.15, 1.3, at.y + (a.b - 0.5) * 2.2 + (b.b - 0.5) * 0.45); base = mix(base, lin(vec3(0.235, 0.2, 0.165)) * (0.85 + 0.3 * c.b), mud * 0.9); rough = mix(rough, 0.92, mud);
		float chip = smoothstep(0.635, 0.65, b.b * 0.45 + c.b * 0.3 + e.b * 0.15 + a.r * 0.1) * smoothstep(0.5, 0.6, a.r) * nk; base = mix(base, lin(vec3(0.19, 0.13, 0.1)), chip * 0.7);
		base = mix(base, vec3(0.012), COLOR.a * smoothstep(0.35, 0.6, a.b)); h += (c.b - 0.5) * 0.0012 * nk - chip * 0.0008;
	} else if (pat == 11) {   // burlap
		float w = sin(u * 420.0) * sin((at.y + at.z * n.y) * 420.0); base *= 0.8 + (b.b - 0.5) * 0.7 + w * 0.05 * nk; h += w * 0.0008 * nk + (b.b - 0.5) * 0.006; spec = 0.2;
	} else if (pat == 12) {   // a track's shoes: worn steel and mud, under the skirts where the sky is not seen in them
		vec4 c = tri(at * 3.7, n); base = mix(base, lin(vec3(0.2, 0.17, 0.14)), smoothstep(0.45, 0.6, c.b * 0.6 + b.b * 0.4) * 0.8) * (0.7 + 0.6 * c.b); wet = 0.12;
	} else if (pat == 13) {   // the warning on the wall round the city: yellow and black, aslant, worn by the weather ((다음 버전))
		vec4 c = tri(at * 2.7, n); float st = fract((u + at.y) * 0.55); float e = clamp(px * 0.8, 0.008, 0.24); float k = smoothstep(0.5 - e, 0.5 + e, st) * (1.0 - smoothstep(1.0 - e, 1.0, st)) + (1.0 - smoothstep(0.0, e, st)) * 0.5;
		base = mix(lin(vec3(0.86, 0.62, 0.08)), lin(vec3(0.07, 0.07, 0.07)), k) * (0.72 + 0.5 * c.b);
		float run = smoothstep(0.5, 0.74, texture(noise_tex, vec2(u * 0.5, at.y * 0.03 + 0.1)).b * 0.75 + b.b * 0.25) * side; base *= 1.0 - 0.5 * run;
		base = mix(base, lin(vec3(0.3, 0.3, 0.29)) * (0.7 + 0.5 * c.b), smoothstep(0.585, 0.615, b.b * 0.6 + c.b * 0.4) * 0.85); wet = 0.6;
	} else if (pat == 14) {   // a container's folded steel, a gate's leaves: the paint gone chalky in clouds, rust weeping down it and eating up from the foot ((다음 버전))
		vec4 c = tri(at * 2.3, n); vec4 e = tri(at * 7.0, n); base *= 0.84 + (a.b - 0.5) * 0.55 + (b.b - 0.5) * 0.2 + (c.b - 0.5) * 0.1 * nk;
		float drip = texture(noise_tex, vec2(u * 0.43 + 0.1, at.y * 0.045 + 0.13)).b * 0.6 + texture(noise_tex, vec2(u * 1.9, at.y * 0.11 + 0.4)).b * 0.4; float foot = 1.0 - smoothstep(0.02, 0.7, at.y + (b.b - 0.5) * 0.7);
		float r = smoothstep(0.55, 0.68, drip * 0.7 + a.r * 0.3 + foot * 0.2 + (c.b - 0.5) * 0.1); vec3 rust = mix(lin(vec3(0.2, 0.115, 0.075)), lin(vec3(0.42, 0.25, 0.15)), c.b * 0.6 + e.b * 0.4);
		base = mix(base, rust, r * 0.82); metal *= 1.0 - r; rough = mix(rough, 0.88, r); h += (c.b - 0.5) * 0.001 * nk + r * 0.001 * nk; wet = 0.7;
	} else { base *= 0.9 + (b.b - 0.5) * 0.35; }
	n = normalize(wn); base *= 0.66 + 0.34 * smoothstep(-0.05, 0.5, n.y + 0.6);
	// the rain on it: what looks up is dark and shines
	float up = smoothstep(0.3, 0.9, n.y) * min(wet, 1.0); base *= 1.0 - 0.34 * up; rough = mix(rough, min(rough, pat == 8 ? 0.3 : 0.5), up);
	vec3 G = lies ? vec3(sl.x, 0.0, sl.y) : (sideways ? vec3(0.0, sl.y, sl.x) : vec3(sl, 0.0));
	vec3 dpx = dFdx(VERTEX); vec3 dpy = dFdy(VERTEX); float hx = dFdx(h) * close + dot(G, dFdx(at)); float hy = dFdy(h) * close + dot(G, dFdy(at));
	vec3 r1 = cross(dpy, NORMAL); vec3 r2 = cross(NORMAL, dpx); float det = dot(dpx, r1);
	vec3 gr = sign(det) * (hx * r1 + hy * r2); vec3 flat_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	NORMAL = normalize(mix(NORMAL, normalize(abs(det) * NORMAL - gr), nk));
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); vec3 nn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	if (wet > 0.0) {
		vec3 wm = normalize(mix(flat_n, nn, wet > 1.0 ? 1.0 : 0.3));   // (the water on it lies smoother than it is)
		float fr = 0.03 + 0.97 * pow(1.0 - clamp(dot(wm, v), 0.0, 1.0), 5.0); vec3 r = reflect(-v, wm); r.y = abs(r.y);
		emis += storm(r, 0.0) * fr * (wet > 1.0 ? wet * 0.8 : up * 0.75 + 0.12) * (1.0 - rough * 0.6);
	}
	emis += base * (1.0 - metal * 0.7) * warm(wp, nn);
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec; EMISSION = albedo_of(emis);
}
"""
## the same mesh, with plainer ones of itself for far off (the engine's own simplifier, some milliseconds; how large it is on the
## screen says which is drawn, so the finer the picture the farther out the whole of it): for what stands in the city many times over
static func afar(m: ArrayMesh) -> ArrayMesh:
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0), [], {}, null, "", m.surface_get_format(0) & ~((1 << Mesh.ARRAY_MAX) - 1)); im.generate_lods(180.0, 60.0, []); return im.get_mesh()
## everything solid here wears this one material; `own` for what is thrown or falls (its patterns go with it)
static func mat(own := false) -> ShaderMaterial:
	if (_own if own else _mat) == null:
		var sh := Shader.new(); sh.code = SOLID % [Gfx.ALBEDO_GLSL, STORM, LIT, "VERTEX" if own else "wp", "NORMAL" if own else "wn"]
		var m := ShaderMaterial.new(); m.shader = sh
		if own: _own = m
		else: _mat = m
	return _own if own else _mat

## the ground: the avenue north and south (22 m wide, the double yellow line down its middle), the street across it, the road
## round the city (13 m, (다음 버전)), their pavements, and what was the blocks between, flattened. All of it wet: pools with the rain's rings in them, and on the
## wet the storm's light, the fires' long streaks, and the dark of the giant where he stands (giant: x, z, how wide, how tall)
const GROUND := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform vec4 giant = vec4(0.0, 0.0, 0.0, 0.0); uniform float rings = 1.0;
varying vec3 wp;
%s
%s
%s
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float bar(float x, float w, float s) { return 1.0 - smoothstep(w - s, w + s, abs(x)); }
vec2 ring(vec2 p, float t) {
	vec2 g = floor(p); vec2 o = (vec2(hash(g + 7.1), hash(g + 3.7)) - 0.5) * 0.5; float k = fract(t + hash(g)); vec2 v = fract(p) - 0.5 - o; float d = length(v); float w = d - k * 0.4;
	return v / max(d, 0.001) * exp(-w * w * 700.0) * (1.0 - k) * step(0.35, hash(g + floor(t + hash(g)) * 3.1));
}
void fragment() {
	vec2 p = wp.xz; float far = length(VERTEX); float nk = 1.0 - smoothstep(14.0, 46.0, far); float s = 0.02 + far * 0.0022;
	vec4 a = texture(noise_tex, p * 0.0171); vec4 b = texture(noise_tex, p * 0.107 + 0.31); vec4 c = texture(noise_tex, p * 0.71 + 0.7); vec4 e = texture(noise_tex, p * 2.7);
	float ave = bar(p.x, 11.0, s); float str = bar(p.y + 8.0, 9.0, s); float q0 = max(abs(p.x), abs(p.y)) - 70.0; float along = abs(p.x) > abs(p.y) ? p.y : p.x; float road = max(max(ave, str), bar(q0, 6.5, s));   // (q0: how far from the middle of the road round the city, which is square: Ruins.RING)
	float mine = 1.0 - max(step(abs(p.x), 11.0), step(abs(p.y + 8.0), 9.0)); float out_ = 1.0 - step(abs(q0), 6.5);
	float jag = (b.b - 0.5) * 1.6 + (c.b - 0.5) * 0.8;
	float walk = max(bar(p.x, 15.6 + jag, 0.1), max(bar(p.y + 8.0, 13.4 + jag, 0.1), bar(q0, 9.7 + jag, 0.1))) * (1.0 - road);
	// asphalt: patched, cracked, tarred
	float grit = c.b * 0.5 + e.b * 0.5; vec3 tar = lin(vec3(0.205, 0.215, 0.225)) * (0.75 + 0.5 * grit + (b.b - 0.5) * 0.5);
	vec2 pg = floor(p / vec2(4.6, 7.3)); float pr = hash(pg); vec2 pf = abs(fract(p / vec2(4.6, 7.3)) - 0.5);
	tar *= 1.0 - 0.3 * step(0.8, pr) * step(pf.x, 0.3 + 0.12 * pr) * step(pf.y, 0.36);
	float cr = (1.0 - smoothstep(0.004, 0.022, b.a)) * smoothstep(0.4, 0.55, a.b) + 0.8 * (1.0 - smoothstep(0.01, 0.04, c.a)) * smoothstep(0.56, 0.66, b.b); cr = clamp(cr, 0.0, 1.0) * nk;
	float hh = (e.b - 0.5) * 0.004 - cr * 0.01;
	// its paint, worn
	float worn = smoothstep(0.36, 0.5, c.b * 0.55 + e.b * 0.25 + b.b * 0.2); float off = (1.0 - step(abs(p.y + 8.0), 9.0)) * out_; float offx = (1.0 - step(abs(p.x), 11.0)) * out_;
	float yel = max(bar(p.x - 0.2, 0.075, s * 0.6), bar(p.x + 0.2, 0.075, s * 0.6)) * off; yel = max(yel, max(bar(p.y + 7.8, 0.075, s * 0.6), bar(p.y + 8.2, 0.075, s * 0.6)) * offx);
	float dash = bar(abs(p.x) - 5.6, 0.07, s * 0.6) * step(fract(p.y / 8.0), 0.4) * off;
	dash = max(dash, max(bar(q0, 0.07, s * 0.6) * step(fract(along / 6.0), 0.5), bar(abs(q0) - 5.9, 0.06, s * 0.6)) * mine);
	float zeb = step(abs(p.x), 10.4) * step(fract(p.x / 1.1), 0.5) * max(bar(p.y - 4.6, 1.6, s), bar(p.y + 20.6, 1.6, s));
	zeb = max(zeb, step(abs(p.y + 8.0), 8.4) * step(fract(p.y / 1.1), 0.5) * bar(abs(p.x) - 13.4, 1.5, s)); float stop = bar(p.y - 7.4, 0.2, s) * step(0.4, p.x) * step(p.x, 10.6) + bar(p.y + 23.4, 0.2, s) * step(p.x, -0.4) * step(-10.6, p.x);
	tar = mix(tar, lin(vec3(0.52, 0.4, 0.13)), yel * worn * 0.85); tar = mix(tar, lin(vec3(0.55, 0.56, 0.55)), max(max(dash, stop), zeb) * worn * 0.75);
	tar *= 1.0 - cr * 0.65;
	// the pavement's slabs and its kerb
	vec2 sg = abs(fract(p / 1.5) - 0.5); float jt = smoothstep(0.478, 0.492, max(sg.x, sg.y)) * nk; float sr = hash(floor(p / 1.5));
	vec3 pave = lin(vec3(0.36, 0.365, 0.36)) * (0.62 + 0.3 * sr + (c.b - 0.5) * 0.4 + (b.b - 0.5) * 0.5) * (1.0 - jt * 0.6);
	float kerb = max(bar(abs(p.x) - 11.16, 0.16, s) * off, bar(abs(p.y + 8.0) - 9.16, 0.16, s) * offx); kerb = max(kerb, bar(abs(q0) - 6.66, 0.16, s) * mine); pave = mix(pave, lin(vec3(0.44, 0.44, 0.43)) * (0.8 + 0.3 * c.b), kerb);
	// the blocks: broken brick and concrete trodden into mud
	float st = (1.0 - smoothstep(0.08, 0.2, c.g)) * smoothstep(0.38, 0.5, b.b); float st2 = (1.0 - smoothstep(0.1, 0.22, e.g)) * smoothstep(0.42, 0.55, c.b) * nk; float brick = step(0.62, texture(noise_tex, p * 0.33).b);
	vec3 mud = mix(lin(vec3(0.17, 0.155, 0.14)), lin(vec3(0.29, 0.275, 0.255)), smoothstep(0.35, 0.65, b.b * 0.6 + c.b * 0.4)) * (0.75 + 0.5 * e.b);
	vec3 bits = mix(lin(vec3(0.42, 0.415, 0.4)), lin(vec3(0.36, 0.2, 0.15)), brick) * (0.6 + 0.5 * a.g); mud = mix(mud, bits, max(st * 0.8, st2 * 0.7));
	float hm = (e.b - 0.5) * 0.006 + st * 0.03 + st2 * 0.012;
	vec3 col = mix(mix(mud, pave, walk), tar, road); hh = mix(mix(hm, (sr - 0.5) * 0.006 - jt * 0.01, walk), hh, road);
	float gut = exp(-pow((abs(p.x) - 10.6) / 0.6, 2.0)) * off; float grime = smoothstep(0.42, 0.7, b.b * 0.5 + c.b * 0.5 + gut * 0.2); col = mix(col, lin(vec3(0.13, 0.115, 0.1)), grime * (0.3 + 0.3 * gut) * (1.0 - st));
	// soot round each fire
	for (int i = 0; i < 14; i++) { float r = length(fire[i].xz - p) + jag; col = mix(col, vec3(0.008), (1.0 - smoothstep(1.4, 4.6, r)) * 0.8 * step(0.01, abs(fire[i].w) + fire[i].y)); }
	// the wet
	float pud = smoothstep(0.475, 0.6, a.b * 0.42 + b.b * 0.42 + c.b * 0.16 + gut * 0.06 - (1.0 - road) * 0.035); float rough = mix(mix(0.62, 0.42, road), 0.05, pud); col *= mix(0.8, 0.42, pud);
	vec3 n = vec3(0.0, 1.0, 0.0); float px = max(far * 0.002, 0.012);
	// (its slopes: the small by the screen, near; the large by the noise a little way to either side: by the screen alone they were rows of dashes from eight metres on)
	vec2 dx = dFdx(p); vec2 dy = dFdy(p); float fp = max(max(abs(dx.x) + abs(dy.x), abs(dx.y) + abs(dy.y)) * 0.6, 0.0); float eb = max(0.05, fp); float ec = max(0.014, fp); float close = 1.0 - smoothstep(3.0, 11.0, far);
	vec2 sb = vec2(texture(noise_tex, (p + vec2(eb, 0.0)) * 0.107 + 0.31).b - b.b, texture(noise_tex, (p + vec2(0.0, eb)) * 0.107 + 0.31).b - b.b) / eb; vec2 sc = vec2(texture(noise_tex, (p + vec2(ec, 0.0)) * 0.71 + 0.7).b - c.b, texture(noise_tex, (p + vec2(0.0, ec)) * 0.71 + 0.7).b - c.b) / ec;
	vec2 sl = mix(mix(sb * 0.07 + sc * 0.03, vec2(0.0), walk), sc * 0.006, road);
	float bmp = (1.0 - pud) * nk; vec3 dpx = dFdx(VERTEX); vec3 dpy = dFdy(VERTEX); float hx = dFdx(hh) * close + dot(sl, dx); float hy = dFdy(hh) * close + dot(sl, dy); vec3 r1 = cross(dpy, NORMAL); vec3 r2 = cross(NORMAL, dpx); float det = dot(dpx, r1);
	vec3 nb = normalize(abs(det) * NORMAL - sign(det) * (hx * r1 + hy * r2)); vec3 vn = normalize(mix(NORMAL, nb, bmp));
	n = normalize((INV_VIEW_MATRIX * vec4(vn, 0.0)).xyz);
	if (rings > 0.0 && far < 20.0) { vec2 q = ring(p * 3.0, TIME * 1.35) + ring(p * 2.3 + 11.3, TIME * 1.1 + 0.4); n = normalize(n + vec3(q.x, 0.0, q.y) * (0.1 + 0.25 * pud) * (1.0 - far / 20.0)); }
	n = normalize(n + vec3(c.b - 0.5, 0.0, e.b - 0.5) * mix(0.05, 0.012, pud));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	// what it gives back: the storm, darker where he stands in it, and each fire drawn out toward you
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float fr = 0.02 + 0.98 * pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 5.0); float gloss = mix(mix(mix(0.13, 0.3, walk), 0.5, road), 0.95, pud);
	vec3 r = reflect(-v, n); r.y = max(abs(r.y), 0.01); float rl = length(r.xz); vec2 rd = r.xz / rl; float rise = r.y / rl; vec3 back = storm(r, 0.0); back /= 1.0 + 1.7 * max(back.g, back.b);
	vec2 gt = giant.xy - p; float gl = dot(gt, rd); float gs = abs(gt.x * rd.y - gt.y * rd.x);
	if (giant.w > 0.0) back *= 1.0 - 0.72 * step(0.0, gl) * (1.0 - smoothstep(giant.z * 0.7, giant.z * 1.2, gs)) * (1.0 - smoothstep(giant.w * 0.85, giant.w * 1.05, gl * rise));
	vec3 fl = vec3(0.0);
	for (int i = 0; i < 14; i++) {
		if (fire[i].y <= 0.0) continue;
		vec2 to = fire[i].xz - p; float t = dot(to, rd); if (t < 0.0) continue;
		float w = 0.5 + 0.35 * fire[i].y + t * (0.02 + rough * 0.16); float lat = abs(to.x * rd.y - to.y * rd.x) / w; float up = t * rise / (1.6 + fire[i].y * 1.1);
		fl += vec3(1.0, 0.43, 0.12) * exp(-lat * lat - up * up) * (0.9 + 0.3 * fire[i].y) * (0.5 + 0.35 / w);
	}
	EMISSION = albedo_of((back * 1.15 + fl * flick * 1.5) * fr * gloss + col * warm(wp, n));
	ALBEDO = albedo_of(col); ROUGHNESS = rough; SPECULAR = 0.09;   // (the sky it gives back is drawn above: the light's own glare on top of it made snow of the road toward the hole in the clouds)
}
"""
static func ground() -> ShaderMaterial:
	if _ground == null:
		var sh := Shader.new(); sh.code = GROUND % [Gfx.ALBEDO_GLSL, STORM, LIT]
		_ground = ShaderMaterial.new(); _ground.shader = sh
	return _ground

## all that stands and lies here told of the weather and the fires (each fire: x, its height, z, how strong; the ground is told
## the same, its height being how big it burns)
static func weather(S: Dictionary) -> void:
	for m: ShaderMaterial in [mat(), mat(true), ground()]: _weather(m, S)
static func fires(list: PackedVector4Array, flick: float) -> void:
	for m: ShaderMaterial in [mat(), mat(true), ground()]: m.set_shader_parameter("fire", list); m.set_shader_parameter("flick", flick)
static func lightning(dir: Vector3, k: float) -> void:
	for m: ShaderMaterial in [mat(), mat(true), ground(), _sky]:
		if m != null: m.set_shader_parameter("storm_flash", Vector4(dir.x, dir.y, dir.z, k))

# ---------------- what burns, and what is on the air ----------------
## cards turned to the eye, each its own: flames (they lick up through the noise), the smoke they give, leaning away in the
## wind, bigger and thinner as it goes up. Their colours are the shown ones, as Village.FIRE_SHADER's
const CARD := """
shader_type spatial;
%s
render_mode unshaded, %s, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float ft; uniform float rise = 0.0; uniform float life = 1.0; uniform float spread = 0.0; uniform vec2 wind = vec2(0.0); uniform float grow = 0.0; uniform float fogD; uniform float exposure = 1.0; uniform vec3 air = vec3(0.3); uniform vec3 spent[8];
varying vec2 vUv; varying float vSeed; varying float vK; varying float vFog;
%s
%s
%s
void vertex() {
	vUv = UV; vSeed = CUSTOM0.z; float k = rise > 0.0 ? fract(ft / life + vSeed) : 0.0; vK = k; float g = k * k;
	vec3 p = VERTEX + vec3(sin(vSeed * 41.0 + ft * 0.31) * spread * k + wind.x * g, k * rise, cos(vSeed * 23.0 + ft * 0.27) * spread * k + wind.y * g);
	vec4 mv = MODELVIEW_MATRIX * vec4(p, 1.0); vec2 c = (UV - 0.5) * CUSTOM0.xy * (1.0 + grow * k);
	if (rise > 0.0) { float a = vSeed * 6.28 + ft * 0.05 * (vSeed - 0.5); c = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * c; } else { c.y += CUSTOM0.y * 0.5; }
	for (int i = 0; i < 8; i++) { if (distance(VERTEX.xz, spent[i].xy) < spent[i].z) c = vec2(0.0); }   // (out: its car taken up, or trodden flat)
	mv.xy += c; vFog = exp(-pow(fogD * length(mv.xyz), 2.0)); VERTEX = mv.xyz;
}
%s
void fragment() {
	vec4 o = shade(vUv, vSeed, vK, vFog);
	if (o.a <= 0.003) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(unshow(clamp(o.rgb, 0.0, 1.0))); ALPHA = clamp(o.a, 0.0, 1.0);
#else
	vec4 s = shown(clamp(o.rgb, 0.0, 1.0), clamp(o.a, 0.0, 1.0), SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#endif
}
"""
const FLAME := """
vec4 shade(vec2 p, float seed, float k, float fogv) {
	float y = p.y; vec2 q = vec2(p.x * 0.34 + seed * 3.1, y * 0.3 - ft * 0.55 - seed * 7.0);
	float n1 = texture(noise_tex, q * 0.8).b; float n2 = texture(noise_tex, q * 2.1 + vec2(n1 * 0.12, -ft * 0.4)).b; float n = n1 * 0.6 + n2 * 0.4;
	float x = p.x - 0.5 + (n1 - 0.5) * 0.7 * y; float body = 1.0 - abs(x) / (0.42 * (1.0 - pow(y, 1.6)) + 0.03);
	float f = body * 0.95 + (n - 0.5) * (1.3 + 2.0 * y) - y * 0.38; float foot = p.x * 2.0 - 1.0; float a = smoothstep(0.08, 0.36, f) * smoothstep(0.0, 0.1, y - 0.13 * foot * foot - 0.1 * n2) * (1.0 - smoothstep(0.86, 1.0, y));
	vec3 c = mix(vec3(0.62, 0.09, 0.015), vec3(1.0, 0.42, 0.07), smoothstep(0.1, 0.42, f)); c = mix(c, vec3(1.0, 0.76, 0.3), smoothstep(0.38, 0.72, f)); c = mix(c, vec3(1.0, 0.95, 0.76), smoothstep(0.7, 1.05, f));
	return vec4(c * mix(0.55, 1.0, fogv), a);
}
"""
const SMOKE := """
vec4 shade(vec2 p, float seed, float k, float fogv) {
	vec2 d = p - 0.5; float n1 = texture(noise_tex, p * 0.33 + vec2(seed * 5.3, seed * 3.1 - ft * 0.012)).b; float n2 = texture(noise_tex, p * 0.8 + seed * 9.0 + vec2(n1, -n1) * 0.045).b; float n = n1 * 0.62 + n2 * 0.38;
	float a = (1.0 - smoothstep(0.12, 1.0, length(d) * 2.0 + (0.5 - n) * 1.5)) * smoothstep(0.0, 0.1, k) * pow(1.0 - k, 1.3) * 0.66;
	vec3 c = mix(vec3(0.045, 0.048, 0.053), vec3(0.17, 0.18, 0.19), smoothstep(0.3, 0.75, n + d.y * 0.35)); c += vec3(0.6, 0.22, 0.05) * pow(1.0 - k, 7.0) * 0.4;
	return vec4(mix(air, c, 0.25 + 0.75 * fogv), a);
}
"""
static func cards(G: Node3D, list: Array, fs: String, opts: Dictionary, order: int, S: Dictionary) -> ShaderMaterial:
	var vs := PackedVector3Array(); var uvs := PackedVector2Array(); var cu := PackedFloat32Array(); var idx := PackedInt32Array()
	for i in list.size():
		var it: Array = list[i]
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]: vs.push_back(Vector3(it[0], it[1], it[2])); uvs.push_back(c); cu.append_array([it[3], it[4], it[5], 0.0])
		var b := i * 4; idx.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_CUSTOM0] = cu; arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var sh := Shader.new(); sh.code = CARD % ["", "blend_mix", Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL, Gfx.SHOWN_GLSL, fs]
	var m := ShaderMaterial.new(); m.shader = sh; m.render_priority = order; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	for k: String in opts: m.set_shader_parameter(k, opts[k])
	m.set_shader_parameter("fogD", float(S.density)); m.set_shader_parameter("exposure", Gfx.exposure(float(S.get("exposure", 1.15)))); m.set_shader_parameter("air", Vector3(S.fog[0], S.fog[1], S.fog[2]))
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 500, 800)); mi.layers = 1 << (Gfx.MAIN_ONLY - 1); G.add_child(mi)
	return m

## the rain, and sparks from the fires: each a thin card at its own place in a box that goes with the eye, wrapped round at its
## sides, so that a few hundred are enough; none under a roof (roof: x0, z0, x1, z1; its height in roof_y)
const AIR := """
shader_type spatial;
render_mode unshaded, %s, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, world_vertex_coords;
uniform vec3 box = vec3(26.0, 15.0, 26.0); uniform vec3 vel = vec3(1.6, -15.0, 0.9); uniform float len = 0.6; uniform float wide = 0.011; uniform vec4 col = vec4(0.5, 0.58, 0.62, 0.2); uniform float swirl = 0.0;
uniform vec4 roof[10]; uniform float roof_y[10];
varying float vA; varying vec2 vUv;
%s
void vertex() {
	vec3 eye = CAMERA_POSITION_WORLD; float s = CUSTOM0.w; vec3 p = CUSTOM0.xyz * box + vel * (0.85 + 0.3 * s) * TIME;
	p += vec3(sin(TIME * 1.7 + s * 40.0), 0.6 * sin(TIME * 1.1 + s * 70.0), cos(TIME * 1.4 + s * 90.0)) * swirl;
	vec3 r = mod(p - eye + box * 0.5, box) - box * 0.5; vec3 w = eye + r; float d = length(r);
	vec3 al = normalize(vel) * len; vec3 sd = normalize(cross(al, r) + vec3(1e-5)) * wide * (1.0 + d * 0.045);
	if (swirl > 0.0) { al = cross(sd, r) / max(d, 0.1); al = normalize(al) * wide * (1.0 + d * 0.045); }
	vA = smoothstep(0.5, 1.6, d) * (1.0 - smoothstep(0.34, 0.5, max(max(abs(r.x) / box.x, abs(r.z) / box.z), abs(r.y) / box.y))) * step(0.02, w.y);
	for (int i = 0; i < 10; i++) if (w.x > roof[i].x && w.z > roof[i].y && w.x < roof[i].z && w.z < roof[i].w && w.y < roof_y[i]) vA = 0.0;
	if (swirl > 0.0) vA *= 0.55 + 0.45 * sin(TIME * 9.0 + s * 50.0);
	vUv = UV; VERTEX = w + al * (UV.y - 0.5) + sd * (UV.x - 0.5);
}
void fragment() {
	float a = col.a * vA * (1.0 - pow(abs(vUv.x * 2.0 - 1.0), 2.0)) * (swirl > 0.0 ? 1.0 - pow(abs(vUv.y * 2.0 - 1.0), 2.0) : smoothstep(0.0, 0.3, vUv.y) * smoothstep(1.0, 0.7, vUv.y));
	if (a <= 0.002) discard;
	ALBEDO = albedo_of(col.rgb); ALPHA = a;
}
"""
static func air(n: int, opts: Dictionary, add: bool, order: int) -> MeshInstance3D:
	var rr := RandomNumberGenerator.new(); rr.seed = 2200 + n
	var vs := PackedVector3Array(); var uvs := PackedVector2Array(); var cu := PackedFloat32Array(); var idx := PackedInt32Array()
	for i in n:
		var q := [rr.randf(), rr.randf(), rr.randf(), rr.randf()]
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]: vs.push_back(Vector3.ZERO); uvs.push_back(c); cu.append_array(q)
		var b := i * 4; idx.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_CUSTOM0] = cu; arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var sh := Shader.new(); sh.code = AIR % ["blend_add" if add else "blend_mix", Gfx.ALBEDO_GLSL]
	var m := ShaderMaterial.new(); m.shader = sh; m.render_priority = order
	for k: String in opts: m.set_shader_parameter(k, opts[k])
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 500, 800)); mi.layers = 1 << (Gfx.MAIN_ONLY - 1)
	return mi

# ---------------- what he does to the road ----------------
## the road heaving up in a ring as the blow runs out through it: slabs of it, each lifted, tipped outward and let down again as
## the ring goes by (ring: how far out it is, amp: how high it stands, 0 all of it under the road)
const WAVES := 96
const WAVE := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform float ring = 1.0; uniform float amp = 1.0; uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying float top;
%s
vec3 lin(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c)); }
void vertex() {
	float a = UV2.x * 6.28319; float r = UV2.y; float r2 = fract(r * 7.31); float out_ = ring + (r - 0.62) * 2.1; float k = amp * (1.0 - 0.75 * smoothstep(0.0, 0.62, 0.62 - r));   // (those behind already sinking)
	vec3 p = VERTEX * vec3(6.28319 * max(ring, 0.6) / 96.0 * (1.5 + r2), 0.26 + 0.12 * r2, 0.75 + 0.6 * r2); float t = (0.18 + 0.75 * r2) * k; float c = cos(t); float s = sin(t); float t2 = (r2 - 0.5) * 0.7 * k; float c2 = cos(t2); float s2 = sin(t2);
	p = vec3(p.x, c * p.y + s * p.z, c * p.z - s * p.y); p = vec3(c2 * p.x - s2 * p.y, s2 * p.x + c2 * p.y, p.z); vec3 n = vec3(NORMAL.x, c * NORMAL.y + s * NORMAL.z, c * NORMAL.z - s * NORMAL.y); n = vec3(c2 * n.x - s2 * n.y, s2 * n.x + c2 * n.y, n.z);
	vec3 d = vec3(sin(a), 0.0, cos(a)); vec3 q = vec3(cos(a), 0.0, -sin(a)); top = NORMAL.y;
	VERTEX = d * (out_ + p.z) + q * p.x + vec3(0.0, p.y + k * (0.16 + 0.42 * r2) - 0.42 * (1.0 - k) - 0.1, 0.0); NORMAL = normalize(d * n.z + q * n.x + vec3(0.0, n.y, 0.0)); UV = VERTEX.xz * 0.6 + r * 3.0;
}
void fragment() {
	vec4 b = texture(noise_tex, UV * 0.5); vec4 c = texture(noise_tex, UV * 2.3); float up = smoothstep(0.5, 0.9, top);
	vec3 base = mix(lin(vec3(0.52, 0.49, 0.44)), lin(vec3(0.25, 0.26, 0.27)), up) * (0.6 + 0.6 * b.b + 0.4 * (c.b - 0.5));   // (pale where it is broken: that is what is seen of it coming at you)
	 ALBEDO = albedo_of(base); ROUGHNESS = mix(0.9, 0.4, up); SPECULAR = 0.4;
}
"""
static var _wave: ArrayMesh = null; static var _wave_sh: Shader = null
static func wave() -> MeshInstance3D:
	if _wave == null:
		var R := RandomNumberGenerator.new(); R.seed = 2217; var vs := PackedVector3Array(); var ns := PackedVector3Array(); var u2 := PackedVector2Array(); var ix := PackedInt32Array()
		for i in WAVES:
			var id := Vector2((i + 0.5) / WAVES, R.randf())
			for f: Array in [[Vector3.UP, Vector3.RIGHT], [Vector3.RIGHT, Vector3.UP], [Vector3.LEFT, Vector3.UP], [Vector3.BACK, Vector3.UP], [Vector3.FORWARD, Vector3.UP]]:
				var n: Vector3 = f[0]; var a: Vector3 = f[1]; var b := n.cross(a); var o := vs.size()
				for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: vs.push_back((n + a * q.x + b * q.y) * 0.5); ns.push_back(n); u2.push_back(id)
				ix.append_array([o, o + 2, o + 1, o, o + 3, o + 2])
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = u2; arr[Mesh.ARRAY_TEX_UV2] = u2; arr[Mesh.ARRAY_INDEX] = ix
		_wave = ArrayMesh.new(); _wave.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); _wave_sh = Shader.new(); _wave_sh.code = WAVE % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _wave_sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	var mi := MeshInstance3D.new(); mi.mesh = _wave; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-22, -1, -22), Vector3(44, 4, 44)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi

## where a fist of his came down: a hole in the road, its slabs broken and tipped up round it
static func crater(k: ArtKit, R: RandomNumberGenerator, r := 1.7) -> void:
	k.paint(Color("0f1012"), 0.0, 0.95, PLAIN); var rim := PackedVector3Array()
	for i in 22: var a := TAU * i / 22.0; var q := r * _r(R, 0.86, 1.12); rim.push_back(Vector3(cos(a) * q, 0.022, sin(a) * q))
	k.cap(rim, Vector3.UP)
	for j in 3:
		var n: int = [15, 11, 7][j]; var q: float = r * [1.12, 0.74, 0.34][j]; var a0 := R.randf() * TAU
		for i in n:
			var a := a0 + TAU * (i + _r(R, -0.22, 0.22)) / n; var w := TAU * q / n * _r(R, 0.72, 1.02) * 0.5; var d := _r(R, 0.26, 0.52) * (1.0 if j < 2 else 0.8); var t := _r(R, 0.2, 0.62) * (1.0 if j == 0 else 0.55)
			k.paint(Color("3b3e42").darkened(R.randf() * 0.25) if R.randf() < 0.7 else Color("77736b"), 0.0, 0.8, ROAD if R.randf() < 0.7 else RUBBLE)
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a) * Basis(Vector3.RIGHT, -t) * Basis(Vector3.BACK, _r(R, -0.16, 0.16)), Vector3(cos(a) * q, 0.02 + sin(t) * d * 0.55, sin(a) * q))); k.slab(-w, -0.13, -d, w, 0.05, d, true); k.pop()
	for i in 26:   # and what flew out of it
		var a := R.randf() * TAU; var q := r * _r(R, 1.1, 2.3); var s := _r(R, 0.04, 0.16); k.paint(Color("56544f").darkened(R.randf() * 0.4), 0.0, 0.9, RUBBLE); k.at(Vector3(cos(a) * q, s * 0.4, sin(a) * q), Vector3(_r(R, -0.6, 0.6), R.randf() * TAU, _r(R, -0.6, 0.6))); k.slab(-s, -s * 0.5, -s * 0.7, s, s * 0.5, s * 0.7, true); k.pop()

## a piece of the road as he has it out of the ground: asphalt above, the concrete and earth under it, its iron sticking out
static func lump(k: ArtKit, R: RandomNumberGenerator, r := 1.15) -> void:
	k.paint(Color("5a564f"), 0.0, 0.92, RUBBLE); var rows: Array = []
	for j in 7:
		var t := PI * j / 6.0; var row := PackedVector3Array()
		for i in 11: var a := TAU * i / 11.0; var q := r * _r(R, 0.8, 1.14) * (1.0 if j > 0 and j < 6 else 0.0); row.push_back(Vector3(cos(a) * sin(t) * q, clampf(cos(t) * r * 0.78 * _r(R, 0.85, 1.1), -r, r * 0.52), sin(a) * sin(t) * q * 0.86))
		rows.push_back(row)
	k.grid(rows, true, false)
	k.paint(Color("33363a"), 0.0, 0.7, ROAD); var rim := PackedVector3Array()
	for i in 13: var a := TAU * i / 13.0; var q := r * _r(R, 0.72, 0.96); rim.push_back(Vector3(cos(a) * q, r * 0.56, sin(a) * q * 0.86))
	k.cap(rim, Vector3.UP)
	for i in 9:
		var a := R.randf() * TAU; var h := _r(R, -0.5, 0.3) * r; var p := Vector3(cos(a) * r * 0.8, h, sin(a) * r * 0.7); var d := Vector3(cos(a), _r(R, -0.4, 0.5), sin(a)) * _r(R, 0.4, 0.9); k.paint(Color("4a3427"), 0.4, 0.8, STEEL); k.tube(PackedVector3Array([p, p + d * 0.6, p + d + Vector3(d.z, -0.2, -d.x) * 0.4]), 0.02, 4, false)

# ---------------- shapes ----------------
static func _r(R: RandomNumberGenerator, a: float, b: float) -> float: return R.randf_range(a, b)
static func bar(k: ArtKit, a: Vector3, b: Vector3, t: float, up := Vector3.UP) -> void: RampartArt.bar(k, a, b, t, up)

## the corners gathered since `from` moved by f (a dent, a crush)
static func warp(k: ArtKit, from: int, f: Callable) -> void:
	var out := k.xf.affine_inverse()   # (f bends the thing by its own measures, wherever the kit has it stand: by the city's, the bodies of the four cars up on the highway hung in the air eight metres beside it)
	for i in range(from, k.vs.size()): k.vs[i] = k.xf * (f.call(out * k.vs[i]) as Vector3)

## a side's outline (z forward, y up) made solid across x, w wide
static func across(k: ArtKit, zy: PackedVector2Array, w: float, bevel := 0.03, x := 0.0) -> void:
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), Vector3(x, 0, 0))); k.extrude(zy, w, bevel, 1); k.pop()

## a car burnt out, its nose to +z, 4.6 m long (kind 0: a saloon, 1: a van); flat: trodden flat
static func car(k: ArtKit, R: RandomNumberGenerator, kind := 0, flat := false) -> void:
	var from := k.vs.size(); var paint: Color = Color(["5a6a78", "6e6a60", "5e3a34", "46525a", "7a7466"][R.randi() % 5])
	var W := 1.78; var top := 1.40 if kind == 0 else 1.90; var belt := 0.90 if kind == 0 else 1.04; var open := kind == 0 and R.randf() < 0.45
	# the lower body with its wheel arches cut out of it (its tyres burnt off, it sits low on its rims)
	var o := PackedVector2Array(); var arch := func(z: float) -> void:
		for i in 9: var a := PI - PI * i / 8.0; o.push_back(Vector2(z + cos(a) * 0.375, 0.2 + sin(a) * 0.4))
	o.append_array(PackedVector2Array([Vector2(-2.3, 0.34), Vector2(-2.18, 0.2)])); arch.call(-1.36); o.push_back(Vector2(0.0, 0.17)); arch.call(1.38)
	o.append_array(PackedVector2Array([Vector2(2.12, 0.2), Vector2(2.3, 0.32), Vector2(2.33, 0.5), Vector2(2.26, 0.64), Vector2(2.02, 0.75), Vector2(1.55, 0.83), Vector2(1.02, 0.9)]) if kind == 0 else PackedVector2Array([Vector2(2.12, 0.2), Vector2(2.3, 0.34), Vector2(2.32, 0.72), Vector2(2.2, 0.9), Vector2(1.66, 1.04)]))
	o.append_array(PackedVector2Array([Vector2(0.0, 0.905), Vector2(-1.5, 0.93), Vector2(-2.1, 0.9), Vector2(-2.27, 0.8), Vector2(-2.34, 0.55)]) if kind == 0 else PackedVector2Array([Vector2(0.0, 1.04), Vector2(-2.27, 1.04), Vector2(-2.34, 0.55)]))
	k.paint(paint, 0.4, 0.5, CAR); across(k, o, W, 0.05)
	k.paint(Color("2a211c"), 0.3, 0.7, CAR); k.slab(-0.86, 0.36, 2.3, 0.86, 0.5, 2.4); k.slab(-0.86, 0.38, -2.42, 0.86, 0.54, -2.32)   # (its bumpers' irons)
	warp(k, from, func(p: Vector3) -> Vector3:   # drawn in at its ends and over its shoulders
		var e := smoothstep(1.35, 2.42, absf(p.z)); return Vector3(p.x * (1.0 - 0.17 * e * e - 0.05 * smoothstep(0.55, belt, p.y)), p.y, p.z))
	# the seams of its doors, its bonnet and boot
	k.paint(Color("060505"), 0.0, 1.0)
	for s: float in [-1.0, 1.0]:
		var x := s * W * 0.5
		for z: float in ([0.93, -0.18, -1.0] if kind == 0 else [1.35, 0.25]): k.slab(minf(x * 0.965, x * 1.004), 0.27, z - 0.008, maxf(x * 0.965, x * 1.004), belt - 0.02, z + 0.008)
		for z: float in ([0.35, -0.75] if kind == 0 else [0.85]): k.slab(minf(x, x * 1.03), belt - 0.2, z - 0.08, maxf(x, x * 1.03), belt - 0.17, z + 0.08)
		k.at(Vector3(s * 0.6, 0.42, 1.38), Vector3(0, 0, PI / 2.0)); k.cyl(0.36, 0.36, 0.02, 12); k.pop(); k.at(Vector3(s * 0.6, 0.42, -1.36), Vector3(0, 0, PI / 2.0)); k.cyl(0.36, 0.36, 0.02, 12); k.pop()   # (the dark in its wheel wells)
	if kind == 0 and not open: k.slab(-0.7, 0.845, 1.06, 0.7, 0.9, 1.075)
	k.slab(-0.66, 0.9, -1.62, 0.66, 0.935, -1.605)
	# the roof on its pillars, the holes where its windows were
	var f0 := Vector3(0.76, belt - 0.01, 1.0) if kind == 0 else Vector3(0.78, belt, 1.62); var f1 := Vector3(0.58, top - 0.03, 0.26) if kind == 0 else Vector3(0.68, top - 0.03, 1.1)
	var b0 := Vector3(0.76, belt + 0.02, -1.62) if kind == 0 else Vector3(0.78, belt, -2.2); var b1 := Vector3(0.58, top - 0.04, -0.98) if kind == 0 else Vector3(0.7, top - 0.03, -2.12)
	k.paint(paint, 0.4, 0.5, CAR)
	for s: float in [-1.0, 1.0]:
		var m := Vector3(s, 1, 1); bar(k, f0 * m, f1 * m, 0.07); bar(k, b0 * m, b1 * m, 0.12); bar(k, Vector3(0.79 * s, belt, -0.18), Vector3(0.62 * s, top - 0.03, -0.22), 0.09)
		k.tube(PackedVector3Array([f1 * m, Vector3(0.63 * s, top - 0.012, (f1.z + b1.z) * 0.5), b1 * m]), 0.034, 5, false)
		if kind == 1: bar(k, Vector3(0.78 * s, belt, -1.2), Vector3(0.69 * s, top - 0.03, -1.2), 0.09)
		k.at(Vector3(s * 0.92, belt + 0.07, f0.z - 0.14), Vector3(0.1, s * 0.2, 0.05)); k.rbox(Vector3(0.17, 0.11, 0.07), Vector3.ZERO, 0.025, 1); k.pop()   # (a mirror)
	var rows: Array = []; var under: Array = []; var sag := _r(R, 0.02, 0.09)
	for j in 7:
		var v := j / 6.0; var row := PackedVector3Array(); var row2 := PackedVector3Array(); var a := f1.lerp(b1, v)
		for i in 9: var q := i / 8.0 * 2.0 - 1.0; var y := top + (0.05 - sag * 1.2) * (1.0 - q * q) * sin(clampf(v, 0.08, 0.92) * PI) - 0.02 + _r(R, -0.01, 0.01); row.push_back(Vector3(a.x * 1.06 * q, y, a.z)); row2.push_back(Vector3(a.x * 1.06 * q, y - 0.045, a.z))
		rows.push_back(row); under.push_back(row2)
	k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3.UP); k.paint(Color("141312"), 0.1, 0.9); k.grid(under, false, true, [], PackedFloat32Array(), false, Vector3.DOWN)
	# within: black, the seats' bare frames, the wheel
	k.paint(Color("0b0a09"), 0.0, 0.95); k.slab(-0.77, 0.5, b0.z + 0.1, 0.77, belt + 0.012, f0.z - 0.05)
	k.paint(Color("2c221c"), 0.3, 0.8, STEEL)
	for q: Array in [[-0.36, 0.05], [0.36, 0.05], [-0.36, -0.95], [0.36, -0.95]]:
		for s: float in [-0.2, 0.2]: bar(k, Vector3(q[0] + s, belt, q[1]), Vector3(q[0] + s * 0.9, belt + 0.38, q[1] - 0.16), 0.025)
		for h: float in [0.1, 0.23, 0.36]: bar(k, Vector3(q[0] - 0.2, belt + h, q[1] - h * 0.43), Vector3(q[0] + 0.2, belt + h, q[1] - h * 0.43), 0.02)
	k.at(Vector3(-0.36, belt + 0.1, 0.52), Vector3(1.15, 0, 0)); k.torus(0.17, 0.014, 12, 4); k.pop()
	if open:   # its bonnet sprung open, the engine bare under it
		k.paint(paint, 0.4, 0.5, CAR); k.at(Vector3(0, 0.92, 1.0), Vector3(-_r(R, 0.75, 1.05), 0, _r(R, -0.05, 0.05))); k.slab(-0.7, -0.012, 0.0, 0.7, 0.018, 1.02, true); k.slab(-0.7, -0.05, 0.99, 0.7, 0.018, 1.03, true); k.pop()
		k.paint(Color("1b1816"), 0.4, 0.7, STEEL); k.slab(-0.3, 0.6, 1.2, 0.26, 0.93, 1.85); k.slab(-0.58, 0.6, 1.3, -0.4, 0.88, 1.6)
		for i in 3: k.at(Vector3(-0.12 + 0.14 * i, 0.94, 1.5)); k.cyl(0.04, 0.04, 0.05, 7); k.pop()
	# the wheels: bare rims on the ground (one still wears its tyre)
	var whole := R.randi() % 4
	for i in 4:
		var x := (0.76 if i % 2 else -0.76); var z := 1.38 if i < 2 else -1.36; var r := 0.31 if i == whole else 0.225
		k.at(Vector3(x, r, z), Vector3(0, 0, PI / 2.0))
		if i == whole: k.paint(Color("171717"), 0.0, 0.9); k.lathe(PackedVector2Array([Vector2(0.2, -0.1), Vector2(0.29, -0.11), Vector2(0.31, -0.07), Vector2(0.31, 0.07), Vector2(0.29, 0.11), Vector2(0.2, 0.1)]), 18)
		k.paint(Color("5d5048"), 0.5, 0.6, STEEL); k.lathe(PackedVector2Array([Vector2(0.03, -0.03), Vector2(0.1, -0.035), Vector2(0.18, -0.055), Vector2(0.205, -0.1), Vector2(0.225, -0.105), Vector2(0.225, 0.105), Vector2(0.205, 0.1), Vector2(0.18, 0.055), Vector2(0.1, 0.035), Vector2(0.03, 0.03)]), 16, 0.0, TAU, false); k.pop()
	# lamps' sockets, plates, the grille
	k.paint(Color("070707"), 0.1, 0.7); var nose := 2.235 if kind == 0 else 2.27
	for s: float in [-0.52, 0.52]: k.at(Vector3(s, 0.575 if kind == 0 else 0.72, nose), Vector3(0, s * 0.36, 0)); k.rbox(Vector3(0.32, 0.11, 0.1), Vector3.ZERO, 0.03, 1); k.pop(); k.at(Vector3(s * 1.06, 0.7, -2.29), Vector3(0, -s * 0.36, 0)); k.rbox(Vector3(0.26, 0.13, 0.06), Vector3.ZERO, 0.02, 1); k.pop()
	for i in 4: k.slab(-0.33, 0.5 + i * 0.033, nose + 0.02, 0.33, 0.52 + i * 0.033, nose + 0.09)
	var sd := R.randf() * 9.0
	warp(k, from, func(p: Vector3) -> Vector3:   # (buckled by the heat)
		return p + Vector3(sin(p.z * 3.1 + sd) * 0.014, (sin(p.x * 3.3 + p.z * 2.3 + sd) + sin(p.z * 5.1 - sd)) * 0.014 * smoothstep(0.4, 1.2, p.y), cos(p.x * 4.0 + sd) * 0.012))
	if flat: warp(k, from, func(p: Vector3) -> Vector3:
		return Vector3(p.x * 1.16 + sin(p.z * 6.0 + sd) * 0.05, 0.012 + maxf(0.0, p.y - 0.2) * 0.34 + (sin(p.x * 7.0 + sd) * sin(p.z * 4.3 - sd)) * 0.06 * clampf((p.y - 0.25) * 2.0, 0.0, 1.0), p.z * 1.04 + sin(p.x * 5.0 + sd) * 0.04))   # (its belly on the road)

## a city bus burnt out, 10.6 m long along z
static func bus(k: ArtKit, R: RandomNumberGenerator) -> void:
	var from := k.vs.size(); var L := 5.3; var W := 1.25; var H := 3.0; k.paint(Color("7a7f78"), 0.35, 0.55, CAR)
	for s: float in [-1.0, 1.0]:
		var out := Vector3(s, 0, 0); var x := s * W; var xi := s * (W - 0.07)
		var panel := func(z0: float, z1: float, y0: float, y1: float) -> void:
			k.slab(minf(x, xi), y0, z0, maxf(x, xi), y1, z1, true)
		panel.call(-L, L, 2.45, H - 0.08); panel.call(-L, L, 0.95, 1.4)
		for q: Array in [[-L, -3.95], [-2.95, 2.0], [3.0, L]]: panel.call(q[0], q[1], 0.38, 0.95)   # (its wheels between these)
		for i in 8: var z := -L + 0.06 + i * (2.0 * L - 0.12) / 7.0; panel.call(z - 0.06, z + 0.06, 1.4, 2.45)
		for z: float in [-3.45, 2.5]:
			k.paint(Color("1b1918"), 0.0, 0.9); k.at(Vector3(s * (W - 0.18), 0.46, z), Vector3(0, 0, PI / 2.0)); k.lathe(PackedVector2Array([Vector2(0.27, -0.1), Vector2(0.3, -0.13), Vector2(0.42, -0.145), Vector2(0.46, -0.11), Vector2(0.46, 0.11), Vector2(0.42, 0.145), Vector2(0.3, 0.13), Vector2(0.27, 0.1)]), 20)
			k.paint(Color("6a5648"), 0.3, 0.7, CAR); k.lathe(PackedVector2Array([Vector2(0.02, -0.1), Vector2(0.075, -0.1), Vector2(0.09, -0.05), Vector2(0.21, -0.03), Vector2(0.245, -0.1), Vector2(0.275, -0.115), Vector2(0.275, 0.115), Vector2(0.245, 0.1), Vector2(0.21, 0.03), Vector2(0.09, 0.05), Vector2(0.075, 0.1), Vector2(0.02, 0.1)]), 20)
			for i in 8: var a := TAU * i / 8.0; k.at(Vector3(cos(a) * 0.15, 0, sin(a) * 0.15)); k.cyl(0.016, 0.016, 0.12, 6); k.pop()
			k.pop(); k.paint(Color("0a0908"), 0.0, 1.0); k.slab(minf(s * (W - 0.44), s * (W - 0.4)), 0.36, z - 0.6, maxf(s * (W - 0.44), s * (W - 0.4)), 0.96, z + 0.6); k.slab(minf(s * (W - 0.4), x), 0.93, z - 0.6, maxf(s * (W - 0.4), x), 0.955, z + 0.6); k.paint(Color("7a7f78"), 0.35, 0.55, CAR)   # (a rusted rim, its bolts, the dark of the wheel's own box)
	for q: Array in [[L, 1.0], [-L, -1.0]]:   # its two ends
		var z: float = q[0]; var zi: float = z - float(q[1]) * 0.08
		k.slab(-W, 0.4, minf(z, zi), W, 1.25, maxf(z, zi), true); k.slab(-W, 2.5, minf(z, zi), W, H - 0.08, maxf(z, zi), true)
		for x: float in [-W + 0.06, 0.0, W - 0.06]: k.slab(x - 0.05, 1.25, minf(z, zi), x + 0.05, 2.5, maxf(z, zi))
	var rows: Array = []
	for j in 9:
		var row := PackedVector3Array(); var z := lerpf(-L, L, j / 8.0)
		for i in 7: var u := i / 6.0 * 2.0 - 1.0; row.push_back(Vector3(u * W, H - 0.02 - 0.1 * pow(absf(u), 6.0) + _r(R, -0.03, 0.02) - (0.25 * exp(-pow((z - 1.0) / 1.3, 2.0)) * (1.0 - u * u)), z))
		rows.push_back(row)
	k.sheet(rows, Vector3.UP)
	k.paint(Color("121110"), 0.0, 0.95); k.slab(-W + 0.08, 0.6, -L + 0.1, W - 0.08, 0.72, L - 0.1, true)
	k.paint(Color("2e241e"), 0.3, 0.85, STEEL)
	for i in 8:
		for x: float in [-0.95, -0.5, 0.5, 0.95]:
			if R.randf() < 0.25: continue
			var z := -4.4 + i * 1.12; k.slab(x - 0.19, 1.05, z - 0.18, x + 0.19, 1.1, z + 0.2, true); bar(k, Vector3(x - 0.17, 1.1, z - 0.18), Vector3(x - 0.17, 1.65, z - 0.3), 0.03); bar(k, Vector3(x + 0.17, 1.1, z - 0.18), Vector3(x + 0.17, 1.65, z - 0.3), 0.03); bar(k, Vector3(x - 0.17, 1.63, z - 0.3), Vector3(x + 0.17, 1.63, z - 0.3), 0.03)
	var sd := R.randf() * 9.0
	warp(k, from, func(p: Vector3) -> Vector3: return p + Vector3(sin(p.z * 1.7 + sd) * 0.03, 0, 0) * smoothstep(0.8, 2.6, p.y))

## a tank (the picture's, at his feet), its nose to +z: 7.9 m of hull, the gun 1.5 m past it; turn: its turret's; dead: burnt
static func tank(k: ArtKit, turn := 0.0, dead := false) -> void:
	var c := Color("6f6a50") if not dead else Color("3f3a32"); var A := ARMOR; k.paint(c, 0.15, 0.65, A, 0, 0.5 if dead else 0.0)
	across(k, PackedVector2Array([Vector2(-3.9, 0.62), Vector2(-3.95, 1.2), Vector2(-3.75, 1.5), Vector2(1.9, 1.5), Vector2(3.75, 1.16), Vector2(3.95, 0.98), Vector2(3.35, 0.48), Vector2(-3.3, 0.42)]), 2.44, 0.03)
	for s: float in [-1.0, 1.0]:
		across(k, PackedVector2Array([Vector2(-3.85, 1.14), Vector2(-3.85, 1.47), Vector2(2.0, 1.47), Vector2(3.6, 1.2), Vector2(3.6, 1.12)]), 0.66, 0.02, s * 1.52)
		for i in 7:   # the skirts, a plate to each wheel, hung a little unevenly
			var z := -3.55 + i * 1.02; k.at(Vector3(s * 1.87, 0, 0), Vector3(0, 0, s * 0.02 * ((i * 7) % 3))); k.slab(-0.025, 0.56 + 0.02 * ((i * 5) % 3), z, 0.025, 1.2, z + 0.99, true); k.pop()
		# the running gear: seven wheels with their tyres, the dark behind them, and the track round it all, shoe by shoe, each with its cleat
		k.paint(Color("0b0a09"), 0.0, 1.0)
		var o := PackedVector2Array()
		for i in 9: var a := PI / 2.0 + PI * i / 8.0; o.push_back(Vector2(-3.35 + cos(a) * 0.4, 0.62 + sin(a) * 0.4))
		o.push_back(Vector2(-2.7, 0.09)); o.push_back(Vector2(2.55, 0.09))
		for i in 9: var a := -PI / 2.0 + PI * i / 8.0; o.push_back(Vector2(3.35 + cos(a) * 0.32, 0.7 + sin(a) * 0.32))
		across(k, o, 0.36, 0.0, s * 1.46); k.paint(Color("37302a"), 0.35, 0.72, TRACK)
		var walk := 0.0
		for i in o.size() - 1:   # (its way back over the top is behind the skirts: not made)
			var a := o[i]; var d := o[i + 1] - a; var l := d.length(); d /= l
			while walk < l:
				var p := a + d * walk; k.at(Vector3(s * 1.52, p.y, p.x), Vector3(atan2(-d.y, d.x), 0, 0)); k.slab(-0.29, -0.045, -0.071, 0.29, 0.0, 0.071, true); k.slab(-0.26, -0.082, -0.022, 0.26, -0.045, 0.022, true); k.pop(); walk += 0.162
			walk -= l
		for i in 7:
			k.at(Vector3(s * 1.66, 0.425, -2.5 + i * 0.83), Vector3(0, 0, -s * PI / 2.0)); k.paint(Color("161513"), 0.0, 0.95); k.cyl(0.335, 0.33, 0.1, 20)
			k.at(Vector3(0, 0.1, 0)); k.paint(c.darkened(0.2), 0.25, 0.7, A); k.cyl(0.255, 0.23, 0.03, 18); k.cyl(0.13, 0.11, 0.075, 10); k.paint(Color("2c2723"), 0.5, 0.6)
			for j in 8: k.at(Vector3(cos(j * TAU / 8.0) * 0.18, 0.026, sin(j * TAU / 8.0) * 0.18)); k.cyl(0.018, 0.013, 0.018, 5); k.pop()
			k.pop(); k.pop()
		k.paint(c, 0.15, 0.65, A, 0, 0.5 if dead else 0.0)
	for i in 9: k.slab(-1.1, 0.72 + i * 0.07, -3.99, 1.1, 0.755 + i * 0.07, -3.93, true)   # the grille at its back
	for s: float in [-1.0, 1.0]:   # behind: a bin on each side, its lid, a lamp in its cage, a hook and its shackle
		k.rbox(Vector3(0.56, 0.24, 0.72), Vector3(s * 1.5, 1.6, -3.34), 0.02, 1); k.rbox(Vector3(0.6, 0.04, 0.76), Vector3(s * 1.5, 1.735, -3.34), 0.012, 1); k.slab(s * 1.5 - 0.05, 1.64, -3.74, s * 1.5 + 0.05, 1.72, -3.7, true)
		k.rbox(Vector3(0.2, 0.13, 0.09), Vector3(s * 1.0, 1.38, -3.92), 0.015, 1); k.slab(s * 0.62 - 0.05, 0.62, -4.06, s * 0.62 + 0.05, 0.76, -3.86, true); k.at(Vector3(s * 0.62, 0.66, -4.05), Vector3(0, 0, PI / 2.0)); k.torus(0.075, 0.019, 12, 6); k.pop()
	for s: float in [-0.95, 0.95]: k.slab(s - 0.13, 1.18, 3.55, s + 0.13, 1.34, 3.72); k.slab(s - 0.2, 0.86, 3.86, s - 0.1, 1.0, 4.05, true)
	k.at(Vector3(0.0, 1.5, 0.95)); k.slab(-0.42, 0.0, -0.3, 0.42, 0.09, 0.42); k.pop()   # the driver's hatch
	# the turret: flat plates, broad at the front
	k.at(Vector3(0, 0, -0.25), Vector3(0.0 if not dead else 0.05, turn, 0.0 if not dead else -0.06))
	var ring := func(y: float, i: float) -> PackedVector3Array:
		var out := PackedVector3Array()
		for q: Vector2 in [Vector2(-0.95, 2.1), Vector2(0.95, 2.1), Vector2(1.7, 1.25), Vector2(1.72, -1.5), Vector2(1.25, -2.45), Vector2(-1.25, -2.45), Vector2(-1.72, -1.5), Vector2(-1.7, 1.25)]: out.push_back(Vector3(q.x * (1.0 - i * 0.1), y, q.y * (1.0 - i * 0.07) - i * 0.06))
		return out
	k.grid([ring.call(1.56, 0.6), ring.call(1.72, 0.0), ring.call(2.12, 0.35), ring.call(2.36, 1.0)], true, false); k.cap(ring.call(2.36, 1.0), Vector3(0, 1, 0)); k.cap(ring.call(1.56, 0.6), Vector3(0, 3, 0))
	k.rbox(Vector3(0.78, 0.52, 0.7), Vector3(0, 1.98, 1.95), 0.05, 1)
	var g := -0.02 if not dead else -0.16; var g0 := Vector3(0, 1.98, 2.1); var gd := Vector3(0, sin(g), cos(g))
	k.tube(PackedVector3Array([g0, g0 + gd * 1.6, g0 + gd * 1.7, g0 + gd * 2.5, g0 + gd * 2.6, g0 + gd * 4.75, g0 + gd * 4.8, g0 + gd * 5.2]), PackedFloat32Array([0.13, 0.115, 0.155, 0.155, 0.1, 0.088, 0.1, 0.1]), 12)
	k.paint(Color("060606"), 0.0, 1.0); k.push(Transform3D(Basis.IDENTITY, g0 + gd * 5.203)); k.dome(Vector3.ZERO, gd, 0.062, 0.002, 10); k.pop(); k.paint(c, 0.15, 0.65, A, 0, 0.5 if dead else 0.0)
	k.at(Vector3(0.72, 2.34, -0.35)); k.cyl(0.46, 0.42, 0.2, 14); k.at(Vector3(0, 0.2, 0)); k.cyl(0.3, 0.27, 0.08, 12); k.pop(); k.pop()
	k.at(Vector3(-0.68, 2.34, -0.4)); k.cyl(0.38, 0.36, 0.1, 14); k.pop(); k.rbox(Vector3(0.36, 0.34, 0.42), Vector3(0.82, 2.48, 0.75), 0.03, 1); k.rbox(Vector3(0.26, 0.24, 0.3), Vector3(-0.72, 2.44, 0.6), 0.03, 1)
	k.paint(Color("2f2b27"), 0.6, 0.5)   # its machine gun, the aerials, the smoke launchers, the rack behind
	bar(k, Vector3(0.72, 2.62, 0.05), Vector3(0.72, 2.92, 0.05), 0.06); k.slab(0.66, 2.86, -0.35, 0.78, 3.0, 0.45, true); bar(k, Vector3(0.72, 2.94, 0.45), Vector3(0.72, 2.95, 1.35), 0.04); k.slab(0.8, 2.82, 0.0, 0.98, 3.0, 0.24, true)
	for s: float in [-1.0, 1.0]:
		for i in 6: k.at(Vector3(s * (1.62 + 0.05 * (i % 3)), 2.0 + 0.13 * int(i / 3), 0.86 - 0.14 * (i % 3)), Vector3(0.7, s * 0.5, 0)); k.cyl(0.05, 0.05, 0.2, 7); k.pop()
		k.tube(PackedVector3Array([Vector3(s * 1.1, 2.3, -2.2), Vector3(s * 1.12, 3.4, -2.3), Vector3(s * 1.2, 4.5, -2.55)]), 0.012, 4, false)
		for y: float in [1.8, 2.05, 2.28]: bar(k, Vector3(s * 1.2, y, -2.44), Vector3(s * 1.05, y, -2.95), 0.03)
	for y: float in [1.8, 2.05, 2.28]: bar(k, Vector3(-1.05, y, -2.95), Vector3(1.05, y, -2.95), 0.03)
	for i in 7: bar(k, Vector3(-1.05 + i * 0.35, 1.8, -2.95), Vector3(-1.05 + i * 0.35, 2.28, -2.95), 0.025)
	k.paint(Color("5a5646"), 0.0, 0.95, SACK); k.rbox(Vector3(0.8, 0.34, 0.36), Vector3(-0.5, 2.0, -2.7), 0.12, 2); k.rbox(Vector3(0.7, 0.3, 0.34), Vector3(0.45, 1.98, -2.7), 0.12, 2); k.pop()

## a lorry, its box behind (on the highway; the picture's), 7.6 m along z
static func lorry(k: ArtKit, R: RandomNumberGenerator) -> void:
	k.paint(Color("5b6266"), 0.3, 0.6, CAR); k.slab(-1.2, 0.95, -4.4, 1.2, 3.35, 1.1, true); k.paint(Color("3a3f42"), 0.4, 0.6, STEEL)
	for i in 9: var z := -4.3 + i * 0.66; k.slab(-1.23, 0.95, z, -1.2, 3.35, z + 0.06); k.slab(1.2, 0.95, z, 1.23, 3.35, z + 0.06)
	k.paint(Color("6a4038"), 0.35, 0.55, CAR); across(k, PackedVector2Array([Vector2(1.35, 0.6), Vector2(1.35, 2.5), Vector2(2.3, 2.5), Vector2(2.75, 1.65), Vector2(3.15, 1.5), Vector2(3.2, 0.6)]), 2.1, 0.06)
	k.paint(Color("08090a"), 0.0, 0.5); k.at(Vector3(0, 2.06, 2.56), Vector3(-0.49, 0, 0)); k.slab(-0.92, -0.36, -0.02, 0.92, 0.36, 0.02); k.pop()
	for s: float in [-1.0, 1.0]: k.slab(minf(s * 1.04, s * 1.07), 1.6, 1.6, maxf(s * 1.04, s * 1.07), 2.3, 2.35)
	k.paint(Color("161616"), 0.0, 0.9)
	for q: Array in [[-0.95, 2.4], [0.95, 2.4], [-0.95, -2.6], [0.95, -2.6], [-0.95, -3.6], [0.95, -3.6]]: k.at(Vector3(q[0], 0.46, q[1]), Vector3(0, 0, PI / 2.0)); k.at(Vector3(0, -0.13, 0)); k.cyl(0.46, 0.46, 0.26, 14); k.pop(); k.pop()
	k.slab(-0.9, 0.6, -4.3, 0.9, 0.95, 2.6, true)

## a shipping container of the army's stores by the wall ((다음 버전)): 6.06 m along z, its sides folded steel, its doors at +z; high: another on it, askew
static func container(k: ArtKit, R: RandomNumberGenerator, high := false) -> void:
	var cols := [Color("6d3328"), Color("2f4a5c"), Color("55593f"), Color("7b7466")]; var c0 := R.randi() % 4
	for st in (2 if high else 1):
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if st == 0 else _r(R, 0.1, 0.2)), Vector3(0.0 if st == 0 else 0.12, 2.6 * st, 0.0 if st == 0 else -0.3))); var W := 1.22; var L := 3.03; var H := 2.6; var col: Color = cols[(c0 + st * 1) % 4]
		k.paint(col, 0.3, 0.62, STORE); k.slab(-W + 0.06, 0.12, -L + 0.08, W - 0.06, H - 0.06, L - 0.1)
		for s: float in [-1.0, 1.0]:   # the folds of its long sides
			for i in 19: var z := -L + 0.24 + i * 0.3; k.slab(minf(s * (W - 0.07), s * (W - 0.02)), 0.17, z, maxf(s * (W - 0.07), s * (W - 0.02)), H - 0.13, z + 0.17, true)
		for i in 7: var x := -W + 0.2 + i * 0.3; k.slab(x, 0.17, -L + 0.03, x + 0.17, H - 0.13, -L + 0.1, true)
		k.paint(col.darkened(0.3), 0.35, 0.6, STORE)   # its frame, and the castings at its corners
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				k.slab(minf(x * W, x * (W - 0.13)), 0, minf(z * L, z * (L - 0.13)), maxf(x * W, x * (W - 0.13)), H, maxf(z * L, z * (L - 0.13)), true)
				for y: float in [0.0, H - 0.13]: k.slab(minf(x * (W + 0.012), x * (W - 0.16)), y, minf(z * (L + 0.012), z * (L - 0.18)), maxf(x * (W + 0.012), x * (W - 0.16)), y + 0.13, maxf(z * (L + 0.012), z * (L - 0.18)))
			for y: float in [0.0, H - 0.11]: k.slab(minf(x * W, x * (W - 0.09)), y, -L + 0.1, maxf(x * W, x * (W - 0.09)), y + 0.13 - 0.02 * signf(y), L - 0.1)
		for z: float in [-1.0, 1.0]: for y: float in [0.0, H - 0.11]: k.slab(-W + 0.1, y, minf(z * L, z * (L - 0.09)), W - 0.1, y + 0.13 - 0.02 * signf(y), maxf(z * L, z * (L - 0.09)))
		k.paint(col.darkened(0.1), 0.3, 0.6, STORE)   # the doors: two leaves, their four rods and handles
		for s: float in [-1.0, 1.0]: k.slab(minf(s * 0.015, s * (W - 0.14)), 0.15, L - 0.12, maxf(s * 0.015, s * (W - 0.14)), H - 0.13, L - 0.05, true)
		k.paint(Color("7b7f82"), 0.5, 0.5)
		for x: float in [-0.82, -0.32, 0.32, 0.82]: bar(k, Vector3(x, 0.1, L - 0.02), Vector3(x, H - 0.08, L - 0.02), 0.035); bar(k, Vector3(x, 1.05, L), Vector3(x + 0.3 * signf(x) * (1.0 if absf(x) < 0.5 else -1.0), 1.0, L + 0.01), 0.03)
		k.paint(Color("c9c3b2"), 0.0, 0.8); k.slab(0.42, 1.62, L - 0.052, 0.95, 1.95, L - 0.044); k.pop()

## a street lamp with its arms bowed out over the road (dirs: which ways, 1 or -1 along x), dark
static func lamp(k: ArtKit, p: Vector3, h: float, dirs: Array, lean := 0.0) -> void:
	k.paint(Color("4a5054"), 0.55, 0.5, STEEL); k.at(p, Vector3(lean, 0, lean * 0.6)); k.cyl(0.16, 0.13, 0.5, 8); k.tube(PackedVector3Array([Vector3.ZERO, Vector3(0, h * 0.5, 0), Vector3(0, h - 0.8, 0)]), PackedFloat32Array([0.1, 0.075, 0.06]), 7, false)
	for d: float in dirs:
		k.tube(ArtKit.bezier(Vector3(0, h - 0.8, 0), Vector3(0, h + 0.1, 0), Vector3(d * 0.6, h + 0.25, 0), Vector3(d * 1.9, h + 0.15, 0), 7), 0.042, 6, false); k.at(Vector3(d * 2.1, h + 0.13, 0)); k.rbox(Vector3(0.62, 0.11, 0.26), Vector3.ZERO, 0.04, 1); k.pop()
	k.pop()

## a pole of the power line, leaning, its two arms, their insulators, and the wires hanging off it torn (the picture's right side)
static func pole(k: ArtKit, p: Vector3, h: float, lean: Vector2, yaw: float, R: RandomNumberGenerator, wires := 4) -> Array:
	var ends: Array = []; k.at(p, Vector3(lean.x, yaw, lean.y)); k.paint(Color("3a3632"), 0.0, 0.92, WOOD)
	k.tube(PackedVector3Array([Vector3(0, -0.3, 0), Vector3(0.02, h * 0.5, 0), Vector3(0, h, 0)]), PackedFloat32Array([0.17, 0.14, 0.11]), 8)
	for q: Array in [[h - 0.5, 1.35], [h - 1.45, 1.1]]:
		var y: float = q[0]; var w: float = q[1]; k.paint(Color("34302c"), 0.0, 0.92, WOOD); k.slab(-w, y - 0.07, 0.08, w, y + 0.07, 0.2, true); k.paint(Color("3b3a38"), 0.6, 0.6, STEEL); bar(k, Vector3(-w * 0.6, y - 0.06, 0.14), Vector3(0, y - 0.62, 0.1), 0.03); bar(k, Vector3(w * 0.6, y - 0.06, 0.14), Vector3(0, y - 0.62, 0.1), 0.03)
		k.paint(Color("8a9290"), 0.0, 0.3, GLASS)
		for x: float in [-w * 0.92, -w * 0.45, w * 0.45, w * 0.92]: k.at(Vector3(x, y + 0.07, 0.14)); k.cyl(0.03, 0.03, 0.06, 6); k.at(Vector3(0, 0.05, 0)); k.cyl(0.055, 0.04, 0.09, 7); k.pop(); k.pop(); ends.push_back(k.xf * Vector3(x, y + 0.2, 0.14))
	k.pop(); k.paint(Color("0b0b0b"), 0.2, 0.7)
	for i in wires:   # a torn one: down from its insulator, trailing on the ground
		var a: Vector3 = ends[R.randi() % ends.size()]; var g := Vector3(a.x + _r(R, -2.6, 2.6), 0.03, a.z + _r(R, -2.6, 2.6)); var t := g + Vector3(_r(R, -2.5, 2.5), 0.0, _r(R, -2.5, 2.5))
		k.tube(ArtKit.bezier(a, a + Vector3(0, -a.y * 0.55, 0), Vector3(g.x, a.y * 0.25, g.z), g, 9), 0.014, 3, false); k.tube(PackedVector3Array([g, g.lerp(t, 0.5) + Vector3(0.2, 0.05, -0.2), t]), 0.014, 3, false)
	return ends

## a heap of what was a house: a mound of dust and lumps with slabs, beams and bent iron sticking out of it; r across, h high
static func heap(k: ArtKit, x: float, z: float, r: float, h: float, R: RandomNumberGenerator, lumps := 46, turn := 0.0, wide := 1.0) -> void:
	k.at(Vector3(x, 0, z), Vector3(0, turn, 0), Vector3(1.0, 1.0, wide)); k.paint(Color("6e6a63"), 0.0, 0.95, RUBBLE)
	var rows: Array = []; var sd := R.randf() * 50.0
	var hat := func(a: float, t: float) -> float: return h * pow(1.0 - t, 1.25) * (0.72 + 0.3 * sin(a * 3.0 + sd) * t + 0.18 * sin(a * 7.0 - sd * 2.0) * (0.3 + t))
	for j in 7:
		var t := j / 6.0; var row := PackedVector3Array()
		for i in 18: var a := TAU * i / 18.0; var rr := r * t * (1.0 + 0.16 * sin(a * 2.0 + sd) + 0.09 * sin(a * 5.0 + sd)); row.push_back(Vector3(cos(a) * rr, maxf(-0.05, float(hat.call(a, t)) + (R.randf_range(-0.09, 0.09) * h if j < 6 else -0.06)), sin(a) * rr))
		rows.push_back(row)
	k.grid(rows, true, false, [], PackedFloat32Array(), false, Vector3.UP)
	for i in lumps:
		var a := R.randf() * TAU; var t := pow(R.randf(), 0.7); var s := _r(R, 0.12, 0.62) * (1.0 if R.randf() < 0.75 else 1.9) * clampf(r / 4.0, 0.6, 1.3); var brick := R.randf() < 0.22
		k.paint(Color("7d5648") if brick else Color("83817b").darkened(R.randf() * 0.3), 0.0, 0.92, BRICK if brick else CONC, 0, R.randf() * 0.35)
		k.at(Vector3(cos(a) * r * t, maxf(0.0, float(hat.call(a, t))) + s * 0.12, sin(a) * r * t), Vector3(_r(R, -0.7, 0.7), R.randf() * TAU, _r(R, -0.7, 0.7)))
		var b := Vector3(s, s * _r(R, 0.25, 0.7), s * _r(R, 0.5, 1.3)) * 0.5; k.slab(-b.x, -b.y, -b.z, b.x, b.y, b.z, true); k.pop()
	for i in int(lumps * 0.2):   # iron, bent
		var a := R.randf() * TAU; var t := R.randf() * 0.8; var p := Vector3(cos(a) * r * t, maxf(0.0, float(hat.call(a, t))), sin(a) * r * t); var d := Vector3(_r(R, -1, 1), _r(R, 0.5, 1.4), _r(R, -1, 1)) * _r(R, 0.4, 1.1)
		k.paint(Color("4a3427"), 0.4, 0.8, STEEL); k.tube(PackedVector3Array([p, p + d * 0.6, p + d + Vector3(d.z, -0.3, -d.x) * 0.5]), 0.014, 4, false)
	for i in int(lumps * 0.1):   # and beams
		var a := R.randf() * TAU; var t := R.randf() * 0.6; k.paint(Color("3a3129"), 0.0, 0.92, WOOD, 0, 0.2); k.at(Vector3(cos(a) * r * t, maxf(0.1, float(hat.call(a, t))) + 0.1, sin(a) * r * t), Vector3(_r(R, -0.6, 0.5), R.randf() * TAU, 0.1)); k.slab(-0.07, -0.07, -_r(R, 0.8, 1.7), 0.07, 0.07, _r(R, 0.8, 1.7), true); k.pop()
	k.pop()

## a wall with rows of window holes: from p along `u` (n bays, each `bay` wide) and up (its floors, each `fl` high), t thick
## behind the face that looks to `out`. gone(i, j): that piece of it is no more (i the bay, j the floor; the top breaks off
## ragged); the paint's own pattern on it
static func facade(k: ArtKit, p: Vector3, u: Vector3, out: Vector3, n: int, floors: int, bay: float, fl: float, t: float, gone: Callable, R: RandomNumberGenerator, col: Color, pat := CONC) -> void:
	k.push(Transform3D(Basis(u, Vector3.UP, out), p))   # (its own x along the wall, z out of it; mirrored or not, the faces know their sides)
	for j in floors:
		for i in n:
			if gone.call(i, j): continue
			var open: bool = j + 1 >= floors or bool(gone.call(i, j + 1)); var x := i * bay; var y := j * fl
			k.paint(col.darkened(R.randf() * 0.12), 0.0, 0.9, pat, 0, 0.35 if R.randf() < 0.2 else 0.0)
			var wx0 := x + bay * 0.2; var wx1 := x + bay * 0.8; var wy0 := y + (fl * 0.28 if j > 0 else 0.0); var wy1 := y + fl * 0.84
			k.slab(x, y, -t, wx0, y + fl * (_r(R, 0.55, 1.0) if open else 1.0), 0.0, open); k.slab(wx1, y, -t, x + bay, y + fl * (_r(R, 0.55, 1.0) if open else 1.0), 0.0, open)
			if wy0 > y: k.slab(wx0, y, -t, wx1, wy0, 0.0, true)
			if not open or R.randf() < 0.4: k.slab(wx0, wy1, -t, wx1, y + fl, 0.0, true)
			if j > 0: k.paint(col.lightened(0.06), 0.0, 0.9, CONC); k.slab(wx0 - 0.08, wy0 - 0.08, -0.02, wx1 + 0.08, wy0, 0.12, true)   # (the sill)
			if R.randf() < 0.55:   # what is left of the window: its frame, a jag of glass
				k.paint(Color("2b2b2a"), 0.3, 0.7, STEEL); var z := -t * 0.55; k.slab(wx0, wy0, z - 0.03, wx0 + 0.06, wy1, z + 0.03); k.slab(wx1 - 0.06, wy0, z - 0.03, wx1, wy1, z + 0.03); k.slab(wx0, wy1 - 0.06, z - 0.03, wx1, wy1, z + 0.03, true); k.slab((wx0 + wx1) * 0.5 - 0.03, wy0, z - 0.03, (wx0 + wx1) * 0.5 + 0.03, wy1, z + 0.03)
				k.paint(Color("20272a"), 0.0, 0.08, GLASS); var g0 := Vector3(wx0, wy0, z); var gw := (wx1 - wx0) * _r(R, 0.2, 0.45); var gh := (wy1 - wy0) * _r(R, 0.25, 0.8)
				for sg: float in [1.0, -1.0]: var a := k._v(g0, Vector3(0, 0, sg)); var b := k._v(g0 + Vector3(gw, 0, 0), Vector3(0, 0, sg)); var c := k._v(g0 + Vector3(0, gh, 0), Vector3(0, 0, sg)); k._tri(a, b, c)
			if open and R.randf() < 0.6:   # iron out of its broken top
				k.paint(Color("4a3427"), 0.4, 0.8, STEEL)
				for q in 2: var b := Vector3(x + bay * _r(R, 0.02, 0.98), y + fl * 0.5, -t * 0.5); k.tube(PackedVector3Array([b, b + Vector3(_r(R, -0.1, 0.1), fl * 0.6, 0), b + Vector3(_r(R, -0.5, 0.5), fl * 0.6 + _r(R, 0.0, 0.5), _r(R, -0.4, 0.4))]), 0.016, 4, false)
	k.pop()

# ---------------- the wall the army shut the city in with ((다음 버전), the owner's: "맵의 경계를 분명히 해야해") ----------------
const PANEL := 4.6; const WALL_H := 11.0; const FOOT := 0.9   # (a panel's width; how high it stands; how far its foot comes out before its face)
## one length of it, from the origin along +x, PANEL wide: its foot's edge at z 0, its face at z -FOOT, the city on the +z side.
## Concrete cast in one piece with its foot, a post of steel at its joint, the warning along it at a man's height, wire on top
static func wall(k: ArtKit, R: RandomNumberGenerator, brace := false) -> void:
	var g := Color("85878a").darkened(R.randf() * 0.14); var w := PANEL; k.paint(g, 0.0, 0.92, CONC)
	across(k, PackedVector2Array([Vector2(-FOOT - 0.75, 0.0), Vector2(-0.02, 0.0), Vector2(-0.04, 0.3), Vector2(-FOOT + 0.12, 1.25), Vector2(-FOOT, WALL_H), Vector2(-FOOT - 0.6, WALL_H)]), w - 0.05, 0.03, w * 0.5)
	for y: float in [3.0, 5.6, 8.2]: k.paint(g.darkened(0.3), 0.0, 0.95, CONC); k.slab(0.05, y, -FOOT - 0.02, w - 0.05, y + 0.07, -FOOT + 0.115 - 0.0123 * (y - 1.25) - 0.012)   # (where the shuttering met)
	k.paint(Color("b8891c"), 0.0, 0.8, HAZARD); k.slab(0.03, 1.55, -FOOT - 0.02, w - 0.03, 2.5, -FOOT + 0.135); k.slab(0.03, WALL_H - 0.62, -FOOT - 0.02, w - 0.03, WALL_H - 0.12, -FOOT + 0.03)
	k.paint(Color("4d5458"), 0.5, 0.55, STORE); RampartArt.ibeam(k, Vector3(0, 0.0, -FOOT + 0.1), Vector3(0, WALL_H + 0.25, -FOOT + 0.02), 0.34, 0.3, Vector3.BACK)
	if brace: RampartArt.ibeam(k, Vector3(0, 6.6, -FOOT + 0.1), Vector3(0, 0.05, -0.1), 0.24, 0.2, Vector3.BACK); k.slab(-0.3, 0.0, -0.32, 0.3, 0.16, -0.01, true)
	bar(k, Vector3(0, WALL_H, -FOOT - 0.1), Vector3(0, WALL_H + 0.95, -FOOT + 0.55), 0.07)   # its wire: an arm leaning in over the city, four strands and a coil
	k.paint(Color("6a6e70"), 0.7, 0.4)
	for i in 4: var f := 0.2 + i * 0.26; var a := Vector3(0, WALL_H, -FOOT - 0.1).lerp(Vector3(0, WALL_H + 0.95, -FOOT + 0.55), f); k.tube(PackedVector3Array([a - Vector3(0, 0.05 * R.randf(), 0), a + Vector3(w, 0, 0)]), 0.014, 3, false)
	var coil := PackedVector3Array()   # (six hundred metres of it, never nearer to you than nine: no finer than is seen from there)
	for i in 22: var t := i / 21.0; var a := t * TAU * 4.0; coil.push_back(Vector3(t * w, WALL_H + 0.42 + sin(a) * 0.36, -FOOT - 0.28 + cos(a) * 0.36))
	k.tube(coil, 0.018, 3, false)

## a gate in it, shut: `w` across the leaves, its middle at the origin, its face as the wall's; two pillars, a beam over it with
## the words on it, two leaves of ribbed steel barred across
static func gate(k: ArtKit, w: float, R: RandomNumberGenerator, words_ := "") -> void:
	var h := WALL_H + 2.4; var hw := w * 0.5; var z := -FOOT
	for s: float in [-1.0, 1.0]:
		k.paint(Color("7d8083"), 0.0, 0.92, CONC); var a := s * hw; var b := s * (hw + 2.3); k.slab(minf(a, b), 0, z - 1.3, maxf(a, b), h, z + 0.75, true); k.paint(Color("b8891c"), 0.0, 0.8, HAZARD); k.slab(minf(a, b) - 0.02, 0.9, z + 0.6, maxf(a, b) + 0.02, 3.1, z + 0.78, true)
		k.paint(Color("8c8f92"), 0.0, 0.9, CONC); k.slab(minf(a, b) - 0.15, h - 0.35, z - 1.45, maxf(a, b) + 0.15, h, z + 0.9, true)
	k.paint(Color("6f7376"), 0.0, 0.92, CONC); k.slab(-hw, WALL_H - 1.7, z - 1.1, hw, WALL_H + 0.9, z + 0.35, true)
	if words_ != "": k.paint(Color("d8d3c4"), 0.0, 0.85); words(k, words_, Vector3(0, WALL_H - 0.42, z + 0.36), 1.35)
	var lh := WALL_H - 1.75
	for s: float in [-1.0, 1.0]:   # the leaves
		k.paint(Color("566065"), 0.35, 0.6, STORE); var x0 := 0.03 if s > 0.0 else -hw; k.slab(x0, 0.06, z - 0.3, x0 + hw - 0.03, lh, z - 0.12, true)
		for i in int(hw / 0.62): var x := x0 + 0.3 + i * 0.62; k.slab(x - 0.09, 2.45, z - 0.13, x + 0.09, lh - 0.1, z + 0.0, false)
		k.paint(Color("b8891c"), 0.0, 0.75, HAZARD); k.slab(x0 + 0.02, 0.35, z - 0.13, x0 + hw - 0.05, 2.4, z + 0.01, true)
		k.paint(Color("464d51"), 0.55, 0.5, STORE)
		for y: float in [2.45, 5.6, lh - 0.35]: k.slab(x0 + 0.02, y - 0.16, z - 0.12, x0 + hw - 0.05, y + 0.16, z + 0.14, true)
		bar(k, Vector3(x0 + 0.3, 2.6, z + 0.1), Vector3(x0 + hw - 0.3, 5.45, z + 0.1), 0.2); bar(k, Vector3(x0 + 0.3, 5.75, z + 0.1), Vector3(x0 + hw - 0.3, lh - 0.5, z + 0.1), 0.2)
	k.paint(Color("6b3a2c"), 0.5, 0.6, STORE)
	for y: float in [3.6, 6.9]: k.slab(-2.6, y - 0.22, z + 0.12, 2.6, y + 0.22, z + 0.4, true); for x: float in [-1.9, 1.9]: k.slab(x - 0.14, y - 0.4, z + 0.05, x + 0.14, y + 0.4, z + 0.46, true)   # (the bars across it)

## a tower at its corner, from the origin: a shaft, a room with windows all round, a mast
static func watch(k: ArtKit) -> void:
	k.paint(Color("7a7d80"), 0.0, 0.92, CONC); k.slab(-1.9, 0, -1.9, 1.9, 12.6, 1.9); k.paint(Color("6b6f72"), 0.0, 0.92, CONC); k.slab(-2.9, 12.6, -2.9, 2.9, 13.0, 2.9, true); k.slab(-2.9, 13.0, -2.9, 2.9, 13.9, 2.9)
	for x: float in [-2.7, 2.7]: for z: float in [-2.7, 2.7]: k.slab(x - 0.18, 13.9, z - 0.18, x + 0.18, 15.5, z + 0.18)
	k.paint(Color("141c1f"), 0.0, 0.1, GLASS); k.slab(-2.62, 13.9, -2.62, 2.62, 15.5, 2.62); k.paint(Color("55595c"), 0.2, 0.8, CONC); k.slab(-3.3, 15.5, -3.3, 3.3, 15.85, 3.3, true); k.paint(Color("b8891c"), 0.0, 0.8, HAZARD); k.slab(-2.95, 13.0, -2.95, 2.95, 13.45, 2.95)
	k.paint(Color("4d5458"), 0.5, 0.55, STEEL); bar(k, Vector3(0, 15.8, 0), Vector3(0, 17.3, 0), 0.12)
	for d: Vector3 in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1)]: bar(k, Vector3(d.x * 2.0, 10.8, d.z * 2.0), Vector3(d.x * 2.8, 12.6, d.z * 2.8), 0.2)

## words on a wall, their middle there, h high, their face to +z: a heavy font's letters laid flat (worked out once for each word)
static var _words := {}
static func words(k: ArtKit, text: String, mid: Vector3, h: float) -> void:
	if not _words.has(text):
		var tm := TextMesh.new(); tm.font = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Bold.ttf"); tm.font_size = 64; tm.pixel_size = 1.0; tm.depth = 0.0; tm.curve_step = 2.5; tm.text = text
		var arr := tm.get_mesh_arrays(); var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]; var I := PackedInt32Array(); var out := PackedVector2Array()
		if arr[Mesh.ARRAY_INDEX] != null: I = arr[Mesh.ARRAY_INDEX]
		if I.is_empty(): for i in V.size(): I.push_back(i)
		var lo := Vector2(1e9, 1e9); var hi := -lo
		for v in V: lo = lo.min(Vector2(v.x, v.y)); hi = hi.max(Vector2(v.x, v.y))
		for i in range(0, I.size() - 2, 3):
			if N[I[i]].z > 0.5: for j in 3: out.push_back((Vector2(V[I[i + j]].x, V[I[i + j]].y) - (lo + hi) * 0.5) / maxf(1.0, hi.y - lo.y))   # (its face alone)
		_words[text] = out
	var w: PackedVector2Array = _words[text]
	for i in range(0, w.size() - 2, 3):
		var q: Array[int] = []
		for j in 3: q.push_back(k._v(mid + Vector3(w[i + j].x * h, w[i + j].y * h, 0.012), Vector3.BACK))
		k._tri(q[0], q[1], q[2])

## the red lamps along its top, each a bulb and the light about it, going bright and dim by turns (seen through the haze from
## the middle of the city: where it ends). at: where each stands
const LAMP := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, world_vertex_coords;
varying float vK; varying vec2 vUv;
%s
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz; float ph = fract(c.x * 0.031 + c.z * 0.047); float t = 0.5 + 0.5 * sin(TIME * 2.4 + ph * 6.2831853); float d = distance(c, CAMERA_POSITION_WORLD);
	vK = (0.3 + 0.7 * t * t) * (1.0 - 0.55 * smoothstep(40.0, 180.0, d)); vUv = UV * 2.0 - 1.0;
	VERTEX = c + (INV_VIEW_MATRIX[0].xyz * vUv.x + INV_VIEW_MATRIX[1].xyz * vUv.y) * (1.3 + 0.018 * d) + INV_VIEW_MATRIX[2].xyz * 0.35;
}
void fragment() {
	float r = length(vUv); float a = pow(max(1.0 - r, 0.0), 2.6) * 0.8 + (1.0 - smoothstep(0.08, 0.17, r)) * 1.2;
	if (a <= 0.003) discard;
	ALBEDO = albedo_of(vec3(1.0, 0.16, 0.07) * a * vK); ALPHA = 1.0;
}
"""
static var _lamp: ShaderMaterial = null
static func lamps(at: Array) -> MultiMeshInstance3D:
	if _lamp == null: var sh := Shader.new(); sh.code = LAMP % Gfx.ALBEDO_GLSL; _lamp = ShaderMaterial.new(); _lamp.shader = sh; _lamp.render_priority = 3
	var q := QuadMesh.new(); q.size = Vector2(2, 2); var x: Array = []
	for p: Vector3 in at: x.push_back(Transform3D(Basis.IDENTITY, p))
	var mm := Gfx.multimesh(q, x); mm.material_override = _lamp; mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mm.custom_aabb = AABB(Vector3(-140, 0, -140), Vector3(280, 24, 280)); mm.layers = 1 << (Gfx.MAIN_ONLY - 1); return mm
