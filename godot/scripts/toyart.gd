class_name ToyArt
extends RefCounted
## Stage 5's plastic soldier (1.44.0), drawn after the owner's four photographs of a green plastic army man (back, top,
## side and front) and moving as his short film has him: at port arms on his base, saluting, running, firing from a crouch
## with a green flash and throwing a grenade. Shapes are ArtKit's, each made once and kept (RaceArt.built). His parts wear
## his own plastic (a StandardMaterial3D each, as before: it fades, wets and scorches with him). The wind-up robot of the
## owner's second film (rolling on its treads, saluting, puffing steam, firing its blaster and its back missiles, throwing
## a silver bomb) is ToyBot's (scripts/toybot.gd).

# ======================================================================================================================
# the plastic soldier
# ======================================================================================================================
# his measures (metres; standing on his base, its underside at 0; he faces +z, his right hand at -x)
const S_BASE_T := 0.055                        # the base's thickness: his soles stand on its top
const S_HIP := Vector3(0.09, 0.935, 0.0)       # a hip joint over the base's underside (x: either side)
const S_THIGH := 0.4245                        # hip to knee (standing on his base his legs are just straight)
const S_SHIN := 0.395                          # knee to ankle
const S_ANKLE := 0.065                         # the ankle over the sole
const S_WAIST := 0.065                         # the upper body's pivot (the belt's middle) over the hips'
const S_SHO := Vector3(0.188, 0.395, -0.005)   # a shoulder joint in the upper body's frame (x: either side)
const S_NECK := Vector3(0.0, 0.53, -0.005)     # the head's pivot in the upper body's frame
const S_UARM := 0.285                          # shoulder to elbow
const S_FARM := 0.25                           # elbow to wrist
const S_FIST := 0.062                          # the wrist to the middle of the fist (what it holds passes through there)
const S_FOOT_OUT := 0.175                      # standing on his base: his feet this far either side...
const S_FOOT_YAW := 0.2                        # ...their toes turned out this much

# the rifle (an M1 carbine as the toy has it: a magazine, a wooden-looking stock), in its own frame: the grip (where the
# right hand holds, the stock's wrist) at the origin, its muzzle along +z, its sights up (+y)
const R_BUTT := -0.25
const R_MUZZLE := 0.72
const R_MUZZLE_SNIPER := 0.92
const R_FORE := Vector3(0.0, -0.008, 0.29)     # where the left hand holds the forend

const SQ_TORSO := 2.6                           # how square the jacket's rings are (2: round)

# the body's rows: [y, half-width, front, back, (x, z of the middle)] up each piece. The torso's in the upper body's
# frame (y 0: the belt's middle, 1.0 m up), the hips' in the pelvis' (y 0: the hip joints)
const TORSO := [[-0.05, 0.19, 0.118, 0.125], [-0.026, 0.19, 0.117, 0.124], [-0.024, 0.2, 0.128, 0.135], [-0.019, 0.203, 0.131, 0.138],
	[0.05, 0.202, 0.13, 0.137], [0.055, 0.199, 0.127, 0.134], [0.058, 0.18, 0.114, 0.121], [0.08, 0.176, 0.112, 0.118], [0.16, 0.174, 0.122, 0.122],
	[0.24, 0.182, 0.134, 0.126], [0.32, 0.188, 0.138, 0.128], [0.38, 0.19, 0.13, 0.128], [0.425, 0.19, 0.116, 0.12], [0.455, 0.183, 0.1, 0.106],
	[0.478, 0.165, 0.088, 0.094], [0.495, 0.13, 0.076, 0.082], [0.51, 0.09, 0.066, 0.07], [0.522, 0.072, 0.06, 0.064], [0.53, 0.064, 0.056, 0.06]]
const HIPS := [[-0.11, 0.05, 0.05, 0.06], [-0.1, 0.12, 0.085, 0.095], [-0.085, 0.18, 0.098, 0.115], [-0.075, 0.2, 0.116, 0.126], [-0.068, 0.206, 0.123, 0.133], [-0.066, 0.228, 0.14, 0.15], [-0.058, 0.234, 0.145, 0.155], [-0.02, 0.233, 0.144, 0.153],
	[0.02, 0.226, 0.139, 0.147], [0.05, 0.215, 0.133, 0.14], [0.075, 0.2, 0.124, 0.131]]
# a leg's: the thigh down from the hip, the shin down from the knee (the trouser bloused over the boot top), the boot's
# shaft; the foot is its own
const THIGH := [[0.1, 0.09, 0.1, 0.11, -0.01, -0.005], [0.04, 0.104, 0.108, 0.125, -0.005, -0.01], [-0.02, 0.106, 0.11, 0.13, 0.0, -0.012], [-0.08, 0.104, 0.11, 0.122, 0.0, -0.008],
	[-0.14, 0.101, 0.109, 0.113, 0.0, -0.004], [-0.22, 0.098, 0.106, 0.108, 0.0, 0.0], [-0.3, 0.093, 0.101, 0.103, 0.0, 0.0], [-0.37, 0.087, 0.097, 0.1, 0.0, -0.003],
	[-0.41, 0.0862, 0.097, 0.1, 0.0, -0.004], [-0.4245, 0.086, 0.097, 0.1, 0.0, -0.004], [-0.44, 0.074, 0.084, 0.087, 0.0, -0.004]]
const SHIN := [[0.05, 0.07, 0.08, 0.082, 0.0, -0.004], [0.0, 0.086, 0.097, 0.1, 0.0, -0.004], [-0.05, 0.085, 0.095, 0.104, 0.0, -0.006], [-0.09, 0.085, 0.091, 0.108, 0.0, -0.01],
	[-0.13, 0.087, 0.088, 0.112, 0.0, -0.016], [-0.155, 0.086, 0.085, 0.108, 0.0, -0.018], [-0.168, 0.072, 0.07, 0.085, 0.0, -0.014], [-0.175, 0.062, 0.064, 0.068, 0.0, -0.01],
	[-0.26, 0.058, 0.062, 0.064, 0.0, -0.006], [-0.35, 0.055, 0.06, 0.062, 0.0, -0.003], [-0.41, 0.057, 0.062, 0.064, 0.0, 0.0]]
# the head's, up from the neck's foot (its face toward +z)
const HEAD := [[-0.05, 0.057, 0.056, 0.058, 0.0, 0.0], [-0.02, 0.058, 0.06, 0.058, 0.0, 0.006], [-0.008, 0.061, 0.072, 0.06, 0.0, 0.012], [0.004, 0.066, 0.098, 0.062, 0.0, 0.018],
	[0.018, 0.071, 0.112, 0.066, 0.0, 0.022], [0.035, 0.075, 0.113, 0.07, 0.0, 0.025], [0.055, 0.079, 0.11, 0.078, 0.0, 0.027], [0.075, 0.081, 0.105, 0.086, 0.0, 0.028],
	[0.095, 0.082, 0.103, 0.092, 0.0, 0.028], [0.115, 0.082, 0.104, 0.096, 0.0, 0.028], [0.14, 0.08, 0.098, 0.1, 0.0, 0.027], [0.17, 0.074, 0.088, 0.098, 0.0, 0.025],
	[0.2, 0.064, 0.074, 0.088, 0.0, 0.024], [0.225, 0.048, 0.056, 0.066, 0.0, 0.023], [0.243, 0.022, 0.026, 0.03, 0.0, 0.022]]
const SQ_HEAD := 2.4
# the arm's (down its length, -y): the sleeve from the shoulder to the elbow, then to the cuff and the wrist
const UARM := [[0.035, 0.028, 0.03, 0.03], [0.024, 0.054, 0.056, 0.056], [0.0, 0.069, 0.067, 0.066], [-0.03, 0.075, 0.072, 0.07], [-0.06, 0.075, 0.071, 0.068], [-0.13, 0.068, 0.066, 0.064],
	[-0.21, 0.063, 0.062, 0.061], [-0.27, 0.06, 0.059, 0.061], [-0.31, 0.058, 0.057, 0.062]]
const FARM := [[0.04, 0.052, 0.052, 0.054], [0.0, 0.057, 0.056, 0.056], [-0.06, 0.056, 0.055, 0.05], [-0.15, 0.05, 0.048, 0.046], [-0.195, 0.05, 0.048, 0.046],
	[-0.2, 0.054, 0.052, 0.05], [-0.212, 0.054, 0.052, 0.05], [-0.218, 0.04, 0.036, 0.034], [-0.25, 0.034, 0.03, 0.03], [-0.27, 0.034, 0.03, 0.03]]

static var _mats := {}

static func _mesh(key: String, make: Callable, detail := 1.0) -> ArrayMesh: return RaceArt.built("toy_" + key, make, detail)

# ---------------- shapes ----------------
## one ring of a loft: a rounded square-ish loop (sq: 2 an ellipse, more boxier) at y, its front and back reaching
## differently far
static func _ring(r: Array, m: int, sq: float) -> PackedVector3Array:
	var y: float = r[0]; var hw: float = r[1]; var zf: float = r[2]; var zb: float = r[3]
	var cx: float = r[4] if r.size() > 4 else 0.0; var cz: float = r[5] if r.size() > 5 else 0.0
	var e := 2.0 / sq; var out := PackedVector3Array()
	for j in m:
		var a := TAU * float(j) / m; var c := cos(a); var s := sin(a)
		out.push_back(Vector3(cx + hw * signf(c) * pow(absf(c), e), y, cz + (zf if s >= 0.0 else zb) * signf(s) * pow(absf(s), e)))
	return out

