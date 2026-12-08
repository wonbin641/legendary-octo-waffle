class_name DartGunArt
extends RefCounted
## Stage 5's toy pistol, the dart pistol (다트 권총), as the owner's photograph and film show it (1.63.0): a long black
## slide, a window in each side the length of its front half (the loaded dart's knurled barrel seen through it, a slot along
## its top), the breech's rounded housing behind it, the spring bare in the cut behind that, the rear block with the rear
## sight; the slide's lower half bright brushed aluminium, a band along it that steps up behind the breech into the silver
## rear with its slanted ridges; a green dot in each sight. The frame black with blue under the silver and over the
## trigger, the rail under its nose, the squared trigger guard, the slide stop and the takedown lever, the grip (stippled
## panels, a blue back strap), the blue magazine base. The dart long: a soft black point, a knurled steel barrel, a thin
## black shaft out through the back of the slide to its flight (four fins in an X, striped along their leading edges):
## blue and red by turns, as the photograph's two. Black fingerless gloves: your right hand round the grip, its first
## finger on the trigger; your left wrapped round it.
## As the film shows it: each shot the trigger comes back, the spring snaps, the dart is gone out of the muzzle (PistolDarts:
## it flies, sticks point-first where it strikes, drops off what it cannot stick in), a puff of air after it, the next one
## slid the last of its way home behind it. A reload (from the back, as the photograph has it loaded: the film's dart goes
## in at the muzzle, which no dart pistol could take): the pistol turns on your wrist, its back toward your left hand; the
## hand brings a dart by its flight, sets its point in the hole at the slide's back and slides it home, and goes back
## round your right.
## Laid out from the photograph (the pistol three quarters on, from the front and above) and the film's first picture (its
## left side): u metres back from the muzzle's face, h metres over the bore's axis. ArtKit's shapes in a shader of its own
## (black plastic, brushed aluminium, the blue, the knurling, the stippling, the sights' green, the glove's leather, skin,
## the holes, the flights). The toy's own frame, as every toy's: x to the right, y up, the muzzle toward -z, your hand's
## hold at 0.

# ---------------- where things are ----------------
const BORE_Y := 0.076            # the bore's axis (the dart's) over your hand's hold
const MUZZLE_Z := -0.214         # the slide's front face
const LEN := 0.250               # the slide's length (its back at z 0.036)
const SW := 0.0130               # the slide's half width (its black: the silver under it a little wider, a ledge along its top)
const SB := 0.0150               # the silver's
const FW := 0.0140               # the frame's
const GW := 0.0158               # the grip's
const TOP := 0.016               # the slide's top over the bore
const SIL := Vector2(-0.0175, -0.0335)   # the silver band's top and foot (the frame's top)
const FRAME_FOOT := -0.0520      # the frame's underside (the dust cover's, over the trigger)
const BORE_R := 0.0095           # the muzzle's mouth
const SHAFT_R := 0.0026          # the hole the dart's shaft goes through (the breech's back, the rear block)
const LOW_HOLE := Vector2(-0.0440, 0.0030)   # the frame's front: a hole (its height, its radius)
const EXIT := Vector3(0.0, BORE_Y, MUZZLE_Z - 0.01)   # just out of the muzzle
const SHOT_OUT := 0.7
## where a shot starts: along your eye's line to the muzzle, this far out (as every toy's)
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * EXIT; return eye + (at - eye).normalized() * SHOT_OUT

const WIN := Vector4(0.034, 0.150, -0.0155, 0.0095)   # the side windows: from u, to u, from h, to h (round at the ends)
const SLOT := Vector3(0.034, 0.148, 0.0025)           # the top slot: from u, to u, its half width
const CUT := Vector2(0.188, 0.217)                    # the spring's cut: the breech's back, the rear block's front
const STEP := Vector4(0.158, -0.0175, 0.188, -0.0105)  # the silver's step up: from (u, h) to (u, h)
const TRIGGER_AT := Vector3(0.0, BORE_Y - 0.0475, MUZZLE_Z + 0.1630); const TRIGGER_PULL := -0.26   # the trigger's pivot; pulled back this far
const INDEX_AT := Vector3(0.0262, 0.0045, -0.0285)   # your right first finger's knuckle (NerfArt's hand fits this grip as made)

# the dart: its tip's place loaded (u), its parts along it from its tip (metres), the flight's half span
const LOAD_U := 0.042
const D_TIP := 0.012; const D_BARREL := Vector2(0.012, 0.085); const D_SHAFT_R := 0.0021; const D_RING := Vector2(0.2235, 0.2290)
const D_FLIGHT := Vector2(0.2265, 0.2700); const D_SPAN := 0.0200; const D_LEN := 0.270
const DART_AT := Vector3(0.0, BORE_Y, MUZZLE_Z + LOAD_U)   # the loaded dart's tip
const LENGTH := LOAD_U + D_LEN   # how long it is held: from the muzzle's face to the loaded dart's flight's end (Toys.LENGTH's)
const SPRINGS := [0.012, 0.015, 0.018, 0.021, 0.024, 0.027, 0.029]   # the spring's lengths (a mesh made for each)

# what each surface is (UV2.x in the mesh): the shader's patterns
const PLAIN := 0; const BLACK := 1; const SILVER := 2; const BLUE := 3; const KNURL := 4; const STIPPLE := 5; const GREEN := 6
const GLOVE := 7; const SKIN := 8; const DARK := 9; const MUZZLE := 10; const HOLE := 11; const FLIGHT := 12; const STEEL := 13
const TIP := 14
const C_BLACK := Color("16171a"); const C_SILVER := Color("c9ccd0"); const C_BLUE := Color("1e3d8f"); const C_GREEN := Color("77ff3a")
const C_DARK := Color("0b0b0d"); const C_STEEL := Color("b9bcc0"); const C_SHAFT := Color("101113"); const C_TIPC := Color("1a1a1c")
const C_WHITE := Color("f2f2ee"); const C_STRIPE := Color("0e0e10")
const FLIGHTS := [Color("1f6fe0"), Color("d6241e")]   # blue, red: the darts by turns

static func P(u: float, h: float) -> Vector2: return Vector2(MUZZLE_Z + u, BORE_Y + h)
static func p3(u: float, h: float, x := 0.0) -> Vector3: return Vector3(x, BORE_Y + h, MUZZLE_Z + u)

## an outline through corners [u, h] or [u, h, r] (that corner rounded by r), as the toy's own [z, y]
static func _ol(pts: Array, n := 4) -> Array:
	var out: Array = []; var m := pts.size()
	for i in m:
		var q: Array = pts[i]; var B := Vector2(float(q[0]), float(q[1])); var r: float = float(q[2]) if q.size() > 2 else 0.0
		if r <= 0.0: out.push_back(P(B.x, B.y)); continue
		var qa: Array = pts[(i - 1 + m) % m]; var qc: Array = pts[(i + 1) % m]
		var d1 := Vector2(float(qa[0]), float(qa[1])) - B; var d2 := Vector2(float(qc[0]), float(qc[1])) - B
		var l1 := d1.length(); var l2 := d2.length(); d1 /= l1; d2 /= l2
		var th := acos(clampf(d1.dot(d2), -1.0, 1.0))
		if th < 0.02 or th > PI - 0.02: out.push_back(P(B.x, B.y)); continue
		var t := minf(r / tan(th * 0.5), minf(l1, l2) * 0.5); var rr := t * tan(th * 0.5)
		var c := B + (d1 + d2).normalized() * (rr / sin(th * 0.5))
		var s0 := (B + d1 * t - c).angle(); var ds := wrapf((B + d2 * t - c).angle() - s0, -PI, PI)
		for j in n + 1:
			var a := s0 + ds * float(j) / n; var p := c + Vector2(cos(a), sin(a)) * rr
			out.push_back(P(p.x, p.y))
	return out
## a part seen from the side: its outline (_ol) made solid hw either side of x, its edges rounded by bevel
static func _slab(k: ArtKit, pts: Array, hw: float, bevel := 0.0012, x := 0.0, steps := 2) -> void:
	RaceArt.side(k, _ol(pts), hw * 2.0, bevel, steps, x)
## a stadium (a slot round at its ends) from a to b along one way, hw either side, as points round it (n to each end)
static func _stadium(a: Vector2, b: Vector2, hw: float, n := 10) -> PackedVector2Array:
	var a0 := (b - a).angle() + PI * 0.5; var out := PackedVector2Array()
	for j in n + 1: var t := a0 - PI * float(j) / n; out.push_back(b + Vector2(cos(t), sin(t)) * hw)
	for j in n + 1: var t := a0 - PI - PI * float(j) / n; out.push_back(a + Vector2(cos(t), sin(t)) * hw)
	return out

