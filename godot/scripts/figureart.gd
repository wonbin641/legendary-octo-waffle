class_name FigureArt
extends RefCounted
## Stage 5's action figure (1.62.0), drawn after the owner's photographs (front, side and back) and films: an armoured
## trooper in an olive suit. Its helmet: a slate shell with a silver crest band from the brow over the top to the back, a
## thick slate band round it at the ears that comes down either cheek to the chin, a slate brow, the big silver faceplate
## between them (its slot under the brow, its ridges), jaw vents, an ear tab either side, a grey neck seal. A slate chest
## plate on a grey vest (the vest's straps over the shoulders, its lower band with two square buckles, its ribbed sides),
## the slate pack on its back (a grey spine with a slot and a latch); a high grey collar. Slate shoulder pads in two
## layers, an olive sleeve with a pocket and a grey band, a slate guard on each forearm, dark grey gloves. A grey belt with
## its buckle, pouches before and behind and a holster either side. Slate thigh plates strapped on outside, slate knee
## pads (two holes each), the joints' pins on the knees' sides; the suit baggy over the shins, bloused into black boots
## (grey cuffs, laces, two buckled straps, thick lugged grey soles). Its gun: a black carbine, or a little pump water
## gun (the room's own); a toy parachute in its pack, out when it drops from high up. Each shape is ArtKit's, made once
## and kept (RaceArt.built) at three levels of detail, all in RaceArt's art material (ToyBot.mat: the colours are the
## meshes'). In a team match its suit and armour are its side's colours. What it does is ToyFoes's; how it breaks,
## ToyBreak's.

# ---------------- its measures (metres; on the floor at 0, it faces +z, its left hand at +x) ----------------
const HIP := Vector3(0.1, 0.93, 0.0)       # a hip joint (x: either side)
const THIGH := 0.385                        # hip to knee
const SHIN := 0.445                         # knee to ankle
const THIGH_DRAWN := 0.4; const SHIN_DRAWN := 0.45   # the legs are drawn this long and pressed to THIGH, SHIN
const ANKLE := 0.1                          # the ankle over the sole
const WAIST := 0.19                         # the upper body's pivot over the hips'
const SHO := Vector3(0.215, 0.27, -0.01)    # a shoulder joint in the upper body's frame (x: either side)
const NECK := Vector3(0.0, 0.42, -0.005)    # the head's pivot in the upper body's frame
const UARM := 0.232                         # shoulder to elbow
const FARM := 0.228                         # elbow to wrist
const FIST := 0.0638                        # the wrist to the middle of what a closed hand holds (HAND_S of 0.058)
const HAND_S := 1.1                         # the hand as it is drawn, made this much bigger
const UARM_DRAWN := 0.21; const FARM_DRAWN := 0.215   # the sleeves are drawn this long and stretched to UARM, FARM
const STAND_HEAD := 1.54                    # the head's pivot over the floor, standing (HIP.y + WAIST + NECK.y)
const CHUTE_AT := Vector3(0.0, 0.43, -0.175)   # where the parachute's risers come out of its pack (upper body's frame)
const PUMP_TRAVEL := 0.07                   # how far the water gun's pump goes back
const W_PUMP := Vector3(0.0, 0.03, 0.25)    # the pump's middle at rest (the water gun's frame)
const GRIP_AX := Vector3(0.0, -0.951, -0.309)   # a gun's grip, down and back from its middle (the gun's frame)
const MUZZLE := {"smg": Vector3(0.0, 0.085, 0.49), "shotgun": Vector3(0.0, 0.085, 0.43)}
const FORE := {"smg": Vector3(0.0, 0.05, 0.17), "shotgun": Vector3(0.0, 0.03, 0.2)}   # where the left hand holds it (the carbine's handguard in its middle; the water gun's pump at its back, so its short arm reaches)
const BUTT := {"smg": Vector3(0.0, 0.055, -0.27), "shotgun": Vector3(0.0, 0.075, -0.11)}   # its back end (against the shoulder)
const SHOULDER_POCKET := Vector3(-0.135, 0.285, 0.085)
const AIM_TURN := -0.75                      # aiming, its upper body turned this far to its right (its left shoulder forward, so its left hand reaches the gun)
const AIM_HIPS := Vector3(0.0, -0.2, 0.0)    # ...its hips some of the way

# ---------------- its colours (sampled off the photographs) ----------------
const SUIT := "64654c"      # the olive suit
const ARMOR := "58606f"     # the slate plates
const TINT := "64654c_58606f"   # (suit_armour: the photographs'; a team match's are its side's)
const GREY := "5b5c59"      # the vest, the collar, the straps
const LIGHT := "8a8b86"     # buckles, the boots' cuffs
const DARK := "3b3c39"      # pouches, slots
const GLOVE := "46473f"
const BLACK := "232321"
const SOLE := "50514d"
const SILVER := "a6abb2"    # the helmet's faceplate and crest
const WEB := "5e5f50"       # the belt's webbing
const GUNC := "2a2c2f"
const CHUTE := "ece8dc"

# ---------------- its pieces' shapes (rows as ToyArt.loft's: [y, half-width, front, back, x, z]) ----------------
const SQ_P := 2.4
const HIPS := [[-0.055, 0.04, 0.045, 0.05], [-0.04, 0.1, 0.075, 0.09], [-0.018, 0.146, 0.096, 0.113], [0.01, 0.168, 0.103, 0.125],
	[0.05, 0.172, 0.105, 0.13], [0.1, 0.165, 0.1, 0.117], [0.14, 0.157, 0.097, 0.106], [0.2, 0.152, 0.095, 0.102]]
const SQ_T := 2.5
const TORSO := [[-0.09, 0.148, 0.094, 0.1], [-0.03, 0.15, 0.096, 0.102], [0.03, 0.154, 0.1, 0.104], [0.09, 0.162, 0.106, 0.108],
	[0.15, 0.172, 0.114, 0.112], [0.21, 0.183, 0.12, 0.116], [0.27, 0.19, 0.122, 0.118], [0.31, 0.19, 0.118, 0.115], [0.35, 0.178, 0.106, 0.106],
	[0.38, 0.155, 0.094, 0.096], [0.405, 0.115, 0.08, 0.082], [0.425, 0.075, 0.064, 0.066], [0.445, 0.054, 0.052, 0.054], [0.49, 0.05, 0.05, 0.052]]
const SQ_H := 2.2
const HELM := [[0.045, 0.074, 0.09, 0.09, 0.0, -0.006], [0.07, 0.09, 0.107, 0.108, 0.0, -0.008], [0.1, 0.1, 0.118, 0.12, 0.0, -0.01],
	[0.13, 0.105, 0.125, 0.126, 0.0, -0.012], [0.16, 0.106, 0.127, 0.128, 0.0, -0.013], [0.19, 0.102, 0.122, 0.125, 0.0, -0.014],
	[0.215, 0.094, 0.112, 0.117, 0.0, -0.015], [0.235, 0.081, 0.097, 0.103, 0.0, -0.016], [0.252, 0.062, 0.074, 0.081, 0.0, -0.017],
	[0.264, 0.038, 0.046, 0.051, 0.0, -0.017], [0.27, 0.0, 0.0, 0.0, 0.0, -0.017]]
const CREST := 0.028        # the silver crest over the helmet's top: this far either side of its middle
static var _HR: Array = []
const SQ_L := 2.15
const UARM_ROWS := [[0.05, 0.05, 0.05, 0.05], [0.02, 0.064, 0.062, 0.062], [-0.03, 0.068, 0.066, 0.064], [-0.08, 0.066, 0.064, 0.062],
	[-0.135, 0.061, 0.06, 0.058], [-0.185, 0.057, 0.056, 0.055], [-0.225, 0.054, 0.054, 0.052]]
const FARM_ROWS := [[0.035, 0.05, 0.05, 0.052], [0.0, 0.055, 0.055, 0.056], [-0.05, 0.056, 0.055, 0.054], [-0.11, 0.052, 0.051, 0.049],
	[-0.165, 0.046, 0.045, 0.043], [-0.205, 0.042, 0.041, 0.04], [-0.225, 0.04, 0.04, 0.038]]
const THIGH_ROWS := [[0.06, 0.078, 0.085, 0.09, -0.012, 0.0], [0.0, 0.098, 0.1, 0.112, -0.008, -0.004], [-0.06, 0.102, 0.104, 0.114, -0.004, -0.006],
	[-0.14, 0.098, 0.1, 0.106, 0.0, -0.006], [-0.22, 0.09, 0.094, 0.096, 0.0, -0.004], [-0.3, 0.081, 0.088, 0.085, 0.0, -0.002],
	[-0.37, 0.074, 0.082, 0.078, 0.0, 0.0], [-0.425, 0.07, 0.076, 0.073, 0.0, 0.0]]
const SHIN_ROWS := [[0.06, 0.066, 0.074, 0.074, 0.0, -0.004], [0.0, 0.078, 0.086, 0.084, 0.0, -0.006], [-0.06, 0.087, 0.093, 0.094, 0.0, -0.008],
	[-0.11, 0.092, 0.097, 0.1, 0.0, -0.01], [-0.15, 0.094, 0.098, 0.102, 0.0, -0.01], [-0.175, 0.085, 0.09, 0.094, 0.0, -0.01], [-0.19, 0.075, 0.08, 0.084, 0.0, -0.01]]
const BOOT_ROWS := [[-0.17, 0.078, 0.084, 0.086, 0.0, -0.008], [-0.25, 0.074, 0.081, 0.08, 0.0, -0.006], [-0.33, 0.07, 0.079, 0.074, 0.0, -0.004],
	[-0.4, 0.069, 0.082, 0.074, 0.0, 0.0], [-0.455, 0.07, 0.088, 0.076, 0.0, 0.006]]
const FOOT := [[-0.095, 0.05, 0.035], [-0.088, 0.062, 0.06], [-0.05, 0.069, 0.07], [0.0, 0.071, 0.065], [0.05, 0.071, 0.045], [0.1, 0.07, 0.025],
	[0.15, 0.067, 0.008], [0.19, 0.061, -0.004], [0.22, 0.052, -0.014], [0.24, 0.038, -0.024], [0.252, 0.02, -0.034]]   # the boot's foot: [z, half-width, top]

static var _far := {}

# ---------------- paints ----------------
static func _suit(k: ArtKit, c: String) -> void: k.paint(c, 0.0, 0.78, ArtKit.PLAIN)
static func _armor(k: ArtKit, c: String) -> void: k.paint(c, 0.14, 0.36, ArtKit.PLAIN)
static func _grey(k: ArtKit, c := GREY) -> void: k.paint(c, 0.22, 0.5, ArtKit.PLAIN)
static func _web(k: ArtKit, c := WEB) -> void: k.paint(c, 0.0, 0.78, ArtKit.CLOTH)
static func _dark(k: ArtKit) -> void: k.paint("141516", 0.0, 0.8)

# ---------------- shapes ----------------
## an outline the same either side: its half (x >= 0) from its top's middle round to its foot's middle
static func _sym(half: Array) -> Array:
	var out := half.duplicate()
	for i in range(half.size() - 2, 0, -1): var q: Vector2 = half[i]; out.push_back(Vector2(-q.x, q.y))
	return out

## a lofted piece's skin as a surface: (u, v) is (x, y) on its front (side 1) or back (-1)
static func _face_of(rows: Array, sq: float, side := 1.0) -> Callable:
	return func(u: float, v: float) -> Array: return ToyArt.on_skin(rows, sq, u, v, side, 0.0)
## ...or round it: u metres round from angle a0 (0: +x, PI/2: its front) at about radius r0, v along it
static func _round_of(rows: Array, sq: float, a0: float, r0: float) -> Callable:
	var up := _upward(rows)
	return func(u: float, v: float) -> Array:
		var a := a0 + u / r0
		return [ToyArt.skin(up, sq, a, v), ToyArt.skin_normal(up, sq, a, v)]
## a limb's rows from its foot up (ToyArt._row_at turns rows that run down round each time it reads them: a surface read
## thousands of times is given them turned once)
static func _upward(rows: Array) -> Array:
	if float(rows[0][0]) <= float(rows[rows.size() - 1][0]): return rows
	var r := rows.duplicate(); r.reverse(); return r

## points through these (Vector2s), smoothly, each stretch cut in n
static func _spl2(pts: Array, n := 4) -> Array:
	var p3: Array = []
	for q: Vector2 in pts: p3.push_back(Vector3(q.x, q.y, 0.0))
	var out: Array = []
	for p: Vector3 in ArtKit.spline(p3, n): out.push_back(Vector2(p.x, p.y))
	return out
## an outline with no side longer than step
static func _dense(P: PackedVector2Array, step: float) -> PackedVector2Array:
	var out := PackedVector2Array(); var M := P.size()
	for j in M:
		var a := P[j]; var b := P[(j + 1) % M]; var n := maxi(1, ceili(a.distance_to(b) / step))
		for i in n: out.push_back(a.lerp(b, float(i) / n))
	return out
## a raised strip along points (u, v) on a surface: w wide across it (one width, or one for each point), t thick, its edges
## rounded; it stands on the surface (lift: this far off it)
static func rib(k: ArtKit, surf: Callable, pts: Array, w, t: float, lift := 0.0, caps := true) -> void:
	var n := pts.size(); var P: Array = []; var N: Array = []
	for q: Vector2 in pts: var s: Array = surf.call(q.x, q.y); P.push_back(s[0]); N.push_back(s[1])
	var prof := ArtKit.rrect(1.0, 1.0, 0.3, 2 if k.detail > 0.6 else 1); var rings: Array = []
	for i in n:
		var a: Vector3 = P[maxi(i - 1, 0)]; var b: Vector3 = P[mini(i + 1, n - 1)]; var T := (b - a).normalized()
		var nn: Vector3 = N[i]; nn = (nn - T * nn.dot(T)).normalized(); var S := T.cross(nn)
		var wi: float = float(w) if (w is float or w is int) else float(w[i]); var base: Vector3 = (P[i] as Vector3) + nn * (lift + t * 0.5); var ring := PackedVector3Array()
		for q in prof: ring.push_back(base + S * q.x * wi + nn * q.y * t)
		rings.push_back(ring)
	k.grid(rings, true, true)
	if caps: k.cap(rings[0], P[mini(1, n - 1)]); k.cap(rings[n - 1], P[maxi(n - 2, 0)])

