class_name Horde
extends RefCounted
## Stage 2-1's two hundred (1.102.0, the owner's: "저런 5M정도의 방벽에 좀비들이 몰려오고 점점 위로 쌓아올라가는데 주인공은
## 벽 반대편에 있고 막아야하는 입장임. 좀비는 일단 200마리로 설정해놔", with a video of it). Out in the field each of them is the
## Horde's (Enemies.Foe.mob), not the shambler's own mind's: they come in four waves, run for one of four places along the
## wall, and there shove, climb on each other's backs, and heap up, higher and higher, until those on top can reach the
## wall's edge, hang from it, and haul themselves over the wire. Over the wall each is an ordinary zombie of stage 2's again.
## The heap is a floor of cells along the wall's foot, in each a stack of bodies: one climbs onto what stands no more than
## a body and a bit over it, and only where what is round it holds it up, so that a slope of them grows by itself. Shoot one
## under the others and those on it drop, lose their footing, roll down and take others along. The dead stay lying where they
## come to rest, and the heap stands on them: the next wave has less far to climb.
## No engine physics, nothing but arrays: with all two hundred out it takes about a millisecond a frame here.

const COUNT := 200
const HP := 84.0           # (stage 2's have 180: here they are many, and one round to the head is enough, the pistol's too, or two of the rifle's to the chest)
const ALARM := [5, 10]     # so many of them over the wall and alive at once: the siren, and a banner. No number of them ends 2-1: it is lost as stage 2 is, by a bite's infection or a dash's poison alone (the owner's, 1.107.0: "스테이지 2와 같은 규칙을 적용하라는거였어"; until then fifteen inside had lost it too)
const MORE := 10           # (2-N, where so many inside do end it, limit: so many more than are in by then, once a coin has you up again)
enum { WAIT, RUN, HOLD, STEP, GRAB, HAUL, LAND, FALL, LIE, GONE }
const HEAPED := [HOLD, STEP, GRAB, HAUL]   # (up against the wall)

# the cells: along the wall, and out from it
const CW := 0.62; const CD := 0.6; const NX := 124; const NR := 9
const X0 := -CW * NX * 0.5; const Z0 := 0.95
const LV := 0.78           # how much higher one stands for each body under it
const UP := 1.08           # how high a step up it climbs at once
const GRAB_Y := 2.86       # its feet so high at the wall, its hands reach the edge
const HANG_Y := 3.02       # where its feet are as it hangs there
const REACH_Y := 5.9       # ...and how high its hands get as it snaps at you over the rail: whoever leaps higher (on the demon's wings, 1.107.0) is out of its reach; on foot nobody is (a jump off the step: 5.6)
const IN_Z := Rampart.THICK + 0.38   # where it stands once over: clear of the wall by a body's half (one still in it by a hair, and the first sideways step throws it to the wall's far end: Phys.move_xz)
const DX := [0, -1, 1, -1, 1]; const DR := [1, 1, 1, 0, 0]
## the waves: when (s; or as soon as fewer than EARLY of those before it are left), how many, and to which places along the wall
const WAVES := [[0.0, 50, [1, 2]], [32.0, 50, [0, 2, 1, 3]], [68.0, 50, [3, 1, 0, 2]], [106.0, 50, [1, 2, 0, 3]]]
const EARLY := 9
const SUPPLY := 1.0 / 3.0; const SUPPLY_AT := 50   # for every so many of them killed: so much of every gun's full reserve (two hundred are many for what one carries)
const GATES := [-43.0, -18.5, 9.0, 34.5]   # the gaps in the low wall across the far side (Rampart._field)

class Mob:
	var e: Enemies.Foe; var st := 0; var c := -1; var lv := 0   # (its cell and how many are under it there)
	var zone := 0; var ox := 0.0; var gate := 0.0; var sp := 5.0; var wave := 0; var delay := 0.0
	var think := 0.0; var t := 0.0; var d := 1.0; var p0 := Vector3.ZERO; var p1 := Vector3.ZERO
	var v := Vector3.ZERO; var cc := Vector3.ZERO; var spin := Vector3.ZERO; var grip := 1.0; var slow := 0.0
	var ax := 0.0; var az := 0.0   # the others' push, as it runs
	var hx := 0.0; var hz := 0.0; var jx := 0.0; var jy := 0.0; var jz := 0.0   # its own place in its cell, a little off the middle
	var pace := 1.0; var pitch := 0.0; var roll := 0.0; var fr := 1.0; var ph := 0.0; var yaw := 0.0
	var back := 0.0   # (s: so long it goes out again from where it got nowhere: _again)
	var rock := -1; var edge := -1; var claw := 0.0; var hand := 0; var lunge := 0.0; var loose := false; var rest := 0.0; var touch := false; var chain := 0
	var parts0: Array = []; var twist := 0.0; var tell := false   # (tell: the bar over it counts down to its getting up: _bars)
	var door := -1; var seat := -1; var kind := 0   # (2-N, 1.107.0, Endless: the gate it makes for, its place before it, and whether it is a sprinter or a big one)
	var sig := 0; var mine := 0.0; var off := Vector2.ZERO; var to := Vector2.INF; var q: Array = []   # (협동, CrewHeap: what was last said of it; s for which a blow of yours stands against the host's word; how far it is from where he has it; where it lies there; 2-N: what it was made of)

var wall: Rampart; var en: Enemies; var player: Player; var fx: Fx; var game = null
var R := RandomNumberGenerator.new()
var mobs: Array[Mob] = []; var over: Array = []   # those out there; and those who have got over the wall
var stack: Array = []; var mound := PackedFloat32Array(); var tops := PackedFloat32Array()   # each cell's bodies from the bottom up; how high the dead lie there; and both together
var edge := PackedByteArray()      # where along the top one hangs
var zx := PackedFloat32Array(); var zn := PackedInt32Array(); var high := PackedFloat32Array()   # each heap's middle, how many are at it, how high it stands
var hang := PackedInt32Array()     # ...and how many hang from the wall there
var clock := 0.0; var wave := 0; var blood := Vector4.ZERO; var crossed := 0
var still := PackedFloat32Array(); var peak := PackedFloat32Array(); var drive := PackedFloat32Array()   # how long each heap has got no higher, the height it had got to, and how hard they press on for it (0 to 1: _heaps)
var lost := false   # (too few are left to reach the edge: they mill about before the wall, where you can see them)
var given := 0   # (how often ammunition has come: _supply)
var limit := 0; var warned := 0; var _came := 0; var _told := 0.0   # how many inside end it (0: none do, 2-1; 2-N's thirty, and a coin's more: forgive); what has been said of those who are
var dead: Corpses
var _odd := false; var _voice := 0.0; var _slam := 0.0; var _bed := 0.0; var _bed_to := 0.0; var _bed_c := Vector3(0, 2.5, -3); var _bed_p := _bed_c; var _rocks: Array = []; var _grid := {}; var _zt := 0.0

## (협동, 1.112.0, CrewHeap) a copy that is told how the heap stands by the host's: it moves the bodies and decides nothing. As many
## more of them as there are more of us; and what is told of it
var led := false
func many(k: int) -> int: return k if en.crew == null else roundi(k * en.crew.more)
func _tell(l: Array) -> void:
	if en.crew != null and not led and en.crew.own != null: en.crew.own.say(l)
## chance, the same on every copy for the same blow
func _luck(m: Mob) -> float: return R.randf() if en.crew == null else fposmod(sin(m.e.nid * 12.9898 + m.e.hp * 0.7823) * 43758.5453, 1.0)

func setup(w: Rampart, enemies: Enemies, p: Player, fx_: Fx, g) -> void:
	wall = w; en = enemies; player = p; fx = fx_; game = g; _rocks = w.rocks; R.seed = randi() if en.crew == null else en.crew.seed_ + 21; led = en.crew != null and not en.crew.host
	stack.resize(NX * NR)
	for i in NX * NR: stack[i] = []
	mound.resize(NX * NR); tops.resize(NX * NR); edge.resize(NX); zx.resize(4); zn.resize(4); high.resize(4); hang.resize(4); still.resize(4); peak.resize(4); drive.resize(4)
	for i in 4: zx[i] = Rampart.ZONES[i]
	dead = Corpses.new(); dead.setup(w.G); Snd.hum_ready()

