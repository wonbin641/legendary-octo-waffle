class_name CrewRaid
extends CrewPart
## 최종장1's raid in 협동 (1.114.0): each of us at a Vulcan of the ridge, the sky full of as many times as many. What comes is no
## Foe but AirRaid's own list, so its number, its blows and its places are kept alike here, as Crew does it for the others:
##
##   sky    the host's copy sends them, says what each goes for and which way it turns next, and tells a few times a second where
##          they are; the others fly the same moves for themselves and are drawn over to there
##   hits   dealt at once where they are dealt and told ten times a second; what is dead on one copy is dead on all
##   base   what gets through is seen by everybody on his own copy, and strikes him if he is where it comes down; what it costs the
##          base only the host's says: what it costs alone, divided by how much more of them there is to shoot down (as many times as many,
##          with as many times the health). The base fallen, all of us are down, each with his ten seconds; the first up holds it
##          again
##   guns   the first place is the host's; the others have those he bought and put no man to, then such as are lent for the raid,
##          then a hired man's (who waits beside them). Whoever sits at one runs it on his copy: its way, its belt, its heat, its fire;
##          idle ones and the men's are the host's. A friend's rounds are only seen here: they meet what they meet on his copy
##   shop   guns are bought and men hired by the host alone

const PER := 12                  # bytes of one that flies, in a packet of places
const PACK := 90
const GUN := 12                  # ...and of a gun
const PLACE_T := 0.1             # s between two words on where they are: half of them each time
const GUN_T := 0.1; const TALLY_T := 0.4; const COUNT_T := 2.0; const BLOW_T := 0.1; const MEN_T := 0.5
const LATE := 0.35               # one that has struck by the host's word gets there here within so long
const LAG := 0.05                # how old such a word is, about
const JUMP := 50.0               # farther off than this it is put there
const FIT := 8.0                 # steps to the metre
const HOLD := 45.0               # what the base holds with again (as alone)
const APART := 3.0               # s between two big ones that come where alone one does
const STATES := ["come", "dive", "over", "pass", "turn", "run", "out", "leave", "round", "fly", "hang", "down", "set"]
const HEAVY := ["an2", "s9"]

var raid: AirRaid; var ab: Airbase; var me := 0; var leads := false; var many := 1.0
var share := {}; var kind := ""             # what each kind pays of what it pays alone; the kind of the one being shot at
var places := {}; var last := {}            # seat -> the gun that is his from the start; the one he sat at last
var _plan: Array = []                       # the raid's own, for one of us
var broke := false                          # the base lies fallen: nothing more is taken from it till one of us is up
var _blows := {}; var _ids := 0; var _beat := 0
var _place_t := 0.0; var _gun_t := 0.0; var _tally_t := 0.0; var _count_t := 0.0; var _blow_t := 0.0; var _men_t := 0.0
var _to := []; var _said := []              # each gun as its keeper has it: [yaw, pitch, how fast it turns, how old]; and as it was last told

func _init(crew: Crew) -> void:
	super(crew); ab = c.game.world.airbase; raid = ab.raid; me = c.me; leads = c.host; many = c.more
	for m: Mount in ab.posts: _to.push_back([0.0, 0.0, 0.0, 9.0]); _said.push_back([])
	_deal(); raid.co = self; _plan = raid.plan; raid.plan = _full(many)
	var was := _was(); var now := {}
	for w: Dictionary in raid.plan: for e: Array in w.list: now[e[1]] = int(now.get(e[1], 0)) + int(e[2])
	for k: String in now: share[k] = float(was[k]) / float(now[k])
	share["man"] = share.an2; share["msl"] = share.s9
	for k: String in raid.crowds: var q: RaidArt.Crowd = raid.crowds[k]; q.wide(ceili(q.cap * many))
	_spares(); raid.begin(c.game); c.game.goal = roundi(_alone() * many)
## (what 최종장2's night has of its own: CrewNight, 1.121.0)
func _was() -> Dictionary: return AirRaid.counts()
func _alone() -> int: return AirRaid.total()
func _full(k: float) -> Array: return grown(k)
func _spares() -> void: raid.hang_up("an2", ceili(3.0 * many)); raid.hang_up("s9", ceili(2.0 * many))
func _soldiers() -> int: return Battery.men()
func end() -> void:
	if raid != null and raid.co == self: raid.co = null; raid.plan = _plan
	raid = null; ab = null; super()