## a plate of armour on a surface (surf(u, v) -> [point, outward normal]): its outline in (u, v) going round once, t thick
## off the surface, the edge of its top rounded over bev, its middle swelling crown more; under: its underside closed too
## (a plate that comes off). Returns its top as a surface of its own (for what lies on it)
static func plate(k: ArtKit, surf: Callable, outline: Array, t: float, bev := 0.004, crown := 0.0, under := false) -> Callable:
	var P := PackedVector2Array(outline)
	if ArtKit._area(P) < 0.0: P = ArtKit._reversed(P)
	P = _dense(P, 0.012 if k.detail > 0.6 else (0.02 if k.detail > 0.45 else 0.04))
	var M := P.size(); var c := Vector2.ZERO; var lo := P[0]; var hi := P[0]
	for q in P: c += q; lo = lo.min(q); hi = hi.max(q)
	c /= M; var mid := (hi + lo) * 0.5; var half := ((hi - lo) * 0.5).max(Vector2(0.0001, 0.0001))
	var hgt := func(q: Vector2) -> float: var d := (q - mid) / half; return t + crown * maxf(0.0, 1.0 - d.length_squared())
	var lift := func(q: Vector2, h: float) -> Vector3: var s: Array = surf.call(q.x, q.y); return (s[0] as Vector3) + (s[1] as Vector3) * h
	var e := 0.0015
	var top := plate_top(surf, outline, t, crown)
	var o2 := PackedVector2Array()   # each corner's way out of the outline
	for j in M:
		var a := P[(j - 1 + M) % M]; var b := P[j]; var cc := P[(j + 1) % M]
		var e1 := (b - a).normalized(); var e2 := (cc - b).normalized(); var n1 := Vector2(e1.y, -e1.x); var n2 := Vector2(e2.y, -e2.x); var o := n1 + n2
		o = o.normalized() if o.length_squared() > 1e-8 else n1
		o2.push_back(o / maxf(0.35, o.dot(n1)))
	var w0 := PackedVector3Array(); var w1 := PackedVector3Array(); var r2 := PackedVector3Array(); var nw := PackedVector3Array(); var nb := PackedVector3Array(); var B := PackedVector2Array()
	for j in M:
		var q := P[j]; var qb := q - o2[j] * bev; B.push_back(qb)
		var s0: Array = surf.call(q.x, q.y); var p0: Vector3 = s0[0]; var sn: Vector3 = s0[1]
		var du: Vector3 = (surf.call(q.x + e, q.y)[0] as Vector3) - p0; var dv: Vector3 = (surf.call(q.x, q.y + e)[0] as Vector3) - p0
		var w := du * o2[j].x + dv * o2[j].y; w = (w - sn * w.dot(sn)).normalized()
		w0.push_back(p0 - sn * 0.002); w1.push_back(p0 + sn * (float(hgt.call(q)) - bev * 0.8)); nw.push_back(w)
		var tb: Array = top.call(qb.x, qb.y); r2.push_back(tb[0]); nb.push_back(tb[1])
	k.grid([w0, w1, r2], true, true, [nw, nw, nb])
	var rings: Array = [r2]; var norms: Array = [nb]; var steps := 3 if k.detail > 0.6 else (2 if k.detail > 0.45 else 1)
	for s in steps:
		var f := 1.0 - float(s + 1) / (steps + 1); var ring := PackedVector3Array(); var nr := PackedVector3Array()
		for j in M: var q2 := c + (B[j] - c) * f; var tq: Array = top.call(q2.x, q2.y); ring.push_back(tq[0]); nr.push_back(tq[1])
		rings.push_back(ring); norms.push_back(nr)
	k.grid(rings, true, true, norms)
	k.cap(rings[rings.size() - 1], lift.call(c, -1.0))
	if under:
		var urings: Array = [w0]; var un: Array = []; var sn0 := PackedVector3Array()
		for j in M: sn0.push_back(-((w1[j] - w0[j]).normalized()))
		un.push_back(sn0)
		for s in 2:
			var f := 1.0 - float(s + 1) / 3.0; var ring := PackedVector3Array(); var nr := PackedVector3Array()
			for j in M: var q := c + (P[j] - c) * f; var sq: Array = surf.call(q.x, q.y); ring.push_back((sq[0] as Vector3) - (sq[1] as Vector3) * 0.002); nr.push_back(-(sq[1] as Vector3))
			urings.push_back(ring); un.push_back(nr)
		k.grid(urings, true, true, un)
		k.cap(urings[urings.size() - 1], lift.call(c, 1.0))
	return top

## a surface read once on a grid from lo to hi (step apart) and blended between there: for one that is read very often (the
## vest's front: the chest plate and all on it lie on it). Past the grid it is as at its edge
static func baked(surf: Callable, lo: Vector2, hi: Vector2, step: float) -> Callable:
	var nx := int(ceil((hi.x - lo.x) / step)) + 1; var ny := int(ceil((hi.y - lo.y) / step)) + 1
	var P := PackedVector3Array(); var N := PackedVector3Array()
	for j in ny:
		for i in nx: var s: Array = surf.call(lo.x + i * step, lo.y + j * step); P.push_back(s[0]); N.push_back(s[1])
	return _grid_surf(P, N, lo, step, nx, ny)
## baked(plate_top(_face_of(rows, sq, side), outline, t, crown), lo, hi, 0.004), made at a fifteenth of the cost: the skin
## read once at each point of the grid (and a point more all round it), its normal from the points about it (4 mm off, as
## ToyArt.on_skin's own), the top's tilt as it swells from them too (not 1.5 mm off: a hair's difference). The vest's front
## took half a second this way (1.62.0)
static func _bake_top(rows: Array, sq: float, side: float, outline: Array, t: float, crown: float, lo: Vector2, hi: Vector2) -> Callable:
	var step := 0.004; var nx := int(ceil((hi.x - lo.x) / step)) + 1; var ny := int(ceil((hi.y - lo.y) / step)) + 1; var W := nx + 2
	var S := PackedVector3Array(); S.resize(W * (ny + 2))
	for j in ny + 2:
		for i in W: S[j * W + i] = ToyArt._skin_pt(rows, sq, lo.x + (i - 1) * step, lo.y + (j - 1) * step, side)
	var olo: Vector2 = outline[0]; var ohi: Vector2 = outline[0]
	for q: Vector2 in outline: olo = olo.min(q); ohi = ohi.max(q)
	var mid := (ohi + olo) * 0.5; var half := ((ohi - olo) * 0.5).max(Vector2(0.0001, 0.0001))
	var P := PackedVector3Array(); var N := PackedVector3Array(); P.resize(nx * ny); N.resize(nx * ny)
	for j in ny:
		for i in nx:
			var a := (j + 1) * W + i + 1; var tx := S[a + 1] - S[a - 1]; var ty := S[a + W] - S[a - W]
			var n := tx.cross(ty).normalized()
			if n.dot(Vector3(0, 0, side)) < 0.0: n = -n
			var d := (Vector2(lo.x + i * step, lo.y + j * step) - mid) / half; var kk := maxf(0.0, 1.0 - d.length_squared()); var g := Vector3.ZERO
			if kk > 0.0:
				var tu := tx / (2.0 * step); var tv := ty / (2.0 * step)
				g = tu * (-2.0 * crown * d.x / half.x) / maxf(tu.length_squared(), 1e-8) + tv * (-2.0 * crown * d.y / half.y) / maxf(tv.length_squared(), 1e-8)
			P[j * nx + i] = S[a] + n * (t + crown * kk); N[j * nx + i] = (n - g).normalized()
	return _grid_surf(P, N, lo, step, nx, ny)
## the surface a grid of points and normals makes (lo its corner, step apart), blended between them
static func _grid_surf(P: PackedVector3Array, N: PackedVector3Array, lo: Vector2, step: float, nx: int, ny: int) -> Callable:
	return func(u: float, v: float) -> Array:
		var fx := clampf((u - lo.x) / step, 0.0, nx - 1.0001); var fy := clampf((v - lo.y) / step, 0.0, ny - 1.0001)
		var i := int(fx); var j := int(fy); var tx := fx - i; var ty := fy - j; var a := j * nx + i
		return [P[a].lerp(P[a + 1], tx).lerp(P[a + nx].lerp(P[a + nx + 1], tx), ty), N[a].lerp(N[a + 1], tx).lerp(N[a + nx].lerp(N[a + nx + 1], tx), ty).normalized()]

## the top of a plate (see plate) as a surface of its own, without making the plate: what lies on it
static func plate_top(surf: Callable, outline, t: float, crown := 0.0) -> Callable:
	var lo: Vector2 = outline[0]; var hi: Vector2 = outline[0]
	for q: Vector2 in outline: lo = lo.min(q); hi = hi.max(q)
	var mid := (hi + lo) * 0.5; var half := ((hi - lo) * 0.5).max(Vector2(0.0001, 0.0001)); var e := 0.0015
	return func(u: float, v: float) -> Array:   # (the surface read three times a point: a plate on a plate on a plate is read 27)
		var s0: Array = surf.call(u, v); var p0: Vector3 = s0[0]; var n0: Vector3 = s0[1]
		var tu: Vector3 = ((surf.call(u + e, v)[0] as Vector3) - p0) / e; var tv: Vector3 = ((surf.call(u, v + e)[0] as Vector3) - p0) / e
		var d := (Vector2(u, v) - mid) / half; var k := maxf(0.0, 1.0 - d.length_squared())
		var g := Vector3.ZERO   # (its height's slope as it swells: what tips its top's normal off the surface's)
		if k > 0.0: g = tu * (-2.0 * crown * d.x / half.x) / maxf(tu.length_squared(), 1e-8) + tv * (-2.0 * crown * d.y / half.y) / maxf(tv.length_squared(), 1e-8)
		return [p0 + n0 * (t + crown * k), (n0 - g).normalized()]

## a line drawn on a surface along points (u, v), w wide (a groove's shadow, a seam)
static func line(k: ArtKit, surf: Callable, pts: Array, w: float, lift := 0.0009) -> void:
	for i in pts.size() - 1:
		var a: Array = surf.call(pts[i].x, pts[i].y); var b: Array = surf.call(pts[i + 1].x, pts[i + 1].y); var n := ((a[1] as Vector3) + (b[1] as Vector3)).normalized()
		k.strip_line((a[0] as Vector3) + (a[1] as Vector3) * lift, (b[0] as Vector3) + (b[1] as Vector3) * lift, w, n)
## a round ridge along points on a surface (half sunk in it)
static func ridge(k: ArtKit, surf: Callable, pts: Array, r: float, n := 6, caps := true) -> void:
	var path := PackedVector3Array()
	for q: Vector2 in pts: var s: Array = surf.call(q.x, q.y); path.push_back((s[0] as Vector3) + (s[1] as Vector3) * r * 0.35)
	k.tube(path, r, n, caps)
## a fold in the cloth from a to b on a surface: a ridge thickest in its middle, gone at its ends
static func fold(k: ArtKit, surf: Callable, a: Vector2, b: Vector2, r: float, bow := 0.0) -> void:
	if k.detail <= 0.6: return
	var path := PackedVector3Array(); var radii := PackedFloat32Array(); var side := Vector2(-(b - a).y, (b - a).x).normalized() * bow
	for i in 7:
		var f := float(i) / 6.0; var q := a.lerp(b, f) + side * sin(f * PI); var s: Array = surf.call(q.x, q.y)
		path.push_back((s[0] as Vector3) - (s[1] as Vector3) * r * 0.35); radii.push_back(maxf(0.0006, r * sin(f * PI)))
	k.tube(path, radii, 6, false)
## a thing laid on a surface at (u, v): a frame whose +z is the surface's outward way there (its up as near up as can be)
static func lay(k: ArtKit, surf: Callable, q: Vector2, out := 0.0, up := Vector3.UP) -> void:
	var s: Array = surf.call(q.x, q.y); k.toward((s[0] as Vector3) + (s[1] as Vector3) * out, -(s[1] as Vector3), up)
## a band round a lofted piece from y0 to y1, standing out off it
static func band(k: ArtKit, rows: Array, sq: float, y0: float, y1: float, out: float, n := 24) -> void:
	var R: Array = []; var a := minf(y0, y1); var b := maxf(y0, y1)
	for q: Array in [[a - 0.002, 0.0], [a, out], [b, out], [b + 0.002, 0.0]]:
		var r := ToyArt._row_at(rows, float(q[0])); var o: float = q[1]
		R.push_back([q[0], float(r[0]) + o, float(r[1]) + o, float(r[2]) + o, r[3], r[4]])
	if k.detail <= 0.45: R = [R[1], R[2]]
	ToyArt.loft(k, R, n, sq, 1, k.detail <= 0.45, k.detail <= 0.45)
## a buckle (a light frame with a bar across), laid on a surface at q
static func buckle(k: ArtKit, surf: Callable, q: Vector2, w: float, h: float, out := 0.004) -> void:
	lay(k, surf, q, out)
	_grey(k, LIGHT); ToyArt._rb(k, Vector3(w, h, 0.006), Vector3(0, 0, 0.003), 0.002, 1)
	if k.detail > 0.6:
		_dark(k); ToyArt._rb(k, Vector3(w * 0.62, h * 0.28, 0.004), Vector3(0, h * 0.2, 0.005), 0.001, 1); ToyArt._rb(k, Vector3(w * 0.62, h * 0.28, 0.004), Vector3(0, -h * 0.2, 0.005), 0.001, 1)
	k.pop()
## a pouch with its flap and a snap (its back on a surface at q, hanging down from there)
static func pouch(k: ArtKit, surf: Callable, q: Vector2, w: float, h: float, d: float, out := 0.0, c := DARK) -> void:
	lay(k, surf, q, out)
	k.paint(c, 0.0, 0.7, ArtKit.CLOTH); ToyArt._rb(k, Vector3(w, h, d), Vector3(0, -h * 0.5, d * 0.5), 0.007 if k.detail > 0.45 else 0.0, 2 if k.detail > 0.45 else 0)
	if k.detail > 0.45:
		ToyArt._rb(k, Vector3(w + 0.005, h * 0.4, 0.01), Vector3(0, -h * 0.16, d + 0.002), 0.004, 2)   # the flap
		if k.detail > 0.6:
			_grey(k, LIGHT); ToyArt.button(k, Vector3(0, -h * 0.3, d + 0.0075), Vector3(0, 0, 1), 0.006, 0.003)
			k.paint("2c2d2a", 0.0, 0.8); k.strip_line(Vector3(-w * 0.32, -h * 0.42, d + 0.0005), Vector3(-w * 0.32, -h * 0.95, d + 0.0005), 0.003, Vector3(0, 0, 1))
			k.strip_line(Vector3(w * 0.32, -h * 0.42, d + 0.0005), Vector3(w * 0.32, -h * 0.95, d + 0.0005), 0.003, Vector3(0, 0, 1))
	k.pop()

