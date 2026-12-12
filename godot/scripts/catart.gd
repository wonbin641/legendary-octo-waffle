class_name CatArt
extends RefCounted
## Stage 5's catapults (1.72.0: the second of the three steps the owner set for the toy room, the whole look, after the
## owner's four pictures and film of a wooden toy catapult). A chassis of two oak rails on four spoked wheels; an A-frame on
## each rail with a round boss where its legs meet and a padded crossbar between the two; the arm on an axle low at the
## front, a carved bowl at its end; a winch at the back (a drum with its rope coiled on it, turned by a brass wheel of pegs)
## whose rope holds the arm down; a steel spring down each side from the A-frame's boss to the rail; brass bolts.
## Varnished oak, its grain along each piece, its sawn ends showing their rings.
## Measures in the catapult's own frame: x across, y up, z the way it throws (its front), its middle on the floor at 0. The
## arm's in its own: the axle at 0, the arm along -z, turned about x by its angle (LOAD at rest, STOP against the crossbar).
## What stands still goes into the room's meshes (frame: RoomArt's kits, as the rest of the room); what moves (the arm, the
## drum with its rope and its wheel of pegs, the rope up to the arm, the springs) is a mesh each, made once (part), and
## ToyRoom moves them (rig, fire, animate). What stands in your way: boxes(). How far the player goes into it is the owner's third step.

const OAK := Color("d8a468")
const OAK_DK := Color("c28b51")
const BAR := Color("8a5a32")        # the crossbar: a darker wood
const COLLAR := Color("cf9b5c")     # ...its collars: a lighter
const BRASS := Color("dcae55")
const STEEL := Color("8f969e")
const ROPE := Color("cfb98f")

const RX := Vector2(0.76, 1.10)      # the rails: inner and outer x (one each side)
const RY := Vector2(0.30, 0.70)      # ...their foot and their top
const RZ := 2.0                      # ...half their length
const WR := 0.36                     # the wheels: their radius (their middles as high)
const WX := Vector2(1.14, 1.38)      # ...inner and outer x
const WZ := 1.42                     # ...at z +-WZ
const LX := Vector2(0.73, 0.99)      # the A-frames' legs: inner and outer x
const LEG_W := 0.25                  # ...each leg's width, in its side
const APEX := Vector2(0.21, 1.86)    # (z, y): where an A-frame's legs meet, the crossbar's axis
const FEET := [-1.10, 1.42]          # z of the legs' feet on the rail's top: the back leg's, the front leg's (over the front wheel)
const BOSS_R := 0.16                 # the round boss over the legs' joint, outside
const PIVOT := Vector3(0.0, 0.84, 0.83)   # the arm's axle
const AXLE_R := 0.055
const ARM_W := 0.10                  # the arm: half its width
const ARM_H := 0.08                  # ...half its depth
const ARM_END := -2.60               # ...its far end (z in its frame), in the bowl's wall
const BOWL := Vector3(0.0, 0.37, -2.95)   # the bowl's rim's middle, in the arm's frame (it hangs out over the rails' back ends)
const BOWL_TILT := 0.2181662         # ...its axis leant back from the arm's up (12.5 degrees: level as it throws)
const BOWL_R := Vector2(0.56, 0.48)  # ...outside: its radius at the rim, its depth
const BOWL_IN := Vector2(0.505, 0.43) # ...its hollow
const LOAD := 0.4625123              # the arm at rest: 26.5 degrees up from level, toward the back (as the owner's pictures)
const STOP := 0.8630768              # ...against the crossbar's pad: 49.5 degrees (its top face on the pad)
const PAD_R := 0.112                 # the crossbar's radius (where the arm strikes it)
const DRUM := Vector3(0.0, 0.56, -1.72)   # the winch's axle (through the rails, as high as their middle)
const DRUM_R := 0.11
const ROPE_R := 0.026
const COIL_R := DRUM_R + 3.0 * ROPE_R # the middle of the rope's outer turns on the drum
const HOOK := Vector3(0.0, -0.08, -1.85)  # where the rope's eye hangs under the arm (the arm's frame)
const EYE := 0.035                   # ...the eye's radius
const RING := Vector2(0.245, 0.07)  # the brass wheel on the drum's -x end (its rope's flange there): its radius, its thickness
const PEGS := 10                     # ...the pegs out from it, to turn it by (a ship's wheel's): how many
const PEG := 0.36                    # ...their reach from the axle
const DOWEL := Vector3(0.07, 0.42, 1.85)  # the dowel across the front: radius, y, z (a step: its top under half a metre)
const SPRING_TOP := Vector3(1.075, 1.79, 0.23)   # each spring's top eye (on the boss) and its foot's (on the rail), +x side
const SPRING_FOOT := Vector3(1.135, 0.54, 0.62)
# a throw: the arm up to the crossbar in SWING s (faster and faster), its bounce off the pad, then the winch draws it back
const SWING := 0.12
const BOUNCE := 0.45
const REWIND := 2.6

