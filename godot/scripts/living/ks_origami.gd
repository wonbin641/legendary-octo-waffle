class_name KsOrigami
extends KsBase
## 종이학 (1.90.0, the owner's guide §6.6). Paper cranes 2.4 m across the wings, folded as a real one is: every face of it flat
## (the bird base's diamond of a body, its neck and tail standing up out of it in a V, its head reverse-folded down at the
## neck's end, its wings each two facets either side of a crease), so each fold catches its own light. Paper is seen from both
## sides. A flock's colour: sky 9fd3f0, pink f6b3c8, gold foil e7c35a, or white with indigo fish scales (uroko). Its wings beat
## on hinges at their folds: the wing on the body's ridge, its outer half on the fold line, half a beat behind.
## Six to a flock: they fly together (apart SEP, the same way, together, each to its place in the ring or the V). They circle
## 10 m over your head; then three fold their wings (a rustle) and three gold lines stand in the air at you, and they come
## down one on each of the bar's three beats, 14 each. Keep moving: a crane that misses drives its beak into the floor or the
## furniture and flaps there, stuck, for 2 bars. One shot downs one. Fire: a flame's hit is x4 and lights it, and a burning
## crane lights any crane within 2.5 m. Water: soaked, it cannot fly: it drops and hops after you at 1.5 m/s till it is dry.
## Twelve of them hang among the garland of a thousand cranes in the first window, a quarter of their size, and come off their
## threads when you come within 16 m, swelling to their size as they go; the other two flocks sit on the TV and on shelf N.
## Broken, it unfolds into a square of coloured paper (white underneath) that falls like a leaf, swinging and turning, and
## lies on the floor for 30 s; burnt, it curls up black from its edges and goes to ash.

const FLOCK := 6
const SEP := 2.0; const ALIGN := 0.6; const COHERE := 0.35; const SEEK := 0.9   # the boids' weights (SEP: also how near two come, m)
const AVOID_AIRSHIP := 7.0            # the airship is a moving sphere r 7 round its envelope: steer out of it
const CRUISE := 7.5                   # m/s, in a ring over you or a V between the FLIGHT places (ToyLiving.FLIGHT)
const DIVE := 22.0                    # m/s
const DIVE_HIT := 14.0
const STUCK_BARS := 2                 # a missed dive leaves its beak in the floor or the furniture: it flaps, stuck
const FIRE_MULT := 4.0                # a flame's hit (and it is lit: Enemies.ignite)
const WATER_X := 0.05                 # the water gun soaks it rather than tears it
const PARTS := [{"id": "body", "o": Vector3(0, 0.4, 0), "r": 0.9, "mult": 1.0, "weak": false}]
const COLS := ["9fd3f0", "f6b3c8", "e7c35a", "f4f1e8"]
const GOLD_FOIL := "e7c35a"
const WHITE_PAPER := "f4f1e8"         # (its fish scales indigo)
const INDIGO := "263f80"
const WAKE_R := 16.0                  # a flock sitting (or hanging) takes off when you come this near (along the floor)...
const CIRCLE_H := 10.0                # ...and circles this far over your eyes...
const CIRCLE_R := 6.0                 # ...this wide...
const CIRCLE_W := 0.55                # ...turning this fast (rad/s)
const SPREAD := 2.5                   # between two in the V
const WET_SLOW := 1.5                 # m/s on the ground, soaked...
const DRY_AT := 1.0                   # ...till its wet (ToyBreak.WET_T: 7 s) is down to this: 6 s
const HANG_S := 0.25                  # the garland's: a quarter of their size on the thread...
const SWELL_T := 1.2                  # ...their size in this long as they go
const FIRE_SPREAD := 2.5
const VOLLEY_REST := 3.0              # bars after a flock's last strike before its next volley
const CEIL_Y := 41.0                  # the flight's top (the beams 43.4, the ceiling 46)
const ROOM := 64.0                    # it keeps this far in from the walls (|x|, |z|)
const NOSE := 0.95                    # its nose ahead of its body's middle (its neck's bend): what goes in
const NOSE_R := 0.5                   # ...and how near you it strikes you (_touches): it goes so that this reaches you on its beat
const SHEET := 3.0                    # broken: the square it unfolds to...
const LEAF_T := 30.0                  # ...lying this long on the floor
const LEAF_FALL := 1.4; const LEAF_W := 2.6; const LEAF_A := 1.2; const LEAF_TILT := 0.5   # (falling: m/s, its swing's rad/s and reach, its tilt)
const ASH_T := 1.4
const STRAND_X := -69.25              # (LivingArt.crane_strands: the threads before the first window's glass)
const UP := {"garland": Vector3(-58, 31, -30), "tv": Vector3(0, 30, -58), "shelf_n": Vector3(56, 34, -44)}   # where each flock gathers, off

# the crane in its body's frame (its middle, +z forward): the body's diamond...
const B_FRONT := Vector3(0.0, 0.10, 0.40); const B_MID := Vector3(0.0, 0.16, 0.0); const B_BACK := Vector3(0.0, 0.10, -0.40)
const B_SIDE := Vector3(0.21, -0.06, 0.0); const B_KEEL := Vector3(0.0, -0.40, 0.0)
const B_NECK := Vector3(0.0, -0.20, 0.30); const B_TAIL := Vector3(0.0, -0.20, -0.30)
# ...its neck (from inside the body up to the bend), its head folded down from there, its tail
const N_IN := Vector3(0.0, 0.12, 0.22); const NECK_BEND := Vector3(0.0, 0.68, 0.954); const NECK_PERP := Vector3(0.0, -0.694, 0.72)
const HEAD_TIP := Vector3(0.0, 0.5446, 1.2217)
const T_IN := Vector3(0.0, 0.12, -0.22); const TAIL_TIP := Vector3(0.0, 0.85, -1.10)
# a wing in its hinge's frame (the right one; the left mirrored): its root along the ridge, the crease to its tip, the fold
# line at x 0.58 (its outer half's hinge: W_O)
const W_RF := Vector3(0.0, 0.0, 0.34); const W_RB := Vector3(0.0, 0.0, -0.32); const W_RC := Vector3(0.0, 0.05, 0.01)
const W_PF := Vector3(0.58, 0.0, 0.0648); const W_PB := Vector3(0.58, 0.0, -0.2708); const W_PC := Vector3(0.58, 0.0254, -0.103)
const W_TIP := Vector3(1.18, 0.0, -0.22); const W_O := Vector3(0.58, 0.0, -0.103)

static var _busy := -99.0             # one volley in the room at a time: none begins before this
static var _hung: Array = []          # (the garland's places taken)

# ---------------- its shape ----------------
## its paper: [colour, metal, rough, pattern, fish scales]: matte paper, or the gold flock's foil
static func _paper(col: String) -> Array:
	if col == GOLD_FOIL: return [Color(col), 0.85, 0.3, ArtKit.WORN, false]
	return [Color(col), 0.0, 0.82, ArtKit.PLAIN, col == WHITE_PAPER]

## a flat face of folded paper: one triangle (the two-sided material shows its back; side: turned that way, for a sheet with
## a back of its own), its shade a little off the paper's (each facet its own tone: the folds read even in flat light)
static func _f(k: ArtKit, P: Array, a: Vector3, b: Vector3, c: Vector3, shade: float, side := Vector3.ZERO) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-12: return
	n = n.normalized()
	if side != Vector3.ZERO and n.dot(side) < 0.0: n = -n
	var col: Color = P[0]
	k.paint(col.darkened(shade) if shade >= 0.0 else col.lightened(-shade), float(P[1]), float(P[2]), int(P[3]))
	var i0 := k._v(a, n); var i1 := k._v(b, n); var i2 := k._v(c, n); k._tri(i0, i1, i2)
	if bool(P[4]): _scales(k, a, b, c, n, side == Vector3.ZERO)

