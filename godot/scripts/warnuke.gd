class_name WarNuke
extends Node3D
## A nuclear explosion on stage 8's map (1.117.0, the owner's: "핵폭탄과 핵폭발 시뮬레이션도 돌려야하니까"). What it does goes by the
## known rules of thumb, the yield in kilotons: how far 5 psi reaches (what brings ordinary buildings down) and 1 psi, both by its
## cube root, the heat by its 0.41th power; a burst up in the air reaches farther and digs no crater, one on the ground throws up
## earth that comes down again as fallout, downwind. A metre of this map is 2.5 km of the country, so a true one would be a dot:
## SWELL times as large here. The blast takes its time to arrive, as the ring of dust it drives before it shows.
## The picture: a flash, a ball of fire, the shell of cloud the blast leaves for a moment, and the mushroom: 900 puffs whose
## places the graphics card works out from the explosion's age alone (a ring of them rolling over itself as it rises, the stem
## drawn up under it, the skirt of dust), so slow motion, a pause and any speed show the same cloud.

const SWELL := 6.0; const KM := 0.4 * SWELL      # metres of the map to a kilometre of the explosion's
const PUFFS := 900; const LIFE := 95.0
const YIELDS := [10, 100, 1000]

static func r5(kt: float) -> float: return 0.69 * pow(kt, 1.0 / 3.0) * KM                    # 5 psi, m
static func press(kt: float, d: float, air: bool) -> float: return 5.0 * pow(r5(kt) * (1.18 if air else 1.0) / maxf(d, 0.2), 1.75)   # psi at d
static func reach(kt: float, psi: float, air: bool) -> float: return r5(kt) * (1.18 if air else 1.0) * pow(5.0 / psi, 1.0 / 1.75)
static func heat(kt: float) -> float: return 0.62 * pow(kt, 0.41) * KM * 1.25                 # what is in the open burns, m
## where the blast is t seconds after: fast at first, then as sound goes
static func front(kt: float, t: float) -> float: return r5(kt) * 0.55 * pow(t, 0.42) + 4.2 * t