## the rows with sub more between each two, smoothly (Catmull-Rom on every number)
static func _smooth_rows(rows: Array, sub: int) -> Array:
	var P: Array = []
	for r: Array in rows: P.push_back([r[0], r[1], r[2], r[3], r[4] if r.size() > 4 else 0.0, r[5] if r.size() > 5 else 0.0])
	var n := P.size(); var out: Array = []
	for i in n - 1:
		var p0: Array = P[maxi(i - 1, 0)]; var p1: Array = P[i]; var p2: Array = P[i + 1]; var p3: Array = P[mini(i + 2, n - 1)]
		for s in sub:
			var t := float(s) / sub; var t2 := t * t; var t3 := t2 * t; var row: Array = []
			for c in 6:
				var a0: float = p0[c]; var a1: float = p1[c]; var a2: float = p2[c]; var a3: float = p3[c]
				row.push_back(0.5 * (2.0 * a1 + (-a0 + a2) * t + (2.0 * a0 - 5.0 * a1 + 4.0 * a2 - a3) * t2 + (-a0 + 3.0 * a1 - 3.0 * a2 + a3) * t3))
			out.push_back(row)
	out.push_back(P[n - 1])
	return out

## a body's piece lofted up through rows (see TORSO); its ends closed over if asked
static func loft(k: ArtKit, rows: Array, n := 24, sq := 2.0, sub := 1, lo := true, hi := true) -> Array:
	var R := rows
	if k.detail > 0.6 and sub > 1: R = _smooth_rows(rows, sub)
	elif k.detail <= 0.45: R = thin_rows(rows, ceili(rows.size() * 0.5))
	var m := k.sides(n); var rings: Array = []
	for r: Array in R: rings.push_back(_ring(r, m, sq))
	k.grid(rings, true, true)
	var y0: float = R[0][0]; var y1: float = R[R.size() - 1][0]
	if lo: k.cap(rings[0], Vector3(0, y1, 0))
	if hi: k.cap(rings[rings.size() - 1], Vector3(0, y0, 0))
	return rings

## the rows thinned to keep of them, the ends kept (far off): each time the row the others between them miss least goes.
## Rows are [along, numbers...] (a loft's, a foot's, a stock's)
static func thin_rows(rows: Array, keep: int) -> Array:
	var R := rows.duplicate()
	while R.size() > maxi(keep, 2):
		var best := 1; var err := INF
		for i in range(1, R.size() - 1):
			var a: Array = R[i - 1]; var b: Array = R[i + 1]; var r: Array = R[i]; var span := float(b[0]) - float(a[0])
			var t := (float(r[0]) - float(a[0])) / span if absf(span) > 1e-6 else 0.5; var e := 0.0
			for c in range(1, r.size()): e = maxf(e, absf(float(r[c]) - lerpf(float(a[c]) if c < a.size() else 0.0, float(b[c]) if c < b.size() else 0.0, t)))
			if e < err: err = e; best = i
		R.remove_at(best)
	return R

## the rows interpolated at y (straight between the two about it): [half-width, front, back, x, z]
static func _row_at(rows: Array, y: float) -> Array:
	if float(rows[0][0]) > float(rows[rows.size() - 1][0]): rows = rows.duplicate(); rows.reverse()   # (a limb's rows run downward)
	var lo: Array = rows[0]; var hi: Array = rows[rows.size() - 1]
	if y <= float(lo[0]): return [lo[1], lo[2], lo[3], lo[4] if lo.size() > 4 else 0.0, lo[5] if lo.size() > 5 else 0.0]
	for i in rows.size() - 1:
		var a: Array = rows[i]; var b: Array = rows[i + 1]
		if y <= float(b[0]):
			var t := (y - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-5)
			return [lerpf(a[1], b[1], t), lerpf(a[2], b[2], t), lerpf(a[3], b[3], t), lerpf(a[4] if a.size() > 4 else 0.0, b[4] if b.size() > 4 else 0.0, t), lerpf(a[5] if a.size() > 5 else 0.0, b[5] if b.size() > 5 else 0.0, t)]
	return [hi[1], hi[2], hi[3], hi[4] if hi.size() > 4 else 0.0, hi[5] if hi.size() > 5 else 0.0]

## a point on a lofted piece's skin: across x, at height y, on its front (side 1) or back (-1)
static func _skin_pt(rows: Array, sq: float, x: float, y: float, side: float) -> Vector3:
	var r := _row_at(rows, y); var hw: float = r[0]; var d: float = r[1] if side > 0.0 else r[2]
	var u := clampf(absf(x - float(r[3])) / hw, 0.0, 0.995)
	return Vector3(x, y, float(r[4]) + side * d * pow(1.0 - pow(u, sq), 1.0 / sq))
## ...the same, pushed out from the skin by `out`, with the skin's outward normal: [point, normal]
static func on_skin(rows: Array, sq: float, x: float, y: float, side: float, out := 0.0) -> Array:
	var p := _skin_pt(rows, sq, x, y, side); var e := 0.004
	var tx := _skin_pt(rows, sq, x + e, y, side) - _skin_pt(rows, sq, x - e, y, side); var ty := _skin_pt(rows, sq, x, y + e, side) - _skin_pt(rows, sq, x, y - e, side)
	var n := tx.cross(ty).normalized()
	if n.dot(Vector3(0, 0, side)) < 0.0: n = -n
	return [p + n * out, n]

## the frame of a thing laid on a skin: its back on the skin at p, its face (+z) along n, its up as near up as can be
static func _lay(k: ArtKit, p: Vector3, n: Vector3, up := Vector3.UP) -> void: k.toward(p, -n, up)

## a strap lying on a lofted skin from (x0, y0) to (x1, y1), on its front or back
static func strap(k: ArtKit, rows: Array, sq: float, a: Vector2, b: Vector2, side: float, w: float, t: float, steps := 8) -> void:
	if k.detail <= 0.45: return   # (not far off)
	var fine := k.detail > 0.6
	if not fine: steps = maxi(3, steps / 2)
	var path := PackedVector3Array(); var nn := Vector3.ZERO
	for i in steps + 1:
		var q := a.lerp(b, float(i) / steps); var on := on_skin(rows, sq, q.x, q.y, side, t * 0.5)
		path.push_back(on[0]); nn += on[1]
	k.sweep(path, ArtKit.rrect(w, t, t * 0.45, 2 if fine else 1), Vector2.ONE, nn.normalized(), true, true)

## a box with rounded edges (see ArtKit.rbox), as fine as the piece's detail: chamfered further off, plain far off
static func _rb(k: ArtKit, size: Vector3, c: Vector3, bevel: float, steps := 2) -> void:
	if k.detail > 0.6: k.rbox(size, c, bevel, steps); return
	var h := size * 0.5
	if k.detail > 0.45 and bevel > 0.0 and steps > 0:
		var b := minf(bevel, minf(size.x, minf(size.y, size.z)) * 0.45)
		k.at(c); k.extrude(ArtKit.rrect(size.x, size.y, b, 1), size.z, b, 1); k.pop(); return
	k.at(c); k.slab(-h.x, -h.y, -h.z, h.x, h.y, h.z, true); k.pop()

## a small round button (a snap, a rivet) standing on p, facing n
static func button(k: ArtKit, p: Vector3, n: Vector3, r := 0.008, h := 0.004) -> void:
	if k.detail > 0.6: k.dome(p, n, r, h, 8)   # (near only)

## a pouch: a box with a rounded flap over its top, a snap on the flap (its back on the skin at p, facing n)
static func pouch(k: ArtKit, p: Vector3, n: Vector3, w: float, h: float, d: float) -> void:
	_lay(k, p, n)
	_rb(k, Vector3(w, h, d), Vector3(0, -h * 0.5 + 0.004, d * 0.5), 0.008 if k.detail > 0.45 else 0.0, 2 if k.detail > 0.45 else 0)
	if k.detail > 0.6: _rb(k, Vector3(w + 0.006, h * 0.42, 0.012), Vector3(0, -h * 0.18 + 0.004, d + 0.003), 0.005, 2)   # (the flap)
	button(k, Vector3(0, -h * 0.34, d + 0.009), Vector3(0, 0, 1), 0.0075, 0.004)
	k.pop()

# ---------------- the soldier's pieces ----------------
## the base: two round lobes run together (a peanut), its edge rounded, the mould's parting line round its side
static func base_outline(n := 40) -> PackedVector2Array:
	var out := PackedVector2Array(); var c := 0.215; var R := 0.215; var k := 0.207; var zs := 1.14
	for j in n:   # (smooth-min of two circles, traced round by angle about the middle; then stretched front to back by zs)
		var a := TAU * float(j) / n; var d := Vector2(cos(a), sin(a))
		var lo := 0.0; var hi := 0.8
		for it in 22:
			var r := (lo + hi) * 0.5; var p := d * r
			var d1 := p.distance_to(Vector2(-c, 0)) - R; var d2 := p.distance_to(Vector2(c, 0)) - R
			var h := clampf(0.5 + 0.5 * (d2 - d1) / k, 0.0, 1.0); var f := lerpf(d2, d1, h) - k * h * (1.0 - h)
			if f < 0.0: lo = r
			else: hi = r
		out.push_back(Vector2(d.x, d.y * zs) * lo)
	return out

static func _base(k: ArtKit) -> void:
	var o := base_outline(k.sides(48))
	k.at(Vector3(0, S_BASE_T * 0.5, 0.02), Vector3(PI / 2, 0, 0)); k.extrude(o, S_BASE_T, 0.016 if k.detail > 0.45 else 0.0, 3 if k.detail > 0.6 else (2 if k.detail > 0.45 else 0)); k.pop()   # (laid flat: its outline in x, z)
	var path := PackedVector3Array()   # the parting line: a fine ridge round its side at mid-height
	for q in o: path.push_back(Vector3(q.x, S_BASE_T * 0.5, -q.y + 0.02))
	path.push_back(path[0])
	if k.detail > 0.6: k.tube(path, 0.0035, 5, false)

