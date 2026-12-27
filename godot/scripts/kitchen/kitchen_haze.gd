class_name KitchenHaze
extends RefCounted
## What hangs in the kitchen's air and lies on its floor (1.101.0): steam, smoke, tongues of fire, the pepper pots' clouds and
## the penguins' ice. The puffs are one MultiMesh of soft churning blots that face you (one draw for all of them, each lit
## by the room), the flames another (added), the ice a third, flat on the floor: nothing is made or freed in a fight.
## A pepper cloud makes you sneeze while your head is in it (your view jumps and your aim opens out), and goes off with a
## bang the moment fire touches it: the flamethrower's, a burning toy's or a fireball's; the water gun washes it down.
## Ice: your feet hardly grip it; the flamethrower thaws it

const PUFFS := 340; const FLAMES := 160; const ICES := 90
const CLOUD := {"r": 3.0, "puffs": 18, "first": 0.7, "every": 1.7}   # a pepper cloud: how wide, how long, your first sneeze in it, then one every ... s
const BOOM := {"r": 4.8, "dmg": 240.0, "you": 26.0}   # ...going off: what it does to the toys in reach, and to you
const ICE := {"r": 1.0, "life": 11.0, "fade": 2.0, "grip": 0.11}   # a patch of ice: its size, how long, how much of your feet's grip is left on it

static var root: Node3D = null
static var _pm: MultiMesh = null; static var _fm: MultiMesh = null; static var _im: MultiMesh = null
static var _p: Array = []         # the puffs: each [p, v, age, life, s0, s1, col, rot, rot_v, seed, grav, drag, grp, in]
static var _f: Array = []         # the flames: each [p, v, age, life, size, rot, seed]
static var ice: Array = []        # the patches: each {p, r, t, seed}
static var clouds: Array = []     # the pepper clouds: each {id, p, r, t, life, lit (s to its bang, or -1)}
static var _ids := 0
static var _ice_dirty := false
static var _in_t := 0.0           # how long your head has been in pepper
static var _next := 0.0
static var sneezes := 0

static func clear() -> void:
	_p.clear(); _f.clear(); ice.clear(); clouds.clear(); _in_t = 0.0; _next = 0.0; sneezes = 0; _ice_dirty = false
	if root != null and is_instance_valid(root): root.queue_free()
	root = null; _pm = null; _fm = null; _im = null

static func _r(a: float, b: float) -> float: return KitchenFoes.fx_rng.randf_range(a, b)

