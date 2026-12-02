class_name ModeSwap
extends RealmMode
## 6-1's swap mode (교대 모드, the owner's, 1.30.0): the Silverwood's elves and their Archmage as they always were, and you
## alone against them, not with your guns but as the four peoples in turn. You start as the elf; Tab (or 1 to 4, or the
## touch button) makes you the dwarf, the orc or the demon where you stand, with that people's weapon and ways. Only you
## are on the field. Each people has its own health (1.36.0, the owner's: the elf 500, the dwarf 800, the orc 1000, the
## demon 700; one thousand the four shared up to 1.35.0), kept as it was while it waits. A people that falls is out for
## good, and the next of the four still standing takes its place there and then; the last of them down and the stage is
## lost. The moonwell mends the one you are. The Archmage down and his chest opened: the stage is won, as it always was.
## The elves are the wood's own (Folk, Enemies): each is shadowed in the battle by a fighter of theirs that has no body of
## its own (a proxy, brain "proxy"): the peoples' weapons strike the proxy and what strikes it strikes the elf; what the elves
## do to you (Player.hurt) comes to your fighter. Each people keeps its own weapon, Shift and cooldowns while it waits
## (they go on cooling the while): swapping fills nothing

const HP := {"elf": 500.0, "dwarf": 800.0, "orc": 1000.0, "demon": 700.0}   # each people's own health (1.36.0, the owner's)
const SWAP_CD := 1.0        # seconds between two swaps
const START := "elf"
const CARRY := ["ammo", "reload_t", "heat", "seal_t", "alt_cd", "skill_n", "skill_t"]   # what each people keeps while it waits

var proxies := {}           # an elf's instance id -> the fighter that shadows it
var kept := {}              # a people's own state while it waits: CARRY, and when it was left ("at")
var hp_of := {}             # each people's health as it was left (the one you are: your fighter's own)
var fallen := {}            # the peoples that fell: out for good
var puffs := {}             # a puffball's crate -> the made thing the peoples' weapons strike
var swap_t := 0.0
var swaps := 0
var falls := 0

func lineup() -> bool: return false
func first_race() -> String: return START
func fighting() -> bool: return phase == "fight"
func held(_f: Realm.Fighter) -> bool: return phase == "end"
func rooted() -> bool: return phase == "end"
func altar_ok() -> bool: return false
func circles() -> bool: return false   # (the well and the portals are the wood's, as for one player of old: ElfWood.update)
func altar_why() -> String: return "교대 모드에는 룬 제단이 없습니다"
func back_time(_f: Realm.Fighter) -> float: return 0.0
func down_line(_f: Realm.Fighter) -> String: return "교대 모드는 네 종족이 모두 쓰러지면 끝입니다"
func amp_owner() -> String: return "us"     # (the amplifying circle: your shots, as it was for your guns)
func record_key() -> String: return "t10"   # (the stage's own best time: the stage is what is won)
func mode_name() -> String: return "교대 모드"
func pause_line() -> String: return "교대 모드 · " + str(Races.R[rm.me.race].name) if rm.me != null else "교대 모드"
func music_set() -> String: return "rf"

func start() -> void:
	set_phase("fight")
	var me := rm.me
	hp_of = HP.duplicate(); fallen.clear()
	if me != null:
		me.max_hp = float(HP[me.race]); me.hp = me.max_hp
		if rm.player != null: rm.player.max_hp = me.max_hp; rm.player.hp = me.hp; rm.player.realm_hurt = _struck_you
	_proxies(); _things()

## the next of the four after this one in Tab's order (elf, dwarf, orc, demon, and round) that has not fallen; "" if none
func next_up(race: String) -> String:
	var i := Races.ORDER.find(race)
	for k in range(1, Races.ORDER.size()):
		var r: String = Races.ORDER[(i + k) % Races.ORDER.size()]
		if not bool(fallen.get(r, false)): return r
	return ""

## how many of the four have not fallen
func standing() -> int: return Races.ORDER.filter(func(r): return not bool(fallen.get(r, false))).size()

## the elves still standing, and the ones the wood calls up later: each shadowed by a fighter of theirs
func _proxies() -> void:
	if rm.en == null: return
	for e in rm.en.list:
		if e.alive and e.folk and not proxies.has(e.get_instance_id()): _proxy(e)

