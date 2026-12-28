class_name WarCam
extends RefCounted
## The camera of stage 8's war ((다음 버전), the owner's: "시네마틱을 찍는 용도"). It films by itself, or flies where you send it, or goes
## along a way set down point by point:
##   auto     a shot of whatever is worth looking at (War.events), one after another, a great thing cutting in at once
##   plane, ride, front, city, unit   the same, but only shots of that kind
##   win      the flags over the towns taken, and once it is over the parade, those who look on, those who gave up (WarWin); auto too, then
##   sea      the ships, the boats that run in to land, the shore they come to (WarSea)
##   map      all of the peninsula at once from straight above, north at the top, Jeju to the Tumen in whatever part of the screen the
##            desk and the film's frame leave free (room)
##   free     your own: held keys and a turned mouse, two fingers, a pad's sticks
##   track    along the points set down (add_key), smoothly, from one to the next in its own time; kept in user://war_track.json,
##            for the film scene (tests/war_film.tscn) too
## It goes by real time, not the war's: slow motion slows the war and what is followed, not the hand that holds the camera.

const FILE := "user://war_track.json"
const MODES := ["auto", "free", "map", "front", "unit", "plane", "ride", "city", "sea", "win", "track"]
const NAME := {"auto": "자동 연출", "free": "자유 시점", "map": "전도", "front": "전선", "unit": "부대", "plane": "비행기", "ride": "미사일", "city": "도시", "sea": "바다", "win": "점령", "track": "경로 재생"}
const LENS := [[62.0, "넓게"], [44.0, "보통"], [24.0, "망원"]]
const HIGH := 740.0                 # as high as it goes: all of the land in one picture, with a phone's desk over the bottom of it (260 at first, where it was cut off)
const GREAT := 20.0                 # an event this weighty cuts in

var war: War
var mode := "auto"; var p := Vector3(-20, 60, 90); var yaw := 0.0; var pitch := -0.5; var fov := 44.0; var lens := 1
var S := {}                         # the shot that is on: {kind, ref, at, t, dur, a, r, h, w, side}
var cuts := 0; var _turn_ := 0       # (_turn_: which of the end's scenes is next)
var at := 0.0                       # the war's time as the first point was set down (the film starts there: tests/war_film.gd)
var keys: Array = []; var tk := 0.0; var playing := false; var loop := false
var held := Vector3.ZERO; var fast := false; var turn := Vector2.ZERO   # what is held: x right, y up, z ahead; a stick's turn
var room := Vector2(0.0, 1.0)       # the part of the picture's height nothing lies over, from its top (WarUi)
var steady := false                 # 움직임 줄이기: no shaking
var aspect := 16.0 / 9.0            # (the picture's width to its height)
var focus := Vector3.ZERO           # what is looked at, for the shadow picture and the sharp distance
var _look := Vector3.ZERO; var _fresh := true; var _v := Vector3.ZERO; var _seen := 0.0; var _shake := 0.0; var _t := 0.0; var R := RandomNumberGenerator.new()

func setup(w: War) -> void: war = w; S = {}; _turn_ = 0; _fresh = true; _seen = 0.0; R.seed = w.seed_ * 31 + 5
func dir() -> Vector3: return Basis.from_euler(Vector3(pitch, yaw, 0), EULER_ORDER_YXZ) * Vector3.FORWARD
func set_mode(m: String) -> void:
	if m == "track" and keys.size() < 2: return
	if m == "map": lens = 0   # (the wide lens: all of it fits)
	mode = m; S = {}; _v = Vector3.ZERO; playing = m == "track"; if playing: tk = 0.0
func zoom(i: int) -> void: lens = posmod(i, LENS.size())
## the shot let go, another taken
func next() -> void: S = {}

# ---------------- as it goes ----------------
func step(dt: float, wdt: float) -> void:
	_t += dt; var want := float(LENS[lens][0]); fov = lerpf(fov, want, 1.0 - exp(-dt * 5.0)); _shake = maxf(0.0, _shake - dt * 0.9); _shake = maxf(_shake, war.jolt)
	match mode:
		"free": _free(dt)
		"track": _track(dt)
		"map": _map(dt)
		_: _film(dt, wdt)
	if mode != "track": p.y = maxf(p.y, floor_at(p) + 0.45)
	p.x = clampf(p.x, -330.0, 330.0); p.z = clampf(p.z, -520.0, 330.0); p.y = minf(p.y, HIGH)
	var o := _hit(p, dir(), HIGH * 1.7); focus = o if o.is_finite() else p + dir() * 60.0
