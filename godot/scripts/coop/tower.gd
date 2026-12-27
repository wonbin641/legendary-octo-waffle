class_name CrewTower
extends CrewHosted
## 6-A with friends, in 협동 (1.116.0): each of us is of the host's people, beside the three companions, who stay (the crystals, the
## chains and the elements of the raid are made for the four peoples). The host's copy thinks for the demons and for the three, and
## keeps what is ours together: the comebacks, the seals, the falls, the rank (CrewHosted). Of a demon a friend's copy is told where he
## is, which way he looks, in what state, how much is left of him (bytes), and lets each do what it does as the word of it comes
## (Fiends._does: a halberd, a hook, an eclipse ...), there against whoever plays there. A missile is told as it leaves the hand (shot)
## and flies on every copy by itself.
## As many times more demons as the owner's rule says, and each as many times harder to bring down; the comebacks grow with them
## (Fiends._more, ModeRaid)

const STATES := ["idle", "wind", "swing", "aim", "throw", "warn", "charge", "rest", "roar", "slam", "spin", "hook_warn", "hook_wind", "fan", "claw", "sword", "rise", "eclipse", "leap"]
enum { AIR = 1, REEL = 2, CRASH = 4, SAFE = 8 }
const PER := 17; const PACK := 60       # bytes of a demon; as many of them in one packet
const DEMON_T := 1.0 / 12.0; const SUM_T := 5.0
const SNAP := 6.0; const HELD := 0.25

var md: ModeRaid; var fd: Fiends        # (the demons' numbers are from 8, the three's 4 to 6)
var _coming := 0; var _open := false; var _from := 0
var _owed := {}; var _held := {}; var _sum: Array = []
var _dem_t := 0.0; var _sum_t := 0.0

func _init(crew: Crew) -> void:
	super(crew); md = rm.mode; fd = md.fiends
	for s: int in them:   # (the host's shards and relics for each of us, as ModeRaid.start gives them)
		var f: Realm.Fighter = them[s]; f.shards = int(ModeRaid.SHARDS.start)
		for id: String in RaidLoot.relics_for(f.race): rm.fit_relic(f, id)
		rm.refit(f)
	var k := 4
	for f: Realm.Fighter in md.party():
		if f.me or f.brain.has("pal"): continue
		_is(f, k)
		if not c.host: f.brain = {"pal": k}; said[k] = {}
		k += 1
	var first: Array = md.demons()
	for f: Realm.Fighter in first: joined(f)
	_twins(first); md.revives = roundi(md.revives * c.more); _open = true
func end() -> void: md = null; fd = null; super()
func gone(s: int) -> void: super(s); _owed.erase(s)

# ---------------- whose is whose ----------------
## (the lava)
func rules(f: Realm.Fighter) -> bool: return f.me or (c.host and not f.brain.has("pal"))
## beside the others where you come back
func spot(f: Realm.Fighter, p: Vector3) -> Vector3:
	if not f.me or c.me == 0: return p
	var q := p + Vector3(-1.4 * c.me, 0.0, 0.0); q.y = Phys.ground_at(q.x, p.y + 1.0, q.z, 0.3)
	return q if absf(q.y - p.y) < 0.6 else p
func bursts(by: Realm.Fighter, at: Vector3) -> bool:
	if by == null or by.brain.has("pal"): return false
	if not c.host: say(["bombed", at], 0)
	return c.host
## Karnok's javelin turned back on him: counted once, for all of us
func parried(v: Realm.Fighter) -> bool:
	if c.host or _doing == "parried": return does("parried", v)
	say(["turned"], 0); return false

# ---------------- more of them ----------------
## one more demon on the field (Fiends.make), with its number
func joined(f: Realm.Fighter) -> void:
	var no := _coming if _coming > 0 else _next
	_is(f, no); _next = maxi(_next, no) + 1; f.max_hp = roundf(f.max_hp * c.more); f.hp = f.max_hp; f.shield *= c.more
	if _open and c.host and c.live: say(["born", no, Fiends.kind_of(f), f.pos, int(f.brain.sec), bool(f.brain.get("extra", false))])
