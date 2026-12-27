class_name CrewBeasts
extends CrewPart
## The animals of 3, 3-1 and 3-2 in 협동 ((다음 버전)). Where each is, and whom it goes for, is Crew's own; here is what else they have:
##   what it is at   a charge, a snap, a leap is begun by the copy that keeps it (Crew's keeper: whomever it goes for) and is begun on
##                   the others as that word comes (placed): of themselves they begin nothing there (minds)
##   the cages       more of them inside, spread over the floor of it; they open by the host's clock (Lab.led)
##   riding          whoever is up on one keeps it, and nobody else gets on; tamed once, it is tamed for all of us
##   the lion's roar and the gorilla's leap and call: by the word of whoever keeps him
##   the tower       how it stands is the host's to say (Safari.led); one goes for it while whom it goes for is up there

const TOWER_T := 0.5

var an: Animals; var lab: Lab; var tw: Safari
var riders := {}                # nid -> seat, of those one of us is up on
var _t := 0.0; var _hp := -1.0; var _clock := 0.0

func _init(crew: Crew) -> void:
	super(crew); an = c.en.animals; lab = c.game.world.lab; tw = c.game.world.safari
	if lab != null: lab.led = not c.host
	if tw != null: tw.led = not c.host
func end() -> void: an = null; lab = null; tw = null; super()

# ---------------- more of them ----------------
## in a cage: wherever its floor is freest
func room(e: Enemies.Foe, R: World.Rng) -> Vector3:
	if not e.caged: return super(e, R)
	var g: Dictionary = e.cage; var ix := maxf(0.1, float(g.w) * 0.5 - 0.45 - e.R); var iz := maxf(0.1, float(g.d) * 0.5 - 0.45 - e.R); var best := Vector3.INF; var bd := -INF
	for k in 24:
		var p := Vector3(float(g.x) + (R.next() * 2.0 - 1.0) * ix, e.pos.y, float(g.z) + (R.next() * 2.0 - 1.0) * iz); var d := INF
		for o: Enemies.Foe in g.animals: d = minf(d, Vector2(o.pos.x - p.x, o.pos.z - p.z).length() - o.R - e.R)
		if d > bd: bd = d; best = p
	return best if bd > -e.R * 0.75 else Vector3.INF
func twinned(e: Enemies.Foe, t: Enemies.Foe) -> void:
	if e.caged: t.caged = true; t.cage = e.cage; t.glassed = e.glassed; e.cage.animals.push_back(t)

# ---------------- what each is at ----------------
func at(e: Enemies.Foe) -> String: return str(e.k.get("mode", "")) if e.kong else e.bs
## one of a friend's: it begins nothing by itself (what is begun there comes as a word)
const HOLD := 0.5
func minds(e: Enemies.Foe) -> void:
	if e.kong:
		if not e.k.is_empty(): e.k.chargeCd = maxf(e.k.chargeCd, HOLD); e.k.jumpCd = maxf(e.k.jumpCd, HOLD); e.k.summonCd = maxf(e.k.summonCd, HOLD)
		return
	e.charge_cd = maxf(e.charge_cd, HOLD); e.attack_t = maxf(e.attack_t, HOLD); e.pounce_cd = maxf(e.pounce_cd, HOLD); e.roar_cd = maxf(e.roar_cd, HOLD); e.sg_cd = maxf(e.sg_cd, HOLD)
func placed(e: Enemies.Foe) -> void:
	if not e.animal or e.ridden or e.caged or e.release_t > 0.0: return
	if e.to_f & 1: e.alert = true
	if e.to_f & 8 and not e.angry:
		e.angry = true
		if not e.kong and e.state == "wander": e.state = "chase"
	if e.to_bs != "" and e.kneel_t <= 0.0:
		var now := at(e)
		if e.to_bs != e.to_was: e.to_was = e.to_bs; e.odd_t = c.clock; _begin(e, e.to_bs)
		elif now == e.to_bs: e.odd_t = c.clock
		elif c.clock - e.odd_t > 0.45: e.odd_t = c.clock; _begin(e, e.to_bs)
	if e.to_st != "" and e.to_st != e.to_sw: e.to_sw = e.to_st; _state(e, e.to_st)
