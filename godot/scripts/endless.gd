class_name Endless
extends Horde
## Stage 2-N's dead (1.107.0, the owner's: "2-N좀비 무한웨이브 만들어. 2-1의 맵을 기반으로 …"): they come at 2-1's wall wave
## after wave, without end, more of them each time, tougher and faster. As Horde's they run for a heap and climb; and from the
## second wave on some make for a gate (Gates), beat on it till it bursts, and run on into the yard. From the fourth some are
## sprinters, from the sixth a few are big ones, who break a gate the quicker. Between two waves there is a rest: the guns
## that stay where they are (GunPosts) filled up, a part of your own rounds, an antidote, the wire and the gates mended, the
## dead of the field gone. It ends when a bite or poison gets you, or with INSIDE of them alive behind the wall at once.

const INSIDE := 30                # so many alive behind the wall at once, and it is over
const ALIVE := 200                # the most of them there are at once: the rest of a wave come as these fall
const CREW_ALIVE := 320           # ...in 협동, however many of us there are
const FIRST := 14.0; const PAUSE := 20.0   # (s: before the first wave; between two)
const LAST := 3; const LINGER := 6.0       # so few left for so long hold the next wave up no longer
const DOOR := 10; const PASS := 11         # (two states more than Horde's: at a gate, and on through it)
const BLOW := 9.0                 # what one of them does to a gate with a blow, about 1.4 times a second; the second row less
const ROWS := 5                   # they stand before a gate four across, so many deep
const REFILL := 0.5               # of every gun's full reserve, at each rest
const CURES := 3                  # the most antidotes you carry
const PAY := 0.25                 # of what one of 2-1's pays: there is no end to them
const PLAIN := 0; const FAST := 1; const BIG := 2
const TOUGH := [1.0, 0.55, 6.0]; const QUICK := [1.0, 1.32, 0.80]   # (each kind's health and pace beside a plain one's)
const BIG_BLOW := 7.0; const BIG_FALL := 260.0                        # how much harder a big one beats on a gate; a hit so hard knocks it over

## what the nth wave is: how many, their health and pace (times 2-1's), what part of them makes for the gates, how many
## sprinters and how many big ones
static func plan(k: int) -> Dictionary:
	var count := 30 + 10 * (k - 1); var fifth := k % 5 == 0
	if fifth: count = roundi(count * 1.25)
	return {"n": k, "count": mini(count, 280 if fifth else 240), "hp": minf(3.0, 1.0 + 0.04 * (k - 1)), "pace": minf(1.35, 0.94 + 0.02 * (k - 1)), "door": 0.0 if k < 2 else minf(0.42, 0.20 + 0.02 * (k - 2)),
		"fast": 0.0 if k < 4 else minf(0.28, 0.08 + 0.02 * (k - 4)), "big": 0 if k < 6 else mini(14, 1 + (k - 6) / 2 + (2 if fifth else 0)), "heaps": clampi(1 + k / 2, 2, 4), "doors": 1 if k < 4 else (2 if k < 7 else 3)}

var n := 0                        # the wave now (or, in a rest, the last one)
var resting := true; var rest_t := FIRST; var now := {}
var todo: Array = []              # those of the wave not yet made: [kind, its heap, its gate or -1, the gap in the low wall it comes through, where its clump stands]
var won := 0                      # how many waves you have held
var few_t := 0.0; var _was := 0.0; var _sink := -1.0; var _go_on := false
var seats: Array = [[], [], []]   # who stands where before each gate
var gates: Gates = null; var posts: GunPosts = null

func setup(w: Rampart, enemies: Enemies, p: Player, fx_: Fx, g) -> void:
	super(w, enemies, p, fx_, g); limit = many(INSIDE); gates = w.gates; posts = w.posts; gates.burst = _burst
	for i in 3: (seats[i] as Array).resize(ROWS * 4)

## the first wave stands out there from the start, seen in the opening
func populate(_put: Callable, _SR: World.Rng) -> void:
	_plan(1)
	while not todo.is_empty(): _make(todo.pop_back())

