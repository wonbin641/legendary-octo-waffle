class_name GiantBlows
extends RefCounted
## The blows of the giant of lightning ((다음 버전), GiantBoss). Each is made for the moment: from how he stands and where it is to
## land, a clip for GiantMoves, what is told of it on the floor (GiantStorm's marks, there from its first instant to its strike) and
## what happens at its moments (GiantMind._do). A blow is {nm, clip, dur, ev: [[time, what, ...]], arms (till when his arms are taken
## up with it), marks (gone if it is broken off), aim (what he looks at), till when}; nothing ({}) if he cannot reach there from where he is.

const HANG := {"fist": 0.75}
const UP_ := {"at": Vector3(7.4, 6.6, -1.2), "pole": Vector3(1.0, 0.05, -0.10), "f": Vector3(-0.40, 0.80, -0.40), "p": Vector3(-0.35, 0.25, 0.92), "fist": 1.0, "up": 0.5}   # (a fist over his head: the ceiling is no higher)
const AWAY := {"at": Vector3(9.8, -5.0, -2.5), "pole": Vector3(0.6, -0.2, -1.0), "f": Vector3(0, -0.5, 0.85), "p": Vector3(-0.95, 0, 0), "fist": 1.0}
const CALL := {"at": Vector3(8.0, 6.8, 2.6), "pole": Vector3(1.0, -0.1, -0.3), "f": Vector3(-0.10, 1.0, 0.15), "p": Vector3(-0.30, 0.05, 0.95), "fist": 0.12, "spread": 0.6, "up": 0.45}
const HOLD_IT := {"at": Vector3(-3.6, -1.6, 7.6), "pole": Vector3(0.8, -0.6, 0.1), "f": Vector3(-0.95, 0.10, 0.10), "p": Vector3(0.0, 0.1, -1.0), "fist": 0.55, "up": 0.1}   # (his hand on what is left of the other arm)
const STILL := Vector3(0, -0.6, 0)            # his hips as he only stands there
const ARM := 13.3                             # from a shoulder to a wrist, the arm nearly straight
const STOOP := [[Vector3(0, -11.0, -2.0), 0.95, 0.95], [Vector3(0, -3.2, -0.6), 0.95, 0.95]]   # bent as low as he goes, on his feet and on a knee: hips, pelvis, back
const DROP := 0.17                            # a fist comes down in this long
const WAY := Vector3(5.2, 3.0, 5.0)           # the charge's way on the floor: so far to either side, from so far before where he sets off to so far past where he stops
static var _at: Array = []                    # where his shoulders are as he bends, by how he stands (his legs that are gone: 1 left, 2 right): eleven times [left, right], from his place
var b: GiantBoss
func _init(boss: GiantBoss) -> void: b = boss

# ---------------- how low he has to bend ----------------
static func measure() -> void:
	if not _at.is_empty(): return
	for st in 4:
		var m := GiantMoves.new(GiantArt.Rig.new()); m.rig.pose.gone[2] = st & 1 != 0; m.rig.pose.gone[3] = st & 2 != 0; var S: Array = STOOP[0 if st == 0 else 1]; var row := []
		for i in 11:
			var k := i * 0.1; m.clip = {"stand": [[Vector3(0, 0, 8.0 if st == 2 else 0.0), 0.0], [Vector3(0, 0, 8.0 if st == 1 else 0.0), 0.0]], "hips": [[0, (S[0] as Vector3) * k]], "lean": [[0, Vector3(S[1] * k, 0, 0)]], "back": [[0, Vector3(S[2] * k, 0, 0)]]}
			m.pose(0.0); row.push_back([m.rig.pose.P[GiantBones.B_UAL], m.rig.pose.P[GiantBones.B_UAR]])
		_at.push_back(row)
## how far down he has to bend (0..1) for his wrists to come to w (a side's each), turned to yaw at a place; below 0: he does not get there
func bend(sides: Array, w: Array, at: Vector3, yaw: float) -> float:
	var B := Basis(Vector3.UP, yaw).transposed(); var row: Array = _at[b.legs()]
	for i in 11:
		var ok := true
		for q in sides.size(): ok = ok and (row[i][sides[q]] as Vector3).distance_to(B * ((w[q] as Vector3) - at)) <= ARM
		if ok: return maxf(i * 0.1, 0.12)
	return -1.0

# ---------------- what blows have in common ----------------
## he turns to face a place, in two short steps if it is far round: where he stands then, how he is turned, how far off it still lies
func _face(to: Vector3, secs: float, most := 0.45) -> Dictionary:
	var S: Array = b.mv.stands(); var m := GiantWay.middle(S); var y := lerp_angle(S[0][1], S[1][1], 0.5); var off := wrapf(atan2(to.x - m.x, to.z - m.z) - y, -PI, PI)
	var o := {"stand": S, "steps": [], "mid": m, "yaw": y, "off": off}
	if absf(off) < most: return o
	var y2 := y + clampf(off, -1.5, 1.5); var p := GiantWay.near(2, m, y2, 4.5)
	if p == Vector3.INF: return o
	var a := 0 if off > 0.0 else 1; var d := minf(0.46, secs * 0.46); var over := 1.2 if b.legs() > 0 else 2.6; var ft := GiantWay.feet(p, y2)
	o.steps = [[a, 0.04, 0.04 + d, ft[a], y2, over, {"hard": 0.8}], [1 - a, 0.08 + d, 0.08 + 2.0 * d, ft[1 - a], y2, over, {"hard": 0.8}]]; o.mid = p; o.yaw = y2; o.off = wrapf(atan2(to.x - p.x, to.z - p.z) - y2, -PI, PI); return o
