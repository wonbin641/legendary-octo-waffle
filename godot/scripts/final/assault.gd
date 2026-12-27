class_name Assault
extends RefCounted
## Stage 최종장2 (1.110.0, the owner's: "그래 최종장2 그렇게 만들고"): the raid is over, the paratroopers are down in the base, and
## the gunner goes at them on foot. Five things to do one after the other, each a kind of its own: break the ring round the
## headquarters and bring out the two airmen shut in there (Mates: they fight beside you from then on); clear three charges off the
## magazines before their clock runs out; hold the radar while the signaller starts it again and men come down out of three AN-2s;
## get round a machine gun's nest whose shield covers its front; beat the paratroopers' commander before the tower, and hoist the
## flag. How the men fight: Skirmish. The place: Field. What is said of it on the screen: AssaultHud.

const GOALS := [
	{"k": "hq", "short": "본부", "name": "작전본부", "do": "포위를 뚫고 안에 갇힌 두 사람을 구하세요", "at": Vector3(-66, 1.6, 114), "bonus": 15000},
	{"k": "store", "short": "탄약고", "name": "탄약고", "do": "시간 안에 폭약 세 개를 걷어내세요", "at": Vector3(80, 1.6, 104), "bonus": 15000},
	{"k": "radar", "short": "레이더", "name": "레이더 기지", "do": "레이더가 다시 켜질 때까지 지키세요", "at": Vector3(135, 1.6, 26), "bonus": 15000},
	{"k": "apron", "short": "엄체호", "name": "엄체호", "do": "기관총 진지의 뒤로 돌아가 무너뜨리세요", "at": Vector3(120, 1.6, -88), "bonus": 15000},
	{"k": "tower", "short": "관제탑", "name": "관제탑", "do": "강하 대대장을 쓰러뜨리고 태극기를 올리세요", "at": Vector3(-112, 1.6, -64), "bonus": 20000}]
## their commander's fight: the shares of his health at which its second and its last part begin, and how many come down to him out of
## an AN-2 then (easy, hard). Each has the name of its number, that his page in the enemy book says what the fight does (BossPages, 1.111.0)
const CHIEF_AT := [0.60, 0.28]; const CHIEF_MORE := [[4, 4], [2, 3]]
## where you stand as each begins, when you begin from it (after a defeat): x, z, the way you face
const STARTS := [[-7.0, 9.4, PI - 0.47], [-60.0, 108.0, PI * 0.62], [92.0, 70.0, PI * 0.72], [140.0, -14.0, 0.0], [66.0, -72.0, PI * 0.5]]

## who is where: the ground each squad holds (x, z, metres round it); the goal it belongs to; whom it falls back on; its men: kind, x, z,
## the way he faces (degrees, 0 toward the sea, 90 to the east), and the corners of a beat he walks. comes: put there only as its goal begins
const SQUADS := {
	"foot": {"at": [-8, 60, 30], "goal": 0, "men": [["para", -14, 58, 160], ["para", -18, 61.5, 60], ["para", 2, 64, 200, [2, 64, 19, 64]], ["para", -4, 55, 200]]},
	"yard": {"at": [-50, 72, 26], "goal": 0, "men": [["para", -40, 69, 220], ["para", -56, 74, 200, [-56, 74, -72, 72]], ["para", -60, 64, 170]]},
	"ring_l": {"at": [-84, 92, 27], "goal": 0, "siege": true, "men": [["para", -72, 82, 180], ["para_mg", -80, 86, 180], ["para", -92, 89, 180], ["para", -98, 94, 180], ["para", -76, 100, 180], ["para", -70, 107, 180]]},
	"ring_r": {"at": [-54, 93, 25], "goal": 0, "siege": true, "men": [["para", -64, 94, 180], ["para", -58, 88, 180], ["para_mg", -50, 85, 180], ["para", -44, 89, 180], ["para", -47, 97, 180], ["para", -62, 107, 180]]},
	"inside": {"at": [-72, 122, 17], "goal": 0, "stay": true, "men": [["para", -63, 119, 330], ["para", -79, 124.5, 90], ["para", -84, 119.5, 300]]},
	"barrack": {"at": [8, 100, 27], "goal": 1, "comes": true, "next": "gate", "men": [["para", -4, 92, 260], ["para", 4, 96, 250], ["para_mg", 14, 99, 270], ["para", 21, 104, 280], ["para", 26, 88, 280, [26, 88, 12, 86]]]},
	"gate": {"at": [70, 88, 24], "goal": 1, "next": "store", "men": [["para", 62, 85, 270], ["para", 73, 90, 260], ["para", 86, 90, 270, [86, 90, 98, 88]]]},
	"store": {"at": [80, 110, 34], "goal": 1, "stay": true, "men": [["para", 61, 103, 300], ["para_mg", 80, 100.5, 0], ["para", 94, 101, 0], ["para", 110, 104, 20], ["para_sap", 58, 119, 180], ["para_sap", 80, 119, 180], ["para_sap", 102, 119, 180]]},
	"bend": {"at": [106, 60, 24], "goal": 2, "next": "radar", "men": [["para", 97, 66, 200], ["para", 108, 60, 190], ["para", 113, 50, 200, [113, 50, 116, 40]]]},
	"radar": {"at": [145, 25, 25], "goal": 2, "stay": true, "men": [["para", 130, 30, 200], ["para_mg", 128, 14, 210], ["para", 158, 38, 180]]},
	"shed": {"at": [96, -24, 40], "goal": 3, "next": "nest", "men": [["para", 88, -22, 180], ["para", 112, -20, 170, [112, -20, 124, -22]], ["para", 66, -24, 180], ["para", 104, -42, 180]]},
	"nest": {"at": [120, -84, 26], "goal": 3, "stay": true, "men": [["para_mg", 120, -87.6, 180, [], "nest"], ["para", 112, -78, 180], ["para", 129, -80, 180], ["para", 108, -91, 200], ["para", 133, -94, 160]]},
	"cross": {"at": [12, -90, 40], "goal": 4, "men": [["para", 40, -86, 90], ["para", 30, -98, 90], ["para_mg", 20, -91, 90], ["para", 2, -100, 90], ["para", -10, -80, 90], ["para", -22, -110, 90]]},
	"perch": {"at": [-112, -44, 7], "goal": 4, "stay": true, "men": [["para_snipe", -106.9, -44.0, 90, [], "perch"]]},
	"guard": {"at": [-108, -68, 27], "goal": 4, "stay": true, "men": [["para_chief", -110, -66, 90, [], "chief"], ["para", -100, -69, 90], ["para", -105, -76, 90], ["para_mg", -117, -72, 80], ["para", -104, -60, 100], ["para", -92, -73, 90], ["para", -121, -62, 90]]}}
