class_name CrewHosted
extends CrewRealm
## What 6-A's raid (CrewTower) and 6-2's plain (CrewPlain) have in common with friends, in 협동 (1.116.0). The others on the field are
## few there and each does much, so they are thought for in one place:
##   the host's copy   has them as one has them alone: theirs, and those who fight beside us
##   a friend's copy   knows each of them by a number. One of the four peoples is played there as a friend's warrior is (CrewRealm._act):
##                     where he is and what his hands do by packets, what he does once by a letter
##   what strikes you  is your own copy's to say, of all of them, as everywhere in 협동
##   your blow on one of theirs is your own copy's to reckon, as it is alone (the numbers, your gauge, what mends you), and is told as you
##                     struck it; the host strikes it in your name (_blow). What is left of him, and that he falls, is the host's word
## Those beside us strike as many times harder as there are of us, and are hurt as much less (weigh)

const BITS := {"fixed": 1, "dot": 2, "slay": 4, "execute": 8, "melee": 16, "fog": 32, "aoe": 64, "blast": 128, "ranged": 256}   # what a blow was, told in one number
const FOLK := 29; const FOLK_PACK := 38   # bytes of one of the peoples; as many of them in one packet
const FOLK_T := 1.0 / 15.0; const THING_T := 0.2
const FIRE_T := 0.25; const DOT_T := 0.22   # what burns, what ticks: gathered so long before it is told
const MINE_T := 0.35                    # what I took off one of theirs just now stands here, till the host's word of it has had the time to come
const MOST := 3000.0                    # no one blow of a friend's is more
const BEND := 200.0                     # how far his aim is off you: so many steps to the radian

var nos := {}; var who := {}            # fighter id -> number (0-3 the seats, the host's others from 4), and back
var there_ := {}                        # number -> what was last heard of one of the peoples: {t, to, v, ground, hp, at, off}
var _next := 8; var _folk_from := 0; var _doing := ""   # (_doing: what is being done here as the host's copy told it)
var _acts := {}; var _aims := {}; var _runes := {}; var _things := {}; var _dots := {}; var _fires := {}; var _fell := {}
var _folk_t := 0.0; var _thing_t := 0.0

func _init(crew: Crew) -> void:
	super(crew); rm.me.name = c.name_of(c.me); _is(rm.me, c.me)
	for s: int in them: _is(them[s], s)
func end() -> void: nos.clear(); who.clear(); there_.clear(); _things.clear(); super()
func _is(f: Realm.Fighter, no: int) -> void: nos[f.id] = no; who[no] = f
func no_of(f: Realm.Fighter) -> int: return int(nos.get(f.id, -1)) if f != null else -1
## one of the host's others off the field
func left(f: Realm.Fighter) -> void:
	var no := no_of(f)
	if no < 0: return
	for d: Dictionary in [nos, _acts, _aims, _runes, _tw]: d.erase(f.id)
	for d: Dictionary in [who, there_, said, _fell]: d.erase(no)

# ---------------- what the crew asks (CrewPart, CrewRealm) ----------------
func crowds() -> bool: return true
func rolls() -> bool: return false
func leads() -> bool: return c.host
func tough() -> float: return c.more
func many() -> int: return c.n
func full(race: String) -> float: return float(Races.R[race].hp)
func lives() -> int: return 0
func won() -> void: pass
func risen(_s: int) -> void: pass
func seen() -> Realm.Fighter: return null
func row(_s: int) -> String: return ""
func swap(_s: int) -> void: pass
func lying() -> bool: return rm != null and rm.me != null and not rm.me.alive
func spent() -> bool: return lying() and rm.me.back_t <= 0.0
func wait() -> float: return maxf(0.0, rm.me.back_t) if lying() else 0.0
func gone(s: int) -> void:
	var f: Realm.Fighter = them.get(s); super(s)
	if f != null: f.alive = false; f.back_t = -1.0; nos.erase(f.id); who.erase(s)
## one of us still on his feet
func standing() -> bool: return (rm.me != null and rm.me.alive) or them.values().any(func(f: Realm.Fighter) -> bool: return f.alive)

