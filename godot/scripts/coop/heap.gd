class_name CrewHeap
extends CrewPart
## 2-1's wall and 2-N's in 협동 ((다음 버전)). The heap lives on the host's copy, as it does alone (Horde, Endless), out of as many
## more of them as there are more of us. The others are told what each of them is at, in nine bytes: on its way, and where; in
## which cell of the heap it stands; from which place on the edge it hangs; that it has lost its footing; where it lies. Between
## two such words the same code moves the bodies there, and decides nothing (Horde.led). What you do to them is done at once on your own
## copy and told as everywhere (Crew.hit); the host's word comes after it, and puts right what came out otherwise.
## Over the wall each is an ordinary zombie, kept as those of any stage are. Whether one that hangs at the edge gets its teeth in you is
## your own copy's to say, as every bite is. The dead lie where they came to rest on each copy; how high the heap stands on
## them is the host's.
## 2-N's waves, rests and gates go by the host's word too, and so does the fall of the wall: for all of us at once, and held again
## once the first of us is up.

const BEAT := 0.1; const RUNS := 3; const ALL := 24     # (s) between two rounds; a runner's place every so many of them; and everybody's, changed or not
const MINE := 0.5                # (s) so long a blow of yours stands against what the host still says
const PER := 9; const PACK := 120
const IN := 15                   # (past Horde's and Endless's own: over the wall)
const GATE_T := 0.5

var h: Horde; var el: Endless
var t := 0.0; var n := 0; var broke := false
var mound := PackedByteArray()   # (the host's) how high the dead lay in each cell when it was last told
var _over := PackedByteArray(); var _gt := 0.0; var _gates := PackedInt32Array()

func _init(crew: Crew) -> void: super(crew); h = c.game.world.rampart.horde; el = h as Endless; mound.resize(h.mound.size())
func end() -> void: h = null; el = null; super()
func crowds() -> bool: return true
func ratio() -> float: return c.more if el != null else float(c.en.list.size()) / Horde.COUNT

func step(dt: float) -> void:
	if el != null and el.posts != null: el.posts.friends(c, dt)
	if h.led:
		for m in h.mobs:
			if m.mine > 0.0: m.mine -= dt
		return
	t -= dt; _gt -= dt
	if el != null and _gt <= 0.0: _gt = GATE_T; _say_gates()
	if t > 0.0: return
	t = BEAT; n += 1; var sure := _over; var loose := PackedByteArray(); _over = PackedByteArray()
	for m in h.mobs:
		if m.st == Horde.WAIT or m.st == Horde.GONE or not m.e.alive or m.e.nid == 0: continue
		var s := _sig(m)
		if s != m.sig: m.sig = s; _put(sure, m)
		elif ((s & 255 == Horde.RUN or s & 255 == Endless.PASS) and (n + m.e.nid) % RUNS == 0) or (n + m.e.nid) % ALL == 0: _put(loose, m)
		if loose.size() >= PER * PACK: Coop.toss(Coop.PART, loose); loose = PackedByteArray()
	if not sure.is_empty(): say(["heap", sure])
	if not loose.is_empty(): Coop.toss(Coop.PART, loose)
	if n % 10 == 0: _say_mounds(n % 100 == 0)

## what it is at, as a number: another one is told at once
static func _sig(m: Horde.Mob) -> int:
	match m.st:
		Horde.HOLD, Horde.STEP: return Horde.HOLD | m.c << 8
		Horde.RUN, Endless.DOOR: return Horde.RUN | (m.door + 1) << 8
	return m.st
func _put(b: PackedByteArray, m: Horde.Mob) -> void:
	var p := m.e.pos; var st: int = m.st; var a := p.x * 100.0; var z := p.z * 100.0; var x := 0.0; var y := 0.0
	match st:
		Horde.RUN, Endless.DOOR: st = Horde.RUN; x = m.v.x; y = m.v.z
		Horde.HOLD, Horde.STEP: st = Horde.HOLD; a = m.c; z = m.lv
		Horde.GRAB: a = m.edge; z = m.d * 1000.0
		Horde.HAUL: a = m.edge; z = m.t * 1000.0
		Horde.FALL: a = m.v.y * 100.0; z = 0.0; x = m.v.x; y = m.v.z
		Horde.LIE: x = m.yaw; y = m.e.fall_dir
	_write(b, m.e.nid, st | (m.zone & 3) << 4 | ((m.door + 1) & 3) << 6, a, z, x, y)
