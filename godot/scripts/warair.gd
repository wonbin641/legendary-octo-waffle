class_name WarAir
extends Node3D
## The aeroplanes of stage 8's war ((다음 버전), the owner's: "작은 비행기 모형 만들고"), and the missiles that hunt them. They come over the
## edge of the map by twos and threes, the South's from the sea in the south, the North's from beyond the Yalu: fighters look for
## the enemy's aeroplanes and get on their tails, attackers dive on units and towns and pull away, the North's AN-2 crosses low
## with parachutists, and a bomber carries the bomb (War.order_nuke). Each flies by turning its nose no faster than it can and
## banks into the turn. Anti-aircraft units (War's "sam") send missiles up after them. One hit comes down burning, spinning.

const KIND := {"kf21": {"v": 15.0, "turn": 1.35, "hp": 2, "air": true}, "f15": {"v": 14.0, "turn": 1.1, "hp": 3, "air": false}, "mig29": {"v": 15.0, "turn": 1.4, "hp": 2, "air": true}, "su25": {"v": 11.5, "turn": 1.1, "hp": 3, "air": false},
	"stealth": {"v": 13.0, "turn": 0.5, "hp": 9, "air": false}, "il28": {"v": 12.0, "turn": 0.6, "hp": 5, "air": false}, "an2": {"v": 7.0, "turn": 0.8, "hp": 2, "air": false}}
const NAME := {"kf21": "KF-21", "f15": "F-15K", "mig29": "MiG-29", "su25": "Su-25", "stealth": "폭격기", "il28": "IL-28", "an2": "AN-2"}
const MOST := 9                      # a side's in the air at once
class Craft:
	var kind: String; var side: int; var p: Vector3; var f := Vector3.FORWARD; var roll := 0.0; var hp := 2; var alive := true; var node: MeshInstance3D; var K: Dictionary
	var to := Vector3.ZERO; var job := "roam"; var foe: Craft = null; var cd := 2.0; var gun := 0.0; var bombs := 0; var drop := 0.0; var age := 0.0; var trail := 0.0; var knock := 0.0; var spin := 0.0; var kt := 0.0; var air := false; var wait := 0.0; var evade := 0.0; var ship: WarSea.Hull = null   # (the ship it goes for)
class Seeker:
	var p: Vector3; var f: Vector3; var foe: Craft; var side: int; var t := 0.0; var puff := 0.0
var war: War; var planes: Array[Craft] = []; var seekers: Array[Seeker] = []; var _next := [4.0, 5.5]; var _wave := [0, 0]; var _mm: MultiMesh; var downed := [0, 0]

func setup(w: War) -> void: war = w; _mm = war._field(WarArt.mesh("missile"), 40); _mm.visible_instance_count = 0
func count(side: int) -> int: return planes.filter(func(a: Craft) -> bool: return a.alive and a.side == side).size()
## where a side's come from and go back to
func gate(side: int) -> Vector3: return Vector3(war.R.randf_range(-70, 60), 22.0, 175.0) if side == 0 else Vector3(war.R.randf_range(-90, 40), 22.0, -365.0)
func spawn(kind: String, side: int, at: Vector3, to: Vector3, job: String) -> Craft:
	var a := Craft.new(); a.kind = kind; a.side = side; a.K = KIND[kind]; a.hp = a.K.hp; a.p = at; a.to = to; a.job = job; a.f = (Vector3(to.x, at.y, to.z) - at).normalized(); a.cd = war.R.randf_range(0.5, 2.0); a.bombs = {"f15": 6, "su25": 6, "il28": 14}.get(kind, 0)
	a.node = MeshInstance3D.new(); a.node.mesh = WarArt.mesh(kind, side); a.node.material_override = KoreaArt.mat(); add_child(a.node); MoonShadow.caster(a.node); a.node.transform = Transform3D(War._facing(a.f), at); planes.push_back(a); return a
## a few attackers on a place
func raid(side: int, p: Vector2, n := 3) -> void:
	var from := Vector3(p.x + war.R.randf_range(-40, 40), 20.0, p.y + (95.0 if side == 0 else -95.0))
	for i in n: spawn("f15" if side == 0 else "su25", side, from + Vector3((i - (n - 1) * 0.5) * 5.0, i * 0.8, absf(i - 1) * 4.0 * (1.0 if side == 0 else -1.0)), Vector3(p.x + (i - 1) * 3.0, 0, p.y + war.R.randf_range(-3, 3)), "strike").ship = war.sea.near(p, 6.0, 1 - side)
	war.note(from, 5.0, "plane", planes[planes.size() - 1])