## the camera as it stands, shaken
func xform() -> Transform3D:
	var k := 0.0 if steady else _shake * _shake * 0.035
	return Transform3D(Basis.from_euler(Vector3(pitch + sin(_t * 41.0) * k, yaw + sin(_t * 33.0 + 1.3) * k, sin(_t * 27.0 + 0.6) * k * 0.8), EULER_ORDER_YXZ), p)
## the ground, and what stands on it, under a place
func floor_at(q: Vector3) -> float:
	var y := maxf(0.1, war.ground(q.x, q.z))
	for h in war.town.houses: if not h.down and absf(h.at.x - q.x) < h.w * 0.5 + 0.5 and absf(h.at.y - q.z) < h.d * 0.5 + 0.5: y = maxf(y, h.y + h.h)
	return y
## where a ray comes down on the land or the sea: INF, nowhere
func _hit(o: Vector3, d: Vector3, far: float) -> Vector3:
	var t := 0.0; var s := 0.5
	while t < far:
		var q := o + d * t; var y := maxf(0.1, Korea.top(q.x, q.z) if Korea.inside(q.x, q.z) else 0.0)
		if q.y <= y: return Vector3(q.x, y, q.z)
		if d.y >= 0.0 and q.y > 12.0: break
		s = clampf((q.y - y) * 0.35, 0.25, 6.0); t += s
	return Vector3.INF
func hit(o: Vector3, d: Vector3) -> Vector3: return _hit(o, d, HIGH * 1.7)

# ---------------- by hand ----------------
func _free(dt: float) -> void:
	var high := maxf(1.5, p.y - floor_at(p)); var v := clampf(high * 0.9, 5.0, 75.0) * (3.0 if fast else 1.0)
	yaw -= turn.x * dt * 1.9; pitch = clampf(pitch - turn.y * dt * 1.4, -1.5, 1.2)
	var b := Basis(Vector3.UP, yaw); var f := dir(); var to := b * Vector3(held.x, 0, 0) * v + f * held.z * v + Vector3(0, held.y * v * 0.7, 0)
	_v = _v.lerp(to, 1.0 - exp(-dt * 5.0)); p += _v * dt
func look(d: Vector2, k := 0.0032) -> void:
	_take(); yaw -= d.x * k * fov / 44.0; pitch = clampf(pitch - d.y * k * fov / 44.0, -1.5, 1.2)
func dolly(n: float) -> void: _take(); p += dir() * n * clampf((p.y - floor_at(p)) * 0.18, 0.8, 14.0)
## the land drawn along under the fingers
func pan(d: Vector2, h: float) -> void:
	_take(); var k := 2.0 * tan(deg_to_rad(fov) * 0.5) * maxf(3.0, p.y) / maxf(h, 1.0) / maxf(0.35, -sin(pitch)); var b := Basis(Vector3.UP, yaw); p -= b * Vector3(d.x, 0, d.y) * k
## a hand on it: from whatever it was filming, free from there
func _take() -> void:
	if mode != "free": set_mode("free")

# ---------------- all of it ----------------
const MAP_N := -326.0; const MAP_S := 132.0; const MAP_W := 300.0   # (from beyond the Tumen's bend to south of Jeju; from the Yalu's mouth to Dokdo)
## from straight above, as high as shows it all: slowly up to it from where the camera was
func _map(dt: float) -> void:
	var t := tan(deg_to_rad(float(LENS[lens][0])) * 0.5); var free := clampf(room.y - room.x, 0.3, 1.0)
	var h := minf(maxf((MAP_S - MAP_N) / free, MAP_W / maxf(aspect, 0.4)) / (2.0 * t), HIGH); var a := 2.0 * t * h
	var to := Vector3(-12.0, h, (MAP_N + MAP_S) * 0.5 + (0.5 - (room.x + room.y) * 0.5) * a)
	var k := 1.0 - exp(-dt * 2.2); p = to if _fresh else p.lerp(to, k); yaw = 0.0 if _fresh else lerp_angle(yaw, 0.0, k); pitch = -PI * 0.5 + 0.0005 if _fresh else lerpf(pitch, -PI * 0.5 + 0.0005, k); _fresh = false

