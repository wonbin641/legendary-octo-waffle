class_name PistolDarts
extends RefCounted
## Stage 5's dart pistol's darts in the room (1.63.0): each shot the spring sends the dart in the slide out of the muzzle,
## point first, in a flat arc, its flight behind it (blue and red by turns, as the owner's photograph and film have them:
## DartGunArt). It strikes what you aimed at point first: in a wall, the floor or the furniture it stays stuck by its soft
## point, as the film's darts stay in the dartboard (the last MAX_REST of them kept, the oldest taken away first); in an
## enemy it sticks a moment and drops off, falls and lies on its side where it lands; off a crate or the rush's robots it
## glances and falls. As the blaster's darts and the crossbow's tacks (Darts, Tacks): the shot's aim is found as any
## shot's (Guns.fire), what it does there waits for the dart to get there and is done only if what it was sent at is still
## there to take it (one that has gone down meanwhile: the dart flies on past), and it follows a moving enemy to where its
## hit point has gone; on its way it is drawn bigger the further it is from your eye and leaves a pale streak behind it.
## One mesh for the darts on their way and falling (made again each frame they move), one for those stuck and lying about
## (made again as one comes to rest), both of DartGunArt's dart made plainer (room_dart), and one for the streaks.

const SPEED := 40.0       # metres a second (a spring's: faster and flatter than the blaster's foam darts)
const MAX_T := 0.40       # ...but no longer than this on its way: further off, it goes faster
const G := 9.8            # its arc on the way, and its fall after
const MAX_REST := 40      # the darts left stuck and lying in the room
const SIZE := 1.0         # drawn as big as the toy's own (27 cm from its point to its flight's end)
const FAR := 1.6          # ...and on its way, bigger again the further it is from your eye (as much as this, by 11 m)
const BURY := 0.011       # how deep its soft point goes in (of its 13 mm: the steel barrel stands just off what it is in)
const STUCK := 1.2        # the seconds it stays stuck in an enemy before it drops off
const GLANCE := 0.25      # struck as slanting as this (the cosine of its way to the surface's), it does not go in: it glances off
const STREAK := 1.6       # the pale streak it leaves behind it on its way (metres), fading out
const STREAK_COL := Color(1.0, 0.95, 0.9, 0.4)
const LIFE := 3.0         # a dart still falling this long after it struck (it fell where nothing stops it) is taken away
const LIE := 0.0050       # lying on its side: its point's end of it on the barrel (its axis this high over the floor),
const LIE_TILT := 0.040   # ...its flight's end up on two fins (its axis tipped up toward the back this much)
const ON := 1             # what the shot did where the dart got to: struck an enemy (it sticks there a moment),
const HARD := 2           # something it goes into (a wall, a floor: it stays), something it glances off (GLANCED), or
const GLANCED := 3        # nothing (0: it flies on past)

var root: Node3D
var eye := Vector3.INF   # where you see them from (Guns sets it each frame): the size they are drawn on their way, their streaks
var flying: Array = []   # each: {"from", "to", "d", "follow": Callable, "n", "t", "T", "hit": Callable, "state": "fly"/"stuck"/"fall", "p" (its point), "v", "b", "spin", "life", "s", "tap", "col"}
var resting: Array = []  # each stuck or lying dart: [its place (Transform3D: its point at the origin, its back toward +z), its flight's colour]
var _fly: MeshInstance3D
var _rest: MeshInstance3D
var _trail: MeshInstance3D
var _tv := PackedVector3Array(); var _tn := PackedVector3Array(); var _tc: Array = []; var _ti := PackedInt32Array()   # (_tc: the colours, a set for each flight's)

