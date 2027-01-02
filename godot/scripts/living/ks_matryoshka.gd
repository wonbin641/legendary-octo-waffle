class_name KsMatryoshka
extends KsBase
## 마트료시카 대모 (1.90.0, the owner's guide §6.11): the living room's middle boss. A nesting doll 9 m tall asleep in the
## corner by the window: red lacquer, a gold scarf of roses over her grey hair, a cream apron with a bouquet tied in a gold bow,
## gold hems and dots, a painted face with long lashes, its lines a grandmother's. Inside her four more, each smaller and of
## its own paint: a yellow doll in a blue spotted scarf (a sunflower), a green one in a red one (berries), a purple one in a
## pink one with a ginger cat held in her sleeves (violets), and the gold baby (a red heart).
## Five shells, each its own share of her 4,900 (SHELLS) and its own rule:
##  1. she hops and slams down on the downbeat (SLAM: a shock ring 9 m out that you jump), or leans over and rolls at you;
##  2. she hops about you and throws three gold flowers on the beats of a bar, curving (FLOWERS);
##  3. she spins like a top for four bars, glancing off the walls (SPIN: your shots mostly glance off), then reels dizzy
##     (your shots do half again as much);
##  4. the shell game: three plain purple dolls come out of nowhere and the four of them shuffle on the beats (SHELL_GAME);
##     only she has the cat (and only she hums: Music), a hit on one of the others cracks it open, empty;
##  5. the baby runs and hides under the furniture (FLEE: the coffee table, the console) and never fights.
## Each shell's share gone, she splits at her seam: the top half flies off and lands upright on the floor, the bottom stays
## where it was, both standing in the room for the rest of the fight (cover, in your way), and the next doll climbs out.
## She wakes when 50 of the room's toys are broken, when she is hit three times, when you come within 12 m of her, or five
## minutes into the fight, and her entrance takes four bars (the dust falling, her eyes opening, her top lifting a little
## and dropping: clunk); on a retry one bar.
## Her watch (LivingFoes.tick) runs all of this every frame, whatever Enemies.update does with her: act and pose are empty.

const SHELLS := [1800.0, 1300.0, 900.0, 600.0, 300.0]   # each shell's share of her 4,900 (ToyFoes.TOYS.matryoshka.hp)
const SIZE := [9.0, 7.0, 5.4, 4.0, 1.2]                 # each doll's height (m)
const FLOOR := [3100.0, 1800.0, 900.0, 300.0, 0.0]      # her health as each shell's share is gone
const WAKE := {"kills": 50, "hits": 3, "near": 12.0}
const SLAM := {"r": 9.0, "dmg": 30.0, "speed": 14.0, "kb": 6.0, "hop": 4.0, "high": 1.6, "band": 0.8}
const ROLL := {"speed": 7.0, "bars": 2, "dmg": 40.0, "kb": 8.0, "near": 12.0, "gap": 6}   # (as far as she rolls: 14 m and her radius)
const FLOWERS := {"n": 3, "dmg": 20.0, "speed": 12.0, "curve": 0.6, "hop": 5.0, "high": 1.2, "gap": 3, "far": 26.0}
const SPIN := {"bars": 4, "rest": 2, "deflect": 0.1, "dizzy": 1.5, "speed": 5.5, "turn": 1.6, "dmg": 25.0, "kb": 9.0, "gap": 0.6}
const SHELL_GAME := {"r": 5.5, "dmg": 15.0, "kb": 6.0, "still_bars": 2, "shuffle_bars": 2}
const FLEE := {"speed": 8.0, "near": 9.0}
const HIDE := [Vector3(-5.0, 0.0, -17.0), Vector3(0.0, 0.0, -66.5)]   # under the coffee table, under the console (ToyLiving)

# her shape: (radius, height) from her foot up, as fractions of her height; the halves part at SEAM
const PROFILE := [Vector2(0.300, 0.0), Vector2(0.318, 0.03), Vector2(0.338, 0.10), Vector2(0.345, 0.20), Vector2(0.337, 0.30),
	Vector2(0.315, 0.40), Vector2(0.290, 0.48), Vector2(0.258, 0.56), Vector2(0.228, 0.63), Vector2(0.212, 0.68), Vector2(0.214, 0.72),
	Vector2(0.218, 0.78), Vector2(0.205, 0.85), Vector2(0.170, 0.91), Vector2(0.125, 0.952), Vector2(0.075, 0.982), Vector2(0.035, 0.996),
	Vector2(0.0, 1.0)]
const SEAM := 0.40        # where her halves part (low enough that the next doll stands in her bottom half)
const WALL := 0.03        # her wood's thickness
const FOOT := 0.03        # ...under her (her bottom's floor)
const LIP := 0.035        # the lip her top half sits down over
const CEN := 0.70         # her top half's middle (it turns about this flying off)
const F := PI / 2.0       # her front (+z)
const EYE_Y := 0.805
const FACE_Y := 0.805; const FACE_W := 0.118; const FACE_H := 0.1
const AP_Y := 0.345; const AP_W := 0.19; const AP_H := 0.25     # her apron
const MOT_Y := 0.25       # the middle of what is painted on it

# each doll's paint: her lacquer, her scarf, her hair, her eyes, her apron's trim, her scarf's hem, what is on her apron and
# on her scarf
const LOOKS := [
	{"body": "c0242c", "scarf": "e0b040", "hair": "cfc8be", "iris": "3d6fb4", "trim": "e0b040", "edge": "8a1520", "motif": "bouquet", "pat": "roses"},
	{"body": "f2b52c", "scarf": "2f5fb8", "hair": "6b4226", "iris": "6b4226", "trim": "c0242c", "edge": "f4f1e8", "motif": "sunflower", "pat": "dots"},
	{"body": "2e8b4e", "scarf": "d63a3a", "hair": "8b4a28", "iris": "3f7a3a", "trim": "e0b040", "edge": "f4f1e8", "motif": "berries", "pat": "dots"},
	{"body": "6b3fa0", "scarf": "e98aa8", "hair": "e8c070", "iris": "6a4a9c", "trim": "e0b040", "edge": "f4f1e8", "motif": "violets", "pat": "flowers"},
]
const APRON := "f8f4ea"; const SKIN := "f4e3c8"; const SKIN_DK := "ecd0b0"; const BLUSH := "e25b5b"; const INK := "1e1b1a"
const GOLD := "e0b44c"; const INSIDE := "e8c890"; const CUT := "f0dcb0"; const LEAF := "3e8a3a"; const LEAF_DK := "2c6a2c"
const LIPS := "c8303a"; const BABY := "e6b94a"; const EYE_W := "fbf8f1"; const ROSE := "c0242c"; const WRINKLE := "b07a5a"
const CAT := "e8913a"; const CAT_DK := "b8622a"; const CAT_W := "f4ede0"

static var _ys := PackedFloat32Array()   # her outline, finely: heights...
static var _rs := PackedFloat32Array()   # ...radii...
static var _ls := PackedFloat32Array()   # ...how far along it from her foot...
static var _ns := PackedVector2Array()   # ...and its outward normal (radius, height)

static var _me: Enemies.Foe = null       # her (there is one)
static var _shown := false               # her name card seen (a retry: the banner)
static var skips := 0                    # a doll climbing out: the music skips (Music, M-09)
static var _end_t := -1.0                # the play time she broke at (her halves go then)
static var _halves: Array = []           # the halves she left: {n, boxes, s, top, t, from, to, T, v0, c0, c1, axis, landed, lod}
static var _shocks: Array = []           # her slams' rings on the floor: {n, m, at, y0, r, hit}
static var _fakes: Array = []            # the shell game's three others: {n, top, from, to, ctrl, cracked, hit}
static var _cracks: Array = []           # ...cracked open: {n, top, t, v, w}
static var _shock_m: ShaderMaterial = null
static var _glow_m: ShaderMaterial = null
static var _glow_add: ShaderMaterial = null   # (its pass of gold light over the lacquer, brightest at the edges)

# ---------------- her shape ----------------
## her outline made fine once (a spline through PROFILE): every height's radius, normal and the way along it
static func _dense() -> void:
	if not _ys.is_empty(): return
	var pts: Array = []
	for q: Vector2 in PROFILE: pts.push_back(Vector3(q.x, q.y, 0.0))
	var sp := ArtKit.spline(pts, 10); var last := -1.0
	for v: Vector3 in sp:
		var y := maxf(v.y, last + 1e-5); _ys.push_back(y); _rs.push_back(maxf(v.x, 0.0)); last = y
	var n := _ys.size(); _rs[n - 1] = 0.0
	var l := 0.0
	for i in n:
		if i > 0: l += Vector2(_rs[i] - _rs[i - 1], _ys[i] - _ys[i - 1]).length()
		_ls.push_back(l)
		var a := maxi(i - 1, 0); var b := mini(i + 1, n - 1)
		var d := Vector2(_rs[b] - _rs[a], _ys[b] - _ys[a])
		_ns.push_back(Vector2(d.y, -d.x).normalized())
	_ns[n - 1] = Vector2(0.0, 1.0)

static func _seg(arr: PackedFloat32Array, v: float) -> int:
	var lo := 0; var hi := arr.size() - 1
	if v <= arr[0]: return 0
	if v >= arr[hi]: return hi - 1
	while hi - lo > 1:
		var mid := (lo + hi) >> 1
		if arr[mid] <= v: lo = mid
		else: hi = mid
	return lo
static func _fy(i: int, y: float) -> float: return clampf((y - _ys[i]) / maxf(_ys[i + 1] - _ys[i], 1e-7), 0.0, 1.0)
## her radius at a height
static func _r(y: float) -> float:
	var i := _seg(_ys, y); return lerpf(_rs[i], _rs[i + 1], _fy(i, y))
## her outline's outward normal there (radius, height)
static func _n2(y: float) -> Vector2:
	var i := _seg(_ys, y); return _ns[i].lerp(_ns[i + 1], _fy(i, y)).normalized()
## how far along her outline a height is, and back
static func _arc(y: float) -> float:
	var i := _seg(_ys, y); return lerpf(_ls[i], _ls[i + 1], _fy(i, y))
static func _y_at(l: float) -> float:
	var i := _seg(_ls, l); var f := clampf((l - _ls[i]) / maxf(_ls[i + 1] - _ls[i], 1e-7), 0.0, 1.0)
	return lerpf(_ys[i], _ys[i + 1], f)
## a point of her (round her at angle a; a = F is her front), `lift` off her lacquer
static func _on(a: float, y: float, lift := 0.0) -> Vector3:
	var r := _r(y); var n := _n2(y)
	return Vector3(cos(a) * (r + n.x * lift), y + n.y * lift, sin(a) * (r + n.x * lift))
static func _normal(a: float, y: float) -> Vector3:
	var n := _n2(y); return Vector3(cos(a) * n.x, n.y, sin(a) * n.x).normalized()
## a frame on her (its +z out of her, +y up, +x to your right as you face her front): pop it after
static func _skin_at(k: ArtKit, a: float, y: float, lift := 0.0) -> void:
	k.toward(_on(a, y, lift), -_normal(a, y), Vector3.UP)
## ...u across and v up from (a, y) along her, turned rot: _end it after
static func _spot(k: ArtKit, a: float, y: float, u: float, v: float, lift := 0.0, rot := 0.0) -> void:
	_skin_at(k, a - u / maxf(_r(y + v), 0.03), y + v, lift); k.push(Transform3D(Basis(Vector3.BACK, rot), Vector3.ZERO))
static func _end(k: ArtKit) -> void: k.pop(); k.pop()
## (a, y) of the place u across and v up from (a, y)
static func _uv(a: float, y: float, u: float, v: float) -> Vector2: return Vector2(a - u / maxf(_r(y + v), 0.03), y + v)
## her scarf's hem: lowest at her back (a point), up round her sides, highest under her chin
static func _edge(a: float) -> float:
	var d := absf(wrapf(a + PI * 0.5, -PI, PI)); var c := cos(a - PI * 0.5)
	if d >= 0.9: return 0.62 + 0.045 * maxf(c, 0.0) * maxf(c, 0.0)
	return 0.53 + 0.09 * d / 0.9
## how high her middle stands over the floor (in her heights) leaning phi off upright: her lowest point's depth under it
static func _cy(phi: float) -> float:
	if absf(phi) < 0.0001: return 0.5
	var s := absf(sin(phi)); var c := cos(phi); var best := 0.0
	for i in 41:
		var y := float(i) / 40.0; best = maxf(best, _r(y) * s + (0.5 - y) * c)
	return best

static func _dark(c, f: float) -> Color:
	var q: Color = c if c is Color else Color(str(c))
	return Color(q.r * f, q.g * f, q.b * f)

# ---------------- painting on her ----------------
## a band right round her from lo(a) up to hi(a), its rows even along her outline
static func _band(k: ArtKit, lo: Callable, hi: Callable, rows: int, n: int, lift := 0.0) -> void:
	var m := k.sides(n); var R := maxi(2, int(round(rows * k.detail)))
	var l0 := PackedFloat32Array(); var l1 := PackedFloat32Array()
	for j in m:
		var a := TAU * float(j) / m; l0.push_back(_arc(float(lo.call(a)))); l1.push_back(_arc(float(hi.call(a))))
	var rings: Array = []; var N: Array = []
	for i in R + 1:
		var ring := PackedVector3Array(); var nr := PackedVector3Array()
		for j in m:
			var a := TAU * float(j) / m; var y := _y_at(lerpf(l0[j], l1[j], float(i) / R))
			ring.push_back(_on(a, y, lift)); nr.push_back(_normal(a, y))
		rings.push_back(ring); N.push_back(nr)
	k.grid(rings, true, true, N)
## an oval painted on her round (a, yc): w across and h up along her, `lift` off her, only between y_lo and y_hi
static func _oval(k: ArtKit, a: float, yc: float, w: float, h: float, lift: float, n := 16, rows := 12, y_lo := 0.0, y_hi := 1.0) -> void:
	var t0 := acos(clampf((yc - y_lo) / h, -1.0, 1.0)); var t1 := acos(clampf((yc - y_hi) / h, -1.0, 1.0))
	if t1 - t0 < 0.001: return
	var m := k.sides(n); var R := maxi(3, int(round(rows * k.detail)))
	var rings: Array = []; var N: Array = []
	for i in R + 1:
		var th := lerpf(t0, t1, float(i) / R); var y := yc - h * cos(th); var hw := w * sin(th); var rr := maxf(_r(y), 0.03)
		var ring := PackedVector3Array(); var nr := PackedVector3Array()
		for j in m + 1:
			var aa := a - lerpf(-hw, hw, float(j) / m) / rr
			ring.push_back(_on(aa, y, lift)); nr.push_back(_normal(aa, y))
		rings.push_back(ring); N.push_back(nr)
	k.grid(rings, false, true, N)
static func _onu(a: float, q: Vector2, lift: float) -> Vector3: return _on(a - q.x / maxf(_r(q.y), 0.03), q.y, lift)
## a line round such an oval (its border), r thick, cut where it leaves y_lo..y_hi
static func _trace(k: ArtKit, a: float, yc: float, w: float, h: float, lift: float, r: float, y_lo := 0.0, y_hi := 1.0, seg := 64) -> void:
	var runs: Array = []; var cur := PackedVector3Array(); var M := k.sides(seg)
	var prev := Vector2.ZERO; var prev_in := false; var first_in := false
	for i in M + 1:
		var th := TAU * float(i) / M; var q := Vector2(w * sin(th), yc - h * cos(th))
		var inside := q.y >= y_lo and q.y <= y_hi
		if i == 0: first_in = inside
		elif inside != prev_in:
			var yb := y_lo if (q.y < y_lo or prev.y < y_lo) else y_hi
			var f := (yb - prev.y) / (q.y - prev.y) if absf(q.y - prev.y) > 1e-7 else 0.0
			cur.push_back(_onu(a, prev.lerp(q, clampf(f, 0.0, 1.0)), lift))
			if not inside: runs.push_back(cur); cur = PackedVector3Array()
		if inside: cur.push_back(_onu(a, q, lift))
		prev = q; prev_in = inside
	if cur.size() > 1:
		if first_in and not runs.is_empty():   # (the last run goes on into the first: one line)
			var joined := cur.duplicate(); var r0: PackedVector3Array = runs[0]
			for j in range(1, r0.size()): joined.push_back(r0[j])
			runs[0] = joined
		else: runs.push_back(cur)
	for p: PackedVector3Array in runs:
		if p.size() > 1: k.tube(p, r, 5)
## a line on her through these (a, y), r thick (or Vector2(r0, r1): tapering)
static func _curve(k: ArtKit, key: Array, r, lift := 0.0, seg := 6, n := 5) -> void:
	var P: Array = []
	for q: Vector2 in key: P.push_back(Vector3(q.x, q.y, 0.0))
	var sp := ArtKit.spline(P, seg); var path := PackedVector3Array(); var rr: Array = []
	for i in sp.size():
		var v: Vector3 = sp[i]; path.push_back(_on(v.x, v.y, lift))
		if r is Vector2: rr.push_back(lerpf((r as Vector2).x, (r as Vector2).y, float(i) / maxf(1.0, sp.size() - 1)))
	if r is Vector2: k.tube(path, rr, n)
	else: k.tube(path, float(r), n)
## a flat strap lying on her through these (a, y): w0 to w1 across, th thick (a ribbon's tail, a bow's)
static func _strap(k: ArtKit, key: Array, w0: float, w1: float, th: float, lift: float, seg := 5) -> void:
	var P: Array = []
	for q: Vector2 in key: P.push_back(Vector3(q.x, q.y, 0.0))
	var sp := ArtKit.spline(P, seg); var path := PackedVector3Array(); var sc: Array = []
	for i in sp.size():
		var v: Vector3 = sp[i]; path.push_back(_on(v.x, v.y, lift))
		sc.push_back(Vector2(lerpf(w0, w1, float(i) / maxf(1.0, sp.size() - 1)), th))
	var v0: Vector3 = sp[0]
	k.sweep(path, ArtKit.circle(k.sides(10)), sc, _normal(v0.x, v0.y), true, true)
## a dot painted on her
static func _dot(k: ArtKit, a: float, y: float, r: float, lift := 0.0, n := 8) -> void:
	_skin_at(k, a, y, lift); k.ball(Vector3.ZERO, Vector3(r, r, r * 0.35), n, maxi(3, n >> 1)); k.pop()
