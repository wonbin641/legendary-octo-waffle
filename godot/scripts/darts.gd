class_name Darts
extends RefCounted
## Stage 5's foam-dart blaster's darts in the room (1.52.0), as the owner's film shows them: each shot a dart flies out of the
## muzzle (blue foam, its orange rubber tip first, in a shallow arc), strikes what you aimed at, bounces off it, falls
## tumbling and lies where it lands. The shot's aim is found as any shot's (Guns.fire); what it does there (the damage, the
## hit's mark and sound) waits for the dart to get there, and is done only if what it was sent at is still there to take it
## (one that has gone down meanwhile: the dart flies on past). It follows a moving enemy to where its hit point has gone.
## The room keeps the last MAX_REST darts lying about (the oldest taken away first). A real dart is hard to follow: on its way
## each is drawn bigger the further it is from your eye and leaves a pale streak behind it, fading (the film's blur). One mesh
## for the darts in the air (made again each frame they move), one for those lying about (made again as one comes to rest),
## both of NerfArt's dart, and one for the streaks.

const SPEED := 26.0       # metres a second (a foam dart's, about: the film's crosses its two metres in a few frames)
const MAX_T := 0.5        # ...but no longer than this on its way: further off, it goes faster
const G := 9.8            # its arc on the way, and its fall after
const MAX_REST := 48      # the darts left lying in the room
const SIZE := 1.4         # drawn a little bigger than the toy's own (12.8 mm across), to be seen lying in the room
const FAR := 1.8          # ...and on its way, bigger again the further it is from your eye (as much as this, by 11 m), so you can follow it
const STREAK := 1.1       # the pale streak it leaves behind it on its way (metres; its film's blur), fading out
const STREAK_COL := Color(0.80, 0.88, 1.0, 0.5)
const LIFE := 3.0         # a dart still falling this long after it struck (it fell where nothing stops it) is taken away
const ON := 1             # what the shot did where the dart got to: struck something soft (an enemy: it bounces back off it),
const HARD := 2           # something hard (a wall, a floor, a crate: it glances off), or nothing (0: it flies on past)

var root: Node3D
var eye := Vector3.INF   # where you see them from (Guns sets it each frame): the size they are drawn on their way, their streaks
var flying: Array = []   # each: {"from", "to", "follow": Callable (where its mark is now), "n" (a hard surface's way out), "t", "T", "hit": Callable, "fall", "p", "v", "b", "spin", "life", "s" (its size), "tap" (it has come down once)}
var resting: Array = []  # each lying dart's place (Transform3D)
var _fly: MeshInstance3D
var _rest: MeshInstance3D
var _trail: MeshInstance3D
var _tv := PackedVector3Array(); var _tn := PackedVector3Array(); var _tc := PackedColorArray(); var _ti := PackedInt32Array()

func _ready_meshes() -> void:
	if _fly != null or root == null: return
	var k := ArtKit.new(); k.detail = 0.6; NerfArt.dart(k, Vector3(0.0, 0.0, -NerfArt.DART_L * 0.5), 10)   # (its middle at the origin, its tip toward -z)
	_tv = k.vs; _tn = k.ns; _tc = k.cs; _ti = k.idx
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true; mat.roughness = 0.8
	for i in 2:
		var mi := MeshInstance3D.new(); mi.mesh = ArrayMesh.new(); mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); root.add_child(mi); Gfx.three_like(mi)
		if i == 0: _fly = mi
		else: _rest = mi
	var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.vertex_color_use_as_albedo = true; sm.vertex_color_is_srgb = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.cull_mode = BaseMaterial3D.CULL_DISABLED; sm.disable_fog = true
	_trail = MeshInstance3D.new(); _trail.mesh = ArrayMesh.new(); _trail.material_override = sm; _trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_trail.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); root.add_child(_trail)

## a dart off from `from` to `to` along d: follow (if valid) says where its mark is now (an enemy's hit point, moving with
## it); n is a hard surface's way out there; hit is called with the point as it gets there and says what it struck (ON, HARD
## or 0)
func launch(from: Vector3, to: Vector3, d: Vector3, follow: Callable, n: Vector3, hit: Callable) -> void:
	_ready_meshes()
	var T := clampf(from.distance_to(to) / SPEED, 0.02, MAX_T)
	flying.push_back({"from": from, "to": to, "d": d, "follow": follow, "n": n, "t": 0.0, "T": T, "hit": hit, "fall": false, "p": from, "v": d * SPEED,
		"b": Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.99 else Vector3.RIGHT), "spin": Vector3.ZERO, "life": 0.0, "s": SIZE, "tap": false})

