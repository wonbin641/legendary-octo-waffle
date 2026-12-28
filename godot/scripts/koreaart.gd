class_name KoreaArt
## What stage 8's land looks like (1.117.0): the relief map's layers with their cut edges, the pools of the sea and the rivers,
## the towns' blocks, the woods, the landmarks (N서울타워, 롯데월드타워, 숭례문, 첨성대, 한빛탑, the 돌하르방 of Jeju, 광안대교), three
## flags, the fence, the names; and the picture of it that lies under the tactical map. Where things are is Korea's (korea.gd).

const PLAIN := 0; const TOP := 1; const CUT := 2; const WALL := 3; const ROOF := 4; const LEAF := 5; const STONE := 6

static var _mat: ShaderMaterial = null
static var _sea: ShaderMaterial = null
static var _flag: ShaderMaterial = null
static var _flag2: ShaderMaterial = null   # (the North's)
static var _land: Array = []        # the land's meshes, kept while the stage is played again (forget)
static var _map: ImageTexture = null

const SOLID := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float snow = 0.0; uniform float wet = 0.0;   // (the weather: WarSky.paint)
varying vec3 wp; varying vec3 wn;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float spec = 0.35; vec3 n = normalize(wn);
	int pat = int(UV2.x + 0.5); float far = length(VERTEX); float nk = 1.0 - smoothstep(10.0, 45.0, far);
	float u = abs(n.x) > abs(n.z) ? wp.z : wp.x;   // (along the face)
	if (pat == 1) {   // the top of a layer: fields in the plains (UV2.y: how much of a field it is), grass and moss above
		vec4 a = texture(noise_tex, wp.xz * 0.031); vec4 b = texture(noise_tex, wp.xz * 0.23 + 0.3); vec4 c = texture(noise_tex, wp.xz * 1.7);
		vec2 q = wp.xz * mat2(vec2(0.94, 0.34), vec2(-0.34, 0.94)) / vec2(3.4, 2.3); vec2 id = floor(q); vec2 f = abs(fract(q) - 0.5);
		float ridge = smoothstep(0.455, 0.485, max(f.x, f.y)); float h = hash(id);
		vec3 paddy = mix(vec3(0.60, 0.68, 0.30), mix(vec3(0.80, 0.72, 0.36), vec3(0.45, 0.60, 0.28), step(0.4, h)), step(0.25, h));
		paddy = mix(paddy, vec3(0.52, 0.56, 0.33), ridge);
		base = mix(base, lin(paddy), UV2.y * 0.62 * (1.0 - smoothstep(60.0, 150.0, far) * 0.5));
		base *= 0.8 + (a.b - 0.5) * 0.5 + b.b * 0.4 + (c.b - 0.5) * 0.35 * nk; spec = 0.15;
	} else if (pat == 2) {   // the cut edge of a layer: earth, in thin beds
		vec4 a = texture(noise_tex, vec2(u * 0.4, wp.y * 2.6)); vec4 b = texture(noise_tex, vec2(u * 1.6, wp.y * 3.0) + 0.4);
		base *= 0.72 + a.b * 0.4 + (b.b - 0.5) * 0.35; base *= mix(0.72, 1.06, smoothstep(0.0, 0.8, fract(wp.y / 0.3 - 0.002))); spec = 0.12;
	} else if (pat == 3) {   // a block's wall: its windows, floor on floor
		vec2 q = vec2(u / 0.42, wp.y / 0.5); vec2 id = floor(q); vec2 f = fract(q); float k = 1.0 - smoothstep(35.0, 110.0, far);
		float w = step(0.2, f.x) * step(f.x, 0.8) * step(0.26, f.y) * step(f.y, 0.8); float h = hash(id + floor(n.xz * 3.0) * 7.0);
		vec3 glass = mix(lin(vec3(0.22, 0.33, 0.43)), lin(vec3(0.42, 0.55, 0.64)), h); glass = mix(glass, lin(vec3(1.0, 0.9, 0.68)), step(0.9, h));
		w = mix(0.36, w, k); base = mix(base * (0.9 + 0.2 * texture(noise_tex, vec2(u, wp.y) * 0.3).b), glass, w); rough = mix(rough, 0.18, w); spec = mix(spec, 0.6, w);
	} else if (pat == 4) { base *= 0.85 + 0.3 * texture(noise_tex, wp.xz * 0.5).b; }
	else if (pat == 5) { base *= 0.6 + 0.5 * texture(noise_tex, wp.xz * 0.9 + wp.y * 0.4).b + 0.3 * max(n.y, 0.0); spec = 0.1; }
	else if (pat == 6) { base *= 0.72 + 0.5 * texture(noise_tex, vec2(u, wp.y) * 0.9 + wp.xz * 0.2).b; base *= 0.88 + 0.12 * smoothstep(0.02, 0.06, abs(fract(wp.y / 0.32) - 0.5)); }
	if (wet > 0.0) { float w = wet * smoothstep(-0.2, 0.6, n.y); float pool = smoothstep(0.52, 0.62, texture(noise_tex, wp.xz * 0.19).b) * (pat == 1 ? 1.0 : 0.0) * nk; base *= 1.0 - 0.38 * w; rough = mix(rough, mix(0.42, 0.08, pool), w); spec = mix(spec, 0.55, w); }
	if (snow > 0.0) {   // it gathers in patches at first; the woods keep some of their green, what moves about has less on it
		float g = texture(noise_tex, wp.xz * 0.11).b * 0.55 + texture(noise_tex, wp.xz * 0.63 + 0.2).b * 0.45; float lie = smoothstep(0.0, 0.3, snow * 1.45 - g) * smoothstep(0.2, 0.7, n.y) * (pat == 1 ? 1.0 : (pat == 5 ? 0.85 : 0.6)); lie = max(lie, snow * 0.22 * step(1.5, float(pat)) * step(float(pat), 2.5));
		base = mix(base, vec3(0.66, 0.71, 0.78) * (0.86 + 0.28 * g), lie); rough = mix(rough, 0.9, lie); metal *= 1.0 - lie;
	}
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = spec;
	if (COLOR.a > 0.01) EMISSION = albedo_of(lin(COLOR.rgb) * COLOR.a * 3.0);   // (the fire behind a rocket, a tracer: ArtKit's glow)
}
"""
## the land's: the same, and what the war does to it (WarField): who holds it, scorched earth, ash, the craters, the ring of dust a
## great blast drives before it
static var _ground: ShaderMaterial = null
static func ground() -> ShaderMaterial:
	if _ground == null:
		var sh := Shader.new(); sh.code = (SOLID % Gfx.ALBEDO_GLSL).replace("void vertex() {", WAR_GLSL + WAR_FRAG + "void vertex() {\n\t{ vec3 q = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; VERTEX.y -= dug(q.xz); }\n\t").replace("	ALBEDO = albedo_of(base);", "	vec3 war_lit; base = war(base, n, war_lit);\n	ALBEDO = albedo_of(base); EMISSION = albedo_of(war_lit);").replace("if (COLOR.a > 0.01) EMISSION", "if (false) EMISSION")
		_ground = ShaderMaterial.new(); _ground.shader = sh; _ground.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return _ground
const WAR_GLSL := """
uniform sampler2D hold_tex : filter_linear, repeat_disable;   // red: whose it is (0 the South's, 1 the North's)
uniform sampler2D burn_tex : filter_linear, repeat_disable;   // red: scorched; green: ash
uniform float hold = 0.0;
uniform vec4 craters[8]; uniform int crater_n = 0;            // x, z, radius, depth
uniform vec4 rings[4];                                        // x, z, how far the blast has come, how strong
uniform vec4 glows[4];                                        // x, z, radius, how hot the ground is
float dug(vec2 p) {
	float d = 0.0;
	for (int i = 0; i < crater_n; i++) { float q = length(p - craters[i].xy) / craters[i].z; if (q < 1.7) d += craters[i].w * ((1.0 - smoothstep(0.0, 1.0, q)) - 0.35 * smoothstep(0.7, 1.05, q) * (1.0 - smoothstep(1.05, 1.7, q))); }
	return d;
}
"""
const WAR_FRAG := """
vec3 war(vec3 base, vec3 n, out vec3 war_lit) {
	war_lit = vec3(0.0);
	vec2 uv = (wp.xz - vec2(-160.0, -336.0)) / vec2(320.0, 480.0);
	vec4 b = texture(burn_tex, uv); float g = texture(noise_tex, wp.xz * 0.21).b; float g2 = texture(noise_tex, wp.xz * 0.9).b;
	float s = smoothstep(0.25, 0.75, b.r + (g - 0.5) * 0.5 * step(0.02, b.r)); base = mix(base, vec3(0.018, 0.015, 0.012) * (0.6 + g2), s * 0.88);
	base = mix(base, vec3(0.30, 0.29, 0.28) * (0.7 + 0.5 * g2), smoothstep(0.1, 0.9, b.g) * 0.75);
	for (int i = 0; i < 4; i++) {
		float d = length(wp.xz - glows[i].xy) / max(glows[i].z, 0.01);
		if (glows[i].w > 0.0 && d < 1.0) war_lit += vec3(1.0, 0.27, 0.05) * glows[i].w * pow(1.0 - d, 1.5) * smoothstep(0.35, 0.75, g * 0.6 + g2 * 0.5 + 0.15) * 3.0;
		if (rings[i].w > 0.0) { float r = length(wp.xz - rings[i].xy) - rings[i].z; float k = exp(-r * r / (0.5 + rings[i].z * 0.05)) + 0.35 * exp(min(r, 0.0) * 0.22) * step(r, 0.0); base = mix(base, vec3(0.62, 0.55, 0.45), clamp(k * rings[i].w * (0.6 + 0.6 * g2), 0.0, 0.9)); }
	}
	if (hold > 0.0) {
		float h = texture(hold_tex, uv).r; float own = smoothstep(0.3, 0.7, texture(hold_tex, uv).g) * (1.0 - 0.85 * s); vec3 c = mix(vec3(0.05, 0.22, 0.75), vec3(0.75, 0.05, 0.04), smoothstep(0.44, 0.56, h));
		float f = abs(h - 0.5); float w = max(fwidth(h) * 2.2, 0.012); base = mix(base, c, hold * own * (0.17 + 0.3 * smoothstep(0.24, 0.0, f)));
		war_lit += mix(vec3(0.12, 0.45, 1.0), vec3(1.0, 0.16, 0.08), step(0.5, h)) * hold * own * smoothstep(w, w * 0.25, f) * 0.9;
	}
	return base;
}
"""
static func mat() -> ShaderMaterial:
	if _mat == null:
		var sh := Shader.new(); sh.code = SOLID % Gfx.ALBEDO_GLSL
		_mat = ShaderMaterial.new(); _mat.shader = sh; _mat.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return _mat

## the water: solid to the eye (one wades in it to the ankles), pale and green over the shore and blue farther out, small waves,
## foam that comes and goes along the land. shore: red, how far the land is (16 m and more: 1); green, a river
const SEA := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D shore : filter_linear, repeat_disable;
uniform float snow = 0.0; uniform float wet = 0.0;
varying vec3 wp;
%s
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (length(VERTEX) > 2200.0) discard;   // (short of the farthest the camera sees and of the sheet's own edge: either was a line along the horizon)
	vec2 uv = (wp.xz - vec2(-160.0, -336.0)) / vec2(320.0, 480.0); vec4 s = texture(shore, uv);
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) s = vec4(1.0, 0.0, 0.0, 1.0);
	float d = s.r * 16.0; float far = length(VERTEX);
	vec4 a = texture(noise_tex, wp.xz * 0.045 + vec2(TIME * 0.006, TIME * 0.004)); vec4 b = texture(noise_tex, wp.xz * 0.16 - vec2(TIME * 0.011, -TIME * 0.007)); vec4 c = texture(noise_tex, wp.xz * 0.61 + vec2(TIME * 0.02, TIME * 0.015));
	vec3 col = mix(vec3(0.10, 0.36, 0.36), vec3(0.028, 0.17, 0.30), smoothstep(0.5, 6.0, d + (a.b - 0.5) * 3.0)); col = mix(col, vec3(0.014, 0.085, 0.20), smoothstep(5.0, 16.0, d + (a.b - 0.5) * 5.0));
	col = mix(col, vec3(0.05, 0.20, 0.27), s.g); col *= 0.86 + 0.28 * b.b;
	float foam = smoothstep(0.62, 0.8, c.b * 0.5 + b.b * 0.5 + 0.35 * (1.0 - smoothstep(0.0, 1.3, d + 0.35 * sin(TIME * 0.8 + a.b * 14.0)))) * (1.0 - smoothstep(0.9, 1.9, d)) * (1.0 - s.g * 0.8);
	col = mix(col, vec3(0.78, 0.84, 0.84), foam * 0.8);
	float k = 1.0 - smoothstep(25.0, 130.0, far); vec2 g = (b.rg - 0.5) * 0.34 + (c.rg - 0.5) * 0.26 + (a.rg - 0.5) * 0.12;
	float grey = max(snow, wet); col = mix(col, vec3(dot(col, vec3(0.3, 0.55, 0.15))) * vec3(0.92, 1.0, 1.08), grey * 0.55); float ice = smoothstep(0.35, 0.75, s.g) * smoothstep(0.25, 0.8, snow + (b.b - 0.5) * 0.4);
	col = mix(col, vec3(0.50, 0.58, 0.64) * (0.8 + 0.4 * a.b) * (0.75 + 0.35 * smoothstep(0.03, 0.10, abs(c.r - 0.5))), ice); g *= (1.0 - ice) * (1.0 + 0.5 * wet);   // (the rivers freeze, cracked here and there)
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(g.x * k, 1.0, g.y * k)), 0.0)).xyz);
	ALBEDO = albedo_of(col); ROUGHNESS = mix(mix(0.16, 0.85, foam), 0.35, ice); SPECULAR = 0.5 * (1.0 - 0.94 * smoothstep(90.0, 330.0, CAMERA_POSITION_WORLD.y)); METALLIC = 0.0;   // (from high above, the sun in the sea was a white patch as large as a province)
}
"""
const WATER_Y := 0.1

