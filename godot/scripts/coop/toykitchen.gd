class_name CrewKitchen
extends CrewToys
## Stage 5-1's kitchen in 협동 (1.113.0), over what every toy has (CrewToys):
##   fruit           what comes apart does so by the blow that did it, on every copy; its other half is made by the copy that dealt it
##                   (Crew.born). Two halves stick together by the host's word
##   the saucers     what one lifts, and how far it is with it, by the copy that keeps it, which keeps what hangs in its light as well
##   the letters     all of them go for the same one of us, and the word they make is the word of the copy that keeps them
##   the king        full, he blows by his keeper's word; his lid flies up by it too. As many more must be broken, and as much more
##                   dealt him, as there are more of us
##   pepper          a cloud goes off by the copy whose fire lit it: there it harms toys, on the others only whoever of us stands in it

var _ufos := {}                  # a saucer of ours -> what it was last told to be at
var _word := ""                  # what was last told of the word being made
var _late: Array = []            # letters to go out at the frame's end (after the blow they are about)
var _seat := 0; var _seat_t := 0.0   # whom the letters go for (the host's to say), and when that is looked at again

func end() -> void: _ufos.clear(); _late.clear(); super()

# ---------------- more of them ----------------
## a letter is one of a kind, and a bird has its cup beside it: there are no more of those (others make up the number)
func room(e: Enemies.Foe, R: World.Rng) -> Vector3:
	match e.type:
		"hangul", "dipbird": return Vector3.INF
		"mugsaucer":   # parked: on what is under it
			var p := super(e, R)
			if not p.is_finite(): return p
			p.y = Phys.ground_at(p.x, p.y + 0.1, p.z, 0.5)
			return p if e.pos.y - p.y < 6.0 and Phys.collide_at(p.x, p.y + 0.05, p.z, e.R, e.H) == null else Vector3.INF
	return super(e, R)

# ---------------- what each is at ----------------
func minds(e: Enemies.Foe) -> void:
	super(e)
	if e.type == "fruit": e.k.wait = maxf(float(e.k.wait), HOLD)
	elif e.type == "gummy": e.k.hop_t = maxf(float(e.k.hop_t), clock(e) + HOLD)
func at(e: Enemies.Foe) -> String:
	var k := e.k
	match e.type:
		"fruit", "gummy", "pepper": return "a" if KitchenFoes.up(e) else "-"
		"icepenguin": return ("a" if KitchenFoes.up(e) else "-") + str(k.mode).left(1)
		"panegg": return ("a" if KitchenFoes.up(e) else "-") + ("p" if bool(k.pan) else "b")
		"mugsaucer": return str(k.st)
	return ""
func fix(e: Enemies.Foe, w: String) -> void:
	var k := e.k
	if k.has("held") or k.has("fall"): return
	if e.type == "mugsaucer": _saucer(e, w); return
	if e.type == "panegg" and w.ends_with("b") and bool(k.pan): KkPanegg._let_go(e)
	if e.type == "icepenguin":
		if w.ends_with("d") and str(k.mode) != "down": k.mode = "down"
		elif w.ends_with("r") and str(k.mode) == "perch": k.mode = "run"; k.run = 0.0
	if w.begins_with("a") and not KitchenFoes.up(e) and float(k.stun) <= 0.0:   # it has leapt
		KitchenFoes.leap(e, Vector3(e.to_v.x, maxf(e.to_v.y, 2.5), e.to_v.z)); k.sq_v = 4.0
		if e.type == "icepenguin": k.hit1 = false; k.lie_to = 1.0
func _saucer(e: Enemies.Foe, w: String) -> void:
	var k := e.k
	match w:
		"rack": if str(k.st) in ["up", "fly"]: k.st = "rack"
		"up": if str(k.st) == "rack": k.st = "up"; k.up_t = 0.0; LivingFx.sfx_near("toy_k_ufo_up", e.pos, 0.8)
		"fly":
			if str(k.st) in ["rack", "up"]: k.st = "fly"
			elif str(k.st) == "lift": KkMugsaucer._free_cargo(e, Vector3(0.0, -3.0, 0.0) if str(k.lph) == "over" else Vector3.ZERO); KkMugsaucer._back(e)
		"spin": KkMugsaucer._soak(e, Vector3(e.to_v.x, 0.0, e.to_v.z) if e.to_v.length() > 0.3 else Vector3.FORWARD)
