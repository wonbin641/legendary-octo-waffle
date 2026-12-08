class_name BrickArt
extends RefCounted
## Stage 5's brick figure (1.64.0), drawn after the owner's photograph and films: the classic block figure. Its head a yellow
## round with rounded edges and a stud on top, its face printed on its front (two upright oval eyes and a smile); a yellow
## neck; a red body broader at its foot than at its shoulders, its shoulders rounded; red arms that hang along it and bend
## forward at the elbow, each with a yellow wrist and a yellow C of a hand, open at its end; a blue hip band with the round
## post between the legs, and two square blue legs hinged under it, each foot stepping out in front of its shin. Glossy
## plastic all over. In its right hand a little black toy pistol (the room's own: no maker's). Each shape is ArtKit's, made
## once and kept (RaceArt.built) at three levels of detail, all in RaceArt's art material (ToyBot.mat: the colours are the
## meshes'). In a team match its body and arms are its side's colour, its hips and legs its side's trim. What it does is
## ToyFoes's; how it cracks and bursts, ToyBreak's (what it bursts into is made here: its body's shards, the stump left on
## its hips).

# ---------------- its measures (metres; on the floor at 0, it faces +z, its left hand at +x) ----------------
const HIP_Y := 0.635                        # the hip band's foot
const WAIST := 0.7                          # ...its top: the body's foot
const NECK := 1.275                         # the body's top: the head's pivot
const LEG := Vector3(0.1775, 0.555, 0.0)    # a leg's hinge (x: either side): it swings on it
const LEG_W := 0.3                          # a leg's width
const LEG_D := 0.165                        # half its depth: its top is a half round of this about the hinge
const TOE := 0.215                          # its foot's front (it steps out in front of the shin's, at LEG_D)
const FOOT_H := 0.145                       # its foot's top
const BODY_W0 := 0.33; const BODY_W1 := 0.255   # half the body's width at its foot and at its top
const BODY_D := 0.17                        # half its depth
const SHO := Vector3(0.315, 1.175, 0.0)     # a shoulder's pivot (x: either side)
const HEAD_R := 0.2125                      # the head's radius
const HEAD_Y0 := 0.068; const HEAD_Y1 := 0.45   # its round's foot and top over its pivot (the neck under it)
const STUD_R := 0.1; const STUD_H := 0.075
const TOP := 1.8                            # the stud's top over the floor (NECK + HEAD_Y1 + STUD_H)
const CUFF := Vector3(0.095, -0.385, 0.1)   # the left arm's end (its wrist) from its shoulder's pivot
const FORE := Vector3(0.07, -0.7, 0.71)     # the way its forearm points there, at rest (down and forward)
const RING := 0.185                         # the hand's C: its middle along the forearm from the wrist
const RING_R := 0.12; const RING_IN := 0.054; const RING_T := 0.095   # its outer and inner radius, its thickness
const GAP := 0.56                           # half its opening (radians), at its end
const MUZZLE := Vector3(0.0, 0.125, 0.3)    # the pistol's muzzle in its own frame (its grip's middle at its origin, up its grip)
const STEP := 0.5                           # how far its legs swing walking at full speed (radians)
const HAND_ROLL := 0.18                     # its hands turned in a little, at rest
const EYE := Vector2(0.0575, 0.2766)        # an eye's middle on the head: along its round from the front, and up from its pivot
const EYE_A := Vector2(0.019, 0.0255)       # its half width and half height
const SMILE := [Vector2(-0.062, 0.203), Vector2(0.0, 0.175), Vector2(0.062, 0.203)]   # the smile's ends and its middle
const SMILE_W := 0.0115
const CUT := 0.86                           # where its body breaks: the stump left on its hips reaches about this high
const SHELL := 0.024                        # its body's plastic, as thick as it is (its shards')
const BLAST := Vector3(0.0, 1.03, 0.17)     # where the shot that breaks it is taken to go in (the char round it)
const AIM_RAISE := 0.7783                   # its arm raised this far (radians) and its forearm is level: atan(0.7 / 0.71)

# ---------------- its colours (the photograph's) ----------------
const YELLOW := "f5bc0a"
const RED := "cf1d18"
const BLUE := "0261bd"
const TINT := "cf1d18_0261bd"   # (body_legs: the photograph's; a team match's are its side's)
const PRINT := "17130f"
const GUNC := "2a2d32"
const GUNL := "8e97a2"
const CHAR := "100c0a"
const CRACK := "231513"

static func _plastic(k: ArtKit, c) -> void: k.paint(c, 0.0, 0.24)

# ---------------- outlines ----------------
## a polygon (its corners in order round it) with each corner rounded by its radius (0: left sharp), each arc in n pieces
static func _rounded(pts: Array, radii: Array, n := 4) -> PackedVector2Array:
	var out := PackedVector2Array(); var m := pts.size()
	for i in m:
		var p: Vector2 = pts[i]; var r := float(radii[i])
		var a: Vector2 = pts[(i - 1 + m) % m]; var b: Vector2 = pts[(i + 1) % m]
		var u := (a - p).normalized(); var v := (b - p).normalized(); var th := absf(u.angle_to(v)) * 0.5
		if r <= 0.0 or th < 0.01 or th > PI * 0.5 - 0.01: out.push_back(p); continue
		var c := p + (u + v).normalized() * (r / sin(th)); var t := r / tan(th)
		var a0 := (p + u * t - c).angle(); var da := wrapf((p + v * t - c).angle() - a0, -PI, PI)
		for k in n + 1: var ang := a0 + da * float(k) / n; out.push_back(c + Vector2(cos(ang), sin(ang)) * r)
	return out