## each corner's outward way (an outline going round anticlockwise), long enough at a sharp corner to keep a band its width
static func _miters(P2: PackedVector2Array) -> PackedVector2Array:
	var M := P2.size(); var out := PackedVector2Array()
	for j in M:
		var a := P2[(j - 1 + M) % M]; var b := P2[j]; var c := P2[(j + 1) % M]
		var e1 := (b - a).normalized(); var e2 := (c - b).normalized()
		var o1 := Vector2(e1.y, -e1.x); var o2 := Vector2(e2.y, -e2.x); var o := o1 + o2
		if o.length_squared() < 1e-8: o = o1 if o1.length_squared() > 0.5 else o2
		o = o.normalized(); out.push_back(o / maxf(0.35, o.dot(o1) if o1.length_squared() > 0.5 else 1.0))
	return out
## how far along d from c the ray meets the outline (its furthest crossing)
static func _hit(poly: PackedVector2Array, c: Vector2, d: Vector2) -> float:
	var best := 0.0
	for j in poly.size():
		var a := poly[j]; var e := poly[(j + 1) % poly.size()] - a
		var den := d.x * e.y - d.y * e.x
		if absf(den) < 1e-14: continue
		var w := a - c; var s := (w.x * e.y - w.y * e.x) / den; var u := (w.x * d.y - w.y * d.x) / den
		if u >= -1e-6 and u <= 1.0 + 1e-6 and s > best: best = s
	return best
## a plate t thick with a hole through it: its outline and the hole's (x, y in its own frame; both seen whole from c, a
## point in the hole: a ray from there meets each once), its faces at z -t/2 and t/2; its outer edge on the t/2 face
## rounded by rb (or each corner of the outline by its own, rbv), the hole's edges on both faces cut back by ch (where the
## light catches); keep (if given): the rounding held back wherever it would come nearer c than that (the face round a wide
## hole near the edge left flat)
static func _holed(k: ArtKit, outer: PackedVector2Array, hole: PackedVector2Array, c: Vector2, t: float, rb := 0.0, ch := 0.0004, st := 3, keep := 0.0, rbv := PackedFloat32Array()) -> void:
	var rev := ArtKit._area(outer) <= 0.0
	var O := outer if not rev else ArtKit._reversed(outer)
	var H := hole if ArtKit._area(hole) > 0.0 else ArtKit._reversed(hole)
	var no := _miters(O); var Oi := PackedVector2Array(); var R := PackedFloat32Array()
	for j in O.size():
		var r := rb if rbv.is_empty() else rbv[(O.size() - 1 - j) if rev else j]
		while keep > 0.0 and r > 0.0008 and (O[j] - no[j] * r - c).length() < keep: r -= 0.0001
		R.push_back(r); Oi.push_back(O[j] - no[j] * r)
	var angs: Array[float] = []   # (round c: wherever either outline turns)
	for p in H: angs.push_back(wrapf((p - c).angle(), 0.0, TAU))
	for p in O: angs.push_back(wrapf((p - c).angle(), 0.0, TAU))
	for p in Oi: angs.push_back(wrapf((p - c).angle(), 0.0, TAU))
	angs.sort()
	var A: Array[float] = []
	for a in angs:
		if A.is_empty() or a - A[A.size() - 1] > 0.0004: A.push_back(a)
	if A.size() > 2 and A[0] + TAU - A[A.size() - 1] < 0.0004: A.pop_back()
	var ho := PackedVector2Array(); var oo := PackedVector2Array(); var oi := PackedVector2Array()
	for a in A:
		var d := Vector2(cos(a), sin(a)); ho.push_back(c + d * _hit(H, c, d)); oo.push_back(c + d * _hit(O, c, d)); oi.push_back(c + d * _hit(Oi, c, d))
	var nh := _miters(ho); var hz := t * 0.5
	var r0 := PackedVector3Array(); var r1 := PackedVector3Array(); var r2 := PackedVector3Array(); var r3 := PackedVector3Array()
	var n0 := PackedVector3Array(); var n1 := PackedVector3Array(); var n3 := PackedVector3Array()
	var f0 := PackedVector3Array(); var b0 := PackedVector3Array(); var fz := PackedVector3Array(); var bz := PackedVector3Array()
	for j in A.size():
		var e := ho[j] + nh[j] * ch; var m := Vector3(-nh[j].x, -nh[j].y, 0.0).normalized()
		r0.push_back(Vector3(e.x, e.y, hz)); r1.push_back(Vector3(ho[j].x, ho[j].y, hz - ch)); r2.push_back(Vector3(ho[j].x, ho[j].y, -hz + ch)); r3.push_back(Vector3(e.x, e.y, -hz))
		n0.push_back((m + Vector3(0, 0, 1.0)).normalized()); n1.push_back(m); n3.push_back((m - Vector3(0, 0, 1.0)).normalized())
		f0.push_back(Vector3(oi[j].x, oi[j].y, hz)); b0.push_back(Vector3(oo[j].x, oo[j].y, -hz))
		fz.push_back(Vector3(0, 0, 1.0)); bz.push_back(Vector3(0, 0, -1.0))
	k.grid([f0, r0], true, true, [fz, fz]); k.grid([b0, r3], true, true, [bz, bz])
	k.grid([r0, r1, r2, r3], true, true, [n0, n1, n1, n3])
	# its outer edge, from the back face round onto the front
	var rings: Array = []; var N: Array = []
	var steps: Array = [[-1.0, 0.0]]   # ([the back face's edge (-1) or the front's (1), the round's angle])
	if rb > 0.0 or not rbv.is_empty():
		for s in st + 1: steps.push_back([1.0, PI * 0.5 * float(s) / st])
	else: steps.push_back([1.0, 0.0])
	for q: Array in steps:
		var ring := PackedVector3Array(); var nr := PackedVector3Array(); var ph: float = q[1]
		for j in O.size():
			var r: float = R[j] if float(q[0]) > 0.0 else 0.0; var z := -hz if float(q[0]) < 0.0 else hz - r + r * sin(ph)
			var p := O[j] - no[j] * (r * (1.0 - cos(ph))); var on := no[j].normalized()
			ring.push_back(Vector3(p.x, p.y, z)); nr.push_back(Vector3(on.x * cos(ph), on.y * cos(ph), sin(ph)).normalized())
		rings.push_back(ring); N.push_back(nr)
	k.grid(rings, true, true, N)