func busy(e: Enemies.Foe) -> bool: return e.type == "mugsaucer" and str(e.k.st) in ["lift", "spin"]
## what hangs in a saucer's light goes with it, and the letters all go for the one of us they are nearest to
func whom(e: Enemies.Foe) -> int:
	if e.type == "hangul": return _seat
	if not e.k.has("wanted"): return -1
	for o: Enemies.Foe in c.en.list:
		if o.type == "mugsaucer" and int(o.k.id) == int(e.k.wanted): return o.whom
	return -1
func _letters(dt: float) -> void:
	_seat_t -= dt
	if _seat_t > 0.0 or KkHangul.by.is_empty(): return
	_seat_t = 0.5; var mid := Vector3.ZERO
	for ch: String in KkHangul.by: mid += (KkHangul.by[ch] as Enemies.Foe).pos
	if KkHangul.word.is_empty() or not stands(_seat): _seat = near(mid / KkHangul.by.size(), _seat)

# ---------------- a move by a door of its own ----------------
func enter(e: Enemies.Foe, verb: String) -> bool:
	if e.type == "pepper" and verb == "itch" and str(e.k.verb) == "pour": KitchenHaze.pepper(e.k.aim, KkPepper.SHAKE.r)   # (what it pours is out there already, and here in the next moment)
	if e.type != "cooker": return false
	if verb == "rise": KkCooker._wake(tf, e); return str(e.k.verb) == "rise"
	if verb == "open": KkCooker._open(e); return true
	if str(e.k.mode) == "doze": KkCooker._wake(tf, e); LivingFoes.cancel(e)
	return false
func follow(e: Enemies.Foe, verb: String) -> void:
	if e.type != "cooker": return
	if str(e.k.mode) == "up" and verb != "rise": e.k.mode = "fight"
	if verb == "crouch" and int(e.k.tel) < 0: e.k.tel = LivingFx.telegraph((e.k.land as Vector3) + Vector3(0.0, 0.05, 0.0), KkCooker.STOMP.r, maxf(0.05, float(e.k.strike) - KitchenFoes.now()) + float(KkCooker.STOMP.air), "ring")

# ---------------- fruit ----------------
## one has come apart by a blow of ours (KkFruit._split): its place in the list of blows is before this, so it is said after. By
## two of us at once, or by one as another broke it whole: each has made its other half, and the host's copy lets the one too
## many go (_odd: whose, of which; _cut: come apart here by a blow told of, whose word is still to come)
var _odd := {}; var _cut := {}
func split(e: Enemies.Foe, hp: float) -> void:
	if c.applying: _cut[e.nid] = true
	elif c.live: _late.push_back(["split", e.nid, hp])
## two halves stuck together, by the host's copy (KkFruit.room)
func joined(a: Enemies.Foe, b: Enemies.Foe) -> void: if c.live: say(["join", a.nid, b.nid])
func about(e: Enemies.Foe) -> Array:
	if e.type != "fruit": return []
	var mate := 0
	for o: Enemies.Foe in c.by.values(): if o != e and o.type == "fruit" and int(o.k.id) == int(e.k.get("mate", -1)): mate = o.nid   # (broken already in the frame it was cut in, as by the rest of a shotgun's shot, it is still told of)
	return [e.k.v, mate]
func made(e: Enemies.Foe, a: Array) -> void:
	e.lod = 0.0
	if e.type != "fruit" or a.size() < 2: return
	var hp := e.hp; e.k.home = e.pos; KkFruit._loose(e); KitchenFoes.leap(e, a[0]); e.max_hp = KkFruit.half_hp(); e.hp = hp; e.g.visible = true
	var o: Enemies.Foe = c.by.get(int(a[1])); var whose := "%d %d" % [e.nid / 4096 - 1, int(a[1])]; var whole := false
	if o != null: e.k.mate = int(o.k.id); o.k.mate = int(e.k.id); whole = not o.alive and KkFruit.whole(o)   # (broken whole here while it was being cut there)
	if c.host and _odd.has(whose): _odd.erase(whose); say(["drop", e.nid, whole]); c.en.vanish(e); return
	if whole: _halves(-1)
## of the halves broken for good so many more, or fewer, than was thought here: every second one is one of the hundred (KkFruit.gone).
## One cut by one of us in the moment another breaks it whole was counted whole there, and its other half once more; or, that
## half let go, one short where it was cut (1.115.0: till then such a copy's count of the hundred was one off from there on)
func _halves(d: int) -> void:
	var was := KkFruit.halves / 2; KkFruit.halves += d; var by := KkFruit.halves / 2 - was
	KitchenFoes.kills += by; c.game.kills += by; c.game.stats.kills += by
