class_name LivingFx
extends RefCounted
## Stage 5-3's living room's light and life (1.90.0, the owner's guide §4.2 to §4.7): the fire's light, its flames, its coals'
## glow and its sparks; the television's cartoon (a paper boat rocking to the waltz) and its light; the arc lamp's pool on the
## armchair; the dusk outside the west windows, drawn on a card past the wall as a sky is drawn (by the way you look, so it
## never slides as you walk: the guide's card picture would), its light through the panes and the dust in it; the fairy
## lights' 180 bulbs breathing with the waltz's bars, the lamps', the chandelier's and the candles' halos, the candles'
## flames; the radiator's heat rising off it. Two lights besides the sun and the fill (the fire's, the arc lamp's), none casting
## shadows (the compatibility renderer draws each light per object again: the TV's is in the room's own materials, RoomArt.TV_F,
## the guide's 10.3 sixth step). Its sounds go through sfx (Snd.toy: a take of its own each
## time, its pitch a hair off, quieter with distance)

## (the guide's energies 1.6, 0.6 and 1.2 at attenuation 1.6 lit almost nothing: Godot's lights fall off as d^-attenuation, so
## at the firebox's back wall, 4.4 away, 1.6 was 0.15; these are as strong as the guide's pictures, its fire and pools, 1.90.0)
const FIRE_LIGHT := {"at": Vector3(63.6, 4.5, 0.0), "color": "ffa552", "energy": 4.0, "range": 38.0, "atten": 1.0}
const TV_LIGHT := {"at": Vector3(0.0, 21.0, -68.5), "dir": Vector3(0.0, -0.35, 1.0), "color": "9cc4ff", "energy": 4.0, "range": 46.0, "angle": 62.0}
const ARC_LIGHT := {"at": Vector3(-50.0, 27.4, 40.0), "dir": Vector3(0.0, -1.0, 0.0), "color": "ffd59a", "energy": 10.0, "range": 34.0, "angle": 48.0}
const BULB_C := Color("ffe2a8")      # the fairy lights' warm white
const SUNSET := 300.0                # (ToyLiving.SEVEN_AT) the sun sinks over this; at seven it goes behind the roofs
const SKY_X := -100.0                # the card the dusk is drawn on, past the west wall (seen only through the windows)
const SHAFT_L := 70.0                # the light's shafts from each pane, this long
const SHAFT_K := 0.08                # their strength (the glare test's cap: 0.1)
const MOTES := 80                    # the dust in them (160 in the guide's 4.4: halved, its 10.3 first step)
const SPARKS := 40                   # the fire's sparks at most

static var _r := RandomNumberGenerator.new()   # (the sounds' pitch: nothing drawn from the game's own random numbers)

var G: Node3D
var room                             # (ToyLiving)
var fire_l: OmniLight3D
var _tv_set := Color(-1.0, -1.0, -1.0)   # (the TV's light as last put into the room's materials: RoomArt.TV_F)
var arc_l: SpotLight3D
var sky: ShaderMaterial
var tvm: ShaderMaterial
var snow := 0.0                      # the TV's snow: seconds left (a matryoshka doll climbing out: the record skips)
var _snow_on := false
var shaft: ShaderMaterial
var flame: ShaderMaterial
var bulb: ShaderMaterial
var bulb_halo: ShaderMaterial
var halo: ShaderMaterial
var candle: ShaderMaterial
var dust: ShaderMaterial
var heat: ShaderMaterial
var bulbs_n := 0                     # (how many bulbs it lit: the strings' and the garland's)
var sparks: MultiMesh
var _sp_pos := PackedVector3Array()
var _sp_vel := PackedVector3Array()
var _sp_age := PackedFloat32Array()
var _sp_life := PackedFloat32Array()
var t := 0.0
var dusk := 0.0                      # 0 at the start, 1 at seven: the sun sinking, the sky darkening, the street's windows lighting
var seven := 0.0                     # 0 until the clock strikes seven, then up to 1 over 8 s: the sun behind the roofs
var struck := false
var pulse := 1.0                     # the fairy lights now: 1.0 on a bar's first beat, down to 0.7 by its third (0.85: 번쩍임 줄이기)
var flash_less := false
var calm := false
var tv_col := Color("9cc4ff")
var _bar := -1
var _chime_t := 0.0
var _sun_e := 0.0
var _ember: StandardMaterial3D
var _fx_r := RandomNumberGenerator.new()

func build(group: Node3D, toy) -> void:
	G = group; room = toy; _fx_r.seed = 2042; _r.seed = 2043; t = 0.0; seven = 0.0; struck = false; _bar = -1
	cur = self; _tels.clear(); _tel_pool.clear(); _tel_id = 0   # (the warnings: telegraph() reaches this room's)
	flash_less = bool(Store.settings.get("flashLess", false)); calm = bool(Store.settings.get("motionLess", false))
	var S: Dictionary = World.STAGE_STYLE[20]
	var w: World = toy.world
	if w != null and w.moon != null: _sun_e = w.moon.light_energy
	var o: Array = S.sunOff; var way := -Vector3(o[0], o[1], o[2]).normalized()   # (the sun's light, going into the room)
	_lights(); _sky(-way); _shafts(way); _fire(); _tv(); _bulbs(toy.art.bulbs); _halos(toy.art); _heat()
	_ember = RoomArt.mat("ember") as StandardMaterial3D

# ---------------- the lights: the fire's and the arc lamp's (the TV's is in the room's shaders, RoomArt.TV_F) ----------------
func _lights() -> void:
	fire_l = OmniLight3D.new(); fire_l.position = FIRE_LIGHT.at; fire_l.light_color = Color(FIRE_LIGHT.color); fire_l.omni_range = FIRE_LIGHT.range
	fire_l.omni_attenuation = FIRE_LIGHT.atten; fire_l.light_energy = float(FIRE_LIGHT.energy); fire_l.shadow_enabled = false; G.add_child(fire_l)
	arc_l = _spot(ARC_LIGHT); _tv_set = Color(-1.0, -1.0, -1.0); _tv_glow()   # (the TV's light is in the room's shaders: RoomArt.TV_F)
## the TV's light (TV_LIGHT: where it is, how far and wide it reaches, how strong) in the room's materials (RoomArt.tv_mats),
## its colour tv_col: put in again only when it has moved
func _tv_glow() -> void:
	if absf(tv_col.r - _tv_set.r) + absf(tv_col.g - _tv_set.g) + absf(tv_col.b - _tv_set.b) < 0.004: return
	_tv_set = tv_col; var c := tv_col.srgb_to_linear() * (float(TV_LIGHT.energy) * PI)   # (π: Compat's lights carry it; the spot it was gave 2.4 to 3.8 times the light without it)
	for m: ShaderMaterial in RoomArt.tv_mats: m.set_shader_parameter("tv_col", Vector3(c.r, c.g, c.b))