func _proxy(e) -> Realm.Fighter:
	var f := Realm.Fighter.new(); rm._id += 1; f.id = rm._id; f.team = "them"; f.race = "elf"; f.me = false; f.name = str(e.name)
	f.brain = {"mon": "proxy", "proxy": e}
	# its head: where the elf's weak part is (a ball, as a fighter's head is)
	var hp_y := float(e.H) * 0.9; var hr := 0.18
	for p in e.parts:
		if p.weak: hp_y = float(p.o.y) * float(e.scale); hr = float(p.r) * float(e.scale); break
	f.eye = hp_y; f.head = hr
	_sync(f, e)
	rm.all.push_back(f); proxies[e.get_instance_id()] = f
	return f

func _sync(f: Realm.Fighter, e) -> void:
	f.pos = e.pos; f.yaw = e.yaw; f.aim = Vector3(-sin(e.yaw), 0.0, -cos(e.yaw)); f.R = float(e.R); f.H = float(e.H)
	f.max_hp = float(e.max_hp); f.hp = maxf(0.0, float(e.hp)); f.alive = e.alive

## the gravity-spore puffballs (crates, burst by a hit): made things the peoples' weapons strike as well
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

func update(dt: float) -> void:
	swap_t = maxf(0.0, swap_t - dt)
	if rm.game != null and bool(rm.game.ended) and phase != "end": set_phase("end")
	# the proxies follow their elves; a fallen elf's goes with it
	for id in proxies.keys():
		var f: Realm.Fighter = proxies[id]; var e = f.brain.proxy
		if e == null or not e.alive: f.alive = false; rm.all.erase(f); proxies.erase(id); continue
		_sync(f, e)
	_proxies()
	for c in puffs.keys():
		if bool(c.dead) or float(puffs[c].hp) <= 0.0: puffs.erase(c)
	_things()
	# Tab: the next people still standing; 1 to 4: that one (in the peoples' order: elf, dwarf, orc, demon)
	var want := ""
	if rm.press.has("switch") and rm.me != null and rm.me.alive and phase == "fight":
		want = next_up(rm.me.race)
		if want == "" and rm.game != null: rm.game.say_hint("교대할 종족이 남지 않았습니다", 1.2)
	for i in Races.ORDER.size():
		if rm.press.has("switch_%d" % i): want = Races.ORDER[i]
	if want != "": swap(want)

## turn into another of the four where you stand: its body's size, its own health and its weapon as you left them (the
## weapon cooled the while), the gauge and the bombs the four share. false (and why, on the screen) when it cannot be now
func swap(race: String) -> bool:
	var me := rm.me
	if me == null or not me.alive or race == me.race or not Races.ORDER.has(race) or phase != "fight": return false
	var why := ""
	if bool(fallen.get(race, false)): why = Races.josa(str(Races.R[race].name), "은는") + " 쓰러져서 고를 수 없습니다"
	elif swap_t > 0.0: why = "교대 대기 %.1f초" % swap_t
	elif me.ult_t > 0.0 or me.cast_t > 0.0: why = "비전 비기 중에는 교대할 수 없습니다"
	elif me.dash_t > 0.0 or me.leaping: why = "이동기 중에는 교대할 수 없습니다"
	elif me.stun_t > 0.0: why = "경직 중에는 교대할 수 없습니다"
	if why != "":
		if rm.game != null: rm.game.say_hint(why, 1.2)
		return false
	_turn_into(me, race); swaps += 1
	if rm.game != null: rm.game.say_hint("%s(으)로 교대 · 체력 %d" % [str(Races.R[race].name), ceili(me.hp)], 1.2)
	return true

