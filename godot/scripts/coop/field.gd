class_name CrewField
extends CrewPart
## 최종장2's fight on foot in 협동 (1.114.0). The paratroopers are Enemies' own, so who goes for whom, where they are, what strikes
## them and how many there are is Crew's doing, as anywhere; this is what the stage adds to it:
##
##   men    a man's mind (Skirmish.Man) runs on the copy of whoever he goes for, against that one. On the others his body is moved as it
##          is told, is behind the same sandbags, and fires as many rounds as he does there at whom he fires at there (mine, show,
##          takes). Whom he goes for: whoever of us he can see, the nearest first (_look: the host's copy)
##   squads one that wakes is awake on every copy; its head runs on each, for the men kept there. It falls back by the host's word
##   goals  what is to be done next, the clocks, the radar, the AN-2s and who jumps, who runs for the nest's gun, the three parts of the
##          commander's fight: the host's copy says. What hands do here anybody's do, and it is done for all of us (works, worked)
##   mates  the two airmen think on the host's copy, and follow the host (led). The medic goes to whoever of us is worst off
##   own    the crates of ammunition and what the fallen leave: each of us has his own

const LOOKS := 3                 # how many of theirs look round for one of us in a frame
const SEEN_T := 3.0              # s he keeps to the one he saw
const BUSY := ["run", "up", "throw", "hang", "land"]      # what he finishes before he turns to another of us
const NOBODY := -9               # (whom he fires at: 0 one of us, -1 and -2 the airmen, else a foe's number)
const MATE_T := 0.1; const CLOCK_T := 0.3; const WORK_T := 0.2; const PIN_T := 0.4; const FREE_T := 0.5      # s between two words on: the airmen, the clocks, what hands are at, a round gone past one of a friend's, "we are here"
const GUN_T := 12.0              # s one has to get to the nest's gun before another is sent
const LOAD := 5                  # as many jump out of one AN-2
const TRAIL := 120.0             # m between two that come where one comes alone
const MARK_T := 1.2              # s he looks at whom he was said to fire at
const STATES := ["wait", "open", "run", "low1", "low2", "low4", "up1", "up2", "up4", "throw", "aid", "aid+", "work_", "down", "guard"]      # what the airmen are at, by number
const PER := 10                  # bytes of an airman in the host's packet

var f: Assault; var sk: Skirmish; var me := 0; var leads := false
var broke := false                                       # the magazines have gone up, and none of us is on his feet again yet
var runner: Enemies.Foe = null; var run_t := 0.0         # who has been sent for the nest's gun, how long ago
var _ring: Array = []; var _ri := 0; var _seen := {}     # who looks round next; whom each has seen: [seat, when]
var _mate := [{}, {}]                                    # each airman as the host has him: where, how he stands, at whom
var _mate_t := 0.0; var _clock_t := 0.0; var _work_t := -9.0; var _free_t := -9.0; var _counted := false

func _init(crew: Crew) -> void:
	super(crew); f = c.game.world.field.fight; sk = f.sk; me = c.me; leads = c.host; f.co = self; sk.co = self; f.chute.wide(60)
	while f.spare.size() < 3: f.spare.push_back(f._an2())
func end() -> void:
	if f != null and f.co == self: f.co = null
	if sk != null and sk.co == self: sk.co = null
	f = null; sk = null; runner = null; _ring.clear(); _seen.clear(); _mate = [{}, {}]; super()
func say(l: Array, to := 255) -> void:
	if c != null and c.live and not c.ended: super(l, to)

## one of them is thought for here; one by his number, and his number (an airman's: below nothing)
func mine(m: Skirmish.Man) -> bool: return m.e.whom == me or not c.live or c.ended
func of(id: int) -> Skirmish.Man:
	if id < 0: return f.mates.men[-1 - id] if f.mates != null and -1 - id < f.mates.men.size() else null
	return sk.men.get(c.by.get(id))
func no(m: Skirmish.Man) -> int: return -1 - (m as Mates.Pal).role if m.us else m.e.nid
func _sq(name: String) -> Skirmish.Squad:
	for s in sk.squads: if s.name == name: return s
	return null