# ---------------- filming ----------------
func _aim(to: Vector3, look_at_: Vector3, dt: float, k := 3.0, kl := 5.0) -> void:
	if _fresh: p = to; _look = look_at_; _fresh = false
	else: p = p.lerp(to, 1.0 - exp(-dt * k)); _look = _look.lerp(look_at_, 1.0 - exp(-dt * kl))
	var d := _look - p; if d.length() < 0.01: return
	yaw = atan2(-d.x, -d.z); pitch = clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.5, 1.4)
func _film(dt: float, wdt: float) -> void:
	if not S.is_empty(): S.t += dt
	var big := {}
	for e: Dictionary in war.events: if e.t > _seen and e.w >= GREAT: big = e
	if not big.is_empty() and mode == "auto": _seen = big.t; _cut(_of(big))
	elif S.is_empty() or S.t > S.dur or not _live(): _cut(_choose())
	_pose(dt, wdt)
func _cut(s: Dictionary) -> void:
	if s.is_empty(): s = _wide()
	s.t = 0.0; S = s; _fresh = true; cuts += 1
func _live() -> bool:
	match str(S.kind):
		"chase", "beside": return (S.ref as WarAir.Craft) in war.air.planes
		"ride": return (S.ref as War.Shot) in war.shots or S.has("end")
		"unit": return (S.ref as War.Unit).alive or S.t < 3.0
		"nuke": return is_instance_valid(S.ref)
		"ship": return (S.ref as WarSea.Hull).alive or S.t < 5.0
		"boat": return (S.ref as WarSea.Landing) in war.sea.landings and (S.ref as WarSea.Landing).st == "run"
	return true
func _shot(kind: String, ref, at: Vector3, dur: float) -> Dictionary: return {"kind": kind, "ref": ref, "at": at, "t": 0.0, "dur": dur, "a": R.randf_range(0, TAU), "w": R.randf_range(0.05, 0.12) * (1.0 if R.randf() < 0.5 else -1.0), "r": 16.0, "h": 7.0, "side": 1.0 if R.randf() < 0.5 else -1.0}
## the shot of a thing that has happened
func _of(e: Dictionary) -> Dictionary:
	var ref = e.ref
	match str(e.kind):
		"nuke": var s := _shot("nuke", ref, e.at, 15.0); return s
		"missile": return _shot("ride", ref, e.at, 40.0)
		"plane", "crash": return _shot("chase" if R.randf() < 0.65 else "beside", ref, e.at, 7.0) if ref in war.air.planes else {}
		"mark": return _still(e.at, 13.0, 6.0, 6.5)
		"town_falls": return _still(e.at, 11.0, 4.5, 5.0)
		"town":
			if (ref as War.Town).side == 0: return _flag(ref)
			var s := _shot("orbit", null, e.at, 7.0); s.r = 24.0; s.h = 13.0; return s
		"ship": return _shot("ship", ref, e.at, 8.0)
		"landing": return _shot("boat", ref, e.at, 11.0)
		"beach": return _beach(ref)
		"guns": var s := _shot("unit", ref, e.at, 6.0); s.r = 6.5; return s
		"fight": return _shot("unit", ref, e.at, 7.0)
		"burst": return _still(e.at, 15.0, 6.0, 5.0)
		"end": var s := _shot("orbit", null, e.at, 9.0); s.r = 95.0; s.h = 62.0; s.a = 0.5; s.w = 0.05; return s   # (all of the North, as it opened on the line)
	return {}
func _still(at: Vector3, r: float, h: float, dur: float) -> Dictionary: var s := _shot("orbit", null, at, dur); s.r = r; s.h = h; s.w *= 0.6; return s
func _wide() -> Dictionary:
	var t: War.Town = war.towns[R.randi() % war.towns.size()]; var s := _shot("orbit", null, Vector3(t.p.x, 2, t.p.y), 8.0); s.r = 40.0; s.h = 24.0; return s