static func _hips(k: ArtKit) -> void:
	loft(k, HIPS, 28, SQ_TORSO, 2, true, false)
	if k.detail <= 0.45: return
	# the jacket's lower pockets, a button on each flap, and the parting line down either side
	for s: float in [-1.0, 1.0]:
		var on := on_skin(HIPS, SQ_TORSO, s * 0.1, -0.035, 1.0)
		_lay(k, on[0], on[1]); _rb(k, Vector3(0.09, 0.075, 0.008), Vector3(0, 0, 0.003), 0.006, 2)
		_rb(k, Vector3(0.096, 0.028, 0.012), Vector3(0, 0.026, 0.008), 0.005, 2); button(k, Vector3(0, 0.022, 0.014), Vector3(0, 0, 1), 0.007, 0.004); k.pop()
		if k.detail <= 0.6: continue
		var seam := PackedVector3Array()
		for y: float in [-0.15, -0.1, -0.06, 0.0, 0.06]:
			var r := _row_at(HIPS, y); seam.push_back(Vector3(s * (float(r[0]) - 0.001), y, 0.0))
		k.tube(seam, 0.0035, 5, false)
	button(k, on_skin(HIPS, SQ_TORSO, 0.0, -0.06, 1.0)[0], Vector3(0, 0, 1), 0.008, 0.004)

## the torso: the jacket with its belt, collar and lapels, chest pockets, buttons, straps and pouches (the canteen too,
## while he has it; `canteen` false: it was shot off)
static func _torso(k: ArtKit, canteen: bool) -> void:
	loft(k, TORSO, 30, SQ_TORSO, 2, false, true)
	var sq := SQ_TORSO
	# the belt's buckle
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	if mid:
		var bk: Array = on_skin(TORSO, sq, 0.0, 0.017, 1.0, 0.0)
		_lay(k, bk[0], bk[1]); _rb(k, Vector3(0.062, 0.058, 0.014), Vector3(0, 0, 0.007), 0.005, 2)
		if fine: _rb(k, Vector3(0.04, 0.036, 0.008), Vector3(0, 0, 0.016), 0.003, 1)
		k.pop()
	# the pouches on the belt: two pairs in front, one on each hip, a pair at the back on his left (far off: the hips' only)
	for x: float in ([-0.135, -0.068, 0.068, 0.135] if mid else []):
		var on := on_skin(TORSO, sq, x, 0.05, 1.0, 0.004); pouch(k, on[0], on[1], 0.062, 0.085, 0.038)
	for s: float in [-1.0, 1.0]:
		var hp := Vector3(s * 0.205, 0.05, 0.03); pouch(k, hp, Vector3(s, 0, 0.15).normalized(), 0.07, 0.09, 0.04)
	for x: float in ([0.06, 0.128] if mid else []):
		var on := on_skin(TORSO, sq, x, 0.05, -1.0, 0.004); pouch(k, on[0], on[1], 0.062, 0.085, 0.036)
	if canteen: _canteen(k, true)
	# the collar standing round the neck, and the lapels folded down over the chest in a V
	var col := PackedVector3Array(); var cn := 16 if fine else 8
	for j in cn + 1:
		var a := -PI * 0.92 + PI * 1.84 * float(j) / cn   # (round the back, open at the front)
		col.push_back(Vector3(sin(a) * 0.074, 0.515 + 0.012 * cos(a), cos(a) * 0.066 - 0.004))
	if mid: k.sweep(col, ArtKit.rrect(0.014, 0.05, 0.006, 2 if fine else 1), Vector2.ONE, Vector3.UP, true, true)
	for s: float in [-1.0, 1.0]:
		if not mid: break
		var lap := PackedVector2Array()
		for q: Vector2 in [Vector2(-0.041, -0.07), Vector2(0.005, 0.065), Vector2(0.04, 0.03), Vector2(-0.005, -0.04)]: lap.push_back(Vector2(q.x * s, q.y))
		var on := on_skin(TORSO, sq, s * 0.045, 0.44, 1.0, 0.003)
		_lay(k, on[0], on[1]); k.extrude(lap, 0.009, 0.003, 1); k.pop()
	# the placket down the front and its buttons
	var pl := PackedVector3Array()
	for y: float in [0.06, 0.15, 0.24, 0.33, 0.375]: pl.push_back(on_skin(TORSO, sq, 0.0, y, 1.0, 0.003)[0])
	if mid: k.sweep(pl, ArtKit.rrect(0.026, 0.006, 0.0025, 2), Vector2.ONE, Vector3(0, 0, 1), true, true)
	for y: float in [0.1, 0.2, 0.31]:
		var on := on_skin(TORSO, sq, 0.0, y, 1.0, 0.006); button(k, on[0], on[1], 0.009, 0.005)
	# the chest pockets: a flap, a button, the pleat down the middle
	for s: float in [-1.0, 1.0]:
		if not mid: break
		var on := on_skin(TORSO, sq, s * 0.095, 0.27, 1.0, 0.0)
		_lay(k, on[0], on[1])
		_rb(k, Vector3(0.08, 0.1, 0.01), Vector3(0, 0, 0.004), 0.006, 2)
		if fine: _rb(k, Vector3(0.014, 0.08, 0.006), Vector3(0, -0.006, 0.01), 0.002, 1)
		_rb(k, Vector3(0.088, 0.034, 0.014), Vector3(0, 0.045, 0.009), 0.006, 2); button(k, Vector3(0, 0.038, 0.017), Vector3(0, 0, 1), 0.0075, 0.004)
		k.pop()
	# the straps: in front over each shoulder down to the belt, behind the two of them down from the collar to the belt
	for s: float in [-1.0, 1.0]:
		strap(k, TORSO, sq, Vector2(s * 0.15, 0.06), Vector2(s * 0.145, 0.43), 1.0, 0.028, 0.007, 10)
		strap(k, TORSO, sq, Vector2(s * 0.088, 0.06), Vector2(s * 0.06, 0.49), -1.0, 0.026, 0.007, 10)
		for zs: float in [1.0, -1.0]:   # (the hooks where they meet the belt)
			var on := on_skin(TORSO, sq, s * (0.15 if zs > 0.0 else 0.088), 0.07, zs, 0.009); button(k, on[0], on[1], 0.011, 0.004)
		if not fine: continue
		# the epaulette: a strap along the top of the shoulder, buttoned by the collar
		var ep := PackedVector3Array([Vector3(s * 0.08, 0.497, -0.005), Vector3(s * 0.13, 0.475, -0.005), Vector3(s * 0.18, 0.448, -0.005)])
		k.sweep(ep, ArtKit.rrect(0.036, 0.008, 0.003, 2), Vector2.ONE, Vector3(s * 0.45, 1, 0).normalized(), true, true)
		button(k, Vector3(s * 0.095, 0.497, -0.005), Vector3(s * 0.45, 1, 0).normalized(), 0.008, 0.004)
		# the parting line up either side, from the hips to the armpit
		var seam := PackedVector3Array()
		for y: float in [-0.05, 0.0, 0.1, 0.2, 0.3]:
			var r := _row_at(TORSO, y); seam.push_back(Vector3(s * (float(r[0]) - 0.001), y, 0.0))
		k.tube(seam, 0.0035, 5, false)

## the canteen, hanging from the belt behind his right hip (on the torso, or on its own when it is shot off: at)
const CANTEEN_AT := Vector3(-0.115, -0.065, -0.145); const CANTEEN_YAW := -0.25
static func _canteen(k: ArtKit, on_body: bool) -> void:
	if on_body: k.at(CANTEEN_AT, Vector3(0, CANTEEN_YAW, 0))
	else: k.at(Vector3.ZERO)
	k.at(Vector3(0, 0, -0.022), Vector3.ZERO, Vector3(1.0, 1.0, 0.62)); k.lathe(PackedVector2Array([Vector2(0.0, -0.075), Vector2(0.045, -0.072), Vector2(0.056, -0.05), Vector2(0.058, 0.02),
		Vector2(0.05, 0.058), Vector2(0.026, 0.07), Vector2(0.0, 0.072)]), 18, 0.0, TAU, true, false); k.pop()   # (the flask in its cover, flattened against the hip)
	if k.detail > 0.45:
		k.at(Vector3(0, 0.07, -0.02)); k.cyl(0.018, 0.016, 0.03, 10); k.pop()   # (its cap)
		k.at(Vector3(0, 0.04, 0.0)); _rb(k, Vector3(0.11, 0.035, 0.012), Vector3(0, 0, -0.006), 0.004, 1); k.pop()   # (the cover's flap)
	button(k, Vector3(0, 0.035, -0.045), Vector3(0, 0, -1), 0.008, 0.004)
	k.pop()

