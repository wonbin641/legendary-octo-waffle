class_name Flak
extends RefCounted
## The seat at 최종장1's Vulcan ((다음 버전)): you sit in it all through the stage. You look about as anywhere; the gun follows
## your eye as fast as its motors turn it (SLEW, LIFT), and shoots where it points. What it shoots is RATE rounds a second, each
## standing for two of the belt's, flying straight at V until they strike something or burst by themselves after LIFE. A mark
## shows where to aim at what is nearest your crosshair (lead); near it, in 이지모드 and on a touch screen, the gun finds the last
## of the way itself. The belt is BELT long and there is always another (R, RELOAD s); fired too long without a pause it is too
## hot to go on (heat). The right button looks through its sight (ZOOM). AirRaid is what there is to shoot at.

const BELT := 600; const RATE := 25.0; const PER := 2
const V := 900.0; const LIFE := 1.25; const N := 64; const THEIRS := 96
const SLEW := 2.1; const LIFT := 1.5; const LOW := -0.13; const HIGH := 1.40        # radians a second; how far down and up
const RELOAD := 4.6; const HOT_T := 6.0; const COOL_T := 4.0; const CALM := 0.35   # s of fire to too hot, s from there to cold; cool enough to go on
const EYE := Vector3(0.0, 1.82, -0.92); const MOUTH := Vector3(0.0, 1.10, 3.35)     # (the eye high enough that the gun, level, leaves the middle of the screen free: at 1.62 it hid 38% of it)
const ZOOM := 3.0; const SPREAD := 0.0026
var ab: Airbase; var raid; var player: Player; var guns: Guns; var game
var yaw := 0.0; var pitch := 0.0            # where the gun points
var belt := BELT; var reload_t := 0.0; var heat := 0.0; var hot := false; var turn_v := 0.0
var spun := 0.0; var firing := false; var zoom := 0.0; var fired_t := 9.0
var lead := Vector3.INF; var lead_on = null; var on_it := false      # the mark, whose it is, and whether the gun is on it
var _want := Vector2.ZERO; var _who = null      # where the gun was told to point in the last step (yaw, pitch), and at whom, if it was helped
var _due := 0.0; var _i := 0; var _hit_t := 0.0; var _jolt := 0.0; var _dry := 0.0; var _j := 0; var now := 0.0
var ro := PackedVector3Array(); var rd := PackedVector3Array(); var rt := PackedFloat32Array(); var rg := PackedFloat32Array()     # each round: from where, which way, when, and when it meets the ground (INF: never)
var tr: MultiMesh; var mat: ShaderMaterial; var light: OmniLight3D; var R := RandomNumberGenerator.new()      # (where each round strays to: the fight's, seeded with it; what only shows draws from elsewhere)

