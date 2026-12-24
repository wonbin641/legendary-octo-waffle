class_name GiantMoves
extends RefCounted
## How the giant moves. A clip is a handful of tracks in plain words, each a list of [time, value, how it comes there]
## (0 smoothly on through it, 1 it stops there, 2 as a blow: ever faster, and dead still; 3 quick at first, then settling), and the
## steps he takes; everything else follows from those: where his hips are between his feet, how his weight goes over the foot
## he stands on, heel and toe, his arms' swing, his breath, his eyes on what he looks at.
##   stand: [[place, yaw], [place, yaw]]: where he stands at first (left foot, right: the same place for both is standing straight)
##   steps: [side (0 left), lifted, down, place, yaw, how high, {via: [[time, where the ankle is, its pitch], ...], hard, blow (it comes down as one)}]
##   turn, hips, lean, back, head: beside what the feet give; hand_l, hand_r: as GiantPose.hands has them
##   sit: {at, yaw, foot_l, foot_r}: instead of standing, his feet as GiantPose.body has them, his middle by `hips` alone
##   look: the place he looks at (head and eyes), eyes: how much of it is left to the eyes alone
##   rage, open, roar, smile, blink, wide: his face; trem: how he shakes; breath: how deep he breathes (1); glow, flash
##   go: how far all of him has been carried from there, feet and all (the fight's lightning charge)
## A leg that is gone from the knee down (GiantPose.gone) stands and steps on that knee. In the fight his arms may be up before
## him whatever else he does (guard), a blow jolts him (jolt), and one clip goes over into the next (play's `over`)

const LOOKS := ["rage", "open", "roar", "smile", "blink", "wide"]
const REACH := 20.9                          # (hip to ankle, a leg nearly straight)
const THIGH := 10.25; const KNEES := Vector3(3.5, 1.75, 1.0)   # (hip to knee; where a left knee is that he stands on, from the middle of him)
## his arms crossed before him, as in the owner's film of it (the left one in front): wrists crossed under his chin, fists before his mouth, elbows down
const CROSS_L := {"at": Vector3(-0.85, 1.25, 7.9), "pole": Vector3(0.62, -0.78, 0.10), "f": Vector3(-0.66, 0.72, 0.18), "p": Vector3(0.10, -0.05, -1.0), "fist": 1.0, "up": 0.16}
const CROSS_R := {"at": Vector3(-0.85, 0.85, 6.3), "pole": Vector3(0.62, -0.78, 0.10), "f": Vector3(-0.66, 0.72, 0.18), "p": Vector3(0.10, -0.05, -1.0), "fist": 1.0, "up": 0.16}
var rig: GiantArt.Rig; var clip := {}; var t := 0.0; var falls: Array = []   # falls: the feet that came down just now, {side, at, hard}
var clock := 0.0; var gait := 0.0; var head_at := Vector3.ZERO; var fists: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _phase := 0.0
var guard := 0.0; var jolt := Vector3.ZERO; var watch := Vector3.INF      # (watch: whom he looks at when the clip does not say)
var _from: GiantPose = null; var _faces := PackedFloat32Array(); var _over := 0.0; var _since := 0.0; var _drop := false

func _init(r: GiantArt.Rig) -> void: rig = r

