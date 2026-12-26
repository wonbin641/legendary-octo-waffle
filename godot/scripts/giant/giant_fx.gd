class_name GiantFx
extends Node3D
## What goes with the giant of lightning wherever he is: the white steam off his shoulders, the dust and the smoke his blows
## throw up, the lightning at them (white within, gold round it), sparks, the ring of a shock, and the bits that fly. Nothing
## in here lights anything (a lamp more would have every shader made anew on the web): a flash is for whoever plays it, the
## room's own lights up for a moment (GiantFilm).
## What only flies and falls (Bits, Sparks) is worked out in its shader from where, when and how it was thrown: any number of
## them cost the processor nothing.

var eye := Vector3.ZERO                    # where the camera is
var sun := Vector3(0.42, 0.80, 0.42)       # where the light on the clouds comes from
var lit := Vector3(1.02, 0.97, 0.90); var dim := Vector3(0.40, 0.37, 0.36)   # the clouds' two sides
var top := 1000.0                          # the ceiling over them
var slim := 0.0                            # (the fight: a bolt nearer to the eye than this is drawn as thin as it is there, and does not fill the screen)
var clock := 0.0
var clouds: Clouds; var sparks: Sparks; var bits := {}
var _bolts: Array = []; var _bolt_mi: MeshInstance3D; var _bolt_t := 0.0
var _rings: Array = []

static var _sh := {}
static func shader(name: String, code: String) -> Shader:
	if not _sh.has(name): var s := Shader.new(); s.code = code.replace("//ALBEDO", Gfx.ALBEDO_GLSL); _sh[name] = s
	return _sh[name]

func _init() -> void:
	name = "GiantFx"; clouds = Clouds.new(); add_child(clouds.mi); sparks = Sparks.new(); add_child(sparks.mi)
	_bolt_mi = MeshInstance3D.new(); _bolt_mi.name = "Bolts"; _bolt_mi.mesh = ArrayMesh.new(); var m := ShaderMaterial.new(); m.shader = shader("bolt", BOLT); m.render_priority = 3; _bolt_mi.material_override = m; _off(_bolt_mi); add_child(_bolt_mi)
	for i in 3:
		var r := MeshInstance3D.new(); r.name = "Ring%d" % i; var q := QuadMesh.new(); q.size = Vector2(2, 2); r.mesh = q; var rm := ShaderMaterial.new(); rm.shader = shader("ring", RING); rm.render_priority = 2; r.material_override = rm; r.visible = false; _off(r); add_child(r); _rings.push_back({"mi": r, "m": rm, "t": 9.0, "d": 1.0})
static func _off(n: GeometryInstance3D) -> void: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 500, 800))

func frame(dt: float, eye_: Vector3) -> void:
	clock += dt; eye = eye_; clouds.step(dt, self); sparks.mat.set_shader_parameter("now", clock)
	for k: String in bits: (bits[k] as Bits).mat.set_shader_parameter("now", clock)
	_draw_bolts(dt)
	for r: Dictionary in _rings:
		if r.t < r.d: r.t += dt; var k := clampf(r.t / r.d, 0.0, 1.0); r.mi.visible = k < 1.0; r.mi.scale = Vector3.ONE * lerpf(r.r0, r.r1, 1.0 - pow(1.0 - k, 2.6)); r.m.set_shader_parameter("k", k)
func clear() -> void:
	clouds.n = 0; clouds.show_(self); _bolts.clear(); _draw_bolts(0.0)
	for r: Dictionary in _rings: r.t = 9.0; r.mi.visible = false

