class_name Squirts
extends RefCounted
## Stage 5's pump water gun's water in the room (1.56.0), as the owner's moving picture shows it: each shot the nozzle
## squirts for a moment (SPURT) one thick jet of clear water out to where you aim, and round it a spray of drops, one
## stream of them to where each of the shot's nine pellets struck. The shot itself is done as any shot (Guns.fire: at
## once): the water is what you see of it, nothing waits for it. A stream's front goes out at SPEED (no longer than MAX_T
## on its way: further off, faster), up in a little arc over the straight line and down onto it, as water thrown falls;
## its tail leaves the nozzle SPURT after it, so
## for a moment the whole way is water, and while it squirts it stays on the nozzle (follow) as the gun kicks or you move.
## The jet: whole near the nozzle, like a rod of glass (its edges and a line of light along its top brighter than its
## body, which you see through), swelling and breaking up as it goes (BREAK) into the drops round its front. Where a
## stream gets to it splashes (the jet more; the first four of the spray), and on a wall or the floor it leaves the place
## wet: a dark patch that dries in WET_LIFE (the last MAX_WET of them kept; the jet's bigger). The landing's sound goes
## with the first stream that lands on something. Drawn as ribbons turned to your eye and drops as little cards, all of
## them one mesh made again each frame they move (once: while one is on the nozzle, by follow, after the gun is posed); the
## wet patches another, made again as one comes or goes and, as they dry, each WET_EVERY (each patch's shape worked out
## once, as it comes). A stream far off is drawn no thinner than MIN_W of its distance (else it would be lost a few metres
## off).

const SPEED := 24.0       # its front, metres a second
const MAX_T := 0.32       # ...no longer than this on its way, no shorter than MIN_T
const MIN_T := 0.05
const SPURT := 0.16       # the seconds the nozzle squirts: a stream's tail leaves it this long after its front
const ARC := 0.05         # how far a stream's middle is up over the straight line (of its length): a little arc
const W0 := 0.030         # how thick the jet is at the nozzle, and spread to by its front
const W1 := 0.12
const MIN_W := 0.006      # ...no thinner than this of its distance from your eye
const BREAK := Vector2(0.30, 0.85)   # how far along it the jet breaks up: from, to (of the way)
const STEPS := 16         # the jet's points along it
const DROPS := 14         # the drops round its front
const SPRAY := 9          # the drops along each of the spray's streams, how big they get (of their distance from your eye)
const SPRAY_R := 0.0042
## the jet across (from its one edge to the other, of its width; the line of light on the side up): where, what colour
const PROFILE := [[-0.5, 0], [-0.40, 1], [-0.16, 2], [0.12, 2], [0.24, 3], [0.36, 1], [0.5, 0]]
const BODY := Color(0.62, 0.82, 1.0, 0.42)    # the water (screen colours): its body, seen through
const RIM := Color(0.84, 0.94, 1.0, 0.78)     # ...its edges, where you look through more of it
const SHINE := Color(1.0, 1.0, 1.0, 0.95)     # ...the light along its top
const DROP := Color(0.93, 0.97, 1.0, 0.92)    # a drop's bright middle
const WET := Color(0.0, 0.02, 0.05, 0.24)     # a wet patch (darker where it is wet)
const WET_LIFE := 9.0
const MAX_WET := 48
const WET_R := Vector2(0.07, 0.16)            # its size (each its own; the jet's JET_WET times as big)
const JET_WET := 1.7
const OFF := 0.004                            # ...this far out of what it is on

var root: Node3D
var eye := Vector3.INF    # where you see them from (Guns sets it each frame)
var flying: Array = []    # each: {"from", "to", "n", "mark", "t", "T", "splash", "sound", "seed", "landed", "jet"}
var wet: Array = []       # each: [its place (Transform3D: its middle, z out of what it is on), its size, its age, its points (wet_pts)]
var _jet: MeshInstance3D
var _wet: MeshInstance3D
var _follow_due := false  # (a stream is on the nozzle: follow draws them this frame, once the gun is posed)
var _wet_due := false     # (a patch came or went: drawn again this frame)
var _wet_t := 0.0         # (the seconds since they were drawn)
const WET_EVERY := 0.25

func _ready_meshes() -> void:
	if _jet != null or root == null: return
	for i in 2:
		var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.vertex_color_use_as_albedo = true; sm.vertex_color_is_srgb = true
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.cull_mode = BaseMaterial3D.CULL_DISABLED; sm.disable_fog = i == 0
		if i == 1: sm.render_priority = -1   # (the wet patches under the water landing on them)
		var mi := MeshInstance3D.new(); mi.mesh = ArrayMesh.new(); mi.material_override = sm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); root.add_child(mi)
		if i == 0: _jet = mi
		else: _wet = mi

