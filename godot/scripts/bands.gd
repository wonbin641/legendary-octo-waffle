class_name Bands
extends RefCounted
## Stage 5's rubber-band gatling's bands in the room (1.55.0): each shot the top barrel lets its band go (GatlingArt) and it
## flies to where the shot struck: a slack loop, long and thin as it leaves the barrel's tip and round again a moment later,
## tumbling, drawn bigger the further it is from your eye, a pale streak behind it. The shot itself is done as any shot
## (Guns.fire: at once; the gatling fires twenty a second): the band is what you see of it, nothing waits for it. Where it
## gets to it flicks off what it struck and drops: the floor under it is found once as it strikes (two rays, not one every
## frame it falls), it hops there and lies flat (on the rug's top where the rug lies: the rug is only drawn, 8 to 10 cm
## over the floor a shot strikes; the last MAX_REST of them kept, the oldest taken away first); with no floor under it, it
## falls out of sight. One mesh for the bands in the air (made again each frame they move), one for those lying
## about (made again as one comes to rest), one for the streaks. A band's strip is a millimetre or two of rubber: too thin
## to show a few metres off, so their shader draws it no thinner than MIN_PX pixels of a 720-line picture however far it is
## (each corner of the strip knows its way out from the strip's middle line, CUSTOM0, and is pushed out along it).

const SPEED := 70.0       # metres a second
const MAX_T := 0.16       # ...but no longer than this on its way: further off, it goes faster
const G := 9.8            # its fall
const MAX_REST := 90      # the bands left lying in the room
const SIZE := 1.25        # drawn a little bigger than the toy's own, to be seen lying about
const FAR := 2.4          # ...and on its way, bigger again the further it is from your eye (as much as this, by 11 m)
const LEN := 0.086        # a slack band: how long, how wide
const WIDE := 0.034
const STRIP := Vector2(0.0013, 0.0034)   # its strip: how thick, how broad
const LONG := 1.6         # how much longer it is as it leaves the tip (stretched: it was on the barrel), and how fast that goes
const SLACK := 40.0
const STREAK := 0.9       # the pale streak it leaves behind it on its way (metres), fading out
const STREAK_COL := Color(1.0, 0.93, 0.80, 0.30)
const LIFE := 2.5         # one falling this long with no floor under it is taken away
const OFF := 0.03         # where it flicks off what it struck: this far out of it
const DROP := 40.0        # how far under it a floor is looked for
const SHAPES := 3         # the slack outlines made (a band has one of them)
const COLS := [Color("c08a4c"), Color("cf3d36"), Color("c08a4c"), Color("d0a068")]   # a band's colour by the shot's turn: tan, red, tan, light tan (GatlingArt's)
const MIN_PX := 1.6       # the least its strip is drawn across (pixels of a picture 720 lines high: as much of any picture's height)
## the bands' make: rubber in its own flat colour (a screen colour, not lit: so thin a strip shows you its sides, and lit as
## a surface it came out a dark line on the rug, nothing like the tan and red bands on the gatling), the strip fattened
## about its middle line until it is MIN_PX across where you see it from
const SHADER := """
shader_type spatial;
render_mode unshaded, fog_disabled;
uniform float min_px = 1.6;
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() {
	vec3 off = CUSTOM0.xyz; float h = length(off);
	if (h > 1e-6) {
		vec3 mid = VERTEX - off; float far = length((MODELVIEW_MATRIX * vec4(mid, 1.0)).xyz);
		VERTEX = mid + off * max(1.0, min_px * far / (720.0 * PROJECTION_MATRIX[1][1] * h));
	}
}
void fragment() { ALBEDO = lin(COLOR.rgb); }
"""
## how many times fatter a strip `half` across (from its middle line to a corner) is drawn `far` from the eye, the picture's
## lens p11 (its projection's [1][1]: 1 / tan of half its angle up and down): the shader's sum
static func fat_at(half: float, far: float, p11: float) -> float: return maxf(1.0, MIN_PX * far / (720.0 * p11 * half))