# ---------------- clouds: steam, dust, smoke ----------------
const CLOUD := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D puff : filter_linear_mipmap, repeat_disable;   // sixteen of them: their lean, how deep in a fold, how thick
uniform vec3 sun; uniform vec3 lit; uniform vec3 dim; uniform float top = 1000.0;   // (top: the ceiling's height)
varying vec3 wp; varying flat vec4 how; varying flat vec2 turn; varying flat float size_;
//ALBEDO
void vertex() {
	size_ = length(MODEL_MATRIX[0].xyz); how = INSTANCE_CUSTOM; float c = cos(how.x); float s = sin(how.x); turn = vec2(c, s);
	vec2 q = vec2(c * VERTEX.x - s * VERTEX.y, s * VERTEX.x + c * VERTEX.y) * size_;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX = vec3(q, 0.0); wp = MODEL_MATRIX[3].xyz + INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y;
}
void fragment() {
	float t = floor(how.y + 0.5); float soft = step(15.5, t); t -= 16.0 * soft; vec4 k = texture(puff, (vec2(mod(t, 4.0), floor(t / 4.0)) + clamp(UV, 0.01, 0.99)) * 0.25);
	vec2 n = k.rg * 2.0 - 1.0; n = vec2(turn.x * n.x - turn.y * n.y, turn.y * n.x + turn.x * n.y); vec3 l = normalize((VIEW_MATRIX * vec4(sun, 0.0)).xyz);
	float d = clamp(dot(vec3(n, sqrt(max(1.0 - dot(n, n), 0.0))), l) * 0.62 + 0.42, 0.0, 1.0);
	d = mix(d, 0.45 + 0.55 * d, soft); vec3 c = COLOR.rgb * mix(dim, lit, d) * mix(mix(0.72, 0.90, soft), 1.06, k.b);
	c += vec3(1.7, 0.62, 0.13) * how.z * (0.35 + 1.1 * (1.0 - k.b)) * (0.5 + 0.8 * k.a);   // (fire in the folds of a blast)
	float worn = how.w; float a = smoothstep(worn * 0.80, worn * 0.80 + 0.42, k.a);          // (its thin parts go first)
	if (soft > 0.5) { float r = length(UV - 0.5) * 2.0; a = smoothstep(worn * 0.55, worn * 0.55 + 0.95, k.a) * (1.0 - smoothstep(0.18, 0.92, r)) * mix(0.55, 1.15, k.b); }   // (steam has no edge)
	a *= COLOR.a * clamp((wp.y + size_ * 0.05) / (size_ * 0.22), 0.0, 1.0) * smoothstep(1.5, 9.0, -VERTEX.z) * clamp((top - wp.y) / (size_ * 0.35), 0.0, 1.0);   // (soft where it meets the floor, and where it comes at the lens)
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	a = pow(a, 1.25);   // (mixed in light here, on the finished picture there)
#endif
	ALBEDO = albedo_of(c); ALPHA = a;
}
"""
class Clouds:
	const MAX := 460
	var mi := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); var mat := ShaderMaterial.new(); var n := 0; var rng := RandomNumberGenerator.new()
	var p := PackedVector3Array(); var v := PackedVector3Array(); var age := PackedFloat32Array(); var life := PackedFloat32Array(); var s0 := PackedFloat32Array(); var s1 := PackedFloat32Array()
	var ang := PackedFloat32Array(); var spin := PackedFloat32Array(); var tile := PackedFloat32Array(); var heat := PackedFloat32Array(); var col := PackedColorArray(); var drag := PackedFloat32Array(); var rise := PackedFloat32Array(); var buf := PackedFloat32Array()
	func _init() -> void:
		rng.seed = 4401; var q := QuadMesh.new(); q.size = Vector2.ONE; mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = MAX; mm.visible_instance_count = 0
		mat.shader = GiantFx.shader("cloud", CLOUD); mat.set_shader_parameter("puff", Gfx.pic("res://art/giant/giant_puff.webp")); mat.render_priority = 1; mi.name = "Clouds"; mi.multimesh = mm; mi.material_override = mat; GiantFx._off(mi)
		p.resize(MAX); v.resize(MAX); col.resize(MAX); age.resize(MAX); life.resize(MAX); s0.resize(MAX); s1.resize(MAX); ang.resize(MAX); spin.resize(MAX); tile.resize(MAX); heat.resize(MAX); drag.resize(MAX); rise.resize(MAX); buf.resize(MAX * 20)
	## one: where, how fast, how long, from which size to which, its colour (alpha: how thick), then what slows it, what lifts it, fire in it; thin: a wisp
	func add(at: Vector3, vel: Vector3, t: float, a: float, b: float, c: Color, drag_ := 1.2, rise_ := 0.0, thin := false, fire := 0.0, soft := false) -> void:
		var i := n
		if n >= MAX:   # (full: the oldest of a few goes)
			i = rng.randi() % MAX
			for j in 6: var o := rng.randi() % MAX; i = o if age[o] / life[o] > age[i] / life[i] else i
		else: n += 1
		p[i] = at; v[i] = vel; age[i] = 0.0; life[i] = t; s0[i] = a; s1[i] = b; col[i] = c; drag[i] = drag_; rise[i] = rise_; heat[i] = fire; ang[i] = rng.randf() * TAU; spin[i] = rng.randf_range(-0.35, 0.35); tile[i] = float(rng.randi_range(10, 15) if thin else rng.randi_range(0, 9)) + (16.0 if soft else 0.0)
	func step(dt: float, fx: GiantFx) -> void:
		var i := 0
		while i < n:
			age[i] += dt
			if age[i] >= life[i]:
				n -= 1
				p[i] = p[n]; v[i] = v[n]; age[i] = age[n]; life[i] = life[n]; s0[i] = s0[n]; s1[i] = s1[n]; ang[i] = ang[n]; spin[i] = spin[n]; tile[i] = tile[n]; heat[i] = heat[n]; col[i] = col[n]; drag[i] = drag[n]; rise[i] = rise[n]
				continue
			var w := v[i] * maxf(1.0 - drag[i] * dt, 0.0); w.y += rise[i] * dt; var up := fx.top - 1.0 - p[i].y - s0[i]
			if up < 5.0 and w.y > 0.0: w.x += signf(w.x) * w.y * dt * 2.0; w.y *= clampf(up / 5.0, 0.0, 1.0)   # (under a ceiling it goes along it)
			v[i] = w; p[i] += w * dt; ang[i] += spin[i] * dt; heat[i] *= exp(-dt * 3.4); i += 1
		show_(fx)
	func show_(fx: GiantFx) -> void:
		mm.visible_instance_count = n
		if n == 0: return
		mat.set_shader_parameter("sun", fx.sun); mat.set_shader_parameter("lit", fx.lit); mat.set_shader_parameter("dim", fx.dim); mat.set_shader_parameter("top", fx.top)
		var order := PackedInt64Array(); order.resize(n)
		for i in n: order[i] = -int(p[i].distance_squared_to(fx.eye) * 4.0) * 512 + i   # (the farthest first)
		order.sort(); var o := 0
		for q in n:
			var i := posmod(order[q], 512); var k := age[i] / life[i]; var s := lerpf(s0[i], s1[i], 1.0 - (1.0 - k) * (1.0 - k)); var at := p[i]; var c := col[i]
			buf[o] = s; buf[o + 1] = 0.0; buf[o + 2] = 0.0; buf[o + 3] = at.x; buf[o + 4] = 0.0; buf[o + 5] = s; buf[o + 6] = 0.0; buf[o + 7] = at.y; buf[o + 8] = 0.0; buf[o + 9] = 0.0; buf[o + 10] = s; buf[o + 11] = at.z
			buf[o + 12] = c.r; buf[o + 13] = c.g; buf[o + 14] = c.b; buf[o + 15] = c.a * minf(k * 9.0, 1.0) * minf((1.0 - k) * 2.2, 1.0); buf[o + 16] = ang[i]; buf[o + 17] = tile[i]; buf[o + 18] = heat[i]; buf[o + 19] = k; o += 20
		mm.buffer = buf

## a burst of dust round a place: n puffs thrown out at 'speed' (flat: along the floor), growing to 'size'
func dust(at: Vector3, count: int, speed: float, size: float, c: Color, life := 2.2, flat := 0.35, dir := Vector3.ZERO, fire := 0.0) -> void:
	var R := clouds.rng
	for i in count:
		var a := TAU * (i + R.randf()) / count; var d := Vector3(cos(a), R.randf_range(0.1, 1.0) * flat, sin(a)) * R.randf_range(0.35, 1.0) + dir * R.randf_range(0.4, 1.1); var s := size * R.randf_range(0.65, 1.2); var sh := R.randf_range(0.86, 1.08)
		clouds.add(at + d * size * 0.35, d * speed, life * R.randf_range(0.65, 1.15), s * 0.32, s, Color(c.r * sh, c.g * sh, c.b * sh, c.a), 2.3, 0.6, false, fire * R.randf_range(0.5, 1.2))
## the steam off a shoulder: a puff now and then ('due' kept by whoever asks), up and back
func steam(at: Vector3, vel: Vector3, size := 1.0, a := 0.55, c := Color(1.0, 0.995, 0.985)) -> void:
	var R := clouds.rng; var thin := R.randf() < 0.42; var q := Vector3(R.randf_range(-1, 1), R.randf_range(-0.4, 0.6), R.randf_range(-1, 1))
	clouds.add(at + q * 0.5 * size, vel * R.randf_range(0.75, 1.15) + q * 1.1 * size, R.randf_range(1.3, 2.4), 1.9 * size, R.randf_range(5.0, 8.5) * size, Color(c, a * (1.25 if thin else 1.0)), 0.5, 1.4 * size, thin, 0.0, true)
## a finger of smoke shot out of a blow: a row of puffs along 'to', the farther the faster and the thinner
func jet(at: Vector3, to: Vector3, n: int, size: float, c: Color, life := 2.6) -> void:
	var R := clouds.rng
	for i in n: var k := (i + 1.0) / n; clouds.add(at + to * 0.10 * k, to * k * R.randf_range(1.02, 1.10) * 1.55, life * R.randf_range(0.8, 1.1), size * lerpf(0.55, 0.30, k), size * lerpf(1.35, 0.80, k), Color(c, c.a * lerpf(1.0, 0.80, k)), 1.55, -1.5, i % 3 > 0, 0.0, true)

# ---------------- lightning ----------------
const BOLT := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
//ALBEDO
void fragment() {
	float x = abs(UV.x); float core = 1.0 - smoothstep(0.08, 0.24, x); float halo = pow(max(1.0 - x, 0.0), 2.8);
	float near_ = smoothstep(0.6, 4.5, length(VERTEX));   // (one that goes by right before your eyes is no wall of white)
	ALBEDO = albedo_of((vec3(1.0, 0.95, 0.80) * core * 2.4 + vec3(1.0, 0.62, 0.17) * halo * 0.62) * COLOR.a * near_); ALPHA = 1.0;
}
"""
## one from a to b for 'life' seconds, w wide, jagged by 'jag' of its length; it leaps to a new way 25 times a second.
## 'arms': how many branches
func bolt(a: Vector3, b: Vector3, life := 0.22, w := 1.0, jag := 0.16, arms := 2, power := 1.0) -> void: _bolts.push_back({"a": a, "b": b, "t": 0.0, "life": life, "w": w, "jag": jag, "arms": arms, "p": power, "seed": clouds.rng.randi()}); _bolt_t = 0.0
func bolts_on() -> int: return _bolts.size()
func _draw_bolts(dt: float) -> void:
	for b: Dictionary in _bolts: b.t += dt
	_bolts = _bolts.filter(func(b: Dictionary) -> bool: return b.t < b.life)
	_bolt_t -= dt; var am := _bolt_mi.mesh as ArrayMesh
	if _bolts.is_empty():
		if am.get_surface_count() > 0: am.clear_surfaces()
		return
	if _bolt_t > 0.0: return
	_bolt_t = 0.04; am.clear_surfaces(); var vs := PackedVector3Array(); var uv := PackedVector2Array(); var cs := PackedColorArray(); var ix := PackedInt32Array(); var R := clouds.rng
	for b: Dictionary in _bolts:
		var k: float = b.t / b.life; var al: float = b.p * (1.0 - k * k) * R.randf_range(0.55, 1.0); var pts := _jag(b.a, b.b, b.jag, 5, R); _ribbon(pts, b.w, b.w * 0.45, al, vs, uv, cs, ix)
		for j in int(b.arms): var i := R.randi_range(6, pts.size() - 6); var d := ((b.b as Vector3) - (b.a as Vector3)); var e := pts[i] + (d * 0.32 + Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), R.randf_range(-1, 1)) * d.length() * 0.24) * R.randf_range(0.5, 1.0); _ribbon(_jag(pts[i], e, b.jag * 1.2, 4, R), b.w * 0.5, 0.05, al * 0.7, vs, uv, cs, ix)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = vs; A[Mesh.ARRAY_TEX_UV] = uv; A[Mesh.ARRAY_COLOR] = cs; A[Mesh.ARRAY_INDEX] = ix; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