func _spot(d: Dictionary) -> SpotLight3D:
	var l := SpotLight3D.new(); var at: Vector3 = d.at; var dir: Vector3 = (d.dir as Vector3).normalized()
	l.light_color = Color(d.color); l.light_energy = float(d.energy); l.spot_range = d.range; l.spot_angle = d.angle; l.shadow_enabled = false
	l.transform = Transform3D(Basis.looking_at(dir, Vector3.FORWARD if absf(dir.y) > 0.9 else Vector3.UP), at); G.add_child(l)
	return l
## the fire's breath: three sines and a slow step of noise, never under 0.78 (the light, the flames and the coals together)
static func fire_flicker(s: float) -> float:
	return clampf(0.9 + 0.05 * sin(s * 7.3) + 0.035 * sin(s * 13.1 + 1.7) + 0.02 * sin(s * 23.9 + 0.4)
		+ 0.04 * (fposmod(sin(floorf(s * 3.0) * 12.9898) * 43758.5453, 1.0) - 0.5), 0.78, 1.0)

# ---------------- the dusk past the west windows ----------------
const SKY := """shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
uniform vec3 zenith : source_color = vec3(0.36, 0.33, 0.45);
uniform vec3 horizon : source_color = vec3(1.0, 0.62, 0.36);
uniform vec3 sun_c : source_color = vec3(1.0, 0.78, 0.5);
uniform vec3 sun_to = vec3(-0.947, 0.219, 0.237);
uniform float sink = 0.0;
uniform vec3 roof_c : source_color = vec3(0.16, 0.13, 0.2);
uniform vec3 lamp_c : source_color = vec3(1.0, 0.72, 0.36);
uniform float lamps = 0.28;
uniform float drift = 1.0;
uniform float dim = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float s = 0.0; float a = 0.5;
	for (int k = 0; k < 5; k++) { s += a * n2(p); p *= 2.03; a *= 0.5; }
	return s;
}
void fragment() {
	vec3 d = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
	float el = asin(clamp(d.y, -1.0, 1.0));
	float az = atan(d.z, -d.x);
	float s_el = asin(clamp(sun_to.y, -1.0, 1.0)) - sink; float s_az = atan(sun_to.z, -sun_to.x);
	vec3 sd = vec3(-cos(s_el) * cos(s_az), sin(s_el), cos(s_el) * sin(s_az));
	float ang = acos(clamp(dot(d, sd), -1.0, 1.0));
	vec3 c = mix(horizon, zenith * (1.0 - 0.08 * dim), smoothstep(-0.02, 0.7, el));
	c += sun_c * 0.22 * exp(-abs(az - s_az) * 1.6) * (1.0 - smoothstep(0.0, 0.5, el));
	float cl = smoothstep(0.5, 0.8, fbm(vec2(az * 2.4 + TIME * 0.004 * drift, el * 6.5 + 1.3)));
	float cl2 = smoothstep(0.55, 0.85, fbm(vec2(az * 1.3 - TIME * 0.002 * drift + 7.1, el * 3.2)));
	vec3 lit = mix(vec3(0.55, 0.42, 0.52), vec3(1.0, 0.7, 0.48), smoothstep(0.9, 0.1, ang));
	c = mix(c, lit, cl * smoothstep(0.04, 0.16, el) * smoothstep(0.8, 0.35, el) * 0.8);
	c = mix(c, lit * 0.8, cl2 * smoothstep(0.12, 0.3, el) * 0.5);
	float glow = exp(-ang * 12.0) * 0.9 + exp(-ang * 3.5) * 0.22;
	float disc = smoothstep(0.016, 0.011, ang);
	c += sun_c * (glow + disc * 1.2) * (1.0 - cl * 0.6);
	float col = floor(az * 9.0);
	float roof = 0.03 + 0.035 * step(0.5, h(vec2(col, 3.0))) + 0.02 * h(vec2(floor(az * 26.0), 7.0));
	float chim = step(0.7, h(vec2(col, 5.0))) * step(abs(fract(az * 9.0) - 0.3), 0.04) * step(el, roof + 0.025);
	float aerial = step(0.66, h(vec2(col, 9.0))) * step(abs(fract(az * 9.0) - 0.6), 0.006) * step(el, roof + 0.05);
	c = mix(c, roof_c, max(step(el, roof), max(chim, aerial)));
	vec2 g = vec2(az * 70.0, el * 90.0); vec2 cell = floor(g); vec2 f = fract(g);
	float pane = step(0.25, f.x) * step(f.x, 0.75) * step(0.25, f.y) * step(f.y, 0.8) * step(el, roof - 0.012) * step(-0.12, el);
	c += lamp_c * pane * step(1.0 - lamps, h(cell)) * 0.75;
	c = mix(c, vec3(0.08, 0.07, 0.1), smoothstep(-0.03, -0.09, el));
	ALBEDO = c;
}
"""
func _sky(to_sun: Vector3) -> void:
	sky = _shader(SKY); sky.set_shader_parameter("sun_to", to_sun); sky.set_shader_parameter("drift", 0.0 if calm else 1.0)
	var q := QuadMesh.new(); q.size = Vector2(500.0, 320.0)
	var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = sky; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(SKY_X, 60.0, 0.0)); G.add_child(mi)

