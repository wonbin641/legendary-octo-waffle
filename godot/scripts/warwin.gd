class_name WarWin
extends Node3D
## What is seen of stage 8's war as the towns are taken and once it is over (1.117.0, the owner's pick: "도시마다 태극기가 올라가고, 남은
## 북한군이 백기를 들고, 평양에서 국군이 행진해요"):
##   fallen   a town has changed hands: the holder's flag goes up its pole; the North's men in a town of theirs come out with their hands up,
##            a white flag before them, two of the South's by them
##   begin    all of it is taken: every unit of the North's that is left gives up where it is, the South's foot throw their rifles up
##            (War._draw_unit), and the parade goes round and round in Pyongyang (Korea.PARADE), past the flag and those who look on
##   hit      a burst or a bomb there all the same (the director's): whoever is near lies where he stood
## None of it has a part in the fight, and its chances are its own: the war of a number goes the same with it.

const RISE := 7.0; const RISE_AT := 1.0          # a flag begins to climb so long after the town is taken, and is so long about it
const OUT := 4.0                                  # those who give up walk out in this
const PACE := 0.42                                # the parade's (m/s): two steps of 0.21 m a second, a step to each beat of its music
const POSES := 8; const MEN := 460; const LOOKERS := 84
## the parade from its head: [what, how long a stretch of the way it takes]. men: four abreast, five deep
const COLUMN := [["colours", 1.7], ["men", 2.9], ["men", 2.9], ["colours", 1.7], ["men", 2.9], ["men", 2.9], ["tank", 2.0], ["tank", 2.0], ["tank", 2.0], ["tank", 2.0], ["spg", 2.3], ["spg", 2.3], ["mlrs", 2.3], ["sam", 2.3], ["tel", 3.0]]

class Man:
	var mm: MultiMesh; var i: int; var p: Vector2; var y := 0.0; var yaw := 0.0; var dead := false
	var s := 0.0; var x := 0.0; var from := Vector2.ZERO; var t := 99.0; var hop := 0.0

var war: War; var K: Korea; var on := false; var gone := 0.0       # (the parade is on; how far it has come, metres)
var beat := -1.0                                  # where its music is (WarUi, at the war's own speed): the steps fall on it
var poles := {}                                   # town -> its flag (KoreaArt.pole)
var given := {}                                   # town -> those who came out there
var rising: Array = []                            # [{f, t}]
var column: Array[Man] = []; var lookers: Array[Man] = []; var colours: Array = []   # (colours: the flags carried, [node, Man])
var _spots := {}; var _mm := {}; var _used := {}; var _t := 0.0; var _yielded := 0; var _rng := RandomNumberGenerator.new(); var _carts: Array = []

func setup(w: War) -> void:
	war = w; K = w.K; name = "Win"; _rng.seed = 88
	for q: Array in [["yield", 1, MEN], ["white", 1, 120], ["guard", 0, 48]]: _mm[q[0]] = _field(WarArt.mesh("inf" if q[0] == "guard" else q[0], q[1]), q[2]); _used[q[0]] = 0
func _field(m: Mesh, n: int) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = m; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, War.GONE); mm.set_instance_color(i, Color.WHITE)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = KoreaArt.mat(); mi.custom_aabb = AABB(Vector3(-600, -50, -800), Vector3(1200, 600, 1500)); add_child(mi); MoonShadow.caster(mi); return mm

# ---------------- a town taken ----------------
## where a town's pole stands, and where those who give up do: open, level ground near its middle, looked for once
func spots(t: War.Town) -> Array:
	if not _spots.has(t.i): var a := _open(t.p, 0.55, Vector2.INF); _spots[t.i] = [a, _open(a, 1.0, a)]
	return _spots[t.i]
func _open(c: Vector2, r: float, off: Vector2) -> Vector2:
	for ring in 24:
		for q in 12:
			var p := c + Vector2.from_angle(TAU * q / 12.0 + 0.4) * (0.5 + ring * 0.5)
			if Korea.inside(p.x, p.y) and Korea.flat(p.x, p.y, r) > 0 and K.clear_of(p.x, p.y, r) and (not off.is_finite() or p.distance_to(off) > 1.5) and _off(p) > 1.4: return p
	return c
## the flag that is a town's: the great one that stands there already (Seoul, Pyongyang), else its own, put up the first time it is wanted
func flag_of(t: War.Town) -> Dictionary:
	for f: Dictionary in K.flags: if t.p.distance_to(f.at) < t.r + 4.0: return f
	if not poles.has(t.i): var p: Vector2 = spots(t)[0]; poles[t.i] = KoreaArt.pole(K, self, Vector3(p.x, Korea.top(p.x, p.y), p.y), 3.6, 1.35)
	return poles[t.i]