static func _write(b: PackedByteArray, id: int, w: int, a: float, z: float, x: float, y: float) -> void:
	var i := b.size(); b.resize(i + PER); b.encode_u16(i, id); b.encode_u8(i + 2, w); b.encode_s16(i + 3, clampi(roundi(a), -32767, 32767)); b.encode_s16(i + 5, clampi(roundi(z), -32767, 32767)); b.encode_s8(i + 7, clampi(roundi(x * 10.0), -127, 127)); b.encode_s8(i + 8, clampi(roundi(y * 10.0), -127, 127))
## (Horde._own) one has got over: from here on he is kept as any zombie is
func inside(e: Enemies.Foe) -> void:
	if not h.led and c.live and e.alive: _write(_over, e.nid, IN, e.pos.x * 100.0, e.pos.z * 100.0, e.pos.y, 0.0)

func _say_mounds(whole: bool) -> void:
	var b := PackedByteArray()
	for i in h.mound.size():
		var q := clampi(roundi(h.mound[i] * 100.0), 0, 255)
		if q == mound[i] and not (whole and q > 0): continue
		mound[i] = q; var k := b.size(); b.resize(k + 3); b.encode_u16(k, i); b.encode_u8(k + 2, q)
	if not b.is_empty(): say(["mound", b, whole])
func _say_gates() -> void:
	var g := PackedInt32Array()
	for q in el.gates.list: g.push_back(ceili(q.hp))
	if g != _gates: _gates = g; say(["gates", g])

# ---------------- told ----------------
func bytes(from: int, b: PackedByteArray) -> void:
	if from == 0: _told(b, 3)
func word(from: int, what: String, l: Array) -> void:
	if what == "post" and el != null: el.posts.left_at(int(l[0]), l)
	if from != 0: return
	match what:
		"heap": _told(l[0], 0)
		"mound":
			var b: PackedByteArray = l[0]
			if l[1]:
				for i in h.mound.size(): h.mound[i] = 0.0
			for k in range(0, b.size() - 2, 3): h.mound[b.decode_u16(k)] = b.decode_u8(k + 2) * 0.01
			for i in h.mound.size(): h.tops[i] = h.mound[i] + (h.stack[i] as Array).size() * Horde.LV
		"wave": h.let_go(int(l[0])); h.wave = int(l[0]) + 1
		"breach": _fall()
		"limit": h.limit = int(l[0])
		"begin":
			if el != null: el.n = int(l[0]) - 1; el._begin()
		"held":
			if el != null: el.n = int(l[0]); el._held()
		"soon":
			if el != null: el.rest_t = float(l[0])
		"burst":
			if el != null: el.gates.fling(int(l[0]))
		"mend":
			if el != null: el.gates.mend()
		"gates":
			if el != null:
				for i in 3:
					if not el.gates.list[i].open: el.gates.list[i].hp = maxf(1.0, (l[0] as PackedInt32Array)[i])

func _told(b: PackedByteArray, i: int) -> void:
	while i + PER <= b.size():
		var e: Enemies.Foe = c.by.get(b.decode_u16(i)); var w := b.decode_u8(i + 2)
		if e != null and e.alive and e.mob != null: _at(e.mob, w & 15, w >> 4 & 3, (w >> 6 & 3) - 1, b.decode_s16(i + 3), b.decode_s16(i + 5), b.decode_s8(i + 7) * 0.1, b.decode_s8(i + 8) * 0.1)
		i += PER