# ---------------- the sun's shafts through the panes, and the dust in them ----------------
const SHAFT := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.72, 0.42);
uniform float strength = 0.08;
uniform float sway = 0.0;
void fragment() {
	float edge = smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x);
	float fade = (1.0 - UV.y) * (1.0 - UV.y);
	float motes = 0.85 + 0.15 * sin(UV.x * 40.0 + TIME * 0.7 + UV.y * 9.0 + sway * 6.0);
	float near = smoothstep(1.0, 7.0, length(VERTEX));
	ALBEDO = tint * min(strength, 0.1) * edge * fade * motes * near;
}
"""
const DUST := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 way = vec3(0.947, -0.219, -0.237);
uniform float gx = -70.95;
uniform vec4 pane_a = vec4(-41.2, -18.8, 15.3, 35.2);
uniform vec4 pane_b = vec4(6.8, 29.2, 15.3, 35.2);
uniform float drift = 1.0;
uniform vec3 tint : source_color = vec3(1.0, 0.82, 0.58);
float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
float inside(vec4 r, vec3 g) { return step(r.x, g.z) * step(g.z, r.y) * step(r.z, g.y) * step(g.y, r.w); }
void vertex() {
	float id = float(INSTANCE_ID); float s = TIME * drift;
	vec3 wp = MODEL_MATRIX[3].xyz + vec3(sin(s * 0.11 + id * 1.7) * 0.9, sin(s * 0.07 + id * 2.3) * 0.6 + 0.25 * sin(s * 0.23 + id), cos(s * 0.09 + id * 1.1) * 0.9);
	float back = (wp.x - gx) / way.x;
	vec3 g = wp - way * back;
	float vis = max(inside(pane_a, g), inside(pane_b, g)) * smoothstep(0.0, 4.0, back) * (1.0 - smoothstep(50.0, 70.0, back));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(wp, 1.0));
	VERTEX *= 0.07 * (0.6 + 0.8 * h1(id)) * vis;
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float near = smoothstep(26.0, 6.0, length(VERTEX)) * smoothstep(0.3, 1.2, length(VERTEX));
	ALBEDO = tint * smoothstep(1.0, 0.0, r) * 0.5 * near;
}
"""
## each window's six panes (between its glazing bars), as LivingArt._lwindows draws them: [z from, z to, y from, y to]
static func panes(A: Array) -> Array:
	var y0 := LivingArt.DADO_Y; var y1 := ToyLiving.GLASS_TOP; var z0: float = A[1]; var z1: float = A[3]; var zm := (z0 + z1) * 0.5; var h3 := (y1 - y0) / 3.0
	var out := []
	for c: Array in [[z0 + 0.8, zm - 0.22], [zm + 0.22, z1 - 0.8]]:
		for r: Array in [[y0 + 0.9, y0 + h3 - 0.2], [y0 + h3 + 0.2, y0 + 2.0 * h3 - 0.2], [y0 + 2.0 * h3 + 0.2, y1 - 0.8]]:
			out.push_back([c[0], c[1], r[0], r[1]])
	return out
const GLASS_X := -70.95                # (LivingArt._lwindows: the glass, X - D + 0.45)
func _shafts(way: Vector3) -> void:
	shaft = _shader(SHAFT); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var L := way * SHAFT_L
	for A: Array in [ToyLiving.WINDOW_A, ToyLiving.WINDOW_B]:   # (one prism a window round all its six panes: the guide's 10.3 fifth step; a prism a pane was 48 faces)
		var ps := panes(A); var p: Array = [ps[0][0], ps[ps.size() - 1][1], ps[0][2], ps[ps.size() - 1][3]]
		var a := Vector3(GLASS_X, p[2], p[0]); var b := Vector3(GLASS_X, p[2], p[1]); var c := Vector3(GLASS_X, p[3], p[1]); var d := Vector3(GLASS_X, p[3], p[0])
		for e: Array in [[a, b], [b, c], [c, d], [d, a]]: _shaft_face(st, e[0], e[1], L)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = shaft; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)
	# the dust: each speck somewhere in a shaft (it floats about; out of the light it is not drawn)
	dust = _shader(DUST); dust.set_shader_parameter("way", way); dust.set_shader_parameter("gx", GLASS_X); dust.set_shader_parameter("drift", 0.0 if calm else 1.0)
	var pa := panes(ToyLiving.WINDOW_A); var pb := panes(ToyLiving.WINDOW_B)
	dust.set_shader_parameter("pane_a", Vector4(float(ToyLiving.WINDOW_A[1]) + 0.8, float(ToyLiving.WINDOW_A[3]) - 0.8, float(pa[0][2]), float(pa[2][3])))
	dust.set_shader_parameter("pane_b", Vector4(float(ToyLiving.WINDOW_B[1]) + 0.8, float(ToyLiving.WINDOW_B[3]) - 0.8, float(pb[0][2]), float(pb[2][3])))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2.ONE; mm.mesh = q; mm.instance_count = MOTES
	var all := pa + pb
	for i in MOTES:
		var p: Array = all[_fx_r.randi() % all.size()]
		var g := Vector3(GLASS_X, _fx_r.randf_range(p[2], p[3]), _fx_r.randf_range(p[0], p[1]))
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, g + way * _fx_r.randf_range(5.0, 48.0)))
	var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm; mmi.material_override = dust; mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mm.custom_aabb = AABB(Vector3(-72.0, -2.0, -70.0), Vector3(70.0, 42.0, 110.0)); G.add_child(mmi)
func _shaft_face(st: SurfaceTool, a: Vector3, b: Vector3, L: Vector3) -> void:
	var c := b + L; var d := a + L
	for v: Array in [[a, Vector2(0, 0)], [b, Vector2(1, 0)], [c, Vector2(1, 1)], [a, Vector2(0, 0)], [c, Vector2(1, 1)], [d, Vector2(0, 1)]]:
		st.set_uv(v[1]); st.add_vertex(v[0])

# ---------------- the fire: its flames, its sparks ----------------
const FLAME := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float k = 1.0;
uniform float drift = 1.0;
varying float seed;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	seed = COLOR.r * 10.0;
	float up = 1.0 - UV.y;
	VERTEX.x += sin(TIME * 3.1 * drift + seed) * 0.12 * up * up;
	VERTEX.z += cos(TIME * 2.3 * drift + seed * 1.7) * 0.12 * up * up;
}
void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y); float t = TIME * drift;
	float n = 0.6 * n2(vec2(uv.x * 3.0 + seed, uv.y * 2.5 - t * 1.9)) + 0.4 * n2(vec2(uv.x * 7.0 - seed, uv.y * 6.0 - t * 3.3));
	float hw = 0.47 * pow(1.0 - uv.y, 0.7);                       // (its half width: wide at its foot, to a point at its top)
	float dx = abs(uv.x - 0.5 + (n - 0.5) * 0.24 * uv.y);         // (its edges lick sideways, more so up it)
	float body = smoothstep(hw, hw * 0.2, dx);
	float top = 1.0 - smoothstep(0.3, 1.0, uv.y + (n - 0.5) * 0.4); // (its tip torn and flickering)
	float f = clamp(body * top * (0.75 + 0.6 * n) * k, 0.0, 1.0);
	vec3 col = mix(vec3(0.72, 0.15, 0.02), vec3(1.0, 0.6, 0.16), smoothstep(0.12, 0.55, f));
	col = mix(col, vec3(1.0, 0.86, 0.56), smoothstep(0.6, 0.95, f));   // (its heart yellow-white)
	ALBEDO = col * f * 1.2;
}
"""
const SPARK := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	ALBEDO = COLOR.rgb * smoothstep(1.0, 0.1, r) * 1.4;
}
"""
## the nine tongues of flame on the logs (ToyLiving.FIRE), each three cards crossed, each its own breath (its seed: its colour)
const TONGUES := [[-0.6, -3.2, 4.3, 2.4], [0.5, -1.5, 5.5, 2.9], [-0.2, 0.2, 6.2, 3.1], [0.6, 1.8, 5.1, 2.7], [-0.4, 3.3, 4.1, 2.3],
	[0.9, -2.4, 2.6, 1.8], [-0.9, 0.9, 3.0, 2.0], [1.0, 2.6, 2.4, 1.6], [1.4, -0.6, 3.4, 2.2]]   # (and four small ones between and behind)
