class_name CrewGiant
extends CrewPart
## 2-2's giant in 협동 (1.112.0): what he does is made up on the host's copy alone, as it is with one player (Colossus), and he goes for
## whichever of us he would have gone for alone. The others are told: that he has begun a blow, and which side of him; that he is down on a
## knee, or past one of his lines, or fallen; whom of the dead he has in his hand, what he has flung and how; ten times a second where
## he stands, how he goes and how much is left of him. The blow itself each copy lets run by its own clock, and whom it meets there is
## its own player's to say.
## The dead about him run where the host's have it (as the heap at 2-1's wall: nine bytes each); one that has been let loose after one
## of us is kept by the copy of whoever it is, as any zombie is (Crew._places).

const BEAT := 0.1; const HEAD := 12; const PER := 9

var g: Colossus
var t := 0.0; var n := 0; var _mask := PackedByteArray(); var _odd := {}; var _seeks := Vector3.INF

func _init(crew: Crew) -> void: super(crew); g = c.en.colossus
func end() -> void: g = null; super()
func crowds() -> bool: return true
func ratio() -> float: return 1.0   # (he alone pays, and he is one)

func step(dt: float) -> void:
	if g.e == null: return
	if g.led:
		for d in g.herd:   # (lying where it came down there)
			if d.st == Colossus.LIE and d.there.is_finite(): d.e.pos = d.e.pos.lerp(Vector3(d.there.x, d.e.pos.y, d.there.z), 1.0 - exp(-dt * 8.0)); d.e.g.global_position = d.e.pos
		return
	t -= dt
	if t > 0.0: return
	t = BEAT; n += 1; var b := PackedByteArray(); b.resize(HEAD); var r := g.rig; var sure := PackedByteArray()
	b.encode_s16(0, clampi(roundi(r.pos.x * 100.0), -32767, 32767)); b.encode_s16(2, clampi(roundi(r.pos.z * 100.0), -32767, 32767)); b.encode_s16(4, roundi(wrapf(r.yaw, -PI, PI) / PI * 32767.0))
	b.encode_s8(6, clampi(roundi(g.go.x * 10.0), -127, 127)); b.encode_s8(7, clampi(roundi(g.go.z * 10.0), -127, 127)); b.encode_float(8, g.e.hp)
	for d in g.herd:
		if d.e.nid == 0 or not d.e.alive: continue
		if d.held(): d.sig = d.st; d.there = Vector3.INF; continue   # (told as they come about: hand, fling)
		var runs := d.st == Colossus.COME or d.st == Colossus.RUN or d.st == Colossus.BAIT
		if d.st != d.sig: d.sig = d.st; _put(sure, d)
		elif (runs and (n + d.e.nid) % 2 == 0) or (n + d.e.nid) % 20 == 0: _put(b, d)
	Coop.toss(Coop.PART, b)
	if not sure.is_empty(): say(["herd", sure])
	if n % 10 == 0: _say_heads()
	if g._hid(g.e) and g.e.gone_at != _seeks: _seeks = g.e.gone_at; say(["seeks", _seeks])   # (where he takes the one of us he cannot see to be: the same on every copy, 1.116.1)
func _put(b: PackedByteArray, d: Colossus.Dead) -> void:
	var p := d.e.pos; var dt := c.clock - d.told_t; var v := (p - d.there) / dt if d.there.is_finite() and dt > 0.05 and dt < 0.6 else Vector3.ZERO
	d.there = p; d.told_t = c.clock; CrewHeap._write(b, d.e.nid, d.st, p.x * 100.0, p.z * 100.0, v.x, v.z)
## which of his two hundred heads are gone (a blast bursts others here than there: put right once a second)
func _say_heads() -> void:
	var b := PackedByteArray(); b.resize(ceili(g.hh.size() / 8.0))
	for i in g.hh.size():
		if g.hh[i] <= 0.0: b[i >> 3] |= 1 << (i & 7)
	if b != _mask or n % 50 == 0: _mask = b; say(["heads", b])

