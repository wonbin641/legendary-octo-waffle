class_name War
extends Node3D
## Stage 8's war ((다음 버전), the owner's: "이 스테이지는 사실 스테이지라기보다 최종장을 위해 전쟁 시뮬레이션을 돌려서 시네마틱을 찍는
## 용도야"): two armies of a hundred units each fight it out by themselves over the whole of Korea, to be watched and filmed. Nobody
## aims at a man here. A unit (a platoon, a troop of tanks, a battery) moves and fires as one: it finds its way to the enemy's
## towns, meets the enemy's units along a front that moves, wears them down by volleys, falls back when it is broken and gathers
## itself in a town of its own; guns, rockets and missiles fire from behind, aeroplanes cross over (WarAir), towns come down
## (WarTown), and the great bombs fall (WarNuke). Each unit is led by one of the named soldiers (Soldiers).
##   plan      what the two sides mean to do (PLANS), `start` begins it again from a seed
##   turn      however it has gone, there comes the South's great counter-attack (_turn), and it ends one way: the South's army in every
##             town of the North (_won; the owner's: "결국엔 국군이 북한을 점령하는 걸로 결론이 나야 해")
##   win       the flags over the towns taken, those who give up, and the parade in Pyongyang once it is over (WarWin)
##   step      a moment of it; everything goes by it (slow motion, a pause)
##   order_*   what the director asks for from outside (WarUi): a barrage, an air raid, a missile, the bomb, an advance
##   events    what has just been worth looking at, for the camera that chooses for itself (WarCam)
##   sea       the two navies, and the landing the counter-attack begins with (WarSea)
##   tale      what a film's captions say of it, as it happens (story; WarSubs)
## The land is Korea's; nothing of the first-person game (Phys, Enemies, Guns) takes part.

const PLANS := {
	"all": {"name": "전면전", "say": "두 군대가 온 전선에서 맞붙습니다", "will": ["push", "push"], "nuke": 0.0, "turn": 240.0},
	"south": {"name": "북한군 공세", "say": "북한군이 군사분계선을 넘어 내려옵니다", "will": ["hold", "push"], "nuke": 0.0, "turn": 300.0},
	"north": {"name": "국군 북진", "say": "국군이 압록강을 향해 올라갑니다", "will": ["push", "hold"], "nuke": 0.0, "turn": 150.0},
	"guns": {"name": "포격전", "say": "한동안 아무도 넘지 않고 포와 미사일, 비행기로만 싸웁니다", "will": ["stay", "stay"], "nuke": 0.0, "turn": 240.0},
	"doom": {"name": "핵전쟁", "say": "전면전 끝에 핵무기가 오갑니다", "will": ["push", "push"], "nuke": 32.0, "turn": 150.0}}   # (turn: when the South's counter-attack comes, at the latest)
const LOW := [16, 40]                # ...or sooner: with no more towns, or no more units, than this left to the South
const LAST := 200.0                  # so long after it the North has nobody left to raise
const SIDE := ["국군", "북한군"]
## what a unit of each kind is: how many of it, its strength, how fast (m/s), how far it fires (and no nearer than), how often, how hard
const KIND := {
	"inf": {"name": "보병", "n": 6, "hp": 70.0, "v": 1.7, "r": 8.5, "cd": 0.9, "dmg": 1.5},
	"tank": {"name": "전차", "n": 3, "hp": 150.0, "v": 2.7, "r": 13.0, "cd": 2.4, "dmg": 6.0},
	"spg": {"name": "자주포", "n": 2, "hp": 70.0, "v": 2.0, "r": 58.0, "near": 12.0, "cd": 6.5, "dmg": 9.0},
	"mlrs": {"name": "방사포", "n": 2, "hp": 60.0, "v": 2.2, "r": 72.0, "near": 15.0, "cd": 18.0, "dmg": 4.5},
	"sam": {"name": "방공 미사일", "n": 1, "hp": 60.0, "v": 2.0, "r": 46.0, "cd": 6.5, "dmg": 0.0},
	"tel": {"name": "미사일", "n": 1, "hp": 55.0, "v": 1.6, "r": 300.0, "near": 40.0, "cd": 42.0, "dmg": 45.0}}
## which kinds a side's hundred are, in the order of its soldiers, over and over
const ORDER := [["tank", "inf", "inf", "spg", "tank", "inf", "inf", "tank", "inf", "sam", "inf", "tank", "mlrs", "inf", "inf", "tank", "spg", "inf", "tank", "inf", "inf", "tank", "sam", "inf", "tel"],
	["tank", "inf", "inf", "mlrs", "tank", "inf", "inf", "tank", "inf", "sam", "inf", "tank", "spg", "inf", "inf", "tank", "mlrs", "inf", "tank", "inf", "inf", "tank", "sam", "inf", "tel"]]
const AIM := {"tank": ["tank_t", Vector3.ZERO], "spg": ["spg_t", Vector3.ZERO], "mlrs": ["mlrs_t", Vector3(0, 0.36, 0.22)], "sam": ["sam_t", Vector3(0, 0.36, 0.25)], "tel": ["tel_t", Vector3(0, 0.34, 0.95)]}   # what of it is aimed, and about where it turns
const CELL := 16.0                   # the net the units are looked up in

class Unit:
	var id: int; var side: int; var who: int; var kind: String; var K: Dictionary
	var p: Vector2; var yaw := 0.0; var hp := 0.0; var left := 0; var alive := true; var first := 0
	var path := PackedVector2Array(); var at := 0; var goal := -1; var foe: Unit = null; var cd := 0.0; var think := 0.0; var back := false
	var moving := 0.0; var aim := 0.0; var lift := 0.0; var salvo := 0; var salvo_t := 0.0; var to := Vector2.ZERO; var told := Vector2.INF; var idle := 0.0; var chute := 0.0
	var ys := PackedFloat32Array(); var dead := PackedByteArray(); var fresh := true; var again := 2; var wait := 0.0   # (raised again so many times, so long after its end)
class Shot:
	var kind: String; var a: Vector3; var b: Vector3; var t := 0.0; var T := 1.0; var h := 0.0; var side := 0; var dmg := 0.0; var r := 1.0; var kt := 0.0; var air := false; var p := Vector3.ZERO; var f := Vector3.FORWARD; var puff := 0.0
class Town:
	var i: int; var name: String; var p: Vector2; var side: int; var was: int; var hold := 1.0; var r := 6.0; var main := true; var n := 0