func crowds() -> bool: return true
func say(l: Array, to := 255) -> void:
	if c != null and c.live: super(l, to)

## the five waves with `k` times as many, to the one: the big ones so many times each, the 샛별-4 one as ever, and the small ones as many
## as are then wanting. They come in the same time, so much the closer together
static func grown(k: float) -> Array:
	var out: Array = AirRaid.WAVES.duplicate(true); var due := roundi(AirRaid.total() * k); var over := {"an2": 0.0, "s9": 0.0}; var small := 0
	for w: Dictionary in out:
		for e: Array in w.list:
			if e[1] in HEAVY: over[e[1]] += int(e[2]) * k; var n := roundi(over[e[1]]); over[e[1]] -= n; due -= n; _more(e, n)
			elif e[1] == "s4": due -= int(e[2])
			else: small += int(e[2])
	var each := float(due) / small; var left := 0.0
	for w: Dictionary in out:
		for e: Array in w.list:
			if not e[1] in HEAVY and e[1] != "s4": left += int(e[2]) * each; var n := roundi(left); left -= n; _more(e, n)
	return out
static func _more(e: Array, n: int) -> void:
	var was := int(e[2]); e[2] = n
	if n < 2 or n == was: return
	if was > 1: e[3] = float(e[3]) * was / n
	else: e[3] = APART if e[1] in HEAVY else 1.2; e[5] = maxf(float(e[5]), 60.0)

# ---------------- whose gun is whose ----------------
func _deal() -> void:
	var got: Array = Battery.guns().duplicate(); got.sort(); var manned: Array = got.slice(0, Battery.men()); var l: Array = got.slice(Battery.men())
	for i in range(1, Battery.most() + 1):
		if not got.has(i): l.push_back(i)
	manned.reverse(); l.append_array(manned)
	for s: int in c.used: places[s] = 0 if s == 0 else int(l.pop_front())
	last = places.duplicate()
## (Flak.reset) a place that is one of ours from the start, bought or not; and yours
func ours(i: int) -> bool: return places.values().has(i)
func place() -> int: return int(places[me])
## you have sat down at m: the man in it, if there is one, goes elsewhere (Flak.sit)
func sat(m: Mount) -> void:
	last[me] = m.i
	if leads: _make_way(m)
## you let go of a gun: so it stands now
func left(m: Mount) -> void: say(["put", m.i, m.belt, m.reload_t, m.heat, m.hot, m.yaw, m.pitch])
## E at a gun that is not to be had
func taken(m: Mount) -> bool:
	var why := "%s 앉아 있습니다" % Races.josa(c.name_of(m.by), "이가") if m.by >= 0 else "발칸은 방장만 살 수 있습니다" if not m.owned and not leads else ""
	if why == "": return false
	c.game.say_hint(why, 1.8); Snd.play("empty"); return true

## (the host's) a man gives up his seat: to a gun nobody has, or to stand by till there is one
func _make_way(m: Mount) -> void:
	var g := m.man
	if g == null: return
	m.man = null; var to := _spare()
	if to != null: g.send(to)
	else: _stand(g, m); say(["stand", g.no, m.i])
func _spare() -> Mount:
	for m: Mount in ab.posts:
		if m.owned and m.man == null and m.by < 0 and not last.values().has(m.i): return m
	return null
func _stand(g: Gunner, m: Mount) -> void:
	if m.man == g: m.man = null
	g.gun = null; g.drop(); g.path = [m.at + Vector3(2.1 if m.at.x <= 0.0 else -2.1, 0, 3.1)]; g.go("off" if g.state == "sit" else "run")
## one who waits, or was hired and found every gun taken, has a gun again: one of us is gone, or sits elsewhere
func _men(dt: float) -> void:
	_men_t -= dt
	if _men_t > 0.0: return
	_men_t = MEN_T; var to := _spare()
	if to == null: return
	for g in raid.seat.men:
		if g.gun == null: g.send(to); return
	if raid.seat.men.size() < _soldiers(): raid.seat.hire(to)
func sent(g: Gunner) -> void:
	if leads: say(["sent", g.no, g.gun.i])