# ---------------- whose is whose ----------------
static func theirs(f: Realm.Fighter) -> bool: return f.team == "them"
## one of those beside us whom this copy thinks for (the host's)
static func beside(f: Realm.Fighter) -> bool: return f.team == "us" and not f.me and not f.brain.has("pal")
## whom this copy plays, and tells of: me; and on the host's all of its others who have hands (the demons are told of by themselves)
func tells(f: Realm.Fighter) -> bool: return f.me or (c.host and not f.brain.has("pal") and not f.brain.has("mon"))
func mine() -> Array: return rm.all.filter(func(f: Realm.Fighter) -> bool: return tells(f))
func builders() -> Array: return mine().filter(func(f: Realm.Fighter) -> bool: return f.race == "dwarf")
func owns(by: Realm.Fighter) -> bool: return by != null and not by.brain.has("pal")
func weigh(by: Realm.Fighter, v: Realm.Fighter) -> float:
	if by != null and beside(by): return float(c.n)
	return 1.0 / c.n if beside(v) else 1.0
## the head of what the host decides for all of us (6-A's demons, ModeRaid, ModePlain): on the host's copy told and done; on a friend's
## done only as it is told (_replay)
func does(what: String, f: Realm.Fighter = null, a := []) -> bool:
	if not c.host: return _doing == what
	if c.live: say(["do", what, no_of(f)] + a.map(func(x): return no_of(x) if x is Realm.Fighter else x))
	return true
func _replay(_l: Array) -> void: pass
func counts(v: Realm.Fighter, by: Realm.Fighter, o: Dictionary) -> bool:
	if v.me: return true
	if not theirs(v): return not v.brain.has("pal")
	if by == null: return c.host
	return c.host and (c.applying or str(o.get("src", "")) == "burn") if by.brain.has("pal") else true
func holds(v: Realm.Fighter) -> bool:
	if c.host or not theirs(v): return false
	v.hp = maxf(v.hp, 1.0); return true
## my blow on one of theirs, to the copy that keeps him; what ticks (a beam, a field) is gathered for a moment
func blow(v: Realm.Fighter, dmg: float, elem: String, by: Realm.Fighter, o: Dictionary) -> void:
	if c.host or not c.live or by == null or not by.me or not theirs(v): return
	var src := str(o.get("src", "")); var b := 0
	if src == "burn": return   # (the fire is told as it is laid: burns)
	for k: String in BITS:
		if o.get(k, false): b |= int(BITS[k])
	v.brain.own_t = c.clock
	if b & int(BITS.dot):
		var k := "%d|%s|%s" % [no_of(v), elem, src]
		if not _dots.has(k): _dots[k] = [c.clock + DOT_T, 0.0, no_of(v), elem, src, b]
		_dots[k][1] += dmg; return
	say(["hit", no_of(v), snappedf(dmg, 0.01), elem, float(o.get("head", 1.0)), b, src], 0)
func burns(v: Realm.Fighter, dps: float, t: float, by: Realm.Fighter, src: String) -> bool:
	if v.me: return true
	if v.brain.has("pal") and not theirs(v): return false
	if by != null and by.brain.has("pal"): return c.host and c.applying
	if c.host or by == null or not by.me or not theirs(v): return true
	var k := "%d|%s" % [no_of(v), src]
	if c.clock >= float(_fires.get(k, -9.0)): _fires[k] = c.clock + FIRE_T; say(["fire", no_of(v), dps, t, src], 0)
	return true
## so much off a shield (the giant's wave, a missile turned back)
func cuts(by: Realm.Fighter, v: Realm.Fighter, much: float) -> bool:
	if v.me: return true
	if by == null or by.brain.has("pal"): return false
	if not c.host and by.me: say(["cut", no_of(v), much], 0)
	return true
## what a made thing is told by: a landmark, a lord's crystal (tag); the giant turret of one of theirs. "": nobody tells of it
func tag_of(th: Dictionary) -> String:
	if th.has("tag"): return str(th.tag)
	return "tower%d" % no_of(th.by) if th.has("body") and th.get("by") != null and theirs(th.by) else ""
## a blow on something made: a turret of ours is its owner's to say of, all the rest the host's
func breaks(th: Dictionary, dmg: float, elem: String, by: Realm.Fighter) -> bool:
	if th.has("body") and (th.get("by") == null or not theirs(th.by)): return th.get("by") != null and not (th.by as Realm.Fighter).brain.has("pal")
	if by != null and by.brain.has("pal"): return c.host and c.applying
	var t := tag_of(th)
	if not c.host and by != null and by.me and t != "" and not (th.has("elems") and not (th.elems as Array).has(elem)): th.own_t = c.clock; say(["thing", t, snappedf(dmg, 0.01), elem], 0)
	return true
