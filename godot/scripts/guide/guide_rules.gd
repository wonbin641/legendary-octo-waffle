class_name GuideRules
extends RefCounted
## One stage's rules for the giant's wife in your ear (Guide): quick() looks at every step for what will strike you in a moment, slow()
## five times a second for the rest; both put what they find forward with G.order(). Here, what they share: which way out of a danger is
## the nearest as you look now, what lies on which side of you, the warnings on the floor of 5-1's kitchen and 5-3's living room.

const WAY := {"left": "왼쪽으로 피하세요!", "right": "오른쪽으로 피하세요!", "back": "뒤로 피하세요!", "ahead": "앞으로 달리세요!", "": "피하세요!"}
const RUN := {"left": "왼쪽으로 달리세요!", "right": "오른쪽으로 달리세요!", "back": "뒤로 달리세요!", "ahead": "앞으로 달리세요!", "": "피하세요!"}   # (where a step aside, you still looking at what comes, would not take you out of it in time)
const WALK := 5.4; const HEAR := 0.35   # how fast you walk (m/s), how long you take to do as she says (s)
const COUNT := ["", "하나", "둘", "셋", "넷", "다섯"]
const JUMP := 0.70                # a jump over a ring on the floor is called so long before the middle of it is under you: heard, and your feet are at their highest as it comes (s)
var G: Guide; var g: Game; var you: Player

func began() -> void: pass
func hello() -> void: pass                      # the line you come in with, once
func quick(_dt: float) -> void: pass
func slow(_dt: float) -> void: pass

# ---------------- where things are, as you look ----------------
func ahead() -> Vector3: return Vector3(-sin(you.yaw), 0, -cos(you.yaw))
func right() -> Vector3: return Vector3(cos(you.yaw), 0, -sin(you.yaw))
## the way to a place from how you look: 0 straight ahead, + to your right, up to a half turn (radians)
func turned(p: Vector3) -> float: var d := p - you.pos; return atan2(d.dot(right()), d.dot(ahead()))
func side(p: Vector3) -> String:
	var a := turned(p); return "앞" if absf(a) < 0.6 else ("뒤" if absf(a) > 2.2 else ("오른쪽" if a > 0.0 else "왼쪽"))
func flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
## can you stand there, walking over from where you are (from what is under you, while you are in the air): nothing in the way, no drop, no ledge
func clear(p: Vector3) -> bool:
	var y := you.pos.y if you.grounded else Phys.ground_at(you.pos.x, you.pos.y + 0.5, you.pos.z, 0.2)
	if Phys.collide_at(p.x, y + 0.45, p.z, Player.R0, 1.0) != null: return false
	var f := Phys.ground_at(p.x, y + 0.5, p.z, 0.2); return f > y - 1.3
## where a step brings you: there, or along what is in the way of it, as your feet go (Player), or nowhere
func slide(p: Vector3, d: Vector3) -> Vector3:
	if clear(p + d): return p + d
	if absf(d.x) > 0.5 * d.length() and clear(p + Vector3(d.x, 0, 0)): return p + Vector3(d.x, 0, 0)
	if absf(d.z) > 0.5 * d.length() and clear(p + Vector3(0, 0, d.z)): return p + Vector3(0, 0, d.z)
	return p
## the shortest way out of what is coming (bad(p): does it reach that place?) in `left` seconds, said as you look: "왼쪽으로 피하세요!", or to run,
## where a walk would be too slow. From where you will be by the time you have heard it, going on as you go now
func aside(bad: Callable, reach := 6.6, left := INF) -> String:
	var best := ""; var least := INF; var out := 0.0; var v := Vector3(you.vel.x, 0, you.vel.z); var from := slide(you.pos, v * HEAR)
	for w: Array in [["left", -right(), 0.0], ["right", right(), 0.0], ["back", -ahead(), 0.7], ["ahead", ahead(), 1.0]]:
		var d := 0.9; var more: float = w[2] - (0.8 if v.dot(w[1]) > 2.0 else 0.0); var p := slide(from, (w[1] as Vector3) * d); var was := from
		while p != was and d <= reach and d + more < least:
			if not bad.call(p): least = d + more; out = d; best = w[0]; break
			d += 0.7; was = p; p = slide(p, (w[1] as Vector3) * 0.7)
	return RUN[best] if HEAR + out / (WALK * you.swift) > left else WAY[best]

## is it the moment to call a jump over a ring that runs out along the floor from `at`, the middle of it `r` m from there as it sets out (in
## `soon` seconds; 0: it is on its way, and is there now), so fast, and gone `reach` m out? By how fast it closes on you as you move: running from
## it you have longer. `stand`: you are running out of a blow, and that is where you will have come to stand as this one sets out
func ring(at: Vector3, r: float, fast: float, reach: float, soon := 0.0, stand := Vector3.INF) -> bool:
	var d := flat(at, you.pos); var off := 0.0 if d < 0.1 else (you.vel.x * (you.pos.x - at.x) + you.vel.z * (you.pos.z - at.z)) / d
	if stand != Vector3.INF: d = flat(at, stand); off = 0.0
	else: d = maxf(d + off * soon, 0.0)
	if soon > 0.0 and d < r - 1.5: return false   # (within it as it sets out: it runs away from you)
	var t := soon + maxf(d - r, 0.0) / maxf(fast - off, 3.0); return you.grounded and t > 0.06 and t < JUMP and d + maxf(off, 0.0) * (t - soon) < reach