# ---------------- shapes ----------------
## an outline (radius, height) turned round the axis 'ax' through c, n steps round. Its picture (u along the grain): mode 0,
## a dowel: along the axis on its sides, flat on its ends (to ke, the end grain, if given); 1, a disc cut from a board: flat
## across its faces (u along 'gu'), round its edge; 2, a carved bowl: flat across all of it, so the grain runs over it in
## arcs. A face's normals run smooth into its neighbour's unless they meet at a corner (more than 53 degrees)
static func turn(kit: RoomKit, c: Vector3, ax: Vector3, gu: Vector3, prof: PackedVector2Array, col: Color, n := 16, mode := 0, off := Vector2.ZERO, ke: RoomKit = null) -> void:
	var a := ax.normalized(); var b1 := (gu - a * gu.dot(a)).normalized(); var b2 := a.cross(b1)
	var m := prof.size()
	var sn: Array[Vector2] = []
	for j in m - 1:
		var d := prof[j + 1] - prof[j]
		sn.push_back(Vector2(d.y, -d.x).normalized() if d.length_squared() > 1e-12 else Vector2.RIGHT)
	for j in m - 1:
		var flat := mode == 2 or absf(sn[j].y) > 0.7
		var k := ke if (ke != null and mode == 0 and flat) else kit
		var n0 := sn[j]; var n1 := sn[j]
		if j > 0 and sn[j - 1].dot(sn[j]) > 0.6: n0 = (sn[j - 1] + sn[j]).normalized()
		if j < m - 2 and sn[j + 1].dot(sn[j]) > 0.6: n1 = (sn[j + 1] + sn[j]).normalized()
		var base := k.vs.size()
		for i in n + 1:
			var t := TAU * i / n; var dir := b1 * cos(t) + b2 * sin(t)
			for e in 2:
				var q: Vector2 = prof[j + e]; var nn: Vector2 = n0 if e == 0 else n1
				var p := c + dir * q.x + a * q.y; var r := p - c
				var uv: Vector2
				if mode == 2: uv = Vector2(r.dot(b1), q.y + 0.35 * r.dot(b2))
				elif flat: uv = Vector2(r.dot(b1), r.dot(b2))
				elif mode == 0: uv = Vector2(q.y, t * q.x)
				else: uv = Vector2(t * q.x, q.y)
				k._v(p, dir * nn.x + a * nn.y, col, uv + off)
		for i in n:
			var p00 := base + i * 2; var p10 := p00 + 2
			k._tri(p00, p10, p10 + 1); k._tri(p00, p10 + 1, p00 + 1)

## a board of convex outline 'poly' (in the plane of U and V: a point (u, v) is U * u + V * v), from w0 to w1 along
## W = U x V, its edges eased by e (cut at 45 degrees). Its grain along g (in the outline's plane): its faces across the grain
## (its sawn ends) go to the end grain (ke), the rest to the wood (ko)
static func slab(ko: RoomKit, ke: RoomKit, poly: PackedVector2Array, U: Vector3, V: Vector3, w0: float, w1: float, col: Color, g: Vector2, e := 0.03, off := Vector2.ZERO) -> void:
	var W := U.cross(V); var m := poly.size()
	var area := 0.0
	for i in m: area += poly[i].x * poly[(i + 1) % m].y - poly[(i + 1) % m].x * poly[i].y
	if area < 0.0: poly = poly.duplicate(); poly.reverse()
	var gn := g.normalized(); var gp := Vector2(-gn.y, gn.x)
	var nrm: Array[Vector2] = []   # each edge's outward normal (the outline anticlockwise: to the right of its way)
	for i in m: var d := (poly[(i + 1) % m] - poly[i]).normalized(); nrm.push_back(Vector2(d.y, -d.x))
	var inn := PackedVector2Array()   # the outline brought in by e (each corner where the two edges brought in meet)
	for i in m:
		var na := nrm[(i - 1 + m) % m]; var nb := nrm[i]
		inn.push_back(poly[i] - (na + nb) * (e / (1.0 + na.dot(nb))))
	for side: float in [1.0, -1.0]:   # its two faces
		var w: float = w1 if side > 0.0 else w0; var nn: Vector3 = W * side
		for i in range(1, m - 1):
			var qa := inn[0]; var qb := inn[i]; var qc := inn[i + 1]
			ko.tri(_sp(U, V, W, qa, w), _sp(U, V, W, qb, w), _sp(U, V, W, qc, w), nn, col, Vector2(qa.dot(gn), qa.dot(gp)) + off, Vector2(qb.dot(gn), qb.dot(gp)) + off, Vector2(qc.dot(gn), qc.dot(gp)) + off)
	for i in m:   # round its edge: each face, and the cut between it and the two faces
		var a := poly[i]; var b := poly[(i + 1) % m]; var ia := inn[i]; var ib := inn[(i + 1) % m]
		var d := (b - a).normalized(); var end := absf(d.dot(gn)) < 0.5; var kit := ke if end else ko
		var N := U * nrm[i].x + V * nrm[i].y
		var ua := a.dot(d) if end else a.dot(gn); var ub := b.dot(d) if end else b.dot(gn)
		var uia := ia.dot(d) if end else ia.dot(gn); var uib := ib.dot(d) if end else ib.dot(gn)
		kit.quad(_sp(U, V, W, a, w0 + e), _sp(U, V, W, b, w0 + e), _sp(U, V, W, b, w1 - e), _sp(U, V, W, a, w1 - e), N, col, Vector2(ua, w0 + e) + off, Vector2(ub, w0 + e) + off, Vector2(ub, w1 - e) + off, Vector2(ua, w1 - e) + off)
		if e <= 0.0: continue
		for side: float in [1.0, -1.0]:
			var wf: float = w1 if side > 0.0 else w0; var we: float = wf - e * side
			kit.quad(_sp(U, V, W, ia, wf), _sp(U, V, W, ib, wf), _sp(U, V, W, b, we), _sp(U, V, W, a, we), (N + W * side).normalized(), col, Vector2(uia, wf) + off, Vector2(uib, wf) + off, Vector2(ub, we) + off, Vector2(ua, we) + off)