# ---------------- how they are drawn ----------------
const PUFF := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec4 pc; varying vec3 sd; varying float vd;
%s
void vertex() {
	vec3 c = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; float s = INSTANCE_CUSTOM.x; float th = INSTANCE_CUSTOM.y;
	vec2 q = VERTEX.xy * s; c.xy += vec2(q.x * cos(th) - q.y * sin(th), q.x * sin(th) + q.y * cos(th));
	VERTEX = c; NORMAL = vec3(0.0, 0.0, 1.0); pc = COLOR; sd = vec3(INSTANCE_CUSTOM.z, th, INSTANCE_CUSTOM.w); vd = -c.z;
}
void fragment() {
	vec2 q = (UV - 0.5) * 2.0; float r = length(q);
	float n1 = texture(noise_tex, UV * 0.42 + vec2(sd.x * 7.13, sd.x * 3.71) + vec2(TIME * 0.02, 0.0)).b;
	float n2 = texture(noise_tex, UV * 1.05 + vec2(sd.x * 2.9, sd.x * 5.3) - vec2(0.0, TIME * 0.03)).b;
	float dens = smoothstep(1.0, 0.25, r + (n1 - 0.5) * 0.9 + (n2 - 0.5) * 0.35);
	float a = dens * pc.a * smoothstep(0.4, 2.2, vd);
	if (a < 0.004) discard;
	vec2 qs = vec2(q.x * cos(sd.y) - q.y * sin(sd.y), q.x * sin(sd.y) + q.y * cos(sd.y)); float rr = min(r, 1.0);
	NORMAL = normalize(vec3(qs * 0.9, sqrt(1.0 - rr * rr) + 0.35));
	vec3 c = pow(pc.rgb, vec3(2.2)) * (0.86 + 0.14 * n2);
	float grain = step(0.86, texture(noise_tex, UV * 5.5 + vec2(sd.x * 3.0, sd.x)).g) * sd.z;   // (pepper: black grains in it)
	c = mix(c, c * 0.25, grain);
	ALBEDO = albedo_of(c); EMISSION = albedo_of(c * 0.24); ALPHA = min(1.0, a * (1.0 + grain));
}
"""
const FLAME := """
shader_type spatial;
render_mode unshaded, blend_add, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 sd; varying float vd;
void vertex() {
	vec3 c = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; float s = INSTANCE_CUSTOM.x; float th = INSTANCE_CUSTOM.y;
	vec2 q = VERTEX.xy * s; c.xy += vec2(q.x * cos(th) - q.y * sin(th), q.x * sin(th) + q.y * cos(th));
	VERTEX = c; sd = vec3(INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.w, th); vd = -c.z;
}
void fragment() {
	vec2 q = (UV - 0.5) * 2.0; float r = length(q); float age = sd.y;
	float n = texture(noise_tex, UV * 0.8 + vec2(sd.x * 5.1, sd.x * 2.3) + vec2(0.0, TIME * 0.9)).b;
	float d = smoothstep(1.0, 0.1, r + (n - 0.5) * (0.7 + 0.8 * age)) * (1.0 - age) * smoothstep(0.3, 1.2, vd);
	vec3 hot = mix(vec3(1.0, 0.78, 0.3), vec3(1.0, 0.26, 0.04), clamp(age * 1.5 + (1.0 - d) * 0.7, 0.0, 1.0));
	ALBEDO = hot * d * 0.9;
}
"""
const FROST := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec4 pc; varying float sd;
%s
void vertex() { pc = COLOR; sd = INSTANCE_CUSTOM.x; }
void fragment() {
	vec2 q = (UV - 0.5) * 2.0; float r = length(q);
	float n = texture(noise_tex, UV * 0.55 + vec2(sd * 3.7, sd * 1.9)).b; float f = texture(noise_tex, UV * 1.3 + vec2(sd, sd * 2.0)).a;
	float edge = smoothstep(1.0, 0.72, r + (n - 0.5) * 0.7); if (edge * pc.a < 0.01) discard;
	float crack = smoothstep(0.1, 0.0, f) * 0.7;
	vec3 c = mix(vec3(0.26, 0.58, 0.82), vec3(0.74, 0.9, 1.0), clamp(n * 1.2 + crack + smoothstep(0.55, 0.95, r) * 0.5, 0.0, 1.0));
	ALBEDO = albedo_of(c); METALLIC = 0.0; ROUGHNESS = 0.08 + 0.2 * n; SPECULAR = 0.7; EMISSION = albedo_of(c * 0.12);
	ALPHA = edge * pc.a * (0.5 + 0.3 * crack + 0.18 * n);
}
"""
static func _mat(code: String, prio := 0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Gfx.shader(code); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.render_priority = prio; return m
static func _multi(n: int, mesh: Mesh, m: Material) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = n; mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-75, -2, -75), Vector3(150, 60, 150)); root.add_child(mi); return mm
static func _ready() -> bool:
	if root != null and is_instance_valid(root): return true
	if KitchenFoes.tf == null or KitchenFoes.tf.en == null: return false
	root = Node3D.new(); root.name = "KitchenHaze"; KitchenFoes.tf.en.add_child(root)
	var q := QuadMesh.new(); q.size = Vector2.ONE
	_pm = _multi(PUFFS, q, _mat(PUFF % Gfx.ALBEDO_GLSL, 1)); _fm = _multi(FLAMES, q, _mat(FLAME, 2))
	_im = _multi(ICES, PlaneMesh.new(), _mat(FROST % Gfx.ALBEDO_GLSL, -1))   # (a plane two metres across: scaled by its radius)
	return true
static func warm() -> void: _ready()

# ---------------- what the kinds ask for ----------------
## a puff of steam, smoke, dust or pepper: from s0 to s1 metres across over its life, col its colour and how thick; it rises
## by -grav, slows by drag; grp: a cloud's own (going with it); grain: black grains in it
static func puff(at: Vector3, vel: Vector3, life: float, s0: float, s1: float, col: Color, grav := 0.0, drag := 1.6, grp := -1, grain := 0.0) -> void:
	if not _ready(): return
	if _p.size() >= PUFFS: _p.pop_front()
	_p.push_back([at, vel, 0.0, maxf(life, 0.05), s0, s1, col, _r(0.0, TAU), _r(-0.6, 0.6), _r(0.0, 1.0), grav, drag, grp, 0.12, grain])