## down as a blow, bent by k and turned by tw from how he faces, and up again
func _stoop(k: float, tw: float, wind: float, W: float, hit: float, up: float, end: float) -> Dictionary:
	var S: Array = STOOP[0 if b.legs() == 0 else 1]; var h: Vector3 = (S[0] as Vector3) * k; var e := minf(end, up + 0.95)
	return {"hips": [[0, STILL], [W * 0.75, STILL + Vector3(0, -0.8, -1.2), 1], [W, STILL + Vector3(0, -0.9, -1.5), 1], [hit, h, 2], [up, h, 1], [e, STILL, 1]],
		"lean": [[0, Vector3(0.04, 0, 0)], [W * 0.75, Vector3(-0.06, wind * 0.4 + tw * 0.3, 0), 1], [W, Vector3(-0.08, wind * 0.45 + tw * 0.3, 0), 1], [hit, Vector3(float(S[1]) * k, tw * 0.45 - wind * 0.4, 0), 2], [up, Vector3(float(S[1]) * k, tw * 0.45 - wind * 0.4, 0), 1], [e, Vector3(0.04, 0, 0), 1]],
		"back": [[0, Vector3(0.12, 0, 0)], [W * 0.75, Vector3(-0.18, wind * 0.6 + tw * 0.4, 0), 1], [W, Vector3(-0.24, wind * 0.7 + tw * 0.4, 0), 1], [hit, Vector3(float(S[2]) * k, tw * 0.55 - wind * 0.4, 0), 2], [up, Vector3(float(S[2]) * k, tw * 0.55 - wind * 0.4, 0), 1], [e, Vector3(0.12, 0, 0), 1]]}
func _shout(W: float, hit: float, end: float) -> Dictionary: return {"rage": [[0, 0.9], [W, 1.0], [end, 0.7]], "roar": [[W - 0.15, 0.0], [hit, 0.8], [hit + 0.35, 0.5], [end, 0.0]], "open": [[W - 0.15, 0.0], [hit, 0.8], [hit + 0.35, 0.4], [end, 0.0]], "trem": [[W * 0.4, 0.0], [W - 0.04, 0.9], [hit, 0.0]], "breath": [[0, 2.0]]}
static func _room(w: Vector3, f: Vector3, p: Vector3, fist := 1.0, pole := Vector3(1, 0.4, 0), o := {}) -> Dictionary: var h := {"w": w, "pole": pole, "f": f, "p": p, "room": true, "fist": fist}; h.merge(o); return h
func _hands(s: int, one: Array, other: Array) -> Dictionary: return {"hand_l": one if s == 0 else other, "hand_r": other if s == 0 else one}

# ---------------- his fists ----------------
## a fist down on a place (both: the two of them together)
func slam(s: int, T: Vector3, W: float, both := false) -> Dictionary:
	var F := _face(T, W); var m: Vector3 = F.mid; var u := Vector3(T.x - m.x, 0, T.z - m.z); u = u.normalized() if u.length() > 0.5 else Vector3(sin(F.yaw), 0, cos(F.yaw)); var side := Vector3(u.z, 0, -u.x)
	if absf(F.off) > 1.0: return {}
	var lead := 0.0 if both else (-0.34 if s == 0 else 0.34); var w0 := T + Vector3(0, 3.3, 0) - u * 1.3; var W2: Array = [w0 + side * 1.8, w0 - side * 1.8] if both else [w0]; var k := bend([0, 1] if both else [s], W2, m, F.yaw + F.off + lead)
	if k < 0.0: return {}
	var hit := W + DROP; var up := hit + (0.62 if both else 0.42); var end := up + 1.0; var c := _stoop(k, F.off, -lead, W, hit, up, end); c.merge(_shout(W, hit, end)); c.stand = F.stand; c.steps = F.steps
	var track := func(q: int, w: Vector3) -> Array:
		var x := 1.0 if q == 0 else -1.0; var D := _room(w, u * 0.34 - Vector3(0, 0.94, 0) - side * 0.10 * x, -u - side * 0.35 * x); return [[0, GiantFilm.TENSE], [W * 0.72, UP_, 1], [W, UP_, 1], [hit, D, 2], [up, D, 1], [end, GiantFilm.TENSE, 1]]
	if both: c.hand_l = track.call(0, W2[0]); c.hand_r = track.call(1, W2[1])
	else: c.merge(_hands(s, track.call(s, W2[0]), [[0, GiantFilm.TENSE], [W, GiantFilm.GUARD, 1], [hit, AWAY, 2], [up, AWAY], [end, GiantFilm.TENSE, 1]]))
	var r := 7.0 if both else 5.0; return {"marks": [b.storm.round_(T, r, hit)], "nm": "slam2" if both else "slam", "clip": c, "dur": end, "arms": end - 0.25, "aim": T, "till": hit + 0.3, "ev": [[W - 0.1, "swing", T], [hit, "slam", T, r, both]]}