# ---------------- told ----------------
func bytes(from: int, b: PackedByteArray) -> void:
	if from != 0 or g.e == null or b.size() < 3 + HEAD: return
	g.to_pos = Vector3(b.decode_s16(3), 0.0, b.decode_s16(5)) * 0.01; g.to_yaw = b.decode_s16(7) / 32767.0 * PI; g.to_go = Vector3(b.decode_s8(9), 0.0, b.decode_s8(10)) * 0.1
	if g.mode != "dead": g.e.hp = clampf(lerpf(g.e.hp, b.decode_float(11), 0.35), 1.0, g.e.max_hp)
	_herd(b, 3 + HEAD)
func _herd(b: PackedByteArray, i: int) -> void:
	while i + PER <= b.size():
		var e: Enemies.Foe = c.by.get(b.decode_u16(i))
		if e != null and e.alive and e.herd != null: _dead(e.herd, b.decode_u8(i + 2) & 15, Vector3(b.decode_s16(i + 3), 0.0, b.decode_s16(i + 5)) * 0.01, Vector3(b.decode_s8(i + 7), 0.0, b.decode_s8(i + 8)) * 0.1)
		i += PER
func _dead(d: Colossus.Dead, st: int, p: Vector3, v: Vector3) -> void:
	if d.st == Colossus.FLY and c.clock - d.told_t < 1.6: return   # (still in the air here)
	d.told_t = c.clock
	if st == Colossus.HUNT:
		if d.st == Colossus.HUNT: return
		if d.st == Colossus.LIE: g.up_again(d)
		else: g._wild(d, st)
		return
	if st == Colossus.LIE:
		if d.st == Colossus.LIE: d.there = p
		return
	if d.st != st or not d.wild:
		if d.st == Colossus.LIE: d.e.g.rotation = Vector3(0, d.e.yaw, 0)
		g.hand.erase(d); g._wild(d, st)
	d.there = p + v * 0.05; d.v = v

func word(from: int, what: String, l: Array) -> void:
	if g.e == null: return
	if what == "had":
		if c.host and from == g.e.whom: g.struck_one(bool(l[0]))
		return
	if from != 0 or not g.led: return
	match what:
		"herd": _herd(l[0], 0)
		"act": g.begun(str(l[0]), bool(l[1]), l[2])
		"wake": g._wake(true)
		"seeks": g.e.gone_at = l[0]
		"phase":
			while g.phase <= int(l[0]) and g.phase < 2: g._phase()
		"stagger": g._stagger(str(l[0]), int(l[1]))
		"die": c.applying = true; g._die(l[0]); c.applying = false
		"hand":
			g.hand = g._dead_of(l[0])
			for i in g.hand.size(): g._grip(g.hand[i], i)
			if g.hand.is_empty() and g.rig.act == "eat": g.rig.stop(0.6); g.last_act = "eat"
		"fling":
			for d in g._dead_of([l[0]]): g.hand.erase(d); d.e.g.global_position = l[1]; g.flung(d, l[2], bool(l[3])); d.told_t = c.clock
		"ate": g.eaten += int(l[0]); g._ate(int(l[0]), int(l[1]), int(l[2]))
		"broke": g.ruins.broke(int(l[0]), l[1])
		"heads": _heads(l[0])
func _heads(b: PackedByteArray) -> void:
	for i in mini(g.hh.size(), b.size() * 8):
		var gone := b[i >> 3] >> (i & 7) & 1 == 1
		if gone == (g.hh[i] <= 0.0): _odd.erase(i); continue
		if gone:
			if g.body.lose("h", i): g.left -= 1
			g.hh[i] = 0.0; continue
		_odd[i] = int(_odd.get(i, 0)) + 1
		if _odd[i] < 2: continue   # (just shot off here: not heard of there yet)
		_odd.erase(i)
		if g.body.regrow("h", i): g.hh[i] = Colossus.HEAD_HP; g.left += 1
	g.rig.roar_k = float(g.left) / ColossusArt.HEADS

func about(e: Enemies.Foe) -> Array: return [e.herd.st == Colossus.RUN] if e.herd != null else []
func made(e: Enemies.Foe, a: Array) -> void:
	if not a.is_empty(): g.fit(e, bool(a[0]))