## a line on her drawn in (u, v) about (a, y): its points
static func _line_uv(k: ArtKit, a: float, y: float, pts: Array, r, lift: float, seg := 4, n := 4) -> void:
	var key: Array = []
	for q: Vector2 in pts: key.push_back(_uv(a, y, q.x, q.y))
	_curve(k, key, r, lift, seg, n)

# ---------------- what is painted on her (each in a frame on her: x across, y up, z out) ----------------
## a leaf from here up along +y
static func _leaf(k: ArtKit, len: float, wid: float, col: String = LEAF) -> void:
	var poly := PackedVector2Array(); var n := 9
	for i in n + 1: var t := float(i) / n; poly.push_back(Vector2(wid * 0.5 * pow(sin(PI * t), 0.75), t * len))
	for i in range(n - 1, 0, -1): var t := float(i) / n; poly.push_back(Vector2(-wid * 0.5 * pow(sin(PI * t), 0.75), t * len))
	k.paint(col, 0.0, 0.35).extrude(poly, 0.0024)
	k.paint(_dark(col, 0.72), 0.0, 0.4).tube(PackedVector3Array([Vector3(0.0, len * 0.06, 0.0013), Vector3(0.0, len * 0.5, 0.0015), Vector3(0.0, len * 0.88, 0.0013)]), 0.0008, 4)
## a flower of `petals` petals round a middle
static func _flower(k: ArtKit, r: float, col: String, mid: String, petals := 5, rot := 0.0) -> void:
	k.paint(col, 0.0, 0.3)
	for i in petals:
		var ang := rot + TAU * i / petals; var d := Vector3(cos(ang), sin(ang), 0.0)
		k.push(Transform3D(Basis(Vector3.BACK, ang - PI * 0.5), d * r * 0.55)); k.ball(Vector3.ZERO, Vector3(r * 0.36, r * 0.5, r * 0.12), 8, 4); k.pop()
	k.paint(mid, 0.0, 0.4).ball(Vector3(0.0, 0.0, r * 0.1), Vector3(r * 0.28, r * 0.28, r * 0.14), 8, 4)
## a rose: a round of red, its petals' spiral darker
static func _rose(k: ArtKit, r: float, col: String = ROSE) -> void:
	k.paint(col, 0.0, 0.3).ball(Vector3.ZERO, Vector3(r, r * 0.92, r * 0.32), 12, 6)
	var sp := PackedVector3Array()
	for i in 25:
		var t := float(i) / 24.0; var ang := t * TAU * 2.25; var rr := r * (0.12 + 0.72 * t)
		sp.push_back(Vector3(cos(ang) * rr, sin(ang) * rr * 0.92, r * 0.32 * sqrt(maxf(0.0, 1.0 - (rr / r) * (rr / r))) + 0.0012))
	k.paint(_dark(col, 0.55), 0.0, 0.35).tube(sp, r * 0.07, 4)
## a spiral (a curl of hair, the scroll's): from r0 in to r1, turns round
static func _spiral(r0: float, r1: float, turns: float, z: float, sd := 1.0, n := 18) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in n + 1:
		var t := float(i) / n; var ang := sd * t * turns * TAU; var rr := lerpf(r0, r1, t)
		out.push_back(Vector3(cos(ang) * rr, sin(ang) * rr, z))
	return out

## her apron's picture (all of it under her seam: the bottom half carries it)
static func _motif(k: ArtKit, L: Dictionary) -> void:
	match str(L.motif):
		"bouquet":
			k.paint(LEAF_DK, 0.0, 0.45)
			for q: Vector2 in [Vector2(-0.05, 0.05), Vector2(0.05, 0.05), Vector2(0.0, 0.1), Vector2(-0.095, 0.0), Vector2(0.095, 0.0)]:
				_line_uv(k, F, MOT_Y, [q, Vector2(q.x * 0.45, -0.03), Vector2(0.0, -0.08), Vector2(q.x * 0.12, -0.14)], 0.0026, 0.0045, 5, 4)
			for lf: Vector3 in [Vector3(-0.075, 0.07, 0.9), Vector3(0.075, 0.07, -0.9), Vector3(-0.12, -0.035, 2.0), Vector3(0.12, -0.035, -2.0), Vector3(-0.028, 0.0, 0.5), Vector3(0.028, 0.0, -0.5), Vector3(-0.06, -0.06, 2.6), Vector3(0.06, -0.06, -2.6)]:
				_spot(k, F, MOT_Y, lf.x, lf.y, 0.0058, lf.z); _leaf(k, 0.05, 0.022); _end(k)
			for q: Vector2 in [Vector2(-0.095, 0.0), Vector2(0.095, 0.0)]:
				_spot(k, F, MOT_Y, q.x, q.y, 0.0075, q.x * 9.0); _flower(k, 0.026, "3d6fb4", "f2c230"); _end(k)
			for q: Vector2 in [Vector2(-0.05, 0.05), Vector2(0.05, 0.05), Vector2(0.0, 0.1)]:
				_spot(k, F, MOT_Y, q.x, q.y, 0.0085, q.x * 20.0); _rose(k, 0.032); _end(k)
			# the gold bow where the stems are tied
			_spot(k, F, MOT_Y, 0.0, -0.08, 0.0065, 0.0)
			k.paint(GOLD, 0.6, 0.3)
			for sd: float in [1.0, -1.0]:
				k.push(Transform3D(Basis(Vector3.BACK, sd * 0.3) * Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(1.35, 1.0, 0.75)), Vector3(sd * 0.017, 0.003, 0.0)))
				k.torus(0.012, 0.0032, 12, 5); k.pop()
				k.tube(PackedVector3Array([Vector3(sd * 0.003, -0.002, 0.001), Vector3(sd * 0.01, -0.014, 0.0015), Vector3(sd * 0.014, -0.028, 0.001)]), [0.0028, 0.0024, 0.0018], 5)
			k.ball(Vector3(0.0, 0.0, 0.002), Vector3(0.0065, 0.0065, 0.004), 8, 4)
			_end(k)
		"sunflower":
			k.paint(LEAF_DK, 0.0, 0.45); _line_uv(k, F, MOT_Y, [Vector2(0.0, 0.03), Vector2(0.006, -0.05), Vector2(-0.004, -0.15)], 0.0038, 0.0045, 6, 5)
			for lf: Vector3 in [Vector3(0.004, -0.06, -1.1), Vector3(-0.002, -0.1, 1.2), Vector3(0.003, -0.13, -0.7)]:
				_spot(k, F, MOT_Y, lf.x, lf.y, 0.0058, lf.z); _leaf(k, 0.062, 0.03); _end(k)
			_spot(k, F, MOT_Y, 0.0, 0.04, 0.007, 0.0)
			for ring in 2:
				var n := 14; var len := 0.034 if ring == 0 else 0.028
				k.paint("f0c419" if ring == 0 else "e8a412", 0.0, 0.32)
				for i in n:
					var ang := TAU * (float(i) + 0.5 * ring) / n; var d := Vector3(cos(ang), sin(ang), 0.0)
					k.push(Transform3D(Basis(Vector3.BACK, ang - PI * 0.5), d * (0.028 + len * 0.5) + Vector3(0.0, 0.0, 0.002 - 0.0015 * ring)))
					k.ball(Vector3.ZERO, Vector3(0.0085, len * 0.5, 0.0028), 8, 4); k.pop()
			k.paint("6b3a1a", 0.0, 0.6).ball(Vector3(0.0, 0.0, 0.003), Vector3(0.03, 0.03, 0.009), 16, 6)
			k.paint("3a2010", 0.0, 0.5)
			for i in 40:
				var rr := 0.026 * sqrt(float(i) / 40.0); var ang := float(i) * 2.39996
				var z := 0.003 + 0.009 * sqrt(maxf(0.0, 1.0 - (rr / 0.03) * (rr / 0.03)))
				k.ball(Vector3(cos(ang) * rr, sin(ang) * rr, z), Vector3.ONE * 0.0021, 4, 3)
			_end(k)
		"berries":
			k.paint(LEAF_DK, 0.0, 0.45)
			for q: Vector2 in [Vector2(-0.05, 0.01), Vector2(0.05, 0.02), Vector2(0.0, -0.045), Vector2(-0.07, 0.085), Vector2(0.07, 0.095)]:
				_line_uv(k, F, MOT_Y, [q, Vector2(q.x * 0.5, q.y + 0.04), Vector2(0.0, 0.11)], 0.0022, 0.0045, 5, 4)
			for lf: Vector3 in [Vector3(-0.012, 0.11, 0.7), Vector3(0.012, 0.11, -0.7), Vector3(0.0, 0.115, 0.0), Vector3(-0.1, 0.02, 1.9), Vector3(0.1, 0.03, -1.9)]:
				_spot(k, F, MOT_Y, lf.x, lf.y, 0.0058, lf.z); _leaf(k, 0.046, 0.028); _end(k)
			for q: Vector2 in [Vector2(-0.05, 0.01), Vector2(0.05, 0.02), Vector2(0.0, -0.045)]:
				_spot(k, F, MOT_Y, q.x, q.y - 0.026, 0.0085, q.x * 4.0)
				k.paint("d8262e", 0.0, 0.25).ball(Vector3.ZERO, Vector3(0.022, 0.027, 0.011), 12, 6)
				k.paint("f2d040", 0.0, 0.4)
				for i in 9:
					var sx := (float(i % 3) - 1.0) * 0.0095 + (0.004 if (i / 3) % 2 == 1 else 0.0); var sy := (float(i / 3) - 1.0) * 0.011
					var z := 0.011 * sqrt(maxf(0.0, 1.0 - (sx / 0.022) * (sx / 0.022) - (sy / 0.027) * (sy / 0.027))) + 0.0006
					k.ball(Vector3(sx, sy, z), Vector3(0.0014, 0.002, 0.0009), 4, 3)
				k.paint(LEAF, 0.0, 0.4)
				for i in 5:
					var ang := PI * 0.5 + (float(i) - 2.0) * 0.5
					k.push(Transform3D(Basis(Vector3.BACK, ang - PI * 0.5), Vector3(0.0, 0.024, 0.006) + Vector3(cos(ang), sin(ang), 0.0) * 0.005))
					k.ball(Vector3.ZERO, Vector3(0.003, 0.008, 0.002), 6, 3); k.pop()
				_end(k)
			for q: Vector2 in [Vector2(-0.07, 0.085), Vector2(0.07, 0.095)]:
				_spot(k, F, MOT_Y, q.x, q.y, 0.0072, q.x * 5.0); _flower(k, 0.024, "fbf8f1", "f2c230"); _end(k)
		"violets":
			k.paint(LEAF_DK, 0.0, 0.45)
			for q: Vector2 in [Vector2(-0.05, 0.06), Vector2(0.05, 0.07), Vector2(-0.02, -0.02), Vector2(0.06, -0.03)]:
				_line_uv(k, F, MOT_Y, [q, Vector2(q.x * 0.6, q.y - 0.05), Vector2(0.004, -0.13)], 0.0022, 0.0045, 5, 4)
			for lf: Vector3 in [Vector3(-0.08, -0.06, 1.4), Vector3(0.09, -0.07, -1.3), Vector3(-0.04, -0.09, 0.6), Vector3(0.035, -0.095, -0.5), Vector3(-0.1, 0.03, 1.8)]:
				_spot(k, F, MOT_Y, lf.x, lf.y, 0.0058, lf.z); _leaf(k, 0.05, 0.034); _end(k)
			for q: Vector3 in [Vector3(-0.05, 0.06, 0.2), Vector3(0.05, 0.07, -0.3), Vector3(-0.02, -0.02, 0.5), Vector3(0.06, -0.03, 0.1)]:
				_spot(k, F, MOT_Y, q.x, q.y, 0.0075, q.z); _flower(k, 0.025, "8a5cc8", "f2c230"); _end(k)
## her back's gold flower and its scrolls
static func _back(k: ArtKit) -> void:
	var a := -PI * 0.5; var y := 0.25
	_spot(k, a, y, 0.0, 0.0, 0.006, 0.0)
	k.paint(GOLD, 0.6, 0.3)
	for i in 8:
		var ang := TAU * i / 8.0; var d := Vector3(cos(ang), sin(ang), 0.0)
		k.push(Transform3D(Basis(Vector3.BACK, ang - PI * 0.5), d * 0.026)); k.ball(Vector3.ZERO, Vector3(0.011, 0.024, 0.004), 8, 4); k.pop()
	k.paint("c0242c", 0.0, 0.3).ball(Vector3(0.0, 0.0, 0.003), Vector3(0.012, 0.012, 0.005), 10, 4)
	_end(k)
	k.paint(GOLD, 0.6, 0.3)
	for sd: float in [1.0, -1.0]:
		for j in 2:
			var c := ArtKit.scroll(Vector2(sd * 0.05, -0.01 + 0.06 * j), (0.35 + 0.5 * j) if sd > 0.0 else (PI - 0.35 - 0.5 * j), 0.05, 0.016, 1.2, (sd > 0.0) == (j == 0), 18)
			var key: Array = []
			for q: Vector2 in c: key.push_back(_uv(a, y, q.x, q.y))
			_curve(k, key, 0.0035, 0.004, 1, 4)
## the vines up her sides
static func _vines(k: ArtKit) -> void:
	for a: float in [0.0, PI]:
		var key: Array = []
		for i in 9:
			var y := lerpf(0.08, 0.37, float(i) / 8.0); key.push_back(_uv(a, y, 0.012 * sin(float(i) * 1.7), 0.0))
		k.paint(LEAF_DK, 0.0, 0.45); _curve(k, key, 0.0026, 0.004, 4, 4)
		for i in 7:
			var y := lerpf(0.11, 0.35, float(i) / 6.0); var sd := 1.0 if i % 2 == 0 else -1.0
			_spot(k, a, y, 0.012 * sin(float(i) * 1.3) + sd * 0.004, 0.0, 0.0055, -sd * 1.1); _leaf(k, 0.034, 0.016); _end(k)
		k.paint(ROSE, 0.0, 0.25)
		for i in 4:
			var y := lerpf(0.14, 0.33, float(i) / 3.0); _dot(k, a - (0.02 if i % 2 == 0 else -0.02) / _r(y), y, 0.007, 0.006, 8)

## an eye painted on her face: a white almond (its outer corner up), the iris, the pupil, a glint, the lid's line and lashes
static func _eye(k: ArtKit, a: float, y: float, sd: float, iris: String, big := 1.0) -> void:
	_skin_at(k, a, y, 0.004)
	var W := 0.026 * big; var H := 0.015 * big; var poly := PackedVector2Array()
	for i in 22:
		var th := TAU * float(i) / 22.0; var c := cos(th)
		poly.push_back(Vector2(W * c, H * sin(th) * (1.0 - 0.3 * c * c) + sd * c * H * 0.16))
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.0012))); k.paint(EYE_W, 0.0, 0.25).extrude(poly, 0.0024); k.pop()
	var ir := 0.0125 * big
	k.paint(iris, 0.0, 0.2).ball(Vector3(0.0, 0.0006, 0.0027), Vector3(ir, ir, ir * 0.12), 14, 5)
	k.paint(INK, 0.0, 0.15).ball(Vector3(0.0, 0.0006, 0.0034), Vector3(ir * 0.52, ir * 0.52, ir * 0.08), 10, 4)
	k.paint("ffffff", 0.0, 0.1).ball(Vector3(ir * 0.3, ir * 0.38, 0.0039), Vector3(ir * 0.22, ir * 0.22, ir * 0.06), 8, 4)
	var lid := PackedVector3Array()
	for i in 13:
		var th := PI * float(i) / 12.0; var c := cos(th)
		lid.push_back(Vector3(W * 1.04 * c, H * 1.06 * sin(th) * (1.0 - 0.3 * c * c) + sd * c * H * 0.16, 0.0033))
	k.paint(INK, 0.0, 0.3).tube(lid, 0.0016 * big, 4)
	for j in 3:
		var th := (0.16 + 0.15 * j) if sd > 0.0 else (PI - 0.16 - 0.15 * j); var c := cos(th)
		var b := Vector3(W * 1.04 * c, H * 1.06 * sin(th) * (1.0 - 0.3 * c * c) + sd * c * H * 0.16, 0.0033)
		var d := Vector3(sd * (0.8 - 0.15 * j), 0.6 + 0.15 * j, 0.0).normalized() * 0.008 * big
		k.tube(PackedVector3Array([b, b + d * 0.55 + Vector3(0.0, 0.0, 0.0004), b + d]), [0.0011 * big, 0.0008 * big, 0.0004 * big], 4)
	k.pop()