const BLAST := [240.0, 240.0]                  # s till the magazines go up: easy, hard
const CLEAR_T := 3.0; const FLAG_T := 4.0      # s to clear a charge; to hoist the flag
const HOLD_T := 60.0                           # s the radar takes to start
const RING := 24.0                             # m round the radar: with one of theirs in there the signaller must take his hands off it
const DROPS := [3.0, 27.0, 50.0]               # when each AN-2 comes, in what the hold's own clock says
const DOORS := [58.0, 80.0, 102.0]             # the magazines' doors (x), a charge before each
const POLE := Vector3(-112, 0, -64)            # the tower's flagpole: 12 m
const NEST := Vector3(120, 0, -87.6); const PLATE := Vector3(120, 0, -85.92); const NEST_T := 1.6      # the machine gun's place behind its plate; s to knock that over
## the ammunition to be had on the way: crates that stand there (tools/field/places.py), each good once for every goal
const AMMO := [Vector3(-64.6, 0, 97.0), Vector3(27.0, 0, 108.0), Vector3(66.5, 0, 103.4), Vector3(127.4, 0, 44.6), Vector3(123.4, 0, -29.0), Vector3(-71.6, 0, -84.0)]

var fd: Field; var game = null; var player: Player; var en: Enemies; var guns: Guns; var sk: Skirmish = null; var mates: Mates = null
var covers: Covers = null; var ways: FieldWays = null      # the place's, kept from one run to the next
var tell_t := -1.0
var film := false                              # (the opening film has them, or the ending has the stage: FieldFilm)
var at := 0; var t := 0.0; var on := false; var ended := false; var hard := true; var R := RandomNumberGenerator.new()
static var from := 0                           # the goal the next run begins with (Field.populate: the one the last run had got to; AssaultCard: the one picked)
var first := 0; var paid_from := 0             # the goal this run began with; the goals before that one were paid for in a run before
var base_t := 0.0; var base_who := {}; var named: Array = []; var base_c := 0             # the time and the coins the runs before took, when this one goes on from where the last had got to
var banked := 0                                # what of this run's money is yours for good: what you had earned as the last goal was done
var ring0 := 1; var away := false              # how many stood round the headquarters; the radar starting without you there
var squads := {}; var chief: Skirmish.Man = null; var phase := 0
var charges: Array = []                        # [{at, k (0..1 how far it is cleared), done, off (0..1 carried aside)}]
var clock := 0.0; var warned := 99.0           # the magazines' time left; when it was last said
var held := 0.0; var drops := 0; var planes: Array = []; var chute: RaidArt.Crowd = null; var folds: Array = []
var use := ""; var what := ""; var use_k := 0.0; var use_at := Vector3.ZERO; var use_n := -1; var work := false; var work_t := 0.0   # what E does here, said and in a word (charge, flag, ammo), how far it is, and whether you are at it
var fell_n := 0; var pouch: Array = []         # how many of theirs have fallen; what the rounds they leave look like
var full: Array = []                           # which of the AMMO crates are full still
var flag_up := 0.0; var out_t := -1.0; var told := {}; var lull := 0
var packs: Array = []; var lamps: Array = []; var flag: MeshInstance3D = null; var spare: Array = []      # the charges and their lamps; the flag to hoist; AN-2s waiting out of sight
var shield: MeshInstance3D = null; var plates: Array = []; var tip := 0.0; var broke := 0.0; var gun_t := 0.0; var fallen: TrooperArt.Rig = null      # the plate before the nest's gun, what of it stops you and a shot; how far it has been knocked over, how far you are with it; how long nobody has been at the gun; who had it last
var beacon: MeshInstance3D = null; var hums := 0.0; var runs := false; const JET_AT := 2.1      # the lamp on the radar's dome; how far up its motor is; whether it gains; when the jets' sound begins (its loudest, 2.4 s on, as they are overhead: 900 m off as they set out, 210 m/s)
var jets: Array = []; var jet_t := -1.0; var jet_x := 0.0                                                 # two of ours that go over
var co: CrewField = null       # (협동, 1.114.0: the host's copy says what comes next, the others are told; alone none)

func setup(f: Field) -> void: fd = f; chute = RaidArt.Crowd.new(fd.G, RaidArt.canopy(), RaidArt.skin(false, true), 24); _things()

# ---------------- how far a run had got (Store.save.asl) ----------------
## the goal got to, the seconds and the coins it had taken till then: from there the next run may go on (who: once friends have been in
## it, 협동 (1.114.0), whose coins those were, a name and how many)
static func blank() -> Dictionary: return {"at": 0, "time": 0, "coins": 0}
static func fix(v) -> Dictionary:
	var q := blank(); if not v is Dictionary: return q
	for k: String in q.keys():
		var x = (v as Dictionary).get(k, 0); if (x is float and is_finite(x)) or x is int: q[k] = clampi(int(x), 0, 999999)
	if int(q.at) <= 0 or int(q.at) >= GOALS.size(): return blank()
	var them = (v as Dictionary).get("who")
	if them is Dictionary:
		var w := {}
		for k in them: if k is String and (them[k] is float or them[k] is int) and is_finite(float(them[k])) and w.size() < Store.CREW_IN: w[Store.crew_name(k)] = clampi(int(them[k]), 0, 9999)
		if not w.is_empty(): q.who = w
	return q
## who used how many of its coins, from its first goal on: [[name, coins], ...]; none, if you were alone all the way
func them() -> Array:
	var now: Array = en.crew.coins() if en.crew != null else []; if base_who.is_empty(): return now
	if now.is_empty(): now = [[Coop.my_name(), int(game.conts)]]
	for k: String in base_who:
		var i := now.map(func(a: Array) -> String: return Store.crew_name(str(a[0]))).find(k)
		if i >= 0: now[i] = [now[i][0], int(now[i][1]) + int(base_who[k])]
		elif now.size() < Store.CREW_IN: now.push_back([k, int(base_who[k])])
	return now
func _keep(A: Dictionary) -> void:
	A.time = int(base_t + game.stats.time); A.coins = base_c + int(game.conts); var l := them(); A.erase("who"); if l.is_empty(): return
	A.who = {}
	for a: Array in l: var n := Store.crew_name(str(a[0])); A.who[n] = int(A.who.get(n, 0)) + int(a[1])
func line() -> String: return "목표 %d / %d · 처치 %d" % [at + 1, GOALS.size(), game.kills]      # (the pause sheet's)
## what is earned here: nothing in a stage won before (Game.replay), nor on the way to a goal you had already got to
func pays() -> bool: return game != null and not game.replay and at >= paid_from
## the run lost, or left: the time and the coins it took count on with the goal it had got to (Game.forfeit; asked twice, it says the same)
func lost() -> void:
	var A: Dictionary = Store.save.asl
	if on and at > 0 and at == int(A.at) and not Store.no_record(): _keep(A)