## as many more of the guards, the snipers and the defenders as the whole of them grows by, each beside one of its kind; the great ones
## stay one each
func _twins(first: Array) -> void:
	var R := World.Rng.new(c.seed_); var each: Array = first.filter(func(f: Realm.Fighter) -> bool: return Fiends.kind_of(f) in ["guard", "sniper", "defender"])
	if each.is_empty(): return
	var due := roundi(first.size() * c.more) - first.size(); var whole := floori(c.more - 1.0); var order: Array = each.duplicate()
	for i in range(order.size() - 1, 0, -1): var j := mini(i, int(R.next() * (i + 1))); var t = order[i]; order[i] = order[j]; order[j] = t
	var L: Array = []
	for i in whole: L.append_array(each)
	L.append_array(order); L.append_array(order); L.append_array(order)   # (one more each as far round as it goes; the rest of the list for whoever finds no room)
	for f: Realm.Fighter in L:
		if due <= 0: return
		var p := _beside(f, R)
		if p.is_finite(): fd.make(Fiends.kind_of(f), p, int(f.brain.sec), {"perch": f.brain.get("perch", false), "yaw": f.yaw}); due -= 1
func _beside(f: Realm.Fighter, R: World.Rng) -> Vector3:
	var k := Fiends.kind_of(f); var d := Vector2(f.pos.x - DemonRoad.TC.x, f.pos.z - DemonRoad.TC.y); var top := f.pos.y > DemonRoad.T_TOP - 1.0; var up: Array = DemonRoad.on_stair(f.pos) if k == "defender" and not top else []
	for i in 30:
		var p := f.pos; var side := (1.0 if i % 2 == 0 else -1.0) * (1.0 + floorf(i / 2.0) * 0.5)
		if k == "defender" and top: var a := d.angle() + deg_to_rad(15.0) * side; p = Vector3(DemonRoad.TC.x + cos(a) * d.length(), f.pos.y, DemonRoad.TC.y + sin(a) * d.length())
		elif k == "defender" and not up.is_empty(): p = DemonRoad.stair_point(clampf(float(up[0]) + 8.0 * side, 4.0, DemonRoad.SPIRAL - 4.0), 13.4)
		elif k == "sniper": p += Vector3(R.next() * 1.9 - 0.95, 0.0, R.next() * 1.9 - 0.95)
		else: var a := R.next() * TAU; var r := 1.4 + 0.12 * i + R.next() * 0.7; p += Vector3(cos(a) * r, 0.0, sin(a) * r)
		var y := Phys.ground_at(p.x, p.y + 0.6, p.z, 0.3)
		if absf(y - p.y) > 0.45: continue
		p.y = y
		if Phys.collide_at(p.x, p.y + 0.05, p.z, f.R, minf(f.H, 1.8)) != null: continue
		if not rm.all.any(func(o: Realm.Fighter) -> bool: return Fiends.is_mon(o) and o.pos.distance_to(p) < 0.9): return p
	return Vector3.INF

# ---------------- what they do ----------------
## a demon's missile leaves its hand (RealmKit.shoot; Baal's fan is told whole)
func shot(s: Dictionary) -> void:
	if c.host and c.live and str(s.kind) != "hfire": say(["shot", no_of(s.by), str(s.kind), s.pos, s.vel, float(s.life)])

# ---------------- each frame ----------------
func step(dt: float) -> void:
	super(dt)
	if not c.host or not c.live: return
	_dem_t -= dt; _sum_t -= dt
	if _dem_t <= 0.0: _dem_t = DEMON_T; _demons()
	var s := [md.revives, md.deaths, md.parries, md.cores_first]
	if s != _sum or _sum_t <= 0.0: _sum = s; _sum_t = SUM_T; say(["sum"] + s + [md.clock])
