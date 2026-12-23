class_name DroneBoom
extends Node3D
## How stage 4's 드론 A goes up ((다음 버전), the owner's: "폭파되는 모션과 사운드, 이펙트도 만들어"): the flash, the ball of fire that rolls
## over into smoke, the shock of it, white-hot sparks that streak out and bounce off the floor, the battery's blue arcs, the
## smoke behind what is still falling or burning, the scorch it leaves on the floor and the light of it all on the ship's walls.
## Each drone that is shot takes one Shot (a block of places, POOL of them, the oldest given up): two pictures of numbers, a row
## for each puff and each spark, written as it begins; the shaders work out from them and its clock where everything is and how
## it looks (as FxLayer's do), so nothing is moved from here frame by frame. How the pieces fly is DroneArt.Rig's.
## Everything here only shows, and draws on numbers of its own (rng), never the fights'.

const POOL := 12                      # (4-2's ten fall with their queen)
const MIX := 96; const ADD := 104     # each one's places: puffs of fire and smoke; sparks and light
const PUFFS := 22; const SMOKE := 9; const FLAMES := 9; const TRAIL := 56   # (what the puffs are for: MIX in all)
const SPARKS := 54; const EMBERS := 18; const GLARE := 4; const SPURT := 28    # (...and the sparks: ADD in all)
const LIGHTS := 3                     # no more than these light up the ship at once (a phone's: one, Robots.boom)
const SCORCH := 24; const SCORCH_T := 22.0
const REACH := 7.0                    # how far any of it gets from where it began (for the culling)
const HOLD := 4.8                     # how long a drone that is shot keeps its block (as long as it lies there: Enemies.update_dying)

var rng := RandomNumberGenerator.new()
var shots: Array[Shot] = []; var next := 0
var scorch: MeshInstance3D = null; var sc_mat: ShaderMaterial; var sc_img: Image; var sc_tex: ImageTexture; var sc_n := 0; var sc_until := -1.0
var clock := 0.0; var warm_n := 0; var lights := LIGHTS
var bursts := 0; var scorches := 0    # (counted, for the checks)

func _init() -> void:
	name = "DroneBoom"; rng.seed = 90721; set_meta("shadow", false)   # (what is put under the enemies casts the moon's shadow unless it says so: World._flush_fresh)

class Shot:
	var mix: MeshInstance3D; var add: MeshInstance3D; var mm: ShaderMaterial; var am: ShaderMaterial; var light: OmniLight3D
	var md := PackedFloat32Array(); var ad := PackedFloat32Array(); var mi: Image; var ai: Image; var mt: ImageTexture; var at: ImageTexture; var m_new := false; var a_new := false
	var now := 0.0; var until := -1.0; var on := false; var boom_t := -1.0; var trail := 0; var spurt := 0; var power := 1.0; var stamp := 0; var floor_y := 0.0; var hold := 0.0

## a block for one that has just been shot; at: where it is, floor_y: the floor under it, room: its walls [x0, z0, x1, z1]
func take(at: Vector3, floor_y: float, room: Array) -> Shot:
	var s: Shot = null
	if shots.size() < POOL: s = _make(); shots.push_back(s)
	else:
		for i in POOL:   # (the first one done with, else the oldest)
			var c := shots[(next + i) % POOL]
			if not c.on: s = c; break
		if s == null: s = shots[next % POOL]
		next = (shots.find(s) + 1) % POOL
	s.md.fill(0.0); s.ad.fill(0.0); s.m_new = true; s.a_new = true; s.now = 0.0; s.until = 0.0; s.hold = HOLD; s.on = true; s.boom_t = -1.0; s.trail = 0; s.spurt = 0; s.stamp += 1; s.floor_y = floor_y; s.light.visible = false
	for n: MeshInstance3D in [s.mix, s.add]: n.position = at; n.visible = true
	for m: ShaderMaterial in [s.mm, s.am]:
		m.set_shader_parameter("now", 0.0); m.set_shader_parameter("floor_y", floor_y); m.set_shader_parameter("room", Vector4(room[0], room[1], room[2], room[3])); m.set_shader_parameter("core", Vector4(at.x, at.y, at.z, 1e3))
	return s

func _make() -> Shot:
	var s := Shot.new(); var box := AABB(Vector3.ONE * -REACH, Vector3.ONE * REACH * 2.0)
	s.md.resize(MIX * 24); s.ad.resize(ADD * 16)
	s.mi = Image.create(6, MIX, false, Image.FORMAT_RGBAF); s.ai = Image.create(4, ADD, false, Image.FORMAT_RGBAF); s.mt = ImageTexture.create_from_image(s.mi); s.at = ImageTexture.create_from_image(s.ai)
	s.mm = ShaderMaterial.new(); s.mm.shader = shader("mix"); s.mm.set_shader_parameter("data", s.mt); s.am = ShaderMaterial.new(); s.am.shader = shader("add"); s.am.set_shader_parameter("data", s.at)
	s.mix = _quads(MIX, s.mm, box, 0.02); s.add = _quads(ADD, s.am, box, 0.05)
	s.light = OmniLight3D.new(); s.light.visible = false; s.light.light_energy = 0.0; s.light.omni_range = 9.0; s.light.omni_attenuation = 1.2; s.light.shadow_enabled = false; add_child(s.light)
	return s