## a rectangle (anticlockwise), its top corners rounded rt and its foot's rf (a sharp corner given twice: the sides either
## side of it each their own way), its straight sides cut no longer than d (so a rounding that changes along them can follow)
static func _rrect(x0: float, x1: float, y0: float, y1: float, rt: float, rf: float, d := 0.0015, n := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	var cs := [[Vector2(x1 - rf, y0 + rf), rf, -PI * 0.5], [Vector2(x1 - rt, y1 - rt), rt, 0.0], [Vector2(x0 + rt, y1 - rt), rt, PI * 0.5], [Vector2(x0 + rf, y0 + rf), rf, PI]]
	for q: Array in cs:
		var cc: Vector2 = q[0]; var r: float = q[1]; var a0: float = q[2]; var pts := PackedVector2Array()
		if r < 1e-6: pts.push_back(cc); pts.push_back(cc)
		else:
			for j in n + 1: var a := a0 + PI * 0.5 * float(j) / n; pts.push_back(cc + Vector2(cos(a), sin(a)) * r)
		if not out.is_empty(): _steps(out, out[out.size() - 1], pts[0], d)
		out.append_array(pts)
	_steps(out, out[out.size() - 1], out[0], d)
	return out
## the roundings of a face's edge round an _rrect (symmetric about x 0: its half width x1, from y0 to y1, its corners rt and
## rf): rs along its sides, rtop along its top, rfoot along its foot, changing round each corner from the one to the other
static func _rrect_rounds(O: PackedVector2Array, x1: float, y0: float, y1: float, rt: float, rf: float, rs: float, rtop: float, rfoot: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for p in O:
		var ax := absf(p.x); var r := rs
		if p.y >= y1 - rt and ax >= x1 - rt and rt > 0.0: r = lerpf(rs, rtop, smoothstep(0.0, 1.0, Vector2(ax - (x1 - rt), p.y - (y1 - rt)).angle() / (PI * 0.5)))
		elif p.y <= y0 + rf and ax >= x1 - rf and rf > 0.0: r = lerpf(rs, rfoot, smoothstep(0.0, 1.0, -Vector2(ax - (x1 - rf), p.y - (y0 + rf)).angle() / (PI * 0.5)))
		elif p.y >= y1 - 1e-6: r = rtop
		elif p.y <= y0 + 1e-6: r = rfoot
		out.push_back(r)
	return out
static func _steps(out: PackedVector2Array, a: Vector2, b: Vector2, d: float) -> void:
	var m := ceili(a.distance_to(b) / d)
	for s in range(1, m): out.push_back(a.lerp(b, float(s) / m))
## a side wall of the slide with its window: the outline and the window as [u, h], hw either side of the plane at x (its
## outer face the one away from the middle)
static func _wall(k: ArtKit, x: float, t: float, outer: Array, hole: PackedVector2Array, c: Vector2) -> void:
	var s := signf(x); var O := PackedVector2Array(); var Hh := PackedVector2Array()
	for p: Vector2 in _ol(outer): O.push_back(Vector2(-p.x * s, p.y))
	for p in hole: var q := P(p.x, p.y); Hh.push_back(Vector2(-q.x * s, q.y))
	var cc := P(c.x, c.y)
	k.at(Vector3(x, 0, 0), Vector3(0, PI / 2.0 * s, 0)); _holed(k, O, Hh, Vector2(-cc.x * s, cc.y), t, 0.0, 0.0005); k.pop()

# ---------------- the pistol ----------------
## the slide, the frame, the grip (all but the trigger, the spring and the dart)
static func body(k: ArtKit) -> void:
	slide(k); silver(k); frame(k); grip(k)

## the slide's black: the nose, the walls with their windows, the top with its slot, the breech's housing, the rear block
## and its sight, the channel inside, the sights' green
static func slide(k: ArtKit) -> void:
	k.paint(C_BLACK, 0.15, 0.42, BLACK)
	# (the nose: its front the muzzle's face, the bore through it, as the photograph's: its mouth wide, the wall round it thin at
	# the sides, where the face's edge is rounded less. A plate the face's whole height, the chin under the band with it; the
	# block over the band behind it, to the windows)
	k.paint(C_BLACK, 0.15, 0.42, MUZZLE)
	var bore := PackedVector2Array(); var bc := Vector2(0.0, BORE_Y)
	for j in 48: var a := TAU * j / 48.0; bore.push_back(bc + Vector2(cos(a), sin(a)) * BORE_R)
	var face := _rrect(-SW, SW, BORE_Y + SIL.y, BORE_Y + TOP, 0.0050, 0.0050)
	k.at(Vector3(0.0, 0.0, MUZZLE_Z + 0.008), Vector3(0.0, PI, 0.0))
	_holed(k, face, bore, bc, 0.016, 0.0050, 0.0005, 4, BORE_R + 0.0011, _rrect_rounds(face, SW, BORE_Y + SIL.y, BORE_Y + TOP, 0.0050, 0.0050, 0.0024, 0.0050, 0.0040)); k.pop()
	k.at(Vector3(0.0, 0.0, MUZZLE_Z + 0.025), Vector3(0.0, PI, 0.0))
	_holed(k, _rrect(-SW, SW, BORE_Y + SIL.x, BORE_Y + TOP, 0.0050, 0.0), bore, bc, 0.018, 0.0, 0.0005); k.pop()
	k.paint(C_BLACK, 0.15, 0.42, BLACK)
	var wr := (WIN.w - WIN.z) * 0.5; var wm := (WIN.z + WIN.w) * 0.5
	var win := _stadium(Vector2(WIN.x + wr, wm), Vector2(WIN.y - wr, wm), wr, 12)
	var wc := Vector2((WIN.x + WIN.y) * 0.5, (WIN.z + WIN.w) * 0.5)
	for s: float in [-1.0, 1.0]:
		_wall(k, s * (SW - 0.0015), 0.003, [[0.026, SIL.x], [0.160, SIL.x], [0.160, TOP - 0.0055], [0.026, TOP - 0.0055]], win, wc)
	# (the top: a plate across with the slot along it, its long edges rounded)
	var o := PackedVector2Array(); var hs := PackedVector2Array()
	for q: Vector2 in [Vector2(-SW, 0.026), Vector2(SW, 0.026), Vector2(SW, 0.160), Vector2(-SW, 0.160)]: o.push_back(Vector2(q.x, -(MUZZLE_Z + q.y)))
	for q in _stadium(Vector2(0.0, SLOT.x + SLOT.z), Vector2(0.0, SLOT.y - SLOT.z), SLOT.z, 8): hs.push_back(Vector2(q.x, -(MUZZLE_Z + q.y)))
	k.at(Vector3(0, BORE_Y + TOP - 0.003, 0), Vector3(-PI / 2.0, 0, 0))
	_holed(k, o, hs, Vector2(0.0, -(MUZZLE_Z + (SLOT.x + SLOT.y) * 0.5)), 0.0060, 0.0050, 0.0005, 4); k.pop()
	# (the channel inside, under the dart: dark, a groove along its floor)
	k.paint(C_DARK, 0.1, 0.8, DARK)
	_slab(k, [[0.030, SIL.x], [0.150, SIL.x], [0.150, -0.0068], [0.030, -0.0068]], SW - 0.0028, 0.0, 0.0)
	# (a dark lining just inside each wall over its window, its face toward the other wall only: through one window the dart
	# is seen against the dark inside, as the photograph's, not the room through the other window)
	for s: float in [-1.0, 1.0]:
		var x := s * (SW - 0.0032); var nn := Vector3(-s, 0.0, 0.0)
		var a := k._v(p3(WIN.x - 0.002, -0.0068, x), nn); var b := k._v(p3(WIN.y + 0.002, -0.0068, x), nn)
		var c := k._v(p3(WIN.y + 0.002, WIN.w + 0.002, x), nn); var d := k._v(p3(WIN.x - 0.002, WIN.w + 0.002, x), nn)
		k._tri(a, b, c); k._tri(a, c, d)
	# (the breech's housing: its front round, a little proud of the walls; the shaft's hole through it)
	k.paint(C_BLACK, 0.15, 0.40, HOLE)
	_slab(k, [[0.150, TOP + 0.0008, 0.0170], [CUT.x, TOP + 0.0008, 0.0030], [CUT.x, STEP.w], [STEP.x, STEP.y], [0.150, STEP.y]], SB + 0.0002, 0.0056, 0.0, 4)
	# (the rear block: its front leaning back a little; the rear sight on it, a notch between its ears)
	k.paint(C_BLACK, 0.15, 0.42, HOLE)
	_slab(k, [[CUT.y, STEP.w], [CUT.y + 0.003, TOP + 0.0010, 0.0015], [LEN, TOP + 0.0010, 0.0035], [LEN, STEP.w]], SB - 0.0005, 0.0030, 0.0, 3)
	k.paint(C_BLACK, 0.15, 0.42, BLACK)
	for s: float in [-1.0, 1.0]:
		var xo := s * (0.0034 + (SW - 0.0020 - 0.0034) * 0.5)
		_slab(k, [[0.226, TOP + 0.0005], [0.231, TOP + 0.0068, 0.0015], [0.2465, TOP + 0.0068, 0.0015], [0.2480, TOP + 0.0005]], (SW - 0.0020 - 0.0034) * 0.5, 0.0009, xo)
	_slab(k, [[0.006, TOP - 0.001], [0.0085, TOP + 0.0055, 0.001], [0.0155, TOP + 0.0055, 0.001], [0.017, TOP - 0.001]], 0.0019, 0.0006)   # (the front sight)
	# (the sights' green: a dot in the front sight's back, one each side of the rear's notch)
	k.paint(C_GREEN, 0.0, 0.3, GREEN, 0, 1.0)
	for q: Vector3 in [Vector3(0.0, TOP + 0.0035, 0.0172), Vector3(-0.0072, TOP + 0.0044, 0.2487), Vector3(0.0072, TOP + 0.0044, 0.2487)]:
		k.at(p3(q.z, q.y, q.x)); k.ball(Vector3.ZERO, Vector3(0.0011, 0.0011, 0.0006), 10, 5); k.pop()

## the slide's silver: the band along its lower half (a tab down under its middle), the step up, the rear with its
## slanted ridges
static func silver(k: ArtKit) -> void:
	k.paint(C_SILVER, 0.9, 0.28, SILVER)
	_slab(k, SILVER_OL, SB, 0.0018, 0.0, 2)
	_slab(k, [[0.199, STEP.w], [LEN, STEP.w, 0.0015], [LEN, SIL.y, 0.0015], [0.199, SIL.y]], SB - 0.0010, 0.0014, 0.0, 2)
	for i in 7:
		var u0 := 0.2020 + i * 0.0054
		_slab(k, [[u0, SIL.y + 0.0023], [u0 + 0.0026, SIL.y + 0.0023], [u0 + 0.0092, STEP.w - 0.0022], [u0 + 0.0066, STEP.w - 0.0022]], SB, 0.0009, 0.0, 2)

const FRAME_OL := [[0.002, SIL.y, 0.0015], [0.250, SIL.y], [0.262, SIL.y - 0.0010, 0.004], [0.2715, SIL.y - 0.0070, 0.003], [0.262, SIL.y - 0.0143, 0.005],
	[0.236, -0.0600, 0.008], [0.175, -0.0600], [0.175, FRAME_FOOT], [0.002, FRAME_FOOT, 0.0025]]   # (the frame's side: the dust cover, the beavertail)
const GUARD_OL := [[0.1275, FRAME_FOOT + 0.001], [0.1248, -0.0770, 0.0060], [0.188, -0.0770], [0.188, -0.0705], [0.1340, -0.0705, 0.0040], [0.1357, FRAME_FOOT + 0.001]]
const BLUE_OL := [[0.034, SIL.y], [0.176, SIL.y], [0.176, FRAME_FOOT + 0.0003, 0.001], [0.1290, FRAME_FOOT + 0.0003], [0.1215, SIL.y - 0.0070, 0.002], [0.038, SIL.y - 0.0070],
	[0.032, SIL.y - 0.0035, 0.001]]   # (the blue along the frame and over the trigger; at the back)
const BLUE_BACK_OL := [[0.222, SIL.y], [0.252, SIL.y], [0.2605, SIL.y - 0.0015, 0.003], [0.2665, SIL.y - 0.0070, 0.002], [0.2545, SIL.y - 0.0105, 0.002], [0.228, SIL.y - 0.0105, 0.002]]
const SILVER_OL := [[0.010, SIL.x], [STEP.x, STEP.y, 0.003], [STEP.z, STEP.w, 0.003], [0.200, STEP.w], [0.200, SIL.y], [0.118, SIL.y], [0.1162, SIL.y - 0.0022, 0.0006],
	[0.0978, SIL.y - 0.0022, 0.0006], [0.096, SIL.y], [0.016, SIL.y]]   # (the silver band, the tab down under its middle, the step up)
## the frame: black under the slide (the dust cover, the rail under its nose, the beavertail), the blue along it and
## over the trigger and at the back, the trigger guard, the slide stop, the takedown lever, the magazine release, pins
static func frame(k: ArtKit) -> void:
	k.paint(C_BLACK, 0.05, 0.5, HOLE)
	_slab(k, FRAME_OL, FW, 0.0018, 0.0, 2)
	k.paint(C_BLACK, 0.05, 0.5, BLACK)
	# (the rail under the nose: its slots across)
	var rf := FRAME_FOOT - 0.0050
	var rail: Array = [[0.034, FRAME_FOOT + 0.001], [0.124, FRAME_FOOT + 0.001], [0.124, rf, 0.0008]]
	for i in 5:
		var uc := 0.1105 - i * 0.0165
		rail.append_array([[uc + 0.0022, rf], [uc + 0.0022, rf + 0.0025], [uc - 0.0022, rf + 0.0025], [uc - 0.0022, rf]])
	rail.push_back([0.034, rf, 0.0008])
	_slab(k, rail, 0.0105, 0.0008, 0.0, 2)
	# (the blue: a strip under the silver that grows over the trigger; at the back under the silver's rear)
	k.paint(C_BLUE, 0.35, 0.42, BLUE)
	_slab(k, BLUE_OL, FW + 0.0005, 0.0010, 0.0, 2)
	_slab(k, BLUE_BACK_OL, FW + 0.0005, 0.0010, 0.0, 2)
	# (the trigger guard: squared, its back into the grip)
	k.paint(C_BLACK, 0.05, 0.5, BLACK)
	_slab(k, GUARD_OL, 0.0062, 0.0018, 0.0, 2)
	# (the slide stop: a lever along the frame's left over the grip, its thumb piece ridged; the takedown lever over the
	# trigger, both sides; the magazine release behind the guard)
	var y0 := SIL.y
	_slab(k, [[0.193, y0 - 0.0050, 0.001], [0.222, y0 - 0.0050, 0.001], [0.222, y0 - 0.0094, 0.001], [0.199, y0 - 0.0104, 0.001]], 0.0012, 0.0005, -(FW + 0.0011))
	for i in 4: _slab(k, [[0.2000 + i * 0.0028, y0 - 0.0048], [0.2012 + i * 0.0028, y0 - 0.0048], [0.2012 + i * 0.0028, y0 - 0.0100], [0.2000 + i * 0.0028, y0 - 0.0100]], 0.0005, 0.0002, -(FW + 0.0024))
	for s: float in [-1.0, 1.0]:
		_slab(k, [[0.1495, y0 - 0.0027, 0.0008], [0.1555, y0 - 0.0027, 0.0008], [0.1555, y0 - 0.0117, 0.0008], [0.1495, y0 - 0.0117, 0.0008]], 0.0008, 0.0004, s * (FW + 0.0012))
		_slab(k, [[0.1510, y0 - 0.0053], [0.1540, y0 - 0.0053], [0.1540, y0 - 0.0061], [0.1510, y0 - 0.0061]], 0.0005, 0.0001, s * (FW + 0.0021))
	k.at(p3(0.1855, -0.0630, -(GW + 0.0002)), Vector3(0, -PI / 2.0, 0)); k.rbox(Vector3(0.0068, 0.0072, 0.0030), Vector3.ZERO, 0.0012, 2); k.pop()
	for i in 3: k.at(p3(0.1832 + i * 0.0023, -0.0630, -(GW + 0.0018)), Vector3(0, -PI / 2.0, 0)); k.rbox(Vector3(0.0007, 0.0058, 0.0007), Vector3.ZERO, 0.0002, 1); k.pop()
	# (pins through the frame)
	k.paint(C_DARK, 0.6, 0.35, STEEL)
	for q: Vector2 in [Vector2(0.1630, TRIGGER_AT.y - BORE_Y), Vector2(0.2060, y0 - 0.0123), Vector2(0.1415, y0 - 0.0077), Vector2(0.2365, y0 - 0.0070)]:
		for s: float in [-1.0, 1.0]:
			k.at(p3(q.x, q.y, s * (FW + 0.0002)), Vector3(0, 0, -PI / 2.0 * s)); k.cyl(0.0011, 0.0011, 0.0008, 10); k.pop()

## the grip: leant back (NerfArt's grip as your hand takes it), finger bumps down its front, a palm swell at its back; its
## stippled panels, the blue back strap, the blue magazine base under it
const G_O := Vector3(0.0, -0.030, 0.0012)   # the grip's middle where your hand holds it, its lean back (NerfArt's)
const G_LEAN := 0.30
## a point in the grip's own frame (a: up along it, b: back across it from its middle) as [u, h]
static func _gp(a: float, b: float) -> Array:
	var ua := G_O.z - MUZZLE_Z; var ha := G_O.y - BORE_Y
	return [ua - a * sin(G_LEAN) + b * cos(G_LEAN), ha + a * cos(G_LEAN) + b * sin(G_LEAN)]
## ...how far up the grip a point b across it is at height h (over the bore's axis)
static func _ga(h: float, b: float) -> float: return ((h - (G_O.y - BORE_Y)) - b * sin(G_LEAN)) / cos(G_LEAN)
static func _gr(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts:
		var p := _gp(float(q[0]), float(q[1]))
		if q.size() > 2: p.push_back(q[2])
		out.push_back(p)
	return out
## ...its outline (its top under the frame, down its front over the finger bumps, across its foot, up its back), the
## stippled panel's, the blue back strap's, the magazine base's: corners [u, h] or [u, h, r] (the shelf picture's too)
static func grip_outline() -> Array:
	var gtop := -0.0575
	var gp: Array = [_gp(_ga(gtop, -0.0264), -0.0264)]
	gp.append_array(_gr([[0.0420, -0.0264], [0.0300, -0.0280, 0.004], [0.0165, -0.0262, 0.005], [0.0070, -0.0282, 0.004], [-0.0025, -0.0264, 0.005],
		[-0.0110, -0.0280, 0.004], [-0.0205, -0.0262, 0.005], [-0.0360, -0.0258, 0.006], [-0.0540, -0.0246, 0.004],
		[-0.0540, 0.0234, 0.004], [-0.0300, 0.0240, 0.008], [-0.0050, 0.0250, 0.010], [0.0200, 0.0240, 0.010], [0.0400, 0.0226, 0.006]]))
	gp.push_back([0.2300, gtop])
	return gp
static func panel_outline() -> Array: return _gr([[0.022, -0.0150, 0.003], [0.022, 0.0120, 0.003], [-0.0460, 0.0145, 0.004], [-0.0460, -0.0150, 0.004]])
static func strap_outline() -> Array:
	return _gr([[0.030, 0.0190, 0.003], [0.030, 0.0242, 0.002], [0.0150, 0.0255, 0.006], [-0.0050, 0.0262, 0.008], [-0.0300, 0.0254, 0.006], [-0.0505, 0.0248, 0.002], [-0.0505, 0.0190, 0.003]])
static func base_outline() -> Array: return _gr([[-0.0535, -0.0296, 0.0015], [-0.0535, 0.0280, 0.0015], [-0.0625, 0.0288, 0.002], [-0.0625, -0.0316, 0.003], [-0.0580, -0.0320, 0.0015]])
static func grip(k: ArtKit) -> void:
	k.paint(C_BLACK, 0.05, 0.55, BLACK)
	_slab(k, grip_outline(), GW, 0.0062, 0.0, 3)
	# (the panels: raised, stippled)
	k.paint(C_BLACK, 0.0, 0.85, STIPPLE)
	for s: float in [-1.0, 1.0]: _slab(k, panel_outline(), 0.0006, 0.0004, s * (GW - 0.0002))
	# (the back strap's blue, its ridges across; the magazine's base)
	k.paint(C_BLUE, 0.3, 0.45, BLUE)
	_slab(k, strap_outline(), 0.0098, 0.0014, 0.0, 2)
	_slab(k, base_outline(), GW + 0.0010, 0.0018, 0.0, 2)

## the trigger (its pivot at TRIGGER_AT): its blade, its face curved
static func trigger(k: ArtKit) -> void:
	k.paint(C_BLACK, 0.1, 0.45, BLACK)
	RaceArt.side(k, [Vector2(-0.0030, 0.0030), Vector2(-0.0021, -0.0030), Vector2(-0.0024, -0.0075), Vector2(-0.0022, -0.0125), Vector2(-0.0029, -0.0168),
		Vector2(-0.0037, -0.0190), Vector2(-0.0025, -0.0199), Vector2(-0.0004, -0.0185), Vector2(0.0012, -0.0145), Vector2(0.0020, -0.0090),
		Vector2(0.0024, -0.0030), Vector2(0.0030, 0.0030)], 0.0060, 0.0011, 2)

## the dart in its own frame: its point at 0, along +z; its flight's colour c
static func dart(k: ArtKit, c: Color, n := 28) -> void:
	k.at(Vector3.ZERO, Vector3(PI / 2.0, 0, 0))   # (lathe's up: along +z)
	k.paint(C_TIPC, 0.0, 0.55, TIP)
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0007, 0.00015), Vector2(0.0012, 0.0007), Vector2(0.00145, 0.0018), Vector2(0.00150, 0.0060),
		Vector2(0.00158, 0.0105), Vector2(0.00185, 0.0118), Vector2(0.00185, 0.0128)]), maxi(8, n / 2))
	k.paint(C_STEEL, 1.0, 0.16, STEEL)
	k.lathe(PackedVector2Array([Vector2(0.0018, 0.0120), Vector2(0.0030, 0.0140), Vector2(0.0042, 0.0172), Vector2(0.0048, 0.0196), Vector2(0.0050, 0.0215),
		Vector2(0.0049, 0.0228), Vector2(0.0046, 0.0232)]), n)
	var bands := [[0.0232, 0.0410], [0.0424, 0.0602], [0.0616, 0.0745]]
	for i in 3:
		var b: Array = bands[i]
		k.paint(C_STEEL, 1.0, 0.24, KNURL)
		k.lathe(PackedVector2Array([Vector2(0.0046, float(b[0])), Vector2(0.0050, float(b[0]) + 0.0005), Vector2(0.0050, float(b[1]) - 0.0005), Vector2(0.0046, float(b[1]))]), n)
		if i < 2:
			k.paint(C_STEEL, 1.0, 0.18, STEEL)
			k.lathe(PackedVector2Array([Vector2(0.0046, float(b[1])), Vector2(0.0043, float(b[1]) + 0.0004), Vector2(0.0043, float(bands[i + 1][0]) - 0.0004), Vector2(0.0046, float(bands[i + 1][0]))]), n)
	k.paint(C_STEEL, 1.0, 0.16, STEEL)
	k.lathe(PackedVector2Array([Vector2(0.0046, 0.0745), Vector2(0.0049, 0.0752), Vector2(0.0049, 0.0768), Vector2(0.0042, 0.0790), Vector2(0.0031, 0.0828),
		Vector2(0.0024, 0.0850)]), n)
	k.paint(C_SHAFT, 0.2, 0.32, PLAIN)
	k.lathe(PackedVector2Array([Vector2(D_SHAFT_R, 0.0845), Vector2(D_SHAFT_R, D_RING.x)]), maxi(8, n / 3))
	k.paint(C_STEEL.darkened(0.35), 0.9, 0.3, STEEL)
	k.lathe(PackedVector2Array([Vector2(0.0, D_RING.x), Vector2(0.0023, D_RING.x), Vector2(0.0027, D_RING.x + 0.0008), Vector2(0.0027, D_RING.y - 0.0006),
		Vector2(0.0020, D_RING.y), Vector2(0.0, D_RING.y)]), maxi(8, n / 2))
	k.pop()
	flight(k, c)
