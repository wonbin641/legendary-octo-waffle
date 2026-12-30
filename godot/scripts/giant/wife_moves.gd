class_name WifeMoves
extends GiantMoves
## How the giant's wife moves: by the same words as he does (GiantMoves), and by whole stretches of motion that were read off film
## frame by frame (tools/wife/mocap.py, takes.py): her middle, her back, her arms, where her feet stand, her fingers, her face.
##   take: {of: which film, from: where in it the clip begins (seconds), speed, at: where she stands then, yaw: which way she faces then,
##          eyes: her eyes on `look` (1) or as the film has them (0), zero: the moment at which she stands at `at`, if it is not `from`}
##   and over a take a hand may be told where to go, as in any clip (hand_l, hand_r; {} is the take's own), and what she says (say)
## And over a clip that is told in words lies what lives in her all the while (life)

const FPS := 24.0; const WIDE := 139                      # (frames a second of a take; numbers a frame: middle 3, turns 14 x 4, feet 2 x 3 and 2 x 4, knees 2 x 3, fingers 30, looks 16, eyes 2, how the fingers are spread 10, how her hair is flung 2)
const TAKEN := [0, 1, 2, 3, 4, 5, 6, 30, 7, 31, 8, 32, 10, 34]   # (the bones a take turns)
static var _films := {}; static var _takes: Resource
## both takes unpacked, before a clip asks for one (some thirty thousand numbers each: not in the middle of a film)
static func first() -> void: for nm in ["v1", "v3"]: film(nm)
## a take, unpacked when it is first asked for
static func film(nm: String) -> PackedFloat32Array:
	if _films.has(nm): return _films[nm]
	if _takes == null: _takes = load("res://art/wife/wife_takes.res")
	var o := PackedFloat32Array(); var b: PackedByteArray = _takes.get_meta(nm); var n := b.size() / 2; o.resize(n)
	for i in n:
		var c := i % WIDE; o[i] = b.decode_s16(i * 2) / 32767.0 * (32.0 if c < 3 or (c >= 59 and c < 65) else 4.0 if c >= 79 and c < 109 or c >= 125 else 2.0 if c >= 109 else 1.0)
	_films[nm] = o; return o
static func lasts(nm: String) -> float: return (film(nm).size() / WIDE - 1) / FPS
## a take's row at a time, smoothly between its frames
static func row(nm: String, at: float) -> PackedFloat32Array:
	var f := film(nm); var n := f.size() / WIDE; var x := clampf(at * FPS, 0.0, n - 1.0); var i := mini(int(x), n - 2); var u := x - i; var a := maxi(i - 1, 0) * WIDE; var b := i * WIDE; var c := (i + 1) * WIDE; var d := mini(i + 2, n - 1) * WIDE; var o := PackedFloat32Array(); o.resize(WIDE)
	var u2 := u * u; var u3 := u2 * u; var wa := (-u3 + 2.0 * u2 - u) * 0.5; var wb := (3.0 * u3 - 5.0 * u2 + 2.0) * 0.5; var wc := (-3.0 * u3 + 4.0 * u2 + u) * 0.5; var wd := (u3 - u2) * 0.5
	for k in WIDE: o[k] = f[a + k] * wa + f[b + k] * wb + f[c + k] * wc + f[d + k] * wd
	return o
static func _q(r: PackedFloat32Array, i: int) -> Quaternion: return Quaternion(r[i], r[i + 1], r[i + 2], r[i + 3]).normalized()
static func _v(r: PackedFloat32Array, i: int) -> Vector3: return Vector3(r[i], r[i + 1], r[i + 2])
## where a take stands at a time (between its feet, on the ground) and which way she faces then
static func stance(nm: String, at: float) -> Transform3D:
	var r := row(nm, at); var m := (_v(r, 59) + _v(r, 62)) * 0.5; var f := _q(r, 3) * Vector3.BACK; return Transform3D(Basis(Vector3.UP, atan2(f.x, f.z)), Vector3(m.x, 0, m.z))