## steam from a spout: n puffs along `dir` at sp m/s
static func steam(at: Vector3, dir: Vector3, sp: float, n := 1, size := 1.0, thick := 0.5) -> void:
	for i in n: puff(at + dir * _r(0.0, 0.3), dir * sp * _r(0.7, 1.15) + Vector3(_r(-0.5, 0.5), _r(-0.1, 0.6), _r(-0.5, 0.5)) * (0.3 + sp * 0.07), _r(0.5, 0.95), 0.28 * size, 1.5 * size, Color(0.96, 0.97, 0.99, thick), -1.6, 1.9)
## a tongue of fire
static func flame(at: Vector3, vel: Vector3, size := 0.5, life := 0.4) -> void:
	if not _ready(): return
	if _f.size() >= FLAMES: _f.pop_front()
	_f.push_back([at + Vector3(_r(-0.08, 0.08), _r(-0.08, 0.08), _r(-0.08, 0.08)), vel, 0.0, life * _r(0.7, 1.3), size * _r(0.75, 1.3), _r(0.0, TAU), _r(0.0, 1.0)])

## a patch of ice on what is under `at` (a penguin has gone over it); near one that is there already, that one is made fresh
static func freeze(at: Vector3, r := 1.0) -> void:
	if not _ready(): return
	for q: Dictionary in ice:
		if absf((q.p as Vector3).y - at.y) < 0.3 and Vector2((q.p as Vector3).x - at.x, (q.p as Vector3).z - at.z).length() < r * 0.75: q.t = minf(float(q.t), 0.4); return
	if ice.size() >= ICES: ice.pop_front()
	ice.push_back({"p": Vector3(at.x, Phys.ground_at(at.x, at.y + 0.3, at.z, 0.05), at.z), "r": r * _r(0.9, 1.2), "t": 0.0, "seed": _r(0.0, 1.0)}); _ice_dirty = true; KitchenFoes.note("ice")
static func on_ice(p: Vector3) -> bool:
	for q: Dictionary in ice:
		var c: Vector3 = q.p
		if absf(p.y - c.y) < 0.25 and Vector2(p.x - c.x, p.z - c.z).length_squared() < float(q.r) * float(q.r) * 0.8 and float(q.t) < ICE.life - ICE.fade * 0.5: return true
	return false
## fire near ice thaws it
static func thaw(at: Vector3, r: float) -> void:
	for q: Dictionary in ice:
		if (q.p as Vector3).distance_to(at) < r + float(q.r): q.t = maxf(float(q.t), ICE.life - ICE.fade)

## a pepper cloud: it hangs where it was shaken, `life` seconds
static func pepper(at: Vector3, r := 3.0, life := 9.0) -> Dictionary:
	if not _ready(): return {}
	_ids += 1; var c := {"id": _ids, "p": at, "r": r, "t": 0.0, "life": life, "lit": -1.0}
	for i in int(CLOUD.puffs):
		var a := 2.399 * i; var u := sqrt((i + 0.5) / float(CLOUD.puffs)); var o := Vector3(cos(a) * u * r * 0.72, _r(-0.35, 0.5) * r * 0.62, sin(a) * u * r * 0.72); var g := _r(0.34, 0.5)
		puff(at + o * 0.25, o * 1.5, life * _r(0.82, 1.0), r * 0.35, r * _r(0.95, 1.25), Color(g * 1.12, g, g * 0.84, 0.6), 0.0, 2.0, _ids, 1.0)
	clouds.push_back(c); KitchenFoes.note("cloud"); return c
static func in_pepper(p: Vector3, more := 0.0) -> bool:
	for c: Dictionary in clouds:
		if float(c.lit) < 0.0 and _inside(c, p, more): return true
	return false
static func _inside(c: Dictionary, p: Vector3, more := 0.0) -> bool:
	var o: Vector3 = p - (c.p as Vector3); return Vector3(o.x, o.y * 1.25, o.z).length() < float(c.r) * minf(1.0, 0.4 + float(c.t) * 2.0) + more
