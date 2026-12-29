class_name GiantPose
extends GiantBones
## How the giant holds himself: a pose is where his hips are and how each of his 57 bones is turned from its parent; `set_by`
## makes one out of plain words (where the feet stand, where the hands are, how the back bends, where he looks), `mix`
## goes from one to the next, and solve() works out where every bone is, the 20 between two of them too.
## His wife (WifeArt) is posed by the same words: her bones are the same 57 in the same order, only the measures are hers (Body).

var root := REST[B_HIPS] as Vector3          # the hips' middle
var L: Array[Quaternion] = []                # each bone turned from its parent
var P := PackedVector3Array(); var G: Array[Basis] = []   # solved: where each is, how it is turned from rest
var foot: Array[Transform3D] = [Transform3D(), Transform3D()]; var knee: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]   # where the feet are (ankle; turned from rest) and which way the knees point: held exactly
var gone: Array[bool] = [false, false, false, false]   # the limbs that end at the elbow or the knee (left and right arm, left and right leg); such a leg stands on its knee, and `foot` is where that is
var close := 0.0   # how near to its shoulder a wrist may come at the least (the fight: between two of its poses an elbow never folds past what its skin was made for)
var turned := {}                             # how far each limb is turned about itself (its first bone)
var lift := 0.0                              # both shoulders up by so much, whatever the hands do (a breath: WifeMoves)
const N := 57
const LIMB := [[B_UAL, B_FAL, B_HANDL], [B_UAR, B_FAR, B_HANDR], [B_THL, B_SHL, B_FTL], [B_THR, B_SHR, B_FTR]]
const FINGER := [[B_F11L, B_F12L, B_F13L, B_F21L, B_F22L, B_F23L, B_F31L, B_F32L, B_F33L, B_F41L, B_F42L, B_F43L, B_F51L, B_F52L, B_F53L], [B_F11R, B_F12R, B_F13R, B_F21R, B_F22R, B_F23R, B_F31R, B_F32R, B_F33R, B_F41R, B_F42R, B_F43R, B_F51R, B_F52R, B_F53R]]

## whose body it is: where its bones lie at rest, what the hands are like, what follows from that; and the measures GiantMoves needs
class Body:
	var rest: Array; var hands: Array; var curls: Array; var between: Array;   # (hands, curls: left and right)
	var along: Dictionary = ALONG; var flex: Array = FLEX   # (the way each limb lies at rest; how the flesh about shoulders and hips shifts with it)
	var easy: Array = []   # (a left hand hanging at ease, as the owner's pictures of her have it: the fingers' fifteen bends, then how far each leans over; none: as at rest)
	var droop := 0.0; var back := 0.0; var fore := 0.30   # (in radians: how far the shoulders sink and how far back they lie where the arms hang, a slight woman's who holds herself upright; his do neither; how far they come forward with an arm)
	var girth := Vector3.ZERO   # (how far from the middle of the hips a hanging wrist keeps: to the side, before and behind, and where that middle is; 0: it hangs as it hangs)
	var hang: Array[Vector3] = []; var elbow: Array[Vector3] = []   # (where a wrist is from its shoulder when the arm hangs, and which way the elbow points then: as at rest, unless told)
	var off := PackedVector3Array(); var fr: Array[Basis] = []; var lens := PackedFloat32Array(); var palm: Array[Basis] = []; var pole: Array[Vector3] = []; var hinge: Array[Vector3] = []
	var reach := 20.9; var hip := Vector3(2.40, 0, 0); var ball := Vector3(3.95, 0.35, 5.6); var heel := Vector3(3.3, 0.2, 0.1); var gaze: Array = GAZE; var jaw := JAW_OPEN   # (hip to ankle, a leg nearly straight; where a left hip is from the middle; what a left foot rolls over)
	func _init(r: Array, hl: Array, hr: Array, cl: Array, cr: Array, tween: Array) -> void:
		rest = r; hands = [hl, hr]; curls = [cl, cr]; between = tween
		for b in N: off.push_back(rest[b] if PARENT[b] < 0 else (rest[b] as Vector3) - (rest[PARENT[b]] as Vector3))
		for i in 4:
			var a: Vector3 = rest[LIMB[i][0]]; var m: Vector3 = rest[LIMB[i][1]]; var w: Vector3 = rest[LIMB[i][2]]; var u := (w - a).normalized(); var po := (m - (a + u * (m - a).dot(u))).normalized()
			if i > 1: po = (po + Vector3(0, 0, 0.6)).normalized()
			pole.push_back(po); hinge.push_back(GiantPose.frame(m - a, po).y); fr.push_back(GiantPose.frame(m - a, po).transposed()); fr.push_back(GiantPose.frame(w - m, po).transposed()); lens.push_back(a.distance_to(m)); lens.push_back(m.distance_to(w))
			if i < 2: hang.push_back(w - a); elbow.push_back(po)
		for h: Array in hands: palm.push_back(GiantPose.frame(h[0], h[1]).transposed())