static func _jag(a: Vector3, b: Vector3, jag: float, lv: int, R: RandomNumberGenerator) -> PackedVector3Array:
	var pts := PackedVector3Array([a, b]); var amp := a.distance_to(b) * jag
	for l in lv:
		var q := PackedVector3Array()
		for i in pts.size() - 1: q.push_back(pts[i]); q.push_back((pts[i] + pts[i + 1]) * 0.5 + Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), R.randf_range(-1, 1)) * amp)
		q.push_back(pts[pts.size() - 1]); pts = q; amp *= 0.52
	return pts
func _ribbon(pts: PackedVector3Array, w0: float, w1: float, al: float, vs: PackedVector3Array, uv: PackedVector2Array, cs: PackedColorArray, ix: PackedInt32Array) -> void:
	var m := pts.size(); var o := vs.size()
	for i in m:
		var d := pts[mini(i + 1, m - 1)] - pts[maxi(i - 1, 0)]; var s := d.cross(pts[i] - eye).normalized() * lerpf(w0, w1, float(i) / (m - 1))
		if slim > 0.0: s *= clampf(pts[i].distance_to(eye) / slim, 0.05, 1.0)
		for e in [-1.0, 1.0]: vs.push_back(pts[i] + s * e); uv.push_back(Vector2(e, 0)); cs.push_back(Color(1, 1, 1, al))
		if i > 0: var q := o + i * 2; ix.append_array(PackedInt32Array([q - 2, q - 1, q, q - 1, q + 1, q]))