func spared(th: Dictionary) -> bool:
	if c.host or tag_of(th) == "": return false
	th.hp = 1.0; return true
## someone falls (the head of Realm.down)
func downs(v: Realm.Fighter, by: Realm.Fighter, o: Dictionary) -> void:
	if not c.live: return
	if v.me: say(["fell", no_of(by)])
	elif c.host and not v.brain.has("pal"):
		say(["down", no_of(v), no_of(by), (1 if float(o.get("head", 1.0)) > 1.0 else 0) | (2 if o.get("execute", false) else 0) | (4 if o.get("melee", false) else 0), str(o.get("src", ""))])

# ---------------- what they do ----------------
func did(l: Array, f: Realm.Fighter = null) -> void:
	if c.live and not c.applying: say(l if f == null or f.me else ["of", no_of(f)] + l)
func hands(f: Realm.Fighter, I: Dictionary) -> void:
	if f.me: super(f, I); return
	_acts[f.id] = int(_acts.get(f.id, 0)) | bits_of(f, I); _aims[f.id] = I.bent if I.get("bent") != null else f.aim
func mends(f: Realm.Fighter, th: Dictionary) -> bool:
	if not c.host and f.me and th.get("by") != null and no_of(th.by) > 3 and not theirs(th.by): say(["mend", no_of(th.by)], 0); return false   # (my hammer on the turret of one of the host's: the host's to mend)
	return super(f, th)

# ---------------- each frame ----------------
func step(dt: float) -> void:
	super(dt)
	for k: String in _dots.keys():
		var q: Array = _dots[k]
		if c.clock >= float(q[0]): _dots.erase(k); say(["hit", q[2], snappedf(float(q[1]), 0.01), q[3], 1.0, q[5], q[4]], 0)
	for f: Realm.Fighter in mine():   # (the runes: told whenever they change, and once at the start: the host's others cut their own by the dice)
		var r := [str(f.runes.a), str(f.runes.b), str(f.runes.c)]
		if c.live and _runes.get(f.id, []) != r: _runes[f.id] = r; did(["runes", r], f)
	if not c.host or not c.live: return
	_folk_t -= dt; _thing_t -= dt
	if _folk_t <= 0.0: _folk_t = FOLK_T; _tell_folk()
	if _thing_t <= 0.0: _thing_t = THING_T; _tell_things()
## those of the peoples whom the host keeps: where each is, how he is, his hands; and how far off you his aim is, if it is one of us he aims at
func _tell_folk() -> void:
	var L: Array = rm.all.filter(func(f: Realm.Fighter) -> bool: return no_of(f) > 3 and not f.brain.has("mon") and (f.alive or f.team == "us"))
	if L.is_empty(): return
	var n := mini(L.size(), FOLK_PACK); var b := PackedByteArray(); b.resize(1 + n * FOLK); b.encode_u8(0, 2)
	for k in n:
		var f: Realm.Fighter = L[(_folk_from + k) % L.size()]; var i := 1 + k * FOLK; var a: Vector3 = _aims.get(f.id, f.aim)
		b.encode_u16(i, no_of(f)); Friend.put_at(b, i + 2, f.pos)
		for j in 3: b.encode_s8(i + 8 + j, clampi(roundi([f.vel.x, f.vy, f.vel.z][j] * 6.0), -127, 127))
		b.encode_u8(i + 11, (1 if f.alive else 0) | (2 if f.grounded else 0)); b.encode_u8(i + 12, clampi(ceili(f.hp / maxf(1.0, f.max_hp + f.over) * 255.0), 0, 255)); b.encode_u8(i + 13, clampi(ceili(maxf(0.0, f.back_t) * 10.0), 0, 255))
		pack_hands(b, i + 14, f, int(_acts.get(f.id, 0)), a); _acts[f.id] = 0
		var at := 255; var off := Vector2.ZERO; var tg = f.brain.get("tgt")
		if tg is Realm.Fighter and tg.alive and no_of(tg) in [1, 2, 3]:
			off = bend(f.eye_at(), tg.feet_mid(), a)
			if maxf(absf(off.x), absf(off.y)) * BEND <= 127.0: at = no_of(tg)
		b.encode_u8(i + 26, at); b.encode_s8(i + 27, roundi(off.x * BEND) if at < 255 else 0); b.encode_s8(i + 28, roundi(off.y * BEND) if at < 255 else 0)
	_folk_from = (_folk_from + n) % L.size() if L.size() > FOLK_PACK else 0
	Coop.toss(Coop.PART, b)
