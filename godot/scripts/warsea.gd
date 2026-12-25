class_name WarSea
extends Node3D
## The navies of stage 8's war ((다음 버전), the owner's pick: "총반격을 인천이나 원산 상륙으로 시작하면 멋진 장면이 돼요"), on both seas:
##   the fleets   destroyers and fast boats of the South's, frigates and fast boats of the North's, going round their stations (BEATS). They
##                fire guns and missiles at each other's ships, at aeroplanes, and at units near the shore; one that is done for burns, leans and sinks
##   a landing    (land) ships that carry troops go where the sea meets the land by the place (Korea.beach), destroyers with them; the shore is
##                shelled and bombed; armoured boats and hovercraft run in over the last of the water, and put ashore six squads of foot and two
##                troops of tanks (War.ashore), which go for the town
## The South's counter-attack begins with one at Incheon, or at Wonsan if Incheon is its own already, and has another a while after. The fleet
## sails LEAD seconds before the attack is due and waits off the shore for it. What the director asks for ("상륙") goes in as it comes.
## Its chances are its own (rng, by the war's number), so the same number is the same war here too.

const KIND := {
	"ddg": {"name": "구축함", "l": 7.0, "w": 0.98, "hp": 340.0, "v": 2.3, "gun": 34.0, "cd": 2.6, "dmg": 9.0, "far": 62.0, "mcd": 12.0, "mis": 40.0, "sam": 40.0},
	"frig": {"name": "호위함", "l": 5.4, "w": 0.78, "hp": 210.0, "v": 2.3, "gun": 28.0, "cd": 3.0, "dmg": 8.0, "far": 48.0, "mcd": 15.0, "mis": 32.0, "sam": 0.0},
	"fast": {"name": "고속정", "l": 3.0, "w": 0.56, "hp": 75.0, "v": 3.7, "gun": 15.0, "cd": 1.3, "dmg": 4.0, "far": 34.0, "mcd": 17.0, "mis": 28.0, "sam": 0.0},
	"lph": {"name": "상륙함", "l": 10.6, "w": 1.9, "hp": 460.0, "v": 2.2, "gun": 0.0, "cd": 9.0, "dmg": 0.0, "far": 0.0, "mcd": 9.0, "mis": 0.0, "sam": 0.0},
	"lst": {"name": "상륙함", "l": 6.8, "w": 1.12, "hp": 300.0, "v": 2.2, "gun": 0.0, "cd": 9.0, "dmg": 0.0, "far": 0.0, "mcd": 9.0, "mis": 0.0, "sam": 0.0}}
const GUN := {"ddg": Vector3(0, 0.5, -2.45), "frig": Vector3(0, 0.44, -1.75)}   # where the gun that turns stands
## the stations, each the round its ships make [longitude, latitude]; and who is at which as the war begins
const BEATS := {"sw": [[124.75, 37.35], [125.55, 37.10], [125.0, 36.6]], "se": [[129.5, 38.1], [130.0, 37.5], [129.8, 37.0]], "nw": [[124.35, 38.75], [124.2, 38.35], [124.5, 39.0]], "ne": [[128.8, 39.1], [129.4, 38.95], [129.0, 39.6]],
	"lw": [[125.4, 36.2], [125.2, 35.7]], "le": [[130.0, 36.7], [130.1, 36.1]]}
const FLEET := [[0, "ddg", "sw", 2], [0, "fast", "sw", 2], [0, "ddg", "se", 2], [0, "fast", "se", 2], [0, "lph", "lw", 1], [0, "lst", "lw", 2], [0, "lph", "le", 1], [0, "lst", "le", 2], [1, "frig", "nw", 1], [1, "fast", "nw", 4], [1, "frig", "ne", 1], [1, "fast", "ne", 4]]
const MOST := {"ddg": 8, "frig": 4, "fast": 10, "lph": 4, "lst": 8}      # a side's there can be at once
const AIMS := ["인천", "원산", "남포", "함흥", "해주"]                       # where the counter-attack lands: the first of them that is the North's
const LEAD := 58.0; const AGAIN := 80.0          # the fleet sails so long before it; the next landing so long after
const BOATS := 6; const CUSHIONS := 6            # what runs in: a squad in each boat, a tank on each hovercraft
const SINK := 11.0

class Hull:
	var id: int; var side: int; var kind: String; var K: Dictionary; var p: Vector2; var yaw := 0.0; var hp := 0.0; var alive := true; var beat := ""; var leg := 0; var job := "round"   # round: its station; land: with a landing
	var path := PackedVector2Array(); var at := 0; var v := 0.0; var foe: Hull = null; var cd := 0.0; var mcd := 0.0; var scd := 3.0; var aim := 0.0; var think := 0.0; var gone := 0.0; var lean := 0.0; var smoke := 0.0; var spray := 0.0; var fast := 1.0
	var stand := Vector2.INF; var y := 0.0
