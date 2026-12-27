class_name ModeLone
extends RealmMode
## Stage 6 fought on your own (단독 모드, 1.101.0, its law: Law): you, as the people you swore to and no other, against a
## stage's own enemies as they always were: 6-1's elves and their Archmage in the Silverwood, 6-B's demons and their
## Inquisitor on the caldera. Until the law came 6-1 was the swap mode (교대 모드, the owner's, 1.30.0: the four peoples in
## turn, Tab from one to the next) and 6-B was fought alone with your guns; neither can be under it.
## You are several warriors of the one people, each stepping in where the one before fell, each the health its people had in
## the swap mode since 1.36.0 (the owner's: the elf 500, the dwarf 800, the orc 1000, the demon 700). How many there are goes
## by the people (MEN: the frailer the more), so that each of them gets as far in the wood as the four peoples' four healths
## did together (measured with the fighter that plays itself, Realm.auto). The last one down is the end in the wood, which
## never took coins; on the caldera a coin gets that one up again, as it did you (Game.can_continue, revive).
## The enemies are the stage's own (Folk, Hellfolk, Enemies): each is shadowed in the battle by a fighter of theirs that has
## no body of its own (a proxy, brain "proxy"): the people's weapons strike the proxy and what strikes it strikes the elf or
## the demon; what they do to you (Player.hurt) comes to your fighter. The place's own ways (the moonwell and the portals,
## the lava, the gates and the chains) are the stage's as they are for one player: ElfWood.update, Caldera.update

const HP := {"elf": 500.0, "dwarf": 800.0, "orc": 1000.0, "demon": 700.0}   # a warrior's health, by people (1.36.0, the owner's)
const MEN := {"elf": 7, "dwarf": 5, "orc": 5, "demon": 6}        # how many warriors there are in the wood, by people
const MEN_HELL := {"elf": 3, "dwarf": 2, "orc": 2, "demon": 3}   # ...and on the caldera (fewer to fight, and there are coins)
const NEXT_SAFE := 0.5      # the next one steps in: out of harm's way this long (as a coin's)
const MID := 0.55           # a fighter's middle, of its height (Realm.Fighter.feet_mid)

var lives := 1              # the warriors not fallen yet, the one you are among them
var of := 1                 # ...of how many
var hell := false           # on 6-B's caldera (from Realm.create: the briefing and the record ask before the start)
var proxies := {}           # an enemy's instance id -> the fighter that shadows it
var puffs := {}             # a puffball's crate -> the made thing the people's weapons strike
var falls := 0
var owed := {}; var _owe_t := 0.0             # 협동: what burns them, gathered for a moment before it is told (_owe)
var graph_key := -1         # (your fighter playing itself, on the caldera: the lava's state its ways were made for)

func lineup() -> bool: return false
func fighting() -> bool: return phase == "fight"
func held(_f: Realm.Fighter) -> bool: return phase == "end"
func rooted() -> bool: return phase == "end"
func altar_ok() -> bool: return false
func circles() -> bool: return false   # (the place's own, as for one player: ElfWood.update, Caldera.update)
func altar_why() -> String: return "단독 모드에는 룬 제단이 없습니다"
func back_time(_f: Realm.Fighter) -> float: return 0.0
func down_line(_f: Realm.Fighter) -> String: return "전사들이 모두 쓰러졌습니다"
func amp_owner() -> String: return "us"     # (the amplifying circle, the hellfire rings: your shots, as they were for your guns)
func record_key() -> String: return "t16" if hell else "t10"   # (the stage's own best time: the stage is what is won)
func mode_name() -> String: return "단독 모드" if Coop.crew == null else "협동"
func pause_line() -> String:
	if rm.me == null: return mode_name()
	return mode_name() + " · " + str(Races.R[rm.me.race].name) + " · 남은 전사 %d" % lives
func music_set() -> String: return "rt" if hell else "rf"

func start() -> void:
	set_phase("fight")
	hell = hell or rm.altar != null; of = men_of(rm.me.race, hell) if rm.me != null else 1; lives = of; falls = 0
	var me := rm.me
	if me != null:
		me.max_hp = float(HP[me.race]); me.hp = me.max_hp
		if rm.player != null: rm.player.max_hp = me.max_hp; rm.player.hp = me.hp; rm.player.realm_hurt = _struck_you
	_proxies(); _things()