func _told(m: Skirmish.Man) -> Skirmish.Man: return m if m != null and m.e != null else null

# ---------------- of us ----------------
## you are not in it (fallen, or out of it); one of us is on his feet
func off() -> bool: return c.fell or c.gone
func _up(s: int) -> bool: return (not off() and not c.you.out) if s == me else c.pals.has(s) and c.pals[s].up()
func ups() -> Array: return c.used.keys().filter(_up)
func near(p: Vector3, r: float) -> bool: return nearest(p) < r
func nearest(p: Vector3) -> float:
	var d := INF
	for s: int in ups(): var q := c.one(s).pos; d = minf(d, Vector2(q.x - p.x, q.z - p.z).length())
	return d
## so many of them, reckoned as if one of us were here alone; and as many as come for all of us
func alone(n: int) -> int: return roundi(n / c.more)
func many(n: int) -> int: return roundi(n * c.more)

# ---------------- how many ----------------
## the gun in its nest and the sniper on his balcony are one each; else a place beside him from which there is a way
func room(e: Enemies.Foe, R: World.Rng) -> Vector3:
	var m: Skirmish.Man = sk.men.get(e)
	if m == null or m.fixed.is_finite(): return Vector3.INF
	for k in 3:
		var p := c._room(e, R)
		if p.is_finite() and sk.ways.near(p.x, p.z, 0).x >= 0: return p
	return Vector3.INF
## of the same squad; his post, and the beat he walks, beside the other's
func twinned(e: Enemies.Foe, t: Enemies.Foe) -> void:
	var m: Skirmish.Man = sk.men[e]; var n: Skirmish.Man = sk.men[t]; _joins(n, m.sq); t.yaw = m.post_yaw + n.R.randf_range(-0.7, 0.7); n.post = t.pos; n.post_yaw = t.yaw; n.beat = _beat(m.beat, n.p2() - m.p2())
	if n.sq.mode == "siege": n.rouse(0.1)
func _joins(m: Skirmish.Man, s: Skirmish.Squad) -> void: m.sq = s; m.no = s.men.size(); s.men.push_back(m); s.n0 += 1
func _beat(b: PackedVector2Array, d: Vector2) -> PackedVector2Array:
	if b.size() < 2: return b
	var out := PackedVector2Array()
	for q in b: out.push_back(q + d if sk.ways.fits(q + d, 0.45) else q)
	return out if sk.ways.clear(out[0], out[1]) else b
## a squad put there after the rest (Assault._squad, on the host's copy): as many times as many, each paying his share
func more(s: Skirmish.Squad) -> void:
	var had := s.men.duplicate(); var due := many(had.size()) - had.size(); var R := World.Rng.new(c.seed_ + 1)
	for k in had.size() * 8:
		if due <= 0: break
		var m: Skirmish.Man = had[k % had.size()]; var p := room(m.e, R)
		if p.is_finite(): sk.put(s, m.e.type, p.x, p.z, {"yaw": m.post_yaw + R.rng(-0.7, 0.7), "near": p.y, "beat": _beat(m.beat, Vector2(p.x, p.z) - m.p2())}); due -= 1
	for m in s.men: m.e.k.share = float(had.size()) / s.men.size()
func pays(e: Enemies.Foe) -> float: return float(e.k.get("share", -1.0))
## AN-2s with n men, alone; here as many times as many, five to each, one behind the other
func fly(p: Vector3, a: float, s: Skirmish.Squad, n: int, spread: float) -> void:
	if not leads: return
	var all := many(n); var k := ceili(float(all) / LOAD); say(["fly", p, a, s.name, k, spread])
	for i in k: f._fly(p, a, s, all * (i + 1) / k - all * i / k, spread, TRAIL * i, float(n) / all)

## one who comes later: whose he is, and how he comes down
func about(e: Enemies.Foe) -> Array:
	var m: Skirmish.Man = sk.men.get(e)
	return [m.sq.name, m.no, m.post, m.post_yaw, m.beat, m.st, m.drift, m.sink, m.sway, m.t] if m != null and m.sq != null else []