func _fire() -> void:
	flame = _shader(FLAME); flame.set_shader_parameter("drift", 0.0 if calm else 1.0)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var F: Vector3 = ToyLiving.FIRE
	for i in TONGUES.size():
		var T: Array = TONGUES[i]; var base := Vector3(F.x + float(T[0]), F.y + 2.1, F.z + float(T[1])); var hgt: float = T[2]; var w: float = T[3]
		var sc := Color(fposmod(0.1 + 0.37 * i, 1.0), 0.0, 0.0)
		for j in 3:
			var a := PI / 3.0 * j + 0.35 * i; var dx := Vector3(cos(a), 0.0, sin(a)) * w * 0.5; var up := Vector3(0.0, hgt, 0.0)
			for v: Array in [[base - dx, Vector2(0, 1)], [base + dx, Vector2(1, 1)], [base + dx + up, Vector2(1, 0)], [base - dx, Vector2(0, 1)], [base + dx + up, Vector2(1, 0)], [base - dx + up, Vector2(0, 0)]]:
				st.set_color(sc); st.set_uv(v[1]); st.add_vertex(v[0])
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = flame; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)
	sparks = MultiMesh.new(); sparks.transform_format = MultiMesh.TRANSFORM_3D; sparks.use_colors = true
	var q := QuadMesh.new(); q.size = Vector2.ONE; sparks.mesh = q; sparks.instance_count = SPARKS
	_sp_pos.resize(SPARKS); _sp_vel.resize(SPARKS); _sp_age.resize(SPARKS); _sp_life.resize(SPARKS)
	for i in SPARKS: _sp_age[i] = 1.0; _sp_life[i] = 0.0; sparks.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), F)); sparks.set_instance_color(i, Color.BLACK)
	sparks.custom_aabb = AABB(F + Vector3(-6.0, -1.0, -8.0), Vector3(12.0, 20.0, 16.0))
	var smi := MultiMeshInstance3D.new(); smi.multimesh = sparks; smi.material_override = _shader(SPARK); smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(smi)
func _spark() -> void:
	for i in SPARKS:
		if _sp_age[i] < _sp_life[i]: continue
		var F: Vector3 = ToyLiving.FIRE
		_sp_pos[i] = F + Vector3(_fx_r.randf_range(-1.2, 1.0), _fx_r.randf_range(2.6, 3.8), _fx_r.randf_range(-3.6, 3.6))
		_sp_vel[i] = Vector3(_fx_r.randf_range(-0.9, 0.3), _fx_r.randf_range(2.6, 4.6), _fx_r.randf_range(-0.6, 0.6))
		_sp_age[i] = 0.0; _sp_life[i] = _fx_r.randf_range(1.2, 2.4); return
func _sparks_step(dt: float, burst: int) -> void:
	for b in burst: _spark()
	if _fx_r.randf() < dt * 9.0: _spark()
	for i in SPARKS:
		if _sp_age[i] >= _sp_life[i]: continue
		_sp_age[i] += dt; var a := _sp_age[i] / _sp_life[i]
		var v := _sp_vel[i]; v.x += sin(t * 5.0 + i) * 0.6 * dt; v.z += cos(t * 4.3 + i * 1.3) * 0.6 * dt; v.y = maxf(v.y - 0.8 * dt, 0.6); _sp_vel[i] = v
		_sp_pos[i] += v * dt
		var on := a < 1.0; var s := 0.13 * (1.0 - 0.5 * a) if on else 0.001
		sparks.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), _sp_pos[i]))
		var c := Color(1.0, 0.55 + 0.35 * (1.0 - a), 0.18) * (1.0 - a) * (1.0 - a)
		sparks.set_instance_color(i, c if on else Color.BLACK)

# ---------------- the television's cartoon ----------------
const TV := """shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform float bars = 0.0;
uniform float snow_k = 0.0;
uniform float dusk = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec3 cartoon(vec2 uv) {
	vec3 sky = mix(mix(vec3(1.0, 0.85, 0.6), vec3(1.0, 0.55, 0.45), dusk), mix(vec3(0.45, 0.7, 1.0), vec3(0.35, 0.3, 0.6), dusk), uv.y);
	float sea_y = 0.38 + 0.025 * sin(uv.x * 18.0 + bars * 2.0944) + 0.015 * sin(uv.x * 41.0 - bars * 2.0);
	vec3 c = uv.y < sea_y ? mix(vec3(0.1, 0.35, 0.7), vec3(0.25, 0.6, 0.9), uv.y / sea_y) : sky;
	c = mix(c, vec3(1.0, 0.9, 0.5), smoothstep(0.075, 0.07, distance(uv * vec2(1.78, 1.0), vec2(1.35, 0.78 - 0.3 * dusk))));
	float rock = 0.14 * sin(bars * 6.2832);
	vec2 p = uv - vec2(0.5 + 0.05 * sin(bars * 0.4), sea_y + 0.02);
	p = mat2(vec2(cos(rock), -sin(rock)), vec2(sin(rock), cos(rock))) * p;
	float hull = step(abs(p.x), 0.13 - p.y * 0.9) * step(-0.05, p.y) * step(p.y, 0.0);
	float sail = step(0.0, p.y) * step(p.y, 0.16) * step(abs(p.x), 0.08 * (1.0 - p.y / 0.16));
	return mix(c, vec3(0.96, 0.95, 0.9), max(hull, sail));
}
void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	vec3 c = cartoon(uv);
	c *= 0.92 + 0.08 * sin(UV.y * 900.0);
	c *= smoothstep(1.25, 0.45, length(uv - vec2(0.5)) * 1.4);
	float snow = h(floor(UV * vec2(320.0, 180.0)) + vec2(floor(TIME * 24.0)));
	ALBEDO = min(mix(c, vec3(snow), snow_k) * 1.04, vec3(0.88));
}
"""
func _tv() -> void:
	tvm = _shader(TV); var S: Array = LivingArt.TV_SCREEN
	var q := QuadMesh.new(); q.size = Vector2(float(S[1]) - float(S[0]), float(S[3]) - float(S[2]))
	var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = tvm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3((float(S[0]) + float(S[1])) * 0.5, (float(S[2]) + float(S[3])) * 0.5, float(S[4])); G.add_child(mi)