## the white paper's indigo fish scales (uroko) on a face: its upright triangles of a lattice over it, each a little smaller
## than its cell, standing off the paper on both its sides (both: a crane's; a sheet's top only)
static func _scales(k: ArtKit, a: Vector3, b: Vector3, c: Vector3, n: Vector3, both: bool) -> void:
	var m := maxf(maxf(a.distance_to(b), b.distance_to(c)), c.distance_to(a))
	var N := clampi(int(round(m / 0.16)), 2, 10)
	var u := (b - a) / N; var w := (c - a) / N
	k.paint(INDIGO, 0.0, 0.7)
	for sd: float in ([1.0, -1.0] if both else [1.0]):
		var off := n * 0.008 * sd; var nn := n * sd
		for i in N:
			for j in N - i:
				var p0 := a + u * i + w * j; var ce := p0 + (u + w) / 3.0
				var i0 := k._v(ce + (p0 - ce) * 0.72 + off, nn); var i1 := k._v(ce + (p0 + u - ce) * 0.72 + off, nn); var i2 := k._v(ce + (p0 + w - ce) * 0.72 + off, nn)
				k._tri(i0, i1, i2)

## its body (both sides of the diamond, round the side's swell), its neck and head, its tail
static func _body_mesh(k: ArtKit, col: String) -> void:
	var P := _paper(col)
	for s: float in [1.0, -1.0]:
		var S := B_SIDE * Vector3(s, 1.0, 1.0); var dk := 0.0 if s > 0.0 else 0.035
		_f(k, P, S, B_FRONT, B_MID, 0.0 + dk); _f(k, P, S, B_MID, B_BACK, 0.05 + dk); _f(k, P, S, B_BACK, B_TAIL, 0.1 + dk)
		_f(k, P, S, B_TAIL, B_KEEL, 0.16 + dk); _f(k, P, S, B_KEEL, B_NECK, 0.12 + dk); _f(k, P, S, B_NECK, B_FRONT, 0.04 + dk)
		var o := Vector3(0.03 * s, 0.0, 0.0)   # (the neck's and the tail's open edge: two layers a little apart)
		_f(k, P, N_IN + o, B_NECK, NECK_BEND + NECK_PERP * 0.03, 0.06 + dk)
		_f(k, P, N_IN + o, NECK_BEND + NECK_PERP * 0.03, NECK_BEND - NECK_PERP * 0.03 + o * 0.35, 0.1 + dk)
		_f(k, P, NECK_BEND - NECK_PERP * 0.03 + Vector3(0.012 * s, 0.0, 0.0), NECK_BEND + NECK_PERP * 0.03, HEAD_TIP, 0.02 + dk)
		_f(k, P, T_IN + o, B_TAIL, TAIL_TIP, 0.08 + dk)

## a wing (s: 1 right, -1 left): its inner half (two facets either side of its crease) or its outer half (from its fold)
static func _wing_mesh(k: ArtKit, col: String, s: float, outer: bool) -> void:
	var P := _paper(col); var X := Vector3(s, 1.0, 1.0); var dk := 0.0 if s > 0.0 else 0.03
	if not outer:
		_f(k, P, W_RF * X, W_PF * X, W_PC * X, 0.0 + dk); _f(k, P, W_RF * X, W_PC * X, W_RC * X, 0.03 + dk)
		_f(k, P, W_RC * X, W_PC * X, W_PB * X, 0.09 + dk); _f(k, P, W_RC * X, W_PB * X, W_RB * X, 0.12 + dk)
	else:
		var o := W_O * X
		_f(k, P, W_PF * X - o, W_TIP * X - o, W_PC * X - o, 0.02 + dk); _f(k, P, W_PC * X - o, W_TIP * X - o, W_PB * X - o, 0.11 + dk)

## broken: the square it was folded from, its creases still in it (sixteen facets of the bird base's folds), coloured on top
## and white underneath (each side a face of its own: one-sided, so no two draw over each other)
static func _sheet(k: ArtKit, col: String) -> void:
	var P := _paper(col); var back := [Color(WHITE_PAPER), 0.0, 0.85, ArtKit.PLAIN, false]; var h := SHEET * 0.5
	var E: Array = []; var C: Array = []; var D: Array = []
	for i in 4:
		var a := PI * 0.5 * i; var b := a + PI * 0.25
		E.push_back(Vector3(cos(a) * h, 0.05, -sin(a) * h))
		C.push_back(Vector3(cos(b) * h * 1.41421, -0.03, -sin(b) * h * 1.41421))
		D.push_back(Vector3(cos(b) * h * 0.7071, 0.015, -sin(b) * h * 0.7071))
	var dn := Vector3(0.0, -0.004, 0.0)
	for i in 4:
		var e0: Vector3 = E[i]; var e1: Vector3 = E[(i + 1) % 4]; var c: Vector3 = C[i]; var d: Vector3 = D[i]
		var tris := [[Vector3.ZERO, e0, d, 0.0], [d, e0, c, 0.08], [Vector3.ZERO, d, e1, 0.05], [d, c, e1, 0.12]]
		for tr: Array in tris:
			var a: Vector3 = tr[0]; var b: Vector3 = tr[1]; var q: Vector3 = tr[2]
			_f(k, P, a, b, q, float(tr[3]) + 0.015 * i, Vector3.UP)
			_f(k, back, a + dn, b + dn, q + dn, float(tr[3]) * 0.5, Vector3.DOWN)

## the looks warm() makes ahead: each flock's colour
static func variants() -> Array:
	var out: Array = []
	for c: String in COLS: out.push_back({"col": c})
	return out
## no far mesh: a crane is small, and it is never far in one pose
static func far_key(_e: Enemies.Foe) -> String: return ""
## the square each colour unfolds to, made ahead
static func extras() -> void:
	for c: String in COLS:
		for l in 3: KeepsakeArt.mesh("crane_sheet|" + c, func(a: ArtKit) -> void: _sheet(a, c), l)