## the body's outline, seen from in front
static func _body_outline(n: int) -> PackedVector2Array:
	return _rounded([Vector2(-BODY_W0, WAIST), Vector2(BODY_W0, WAIST), Vector2(BODY_W1, NECK), Vector2(-BODY_W1, NECK)], [0.012, 0.012, 0.075, 0.075], n)
## its half width at a height
static func body_hw(y: float) -> float: return BODY_W0 + (BODY_W1 - BODY_W0) * (y - WAIST) / (NECK - WAIST)

# ---------------- its pieces ----------------
## the head, its neck under it and the stud on it, and its face: turned about its pivot (the neck's foot)
static func _head(k: ArtKit, lod: int) -> void:
	_plastic(k, YELLOW)
	var P := []; var R := HEAD_R; var rb := 0.05; var rt := 0.07; var y0 := HEAD_Y0; var y1 := HEAD_Y1   # (an Array: the lambda adds to it)
	var sharp := func(p: Vector2) -> void: P.push_back(p); P.push_back(p)   # (a crisp edge: the point twice)
	P.push_back(Vector2(0.0, 0.0)); sharp.call(Vector2(0.128, 0.0))   # the neck: its foot, a groove round it, a collar under the head
	sharp.call(Vector2(0.128, 0.03)); P.push_back(Vector2(0.122, 0.033)); P.push_back(Vector2(0.122, 0.036)); sharp.call(Vector2(0.134, 0.039))
	sharp.call(Vector2(0.134, y0))
	var nb := maxi(3, k.sides(7)); var nt := maxi(3, k.sides(9))
	for i in nb + 1: var a := -PI * 0.5 + PI * 0.5 * i / nb; P.push_back(Vector2(R - rb + cos(a) * rb, y0 + rb + sin(a) * rb))   # its rounded foot
	for i in nt + 1: var a := PI * 0.5 * i / nt; P.push_back(Vector2(R - rt + cos(a) * rt, y1 - rt + sin(a) * rt))   # ...and top
	var f := 0.008; var bv := 0.011
	for i in 4: var a := -PI * 0.5 - PI * 0.5 * i / 3.0; P.push_back(Vector2(STUD_R + f + cos(a) * f, y1 + f + sin(a) * f))   # into the stud
	for i in 4: var a := PI * 0.5 * i / 3.0; P.push_back(Vector2(STUD_R - bv + cos(a) * bv, y1 + STUD_H - bv + sin(a) * bv))
	P.push_back(Vector2(0.0, y1 + STUD_H))
	k.lathe(PackedVector2Array(P), maxi(16, k.sides(44)))
	_face(k, [0.0015, 0.002, 0.004][lod])

## its face, printed on: two upright oval eyes and a smile, its ends round and a little thinner
static func _face(k: ArtKit, lift: float) -> void:
	k.paint(PRINT, 0.0, 0.42)
	var n := k.sides(24)
	for s: float in [-1.0, 1.0]:
		var e := PackedVector2Array()
		for i in n: var a := TAU * i / n; e.push_back(Vector2(EYE.x * s + cos(a) * EYE_A.x, EYE.y + sin(a) * EYE_A.y))
		_decal(k, e, lift)
	var p0: Vector2 = SMILE[0]; var p2: Vector2 = SMILE[2]; var c: Vector2 = SMILE[1] * 2.0 - (p0 + p2) * 0.5   # (its middle on the curve)
	var m := k.sides(16); var L := PackedVector2Array(); var Rr := PackedVector2Array(); var cap := maxi(2, k.sides(5))
	var pt := func(t: float) -> Vector2: return p0 * (1.0 - t) * (1.0 - t) + c * 2.0 * t * (1.0 - t) + p2 * t * t
	var tg := func(t: float) -> Vector2: return ((c - p0) * (1.0 - t) + (p2 - c) * t).normalized()
	var w := func(t: float) -> float: return SMILE_W * 0.5 * (0.72 + 0.28 * sin(PI * t))
	for i in m + 1:
		var t := float(i) / m; var nn: Vector2 = (tg.call(t) as Vector2).orthogonal(); var q: Vector2 = pt.call(t); var hw: float = w.call(t)
		L.push_back(q - nn * hw); Rr.push_back(q + nn * hw)
	var poly := PackedVector2Array(L)
	var tE: Vector2 = tg.call(1.0); var hE: float = w.call(1.0)
	for i in range(1, cap): var a := -PI * 0.5 + PI * float(i) / cap; poly.push_back(p2 + (tE * cos(a) + tE.orthogonal() * sin(a)) * hE)
	for i in range(m, -1, -1): poly.push_back(Rr[i])
	var tS: Vector2 = tg.call(0.0); var hS: float = w.call(0.0)
	for i in range(1, cap): var a := PI * 0.5 + PI * float(i) / cap; poly.push_back(p0 + (tS * cos(a) + tS.orthogonal() * sin(a)) * hS)
	_decal(k, poly, lift)

## a flat shape drawn on the head's round (its points along the round from the front, and up), just off it
static func _decal(k: ArtKit, poly: PackedVector2Array, lift: float) -> void:
	var tris := Geometry2D.triangulate_polygon(poly)
	if tris.is_empty(): return
	var o := k.vs.size(); var R := HEAD_R + lift
	for q in poly:
		var a := q.x / HEAD_R
		k._v(Vector3(sin(a) * R, q.y, cos(a) * R), Vector3(sin(a), 0.0, cos(a)))
	for i in range(0, tris.size(), 3): k._tri(o + tris[i], o + tris[i + 1], o + tris[i + 2])

## the body: its outline made solid, all its edges rounded
static func _torso(k: ArtKit, c: String) -> void:
	_plastic(k, c)
	k.extrude(_body_outline(k.sides(7)), BODY_D * 2.0, 0.02, maxi(1, k.sides(3)))