## how far an aim a is off the way from eye to at: round, up; and that way again, so far off it
static func bend(eye: Vector3, at: Vector3, a: Vector3) -> Vector2:
	var d := (at - eye).normalized(); return Vector2(wrapf(atan2(-a.x, -a.z) - atan2(-d.x, -d.z), -PI, PI), asin(clampf(a.y, -1.0, 1.0)) - asin(clampf(d.y, -1.0, 1.0)))
static func bent(eye: Vector3, at: Vector3, off: Vector2) -> Vector3:
	var d := (at - eye).normalized(); var y := atan2(-d.x, -d.z) + off.x; var x := asin(clampf(d.y, -1.0, 1.0)) + off.y; return Vector3(-sin(y) * cos(x), sin(x), -cos(y) * cos(x))
## what is left of the things that have a tag
func _tell_things() -> void:
	var L: Array = []; var here := {}
	for th: Dictionary in rm.kit.things:
		if not th.has("tag") or float(th.hp) <= 0.0: continue
		var t := str(th.tag); here[t] = true
		if absf(float(_things.get(t, th.max)) - float(th.hp)) > 0.5: L.append_array([t, snappedf(float(th.hp), 0.1)])
		_things[t] = float(th.hp)
	for t: String in _things.keys(): if not here.has(t): _things.erase(t); L.append_array([t, 0.0])
	if not L.is_empty(): say(["things", L])

func bytes(from: int, b: PackedByteArray) -> void:
	if b.size() < 5: return
	if b[3] == 0: super(from, b); return
	if from != 0 or c.host or b[3] != 2: return
	for i in range(4, b.size() - FOLK + 1, FOLK):
		var no := b.decode_u16(i); var f: Realm.Fighter = who.get(no)
		if f == null or no < 4 or not f.brain.has("pal"): continue
		var up := b[i + 11] & 1 != 0; var at := Friend.at(b, i + 2)
		there_[no] = {"t": c.clock, "to": at, "v": Vector3(b.decode_s8(i + 8), b.decode_s8(i + 9), b.decode_s8(i + 10)) / 6.0, "ground": b[i + 11] & 2 != 0, "hp": b[i + 12] / 255.0, "at": b[i + 26], "off": Vector2(b.decode_s8(i + 27), b.decode_s8(i + 28)) / BEND}
		said[no] = unpack_hands(b, i + 14)
		if up and not f.alive and c.clock - float(_fell.get(no, -9.0)) > 1.0 and not theirs(f): _whole(f); f.pos = at; rm.look.came_back(f)
		elif not up: f.back_t = b[i + 13] * 0.1

## one of the host's others on a friend's copy, a frame of him; a friend anywhere: CrewRealm.play
func play(f: Realm.Fighter, dt: float) -> void:
	var no: int = f.brain.pal
	if no < 4: super(f, dt); return
	var q: Dictionary = there_.get(no, {})
	if q.is_empty(): return
	var v: Vector3 = q.v; var g: Vector3 = (q.to as Vector3) + v * minf(c.clock - float(q.t), 0.2); var h: Dictionary = said.get(no, {}); var hp := float(q.hp)
	f.pos = g if f.pos.distance_to(g) > 5.0 else f.pos.lerp(g, 1.0 - exp(-dt * 16.0)); f.vel = Vector3(v.x, 0.0, v.z); f.vy = v.y; f.grounded = q.ground
	if int(q.at) == c.me and rm.me.alive and not h.is_empty(): h.aim = bent(f.eye_at(), rm.me.feet_mid(), q.off)   # (it is me he aims at: at where I am here, and as far off it as he is there)
	if theirs(f) and c.clock - float(f.brain.get("own_t", -9.0)) < MINE_T: hp = minf(hp, f.hp / maxf(1.0, f.max_hp + f.over))
	_act(f, h, hp, dt); f.yaw = atan2(-f.aim.x, -f.aim.z)