## you become another of the four where you stand (a swap, or a fallen one's place taken): its body, its own health as it
## was left, its weapon as it was left and cooled since; the gauge and the bombs the four share go with you. The one you
## were waits with its health and its weapon kept, unless it fell
func _turn_into(me: Realm.Fighter, race: String) -> void:
	var was := me.race; var g := me.gauge; var bombs := me.bombs; var bomb_t := me.bomb_t; var kinds := me.bomb_kinds.duplicate()
	if not bool(fallen.get(was, false)):
		hp_of[was] = me.hp
		var k := {"at": rm.clock}
		for key: String in CARRY: k[key] = me.get(key)
		kept[was] = k
	me.charge = 0.0; me.charged = false; me.beam_on = false; me.combo = 0; me.swing_t = 0.0; me.swing_hit = true
	rm.become(me, race)   # (its size, its weapon full and cold: put back as it was left, next)
	me.max_hp = float(HP[race]); me.hp = float(hp_of.get(race, HP[race])); me.gauge = g; me.bomb_kinds = kinds; me.bombs = bombs; me.bomb_t = bomb_t
	if kept.has(race): _restore(me, kept[race])
	if rm.player != null:
		rm.player.max_hp = me.max_hp; rm.player.hp = maxf(0.0, me.hp); rm.player.eye = me.eye; rm.player.air_max = rm.air_jumps(me)
	swap_t = SWAP_CD
	Snd.play("rm_spawn", 0.7)
	if rm.fx != null:
		var col := Color(str(Races.R[race].col))
		for i in 14: var a := i * TAU / 14.0; rm.fx.glow(me.pos + Vector3(cos(a) * 0.7, 0.2, sin(a) * 0.7), Vector3(0, 2.2, 0), 0.5, 0.18, 0.04, Color(col, 0.85), 0.0, 1.0)
	rm.note(["swap", was, race])

## a people's weapon as it was left, and what has cooled since: a reload that would have ended, Shift's charges come back
func _restore(me: Realm.Fighter, k: Dictionary) -> void:
	var el := maxf(0.0, rm.clock - float(k.at))
	me.ammo = int(k.ammo); me.heat = maxf(0.0, float(k.heat) * (1.0 - el / 3.0)); me.seal_t = maxf(0.0, float(k.seal_t) - el); me.alt_cd = maxf(0.0, float(k.alt_cd) - el)
	if float(k.reload_t) > 0.0:
		var r := float(k.reload_t) - el
		if r <= 0.0: me.ammo = rm.kit.mag(me); me.reload_t = 0.0
		else: me.reload_t = r
	var most := rm.kit.charges(me); var n := int(k.skill_n); var t := float(k.skill_t) - el
	while n < most and t <= 0.0:
		n += 1; t += rm.kit.skill_cd(me) if n < most else 0.0
	me.skill_n = n; me.skill_t = maxf(0.0, t) if n < most else 0.0

## a blow on an elf's proxy is a blow on the elf: through the wood's own reckoning (Enemies.damage: its kill, its pay, its
## feed), and the realm's own for you (the gauge, the marks over the view, a kill's due)
func proxy_hurt(v: Realm.Fighter, dmg: float, elem: String, by: Realm.Fighter, o := {}) -> float:
	var e = v.brain.get("proxy")
	if e == null or not e.alive or dmg <= 0.0 or (by != null and by.team == v.team): return 0.0
	var head := float(o.get("head", 1.0)); var dot: bool = o.get("dot", false)
	var d := dmg * (1.0 if o.get("fixed", false) else head)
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

## what a kill brings the one who made it (as Realm.down gives it): the gauge, the orc's lust, an elf's head shot's refund,
## the orc's dash back after a blow of the sword, his ultimate a little longer
func _credit(by: Realm.Fighter, o: Dictionary) -> void:
	by.kills += 1; by.bonus = mini(3, by.bonus + 1)
	rm.gain(by, float(Races.GAUGE.kill)); rm.add_stack(by)
	if by.race == "elf" and float(o.get("head", 1.0)) > 1.0: by.skill_t = maxf(0.0, by.skill_t - float(Races.SKILL.elf.refund))
	if by.race == "orc" and bool(o.get("melee", false)): by.skill_t = 0.0; by.skill_n = 1
	if by.race == "orc" and by.ult_t > 0.0 and by.ult_more < int(Races.ULT.orc.more_n): by.ult_more += 1; by.ult_t += float(Races.ULT.orc.more)
	if by.rune("orc_roar"): rm.heal(by, float(Races.RUNE.roar_heal), by)