class Boat:
	var kind: String; var way := PackedVector2Array(); var at := 0; var p: Vector2; var yaw := 0.0; var wait := 0.0; var alive := true; var hp := 34.0; var st := "in"; var t := 0.0; var troop := 0; var n := 0; var out := Vector2.ZERO; var v := 0.0; var cargo := Vector3.INF; var cyaw := 0.0
class Landing:
	var side: int; var name: String; var goal: Vector2; var sea: Vector2; var shore: Vector2; var dir: Vector2; var st := "sail"; var t := 0.0; var auto := false; var ships: Array[Hull] = []; var boats: Array[Boat] = []; var rain := 0.0; var put := 0; var tanks := {}; var lost := 0; var part := 0   # (part: the piece of land the town is on, Korea.part)

var war: War; var rng := RandomNumberGenerator.new(); var ships: Array[Hull] = []; var landings: Array[Landing] = []; var sunk := [0, 0]
var _mm := {}; var _wake: MultiMesh; var _wm: ShaderMaterial; var _first := false; var _second := false; var _went := ""; var _nid := 0; var _marines := []

func setup(w: War) -> void:
	war = w; name = "Sea"; rng.seed = w.seed_ * 5501 + 3
	for side in 2:
		for k: String in MOST: _mm[k + str(side)] = war._field(WarArt.mesh(k, side), MOST[k]); if GUN.has(k): _mm[k + str(side) + "t"] = war._field(WarArt.mesh(k + "_t", side), MOST[k])
		for q: Array in [["kaav", 14], ["lcac", 14]]: _mm[q[0] + str(side)] = war._field(WarArt.mesh(q[0], side), q[1])
		for q: Array in [["tank", "c"], ["tank_t", "ct"]]: _mm[q[1] + str(side)] = war._field(WarArt.mesh(q[0], side), 14)
	_wm = WarFx._mat(WarSeaArt.WAKE); _wm.set_shader_parameter("noise_tex", RaceArt.noise_tex()); var pm := PlaneMesh.new(); pm.size = Vector2.ONE; pm.center_offset = Vector3(0, 0, 0.5)
	_wake = MultiMesh.new(); _wake.transform_format = MultiMesh.TRANSFORM_3D; _wake.use_colors = true; _wake.mesh = pm; _wake.instance_count = 80; _wake.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new(); mi.multimesh = _wake; mi.material_override = _wm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-600, -50, -800), Vector3(1200, 600, 1500)); add_child(mi)
	for q: Array in FLEET:
		for i in int(q[3]):
			var l: Array = BEATS[q[2]]; var a := Korea.at(l[0][0], l[0][1]); var b := Korea.at(l[1][0], l[1][1]); var s := _ship(q[0], q[1], a.lerp(b, 0.15 + 0.3 * i) + Vector2(0, (4.5 if q[1] == "fast" else 0.0) * (1 if i % 2 else -1)), q[2]); if s != null: s.yaw = atan2(-(b.x - a.x), -(b.y - a.y))
	_draw()
func close() -> void:
	for s in ships: s.foe = null
	for l in landings: l.ships.clear(); l.boats.clear()
	ships.clear(); landings.clear(); _marines.clear()

func many(side: int, kind := "") -> int: return ships.filter(func(s: Hull) -> bool: return s.alive and s.side == side and (kind == "" or s.kind == kind)).size()
func _ship(side: int, kind: String, p: Vector2, beat: String) -> Hull:
	if many(side, kind) >= int(MOST[kind]): return null
	var q := Korea.water(p); if not q.is_finite(): return null
	var s := Hull.new(); s.id = _nid; _nid += 1; s.side = side; s.kind = kind; s.K = KIND[kind]; s.p = q; s.hp = s.K.hp; s.beat = beat; s.cd = rng.randf_range(9.0, 15.0); s.mcd = rng.randf_range(12.0, 26.0); s.think = rng.randf(); s.leg = 1; ships.push_back(s); return s
## the nearest ship of a side's to a place within r (null: none)
func near(p: Vector2, r: float, side: int) -> Hull:
	var o: Hull = null; for s in ships: if s.alive and s.side == side: var d := s.p.distance_to(p); if d < r: r = d; o = s
	return o

# ---------------- as it goes on ----------------
func step(dt: float) -> void:
	_wm.set_shader_parameter("now", war.time)
	for s: Hull in ships.duplicate():
		if s.alive: _sail(s, dt); _fight(s, dt)
		else:
			s.gone += dt; var k := s.gone / SINK; s.y = -2.6 * k * k; s.v = move_toward(s.v, 0.0, dt * 0.6); s.p += Vector2(-sin(s.yaw), -cos(s.yaw)) * s.v * dt; s.smoke -= dt
			if s.smoke <= 0.0 and k < 0.8: s.smoke = 0.07; war.fx.puff(_on(s, rng.randf_range(-0.3, 0.3)), Vector3(0, 1.2, 0), 0.25, 1.3, 4.0, WarFx.SMOKE, 0.9 * (1.0 - k), 0.8, 0.8, 1.4)
			if k >= 1.0: ships.erase(s)
	if war.over < 0: _plan()
	for l: Landing in landings.duplicate(): _land(l, dt)
	_draw()