# ---------------- the hips: the suit's seat and crotch, the belt and what hangs on it ----------------
static func _pelvis(k: ArtKit, cloth: String) -> void:
	_suit(k, cloth); ToyArt.loft(k, HIPS, 28, SQ_P, 2, true, false)
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	var fr := _face_of(HIPS, SQ_P, 1.0); var bk := _face_of(HIPS, SQ_P, -1.0)
	if fine:   # the seams down its front and its seat, folds at the crotch
		ridge(k, fr, [Vector2(0.0, 0.118), Vector2(0.0, 0.05), Vector2(0.0, -0.01), Vector2(0.0, -0.05)], 0.0035, 5, false)
		ridge(k, bk, [Vector2(0.0, 0.118), Vector2(0.0, 0.05), Vector2(0.0, -0.01), Vector2(0.0, -0.05)], 0.0035, 5, false)
		for s: float in [-1.0, 1.0]:
			fold(k, fr, Vector2(s * 0.03, 0.03), Vector2(s * 0.12, -0.02), 0.007, 0.01); fold(k, fr, Vector2(s * 0.02, 0.08), Vector2(s * 0.1, 0.04), 0.005)
			fold(k, bk, Vector2(s * 0.02, 0.0), Vector2(s * 0.13, 0.03), 0.006, -0.01)
	# the belt
	_web(k); band(k, HIPS, SQ_P, 0.118, 0.17, 0.012, 28)
	if fine:
		k.paint("4a4b3e", 0.0, 0.85)
		for y: float in [0.124, 0.164]: ToyArt.loft(k, [[y - 0.0015, float(ToyArt._row_at(HIPS, y)[0]) + 0.0125, float(ToyArt._row_at(HIPS, y)[1]) + 0.0125, float(ToyArt._row_at(HIPS, y)[2]) + 0.0125], [y + 0.0015, float(ToyArt._row_at(HIPS, y)[0]) + 0.0125, float(ToyArt._row_at(HIPS, y)[1]) + 0.0125, float(ToyArt._row_at(HIPS, y)[2]) + 0.0125]], 28, SQ_P, 1, false, false)
	if mid:   # the buckle: a light frame, bars either side of an X
		lay(k, fr, Vector2(0.0, 0.144), 0.012)
		_grey(k, LIGHT); ToyArt._rb(k, Vector3(0.078, 0.054, 0.01), Vector3(0, 0, 0.005), 0.004, 2)
		if fine:
			_dark(k); ToyArt._rb(k, Vector3(0.062, 0.036, 0.004), Vector3(0, 0, 0.009), 0.002, 1)
			_grey(k, LIGHT)
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(0, 0, 0.0115), Vector3(0, 0, s * 0.62)); ToyArt._rb(k, Vector3(0.05, 0.007, 0.005), Vector3.ZERO, 0.002, 1); k.pop()
				ToyArt._rb(k, Vector3(0.006, 0.036, 0.005), Vector3(s * 0.024, 0, 0.0115), 0.002, 1)
		k.pop()
	# the pouches: two either side of the buckle, a holster on each hip, a big one behind with a small one either side
	if mid:
		for s: float in [-1.0, 1.0]:
			pouch(k, fr, Vector2(s * 0.068, 0.168), 0.044, 0.062, 0.03, 0.012)
			pouch(k, fr, Vector2(s * 0.118, 0.166), 0.04, 0.056, 0.028, 0.012)
			pouch(k, bk, Vector2(s * 0.1, 0.168), 0.042, 0.06, 0.03, 0.012)
	pouch(k, bk, Vector2(0.0, 0.172), 0.14, 0.074, 0.05, 0.012, GREY)
	if fine:   # the big pouch's straps and their buckles
		var top_of := func(u: float, v: float) -> Array: var s: Array = ToyArt.on_skin(HIPS, SQ_P, u, v, -1.0, 0.0); return [(s[0] as Vector3) + (s[1] as Vector3) * 0.063, s[1]]
		for s: float in [-1.0, 1.0]:
			_web(k, "6c6d69"); k.strip_line((top_of.call(s * 0.04, 0.172)[0] as Vector3), (top_of.call(s * 0.04, 0.105)[0] as Vector3), 0.016, Vector3(0, 0, -1))
			buckle(k, top_of, Vector2(s * 0.04, 0.122), 0.022, 0.02, 0.002)
	for s: float in [-1.0, 1.0]:   # the holsters, low on either hip
		var a := 0.32 if s > 0.0 else PI - 0.32; var p := ToyArt.skin(HIPS, SQ_P, a, 0.165); var n := ToyArt.skin_normal(HIPS, SQ_P, a, 0.165)
		k.toward(p + n * 0.012, -n, Vector3.UP)
		k.paint(DARK, 0.0, 0.7, ArtKit.CLOTH); ToyArt._rb(k, Vector3(0.056, 0.115, 0.04), Vector3(0, -0.06, 0.022), 0.009 if mid else 0.0, 2 if mid else 0)
		if mid: ToyArt._rb(k, Vector3(0.062, 0.034, 0.046), Vector3(0, -0.01, 0.025), 0.007, 2)
		if fine: _grey(k, LIGHT); ToyArt.button(k, Vector3(0, -0.014, 0.049), Vector3(0, 0, 1), 0.006, 0.003)
		k.pop()

# ---------------- the upper body: the suit, the vest, the collar (and the chest plate and the pack on it) ----------------
const VEST_F := [Vector2(0.0, 0.38), Vector2(0.05, 0.386), Vector2(0.085, 0.4), Vector2(0.11, 0.398), Vector2(0.14, 0.375), Vector2(0.172, 0.34), Vector2(0.188, 0.28),
	Vector2(0.19, 0.2), Vector2(0.185, 0.11), Vector2(0.178, 0.06), Vector2(0.09, 0.055), Vector2(0.0, 0.054)]   # the vest's front (its half, from its neck round to its foot)
const VEST_B := [Vector2(0.0, 0.385), Vector2(0.06, 0.39), Vector2(0.11, 0.385), Vector2(0.145, 0.365), Vector2(0.162, 0.325), Vector2(0.163, 0.275), Vector2(0.15, 0.22),
	Vector2(0.125, 0.168), Vector2(0.095, 0.122), Vector2(0.06, 0.095), Vector2(0.0, 0.088)]   # ...its back, the thick grey shield the pack's plate is on
static var _VF := Callable()
static func _vest_front() -> Callable:
	if not _VF.is_valid(): _VF = _bake_top(TORSO, SQ_T, 1.0, ToyBot._rpoly(_sym(VEST_F), 0.012, 2), 0.011, 0.004, Vector2(-0.22, 0.03), Vector2(0.22, 0.44))
	return _VF

static func _torso(k: ArtKit, cloth: String, arm: String) -> void:
	_suit(k, cloth); ToyArt.loft(k, TORSO, 30, SQ_T, 2, false, true)
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	var fr := _face_of(TORSO, SQ_T, 1.0)
	if fine:   # the suit's seams down the belly, and its folds
		ridge(k, fr, [Vector2(0.0, -0.05), Vector2(0.0, 0.0), Vector2(0.0, 0.07)], 0.0035, 5, false)
		for s: float in [-1.0, 1.0]:
			ridge(k, fr, [Vector2(s * 0.07, -0.05), Vector2(s * 0.078, 0.0), Vector2(s * 0.1, 0.06), Vector2(s * 0.13, 0.075)], 0.003, 5, false)
			fold(k, fr, Vector2(s * 0.02, -0.02), Vector2(s * 0.06, 0.05), 0.006, 0.006); fold(k, fr, Vector2(s * 0.1, -0.04), Vector2(s * 0.13, 0.04), 0.006)
	# the vest's ribbed sides, under the arms down to the belt
	for s: float in [-1.0, 1.0]:
		var a0 := 0.0 if s > 0.0 else PI; var sd := _round_of(TORSO, SQ_T, a0, 0.17)
		var f0 := -0.075 if s > 0.0 else -0.105; var f1 := 0.105 if s > 0.0 else 0.075
		_grey(k); var top := plate(k, sd, ToyBot._rpoly([Vector2(f0, -0.06), Vector2(f1, -0.06), Vector2(f1 + 0.005, 0.27), Vector2(f0 - 0.005, 0.27)], 0.01, 2), 0.008, 0.003)
		if mid:
			for i in 6: var u := lerpf(f0 + 0.018, f1 - 0.018, i / 5.0); ridge(k, top, [Vector2(u, -0.05), Vector2(u * 1.02, 0.1), Vector2(u * 1.05, 0.255)], 0.0065, 6, true)
	# the vest's front: grey under the chest plate, showing round it and in a band below it with two square buckles
	_grey(k); var vf := plate(k, fr, ToyBot._rpoly(_sym(VEST_F), 0.012, 2), 0.011, 0.004, 0.004)
	if mid:
		for s: float in [-1.0, 1.0]:
			lay(k, vf, Vector2(s * 0.143, 0.118), 0.0)
			_grey(k, LIGHT); ToyArt._rb(k, Vector3(0.036, 0.034, 0.008), Vector3(0, 0, 0.004), 0.003, 1)
			if fine: _dark(k); ToyArt._rb(k, Vector3(0.022, 0.017, 0.004), Vector3(0, 0, 0.0065), 0.002, 1)
			k.pop()
	# the collar: the suit's, high round the neck and higher behind, ribbed, a lip round its top
	_suit(k, cloth); var cp := PackedVector3Array(); var cn := k.sides(28)
	for j in cn:
		var a := TAU * j / cn; cp.push_back(Vector3(cos(a) * 0.092, 0.424 + 0.012 * (1.0 - sin(a)), -0.006 + sin(a) * 0.086))
	k.sweep(cp, ArtKit.rrect(0.034, 0.06, 0.014, 2 if fine else 1), Vector2.ONE, Vector3.UP, true, false, true, 0.0, PackedFloat32Array(), true)
	if fine:
		k.at(Vector3(0, 0.456, -0.006), Vector3.ZERO, Vector3(1.0, 1.0, 0.94)); k.torus(0.09, 0.0065, 28, 6); k.pop()
		k.paint("4d4e3a", 0.0, 0.85)
		for j in 14:   # its ribs
			var a := TAU * j / 14.0; var n := Vector3(cos(a), 0.0, sin(a) * 0.94)
			k.strip_line(Vector3(cos(a) * 0.1095, 0.4, -0.006 + sin(a) * 0.103), Vector3(cos(a) * 0.109, 0.448, -0.006 + sin(a) * 0.1025), 0.0035, n)
	# the vest's straps over the shoulders, from the chest plate's top corners to the pack's
	for s: float in [-1.0, 1.0]:
		if not mid: break
		var sp := ArtKit.spline([ToyArt.on_skin(TORSO, SQ_T, s * 0.1, 0.372, 1.0, 0.026)[0], Vector3(s * 0.116, 0.402, 0.064), Vector3(s * 0.124, 0.411, -0.004),
			Vector3(s * 0.116, 0.402, -0.072), ToyArt.on_skin(TORSO, SQ_T, s * 0.1, 0.366, -1.0, 0.04)[0]], 4 if fine else 2)
		_grey(k); k.sweep(sp, ArtKit.rrect(0.05, 0.01, 0.004, 2 if fine else 1), Vector2.ONE, Vector3.UP, true, true)

## the chest plate on the vest: its pectorals in one slate piece, a raised collar piece in its top middle (a slot under it,
## pointing down), a grey piece under them in its middle, a slate band low across it; the vest's straps buckled to its top
## corners
static func _chest(k: ArtKit, arm: String, under := true) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45; var vf := _vest_front()
	var half := [Vector2(0.0, 0.405), Vector2(0.044, 0.402), Vector2(0.058, 0.386), Vector2(0.078, 0.382), Vector2(0.114, 0.386), Vector2(0.136, 0.372),
		Vector2(0.147, 0.34), Vector2(0.15, 0.29), Vector2(0.144, 0.236), Vector2(0.126, 0.196), Vector2(0.092, 0.18), Vector2(0.062, 0.186), Vector2(0.04, 0.204), Vector2(0.0, 0.208)]
	_armor(k, arm); var top := plate(k, vf, ToyBot._rpoly(_sym(half), 0.01, 3 if fine else 1), 0.022, 0.008, 0.013, under)
	var bh := [Vector2(0.0, 0.17), Vector2(0.05, 0.165), Vector2(0.094, 0.152), Vector2(0.118, 0.14), Vector2(0.122, 0.106), Vector2(0.11, 0.086), Vector2(0.06, 0.08), Vector2(0.0, 0.078)]
	_armor(k, arm); var bt := plate(k, vf, ToyBot._rpoly(_sym(bh), 0.008, 2 if fine else 1), 0.018, 0.007, 0.007, under)   # the band
	if not mid: return
	_grey(k); plate(k, vf, ToyBot._rpoly(_sym([Vector2(0.0, 0.214), Vector2(0.036, 0.21), Vector2(0.07, 0.187), Vector2(0.075, 0.172), Vector2(0.04, 0.166), Vector2(0.0, 0.172)]), 0.006, 2), 0.022, 0.004, 0.004)
	_armor(k, arm); var tab := plate(k, top, ToyBot._rpoly(_sym([Vector2(0.0, 0.398), Vector2(0.04, 0.396), Vector2(0.051, 0.382), Vector2(0.048, 0.356), Vector2(0.027, 0.334),
		Vector2(0.016, 0.298), Vector2(0.0, 0.294)]), 0.005, 2), 0.012, 0.004, 0.002)   # the collar piece
	_dark(k); lay(k, tab, Vector2(0.0, 0.318), 0.0); ToyArt._rb(k, Vector3(0.016, 0.03, 0.004), Vector3(0, 0, 0.0008), 0.003, 1); k.pop()   # (its slot)
	k.paint("2b2f38", 0.1, 0.6); line(k, top, [Vector2(-0.051, 0.382), Vector2(-0.048, 0.356), Vector2(-0.027, 0.334), Vector2(-0.016, 0.298), Vector2(0.0, 0.292), Vector2(0.016, 0.298),
		Vector2(0.027, 0.334), Vector2(0.048, 0.356), Vector2(0.051, 0.382)], 0.0028)
	k.paint("2b2f38", 0.1, 0.6)
	for s: float in [-1.0, 1.0]:
		line(k, top, [Vector2(s * 0.018, 0.3), Vector2(s * 0.03, 0.252), Vector2(s * 0.04, 0.214)], 0.0032)   # (between the pectorals)
		if fine:
			line(k, top, [Vector2(s * 0.056, 0.362), Vector2(s * 0.118, 0.364), Vector2(s * 0.138, 0.334)], 0.0028)
			line(k, top, [Vector2(s * 0.058, 0.202), Vector2(s * 0.094, 0.193), Vector2(s * 0.126, 0.209), Vector2(s * 0.14, 0.246)], 0.003)
			line(k, bt, [Vector2(s * 0.03, 0.15), Vector2(s * 0.03, 0.096)], 0.0028)
	for s: float in [-1.0, 1.0]: buckle(k, top, Vector2(s * 0.1, 0.376), 0.034, 0.028, 0.0)   # the straps' buckles on its top corners