static var _his: Body
static func his() -> Body:
	if _his == null: _his = Body.new(REST, HAND_L, HAND_R, CURL_L, CURL_R, BETWEEN)
	return _his
var who: Body

func _init(of: Body = null) -> void:
	who = of if of != null else his(); root = who.rest[B_HIPS]; P.resize(NB); L.resize(N); G.resize(NB)
	for b in N: L[b] = Quaternion.IDENTITY
	for s in 2: foot[s] = Transform3D(Basis(), who.rest[LIMB[2 + s][2]]); knee[s] = Vector3.BACK
	for b in NB: G[b] = Basis()

## three axes: along d, and as near `pole` as goes with it
static func frame(d: Vector3, pole: Vector3) -> Basis:
	var x := d.normalized(); var z := pole - x * pole.dot(x)
	if z.length_squared() < 1e-6: z = Vector3.BACK - x * x.z
	if z.length_squared() < 1e-6: z = Vector3.RIGHT - x * x.x
	z = z.normalized(); return Basis(x, z.cross(x), z)
static func turn(v: Vector3) -> Quaternion: return Quaternion.from_euler(v)   # (x: forward, y: to his left, z: over to his right)

func copy() -> GiantPose:
	var o := GiantPose.new(who); o.root = root; o.L = L.duplicate(); o.foot = foot.duplicate(); o.knee = knee.duplicate(); o.gone = gone.duplicate(); return o

## his bones from the root down (only those from `from` on, when only a limb has moved)
func chain(bs: Array) -> void:
	for b: int in bs:
		var p: int = PARENT[b]; G[b] = G[p] * Basis(L[b]); P[b] = P[p] + G[p] * who.off[b]
func solve(feet := true) -> void:
	G[0] = Basis(L[0]); P[0] = root
	for b in range(1, N): var p: int = PARENT[b]; G[b] = G[p] * Basis(L[b]); P[b] = P[p] + G[p] * who.off[b]
	if feet:
		for s in 2: _leg(s)
	var last := -1; var sw := Quaternion.IDENTITY; var tw := Quaternion.IDENTITY
	for h: Array in who.between:   # (each takes a share of the limb's swing, and another of its turn about itself)
		var g := G[h[1]]; var c: int = h[2]
		if c != last: last = c; var r := (g.transposed() * G[c]).get_rotation_quaternion(); tw = twist(r, who.along[c]); sw = r * tw.inverse(); turned[c] = 2.0 * atan2(Vector3(tw.x, tw.y, tw.z).dot(who.along[c]), tw.w)
		G[h[0]] = g * Basis(Quaternion.IDENTITY.slerp(sw, h[3]) * Quaternion.IDENTITY.slerp(tw, h[4])); P[h[0]] = P[c]

## the part of a turn that is about an axis (never the long way round)
static func twist(r: Quaternion, ax: Vector3) -> Quaternion:
	var v := ax * Vector3(r.x, r.y, r.z).dot(ax); var q := Quaternion(v.x, v.y, v.z, r.w)
	if q.length_squared() < 1e-8: return Quaternion.IDENTITY
	q = q.normalized(); return -q if q.w < 0.0 else q