## who sits where, and whose copy each gun is run by
func _guns(dt: float) -> void:
	var his := {}; var s := raid.seat
	for f: Friend in c.pals.values():
		var i := f.mount - Crew.AT_GUN
		if f.out(): last.erase(f.seat)
		elif f.heard and f.flags & Friend.SEAT != 0 and i >= 0 and i < ab.posts.size():
			last[f.seat] = i
			if not his.has(i) or f.seat < his[i].seat: his[i] = f
	for m: Mount in ab.posts:
		var f: Friend = his.get(m.i); var you := s.on and m == s.gun
		if you and f != null and f.seat < me and c.live: s.off(); you = false; c.game.say_hint("%s 먼저 앉았습니다" % Races.josa(f.name, "이가"), 1.8)   # (two at one in the same moment)
		m.by = f.seat if f != null and not you else -1; var led := m.by >= 0 or (not leads and not you)
		if led != m.led: m.led = led; m.fire = false; _to[m.i] = [m.yaw, m.pitch, 0.0, 9.0]
		if m.by >= 0 and leads: _make_way(m)
		if not m.led: continue
		var q: Array = _to[m.i]; q[3] += dt; var k := 1.0 - exp(-dt * 14.0)
		if q[3] > 0.6: m.fire = false
		m.yaw = wrapf(lerp_angle(m.yaw, q[0] + q[2] * minf(q[3], 0.15), k), -PI, PI); m.pitch = lerpf(m.pitch, q[1], k)
## ...and how those run here stand
func _tell_guns(dt: float) -> void:
	_gun_t -= dt
	if _gun_t > 0.0: return
	_gun_t = GUN_T; var b := PackedByteArray([1])
	for m: Mount in ab.posts:
		if m.led or not m.owned: continue
		var now := [snappedf(m.yaw, 0.001), snappedf(m.pitch, 0.001), m.belt, m.reload_t > 0.0, m.hot, m.firing]; var was: Array = _said[m.i]
		if not was.is_empty() and was[0] == now and c.clock - float(was[1]) < 1.0: continue
		_said[m.i] = [now, c.clock]; var k := b.size(); b.resize(k + GUN); b.encode_u8(k, m.i); b.encode_u8(k + 1, (1 if m.firing else 0) | (2 if m.hot else 0) | (4 if m.reload_t > 0.0 else 0))
		b.encode_s16(k + 2, roundi(m.yaw * 10000.0)); b.encode_s16(k + 4, roundi(m.pitch * 10000.0)); b.encode_u16(k + 6, clampi(m.belt, 0, 65535)); b.encode_u16(k + 8, clampi(roundi(m.reload_t * 1000.0), 0, 65535)); b.encode_u8(k + 10, roundi(clampf(m.heat, 0.0, 1.0) * 255.0)); b.encode_u8(k + 11, 0)
	if b.size() > 1: Coop.toss(Coop.PART, b)
func _hear_guns(from: int, b: PackedByteArray, i: int) -> void:
	while i + GUN <= b.size():
		var n := b.decode_u8(i)
		if n < ab.posts.size():
			var m: Mount = ab.posts[n]
			if m.led and (from == m.by or (m.by < 0 and from == 0)):
				var f := b.decode_u8(i + 1); var y := b.decode_s16(i + 2) / 10000.0; var q: Array = _to[n]; var t := float(q[3])
				_to[n] = [y, b.decode_s16(i + 4) / 10000.0, clampf(angle_difference(q[0], y) / t, -Flak.SLEW, Flak.SLEW) if t > 0.03 and t < 0.5 else 0.0, 0.0]
				m.fire = f & 1 != 0; _as_told(m, b.decode_u16(i + 6), b.decode_u16(i + 8) / 1000.0 if f & 4 != 0 else 0.0, b.decode_u8(i + 10) / 255.0, f & 2 != 0)
		i += GUN
func _as_told(m: Mount, belt: int, wait: float, heat: float, hot: bool) -> void:
	m.heat = heat; m.hot = hot
	if wait <= 0.0 and m.reload_t > 0.0: m.reload_t = 0.001; return   # (its belt is in there: so it is here at the next step, and says so)
	m.reload_t = wait; m.belt = belt