## its joints: its body on a root (its pitch and its bank), each wing on its hinge at the ridge, its outer half on the fold
static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var col := str(opts.get("col", COLS[0]))
	e.parts = PARTS.duplicate(true); e.fly = true; e.eye_h = 0.9; e.muzzle = Vector3(0.0, 0.95, 1.2)
	k.air = true    # (a coin's burst passes it by)
	k.poof = true   # (paper: no thud when it falls, Enemies.kill)
	k.paper = col
	var root := KeepsakeArt.joint(e.g, Vector3(0.0, 0.4, 0.0)); k.root = root
	KeepsakeArt.part(e, root, "crane_body|" + col, func(a: ArtKit) -> void: _body_mesh(a, col), Transform3D.IDENTITY, true)
	var js: Array = []
	for s: float in [1.0, -1.0]:
		var side := "r" if s > 0.0 else "l"
		var w := KeepsakeArt.joint(root, Vector3(0.02 * s, 0.10, 0.0))
		KeepsakeArt.part(e, w, "crane_w%s|%s" % [side, col], func(a: ArtKit) -> void: _wing_mesh(a, col, s, false), Transform3D.IDENTITY, true)
		var w2 := KeepsakeArt.joint(w, W_O * Vector3(s, 1.0, 1.0))
		KeepsakeArt.part(e, w2, "crane_w%s2|%s" % [side, col], func(a: ArtKit) -> void: _wing_mesh(a, col, s, true), Transform3D.IDENTITY, true)
		js.push_back(w); js.push_back(w2)
	k.wr = js[0]; k.wr2 = js[1]; k.wl = js[2]; k.wl2 = js[3]
	var id := int(k.get("id", 0))
	k.cst = "perch"; k.fv = Vector3.ZERO; k.ph = float(id) * 1.37; k.ct = float(id) * 0.71; k.flap = 0.0; k.fold = 0.0; k.tilt = 0.0; k.roll = 0.0
	k.slot = int(opts.get("slot", 0)); k.fl = int(opts.get("fl", -1)); k.go_t = INF; k.sw = 1.0; k.hang = false; k.yaw0 = 0.0
	k.av = Vector3.ZERO; k.av_t = 0.012 * (id % 10); k.gy = -1.0; k.lit = false; k.jit = Vector3.ZERO; k.jit_t = 0.0; k.hop_t = 0.0
	_wings(k, 0.18, 0.04, 0.0)

## its wings: a (each lifted about its hinge), b (the outer half about the fold), sweep (back, folding them)
static func _wings(k: Dictionary, a: float, b: float, sweep: float) -> void:
	(k.wr as Node3D).rotation = Vector3(0.0, sweep, a); (k.wl as Node3D).rotation = Vector3(0.0, -sweep, -a)
	(k.wr2 as Node3D).rotation = Vector3(0.0, 0.0, b); (k.wl2 as Node3D).rotation = Vector3(0.0, 0.0, -b)

static func stuff(e: Enemies.Foe, _part: Dictionary) -> Array: return ["paper", Color(str(e.k.get("paper", WHITE_PAPER)))]

# ---------------- where they start ----------------
## a flock of six at its place (LivingFoes.PLACE): hanging among the garland's cranes (each between two of a thread's, apart
## from the others), along the TV's top, or along shelf N's crown (clear of the zip line's post)
static func flock(_t: ToyFoes, put: Callable, anchor: String, col: String) -> void:
	if LivingFoes.flocks.is_empty(): _busy = -99.0; _hung.clear()
	var fi := LivingFoes.flocks.size(); var R := LivingFoes.rng; var spots: Array = []
	match anchor:
		"garland":
			for c: Vector3 in _strand_spots(FLOCK): spots.push_back([c - Vector3(0.0, 0.4 * HANG_S, 0.0), R.randf_range(0.0, TAU), true])
		"tv":
			for i in FLOCK:
				var x := -7.5 + 3.0 * i; var s := LivingFoes.spot(Vector3(x, float(ToyLiving.TV[5]), -69.6), 0.3)
				spots.push_back([Vector3(x, float(s.y), -69.6), R.randf_range(-0.35, 0.35), false])
		_:
			for z: float in [-57.0, -50.0, -46.0, -40.0, -36.0, -32.0]:   # (clear of the crown's notch over the last flight, z -55.2 .. -51.6)
				var s := LivingFoes.spot(Vector3(66.6, ToyLiving.CROWN_Y, z), 0.3)
				spots.push_back([Vector3(66.6, float(s.y), z), -PI * 0.5 + R.randf_range(-0.35, 0.35), false])
	var birds: Array = []
	for i in spots.size():
		var at: Vector3 = spots[i][0]; var hang: bool = spots[i][2]
		var e: Enemies.Foe = put.call("origami", {"x": at.x, "z": at.z, "y": at.y}, {"yaw": float(spots[i][1]), "col": col, "fl": fi, "slot": i, "scale": HANG_S if hang else 1.0})
		if e == null: continue
		e.k.home = e.pos; e.k.hang = hang; e.k.yaw0 = e.yaw; e.k.sw = 0.0 if hang else 1.0
		birds.push_back(e)
	LivingFoes.flocks.push_back({"birds": birds, "col": col, "anchor": anchor, "st": "perch", "t": 0.0, "ang": R.randf() * TAU, "dir": 1.0 if fi % 2 == 0 else -1.0,
		"c": Vector3.ZERO, "next": 0.0, "lost": 0.0, "node": "", "node_at": Vector3.ZERO, "up": UP.get(anchor, Vector3(0, 30, 0)),
		"lift": [0.0, 2.6, 1.3, -1.3][fi % 4], "rad": CIRCLE_R * [1.0, 1.3, 0.8, 1.15][fi % 4]})   # (two flocks over you: each its own ring)

## places on the garland's threads between two of their cranes, none nearer another than 2.6 m (the room's gap, 6.12)
static func _strand_spots(n: int) -> Array:
	var A := ToyLiving.WINDOW_A; var top := ToyLiving.GLASS_TOP + 0.4; var R := LivingFoes.rng; var out: Array = []; var tries := 0
	while out.size() < n and tries < 600:
		tries += 1
		var j := R.randi_range(0, 8); var cnt := 17 + int(LivingArt._h(j, 5.0) * 4.0); var i := R.randi_range(2, cnt - 3)
		var z := lerpf(float(A[1]) + 4.0, float(A[3]) - 4.0, j / 8.0) + (LivingArt._h(j, 3.0) - 0.5) * 0.5
		var c := Vector3(STRAND_X, top - 0.62 - 0.72 * (i + 0.5), z); var ok := true
		for q: Vector3 in _hung:
			if q.distance_to(c) < 2.6: ok = false; break
		if ok: _hung.push_back(c); out.push_back(c)
	return out

# ---------------- what it sees, what a hit does ----------------
static func _flock_of(e: Enemies.Foe) -> Dictionary:
	var i := int(e.k.get("fl", -1))
	return LivingFoes.flocks[i] if i >= 0 and i < LivingFoes.flocks.size() else {}

## sitting or hanging, a crane sees you only within WAKE_R (along the floor); in the air, as any toy
static func sees(_t: ToyFoes, e: Enemies.Foe, dist: float) -> bool:
	var f := _flock_of(e)
	if f.is_empty() or str(f.st) == "perch": return dist < WAKE_R and (e.los or dist < LivingFoes.SEE_NEAR)
	return LivingFoes.sees(e, dist)

## a hit it lives through (water, a burn's tick): its flock is up
static func hurt(t: ToyFoes, e: Enemies.Foe) -> void:
	var f := _flock_of(e)
	if not f.is_empty() and str(f.st) == "perch": _rouse(t, f)

## broken: out of its flock (and the flock up, if it sat)
static func gone(t: ToyFoes, e: Enemies.Foe) -> void:
	var f := _flock_of(e)
	if f.is_empty(): return
	(f.birds as Array).erase(e)
	if str(f.st) == "perch": _rouse(t, f)

## one shot downs it; a flame x4 (and it is lit); the water gun soaks it (its drop: ToyBreak.wet, flocks_tick) rather than tears it
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, part: Dictionary, cause: String) -> float:
	if cause == "flame": return dmg * FIRE_MULT
	if cause == "shotgun": return dmg * WATER_X
	if not part.is_empty(): return maxf(dmg, e.hp + 1.0)
	return dmg