static func col(x: float) -> int: return clampi(floori((x - X0) / CW), 0, NX - 1)
static func colx(c: int) -> float: return X0 + (c + 0.5) * CW
static func row(z: float) -> int: return floori((-z - Z0 + CD * 0.5) / CD)
## how far out a row stands: the foot of the wall slopes out, so higher up they are closer to it
static func rowz(r: int, y: float) -> float: return -(Z0 + r * CD) + clampf(y / 1.5, 0.0, 1.0) * (0.42 if r == 0 else 0.3)
## how high it is there: the dead, and those standing on them
func pile(x: float, z: float) -> float:
	var r := row(z)
	return 0.0 if r < 0 or r >= NR or absf(x) > 38.0 else tops[r * NX + col(x)]
func bed(x: float, z: float) -> float:
	var r := row(z)
	return 0.0 if r < 0 or r >= NR or absf(x) > 38.0 else mound[r * NX + col(x)]

# ---------------- who they are ----------------
func populate(put: Callable, _SR: World.Rng) -> void:
	for w in WAVES.size():
		var zs: Array = WAVES[w][2]; var n := many(WAVES[w][1]); var i := 0; var k := 0
		while i < n:   # (in clumps, each clump bound for one place)
			var many := mini(n - i, R.randi_range(9, 14)); var zone: int = zs[k % zs.size()]; var gate: float = GATES[clampi(zone + R.randi_range(-1, 1), 0, 3)]; k += 1
			var cx := gate + R.randf_range(-5.0, 5.0); var cz := R.randf_range(-109.0, -101.0)
			if w == 0: cx = Rampart.ZONES[zone] * 1.3 + R.randf_range(-13.0, 13.0); cz = R.randf_range(-88.0, -58.0)   # (the first are already on their way)
			for j in many:
				var at := _beside(clampf(cx + R.randfn(0.0, 3.2), -72.0, 72.0), cz + R.randfn(0.0, 3.0))
				at.y = clampf(at.y, -115.0, -97.6) if w > 0 else maxf(at.y, -95.0)   # (either side of the low wall, not in it)
				var e: Enemies.Foe = put.call("zombie", {"x": at.x, "z": at.y}, {"hp": HP, "yaw": R.randf_range(-0.5, 0.5)})
				if e != null: _take(e, w, zone, gate)
			i += many

## a place to stand, or the nearest one clear of what is out there (a car, a hut, a hedgehog)
func _beside(x: float, z: float) -> Vector2:
	var p := Vector2(x, z)
	for i in 3:
		for q: Array in _rocks:
			var c := Vector2(q[0], q[1]); var r := float(q[2]) + 0.9; var d := p.distance_to(c)
			if d < r: p = c + (Vector2.DOWN if d < 0.01 else (p - c) / d) * r
	return p

## one of them made the Horde's
func _take(e: Enemies.Foe, w: int, zone: int, gate: float) -> Mob:
	var m := Mob.new(); m.e = e; e.mob = m; m.wave = w; m.zone = zone; m.gate = gate; m.ox = R.randfn(0.0, 1.55); m.sp = R.randf_range(4.4, 6.4); m.delay = R.randf_range(0.0, 3.4)
	m.jx = R.randf_range(-0.12, 0.12); m.jy = R.randf_range(-0.08, 0.03); m.jz = R.randf_range(-0.09, 0.09); m.pace = R.randf_range(0.8, 1.25); m.fr = R.randf_range(2.0, 4.0); m.ph = R.randf() * TAU; m.yaw = e.yaw
	m.parts0 = e.parts; e.parts = e.parts.map(func(q: Dictionary) -> Dictionary: return q.duplicate())   # (its own four balls, moved with its bones: ZombieArt.Rig.balls)
	e.zb.sty = R.randf(); e.zb.lie_v = R.randi() % ZombieArt.LIES.size(); e.zb.tilt = absf(e.zb.tilt)
	e.zb.dress(R.randi() % ZombieArt.SHIRTS.size(), R.randi() % ZombieArt.TROUSERS.size(), R.randf_range(0.8, 1.1)); m.twist = R.randfn(0.0, 0.45)
	mobs.push_back(m)
	return m

## how many are still out there, and how many alive have got in
func out() -> int:
	var n := 0
	for m in mobs:
		if m.e.alive: n += 1
	return n
func inside() -> int:
	var n := 0
	for e: Enemies.Foe in over:
		if e.alive: n += 1
	return n
func soak() -> Vector4: return blood

## what the music is told of it, five times a second, as the village tells of its own (main._village_music): the front of those
## running in as the nearest (at half its distance: the field is wide), those at the wall as so many close to you, and the
## worst: four of them hanging from its edge at once, or seven inside
func near_you() -> Dictionary:
	var at := 0; var hung := 0; var d := INF; var k := inside()
	for m in mobs:
		if not m.e.alive or m.st == WAIT: continue
		if m.st == RUN: d = minf(d, -m.e.pos.z * 0.5)
		elif m.st == GRAB or m.st == HAUL: hung += 1
		else: at += 1
	return {"close": at / 6 + hung * 2 + k * 2, "dist": minf(d, 4.0 if at + k > 0 else INF), "worst": hung >= 4 or k >= 7, "hung": hung}

# ---------------- each frame ----------------
func tick(dt: float) -> void:
	clock += dt; _odd = not _odd
	_waves()
	_zt -= dt
	if _zt <= 0.0:
		_zt = 0.4; _heaps()
		var k := 0.0; var c := Vector3.ZERO
		for m in mobs:
			if m.e.alive and m.st != WAIT: var near := 1.0 / (1.0 + m.e.dist * 0.09); k += near; c += m.e.pos * near
		_bed_to = clampf(k * 0.075, 0.0, 1.1); _bars()
		if k > 0.0: _bed_c = c / k
		if game != null and not game.ended: _within(0.4); _supply()
	if _odd: _apart()
	var i := 0
	while i < mobs.size():
		var m := mobs[i]
		if m.st != GONE and m.e.alive: _one(m, dt)
		if m.st == GONE: mobs[i] = mobs[mobs.size() - 1]; mobs.pop_back()
		else: i += 1
	_voices(dt)

func _one(m: Mob, dt: float) -> void:
	match m.st:
		WAIT: pass
		RUN: _run(m, dt)
		HOLD: _hold(m, dt)
		STEP: _stepping(m, dt)
		GRAB: _hanging(m, dt)
		HAUL: _hauling(m, dt)
		LAND: _landing(m, dt)
		FALL: _falling(m, dt)
		LIE: _lying(m, dt)
	var e := m.e
	if m.st == GONE: return
	if e.hp < e.max_hp and not e.downed:
		e.bar.visible = e.g.visible; e.bar.position = Vector3(e.pos.x, e.pos.y + (2.2 if m.st != HOLD or m.pitch > 0.2 else 1.7), e.pos.z); e.bar.set_frac(e.hp / e.max_hp)

func _waves() -> void:
	if led or wave >= WAVES.size(): return
	if clock < float(WAVES[wave][0]):
		if wave == 0: return
		var n := 0
		for m in mobs:
			if m.e.alive and m.wave < wave: n += 1
		if n > many(EARLY): return
	_tell(["wave", wave]); let_go(wave); wave += 1

## a wave comes: each a moment after another, so that they string out
func let_go(w: int) -> void:
	for m in mobs:
		if m.wave == w and m.st == WAIT: _go(m)
	if w > 0:
		Snd.play("horde_roar", 1.6, Vector3(GATES[int(WAVES[w][2][0])] * 0.5, 1.5, -40.0), true)
		if en.banner.is_valid(): en.banner.call("좀비 떼가 더 몰려옵니다", "%d / %d" % [w + 1, WAVES.size()], 2.6)

## before the fight, in the opening: they stand and sway where they wait, seen from the camera (Cutscene._tour)
func sway(dt: float, cam: Transform3D) -> void:
	for m in mobs: m.e.g.visible = true; m.e.zb.sync(dt, cam)