## who holds what, and the burnt ground: two small pictures over the whole map (KoreaArt.ground)
class Relief:
	const W := 80; const H := 120
	var hold := PackedFloat32Array(); var _hold_b := PackedByteArray()   # (whose, and whether it is anybody's here at all)
	var burn := PackedByteArray(); var _ht: ImageTexture; var _bt: ImageTexture; var _burnt := true; var _t := 0.0
	func _init() -> void:
		hold.resize(W * H); _hold_b.resize(W * H * 2); burn.resize(Korea.NX * Korea.NZ * 2)
		for j in H:
			for i in W: hold[j * W + i] = float(Korea.NORTH_OF[mini(Korea.NZ - 1, j * 4 + 2) * Korea.NX + i * 4 + 2]); _hold_b[(j * W + i) * 2 + 1] = 0 if Korea.AWAY[mini(Korea.NZ - 1, j * 4 + 2) * Korea.NX + i * 4 + 2] else 255
		_push(); _ht = ImageTexture.create_from_image(Image.create_from_data(W, H, false, Image.FORMAT_RG8, _hold_b)); _bt = ImageTexture.create_from_image(Image.create_from_data(Korea.NX, Korea.NZ, false, Image.FORMAT_RG8, burn))
		var m := KoreaArt.ground(); m.set_shader_parameter("hold_tex", _ht); m.set_shader_parameter("burn_tex", _bt); m.set_shader_parameter("crater_n", 0)
	func _push() -> void:
		for c in W * H: _hold_b[c * 2] = int(hold[c] * 255.0)
	func mark(p: Vector2, side: int, r: float, k: float) -> void:
		var ci := int((p.x - Korea.X0) / 4.0); var cj := int((p.y - Korea.Z0) / 4.0); var q := ceili(r / 4.0)
		for j in range(maxi(0, cj - q), mini(H - 1, cj + q) + 1):
			for i in range(maxi(0, ci - q), mini(W - 1, ci + q) + 1):
				var d := Vector2(i - ci, j - cj).length() * 4.0
				if d < r: hold[j * W + i] = move_toward(hold[j * W + i], float(side), k * (1.0 - 0.6 * d / r))
	func sweep(k: float) -> void:   # (all of it the South's, a little at a time)
		for c in W * H: hold[c] = maxf(0.0, hold[c] - k)
	func of(p: Vector2) -> float: return hold[clampi(int((p.y - Korea.Z0) / 4.0), 0, H - 1) * W + clampi(int((p.x - Korea.X0) / 4.0), 0, W - 1)]
	func scorch(p: Vector2, r: float, k: float) -> void: _dab(p, r, k, 0)
	func ash(p: Vector2, r: float, k: float) -> void: _dab(p, r, k, 1)
	func _dab(p: Vector2, r: float, k: float, ch: int) -> void:
		_burnt = true
		for j in range(Korea.cz(p.y - r), Korea.cz(p.y + r) + 1):
			for i in range(Korea.cx(p.x - r), Korea.cx(p.x + r) + 1):
				var d := Korea.mid(i, j).distance_to(p) / maxf(r, 0.6)
				if d < 1.0: var c := (j * Korea.NX + i) * 2 + ch; burn[c] = mini(255, burn[c] + int(255.0 * k * (1.0 - d * d)))
	func step(dt: float) -> void:
		_t -= dt
		if _t > 0.0: return
		_t = 0.2; _push(); _ht.update(Image.create_from_data(W, H, false, Image.FORMAT_RG8, _hold_b))
		if _burnt: _burnt = false; _bt.update(Image.create_from_data(Korea.NX, Korea.NZ, false, Image.FORMAT_RG8, burn))

var K: Korea; var world: World
var fx: WarFx; var town: WarTown; var air: WarAir; var field: Relief; var win: WarWin; var sea: WarSea
var units: Array[Unit] = []; var towns: Array[Town] = []; var shots: Array[Shot] = []; var nukes: Array[WarNuke] = []; var fires: Array = []; var craters: Array = []
var events: Array = []               # [{at, w, t, kind, ref}] the latest last
var plan := "all"; var seed_ := 1; var R := RandomNumberGenerator.new()
var time := 0.0; var over := -1      # who has won (-1: nobody yet; 0: the South, the only end there is)
var turned := -1.0                   # when the counter-attack began (-1: not yet)
var lost := [0, 0]; var razed := 0; var bombs := 0
var show_hold := true
var tale: Array = []                 # [when, what is told] (story)
var fighting := 0.0                  # how much of the two armies has an enemy before it, for the music (0..1)
var say: Callable                    # (text, big) what the screen tells (WarUi)
var jolt := 0.0                      # how the picture shakes, for the camera
var _mm := {}; var _net := {}; var _net_t := 0.0; var _town_t := 0.0; var _far := 0.0; var _doom := 0.0; var _burn_t := 0.0; var _shot_mm := {}; var _chutes: MultiMesh; var _ways := 0
var step_ms := 0.0

func setup(w: World, plan_ := "all", s := 1) -> void:
	world = w; K = w.korea; name = "War"; start(plan_, s)

## begin again: the armies where they stood, the towns whole
func start(plan_: String, s: int) -> void:
	_loose()
	for c in get_children(): remove_child(c); c.free()
	plan = plan_; seed_ = s; R.seed = s * 7919 + 17; time = 0.0; over = -1; turned = -1.0; lost = [0, 0]; razed = 0; bombs = 0; jolt = 0.0; fighting = 0.0; orders = []; _doom = 0.0; _heard = {}; _late = []; _net_t = 0.0; _town_t = 0.0; _burn_t = 0.0; _far = 0.0; _mm = {}; _shot_mm = {}; _net = {}
	units.clear(); towns.clear(); shots.clear(); nukes.clear(); fires.clear(); craters.clear(); events.clear(); tale.clear()
	fx = WarFx.new(); add_child(fx); fx.rng.seed = s; field = Relief.new(); _marks_up()
	town = WarTown.new(); add_child(town); town.war = self; town.setup(K, fx); air = WarAir.new(); add_child(air); air.setup(self); win = WarWin.new(); add_child(win); sea = WarSea.new(); add_child(sea)
	var all := Korea.towns()
	for i in all.size():
		var t := Town.new(); t.i = i; t.name = all[i][0]; t.p = Korea.at(all[i][1], all[i][2]); t.side = 0 if i < Korea.CITIES.size() else 1; t.was = t.side; t.r = 3.5 + 2.0 * sqrt(float(all[i][3])); t.main = Korea.way(t.p, Korea.at(127.4, 36.3)).size() > 1; towns.push_back(t)
	win.setup(self); _muster(); _look_ready(); sea.setup(self); hold_shown(show_hold); _rings(); story(PLANS[plan].say)

## done with: nothing left holding anything else
func close() -> void:
	_loose(); say = Callable()
	if air != null: air.war = null
	if town != null: town.war = null
	if win != null: win.war = null; win.K = null
	if sea != null: sea.war = null
	air = null; town = null; fx = null; field = null; win = null; sea = null
func _loose() -> void:
	for u in units: u.foe = null
	if air != null:
		for a in air.planes: a.foe = null; a.ship = null
		for s in air.seekers: s.foe = null
		air.planes.clear(); air.seekers.clear()
	for n in nukes: n.war = null
	if sea != null: sea.close()
	if town != null: town.falls.clear(); town.bits.clear()
	units.clear(); shots.clear(); nukes.clear(); events.clear(); _net.clear()