const STREAK := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
uniform float now; uniform float fogD = 0.001; varying vec2 vP; varying float vK; varying float vF;
%s
void vertex() {
	vec3 P = MODEL_MATRIX[3].xyz; vec3 D = MODEL_MATRIX[0].xyz; vec3 T = MODEL_MATRIX[1].xyz; vec3 S = MODEL_MATRIX[2].xyz;
	float age = now - T.x; float on = (T.y > 0.0 && age >= 0.0 && age < T.y) ? 1.0 : 0.0; float s1 = T.z * age; float s0 = max(0.0, s1 - S.x);
	vec3 a = (VIEW_MATRIX * vec4(P + D * s0, 1.0)).xyz; vec3 b = (VIEW_MATRIX * vec4(P + D * s1, 1.0)).xyz;
	if (a.z > -0.1) a = b + (a - b) * clamp((b.z + 0.1) / min(b.z - a.z, -1e-4), 0.0, 1.0); vec3 c = mix(a, b, UV.y); vec2 q = b.xy / max(-b.z, 0.1) - a.xy / max(-a.z, 0.1); vec2 n = normalize(vec2(-q.y, q.x) + vec2(1e-6, 0.0));
	float px = -c.z * 2.0 / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y); float w = max(S.y, 1.35 * px) * on; c.xy += n * (UV.x * 2.0 - 1.0) * w;
	vP = vec2(UV.x * 2.0 - 1.0, UV.y); vK = S.z; vF = exp(-pow(fogD * length(c), 2.0)); VERTEX = c;
}
void fragment() {
	vec3 hot = vK > 1.5 ? vec3(0.45, 1.0, 0.42) : vec3(1.0, 0.46, 0.14); float core = exp(-vP.x * vP.x * 9.0); float side = exp(-vP.x * vP.x * 2.6);
	vec3 c = (hot * side * 0.85 + vec3(1.0, 0.92, 0.72) * core * 0.9) * smoothstep(0.0, 0.55, vP.y) * smoothstep(1.0, 0.96, vP.y) * (vK > 0.5 ? 1.0 : 0.55);
	ALBEDO = albedo_of(c * mix(0.4, 1.0, vF));
}
"""
func setup(a: Airbase, S: Dictionary) -> void:
	ab = a; ro.resize(N); rd.resize(N); rt.resize(N); rg.resize(N); rt.fill(-99.0)
	var q := QuadMesh.new(); q.size = Vector2(2, 2); tr = MultiMesh.new(); tr.transform_format = MultiMesh.TRANSFORM_3D; tr.mesh = q; tr.instance_count = N + THEIRS
	for i in N + THEIRS: tr.set_instance_transform(i, AirBoom.NONE)
	var sh := Shader.new(); sh.code = STREAK % Gfx.ALBEDO_GLSL; mat = ShaderMaterial.new(); mat.shader = sh; mat.render_priority = 12; mat.set_shader_parameter("fogD", float(S.density))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = tr; mi.material_override = mat; mi.custom_aabb = AABB(Vector3(-3000, -200, -3000), Vector3(6000, 2600, 6000)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.layers = 1 << (Gfx.MAIN_ONLY - 1); ab.G.add_child(mi)
	light = OmniLight3D.new(); light.light_color = Color(1.0, 0.72, 0.42); light.omni_range = 15.0; light.light_energy = 0.0; light.shadow_enabled = false; light.visible = false; ab.G.add_child(light)

func gone() -> void: ab = null; raid = null; player = null; guns = null; game = null; lead_on = null; _who = null; light = null; tr = null
func reset() -> void:
	R.seed = 2308; belt = BELT; reload_t = 0.0; heat = 0.0; hot = false; spun = 0.0; zoom = 0.0; yaw = 0.0; pitch = 0.0; _want = Vector2.ZERO; _who = null; lead = Vector3.INF; lead_on = null; rt.fill(-99.0)
	for i in N + THEIRS: tr.set_instance_transform(i, AirBoom.NONE)

func dir(y: float, p: float) -> Vector3: return Vector3(-sin(y) * cos(p), sin(p), -cos(y) * cos(p))
func way() -> Vector3: return dir(yaw, pitch)
func mouth() -> Vector3: return ab.gun.at(VulcanArt.CRADLE, MOUTH)
func eye() -> Vector3: return ab.gun.root.global_transform * (Basis(Vector3.UP, yaw) * EYE)
func ready() -> bool: return belt > 0 and reload_t <= 0.0 and not hot
func want_reload() -> void:
	if reload_t > 0.0 or belt >= BELT: return
	reload_t = RELOAD; _say("belt")
func _say(what: String) -> void: if raid != null: raid.heard(what)

## Player.update hands your place, your eye and the camera over to the seat
func hold(p: Player, dt: float, cam: Camera3D, time: float) -> void:
	p.vel = Vector3.ZERO; p.grounded = true; p.launched = false; p.speed_xz = 0.0; p.sprinting = false; p.jump_buf = 0.0; p.pitch = clampf(p.pitch, LOW, HIGH)
	p.recoil_pitch *= exp(-dt * 9); p.invuln = maxf(0.0, p.invuln - dt); p.since_hurt += dt; p._ward_step(dt)
	var wy := p.yaw; var wp := p.pitch; var who = null
	if on_help() and lead.is_finite() and near() < help(): var d := (lead - eye()).normalized(); wy = atan2(-d.x, -d.z); wp = asin(clampf(d.y, -1.0, 1.0)); who = lead_on
	# what it follows turned by (ty, tp) in this step: the gun turns with that at once, and smoothly makes up for what it is behind. (Only
	# the second, and it hung 0.06 s behind an eye that turned steadily: with the crosshair right on the mark every round passed behind what flew across)
	wp = clampf(wp, LOW, HIGH); var ty := wrapf(wy - _want.x, -PI, PI) if who == _who else 0.0; var tp := wp - _want.y if who == _who else 0.0; _want = Vector2(wy, wp); _who = who
	var dy := wrapf(wy - yaw, -PI, PI); var dp := wp - pitch; var k := 1.0 - exp(-dt * 16.0)
	var sy := clampf(ty + (dy - ty) * k, -SLEW * dt, SLEW * dt); turn_v = sy / maxf(dt, 0.0001); yaw = wrapf(yaw + sy, -PI, PI); pitch += clampf(tp + (dp - tp) * k, -LIFT * dt, LIFT * dt)
	var e := eye(); p.pos = e - Vector3(0, Player.EYE, 0); if cam == null: return
	var sh := p.shake; p.shake *= exp(-dt * 7); p.feel_v = p.feel(dt, time, sh); p._feel_due = true
	cam.position = e; p._turn(cam, p.pitch + p.recoil_pitch * 0.5, p.yaw, 0.0)
func on_help() -> bool: return raid != null and help() > 0.0
func help() -> float: return (raid.help if raid.help > 0.0 else (AirRaid.HELP if guns != null and guns.look_mode == "touch" else 0.0)) * lerpf(1.0, 0.45, zoom)      # (a finger's aim is helped in 하드모드 too, as with every other gun: Guns.fire)
func near() -> float: return (lead - eye()).normalized().angle_to(dir(player.yaw, player.pitch))

func update(dt: float) -> void:
	now += dt; mat.set_shader_parameter("now", now); fired_t += dt; _dry = maxf(0.0, _dry - dt); _hit_t = maxf(0.0, _hit_t - dt); var live: bool = not game.ended and player.hp > 0.0
	zoom = move_toward(zoom, 1.0 if (guns.ads_held and live) else 0.0, dt * 6.0); _aim(dt)
	if reload_t > 0.0:
		reload_t -= dt
		if reload_t <= 0.0: reload_t = 0.0; belt = BELT; _say("ready")
	var pull: bool = live and (guns.trigger or (guns.auto_fire and on_it))
	if pull and not ready() and _dry <= 0.0 and guns.trigger: _dry = 0.5; Snd.play("empty")
	if belt <= 0 and reload_t <= 0.0 and live: want_reload()
	firing = pull and ready(); spun = move_toward(spun, 1.0 if firing else 0.0, dt * (5.0 if firing else 1.4))
	if firing and spun > 0.55:
		_due += dt * RATE
		while _due >= 1.0 and belt > 0: _due -= 1.0; _shot(_due / RATE)
		fired_t = 0.0; heat = minf(1.0, heat + dt / HOT_T)
		if heat >= 1.0: hot = true; _say("hot")
	else:
		_due = 0.0; if fired_t > 0.35: heat = maxf(0.0, heat - dt / COOL_T)
		if hot and heat <= CALM: hot = false; _say("cool")
	_fly(dt); _show(dt)

## the target nearest where you look, and where to shoot to hit it (as it will be in the middle of the next step, when the rounds aimed by this mark leave)
func _aim(dt: float) -> void:
	lead = Vector3.INF; lead_on = null; on_it = false; if raid == null: return
	var look := dir(player.yaw, player.pitch); var e := eye(); var best := 0.62
	for f in raid.list:
		if not f.live: continue
		var to: Vector3 = f.at - e; var far := to.length(); if far > V * LIFE * 0.97: continue
		var a: float = look.angle_to(to) - 0.05 * float(f.weight); if a < best: best = a; lead_on = f
	if lead_on == null: return
	var m := mouth(); var v: Vector3 = lead_on.vel; var there: Vector3 = lead_on.at + v * dt * 0.5; var rel := there - m; var qa: float = V * V - v.length_squared(); var qb: float = rel.dot(v)
	lead = there + v * ((qb + sqrt(qb * qb + qa * rel.length_squared())) / qa); var far := lead.distance_to(m)
	on_it = way().angle_to((lead - e).normalized()) < raid.girth(lead_on) / far + 0.004

func _shot(late: float) -> void:
	belt = maxi(0, belt - PER); guns.shots += 1; var m := mouth(); var e := eye(); var far := 600.0 if lead_on == null else clampf(lead.distance_to(e), 60.0, V * LIFE)
	var s := SPREAD; var d := (e + way() * far - m).normalized(); d = (d + Vector3(R.randfn(0.0, s), R.randfn(0.0, s), R.randfn(0.0, s)) * 0.6).normalized()
	ro[_i] = m; rd[_i] = d; rt[_i] = now - late; rg[_i] = INF if d.y >= -0.001 else (0.2 - m.y) / d.y / V
	tr.set_instance_transform(_i, Transform3D(Basis(d, Vector3(rt[_i], minf(LIFE, rg[_i]), V), Vector3(26.0, 0.055, 1.0 if _i % 3 == 0 else 0.0)), m)); _i = (_i + 1) % N; _jolt = 0.030
	var little: bool = bool(Store.settings.get("flashLess", false)); ab.boom.glow_at(m + d * 0.5, Vector3.ZERO, 0.045, randf_range(0.36, 0.62) * (0.6 if little else 1.0), 0.4, AirBoom.FLASH)
	if _i % 3 == 0: ab.boom.soft_at(m + d * 0.8, d * 9.0 + Vector3(0, 0.6, 0), randf_range(0.6, 1.1), 0.30, 3.2, AirBoom.FLAK)
	player.shake = maxf(player.shake, 0.050 * (1.0 - 0.45 * zoom)); player.recoil_pitch = minf(player.recoil_pitch + 0.0011, 0.010)

## the rounds in the air: whether one met something in this step
func _fly(dt: float) -> void:
	var list: Array = raid.list if raid != null else []; var m := mouth(); var ds := PackedFloat32Array(); var tol := PackedFloat32Array()
	for f in list: ds.push_back(m.distance_to(f.at) if f.live else -1e6); tol.push_back(V * dt * 1.2 + f.r * 2.0 + 30.0)
	for i in N:
		var age := now - rt[i]; if age > 50.0: continue
		var s := V * age; var end := minf(LIFE, rg[i])
		if age >= end:
			rt[i] = -99.0; tr.set_instance_transform(i, AirBoom.NONE); var p := ro[i] + rd[i] * V * end
			if rg[i] <= LIFE: _ground(p)
			elif i % 3 == 0: ab.boom.flak(p, 0.8)
			continue
		var p1 := ro[i] + rd[i] * s; var p0 := ro[i] + rd[i] * maxf(0.0, s - V * dt)
		for j in ds.size():
			if absf(ds[j] - s) > tol[j]: continue
			var f = list[j]; if not f.live: continue
			var a: Vector3 = p0 - (f.at - f.vel * dt); var ab_: Vector3 = (p1 - f.at) - a; var t := clampf(-a.dot(ab_) / maxf(ab_.length_squared(), 1e-6), 0.0, 1.0)
			if (a + ab_ * t).length() <= raid.girth(f):
				rt[i] = -99.0; tr.set_instance_transform(i, AirBoom.NONE); guns.hits += 1; struck(f, 1.0, f.at - f.vel * dt * (1.0 - t) + (a + ab_ * t) * 0.8); break
func struck(f, dmg: float, p: Vector3) -> void:
	var fell: bool = raid.hit(f, dmg, p)
	if _hit_t <= 0.0 or fell: _hit_t = 0.07; if guns.hitmark.is_valid(): guns.hitmark.call(fell, false)
func _ground(p: Vector3) -> void:
	p.y = maxf(AirbaseArt.lay(p.x, p.z), 0.0); var sea := AirbaseArt.uv(p); if sea.y < AirbaseArt.shore(sea.x) + 4.0: ab.boom.splash(p, 0.5); return
	ab.boom.soft_at(p + Vector3(0, 0.4, 0), Vector3(randf_range(-1, 1), 4.5, randf_range(-1, 1)), 1.0, 0.7, 1.8, AirBoom.DUST); ab.boom.glow_at(p, Vector3.ZERO, 0.08, 1.4, 0.0, AirBoom.FLASH)
	if raid != null: raid.splash(p, 2.6)

## what they shoot back: a streak from p along d for `life` s at `v` m/s
func theirs(p: Vector3, d: Vector3, v: float, life: float) -> void:
	tr.set_instance_transform(N + _j, Transform3D(Basis(d, Vector3(now, life, v), Vector3(16.0, 0.05, 2.0)), p)); _j = (_j + 1) % THEIRS

## the gun as it stands now: turned, raised, its barrels round, its jolt, hot; its lids up while the belt is changed; the flash
func _show(dt: float) -> void:
	var g := ab.gun; g.turn = rad_to_deg(yaw); g.elev = rad_to_deg(pitch); g.low = rad_to_deg(LOW); g.spin = fposmod(g.spin + spun * 2900.0 * dt, 360.0); _jolt *= exp(-dt * 30.0); g.kick = _jolt * randf_range(0.5, 1.0); g.feed = fposmod(g.feed + (RATE * dt if firing else 0.0), 1.0)
	var o := 0.0
	if reload_t > 0.0: var k := 1.0 - reload_t / RELOAD; o = smoothstep(0.04, 0.18, k) * (1.0 - smoothstep(0.80, 0.95, k))
	for i in 3: g.lids[i] = 96.0 * o * (1.0 - 0.12 * i)
	g.pose(); g.mat.set_shader_parameter("heat", smoothstep(0.45, 1.0, heat) * 0.8)
	light.visible = firing and spun > 0.55; if light.visible: light.global_position = mouth() + way() * 0.4; light.light_energy = randf_range(0.6, 2.2)

## the camera's lens, set after the hands' (Guns.update has its own idea of it): the sight's, and how fast it turns under your hand
func view(cam: Camera3D) -> void:
	var z := zoom * zoom * (3.0 - 2.0 * zoom); cam.fov = lerpf(guns.base_fov, guns.base_fov / ZOOM, z) + player.fov_kick * (1.0 - z); player.sens_mul = lerpf(1.0, 0.42, z); player.ads = z
