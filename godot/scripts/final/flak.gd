class_name Flak
extends RefCounted
## You at 최종장1's Vulcans (1.110.0), and every round in the air. In the seat you look about as anywhere; the gun follows your
## eye as fast as its motors turn it (SLEW, LIFT), and shoots where it points: RATE rounds a second, flying straight at V until they strike
## something or burst by themselves after LIFE. A mark shows where to aim at what is nearest your crosshair (lead); near it, in 이지모드 and on
## a touch screen, the gun finds the last of the way itself. The belt is BELT long; the next takes RELOAD s (R; the owner's: "실제로는
## 1분정도 걸림"). Fired too long without a pause it is too hot to go on (heat). The right button looks through its sight (ZOOM).
## E gets down (off): on your own feet, your own gun in hand, you can go over to another gun of yours (the owner's: "그때 내려서 옆에 장전된 발칸
## … 타도 되고": sit), buy one that stands covered up (E twice) and hire a man for one that has none (T twice: Battery).
## Each gun's own state: Mount; the men: Gunner; what there is to shoot at: AirRaid.

const BELT := 900; const RATE := 25.0; const PER := 1
const V := 900.0; const LIFE := 1.25; const N := 256; const THEIRS := 96
const SLEW := 2.1; const LIFT := 1.5; const LOW := -0.13; const HIGH := 1.40        # radians a second; how far down and up
const RELOAD := 60.0; const HOT_T := 6.0; const COOL_T := 4.0; const CALM := 0.35   # s for a fresh belt; s of fire to too hot, s from there to cold; cool enough to go on
const EYE := Vector3(0.0, 1.82, -0.92); const MOUTH := Vector3(0.0, 1.10, 3.35)     # (the eye high enough that the gun, level, leaves the middle of the screen free: at 1.62 it hid 38% of it)
const ZOOM := 3.0; const SPREAD := 0.0026
const GHOST := 8          # (협동: added to the gun's number: a round of another copy's, seen here and meeting nobody)
const NEAR := 3.0; const BACK := 2.25; const EASE := 0.38; const SURE := 2.5        # how near a gun you are at it; how far behind it you get down; s the eye takes there; s in which a second press means it
var ab: Airbase; var raid; var player: Player; var guns: Guns; var game
var gun: Mount = null; var on := true       # the gun you sit at, or sat at last; whether you sit at it
var men: Array[Gunner] = []
var zoom := 0.0
var lead := Vector3.INF; var lead_on = null; var on_it := false      # the mark, whose it is, and whether the gun is on it
var _want := Vector2.ZERO; var _who = null      # where the gun was told to point in the last step (yaw, pitch), and at whom, if it was helped
var _i := 0; var _hit_t := 0.0; var _dry := 0.0; var _j := 0; var now := 0.0
var _ask := ""; var _ask_t := 0.0               # what a second press would do, and how long it still would
var _from := Vector3.ZERO; var _ease := 0.0     # the eye coming over from where it was
var ro := PackedVector3Array(); var rd := PackedVector3Array(); var rt := PackedFloat32Array(); var rg := PackedFloat32Array()     # each round: from where, which way, when, and when it meets the ground (INF: never)
var rw: Array = []; var rm := PackedInt32Array()      # ...whose it is (null: yours, tried against all there is in the air; a man's: what lay near its way as it left), and from which gun
var tr: MultiMesh; var mat: ShaderMaterial; var also: Array[ShaderMaterial] = []; var R := RandomNumberGenerator.new()      # (where each round strays to: the fight's, seeded with it; what only shows draws from elsewhere)
# the gun you sit at, as if it were your own hands
var belt: int:
	get: return gun.belt
	set(v): gun.belt = v
var reload_t: float:
	get: return gun.reload_t
	set(v): gun.reload_t = v
var heat: float:
	get: return gun.heat
	set(v): gun.heat = v
var hot: bool:
	get: return gun.hot
	set(v): gun.hot = v
var yaw: float:
	get: return gun.yaw
	set(v): gun.yaw = v
var pitch: float:
	get: return gun.pitch
	set(v): gun.pitch = v
var turn_v: float:
	get: return gun.turn_v
var spun: float:
	get: return gun.spun
var firing: bool:
	get: return on and gun.firing
var fired_t: float:
	get: return gun.fired_t