# ---------------- the ring of a shock ----------------
const RING := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform float k = 0.0; uniform vec3 tint_ = vec3(1.0, 0.97, 0.90); uniform float thick = 0.5;
//ALBEDO
float h(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void fragment() {
	// smooth without, torn within: long thin teeth, no two alike, that draw in as it spreads
	vec2 q = UV * 2.0 - 1.0; float r = length(q); float a = (atan(q.y, q.x) / 6.28319 + 0.5) * 96.0; float i = floor(a); float f = fract(a); float m = 0.15 + 0.7 * h(i + 3.7); float up = f < m ? f / m : (1.0 - f) / (1.0 - m);
	float j = up * (0.18 + 0.82 * h(i) * h(i)) + 0.30 * h(floor(a / 5.0) + 0.5); float in_ = 0.945 - (0.050 + 0.30 * j) * (1.0 - 0.72 * k);
	float al = smoothstep(in_ - 0.012, in_ + 0.014, r) * (1.0 - smoothstep(0.975, 1.0, r)) * (0.62 + 0.38 * smoothstep(0.80, 0.97, r)); ALBEDO = albedo_of(tint_); ALPHA = al * (1.0 - k * k) * thick;
}
"""
## a ring round 'at' facing n, from r0 to r1 in d seconds
func ring(at: Vector3, nrm: Vector3, r0: float, r1: float, d: float, thick := 0.5) -> void:
	var r: Dictionary = _rings[0]
	for q: Dictionary in _rings: r = q if q.t / q.d > r.t / r.d else r
	r.t = 0.0; r.d = d; r.r0 = r0; r.r1 = r1; r.mi.position = at; r.m.set_shader_parameter("thick", thick); r.mi.basis = Basis.looking_at(nrm, Vector3.UP if absf(nrm.y) < 0.9 else Vector3.BACK)

# ---------------- what flies and falls, in its shader ----------------
## how high it is t seconds after it left h over where it comes to lie, going up at vy (two hops more, each lower), how far
## along its way it is (1: as far as a second's flight), and how much of its tumbling is done
const FALL := """
uniform float now = 0.0; uniform float g = 38.0; uniform float wall = 1000.0;
vec3 fall(float t, float h, float vy) {
	float u1 = sqrt(max(vy * vy + 2.0 * g * h, 0.0001)); float t1 = (vy + u1) / g; float u2 = u1 * 0.34; float t2 = t1 + 2.0 * u2 / g; float u3 = u2 * 0.34; float t3 = t2 + 2.0 * u3 / g;
	if (t < t1) return vec3(h + vy * t - 0.5 * g * t * t, t, 0.82 * t / t1);
	float s = min(t, t3) - t1; float T = t3 - t1 + 0.02; float y = 0.0;
	if (t < t2) y = u2 * s - 0.5 * g * s * s; else if (t < t3) y = u3 * (t - t2) - 0.5 * g * (t - t2) * (t - t2);
	return vec3(max(y, 0.0), t1 + 0.45 * (s - 0.5 * s * s / T), 0.82 + 0.18 * (1.0 - (1.0 - s / T) * (1.0 - s / T)));
}
float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
"""
const BIT := """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_%s, diffuse_lambert, specular_schlick_ggx, fog_disabled, world_vertex_coords;
uniform vec3 half_ = vec3(0.5);      // half of the thing's own size
uniform float rough = 0.6; uniform vec3 leaf = vec3(0.86, 0.79, 0.62);   // (what of it keeps its own colour: a book's pages)
uniform float paper = 0.0;           // it flutters down
uniform float grain = 0.0;           // how coarse its stuff is (stone, plaster)
uniform vec4 air = vec4(0.0);        // what lies between it and the eye in the open (light; how thick a metre of it)
varying vec3 tone_; varying vec3 grain_;
//ALBEDO
//FALL
float vn3(vec3 p) { vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
vec3 spin_(vec3 v, vec3 a, float r) { return v * cos(r) + cross(a, v) * sin(r) + a * dot(a, v) * (1.0 - cos(r)); }
void vertex() {
	mat4 M = MODEL_MATRIX; vec3 o = M[3].xyz; vec3 q = VERTEX - o; float t = now - INSTANCE_CUSTOM.w; float fl = COLOR.a * 64.0; vec3 nn = NORMAL; vec3 cc = COLOR.rgb;
	if (UV.x > 0.5) cc = leaf;
	grain_ = q + fract(o) * 9.0;
	float s = hash(o + INSTANCE_CUSTOM.xyz); float s2 = fract(s * 17.31); float s3 = fract(s * 91.7);
	vec3 ax = normalize(M[0].xyz); vec3 az = normalize(M[2].xyz); vec3 ay = normalize(M[1].xyz); vec3 e = vec3(length(M[0].xyz), length(M[1].xyz), length(M[2].xyz)) * half_;
	if (t > 0.0 && dot(e, e) > 0.0) {
		vec3 vel = INSTANCE_CUSTOM.xyz; vec3 a = s2 < 0.5 ? ax : az; float end = 1.5708 * (floor(s * 5.0) + (paper > 0.5 ? 0.0 : 1.0)) * (s3 < 0.5 ? -1.0 : 1.0); if (paper > 0.5) end = 3.14159 * floor(s * 3.0);
		// how high its middle lies over what it lies on, turned as it ends
		vec3 u = vec3(spin_(ax, a, end).y, spin_(ay, a, end).y, spin_(az, a, end).y); float low = dot(abs(u), e); vec3 f = vec3(0.0); vec3 side = vec3(0.0);
		if (paper < 0.5) f = fall(t, max(o.y - fl - low, 0.0), vel.y);
		else {   // up as thrown, then down slowly, swinging
			float t0 = 0.35 + 0.3 * s2; float up = vel.y * t0 * (1.0 - exp(-t / t0)); float vt = 4.5 + 4.0 * s3; float y = max(o.y - fl - low + up - vt * max(t - t0, 0.0), 0.0); float down = max(o.y - fl - low + vel.y * t0, 0.0) / vt + t0; float k = clamp(t / down, 0.0, 1.0);
			f = vec3(y, t0 * 1.6 * (1.0 - exp(-t / (t0 * 1.6))), k); side = (ax * sin(t * (2.6 + s) + s * 40.0) + az * cos(t * (2.1 + s2) + s3 * 40.0)) * 2.2 * (1.0 - k) * min(t * 1.5, 1.0);
		}
		float w = sin(t * (5.0 + 5.0 * s3) + s * 6.0) * 0.9 * (1.0 - f.z) * min(t * 6.0, 1.0); vec3 b = normalize(vec3(s - 0.5, 0.35, s3 - 0.5)); float r = end * f.z;
		q = spin_(spin_(q, a, r), b, w); nn = spin_(spin_(nn, a, r), b, w);
		vec3 n2 = vec3(spin_(spin_(ax, a, r), b, w).y, spin_(spin_(ay, a, r), b, w).y, spin_(spin_(az, a, r), b, w).y); float now_low = dot(abs(n2), e);
		vec3 at = vec3(o.x + vel.x * f.y, fl + max(low + f.x, now_low), o.z + vel.z * f.y) + side; at.xz = clamp(at.xz, vec2(-wall), vec2(wall)); q += at - o;
	}
	VERTEX = o + q; NORMAL = nn; tone_ = pow(cc, vec3(2.2));
}
void fragment() {
	vec3 c = tone_; if (grain > 0.0) c *= mix(1.0, (0.55 + 0.75 * vn3(grain_ * 1.3)) * (0.72 + 0.52 * vn3(grain_ * 5.3)), grain);
	float hz = air.w > 0.0 ? 1.0 - exp(-max(length(VERTEX) - 14.0, 0.0) * air.w) : 0.0; ALBEDO = albedo_of(c * (1.0 - hz)); EMISSION = albedo_of(air.rgb * hz); ROUGHNESS = rough; SPECULAR = 0.5 * (1.0 - hz); %s }
"""
## one kind of thing that flies (bricks, planks, books, sheets of paper, lumps of plaster or stone): `n` of them at most, the
## oldest used again. throw(): from where it lies (or is), so fast, coming to rest on `floor_y`. lie(): it only lies there
class Bits:
	var mi := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); var mat := ShaderMaterial.new(); var next := 0; var fx: GiantFx; var rest := PackedVector3Array(); var g := 38.0   # (rest: where each comes to lie)
	func _init(f: GiantFx, nm: String, mesh: Mesh, n: int, rough := 0.6, o := {}) -> void:
		fx = f; rest.resize(n); g = o.get("g", 38.0); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = n; var two: bool = o.get("two", false)
		mat.shader = GiantFx.shader("bit" + ("2" if two else ""), (BIT % ["disabled" if two else "back", "if (!FRONT_FACING) NORMAL = -NORMAL;" if two else ""]).replace("//FALL", FALL)); mat.set_shader_parameter("half_", mesh.get_aabb().size * 0.5); mat.set_shader_parameter("rough", rough); mat.set_shader_parameter("g", o.get("g", 38.0)); mat.set_shader_parameter("wall", o.get("wall", 1000.0)); mat.set_shader_parameter("paper", 1.0 if o.get("paper", false) else 0.0); mat.set_shader_parameter("grain", o.get("grain", 0.0))
		if o.has("leaf"): var c: Color = o.leaf; mat.set_shader_parameter("leaf", Vector3(c.r, c.g, c.b))
		mi.name = nm; mi.multimesh = mm; mi.material_override = mat; mi.custom_aabb = AABB(Vector3(-400, -20, -400), Vector3(800, 300, 800)); clear(); fx.add_child(mi); fx.bits[nm] = self
	func clear() -> void:
		var z := Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0, -50, 0))
		for i in mm.instance_count: mm.set_instance_transform(i, z); mm.set_instance_color(i, Color(0, 0, 0, 0)); mm.set_instance_custom_data(i, Color(0, 0, 0, -1000))
		next = 0
	func throw(x: Transform3D, vel: Vector3, c: Color, floor_y := 0.0, wait := 0.0) -> void:
		var i := next; next = (next + 1) % mm.instance_count; mm.set_instance_transform(i, x); mm.set_instance_color(i, Color(c.r, c.g, c.b, floor_y / 64.0)); mm.set_instance_custom_data(i, Color(vel.x, vel.y, vel.z, fx.clock + wait))
		var u := sqrt(maxf(vel.y * vel.y + 2.0 * g * maxf(x.origin.y - floor_y, 0.0), 0.0001)); rest[i] = x.origin + Vector3(vel.x, 0, vel.z) * ((vel.y + u) / g + 0.45 * 0.46 * u / g)
	## none of them left lying within r of the way from a to b (a camera's)
	func sweep(a: Vector3, b: Vector3, r: float) -> void:
		for i in rest.size():
			var q := rest[i]; q.y = 0.0; var c := Geometry3D.get_closest_point_to_segment(q, Vector3(a.x, 0, a.z), Vector3(b.x, 0, b.z)); if q.distance_to(c) < r: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0, -50, 0)))
	func lie(x: Transform3D, c: Color) -> void: throw(x, Vector3.ZERO, c, 0.0, 100000.0)

# ---------------- sparks ----------------
const SPARK := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, world_vertex_coords;
varying float glow_;
//ALBEDO
//FALL
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float w = length(MODEL_MATRIX[0].xyz); float t = now - INSTANCE_CUSTOM.w; float life = COLOR.a; vec3 v = INSTANCE_CUSTOM.xyz; float k = t / max(life, 0.001);
	if (k < 0.0 || k > 1.0) { VERTEX = vec3(0.0, -100.0, 0.0); glow_ = 0.0; }
	else {
		float dr = 1.6; float f = (1.0 - exp(-dr * t)) / dr; vec3 p = o + v * f - vec3(0.0, 0.5 * g * t * t, 0.0); vec3 u = v * exp(-dr * t) - vec3(0.0, g * t, 0.0); p.y = max(p.y, 0.1); float far_ = distance(p, CAMERA_POSITION_WORLD); vec3 l = u * 0.045; vec3 s = normalize(cross(u, p - CAMERA_POSITION_WORLD)) * w * clamp(far_ / 7.0, 0.0, 1.0);
		VERTEX = p - l * (UV.y - 0.5) * 2.0 + s * (UV.x - 0.5); glow_ = (1.0 - k) * (1.0 - k) * smoothstep(0.8, 5.0, far_);   // (struck at your feet they fly by your very eyes: thinner and fainter there, no wall of white)
	}
}
void fragment() { float x = abs(UV.x - 0.5) * 2.0; ALBEDO = albedo_of(mix(vec3(1.0, 0.55, 0.14), vec3(1.0, 0.93, 0.74), glow_ * (1.0 - x)) * COLOR.rgb * glow_ * (1.0 - x) * 2.2); ALPHA = 1.0; }
"""
class Sparks:
	const MAX := 260
	var mi := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); var mat := ShaderMaterial.new(); var next := 0
	func _init() -> void:
		var q := QuadMesh.new(); q.size = Vector2.ONE; mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = MAX; mat.shader = GiantFx.shader("spark", SPARK.replace("//FALL", FALL)); mat.render_priority = 3; mi.name = "Sparks"; mi.multimesh = mm; mi.material_override = mat; GiantFx._off(mi)
		for i in MAX: mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(0, -50, 0))); mm.set_instance_color(i, Color(1, 1, 1, 0)); mm.set_instance_custom_data(i, Color(0, 0, 0, -1000))
func spark(at: Vector3, count: int, speed: float, w := 0.3, life := 0.8, dir := Vector3.ZERO) -> void:
	var R := clouds.rng
	for i in count:
		var d := Vector3(R.randfn(), R.randfn(), R.randfn()).normalized() + dir; var j := sparks.next; sparks.next = (j + 1) % Sparks.MAX; var v := d * speed * R.randf_range(0.35, 1.1); sparks.mm.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3.ONE * w * R.randf_range(0.6, 1.3)), at))
		sparks.mm.set_instance_color(j, Color(1, 1, 1, life * R.randf_range(0.5, 1.2))); sparks.mm.set_instance_custom_data(j, Color(v.x, v.y, v.z, clock))