## how far the toes of a foot in a take bend up, its heel up by `pitch`, the place they bend at so high: straight as long as it is in the air, on the ground as much as the ground asks for
const TIP := Vector2(1.501, 1.156)                       # (the front end of a shoe's sole from there: how far on, how much lower)
static func bent(high: float, pitch: float) -> float: return maxf(pitch - maxf(asin(clampf(high / TIP.length(), 0.01, 0.999)) - atan2(TIP.y, TIP.x), 0.0), 0.0)
func _play(p: GiantPose, at: float) -> void:
	var c: Dictionary = clip.take; var nm: String = c.of; var from: float = c.get("from", 0.0); var r := row(nm, from + at * float(c.get("speed", 1.0)))
	if not c.has("_x"): c._x = Transform3D(Basis(Vector3.UP, c.get("yaw", 0.0)), c.get("at", Vector3.ZERO)) * stance(nm, c.get("zero", from)).affine_inverse() if not c.get("whole", false) else Transform3D()
	var X: Transform3D = c._x; var q := X.basis.get_rotation_quaternion()
	for b in GiantPose.N: p.L[b] = Quaternion.IDENTITY
	p.root = X * _v(r, 0)
	for i in TAKEN.size(): p.L[TAKEN[i]] = _q(r, 3 + i * 4)
	p.L[0] = q * p.L[0]
	for s in 2:
		var ft: int = GiantPose.LIMB[2 + s][2]; p.foot[s] = Transform3D(Basis(q * _q(r, 65 + s * 4)), X * _v(r, 59 + s * 3)); p.knee[s] = (q * _v(r, 73 + s * 3)).normalized()
		var pitch := asin(clampf(-(p.foot[s].basis.z).y, -1.0, 1.0)); p.L[ft + 1] = Quaternion(Vector3.RIGHT, -bent((p.foot[s] * ((who.rest[ft + 1] as Vector3) - (who.rest[ft] as Vector3))).y, pitch))
		var h: int = GiantPose.LIMB[s][2]; var ax := ((who.rest[h] as Vector3) - (who.rest[h - 2] as Vector3)).normalized(); p.L[h - 1] = Quaternion.IDENTITY.slerp(GiantPose.twist(p.L[h], ax), 0.55)   # (half of the hand's turn about itself is the forearm's)
		for i in 5:
			for j in 3: p.L[GiantPose.FINGER[s][i * 3 + j]] = Quaternion(who.curls[s][i], r[79 + s * 15 + i * 3 + j]) if j > 0 else Quaternion(who.hands[s][1], -r[127 + s * 5 + i]) * Quaternion(who.curls[s][i], r[79 + s * 15 + i * 3])
	p.solve(); _told(p, at)
	rig.flung = Vector2(r[137], r[138])
	for i in 16: rig.looks[i] = clampf(r[109 + i], 0.0, 1.2)
	if clip.has("open"):   # (she speaks: her lips are the line's)
		for i in [1, 2, 11, 12, 13]: rig.looks[i] = clampf(super_f(["", "open", "roar"][i] if i < 3 else FACES[i], at), 0.0, 1.2)
		rig.looks[3] *= 1.0 - 0.35 * clampf(rig.looks[1] * 2.0, 0.0, 1.0)
	var hd := p.G[GiantBones.B_HEAD]; head_at = p.P[GiantBones.B_HEAD] + hd * Vector3(0, 0.75, 2.0); var own := Vector3(tan(r[125]), tan(r[126]), 1.0).normalized(); var k: float = c.get("eyes", 1.0)
	if clip.has("look") and k > 0.0: var d := (hd.transposed() * (v3("look", at) - head_at)).normalized(); own = own.slerp(d, k * smoothstep(0.35, 0.72, d.z)).normalized()   # (what lies behind her she does not look at)
	_eyes(p, hd * own, 1.0)