func bomber(side: int, p: Vector2, kt: float, up: bool) -> Craft:
	var from := Vector3(p.x + war.R.randf_range(-50, 50), 44.0, p.y + (110.0 if side == 0 else -110.0)); var a := spawn("stealth" if side == 0 else "il28", side, from, Vector3(p.x, 44.0, p.y), "bomb"); a.kt = kt; a.air = up; war.note(from, 30.0, "plane", a)
	for s: float in [-1.0, 1.0]: spawn("kf21" if side == 0 else "mig29", side, from + Vector3(s * 7.0, -1.5, 6.0 if side == 0 else -6.0), Vector3(p.x, 40.0, p.y), "escort").foe = null
	return a

## the war is over: everybody home (but one that has the director's bomb aboard)
func stand_down() -> void:
	for a in planes: a.foe = null; if a.kt <= 0.0: a.job = "home"; a.to = gate(a.side); a.age = minf(a.age, 40.0)

func _waves(dt: float) -> void:
	for s in 2:
		_next[s] -= dt
		if _next[s] > 0.0 or war.over >= 0: continue
		_next[s] = war.R.randf_range(8.0, 14.0); if count(s) >= MOST: continue
		_wave[s] += 1; var g := gate(s); var k: int = _wave[s] % 5; var foes := war.units.filter(func(u: War.Unit) -> bool: return u.alive and u.side != s); if foes.is_empty(): continue
		var u: War.Unit = foes[war.R.randi() % foes.size()]; var there := Vector3(u.p.x, 0, u.p.y)
		if s == 1 and k == 3 and war.turned < 0.0: var t: Array = war.towns.filter(func(q: War.Town) -> bool: return q.main and q.side == 0); if not t.is_empty(): var c: War.Town = t[war.R.randi() % t.size()]; var a := spawn("an2", 1, Vector3(g.x, 11.0, g.z * 0.75), Vector3(c.p.x + 6.0, 11.0, c.p.y), "para"); a.p.y = 11.0; continue
		var fight := k % 2 == 1; var boat: WarSea.Hull = war.sea.near(Vector2(war.R.randf_range(-130, 130), war.R.randf_range(-190, 20)), 60.0, 1 - s) if not fight and k % 4 == 2 else null; if boat != null: there = Vector3(boat.p.x, 0, boat.p.y)   # (every so often a ship)
		for i in 2 + war.R.randi() % 2: spawn(("kf21" if s == 0 else "mig29") if fight else ("f15" if s == 0 else "su25"), s, g + Vector3(i * 5.0, i * 0.8, absf(i) * 4.0 * (1.0 if s == 0 else -1.0)), there + Vector3(war.R.randf_range(-6, 6), 0, war.R.randf_range(-6, 6)), "roam" if fight else "strike").ship = boat
		war.sound("w_jet", g, 0.6)

func step(dt: float) -> void:
	_waves(dt)
	for a in planes.duplicate(): _plane(a, dt)
	_seek(dt); war._chutes_draw()
	if war.over >= 0: return
	for u in war.units:   # the missiles from the ground
		if u.kind != "sam" or not u.alive or u.cd > 0.0: continue
		var best: Craft = null; var bd := float(u.K.r)
		for a in planes: if a.alive and a.side != u.side: var d := Vector2(a.p.x, a.p.z).distance_to(u.p); if d < bd: bd = d; best = a
		if best == null: continue
		u.cd = float(u.K.cd) * war.R.randf_range(0.8, 1.3); u.aim = atan2(-(best.p.x - u.p.x), -(best.p.z - u.p.y)); u.lift = 0.9; u.fresh = true; launch(Vector3(u.p.x, war.ground(u.p.x, u.p.y) + 0.9, u.p.y), Vector3(best.p.x - u.p.x, bd * 0.9 + 6.0, best.p.z - u.p.y).normalized(), best, u.side); war.fx.dust(Vector3(u.p.x, war.ground(u.p.x, u.p.y), u.p.y), 1.0, 5)

func launch(at: Vector3, f: Vector3, foe: Craft, side: int) -> void:
	if seekers.size() >= 40: return
	var s := Seeker.new(); s.p = at; s.f = f; s.foe = foe; s.side = side; seekers.push_back(s); war.sound("w_rocket", at, 0.6)
