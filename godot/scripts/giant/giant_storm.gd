class_name GiantStorm
extends Node3D
## What the giant of lightning lets loose in the bathroom besides his own hands and feet ((다음 버전), the fight of stage 5-2, GiantBoss):
## bolts out of the ceiling, the shock that runs along the floor from a blow, a spear of lightning thrown at you, and the bath's
## water over the whole floor with the current in it. All of it is told beforehand on the floor it will strike, in the game's one
## warning language (Tele): a red rim that beats faster as its time runs out, and a fill that reaches the rim just as it strikes.
## All of that is two draws, however many there are (marks, waves); the water is one more while there is any.

const H := 46.0                               # the ceiling
const WAVE := 1.1                             # how thick a running shock is, to either side
const HOP := 0.45                             # feet this high over the floor are over a shock
const DEEP := 0.34                            # the water's depth on the floor
const RISE := 1.5; const LIVE := 2.6; const FALL_T := 3.0   # the water: how long it comes, is alive with the current, runs off
const TICK := 0.4                             # the current bites this often
var b: GiantBoss; var fx: GiantFx; var clock := 0.0
var marks: Array[Dictionary] = []; var waves: Array[Dictionary] = []; var strikes: Array[Dictionary] = []; var spears: Array[Dictionary] = []
var _mm := MultiMesh.new(); var _mi := MultiMeshInstance3D.new(); var _wm := MultiMesh.new(); var _wi := MultiMeshInstance3D.new()
const MAX := 40