# ---------------- each frame ----------------
func step(dt: float) -> void:
	if raid == null: return
	_guns(dt); _tell_guns(dt); _blow_t -= dt
	if _blow_t <= 0.0: _blow_t = BLOW_T; _tell_blows()
	if leads: _tell_places(dt); _tally(dt); _men(dt)

## (the others') the waves' clock, put right by the host's tally
func clock(dt: float) -> void:
	if c.game.ended or raid.over or not c.live: return
	raid.wt += dt * tempo(); raid._named()
	if raid.rest > 0.0:
		raid.rest += dt * raid.eager()
		if raid.rest > 1.0: raid._breather()
## how fast the waves come: as fast as alone with as many loaded guns as there are of us on our feet
func tempo() -> float:
	var up := 0 if c.fell or c.gone else 1; var ready := 0; var k: float = AirRaid.SLACK[0]
	for f: Friend in c.pals.values(): if f.up(): up += 1
	for m: Mount in ab.posts:
		if not m.owned or m.reload_t > 0.0 or m.belt <= 0: continue
		if m.man == null: ready += 1
		else: k = AirRaid.SLACK[1]
	return maxf(k, lerpf(AirRaid.SLACK[0], 1.0, minf(1.0, float(ready) / maxi(1, up))))
func _tally(dt: float) -> void:
	_tally_t -= dt; _count_t -= dt; var r := raid
	if _tally_t <= 0.0: _tally_t = TALLY_T; say(["t", r.wave, r.wt, r.rest, r.guard, r.passed, r.sent, r.crew_t])
	if _count_t <= 0.0: _count_t = COUNT_T; say(["ids", PackedInt32Array(r.list.filter(func(f: AirRaid.Flyer) -> bool: return f.live).map(func(f: AirRaid.Flyer) -> int: return f.id))])

# ---------------- whom they go for ----------------
## one of us who is up, by chance; and his eye
func pick() -> int:
	var l: Array = [] if c.fell or c.gone else [me]
	for f: Friend in c.pals.values(): if f.up(): l.push_back(f.seat)
	return l[raid.R.randi() % l.size()] if not l.is_empty() else me
func eye(s: int) -> Vector3:
	if s == me: return raid.seat.you()
	var f: Friend = c.pals.get(s)
	return f.eye() if f != null and f.heard else (ab.posts[int(places.get(s, 0))] as Mount).eye()

# ---------------- those that come, and where they go ----------------
func of(id: int) -> AirRaid.Flyer:
	for f in raid.list: if f.id == id: return f
	return null
func _no(goal) -> int:
	for i in ab.assets.size(): if is_same(ab.assets[i], goal): return i
	return -1
func _goal(i: int): return ab.assets[i] if i >= 0 and i < ab.assets.size() else null
## one just sent (AirRaid.send), or out of the aircraft `by`: its number, its health, and told
func born(f: AirRaid.Flyer, by: AirRaid.Flyer = null) -> void:
	_ids += 1; f.id = _ids
	if f.kind != "msl": f.hp *= many; f.top = f.hp
	if f.kind == "an2": f.you = pick()
	say(_what(f, by.id if by != null else 0))
func _what(f: AirRaid.Flyer, by: int) -> Array: return ["new", f.id, f.kind, f.at, f.vel, f.alt, f.ph, f.side, f.state, f.n, _no(f.goal), f.goal_at, f.at_you, f.you, f.hp, by]
func _new(l: Array) -> void:
	var k := str(l[1])
	if not raid.table().has(k) or of(int(l[0])) != null: return
	var K: Dictionary = raid.table()[k]; var by := of(int(l[14])); var f: AirRaid.Flyer
	if k == "msl": f = raid.missile(by)
	else: f = AirRaid.Flyer.new(); f.kind = k; f.K = K; f.r = K.r; f.heavy = K.get("heavy", false); f.weight = 1.0 if f.heavy else 0.0; f.counts = k != "man"; f.top = float(K.hp) * many
	f.id = int(l[0]); f.at = l[2]; f.vel = l[3]; f.alt = float(l[4]); f.ph = float(l[5]); f.side = float(l[6]); f.n = int(l[8]); f.goal = _goal(int(l[9])); f.goal_at = l[10]; f.at_you = bool(l[11]); f.you = int(l[12]); f.hp = float(l[13]); f.b = AirRaid.facing(f.vel); f.go(str(l[7]))
	if f.heavy: f.rig = raid._take(k)
	raid.list.push_back(f)
	if f.counts: raid.sent += 1
	if k == "man":
		f.b = Basis(Vector3.UP, f.ph)
		if by != null: by.n -= 1
		raid._jumped()
	elif k == "msl": raid._loosed(f)