## fire at `at` (reaching r): a pepper cloud there goes off. Whether one did
static func spark(at: Vector3, r := 0.3) -> bool:
	if KitchenFoes.tf != null and KitchenFoes.tf.en.crew != null and not KitchenFoes.tf.en.crew.host: return false   # (협동: a toy's fire lights one on the host's copy, which tells it)
	for c: Dictionary in clouds:
		if float(c.lit) < 0.0 and _inside(c, at, r): c.lit = 0.0; return true
	return false

## a cloud goes off: a ball of fire, the toys in reach hurt (and thrown), you if you stood in it, and the next cloud with it
static func _bang(t: ToyFoes, c: Dictionary) -> void:
	var at: Vector3 = c.p; var id := int(c.id)
	for q: Array in _p:
		if int(q[12]) == id: q[3] = minf(float(q[3]), float(q[2]) + 0.12)
	if t.fx != null: t.fx.explode(at, true, [1.0, 0.62, 0.22]); t.fx.sparks(at, 22, [1.0, 0.7, 0.3], 7.0)
	for i in 20: flame(at + Vector3(_r(-1, 1), _r(-0.5, 0.8), _r(-1, 1)) * float(c.r) * 0.5, Vector3(_r(-5, 5), _r(0.5, 6), _r(-5, 5)), _r(1.2, 2.4), 0.5)
	for i in 9: puff(at + Vector3(_r(-1, 1), _r(0, 0.7), _r(-1, 1)), Vector3(_r(-3, 3), _r(1.5, 4), _r(-3, 3)), _r(1.0, 1.7), 0.8, 2.8, Color(0.26, 0.23, 0.2, 0.42), -0.8)
	LivingFx.sfx("toy_k_dustboom", 1.0, at); LivingFoes.thud(at, 0.7, 20.0); KitchenFoes.note("dust bang")
	if c.has("far"):   # (협동: lit on another's copy, which does the toys their harm, lights the next ones and tells of each: CrewKitchen.bang)
		if c.has("friend"): return   # (by a friend's own fire: that hurts nobody of ours)
	else:
		var was := t.en.cause; t.en.cause = "dust"; yours = c.has("yours"); t.en.splash(at, BOOM.r, BOOM.dmg); t.en.cause = was
		if t.en.crew != null: t.en.crew.own.bang(at, yours)
	var p := t.player
	if p != null and p.hp > 0.0 and (p.pos + Vector3(0, 1, 0)).distance_to(at) < float(c.r) + 1.0 and not p.slip(at): p.hurt(BOOM.you, at, "body", true); if not p.firm: p.launch((p.pos - at) * Vector3(1, 0, 1) * 1.2 + Vector3(0, 4.0, 0))
	if c.has("far"): return
	for o: Dictionary in clouds:
		if o != c and float(o.lit) < 0.0 and (o.p as Vector3).distance_to(at) < float(o.r) + float(c.r):
			o.lit = 0.14
			if c.has("yours"): o.yours = true
static var yours := false   # (협동: whether the one going off was lit by your own fire)

# ---------------- each frame ----------------
static func tick(t: ToyFoes, dt: float) -> void:
	_clouds(t, dt); _slip(t, dt)
	if root == null or not is_instance_valid(root): return
	_puffs(dt); _flames(dt); _ices(dt)