## the flight: four fins in an X, each striped along its leading edge (black, white, black, white, then its colour)
static func flight(k: ArtKit, c: Color) -> void:
	_fins(k, c, [[0.0, 0.0010, C_STRIPE], [0.0010, 0.0025, C_WHITE], [0.0025, 0.0035, C_STRIPE], [0.0035, 0.0047, C_WHITE], [0.0047, 1.0, c]], true)
## ...its fins: each stripe [from, to (back from the leading edge), its colour]; both faces (each its own way) or one
static func _fins(k: ArtKit, c: Color, stripes: Array, both: bool) -> void:
	var fin := PackedVector2Array([Vector2(D_FLIGHT.x, 0.0010), Vector2(D_FLIGHT.x + 0.0240, D_SPAN), Vector2(D_FLIGHT.y, D_SPAN), Vector2(D_FLIGHT.y, 0.0010)])
	var L0 := fin[0]; var L1 := fin[1]; var ld := (L1 - L0).normalized(); var inn := Vector2(ld.y, -ld.x)
	if inn.dot(fin[3] - L0) < 0.0: inn = -inn
	for q in 4:
		var ph := PI * 0.25 + PI * 0.5 * q; var er := Vector3(cos(ph), sin(ph), 0.0); var nf := Vector3(-sin(ph), cos(ph), 0.0)
		for sd: Array in stripes:
			var poly := _clip(_clip(fin, L0 + inn * float(sd[0]), inn), L0 + inn * float(sd[1]), -inn)
			if poly.size() < 3: continue
			k.paint(sd[2], 0.0, 0.28, FLIGHT)
			var pts := PackedVector3Array()
			for p in poly: pts.push_back(er * p.y + Vector3(0, 0, p.x))
			for f: float in ([1.0, -1.0] if both else [1.0]):
				var ids: Array[int] = []
				for p in pts: ids.push_back(k._v(p + nf * (0.00012 * f if both else 0.0), nf * f))
				for j in range(1, pts.size() - 1): k._tri(ids[0], ids[j], ids[j + 1])   # (each turned to face its own way)