func made(e: Enemies.Foe, a: Array) -> void:
	var m: Skirmish.Man = sk.men.get(e); var s := _sq(str(a[0])) if a.size() == 10 else null
	if m == null or s == null: return
	_joins(m, s); m.no = int(a[1]); m.post = a[2]; m.post_yaw = float(a[3]); m.beat = a[4]; m.st = str(a[5]); m.drift = a[6]; m.sink = float(a[7]); m.sway = float(a[8]); m.t = float(a[9])

# ---------------- whom they go for ----------------
func whom(e: Enemies.Foe) -> int:
	var m: Skirmish.Man = sk.men.get(e)
	if m == null: return -1
	if (m.st in BUSY or e == runner) and _up(e.whom): return e.whom
	var q = _seen.get(e); return int(q[0]) if q != null and c.clock - float(q[1]) < SEEN_T and _up(int(q[0])) else -1
func _look() -> void:
	for k in LOOKS:
		if _ri >= _ring.size():
			_ri = 0; _ring = c.en.list.filter(func(e: Enemies.Foe) -> bool: return e.alive and e.para and e.alert)
			for e: Enemies.Foe in _seen.keys(): if not e.alive: _seen.erase(e)
			if _ring.is_empty(): return
		var e: Enemies.Foe = _ring[_ri]; _ri += 1; var m: Skirmish.Man = sk.men.get(e)
		if m == null or m.st == "hang": continue
		var s := _sees(m)
		if s >= 0: _seen[e] = [s, c.clock]
func _sees(m: Skirmish.Man) -> int:
	var at := m.eye(); var best := -1; var b := INF; var e := m.e
	for s: int in ups():
		if (c.en.unseen() if s == me else c.pals[s].flags & Friend.UNSEEN != 0): continue
		var q := sk.eye_of(c.one(s)); var d := at.distance_to(q); var w := d * (0.6 if e.hurt_by == s and c.clock - e.hurt_at < 4.0 else 1.0) - (8.0 if s == e.whom else 0.0)
		if d < m.reach and w < b and Phys.line_of_sight(at, q) and not sk.smoked(at, q): b = w; best = s
	return best

# ---------------- one that goes for a friend ----------------
## what he is at, for the others' copies (Crew._places asks it, twelve times a second at the most): the word, whether he sees his man (in
## `fury`'s place, which is no paratrooper's), and by letter which hiding place is his and that he changes his magazine
func at(e: Enemies.Foe) -> String:
	var m: Skirmish.Man = sk.men.get(e)
	if m == null: return ""
	e.fury = m.sees; var q := Vector3i(m.spot, m.to_spot, m.how); var g := m.rig.mag_t >= 0.0
	if q != m.said: m.said = q; say(["spot", e.nid, m.spot, m.to_spot, m.how])
	if g and not m.mags: say(["mag", e.nid])
	m.mags = g; return _word(m)
static func _word(m: Skirmish.Man) -> String: return m.st + (str(m.how) if m.st in ["low", "up"] else "")
func placed(e: Enemies.Foe) -> void:
	var m: Skirmish.Man = sk.men.get(e)
	if m == null: return
	if e.to_f & 1 and not e.alert: e.alert = true; e.state = "engage"
	_goes_on(m, e.to_bs)
func _goes_on(m: Skirmish.Man, w: String) -> void:
	if w == "": return
	var how := 0; var e := m.e
	if w.begins_with("low") or w.begins_with("up"): how = int(w.right(1)); w = w.left(-1)
	if how > 0: m.how = how
	if w == m.st: return
	if m.st == "hang":      # (he is down there: so he is here)
		e.pos.y = Covers.foot(m.p2(), e.pos.y); e.put.y = e.pos.y; m._hang(0.0)
		if w == "land": return
	elif w == "hang": return      # (or he is down here already, and there in a moment)
	m.st = w; m.t = 0.0
	if w == "throw": m.rig.toss()