## the hips: the band under the body, and the post between the legs (its foot rounded)
static func _hips(k: ArtKit, c: String) -> void:
	_plastic(k, c)
	k.rbox(Vector3(BODY_W0 * 2.0, WAIST - HIP_Y, LEG_D * 2.0), Vector3(0.0, (HIP_Y + WAIST) * 0.5, 0.0), 0.01, maxi(1, k.sides(2)))
	k.at(Vector3.ZERO, Vector3(0.0, -PI * 0.5, 0.0))
	k.extrude(_rounded([Vector2(0.15, WAIST - 0.004), Vector2(0.15, 0.44), Vector2(-0.12, 0.44), Vector2(-0.12, WAIST - 0.004)], [0.0, 0.06, 0.03, 0.0], k.sides(6)), 0.044, 0.008, 1)
	k.pop()

## a leg, about its hinge: square, its top a half round over the hinge (it turns under the band), its foot stepping out
## in front of its shin (the two are alike: either side's)
static func _leg(k: ArtKit, c: String) -> void:
	_plastic(k, c)
	var pts := [Vector2(TOE, -LEG.y), Vector2(TOE, FOOT_H - LEG.y), Vector2(LEG_D, FOOT_H - LEG.y)]; var rad := [0.014, 0.012, 0.0]   # (its side's outline: forward, up)
	var n := k.sides(16)
	for i in n + 1: var a := PI * float(i) / n; pts.push_back(Vector2(cos(a), sin(a)) * LEG_D); rad.push_back(0.0)
	pts.push_back(Vector2(-LEG_D, -LEG.y)); rad.push_back(0.014)
	k.at(Vector3.ZERO, Vector3(0.0, -PI * 0.5, 0.0))
	k.extrude(_rounded(pts, rad, maxi(2, k.sides(4))), LEG_W, 0.012, maxi(1, k.sides(2)))
	k.pop()

## the left arm, about its shoulder's pivot: a rounded shoulder, down along the body and bending forward to its wrist
static func _arm(k: ArtKit, c: String) -> void:
	_plastic(k, c)
	k.ball(Vector3.ZERO, Vector3(0.07, 0.072, 0.075), k.sides(16), 8)
	var f := FORE.normalized(); var path := ArtKit.bezier(Vector3.ZERO, Vector3(0.05, -0.15, -0.005), CUFF - f * 0.13, CUFF, k.sides(14))
	var sc := []
	for i in path.size(): var t := float(i) / (path.size() - 1); sc.push_back(Vector2(lerpf(0.069, 0.061, t), lerpf(0.074, 0.062, t)))
	k.sweep(path, ArtKit.circle(k.sides(16)), sc, Vector3(0, 0, 1), true, true)

## a hand, about its wrist (z along the forearm out of it, y the C's axis): the wrist's peg out of the arm, and the C
static func _hand(k: ArtKit) -> void:
	_plastic(k, YELLOW)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.0, -0.03))); k.cyl(0.05, 0.05, 0.115, 16, true); k.pop()
	var n := k.sides(22); var o := PackedVector2Array(); var ends := []   # (in the C's plane: its gap toward +y, the forearm's way)
	for i in n + 1: var a := GAP + (TAU - 2.0 * GAP) * float(i) / n; o.push_back(Vector2(sin(a), cos(a)) * RING_R)
	for i in range(n, -1, -1): var a := GAP + (TAU - 2.0 * GAP) * float(i) / n; o.push_back(Vector2(sin(a), cos(a)) * RING_IN)
	for i in o.size(): ends.push_back(0.012 if (i == 0 or i == n or i == n + 1 or i == o.size() - 1) else 0.0)
	var pts := []
	for q in o: pts.push_back(q)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.0, RING)))
	k.extrude(_rounded(pts, ends, 2), RING_T, 0.016, maxi(1, k.sides(3)))
	k.pop()

## the little toy pistol, about the middle of its grip (up its grip; its barrel toward +z): a black bar of a grip the
## hand's C closes round, its body over it, a sight, a barrel and a grey ring at its muzzle, a trigger in its guard
static func _gun(k: ArtKit) -> void:
	k.paint(GUNC, 0.1, 0.36)
	k.at(Vector3(0.0, -0.1, 0.0)); k.cyl(0.046, 0.046, 0.19, 14, true); k.pop()
	k.rbox(Vector3(0.072, 0.09, 0.27), Vector3(0.0, 0.125, 0.06), 0.017, maxi(1, k.sides(2)))
	k.rbox(Vector3(0.028, 0.026, 0.06), Vector3(0.0, 0.18, -0.035), 0.006, 1)
	k.rbox(Vector3(0.022, 0.022, 0.03), Vector3(0.0, 0.178, 0.17), 0.005, 1)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.125, 0.18))); k.cyl(0.031, 0.031, 0.11, 14, true); k.pop()
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.0, 0.07, 0.085))); k.torus(0.038, 0.008, 12, 5, PI * 0.1, PI * 0.95); k.pop()
	k.rbox(Vector3(0.012, 0.035, 0.012), Vector3(0.0, 0.065, 0.078), 0.004, 1)
	k.paint(GUNL, 0.55, 0.3)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.125, 0.285))); k.cyl(0.036, 0.036, 0.016, 14, true); k.pop()