static func men_of(race: String, hell_: bool) -> int: return int((MEN_HELL if hell_ else MEN)[race])

## the enemies still standing, and the ones called up later: each shadowed by a fighter of theirs
func _proxies() -> void:
	if rm.en == null: return
	for e in rm.en.list:
		if e.alive and e.folk and not proxies.has(e.get_instance_id()): _proxy(e)

func _proxy(e) -> Realm.Fighter:
	var f := Realm.Fighter.new(); rm._id += 1; f.id = rm._id; f.team = "them"; f.race = "demon" if hell else "elf"; f.me = false; f.name = str(e.name)
	f.brain = {"mon": "proxy", "proxy": e}
	# its head: where its weak part is (a ball, as a fighter's head is)
	var hp_y := float(e.H) * 0.9; var hr := 0.18
	for p in e.parts:
		if p.weak: hp_y = float(p.o.y) * float(e.scale); hr = float(p.r) * float(e.scale); break
	f.eye = hp_y + (float(e.H) * MID if e.fly else 0.0); f.head = hr
	_sync(f, e)
	rm.all.push_back(f); proxies[e.get_instance_id()] = f
	return f

func _sync(f: Realm.Fighter, e) -> void:
	f.pos = e.pos - Vector3(0, float(e.H) * MID if e.fly else 0.0, 0)   # (a flier's place is its middle, a fighter's his feet)
	f.yaw = e.yaw; f.aim = Vector3(-sin(e.yaw), 0.0, -cos(e.yaw)); f.R = float(e.R); f.H = float(e.H)
	f.max_hp = float(e.max_hp); f.hp = maxf(0.0, float(e.hp)); f.alive = e.alive

## the gravity-spore puffballs (crates, burst by a hit): made things the people's weapons strike as well
func _things() -> void:
	if rm.wood == null: return
	for q: Dictionary in rm.wood.puffs:
		var c = q.c
		if c == null or puffs.has(c) or bool(c.dead): continue
		var th := {"kind": "puff", "pos": Vector3(float(c.x), float(c.y), float(c.z)), "r": 0.55, "h": 1.0, "hp": 1.0, "team": "them", "made": false}
		th.dead = _puff_burst.bind(c)
		puffs[c] = rm.kit.add_thing(th)

func _puff_burst(_by, c: Dictionary) -> void:
	if rm.game != null and rm.game.world != null and not bool(c.dead): rm.game.world.damage_crate(c, 999.0, Vector3(float(c.x), float(c.y) + 0.6, float(c.z)))

func update(_dt: float) -> void:
	if rm.game != null and bool(rm.game.ended) and phase != "end": set_phase("end")
	# the proxies follow the ones they shadow; a fallen one's goes with it
	for id in proxies.keys():
		var f: Realm.Fighter = proxies[id]; var e = f.brain.proxy
		if e == null or not e.alive: f.alive = false; rm.all.erase(f); proxies.erase(id); continue
		_sync(f, e)
	_proxies()
	var ks := puffs.keys(); var vs := puffs.values(); var out := false   # (side by side: a crate is a Dictionary, looked for by what is in it, and that changes as its puffball bursts)
	for i in ks.size():
		if bool(ks[i].dead): vs[i].hp = 0.0   # (burst by a foot, a blast, a friend: nothing left there to strike)
		out = out or float(vs[i].hp) <= 0.0
	if out:
		puffs.clear()
		for i in ks.size(): if float(vs[i].hp) > 0.0: puffs[ks[i]] = vs[i]
	_things()
	if rm.co != null:
		_owe_t -= _dt
		if _owe_t <= 0.0:
			_owe_t = 0.15
			for id in owed.keys(): _settle(id)
	if rm.auto and not hell and not _floor: _floor = true; rm.ai.build_graph()
	if rm.auto and hell:   # (your fighter playing itself: its ways about the caldera change as the lava rises)
		var k := CalderaField.key_of(rm.altar)
		if k != graph_key: graph_key = k; rm.ai.build_graph()
		if rm.me != null and rm.me.alive and rm.me.pos.y < rm.altar.lava_y + 0.1: _out_of_lava(rm.me)