## a flag going up over a town taken: close under it, from where no house is in the way
func _flag(t: War.Town, r := 6.2) -> Dictionary: return _pole(war.win.flag_of(t), r)
func _pole(f: Dictionary, r := 6.2) -> Dictionary:
	var foot := Vector3(f.at.x, Korea.top(f.at.x, f.at.y), f.at.y); var s := _shot("flag", f, foot, 9.0); s.r = r * (1.35 if float(f.w) > 2.0 else 1.0); var best := -1.0
	for i in 12:
		var a := TAU * i / 12.0 + 0.2; var c := foot + Vector3(sin(a) * s.r, 1.5, cos(a) * s.r); var free := 0.0
		for q in range(1, 9): var p := foot.lerp(c, q / 8.0) + Vector3(0, 0.6, 0); if floor_at(p) < p.y: free += 1.0
		for m: Dictionary in war.K.marks:   # (nor a landmark)
			var e := Vector2(m.at.x, m.at.z); if m.up and Geometry2D.get_closest_point_to_segment(e, f.at + Vector2(float(f.w) * 0.5, 0), Vector2(c.x, c.z)).distance_to(e) < float(m.r) * 0.8 + float(f.w) * 0.5: free -= 5.0
		free += 1.2 * cos(a); if free > best: best = free; s.a = a   # (from the south if it is all one: the light is there)
	s.w *= 0.7; return s
## the end's scenes, one after another
func _victory() -> Dictionary:
	var W := war.win; _turn_ += 1; var north := war.towns.filter(func(t: War.Town) -> bool: return t.side == 0 and t.was == 1 and t.main)
	if war.over < 0: return _flag(north[R.randi() % north.size()]) if not north.is_empty() else _wide()
	match (_turn_ - 1) % 8:
		0: return _stand(Vector3(-90.75, 1.0, -141.7), Vector3(-91.4, 0.75, -150.0), Vector3(0, 0, -1.4), 9.0)      # (down the avenue, as they come)
		1, 5:
			var t: War.Town = north[R.randi() % north.size()]; var l: Array = W.given.get(t.i, [])
			if l.is_empty(): return _flag(t)
			var m: WarWin.Man = l[0]; var s := _still(Vector3(m.p.x, Korea.top(m.p.x, m.p.y), m.p.y), 3.4, 1.7, 7.0); s.a = m.yaw + PI + 0.5; return s
		2: var s := _shot("march", null, Vector3.ZERO, 10.0); s.g0 = W.gone; s.far = 2.6; s.out = 1.9; s.up = 1.25; return s   # (going along the avenue beside whoever is on it)
		3: for t in war.towns: if t.name == "평양": return _flag(t, 5.2)
		4: return _stand(Vector3(-91.2, 4.6, -138.2), Vector3(-91.6, 0.6, -147.5), Vector3(0, -1.6, 0.0), 9.0)        # (all of the avenue, from over its end)
		6: var s := _shot("march", null, Vector3.ZERO, 10.0); s.g0 = W.gone; s.far = 4.6; s.out = 0.7; s.up = 2.3; return s    # (before them, looking back over them)
		_:
			var up := war.units.filter(func(u: War.Unit) -> bool: return u.alive and u.side == 0 and u.kind == "inf"); if up.is_empty() or R.randf() < 0.5: return _pole(war.K.flags[4], 7.0)
			var u: War.Unit = up[R.randi() % up.size()]; return _still(Vector3(u.p.x, war.ground(u.p.x, u.p.y), u.p.y), 3.8, 1.6, 7.0)
	return _wide()