func _go(m: Mob) -> void: m.st = RUN; m.think = m.delay; m.e.alert = true; m.e.awake = true; m.e.state = "move"
## one of those who wait behind the low wall, shot at: it and those about it come at once, the rest of its wave in their time
func _rouse(m: Mob) -> void:
	for o in mobs:
		if o.st == WAIT and absf(o.e.pos.x - m.e.pos.x) < 9.0 and absf(o.e.pos.z - m.e.pos.z) < 9.0: _go(o)

## of those shot down and about to get up again, the bars that count it down: over the nearest TELL only (a blast fells twenty,
## and twenty bars hide the heap)
const TELL := 5
func _bars() -> void:
	var d: Array[Mob] = []
	for m in mobs:
		m.tell = false
		if m.e.alive and m.e.downed: d.push_back(m)
	if d.size() > TELL: d.sort_custom(func(a: Mob, b: Mob) -> bool: return a.e.dist < b.e.dist)
	for i in mini(TELL, d.size()): d[i].tell = true

## how it stands inside: each one over the wall told of, and the alarm at ALARM's; where so many end it (2-N), at ten and at five
## short of that, and at that the wall has fallen
func _within(dt: float) -> void:
	var k := inside(); _told -= dt
	if _came > 0 and _told <= 0.0:
		_told = 2.4; game.say_red("좀비%s 넘어왔습니다" % (" %d마리가" % _came if _came > 1 else "가")); _came = 0   # (how many are in by now: at the top of the screen)
	var at: Array = [limit - 10, limit - 5] if limit > 0 else ALARM
	if k <= at[0] - 3: warned = 0
	elif warned < 2 and k >= at[warned]:
		warned += 1; Snd.play("wall_siren", 1.0, null, true)
		if en.banner.is_valid(): en.banner.call("벽 안에 좀비 %d마리" % k, "%d마리가 되면 방벽이 무너집니다 · 들어온 좀비부터 잡으세요" % limit if limit > 0 else "들어온 좀비부터 잡으세요 · 물리면 5초 안에 해독약", 2.6)
	if limit > 0 and k >= limit and not led: _fallen()
func _fallen() -> void:
	if en.crew != null and en.crew.own != null: (en.crew.own as CrewHeap).breach()   # (협동: for all of us at once)
	else: game.over("breach")
## for every SUPPLY_AT of them you have killed: ammunition for all your guns
func _supply() -> void:
	if game.guns == null or game.kills < (given + 1) * SUPPLY_AT or game.kills >= many(COUNT): return
	given += 1; game.guns.supply(SUPPLY); Snd.play("pickup_ammo", 1.0, null, true)
	if en.banner.is_valid(): en.banner.call("탄약 보급", "좀비 %d마리 처치 · 모든 총의 예비탄 1/3" % (given * SUPPLY_AT), 2.4)
## (2-N) a coin has you up again after the wall fell (Game.revive): it holds till MORE than are in now are
func forgive() -> void: limit = maxi(limit, inside() + MORE); warned = 0

## every now and then: where each heap's middle is, how many are at it, how high it stands. A heap that grows no higher does not
## stay as it is: the longer it has not, the harder they press on (drive), standing steeper on each other's shoulders, until one
## reaches the edge; once one has, they ease off a little and build up again. Too few of them to reach it, or the last forty
## odd of all, go to another heap: so there is always one on its way up
const FEW := 4
const PATIENCE := 5.0; const PRESS := 16.0; const EASE := 4.0   # (s: so long no higher before they press on; so long again till they do all they can; and what one at the edge takes off it)
func _heaps() -> void:
	for i in 4:
		zx[i] = Rampart.ZONES[i] + 1.7 * sin(clock * 0.045 * (1.0 + i * 0.23) + i * 2.1); zn[i] = 0; hang[i] = 0; high[i] = 0.0
		var a := col(zx[i] - 4.6); var b := col(zx[i] + 4.6)
		for x in range(a, b + 1): high[i] = maxf(high[i], maxf(tops[x], tops[NX + x]))
	var n := 0; var free := 0
	for m in mobs:
		if not m.e.alive: continue
		if m.st == WAIT: free += 1; continue
		n += 1; zn[m.zone] += 1
		if m.st == GRAB or m.st == HAUL: hang[m.zone] += 1; high[m.zone] = 5.0
	if led: return
	var best := 0; var s := -1.0
	for i in 4:
		if high[i] > peak[i] + 0.3: peak[i] = high[i]; still[i] = 0.0
		elif zn[i] == 0 or high[i] < 0.3: peak[i] = high[i]; still[i] = 0.0
		else: still[i] = minf(still[i] + 0.4, PATIENCE + PRESS)
		peak[i] = maxf(high[i], peak[i] - 0.02)   # (shot down, it has that to win back first)
		drive[i] = maxf(clampf((still[i] - PATIENCE) / PRESS, 0.0, 1.0), 0.75 if free == 0 and n <= 12 else 0.0)
		var k := zn[i] + high[i] * 5.0
		if k > s: s = k; best = i
	var last := free == 0 and n <= 46; lost = free == 0 and n <= FEW
	for m in mobs:
		if m.zone == best or not m.e.alive: continue
		var go: bool = (n <= 24 or zn[m.zone] <= 14) if last else (zn[m.zone] <= 9 and still[m.zone] >= PATIENCE and zn[best] >= 14)
		if not go: continue
		if m.st == RUN: m.zone = best
		elif m.st == HOLD and m.lv == 0 and (stack[m.c] as Array).size() == 1: m.zone = best; _leave(m); m.st = RUN; m.think = R.randf() * 1.5

## those running keep off each other: each one's push, from the squares round it
func _apart() -> void:
	_grid.clear()
	for m in mobs:
		if m.st != RUN or not m.e.alive: continue
		m.ax = 0.0; m.az = 0.0; var k := floori(m.e.pos.x * 0.9) * 4096 + floori(m.e.pos.z * 0.9)
		if _grid.has(k): (_grid[k] as Array).push_back(m)
		else: _grid[k] = [m]
	for k: int in _grid:
		var a: Array = _grid[k]
		for j: int in [0, 1, 4095, 4096, 4097]:
			var b = _grid.get(k + j)
			if b == null: continue
			for i in a.size():
				var m: Mob = a[i]; var p := m.e.pos
				for q in range(i + 1 if j == 0 else 0, (b as Array).size()):
					var o: Mob = b[q]; var dx := o.e.pos.x - p.x; var dz := o.e.pos.z - p.z; var d2 := dx * dx + dz * dz
					if d2 > 0.72 or d2 < 1e-5: continue
					var d := sqrt(d2); var f := (0.85 - d) / d * 1.5
					m.ax -= dx * f; m.az -= dz * f; o.ax += dx * f; o.az += dz * f

# ---------------- running in ----------------
func _run(m: Mob, dt: float) -> void:
	var e := m.e
	if led: _drawn(m, dt)
	var p := e.pos
	if m.think > 0.0: m.think -= dt; _place(m); return
	m.slow = maxf(0.0, m.slow - dt * 1.6)
	var ax: float; var az: float; var tx := zx[m.zone] + m.ox * (1.0 - 0.7 * drive[m.zone])   # (pressing on, they gather at its middle)
	if p.z < -95.0:   # out through the gap in the low wall
		ax = m.gate + clampf(m.ox, -2.6, 2.6) - p.x; az = maxf(0.4, -94.5 - p.z)   # (no wider than the gap)
		if absf(ax) > 2.6: az = minf(az, 0.5)
	else:
		ax = tx - p.x; az = -Z0 - p.z
		if absf(ax) > 3.4 and p.z > -8.0: az = -8.4 - p.z   # (along the wall to another heap: out round the bodies)
		elif az > 14.0: ax *= 0.55   # (they come on a broad front, and close in)
		if m.back > 0.0: m.back -= dt; az = -2.0; ax = clampf(ax, -2.0, 2.0)
		elif lost: _mill(m, dt); ax = m.hx - p.x; az = m.hz - p.z
	var to := _steer(m, ax, az, dt); var gx := to.x; var gz := to.y; p = e.pos
	# among the heap's cells: on until the next is taken, or the wall
	var r := row(p.z)
	if r < NR and r >= 0 and m.back <= 0.0 and not lost and absf(tx - p.x) < 4.2:
		var r2 := row(gz); var c := col(p.x)
		if led:   # (협동: up to them, and there till he is told where he stands)
			if r == 0 and gz > -Z0: gz = -Z0
			elif r2 < r and r2 >= 0 and _taken(r2 * NX + c, p.y): gz = p.z
		else:
			if r == 0 and gz > -Z0: gz = -Z0; _join(m, c, 0); return
			if r2 < r and r2 >= 0 and _taken(r2 * NX + c, p.y): _join(m, c, r); return
	elif gz > -Z0: gz = -Z0
	if gz > -96.6 and gz < -95.7 and absf(gx - m.gate) > 3.6 and absf(gx) < 74.0 and p.z < -96.0: gz = p.z   # (the low wall)
	_stride(m, gx, gz, dt)