static func _sp(U: Vector3, V: Vector3, W: Vector3, q: Vector2, w: float) -> Vector3: return U * q.x + V * q.y + W * w

## where the line p + t d crosses the line q + s e
static func _meet(p: Vector2, d: Vector2, q: Vector2, e: Vector2) -> Vector2:
	var den := d.x * e.y - d.y * e.x
	return p + d * (((q.x - p.x) * e.y - (q.y - p.y) * e.x) / den)
## a leg's outline in its side (z, y): from its foot, cut level on the rail's top, up to where it meets the other leg (cut
## along the line halving the angle between them, through the apex: the two meet edge to edge)
static func leg_poly(foot_z: float) -> PackedVector2Array:
	var F := Vector2(foot_z, RY.y); var d := (APEX - F).normalized(); var n := Vector2(-d.y, d.x) * LEG_W * 0.5
	var down := (Vector2(FEET[0], RY.y) - APEX).normalized() + (Vector2(FEET[1], RY.y) - APEX).normalized()
	var pts := PackedVector2Array()
	for side: float in [1.0, -1.0]:
		var p: Vector2 = F + n * side
		var foot := _meet(p, d, Vector2(0.0, RY.y), Vector2.RIGHT); var top := _meet(p, d, APEX, down)
		if side > 0.0: pts.push_back(foot); pts.push_back(top)
		else: pts.push_back(top); pts.push_back(foot)
	return pts
## the z a convex outline (z, y) spans between the heights y0 and y1
static func _zspan(poly: PackedVector2Array, y0: float, y1: float) -> Vector2:
	var lo := INF; var hi := -INF; var m := poly.size()
	for i in m:
		var a := poly[i]; var b := poly[(i + 1) % m]
		if a.y >= y0 and a.y <= y1: lo = minf(lo, a.x); hi = maxf(hi, a.x)
		for y: float in [y0, y1]:
			if (a.y - y) * (b.y - y) < 0.0: var z := lerpf(a.x, b.x, (y - a.y) / (b.y - a.y)); lo = minf(lo, z); hi = maxf(hi, z)
	return Vector2(lo, hi)

# the outlines turned (radius, height)
const WHEEL := [Vector2(0.0, 0.0), Vector2(0.33, 0.0), Vector2(0.352, 0.008), Vector2(0.36, 0.03), Vector2(0.36, 0.21), Vector2(0.354, 0.229), Vector2(0.338, 0.24),
	Vector2(0.305, 0.24), Vector2(0.29, 0.226), Vector2(0.28, 0.21), Vector2(0.116, 0.21), Vector2(0.11, 0.225), Vector2(0.104, 0.248), Vector2(0.09, 0.256), Vector2(0.0, 0.256)]
const HUB_CAP := [Vector2(0.1, 0.248), Vector2(0.1, 0.258), Vector2(0.092, 0.266), Vector2(0.06, 0.268), Vector2(0.05, 0.27), Vector2(0.05, 0.285), Vector2(0.04, 0.298), Vector2(0.022, 0.305), Vector2(0.0, 0.307)]
const BOSS := [Vector2(BOSS_R, 0.0), Vector2(BOSS_R, 0.03), Vector2(0.192, 0.045), Vector2(0.176, 0.052), Vector2(0.0, 0.052)]
const CAP := [Vector2(0.065, 0.05), Vector2(0.065, 0.06), Vector2(0.05, 0.074), Vector2(0.026, 0.079), Vector2(0.0, 0.08)]
const DOME := [Vector2(0.06, 0.0), Vector2(0.06, 0.012), Vector2(0.046, 0.024), Vector2(0.024, 0.029), Vector2(0.0, 0.03)]
static func _pv(a: Array) -> PackedVector2Array: return PackedVector2Array(a)
static func bowl_prof() -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 11: var f := float(i) / 10.0 * PI / 2.0; p.push_back(Vector2(BOWL_R.x * sin(f), -BOWL_R.y * cos(f)))
	var lip := (BOWL_R.x - BOWL_IN.x) * 0.5; var lc := BOWL_IN.x + lip
	for i in range(1, 6): var f := PI * i / 6.0; p.push_back(Vector2(lc + lip * cos(f), lip * sin(f) * 0.9))
	for i in 11: var f := (1.0 - float(i) / 10.0) * PI / 2.0; p.push_back(Vector2(BOWL_IN.x * sin(f), -BOWL_IN.y * cos(f)))
	return p

# ---------------- what stands still: into the room's meshes ----------------
static func _k(A: RoomArt, B: Transform3D, m: String, t := Transform3D.IDENTITY, det := false) -> RoomKit:
	A.xf = B * t; return A.k(m, det)
## the catapult standing at B (its frame: B's origin its middle on the floor, B's z the way it throws), into A's kits
static func frame(A: RoomArt, B: Transform3D) -> void:
	if not A.live(): return
	_rails(A, B); _wheels(A, B); _aframes(A, B); _axles(A, B); _winch_stand(A, B); _bolts(A, B)
	A.xf = Transform3D.IDENTITY