## a blow on an enemy's proxy is a blow on the enemy: through the stage's own reckoning (Enemies.damage: its kill, its pay,
## its feed), and the realm's own for you (the gauge, the marks over the view, a kill's due)
func proxy_hurt(v: Realm.Fighter, dmg: float, elem: String, by: Realm.Fighter, o := {}) -> float:
	var e = v.brain.get("proxy")
	if e == null or not e.alive or dmg <= 0.0 or (by != null and by.team == v.team): return 0.0
	var head := float(o.get("head", 1.0)); var dot: bool = o.get("dot", false)
	var d := dmg * (1.0 if o.get("fixed", false) else head)
	if dot and rm.co != null: return _owe(v, d, by, o)
	var at: Vector3 = o.get("at", v.feet_mid()); var from: Vector3 = o.get("from", by.eye_at() if by != null else at)
	var dir := at - from; dir.y = 0.0; dir = dir.normalized() if dir.length() > 0.01 else Vector3(0, 0, -1)
	if by != null and by.me: rm.en.yours = true
	var killed: bool = rm.en.damage(e, d, at, dir, head > 1.0, dot)
	rm.en.yours = false
	v.hp = maxf(0.0, float(e.hp))
	if not e.alive: v.alive = false
	if by != null:
		by.dealt += d; rm.gain(by, d * float(Races.GAUGE.dmg)); by.fired_t = 0.0
		if by.me and not dot:
			rm.marks.push_back({"t": 0.0, "head": head > 1.0, "dmg": d}); Snd.play("rm_head" if head > 1.0 else "rm_hit", 0.7)
			rm.fight_t = 0.0
		if killed: _credit(by, o)
	rm.note(["hurt", v.id, by.id if by != null else 0, d, elem, str(o.get("src", ""))])
	return d

## 협동: a burn's, a beam's, a field's ticks come every frame, and each blow is a letter to the others: gathered for a moment, or
## till they are what is left of it
func _owe(v: Realm.Fighter, d: float, by: Realm.Fighter, o: Dictionary) -> float:
	var q: Array = owed.get_or_add(v.id, [v, 0.0, by, o]); q[1] = float(q[1]) + d; q[2] = by; q[3] = o
	if by != null: by.dealt += d; rm.gain(by, d * float(Races.GAUGE.dmg)); by.fired_t = 0.0
	if float(q[1]) >= float(v.brain.proxy.hp): _settle(v.id)
	return d
func _settle(id: int) -> void:
	var q: Array = owed[id]; owed.erase(id); var v: Realm.Fighter = q[0]; var by: Realm.Fighter = q[2]; var o: Dictionary = q[3]; var e = v.brain.get("proxy")
	if e == null or not e.alive or bool(rm.game.ended): return
	var at: Vector3 = o.get("at", v.feet_mid()); var from: Vector3 = o.get("from", by.eye_at() if by != null else at); var dir := at - from; dir.y = 0.0; dir = dir.normalized() if dir.length() > 0.01 else Vector3(0, 0, -1)
	if by != null and by.me: rm.en.yours = true
	var killed: bool = rm.en.damage(e, float(q[1]), at, dir, false, true)
	rm.en.yours = false; v.hp = maxf(0.0, float(e.hp))
	if not e.alive: v.alive = false
	if killed and by != null: _credit(by, o)

## what a kill brings the one who made it (as Realm.down gives it): the gauge, the orc's lust, an elf's head shot's refund,
## the orc's dash back after a blow of the sword, his ultimate a little longer
func _credit(by: Realm.Fighter, o: Dictionary) -> void:
	by.kills += 1; by.bonus = mini(3, by.bonus + 1)
	rm.gain(by, float(Races.GAUGE.kill)); rm.add_stack(by)
	if by.race == "elf" and float(o.get("head", 1.0)) > 1.0: by.skill_t = maxf(0.0, by.skill_t - float(Races.SKILL.elf.refund))
	if by.race == "orc" and bool(o.get("melee", false)): by.skill_t = 0.0; by.skill_n = 1
	if by.race == "orc" and by.ult_t > 0.0 and by.ult_more < int(Races.ULT.orc.more_n): by.ult_more += 1; by.ult_t += float(Races.ULT.orc.more)
	if by.rune("orc_roar"): rm.heal(by, float(Races.RUNE.roar_heal), by)