var root: Node3D
var eye := Vector3.INF   # where you see them from (Guns sets it each frame): the size they are drawn on their way, their streaks
var flying: Array = []   # each: {"from", "to", "d", "n", "t", "T", "state": "fly"/"hop"/"fall", "p", "b", "spin", "s", "col", "shape", "p0", "v", "land", "life"}
var resting: Array = []  # each lying band: [its place (Transform3D: flat on the floor, its middle at the origin), its colour, its outline]
var shots := 0           # the bands sent (a band's colour and outline go by it)
var _fly: MeshInstance3D
var _rest: MeshInstance3D
var _trail: MeshInstance3D
var _tv: Array = []; var _tn: Array = []; var _ti: Array = []; var _to: Array = []   # each outline's corners, their ways out, their order; each corner's way from the strip's middle line

## a slack band's outline (i: which of them), flat in the xz plane about 0, its length along z
static func outline(i: int, m := 16) -> PackedVector3Array:
	var out := PackedVector3Array()
	for j in m:
		var a := TAU * float(j) / m; var r := 1.0 + 0.16 * sin(a * 2.0 + 1.3 * i) + 0.09 * sin(a * 3.0 + 2.1 * i)
		out.push_back(Vector3(sin(a) * WIDE * 0.5 * r, 0.0, cos(a) * LEN * 0.5 * r))
	return out

## each of a swept strip's corners vs: its way from the strip's middle line (the nearest of the line's points: they are
## further apart than the strip is broad)
static func offsets(vs: PackedVector3Array, line: PackedVector3Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for v in vs:
		var best := line[0]
		for q in line:
			if v.distance_squared_to(q) < v.distance_squared_to(best): best = q
		out.push_back(v - best)
	return out

func _ready_meshes() -> void:
	if _fly != null or root == null: return
	var strip := PackedVector2Array([Vector2(STRIP.x, STRIP.y) * 0.5, Vector2(-STRIP.x, STRIP.y) * 0.5, Vector2(-STRIP.x, -STRIP.y) * 0.5, Vector2(STRIP.x, -STRIP.y) * 0.5])
	for i in SHAPES:
		var line := outline(i); var k := ArtKit.new(); k.sweep(line, strip, Vector2.ONE, Vector3.UP, true, false, true, 0.0, PackedFloat32Array(), true)
		_tv.push_back(k.vs); _tn.push_back(k.ns); _ti.push_back(k.idx); _to.push_back(offsets(k.vs, line))
	var sh := Shader.new(); sh.code = SHADER; var mat := ShaderMaterial.new(); mat.shader = sh; mat.set_shader_parameter("min_px", MIN_PX)
	for i in 2:
		var mi := MeshInstance3D.new(); mi.mesh = ArrayMesh.new(); mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); root.add_child(mi)
		if i == 0: _fly = mi
		else: _rest = mi
	var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.vertex_color_use_as_albedo = true; sm.vertex_color_is_srgb = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.cull_mode = BaseMaterial3D.CULL_DISABLED; sm.disable_fog = true
	_trail = MeshInstance3D.new(); _trail.mesh = ArrayMesh.new(); _trail.material_override = sm; _trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_trail.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); root.add_child(_trail)

## a band off from `from` to `to` (where the shot struck) along d; n is the way out of what it struck there (none: the open
## air, it flies on and falls)
func launch(from: Vector3, to: Vector3, d: Vector3, n := Vector3.ZERO) -> void:
	_ready_meshes()
	var T := clampf(from.distance_to(to) / SPEED, 0.02, MAX_T)
	var b := Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.99 else Vector3.RIGHT).rotated(d, randf() * TAU)   # (its length along its way, turned any way round it)
	flying.push_back({"from": from, "to": to, "d": d, "n": n, "t": 0.0, "T": T, "state": "fly", "p": from, "b": b, "s": SIZE, "col": shots % COLS.size(), "shape": shots % SHAPES,
		"spin": Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * randf_range(16.0, 34.0), "life": 0.0})
	shots += 1

## how big a band on its way is drawn at p: its size lying about near your eye, more (up to FAR times) further off
func size_at(p: Vector3) -> float:
	if not eye.is_finite(): return SIZE
	return SIZE * clampf(1.0 + (eye.distance_to(p) - 1.0) * (FAR - 1.0) / 10.0, 1.0, FAR)