## from one place at another, moving a little by `by`
func _stand(from: Vector3, to: Vector3, by: Vector3, dur: float) -> Dictionary: var s := _shot("stand", null, to, dur); s.from = from; s.by = by; return s
func _choose() -> Dictionary:
	if mode == "win" or (mode == "auto" and war.over >= 0): return _victory()
	match mode:
		"plane":
			var l := war.air.planes.filter(func(a: WarAir.Craft) -> bool: return a.alive and a != S.get("ref"))
			if not l.is_empty(): return _shot("chase" if R.randf() < 0.6 else "beside", l[R.randi() % l.size()], Vector3.ZERO, 14.0)
		"ride":
			var l := war.shots.filter(func(s: War.Shot) -> bool: return s.kind in ["ballistic", "abomb", "rocket"] and s.t >= 0.0 and s.t < s.T * 0.4)
			if not l.is_empty(): l.sort_custom(func(a: War.Shot, b: War.Shot) -> bool: return a.T > b.T); return _shot("ride", l[0], Vector3.ZERO, 40.0)
			return _guns()
		"unit": return _fighters()
		"front": var s := _front(); if not s.is_empty(): return s
		"sea": var s := _sea(); if not s.is_empty(): return s
		"city":
			var l := war.towns.filter(func(t: War.Town) -> bool: return Korea.towns()[t.i][3] > 2); l.sort_custom(func(a: War.Town, b: War.Town) -> bool: return a.hold < b.hold)
			var t: War.Town = l[R.randi() % (4 if l[0].hold < 1.0 else l.size())]; var s := _shot("orbit", null, Vector3(t.p.x, 2.5, t.p.y), 9.0); s.r = 22.0; s.h = R.randf_range(8, 16); return s
		_:
			if war.time < 7.0 and cuts == 0: var s := _shot("orbit", null, Vector3(-8, 0, -98), 7.0); s.r = 95.0; s.h = 62.0; s.a = 1.35; s.w = 0.05; return s   # (it opens on the whole line)
			var best := {}; var bw := 0.0
			for e: Dictionary in war.events:
				if war.time - e.t > 6.0 or e.t <= _seen or e.w >= GREAT: continue
				var w: float = e.w * R.randf_range(0.5, 1.5) * (0.35 if str(e.kind) == str(S.get("what", "")) else 1.0); if w > bw: bw = w; best = e
			if not best.is_empty() and R.randf() < 0.85: _seen = best.t; var s := _of(best); if not s.is_empty(): s.what = best.kind; return s
			return _front() if R.randf() < 0.6 else _fighters()
	return _wide()
## the sea: a landing if there is one, else a ship, one that fights before one that does not
func _sea() -> Dictionary:
	var l := war.sea.landings.filter(func(q: WarSea.Landing) -> bool: return q.st == "run")
	if not l.is_empty(): return _shot("boat", l[0], Vector3.ZERO, 10.0) if R.randf() < 0.5 else _beach(l[0])
	var s := war.sea.ships.filter(func(q: WarSea.Hull) -> bool: return q.alive and q != S.get("ref")); if s.is_empty(): return {}
	var f := s.filter(func(q: WarSea.Hull) -> bool: return q.foe != null or q.job == "land"); if not f.is_empty(): s = f
	return _shot("ship", s[R.randi() % s.size()], Vector3.ZERO, 9.0)
## from low over the water beside where they come in, along the shore (on it, it stood in the smoke of what falls there)
func _beach(l: WarSea.Landing) -> Dictionary:
	var c := l.dir.orthogonal() * (1.0 if R.randf() < 0.5 else -1.0); var a := l.shore - l.dir * 7.0 + c * 12.0; var s := _stand(Vector3(a.x, war.ground(a.x, a.y) + 2.6, a.y), Vector3(l.shore.x - l.dir.x * 0.5, 0.5, l.shore.y - l.dir.y * 0.5), Vector3(-c.x, 0.0, -c.y) * 2.2, 9.0); s.name = "%s 상륙작전" % l.name; return s
func _guns() -> Dictionary:
	var l := war.units.filter(func(u: War.Unit) -> bool: return u.alive and u.kind in ["mlrs", "spg", "tel"] and u.foe != null)
	if l.is_empty(): return _wide()
	var s := _shot("unit", l[R.randi() % l.size()], Vector3.ZERO, 5.0); s.r = 6.5; return s
func _fighters() -> Dictionary:
	var l := war.units.filter(func(u: War.Unit) -> bool: return u.alive and u.foe != null and u.kind in ["inf", "tank"] and u != S.get("ref"))
	return _wide() if l.is_empty() else _shot("unit", l[R.randi() % l.size()], Vector3.ZERO, 8.0)