## a blow of the stage's on you (Player.hurt, in the realm: an elf's arrow, a demon's halberd, the lava): on your fighter
func _struck_you(dmg: float, from: Vector3, _zone: String) -> void:
	var me := rm.me
	if me == null or not me.alive: return
	rm.hurt(me, maxf(1.0, dmg), "physical", null, {"from": from})   # (a frame in a fire too: one at least, as Player.hurt reckons it)
	if rm.player != null: rm.player.hp = maxf(0.0, me.hp)

## a warrior falls: the next of them steps in where it fell, there and then, whole and its weapon full, with the gauge and
## the bombs as they were (Realm.down leaves you on your feet when this has you up again); the last of them down and the
## stage is lost, unless it is one a coin goes on with (6-B: Game.over holds it over the continue screen)
func on_down(v: Realm.Fighter, _by: Realm.Fighter) -> void:
	if not v.me or rm.game == null or bool(rm.game.ended): return
	falls += 1; lives -= 1
	if lives <= 0:
		if rm.co == null: set_phase("end")   # (협동: the others fight on)
		rm.game.over("dead"); return
	var bombs := v.bombs; var bomb_t := v.bomb_t
	rm.mend(v); v.max_hp = float(HP[v.race]); v.hp = v.max_hp; v.bombs = bombs; v.bomb_t = bomb_t; v.inv = NEXT_SAFE
	if rm.player != null: rm.player.max_hp = v.max_hp; rm.player.hp = v.hp
	_step_in(v)
	if rm.co != null: rm.co.did(["next", lives])
	rm.game.say_banner(Races.josa(str(Races.R[v.race].name) + " 전사", "이가") + " 쓰러졌습니다", "다음 전사가 이어받습니다 · 남은 전사 %d" % lives, 2.0)
	rm.note(["next", v.race, lives])

## up again with a coin (Game.revive), where you fell: whole, the weapon full, nothing on you
func revive(safe: float) -> void:
	var me := rm.me
	if me == null: return
	lives = maxi(1, lives); set_phase("fight")
	rm.mend(me); me.max_hp = float(HP[me.race]); me.hp = me.max_hp; me.inv = safe
	if rm.player != null: rm.player.out = false; rm.player.max_hp = me.max_hp; rm.player.hp = me.hp

func _step_in(me: Realm.Fighter) -> void:
	Snd.play("rm_spawn", 0.7)
	if rm.fx == null: return
	var col := Color(str(Races.R[me.race].col))
	for i in 14: var a := i * TAU / 14.0; rm.fx.glow(me.pos + Vector3(cos(a) * 0.7, 0.2, sin(a) * 0.7), Vector3(0, 2.2, 0), 0.5, 0.18, 0.04, Color(col, 0.85), 0.0, 1.0)

## a warrior's giant turret here (1.102.0): the stage's enemies strike it and are drawn to it (Folk). Its health so that the
## thick of a fight (some 750 off it in its twelve seconds, by the bots) all but breaks it, unless it is mended
const TOWER_HP := 1000.0
func tower_hp(_f: Realm.Fighter) -> float: return TOWER_HP
func tower_up(th: Dictionary) -> void:
	var b: RuneTower.Body = th.body
	if (th.by as Realm.Fighter).brain.has("pal"):   # (협동: a friend's: what strikes it is told by his copy)
		b.strike = func(_dmg: float, _at: Vector3, _from: Vector3) -> void: pass
		return
	b.strike = func(dmg: float, at: Vector3, _from: Vector3) -> void: rm.kit.hurt_thing(th, dmg, "fire" if hell else "arcane", null, at)
	if rm.en != null: rm.en.tower = b

## the proxies are only seen as the ones they shadow (the stage draws those)
func place(f: Realm.Fighter, _dt: float) -> bool: return f.brain.has("proxy")
func turn(_f: Realm.Fighter, _dt: float) -> void: pass   # (their minds are the stage's: Folk, Hellfolk)

