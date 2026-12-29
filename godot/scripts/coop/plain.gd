class_name CrewPlain
extends CrewHosted
## 6-2 with friends, in 협동 (1.116.0): each of us is of the host's people, before the one landmark that is ours. The host's copy thinks
## for everyone the four landmarks call, keeps what is left of the landmarks, and says when the calling begins, whom each has called,
## when one falls and how it ends (CrewHosted); a friend's copy has them as they are told of (came).
## As many times more of theirs as the owner's rule says: so many more of a landmark's standing at once (cap), called as much more often
## (every), more of them at home (guards); each as many times harder to bring down, and the landmarks with them. Ours stay three, who
## strike and stand as so many. A coming-back is each one's own, while our landmark stands; once it is down whoever has fallen looks on
## The rows they all stand in before it begins ((다음 버전), C-ㄷ-16) are there on every copy already, each man of them with the same number
## (_init); twelve of a people, however many of us. Theirs are as many times harder to bring down, and as many times more go out at once
## (sally); who has left his row is told (went)

const TOOK_T := 0.3              # so often a friend's copy tells what theirs have done to him (what fills their gauge)

var md: ModePlain
var _took := {}; var _took_t := 0.0

func _init(crew: Crew) -> void:
	super(crew); md = rm.mode
	for s: int in them: (them[s] as Realm.Fighter).shards = int(ModePlain.SHARDS.start)
	for r: String in md.halls:
		var th: Dictionary = md.halls[r]; th.tag = "hall_" + r; th.max = roundf(ModePlain.HP * c.more); th.hp = th.max; md.said_hp(r)
	for r: String in Races.ORDER:
		for f: Realm.Fighter in md.row_of(r):
			if theirs(f): f.max_hp = roundf(f.max_hp * tough()); f.hp = f.max_hp
			_is(f, _next)
			if not c.host: f.brain = {"pal": _next}; said[_next] = {}
			_next += 1
func end() -> void: md = null; super()

# ---------------- how many more of them ----------------
## a landmark of theirs: how many of its own may stand at once (nine of the three, as many times more: 14, 18, 23), how long between two
## callings, how many of them keep watch at home
func cap(race: String) -> int:
	var L := Races.ORDER.filter(func(r: String) -> bool: return r != md.mine); var k := L.find(race); var all := roundi(int(ModePlain.CAP.them) * L.size() * c.more)
	return all * (k + 1) / L.size() - all * k / L.size()
func every() -> float: return ModePlain.SUMMON / c.more
func guards() -> int: return roundi(int(ModePlain.GUARDS.them) * c.more)
## of their rows: how many go out at once, where alone it were so many
func sally(alone: float) -> float: return alone * c.more
## what one of theirs felled is worth to whoever felled him: as much for each of us in the end as one has alone
func shards() -> int: return roundi(int(ModePlain.SHARDS.kill) * c.n / c.more)
## each of us at a spot of his own before our landmark
func spot(f: Realm.Fighter, p: Vector3) -> Vector3:
	if not f.me or c.me == 0: return p
	var S := md.hall_spots(md.mine); var q: Vector3 = S[(1 + c.me) % S.size()]; q.y = Phys.ground_at(q.x, q.y + 0.6, q.z, 0.3); return q

# ---------------- each frame ----------------
func step(dt: float) -> void:
	super(dt)
	if c.host or not c.live: return
	_took_t -= dt
	if _took_t > 0.0: return
	_took_t = TOOK_T; var L: Array = []
	for no: int in who:
		var f: Realm.Fighter = who[no]
		if not theirs(f): continue
		var d := f.dealt - float(_took.get(no, 0.0)); _took[no] = f.dealt
		if d > 0.05: L.append_array([no, snappedf(d, 0.1)])
	if not L.is_empty(): say(["took", L], 0)

# ---------------- the letters ----------------
## one called by a landmark, on the host's copy (ModePlain.summon)
func came(f: Realm.Fighter, race: String) -> void:
	_is(f, _next)
	if c.live: say(["came", _next, race, f.pos, f.yaw])
	_next += 1
func left(f: Realm.Fighter) -> void: _took.erase(no_of(f)); super(f)
## those who have left their row, and those who are back in it, on the host's copy (ModePlain._rows)
func went(out: Array, back: Array) -> void:
	if c.live and not (out.is_empty() and back.is_empty()): say(["went", out.map(func(f: Realm.Fighter) -> int: return no_of(f)), back.map(func(f: Realm.Fighter) -> int: return no_of(f))])
func word(from: int, what: String, l: Array) -> void:
	match what:
		"came":
			if from != 0 or c.host or not md.halls.has(str(l[1])): return
			var f := md.called(str(l[1])); var no := int(l[0]); _is(f, no); f.brain = {"pal": no}; said[no] = {}
			f.hp = f.max_hp; f.pos = l[2]; f.yaw = float(l[3]); f.aim = Vector3(-sin(f.yaw), 0, -cos(f.yaw)); f.inv = Realm.SPAWN_SAFE; md.calls(str(l[1]))
		"went":
			if from != 0 or c.host: return
			for k in 2:
				for no in l[k]:
					var f: Realm.Fighter = who.get(int(no))
					if f != null and md.role.has(f.id): md.role[f.id] = ["sally", "row"][k]
		"took":
			if not c.host: return
			for i in range(0, (l[0] as Array).size() - 1, 2):
				var f: Realm.Fighter = who.get(int(l[0][i])); var d := clampf(float(l[0][i + 1]), 0.0, MOST)
				if f != null and f.alive and theirs(f): f.dealt += d; rm.gain(f, d * float(Races.GAUGE.dmg))
		_: super(from, what, l)
func _felled(_from: int, by: int) -> void:
	var f: Realm.Fighter = who.get(by)
	if f == null or not theirs(f): return
	f.kills += 1
	if c.host and f.alive: rm.gain(f, float(Races.GAUGE.kill))
func _falls(f: Realm.Fighter) -> void: super(f); f.back_t = ModePlain.BACK if md.standing(md.mine) else -1.0
func _replay(l: Array) -> void:
	_doing = str(l[0])
	match _doing:
		"begin": md.begin()
		"end": md._decide(str(l[2]))
	_doing = ""