## a frame of him: nothing is thought of here but that he may notice you, too
func show(m: Skirmish.Man, dt: float) -> void:
	var e := m.e; m.shown = true; m.t += dt; m.order = ""; m.wait = 0.0; m.wake_t = -1.0; m.asked = false; m.lost += dt; m.late = maxf(0.0, m.late - dt); m.mark_t -= dt
	match m.st:
		"hang": m._hang(dt)
		"guard": m._notice(dt)
		_:
			if m.mark_t <= 0.0:
				m.foe = c.one(e.whom); m.sees = e.to_f & 4 != 0 and c.others(e)
				if m.sees: m.at = Skirmish.feet(m.foe); m.lost = 0.0
				elif m.sieging(): m.at = m.sq.siege; m.lost = 0.5
			_fires(m, dt)
	m.vel = e.to_v if c.others(e) else Vector3.ZERO; m.tell()
## the burst he was said to fire: round after round, once his rifle is up
func _fires(m: Skirmish.Man, dt: float) -> void:
	if m.left <= 0: return
	m.gap -= dt; var g := float(m.K.burst[2])
	if m.gap <= 0.0 and (m.rig.up >= 0.9 or m.gap < -0.4): m._shot(); m.left -= 1; m.gap = g + maxf(m.gap, -g)
## he goes for you from now on: his mind goes on here, from where he was shown
func takes(m: Skirmish.Man) -> void:
	m.shown = false; m.foe = null; m.sees = false; m.left = 0; m.gap = 0.0; m.shows = 1; m.rest = 0.4; m.asked = false; m.then = ""; m.tries = 0; m.idle = 0; m.look_t = 0.0; m.seek_t = 0.0; m.bare_t = 0.0; m.stuck = 0.0; m.was = m.e.pos; m.way = PackedVector2Array(); m.wi = 0; m.react = m._ready(); m.tossed = true
	if m.to_spot >= 0: sk.covers.taken.erase(m.to_spot); m.to_spot = -1
	match m.st:
		"low", "up":
			if m.spot >= 0: m.hid = sk.covers.at[m.spot]; m.out = sk.covers.stand(m.spot, m.how, Vector2(m.at.x, m.at.z)); m.wait = 0.6; m.go("low")
			else: m._leave(); m.go("open")
		"run", "throw", "land": m._leave(); m.go("open")
		"guard", "open": if not m.e.alert and m.sq != null and m.sq.mode != "guard": m.rouse(0.1)

# ---------------- what one copy tells the others of them ----------------
func burst(m: Skirmish.Man) -> void: say(["burst", no(m), m.left, NOBODY if not m.sees or m.foe == null else 0 if m.foe is Player else no(m.foe), m.at])
func woke(s: Skirmish.Squad, p: Vector3, slow: float) -> void:
	if not c.applying: say(["wake", s.name, p, slow])
func backs(s: Skirmish.Squad) -> void:
	if leads and not c.applying: say(["back", s.name])
func barked(m: Skirmish.Man, words: String, t: float, sure: bool) -> void:
	if not c.applying: say(["bark", no(m), words, t, sure])
func nade(m: Skirmish.Man, a: Vector3, b: Vector3) -> void: say(["nade", m.e.nid, a, b])
## a round of yours past the head of one who goes for a friend: he keeps it down there
func pins(m: Skirmish.Man) -> void:
	if m.st == "guard": m.pinned(); return
	if c.clock - m.pin_at >= PIN_T: m.pin_at = c.clock; say(["pin", m.e.nid], m.e.whom)
## one is struck (Skirmish.hurt): whether he is to feel it here. A guard struck wakes the rest from the copy of whoever shot
func hurts(m: Skirmish.Man) -> bool:
	if mine(m):
		if c.applying and m.st == "guard": m.pin = Skirmish.PIN; return false
		return true
	if not c.applying and m.st == "guard": m.sq.wake(c.you.pos, 0.05)
	return false