# ---------------- your fighter playing itself (Realm.auto: the checks) ----------------
const STRIKE := {"elf": 60.0, "dwarf": 12.5, "orc": 24.0, "demon": 42.0}   # how far each strikes from
var _prey: Realm.Fighter = null; var _spot = null; var _spot_t := 0.0; var _vain := {}   # whom it goes for, the place it can strike them from; the places it could not after all
## the wood's floor off the paths as well, a place every seven metres and the ways between them (the graph the team battles
## walk by keeps to the paths: the elves do not)
var _floor := false
func extra_nodes() -> Dictionary:
	var out := {}
	if not rm.auto or hell: return out
	for i in 24:
		for j in 8:
			var x := ElfWood.X0 + 5.0 + i * 7.0; var z := -24.5 + j * 7.0; var y := Phys.ground_at(x, 3.4, z, 0.3)
			if x < 112.0 and y > -0.5 and Phys.collide_at(x, y + 0.05, z, Player.R, Player.HEIGHT) == null: out["fl_%d_%d" % [i, j]] = Vector3(x, y, z)
	return out
func extra_edges() -> Array:
	var out := []; var mine := extra_nodes(); var paths := {}
	if mine.is_empty(): return out
	for k: String in RealmAI.NODES: var q: Array = RealmAI.NODES[k]; paths[k] = Vector3(q[0], Phys.ground_at(q[0], float(q[1]) + 0.45, q[2], 0.3), q[2])
	for k: String in mine:
		var c := k.split("_"); var a: Vector3 = mine[k]
		for d: Array in [[1, 0], [0, 1], [1, 1], [1, -1]]:
			var o := "fl_%d_%d" % [int(c[1]) + int(d[0]), int(c[2]) + int(d[1])]
			if mine.has(o) and rm.ai.walkable(a, mine[o]): out.push_back([k, o])
		for p: String in paths:
			if a.distance_to(paths[p]) < 8.0 and rm.ai.walkable(a, paths[p]): out.push_back([k, p])
	return out
## the others, the nearest first (up: how much dearer a metre of stairs is than one of ground; last: the boss's own)
func _them_from(f: Realm.Fighter, up: float, last: float) -> Array:
	var them := []
	for o: Realm.Fighter in rm.all:
		if o.team == f.team or not o.alive: continue
		var e = o.brain.get("proxy")
		them.push_back([Vector2(o.pos.x - f.pos.x, o.pos.z - f.pos.z).length() + absf(o.pos.y - f.pos.y) * up + (last if e != null and e.boss else 0.0), o])
	them.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	return them
## whom it strikes: the nearest it sees, however many nearer ones it does not
func focus(f: Realm.Fighter):
	if not rm.auto: return null
	for q: Array in _them_from(f, 1.0, 0.0):
		if float(q[0]) > float(STRIKE[f.race]) + 6.0: return null
		if rm.kit.sees(f, q[1]): return q[1]
	return null
## where it goes: the nearest place of the ways it can strike one of them from (nothing between: those in the trees' watch
## posts are out of sight from right under them), the boss last; kept to till it is there or they have fallen
func goal(f: Realm.Fighter) -> Dictionary:
	if _prey != null and _prey.alive and _spot != null and rm.clock < _spot_t:
		if f.pos.distance_to(_prey.pos) < float(STRIKE[f.race]) and rm.kit.sees(f, _prey): return {"at": f.pos, "near": 0.4}
		if f.pos.distance_to(_spot) > 0.7: return {"at": _spot, "near": 0.4, "y": true}
		_vain[[_spot, _prey.id]] = rm.clock + 25.0
	_prey = null; _spot = null
	var them := _them_from(f, 3.0, 500.0)
	if them.is_empty(): return {}
	for q: Array in them.slice(0, 8):
		var at = _struck_from(f, q[1])
		if at != null: _prey = q[1]; _spot = at; _spot_t = rm.clock + 5.0 + f.pos.distance_to(at) * 0.6; return {"at": at, "near": 0.4, "y": true}
	return {"at": (them[0][1] as Realm.Fighter).pos, "near": 4.0}
## the lava has it (scalded as you are, Caldera._you): out on the nearest stone, where you would steer as it throws you up
func _out_of_lava(f: Realm.Fighter) -> void:
	var best = null; var bd := INF
	for n: Vector3 in rm.ai.nodes.values():
		if n.y > rm.altar.lava_y + 0.6 and f.pos.distance_to(n) < bd: bd = f.pos.distance_to(n); best = n
	if best == null or rm.player == null or float(rm.altar._scald) <= 0.0: return
	f.pos = best; f.vel = Vector3.ZERO; f.vy = 0.0; rm.player.pos = best; rm.player.vel = Vector3.ZERO; rm.astray(f)