func fallen(t: War.Town) -> void:
	_up(flag_of(t), t.side == 1)
	for m: Man in given.get(t.i, []): if not m.dead: m.mm.set_instance_transform(m.i, War.GONE)
	given.erase(t.i)
	if t.side == 0 and t.was == 1: _give_up(t)
func _up(f: Dictionary, north: bool) -> void:
	KoreaArt.hoist(f, north); rising = rising.filter(func(r: Dictionary) -> bool: return not is_same(r.f, f)); rising.push_back({"f": f, "t": -RISE_AT}); _climb(f, 0.0)
func _climb(f: Dictionary, k: float) -> void: (f.node as Node3D).position.y = lerpf(Korea.top(f.at.x, f.at.y) + float(f.w) * 0.36 + 0.25, f.y, k)
func _take(what: String, n: int) -> int:
	var i: int = _used[what]; if i + n > (_mm[what] as MultiMesh).instance_count: return -1
	_used[what] = i + n; return i
func _new(what: String, p: Vector2, yaw: float) -> Man:
	var i := _take(what, 1); if i < 0: return null
	var m := Man.new(); m.mm = _mm[what]; m.i = i; m.p = p; m.yaw = yaw; return m
## six come out of the nearest house still standing (or from behind the pole), in two rows before it, one with the white flag; two of the South's look on
func _give_up(t: War.Town) -> void:
	var c: Vector2 = spots(t)[1]; var door := c + Vector2(0, -2.5); var bd := 7.0; var l := []
	for h in war.town.houses: if not h.down and h.at.distance_to(c) < bd: bd = h.at.distance_to(c); door = h.at + (c - h.at).normalized() * (maxf(h.w, h.d) * 0.5 + 0.2)
	var yaw := atan2(-(c.x - door.x), -(c.y - door.y)); var side := Vector2(cos(yaw), -sin(yaw)); var ahead := Vector2(-sin(yaw), -cos(yaw))
	for q in 9:
		var what: String = "yield" if q < 6 else ("white" if q == 6 else "guard"); var o: Vector2 = side * ((q % 3 - 1) * 0.42) - ahead * (floori(q / 3.0) * 0.42)
		if q == 6: o = side * -0.42 + ahead * 0.02
		elif q > 6: o = side * (0.95 if q == 7 else -0.95) + ahead * 0.35
		var m := _new(what, c + o, yaw if q < 7 else yaw + (PI * 0.5 + 0.4) * (1.0 if q == 7 else -1.0)); if m == null: continue
		if q < 7: m.from = door + o * 0.35; m.t = -0.12 * q if q < 6 else 0.0
		l.push_back(m); _stand(m, 0.36 if what == "white" else 0.0)
	given[t.i] = l
func _stand(m: Man, up := 0.0) -> void:
	var p := m.p; var yaw := m.yaw; var hop := 0.0
	if m.t < OUT: var k := smoothstep(0.0, 1.0, clampf(m.t / OUT, 0.0, 1.0)); p = m.from.lerp(m.p, k); hop = absf(sin(m.t * 8.0)) * 0.03
	m.y = Korea.top(p.x, p.y) + up; m.mm.set_instance_transform(m.i, Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, m.y + hop, p.y)))

# ---------------- all of it taken ----------------
func begin() -> void:
	on = true; gone = 0.0; _t = 0.0
	for f: Dictionary in K.flags: if f.north: _up(f, false)   # (Paektu's)
	for u in war.units:   # (those who give up walk no more: whoever of them is on the parade's way is beside it)
		if u.side == 1 and u.alive: var a := aside(u.p); if not a.is_empty(): u.p = a[0]; u.fresh = true; for n in int(u.K.n): var s := war.spot(u, n); u.ys[n] = war.ground(s.x, s.y)
	(war._mm.inf0 as MultiMesh).mesh = WarArt.mesh("inf_up", 0); _clear_way(); _form(); _look_on(); step(0.0)
## how far a place is from the parade's way
func _off(p: Vector2) -> float:
	if p.x < -103.0 or p.x > -87.0 or p.y < -156.0 or p.y > -136.0: return 9.0
	var d := INF; for i in range(0, Korea.parade().size(), 4): d = minf(d, Korea.parade()[i].distance_squared_to(p))
	return sqrt(d)
## the way out of it for whoever stands on it: [] if he does not
func aside(p: Vector2) -> PackedVector2Array:
	if not on or _off(p) > 3.0: return PackedVector2Array()
	for ring in 12:
		for q in 12: var o := p + Vector2.from_angle(TAU * q / 12.0) * (2.0 + ring); if _off(o) > 3.5 and Korea.inside(o.x, o.y) and not Korea.roads.is_point_solid(Korea.road_cell(o)) and Korea.level(o.x, o.y) > 0: return PackedVector2Array([o])
	return PackedVector2Array()