# ---------------- the tracks ----------------
## what a track says at a time, as how much of which of its values: [[how much, value], ...]
static func weigh(K: Array, at: float) -> Array:
	var n := K.size()
	if n == 0: return []
	if at <= float(K[0][0]) or n == 1: return [[1.0, K[0][1]]]
	if at >= float(K[n - 1][0]): return [[1.0, K[n - 1][1]]]
	var i := 0
	while float(K[i + 1][0]) < at: i += 1
	var a: Array = K[i]; var b: Array = K[i + 1]; var h: float = float(b[0]) - float(a[0]); var u := (at - float(a[0])) / maxf(h, 0.0001); var ea: int = a[2] if a.size() > 2 else 0; var eb: int = b[2] if b.size() > 2 else 0
	if typeof(a[1]) == typeof(b[1]) and a[1] == b[1]: return [[1.0, a[1]]]
	if eb == 2: var k := pow(u, 2.3); return [[1.0 - k, a[1]], [k, b[1]]]
	if eb == 3: var k := 1.0 - pow(1.0 - u, 2.6); return [[1.0 - k, a[1]], [k, b[1]]]
	var u2 := u * u; var u3 := u2 * u; var wa := 2.0 * u3 - 3.0 * u2 + 1.0; var wb := 1.0 - wa; var out := []
	if ea == 0 and i > 0 and not _same(K[i - 1][1], a[1]): var m := (u3 - 2.0 * u2 + u) * h / (float(b[0]) - float(K[i - 1][0])); wb += m; out.push_back([-m, K[i - 1][1]])
	if eb == 0 and i + 2 < n and not _same(K[i + 2][1], b[1]): var m := (u3 - u2) * h / (float(K[i + 2][0]) - float(a[0])); wa -= m; out.push_back([m, K[i + 2][1]])
	out.push_front([wb, b[1]]); out.push_front([wa, a[1]]); return out
static func _same(a: Variant, b: Variant) -> bool: return typeof(a) == typeof(b) and a == b
func f1(nm: String, at: float, or_ := 0.0) -> float:
	if not clip.has(nm): return or_
	var s := 0.0
	for w: Array in weigh(clip[nm], at): s += float(w[0]) * float(w[1])
	return s
func v3(nm: String, at: float) -> Vector3:
	if not clip.has(nm): return Vector3.ZERO
	var s := Vector3.ZERO
	for w: Array in weigh(clip[nm], at): s += (w[1] as Vector3) * float(w[0])
	return s
func hand(nm: String, at: float, swing: float) -> Dictionary:
	var K: Array = clip.get(nm, []); var M := weigh(K, at) if not K.is_empty() else [[1.0, {}]]; var out := []
	for m: Array in M:
		var h: Dictionary = m[1]
		if not (h.has("at") or h.has("w")): h = h.duplicate(); h.swing = float(h.get("swing", 0.0)) + swing
		out.push_back([m[0], h])
	return {"mix": out}

# ---------------- his feet ----------------
static func _ankle(s: int) -> Vector3: return GiantBones.REST[GiantPose.LIMB[2 + s][2]]
## the ankle for a foot standing at a place, its heel up by p (on its ball) or its toes up (p < 0: on its heel)
static func stood(s: int, at: Vector3, yaw: float, p: float) -> Vector3:
	var x := 1.0 if s == 0 else -1.0; var a := _ankle(s); var piv := Vector3(3.95 * x, 0.35, 5.6) if p > 0.0 else Vector3(3.3 * x, 0.2, 0.1); return at + Basis(Vector3.UP, yaw) * (piv + Basis(Vector3.RIGHT, p) * (a - piv))