## a stream off from `from` (the nozzle) to `to` (where it struck); n is the way out of what it struck there (none: the open
## air, it falls apart there); mark: a wall or the floor (wet after); splash: it splashes where it lands; sound: it is the
## shot's landing sound; jet: the shot's thick jet (else a stream of the spray round it)
func launch(from: Vector3, to: Vector3, n := Vector3.ZERO, mark := false, splash := true, sound := false, jet := false) -> void:
	_ready_meshes()
	if n.y > 0.6 and to.y < 0.01: to.y += ToyRoom.rug(to.x, to.z)   # (the floor, down through the rug's pile: its top)
	var T := clampf(from.distance_to(to) / SPEED, MIN_T, MAX_T)
	flying.push_back({"from": from, "to": to, "n": n, "mark": mark, "t": 0.0, "T": T, "splash": splash, "sound": sound, "seed": randf() * 100.0, "landed": false, "jet": jet})

## where a stream from a to b is s of the way along (0..1): the straight line, a little up over it
static func at_s(a: Vector3, b: Vector3, s: float) -> Vector3:
	return a.lerp(b, s) + Vector3.UP * (ARC * a.distance_to(b) * 4.0 * s * (1.0 - s))

## how far along a stream its front and its tail are t seconds after it left (T: its time on its way)
static func span(t: float, T: float) -> Vector2: return Vector2(clampf((t - SPURT) / T, 0.0, 1.0), clampf(t / T, 0.0, 1.0))

## how thick the jet is drawn s of its way along, at p
func width_at(s: float, p: Vector3) -> float:
	var w := lerpf(W0, W1, s * s)
	return maxf(w, eye.distance_to(p) * MIN_W) if eye.is_finite() else w

func update(dt: float) -> void:
	for i in range(wet.size() - 1, -1, -1):
		wet[i][2] = float(wet[i][2]) + dt
		if float(wet[i][2]) >= WET_LIFE: wet.remove_at(i); _wet_due = true
	if not flying.is_empty():
		for i in range(flying.size() - 1, -1, -1):
			var a: Dictionary = flying[i]
			a.t = float(a.t) + dt
			if not a.landed and float(a.t) >= float(a.T): _land(a)
			if float(a.t) >= float(a.T) + SPURT: flying.remove_at(i)
		var due := false
		for a: Dictionary in flying:
			if float(a.t) < SPURT: due = true; break
		if not due or _follow_due: _draw_jets()   # (else follow draws them; if it did not come last frame, the gun put away, here)
		_follow_due = due
	_wet_t += dt
	if _wet_due or (_wet_t >= WET_EVERY and not wet.is_empty()): _draw_wet()

## the nozzle where it is now (main gives it each frame, once it has posed the gun in your hands): a stream it is squirting
## (SPURT) stays on it, so it goes with the gun as it kicks, as you move or fall
func follow(at: Vector3) -> void:
	for a: Dictionary in flying:
		if float(a.t) < SPURT: a.from = at
	if _follow_due: _follow_due = false; _draw_jets()

## its front gets to where it struck: a splash (the jet's bigger), the place wet, the sound
func _land(a: Dictionary) -> void:
	a.landed = true
	var n: Vector3 = a.n; var to: Vector3 = a.to; var jet: bool = a.jet
	if n.length_squared() < 0.5: return   # (the open air: it falls apart into the spray there)
	if a.splash and root is Fx:
		for i in (3 if jet else 1): (root as Fx).splash(to + n * 0.02)
	if a.mark:
		var z := n.normalized(); var x := z.cross(Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT).normalized()
		var b := Basis(x, z.cross(x), z).rotated(z, randf() * TAU); var xf := Transform3D(b, to + z * OFF); var r := randf_range(WET_R.x, WET_R.y) * (JET_WET if jet else 1.0)
		wet.push_back([xf, r, 0.0, wet_pts(xf, r)])
		while wet.size() > MAX_WET: wet.pop_front()
		_wet_due = true
	if a.sound: Snd.play("toy_hit_shotgun", 1.0, to)

## every stream on its way, one mesh: the jet, the spray
func _draw_jets() -> void:
	if _jet == null: return
	var m: ArrayMesh = _jet.mesh; m.clear_surfaces()
	if not eye.is_finite() or flying.is_empty(): return
	var vs := PackedVector3Array(); var cs := PackedColorArray(); var ix := PackedInt32Array()
	for a: Dictionary in flying:
		var sp := span(float(a.t), float(a.T))
		if sp.y - sp.x < 1e-4: continue
		if a.jet: _jet_strip(a, sp, vs, cs, ix)
		else: _spray(a, sp, vs, cs, ix)
	if vs.is_empty(): return
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_INDEX] = ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