## the pack on its back: the vest's back, a thick grey shield; on it a slate plate (a slot at its top), the latch under it,
## vents and lines, the straps' buckles
static func _pack(k: ArtKit, arm: String, under := true) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45; var bk := _face_of(TORSO, SQ_T, -1.0)
	_grey(k); var top := plate(k, bk, ToyBot._rpoly(_sym(VEST_B), 0.016, 3 if fine else 1), 0.034, 0.008, 0.016, under)
	_armor(k, arm); var sl := plate(k, top, ToyBot._rpoly(_sym([Vector2(0.0, 0.362), Vector2(0.062, 0.362), Vector2(0.08, 0.345), Vector2(0.076, 0.29), Vector2(0.058, 0.25),
		Vector2(0.032, 0.226), Vector2(0.0, 0.22)]), 0.01, 2 if fine else 1), 0.014, 0.004, 0.004)
	if not mid: return
	_dark(k); lay(k, sl, Vector2(0.0, 0.322), 0.0); ToyArt._rb(k, Vector3(0.02, 0.042, 0.004), Vector3(0, 0, 0.001), 0.004, 1); k.pop()   # the slot
	lay(k, top, Vector2(0.0, 0.205), 0.0)   # the latch: a block, its lever and its hinge
	_grey(k, LIGHT); ToyArt._rb(k, Vector3(0.054, 0.066, 0.016), Vector3(0, 0, 0.008), 0.004, 2)
	if fine:
		_dark(k); ToyArt._rb(k, Vector3(0.034, 0.03, 0.004), Vector3(0, 0.012, 0.0165), 0.002, 1)
		_grey(k, LIGHT); ToyArt._rb(k, Vector3(0.014, 0.044, 0.009), Vector3(0, -0.008, 0.02), 0.003, 1)
		k.at(Vector3(0, -0.036, 0.014), Vector3(0, 0, PI / 2)); k.cyl(0.0065, 0.0065, 0.056, 8); k.pop()
	k.pop()
	k.paint("2b2c2a", 0.2, 0.6)
	for s: float in [-1.0, 1.0]:
		line(k, top, [Vector2(s * 0.094, 0.372), Vector2(s * 0.118, 0.3), Vector2(s * 0.09, 0.2), Vector2(s * 0.045, 0.112)], 0.0035)
		if fine:
			line(k, top, [Vector2(s * 0.112, 0.37), Vector2(s * 0.148, 0.33)], 0.003)
			for i in 3: line(k, top, [Vector2(s * (0.095 + 0.01 * i), 0.225 - 0.02 * i), Vector2(s * (0.118 + 0.01 * i), 0.248 - 0.02 * i)], 0.0045)   # vents
		buckle(k, top, Vector2(s * 0.1, 0.366), 0.034, 0.026, 0.0)

# ---------------- the helmet ----------------
## the helmet's rows, smoothed (what all its pieces lie on)
static func _hrows() -> Array:
	if _HR.is_empty(): _HR = ToyArt._smooth_rows(HELM, 4)
	return _HR
## a point on the helmet's shell round at a (0: its left side, PI/2: its front) at height y, and its outward way
static func _helm(a: float, y: float) -> Array:
	var R := _hrows(); return [ToyArt.skin(R, SQ_H, a, y), ToyArt.skin_normal(R, SQ_H, a, minf(y, 0.266))]
## where the band round the helmet runs at a: its middle's height, and how tall it is there (from the cheeks round behind)
static func _band_at(a: float) -> Vector2:
	var t := absf(wrapf(a - PI / 2.0, -PI, PI)) / (PI / 2.0)   # (0 at its front, 1 at its sides, 2 behind)
	if t <= 1.0: return Vector2(lerpf(0.058, 0.118, smoothstep(0.25, 0.95, t)), lerpf(0.04, 0.05, t))
	return Vector2(lerpf(0.118, 0.104, smoothstep(1.0, 2.0, t)), 0.05)
## how far round from its front the silver goes at y (its brow and temples, narrowing up to the crest over its top)
static func _silver_w(y: float, hw: float) -> float:
	var w := 2.05
	if y > 0.135: w = lerpf(2.05, PI / 2.0, smoothstep(0.135, 0.2, y))
	if y > 0.2: w = lerpf(PI / 2.0, 0.0, smoothstep(0.2, 0.248, y))
	var c := asin(minf(1.0, pow(CREST / maxf(hw, 0.0001), SQ_H / 2.0))) if hw > CREST else PI / 2.0   # (the crest: |x| < CREST)
	return maxf(w, c)

## the helmet on its neck: the slate shell, silver over its brow, temples and crest; the slate band round it behind, from
## ear to ear, coming down either cheek into the guard round its chin; the silver faceplate in that guard, the dark slot
## over it, the jaw vents; an ear piece either side; the neck's seal under it
static func _head(k: ArtKit, arm: String) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	var hs := func(a: float, y: float) -> Array: return _helm(a, y)
	var hf := _face_of(_hrows(), SQ_H, 1.0); var hb := _face_of(_hrows(), SQ_H, -1.0)
	_grey(k, "4c4e4b"); k.at(Vector3(0, -0.06, -0.008)); k.cyl(0.05, 0.048, 0.16, 16); k.pop()   # the neck
	if mid: k.at(Vector3(0, 0.0, -0.008)); k.torus(0.05, 0.0075, 16, 5); k.pop()
	k.paint("0d0e0f", 0.0, 0.9); k.ball(Vector3(0, 0.085, 0.012), Vector3(0.082, 0.05, 0.098), 12, 6)   # (dark inside it, where it shows)
	var lo: Array = []
	for r: Array in _hrows():
		if float(r[0]) < 0.1: lo.push_back(r)
	lo.push_back([0.1] + ToyArt._row_at(_hrows(), 0.1))
	_armor(k, arm); ToyArt.loft(k, lo, 28, SQ_H, 1, true, false)
	_dome(k, arm)
	# the band round it, from cheek to cheek behind
	var pts: Array = []; var ws: Array = []; var nb := k.sides(40)
	for j in nb + 1:
		var a := PI / 2.0 + 1.0 + (TAU - 2.0) * float(j) / nb; var b := _band_at(a); pts.push_back(Vector2(a, b.x)); ws.push_back(b.y)
	_armor(k, arm); rib(k, hs, pts, ws, 0.019, -0.002)
	# the guard round the faceplate: from either temple down the cheeks and round under the chin
	var U := _spl2([Vector2(-0.094, 0.16), Vector2(-0.1, 0.13), Vector2(-0.095, 0.103), Vector2(-0.082, 0.08), Vector2(-0.055, 0.062), Vector2(0.0, 0.054),
		Vector2(0.055, 0.062), Vector2(0.082, 0.08), Vector2(0.095, 0.103), Vector2(0.1, 0.13), Vector2(0.094, 0.16)], 4 if fine else 2)
	var uw: Array = []
	for q: Vector2 in U: uw.push_back(lerpf(0.034, 0.02, smoothstep(0.06, 0.15, q.y)))
	_armor(k, arm); rib(k, hf, U, uw, 0.017, -0.002)
	# the faceplate: silver, a ridge down its middle, lines from its eyes down to its mouth
	var half := [Vector2(0.0, 0.168), Vector2(0.045, 0.166), Vector2(0.074, 0.16), Vector2(0.088, 0.146), Vector2(0.09, 0.12), Vector2(0.085, 0.097),
		Vector2(0.072, 0.08), Vector2(0.048, 0.067), Vector2(0.0, 0.062)]
	k.paint(SILVER, 0.75, 0.22); var face := plate(k, hf, ToyBot._rpoly(_sym(half), 0.006, 2 if fine else 1), 0.008, 0.0025, 0.005)
	_dark(k); line(k, hf, [Vector2(-0.088, 0.17), Vector2(-0.05, 0.1735), Vector2(0.0, 0.1745), Vector2(0.05, 0.1735), Vector2(0.088, 0.17)], 0.0065, 0.0008)   # the slot over it
	if mid:
		k.paint("8f949c", 0.75, 0.28); ridge(k, face, [Vector2(0.0, 0.158), Vector2(0.0, 0.12), Vector2(0.0, 0.08)], 0.0042, 6)
		k.paint("4a4e55", 0.6, 0.4)
		for s: float in [-1.0, 1.0]: line(k, face, [Vector2(s * 0.084, 0.142), Vector2(s * 0.062, 0.114), Vector2(s * 0.032, 0.09), Vector2(s * 0.008, 0.081)], 0.003)
		k.paint(SILVER, 0.75, 0.22); rib(k, hf, _spl2([Vector2(-0.082, 0.177), Vector2(-0.04, 0.1805), Vector2(0.0, 0.181), Vector2(0.04, 0.1805), Vector2(0.082, 0.177)], 3), 0.007, 0.004, -0.0005)   # the brow's lip
	if not mid: return
	# the vent on its brow
	lay(k, hf, Vector2(0.0, 0.205), 0.0)
	k.paint(SILVER, 0.75, 0.22); ToyArt._rb(k, Vector3(0.036, 0.012, 0.008), Vector3(0, 0, 0.002), 0.003, 1)
	if fine: _dark(k); ToyArt._rb(k, Vector3(0.026, 0.004, 0.004), Vector3(0, 0, 0.0055), 0.001, 1)
	k.pop()
	for s: float in [-1.0, 1.0]:
		# the jaw vents: dark slots in the guard either side of the chin
		_dark(k)
		for i in (3 if fine else 2):
			var q := Vector2(s * (0.08 - 0.009 * i), 0.084 - 0.009 * i); var on: Array = hf.call(q.x, q.y)
			k.toward((on[0] as Vector3) + (on[1] as Vector3) * 0.0155, -(on[1] as Vector3), Vector3.UP); k.at(Vector3.ZERO, Vector3(0, 0, s * 0.75))
			ToyArt._rb(k, Vector3(0.0045, 0.02, 0.004), Vector3.ZERO, 0.0015, 1); k.pop(); k.pop()
		# the ear piece: a slate tab standing on the band over the ear, a hole near its top
		var ea := 0.0 if s > 0.0 else PI; var on2: Array = _helm(ea, 0.128)
		k.toward((on2[0] as Vector3) + (on2[1] as Vector3) * 0.017, -(on2[1] as Vector3), Vector3.UP)
		_armor(k, arm); ToyArt._rb(k, Vector3(0.04, 0.05, 0.01), Vector3(0, 0.004, 0.0), 0.01, 2)
		if fine: _dark(k); k.at(Vector3(0, 0.016, 0.006), Vector3(PI / 2, 0, 0)); k.cyl(0.0042, 0.0042, 0.003, 8); k.pop()
		k.pop()
	if fine:   # the grooves: the crest's edges over its top, two down its back to the band
		k.paint("2b2f38", 0.1, 0.6)
		for s: float in [-1.0, 1.0]:
			var cp: Array = []; var bp: Array = []
			for i in 9: var y := 0.19 + 0.0075 * i; cp.push_back(Vector2(s * CREST, y))
			for i in 9: var y := 0.255 - 0.014 * i; bp.push_back(Vector2(s * 0.03, y))
			line(k, hf, cp, 0.0028, 0.0012); line(k, hb, bp, 0.003, 0.0012)

## the dome over its lower shell: silver at its front (its brow and temples, narrowing up to the crest over its top), slate
## round its sides and back, a groove where they meet
static func _dome(k: ArtKit, arm: String) -> void:
	var R := _hrows(); var step := 0.008 if k.detail > 0.6 else (0.016 if k.detail > 0.45 else 0.034)
	var ys: Array = []; var y := 0.1
	while y < 0.2665: ys.push_back(y); y += step
	ys.push_back(0.2699)
	var ns := k.sides(26); var nl := k.sides(14); var e := 0.0012
	var rs: Array = []; var rl: Array = []; var ns2: Array = []; var nl2: Array = []; var edges: Array = [[], []]
	for yy: float in ys:
		var hw: float = ToyArt._row_at(R, yy)[0]; var w := minf(_silver_w(yy, hw), PI - 0.02)
		var a := PackedVector3Array(); var an := PackedVector3Array(); var b := PackedVector3Array(); var bn := PackedVector3Array()
		for j in ns + 1:
			var t := PI / 2.0 - w + 2.0 * w * float(j) / ns; var s: Array = _helm(t, yy); a.push_back(s[0]); an.push_back(s[1])
		for j in nl + 1:
			var t := PI / 2.0 + w + (TAU - 2.0 * w) * float(j) / nl; var s: Array = _helm(t, yy); b.push_back(s[0]); bn.push_back(s[1])
		rs.push_back(a); ns2.push_back(an); rl.push_back(b); nl2.push_back(bn)
		(edges[0] as Array).push_back(PI / 2.0 - w); (edges[1] as Array).push_back(PI / 2.0 + w)
	k.paint(SILVER, 0.75, 0.24); k.grid(rs, false, true, ns2)
	_armor(k, arm); k.grid(rl, false, true, nl2)
	if k.detail <= 0.45: return
	k.paint("2b2f38", 0.1, 0.6)
	for side in 2:
		var es: Array = edges[side]
		for i in ys.size() - 2:
			var p0: Array = _helm(es[i], ys[i]); var p1: Array = _helm(es[i + 1], ys[i + 1]); var n := ((p0[1] as Vector3) + (p1[1] as Vector3)).normalized()
			k.strip_line((p0[0] as Vector3) + n * e, (p1[0] as Vector3) + n * e, 0.0032, n)