# ---------------- the waves ----------------
func _plan(k: int) -> void:
	now = plan(k); now.count = many(now.count); now.big = many(now.big); todo.clear(); var i := 0; var c := 0; var many: int = now.count; var heaps: Array = [[1, 2], [0, 2], [1, 3], [0, 3]][k % 4] if int(now.heaps) == 2 else ([0, 1, 2, 3] if int(now.heaps) == 4 else [[0, 1, 2], [1, 2, 3], [0, 2, 3], [0, 1, 3]][k % 4])
	var doors: Array = [1, 0, 2]; doors = doors.slice(0, int(now.doors)) if int(now.doors) != 1 else [[1, 0, 2][k % 3]]
	var at_door := roundi(many * float(now.door)); var fast := roundi(many * float(now.fast)); var big: int = now.big; var dd := 0
	while i < many:   # (in clumps, each bound for one place)
		var clump := mini(many - i, R.randi_range(9, 14)); var to_door := at_door > 0 and (dd * 1.0 < float(at_door) * (i + clump) / many); var door: int = doors[c % doors.size()] if to_door else -1; var zone: int = heaps[c % heaps.size()]; c += 1
		var tx: float = Rampart.DOORS[door] if door >= 0 else Rampart.ZONES[zone]; var gap: float = GATES[0]
		for q: float in GATES:
			if absf(q - tx) + R.randf() * 9.0 < absf(gap - tx) + 4.0: gap = q
		var where := Vector2(clampf(gap + R.randf_range(-6.0, 6.0), -66.0, 66.0), R.randf_range(-111.0, -101.0))
		for j in clump:
			var kind := PLAIN
			if door >= 0 and big > 0: kind = BIG; big -= 1
			elif fast > 0 and R.randf() < float(now.fast) * 1.3: kind = FAST; fast -= 1
			todo.push_back([kind, zone, door, gap, where]); dd += int(door >= 0)
		i += clump
	todo.reverse()   # (made from the back of the list: the first clumps first)

## one more of them, out behind the low wall: waiting there in a rest, on its way at once in a fight
func _make(q: Array) -> Mob:
	var kind: int = q[0]; var at := _beside(clampf((q[4] as Vector2).x + R.randfn(0.0, 3.2), -72.0, 72.0), (q[4] as Vector2).y + R.randfn(0.0, 2.6)); at.y = clampf(at.y, -115.0, -97.6)
	var e := en.spawn("zombie", at.x, at.y, {"hp": HP * float(now.hp) * TOUGH[kind], "yaw": R.randf_range(-0.5, 0.5), "scale": 1.24 if kind == BIG else (0.97 if kind == FAST else 1.0)})
	return _fit(e, q)
## ...what he is of the wave's: [kind, his heap, his gate, his gap] (협동: told with him, and made of it there too)
func _fit(e: Enemies.Foe, q: Array) -> Mob:
	var kind: int = q[0]
	if en.crew != null and e.nid > 0: R.seed = en.crew.seed_ + e.nid * 7919   # (dressed alike on every copy)
	var m := _take(e, n, q[1], q[3]); m.q = q; m.door = q[2]; m.kind = kind; m.sp *= float(now.pace) * QUICK[kind]; m.delay = R.randf() * (5.0 + float(now.count) * 0.085) * (0.45 if kind == FAST else 1.0); e.sid = made; made += 1
	if won < Store.runs_best(): e.k["old_wave"] = true   # (of a wave you have held before: it pays nothing, Game.on_kill)
	if kind == BIG: e.zb.dress(R.randi() % 2, R.randi() % ZombieArt.TROUSERS.size(), 0.62, ZombieArt.DAY_SKIN * 0.78); m.pace *= 1.15
	if not resting: _go(m); m.think = R.randf() * 2.5
	return m
var made := 0

func _waves() -> void:
	var dt := clock - _was; _was = clock
	if _sink >= 0.0: _sinking(dt)
	if game == null or game.ended: return
	if led:   # (협동: it begins and ends by the host's word, CrewHeap)
		if resting:
			rest_t = maxf(0.0, rest_t - dt); var sec := ceili(rest_t)
			if sec <= 3 and sec >= 1 and sec != ceili(rest_t + dt): Snd.play("wave_tick", 1.0)
		return
	if resting:
		rest_t -= dt
		if not todo.is_empty() and _sink < 0.0 and mobs.size() < most(): _make(todo.pop_back())
		var s := ceili(rest_t)
		if s <= 3 and s >= 1 and s != ceili(rest_t + dt): Snd.play("wave_tick", 1.0)
		if rest_t <= 0.0: _begin()
		return
	if not todo.is_empty() and mobs.size() + over.size() < most(): _make(todo.pop_back())
	var k := left(); few_t = few_t + dt if k <= LAST else 0.0
	if k == 0 or few_t > LINGER: _held()