## a foot at a time: where it is, how it is turned, how much of him it carries
func foot(s: int, at: float) -> Dictionary:
	if rig.pose.gone[2 + s]: return _on_knee(s, at)
	var from: Array = clip.stand[s] if clip.has("stand") else [Vector3.ZERO, 0.0]; var p0: Vector3 = from[0]; var y0: float = from[1]; var next: Array = []; var last := -10.0; var flat := false
	for q: Array in clip.get("steps", []):
		if q[0] != s: continue
		if at >= float(q[2]): p0 = q[3]; y0 = q[4]; last = q[2]; flat = (q[6] as Dictionary).get("blow", false) if q.size() > 6 else false
		else: next = q; break
	var o := {"at": p0, "yaw": y0, "pitch": 0.0, "roll": 0.0, "up": 0.0, "load": 1.0, "toe": 0.0}
	var since := at - last   # (just down: from its heel onto its sole)
	if since < 0.16 and last > -5.0 and not flat: o.pitch = -0.26 * (1.0 - since / 0.16) * (1.0 - since / 0.16)
	if not next.is_empty():
		var d := float(next[2]) - float(next[1]); var to: Vector3 = next[3]; var far := (to - p0).length(); var heel := clampf(far / 26.0, 0.12, 0.62); var before := float(next[1]) - at
		if before > 0.0: var k := smoothstep(0.30 * d + 0.12, 0.0, before); o.pitch = maxf(o.pitch, 0.0) + heel * k; o.load = 1.0 - 0.45 * k
		else:
			var u := -before / d; var ex: Dictionary = next[6] if next.size() > 6 else {}; o.load = 0.0
			if ex.has("via"):   # (a kick: the ankle through the places it is told)
				var K := [[float(next[1]), stood(s, p0, y0, heel)]]; var Q := [[float(next[1]), heel]]
				for v: Array in ex.via: K.push_back([v[0], v[1], v[3] if v.size() > 3 else 0]); Q.push_back([v[0], v[2], v[3] if v.size() > 3 else 0])
				var bl: bool = ex.get("blow", false); K.push_back([float(next[2]), stood(s, to, next[4], 0.0 if bl else -0.2), 2 if bl else 0]); Q.push_back([float(next[2]), 0.0 if bl else -0.2, 2 if bl else 0]); var w := Vector3.ZERO; var pi_ := 0.0
				for m: Array in weigh(K, at): w += (m[1] as Vector3) * float(m[0])
				for m: Array in weigh(Q, at): pi_ += float(m[1]) * float(m[0])
				o.yaw = lerp_angle(y0, next[4], smoothstep(0.0, 1.0, u)); o.at = p0.lerp(to, smoothstep(0.0, 1.0, u)); o.pitch = pi_; o.toe = -0.1; o.w = w; o.free = true; return o
			var k := u * u * (3.0 - 2.0 * u); k = lerpf(k, u, 0.25); var hi: float = next[5] if next.size() > 5 else 2.4; o.up = hi * pow(sin(PI * pow(u, 0.86)), 0.9); o.at = p0.lerp(to, k); o.yaw = lerp_angle(y0, next[4], k)
			o.pitch = lerpf(heel, -0.26, smoothstep(0.05, 0.92, u)) + heel * 0.55 * sin(PI * minf(u * 1.7, 1.0)); o.toe = o.pitch * (1.0 - u) if o.pitch > 0.0 else 0.0
			o.w = stood(s, o.at, o.yaw, o.pitch) + Vector3(0, o.up, 0); return o
	o.w = stood(s, o.at, o.yaw, o.pitch); o.toe = maxf(o.pitch, 0.0); return o
## the same for a leg that ends at the knee: dragged along, or lifted a little and set down
func _on_knee(s: int, at: float) -> Dictionary:
	var from: Array = clip.stand[s] if clip.has("stand") else [Vector3.ZERO, 0.0]; var o := {"at": from[0], "yaw": from[1], "pitch": 0.0, "toe": 0.0, "up": 0.0, "load": 1.0, "knee": true}
	for q: Array in clip.get("steps", []):
		if q[0] != s: continue
		if at >= float(q[2]): o.at = q[3]; o.yaw = q[4]; continue
		if at > float(q[1]): var u := (at - float(q[1])) / (float(q[2]) - float(q[1])); var k := u * u * (3.0 - 2.0 * u); o.at = (o.at as Vector3).lerp(q[3], k); o.yaw = lerp_angle(o.yaw, q[4], k); o.up = minf(float(q[5]) if q.size() > 5 else 1.2, 1.6) * sin(PI * u); o.load = 0.35
		break
	o.w = (o.at as Vector3) + Basis(Vector3.UP, o.yaw) * Vector3(KNEES.x if s == 0 else -KNEES.x, KNEES.y, KNEES.z) + Vector3(0, o.up, 0); return o
## where his feet (or his knees) are now, for the clip that comes after this one
func stands() -> Array:
	var g := v3("go", t); var a := foot(0, t); var b := foot(1, t); return [[(a.at as Vector3) + g, a.yaw], [(b.at as Vector3) + g, b.yaw]]