## the stage won (Game.finish, before its record is kept): all it took, from the first goal on
func won() -> void: named = them(); game.stats.time += base_t; game.conts += base_c; Store.save.asl = blank(); Assault.from = 0
## off you go (Ui._deploy): from the goal picked on the briefing's card, if it is another than the one the stage was made ready for; an airman's rifle in hand if you brought none
func ready() -> void:
	if first != Assault.from: en.clear(); clear(); begin(game)
	if lends() and guns.slots.has("rifle"): guns.cur = "rifle"; guns._heat_cur = "rifle"
## whether a rifle is lent you: no rifle of your own among the guns you bring
static func lends_to(bonus: Array) -> bool: return not (Store.save.loadout as Array).any(func(id) -> bool: return id == "rifle" and Store.gun_available("rifle", bonus))
func lends() -> bool: return Assault.lends_to(game.bonus_guns)

## a run begun, from the goal `from`: whoever belongs to what is already done is not there
func begin(g) -> void:
	game = g; player = g.player; en = g.enemies; guns = g.guns; hard = Store.mode() == "hard"; R.seed = 2402; on = true; ended = false; t = 0.0; tell_t = -1.0; phase = 0; chief = null; told = {}; planes.clear(); folds.clear(); drops = 0; held = 0.0; flag_up = 0.0; out_t = -1.0; jet_t = -1.0; fell_n = 0; g.loot.shape = {"ammo": pouch}
	var A: Dictionary = Store.save.asl; first = clampi(from, 0, GOALS.size() - 1); paid_from = int(A.at); var goes := first > 0 and first == int(A.at); base_t = float(A.time) if goes else 0.0; base_c = int(A.coins) if goes else 0; base_who = (A.get("who", {}) as Dictionary).duplicate() if goes else {}; banked = 0
	if first > 0 and not goes: Store.god_run = true      # (a start picked in developer mode: no record of it, and nothing kept)
	sk = Skirmish.new(en, player, g.proj, fd.world, covers, ways); covers = sk.covers; ways = sk.ways; en.skirmish = sk; sk.game = g; sk.on_fell = _fell; sk.on_land = _landed; squads = {}; charges.clear(); at = first
	for n: String in SQUADS:
		var S: Dictionary = SQUADS[n]; if int(S.goal) >= at and not (S.get("comes", false) and int(S.goal) > at): _squad(n)
	_stand_plate(at < 4); ring0 = maxi(1, left(["ring_l", "ring_r", "inside"])); mates = Mates.new(); mates.setup(self)
	if at > 0: mates.join(Vector3(STARTS[at][0], 0, STARTS[at][1]))
	else: mates.wait()
	var S0: Array = STARTS[at]; player.reset(S0[0], S0[1], S0[2]); player.pos.y = Phys.ground_at(S0[0], fd.land.y(S0[0], S0[1]) + 0.5, S0[1], Player.R); player.invuln = 2.0; _goal(at)
func _squad(n: String) -> void:
	var S: Dictionary = SQUADS[n]; var s := sk.squad(n, S.at[0], S.at[1], S.at[2]); squads[n] = s; s.stay = S.get("stay", false)
	if S.get("siege", false): s.mode = "siege"; s.siege = Vector3(-66, 2.2, 115.6)
	if co == null or co.leads: for q: Array in S.men: _put(s, q)
	if co != null and co.leads: co.more(s)
	for k: String in squads: var nx: String = SQUADS[k].get("next", ""); if squads.has(nx): squads[k].next = squads[nx]
func _put(s: Skirmish.Squad, q: Array) -> void:
	var o := {"yaw": deg_to_rad(180.0 - float(q[3]))}; var p := Vector2(q[1], q[2]); var what: String = q[5] if q.size() > 5 else ""
	if what == "perch": o.y = 23.32
	else: p = sk.ways.open_at(p)
	if q.size() > 4 and (q[4] as Array).size() >= 4: o.beat = PackedVector2Array([Vector2(q[4][0], q[4][1]), Vector2(q[4][2], q[4][3])])
	if what == "chief": o.merge({"boss": true, "name": "강하 대대장", "scale": 1.0})
	var m := sk.put(s, q[0], p.x, p.y, o)
	match what:
		"nest": m.hold_at(Vector2(q[1], q[2])); m.nest = true
		"perch": m.hold_at(Vector2(q[1], q[2])); m.e.pos.y = 23.32
		"chief": chief = m
func clear() -> void:
	on = false; if mates != null: mates.clear(); mates = null
	if game != null and game.loot != null: game.loot.shape = {}
	for q: Dictionary in planes: _put_by(q.rig)
	planes.clear(); folds.clear(); squads.clear(); charges.clear(); chief = null; sk = null; co = null; jet_t = -1.0; if chute != null and is_instance_valid(chute.mi): chute.begin(); chute.end()
	hush(); hums = 0.0; runs = false; for m in packs + lamps + jets + [flag, beacon]: if is_instance_valid(m): m.visible = false
func gone() -> void: clear(); packs.clear(); lamps.clear(); jets.clear(); spare.clear(); covers = null; ways = null; plates.clear(); shield = null; fallen = null; flag = null; beacon = null; chute = null; fd = null; game = null; player = null; en = null; guns = null

# ---------------- the goals ----------------
func now() -> Dictionary: return GOALS[at]
func _say(a: Array) -> void: if game != null and game.banner.is_valid(): game.banner.callv(a)
func _goal(k: int) -> void:
	at = k; t = 0.0; warned = 99.0; lull = 0; away = false; use = ""; what = ""; work = false; full.clear(); for i in AMMO.size(): full.push_back(true)
	for n: String in SQUADS: if int(SQUADS[n].goal) == k and not squads.has(n): _squad(n)      # (by the road to the goal before: they come only now, while you are at that one)
	for n: String in squads: squads[n].deaf = int(SQUADS[n].goal) > k      # (whoever belongs to a later goal keeps to his post through this one)
	match str(GOALS[k].k):
		"store":
			clock = BLAST[1 if hard else 0] * (co.longer() if co != null else 1.0); charges.clear()
			for i in DOORS.size(): charges.push_back({"at": Vector3(DOORS[i], fd.land.y(DOORS[i], 121.6), 121.6), "k": 0.0, "done": false, "off": 0.0}); packs[i].visible = true
		"apron":      # (whoever held the radar has had them in his sights for a minute: with most of them gone, more come down)
			var n := left(["shed", "nest"]); if co != null: n = co.alone(n)
			if n < 6 and k > first: fly(Vector3(112, 0, -68), 0.3, squads.nest, mini(4, 7 - n), 14.0); game.say_feed("AN-2가 엄체호 쪽에 적을 더 내립니다")
		"tower": if chief != null: chief.e.angry = false
## what is to be done now, said across the screen
func tell_goal() -> void: _say(["목표 %d · %s" % [at + 1, GOALS[at].name], GOALS[at].do, 4.0])
## the fight begins (Main._go_play): the same one whether its opening film was seen, cut short or skipped (what that did with them undone)
func opened() -> void:
	renew(); tell_goal(); if lends() and guns.slots.has("rifle"): game.say_feed("공군 소총을 빌려 씁니다")