## how it stands, for stage 2's music (Main._village_music): the night's while there is a rest, the horde's in a wave, and the
## worst of it with them hanging from the wall, ten in the yard, or any there through a gate burst open
func near_you() -> Dictionary:
	var r := super(); var k := inside(); r.worst = not resting and (int(r.hung) >= 4 or k >= many(INSIDE) / 3 or (k > 0 and gates.open_n() > 0)); return r

## how much of the wave is down, and of a rest is left (the HUD's track); how many of it are left: not yet come, out there, and in here
func done() -> float: return 0.0 if resting or now.is_empty() else clampf(1.0 - float(left()) / float(now.count), 0.0, 1.0)
func rest() -> float: return clampf(rest_t / (FIRST if n == 0 else PAUSE), 0.0, 1.0)
func left() -> int: return todo.size() + out() + inside()

func most() -> int: return ALIVE if en.crew == null else mini(many(ALIVE), CREW_ALIVE)
func _begin() -> void:
	_tell(["begin", n + 1]); n += 1; wave = n; resting = false; few_t = 0.0
	if now.is_empty() or int(now.n) != n: _plan(n)
	for m in mobs:
		if m.st == WAIT: _go(m)
	Snd.play("horde_roar", 1.6, Vector3(R.randf_range(-20.0, 20.0), 1.5, -40.0), true); Snd.play("wave_horn", 1.0, null, true)
	var sub := "좀비 %d마리" % int(now.count)
	if n == 2: sub += " · 관문으로도 몰려옵니다"
	elif n == 4: sub += " · 질주하는 좀비가 섞였습니다"
	elif n == 6: sub += " · 덩치 좀비가 관문을 부숩니다"
	elif n % 5 == 0: sub += " · 대규모 습격"
	if en.banner.is_valid(): en.banner.call("웨이브 %d" % n, sub, 3.0)

## a wave held: what a rest brings
func _held() -> void:
	_tell(["held", n]); won = n; resting = true; rest_t = PAUSE; _sink = 0.0; todo.clear(); warned = 0; limit = maxi(many(INSIDE), inside() + 1)
	wall.mend(); _go_on = true; posts.fill(); game.wave_held(n)
	if game.guns != null: game.guns.supply(REFILL)
	var cure: bool = game.antidotes < CURES
	if cure: game.antidotes += 1
	Snd.play("pickup_ammo", 1.0, null, true); Snd.play("wave_clear", 1.0, null, true); _plan(n + 1)
	if en.banner.is_valid(): en.banner.call("웨이브 %d 방어 성공" % n, "탄약 보급 · %s철조망과 관문 수리 · %d초 뒤 다음 웨이브" % ["해독약 +1 · " if cure else "", roundi(PAUSE)], 3.4)
## the rest cut short: the next wave now (you call it yourself)
func can_call() -> bool: return resting and rest_t > 3.0 and _sink < 0.0 and todo.is_empty() and game != null and not game.ended
func call_now() -> void:
	if not can_call(): return
	if led: en.crew.ask("wave"); return   # (협동: the host's to do)
	rest_t = 3.0; _tell(["soon", rest_t]); Snd.play("wave_tick", 1.0)

## the dead of the wave, the field's and the wall's, sink into the ground, and the heaps with them
func _sinking(dt: float) -> void:
	_sink += dt; var k := clampf(_sink / 5.0, 0.0, 1.0); dead.lower(k * k * 1.7); var f := exp(-dt * 0.9)
	for c in mound.size():
		if mound[c] > 0.0: mound[c] = 0.0 if k >= 1.0 else mound[c] * f; tops[c] = mound[c] + (stack[c] as Array).size() * LV
	blood *= exp(-dt * 0.5)
	if k >= 1.0: _sink = -1.0; dead.wipe(); blood = Vector4.ZERO

func _supply() -> void:
	if game.guns == null or game.kills < (given + 1) * SUPPLY_AT or resting: return
	given = game.kills / SUPPLY_AT; game.guns.supply(SUPPLY); Snd.play("pickup_ammo", 1.0, null, true)
	if en.banner.is_valid(): en.banner.call("탄약 보급", "좀비 %d마리 처치 · 모든 총의 예비탄 1/3" % (given * SUPPLY_AT), 2.0)