# ---------------- once a frame ----------------
func play(c: Dictionary, at := 0.0, over := 0.0, drop := false) -> void:   # (over: in how many seconds he goes over into it from how he stands; drop: he falls into it)
	_over = over; _since = 0.0; _drop = drop
	if over > 0.0: _from = rig.pose.copy(); _faces = rig.looks.duplicate()
	clip = c; t = at - 0.0001; falls.clear(); pose(at)
func step(dt: float) -> void:
	var was := t; t += dt; clock += dt; _since += dt; falls.clear()
	for q: Array in clip.get("steps", []):
		if float(q[2]) > was and float(q[2]) <= t: var ex: Dictionary = q[6] if q.size() > 6 else {}; var x := 1.0 if q[0] == 0 else -1.0; falls.push_back({"side": q[0], "at": (q[3] as Vector3) + v3("go", t) + Basis(Vector3.UP, q[4]) * Vector3(3.8 * x, 0, 0.8 if rig.pose.gone[2 + q[0]] else 2.5), "hard": ex.get("hard", 1.0)})
	pose(t)
func pose(at: float) -> void:
	var p := rig.pose; var trem := f1("trem", at); var deep := f1("breath", at, 1.0); _phase = at * TAU * (0.27 + 0.10 * clampf(deep - 1.0, 0.0, 2.0)); var br := sin(_phase) * deep
	if clip.has("sit"):
		gait = 0.0; var d: Dictionary = (clip.sit as Dictionary).duplicate(); d.yaw = float(d.get("yaw", 0.0)) + f1("turn", at); d.hips = v3("hips", at); d.lean = v3("lean", at); d.back = v3("back", at) + Vector3(-0.016 * br, 0, 0); p.body(d)
	else: _stand(p, at, br)
	_rest(p, at, trem)
	if _over > 0.0 and _since < _over:   # (still on his way over from the clip before)
		var k := smoothstep(0.0, 1.0, _since / _over) if not _drop else (_since / _over) ** 2; p.mix(_from, p, k); p.solve()
		for i in 6: rig.looks[i] = lerpf(_faces[i], rig.looks[i], k)
	fists = [p.P[GiantBones.B_HANDL] + p.G[GiantBones.B_HANDL] * GiantBones.HAND_L[0] * 2.4, p.P[GiantBones.B_HANDR] + p.G[GiantBones.B_HANDR] * GiantBones.HAND_R[0] * 2.4]
## standing and walking: his middle between his feet, over the one that carries him, as low as his legs need
func _stand(p: GiantPose, at: float, br: float) -> void:
	var F := [foot(0, at), foot(1, at)]; var g := v3("go", at)
	if g != Vector3.ZERO: for f: Dictionary in F: f.at = (f.at as Vector3) + g; f.w = (f.w as Vector3) + g
	if F[0].has("knee") or F[1].has("knee"): _kneel(p, F, at, br); return
	var a: Vector3 = F[0].at; var b: Vector3 = F[1].at; var yaw := lerp_angle(F[0].yaw, F[1].yaw, 0.5) + f1("turn", at); var B := Basis(Vector3.UP, yaw)
	var ll: float = F[0].load; var lr: float = F[1].load; var over := (ll - lr) / maxf(ll + lr, 0.2); var mid := (a + b) * 0.5; var st := B.transposed() * (a - b); gait = lerpf(gait, clampf(st.z / 17.0, -1.2, 1.2), 1.0) if absf(st.z) > 0.01 else 0.0
	var hips := v3("hips", at) + Vector3(over * 1.7, 0, 0); var lean := v3("lean", at) + Vector3(0.0, -gait * 0.12, over * 0.045) + jolt * 0.5 + Vector3(0.05 * guard, 0, 0); var back := v3("back", at) + Vector3(-0.016 * br, gait * 0.20, -over * 0.05) + jolt + Vector3(0.13 * guard, 0, 0)
	var H: Vector3 = GiantBones.REST[0]; var low := 0.0
	for s in 2:
		if F[s].has("free"): continue
		var x := 2.40 if s == 0 else -2.40; var j := mid + B * (H + hips + Vector3(x, 0.0, 0.0)); var w: Vector3 = F[s].w; var flat := Vector2(j.x - w.x, j.z - w.z).length(); var most := w.y + sqrt(maxf(REACH * REACH - flat * flat, 4.0)); low = minf(low, most - j.y)
	hips.y += low; var knee := func(x: float, yy: float) -> Vector3: return Basis(Vector3.UP, yy - yaw) * Vector3(0.20 * x, 0.0, 1.0)
	p.body({"at": mid, "yaw": yaw, "hips": hips, "lean": lean, "back": back, "head": Vector3.ZERO, "foot_l": {"w": F[0].w, "yaw": F[0].yaw - yaw, "pitch": F[0].pitch, "toe": F[0].toe, "knee": knee.call(1.0, F[0].yaw)}, "foot_r": {"w": F[1].w, "yaw": F[1].yaw - yaw, "pitch": F[1].pitch, "toe": F[1].toe, "knee": knee.call(-1.0, F[1].yaw)}})