## (협동: a copy that is told) over to where the host has it, a little each frame
func _drawn(m: Mob, dt: float) -> void:
	if m.off == Vector2.ZERO: return
	var k := 1.0 - exp(-dt * 6.0); m.e.pos.x += m.off.x * k; m.e.pos.z += m.off.y * k; m.off *= 1.0 - k
	if m.off.length_squared() < 0.0004: m.off = Vector2.ZERO

## where it would be after this frame, heading that way: round what stands there, off the others
func _steer(m: Mob, ax: float, az: float, dt: float) -> Vector2:
	var p := m.e.pos; var l := sqrt(ax * ax + az * az)
	if l > 0.001: ax /= l; az /= l
	# round what stands in the way: the nearest thing before it, passed on the side it is already on
	if int(clock * 5.0 + m.ph * 8.0) != int((clock - dt) * 5.0 + m.ph * 8.0) or m.rock == -1: m.rock = _nearest(p, ax, az)
	if m.rock >= 0:
		var q: Array = _rocks[m.rock]; var rx := p.x - float(q[0]); var rz := p.z - float(q[1]); var d := maxf(0.05, sqrt(rx * rx + rz * rz)); var rr := float(q[2]) + 0.42
		if d < rr + 2.6:
			var k := clampf((rr + 2.6 - d) / 2.2, 0.0, 0.95); var ux := -rz / d; var uz := rx / d
			if ux * ax + uz * az < 0.0: ux = -ux; uz = -uz
			ax = lerpf(ax, ux + rx / d * 0.25, k); az = lerpf(az, uz + rz / d * 0.25, k)
			if d < rr: p.x += rx / d * (rr - d) * 0.5; p.z += rz / d * (rr - d) * 0.5
	var sp := m.sp * (1.0 - 0.75 * m.slow); m.v.x = lerpf(m.v.x, ax * sp, 1.0 - exp(-dt * 5.0)); m.v.z = lerpf(m.v.z, az * sp, 1.0 - exp(-dt * 5.0))
	m.e.pos = p; return Vector2(p.x + (m.v.x + m.ax) * dt, p.z + (m.v.z + m.az) * dt)
## ...and there it is, at a run
func _stride(m: Mob, gx: float, gz: float, dt: float) -> void:
	var e := m.e; var p := e.pos
	p.x = gx; p.z = gz; var gy := bed(p.x, p.z); p.y += clampf(gy - p.y, -5.0 * dt, 3.0 * dt); e.pos = p
	var sv := sqrt(m.v.x * m.v.x + m.v.z * m.v.z); e.walk += dt * (1.6 + sv * 1.95)
	if sv > 0.4: m.yaw = lerp_angle(m.yaw, atan2(m.v.x, m.v.z), 1.0 - exp(-dt * 7.0))
	m.pitch = lerpf(m.pitch, 0.05, 1.0 - exp(-dt * 6.0)); m.roll = lerpf(m.roll, 0.0, 1.0 - exp(-dt * 6.0))
	_act(m, ZombieArt.RUN, 0.3); _place(m)

## the last few, who cannot get up there any more: to and fro before the wall, from one place to another
func _mill(m: Mob, dt: float) -> void:
	m.t -= dt
	if m.t > 0.0 and absf(m.hx - m.e.pos.x) + absf(m.hz - m.e.pos.z) > 0.8: return
	m.t = R.randf_range(2.0, 4.5); m.hx = clampf(m.e.pos.x + R.randf_range(-7.0, 7.0), -34.0, 34.0); m.hz = R.randf_range(-11.0, -4.0)

func _nearest(p: Vector3, ax: float, az: float) -> int:
	var best := -2; var bd := 7.0
	for i in _rocks.size():
		var q: Array = _rocks[i]; var dx := float(q[0]) - p.x; var dz := float(q[1]) - p.z; var rr: float = q[2]
		if dx * ax + dz * az < -rr: continue
		var d := sqrt(dx * dx + dz * dz) - rr
		if d < bd and absf(dx * az - dz * ax) < rr + 1.2: bd = d; best = i
	return best

func _taken(c: int, y: float) -> bool: return not (stack[c] as Array).is_empty() or mound[c] - y > 0.55

func _act(m: Mob, a: int, t := 0.25) -> void:
	if m.e.zb.act != a: m.e.zb.turn(a, t)
func _place(m: Mob) -> void:
	var e := m.e; e.yaw = m.yaw; e.g.position = e.pos; e.g.rotation = Vector3(m.pitch, m.yaw, m.roll)

# ---------------- the heap ----------------
## up against the others (or the wall), from the ground: it stands there if nobody does, or climbs on
func _join(m: Mob, x: int, r: int) -> void:
	var c := r * NX + x
	if m.e.dist < 45.0 and m.v.x * m.v.x + m.v.z * m.v.z > 9.0 and _slam <= 0.0: _slam = R.randf_range(0.12, 0.3); Snd.play("horde_slam", 0.8, m.e.pos, true)   # (at a run into the wall, or those before it)
	if (stack[c] as Array).is_empty(): _enter(m, c); _stand(m); return
	if tops[c] - m.e.pos.y <= UP + drive[m.zone] * 0.6 and _fits(c, tops[c], drive[m.zone]): _step(m, c); return
	m.ox += CW * (1.0 if R.randf() < 0.5 else -1.0) * R.randi_range(1, 2); m.think = R.randf_range(0.1, 0.35); _act(m, ZombieArt.PUSH, 0.3); m.v = Vector3.ZERO
	m.e.pos.z = minf(m.e.pos.z, -(Z0 + (r + 0.8) * CD))
	_place(m)

func _enter(m: Mob, c: int) -> void:
	var s: Array = stack[c]; m.c = c; m.lv = s.size(); s.push_back(m); tops[c] = mound[c] + s.size() * LV
	var r := c / NX; m.hx = colx(c - r * NX) + m.jx; m.hz = rowz(r, mound[c] + m.lv * LV) + m.jz
func _leave(m: Mob) -> void:
	if m.c < 0: return
	var s: Array = stack[m.c]; var i := s.find(m)
	if i >= 0:
		s.remove_at(i)
		for k in range(i, s.size()): (s[k] as Mob).lv = k; (s[k] as Mob).loose = true
	tops[m.c] = mound[m.c] + s.size() * LV; m.c = -1
func _stand(m: Mob) -> void: m.st = HOLD; m.t = 0.0; m.think = R.randf_range(0.1, 0.45); m.v = Vector3.ZERO; m.grip = minf(1.0, m.grip + 0.3)

## whether one more may stand on that cell, its feet at y: what is out before it and to either side holds the heap up (d: how
## hard they press on; steeper then)
func _fits(c: int, y: float, d: float) -> bool:
	var r := c / NX; var x := c - r * NX
	if x < 1 or x >= NX - 1: return false
	if y > 1.2 and Rampart.NESTS.any(func(n: float) -> bool: return absf(colx(x) - n) < 2.5): return false   # (not under the nests' floors)
	if edge[x] != 0 and r == 0 and y > HANG_Y - LV: return false   # (one hangs over it)
	var b := d * 1.4
	if y > (tops[c + NX] if r + 1 < NR else 0.0) + (LV * 2.15 if r == 0 else LV * 1.05) + b: return false
	var p := tops[c - 1]; var q := tops[c + 1]
	return y <= maxf(p, q) + LV * 1.2 + b and y <= minf(p, q) + LV * 2.15 + b