## low along where they meet
func _front() -> Dictionary:
	var l := war.units.filter(func(u: War.Unit) -> bool: return u.alive and u.foe != null and u.kind in ["inf", "tank"])
	if l.is_empty(): return {}
	var u: War.Unit = l[R.randi() % l.size()]; var s := _shot("fly", null, Vector3(u.p.x, 0, u.p.y), 8.0); s.a = R.randf_range(-0.5, 0.5) + (0.0 if R.randf() < 0.5 else PI); s.h = R.randf_range(4.5, 9.0); return s
func _pose(dt: float, _wdt: float) -> void:
	var k: float = S.t / S.dur
	match str(S.kind):
		"orbit":
			var a: float = S.a + S.w * S.t; var at: Vector3 = S.at; _aim(at + Vector3(sin(a) * S.r, S.h + maxf(0.0, floor_at(at) - 2.0), cos(a) * S.r) * Vector3(1.0 - 0.1 * k, 1.0 - 0.12 * k, 1.0 - 0.1 * k), at + Vector3(0, 0.8, 0), dt, 6.0)
		"stand": _aim((S.from as Vector3) + (S.by as Vector3) * k, S.at, dt, 6.0, 6.0)
		"flag":
			var f: Dictionary = S.ref; var a: float = S.a + S.w * S.t; var foot: Vector3 = S.at; var top: Vector3 = (f.node as Node3D).position; top.x = foot.x
			_aim(foot + Vector3(sin(a) * S.r, 1.5, cos(a) * S.r), foot.lerp(top, 0.72) + Vector3(0, 0.2, 0), dt, 5.0, 3.0)
		"march":   # (going with them while they are on the avenue)
			var w := WarWin.way(3.2 + war.win.gone - float(S.g0)); var o: Vector2 = w[0]; var h := Vector2(-sin(w[1]), -cos(w[1])); var out := Vector2(-h.y, h.x) * -1.0
			var c := o + h * float(S.far) + out * float(S.out); _aim(Vector3(c.x, S.up, c.y), Vector3(o.x, 0.72, o.y), dt, 4.0, 5.0)
		"fly":
			var d := Vector3(cos(S.a), 0, sin(S.a)); var at: Vector3 = S.at + d * (S.t - S.dur * 0.6) * 7.0 + Vector3(0, 0, 9.0 * S.side); at.y = war.ground(at.x, at.z) + S.h
			var to: Vector3 = at + d * 12.0 + Vector3(0, 0, -11.0 * S.side); to.y = war.ground(to.x, to.z) + 0.5; _aim(at, to, dt, 2.2, 2.2)
		"chase", "beside":
			var a: WarAir.Craft = S.ref; var big := 1.7 if a.kind in ["stealth", "il28", "an2"] else 1.0; var s: Vector3 = a.f.cross(Vector3.UP).normalized() * S.side
			var q: Vector3 = (a.p - a.f * 5.2 * big + Vector3(0, 1.5 * big, 0) + s * 1.1) if S.kind == "chase" else (a.p + s * 4.6 * big + a.f * 1.6 + Vector3(0, 0.7, 0)); _aim(q, a.p + a.f * (7.0 if S.kind == "chase" else 0.0), dt, 9.0, 12.0)
			if S.kind == "chase" and a.job == "bomb" and a.kt == 0.0: S.dur = minf(S.dur, S.t + 2.5)
		"ride":
			var s: War.Shot = S.ref
			if s in war.shots:
				if s.kind == "abomb": _aim(s.p + Vector3(sin(S.a), 0.62, cos(S.a)) * 3.6, s.p + Vector3(0, -0.8, 0), dt, 14.0, 16.0)   # (from over it, the town below)
				elif s.t < 2.4 and s.kind == "ballistic": _aim(Vector3(s.a.x + sin(S.a) * 11.0, s.a.y + 0.8, s.a.z + cos(S.a) * 11.0), s.p, dt, 4.0, 9.0)   # (seen off from the ground)
				else:
					if not S.has("on"): S.on = true; _fresh = true
					var up := Vector3.UP if absf(s.f.y) < 0.95 else Vector3.BACK; var r: Vector3 = s.f.cross(up).normalized() * S.side; _aim(s.p - s.f * 4.4 + r * 1.7 + Vector3(0, 1.1, 0), s.p + s.f * 4.0, dt, 12.0, 14.0)
				S.at = s.p; S.back = s.f
			elif not S.has("end"): S.end = true; S.dur = S.t + 3.5; S.away = p + Vector3(0, 7.0, 0) - (S.back as Vector3) * Vector3(12, 0, 12)
			else: _aim(S.away, S.at, dt, 2.5, 5.0)
		"unit":
			var u: War.Unit = S.ref; var g := war.ground(u.p.x, u.p.y); var a: float = u.aim + S.side * (0.5 + 0.35 * k); var r: float = 4.4 if u.kind == "inf" else (6.0 if u.kind == "tank" else S.r)
			if u.kind in ["mlrs", "spg", "tel", "sam"]: a = u.aim + S.side * (2.2 - 0.3 * k)
			var at := Vector3(u.p.x, g + 0.5, u.p.y); var c := at + Vector3(sin(a) * r, r * 0.36, cos(a) * r); c.y = maxf(c.y, war.ground(c.x, c.z) + 0.8); _aim(c, at + Vector3(-sin(u.aim), 0.12, -cos(u.aim)) * (r * 0.8 if not u.kind in ["mlrs", "spg", "tel", "sam"] else 0.0), dt, 3.0, 4.0)
		"ship":   # (low beside it, going with it)
			var q: WarSea.Hull = S.ref; var a: float = q.yaw + S.side * (0.75 + 0.5 * k); var r := 3.2 + float(q.K.l) * 0.95; var o := Vector3(q.p.x, 0.5, q.p.y)
			_aim(o + Vector3(-sin(a) * r, r * 0.26 + 0.3, -cos(a) * r), o + Vector3(sin(q.yaw), 0, cos(q.yaw)) * float(q.K.l) * -0.08, dt, 4.0, 5.0)
		"boat":   # (over the boats' sterns, the shore before them)
			var l: WarSea.Landing = S.ref; var m := Vector2.ZERO; var n := 0; for b in l.boats: if b.alive and b.wait <= 0.0 and b.st != "gone" and b.kind == "kaav": m += b.p; n += 1
			m = m / n if n > 0 else l.shore; var c := l.dir.orthogonal() * float(S.side); var from := m - l.dir * (7.0 - 2.0 * k) + c * (4.5 - 3.0 * k)
			_aim(Vector3(from.x, 2.7 - 0.6 * k, from.y), Vector3(m.x + l.dir.x * 5.0, 0.5, m.y + l.dir.y * 5.0), dt, 3.0, 4.0)
		"nuke":
			var n: WarNuke = S.ref; var far: float = n.S * (7.6 if S.t < 6.5 else 4.4) + 14.0; if S.t > 6.5 and not S.has("two"): S.two = true; _fresh = true; S.a += 1.9
			var a: float = S.a + S.w * 0.4 * S.t; var y := n.S * (1.5 if S.t < 6.5 else 0.28) + 3.0; var tall := minf(n.high(), 3.0 + n.t * n.S * 0.42)
			var c := Vector3(S.at.x + sin(a) * far, y, S.at.z + cos(a) * far); c.y = maxf(c.y, floor_at(c) + 1.6); _aim(c, Vector3(S.at.x, tall * 0.55, S.at.z), dt, 1.5, 1.2)