## nor does he run through a friend
func clear_of(m: Skirmish.Man, dt: float) -> void:
	for q: Friend in c.pals.values(): if q.up(): m._round(q.pos, Skirmish.Man.KEEP, dt)

# ---------------- the nest's gun ----------------
func sends(m: Skirmish.Man) -> void: say(["gun", m.e.nid]); _sent(m)
func _sent(m: Skirmish.Man) -> void:
	runner = m.e; run_t = 0.0
	if mine(m): m.take_gun(Vector2(Assault.NEST.x, Assault.NEST.z))
func runs(m: Skirmish.Man) -> bool: return m.e == runner and not m.nest
func nested(m: Skirmish.Man) -> void:
	runner = null
	if not c.applying: say(["nest", m.e.nid])

# ---------------- the two airmen ----------------
## one of us is with them: they come along from now on, by the host's word
func frees() -> bool:
	if off() or not c.live: return false
	if leads: say(["free"]); return true
	if c.clock - _free_t > FREE_T: _free_t = c.clock; c.ask("free")
	return false
## whom they follow: the host, or while he is down the first of us who is up; whom the medic goes to: whoever has least left
func led() -> Player:
	if off():
		for q: Friend in c.pals.values(): if q.up(): return q.stand
	return c.you
func worst(m: Skirmish.Man) -> Player:
	var best: Player = null; var b := Mates.AID_AT
	for s: int in ups():
		var p := c.one(s); var k: float = p.hp / p.max_hp if s == me else c.pals[s].hp
		if k <= b and m.p2().distance_to(Vector2(p.pos.x, p.pos.z)) <= 30.0: b = k; best = p
	return best
## how much he has left, of the whole of it
func part_of(p: Player) -> float:
	for q: Friend in c.pals.values(): if q.stand == p: return q.hp if q.up() else 0.0
	return p.hp / p.max_hp
## a dressing put on a friend; true: it was not you
func heals(p: Player) -> bool:
	for s: int in c.pals: if c.pals[s].stand == p: say(["heal"], s); return true
	return false
## one of the two is struck by a man thought for here: the host's copy has it to say what comes of it
func mate_struck(role: int, dmg: float) -> bool:
	if leads or not c.live: return false
	say(["mate", role, dmg], 0); return true
func show_mate(m: Mates.Pal, dt: float) -> void:
	var q: Dictionary = _mate[m.role]; var e := m.e
	if q.is_empty(): m.step(dt) if m.st == "wait" else m.tell(); return
	m.shown = true; m.t += dt; m.lost += dt; m.wait = 0.0; m.mark_t -= dt; var was := e.pos; var g: Vector3 = q.at + q.vel * minf(c.clock - float(q.t), 0.25); var k := 1.0 - exp(-dt * 10.0)
	e.pos = g if e.pos.distance_squared_to(g) > 16.0 else e.pos.lerp(g, k); e.yaw = lerp_angle(e.yaw, float(q.yaw), k); m.vel = (e.pos - was) / maxf(dt, 0.001)
	if m.st == "wait": m.rig.knee = true; m.rig.aims = false; return
	if m.mark_t <= 0.0:
		var h := of(int(q.foe)) if int(q.foe) > 0 else null; m.foe = h; m.sees = h != null
		if h != null: m.at = h.e.pos; m.lost = 0.0; f.mates.marked[h.e] = Mates.TELL
	if m.foe is Skirmish.Man and (m.foe as Skirmish.Man).e == null: m.foe = null; m.sees = false; m.left = 0      # (whom he was at has fallen)
	_fires(m, dt); m.tell()