## his arm swept round him over a floor (or the top of something), from one side of you to the other
func sweep(s: int, you: Vector3, W: float) -> Dictionary:
	var F := _face(you, W); var m: Vector3 = F.mid; var left := s == 1; var c0: float = F.yaw + F.off; var d := Vector2(you.x - m.x, you.z - m.z).length(); var r := clampf(d, 11.0, 17.0); var ha := 0.80
	if absf(F.off) > 0.7 or absf(d - r) > 3.0: return {}
	var hand := func(a: float, up: float) -> Vector3: return m + Vector3(sin(a), 0, cos(a)) * r + Vector3(0, you.y + 1.7 + up, 0)
	var k := bend([s], [hand.call(c0, 0.0)], m, c0 + (0.34 if left else -0.34))
	for i in 9: var q: Vector3 = hand.call(c0 + ha * (i - 4) * 0.28, 0.0); if Phys.ground_at(q.x, 46.0, q.z, 1.0) > you.y + 2.4: return {}   # (something stands in the way of his arm)
	if k < 0.0: return {}
	var g := 1.0 if left else -1.0; var hit := W + 0.10; var end := hit + 1.75; var A := []; var hips := []; var lean := []; var back := []; var S: Array = STOOP[0 if b.legs() == 0 else 1]; var h: Vector3 = (S[0] as Vector3) * k; A.push_back([0, GiantFilm.TENSE]); hips.push_back([0, STILL]); lean.push_back([0, Vector3(0.04, 0, 0)]); back.push_back([0, Vector3(0.12, 0, 0)])
	for q: Array in [[W * 0.80, -1.18, 3.0, 1], [W, -1.24, 2.4, 1], [hit + 0.06, -0.72, 0.0, 0], [hit + 0.20, 0.0, 0.0, 0], [hit + 0.34, 0.72, 0.0, 0], [hit + 0.52, 1.15, 1.6, 3]]:
		var a: float = c0 + g * ha * float(q[1]); var f := Vector3(sin(a), -0.16, cos(a)); var p := Vector3(cos(a), 0.05, -sin(a)) * g; A.push_back([q[0], _room(hand.call(a, q[2]), f, p, 0.16, Vector3(1, 0.3, -0.2), {"spread": 0.4}), q[3]])
		var t2: float = wrapf(a - float(F.yaw), -PI, PI) + 0.30 * g; hips.push_back([q[0], h, q[3]]); lean.push_back([q[0], Vector3(float(S[1]) * k, clampf(t2 * 0.40, -0.55, 0.55), 0), q[3]]); back.push_back([q[0], Vector3(float(S[2]) * k, clampf(t2 * 0.60, -0.85, 0.85), 0), q[3]])
	A.push_back([end, GiantFilm.TENSE, 1]); hips.push_back([end, STILL, 1]); lean.push_back([end, Vector3(0.04, 0, 0), 1]); back.push_back([end, Vector3(0.12, 0, 0), 1])
	var c := {"stand": F.stand, "steps": F.steps, "hips": hips, "lean": lean, "back": back}; c.merge(_shout(W, hit, end)); c.merge(_hands(s, A, [[0, GiantFilm.TENSE], [W, GiantFilm.BACKED, 1], [hit + 0.3, AWAY], [end, GiantFilm.TENSE, 1]]))
	return {"marks": [b.storm.band(Vector3(m.x, you.y, m.z), c0, ha, r - 6.0, r + 3.6, hit + 0.02, left)], "nm": "sweep", "clip": c, "dur": end, "arms": end - 0.25, "aim": you, "till": hit + 0.5, "ev": [[W - 0.05, "swing", you], [hit - 0.04, "sweep", s, m, c0, ha, r - 6.0, r + 3.6, you.y], [hit + 0.55, "swept"]]}

# ---------------- his feet ----------------
## a foot (or the knee that is left) lifted over a place and brought down on it; what it shakes loose runs along the floor
func stomp(s: int, T: Vector3, W: float) -> Dictionary:
	var S: Array = b.mv.stands(); var o := 1 - s; var from: Vector3 = S[o][0]; var y: float = S[o][1]; var d := Vector3(T.x - from.x, 0, T.z - from.z); y += clampf(wrapf(atan2(d.x, d.z) - y, -PI, PI), -0.75, 0.75) if d.length() > 4.0 else 0.0
	var p := GiantWay.under(s, Vector3(T.x, 0, T.z), y); var short: bool = GiantWay.short[s]
	if p.distance_to(from) > (6.5 if short else 13.0) or not GiantWay.foot_ok(s, p, y): return {}
	var hit := W + DROP; var end := hit + 0.85; var f := Vector3(sin(y), 0, cos(y)); var over := GiantMoves.stood(s, p, y, 0.0) + Vector3(0, 12.5, 0) - f * 3.0; var ex := {"hard": 2.4, "blow": true, "via": [[W * 0.62, over, -0.05, 1], [W, over + Vector3(0, 0.9, 0), -0.22, 1]]}
	if short: ex = {"hard": 2.0}
	var c := {"stand": S, "steps": [[s, W * 0.12 if not short else W - 0.42, hit, p, y, 6.0, ex]], "hips": [[0, STILL], [W, STILL + Vector3(0, 0.2, -0.8), 1], [hit, STILL + Vector3(0, -2.4, 1.2), 2], [hit + 0.25, STILL + Vector3(0, -2.6, 1.2), 1], [end, STILL, 1]],
		"lean": [[0, Vector3(0.04, 0, 0)], [W, Vector3(-0.13, 0, 0), 1], [hit, Vector3(0.24, 0, 0), 2], [end, Vector3(0.05, 0, 0), 1]], "back": [[0, Vector3(0.12, 0, 0)], [W, Vector3(-0.10, 0, 0), 1], [hit, Vector3(0.34, 0, 0), 2], [end, Vector3(0.12, 0, 0), 1]]}
	c.merge(_shout(W, hit, end)); c.hand_l = [[0, GiantFilm.TENSE], [W, GiantFilm.WIDE, 1], [hit, GiantFilm.TENSE, 2], [end, GiantFilm.TENSE]]; c.hand_r = c.hand_l
	return {"marks": [b.storm.round_(Vector3(T.x, 0, T.z), 4.8, hit)], "nm": "stomp", "clip": c, "dur": end, "arms": 0.0, "aim": T, "till": hit + 0.2, "ev": [[hit, "stomp", Vector3(T.x, 0, T.z)]]}