## a hand told where to go while the rest of her goes on as the film has it
func _told(p: GiantPose, at: float) -> void:
	if not (clip.has("hand_l") or clip.has("hand_r")): return
	var ch := p.G[GiantBones.B_CHEST]; var d := {}; var much := [0.0, 0.0]; var own := p.L.duplicate()
	for s in 2:
		var nm := "hand_" + "lr"[s]; var side := 1.0 if s == 0 else -1.0; var o := hand(nm, at, 0.0); var h: int = GiantPose.LIMB[s][2]; var H: Array = who.hands[s]; var e := ch.transposed() * (p.P[h - 2] - (p.P[h - 3] + p.P[h]) * 0.5).normalized()
		var as_is := {"w": p.P[h], "room": true, "f": p.G[h] * (H[0] as Vector3), "p": p.G[h] * (H[1] as Vector3), "pole": Vector3(e.x * side, e.y, e.z)}
		for m: Array in o.mix:
			if (m[1] as Dictionary).has("at") or (m[1] as Dictionary).has("w"): much[s] += float(m[0])
			else: m[1] = as_is   # ({}: the film's own)
		for m: Array in o.get("late", []): if not ((m[1] as Dictionary).has("at") or (m[1] as Dictionary).has("w")): m[1] = as_is
		d[nm] = o
	p.hands(d)
	for s in 2:
		var k := smoothstep(0.0, 0.35, float(much[s])); var fk := smoothstep(0.0, 1.0, float(much[s])); var h: int = GiantPose.LIMB[s][2]; var cl: int = GiantBones.B_CLAVL if s == 0 else GiantBones.B_CLAVR
		for b: int in [cl, h - 3, h - 2, h - 1, h]: p.L[b] = (own[b] as Quaternion).slerp(p.L[b], k)
		for b: int in GiantPose.FINGER[s]: p.L[b] = (own[b] as Quaternion).slerp(p.L[b], fk)
	p.solve()

# ---------------- how she stands ----------------
const NARROW := 2.15                                      # (she was made with her feet as far apart as her pictures have them: so much nearer the middle each, when she stands at ease)
## a cut: her hair is another moment's
func play(c: Dictionary, at := 0.0, over_ := 0.0, drop := false) -> void:
	_walk(c); super(c, at, over_, drop)
	if over_ <= 0.0: rig.hang()
const TOES := 0.26                                        # (.. and with the tips of her shoes 7 degrees inward. As she stands in the pictures and the films they point 8 outward: so much each is turned about its ankle; `ahead`: where her knee goes)
func foot(s: int, at: float) -> Dictionary:
	var o := super(s, at); var far := Basis(Vector3.UP, o.yaw) * Vector3((-NARROW if s == 0 else NARROW) * super.f1("near", at, 1.0), 0, 0); var out := TOES if s == 0 else -TOES; var c := stood(s, o.at, o.yaw, 0.0, who)
	o.w = c + Basis(Vector3.UP, out) * ((o.w as Vector3) - c) + far; o.at = (o.at as Vector3) + far; o.ahead = o.yaw; o.yaw = float(o.yaw) + out; o.load = 0.5 + (0.5 if s == 0 else -0.5) * _borne(at); return o
## over which of her feet she is (1 her left, -1 her right, 0 between them): she goes over to the one that stays before the other is lifted, and is back between them a little after it is down.
## (By what a foot carries alone her hips sprang aside by a hand's breadth the moment it touched the ground, and her hair flew.)
const OVER := 0.62; const EARLY := 0.17                   # (how far over it; how many seconds before and after the step)
func _borne(at: float) -> float:
	var S: Array = clip.get("steps", []); if S.is_empty(): return 0.0
	var o := 0.0; var was: Array = [clip.stand[0][0], clip.stand[1][0]] if clip.has("stand") else [Vector3.ZERO, Vector3.ZERO]
	for q: Array in S:
		var far := (was[q[0]] as Vector3).distance_to(q[3]); was[q[0]] = q[3]; var half := (float(q[2]) - float(q[1])) * 0.5 + EARLY; var u := absf(at - (float(q[1]) + float(q[2])) * 0.5) / half
		if u < 1.0: o += (-1.0 if q[0] == 0 else 1.0) * (0.5 + 0.5 * cos(PI * u)) * lerpf(1.0, 0.5, smoothstep(8.0, 28.0, far))   # (walking on she goes less far aside than for one step)
	return clampf(o, -1.0, 1.0) * OVER