## the counter-attack's landings
func _plan() -> void:
	var due := float(War.PLANS[war.plan].turn)
	if not _first and (war.turned >= 0.0 or war.time >= due - LEAD): _first = true; _auto()
	elif _first and not _second and war.turned >= 0.0 and war.time > war.turned + AGAIN and landings.is_empty(): _second = true; _refit(); _auto()
func _auto() -> void:
	for n: String in AIMS:
		var t: War.Town = null; for q in war.towns: if q.name == n and q.side == 1 and n != _went: t = q
		if t != null and land(0, t.p, true) > 0: _went = n; return
## what the South has lost of its destroyers comes up from the south, as the counter-attack begins
func _refit() -> void:
	for b: String in ["sw", "se"]:
		var n := ships.filter(func(s: Hull) -> bool: return s.alive and s.side == 0 and s.kind == "ddg" and s.beat == b).size()
		for i in 2 - n: _ship(0, "ddg", Vector2(Korea.px(124.6 if b == "sw" else 130.6) + i * 6.0, 132.0), b)

# ---------------- a ship ----------------
func _clear(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 2.0); for i in range(1, n + 1): if not Korea.afloat(a.lerp(b, float(i) / n)): return false
	return true
func _to(s: Hull, p: Vector2) -> void: s.path = Korea.sea_way(s.p, p); s.at = mini(1, s.path.size())
func _sail(s: Hull, dt: float) -> void:
	s.think -= dt
	if s.think <= 0.0:
		s.think = 0.6 + rng.randf() * 0.3; s.foe = _foe(s); while s.at + 1 < s.path.size() and _clear(s.p, s.path[s.at + 1]): s.at += 1
		var there := s.path.is_empty() or s.at >= s.path.size()
		if s.job == "land":
			if there and s.stand.is_finite() and s.p.distance_to(s.stand) > 3.0: _to(s, s.stand)
		elif war.over >= 0 and s.side == 1: s.path = PackedVector2Array()   # (it has given up, as all of the North's)
		elif s.kind == "fast" and s.foe != null and s.foe.p.distance_to(s.p) > 12.0: _to(s, s.foe.p + Vector2.from_angle(s.id * 1.7) * 8.0)
		elif there: var l: Array = BEATS[s.beat]; _to(s, Korea.at(l[s.leg % l.size()][0], l[s.leg % l.size()][1]) + Vector2.from_angle(s.id * 2.1) * 6.0); s.leg += 1
	var go := not s.path.is_empty() and s.at < s.path.size(); var top := float(s.K.v) * s.fast; var want := 0.0
	if go:
		var d := s.path[s.at] - s.p; var last := s.at == s.path.size() - 1; if d.length() < (1.2 if last else 3.0): s.at += 1
		var f := d.normalized()
		for o in ships:
			if o == s or not o.alive or (s.job == "land" and o.job == "land" and s.p.distance_to(s.stand) < 22.0): continue   # (a landing's lie close, each in its place)
			var e := s.p - o.p; var far := (float(s.K.l) + float(o.K.l)) * 0.5 + 1.0; if e.length() < far and e.length() > 0.01: f += e.normalized() * (1.0 - e.length() / far) * 1.4
		f = f.normalized(); var y := atan2(-f.x, -f.y); var off := absf(wrapf(y - s.yaw, -PI, PI)); s.yaw = rotate_toward(s.yaw, y, dt * (1.1 if s.kind == "fast" else 0.6) * maxf(1.0, s.fast * 0.7)); want = top * clampf(1.2 - off, 0.2, 1.0); if last: want = minf(want, 0.4 + d.length() * 0.5)
	s.v = move_toward(s.v, want, dt * 1.2); var q := s.p + Vector2(-sin(s.yaw), -cos(s.yaw)) * s.v * dt
	if Korea.afloat(q) or not Korea.afloat(s.p): s.p = q
	elif go: s.p = s.p.move_toward(s.path[s.at] if s.at < s.path.size() else s.p, s.v * dt)
	if s.hp < float(s.K.hp) * 0.55:
		s.smoke -= dt; if s.smoke <= 0.0: s.smoke = 0.16; war.fx.puff(_on(s, 0.12), Vector3(0, 1.0, 0), 0.14, 0.8, 3.0, WarFx.SMOKE * 1.3, 0.6, 0.7, 0.8, 1.4)
	if s.v > 1.4: s.spray -= dt; if s.spray <= 0.0: s.spray = 0.12; war.fx.puff(_on(s, -0.46) * Vector3(1, 0, 1) + Vector3(0, 0.14, 0), Vector3(rng.randf_range(-0.7, 0.7), 0.55, rng.randf_range(-0.7, 0.7)), 0.05, 0.2 + float(s.K.w) * 0.12, 0.7, WarFx.FOAM, 0.0, -0.9)