## 전격전: he crouches, the current gathers in him, and he is across the room as lightning is
func dash(to: Vector3, W: float) -> Dictionary:
	var F := _face(to, W * 0.72, 0.12); var m: Vector3 = F.mid
	if absf(F.off) > 0.2: return {}
	var go := to - m; go.y = 0.0; var l := go.length(); var T := clampf(l / 100.0, 0.24, 0.50); var hit := W + T; var end := hit + 1.45; var low := Vector3(0, -8.2, -1.6); var u := go / l
	var c := {"stand": F.stand, "steps": F.steps, "go": [[W, Vector3.ZERO, 1], [hit, go, 0]], "hips": [[0, STILL], [W * 0.75, low, 1], [W, low + Vector3(0, -0.6, -0.6), 1], [W + T * 0.4, Vector3(0, -5.0, 2.0)], [hit, Vector3(0, -9.0, 1.0)], [hit + 0.45, Vector3(0, -9.4, 0.6), 1], [end, STILL, 1]],
		"lean": [[0, Vector3(0.04, 0, 0)], [W * 0.75, Vector3(0.62, 0, 0), 1], [W, Vector3(0.66, 0, 0), 1], [W + T * 0.4, Vector3(0.80, 0, 0)], [hit, Vector3(0.42, 0, 0)], [hit + 0.45, Vector3(0.45, 0, 0), 1], [end, Vector3(0.04, 0, 0), 1]],
		"back": [[0, Vector3(0.12, 0, 0)], [W * 0.75, Vector3(0.40, 0, 0), 1], [W, Vector3(0.44, 0, 0), 1], [hit, Vector3(0.50, 0, 0)], [hit + 0.45, Vector3(0.52, 0, 0), 1], [end, Vector3(0.12, 0, 0), 1]], "head": [[0, Vector3.ZERO], [W, Vector3(-0.35, 0, 0), 1], [hit, Vector3(-0.2, 0, 0)], [end, Vector3.ZERO, 1]],
		"glow": [[0, 0.0], [W * 0.8, 1.0], [end, 0.0]], "flash": [[0, 0.0], [W * 0.5, 0.25], [W, 0.9], [hit, 0.9], [hit + 0.4, 0.0]]}
	c.merge(_shout(W, hit, end)); c.trem = [[0.2, 0.0], [W * 0.6, 0.7], [W, 1.2], [hit, 0.0]]; c.hand_l = [[0, GiantFilm.TENSE], [W * 0.75, GiantFilm.BACKED, 1], [W, GiantFilm.COCKED, 1], [hit, GiantFilm.COCKED], [hit + 0.45, GiantFilm.CLAW], [end, GiantFilm.TENSE, 1]]; c.hand_r = c.hand_l
	return {"marks": [b.storm.way(m + u * WAY.y, to + u * WAY.z, WAY.x, W + T * 0.5)], "nm": "dash", "clip": c, "dur": end, "arms": end - 0.6, "aim": to + u * 20.0, "till": hit, "ev": [[0.1, "charge"], [W, "dash", m, to], [hit, "dashed", to]]}