## her face: skin, its border, her hair under her scarf, brows, eyes, nose, lips, cheeks (a grandmother's lines on the first)
static func _face(k: ArtKit, s: int, L: Dictionary) -> void:
	var edge := str(L.edge); var hair := str(L.hair)
	k.paint(SKIN, 0.0, 0.38, ArtKit.SKIN); _oval(k, F, FACE_Y, FACE_W, FACE_H, 0.004, 20, 16)
	k.paint(edge, 0.0, 0.3); _trace(k, F, FACE_Y, FACE_W * 1.04, FACE_H * 1.04, 0.005, 0.006, 0.0, 0.868)
	k.paint(hair, 0.0, 0.7, ArtKit.CLOTH); _oval(k, F, 0.885, 0.1, 0.034, 0.0062, 16, 8)
	var hd := _dark(hair, 0.72)
	k.paint(hd, 0.0, 0.7); _line_uv(k, F, 0.885, [Vector2(0.0, 0.033), Vector2(0.0, 0.016), Vector2(0.0, -0.012)], 0.0016, 0.0074, 3, 4)
	for sd: float in [1.0, -1.0]:
		for j in 3:
			_line_uv(k, F, 0.885, [Vector2(sd * 0.004, 0.03 - 0.006 * j), Vector2(sd * (0.035 + 0.012 * j), 0.018 - 0.008 * j), Vector2(sd * (0.07 + 0.012 * j), -0.012 - 0.004 * j)], 0.0012, 0.0073, 4, 4)
		_spot(k, F, 0.885, sd * 0.093, -0.036, 0.0066, 0.0)
		k.paint(hair, 0.0, 0.6).tube(_spiral(0.012, 0.003, 1.4, 0.0, -sd, 16), [0.0038, 0.003, 0.0022], 5); _end(k)
		k.paint(hd, 0.0, 0.5); _line_uv(k, F, FACE_Y, [Vector2(sd * 0.02, 0.036), Vector2(sd * 0.04, 0.043), Vector2(sd * 0.062, 0.037)], Vector2(0.0019, 0.0011), 0.0046, 4, 4)
		_eye(k, F - sd * 0.195, FACE_Y, sd, str(L.iris))
		_spot(k, F, FACE_Y, sd * 0.085, -0.03, 0.0044, 0.0); KeepsakeArt.cheek(k, Vector3.ZERO, 0.022, BLUSH); _end(k)
		if s == 0:   # her years: the lines beside her mouth and at her eyes
			k.paint(WRINKLE, 0.0, 0.5)
			_line_uv(k, F, FACE_Y, [Vector2(sd * 0.017, -0.022), Vector2(sd * 0.028, -0.04), Vector2(sd * 0.03, -0.06)], 0.0011, 0.0046, 4, 4)
			for j in 3: _line_uv(k, F, FACE_Y, [Vector2(sd * 0.064, 0.004 * (j - 1)), Vector2(sd * 0.079, 0.011 * (j - 1))], 0.0009, 0.0046, 2, 4)
	_spot(k, F, FACE_Y, 0.0, -0.027, 0.0042, 0.0); k.paint(SKIN_DK, 0.0, 0.4, ArtKit.SKIN).ball(Vector3.ZERO, Vector3(0.0075, 0.0095, 0.0045), 10, 5); _end(k)
	_spot(k, F, FACE_Y, 0.0, -0.05, 0.0042, 0.0); k.paint(LIPS, 0.0, 0.25)
	for sd: float in [1.0, -1.0]: k.ball(Vector3(sd * 0.0065, 0.0025, 0.0), Vector3(0.0085, 0.0048, 0.0028), 8, 4)
	k.ball(Vector3(0.0, -0.0035, 0.0), Vector3(0.011, 0.0058, 0.003), 8, 4)
	_end(k)

## her scarf's pattern: roses, dots or little flowers scattered over it (the same each time: seeded), clear of her face
static func _scarf_pattern(k: ArtKit, s: int, L: Dictionary) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 7190 + s
	var pat := str(L.pat); var N := 11; var gap := 0.085
	if pat == "dots": N = 34; gap = 0.05
	elif pat == "flowers": N = 14; gap = 0.075
	var placed: Array = []; var tries := 0
	while placed.size() < N and tries < 5000:
		tries += 1
		var a := rng.randf() * TAU; var y := rng.randf_range(0.6, 0.95)
		if y < _edge(a) + 0.035: continue
		if rng.randf() > _r(y) / 0.22: continue
		var fu := wrapf(a - F, -PI, PI) * _r(y) / (FACE_W + 0.035); var fv := (y - FACE_Y) / (FACE_H + 0.04)
		if fu * fu + fv * fv < 1.0: continue
		var p := _on(a, y); var ok := true
		for q: Vector3 in placed:
			if q.distance_to(p) < gap: ok = false; break
		if not ok: continue
		placed.push_back(p)
		var rot := rng.randf() * TAU
		match pat:
			"roses":
				_spot(k, a, y, 0.0, 0.0, 0.0065, rot); _rose(k, 0.024)
				for sd: float in [1.0, -1.0]:
					k.push(Transform3D(Basis(Vector3.BACK, sd * 1.9), Vector3(sd * 0.02, -0.012, -0.0025))); _leaf(k, 0.026, 0.013); k.pop()
				_end(k)
			"dots": k.paint("fbf8f1", 0.0, 0.3); _dot(k, a, y, 0.009, 0.0025, 10)
			"flowers": _spot(k, a, y, 0.0, 0.0, 0.0052, rot); _flower(k, 0.02, "fbf8f1", "f2c230"); _end(k)

# ---------------- her halves ----------------
## her bottom half: lacquer up to the seam, the wooden foot, the hollow inside and the lip, gold hems, the apron's picture,
## the gold flower on her back, the vines up her sides
static func _bottom(k: ArtKit, s: int) -> void:
	_dense()
	var L: Dictionary = LOOKS[s]; var body := Color(str(L.body))
	var rs := _r(SEAM); var r_li := rs - WALL; var r_lo := rs - WALL * 0.5
	k.paint(body, 0.0, 0.16); _band(k, func(_a: float) -> float: return 0.0, func(_a: float) -> float: return SEAM, 26, 64)
	k.paint(INSIDE, 0.0, 0.85, ArtKit.WOOD).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(_r(0.0), 0.0)]), 64)
	var wall := PackedVector2Array([Vector2(r_li, SEAM + LIP), Vector2(r_li, SEAM)])
	for i in range(1, 11): var y := lerpf(SEAM, FOOT, float(i) / 10.0); wall.push_back(Vector2(_r(y) - WALL, y))
	k.lathe(wall, 64)
	k.lathe(PackedVector2Array([Vector2(_r(FOOT) - WALL, FOOT), Vector2(0.0, FOOT)]), 64)
	k.paint(CUT, 0.0, 0.8, ArtKit.WOOD)
	k.lathe(PackedVector2Array([Vector2(rs, SEAM), Vector2(r_lo, SEAM)]), 64)
	k.lathe(PackedVector2Array([Vector2(r_lo, SEAM), Vector2(r_lo, SEAM + LIP)]), 64)
	k.lathe(PackedVector2Array([Vector2(r_lo, SEAM + LIP), Vector2(r_li, SEAM + LIP)]), 64)
	k.paint(GOLD, 0.6, 0.3)
	k.at(Vector3(0.0, 0.04, 0.0)); k.torus(_r(0.04) + 0.002, 0.006, 64, 6); k.pop()
	for i in 24: _dot(k, TAU * i / 24.0 + 0.13, 0.064, 0.0068, 0.002, 6)
	k.at(Vector3(0.0, SEAM - 0.012, 0.0)); k.torus(_r(SEAM - 0.012) + 0.0015, 0.0045, 64, 6); k.pop()
	k.paint(APRON, 0.0, 0.3); _oval(k, F, AP_Y, AP_W, AP_H, 0.003, 20, 16, 0.0, SEAM)
	var trim := str(L.trim); k.paint(trim, 0.5 if trim == "e0b040" else 0.0, 0.32)
	_trace(k, F, AP_Y, AP_W, AP_H, 0.0042, 0.0045, 0.0, SEAM - 0.003)
	_motif(k, L); _back(k); _vines(k)
## her top half (where it is on her: its node sets it back by SEAM): lacquer, the scarf over her head and its hem, the inside,
## the gold seam, the apron's top and her painted arms, her face, the knot under her chin, the scarf's pattern
static func _top(k: ArtKit, s: int) -> void:
	_dense()
	var L: Dictionary = LOOKS[s]; var body := Color(str(L.body)); var scarf := str(L.scarf); var edge := str(L.edge)
	var rs := _r(SEAM); var r_lo := rs - WALL * 0.5; var r_li2 := _r(SEAM + LIP) - WALL
	k.paint(body, 0.0, 0.16); _band(k, func(_a: float) -> float: return SEAM, func(a: float) -> float: return _edge(a), 12, 64)
	k.paint(scarf, 0.0, 0.22); _band(k, func(a: float) -> float: return _edge(a), func(_a: float) -> float: return 1.0, 30, 64)
	k.paint(CUT, 0.0, 0.8, ArtKit.WOOD)
	k.lathe(PackedVector2Array([Vector2(r_lo, SEAM), Vector2(rs, SEAM)]), 64)
	k.lathe(PackedVector2Array([Vector2(r_lo, SEAM + LIP), Vector2(r_lo, SEAM)]), 64)
	k.lathe(PackedVector2Array([Vector2(r_li2, SEAM + LIP), Vector2(r_lo, SEAM + LIP)]), 64)
	var wall := PackedVector2Array([Vector2(0.0, 0.968)])
	for i in 15: var y := lerpf(0.95, SEAM + LIP, float(i) / 14.0); wall.push_back(Vector2(_r(y) - WALL, y))
	k.paint(INSIDE, 0.0, 0.85, ArtKit.WOOD).lathe(wall, 64)
	k.paint(GOLD, 0.6, 0.3); k.at(Vector3(0.0, SEAM + 0.012, 0.0)); k.torus(_r(SEAM + 0.012) + 0.0015, 0.0045, 64, 6); k.pop()
	k.paint(APRON, 0.0, 0.3); _oval(k, F, AP_Y, AP_W, AP_H, 0.003, 20, 16, SEAM, 1.0)
	var trim := str(L.trim); k.paint(trim, 0.5 if trim == "e0b040" else 0.0, 0.32)
	_trace(k, F, AP_Y, AP_W, AP_H, 0.0042, 0.0045, SEAM + 0.003, 1.0)
	for sd: float in [1.0, -1.0]:   # her painted arms (gold lines) and her hands at her apron's corners
		k.paint(GOLD, 0.6, 0.3); _curve(k, [Vector2(F + sd * 1.05, 0.645), Vector2(F + sd * 0.95, 0.58), Vector2(F + sd * 0.72, 0.53), Vector2(F + sd * 0.52, 0.515)], 0.007, 0.0035, 6, 6)
		_curve(k, [Vector2(F + sd * 1.12, 0.6), Vector2(F + sd * 0.98, 0.535), Vector2(F + sd * 0.74, 0.49), Vector2(F + sd * 0.54, 0.488)], 0.0045, 0.0035, 6, 5)
		_spot(k, F + sd * 0.47, 0.507, 0.0, 0.0, 0.0055, 0.0); k.paint(SKIN, 0.0, 0.4, ArtKit.SKIN).ball(Vector3.ZERO, Vector3(0.019, 0.017, 0.0065), 10, 5); _end(k)
	var hem := PackedVector3Array(); var M := k.sides(96)
	for i in M + 1: var a := TAU * float(i) / M; hem.push_back(_on(a, _edge(a) + 0.003, 0.003))
	k.paint(edge, 0.0, 0.3).tube(hem, 0.0055, 5)
	_scarf_pattern(k, s, L)
	_face(k, s, L)
	# the knot under her chin and its two tails
	k.paint(scarf, 0.0, 0.22)
	for sd: float in [1.0, -1.0]:
		var ka := F + sd * 0.02
		_strap(k, [Vector2(ka, 0.672), Vector2(F + sd * 0.12, 0.64), Vector2(F + sd * 0.22, 0.605)], 0.012, 0.016, 0.0035, 0.008)
	_spot(k, F, 0.675, 0.0, 0.0, 0.009, 0.0); k.ball(Vector3.ZERO, Vector3(0.021, 0.016, 0.011), 12, 6); _end(k)
	k.paint(edge, 0.0, 0.3)
	for sd: float in [1.0, -1.0]: _curve(k, [Vector2(F + sd * 0.16, 0.627), Vector2(F + sd * 0.24, 0.6)], 0.003, 0.0105, 3, 4)

## the first doll's eyelids, shut as she sleeps (her lid joint squashes them up into a line as they open)
static func _lids(k: ArtKit) -> void:
	_dense()
	for sd: float in [1.0, -1.0]:
		var a := F - sd * 0.195
		k.paint(SKIN, 0.0, 0.38, ArtKit.SKIN); _oval(k, a, EYE_Y + 0.002, 0.036, 0.024, 0.0105, 14, 8)
		var c: Array = []
		for i in 9: var t := -1.0 + 2.0 * float(i) / 8.0; c.push_back(_uv(a, EYE_Y, t * 0.03, -0.006 * (1.0 - t * t) + 0.002))
		k.paint(INK, 0.0, 0.3); _curve(k, c, 0.0017, 0.0118, 2, 4)
		for j in 3:
			var t := sd * (0.35 + 0.25 * j); var q := Vector2(t * 0.03, -0.006 * (1.0 - t * t) + 0.002)
			_line_uv(k, a, EYE_Y, [q, q + Vector2(sd * 0.004, -0.008)], Vector2(0.0011, 0.0004), 0.0118, 2, 4)

## the cat in the fourth doll's arms (in metres on the 4 m doll): her purple sleeves round it, a ginger tabby, green eyes
## (sleeves false: the cat alone, leaping out of her arms when the fourth doll parts)
static func _cat_mesh(k: ArtKit, sleeves := true) -> void:
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * 0.25), Vector3.ZERO))
	var sleeve := str((LOOKS[3] as Dictionary).body)
	if sleeves:
		for sd: float in [1.0, -1.0]:
			var path := ArtKit.bezier(Vector3(sd * 0.98, 2.42, 0.55), Vector3(sd * 1.15, 2.0, 0.9), Vector3(sd * 0.85, 1.8, 1.35), Vector3(sd * 0.55, 1.93, 1.45), 14)
			var radii: Array = []
			for i in path.size(): radii.push_back(lerpf(0.17, 0.13, float(i) / (path.size() - 1)))
			k.paint(sleeve, 0.0, 0.16).tube(path, radii, 14)
			var end_t := (path[path.size() - 1] - path[path.size() - 3]).normalized()
			k.toward(path[path.size() - 2], end_t); k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			k.paint(GOLD, 0.6, 0.3).torus(0.14, 0.032, 16, 6); k.pop(); k.pop()
			k.paint(SKIN, 0.0, 0.4, ArtKit.SKIN).ball(Vector3(sd * 0.47, 1.95, 1.52), Vector3(0.12, 0.1, 0.13), 10, 6)
	k.paint(CAT, 0.0, 0.75, ArtKit.CLOTH).ball(Vector3(-0.05, 2.02, 1.5), Vector3(0.46, 0.27, 0.3), 18, 10)
	k.paint(CAT_W, 0.0, 0.8, ArtKit.CLOTH).ball(Vector3(0.22, 1.98, 1.7), Vector3(0.16, 0.18, 0.1), 10, 6)
	k.paint(CAT, 0.0, 0.75, ArtKit.CLOTH).ball(Vector3(0.44, 2.3, 1.62), Vector3(0.21, 0.19, 0.19), 16, 10)
	for sd: float in [1.0, -1.0]: k.ball(Vector3(0.44 + sd * 0.15, 2.23, 1.66), Vector3(0.09, 0.07, 0.08), 8, 5)
	k.paint(CAT_W, 0.0, 0.8, ArtKit.CLOTH).ball(Vector3(0.44, 2.24, 1.77), Vector3(0.095, 0.062, 0.065), 10, 6)
	k.paint("e88aa0", 0.0, 0.4).ball(Vector3(0.44, 2.272, 1.833), Vector3(0.026, 0.018, 0.015), 8, 4)
	k.paint(INK, 0.0, 0.4).tube(PackedVector3Array([Vector3(0.40, 2.215, 1.825), Vector3(0.42, 2.205, 1.832), Vector3(0.44, 2.215, 1.836), Vector3(0.46, 2.205, 1.832), Vector3(0.48, 2.215, 1.825)]), 0.006, 4)
	for sd: float in [1.0, -1.0]:
		var ec := Vector3(0.44 + sd * 0.08, 2.33, 1.775)
		k.paint("7fbf3a", 0.0, 0.15).ball(ec, Vector3(0.045, 0.05, 0.02), 10, 5)
		k.paint(INK, 0.0, 0.1).ball(ec + Vector3(0.0, 0.0, 0.014), Vector3(0.009, 0.036, 0.01), 6, 4)
		k.paint("ffffff", 0.0, 0.1).ball(ec + Vector3(0.012, 0.016, 0.02), Vector3.ONE * 0.008, 5, 3)
		k.at(Vector3(0.44 + sd * 0.13, 2.44, 1.6), Vector3(-0.15, 0.0, -sd * 0.35))
		k.paint(CAT, 0.0, 0.75, ArtKit.CLOTH).gem(0.075, 0.13, 0.0, 4, PI * 0.25)
		k.at(Vector3(0.0, 0.0, 0.03)); k.paint("f2a6b8", 0.0, 0.6).gem(0.045, 0.085, 0.0, 4, PI * 0.25); k.pop(); k.pop()
		k.paint("f4f1e8", 0.0, 0.3)
		for j in 3:
			var b := Vector3(0.44 + sd * 0.07, 2.235 + 0.012 * (j - 1), 1.82)
			k.tube(PackedVector3Array([b, b + Vector3(sd * 0.16, 0.012 * (j - 1) + 0.01, -0.02), b + Vector3(sd * 0.3, 0.035 * (j - 1) - 0.005, -0.06)]), [0.004, 0.003, 0.0015], 4)
	k.paint(CAT_DK, 0.0, 0.75, ArtKit.CLOTH)
	for dx: float in [-0.36, -0.2, -0.04]:
		var f := sqrt(maxf(0.0, 1.0 - ((dx + 0.05) / 0.46) * ((dx + 0.05) / 0.46))); var st := PackedVector3Array()
		for i in 9:
			var ph := lerpf(0.45, 2.5, float(i) / 8.0)
			st.push_back(Vector3(dx, 2.02 + 0.27 * f * sin(ph) * 1.02, 1.5 + 0.3 * f * cos(ph) * 1.02))
		k.tube(st, [0.02, 0.028, 0.03, 0.03, 0.03, 0.03, 0.028, 0.022, 0.015], 5)
	k.tube(PackedVector3Array([Vector3(0.38, 2.405, 1.765), Vector3(0.41, 2.445, 1.77), Vector3(0.44, 2.41, 1.775), Vector3(0.47, 2.445, 1.77), Vector3(0.5, 2.405, 1.765)]), 0.009, 4)
	var tail := ArtKit.bezier(Vector3(-0.48, 1.96, 1.42), Vector3(-0.72, 1.75, 1.55), Vector3(-0.35, 1.68, 1.9), Vector3(-0.08, 1.8, 1.86), 14)
	var tr: Array = []
	for i in tail.size(): tr.push_back(lerpf(0.075, 0.055, float(i) / (tail.size() - 1)))
	k.paint(CAT, 0.0, 0.75, ArtKit.CLOTH).tube(tail, tr, 10)
	k.paint(CAT_DK, 0.0, 0.75, ArtKit.CLOTH).ball(tail[tail.size() - 1], Vector3(0.058, 0.058, 0.058), 8, 5)
	k.paint(CAT_W, 0.0, 0.8, ArtKit.CLOTH)
	for p: Vector3 in [Vector3(0.12, 1.83, 1.76), Vector3(0.32, 1.86, 1.79)]: k.ball(p, Vector3(0.075, 0.05, 0.07), 8, 5)
	k.pop()