const MARK := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
varying flat vec4 how; varying flat vec4 more; varying flat vec2 size_;
//ALBEDO
void vertex() { how = INSTANCE_CUSTOM; more = COLOR; size_ = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[2].xyz)); }
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float kind = how.x; float u = how.y; float beat = how.z; float rim = 0.0; float in_ = 0.0;
	if (kind < 0.5) {                                                    // a round: a blow from above
		float r = length(q) * size_.x; float e = size_.x - r; rim = step(0.0, e) * (1.0 - smoothstep(0.22, 0.34, e)); in_ = step(r, (size_.x - 0.3) * u);
		in_ += 0.5 * step(0.3, e) * (1.0 - step(r, (size_.x - 0.3) * u)) * 0.35;
	} else if (kind < 1.5) {                                             // a way: what comes along it
		vec2 e = (1.0 - abs(q)) * size_; float d = min(e.x, e.y); rim = 1.0 - smoothstep(0.22, 0.34, d); float along = q.y * 0.5 + 0.5; in_ = step(along, u) + 0.18 * step(u, along);
		float c = fract(along * size_.y / 3.0 - how.w * 1.6 + abs(q.x) * 0.55); in_ += 0.9 * step(0.72, c) * (1.0 - smoothstep(0.70, 0.86, abs(q.x)));   // (arrowheads running along it)
	} else {                                                             // a fan's band: what sweeps round him
		float r = length(q) * size_.x; float a = abs(atan(q.x, q.y)); float r0 = more.r * size_.x; float ha = more.g * 3.14159; float e = min(min(size_.x - r, r - r0), (ha - a) * r); rim = step(0.0, e) * (1.0 - smoothstep(0.22, 0.34, e));
		float al = (atan(q.x, q.y) * (more.b > 0.5 ? 1.0 : -1.0) + ha) / (2.0 * ha); in_ = step(0.0, e) * (step(al, u) + 0.18);
	}
	ALBEDO = albedo_of(vec3(1.0, 0.085, 0.112)); ALPHA = clamp(rim * mix(0.40, 0.95, beat) + min(in_, 1.0) * 0.26, 0.0, 1.0) * more.a;
}
"""
const WAVES := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
varying flat vec4 how; varying flat float size_; varying vec3 wp;
//ALBEDO
float h(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() { how = INSTANCE_CUSTOM; size_ = length(MODEL_MATRIX[0].xyz); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float r = length(q) * size_; float R = how.x; float a = atan(q.y, q.x) / 6.28319 + 0.5; float n = floor(max(R, 3.0) * 2.4); float s = floor(how.z * 22.0);
	float i = floor(a * n); float f = fract(a * n); float j = mix(h(i + s * 7.0), h(mod(i + 1.0, n) + s * 7.0), f) - 0.5;        // (its line leaps about as lightning does)
	float d = abs(r - R + j * 1.5); float core = 1.0 - smoothstep(0.05, 0.22, d); float halo = pow(max(1.0 - d / 1.7, 0.0), 2.4); float back = smoothstep(R - 5.0, R, r) * step(r, R) * 0.10;
	ALBEDO = albedo_of((vec3(1.0, 0.95, 0.80) * core * 2.2 + vec3(1.0, 0.60, 0.17) * (halo * 0.75 + back)) * how.y); ALPHA = 1.0;
}
"""
const WATER := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, diffuse_lambert, specular_schlick_ggx;
uniform sampler2D pore : filter_linear_mipmap, repeat_enable; uniform float now = 0.0; uniform float full = 0.0; uniform float live = 0.0;
varying vec3 wp;
//ALBEDO
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 cell(vec2 i, float s) { return fract(sin(vec2(dot(i, vec2(127.1, 311.7)), dot(i, vec2(269.5, 183.3))) + s * 1.7) * 43758.5453); }
float web(vec2 p, float s) {   // the current in it: threads that leap from place to place (how far a point is from the nearest)
	p = (p + (texture(pore, p * 0.043 + s * 0.37).rg - 0.5) * 2.2) * 0.135; vec2 i = floor(p); vec2 f = p - i; float a = 8.0; float b = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)); float d = length(g + cell(i + g, s) - f); if (d < a) { b = a; a = d; } else if (d < b) b = d; }
	return b - a + 0.4 * smoothstep(-0.05, 0.45, sin(p.x * 1.7 + s * 2.1) * sin(p.y * 1.4 + s * 1.3));   // (not all of the net at once)
}
void fragment() {
	vec2 p = wp.xz; vec2 r = texture(pore, p * 0.020 + vec2(now * 0.021, now * 0.013)).rg + texture(pore, p * 0.047 - vec2(now * 0.034, -now * 0.019)).rg - 1.0;
	vec3 n = normalize(vec3(r.x * 0.55, 1.0, r.y * 0.55)); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float core = 0.0; float halo = 0.0; if (live > 0.001) { float e = web(p, floor(now * 13.0)); core = 1.0 - smoothstep(0.010, 0.045, e); halo = pow(1.0 - smoothstep(0.0, 0.38, e), 2.5); }
	ALBEDO = albedo_of(mix(vec3(0.13, 0.30, 0.37), vec3(0.55, 0.72, 0.78), f) * (1.0 - 0.45 * live)); ROUGHNESS = 0.10; SPECULAR = 0.55; EMISSION = albedo_of((vec3(1.0, 0.90, 0.62) * core * 1.9 + vec3(1.0, 0.52, 0.10) * (halo * 0.42 + 0.05)) * live);
	ALPHA = clamp((0.34 + 0.45 * f + 0.22 * live + (core + halo * 0.45) * live) * full, 0.0, 1.0);
}
"""
func _init() -> void:
	name = "GiantStorm"
	for q: Array in [[_mm, _mi, "mark", MARK, 1, "Marks"], [_wm, _wi, "wave", WAVES, 2, "Waves"]]:
		var mm: MultiMesh = q[0]; var mi: MultiMeshInstance3D = q[1]; var pl := PlaneMesh.new(); pl.size = Vector2(2, 2); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = pl; mm.instance_count = MAX; mm.visible_instance_count = 0
		var m := ShaderMaterial.new(); m.shader = GiantFx.shader(q[2], q[3]); m.render_priority = q[4]; mi.name = q[5]; mi.multimesh = mm; mi.material_override = m; GiantFx._off(mi); add_child(mi)

## one of each of its kinds of drawing, to be drawn once behind the loading card (GiantBoss.warm)
func warm() -> Array:
	_need_pool(); var o: Array = []
	for q: Array in [[_mm, _mi], [_wm, _wi]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = (q[0] as MultiMesh).mesh; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO)); var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = (q[1] as MultiMeshInstance3D).material_override; GiantFx._off(mi); o.push_back(mi)
	var w := MeshInstance3D.new(); w.mesh = _pool.mesh; w.material_override = _wmat; w.scale = Vector3.ONE * 0.001; GiantFx._off(w); o.push_back(w); return o

# ---------------- what is told beforehand ----------------
func _mark(m: Dictionary, secs: float) -> Dictionary:
	m.t = 0.0; m.d = maxf(secs, 0.05); m.on = true; marks.push_back(m); return m
## a round of radius r; a way from a to b, `half` to either side; a band from r0 to r1 round `at`, half_ang to either side of yaw (left: it goes toward his left)
func round_(at: Vector3, r: float, secs: float) -> Dictionary: return _mark({"k": 0, "at": at, "yaw": 0.0, "x": r, "z": r}, secs)
func way(p: Vector3, q: Vector3, half: float, secs: float) -> Dictionary:
	var d := q - p; return _mark({"k": 1, "at": (p + q) * 0.5, "yaw": atan2(d.x, d.z), "x": half, "z": maxf(Vector2(d.x, d.z).length() * 0.5, 0.5)}, secs)
func band(at: Vector3, yaw: float, half_ang: float, r0: float, r1: float, secs: float, left := true) -> Dictionary: return _mark({"k": 2, "at": at, "yaw": yaw, "x": r1, "z": r1, "r0": r0 / r1, "ha": half_ang, "left": left}, secs)
func forget(m: Dictionary) -> void: m.on = false
## is a place on a mark: where it will strike
static func on_mark(m: Dictionary, p: Vector3, more := 0.0) -> bool:
	var d := p - (m.at as Vector3); var x := d.x * cos(m.yaw) - d.z * sin(m.yaw); var z := d.x * sin(m.yaw) + d.z * cos(m.yaw)
	match int(m.k):
		0: return x * x + z * z < (float(m.x) + more) ** 2
		1: return absf(x) < float(m.x) + more and absf(z) < float(m.z) + more
	var r := sqrt(x * x + z * z); return r < float(m.x) + more and r > float(m.x) * float(m.r0) - more and absf(atan2(x, z)) * r < float(m.ha) * r + more
func _draw_marks(dt: float) -> void:
	var n := 0; var keep: Array[Dictionary] = []
	for m in marks:
		m.t += dt
		if not m.on or m.t >= m.d: continue
		keep.push_back(m)
		if n >= MAX: continue
		var u := clampf(m.t / m.d, 0.0, 1.0); var y: float = (m.at as Vector3).y + 0.07 + 0.004 * n
		_mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, m.yaw) * Basis.from_scale(Vector3(m.x, 1.0, m.z)), Vector3((m.at as Vector3).x, y, (m.at as Vector3).z)))
		_mm.set_instance_custom_data(n, Color(float(m.k), u, Tele.beat(u, clock), clock)); _mm.set_instance_color(n, Color(m.get("r0", 0.0), float(m.get("ha", 0.0)) / PI, 1.0 if m.get("left", true) else 0.0, minf(m.t * 8.0, 1.0))); n += 1
	marks = keep; _mm.visible_instance_count = n

# ---------------- what comes down, what runs along the floor ----------------
## lightning out of the ceiling onto a round, once its time is up
func strike(at: Vector3, r: float, secs: float, dmg: float) -> void: strikes.push_back({"at": at, "r": r, "t": secs, "dmg": dmg, "m": round_(at, r, secs)})
func _struck(s: Dictionary) -> void:
	var at: Vector3 = s.at; var R := b.rng; var up := Vector3(at.x + R.randf_range(-5, 5), H - 0.5, at.z + R.randf_range(-5, 5))
	fx.bolt(up, at, 0.34, 1.5, 0.11, 3, 1.2); fx.bolt(up + Vector3(2, 0, 1), at + Vector3(0.4, 0, 0.3), 0.20, 0.7, 0.16, 1); fx.spark(at + Vector3(0, 0.3, 0), 26, 17.0, 0.16, 0.6, Vector3(0, 0.7, 0)); fx.dust(at + Vector3(0, 0.6, 0), 4, 5.0, 3.2, Color(0.93, 0.90, 0.86, 0.34), 1.1, 0.3)
	b.hear("giant_zap", 0.55, at, R.randf_range(0.85, 1.15)); b.flash(0.5, at); b.smash(at, float(s.r) + 0.3, s.dmg, 2.0)
	var p := b.you(); if absf(p.y - at.y) < 3.0 and Vector2(p.x - at.x, p.z - at.z).length() < float(s.r) + 0.3: b.hurt(s.dmg, at, 5.0, 3.0, "strike")
## a shock along the floor from a place: as fast, as far; over you unless your feet are off the floor, or something stands between
func wave(at: Vector3, r0: float, r1: float, speed: float, dmg: float, why := "ring") -> void: waves.push_back({"at": at, "r": r0, "to": r1, "v": speed, "dmg": dmg, "hit": false, "why": why})
func _run_waves(dt: float) -> void:
	var n := 0; var p := b.you(); var keep: Array[Dictionary] = []
	for w in waves:
		var was: float = w.r; w.r += float(w.v) * dt; var at: Vector3 = w.at; var d := Vector2(p.x - at.x, p.z - at.z).length()
		if not w.hit and float(w.dmg) > 0.0 and d > was - WAVE and d < float(w.r) + WAVE and p.y - at.y < HOP and p.y - at.y > -1.5:
			if Phys.line_of_sight(at + Vector3(0, 0.6, 0), p + Vector3(0, 0.6, 0)): w.hit = true; b.hurt(w.dmg, at, 5.5, 4.0, w.why)
		if w.r >= w.to: continue
		keep.push_back(w)
		if n >= MAX: continue
		var s := float(w.r) + 2.4; _wm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(s, 1.0, s)), at + Vector3(0, 0.16, 0))); _wm.set_instance_custom_data(n, Color(w.r, minf((float(w.to) - float(w.r)) / 4.0, 1.0), clock, 0)); _wm.set_instance_color(n, Color.WHITE); n += 1
	waves = keep; _wm.visible_instance_count = n
## lightning thrown out of his hand: it goes where you were when the line was laid (`hand`: a call for where it leaves from)
func spear(hand: Callable, to: Vector3, secs: float, dmg: float) -> Dictionary: var m := round_(to, 2.4, secs); spears.push_back({"hand": hand, "to": to, "t": secs, "dmg": dmg, "m": m}); return m
func _thrown(s: Dictionary) -> void:
	var a: Vector3 = (s.hand as Callable).call(); var to: Vector3 = s.to; var d := to - a; var l := d.length(); d /= l
	if Phys.raycast_static(a, d, l - 0.6): to = a + d * Phys.rh_t   # (something stood in its way)
	for i in 2: fx.bolt(a, to, 0.26 + 0.1 * i, 1.1 - 0.4 * i, 0.05, 2, 1.2)
	fx.spark(to, 34, 20.0, 0.17, 0.6, -d * 0.6); fx.dust(to, 4, 6.0, 3.4, Color(0.93, 0.90, 0.86, 0.34), 1.1, 0.4); b.hear("giant_thunder", 0.5, to, 1.25); b.flash(0.6, to); b.smash(to, 2.8, s.dmg, 1.5)
	if b.you().distance_to(to) < 2.8 or (b.you() + Vector3(0, 0.9, 0)).distance_to(Geometry3D.get_closest_point_to_segment(b.you() + Vector3(0, 0.9, 0), a, to)) < 1.3: b.hurt(s.dmg, a, 7.0, 3.5, "spear")

# ---------------- the bath over the floor ----------------
var water := -1.0; var dry_t := 0.0; var _bite := 0.0; var _pool: MeshInstance3D; var _wmat: ShaderMaterial; var live := false; var soaked := 0   # (water: seconds since it came, below nought there is none; dry_t: how long the current waits)
## it comes over the tub's rim now, and the current goes through it `wait` seconds from now
func flood(wait: float) -> void: water = 0.0; dry_t = maxf(wait, RISE); _bite = 0.0; live = false; _need_pool(); b.hear("giant_flood", 0.8, Vector3(28, 4, 0))
func flooded() -> bool: return water >= 0.0
## how deep it is, and how much of the current is in it
func depth() -> float: return 0.0 if water < 0.0 else DEEP * smoothstep(0.0, RISE, water) * (1.0 - smoothstep(dry_t + LIVE, dry_t + LIVE + FALL_T, water))
func _need_pool() -> void:
	if _pool != null: return
	_pool = MeshInstance3D.new(); _pool.name = "Flood"; var pl := PlaneMesh.new(); pl.size = Vector2(140, 140); _pool.mesh = pl; _wmat = ShaderMaterial.new(); _wmat.shader = GiantFx.shader("flood", WATER); _wmat.set_shader_parameter("pore", Gfx.pic("res://art/giant/giant_pore.webp")); _pool.material_override = _wmat; GiantFx._off(_pool); _pool.visible = false; add_child(_pool)
## is a place in it: on the floor as deep as that, or in the bath itself
static func wet(p: Vector3) -> bool:
	var T := ToyBathroom.TUB_IN; return p.y < DEEP or (p.x > T[0] and p.x < T[2] and p.z > T[1] and p.z < T[3] and p.y < ToyBathroom.WATER_Y + 0.02)
func _soak(dt: float) -> void:
	if water < 0.0: return
	water += dt; var on := water > dry_t and water < dry_t + LIVE; var k := smoothstep(dry_t - 1.6, dry_t, water) * 0.22 if water < dry_t else clampf((dry_t + LIVE - water) * 3.0, 0.0, 1.0)
	if on and not live: b.hear("giant_shock", 0.9, b.you()); b.flash(1.0, b.you()); soaked = 0
	live = on; _pool.visible = true; _pool.position.y = depth(); _wmat.set_shader_parameter("now", clock); _wmat.set_shader_parameter("full", smoothstep(0.0, 0.5, water) * (1.0 - smoothstep(dry_t + LIVE + FALL_T * 0.55, dry_t + LIVE + FALL_T, water))); _wmat.set_shader_parameter("live", k)
	if on:
		_bite -= dt; var R := b.rng; var p := b.you()
		if R.randf() < dt * 16.0: var a := Vector3(p.x + R.randf_range(-22, 22), DEEP + 0.1, p.z + R.randf_range(-22, 22)); fx.bolt(a, a + Vector3(R.randf_range(-9, 9), R.randf_range(0, 2.5), R.randf_range(-9, 9)), 0.16, 0.34, 0.2, 2)
		if _bite <= 0.0:
			_bite = TICK
			if wet(p): soaked += 1; b.hurt(GiantBoss.DMG.flood, p + Vector3(0, -1, 0), 0.0, 2.2 if soaked == 1 else 0.0, "flood"); fx.spark(p + Vector3(0, 0.6, 0), 12, 6.0, 0.08, 0.4)
	if water > dry_t + LIVE + FALL_T: water = -1.0; _pool.visible = false

# ---------------- once a frame ----------------
func frame(dt: float) -> void:
	clock += dt
	for i in range(strikes.size() - 1, -1, -1):
		strikes[i].t -= dt
		if strikes[i].t <= 0.0: var s := strikes[i]; strikes.remove_at(i); _struck(s)
	for i in range(spears.size() - 1, -1, -1):
		spears[i].t -= dt
		if not spears[i].m.on: spears.remove_at(i)   # (his arm was broken off before he could throw it)
		elif spears[i].t <= 0.0: var s := spears[i]; spears.remove_at(i); _thrown(s)
	_run_waves(dt); _soak(dt); _draw_marks(dt)
## all of it over at once: he has fallen (the water runs off), or the stage is left
func calm(now := false) -> void:
	strikes.clear(); spears.clear(); waves.clear(); marks.clear()
	if water >= 0.0: water = maxf(water, dry_t + LIVE); live = false
	if now: water = -1.0; if _pool != null: _pool.visible = false
	_mm.visible_instance_count = 0; _wm.visible_instance_count = 0