func _ready_meshes() -> void:
	if _fly != null or root == null: return
	for c: Color in DartGunArt.FLIGHTS:
		var k := ArtKit.new(); k.detail = 0.6; DartGunArt.room_dart(k, c)   # (its point at the origin, its back toward +z)
		_tv = k.vs; _tn = k.ns; _tc.push_back(k.cs); _ti = k.idx
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true; mat.roughness = 0.35
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED   # (the flight's fins: thin film, seen from both sides)
	for i in 2:
		var mi := MeshInstance3D.new(); mi.mesh = ArrayMesh.new(); mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); root.add_child(mi); Gfx.three_like(mi)
		if i == 0: _fly = mi
		else: _rest = mi
	var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.vertex_color_use_as_albedo = true; sm.vertex_color_is_srgb = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.cull_mode = BaseMaterial3D.CULL_DISABLED; sm.disable_fog = true
	_trail = MeshInstance3D.new(); _trail.mesh = ArrayMesh.new(); _trail.material_override = sm; _trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_trail.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); root.add_child(_trail)

## a dart off from `from` to `to` along d, its flight colour col (DartGunArt.FLIGHTS): follow (if valid) says where its mark
## is now (an enemy's hit point, moving with it); n is a surface's way out there; hit is called with the point as it gets
## there and says what it struck (ON, HARD, GLANCED or 0)
func launch(from: Vector3, to: Vector3, d: Vector3, follow: Callable, n: Vector3, hit: Callable, col := 0) -> void:
	_ready_meshes()
	var T := clampf(from.distance_to(to) / SPEED, 0.02, MAX_T)
	flying.push_back({"from": from, "to": to, "d": d, "follow": follow, "n": n, "t": 0.0, "T": T, "hit": hit, "state": "fly", "p": from, "v": d * SPEED,
		"b": _facing(d), "spin": Vector3.ZERO, "life": 0.0, "s": SIZE, "tap": false, "col": posmod(col, DartGunArt.FLIGHTS.size())})

## its point along d (its back behind it)
static func _facing(d: Vector3) -> Basis:
	return Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.99 else Vector3.RIGHT)

## how big a dart on its way is drawn at p: its size stuck in the room near your eye, more (up to FAR times) further off
func size_at(p: Vector3) -> float:
	if not eye.is_finite(): return SIZE
	return SIZE * clampf(1.0 + (eye.distance_to(p) - 1.0) * (FAR - 1.0) / 10.0, 1.0, FAR)

## where a dart on its way is at time t of T: along the line to its mark, lifted in the arc gravity would give it
static func arc(from: Vector3, to: Vector3, t: float, T: float) -> Vector3:
	return from.lerp(to, clampf(t / T, 0.0, 1.0)) + Vector3(0.0, 0.5 * G * t * maxf(0.0, T - t), 0.0)