## the demons awake: where each is, which way it looks, what it is at, at whom, how much is left of it
func _demons() -> void:
	var L: Array = rm.all.filter(func(f: Realm.Fighter) -> bool: return Fiends.is_mon(f) and f.alive and bool(f.brain.awake) and nos.has(f.id))
	if L.is_empty(): return
	var n := mini(L.size(), PACK); var b := PackedByteArray(); b.resize(1 + n * PER); b.encode_u8(0, 1)
	for k in n:
		var f: Realm.Fighter = L[(_from + k) % L.size()]; var q := f.brain; var i := 1 + k * PER; var st := str(q.state); var at: int = no_of(q.get("victim") if st.begins_with("hook") else q.get("tgt"))
		b.encode_u16(i, no_of(f)); Friend.put_at(b, i + 2, f.pos); b.encode_s16(i + 8, roundi(atan2(-f.aim.x, -f.aim.z) * 10000.0)); b.encode_s8(i + 10, roundi(asin(clampf(f.aim.y, -1.0, 1.0)) * 80.0))
		b.encode_u8(i + 11, maxi(0, STATES.find(st))); b.encode_u8(i + 12, at if at >= 0 and at < 255 else 255)
		b.encode_u16(i + 13, clampi(ceili(f.hp / f.max_hp * 65535.0), 1, 65535)); b.encode_u8(i + 15, clampi(roundi(f.shield / maxf(1.0, fd.cap(f)) * 255.0), 0, 255))
		b.encode_u8(i + 16, (AIR if q.get("air", false) else 0) | (REEL if float(q.get("stagger", 0.0)) > 0.0 else 0) | (CRASH if float(q.get("crash", 0.0)) > 0.0 else 0) | (SAFE if f.inv > 0.0 else 0))
	_from = (_from + n) % L.size() if L.size() > PACK else 0
	Coop.toss(Coop.PART, b)
func bytes(from: int, b: PackedByteArray) -> void:
	if b.size() < 5: return
	if b[3] != 1: super(from, b); return
	if from != 0 or c.host: return
	for i in range(4, b.size() - PER + 1, PER):
		var f: Realm.Fighter = who.get(b.decode_u16(i))
		if f == null or not Fiends.is_mon(f): continue
		var to := Friend.at(b, i + 2); var y := b.decode_s16(i + 8) / 10000.0; var x := b.decode_s8(i + 10) / 80.0; var was: Dictionary = f.brain.get("told", {}); var v := Vector3.ZERO
		var t: float = c.clock - float(was.t) if not was.is_empty() else 0.0
		if t > 0.02 and t < 0.6: v = (to - (was.to as Vector3)) / t; v = v.limit_length(20.0) if v.length() < 40.0 else Vector3.ZERO
		f.brain.told = {"t": c.clock, "to": to, "v": v, "aim": Vector3(-sin(y) * cos(x), sin(x), -cos(y) * cos(x)), "st": STATES[mini(b[i + 11], STATES.size() - 1)], "at": b[i + 12], "hp": b.decode_u16(i + 13) / 65535.0, "sh": b[i + 15] / 255.0, "f": b[i + 16]}

