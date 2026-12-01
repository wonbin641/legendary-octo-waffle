class_name ModeSwap
extends RealmMode
## 6-1's swap mode (교대 모드, the owner's, 1.30.0): the Silverwood's elves and their Archmage as they always were, and you
## alone against them, not with your guns but as the four peoples in turn. You start as the elf; Tab (or 1 to 4, or the
## touch button) makes you the dwarf, the orc or the demon where you stand, with that people's weapon and ways. Only you
## are on the field. One health for all four (what one of them has lost, the others have lost too); fall, whoever you are
## just then, and the stage is lost. The Archmage down and his chest opened: the stage is won, as it always was.
## The elves are the wood's own (Folk, Enemies): each is shadowed in the battle by a fighter of theirs that has no body of
## its own (a proxy, brain "proxy"): the peoples' weapons strike the proxy and what strikes it strikes the elf; what the elves
## do to you (Player.hurt) comes to your fighter. Each people keeps its own weapon, Shift and cooldowns while it waits
## (they go on cooling the while): swapping fills nothing

const HP := 1000.0          # the one health the four share (your thousand, as it was with your guns)
const SWAP_CD := 1.0        # seconds between two swaps
const START := "elf"
const CARRY := ["ammo", "reload_t", "heat", "seal_t", "alt_cd", "skill_n", "skill_t"]   # what each people keeps while it waits

var proxies := {}           # an elf's instance id -> the fighter that shadows it
var kept := {}              # a people's own state while it waits: CARRY, and when it was left ("at")
var puffs := {}             # a puffball's crate -> the made thing the peoples' weapons strike
var swap_t := 0.0
var swaps := 0

func lineup() -> bool: return false
func first_race() -> String: return START
func fighting() -> bool: return phase == "fight"
func held(_f: Realm.Fighter) -> bool: return phase == "end"
func rooted() -> bool: return phase == "end"
func altar_ok() -> bool: return false
func circles() -> bool: return false   # (the well and the portals are the wood's, as for one player of old: ElfWood.update)
func altar_why() -> String: return "교대 모드에는 룬 제단이 없습니다"
func back_time(_f: Realm.Fighter) -> float: return 0.0
func down_line(_f: Realm.Fighter) -> String: return "교대 모드는 쓰러지면 끝입니다"
func amp_owner() -> String: return "us"     # (the amplifying circle: your shots, as it was for your guns)
func record_key() -> String: return "t10"   # (the stage's own best time: the stage is what is won)
func mode_name() -> String: return "교대 모드"
func pause_line() -> String: return "교대 모드 · " + str(Races.R[rm.me.race].name) if rm.me != null else "교대 모드"
func music_set() -> String: return "rf"

func start() -> void:
	set_phase("fight")
	var me := rm.me
	if me != null:
		me.max_hp = HP; me.hp = HP
		if rm.player != null: rm.player.max_hp = HP; rm.player.hp = HP; rm.player.realm_hurt = _struck_you
	_proxies(); _things()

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
	# Tab: the next people; 1 to 4: that one (in the peoples' order: elf, dwarf, orc, demon)
	var want := ""
	if rm.press.has("switch") and rm.me != null: want = Races.ORDER[(Races.ORDER.find(rm.me.race) + 1) % Races.ORDER.size()]
	for i in Races.ORDER.size():
		if rm.press.has("switch_%d" % i): want = Races.ORDER[i]
	if want != "": swap(want)