# ---------------- the arms ----------------
## the upper arm (its length down -y, its front +z; built for its left arm, its outside +x): the sleeve, the shoulder's
## ball, a grey band under the shoulder pad and another over the elbow, a pocket on its outside between them, the elbow
static func _uarm(k: ArtKit, cloth: String) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	_grey(k, "4f504d"); k.ball(Vector3(0, 0.0, 0.0), Vector3(0.064, 0.064, 0.064), 14, 8)
	k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, UARM / UARM_DRAWN, 1.0))
	_suit(k, cloth); ToyArt.loft(k, UARM_ROWS, 22, SQ_L, 2, false, true)
	_grey(k); band(k, UARM_ROWS, SQ_L, -0.098, -0.128, 0.006, 22); band(k, UARM_ROWS, SQ_L, -0.176, -0.19, 0.005, 22)
	if fine:
		_dark(k)
		for i in 3: var y := -0.105 - 0.0085 * i; band(k, UARM_ROWS, SQ_L, y, y - 0.0014, 0.0068, 22)   # (its ribs)
	var out := _round_of(UARM_ROWS, SQ_L, 0.75, 0.064)
	if mid:
		_suit(k, cloth); var pk := plate(k, out, ToyBot._rpoly([Vector2(-0.024, -0.172), Vector2(0.024, -0.172), Vector2(0.026, -0.132), Vector2(-0.026, -0.132)], 0.006, 2), 0.008, 0.003, 0.003)   # the pocket
		if fine: k.paint("44452f", 0.0, 0.85); line(k, pk, [Vector2(0.0, -0.137), Vector2(0.0, -0.166)], 0.0035)
	if fine:
		var o2 := _round_of(UARM_ROWS, SQ_L, -2.2, 0.06)   # the folds over the elbow's inside
		fold(k, o2, Vector2(-0.02, -0.19), Vector2(0.025, -0.21), 0.006, 0.004); fold(k, o2, Vector2(-0.018, -0.145), Vector2(0.02, -0.165), 0.005)
	k.pop()
	_grey(k, "4f504d"); k.ball(Vector3(0.0, -UARM - 0.004, -0.018), Vector3(0.05, 0.045, 0.048), 12, 6)   # the elbow joint

## the shoulder pad's surface about the shoulder joint: u from its back to its front (metres round an egg Rz long), v up round
## its outside and on over the top (metres round at R0); a little under its outside it goes straight down
static func _pad_surf(R0: float, Rz: float) -> Callable:
	return func(u: float, v: float) -> Array:
		var b := clampf(u / Rz, -1.45, 1.45); var vc := -0.5 * R0; var ps := maxf(v, vc) / R0
		var p := Vector3(R0 * cos(ps) * cos(b), R0 * sin(ps) * cos(b), Rz * sin(b))
		var n := Vector3(p.x / (R0 * R0), p.y / (R0 * R0), p.z / (Rz * Rz)).normalized()
		if v < vc: p.y -= vc - v; n = Vector3(n.x, 0.0, n.z).normalized()
		return [p, n]

## the shoulder pad (a piece of its own on the shoulder joint: ToyFoes turns it half as far as the arm): a slate shell over
## the shoulder from its front to its back, round over its top, a second layer under its foot
static func _pad(k: ArtKit, arm: String, under := true) -> void:
	var fine := k.detail > 0.6
	_armor(k, arm)
	var low := plate(k, _pad_surf(0.078, 0.096), ToyBot._rpoly([Vector2(-0.088, -0.118), Vector2(0.088, -0.118), Vector2(0.094, -0.06), Vector2(-0.094, -0.06)], 0.011, 2), 0.011, 0.004, 0.004, under)
	var up := plate(k, _pad_surf(0.084, 0.1), ToyBot._rpoly([Vector2(-0.096, -0.076), Vector2(0.096, -0.076), Vector2(0.108, -0.016), Vector2(0.1, 0.064), Vector2(0.076, 0.128),
		Vector2(0.044, 0.162), Vector2(-0.044, 0.162), Vector2(-0.076, 0.128), Vector2(-0.1, 0.064), Vector2(-0.108, -0.016)], 0.015, 3 if fine else 1), 0.014, 0.005, 0.007, under)
	if k.detail > 0.45:
		k.paint("2b2f38", 0.1, 0.6); line(k, up, [Vector2(-0.098, -0.05), Vector2(-0.05, -0.054), Vector2(0.05, -0.054), Vector2(0.098, -0.05)], 0.0035)
		if fine:
			line(k, up, [Vector2(-0.09, 0.046), Vector2(-0.045, 0.054), Vector2(0.045, 0.054), Vector2(0.09, 0.046)], 0.003); line(k, low, [Vector2(-0.08, -0.09), Vector2(0.08, -0.09)], 0.003)

## the forearm (from the elbow down -y): the sleeve, the slate guard over its outside and front with its strap, the glove's cuff
static func _farm(k: ArtKit, cloth: String, arm: String) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, FARM / FARM_DRAWN, 1.0))
	_suit(k, cloth); ToyArt.loft(k, FARM_ROWS, 20, SQ_L, 2, true, true)
	var gd := _round_of(FARM_ROWS, SQ_L, 0.45, 0.055)
	_armor(k, arm); var top := plate(k, gd, ToyBot._rpoly([Vector2(-0.072, -0.188), Vector2(0.072, -0.188), Vector2(0.08, -0.06), Vector2(0.054, -0.01), Vector2(-0.054, -0.01), Vector2(-0.08, -0.06)], 0.012, 2 if fine else 1), 0.016, 0.005, 0.009)
	if mid:
		k.paint("2b2f38", 0.1, 0.6); line(k, top, [Vector2(0.0, -0.03), Vector2(0.0, -0.17)], 0.0035)
		if fine: line(k, top, [Vector2(-0.06, -0.05), Vector2(0.0, -0.032), Vector2(0.06, -0.05)], 0.003)
		_grey(k); band(k, FARM_ROWS, SQ_L, -0.15, -0.166, 0.021, 18)   # its strap
	k.paint(GLOVE, 0.0, 0.62, ArtKit.LEATHER); band(k, FARM_ROWS, SQ_L, -0.19, -0.226, 0.006, 18)   # the glove's cuff
	k.pop()

## a gloved hand (the wrist at its origin, the hand down -y): closed round a grip along x (FIST below the wrist: the
## fingers round its front, +z, the thumb over), or open
static func _hand(k: ArtKit, closed: bool) -> void:
	k.at(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * HAND_S); _hand_drawn(k, closed); k.pop()
static func _hand_drawn(k: ArtKit, closed: bool) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	k.paint(GLOVE, 0.0, 0.62, ArtKit.LEATHER)
	k.ball(Vector3(0, -0.012, -0.004), Vector3(0.036, 0.026, 0.03), 12, 6)   # the wrist into the hand
	if closed:
		ToyArt._rb(k, Vector3(0.076, 0.07, 0.03), Vector3(0, -0.05, -0.024), 0.012, 2)   # the palm, behind what it holds
		if not mid: ToyArt._rb(k, Vector3(0.074, 0.062, 0.05), Vector3(0, -FIST / HAND_S - 0.006, 0.012), 0.016, 1); return
		for i in 4:   # four fingers round it, each in three joints
			var x := -0.027 + 0.018 * i; var ln := 1.0 if i == 1 or i == 2 else 0.9
			var path := PackedVector3Array([Vector3(x, -0.086, -0.016), Vector3(x, -0.09, 0.012), Vector3(x, -0.07, 0.03) * Vector3(1, 1, ln), Vector3(x, -0.045, 0.027 * ln), Vector3(x, -0.034, 0.006)])
			k.tube(ArtKit.spline(Array(path), 2) if fine else path, PackedFloat32Array([0.0105, 0.0102, 0.0098, 0.0094, 0.009, 0.0088, 0.0085, 0.0082, 0.008]) if fine else PackedFloat32Array([0.0102, 0.0098, 0.0094, 0.009, 0.0085]), 8 if fine else 5, true)
		k.tube(PackedVector3Array([Vector3(0.038, -0.024, -0.026), Vector3(0.045, -0.044, -0.006), Vector3(0.034, -0.05, 0.02), Vector3(0.016, -0.046, 0.03)]), PackedFloat32Array([0.0125, 0.0118, 0.0108, 0.0098]), 8 if fine else 5, true)   # the thumb, over
		if fine: k.tube(PackedVector3Array([Vector3(-0.034, -0.088, -0.02), Vector3(0.034, -0.088, -0.02)]), 0.0105, 8, true)   # the knuckles' ridge
	else:
		ToyArt._rb(k, Vector3(0.076, 0.07, 0.03), Vector3(0, -0.05, 0.0), 0.012, 2)
		if not mid: return
		for i in 4:
			var x := -0.027 + 0.018 * i; var ln := 1.0 if i == 1 or i == 2 else 0.88
			k.tube(PackedVector3Array([Vector3(x, -0.082, 0.004), Vector3(x, -0.082 - 0.028 * ln, 0.01), Vector3(x, -0.082 - 0.05 * ln, 0.022)]), PackedFloat32Array([0.0098, 0.009, 0.0082]), 7 if fine else 5, true)
		k.tube(PackedVector3Array([Vector3(0.038, -0.028, 0.004), Vector3(0.05, -0.05, 0.018), Vector3(0.048, -0.07, 0.03)]), PackedFloat32Array([0.012, 0.011, 0.0095]), 7 if fine else 5, true)

# ---------------- the legs ----------------
## the thigh (down from the hip; its front +z; built for its left leg, its outside +x): the suit, two grey straps with their
## buckles (and the slate plate they hold over its outside and front, if it has it), folds, the joint's pin on its outside
static func _thigh(k: ArtKit, cloth: String, arm: String) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	_suit(k, cloth); ToyArt.loft(k, THIGH_ROWS, 22, SQ_L, 2, true, true)
	var fr := _round_of(THIGH_ROWS, SQ_L, PI / 2.0, 0.1)
	if fine:
		fold(k, fr, Vector2(0.0, -0.27), Vector2(0.06, -0.33), 0.008, 0.01); fold(k, fr, Vector2(0.01, -0.22), Vector2(0.065, -0.26), 0.007)
		var bk := _round_of(THIGH_ROWS, SQ_L, -PI / 2.0, 0.1)
		fold(k, bk, Vector2(-0.04, -0.36), Vector2(0.04, -0.4), 0.008, -0.006); fold(k, bk, Vector2(-0.03, -0.1), Vector2(0.05, -0.15), 0.006)
		var ins := _round_of(THIGH_ROWS, SQ_L, PI, 0.1); fold(k, ins, Vector2(-0.03, -0.05), Vector2(0.03, -0.12), 0.007, 0.006)
	for y: float in [-0.09, -0.17]:   # the straps, and their buckles in front
		_grey(k); band(k, THIGH_ROWS, SQ_L, y + 0.012, y - 0.012, 0.007, 22)
		if mid: buckle(k, fr, Vector2(-0.035, y), 0.026, 0.03, 0.007)
	if mid:
		var pn: Array = _round_of(THIGH_ROWS, SQ_L, 0.0, 0.1).call(-0.04, -0.235); _grey(k, "3e3f3c"); ToyBot._disc(k, pn[0], pn[1], 0.013, 0.008, 12)   # (a joint's pin)

## the slate plate over the thigh's outside and front, hung from the belt
static func _tplate(k: ArtKit, arm: String, under := true) -> void:
	var fine := k.detail > 0.6; var side := _round_of(THIGH_ROWS, SQ_L, 0.32, 0.106)
	_armor(k, arm)
	var top := plate(k, side, ToyBot._rpoly([Vector2(-0.13, 0.03), Vector2(0.128, 0.03), Vector2(0.134, -0.06), Vector2(0.13, -0.165), Vector2(0.078, -0.236), Vector2(-0.078, -0.236),
		Vector2(-0.13, -0.165), Vector2(-0.134, -0.06)], 0.016, 3 if fine else 1), 0.021, 0.006, 0.016, under)
	if k.detail > 0.45:   # its raised middle, a groove round it
		_armor(k, arm); var mp := plate(k, top, ToyBot._rpoly([Vector2(-0.088, 0.004), Vector2(0.088, 0.004), Vector2(0.094, -0.14), Vector2(0.056, -0.194), Vector2(-0.056, -0.194), Vector2(-0.094, -0.14)], 0.012, 2 if fine else 1), 0.006, 0.0025, 0.003)
		if fine:
			k.paint("2b2f38", 0.1, 0.6); line(k, top, [Vector2(-0.112, -0.17), Vector2(-0.068, -0.216), Vector2(0.068, -0.216), Vector2(0.112, -0.17)], 0.003)
			line(k, mp, [Vector2(-0.07, -0.06), Vector2(0.07, -0.06)], 0.0028)