func _struck_from(f: Realm.Fighter, o: Realm.Fighter):
	var far := float(STRIKE[f.race]); var mid := o.feet_mid()
	if f.pos.distance_to(o.pos) < far and rm.kit.sees(f, o): return f.pos
	var best = null; var bd := INF
	for n: Vector3 in rm.ai.nodes.values():
		var d := f.pos.distance_to(n) + absf(n.y - f.pos.y) * 3.0
		if d < bd and n.distance_to(o.pos) < far and float(_vain.get([n, o.id], 0.0)) < rm.clock and Phys.line_of_sight(n + Vector3(0, f.eye, 0), mid): bd = d; best = n
	return best

# ---------------- the screens ----------------
func _place_name() -> String: return "심연의 제단" if hell else "은빛 경계림"
func _them() -> String: return "악마" if hell else "엘프"
func _left() -> int:
	var n := 0
	if rm.en != null:
		for e in rm.en.list:
			if e.alive and e.folk: n += 1
	return n

func hud() -> Dictionary:
	var me := rm.me; var men := []
	for i in of:   # the warriors: the fallen, the one you are, the ones waiting
		var on := i == of - lives and me != null and me.alive; var up := i >= of - lives and (on or i > of - lives or (me != null and me.alive))
		men.push_back({"me": on, "alive": up, "hp": (maxf(0.0, me.hp) if on else float(HP[me.race])) if up and me != null else 0.0, "q": (clampf(me.hp / me.max_hp, 0.0, 1.0) if on else 1.0) if up and me != null else 0.0})
	var H := {"lone": true, "title": "스테이지 %s · %s" % ["6-B" if hell else "6-1", mode_name()], "place": _place_name(), "race": me.race if me != null else Realm.picked_race(), "men": men, "lives": lives, "of": of,
		"clock": float(rm.game.stats.time) if rm.game != null else rm.clock}
	H.sub = "%s %d 남음" % [_them(), _left()]
	var B = rm.game.boss if rm.game != null else null
	if B != null and B.alive and B.alert: H.boss = {"name": str(B.name), "q": clampf(float(B.hp) / float(B.max_hp), 0.0, 1.0)}
	return H

func brief_line() -> String: return line_of(rm.me.race if rm.me != null else Realm.picked_race(), hell)
static func line_of(race: String, hell_: bool) -> String:
	return "%s 혼자 싸움 · 전사 %d명이 차례로 (한 명의 체력 %d) · 모두 쓰러지면 %s" % [Races.josa(str(Races.R[race].name), "으로"), men_of(race, hell_), int(HP[race]), "코인으로 이어하기" if hell_ else "끝"]
func brief() -> Array:
	var r := rm.me.race if rm.me != null else Realm.picked_race()
	var out := ["전장에는 나 혼자 · 고른 종족인 %s 그 무기와 기술로만 싸웁니다" % Races.josa(str(Races.R[r].name), "으로"),
		"같은 종족의 전사 %d명이 차례로 싸웁니다 · 한 명의 체력 %d · 쓰러진 자리에서 다음 전사가 온전한 체력으로 이어받습니다 · %s" % [men_of(r, hell), int(HP[r]), "모두 쓰러지면 코인으로 이어하기" if hell else "모두 쓰러지면 끝"]]
	if hell: return out + ["악마를 모두 쓰러뜨리면 클리어 · 절반이 쓰러지면 용암이 차오릅니다 · 세 마리마다 회복 물약",
		"혈약의 차원문은 체력 35를 받고 회랑으로 보내 줍니다 · 쇠사슬은 곁에서 점프를 누르고 있으면 타고 오릅니다"]
	return out + ["엘프 60명과 탑 꼭대기의 대마법사 · 대마법사를 쓰러뜨리고 보물상자를 열면 클리어",
		"회복은 달샘에서" + (" · 불로 입힌 피해 일부도 되찾습니다" if r == "demon" else "")]