## what lies on the way is cleared from it: rubble, wrecks, what still burns
func _clear_way() -> void:
	var T := war.town
	for i in T.pos.size(): if T.state[i] == 2 and _off(Vector2(T.pos[i].x, T.pos[i].z)) < 1.8: T.state[i] = 3; T.mm.set_instance_transform(i, War.GONE)
	war.fires = war.fires.filter(func(f: Array) -> bool: return _off(Vector2(f[0].x, f[0].z)) > 1.8)
	for u in war.units:
		for n in int(u.K.n):
			if u.alive and u.dead[n] == 0: continue
			for k: String in [u.kind + str(u.side), u.kind + str(u.side) + "t"]:
				if war._mm.has(k) and war._mm[k] is MultiMesh: var o: Vector3 = (war._mm[k] as MultiMesh).get_instance_transform(u.first + n).origin; if _off(Vector2(o.x, o.z)) < 1.8: (war._mm[k] as MultiMesh).set_instance_transform(u.first + n, War.GONE)
func _form() -> void:
	column.clear(); colours.clear(); _carts.clear(); var men := 0; var many := {}; var s := 0.0
	for q: Array in COLUMN:
		if q[0] == "men": men += 20
		elif q[0] == "colours": men += 3
		else: many[q[0]] = int(many.get(q[0], 0)) + 1
	_mm.march = _field(WarArt.mesh("march0", 0), men); _used.march = 0
	for k: String in many: _mm[k] = _field(WarArt.mesh(k, 0), many[k]); _used[k] = 0; _mm[k + "t"] = _field(WarArt.mesh(War.AIM[k][0], 0), many[k])
	for q: Array in COLUMN:
		match str(q[0]):
			"men": for i in 20: _join("march", s + 0.2 + (i / 4) * 0.46, (i % 4 - 1.5) * 0.36)
			"colours":
				for i in 3: _join("march", s + 0.3 + (0.35 if i != 1 else 0.0), (i - 1) * 0.5)
				var m: Man = column[-2]; var post := MeshInstance3D.new(); var k := ArtKit.new(); k.paint("b98a4a", 0.2, 0.6); k.cyl(0.014, 0.012, 1.35, 6); k.paint("e0b040", 0.7, 0.3); k.ball(Vector3(0, 1.37, 0), Vector3.ONE * 0.03, 6, 5); post.mesh = k.mesh(); post.material_override = KoreaArt.mat(); add_child(post)
				var n := K.flags.size(); KoreaArt._raise(K, Vector3.ZERO, 0.84); var f: Node3D = K.flags[n].node; K.flags.remove_at(n); f.reparent(post, false); f.position = Vector3(0.44, 1.05, 0); colours.push_back([post, m])
			_: _join(str(q[0]), s + float(q[1]) * 0.5, 0.0)
		s += float(q[1])
func _join(what: String, s: float, x: float) -> void: var m := _new(what, Vector2.ZERO, 0.0); m.s = s; m.x = x; column.push_back(m); if what != "march": _carts.push_back([m, what])
## those who look on, along both sides of the avenue
func _look_on() -> void:
	lookers.clear()
	var coats := WarArt.COATS.size(); for k in coats: _mm["civ%d" % k] = _field(WarArt.mesh("civ%d" % k, 0), ceili(LOOKERS / float(coats))); _used["civ%d" % k] = 0
	var who := range(LOOKERS); for i in range(LOOKERS - 1, 0, -1): var j := _rng.randi() % (i + 1); var a: int = who[i]; who[i] = who[j]; who[j] = a
	for i in LOOKERS:
		var east := i % 2 == 0; var p := Vector2(-91.4 + (1.0 if east else -1.0) * (1.28 + (i / 2 % 3) * 0.3 + _rng.randf_range(-0.05, 0.05)), -150.6 + (i / 2) * 0.205 + _rng.randf_range(-0.05, 0.05))
		var m := _new("civ%d" % (int(who[i]) % coats), p, (PI * 0.5 if east else -PI * 0.5) + _rng.randf_range(-0.3, 0.3)); if m == null or Korea.level(p.x, p.y) == 0: continue
		m.y = Korea.top(p.x, p.y); m.hop = _rng.randf_range(0.0, TAU); lookers.push_back(m)
## a place on the way, s metres on (it goes round), x to the right of its middle: [where, which way it goes]
static func way(s: float, x := 0.0) -> Array:
	var l := Korea.parade(); var n := l.size(); var q := fposmod(s, n * 0.1) * 10.0; var i := int(q); var p := l[i % n].lerp(l[(i + 1) % n], q - i); var d := (l[(i + 5) % n] - l[(i + n - 4) % n]).normalized(); return [p + Vector2(-d.y, d.x) * x, atan2(-d.x, -d.y)]