## how much of each of the shifts of shoulders and hips: near which of the solved poses the limb lies; and of elbows and knees: how
## far they are bent
func flex() -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(4 * FLEX_N)
	for i in 4:
		var f: Array = who.flex[i]; var b: int = f[0]; var u: Vector3 = G[f[1]].transposed() * (G[b] * (who.along[b] as Vector3)); var w: float = turned.get(b, 0.0) * FLEX_TURN; var c: Array = f[2]; var m: Array = f[3]
		for k in c.size() / 4:
			var e := exp(-(Vector3(c[k * 4], c[k * 4 + 1], c[k * 4 + 2]).distance_squared_to(u) + (float(c[k * 4 + 3]) - w) ** 2) / (2.0 * FLEX_REACH * FLEX_REACH))
			for j in FLEX_N: o[i * FLEX_N + j] += e * float(m[k * FLEX_N + j])
	for i in 4:
		var s := minf(bent(i) / FLEX_BEND, 1.0); var x := s   # (no pose was solved past that: it stays as it is there)
		for j in FLEX_BENT: o.push_back(x); x *= s
	return o
## how far an elbow or a knee is bent (left and right arm, left and right leg), in radians
func bent(i: int) -> float: var q := L[LIMB[i][1]]; return maxf(wrapf(2.0 * atan2(Vector3(q.x, q.y, q.z).dot(who.hinge[i]), q.w), -PI, PI), 0.0)
## a limb of two bones laid from where it hangs to `w`, bent toward `pole`; the turns kept in L
func _limb(i: int, w: Vector3, pole: Vector3) -> void:
	var b: Array = LIMB[i]; var a := P[b[0]]; var l1 := who.lens[i * 2]; var l2 := who.lens[i * 2 + 1]; var d := w - a; var r := clampf(d.length(), maxf(absf(l1 - l2) + 0.3, close if i < 2 else 0.0), (l1 + l2) * 0.9985); d = d.normalized(); w = a + d * r
	var q := pole - d * pole.dot(d)
	if q.length_squared() < 1e-5: q = Vector3.BACK - d * d.z
	q = q.normalized(); var c := (l1 * l1 + r * r - l2 * l2) / (2.0 * r); var m := a + d * c + q * sqrt(maxf(l1 * l1 - c * c, 0.0))
	G[b[0]] = frame(m - a, q) * who.fr[i * 2]; G[b[1]] = frame(w - m, q) * who.fr[i * 2 + 1]; P[b[1]] = m; P[b[2]] = w
	L[b[0]] = (G[PARENT[b[0]]].transposed() * G[b[0]]).get_rotation_quaternion(); L[b[1]] = (G[b[0]].transposed() * G[b[1]]).get_rotation_quaternion()
func _leg(s: int) -> void:
	if gone[2 + s]: _stump(s); return
	_limb(2 + s, foot[s].origin, knee[s]); var f: int = LIMB[2 + s][2]; G[f] = foot[s].basis; L[f] = (G[f - 1].transposed() * G[f]).get_rotation_quaternion(); P[f + 1] = P[f] + G[f] * who.off[f + 1]; G[f + 1] = G[f] * Basis(L[f + 1])
## a leg that ends at its knee: the thigh down to where that stands, what is left past it bent back a little
const STUMP_BENT := 0.85
func _stump(s: int) -> void:
	var th: int = LIMB[2 + s][0]; var sh: int = th + 1; var i := (2 + s) * 2; var d := (foot[s].origin - P[th]).normalized(); var q := knee[s] - d * knee[s].dot(d)
	if q.length_squared() < 1e-5: q = Vector3.BACK - d * d.z
	q = q.normalized(); G[th] = frame(d, q) * who.fr[i]; P[sh] = P[th] + d * who.lens[i]; G[sh] = frame(d * cos(STUMP_BENT) - q * sin(STUMP_BENT), q) * who.fr[i + 1]
	L[th] = (G[PARENT[th]].transposed() * G[th]).get_rotation_quaternion(); L[sh] = (G[th].transposed() * G[sh]).get_rotation_quaternion(); L[sh + 1] = Quaternion.IDENTITY; L[sh + 2] = Quaternion.IDENTITY; chain([sh + 1, sh + 2])