## the head: the neck, the face (brows, eyes, nose, lips, chin, cheeks), the ears, the chin strap; the helmet on it if he
## still has it
static func _head(k: ArtKit, helmet: bool) -> void:
	loft(k, HEAD, 28, SQ_HEAD, 2, true, true)
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	var face := func(x: float, y: float, out: float) -> Vector3: return on_skin(HEAD, SQ_HEAD, x, y, 1.0, out)[0]
	if mid:
		for s: float in [-1.0, 1.0]:
			k.ball(face.call(s * 0.03, 0.112, -0.003), Vector3(0.031, 0.011, 0.013), 10, 5)   # the brows
			if fine: k.ball(face.call(s * 0.05, 0.081, -0.007), Vector3(0.02, 0.012, 0.01), 10, 6)   # the cheekbones
			k.ball(Vector3(s * 0.079, 0.077, 0.02), Vector3(0.01, 0.027, 0.02), 10, 6)   # the ears
			if fine: k.ball(face.call(s * 0.03, 0.098, -0.005), Vector3(0.0105, 0.005, 0.005), 8, 5)   # the eyelids under the brows
	if mid: k.ball(face.call(0.0, 0.111, -0.004), Vector3(0.024, 0.01, 0.011), 10, 5)   # (the ridge between the brows)
	# the nose: a ridge from between the brows to its tip, wider at its foot; the lips; the chin
	if mid:
		var nose := PackedVector3Array([face.call(0.0, 0.108, -0.002), face.call(0.0, 0.092, 0.006), face.call(0.0, 0.074, 0.016), face.call(0.0, 0.064, 0.012)])
		k.tube(nose, PackedFloat32Array([0.008, 0.009, 0.012, 0.011]), 10, true)
		k.ball(face.call(0.0, 0.066, 0.004), Vector3(0.02, 0.011, 0.012), 10, 6)
		k.ball(face.call(0.0, 0.05, -0.002), Vector3(0.022, 0.006, 0.008), 10, 6)   # the lips
		k.ball(face.call(0.0, 0.04, -0.003), Vector3(0.019, 0.006, 0.008), 10, 6)
		k.ball(face.call(0.0, 0.016, -0.008), Vector3(0.026, 0.02, 0.014), 10, 6)    # the chin
	# the chin strap: from the helmet's side down past the ear and along the jaw, under the chin
	if fine:
		var cs := PackedVector3Array()
		for j in 17:
			var t := lerpf(-1.0, 1.0, float(j) / 16.0); var x := signf(t) * 0.079 * pow(absf(t), 0.8); var y := 0.004 + 0.098 * pow(absf(t), 1.6)
			cs.push_back(face.call(x, y, 0.003))
		k.tube(cs, 0.0045, 6, true)
	if helmet: _helmet(k)

## the steel helmet (an M1): a round dome on straight sides, the rolled brim round it standing out further over his face
const HELM_Z := 0.025          # the dome's middle, before the head's pivot
static func _helmet(k: ArtKit) -> void:
	var m := k.sides(32); var crown := 0.272; var eq := 0.158; var rx := 0.113; var rz := 0.127
	# (a: round from +x; +z, a = PI/2, is his face) the brim's height and how far out it stands
	var rim := func(a: float) -> float: return 0.1065 + 0.025 * sin(a) - 0.0085 * cos(2.0 * a)
	var brim := func(a: float) -> float: return 1.135 + 0.08 * sin(a) + 0.015 * cos(2.0 * a)
	var ring := func(f: Callable, y: Callable) -> PackedVector3Array:
		var out := PackedVector3Array()
		for j in m:
			var a := TAU * float(j) / m; var ff: float = f.call(a)
			out.push_back(Vector3(cos(a) * rx * ff, y.call(a), HELM_Z + sin(a) * rz * ff))
		return out
	var eq_at := func(a: float) -> float: return maxf(eq, float(rim.call(a)) + 0.04)
	var rows: Array = []
	rows.push_back(ring.call(func(a: float) -> float: return 0.985, func(a: float) -> float: return float(rim.call(a)) - 0.004))
	rows.push_back(ring.call(brim, func(a: float) -> float: return float(rim.call(a)) - 0.002))
	rows.push_back(ring.call(func(a: float) -> float: return float(brim.call(a)) + 0.012, func(a: float) -> float: return float(rim.call(a)) + 0.004))
	rows.push_back(ring.call(brim, func(a: float) -> float: return float(rim.call(a)) + 0.01))
	rows.push_back(ring.call(func(a: float) -> float: return 1.012, func(a: float) -> float: return float(rim.call(a)) + 0.022))
	rows.push_back(ring.call(func(a: float) -> float: return 1.0, func(a: float) -> float: return lerpf(float(rim.call(a)) + 0.022, eq_at.call(a), 0.5)))
	for deg: float in [90.0, 74.0, 58.0, 43.0, 29.0, 16.0, 6.0]:
		var th := deg_to_rad(deg)
		rows.push_back(ring.call(func(a: float) -> float: return sin(th), func(a: float) -> float: return float(eq_at.call(a)) + (crown - float(eq_at.call(a))) * cos(th)))
	if k.detail <= 0.45:   # (far off: every other row, its underside shut flat)
		var few: Array = []
		for i in range(0, rows.size(), 2): few.push_back(rows[i])
		k.grid(few, true, true); k.cap(few[few.size() - 1], Vector3(0, 0, HELM_Z)); k.cap(few[0], Vector3(0, 0.4, HELM_Z)); return
	k.grid(rows, true, true); k.cap(rows[rows.size() - 1], Vector3(0, 0, HELM_Z))
	# the inside: from the brim's inner edge up under the dome (seen from below: dark and hollow, the head in it)
	var inner: Array = [rows[0], ring.call(func(a: float) -> float: return 0.95, func(a: float) -> float: return float(rim.call(a)) + 0.012),
		ring.call(func(a: float) -> float: return 0.9, func(a: float) -> float: return float(rim.call(a)) + 0.034)]
	k.grid(inner, true, true, [], PackedFloat32Array(), false, Vector3.DOWN)
	k.cap(inner[2], Vector3(0, 0.4, HELM_Z))

## the arm's upper part, the sleeve, hanging from the shoulder (its length down -y, its front +z; built for his left arm,
## its outside +x: the right's is the same mirrored)
static func _uarm(k: ArtKit) -> void:
	loft(k, UARM, 22, 2.1, 2, true, true)
	k.ball(Vector3(0.0, -0.285, -0.035), Vector3(0.046, 0.04, 0.03), 12, 6)   # the elbow's point
	if k.detail <= 0.6: return
	var seam := PackedVector3Array()   # the parting line down its outside
	for y: float in [0.03, -0.05, -0.15, -0.25, -0.3]: seam.push_back(Vector3(float(_row_at(UARM, y)[0]) - 0.001, y, 0.0))
	k.tube(seam, 0.0032, 5, false)
	for c: Array in [[-0.2, 0.3], [-0.24, -0.25]]:   # two creases in the sleeve over the elbow's inside
		k.at(Vector3(0.0, float(c[0]), 0.045), Vector3(float(c[1]), 0.0, PI / 2)); k.torus(0.03, 0.006, 10, 5, -0.9, 0.9); k.pop()

## the forearm: the sleeve to its cuff, then the bare wrist
static func _farm(k: ArtKit) -> void:
	loft(k, FARM, 20, 2.1, 2, true, true)
	if k.detail <= 0.6: return
	var seam := PackedVector3Array()
	for y: float in [0.02, -0.06, -0.14, -0.19]: seam.push_back(Vector3(float(_row_at(FARM, y)[0]) - 0.001, y, 0.0))
	k.tube(seam, 0.0032, 5, false)
	button(k, Vector3(0.05, -0.206, -0.012), Vector3(1, 0, -0.3).normalized(), 0.0065, 0.003)   # the cuff's button

## a fist round a grip (its axis along x through the fist's middle, S_FIST below the wrist): the knuckles in front, the
## thumb over
static func _fist(k: ArtKit) -> void:
	_rb(k, Vector3(0.074, 0.092, 0.066), Vector3(0, -S_FIST - 0.004, 0.0), 0.024, 3)
	k.ball(Vector3(0, -0.012, 0.0), Vector3(0.034, 0.024, 0.03), 12, 6)   # (the wrist into the hand)
	if k.detail <= 0.45: return
	for i in (4 if k.detail > 0.6 else 0):   # the four fingers wrapped round, their joints in a row
		var x := -0.027 + 0.018 * i
		k.ball(Vector3(x, -S_FIST - 0.03, 0.022), Vector3(0.0095, 0.02, 0.016), 8, 6)
		k.ball(Vector3(x, -S_FIST + 0.004, 0.033), Vector3(0.009, 0.014, 0.008), 8, 6)
	k.tube(PackedVector3Array([Vector3(0.03, -0.03, -0.02), Vector3(0.026, -0.05, -0.034), Vector3(0.008, -0.064, -0.036)]), PackedFloat32Array([0.013, 0.012, 0.011]), 8, true)   # the thumb

## a flat hand (the salute's): fingers together and straight on from the wrist, the thumb along their side
static func _flat(k: ArtKit) -> void:
	k.ball(Vector3(0, -0.012, 0.0), Vector3(0.034, 0.024, 0.026), 12, 6)
	_rb(k, Vector3(0.07, 0.078, 0.026), Vector3(0, -0.05, 0.0), 0.011, 2)
	for i in 4:
		var x := -0.025 + 0.0167 * i; var L := 0.05 if i == 1 or i == 2 else 0.044
		k.tube(PackedVector3Array([Vector3(x, -0.082, 0.0), Vector3(x, -0.082 - L, 0.002)]), PackedFloat32Array([0.0085, 0.0075]), 8, true)
	k.tube(PackedVector3Array([Vector3(0.034, -0.03, 0.004), Vector3(0.034, -0.07, 0.006)]), PackedFloat32Array([0.01, 0.009]), 8, true)

## the thigh, down from the hip (its front +z; built for his left leg, the outside +x)
static func _thigh(k: ArtKit) -> void:
	var n := THIGH.size()
	loft(k, THIGH.slice(0, n - 1), 22, 2.1, 2, true, false); loft(k, THIGH.slice(n - 2), 22, 2.1, 1, false, true)
	if k.detail <= 0.6: return
	var seam := PackedVector3Array()
	for y: float in [0.0, -0.1, -0.25, -0.43]:
		var r := _row_at(THIGH, y); seam.push_back(Vector3(float(r[3]) + float(r[0]) - 0.001, y, float(r[4])))
	k.tube(seam, 0.0035, 5, false)
	for c: Array in [[-0.36, 0.25], [-0.4, -0.2]]:   # creases over the knee's back
		k.at(Vector3(0.0, float(c[0]), -0.07), Vector3(float(c[1]), 0.0, PI / 2)); k.torus(0.04, 0.006, 10, 5, -0.8, 0.8); k.pop()