static func _rails(A: RoomArt, B: Transform3D) -> void:
	var e := 0.03
	for s: float in [-1.0, 1.0]:
		var x0: float = minf(s * RX.x, s * RX.y); var x1: float = maxf(s * RX.x, s * RX.y)
		_k(A, B, "oak").box(Vector3(x0, RY.x, -RZ), Vector3(x1, RY.y, RZ), OAK, 2, e, Vector2(0.37 * s + 0.2, 0.13), 16 | 32)
		var ke := _k(A, B, "endgrain")
		for zf: float in [-1.0, 1.0]:   # its sawn ends
			var z: float = zf * RZ; var o := Vector2(0.21 * s + 0.1 * zf, 0.33 + 0.17 * zf)
			ke.quad(Vector3(x0 + e, RY.x + e, z), Vector3(x1 - e, RY.x + e, z), Vector3(x1 - e, RY.y - e, z), Vector3(x0 + e, RY.y - e, z), Vector3(0, 0, zf), OAK,
				o + Vector2(x0 + e, RY.x + e), o + Vector2(x1 - e, RY.x + e), o + Vector2(x1 - e, RY.y - e), o + Vector2(x0 + e, RY.y - e))

static func _wheels(A: RoomArt, B: Transform3D) -> void:
	for s: float in [-1.0, 1.0]:
		for zf: float in [-1.0, 1.0]:
			var c := Vector3(s * WX.x, WR, zf * WZ); var ax := Vector3(s, 0, 0); var o := Vector2(0.3 * s + 0.5 * zf, 0.2 * zf)
			turn(_k(A, B, "oak"), c, ax, Vector3.BACK, _pv(WHEEL), OAK, 28, 1, o)
			for k in 12:   # its spokes, carved standing in the hollow of its face: wedges, broader at the rim
				var a := TAU * k / 12.0 + 0.13 * zf; var rd := Vector3(0, cos(a), sin(a)); var td := ax.cross(rd); var ko := _k(A, B, "oak", Transform3D(Basis.IDENTITY, c))
				slab(ko, ko, PackedVector2Array([Vector2(0.1, -0.013), Vector2(0.29, -0.028), Vector2(0.29, 0.028), Vector2(0.1, 0.013)]), rd, td, 0.2, 0.238, OAK, Vector2.RIGHT, 0.007, o)
			# a brass washer between it and the rail, a brass cap on its hub
			turn(_k(A, B, "brass", Transform3D.IDENTITY, true), Vector3(s * RX.y, WR, zf * WZ), ax, Vector3.BACK, _pv([Vector2(0.1, 0.0), Vector2(0.1, WX.x - RX.y), Vector2(0.0, WX.x - RX.y)]), BRASS, 14, 1)
			turn(_k(A, B, "brass", Transform3D.IDENTITY, true), c, ax, Vector3.BACK, _pv(HUB_CAP), BRASS, 14, 1)

static func _aframes(A: RoomArt, B: Transform3D) -> void:
	for s: float in [-1.0, 1.0]:
		# (W = z x y = -x: the +x side's legs from w -0.99 to -0.73)
		var w0: float = -LX.y if s > 0.0 else LX.x; var w1: float = -LX.x if s > 0.0 else LX.y
		for i in 2:
			var g: Vector2 = APEX - Vector2(FEET[i], RY.y)
			slab(_k(A, B, "oak"), _k(A, B, "endgrain"), leg_poly(FEET[i]), Vector3.BACK, Vector3.UP, w0, w1, OAK, g, 0.028, Vector2(0.9 * i + 0.4 * s, 0.3 * i))
		# the round boss over the legs' joint, outside, and its brass cap (the crossbar's bolt)
		var c := Vector3(s * LX.y, APEX.y, APEX.x)
		turn(_k(A, B, "oak"), c, Vector3(s, 0, 0), Vector3.BACK, _pv(BOSS), OAK_DK, 26, 1, Vector2(0.2 * s, 0.6))
		turn(_k(A, B, "brass", Transform3D.IDENTITY, true), c, Vector3(s, 0, 0), Vector3.BACK, _pv(CAP), BRASS, 14, 1)
		# the crossbar's flange, inside, against the legs
		turn(_k(A, B, "oak"), Vector3(s * LX.x, APEX.y, APEX.x), Vector3(-s, 0, 0), Vector3.BACK, _pv([Vector2(0.19, 0.0), Vector2(0.19, 0.068), Vector2(0.178, 0.088), Vector2(0.1, 0.09)]), OAK_DK, 24, 1, Vector2(0.5 * s, 0.1))
	# the crossbar: a darker wood, a lighter collar at each end by the legs (the arm strikes its middle)
	var x0 := LX.x - 0.09
	turn(_k(A, B, "oak"), Vector3(-x0, APEX.y, APEX.x), Vector3.RIGHT, Vector3.UP, _pv([Vector2(PAD_R, 0.0), Vector2(PAD_R, 2.0 * x0)]), BAR, 20, 0, Vector2(0.7, 0.0))
	for s: float in [-1.0, 1.0]:
		turn(_k(A, B, "oak"), Vector3(s * (x0 - 0.04), APEX.y, APEX.x), Vector3.RIGHT, Vector3.UP, _pv([Vector2(PAD_R, -0.04), Vector2(0.128, -0.036), Vector2(0.134, -0.02), Vector2(0.134, 0.02), Vector2(0.128, 0.036), Vector2(PAD_R, 0.04)]), COLLAR, 20, 0)