# ---------------- the current ----------------
## 감전: he stands at the tub, plunges a hand into the bath, and the water comes over the floor with the current in it
func bath(s: int, wait: float) -> Dictionary:
	var S: Array = b.mv.stands(); var m := GiantWay.middle(S); var y := lerp_angle(S[0][1], S[1][1], 0.5); var x := -1.0 if s == 0 else 1.0; var T := Vector3(maxf(m.x + 15.5, 33.5), 8.6, m.z + 2.6 * x); var k := bend([s], [T], m, y)
	if k < 0.0: return {}
	var W := 1.15; var hit := W + 0.22; var out := hit + wait + GiantStorm.LIVE; var end := out + 1.15; var o := 1 - s; var c := _stoop(k, 0.0, 0.0, W, hit, out, end); c.merge(_shout(W, hit, end)); c.stand = S
	var D := _room(T, Vector3(0.35, -0.92, 0.1 * x), Vector3(-1, -0.2, 0), 0.1, Vector3(1, 0.4, 0), {"spread": 0.5}); var rim := _room(Vector3(29.6, 10.2, m.z - 5.5 * x), Vector3(0.8, -0.55, 0), Vector3(-0.2, -1, 0), 0.35, Vector3(1, 0.1, -0.2), {"spread": 0.3})
	c.merge(_hands(s, [[0, GiantFilm.TENSE], [W * 0.75, UP_, 1], [W, UP_, 1], [hit, D, 2], [out, D, 1], [end, GiantFilm.TENSE, 1]], [[0, GiantFilm.TENSE], [W, GiantFilm.WIDE, 1], [hit + 0.25, rim, 1], [out, rim, 1], [end, GiantFilm.TENSE, 1]] if b.has_arm(o) else [[0, HANG]]))
	c.glow = [[hit, 0.0], [hit + wait * 0.8, 0.8], [hit + wait, 1.0], [out, 1.0], [end, 0.0]]; c.flash = [[hit, 0.0], [hit + wait * 0.7, 0.10], [hit + wait, 0.55], [out - 0.1, 0.55], [out + 0.3, 0.0]]; c.trem = [[hit + wait - 0.6, 0.0], [hit + wait, 1.1], [out, 1.1], [out + 0.3, 0.0]]; c.roar = [[hit + wait - 0.4, 0.0], [hit + wait, 1.0], [out - 0.3, 0.9], [out + 0.2, 0.0]]; c.open = c.roar
	return {"nm": "bath", "clip": c, "dur": end, "arms": end - 0.2, "aim": T, "till": hit + 0.4, "ev": [[W - 0.05, "swing", T], [hit, "plunge", T, wait], [hit + wait, "current", T]]}
## he calls the lightning down (with a hand up to the ceiling, or his head back if he has none to raise)
func rain(s: int, n: int, secs: float) -> Dictionary:
	var F := _face(b.aim(), 0.7, 1.1); var W := 0.60; var end := W + 1.15; var c := {"stand": F.stand, "steps": F.steps, "hips": [[0, STILL]], "lean": [[0, Vector3(0.04, 0, 0)], [W, Vector3(-0.10, 0, 0), 1], [end, Vector3(0.04, 0, 0), 1]], "back": [[0, Vector3(0.12, 0, 0)], [W, Vector3(-0.26, 0, 0), 1], [W + 0.4, Vector3(-0.22, 0, 0)], [end, Vector3(0.12, 0, 0), 1]]}
	c.merge(_shout(W, W + 0.2, end)); c.glow = [[0, 0.0], [W, 1.0], [end, 0.0]]; c.flash = [[W - 0.1, 0.0], [W + 0.1, 0.6], [end, 0.0]]
	if s >= 0: c.merge(_hands(s, [[0, GiantFilm.TENSE], [W * 0.8, CALL, 1], [W, CALL, 1], [W + 0.14, UP_, 2], [W + 0.6, UP_], [end, GiantFilm.TENSE, 1]], [[0, GiantFilm.TENSE], [W, GiantFilm.CLAW], [end, GiantFilm.TENSE, 1]]))
	else: c.hand_l = [[0, GiantFilm.TENSE], [W, GiantFilm.WIDE, 1], [end, GiantFilm.TENSE, 1]]; c.hand_r = c.hand_l; c.head = [[0, Vector3.ZERO], [W, Vector3(-0.55, 0, 0), 1], [W + 0.5, Vector3(-0.5, 0, 0)], [end, Vector3.ZERO, 1]]
	return {"nm": "rain", "clip": c, "dur": end, "arms": end - 0.3 if s >= 0 else 0.0, "ev": [[W, "rain", s, n, secs]]}
## a spear of it thrown at you: it goes where you were when he drew back his arm
func throw_(s: int, T: Vector3, W: float) -> Dictionary:
	var F := _face(T, W, 0.7); var m: Vector3 = F.mid
	if absf(F.off) > 1.2: return {}
	var g := -1.0 if s == 1 else 1.0; var hit := W + 0.13; var end := hit + 0.95; var tw: float = F.off
	var sh := (_at[b.legs()][0][s] as Vector3).y; var u := (T - (m + Vector3(0, sh, 0))).normalized(); var v := Vector3(u.x, u.y * 0.28, u.z).normalized(); var w := m + Vector3(0, sh - 2.5, 0) + v * 14.0   # (out of an arm held out before him, at the height of his shoulder: whether he stands or is on a knee)
	var c := {"stand": F.stand, "steps": F.steps, "hips": [[0, STILL], [W, STILL + Vector3(0, -1.6, -1.8), 1], [hit, STILL + Vector3(0, -2.2, 2.2), 2], [end, STILL, 1]], "lean": [[0, Vector3(0.04, 0, 0)], [W, Vector3(-0.04, tw * 0.4 + g * 0.30, 0), 1], [hit, Vector3(0.26, tw * 0.4 - g * 0.2, 0), 2], [end, Vector3(0.04, 0, 0), 1]],
		"back": [[0, Vector3(0.12, 0, 0)], [W, Vector3(-0.08, tw * 0.6 + g * 0.62, 0), 1], [hit, Vector3(0.34, tw * 0.6 - g * 0.36, 0), 2], [hit + 0.3, Vector3(0.36, tw * 0.6 - g * 0.36, 0), 1], [end, Vector3(0.12, 0, 0), 1]], "glow": [[0, 0.0], [W, 1.0], [end, 0.0]], "flash": [[W * 0.3, 0.0], [W, 0.45], [hit, 0.7], [hit + 0.4, 0.0]]}
	c.merge(_shout(W, hit, end)); var D := _room(w, (v + u * 0.6).normalized(), Vector3(0, -1, 0), 0.25, Vector3(0.8, 0.2, -0.4), {"spread": 0.4}); c.merge(_hands(s, [[0, GiantFilm.TENSE], [W * 0.7, UP_, 1], [W, UP_, 1], [hit, D, 2], [hit + 0.25, D, 1], [end, GiantFilm.TENSE, 1]], [[0, GiantFilm.TENSE], [W, GiantFilm.GUARD, 1], [hit, AWAY, 2], [end, GiantFilm.TENSE, 1]]))
	return {"marks": [b.storm.spear(func() -> Vector3: return b.mv.fists[s], T, hit, b.DMG.spear)], "nm": "throw", "clip": c, "dur": end, "arms": end - 0.25, "aim": T, "till": hit + 0.2, "ev": [[0.1, "hold", s, hit], [W, "swing", T]]}