func update(dt: float) -> void:
	if flying.is_empty(): return
	var landed := false
	for i in range(flying.size() - 1, -1, -1):
		var a: Dictionary = flying[i]
		match str(a.state):
			"fly":
				if a.follow.is_valid():
					var now = a.follow.call()
					if now != null: a.to = now
				a.t += dt; var was: Vector3 = a.p; a.p = arc(a.from, a.to, a.t, a.T)
				var step: Vector3 = a.p - was
				if step.length_squared() > 1e-10: a.b = _facing(step.normalized())
				a.s = size_at(a.p)
				if a.t >= a.T:
					if _strike(a): flying.remove_at(i); landed = true
			"stuck":   # in an enemy: with it as it moves, until it drops off (or the enemy goes down)
				a.life += dt; a.s = lerpf(a.s, SIZE, 1.0 - exp(-dt * 8.0))
				var now = a.follow.call() if a.follow.is_valid() else null
				if now == null or a.life > STUCK: _drop(a, a.d as Vector3)
				else: a.p = (now as Vector3) + (a.d as Vector3) * BURY * float(a.s)
			_:
				a.life += dt; a.s = lerpf(a.s, SIZE, 1.0 - exp(-dt * 6.0))   # (back to its size lying about as it falls)
				if a.life > LIFE: flying.remove_at(i); continue
				a.p = ToyRoom.out_of_rug(a.p)   # (on the rug it comes down on its pile's top: ToyRoom.rug_ray, 1.63.1)
				var v: Vector3 = a.v; v.y -= G * dt; var step: Vector3 = v * dt; var len := step.length()
				if len > 1e-6 and ToyRoom.raycast(a.p, step / len, len + DartGunArt.D_SHAFT_R * 2.0 * float(a.s)):
					var n := Phys.rh_n; var at: Vector3 = a.p + step / len * Phys.rh_t
					if not a.tap: a.tap = true; Snd.play("toy_ddrop", clampf(v.length() / 4.0, 0.3, 1.0), at)   # (the first time it comes down on something: its steel barrel's clink)
					if n.y > 0.6 and (v.length() < 2.6 or a.life > 1.2):   # down on a floor: it lies there on its side, along the way it was going
						var hd := Vector3(v.x, 0.0, v.z)
						if hd.length_squared() < 1e-6: hd = Vector3((a.b as Basis).z.x, 0.0, (a.b as Basis).z.z)
						if hd.length_squared() < 1e-6: hd = Vector3.FORWARD
						_rest_at(lying(at, hd.normalized().rotated(Vector3.UP, randf_range(-PI, PI)), float(SIZE)), int(a.col))
						flying.remove_at(i); landed = true; continue
					v = (v - 2.0 * v.dot(n) * n) * 0.35; a.p = at + n * 0.01; a.spin = (a.spin as Vector3) * 0.5   # (a bounce: it loses most of its speed)
				else: a.p = (a.p as Vector3) + step
				a.v = v
				var sp: Vector3 = a.spin
				if sp.length_squared() > 1e-8: a.b = (a.b as Basis).rotated(sp.normalized(), sp.length() * dt).orthonormalized()
	_draw_flying()
	if landed: _draw_resting()

## a dart lying on the floor at `at` (the floor's point under its middle), its point toward hd: on its side, on its barrel
## and two of its fins (its flight's end up a little), s its size
static func lying(at: Vector3, hd: Vector3, s: float) -> Transform3D:
	var b := Basis.looking_at(hd, Vector3.UP)
	b = b.rotated(b.x, -LIE_TILT)   # (its back tipped up: the flight is wider than the barrel)
	return Transform3D(b, at + Vector3.UP * LIE * s - b.z * DartGunArt.D_LEN * 0.5 * s)   # (its point half its length on from its middle)

## it gets to its mark: what the shot does there, and what becomes of it (true: it has come to rest there, stuck)
func _strike(a: Dictionary) -> bool:
	var dir: Vector3 = (a.to - a.from).normalized()
	var what: int = a.hit.call(a.to)
	a.p = a.to; a.life = 0.0
	if what == ON:   # in an enemy: stuck there a moment, with it
		a.state = "stuck"; a.d = dir; a.b = _facing(dir); a.p = (a.to as Vector3) + dir * BURY * float(a.s)
		return false
	var n: Vector3 = a.n
	if what == HARD and n.length_squared() > 0.5 and dir.dot(-n) >= GLANCE:   # into a wall, the floor, the furniture: it stays there, its point in
		var s := float(SIZE)
		_rest_at(Transform3D(_facing(dir), (a.to as Vector3) + dir * BURY * s), int(a.col))
		return true
	if what == HARD or what == GLANCED:   # too slanting, or off something it does not go into: glancing off it
		var v: Vector3 = dir * SPEED; if n.length_squared() > 0.5: v = v - 2.0 * v.dot(n) * n
		var side := dir.cross(Vector3.UP); if side.length_squared() < 1e-6: side = Vector3.RIGHT
		a.state = "fall"; a.v = v * 0.05 + (n if n.length_squared() > 0.5 else -dir) * randf_range(0.6, 1.4) + side.normalized() * randf_range(-0.6, 0.6)
		a.p = (a.to as Vector3) + (n if n.length_squared() > 0.5 else -dir) * 0.02
		a.spin = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * randf_range(6.0, 14.0)
		return false
	a.state = "fall"; a.v = dir * SPEED * 0.6; a.spin = Vector3.ZERO; a.p = ToyRoom.out_of_rug(a.p)   # nothing there now: on as it was going, falling
	return false