## the 태극기, drawn by the law's own measures (72 by 48, the circle 24 across), moving in the wind
const FLAG := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled, fog_disabled;
%s
uniform float north = 0.0;
vec2 turn(vec2 p, float a) { return vec2(cos(a) * p.x + sin(a) * p.y, -sin(a) * p.x + cos(a) * p.y); }
float bars(vec2 p) { float y = abs(p.y); return step(abs(p.x), 6.0) * step(min(abs(y - 18.0), min(abs(y - 22.0), abs(y - 26.0))), 1.0); }
void vertex() { float k = UV.x; vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; VERTEX.z += sin(k * 7.0 - TIME * 4.2 + w.x) * 0.1 * k; VERTEX.y -= 0.05 * k * k; }
void fragment() {
	vec2 p = (UV - 0.5) * vec2(72.0, 48.0); vec3 c = vec3(0.93);
	vec2 q = turn(p, -0.98279372); vec2 r = turn(p, -2.15879893);
	float cut1 = step(abs(q.x), 0.5) * step(17.0, q.y); float cut2 = step(abs(r.x), 0.5) * max(step(20.5, -r.y) * step(-r.y, 23.5), max(step(17.0, r.y) * step(r.y, 20.5), step(23.5, r.y)));
	c = mix(c, vec3(0.01), max(bars(q) * (1.0 - cut1), bars(r) * (1.0 - cut2)));
	if (length(p) < 12.0) {
		vec3 red = vec3(0.61, 0.027, 0.042); vec3 blue = vec3(0.0, 0.063, 0.352);
		c = q.x > 0.0 ? red : blue;
		if (length(q - vec2(0.0, 6.0)) < 6.0) c = blue;
		if (length(q - vec2(0.0, -6.0)) < 6.0) c = red;
	}
	if (north > 0.5) {
		float y = abs(UV.y - 0.5) * 48.0; vec3 red = vec3(0.60, 0.02, 0.035);
		c = y > 17.0 ? vec3(0.004, 0.055, 0.30) : (y > 15.3 ? vec3(0.9) : red);
		vec2 s = (UV - vec2(0.333, 0.5)) * vec2(96.0, 48.0); float l = length(s);
		if (l < 10.4) { c = vec3(0.9); float a = abs(mod(atan(s.x, -s.y) + 0.6283185, 1.2566371) - 0.6283185); if (-6.633 * l * sin(a) - 2.156 * (l * cos(a) - 9.6) > 0.0) c = red; }
	}
	ALBEDO = albedo_of(c); ROUGHNESS = 0.9;
}
"""

## let go of what is kept, once a stage of another kind is built (World.forget_textures)
static func forget() -> void: _land = []; _sea = null; _ground = null; WarTown.forget(); WarNuke.forget(); WarArt.forget()

# ---------------- the land ----------------
static func _col(hex: String) -> Color: return Color(hex)
## each cell's colour (a screen colour), and in alpha how much of a field it is
static func colours() -> PackedColorArray:
	var N := Korea.NX; var M := Korea.NZ; var L := Korea.LEVEL; var out := PackedColorArray(); out.resize(N * M); var nz := FastNoiseLite.new(); nz.seed = 21; nz.frequency = 0.09
	var sand := _col("d8c79a"); var plain := _col("8fa55a"); var wood := _col("4f7a3c"); var deep := _col("37602f"); var rock := _col("9a9384"); var grey := _col("83837f")
	for j in range(1, M - 1):
		for i in range(1, N - 1):
			var c := j * N + i; var l := L[c]
			if l == 0: continue
			var n := nz.get_noise_2d(i, j); var f := 0.0; var col: Color
			if Korea.AWAY[c] != 0: out[c] = Color(grey.lightened(n * 0.12 + l * 0.01), 0.0); continue
			var no := Korea.NORTH_OF[c] != 0; var by_sea := false
			for q: int in [c - 1, c + 1, c - N, c + N]: if L[q] == 0 and Korea.RIVER[q] == 0: by_sea = true
			if l == 1:
				col = sand if by_sea else plain.lerp(wood, clampf(n * 0.9, 0.0, 0.5)); f = 0.0 if by_sea else clampf(1.0 - n * 2.2, 0.0, 1.0)
			else: col = plain.lerp(wood, clampf((l - 1) * 0.4 + n * 0.3, 0.0, 1.0)).lerp(deep, clampf((l - 4) * 0.2 + n * 0.3, 0.0, 1.0)).lerp(rock, clampf((l - 11) * 0.3 + n * 0.5, 0.0, 1.0) if l > 9 else 0.0)
			if no: col = col.lerp(_col("8c8a52"), 0.26); f *= 0.8   # (the North a little drier and browner)
			if l > 17: col = col.lerp(_col("f2f5f7"), clampf((l - 17) * 0.3 + n * 0.8, 0.0, 0.9))   # (snow on the highest)
			out[c] = Color(col, f)
	return out

## the layers' tops and their cut edges, in pieces 32 m square. A layer's edge runs along the cells' sides and cuts across their
## corners (marching squares between the cells' middles), so that what is seen is what is stood on
static func land(G: Node3D) -> void:
	if _land.is_empty(): _land = _build_land()
	for m: ArrayMesh in _land:
		var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = ground(); mi.name = "Land"; G.add_child(mi); MoonShadow.caster(mi)

const PX: Array[float] = [-0.5, 0.5, 0.5, -0.5]; const PZ: Array[float] = [-0.5, -0.5, 0.5, 0.5]
static func _build_land() -> Array:
	var N := Korea.NX; var L := Korea.LEVEL; var cols := colours(); var out := []; const Q := 32
	var earth := [_col("a98a62"), _col("b89a70"), _col("997c5a")]; var stone := _col("6f6e6b")
	for cj in range(0, Korea.NZ, Q):
		for ci in range(0, N, Q):
			var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var u1 := PackedVector2Array(); var u2 := PackedVector2Array(); var idx := PackedInt32Array()
			for j in range(maxi(1, cj), cj + Q):
				for i in range(maxi(1, ci), ci + Q):
					var c: Array[int] = [(j - 1) * N + i - 1, (j - 1) * N + i, j * N + i, j * N + i - 1]
					var a0 := L[c[0]]; var a1 := L[c[1]]; var a2 := L[c[2]]; var a3 := L[c[3]]
					var hi := maxi(maxi(a0, a1), maxi(a2, a3))
					if hi == 0: continue
					var lo := mini(mini(a0, a1), mini(a2, a3)); var x := i + Korea.X0; var z := j + Korea.Z0
					for k in range(maxi(lo, 1), hi + 1):
						var y := k * Korea.STEP; var b := vs.size(); var mids: Array[Vector3] = []; var outs: Array[bool] = []; var some := Color.WHITE
						for e in 4:
							var on := L[c[e]] >= k; var e2 := (e + 1) & 3
							if on: some = cols[c[e]]
							if on: vs.push_back(Vector3(x + PX[e], y, z + PZ[e])); cs.push_back(Color(some, 0.0)); u2.push_back(Vector2(TOP, some.a))
							if on != (L[c[e2]] >= k):
								var m := Vector3(x + (PX[e] + PX[e2]) * 0.5, y, z + (PZ[e] + PZ[e2]) * 0.5); mids.push_back(m); outs.push_back(on)
								var mc := cols[c[e] if on else c[e2]]; vs.push_back(m); cs.push_back(Color(mc, 0.0)); u2.push_back(Vector2(TOP, mc.a))
						var n := vs.size() - b
						for q in n: ns.push_back(Vector3.UP); u1.push_back(Vector2(0.0, 0.95))
						for q in range(1, n - 1): idx.push_back(b); idx.push_back(b + q); idx.push_back(b + q + 1)
						for q in mids.size():
							if not outs[q]: continue
							var p := mids[q]; var r := mids[(q + 1) % mids.size()]; var d := r - p; var nm := Vector3(d.z, 0.0, -d.x).normalized(); var v := vs.size()
							var ec: Color = stone if Korea.AWAY[c[0]] != 0 else earth[k % 3]
							if k > 10: ec = ec.lerp(_col("8d8778"), minf(1.0, (k - 10) * 0.35))
							var low := y - Korea.STEP
							for w: Vector3 in [p, r, Vector3(r.x, low, r.z), Vector3(p.x, low, p.z)]: vs.push_back(w); ns.push_back(nm); cs.push_back(Color(ec, 0.0)); u1.push_back(Vector2(0.0, 0.95)); u2.push_back(Vector2(CUT, 0.0))
							for w: int in [0, 2, 1, 0, 3, 2]: idx.push_back(v + w)
			if vs.is_empty(): continue
			var arr := []; arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_TEX_UV] = u1; arr[Mesh.ARRAY_TEX_UV2] = u2; arr[Mesh.ARRAY_INDEX] = idx
			var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); out.push_back(mesh)
	return out

## how far each cell of water is from the land (in cells, a corner 1.4), up to 16
static func shore() -> PackedFloat32Array:
	var N := Korea.NX; var M := Korea.NZ; var d := PackedFloat32Array(); d.resize(N * M)
	for c in N * M: d[c] = 0.0 if Korea.LEVEL[c] > 0 else 99.0
	for j in range(1, M):
		for i in range(1, N - 1): var c := j * N + i; d[c] = minf(minf(d[c], minf(d[c - 1], d[c - N]) + 1.0), minf(d[c - N - 1], d[c - N + 1]) + 1.41)
	for j in range(M - 2, -1, -1):
		for i in range(N - 2, 0, -1): var c := j * N + i; d[c] = minf(minf(d[c], minf(d[c + 1], d[c + N]) + 1.0), minf(d[c + N + 1], d[c + N - 1]) + 1.41)
	return d

static func sea(G: Node3D) -> void:
	if _sea == null:
		var n := Korea.NX * Korea.NZ; var d := shore(); var by := PackedByteArray(); by.resize(n * 2)
		for c in n: by[c * 2] = clampi(int(d[c] / 16.0 * 255.0), 0, 255); by[c * 2 + 1] = 255 if Korea.RIVER[c] != 0 else 0
		var sh := Shader.new(); sh.code = SEA % Gfx.ALBEDO_GLSL
		_sea = ShaderMaterial.new(); _sea.shader = sh; _sea.set_shader_parameter("noise_tex", RaceArt.noise_tex()); _sea.set_shader_parameter("shore", ImageTexture.create_from_image(Image.create_from_data(Korea.NX, Korea.NZ, false, Image.FORMAT_RG8, by)))
	var pm := PlaneMesh.new(); pm.size = Vector2(5600, 5600); pm.subdivide_width = 7; pm.subdivide_depth = 7
	var mi := MeshInstance3D.new(); mi.mesh = pm; mi.material_override = _sea; mi.position = Vector3(0, WATER_Y, -96); mi.name = "Sea"; G.add_child(mi)

# ---------------- what stands on it ----------------
static func _put(k: ArtKit, K: Korea, name: String) -> void:
	var mi := k.node(mat(), K.G, name); MoonShadow.caster(mi)

static func _stand(K: Korea, lon: float, lat: float) -> Vector3:
	var p := Korea.at(lon, lat); var x := floorf(p.x) + 0.5; var z := floorf(p.y) + 0.5; return Vector3(x, Korea.top(x, z), z)
static func _at(k: ArtKit, P: Vector3, x := 0.0, y := 0.0, z := 0.0, r := Vector3.ZERO) -> void: k.at(P + Vector3(x, y, z), r)
static func _turned(k: ArtKit, pts: Array, n := 24) -> void:
	var a := PackedVector2Array()
	for p: Array in pts: a.push_back(Vector2(maxf(0.001, p[0]), p[1]))
	k.lathe(a, n)
static func _box(k: ArtKit, P: Vector3, w: float, h: float, d: float, x := 0.0, y := 0.0, z := 0.0) -> void:   # (y: its middle)
	k.slab(P.x + x - w * 0.5, P.y + y - h * 0.5, P.z + z - d * 0.5, P.x + x + w * 0.5, P.y + y + h * 0.5, P.z + z + d * 0.5, true)

static func landmarks(K: Korea) -> void:
	var k := ArtKit.new(); var P: Vector3
	# N서울타워
	P = _stand(K, 126.955, 37.50); K.solid(P.x - 0.9, P.z - 0.9, P.x + 0.9, P.z + 0.9, P.y + 7.0)
	k.paint(Color("c9c4b8"), 0.0, 0.8, STONE); _at(k, P, 0, -0.3); k.cyl(1.0, 0.9, 0.9, 24); k.pop()
	_at(k, P); k.paint(Color("e6e4dd"), 0.0, 0.6); _turned(k, [[0.42, 0.4], [0.32, 2.4], [0.27, 6.0], [0.3, 6.4]])
	k.paint(Color("d5dade"), 0.2, 0.4); _turned(k, [[0.3, 6.2], [0.95, 6.55], [1.0, 6.9], [0.92, 7.1], [0.98, 7.4], [0.7, 7.9], [0.3, 8.1]], 32)
	k.paint(Color("28506b"), 0.3, 0.2); _turned(k, [[1.01, 6.86], [1.01, 7.06]], 32); k.paint(Color("d43d34"), 0.1, 0.5); _turned(k, [[0.12, 8.0], [0.03, 12.0]], 10); k.paint(Color("f2f2f2")); _turned(k, [[0.14, 8.9], [0.11, 9.6]], 10); k.pop()
	k = _mark(K, k, "N서울타워", P, 1.0, 11.0)
	# 롯데월드타워
	P = _stand(K, 127.20, 37.50); K.solid(P.x - 1.3, P.z - 1.3, P.x + 1.3, P.z + 1.3, P.y + 16.0, "metal")
	_at(k, P); k.paint(Color("9fc0d6"), 0.35, 0.22); _turned(k, [[1.55, -0.6], [1.5, 1], [1.38, 5], [1.12, 10], [0.78, 14], [0.42, 16.4], [0.2, 17.2]], 32); k.paint(Color("e9f1f5"), 0.1, 0.5)
	for i in range(1, 24):
		var h := i * 0.68; var q := lerpf(1.5, 1.38, h / 5.0) if h < 5.0 else (lerpf(1.38, 1.12, (h - 5.0) / 5.0) if h < 10.0 else (lerpf(1.12, 0.78, (h - 10.0) / 4.0) if h < 14.0 else lerpf(0.78, 0.42, (h - 14.0) / 2.4)))
		_turned(k, [[q + 0.03, h - 0.03], [q + 0.03, h + 0.03]], 32)
	k.pop()
	k = _mark(K, k, "롯데월드타워", P, 1.5, 17.0)
	# 숭례문
	P = _stand(K, 126.93, 37.62); K.solid(P.x - 2.3, P.z - 1.0, P.x + 2.3, P.z + 1.0, P.y + 3.6)
	k.paint(Color("a39a88"), 0.0, 0.9, STONE); _box(k, P, 4.6, 1.5, 2.0, 0, 0.4); k.paint(Color("241c16"), 0.0, 0.9); _box(k, P, 0.9, 0.9, 2.04, 0, 0.45)
	for q: Array in [[3.6, 1.4, 1.5], [2.8, 1.0, 2.6]]:
		var w: float = q[0]; var d: float = q[1]; var y: float = q[2]
		k.paint(Color("9c2f22"), 0.0, 0.7)
		for i in 6:
			for s: float in [-1.0, 1.0]: _at(k, P, -w / 2 + i * w / 5, y - 0.35, s * d / 2); k.cyl(0.06, 0.06, 0.7, 8); k.pop()
		k.paint(Color("2e6a5a"), 0.0, 0.7); _box(k, P, w - 0.2, 0.55, d - 0.2, 0, y); _roof(k, P + Vector3(0, y + 0.32, 0), w * 0.5 + 0.45, d * 0.5 + 0.45, w * 0.36)
	k = _mark(K, k, "숭례문", P, 2.3, 3.6)
	# 첨성대
	P = _stand(K, 129.27, 35.78); K.solid(P.x - 0.9, P.z - 0.9, P.x + 0.9, P.z + 0.9, P.y + 3.4)
	k.paint(Color("b8ae9a"), 0.0, 0.92, STONE); _box(k, P, 1.9, 0.5, 1.9, 0, 0.0); _at(k, P, 0, 0.25); _turned(k, [[0.85, 0], [0.84, 0.5], [0.76, 1.2], [0.6, 1.9], [0.5, 2.5], [0.49, 2.9]]); k.pop()
	for s: float in [-0.42, 0.42]: _box(k, P, 1.1, 0.14, 0.18, 0, 3.2, s); _box(k, P, 0.18, 0.14, 1.1, s, 3.33, 0)
	k.paint(Color("2a241d")); _box(k, P, 0.3, 0.3, 0.2, 0, 1.75, 0.62)
	k = _mark(K, k, "첨성대", P, 0.9, 3.4)
	# 한빛탑
	P = _stand(K, 127.44, 36.42); K.solid(P.x - 0.9, P.z - 0.9, P.x + 0.9, P.z + 0.9, P.y + 5.0)
	_at(k, P); k.paint(Color("eef1f2"), 0.0, 0.5); _turned(k, [[1.1, 0], [0.5, 1.5], [0.26, 4], [0.2, 5.5]]); k.paint(Color("7fb2cf"), 0.3, 0.25); _turned(k, [[0.2, 4.2], [0.8, 4.5], [0.8, 4.7], [0.2, 5.0]]); k.paint(Color("c9ced2"), 0.4, 0.4); _turned(k, [[0.1, 5.4], [0.02, 7.4]], 8); k.pop()
	k = _mark(K, k, "한빛탑", P, 0.8, 7.0)
	# 돌하르방
	for q: Array in [[126.36, 33.44], [126.72, 33.46], [126.42, 33.26], [126.80, 33.36]]:
		P = _stand(K, q[0], q[1])
		if P.y < 0.1: continue
		K.solid(P.x - 0.5, P.z - 0.4, P.x + 0.5, P.z + 0.4, P.y + 2.5); _at(k, P); k.paint(Color("56534e"), 0.0, 0.95, STONE)
		k.ball(Vector3(0, 0.7, 0), Vector3(0.5, 0.95, 0.4), 14, 9); k.ball(Vector3(0, 1.75, 0), Vector3(0.42, 0.5, 0.4), 14, 9); k.paint(Color("474541"), 0.0, 0.95, STONE); _turned(k, [[0.55, 2.02], [0.5, 2.14], [0.4, 2.32], [0.28, 2.5], [0.0, 2.56]], 14)
		k.paint(Color("67635c"), 0.0, 0.95, STONE); for s: float in [-0.18, 0.18]: k.ball(Vector3(s, 1.85, 0.36), Vector3(0.11, 0.1, 0.07), 8, 6)
		k.ball(Vector3(0, 1.68, 0.4), Vector3(0.1, 0.18, 0.11), 8, 6); k.ball(Vector3(0.12, 1.08, 0.36), Vector3(0.34, 0.1, 0.12), 8, 5); k.ball(Vector3(-0.12, 0.74, 0.38), Vector3(0.34, 0.1, 0.12), 8, 5); k.pop()
		k = _mark(K, k, "돌하르방", P, 0.5, 2.5)
	# 광안대교: out in the water off Busan
	P = Vector3(roundf(Korea.px(129.32)), 0.0, roundf(Korea.pz(35.02)))
	k.paint(Color("d9dde0"), 0.1, 0.6); _box(k, P, 17.0, 0.14, 0.9, 0, 2.6)
	for s: float in [-4.0, 4.0]:
		for q: float in [-0.5, 0.5]: _box(k, P, 0.24, 5.8, 0.24, s, 2.7, q)
		_box(k, P, 0.2, 0.2, 1.0, s, 5.2, 0); K.solid(P.x + s - 0.3, P.z - 0.7, P.x + s + 0.3, P.z + 0.7, 5.6)
	k.paint(Color("c7ccd0"), 0.3, 0.5); var hang := func(x: float) -> float: return 3.0 + 2.4 * (x / 4.0) * (x / 4.0) if absf(x) < 4.0 else 5.4 - (absf(x) - 4.0) * 0.62
	for q: float in [-0.5, 0.5]:
		for i in 32:
			var x0 := -8.0 + i * 0.5; RampartArt.bar(k, P + Vector3(x0, hang.call(x0), q), P + Vector3(x0 + 0.5, hang.call(x0 + 0.5), q), 0.07)
			if i % 2: RampartArt.bar(k, P + Vector3(x0, 2.6, q), P + Vector3(x0, hang.call(x0), q), 0.03, Vector3.RIGHT)
	k = _mark(K, k, "광안대교", P, 8.0, 5.6)
	# 류경호텔: three wings that lean together, a cone on top
	P = _stand(K, 125.60, 39.14); K.solid(P.x - 2.2, P.z - 2.2, P.x + 2.2, P.z + 2.2, 0.0)
	for w in 3:
		var a := TAU * w / 3.0 - PI * 0.5; var d := Vector3(cos(a), 0, sin(a)); var o := Vector3(-d.z, 0, d.x); var rings := []
		for q: Array in [[0.0, 2.5, 0.55], [5.0, 1.5, 0.5], [9.5, 0.62, 0.42], [11.4, 0.3, 0.3]]:
			var y: float = q[0] - 0.3; var c := P + Vector3(0, y, 0); rings.push_back(PackedVector3Array([c - d * 0.1 - o * float(q[2]), c + d * float(q[1]) - o * float(q[2]) * 0.6, c + d * float(q[1]) + o * float(q[2]) * 0.6, c - d * 0.1 + o * float(q[2])]))
		k.paint(Color("8fa9b8"), 0.3, 0.25, WALL); k.grid(rings, true, false)
	k.paint(Color("c5d2da"), 0.3, 0.3); _at(k, P); _turned(k, [[0.62, 10.6], [0.5, 11.6], [0.12, 13.2], [0.02, 13.8]]); k.pop(); k = _mark(K, k, "류경호텔", P, 2.2, 13.5)
	# 주체사상탑
	P = _stand(K, 125.90, 39.02); K.solid(P.x - 0.9, P.z - 0.9, P.x + 0.9, P.z + 0.9, 0.0)
	k.paint(Color("d8d2c4"), 0.0, 0.8, STONE); _box(k, P, 1.9, 0.6, 1.9, 0, 0.1); _box(k, P, 1.2, 0.5, 1.2, 0, 0.6); _at(k, P); _turned(k, [[0.55, 0.8], [0.42, 6.6], [0.5, 6.8], [0.5, 7.0], [0.2, 7.1]], 4)
	k.paint(Color("d8402c"), 0.1, 0.4, PLAIN, 0, 0.6); _turned(k, [[0.2, 7.0], [0.42, 7.5], [0.3, 8.1], [0.05, 8.9]], 14); k.pop(); k = _mark(K, k, "주체사상탑", P, 0.8, 8.8)
	# 평양 개선문
	P = _stand(K, 125.62, 38.97); K.solid(P.x - 1.6, P.z - 0.8, P.x + 1.6, P.z + 0.8, 0.0); k.paint(Color("d9d5ca"), 0.0, 0.85, STONE)
	for x: float in [-1.05, 1.05]: _box(k, P, 0.9, 2.4, 1.1, x, 0.9)
	_box(k, P, 3.0, 0.9, 1.1, 0, 2.5); _box(k, P, 2.5, 0.35, 0.95, 0, 3.1); _box(k, P, 2.0, 0.3, 0.8, 0, 3.4); k = _mark(K, k, "개선문", P, 1.5, 3.5)
	# 능라도 경기장: sixteen petals
	P = _stand(K, 125.86, 39.15); K.solid(P.x - 2.4, P.z - 2.4, P.x + 2.4, P.z + 2.4, 0.0); k.paint(Color("4f8a45"), 0.0, 0.9); _at(k, P); k.cyl(1.0, 1.0, 0.1, 24); k.pop()
	for i in 16:
		var a0 := TAU * i / 16.0; var rings := []
		for q: Array in [[1.0, 0.15], [1.7, 1.0], [2.3, 1.25], [2.5, 0.7], [2.55, -0.2]]:
			var row := PackedVector3Array()
			for m in 5: var a := a0 + TAU / 16.0 * m / 4.0; row.push_back(P + Vector3(cos(a) * float(q[0]), float(q[1]) + 0.22 * sin(PI * m / 4.0) * (1.0 if float(q[1]) > 0.5 else 0.2), sin(a) * float(q[0])))
			rings.push_back(row)
		k.paint(Color("e6e4de") if i % 2 else Color("cfd6da"), 0.0, 0.5); k.grid(rings, false, true, [], PackedFloat32Array(), false, Vector3.UP)
	k = _mark(K, k, "경기장", P, 2.3, 1.4)
	# 영변: a reactor's dome and its cooling tower
	P = _stand(K, 125.72, 39.84); K.solid(P.x - 2.0, P.z - 1.6, P.x + 2.0, P.z + 1.6, 0.0); k.paint(Color("d6d8d4"), 0.0, 0.7)
	_at(k, P, -0.9); _turned(k, [[1.0, -0.3], [0.72, 1.4], [0.62, 2.4], [0.72, 3.1], [0.66, 3.1], [0.56, 2.4]]); k.pop(); _at(k, P, 1.1); _turned(k, [[0.75, -0.3], [0.75, 1.0], [0.65, 1.4], [0.4, 1.7], [0.0, 1.8]]); k.pop()
	k = _mark(K, k, "영변 원자로", P, 1.8, 3.1)
	# 천지, the lake on Paektu, in a ring of crags
	P = Vector3(Korea.px(128.06), 0, Korea.pz(42.0)); P.y = Korea.top(P.x, P.z); K.solid(P.x - 3.0, P.z - 3.0, P.x + 3.0, P.z + 3.0, 0.0)
	k.paint(Color("2f78b8"), 0.1, 0.12); _at(k, P); k.cyl(2.2, 2.2, 0.12, 28); k.pop()
	for i in 22:
		var a := TAU * i / 22.0; var h := 0.7 + 0.5 * absf(sin(i * 2.3)); k.paint(Color("8d867b").lerp(Color("f4f6f8"), 0.25 + 0.6 * absf(sin(i * 1.7))), 0.0, 0.95, STONE); _at(k, P + Vector3(cos(a) * 2.45, -0.3, sin(a) * 2.45), 0, 0, 0, Vector3(0.2 * sin(i), a, 0.2 * cos(i * 3.0))); k.cyl(0.62, 0.08, h + 0.3, 6, false, false); k.pop()
	_put(k, K, "Chonji"); k = ArtKit.new()
	# the flags: on Hallasan, on Dokdo, in the middle of Seoul; in Pyongyang, on Paektu
	for q: Array in [[126.533, 33.362, 4.0, 1.8, 0], [131.82, 37.25, 4.0, 1.8, 0], [127.06, 37.67, 6.5, 2.7, 0], [125.78, 39.10, 6.5, 2.7, 1], [128.16, 41.88, 4.0, 1.8, 1]]:
		P = _stand(K, q[0], q[1]); var h: float = q[2]; var w: float = q[3]
		k.paint(Color("dfe3e6"), 0.5, 0.35); _at(k, P); k.cyl(0.05, 0.035, h, 10); k.paint(Color("e0b040"), 0.7, 0.3); k.ball(Vector3(0, h, 0), Vector3.ONE * 0.08, 8, 6); k.pop()
		K.solid(P.x - 0.15, P.z - 0.15, P.x + 0.15, P.z + 0.15, P.y + h, "metal", 0.8); _raise(K, P + Vector3(w * 0.5 + 0.04, h - w / 3.0 - 0.1, 0), w, int(q[4]) == 1)
	_put(k, K, "Poles")

## a landmark done: a mesh of its own, so that it can come down (WarTown.hit): how far it reaches, how high; a new kit for the next
static func _mark(K: Korea, k: ArtKit, name: String, P: Vector3, r: float, h: float) -> ArtKit:
	if k.is_empty(): return k
	var mi := k.node(mat(), K.G, "Mark"); MoonShadow.caster(mi); K.marks.push_back({"name": name, "node": mi, "at": P, "r": r, "h": h}); return ArtKit.new()

static func _raise(K: Korea, at: Vector3, w: float, north := false) -> void:
	if _flag == null:
		var sh := Shader.new(); sh.code = FLAG % Gfx.ALBEDO_GLSL; _flag = ShaderMaterial.new(); _flag.shader = sh; _flag2 = ShaderMaterial.new(); _flag2.shader = sh; _flag2.set_shader_parameter("north", 1.0)
	var qm := PlaneMesh.new(); qm.orientation = PlaneMesh.FACE_Z; qm.subdivide_width = 20
	var mi := MeshInstance3D.new(); mi.mesh = qm; mi.position = at; mi.name = "Flag"; K.G.add_child(mi); K.flags.push_back({"node": mi, "at": Vector2(at.x, at.z), "w": w, "was": north, "y": at.y}); hoist(K.flags[-1], north)
## the South's flag, for what is not on the map (the palace's poles)
static func south_flag() -> ShaderMaterial:
	if _flag == null: var sh := Shader.new(); sh.code = FLAG % Gfx.ALBEDO_GLSL; _flag = ShaderMaterial.new(); _flag.shader = sh; _flag2 = ShaderMaterial.new(); _flag2.shader = sh; _flag2.set_shader_parameter("north", 1.0)
	return _flag
## a flag on a pole of its own, for a town that changes hands (WarWin): the pole's foot at P, h high
static func pole(K: Korea, into: Node3D, P: Vector3, h: float, w: float) -> Dictionary:
	var k := ArtKit.new(); k.paint(Color("dfe3e6"), 0.5, 0.35); _at(k, P); k.cyl(0.04, 0.03, h, 8); k.paint(Color("e0b040"), 0.7, 0.3); k.ball(Vector3(0, h, 0), Vector3.ONE * 0.07, 8, 6); k.pop()
	var post := k.node(mat(), into, "Pole"); MoonShadow.caster(post); var n := K.flags.size(); _raise(K, P + Vector3(w * 0.5 + 0.04, h - w / 3.0 - 0.1, 0), w)
	var f: Dictionary = K.flags[n]; K.flags.remove_at(n); (f.node as Node).reparent(into); f.post = post; return f
## the parade's way in Pyongyang, paved
static func avenue(K: Korea) -> void:
	var k := ArtKit.new(); var l := Korea.parade(); var n := l.size(); var rows := [PackedVector3Array(), PackedVector3Array()]; var y := Korea.STEP + 0.03
	for i in range(0, n + 1, 3):
		var p := l[i % n]; var d := (l[(i + 3) % n] - l[(i + n - 3) % n]).normalized(); var s := Vector2(-d.y, d.x) * 0.95
		rows[0].push_back(Vector3(p.x + s.x, y, p.y + s.y)); rows[1].push_back(Vector3(p.x - s.x, y, p.y - s.y))
	k.paint(Color("8f8d88"), 0.0, 0.95, STONE); k.sheet(rows, Vector3.UP); _put(k, K, "Avenue")
## whose flag it is that flies there
static func hoist(f: Dictionary, north: bool) -> void:
	var mi: MeshInstance3D = f.node; (mi.mesh as PlaneMesh).size = Vector2(f.w, float(f.w) * (0.5 if north else 2.0 / 3.0)); mi.material_override = _flag2 if north else _flag; f.north = north

## a hipped roof of dark tiles, its corners turned up: half as wide and deep as it is at the eaves, its ridge half as long as r
static func _roof(k: ArtKit, P: Vector3, w: float, d: float, r: float) -> void:
	k.paint(Color("3f474b"), 0.0, 0.85, ROOF); var rings := []; const M := 8
	for q in 5:
		var t := q / 4.0; var ring := PackedVector3Array(); var ww := lerpf(w, r, t); var dd := lerpf(d, 0.03, t); var y := 0.62 * (0.55 * t + 0.45 * t * t)
		for s in 4:
			for m in M:
				var f := m / float(M) * 2.0 - 1.0; var x: float = [f, 1.0, -f, -1.0][s]; var z: float = [-1.0, f, 1.0, -f][s]
				ring.push_back(P + Vector3(x * ww, y + 0.2 * pow(absf(x * z), 6.0) * (1.0 - t), z * dd))
		rings.push_back(ring)
	k.grid(rings, true, true); k.paint(Color("24292c"), 0.0, 0.8); _box(k, P, r * 2.0 + 0.2, 0.1, 0.12, 0, 0.64)
	k.paint(Color("6b2f24"), 0.0, 0.8); _box(k, P, w * 1.86, 0.05, d * 1.8, 0, 0.0)

## the fence on the land, and buoys on the water: along the line, and round the edge of the world
static func fence(K: Korea) -> void:
	var k := ArtKit.new(); var buoys := []; var l := Korea.border_line(); var left := 0.0; var last := Vector3.INF; var i := 0; var xf := []
	k.paint(Color("6d7466"), 0.3, 0.6); k.slab(-0.05, -0.3, -0.05, 0.05, Korea.FENCE_H, 0.05); k.paint(Color("9aa19a"), 0.5, 0.5)
	for h: float in [0.25, 0.5, 0.75, 1.0]: k.slab(0.0, h - 0.015, -0.015, 1.0, h + 0.015, 0.015, true)
	for s in range(1, l.size()):
		var a := l[s - 1]; var b := l[s]; var len := a.distance_to(b); var t := left
		while t < len:
			var p := a.lerp(b, t / len); t += 1.6; i += 1
			if absf(p.x) > 160.0: last = Vector3.INF; continue
			var P := Vector3(p.x, Korea.top(p.x, p.y), p.y)
			if P.y < 0.1:
				last = Vector3.INF
				if i % 3 == 0: buoys.push_back(Transform3D(Basis.IDENTITY, P))
				continue
			if last != Vector3.INF:
				var d := P - last; xf.push_back(Transform3D(Basis(d, Vector3.UP, Vector3(-d.z, 0, d.x).normalized()), last)); K.fence_at.push_back(Vector2(last.x + P.x, last.z + P.z) * 0.5)
			last = P
		left = t - len
	K.fence = Gfx.multimesh(k.mesh(), xf); K.fence.material_override = mat(); K.fence.name = "Fence"; K.G.add_child(K.fence); MoonShadow.caster(K.fence)
	var bk := ArtKit.new(); bk.paint(Color("ff6a1e"), 0.0, 0.5); bk.ball(Vector3(0, 0.22, 0), Vector3(0.32, 0.3, 0.32), 10, 7); bk.paint(Color("e8e8e8"), 0.2, 0.5); bk.cyl(0.04, 0.03, 1.1, 6)
	var mm := Gfx.multimesh(bk.mesh(), buoys); mm.material_override = mat(); mm.name = "Buoys"; K.G.add_child(mm)

const TREES := 2600
static func woods(K: Korea) -> void:
	var pk := ArtKit.new(); pk.paint(Color("6a4d34"), 0.0, 0.9); pk.cyl(0.08, 0.06, 0.45, 5)
	for q: Array in [[0.3, 0.5, 0.8], [0.62, 0.38, 0.66], [0.98, 0.24, 0.56]]: pk.paint(Color("ffffff"), 0.0, 0.95, LEAF); pk.at(Vector3(0, q[0], 0)); pk.cyl(q[1], 0.01, q[2], 7); pk.pop()
	var nz := FastNoiseLite.new(); nz.seed = 5; nz.frequency = 0.08; var xf := []; var cols := []; var leaf := ["3f7038", "4d7c3a", "356338", "5d8440", "447344"]
	for t in TREES * 9:
		if xf.size() >= TREES: break
		var x := K.R.rng(-150, 85); var z := K.R.rng(-290, 128); var l := Korea.level(x, z)
		if l < 2 or l > 14 or nz.get_noise_2d(x, z) < -0.05 or Korea.flat(x, z, 0.3) == 0 or not K.clear_of(x, z, 0.0): continue
		var s := K.R.rng(0.6, 1.15); xf.push_back(Transform3D(Basis(Vector3.UP, K.R.rng(0, TAU)).scaled(Vector3(s, s, s)), Vector3(x, l * Korea.STEP - 0.03, z))); cols.push_back(Color(leaf[t % 5]))
	var mm := Gfx.multimesh(pk.mesh(), xf, cols); mm.material_override = mat(); mm.name = "Woods"; K.G.add_child(mm); MoonShadow.caster(mm)

# ---------------- names ----------------
static func names(K: Korea) -> void:
	var f: Font = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Bold.ttf")
	for q: Array in Korea.towns():
		var c := Korea.at(q[1], q[2]); _name(K, f, q[0], Vector3(c.x, Korea.top(c.x, c.y) + maxf(3.4, float(q[4]) + 1.6), c.y), 1.5 if int(q[3]) > 4 else 1.05, Color("ffffff"))
	for q: Array in Korea.PEAKS: var c := Korea.at(q[1], q[2]); _name(K, f, q[0], Vector3(c.x, Korea.top(c.x, c.y) + (5.2 if q[0].begins_with("한라") else 3.0), c.y), 0.9, Color("ffe2a0"))
static func _name(K: Korea, f: Font, text: String, at: Vector3, tall: float, col: Color) -> void:
	var l := Label3D.new(); l.font = f; l.text = text; l.font_size = 72; l.pixel_size = tall / 72.0; l.outline_size = 18; l.modulate = col; l.outline_modulate = Color("0d1c2c"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.position = at; l.name = "Name"; l.set_meta("tall", tall); l.set_meta("great", tall >= 1.5); K.G.add_child(l); K.name_tags.push_back(l)

# ---------------- the map's picture ----------------
## the land from above, a dot a cell, lit from the north-west: under the tactical map
static func picture() -> ImageTexture:
	if _map != null: return _map
	Korea.survey(); var N := Korea.NX; var L := Korea.LEVEL; var cols := colours(); var d := shore(); var im := Image.create(N, Korea.NZ, false, Image.FORMAT_RGB8); var deep := Color("16283c"); var shoal := Color("2c5470")
	for j in Korea.NZ:
		for i in N:
			var c := j * N + i
			if L[c] == 0: im.set_pixel(i, j, (Color("3a6a8a") if Korea.RIVER[c] != 0 else shoal.lerp(deep, clampf(d[c] / 9.0, 0.0, 1.0)))); continue
			var s := 0.0
			if i > 0 and j > 0 and i < N - 1 and j < Korea.NZ - 1: s = float(L[c + 1] + L[c + N] - L[c - 1] - L[c - N]) * 0.07
			var q := Color(cols[c], 1.0).darkened(0.42); im.set_pixel(i, j, q.lightened(s) if s > 0.0 else q.darkened(-s))
	_map = ImageTexture.create_from_image(im); return _map