## (its own turn does nothing: the flocks fly together, all of them each frame, in flocks_tick)
static func act(_t: ToyFoes, _e: Enemies.Foe, _dt: float, _dist: float, _to: Vector2, _face_yaw: float) -> void: pass
static func pose(_t: ToyFoes, _e: Enemies.Foe, _dt: float) -> void: pass

# ---------------- the flocks, each frame (LivingFoes.tick) ----------------
static func flocks_tick(t: ToyFoes, dt: float) -> void:
	if t.player == null or LivingFoes.flocks.is_empty(): return
	var now := WaltzClock.game_t; var all: Array = []
	for f: Dictionary in LivingFoes.flocks:
		for e: Enemies.Foe in f.birds:
			if e.alive: all.push_back(e)
	for f: Dictionary in LivingFoes.flocks:
		if (f.birds as Array).is_empty(): continue
		var led := t.en.crew != null and t.en.crew.lead(f.birds)   # (협동: they go for a friend, all of them)
		_brain(t, f, dt, now)
		for e: Enemies.Foe in (f.birds as Array).duplicate():
			if not e.alive: continue
			if led and not t.en.crew.turned: t.en.crew.lead(f.birds)
			if t.en.unseen(): t.en.wind.turn(e)
			_bird(t, f, e, dt, now)
		if led: t.en.crew.back()
	_apart(all)
	_fire(t, all)

## no two flying nearer each other than SEP (the guide's 6.6), flock or not: their steering keeps them apart, and this makes sure
## of it after they have all moved (each pair pushed apart half and half, a hair past SEP, over again till none is near)
static func _apart(all: Array) -> void:
	var fl: Array = []
	for e: Enemies.Foe in all:
		if e.alive and str(e.k.cst) == "fly": fl.push_back(e)
	for it in 8:
		var moved := false
		for i in fl.size():
			var a: Enemies.Foe = fl[i]
			for j in range(i + 1, fl.size()):
				var b: Enemies.Foe = fl[j]; var d := a.pos - b.pos; var l := d.length()
				if l >= SEP or l < 0.0001: continue
				var push := d / l * (SEP + 0.002 - l) * 0.5; a.pos += push; b.pos -= push; moved = true
		if not moved: break

## a flock's mind: sitting till woken; up off its perch and gathering; in a ring over you, a volley when its turn comes; or,
## with you out of sight (or under the console or the coffee table), off in a V from place to place till it sees you again
static func _brain(t: ToyFoes, f: Dictionary, dt: float, now: float) -> void:
	var p := t.player; var st := str(f.st)
	f.t = float(f.t) + dt
	if st == "perch":
		for e: Enemies.Foe in f.birds:
			if e.alive and e.alert: _rouse(t, f); return
		return
	var seen := false
	for e: Enemies.Foe in f.birds:
		if e.alive and e.los: seen = true; break
	f.lost = 0.0 if seen else float(f.lost) + dt
	var hid := ToyLiving.under_cover(p.pos) or p.hp <= 0.0
	match st:
		"up":
			if float(f.t) > 2.4: _go(f, "hunt", now)
		"hunt":
			f.ang = fmod(float(f.ang) + CIRCLE_W * float(f.dir) * dt, TAU)
			f.c = _circle_c(p)
			if hid or float(f.lost) > 6.0: _go(f, "roam", now); _next_node(f)
			elif now >= float(f.next) and now >= _busy and seen and float(f.t) > 1.5: _volley(t, f, now)
		"roam":
			var lead := _leader(f)
			if lead != null and lead.pos.distance_to(f.node_at as Vector3) < 5.0: _next_node(f)
			if not hid and float(f.lost) < 0.5 and float(f.t) > 2.0: _go(f, "hunt", now)

static func _go(f: Dictionary, st: String, now: float) -> void:
	f.st = st; f.t = 0.0
	if st == "hunt": f.next = maxf(float(f.next), now + 1.5 * WaltzClock.BAR)

## woken: this flock (and the other on the same place: the garland's twelve go together) off its perch, one after another
static func _rouse(t: ToyFoes, f: Dictionary) -> void:
	var now := WaltzClock.game_t
	for g: Dictionary in LivingFoes.flocks:
		if (not is_same(g, f) and str(g.anchor) != str(f.anchor)) or str(g.st) != "perch": continue
		g.st = "up"; g.t = 0.0
		for e: Enemies.Foe in g.birds:
			if not e.alive: continue
			e.k.go_t = now + 0.15 + float(e.k.slot) * 0.2 + LivingFoes.rng.randf() * 0.12
			LivingFoes.wake(t, e)

## the ring's middle: over your eyes (under the room's top), in from the walls
static func _circle_c(p: Player) -> Vector3:
	var L := ROOM - CIRCLE_R
	return Vector3(clampf(p.pos.x, -L, L), clampf(p.pos.y + Player.EYE + CIRCLE_H, 6.0, CEIL_Y - 1.0), clampf(p.pos.z, -L, L))

## the next place to fly to: one of the four FLIGHT places nearest it (not where it is)
static func _next_node(f: Dictionary) -> void:
	var c := _centre(f); var names: Array = ToyLiving.FLIGHT.keys()
	names.sort_custom(func(a, b) -> bool: return (ToyLiving.FLIGHT[a] as Vector3).distance_squared_to(c) < (ToyLiving.FLIGHT[b] as Vector3).distance_squared_to(c))
	var pick: Array = []
	for nm in names:
		if str(nm) != str(f.node) and (ToyLiving.FLIGHT[nm] as Vector3).distance_to(c) > 8.0: pick.push_back(nm)
		if pick.size() >= 4: break
	if pick.is_empty(): pick = names
	f.node = str(pick[LivingFoes.rng.randi() % pick.size()])
	var at: Vector3 = ToyLiving.FLIGHT[f.node]
	f.node_at = Vector3(clampf(at.x, -ROOM, ROOM), clampf(at.y, 6.0, CEIL_Y - 1.0), clampf(at.z, -ROOM, ROOM))

static func _centre(f: Dictionary) -> Vector3:
	var c := Vector3.ZERO; var n := 0
	for e: Enemies.Foe in f.birds:
		if e.alive: c += e.pos; n += 1
	return c / n if n > 0 else Vector3.ZERO

## the V's head: the first of them in the air
static func _leader(f: Dictionary) -> Enemies.Foe:
	var best: Enemies.Foe = null
	for e: Enemies.Foe in f.birds:
		if e.alive and str(e.k.cst) == "fly" and (best == null or int(e.k.slot) < int(best.k.slot)): best = e
	return best
static func _rank(f: Dictionary, e: Enemies.Foe) -> int:
	var r := 0
	for o: Enemies.Foe in f.birds:
		if o != e and o.alive and str(o.k.cst) == "fly" and int(o.k.slot) < int(e.k.slot): r += 1
	return r

## its place in its flock now: off its perch (gathering), on the ring over you, or behind its leader in the V
static func _target(f: Dictionary, e: Enemies.Foe) -> Vector3:
	var i := int(e.k.slot)
	match str(f.st):
		"up": return (f.up as Vector3) + Vector3(cos(i * 1.047) * 3.0, i * 0.45, sin(i * 1.047) * 3.0)
		"hunt":
			var a := float(f.ang) + TAU * i / float(f.get("n", FLOCK)); var rr := float(f.rad)
			return (f.c as Vector3) + Vector3(cos(a) * rr, float(f.lift) + 0.8 * sin(float(f.ang) * 2.0 + i * 1.7), sin(a) * rr)
		"roam":
			var lead := _leader(f)
			if lead == null or lead == e: return f.node_at
			var r := _rank(f, e); var fw: Vector3 = lead.k.fv; fw.y = 0.0
			fw = fw.normalized() if fw.length() > 0.5 else Vector3(sin(lead.yaw), 0.0, cos(lead.yaw))
			var rt := Vector3(fw.z, 0.0, -fw.x); var row := float((r + 1) / 2); var sd := 1.0 if r % 2 == 1 else -1.0
			return lead.pos + (-fw * SPREAD + rt * sd * SPREAD) * row + Vector3(0.0, 0.35 * row, 0.0)
	return e.pos