## a place on its deck, k of its length aft of the middle
func _on(s: Hull, k: float) -> Vector3: var f := Vector2(-sin(s.yaw), -cos(s.yaw)) * float(s.K.l) * -k; return Vector3(s.p.x + f.x, KoreaArt.WATER_Y + 0.55 + s.y, s.p.y + f.y)
func _foe(s: Hull) -> Hull:
	if war.over >= 0 or war.time < 6.0: return null
	return near(s.p, maxf(float(s.K.far), 1.0), 1 - s.side)
func _fight(s: Hull, dt: float) -> void:
	s.cd -= dt; s.mcd -= dt; s.scd -= dt; var K := s.K
	if war.over >= 0: s.foe = null; s.aim = rotate_toward(s.aim, 0.0, dt); return
	var f := s.foe; if f != null and not f.alive: s.foe = null; f = null
	var u: War.Unit = null; var d := INF; if f != null: d = f.p.distance_to(s.p)
	if float(K.gun) > 0.0 and s.cd <= 0.0:   # (its guns: a ship in their reach, else whoever is near the shore)
		var at := Vector2.INF
		if d < float(K.gun): at = f.p + Vector2(-sin(f.yaw), -cos(f.yaw)) * f.v * d / 26.0
		elif s.kind != "fast":
			var bd := float(K.gun); for q: War.Unit in war.near(s.p, bd): if q.side != s.side and q.chute <= 0.0: var e := q.p.distance_to(s.p); if e < bd: bd = e; u = q
			if u != null: at = u.p
		s.cd = float(K.cd) * rng.randf_range(0.8, 1.3) * (1.0 if f != null else 1.8)
		if at.is_finite(): _gun(s, at, float(K.dmg), 1.0)
	if f != null and s.mcd <= 0.0 and d < float(K.far) and d > 9.0:
		s.mcd = float(K.mcd) * rng.randf_range(0.8, 1.4); var a := _on(s, 0.05); var T := d / 15.0 + 0.5; var b := f.p + Vector2(-sin(f.yaw), -cos(f.yaw)) * f.v * T
		war._shoot("missile", a, Vector3(b.x, 0.35, b.y), T, 1.6 + d * 0.03, s.side, float(K.mis), 1.5); war.fx.pop(a, 0.5); war.fx.dust(a, 0.8, 5); war.sound("w_rocket", a, 0.9); war.note(a, 2.4, "ship", s)
	if float(K.sam) > 0.0 and s.scd <= 0.0:
		var best: WarAir.Craft = null; var bd := float(K.sam); for a in war.air.planes: if a.alive and a.side != s.side: var e := Vector2(a.p.x, a.p.z).distance_to(s.p); if e < bd: bd = e; best = a
		s.scd = 1.0; if best != null: s.scd = rng.randf_range(5.0, 9.0); var o := _on(s, -0.26); war.air.launch(o, Vector3(best.p.x - o.x, bd * 0.9 + 6.0, best.p.z - o.z).normalized(), best, s.side); war.fx.dust(o, 0.6, 4)
	if GUN.has(s.kind): var to := f.p if f != null else (u.p if u != null else Vector2.INF); if to.is_finite(): s.aim = rotate_toward(s.aim, wrapf(atan2(-(to.x - s.p.x), -(to.y - s.p.y)) - s.yaw, -PI, PI), dt * 1.6)
func _gun(s: Hull, at: Vector2, dmg: float, wide: float) -> void:
	var y := s.yaw + s.aim; var a := _on(s, -0.34) + Vector3(-sin(y), 0.05, -cos(y)) * 0.6; var d := s.p.distance_to(at); var to := at + Vector2.from_angle(rng.randf_range(0, TAU)) * rng.randf_range(0.0, wide + d * 0.03)
	war._shoot("shell", a, Vector3(to.x, maxf(0.3, war.ground(to.x, to.y)), to.y), 0.25 + d / 26.0, 0.4 + d * 0.06, s.side, dmg, 1.25 if s.kind != "fast" else 0.8); war.fx.pop(a, 0.34 if s.kind != "fast" else 0.18); war.fx.lamp(a, 5.0, 1.3, 0.12); war.sound("w_gun", a, 0.7); if rng.randf() < 0.12: war.note(a, 1.4, "ship", s)

## a burst at `at`, r across: what of the other side's is there on the water takes it (side -1: anybody's). true: it met something
func hit(at: Vector3, r: float, dmg: float, side: int) -> bool:
	if at.y > 2.5: return false
	var met := false; var p := Vector2(at.x, at.z)
	for s in ships:
		if not s.alive or s.side == side or s.p.distance_to(p) > float(s.K.l) * 0.5 + r: continue
		var o := (p - s.p).rotated(s.yaw); if absf(o.x) < float(s.K.w) * 0.5 + r * 0.7 and absf(o.y) < float(s.K.l) * 0.5 + r * 0.5: met = true; hurt(s, dmg)
	for l in landings:
		if l.side != side: for b in l.boats: if b.alive and b.wait <= 0.0 and b.st in ["in", "out"] and b.p.distance_to(p) < r * 0.8 + 0.5: met = true; _boat_hit(l, b, dmg)
	return met