## the way across a stream at p (along fw) as your eye sees it, the side up (where the light along its top is)
func _side(fw: Vector3, p: Vector3) -> Vector3:
	var side := fw.cross(eye - p)
	if side.length_squared() < 1e-10: side = fw.cross(Vector3.UP)
	if side.length_squared() < 1e-10: return Vector3.RIGHT
	side = side.normalized()
	return -side if side.y < 0.0 else side

## the jet: a ribbon from its tail to its front turned to your eye, across it PROFILE (see-through edges, its rim, its body,
## the light along its top), shaking a little as water does; whole near the nozzle, swelling and fainter as it breaks up
## (BREAK), in lumps; and the drops round its front
func _jet_strip(a: Dictionary, sp: Vector2, vs: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array) -> void:
	var from: Vector3 = a.from; var to: Vector3 = a.to; var sd: float = a.seed; var t: float = a.t
	var fade := 1.0 - smoothstep(0.0, 1.0, sp.x)   # (thinner, fainter as its last water leaves the nozzle and it is used up)
	var cols := [Color(RIM, 0.0), RIM, BODY, SHINE]; var NP := PROFILE.size()
	var base := vs.size()
	for j in STEPS:
		var u := float(j) / (STEPS - 1); var s := lerpf(sp.x, sp.y, u)
		var p := at_s(from, to, s); var fw := (at_s(from, to, minf(1.0, s + 0.02)) - at_s(from, to, maxf(0.0, s - 0.02))).normalized()
		var side := _side(fw, p); var up := side.cross(fw).normalized()
		var brk := smoothstep(BREAK.x, BREAK.y, s)
		var w := width_at(s, p) * (0.86 + 0.14 * sin(s * 37.0 + t * 55.0 + sd)) * (1.0 + 0.45 * brk * absf(sin(s * 61.0 + sd * 3.0))) * (0.55 + 0.45 * fade)
		p += side * w * (0.12 + 0.5 * brk) * sin(s * 23.0 + t * 40.0 + sd * 2.0) * s + up * w * 0.3 * brk * sin(s * 41.0 + sd)   # (it wavers as it goes)
		var front := smoothstep(0.82, 1.0, u) if sp.y < 1.0 else smoothstep(0.9, 1.0, u)   # (its front: fainter, broken)
		var tail := 1.0 - smoothstep(0.0, 0.12, u) if sp.x > 0.0 else 0.0                      # (...its tail once it has left the nozzle)
		var k := (1.0 - 0.75 * brk) * (1.0 - 0.8 * front) * (1.0 - 0.8 * tail) * (0.35 + 0.65 * fade)
		for q in NP:
			var pr: Array = PROFILE[q]; var c: Color = cols[pr[1]]
			vs.push_back(p + side * w * float(pr[0])); cs.push_back(Color(c, c.a * k))
	for j in STEPS - 1:
		for q in NP - 1:
			var r0 := base + j * NP + q; var r1 := r0 + NP
			ix.append_array([r0, r1, r0 + 1, r0 + 1, r1, r1 + 1])
	# the drops round its front (and, as it breaks up, along it)
	var rng := RandomNumberGenerator.new(); rng.seed = int(sd * 1000.0)
	for dI in DROPS:
		var s := clampf(sp.y - rng.randf() * maxf(0.12, (sp.y - BREAK.x) * 0.6), sp.x, 1.0)
		var p := at_s(from, to, s); var fw := (to - from).normalized(); var side := _side(fw, p); var up := side.cross(fw).normalized()
		var spread := width_at(s, p) * (0.8 + 1.6 * smoothstep(BREAK.x, 1.0, s))
		p += side * rng.randf_range(-1.0, 1.0) * spread + up * rng.randf_range(-0.8, 1.0) * spread * 0.8
		_drop(p, maxf(width_at(s, p) * rng.randf_range(0.10, 0.24), 0.0035), DROP.a * (0.45 + 0.55 * fade), side, up, vs, cs, ix)