static func _axles(A: RoomArt, B: Transform3D) -> void:
	# the arm's axle in its two bearing blocks on the rails' tops, a brass cap on each end
	turn(_k(A, B, "oak"), Vector3(-LX.y, PIVOT.y, PIVOT.z), Vector3.RIGHT, Vector3.UP, _pv([Vector2(0.0, 0.0), Vector2(AXLE_R, 0.0), Vector2(AXLE_R, 2.0 * LX.y), Vector2(0.0, 2.0 * LX.y)]), OAK, 14, 0, Vector2(0.4, 0.0), _k(A, B, "endgrain"))
	for s: float in [-1.0, 1.0]:
		var x0: float = minf(s * RX.x, s * LX.y); var x1: float = maxf(s * RX.x, s * LX.y)
		_k(A, B, "oak").box(Vector3(x0, RY.y, PIVOT.z - 0.19), Vector3(x1, 0.98, PIVOT.z + 0.09), OAK_DK, 2, 0.025, Vector2(0.6 * s, 0.3))
		turn(_k(A, B, "brass", Transform3D.IDENTITY, true), Vector3(s * LX.y, PIVOT.y, PIVOT.z), Vector3(s, 0, 0), Vector3.BACK, _pv(DOME), BRASS, 14, 1)
	# the dowel across the front, between the rails
	turn(_k(A, B, "oak"), Vector3(-RX.x, DOWEL.y, DOWEL.z), Vector3.RIGHT, Vector3.UP, _pv([Vector2(0.0, 0.0), Vector2(DOWEL.x, 0.0), Vector2(DOWEL.x, 2.0 * RX.x), Vector2(0.0, 2.0 * RX.x)]), OAK, 16, 0, Vector2(1.3, 0.2))

static func _winch_stand(A: RoomArt, B: Transform3D) -> void:
	# the drum's shaft goes into the rails: a brass washer round it on each rail's inner face
	for s: float in [-1.0, 1.0]: turn(_k(A, B, "brass", Transform3D.IDENTITY, true), Vector3(s * RX.x, DRUM.y, DRUM.z), Vector3(-s, 0, 0), Vector3.BACK, _pv([Vector2(0.045, 0.0), Vector2(0.075, 0.0), Vector2(0.075, 0.008), Vector2(0.066, 0.016), Vector2(0.045, 0.016)]), BRASS, 14, 1)

## a brass bolt's domed head on a face (d: the way the face looks)
static func _bolt(A: RoomArt, B: Transform3D, p: Vector3, d: Vector3, r := 0.045) -> void:
	_k(A, B, "brass", RoomArt.toward(d, p), true).lathe(Vector3.ZERO, PackedVector2Array([Vector2(r, 0.0), Vector2(r, 0.01), Vector2(r * 0.8, 0.024), Vector2(r * 0.45, 0.032), Vector2(0.0, 0.034)]), BRASS, 10)
## a steel eye bolt (a spring hangs from it): its head on the face at p (looking along x, side s), its ring standing out
static func _eye_bolt(A: RoomArt, B: Transform3D, p: Vector3, s: float) -> void:
	_k(A, B, "steel", RoomArt.toward(Vector3(s, 0, 0), p), true).lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.032, 0.0), Vector2(0.032, 0.01), Vector2(0.022, 0.016), Vector2(0.0, 0.017)]), STEEL, 10)
	var ring := PackedVector3Array(); var c := p + Vector3(s * 0.035, 0, 0)
	for i in 13: var t := TAU * i / 12.0; ring.push_back(c + Vector3(cos(t) * 0.025 * s, sin(t) * 0.025, 0.0))
	_k(A, B, "steel", Transform3D.IDENTITY, true).tube(ring, 0.007, STEEL, 5, false, Vector3.BACK)
static func _bolts(A: RoomArt, B: Transform3D) -> void:
	for s: float in [-1.0, 1.0]:
		var o := Vector3(s, 0, 0)
		for p: Vector3 in [Vector3(s * RX.y, DOWEL.y, DOWEL.z), Vector3(s * RX.y, 0.5, -1.85), Vector3(s * RX.y, 0.5, -0.54)]: _bolt(A, B, p, o)
		for f: float in FEET:   # a bolt through each leg's foot into the rail, on the leg's middle
			var y := RY.y + 0.17; _bolt(A, B, Vector3(s * LX.y, y, f + (APEX.x - f) * (y - RY.y) / (APEX.y - RY.y)), o, 0.04)
		_eye_bolt(A, B, Vector3(s * (LX.y + 0.052), SPRING_TOP.y, SPRING_TOP.z), s)
		_eye_bolt(A, B, Vector3(s * RX.y, SPRING_FOOT.y, SPRING_FOOT.z), s)