## the hand turned so that its knuckles lie along f and its palm faces p; half of its twist taken by the forearm
func _palm(s: int, f: Vector3, p: Vector3) -> void:
	var h: int = LIMB[s][2]; var fa: int = LIMB[s][1]; var g := frame(f, p) * who.palm[s]; var ax := ((who.rest[h] as Vector3) - (who.rest[fa] as Vector3)).normalized(); var r := (G[fa].transposed() * g).get_rotation_quaternion(); var tw := twist(r, ax)
	L[h - 1] = Quaternion.IDENTITY.slerp(tw, 0.55); L[h] = r   # (the hand hangs from the elbow's bone, as the forearm's twist does)
	G[h - 1] = G[fa] * Basis(L[h - 1]); P[h - 1] = P[fa] + G[fa] * who.off[h - 1]; G[h] = g

## a pose out of words. Lengths in the game's metres, turns in radians, places in his root's space (or, with `yaw`, from
## where he stands): at, yaw: where he stands and which way he faces; hips: where from the middle between his feet at rest; lean:
## the pelvis (forward, left, over to the right); back: the spine's; head: from the chest's; hand_l/r: {at (from his chest's
## middle as he is turned, or `w`: a place in the room), pole (which way the elbow), f (the knuckles), p (the palm), fist 0..1,
## up (the shoulder raised), spread, point (the first finger so much straighter than the rest), easy (0..1: the fingers as they hang at ease),
## as (the fingers themselves, twenty numbers like Body.easy: a hand upon a thing, tools/wife/grips.py), leg (at, f and p are told from the thigh on that side, not the chest: a hand laid on it)}; foot_l/r: {at: where the ankle is from where it stands at rest, yaw, pitch (heel up), toe, knee}
func set_by(d: Dictionary) -> GiantPose: body(d); hands(d); return self
func body(d: Dictionary) -> void:
	for b in N: L[b] = Quaternion.IDENTITY
	var at: Vector3 = d.get("at", Vector3.ZERO); var B := Basis(Vector3.UP, d.get("yaw", 0.0)); var lean: Vector3 = d.get("lean", Vector3.ZERO); var back: Vector3 = d.get("back", Vector3.ZERO)
	L[0] = B.get_rotation_quaternion() * turn(lean); var rest0: Vector3 = who.rest[0]; root = at + B * (rest0 + (d.get("hips", Vector3.ZERO) as Vector3))
	L[B_SPINE] = turn(back * 0.42); L[B_CHEST] = turn(back * 0.58); nod(d.get("head", Vector3.ZERO))
	for s in 2:
		var q: Dictionary = d.get("foot_" + "lr"[s], {}); var f: int = LIMB[2 + s][2]; var r: Vector3 = who.rest[f]; var fb := B * Basis(Vector3.UP, q.get("yaw", 0.0)) * Basis(Vector3.RIGHT, q.get("pitch", 0.0)) * Basis(Vector3.BACK, q.get("roll", 0.0)); foot[s] = Transform3D(fb, (q.w as Vector3) if q.has("w") else at + B * (r + (q.get("at", Vector3.ZERO) as Vector3)))
		knee[s] = (B * (q.get("knee", Vector3(0.16 if s == 0 else -0.16, 0.0, 1.0)) as Vector3)).normalized(); L[f + 1] = turn(Vector3(-float(q.get("toe", q.get("pitch", 0.0))), 0, 0)) if q.get("toe", q.get("pitch", 0.0)) != 0.0 else Quaternion.IDENTITY
	solve()