func _hold(m: Mob, dt: float) -> void:
	var e := m.e; var c := m.c; var s: Array = stack[c]; var top := m.lv == s.size() - 1; var r := c / NX
	var y := mound[c] + m.lv * LV; var p := e.pos; var k := 1.0 - exp(-dt * 7.0)
	if m.loose:   # (what it stood on has gone from under it)
		m.loose = false
		if not led and m.lv > 0 and top and R.randf() < 0.42: tumble(m, Vector3(R.randf_range(-1.0, 1.0), 0.6, -R.randf_range(0.8, 2.2))); return
	var gy := y + (m.jy if m.lv > 0 else 0.0)
	if p.y > gy + 0.02: m.v.y -= 12.0 * dt; p.y = maxf(gy, p.y + m.v.y * dt)
	else: m.v.y = 0.0; p.y = minf(gy, p.y + 1.4 * dt)
	p.x += (m.hx - p.x) * k; p.z += (m.hz - p.z) * k; e.pos = p
	var a := ZombieArt.CRUSH if not top else (ZombieArt.PUSH if y < 0.5 else (ZombieArt.REACH if r == 0 else ZombieArt.CLIMB)); _act(m, a, 0.4)
	if top and y >= 0.5: e.walk += dt * 2.6 * m.fr * 0.4
	var j := sin(clock * m.fr + m.ph); var want := 0.08 * m.twist if a == ZombieArt.CRUSH else (0.1 if a == ZombieArt.PUSH else (0.04 if a == ZombieArt.REACH else 0.34))
	m.pitch = lerpf(m.pitch, want + 0.05 * j, k); m.roll = lerpf(m.roll, 0.07 * sin(clock * m.fr * 0.7 + m.ph * 2.0) + (m.twist * 0.35 if m.lv > 0 else 0.0), k); m.yaw = lerp_angle(m.yaw, clampf((zx[m.zone] - p.x) * 0.12, -0.5, 0.5) + m.twist * (1.0 if top else 2.2), k * 0.5)
	e.yaw = m.yaw; e.g.position = Vector3(p.x + 0.03 * j, p.y + 0.02 * absf(j), p.z); e.g.rotation = Vector3(m.pitch, m.yaw, m.roll)
	m.think -= dt
	if m.think > 0.0 or not top or led: return
	m.think = R.randf_range(0.18, 0.55)
	if lost: _again(m, c, r); m.t = 0.0
	else: _choose(m, c, r, y)

## the top one of a stack looks for a higher place, nearer the wall, nearer the heap's middle; at the wall, high enough, for its edge
func _choose(m: Mob, c: int, r: int, y: float) -> void:
	var x := c - r * NX
	var d := drive[m.zone]
	if r == 0 and y >= GRAB_Y - d * 0.6 and edge[x] == 0: _grab(m, x); return
	var mid := zx[m.zone]; var here := absf(colx(x) - mid); var best := -1; var bs := 0.22; var up := UP + d * 0.75
	for k in 5:
		var x2: int = x + DX[k]; var r2: int = r - DR[k]
		if r2 < 0: continue
		var c2 := r2 * NX + x2
		if x2 < 1 or x2 >= NX - 1: continue
		var h := tops[c2]
		if h - y > up or h < y - 0.35: continue
		var s := (h - y) + (0.5 if DR[k] == 1 else 0.0) + (here - absf(colx(x2) - mid)) * 0.3 + R.randf() * 0.25
		if s > bs and _fits(c2, h, d): bs = s; best = c2
	if best >= 0: _step(m, best); return
	# nowhere up: if it stands too steep over what is before it, it slides back down
	if m.lv > 0 and r + 1 < NR and y > tops[c + NX] + LV * 2.6 + d * 1.4 and y > 1.0: tumble(m, Vector3(R.randf_range(-0.6, 0.6), 0.2, -1.4)); return
	# nor for a while now: it gives up here, and has another go nearer the middle
	if d > 0.0 and R.randf() < d * 0.14 and _again(m, c, r): return
	if y < 0.5 and r > 1 and R.randf() < 0.05: m.zone = clampi(m.zone + (1 if colx(x) > mid else -1), 0, 3) if absf(colx(x) - mid) > 3.2 else m.zone

## down from where it gets nowhere (a heap comes to rest as so many towers of three, each a step apart: none can climb the other)
## and at it again where most of them are; not while it is shut in from behind
func _again(m: Mob, c: int, r: int) -> bool:
	if m.lv == 0 and r + 1 < NR and not (stack[c + NX] as Array).is_empty(): return false
	m.ox = R.randfn(0.0, 0.9)
	if m.lv > 0: tumble(m, Vector3(R.randf_range(-0.8, 0.8), 0.3, -R.randf_range(1.0, 2.0))); return true
	_leave(m); m.st = RUN; m.think = 0.0; m.back = R.randf_range(0.5, 0.9); return true

func _step(m: Mob, c: int) -> void:
	var e := m.e; m.p0 = e.pos; _leave(m); _enter(m, c); m.p1 = Vector3(m.hx, mound[c] + m.lv * LV + m.jy, m.hz)
	m.d = (0.36 + 0.52 * maxf(0.0, m.p1.y - m.p0.y)) * m.pace; m.t = 0.0; m.st = STEP
	if m.p1.y > 0.5: _act(m, ZombieArt.CLIMB, 0.2)

func _stepping(m: Mob, dt: float) -> void:
	var e := m.e; m.t += dt; var k := minf(1.0, m.t / m.d); m.p1.y = mound[m.c] + m.lv * LV + (m.jy if m.lv > 0 else 0.0); m.loose = false
	var up := m.p1.y - m.p0.y; var ky := clampf(k * 1.3, 0.0, 1.0) if up > 0.2 else k; var kx := clampf(k * 1.25 - 0.25, 0.0, 1.0) if up > 0.2 else k
	ky = ky * ky * (3.0 - 2.0 * ky); kx = kx * kx * (3.0 - 2.0 * kx)
	e.pos = Vector3(lerpf(m.p0.x, m.p1.x, kx), lerpf(m.p0.y, m.p1.y, ky), lerpf(m.p0.z, m.p1.z, kx)); e.walk += dt * (8.5 if up > 0.2 else 5.0)
	var s := 1.0 - exp(-dt * 9.0); m.pitch = lerpf(m.pitch, 0.42 if up > 0.2 else 0.1, s); m.roll = lerpf(m.roll, clampf((m.p1.x - m.p0.x) * -0.2, -0.2, 0.2), s)
	m.yaw = lerp_angle(m.yaw, clampf(atan2(m.p1.x - m.p0.x, 0.5), -0.8, 0.8), s); _place(m)
	if k >= 1.0: _stand(m)
	elif (stack[m.c] as Array).back() != m and k > 0.6: _stand(m)

# ---------------- over the wall ----------------
func _grab(m: Mob, x: int) -> void:
	still[m.zone] = maxf(0.0, still[m.zone] - EASE)
	var e := m.e; _leave(m); m.edge = x; edge[x] = 1; m.st = GRAB; m.t = 0.0; m.grip = 1.0; m.claw = R.randf_range(0.2, 0.5); m.lunge = 0.0; e.attack_cd = R.randf_range(0.2, 0.6)
	m.hx = colx(x) + m.jx * 0.6; m.d = 0.9 + 1.5 * wall.wire_left(m.hx) + R.randf_range(0.0, 0.7); _act(m, ZombieArt.HANG, 0.3); _holds(m, 0.0)
	Snd.play("wire", 1.0, Vector3(m.hx, 5.2, 0.0), true)