func _seek(dt: float) -> void:
	var i := 0
	while i < seekers.size():
		var s := seekers[i]; s.t += dt; var gone := s.t > 4.2
		if s.foe != null and s.foe.alive:
			var want := (s.foe.p + s.foe.f * 1.5 - s.p); var d := want.length(); s.f = s.f.slerp(want / maxf(d, 0.01), minf(1.0, dt * 3.4)).normalized() if s.f.dot(want) > -0.98 * d else s.f; s.foe.evade = 0.6
			if d < 1.9: gone = true; war.fx.pop(s.p, 0.9); war.sound("w_boom", s.p, 0.6); hurt(s.foe, 1 if war.R.randf() < 0.7 else 0)
		s.p += s.f * minf(27.0, 10.0 + s.t * 22.0) * dt; s.puff -= dt
		if s.puff <= 0.0: s.puff = 0.033; for j in 3: war.fx.puff(s.p - s.f * (0.5 + minf(27.0, 10.0 + s.t * 22.0) * 0.033 * j / 3.0), Vector3.ZERO, 0.09, 0.34, 2.0, WarFx.PALE, 0.5, 0.0)
		if s.p.y < war.ground(s.p.x, s.p.z): gone = true; war.fx.pop(s.p, 0.6)
		if gone: seekers[i] = seekers[seekers.size() - 1]; seekers.pop_back(); continue
		_mm.set_instance_transform(i, Transform3D(War._facing(s.f), s.p)); i += 1
	_mm.visible_instance_count = seekers.size()

func hurt(a: Craft, n: int) -> void:
	if not a.alive or n <= 0: return
	a.hp -= n; if a.hp <= 0: down(a)
func down(a: Craft) -> void:
	if not a.alive: return
	a.alive = false; downed[a.side] += 1; a.spin = war.R.randf_range(1.5, 5.0) * (1.0 if war.R.randf() < 0.5 else -1.0); war.fx.burst(a.p, 1.3); war.note(a.p, 5.0, "crash", a); war.sound("w_boom", a.p, 1.0); if war.R.randf() < 0.4: war.tell("%s %s 격추" % [War.SIDE[a.side], NAME[a.kind]])
## a blast going by in the air: missiles thrown off
func gust(at: Vector3, was: float, now: float, r: float) -> void:
	for s in seekers: var d := s.p.distance_to(at); if d <= now and d > was and d < r: s.t = 99.0