## the shin: the trouser leg bloused over the boot's top, the boot's shaft down to the ankle
static func _shin(k: ArtKit) -> void:
	loft(k, SHIN.slice(0, 2), 22, 2.1, 1, true, false); loft(k, SHIN.slice(1), 22, 2.1, 2, false, true)
	if k.detail > 0.6:
		var seam := PackedVector3Array()
		for y: float in [0.04, -0.06, -0.12]:
			var r := _row_at(SHIN, y); seam.push_back(Vector3(float(r[0]) - 0.001, y, float(r[4])))
		k.tube(seam, 0.0035, 5, false)
	if k.detail > 0.6:
		for i in 9:   # the blousing's folds round the trouser leg's bottom, hanging over the boot's top
			var a := TAU * float(i) / 9.0 + 0.3; var r := _row_at(SHIN, -0.14); var y := -0.142 + 0.008 * sin(a * 3.0)
			var p := Vector3(float(r[0]) * cos(a), y, float(r[4]) + (float(r[1]) if sin(a) >= 0.0 else float(r[2])) * sin(a))
			var n := Vector3(cos(a) / float(r[0]), 0.0, sin(a) / (float(r[1]) if sin(a) >= 0.0 else float(r[2]))).normalized()
			k.toward(p - n * 0.006, -n, Vector3.UP); k.ball(Vector3.ZERO, Vector3(0.017 + 0.004 * sin(a * 2.0), 0.026, 0.011), 8, 6); k.pop()
		var seam2 := PackedVector3Array()   # the boot's back seam
		for y: float in [-0.18, -0.27, -0.36, -0.4]:
			var r := _row_at(SHIN, y); seam2.push_back(Vector3(0.0, y, float(r[4]) - float(r[2]) + 0.001))
		k.tube(seam2, 0.003, 5, false)
	if k.detail > 0.45: k.at(Vector3(0, -0.175, -0.01)); k.torus(0.064, 0.0055, 22, 5); k.pop()   # the boot's top edge

## the boot's foot below the ankle: the toe cap, the welt round the sole, the heel
static func _foot(k: ArtKit) -> void:
	var rows := [[-0.088, 0.03, -0.03], [-0.08, 0.044, 0.02], [-0.05, 0.05, 0.035], [-0.01, 0.053, 0.035], [0.04, 0.055, 0.008], [0.09, 0.056, -0.02],
		[0.14, 0.054, -0.032], [0.175, 0.047, -0.038], [0.198, 0.034, -0.043], [0.21, 0.016, -0.048]]   # [z, half-width, top] (the sole at -0.05)
	var far := k.detail <= 0.45
	if far: rows = thin_rows(rows, 5)
	elif k.detail <= 0.6: rows = thin_rows(rows, 7)
	var m := k.sides(20); var rings: Array = []; var bot := -S_ANKLE + (0.0 if far else 0.014)
	for r: Array in rows:
		var z: float = r[0]; var hw: float = r[1]; var top: float = r[2]; var mid := (top + bot) * 0.5; var ring := PackedVector3Array()
		for j in m:
			var a := TAU * float(j) / m; var c := cos(a); var s := sin(a)
			var y := mid + (top - mid) * signf(s) * pow(absf(s), 0.8) if s >= 0.0 else mid + (mid - bot) * signf(s) * pow(absf(s), 0.35)
			ring.push_back(Vector3(hw * signf(c) * pow(absf(c), 0.75), y, z))
		rings.push_back(ring)
	k.grid(rings, true, true)
	k.cap(rings[0], Vector3(0, 0, 0.1)); k.cap(rings[rings.size() - 1], Vector3(0, 0, 0.0))
	if far: return
	# the sole: a welt a little wider than the boot, and the heel block
	var sole := PackedVector2Array()
	for r: Array in rows: sole.push_back(Vector2(float(r[1]) + 0.006, float(r[0])))
	for i in range(rows.size() - 1, -1, -1): sole.push_back(Vector2(-float(rows[i][1]) - 0.006, float(rows[i][0])))
	k.at(Vector3(0, -S_ANKLE + 0.008, 0.0), Vector3(PI / 2, 0, 0)); k.extrude(sole, 0.016, 0.004 if k.detail > 0.6 else 0.0, 1 if k.detail > 0.6 else 0); k.pop()
	_rb(k, Vector3(0.1, 0.022, 0.07), Vector3(0, -S_ANKLE + 0.011, -0.05), 0.005, 1)
	k.ball(Vector3(0, -0.015, 0.0), Vector3(0.056, 0.045, 0.06), 12, 6)   # (the ankle into the boot's shaft)

## the rifle (see R_BUTT): its stock, the receiver, the magazine and the trigger guard, the handguard, the barrel and
## its sights; a sniper's longer, with a scope
static func _rifle(k: ArtKit, sniper: bool) -> void:
	var mz := R_MUZZLE_SNIPER if sniper else R_MUZZLE; var fine := k.detail > 0.6; var mid := k.detail > 0.45
	# the stock and the forend: a rounded slab along z, deep at the butt, thin at the wrist, the forend under the barrel
	var st := [[R_BUTT, 0.019, -0.074, 0.03], [R_BUTT + 0.012, 0.02, -0.075, 0.031], [-0.16, 0.019, -0.06, 0.028], [-0.075, 0.017, -0.042, 0.022],
		[-0.025, 0.0155, -0.028, 0.019], [0.02, 0.017, -0.031, 0.022], [0.17, 0.018, -0.031, 0.026], [0.34, 0.017, -0.028, 0.024], [0.49, 0.015, -0.022, 0.02], [0.51, 0.012, -0.016, 0.016]]
	if not mid: st = thin_rows(st, 5)
	var m := k.sides(14); var rings: Array = []
	for r: Array in st:
		var z: float = r[0]; var hw: float = r[1]; var lo: float = r[2]; var hi: float = r[3]; var md := (lo + hi) * 0.5; var ring := PackedVector3Array()
		for j in m:
			var a := TAU * float(j) / m; var c := cos(a); var sn := sin(a)
			ring.push_back(Vector3(hw * signf(c) * pow(absf(c), 0.6), md + (hi - md) * signf(sn) * pow(absf(sn), 0.6), z))
		rings.push_back(ring)
	k.grid(rings, true, true); k.cap(rings[0], Vector3(0, 0, 0.1)); k.cap(rings[rings.size() - 1], Vector3(0, 0, 0.0))
	if mid: _rb(k, Vector3(0.042, 0.112, 0.012), Vector3(0, -0.022, R_BUTT - 0.004), 0.004, 1)   # the butt plate
	_rb(k, Vector3(0.03, 0.04, 0.19), Vector3(0, 0.035, 0.075), 0.006 if mid else 0.0, 2 if mid else 0)   # the receiver
	if fine: _rb(k, Vector3(0.026, 0.018, 0.05), Vector3(0, 0.06, 0.12), 0.004, 1)   # the rear sight's block
	_rb(k, Vector3(0.034, 0.03, 0.3), Vector3(0, 0.042, 0.345), 0.008 if mid else 0.0, 2 if mid else 0)   # the handguard over the barrel
	k.at(Vector3(0, 0.035, 0.16), Vector3(PI / 2, 0, 0)); k.cyl(0.0105, 0.0095, mz - 0.16, 12); k.pop()   # the barrel (its own frame turned: +y along +z)
	if mid: k.at(Vector3(0, 0.035, mz - 0.014), Vector3(PI / 2, 0, 0)); k.cyl(0.0135, 0.0135, 0.016, 12); k.pop()   # the muzzle's ring
	if mid: _rb(k, Vector3(0.006, 0.03, 0.012), Vector3(0, 0.055, mz - 0.03), 0.002, 1)   # the front sight
	if mid: _rb(k, Vector3(0.02, 0.012, 0.15), Vector3(0, 0.012, 0.57), 0.004, 1)   # the gas cylinder under the barrel
	if mid: k.at(Vector3(0, 0.032, 0.48)); _rb(k, Vector3(0.042, 0.06, 0.016), Vector3.ZERO, 0.005, 1); k.pop()   # the band
	# the magazine, curving a little forward, and the trigger guard
	k.at(Vector3(0, -0.03, 0.085), Vector3(-0.12, 0, 0)); _rb(k, Vector3(0.024, 0.09, 0.05), Vector3(0, -0.045, 0.0), 0.005 if mid else 0.0, 2 if mid else 0); k.pop()
	if fine:
		k.at(Vector3(0, -0.032, 0.03), Vector3(0, PI / 2, 0)); k.torus(0.02, 0.0045, 10, 5, PI * 0.05, PI * 0.95); k.pop()
		_rb(k, Vector3(0.006, 0.02, 0.006), Vector3(0, -0.035, 0.03), 0.002, 1)   # the trigger
		for z: float in [-0.16, 0.41]: k.at(Vector3(0, -0.034 if z < 0.0 else -0.028, z), Vector3(0, PI / 2, 0)); k.torus(0.01, 0.003, 8, 4); k.pop()   # the sling's swivels
	if sniper:   # the scope on its two rings
		k.at(Vector3(0, 0.1, -0.03), Vector3(PI / 2, 0, 0))
		k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.022, 0.0), Vector2(0.023, 0.02), Vector2(0.016, 0.05), Vector2(0.016, 0.2), Vector2(0.023, 0.24), Vector2(0.024, 0.26), Vector2(0.0, 0.26)]), 14, 0.0, TAU, true, false)
		k.pop()
		for z: float in [0.04, 0.15]: _rb(k, Vector3(0.016, 0.05, 0.02), Vector3(0, 0.07, z), 0.004, 1)