func _quads(n: int, m: ShaderMaterial, box: AABB, sort: float) -> MeshInstance3D:
	var q := MeshInstance3D.new(); q.mesh = FxLayer._mesh(n, 1); q.material_override = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.custom_aabb = box; q.sorting_offset = sort; q.visible = false
	q.layers = 1 << (Gfx.MAIN_ONLY - 1)   # (for your eyes alone: not in the occlusion's picture, nor the moon's, where "no smaller than a few points" made every spark 30 m wide)
	m.set_shader_parameter("noise", RaceArt.noise_tex()); add_child(q); return q

# ---- what is written into them ----
## a puff: where and when it is let go, how fast, for how long, its width at first and at last, how hot (over 1: white; 0: smoke),
## how the air slows it, how it rises, how thick, how pale its smoke is, how ragged its edge, how fast its fire goes out, how far it is drawn out
func puff(s: Shot, row: int, p: Vector3, born: float, v: Vector3, life: float, w0: float, w1: float, heat: float, drag: float, rise: float, thick: float, pale: float, ragged := 1.0, cool := 2.7, along := Vector3.ZERO) -> void:
	var o := row * 24; var d := s.md
	d[o] = p.x; d[o + 1] = p.y; d[o + 2] = p.z; d[o + 3] = born; d[o + 4] = v.x; d[o + 5] = v.y; d[o + 6] = v.z; d[o + 7] = life
	d[o + 8] = w0; d[o + 9] = w1; d[o + 10] = rng.randf() * TAU; d[o + 11] = rng.randf_range(-0.9, 0.9); d[o + 12] = heat; d[o + 13] = drag; d[o + 14] = rise; d[o + 15] = thick
	d[o + 16] = rng.randf(); d[o + 17] = rng.randf(); d[o + 18] = pale; d[o + 19] = ragged; d[o + 20] = cool * rng.randf_range(0.8, 1.25); d[o + 21] = along.x; d[o + 22] = along.y; d[o + 23] = along.z
	s.m_new = true; s.until = maxf(s.until, born + life)
## a spark or a light: kind 0 a streak that falls and bounces, 1 an ember, 2 the flash, 3 its rays, 4 the ring of the shock, 5 an arc (v: to its other end)
func spark(s: Shot, row: int, kind: int, p: Vector3, born: float, v: Vector3, life: float, w: float, w1: float, drag: float, grav: float, c: Vector3) -> void:
	var o := row * 16; var d := s.ad
	d[o] = p.x; d[o + 1] = p.y; d[o + 2] = p.z; d[o + 3] = born; d[o + 4] = v.x; d[o + 5] = v.y; d[o + 6] = v.z; d[o + 7] = life
	d[o + 8] = w; d[o + 9] = w1; d[o + 10] = drag; d[o + 11] = grav; d[o + 12] = c.x; d[o + 13] = c.y; d[o + 14] = c.z; d[o + 15] = kind + rng.randf() * 0.5
	s.a_new = true; s.until = maxf(s.until, born + life)
func _dir() -> Vector3:
	var z := rng.randf_range(-1.0, 1.0); var a := rng.randf() * TAU; var r := sqrt(1.0 - z * z); return Vector3(cos(a) * r, z, sin(a) * r)

const HOT := Vector3(1.0, 0.72, 0.38); const ORANGE := Vector3(1.0, 0.45, 0.13); const BLUE := Vector3(0.45, 0.72, 1.0)

## smoke (hot: with fire in it) let go at p now: behind what falls, off what still burns
## (from: where it was when the last was let go: the puff reaches back to there)
func smoke(s: Shot, p: Vector3, v: Vector3, w: float, heat: float, thick := 0.5, from := Vector3.INF) -> void:
	var a := (p - from) * 0.5 if from.is_finite() else Vector3.ZERO; p -= a
	puff(s, PUFFS + SMOKE + FLAMES + s.trail % TRAIL, p + _dir() * w * 0.25, s.now, v + _dir() * 0.22 + Vector3(0, 0.25, 0), rng.randf_range(0.7, 1.35), w, w * rng.randf_range(2.8, 4.2), heat * rng.randf_range(0.7, 1.1), 2.0, 0.6, thick, 0.05, 1.15, 7.0, a.limit_length(0.8)); s.trail += 1