## where its hands are: on the wall's edge (one of them off it, clawing at the wire: s), then down before it as it goes over (k)
func _holds(m: Mob, k: float) -> void:
	var z: ZombieArt.Rig = m.e.zb; var s := sin(PI * clampf(1.0 - m.claw / 0.4, 0.0, 1.0)) if m.claw < 0.4 and k <= 0.0 else 0.0; var o := Vector3(0, 0.34 * s, 0.24 * s)
	z.hold_l = Vector3(m.hx - 0.24, 5.05, -0.02).lerp(Vector3(m.hx - 0.3, 4.62, 2.35), k) + (o if m.hand == 0 else Vector3.ZERO); z.hold_r = Vector3(m.hx + 0.24, 5.05, -0.02).lerp(Vector3(m.hx + 0.3, 4.62, 2.35), k) + (o if m.hand == 1 else Vector3.ZERO)

func _hanging(m: Mob, dt: float) -> void:
	var e := m.e; m.t += dt; var k := clampf(m.t / m.d, 0.0, 1.0); var s := 1.0 - exp(-dt * 8.0); m.grip = minf(1.0, m.grip + dt * 0.12)
	var y := HANG_Y + 0.44 * k * k * (3.0 - 2.0 * k) + 0.03 * sin(clock * 7.0 + m.ph)
	e.pos.x = lerpf(e.pos.x, m.hx, s); e.pos.y = lerpf(e.pos.y, y, s); e.pos.z = lerpf(e.pos.z, -0.47, s); m.pitch = lerpf(m.pitch, 0.03, s); m.roll = lerpf(m.roll, 0.06 * sin(clock * 3.0 + m.ph), s); m.yaw = lerp_angle(m.yaw, 0.0, s)
	_place(m)
	m.claw -= dt
	if m.claw <= 0.0:
		m.claw = R.randf_range(0.5, 0.95); m.hand = 1 - m.hand; wall.tread(m.hx, 0.07)
		if e.dist < 24.0: Snd.play("wire", 0.7, Vector3(m.hx, 5.2, 0.0), true)
	_holds(m, 0.0)
	# you, within its reach: a snap of its jaws
	e.attack_cd -= dt; var near := absf(player.pos.x - m.hx) < 0.95 and player.pos.z < 1.25 and player.pos.y > 4.0 and player.pos.y < REACH_Y and not en.unseen()   # (바람걸음: it does not know you are there, 1.107.0; a snap begun finds you still)
	if m.lunge > 0.0:
		m.lunge -= dt; e.zb.moan = 0.7; e.pos.y = minf(e.pos.y + dt * 0.9, HANG_Y + 0.7)
		if m.lunge <= 0.0 and absf(player.pos.x - m.hx) < 1.15 and player.pos.z < 1.45 and player.pos.y > 4.0 and player.pos.y < REACH_Y and en.on_bite.is_valid(): en.on_bite.call(e)
	elif near and e.attack_cd <= 0.0: m.lunge = 0.38; e.attack_cd = 1.7; m.d += 0.3
	if m.t >= m.d and not led: _go_over(m)
func _go_over(m: Mob) -> void: m.st = HAUL; m.t = 0.0; m.p0 = m.e.pos; _act(m, ZombieArt.HAUL, 0.2)

## its hips' way over the edge: up it, onto its belly across the wire, and down head first onto the step
const OVER := [[0.0, 0.93, -0.47, 0.03], [0.3, 4.98, -0.38, 0.35], [0.55, 5.4, -0.03, 1.12], [0.78, 5.24, 0.76, 1.72], [1.0, 4.7, 1.68, 1.5]]
func _hauling(m: Mob, dt: float) -> void:
	var e := m.e; var was := m.t; m.t += dt / (1.35 * m.pace); var k := minf(1.0, m.t); var i := 0
	while i < OVER.size() - 2 and k > float(OVER[i + 1][0]): i += 1
	var A: Array = OVER[i]; var B: Array = OVER[i + 1]; var f := (k - float(A[0])) / (float(B[0]) - float(A[0])); f = lerpf(f, f * f * (3.0 - 2.0 * f), 0.5)
	var hy := lerpf(float(A[1]) + (m.p0.y if i == 0 else 0.0), B[1], f); var hz := lerpf(A[2], B[2], f); m.pitch = lerpf(A[3], B[3], f); m.roll = 0.1 * sin(k * 7.0 + m.ph); m.yaw = 0.25 * sin(m.ph) * k
	var b := Basis.from_euler(Vector3(m.pitch, m.yaw, m.roll)); e.pos = Vector3(m.hx, hy, hz) - b * Vector3(0, 0.93, 0); e.zb.act_k = k; _holds(m, clampf((k - 0.45) / 0.45, 0.0, 1.0)); _place(m)
	if was < 0.5 and m.t >= 0.5: wall.tread(m.hx, 0.34); wall.tread(m.hx + 1.2 * signf(m.jx), 0.12); Snd.play("wire", 1.0, Vector3(m.hx, 5.2, 0.1), true)
	if was < 0.62 and m.t >= 0.62: edge[m.edge] = 0; m.edge = -1
	if k >= 1.0: m.st = LAND; m.t = 0.0; crossed += 1; _act(m, ZombieArt.LIE, 0.25); Snd.play("thud", 1.0, e.pos, true); _count(m)

func _count(m: Mob) -> void: over.push_back(m.e); _came += 1

## flat on the step where it fell; then up, one of stage 2's
func _landing(m: Mob, dt: float) -> void:
	var e := m.e; m.t += dt; var t := m.t; var k := clampf((t - 0.4 * m.pace) / 0.7, 0.0, 1.0); k = k * k * (3.0 - 2.0 * k)
	e.pos.y = lerpf(e.pos.y, Rampart.DECK, 1.0 - exp(-dt * 10.0)); m.pitch = lerpf(1.48, 0.0, k); m.roll = lerpf(m.roll, 0.0, 1.0 - exp(-dt * 8.0))
	if t > 0.4 * m.pace: _act(m, ZombieArt.IDLE, 0.6)
	_place(m)
	if k >= 1.0: _free(m)

## its own mind again, inside
func _free(m: Mob) -> void: m.e.pos.y = maxf(m.e.pos.y, Rampart.DECK); m.e.pos.z = maxf(m.e.pos.z, IN_Z); _own(m)
func _own(m: Mob) -> void:
	var e := m.e; _leave(m)
	if m.edge >= 0: edge[m.edge] = 0; m.edge = -1
	if not over.has(e): _count(m)
	if en.crew != null and en.crew.own != null: (en.crew.own as CrewHeap).inside(e)
	m.st = GONE; e.mob = null; e.parts = m.parts0; e.vy = 0.0; e.vel = Vector3.ZERO; e.alert = true; e.awake = true; e.state = "move"; e.speed = R.randf_range(2.1, 3.0); e.los_t = 0.0
	e.zb.from = e.zb.rot.duplicate(); e.zb.from_hip = e.zb.hip; e.zb.mix = 1.0; e.zb.mix_t = 0.35; e.zb.lod = -1
	e.g.rotation = Vector3(0, e.yaw, 0)

# ---------------- down ----------------
## it loses its footing: off the heap (or the wall), rolling down over the others to the ground
func tumble(m: Mob, v: Vector3) -> void:
	if m.st == FALL or m.st == GONE: return
	_leave(m)
	if m.edge >= 0: edge[m.edge] = 0; m.edge = -1
	var b: Basis = m.e.g.basis; m.cc = m.e.g.position + b * Vector3(0, 0.93, 0); m.v = v; m.st = FALL; m.t = 0.0; m.rest = 0.0; m.touch = false; m.loose = false
	m.spin = Vector3(-R.randf_range(1.5, 4.5) * (1.0 if v.z < 0.3 else -1.0), R.randf_range(-1.5, 1.5), R.randf_range(-2.5, 2.5)); _act(m, ZombieArt.FLAIL if m.e.alive and not m.e.downed else ZombieArt.LIE, 0.25)