func _tell_mates(dt: float) -> void:
	_mate_t -= dt
	if _mate_t > 0.0 or f.mates == null or f.mates.men.is_empty(): return
	_mate_t = MATE_T; var l := f.mates.men; var b := PackedByteArray([0]); b.resize(2 + PER * l.size()); b.encode_u8(1, clampi(ceili(f.mates.aid_cd), 0, 255))
	for i in l.size():
		var m := l[i]; var k := 2 + i * PER; var w := "aid+" if m.st == "aid" and m.aid_t >= 0.0 else _word(m); Friend.put_at(b, k, m.e.pos); b.encode_u8(k + 6, roundi(fposmod(m.e.yaw, TAU) / TAU * 256.0) & 255); b.encode_u8(k + 7, STATES.find(w) + 1)
		b.encode_u16(k + 8, clampi((m.foe as Skirmish.Man).e.nid, 0, 65535) if m.sees and m.foe is Skirmish.Man and (m.foe as Skirmish.Man).e != null else 0); var g := m.rig.mag_t >= 0.0
		if g and not m.mags: say(["mag", no(m)])
		m.mags = g
	Coop.toss(Coop.PART, b)
func _hear_mates(b: PackedByteArray) -> void:
	if f.mates == null or b.size() < 5 + PER * f.mates.men.size(): return
	f.mates.aid_cd = b.decode_u8(4)
	for i in f.mates.men.size():
		var m: Mates.Pal = f.mates.men[i]; var k := 5 + i * PER; var q: Dictionary = _mate[i]; var p := Friend.at(b, k); var dt: float = c.clock - float(q.get("t", -9.0)); q.vel = ((p - q.at) / dt).limit_length(9.0) if dt > 0.02 and dt < 0.6 else Vector3.ZERO
		q.at = p; q.yaw = b.decode_u8(k + 6) / 256.0 * TAU; q.foe = b.decode_u16(k + 8); q.t = c.clock; var w: String = STATES[clampi(b.decode_u8(k + 7) - 1, 0, STATES.size() - 1)]
		if w.begins_with("aid"): m.aid_t = 0.0 if w == "aid+" else -1.0; w = "aid"
		if f.mates.with_you() or w in ["wait", "down"]: _goes_on(m, w)

# ---------------- the goals ----------------
## as much longer as there is more to do for each of us (so many times as many men with so many times the health, among so many of us:
## 1.13 with two, 1.33 with three, 1.56 with four). With four and the four minutes one has alone the magazines went up before anybody
## had come to a charge
func longer() -> float: return float(c.more) * float(c.more) / float(c.n)
## (the host's) the magazines' clock has run out: all of us go down with them, each with his ten seconds; a minute more for the first who is
## up again
func blow() -> void:
	if leads and not broke: broke = true; say(["breach"]); f._blow()
func risen(_seat: int) -> void:
	if leads: f.revived(broke); broke = false
func asked(_from: int, what: String) -> void:
	if what == "free" and f.mates != null and f.mates.state == "wait": say(["free"]); f.mates.set_free()
## you have given up: what you were at let go of
func out() -> void:
	if f.work: f._rest()
func done(k: int) -> void: say(["done", k])
func radar() -> void: say(["radar"])
func phase(n: int) -> void: say(["phase", n])
## a charge, the plate, the flag: how far it is with your hands on it (whoever is further has it); and done with
func works(what: String, n: int, k: float) -> void:
	if c.clock - _work_t >= WORK_T: _work_t = c.clock; say(["work", what, n, k])
func worked(what: String, n: int) -> void: say(["worked", what, n])
func _tell_clock(dt: float) -> void:
	_clock_t -= dt
	if _clock_t > 0.0: return
	_clock_t = CLOCK_T; var b := PackedByteArray([1]); b.resize(12); b.encode_float(1, f.clock); b.encode_float(5, f.held); b.encode_u8(9, clampi(f.lull, 0, 255)); b.encode_u8(10, (1 if f.away else 0) | (2 if f.runs else 0)); b.encode_u8(11, f.at); Coop.toss(Coop.PART, b)
func _hear_clock(b: PackedByteArray) -> void:
	if b.size() < 15 or b.decode_u8(14) != f.at: return      # (of the goal before, or after)
	var k := b.decode_float(4); var h := b.decode_float(8)
	if is_finite(k) and absf(k - f.clock) > 0.25: f.clock = clampf(k, 0.0, 999.0)
	if is_finite(h): f.held = clampf(h, 0.0, Assault.HOLD_T)
	f.lull = b.decode_u8(12); var q := b.decode_u8(13); f.away = q & 1 != 0; f.runs = q & 2 != 0

