class_name SinkWater
extends RefCounted
## The dish water in 5-1's sink (1.97.0, C-5: the owner's "싱크대 안에 떨어졌을때 물이 튀면서 철썩! 하는 소리 나게 하기"; till
## then the bowl was dry steel). A metre deep over the bowl's floor (Y), nothing in the way: you stand on the floor as you did,
## the plates still the steps out of it, the first two of them under it now. Whoever falls in throws it up: a crown of water
## round them, drops flying out and falling back (those over the rim leave the counter wet till it dries), rings running out
## to the walls and the foam they raise, your own fall drops on the glass and wet shoes after (ToyHud.splash) and a slap of
## its own (toy_plunge, three takes). As big and as loud as the fall was fast (strength): off the counter nearly all of it,
## one step down the plates only a plop (toy_wade), as every step you take in it. The room's toys and what is thrown in
## splash too, and a shot into it leaves a spurt (a crown a hand wide).
## Its surface is one sheet (WAVE): the bath's net of light and suds over clear blue-green, its waves worked out where they
## are drawn from the last rings (rips); the water in the air one mesh made again each frame there is any (as Squirts').
## All of it a look: its random numbers are its own, the fight's untouched.

const Y := 13.0                 # its surface (the bowl's floor at 12, the counter round it at 15)
const FULL_V := 9.2             # a fall this fast (m/s) throws up all of it (off the counter 8.7, jumping off it 10.9)
const FROM_V := 2.6             # ...this slow nothing
const BIG := 0.3                # from this strong on it is a fall (toy_plunge); under it a step down into it (toy_wade)
const RIPS := 8                 # the rings running out over it at once
const RIP_T := 3.4              # ...each gone after this long
const GRAV := 15.0              # the drops' (a little lighter than yours: they hang a moment at the top)
const MAX_DROPS := 170
const MAX_CROWNS := 12
const WAKE := 0.26              # wading: a ring this often
const WARM := 4