## ...and how its place moves (the ring's turn), so it keeps up rather than trails
static func _target_v(f: Dictionary, e: Enemies.Foe) -> Vector3:
	if str(f.st) != "hunt": return Vector3.ZERO
	var a := float(f.ang) + TAU * int(e.k.slot) / float(f.get("n", FLOCK))
	return Vector3(-sin(a), 0.0, cos(a)) * float(f.rad) * CIRCLE_W * float(f.dir)

## a volley: three of those flying (the nearest you) fold their wings; a gold line stands from each to you; they come down on
## the bar's three beats in turn (the first a whole bar off at least: the warning's least is 0.75). One volley in the room at
## a time; this flock's next VOLLEY_REST bars after its last
static func _volley(t: ToyFoes, f: Dictionary, now: float) -> void:
	var p := t.player; var pool: Array = []
	if t.en.crew != null and not t.en.crew.keeps(f.birds[0]): f.next = now + 0.3; return   # (협동: which of them, and when, by the copy that keeps them)
	for e: Enemies.Foe in f.birds:
		if e.alive and str(e.k.cst) == "fly" and float(e.k.sw) >= 1.0 and e.burn_t <= 0.0 and float(e.k.get("wet", 0.0)) <= 0.0: pool.push_back(e)
	if pool.is_empty(): f.next = now + WaltzClock.BAR; return
	pool.sort_custom(func(a: Enemies.Foe, b: Enemies.Foe) -> bool: return a.pos.distance_squared_to(p.pos) < b.pos.distance_squared_to(p.pos))
	var n := mini(3, pool.size()); var far := 0.0
	for j in n: far = maxf(far, _body(pool[j]).distance_to(LivingFoes.you()))
	var s0 := WaltzClock.strike_at(0, maxf(WaltzClock.BAR, far / DIVE + 0.35))
	for j in n: _arm(pool[j], s0 + j * WaltzClock.BEAT, now)
	var last := s0 + (n - 1) * WaltzClock.BEAT
	f.next = last + VOLLEY_REST * WaltzClock.BAR; _busy = last + 0.5
	LivingFx.sfx_near("toy_crane_rustle", _body(pool[0]), 1.0, 0.05, 0.92)

static func _arm(e: Enemies.Foe, strike: float, now: float) -> void:
	var k := e.k; LivingFoes.cancel(e)
	k.verb = "dive"; k.strike = strike; k.vt = 0.0; k.cst = "aim"
	k.tel = LivingFx.telegraph(_body(e), 0.9, strike - now, "line", LivingFoes.you())
	var co = LivingFoes.shared(); if co != null: co.armed(e, strike - now)

# ---------------- each crane ----------------
static func _body(e: Enemies.Foe) -> Vector3: return e.pos + Vector3(0.0, 0.4 * e.scale, 0.0)
static func _set_body(e: Enemies.Foe, b: Vector3) -> void: e.pos = b - Vector3(0.0, 0.4 * e.scale, 0.0)
static func _size(e: Enemies.Foe, s: float) -> void:
	e.scale = s; e.R = 0.9 * s; e.H = 0.8 * s; e.g.scale = Vector3.ONE * s

static func _bird(t: ToyFoes, f: Dictionary, e: Enemies.Foe, dt: float, now: float) -> void:
	var k := e.k; k.ct = float(k.ct) + dt
	var st := str(k.cst)
	if float(k.get("wet", 0.0)) > DRY_AT and st != "fall" and st != "hop":   # soaked: down it goes
		LivingFoes.cancel(e)
		if st == "perch" and str(f.st) == "perch": _rouse(t, f)
		k.cst = "fall"; st = "fall"; k.fold = 0.0; k.air = true
		if st == "perch" and bool(k.hang): k.fv = Vector3(0.6, 0.0, 0.0)
		LivingFx.sfx_near("toy_crane_soak", _body(e), 0.8, 0.08)
	elif st == "aim" and e.burn_t > 0.0:   # alight, it forgets you
		LivingFoes.cancel(e); k.cst = "fly"; st = "fly"
	match st:
		"perch": _perch(e, f, now)
		"fly": _fly(t, f, e, dt)
		"aim": _aim(e, dt, now)
		"dive": _dive(t, e, dt)
		"stuck": _stuck(t, e, now)
		"fall": _fall(e, dt)
		"hop": _hop(t, e, dt)
	_pose(e, dt)

## sitting (or hanging on its thread, turning slowly on it) till its turn to go comes
static func _perch(e: Enemies.Foe, f: Dictionary, now: float) -> void:
	var k := e.k; e.vel = Vector3.ZERO
	if str(f.st) != "perch" and now >= float(k.go_t):
		k.cst = "fly"; k.flap = 1.0; k.av_t = 0.0
		k.fv = Vector3(1.2, -1.2, 0.0) if bool(k.hang) else Vector3(sin(e.yaw) * 2.0, 2.8, cos(e.yaw) * 2.0)
		LivingFx.sfx_near("toy_crane_rustle", _body(e), 0.7, 0.08)
		return
	e.pos = k.home
	if bool(k.hang): e.yaw = float(k.yaw0) + 0.2 * sin(float(k.ct) * 0.45)