func hurt(s: Hull, dmg: float) -> void:
	if not s.alive or dmg <= 0.0: return
	s.hp -= dmg; if s.hp > 0.0: return
	s.alive = false; s.foe = null; s.lean = rng.randf_range(0.5, 1.1) * (1.0 if rng.randf() < 0.5 else -1.0); sunk[s.side] += 1; war.fx.burst(_on(s, 0.1), 1.0 + float(s.K.l) * 0.22); war.sound("w_boom", _on(s, 0.0), 1.4); war.shake(_on(s, 0.0), 0.5)
	war.note(_on(s, 0.0), 4.0 + float(s.K.l) * 0.4, "ship", s); war.tell("%s %s 격침" % [War.SIDE[s.side], s.K.name])
## the great bomb's blast going by (WarNuke): from `was` to `now` metres of `at`
func gust(at: Vector2, was: float, now: float, kt: float, air: bool) -> int:
	var n := 0
	for s in ships: var d := s.p.distance_to(at); if s.alive and d <= now and d > was: hurt(s, WarNuke.press(kt, d, air) * 55.0); if not s.alive: n += 1
	for l in landings: for b in l.boats: var d := b.p.distance_to(at); if b.alive and d <= now and d > was: _boat_hit(l, b, WarNuke.press(kt, d, air) * 20.0)
	return n

# ---------------- a landing ----------------
## troops of a side's put ashore by the sea near p. How many units will come: 0 (no sea by it, or as many on their way as there is room for)
func land(side: int, p: Vector2, auto := false) -> int:
	if war.over >= 0 or landings.filter(func(l: Landing) -> bool: return l.side == side and l.st != "back").size() >= 2: return 0
	var t := war._town_at(Vector3(p.x, 0, p.y)); if t != null and t.main and t.p.distance_to(p) < 30.0: p = t.p
	var b := Korea.beach(p); if b.is_empty(): return 0
	var l := Landing.new(); l.side = side; l.auto = auto; l.goal = p; l.sea = b.sea; l.shore = b.shore; l.dir = b.dir; l.part = b.part; l.name = t.name if t != null and t.p.distance_to(p) < 22.0 else Korea.place(l.shore).get_slice(" ", 0)
	var west := l.sea.x < Korea.px(127.4); var by := func(s: Hull) -> bool: return s.alive and s.side == side and s.job == "round" and (s.p.x < Korea.px(127.4)) == west and s.p.distance_to(l.sea) < 150.0   # (of the sea it is on: the other's would have to come all the way round)
	var carry := ships.filter(func(s: Hull) -> bool: return by.call(s) and s.kind in ["lph", "lst"]); carry.sort_custom(func(x: Hull, y: Hull) -> bool: return x.p.distance_to(l.sea) < y.p.distance_to(l.sea))
	if carry.size() > 3: carry = carry.slice(0, 3)
	var from := Vector2(-150.0 if west else 150.0, l.sea.y + (30.0 if side == 0 else -30.0)); var home := "lw" if from.x < 0.0 else "le"
	if side == 1: home = "nw" if from.x < 0.0 else "ne"
	while carry.size() < 3:
		var s := _ship(side, "lst" if carry.any(func(q: Hull) -> bool: return q.kind == "lph") or side == 1 else "lph", from + Vector2(0, carry.size() * 8.0), home)
		if s == null: break
		carry.push_back(s)
	if carry.is_empty(): return 0
	var with := ships.filter(func(s: Hull) -> bool: return by.call(s) and s.kind in ["ddg", "frig"]); with.sort_custom(func(x: Hull, y: Hull) -> bool: return x.p.distance_to(l.sea) < y.p.distance_to(l.sea))
	var side_ := l.dir.orthogonal(); var row := 0
	for s: Hull in carry + with.slice(0, 2):
		var big := s.kind in ["lph", "lst"]; var o: Vector2 = [Vector2(0, -7.0), Vector2(8.5, -4.5), Vector2(-8.5, -4.5), Vector2(15.5, -1.0), Vector2(-15.5, -1.0)][row]; if not big and row < 3: o = Vector2(15.5, -1.0)
		s.job = "land"; s.fast = 2.6; s.stand = Korea.water(l.sea + side_ * o.x + l.dir * o.y); row += 1; s.path = PackedVector2Array(); s.think = 0.0; l.ships.push_back(s)
	landings.push_back(l); war.tell("%s 상륙함대 출항 · %s" % [War.SIDE[side], l.name], true); war.story("%s 상륙함대가 %s 앞바다로 향합니다" % [War.SIDE[side], l.name]); war.note(Vector3(l.ships[0].p.x, 1, l.ships[0].p.y), 7.0, "ship", l.ships[0]); return BOATS + CUSHIONS / 3