## the nearest place with something between it and what is about to burst at `from`, or INF
func cover(from: Vector3, reach := 9.0) -> Vector3:
	var best := Vector3.INF; var least := reach + 0.1
	for i in 12:
		var a := TAU * i / 12.0; var d := 1.5
		while d < least:
			var p := you.pos + Vector3(cos(a) * d, 0, sin(a) * d)
			if not clear(p): break
			if not Phys.line_of_sight(from, p + Vector3(0, 1.2, 0)) and not Phys.line_of_sight(from, p + Vector3(0, 0.5, 0)): least = d; best = p + Vector3(0, 1.0, 0); break
			d += 1.0
	return best

# ---------------- who is there ----------------
## the nearest of those `want` picks (every one that lives without it), within `most` m
func near(want := Callable(), most := INF) -> Enemies.Foe:
	var best: Enemies.Foe = null; var least := most
	for e in g.enemies.list: if e.alive and e.dist < least and (not want.is_valid() or want.call(e)): least = e.dist; best = e
	return best
func of(type: String, most := INF) -> Enemies.Foe: return near(func(e: Enemies.Foe) -> bool: return e.type == type, most)
func many(within: float) -> int:
	var n := 0
	for e in g.enemies.list: if e.alive and e.dist < within and e.awake: n += 1
	return n
func sees(e: Enemies.Foe) -> bool: return absf(turned(e.pos)) < 0.9
## is one of its parts open to be hit now ({id, off} of the toys that have parts)
func open(e: Enemies.Foe, id: String) -> bool:
	for p: Dictionary in e.parts: if str(p.get("id", "")) == id: return not bool(p.get("off", false))
	return false
func has_gun(id: String) -> bool: return g.guns.wstate.has(id) and (int(g.guns.wstate[id].mag) + int(g.guns.wstate[id].reserve) > 0)

# ---------------- the warnings on the floor (5-1, 5-3: LivingFx.telegraph) ----------------
## does a warning's blow reach a place (`more`: with so much to spare)?
static func tel_on(w: Dictionary, p: Vector3, more := 0.0) -> bool:
	var at: Vector3 = w.at; var to: Vector3 = w.to; var r := float(w.r); var d := Vector2(p.x - at.x, p.z - at.z)
	match str(w.kind):
		"ring": return absf(p.y - at.y) < 3.0 and d.length() < r + more
		"line":
			var q := Geometry3D.get_closest_point_to_segment(p + Vector3(0, 0.9, 0), at, to); return absf(p.y + 0.9 - q.y) < 2.2 and Vector2(p.x - q.x, p.z - q.z).length() < r * 0.5 + Player.R0 + more
		"cone":
			var f := Vector2(to.x - at.x, to.z - at.z); if f.length() < 0.01 or d.length() < 0.01: return d.length() < r + more
			return absf(p.y - at.y) < 3.0 and d.length() < r + more and absf(f.angle_to(d)) * d.length() < float(w.get("half", 0.87)) * d.length() + more
	return false
## seconds until the warning `id` strikes (LivingFx.telegraph's), or INF
func strikes(id: Variant) -> float:
	if LivingFx.cur != null and id is int: for w: Dictionary in LivingFx.cur._tels: if w.id == id and float(w.t) < 0.0: return float(w.strike) - LivingFx.play_t()
	return INF
## the warnings you stand in that strike within `soon` seconds: out of all of them at once. `but`: those of a blow to be jumped (its ring), not run from
func tels(soon := 1.5, prio := 8.0, but := []) -> void:
	if LivingFx.cur == null or G.waits("dodge", Guide.URGENT) or not G.may(prio): _tel_seen(soon, but); return
	var t := LivingFx.play_t(); var due: Array = []; var on := false; var left := INF
	for w: Dictionary in LivingFx.cur._tels:
		if float(w.t) >= 0.0 or str(w.kind) == "glint" or float(w.strike) - t > 2.2 or but.has(w.id): continue
		due.push_back(w); if float(w.strike) - t < soon and tel_on(w, you.pos, 0.35): on = true; left = minf(left, float(w.strike) - t)
	if on: G.order("dodge", aside(func(p: Vector3) -> bool: return due.any(func(w: Dictionary) -> bool: return tel_on(w, p, 0.5)), 6.6, left), prio, {"urgent": true})
func _tel_seen(soon: float, but: Array) -> void:   # (she keeps quiet about it: you know it by now; hurt by it, it is news again)
	if LivingFx.cur == null: return
	var t := LivingFx.play_t()
	for w: Dictionary in LivingFx.cur._tels: if float(w.t) < 0.0 and str(w.kind) != "glint" and not but.has(w.id) and float(w.strike) - t < soon and tel_on(w, you.pos, 0.35): G._seen["dodge"] = G.clock; return