## on one knee or on both: his middle over the knee that carries him, the foot that is left before him, its knee up
func _kneel(p: GiantPose, F: Array, at: float, br: float) -> void:
	var both: bool = F[0].has("knee") and F[1].has("knee"); var k := 0 if F[0].has("knee") else 1; var a: Vector3 = F[0].at; var b: Vector3 = F[1].at; var yaw := lerp_angle(F[0].yaw, F[1].yaw, 0.5) + f1("turn", at); var B := Basis(Vector3.UP, yaw)
	var mid := (a + b) * 0.5 if both else (F[k].at as Vector3).lerp(F[1 - k].at, 0.12); var H: Vector3 = GiantBones.REST[0]; var hips := v3("hips", at); var low := 0.0
	for s in 2:
		var x := 2.40 if s == 0 else -2.40; var j := mid + B * (H + hips + Vector3(x, -0.17, 1.63)); var w: Vector3 = F[s].w; var most := w.y + sqrt(maxf((THIGH * THIGH if F[s].has("knee") else REACH * REACH) - Vector2(j.x - w.x, j.z - w.z).length_squared(), 4.0)); low = minf(low, most - j.y)
	hips.y += low; gait = 0.0; var foot_ := {}; var side := 0.0 if both else (1.0 if k == 0 else -1.0)
	for s in 2: var x := 1.0 if s == 0 else -1.0; foot_[s] = {"w": F[s].w, "yaw": F[s].yaw - yaw, "pitch": F[s].pitch, "toe": F[s].toe, "knee": Basis(Vector3.UP, F[s].yaw - yaw) * Vector3(0.10 * x, 0.0, 1.0) if F[s].has("knee") else Basis(Vector3.UP, F[s].yaw - yaw) * Vector3(0.22 * x, 0.45, 1.0)}
	p.body({"at": mid, "yaw": yaw, "hips": hips, "lean": v3("lean", at) + jolt * 0.5 + Vector3(0.04 * guard, 0, -0.05 * side), "back": v3("back", at) + Vector3(-0.016 * br, 0, 0.06 * side) + jolt + Vector3(0.13 * guard, 0, 0), "head": Vector3.ZERO, "foot_l": foot_[0], "foot_r": foot_[1]})