func _land(l: Landing, dt: float) -> void:
	l.t += dt; var up := l.ships.filter(func(s: Hull) -> bool: return s.alive); var carry := up.filter(func(s: Hull) -> bool: return s.kind in ["lph", "lst"])
	match l.st:
		"sail":
			if carry.is_empty(): _end(l); return
			if carry.all(func(s: Hull) -> bool: return s.p.distance_to(s.stand) < 5.0) or l.t > 90.0 and carry.any(func(s: Hull) -> bool: return s.p.distance_to(s.stand) < 12.0): l.st = "wait"; l.t = 0.0
			elif l.t > 150.0: _end(l)
		"wait":   # (off the shore: it is shelled till they go)
			_shell(l, up, dt)
			if carry.is_empty() or war.over >= 0: _end(l); return
			var by := carry.filter(func(s: Hull) -> bool: return s.p.distance_to(s.stand) < 14.0); if l.t > 6.0 and not by.is_empty() and (not l.auto or war.turned >= 0.0): _run(l, by)
		"run":
			if l.t < 5.0: _shell(l, up, dt)
			_splash(l, dt); for b in l.boats: _boat(l, b, dt)
			if l.boats.all(func(b: Boat) -> bool: return not b.alive or b.st in ["out", "gone"]): l.st = "back"; l.t = 0.0
		"back":
			for b in l.boats: _boat(l, b, dt)
			if l.t > 25.0 or l.boats.all(func(b: Boat) -> bool: return not b.alive or b.st == "gone"): _end(l)
func _end(l: Landing) -> void:
	for s in l.ships: s.job = "round"; s.fast = 1.0; s.stand = Vector2.INF; s.path = PackedVector2Array(); s.think = 0.0
	l.ships.clear(); l.boats.clear(); landings.erase(l)
func _ashore_at(l: Landing) -> Vector3: return Vector3(l.shore.x, maxf(0.3, war.ground(l.shore.x + l.dir.x, l.shore.y + l.dir.y)), l.shore.y)
func _shell(l: Landing, up: Array, dt: float) -> void:
	l.rain -= dt; if l.rain > 0.0 or up.is_empty() or war.over >= 0: return
	l.rain = rng.randf_range(0.25, 0.55); var guns := up.filter(func(s: Hull) -> bool: return GUN.has(s.kind)); var s: Hull = (guns if not guns.is_empty() else up)[rng.randi() % maxi(1, guns.size() if not guns.is_empty() else up.size())]
	var p := l.shore + l.dir * rng.randf_range(2.0, 13.0) + l.dir.orthogonal() * rng.randf_range(-10.0, 10.0); if rng.randf() < 0.3: war._lob("rocket", _on(s, -0.2), p, l.side, 12.0, 1.3); war.sound("w_rocket", _on(s, 0.0), 0.7)
	else: _gun(s, p, 12.0, 1.0)
## the boats let out, abreast: the foot first, the tanks behind them
func _run(l: Landing, carry: Array) -> void:
	l.st = "run"; l.t = 0.0; var c := l.dir.orthogonal(); l.tanks = {}
	for i in BOATS + CUSHIONS:
		var b := Boat.new(); b.kind = "kaav" if i < BOATS else "lcac"; var x := (i - (BOATS - 1) * 0.5) * 2.5
		if b.kind == "lcac": var q := i - BOATS; b.troop = q / 3; b.n = q % 3; x = (-5.4 if b.troop == 0 else 5.4) + (b.n - 1) * 2.0; b.hp = 60.0; b.wait = 5.0 + b.troop * 2.5 + b.n * 0.5
		else: b.wait = 0.4 * absf(i - 2.5)
		var from: Hull = carry[i % carry.size()]; var line := l.sea; var run := l.sea.distance_to(l.shore)
		for k: float in [1.0, 0.8, 0.6, 0.4, 0.2]:   # (as wide apart as there is shore of the town's own land for them: not an islet, nor over an inlet)
			var a := l.sea + c * x * k; var far := 0.0; while far < 30.0 and Korea.level(a.x + l.dir.x * far, a.y + l.dir.y * far) == 0: far += 0.25
			if far > 2.0 and far < 30.0 and Korea.on_part(a + l.dir * (far + 1.5), l.part, 3.0).is_finite(): line = a; run = far; break
		b.p = from.p; b.yaw = from.yaw; b.way = PackedVector2Array([line, line + l.dir * (run + (0.5 if b.kind == "kaav" else 1.3))]); b.out = b.p; l.boats.push_back(b)
	war.tell("%s 상륙작전" % l.name, true); war.story("%s 상륙작전이 시작됩니다" % l.name); war.note(_ashore_at(l), 24.0, "landing", l); war.air.raid(l.side, l.shore + l.dir * 8.0)