func _marks_up() -> void:
	for m: Dictionary in K.marks: m.up = true; m.hurt = 0.0; (m.node as Node3D).visible = true; (m.node as Node3D).transform = Transform3D.IDENTITY
	for f: Dictionary in K.flags: KoreaArt.hoist(f, f.was); (f.node as Node3D).position.y = f.y
	if K.fence != null:
		for i in K.fence_at.size(): if K.has_meta("f%d" % i): K.fence.multimesh.set_instance_transform(i, K.get_meta("f%d" % i)); K.remove_meta("f%d" % i)
	_ground_set("glows", [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
func _ground_set(k: String, v) -> void: KoreaArt.ground().set_shader_parameter(k, v)
func hold_shown(on: bool) -> void: show_hold = on; _ground_set("hold", 1.0 if on else 0.0); for l in K.name_tags: (l as Node3D).visible = on

## the hundred of each side: half of them along the line, the rest about their leaders' home towns
func _muster() -> void:
	var line := PackedVector2Array(); var bl := Korea.line(Korea.BORDER)
	for i in range(3, bl.size() - 1): line.push_back(bl[i])
	for side in 2:
		var men := Soldiers.of(side); var front := 0
		for i in men.size():
			var u := Unit.new(); u.id = units.size(); u.side = side; u.who = i; u.kind = ORDER[side][i % 25]; u.K = KIND[u.kind]; u.hp = u.K.hp; u.left = u.K.n; var c := Korea.city(str(men[i].city)); var home := Korea.at(c[1], c[2]); var up := -1.0 if side else 1.0
			var ok: bool = towns[Korea.towns().find(c)].main
			if u.kind in ["inf", "tank"] and (i % 2 == 0 or not ok):
				var k := fposmod(front * 0.61803 + 0.13, 1.0) * (line.size() - 1.001); front += 1; home = line[int(k)].lerp(line[int(k) + 1], fmod(k, 1.0)) + Vector2(R.randf_range(-2, 2), up * R.randf_range(6.0, 20.0))
			elif u.kind in ["spg", "mlrs"] or not ok: home = line[(i * 5) % line.size()] + Vector2(R.randf_range(-4, 4), up * R.randf_range(26.0, 40.0))
			else: home += Vector2.from_angle(R.randf_range(0, TAU)) * R.randf_range(6.0, 13.0)
			var q := Korea.open_cell(home)
			for t in 8:   # (inland of its own side, neither in the sea nor over the line)
				if q.x >= 0 and _own(Korea.mid(q.x * 2, q.y * 2) + Vector2(0.5, 0.5), side): break
				home.y += up * 3.0; q = Korea.open_cell(home)
			if q.x < 0: q = Korea.open_cell(Korea.at(127.4, 36.3 if side == 0 else 39.1))
			u.p = Vector2(Korea.X0 + (q.x + 0.5) * 2.0, Korea.Z0 + (q.y + 0.5) * 2.0) + Vector2(R.randf_range(-0.8, 0.8), R.randf_range(-0.8, 0.8)); if not _own(u.p, side): u.p = Vector2(Korea.X0 + (q.x + 0.5) * 2.0, Korea.Z0 + (q.y + 0.5) * 2.0)
			u.yaw = 0.0 if side == 0 else PI; u.aim = u.yaw; u.think = R.randf() * 1.2; u.cd = R.randf_range(1.0, float(u.K.cd)); u.ys.resize(u.K.n); u.dead.resize(u.K.n)
			for n in u.K.n: var f := spot(u, n); u.ys[n] = ground(f.x, f.y)
			units.push_back(u)

func _own(p: Vector2, side: int) -> bool: var c := Korea.cell(p.x, p.y); return (Korea.LEVEL[c] > 0 or Korea.RIVER[c] != 0) and (Korea.NORTH_OF[c] != 0) == (side == 1)

## the pictures: a multimesh to each side's each kind, and one more for what is aimed
func _look_ready() -> void:
	var count := {}
	for u in units: var k := u.kind + str(u.side); u.first = count.get(k, 0); count[k] = u.first + int(u.K.n)
	for k: String in count:
		var kind := k.left(-1); var side := int(k.right(1)); _mm[k] = _field(WarArt.mesh(kind, side), count[k] + (6 * (8 + SEA.inf) if kind == "inf" else (3 * SEA.tank if kind == "tank" else 0)))
		if AIM.has(kind): _mm[k + "t"] = _field(WarArt.mesh(AIM[kind][0], side), count[k] + (3 * SEA.tank if kind == "tank" else 0))
	for side in 2: _mm["n%d" % side] = count.get("inf%d" % side, 0); _mm["m%d" % side] = count.get("tank%d" % side, 0)   # (the places left for those who come down by parachute, and over the sea)
	for q: Array in [["shell", 90], ["rocket", 140], ["missile", 90], ["bomb", 90], ["ballistic", 12], ["abomb", 4]]: _shot_mm[q[0]] = _field(WarArt.mesh(q[0]), q[1])
	_chutes = _field(WarArt.mesh("chute", 1), 48)
func _field(m: Mesh, n: int) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = m; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, GONE); mm.set_instance_color(i, Color.WHITE)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = KoreaArt.mat(); mi.custom_aabb = AABB(Vector3(-600, -50, -800), Vector3(1200, 600, 1500)); add_child(mi); MoonShadow.caster(mi); return mm
const GONE := Transform3D(Basis(Vector3(0.001, 0, 0), Vector3(0, 0.001, 0), Vector3(0, 0, 0.001)), Vector3(0, -900, 0))

# ---------------- the ground ----------------
func ground(x: float, z: float) -> float:
	var y := Korea.top(x, z)
	for c: Vector4 in craters: var q := Vector2(x - c.x, z - c.y).length() / c.z; if q < 1.0: y -= c.w * (1.0 - smoothstep(0.0, 1.0, q))
	return y
func dig(p: Vector2, r: float, deep: float) -> void:
	if Korea.level(p.x, p.y) == 0: return
	craters.push_back(Vector4(p.x, p.y, r, deep))
	if craters.size() > 8: craters.pop_front()
	var a := craters.duplicate(); while a.size() < 8: a.push_back(Vector4.ZERO)
	_ground_set("craters", a); _ground_set("crater_n", craters.size())
func _rings() -> void:
	var a := []; var g := []
	for i in 4:
		if i >= nukes.size(): a.push_back(Vector4.ZERO); g.push_back(Vector4.ZERO); continue
		var n := nukes[i]; a.push_back(Vector4(n.at.x, n.at.z, WarNuke.front(n.kt, n.t), clampf(1.4 - WarNuke.front(n.kt, n.t) / (n.S * 5.0), 0.0, 1.0))); g.push_back(Vector4(n.at.x, n.at.z, n.S * 1.2, exp(-n.t / 14.0)))
	_ground_set("rings", a); _ground_set("glows", g)

# ---------------- as it goes on ----------------
func step(dt: float) -> void:
	var t0 := Time.get_ticks_usec(); time += dt; fx.step(dt); jolt = maxf(0.0, jolt - dt * 0.9)
	_net_t -= dt; if _net_t <= 0.0: _net_t = 0.25; _cast_net()
	_ways = 0
	for u in units:
		if u.alive: _unit(u, dt)
		elif u.again > 0 and over < 0: u.wait -= dt; if u.wait <= 0.0: _raise(u)
	for u in units: _draw_unit(u, dt)
	_shots(dt); air.step(dt); sea.step(dt); town.step(dt); win.step(dt)
	for n in nukes.duplicate(): n.step(dt)
	if not nukes.is_empty() or _far > 0.0: _rings(); _far = 1.0 if not nukes.is_empty() else 0.0
	_town_t -= dt; if _town_t <= 0.0: _town_t = 0.5; _towns(0.5)
	if not _late.is_empty(): _thunder()
	_burn_t -= dt
	if _burn_t <= 0.0:
		_burn_t = 0.3
		for f in fires: f[1] -= 0.3
		fires = fires.filter(func(f: Array) -> bool: return f[1] > 0.0)
		for f in fires: if fx.rng.randf() < 0.45: fx.puff(f[0], Vector3(0, 1.0, 0), 0.18, fx.rnd(0.5, 1.1), fx.rnd(2.5, 5.0), WarFx.SMOKE * fx.rnd(0.7, 1.5), 0.8, 0.7, 0.6, 1.4)
		if fires.size() > 70: fires = fires.slice(fires.size() - 70)
	field.step(dt)
	if float(PLANS[plan].nuke) > 0.0 and over < 0:   # (핵전쟁: the North's first, the allies' answer, and so on)
		if time > float(PLANS[plan].nuke) + _doom * 13.0 and _doom < 6.0: _doom += 1.0; var s := int(_doom) % 2; var aims := towns.filter(func(t: Town) -> bool: return t.main and t.side != s and town.standing(t.i) > 0.5 and Korea.towns()[t.i][3] > 2); if not aims.is_empty(): var t: Town = aims[R.randi() % aims.size()]; order_nuke(s, t.p, float(WarNuke.YIELDS[mini(2, int(R.randf_range(0.0, 2.6)))]), R.randf() < 0.4)
	step_ms = lerpf(step_ms, (Time.get_ticks_usec() - t0) / 1000.0, 0.1)

func _cast_net() -> void:
	_net.clear()
	for u in units:
		if not u.alive: continue
		var c := Vector2i(floori(u.p.x / CELL), floori(u.p.y / CELL)); if not _net.has(c): _net[c] = []
		_net[c].push_back(u)
func near(p: Vector2, r: float) -> Array:
	var o := []; var a := Vector2i(floori((p.x - r) / CELL), floori((p.y - r) / CELL)); var b := Vector2i(floori((p.x + r) / CELL), floori((p.y + r) / CELL))
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			for u: Unit in _net.get(Vector2i(i, j), []): if u.alive and u.p.distance_squared_to(p) < r * r: o.push_back(u)
	return o
## the nearest of the other side's within r (and beyond `least`)
func nearest_foe(u: Unit, r: float, least := 0.0) -> Unit:
	var best: Unit = null; var bd := r
	for v: Unit in (near(u.p, r) if r < 40.0 else units):
		if v.side == u.side or not v.alive: continue
		var d := v.p.distance_to(u.p); if d < bd and d > least: bd = d; best = v
	return best

func will(side: int) -> String:
	var w: String = PLANS[plan].will[side]
	if turned >= 0.0: return "hold" if side else "push"
	return "hold" if w == "push" and lost[side] > lost[1 - side] + 28 else w

func _unit(u: Unit, dt: float) -> void:
	if u.chute > 0.0: u.chute -= dt * 2.2; return
	if over >= 0 and u.side == 1: u.foe = null; u.path = PackedVector2Array(); u.moving = 0.0; return   # (it has given up: WarWin)
	u.cd -= dt; u.think -= dt; u.moving = maxf(0.0, u.moving - dt * 3.0)
	if u.think <= 0.0: u.think = 0.7 + R.randf() * 0.5; _think(u)
	if u.salvo > 0:
		u.salvo_t -= dt
		if u.salvo_t <= 0.0: u.salvo -= 1; u.salvo_t = 0.16; _rocket(u)
	var f := u.foe
	if f != null and not f.alive: f = null; u.foe = null
	var arty := u.kind in ["spg", "mlrs", "tel"]; var go := not u.path.is_empty() and u.at < u.path.size()
	if f != null:
		var d := f.p.distance_to(u.p); var want := atan2(-(f.p.x - u.p.x), -(f.p.y - u.p.y)); u.aim = lerp_angle(u.aim, want, 1.0 - exp(-dt * 3.0))
		if u.cd <= 0.0 and d < float(u.K.r) * 1.1: u.cd = float(u.K.cd) * R.randf_range(0.8, 1.3); _fire(u, f)
		if arty or not u.back and d < float(u.K.r) * (0.55 if u.kind == "tank" else 0.7): go = false
	else: u.aim = lerp_angle(u.aim, u.yaw, 1.0 - exp(-dt * 1.5))
	if arty: u.lift = move_toward(u.lift, (1.35 if u.kind == "tel" else 0.75) if f != null and not go else 0.0, dt * 0.5)
	if go:
		var to := u.path[u.at]; var d := to - u.p
		if d.length() < 1.3: u.at += 1
		else:
			var push := Vector2.ZERO
			for v: Unit in _net.get(Vector2i(floori(u.p.x / CELL), floori(u.p.y / CELL)), []): if v != u and v.alive: var e := u.p - v.p; var l := e.length(); if l < 3.2 and l > 0.01: push += e / l * (3.2 - l) * 0.3
			var dir := (d.normalized() + push).normalized(); var wet := 0.45 if Korea.level(u.p.x, u.p.y) == 0 else 1.0; var v := float(u.K.v) * wet * (1.25 if u.back else 1.0); var q := u.p + dir * v * dt
			if Korea.roads.is_point_solid(Korea.road_cell(q)): q = u.p + d.normalized() * v * dt
			u.p = q; u.yaw = lerp_angle(u.yaw, atan2(-dir.x, -dir.y), 1.0 - exp(-dt * 2.6)); u.moving = 1.0
			if u.kind != "inf" and fx.rng.randf() < dt * 1.6 and wet == 1.0: fx.puff(Vector3(u.p.x, ground(u.p.x, u.p.y) + 0.05, u.p.y), Vector3(-dir.x * 0.6, 0.35, -dir.y * 0.6), 0.12, 0.5, 1.6, WarFx.DUST * 1.2, 0.0, 0.15)
			if absf(u.p.y - u.told.y) + absf(u.p.x - u.told.x) > 1.0: u.told = u.p; _through(u.p)

## the line's fence goes down where something drives through it
func _through(p: Vector2) -> void:
	if Korea.FENCE[Korea.cell(p.x, p.y)] == 0: return
	for i in K.fence_at.size():
		if K.fence_at[i].distance_to(p) < 1.7 and not K.has_meta("f%d" % i):
			var x := K.fence.multimesh.get_instance_transform(i); K.set_meta("f%d" % i, x); K.fence.multimesh.set_instance_transform(i, Transform3D(x.basis * Basis(Vector3.RIGHT, 1.45 * (1.0 if i % 2 else -1.0)), x.origin + Vector3(0, 0.03, 0)))

func _think(u: Unit) -> void:
	var w := will(u.side); var arty := u.kind in ["spg", "mlrs", "tel"]
	if u.kind == "sam" or over >= 0: u.foe = null   # (it is over: nobody fires any more)
	else: u.foe = nearest_foe(u, float(u.K.r), float(u.K.get("near", 0.0)))
	if not u.back and u.hp < float(u.K.hp) * 0.3 and not arty: u.back = true; u.path = PackedVector2Array()
	if u.back:   # broken: back to the nearest town of its own, till it is itself again
		var t := _town_near(u.p, u.side)
		if t == null: u.back = false; return
		if u.p.distance_to(t.p) < t.r + 5.0:   # (a block of its own: an elif after a one-line `if a: if b:` goes with the inner if)
			u.hp += 4.5; u.path = PackedVector2Array(); if u.hp > float(u.K.hp) * 0.75: u.back = false; u.goal = -1; return
		elif u.path.is_empty() or u.at >= u.path.size(): _go(u, t.p + Vector2(R.randf_range(-6, 6), R.randf_range(-6, 6)))
		return
	if u.to != Vector2.ZERO:   # the director sent it
		if u.p.distance_to(u.to) < 5.0:
			u.idle += 1.0; if u.idle > 25.0: u.to = Vector2.ZERO; u.idle = 0.0
		elif u.path.is_empty() or u.at >= u.path.size(): _go(u, u.to + Vector2(R.randf_range(-4, 4), R.randf_range(-4, 4)))
		return
	if over >= 0:   # (off the parade's way, and there they stand)
		if (u.path.is_empty() or u.at >= u.path.size()): u.path = win.aside(u.p); u.at = 0
		return
	if w == "stay" or (arty and u.foe != null): u.path = PackedVector2Array(); return
	var stale := u.path.is_empty() or u.at >= u.path.size()
	if u.goal >= 0 and towns[u.goal].side == u.side and w == "push" and u.kind != "sam": stale = true
	if not stale: return
	var t: Town = null; var bd := INF
	for q in towns:
		if not q.main or (w == "push" and u.kind != "sam") == (q.side == u.side): continue
		var d := q.p.distance_to(u.p) * R.randf_range(0.85, 1.15) + q.n * 5.0
		if w == "hold" or u.kind == "sam": d = q.p.distance_to(u.p) * 0.45 + _edge(q) + q.n * 9.0
		if d < bd: bd = d; t = q
	if t == null: u.path = PackedVector2Array(); return
	u.goal = t.i; t.n += 1; var aim := t.p + Vector2.from_angle(R.randf_range(0, TAU)) * R.randf_range(0.0, t.r)
	if w == "hold": aim = t.p + Vector2(R.randf_range(-11, 11), (-1.0 if u.side == 0 else 1.0) * R.randf_range(4.0, 15.0))
	if arty or u.kind == "sam": aim = u.p.lerp(t.p, 0.5) if w == "push" and u.p.distance_to(t.p) > 40.0 else (u.p if w == "push" else t.p + Vector2(R.randf_range(-8, 8), (1.0 if u.side == 0 else -1.0) * R.randf_range(2, 12)))
	if aim != u.p: _go(u, aim)
func _go(u: Unit, p: Vector2) -> void:
	if _ways > 6: u.think = 0.05; return   # (a few ways a step: the rest a moment later)
	_ways += 1; u.path = Korea.way(u.p, p); u.at = mini(1, u.path.size())
## a unit wiped out is made up again a while later in one of its side's towns farthest from the line
func _raise(u: Unit) -> void:
	var ours := u.side == 0 and turned >= 0.0; var l := towns.filter(func(t: Town) -> bool: return t.main and t.side == u.side and (not ours or t.hold >= 1.0))
	if l.is_empty() and ours: l = [towns[Korea.towns().find(Korea.city("부산"))]]   # (nothing left to it: they land at Busan)
	if l.is_empty(): u.again = 0; return
	var far := {}; for t: Town in l: far[t] = _edge(t)
	l.sort_custom(func(a: Town, b: Town) -> bool: return far[a] < far[b] if ours else far[a] > far[b]); var t: Town = l[R.randi() % mini(6, l.size())]   # (the counter-attack's come up close behind it)
	var q := Korea.open_cell(t.p + Vector2.from_angle(R.randf_range(0, TAU)) * R.randf_range(2.0, t.r + 3.0)); if q.x < 0: u.wait = 5.0; return
	if not ours: u.again -= 1
	u.alive = true; u.hp = u.K.hp; u.left = u.K.n; u.dead.fill(0); u.p = Vector2(Korea.X0 + (q.x + 0.5) * 2.0, Korea.Z0 + (q.y + 0.5) * 2.0); u.path = PackedVector2Array(); u.goal = -1; u.foe = null; u.back = false; u.to = Vector2.ZERO; u.told = Vector2.INF; u.lift = 0.0; u.think = R.randf(); u.fresh = true
	var key := u.kind + str(u.side)
	for n in int(u.K.n):
		var f := spot(u, n); u.ys[n] = ground(f.x, f.y); (_mm[key] as MultiMesh).set_instance_color(u.first + n, Color.WHITE)
		if AIM.has(u.kind): (_mm[key + "t"] as MultiMesh).set_instance_color(u.first + n, Color.WHITE)
func _town_near(p: Vector2, side: int) -> Town:
	var o: Town = null; var bd := INF
	for t in towns: if t.main and t.side == side: var d := t.p.distance_to(p); if d < bd: bd = d; o = t
	return o
## how far a town is from the other side's nearest
func _edge(t: Town) -> float:
	var bd := 400.0
	for q in towns: if q.main and q.side != t.side: bd = minf(bd, q.p.distance_to(t.p))
	return bd

func _towns(dt: float) -> void:
	for t in towns:
		t.n = 0
		if not t.main or over >= 0: continue
		var c := [0, 0]
		for u: Unit in near(t.p, t.r + 4.0): if u.chute <= 0.0 and not u.back and u.kind in ["inf", "tank"]: c[u.side] += 1
		if c[1 - t.side] > 0 and c[t.side] == 0:
			t.hold -= dt * 0.14 * minf(3.0, c[1 - t.side]); field.mark(t.p, 1 - t.side, 9.0, 0.10)
			if t.hold <= 0.0: t.side = 1 - t.side; t.hold = 0.6; field.mark(t.p, t.side, 24.0, 1.0); _fallen(t)
		else: t.hold = minf(1.0, t.hold + dt * 0.05); field.mark(t.p, t.side, 12.0, 0.03)
	if over >= 0: field.sweep(dt * 0.12); return
	for u in units: if u.alive and u.chute <= 0.0: field.mark(u.p, u.side, 11.0 if u.kind in ["inf", "tank"] else 5.0, 0.16)
	for u in units: if u.alive and u.goal >= 0 and not u.path.is_empty(): towns[u.goal].n += 1
	var up := 0; var busy := 0
	for u in units: if u.alive: up += 1; if u.foe != null: busy += 1
	fighting = lerpf(fighting, float(busy) / maxf(1.0, up), 0.25)
	if turned < 0.0:
		if time >= float(PLANS[plan].turn) or towns.filter(func(t: Town) -> bool: return t.main and t.side == 0).size() <= LOW[0] or standing(0) <= LOW[1]: _turn()
	elif time > turned + LAST:
		for u in units: if u.side == 1: u.again = 0
	if turned >= 0.0 and towns.all(func(t: Town) -> bool: return not t.main or t.side == 0): _won()

## a town has changed hands. Pyongyang's fall is told large, and the camera goes there
func _fallen(t: Town) -> void:
	var great := t.name == "평양" and t.side == 0; note(Vector3(t.p.x, 2, t.p.y), 21.0 if great else 3.0, "town", t)
	win.fallen(t)   # (its flag is the holder's)
	if t.name in ["서울", "평양"]: story("%s %s의 손에 %s" % [Races.josa(t.name, "이가"), SIDE[t.side], "들어왔습니다" if t.side == 0 else "넘어갔습니다"])
	if t.side == t.was: tell("%s 탈환 · %s" % [t.name, SIDE[t.side]])
	else: tell("%s %s · %s" % [t.name, "점령" if t.side == 0 else "함락", SIDE[t.side]], great)
## the South's great counter-attack: all it has lost is made up again, and again after that; the North holds what it has, and is raised once more at most
func _turn() -> void:
	turned = time; sea._refit(); tell("국군 총반격", true); story("국군의 총반격이 시작됩니다"); Snd.play("w_siren", 0.5, null, true)
	for u in units:
		u.goal = -1
		if u.side == 1: u.again = mini(u.again, 1)
		elif u.who < 100: u.again = 2; if not u.alive: u.wait = R.randf_range(1.0, 30.0)
func _won() -> void:
	over = 0; var p := Korea.at(127.0, 39.9); tell("국군, 북한 전역 점령", true); story("국군이 북한 전역을 점령했습니다"); note(Vector3(p.x, 0, p.y), 30.0, "end")
	for u in units: u.foe = null; u.salvo = 0; u.to = Vector2.ZERO; u.path = PackedVector2Array()
	air.stand_down(); win.begin()
## the end at once, for a camera that will not wait for it (the desk's 결말 보기): every town the South's, all the North's units left giving up where they are
func conquer() -> void:
	if over >= 0: return
	if turned < 0.0: turned = time
	for u in units: if not u.alive: u.again = 0
	for s in shots: s.dmg = 0.0; s.kt = 0.0
	for t in towns: if t.main and t.side == 1: t.side = 0; t.hold = 1.0; win.fallen(t)
	_won()
func capital_taken() -> bool: return towns.any(func(t: Town) -> bool: return t.name == "평양" and t.side == 0)
func taken() -> int: return towns.filter(func(t: Town) -> bool: return t.was == 1 and t.side == 0).size()

func held(side: int) -> int: return towns.filter(func(t: Town) -> bool: return t.side == side).size()
func standing(side: int) -> int: return units.filter(func(u: Unit) -> bool: return u.alive and u.side == side).size()

# ---------------- fire ----------------
func _muzzle(u: Unit, n: int) -> Vector3:
	var f := spot(u, n); return Vector3(f.x, u.ys[n] + (0.3 if u.kind == "inf" else 0.5), f.y)
func _live(u: Unit) -> int:
	for k in 6: var n := R.randi() % int(u.K.n); if u.dead[n] == 0: return n
	return 0
func _fire(u: Unit, f: Unit) -> void:
	var a := _muzzle(u, _live(u)); var fw := Vector3(-sin(u.aim), 0, -cos(u.aim))
	match u.kind:
		"inf":
			for i in 3 + u.left:
				a = _muzzle(u, _live(u)); var b := _muzzle(f, _live(f)) + fx.ball_dir() * 0.35; var d := b - a; var l := d.length(); if l < 0.1: continue
				fx.streak(a, d / l * 34.0, 0.7, 0.028, l / 34.0, Color(1.0, 0.85, 0.45) if u.side == 0 else Color(0.55, 1.0, 0.5), 0.0, fx.rnd(0.0, 0.6))
			strike(f, float(u.K.dmg) * (0.4 + 0.6 * u.left / 6.0) * (0.3 if f.kind == "tank" else 1.0) * R.randf_range(0.6, 1.4), a); sound("far_rifle", a, 0.35)
			if f.kind == "tank" and R.randf() < 0.22: _shoot("missile", a, _muzzle(f, _live(f)), 0.5, 0.6, u.side, 9.0, 0.8)   # (a rocket at the armour)
			if town.houses.size() > 0 and R.randf() < 0.06: note(a, 0.6, "fight", u)
		"tank":
			var b := _muzzle(f, _live(f)); a += fw * 0.9; fx.pop(a + fw * 0.2, 0.28); fx.dust(a - Vector3(0, 0.4, 0), 0.5, 2); fx.lamp(a, 4.0, 1.2, 0.12)
			_shoot("shell", a, b + fx.ball_dir() * R.randf_range(0.0, 0.8), a.distance_to(b) / 30.0, 0.25, u.side, float(u.K.dmg), 0.95); sound("w_gun", a, 0.6)
			if R.randf() < 0.15: note(a, 1.2, "fight", u)
		"spg":
			for n in int(u.K.n):
				if u.dead[n] != 0: continue
				a = _muzzle(u, n) + fw * 0.7 + Vector3(0, 0.6, 0); fx.pop(a, 0.4); fx.dust(a - Vector3(0, 1.0, 0), 0.7, 2); fx.lamp(a, 5.0, 1.4, 0.14); var to := Vector2(f.p.x, f.p.y) + Vector2.from_angle(R.randf_range(0, TAU)) * R.randf_range(0.0, 3.0); _lob("shell", a, to, u.side, float(u.K.dmg), 1.35)
			sound("w_gun", a, 0.9); if R.randf() < 0.2: note(a, 1.3, "guns", u)
		"mlrs": u.salvo = 6 * u.left; u.salvo_t = 0.0; note(a, 2.2, "guns", u)
		"tel": order_missile_from(u, f.p)
func _rocket(u: Unit) -> void:
	if u.foe == null: u.salvo = 0; return
	var n := u.salvo % int(u.K.n); if u.dead[n] != 0: return
	var a := _muzzle(u, n) + Vector3(0, 0.3, 0); _lob("rocket", a, u.foe.p + Vector2.from_angle(R.randf_range(0, TAU)) * R.randf_range(0.5, 6.0), u.side, float(u.K.dmg), 1.2); fx.pop(a, 0.25); sound("w_rocket", a, 0.5)
## over the hills and down on a place on the ground
func _lob(kind: String, a: Vector3, p: Vector2, side: int, dmg: float, r: float) -> Shot:
	var b := Vector3(p.x, ground(p.x, p.y), p.y); var d := a.distance_to(b); return _shoot(kind, a, b, 0.9 + d / 24.0, 3.0 + d * 0.27, side, dmg, r)
func _shoot(kind: String, a: Vector3, b: Vector3, T: float, h: float, side: int, dmg: float, r: float) -> Shot:
	var s := Shot.new(); s.kind = kind; s.a = a; s.b = b; s.T = maxf(0.06, T); s.h = h; s.side = side; s.dmg = dmg; s.r = r; s.p = a; s.f = (b - a).normalized(); shots.push_back(s); return s

func _shots(dt: float) -> void:
	var n := {}; for k: String in _shot_mm: n[k] = 0
	var i := 0
	while i < shots.size():
		var s := shots[i]; s.t += dt; var k := minf(1.0, s.t / s.T); var was := s.p
		if s.kind == "bomb" or s.kind == "abomb": s.p = Vector3(lerpf(s.a.x, s.b.x, k), lerpf(s.a.y, s.b.y, k * k), lerpf(s.a.z, s.b.z, k))
		elif s.kind == "ballistic": var e := k * k * (3.0 - 2.0 * k) if k < 0.5 else k; s.p = s.a.lerp(s.b, lerpf(e, k, 0.4)) + Vector3(0, s.h * sin(PI * pow(k, 0.85)), 0)
		else: s.p = s.a.lerp(s.b, k) + Vector3(0, s.h * 4.0 * k * (1.0 - k), 0)
		if s.p.distance_squared_to(was) > 1e-6: s.f = (s.p - was).normalized()
		s.puff -= dt
		if s.puff <= 0.0 and s.kind in ["rocket", "missile", "ballistic"]:
			var big := s.kind == "ballistic"; s.puff = 0.0 if big else 0.07
			if big and k < 0.62 and s.t > 0.0: var gone := s.p.distance_to(was); var q := clampi(ceili(gone / 0.55), 1, 6); for j in q: fx.puff(s.p - s.f * (1.7 + gone * j / q), -s.f * 0.4, 0.3, 1.0, 5.0, WarFx.PALE, 0.9, 0.05)
			elif not big: var gone := s.p.distance_to(was); var q := clampi(ceili(gone / 0.45), 1, 3); for j in q: fx.puff(s.p - s.f * (0.4 + gone * j / q), -s.f * 0.6, 0.08, 0.32, 1.5, WarFx.PALE, 0.5, 0.05)
		if k >= 1.0: shots[i] = shots[shots.size() - 1]; shots.pop_back(); _land(s); continue
		var mm: MultiMesh = _shot_mm[s.kind]
		if n[s.kind] < mm.instance_count: mm.set_instance_transform(n[s.kind], Transform3D(_facing(s.f), s.p)); n[s.kind] += 1
		i += 1
	for k: String in _shot_mm: var mm: MultiMesh = _shot_mm[k]; mm.visible_instance_count = n[k]
static func _facing(f: Vector3) -> Basis: return Basis.looking_at(f, Vector3.RIGHT if absf(f.y) > 0.98 else Vector3.UP)

func _land(s: Shot) -> void:
	if s.kt > 0.0: _nuke(s.b, s.kt, s.air, s.side); return
	blast(s.b, s.r, s.dmg, s.side, s.kind != "shell" or s.h > 1.0)
## an ordinary burst: r metres of fire, those of the other side near it worn down, what stands there broken
func blast(at: Vector3, r: float, dmg: float, side: int, heavy := true) -> void:
	var aboard := sea.hit(at, r, dmg, side); var dry := Korea.level(at.x, at.z) > 0
	if dry or aboard or at.y > 1.5: fx.burst(at + Vector3(0, r * 0.2, 0), r, heavy)
	else: fx.splash(Vector3(at.x, KoreaArt.WATER_Y, at.z), r)
	if dry: field.scorch(Vector2(at.x, at.z), r * 1.2, 0.35)
	for u: Unit in near(Vector2(at.x, at.z), r * 2.0 + 1.5):
		if u.side == side: continue
		strike(u, dmg * clampf(1.25 - u.p.distance_to(Vector2(at.x, at.z)) / (r * 2.0 + 1.5), 0.15, 1.0), at)
	win.hit(Vector2(at.x, at.z), r * 0.9)
	var met := town.hit(at + Vector3(0, minf(0.6, r * 0.4), 0), r * (0.62 if r < 1.6 else 0.8)); sound("w_boom" if dry or aboard else "w_splash", at, 0.5 + r * 0.25); if r > 1.8 or met: note(at, 0.8 + r * 0.5, "burst")
	shake(at, r * 0.16)
func _nuke(at: Vector3, kt: float, up: bool, side: int) -> void:
	while nukes.size() > 3: nukes[0].queue_free(); nukes.pop_front()
	bombs += 1; _late.push_back([time + minf(2.5, at.distance_to(Snd.listener) / 70.0), at]); var n := WarNuke.make(self, at, kt, up, side); nukes.push_back(n); note(at, 40.0, "nuke", n); jolt = maxf(jolt, 1.4)
	var t := _town_at(at); var by: String = t.name if t != null and t.p.distance_to(Vector2(at.x, at.z)) < 16.0 else "전장"; tell("%s에 %s 핵폭발" % [by, kt_word(kt)], true); story("%s에 핵폭탄이 떨어졌습니다" % by)
static func kt_word(kt: float) -> String: return "%d Mt" % int(kt / 1000.0) if kt >= 1000.0 else "%d kt" % int(kt)
func _town_at(at: Vector3) -> Town:
	var o: Town = null; for t in towns: if o == null or t.p.distance_to(Vector2(at.x, at.z)) < o.p.distance_to(Vector2(at.x, at.z)): o = t
	return o

## a unit worn down by dmg, from `from`; whole = one blow can end it. 1 if that was its end
func strike(u: Unit, dmg: float, from: Vector3, whole := false) -> int:
	if not u.alive or dmg <= 0.0: return 0
	if turned >= 0.0 and u.side == 0 and not whole: dmg *= 0.7   # (the counter-attack goes on through what stops it)
	u.hp -= dmg if whole else minf(dmg, float(u.K.hp) * 0.4); var n := clampi(ceili(u.hp / float(u.K.hp) * int(u.K.n)), 0, int(u.K.n))
	while u.left > n:
		var q := -1; for i in int(u.K.n): if u.dead[i] == 0: q = i; if R.randf() < 0.4: break
		if q < 0: break
		u.dead[q] = 1; u.left -= 1; _fell(u, q, from)
	if u.hp > 0.0 and u.left > 0: return 0
	u.alive = false; u.wait = R.randf_range(24.0, 44.0); u.foe = null; if u.who >= 100: u.again = 0
	lost[u.side] += 1; var men := Soldiers.of(u.side); if u.who < men.size() and lost[u.side] % 4 == 1: tell("%s의 %s 부대 전멸" % [str(men[u.who].name) + " " + str(men[u.who].rank), u.K.name])
	return 1
## one of a unit down: a man lies where he fell, a machine stands there black and burning
func _fell(u: Unit, q: int, _from: Vector3) -> void:
	var f := spot(u, q); var y := ground(f.x, f.y); var mm: MultiMesh = _mm[u.kind + str(u.side)]; var b := Basis(Vector3.UP, u.yaw + fx.rnd(-0.6, 0.6))
	if u.kind == "inf": mm.set_instance_transform(u.first + q, Transform3D(b * Basis(Vector3.RIGHT, PI * 0.5 * (1.0 if q % 2 else -1.0)), Vector3(f.x, y + 0.07, f.y))); mm.set_instance_color(u.first + q, Color(0.6, 0.55, 0.5)); return
	var x := Transform3D(b * Basis(Vector3.BACK, fx.rnd(-0.14, 0.14)), Vector3(f.x, y, f.y)); mm.set_instance_transform(u.first + q, x); mm.set_instance_color(u.first + q, Color(0.13, 0.12, 0.11))
	var tm: MultiMesh = _mm[u.kind + str(u.side) + "t"]; var A: Vector3 = AIM[u.kind][1]; tm.set_instance_transform(u.first + q, x * Transform3D(Basis.from_euler(Vector3(fx.rnd(-0.1, 0.25), fx.rnd(-1.5, 1.5), fx.rnd(-0.3, 0.3))), A + Vector3(fx.rnd(-0.2, 0.2), 0, 0))); tm.set_instance_color(u.first + q, Color(0.13, 0.12, 0.11))
	fx.burst(Vector3(f.x, y + 0.3, f.y), 1.1, false); fires.push_back([Vector3(f.x, y + 0.4, f.y), fx.rnd(14.0, 40.0)]); field.scorch(f, 1.2, 0.5); sound("w_boom", Vector3(f.x, y, f.y), 0.5)

# ---------------- what they look like ----------------
## where the nth of a unit stands
func spot(u: Unit, n: int) -> Vector2:
	var o := Vector2.ZERO
	match u.kind:
		"inf": o = Vector2((n % 3 - 1) * 0.75 + sin(u.id * 3.0 + n * 5.0) * 0.18, (n / 3) * 0.85 - 0.4 + cos(u.id * 2.0 + n * 7.0) * 0.2)
		"tank": o = [Vector2(0, -0.9), Vector2(-1.15, 0.8), Vector2(1.15, 0.8)][n]
		"spg", "mlrs": o = Vector2(n * 2.2 - 1.1, 0.0)
	var c := cos(u.yaw); var s := sin(u.yaw); return u.p + Vector2(o.x * c + o.y * s, -o.x * s + o.y * c)
func _draw_unit(u: Unit, dt: float) -> void:
	if not u.alive and not u.fresh: return
	var glad := over >= 0 and u.side == 0 and u.kind == "inf" and u.moving <= 0.0
	if u.moving <= 0.0 and u.foe == null and u.lift <= 0.0 and not u.fresh and u.chute <= 0.0 and not glad: return
	u.fresh = u.chute > 0.0; var key := u.kind + str(u.side); var mm: MultiMesh = _mm[key]; var up := 1.0 - exp(-dt * 9.0); var men := u.kind == "inf"
	for n in int(u.K.n):
		if u.dead[n] != 0: continue
		var f := spot(u, n); var gy := maxf(0.1 if not men else 0.02, ground(f.x, f.y)); u.ys[n] = lerpf(u.ys[n], gy, up); var y := u.ys[n]; var b: Basis
		if u.chute > 0.0: y = gy + u.chute + n * 0.5; b = Basis(Vector3.UP, u.yaw + n)
		elif men: var g := time * 9.0 + n * 1.7; y += absf(sin(g)) * 0.045 * u.moving + (absf(sin(time * 5.0 + u.id + n * 2.3)) * 0.09 if glad else 0.0); b = Basis(Vector3.UP, u.yaw if u.foe == null else u.aim) * Basis(Vector3.RIGHT, (-0.16 + 0.05 * sin(g)) * u.moving)
		else: var hw := Vector2(-sin(u.yaw), -cos(u.yaw)) * 0.6; var tip := clampf((ground(f.x + hw.x, f.y + hw.y) - ground(f.x - hw.x, f.y - hw.y)) / 1.2, -0.4, 0.4); b = Basis(Vector3.UP, u.yaw) * Basis(Vector3.RIGHT, tip)
		mm.set_instance_transform(u.first + n, Transform3D(b, Vector3(f.x, y, f.y)))
		if not men: var A: Vector3 = AIM[u.kind][1]; (_mm[key + "t"] as MultiMesh).set_instance_transform(u.first + n, Transform3D(b, Vector3(f.x, y, f.y)) * Transform3D(Basis(Vector3.UP, u.aim - u.yaw) * Basis(Vector3.RIGHT, u.lift if u.kind != "spg" else u.lift * 0.35), A))

# ---------------- what the director asks for ----------------
func order_barrage(side: int, p: Vector2) -> void:
	var at := town.houses.filter(func(h: WarTown.House) -> bool: return not h.down and h.at.distance_to(p) < 9.0)   # (every other one laid on a building, if there are any)
	for i in 14:
		var to := p + Vector2.from_angle(R.randf_range(0, TAU)) * 7.0 * sqrt(R.randf())
		if i % 2 == 0 and not at.is_empty(): to = at[R.randi() % at.size()].at
		var a := p + Vector2(fx.rnd(-14, 14), (1.0 if side == 0 else -1.0) * fx.rnd(34, 48)); var s := _lob("shell" if i % 3 else "rocket", Vector3(a.x, maxf(0.5, ground(a.x, a.y)) + 2.0, a.y), to, side, 26.0, 1.6); s.t = -i * 0.22
	note(Vector3(p.x, 1, p.y), 3.0, "burst")
func order_raid(side: int, p: Vector2) -> void: air.raid(side, p)
func order_missile(side: int, p: Vector2) -> Shot:
	var by: WarTown.House = null
	for h in town.houses: if not h.down and h.at.distance_to(p) < (4.0 if by == null else by.at.distance_to(p)): by = h
	if by != null: p = by.at   # (on the building it was pressed by)
	var from: Unit = null
	for u in units: if u.alive and u.side == side and u.kind == "tel" and (from == null or u.cd < from.cd): from = u
	if from != null: from.cd = float(from.K.cd); return order_missile_from(from, p)
	return _ballistic(side, _rear(side), p, 0.0, false)
func order_missile_from(u: Unit, p: Vector2, kt := 0.0, up := false) -> Shot: u.lift = 0.0; return _ballistic(u.side, u.p, p, kt, up)
func _rear(side: int) -> Vector2: return Korea.at(128.1, 35.6) if side == 0 else Korea.at(127.3, 40.6)
func _ballistic(side: int, a: Vector2, p: Vector2, kt: float, up: bool) -> Shot:
	var A := Vector3(a.x, ground(a.x, a.y) + 1.4, a.y); var B := Vector3(p.x, ground(p.x, p.y) + (WarNuke.r5(kt) * 0.6 if up else 0.0), p.y); var d := A.distance_to(B)
	var s := _shoot("ballistic", A, B, 4.0 + d / 34.0, 22.0 + d * 0.32, side, 90.0, 3.2); s.kt = kt; s.air = up; s.f = Vector3.UP; fx.burst(A - Vector3(0, 1.0, 0), 1.6); fx.dust(A - Vector3(0, 1.2, 0), 2.0, 10); sound("w_rocket", A, 1.6); note(A, 4.0 if kt <= 0.0 else 30.0, "missile", s); return s
## the bomb: the North's comes on a missile, the allies' out of a bomber
func order_nuke(side: int, p: Vector2, kt: float, up: bool) -> void:
	tell("%s이 핵무기를 쏘았습니다" % ("북한군" if side else "연합군"), true); Snd.play("w_siren", 0.8, null, true)
	if side == 1:
		for u in units: if u.alive and u.side == 1 and u.kind == "tel" and u.p.distance_to(p) > 40.0: order_missile_from(u, p, kt, up); return
		_ballistic(1, _rear(1) if _rear(1).distance_to(p) > 30.0 else Korea.at(129.4, 41.4), p, kt, up)
	else: air.bomber(0, p, kt, up)
## at once, there, whoever it is from
func order_nuke_now(p: Vector2, kt: float, up: bool) -> void: _nuke(Vector3(p.x, ground(p.x, p.y) + (WarNuke.r5(kt) * 0.6 if up else 0.0), p.y), kt, up, 0)
func order_advance(side: int, p: Vector2, n := 12) -> int:
	if over >= 0 and side == 1: return 0
	var l := units.filter(func(u: Unit) -> bool: return u.alive and u.side == side and u.kind in ["inf", "tank"]); l.sort_custom(func(a: Unit, b: Unit) -> bool: return a.p.distance_to(p) < b.p.distance_to(p)); l = l.slice(0, n)
	for u: Unit in l: u.to = p; u.idle = 0.0; u.back = false; u.path = PackedVector2Array(); u.think = R.randf() * 0.5
	return l.size()
## a town brought down where it stands
func order_raze(p: Vector2) -> int:
	var n := 0
	for h in town.houses: if not h.down and h.at.distance_to(p) < 7.0: town.fell(h); n += 1
	for m: Dictionary in K.marks: if m.up and Vector2(m.at.x, m.at.z).distance_to(p) < 5.0: town.topple(m, Vector2.from_angle(R.randf_range(0, TAU))); n += 1
	return n
## parachutists: a unit of the North's that comes down out of an AN-2
func drop(side: int, p: Vector2) -> Unit:
	var used := units.filter(func(u: Unit) -> bool: return u.kind == "inf" and u.side == side and u.has_meta("para")).size(); if used >= 8: return null
	var u := Unit.new(); u.id = units.size(); u.side = side; u.who = 999; u.kind = "inf"; u.K = KIND.inf; u.hp = u.K.hp; u.left = 6; u.p = p; u.chute = 9.0; u.first = int(_mm["n%d" % side]) + used * 6; u.set_meta("para", used); u.ys.resize(6); u.dead.resize(6); units.push_back(u); return u

## a unit put ashore out of the sea (WarSea), n of it, going for `to`: the place of one that came so before and is gone, or a new one
const SEA := {"inf": 12, "tank": 4}
func ashore(side: int, kind: String, p: Vector2, yaw: float, to: Vector2, n: int) -> Unit:
	var u: Unit = null; var used := 0
	for q in units: if q.side == side and q.kind == kind and q.has_meta("sea"): used += 1; if not q.alive and u == null: u = q
	if used < int(SEA[kind]):
		u = Unit.new(); u.id = units.size(); u.side = side; u.who = 999; u.kind = kind; u.K = KIND[kind]; u.set_meta("sea", used); u.first = (int(_mm["n%d" % side]) + 48 + used * 6) if kind == "inf" else (int(_mm["m%d" % side]) + used * 3); u.ys.resize(u.K.n); u.dead.resize(u.K.n); units.push_back(u)
	if u == null or n <= 0: return null
	u.alive = true; u.again = 0; u.left = mini(n, int(u.K.n)); u.hp = float(u.K.hp) * u.left / float(u.K.n); u.p = p; u.yaw = yaw; u.aim = yaw; u.path = PackedVector2Array(); u.goal = -1; u.foe = null; u.back = false; u.to = to; u.told = Vector2.INF; u.think = 0.3 + R.randf() * 0.4; u.idle = 0.0; u.fresh = true; u.lift = 0.0; var key := kind + str(side)
	for i in int(u.K.n):
		var f := spot(u, i); u.dead[i] = 0 if i < u.left else 1; u.ys[i] = maxf(0.0, ground(f.x, f.y))
		for k: String in ([key, key + "t"] if AIM.has(kind) else [key]): (_mm[k] as MultiMesh).set_instance_color(u.first + i, Color.WHITE); (_mm[k] as MultiMesh).set_instance_transform(u.first + i, GONE)
	return u

# ---------------- telling ----------------
func story(text: String) -> void: tale.push_back([time, text])
func note(at: Vector3, w: float, kind: String, ref = null) -> void:
	events.push_back({"at": at, "w": w, "t": time, "kind": kind, "ref": ref}); if events.size() > 60: events = events.slice(20)
func tell(text: String, big := false) -> void: if say.is_valid(): say.call(text, big)
func shake(at: Vector3, k: float) -> void: jolt = maxf(jolt, k * clampf(14.0 / maxf(Snd.listener.distance_to(at), 1.0), 0.0, 1.0))
## heard as over a map: a quarter as far off as it is
var _heard := {}
## what the desk has asked for, in the order it was asked, so that a film can be shot of the same war again:
## {t, what (WarUi.TOOLS), side, x, z, kt, air, once}. order: does one; its answer how many units or houses it moved (-1: none told)
var orders: Array = []
func order(o: Dictionary) -> int:
	var p := Vector2(o.x, o.z); var s := int(o.side); orders.push_back(o)
	match o.what:
		"shell": order_barrage(s, p)
		"raid": order_raid(s, p)
		"missile": order_missile(s, p)
		"nuke":
			if o.once: order_nuke_now(p, float(o.kt), bool(o.air))
			else: order_nuke(s, p, float(o.kt), bool(o.air))
		"go": return order_advance(s, p)
		"raze": return order_raze(p)
		"land": return sea.land(s, p)
		"end": conquer()
	return -1

## the bomb's thunder, behind its light by the way it has to come
var _late: Array = []
func _thunder() -> void:
	for q: Array in _late: if time >= q[0]: sound("w_nuke", q[1], 3.0); jolt = maxf(jolt, 0.8)
	_late = _late.filter(func(q: Array) -> bool: return time < q[0])
func sound(what: String, at: Vector3, gain: float) -> void:
	if time - float(_heard.get(what, -9.0)) < 0.07: return
	_heard[what] = time; Snd.play(what, gain, Snd.listener + (at - Snd.listener) * 0.25)
func house_down(h: WarTown.House) -> void: razed += 1; note(Vector3(h.at.x, h.y + 1.0, h.at.y), 1.6, "town_falls", h); sound("w_fall", Vector3(h.at.x, h.y, h.at.y), 1.0)
func mark_down(m: Dictionary) -> void: note(m.at, 6.0, "mark", m); sound("w_fall", m.at, 1.8); tell(Races.josa(str(m.name), "이가") + " 무너집니다")

func _chutes_draw() -> void:
	var n := 0
	for u in units:
		if u.chute <= 0.0 or not u.alive: continue
		for q in 6: if n < 48: var f := spot(u, q); _chutes.set_instance_transform(n, Transform3D(Basis.IDENTITY, Vector3(f.x, ground(f.x, f.y) + u.chute + q * 0.5, f.y))); n += 1
	_chutes.visible_instance_count = n