## her middle's way over a clip's steps, worked out once: halfway between her feet, but made even, so that she goes on at one pace while they go by turns, is on her way
## before the first is lifted and comes to rest after the last is down; and how low her legs let her be, a slow wave (taken as it came each step shook her head by three times her weight)
const TICK := 1.0 / 40.0; const PACE := 0.13              # (seconds: how finely it is worked out; how far it is made even)
var _t0 := 0.0; var _mid := PackedVector3Array(); var _yaw := PackedFloat32Array(); var _low := PackedFloat32Array()
func _walk(c: Dictionary) -> void:
	_mid.clear(); _yaw.clear(); _low.clear(); var S: Array = c.get("steps", [])
	if S.is_empty() or c.has("sit") or c.has("take"): return
	var was := clip; var on := _on; clip = c; _on = 0.0; var a := INF; var b := -INF
	for q: Array in S: a = minf(a, q[1]); b = maxf(b, q[2])
	_t0 = a - 0.8; var n := ceili((b + 0.8 - _t0) / TICK) + 1; var M: Array[Vector3] = []; var A := PackedFloat32Array(); var W: Array = []
	for i in n:
		var at := _t0 + i * TICK; var f := foot(0, at); var g := foot(1, at); M.push_back(((f.at as Vector3) + (g.at as Vector3)) * 0.5); W.push_back([f.w, g.w]); var y := lerp_angle(f.yaw, g.yaw, 0.5); A.push_back(y if i == 0 else A[i - 1] + wrapf(y - A[i - 1], -PI, PI))
	var bell := func(r: float) -> PackedFloat32Array:
		var o := PackedFloat32Array(); var k := ceili(r * 2.6 / TICK); var all := 0.0
		for i in range(-k, k + 1): o.push_back(exp(-0.5 * pow(i * TICK / r, 2.0))); all += o[-1]
		for i in o.size(): o[i] /= all
		return o
	var K: PackedFloat32Array = bell.call(PACE); var k2 := K.size() / 2; var L := PackedFloat32Array()
	for i in n:
		var m := Vector3.ZERO; var y := 0.0
		for j in K.size(): var q := clampi(i + j - k2, 0, n - 1); m += M[q] * K[j]; y += A[q] * K[j]
		_mid.push_back(m); _yaw.push_back(y); L.push_back(_lowest(m, y, _t0 + i * TICK, W[i]))
	var N := PackedFloat32Array(); var K2: PackedFloat32Array = bell.call(0.05); var k3 := K2.size() / 2
	for i in n:
		var o := 0.0
		for j in range(maxi(i - k3, 0), mini(i + k3, n - 1) + 1): o = minf(o, L[j])
		N.push_back(o)
	for i in n:
		var o := 0.0
		for j in K2.size(): o += N[clampi(i + j - k3, 0, n - 1)] * K2[j]
		_low.push_back(o)
	clip = was; _on = on
func _hips(at: float) -> Vector3: return v3("hips", at) + Vector3(_borne(at) * 1.7, 0, 0)
## how far her hips must sink for both her legs to reach the ground
func _lowest(mid: Vector3, yaw: float, at: float, W: Array) -> float:
	var B := Basis(Vector3.UP, yaw + f1("turn", at)); var hips := _hips(at); var H: Vector3 = who.rest[0]; var low := 0.0
	for s in 2:
		var j := mid + B * (H + hips + Vector3(who.hip.x if s == 0 else -who.hip.x, who.hip.y, who.hip.z)); var w: Vector3 = W[s]; low = minf(low, w.y + sqrt(maxf(who.reach * who.reach - Vector2(j.x - w.x, j.z - w.z).length_squared(), 4.0)) - j.y)
	return low