func _splash(l: Landing, dt: float) -> void:   # (what is left of the shore's defenders fires at them)
	l.rain -= dt; if l.rain > 0.0: return
	l.rain = rng.randf_range(0.16, 0.5); var sea := l.boats.filter(func(b: Boat) -> bool: return b.alive and b.wait <= 0.0 and b.st == "in"); if sea.is_empty(): return
	var b: Boat = sea[rng.randi() % sea.size()]; var foes := war.near(l.shore, 24.0).filter(func(u: War.Unit) -> bool: return u.side != l.side).size(); var close := rng.randf() < minf(0.22, foes * 0.035); var p := b.p + (Vector2.ZERO if close else Vector2.from_angle(rng.randf_range(0, TAU)) * rng.randf_range(1.0, 3.2))
	if close: _boat_hit(l, b, 20.0); war.fx.pop(Vector3(p.x, 0.5, p.y), 0.4)
	if Korea.level(p.x, p.y) == 0: war.fx.splash(Vector3(p.x, KoreaArt.WATER_Y, p.y), rng.randf_range(0.6, 1.1)); war.sound("w_splash", Vector3(p.x, 0, p.y), 0.6)
func _boat_hit(l: Landing, b: Boat, dmg: float) -> void:
	b.hp -= dmg; if b.hp > 0.0 or not b.alive: return
	var at := Vector3(b.p.x, 0.4, b.p.y); b.alive = false; if b.st == "in": l.lost += 1
	war.fx.burst(at, 1.1); war.sound("w_boom", at, 0.7); if b.kind == "lcac": _troop(l, b.troop)
func _boat(l: Landing, b: Boat, dt: float) -> void:
	if not b.alive or b.st == "gone": return
	if b.wait > 0.0: b.wait -= dt; return
	b.t += dt; var top := (2.5 if b.kind == "kaav" else 3.6); var dry := Korea.level(b.p.x, b.p.y) > 0
	if b.st == "land":   # (its ramp down: whoever is in it goes ashore, the tank drives off)
		b.v = 0.0
		if b.kind == "lcac": var to := _tank_at(l, b); var k := minf(1.0, b.t / 2.2); var p := b.p.lerp(Vector2(to.x, to.z), k); b.cargo = Vector3(p.x, lerpf(0.45, maxf(0.3, war.ground(p.x, p.y)), minf(1.0, k * 1.6)), p.y); b.cyaw = lerp_angle(b.yaw, atan2(-l.dir.x, -l.dir.y), k)
		if b.t > (1.2 if b.kind == "kaav" else 2.4): _put(l, b); b.st = "out"; b.at = 0; b.t = 0.0
		return
	var to := b.way[b.at] if b.st == "in" else (b.way[0] if b.at == 0 else b.out); var d := to - b.p; b.v = move_toward(b.v, top * (0.4 if dry and b.kind == "kaav" else 1.0) * (0.7 if b.st == "out" and b.at == 0 else 1.0), dt * 2.5); var y := atan2(-d.x, -d.y)
	if b.st == "out" and b.at == 0: y += PI   # (off the shore stern first)
	b.yaw = rotate_toward(b.yaw, y, dt * 1.8); b.p = b.p.move_toward(to, b.v * dt)
	if not dry and rng.randf() < dt * 9.0: war.fx.puff(Vector3(b.p.x, 0.16, b.p.y), Vector3(rng.randf_range(-1, 1), 0.6, rng.randf_range(-1, 1)) * (0.8 if b.kind == "kaav" else 1.4), 0.06, 0.32 if b.kind == "kaav" else 0.6, 0.9, WarFx.FOAM, 0.0, -0.7)
	if d.length() > 0.15: return
	b.at += 1
	if b.at < 2: return
	if b.st == "in": b.st = "land"; b.t = 0.0; war.fx.dust(Vector3(b.p.x, maxf(0.1, war.ground(b.p.x, b.p.y)), b.p.y), 0.7, 5)
	else: b.st = "gone"
## where the hovercraft's tank comes to stand: its place in the troop it belongs to
func _troop_at(l: Landing, q: int) -> Vector2: return _dry(l, l.shore + l.dir.orthogonal() * (-5.4 if q == 0 else 5.4) + l.dir * 3.6)
## the nearest place to p from which there is a way to the town
func _dry(l: Landing, p: Vector2) -> Vector2: var o := Korea.on_part(p, l.part); return o if o.is_finite() else Korea.on_part(l.shore, l.part, 12.0)
func _tank_at(l: Landing, b: Boat) -> Vector3:
	var o: Vector2 = [Vector2(-1.15, 0.8), Vector2(0, -0.9), Vector2(1.15, 0.8)][b.n]; var c := l.dir.orthogonal(); var p := _troop_at(l, b.troop) + c * o.x - l.dir * o.y; return Vector3(p.x, 0, p.y)
func _put(l: Landing, b: Boat) -> void:
	var yaw := atan2(-l.dir.x, -l.dir.y)
	if l.put == 0: war.tell("%s, %s 상륙" % ["해병대" if l.side == 0 else War.SIDE[1], l.name], true); war.story("%s %s에 상륙했습니다" % ["해병대가" if l.side == 0 else "북한군이", l.name]); war.note(_ashore_at(l), 12.0, "beach", l); war.field.mark(l.shore, l.side, 9.0, 0.8)
	l.put += 1
	if b.kind == "kaav": war.ashore(l.side, "inf", _dry(l, b.p + l.dir * 1.0), yaw, l.goal, 6)
	else: l.tanks[b.troop] = int(l.tanks.get(b.troop, 0)) + 1; b.v = 0.0; b.st = "out"; _troop(l, b.troop)