## his arms thrown apart out of the guard: what they took goes out from him along the floor
func burst() -> Dictionary:
	var W := 0.62; var hit := W + 0.12; var end := hit + 1.5; var up := {"at": Vector3(12.6, 2.6, 1.0), "pole": Vector3(0.5, -0.6, -0.6), "f": Vector3(0.6, 0.6, 0.4), "p": Vector3(-0.3, 0.2, 0.9), "fist": 0.2, "spread": 0.6, "up": 0.3}; var X: Array = [GiantMoves.CROSS_L, GiantMoves.CROSS_R]
	var c := {"stand": b.mv.stands(), "hips": [[0, STILL], [W, STILL + Vector3(0, -3.0, -0.8), 1], [hit, STILL + Vector3(0, -0.2, 0.6), 2], [end, STILL, 1]], "lean": [[0, Vector3(0.09, 0, 0)], [W, Vector3(0.26, 0, 0), 1], [hit, Vector3(-0.12, 0, 0), 2], [hit + 0.5, Vector3(-0.08, 0, 0)], [end, Vector3(0.04, 0, 0), 1]], "back": [[0, Vector3(0.22, 0, 0)], [W, Vector3(0.44, 0, 0), 1], [hit, Vector3(-0.30, 0, 0), 2], [hit + 0.5, Vector3(-0.22, 0, 0)], [end, Vector3(0.12, 0, 0), 1]],
		"glow": [[0, 0.2], [hit, 1.0], [end, 0.0]], "flash": [[0, 0.1], [W, 0.7], [hit, 1.0], [hit + 0.5, 0.0]]}
	c.merge(_shout(W, hit, end))
	for s in 2: c["hand_l" if s == 0 else "hand_r"] = [[0, X[s]], [W, X[s], 1], [hit, up, 2], [hit + 0.55, up], [end, GiantFilm.TENSE, 1]] if b.has_arm(s) else [[0, HANG]]
	return {"marks": [b.storm.round_(Vector3(b.e.pos.x, 0, b.e.pos.z), 9.0, hit)], "nm": "burst", "clip": c, "dur": end, "arms": end, "ev": [[0.05, "charge"], [hit, "burst"]]}
## he only roars (as he finds you, and as he grows wilder)
func roar(secs := 2.2, wave := false) -> Dictionary:
	var F := _face(b.aim(), 0.9, 0.6); var a := 0.75; var c := {"stand": F.stand, "steps": F.steps, "hips": [[0, STILL], [a, STILL + Vector3(0, -1.8, -0.8), 1], [secs, STILL, 1]], "lean": [[0, Vector3(0.04, 0, 0)], [a * 0.8, Vector3(-0.06, 0, 0), 1], [a, Vector3(0.24, 0, 0)], [secs - 0.4, Vector3(0.26, 0, 0)], [secs, Vector3(0.04, 0, 0), 1]], "back": [[0, Vector3(0.12, 0, 0)], [a * 0.8, Vector3(-0.22, 0, 0), 1], [a + 0.1, Vector3(0.30, 0, 0)], [secs - 0.4, Vector3(0.32, 0, 0)], [secs, Vector3(0.12, 0, 0), 1]],
		"hand_l": [[0, GiantFilm.TENSE], [a, GiantFilm.WIDE], [secs - 0.4, GiantFilm.WIDE], [secs, GiantFilm.TENSE, 1]], "rage": [[0, 0.8], [a, 0.5], [secs, 0.8]], "wide": [[a - 0.2, 0.0], [a, 0.6], [secs, 0.0]], "roar": [[a - 0.15, 0.0], [a, 1.0], [secs - 0.4, 1.0], [secs, 0.0]], "open": [[a - 0.15, 0.0], [a, 1.0], [secs - 0.4, 0.95], [secs, 0.0]], "trem": [[a - 0.2, 0.0], [a, 1.0], [secs - 0.4, 1.0], [secs, 0.0]], "breath": [[0, 2.2]], "glow": [[a - 0.2, 0.0], [a, 1.0], [secs, 0.0]]}
	c.hand_r = c.hand_l; return {"nm": "roar", "clip": c, "dur": secs, "arms": secs - 0.4, "ev": [[a - 0.05, "roar", wave]]}