func _falling(m: Mob, dt: float) -> void:
	var e := m.e; m.t += dt; m.v.y -= 9.8 * dt; var c := m.cc + m.v * dt; var lim := -0.3 - 0.95 * absf(e.g.basis.y.z) if c.y > 1.0 else -(Z0 + 0.1)   # (off the wall by as far as its head and feet reach that way)
	if c.z > lim and c.z < 0.6: c.z = maxf(lim, minf(c.z - 3.0 * dt, -0.4)); m.v.z = minf(-absf(m.v.z) * 0.3, -0.5)
	var h := pile(c.x, c.z); var on := h - bed(c.x, c.z) > 0.1; var b: Basis = e.g.basis
	if c.y < h + 0.22:
		if m.v.y < -2.6:   # it lands: on one of them, and maybe takes it along
			if e.dist < 30.0: Snd.play("thud", 0.7, c, true)
			if on and m.chain < 3 and not led and R.randf() < 0.3:
				var s: Array = stack[row(c.z) * NX + col(c.x)]
				if not s.is_empty():
					var o: Mob = s.back()
					if o.lv > 0 and o != m and o.st == HOLD: o.chain = m.chain + 1; tumble(o, Vector3(m.v.x * 0.4 + R.randf_range(-0.7, 0.7), 0.4, -R.randf_range(1.0, 2.2)))
		c.y = h + 0.22; m.v.y = maxf(0.0, -m.v.y * 0.1); m.touch = true
		m.v.z -= clampf(h - pile(c.x, c.z - CD), -0.4, 1.3) * 8.0 * dt + (2.6 * dt if on else 0.0); m.v.x += clampf(pile(c.x - CW, c.z) - pile(c.x + CW, c.z), -1.3, 1.3) * 3.0 * dt
		var fr := exp(-dt * (1.1 if on else 4.5)); m.v.x *= fr; m.v.z *= fr
		if not on and m.v.x * m.v.x + m.v.z * m.v.z < 0.5: m.rest += dt
	if m.touch:   # flat along whatever way it lies, on its face or its back
		var u := b.y; var down := b.z.y < 0.0; var yw := atan2(u.x, u.z) if down else atan2(-u.x, -u.z); m.yaw = yw; e.fall_dir = 1.0 if down else -1.0
		b = b.orthonormalized().slerp(Basis.from_euler(Vector3(e.fall_dir * 1.45, yw, 0)), 1.0 - exp(-dt * (6.0 if m.rest <= 0.0 else 12.0)))
		if m.rest <= 0.0: b = Basis(b.y.normalized(), m.spin.y * 2.0 * dt * minf(1.0, m.v.length() * 0.5)) * b   # (over and over as it goes)
	else: b = Basis(m.spin.normalized(), m.spin.length() * dt) * b
	m.cc = c; e.yaw = m.yaw; e.g.basis = b.orthonormalized(); e.g.position = c - e.g.basis * Vector3(0, 0.93, 0); e.pos = Vector3(e.g.position.x, maxf(0.0, c.y - 0.22), e.g.position.z)
	if e.downed: e.down_t += dt
	if m.rest > 0.14 or m.t > 6.0:
		m.st = LIE; m.t = 0.0; m.d = R.randf_range(0.35, 1.1); m.pitch = e.fall_dir * 1.45; m.roll = 0.0; e.pos.y = bed(c.x, c.z); m.chain = 0; m.p0 = e.g.position; _act(m, ZombieArt.LIE, 0.3)

## on the ground: shot down, it gets up after three seconds as stage 2's do; only knocked down, sooner
func _lying(m: Mob, dt: float) -> void:
	var e := m.e; m.t += dt
	if m.to.is_finite():   # (협동: where the host's copy has it lie)
		var k2 := 1.0 - exp(-dt * 4.0); e.pos.x += (m.to.x - e.pos.x) * k2; e.pos.z += (m.to.y - e.pos.z) * k2
	if e.downed:
		_act(m, ZombieArt.LIE, 0.3)
		if e.down_t > Enemies.REVIVE: _act(m, ZombieArt.IDLE, 0.7)
		var y := e.g.position.y; en._update_downed(e, dt); e.g.position = Vector3(e.pos.x, move_toward(y, e.pos.y, dt), e.pos.z)
		if not m.tell: e.bar.visible = false
		if not e.downed: _up(m)
		return
	var k := clampf((m.t - m.d) / 0.6, 0.0, 1.0); k = k * k * (3.0 - 2.0 * k)
	if m.t > m.d: _act(m, ZombieArt.IDLE, 0.6)
	m.pitch = e.fall_dir * 1.45 * (1.0 - k); e.yaw = m.yaw; e.g.position = Vector3(e.pos.x, move_toward(e.g.position.y, e.pos.y, dt), e.pos.z); e.g.rotation = Vector3(m.pitch, m.yaw, 0.0)
	if k >= 1.0: _up(m)
func _up(m: Mob) -> void:
	m.st = RUN; m.think = 0.0; m.v = Vector3.ZERO; m.pitch = 0.0; m.rock = -1; m.grip = 1.0; m.e.mob = m; m.yaw = m.e.yaw; m.to = Vector2.INF
	if m.e.pos.z > -(Z0 + NR * CD): m.ox = clampf(m.e.pos.x - zx[m.zone], -3.0, 3.0) if absf(m.e.pos.x - zx[m.zone]) < 5.0 else m.ox

# ---------------- what you do to them (Enemies) ----------------
## a hit it lives through
func on_hit(e: Enemies.Foe, dmg: float, dir: Vector3) -> void:
	var m: Mob = e.mob
	match m.st:
		WAIT: _rouse(m)
		RUN:
			m.slow = maxf(m.slow, clampf(dmg / 60.0, 0.3, 1.0)); m.v += dir * minf(3.0, dmg * 0.03)
			if dmg >= 70.0 or _luck(m) < dmg / 400.0: tumble(m, Vector3(m.v.x * 0.6, 1.2, m.v.z * 0.6) + dir * minf(4.0, dmg * 0.03))
		HOLD, STEP:
			m.grip -= dmg / 120.0
			if m.grip <= 0.0 and m.lv > 0 and (stack[m.c] as Array).back() == m: tumble(m, Vector3(dir.x * 1.5, 0.8, -1.6))
		GRAB, HAUL:
			m.grip -= dmg / 70.0
			if m.grip <= 0.0 and not (m.st == HAUL and m.t > 0.55): tumble(m, Vector3(dir.x * 1.2 + R.randf_range(-0.6, 0.6), 0.5, -R.randf_range(1.6, 2.8)))

## shot down (it will get up again), or dead: off the heap with it
func on_down(e: Enemies.Foe, dir) -> void:
	_drop(e.mob, dir); e.down_parts = e.parts if e.mob != null else en.lying(e)   # (where a shot finds it lying: where its bones are)
func on_kill(e: Enemies.Foe, dir) -> void:
	var m: Mob = e.mob
	if m.st == LIE:   # (as it lay, and for as long again before the heap has it)
		m.t = 0.0; m.pitch = e.g.rotation.x
		if absf(m.pitch) > 0.05: e.fall_dir = signf(m.pitch)
	if e.beheaded and m.st != FALL and m.st != LIE and not (m.st == HAUL and m.t > 0.4): return   # (its body stands a moment, then drops: gone())
	_drop(m, dir)
func _drop(m: Mob, dir) -> void:
	var e := m.e; var d: Vector3 = dir if dir != null else Vector3(0, 0, -1)
	if m.st == LIE or m.st == FALL: _act(m, ZombieArt.LIE, 0.25); return
	if m.st == LAND or (m.st == HAUL and m.t > 0.55):   # already over: it drops on the step, and is stage 2's from here
		_free(m); e.pos.y = Rampart.DECK; e.fall_dir = 1.0; e.down_t = 0.45; e.dead_t = maxf(e.dead_t, 0.45); return
	if e.pos.y < 0.4 and m.edge < 0 and m.st != RUN:   # among the feet of the others: it goes down where it is
		_leave(m); m.st = LIE; m.t = 0.0; m.yaw = e.yaw; m.pitch = 0.0; e.pos.y = bed(e.pos.x, e.pos.z); e.fall_dir = -1.0; _act(m, ZombieArt.LIE, 0.4); return
	tumble(m, Vector3(d.x * 1.6, 1.0 if m.st != RUN else 0.8, d.z * 1.6 - (1.3 if m.st != RUN else 0.0)) + (Vector3(m.v.x, 0.0, m.v.z) * 0.55 if m.st == RUN else Vector3.ZERO)); _act(m, ZombieArt.LIE, 0.35)