## turn into another of the four where you stand: its body's size and its weapon as you left it (cooled the while), the
## same health and the same gauge, the bombs as they were. false (and why, on the screen) when it cannot be now
func swap(race: String) -> bool:
	var me := rm.me
	if me == null or not me.alive or race == me.race or not Races.ORDER.has(race) or phase != "fight": return false
	var why := ""
	if swap_t > 0.0: why = "교대 대기 %.1f초" % swap_t
	elif me.ult_t > 0.0 or me.cast_t > 0.0: why = "비전 비기 중에는 교대할 수 없습니다"
	elif me.dash_t > 0.0 or me.leaping: why = "이동기 중에는 교대할 수 없습니다"
	elif me.stun_t > 0.0: why = "경직 중에는 교대할 수 없습니다"
	if why != "":
		if rm.game != null: rm.game.say_hint(why, 1.2)
		return false
	var was := me.race; var hp := me.hp; var g := me.gauge; var bombs := me.bombs; var bomb_t := me.bomb_t; var kinds := me.bomb_kinds.duplicate()
	var k := {"at": rm.clock}
	for key: String in CARRY: k[key] = me.get(key)
	kept[was] = k
	me.charge = 0.0; me.charged = false; me.beam_on = false; me.combo = 0; me.swing_t = 0.0; me.swing_hit = true
	rm.become(me, race)   # (its size, its weapon full and cold: put back as it was left, next)
	me.max_hp = HP; me.hp = hp; me.gauge = g; me.bomb_kinds = kinds; me.bombs = bombs; me.bomb_t = bomb_t
	if kept.has(race): _restore(me, kept[race])
	if rm.player != null:
		rm.player.max_hp = HP; rm.player.hp = maxf(0.0, hp); rm.player.eye = me.eye; rm.player.air_max = rm.air_jumps(me)
	swap_t = SWAP_CD; swaps += 1
	Snd.play("rm_spawn", 0.7)
	if rm.fx != null:
		var col := Color(str(Races.R[race].col))
		for i in 14: var a := i * TAU / 14.0; rm.fx.glow(me.pos + Vector3(cos(a) * 0.7, 0.2, sin(a) * 0.7), Vector3(0, 2.2, 0), 0.5, 0.18, 0.04, Color(col, 0.85), 0.0, 1.0)
	if rm.game != null: rm.game.say_hint("%s(으)로 교대 · 체력 %d" % [str(Races.R[race].name), ceili(hp)], 1.2)
	rm.note(["swap", was, race])
	return true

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

## an elf's blow on you (Player.hurt, in the realm): on your fighter, the one health of the four
func _struck_you(dmg: float, from: Vector3, _zone: String) -> void:
	var me := rm.me
	if me == null or not me.alive: return
	rm.hurt(me, dmg, "physical", null, {"from": from})
	if rm.player != null: rm.player.hp = maxf(0.0, me.hp)

func on_down(v: Realm.Fighter, _by: Realm.Fighter) -> void:
	if v.me and rm.game != null and not bool(rm.game.ended): set_phase("end"); rm.game.over("dead")

## the proxies are only seen as the elves they shadow (the wood draws those)
func place(f: Realm.Fighter, _dt: float) -> bool: return f.brain.has("proxy")
func turn(_f: Realm.Fighter, _dt: float) -> void: pass   # (their minds are the elves': Folk)

# ---------------- the screens ----------------
func hud() -> Dictionary:
	var party := []
	var me := rm.me
	for r: String in Races.ORDER:
		party.push_back({"race": r, "me": me != null and me.race == r, "alive": me != null and me.alive, "q": clampf(me.hp / HP, 0.0, 1.0) if me != null else 0.0,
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

func brief_line() -> String: return "엘프로 시작 · Tab(또는 1~4)으로 엘프·드워프·오크·악마 교대 · 체력 1000을 네 종족이 함께 씀 · 쓰러지면 끝"
func brief() -> Array:
	return ["전장에는 나 혼자 · 엘프로 시작해서 Tab(또는 1~4, 터치는 교대 버튼)으로 엘프·드워프·오크·악마를 그 자리에서 바꿉니다",
		"체력 1000 하나를 네 종족이 함께 씁니다 · 어느 종족으로 있든 쓰러지면 바로 끝",
		"바꾼 종족의 무기와 이동기는 두고 떠난 그대로 (기다리는 동안 식고 재장전됨) · 교대는 1초에 한 번",
		"엘프 60명과 탑 꼭대기의 대마법사 · 대마법사를 쓰러뜨리고 보물상자를 열면 클리어 · 회복은 달샘에서 (악마는 불로 입힌 피해 일부도 되찾음)"]