## the shin (down from the knee): the suit baggy over it and bloused into the boot (a grey cuff, grey strips up its sides,
## laces, a buckled strap at the ankle), the slate knee pad (two holes), the joint's pins either side of the knee
static func _shin(k: ArtKit, cloth: String, arm: String) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	_suit(k, cloth); ToyArt.loft(k, SHIN_ROWS, 22, SQ_L, 2, true, false)
	var fr := _round_of(SHIN_ROWS, SQ_L, PI / 2.0, 0.09)
	if fine:   # the bagginess: folds round its foot, hanging over the boot, and up its front and sides
		for i in 11:
			var a := TAU * float(i) / 11.0 + 0.2; var y := -0.168 + 0.008 * sin(a * 3.0)
			var p := ToyArt.skin(SHIN_ROWS, SQ_L, a, y); var n := ToyArt.skin_normal(SHIN_ROWS, SQ_L, a, y)
			k.toward(p - n * 0.006, -n, Vector3.UP); k.ball(Vector3.ZERO, Vector3(0.02 + 0.005 * sin(a * 2.0), 0.024, 0.012), 8, 6); k.pop()
		fold(k, fr, Vector2(-0.06, -0.06), Vector2(0.05, -0.1), 0.009, 0.012); fold(k, fr, Vector2(-0.05, -0.12), Vector2(0.06, -0.145), 0.008)
		for a0: float in [0.0, PI, -PI / 2.0]:
			var sd := _round_of(SHIN_ROWS, SQ_L, a0, 0.09); fold(k, sd, Vector2(-0.035, -0.03), Vector2(0.045, -0.1), 0.008, 0.01); fold(k, sd, Vector2(-0.04, -0.11), Vector2(0.04, -0.15), 0.007)
	if mid:   # the flap behind the knee
		_suit(k, cloth); var fl := plate(k, _round_of(SHIN_ROWS, SQ_L, -PI / 2.0, 0.09), ToyBot._rpoly([Vector2(-0.026, 0.13), Vector2(0.026, 0.13), Vector2(0.024, -0.1), Vector2(-0.024, -0.1)], 0.01, 2), 0.01, 0.004, 0.003)
		if fine: k.paint("44452f", 0.0, 0.85); line(k, fl, [Vector2(0.0, 0.11), Vector2(0.0, -0.08)], 0.003)
	# the boot's shaft
	k.paint(BLACK, 0.05, 0.5, ArtKit.LEATHER); ToyArt.loft(k, BOOT_ROWS, 22, SQ_L, 2, false, false)
	_grey(k, LIGHT); band(k, BOOT_ROWS, SQ_L, -0.172, -0.205, 0.009, 22)   # its cuff
	var bf := _round_of(BOOT_ROWS, SQ_L, PI / 2.0, 0.08)
	if mid:
		for s: float in [-1.0, 1.0]:   # grey strips up its sides
			_grey(k); plate(k, _round_of(BOOT_ROWS, SQ_L, 0.0 if s > 0.0 else PI, 0.075), ToyBot._rpoly([Vector2(-0.026, -0.205), Vector2(0.026, -0.205), Vector2(0.024, -0.44), Vector2(-0.024, -0.44)], 0.006, 1), 0.006, 0.002)
		_grey(k); plate(k, _round_of(BOOT_ROWS, SQ_L, -PI / 2.0, 0.075), ToyBot._rpoly([Vector2(-0.03, -0.33), Vector2(0.03, -0.33), Vector2(0.036, -0.45), Vector2(-0.036, -0.45)], 0.008, 1), 0.006, 0.002)   # the heel's
		_grey(k); band(k, BOOT_ROWS, SQ_L, -0.392, -0.418, 0.008, 22); buckle(k, _round_of(BOOT_ROWS, SQ_L, 0.35, 0.075), Vector2(0.0, -0.405), 0.026, 0.03, 0.008)
	if fine:   # the laces: eyelets either side of the tongue, crossed between them
		k.paint("3a3b39", 0.0, 0.7)
		var ys := [-0.215, -0.25, -0.285, -0.32, -0.355, -0.385]
		for i in ys.size() - 1:
			var y0: float = ys[i]; var y1: float = ys[i + 1]
			ridge(k, bf, [Vector2(-0.02, y0), Vector2(0.02, y1)], 0.003, 4); ridge(k, bf, [Vector2(0.02, y0), Vector2(-0.02, y1)], 0.003, 4)
		_grey(k, LIGHT)
		for y: float in ys:
			for s: float in [-1.0, 1.0]: var on: Array = bf.call(s * 0.024, y); ToyArt.button(k, on[0], on[1], 0.0048, 0.002)
	# the knee pad and the joint's pins
	var kp := _round_of(SHIN_ROWS, SQ_L, PI / 2.0, 0.088)
	var kh := [Vector2(0.0, 0.14), Vector2(0.032, 0.136), Vector2(0.056, 0.12), Vector2(0.07, 0.094), Vector2(0.075, 0.056), Vector2(0.072, 0.014), Vector2(0.064, -0.024),
		Vector2(0.05, -0.048), Vector2(0.026, -0.06), Vector2(0.0, -0.063)]
	_armor(k, arm); var top := plate(k, kp, _sym(kh), 0.03, 0.009, 0.022)
	if mid:
		_armor(k, arm); var cap := plate(k, top, ToyBot._rpoly([Vector2(-0.05, 0.062), Vector2(0.05, 0.062), Vector2(0.05, 0.1), Vector2(0.03, 0.12), Vector2(-0.03, 0.12), Vector2(-0.05, 0.1)], 0.012, 2 if fine else 1), 0.005, 0.002, 0.002)   # its raised top
		k.paint("2b2f38", 0.1, 0.6); line(k, top, [Vector2(-0.066, 0.05), Vector2(-0.03, 0.056), Vector2(0.03, 0.056), Vector2(0.066, 0.05)], 0.0032)
		if fine: line(k, top, [Vector2(0.0, 0.04), Vector2(0.0, -0.04)], 0.0026)
		_dark(k)
		for s: float in [-1.0, 1.0]: var on: Array = cap.call(s * 0.02, 0.088); k.toward(on[0], -(on[1] as Vector3), Vector3.UP); k.cyl(0.0052, 0.0052, 0.002, 8); k.pop()
		_grey(k, "3e3f3c")
		for s: float in [-1.0, 1.0]: var a := 0.0 if s > 0.0 else PI; var p := ToyArt.skin(SHIN_ROWS, SQ_L, a, -0.01); var n := ToyArt.skin_normal(SHIN_ROWS, SQ_L, a, -0.01); ToyBot._disc(k, p + n * 0.002, n, 0.017, 0.009, 14)

## the boot's foot below the ankle: the black upper, its glossy toe cap, a grey strap over the instep with its buckle, the
## thick grey sole with its lugs and its heel
static func _foot(k: ArtKit) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	var rows: Array = FOOT
	if not mid: rows = ToyArt.thin_rows(rows, 5)
	elif not fine: rows = ToyArt.thin_rows(rows, 8)
	var m := k.sides(20); var rings: Array = []
	for r: Array in rows:
		var ring := PackedVector3Array()
		for j in m: ring.push_back(_foot_pt(float(r[0]), TAU * float(j) / m))
		rings.push_back(ring)
	k.paint(BLACK, 0.05, 0.5, ArtKit.LEATHER); k.grid(rings, true, true)
	k.cap(rings[0], Vector3(0, 0, 0.1)); k.cap(rings[rings.size() - 1], Vector3(0, 0, 0.0))
	k.ball(Vector3(0, -0.006, -0.008), Vector3(0.069, 0.062, 0.082), 12, 6)   # (the ankle, into the shaft)
	# the sole: wider than the boot, its edge rounded, its heel's step
	var sole := PackedVector2Array()
	for r: Array in rows: sole.push_back(Vector2(float(r[1]) + 0.009, float(r[0]) + (0.008 if float(r[0]) > 0.24 else (-0.004 if float(r[0]) < -0.09 else 0.0))))
	for i in range(rows.size() - 1, -1, -1): var r: Array = rows[i]; sole.push_back(Vector2(-float(r[1]) - 0.009, float(r[0]) + (0.008 if float(r[0]) > 0.24 else (-0.004 if float(r[0]) < -0.09 else 0.0))))
	k.paint(SOLE, 0.0, 0.85, ArtKit.LEATHER)
	k.at(Vector3(0, -ANKLE + 0.019, 0.0), Vector3(PI / 2, 0, 0)); k.extrude(sole, 0.038, 0.007 if mid else 0.0, 2 if fine else (1 if mid else 0)); k.pop()
	if mid:
		k.paint("3f403c", 0.0, 0.85, ArtKit.LEATHER); k.at(Vector3(0, -ANKLE + 0.004, -0.05)); ToyArt._rb(k, Vector3(0.13, 0.01, 0.08), Vector3.ZERO, 0.003, 1); k.pop()   # the heel's step
		# the strap over the instep, and its buckle on the outside
		var sp := PackedVector3Array()
		for j in 13: var a := -0.25 + (PI + 0.5) * float(j) / 12.0; sp.push_back(_foot_pt(0.07, a, 0.005))
		_grey(k); k.sweep(sp, ArtKit.rrect(0.008, 0.032, 0.003, 1), Vector2.ONE, Vector3(0, 0, 1), true, true)
		var bq := _foot_pt(0.07, 0.35, 0.011); _grey(k, LIGHT); k.toward(bq, -Vector3(cos(0.35), sin(0.35), 0.0), Vector3(0, 0, 1)); ToyArt._rb(k, Vector3(0.03, 0.026, 0.006), Vector3.ZERO, 0.003, 1); k.pop()
	if fine:
		k.paint("151515", 0.15, 0.3, ArtKit.LEATHER); k.at(Vector3(0, -0.04, 0.198), Vector3(0.3, 0, 0), Vector3(1.0, 0.62, 1.0)); k.ball(Vector3.ZERO, Vector3(0.06, 0.062, 0.06), 12, 6); k.pop()   # the toe cap
		k.paint(SOLE, 0.0, 0.85, ArtKit.LEATHER)
		for i in 8:   # the lugs round the sole's edge
			var z := -0.07 + 0.042 * i; var hw: float = _lerp_rows(FOOT, z)[0]
			for s: float in [-1.0, 1.0]: k.at(Vector3(s * (hw + 0.013), -ANKLE + 0.012, z)); ToyArt._rb(k, Vector3(0.012, 0.018, 0.026), Vector3.ZERO, 0.003, 1); k.pop()

## rows [at, numbers...] interpolated at x (straight between the two about it)
static func _lerp_rows(rows: Array, x: float) -> Array:
	var lo: Array = rows[0]; var hi: Array = rows[rows.size() - 1]
	if x <= float(lo[0]): return lo.slice(1)
	for i in rows.size() - 1:
		var a: Array = rows[i]; var b: Array = rows[i + 1]
		if x <= float(b[0]):
			var t := (x - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-5); var out: Array = []
			for c in range(1, a.size()): out.push_back(lerpf(a[c], b[c], t))
			return out
	return hi.slice(1)
## a point on the boot's foot at z round at a (0: its left side, PI/2: its top), pushed out by out
static func _foot_pt(z: float, a: float, out := 0.0) -> Vector3:
	var r := _lerp_rows(FOOT, z); var hw: float = r[0]; var top: float = r[1]; var bot := -ANKLE + 0.036; var mid := (top + bot) * 0.5
	var c := cos(a); var s := sin(a)
	var x := hw * signf(c) * pow(absf(c), 0.7); var y := mid + (top - mid) * pow(s, 0.8) if s >= 0.0 else mid - (mid - bot) * pow(-s, 0.35)
	var n := Vector3(x / maxf(hw, 0.001), (y - mid) / maxf(absf(top - mid), 0.001), 0.0).normalized()
	return Vector3(x, y, z) + n * out

# ---------------- its guns (the grip's middle at the origin, its barrel along +z, up +y) ----------------
## the black carbine: stock, receiver, rail and sights, the handguard, barrel and muzzle brake, the curved magazine, the grip
## and the trigger in its guard
static func _carbine(k: ArtKit) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	k.paint(GUNC, 0.25, 0.5)
	k.at(Vector3.ZERO, Vector3(-0.3141, 0, 0)); ToyArt._rb(k, Vector3(0.032, 0.11, 0.044), Vector3(0, -0.01, 0.0), 0.01, 2); k.pop()   # the grip
	ToyArt._rb(k, Vector3(0.048, 0.07, 0.24), Vector3(0, 0.075, 0.045), 0.008, 2)   # the receiver
	ToyArt._rb(k, Vector3(0.026, 0.014, 0.23), Vector3(0, 0.116, 0.05), 0.003, 1)   # the rail
	if mid:
		ToyArt._rb(k, Vector3(0.022, 0.03, 0.03), Vector3(0, 0.135, -0.04), 0.004, 1)   # the back sight
		ToyArt._rb(k, Vector3(0.016, 0.04, 0.016), Vector3(0, 0.12, 0.32), 0.003, 1)   # the front sight
	k.at(Vector3(0, 0.075, 0.165), Vector3(PI / 2, 0, 0)); k.cyl(0.03, 0.028, 0.18, k.sides(8) if mid else 6, true, false); k.pop()   # the handguard
	if fine:
		k.paint("1b1c1e", 0.2, 0.6)
		for i in 5: ToyArt._rb(k, Vector3(0.064, 0.008, 0.014), Vector3(0, 0.075, 0.19 + 0.03 * i), 0.002, 1)   # its slots
	k.paint("3a3d42", 0.6, 0.35)
	k.at(Vector3(0, 0.083, 0.34), Vector3(PI / 2, 0, 0)); k.cyl(0.01, 0.01, 0.12, 10); k.pop()   # the barrel
	k.at(Vector3(0, 0.083, 0.445), Vector3(PI / 2, 0, 0)); k.cyl(0.015, 0.015, 0.045, 10); k.pop()   # the muzzle brake
	if fine:
		_dark(k)
		for i in 3: ToyArt._rb(k, Vector3(0.032, 0.005, 0.006), Vector3(0, 0.083, 0.455 + 0.012 * i), 0.001, 1)
	k.paint(GUNC, 0.25, 0.5)
	var mag := PackedVector3Array([Vector3(0, 0.05, 0.075), Vector3(0, -0.02, 0.083), Vector3(0, -0.09, 0.105), Vector3(0, -0.13, 0.125)])
	k.sweep(mag, ArtKit.rrect(0.03, 0.06, 0.006, 2 if mid else 1), Vector2.ONE, Vector3(0, 0, 1), true, true)   # the magazine, curving forward
	if mid:
		k.tube(PackedVector3Array([Vector3(0, 0.045, 0.002), Vector3(0, 0.0, 0.02), Vector3(0, -0.002, 0.05), Vector3(0, 0.04, 0.065)]), 0.0045, 6, true)   # the trigger guard
		k.tube(PackedVector3Array([Vector3(0, 0.04, 0.026), Vector3(0, 0.022, 0.03), Vector3(0, 0.012, 0.024)]), 0.004, 6, true)   # the trigger
	# the stock: its tube back from the receiver, the butt and its cheek rest
	k.at(Vector3(0, 0.09, -0.22), Vector3(PI / 2, 0, 0)); k.cyl(0.013, 0.013, 0.15, 10); k.pop()
	ToyArt._rb(k, Vector3(0.042, 0.115, 0.07), Vector3(0, 0.055, -0.235), 0.01, 2)
	if mid: ToyArt._rb(k, Vector3(0.036, 0.026, 0.12), Vector3(0, 0.1, -0.17), 0.008, 1)

## the little pump water gun (the room's own, in the figure's hand): clear blue, the orange nozzle and lime collar, the
## clear pump tube under the barrel (its orange pump is a piece of its own: _wpump), the orange carry handle, the white
## frame, grip and trigger guard, an orange trigger
static func _water(k: ArtKit) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	k.paint("eef0f2", 0.0, 0.35)
	k.at(Vector3.ZERO, Vector3(-0.3141, 0, 0)); ToyArt._rb(k, Vector3(0.034, 0.11, 0.046), Vector3(0, -0.01, 0.0), 0.012, 2); k.pop()   # the grip
	ToyArt._rb(k, Vector3(0.05, 0.03, 0.2), Vector3(0, 0.04, 0.06), 0.008, 2)   # the frame
	k.paint("5aa6dd", 0.1, 0.18)
	ToyArt._rb(k, Vector3(0.062, 0.075, 0.2), Vector3(0, 0.09, 0.03), 0.016, 2)   # the clear blue body
	k.at(Vector3(0, 0.085, 0.13), Vector3(PI / 2, 0, 0)); k.cyl(0.026, 0.026, 0.23, k.sides(14)); k.pop()   # the barrel
	k.paint("8ec5ea", 0.1, 0.18); k.at(Vector3(0, 0.03, 0.13), Vector3(PI / 2, 0, 0)); k.cyl(0.013, 0.013, 0.23, 10); k.pop()   # the pump's tube
	k.paint("a6d23a", 0.0, 0.4); k.at(Vector3(0, 0.085, 0.345), Vector3(PI / 2, 0, 0)); k.cyl(0.031, 0.031, 0.028, k.sides(14)); k.pop()   # the lime collar
	k.paint("f47a20", 0.0, 0.4)
	k.at(Vector3(0, 0.085, 0.37), Vector3(PI / 2, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.03, 0.0), Vector2(0.03, 0.02), Vector2(0.022, 0.05), Vector2(0.016, 0.06), Vector2(0.0, 0.06)]), 14); k.pop()   # the nozzle
	if mid:
		var hd := PackedVector3Array([Vector3(0, 0.12, -0.05), Vector3(0, 0.165, -0.02), Vector3(0, 0.168, 0.07), Vector3(0, 0.122, 0.11)])
		k.sweep(ArtKit.spline(Array(hd), 3), ArtKit.rrect(0.02, 0.016, 0.006, 2), Vector2.ONE, Vector3(0, 0, 1), true, true)   # the carry handle
		k.paint("eef0f2", 0.0, 0.35); k.tube(PackedVector3Array([Vector3(0, 0.03, 0.005), Vector3(0, -0.01, 0.025), Vector3(0, -0.008, 0.06), Vector3(0, 0.03, 0.075)]), 0.005, 6, true)   # its guard
		k.paint("f47a20", 0.0, 0.4); k.tube(PackedVector3Array([Vector3(0, 0.03, 0.03), Vector3(0, 0.012, 0.034), Vector3(0, 0.004, 0.028)]), 0.0045, 6, true)
	if fine:
		k.paint("1d3f6a", 0.0, 0.4); ToyArt._rb(k, Vector3(0.016, 0.02, 0.03), Vector3(0, 0.12, 0.31), 0.004, 1)   # the sight
		k.paint("2f6fb0", 0.05, 0.25)
		for i in 3: k.at(Vector3(0, 0.128, -0.04 + 0.05 * i)); k.cyl(0.008, 0.008, 0.008, 8); k.pop()   # the studs on its top
