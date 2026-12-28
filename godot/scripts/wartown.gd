class_name WarTown
extends Node3D
## The towns of stage 8's map and how they come down ((다음 버전), the owner's: "건물이 부서지는 것도 있어야되"). Every building is stacked of
## pieces (eight round a hollow, storey upon storey), all in one multimesh. A burst knocks out the pieces within its reach; what then
## has nothing under it falls, and a storey with too little left gives way with all that stood on it. What falls tumbles, strikes
## the ground, stays there as rubble, and leaves smoke and fire. A tall landmark topples over whole and breaks along its length; a
## low one crumbles where it stands.

const PIECE := 0.62; const SPARE := 1500        # a piece's size, about; rubble for the landmarks
const TINT := ["d9d4c8", "e3d9c6", "c4ced6", "d3c2b4", "c6cfbe", "dedbd0"]; const TINT_N := ["cfc6b4", "bfc4bb", "d2c3b0", "c2bdb2", "b9c2c0", "d6cfc0"]
const HOLD := 0.42                               # a storey needs this much of itself to carry what is over it
const G := 9.0

const LOOK := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; uniform float night = 0.0; uniform float snow = 0.0; uniform float wet = 0.0;
varying vec3 lp; varying vec3 ln; varying float faces; varying vec4 tint;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() {
	vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	lp = VERTEX * s + INSTANCE_CUSTOM.xyz; ln = NORMAL; faces = INSTANCE_CUSTOM.w; tint = COLOR;
}
void fragment() {
	int f = int(faces + 0.5); int bit = ln.x > 0.5 ? 1 : (ln.x < -0.5 ? 2 : (ln.y > 0.5 ? 4 : (ln.y < -0.5 ? 8 : (ln.z > 0.5 ? 16 : 32))));
	bool outer = (f & bit) != 0; float u = abs(ln.x) > 0.5 ? lp.z : lp.x; float far = length(VERTEX); float g = texture(noise_tex, lp.xy * 0.35 + lp.zz * 0.21).b; float g2 = texture(noise_tex, vec2(u, lp.y) * 1.3).b;
	vec3 base = lin(tint.rgb); float rough = 0.85; float spec = 0.3; vec3 em = vec3(0.0);
	if (outer && bit != 4) {
		vec2 q = vec2(u / 0.31, lp.y / 0.31); vec2 id = floor(q); vec2 r = fract(q); float k = 1.0 - smoothstep(35.0, 110.0, far);
		float w = step(0.2, r.x) * step(r.x, 0.8) * step(0.26, r.y) * step(r.y, 0.8); float h = hash(id + float(bit) * 7.0 + floor(tint.rg * 40.0));
		vec3 glass = mix(lin(vec3(0.20, 0.30, 0.40)), lin(vec3(0.42, 0.55, 0.64)), h); float alive = 1.0 - smoothstep(0.1, 0.5, tint.a); glass = mix(vec3(0.012), glass, alive);
		float lit = step(0.52, h) * night * alive; w = mix(0.36, w, k); base = mix(base * (0.86 + 0.26 * g), glass, w); rough = mix(0.8, 0.2, w * alive); spec = mix(0.3, 0.6, w * alive); em = lin(vec3(1.0, 0.80, 0.48)) * w * lit * 1.5;
	} else if (outer) base = lin(vec3(0.53, 0.54, 0.53)) * (0.8 + 0.4 * g);
	else {   // broken through: raw concrete, its floors' edges, rods
		base = lin(vec3(0.50, 0.47, 0.43)) * (0.55 + 0.6 * g2); base *= mix(0.55, 1.0, smoothstep(0.03, 0.09, abs(fract(lp.y / 0.31) - 0.5))); base = mix(base, lin(vec3(0.30, 0.17, 0.10)), step(0.93, fract(u * 9.0)) * 0.7);
	}
	base *= 1.0 - 0.25 * wet; if (bit == 4) { rough = mix(rough, 0.3, wet); base = mix(base, vec3(0.66, 0.71, 0.78), smoothstep(0.0, 0.3, snow * 1.45 - g) * 0.95); }   // (the weather: WarSky.paint)
	base = mix(base, vec3(0.018, 0.016, 0.014), clamp(tint.a * (0.45 + g * 0.9), 0.0, 0.92));
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec; EMISSION = albedo_of(em);
}
"""
static var _mat: ShaderMaterial = null
static func forget() -> void: _mat = null
static func mat() -> ShaderMaterial:
	if _mat == null: _mat = WarFx._mat(LOOK); _mat.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return _mat

class House:
	var at: Vector2; var y: float; var w: float; var h: float; var d: float; var town: int; var side: int
	var first: int; var n: int; var floors: int; var left: int; var struck := 0.0; var burn := 0.0; var down := false; var rest := 0
class Bit:
	var i: int; var p: Vector3; var v: Vector3; var ax: Vector3; var spin: float; var wait: float; var turn := Basis.IDENTITY; var house: House = null; var jump := 0
class Fall:
	var m: Dictionary; var ax: Vector3; var dir: Vector2; var a := 0.0; var w := 0.0; var tall: bool; var t := 0.0

var K: Korea; var fx: WarFx; var war: War = null
var houses: Array[House] = []; var mm: MultiMesh
var pos := PackedVector3Array(); var size := PackedVector3Array(); var state := PackedByteArray(); var col := PackedColorArray()   # state: 0 stands, 1 falls, 2 lies, 3 not used
var bits: Array[Bit] = []; var falls: Array[Fall] = []; var _spare := 0; var _spare0 := 0
var fallen := 0                                  # buildings down (Fallen.each once)
var _smoke := 0.0

func setup(korea: Korea, f: WarFx) -> void:
	K = korea; fx = f; var n := 0
	for b: Array in K.buildings:
		var h := House.new(); h.at = Vector2(b[0], b[1]); h.y = b[2]; h.w = b[3]; h.h = b[4]; h.d = b[5]; h.town = b[6]; h.side = 0 if h.town < Korea.CITIES.size() else 1
		h.floors = maxi(2, roundi(h.h / PIECE)); h.first = n; h.n = h.floors * 9;   # (each storey's eight round the edge, then the shaft up the middle, a piece to a storey)
		h.left = h.n; n += h.n; houses.push_back(h)
	_spare0 = n; n += SPARE; mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = BoxMesh.new(); mm.instance_count = n
	pos.resize(n); size.resize(n); state.resize(n); col.resize(n)
	for h in houses:
		var a := Vector3(h.w / 3.0, h.h / h.floors, h.d / 3.0); var c := Color((TINT_N if h.side else TINT)[houses.find(h) % 6]) if h.h < 3.4 else Color("9fb2c0"); var i := h.first
		for y in h.floors:
			for q in 9:
				if q == 4: continue
				var x := q % 3; var z := q / 3; var o := Vector3((x - 1) * a.x, (y + 0.5) * a.y, (z - 1) * a.z); pos[i] = Vector3(h.at.x, h.y, h.at.y) + o; size[i] = a; col[i] = Color(c, 0.0)
				var face := (1 if x == 2 else 0) | (2 if x == 0 else 0) | (4 if y == h.floors - 1 else 0) | (16 if z == 2 else 0) | (32 if z == 0 else 0)
				mm.set_instance_transform(i, Transform3D(Basis.from_scale(a), pos[i])); mm.set_instance_color(i, col[i]); mm.set_instance_custom_data(i, Color(o.x, o.y, o.z, face)); i += 1
		for y in h.floors:
			var o := Vector3(0, (y + 0.5) * a.y, 0); pos[i] = Vector3(h.at.x, h.y, h.at.y) + o; size[i] = a; col[i] = Color(c.darkened(0.2), 0.0)
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(a), pos[i])); mm.set_instance_color(i, col[i]); mm.set_instance_custom_data(i, Color(o.x, o.y, o.z, 4 if y == h.floors - 1 else 0)); i += 1
	for i in range(_spare0, n): state[i] = 3; mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -900, 0))); mm.set_instance_custom_data(i, Color(0, 0, 0, 0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat(); mi.custom_aabb = AABB(Vector3(-400, -20, -500), Vector3(800, 200, 900)); add_child(mi); MoonShadow.caster(mi)
	for m: Dictionary in K.marks: m.up = true

# ---------------- what strikes them ----------------
## a burst at `at`, r metres across what it breaks: true if it met anything
func hit(at: Vector3, r: float) -> bool:
	var met := false; var here := Vector2(at.x, at.z)
	for h in houses:
		if h.down or absf(h.at.x - at.x) > r + 1.5 or absf(h.at.y - at.z) > r + 1.5 or at.y > h.y + h.h + r: continue
		var n := 0
		for i in range(h.first, h.first + h.n):
			if state[i] != 0: continue
			var d := pos[i].distance_to(at)
			if d < r * fx.rnd(0.75, 1.15): _loose(i, h, (pos[i] - at).normalized() * fx.rnd(1.5, 4.5) * sqrt(r) + Vector3(0, 1.5, 0), 0.0); n += 1
			elif d < r * 1.9 and col[i].a < 0.8: col[i].a = minf(0.8, col[i].a + 0.35 * (1.9 - d / r)); mm.set_instance_color(i, col[i])
		if n > 0: met = true; h.struck = 1.0; h.burn = maxf(h.burn, fx.rnd(6.0, 22.0)); _settle(h, (h.at - here).normalized())
	for m: Dictionary in K.marks:
		if m.up and here.distance_to(Vector2(m.at.x, m.at.z)) < r * 0.8 + float(m.r) and at.y < m.at.y + float(m.h):
			m.hurt = float(m.get("hurt", 0.0)) + r
			if m.hurt > 2.4 + float(m.r): topple(m, Vector2(m.at.x, m.at.z) - here)
			met = true
	return met
## the blast of a great explosion comes over them, `press` (psi) strong, from `at`: 3 and more takes a building down whole
func gust(h: House, at: Vector2, press: float) -> void:
	if h.down: return
	var d := (h.at - at).normalized()
	if press >= 3.0:
		for i in range(h.first, h.first + h.n):
			if state[i] == 0: var y := (pos[i].y - h.y) / h.h; col[i].a = minf(0.95, col[i].a + clampf(press * 0.09, 0.2, 0.9)); _loose(i, h, Vector3(d.x, 0.25, d.y) * minf(press, 30.0) * fx.rnd(0.25, 0.75) * (0.4 + y), (1.0 - y) * 0.12)
		_gone(h); h.burn = fx.rnd(15.0, 45.0)
	else:
		for i in range(h.first, h.first + h.n):
			if state[i] != 0: continue
			var out := Vector2(pos[i].x - h.at.x, pos[i].z - h.at.y).dot(-d)
			if fx.rng.randf() < press * 0.11 * (1.6 if out > 0.2 else 0.7): _loose(i, h, Vector3(d.x, 0.4, d.y) * press * fx.rnd(0.6, 1.6), 0.0)
			else: col[i].a = minf(0.7, col[i].a + press * 0.12); mm.set_instance_color(i, col[i])
		h.struck = 1.0; h.burn = maxf(h.burn, press * 9.0); _settle(h, d)

func _loose(i: int, h: House, v: Vector3, wait: float) -> void:
	state[i] = 1; var b := Bit.new(); b.i = i; b.p = pos[i]; b.v = v; b.ax = fx.ball_dir(); b.spin = fx.rnd(1.0, 7.0); b.wait = wait; b.house = h; bits.push_back(b)
	if h != null: h.left -= 1
## what has nothing under it any more comes down, and a storey too far gone takes the ones over it along
func _settle(h: House, d: Vector2) -> void:
	var under := 0xFF; var give := false; const NEAR := [0x0B, 0x07, 0x16, 0x29, 0x94, 0x68, 0xE0, 0xD0]
	for y in h.floors:
		var here := 0; var n := 0
		for q in 8:
			var i := h.first + y * 8 + q
			if state[i] != 0: continue
			if give or (y > 0 and (under & int(NEAR[q])) == 0): _loose(i, h, Vector3(d.x, 0, d.y) * (fx.rnd(0.2, 0.8) if give else 0.3), y * 0.045 if give else fx.rnd(0.05, 0.4))
			else: here |= 1 << q; n += 1
		var s := h.first + h.floors * 8 + y
		if state[s] == 0 and (give or here == 0): _loose(s, h, Vector3(d.x, 0, d.y) * 0.4, y * 0.045)
		if n < 8.0 * HOLD: give = true
		under = here
	if h.left < h.n * 0.3 and not h.down:
		for i in range(h.first, h.first + h.n): if state[i] == 0: _loose(i, h, Vector3(d.x, 0, d.y) * fx.rnd(0.0, 0.6), fx.rnd(0.0, 0.3))
		_gone(h)
func _gone(h: House) -> void:
	h.down = true; fallen += 1; fx.dust(Vector3(h.at.x, h.y + 0.2, h.at.y), h.w * 0.9 + h.h * 0.25, 9)
	if war != null: war.house_down(h)
## a building brought down where it stands (the director's)
func fell(h: House) -> void:
	if not h.down: gust(h, h.at + Vector2(fx.rnd(-1, 1), fx.rnd(-1, 1)), 3.2)

func topple(m: Dictionary, away: Vector2) -> void:
	if not m.up: return
	m.up = false; var f := Fall.new(); f.m = m; f.dir = (away if away.length() > 0.01 else Vector2(1, 0)).normalized(); f.ax = Vector3(f.dir.y, 0, -f.dir.x).normalized(); f.tall = float(m.h) > 6.0 and float(m.r) < 3.0; f.w = 0.05; falls.push_back(f)
	fx.dust(m.at, float(m.r) * 1.6, 8)
	if war != null: war.mark_down(m)
func _rubble(at: Vector3, v: Vector3, s: float) -> void:
	var i := _spare0 + _spare; _spare = (_spare + 1) % SPARE
	if state[i] == 1: return
	state[i] = 1; pos[i] = at; size[i] = Vector3(fx.rnd(0.5, 1.2), fx.rnd(0.4, 1.0), fx.rnd(0.5, 1.2)) * s; col[i] = Color(Color("a8a49a") * fx.rnd(0.7, 1.0), fx.rnd(0.0, 0.5)); mm.set_instance_color(i, col[i]); _loose(i, null, v, 0.0)

# ---------------- as it goes on ----------------
func step(dt: float) -> void:
	var j := 0
	while j < bits.size():
		var b := bits[j]
		if b.wait > 0.0: b.wait -= dt; j += 1; continue
		b.v.y -= G * dt; b.p += b.v * dt; b.turn = Basis(b.ax, b.spin * dt) * b.turn; var s := size[b.i]; var low := _ground(b.p) + s.y * 0.3; var lies := false
		if b.house != null: low += minf(1.0, b.house.rest * 0.011) * maxf(0.0, 1.0 - Vector2(b.p.x - b.house.at.x, b.p.z - b.house.at.y).length() / 2.2)
		if b.p.y < low:
			b.p.y = low; b.jump += 1
			if b.v.y < -2.5 and b.jump < 3: b.v = Vector3(b.v.x * 0.45, -b.v.y * 0.22, b.v.z * 0.45); b.spin *= 0.5
			else: lies = true
			if b.jump == 1 and b.i % 5 == 0: fx.puff(b.p, Vector3(b.v.x * 0.4, 0.5, b.v.z * 0.4), 0.15, fx.rnd(0.4, 0.8), fx.rnd(1.2, 2.6), Color(0.44, 0.41, 0.37), 0.0, 0.2)
		mm.set_instance_transform(b.i, Transform3D(b.turn * Basis.from_scale(s), b.p))
		if lies:
			state[b.i] = 2; pos[b.i] = b.p; col[b.i].a = maxf(col[b.i].a, fx.rnd(0.2, 0.6)); mm.set_instance_color(b.i, col[b.i])
			if b.house != null: b.house.rest += 1
			bits[j] = bits[bits.size() - 1]; bits.pop_back()
		else: j += 1
	for f: Fall in falls.duplicate(): _falling(f, dt)
	_smoke -= dt
	if _smoke <= 0.0:   # what burns smokes
		_smoke = 0.16
		for h in houses:
			if h.burn <= 0.0: continue
			h.burn -= 0.16
			if fx.rng.randf() < 0.3: var up := h.y + (0.3 if h.down else h.h * fx.rnd(0.4, 1.0)); fx.puff(Vector3(h.at.x + fx.rnd(-0.7, 0.7), up, h.at.y + fx.rnd(-0.7, 0.7)), Vector3(0, fx.rnd(0.8, 1.6), 0), 0.22, fx.rnd(0.7, 1.4), fx.rnd(3.0, 6.0), WarFx.SMOKE * fx.rnd(0.7, 1.6), 0.7, 0.75, 0.6, 1.6)
func _ground(p: Vector3) -> float: return war.ground(p.x, p.z) if war != null else Korea.top(p.x, p.z)
func _falling(f: Fall, dt: float) -> void:
	var n: Node3D = f.m.node; var P: Vector3 = f.m.at; f.t += dt
	if f.tall:
		f.w += dt * (0.12 + sin(f.a) * 1.7); f.a += f.w * dt; n.transform = Transform3D(Basis(f.ax, f.a), Vector3.ZERO); n.position = P - n.basis * P
		if fx.rng.randf() < 0.4: fx.puff(P + Vector3(f.dir.x, 0.3, f.dir.y) * 0.4, fx.ball_dir(), 0.2, 0.8, 1.6, Color(0.42, 0.39, 0.35))
		if f.a > 1.5:
			var l: float = f.m.h
			for i in int(l * 9.0): var k := fx.rng.randf(); var at := P + Vector3(f.dir.x, 0, f.dir.y) * l * k + Vector3(fx.rnd(-1, 1), 0.5, fx.rnd(-1, 1)) * float(f.m.r) * (1.0 - 0.6 * k); _rubble(at, Vector3(f.dir.x * fx.rnd(0, 3), fx.rnd(1, 4), f.dir.y * fx.rnd(0, 3)) + fx.ball_dir() * 1.5, 0.45)
			for i in int(l): fx.dust(P + Vector3(f.dir.x, 0, f.dir.y) * i, 1.6, 3)
			hit(P + Vector3(f.dir.x, 0, f.dir.y) * l * 0.6 + Vector3(0, 0.5, 0), 1.4); n.visible = false; falls.erase(f)
			if war != null: war.shake(P, 0.5)
	else:
		var k := minf(1.0, f.t / 1.3); n.position.y = -float(f.m.h) * k * k; n.rotation = Vector3.ZERO
		if fx.rng.randf() < 0.5: _rubble(P + Vector3(fx.rnd(-1, 1) * float(f.m.r), float(f.m.h) * (1.0 - k) * fx.rng.randf(), fx.rnd(-1, 1) * minf(1.2, float(f.m.r))), Vector3(fx.rnd(-2, 2), 1.5, fx.rnd(-2, 2)), 0.42); fx.dust(P + Vector3(fx.rnd(-1, 1) * float(f.m.r), 0, 0), 1.2, 1)
		if k >= 1.0: n.visible = false; falls.erase(f)

## how much of a town stands, 0..1
func standing(town: int) -> float:
	var a := 0; var b := 0
	for h in houses: if h.town == town: a += h.left; b += h.n
	return float(a) / maxf(1.0, b)