## standing and walking (GiantMoves has his: he goes from foot to foot like a tower)
func _stand(p: GiantPose, at: float, br: float) -> void:
	var F := [foot(0, at), foot(1, at)]; var g := v3("go", at); var a: Vector3 = F[0].at; var b: Vector3 = F[1].at; var mid := (a + b) * 0.5; var own := lerp_angle(F[0].yaw, F[1].yaw, 0.5); var low := 0.0; var W := [F[0].w, F[1].w]; var u := (at - _t0) / TICK
	if u >= 0.0 and u < _mid.size() - 1: var i := int(u); var k := u - i; mid = _mid[i].lerp(_mid[i + 1], k); own = lerpf(_yaw[i], _yaw[i + 1], k); low = minf(lerpf(_low[i], _low[i + 1], k), _lowest(mid, own, at, W) + 0.12)
	else: low = _lowest(mid, own, at, W)
	var yaw := own + f1("turn", at); var B := Basis(Vector3.UP, yaw); var over := _borne(at); var st := B.transposed() * (a - b); gait = clampf(st.z / 17.0, -1.2, 1.2) if absf(st.z) > 0.01 else 0.0
	var hips := _hips(at) + Vector3(0, low, 0); var lean := v3("lean", at) + Vector3(0.0, -gait * 0.10, over * 0.045) + jolt * 0.5; var back := v3("back", at) + Vector3(-0.016 * br, gait * 0.17, -over * 0.05) + jolt
	var knee := func(x: float, yy: float) -> Vector3: return Basis(Vector3.UP, yy - yaw) * Vector3(0.20 * x, 0.0, 1.0)
	p.body({"at": mid + g, "yaw": yaw, "hips": hips, "lean": lean, "back": back, "head": Vector3.ZERO, "foot_l": {"w": (F[0].w as Vector3) + g, "yaw": F[0].yaw - yaw, "pitch": F[0].pitch, "toe": F[0].toe, "knee": knee.call(1.0, F[0].ahead)}, "foot_r": {"w": (F[1].w as Vector3) + g, "yaw": F[1].yaw - yaw, "pitch": F[1].pitch, "toe": F[1].toe, "knee": knee.call(-1.0, F[1].ahead)}})

# ---------------- what lives in her between the words of a clip ----------------
# A clip of words says where she goes; that alone moves like a doll. Laid over every one of them: her weight goes from the one leg to the
# other and her hips and shoulders lean against each other; her chest comes a little after her hips, her head after that, a hand after
# its arm, by a bow and not straight; her eyes are there first; breath, fingers, lids, small doubts of her gaze. What holds a thing
# (`w`) stays exactly on it. A clip may say how much: life (0..1), weight ([[when, which leg: 1 her left, -1 her right], ...])
const LATE := {"back": 0.05, "head": 0.10}; const HAND_LATE := 0.075; const LOOK_LATE := 0.13   # (seconds after)
const FACES := ["worry", "open", "round", "smile", "blink", "wide", "grin", "cheek", "browup", "browdown", "sad", "press", "ee", "pout", "lids", "blinkL"]
const SHIFT := 4.7                                        # (how long she stands on a leg before the other has its turn)
var _life := 1.0; var _on := 0.0                          # (how much of it, and which leg carries her, now)
static func drift(at: float, k: float) -> float: return (sin(at * 0.83 + k * 1.7) + sin(at * 1.37 + k * 4.1) * 0.7 + sin(at * 2.11 + k * 2.3) * 0.4) / 2.1
static func chance(k: float) -> float: return fposmod(sin(k * 12.9898 + 4.137) * 43758.5453, 1.0)
## which leg carries her
func weight(at: float) -> float:
	if clip.has("weight"): return f1("weight", at)
	var c := (at + 1.9) / SHIFT; var i := floorf(c); var u := smoothstep(0.0, 0.30, c - i); var s0 := (1.0 if int(i) % 2 == 0 else -1.0) * (0.45 + 0.40 * chance(i)); var s1 := (1.0 if int(i + 1.0) % 2 == 0 else -1.0) * (0.45 + 0.40 * chance(i + 1.0)); return lerpf(s0, s1, u)
## how still her feet are: no weight is shifted on a foot that is in the air
func _still(at: float) -> float:
	var k := 1.0
	for q: Array in clip.get("steps", []): var far := maxf(float(q[1]) - at, at - float(q[2])); k = minf(k, smoothstep(0.02, 0.55, far))
	return k