# ---------------- what moves: a mesh each, made once ----------------
static var _parts := {}
## one of the moving parts' meshes (each surface a material): "arm" (its frame at the axle), "drum" (at the winch's axle:
## the drum, its coil of rope, the brass wheel of pegs), "rope" (a metre of it up y), "springs" (both, at their tops' height
## on the middle)
static func part(name: String) -> ArrayMesh:
	if _parts.has(name): return _parts[name]
	var A := RoomArt.new(); A.keep = true; A.region = "cat"
	match name:
		"arm": _arm(A)
		"drum": _drum(A)
		"rope": A.k("rope").tube(PackedVector3Array([Vector3.ZERO, Vector3.UP]), ROPE_R, ROPE, 6, false, Vector3.RIGHT)
		"springs": _springs(A)
	A.xf = Transform3D.IDENTITY
	var m := ArrayMesh.new()
	for key: String in A.kits:
		var kit: RoomKit = A.kits[key]
		if kit.is_empty(): continue
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = kit.vs; arr[Mesh.ARRAY_NORMAL] = kit.ns; arr[Mesh.ARRAY_COLOR] = kit.cs; arr[Mesh.ARRAY_TEX_UV] = kit.uv; arr[Mesh.ARRAY_INDEX] = kit.idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(m.get_surface_count() - 1, RoomArt.mat(key.substr(key.find("|") + 1)))
	_parts[name] = m; return m

## the arm, in its own frame: the beam (its underside rising toward its end, which goes into the bowl's wall), its hub on the
## axle with a brass bush each side, the rope's brass eye under it, the bowl carved at its end
static func _arm(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var ko := A.k("oak"); var ke := A.k("endgrain"); var kb := A.k("brass")
	slab(ko, ke, PackedVector2Array([Vector2(0.2, -ARM_H), Vector2(0.2, ARM_H), Vector2(ARM_END, ARM_H), Vector2(ARM_END, 0.02), Vector2(ARM_END + 0.35, -ARM_H)]), Vector3.BACK, Vector3.UP, -ARM_W, ARM_W, OAK, Vector2.RIGHT, 0.02, Vector2(0.3, 0.1))
	slab(ko, ke, PackedVector2Array([Vector2(-0.2, -0.125), Vector2(0.24, -0.125), Vector2(0.24, 0.125), Vector2(-0.2, 0.125)]), Vector3.BACK, Vector3.UP, -0.13, 0.13, OAK_DK, Vector2.RIGHT, 0.03, Vector2(1.1, 0.4))
	for s: float in [-1.0, 1.0]:
		turn(A.k("brass"), Vector3(s * 0.13, 0, 0), Vector3(s, 0, 0), Vector3.BACK, _pv([Vector2(0.05, 0.0), Vector2(0.078, 0.0), Vector2(0.078, 0.01), Vector2(0.066, 0.02), Vector2(0.05, 0.02)]), BRASS, 14, 1)
		A.xf = RoomArt.toward(Vector3(s, 0, 0), Vector3(s * 0.13, 0.0, -0.135))
		A.k("brass").lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.035, 0.0), Vector2(0.035, 0.01), Vector2(0.028, 0.02), Vector2(0.015, 0.026), Vector2(0.0, 0.027)]), BRASS, 10)
		A.xf = Transform3D.IDENTITY
	# the rope's eye: a brass plate on the arm's underside and a ring from it
	kb = A.k("brass")
	kb.box(Vector3(-0.05, -ARM_H - 0.012, HOOK.z - 0.06), Vector3(0.05, -ARM_H, HOOK.z + 0.06), BRASS, 0, 0.004)
	var ring := PackedVector3Array()
	for i in 13: var t := TAU * i / 12.0; ring.push_back(Vector3(0.0, -ARM_H - EYE + cos(t) * EYE, HOOK.z + sin(t) * EYE))
	kb.tube(ring, 0.009, BRASS, 6, false, Vector3.RIGHT)
	# the bowl, carved with the arm from one piece: its grain along the arm, in arcs over its round
	turn(ko, BOWL, Vector3(0.0, cos(BOWL_TILT), -sin(BOWL_TILT)), Vector3.FORWARD, bowl_prof(), OAK, 30, 2, Vector2(0.5, 0.2))