## a demon on a friend's copy, a frame of it: where it was told of, at what it was told of
func puppet(f: Realm.Fighter, dt: float) -> void:
	var b := f.brain; var q: Dictionary = b.get("told", {}); f.push = Vector3.ZERO; f.stun_t = 0.0
	if q.is_empty(): f.vel = Vector3.ZERO; return
	if not bool(b.awake): b.awake = true; Snd.play("rd_wake", 0.7, f.feet_mid())
	var g: Vector3 = (q.to as Vector3) + (q.v as Vector3) * minf(c.clock - float(q.t), 0.25); var sp := md.boss_speed(); var k := Fiends.kind_of(f); var fl := int(q.f)
	f.pos = g if f.pos.distance_to(g) > SNAP else f.pos.lerp(g, 1.0 - exp(-dt * 14.0)); f.vel = q.v
	var a := f.aim.lerp(q.aim, 1.0 - exp(-dt * 16.0)); f.aim = a.normalized() if a.length() > 0.05 else q.aim; f.yaw = atan2(-f.aim.x, -f.aim.z)
	var fresh := c.clock - float(b.get("own_t", -9.0)) < MINE_T; var hp := float(q.hp) * f.max_hp; var sh := float(q.sh) * fd.cap(f)
	f.hp = maxf(1.0, minf(f.hp, hp) if fresh else hp); f.shield = minf(f.shield, sh) if fresh else sh
	b.st = float(b.st) + dt; b.t = float(b.t) + dt; b.air = fl & AIR != 0; b.stagger = 0.3 if fl & REEL else 0.0; b.crash = 0.3 if fl & CRASH else 0.0; f.inv = 0.2 if fl & SAFE else 0.0
	if str(q.st) != str(b.state) and c.clock > float(_held.get(f.id, -9.0)): _begins(f, str(q.st), who.get(int(q.at)))
	match str(b.state):
		"aim", "hook_warn":
			var v: Realm.Fighter = b.get("tgt") if str(b.state) == "aim" else b.get("victim")
			if v != null and b.has("line"): var ln: Dictionary = b.line; ln.a = f.eye_at(); ln.b = v.feet_mid(); ln.t = 0.2; fd._line_place(ln)
		"charge": fd._ram(f, b.dir)
		"spin": fd._whirl(f, dt * sp)
		"hook_wind":
			var v: Realm.Fighter = b.get("victim")
			if v != null: v.stun_t = maxf(v.stun_t, 0.1)
		"eclipse": b.cast = float(b.get("cast", 0.0)) - dt * sp
	if k == "karnok": fd._bob(f)
	elif k == "baal" and b.has("phase"):
		fd._binds_tick(f, dt * sp); fd._drain(f, dt * sp)
		if b.has("sun"): b.sun = float(b.sun) - dt * sp; fd._ride(f)
		if int(b.phase) == 3 and not str(b.state) in ["rise", "slam", "eclipse"]: fd._aura(f, dt * sp)
## a state it was told to be in from now on, with what is heard and seen of it as it begins
func _begins(f: Realm.Fighter, st: String, v: Realm.Fighter) -> void:
	var b := f.brain; fd._drop_line(b); b.state = st; b.st = 0.0
	match st:
		"aim":
			b.tgt = v; Snd.play("rd_aim", 0.7, f.eye_at())
			if v != null: b.line = fd.line(f.eye_at(), v.feet_mid(), 0.2, Color(1.0, 0.12, 0.1, 0.75), 0.04)
		"warn": Snd.play("rd_roar", 1.0, f.feet_mid())
		"charge": b.hit = {}; b.dir = Vector3(f.aim.x, 0, f.aim.z).normalized(); Snd.play("rd_charge", 1.0, f.feet_mid())
		"roar": Snd.play("rd_roar_big", 1.2, f.feet_mid())
		"slam": if Fiends.kind_of(f) == "karnok": Snd.play("rd_slam_big", 1.2, f.feet_mid())
		"spin": b.tick = 0.0; Snd.play("rd_roar", 1.0, f.feet_mid())
		"hook_warn":
			b.victim = v; Snd.play("rd_chain", 1.0, f.eye_at())
			if v != null: b.line = fd.line(f.eye_at(), v.feet_mid(), 0.2, Color(1.0, 0.25, 0.1, 0.85), 0.07)
		"fan": Snd.play("rd_charge_fire", 1.0, f.eye_at())

# ---------------- the letters ----------------
func word(from: int, what: String, l: Array) -> void:
	if c.host:
		match what:
			"bombed": md.bomb_burst(l[0]); return
			"turned":
				if md.karnok != null and md.karnok.alive: md.struck({"turned": true, "kind": "jav"}, md.karnok)
				return
	elif from == 0:
		match what:
			"shot":
				var v: Realm.Fighter = who.get(int(l[0])); var k := str(l[1]); var q := Fiends.flies(k)
				if v == null or q.is_empty(): return
				var s := {"kind": k, "elem": "fire", "team": "them", "by": v, "r": 0.18}; s.merge(q, true); s.pos = l[2]; s.vel = l[3]; s.life = clampf(float(l[4]), 0.1, 8.0); rm.kit.shoot(s)
				if Fiends.SOUNDS.has(k): Snd.play(str(Fiends.SOUNDS[k][0]), float(Fiends.SOUNDS[k][1]), l[2])
				return
			"born":
				if not Fiends.KINDS.has(str(l[1])): return
				_coming = int(l[0]); var v := fd.make(str(l[1]), l[2], int(l[3]), {"woken": true, "awake": true, "extra": bool(l[4])}); _coming = 0
				if v != null and str(l[1]) == "imp": rm.look.summoned((l[2] as Vector3) - Vector3(0, 2.5, 0), "demon")
				return
			"sum":
				md.revives = int(l[0]); md.deaths = int(l[1]); md.parries = int(l[2]); md.cores_first = bool(l[3])
				if absf(md.clock - float(l[4])) > 0.5: md.clock = float(l[4])
				return
			"stay":
				if lying(): rm.me.back_t = -1.0
				return
			"again":
				if spent(): rm.me.back_t = ModeRaid.BACK
				return
	if not what in ["bombed", "turned", "shot", "born", "sum", "stay", "again"]: super(from, what, l)