## how much longer than slack a band is t seconds after it left the tip (and as much thinner)
static func long_at(t: float) -> float: return 1.0 + LONG * exp(-t * SLACK)

## where a band that hops from p0 at v is after t seconds
static func hop_at(p0: Vector3, v: Vector3, t: float) -> Vector3: return p0 + v * t + Vector3(0.0, -0.5 * G * t * t, 0.0)

func update(dt: float) -> void:
	if flying.is_empty(): return
	var landed := false
	for i in range(flying.size() - 1, -1, -1):
		var a: Dictionary = flying[i]
		match str(a.state):
			"fly":
				a.t += dt; a.p = (a.from as Vector3).lerp(a.to, clampf(float(a.t) / float(a.T), 0.0, 1.0)); a.s = size_at(a.p)
				_turn(a, dt * (1.0 - exp(-float(a.t) * 25.0)))   # (straight off the barrel, tumbling as it slackens)
				if a.t >= a.T: _strike(a)
			"hop":
				a.t += dt; a.s = lerpf(a.s, SIZE, 1.0 - exp(-dt * 8.0)); _turn(a, dt)
				if a.t >= a.T:
					_rest_at(Transform3D(Basis(Vector3.UP, randf() * TAU), (a.land as Vector3) + Vector3.UP * (STRIP.y * 0.5 * SIZE + 0.001)), int(a.col), int(a.shape))
					flying.remove_at(i); landed = true; continue
				a.p = hop_at(a.p0, a.v, a.t)
			_:
				a.life += dt; a.t += dt; _turn(a, dt)
				if a.life > LIFE: flying.remove_at(i); continue
				a.p = hop_at(a.p0, a.v, a.t)
	_draw_flying()
	if landed: _draw_resting()

func _turn(a: Dictionary, dt: float) -> void:
	var sp: Vector3 = a.spin
	if sp.length_squared() > 1e-8 and dt > 0.0: a.b = (a.b as Basis).rotated(sp.normalized(), sp.length() * dt).orthonormalized()

## it gets to where the shot struck: off what it struck (or on, in the open air) and down to the floor under it
func _strike(a: Dictionary) -> void:
	var d: Vector3 = a.d; var n: Vector3 = a.n; var hard := n.length_squared() > 0.5
	var side := d.cross(Vector3.UP); if side.length_squared() < 1e-6: side = Vector3.RIGHT
	var p0: Vector3 = (a.to as Vector3) + (n * OFF if hard else Vector3.ZERO)
	var v: Vector3 = (n * randf_range(0.5, 1.3) + side.normalized() * randf_range(-0.7, 0.7) + Vector3.UP * randf_range(0.3, 1.2)) if hard else d * (SPEED * 0.25)
	a.p = p0; a.p0 = p0; a.t = 0.0; a.life = 0.0; a.spin = (a.spin as Vector3) * (0.6 if hard else 0.3)
	a.state = "fall"; a.v = v
	var land = _floor_under(p0)
	if land == null: return
	if p0.y < (land as Vector3).y + OFF: p0.y = (land as Vector3).y + OFF; a.p = p0; a.p0 = p0   # (it struck the floor down through the rug's pile: it flicks up off the rug's top)
	var T := fall_time(p0.y - (land as Vector3).y, v.y); var over := Vector3(p0.x + v.x * T, p0.y, p0.z + v.z * T)
	var there = _floor_under(over)   # (the floor where it comes down, if there is one there too: a table's edge, a step)
	if there != null: land = there; T = fall_time(p0.y - (land as Vector3).y, v.y)
	else: land = Vector3(p0.x, (land as Vector3).y, p0.z)
	a.v = Vector3(((land as Vector3).x - p0.x) / T, v.y, ((land as Vector3).z - p0.z) / T)
	a.state = "hop"; a.T = T; a.land = land