## the cracks in its body (1: a third of its health gone, the first across its chest; 2: two thirds, more, round to its
## back and side), lying on its plastic
const CRACKS := [
	[[Vector2(-0.16, 1.2), Vector2(-0.11, 1.15), Vector2(-0.12, 1.09), Vector2(-0.05, 1.04), Vector2(-0.03, 0.97), Vector2(0.03, 0.92)],
		[Vector2(-0.11, 1.15), Vector2(-0.05, 1.17), Vector2(-0.01, 1.215)], [Vector2(-0.05, 1.04), Vector2(0.02, 1.06), Vector2(0.06, 1.03)]],
	[[Vector2(0.18, 1.18), Vector2(0.13, 1.13), Vector2(0.15, 1.06), Vector2(0.09, 1.0), Vector2(0.1, 0.92), Vector2(0.05, 0.85)],
		[Vector2(0.06, 1.03), Vector2(0.09, 1.0)], [Vector2(-0.2, 0.95), Vector2(-0.14, 0.92), Vector2(-0.11, 0.86), Vector2(-0.04, 0.82)],
		[Vector2(-0.03, 0.97), Vector2(-0.08, 0.93), Vector2(-0.14, 0.92)]]]
const BACK_CRACKS := [[Vector2(0.12, 1.19), Vector2(0.06, 1.11), Vector2(0.08, 1.03), Vector2(0.0, 0.96), Vector2(0.02, 0.88)], [Vector2(0.06, 1.11), Vector2(-0.04, 1.13)]]
static func _cracks(k: ArtKit, stage: int, lift: float) -> void:
	k.paint(CRACK, 0.0, 0.6)
	for ln: Array in CRACKS[stage - 1]:
		for i in ln.size() - 1:
			var a: Vector2 = ln[i]; var b: Vector2 = ln[i + 1]; var w := 0.0085 if i < ln.size() - 2 else 0.006
			k.strip_line(Vector3(a.x, a.y, BODY_D + lift), Vector3(b.x, b.y, BODY_D + lift), w, Vector3(0, 0, 1))
	if stage < 2: return
	for ln: Array in BACK_CRACKS:
		for i in ln.size() - 1:
			var a: Vector2 = ln[i]; var b: Vector2 = ln[i + 1]
			k.strip_line(Vector3(a.x, a.y, -BODY_D - lift), Vector3(b.x, b.y, -BODY_D - lift), 0.008, Vector3(0, 0, -1))
	for q: Vector2 in [Vector2(-0.12, 1.09), Vector2(0.09, 1.0)]:   # chips out of it where its cracks meet
		var c := PackedVector2Array([Vector2(-0.016, -0.01), Vector2(0.004, -0.019), Vector2(0.018, -0.002), Vector2(0.009, 0.016), Vector2(-0.012, 0.012)])
		var o := k.vs.size()
		for p in c: k._v(Vector3(q.x + p.x, q.y + p.y, BODY_D + lift * 1.5), Vector3(0, 0, 1))
		for i in range(1, c.size() - 1): k._tri(o, o + i, o + i + 1)

## a brick of its own (a two-stud one in its body's colour: what it sheds as it is hurt), its foot on the floor
static func _brick(k: ArtKit, c: String) -> void:
	_plastic(k, c)
	k.rbox(Vector3(0.36, 0.2, 0.18), Vector3(0.0, 0.1, 0.0), 0.008, 1)
	for x: float in [-0.09, 0.09]: k.at(Vector3(x, 0.2, 0.0)); k.cyl(0.05, 0.05, 0.05, 14, true); k.pop()

# ---------------- what its body bursts into ----------------
static var _sh: Array = []
## its body's shards (above the stump left on its hips): flat pieces of its plastic, each its outline in its own frame and
## that frame in the body's (its outer face where the body's was): its front in five, its back in two, a side each, its top
static func shards() -> Array:
	if not _sh.is_empty(): return _sh
	var r := RandomNumberGenerator.new(); r.seed = 0x5a4d
	var lo := CUT; var hi := NECK - 0.04
	var face := [Vector2(-body_hw(lo) + 0.006, lo), Vector2(body_hw(lo) - 0.006, lo), Vector2(body_hw(hi) - 0.03, hi), Vector2(-body_hw(hi) + 0.03, hi)]
	for side: float in [1.0, -1.0]:   # its front, its back (its frame: x to its right as it is seen from outside, z out of it)
		var seeds := [Vector2(0.0, 1.05), Vector2(-0.14, 1.17), Vector2(0.13, 1.19), Vector2(-0.14, 0.94), Vector2(0.135, 0.955)] if side > 0.0 else [Vector2(-0.11, 1.06), Vector2(0.12, 1.08)]
		for i in seeds.size():
			var cell := _cell(PackedVector2Array(face), seeds, i); var c := _mid(cell); var poly := PackedVector2Array()
			for q in cell: poly.push_back(Vector2((q.x - c.x) * side, q.y - c.y))
			var b := Basis(Vector3(side, 0, 0), Vector3.UP, Vector3(0, 0, side))
			_sh.push_back({"poly": _jag(poly, r), "xf": Transform3D(b, Vector3(c.x, c.y, side * (BODY_D - SHELL * 0.5))), "front": side > 0.0})
	for side: float in [1.0, -1.0]:   # its sides, along their slope
		var p0 := Vector3(side * body_hw(lo), lo, 0.0); var p1 := Vector3(side * body_hw(hi - 0.02), hi - 0.02, 0.0); var t := (p1 - p0).normalized()
		var nrm := Vector3(t.y * side, -t.x * side, 0.0).normalized(); var x := t.cross(nrm).normalized(); var ln := p0.distance_to(p1)
		var rect := PackedVector2Array([Vector2(-BODY_D + 0.02, -ln * 0.5), Vector2(BODY_D - 0.02, -ln * 0.5), Vector2(BODY_D - 0.02, ln * 0.5), Vector2(-BODY_D + 0.02, ln * 0.5)])
		_sh.push_back({"poly": _jag(rect, r), "xf": Transform3D(Basis(x, t, nrm), (p0 + p1) * 0.5 - nrm * SHELL * 0.5), "front": false})
	var tw := BODY_W1 - 0.08
	var top := PackedVector2Array([Vector2(-tw, -BODY_D + 0.02), Vector2(tw, -BODY_D + 0.02), Vector2(tw, BODY_D - 0.02), Vector2(-tw, BODY_D - 0.02)])
	_sh.push_back({"poly": _jag(top, r), "xf": Transform3D(Basis(Vector3.RIGHT, Vector3(0, 0, -1), Vector3.UP), Vector3(0.0, NECK - SHELL * 0.5, 0.0)), "front": false})
	return _sh