## (the host's) it goes for something else now; a big one has come to the end of its way and takes the next
func turned(f: AirRaid.Flyer) -> void: say(["turn", f.id, _no(f.goal), f.goal_at, f.at_you, f.you])
func way(f: AirRaid.Flyer) -> void:
	if f.kind == "an2": f.you = pick()
	say(["way", f.id, f.state, f.side, f.goal_at, f.n, f.you])

func _tell_places(dt: float) -> void:
	_place_t -= dt
	if _place_t > 0.0: return
	_place_t = PLACE_T; _beat += 1; var b := PackedByteArray([0]); var n := 0
	for f in raid.list:
		if not f.live or (f.id + _beat) % 2 == 0: continue
		var k := b.size(); b.resize(k + PER); b.encode_u16(k, f.id & 0xffff)
		for j in 3: b.encode_s16(k + 2 + j * 2, clampi(roundi(f.at[j] * FIT), -32767, 32767)); b.encode_s8(k + 8 + j, clampi(roundi(f.vel[j]), -127, 127))
		b.encode_u8(k + 11, STATES.find(f.state) + 1); n += 1
		if n == PACK: Coop.toss(Coop.PART, b); b = PackedByteArray([0]); n = 0
	if n > 0: Coop.toss(Coop.PART, b)
func _hear_places(b: PackedByteArray, i: int) -> void:
	var by := {}
	for f in raid.list: by[f.id & 0xffff] = f
	while i + PER <= b.size():
		var f: AirRaid.Flyer = by.get(b.decode_u16(i)); var st := b.decode_u8(i + 11) - 1
		if f != null and f.live and f.due <= 0.0:
			var v := Vector3(b.decode_s8(i + 8), b.decode_s8(i + 9), b.decode_s8(i + 10)); var d := Vector3(b.decode_s16(i + 2), b.decode_s16(i + 4), b.decode_s16(i + 6)) / FIT + v * LAG - f.at; f.missed = 0
			if d.length() > JUMP: f.at += d; f.vel = v; f.off = Vector3.ZERO
			else: f.off = d
			if st >= 0 and st < STATES.size():
				var s: String = STATES[st]
				if s == f.state: f.told = ""
				elif f.told == s: f.go(s); f.told = ""   # (twice running: it is behind, or ahead, by more than the way of the word)
				else: f.told = s
		i += PER
func bytes(from: int, b: PackedByteArray) -> void:
	if raid == null or b.size() < 5: return
	if b[3] == 1: _hear_guns(from, b, 4)
	elif from == 0 and not leads: _hear_places(b, 4)
## (AirRaid.update) one of them has made its step
func after(f: AirRaid.Flyer, dt: float) -> void:
	if leads or not f.live: return
	if f.off != Vector3.ZERO: var k := 1.0 - exp(-dt * 4.0); f.at += f.off * k; f.off -= f.off * k
	if f.due > 0.0:
		f.due -= dt
		if f.due <= 0.0: f.at = f.due_at; raid._landed(f); raid._put_back(f)

# ---------------- what gets through ----------------
## (AirRaid._landed) it has struck: there too, within a moment
func landed(f: AirRaid.Flyer) -> void:
	if leads: say(["in", f.id, f.at])
func cost(p: Vector3, asset: float) -> void:
	say(["cost", raid.guard, p, asset])
	if raid.guard <= 0.0 and not broke and not c.game.ended: broke = true; say(["breach"]); c.game.over("breach")
func risen(_seat: int) -> void:
	if not leads or not broke: return
	broke = false; raid.guard = maxf(raid.guard, HOLD); say(["hold", raid.guard])