static func _clouds(t: ToyFoes, dt: float) -> void:
	if clouds.is_empty(): _in_t = 0.0; return
	var fire := KitchenFoes.your_fire(); var water := KitchenFoes.your_water()
	for i in range(clouds.size() - 1, -1, -1):
		var c: Dictionary = clouds[i]; c.t = float(c.t) + dt
		if float(c.lit) < 0.0:
			if not fire.is_empty():
				var o: Vector3 = fire[0]; var d: Vector3 = fire[1]; var u := clampf(((c.p as Vector3) - o).dot(d), 0.0, 13.0)
				if _inside(c, o + d * u) and not Phys.raycast_static(o, d, maxf(u - float(c.r), 0.1)): c.lit = 0.05; c.yours = true
			if not water.is_empty():   # (washed down)
				var o: Vector3 = water[0]; var d: Vector3 = water[1]; var u := clampf(((c.p as Vector3) - o).dot(d), 0.0, 20.0)
				if _inside(c, o + d * u):
					_wash(c)
					if t.en.crew != null and not c.has("wet"): c.wet = true; t.en.crew.own.washed(c.p)
			if float(c.lit) < 0.0 and (t.en.crew == null or t.en.crew.host):   # (협동: he tells it, CrewKitchen.bang)
				for e in t.en.list:
					if e.burn_t > 0.0 and e.alive and _inside(c, e.pos + Vector3(0.0, e.H * 0.5, 0.0), 0.3): c.lit = 0.05; break
		if float(c.lit) >= 0.0:
			c.lit = float(c.lit) - dt
			if float(c.lit) <= 0.0: clouds.remove_at(i); _bang(t, c); continue
		if float(c.t) > float(c.life): clouds.remove_at(i)
	var p := t.player
	if p == null or p.hp <= 0.0: return
	if in_pepper(p.pos + Vector3(0.0, Player.EYE, 0.0)):
		if _in_t <= 0.0: _next = CLOUD.first; LivingFx.sfx("toy_k_sniff", 0.6)
		_in_t += dt
		if _in_t >= _next:
			_next = _in_t + float(CLOUD.every) * KitchenFoes.rng.randf_range(0.8, 1.2)
			if not p.resists("재채기"): sneeze(t)
	else: _in_t = maxf(0.0, _in_t - dt * 2.0)

## a jet of water through a cloud: it comes down in half a second
static func _wash(c: Dictionary) -> void:
	c.t = maxf(float(c.t), float(c.life) - 0.35); KitchenFoes.note("washed")
	for q: Array in _p:
		if int(q[12]) == int(c.id): q[3] = minf(float(q[3]), float(q[2]) + _r(0.3, 0.7)); q[1] = (q[1] as Vector3) + Vector3(0.0, -2.4, 0.0)
	LivingFx.sfx_near("toy_k_drip", c.p, 0.6, 0.2)

## water on you: drops on the HUD's glass (Main's word for it is the projectiles', Proj.on_wet. No Callable is kept in a static
## of this file: one of Main's kept there till the game quit broke the engine's memory as it did)
static func wet(t: ToyFoes) -> void:
	if t.en.proj != null and t.en.proj.on_wet.is_valid(): t.en.proj.on_wet.call()

## you sneeze: your head goes back and down, your aim jumps and opens out (간편한 이지모드 화면에서는 화면을 흔들지 않고 조준만 벌어짐)
static func sneeze(t: ToyFoes) -> void:
	sneezes += 1; KitchenFoes.note("sneeze"); LivingFx.sfx("toy_k_achoo", 0.9)
	var p := t.player; var g = t.game.guns if t.game != null else null; var calm: bool = g != null and bool(g.calm)
	var k := 0.0 if calm else p.calm_k
	p.pitch = clampf(p.pitch - _aim(0.10, 0.17) * k, -1.5, 1.5); p.yaw += _aim(-0.13, 0.13) * k
	if not calm: p.shake = maxf(p.shake, 0.4)
	if g != null: g.bloom = maxf(g.bloom, 0.05)
	if p.on_sneeze.is_valid(): p.on_sneeze.call()
	var f := Vector3(-sin(p.yaw), 0.0, -cos(p.yaw))
	for i in 5: puff(p.pos + Vector3(0.0, 1.5, 0.0) + f * 0.7, f * _r(3.0, 5.0) + Vector3(_r(-0.6, 0.6), _r(-0.3, 0.5), _r(-0.6, 0.6)), 0.5, 0.15, 0.6, Color(0.92, 0.95, 1.0, 0.28))
static func _aim(a: float, b: float) -> float: return KitchenFoes.rng.randf_range(a, b)

## your feet on ice (Player.grip): they hardly hold, whichever way you mean to go
static func _slip(t: ToyFoes, _dt: float) -> void:
	var p := t.player
	if p == null: return
	if not ice.is_empty():
		var fire := KitchenFoes.your_fire()
		if not fire.is_empty(): thaw((fire[0] as Vector3) + (fire[1] as Vector3) * (Phys.rh_t if Phys.raycast_static(fire[0], fire[1], 12.0) else 12.0), 1.3)
	p.grip = ICE.grip if (p.grounded and not ice.is_empty() and on_ice(p.pos) and not p.immune()) else 1.0   # (룬 갑주: it holds)