func nod(head: Vector3) -> void: L[B_NECK] = turn(head * 0.26); L[B_NECK2] = turn(head * 0.26); L[B_HEAD] = turn(head * 0.48)
## his hands, once the rest of him is solved. Each is one way of holding it, or several mixed, in whichever spaces they are
## given: {"mix": [[how much, {...}], ...]}; with neither `at` nor `w` the arm hangs from its shoulder (swing: forward, in radians).
## late: the same mixed otherwise for what the hand itself does (f, p, fist, spread), where that comes after the place it goes to;
## off: the place moved by so much more (from the chest, a hand's x out to its own side)
func hands(d: Dictionary) -> void:
	var ch := G[B_CHEST]; var mid := P[B_CHEST] + ch * Vector3(0, 7.0, 0); var fl := Vector3(ch.z.x, 0, ch.z.z); var hang := Basis(Quaternion(frame(Vector3.UP, fl if fl.length_squared() > 0.01 else Vector3.BACK) * frame(Vector3.UP, Vector3.BACK).transposed()).slerp(ch.get_rotation_quaternion(), 0.30))
	for s in 2:
		var q: Dictionary = d.get("hand_" + "lr"[s], {}); var side := 1.0 if s == 0 else -1.0; var cl: int = B_CLAVL if s == 0 else B_CLAVR; var ua: int = LIMB[s][0]; var sh := P[ua]; var M: Array = q.mix if q.has("mix") else [[1.0, q]]
		var c0 := ch.transposed() * (sh - P[cl]); var sink := ch * (Basis(Vector3.BACK, -who.droop * side) * Basis(Vector3.UP, who.back * side) * c0 - c0)
		var w := Vector3.ZERO; var pole := Vector3.ZERO; var up := 0.0; var upk := 0.0; var fist := 0.0; var spread := 0.0; var point := 0.0; var soft := 0.0; var own_ := PackedFloat32Array(); var ff := Vector3.ZERO; var pp := Vector3.ZERO; var own := 0.0
		for m: Array in M:
			var k: float = m[0]; var h: Dictionary = m[1]; var hung := false
			if h.has("w"): w += (h.w as Vector3) * k
			elif h.has("at"): var o: Vector3 = h.at; o.x *= side; w += (P[LIMB[2 + s][0]] + G[LIMB[2 + s][0]] * o if h.has("leg") else mid + ch * o) * k
			else: hung = true; w += _beside(sh + sink + hang * (Basis(Vector3.RIGHT, -float(h.get("swing", 0.0))) * who.hang[s]), side) * k
			var po: Vector3 = h.get("pole", Vector3(who.elbow[s].x * side, who.elbow[s].y, who.elbow[s].z) if hung else Vector3(0.75, -0.35, -0.55)); pole += po * k
			if h.has("up"): up += float(h.up) * k; upk += k
		if q.has("off"): var o: Vector3 = q.off; w += ch * Vector3(o.x * side, o.y, o.z)
		for m: Array in q.get("late", M):
			var k: float = m[0]; var h: Dictionary = m[1]; fist += float(h.get("fist", 0.0)) * k; spread += float(h.get("spread", 0.0)) * k; point += float(h.get("point", 0.0)) * k; var a_: Array = h.get("as", who.easy); var ak: float = k if h.has("as") else float(h.get("easy", 0.0)) * k
			if ak != 0.0 and a_.size() == 20:
				if own_.is_empty(): own_.resize(20); own_.fill(0.0)
				soft += ak
				for i in 20: own_[i] += float(a_[i]) * ak
			if h.has("f"): var room: bool = h.get("room", false); var f1: Vector3 = h.f; var p1: Vector3 = h.p; var on_ := G[LIMB[2 + s][0]] if h.has("leg") else ch; own += k; ff += (f1 if room else on_ * Vector3(f1.x * side, f1.y, f1.z)).normalized() * k; pp += (p1 if room else on_ * Vector3(p1.x * side, p1.y, p1.z)).normalized() * k
		# the shoulder goes up and forward with the arm
		var dd := ch.transposed() * (w - sh).normalized(); up += smoothstep(-0.35, 1.0, dd.y) * 0.70 * (1.0 - upk) + lift - who.droop * smoothstep(-0.10, -0.80, dd.y); var fw := clampf(dd.z, -0.6, 1.0) * who.fore * (1.0 - maxf(dd.y, 0.0) * 0.6) - who.back * smoothstep(0.50, -0.50, dd.y)
		L[cl] = Quaternion(Vector3.BACK, up * side) * Quaternion(Vector3.UP, -fw * side); chain([cl, ua]); _limb(s, w, ch * Vector3(pole.x * side, pole.y, pole.z)); G[LIMB[s][2]] = G[LIMB[s][1]]
		if own > 0.001:   # (what is not told of the hand it does as it hangs from the forearm)
			var H: Array = who.hands[s]; var g := G[LIMB[s][1]]; ff += g * (H[0] as Vector3) * (1.0 - own); pp += g * (H[1] as Vector3) * (1.0 - own); _palm(s, ff.normalized(), pp)
		grip(s, clampf(fist, -1.0, 1.05), spread, point, soft, own_)
	solve()