## ...its pump (it rides the pump's tube: W_PUMP its middle at rest), orange, ribbed for the fingers
static func _wpump(k: ArtKit) -> void:
	k.paint("f47a20", 0.0, 0.42)
	k.at(Vector3(0, 0.0, -0.06), Vector3(PI / 2, 0, 0)); k.cyl(0.024, 0.024, 0.12, k.sides(12)); k.pop()
	if k.detail > 0.6:
		for i in 5: k.at(Vector3(0, 0.0, -0.045 + 0.022 * i)); k.torus(0.025, 0.004, 12, 4); k.pop()
		k.paint("c55a10", 0.0, 0.5); ToyArt._rb(k, Vector3(0.012, 0.01, 0.1), Vector3(0, -0.024, 0.0), 0.003, 1)

## the toy parachute (its risers' foot at the origin, up +y): a canopy of eight gores, white and the armour's colour, its
## lines down to two risers
static func _chute(k: ArtKit, arm: String) -> void:
	var mid := k.detail > 0.45; var gores := 8; var m := 3 if mid else 2
	var prof := [[0.7, 0.86], [0.66, 0.98], [0.56, 1.09], [0.4, 1.17], [0.2, 1.21], [0.0, 1.225]]   # [radius, height]
	for g in gores:
		var a0 := TAU * g / gores; var a1 := TAU * (g + 1) / gores; var rows: Array = []
		for pi in prof.size():
			var pr: Array = prof[pi]; var ring := PackedVector3Array()
			for j in m + 1:
				var t := float(j) / m; var a := lerpf(a0, a1, t); var bil := 1.0 + 0.05 * sin(t * PI) * (1.0 - float(pi) / prof.size())
				ring.push_back(Vector3(cos(a) * float(pr[0]) * bil, float(pr[1]) - (0.035 * sin(t * PI) if pi == 0 else 0.0), sin(a) * float(pr[0]) * bil))
			rows.push_back(ring)
		if g % 2 == 0: k.paint(CHUTE, 0.0, 0.7, ArtKit.CLOTH)
		else: k.paint(arm, 0.0, 0.7, ArtKit.CLOTH)
		var am := (a0 + a1) * 0.5; var out := Vector3(cos(am), 1.2, sin(am)).normalized()
		k.grid(rows, false, true, [], PackedFloat32Array(), false, out); k.grid(rows, false, true, [], PackedFloat32Array(), false, -out)
	k.paint("d8d4c6", 0.0, 0.8)
	for g in gores:   # the lines, from each seam down to its side's riser
		var a := TAU * g / gores; var p := Vector3(cos(a) * 0.7, 0.86, sin(a) * 0.7); var r := Vector3(0.09 if cos(a) >= 0.0 else -0.09, 0.13, 0.0)
		if mid: k.tube(PackedVector3Array([r, p]), 0.0032, 4, false)
		else: k.strip_line(r, p, 0.008, Vector3(0, 0, 1))
	_grey(k)
	for s: float in [-1.0, 1.0]: k.tube(PackedVector3Array([Vector3(s * 0.06, -0.02, 0.0), Vector3(s * 0.09, 0.135, 0.0)]), 0.009, 5, true)   # the risers

# ---------------- its meshes ----------------
const DETAIL := [1.0, 0.55, 0.3]
const TINTED := ["pelvis", "torso", "chest", "pack", "head", "uarm", "pad", "farm", "thigh", "tplate", "shin", "chute"]
## a piece of it at a level of detail (0 near, 1 a little way off, 2 far: what its far meshes are made of) in its colours
## (TINT's form: suit_armour). The pieces that come off as it breaks are pieces of their own: the chest plate, the pack, the
## thigh plates (on the torso and the thighs). Each is made once: a right one is its left one mirrored, one in another
## side's colours its own painted again (made, they are the same shape)
static var _made := {}
static func part(name: String, lod := 0, tint := TINT) -> ArrayMesh:
	var right := name.ends_with("_r"); var base := name.trim_suffix("_r").trim_suffix("_l"); var tinted := base in TINTED
	var key := "%s%s_%d" % [name, ("_" + tint) if tinted else "", lod]
	if _made.has(key): return _made[key]
	var m: ArrayMesh
	if tinted and tint != TINT: m = _recolor(part(name, lod, TINT), tint)
	elif right: m = _mirror(part(name.trim_suffix("_r") + "_l", lod, tint))
	else: m = _make(base, lod, tint)
	if m != null: m.set_meta("built", true)   # (RaceArt.arrays keeps what it reads of it)
	_made[key] = m
	return m
## the right one of a pair: its left one with x turned over (its triangles turned round with it)
static func _mirror(m: ArrayMesh) -> ArrayMesh:
	var a: Array = RaceArt.arrays(m).duplicate(); var vs := PackedVector3Array(a[Mesh.ARRAY_VERTEX]); var ns := PackedVector3Array(a[Mesh.ARRAY_NORMAL]); var ix := PackedInt32Array(a[Mesh.ARRAY_INDEX])
	for i in vs.size(): vs[i].x = -vs[i].x; ns[i].x = -ns[i].x
	for i in range(0, ix.size(), 3): var t := ix[i + 1]; ix[i + 1] = ix[i + 2]; ix[i + 2] = t
	a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_INDEX] = ix
	var out := ArrayMesh.new(); out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return out
## a piece in TINT's colours painted in another's: its suit's colour and its armour's swapped for the tint's
static func _recolor(m: ArrayMesh, tint: String) -> ArrayMesh:
	var a: Array = RaceArt.arrays(m).duplicate(); var cs := PackedColorArray(a[Mesh.ARRAY_COLOR])
	var s0 := Color(SUIT); var a0 := Color(ARMOR); var s1 := Color(tint.get_slice("_", 0)); var a1 := Color(tint.get_slice("_", 1))
	for i in cs.size():
		var c := cs[i]
		if absf(c.r - s0.r) + absf(c.g - s0.g) + absf(c.b - s0.b) < 0.002: cs[i] = Color(s1.r, s1.g, s1.b, c.a)
		elif absf(c.r - a0.r) + absf(c.g - a0.g) + absf(c.b - a0.b) < 0.002: cs[i] = Color(a1.r, a1.g, a1.b, c.a)
	a[Mesh.ARRAY_COLOR] = cs
	var out := ArrayMesh.new(); out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return out
## a left one (or one of its own) made
static func _make(base: String, lod: int, tint: String) -> ArrayMesh:
	var cloth := tint.get_slice("_", 0); var arm := tint.get_slice("_", 1)
	var make: Callable
	match base:
		"pelvis": make = func(k: ArtKit) -> void: _pelvis(k, cloth)
		"torso": make = func(k: ArtKit) -> void: _torso(k, cloth, arm)
		"chest": make = func(k: ArtKit) -> void: _chest(k, arm)
		"pack": make = func(k: ArtKit) -> void: _pack(k, arm)
		"head": make = func(k: ArtKit) -> void: _head(k, arm)
		"uarm": make = func(k: ArtKit) -> void: _uarm(k, cloth)
		"pad": make = func(k: ArtKit) -> void: _pad(k, arm)
		"farm": make = func(k: ArtKit) -> void: _farm(k, cloth, arm)
		"thigh": make = func(k: ArtKit) -> void: _thigh(k, cloth, arm)
		"tplate": make = func(k: ArtKit) -> void: _tplate(k, arm)
		"shin": make = func(k: ArtKit) -> void: _shin(k, cloth, arm)
		"foot": make = func(k: ArtKit) -> void: _foot(k)
		"grip": make = func(k: ArtKit) -> void: _hand(k, true)
		"open": make = func(k: ArtKit) -> void: _hand(k, false)
		"smg": make = func(k: ArtKit) -> void: _carbine(k)
		"shotgun": make = func(k: ArtKit) -> void: _water(k)
		"wpump": make = func(k: ArtKit) -> void: _wpump(k)
		"chute": make = func(k: ArtKit) -> void: _chute(k, arm)
	var sy := 1.0
	match base:
		"thigh", "tplate": sy = THIGH / THIGH_DRAWN
		"shin": sy = SHIN / SHIN_DRAWN
	var k := ArtKit.new(); k.detail = DETAIL[lod]
	if sy != 1.0: k.push(Transform3D(Basis.from_scale(Vector3(1, sy, 1)), Vector3.ZERO))
	make.call(k)
	return k.mesh()

# ---------------- its rig ----------------
## its body as nodes under root: the pelvis (the hips and belt) with the upper body on it (the torso, the head and its
## helmet, both arms with their shoulder pads, the gun with its pump if it is the water gun, the parachute folded away in
## the pack); the legs. Returned by name, with the list of its pieces. m: its art material (null: a rig only measured)
static func fig_rig(root: Node3D, m: Material, tint := TINT, role := "smg", lod := 0) -> Dictionary:
	var R := {"root": root, "tint": tint, "role": role, "parts": [], "lod": lod, "hands": {"l": "grip", "r": "grip"}}
	var add := func(parent: Node3D, mesh_name: String, nm: String) -> MeshInstance3D:
		var mi := MeshInstance3D.new(); mi.mesh = part(mesh_name, lod, tint); mi.material_override = m; mi.name = nm; parent.add_child(mi)
		(R.parts as Array).push_back([mi, mesh_name]); return mi
	var pel := Node3D.new(); pel.name = "Pelvis"; root.add_child(pel); pel.position = Vector3(0, HIP.y, 0); R.pelvis = pel
	R.hips = add.call(pel, "pelvis", "Hips")
	var up := Node3D.new(); up.name = "Upper"; pel.add_child(up); up.position = Vector3(0, WAIST, 0); R.upper = up
	R.torso = add.call(up, "torso", "Torso"); R.chest = add.call(up, "chest", "Chest"); R.pack = add.call(up, "pack", "Pack")
	var hd := Node3D.new(); hd.name = "Head"; up.add_child(hd); hd.position = NECK; R.head = hd
	R.helmet = add.call(hd, "head", "Helmet")
	for sd: String in ["l", "r"]:
		R["uarm_" + sd] = add.call(up, "uarm_" + sd, "UArm_" + sd); R["pad_" + sd] = add.call(up, "pad_" + sd, "Pad_" + sd)
		R["farm_" + sd] = add.call(up, "farm_" + sd, "FArm_" + sd); R["hand_" + sd] = add.call(up, "grip_" + sd, "Hand_" + sd)
	R.gun = add.call(up, role, "Gun")
	if role == "shotgun": R.pump = add.call(R.gun, "wpump", "Pump"); (R.pump as Node3D).position = W_PUMP
	for sd: String in ["l", "r"]:
		R["thigh_" + sd] = add.call(root, "thigh_" + sd, "Thigh_" + sd); R["tplate_" + sd] = add.call(R["thigh_" + sd], "tplate_" + sd, "TPlate_" + sd)
		R["shin_" + sd] = add.call(root, "shin_" + sd, "Shin_" + sd)
		R["foot_" + sd] = add.call(root, "foot_" + sd, "Foot_" + sd)
	var ch := Node3D.new(); ch.name = "Chute"; up.add_child(ch); ch.position = CHUTE_AT; ch.visible = false; R.chute = ch
	R.canopy = add.call(ch, "chute", "Canopy")
	pose(R, stand(role))
	return R

static func _rename(R: Dictionary, mi: MeshInstance3D, nm: String) -> void:
	for it: Array in R.parts:
		if it[0] == mi: it[1] = nm

## its pieces as fine as lod says (0 near, 1 a little way off; 2 is what the far meshes are made of)
static func set_lod(R: Dictionary, lod: int) -> void:
	if int(R.lod) == lod: return
	R.lod = lod
	for it: Array in R.parts: (it[0] as MeshInstance3D).mesh = part(str(it[1]), lod, str(R.tint))

## the parachute: how far out (0 folded away in the pack, 1 open over it) and how it sways (radians)
static func set_chute(R: Dictionary, f: float, sway := 0.0) -> void:
	var ch: Node3D = R.chute
	ch.visible = f > 0.02
	if not ch.visible: return
	var o := smoothstep(0.0, 1.0, f); var w := 0.12 + 0.88 * o * (1.0 + 0.12 * sin(o * PI))   # (it billows out wider for a moment as it opens)
	var up: Node3D = R.upper   # (it hangs over it upright, whatever its body does)
	ch.basis = Basis.from_euler(Vector3(-up.rotation.x + sway * 0.4, 0.0, sway)) * Basis.from_scale(Vector3(w, 0.2 + 0.8 * o, w))

# ---------------- its poses (the upper body's things in its frame, the feet in its root's) ----------------
## the gun's frame with its grip at g, its barrel along axis, its top up as near up_hint as can be
static func gun_xf(g: Vector3, axis: Vector3, up_hint: Vector3) -> Transform3D: return ToyArt.rifle_xf(g, axis, up_hint)
## the right hand round a gun's grip (gf: the gun's frame), its wrist behind it
static func hold_grip(gf: Transform3D, wrist := Vector3(0.0, 0.35, -1.0)) -> Transform3D:
	var x := (gf.basis * GRIP_AX).normalized(); var w := gf.basis * wrist; var y := (w - x * w.dot(x)).normalized(); var z := x.cross(y)
	return Transform3D(Basis(x, y, z), gf.origin + y * FIST)