## what the opening film did with them undone (협동: before you wait for the others, CoopPlay.stand_by; as many more of them again)
func renew() -> void:
	if not film: return
	film = false; game.proj.clear(); en.clear(); clear(); begin(game)
	if en.crew != null: en.crew.crowd()
func _done() -> void:
	if co != null and not co.leads: return      # (협동: done by the host's word, below)
	var k := at; var pay := 0; var A: Dictionary = Store.save.asl
	if pays(): pay = int(GOALS[k].bonus) * Store.PAY; Store.save.money += pay; game.stats.earned += pay; if pay > 0: Snd.play("coin")
	banked = int(game.stats.earned); if Store.money_lock != null: Store.money_lock = Store.save.money      # (what you have earned so far is yours, whatever comes: a defeat costs what the next goal gave)
	if k + 1 < GOALS.size() and k + 1 >= int(A.at) and not Store.no_record(): A.at = k + 1; _keep(A)
	Store.persist(); if co != null: co.done(k)
	_next(k, pay)
## that one done: what it gives you, and on to the next
func _next(k: int, pay: int) -> void:
	if co == null or not co.off(): player.hp = minf(player.max_hp, player.hp + 300.0)
	guns.supply(0.5); Snd.play("clear", 0.6); if work: _rest()
	if k + 1 >= GOALS.size(): out_t = 0.0; return
	game.say_feed("%s 확보%s · 체력 +300 · 탄약 보급" % [GOALS[k].name, " · +" + Store.won(pay) if pay > 0 else ""]); _goal(k + 1); tell_t = 2.4      # (what it gave first, then where to go next: one thing at a time)
	if str(GOALS[k].k) == "apron": _over_you()
	if str(GOALS[k].k) == "radar": mates.end_radar()

func update(dt: float) -> void:
	if not on: return
	if tell_t > 0.0 and not film:
		tell_t -= dt; if tell_t <= 0.0: tell_goal()
	t += dt; hard = Store.mode() == "hard"; sk.tick(dt); mates.update(dt); _planes(dt); _canopies(dt); _jets(dt); _packs(dt)
	if film: return
	_hums(dt)
	if game.ended: return
	if out_t >= 0.0:
		out_t += dt; if out_t > 2.0 and (co == null or co.leads): game.finish()
	else:
		match str(GOALS[at].k):
			"hq": if left(["ring_l", "ring_r", "inside"]) == 0 and mates.with_you(): _done()
			"store": _store(dt)
			"radar": _radar(dt)
			"apron": _nest(dt)
			"tower": _tower(dt)
	_hands(dt)
## where to go now: what the mark on the screen stands on
func spot() -> Vector3:
	match str(GOALS[at].k):
		"hq":
			if mates.with_you():      # (the two are with you, and some of theirs still about: the nearest of those)
				var b := INF; var to: Vector3 = GOALS[0].at
				for n in ["ring_l", "ring_r", "inside"]:
					for m: Skirmish.Man in (squads[n].men if squads.has(n) else []): var d := m.e.pos.distance_to(player.pos); if d < b: b = d; to = m.e.pos + Vector3(0, 2.2, 0)
				return to
			return GOALS[0].at if left(["ring_l", "ring_r"]) > 0 else Vector3(mates.spots[0].x, 1.2, mates.spots[0].y)
		"store":
			var best: Vector3 = GOALS[1].at; var b := INF
			for c: Dictionary in charges: if not c.done and player.pos.distance_to(c.at) < b: b = player.pos.distance_to(c.at); best = c.at + Vector3(0, 1.2, 0)
			return best
		"radar": return Vector3(Mates.BOX.x, 2.3, Mates.BOX.y) if told.has("radar") else GOALS[2].at      # (the signaller at his box is who you keep them from)
		"tower": return chief.e.pos + Vector3(0, 2.3, 0) if chief != null and phase > 0 else GOALS[4].at
	return GOALS[at].at
## all there is to go to now, that one first
func spots() -> Array:
	var r: Array = [spot()]
	if str(GOALS[at].k) == "store":
		for c: Dictionary in charges:
			var p: Vector3 = c.at + Vector3(0, 1.2, 0); if not c.done and p.distance_to(r[0]) > 1.0: r.push_back(p)
	return r
func left(names: Array) -> int:
	var n := 0
	for s: String in names: if squads.has(s): n += squads[s].men.size()
	return n
## what he leaves: every third of them rounds for you, every fifth a potion (by the count, not by luck: nobody can wait for a better throw)
func _fell(m: Skirmish.Man) -> void:
	if m == chief: chief = null; phase = maxi(phase, 1); return      # (shot from afar before his turn, too: the flag is to be raised all the same. 1.114.0)
	if m.nest: fallen = m.rig
	fell_n += 1; var p := m.e.pos; var what_ := "ammo" if fell_n % 3 == 1 else ("hp" if fell_n % 5 == 3 else "")
	if what_ != "" and absf(p.y - Covers.foot(Vector2(p.x, p.z), p.y)) < 2.0: game.loot.drop(what_, p.x, p.z, p.y)
## a pouch walked over: a fifth of what each gun holds in reserve; left where it lies while yours are full
func take_ammo() -> bool:
	if not short(): return false
	guns.supply(0.2); Snd.play("pickup_ammo"); game.say_feed("탄약 주움 · 예비 탄약 +20%"); return true

func _store(dt: float) -> void:
	if charges.all(func(c: Dictionary) -> bool: return c.done): _done(); return
	clock = maxf(0.0, clock - dt)
	for s: float in [60.0, 30.0, 10.0]: if clock <= s and warned > s: warned = s; _say(["%d초 남았습니다" % int(s), "탄약고의 폭약을 걷어내세요", 1.8]); Snd.play("f1_klaxon", 0.5)
	if clock <= 0.0:
		if co == null: _blow()
		else: co.blow()
func _blow() -> void:
	for c: Dictionary in charges: if not c.done: fd.boom.bomb(c.at + Vector3(0, 1.0, 1.0), 2.4)
	Snd.play("f1_boom"); player.shake = maxf(player.shake, 0.8); game.over("breach")
## a coin used after the magazines went up: a minute more on the clock
func revived(fallen: bool) -> void: if str(GOALS[at].k) == "store" and (fallen or clock < 45.0): clock = maxf(clock, 60.0 * (co.longer() if co != null else 1.0)); warned = 60.0
## the charges as they stand: their lamps blink, the faster the less time is left; one cleared is carried aside and laid down, its lamp out
func _packs(dt: float) -> void:
	var every := 1.1 if clock > 30.0 else (0.55 if clock > 10.0 else 0.28)
	for i in charges.size():
		var c: Dictionary = charges[i]; var p: Vector3 = c.at; var shake := 0.0
		if c.done: c.off = minf(1.0, float(c.off) + dt / 0.55)
		elif work and what == "charge" and use_n == i: shake = sin(work_t * 23.0) * 0.035
		var k := smoothstep(0.0, 1.0, float(c.off)); var to := Vector3(p.x + 1.25, fd.land.y(p.x + 1.25, p.z - 1.5) + 0.18, p.z - 1.5)
		var lit: bool = not c.done and fposmod(t + every * i / 3.0, every) < every * 0.45; if lit and not lamps[i].visible and player.pos.distance_to(p) < 46.0: Snd.play("f2_beep", 0.8, p, true)
		packs[i].transform = Transform3D(Basis(Vector3.UP, shake + k * 0.9) * Basis(Vector3.BACK, -PI * 0.5 * k), p.lerp(to, k) + Vector3(0, sin(k * PI) * 0.55, 0)); lamps[i].visible = lit