## the grenade (a pineapple): its body cut in squares, the fuse on top, the lever down its side, the ring
static func _grenade(k: ArtKit) -> void:
	k.ball(Vector3.ZERO, Vector3(0.032, 0.04, 0.032), 12, 8)
	for i in (4 if k.detail > 0.6 else 0):
		for j in 8:
			var y := -0.027 + 0.018 * i; var a := TAU * j / 8.0 + (0.2 if i % 2 else 0.0)
			var r := 0.032 * sqrt(maxf(0.0, 1.0 - pow(y / 0.04, 2.0)))
			k.at(Vector3(cos(a) * r, y, sin(a) * r), Vector3(0, -a, 0)); k.slab(-0.004, -0.007, -0.008, 0.004, 0.007, 0.008, true); k.pop()
	k.at(Vector3(0, 0.036, 0)); k.cyl(0.012, 0.011, 0.022, 10); k.pop()
	k.tube(PackedVector3Array([Vector3(0.0, 0.055, 0.008), Vector3(0.0, 0.05, 0.026), Vector3(0.0, 0.01, 0.038), Vector3(0.0, -0.03, 0.034)]), 0.004, 5, true)
	k.at(Vector3(0.018, 0.05, 0.0), Vector3(0, 0, PI / 2)); k.torus(0.012, 0.0025, 12, 4); k.pop()

# ---------------- his meshes ----------------
const MID_DETAIL := 0.55
const FAR_DETAIL := 0.3
## a piece of him at a level of detail (0 near, 1 a little way off, 2 far: what the one far-off mesh is made of)
static func part(name: String, lod := 0) -> ArrayMesh:
	var d: float = [1.0, MID_DETAIL, FAR_DETAIL][lod]; var key: String = "s_" + name + ["", "_mid", "_far"][lod]
	var right := name.ends_with("_r"); var base := name.trim_suffix("_r").trim_suffix("_l")
	var make: Callable
	match base:
		"base": make = func(k: ArtKit) -> void: _base(k)
		"hips": make = func(k: ArtKit) -> void: _hips(k)
		"torso": make = func(k: ArtKit) -> void: _torso(k, true)
		"torso_bare": make = func(k: ArtKit) -> void: _torso(k, false)
		"head": make = func(k: ArtKit) -> void: _head(k, true)
		"head_bare": make = func(k: ArtKit) -> void: _head(k, false)
		"helmet": make = func(k: ArtKit) -> void: _helmet(k)
		"canteen": make = func(k: ArtKit) -> void: _canteen(k, false)
		"uarm": make = func(k: ArtKit) -> void: _uarm(k)
		"farm": make = func(k: ArtKit) -> void: _farm(k)
		"fist": make = func(k: ArtKit) -> void: _fist(k)
		"flat": make = func(k: ArtKit) -> void: _flat(k)
		"thigh": make = func(k: ArtKit) -> void: _thigh(k)
		"shin": make = func(k: ArtKit) -> void: _shin(k)
		"foot": make = func(k: ArtKit) -> void: _foot(k)
		"rifle": make = func(k: ArtKit) -> void: _rifle(k, false)
		"rifle_sniper": make = func(k: ArtKit) -> void: _rifle(k, true)
		"grenade": make = func(k: ArtKit) -> void: _grenade(k)
	var paint := func(k: ArtKit) -> void:
		k.paint(Color.WHITE, 0.0, 0.5, ArtKit.PLAIN, 0, 1.0)   # (white, its alpha 1: the plastic's own colour and see-through do the rest)
		if right: k.push(Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO))
		make.call(k)
		if right: k.pop()
	return _mesh(key, paint, d)

## the corners of one of his pieces at its coarsest, each once (the mesh has each as often as faces meet there): what a
## soldier who topples is laid down by (ToyBreak.lie_angle). Read out of the mesh once (ToyFoes.warm, as a level starts), not
## at every fall
static var _corners := {}
static func corners(name: String) -> PackedVector3Array:
	if not _corners.has(name):
		var seen := {}; var out := PackedVector3Array()
		for v: Vector3 in (RaceArt.arrays(part(name, 2))[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			if not seen.has(v): seen[v] = true; out.push_back(v)
		_corners[name] = out
	return _corners[name]

# ---------------- his rig ----------------
# port arms (the photographs' pose): the rifle across his chest, its butt by his right hip, its muzzle up past his left
# shoulder; in the upper body's frame
const PORT_GRIP := Vector3(-0.07, 0.17, 0.15)
const PORT_AXIS := Vector3(0.907, 0.42, -0.014)
const PORT_UP := Vector3(-0.42, 0.907, 0.08)
const PORT_WRIST_R := Vector3(-0.55, -0.3, -0.8)
const PORT_WRIST_L := Vector3(0.35, -0.77, -0.51)
const PORT_POLE_R := Vector3(-1.0, -0.1, -0.2)
const PORT_POLE_L := Vector3(0.45, -1.0, -0.3)
const KNEEL_Y := 0.52          # the hips' height kneeling
const SHOULDER_POCKET := Vector3(-0.115, 0.4, 0.05)   # where the butt goes, aiming

## his body as nodes under root, every piece wearing mat: the base; the pelvis with the hips and the upper body (the
## torso, the head and its helmet, both arms, the hands, the rifle); the legs. Returned by name, with the list of pieces
static func soldier_rig(root: Node3D, mat: Material, sniper: bool) -> Dictionary:
	var R := {"root": root, "sniper": sniper, "helmet": true, "canteen": true, "flat": false, "parts": [], "lod": 0, "on_base": true}
	var add := func(parent: Node3D, mesh_name: String, name: String) -> MeshInstance3D:
		var m := MeshInstance3D.new(); m.mesh = part(mesh_name); m.material_override = mat; m.name = name; parent.add_child(m)
		(R.parts as Array).push_back([m, mesh_name]); return m
	R.base = add.call(root, "base", "Base")
	var pel := Node3D.new(); pel.name = "Pelvis"; root.add_child(pel); pel.position = Vector3(0, S_HIP.y, 0); R.pelvis = pel
	R.hips = add.call(pel, "hips", "Hips")
	var up := Node3D.new(); up.name = "Upper"; pel.add_child(up); up.position = Vector3(0, S_WAIST, 0); R.upper = up
	R.torso = add.call(up, "torso", "Torso")
	var hd := Node3D.new(); hd.name = "Head"; up.add_child(hd); hd.position = S_NECK; R.head = hd
	R.face = add.call(hd, "head", "Face")
	for sd: String in ["l", "r"]:
		R["uarm_" + sd] = add.call(up, "uarm_" + sd, "UArm_" + sd); R["farm_" + sd] = add.call(up, "farm_" + sd, "FArm_" + sd)
		R["hand_" + sd] = add.call(up, "fist_" + sd, "Hand_" + sd)
	R.rifle = add.call(up, "rifle_sniper" if sniper else "rifle", "Rifle")
	for sd: String in ["l", "r"]:
		R["thigh_" + sd] = add.call(root, "thigh_" + sd, "Thigh_" + sd); R["shin_" + sd] = add.call(root, "shin_" + sd, "Shin_" + sd)
		R["foot_" + sd] = add.call(root, "foot_" + sd, "Foot_" + sd)
	var nade := MeshInstance3D.new(); nade.mesh = part("grenade"); nade.material_override = mat; nade.name = "Grenade"; nade.visible = false
	nade.position = Vector3(0, -S_FIST, 0.0); (R.hand_r as Node3D).add_child(nade); R.nade = nade
	pose(R, stand())
	return R

## the helmet or the canteen gone from him (shot off): his head or torso without it
static func shed(R: Dictionary, what: String) -> void:
	R[what] = false; var lod := int(R.get("lod", 0))
	if what == "helmet": (R.face as MeshInstance3D).mesh = part("head_bare", lod); _rename(R, R.face, "head_bare")
	else: (R.torso as MeshInstance3D).mesh = part("torso_bare", lod); _rename(R, R.torso, "torso_bare")
static func _rename(R: Dictionary, m: MeshInstance3D, name: String) -> void:
	for it: Array in R.parts:
		if it[0] == m: it[1] = name

## a rifle's frame: its grip at g, along axis, its sights' side up as near up_hint as can be
static func rifle_xf(g: Vector3, axis: Vector3, up_hint: Vector3) -> Transform3D:
	var z := axis.normalized(); var y := (up_hint - z * up_hint.dot(z)).normalized(); var x := y.cross(z)
	return Transform3D(Basis(x, y, z), g)
## where a hand goes to hold the rifle rf at q (in the rifle's frame): its fist round the rifle there, its wrist toward `wrist`
static func hold(rf: Transform3D, q: Vector3, wrist: Vector3) -> Transform3D:
	var g := rf * q; var x := rf.basis.z.normalized(); var y := (wrist - x * wrist.dot(x)).normalized(); var z := x.cross(y)
	return Transform3D(Basis(x, y, z), g + y * S_FIST)
static func _foot_xf(at: Vector3, yaw: float, pitch := 0.0) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), at)