## the baby: gold all over, a big face (big eyes, an "o" for a mouth, one curl), a red heart on her front
static func _baby(k: ArtKit) -> void:
	_dense()
	k.paint(BABY, 0.6, 0.28); _band(k, func(_a: float) -> float: return 0.0, func(_a: float) -> float: return 1.0, 40, 48)
	k.paint(INSIDE, 0.0, 0.85, ArtKit.WOOD).lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(_r(0.0), 0.0)]), 48)
	k.paint(SKIN, 0.0, 0.38, ArtKit.SKIN); _oval(k, F, 0.76, 0.135, 0.115, 0.004, 20, 14)
	k.paint("b8862a", 0.7, 0.3); _trace(k, F, 0.76, 0.14, 0.12, 0.005, 0.006)
	for sd: float in [1.0, -1.0]:
		_eye(k, F - sd * 0.19, 0.775, sd, "4a3428", 1.25)
		_spot(k, F, 0.76, sd * 0.088, -0.04, 0.0044, 0.0); KeepsakeArt.cheek(k, Vector3.ZERO, 0.024, BLUSH); _end(k)
	_spot(k, F, 0.705, 0.0, 0.0, 0.0046, 0.0); k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.paint(LIPS, 0.0, 0.25).torus(0.0085, 0.0027, 14, 5); k.pop(); _end(k)
	_spot(k, F, 0.865, 0.0, 0.0, 0.0055, 0.0); k.paint("6b4226", 0.0, 0.6).tube(_spiral(0.016, 0.003, 1.4, 0.0, 1.0, 18), [0.005, 0.004, 0.003], 5); _end(k)
	_spot(k, F, 0.3, 0.0, 0.0, 0.006, 0.0)
	var heart := PackedVector2Array()
	for i in 32:
		var t := TAU * float(i) / 32.0; var st := sin(t)
		heart.push_back(Vector2(16.0 * st * st * st, 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)) * 0.0022)
	k.paint("d8343c", 0.0, 0.25).extrude(heart, 0.004, 0.0012, 2); _end(k)
	k.paint("d8343c", 0.0, 0.3)
	for i in 12: _dot(k, TAU * i / 12.0, 0.055, 0.008, 0.002, 6)
	k.paint(GOLD, 0.6, 0.3); k.at(Vector3(0.0, 0.025, 0.0)); k.torus(_r(0.025) + 0.002, 0.006, 48, 5); k.pop()

# ---------------- made ----------------
static func variants() -> Array: return [{}]
static func far_key(_e: Enemies.Foe) -> String: return ""   # (never one mesh: she is one big toy, near or far)

static func rig(_t: ToyFoes, e: Enemies.Foe, _opts: Dictionary) -> void:
	_dense()
	var k := e.k; var warm := bool(k.get("warm", false))
	var root := KeepsakeArt.joint(e.g, Vector3.ZERO); k.root = root
	var shells: Array = []; var tops: Array = []
	for s in 4:
		var sh := KeepsakeArt.joint(root, Vector3.ZERO); sh.scale = Vector3.ONE * float(SIZE[s]); sh.visible = s == 0
		KeepsakeArt.part(e, sh, "mat_bot%d" % s, func(a: ArtKit) -> void: _bottom(a, s))
		var top := KeepsakeArt.joint(sh, Vector3(0.0, SEAM, 0.0))
		KeepsakeArt.part(e, top, "mat_top%d" % s, func(a: ArtKit) -> void: _top(a, s), Transform3D(Basis.IDENTITY, Vector3(0.0, -SEAM, 0.0)))
		shells.push_back(sh); tops.push_back(top)
	var lid := KeepsakeArt.joint(tops[0], Vector3(0.0, EYE_Y - SEAM, 0.0)); k.lid_n = lid
	KeepsakeArt.part(e, lid, "mat_lid0", func(a: ArtKit) -> void: _lids(a), Transform3D(Basis.IDENTITY, Vector3(0.0, -EYE_Y, 0.0)))
	var cat := KeepsakeArt.joint(shells[3], Vector3.ZERO); k.cat_n = cat
	KeepsakeArt.part(e, cat, "mat_cat", func(a: ArtKit) -> void: _cat_mesh(a, true))
	var baby := KeepsakeArt.joint(root, Vector3.ZERO); baby.scale = Vector3.ONE * float(SIZE[4]); baby.visible = false
	KeepsakeArt.part(e, baby, "mat_baby", func(a: ArtKit) -> void: _baby(a))
	shells.push_back(baby)
	k.shells = shells; k.tops = tops
	e.parts = [{"id": "body", "o": Vector3(0.0, 1.6, 0.0), "o2": Vector3(0.0, 3.2, 0.0), "r": 3.0, "mult": 1.0, "weak": false},
		{"id": "head", "o": Vector3(0.0, 5.6, 0.0), "o2": Vector3(0.0, 7.4, 0.0), "r": 1.8, "mult": 1.0, "weak": false}]
	for i in 3: e.parts.push_back({"id": "fake%d" % i, "o": Vector3.ZERO, "o2": Vector3.UP, "r": 1.3, "mult": 1.0, "weak": false, "off": true})
	k.s = 0; k.st = "sleep"; k.mv = ""; k.hits = 0; k.split_due = false; k.found = false; k.lid = 0.0; k.up = 0.0
	k.sqz = 0.0; k.sqz_v = 0.0; k.sqz_to = 0.0; k.phi = 0.0; k.psi = 0.0; k.spin_a = 0.0; k.spin_w = 0.0; k.wob = 0.0; k.inner_y = 0.0; k.rock = 0.0
	k.roll_ok = 0; k.fl_ok = 0; k.side = 1; k.reach = 0.0; k.woke_by = ""; k.hold_on = false
	_stats(e, 0)
	if not warm: _me = e; e.sealed = true
	_pose(e, 0.0); _parts(e)

## her size's numbers: her height, how wide, where she looks from, her footprint (Enemies._keep_out), how heavy
static func _stats(e: Enemies.Foe, s: int) -> void:
	var H: float = SIZE[s]
	e.H = H; e.R = 0.34 * H; e.eye_h = 0.8 * H; e.muzzle = Vector3(0.0, 0.5 * H, 0.35 * H)
	var f := 0.30 * H; e.foot = {"x0": -f, "x1": f, "z0": -f, "z1": f}; e.foot_r = 1.415 * f
	e.mass = 20.0 if s < 4 else 3.0

## where her shots land: her body and head as two capsules where her doll stands now (leaning, rolling), and the shell game's
## three others
static func _parts(e: Enemies.Foe) -> void:
	var k := e.k; var s := int(k.s); var H: float = SIZE[s]
	var sh: Node3D = (k.shells as Array)[s]; var xf: Transform3D = (k.root as Node3D).transform * sh.transform
	var b: Dictionary = e.parts[0]; var h: Dictionary = e.parts[1]
	b.o = xf * Vector3(0.0, 0.18, 0.0); b.o2 = xf * Vector3(0.0, 0.36, 0.0); b.r = 0.335 * H
	h.o = xf * Vector3(0.0, 0.62, 0.0); h.o2 = xf * Vector3(0.0, 0.82, 0.0); h.r = 0.205 * H
	var off := not e.alive or str(k.get("dead", "")) != ""
	b.off = off; h.off = off
	var reach := e.R + 1.0 + (H * 0.5 if float(k.phi) > 0.1 else 0.0)
	for i in 3:
		var p: Dictionary = e.parts[2 + i]
		var f: Dictionary = _fakes[i] if i < _fakes.size() else {}
		if off or f.is_empty() or bool(f.get("cracked", false)) or not is_instance_valid(f.get("n")): p.off = true; continue
		var at: Vector3 = f.at
		p.o = LivingFoes.local_of(e, at + Vector3(0.0, 1.0, 0.0)); p.o2 = LivingFoes.local_of(e, at + Vector3(0.0, 2.6, 0.0)); p.r = 1.35; p.off = false
		reach = maxf(reach, Vector2(at.x - e.pos.x, at.z - e.pos.z).length() + 2.0)
	k.reach = reach