func _radar(dt: float) -> void:
	if co != null and not co.leads: return
	var c := Vector3(146, 0, 26); var here := Vector2(player.pos.x - c.x, player.pos.z - c.z).length() < RING + 6.0 if co == null else co.near(c, RING + 6.0)
	if not told.has("radar"):
		if here and (left(["radar"]) if co == null else co.alone(left(["radar"]))) <= 1: _radar_on()
		else: return
	var foes := 0
	for m: Skirmish.Man in sk.men.values(): if m.st != "hang" and Vector2(m.e.pos.x - c.x, m.e.pos.z - c.z).length() < RING: foes += 1
	lull = foes; away = not here
	if foes == 0 and here: held = minf(HOLD_T, held + dt)
	else: held = minf(HOLD_T, held + dt * (0.25 if foes < 3 else 0.0))
	if drops < DROPS.size() and held >= DROPS[drops] and planes.is_empty(): fly(c, R.randf_range(-0.5, 0.5) + [2.4, 0.4, 3.6][drops], squads.radar, 5 if hard else 4, 17.0); come()
	runs = foes == 0 and here
	if held >= HOLD_T and drops >= DROPS.size() and planes.is_empty() and foes == 0: Snd.play("f2_on", 0.9, DISH); _done()
func _radar_on() -> void:
	told.radar = true; mates.start_radar(); _say(["레이더를 켜는 중", "통신병이 일하는 동안 적을 막으세요 · 적이 안에 들어오면 멈춥니다", 3.4])
	if co != null and co.leads: co.radar()
## one more AN-2 on its way to the radar
func come() -> void:
	if str(GOALS[at].k) != "radar": return
	drops += 1; if drops == 1: _say(["AN-2 접근", "낙하산으로 내려오는 동안 쏘세요", 2.6])

## the machine gun's nest: as long as one of its men is left, the nearest of them runs for the gun when its gunner falls. It is yours
## when nobody is at it and you have got behind it and knocked its plate over
func _nest(dt: float) -> void:
	if tip > 0.0:
		tip = minf(1.0, tip + dt / 0.75); _plate()
		if tip >= 1.0:
			var p := Vector3(PLATE.x, fd.land.y(PLATE.x, -84.4), -84.4); Snd.play("f1_clank", 0.8, p, true); Snd.play("thud", 0.7, p)
			for i in 14: var a := R.randf() * TAU; fd.boom.soft_at(p + Vector3(cos(a) * 0.9, 0.12, sin(a) * 0.8), Vector3(cos(a), 0.4, sin(a)) * R.randf_range(0.5, 1.3), R.randf_range(1.1, 2.0), 0.45, 1.3, AirBoom.DUST)
			_done()
		return
	var s: Skirmish.Squad = squads.nest; var by: Skirmish.Man = null; var b := 30.0
	for m in s.men:
		if m.nest:
			_passed_on(); return
		if m.going(): by = m
	gun_t += dt; if by != null or gun_t < 1.0 or (player.pos.distance_to(NEST) if co == null else co.nearest(NEST)) < 7.0 or (co != null and not co.leads): return
	for m in s.men:
		var d := m.p2().distance_to(Vector2(NEST.x, NEST.z)); if d < b and m.st in ["low", "up", "open"]: b = d; by = m
	if by == null: gun_t = 0.5; return
	if co != null: co.sends(by)
	else: by.take_gun(Vector2(NEST.x, NEST.z))
	sk.bark(by, "기관총을 잡아라!", 1.7, true)
## somebody is at the gun again: it is not the dead man's any more
func _passed_on() -> void:
	if gun_t > 0.0 and fallen != null and is_instance_valid(fallen.mi): fallen.wear(fallen.has.filter(func(n: String) -> bool: return not TrooperArt.GUNS.has(n)))
	gun_t = 0.0
func manned() -> bool: return squads.has("nest") and squads.nest.men.any(func(m: Skirmish.Man) -> bool: return m.nest)
func taken() -> bool: return squads.has("nest") and squads.nest.men.any(func(m: Skirmish.Man) -> bool: return m.going())
## the plate as it stands, or goes over the sandbags before it and lies there
func _plate() -> void:
	var k := tip * tip * (1.7 - 0.7 * tip); var g := fd.land.y(PLATE.x, PLATE.z); shield.transform = Transform3D(Basis(Vector3.RIGHT, k * PI * 0.5), Vector3(PLATE.x, g, PLATE.z).lerp(Vector3(PLATE.x, fd.land.y(PLATE.x, -84.4) + 0.05, -85.3), k) + Vector3(0, 0.95 * sin(PI * minf(1.0, k * 1.05)), 0))
func _knock() -> void:
	tip = 0.001; Snd.play("f1_clank", 1.0, PLATE + Vector3(0, 1, 0), true); _open_plate()
func _open_plate() -> void:
	for q in plates: Phys.remove_collider(q)
	plates.clear()
func _stand_plate(up := true) -> void:
	tip = 0.0 if up else 1.0; broke = 0.0; gun_t = 0.0; fallen = null; _plate()
	if not up: _open_plate(); return
	if not plates.is_empty(): return
	var g := fd.land.y(PLATE.x, PLATE.z)
	for q: Array in [[119.05, 1.16, 120.95, 1.86], [119.05, 0.72, 120.95, 0.92], [119.05, 0.92, 119.21, 1.16], [120.79, 0.92, 120.95, 1.16]]: plates.push_back(Phys.add_collider(q[0], g + q[1], -85.95, q[2], g + q[3], -85.89, "metal"))

func _tower(dt: float) -> void:
	if chief != null:
		if co != null and not co.leads: return
		var k := chief.e.hp / chief.e.max_hp; var n := phase
		if phase == 0 and chief.sq.mode == "fight": n = 1
		elif phase == 1 and k < CHIEF_AT[0]: n = 2
		elif phase == 2 and k < CHIEF_AT[1]: n = 3
		if n == phase: return
		if co != null: co.phase(n)
		_part(n); return
	flag.visible = flag_up > 0.0; flag.position.y = lerpf(1.9, 11.6, flag_up); if flag_up >= 1.0: _done()