## a friend has fallen: one of our comebacks for him, if there is one
func _felled(from: int, _by: int) -> void:
	if not c.host: return
	var f: Realm.Fighter = them.get(from); var can: bool = md.outcome == "" and md.revives > 0; md.deaths += 1
	if can: md.revives -= 1
	say(["again" if can else "stay"], from); _owed[from] = ModeRaid.BACK if can else -1.0
	if f != null and not f.alive: f.back_t = float(_owed[from])
func _falls(f: Realm.Fighter) -> void: super(f); f.back_t = float(_owed.get(int(f.brain.pal), 1.0)) if c.host else ModeRaid.BACK
func _rises(f: Realm.Fighter, p: Friend) -> void:
	_owed.erase(int(f.brain.pal)); f.back_t = -1.0; super(f, p); f.back_t = 0.0
## what the host's copy did, done here: [what, the demon's number, ...]
func _replay(l: Array) -> void:
	var what := str(l[0]); var f: Realm.Fighter = who.get(int(l[1])); var v: Realm.Fighter = who.get(l[2]) if l.size() > 2 and l[2] is int else null
	if f == null and not what in ["seal", "end", "doom", "says"]: return
	if v == null and what in ["haul", "execute", "chain", "freed", "dragged", "drain"]: return
	var was := str(f.brain.get("state", "")) if f != null else ""; _doing = what
	match what:
		"halberd": fd._halberd(f)
		"slam": fd._slam(f)
		"haul": fd._haul(f, v, l[3])
		"execute": fd._execute(f, v)
		"axe": fd._axe(f)
		"anchors": fd._anchors(f)
		"leap": fd._karnok_down(f)
		"wave": fd._fire_wave(f)
		"cancel": fd._karnok_cancel(f, str(l[2]))
		"rise": fd._baal_rise(f)
		"fall": fd._baal_fall(f)
		"eclipse": fd._eclipse(f)
		"cooled": fd._cooled(f, float(l[2]))
		"fan": fd._fan(f, l[2], l[3])
		"claw": fd._claw(f)
		"sword": fd._sword(f)
		"ring": fd._magma_ring(f, l[2])
		"chain": fd._chain(f, v, clampi(int(l[3]), 0, fd.road.stakes.size() - 1))
		"freed": fd._freed(f, v)
		"dragged": fd._dragged(f, v)
		"rifts": fd._rift(f, l[2])
		"meteor": fd._meteor(f, l[2], l[3])
		"drain": fd._drain_on(f, v)
		"drained": fd._drain_off(f, bool(l[2]))
		"sun": fd._sun_start(f)
		"crash": fd._crash(f)
		"sunfall": fd._sun_fall(f)
		"awake":
			f.brain.merge({"phase": 1, "anchors": [], "binds": [], "cores": [], "suns": 0, "ecl": false}); f.brain.awake = true; md.boss_awake(f)
		"says": md.boss_says(f, str(l[2]))
		"seal": md._open(clampi(int(l[2]), 1, 2))
		"core": md._take_core(f)
		"parried": md.struck({"turned": true, "kind": "jav"}, f)
		"doom": md.eclipse_done()
		"end": md.rank = str(l[3]); md._end(str(l[2]))
	_doing = ""
	if f != null and str(f.brain.get("state", "")) != was: _held[f.id] = c.clock + HELD