## her doll as it stands now: squashed and stretched by its spring, leaning over (phi: to roll), turned on its axis (psi,
## spinning), wobbling, waddling; standing on the floor whatever it does; her top lifted `up` m; her lids
static func _pose(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var s := int(k.s); var H: float = SIZE[s]
	var x := float(k.sqz) - float(k.sqz_to); var v := float(k.sqz_v); var left := dt
	while left > 0.0:   # (its spring in small steps: the same at any frame rate)
		var h := minf(left, 1.0 / 120.0); v += (-170.0 * x - 10.0 * v) * h; x += v * h; left -= h
	k.sqz_v = v; k.sqz = clampf(x + float(k.sqz_to), -0.3, 0.3)
	var q := float(k.sqz); var phi := float(k.phi) + float(k.rock); var wob := float(k.wob); var tt := WaltzClock.game_t
	var B := Basis(Vector3.BACK, -phi)
	if wob > 0.0001: B = B * Basis(Vector3(cos(tt * 7.0), 0.0, sin(tt * 7.0)), wob)
	B = B * Basis(Vector3.UP, float(k.psi) + float(k.spin_a))
	B = B * Basis.from_scale(Vector3(H * (1.0 + q * 0.5), H * (1.0 - q), H * (1.0 + q * 0.5)))
	var he := H * (1.0 - q * cos(phi) + 0.5 * q * sin(phi))
	var y := _cy(phi) * he + float(k.inner_y) + 0.3 * H * wob
	var sh: Node3D = (k.shells as Array)[s]
	sh.transform = Transform3D(B, Vector3(0.0, y, 0.0) - B * Vector3(0.0, 0.5, 0.0))
	if s < 4: ((k.tops as Array)[s] as Node3D).position = Vector3(0.0, SEAM + float(k.up) / H, 0.0)
	var ln: Node3D = k.lid_n
	if is_instance_valid(ln):
		var lid := float(k.lid); ln.visible = lid < 0.999 and s == 0
		ln.scale = Vector3(1.0, maxf(0.02, 1.0 - 0.9 * lid), 1.0); ln.position = Vector3(0.0, EYE_Y - SEAM + 0.02 * lid, 0.0)

# ---------------- each frame (LivingFoes.tick) ----------------
## (Enemies.update and LivingFoes.update leave her be: her watch runs her, asleep or awake, held or not)
static func act(_t: ToyFoes, _e: Enemies.Foe, _dt: float, _dist: float, _to: Vector2, _face_yaw: float) -> void: pass
static func pose(_t: ToyFoes, _e: Enemies.Foe, _dt: float) -> void: pass
static func sees(_t: ToyFoes, _e: Enemies.Foe, _dist: float) -> bool: return false

const UP_M := 0.9           # her entrance: her top lifts this far (m) and drops back (clunk)
const SHUF := 1.5           # the shell game: a move every this many beats...
const MOVE := 1.4           # ...each over this many (four a shuffle: two bars)
const DUST_C := Color(0.86, 0.79, 0.68, 0.55)
## her clocks (play times): a coin's hold stops them where they are (each moved on by the time she is held)
const CLOCKS := ["b0", "em_at", "at0", "g0", "m0", "end_at", "rest", "met_at", "rise0"]
static var _cat := {}                    # the cat leaping out of the fourth doll: {n, xf, t, to, yaw}
static var _spool: Array = []            # (the slams' rings not in use)
static var _lod_t := 0.0

## her turn each frame (LivingFoes.tick, after Enemies.update has moved everyone): what she left in the room (her halves, her
## slams' rings, the cracked dolls, the cat), then her: asleep, waking, fighting, parting at her seam, climbing out
static func watch(t: ToyFoes, dt: float) -> void:
	if not _halves.is_empty(): _halves_step(t, dt)
	if not _shocks.is_empty(): _shocks_step(t, dt)
	if not _cracks.is_empty(): _cracks_step(dt)
	if not _cat.is_empty(): _cat_step(dt)
	var e := _me
	if e == null or not is_instance_valid(e.g) or not e.alive or e.k.has("dead"): return
	var k := e.k
	if t.en.crew != null: t.en.crew.turn(e)   # (협동: she goes for a friend; till LivingFoes.tick's here)
	if not e.awake: LivingFoes._skin(e, dt)   # (a hit's flash fades: LivingFoes.update does it only for those awake)
	if e.hold_t > 0.0: _held(e, dt)
	else:
		k.hold_on = false
		match str(k.st):
			"sleep": _sleep(t, e)
			"enter": _enter(t, e)
			"fight": _fight(t, e, dt)
			"split": _face_you(e, 1.5, dt); _split_wait(t, e)
			"emerge": _air(t, e)
	if not _fakes.is_empty(): _fakes_step(t, e, dt)
	_pose(e, dt); _parts(e)
	if e.hold_t <= 0.0:
		if e.g.position != e.pos: e.g.position = e.pos
		if absf(e.g.rotation.y - e.yaw) > 0.00001: e.g.rotation.y = e.yaw
	if int(k.s) < 4: e.vel = Vector3.ZERO   # (no shot shoves a doll this big; the baby is light)
	if not e.g.visible: e.g.visible = true   # (Enemies hides those past sight: she is seen from anywhere in the room)

## held by a coin's burst (Enemies.coin_push: 0.5 s): what she was winding up is called off, a roll or a spin ends there, and
## her clocks wait
static func _held(e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if not bool(k.hold_on):
		k.hold_on = true; LivingFoes.cancel(e); Snd.loop("toy_mat_spin", 0.0)
		var mv := str(k.mv)
		if mv == "wind" or mv == "throw" or mv == "spinup": k.mv = ""
		elif mv == "air" and str(k.then) == "slam": k.then = "drop"
		elif mv == "lean" or mv == "roll": _rise(e)
		elif mv == "spin": _dizzy(e)
	for key: String in CLOCKS:
		if k.has(key): k[key] = float(k[key]) + dt

# ---------------- asleep, and waking ----------------
## asleep in her corner, breathing: she wakes when 50 of the room's toys are broken, when she is hit three times, when you
## come within 12 m of her, or when the clock strikes seven
static func _sleep(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; e.sealed = true
	k.sqz_to = 0.012 * sin(TAU * WaltzClock.game_t / 4.0)   # (one slow breath each four seconds)
	var p := t.player; var why := ""
	if LivingFoes.kills >= roundi(WAKE.kills * (t.en.crew.more if t.en.crew != null else 1.0)): why = "kills"   # (협동: as many more as there are more of us)
	elif int(k.hits) >= int(WAKE.hits): why = "hits"
	elif p != null and not t.en.unseen() and _flat(p.pos, e.pos) < float(WAKE.near) and absf(p.pos.y - e.pos.y) < 8.0: why = "near"
	elif t.world != null and t.world.toy is ToyLiving and float(t.world.toy.play_t) >= ToyLiving.SEVEN_AT: why = "seven"
	if why != "": wake_up(e, why)

## she wakes (why: kills, hits, near, seven): her entrance begins on the next downbeat
static func wake_up(e: Enemies.Foe, why: String) -> void:
	var k := e.k
	if str(k.st) != "sleep": return
	k.woke_by = why; k.st = "enter"; k.retry = _shown; k.clunk = false; k.dusts = 0
	k.b0 = WaltzClock.game_t + WaltzClock.until_beat(0, 0.25 * WaltzClock.BAR)
	LivingFx.sfx_near("toy_lv_crack", e.pos + Vector3(0.0, e.H * 0.9, 0.0), 0.55, 0.1, 0.6)
	var co = LivingFoes.shared(); if co != null: co.woken(e, why)

## her entrance (the music's silence and its first bar are Music's): the first time four bars (the dust sifting off her, her
## eyes opening, her top lifting a little and dropping: clunk), on a retry one
static func _enter(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var u := (WaltzClock.game_t - float(k.b0)) / WaltzClock.BAR
	var lift := 0.0
	if bool(k.retry):
		k.lid = clampf(u / 0.4, 0.0, 1.0)
		if u >= 0.4 and u < 0.65: lift = _ease((u - 0.4) / 0.25)
		elif u >= 0.65 and u < 0.75: lift = 1.0 - pow((u - 0.65) / 0.1, 2.0)
		k.up = UP_M * 0.6 * lift
		if u >= 0.75 and not bool(k.clunk): _clunk(e)
		if u >= 1.0: _go(t, e)
		return
	if u >= 0.0 and u < 2.0 and int(k.dusts) < int(u * 6.0) + 1:   # (bars 1 and 2: dust sifting off her shoulders)
		k.dusts = int(k.dusts) + 1; _dust_fall(e)
	k.lid = clampf(u - 2.0, 0.0, 1.0)
	if u >= 3.0 and u < 3.5: lift = _ease((u - 3.0) / 0.5)
	elif u >= 3.5 and u < 3.667: lift = 1.0 - pow((u - 3.5) / 0.167, 2.0)
	k.up = UP_M * lift
	if u >= 3.667 and not bool(k.clunk): _clunk(e)
	if u >= 4.0: _go(t, e)

## her top down again on her bottom: clunk, the floor shakes, dust
static func _clunk(e: Enemies.Foe) -> void:
	var k := e.k; k.clunk = true; k.up = 0.0; k.sqz_v = float(k.sqz_v) - 1.1
	LivingFx.sfx("toy_mat_clunk", 1.0, e.pos + Vector3(0.0, e.H * SEAM, 0.0))
	LivingFoes.thud(e.pos, 0.35, 26.0)
	_dust_ring(e.pos, e.R + 0.4, 14, 3.0)

## awake: her name (the first time a short look at her, after that a banner), and the fight
static func _go(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; k.st = "fight"; k.lid = 1.0; k.up = 0.0; k.mv = ""
	e.sealed = false; t.en.alarm(e); e.react = 0.0; t._call(e, LivingFoes.CALL_R)
	if t.game != null:
		if not _shown: t.game.boss_card("마트료시카 대모", Color("ff5260"), e.pos, e.H)
		else: t.game.say_banner("마트료시카 대모", "껍데기 다섯 · 진짜는 자장가를 흥얼거립니다", 1.6)
	_shown = true; k.met_at = WaltzClock.game_t + WaltzClock.BAR; k.met = false
	LivingFoes.done(e, 0.5)

# ---------------- fighting ----------------
static func _fight(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if not bool(k.met) and WaltzClock.game_t >= float(k.met_at):
		k.met = true
		if t.en.first_met.is_valid(): t.en.first_met.call(e)
	if bool(k.split_due):   # (her share gone: what she is doing ends, then she parts)
		var mv := str(k.mv)
		if mv == "lean" or mv == "roll": _rise(e)
		elif mv == "spin" or mv == "spinup" or mv == "dizzy": _stop(e)
		elif mv != "air" and mv != "rise" and mv != "stop":
			if t.en.crew == null or t.en.crew.keeps(e): _split(t, e)   # (협동: by the word of the copy that keeps her, CrewLiving)
			return
	match int(k.s):
		0: _shell1(t, e, dt)
		1: _shell2(t, e, dt)
		2: _shell3(t, e, dt)
		3: _shell4(t, e, dt)
		_: _shell5(t, e, dt)

## turned toward you at `rate`, waddling (rocking on her foot's edge in the waltz's time) as she turns
static func _face_you(e: Enemies.Foe, rate: float, dt: float) -> void:
	var p := LivingFoes.tf.player; var y0 := e.yaw
	LivingFoes.turn(e, atan2(p.pos.x - e.pos.x, p.pos.z - e.pos.z), rate, dt)
	var turning := absf(angle_difference(y0, e.yaw)) > 0.05 * dt
	var want := 0.045 * sin(TAU * WaltzClock.now() / WaltzClock.BAR) if turning else 0.0
	e.k.rock = lerpf(float(e.k.rock), want, 1.0 - exp(-dt * 6.0))

# ---- the first: the slam and the roll ----
static func _shell1(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var p := t.player
	match str(k.mv):
		"":
			_face_you(e, 1.2, dt)
			if LivingFoes.resting(e): return
			var d := _flat(e.pos, p.pos)
			if LivingFoes.bar_n() >= int(k.roll_ok) and d >= float(ROLL.near) and d <= _roll_reach(e) and e.los and _roll_clear(e, p.pos): _begin_roll(e, p.pos)
			else: _begin_slam(e, p.pos)
		"wind":
			_face_you(e, 1.6, dt)
			k.sqz_to = 0.08 * _ease(1.0 - LivingFoes.left(e) / maxf(float(k.span), 0.01))
			if LivingFoes.left(e) <= 2.0 * WaltzClock.BEAT: _leap(e, k.q, LivingFoes.left(e), float(SLAM.high), "slam")
		"air": _air(t, e)
		"lean": _lean(e, dt)
		"roll": _roll(t, e, dt)
		"rise": _rise_step(e)

## the slam: she crouches (the gold ring on the floor where she will come down, a dash a beat), hops up to 4 m at you and
## comes down on the downbeat
static func _begin_slam(e: Enemies.Foe, you: Vector3) -> void:
	var k := e.k; var d := Vector3(you.x - e.pos.x, 0.0, you.z - e.pos.z); var l := d.length()
	var dir := d / l if l > 0.01 else Vector3(sin(e.yaw), 0.0, cos(e.yaw))
	var q := e.pos
	for step: float in [minf(float(SLAM.hop), l - e.R - 1.0), 2.0]:
		if step < 0.5: continue
		var c := Vector3(e.pos.x + dir.x * step, e.pos.y, e.pos.z + dir.z * step)
		if _clear_at(c, e.R, e.H): q = c; break
	k.q = q; k.mv = "wind"
	LivingFoes.start(e, "slam", 0, 1.0, "ring", q, float(SLAM.r))
	k.span = LivingFoes.left(e)

## off the floor, to come down at q in `dur` s (an arc h high); then: slam, hop, drop (held in the air: no ring), emerge
static func _leap(e: Enemies.Foe, q: Vector3, dur: float, h: float, then: String) -> void:
	var k := e.k; k.mv = "air"; k.then = then; k.p0 = e.pos
	k.p1 = Vector3(q.x, Phys.ground_at(q.x, maxf(q.y, e.pos.y) + 0.5, q.z, e.R * 0.8), q.z)
	k.at0 = WaltzClock.game_t; k.dur = maxf(dur, 0.2); k.hh = h
	k.sqz_to = -0.05; k.sqz_v = float(k.sqz_v) + 0.6
	if then != "emerge": LivingFx.sfx_near("toy_mat_clunk", e.pos, 0.35, 0.1, 1.4)
	var co = LivingFoes.shared(); if co != null: co.leapt(e, q, dur, h, then)

static func _air(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var f := clampf((WaltzClock.game_t - float(k.at0)) / float(k.dur), 0.0, 1.0)
	var p0: Vector3 = k.p0; var p1: Vector3 = k.p1
	if str(k.then) == "emerge":   # (climbing out of the bigger doll: up out of her, over her rim, down: never through it)
		var top := float(k.hh); var g := _ease(clampf((f - 0.3) / 0.42, 0.0, 1.0)); var y := 0.0
		if f < 0.35: y = lerpf(p0.y, top, 1.0 - pow(1.0 - f / 0.35, 2.0))
		elif f < 0.75: y = top + 0.3 * sin(PI * (f - 0.35) / 0.4)
		else: y = lerpf(top, p1.y, pow((f - 0.75) / 0.25, 2.0))
		e.pos = Vector3(lerpf(p0.x, p1.x, g), y, lerpf(p0.z, p1.z, g))
	else: e.pos = p0.lerp(p1, f) + Vector3(0.0, 4.0 * float(k.hh) * f * (1.0 - f), 0.0)
	if f >= 1.0: _land(t, e)

static func _land(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k; var then := str(k.then); k.mv = ""; k.sqz_to = 0.0
	k.sqz_v = float(k.sqz_v) - (2.2 if then == "slam" else 0.9)
	match then:
		"slam":
			_shock(e.pos, float(SLAM.r), e)
			LivingFx.sfx("toy_tumb_slam", 1.0, e.pos, 0.7); LivingFoes.thud(e.pos, 0.55, 30.0)
			_dust_ring(e.pos, e.R + 0.3, 18, 5.0)
			LivingFoes.done(e, 0.9)
		"emerge": _emerged(e)
		_:
			LivingFx.sfx_near("toy_mat_clunk", e.pos, 0.55, 0.1, 1.2); LivingFoes.thud(e.pos, 0.18, 16.0)
			_dust_ring(e.pos, e.R + 0.2, 8, 2.0)
			LivingFoes.done(e, 0.5)

## how far her roll reaches: two bars at 7 m/s, and her radius (a roll that cannot reach you is never begun)
static func _roll_reach(e: Enemies.Foe) -> float: return float(ROLL.speed) * float(ROLL.bars) * WaltzClock.BAR + 0.345 * e.H

## whether the floor from her to you (and on past you) is clear for her rolling on her side
static func _roll_clear(e: Enemies.Foe, you: Vector3) -> bool:
	var d := Vector3(you.x - e.pos.x, 0.0, you.z - e.pos.z); var l := d.length()
	if l < 0.1: return false
	var dir := d / l; var r := 0.42 * e.H; var n := int(ceil((l + 4.0) / 2.0))
	for i in range(1, n + 1):
		var c := e.pos + dir * minf(float(i) * 2.0, l + 4.0)
		if absf(c.x) > Phys.HALF - r or absf(c.z) > Phys.HALF - r: return false
		if Phys.collide_at(c.x, e.pos.y + 0.46, c.z, r, 0.69 * e.H - 0.5) != null: return false
	return true

## the roll: she turns to you and tips over onto her side (a line on the floor the way she will go, a dash a beat), then on
## the downbeat rolls at you for two bars
static func _begin_roll(e: Enemies.Foe, you: Vector3) -> void:
	var k := e.k; var d := Vector3(you.x - e.pos.x, 0.0, you.z - e.pos.z).normalized()
	k.roll_yaw = atan2(d.x, d.z); k.mv = "lean"; k.rhit = false; k.lean_thud = false
	var run := float(ROLL.speed) * float(ROLL.bars) * WaltzClock.BAR
	LivingFoes.start(e, "roll", 0, 1.0, "line", e.pos - d * 0.35 * e.H, (0.69 * e.H + 1.0) / 0.32, e.pos + d * (run + 0.35 * e.H))
	k.span = LivingFoes.left(e); k.roll_ok = LivingFoes.bar_n() + int(ROLL.gap)

static func _lean(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var f := clampf(1.0 - LivingFoes.left(e) / maxf(float(k.span), 0.01), 0.0, 1.0)
	LivingFoes.turn(e, float(k.roll_yaw), 4.0, dt)
	k.phi = PI * 0.5 * f * f; k.rock = 0.0
	if f >= 1.0 and not bool(k.lean_thud):
		k.lean_thud = true; LivingFoes.thud(e.pos, 0.3, 22.0); _dust_ring(e.pos, e.R, 10, 2.5)
		LivingFx.sfx("toy_lv_hit_lacquer", 0.9, e.pos + Vector3(0.0, 1.0, 0.0), 0.6)
	if LivingFoes.due(e):
		k.mv = "roll"; k.end_at = WaltzClock.game_t + float(ROLL.bars) * WaltzClock.BAR; e.yaw = float(k.roll_yaw)
		var f2 := 0.5 * e.H; var f3 := 0.345 * e.H; e.foot = {"x0": -f2, "x1": f2, "z0": -f3, "z1": f3}; e.foot_r = Vector2(f2, f3).length()
		LivingFx.sfx("toy_mat_roll", 1.0, e.pos + Vector3(0.0, 1.0, 0.0))
		LivingFoes.done(e, 0.0)

static func _roll(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var sp := float(ROLL.speed); var r := 0.42 * e.H
	var dir := Vector3(sin(e.yaw), 0.0, cos(e.yaw)); var p0 := e.pos
	var res: Array = Phys.move_xz(e.pos, dir.x * sp * dt, dir.z * sp * dt, r, 0.69 * e.H, 0.45)
	var np := LivingFoes.held(p0, res[0], dir.x * sp * dt, dir.z * sp * dt, r, 0.69 * e.H); var gy := Phys.ground_at(np.x, np.y, np.z, r * 0.5)
	np.y = gy if np.y - gy < 0.05 else np.y - minf(np.y - gy, 14.0 * dt)
	np.x = clampf(np.x, -Phys.HALF + r, Phys.HALF - r); np.z = clampf(np.z, -Phys.HALF + r, Phys.HALF - r)
	e.pos = np
	var moved := _flat(p0, np); k.psi = float(k.psi) + moved / (0.345 * e.H)
	if not bool(k.rhit):   # (rolled over: thrown. (다음 버전) In front of her that is as near as bodies are kept apart, Enemies._keep_out; before, it was KEEP_PAD nearer, which she never came, so she only pushed you before her: C-ㅂ-17, the owner's "어 그렇게 고치고". Brushing her side as she goes by costs nothing)
		var me := t.en.body().pos; var lo := LivingFoes.local_of(e, me)
		if absf(lo.x) <= 0.5 * e.H + Player.R and absf(lo.z) <= 0.345 * e.H + Player.R + Enemies.KEEP_PAD and me.y < e.pos.y + 0.69 * e.H:
			k.rhit = true; t.en.here(); LivingFoes.hit_you(e, float(ROLL.dmg), e.pos - dir, float(ROLL.kb))
	var blocked := bool(res[1]) or moved < sp * dt * 0.25
	if blocked:
		LivingFx.sfx("toy_lv_hit_lacquer", 1.0, e.pos + Vector3(0.0, 1.5, 0.0), 0.7); LivingFoes.thud(e.pos, 0.4, 24.0)
	if blocked or WaltzClock.game_t >= float(k.end_at): _rise(e)

## up again off her side (and round on her axis to face front), over a bar
static func _rise(e: Enemies.Foe) -> void:
	var k := e.k; k.mv = "rise"; k.rise0 = WaltzClock.game_t; k.phi0 = float(k.phi)
	k.psi0 = float(k.psi); k.psi1 = roundf(float(k.psi) / TAU) * TAU
	if int(k.get("tel", -1)) >= 0: LivingFoes.cancel(e)
static func _rise_step(e: Enemies.Foe) -> void:
	var k := e.k; var f := clampf((WaltzClock.game_t - float(k.rise0)) / WaltzClock.BAR, 0.0, 1.0); var s := _ease(f)
	k.phi = lerpf(float(k.phi0), 0.0, s); k.psi = lerpf(float(k.psi0), float(k.psi1), s)
	if f >= 1.0:
		k.phi = 0.0; k.psi = 0.0; k.mv = ""; _stats(e, int(k.s))
		LivingFx.sfx_near("toy_mat_clunk", e.pos, 0.5, 0.1, 1.1); k.sqz_v = float(k.sqz_v) - 0.6
		LivingFoes.done(e, 0.5)

# ---- the second: gold flowers, and hops about you ----
static func _shell2(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var p := t.player; var nb := LivingFoes.new_beat(e)
	match str(k.mv):
		"":
			_face_you(e, 1.6, dt)
			if LivingFoes.resting(e) or not nb: return
			var d := _flat(e.pos, p.pos)
			if e.los and d < float(FLOWERS.far) and LivingFoes.bar_n() >= int(k.fl_ok):
				var dir := _to_you(e)
				LivingFoes.start(e, "flowers", 0, 0.75, "cone", e.pos, 14.0, e.pos + dir * 14.0, 0.5)
				k.mv = "throw"; k.thrown = 0; k.at0 = float(k.strike)
			else: _begin_hop(e, d)
		"throw":
			_face_you(e, 2.0, dt)
			if WaltzClock.game_t >= float(k.at0) + float(k.thrown) * WaltzClock.BEAT:
				_throw(e, float(FLOWERS.curve) * (1.0 if int(k.thrown) % 2 == 0 else -1.0))
				k.thrown = int(k.thrown) + 1
				if int(k.thrown) >= int(FLOWERS.n):
					k.mv = ""; k.fl_ok = LivingFoes.bar_n() + int(FLOWERS.gap); LivingFoes.done(e, 1.0)
		"air": _air(t, e)

## a gold flower thrown from her apron at you: it curves (c radians a second) and comes back to her
static func _throw(e: Enemies.Foe, c: float) -> void:
	var from := LivingFoes.world_of(e, Vector3(0.0, 0.5 * e.H, 0.36 * e.H)); var you := LivingFoes.you()
	var to := you - from; var l := Vector2(to.x, to.z).length(); var sp := float(FLOWERS.speed)
	var yaw := atan2(to.x, to.z)
	if absf(c) > 0.001: yaw -= signf(c) * asin(clampf(minf(l, 18.0) / (2.0 * sp / absf(c)), 0.0, 1.0))
	var vy := clampf((you.y - from.y) / maxf(l / sp, 0.3), -6.0, 6.0)
	LivingShots.fire("flower", e, from, Vector3(sin(yaw) * sp, vy, cos(yaw) * sp), {"dmg": float(FLOWERS.dmg), "curve": c})
	LivingFx.sfx_near("toy_mat_flower", from, 0.8, 0.05)
	e.k.sqz_v = float(e.k.sqz_v) + 0.5

## a hop of 5 m on the beat: at you if you are far, away if near, else round you
static func _begin_hop(e: Enemies.Foe, d: float) -> void:
	var k := e.k; var dir := _to_you(e); var way := dir
	if d < 8.0: way = -dir
	elif d <= 14.0: k.side = -int(k.side); way = Vector3(dir.z, 0.0, -dir.x) * float(k.side)
	for i in 4:
		var c := e.pos + way * float(FLOWERS.hop)
		if _clear_at(c, e.R, e.H): _leap(e, c, 2.0 * WaltzClock.BEAT, float(FLOWERS.high), "hop"); return
		way = way.rotated(Vector3.UP, 1.05 if i % 2 == 0 else -2.1)
	LivingFoes.done(e, 0.5)

# ---- the third: the spin ----
static func _shell3(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	k.spin_a = fmod(float(k.spin_a) + float(k.spin_w) * dt, TAU * 64.0)
	match str(k.mv):
		"":
			_face_you(e, 1.4, dt); k.wob = maxf(0.0, float(k.wob) - dt * 0.1)
			if not LivingFoes.resting(e):
				LivingFoes.start(e, "spin", 0, 0.75, "ring", e.pos, e.R + 2.5)
				k.mv = "spinup"; k.span = LivingFoes.left(e)
		"spinup":
			var f := clampf(1.0 - LivingFoes.left(e) / maxf(float(k.span), 0.01), 0.0, 1.0)
			k.spin_w = 18.0 * f * f; k.rock = lerpf(float(k.rock), 0.0, 1.0 - exp(-dt * 8.0))
			if LivingFoes.due(e):
				k.mv = "spin"; k.end_at = WaltzClock.game_t + float(SPIN.bars) * WaltzClock.BAR
				k.head = e.yaw; k.wob = 0.03; k.shit_t = 0.0; LivingFoes.done(e, 0.0)
		"spin": _spin(t, e, dt)
		"dizzy": _dizzy_step(e, dt)
		"stop": _stop_step(e, dt)
	var w := float(k.spin_w)
	if w > 0.5 and t.player != null:
		Snd.loop("toy_mat_spin", clampf(1.0 - _flat(e.pos, (t.player if t.en.crew == null else t.en.crew.you).pos) / 24.0, 0.0, 1.0) * 0.8 * minf(1.0, w / 18.0), 0.7 + 0.5 * w / 18.0)
	else: Snd.loop("toy_mat_spin", 0.0)

## spinning like a top for four bars, after you (turning 1.6 rad a second), glancing off what she meets
static func _spin(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var p := t.player
	var h := float(k.head); var to := atan2(p.pos.x - e.pos.x, p.pos.z - e.pos.z)
	h += clampf(wrapf(to - h, -PI, PI), -float(SPIN.turn) * dt, float(SPIN.turn) * dt)
	var sp := float(SPIN.speed); var vx := sin(h) * sp; var vz := cos(h) * sp
	var p0 := e.pos; var sl := Throws.slow_at(p0)
	LivingFoes.ground(e, vx, vz, dt)
	var hx := absf(e.pos.x - (p0.x + vx * sl * dt)) > 0.002; var hz := absf(e.pos.z - (p0.z + vz * sl * dt)) > 0.002
	if hx or hz:
		var v := Vector2(vx, vz)
		if hx: v.x = -v.x
		if hz: v.y = -v.y
		h = atan2(v.x, v.y); LivingFoes.thud(e.pos, 0.2, 18.0)
		LivingFx.sfx_near("toy_top_ting", e.pos + Vector3(0.0, e.H * 0.4, 0.0), 0.9, 0.12, 0.8)
	k.head = h; k.wob = 0.03 + 0.01 * sin(WaltzClock.game_t * 3.0)
	if WaltzClock.game_t >= float(k.shit_t) and LivingFoes.reaches(e.pos, e.R + 0.2, e.H):
		k.shit_t = WaltzClock.game_t + float(SPIN.gap); LivingFoes.hit_you(e, float(SPIN.dmg), e.pos, float(SPIN.kb))
		LivingFx.sfx_near("toy_top_ting", p.pos + Vector3(0.0, 1.0, 0.0), 1.0, 0.05, 1.1)
	if WaltzClock.game_t >= float(k.end_at): _dizzy(e)

## spun out: she reels for two bars, wobbling, stars about her head (your shots do half again as much)
static func _dizzy(e: Enemies.Foe) -> void:
	var k := e.k; k.mv = "dizzy"; k.end_at = WaltzClock.game_t + float(SPIN.rest) * WaltzClock.BAR; k.wob = 0.12; k.star_t = 0.0
	LivingFx.sfx_near("toy_top_ting", e.pos + Vector3(0.0, e.H, 0.0), 0.7, 0.1, 0.6)
static func _dizzy_step(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var left := float(k.end_at) - WaltzClock.game_t
	k.spin_w = maxf(0.0, float(k.spin_w) - 18.0 * dt)
	if float(k.spin_w) <= 0.0: k.spin_a = _settle(float(k.spin_a), dt)
	k.wob = maxf(0.03, float(k.wob) - dt * 0.03); k.rock = 0.07 * sin(TAU * WaltzClock.game_t * 1.3) * clampf(left / 0.6, 0.0, 1.0)
	k.star_t = float(k.star_t) - dt
	if float(k.star_t) <= 0.0: k.star_t = 0.12; _stars(e)
	if left <= 0.0: k.mv = ""; k.wob = 0.0; k.rock = 0.0; k.spin_w = 0.0; k.spin_a = 0.0; LivingFoes.done(e, 0.5)
## her spin ended at once (her share is gone: she is about to part)
static func _stop(e: Enemies.Foe) -> void:
	var k := e.k; k.mv = "stop"
	if int(k.get("tel", -1)) >= 0: LivingFoes.cancel(e)
static func _stop_step(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; k.spin_w = maxf(0.0, float(k.spin_w) - 40.0 * dt); k.wob = maxf(0.0, float(k.wob) - dt * 0.3)
	if float(k.spin_w) <= 0.0: k.spin_a = _settle(float(k.spin_a), dt)
	if float(k.spin_w) <= 0.0 and float(k.wob) <= 0.0 and absf(float(k.spin_a)) < 0.01: k.spin_a = 0.0; k.mv = ""
## an angle eased round to the nearest whole turn (then 0)
static func _settle(a: float, dt: float) -> float:
	var w := wrapf(a, -PI, PI); var to := move_toward(w, 0.0, 3.0 * dt)
	return 0.0 if absf(to) < 0.005 else to

# ---- the fourth: the shell game ----
static func _shell4(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var now := WaltzClock.game_t; var mine := t.en.crew == null or t.en.crew.keeps(e)   # (협동: her keeper's copy makes each turn of it, and tells: CrewLiving)
	match str(k.mv):
		"":
			k.mv = "wait"; k.g0 = WaltzClock.strike_at(0, 0.25 * WaltzClock.BAR)
		"wait":
			if mine and now >= float(k.g0): _game_out(e)
		"out":
			var f := clampf((now - float(k.m0)) / WaltzClock.BAR, 0.0, 1.0)
			_game_move(t, e, f)
			if f >= 1.0 and mine: _game_end_move(e); k.mv = "shuffle"; k.moves = 0; k.m0 = now; _game_next(e)
		"shuffle":
			_game_move(t, e, clampf((now - float(k.m0)) / (MOVE * WaltzClock.BEAT), 0.0, 1.0))
			if mine and now >= float(k.m0) + SHUF * WaltzClock.BEAT:
				_game_end_move(e)
				if int(k.moves) >= 4: k.mv = "still"; k.m0 = now; _tell(e, ["still"])
				else: k.m0 = float(k.m0) + SHUF * WaltzClock.BEAT; _game_next(e)
		"still":
			if mine and now >= float(k.m0) + float(SHELL_GAME.still_bars) * WaltzClock.BAR: _game_again(e)
		"regroup":
			if mine and now >= float(k.g0): _game_again(e)
	_face_you(e, 2.5, dt)
	var rk := 0.035 * sin(TAU * WaltzClock.now() / WaltzClock.BAR)   # (all four rock alike: none told from the others by it)
	if not bool(k.get("gmov", false)): k.rock = rk; k.inner_y = 0.0
	for f: Dictionary in _fakes:
		if not bool(f.moving): f.rock = rk; f.lift = 0.0

## the dolls stand still... then shuffle again; or, all three others cracked, three more on the next downbeat
static func _game_again(e: Enemies.Foe) -> void:
	var k := e.k
	if _fakes_left() > 0: k.mv = "shuffle"; k.moves = 0; k.m0 = WaltzClock.game_t; _game_next(e)
	else: k.mv = "wait"; k.g0 = WaltzClock.strike_at(0, 0.5 * WaltzClock.BAR); _tell(e, ["wait", float(k.g0) - WaltzClock.game_t])
static func _tell(e: Enemies.Foe, l: Array) -> void: var co = LivingFoes.shared(); if co != null: co.game(e, l)

## three plain dolls out of nowhere: a puff, and the four go out to the corners of a square 5.5 m round its middle (as near
## her as the room has the floor for it)
static func _game_out(e: Enemies.Foe, told := []) -> void:   # (told, 협동's: [its middle, her corner])
	var k := e.k
	k.C = _game_place(e.pos) if told.is_empty() else told[0]; k.a0 = 0.0
	_fakes.clear()   # (those cracked before: their meshes went with them)
	var mine := LivingFoes.rng.randi_range(0, 3) if told.is_empty() else int(told[1]); var others: Array = [0, 1, 2, 3]; others.erase(mine)
	for i in 3:
		var f := _fake_new(e); var s: int = others[i]
		f.slot = s; f.p0 = e.pos; f.p1 = _slot_at(k, s); f.ctrl = (e.pos + _slot_at(k, s)) * 0.5; f.moving = true
		_fakes.push_back(f)
	k.gs = mine; k.gp0 = e.pos; k.gp1 = _slot_at(k, mine); k.gctrl = (e.pos + _slot_at(k, mine)) * 0.5; k.gmov = true; k.ghit = false
	k.mv = "out"; k.m0 = WaltzClock.game_t
	LivingFx.sfx("toy_puff", 0.9, e.pos + Vector3(0.0, 2.0, 0.0)); _dust_ring(e.pos, 1.5, 14, 3.5)
	_tell(e, ["out", k.C, mine])

## the square's middle: where she stands, or on toward the room's middle, or (1.110.0) anywhere round her, the nearest first. Till 1.109.1 it was
## the last one tried where none on the way to the middle would do: by the sofa the four went about through it and through the cushions heaped
## before it, not to be hit in there, and the baby, come out in there, not to be found
static func _game_place(at: Vector3) -> Vector3:
	var C := at
	for i in 8:
		if _game_fits(C): return C
		var d := Vector3(-C.x, 0.0, -C.z)
		if d.length() < 3.0: break
		C += d.normalized() * 3.0
	for i in range(1, 17):
		for j in 16:
			var q := at + Vector3(sin(j * PI * 0.125), 0.0, cos(j * PI * 0.125)) * 3.0 * i
			if _game_fits(q): return q
	return C
## whether the four can go about it: its corners clear for them to stand on, and nothing of the room's in the ways they take between them
## (_game_next's: all round by one, the inner way of two side by side, two across), the middle of each looked at first
static func _game_fits(C: Vector3) -> bool:
	var at: Array[Vector3] = []
	for s in 4:
		at.push_back(C + Vector3(cos(s * PI * 0.5), 0.0, sin(s * PI * 0.5)) * float(SHELL_GAME.r))
		if not _clear_at(at[s], 1.5, 4.0): return false
	var own: Array = []   # (what is left of the bigger ones: they go through that)
	for h: Dictionary in _halves: own.append_array(h.boxes)
	for i: int in [4, 2, 6, 1, 3, 5, 7]:
		for s in 4:
			var b := at[(s + 1) % 4]; var side := (at[s] + b) * 0.5 - C
			for w: Array in [[b, side * 1.829], [b, side * 0.3], [at[(s + 2) % 4], (b - C) * 0.4]]:
				var q := _bez(at[s], C + w[1], w[0], i * 0.125); var hit := Phys.collide_at(q.x, q.y + 0.46, q.z, 0.345 * SIZE[3], SIZE[3] - 0.5)
				if hit != null and not own.has(hit): return false
	return true

static func _slot_at(k: Dictionary, s: int) -> Vector3:
	var a := float(k.a0) + float(s) * PI * 0.5; var C: Vector3 = k.C
	return C + Vector3(cos(a), 0.0, sin(a)) * float(SHELL_GAME.r)

## a new move of the shuffle: two side by side change places (or one steps into the empty corner beside it), two across
## change places, or all go round one corner
static func _game_next(e: Enemies.Foe) -> void:
	var k := e.k; k.moves = int(k.moves) + 1; _went.clear()
	var occ: Array = [-1, -1, -1, -1]
	occ[int(k.gs)] = 3
	for i in _fakes.size():
		var f: Dictionary = _fakes[i]
		if not bool(f.cracked): occ[int(f.slot)] = i
	var rng := LivingFoes.rng; var roll := rng.randf(); var r := float(SHELL_GAME.r); var C: Vector3 = k.C
	if roll < 0.2:
		var dir := 1 if rng.randf() < 0.5 else -1
		for s in 4:
			if int(occ[s]) < 0: continue
			var mid := float(k.a0) + (float(s) + 0.5 * float(dir)) * PI * 0.5
			_mover(e, int(occ[s]), posmod(s + dir, 4), C + Vector3(cos(mid), 0.0, sin(mid)) * r * 1.293)
	elif roll < 0.4:
		var a := rng.randi_range(0, 1)
		if int(occ[a]) < 0 and int(occ[a + 2]) < 0: a = 1 - a
		var pa := _slot_at(k, a); var pb := _slot_at(k, a + 2); var n := (pb - pa).cross(Vector3.UP).normalized(); var b := 0.2 * pa.distance_to(pb)
		if int(occ[a]) >= 0: _mover(e, int(occ[a]), a + 2, (pa + pb) * 0.5 + n * b)
		if int(occ[a + 2]) >= 0: _mover(e, int(occ[a + 2]), a, (pa + pb) * 0.5 - n * b)
	else:
		for i in 8:
			var a := rng.randi_range(0, 3); var b := posmod(a + (1 if rng.randf() < 0.5 else -1), 4)
			if int(occ[a]) < 0 and int(occ[b]) < 0: continue
			var pa := _slot_at(k, a); var pb := _slot_at(k, b); var mid := (pa + pb) * 0.5
			var out := Vector3(mid.x - C.x, 0.0, mid.z - C.z).normalized(); var bl := 0.35 * pa.distance_to(pb)
			if int(occ[a]) >= 0: _mover(e, int(occ[a]), b, mid + out * bl)
			if int(occ[b]) >= 0: _mover(e, int(occ[b]), a, mid - out * bl)
			break
	LivingFx.sfx_near("toy_lv_hit_wood", C + Vector3(0.0, 1.0, 0.0), 0.35, 0.05, 1.25)
	_tell(e, ["next", k.moves, _went.duplicate(), _fakes.map(func(f: Dictionary) -> int: return int(f.slot))])

static var _went: Array = []   # (a move's: who, to which corner, by which way)
static func _mover(e: Enemies.Foe, who: int, to: int, ctrl: Vector3) -> void:
	var k := e.k; _went.push_back([who, to, ctrl])
	if who == 3: k.gp0 = e.pos; k.gp1 = _slot_at(k, to); k.gctrl = ctrl; k.gmov = true; k.ghit = false; k.gs = to; return
	var f: Dictionary = _fakes[who]
	f.p0 = f.at; f.p1 = _slot_at(k, to); f.ctrl = ctrl; f.moving = true; f.hit = false; f.slot = to

## the move so far (f 0..1): along its curve, a little hop and a rock as each goes; one that runs into you throws you
static func _game_move(t: ToyFoes, e: Enemies.Foe, f: float) -> void:
	var k := e.k; var u := _ease(f); var hop := 0.35 * sin(PI * f); var rk := 0.07 * sin(TAU * f)
	if bool(k.gmov):
		var q := _bez(k.gp0, k.gctrl, k.gp1, u); e.pos.x = q.x; e.pos.z = q.z; k.inner_y = hop; k.rock = rk
		if not bool(k.ghit) and LivingFoes.reaches(e.pos, 0.345 * e.H + 0.15, e.H):
			k.ghit = true; LivingFoes.hit_you(e, float(SHELL_GAME.dmg), e.pos, float(SHELL_GAME.kb))
	for fk: Dictionary in _fakes:
		if bool(fk.cracked) or not bool(fk.moving): continue
		var q := _bez(fk.p0, fk.ctrl, fk.p1, u); var at: Vector3 = fk.at
		fk.at = Vector3(q.x, at.y, q.z); fk.lift = hop; fk.rock = rk
		if not bool(fk.hit) and t.player != null and LivingFoes.reaches(fk.at, 0.345 * SIZE[3] + 0.15, SIZE[3]):
			fk.hit = true; LivingFoes.hit_you(e, float(SHELL_GAME.dmg), fk.at, float(SHELL_GAME.kb))
static func _game_end_move(e: Enemies.Foe) -> void:
	var k := e.k
	if bool(k.gmov):
		var q: Vector3 = k.gp1; e.pos.x = q.x; e.pos.z = q.z; k.gmov = false; k.inner_y = 0.0
	for f: Dictionary in _fakes:
		if bool(f.moving): var q: Vector3 = f.p1; f.at = Vector3(q.x, (f.at as Vector3).y, q.z); f.moving = false; f.lift = 0.0
static func _bez(a: Vector3, c: Vector3, b: Vector3, u: float) -> Vector3:
	var v := 1.0 - u
	return a * (v * v) + c * (2.0 * u * v) + b * (u * u)
static func _fakes_left() -> int:
	var n := 0
	for f: Dictionary in _fakes:
		if not bool(f.cracked): n += 1
	return n

## one of the three others: the fourth doll's halves without her cat (nor her sleeves round it)
static func _fake_new(e: Enemies.Foe) -> Dictionary:
	var lod := clampi(int(e.k.lod), 0, 1)
	var root := Node3D.new(); LivingShots._root().add_child(root)
	var bot := MeshInstance3D.new(); bot.mesh = KeepsakeArt.mesh("mat_bot3", func(a: ArtKit) -> void: _bottom(a, 3), lod)
	bot.material_override = KeepsakeArt.mat(); root.add_child(bot)
	var top := Node3D.new(); top.position = Vector3(0.0, SEAM, 0.0); root.add_child(top)
	var tm := MeshInstance3D.new(); tm.mesh = KeepsakeArt.mesh("mat_top3", func(a: ArtKit) -> void: _top(a, 3), lod)
	tm.material_override = KeepsakeArt.mat(); tm.position = Vector3(0.0, -SEAM, 0.0); top.add_child(tm)
	root.transform = Transform3D(Basis.from_scale(Vector3.ONE * 0.05), e.pos)
	return {"n": root, "top": top, "at": e.pos, "slot": 0, "p0": e.pos, "p1": e.pos, "ctrl": e.pos, "moving": false, "hit": false,
		"cracked": false, "yaw": e.yaw, "pop": 0.0, "rock": 0.0, "lift": 0.0, "lod": lod, "meshes": [bot, tm]}

## the three others where they stand now (popping out at first), facing you as she does; you are not let through them
static func _fakes_step(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var p := t.player; var H: float = SIZE[3]; var lod := clampi(int(e.k.lod), 0, 1)
	for f: Dictionary in _fakes:
		if bool(f.cracked) or not is_instance_valid(f.n): continue
		var at: Vector3 = f.at
		if p != null: f.yaw = float(f.yaw) + clampf(wrapf(atan2(p.pos.x - at.x, p.pos.z - at.z) - float(f.yaw), -PI, PI), -2.5 * dt, 2.5 * dt)
		f.pop = minf(1.0, float(f.pop) + dt * 4.0)
		var sc := maxf(0.05, _ease(float(f.pop)))
		(f.n as Node3D).transform = Transform3D(Basis(Vector3.UP, float(f.yaw)), at + Vector3(0.0, float(f.lift), 0.0)) * _stand(H * sc, float(f.rock))
		if int(f.lod) != lod:
			f.lod = lod; var ms: Array = f.meshes
			(ms[0] as MeshInstance3D).mesh = KeepsakeArt.mesh("mat_bot3", func(a: ArtKit) -> void: _bottom(a, 3), lod)
			(ms[1] as MeshInstance3D).mesh = KeepsakeArt.mesh("mat_top3", func(a: ArtKit) -> void: _top(a, 3), lod)
		if p == null: continue
		var me := t.en.body(); var d := Vector2(me.pos.x - at.x, me.pos.z - at.z); var l := d.length(); var rr := 0.3 * H + Player.R
		if l < rr and me.pos.y < at.y + H * 0.92 and me.pos.y + Player.HEIGHT > at.y:
			var push := d / l * (rr - l) if l > 0.01 else Vector2(rr, 0.0)
			me.pos = Phys.move_xz(me.pos, push.x, push.y, Player.R, Player.HEIGHT, 0.45)[0]

## a doll standing on its foot H tall, leaning phi to its right (rocking on its foot's edge)
static func _stand(H: float, phi: float) -> Transform3D:
	var B := Basis(Vector3.BACK, -phi) * Basis.from_scale(Vector3.ONE * H)
	return Transform3D(B, Vector3(0.0, _cy(phi) * H, 0.0) - B * Vector3(0.0, 0.5, 0.0))

## one of the others shot: it cracks open, empty (its top pops off spinning, a puff, gone); she stands still meanwhile, the
## shuffle goes on with the rest on the next downbeat
static func _crack(i: int) -> void:
	if i < 0 or i >= _fakes.size(): return
	var f: Dictionary = _fakes[i]
	if bool(f.cracked): return
	f.cracked = true; var at: Vector3 = f.at
	LivingFx.sfx("toy_mat_split", 0.9, at + Vector3(0.0, 2.0, 0.0), 1.25)
	LivingFx.sfx_near("toy_lv_hit_lacquer", at + Vector3(0.0, 2.0, 0.0), 0.8, 0.05, 1.1)
	_cracks.push_back({"n": f.n, "top": f.top, "t": 0.0, "w": LivingFoes.fx_rng.randf_range(4.0, 7.0) * (1.0 if LivingFoes.fx_rng.randf() < 0.5 else -1.0), "at": at})
	var e := _me
	if e != null and e.alive and str(e.k.get("mv", "")) == "still":
		e.k.mv = "regroup"; e.k.g0 = WaltzClock.strike_at(0, 0.25 * WaltzClock.BAR)
static func _crack_all() -> void:
	for i in _fakes.size(): _crack(i)
	_fakes.clear()
static func _cracks_step(dt: float) -> void:
	for i in range(_cracks.size() - 1, -1, -1):
		var c: Dictionary = _cracks[i]; c.t = float(c.t) + dt; var tt := float(c.t)
		var top: Node3D = c.top
		if is_instance_valid(top):
			top.position = Vector3(0.0, SEAM + maxf(0.0, 7.0 * tt - 9.0 * tt * tt) / SIZE[3], 0.0)
			top.rotation = Vector3(float(c.w) * tt * 0.6, 0.0, float(c.w) * tt * 0.25)
		if tt >= 0.6:
			var at: Vector3 = c.at
			LivingFx.sfx_near("toy_puff", at + Vector3(0.0, 1.5, 0.0), 0.8, 0.05); _dust_ring(at, 1.2, 12, 2.5)
			for j in 6: _dust(at + Vector3(0.0, LivingFoes.fx_rng.randf_range(0.5, 3.5), 0.0), Vector3(LivingFoes.fx_rng.randf_range(-1.5, 1.5), LivingFoes.fx_rng.randf_range(0.2, 1.2), LivingFoes.fx_rng.randf_range(-1.5, 1.5)), 0.9, 0.4, 1.2)
			if is_instance_valid(c.n): (c.n as Node3D).queue_free()
			_cracks.remove_at(i)

# ---- the fifth: the baby runs and hides ----
static func _shell5(t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var p := t.player
	if str(k.mv) == "": k.hide_i = _far_spot(p.pos); k.mv = "run"; k.stuck_t = 0.0
	if str(k.mv) == "run":
		var spot: Vector3 = HIDE[int(k.hide_i)]; var to := Vector3(spot.x - e.pos.x, 0.0, spot.z - e.pos.z)
		if to.length() < 1.0: k.mv = "hide"; k.rock = 0.0; return
		LivingFoes.turn(e, _steer(e, atan2(to.x, to.z)), 10.0, dt)
		var sp := float(FLEE.speed); var p0 := e.pos
		LivingFoes.ground(e, sin(e.yaw) * sp, cos(e.yaw) * sp, dt)
		k.rock = 0.12 * sin(14.0 * WaltzClock.game_t)
		if fmod(WaltzClock.game_t, 0.3) < dt: LivingFx.sfx_near("toy_squeak", e.pos + Vector3(0.0, 0.5, 0.0), 0.3, 0.2, 1.8)
		if _flat(p0, e.pos) < sp * dt * 0.3: k.stuck_t = float(k.stuck_t) + dt
		else: k.stuck_t = maxf(0.0, float(k.stuck_t) - dt)
		if float(k.stuck_t) > 1.5: k.hide_i = 1 - int(k.hide_i); k.stuck_t = 0.0
		return
	_face_you(e, 3.0, dt); k.wob = 0.05   # (hiding: she trembles)
	LivingFoes.ground(e, 0.0, 0.0, dt)
	if _flat(e.pos, p.pos) < float(FLEE.near): k.hide_i = 1 - int(k.hide_i); k.mv = "run"; k.wob = 0.0; k.stuck_t = 0.0

## the hiding place farther from you
static func _far_spot(you: Vector3) -> int:
	return 0 if _flat(HIDE[0], you) >= _flat(HIDE[1], you) else 1
## a way round what is in front of her: the heading nearest the one she wants with nothing in the next 1.5 m
static func _steer(e: Enemies.Foe, want: float) -> float:
	for off: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.2, -2.2]:
		var h := want + off; var q := e.pos + Vector3(sin(h), 0.0, cos(h)) * 1.5
		if Phys.collide_at(q.x, e.pos.y + 0.46, q.z, 0.4, 0.74) == null: return h
	return want

# ---------------- hit ----------------
## a hit about to land: the others crack; she takes nothing while she wakes, parts and climbs out; a spin glances most of it
## off, dizzy she takes half again; never more than her shell's share (the rest of it waits for the next doll)
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, _dir: Vector3, _weak: bool, part: Dictionary, _cause: String) -> float:
	var k := e.k; var id := str(part.get("id", "")); var st := str(k.st)
	if id.begins_with("fake"): k.flash = 0.0; _crack(int(id.substr(4))); return -1.0
	if st == "sleep": k.hits = int(k.hits) + 1
	if st == "enter" or st == "split" or st == "emerge" or bool(k.split_due):
		k.flash = 0.0; LivingFx.sfx_near("toy_top_ting", at, 0.5, 0.06, 1.6); _sparks(at, 3)
		return -1.0
	var mv := str(k.mv)
	if mv == "spin" or mv == "spinup": dmg *= float(SPIN.deflect); LivingFx.sfx_near("toy_top_ting", at, 0.7, 0.05, 1.3); _sparks(at, 4)
	elif mv == "dizzy": dmg *= float(SPIN.dizzy)
	var s := int(k.s)
	if s == 3: k.found = true
	if s < 4:
		var room := e.hp - _floor(e, s)
		if dmg >= room:
			dmg = maxf(room, 0.0); k.split_due = true
			if dmg <= 0.0: k.flash = 0.0; return -1.0
	return dmg

## her health once shell s's share is gone (in her own measure: a harder fight's health keeps the shares' ratios)
static func _floor(e: Enemies.Foe, s: int) -> float: return e.max_hp * float(FLOOR[clampi(s, 0, 4)]) / 4900.0

static func hurt(_t: ToyFoes, e: Enemies.Foe) -> void: e.k.sqz_v = float(e.k.sqz_v) - 0.25

static func stuff(e: Enemies.Foe, _part: Dictionary) -> Array:
	var s := int(e.k.get("s", 0))
	if s >= 4: return ["lacquer", Color(BABY)]
	return ["lacquer", Color(str((LOOKS[s] as Dictionary).body))]

# ---------------- parting at her seam ----------------
## her share gone: her top half flies off and lands upright on the floor, her bottom half stays where she stood, both for
## the rest of the fight (cover, in your way), and the next doll stands in her bottom half till the next downbeat
static func _split(t: ToyFoes, e: Enemies.Foe, told := Vector3.INF) -> void:   # (told, 협동's: where her top comes down)
	var k := e.k; var s := int(k.s); var H: float = SIZE[s]
	LivingFoes.cancel(e); Snd.loop("toy_mat_spin", 0.0); LivingShots.drop(e)
	k.split_due = false; k.mv = ""; k.phi = 0.0; k.psi = 0.0; k.spin_a = 0.0; k.spin_w = 0.0; k.wob = 0.0; k.rock = 0.0
	k.up = 0.0; k.inner_y = 0.0; k.sqz = 0.0; k.sqz_v = 0.0; k.sqz_to = 0.0; k.gmov = false
	_pose(e, 0.0)
	var sh: Node3D = (k.shells as Array)[s]
	var xf: Transform3D = Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (k.root as Node3D).transform * sh.transform
	var lod := 0 if _dist(e) < 20.0 else 1
	var floor_p := e.pos
	var bot := _half_node("mat_bot%d" % s, s, false, lod); bot.transform = xf
	_halves.push_back({"n": bot, "s": s, "top": false, "boxes": [], "at": floor_p, "y0": floor_p.y, "r": 0.33 * H, "h": (SEAM + LIP) * H,
		"landed": true, "lod": lod, "burst": false})
	var to := told if told.is_finite() else _top_spot(t, e, H)
	var co = LivingFoes.shared(); if co != null: co.parted(e, to)
	var c0 := xf * Vector3(0.0, CEN, 0.0); var gy := Phys.ground_at(to.x, e.pos.y + 1.0, to.z, 0.3 * H)
	var c1 := Vector3(to.x, gy + (CEN - SEAM) * H, to.z); var v0 := 10.0
	var T := (v0 + sqrt(maxf(v0 * v0 - 36.0 * (c1.y - c0.y), 0.0))) / 18.0
	var way := Vector3(to.x - e.pos.x, 0.0, to.z - e.pos.z); way = way.normalized() if way.length() > 0.01 else Vector3.RIGHT
	var tn := _half_node("mat_top%d" % s, s, true, lod)
	var th := {"n": tn, "s": s, "top": true, "boxes": [], "at": Vector3(to.x, gy, to.z), "y0": gy, "r": 0.31 * H, "h": 0.6 * H, "landed": false,
		"lod": lod, "burst": false, "c0": c0, "c1": c1, "v0": v0, "T": T, "t": 0.0, "axis": Vector3.UP.cross(way).normalized(), "yaw": e.yaw, "H": H}
	_halves.push_back(th); _place_top(th)
	LivingFx.sfx("toy_mat_split", 1.0, c0); LivingFoes.thud(e.pos, 0.35, 24.0)
	if t.brk != null: LivingBreak.chips(t.brk, c0, Vector3.UP, "lacquer", Color(str((LOOKS[s] as Dictionary).body)), true, 80.0)
	if s == 3: _cat_leap(t, e); _crack_all()
	# the next doll
	k.s = s + 1; _stats(e, s + 1)
	sh.visible = false; ((k.shells as Array)[s + 1] as Node3D).visible = true
	k.cup = floor_p; e.pos.y = floor_p.y + FOOT * H
	k.st = "split"; k.em_at = WaltzClock.strike_at(0, 0.5 * WaltzClock.BAR)
	_pose(e, 0.0); _parts(e)

## standing in the bigger doll's bottom half till the downbeat; then she climbs out (one bar), the record skipping as she does
static func _split_wait(t: ToyFoes, e: Enemies.Foe) -> void:
	var k := e.k
	if WaltzClock.game_t < float(k.em_at) or (t.en.crew != null and not t.en.crew.keeps(e)): return
	var s := int(k.s); var Hin: float = SIZE[s]; var Hout: float = SIZE[s - 1]; var cup: Vector3 = k.cup   # (her own height, and the bigger one's)
	var spot := _emerge_spot(t, e, cup, 0.345 * (Hout + Hin) + 0.5, s == 4)
	_out(e, spot, WaltzClock.BAR, cup.y + (SEAM + LIP) * Hout + 0.8)
static func _out(e: Enemies.Foe, spot: Vector3, dur: float, high: float) -> void:
	var k := e.k; var s := int(k.s)
	_leap(e, spot, dur, high, "emerge"); k.st = "emerge"
	LivingFx.sfx_near("toy_mat_clunk", e.pos + Vector3(0.0, float(SIZE[s]) * 0.5, 0.0), 0.5, 0.1, 1.3 + 0.1 * float(s))

static func _emerged(e: Enemies.Foe) -> void:
	var k := e.k; skips += 1; LivingFx.tv_snow(2.0 * WaltzClock.BAR)
	k.st = "fight"; k.mv = ""
	LivingFx.sfx_near("toy_mat_clunk", e.pos, 0.6, 0.1, 1.15); _dust_ring(e.pos, e.R + 0.2, 10, 2.5)
	LivingFoes.done(e, 0.5)

## where her top half comes down: to her side of you, clear, 0.65 of her height and 1.5 m off
static func _top_spot(t: ToyFoes, e: Enemies.Foe, H: float) -> Vector3:
	var p := t.player; var d := Vector3(p.pos.x - e.pos.x, 0.0, p.pos.z - e.pos.z)
	var base := atan2(d.x, d.z) if d.length() > 0.1 else e.yaw; var dist := 0.65 * H + 1.5
	for off: float in [PI * 0.5, -PI * 0.5, PI * 0.75, -PI * 0.75, PI, PI * 0.25, -PI * 0.25, 0.0]:
		var a := base + off; var q := e.pos + Vector3(sin(a), 0.0, cos(a)) * dist
		if _clear_at(q, 0.32 * H, 0.6 * H) and _flat(q, p.pos) > 0.32 * H + 1.5: return q
	return e.pos + Vector3(sin(base + PI), 0.0, cos(base + PI)) * dist
## where the next doll comes down out of the bigger one: toward you (the baby: away), else round
static func _emerge_spot(t: ToyFoes, e: Enemies.Foe, cup: Vector3, dist: float, away: bool) -> Vector3:
	var p := t.player; var d := Vector3(p.pos.x - cup.x, 0.0, p.pos.z - cup.z)
	var base := atan2(d.x, d.z) if d.length() > 0.1 else e.yaw
	if away: base += PI
	for off: float in [0.0, 0.785, -0.785, 1.571, -1.571, 2.356, -2.356, PI]:
		var a := base + off; var q := Vector3(cup.x + sin(a) * dist, cup.y, cup.z + cos(a) * dist)
		if _clear_at(q, 0.345 * e.H + 0.2, e.H, true) and _flat(q, p.pos) > 0.345 * e.H + 1.0: return q
	# (no side of her with room to spare: a little farther off, clear of the furniture, of what is left of the bigger ones and of you. Till
	# 1.109.1 she came down on the first side whatever stood there: into the console, or into the cushions heaped before the sofa, where nobody
	# could get at her)
	for i in 12:
		for j: int in [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8]:
			var a := base + j * PI * 0.125; var q := cup + Vector3(sin(a), 0.0, cos(a)) * (dist + float(i))
			if _clear_at(q, e.R + 0.05, e.H, true) and _flat(q, p.pos) > e.R + 0.6: return q
	return cup

static func _half_node(key: String, s: int, top: bool, lod: int) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = _half_mesh(s, top, lod); n.material_override = KeepsakeArt.mat()
	n.set_meta("key", key); LivingShots._root().add_child(n)
	return n
static func _half_mesh(s: int, top: bool, lod: int) -> ArrayMesh:
	if top: return KeepsakeArt.mesh("mat_top%d" % s, func(a: ArtKit) -> void: _top(a, s), lod)
	return KeepsakeArt.mesh("mat_bot%d" % s, func(a: ArtKit) -> void: _bottom(a, s), lod)

## her top half in the air: one turn end over end, down upright on its rim
static func _place_top(h: Dictionary) -> void:
	var tt := float(h.t); var T := float(h.T); var f := clampf(tt / T, 0.0, 1.0); var H := float(h.H)
	var c0: Vector3 = h.c0; var c1: Vector3 = h.c1
	var c := Vector3(lerpf(c0.x, c1.x, f), c0.y + float(h.v0) * minf(tt, T) - 9.0 * minf(tt, T) * minf(tt, T), lerpf(c0.z, c1.z, f))
	if f >= 1.0: c = c1
	var B := Basis(h.axis, TAU * f) * Basis(Vector3.UP, float(h.yaw)) * Basis.from_scale(Vector3.ONE * H)
	(h.n as Node3D).transform = Transform3D(B, c - B * Vector3(0.0, CEN, 0.0))

## the halves: the top in the air and coming down, then standing in the room as cover (their boxes once nothing stands where
## they go); finer near; when she is broken they glow and burst into petals, one a frame
static func _halves_step(t: ToyFoes, dt: float) -> void:
	_lod_t -= dt; var relod := _lod_t <= 0.0
	if relod: _lod_t = 0.3
	var glow := -1.0
	if _end_t >= 0.0:
		glow = WaltzClock.game_t - _end_t; var gf := clampf(glow, 0.0, 1.0)
		_glow().set_shader_parameter("skin_mul", Vector3.ONE * lerpf(1.0, 1.7, gf))
		_glow_add.set_shader_parameter("k", gf * (1.0 + 0.25 * sin(TAU * glow * 1.5)))   # (a slow shimmer, as gold leaf in moving light)
	var burst_one := glow >= 1.2
	for i in range(_halves.size() - 1, -1, -1):
		var h: Dictionary = _halves[i]; var n: MeshInstance3D = h.n
		if not is_instance_valid(n): _halves.remove_at(i); continue
		if not bool(h.landed):
			h.t = float(h.t) + dt; _place_top(h)
			if float(h.t) >= float(h.T): _top_landed(t, h)
		elif (h.boxes as Array).is_empty() and glow < 0.0: _box_try(t, h)
		if relod and t.player != null:
			var lod := 0 if _flat(h.at, t.player.pos) < 20.0 else 1
			if lod != int(h.lod): h.lod = lod; n.mesh = _half_mesh(int(h.s), bool(h.top), lod)
		if glow >= 0.0:
			if n.material_override != _glow(): n.material_override = _glow()
			if burst_one: burst_one = false; _burst(t, h); _halves.remove_at(i)

static func _top_landed(t: ToyFoes, h: Dictionary) -> void:
	h.landed = true; var at: Vector3 = h.at; var H := float(h.H)
	LivingFx.sfx("toy_mat_clunk", 0.9, at + Vector3(0.0, 1.0, 0.0), 0.75)
	LivingFx.sfx_near("toy_lv_hit_lacquer", at + Vector3(0.0, 1.0, 0.0), 0.7, 0.05, 0.8)
	LivingFoes.thud(at, 0.3, 22.0); _dust_ring(at, 0.3 * H, 14, 3.0)
	var p := t.en.body()
	if p != null and _flat(at, p.pos) < float(h.r) + Player.R and p.pos.y < at.y + float(h.h) and _me != null:
		t.en.here(); LivingFoes.hit_you(_me, 20.0, at, 6.0)

## a half's boxes (three crossed for each round tier: the floor plan's boxes are square to the room), once neither you nor a
## toy stands where they go
static func _box_try(t: ToyFoes, h: Dictionary) -> void:
	var at: Vector3 = h.at; var r := float(h.r) * 1.07; var p := t.en.body()
	if p != null and _flat(at, p.pos) < r + Player.R + 0.05: return
	for o: Enemies.Foe in t.en.list:
		if o.alive and _flat(at, o.pos) < r + o.R: return
	var y0 := float(h.y0); var boxes: Array = []
	if bool(h.top):
		var H := float(h.H)
		boxes.append_array(_cyl_boxes(at, 0.30 * H, y0, y0 + 0.25 * H))
		boxes.append_array(_cyl_boxes(at, 0.21 * H, y0 + 0.25 * H, y0 + 0.6 * H))
	else: boxes.append_array(_cyl_boxes(at, float(h.r), y0, y0 + float(h.h)))
	h.boxes = boxes
static func _cyl_boxes(at: Vector3, r: float, y0: float, y1: float) -> Array:
	var out: Array = []
	for d: Vector2 in [Vector2(1.0, 0.42), Vector2(0.42, 1.0), Vector2(0.75, 0.75)]:
		out.push_back(Phys.add_collider(at.x - r * d.x, y0, at.z - r * d.y, at.x + r * d.x, y1, at.z + r * d.y, "wood"))
	return out
static func _unbox(h: Dictionary) -> void:
	for b in (h.boxes as Array):
		if b != null and Phys.colliders.has(b): Phys.remove_collider(b)
	h.boxes = []

## a half at the end: a burst of her lacquer and gold, petals drifting down, its box gone
static func _burst(t: ToyFoes, h: Dictionary) -> void:
	_unbox(h); var n: MeshInstance3D = h.n; var at: Vector3 = h.at; var H := float(SIZE[int(h.s)])
	var col := Color(str((LOOKS[int(h.s)] as Dictionary).body)) if int(h.s) < 4 else Color(BABY)
	var b: ToyBreak = t.brk
	if b != null:   # (petals the size of the half they came from: a 9 m doll's are as big as your hand, the baby's small)
		var rn := LivingFoes.fx_rng; var s0 := clampf(0.045 * H, 0.08, 0.4); var sp := sqrt(H / 4.0); var hh := 0.6 * H if bool(h.top) else H
		var f := clampf(H / 9.0, 0.0, 1.0)   # (fewer from the smaller halves: 36 from the 9 m doll's down to 24 from the 4 m one's, the eight at her end 238 together, not 288: the guide's 400 at once with the fire's sparks and the dust, its 10.2)
		for i in 8 + roundi(12.0 * f):
			var c := col if i % 3 != 0 else Color(GOLD)
			b.bit(at + Vector3(rn.randf_range(-0.3, 0.3) * H, rn.randf_range(0.1, 0.9) * hh, rn.randf_range(-0.3, 0.3) * H), Color(c, 1.0), rn.randf_range(1.4, 2.4),
				Vector3(rn.randf_range(-2.5, 2.5) * sp, rn.randf_range(1.0, 4.0) * sp, rn.randf_range(-2.5, 2.5) * sp), s0, s0 * 0.5, 3.0, false, 1.0)
		for i in 4 + roundi(6.0 * f):   # (and sparks of the gold she was lit with)
			b.bit(at + Vector3(rn.randf_range(-0.2, 0.2) * H, rn.randf_range(0.2, 0.8) * hh, rn.randf_range(-0.2, 0.2) * H), Color(1.0, 0.85, 0.5, 1.0), rn.randf_range(0.5, 0.9),
				Vector3(rn.randf_range(-4.0, 4.0) * sp, rn.randf_range(2.0, 5.0) * sp, rn.randf_range(-4.0, 4.0) * sp), s0 * 0.6, s0 * 0.15, 5.0, true, 1.5)
		for i in 3 + roundi(3.0 * f): _dust(at + Vector3(rn.randf_range(-0.25, 0.25) * H, rn.randf_range(0.1, 0.5) * hh, rn.randf_range(-0.25, 0.25) * H), Vector3(rn.randf_range(-0.8, 0.8), rn.randf_range(0.2, 1.0), rn.randf_range(-0.8, 0.8)), 1.2, s0 * 1.5, s0 * 3.0)
	LivingFx.sfx_near("toy_puff", at + Vector3(0.0, 1.0, 0.0), 0.7, 0.04, 1.2)
	if is_instance_valid(n): n.queue_free()

# ---------------- her slams' rings ----------------
const SHOCK := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(0.96, 0.88, 0.7, 1.0);
uniform float a = 1.0;
uniform float w = 0.2;
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float band = smoothstep(1.0 - w, 1.0 - w * 0.4, r) * (1.0 - smoothstep(0.96, 1.0, r));
	float fill = (1.0 - smoothstep(1.0 - w * 1.6, 1.0 - w, r)) * 0.12;
	ALBEDO = col.rgb; ALPHA = clamp(band * 0.85 + fill, 0.0, 1.0) * a;
}
"""
static func _shock_mat() -> ShaderMaterial:
	if _shock_m == null: _shock_m = LivingFx._shader(SHOCK)
	return _shock_m
## a ring of dust and air out from where she came down, 9 m at 14 m/s along the floor: jump it
static func _shock(at: Vector3, r: float, e: Enemies.Foe) -> void:
	var n: MeshInstance3D = null
	while n == null and not _spool.is_empty():
		var c = _spool.pop_back()
		if is_instance_valid(c): n = c
	if n == null:
		if _shocks.size() >= 4: var old: Dictionary = _shocks.pop_front(); n = old.n
		else:
			n = MeshInstance3D.new(); n.mesh = LivingFx._quad(); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.material_override = _shock_mat().duplicate(); LivingShots._root().add_child(n)
	n.visible = true
	_shocks.push_back({"n": n, "at": at, "y0": at.y, "r": 0.2, "rmax": r, "hit": false, "e": e})
static func _shocks_step(t: ToyFoes, dt: float) -> void:
	var p := t.en.body()   # (seen or not: WindWalk)
	for i in range(_shocks.size() - 1, -1, -1):
		var s: Dictionary = _shocks[i]; var n: MeshInstance3D = s.n
		s.r = float(s.r) + float(SLAM.speed) * dt; var r := float(s.r); var rmax := float(s.rmax)
		if r >= rmax or not is_instance_valid(n):
			if is_instance_valid(n): n.visible = false; _spool.push_back(n)
			_shocks.remove_at(i); continue
		var at: Vector3 = s.at
		n.transform = Transform3D(Basis.from_scale(Vector3(r, 1.0, r)), at + Vector3(0.0, 0.06, 0.0))
		var m: ShaderMaterial = n.material_override
		m.set_shader_parameter("w", clampf(float(SLAM.band) / maxf(r, 0.4), 0.02, 1.0)); m.set_shader_parameter("a", clampf((rmax - r) / (rmax * 0.3), 0.0, 1.0))
		if not bool(s.hit) and p != null and p.hp > 0.0:
			var d := _flat(at, p.pos)
			if absf(d - r) < float(SLAM.band) * 0.5 + Player.R and absf(p.pos.y - float(s.y0)) < 0.6:
				s.hit = true; t.en.here(); var e: Enemies.Foe = s.e
				if e != null: LivingFoes.hit_you(e, float(SLAM.dmg), at, float(SLAM.kb))

# ---------------- the cat ----------------
## the fourth doll parted: her cat leaps out of her arms (an arc 4 m off, away from you), sits a moment and is gone in a puff
static func _cat_leap(t: ToyFoes, e: Enemies.Foe) -> void:
	var cn: Node3D = e.k.get("cat_n")
	if cn == null or not is_instance_valid(cn): return
	if not _cat.is_empty() and is_instance_valid(_cat.n): (_cat.n as Node3D).queue_free()
	var xf: Transform3D = Transform3D(Basis(Vector3.UP, e.yaw), e.pos) * (e.k.root as Node3D).transform * ((e.k.shells as Array)[3] as Node3D).transform
	var n := MeshInstance3D.new(); n.mesh = KeepsakeArt.mesh("mat_cat_free", func(a: ArtKit) -> void: _cat_mesh(a, false), 0)
	n.material_override = KeepsakeArt.mat(); LivingShots._root().add_child(n); n.transform = xf
	var p := t.player; var away := Vector3(e.pos.x - p.pos.x, 0.0, e.pos.z - p.pos.z)
	away = away.normalized() if away.length() > 0.1 else Vector3(sin(e.yaw), 0.0, cos(e.yaw))
	var way := away.rotated(Vector3.UP, 1.1 if LivingFoes.fx_rng.randf() < 0.5 else -1.1)
	_cat = {"n": n, "xf": xf, "t": 0.0, "to": way * 4.0, "yaw": atan2(way.x, way.z) - e.yaw, "landed": false}
	LivingFx.sfx_near("toy_squeak", xf.origin + Vector3(0.0, 2.0, 0.0), 0.6, 0.05, 1.7)
static func _cat_step(dt: float) -> void:
	var n: MeshInstance3D = _cat.n
	if not is_instance_valid(n): _cat = {}; return
	_cat.t = float(_cat.t) + dt; var tt := float(_cat.t); var f := clampf(tt / 0.7, 0.0, 1.0)
	var xf: Transform3D = _cat.xf; var piv := xf * Vector3(0.0, 0.5, 0.37)
	var R := Basis(Vector3.UP, float(_cat.yaw) * _ease(minf(1.0, f * 2.0)))
	var off: Vector3 = (_cat.to as Vector3) * f + Vector3(0.0, -1.75 * f + 2.2 * sin(PI * f), 0.0)
	n.transform = Transform3D(R * xf.basis, piv + R * (xf.origin - piv) + off)
	if f >= 1.0 and not bool(_cat.landed):
		_cat.landed = true; LivingFx.sfx_near("toy_lv_hit_paper", n.transform.origin + Vector3(0.0, 2.0, 0.0), 0.5, 0.05, 1.3)
	if tt >= 1.5:
		var at := piv + off + Vector3(0.0, -1.0, 0.0)
		LivingFx.sfx_near("toy_puff", at, 0.7, 0.05, 1.3); _dust_ring(at, 0.5, 10, 2.0)
		n.queue_free(); _cat = {}

# ---------------- broken ----------------
## the baby broken (the last of her): everything she left glows gold and bursts into petals, and she topples over
static func gone(_t: ToyFoes, e: Enemies.Foe) -> void:
	LivingShots.drop(e); _crack_all(); Snd.loop("toy_mat_spin", 0.0)
	for p: Dictionary in e.parts: p.off = true
	e.k.reach = 0.0; _end_t = WaltzClock.game_t

static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "gold"; k.mv = ""; k.wob = 0.0; k.rock = 0.0; k.spin_w = 0.0; k.thunk = false
	e.yaw = atan2(-d.z, d.x); e.g.rotation.y = e.yaw   # (she topples the way the shot went)
	for i in 16:
		b.bit(e.pos + Vector3(0.0, 0.6, 0.0), Color(1.0, 0.84, 0.4, 1.0), b.rnd(0.8, 1.4), Vector3(b.rnd(-1.2, 1.2), b.rnd(2.5, 5.5), b.rnd(-1.2, 1.2)), 0.07, 0.02, 3.0, true, 0.8)
	LivingFx.sfx_near("toy_lv_hit_lacquer", e.pos + Vector3(0.0, 0.6, 0.0), 0.9, 0.05, 1.5)

static func dying(b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; var t := float(k.dt); var u := clampf(t / 0.6, 0.0, 1.0)
	k.phi = PI * 0.5 * u * u
	if t >= 0.6:
		k.phi = PI * 0.5 - 0.12 * exp(-6.0 * (t - 0.6)) * absf(sin(10.0 * (t - 0.6)))
		if not bool(k.thunk): k.thunk = true; LivingFx.sfx_near("toy_lv_hit_lacquer", e.pos + Vector3(0.0, 0.3, 0.0), 0.8, 0.05, 1.3)
	if t < 1.5 and LivingFoes.fx_rng.randf() < 0.5:
		b.bit(e.pos + Vector3(b.rnd(-0.6, 0.6), b.rnd(0.1, 0.6), b.rnd(-0.6, 0.6)), Color(1.0, 0.84, 0.4, 1.0), b.rnd(0.6, 1.1), Vector3(0.0, b.rnd(0.8, 2.0), 0.0), 0.05, 0.01, 0.0, true, 0.5)
	_pose(e, dt)
	if t >= 2.5: LivingBreak.rest(e); return true
	return false

# ---------------- made ahead, cleared ----------------
## the materials and meshes made ahead (behind the loading card): the slams' rings, the glow, the cat leaping out
static func extras() -> void:
	_shock_mat(); _glow()
	for l in 2: KeepsakeArt.mesh("mat_cat_free", func(a: ArtKit) -> void: _cat_mesh(a, false), l)
static func _glow() -> ShaderMaterial:
	if _glow_m == null:
		_glow_m = KeepsakeArt.mat().duplicate(); _glow_add = LivingFx._shader(GLOW); _glow_m.next_pass = _glow_add
	return _glow_m
## the halves' gold glow once she is broken: light added over the lacquer, more at the edges, the whole of it rising to k
const GLOW := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(1.0, 0.76, 0.32, 1.0);
uniform float k = 0.0;
void fragment() {
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = col.rgb * k * (0.22 + 0.78 * rim * rim);
}
"""

## a new fight: what she left in the room goes (the nodes with LivingShots' own, their boxes with the room's)
static func reset() -> void:
	for h: Dictionary in _halves:
		_unbox(h)
		if is_instance_valid(h.n): (h.n as Node3D).queue_free()
	for s: Dictionary in _shocks:
		if is_instance_valid(s.n): (s.n as Node3D).queue_free()
	for n in _spool:
		if is_instance_valid(n): (n as Node3D).queue_free()
	for f: Dictionary in _fakes:
		if is_instance_valid(f.n): (f.n as Node3D).queue_free()
	for c: Dictionary in _cracks:
		if is_instance_valid(c.n): (c.n as Node3D).queue_free()
	if not _cat.is_empty() and is_instance_valid(_cat.n): (_cat.n as Node3D).queue_free()
	_halves.clear(); _shocks.clear(); _spool.clear(); _fakes.clear(); _cracks.clear(); _cat = {}
	_me = null; skips = 0; _end_t = -1.0; _lod_t = 0.0
	Snd.loop("toy_mat_spin", 0.0)
	if _glow_m != null: _glow_m.set_shader_parameter("skin_mul", Vector3.ONE); _glow_add.set_shader_parameter("k", 0.0)

## what the music needs of her (Music, the living set's boss layer): asleep or not there "", waking (how long to her first
## bar; a retry), her shell ("1".."5", the doll's place for its hum, whether she has been found in the shell game), "dead"
static func boss_ctx() -> Dictionary:
	var e := _me
	if e == null or not is_instance_valid(e.g): return {"boss": ""}
	var k := e.k
	if not e.alive or k.has("dead"): return {"boss": "dead"}
	match str(k.st):
		"sleep": return {"boss": ""}
		"enter": return {"boss": "wake", "wake_in": maxf(0.0, float(k.b0) - WaltzClock.game_t), "retry": bool(k.retry)}
	return {"boss": str(int(k.s) + 1), "shell": int(k.s), "skip": skips, "doll": e.pos, "found": bool(k.found), "hp": e.hp / maxf(e.max_hp, 1.0)}

# ---------------- small things ----------------
static func _flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
static func _dist(e: Enemies.Foe) -> float: return _flat(e.pos, LivingFoes.tf.player.pos) if LivingFoes.tf != null and LivingFoes.tf.player != null else 0.0
static func _to_you(e: Enemies.Foe) -> Vector3:
	var p := LivingFoes.tf.player; var d := Vector3(p.pos.x - e.pos.x, 0.0, p.pos.z - e.pos.z)
	return d.normalized() if d.length() > 0.01 else Vector3(sin(e.yaw), 0.0, cos(e.yaw))
static func _ease(x: float) -> float:
	var c := clampf(x, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)
## whether a doll r round and h tall could stand at p: in the room, nothing there, none of her halves (those coming down too)
static func _clear_at(p: Vector3, r: float, h: float, inside_ok := false) -> bool:
	var lim := Phys.HALF - r
	if absf(p.x) > lim or absf(p.z) > lim: return false
	if Phys.collide_at(p.x, p.y + 0.46, p.z, r, maxf(h - 0.5, 0.3)) != null: return false
	for hf: Dictionary in _halves:
		if inside_ok and not bool(hf.top) and (hf.boxes as Array).is_empty(): continue
		if _flat(p, hf.at) < r + float(hf.r): return false
	return true

static func _dust(at: Vector3, v: Vector3, life: float, s0: float, s1: float, grav := 0.0) -> void:
	var b: ToyBreak = LivingFoes.tf.brk if LivingFoes.tf != null else null
	if b != null: b.bit(at, DUST_C, life, v, s0, s1, grav, false, 2.0)
static func _dust_ring(at: Vector3, r: float, n: int, sp: float) -> void:
	var rn := LivingFoes.fx_rng
	for i in n:
		var a := TAU * (float(i) + rn.randf()) / float(n); var d := Vector3(cos(a), 0.0, sin(a))
		_dust(at + d * r + Vector3(0.0, 0.15, 0.0), d * sp * rn.randf_range(0.6, 1.2) + Vector3(0.0, rn.randf_range(0.2, 0.9), 0.0), rn.randf_range(0.6, 1.1), 0.25, 0.9)
static func _dust_fall(e: Enemies.Foe) -> void:
	var rn := LivingFoes.fx_rng
	for i in 3:
		var a := rn.randf_range(0.0, TAU); var y := rn.randf_range(0.55, 0.95); var rr := _r(y) * e.H
		_dust(LivingFoes.world_of(e, Vector3(cos(a) * rr, y * e.H, sin(a) * rr)), Vector3(0.0, -0.3, 0.0), rn.randf_range(1.2, 2.0), 0.06, 0.2, 2.0)
static func _stars(e: Enemies.Foe) -> void:
	var b: ToyBreak = LivingFoes.tf.brk if LivingFoes.tf != null else null
	if b == null: return
	var a := LivingFoes.fx_rng.randf_range(0.0, TAU)
	b.bit(e.pos + Vector3(cos(a) * e.R * 0.7, e.H * 1.03, sin(a) * e.R * 0.7), Color(1.0, 0.86, 0.4, 1.0), 0.5, Vector3(-sin(a), 0.3, cos(a)) * 1.6, 0.09, 0.02, 0.0, true, 0.5)
static func _sparks(at: Vector3, n: int) -> void:
	var b: ToyBreak = LivingFoes.tf.brk if LivingFoes.tf != null else null
	if b == null: return
	for i in n: b.bit(at, Color(1.0, 0.92, 0.7, 1.0), 0.25, Vector3(b.rnd(-3.0, 3.0), b.rnd(0.5, 3.0), b.rnd(-3.0, 3.0)), 0.03, 0.01, 6.0, true)