## you have used a coin: your own gun cold and with a full belt, and what was about to strike you thrown off
func again() -> void:
	var m := raid.seat.gun; var p: Vector3 = raid.player.pos
	if m.by < 0: m.fill(); say(["full", m.i])
	raid.shove(p); say(["shove", p])
## you have given up: out of the seat, for you look on from now
func out() -> void:
	last.erase(me); var s := raid.seat
	if not s.on: return
	left(s.gun); s.on = false; s.player.seat = null; s.zoom = 0.0; s.lead_on = null; s.on_it = false; c.lay = s.gun.at + Vector3(0, 0, Flak.BACK)
func gone(s: int) -> void: last.erase(s)
func won() -> void: raid.over = true

# ---------------- blows ----------------
## one of yours, or of a man's at the gun `by` (AirRaid.hit)
func hit(f: AirRaid.Flyer, dmg: float, p: Vector3, by: int) -> bool:
	kind = f.kind
	if c.applying or not c.live or not f.live or f.id == 0: return raid._hit(f, dmg, p, by)
	var b: Array = _blows.get(f.id, [0.0, p, by]); b[0] += dmg; b[1] = p; b[2] = by; var r := raid._hit(f, dmg, p, by); c.stats.hits += 1
	if r: _blows.erase(f.id); say(["hit", f.id, b[0], p, by, true])
	else: _blows[f.id] = b
	return r
func _tell_blows() -> void:
	for id: int in _blows: var b: Array = _blows[id]; say(["hit", id, b[0], b[1], b[2], false])
	_blows.clear()
func _struck(from: int, l: Array) -> void:
	var f := of(int(l[0]))
	if f == null or not f.live: return
	kind = f.kind; c.applying = true; c.who = from
	if bool(l[4]): f.hp = minf(f.hp, 1.0)
	raid._hit(f, maxf(float(l[1]), 0.0) if not bool(l[4]) else 1.0, l[2], int(l[3])); c.applying = false; c.who = -1
## of what it pays alone: so much that all of them together pay what the hundred would have (Crew.pay's way with the hundreds)
func pay(v: int) -> int:
	if not c.host: return 0
	c.acc += v * float(share.get(kind, 1.0)); var q := int((c.acc + 0.001) / 100.0) * 100; c.acc -= q; return q

# ---------------- the Singung ----------------
func call_crew(f: AirRaid.Flyer) -> void:
	if f == null: return
	if leads: _call(f, me)
	else: c.ask("crew:%d" % f.id)
func _call(f: AirRaid.Flyer, _s: int) -> void: say(["crew", f.id]); raid.crew_at(f)
func asked(from: int, what: String) -> void:
	var a := what.split(":"); var f := of(int(a[1])) if a.size() > 1 else null
	if f == null: return
	match a[0]:
		"crew":
			if f.live and f.heavy and raid.crew_t <= 0.0 and raid.crew_on == null and raid.shot == null: _call(f, from)
		"again": say(_what(f, 0), from)

# ---------------- told ----------------
func word(from: int, what: String, l: Array) -> void:
	if raid == null: return
	match what:
		"hit": _struck(from, l); return
		"shove": raid.shove(l[0]); return
		"full", "put":
			var m: Mount = ab.posts[clampi(int(l[0]), 0, ab.posts.size() - 1)]
			if raid.seat.on and m == raid.seat.gun: return
			if what == "full": m.fill()
			else: m.belt = clampi(int(l[1]), 0, Flak.BELT); m.reload_t = clampf(float(l[2]), 0.0, Flak.RELOAD); m.heat = clampf(float(l[3]), 0.0, 1.0); m.hot = bool(l[4]); m.yaw = float(l[5]); m.pitch = float(l[6]); m.fire = false; _to[m.i] = [m.yaw, m.pitch, 0.0, 0.0]
			return
	if from != 0 or leads: return
	match what:
		"new": _new(l)
		"turn", "way", "in", "left": _goes(what, l)
		"cost": raid.lose(float(l[0]), l[1], float(l[2]))
		"breach": c.game.over("breach")
		"hold": raid.guard = float(l[0])
		"wave": raid.wave = clampi(int(l[0]), 0, raid.plan.size() - 1); raid.wt = 0.0; raid.rest = 0.0; raid._between()
		"t": _told(l)
		"ids": _here(l[0])
		"crew":
			var f := of(int(l[0]))
			if f != null and f.live: raid.crew_at(f)
		"fire":
			if raid.shot == null: raid.crew_on = of(int(l[0])); raid._fire_crew()
		"gun": var m: Mount = ab.posts[clampi(int(l[0]), 0, ab.posts.size() - 1)]; m.reset(); m.own(true, true); c.game.say_feed("방장이 %d번 발칸을 샀습니다" % m.n)
		"hire": raid.seat.hire(ab.posts[clampi(int(l[0]), 0, ab.posts.size() - 1)])
		"sent", "stand":
			var men := raid.seat.men; var i := int(l[0]); var m: Mount = ab.posts[clampi(int(l[1]), 0, ab.posts.size() - 1)]
			if i < 0 or i >= men.size(): return
			if what == "stand": _stand(men[i], m)
			elif men[i].gun != m: men[i].send(m)