## a part of his fight begins
func _part(n: int) -> void:
	phase = n
	match n:
		1: game.boss = chief.e; _say(["강하 대대장", "호위병 뒤에 숨어 싸웁니다 · 다 쓰러뜨리면 태극기를 올릴 수 있습니다", 3.4])
		2: chief.smoke_off(Vector2(-126, -52)); fly(Vector3(-100, 0, -76), PI * 1.5, squads.guard, CHIEF_MORE[0][int(hard)], 14.0); _say(["대대장이 물러납니다", "연막 속으로 숨고 증원을 불렀습니다", 2.6])
		3: chief.furious(); fly(Vector3(-96, 0, -70), PI * 0.5, squads.guard, CHIEF_MORE[1][int(hard)], 14.0); _say(["대대장이 돌진합니다", "거리를 벌리고 쏘세요", 2.4])

# ---------------- what your hands can do here ----------------
## E: what it would begin, or leave off, where you stand
func act() -> String: return "그만두기" if work else use
func press() -> void:
	if work: _rest(); return
	if use == "" or game.ended: return
	if what == "ammo": full[use_n] = false; guns.refill(); Snd.play("f1_ready", 0.9); game.say_feed("탄약을 가득 채웠습니다"); use = ""; what = ""; return
	work = true; work_t = 0.0; Snd.play("f2_rope" if what == "flag" else "f1_work", 0.8, use_at, true)
func _rest() -> void: work = false; guns.busy = 0.0
## you crouch, or stand up again (Main.duck)
static func ducked() -> void: Snd.play("f1_sit", 0.35, null, true)
## how far you can be from it
static func reach(w: String) -> float: return 2.9 if w == "flag" or w == "nest" else (2.4 if w == "ammo" else 2.1)
## a charge or the flag: what is done of it stays done when you leave off
func _hands(dt: float) -> void:
	var p := Vector2(player.pos.x, player.pos.z)
	if work:
		if p.distance_to(Vector2(use_at.x, use_at.z)) > reach(what) + 0.5 or player.hp <= 0.0: _rest(); return
		var t0 := work_t; work_t += dt; guns.busy = maxf(guns.busy, 0.15); if floorf(t0 / 0.85) != floorf(work_t / 0.85): Snd.play("f2_rope" if what == "flag" else "f1_work", 0.8, use_at, true)
		if what == "nest": broke = minf(1.0, broke + dt / NEST_T); use_k = broke
		elif what == "flag": flag_up = minf(1.0, flag_up + dt / FLAG_T); use_k = flag_up
		else: var c: Dictionary = charges[use_n]; c.k = minf(1.0, float(c.k) + dt / CLEAR_T); use_k = c.k
		if co != null: co.works(what, use_n, use_k)
		if use_k >= 1.0:
			if co != null: co.worked(what, use_n)
			worked(what, use_n)
		return
	use = ""; what = ""; use_n = -1; if out_t >= 0.0 or (co != null and co.off()): return
	if str(GOALS[at].k) == "store":
		for i in charges.size(): if not bool(charges[i].done) and p.distance_to(Vector2(charges[i].at.x, charges[i].at.z)) < reach("charge"): use = "폭약 걷어내기"; what = "charge"; use_n = i; use_at = charges[i].at; use_k = charges[i].k; return
	elif str(GOALS[at].k) == "apron":
		if tip <= 0.0 and p.distance_to(Vector2(NEST.x, NEST.z)) < reach("nest") and not manned(): use = "진지 무너뜨리기"; what = "nest"; use_at = NEST; use_k = broke; return
	elif str(GOALS[at].k) == "tower" and chief == null and phase > 0 and p.distance_to(Vector2(POLE.x, POLE.z)) < reach("flag"): use = "태극기 올리기"; what = "flag"; use_at = POLE; use_k = flag_up; return
	for i in AMMO.size(): if full[i] and p.distance_to(Vector2(AMMO[i].x, AMMO[i].z)) < reach("ammo") and short(): use = "탄약 채우기"; what = "ammo"; use_n = i; use_at = AMMO[i]; return
## it is done with: the nest's plate goes over, the flag is up, a charge is off its door (by you, or in 협동 by a friend: what you were
## at yourself is then no work any more)
func worked(w: String, n: int) -> void:
	if work and what == w and use_n == n: _rest(); use = ""; what = ""
	match w:
		"nest": if tip <= 0.0 and str(GOALS[at].k) == "apron": broke = 1.0; _knock()
		"flag": if str(GOALS[at].k) == "tower" and chief == null: flag_up = 1.0; Snd.play("f2_flap", 1.0, POLE + Vector3(0, 9.0, 0), true)
		"charge":
			if n < 0 or n >= charges.size() or charges[n].done: return
			charges[n].k = 1.0; charges[n].done = true; Snd.play("f1_ready", 1.0); var m := charges.filter(func(q: Dictionary) -> bool: return not q.done).size()
			if m > 0: _say(["폭약 %d개 남음" % m, "", 1.6])
## whether any gun you carry wants rounds
func short() -> bool:
	for id: String in guns.slots:
		var W: Dictionary = Custom.weapon(id); if guns.wstate[id].reserve < W.reserve or guns.wstate[id].mag < W.mag: return true
	return false

# ---------------- the AN-2s and those who jump ----------------
## one comes in low over p from the side `a`, and n men jump on the way
func fly(p: Vector3, a: float, s: Skirmish.Squad, n: int, spread: float) -> void:
	if co == null: _fly(p, a, s, n, spread)
	else: co.fly(p, a, s, n, spread)
## (back: so far behind the first of several; share: what each of them pays of what he pays alone, 협동)
func _fly(p: Vector3, a: float, s: Skirmish.Squad, n: int, spread: float, back := 0.0, share := -1.0) -> void:
	var d := Vector3(sin(a), 0, cos(a)); var rig = spare.pop_back() if not spare.is_empty() else _an2(); rig.root.visible = true
	planes.push_back({"rig": rig, "at": p - d * (420.0 + back) + Vector3(0, 62, 0), "d": d, "to": p, "s": s, "n": n, "all": n, "w": spread, "next": 0.0, "share": share, "voice": JetVoice.new(0, "a2")})
func _an2():
	var rig = An2Art.make(fd.G, Transform3D(Basis.IDENTITY, Vector3(0, -400, 0))); rig.around(fd._col("horizon"), fd._col("zenith"), Color(0.30, 0.31, 0.22)); rig.blur = 1.0; rig.door = 1.0; rig.squat = Vector2(-0.10, -0.10); rig.root.visible = false; return rig
func _put_by(rig) -> void: if is_instance_valid(rig.root): rig.root.visible = false; rig.root.position = Vector3(0, -400, 0); spare.push_back(rig)
func _planes(dt: float) -> void:
	for i in range(planes.size() - 1, -1, -1):
		var q: Dictionary = planes[i]; q.at += q.d * 52.0 * dt; var along: float = (q.at - q.to).dot(q.d); var rig = q.rig; rig.spin = fposmod(rig.spin + dt * 2200.0, 360.0); rig.root.global_transform = Transform3D(AirRaid.facing(q.d), q.at); rig.pose(); q.next -= dt
		if q.n > 0 and along > -(q.all - 1) * 0.42 * 52.0 * 0.5 - 12.0 and q.next <= 0.0 and sk != null: q.next = 0.42; q.n -= 1; _jump(q)      # (the middle of their row over the place itself)
		if along > 700.0: _put_by(rig); planes.remove_at(i)