# ---------------- what is done to him ----------------
## an arm gone: he howls, his other hand on what is left of it
func reel(s: int) -> Dictionary:
	var g := 1.0 if s == 0 else -1.0; var end := 2.5; var c := {"stand": b.mv.stands(), "hips": [[0, STILL], [0.25, STILL + Vector3(0, -2.2, -1.6), 3], [1.4, STILL + Vector3(0, -3.4, -0.8)], [end, STILL, 1]], "lean": [[0, Vector3.ZERO], [0.25, Vector3(-0.16, g * 0.24, 0), 3], [1.3, Vector3(0.18, g * 0.12, 0)], [end, Vector3(0.04, 0, 0), 1]], "back": [[0, Vector3.ZERO], [0.25, Vector3(-0.34, g * 0.40, 0), 3], [1.2, Vector3(0.42, g * 0.16, 0)], [end, Vector3(0.12, 0, 0), 1]],
		"head": [[0, Vector3.ZERO], [0.3, Vector3(-0.45, 0, 0), 3], [1.2, Vector3(0.25, 0, 0)], [end, Vector3.ZERO, 1]], "rage": [[0, 0.3], [end, 1.0]], "wide": [[0, 0.8], [1.4, 0.5], [end, 0.0]], "roar": [[0, 0.0], [0.18, 1.0], [1.3, 0.9], [2.0, 0.0]], "open": [[0, 0.0], [0.18, 1.0], [1.3, 0.8], [2.0, 0.0]], "trem": [[0, 1.0], [1.8, 0.8], [end, 0.0]], "breath": [[0, 2.4]]}
	c.merge(_hands(s, [[0, HANG]], [[0, GiantFilm.WIDE], [0.55, HOLD_IT], [1.9, HOLD_IT], [end, GiantFilm.TENSE, 1]] if b.has_arm(1 - s) else [[0, HANG]])); return {"nm": "reel", "clip": c, "dur": end, "arms": end, "ev": [[0.05, "howl"]]}
## a shin gone: down he comes on that knee (S: where he is then, a place for each side), and it is a while before he has himself in hand
func crash(S: Array, step: Array) -> Dictionary:
	var end := 3.4; var B1 := {"at": Vector3(8.6, -13.5, 9.5), "pole": Vector3(1.0, 0.2, -0.4), "f": Vector3(0.1, -0.75, 0.65), "p": Vector3(-0.2, -0.65, -0.75), "fist": 0.1, "spread": 0.5}
	var c := {"stand": S, "steps": step, "hips": [[0, Vector3.ZERO], [0.62, Vector3(0, -2.4, 0.4), 2], [1.5, Vector3(0, -2.8, 0.4)], [end, Vector3.ZERO, 1]], "lean": [[0, Vector3.ZERO], [0.62, Vector3(0.42, 0, 0), 2], [1.6, Vector3(0.46, 0, 0)], [end, Vector3(0.04, 0, 0), 1]], "back": [[0, Vector3(-0.1, 0, 0)], [0.70, Vector3(0.52, 0, 0), 2], [1.6, Vector3(0.50, 0, 0)], [end, Vector3(0.12, 0, 0), 1]],
		"hand_l": [[0, GiantFilm.WIDE], [0.70, B1, 2], [1.9, B1, 1], [end, GiantFilm.TENSE, 1]], "rage": [[0, 0.3], [end, 1.0]], "wide": [[0, 0.8], [1.6, 0.3], [end, 0.0]], "roar": [[0, 1.0], [0.8, 0.8], [1.7, 0.0]], "open": [[0, 1.0], [0.8, 0.7], [1.7, 0.1], [end, 0.0]], "trem": [[0, 0.8], [2.2, 0.8], [end, 0.0]], "breath": [[0, 2.6]]}
	c.hand_r = c.hand_l; return {"nm": "crash", "clip": c, "dur": end, "arms": end, "ev": [[0.0, "howl"], [0.66, "crash"]]}
## his shin is burning away under him: he has not fallen yet
func totter(s: int) -> Dictionary:
	var g := 1.0 if s == 0 else -1.0; var c := {"stand": b.mv.stands(), "hips": [[0, STILL], [0.6, STILL + Vector3(1.2 * g, -1.8, -0.6)]], "lean": [[0, Vector3.ZERO], [0.6, Vector3(0.10, 0, -0.10 * g)]], "back": [[0, Vector3(-0.1, 0, 0)], [0.22, Vector3(-0.32, 0.2 * g, 0)], [0.7, Vector3(0.10, 0.1 * g, 0)]],
		"hand_l": [[0, GiantFilm.TENSE], [0.4, GiantFilm.WIDE]], "rage": [[0, 0.3]], "wide": [[0, 1.0]], "roar": [[0, 0.0], [0.15, 1.0]], "open": [[0, 0.0], [0.15, 1.0]], "trem": [[0, 1.2]], "breath": [[0, 2.4]]}
	c.hand_r = c.hand_l; return c