## a spurt of n sparks from p (dir: mostly that way), blue: the battery's and the motors' own
func spurt(s: Shot, p: Vector3, n: int, dir: Vector3, speed: float, blue := false) -> void:
	for i in n:
		var v := (_dir() + dir * 0.9).normalized() * speed * rng.randf_range(0.35, 1.0); var c := BLUE if (blue and rng.randf() < 0.6) else HOT
		spark(s, SPARKS + EMBERS + GLARE + s.spurt % SPURT, 0, p, s.now, v, rng.randf_range(0.18, 0.5), 0.0055, 0.0, 1.8, 9.0, c * 1.2); s.spurt += 1
## an arc of blue lightning from a to b
func arc(s: Shot, a: Vector3, b: Vector3, life := 0.07) -> void:
	spark(s, SPARKS + EMBERS + GLARE + s.spurt % SPURT, 5, a, s.now, b - a, life * rng.randf_range(0.7, 1.4), 0.17, 0.0, 1.0, 0.0, Vector3(0.62, 0.82, 1.0) * 1.6); s.spurt += 1

## it goes up at p, moving at v (half of that goes with the fire); push: the way the shot was going; low: on the floor (dust, a scorch, a fire that burns on)
func burst(s: Shot, p: Vector3, v: Vector3, push: Vector3, low: bool, power := 1.0) -> void:
	bursts += 1; var t := s.now; s.boom_t = t; s.power = power; var g := v * 0.3 + push * 0.8; var k := power
	for m: ShaderMaterial in [s.mm, s.am]: m.set_shader_parameter("core", Vector4(p.x, p.y, p.z, t)); m.set_shader_parameter("floor_y", s.floor_y)
	for n: MeshInstance3D in [s.mix, s.add]: n.position = p   # (only for the culling: the shaders put everything where it is in the world)
	for i in PUFFS:   # the ball of fire: the inner ones hottest, the outer ones thrown furthest and first to go dark
		var u := float(i) / PUFFS; var d := _dir(); d.y = absf(d.y) * 0.9 - 0.1 if low else d.y * 0.85 + 0.12; var out := lerpf(1.0, 4.6, sqrt(u)) * k
		puff(s, i, p + d * 0.10, t + 0.012 * u, d * out + g, rng.randf_range(0.6, 0.95) + 0.35 * (1.0 - u), 0.34 * k, rng.randf_range(0.80, 1.20) * k * lerpf(1.15, 0.8, u), rng.randf_range(1.3, 1.55) * lerpf(1.12, 0.85, u), 6.0, 1.5, 0.95, 0.055, 1.0, 2.4)
	for i in SMOKE:   # what is left of it: thick dark smoke that rolls up and thins out
		var d := _dir(); d.y = absf(d.y) * 0.8 + 0.15
		puff(s, PUFFS + i, p + d * 0.18 * k, t + rng.randf_range(0.04, 0.16), d * rng.randf_range(0.6, 1.7) * k + g * 0.7, rng.randf_range(1.5, 2.5), 0.5 * k, rng.randf_range(1.5, 2.2) * k, rng.randf_range(0.35, 0.6), 2.4, rng.randf_range(0.35, 0.8), 0.62, 0.075, 1.25)
	for i in FLAMES:
		if low:   # the wreck burns a moment longer on the floor
			var a := rng.randf() * TAU; var b := t + 0.22 + 0.17 * i + rng.randf() * 0.1; var q := Vector3(p.x + cos(a) * 0.16, s.floor_y + 0.10, p.z + sin(a) * 0.16); var w := lerpf(0.30, 0.15, float(i) / FLAMES)
			puff(s, PUFFS + SMOKE + i, q + Vector3(0, w * 0.35, 0), b, Vector3(0, 0.35, 0) + _dir() * 0.10, rng.randf_range(0.42, 0.66), w, w * 1.5, rng.randf_range(0.95, 1.2), 1.0, 2.6, 0.85, 0.05, 1.3, 1.6, Vector3(0, w * rng.randf_range(0.35, 0.65), 0))
		else:   # in the air: tongues of fire flung out ahead of the smoke
			var d := (_dir() + push * 0.3).normalized(); puff(s, PUFFS + SMOKE + i, p + d * 0.12, t + 0.01, d * rng.randf_range(4.6, 7.0) * k + g, rng.randf_range(0.30, 0.55), 0.16 * k, 0.46 * k, 1.3, 6.0, -1.0, 0.9, 0.05, 1.2, 3.0, d * rng.randf_range(0.10, 0.24) * k)
	for i in SPARKS:   # white-hot bits of it: they streak out, fall, bounce off the floor and go out
		var d := _dir(); if low: d.y = absf(d.y)
		var sp := rng.randf_range(2.5, 15.0) * k; sp *= sp / (15.0 * k) * 0.55 + 0.6
		spark(s, i, 0, p + d * 0.08, t + rng.randf() * 0.02, d * sp + g + Vector3(0, 1.1, 0), rng.randf_range(0.3, 1.15), rng.randf_range(0.0045, 0.0095), 0.0, 1.7, 9.8, (BLUE if i % 5 == 0 else (HOT if i % 5 < 3 else ORANGE)) * rng.randf_range(0.8, 1.5))
	for i in EMBERS:   # slower ones that glow a while
		var d := _dir(); d.y = absf(d.y); spark(s, SPARKS + i, 1, p + d * 0.12, t + 0.03, d * rng.randf_range(1.0, 4.2) * k + g + Vector3(0, 1.4, 0), rng.randf_range(0.8, 2.0), rng.randf_range(0.022, 0.045), 0.0, 1.1, 7.0, ORANGE * rng.randf_range(0.8, 1.3))
	var o := SPARKS + EMBERS
	spark(s, o, 2, p, t, g, 0.12, 1.6 * k, 2.4 * k, 3.0, 0.0, Vector3(1.0, 0.90, 0.74) * 1.5); spark(s, o + 1, 3, p, t, g, 0.09, 2.4 * k, 3.4 * k, 3.0, 0.0, Vector3(1.0, 0.92, 0.82) * 1.5)
	spark(s, o + 2, 4, p, t + 0.01, Vector3.ZERO, 0.17, 0.5 * k, 3.6 * k, 1.0, 0.0, Vector3(0.55, 0.74, 1.0)); spark(s, o + 3, 2, p, t + 0.03, g + Vector3(0, 0.6, 0), 0.75, 2.2 * k, 3.4 * k, 3.0, 0.0, Vector3(1.0, 0.42, 0.12) * 0.42)
	if low: mark(Vector3(p.x, s.floor_y, p.z), rng.randf_range(0.62, 0.85) * k)