## a seed's part of a convex outline: what is nearer it than any other seed
static func _cell(poly: PackedVector2Array, seeds: Array, i: int) -> PackedVector2Array:
	var out := poly; var s: Vector2 = seeds[i]
	for j in seeds.size():
		if j == i: continue
		var o: Vector2 = seeds[j]; out = _clip(out, (s + o) * 0.5, (o - s).normalized())
	return out
## a convex outline cut by a line (through m, its normal n): what lies on the side away from n
static func _clip(poly: PackedVector2Array, m: Vector2, n: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array(); var c := poly.size()
	for a in c:
		var p := poly[a]; var q := poly[(a + 1) % c]; var dp := (p - m).dot(n); var dq := (q - m).dot(n)
		if dp <= 0.0: out.push_back(p)
		if (dp < 0.0 and dq > 0.0) or (dp > 0.0 and dq < 0.0): out.push_back(p + (q - p) * (dp / (dp - dq)))
	return out
static func _mid(poly: PackedVector2Array) -> Vector2:
	var m := Vector2.ZERO
	for q in poly: m += q
	return m / maxf(1.0, poly.size())
## a broken edge: each side of the outline given a jag or two
static func _jag(poly: PackedVector2Array, r: RandomNumberGenerator) -> PackedVector2Array:
	var out := PackedVector2Array(); var c := poly.size()
	for a in c:
		var p := poly[a]; var q := poly[(a + 1) % c]; out.push_back(p)
		var d := q - p; var ln := d.length()
		if ln < 0.05: continue
		var nn := d.orthogonal() / ln; var cuts := 1 if ln < 0.16 else 2
		for j in cuts: var t := (j + 1.0) / (cuts + 1.0) + r.randf_range(-0.08, 0.08); out.push_back(p + d * t + nn * r.randf_range(-0.012, 0.012))
	return out

## a shard (shards()'s i) in its own frame: a flat piece of its plastic, charred black round where the shot went in
static func _shard(k: ArtKit, i: int, c: String) -> void:
	var S: Dictionary = shards()[i]; var o := k.vs.size()
	_plastic(k, c); k.extrude(S.poly, SHELL, 0.003, 1)
	if not bool(S.front): return
	var xf: Transform3D = S.xf; var col := Color(c); var ch := Color(CHAR)
	for j in range(o, k.vs.size()):
		var d := (xf * k.vs[j]).distance_to(BLAST); var u := smoothstep(0.17, 0.035, d)
		var cc := col.lerp(ch, u); k.cs[j] = Color(cc.r, cc.g, cc.b, 0.0)

## what is left on its hips: the foot of its body, its broken top jagged (bitten deepest where the shot went in), black
## and charred inside; and the hips themselves
static func _stump(k: ArtKit, c: String, legs: String) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 0x57a3
	var col := Color(c); var ch := Color(CHAR); var dark := col.lerp(ch, 0.82)
	var ring := []   # round its foot: (x, z) and the outward way, its front first
	var nf := 8; var ns := 4
	for i in nf: ring.push_back([Vector2(lerpf(-1.0, 1.0, (i + 0.5) / nf), 1.0), Vector2(0, 1)])
	for i in ns: ring.push_back([Vector2(1.0, lerpf(1.0, -1.0, (i + 0.5) / ns)), Vector2(1, 0)])
	for i in nf: ring.push_back([Vector2(lerpf(1.0, -1.0, (i + 0.5) / nf), -1.0), Vector2(0, -1)])
	for i in ns: ring.push_back([Vector2(-1.0, lerpf(-1.0, 1.0, (i + 0.5) / ns)), Vector2(-1, 0)])
	var tops := []
	for i in ring.size():
		var q: Vector2 = (ring[i] as Array)[0]; var y := CUT + r.randf_range(-0.035, 0.03)
		if i < nf: y -= 0.07 * exp(-q.x * q.x * 6.0)   # (bitten deepest where the shot went in)
		tops.push_back(y)
	var at := func(q: Vector2, y: float, inset: float) -> Vector3:
		var hw := body_hw(y) - inset; var hd := BODY_D - inset
		return Vector3(clampf(q.x, -1.0, 1.0) * hw, y, clampf(q.y, -1.0, 1.0) * hd)
	var vtx := func(p: Vector3, n: Vector3, cc: Color) -> int: k.col = cc; return k._v(p, n)
	k.paint(c, 0.0, 0.24)
	var m := ring.size()
	for i in m:
		var j := (i + 1) % m; var qa: Vector2 = (ring[i] as Array)[0]; var qb: Vector2 = (ring[j] as Array)[0]
		var na: Vector2 = (ring[i] as Array)[1]; var nb2: Vector2 = (ring[j] as Array)[1]; var ya := float(tops[i]); var yb := float(tops[j])
		var nout := Vector3(na.x + nb2.x, 0.0, na.y + nb2.y).normalized()
		var sa := 1.0 - smoothstep(0.0, 0.5, absf(qa.x)) if i < nf else 0.0; var sb := 1.0 - smoothstep(0.0, 0.5, absf(qb.x)) if j < nf and j > 0 else 0.0
		# its outside (scorched at its top where the shot went in)
		var i0: int = vtx.call(at.call(qa, WAIST, 0.0), nout, col); var i1: int = vtx.call(at.call(qb, WAIST, 0.0), nout, col)
		var i2: int = vtx.call(at.call(qb, yb, 0.0), nout, col.lerp(ch, 0.85 * sb)); var i3: int = vtx.call(at.call(qa, ya, 0.0), nout, col.lerp(ch, 0.85 * sa))
		k._tri(i0, i1, i2); k._tri(i0, i2, i3)
		# its broken top edge
		var e0: int = vtx.call(at.call(qa, ya, 0.0), Vector3.UP, col.lerp(ch, 0.5 + 0.5 * sa)); var e1: int = vtx.call(at.call(qb, yb, 0.0), Vector3.UP, col.lerp(ch, 0.5 + 0.5 * sb))
		var e2: int = vtx.call(at.call(qb, yb - 0.004, SHELL), Vector3.UP, ch); var e3: int = vtx.call(at.call(qa, ya - 0.004, SHELL), Vector3.UP, ch)
		k._tri(e0, e1, e2); k._tri(e0, e2, e3)
		# its inside: charred black
		var w0: int = vtx.call(at.call(qa, ya - 0.004, SHELL), -nout, ch); var w1: int = vtx.call(at.call(qb, yb - 0.004, SHELL), -nout, ch)
		var w2: int = vtx.call(at.call(qb, WAIST + 0.02, SHELL), -nout, dark); var w3: int = vtx.call(at.call(qa, WAIST + 0.02, SHELL), -nout, dark)
		k._tri(w0, w1, w2); k._tri(w0, w2, w3)
	var fl := [at.call(Vector2(-1, -1), WAIST + 0.02, SHELL), at.call(Vector2(1, -1), WAIST + 0.02, SHELL), at.call(Vector2(1, 1), WAIST + 0.02, SHELL), at.call(Vector2(-1, 1), WAIST + 0.02, SHELL)]
	var f0: int = vtx.call(fl[0], Vector3.UP, ch); var f1: int = vtx.call(fl[1], Vector3.UP, ch); var f2: int = vtx.call(fl[2], Vector3.UP, ch); var f3: int = vtx.call(fl[3], Vector3.UP, ch)
	k._tri(f0, f1, f2); k._tri(f0, f2, f3)
	_hips(k, legs)

# ---------------- its meshes ----------------
const DETAIL := [1.0, 0.55, 0.3]
const PLAIN := ["head", "hand", "gun"]
const SHARDS := 10
## a piece of it at a level of detail (0 near, 1 a little way off, 2 far: what its far meshes are made of) in its colours
## (TINT's form: body_legs): head, torso, hips, arm_l, arm_r, hand, leg, gun, crack1, crack2, brick, stump, shard0..9. Each
## is made once (a right arm is its left mirrored)
static var _made := {}
static func part(name: String, lod := 0, tint := TINT) -> ArrayMesh:
	var key := "%s%s_%d" % [name, "" if name in PLAIN else "_" + tint, lod]
	if _made.has(key): return _made[key]
	var m: ArrayMesh = FigureArt._mirror(part("arm_l", lod, tint)) if name == "arm_r" else _make(name, lod, tint)
	if m != null: m.set_meta("built", true)   # (RaceArt.arrays keeps what it reads of it)
	_made[key] = m
	return m
static func _make(name: String, lod: int, tint: String) -> ArrayMesh:
	var body := tint.get_slice("_", 0); var legs := tint.get_slice("_", 1)
	var k := ArtKit.new(); k.detail = DETAIL[lod]
	match name:
		"head": _head(k, lod)
		"torso": _torso(k, body)
		"hips": _hips(k, legs)
		"arm_l": _arm(k, body)
		"hand": _hand(k)
		"leg": _leg(k, legs)
		"gun": _gun(k)
		"crack1": _cracks(k, 1, 0.0012)
		"crack2": _cracks(k, 2, 0.0012)
		"brick": _brick(k, body)
		"stump": _stump(k, body, legs)
		_:
			if name.begins_with("shard"): _shard(k, int(name.trim_prefix("shard")), body)
	return k.mesh()

# ---------------- its rig ----------------
## the left hand's frame on its arm (its wrist), or the right's: along the forearm out of it, the C's axis across it
static func wrist(left: bool) -> Transform3D:
	var s := 1.0 if left else -1.0; var f := Vector3(FORE.x * s, FORE.y, FORE.z).normalized(); var y := Vector3(0.0, f.z, -f.y).normalized()
	return Transform3D(Basis(y.cross(f), y, f), Vector3(CUFF.x * s, CUFF.y, CUFF.z))

## its body as nodes under root: the body (its hips and torso and the cracks on it) with the head on its neck, the arms
## on their shoulders (each hand on its wrist, the pistol in the right) and the legs on their hinges. Returned by name,
## with the list of its pieces. m: its art material (null: a rig only measured)
static func blk_rig(root: Node3D, m: Material, tint := TINT, lod := 0) -> Dictionary:
	var R := {"root": root, "tint": tint, "parts": [], "lod": lod}
	var add := func(parent: Node3D, mesh_name: String, nm: String) -> MeshInstance3D:
		var mi := MeshInstance3D.new(); mi.mesh = part(mesh_name, lod, tint); mi.material_override = m; mi.name = nm; parent.add_child(mi)
		(R.parts as Array).push_back([mi, mesh_name]); return mi
	var body := Node3D.new(); body.name = "Body"; root.add_child(body); R.body = body
	R.hips = add.call(body, "hips", "Hips"); R.torso = add.call(body, "torso", "Torso")
	R.crack1 = add.call(R.torso, "crack1", "Crack1"); R.crack2 = add.call(R.torso, "crack2", "Crack2")
	(R.crack1 as Node3D).visible = false; (R.crack2 as Node3D).visible = false
	var hd := Node3D.new(); hd.name = "Head"; body.add_child(hd); hd.position = Vector3(0.0, NECK, 0.0); R.head = hd
	R.face = add.call(hd, "head", "HeadMesh")
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0
		var a := Node3D.new(); a.name = "Arm_" + sd; body.add_child(a); a.position = Vector3(s * SHO.x, SHO.y, SHO.z); R["arm_" + sd] = a
		add.call(a, "arm_" + sd, "ArmMesh_" + sd)
		var h := Node3D.new(); h.name = "Hand_" + sd; a.add_child(h); h.transform = wrist(sd == "l"); R["hand_" + sd] = h
		add.call(h, "hand", "HandMesh_" + sd)
		var l := Node3D.new(); l.name = "Leg_" + sd; body.add_child(l); l.position = Vector3(s * LEG.x, LEG.y, 0.0); R["leg_" + sd] = l
		add.call(l, "leg", "LegMesh_" + sd)
	var g := Node3D.new(); g.name = "Gun"; (R.hand_r as Node3D).add_child(g); g.position = Vector3(0.0, 0.0, RING); R.gun = g
	add.call(g, "gun", "GunMesh")
	pose(R, stand())
	return R

## its pieces as fine as lod says (0 near, 1 a little way off; 2 is what the far meshes are made of)
static func set_lod(R: Dictionary, lod: int) -> void:
	if int(R.lod) == lod: return
	R.lod = lod
	for it: Array in R.parts: (it[0] as MeshInstance3D).mesh = part(str(it[1]), lod, str(R.tint))

## the cracks it shows (0 none, 1, 2)
static func set_cracks(R: Dictionary, stage: int) -> void:
	(R.crack1 as Node3D).visible = stage == 1; (R.crack2 as Node3D).visible = stage >= 2

# ---------------- its poses ----------------
# a pose: its body's turn (pitch, yaw, roll) and how far it is raised (besides what its legs' swing raises it), its head's
# turn, each arm's swing at its shoulder (radians, - forward), each hand's turn on its wrist, each leg's swing (+ back)
static func stand() -> Dictionary:
	return {"brot": Vector3.ZERO, "y": 0.0, "head": Vector3.ZERO, "arm_l": 0.0, "arm_r": 0.0, "hand_l": HAND_ROLL, "hand_r": -HAND_ROLL, "leg_l": 0.0, "leg_r": 0.0}

## walking (ph: the stride's phase, radians; amp: how long its stride, 0 still): its legs swing stiff from their hinges, each
## arm with the other leg, and it rocks onto the foot it stands on (the films')
static func walk(ph: float, amp := 1.0) -> Dictionary:
	var P := stand(); var s := sin(ph) * STEP * amp
	P.leg_l = s; P.leg_r = -s; P.arm_l = -s * 0.85; P.arm_r = s * 0.85
	P.brot = Vector3(0.0, 0.06 * sin(ph) * amp, -0.04 * sin(ph) * amp); P.head = Vector3(0.0, -0.05 * sin(ph) * amp, 0.0)
	return P

## aiming its pistol at something pitch up (radians) straight ahead: its right arm raised till its forearm points there
static func aim(pitch: float) -> Dictionary:
	var P := stand(); P.arm_r = -AIM_RAISE - pitch; P.hand_r = 0.0; P.arm_l = -0.22; P.head = Vector3(-pitch * 0.3, 0.0, 0.0)
	return P
## ...as it walks
static func aim_walk(ph: float, amp: float, pitch: float) -> Dictionary:
	var P := walk(ph, amp); var A := aim(pitch)
	for key: String in ["arm_r", "hand_r", "head"]: P[key] = A[key]
	P.arm_l = -0.22 + (P.arm_l as float) * 0.4
	return P

## climbing a wall: its hands up it in turn, its feet stepping, looking up
static func climb(ph: float) -> Dictionary:
	var P := stand(); var s := sin(ph)
	P.arm_l = -2.5 + 0.32 * s; P.arm_r = -2.5 - 0.32 * s; P.hand_l = 0.0; P.hand_r = 0.0
	P.leg_l = -0.28 * s - 0.12; P.leg_r = 0.28 * s - 0.12; P.head = Vector3(-0.3, 0.0, 0.0)
	return P

## carrying something over its head in both hands (a team match's battery), walking as walk has it (amp 0: standing)
static func carry(ph: float, amp: float) -> Dictionary:
	var P := walk(ph, amp); P.arm_l = -2.75; P.arm_r = -2.75; P.hand_l = 0.0; P.hand_r = 0.0; var br: Vector3 = P.brot; br.y *= 0.4; P.brot = br
	return P

## waving (t: seconds into it): its left hand up by its head, rocked on its wrist to and fro (the film's)
static func wave(t: float) -> Dictionary:
	var P := stand(); var up := smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(WAVE_T - 0.3, WAVE_T, t))
	P.arm_l = -2.62 * up; P.hand_l = HAND_ROLL + up * 0.55 * sin(t * TAU * 2.2); P.head = Vector3(0.0, 0.0, -0.08 * up)
	return P