## a stream of the spray: drops strung along its way out to where its pellet struck, sparser and bigger further out, and a
## faint thread of water through them
func _spray(a: Dictionary, sp: Vector2, vs: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array) -> void:
	var from: Vector3 = a.from; var to: Vector3 = a.to; var sd: float = a.seed; var t: float = a.t
	var fade := 1.0 - smoothstep(0.0, 1.0, sp.x)
	var rng := RandomNumberGenerator.new(); rng.seed = int(sd * 1000.0)
	var fw := (to - from).normalized()
	var s0 := maxf(sp.x, 0.06)
	if s0 < sp.y:   # the thread
		var base := vs.size(); var n := 6
		for j in n:
			var s := lerpf(s0, sp.y, float(j) / (n - 1)); var p := at_s(from, to, s); var side := _side(fw, p)
			var w := maxf(0.006, eye.distance_to(p) * SPRAY_R * 0.6); var c := Color(RIM, 0.30 * fade * (1.0 - 0.7 * float(j) / (n - 1)) * smoothstep(0.06, 0.2, s))
			vs.append_array([p - side * w * 0.5, p, p + side * w * 0.5]); cs.append_array([Color(RIM, 0.0), c, Color(RIM, 0.0)])
		for j in n - 1:
			var r0 := base + j * 3
			ix.append_array([r0, r0 + 3, r0 + 1, r0 + 1, r0 + 3, r0 + 4, r0 + 1, r0 + 4, r0 + 2, r0 + 2, r0 + 4, r0 + 5])
	for dI in SPRAY:
		var s := lerpf(s0, sp.y, clampf((dI + rng.randf()) / SPRAY, 0.0, 1.0))
		if s <= sp.x: continue
		var p := at_s(from, to, s); var side := _side(fw, p); var up := side.cross(fw).normalized()
		var r := maxf(eye.distance_to(p) * SPRAY_R * rng.randf_range(0.6, 1.3) * (0.6 + 0.6 * s), 0.003)
		p += (side * rng.randf_range(-1.0, 1.0) + up * rng.randf_range(-1.0, 1.0)) * r * (1.0 + 2.0 * s) + side * r * sin(t * 30.0 + dI + sd)
		_drop(p, r, DROP.a * (0.4 + 0.6 * fade) * smoothstep(0.04, 0.16, s), side, up, vs, cs, ix)

## a drop: a little card turned to your eye, bright in its middle, clear at its edge
static func _drop(p: Vector3, r: float, alpha: float, side: Vector3, up: Vector3, vs: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array) -> void:
	var db := vs.size(); var clear := Color(DROP, 0.0)
	vs.append_array([p, p + side * r, p + up * r, p - side * r, p - up * r]); cs.append_array([Color(DROP, alpha), clear, clear, clear, clear])
	ix.append_array([db, db + 1, db + 2, db, db + 2, db + 3, db, db + 3, db + 4, db, db + 4, db + 1])

## every wet patch: a dark disc soft at its edge (dark to WET_IN of its size, then fading out), its outline a little uneven
## (each its own), fading as it dries
const WET_SEG := 20
const WET_IN := 0.55
const WET_N := 1 + 2 * WET_SEG   # (a patch's points: its middle, the ring where it is dark to, its edge)
## ...a patch's points (where, its size): its middle, the inner ring, the edge
static func wet_pts(xf: Transform3D, r: float) -> PackedVector3Array:
	var vs := PackedVector3Array(); vs.resize(WET_N); vs[0] = xf.origin; var ph := r * 97.0
	for j in WET_SEG:
		var ang := TAU * j / WET_SEG; var rr := r * (1.0 + 0.12 * sin(ang * 3.0 + ph) + 0.06 * sin(ang * 5.0 + ph * 2.3))
		vs[1 + j] = xf * Vector3(cos(ang) * rr * WET_IN, sin(ang) * rr * WET_IN, 0.0); vs[1 + WET_SEG + j] = xf * Vector3(cos(ang) * rr, sin(ang) * rr, 0.0)
	return vs
## ...their triangles, for as many as there can be (each patch's the same, its points after the one before's)
static var _wet_ix := PackedInt32Array()
static var _wet_edge := PackedColorArray()
static func _wet_tris() -> PackedInt32Array:
	if _wet_ix.is_empty():
		for i in MAX_WET:
			var b := i * WET_N
			for j in WET_SEG:
				var a0 := b + 1 + j; var a1 := b + 1 + (j + 1) % WET_SEG
				_wet_ix.append_array([b, a0, a1, a0, a0 + WET_SEG, a1, a1, a0 + WET_SEG, a1 + WET_SEG])
		_wet_edge.resize(WET_SEG); _wet_edge.fill(Color(WET, 0.0))
	return _wet_ix
func _draw_wet() -> void:
	_wet_due = false; _wet_t = 0.0
	if _wet == null: return
	var m: ArrayMesh = _wet.mesh; m.clear_surfaces()
	if wet.is_empty(): return
	var ix := _wet_tris().slice(0, wet.size() * WET_SEG * 9)
	var vs := PackedVector3Array(); var cs := PackedColorArray(); var inner := PackedColorArray(); inner.resize(1 + WET_SEG)
	for q: Array in wet:
		var dry := 1.0 - smoothstep(WET_LIFE * 0.35, WET_LIFE, float(q[2]))
		inner.fill(Color(WET, WET.a * dry)); vs.append_array(q[3]); cs.append_array(inner); cs.append_array(_wet_edge)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_INDEX] = ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

## no water in the air, nothing wet (a stage begun again)
func clear() -> void:
	flying.clear(); wet.clear(); _follow_due = false; _wet_due = false
	if _jet != null: (_jet.mesh as ArrayMesh).clear_surfaces(); (_wet.mesh as ArrayMesh).clear_surfaces()