## a scorch on the floor: black, embers in it at first, gone after SCORCH_T s
func mark(p: Vector3, r: float) -> void:
	for q in [Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r)]:   # (not where it would hang over an edge)
		if absf(Phys.ground_at(p.x + q.x * 0.8, p.y + 0.3, p.z + q.y * 0.8, 0.02) - p.y) > 0.03: return
	_scorch()
	scorches += 1; sc_img.set_pixel(0, sc_n % SCORCH, Color(p.x, p.y + 0.012 + 0.0006 * (sc_n % 7), p.z, clock + 0.02)); sc_img.set_pixel(1, sc_n % SCORCH, Color(r, rng.randf() * TAU, rng.randf(), rng.randf())); sc_n += 1; sc_tex.update(sc_img); sc_until = clock + SCORCH_T
func _scorch() -> void:
	if scorch == null:
		sc_img = Image.create(2, SCORCH, false, Image.FORMAT_RGBAF); sc_tex = ImageTexture.create_from_image(sc_img); sc_mat = ShaderMaterial.new(); sc_mat.shader = shader("scorch"); sc_mat.set_shader_parameter("data", sc_tex)
		scorch = _quads(SCORCH, sc_mat, AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)), -20.0)

## each frame (Robots.tick)
func step(dt: float) -> void:
	clock += dt; var lit := []
	for s in shots:
		if not s.on: continue
		s.now += dt
		if s.now > maxf(s.until, s.hold) and warm_n <= 0: s.on = false; s.mix.visible = false; s.add.visible = false; s.light.visible = false; continue
		if s.m_new: s.mi.set_data(6, MIX, false, Image.FORMAT_RGBAF, s.md.to_byte_array()); s.mt.update(s.mi); s.m_new = false
		if s.a_new: s.ai.set_data(4, ADD, false, Image.FORMAT_RGBAF, s.ad.to_byte_array()); s.at.update(s.ai); s.a_new = false
		s.mm.set_shader_parameter("now", s.now); s.am.set_shader_parameter("now", s.now); var a := s.now - s.boom_t
		if s.boom_t >= 0.0 and a < 0.9: lit.push_back([glow(a) * s.power, s])
		elif warm_n <= 0: s.light.visible = false
	if lit.size() > lights: lit.sort_custom(func(x, y): return x[0] > y[0])
	for i in lit.size():
		var s: Shot = lit[i][1]; var on := i < lights; s.light.visible = on
		if on: var a := s.now - s.boom_t; var c: Vector4 = s.mm.get_shader_parameter("core"); s.light.position = Vector3(c.x, maxf(c.y, s.floor_y + 0.5) + 0.25 * a, c.z); s.light.light_energy = float(lit[i][0]); s.light.light_color = Color(1.0, lerpf(0.86, 0.50, minf(1.0, a * 6.0)), lerpf(0.66, 0.20, minf(1.0, a * 6.0)))
	if scorch != null: scorch.visible = clock < sc_until or warm_n > 0; if scorch.visible: sc_mat.set_shader_parameter("now", clock)
	if warm_n > 0: warm_n -= 1