## you have used a coin (Enemies.coin_push): those at the edge by you are thrown back off it
func shove(e: Enemies.Foe, at: Vector3) -> void:
	var m: Mob = e.mob
	if m.st == LAND or (m.st == HAUL and m.t > 0.55): return
	if m.st != WAIT: tumble(m, Vector3(clampf(e.pos.x - at.x, -2.0, 2.0), 2.0, -3.0))

## a blast: whoever is near it is thrown off
func blast(c: Vector3, radius: float) -> void:
	for m in mobs.duplicate():
		if m.st == GONE or m.st == FALL or m.st == WAIT or m.st == LAND: continue
		var o: Vector3 = m.e.pos + Vector3(0, 0.9, 0) - c; var d := o.length()
		if d > radius + 0.8: continue
		var k := 1.0 - d / (radius + 0.8); var n := o / maxf(d, 0.05); tumble(m, Vector3(n.x * (2.0 + 4.5 * k), 1.5 + 3.8 * k, n.z * (2.0 + 4.5 * k) - 0.8))

## each frame for one that is dead (Enemies.update_dying): false until it lies as it will lie, and is one of the dead on the heap
func gone(e: Enemies.Foe, dt: float) -> bool:
	var m: Mob = e.mob
	if e.dead_t < 0.0:   # (headless, still on its feet)
		if m.c >= 0: e.pos.y = lerpf(e.pos.y, mound[m.c] + m.lv * LV, 1.0 - exp(-dt * 6.0)); e.g.position = e.pos
		return false
	if m.st != FALL and m.st != LIE:
		_drop(m, Vector3(0, 0, -1) if m.st != RUN else Vector3(m.v.x, 0, m.v.z).normalized() * 0.3)
		if e.mob == null: return false
	if m.st == FALL: _falling(m, dt); m.t = minf(m.t, 5.9) if m.st == FALL else 0.0
	elif m.st == LIE:
		m.t += dt
		if absf(m.pitch) < 1.449: m.pitch = move_toward(m.pitch, e.fall_dir * 1.45, dt * 4.6 * (0.35 + absf(m.pitch))); e.g.rotation = Vector3(m.pitch, m.yaw, 0.0)   # (it tips the faster the further over it is)
		e.g.position.y = move_toward(e.g.position.y, e.pos.y, dt * 1.5)
		if m.t > (1.9 if e.beheaded else 0.8): bury(m); return true
	return false

## it lies there for good: drawn with the other dead from now on, and the heap that much higher under whoever comes next
func bury(m: Mob) -> void:
	var e := m.e; dead.add(e); m.st = GONE; var p := e.pos; var u := e.g.basis.y
	for i in 3:   # (its feet, its middle, its head)
		var q := e.g.position + u * (0.15 + 0.7 * i); var r := row(q.z)
		if r < 0 or r >= NR or absf(q.x) > 38.0: continue
		var c := r * NX + col(q.x); mound[c] = minf(mound[c] + 0.115, maxf(0.3, 1.75 - 0.33 * r)); tops[c] = mound[c] + (stack[c] as Array).size() * LV
	for i in 4:
		if absf(p.x - zx[i]) < 7.0 and p.z > -9.0: blood[i] = minf(1.0, blood[i] + 0.04)

# ---------------- their voices ----------------
func _voices(dt: float) -> void:
	_voice -= dt; _slam -= dt
	# what they sound like all together: as loud as there are many of them at it, and near, from the middle of them. It goes round
	# as the drones' hum does (Snd.hum, 1.100.0: no tick where it begins again, no gap on the web), on the first of those voices,
	# and stops by itself when it is no longer asked for: a pause, the fight's end (1.414: a voice in the middle is 0.707 of Snd.loop's)
	_bed = move_toward(_bed, _bed_to, dt * 0.35); _bed_p = _bed_p.lerp(_bed_c, 1.0 - exp(-dt / 0.5))
	if _bed > 0.0: Snd.hum(0, "horde_bed", _bed * 1.414, _bed_p)
	if _voice > 0.0: return
	_voice = R.randf_range(0.28, 0.8)
	for k in 6:
		if mobs.is_empty(): return
		var m := mobs[R.randi() % mobs.size()]
		if m.e.alive and not m.e.downed and m.st != WAIT and m.e.dist < 26.0: Snd.play("moan", 0.9, m.e.pos, true); m.e.zb.say(1.4); return


## The dead of the wall: each baked as it lies, all of one kind in one MultiMesh (no body of its own any more), in its own
## clothes' and skin's colours, in its blood
class Corpses:
	var G: Node3D; var sets: Array = []   # for each way to lie, with its head and without, and last their blood: [MultiMeshInstance3D, transforms, colours]
	var count := 0; var fresh := {}

	func setup(g: Node3D) -> void:
		G = g; var n := ZombieArt.LIES.size() * 2
		for v in n + 1:
			var mi := MultiMeshInstance3D.new(); mi.name = "Dead%d" % v; G.add_child(mi); mi.visible = false; mi.custom_aabb = AABB(Vector3(-120, -1, -120), Vector3(240, 9, 160)); sets.push_back([mi, [], []])
			mi.multimesh = _many(v, 0)   # (their meshes made now, 2 ms each, and seen by Rehearsal: not as the first one falls)
			if v < n: mi.material_override = ZombieArt.dead_mat(v >= n / 2); MoonShadow.caster(mi)
			else:
				var m := ShaderMaterial.new(); m.shader = ZombieArt.pool_shader(); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("seed", Vector3(0.3, 0.7, 0.0)); m.set_shader_parameter("size", 1.0); m.set_shader_parameter("soak", 1.0)
				mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	func add(e: Enemies.Foe) -> void:
		var z: ZombieArt.Rig = e.zb; var n := ZombieArt.LIES.size(); var i := z.lie_v + (n if z.popped > 0.0 else 0); count += 1
		_put(i, e.g.global_transform, Color(z.shirt, z.tone, fposmod(z.phase, 1.0) * 10.0, z.pants))
		if z.pool != null and z.pool.visible and z.pool_a > 0.5: _put(n * 2, z.pool.global_transform * Transform3D(Basis(Vector3.UP, z.phase), Vector3.ZERO), Color.WHITE)
	## (2-N, Endless: between two waves) all of them so far down into the ground; and then gone, the next ones to lie there afresh
	func lower(y: float) -> void:
		for s: Array in sets: (s[0] as Node3D).position.y = -y
	func wipe() -> void:
		for s: Array in sets: (s[1] as Array).clear(); (s[2] as Array).clear(); (s[0] as MultiMeshInstance3D).visible = false; (s[0] as Node3D).position.y = 0.0
		fresh.clear()
	func _put(i: int, t: Transform3D, c: Color) -> void:
		(sets[i][1] as Array).push_back(t); (sets[i][2] as Array).push_back(c)
		if fresh.is_empty(): _draw.call_deferred()
		fresh[i] = true

	func _many(i: int, count: int) -> MultiMesh:   # (so many of the i-th set)
		var n := ZombieArt.LIES.size(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true
		mm.mesh = ZombieArt.dead_mesh(i % n, i >= n) if i < n * 2 else ZombieArt.pool_mesh(); mm.instance_count = count; return mm

	func _draw() -> void:   # (a new MultiMesh each time: one changed in place does not always reach the screen on the web)
		for i: int in fresh:
			var s: Array = sets[i]; var mi: MultiMeshInstance3D = s[0]
			if not is_instance_valid(mi): continue
			var mm := _many(i, (s[1] as Array).size())
			for k in mm.instance_count: mm.set_instance_transform(k, s[1][k]); mm.set_instance_color(k, Color.WHITE); mm.set_instance_custom_data(k, s[2][k])   # (white: without colours of their own the web drew them black)
			mi.multimesh = mm; mi.visible = true
		fresh.clear()