func _within(dt: float) -> void:
	over = over.filter(func(e: Enemies.Foe) -> bool: return e.alive); super(dt)
	if _go_on and not led and [0, 1, 2].all(func(i: int) -> bool: return not mobs.any(func(m: Mob) -> bool: return m.door == i and m.e.pos.z > -1.6)) and not over.any(func(e: Enemies.Foe) -> bool: return e.pos.z < 0.8 and e.pos.y < 1.0): _go_on = false; _tell(["mend"]); gates.mend()   # (the gates hung again once nobody stands in them)
	for i in 3:   # an open gate draws in those who run by it
		if not gates.list[i].open or resting or led: continue
		var k := 2
		for m in mobs:
			if k > 0 and m.st == RUN and m.door < 0 and m.e.alive and absf(m.e.pos.x - gates.list[i].x) < 15.0 and m.e.pos.z > -40.0 and R.randf() < 0.3: m.door = i; m.back = 0.0; k -= 1
func forgive() -> void: super(); limit = maxi(limit, many(INSIDE))

func _burst(i: int) -> void:
	_tell(["burst", i])
	Snd.play("wall_siren", 1.0, null, true); game.say_red("%s이 뚫렸습니다" % Gates.NAMES[i])
	if en.banner.is_valid(): en.banner.call("%s이 뚫렸습니다" % Gates.NAMES[i], "좀비가 마당으로 들어옵니다 · 진지의 기관총으로 막으세요", 2.8)

# ---------------- at the gates ----------------
func _one(m: Mob, dt: float) -> void:
	if m.st == DOOR: _beating(m, dt)
	elif m.st == PASS: _through(m, dt)
	super(m, dt)

func _run(m: Mob, dt: float) -> void:
	if m.door < 0 or m.e.pos.z < -95.0: super(m, dt); return
	if led: _drawn(m, dt)
	if m.think > 0.0: m.think -= dt; _place(m); return
	m.slow = maxf(0.0, m.slow - dt * 1.6); var g := gates.list[m.door]; var p := m.e.pos; var lane := clampf(m.ox * 0.7, -1.0, 1.0); var ax: float; var az: float
	if p.z > -0.62 and absf(p.x - g.x) < 1.5: _enter_door(m); return
	if g.open:
		_unseat(m); ax = g.x + lane - p.x; az = 0.3 - p.z
		if absf(ax) > 1.6 and p.z > -3.2: az = -3.4 - p.z
	else:
		if m.seat < 0 and p.z > -9.0 and absf(p.x - g.x) < 7.0: _sit(m)
		if m.seat >= 0: var at := _seat_at(m); ax = at.x - p.x; az = at.y - p.z
		else:   # (no room at it: they press up behind)
			ax = g.x + m.ox * 1.7 - p.x; az = -4.6 - absf(m.jx) * 16.0 - p.z
		if m.seat >= 0 and ax * ax + az * az < 0.16: m.st = DOOR; m.v = Vector3.ZERO; m.claw = R.randf_range(0.1, 0.6); return
		if m.seat < 0 and ax * ax + az * az < 1.2:
			ax = 0.0; az = 0.0; m.yaw = lerp_angle(m.yaw, clampf((g.x - p.x) * 0.2, -0.6, 0.6), 1.0 - exp(-dt * 4.0)); m.v *= exp(-dt * 6.0); m.e.walk += dt * 2.0; _act(m, ZombieArt.PUSH, 0.3); _place(m); return
	if az > 14.0: ax *= 0.6
	var to := _steer(m, ax, az, dt); _stride(m, to.x, minf(to.y, -0.46) if absf(to.x - g.x) > 1.3 else to.y, dt)

func _seat_at(m: Mob) -> Vector2: var c := m.seat % 4; var r := m.seat / 4; return Vector2(gates.list[m.door].x + (c - 1.5) * 0.72 + m.jx * 0.7 + (0.2 if r % 2 == 1 else 0.0), -(0.50 + r * 0.62) + m.jz * 0.6)
## the foremost place before its gate that nobody has
func _sit(m: Mob) -> void:
	var s: Array = seats[m.door]
	for i in s.size():
		if s[i] == null: s[i] = m; m.seat = i; return
func _unseat(m: Mob) -> void:
	if m.seat < 0: return
	var s: Array = seats[m.door]
	if s[m.seat] == m: s[m.seat] = null
	m.seat = -1