func v3(nm: String, at: float) -> Vector3:
	var v := super(nm, at - float(LATE.get(nm, 0.0)))
	match nm:
		"hips": v += Vector3(_on * 0.80, -absf(_on) * 0.05, drift(at, 1.0) * 0.10) * (1.0 if not clip.has("sit") else 0.0)
		"lean": v += Vector3(drift(at, 3.0) * 0.007, _on * 0.030, _on * 0.050)
		"back": v += Vector3(drift(at, 5.0) * 0.010, -_on * 0.035 + drift(at, 6.0) * 0.012, -_on * 0.074 + drift(at, 7.0) * 0.006)
		"head": v += Vector3(drift(at * 1.2, 8.0) * 0.016, drift(at, 9.0) * 0.022, _on * 0.022 + drift(at, 10.0) * 0.016) * _life + Vector3(0.045, 0.0, 0.0) * super_f("beat", at)
	return v
func super_f(nm: String, at: float) -> float: return super.f1(nm, at)
## a hand: where it goes, by a bow; and what it does there a little after
func hand(nm: String, at: float, swing: float) -> Dictionary:
	var o := super(nm, at, swing); var K: Array = clip.get(nm, [])
	if K.is_empty(): o.mix = [[1.0, GiantTale.EASE]]; return o
	for m: Array in o.mix: if not ((m[1] as Dictionary).has("at") or (m[1] as Dictionary).has("w") or (m[1] as Dictionary).has("f")): m[1] = GiantTale.EASE.merged(m[1], true)   # (an arm that hangs: the palm to her side)
	var M: Array = o.mix; var most: Array = [[0.0, {}], [0.0, {}]]
	for m: Array in M:
		if float(m[0]) > float(most[0][0]): most[1] = most[0]; most[0] = m
		elif float(m[0]) > float(most[1][0]): most[1] = m
	var a: Dictionary = most[0][1]; var b: Dictionary = most[1][1]
	if not a.has("w") and not b.has("w"):
		var k := 4.0 * clampf(most[0][0], 0.0, 1.0) * clampf(most[1][0], 0.0, 1.0); var far: float = ((a.at as Vector3) - (b.at as Vector3)).length() if a.has("at") and b.has("at") else 9.0
		if k > 0.001: o.off = Vector3(0.7, -0.1, 0.6) * minf(far * 0.16, 1.7) * k
		o.late = super(nm, at - HAND_LATE, swing).mix
	return o
func pose(at: float) -> void:
	rig.flung = Vector2.ZERO
	if not clip.has("take"):
		_life = super.f1("life", at, 1.0); _on = weight(at) * _life * _still(at) if not clip.has("sit") else 0.0
		rig.pose.lift = 0.020 * sin(at * TAU * (0.27 + 0.10 * clampf(super.f1("breath", at, 1.0) - 1.0, 0.0, 2.0)) - 0.4) * super.f1("breath", at, 1.0) * _life; super(at)
		if _over > 0.0 and _since < _over: for i in range(6, 16): rig.looks[i] = lerpf(_faces[i] if i < _faces.size() else 0.0, rig.looks[i], smoothstep(0.0, 1.0, _since / _over))
		return
	rig.pose.lift = 0.0
	var p := rig.pose; _play(p, at)
	if _over > 0.0 and _since < _over:
		var k := smoothstep(0.0, 1.0, _since / _over); p.mix(_from, p, k); p.solve()
		for i in rig.looks.size(): rig.looks[i] = lerpf(_faces[i] if i < _faces.size() else 0.0, rig.looks[i], k)