## what is seen of it from the last rings: each [x, z, age, how high]. A ring's wave runs out at 2.5 m/s, wider and lower as it
## goes; the foam it raises on its crest and where it began thins out after it
const WAVE := """shader_type spatial;
render_mode blend_mix, cull_back, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform sampler2D net : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D suds : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 rip[8];
uniform vec4 box;
uniform float still = 1.0;
varying vec2 at;
float hsh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
// how high it stands there, and its slope (x, z)
vec3 sea(vec2 p) {
	float t = TIME * still;
	vec3 s = vec3(0.0);
	vec2 k1 = vec2(1.1, 0.7); vec2 k2 = vec2(-0.8, 1.7); vec2 k3 = vec2(2.6, -1.9);
	float a1 = dot(p, k1) + t * 1.3; float a2 = dot(p, k2) - t * 1.7; float a3 = dot(p, k3) + t * 2.3;
	s.x += 0.016 * sin(a1) + 0.011 * sin(a2) + 0.005 * sin(a3);
	s.yz += 0.016 * cos(a1) * k1 + 0.011 * cos(a2) * k2 + 0.005 * cos(a3) * k3;
	for (int i = 0; i < 8; i++) {
		float amp = rip[i].w;
		if (amp <= 0.0) continue;
		vec2 o = p - rip[i].xy; float d = max(length(o), 0.001); float age = rip[i].z;
		float x = d - 0.2 - 2.5 * age; float w = 0.42 + 0.3 * age;
		float e = exp(-x * x / (w * w)) * amp * exp(-1.15 * age) / (1.0 + 0.25 * d);
		float c = cos(x * 5.2); float sn = sin(x * 5.2);
		s.x += e * c;
		s.yz += o / d * e * (-2.0 * x / (w * w) * c - 5.2 * sn);
	}
	return s;
}
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	VERTEX.y += sea(at).x;
}
void fragment() {
	vec3 s = sea(at);
	vec3 n = normalize(vec3(-s.y, 1.0, -s.z));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float t = TIME * still;
	vec3 to = normalize(VIEW);
	float flat_on = clamp(dot(NORMAL, to), 0.0, 1.0);
	vec3 lines = texture(net, at / 4.6 + s.yz * 0.05 + vec2(t * 0.013, t * 0.008)).rgb;
	vec3 col = mix(vec3(0.085, 0.30, 0.36), vec3(0.34, 0.62, 0.65), smoothstep(0.35, 0.9, lines.g));
	float al = mix(0.86, 0.5, flat_on);
	// the foam: along the walls and in drifts, and where the rings are
	float edge = min(min(at.x - box.x, box.z - at.x), min(at.y - box.y, box.w - at.y));
	float wob = 0.28 * sin(at.x * 1.7 + at.y * 0.9) + 0.22 * sin(at.y * 2.3 - at.x * 1.1 + 1.0);
	float f = 0.85 * smoothstep(0.75, 0.05, edge + wob);
	f = max(f, smoothstep(1.0, 0.45, length((at - vec2(56.9, -31.6)) / vec2(1.9, 1.5)) + wob * 0.5));
	f = max(f, 0.9 * smoothstep(1.0, 0.45, length((at - vec2(64.2, -24.0)) / vec2(1.3, 2.3)) + wob * 0.5));
	for (int i = 0; i < 8; i++) {
		float amp = rip[i].w;
		if (amp <= 0.0) continue;
		float d = length(at - rip[i].xy); float age = rip[i].z; float a = clamp(amp * 5.0, 0.0, 1.0);
		float x = (d - 0.35 - 2.5 * age) / (0.2 + 0.25 * age);
		f = max(f, 1.5 * a * exp(-x * x) * exp(-1.35 * age));
		float in_ = (d + wob * 0.6) / (0.75 + 1.2 * (1.0 - exp(-1.6 * age)));
		f = max(f, 1.35 * a * exp(-in_ * in_ * in_ * in_) * exp(-0.6 * age));
	}
	vec4 b = texture(suds, at / 3.2 + s.yz * 0.03 + vec2(-t * 0.004, t * 0.006));
	float grain = 0.55 + 0.45 * texture(suds, at / 1.3 + vec2(0.37, 0.11)).g;
	float fk = clamp(f * 1.5 * mix(0.35, 1.0, b.a) * grain, 0.0, 0.94);
	col = mix(col, vec3(0.64, 0.72, 0.76) * mix(0.84, 1.04, b.g), fk);
	ALBEDO = col;
	ALPHA = mix(al, 0.96, fk);
	ROUGHNESS = mix(0.09, 0.75, fk);
	SPECULAR = 0.5;
}
"""
static var _wave: Shader