const STREAK := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform float now; uniform float fogD = 0.001; varying vec2 vP; varying float vK; varying float vF;
const float NEAR = 0.0030;      // half of what theirs takes up, however close by it passes (a metre before your eyes its ten centimetres were a beam across the sky; yours leave your own barrels, and are as wide as they are)
%s
void vertex() {
	vec3 P = MODEL_MATRIX[3].xyz; vec3 D = MODEL_MATRIX[0].xyz; vec3 T = MODEL_MATRIX[1].xyz; vec3 S = MODEL_MATRIX[2].xyz;
	float age = now - T.x; float on = (T.y > 0.0 && age >= 0.0 && age < T.y) ? 1.0 : 0.0; float s1 = T.z * age; float s0 = max(0.0, s1 - S.x);
	vec3 a = (VIEW_MATRIX * vec4(P + D * s0, 1.0)).xyz; vec3 b = (VIEW_MATRIX * vec4(P + D * s1, 1.0)).xyz;
	if (a.z > -0.1) a = b + (a - b) * clamp((b.z + 0.1) / min(b.z - a.z, -1e-4), 0.0, 1.0); vec3 c = mix(a, b, UV.y); vec2 q = b.xy / max(-b.z, 0.1) - a.xy / max(-a.z, 0.1); vec2 n = normalize(vec2(-q.y, q.x) + vec2(1e-6, 0.0));
	float px = -c.z * 2.0 / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y); float w = max(S.z > 1.5 ? min(S.y, -c.z * NEAR) : S.y, 1.35 * px) * on; c.xy += n * (UV.x * 2.0 - 1.0) * w;
	vP = vec2(UV.x * 2.0 - 1.0, UV.y); vK = S.z; vF = exp(-pow(fogD * length(c), 2.0)); VERTEX = c;
}
void fragment() {
	vec3 hot = vK > 1.5 ? vec3(0.45, 1.0, 0.42) : vec3(1.0, 0.46, 0.14); float core = exp(-vP.x * vP.x * 9.0); float side = exp(-vP.x * vP.x * 2.6);
	vec3 c = (hot * side * 0.85 + vec3(1.0, 0.92, 0.72) * core * 0.9) * smoothstep(0.0, 0.55, vP.y) * smoothstep(1.0, 0.96, vP.y) * (vK > 0.5 ? 1.0 : 0.55);
	ALBEDO = albedo_of(c * mix(0.4, 1.0, vF));
}
"""
func setup(a: Airbase, S: Dictionary) -> void:
	ab = a; gun = a.posts[0]; ro.resize(N); rd.resize(N); rt.resize(N); rg.resize(N); rw.resize(N); rm.resize(N); rt.fill(-99.0)
	for m in a.posts: m.tell = _told
	var q := QuadMesh.new(); q.size = Vector2(2, 2); tr = MultiMesh.new(); tr.transform_format = MultiMesh.TRANSFORM_3D; tr.mesh = q; tr.instance_count = N + THEIRS
	for i in N + THEIRS: tr.set_instance_transform(i, AirBoom.NONE)
	var sh := Shader.new(); sh.code = STREAK % Gfx.ALBEDO_GLSL; mat = ShaderMaterial.new(); mat.shader = sh; mat.render_priority = 12; mat.set_shader_parameter("fogD", float(S.density))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = tr; mi.material_override = mat; mi.custom_aabb = AABB(Vector3(-3000, -200, -3000), Vector3(6000, 2600, 6000)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.layers = 1 << (Gfx.MAIN_ONLY - 1); ab.G.add_child(mi)

func gone() -> void:
	for m in ab.posts: m.tell = Callable(); m.man = null
	for g in men: g.seat = null; g.gun = null; g.mark = null
	men.clear(); ab = null; raid = null; player = null; guns = null; game = null; lead_on = null; _who = null; tr = null; also.clear(); gun = null; rw.clear()
## a raid begun: the guns you own uncovered and loaded, a man in each as far as there are men, and you in your own
func reset() -> void:
	R.seed = 2308; zoom = 0.0; _want = Vector2.ZERO; _who = null; lead = Vector3.INF; lead_on = null; rt.fill(-99.0); rw.fill(null); _ask = ""; _ease = 0.0; men.clear()
	for i in N + THEIRS: tr.set_instance_transform(i, AirBoom.NONE)
	for m in ab.posts: m.reset(); m.man = null; m.own(m.i == 0 or m.ours or Battery.guns().has(m.i) or raid.co != null and raid.co.ours(m.i))
	for m in ab.posts: if m.i > 0 and m.owned and (m.ours or men.size() < Battery.men()) and (raid.co == null or not raid.co.ours(m.i)): var g := Gunner.new(self, men.size()); g.man(m); men.push_back(g)
	gun = ab.posts[0 if raid.co == null else raid.co.place()]; sit(gun, false)

## something bought in 출동 준비: the ridge was set up already, and nothing has begun
func bought() -> void: if raid != null and raid.t <= 0.0 and player != null: reset()

static func dir(y: float, p: float) -> Vector3: return Vector3(-sin(y) * cos(p), sin(p), -cos(y) * cos(p))
func way() -> Vector3: return gun.way()
func mouth() -> Vector3: return gun.mouth()
func eye() -> Vector3: return gun.eye()
## where you are, in the seat or on your feet: what they aim at
func you() -> Vector3: return eye() if on or player == null else player.pos + Vector3(0, Player.EYE, 0)
func ready() -> bool: return gun.ready()
func owned() -> int: return ab.posts.reduce(func(a: int, m: Mount) -> int: return a + int(m.owned), 0)
## a second press of the same within SURE s: meant
func sure(what: String) -> bool:
	if _ask == what and _ask_t > 0.0: _ask = ""; return true
	_ask = what; _ask_t = SURE; return false
func asked(what: String) -> bool: return _ask == what and _ask_t > 0.0
## R: the belt changed. One with rounds left in it only at the second press: it is a minute without the gun
func want_reload() -> void:
	if not on or gun.reload_t > 0.0 or gun.belt >= BELT: return
	if gun.belt > 0 and not sure("belt"): game.say_hint("탄띠를 갈면 1분 동안 못 쏩니다 · 한 번 더 누르면 갑니다", SURE); Snd.play("empty"); return
	gun.load_up(); if raid.lull() > 0.0: raid.early = true
func _told(m: Mount, what: String) -> void: if raid != null: raid.heard(what, m)

# ---------------- into the seat and out of it ----------------
## into a gun's seat (show: your eye goes there; at the raid's beginning it is there already). A man in it makes way: he goes to the one you came from
func sit(m: Mount, show := true) -> void:
	var was := gun; _from = you(); _ease = EASE if show and player.calm_k > 0.0 else 0.0; gun = m; on = true; _want = Vector2(player.yaw, player.pitch); _who = null; _ask = ""; player.seat = self
	guns.none = true; guns.trigger = false; guns.ads_held = false; guns.reload_t = 0.0; guns.melee_on = false; player.jet_end()
	if raid != null and raid.co != null: raid.co.sat(m)      # (협동: who goes where, the hired men too, is the host's copy's to say)
	elif m.man != null:
		var g := m.man; m.man = null; var to: Mount = was if was != m and was.owned and was.man == null else null
		for q: Mount in ab.posts: if to == null and q != m and q.owned and q.man == null: to = q
		if to != null: g.send(to)
	if show: Snd.play("f1_sit", 0.6, null, true)
	hold(player, 0.0, null, 0.0)
## out of it: behind the gun, on your feet, your own gun in hand
func off() -> void:
	if not on: return
	if raid.co != null: raid.co.left(gun)
	var from := eye(); on = false; zoom = 0.0; lead = Vector3.INF; lead_on = null; on_it = false; _ask = ""; player.seat = null; player.pos = gun.at + Vector3(0, 0, BACK).rotated(Vector3.UP, gun.rest); player.vel = Vector3.ZERO; player.grounded = true; player.sens_mul = 1.0; player.ads = 0.0
	guns.trigger = false; guns.ads_held = false; guns.none = guns.slots.is_empty(); player.come_from(from, EASE); Snd.play("f1_down", 0.6, null, true)
	if not said_off: said_off = true; game.say_hint(raid.off_say(), 4.0)
var said_off := false
## on your feet: the gun you stand by (its place, bought or not), or null
func here() -> Mount:
	if on: return null
	var best: Mount = null; var b := NEAR
	for m in ab.posts: var d := Vector2(player.pos.x - m.at.x, player.pos.z - m.at.z).length(); if d < b: b = d; best = m
	return best
## what E would do there, and what T would, in words ("": nothing)
func act() -> String:
	if on: return "내리기"
	var m := here(); if m == null or m.by >= 0 or not m.owned and raid.co != null and not raid.co.leads: return ""      # (협동: a friend's at it; and guns are the host's to buy)
	if m.owned: return "%d번 발칸에 앉기" % m.n
	return "한 번 더: %d번 발칸을 삽니다" % m.n if asked("gun%d" % m.i) else "%d번 발칸 사기 · %s" % [m.n, Store.won(Battery.price("gun"))]
func hire_act() -> String:
	var m := here(); if m == null or m.ours or not m.owned or m.man != null or m.i > 0 and Battery.idle() <= 0 or m.i == 0 or m.by >= 0 or raid.co != null and not raid.co.leads: return ""
	return "한 번 더: 군인을 고용합니다" if asked("man") else "군인 고용 · " + Store.won(Battery.price("man"))
## E (or its button)
func press() -> void:
	if on: off(); return
	var m := here(); if m == null: return
	if raid.co != null and raid.co.taken(m): return
	if m.owned: sit(m); return
	var no := Battery.why_not("gun"); if no != "": game.say_hint(no, 1.8); Snd.play("empty"); return
	if not sure("gun%d" % m.i): Snd.play("ui_tick"); return
	if Battery.buy("gun", m.i) == "": return
	game.stats.spent = int(game.stats.get("spent", 0)) + Battery.of_run
	if raid.co != null: raid.co.say(["gun", m.i])
	m.reset(); m.own(true, true); game.say_feed("%d번 발칸을 샀습니다 · 군인을 고용하지 않으면 혼자 서 있습니다" % m.n)
## T (or its button)
func press_hire() -> void:
	if hire_act() == "": return
	var m := here(); var no := Battery.why_not("man"); if no != "": game.say_hint(no, 1.8); Snd.play("empty"); return
	if not sure("man"): Snd.play("ui_tick"); return
	if Battery.buy("man") == "": return
	game.stats.spent = int(game.stats.get("spent", 0)) + Battery.of_run
	hire(m); game.say_feed("군인 고용 · %d번 발칸으로 갑니다" % m.n)
## a man for a gun: up from behind the ridge
func hire(m: Mount) -> void:
	if raid != null and raid.co != null and raid.co.leads: raid.co.say(["hire", m.i])
	var g := Gunner.new(self, men.size()); men.push_back(g); g.come(m, Vector3(m.at.x + 5.25 * (-1.0 if m.at.x > 0.0 else 1.0), 11.0, 15.0))

## Player.update hands your place, your eye and the camera over to the seat
func hold(p: Player, dt: float, cam: Camera3D, time: float) -> void:
	p.vel = Vector3.ZERO; p.grounded = true; p.launched = false; p.speed_xz = 0.0; p.sprinting = false; p.jump_buf = 0.0; p.pitch = clampf(p.pitch, LOW, HIGH)
	p.recoil_pitch *= exp(-dt * 9); p.invuln = maxf(0.0, p.invuln - dt); p.since_hurt += dt; p._ward_step(dt)
	var wy := p.yaw; var wp := p.pitch; var who = null
	if on_help() and lead.is_finite() and near() < help(): var d := (lead - eye()).normalized(); wy = atan2(-d.x, -d.z); wp = asin(clampf(d.y, -1.0, 1.0)); who = lead_on
	wp = clampf(wp, LOW, HIGH); var ty := wrapf(wy - _want.x, -PI, PI) if who == _who else 0.0; var tp := wp - _want.y if who == _who else 0.0; _want = Vector2(wy, wp); _who = who
	gun.turn_to(wy, wp, dt, ty, tp)
	var e := eye(); p.pos = e - Vector3(0, Player.EYE, 0); if cam == null: return
	if _ease > 0.0: _ease = maxf(0.0, _ease - dt); e = e.lerp(_from, smoothstep(0.0, 1.0, _ease / EASE))
	var sh := p.shake; p.shake *= exp(-dt * 7); p.feel_v = p.feel(dt, time, sh); p._feel_due = true
	cam.position = e; p._turn(cam, p.pitch + p.recoil_pitch * 0.5, p.yaw, 0.0)
func on_help() -> bool: return raid != null and help() > 0.0
func help() -> float: return (raid.help if raid.help > 0.0 else (AirRaid.HELP if guns != null and guns.look_mode == "touch" else 0.0)) * lerpf(1.0, 0.45, zoom)      # (a finger's aim is helped in 하드모드 too, as with every other gun: Guns.fire)
func near() -> float: return (lead - eye()).normalized().angle_to(dir(player.yaw, player.pitch))

func update(dt: float) -> void:
	now += dt; mat.set_shader_parameter("now", now); for q in also: q.set_shader_parameter("now", now)      # (also: the same rounds as the water shows them, NightLook.mirror)
	_dry = maxf(0.0, _dry - dt); _hit_t = maxf(0.0, _hit_t - dt); _ask_t = maxf(0.0, _ask_t - dt); var live: bool = not game.ended and player.hp > 0.0
	zoom = move_toward(zoom, 1.0 if (on and guns.ads_held and live) else 0.0, dt * 6.0); _aim(dt)
	for g in men: g.step(dt)
	for m: Mount in ab.posts:
		var pull := false
		if on and m == gun:
			pull = live and (guns.trigger or (guns.auto_fire and on_it))
			if pull and not m.ready() and _dry <= 0.0 and guns.trigger: _dry = 0.5; Snd.play("empty")
		elif m.led: pull = m.fire      # (협동: by a friend, or a man of the host's: as his copy tells it)
		elif m.man != null: pull = (live or raid.co != null and not game.ended) and m.man.fire and m.man.state == "sit"
		if m.owned or m.cover.moving: m.step(dt, pull, _shot)
	_fly(dt)
	for m: Mount in ab.posts: m.show(dt, Gfx.fplus or m == gun)

## where to shoot from m to hit f, as it will be in the middle of the next step, when the rounds aimed by this mark leave
static func lead_of(m: Vector3, f, dt: float) -> Vector3:
	var v: Vector3 = f.vel; var there: Vector3 = f.at + v * dt * 0.5; var rel := there - m; var qa: float = V * V - v.length_squared(); var qb: float = rel.dot(v)
	return there + v * ((qb + sqrt(qb * qb + qa * rel.length_squared())) / qa)
## the target nearest where you look, and where to shoot to hit it
func _aim(dt: float) -> void:
	lead = Vector3.INF; lead_on = null; on_it = false; if raid == null or not on: return
	var look := dir(player.yaw, player.pitch); var e := eye(); var best := 0.62
	for f in raid.list:
		if not f.live or not raid.seen(f): continue
		var to: Vector3 = f.at - e; var far := to.length(); if far > V * LIFE * 0.97: continue
		var a: float = look.angle_to(to) - 0.05 * float(f.weight); if a < best: best = a; lead_on = f
	if lead_on == null: return
	var m := mouth(); lead = lead_of(m, lead_on, dt); on_it = way().angle_to((lead - e).normalized()) < raid.girth(lead_on) / lead.distance_to(m) + 0.004

## a round leaves a gun: yours, aimed with your eye; a man's with his
func _shot(q: Mount, late: float) -> void:
	var yours := on and q == gun; var m := q.mouth(); var e := q.eye(); var t = lead_on if yours else (q.man.mark if q.man != null else null); var far := 600.0
	if yours and t != null: far = clampf(lead.distance_to(e), 60.0, V * LIFE)
	elif t != null: far = clampf(t.at.distance_to(e), 60.0, V * LIFE)
	var s := SPREAD; var d := (e + q.way() * far - m).normalized(); d = (d + Vector3(R.randfn(0.0, s), R.randfn(0.0, s), R.randfn(0.0, s)) * 0.6).normalized()
	ro[_i] = m; rd[_i] = d; rt[_i] = now - late; rg[_i] = INF if d.y >= -0.001 else (0.2 - m.y) / d.y / V; rm[_i] = q.i + (GHOST if q.led else 0); rw[_i] = null if yours else [] if q.led else raid.list.filter(func(f) -> bool: return f.live and d.angle_to(f.at - m) < 0.12)
	tr.set_instance_transform(_i, Transform3D(Basis(d, Vector3(rt[_i], minf(LIFE, rg[_i]), V), Vector3(26.0, 0.055, 1.0 if _i % 3 == 0 else 0.0)), m)); _i = (_i + 1) % N
	var little: bool = bool(Store.settings.get("flashLess", false)); ab.boom.glow_at(m + d * 0.5, Vector3.ZERO, 0.045, randf_range(0.36, 0.62) * (0.6 if little else 1.0), 0.4, AirBoom.FLASH)
	if _i % 3 == 0: ab.boom.soft_at(m + d * 0.8, d * 9.0 + Vector3(0, 0.6, 0), randf_range(0.6, 1.1), 0.30, 3.2, AirBoom.FLAK)
	if not yours: if q.man != null: q.man.shots += 1
	if not yours: return
	guns.shots += 1; player.shake = maxf(player.shake, 0.050 * (1.0 - 0.45 * zoom)); player.recoil_pitch = minf(player.recoil_pitch + 0.0011, 0.010)

## the rounds in the air: whether one met something in this step
func _fly(dt: float) -> void:
	var list: Array = raid.list if raid != null else []; var tol := PackedFloat32Array(); var ds: Array = [null, null, null, null, null]      # (how far each is from the gun your rounds came from: only the round that is as far out is tried on it)
	for f in list: tol.push_back(V * dt * 1.2 + f.r * 2.0 + 30.0)
	for i in N:
		var age := now - rt[i]; if age > 50.0: continue
		var s := V * age; var end := minf(LIFE, rg[i])
		if age >= end:
			rt[i] = -99.0; rw[i] = null; tr.set_instance_transform(i, AirBoom.NONE); var p := ro[i] + rd[i] * V * end
			if rg[i] <= LIFE: _ground(p, rm[i])
			elif i % 3 == 0: ab.boom.flak(p, 0.8)
			continue
		var p1 := ro[i] + rd[i] * s; var p0 := ro[i] + rd[i] * maxf(0.0, s - V * dt)
		if rw[i] != null:
			for f in rw[i]: if f.live and _met(i, f, p0, p1, dt): break
			continue
		if ds[rm[i]] == null:
			var far := PackedFloat32Array(); for f in list: far.push_back(ro[i].distance_to(f.at) if f.live else -1e6)
			ds[rm[i]] = far
		var d: PackedFloat32Array = ds[rm[i]]
		for j in d.size():
			if absf(d[j] - s) > tol[j] or not list[j].live: continue
			if _met(i, list[j], p0, p1, dt): break
func _met(i: int, f, p0: Vector3, p1: Vector3, dt: float) -> bool:
	var a: Vector3 = p0 - (f.at - f.vel * dt); var ab_: Vector3 = (p1 - f.at) - a; var t := clampf(-a.dot(ab_) / maxf(ab_.length_squared(), 1e-6), 0.0, 1.0)
	if (a + ab_ * t).length() > raid.girth(f): return false
	var yours: bool = rw[i] == null; var by: int = 0 if yours else ab.posts[rm[i]].n; rt[i] = -99.0; rw[i] = null; tr.set_instance_transform(i, AirBoom.NONE); if yours: guns.hits += 1
	elif ab.posts[rm[i]].man != null: ab.posts[rm[i]].man.hits += 1
	struck(f, 1.0, f.at - f.vel * dt * (1.0 - t) + (a + ab_ * t) * 0.8, by); return true
## something struck: by you (0), or by the man at gun `by`
func struck(f, dmg: float, p: Vector3, by := 0) -> void:
	var fell: bool = raid.hit(f, dmg, p, by); if by > 0: return
	if _hit_t <= 0.0 or fell: _hit_t = 0.07; if guns.hitmark.is_valid(): guns.hitmark.call(fell, false)
func _ground(p: Vector3, of := 0) -> void:
	p.y = maxf(ab.lay(p.x, p.z), 0.0); if ab.wet(p, 4.0): ab.boom.splash(p, 0.5); return
	ab.boom.soft_at(p + Vector3(0, 0.4, 0), Vector3(randf_range(-1, 1), 4.5, randf_range(-1, 1)), 1.0, 0.7, 1.8, AirBoom.DUST); ab.boom.glow_at(p, Vector3.ZERO, 0.08, 1.4, 0.0, AirBoom.FLASH)
	if raid != null and of < GHOST: raid.splash(p, 2.6, 0 if on and ab.posts[of] == gun else ab.posts[of].n)

## what they shoot back: a streak from p along d for `life` s at `v` m/s
func theirs(p: Vector3, d: Vector3, v: float, life: float) -> void: streak(p, d, v, life)
## ...and any other that hits nothing by itself: how long it is drawn, half how wide, green (2) or red (1)
func streak(p: Vector3, d: Vector3, v: float, life: float, long := 16.0, wide := 0.05, kind := 2.0) -> void:
	tr.set_instance_transform(N + _j, Transform3D(Basis(d, Vector3(now, life, v), Vector3(long, wide, kind)), p)); _j = (_j + 1) % THEIRS

## the camera's lens, set after the hands' (Guns.update has its own idea of it): the sight's, and how fast it turns under your hand
func view(cam: Camera3D) -> void:
	if not on: return
	var z := zoom * zoom * (3.0 - 2.0 * zoom); cam.fov = lerpf(guns.base_fov, guns.base_fov / ZOOM, z) + player.fov_kick * (1.0 - z); player.sens_mul = lerpf(1.0, 0.42, z); player.ads = z