## the dart as the room has it (PistolDarts: on its way, stuck in the walls, lying about), made plainer: its point, its
## barrel (its knurling as darker bands), its shaft and ring, its flight (one face to each fin, a white stripe along its
## leading edge)
static func room_dart(k: ArtKit, c: Color) -> void:
	k.at(Vector3.ZERO, Vector3(PI / 2.0, 0, 0))
	k.paint(C_TIPC, 0.0, 0.55, TIP)
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0012, 0.0007), Vector2(0.0015, 0.0060), Vector2(0.00185, 0.0118), Vector2(0.00185, 0.0128)]), 6)
	k.paint(C_STEEL, 1.0, 0.2, STEEL)
	k.lathe(PackedVector2Array([Vector2(0.0018, 0.0120), Vector2(0.0042, 0.0172), Vector2(0.0050, 0.0215), Vector2(0.0050, 0.0745), Vector2(0.0042, 0.0790),
		Vector2(0.0024, 0.0850)]), 8)
	k.paint(C_STEEL.darkened(0.28), 1.0, 0.3, KNURL)
	for b: Array in [[0.0240, 0.0405], [0.0429, 0.0597], [0.0621, 0.0740]]: k.lathe(PackedVector2Array([Vector2(0.00508, float(b[0])), Vector2(0.00508, float(b[1]))]), 8)
	k.paint(C_SHAFT, 0.2, 0.32, PLAIN)
	k.lathe(PackedVector2Array([Vector2(D_SHAFT_R, 0.0845), Vector2(D_SHAFT_R, D_RING.x)]), 5)
	k.paint(C_STEEL.darkened(0.35), 0.9, 0.3, STEEL)
	k.lathe(PackedVector2Array([Vector2(0.0, D_RING.x), Vector2(0.0027, D_RING.x + 0.0008), Vector2(0.0027, D_RING.y - 0.0006), Vector2(0.0, D_RING.y)]), 6)
	k.pop()
	_fins(k, c, [[0.0, 0.0012, C_STRIPE], [0.0012, 0.0042, C_WHITE], [0.0042, 1.0, c]], false)