func _state(e: Enemies.Foe, st: String) -> void:
	if e.kong or e.fury or st == e.state: return
	e.state = st; var d := Vector2(sin(e.to_yaw), cos(e.to_yaw))
	match st:
		"charge": e.state_t = 2.6; e.cx = d.x; e.cz = d.y; e.hit_done = false; Animals.cry(e)
		"recover": e.state_t = 1.0
		"stun": e.state_t = 1.1
		"flee": e.state_t = 4.0
		"roar": e.state_t = 0.8
		"wander": e.state_t = 6.0; e.wx = e.to.x + d.x * 10.0; e.wz = e.to.z + d.y * 10.0
func _begin(e: Enemies.Foe, w: String) -> void:
	if w == at(e): return
	var d := Vector2(sin(e.to_yaw), cos(e.to_yaw))
	if e.kong: _kong(e, w, d); return
	var T := e.T; e.bs = w; e.hit_done = false; e.bit = false; e.roared = false; e.tossed = false
	match w:
		"aim": e.bt = 0.75
		"rush":
			e.bt = 6.0 if e.type == "buffalo" else 4.0; e.cx = d.x; e.cz = d.y; e.pin_t = 0.0; Snd.play("roar_" + str(T.roar), 1.0, e.pos)
			if e.type == "buffalo": e.yaw = e.to_yaw
		"daze": e.bt = 1.3
		"gape": e.bt = 0.42 if e.type == "lionM" else 0.6; e.bt_max = e.bt; Animals.cry(e, "snap")
		"snap": e.bt = 0.13
		"roar": e.bt = Animals.ROAR_T if e.type == "lionM" else 1.15
		"brake": e.bt = 0.4; e.bt_max = 0.4; e.v0 = T.run * 1.05
		"flick": e.bt = 0.3
		"recover": e.bt = 0.9 if e.type == "rhino" else 0.55
		"stun": e.bt = 1.1
		"run": e.bt = 3.0; e.cx = d.x; e.cz = d.y; Snd.play("roar_cat", 1.0, e.pos)
		"pass": e.pass_v = T.run; e.bit = true
		"turn": e.bt = 0.5
		"rear": e.bt = 0.45
		"swing": e.bt = 0.16
		"walk", "mwalk": e.bt = 5.0; e.wx = e.to.x + d.x * 8.0; e.wz = e.to.z + d.y * 8.0
		"graze", "mgraze": e.bt = 4.0
		"flee": e.bt = 4.0; e.fx_ = d.x; e.fz_ = d.y; e.zig_t = 0.3
		"sback": e.bt = 0.85
		"sram": e.bt = 2.0
		"sbite": e.bt = 0.45
		"swait": e.bt = 4.0; e.wx = e.to.x; e.wz = e.to.z
func _kong(e: Enemies.Foe, w: String, d: Vector2) -> void:
	var k := e.k; var K: Dictionary = Animals.KONG.boss if e.boss else Animals.KONG.minion
	if k.is_empty() or w in ["crouch", "air", "land", "drop"] or w.begins_with("c") and w != "chase" and w != "charge": return   # (a leap is told by itself, below; a cage's ways are each copy's own)
	if k.mode in ["crouch", "air", "drop"]: return
	k.mode = w; k.t = 0.0; k.hit = false
	match w:
		"charge": k.cx = d.x; k.cz = d.y; e.yaw = e.to_yaw
		"windup": Snd.play("roar_grunt", 1.0, e.pos)
		"punch", "spunch": k.combo = 3
		"stagger": k.rec = 0.45 if e.boss else 2.2
		"recover": k.rec = K.recover
		"beat": k.called = true
		"wander": k.wx = e.to.x + d.x * 8.0; k.wz = e.to.z + d.y * 8.0; k.sit = 0.0

# ---------------- riding ----------------
## you are up on one: yours to keep, till you get off it
func on(e: Enemies.Foe) -> void: riders[e.nid] = c.me; e.whom = c.me; say(["on", e.nid])
func off(e: Enemies.Foe) -> void:
	riders.erase(e.nid)
	if c.tells(): say(["off", e.nid])