func _jump(q: Dictionary) -> void:
	var side: Vector3 = q.d.cross(Vector3.UP); var land: Vector3 = q.at + side * R.randf_range(-q.w, q.w) * 0.7 + q.d * 12.0; var p := sk.ways.open_at(Vector2(land.x, land.z)); var kind := "para" if q.n != 1 else "para_mg"
	var m := sk.put(q.s, kind, q.at.x, q.at.z, {"y": q.at.y - 2.5, "yaw": atan2(q.d.x, q.d.z), "hang": true}); var T: float = (q.at.y - 2.5 - Covers.foot(p)) / m.sink; m.drift = Vector3((p.x - q.at.x) / T, 0, (p.y - q.at.z) / T); if q.share >= 0.0: m.e.k.share = q.share
func _canopies(dt: float) -> void:
	chute.begin()
	for m: Skirmish.Man in sk.men.values(): if m.st == "hang": _canopy(m.e, m.t, m.sway)
	for e: Enemies.Foe in sk.aloft: _canopy(e, sk.aloft[e][3], sk.aloft[e][2])      # (shot on the way down)
	for i in range(folds.size() - 1, -1, -1):
		var f: Array = folds[i]; f[2] += dt; var k := smoothstep(0.0, 1.5, f[2]); if f[2] > 3.4: folds.remove_at(i); continue
		chute.put(Transform3D(Basis(Vector3.UP, f[1]).scaled(Vector3(1.0 + k * 0.25, lerpf(1.0, 0.05, k), 1.0 + k * 0.25)), f[0] + Vector3(1.6, 0.0, 1.1) * k), Color(0, 0, 0, 1.0 - smoothstep(2.4, 3.4, f[2])))
	chute.end()

func _canopy(e: Enemies.Foe, open_t: float, sway: float) -> void:
	var o := smoothstep(0.35, 1.5, open_t); var b := Basis(Vector3.UP, e.yaw) * Basis(Vector3.RIGHT, sin(sway * 1.3) * 0.10); chute.put(Transform3D(b.scaled(Vector3(lerpf(0.15, 1.0, o), lerpf(1.35, 1.0, o), lerpf(0.15, 1.0, o))), e.pos), Color(0, 0, 0, 1))
func _landed(p: Vector3, yaw: float) -> void: folds.push_back([p, yaw, 0.0])
## two of ours, low over your head and out to sea: the base's own strip is safe to fly from again
func _over_you() -> void:
	jet_t = 0.0; jet_x = player.pos.x; game.say_feed("우리 전투기 두 대가 바다로 나갑니다")
	for m: MeshInstance3D in jets: m.visible = true
func _jets(dt: float) -> void:
	if jet_t < 0.0: return
	if jet_t < JET_AT and jet_t + dt >= JET_AT: Snd.play("f2_jet", 1.0, null, true)
	jet_t += dt; var z := 900.0 - 210.0 * jet_t
	for i in jets.size(): jets[i].position = Vector3(jet_x + (18.0 if i == 0 else -20.0), 84.0 + 13.0 * i + z * 0.010, z + 46.0 * i); jets[i].rotation = Vector3(0, PI, 0.10 - 0.05 * i)
	if z < -1000.0:
		jet_t = -1.0
		for m: MeshInstance3D in jets: m.visible = false

# ---------------- what is made for it ----------------
## all of it once, as the place is built: the three charges, the shield before the nest's gun, the flag, the jets, two AN-2s
func _things() -> void:
	var own := AirbaseArt.solid(true); var pm := _pack_mesh(); var bulb := SphereMesh.new(); bulb.radius = 0.035; bulb.height = 0.07; bulb.radial_segments = 10; bulb.rings = 5; var red := Gfx.unlit(Color("ff3524"), false)
	for x: float in DOORS:
		var m := fd._mesh(pm, own, "Charge"); MoonShadow.caster(m); m.position = Vector3(x, fd.land.y(x, 121.6), 121.6); m.visible = false; packs.push_back(m)
		var l := MeshInstance3D.new(); l.mesh = bulb; l.material_override = red; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; l.position = Vector3(0.03, 0.705, 0.02); m.add_child(l); lamps.push_back(l)
	shield = fd._mesh(_shield_mesh(), own, "Shield"); MoonShadow.caster(shield); _stand_plate()
	var F: Array = fd.plan.get("flags", []); flag = fd.raise(POLE + Vector3(0, 1.9, 0), float(F[0][3]) if not F.is_empty() else 2.4); flag.visible = false
	var foot := Vector3(DISH.x, fd.land.y(DISH.x, DISH.z), DISH.z); var mast := fd._mesh(_mast_mesh(), own, "Mast"); mast.position = foot; beacon = fd._mesh(_beacon_mesh(), Gfx.unlit(Color("ff3a28"), false), "Beacon"); beacon.position = foot; beacon.visible = false
	for m: MeshInstance3D in [mast, beacon]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pouch = [_pouch_mesh(), own]
	for i in 2: var j := fd._mesh(JetNear.flying(), own, "Ours"); j.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; j.visible = false; jets.push_back(j); spare.push_back(_an2())
## the radar's lamps: one on a mast above its dome, seen from all over the base (on the dome itself the dome hides it from below), and one
## at each corner of its roof for whoever stands at its foot. The posts with their dark glass; the light in all five, which blink as one
const BULBS := [[Vector3(0, 23.25, 0), 0.25, 20.9], [Vector3(6.6, 11.2, 6.6), 0.12, 9.75], [Vector3(-6.6, 11.2, 6.6), 0.12, 9.75], [Vector3(6.6, 11.2, -6.6), 0.12, 9.75], [Vector3(-6.6, 11.2, -6.6), 0.12, 9.75]]
static func _mast_mesh() -> ArrayMesh:
	var k := ArtKit.new()
	for b: Array in BULBS:
		var p: Vector3 = b[0]; var r: float = b[1]; k.paint("c9c8c0", 0.3, 0.6, AirbaseArt.STEEL); BaseKit.rod(k, Vector3(p.x, b[2], p.z), p - Vector3(0, r, 0), r * 0.22); k.paint("4a100c", 0.0, 0.25, AirbaseArt.PLAIN, 0, 0.06); k.ball(p, Vector3.ONE * r * 0.9, 12, 7)
	return k.mesh()
static func _beacon_mesh() -> ArrayMesh:
	var k := ArtKit.new(); k.paint("ff3a28")
	for b: Array in BULBS: k.ball(b[0], Vector3.ONE * float(b[1]), 14, 7)
	return k.mesh()