func _goes(what: String, l: Array) -> void:
	var f := of(int(l[0]))
	if f == null or not f.live: return
	match what:
		"turn":
			f.goal = _goal(int(l[1])); f.goal_at = l[2]; f.at_you = bool(l[3]); f.you = int(l[4])
			if f.kind == "hexa": f.go("come")
		"way": f.side = float(l[2]); f.goal_at = l[3]; f.n = int(l[4]); f.you = int(l[5]); f.burst = 0.0 if str(l[1]) == "run" else f.burst; f.go(str(l[1]))
		"in": f.due = LATE; f.due_at = l[1]
		"left": raid._left(f)
func _told(l: Array) -> void:
	var r := raid; r.wave = clampi(int(l[0]), 0, r.plan.size() - 1); r.passed = int(l[4]); r.sent = int(l[5])
	if absf(r.wt - float(l[1])) > 0.3: r.wt = float(l[1])
	if absf(r.rest - float(l[2])) > 0.5 or float(l[2]) <= 0.0: r.rest = float(l[2])
	r.guard = float(l[3])
	if absf(r.crew_t - float(l[6])) > 1.0 and r.shot == null and r.crew_on == null: r.crew_t = maxf(0.01, float(l[6]))
## who there are, by the host's count: one that is no more is taken away; one that is wanting here is told again. (Both only when it is so twice)
var _want := {}
func _here(ids: PackedInt32Array) -> void:
	var had := {}
	for f in raid.list:
		if not f.live: continue
		had[f.id] = true
		if ids.has(f.id): f.missed = 0; continue
		f.missed += 1
		if f.missed >= 2 and f.due <= 0.0: f.live = false; f.gone = true; raid._put_back(f); c.stats.vanished += 1
	var want := {}
	for id in ids:
		if had.has(id): continue
		if _want.has(id): c.ask("again:%d" % id)
		else: want[id] = true
	_want = want

# ---------------- a friend in the seat ----------------
## his body at the gun he sits at, as a hired man's is (TrooperArt's seat, its two grips and what the feet stand on): he looks where he
## aims; fallen, he hangs forward in it
func seated(f: Friend, h: Hero, fallen: bool) -> void:
	var i := f.mount - Crew.AT_GUN
	if i < 0 or i >= ab.posts.size(): return
	var m: Mount = ab.posts[i]; var O := m.at + Vector3(0, 0.03, 0); var B := Basis(Vector3.UP, m.yaw + PI); var Y := Basis(Vector3.UP, m.yaw)
	h.at = O; h.yaw = m.yaw; h.pitch = -0.95 if fallen else clampf(f.pitch, -0.3, 1.2); h.vel = Vector3.ZERO; h.ground = true; h.crouch = 0.0; h.sprint = 0.0
	h.saddle = O + B * TrooperArt.SEAT; h.saddle_yaw = m.yaw; h.saddle_w = 0.1; h.irons.clear(); h.irons.append_array([O + B * TrooperArt.RESTS[0], O + B * TrooperArt.RESTS[1]])
	if fallen: return
	for j in 2: var sx := -1.0 if j == 0 else 1.0; h.grips[j] = [O + B * TrooperArt.GRIPS[j], Y * Vector3(-0.10 * sx, 0.06, -1.0), Y * Vector3(-sx, 0.0, -0.10), "vulcan", Vector3(0.7 * sx, -1.0, 0.2)]