## the left hand round its fore end at q (in the gun's frame), its wrist toward `wrist` (in the upper body's frame)
static func hold_fore(gf: Transform3D, q: Vector3, wrist: Vector3) -> Transform3D:
	var x := gf.basis.z.normalized(); var y := (wrist - x * wrist.dot(x)).normalized(); var z := x.cross(y)
	return Transform3D(Basis(x, y, z), gf * q + y * FIST)
static func _foot_xf(at: Vector3, yaw: float, pitch := 0.0) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), at)

## standing, its gun at the low ready across it (its muzzle down and to its left), its feet a little apart
static func stand(role := "smg") -> Dictionary:
	var gf := gun_xf(Vector3(-0.06, 0.09, 0.18), Vector3(0.5, -0.36, 0.88), Vector3(0, 1, 0))
	var P := {"pelvis": Vector3(0, HIP.y - 0.008, 0), "prot": Vector3.ZERO, "urot": Vector3.ZERO, "hrot": Vector3.ZERO, "gun": gf, "pump": 0.0, "fore": 1.0,
		"hand_r": hold_grip(gf), "hand_l": hold_fore(gf, FORE[role], Vector3(0.5, -0.6, -0.4)), "pole_r": Vector3(-0.35, -0.2, -1.0), "pole_l": Vector3(0.3, -0.3, -1.0),
		"grip_l": "grip", "grip_r": "grip",
		"foot_l": _foot_xf(Vector3(0.118, ANKLE, 0.0), 0.12), "foot_r": _foot_xf(Vector3(-0.118, ANKLE, 0.0), -0.12), "knee_l": Vector3(0.12, 0.0, 1.0), "knee_r": Vector3(-0.12, 0.0, 1.0)}
	return P

## aiming at something pitch up (radians) straight ahead of its feet: the stock in its right shoulder (the water gun's back
## at its chest), its upper body turned away to its right (AIM_TURN: its left shoulder forward), its head turned back to
## the sights and down to them, its feet apart, the left forward. hips: how its hips are turned (running, as its legs
## have them), the gun on its mark all the same
static func aim(pitch: float, role := "smg", hips := AIM_HIPS) -> Dictionary:
	var P := stand(role); var urot := Vector3(0.0, AIM_TURN - hips.y, 0.0)
	var dir := (Basis.from_euler(hips) * Basis.from_euler(urot)).inverse() * Vector3(0.0, sin(pitch), cos(pitch))
	var gf := gun_xf(Vector3.ZERO, dir, Vector3(0, 1, 0)); var back: Vector3 = BUTT[role]
	var pocket := SHOULDER_POCKET if role == "smg" else Vector3(-0.1, 0.22, 0.17)
	gf.origin = pocket - gf.basis * back
	P.gun = gf; P.urot = urot; P.prot = hips; P.hrot = Vector3(0.1 - pitch * 0.8 - hips.x, -AIM_TURN - 0.05, 0.08)   # (its head over the stock, as level as its hips let it)
	P.hand_r = hold_grip(gf); P.hand_l = hold_fore(gf, FORE[role], Vector3(0.2, -1.0, -0.15))
	P.pole_r = Vector3(-1.0, -0.6, -0.3); P.pole_l = Vector3(0.3, -1.0, -0.2)
	P.pelvis = Vector3(0, HIP.y - 0.05, 0.0)
	P.foot_l = _foot_xf(Vector3(0.14, ANKLE, 0.16), 0.15); P.knee_l = Vector3(0.2, 0.0, 1.0)
	P.foot_r = _foot_xf(Vector3(-0.16, ANKLE, -0.15), -0.45); P.knee_r = Vector3(-0.4, 0.0, 1.0)
	return P

## running with its gun at the low ready (ph: the stride's phase, radians; amp: how long its stride, 0 still)
static func run(ph: float, amp := 1.0, role := "smg") -> Dictionary:
	var P := stand(role); var bob := absf(sin(ph)) * 0.035 * amp
	P.pelvis = Vector3(0, HIP.y - 0.075 * amp + bob, 0.03 * amp); P.prot = Vector3(0.1 * amp, 0.12 * sin(ph) * amp, 0.0)   # (its knees bent: a foot at either end of its stride is in its leg's reach)
	P.urot = Vector3(0.08 * amp, -0.16 * sin(ph) * amp, 0.0); P.hrot = Vector3(-0.1 * amp, 0.1 * sin(ph) * amp, 0.0)
	var gf: Transform3D = P.gun; gf.origin += Vector3(0.0, 0.015 * cos(ph * 2.0) * amp, 0.02 * amp); P.gun = gf
	P.hand_r = hold_grip(gf); P.hand_l = hold_fore(gf, FORE[role], Vector3(0.5, -0.6, -0.4))
	_stride(P, ph, amp)
	return P
static func _stride(P: Dictionary, ph: float, amp: float) -> void:
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0; var q := ph + (0.0 if sd == "l" else PI)
		var lift := maxf(0.0, -sin(q)) * 0.22 * amp; var z := 0.3 * cos(q) * amp + 0.04 * amp
		P["foot_" + sd] = _foot_xf(Vector3(s * 0.115, ANKLE + 0.003 + lift, z), s * 0.06, (0.55 * maxf(0.0, -sin(q)) - 0.25 * maxf(0.0, cos(q)) * maxf(0.0, sin(q))) * amp)
		P["knee_" + sd] = Vector3(s * 0.08, 0.0, 1.0)

## firing as it goes (sidestepping in a fight): its legs running, the rest of it aiming
static func aim_run(ph: float, amp: float, pitch: float, role := "smg") -> Dictionary:
	var P := run(ph, amp, role); var A := aim(pitch, role, P.prot)
	for key: String in ["urot", "hrot", "gun", "hand_r", "hand_l", "pole_r", "pole_l"]: P[key] = A[key]
	return P

## in the air (a jump): its knees drawn up, the right foot back
static func air(role := "smg") -> Dictionary:
	var P := stand(role)
	P.foot_l = _foot_xf(Vector3(0.12, 0.42, 0.12), 0.08, -0.25); P.knee_l = Vector3(0.1, 0.3, 1.0)
	P.foot_r = _foot_xf(Vector3(-0.12, 0.3, -0.14), -0.08, 0.6); P.knee_r = Vector3(-0.1, 0.0, 1.0)
	P.urot = Vector3(0.1, 0.0, 0.0); P.hrot = Vector3(-0.1, 0.0, 0.0)
	return P

## hanging under its parachute: its legs together, toes down; its left hand up on a riser, its right hand out with the gun
## at what it shoots at (pitch)
static func glide(pitch: float, role := "smg") -> Dictionary:
	var P := stand(role); var dir := Vector3(0.0, sin(pitch), cos(pitch))
	var gf := gun_xf(Vector3(-0.17, 0.27, 0.38), dir, Vector3(0, 1, 0))
	P.gun = gf; P.hand_r = hold_grip(gf); P.pole_r = Vector3(-0.8, -0.6, -0.4); P.fore = 0.0
	P.hand_l = Transform3D(Basis(Vector3(0, 1, 0), Vector3(-0.35, 0, -1).normalized(), Vector3(0, 1, 0).cross(Vector3(-0.35, 0, -1).normalized())), Vector3(0.11, 0.7, -0.08) + Vector3(-0.35, 0, -1).normalized() * FIST)
	P.pole_l = Vector3(1.0, -0.2, -0.3)
	P.urot = Vector3(0.06, 0.0, 0.0); P.hrot = Vector3(-pitch * 0.5, 0.0, 0.0)
	P.foot_l = _foot_xf(Vector3(0.09, 0.13, 0.06), 0.05, 0.55); P.knee_l = Vector3(0.05, 0.0, 1.0)
	P.foot_r = _foot_xf(Vector3(-0.09, 0.15, 0.02), -0.05, 0.6); P.knee_r = Vector3(-0.05, 0.0, 1.0)
	return P

## carrying something over its head in both hands (a team match's battery), walking or running as run has it (amp 0:
## standing); its gun slung across its back
static func carry(ph: float, amp: float, role := "smg") -> Dictionary:
	var P := run(ph, amp, role)
	P.urot = Vector3(-0.05, 0.0, 0.0); P.hrot = Vector3(0.08, 0.0, 0.0); P.fore = 0.0
	P.gun = gun_xf(Vector3(0.0, 0.2, -0.26), Vector3(-0.55, 0.83, 0.0), Vector3(0.0, 0.0, -1.0))
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0
		P["hand_" + sd] = Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, -1, 0), Vector3(1, 0, 0)), Vector3(s * 0.16, 0.71, 0.1)); P["pole_" + sd] = Vector3(s, -0.2, -0.4)
		P["grip_" + sd] = "open"
	return P

## the water gun's pump after a shot (t seconds since): back, then forward again
static func pump_at(t: float) -> float:
	if t < 0.12 or t > 0.52: return 0.0
	return smoothstep(0.12, 0.28, t) if t < 0.3 else 1.0 - smoothstep(0.32, 0.52, t)

## a pose by its name (what the far meshes are made in): standing, a step of a run ("run0".."run3"), aiming, in the air,
## gliding, carrying
static func pose_of(nm: String, role := "smg") -> Dictionary:
	var ph := TAU * float(nm.right(1)) / 4.0 if nm.begins_with("run") else 0.0
	match nm.rstrip("0123"):
		"run": return run(ph, 1.0, role)
		"aim": return aim(0.0, role)
		"air": return air(role)
		"glide": return glide(0.0, role)
		"carry": return carry(0.0, 0.0, role)
	return stand(role)

## puts it in a pose
static func pose(R: Dictionary, P: Dictionary) -> void:
	var pel: Node3D = R.pelvis; pel.position = P.pelvis; pel.rotation = P.prot
	(R.upper as Node3D).rotation = P.urot; (R.head as Node3D).rotation = P.hrot
	var gf: Transform3D = P.gun; (R.gun as Node3D).transform = gf
	var pump := float(P.get("pump", 0.0))
	if R.has("pump"): (R.pump as Node3D).position = W_PUMP - Vector3(0, 0, PUMP_TRAVEL * pump)
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0; var sh := Vector3(s * SHO.x, SHO.y, SHO.z)
		var hx: Transform3D = P["hand_" + sd]; var pole: Vector3 = P["pole_" + sd]
		if sd == "l" and R.has("pump") and float(P.get("fore", 0.0)) > 0.5: hx.origin -= gf.basis.z.normalized() * PUMP_TRAVEL * pump   # (its hand on the pump)
		var ik := ToyArt._ik(sh, hx.origin, UARM, FARM, pole); var el: Vector3 = ik[0]; var wr: Vector3 = ik[1]
		var ua: Node3D = R["uarm_" + sd]
		ToyArt._bone(ua, sh, el, -pole); ToyArt._bone(R["farm_" + sd], el, wr, -pole)
		var hm: MeshInstance3D = R["hand_" + sd]; hm.transform = Transform3D(hx.basis, wr)
		# the shoulder pad: on the shoulder, turned half as far as the arm
		(R["pad_" + sd] as Node3D).transform = Transform3D(Basis(Quaternion.IDENTITY.slerp(ua.basis.get_rotation_quaternion(), 0.55)), sh)
		var how := str(P.get("grip_" + sd, "grip"))
		if how != str((R.hands as Dictionary)[sd]):
			(R.hands as Dictionary)[sd] = how; var nm := "%s_%s" % [how, sd]; hm.mesh = part(nm, int(R.lod), str(R.tint)); _rename(R, hm, nm)
		var hip: Vector3 = pel.transform * Vector3(s * HIP.x, 0.0, 0.0); var fx: Transform3D = P["foot_" + sd]; var kp: Vector3 = P["knee_" + sd]
		var lk := ToyArt._ik(hip, fx.origin, THIGH, SHIN, kp); var kn: Vector3 = lk[0]; var an: Vector3 = lk[1]
		ToyArt._bone(R["thigh_" + sd], hip, kn, kp); ToyArt._bone(R["shin_" + sd], kn, an, kp)
		(R["foot_" + sd] as Node3D).transform = Transform3D(fx.basis, an)

## the gun's muzzle, in its root's frame (as posed now)
static func muzzle(R: Dictionary) -> Vector3:
	return (R.pelvis as Node3D).transform * (R.upper as Node3D).transform * (R.gun as Node3D).transform * (MUZZLE[str(R.role)] as Vector3)
## the head's pivot height in its root's frame as it is posed now
static func head_y(R: Dictionary) -> float:
	return ((R.pelvis as Node3D).transform * (R.upper as Node3D).transform * (R.head as Node3D).position).y

# ---------------- far off ----------------
const POSES := ["stand", "run0", "run1", "run2", "run3", "aim", "air", "glide", "carry"]
## all of it as one coarse mesh in a pose (pose_of's names) with its gun, in its colours: made once on a rig of its own and kept
static func far(pose_name: String, role := "smg", tint := TINT) -> ArrayMesh:
	var key := "%s|%s|%s" % [pose_name, role, tint]
	if _far.has(key): return _far[key]
	var root := Node3D.new(); var R := fig_rig(root, null, tint, role, 2); pose(R, pose_of(pose_name, role))
	if pose_name == "glide": set_chute(R, 1.0)
	var items := []
	for it: Array in R.parts:
		var mi: MeshInstance3D = it[0]
		if not mi.is_visible_in_tree() and not (pose_name == "glide" and mi == R.canopy): continue
		if mi == R.canopy and pose_name != "glide": continue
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

## all of it made now for these colours and guns (as a level starts, not in the fight): its pieces at their levels of
## detail (lods: those it will be drawn in; a phone never draws its finest, the most of the time it takes), its far meshes,
## and what its pieces are made of read back now (what a fall merges as they lie: ToyBreak.fuse)
const PLAIN_PARTS := ["foot_l", "foot_r", "grip_l", "grip_r", "open_l", "open_r", "wpump"]
const TINT_PARTS := ["pelvis", "torso", "chest", "pack", "head", "uarm_l", "uarm_r", "pad_l", "pad_r", "farm_l", "farm_r", "thigh_l", "thigh_r", "tplate_l", "tplate_r",
	"shin_l", "shin_r", "chute"]
static func warm(tints: Array, roles: Array, lods := [0, 1, 2]) -> void:
	for lod: int in lods:
		for nm: String in PLAIN_PARTS + roles: part(nm, lod)
		for t: String in tints:
			for nm: String in TINT_PARTS: part(nm, lod, t)
	for t: String in tints:
		for r: String in roles:
			for p: String in POSES: far(p, r, t)
	for lod: int in lods:
		if lod > 1: continue
		for nm: String in PLAIN_PARTS + roles: RaceArt.arrays(part(nm, lod))
		for t: String in tints:
			for nm: String in TINT_PARTS: RaceArt.arrays(part(nm, lod, t))