static func _puffs(dt: float) -> void:
	var n := 0; var buf := PackedFloat32Array(); buf.resize(_p.size() * 20)
	var keep: Array = []
	for q: Array in _p:
		q[2] = float(q[2]) + dt
		if float(q[2]) >= float(q[3]): continue
		var v: Vector3 = q[1]; v *= exp(-float(q[11]) * dt); v.y -= float(q[10]) * dt; q[1] = v
		var p: Vector3 = (q[0] as Vector3) + v * dt; q[0] = p; q[7] = float(q[7]) + float(q[8]) * dt
		var u := float(q[2]) / float(q[3]); var s := lerpf(float(q[4]), float(q[5]), 1.0 - pow(1.0 - u, 2.2)); var c: Color = q[6]
		var a := c.a * minf(1.0, float(q[2]) / float(q[13])) * (1.0 - u * u * u) * (1.0 if int(q[12]) >= 0 else 1.0 - u * 0.6)
		var o := n * 20
		buf[o] = 1.0; buf[o + 3] = p.x; buf[o + 5] = 1.0; buf[o + 7] = p.y; buf[o + 10] = 1.0; buf[o + 11] = p.z
		buf[o + 12] = c.r; buf[o + 13] = c.g; buf[o + 14] = c.b; buf[o + 15] = a; buf[o + 16] = s; buf[o + 17] = q[7]; buf[o + 18] = q[9]; buf[o + 19] = q[14]
		n += 1; keep.push_back(q)
	_p = keep; _put(_pm, buf, n)
static func _flames(dt: float) -> void:
	var n := 0; var buf := PackedFloat32Array(); buf.resize(_f.size() * 20); var keep: Array = []
	for q: Array in _f:
		q[2] = float(q[2]) + dt
		if float(q[2]) >= float(q[3]): continue
		var v: Vector3 = q[1]; v *= exp(-2.4 * dt); v.y += 3.2 * dt; q[1] = v
		var p: Vector3 = (q[0] as Vector3) + v * dt; q[0] = p; var u := float(q[2]) / float(q[3]); var o := n * 20
		buf[o] = 1.0; buf[o + 3] = p.x; buf[o + 5] = 1.0; buf[o + 7] = p.y; buf[o + 10] = 1.0; buf[o + 11] = p.z
		buf[o + 12] = 1.0; buf[o + 13] = 1.0; buf[o + 14] = 1.0; buf[o + 15] = 1.0; buf[o + 16] = float(q[4]) * (0.6 + 0.9 * u); buf[o + 17] = float(q[5]) + u; buf[o + 18] = q[6]; buf[o + 19] = u
		n += 1; keep.push_back(q)
	_f = keep; _put(_fm, buf, n)
static func _ices(dt: float) -> void:
	if ice.is_empty() and not _ice_dirty: return
	_ice_dirty = false; var n := 0; var buf := PackedFloat32Array(); buf.resize(ice.size() * 20); var keep: Array = []
	for q: Dictionary in ice:
		q.t = float(q.t) + dt
		if float(q.t) >= ICE.life: _ice_dirty = true; continue
		var p: Vector3 = q.p; var r := float(q.r) * minf(1.0, 0.35 + float(q.t) * 3.0); var o := n * 20
		buf[o] = r; buf[o + 3] = p.x; buf[o + 5] = 1.0; buf[o + 7] = p.y + 0.035 + 0.0004 * (n % 20); buf[o + 10] = r; buf[o + 11] = p.z
		buf[o + 12] = 1.0; buf[o + 13] = 1.0; buf[o + 14] = 1.0; buf[o + 15] = clampf((float(ICE.life) - float(q.t)) / float(ICE.fade), 0.0, 1.0); buf[o + 16] = q.seed
		n += 1; keep.push_back(q)
	ice = keep; _put(_im, buf, n)
static func _put(mm: MultiMesh, buf: PackedFloat32Array, n: int) -> void:
	if mm == null: return
	if n > 0: buf.resize(mm.instance_count * 20); mm.buffer = buf
	if mm.visible_instance_count != n: mm.visible_instance_count = n