## flying with its flock: to its place, apart from the rest (SEP), with them (ALIGN, COHERE), round the airship, the walls,
## the beams and the furniture; banking into its turns, its nose up climbing and down gliding
static func _fly(t: ToyFoes, f: Dictionary, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var v: Vector3 = k.fv
	if e.vel.length_squared() > 0.0001: v += e.vel; e.vel = Vector3.ZERO   # (a blast's push)
	var tgt := _target(f, e); var gap := tgt - e.pos
	var want := gap * (1.2 * SEEK) + _target_v(f, e)
	var n := 0; var cen := Vector3.ZERO; var av := Vector3.ZERO
	for o: Enemies.Foe in f.birds:
		if o == e or not o.alive or str(o.k.cst) != "fly": continue
		var d := e.pos - o.pos; var l := d.length()
		if l < SEP * 1.6 and l > 0.001:
			want += d / l * (SEP * 1.6 - l) * SEP * 2.0
			if l < SEP: e.pos += d / l * (SEP - l) * 0.5   # (never nearer than SEP)
		cen += o.pos; av += (o.k.fv as Vector3); n += 1
	if n > 0: want += (cen / n - e.pos) * (COHERE * 0.25) + (av / n - v) * (ALIGN * 0.5)
	for g: Dictionary in LivingFoes.flocks:   # (another flock's: only kept apart)
		if is_same(g, f): continue
		for o: Enemies.Foe in g.birds:
			if not o.alive: continue
			var d := e.pos - o.pos; var l := d.length()
			if l < SEP * 1.6 and l > 0.001: want += d / l * (SEP * 1.6 - l) * SEP * 2.0
	want += _avoid(t, e, v, dt)
	if e.burn_t > 0.0:   # alight: all over the place
		k.jit_t = float(k.jit_t) - dt
		if float(k.jit_t) <= 0.0:
			var R := LivingFoes.rng; k.jit_t = 0.25; k.jit = Vector3(R.randf_range(-1, 1), R.randf_range(-0.4, 1), R.randf_range(-1, 1)).normalized() * 6.0
		want += k.jit as Vector3
	var top := CRUISE * LivingFoes.quick(e) * (1.35 if (e.burn_t > 0.0 or gap.length() > 12.0) else 1.0)
	want = want.limit_length(top)
	v = v.lerp(want, 1.0 - exp(-2.6 * dt))
	e.pos += v * dt; k.fv = v
	_keep_in(e)
	if float(k.sw) < 1.0:   # (the garland's: to its size, off its thread)
		k.sw = minf(1.0, float(k.sw) + dt / SWELL_T); _size(e, lerpf(HANG_S, 1.0, smoothstep(0.0, 1.0, float(k.sw))))
	_face(e, v, dt)
	var fl := 0.75
	if v.y > 1.2 or v.length() < 2.5: fl = 1.0
	elif v.y < -1.6: fl = 0.12
	k.flap = lerpf(float(k.flap), fl, 1.0 - exp(-3.0 * dt)); k.fold = maxf(0.0, float(k.fold) - 2.0 * dt)

## turned along its way, banked into its turns, its nose up or down as it climbs or glides
static func _face(e: Enemies.Foe, v: Vector3, dt: float) -> void:
	var k := e.k; var h := Vector2(v.x, v.z).length(); var oy := e.yaw
	if h > 0.4: e.yaw = lerp_angle(e.yaw, atan2(v.x, v.z), 1.0 - exp(-4.0 * dt))
	var yr := wrapf(e.yaw - oy, -PI, PI) / maxf(dt, 0.001)
	k.roll = lerpf(float(k.roll), clampf(-yr * 0.35, -0.75, 0.75), 1.0 - exp(-5.0 * dt))
	k.tilt = lerpf(float(k.tilt), clampf(atan2(-v.y, maxf(h, 0.5)) * 0.8, -0.7, 0.9), 1.0 - exp(-5.0 * dt))

## what it steers away from: the walls and the room's top, the airship, and (looked for along its way a few times a second)
## whatever is ahead of it; the floor under it
static func _avoid(t: ToyFoes, e: Enemies.Foe, v: Vector3, dt: float) -> Vector3:
	var k := e.k; var p := e.pos; var out := Vector3.ZERO; var L := ROOM - 4.0
	if p.x > L: out.x -= (p.x - L) * 2.5
	elif p.x < -L: out.x += (-L - p.x) * 2.5
	if p.z > L: out.z -= (p.z - L) * 2.5
	elif p.z < -L: out.z += (-L - p.z) * 2.5
	if p.y > CEIL_Y - 3.0: out.y -= (p.y - (CEIL_Y - 3.0)) * 2.5
	var room := t.world.toy as ToyLiving if t.world != null else null
	if room != null and not room.train.is_empty() and not (room.train.cars as Array).is_empty():
		var c: Vector3 = room.train.cars[0].pos; var A := Vector3(c.x, ToyLiving.ENVELOPE_Y, c.z)
		var d := _body(e) - A; var l := d.length()
		if l < AVOID_AIRSHIP + 3.0: out += d / maxf(l, 0.01) * (AVOID_AIRSHIP + 3.0 - l) * 2.5
	k.av_t = float(k.av_t) - dt
	if float(k.av_t) <= 0.0:
		k.av_t = 0.12; k.gy = Phys.ground_at(p.x, p.y + 0.2, p.z, 0.5); k.av = Vector3.ZERO
		var sp := v.length()
		if sp > 0.5:
			var dd := v / sp; var look := 2.5 + sp * 0.6
			if Phys.raycast_static(_body(e), dd, look): k.av = Phys.rh_n * (9.0 * (1.0 - Phys.rh_t / look) + 2.0) + Vector3(0.0, 1.5, 0.0)
	out += k.av as Vector3
	if p.y < float(k.gy) + 2.0: out.y += (float(k.gy) + 2.0 - p.y) * 3.0
	return out

static func _keep_in(e: Enemies.Foe) -> void:
	var L := ToyLiving.HALF - 0.7
	e.pos = Vector3(clampf(e.pos.x, -L, L), clampf(e.pos.y, float(e.k.gy) + 0.3, CEIL_Y + 1.5), clampf(e.pos.z, -L, L))

## its volley's turn: it hangs in the air, rearing a little, its wings folding up; its gold line follows you till it goes, so
## that its nose reaches where you were on its beat
static func _aim(e: Enemies.Foe, dt: float, now: float) -> void:
	var k := e.k; var you := LivingFoes.you()
	var v: Vector3 = k.fv; v = v.lerp(Vector3(0.0, 0.5, 0.0), 1.0 - exp(-3.5 * dt)); e.pos += v * dt; k.fv = v; e.vel = Vector3.ZERO
	_keep_in(e)
	k.fold = minf(1.0, float(k.fold) + dt / 0.35); k.flap = maxf(0.0, float(k.flap) - 3.0 * dt)
	var body := _body(e); var to := you - body
	e.yaw = lerp_angle(e.yaw, atan2(to.x, to.z), 1.0 - exp(-6.0 * dt))
	k.tilt = lerpf(float(k.tilt), atan2(-to.y, Vector2(to.x, to.z).length()) * 0.55, 1.0 - exp(-4.0 * dt)); k.roll = float(k.roll) * exp(-5.0 * dt)
	LivingFx.tel_move(int(k.tel), body, you)
	var go := float(k.strike) - maxf(to.length() - NOSE * e.scale - Player.R - NOSE_R, 0.0) / DIVE
	if now >= go: _launch(e, body, you, now - go)

## down it comes, straight at where you were: where it goes in if it misses is found now (the first thing on its way). `late`:
## how long after its time to go this frame is (under a frame): its first step makes that up, so its nose is on its beat
static func _launch(e: Enemies.Foe, body: Vector3, you: Vector3, late := 0.0, again := false) -> void:
	var k := e.k; var d := you - body; d = d.normalized() if d.length() > 0.01 else Vector3.DOWN
	k.cst = "dive"; k.ddir = d; k.d0 = body; k.drun = 0.0; k.dlate = DIVE * maxf(late, 0.0); k.dhit = false; k.fold = 1.0; k.flap = 0.0; k.trail = 0.0
	var far := 90.0
	if Phys.raycast_static(body, d, far): far = Phys.rh_t
	k.dlen = maxf(far - NOSE * e.scale, 0.3)
	LivingFx.tel_move(int(k.tel), body, you)
	if again: return   # (협동: on its way already, and now along the line it takes on its keeper's copy)
	LivingFx.sfx_near("toy_crane_dive", body, 1.0, 0.03)
	var co = LivingFoes.shared(); if co != null: co.dived(e, body, you)

static func _dive(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var d: Vector3 = k.ddir; var d0: Vector3 = k.d0; var p := t.en.body(); e.vel = Vector3.ZERO
	var r0 := float(k.drun); var r1 := minf(r0 + DIVE * dt + float(k.get("dlate", 0.0)), float(k.dlen)); k.dlate = 0.0
	if not bool(k.dhit) and p.hp > 0.0:   # its nose along this frame's way: you in reach of it?
		var n := maxi(1, ceili((r1 - r0) / 0.35))
		for i in n:
			var r := lerpf(r0, r1, float(i + 1) / n); var nose := d0 + d * (r + NOSE * e.scale)
			if _touches(p, nose, NOSE_R):
				k.dhit = true; _set_body(e, d0 + d * r)
				t.en.here(); LivingFoes.hit_you(e, DIVE_HIT, nose - d * 1.5, 2.0); LivingFoes.thud(nose, 0.07, 5.0)
				LivingFx.sfx_near("toy_lv_hit_paper", nose, 1.0, 0.03, 0.85)
				LivingFoes.done(e, 0.0)   # (its line flashes on its beat by itself)
				k.cst = "fly"; k.fv = Vector3(d.x * 3.0, 7.5, d.z * 3.0); k.flap = 1.0
				return
	k.drun = r1; _set_body(e, d0 + d * r1)
	if Vector2(d.x, d.z).length() > 0.02: e.yaw = atan2(d.x, d.z)
	k.tilt = atan2(-d.y, Vector2(d.x, d.z).length()); k.roll = 0.0
	k.trail = float(k.trail) + dt
	if e.g.visible and float(k.trail) > 0.03:   # (a faint white streak behind it)
		k.trail = 0.0; t.brk.bit(_body(e) - d * 0.8 * e.scale, Color(1.0, 1.0, 1.0, 0.45), 0.22, -d * 2.0, 0.07, 0.0, 0.0, true, 1.5)
	if r1 >= float(k.dlen) - 0.0001: _stick(t, e)

static func _touches(p: Player, at: Vector3, r: float) -> bool:
	var y := clampf(at.y, p.pos.y + Player.R, p.pos.y + Player.HEIGHT - Player.R)
	return at.distance_to(Vector3(p.pos.x, y, p.pos.z)) < Player.R + r

## missed: its beak in the floor (or a cushion, a shelf), flapping there STUCK_BARS bars
static func _stick(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var d: Vector3 = k.ddir
	k.cst = "stuck"; k.unstick = WaltzClock.game_t + STUCK_BARS * WaltzClock.BAR; k.flap = 1.0
	LivingFoes.done(e, 0.0)
	var nose := _body(e) + d * NOSE * e.scale
	LivingFx.sfx_near("toy_lv_hit_paper", nose, 0.9, 0.03, 0.75)
	if t.brk.on(): LivingBreak.chips(t.brk, nose, -d, "paper", Color(str(k.paper)), false, 20.0)
	LivingFoes.thud(nose, 0.03, 6.0)

static func _stuck(t: ToyFoes, e: Enemies.Foe, now: float) -> void:
	var k := e.k; e.vel = Vector3.ZERO
	k.flap = 1.0; k.fold = 0.0; k.roll = 0.12 * sin(float(k.ct) * 23.0)
	if now >= float(k.unstick):   # free: back out and up
		var d: Vector3 = k.ddir
		k.cst = "fly"; k.fv = -d * 3.0 + Vector3(0.0, 5.0, 0.0); k.av_t = 0.0
		LivingFx.sfx_near("toy_crane_rustle", _body(e), 0.7, 0.08, 1.1)
		if t.brk.on(): LivingBreak.chips(t.brk, _body(e) + d * NOSE * e.scale, -d, "paper", Color(str(k.paper)), false, 10.0)

## soaked: it falls (too heavy to fly), its wings hanging
static func _fall(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var v: Vector3 = k.fv; var y0 := e.pos.y
	v.y = maxf(v.y - 14.0 * dt, -15.0); v.x *= exp(-1.2 * dt); v.z *= exp(-1.2 * dt)
	e.pos += v * dt; k.fv = v
	var L := ToyLiving.HALF - 0.7; e.pos.x = clampf(e.pos.x, -L, L); e.pos.z = clampf(e.pos.z, -L, L)
	var g := Phys.ground_at(e.pos.x, y0 + 0.1, e.pos.z, 0.35 * e.scale + 0.1)
	if e.pos.y <= g:
		e.pos.y = g; k.cst = "hop"; k.hop_t = 0.4; e.vy = 0.0; e.vel = Vector3.ZERO; k.fv = Vector3.ZERO; k.air = false
		LivingFx.sfx_near("toy_crane_soak", e.pos, 0.55, 0.1, 0.85)
	k.tilt = lerpf(float(k.tilt), 0.5, 1.0 - exp(-3.0 * dt)); k.roll = 0.3 * sin(float(k.ct) * 7.0); k.flap = 0.2; k.fold = 0.0

## on the ground, wet: hopping after you at WET_SLOW till it is dry, then up again
static func _hop(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var p := t.player
	if float(k.get("wet", 0.0)) <= DRY_AT:
		k.cst = "fly"; k.fv = Vector3(0.0, 4.5, 0.0); k.flap = 1.0; e.vy = 0.0; k.air = true; k.av_t = 0.0
		LivingFx.sfx_near("toy_crane_rustle", _body(e), 0.6, 0.08); return
	var to := Vector2(p.pos.x - e.pos.x, p.pos.z - e.pos.z)
	if to.length() > 0.2: e.yaw = lerp_angle(e.yaw, atan2(to.x, to.y), 1.0 - exp(-3.0 * dt))
	var fw := Vector2(sin(e.yaw), cos(e.yaw)) * (WET_SLOW * LivingFoes.quick(e) if to.length() > 1.6 else 0.0)
	k.hop_t = float(k.hop_t) - dt
	if float(k.hop_t) <= 0.0 and e.vy == 0.0: k.hop_t = 0.5 + LivingFoes.rng.randf() * 0.2; e.vy = 2.2; e.pos.y += 0.01   # (where it is: the game's numbers, L-33)
	LivingFoes.ground(e, fw.x, fw.y, dt)
	k.tilt = lerpf(float(k.tilt), -0.15 if e.vy > 0.0 else 0.1, 1.0 - exp(-8.0 * dt)); k.roll = float(k.roll) * exp(-4.0 * dt)
	k.flap = 0.25 if e.vy != 0.0 else 0.0; k.fold = 0.0

## its wings and its body as its state has them: beating (the outer halves half a beat behind), gliding, folding up to come
## down, hanging wet, or at rest (a little up, now and then a stir)
static func _pose(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var st := str(k.cst)
	var fr := 1.45 + 0.6 * float(k.flap)
	if st == "stuck": fr = 3.6
	if e.burn_t > 0.0: fr *= 1.6
	k.ph = fmod(float(k.ph) + TAU * fr * dt, TAU)
	e.g.position = e.pos; e.g.rotation.y = e.yaw
	if not e.g.visible: return
	var fl := float(k.flap); var fo := float(k.fold); var ph := float(k.ph)
	var rest := 0.1
	if st == "perch": rest = 0.18 + 0.12 * pow(maxf(0.0, sin(float(k.ct) * 0.8 + float(k.get("id", 0)))), 12.0)
	elif st == "fall" or st == "hop": rest = -0.28
	var a := lerpf(rest, 0.12 + 0.55 * sin(ph), fl); var b := lerpf(0.04, 0.38 * sin(ph - 0.9), fl)
	a = lerpf(a, 1.25, fo); b = lerpf(b, -0.25, fo)
	_wings(k, a, b, 0.35 * fo)
	var root: Node3D = k.root
	root.position = Vector3(0.0, 0.4 - 0.05 * sin(ph) * fl, 0.0)
	root.rotation = Vector3(float(k.tilt), 0.0, float(k.roll))

## fire among them: one alight lights those within FIRE_SPREAD; the fireplace's mouth lights one that flies in; soaked paper
## goes out (and will not take)
static func _fire(t: ToyFoes, all: Array) -> void:
	for e: Enemies.Foe in all:
		if not e.alive: continue
		var k := e.k; var lit := e.burn_t > 0.0; var wet := float(k.get("wet", 0.0)) > DRY_AT
		if lit and wet: e.burn_t = 0.0; lit = false; LivingFx.sfx_near("toy_crane_soak", _body(e), 0.6, 0.1, 1.3)
		if lit and not bool(k.lit): LivingFx.sfx_near("toy_crane_burn", _body(e), 1.0, 0.05)
		k.lit = lit
		if not lit:
			if not wet and e.pos.x > 62.5 and absf(e.pos.z) < 9.0 and e.pos.y < 12.6: t.en.ignite(e)
			continue
		var b := _body(e)
		for o: Enemies.Foe in all:
			if o == e or not o.alive or o.burn_t > 0.0 or float(o.k.get("wet", 0.0)) > DRY_AT: continue
			if _body(o).distance_to(b) < FIRE_SPREAD * maxf(e.scale, 0.5): t.en.ignite(o)

# ---------------- broken ----------------
## shot down: it unfolds into its square of paper (with a snap and a few scraps) and goes down like a leaf; alight, it curls
## up black instead and goes to ash
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var body := _body(e); var col := str(k.paper)
	if e.burn_t > 0.0 or float(k.get("char", 0.0)) > 0.5:
		k.dead = "ash"; var v: Vector3 = k.get("fv", Vector3.ZERO); k.ash_v = Vector3(v.x * 0.3, minf(v.y, 0.0) * 0.3, v.z * 0.3); k.ash_e = 0.0
		KeepsakeArt.dress(e, false, false, "", 2); k.ash_ch = 2
		LivingFx.sfx_near("toy_crane_burn", body, 0.8, 0.05, 0.8)
		return
	k.dead = "leaf"
	(k.root as Node3D).visible = false
	k.leaf = KeepsakeArt.part(e, e.g, "crane_sheet|" + col, func(a: ArtKit) -> void: _sheet(a, col))
	k.lp = body; k.lyaw = e.yaw; k.lph = LivingFoes.fx_rng.randf() * TAU; k.lay = -1.0; k.ltilt = 0.0
	var sw := Vector3(d.x, 0.0, d.z); k.lsw = sw.normalized() if sw.length() > 0.01 else Vector3(cos(e.yaw), 0.0, -sin(e.yaw))
	LivingFx.sfx_near("toy_crane_unfold", body, 0.9, 0.04)
	LivingBreak.chips(b, body, d, "paper", Color(col), true, 40.0)
	_leaf(e, 0.0)

static func dying(b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	if str(e.k.dead) == "ash": return _ash(b, e, dt)
	return _leaf(e, dt)

## the square falling like a leaf: swinging from side to side (tilted most at the ends of its swing, dropping fastest through
## the middle) and turning slowly, then lying flat where it lands; after LEAF_T it shrinks away
static func _leaf(e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; var u := float(k.get("dt", 0.0)); var s := e.scale
	var ph := LEAF_W * u + float(k.lph); var cw := cos(ph)
	var p: Vector3 = k.lp; var tilt := 0.0; var yaw := float(k.lyaw) + 0.6 * u; var sc := 1.0
	if float(k.lay) < 0.0:
		var fall := LEAF_FALL * (0.35 + 1.3 * cw * cw)
		var y0 := p.y
		p += Vector3(0.0, -fall * dt, 0.0) + (k.lsw as Vector3) * (LEAF_A * LEAF_W * cw * dt * s)
		var L := ToyLiving.HALF - 1.0; p.x = clampf(p.x, -L, L); p.z = clampf(p.z, -L, L)
		tilt = LEAF_TILT * sin(ph)
		var g := Phys.ground_at(p.x, y0 + 0.1, p.z, 0.4 * s)
		if p.y <= g + 0.035 * s: p.y = g + 0.035 * s; k.lay = u; k.ltilt = tilt; k.lyaw = yaw - 0.6 * u
		k.lp = p
	else:
		var since := u - float(k.lay)
		tilt = float(k.ltilt) * maxf(0.0, 1.0 - since / 0.25); yaw = float(k.lyaw) + 0.6 * float(k.lay)
		if since > LEAF_T: sc = maxf(0.0, 1.0 - (since - LEAF_T))
		if since > LEAF_T + 1.0: return true
	var open := clampf(u / 0.25, 0.0, 1.0); sc *= lerpf(0.35, 1.0, open * (2.0 - open))
	var axis := Vector3.UP.cross(k.lsw as Vector3).normalized()
	e.g.transform = Transform3D(Basis(axis, tilt) * Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * s * maxf(sc, 0.001)), p)
	return false

## burnt: it curls up from its edges, black, smaller and smaller, ash and sparks off it, and is gone in a puff of ash
static func _ash(b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; var u := float(k.dt); var f := clampf(u / ASH_T, 0.0, 1.0); var R := LivingFoes.fx_rng
	var v: Vector3 = k.ash_v; v.y = maxf(v.y - 4.0 * dt, -2.5); v.x *= exp(-2.0 * dt); v.z *= exp(-2.0 * dt); k.ash_v = v
	e.pos += v * dt
	var g := Phys.ground_at(e.pos.x, e.pos.y + 0.2, e.pos.z, 0.3)
	if e.pos.y < g: e.pos.y = g
	if f > 0.4 and int(k.ash_ch) != 3: k.ash_ch = 3; KeepsakeArt.dress(e, false, false, "", 3)
	_wings(k, lerpf(0.4, 1.7, f), lerpf(0.0, 1.4, f), 0.6 * f)
	var root: Node3D = k.root
	root.scale = Vector3.ONE * lerpf(1.0, 0.3, f * f); root.rotation = Vector3(f * 1.2, u * 2.0, f * 0.8)
	e.g.position = e.pos
	var c := _body(e)
	k.ash_e = float(k.ash_e) - dt
	if e.g.visible and float(k.ash_e) <= 0.0 and b._made < ToyBreak.BURST:
		k.ash_e = 0.07; var o := Vector3(R.randf_range(-0.5, 0.5), R.randf_range(-0.2, 0.4), R.randf_range(-0.5, 0.5)) * e.scale
		b.bit(c + o, Color(0.17, 0.16, 0.15, 0.9), R.randf_range(0.8, 1.5), Vector3(R.randf_range(-0.6, 0.6), R.randf_range(0.3, 1.2), R.randf_range(-0.6, 0.6)), 0.05 * e.scale, 0.03, -0.4, false, 1.5)
		b.bit(c + o, Color(1.0, 0.55, 0.15), R.randf_range(0.3, 0.6), Vector3(R.randf_range(-0.4, 0.4), R.randf_range(0.8, 2.0), R.randf_range(-0.4, 0.4)), 0.025, 0.0, -1.0, true, 0.8)
	if f >= 1.0:
		if e.g.visible:
			for i in 12: b.bit(c, Color(0.2, 0.19, 0.18, 0.85), R.randf_range(0.8, 1.6), Vector3(R.randf_range(-1.5, 1.5), R.randf_range(0.2, 1.8), R.randf_range(-1.5, 1.5)), 0.06, 0.03, 1.5, false, 2.0)
		return true
	return false