## how bright its light is, a seconds after it went up: the flash, then the fire's flicker
static func glow(a: float) -> float:
	return 11.0 * exp(-a / 0.055) + 3.4 * exp(-a / 0.26) * (0.82 + 0.18 * sin(a * 61.0) * sin(a * 37.0 + 1.0))

func clear() -> void:
	for s in shots: s.on = false; s.until = -1.0; s.mix.visible = false; s.add.visible = false; s.light.visible = false
	if scorch != null: sc_img.fill(Color(0, 0, 0, -1000.0)); sc_tex.update(sc_img); sc_until = -1.0; scorch.visible = false
	warm_n = 0

## everything drawn for the stage's first frames with nothing in it (as FxLayer.warm): its shaders ready before the first shot
func warm(at: Vector3) -> void:
	while shots.size() < POOL: shots.push_back(_make())
	var s := take(at, at.y - 1.0, [-1e4, -1e4, 1e4, 1e4]); s.hold = 0.4; warm_n = Fx.WARM_FRAMES; _scorch(); s.light.visible = true; s.light.light_energy = 0.001; s.light.position = at

# =====================================================================================================================
static var _shaders := {}
static func shader(kind: String) -> Shader:
	if not _shaders.has(kind):
		var add := kind == "add"; var defs := "#define %s\n" % kind.to_upper() + ("#define SHOWN_ADD\n" if add else "")
		var sh := Shader.new(); sh.code = SHADER.replace("$BLEND", "blend_add" if add else "blend_mix").replace("$DEFS", defs).replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$SHOWN", Gfx.SHOWN_GLSL); _shaders[kind] = sh
	return _shaders[kind]