## the winch's turning parts, round its axle (x): the shaft through both blocks, the drum with a flange at its +x end, the
## rope coiled on it (a full layer and half a second, its end at the middle where it leaves for the arm), and at its -x end
## the brass wheel it is turned by, its pegs standing out all round (a ship's wheel's), the rope's flange on that side
static func _drum(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var ko := A.k("oak"); var kb := A.k("brass"); var kr := A.k("rope")
	turn(ko, Vector3(-RX.x - 0.02, 0, 0), Vector3.RIGHT, Vector3.UP, _pv([Vector2(0.045, 0.0), Vector2(0.045, 2.0 * RX.x + 0.04)]), OAK_DK, 12, 0)
	turn(ko, Vector3(-0.6, 0, 0), Vector3.RIGHT, Vector3.UP, _pv([Vector2(DRUM_R, 0.0), Vector2(DRUM_R, 1.2)]), OAK, 20, 0, Vector2(0.2, 0.0))
	turn(ko, Vector3(0.6, 0, 0), Vector3.RIGHT, Vector3.BACK, _pv([Vector2(DRUM_R, 0.0), Vector2(0.25, 0.0), Vector2(0.255, 0.012), Vector2(0.25, 0.04), Vector2(0.05, 0.04)]), OAK_DK, 26, 1, Vector2(0.4, 0.3))
	for layer in 2:
		var r := DRUM_R + ROPE_R * (1 + 2 * layer); var x0 := -0.57 if layer == 0 else 0.57; var x1 := 0.57 if layer == 0 else 0.0
		var turns := absf(x1 - x0) / (2.0 * ROPE_R); var steps := int(turns * 14.0)
		var path := PackedVector3Array()
		for i in steps + 1:
			var f := float(i) / steps; var a := f * turns * TAU + layer * 0.9
			path.push_back(Vector3(lerpf(x0, x1, f), r * cos(a), r * sin(a)))
		kr.tube(path, ROPE_R, ROPE, 6, false, Vector3.RIGHT)
	# the brass wheel: a thick ring with a bead round each face, its pegs turned with a knob at the end
	var w := RING.x; var h := RING.y
	turn(kb, Vector3(-0.6, 0, 0), Vector3.LEFT, Vector3.BACK, _pv([Vector2(DRUM_R, 0.0), Vector2(w - 0.012, 0.0), Vector2(w, 0.008), Vector2(w, h - 0.008), Vector2(w - 0.012, h), Vector2(0.075, h), Vector2(0.075, h + 0.02), Vector2(0.05, h + 0.03), Vector2(0.045, h + 0.03)]), BRASS, 30, 1)
	for k in PEGS:
		var a := TAU * k / PEGS; var d := Vector3(0.0, cos(a), sin(a))
		turn(A.k("brass"), Vector3(-0.6 - h * 0.5, 0, 0) + d * (w - 0.01), d, Vector3.RIGHT, _pv([Vector2(0.0, 0.0), Vector2(0.017, 0.0), Vector2(0.017, PEG - w - 0.075), Vector2(0.024, PEG - w - 0.05), Vector2(0.026, PEG - w - 0.03),
			Vector2(0.02, PEG - w - 0.005), Vector2(0.0, PEG - w + 0.01)]), BRASS, 8, 0)

## both steel springs, at their tops' height on the middle: each a close coil (22 turns) from a hook on its top eye bolt
## (the A-frame's boss) two thirds of the way down, then its long hook on down to its foot's (the rail)
static func _springs(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var O := Vector3(0.0, SPRING_TOP.y, SPRING_TOP.z); var km := A.k("steel")
	for s: float in [-1.0, 1.0]:
		var T := Vector3(s * SPRING_TOP.x, SPRING_TOP.y - 0.025, SPRING_TOP.z) - O; var F := Vector3(s * SPRING_FOOT.x, SPRING_FOOT.y + 0.025, SPRING_FOOT.z) - O
		var a := (F - T).normalized(); var L := (F - T).length(); var R := 0.075
		var e1 := a.cross(Vector3.RIGHT).normalized(); var e2 := a.cross(e1)
		var path := PackedVector3Array([T, T + a * 0.04 + e1 * 0.03, T + a * 0.09 + e1 * R])   # its top hook, round into the coil
		var turns := 22; var steps := turns * 10; var c0 := 0.09; var c1 := L * 0.66
		for i in range(1, steps):
			var f := float(i) / steps; var ph := f * turns * TAU
			path.push_back(T + a * lerpf(c0, c1, f) + (e1 * cos(ph) + e2 * sin(ph)) * R)
		path.push_back(T + a * c1 + e1 * R); path.push_back(T + a * (c1 + 0.06))   # out of the coil into its long hook, down to the rail's
		path.push_back(F - a * 0.05); path.push_back(F - a * 0.02 + e1 * 0.02); path.push_back(F)
		km.tube(path, 0.0135, STEEL, 5, false, a)

# ---------------- moving them ----------------
## where the rope leaves its coil (over the drum's top, toward the hook) and where it is tied (the eye's foot), the arm at th:
## [leaves, tied], in the catapult's frame
static func rope_ends(th: float) -> Array:
	var tied := PIVOT + Basis(Vector3.RIGHT, th) * Vector3(0.0, -ARM_H - 2.0 * EYE + 0.008, HOOK.z)
	var D := Vector2(DRUM.z, DRUM.y); var v := Vector2(tied.z, tied.y) - D; var L := v.length()
	var ang := atan2(v.y, v.x) + acos(clampf(COIL_R / L, -1.0, 1.0))
	var T := D + Vector2(cos(ang), sin(ang)) * COIL_R
	return [Vector3(0.0, T.y, T.x), tied]
static func rope_len(th: float) -> float: var e := rope_ends(th); return (e[1] as Vector3).distance_to(e[0])

## a catapult's moving parts under G, standing at B, at rest (the arm held down by its rope); its state, for fire and animate
static func rig(G: Node3D, B: Transform3D) -> Dictionary:
	var root := Node3D.new(); root.name = "Catapult"; root.transform = B; G.add_child(root)
	var c := {"root": root, "B": B, "inv": B.affine_inverse(), "th": LOAD, "th0": LOAD, "t": -1.0, "knock": false, "throws": 0, "tooth": 0, "tw": 0.0, "rest": rope_len(LOAD)}
	for n: String in ["arm", "drum", "rope", "springs"]:
		var mi := MeshInstance3D.new(); mi.name = n.capitalize(); mi.mesh = part(n); root.add_child(mi); c[n] = mi
	var rm := RoomArt.mat("rope").duplicate() as StandardMaterial3D; (c.rope as MeshInstance3D).material_override = rm; c["rope_mat"] = rm
	pose(c)
	return c

## thrown: the arm swings up from where it is to the crossbar, its rope paying out, the drum spinning free.
## (Its sounds through Snd.toy: nothing drawn from the game's random numbers, so the fights go as they did; each throw a
## little higher or lower than the one before)
static func fire(c: Dictionary) -> void:
	c.t = 0.0; c.th0 = c.th; c.knock = false; c.throws = int(c.throws) + 1

## each frame: a throw's swing, its knock on the pad and bounce (the springs twanging), then the winch drawing the arm back
## down (a click each peg of its wheel: the ratchet in its bearing), back at rest in about 3 s
static func animate(c: Dictionary, dt: float) -> void:
	if c.t < 0.0: return
	c.t += dt
	var t: float = c.t; var th0: float = c.th0
	var t1 := maxf(0.04, SWING * (STOP - th0) / (STOP - LOAD))
	c.tw = 0.0
	if t < t1:
		c.th = th0 + (STOP - th0) * (t / t1) * (t / t1)
	elif t < t1 + BOUNCE:
		var u := t - t1
		if not c.knock:
			c.knock = true; Snd.toy("toy_cat_knock", 1.0, (c.B as Transform3D) * Vector3(0.0, APEX.y, APEX.x), 1.0 + 0.035 * sin(float(c.throws) * 2.4))
		c.th = STOP - 0.07 * exp(-7.0 * u) * absf(sin(TAU * 4.0 * u))
		c.tw = exp(-5.0 * u) * sin(TAU * 11.0 * u)
	elif t < t1 + BOUNCE + REWIND:
		var u := (t - t1 - BOUNCE) / REWIND
		c.th = lerpf(STOP, LOAD, u * u * (3.0 - 2.0 * u))
	else:
		c.th = LOAD; c.t = -1.0
	pose(c)
	var tooth := floori(drum_angle(c) / (TAU / PEGS))
	if tooth != c.tooth:
		if t >= t1 + BOUNCE and c.t >= 0.0: Snd.toy("toy_xtick", 0.45, (c.B as Transform3D) * DRUM, 0.97 + 0.06 * fposmod(tooth * 0.618, 1.0))   # (winding back: a click a tooth)
		c.tooth = tooth
static func drum_angle(c: Dictionary) -> float: return (rope_len(c.th) - float(c.rest)) / COIL_R

## the moving parts where the state puts them: the arm at its angle, the rope from its coil to its eye, the drum turned as
## far as the rope has paid out, the springs stretched a little as they twang
static func pose(c: Dictionary) -> void:
	var th: float = c.th
	(c.arm as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, th), PIVOT)
	var e := rope_ends(th); var T: Vector3 = e[0]; var d: Vector3 = (e[1] as Vector3) - T; var L := d.length(); var y := d / L
	(c.rope as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, d, Vector3.RIGHT.cross(y)), T)
	(c.rope_mat as StandardMaterial3D).uv1_scale = Vector3(1.0 / 0.201, L / 0.2, 1.0)
	(c.drum as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, (L - float(c.rest)) / COIL_R), DRUM)
	var a := Vector3(0.0, SPRING_FOOT.y - SPRING_TOP.y, SPRING_FOOT.z - SPRING_TOP.z).normalized(); var k := 0.035 * float(c.tw)
	(c.springs as Node3D).transform = Transform3D(Basis(Vector3.RIGHT + a * k * a.x, Vector3.UP + a * k * a.y, Vector3.BACK + a * k * a.z), Vector3(0.0, SPRING_TOP.y, SPRING_TOP.z))