func tally() -> int: return KkFruit.halves
func counted(n: int) -> void: KkFruit.halves = n; KitchenFoes.kills = c.game.kills
## counted over by the host's copy twice a second: of the halves of all the fruit there was, those broken are the ones that are
## neither here nor just coming to be. One that got lost between two copies is taken as broken after two seconds, so that the hundred
## can be reached whatever a line may do; one counted too many is given back (1.115.0)
const LOST := {"every": 0.5, "t": 2.0}
var _all := -1; var _look := 0.0; var _lack := 0; var _lack_t := 0.0
func _recount(dt: float) -> void:
	_look -= dt
	if _look > 0.0: return
	_look = float(LOST.every); var n := KkFruit._queue.size(); var one: Enemies.Foe = null
	for e: Enemies.Foe in c.en.list: if e.type == "fruit": n += 2 if KkFruit.whole(e) else 1
	if _all < 0: _all = n + KkFruit.halves
	var lack := _all - n - KkFruit.halves
	if lack == 0 or lack != _lack: _lack = lack; _lack_t = 0.0; return
	_lack_t += float(LOST.every)
	if _lack_t < float(LOST.t): return
	_lack = 0; _lack_t = 0.0; c.stats.lost = int(c.stats.get("lost", 0)) + 1
	if lack < 0: _halves(lack); return
	var more := (KkFruit.halves + lack) / 2 - KkFruit.halves / 2; KkFruit.halves += lack
	for e: Enemies.Foe in c.by.values(): if e.type == "fruit" and not e.alive: one = e; break
	for i in more if one != null else 0:   # (paid for, and the stage won by it, as by any other)
		var was := one.extra; one.extra = false; KitchenFoes.kills += 1; c.game.on_kill(one, false); one.extra = was

# ---------------- the penguins' lines ----------------
func goes(line: int, first: float) -> void: if c.live: say(["line", line, first - KitchenFoes.now()])

# ---------------- pepper ----------------
## a cloud of it has gone off, or been washed down, here (KitchenHaze._bang, _wash)
func bang(at_: Vector3, mine_: bool) -> void: if c.live: say(["bang", at_, mine_])
func washed(at_: Vector3) -> void: if c.live: say(["wash", at_])
func _cloud(at_: Vector3) -> Dictionary:
	var best := {}; var bd := 1.5
	for q: Dictionary in KitchenHaze.clouds:
		var d := (q.p as Vector3).distance_to(at_)
		if float(q.lit) < 0.0 and d < bd: bd = d; best = q
	return best

# ---------------- each frame, and the letters ----------------
func step(dt: float) -> void:
	super(dt)
	if c.host: _letters(dt); _recount(dt)
	for l: Array in _late: say(l)
	_late.clear()
	for e in c.en.list:
		if e.type != "mugsaucer" or e.nid == 0: continue
		var k := e.k; var on := str(k.st) == "lift"
		if not c.keeps(e) or (not on and not _ufos.has(e.nid)): _ufos.erase(e.nid); continue
		var g: Enemies.Foe = k.cargo; var now := str(k.lph) + str(g.nid if g != null else 0) if on else ""
		if now == str(_ufos.get(e.nid, "")): continue
		if on: _ufos[e.nid] = now; say(["ufo", e.nid, str(k.lph), g.nid if g != null else 0, k.spot if str(k.lph) == "over" else Vector3.ZERO])
		else: _ufos.erase(e.nid); say(["ufo", e.nid, "", 0, Vector3.ZERO])
	_say_word()
## the word being made, as the copy that keeps the letters has it: told as it changes
func _say_word() -> void:
	var w: Dictionary = KkHangul.word
	if not mine(): _word = ""; return
	var now := "" if w.is_empty() else "%s %s%s" % [w.w, w.phase, "!" if str(w.phase) == "act" and w.has("to") else ""]
	if now == _word: return
	_word = now
	if w.is_empty(): say(["word", "", "", Vector3.ZERO, 0.0, null])
	else: say(["word", w.w, w.phase, w.p, w.yaw, w.get("to")])
## whether it is this copy that keeps the letters
func mine() -> bool:
	for ch: String in KkHangul.by: return c.keeps(KkHangul.by[ch])
	return c.host