## his hands, his head and his face
func _rest(p: GiantPose, at: float, trem: float) -> void:
	var hl := hand("hand_l", at, -gait * 0.42); var hr := hand("hand_r", at, gait * 0.42)
	if trem > 0.001:
		for q: Array in [[hl, 0.0], [hr, 3.0]]: var j := Vector3(sin(clock * 61.0 + float(q[1])), sin(clock * 53.0 + 1.0 + float(q[1])), sin(clock * 47.0 + 2.0)) * 0.13 * trem; q[0].mix = _shaken(q[0].mix, j)
	if guard > 0.001:   # (his arms up before him; one of them alone lies across him)
		for q: Array in [[hl, CROSS_L, 0], [hr, CROSS_R, 1]]:
			var M: Array = []; var far: bool = rig.pose.gone[1 - int(q[2])]; var h: Dictionary = q[1]
			if far: h = h.duplicate(); h.at = (h.at as Vector3) + Vector3(-1.6, -1.3, 0.3)
			for m: Array in q[0].mix: M.push_back([float(m[0]) * (1.0 - guard), m[1]])
			M.push_back([guard, h]); q[0].mix = M
	p.hands({"hand_l": hl, "hand_r": hr}); _head(p, at, trem)
	for i in 6: rig.looks[i] = clampf(f1(LOOKS[i], at), 0.0, 1.2)
	if not clip.has("blink"): rig.looks[4] = _blink(at)
	var jaw := rig.looks[1]
	if jaw > 0.0: p.L[GiantBones.B_JAW] = Quaternion(GiantBones.JAW_AXIS, GiantBones.JAW_OPEN * jaw)
	rig.glow = f1("glow", at); rig.flash = f1("flash", at)
static func _shaken(M: Array, j: Vector3) -> Array:
	var out := []
	for m: Array in M:
		var h: Dictionary = (m[1] as Dictionary).duplicate()
		if h.has("at"): h.at = (h.at as Vector3) + j
		elif h.has("w"): h.w = (h.w as Vector3) + j
		else: h.swing = float(h.get("swing", 0.0)) + j.x * 0.06
		out.push_back([m[0], h])
	return out
func _blink(at: float) -> float:
	var k := fposmod(at + 1.3, 3.7); return smoothstep(0.0, 0.06, k) * (1.0 - smoothstep(0.10, 0.20, k)) if k < 0.2 else 0.0
## his head and his eyes on what he looks at
func _head(p: GiantPose, at: float, trem: float) -> void:
	var own := v3("head", at) + jolt * 0.6 + Vector3(0.05 * guard, 0, 0) + Vector3(sin(clock * 57.0), sin(clock * 49.0 + 1.0), sin(clock * 43.0 + 2.0)) * 0.006 * trem; var ch := p.G[GiantBones.B_CHEST]; head_at = p.P[GiantBones.B_HEAD] + p.G[GiantBones.B_HEAD] * Vector3(0, 2.2, 2.0)
	if not clip.has("look") and watch == Vector3.INF:
		p.nod(own); p.chain([GiantBones.B_NECK, GiantBones.B_NECK2, GiantBones.B_HEAD]); _eyes(p, p.G[GiantBones.B_HEAD] * Vector3(0, -0.12, 1), 1.0); return
	var to := v3("look", at) if clip.has("look") else watch; var part := f1("eyes", at, 0.22); var d := (ch.transposed() * (to - head_at)).normalized(); var yw := clampf(atan2(d.x, d.z), -1.25, 1.25); var pt := clampf(-asin(clampf(d.y, -1.0, 1.0)), -0.75, 0.80)
	p.nod(own + Vector3(pt * (1.0 - part), yw * (1.0 - part), 0.0)); p.chain([GiantBones.B_NECK, GiantBones.B_NECK2, GiantBones.B_HEAD]); _eyes(p, Vector3.ZERO, 1.0, to)
func _eyes(p: GiantPose, d: Vector3, k: float, to := Vector3.INF) -> void:
	var hd := p.G[GiantBones.B_HEAD]
	for i in 2:
		var b: int = GiantBones.B_EYEL + i; var v := d if to == Vector3.INF else to - (p.P[GiantBones.B_HEAD] + hd * ((GiantBones.REST[b] as Vector3) - (GiantBones.REST[GiantBones.B_HEAD] as Vector3))); var h := (hd.transposed() * v).normalized(); var a := acos(clampf(h.z, -1.0, 1.0)); var most := 0.56
		if a > most: var s := Vector2(h.x, h.y).normalized() * sin(most); h = Vector3(s.x, s.y, cos(most))
		p.L[b] = Quaternion.IDENTITY.slerp(Quaternion((GiantBones.GAZE[i] as Vector3).normalized(), h.normalized()), k)