## the floor's point straight under p (null: none within DROP, or what is under it is too steep to lie on); on the bare
## floor where the toy room's rug lies, the rug's top (the rug is drawn, not stood on: a shot goes down through its pile to
## the floor, and what is left lying about lies on top of it, as ToyBreak's pieces do)
func _floor_under(p: Vector3):
	if not Phys.raycast_static(p + Vector3.UP * 0.02, Vector3.DOWN, DROP): return null
	if Phys.rh_n.y <= 0.6: return null
	var at := p + Vector3.DOWN * (Phys.rh_t - 0.02)
	if at.y < 0.01: at.y += ToyRoom.rug(at.x, at.z)
	return at

## the seconds a band takes to come down h under where it set off, going up at vy
static func fall_time(h: float, vy: float) -> float:
	return maxf(0.02, (vy + sqrt(maxf(0.0, vy * vy + 2.0 * G * h))) / G)

func _rest_at(xf: Transform3D, col: int, shape: int) -> void:
	resting.push_back([xf, col, shape])
	while resting.size() > MAX_REST: resting.pop_front()

## every band in `places` ([its place, its colour, its outline, its size across, its size along]) as one mesh
func _mesh_of(m: ArrayMesh, places: Array) -> void:
	m.clear_surfaces()
	if places.is_empty() or _tv.is_empty(): return
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var ix := PackedInt32Array(); var os := PackedVector3Array()
	for q: Array in places:
		var xf: Transform3D = q[0]; var sh := int(q[2]); var tv: PackedVector3Array = _tv[sh]; var base := vs.size()
		var big := xf.basis * Basis.from_scale(Vector3(float(q[3]), float(q[3]), float(q[4])))
		vs.append_array(Transform3D(big, xf.origin) * tv); os.append_array(Transform3D(big, Vector3.ZERO) * (_to[sh] as PackedVector3Array))
		ns.append_array(Transform3D(xf.basis, Vector3.ZERO) * (_tn[sh] as PackedVector3Array))
		var c: Color = COLS[int(q[1])]; var col := PackedColorArray(); col.resize(tv.size()); col.fill(c); cs.append_array(col)
		for j: int in (_ti[sh] as PackedInt32Array): ix.push_back(base + j)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_INDEX] = ix
	arr[Mesh.ARRAY_CUSTOM0] = os.to_byte_array().to_float32_array()   # (each corner's way from its strip's middle line: three floats)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)

func _draw_flying() -> void:
	if _fly == null: return
	var places: Array = []
	for a: Dictionary in flying:
		var e := long_at(float(a.t)) if a.state == "fly" else 1.0; var s: float = a.s
		places.push_back([Transform3D(a.b, a.p), a.col, a.shape, s / sqrt(e), s * e])
	_mesh_of(_fly.mesh, places)
	_draw_streaks()

## each band on its way its streak: a pale wedge back along the way it came (no longer than it has come), turned to your
## eye, fading out
func _draw_streaks() -> void:
	var m: ArrayMesh = _trail.mesh; m.clear_surfaces()
	if not eye.is_finite(): return
	var vs := PackedVector3Array(); var cs := PackedColorArray(); var end := Color(STREAK_COL, 0.0)
	for a: Dictionary in flying:
		if a.state != "fly": continue
		var fw: Vector3 = a.d; var p: Vector3 = a.p; var back := minf(STREAK, (p - (a.from as Vector3)).length())
		var side := fw.cross(eye - p)
		if back < 0.03 or side.length_squared() < 1e-10: continue
		side = side.normalized() * WIDE * 0.3 * float(a.s)
		vs.append_array([p + side, p - side, p - fw * back]); cs.append_array([STREAK_COL, STREAK_COL, end])
	if vs.is_empty(): return
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_COLOR] = cs
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

func _draw_resting() -> void:
	if _rest == null: return
	var places: Array = []
	for q: Array in resting: places.push_back([q[0], q[1], q[2], SIZE, SIZE])
	_mesh_of(_rest.mesh, places)

## none in the air, none lying about (a stage begun again)
func clear() -> void:
	flying.clear(); resting.clear(); shots = 0
	if _fly != null: (_fly.mesh as ArrayMesh).clear_surfaces(); (_rest.mesh as ArrayMesh).clear_surfaces(); (_trail.mesh as ArrayMesh).clear_surfaces()