## rounds left behind: a canvas pouch, its flap open, brass showing; lit a little of itself, to be seen in the grass
static func _pouch_mesh() -> ArrayMesh:
	var k := ArtKit.new(); k.paint("6d7446", 0.0, 0.9, AirbaseArt.CANVAS, 0, 0.30); k.rbox(Vector3(0.34, 0.22, 0.15), Vector3(0, -0.02, 0), 0.03, 2); k.at(Vector3(0, 0.09, -0.075), Vector3(-0.9, 0, 0)); k.rbox(Vector3(0.34, 0.15, 0.022), Vector3(0, 0.075, 0), 0.01, 1); k.pop()
	k.paint("2b2d26", 0.0, 0.7, AirbaseArt.PLAIN, 0, 0.1); k.rbox(Vector3(0.05, 0.226, 0.156), Vector3(0, -0.02, 0), 0.004, 1); k.paint("e0b04a", 0.8, 0.35, AirbaseArt.PLAIN, 0, 0.45)
	for i in 5: k.at(Vector3(-0.12 + i * 0.06, 0.085, 0.02), Vector3.ZERO); k.cyl(0.018, 0.018, 0.06, 10, true, true); k.at(Vector3(0, 0.045, 0), Vector3.ZERO); k.cyl(0.016, 0.004, 0.04, 10, true, true); k.pop(); k.pop()
	return k.mesh()
## a charge, as a player knows one at a glance: two canvas packs strapped together, a small box with a lamp on them
static func _pack_mesh() -> ArrayMesh:
	var k := ArtKit.new(); k.paint("4c5138", 0.0, 0.9, AirbaseArt.CANVAS); k.rbox(Vector3(0.62, 0.34, 0.36), Vector3(0, 0.17, 0), 0.035, 2); k.at(Vector3(-0.03, 0.34, 0.01), Vector3(0, 0.13, 0)); k.paint("565a3f", 0.0, 0.9, AirbaseArt.CANVAS); k.rbox(Vector3(0.44, 0.24, 0.30), Vector3(0, 0.12, 0), 0.03, 2); k.pop()
	k.paint("22241c", 0.0, 0.85, AirbaseArt.PLAIN)
	for x: float in [-0.17, 0.17]: k.rbox(Vector3(0.045, 0.352, 0.376), Vector3(x, 0.174, 0), 0.004, 1)
	k.rbox(Vector3(0.05, 0.60, 0.325), Vector3(-0.02, 0.30, 0.01), 0.004, 1); k.paint("2c2f31", 0.3, 0.55, AirbaseArt.STEEL); k.rbox(Vector3(0.20, 0.09, 0.14), Vector3(0.03, 0.625, 0.02), 0.01, 1); return k.mesh()
## the plate before the nest's gun: a slit to shoot through, open behind and at its sides
static func _shield_mesh() -> ArrayMesh:
	var k := ArtKit.new(); k.paint("5a6048", 0.5, 0.55, AirbaseArt.STEEL); k.rbox(Vector3(1.9, 0.70, 0.03), Vector3(0, 1.51, 0), 0.006, 1); k.rbox(Vector3(1.9, 0.20, 0.03), Vector3(0, 0.82, 0), 0.006, 1); k.paint("474c39", 0.5, 0.55, AirbaseArt.STEEL)
	for s: float in [-1.0, 1.0]: k.rbox(Vector3(0.16, 1.13, 0.036), Vector3(s * 0.87, 1.29, 0), 0.006, 1); k.rbox(Vector3(0.05, 0.74, 0.05), Vector3(s * 0.87, 0.37, -0.01), 0.006, 1); BaseKit.rod(k, Vector3(s * 0.87, 1.30, -0.02), Vector3(s * 0.87, 0.03, -0.72), 0.022)
	return k.mesh()
## one of each, too small to see: made ready behind the briefing (Game.begin), not at the first sight of it
func warm() -> Array:
	var of: Array = [packs[0], lamps[0], flag, jets[0]]; if not spare.is_empty(): of.append_array([spare[0].mi, spare[0].stand, spare[0].whirl, spare[0].panes])
	var out := RhinoArt.tiny(of.map(func(m: MeshInstance3D) -> Array: return [m.mesh, m, m.layers])); var mm := RaidArt.many(chute.mm.mesh, 1, chute.mm.use_custom_data); mm.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = chute.mi.material_override; mi.layers = chute.mi.layers; mi.custom_aabb = AABB(Vector3.ONE * -3000.0, Vector3.ONE * 6000.0); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; out.push_back(mi); return out

## what is heard as long as it lasts: the wind and the fires, the biplane that is nearest, the radar's motor: louder and higher as it
## comes up, sinking while theirs are at it; once it runs it runs on, and the lamp on its dome with it
const DISH := Vector3(146, 15.4, 26)
func _hums(dt: float) -> void:
	Snd.loop("f1_amb", 0.42); var near := {}; var best := INF
	for q: Dictionary in planes:
		var d: float = (q.at as Vector3).distance_to(player.pos); if d < best: best = d; near = q
	for q: Dictionary in planes:
		if is_same(q, near): q.voice.fly(dt, q.rig.root.global_transform, 0.85, 1.0)
		else: q.voice.tell(dt, q.at, q.d, 0.85)
	var up := at > 2 or held >= HOLD_T; var want := 1.0 if up else ((0.30 + 0.55 * held / HOLD_T) * (1.0 if runs else 0.62) if told.has("radar") else 0.0)
	hums = move_toward(hums, want, dt * (0.35 if want > hums else 0.6)); Snd.loop("f2_radar", 0.85 * hums * pow(minf(1.0, 11.0 / maxf(DISH.distance_to(player.pos), 1.0)), 1.15), 0.55 + 0.45 * hums)
	if is_instance_valid(beacon): beacon.visible = hums > 0.05 and fposmod(t, 1.4 if up else 0.7) < (0.7 if up else 0.18)
## out of the fight: they fall silent (Field.hush)
func hush() -> void:
	for n: String in ["f1_amb", "f2_radar"]: Snd.loop(n, 0.0)

## what stands behind the music (FinalMusic): 0 nobody has seen you, 1 a fight, 2 the last of a clock, of the radar's waves, of their commander
func mood() -> float:
	if ended or sk == null or game == null or game.ended or out_t >= 0.0: return 0.0
	var n := 0
	for s in sk.squads: if s.mode == "fight": n += s.men.size()
	var m := clampf(n / 5.0, 0.0, 1.0)
	match str(GOALS[at].k):
		"store": m = maxf(m, 1.0 + 0.9 * clampf((70.0 - clock) / 40.0, 0.0, 1.0))
		"radar": if told.has("radar"): m = maxf(m, 1.0 + 0.8 * smoothstep(0.4, 0.9, held / HOLD_T))
		"tower": if phase > 0: m = [0.0, 1.55, 1.75, 2.0][phase] if chief != null else 0.4
	return m