# ---------------- the letters ----------------
## the host hears of a friend's blows, a friend of what the host keeps. true: seen to
func _hosts(from: int, what: String, l: Array) -> bool:
	var f: Realm.Fighter = them.get(from)
	if c.host:
		match what:
			"hit": _blow(f, l)
			"fire":
				var v: Realm.Fighter = who.get(int(l[0]))
				if f != null and v != null and theirs(v): c.applying = true; rm.burn(v, clampf(float(l[1]), 0.0, 60.0), clampf(float(l[2]), 0.0, 8.0), f, str(l[3])); c.applying = false
			"cut":
				var v: Realm.Fighter = who.get(int(l[0]))
				if v != null and v.alive and theirs(v): v.shield = maxf(0.0, v.shield - maxf(0.0, float(l[1])))
			"thing":
				for th: Dictionary in rm.kit.things:
					if tag_of(th) == str(l[0]) and float(th.hp) > 0.0 and f != null: c.applying = true; rm.kit.hurt_thing(th, clampf(float(l[1]), 0.0, MOST), str(l[2]), f); c.applying = false; break
			"fell": _felled(from, int(l[0]))
			_: return false
		return true
	if what == "fell": _felled(from, int(l[0])); return true
	if from != 0: return false
	match what:
		"do": _replay(l)
		"down":
			var v: Realm.Fighter = who.get(int(l[0])); var b := int(l[2])
			if v != null and v.alive and not v.me: _fell[int(l[0])] = c.clock; rm.down(v, who.get(int(l[1])), {"head": 2.0 if b & 1 else 1.0, "execute": b & 2 != 0, "melee": b & 4 != 0, "src": str(l[3])})
		"of": if int(l[0]) > 3: _hand(who.get(int(l[0])), str(l[1]), l.slice(2))
		"things": _left(l[0])
		_: return false
	return true
const HOSTS := ["do", "hit", "fire", "cut", "thing", "fell", "down", "of", "things"]
func word(from: int, what: String, l: Array) -> void:
	if _hosts(from, what, l) or what in HOSTS or what in ["act", "imps", "broke"]: return
	if what == "mend":
		var th := _tower_of(rm.me if l.is_empty() or not c.host else who.get(int(l[0]), rm.me))
		if not th.is_empty(): th.hp = minf(float(th.max), float(th.hp) + float(th.max) * float(Races.HAMMER.mend))
		return
	_hand(them.get(from), what, l)
func _hand(f: Realm.Fighter, what: String, l: Array) -> void:
	if what != "runes": super(f, what, l); return
	if f == null: return
	for k in 3:
		var id := str(l[0][k])
		if id == "" or not Races.rune_def(id).is_empty(): f.runes[["a", "b", "c"][k]] = id
	rm.refit(f)
## a friend's blow, struck in his name: [no, how much, element, head, what it was (BITS), with what]
func _blow(f: Realm.Fighter, l: Array) -> void:
	var v: Realm.Fighter = who.get(int(l[0]))
	if f == null or v == null or not v.alive or not theirs(v) or not str(l[2]) in ["physical", "fire", "arcane", "alchemy"]: return
	var b := int(l[4]); var src := str(l[5]); var o := {"src": src, "from": f.eye_at(), "head": clampf(float(l[3]), 1.0, 4.0)}
	for k: String in BITS:
		if b & int(BITS[k]): o[k] = true
	c.applying = true
	if b & int(BITS.execute):   # (the dagger's finishing blow: he had so little left there)
		if v.hp <= float(Races.DAGGER.execute) * 1.5: rm.slay(v, f, o)
		else: rm.hurt(v, float(Races.DAGGER.dmg), "physical", f, {"melee": true, "src": src})
	elif b & int(BITS.slay) == 0: rm.hurt(v, clampf(float(l[1]), 0.0, MOST), str(l[2]), f, o)
	if src.begins_with("sword") and v.alive: v.stun_t = maxf(v.stun_t, float(Races.SWORD.stop_ms[clampi(src.to_int() - 1, 0, 2)]) / 1000.0)
	c.applying = false
## a friend has fallen (by whom: a number, -1 nobody)
func _felled(_from: int, _by: int) -> void: pass
func _falls(f: Realm.Fighter) -> void: super(f); c.say(Races.josa(f.name, "이가") + " 쓰러졌습니다")
## what is left of the host's things: [tag, how much, tag, ...]
func _left(L: Array) -> void:
	for i in range(0, L.size() - 1, 2):
		for th: Dictionary in rm.kit.things:
			if str(th.get("tag", "")) != str(L[i]) or float(th.hp) <= 0.0: continue
			var hp := clampf(float(L[i + 1]), 0.0, float(th.max))
			if hp > 0.0: th.hp = minf(float(th.hp), hp) if c.clock - float(th.get("own_t", -9.0)) < MINE_T else hp
			else:
				th.hp = 0.0
				if th.has("dead"): (th.dead as Callable).call(null)
			break