const WAVE_T := 2.2   # how long a wave goes on

## looking round (t: seconds into it): its head turned to one side, then the other, and back (the film's)
static func look(t: float) -> Dictionary:
	var P := stand(); var u := clampf(t / LOOK_T, 0.0, 1.0)
	P.head = Vector3(0.0, 0.75 * sin(TAU * u) * smoothstep(0.0, 0.15, u), 0.0); P.brot = Vector3(0.0, 0.06 * sin(TAU * u), 0.0)
	return P
const LOOK_T := 2.4

## nodding twice (t: seconds into it): its head tipped forward on its neck, its stud toward you, and up again (the film's)
static func nod(t: float) -> Dictionary:
	var P := stand(); var u := clampf(t / NOD_T, 0.0, 1.0)
	P.head = Vector3(0.34 * (0.5 - 0.5 * cos(TAU * 2.0 * u)), 0.0, 0.0)
	return P
const NOD_T := 1.4

## how far its hinges rise over where they are standing still, its legs swung so (radians, + back): the lower of its feet's
## corners on the floor (it stands on a toe, a heel)
static func lift_of(sl: float, sr: float) -> float: return maxf(_low(sl), _low(sr)) - LEG.y
static func _low(s: float) -> float: return LEG.y * cos(s) + maxf(TOE * sin(s), -LEG_D * sin(s))
## the middle of a foot's sole, its leg swung so (+ back), in its body's frame: how high (y) and how far forward (z)
static func sole(s: float) -> Vector2:
	var zc := (TOE - LEG_D) * 0.5
	return Vector2(LEG.y - LEG.y * cos(s) - zc * sin(s), -LEG.y * sin(s) + zc * cos(s))