## how big a dart on its way is drawn at p: its size lying about near your eye, more (up to FAR times) further off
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
		if not a.fall:
			if a.follow.is_valid():
				var now = a.follow.call()
				if now != null: a.to = now
			a.t += dt; var was: Vector3 = a.p; a.p = arc(a.from, a.to, a.t, a.T)
			var step: Vector3 = a.p - was
			if step.length_squared() > 1e-10: a.b = Basis.looking_at(step.normalized(), Vector3.UP if absf(step.normalized().y) < 0.99 else Vector3.RIGHT)
			a.s = size_at(a.p)
			if a.t >= a.T: _strike(a)
		else:
			a.life += dt; a.s = lerpf(a.s, SIZE, 1.0 - exp(-dt * 6.0))   # (back to its size lying about as it falls)
			if a.life > LIFE: flying.remove_at(i); continue
			a.p = ToyRoom.out_of_rug(a.p)   # (on the rug it comes down on its pile's top: ToyRoom.rug_ray, 1.63.1)
			var v: Vector3 = a.v; v.y -= G * dt; var step: Vector3 = v * dt; var len := step.length()
			if len > 1e-6 and ToyRoom.raycast(a.p, step / len, len + NerfArt.DART_R * a.s):
				var n := Phys.rh_n; var at: Vector3 = a.p + step / len * Phys.rh_t
				if not a.tap: a.tap = true; Snd.play("toy_dart_drop", clampf(v.length() / 4.0, 0.3, 1.0), at)   # (the first time it comes down on something: a light 'tk')
				if n.y > 0.6 and (v.length() < 2.6 or a.life > 1.2):   # down on a floor: it lies there, along the way it was going
					var hd := Vector3(v.x, 0.0, v.z)
					if hd.length_squared() < 1e-6: hd = Vector3((a.b as Basis).z.x, 0.0, (a.b as Basis).z.z)
					if hd.length_squared() < 1e-6: hd = Vector3.FORWARD
					hd = hd.normalized().rotated(Vector3.UP, randf_range(-0.6, 0.6))
					_rest_at(Transform3D(Basis.looking_at(hd, Vector3.UP).rotated(hd, randf_range(-PI, PI)), at + n * NerfArt.DART_R * SIZE))
					flying.remove_at(i); landed = true; continue
				v = (v - 2.0 * v.dot(n) * n) * 0.35; a.p = at + n * 0.01; a.spin = (a.spin as Vector3) * 0.5   # (a bounce: it loses most of its speed)
			else: a.p = (a.p as Vector3) + step
			a.v = v
			var sp: Vector3 = a.spin
			if sp.length_squared() > 1e-8: a.b = (a.b as Basis).rotated(sp.normalized(), sp.length() * dt).orthonormalized()
	_draw_flying()
	if landed: _draw_resting()

## it gets to its mark: what the shot does there, and how it comes off
func _strike(a: Dictionary) -> void:
	var dir: Vector3 = (a.to - a.from).normalized()
	var what: int = a.hit.call(a.to)
	a.fall = true; a.p = a.to; a.life = 0.0
	var side := dir.cross(Vector3.UP); if side.length_squared() < 1e-6: side = Vector3.RIGHT
	side = side.normalized()
	if what == ON:   # off an enemy: back the way it came, up and to a side
		a.v = -dir * randf_range(1.6, 3.2) + side * randf_range(-1.2, 1.2) + Vector3.UP * randf_range(1.2, 2.6); a.p = (a.to as Vector3) - dir * 0.05
	elif what == HARD:   # off a wall or a floor: glancing off it
		var n: Vector3 = a.n; var v: Vector3 = dir * SPEED; v = v - 2.0 * v.dot(n) * n
		a.v = v * 0.08 + n * randf_range(0.6, 1.4) + side * randf_range(-0.6, 0.6); a.p = (a.to as Vector3) + n * 0.02
	else:   # nothing there now: on as it was going, falling
		a.v = dir * SPEED * 0.6
	a.p = ToyRoom.out_of_rug(a.p)   # (off an enemy's foot down in the rug's pile: from its top)
	a.spin = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * randf_range(8.0, 18.0) if what != 0 else Vector3.ZERO

func _rest_at(xf: Transform3D) -> void:
	resting.push_back(xf)
	while resting.size() > MAX_REST: resting.pop_front()

## every dart in `places` as one mesh (each its size in `sizes`, or SIZE)
func _mesh_of(m: ArrayMesh, places: Array, sizes := PackedFloat32Array()) -> void:
	m.clear_surfaces()
	if places.is_empty(): return
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray()
	for j in places.size():
		var xf: Transform3D = places[j]; var sz: float = sizes[j] if j < sizes.size() else SIZE
		vs.append_array(Transform3D(xf.basis.scaled(Vector3.ONE * sz), xf.origin) * _tv); ns.append_array(Transform3D(xf.basis, Vector3.ZERO) * _tn); cs.append_array(_tc)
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
	for a: Dictionary in flying: places.push_back(Transform3D(a.b, a.p)); sizes.push_back(a.s)
	_mesh_of(_fly.mesh, places, sizes)
	_draw_streaks()

## each dart on its way its streak: a pale wedge from its back end, back along the way it came (no longer than it has come),
## turned to your eye, fading out
func _draw_streaks() -> void:
	var m: ArrayMesh = _trail.mesh; m.clear_surfaces()
	if not eye.is_finite(): return
	var vs := PackedVector3Array(); var cs := PackedColorArray(); var end := Color(STREAK_COL, 0.0)
	for a: Dictionary in flying:
		if a.fall: continue
		var fw: Vector3 = -(a.b as Basis).z; var sz: float = a.s
		var tail: Vector3 = (a.p as Vector3) - fw * NerfArt.DART_L * 0.5 * sz
		var back := minf(STREAK, ((a.p as Vector3) - (a.from as Vector3)).length() - NerfArt.DART_L * 0.5 * sz)
		var side := fw.cross(eye - tail)
		if back < 0.03 or side.length_squared() < 1e-10: continue
		side = side.normalized() * NerfArt.DART_R * sz * 0.8
		vs.append_array([tail + side, tail - side, tail - fw * back]); cs.append_array([STREAK_COL, STREAK_COL, end])
	if vs.is_empty(): return
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_COLOR] = cs
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
func _draw_resting() -> void:
	if _rest != null: _mesh_of(_rest.mesh, resting)

## none in the air, none lying about (a stage begun again)
func clear() -> void:
	flying.clear(); resting.clear()
	if _fly != null: (_fly.mesh as ArrayMesh).clear_surfaces(); (_rest.mesh as ArrayMesh).clear_surfaces(); (_trail.mesh as ArrayMesh).clear_surfaces()