# ---------------- what stands in your way ----------------
static func _ab(s: float, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> AABB:
	var a := minf(s * x0, s * x1); var b := maxf(s * x0, s * x1)
	return AABB(Vector3(a, y0, z0), Vector3(b - a, y1 - y0, z1 - z0))
## the boxes it stands in your way with, in its frame, each as near as can be to what it is drawn as (ToyRoom turns each
## with it, and the level box round a turned one is bigger: so the long pieces are cut short and the round ones overlap):
## the rails from their feet up (under them, between the wheels, is too low to crawl through), the wheels, the winch's drum
## with its coil of rope at the back, the dowel across the front (its top under half a metre: you step in over it). What
## stands on the rails stands in nobody's way, as the frame over the board did before (1.67.0): the A-frames, the axle's
## blocks, the arm and its bowl, the crossbar, the springs, the rope and the pegs of the winch's wheel (you are thrown up
## through them)
static func boxes() -> Array:
	var out := []
	for s: float in [-1.0, 1.0]:
		for i in 5: var z0 := -RZ + i * 0.8; out.push_back(_ab(s, RX.x, RX.y, RY.x, RY.y, z0, z0 + 0.8))
		for zf: float in [-1.0, 1.0]: out.push_back(_ab(s, RX.y, WX.y, 0.0, 2.0 * WR, zf * WZ - WR, zf * WZ + WR))
	# the drum between its brass wheel and its flange, as high as its coil of rope (a little less deep: turned with it, its
	# level box stays inside the coil), and the dowel's middle (on either side of it, by the rails, too narrow a gap for anyone;
	# its front face a little in from the dowel's, for the same reason)
	var cr := COIL_R + ROPE_R
	out.push_back(AABB(Vector3(-0.6, DRUM.y - cr, DRUM.z - 0.17), Vector3(1.2, 2.0 * cr, 0.34)))
	out.push_back(AABB(Vector3(-0.4, DOWEL.y - DOWEL.x, DOWEL.z - DOWEL.x), Vector3(0.8, 2.0 * DOWEL.x - 0.01, DOWEL.x + 0.03)))
	return out