# ---------------- each frame; what is told ----------------
func step(dt: float) -> void:
	if f == null or c.ended: return
	if not _counted: _counted = true; f.ring0 = maxi(1, f.left(["ring_l", "ring_r", "inside"]))
	if runner != null:
		run_t += dt
		if run_t > GUN_T or not runner.alive: runner = null
	if leads: _look(); _tell_mates(dt); _tell_clock(dt)
func bytes(from: int, b: PackedByteArray) -> void:
	if f == null or leads or from != 0 or b.size() < 5: return
	if b[3] == 0: _hear_mates(b)
	elif b[3] == 1: _hear_clock(b)
func word(from: int, what: String, l: Array) -> void:
	if f == null: return
	match what:
		"wake", "back":
			var s := _sq(str(l[0]))
			if s == null: return
			c.applying = true
			if what == "wake": s.wake(l[1], float(l[2]))
			elif from == 0 and s.next != null: s.fall_back()
			c.applying = false
		"bark", "burst", "nade", "mag", "spot", "pin", "nest":
			var m := _told(of(int(l[0])))
			if m != null: _of_him(from, what, m, l)
		"work": _works(str(l[0]), int(l[1]), clampf(float(l[2]), 0.0, 0.99))
		"worked": f.worked(str(l[0]), int(l[1]))
		"heal": f.mates.dressed()
		"mate": if leads and f.mates != null and f.mates.men.size() > int(l[0]) and int(l[0]) >= 0: f.mates.men[int(l[0])].mate_hurt(clampf(float(l[1]), 0.0, 200.0))
	if from != 0 or leads: return
	match what:
		"gun":
			var m := _told(of(int(l[0])))
			if m != null: _sent(m)
		"fly":
			var s := _sq(str(l[2]))
			if s == null: return
			for i in clampi(int(l[3]), 0, 4): f._fly(l[0], float(l[1]), s, 0, float(l[4]), TRAIL * i)
			f.come()
		"free": if f.mates != null: f.mates.set_free()
		"radar": f._radar_on()
		"phase":
			if f.chief != null: f._part(clampi(int(l[0]), 1, 3))
			else: f.phase = clampi(int(l[0]), 1, 3)
		"done": while f.at <= int(l[0]) and f.out_t < 0.0: f._next(f.at, 0)
		"breach": f._blow()
func _of_him(from: int, what: String, m: Skirmish.Man, l: Array) -> void:
	var e := m.e
	match what:
		"bark": c.applying = true; sk.bark(m, str(l[1]).left(30), clampf(float(l[2]), 0.5, 4.0), bool(l[3])); c.applying = false
		"burst":
			if not m.us and mine(m): return
			var q := int(l[2]); m.left = clampi(int(l[1]), 0, 40); m.gap = 0.0; m.at = l[3]; m.foe = null if q == NOBODY else c.one(from) if q == 0 else _told(of(q)); m.sees = m.foe != null; m.mark_t = MARK_T
		"nade": m.nades -= 1; sk.proj.egrenade(l[1], l[2], "nade")
		"mag": m.rig.reload()
		"spot":
			sk.covers.leave(m); var a := int(l[1]); var b := int(l[2]); var n := sk.covers.at.size(); m.spot = a if a < n else -1; m.to_spot = b if b < n else -1; m.how = int(l[3])
			for i: int in [m.spot, m.to_spot]: if i >= 0: sk.covers.take(i, m)
		"pin": if mine(m) and m.st != "guard": m.pinned()
		"nest": c.applying = true; m.gun_at = Vector2(Assault.NEST.x, Assault.NEST.z); m.mans(); f._passed_on(); c.applying = false
func _works(what: String, n: int, k: float) -> void:
	match what:
		"charge": if n >= 0 and n < f.charges.size(): f.charges[n].k = maxf(f.charges[n].k, k)
		"nest": f.broke = maxf(f.broke, k)
		"flag": f.flag_up = maxf(f.flag_up, k)