## the cartoon's mean colour (its sea, its sky and its boat by how much of it each is), for the light it throws: the shader is
## not drawn again on the CPU
static func tv_mean(_bars: float, dk: float) -> Color:
	var a := Vector3(1.0, 0.85, 0.6).lerp(Vector3(1.0, 0.55, 0.45), dk); var b := Vector3(0.45, 0.7, 1.0).lerp(Vector3(0.35, 0.3, 0.6), dk)
	var m := (Vector3(0.1, 0.35, 0.7) + Vector3(0.25, 0.6, 0.9)) * 0.5 * 0.38 + a.lerp(b, 0.69) * 0.6 + Vector3(0.96, 0.95, 0.9) * 0.02
	var mx := maxf(m.x, maxf(m.y, m.z))
	return Color(m.x / mx, m.y / mx, m.z / mx)

# ---------------- the fairy lights, the halos, the candles' flames ----------------
const BULB := """shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec3 hot : source_color = vec3(1.0, 0.886, 0.659);
uniform float k = 1.0;
void fragment() {
	float f = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = mix(hot * vec3(0.72, 0.52, 0.3), hot, f * f) * k;
}
"""
const HALO := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float k = 1.0;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float a = exp(-r * r * 4.5) * (1.0 - smoothstep(0.75, 1.0, r));
	ALBEDO = COLOR.rgb * a * k * smoothstep(0.4, 2.5, length(VERTEX));
}
"""
const CANDLE := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float drift = 1.0;
varying float seed;
void vertex() {
	seed = float(INSTANCE_ID) * 1.37;
	vec3 x = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(x * length(MODEL_MATRIX[0].xyz), 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(cross(x, vec3(0.0, 1.0, 0.0)), 0.0), MODEL_MATRIX[3]);
	float up = 1.0 - UV.y;
	VERTEX.x += sin(TIME * 7.0 * drift + seed) * 0.06 * up * up;
}
void fragment() {
	vec2 uv = vec2(UV.x - 0.5, 1.0 - UV.y);
	float w = 0.42 * sin(clamp(uv.y, 0.0, 1.0) * 3.14159) * (1.0 - uv.y * 0.55);
	float body = smoothstep(w, w * 0.25, abs(uv.x)) * smoothstep(0.0, 0.12, uv.y) * smoothstep(1.0, 0.7, uv.y);
	float flick = 0.88 + 0.12 * sin(TIME * 17.0 * drift + seed * 3.0);
	vec3 col = mix(vec3(1.0, 0.45, 0.1), vec3(1.0, 0.9, 0.62), smoothstep(0.2, 0.7, body));
	ALBEDO = col * body * flick;
}
"""
func _bulbs(at: PackedVector3Array) -> void:
	bulbs_n = at.size()
	if bulbs_n == 0: return
	bulb = _shader(BULB); bulb.set_shader_parameter("hot", BULB_C)
	var sm := SphereMesh.new(); sm.radius = 0.175; sm.height = 0.42; sm.radial_segments = 8; sm.rings = 4
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = sm; mm.instance_count = bulbs_n
	for i in bulbs_n: mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, at[i]))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = bulb; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)
	bulb_halo = _shader(HALO); var cs: Array[Color] = []; var ps: Array[Vector3] = []; var ss: Array[float] = []
	for p: Vector3 in at: ps.push_back(p); cs.push_back(BULB_C * 0.16); ss.push_back(1.1)
	_halo_mm(bulb_halo, ps, cs, ss)
func _halos(art: LivingArt) -> void:
	halo = _shader(HALO); var cs: Array[Color] = []; var ps: Array[Vector3] = []; var ss: Array[float] = []
	for g: Array in art.glows: ps.push_back(g[0]); cs.push_back((g[1] as Color) * 0.2); ss.push_back(float(g[2]))
	for f: Vector3 in art.flames: ps.push_back(f + Vector3(0.0, 0.12, 0.0)); cs.push_back(Color(1.0, 0.72, 0.38) * 0.24); ss.push_back(0.9)
	if not ps.is_empty(): _halo_mm(halo, ps, cs, ss)
	if art.flames.is_empty(): return
	candle = _shader(CANDLE); candle.set_shader_parameter("drift", 0.0 if calm else 1.0)
	var q := QuadMesh.new(); q.size = Vector2.ONE; q.center_offset = Vector3(0.0, 0.5, 0.0)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = art.flames.size()
	for i in art.flames.size(): mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(0.2, 0.46, 0.2)), art.flames[i] - Vector3(0.0, 0.08, 0.0)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = candle; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)