func told(_from: int, e: Enemies.Foe, what: String, l: Array) -> void:
	match what:
		"drop":
			e.g.visible = false; c.en.vanish(e)
			if bool(l[0]): _halves(1)
		"ufo": if not c.keeps(e): _ufo(e, str(l[0]), c.by.get(int(l[1])), l[2])
		"split":   # (word sees to one that is not whole here)
			c.applying = true; KkFruit._split(e, minf(float(l[0]), KkFruit.half_hp()), e.pos, Vector3.ZERO); c.applying = false; _cut.erase(e.nid)
		"join":
			var b: Enemies.Foe = c.by.get(int(l[0]))
			if b != null and b.alive and not KkFruit.whole(e) and not KkFruit.whole(b) and (int(e.k.l) >= 0) != (int(b.k.l) >= 0): KkFruit._join(tf, e, b)
func word(from: int, what: String, l: Array) -> void:
	match what:
		"word": _hear_word(str(l[0]), str(l[1]), l[2], float(l[3]), l[4])
		"line":
			if KkIcepenguin.go.has(int(l[0])): return
			for e: Enemies.Foe in c.en.list: if e.type == "icepenguin" and int(e.k.line) == int(l[0]): KkIcepenguin._line(tf, int(l[0]), KitchenFoes.now() + float(l[1]), e.pos); return
		"bang":
			var q := _cloud(l[0])
			if not q.is_empty(): q.lit = 0.0; q.far = true
			if not q.is_empty() and bool(l[1]): q.friend = true
		"wash": var q := _cloud(l[0]); if not q.is_empty(): KitchenHaze._wash(q)
		"split":
			var e: Enemies.Foe = c.by.get(int(l[0]))
			if _cut.has(int(l[0])): _cut.erase(int(l[0]))
			elif e != null and e.alive and KkFruit.whole(e): super(from, what, l)
			else: _odd["%d %d" % [from, int(l[0])]] = true
		_: super(from, what, l)
func _hear_word(w: String, phase: String, p: Vector3, yaw: float, to) -> void:
	if mine(): return
	c.lead(KkHangul.by.values()); _begin_word(w, phase, p, yaw, to); c.back()   # (it is meant for whom they go for)
func _begin_word(w: String, phase: String, p: Vector3, yaw: float, to) -> void:
	var at_: Dictionary = KkHangul.word
	if w == "":
		if not at_.is_empty(): KkHangul._disband(0.0)
		return
	if at_.is_empty() or at_.w != w:
		if not (KkHangul.WORDS[w].who as Array).all(func(ch: String) -> bool: return KkHangul.by.has(ch) and (KkHangul.by[ch] as Enemies.Foe).alive): return
		if not at_.is_empty(): KkHangul._disband(0.0)
		KkHangul._begin(w, p, yaw); at_ = KkHangul.word
	at_.p = p if str(at_.phase) != "act" or phase != "act" else at_.p; at_.yaw = yaw
	if phase == "hold" and at_.phase == "gather": KkHangul._hold(tf)
	elif phase == "act" and at_.phase != "act":
		if at_.phase == "gather": KkHangul._hold(tf)
		if not KkHangul.word.is_empty(): at_.phase = "act"; at_.t = 0.0; at_.next = 0.0
	if phase == "act" and to != null and at_.has("to"): at_.to = to
func _ufo(e: Enemies.Foe, lph: String, g: Enemies.Foe, spot: Vector3) -> void:
	var k := e.k
	if lph == "":
		if str(k.st) == "lift": KkMugsaucer._free_cargo(e); KkMugsaucer._back(e)
		return
	if g == null or not g.alive or str(k.st) == "spin": return
	if str(k.st) != "lift" or k.cargo != g:
		if str(k.st) == "lift": KkMugsaucer._free_cargo(e)
		KitchenFoes.cancel(e); k.st = "lift"; k.cargo = g; k.lt = 0.0; k.lph = "come"; g.k.wanted = int(k.id)
	if str(k.lph) == lph: return
	k.lph = lph; k.lt = 0.0
	match lph:
		"light": LivingFx.sfx_near("toy_k_beam", e.pos, 0.9)
		"carry": KitchenFoes.cancel(g); g.k.air = false; g.k.erase("fall"); g.k.held = int(k.id); k.gap = e.pos.y - (g.pos.y + g.H)
		"over": k.spot = spot; k.ring = LivingFx.telegraph(spot, KitchenFoes.DROP.r, float(KkMugsaucer.LIFT.over) + 0.35, "ring"); LivingFx.sfx_near("toy_k_beam_over", e.pos, 0.9)