## the part of a convex outline on the side of the line through a that n points to
static func _clip(poly: PackedVector2Array, a: Vector2, n: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array(); var m := poly.size()
	for j in m:
		var p := poly[j]; var q := poly[(j + 1) % m]; var dp := (p - a).dot(n); var dq := (q - a).dot(n)
		if dp >= 0.0: out.push_back(p)
		if (dp >= 0.0) != (dq >= 0.0): out.push_back(p + (q - p) * (dp / (dp - dq)))
	return out

## the spring in the cut: L long from the rear block's front (toward the muzzle), its ends closed flat
static func spring(k: ArtKit, L: float) -> void:
	k.paint(C_STEEL, 1.0, 0.22, STEEL)
	var turns := 7.0; var n := int(turns * 22.0); var path := PackedVector3Array(); var R := 0.0094; var w := 0.00095
	for i in n + 1:
		var t := float(i) / n; var a := TAU * turns * t
		var e := 0.5 / turns   # (a half turn closed at each end)
		var z := 0.0
		if t < e: z = w * t / e
		elif t > 1.0 - e: z = L - w * (1.0 - t) / e
		else: z = w + (L - 2.0 * w) * (t - e) / (1.0 - 2.0 * e)
		path.push_back(Vector3(cos(a) * R, sin(a) * R, -z))
	k.tube(path, w, 8, true)

# ---------------- the materials ----------------
## black plastic (satin: a fine grain, its edges catching the light), brushed aluminium (its brushing along the slide), the
## blue (anodised: a fine sparkle), the dart's knurling (two crossing sets of grooves, each little diamond catching the light
## its own way), the grip's stippling, the sights' green (lit), the glove's leather, skin, the dark inside, the muzzle's
## mouth (dark deeper in), the shaft's holes and the frame's front hole, the flights (glossy film, a glitter in it), steel,
## the point's soft plastic; lit by the place's own light with a soft studio in its reflections. In your hands: it marks its
## pixels as the rest of the gun's (MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
varying vec3 opos; varying vec3 onrm; varying vec3 ovd;
%s
const vec3 S_TOP = vec3(0.86, 0.84, 0.8); const vec3 S_MID = vec3(0.34, 0.31, 0.28); const vec3 S_BOT = vec3(0.06, 0.055, 0.05);
const float BORE_Y = %.5f; const float MUZZLE_Z = %.5f; const float BORE_R = %.5f; const float SHAFT_R = %.5f; const vec2 LOW_HOLE = vec2(%.5f, %.5f);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
float panel(vec3 d, vec3 P, float w, float soft) {
	float dist = length(P); vec3 n = P / dist; float c = dot(d, n);
	if (c <= 0.0) return 0.0;
	vec3 z = -n; vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), z)); vec3 y = cross(z, x); vec3 h = d * (dist / c) - P; float e = soft * dist;
	return (1.0 - smoothstep(w * 0.5 - e, w * 0.5 + e, abs(dot(h, x)))) * (1.0 - smoothstep(w * 0.2 - e, w * 0.2 + e, abs(dot(h, y))));
}
vec3 studio(vec3 d, float r) {
	float soft = 0.02 + r * 0.35; vec3 c = sky(d);
	c = mix(c, vec3(1.25), panel(d, vec3(5.0, 6.0, 2.0), 6.0, soft));
	c = mix(c, vec3(1.1, 0.95, 0.75), panel(d, vec3(-6.0, 4.0, -3.0), 4.0, soft));
	c = mix(c, vec3(1.15), panel(d, vec3(0.0, 8.0, -6.0), 8.0, soft));
	c = mix(c, vec3(0.62, 0.78, 1.0), panel(d, vec3(3.0, -2.0, 7.0), 5.0, soft));
	return c;
}
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec4 tri(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
// a round hole in a flat face: p across the face from its middle, vp how far the eye's ray goes across for each metre it goes
// in, rh its radius: how deep the ray is when it meets the hole's wall
float hole_depth(vec2 p, vec2 vp, float rh) {
	float a = max(dot(vp, vp), 1e-6); float b = dot(p, vp); float c = dot(p, p) - rh * rh;
	return (-b + sqrt(max(b * b - a * c, 0.0))) / a;
}
// a hole in a face across z (its middle c, radius rh): how much of it is here (0..1) and how dark it is in there; the rim lit
vec2 hole(vec2 c, float rh, float fall) {
	vec3 vd = normalize(ovd); float cv = max(abs(vd.z), 0.12); vec2 q = opos.xy - c; float d = length(q);
	float ha = max(fwidth(d), 0.00003); float inside = 1.0 - smoothstep(rh - ha, rh + ha, d);
	float t = hole_depth(q, vd.xy / cv, rh);
	return vec2(inside, exp(-t / fall));
}
void vertex() {
	opos = VERTEX; onrm = NORMAL;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ovd = transpose(mat3(MODEL_MATRIX)) * (wp - INV_VIEW_MATRIX[3].xyz);   // (the eye's ray in the mesh's own frame: its rotation's transpose undoes it)
}
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec4 nz = tri(opos * 16.0, onrm); vec4 fz = tri(opos * vec3(70.0, 70.0, 22.0), onrm);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	vec3 n = NORMAL; vec3 glow = vec3(0.0); float occ = 1.0;   // (occ: how much of the room's light and its shine reach here)
	if (pat == 1 || pat == 10 || pat == 11) {   // black plastic: satin, a fine grain, its edges catching the light
		float st = tri(opos * 420.0, onrm).r;
		base *= (0.92 + 0.14 * nz.b) * (1.0 + (st - 0.5) * 0.3 * near_k);
		rough = clamp(rough + (st - 0.5) * 0.16 + (nz.g - 0.5) * 0.1, 0.22, 0.95);
		base = mix(base, base * 2.4 + vec3(0.012), edge * 0.55);
		if (pat == 10) {   // the muzzle's bore (made, not drawn): darker the deeper in, its rim lit
			float dep = opos.z - MUZZLE_Z; float rr = length(opos.xy - vec2(0.0, BORE_Y));
			if (rr < BORE_R + 0.0004 && dep > 0.0003) { float kd = exp(-dep / 0.005); base *= mix(0.08, 0.9, kd); rough = mix(0.9, rough, kd); occ = mix(0.02, 0.8, kd); }
		} else if (pat == 11 && abs(onrm.z) > 0.7) {   // the shaft's hole; the frame's front hole
			vec2 h = hole(vec2(0.0, BORE_Y), SHAFT_R, 0.002);
			if (opos.z < MUZZLE_Z + 0.01) { vec2 h2 = hole(vec2(0.0, BORE_Y + LOW_HOLE.x), LOW_HOLE.y, 0.003); if (h2.x > h.x) h = h2; }
			base = mix(base, base * 0.6 * h.y, h.x); rough = mix(rough, 0.75, h.x);
		}
	} else if (pat == 2) {   // brushed aluminium: its brushing along the slide, its edges bright
		float br = texture(noise_tex, vec2(opos.z * 2.5 + 0.13, (opos.y + opos.x) * 230.0)).b;
		float br2 = texture(noise_tex, vec2(opos.z * 9.0 + 0.61, (opos.y + opos.x) * 900.0)).r;
		base *= 0.9 + 0.16 * br * near_k + 0.06 * nz.g;
		rough = clamp(rough + (br - 0.5) * 0.14 + (br2 - 0.5) * 0.1 * near_k, 0.12, 0.8);
		base = mix(base, min(base * 1.18, vec3(1.0)), edge * 0.6);
	} else if (pat == 3) {   // the blue: anodised, a fine sparkle
		float st = tri(opos * 520.0, onrm).r; float sp = tri(opos * 1100.0 + 0.5, onrm).g;
		base *= (0.92 + 0.14 * nz.b) * (1.0 + (st - 0.5) * 0.22 * near_k);
		rough = clamp(rough + (st - 0.5) * 0.18 + (sp - 0.5) * 0.12, 0.2, 0.9);
		base = mix(base, base * 1.6 + vec3(0.0, 0.01, 0.04), edge * 0.5);
	} else if (pat == 4) {   // the knurling: diamonds between two crossing sets of grooves (in the dart's own frame)
		float ang = atan(opos.y, opos.x); float s = ang / 6.28318 * 36.0; float t = opos.z / 0.00105;
		float a1 = fract(s + t); float a2 = fract(s - t);
		float v = min(min(a1, 1.0 - a1), min(a2, 1.0 - a2));
		vec3 ax = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz); vec3 ar = normalize(cross(ax, n));
		vec3 d1 = normalize(ar * 1.5 + ax); vec3 d2 = normalize(ar * 1.5 - ax); float kk = 0.6 * near_k;
		n = normalize(n + (d1 * sign(a1 - 0.5) + d2 * sign(a2 - 0.5)) * kk);
		float g = smoothstep(0.0, 0.14, v);
		base *= mix(0.32, 1.0, g); rough = mix(0.6, rough, g);
	} else if (pat == 5) {   // the stippling: little bumps each turned its own way
		vec4 st = tri(opos * 700.0, onrm); vec4 st2 = tri(opos * 1500.0 + 0.3, onrm);
		n = normalize(n + (vec3(st.r, st.b, st2.g) - 0.5) * 0.9 * near_k);
		base *= (0.85 + 0.3 * st.g) * (1.0 - smoothstep(0.6, 0.8, st2.r) * 0.4 * near_k);
		rough = clamp(rough + (st.a - 0.5) * 0.2, 0.5, 1.0);
	} else if (pat == 6) {   // the sights' green: lit from within
		glow += base * 1.6; rough = 0.25;
	} else if (pat == 7) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 8) {   // skin (a nail: extra)
		base *= 0.92 + 0.14 * nz.b + 0.06 * fz.g * near_k;
		base = mix(base, base * vec3(1.08, 0.9, 0.88), smoothstep(0.55, 0.8, nz.r) * 0.45);
		if (extra > 0.5) { rough = 0.26; base *= 1.04; }
	} else if (pat == 9) {   // the dark inside
		base *= 0.8 + 0.4 * nz.b; rough = 0.85;
	} else if (pat == 12) {   // a flight: glossy film, a glitter in it, the light through it at its edges
		float gl = tri(opos * 2600.0, onrm).g;
		base *= 0.92 + 0.1 * nz.b;
		glow += base * (0.10 + 0.5 * smoothstep(0.82, 0.95, gl) * near_k);
		rough = clamp(rough + (fz.r - 0.5) * 0.1, 0.12, 0.6);
	} else if (pat == 13) {   // steel: polished
		base *= 0.96 + 0.06 * fz.b; rough = clamp(rough + (fz.g - 0.5) * 0.06, 0.06, 0.5);
	} else if (pat == 14) {   // the point's soft plastic
		base *= 0.9 + 0.15 * fz.b; rough = clamp(rough + (fz.r - 0.5) * 0.15, 0.3, 0.9);
	}
	NORMAL = n;
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = 0.5 * occ;
	vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = max(mix(vec3(0.04), base, metal), vec3(0.06));
	vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) * occ + glow);
}
"""
static var _sh: Shader = null
static func mat() -> ShaderMaterial:
	if _sh == null:
		_sh = Shader.new()
		_sh.code = SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND, Gfx.ALBEDO_GLSL, BORE_Y, MUZZLE_Z, BORE_R, SHAFT_R, LOW_HOLE.x, LOW_HOLE.y]
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.9)
	return m

# ---------------- your hands ----------------
## a point in the grip's own frame (NerfArt's: across it, up along it, back across it) in the toy's: your right hand is
## NerfArt's, round a grip leant as its is
static func _g(v: Vector3) -> Vector3: return NerfArt._g(v)
const G_UP := Vector3(0.0, 0.9553365, -0.2955202)   # (up the grip: cos, -sin of G_LEAN)
const ELBOW := Vector3(-0.30, -0.44, 0.04)   # your left elbow: low on the left (NerfArt's)
## your left hand round your right, as the film holds it with both: its palm on the grip's left over your right fingers'
## tips, its four fingers round their front (the first up under the trigger guard) and back along the grip's right, its
## thumb forward along the frame's left under your right one; the wrist, the cuff and the sleeve down to the left
static func left_support(k: ArtKit) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	var band: Array = []
	for q: Array in [[Vector3(-0.0470, -0.006, 0.024), 0.022, 0.056], [Vector3(-0.0480, -0.001, 0.008), 0.024, 0.070], [Vector3(-0.0470, 0.002, -0.010), 0.024, 0.078],
			[Vector3(-0.0440, 0.003, -0.026), 0.022, 0.078]]:
		band.push_back([_g(q[0]), q[1], q[2]])
	CapArt._band(k, band, G_UP, 2.6, Vector2(0.8, 0.5))
	for q: Array in [[0.0300, 1.0], [0.0110, 1.04], [-0.0075, 0.98], [-0.0245, 0.86]]:
		var y: float = q[0]; var s: float = q[1]; var pts: Array = []; var rs: Array = []
		for p: Vector3 in [Vector3(-0.0440, y, -0.024), Vector3(-0.0435, y, -0.044), Vector3(-0.0315, y, -0.0565), Vector3(-0.0120, y, -0.0600), Vector3(0.0060, y, -0.0575),
				Vector3(0.0190, y, -0.0500)]: pts.push_back(_g(p))
		for r: float in [0.0100, 0.0097, 0.0094, 0.0090, 0.0087, 0.0082]: rs.push_back(r * minf(s, 1.0))
		if s < 0.9: pts.pop_back(); rs.pop_back()   # (the little finger shorter)
		CapArt._finger(k, pts, rs, 0.42, _g(Vector3(-0.012, y, -0.036)))
	CapArt._finger(k, [Vector3(-0.0420, 0.0000, 0.006), Vector3(-0.0345, 0.0035, -0.016), Vector3(-0.0285, 0.0045, -0.038), Vector3(-0.0255, 0.0050, -0.058)],
		[0.0128, 0.0118, 0.0110, 0.0099], 0.30, Vector3(0.0, 0.006, -0.030))
	var w0 := _g(Vector3(-0.054, -0.014, 0.040)); var d := (ELBOW - w0).normalized()
	CapArt._arm(k, [w0, w0 + d * 0.035, w0 + d * 0.07], [w0 + d * 0.068, w0 + d * 0.09], [w0 + d * 0.092, w0 + d * 0.2, w0 + d * 0.31], Vector3(-1.0, 0.2, 0.0).normalized())

# ---------------- the pistol in your hands ----------------
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(); g.set_meta("mat", art)
	BottleArt._mi(g, "dg_body", body, art, "body")
	BottleArt._mi(g, "dg_trigger", trigger, art, "trigger").position = TRIGGER_AT
	var S := Node3D.new(); S.name = "spring"; S.position = p3(CUT.y, 0.0); g.add_child(S)
	BottleArt._mi(S, "dg_spring%d" % (SPRINGS.size() - 1), func(k: ArtKit) -> void: spring(k, SPRINGS[SPRINGS.size() - 1]), art, "coil").set_meta("i", SPRINGS.size() - 1)
	var D := Node3D.new(); D.name = "dart"; D.position = DART_AT; g.add_child(D)
	for i in FLIGHTS.size(): BottleArt._mi(D, "dg_dart%d" % i, func(k: ArtKit) -> void: dart(k, FLIGHTS[i]), art, "d%d" % i).visible = i == 0
	BottleArt._mi(g, "nf_rhand", NerfArt.right_hand, art, "rhand"); BottleArt._mi(g, "nf_rindex", NerfArt.right_index, art, "rindex").position = INDEX_AT
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	BottleArt._mi(H, "dg_lsupport", left_support, art, "grip")
	BottleArt._mi(H, "cg_lpinch", CapArt.left_pinch, art, "pinch").set_meta("no_clear", true)
	pose(g, -1.0, 12.0, 12.0, 9.0)
	return g

## 0 before a, 1 after b, eased between
static func _k(f: float, a: float, b: float) -> float: return BottleArt._ease((f - a) / (b - a))
# a shot (s: the seconds since it): the trigger back, the spring's snap, the dart gone out of the muzzle, the next one slid
# home behind it
const S_SNAP := Vector2(0.0, 0.025)   # the spring's front end snapped back toward the rear block
const S_BACK := 0.10                  # ...and out again (a little past, and back)
const S_NEXT := Vector2(0.045, 0.10)  # the next dart slid the last of its way home
const NEXT_IN := 0.030                # (from this far back)
# a reload (f, 0..1 of RELOAD): the pistol turned on your wrist (hold), its back toward your left hand, which lets go of your
# right, brings the next dart up by its flight, sets its point in the hole at the slide's back, slides it home, and goes back
const RELOAD := 1.1                     # a reload's seconds (Weapons pistol's)
const R_SINK := Vector2(0.02, 0.10)     # a dart still in it sinks down out of sight (the next goes in its place)
const R_LET := Vector2(0.02, 0.16)      # your left hand off your right, down and away to the left
const R_BRING := Vector2(0.20, 0.38)    # up with the next dart, pinched by its flight, its point to the hole at the slide's back
const R_IN := 0.38                      # its point in (the sound)
const R_PUSH := Vector2(0.40, 0.64)     # slid home
const R_HOME := 0.64                    # home, the spring taking it (the sound)
const R_OFF := Vector2(0.67, 0.79)      # your hand off its flight, down and away
const R_BACK := Vector2(0.80, 0.96)     # back round your right
const HOLE_U := LEN + 0.004             # (where its point waits at the hole, a little behind it)
const IN_U := LEN - 0.008               # ...in it
const LET_AT := Vector3(-0.045, 0.0, 0.0)   # your left hand's hold (it turns about there as it lets go)
const LET_TO := Vector3(-0.09, -0.20, 0.08); const LET_ROT := Vector3(0.45, 0.35, 0.65)   # ...where it goes, and how it turns
const BRING_FROM := Vector3(-0.14, -0.22, 0.08); const BRING_ROT := Vector3(-0.5, 0.55, 0.35)   # where the next dart comes from (out of sight below, as you see it), how it is turned
const OFF_TO := Vector3(-0.05, -0.24, 0.12)   # ...where your hand goes off its flight (as you see it)
const ARM := Vector3(-0.42, -0.60, 0.68)      # your left forearm's way from the pinch, back to you (as you see it: left, down, toward you)
## a way as you see it (x right, y up, toward you) in the pistol's own frame while it is turned for a reload (hold's TURN)
static func _seen(v: Vector3) -> Vector3: return Basis.from_euler(TURN).inverse() * v

## your left hand letting go of your right (u 0: round it, 1: gone down out of the way), turning about its hold
static func _let_go(u: float) -> Transform3D:
	var b := Basis.from_euler(LET_ROT * u); return Transform3D(b, LET_AT - b * LET_AT + LET_TO * u)
## the next dart's place (its point at the origin, along +z) as a reload goes: brought up, its point set in the hole, slid home
static func next_xf(f: float) -> Transform3D:
	var hole := Transform3D(Basis.IDENTITY, p3(HOLE_U, 0.0))
	if f < R_BRING.y:
		var u := _k(f, R_BRING.x, R_BRING.y); var off := Transform3D(Basis.from_euler(BRING_ROT), hole.origin + _seen(BRING_FROM))
		return off.interpolate_with(hole, u)
	if f < R_PUSH.x: return Transform3D(Basis.IDENTITY, p3(lerpf(HOLE_U, IN_U, _k(f, R_IN, R_PUSH.x)), 0.0))
	return Transform3D(Basis.IDENTITY, p3(lerpf(IN_U, LOAD_U, _k(f, R_PUSH.x, R_PUSH.y)), 0.0))
## your left hand pinching a dart's flight (CapArt.left_pinch: the pinch at its origin, its fingers along -z, the thumb on
## +y, the first finger on -y) from behind and below on its left: its thumb on the lower left fin's upper face, its first
## finger under it, the forearm back down toward you (ARM) (dart: the dart's place)
const PINCH_AT := Vector3(-0.0085, -0.0085, 0.2470)   # (in the dart's frame: half way out along its lower left fin)
static func _pinch(dart: Transform3D) -> Transform3D:
	var arm := _seen(ARM).normalized(); var th := dart.basis * Vector3(-1.0, 1.0, 0.0); th = (th - arm * th.dot(arm)).normalized()
	return Transform3D(Basis(th.cross(arm), th, arm), dart * PINCH_AT)
## ...and leaving it (u 0: on it, 1: gone down out of the way)
static func _pinch_off(dart: Transform3D, u: float) -> Transform3D:
	var at := _pinch(dart); var off := Transform3D(Basis.from_euler(Vector3(0.5, 0.2, -0.6)) * at.basis, at.origin + _seen(OFF_TO))
	return at.interpolate_with(off, u)
## your left hand as a reload goes (f): ["grip" or "pinch", its place]
static func left_hand(f: float) -> Array:
	if f < R_LET.x or f >= R_BACK.y: return ["grip", Transform3D.IDENTITY]
	if f < R_LET.y: return ["grip", _let_go(_k(f, R_LET.x, R_LET.y))]
	if f < R_BRING.x: return ["pinch", _pinch_off(next_xf(R_BRING.x), 1.0)]   # (out of sight below, with the next dart)
	if f < R_OFF.x: return ["pinch", _pinch(next_xf(f))]
	if f < R_BACK.x: return ["pinch", _pinch_off(next_xf(1.0), _k(f, R_OFF.x, R_OFF.y))]
	return ["grip", _let_go(1.0 - _k(f, R_BACK.x, R_BACK.y))]

## how long the spring is s seconds after a shot (its full length, the cut's, snapped back short and out again)
static func spring_len(s: float) -> float:
	var full: float = SPRINGS[SPRINGS.size() - 1]; var lo: float = SPRINGS[0]
	if s < S_SNAP.y: return lerpf(full, lo, _k(s, S_SNAP.x, S_SNAP.y))
	if s < S_BACK: var u := (s - S_SNAP.y) / (S_BACK - S_SNAP.y); return lerpf(lo, full, BottleArt._ease(u)) + 0.002 * sin(u * PI)   # (a little past)
	return full
static func _spring(g: Node3D, L: float) -> int:
	var best := 0
	for i in SPRINGS.size():
		if absf(float(SPRINGS[i]) - L) < absf(float(SPRINGS[best]) - L): best = i
	var mi: MeshInstance3D = g.get_node("spring/coil")
	if int(mi.get_meta("i", -1)) != best:
		mi.mesh = M4Art.built("dg_spring%d" % best, func(k: ArtKit) -> void: spring(k, SPRINGS[best])); mi.set_meta("i", best)
	return best

## how it looks now: f how far a reload has got (-1: not reloading), mag the darts left (of _max_mag), s the seconds since the
## last shot (it goes on counting through a reload). Each dart's flight the other colour from the one before it (the shots
## it has seen counted: each took a dart out of it, however many came between two looks). Returns what it shows, for the
## checks: {trigger (its turn), spring (its length), dart (the dart seen in it, or being loaded), col (its flight's
## colour: 0 blue, 1 red), dart_u (where its point is, back from the muzzle's face), hand (your left: "grip" or "pinch"),
## shots (counted)}
static func pose(g: Node3D, f: float, mag: float, _max_mag: float, s: float) -> Dictionary:
	var n: int = int(g.get_meta("shots", 0)); var m0: float = float(g.get_meta("mag", mag))
	if f < 0.0 and mag < m0: n += roundi(m0 - mag)   # (shots since the last look)
	g.set_meta("shots", n); g.set_meta("mag", mag)
	var col := n % 2
	var trig := TRIGGER_PULL * (1.0 - BottleArt._ease((s - 0.06) / 0.05)) if f < 0.0 and s < 0.3 else 0.0
	(g.get_node("trigger") as Node3D).rotation.x = trig
	var I: Node3D = g.get_node("rindex"); I.basis = Basis.from_euler(Vector3(0.0, -0.14 * trig, 0.0)); I.position = INDEX_AT
	var L := spring_len(s)
	if f >= 0.0:   # (as a reload goes: taken back as the dart goes home, and out again)
		L = lerpf(float(SPRINGS[SPRINGS.size() - 1]), float(SPRINGS[0]), _k(f, R_HOME - 0.03, R_HOME)) if f < R_HOME else spring_len(S_SNAP.y + (f - R_HOME) * RELOAD)
	_spring(g, L)
	# the dart: in it (the next slid home after a shot, if there is one); as a reload goes, the one left in it sunk out of
	# sight and the next brought and slid home
	var D: Node3D = g.get_node("dart"); var seen := mag > 0.0; var xf := Transform3D(Basis.IDENTITY, DART_AT)
	if f < 0.0:
		if s < S_NEXT.y:
			seen = seen and s >= S_NEXT.x
			xf.origin.z += NEXT_IN * (1.0 - _k(s, S_NEXT.x, S_NEXT.y))
	elif f < R_BRING.x:
		seen = seen and f < R_SINK.y; xf.origin.y -= 0.03 * _k(f, R_SINK.x, R_SINK.y)
	else: seen = true; xf = next_xf(f)
	D.visible = seen; D.transform = xf
	for i in FLIGHTS.size(): (D.get_node("d%d" % i) as Node3D).visible = i == col
	# your left hand
	var hd := left_hand(f) if f >= 0.0 else ["grip", Transform3D.IDENTITY]
	var H: Node3D = g.get_node("lhand")
	(H.get_node("grip") as Node3D).visible = hd[0] == "grip"; (H.get_node("pinch") as Node3D).visible = hd[0] == "pinch"
	(H.get_node(str(hd[0])) as Node3D).transform = hd[1]
	return {"trigger": trig, "spring": L, "dart": seen, "col": col, "dart_u": xf.origin.z - MUZZLE_Z, "hand": hd[0], "shots": n}

## the breath of air out of the muzzle at each shot (the film's puff): a little white, blown out ahead and gone (GunSmoke,
## in the view: xf the pistol's place there)
static func smoke(g: Node3D, s: float, _dt: float, sm: GunSmoke, xf: Transform3D) -> void:
	var prev: float = g.get_meta("smoke_s", 9.0); g.set_meta("smoke_s", s)
	if s >= prev: return
	var r := RandomNumberGenerator.new(); r.seed = int(g.get_meta("shots", 0)) * 7919 + 17
	sm.emit(xf * (EXIT + Vector3(0.0, 0.0, -0.004)), xf.basis * Vector3(r.randf_range(-0.05, 0.05), r.randf_range(0.03, 0.08), -r.randf_range(0.55, 0.8)), 0.6, 0.018, 0.13, 0.5, "", 0.4)
	sm.emit(xf * (EXIT + Vector3(0.0, 0.002, -0.010)), xf.basis * Vector3(r.randf_range(-0.04, 0.04), r.randf_range(0.05, 0.10), -r.randf_range(0.22, 0.36)), 0.85, 0.012, 0.09, 0.35, "", 0.5)

## how the pistol turns in your right hand as it reloads (main adds it to the gun's place): [its move, its turn]: brought up
## and out before you, turned on its side, its muzzle away to your right and up a little, its top rolled toward you, so its
## back is toward your left hand and the dart (as long as the pistol) has room to go in from behind it; a jolt as the dart
## goes home
const TURN := Vector3(0.10, -1.12, -0.18)
const TURN_POS := Vector3(0.02, 0.08, -0.08)
static func hold(f: float) -> Array:
	if f < 0.0: return [Vector3.ZERO, Vector3.ZERO]
	var m := _k(f, 0.0, 0.18) * (1.0 - _k(f, 0.80, 0.97)); var home := sin(clampf((f - R_HOME) / 0.06, 0.0, 1.0) * PI)
	return [TURN_POS * m + Vector3(0.0, -0.004 * home, 0.0), TURN * m + Vector3(-0.03 * home, 0.0, 0.0)]
