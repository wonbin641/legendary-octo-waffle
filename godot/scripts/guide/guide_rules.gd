class_name GuideRules
extends RefCounted
## One stage's rules for the giant's wife in your ear (Guide): quick() looks at every step for what will strike you in a moment, slow()
## five times a second for the rest; both put what they find forward with G.order(). Here, what they share: which way out of a danger is
## the nearest as you look now, what lies on which side of you, the warnings on the floor of 5-1's kitchen and 5-3's living room.

const WAY := {"left": "왼쪽으로 피하세요!", "right": "오른쪽으로 피하세요!", "back": "뒤로 피하세요!", "ahead": "앞으로 달리세요!", "": "피하세요!"}
const COUNT := ["", "하나", "둘", "셋", "넷", "다섯"]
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
## can you stand there, walking over from where you are: nothing in the way, no drop, no ledge
func clear(p: Vector3) -> bool:
	if Phys.collide_at(p.x, you.pos.y + 0.45, p.z, Player.R0, 1.0) != null: return false
	var f := Phys.ground_at(p.x, you.pos.y + 0.5, p.z, 0.2); return f > you.pos.y - 1.3
## the shortest way out of what is coming (bad(p): does it reach that place?), said as you look: "왼쪽으로 피하세요!"
func aside(bad: Callable, reach := 6.6) -> String:
	var best := ""; var least := INF; var v := Vector3(you.vel.x, 0, you.vel.z)
	for w: Array in [["left", -right(), 0.0], ["right", right(), 0.0], ["back", -ahead(), 0.7], ["ahead", ahead(), 1.0]]:
		var d := 0.9; var more: float = w[2] - (0.8 if v.dot(w[1]) > 2.0 else 0.0)
		while d <= reach and d + more < least:
			var p: Vector3 = you.pos + (w[1] as Vector3) * d
			if not clear(p): break
			if not bad.call(p): least = d + more; best = w[0]; break
			d += 0.7
	return WAY[best]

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
## the warnings you stand in that strike within `soon` seconds: out of all of them at once
func tels(soon := 1.5, prio := 8.0) -> void:
	if LivingFx.cur == null or G.waits("dodge", Guide.URGENT) or not G.may(prio): _tel_seen(soon); return
	var t := LivingFx.play_t(); var due: Array = []; var on := false
	for w: Dictionary in LivingFx.cur._tels:
		if float(w.t) >= 0.0 or str(w.kind) == "glint" or float(w.strike) - t > 2.2: continue
		due.push_back(w); if float(w.strike) - t < soon and tel_on(w, you.pos, 0.35): on = true
	if on: G.order("dodge", aside(func(p: Vector3) -> bool: return due.any(func(w: Dictionary) -> bool: return tel_on(w, p, 0.5))), prio, {"urgent": true})
func _tel_seen(soon: float) -> void:   # (she keeps quiet about it: you know it by now; hurt by it, it is news again)
	if LivingFx.cur == null: return
	var t := LivingFx.play_t()
	for w: Dictionary in LivingFx.cur._tels: if float(w.t) < 0.0 and str(w.kind) != "glint" and float(w.strike) - t < soon and tel_on(w, you.pos, 0.35): G._seen["dodge"] = G.clock; return