## the water in the air (AIR): the crown's sheet, streaks running up it, thin between them, its top torn into tongues and
## white; and beads, each a drop of water as big as a toy's world makes it (UV2: which way is up on it), clear in its middle,
## dark under its top, the light through it bright along its foot, a glint on its shoulder
const AIR := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
float hsh(vec3 p) { p = fract(p * 0.3183099 + vec3(0.71, 0.113, 0.419)); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hsh(i), hsh(i + vec3(1, 0, 0)), f.x), mix(hsh(i + vec3(0, 1, 0)), hsh(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hsh(i + vec3(0, 0, 1)), hsh(i + vec3(1, 0, 1)), f.x), mix(hsh(i + vec3(0, 1, 1)), hsh(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void fragment() {
	if (UV2.x > 2.0) {   // the sheet: UV.x round it, UV.y up it, COLOR.r its seed, COLOR.g your eye is inside it, COLOR.b how small it is (fewer streaks round it), COLOR.a how much of it is left
		vec2 c = vec2(cos(UV.x), sin(UV.x)) * (1.0 - 0.72 * COLOR.b); float sd = floor(COLOR.r * 31.0 + 0.5); float y = UV.y; float gone = 1.0 - COLOR.a;
		float wide = vn(vec3(c * 4.2 + sd, y * 1.2 - gone * 1.8)); float fine = vn(vec3(c * 15.0 + sd, y * 2.2 - gone * 3.0)); float hair = vn(vec3(c * 42.0 + sd, y * 4.0 - gone * 5.0));
		float top = 0.62 + 0.38 * vn(vec3(c * 6.0 + sd * 2.0, 5.0)); float yy = y / top;
		float torn = smoothstep(1.0, 0.93, yy) * smoothstep(0.12, 0.2, wide * 0.6 + fine * 0.4 + 0.45 * COLOR.a - 0.3 * yy);   // (holes open in it as it thins)
		float lip = smoothstep(0.7, 0.95, yy); float streak = smoothstep(0.45, 0.8, wide) * 0.24 + smoothstep(0.55, 0.85, fine) * 0.34 + smoothstep(0.6, 0.85, hair) * 0.36;
		vec2 g = vec2(UV.x * 19.0, y * 8.0 - gone * 7.0); vec2 id = floor(g); float h1 = hsh(vec3(id, sd)); vec2 q = fract(g) - vec2(0.25 + 0.5 * h1, 0.25 + 0.5 * fract(h1 * 7.3));   // (the spray in it: white specks going up)
		float speck = step(0.45, fract(h1 * 3.7)) * smoothstep(0.17, 0.08, length(q * vec2(1.0, 0.55)) + 0.09 * fract(h1 * 11.0));
		float d = length(VERTEX); float near = COLOR.g > 0.5 ? smoothstep(0.35, 0.8, d) : smoothstep(0.7, 2.6, d);   // (in front of a camera behind you: seen through)
		ALPHA = clamp((0.07 + streak * (0.9 - 0.4 * y) + lip * (0.22 + 0.4 * fine) + 0.7 * speck) * torn * smoothstep(0.0, 0.16, y) * min(1.0, COLOR.a * 1.4) * near, 0.0, 0.9);
		ALBEDO = mix(vec3(0.30, 0.56, 0.68), vec3(0.82, 0.91, 0.95), clamp(streak * 1.3 + lip * 0.8 + speck, 0.0, 1.0));
	} else {
		float r2 = dot(UV, UV); if (r2 > 1.0) discard;
		vec3 n = vec3(UV, sqrt(1.0 - r2)); float up = dot(UV, UV2); float across = UV.x * UV2.y - UV.y * UV2.x;
		float rim = pow(1.0 - n.z, 2.2); float foot = smoothstep(0.1, 0.9, -up) * smoothstep(1.0, 0.75, r2);
		float glint = smoothstep(0.22, 0.12, length(vec2(across + 0.32, up - 0.42))) + 0.6 * smoothstep(0.12, 0.05, length(vec2(across - 0.3, up + 0.46)));
		vec3 col = mix(vec3(0.16, 0.42, 0.52), vec3(0.70, 0.88, 0.93), clamp(foot * 0.9 + rim * 0.55, 0.0, 1.0));
		ALBEDO = mix(col, vec3(0.97, 0.99, 1.0), clamp(glint, 0.0, 1.0));
		ALPHA = clamp(0.14 + 0.62 * rim + 0.5 * foot + glint, 0.0, 0.95) * smoothstep(1.0, 0.86, r2) * COLOR.a;
	}
}
"""
static var _air: Shader
const SEG := 30                                 # the crown: this many pieces round it, each a tongue of its own height
const ROWS := [0.0, 0.25, 0.5, 0.75, 1.0]       # ...and up it

var box: Array                                  # the bowl: [minx, minz, maxx, maxz]
var rim := 15.0                                 # the counter round it
var node: Node3D                                # all of it (under the room's group)
var surf: MeshInstance3D
var mat: ShaderMaterial
var air: MeshInstance3D
var sq: Squirts                                 # the counter's wet patches (as the water gun's)
var rips: Array = []                            # each [x, z, age (under 0: not yet), how high]
var drops: Array = []                           # each [where, how fast, how big, age (under 0: not yet)]
var crowns: Array = []                          # each [where, age, how strong, its own seed, which way it leans, how wide (1: a body's)]
var inside := false                             # you are in it
var falls := 0                                  # how many splashes there have been of your own, and how strong the last was
var last_k := 0.0
var soak := 0.0                                 # ...the drops on the glass and the wet shoes it gives you (main takes it)
var _vy := 0.0
var _wake_t := 0.0
var _flat := true                               # (no ring on it: the shader told so)
var _foes := {}                                 # the toys in it (their ids)
var _plip := 0.0
var _rng := RandomNumberGenerator.new()
var _warm_n := 0

func over(x: float, z: float) -> bool: return x > box[0] and x < box[2] and z > box[1] and z < box[3]
## how much of the water a fall at v m/s throws up (0..1)
static func strength(v: float) -> float: return clampf((v - FROM_V) / (FULL_V - FROM_V), 0.0, 1.0)

func build(G: Node3D, b: Array, counter: float) -> void:
	box = b; rim = counter; _rng.seed = 1701
	node = Node3D.new(); G.add_child(node)
	if _wave == null: _wave = Shader.new(); _wave.code = WAVE
	mat = ShaderMaterial.new(); mat.shader = _wave
	mat.set_shader_parameter("net", BathTex.bathwater()); mat.set_shader_parameter("suds", BathTex.suds())
	mat.set_shader_parameter("box", Vector4(b[0], b[1], b[2], b[3])); mat.set_shader_parameter("still", 0.0 if bool(Store.settings.get("motionLess", false)) else 1.0)
	surf = MeshInstance3D.new(); surf.mesh = _sheet(); surf.material_override = mat; surf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; surf.position.y = Y; surf.extra_cull_margin = 1.0; node.add_child(surf)
	if _air == null: _air = Shader.new(); _air.code = AIR
	var am := ShaderMaterial.new(); am.shader = _air; am.render_priority = 2   # (over the surface it flies over)
	air = MeshInstance3D.new(); air.mesh = ArrayMesh.new(); air.material_override = am; air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; air.visible = false
	air.custom_aabb = AABB(Vector3(float(b[0]) - 12.0, 8.0, float(b[1]) - 12.0), Vector3(float(b[2]) - float(b[0]) + 24.0, 20.0, float(b[3]) - float(b[1]) + 24.0)); node.add_child(air)
	sq = Squirts.new(); sq.root = node; sq._ready_meshes(); Squirts._wet_tris(); _tell()
	_uv.clear(); _bead(Vector3(b[0], Y, b[1]), Vector3.ZERO, 0.001, Vector3(b[0], Y + 9.0, b[1])); _cs.fill(Color(0, 0, 0, 0)); _show()   # (a speck of it, seen through, drawn from the start: its shader made ready before the first fall, not at it)
	_warm_n = WARM; air.extra_cull_margin = 16384.0

## its surface: a sheet of squares about 0.45 a side, for the waves to bend
func _sheet() -> ArrayMesh:
	var nx := ceili((float(box[2]) - float(box[0])) / 0.45); var nz := ceili((float(box[3]) - float(box[1])) / 0.45)
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var ix := PackedInt32Array()
	for j in nz + 1:
		for i in nx + 1: vs.push_back(Vector3(lerpf(box[0], box[2], float(i) / nx), 0.0, lerpf(box[1], box[3], float(j) / nz))); ns.push_back(Vector3.UP)
	for j in nz:
		for i in nx: var a := j * (nx + 1) + i; ix.append_array([a, a + 1, a + nx + 2, a, a + nx + 2, a + nx + 1])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

# ---------------- what goes into it ----------------
## something goes into it at 'at' at v m/s, going 'way' (x, z) as it does; you: your own fall (the glass, your shoes)
func fall(at: Vector3, v: float, way := Vector2.ZERO, you := false) -> void:
	var k := strength(v)
	if k < BIG:
		ring(at, 0.045 + 0.12 * k); _spray(at, 5 + roundi(14.0 * k), 0.35 + 0.5 * k, way)
		LivingFx.sfx("toy_wade", 0.6 + 0.8 * k, at)
	else:
		ring(at, 0.10 + 0.14 * k); ring(at, 0.06 + 0.08 * k, -0.30)
		_throw(at, k, way * 0.09, 1.0)
		_spray(at, roundi(24.0 + 66.0 * k), k, way)
		LivingFx.sfx("toy_plunge", 0.5 + 0.6 * k, at, 1.14 - 0.16 * k + _rng.randf_range(-0.025, 0.025))
	if not you: return
	falls += 1; last_k = k
	if k < BIG: return
	soak = maxf(soak, k); Snd.buzz(roundi(20.0 + 25.0 * k))

func _throw(at: Vector3, k: float, lean: Vector2, wide: float) -> void:
	crowns.push_back([Vector3(at.x, Y, at.z), 0.0, k, _rng.randf() * 100.0, lean, wide])
	while crowns.size() > MAX_CROWNS: crowns.pop_front()

## a ring running out over it from 'at', 'high' at its start, 'when' (under 0: that much later)
func ring(at: Vector3, high: float, when := 0.0) -> void:
	rips.push_back([at.x, at.z, when, high])
	while rips.size() > RIPS: rips.pop_front()

func _spray(at: Vector3, n: int, k: float, way: Vector2, from := 0.46) -> void:
	for i in n:
		if drops.size() >= MAX_DROPS: return
		var a := _rng.randf() * TAU; var out := _rng.randf_range(0.8, 3.4) * (0.45 + 0.55 * k); var up := _rng.randf_range(2.6, 8.2) * (0.35 + 0.65 * k)
		if k > 0.5 and i % 6 == 0: out = _rng.randf_range(3.2, 6.4) * k; up = _rng.randf_range(7.4, 10.6) * (0.4 + 0.6 * k)   # (over the rim: the counter gets wet)
		var big := _rng.randf(); var r := lerpf(0.016, 0.075, big * big * big) * (0.7 + 0.4 * k)
		drops.push_back([Vector3(at.x + cos(a) * from, Y + 0.02, at.z + sin(a) * from), Vector3(cos(a) * out + way.x * 0.22, up, sin(a) * out + way.y * 0.22), r, -_rng.randf() * 0.09])

## you take a step in it (main's step_sound): the water about your legs in place of the floor's sound. false: you are not in it
func step(p: Player) -> bool:
	if not inside: return false
	var f := clampf(p.speed_xz / 8.0, 0.3, 1.0); var v := Vector2(p.vel.x, p.vel.z)
	_spray(Vector3(p.pos.x, Y, p.pos.z), 3 + roundi(4.0 * f), 0.12 + 0.2 * f, v * 1.6); LivingFx.sfx("toy_wade", 0.42 + 0.3 * f, Vector3(p.pos.x, Y, p.pos.z)); return true

## a shot along o + d (up to 'far') that goes in or comes out: a spurt where it does
func shot(o: Vector3, d: Vector3, far: float) -> void:
	if absf(d.y) < 1e-4: return
	var s := (Y - o.y) / d.y
	if s <= 0.0 or s >= far: return
	var q := o + d * s
	if not over(q.x, q.z): return
	ring(q, 0.04); _spray(q, 6, 0.42, Vector2.ZERO, 0.1); _throw(q, 0.0, Vector2(d.x, d.z) * 0.12, 0.2)
	if _plip <= 0.0: _plip = 0.09; LivingFx.sfx("toy_plop", 0.45, q)

## the room's toys and what is thrown, after they have moved (main): each splashes as it goes in
func watch(foes: Array, things: Array) -> void:
	for e in foes:
		var q: Vector3 = e.pos
		if q.y >= Y - 0.02 or not over(q.x, q.z): _foes.erase(e.get_instance_id()); continue
		if _foes.has(e.get_instance_id()): continue
		_foes[e.get_instance_id()] = true; fall(q, 6.4)
	for g: Dictionary in things:
		if g.has("wet"): continue
		var q: Vector3 = g.pos
		if q.y >= Y or q.y < rim - 4.0 or not over(q.x, q.z): continue
		g.wet = true; ring(q, 0.07); _spray(q, 14, 0.6, Vector2.ZERO, 0.22); _throw(q, 0.22, Vector2.ZERO, 0.5); LivingFx.sfx("toy_plop", 0.8, q)

# ---------------- each frame ----------------
func update(dt: float, p: Player) -> void:
	_plip -= dt
	var under := over(p.pos.x, p.pos.z) and p.pos.y < Y - 0.02
	if under and not inside: fall(Vector3(p.pos.x, Y, p.pos.z), maxf(-p.vel.y, _vy), Vector2(p.vel.x, p.vel.z), true)
	inside = under; _vy = -p.vel.y
	if inside and p.speed_xz > 1.2:
		_wake_t -= dt
		if _wake_t <= 0.0: _wake_t = WAKE; ring(p.pos, 0.022 + 0.02 * clampf(p.speed_xz / 8.0, 0.0, 1.0))
	else: _wake_t = 0.0
	var i := 0
	while i < rips.size():
		rips[i][2] = float(rips[i][2]) + dt
		if float(rips[i][2]) > RIP_T: rips.remove_at(i)
		else: i += 1
	if not rips.is_empty() or not _flat: _tell()
	_fly(dt); sq.update(dt)
	if _warm_n > 0:
		_warm_n -= 1
		if _warm_n == 0: air.visible = false; air.extra_cull_margin = 0.0
	elif not drops.is_empty() or not crowns.is_empty() or air.visible: _draw()

## the rings to the surface's shader
func _tell() -> void:
	var out := PackedVector4Array(); out.resize(RIPS)
	for i in mini(rips.size(), RIPS):
		var r: Array = rips[i]
		if float(r[2]) >= 0.0: out[i] = Vector4(r[0], r[1], r[2], float(r[3]) * smoothstep(RIP_T, RIP_T * 0.6, float(r[2])))
	_flat = rips.is_empty(); mat.set_shader_parameter("rip", out)

func _fly(dt: float) -> void:
	for i in range(crowns.size() - 1, -1, -1):
		crowns[i][1] = float(crowns[i][1]) + dt
		if float(crowns[i][1]) >= _crown_t(crowns[i][2]): crowns.remove_at(i)
	var i := 0
	while i < drops.size():
		var d: Array = drops[i]; d[3] = float(d[3]) + dt
		if float(d[3]) < 0.0: i += 1; continue
		var v: Vector3 = d[1]; v.y -= GRAV * dt; d[1] = v; var q: Vector3 = (d[0] as Vector3) + v * dt; d[0] = q
		var gone := q.y < Y - 0.05
		if v.y < 0.0 and q.y < rim and not over(q.x, q.z):   # (over the rim: down on the counter, wet where it lands)
			gone = true
			if float(d[2]) > 0.016 and q.y > rim - 0.6:
				var xf := Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(q.x, rim + Squirts.OFF * 2.0, q.z)); var r := float(d[2]) * _rng.randf_range(2.2, 4.2)
				sq.wet.push_back([xf, r, 0.0, Squirts.wet_pts(xf, r)]); sq._ready_meshes(); sq._wet_due = true
				while sq.wet.size() > Squirts.MAX_WET: sq.wet.pop_front()
		elif gone and float(d[2]) > 0.034 and rips.size() < RIPS - 2: ring(q, 0.012)
		if gone: drops.remove_at(i)
		else: i += 1

static func _crown_t(k: float) -> float: return 0.5 + 0.22 * k

# ---------------- the water in the air ----------------
var _vs := PackedVector3Array(); var _cs := PackedColorArray(); var _uv := PackedVector2Array(); var _up := PackedVector2Array(); var _ix := PackedInt32Array()
func _draw() -> void:
	air.visible = false
	var cam := node.get_viewport().get_camera_3d() if node.is_inside_tree() else null
	if cam == null or (drops.is_empty() and crowns.is_empty()): return
	var eye := cam.global_position
	_vs.clear(); _cs.clear(); _uv.clear(); _up.clear(); _ix.clear()
	for c: Array in crowns: _crown(c, eye)
	for d: Array in drops:
		if float(d[3]) >= 0.0: _bead(d[0], d[1], d[2], eye)
	if not _vs.is_empty(): _show()
func _show() -> void:
	var m: ArrayMesh = air.mesh; m.clear_surfaces()
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = _vs; arr[Mesh.ARRAY_COLOR] = _cs; arr[Mesh.ARRAY_TEX_UV] = _uv; arr[Mesh.ARRAY_TEX_UV2] = _up; arr[Mesh.ARRAY_INDEX] = _ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); air.visible = true

## the crown round a fall: a thin wall of water thrown up and out, flung furthest the way you were going, thinning as it falls
## back (its streaks and its torn top: AIR)
func _crown(c: Array, eye: Vector3) -> void:
	var at: Vector3 = c[0]; var k: float = c[2]; var sd: float = c[3]; var lean: Vector2 = c[4]; var u := clampf(float(c[1]) / _crown_t(k), 0.0, 1.0)
	var wide: float = c[5]; var out := lerpf(0.45, 1.05 + 0.6 * k, 1.0 - (1.0 - u) * (1.0 - u)) * wide; var tall := (0.6 + 1.7 * k) * 4.0 * u * (1.0 - u) + 0.05
	var b := _vs.size(); var n := ROWS.size(); var col := Color(fposmod(sd, 1.0), 1.0 if Vector2(eye.x - at.x, eye.z - at.z).length() < out + 0.2 else 0.0, 1.0 - wide, 1.0 - u * u)
	for j in SEG + 1:
		var a := TAU * j / SEG; var dir := Vector2(cos(a), sin(a)); var high := 0.82 + 0.13 * sin(a * 3.0 + sd) + 0.09 * sin(a * 7.0 + sd * 2.3) + 0.3 * dir.dot(lean)   # (thrown higher the way you were going)
		for q in n:
			var f: float = ROWS[q]; var r := out + (0.16 + 0.55 * u) * f * f * wide
			_vs.push_back(Vector3(at.x + dir.x * r + lean.x * f, at.y + tall * f * high, at.z + dir.y * r + lean.y * f)); _cs.push_back(col); _uv.push_back(Vector2(a, f)); _up.push_back(Vector2(9.0, 9.0))
	for j in SEG:
		for q in n - 1:
			var p0 := b + j * n + q; var p1 := p0 + n
			_ix.append_array([p0, p1, p0 + 1, p0 + 1, p1, p1 + 1])

## a drop of it: a bead facing you, drawn out a little along its way (AIR)
func _bead(p: Vector3, v: Vector3, r: float, eye: Vector3) -> void:
	var to := eye - p; var dist := to.length(); var near := smoothstep(0.25, 0.7, dist)
	if near <= 0.0: return
	r = maxf(r, dist * 0.0016); to /= dist
	var al := v - to * v.dot(to); var sp := al.length()
	al = al / sp if sp > 0.2 else Vector3.UP
	var sd := al.cross(to).normalized(); al = to.cross(sd); var lng := al * r * (1.0 + minf(sp * 0.07, 0.6)); var wid := sd * r
	var b := _vs.size(); var up := Vector2(sd.y, al.y); up = up.normalized() if up.length() > 0.05 else Vector2(0.0, 1.0); var col := Color(0.0, 0.0, 0.0, near)
	_vs.append_array([p - wid - lng, p + wid - lng, p + wid + lng, p - wid + lng]); _cs.append_array([col, col, col, col])
	_uv.append_array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]); _up.append_array([up, up, up, up]); _ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