## standing at port arms on his base, as the photographs have him (on false: the same off it, on the floor)
static func stand(on := true) -> Dictionary:
	var rf := rifle_xf(PORT_GRIP, PORT_AXIS, PORT_UP); var dy := 0.0 if on else S_BASE_T
	return {"pelvis": Vector3(0, S_HIP.y - dy, 0), "prot": Vector3.ZERO, "urot": Vector3.ZERO, "hrot": Vector3.ZERO, "rifle": rf,
		"hand_r": hold(rf, Vector3.ZERO, PORT_WRIST_R), "hand_l": hold(rf, R_FORE, PORT_WRIST_L), "pole_r": PORT_POLE_R, "pole_l": PORT_POLE_L,
		"foot_r": _foot_xf(Vector3(-S_FOOT_OUT, S_BASE_T + S_ANKLE - dy, 0.0), -S_FOOT_YAW), "foot_l": _foot_xf(Vector3(S_FOOT_OUT, S_BASE_T + S_ANKLE - dy, 0.0), S_FOOT_YAW),
		"knee_r": Vector3(-0.15, 0.0, 1.0), "knee_l": Vector3(0.15, 0.0, 1.0), "flat": 0.0, "base": 1.0 if on else 0.0}

## kneeling to fire (the film's): his right knee down, the left foot forward, the rifle at his shoulder aimed straight
## ahead and pitch up (radians), his body turned a little to it. kneel 0: the same standing (his feet apart, off his base)
static func aim(pitch: float, kneel := 1.0) -> Dictionary:
	var urot := Vector3(-0.08 * kneel, -0.5, 0.0); var ub := Basis.from_euler(urot)
	var dir := ub.inverse() * Vector3(0.0, sin(pitch), cos(pitch))   # (straight ahead, in the turned upper body's frame)
	var g := SHOULDER_POCKET + dir * -R_BUTT; var rf := rifle_xf(g, dir, Vector3(0.0, 1.0, 0.0))
	var py := lerpf(S_HIP.y - 0.11, KNEEL_Y, kneel)
	var P := {"pelvis": Vector3(0, py, -0.06 * kneel), "prot": Vector3.ZERO, "urot": urot, "hrot": Vector3(0.12 - pitch * 0.5, 0.45, 0.12), "rifle": rf,
		"hand_r": hold(rf, Vector3.ZERO, Vector3(-0.4, -0.7, -0.6)), "hand_l": hold(rf, R_FORE, Vector3(0.1, -1.0, -0.1)), "pole_r": Vector3(-1.0, -0.5, -0.2), "pole_l": Vector3(0.4, -1.0, 0.0),
		"flat": 0.0, "base": 0.0}
	if kneel > 0.5:
		P.foot_r = _foot_xf(Vector3(-0.11, 0.13, -0.4), -0.1, 1.05); P.knee_r = Vector3(0.0, -0.4, 1.0)
		P.foot_l = _foot_xf(Vector3(0.14, S_ANKLE + 0.003, 0.3), 0.15); P.knee_l = Vector3(0.1, 0.25, 1.0)
	else:
		P.foot_r = _foot_xf(Vector3(-0.31, S_ANKLE + 0.003, -0.14), -0.45); P.knee_r = Vector3(-0.6, 0.0, 1.0)
		P.foot_l = _foot_xf(Vector3(0.29, S_ANKLE + 0.003, 0.17), 0.3); P.knee_l = Vector3(0.6, 0.0, 1.0)
	return P

## running at port arms (ph: the stride's phase, radians; amp: how long his stride, 0 standing still)
static func run(ph: float, amp := 1.0) -> Dictionary:
	var P := stand(); P.base = 0.0
	var bob := absf(sin(ph)) * 0.035 * amp
	P.pelvis = Vector3(0, S_HIP.y - S_BASE_T - 0.035 * amp + bob, 0.03 * amp); P.prot = Vector3(0.08 * amp, 0.12 * sin(ph) * amp, 0.0)
	P.urot = Vector3(0.1 * amp, -0.18 * sin(ph) * amp, 0.0); P.hrot = Vector3(-0.08 * amp, 0.06 * sin(ph) * amp, 0.0)
	var rf: Transform3D = P.rifle; rf.origin += Vector3(0.0, 0.015 * cos(ph * 2.0) * amp, 0.02 * amp); P.rifle = rf
	P.hand_r = hold(rf, Vector3.ZERO, PORT_WRIST_R); P.hand_l = hold(rf, R_FORE, PORT_WRIST_L)
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0; var q := ph + (0.0 if sd == "l" else PI)
		var lift := maxf(0.0, -sin(q)) * 0.2 * amp; var z := 0.36 * cos(q) * amp + 0.04 * amp
		P["foot_" + sd] = _foot_xf(Vector3(s * 0.11, S_ANKLE + 0.003 + lift, z), s * 0.08, (0.5 * maxf(0.0, -sin(q)) - 0.25 * maxf(0.0, cos(q)) * maxf(0.0, sin(q))) * amp)
		P["knee_" + sd] = Vector3(s * 0.1, 0.0, 1.0)
	return P

## saluting (the film's, at its start and its end): his right hand flat at his helmet's brim, the rifle in his left hand
## at his side, its muzzle up
static func salute(on := true) -> Dictionary:
	var P := stand(on)
	_trail(P)
	var w := Vector3(-0.15, 0.6, 0.09)   # (the wrist, out to his right in front of his face)
	var fing := (Vector3(-0.045, 0.665, 0.135) - w).normalized(); var y := -fing; var z := Vector3(0.15, -0.55, 0.82); z = (z - y * z.dot(y)).normalized(); var x := y.cross(z)
	P.hand_r = Transform3D(Basis(x, y, z), w); P.pole_r = Vector3(-1.0, 0.25, -0.15); P.flat = 1.0
	return P
## the rifle carried in his left hand at his side, held by its forend, its muzzle forward and up
static func _trail(P: Dictionary) -> void:
	var axis := Vector3(0.08, 0.62, 0.78).normalized(); var wl := Vector3(0.235, -0.02, 0.05)
	var rf := rifle_xf(Vector3.ZERO, axis, Vector3(0.6, 0.0, 0.0))
	var hl := hold(rf, R_FORE, Vector3(0.15, 1.0, -0.1))   # (in the rifle's own place first, then moved: the wrist at wl)
	var off := wl - hl.origin; rf.origin += off; hl.origin += off
	P.rifle = rf; P.hand_l = hl; P.pole_l = Vector3(0.3, -0.2, -1.0)

## throwing a grenade (t 0..1): the arm back and up behind his head, over, and through; the grenade goes at RELEASE
const RELEASE := 0.62
static func throw(t: float) -> Dictionary:
	var P := stand(); P.base = 0.0; _trail(P)
	P.foot_r = _foot_xf(Vector3(-0.17, S_ANKLE + 0.003, -0.2), -0.4); P.foot_l = _foot_xf(Vector3(0.16, S_ANKLE + 0.003, 0.22), 0.1)
	var keys := [[0.0, Vector3(-0.28, 0.25, 0.1), -0.1, 0.0], [0.45, Vector3(-0.34, 0.62, -0.26), -0.75, -0.15], [RELEASE, Vector3(-0.2, 0.72, 0.2), 0.2, 0.12],
		[0.8, Vector3(-0.02, 0.38, 0.45), 0.55, 0.25], [1.0, Vector3(-0.15, 0.2, 0.3), 0.3, 0.1]]
	var a: Array = keys[0]; var b: Array = keys[keys.size() - 1]
	for i in keys.size() - 1:
		if t >= float(keys[i][0]) and t <= float(keys[i + 1][0]): a = keys[i]; b = keys[i + 1]; break
	var f := smoothstep(0.0, 1.0, (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001))
	var w: Vector3 = (a[1] as Vector3).lerp(b[1], f)
	P.urot = Vector3(lerpf(a[3], b[3], f), lerpf(a[2], b[2], f), 0.0); P.prot = Vector3(0.0, lerpf(a[2], b[2], f) * 0.3, 0.0)
	P.pelvis = Vector3(0, S_HIP.y - 0.05, 0.0); P.hrot = Vector3(0.0, -lerpf(a[2], b[2], f) * 0.6, 0.0)
	var y := (w - Vector3(-0.2, 0.395, 0.0)).normalized() * -1.0; var z := Vector3(0, 0, 1); z = (z - y * z.dot(y)).normalized()
	P.hand_r = Transform3D(Basis(z.cross(y) * -1.0, y, z), w); P.pole_r = Vector3(-1.0, -0.6, -0.4)
	return P

## two poses mixed (w 0: a, 1: b)
static func blend(a: Dictionary, b: Dictionary, w: float) -> Dictionary:
	if w <= 0.0: return a
	if w >= 1.0: return b
	var out := {}
	for key in a:
		var x = a[key]; var y = b.get(key, x)
		if x is Vector3: out[key] = (x as Vector3).lerp(y, w)
		elif x is Transform3D: out[key] = (x as Transform3D).interpolate_with(y, w)
		elif x is float: out[key] = lerpf(x, y, w)
		else: out[key] = y if w > 0.5 else x
	return out

## where the middle joint (a knee, an elbow) goes for a limb from a to t, bent toward pole; and where its end can reach
static func _ik(a: Vector3, t: Vector3, l1: float, l2: float, pole: Vector3) -> Array:
	var d := t - a; var L := clampf(d.length(), absf(l1 - l2) + 0.002, l1 + l2 - 0.0008); var dir := d.normalized() if d.length() > 0.0001 else Vector3.DOWN
	var along := (l1 * l1 - l2 * l2 + L * L) / (2.0 * L); var h := sqrt(maxf(0.0, l1 * l1 - along * along))
	var pp := pole - dir * pole.dot(dir)
	if pp.length() < 0.0001: pp = Vector3.FORWARD - dir * dir.z
	return [a + dir * along + pp.normalized() * h, a + dir * L]