func _halo_mm(m: ShaderMaterial, ps: Array[Vector3], cs: Array[Color], ss: Array[float]) -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = q; mm.instance_count = ps.size()
	for i in ps.size(): mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * ss[i]), ps[i])); mm.set_instance_color(i, cs[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)

# ---------------- the radiator's heat ----------------
const HEAT := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float drift = 1.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	float n = n2(vec2(UV.x * 22.0 + sin(UV.y * 9.0 + TIME * drift) * 0.6, UV.y * 7.0 + TIME * 1.1 * drift));
	float fade = smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x) * smoothstep(0.0, 0.5, UV.y) * smoothstep(1.0, 0.85, UV.y);
	ALBEDO = vec3(1.0, 0.78, 0.55) * 0.03 * n * n * fade;
}
"""
func _heat() -> void:
	heat = _shader(HEAT); heat.set_shader_parameter("drift", 0.0 if calm else 1.0); var R: Array = ToyLiving.RADIATOR
	var q := QuadMesh.new(); q.size = Vector2(float(R[3]) - float(R[1]), 8.0)
	var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = heat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(float(R[2]) + 0.6, float(R[5]) + 3.6, (float(R[1]) + float(R[3])) * 0.5)); G.add_child(mi)

# ---------------- each frame ----------------
static func _shader(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Gfx.shader(code); return m
## the clock struck (n: its nth stroke of seven): the fairy lights flare for it; at the first the sun starts behind the roofs
func on_chime(n: int) -> void:
	_chime_t = 0.45
	if n >= 1: struck = true
func update(dt: float, toy, _p) -> void:
	t += dt
	var now := WaltzClock.now(); var bar := floori(now / WaltzClock.BAR); var ph := WaltzClock.bar_f()
	var k := fire_flicker(t)
	fire_l.light_energy = float(FIRE_LIGHT.energy) * k; flame.set_shader_parameter("k", k)
	if _ember != null: var e := 0.62 + 0.38 * (k - 0.78) / 0.22; _ember.albedo_color = Color(e, e, e)
	var burst := 0
	if bar != _bar:
		if _bar >= 0 and posmod(bar, 4) == 0:   # (the logs spark each four bars' downbeat; crack, heard, each 8-bar phrase's: the guide's 8.5, a room's one-off more than 4 s apart, 0.25 to 0.4)
			burst = 8
			if posmod(bar, 8) == 0: sfx("toy_lv_crack", 0.35, ToyLiving.FIRE + Vector3(0.0, 3.0, 0.0))
		_bar = bar
	_sparks_step(dt, burst)
	dusk = clampf(float(toy.play_t) / SUNSET, 0.0, 1.0)
	if struck: seven = minf(seven + dt / 8.0, 1.0)
	sky.set_shader_parameter("sink", 0.11 * dusk + 0.16 * seven); sky.set_shader_parameter("dim", dusk); sky.set_shader_parameter("lamps", 0.28 + 0.14 * dusk + 0.42 * seven)
	tvm.set_shader_parameter("bars", now / WaltzClock.BAR); tvm.set_shader_parameter("dusk", dusk)
	if snow > 0.0 or _snow_on: snow = maxf(0.0, snow - dt); _snow_on = snow > 0.0; tvm.set_shader_parameter("snow_k", clampf(snow / 0.5, 0.0, 1.0) * 0.85)
	tv_col = tv_col.lerp(tv_mean(now / WaltzClock.BAR, dusk), 1.0 - exp(-8.0 * dt)); _tv_glow()
	_chime_t = maxf(_chime_t - dt, 0.0)
	pulse = 0.85 if flash_less else (1.0 if _chime_t > 0.0 else 1.0 - 0.3 * minf(ph * 1.5, 1.0))
	if bulb != null: bulb.set_shader_parameter("k", pulse); bulb_halo.set_shader_parameter("k", pulse)
	shaft.set_shader_parameter("strength", SHAFT_K * (1.0 - 0.6 * seven)); shaft.set_shader_parameter("sway", 0.0 if calm else 0.15 * sin(t * 0.4))
	var w: World = toy.world
	if w != null and w.moon != null and _sun_e > 0.0: w.moon.light_energy = _sun_e * (1.0 - 0.15 * seven)
	_tel_tick(dt)

## every sound of this room goes through here (the owner's guide 8.4), never Snd.play: that draws its take and pitch from the
## game's random numbers, so a new sound would move every fight after it. Its take (name, name__1, name__2: Snd.takes) and a
## pitch 4% either way come from LivingFoes.fx_rng (looks only); the tuned ones (TUNED: in the waltz's key) never wander. No
## more than Snd.PER_FRAME of one sound, its takes counted together, start in one frame (Snd.toy counts each file apart)
const TUNED := ["toy_lv_warn_tick", "toy_lv_key", "toy_jack_tine", "toy_bal_rundown", "toy_tumb_bell"]
static var _sfx_frame := -1
static var _sfx_count := {}
static func sfx(name: String, gain := 1.0, at = null, pitch := -1.0) -> void:
	var n := Snd.takes(name).size()
	if n == 0: return
	var f := Engine.get_process_frames()
	if f != _sfx_frame: _sfx_frame = f; _sfx_count.clear()
	_sfx_count[name] = int(_sfx_count.get(name, 0)) + 1
	if int(_sfx_count[name]) > Snd.PER_FRAME: return
	var k := LivingFoes.fx_rng.randi() % n
	var p := pitch if pitch > 0.0 else (1.0 if TUNED.has(name) else LivingFoes.fx_rng.randf_range(0.96, 1.04))
	Snd.toy(name if k == 0 else "%s__%d" % [name, k], gain, at, p)
## ...from a toy of the room's: not past ToyBreak.HEAR, and the same sound not again within `gap` s (its voice limit)
static var _sfx_at := {}
static func sfx_near(name: String, at: Vector3, gain := 1.0, gap := 0.05, pitch := -1.0) -> bool:
	if at.distance_to(Snd.listener) > ToyBreak.HEAR: return false
	var now := play_t()
	if now - float(_sfx_at.get(name, -9.0)) < gap and now >= float(_sfx_at.get(name, -9.0)): return false
	_sfx_at[name] = now; sfx(name, gain, at, pitch); return true

# ---------------- the warnings (the owner's guide 6.1.4): one look for every danger in this room ----------------
## A gold ring on the floor (a strike that lands round a place), a gold dashed line with an arrowhead (a path: a dash, a roll, a
## dive, drawn in the air for a dive), a gold fan (a punch, a lunge), or a gold star growing on the toy itself (a glare, a
## volley's muzzles). Its dashes are the beats left to the strike: each goes out on its beat with a tick (toy_lv_warn_tick,
## a D6: it sits in the waltz), so the warning is read by its count and heard, never by its colour alone. At the strike it
## flashes once and is gone. Never shorter than 0.75 bar (LivingFoes.start). A pool of quads: none made in a fight
## (fog_disabled, 1.106.0: Godot's own fog is added by the whole quad of a look that adds light and says nothing of its alpha: a pale
## box stood about every star and ring, the farther off the plainer)
const TEL := """shader_type spatial;
render_mode unshaded, blend_add, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
uniform int kind = 0;            // 0 ring, 1 line, 2 cone, 3 glint
uniform float dashes = 3.0;      // the beats left: this many dashes lit...
uniform float slots = 3.0;       // ...of this many
uniform float flash = 0.0;       // the strike: 1 at once, down to 0 over 0.18 s
uniform float fill = 0.0;        // 0 at the warning's start, 1 at its strike: the faint fill inside grows
uniform float half_ang = 0.87;   // a fan's half angle (radians)
uniform float k = 1.0;           // how strong (번쩍임 줄이기: less)
uniform vec3 col = vec3(0.82, 0.55, 0.19);   // GOLD_WARN, linear
varying vec2 q;
void vertex() { q = UV * 2.0 - 1.0; }
float dash(float x, float n, float lit) {   // x 0..1 along: n pieces with gaps between, those before `lit` bright
	float s = x * n; float f = fract(s); float g = smoothstep(0.0, 0.08, f) * (1.0 - smoothstep(0.86, 0.94, f));
	return g * mix(0.18, 1.0, step(floor(s), lit - 0.5));
}
void fragment() {
	float a = 0.0; float r = length(q);
	if (kind == 0) {
		float band = smoothstep(0.84, 0.88, r) * (1.0 - smoothstep(0.96, 1.0, r));
		float ang = atan(q.x, q.y) / 6.2831853 + 0.5;
		a = band * dash(ang, slots, dashes) + (1.0 - smoothstep(0.82, 0.88, r)) * (0.04 + 0.12 * fill * fill);
		a += (1.0 - smoothstep(0.0, 0.12, abs(r - fill * 0.86))) * 0.25 * step(0.02, fill);   // the closing ripple
	} else if (kind == 1) {
		float along = q.y * 0.5 + 0.5; float w = abs(q.x);
		float body = (1.0 - smoothstep(0.28, 0.36, w)) * step(along, 0.86);
		a = body * dash(along / 0.86, slots, dashes);
		float head = (1.0 - smoothstep(0.0, 0.04, w - (1.0 - along) / 0.14 * 0.9)) * step(0.86, along);   // the arrowhead
		a += head * 0.9 + (1.0 - smoothstep(0.0, 0.5, w)) * 0.05 * fill * step(along, 0.86);
	} else if (kind == 2) {
		float ang = atan(q.x, q.y);
		float inside = (1.0 - smoothstep(half_ang - 0.05, half_ang, abs(ang))) * (1.0 - smoothstep(0.96, 1.0, r));
		float rim = smoothstep(0.86, 0.9, r) * (1.0 - smoothstep(0.96, 1.0, r));
		float edge = 1.0 - smoothstep(0.0, 0.06, abs(abs(ang) - half_ang + 0.03) * r);
		a = inside * (rim * dash(ang / (2.0 * half_ang) + 0.5, slots, dashes) + 0.05 + 0.12 * fill * fill) + inside * edge * 0.5;
	} else {
		float st = pow(max(0.0, 1.0 - abs(q.x) * 6.0), 2.0) * (1.0 - smoothstep(0.0, 1.0, abs(q.y))) + pow(max(0.0, 1.0 - abs(q.y) * 6.0), 2.0) * (1.0 - smoothstep(0.0, 1.0, abs(q.x)));
		a = (st + (1.0 - smoothstep(0.0, 0.45, r)) * 0.6) * (0.25 + 0.75 * fill);
	}
	ALBEDO = col * a * k * (1.0 + 2.5 * flash);
}
"""
const TEL_KINDS := {"ring": 0, "line": 1, "cone": 2, "glint": 3}
const TEL_FLASH := 0.18
const TEL_Y := 0.07                    # (a ring, a line, a fan: this far over what it lies on)
## the TV goes to snow for `sec` s (KsMatryoshka: a doll climbing out of the bigger one, the music skipping as she does)
static func tv_snow(sec: float) -> void:
	if cur != null: cur.snow = maxf(cur.snow, sec)

static var cur: LivingFx = null        # (the room's: telegraph() reaches it from the toys' static code)
static var _tel_quad: ArrayMesh = null
var _tels: Array = []                  # each {id, kind, at, r, to, half (a cone's), strike (play_t), shown (dashes lit), n, m, t, air}
var _tel_pool: Array = []
var _tel_id := 0

## the room's sounds that keep going (a top's whine, the matryoshka's spin, the turntable, the airship's propeller): all stopped
## (out of the fight, paused, the room cleared). Whoever keeps one going sets it again each frame it plays
const LOOPS := ["toy_top_whine", "toy_mat_spin", "toy_lv_turntable", "toy_lv_airship_prop"]
static func hush() -> void:
	for n: String in LOOPS: Snd.loop(n, 0.0)
	Snd.sfx_lowpass(20000.0)   # (a frog's bubble round you muffles the room: never left on)

## the play time the warnings and the voices' limits are counted in: the waltz's in the living room, elsewhere the room's own
static func play_t() -> float: return cur.own_t if cur != null and cur.own else WaltzClock.game_t
var own := false; var own_t := 0.0
## the warnings alone, for a room of its own light and life (1.101.0: 5-1's kitchen, KitchenFoes): telegraph() and the rest reach
## it as they do the living room's; no waltz there, so it has a play time of its own, and who asks for it gives it its turn
## (tel_turn)
func tel_turn(dt: float) -> void: own_t += dt; _tel_tick(dt)
static func tel_only(group: Node3D) -> void:
	cur = LivingFx.new(); cur.own = true; cur.G = group; cur._fx_r.seed = 2042; _r.seed = 2043
	cur.flash_less = bool(Store.settings.get("flashLess", false)); cur.calm = bool(Store.settings.get("motionLess", false))

## a warning: kind ring (at, reaching r), line (from at to `to`, r wide; in the air when either end is off the floor), cone
## (at, facing `to`, reaching r) or glint (on the toy at `at`, r across). It strikes strike_in seconds from now. Its id
## (cancel, tel_move), or -1 outside the living room
static func telegraph(at: Vector3, r: float, strike_in: float, kind := "ring", to := Vector3.ZERO, half := 0.87) -> int:
	if cur == null or not is_instance_valid(cur.G): return -1
	return cur._tel_add(at, r, strike_in, kind, to, half)
## a warning called off (its toy was broken, knocked over, jammed): gone at once, no flash
static func cancel(id: int) -> void:
	if cur == null or id < 0: return
	for i in range(cur._tels.size() - 1, -1, -1):
		var w: Dictionary = cur._tels[i]
		if int(w.id) == id: cur._tel_free(i); return
## a warning that follows its toy (a top's dash, the matryoshka's roll)
static func tel_move(id: int, at: Vector3, to := Vector3.ZERO) -> void:
	if cur == null or id < 0: return
	for w: Dictionary in cur._tels:
		if int(w.id) == id: w.at = at; w.to = to; cur._tel_place(w); return
## how many warnings show now (the checks)
static func tel_count() -> int: return cur._tels.size() if cur != null else 0
## the shader and a few quads made ahead (behind the loading card)
static func warm_tel() -> void:
	if cur == null: return
	var made: Array = []
	for i in 8: made.push_back(cur._tel_node())
	for n: MeshInstance3D in made: n.visible = false; cur._tel_pool.push_back(n)
	film_mat()

static func _quad() -> ArrayMesh:
	if _tel_quad == null:
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(1, 0, 1), Vector3(-1, 0, 1)])
		arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
		_tel_quad = ArrayMesh.new(); _tel_quad.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		_tel_quad.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2))
	return _tel_quad
func _tel_node() -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = _quad(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := _shader(TEL); var c: Color = LivingArt.GOLD_WARN.srgb_to_linear(); m.set_shader_parameter("col", Vector3(c.r, c.g, c.b))
	mi.material_override = m; G.add_child(mi); return mi
func _tel_add(at: Vector3, r: float, strike_in: float, kind: String, to: Vector3, half := 0.87) -> int:
	_tel_id += 1
	var n: MeshInstance3D = _tel_pool.pop_back() if not _tel_pool.is_empty() else _tel_node()
	var beats := clampi(ceili(strike_in / WaltzClock.BEAT - 0.02), 1, 6)
	var w := {"id": _tel_id, "kind": kind, "at": at, "r": maxf(r, 0.3), "to": to, "strike": play_t() + strike_in, "span": maxf(strike_in, 0.05),
		"shown": beats, "slots": beats, "n": n, "m": n.material_override, "t": -1.0, "half": half}
	var m: ShaderMaterial = w.m
	m.set_shader_parameter("kind", int(TEL_KINDS.get(kind, 0))); m.set_shader_parameter("slots", float(beats)); m.set_shader_parameter("dashes", float(beats))
	m.set_shader_parameter("flash", 0.0); m.set_shader_parameter("fill", 0.0); m.set_shader_parameter("k", 0.6 if flash_less else 1.0)
	m.set_shader_parameter("half_ang", half)   # (a cone's half angle: set every time, the nodes are pooled)
	n.visible = true; _tels.push_back(w); _tel_place(w)
	return _tel_id
func _tel_free(i: int) -> void:
	var w: Dictionary = _tels[i]; var n: MeshInstance3D = w.n
	if is_instance_valid(n): n.visible = false; _tel_pool.push_back(n)
	_tels.remove_at(i)
## where its quad lies: a ring flat round `at`; a line along the floor (or standing in the air, turned to your eye); a fan
## from `at` toward `to`; a glint facing you
func _tel_place(w: Dictionary) -> void:
	var n: MeshInstance3D = w.n; var at: Vector3 = w.at; var r := float(w.r); var to: Vector3 = w.to
	var cam: Camera3D = G.get_viewport().get_camera_3d() if G.is_inside_tree() else null
	var eye: Vector3 = cam.global_position if cam != null else at + Vector3(0, 2, 4)
	match str(w.kind):
		"ring": n.transform = Transform3D(Basis.from_scale(Vector3(r, 1.0, r)), at + Vector3(0.0, TEL_Y, 0.0))
		"line", "cone":
			var line := str(w.kind) == "line"; var a := at + Vector3(0.0, TEL_Y, 0.0); var b := to + Vector3(0.0, TEL_Y, 0.0)
			var d := b - a; var air := absf(d.y) > 0.6 or at.y > 1.5
			if not air: d.y = 0.0
			var l := maxf(d.length(), 0.01); var z := d / l
			var side := z.cross(Vector3.UP)
			if air: side = z.cross((eye - (a + b) * 0.5).normalized())   # (in the air: its face turned to your eye)
			if side.length() < 0.01: side = Vector3.RIGHT
			side = side.normalized(); var up := side.cross(z).normalized()
			if line: n.transform = Transform3D(Basis(side * r * 0.5, up, z * l * 0.5), (a + b) * 0.5)
			else: n.transform = Transform3D(Basis(side * r, up, z * r), a)
		"glint":
			var f := (eye - at); f = f.normalized() if f.length() > 0.01 else Vector3.BACK
			var x := Vector3.UP.cross(f); x = x.normalized() if x.length() > 0.01 else Vector3.RIGHT
			var y := f.cross(x)
			n.transform = Transform3D(Basis(x * r, f, y * r), at)
## each frame: the beats counting down (a dash out and a tick on each), the strike's flash, gone
func _tel_tick(dt: float) -> void:
	var now := play_t()
	for i in range(_tels.size() - 1, -1, -1):
		var w: Dictionary = _tels[i]; var m: ShaderMaterial = w.m
		if float(w.t) >= 0.0:   # struck: the flash
			w.t = float(w.t) + dt; m.set_shader_parameter("flash", maxf(0.0, 1.0 - float(w.t) / TEL_FLASH) * (0.5 if flash_less else 1.0))
			if float(w.t) >= TEL_FLASH: _tel_free(i)
			continue
		var left := float(w.strike) - now
		if left <= 0.0:
			w.t = 0.0; m.set_shader_parameter("dashes", 0.0); m.set_shader_parameter("fill", 1.0); continue
		var shown := clampi(ceili(left / WaltzClock.BEAT - 0.02), 0, int(w.slots))
		if shown < int(w.shown):
			w.shown = shown; m.set_shader_parameter("dashes", float(shown))
			sfx("toy_lv_warn_tick", 0.55, w.at)
		m.set_shader_parameter("fill", clampf(1.0 - left / float(w.span), 0.0, 1.0))
		if str(w.kind) == "glint" or (str(w.kind) == "line" and (absf((w.to as Vector3).y - (w.at as Vector3).y) > 0.6 or (w.at as Vector3).y > 1.5)): _tel_place(w)
func _tel_clear() -> void:
	for i in range(_tels.size() - 1, -1, -1): _tel_free(i)

# ---------------- the bubbles' film (6.10) ----------------
## the thin film of a soap bubble: bright and rainbow-coloured at its rim, clear in its middle (the small bubbles, the giant
## one, and the one round you seen from inside)
const FILM := """shader_type spatial;
render_mode unshaded, blend_add, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled;
uniform float thick = 1.0;
uniform float alpha_k = 0.55;
void fragment() {
	float f = 1.0 - abs(dot(NORMAL, VIEW));
	float ph = (f * 3.0 + thick + TIME * 0.15) * 6.2832;
	vec3 iri = 0.5 + 0.5 * cos(vec3(ph, ph + 2.094, ph + 4.188));
	ALBEDO = iri * pow(f, 2.2) * alpha_k + vec3(0.02);
}
"""
static var _film: ShaderMaterial = null
static var _film_in: ShaderMaterial = null
static func film_mat() -> ShaderMaterial:
	if _film == null: _film = _shader(FILM)
	return _film
## ...the bubble round you, from inside (1.90.0: a frog's giant bubble): a rainbow film round the edge of your view, swirling,
## clear in its middle (you see out through it, and shoot); drawn on a small ball round your eye, over everything
const FILM_IN := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_front, shadows_disabled, fog_disabled;
uniform float k = 1.0;
void fragment() {
	vec2 q = SCREEN_UV * 2.0 - 1.0; float asp = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y; q.x *= asp;
	float r = length(q) / length(vec2(asp, 1.0)); float edge = smoothstep(0.35, 1.0, r); float ang = atan(q.y, q.x);
	float ph = (r * 2.2 + sin(ang * 3.0 + TIME * 0.7) * 0.15 + TIME * 0.12) * 6.2832;
	vec3 iri = 0.5 + 0.5 * cos(vec3(ph, ph + 2.094, ph + 4.188));
	float swirl = 0.75 + 0.25 * sin(ang * 5.0 - TIME * 1.3 + r * 9.0);
	ALBEDO = iri * edge * edge * swirl * 0.35 * k + vec3(0.015) * edge * k;
}
"""
static func film_inside() -> ShaderMaterial:
	if _film_in == null: _film_in = _shader(FILM_IN)
	return _film_in