## ...it drops off the enemy it was stuck in (d: the way it went in): out and down, turning over (off a foot down in the
## rug's pile: from its top)
func _drop(a: Dictionary, d: Vector3) -> void:
	var side := d.cross(Vector3.UP); if side.length_squared() < 1e-6: side = Vector3.RIGHT
	a.state = "fall"; a.life = 0.0; a.p = ToyRoom.out_of_rug((a.p as Vector3) - d * (BURY + 0.01) * float(a.s))
	a.v = -d * randf_range(0.4, 1.0) + side.normalized() * randf_range(-0.5, 0.5) + Vector3.UP * randf_range(0.2, 0.8)
	a.spin = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * randf_range(3.0, 8.0)

func _rest_at(xf: Transform3D, col: int) -> void:
	resting.push_back([xf, col])
	while resting.size() > MAX_REST: resting.pop_front()

## every dart in `places` as one mesh (each [its place, its flight's colour], its size in `sizes`, or SIZE)
func _mesh_of(m: ArrayMesh, places: Array, sizes := PackedFloat32Array()) -> void:
	m.clear_surfaces()
	if places.is_empty(): return
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray()
	for j in places.size():
		var xf: Transform3D = places[j][0]; var sz: float = sizes[j] if j < sizes.size() else SIZE
		vs.append_array(Transform3D(xf.basis.scaled(Vector3.ONE * sz), xf.origin) * _tv); ns.append_array(Transform3D(xf.basis, Vector3.ZERO) * _tn); cs.append_array(_tc[int(places[j][1])])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_INDEX] = _index_for(places.size())
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

## the corners' order for n darts (the one dart's, again for each: worked out once, as far as it has been needed)
var _ix := PackedInt32Array()
func _index_for(n: int) -> PackedInt32Array:
	var per := _ti.size()
	if _ix.size() < n * per:
		var nv := _tv.size()
		for j in range(_ix.size() / per, n):
			var o := PackedInt32Array(_ti)
			for q in per: o[q] += j * nv
			_ix.append_array(o)
	return _ix.slice(0, n * per)

func _draw_flying() -> void:
	if _fly == null: return
	var places: Array = []; var sizes := PackedFloat32Array()
	for a: Dictionary in flying: places.push_back([Transform3D(a.b, a.p), a.col]); sizes.push_back(a.s)
	_mesh_of(_fly.mesh, places, sizes)
	_draw_streaks()

## each dart on its way its streak: a pale wedge from its flight's end, back along the way it came (no longer than it has
## come), turned to your eye, fading out
func _draw_streaks() -> void:
	var m: ArrayMesh = _trail.mesh; m.clear_surfaces()
	if not eye.is_finite(): return
	var vs := PackedVector3Array(); var cs := PackedColorArray(); var end := Color(STREAK_COL, 0.0)
	for a: Dictionary in flying:
		if a.state != "fly": continue
		var fw: Vector3 = -(a.b as Basis).z; var sz: float = a.s
		var tail: Vector3 = (a.p as Vector3) - fw * DartGunArt.D_LEN * sz
		var back := minf(STREAK, ((a.p as Vector3) - (a.from as Vector3)).length() - DartGunArt.D_LEN * sz)
		var side := fw.cross(eye - tail)
		if back < 0.03 or side.length_squared() < 1e-10: continue
		side = side.normalized() * DartGunArt.D_SPAN * sz * 0.35
		vs.append_array([tail + side, tail - side, tail - fw * back]); cs.append_array([STREAK_COL, STREAK_COL, end])
	if vs.is_empty(): return
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_COLOR] = cs
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
func _draw_resting() -> void:
	if _rest != null: _mesh_of(_rest.mesh, resting)

## none in the air, none stuck or lying about (a stage begun again)
func clear() -> void:
	flying.clear(); resting.clear()
	if _fly != null: (_fly.mesh as ArrayMesh).clear_surfaces(); (_rest.mesh as ArrayMesh).clear_surfaces(); (_trail.mesh as ArrayMesh).clear_surfaces()