## a bone's node from a down to b (its -y along the bone), its front (+z) as near fwd as can be
static func _bone(n: Node3D, a: Vector3, b: Vector3, fwd: Vector3) -> void:
	var y := (a - b).normalized(); var z := fwd - y * fwd.dot(y)
	if z.length() < 0.0001: z = Vector3.BACK - y * y.z
	z = z.normalized(); n.transform = Transform3D(Basis(y.cross(z), y, z), a)

## puts him in a pose
static func pose(R: Dictionary, P: Dictionary) -> void:
	var pel: Node3D = R.pelvis; pel.position = P.pelvis; pel.rotation = P.prot
	(R.upper as Node3D).rotation = P.urot; (R.head as Node3D).rotation = P.hrot
	(R.rifle as Node3D).transform = P.rifle
	var flat := float(P.flat) > 0.5
	if flat != bool(R.flat):
		R.flat = flat; (R.hand_r as MeshInstance3D).mesh = part("flat_r" if flat else "fist_r", int(R.get("lod", 0))); _rename(R, R.hand_r, "flat_r" if flat else "fist_r")
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0; var sh := Vector3(s * S_SHO.x, S_SHO.y, S_SHO.z)
		var hx: Transform3D = P["hand_" + sd]; var pole: Vector3 = P["pole_" + sd]
		var ik := _ik(sh, hx.origin, S_UARM, S_FARM, pole); var el: Vector3 = ik[0]; var wr: Vector3 = ik[1]
		_bone(R["uarm_" + sd], sh, el, -pole); _bone(R["farm_" + sd], el, wr, -pole)
		(R["hand_" + sd] as Node3D).transform = Transform3D(hx.basis, wr)
		var hip: Vector3 = pel.transform * Vector3(s * S_HIP.x, 0.0, 0.0); var fx: Transform3D = P["foot_" + sd]; var kp: Vector3 = P["knee_" + sd]
		var lk := _ik(hip, fx.origin, S_THIGH, S_SHIN, kp); var kn: Vector3 = lk[0]; var an: Vector3 = lk[1]
		_bone(R["thigh_" + sd], hip, kn, kp); _bone(R["shin_" + sd], kn, an, kp)
		(R["foot_" + sd] as Node3D).transform = Transform3D(fx.basis, an)
	R.on_base = float(P.base) > 0.5
	if not bool(R.get("managed", false)): (R.base as Node3D).visible = bool(R.on_base)   # (in the game what of him shows is ToyFoes's to say)

## the muzzle, in his root's frame (as posed now)
static func muzzle(R: Dictionary) -> Vector3:
	var mz := R_MUZZLE_SNIPER if bool(R.sniper) else R_MUZZLE
	return (R.pelvis as Node3D).transform * (R.upper as Node3D).transform * (R.rifle as Node3D).transform * Vector3(0.0, 0.035, mz)

static var _far := {}
static func has_far(key: String) -> bool: return _far.has(key)
## the far mesh for a pose and what he still has on him, by its key: "<pose>|<sniper><helmet><canteen>" (1 or 0 each; a
## pose as pose_of names them). Made once, on a rig of its own (nobody's: whoever it is for is not moved), and kept
static func far_of(key: String) -> ArrayMesh:
	if _far.has(key): return _far[key]
	var flags := key.get_slice("|", 1); var root := Node3D.new(); var R := soldier_rig(root, null, flags.substr(0, 1) == "1")
	if flags.substr(1, 1) == "0": shed(R, "helmet")
	if flags.substr(2, 1) == "0": shed(R, "canteen")
	pose(R, pose_of(key.get_slice("|", 0)))
	var m := far_mesh(R, key); root.free()
	return m
## a pose by its name (what the far meshes are made in): standing on his base or off it ("g"), saluting likewise, kneeling
## to fire, throwing, carrying, and a run at port arms or aiming in four steps ("run0".."run3", "arun0".."arun3")
static func pose_of(name: String) -> Dictionary:
	var ph := TAU * float(name.right(1)) / 4.0 if name.begins_with("run") or name.begins_with("arun") else 0.0
	match name.rstrip("0123"):
		"carry": return carry(0.0, 0.0)
		"standg": return stand(false)
		"salute": return salute()
		"saluteg": return salute(false)
		"kneel": return aim(0.0, 1.0)
		"throw": return throw(0.45)
		"run": return run(ph, 1.0)
		"arun": return aim_run(ph, 1.0, 0.0)
	return stand()
## all of him as one coarse mesh, as he stands now (for far off: made once for each pose and state, and kept)
static func far_mesh(R: Dictionary, key: String) -> ArrayMesh:
	if _far.has(key): return _far[key]
	var root: Node3D = R.root
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var idx := PackedInt32Array()
	for it: Array in R.parts:
		var mi: MeshInstance3D = it[0]
		if mi == R.base and not bool(R.on_base): continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != root and a != null: t = (a as Node3D).transform * t; a = a.get_parent()
		var arr: Array = RaceArt.arrays(part(str(it[1]), 2)); var nb := t.basis.inverse().transposed(); var o := vs.size()
		for v: Vector3 in arr[Mesh.ARRAY_VERTEX]: vs.push_back(t * v)
		for n: Vector3 in arr[Mesh.ARRAY_NORMAL]: ns.push_back((nb * n).normalized())
		cs.append_array(arr[Mesh.ARRAY_COLOR]); uv.append_array(arr[Mesh.ARRAY_TEX_UV]); uv2.append_array(arr[Mesh.ARRAY_TEX_UV2])
		for i: int in arr[Mesh.ARRAY_INDEX]: idx.push_back(i + o)
	var out := []; out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = vs; out[Mesh.ARRAY_NORMAL] = ns; out[Mesh.ARRAY_COLOR] = cs; out[Mesh.ARRAY_TEX_UV] = uv; out[Mesh.ARRAY_TEX_UV2] = uv2; out[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out); _far[key] = am
	return am

# ---------------- for the game (ToyFoes, ToyBreak) ----------------
const STAND_HEAD := 1.53       # the head's pivot over his base's underside, standing (S_HIP.y + S_WAIST + S_NECK.y)

## the head's pivot height in his root's frame as he is posed now (how far down he has gone: kneeling, running)
static func head_y(R: Dictionary) -> float:
	return ((R.pelvis as Node3D).transform * (R.upper as Node3D).transform * (R.head as Node3D).position).y

## his pieces as fine as lod says (0 near, 1 a little way off; 2 is what the far mesh is made of)
static func set_lod(R: Dictionary, lod: int) -> void:
	if int(R.get("lod", 0)) == lod: return
	R.lod = lod
	for it: Array in R.parts: (it[0] as MeshInstance3D).mesh = part(str(it[1]), lod)
	if R.has("nade"): (R.nade as MeshInstance3D).mesh = part("grenade", lod)

## carrying something over his head in both hands (a team match's battery), walking or running as run has him (amp 0:
## standing), his rifle slung across his back
static func carry(ph: float, amp: float) -> Dictionary:
	var P := run(ph, amp)
	P.urot = Vector3(-0.05, 0.0, 0.0); P.hrot = Vector3(0.1, 0.0, 0.0)
	P.rifle = rifle_xf(Vector3(0.02, 0.22, -0.21), Vector3(0.55, 0.83, 0.0), Vector3(0.0, 0.0, -1.0))
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0
		P["hand_" + sd] = Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, -1, 0), Vector3(1, 0, 0)), Vector3(s * 0.17, 0.74, 0.16))   # (each fist over its wrist, under the load)
		P["pole_" + sd] = Vector3(s, -0.2, -0.4)
	return P

## firing on the move (a soldier sidestepping in a fight): his legs running, the rest of him aiming as he stands
static func aim_run(ph: float, amp: float, pitch: float) -> Dictionary:
	var P := run(ph, amp); var A := aim(pitch, 0.0)
	for key: String in ["urot", "hrot", "rifle", "hand_r", "hand_l", "pole_r", "pole_l"]: P[key] = A[key]
	return P

## a point on a lofted piece's skin: round at a (0 out to +x, PI/2 its front, +z), at height y (as _ring has it)
static func skin(rows: Array, sq: float, a: float, y: float) -> Vector3:
	var r := _row_at(rows, y); var e := 2.0 / sq; var c := cos(a); var s := sin(a)
	return Vector3(float(r[3]) + float(r[0]) * signf(c) * pow(absf(c), e), y, float(r[4]) + (float(r[1]) if s >= 0.0 else float(r[2])) * signf(s) * pow(absf(s), e))
## ...its outward way there
static func skin_normal(rows: Array, sq: float, a: float, y: float) -> Vector3:
	var e := 0.01; var ta := skin(rows, sq, a + e, y) - skin(rows, sq, a - e, y); var ty := skin(rows, sq, a, y + 0.004) - skin(rows, sq, a, y - 0.004)
	var n := ty.cross(ta).normalized(); var r := _row_at(rows, y)
	if n.dot(skin(rows, sq, a, y) - Vector3(float(r[3]), y, float(r[4]))) < 0.0: n = -n
	return n
## the place on a piece's skin nearest p (its height kept within the piece): [a, y, the point, how far p is from it]
static func skin_near(rows: Array, sq: float, p: Vector3) -> Array:
	var y0: float = rows[0][0]; var y1: float = rows[rows.size() - 1][0]
	var y := clampf(p.y, minf(y0, y1) + 0.01, maxf(y0, y1) - 0.01); var r := _row_at(rows, y)
	var dx := (p.x - float(r[3])) / maxf(float(r[0]), 0.001); var dz := (p.z - float(r[4])) / maxf(float(r[1]) if p.z >= float(r[4]) else float(r[2]), 0.001)
	var h := sq * 0.5; var a := atan2(signf(dz) * pow(absf(dz), h), signf(dx) * pow(absf(dx), h))
	var q := skin(rows, sq, a, y)
	return [a, y, q, q.distance_to(p)]