## an elf's blow on you (Player.hurt, in the realm): on your fighter, the health of the people you are
func _struck_you(dmg: float, from: Vector3, _zone: String) -> void:
	var me := rm.me
	if me == null or not me.alive: return
	rm.hurt(me, dmg, "physical", null, {"from": from})
	if rm.player != null: rm.player.hp = maxf(0.0, me.hp)

## a people falls (1.36.0, the owner's): it is out for good, and the next of the four still standing takes its place where
## it fell, there and then, with its own health (Realm.down leaves you on your feet when this has you up again); the last
## of the four down and the stage is lost
func on_down(v: Realm.Fighter, _by: Realm.Fighter) -> void:
	if not v.me or rm.game == null or bool(rm.game.ended): return
	var was := v.race; fallen[was] = true; hp_of[was] = 0.0; kept.erase(was); falls += 1
	var nxt := next_up(was)
	if nxt == "": set_phase("end"); rm.game.over("dead"); return
	v.alive = true
	_turn_into(v, nxt)
	var fell := Races.josa(str(Races.R[was].name), "이가") + " 쓰러졌습니다"; var took := Races.josa(str(Races.R[nxt].name), "으로") + " 교대"
	rm.game.say_banner(fell, "%s · 남은 종족 %d" % [took, standing()], 2.0); rm.game.say_feed(fell + " · " + took)
	rm.note(["fell_swap", was, nxt])

## the proxies are only seen as the elves they shadow (the wood draws those)
func place(f: Realm.Fighter, _dt: float) -> bool: return f.brain.has("proxy")
func turn(_f: Realm.Fighter, _dt: float) -> void: pass   # (their minds are the elves': Folk)

# ---------------- the screens ----------------
func hud() -> Dictionary:
	var party := []
	var me := rm.me
	for r: String in Races.ORDER:   # (each its own health: the one you are, your fighter's; the others as they were left)
		var on: bool = me != null and me.race == r
		var hp: float = maxf(0.0, me.hp if on else float(hp_of.get(r, 0.0))) if me != null else 0.0
		var up: bool = me != null and not bool(fallen.get(r, false)) and (me.alive or not on)
		party.push_back({"race": r, "me": on, "alive": up, "hp": hp if up else 0.0, "max": float(HP[r]), "q": clampf(hp / float(HP[r]), 0.0, 1.0) if up else 0.0,
			"ult": me != null and me.gauge >= float(Races.GAUGE.max), "wait": swap_t})
	var H := {"swap": true, "title": "스테이지 6-1 · 교대 모드", "party": party, "clock": float(rm.game.stats.time) if rm.game != null else rm.clock}
	var left := 0
	if rm.en != null:
		for e in rm.en.list:
			if e.alive and e.folk: left += 1
	H.sub = "엘프 %d 남음 · Tab(1~4) 종족 교대" % left
	var B = rm.game.boss if rm.game != null else null
	if B != null and B.alive and B.alert: H.boss = {"name": str(B.name), "q": clampf(float(B.hp) / float(B.max_hp), 0.0, 1.0)}
	return H

func brief_line() -> String: return "엘프로 시작 · Tab(또는 1~4)으로 엘프·드워프·오크·악마 교대 · 체력은 종족마다 따로 (엘프 500·드워프 800·오크 1000·악마 700) · 쓰러진 종족은 빠지고 다음 종족이 이어받음 · 넷 다 쓰러지면 끝"
func brief() -> Array:
	return ["전장에는 나 혼자 · 엘프로 시작해서 Tab(또는 1~4, 터치는 교대 버튼)으로 엘프·드워프·오크·악마를 그 자리에서 바꿉니다",
		"체력은 종족마다 따로: 엘프 500 · 드워프 800 · 오크 1000 · 악마 700 · 쓰러진 종족은 빠지고 다음 종족이 그 자리에서 이어받습니다 · 넷 다 쓰러지면 끝",
		"바꾼 종족의 체력과 무기·이동기는 두고 떠난 그대로 (무기는 기다리는 동안 식고 재장전됨) · 교대는 1초에 한 번",
		"엘프 60명과 탑 꼭대기의 대마법사 · 대마법사를 쓰러뜨리고 보물상자를 열면 클리어 · 회복은 달샘에서, 지금 싸우는 종족만 (악마는 불로 입힌 피해 일부도 되찾음)"]