## a wrist that hangs keeps clear of the hips it hangs beside, however they sway
func _beside(w: Vector3, side: float) -> Vector3:
	if who.girth.x <= 0.0: return w
	var q := G[0].transposed() * (w - P[0]); var a := Vector2(q.x * side / who.girth.x, (q.z - who.girth.z) / who.girth.y); var l := a.length(); var k := smoothstep(4.5, 1.0, q.y) * smoothstep(-9.0, -5.5, q.y)
	if l >= 1.0 or a.x <= 0.05 or k <= 0.0: return w
	a = a.lerp(a / l, k); return P[0] + G[0] * Vector3(a.x * who.girth.x * side, q.y, a.y * who.girth.y + who.girth.z)
## the fingers of a hand: closed by k (0 as they hang, 1 a fist, below 0 stretched open), spread; the first of them by so much less (point); soft: so much of it as told one by one instead (own: fifteen bends, five leans, each times soft)
func grip(s: int, k0: float, spread := 0.0, point := 0.0, soft := 0.0, own := PackedFloat32Array()) -> void:
	var ax: Array = who.curls[s]; var hd: Array = who.hands[s]; var F: Array = FINGER[s]
	for i in 5:
		var k := k0 - point if i == 1 else k0; var a := maxf(k, 0.0); var o := maxf(-k, 0.0)
		for j in 3:
			var g: float
			if i == 0: g = [0.42, 0.55, 0.85][j] * a - [0.25, 0.10, 0.25][j] * o
			else: g = [1.12, 1.52, 0.92][j] * a - [0.35, 0.30, 0.18][j] * o
			var q := Quaternion(ax[i], g)
			if j == 0 and spread != 0.0: q = Quaternion(hd[1], spread * [1.6, 0.75, 0.1, -0.55, -1.2][i] * (1.0 if s == 0 else -1.0)) * q
			if soft > 0.001 and own.size() == 20: var e := Quaternion(ax[i], own[i * 3 + j] / soft); q = q.slerp(Quaternion(hd[1], own[15 + i] / soft * (-1.0 if s == 0 else 1.0)) * e if j == 0 else e, minf(soft, 1.0))
			L[F[i * 3 + j]] = q

## between a and b (k 0..1), or on through four poses at their times (pre, a, b, post), smoothly: for clips
func mix(a: GiantPose, b: GiantPose, k: float, pre: GiantPose = null, post: GiantPose = null, tb := 1.0, tp := -1.0, tn := 2.0) -> void:
	if pre == null:
		root = a.root.lerp(b.root, k)
		for i in N: L[i] = a.L[i].slerp(b.L[i], k)
		for s in 2: foot[s] = Transform3D(Basis(a.foot[s].basis.get_rotation_quaternion().slerp(b.foot[s].basis.get_rotation_quaternion(), k)), a.foot[s].origin.lerp(b.foot[s].origin, k)); knee[s] = a.knee[s].lerp(b.knee[s], k).normalized()
		return
	root = a.root.cubic_interpolate_in_time(b.root, pre.root, post.root, k, tb, tp, tn)
	for i in N: L[i] = a.L[i].spherical_cubic_interpolate_in_time(b.L[i], pre.L[i], post.L[i], k, tb, tp, tn)
	for s in 2:
		foot[s] = Transform3D(Basis(a.foot[s].basis.get_rotation_quaternion().slerp(b.foot[s].basis.get_rotation_quaternion(), smoothstep(0.0, 1.0, k))), a.foot[s].origin.cubic_interpolate_in_time(b.foot[s].origin, pre.foot[s].origin, post.foot[s].origin, k, tb, tp, tn) if not a.foot[s].origin.is_equal_approx(b.foot[s].origin) else a.foot[s].origin); knee[s] = a.knee[s].lerp(b.knee[s], smoothstep(0.0, 1.0, k)).normalized()