func _at(m: Horde.Mob, st: int, zone: int, door: int, a: int, z: int, x: float, y: float) -> void:
	if m.st == Horde.GONE: return
	var e := m.e; var there := Vector2(a, z) * 0.01
	if st == IN:   # (over: where it is by now)
		if Vector2(e.pos.x, e.pos.z).distance_to(there) > 1.2: e.pos = Vector3(there.x, x, there.y)
		if m.st == Horde.LAND: h._free(m)
		else: _up(m); m.yaw = 0.0; h._own(m)
		return
	if m.mine > 0.0: return
	m.zone = zone; var at_wall := m.st == Horde.HOLD or m.st == Horde.STEP
	match st:
		Horde.RUN:
			if m.door != door and el != null: el._unseat(m)
			m.door = door
			if m.st == Horde.WAIT: h._go(m); m.think = 0.0
			elif m.st != Horde.RUN and m.st != Endless.DOOR and m.st != Endless.PASS: _up(m); h._up(m)
			var d := there + Vector2(x, y) * 0.1 - Vector2(e.pos.x, e.pos.z)
			if d.length_squared() > 16.0: e.pos.x += d.x; e.pos.z += d.y; m.off = Vector2.ZERO; c.stats.snaps += 1
			else: m.off = d
		Horde.HOLD:
			if at_wall and m.c == a: _order(m, z); return
			if m.st == Horde.HAUL or m.st == Horde.LAND: return   # (an old word)
			var ground := m.st == Horde.RUN and z == 0 and Vector2(Horde.colx(a % Horde.NX) - e.pos.x, Horde.rowz(a / Horde.NX, 0.0) - e.pos.z).length() < 1.5
			_up(m)
			if ground: h._leave(m); h._enter(m, a); h._stand(m)
			else: h._step(m, a)
			_order(m, z)
		Horde.GRAB:
			if m.st == Horde.GRAB or m.st == Horde.HAUL or m.st == Horde.LAND: return
			_up(m); h._grab(m, clampi(a, 0, Horde.NX - 1)); m.d = z * 0.001
		Horde.HAUL, Horde.LAND:
			if m.st == Horde.HAUL or m.st == Horde.LAND: return
			if m.st != Horde.GRAB: _up(m); h._grab(m, clampi(a, 0, Horde.NX - 1) if st == Horde.HAUL else Horde.col(there.x)); e.pos = Vector3(m.hx, Horde.HANG_Y, -0.47)
			h._go_over(m); m.t = clampf(z * 0.001, 0.0, 0.95) if st == Horde.HAUL else 0.95
		Horde.FALL:
			if m.st != Horde.FALL and m.st != Horde.LIE: h.tumble(m, Vector3(x, a * 0.01, y))
		Horde.LIE:
			if m.st != Horde.FALL and m.st != Horde.LIE: h.tumble(m, Vector3(0.0, 0.8, -0.8))
			m.to = there
		Endless.PASS:
			if el == null or m.st == Endless.PASS: return
			_up(m); h._leave(m); m.door = door; m.st = Horde.RUN; e.pos = Vector3(there.x, 0.0, maxf(there.y, -0.6)); el._enter_door(m)
## off the edge, out of its place before a gate, and on its feet if it lay: before it is put somewhere else
func _up(m: Horde.Mob) -> void:
	if m.edge >= 0: h.edge[m.edge] = 0; m.edge = -1
	if el != null: el._unseat(m)
	if m.e.downed: c.en.stand_up(m.e)
	if m.st == Horde.FALL or m.st == Horde.LIE: m.pitch = 0.0; m.roll = 0.0; m.yaw = 0.0
	m.to = Vector2.INF; m.off = Vector2.ZERO; m.loose = false
## as many under it in its cell as the host's copy has
func _order(m: Horde.Mob, lv: int) -> void:
	if m.c < 0 or m.lv == lv: return
	var s: Array = h.stack[m.c]; s.erase(m); s.insert(mini(lv, s.size()), m)
	for k in s.size(): (s[k] as Horde.Mob).lv = k

func struck(e: Enemies.Foe) -> void:
	if h.led and e.mob != null: e.mob.mine = MINE
func about(e: Enemies.Foe) -> Array: return e.mob.q if e.mob != null else []
func made(e: Enemies.Foe, a: Array) -> void:
	if a.is_empty() or el == null: return
	el._fit(e, a)
	if not el.todo.is_empty(): el.todo.pop_back()

# ---------------- the wall's fall ----------------
## (the host's) so many of them inside: down with all of us, and each has his ten seconds
func breach() -> void:
	if broke: return
	broke = true; say(["breach"]); _fall()
func _fall() -> void: c.game.over("breach")
func risen(_seat: int) -> void:
	if h.led or not broke: return
	broke = false; h.forgive(); say(["limit", h.limit])
func asked(_from: int, what: String) -> void:
	if what == "wave" and el != null: el.call_now()