func gone(seat: int) -> void:
	for id: int in riders.keys():
		if riders[id] == seat: _off(id)
func _on(id: int, from: int) -> void:
	var e: Enemies.Foe = c.by.get(id)
	if e == null or not e.alive: return
	if an.m == e:   # (two of us at once: the lower seat keeps it)
		if from > c.me: return
		c.applying = true; an.ride_off(true, "%s 먼저 탔습니다" % Races.josa(c.name_of(from), "이가")); c.applying = false
	riders[id] = from; e.whom = from; e.heard = -1.0; e.ridden = true; e.bs = "ride"; e.state = "wander"; e.windup = 0.0; e.kneel_t = 0.0; e.vel = Vector3.ZERO; an._rest(e); e.bar.visible = false; Snd.play("roar_" + str(e.T.roar), 1.0, e.pos)
	if not e.tamed: e.tamed = true; c.who = from; c.game.tame(e); c.who = -1
func _off(id: int) -> void:
	riders.erase(id); var e: Enemies.Foe = c.by.get(id)
	if e != null and e.alive and e != an.m: c.applying = true; an._free(e); c.applying = false

func step(dt: float) -> void:
	for id: int in riders:   # (under a friend: where he has ridden it, on its legs)
		var e: Enemies.Foe = c.by.get(id)
		if riders[id] == c.me or e == null or not e.alive: continue
		var was := e.pos; c.pull(e, e.yaw); an._gait(e, Vector2(e.pos.x - was.x, e.pos.z - was.z).length() / maxf(dt, 0.001), dt); e.g.position = e.pos; e.g.rotation.y = e.yaw
	if not c.host: return
	_t -= dt; _clock -= dt
	if tw != null and _t <= 0.0:
		_t = TOWER_T
		if tw.hp != _hp and tw.standing: _hp = tw.hp; say(["tower", tw.hp])
	if _clock <= 0.0: _clock = 5.0; say(["clock", lab.t if lab != null else tw.t if tw != null else 0.0])

func noise(at_: Vector3, r: float) -> void:
	if c.clock - _loud < 0.25: return
	_loud = c.clock; say(["noise", at_, r])
var _loud := -9.0

func made(e: Enemies.Foe, _a: Array) -> void:
	if e.kong and e.minion: e.k = an.dropping(); e.lod = 0.0; c.game.goal += 1

func word(from: int, what: String, l: Array) -> void:
	match what:
		"on": _on(int(l[0]), from)
		"off": _off(int(l[0]))
		"noise":
			c.applying = true
			for e in c.en.list:
				var d := Vector2(e.pos.x - l[0].x, e.pos.z - l[0].z).length()
				if e.alive and e.animal and d < float(l[1]): an.hear(e, d)
			c.applying = false
		"roar", "leap", "called":
			var e: Enemies.Foe = c.by.get(int(l[0]))
			if e == null or not e.alive: return
			match what:
				"roar": an.king_roar(e, true)
				"called": an._called(int(l[1]))
				"leap":
					if not e.k.is_empty(): e.k.mode = "crouch"; e.k.t = 0.0; e.k.hit = false; e.k.tgx = float(l[1]); e.k.tgz = float(l[2]); an.warn(e.k.tgx, e.k.tgz, Animals.SLAM_R)
		_:
			if from == 0: _host(what, l)
func _host(what: String, l: Array) -> void:
	match what:
		"open", "reach":
			if lab == null or int(l[0]) < 0 or int(l[0]) >= lab.cages.size(): return
			var g: Dictionary = lab.cages[int(l[0])]
			if what == "open" and not g.open: g.held = false; lab.open(g)
			elif what == "reach": lab._reach_for(g)
		"clock":
			if lab != null and absf(lab.t - float(l[0])) > 0.25: lab.t = float(l[0])
			elif tw != null and not tw.stampede and absf(tw.t - float(l[0])) > 0.25: tw.t = float(l[0])
		"stampede": if tw != null: tw.go()
		"tower": if tw != null: tw.hp = float(l[0])
		"down": if tw != null: tw.hp = 0.0; tw.collapse()