const CLOUD := """
shader_type spatial;
render_mode skip_vertex_transform, diffuse_burley, specular_disabled, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float t = 0.0; uniform float sz = 7.0; uniform float high = 30.0; uniform float air = 0.0; uniform vec2 wind = vec2(0.32, 0.08);
varying vec3 lp; varying float hot; varying float eat; varying float dusty; varying float sd; varying float dim;
%s
void vertex() {
	vec4 c = INSTANCE_CUSTOM; float part = floor(c.x + 0.5); float u = c.y; float v = c.z; sd = c.w; lp = VERTEX; float phi = u * 6.2831853;
	float up = 1.0 - exp(-t / 10.0); float H = mix(air * sz * 0.6, high, up) + 0.05 * t; float rr = sz * (0.30 + 1.25 * (1.0 - exp(-t / 11.0)) + 0.004 * t); float tube = rr * 0.60; vec3 p; float size; hot = 0.0; dusty = 0.0; vec3 out_ = vec3(cos(phi), 0.0, sin(phi)); dim = 1.0;
	float old = smoothstep(55.0, 95.0, t); eat = old;
	if (part < 0.5) {   // the cap: a ring rolling over itself, up through the middle and down round the outside
		float roll = 9.0 * (1.0 - exp(-t / 9.0)); float a = v * 6.2831853 + roll; float k = 0.55 + 0.45 * fract(sd * 7.3);
		p = out_ * (rr + tube * k * cos(a)) + vec3(0.0, H + tube * 0.72 * k * sin(a), 0.0); p.y = max(p.y, 0.2); size = tube * (0.34 + 0.24 * sd) * mix(0.55, 1.0, smoothstep(0.0, 2.0, t));
		float inner = 0.5 - 0.5 * cos(a); float under = 0.5 - 0.5 * sin(a); hot = exp(-t / 3.2) * 1.5 + exp(-t / 10.0) * inner * (0.35 + 0.65 * under) * 1.15; dim = 0.62 + 0.38 * smoothstep(-0.6, 0.8, sin(a));
	} else if (part < 1.5) {   // the crown, filling it in
		float k = sqrt(v); p = out_ * rr * k + vec3(0.0, H + tube * (0.62 * sqrt(max(0.0, 1.0 - k * k * 0.8)) + 0.12 * sd), 0.0); size = tube * (0.40 + 0.22 * sd) * smoothstep(0.0, 1.5, t); hot = exp(-t / 2.6) * 1.4;
	} else if (part < 2.5) {   // the stem
		float f = fract(v + t * 0.035); float open = smoothstep(0.0, 3.5, t); float flare = pow(1.0 - f, 5.0); float tight = mix(1.0, 0.62, air); float r = sz * (0.13 + 0.09 * f + 0.42 * flare) * tight * (0.6 + 0.5 * sin(sd * 40.0 + t * 0.2)); p = out_ * r + vec3(0.0, f * H, 0.0);
		size = sz * (0.17 + 0.10 * sd + 0.10 * flare) * tight * open * smoothstep(1.0, 0.92, f); hot = exp(-t / 4.5) * smoothstep(0.25, 1.0, f) * 1.1 + exp(-t / 3.0) * 0.5; dusty = (1.0 - f) * 0.8; if (t < 1.2) size = 0.0;
	} else {   // the skirt: dust driven out along the ground
		float g = 1.0 - exp(-t / 6.5); float r = sz * (0.35 + 2.1 * g * (0.55 + 0.45 * v)); p = out_ * r + vec3(0.0, sz * 0.10 * (0.3 + sd) * (1.0 + g), 0.0); size = sz * (0.13 + 0.15 * sd) * (0.5 + 0.9 * g) * smoothstep(0.2, 1.4, t); eat = max(old, smoothstep(14.0, 34.0, t)); hot = exp(-t / 1.4) * 0.8; dusty = 1.0; dim = 0.9;
	}
	p.xz += wind * max(0.0, t - 8.0) * clamp(p.y / high, 0.0, 1.3);
	if (t > 95.0) size = 0.0;
	float q = sd * 60.0; float w = 1.0 + 0.24 * sin(VERTEX.x * 3.7 + q) * sin(VERTEX.y * 4.3 + q * 1.3) + 0.15 * sin(VERTEX.z * 7.1 + q * 0.7 + t * 0.35) * sin(VERTEX.x * 7.9 - q);
	VERTEX = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz + p + VERTEX * size * w, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float n = texture(noise_tex, lp.xy * 0.36 + vec2(sd * 7.0, t * 0.012)).b * 0.6 + texture(noise_tex, lp.zy * 0.85 + sd).b * 0.4;
	vec2 e = vec2(0.045, 0.0); vec2 uv = lp.xy * 0.36 + vec2(sd * 7.0, t * 0.012); float n0 = texture(noise_tex, uv).b; vec3 nn = normalize(NORMAL);
	float rim = dot(nn, normalize(VIEW)); if (n < eat || rim < texture(noise_tex, lp.zy * 0.9 + lp.x * 0.4 + sd * 3.0).b * 0.5) discard;
	vec2 u2 = lp.zy * 1.3 + vec2(sd * 3.0, -t * 0.02); float n2 = texture(noise_tex, u2).b;   // (and finer lumps: a megaton's puffs are metres across)
	NORMAL = normalize(nn + vec3(n0 - texture(noise_tex, uv + e.xy).b, n0 - texture(noise_tex, uv + e.yx).b, 0.0) * 1.1 + vec3(n2 - texture(noise_tex, u2 + e.xy).b, n2 - texture(noise_tex, u2 + e.yx).b, 0.0) * 0.5);
	vec3 c = mix(mix(vec3(0.34, 0.27, 0.23), vec3(0.62, 0.58, 0.55), smoothstep(6.0, 26.0, t)), vec3(0.33, 0.27, 0.20), dusty) * (0.45 + 0.95 * n) * dim;
	float h = clamp(hot * (0.35 + 1.1 * n), 0.0, 1.6); ALBEDO = albedo_of(c * (1.0 - min(h, 1.0))); ROUGHNESS = 1.0;
	EMISSION = albedo_of(mix(mix(vec3(0.75, 0.07, 0.01), vec3(1.0, 0.40, 0.09), smoothstep(0.1, 0.6, h)), vec3(1.0, 0.86, 0.62), smoothstep(0.6, 1.4, h)) * h * 3.6 * smoothstep(0.03, 0.2, h));
}
"""
## the first fire: a ball too bright to look at, breaking up as it rises
const BALL := """
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float t = 0.0; varying vec3 lp;
%s
void vertex() { lp = VERTEX; }
void fragment() {
	float n = texture(noise_tex, lp.xy * 0.5 + t * 0.05).b * 0.6 + texture(noise_tex, lp.zy * 1.1 - t * 0.04).b * 0.4; if (n < smoothstep(1.2, 3.4, t)) discard;
	float h = exp(-t * 0.75); vec3 c = mix(vec3(1.0, 0.30, 0.05), vec3(1.0, 0.93, 0.82), clamp(h * 1.5 - (1.0 - n) * (1.0 - h), 0.0, 1.0)); ALBEDO = albedo_of(c * mix(2.0, 7.0, h));
}
"""
## the shell of cloud the blast leaves behind it for a moment, and the shiver of the air at its edge
const SHELL := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float k = 1.0; varying vec3 wn; varying vec3 lp;
%s
void vertex() { lp = VERTEX; }
void fragment() {
	float e = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))); float n = texture(noise_tex, vec2(atan(lp.x, lp.z) * 0.6, lp.y * 0.7)).b;
	ALBEDO = albedo_of(vec3(0.92, 0.94, 0.96)); ALPHA = clamp((pow(e, 2.2) * 0.85 + 0.05) * k * smoothstep(0.0, 0.25, lp.y) * (0.5 + n), 0.0, 0.9);
}
"""
static var _mesh: Mesh = null
static func forget() -> void: _mesh = null

var war: War; var at: Vector3; var kt := 100.0; var air := false; var t := 0.0; var side := 0; var S := 7.0
var _cm: ShaderMaterial; var _bm: ShaderMaterial; var _km: ShaderMaterial; var _ball: MeshInstance3D; var _shell: MeshInstance3D; var _lamp: OmniLight3D; var _cloud: MultiMeshInstance3D
var _was := 0.0; var _heated := false; var _ash := 0.0
var killed := 0; var razed := 0                  # units and buildings it took

static func make(w: War, place: Vector3, yield_kt: float, up: bool, by: int) -> WarNuke:
	var n := WarNuke.new(); n.war = w; n.kt = yield_kt; n.air = up; n.side = by; n.S = r5(yield_kt); n.at = place; n.position = place; w.add_child(n); n._build(); return n
func high() -> float: return 7.0 + S * 3.3

func _build() -> void:
	if _mesh == null: var b := SphereMesh.new(); b.radius = 1.0; b.height = 2.0; b.radial_segments = 24; b.rings = 14; _mesh = b
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = _mesh; mm.instance_count = PUFFS; var R := RandomNumberGenerator.new(); R.seed = 45
	for i in PUFFS:
		var part := 0 if i < 430 else (1 if i < 540 else (2 if i < 730 else 3)); mm.set_instance_transform(i, Transform3D.IDENTITY); mm.set_instance_custom_data(i, Color(part, fmod(i * 0.61803, 1.0), R.randf(), R.randf()))
	_cm = WarFx._mat(CLOUD); _cm.set_shader_parameter("noise_tex", RaceArt.noise_tex()); _cm.set_shader_parameter("sz", S); _cm.set_shader_parameter("high", high()); _cm.set_shader_parameter("air", 1.0 if air else 0.0)
	_cloud = MultiMeshInstance3D.new(); _cloud.multimesh = mm; _cloud.material_override = _cm; _cloud.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 300, 400)); add_child(_cloud); MoonShadow.caster(_cloud)
	_bm = WarFx._mat(BALL); _bm.set_shader_parameter("noise_tex", RaceArt.noise_tex()); _ball = MeshInstance3D.new(); _ball.mesh = _mesh; _ball.material_override = _bm; add_child(_ball)
	_km = WarFx._mat(SHELL); _km.set_shader_parameter("noise_tex", RaceArt.noise_tex()); _shell = MeshInstance3D.new(); var big := SphereMesh.new(); big.radius = 1.0; big.height = 2.0; big.radial_segments = 48; big.rings = 24; _shell.mesh = big; _shell.material_override = _km; add_child(_shell)
	for m: GeometryInstance3D in [_ball, _shell]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lamp = OmniLight3D.new(); _lamp.omni_range = S * 16.0 + 30.0; _lamp.omni_attenuation = 0.8; _lamp.position.y = S * 1.4 + 2.0; add_child(_lamp); _show()

func _show() -> void:
	_cm.set_shader_parameter("t", t); _bm.set_shader_parameter("t", t); _cloud.visible = t > 0.35
	var r := S * (0.18 + 0.62 * (1.0 - exp(-t * 2.4))); _ball.visible = t < 3.4; _ball.scale = Vector3.ONE * r; _ball.position.y = (S * 0.6 if air else 0.1) + high() * (1.0 - exp(-t / 10.0)) * 0.9
	var f := front(kt, t); var k := smoothstep(0.35, 0.9, t) * (1.0 - smoothstep(2.2, 4.2, t)); _shell.visible = k > 0.01; _shell.scale = Vector3.ONE * maxf(0.1, f * 0.92); _km.set_shader_parameter("k", k)
	_lamp.light_energy = 14.0 * exp(-t * 1.1) + 2.2 * exp(-t / 9.0); _lamp.light_color = Color(1.0, 0.95, 0.86).lerp(Color(1.0, 0.45, 0.16), smoothstep(0.4, 4.0, t)); _lamp.position.y = _ball.position.y + S * 0.6; _lamp.visible = t < 40.0

## how white the whole picture goes from here, 0..1
func flash(eye: Vector3) -> float: return clampf((1.35 * exp(-t * 2.0) + 0.35 * exp(-t * 0.7)) * clampf(S * 26.0 / maxf(eye.distance_to(at), 1.0), 0.0, 1.0), 0.0, 1.0) if t < 6.0 else 0.0

func step(dt: float) -> void:
	_was = front(kt, t) if t > 0.0 else 0.0; t += dt; var now := front(kt, t); var here := Vector2(at.x, at.z); _show()
	if not _heated:   # the flash's heat, at once: whoever is in the open, what will burn
		_heated = true; var hr := heat(kt); war.field.scorch(here, S * (0.75 if air else 0.95), 1.0); war.field.scorch(here, S * 1.7, 0.45)
		if not air: war.dig(here, S * 0.42, S * 0.17)
		for u in war.units:
			if u.alive and u.p.distance_to(here) < hr: killed += war.strike(u, 190.0 * pow(1.0 - u.p.distance_to(here) / hr, 0.8) * (0.45 if u.kind != "inf" else 1.0), at, true)
		for h in war.town.houses:
			if h.at.distance_to(here) < hr * 0.9: h.burn = maxf(h.burn, fmod(h.at.x * 7.3, 20.0) + 14.0)
		for q in 26: var a := war.fx.rnd(0, TAU); var d := hr * sqrt(war.fx.rng.randf()); var p := here + Vector2(cos(a), sin(a)) * d; if Korea.level(p.x, p.y) > 0: war.fires.push_back([Vector3(p.x, war.ground(p.x, p.y), p.y), war.fx.rnd(15.0, 50.0)])
	if _was < reach(kt, 1.5, air): war.win.hit(here, minf(now, reach(kt, 1.5, air)))
	if _was < reach(kt, 0.55, air):   # the blast, as it comes to each
		for h in war.town.houses:
			var d := h.at.distance_to(here); if d <= now and d > _was and not h.down: var was := h.down; war.town.gust(h, here, press(kt, d, air)); if h.down and not was: razed += 1
		for m: Dictionary in war.K.marks:
			var d := here.distance_to(Vector2(m.at.x, m.at.z)); if d <= now and d > _was and m.up and press(kt, d, air) > 2.6: war.town.topple(m, Vector2(m.at.x, m.at.z) - here); razed += 1
		for u in war.units:
			var d := u.p.distance_to(here); if u.alive and d <= now and d > _was: killed += war.strike(u, press(kt, d, air) * (22.0 if u.kind == "inf" else 9.0), at, true)
		for a in war.air.planes:
			var d := a.p.distance_to(at)
			if d > now or d <= _was or not a.alive: continue
			if press(kt, d, air) > 2.0: war.air.down(a)
			else: a.knock = 1.0
		war.air.gust(at, _was, now, reach(kt, 2.0, air)); war.sea.gust(here, _was, now, kt, air)
		for q in 5: var a := war.fx.rnd(0, TAU); var p := here + Vector2(cos(a), sin(a)) * now; if Korea.inside(p.x, p.y) and Korea.level(p.x, p.y) > 0: war.fx.puff(Vector3(p.x, war.ground(p.x, p.y) + 0.1, p.y), Vector3(cos(a), 0.3, sin(a)) * 3.5, 0.3, war.fx.rnd(0.8, 1.7), war.fx.rnd(1.4, 2.8), WarFx.DUST, 0.0, 0.3)
	# what went up comes down again, downwind (a burst on the ground)
	if not air and t > 12.0 and t < 60.0:
		_ash -= dt
		if _ash <= 0.0:
			_ash = 0.5; var far := (t - 12.0) / 48.0; var c := here + Vector2(0.97, 0.24) * S * (0.6 + 5.2 * far); war.field.ash(c, S * (0.8 + 1.1 * far), 0.10)
			for q in 4: war.fx.puff(Vector3(c.x + war.fx.rnd(-S, S), high() * war.fx.rnd(0.3, 0.8), c.y + war.fx.rnd(-S, S)), Vector3(0.4, -1.6, 0.1), 0.04, 0.09, 6.0, WarFx.PALE, 0.0, -0.8, 0.4)
	if t > LIFE: queue_free(); war.nukes.erase(self)