## who is in the picture, for its caption: "" or a line
func caption() -> String:
	if mode == "free" or mode == "track" or S.is_empty(): return ""
	match str(S.kind):
		"unit": return who(S.ref)
		"stand", "march": return str(S.get("name", "평양 · 국군 행진"))
		"ship": var q: WarSea.Hull = S.ref; return "%s %s" % ["해군" if q.side == 0 else War.SIDE[1], q.K.name]
		"boat": return "%s 상륙작전" % (S.ref as WarSea.Landing).name
		"flag": var t := war._town_at(S.at); return t.name if t != null and t.p.distance_to(Vector2(S.at.x, S.at.z)) < t.r + 12.0 else ""
		"chase", "beside": var a: WarAir.Craft = S.ref; return "%s %s" % [War.SIDE[a.side], WarAir.NAME[a.kind]]
		"orbit": var t := war._town_at(S.at); return t.name if t != null and t.p.distance_to(Vector2(S.at.x, S.at.z)) < t.r + 6.0 else ""
	return ""
static func who(u: War.Unit) -> String:
	var men := Soldiers.of(u.side); if u.who >= men.size(): return "해병대" if u.has_meta("sea") and u.side == 0 else War.SIDE[u.side] + (" 상륙병" if u.has_meta("sea") else " 낙하산병")
	var m: Dictionary = men[u.who]; return "%s %s · %s %s · 고향 %s" % [m.name, m.rank, War.SIDE[u.side], u.K.name, m.city]