# ---------------- as it goes on ----------------
func step(dt: float) -> void:
	for r: Dictionary in rising: r.t += dt; _climb(r.f, smoothstep(0.0, 1.0, clampf(r.t / RISE, 0.0, 1.0)))
	rising = rising.filter(func(r: Dictionary) -> bool: return r.t < RISE)
	for i: int in given: for m: Man in given[i]: if m.t < OUT and not m.dead: m.t += dt; _stand(m, 0.36 if m.mm == _mm.white else 0.0)
	if not on: return
	gone += PACE * dt; _t -= dt; if _t <= 0.0: _t = 0.5; _left()
	var ph := fposmod(beat if beat >= 0.0 else war.time, 1.0); (_mm.march as MultiMesh).mesh = WarArt.mesh("march%d" % (int(ph * POSES) % POSES), 0); var bob := absf(cos(ph * TAU)) * 0.012
	for m in column:
		if m.dead: continue
		var w := way(gone - m.s, m.x); m.p = w[0]; m.yaw = w[1]; m.y = Korea.STEP + 0.03; m.mm.set_instance_transform(m.i, Transform3D(Basis(Vector3.UP, m.yaw), Vector3(m.p.x, m.y + bob, m.p.y)))
	for c: Array in _carts:
		var m: Man = c[0]; if not m.dead: (_mm[c[1] + "t"] as MultiMesh).set_instance_transform(m.i, Transform3D(Basis(Vector3.UP, m.yaw), Vector3(m.p.x, m.y, m.p.y)) * Transform3D(Basis(Vector3.RIGHT, 0.0 if c[1] == "tel" else 0.12), War.AIM[c[1]][1]))
	for c: Array in colours: var m: Man = c[1]; (c[0] as Node3D).visible = not m.dead; (c[0] as Node3D).transform = Transform3D(Basis(Vector3.UP, m.yaw - PI * 0.5 + 0.8) * Basis(Vector3.BACK, -0.1), Vector3(m.p.x, m.y + 0.2, m.p.y) + Vector3(-sin(m.yaw), 0, -cos(m.yaw)) * 0.12)
	for m in lookers: if not m.dead: m.mm.set_instance_transform(m.i, Transform3D(Basis(Vector3.UP, m.yaw + sin(war.time * 1.3 + m.hop) * 0.15), Vector3(m.p.x, m.y + maxf(0.0, sin(war.time * 6.0 + m.hop)) * 0.06, m.p.y)))
## the North's units still there: the foot with their hands up in place of the soldiers they were, a white flag to each
func _left() -> void:
	var y: MultiMesh = _mm.yield; var w: MultiMesh = _mm.white; var a: int = _used.yield; var b: int = _used.white; _yielded = 0
	for u in war.units:
		if u.side != 1 or not u.alive or u.chute > 0.0: continue
		_yielded += 1; var first := true
		for n in int(u.K.n):
			if u.dead[n] != 0: continue
			var f := war.spot(u, n); var g := war.ground(f.x, f.y); var yaw := u.yaw
			if u.kind == "inf":
				(war._mm.inf1 as MultiMesh).set_instance_transform(u.first + n, War.GONE)
				if a < y.instance_count: y.set_instance_transform(a, Transform3D(Basis(Vector3.UP, yaw), Vector3(f.x, g, f.y))); a += 1
			if first and b < w.instance_count: first = false; w.set_instance_transform(b, Transform3D(Basis(Vector3.UP, yaw), Vector3(f.x, g + (0.36 if u.kind == "inf" else 0.55), f.y))); b += 1
	for i in range(a, y.instance_count): y.set_instance_transform(i, War.GONE)
	for i in range(b, w.instance_count): w.set_instance_transform(i, War.GONE)
## a burst r metres across: those near it are down
func hit(at: Vector2, r: float) -> void:
	var l: Array = []; for i: int in given: l.append_array(given[i])
	for m: Man in l + column + lookers:
		if m.dead or m.p.distance_to(at) > r: continue
		m.dead = true; var cart := _carts.filter(func(c: Array) -> bool: return c[0] == m); var b := Basis(Vector3.UP, m.yaw + _rng.randf_range(-0.6, 0.6))
		if cart.is_empty(): m.mm.set_instance_transform(m.i, Transform3D(b * Basis(Vector3.RIGHT, PI * 0.5), Vector3(m.p.x, m.y + 0.07, m.p.y)))
		else: war.fires.push_back([Vector3(m.p.x, m.y + 0.4, m.p.y), 25.0]); (_mm[cart[0][1] + "t"] as MultiMesh).set_instance_color(m.i, Color(0.13, 0.12, 0.11))
		m.mm.set_instance_color(m.i, Color(0.55, 0.5, 0.46) if cart.is_empty() else Color(0.13, 0.12, 0.11))