func _beating(m: Mob, dt: float) -> void:
	var g := gates.list[m.door]; var e := m.e
	if g.open: _unseat(m); m.st = RUN; m.think = R.randf() * 0.35; return
	if m.seat < 0: m.st = RUN; return
	var s: Array = seats[m.door]; var up := m.seat - 4
	if up >= 0 and s[up] == null: s[m.seat] = null; m.seat = up; s[up] = m   # (the one before it has fallen: up into its place)
	var at := _seat_at(m); var k := 1.0 - exp(-dt * 4.0); e.pos.x += (at.x - e.pos.x) * k; e.pos.z += (at.y - e.pos.z) * k; e.pos.y = lerpf(e.pos.y, bed(e.pos.x, e.pos.z), k); _act(m, ZombieArt.PUSH, 0.3); e.walk += dt * 2.2
	var j := sin(clock * m.fr * 1.6 + m.ph); m.pitch = lerpf(m.pitch, 0.12 + 0.05 * j, k); m.roll = lerpf(m.roll, 0.05 * sin(clock * m.fr + m.ph), k); m.yaw = lerp_angle(m.yaw, m.twist * 0.5, k); _place(m); m.claw -= dt
	if m.claw <= 0.0:
		m.claw = R.randf_range(0.5, 0.95); var r := m.seat / 4
		if r < 2: gates.hit(m.door, 0.0 if led else BLOW * (1.0 if r == 0 else 0.35) * (BIG_BLOW if m.kind == BIG else 1.0), e.pos); _said(g)
## a gate being beaten on is said twice: at the first blows, and once it is half through (the third time it is open, _burst). A
## bell rings by it both times: they cannot be seen at it from the step
func _said(g: Gates.Gate) -> void:
	var k := 2 if g.hp < Gates.HP * 0.5 else 1
	if g.open or g.told >= k or game.ended: return
	g.told = k; Snd.play("gate_bell", 1.4, Vector3(g.x, 3.4, 0.6), true); game.say_red(("%s이 절반 부서졌습니다" if k == 2 else "%s을 좀비가 두드립니다") % Gates.NAMES[g.i])

func _enter_door(m: Mob) -> void:
	if not gates.list[m.door].open: m.e.pos.z = -0.7; _place(m); return
	_unseat(m); m.st = PASS; m.v.x = 0.0; m.hx = gates.list[m.door].x + clampf(m.ox * 0.7 + m.jx, -1.02, 1.02)
## through the gate and on: past the step in the middle, clear of the wall at its ends; then its own mind again, on the ground
func _through(m: Mob, dt: float) -> void:
	var e := m.e; var sp := m.sp * 0.72; e.pos.x = move_toward(e.pos.x, m.hx, dt * 2.0); e.pos.z += sp * dt; e.pos.y = lerpf(e.pos.y, 0.0, 1.0 - exp(-dt * 8.0)); e.walk += dt * (1.6 + sp * 1.95); m.yaw = lerp_angle(m.yaw, 0.0, 1.0 - exp(-dt * 7.0)); m.pitch = lerpf(m.pitch, 0.05, 1.0 - exp(-dt * 6.0)); m.roll = 0.0
	_act(m, ZombieArt.RUN, 0.3); _place(m)
	if e.pos.z > (4.7 if m.door == 1 else 1.3): crossed += 1; _count(m); _own(m)
func _own(m: Mob) -> void:
	_unseat(m); super(m); m.e.speed *= float(now.get("pace", 1.0)) * [1.0, 1.5, 0.95][m.kind]

func _up(m: Mob) -> void:
	super(m); m.seat = -1
func _drop(m: Mob, dir) -> void: _unseat(m); super(m, dir)
## knocked over in a gate's way: where it is, not out onto the field
func tumble(m: Mob, v: Vector3) -> void:
	_unseat(m)
	if m.st == PASS or (m.st == DOOR and m.e.alive and not m.e.downed): m.v = Vector3.ZERO; m.st = LIE; m.t = 0.0; m.d = 0.7; m.pitch = 0.0; m.e.fall_dir = -1.0; m.yaw = m.e.yaw; _act(m, ZombieArt.LIE, 0.3); return
	super(m, v)
func _falling(m: Mob, dt: float) -> void:
	super(m, dt)
	if m.e.scale != 1.0: m.e.g.scale = Vector3.ONE * m.e.scale
func on_hit(e: Enemies.Foe, dmg: float, dir: Vector3) -> void:
	var m: Mob = e.mob
	if m.kind == BIG and m.st != WAIT:   # (a big one is only slowed, unless it is a blast or a rocket)
		m.slow = maxf(m.slow, clampf(dmg / BIG_FALL, 0.08, 0.7))
		if dmg >= BIG_FALL: tumble(m, Vector3(0, 1.2, 0) + dir * 2.5)
		return
	if m.st == DOOR or m.st == PASS:
		m.grip -= dmg / 160.0
		if m.grip <= 0.0: m.grip = 1.0; tumble(m, dir)
		return
	super(e, dmg, dir)