## puts it in a pose
static func pose(R: Dictionary, P: Dictionary) -> void:
	var sl := float(P.leg_l); var sr := float(P.leg_r)
	var b: Node3D = R.body; b.position = Vector3(0.0, lift_of(sl, sr) + float(P.get("y", 0.0)), 0.0); b.rotation = P.brot
	(R.head as Node3D).rotation = P.head
	for sd: String in ["l", "r"]:
		(R["arm_" + sd] as Node3D).rotation = Vector3(float(P["arm_" + sd]), 0.0, 0.0)
		var w := wrist(sd == "l"); (R["hand_" + sd] as Node3D).transform = Transform3D(w.basis * Basis(Vector3.BACK, float(P["hand_" + sd])), w.origin)
		(R["leg_" + sd] as Node3D).rotation = Vector3(float(P["leg_" + sd]), 0.0, 0.0)

## the pistol's muzzle, in its root's frame (as posed now)
static func muzzle(R: Dictionary) -> Vector3:
	return (R.body as Node3D).transform * (R.arm_r as Node3D).transform * (R.hand_r as Node3D).transform * (R.gun as Node3D).transform * MUZZLE

# ---------------- far off ----------------
const POSES := ["stand", "walk0", "walk1", "walk2", "walk3", "aim", "climb", "carry"]
## a pose by its name (what the far meshes are made in): standing, a step of its walk ("walk0".."walk3": the middle of each
## quarter of its stride), aiming, climbing, carrying
static func pose_of(nm: String) -> Dictionary:
	if nm.begins_with("walk"): return walk(TAU * float(nm.right(1)) / 4.0 + PI * 0.25)
	match nm:
		"aim": return aim(0.0)
		"climb": return climb(PI * 0.5)
		"carry": return carry(0.0, 0.0)
	return stand()