## the unit nearest the middle of the picture
func aimed() -> War.Unit:
	if not S.is_empty() and S.kind == "unit" and mode != "free": return S.ref
	var o: War.Unit = null; var bd := 0.24; var f := dir()
	for u in war.units:
		if not u.alive or u.who >= 100: continue
		var d := Vector3(u.p.x, war.ground(u.p.x, u.p.y), u.p.y) - p; var a := f.angle_to(d) + d.length() * 0.0006; if a < bd: bd = a; o = u
	return o

# ---------------- a way set down beforehand ----------------
func add_key() -> int:
	var t := 0.0; if keys.is_empty(): at = war.time
	if not keys.is_empty(): var l: Dictionary = keys[-1]; t = float(l.t) + clampf(_v3(l.p).distance_to(p) / 14.0, 2.0, 9.0)
	keys.push_back({"t": t, "p": [p.x, p.y, p.z], "yaw": yaw if keys.is_empty() else float(keys[-1].yaw) + wrapf(yaw - float(keys[-1].yaw), -PI, PI), "pitch": pitch, "fov": fov}); save(); return keys.size()
func drop_keys() -> void: keys = []; save(); if mode == "track": set_mode("free")
func save(file := FILE) -> void:
	var f := FileAccess.open(file, FileAccess.WRITE); if f != null: f.store_string(JSON.stringify({"plan": war.plan, "seed": war.seed_, "at": at, "orders": war.orders, "keys": keys}))
func read(file := FILE) -> bool:
	if not FileAccess.file_exists(file): return false
	var j = JSON.parse_string(FileAccess.get_file_as_string(file)); if not (j is Dictionary and j.get("keys") is Array): return false
	var l := (j.keys as Array).filter(func(k) -> bool: return k is Dictionary and k.has_all(["t", "p", "yaw", "pitch", "fov"]) and k.p is Array and k.p.size() == 3); if l.size() != j.keys.size(): return false
	keys = l; at = float(j.get("at", 0.0)); return true
static func _v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func length() -> float: return 0.0 if keys.is_empty() else float(keys[-1].t)
func _track(dt: float) -> void:
	if keys.size() < 2: set_mode("free"); return
	if playing: tk += dt
	if tk >= length():
		tk = length(); playing = false
		if loop: tk = 0.0; playing = true
	pose_at(tk)
	if not playing: mode = "free"; S = {}; _v = Vector3.ZERO
func pose_at(t: float) -> void:
	var i := 0
	while i < keys.size() - 2 and float(keys[i + 1].t) <= t: i += 1
	var a: Dictionary = keys[i]; var b: Dictionary = keys[i + 1]; var z: Dictionary = keys[maxi(0, i - 1)]; var c: Dictionary = keys[mini(keys.size() - 1, i + 2)]; var k := clampf((t - float(a.t)) / maxf(0.01, float(b.t) - float(a.t)), 0.0, 1.0)
	if i == 0 and i == keys.size() - 2: k = smoothstep(0.0, 1.0, k)
	p = _v3(a.p).cubic_interpolate(_v3(b.p), _v3(z.p), _v3(c.p), k); yaw = cubic_interpolate(float(a.yaw), float(b.yaw), float(z.yaw), float(c.yaw), k); pitch = clampf(cubic_interpolate(float(a.pitch), float(b.pitch), float(z.pitch), float(c.pitch), k), -1.5, 1.4); fov = lerpf(float(a.fov), float(b.fov), k)