## her hands' fingers, her head and her face, once her body stands
func _rest(p: GiantPose, at: float, trem: float) -> void:
	super(p, at, trem)
	for s in 2:   # (at ease each finger is a little more bent than the one before it, and none keeps quite still)
		var h := hand("hand_" + "lr"[s], at - HAND_LATE, 0.0); var held := 0.0; var told := 0.0
		for m: Array in h.mix: var q: Dictionary = m[1]; var k := clampf(float(m[0]), 0.0, 1.0); told += k * float(q.get("easy", 0.0)); held += k * (1.0 if q.has("w") or q.has("as") else clampf(q.get("fist", 0.0) * 2.2 - 0.35, 0.0, 1.0))
		var ease := (1.0 - clampf(held, 0.0, 1.0)) * _life; var lax := ease * (1.0 - clampf(told, 0.0, 1.0))   # (the easy hand of the pictures hangs so already)
		for i in range(1, 5):
			for j in 3: var b: int = GiantPose.FINGER[s][i * 3 + j]; p.L[b] = p.L[b] * Quaternion(who.curls[s][i], [0.16, 0.24, 0.31, 0.36][i - 1] * [0.75, 1.15, 0.80][j] * lax + 0.045 * drift(at * 1.1, s * 5.0 + i * 1.3 + j * 0.2) * ease)
		var tb: int = GiantPose.FINGER[s][1]; p.L[tb] = p.L[tb] * Quaternion(who.curls[s][0], 0.16 * lax + 0.03 * drift(at, s * 7.0) * ease)
	_face(at)
## all of her face: what the clip says, and what goes with it
func _face(at: float) -> void:
	var f := rig.looks; var smile := f[3]; var wide := f[5]; var worry := f[0]
	for i in range(6, 16): f[i] = clampf(super.f1(FACES[i], at), 0.0, 1.2)
	f[3] = clampf(smile + 0.035 * drift(at * 0.9, 21.0) * minf(smile * 3.0, 1.0), 0.0, 1.2); f[7] = maxf(f[7], smile * 0.55); f[8] = maxf(f[8], wide * 0.30 + 0.05 + 0.05 * drift(at * 0.8, 22.0) + 0.28 * super.f1("beat", at) * (1.0 - worry)); f[10] = maxf(f[10], worry * 0.45)
	if not clip.has("lids"):   # (a lid goes with the eye that looks down)
		var hd := rig.pose.L[GiantBones.B_EYEL]; var d := hd * (who.gaze[0] as Vector3).normalized(); f[14] = clampf(-d.y * 1.7, 0.0, 0.8)
func _blink(at: float) -> float:   # (now and then, never by the clock; at times twice)
	var o := 0.0; var c := floorf(at / 3.4)
	for i in 2: var k := c - i; var t0 := k * 3.4 + 0.5 + 2.5 * chance(k); o = maxf(o, _shut(at - t0)); if chance(k + 0.5) < 0.22: o = maxf(o, _shut(at - t0 - 0.34))
	return o
static func _shut(x: float) -> float: return smoothstep(0.0, 0.075, x) * (1.0 - smoothstep(0.10, 0.25, x))
## her head after her eyes; and those never quite still on what they look at
func _head(p: GiantPose, at: float, trem: float) -> void:
	if not clip.has("look"): super(p, at, trem); return
	var own := v3("head", at) + Vector3(sin(clock * 57.0), sin(clock * 49.0 + 1.0), sin(clock * 43.0 + 2.0)) * 0.006 * trem; var ch := p.G[GiantBones.B_CHEST]; head_at = p.P[GiantBones.B_HEAD] + p.G[GiantBones.B_HEAD] * Vector3(0, 0.75, 2.0); var part := f1("eyes", at, 0.22)
	var d := (ch.transposed() * (super.v3("look", at - LOOK_LATE) - head_at)).normalized(); var yw := clampf(atan2(d.x, d.z), -1.25, 1.25); var pt := clampf(-asin(clampf(d.y, -1.0, 1.0)), -0.75, 0.80)
	p.nod(own + Vector3(pt * (1.0 - part), yw * (1.0 - part), -0.10 * yw * (1.0 - part))); p.chain([GiantBones.B_NECK, GiantBones.B_NECK2, GiantBones.B_HEAD])
	var to := super.v3("look", at); var c := at / 0.85; var i := floorf(c); var hop := smoothstep(0.0, 0.05, c - i); var a := Vector3(chance(i) - 0.5, chance(i + 0.3) - 0.5, 0.0); var b := Vector3(chance(i - 1.0) - 0.5, chance(i - 0.7) - 0.5, 0.0); _eyes(p, Vector3.ZERO, 1.0, to + p.G[GiantBones.B_HEAD] * b.lerp(a, hop) * head_at.distance_to(to) * 0.030 * _life)