## what was left of a limb has nothing left in it: a jerk through all of him
func flinch(g: float) -> Dictionary:
	var end := 1.5; var c := {"stand": b.mv.stands(), "hips": [[0, STILL], [0.2, STILL + Vector3(0, -2.0, -1.2), 3], [end, STILL, 1]], "lean": [[0, Vector3.ZERO], [0.2, Vector3(-0.10, g * 0.20, 0), 3], [end, Vector3(0.04, 0, 0), 1]], "back": [[0, Vector3.ZERO], [0.2, Vector3(-0.28, g * 0.34, 0), 3], [0.9, Vector3(0.34, g * 0.10, 0)], [end, Vector3(0.12, 0, 0), 1]], "head": [[0, Vector3.ZERO], [0.22, Vector3(-0.35, 0, 0), 3], [end, Vector3.ZERO, 1]],
		"hand_l": [[0, GiantFilm.TENSE], [0.3, GiantFilm.CLAW], [end, GiantFilm.TENSE, 1]], "rage": [[0, 0.5], [end, 1.0]], "wide": [[0, 0.7], [end, 0.0]], "roar": [[0, 0.0], [0.15, 0.9], [0.8, 0.0]], "open": [[0, 0.0], [0.15, 0.9], [0.8, 0.1]], "trem": [[0, 1.0], [end, 0.0]], "breath": [[0, 2.4]]}
	c.hand_r = c.hand_l; return {"nm": "flinch", "clip": c, "dur": end, "arms": end, "ev": [[0.05, "howl"]]}
## without hands to strike with, on his knees: he throws himself down on you, chest and all
func flop(T: Vector3, W: float) -> Dictionary:
	var F := _face(T, W); var m: Vector3 = F.mid
	if absf(F.off) > 0.6: return {}
	var y: float = F.yaw + F.off; var c0 := m + Vector3(sin(y), 0, cos(y)) * 12.0; var hit := W + 0.24
	if Phys.ground_at(c0.x, 46.0, c0.z, 4.0) > 2.0: return {}
	var up := hit + 0.75; var end := up + 1.2
	var c := {"stand": F.stand, "steps": F.steps, "hips": [[0, STILL], [W, STILL + Vector3(0, 0.3, -1.6), 1], [hit, Vector3(0, -2.6, 2.2), 2], [up, Vector3(0, -2.6, 2.2), 1], [end, STILL, 1]], "lean": [[0, Vector3(0.04, 0, 0)], [W, Vector3(-0.20, F.off * 0.4, 0), 1], [hit, Vector3(1.05, F.off * 0.4, 0), 2], [up, Vector3(1.05, F.off * 0.4, 0), 1], [end, Vector3(0.04, 0, 0), 1]],
		"back": [[0, Vector3(0.12, 0, 0)], [W, Vector3(-0.36, F.off * 0.6, 0), 1], [hit, Vector3(0.62, F.off * 0.6, 0), 2], [up, Vector3(0.60, F.off * 0.6, 0), 1], [end, Vector3(0.12, 0, 0), 1]], "head": [[0, Vector3.ZERO], [W, Vector3(-0.3, 0, 0), 1], [hit, Vector3(-0.5, 0, 0), 2], [end, Vector3.ZERO, 1]], "hand_l": [[0, HANG]], "hand_r": [[0, HANG]]}
	c.merge(_shout(W, hit, end)); return {"marks": [b.storm.round_(Vector3(c0.x, 0, c0.z), 7.5, hit)], "nm": "flop", "clip": c, "dur": end, "arms": 0.0, "aim": T, "till": hit, "ev": [[W - 0.1, "swing", T], [hit, "flop", Vector3(c0.x, 0, c0.z)]]}
## his end: struck through, shaken by his own lightning, and down he sinks, burning out
func die() -> Dictionary:
	var k := 1.0 if b.legs() == 0 else 0.30; return {"stand": b.mv.stands(), "hips": [[0, STILL], [0.3, STILL + Vector3(0, -0.8, -1.0), 3], [1.6, STILL + Vector3(0, -2.0 * k, -0.6)], [3.0, Vector3(0, -10.0 * k, -0.8)], [5.4, Vector3(0, -11.2 * k, -0.6)]], "lean": [[0, Vector3.ZERO], [0.3, Vector3(-0.14, 0, 0), 3], [1.6, Vector3(-0.06, 0, 0)], [3.0, Vector3(0.52, 0, 0)], [5.4, Vector3(0.62, 0, 0)]],
		"back": [[0, Vector3.ZERO], [0.3, Vector3(-0.36, 0, 0), 3], [1.6, Vector3(-0.24, 0, 0)], [3.0, Vector3(0.62, 0, 0)], [5.4, Vector3(0.80, 0, 0)]], "head": [[0, Vector3.ZERO], [0.3, Vector3(-0.55, 0, 0), 3], [1.6, Vector3(-0.50, 0, 0)], [3.0, Vector3(0.40, 0, 0)], [5.4, Vector3(0.55, 0, 0)]],
		"hand_l": [[0, GiantFilm.WIDE], [1.6, GiantFilm.WIDE], [2.8, {"fist": 0.2}]], "hand_r": [[0, GiantFilm.WIDE], [1.6, GiantFilm.WIDE], [2.8, {"fist": 0.2}]], "look": [[0, b.mv.head_at + Vector3(0, 30, 6)]], "wide": [[0, 1.0], [2.0, 0.6], [3.0, 0.0]], "blink": [[0, 0.0], [2.4, 0.0], [3.2, 1.0]], "roar": [[0, 1.0], [1.5, 1.0], [2.6, 0.0]], "open": [[0, 1.0], [1.5, 1.0], [2.8, 0.25]],
		"trem": [[0, 1.6], [1.8, 1.6], [2.8, 0.2], [3.4, 0.0]], "breath": [[0, 1.0], [2.0, 0.2]], "glow": [[0, 1.0], [1.8, 1.0], [2.8, 0.0]], "flash": [[0, 1.0], [0.4, 0.6], [1.0, 0.9], [1.7, 0.4], [2.6, 0.0]]}