## a troop of tanks is one unit from when the last of it that will come is ashore (the others may have been sunk)
func _troop(l: Landing, k: int) -> void:
	if int(l.tanks.get(k, 0)) <= 0 or l.boats.any(func(b: Boat) -> bool: return b.kind == "lcac" and b.troop == k and b.alive and b.st in ["in", "land"]): return
	war.ashore(l.side, "tank", _troop_at(l, k), atan2(-l.dir.x, -l.dir.y), l.goal, l.tanks[k]); l.tanks[k] = 0
	for b in l.boats: if b.kind == "lcac" and b.troop == k: b.cargo = Vector3.INF; b.n = -1

# ---------------- what it looks like ----------------
func _draw() -> void:
	var n := {}; for k: String in _mm: n[k] = 0
	var w := 0; var T := war.time
	for s in ships:
		var k := s.kind + str(s.side); var small := 1.0 if s.kind == "fast" else 0.45; var sunk_ := minf(1.0, s.gone / SINK * 1.4); var calm := 1.0 - sunk_
		var b := Basis(Vector3.UP, s.yaw) * Basis.from_euler(Vector3((0.02 * sin(T * 1.3 + s.id) * small + s.v * 0.018 * small) * calm + 0.34 * sunk_ * sunk_, 0, 0.035 * sin(T * 0.9 + s.id * 2.0) * small * calm + s.lean * sunk_)); var x := Transform3D(b, Vector3(s.p.x, KoreaArt.WATER_Y + 0.02 * sin(T * 1.1 + s.id * 1.3) + s.y, s.p.y))
		_lay(n, k, x); if GUN.has(s.kind): _lay(n, k + "t", x * Transform3D(Basis(Vector3.UP, s.aim), GUN[s.kind]))
		if s.v > 0.3 and w < 80 and s.gone < 3.0: w = _trail(w, s.p + Vector2(sin(s.yaw), cos(s.yaw)) * float(s.K.l) * -0.44, s.yaw, float(s.K.w) * (2.4 if s.kind != "fast" else 3.0), float(s.K.l) * 1.25 + s.v * 1.6, clampf(s.v / 2.4, 0.0, 1.0))
	for l in landings:
		for b in l.boats:
			if not b.alive or b.wait > 0.0 or b.st == "gone": continue
			var g := war.ground(b.p.x, b.p.y); var wet := Korea.level(b.p.x, b.p.y) == 0; var y := (-0.1 if b.kind == "kaav" else KoreaArt.WATER_Y - 0.02) if wet else g; b.set_meta("y", lerpf(b.get_meta("y", y), y, 0.2)); y = b.get_meta("y")
			var x := Transform3D(Basis(Vector3.UP, b.yaw) * Basis.from_euler(Vector3((0.05 * sin(T * 3.0 + b.wait * 9.0 + b.p.x) + 0.06) if wet else 0.05, 0, 0.04 * sin(T * 2.3 + b.p.y) if wet else 0.0)), Vector3(b.p.x, y, b.p.y)); _lay(n, b.kind + str(l.side), x)
			if wet and b.v > 0.4 and w < 80 and not (b.st == "out" and b.at == 0): w = _trail(w, b.p, b.yaw, 1.5 if b.kind == "kaav" else 3.0, 3.4 if b.kind == "kaav" else 5.5, clampf(b.v / top_of(b), 0.0, 1.0))
			if b.kind == "lcac" and b.st == "in": _tank(n, l.side, x * Transform3D(Basis.IDENTITY, Vector3(0, 0.34, 0.0)))
		for b in l.boats: if b.kind == "lcac" and b.st != "in" and b.cargo.is_finite() and b.n >= 0: _tank(n, l.side, Transform3D(Basis(Vector3.UP, b.cyaw), b.cargo))
	for k: String in _mm: (_mm[k] as MultiMesh).visible_instance_count = n[k]
	_wake.visible_instance_count = w
static func top_of(b: Boat) -> float: return 2.5 if b.kind == "kaav" else 3.6
func _tank(n: Dictionary, side: int, x: Transform3D) -> void: _lay(n, "c%d" % side, x); _lay(n, "ct%d" % side, x)
func _lay(n: Dictionary, k: String, x: Transform3D) -> void: var mm: MultiMesh = _mm[k]; if n[k] < mm.instance_count: mm.set_instance_transform(n[k], x); n[k] += 1
func _trail(w: int, p: Vector2, yaw: float, wide: float, long: float, k: float) -> int:
	_wake.set_instance_transform(w, Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(wide, 1, long)), Vector3(p.x, KoreaArt.WATER_Y + 0.025, p.y))); _wake.set_instance_color(w, Color(1, 1, 1, k)); return w + 1