func _plane(a: Craft, dt: float) -> void:
	a.age += dt; a.trail -= dt; a.knock = maxf(0.0, a.knock - dt); a.evade = maxf(0.0, a.evade - dt); var v: float = a.K.v; var fx := war.fx; var floor_ := war.ground(a.p.x, a.p.z)
	if not a.alive:   # going down
		a.f = (a.f + Vector3(0, -0.55, 0) * dt).normalized(); a.roll += a.spin * dt; a.p += a.f * v * dt + Vector3(0, -a.age * 0.0 - 1.5, 0) * dt; a.node.transform = Transform3D(War._facing(a.f) * Basis(Vector3.BACK, a.roll), a.p)
		if a.trail <= 0.0: a.trail = 0.04; fx.puff(a.p - a.f, a.f * 2.0, 0.2, 0.8, 3.0, WarFx.SMOKE, 1.0, 0.3)
		if a.p.y < floor_ + 0.3: war.blast(Vector3(a.p.x, floor_, a.p.z), 2.4, 40.0, -1); war.fires.push_back([Vector3(a.p.x, floor_, a.p.z), 30.0]); a.node.queue_free(); planes.erase(a)
		return
	var goal := a.to; a.cd -= dt; a.gun -= dt; var flat := Vector2(a.to.x - a.p.x, a.to.z - a.p.z).length()
	match a.job:
		"roam", "escort":
			if a.foe == null or not a.foe.alive or not planes.has(a.foe):
				a.foe = null; var bd := 70.0
				for b in planes: if b.alive and b.side != a.side: var d := b.p.distance_to(a.p) + war.R.randf() * 12.0; if d < bd: bd = d; a.foe = b
			goal = Vector3(a.to.x, 20.0 if a.job == "roam" else 40.0, a.to.z)
			if a.foe != null:
				var d := a.foe.p.distance_to(a.p); goal = a.foe.p + a.foe.f * minf(d * 0.35, 8.0); var on := a.f.dot((a.foe.p - a.p).normalized())
				if a.cd <= 0.0 and on > 0.86 and d < 38.0 and d > 6.0: a.cd = war.R.randf_range(3.0, 6.0); launch(a.p - Vector3(0, 0.3, 0), a.f, a.foe, a.side); war.note(a.p, 3.0, "plane", a)
				if a.gun <= 0.0 and on > 0.96 and d < 13.0:
					a.gun = 0.09; fx.streak(a.p + a.f * 1.6, a.f * 60.0 + fx.ball_dir() * 1.5, 0.8, 0.03, 0.3, Color(1.0, 0.8, 0.4)); if war.R.randf() < 0.05: fx.pop(a.foe.p, 0.3); hurt(a.foe, 1)
			elif flat < 12.0: a.to = Vector3(war.R.randf_range(-70, 70), 20, a.p.z + war.R.randf_range(-60, 60))
			if a.age > 45.0: a.job = "home"; a.to = gate(a.side)
		"strike":   # in high, down on it, bombs away, up and home
			if a.ship != null: if a.ship.alive: a.to = Vector3(a.ship.p.x, 0, a.ship.p.y)
			goal = Vector3(a.to.x, 18.0 if flat > 34.0 else 5.5 + floor_, a.to.z)
			if flat < 15.0 and a.bombs > 0:
				a.drop -= dt
				if a.drop <= 0.0: a.drop = 0.13; a.bombs -= 1; var b := Vector2(a.p.x, a.p.z) + Vector2(a.f.x, a.f.z) * 9.0 + Vector2(fx.rnd(-1.6, 1.6), fx.rnd(-1.6, 1.6)); war._shoot("bomb", a.p - Vector3(0, 0.3, 0), Vector3(b.x, war.ground(b.x, b.y), b.y), 0.9, 0.0, a.side, 30.0, 2.1); if a.bombs == 5: war.note(a.p, 6.0, "plane", a); war.sound("w_jet", a.p, 1.2)
			if a.bombs <= 0 or flat < 3.0: a.job = "home"; a.to = gate(a.side)
		"bomb":
			if a.kt > 0.0 and flat < 24.0:   # (it falls ahead of where it was let go, and slowly: there is time to look)
				var hit := Vector3(a.to.x, war.ground(a.to.x, a.to.z) + (WarNuke.r5(a.kt) * 0.6 if a.air else 0.0), a.to.z); var s := war._shoot("abomb", a.p - Vector3(0, 0.6, 0), hit, 4.4, 0.0, a.side, 0.0, 1.0); s.kt = a.kt; s.air = a.air; a.kt = 0.0; war.note(a.p, 32.0, "missile", s); a.job = "home"; a.to = Vector3(a.p.x + 160.0, 50.0, a.p.z + (90.0 if a.side == 0 else -90.0))
			else: goal.y = 44.0
		"para":
			goal.y = 10.0 + floor_
			if flat < 5.0: war.drop(1, Vector2(a.p.x, a.p.z)); war.note(a.p, 5.0, "plane", a); war.tell("%s 부근에 북한군 낙하산병" % war._town_at(a.p).name); a.job = "home"; a.to = gate(1)
		"home": goal = Vector3(a.to.x, 24.0, a.to.z); if flat < 14.0 or a.age > 90.0 or absf(a.p.x) > 260.0: a.node.queue_free(); planes.erase(a); return
	if a.evade > 0.0 and a.job != "bomb": goal += Basis(Vector3.UP, 1.3 if a.side else -1.3) * a.f * 18.0 + Vector3(0, sin(a.age * 2.0) * 5.0, 0); if fx.rng.randf() < dt * 7.0: fx.streak(a.p, -a.f * 3.0 + Vector3(fx.rnd(-3, 3), -1.0, fx.rnd(-3, 3)), 0.3, 0.12, 1.1, Color(1.0, 0.9, 0.7), 3.0)
	goal.y = maxf(goal.y, floor_ + 4.0); if a.p.y < floor_ + 3.0: goal.y += 12.0
	var want := (goal - a.p); if want.length() < 0.5: want = a.f
	want = want.normalized(); want.y = clampf(want.y, -0.55, 0.55); want = want.normalized(); var ang := a.f.angle_to(want); var lim: float = float(a.K.turn) * dt; var side := a.f.cross(want).y
	if ang > 0.001:
		var ax := a.f.cross(want); if ax.length() < 0.01: ax = Vector3.UP
		a.f = a.f.rotated(ax.normalized(), minf(ang, lim)).normalized()
	a.roll = lerpf(a.roll, clampf(side * 3.0, -1.25, 1.25) + a.knock * sin(a.age * 30.0) * 0.6, 1.0 - exp(-dt * 3.2)); a.p += a.f * v * dt; a.node.transform = Transform3D(War._facing(a.f) * Basis(Vector3.BACK, a.roll), a.p)
	if a.trail <= 0.0 and a.kind != "an2" and (absf(a.roll) > 0.5 or a.p.y > 30.0): a.trail = 0.09; for s: float in [-1.0, 1.0]: fx.puff(a.p + a.node.basis.x * s * 0.9 - a.f * 0.9, Vector3.ZERO, 0.025, 0.12, 1.3, Color(0.8, 0.82, 0.84), 0.0, 0.0)
	if a.hp < int(a.K.hp) and fx.rng.randf() < dt * 14.0: fx.puff(a.p - a.f, a.f * 3.0, 0.1, 0.45, 2.0, WarFx.SMOKE * 1.5, 0.2, 0.1)