const SHADER := """
shader_type spatial;
render_mode unshaded, $BLEND, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
$DEFS
uniform sampler2D data : filter_nearest, repeat_disable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;   // (RaceArt.noise_tex: ridges, cells, clouds, cracks)
uniform float now = 0.0;
uniform float floor_y = 0.0;
uniform vec4 room = vec4(-1e4, -1e4, 1e4, 1e4);   // the walls round it (x0, z0, x1, z1): none of it shows through them
uniform vec4 core = vec4(0.0, 0.0, 0.0, 1e3);     // where it went up, and when
$ALBEDO
$SHOWN
varying vec2 q; varying float k; varying float age; varying vec4 a0; varying vec4 a1; varying vec3 wp; varying vec3 lamp; varying float near; varying float cool; varying float asp;
vec4 dat(int slot, int i) { return texelFetch(data, ivec2(i, slot), 0); }
// where a thing let go at p with velocity v is t seconds on, slowed by its drag d and pulled down by g
vec3 fall(vec3 p, vec3 v, float d, float g, float t) { float e = (1.0 - exp(-d * t)) / d; return p + v * e - vec3(0.0, g * (t - e) / d, 0.0); }
#ifdef ADD
// ...bouncing off the floor
vec3 bounce(vec3 p, vec3 v, float d, float g, float t) {
	float fl = floor_y + 0.012;
	for (int i = 0; i < 3; i++) {
		vec3 e = fall(p, v, d, g, t); if (e.y >= fl || p.y < fl - 0.5) return e;
		float a = 0.0; float b = t; for (int j = 0; j < 9; j++) { float m = (a + b) * 0.5; if (fall(p, v, d, g, m).y > fl) a = m; else b = m; }
		float dk = exp(-d * a); vec3 w = v * dk - vec3(0.0, g / d * (1.0 - dk), 0.0); p = fall(p, v, d, g, a); p.y = fl + 0.002; v = vec3(w.x * 0.62, abs(w.y) * 0.40, w.z * 0.62); t -= a;
	}
	return vec3(p.x + v.x * (1.0 - exp(-4.0 * t)) * 0.25, fl, p.z + v.z * (1.0 - exp(-4.0 * t)) * 0.25);
}
#endif
void vertex() {
	int slot = int(VERTEX.x + 0.5); int corner = int(VERTEX.z + 0.5); q = vec2((corner == 1 || corner == 2) ? 1.0 : -1.0, corner >= 2 ? 1.0 : -1.0);
	vec4 d0 = dat(slot, 0); vec4 d1 = dat(slot, 1); vec3 eye = INV_VIEW_MATRIX[3].xyz; vec3 bx = INV_VIEW_MATRIX[0].xyz; vec3 by = INV_VIEW_MATRIX[1].xyz;
	age = now - d0.w; bool live; near = 1.0; cool = 0.0; asp = 1.0; lamp = vec3(0.0, 1.0, 0.0);
#ifdef MIX
	vec4 d2 = dat(slot, 2); a0 = dat(slot, 3); a1 = dat(slot, 4); vec4 d5 = dat(slot, 5); cool = d5.x; k = age / max(d1.w, 1e-4); live = age >= 0.0 && k < 1.0 && d1.w > 0.0; k = clamp(k, 0.0, 1.0); float t = max(age, 0.0);
	float w = mix(d2.x, d2.y, 1.0 - pow(1.0 - k, 2.4)) * 0.5; vec3 p = fall(d0.xyz, d1.xyz, a0.y, -a0.z, t); p.y = max(p.y, floor_y + w * 0.42);
	float tn = d2.z + d2.w * (1.0 - exp(-1.6 * t)) * 1.4; float c = cos(tn); float s = sin(tn); vec3 hx = bx * c + by * s; vec3 hy = by * c - bx * s; float lw = w;
	if (dot(d5.yzw, d5.yzw) > 1e-6) { vec2 al = vec2(dot(d5.yzw, bx), dot(d5.yzw, by)); float l = length(al); if (l > 1e-4) { al /= l; hx = bx * al.x + by * al.y; hy = by * al.x - bx * al.y; lw = w + l; asp = lw / w; } }
	lamp = vec3(dot(vec3(0.0, 1.0, 0.0), hx), dot(vec3(0.0, 1.0, 0.0), hy), dot(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));   // (which way is up, on the puff)
	float de = distance(eye, p); near = smoothstep(0.15, 0.4 + w * 1.2, de); wp = p + hx * (q.x * lw) + hy * (q.y * w);
#endif
#ifdef SCORCH
	a0 = d1; k = clamp(age / 22.0, 0.0, 1.0); live = age >= 0.0 && k < 1.0 && d1.x > 0.0; float c = cos(d1.y); float s = sin(d1.y); vec2 f = vec2(q.x * c - q.y * s, q.x * s + q.y * c) * d1.x; wp = d0.xyz + vec3(f.x, 0.0, f.y);
#endif
#ifdef ADD
	vec4 d2 = dat(slot, 2); a0 = dat(slot, 3); a1 = vec4(0.0); k = age / max(d1.w, 1e-4); live = age >= 0.0 && k < 1.0 && d1.w > 0.0; k = clamp(k, 0.0, 1.0); float t = max(age, 0.0); int kind = int(floor(a0.w)); float px = 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	if (kind == 0) {   // a streak: from where it was a moment ago to where it is
		vec3 h = bounce(d0.xyz, d1.xyz, d2.z, d2.w, t); vec3 b = bounce(d0.xyz, d1.xyz, d2.z, d2.w, max(0.0, t - 0.034)); vec3 al = h - b; float de = distance(eye, h); float w = max(d2.x * (1.0 - 0.5 * k), de * px * 1.05);
		vec3 side = cross(al, eye - h); side = dot(side, side) > 1e-12 ? normalize(side) : bx; vec3 tip = dot(al, al) > 1e-10 ? normalize(al) : by; wp = (q.y < 0.0 ? b - tip * w : h + tip * w) + side * q.x * w * 1.6; near = smoothstep(0.2, 0.9, de) * min(1.0, d2.x / (de * px * 1.05) + 0.55);
	} else if (kind == 1) { vec3 h = bounce(d0.xyz, d1.xyz, d2.z, d2.w, t); float de = distance(eye, h); float w = max(d2.x, de * px * 2.4); wp = h + (bx * q.x + by * q.y) * w; near = smoothstep(0.2, 0.9, de); }
	else if (kind == 5) {   // an arc, end to end
		vec3 al = d1.xyz; vec3 side = cross(al, eye - d0.xyz); side = dot(side, side) > 1e-12 ? normalize(side) : bx; wp = d0.xyz + al * (q.x * 0.5 + 0.5) + side * q.y * d2.x; near = clamp(0.012 / max(distance(eye, d0.xyz) * px, 1e-4), 0.0, 1.0); a1.x = max(distance(eye, d0.xyz) * px / d2.x, 0.02);
	} else { float w = mix(d2.x, d2.y, 1.0 - pow(1.0 - k, 2.2)) * 0.5; vec3 h = fall(d0.xyz, d1.xyz, d2.z, d2.w, t); vec3 to = normalize(eye - h); wp = h + to * min(0.35, distance(eye, h) * 0.4) + (bx * q.x + by * q.y) * w; }   // (a light: a little to your side of it)
#endif
	VERTEX = live ? (VIEW_MATRIX * vec4(wp, 1.0)).xyz : vec3(0.0, 0.0, 2.0);
}
// the fire's colour by how hot it is: dark red, orange, yellow, white
vec3 fire(float x) {
	vec3 c = mix(vec3(0.0), vec3(0.55, 0.055, 0.004), smoothstep(0.10, 0.34, x)); c = mix(c, vec3(2.1, 0.52, 0.05), smoothstep(0.30, 0.58, x));
	c = mix(c, vec3(4.6, 2.2, 0.50), smoothstep(0.55, 0.92, x)); return mix(c, vec3(8.0, 6.4, 3.9), smoothstep(0.90, 1.35, x));
}
void fragment() {
	vec3 c = vec3(0.0); float a = 0.0; vec2 uq = vec2(q.x * asp, q.y); vec2 cq = vec2(sign(q.x) * max(abs(q.x) * asp - asp + 1.0, 0.0), q.y); float r = length(cq);
#ifdef MIX
	if (r > 1.0) discard;
	// its shape: a ball with clouds of two sizes eaten out of it, more as it ages; the big ones turn the small ones over. Once its fire is out
	// it is smoke, which has no edge to be eaten back: it spreads and thins, the small clouds in it running together
	float hot = a0.x * (0.42 * exp(-age * 15.0) + 0.58 * exp(-age * cool)) * (1.0 - 0.35 * k); float thin = (1.0 - clamp(hot * 2.2, 0.0, 1.0)) * smoothstep(0.08, 0.75, k);
	// (lick: what burns on the floor, tongues that lick upward out of one another, narrow at the top and coolest there)
	float lick = smoothstep(2.0, 2.5, a0.z); float high = dot(uq, lamp.xy); vec2 up2 = lamp.xy * age * lick; if (lick > 0.0) { vec2 side = (cq - lamp.xy * dot(cq, lamp.xy)) * (1.0 + 0.9 * lick * smoothstep(-asp, asp, high)); r = length(vec2(length(side), dot(cq, lamp.xy))); if (r > 1.0) discard; }
	vec4 n1 = texture(noise, uq * mix(vec2(0.155), vec2(0.10, 0.17), lick) + a1.xy + vec2(0.0, age * 0.045) - up2 * 0.55); vec4 n2 = texture(noise, uq * mix(vec2(0.43), vec2(0.20, 0.40), lick) + a1.yx * 1.7 + (n1.rb - 0.5) * 0.22 - vec2(0.0, age * 0.09) - up2 * 1.2);
	float f = mix(n1.b * 0.58 + n2.b * 0.42, n1.b * 0.74 + n2.b * 0.26, thin); float ball = 1.0 - r * r; float eat = mix(0.16, 1.0, pow(k, 1.15));
	float body = ball * 1.35 + (f - 0.5) * 2.1 * a1.w * (1.0 - 0.3 * thin) - eat * mix(0.98, 0.72, thin) - 0.05; float den = smoothstep(0.0, mix(0.34, 0.62, k) + thin * 1.05, body);
	float soft = smoothstep(floor_y - 0.03, floor_y + 0.20, wp.y) * smoothstep(0.0, 0.25, min(min(wp.x - room.x, room.z - wp.x), min(wp.z - room.y, room.w - wp.z)));
	a = den * a0.w * near * soft * smoothstep(0.0, 0.03, age + 0.012) * (1.0 - smoothstep(mix(0.72, 0.42, thin), 1.0, k)); if (a < 0.004) discard;
	// the smoke: lit from above by the ship's lamps, from within by the fire while it burns
	vec3 n = normalize(vec3(cq + (vec2(n2.r, n2.g) - 0.5) * 0.9, sqrt(max(1.0 - r * r, 0.0)) + 0.15)); float up = dot(n, lamp) * 0.5 + 0.5; vec3 to = core.xyz - wp; float ca = now - core.w;
	vec3 inner = ca > 0.0 ? vec3(2.6, 0.80, 0.16) * exp(-ca * 5.0) / (0.12 + dot(to, to) * 1.6) : vec3(0.0);
	c = vec3(a1.z) * (vec3(0.74, 0.90, 1.12) * mix(0.22, 1.5, up * up) * mix(0.7, 1.15, f) + inner * 0.6);
	// ...the fire in it: hottest where it is thickest, breaking up into cracks as it goes out
	float x = hot * mix(0.46 + 0.66 * clamp(body, 0.0, 1.0) + (n2.r - 0.42) * 0.55 + (n1.b - 0.5) * 0.7, 0.50 + 0.78 * clamp(body, 0.0, 1.1) + (f - 0.5) * 1.0 - 0.32 * high / asp, lick);
	c += fire(x) * smoothstep(0.0, 0.5, den);
#endif
#ifdef SCORCH
	vec4 n1 = texture(noise, wp.xz * 0.55 + a0.zw); vec4 n2 = texture(noise, wp.xz * 1.9 + a0.wz); float e = r + (n1.b - 0.5) * 0.7 + (n2.b - 0.5) * 0.35; float th = atan(q.y, q.x); e += (texture(noise, vec2(th * 0.955, a0.z)).r - 0.4) * 0.35;
	a = (1.0 - smoothstep(0.12, 0.98, e)) * 0.90 * (1.0 - smoothstep(0.75, 1.0, k)) * (1.0 - smoothstep(0.92, 1.0, r)); if (a < 0.004) discard;
	float h = exp(-age * 1.3) * smoothstep(0.62, 1.0, n2.r * 0.72 + n1.g * 0.55) * (1.0 - smoothstep(0.20, 0.62, e)); c = vec3(0.004, 0.0042, 0.005) + fire(h * 0.95);
#endif
#ifdef ADD
	int kind = int(floor(a0.w)); float sd = fract(a0.w) * 2.0;
	if (kind == 0) { float w = exp(-q.x * q.x * 5.0); a = w * mix(0.12, 1.0, smoothstep(-1.0, 0.9, q.y)) * smoothstep(1.0, 0.8, q.y) * (1.0 - k * k) * near; float x = 1.0 - k; float y = q.y * 0.5 + 0.5; c = mix(a0.rgb * vec3(1.3, 0.50, 0.22), a0.rgb * 2.1 + 0.12, x * y * y) * (0.75 + 0.25 * sin(age * 90.0 + sd * 40.0)); }
	else if (kind == 1) { float g = max(1.0 - r, 0.0); a = g * g * (1.0 - k) * near; c = mix(vec3(0.7, 0.07, 0.01), a0.rgb * 2.4, (1.0 - k) * (0.7 + 0.3 * sin(age * 21.0 + sd * 30.0))); }
	else if (kind == 2) { float g = max(1.0 - r, 0.0); a = min(1.0, g * g * g * 1.5) * pow(1.0 - k, 1.7); c = a0.rgb * (0.5 + 4.0 * g * g); }
	else if (kind == 3) { float th = atan(q.y, q.x) / 6.2832; float ray = texture(noise, vec2(th * 2.0 + sd, sd * 3.1)).r; ray = ray * ray * 1.6; float g = max(1.0 - r / (0.18 + ray), 0.0); a = min(1.0, g * g * 1.3) * pow(1.0 - k, 1.4); c = a0.rgb * 1.6; }
	else if (kind == 4) { float e = (r - 0.86) / mix(0.022, 0.07, k); a = (exp(-e * e) + 0.12 * smoothstep(0.3, 0.86, r) * step(r, 0.86)) * pow(1.0 - k, 1.6) * 0.17; c = a0.rgb; }
	else {   // the arc: a jagged line that will not keep still
		float x = q.x * 0.5 + 0.5; float ft = floor(age * 60.0) * 0.137; float j = (texture(noise, vec2(x * 0.55 + sd * 5.0 + ft, sd + ft)).b - 0.5) * 1.5 + (texture(noise, vec2(x * 2.3 - ft, sd * 2.0 + ft)).b - 0.5) * 0.55; float e = abs(q.y - j * sin(x * 3.1416)); float w = a1.x;
		a = (exp(-e * e / (w * w * 1.2)) + 0.26 * exp(-e * 7.0)) * smoothstep(0.0, 0.06, x) * smoothstep(1.0, 0.94, x) * smoothstep(1.0, 0.8, abs(q.y)) * near * step(0.25, fract(age * 23.0 + sd)); c = a0.rgb * 2.2;
	}
	if (kind >= 2) a *= smoothstep(floor_y - 0.02, floor_y + 0.35, wp.y);
	if (a < 0.003) discard;
#endif
	a = clamp(a, 0.0, 1.0);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(c); ALPHA = a;
#else
#ifdef SHOWN_ADD
	// (the flash and the glow lie over the fire, not over what is behind it: worked out over the lamp, the lit pipe or the black wreck that the
	// fire has covered, the light they add would draw those through it. There they add their own light as it is, which keeps the fire's colour,
	// a lot of it at first and next to none once there is smoke to light)
	vec3 B = min(sh_under(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX), vec3(0.5)); float over = 0.0;
	if (kind >= 2 && kind <= 4) { vec3 ey = INV_VIEW_MATRIX[3].xyz; float fd = length(cross(core.xyz - ey, normalize(wp - ey))); float fr = 0.2 + 1.1 * (1.0 - exp(-6.0 * max(now - core.w, 0.0))); over = 1.0 - smoothstep(fr * 0.7, fr * 1.15, fd); }
	ALBEDO = mix(sh_unshow(min(B + sh_show(c) * a, vec3(1.0))) - sh_unshow(B), c * a * 3.0 * exp(-5.5 * age), over); ALPHA = 1.0;
#else
	vec4 s = shown(sh_show(c), a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	// (bright fire over the dark takes next to no alpha to show as it should, over a lamp a lot: two dozen puffs over one another then cover the
	// one and not the other, and the pipe behind them shows as a paler band. Where a puff is thick and bright it covers as much as it is thick)
	// (...and smoke is its own grey: a dozen puffs of it, each a little less blue to go with the blue floor under them all, came out olive)
	s.a = max(s.a, a * smoothstep(0.0, 0.5, a) * smoothstep(0.25, 1.2, max(c.r, c.g))); ALBEDO = mix(c, s.rgb, smoothstep(0.08, 0.5, max(c.r, c.g))); ALPHA = s.a;
#endif
#endif
}
"""