static var _far := {}
## all of it as one coarse mesh in a pose (pose_of's names) in its colours: made once on a rig of its own and kept
static func far(pose_name: String, tint := TINT) -> ArrayMesh:
	var key := "%s|%s" % [pose_name, tint]
	if _far.has(key): return _far[key]
	var root := Node3D.new(); var R := blk_rig(root, null, tint, 2); pose(R, pose_of(pose_name))
	var items := []
	for it: Array in R.parts:
		var mi: MeshInstance3D = it[0]
		if not mi.visible: continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != root: t = (a as Node3D).transform * t; a = a.get_parent()
		items.push_back([str(it[1]), t])
	_far[key] = _merge(items, tint); root.free()
	return _far[key]
static func _merge(items: Array, tint: String) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var idx := PackedInt32Array()
	for it: Array in items:
		var t: Transform3D = it[1]; var arr: Array = RaceArt.arrays(part(str(it[0]), 2, tint)); var nb := t.basis.inverse().transposed(); var o := vs.size()
		vs.append_array(t * (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		for n: Vector3 in arr[Mesh.ARRAY_NORMAL]: ns.push_back((nb * n).normalized())
		cs.append_array(arr[Mesh.ARRAY_COLOR]); uv.append_array(arr[Mesh.ARRAY_TEX_UV]); uv2.append_array(arr[Mesh.ARRAY_TEX_UV2])
		for i: int in arr[Mesh.ARRAY_INDEX]: idx.push_back(i + o)
	var out := []; out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = vs; out[Mesh.ARRAY_NORMAL] = ns; out[Mesh.ARRAY_COLOR] = cs; out[Mesh.ARRAY_TEX_UV] = uv; out[Mesh.ARRAY_TEX_UV2] = uv2; out[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return am

## all of it made now for these colours (as a level starts, not in the fight): its pieces at their levels of detail (lods:
## those it will be drawn in; a phone never draws its finest), its far meshes, what it breaks into, and what its pieces are
## made of read back now (what a fall merges as they lie: ToyBreak.fuse)
const RIG_PARTS := ["hips", "torso", "arm_l", "arm_r", "leg", "crack1", "crack2"]
static func warm(tints: Array, lods := [0, 1, 2]) -> void:
	for lod: int in lods:
		for nm: String in PLAIN: part(nm, lod)
		for t: String in tints:
			for nm: String in RIG_PARTS: part(nm, lod, t)
	for t: String in tints:
		for p: String in POSES: far(p, t)
		part("stump", 1, t); part("brick", 1, t)
		for i in SHARDS: part("shard%d" % i, 1, t)
	for lod: int in lods:
		if lod > 1: continue
		for nm: String in PLAIN: RaceArt.arrays(part(nm, lod))
		for t: String in tints:
			for nm: String in RIG_PARTS: RaceArt.arrays(part(nm, lod, t))
