class_name Skirmish
extends RefCounted
## The fight on foot in 최종장2's base (1.110.0): how a soldier of either side sees, walks, hides and shoots. A man takes one of the
## base's hiding places (Covers) against whoever he fights, keeps down behind it, comes up or steps out for a burst or two, and goes
## down again; he changes his magazine down there, throws himself flat to what whistles past him, runs from a grenade. His squad's
## head (Squad) sends one of them closer now and then, one round your side, one to look where you have gone; has a grenade thrown when
## you will not leave a corner; and with most of them down, what is left falls back on the next squad. Only so many (TOKENS) aim at you
## in earnest at a time: the others' rounds go by, so that many against you are loud before they are deadly.
## The paratroopers are Enemies' own (Foe.para: what strikes them, their bars, their deaths are its business); your two airmen (Mates)
## are the same kind of man on your side. What there is to do in the stage: Assault. How they look: TrooperArt.

## what each of them is: health; m/s at a run; a burst: rounds from, to, s between them; what one takes off you; s between bursts, from, to;
## how many bursts as he shows himself, from, to; a magazine; how far he shoots; how far from you he likes to be; grenades; his pay
const KINDS := {
	"para": {"name": "공수부대원", "wear": ["rifle", "rifle2", "rifle3"], "hp": 130.0, "speed": 4.9, "burst": [3, 5, 0.105], "dmg": 10.0, "rest": [0.40, 0.90], "show": [1, 3], "mag": 30, "range": 75.0, "want": 19.0, "nades": 1, "money": 1000, "r": 0.34, "h": 1.8, "snd": "far_rifle"},
	"para_mg": {"name": "기관총 사수", "wear": ["machine"], "hp": 230.0, "speed": 3.8, "burst": [14, 24, 0.078], "dmg": 7.0, "rest": [0.8, 1.5], "show": [2, 3], "mag": 100, "range": 95.0, "want": 31.0, "nades": 0, "money": 1500, "r": 0.36, "h": 1.8, "snd": "far_rifle", "blind": 5.0},
	"para_sap": {"name": "폭파조", "wear": ["sapper"], "hp": 150.0, "speed": 5.2, "burst": [3, 6, 0.10], "dmg": 10.0, "rest": [0.35, 0.8], "show": [1, 2], "mag": 30, "range": 60.0, "want": 13.0, "nades": 2, "money": 1500, "r": 0.34, "h": 1.8, "snd": "far_rifle"},
	"para_snipe": {"name": "저격수", "wear": ["sniper"], "hp": 120.0, "speed": 4.2, "burst": [1, 1, 0.1], "dmg": 130.0, "rest": [2.2, 3.2], "show": [2, 3], "mag": 10, "range": 170.0, "want": 90.0, "nades": 0, "money": 2500, "r": 0.34, "h": 1.8, "snd": "far_sniper", "still": true},
	"para_chief": {"name": "강하 대대장", "wear": ["chief"], "hp": 2200.0, "speed": 5.3, "burst": [12, 20, 0.075], "dmg": 9.0, "rest": [0.5, 1.0], "show": [2, 4], "mag": 75, "range": 95.0, "want": 17.0, "nades": 99, "money": 1000, "r": 0.38, "h": 1.86, "snd": "far_rifle", "blind": 4.0}}
const OURS := {"name": "", "wear": ["airman"], "hp": 400.0, "speed": 5.6, "burst": [3, 4, 0.10], "dmg": 20.0, "rest": [0.5, 1.0], "show": [2, 4], "mag": 30, "range": 60.0, "want": 20.0, "nades": 0, "money": 0, "r": 0.34, "h": 1.8, "snd": "far_smg"}

## what is said of each the first time one of them sees you (Main.first_met_line); their commander has a banner of his own
const FIRST_MET := {
	"para": "공수부대원 · 엄폐물 뒤에 숨어 싸웁니다 · 고개를 내밀 때 쏘세요",
	"para_mg": "기관총 사수 · 길게 쏘는 동안은 숙이고, 장전할 때 움직이세요",
	"para_sap": "폭파조 · 가까이 붙어 수류탄을 던집니다 · 멀리서 먼저 쏘세요",
	"para_snipe": "저격수 · 관제탑 난간에서 한 발씩 쏩니다 · 숨어서 다가가세요"}
## their pages in the book (Codex.foes): numbers from the tables the fight runs on, how many from who stands where (Assault.SQUADS)
static func cards() -> Array:
	var C := {}; var out: Array = []
	for s: String in Assault.SQUADS:
		for q: Array in Assault.SQUADS[s].men: C[q[0]] = int(C.get(q[0], 0)) + 1
	var card := func(k: String, o: Dictionary) -> void:
		var K: Dictionary = KINDS[k]; var e := {"st": ["최종장2"], "name": K.name, "hp": Codex.n(K.hp), "speed": Codex.ms(K.speed), "arms": "자동소총", "dmg": "한 발 " + Codex.num(K.dmg), "trait": "", "skill": "없음", "pay": int(K.money)}; e.merge(o, true); out.push_back(e)
	var easy := " · 이 책의 수치는 하드모드 기준이고 이지모드에서는 체력 80%, 데미지 절반"
	card.call("para", {"arms": "자동소총 · 수류탄 1개", "trait": "%d명 · 모래주머니나 벽 뒤에 숨어 있다가 고개를 내밀고 몇 발씩 쏨" % C.para + easy, "skill": "분대로 움직임 · 한 명씩 다가오거나 옆으로 돌아오고, 한자리에 오래 있으면 수류탄을 던지고, 많이 쓰러지면 다음 진지로 물러남"})
	card.call("para_mg", {"arms": "경기관총", "trait": "%d명 · 멀리서 자리를 지킴 · 탄띠가 비면 오래 장전함" % C.para_mg, "skill": "%d~%d발씩 길게 쏘아 고개를 들지 못하게 함" % [KINDS.para_mg.burst[0], KINDS.para_mg.burst[1]]})
	card.call("para_sap", {"arms": "자동소총 · 수류탄 2개", "trait": "%d명 · 탄약고 문 앞에서 폭약을 지킴" % C.para_sap, "skill": "다른 병사보다 가까이 붙어 싸움"})
	card.call("para_snipe", {"arms": "저격소총", "trait": "%d명 · 관제탑 난간을 떠나지 않음" % C.para_snipe, "skill": "한 발씩 멀리서 쏨 · 쏘고 나면 %s초쯤 쉼" % Codex.num(K_REST)})
	card.call("para_chief", {"boss": 1, "more": "chief", "arms": "큰 탄창 자동소총 · 수류탄", "trait": "관제탑 앞 · 머리가 약점 · 보물상자를 떨어뜨림", "skill": "체력 %s에서 연막 속으로 물러나며 증원을 부르고, %s에서 또 부름" % [BossBook.pct(Assault.CHIEF_AT[0]), BossBook.pct(Assault.CHIEF_AT[1])], "pay": int(KINDS.para_chief.money) * 20})
	return out
const K_REST := 2.7

const TOKENS := [3, 3]            # how many aim at you in earnest at a time: easy, hard
const HARM := [0.50, 1.0]         # what a round takes off you, of the kind's own
## a grenade for one who will not leave a corner: how long you have been within so many metres of one spot; from how near and how far one of
## them throws; s till one of them may throw again (half as long again on the easy mode)
const NADE := {"still": 4.5, "spot": 3.0, "near": 9.0, "far": 30.0, "wait": [7.0, 10.0]}
const EYE := 1.58; const EYE_LOW := 1.02
const STEP_V := 2.5               # m/s, out from behind a corner and back
const PIN := 1.0                  # s a man keeps his head down after a round has gone by it

var en: Enemies; var player: Player; var proj: Proj; var game = null; var world: World = null
var covers: Covers; var ways: FieldWays; var rng := RandomNumberGenerator.new()
var squads: Array[Squad] = []; var ours: Squad = null; var men := {}       # (men: a foe -> his Man)
var hard := true; var clock := 0.0; var tokens := {}; var nade_t := 6.0; var picks := 0; var did := {}      # (did: an order -> [how often given, how often somebody went])
var bark_t := 0.0
var still_at := Vector3.ZERO; var still_t := 0.0                             # how long you have not left a spot
var blind := false                                                           # (a film is on: nobody sees you, FieldFilm)
var ticks := 0                                                               # (frames counted here, so that a fight goes the same however fast it is drawn)
var aloft := {}                                                              # those shot under their parachutes, still coming down: a foe -> [drift, sink, sway, t]
var barks: Array = []                                                        # what they shout, over their heads: [man, words, s left]
var on_wake := Callable(); var on_fell := Callable(); var on_land := Callable()  # (squad); (man); (where, his yaw: he is down and his parachute falls together): the stage's
var co: CrewField = null                                                     # (협동, (다음 버전): who of them is thought for here, and what the others are told; alone none)

## (c, y: the place's covers and ways, from the fight before this one in it: Assault.begin)
func _init(e: Enemies, p: Player, pr: Proj, w: World, c: Covers = null, y: FieldWays = null) -> void:
	en = e; player = p; proj = pr; world = w; rng.seed = 24002; covers = c if c != null else Covers.new(); ways = y if y != null else FieldWays.new(); hard = Store.mode() == "hard"; covers.fresh(); ways.asked.clear()

## a squad that holds the ground r m round x, z
func squad(name: String, x: float, z: float, r: float) -> Squad: var s := Squad.new(); s.w = self; s.name = name; s.at = Vector2(x, z); s.r = r; s.R.seed = rng.randi(); squads.push_back(s); return s
## a man of theirs, put there; o: yaw, beat (the round he walks), y, hang (he comes down under a parachute), wear, hp, boss, name
func put(s: Squad, kind: String, x: float, z: float, o := {}) -> Man:
	var y: float = o.get("y", Covers.foot(Vector2(x, z), float(o.get("near", 0.0)))); var op := {"y": y, "yaw": float(o.get("yaw", rng.randf() * TAU)), "kit": "rifle", "hp": float(o.get("hp", KINDS[kind].hp)) * (1.0 if hard else 0.8), "wear": o.get("wear", "")}
	for k: String in ["boss", "name", "scale"]: if o.has(k): op[k] = o[k]
	var e := en.spawn(kind, x, z, op); var m: Man = men[e]; m.sq = s; m.no = s.men.size(); s.men.push_back(m); s.n0 += 1; m.post = e.pos; m.post_yaw = e.yaw; m.beat = o.get("beat", PackedVector2Array())
	if o.get("hang", false): m.hang()
	elif s.mode == "fight" or s.mode == "siege": m.rouse(0.1)
	return m
## (Enemies.spawn's: his body)
func build(e: Enemies.Foe, type: String, opts: Dictionary) -> void:
	e.para = true; e.g = Node3D.new(); e.g.rotation_order = EULER_ORDER_YXZ; en.add_child(e.g); var K: Dictionary = KINDS[type]; var wear := str(opts.get("wear", "")); if wear == "": wear = K.wear[rng.randi() % (K.wear as Array).size()]
	if co != null: opts["wear"] = wear      # (one who comes later is told of as he is)
	e.el = TrooperArt.make(e.g, wear, en.fx, e); e.no_far = true; e.eye_h = EYE; Skirmish.limbs(e); en.add_bar(e, Enemies.BAR_RED); var m := Man.new(); m.setup(self, e, K); men[e] = m
## where a shot strikes him: his head, chest, hips, legs, as his bones have them (Man.tell)
static func limbs(e: Enemies.Foe) -> void: e.parts = [{"o": Vector3(0, 1.66, 0.02), "r": 0.15, "mult": 1.0, "weak": true, "bomb": false}, {"o": Vector3(0, 1.3, 0), "r": 0.29, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, 0.98, 0), "r": 0.22, "mult": 0.9, "weak": false, "bomb": false}, {"o": Vector3(0, 0.5, 0), "r": 0.22, "mult": 0.7, "weak": false, "bomb": false}]

# ---------------- each frame ----------------
## (before Enemies.update: what is between them all)
func tick(dt: float) -> void:
	clock += dt; ticks += 1; covers.tick(dt); ways.step(); picks = 3; nade_t -= dt; bark_t -= dt; hard = Store.mode() == "hard"
	if still_at.distance_squared_to(player.pos) > NADE.spot * NADE.spot: still_at = player.pos; still_t = 0.0
	else: still_t += dt
	for s in squads: s.step(dt)
	_boots(dt)
	for i in range(barks.size() - 1, -1, -1):
		barks[i][2] -= dt; if barks[i][2] <= 0.0 or barks[i][0].e == null: barks.remove_at(i)
	for i in range(smokes.size() - 1, -1, -1):
		smokes[i][1] -= dt; if smokes[i][1] <= 0.0: smokes.remove_at(i)
func step(e: Enemies.Foe, dt: float) -> void:
	var m: Man = men.get(e)
	if m == null: return
	if co != null and not co.mine(m): co.show(m, dt); return      # (협동: he goes for a friend)
	if m.shown and co != null: co.takes(m)
	m.step(dt)
## the boots of whoever of theirs runs near you, each foot as it comes down: one who comes round behind you is heard to
const NEAR_BOOTS := 17.0
var boot_t := 0.0
func _boots(dt: float) -> void:
	boot_t -= dt
	for m: Man in men.values():
		if m.rig == null or m.rig.trod == m.trod: continue
		m.trod = m.rig.trod; var d := m.e.pos.distance_to(player.pos)
		if d < NEAR_BOOTS and boot_t <= 0.0 and m.rig.run_k > 0.35: boot_t = 0.07; Snd.play("f2_boot", 0.85 * (1.0 - d / NEAR_BOOTS) * m.rig.run_k, m.e.pos, true)
func clear() -> void:
	for m: Man in men.values(): m.over()
	if ours != null:
		for m in ours.men: m.over()
		ours.men.clear()
	for s in squads: s.men.clear(); s.next = null; s.w = null
	men.clear(); squads.clear(); ours = null; barks.clear(); tokens.clear(); aloft.clear(); on_wake = Callable(); on_fell = Callable(); on_land = Callable(); game = null; world = null; co = null

## whom your own two keep by: you (협동: the host, or while he is down a friend)
func led() -> Player: return player if co == null else co.led()

## how many of theirs live; of one squad
func alive() -> int: return men.size()
func left(s: Squad) -> int: return s.men.size()

# ---------------- what they know ----------------
static func feet(q) -> Vector3: return q.pos if q is Player else q.e.pos
func eye_of(q) -> Vector3: return q.pos + Vector3(0, q.eye, 0) if q is Player else q.eye()
## how high over the ground he aims at him
func mid_of(q) -> float: return 1.2 - 0.42 * q.low if q is Player else 1.2
func pace_of(q) -> Vector3: return Vector3(q.vel.x, 0, q.vel.z) if q is Player else (q as Man).vel
## one of theirs may aim at you in earnest
func token(m: Man) -> bool:
	if m.shown: return true      # (협동: at a friend, by leave of his copy)
	if tokens.has(m): tokens[m] = clock + 1.4; return true
	for q in tokens.keys(): if float(tokens[q]) < clock: tokens.erase(q)
	if tokens.size() >= TOKENS[1 if hard else 0]: return false
	tokens[m] = clock + 1.4; return true
## a shot of yours, or a blast: who hears it, and whose head it went past (a blast a long way off tells nobody anything here: the whole base burns)
const LOUD := 52.0
func noise(at: Vector3, r: float) -> void:
	r = minf(r, LOUD)
	for s in squads:
		if s.mode == "fight" or s.deaf or s.men.is_empty(): continue
		var rr := r * (0.5 if s.mode == "siege" else 1.0); if s.men.any(func(m: Man) -> bool: return Vector2(m.e.pos.x - at.x, m.e.pos.z - at.z).length() < rr): s.wake(at, 0.35)
	if at.distance_to(player.pos) < 3.0 and en.cam != null: past(at, -en.cam.global_basis.z, 90.0)
func past(o: Vector3, d: Vector3, far: float) -> void:
	Phys.raycast_static(o, d, far); var wall := Phys.rh_t + 0.8
	for m: Man in men.values():
		var v := m.chest() - o; var u := v.dot(d); if u < 2.0 or u > wall or (v - d * u).length_squared() > 1.4: continue
		if co != null and not co.mine(m): co.pins(m)
		else: m.pinned()
## smoke over a place: nobody sees through it for a while
var smokes: Array = []                                                       # [its middle, s left]
const SMOKE_R := 4.6; const SMOKE_T := 13.0
func smoke(p: Vector3) -> void:
	smokes.push_back([p + Vector3(0, 1.4, 0), SMOKE_T]); var b := (game.world.field as Field).boom if game != null and game.world.field != null else null; if b == null: return
	for i in 34:
		var a := rng.randf() * TAU; var q := sqrt(rng.randf()) * SMOKE_R * 0.8; b.soft_at(p + Vector3(cos(a) * q, rng.randf_range(0.3, 2.2), sin(a) * q), Vector3(cos(a), 0.35, sin(a)) * rng.randf_range(0.1, 0.5), rng.randf_range(SMOKE_T * 0.7, SMOKE_T), rng.randf_range(1.2, 1.9), 1.7, AirBoom.DUST, rng.randf() * 0.5)
	Snd.play("f2_smoke", 0.9, p, true)
func smoked(a: Vector3, b: Vector3) -> bool:
	for q: Array in smokes: if q[1] < SMOKE_T - 0.5 and Geometry3D.get_closest_point_to_segment(q[0], a, b).distance_squared_to(q[0]) < SMOKE_R * SMOKE_R * 0.7: return true
	return false
## something of yours about to go off near p: where, or INF
func danger(p: Vector3) -> Vector3:
	for q: Dictionary in proj.list: if ((q.kind == "grenade" and bool(q.get("bounced", false))) or (q.kind == "ghost" and q.of == "grenade" and (q.vel as Vector3) == Vector3.ZERO)) and (q.pos as Vector3).distance_squared_to(p) < 30.0: return q.pos      # (a ghost: a friend's)
	return Vector3.INF
func bark(m: Man, words: String, t := 1.5, sure := false) -> void:
	if co != null: co.barked(m, words, t, sure)
	if (bark_t > 0.0 and not sure) or m.e.dist > 48.0: return
	bark_t = 1.3; barks.push_back([m, words, t]); if barks.size() > 3: barks.pop_front()

# ---------------- Enemies' calls ----------------
func alarm(e: Enemies.Foe) -> void:
	if co != null and co.c.applying: return      # (협동: a squad that wakes is told of as one, CrewField.woke)
	var m: Man = men.get(e); if m == null or m.st == "hang" or m.sq == null: return
	if m.sq.mode != "fight": m.sq.wake(player.pos, 0.3)
	elif not e.alert: m.rouse(0.2)
func hurt(e: Enemies.Foe, dir: Vector3) -> void: var m: Man = men.get(e); if m != null and (co == null or co.hurts(m)): m.struck(dir)
func fell(e: Enemies.Foe) -> void:
	var m: Man = men.get(e); if m == null: return
	men.erase(e); covers.leave(m); tokens.erase(m); if m.sq != null: m.sq.men.erase(m); m.sq.lost_one(m)
	if m.st == "hang" and e.pos.y > Covers.foot(m.p2(), e.pos.y) + 1.0: aloft[e] = [m.drift, m.sink * 1.15, m.sway, m.t]; e.el.limp = true
	if on_fell.is_valid(): on_fell.call(m)
	m.over()
## one shot under his parachute hangs in it till he is down, and only then falls (Enemies.update_dying): whether he is still on the way
func sinks(e: Enemies.Foe, dt: float) -> bool:
	if not aloft.has(e): return false
	var q: Array = aloft[e]; q[2] += dt; q[3] += dt; e.pos += ((q[0] as Vector3) + Vector3(sin(q[2] * 1.1) * 0.35, -float(q[1]), cos(q[2] * 0.9) * 0.3)) * dt; var g := Covers.foot(Vector2(e.pos.x, e.pos.z), e.pos.y); var down := e.pos.y <= g
	if down: e.pos.y = g; aloft.erase(e); e.el.limp = false; e.el.act = ""; Snd.play("f2_land", 0.8, e.pos, true); if on_land.is_valid(): on_land.call(e.pos, e.yaw)
	e.dead_t = 0.0; e.g.position = e.pos; return not down

# ================ a squad ================
class Squad:
	var w: Skirmish; var name := ""; var at := Vector2.ZERO; var r := 25.0; var men: Array[Man] = []; var n0 := 0; var R := RandomNumberGenerator.new()
	var mode := "guard"                          # "guard" at their posts; "siege" shooting at a house (siege); "fight"
	var siege := Vector3.INF                     # what they shoot at till they see you
	var mark := Vector3.ZERO; var lost := 99.0   # where one of them last saw you; how long ago
	var next: Squad = null; var stay := false    # on whom they fall back; or not at all
	var bold := 1.0                              # how soon they come closer (1 as a rule)
	var think := 0.0; var flank_t := 8.0; var push_t := 6.0; var hunt_t := 5.0; var woke := false; var ours := false; var deaf := false      # (deaf: they keep to their posts, whatever they hear, till you come near or shoot at them)
	func saw(p: Vector3) -> void: mark = p; lost = 0.0
	## where they may go
	func within(x: float, z: float) -> bool: var o := w.led().pos if ours else Vector3.ZERO; var c := Vector2(o.x, o.z) if ours else at; var d := Vector2(x, z).distance_to(c); return d < r and not (ours and d < 1.6)      # (your own two: by you, not where you stand)
	func wake(p: Vector3, slow := 0.0) -> void:
		if mode == "fight": return
		if w.co != null: w.co.woke(self, p, slow)
		if mode == "siege":      # (they turn round to you one after the other, the nearest two first: the rest have the house to watch)
			var by := men.duplicate(); by.sort_custom(func(a: Man, b: Man) -> bool: return a.p2().distance_squared_to(Vector2(p.x, p.z)) < b.p2().distance_squared_to(Vector2(p.x, p.z)))
			for i in by.size(): by[i].late = maxf(0.0, i - 1) * (5.0 if w.hard else 7.0) * R.randf_range(0.85, 1.15)
		mode = "fight"; mark = p; lost = 1.0; flank_t = R.randf_range(5.0, 9.0); push_t = R.randf_range(4.0, 7.0); hunt_t = R.randf_range(4.0, 6.0)
		for m in men: m.rouse(slow + R.randf_range(0.0, 0.6))
		if not woke: woke = true; if w.on_wake.is_valid(): w.on_wake.call(self)
	func lost_one(_m: Man) -> void: push_t += 1.0
	func step(dt: float) -> void:
		lost += dt; if mode != "fight" or men.is_empty() or ours: return
		think -= dt; flank_t -= dt; push_t -= dt; if think > 0.0: return
		think = 0.5; var n := men.size(); var go := 0; var slow := 1.0 if w.hard else 1.5
		for m in men: if m.st == "run": go += 1
		if next != null and not stay and n0 >= 4 and n <= int(n0 * 0.4) and not next.men.is_empty() and (w.co == null or w.co.leads): fall_back(); return
		if go >= maxi(1, (n + 1) / 2): return
		if lost > hunt_t:      # (nobody has seen you for a while: one goes to look, the others with him a little way)
			hunt_t = lost + R.randf_range(3.0, 5.0) * slow; var a := pick(func(m: Man) -> float: return -m.off()); if a != null: a.order = "hunt"; a.say = "저쪽을 살펴라!"
			return
		if lost < 1.0: hunt_t = R.randf_range(4.0, 6.0) * slow
		if w.nade_t <= 0.0 and w.still_t > NADE.still and lost < 6.0:
			var b := pick(func(m: Man) -> float: return -INF if m.nades <= 0 or m.off() < NADE.near or m.off() > NADE.far else R.randf()); if b != null: b.order = "nade"; w.nade_t = R.randf_range(NADE.wait[0], NADE.wait[1]) * slow; return
		if flank_t <= 0.0 and n >= 3:
			flank_t = R.randf_range(8.0, 13.0) * slow; var c := pick(func(m: Man) -> float: return -INF if m.K.has("blind") else R.randf()); if c != null: c.order = "flank"; c.side = 1 if R.randf() < 0.5 else -1; c.say = "옆으로 돌아라!" if R.randf() < 0.6 else "엄호해!"
			return
		if push_t <= 0.0:
			push_t = R.randf_range(4.5, 8.0) * slow / bold; if w.player.hp < w.player.max_hp * 0.35: push_t *= 0.5
			var d := pick(func(m: Man) -> float: return -INF if m.K.has("blind") else m.off()); if d != null and d.off() > 11.0: d.order = "push"; d.say = "앞으로!"
	func pick(f: Callable) -> Man:
		var best: Man = null; var b := -INF
		for m in men: if m.st in ["low", "open", "up"] and m.order == "" and m.held <= 0.0 and not m.fixed.is_finite() and m.then != "gun" and (w.co == null or w.co.mine(m)): var s: float = f.call(m); if s > b: b = s; best = m
		return best
	## whether one more of them may be on his feet and running (no more than half are at once)
	func may_run() -> bool: return men.filter(func(m: Man) -> bool: return m.st == "run").size() < maxi(1, (men.size() + 1) / 2)
	func fall_back() -> void:
		if w.co != null: w.co.backs(self)
		for m in men.duplicate(): men.erase(m); m.sq = next; m.no = next.men.size(); next.men.push_back(m); next.n0 += 1; m.order = "back"
		if next.men.size() > 0: w.bark(next.men[-1], "물러나라!", 1.6, true)
		next.wake(mark, 1.5)

# ================ a man ================
class Man:
	var w: Skirmish; var e: Enemies.Foe; var rig: TrooperArt.Rig; var K: Dictionary; var us := false; var sq: Squad = null; var no := 0; var R := RandomNumberGenerator.new()
	var st := "guard"; var t := 0.0              # what he is at (guard, open, run, low, up, throw, lay, hang, land, down); for how long
	# whom he fights
	var foe = null; var sees := false; var at := Vector3.ZERO; var lost := 99.0; var seen := 0.0; var look_t := 0.0; var react := 0.0; var reach := 75.0
	# his cover: which spot, which way he shoots from it; where he stands behind it and where to shoot
	var spot := -1; var how := 0; var hid := Vector2.ZERO; var out := Vector2.ZERO; var bare_t := 0.0; var seek_t := 0.0
	# where he goes: his way; what he has asked for; what then
	var way := PackedVector2Array(); var wi := 0; var asked := false; var pace := 1.0; var stuck := 0.0; var was := Vector3.ZERO; var vel := Vector3.ZERO; var to_spot := -1; var to_how := 0; var then := ""; var tries := 0
	# his rifle, and the rest
	var left := 0; var gap := 0.0; var rest := 0.0; var shows := 0; var mag := 30; var nades := 0; var tossed := false; var order := ""; var side := 0; var say := ""; var held := 0.0; var pin := 0.0; var wait := 0.0; var wake_t := -1.0; var shots := 0
	# at his post; under his parachute
	var idle := 0; var trod := 0; var nest := false; var fixed := Vector2.INF; var mad := false      # (at a gun that stays where it is; in one spot, whatever comes; the commander's last rush)
	var late := 0.0                              # s he still has the house to watch, though others of his squad fight you
	var shown := false; var mark_t := 0.0; var said := Vector3i(-1, -1, 0); var mags := false; var pin_at := -9.0      # (협동, CrewField: he goes for a friend, whose copy thinks for him; how long he looks at whom he was said to fire at; what was last said of him)
	var post := Vector3.ZERO; var post_yaw := 0.0; var beat := PackedVector2Array(); var bi := 0; var bt := 0.0; var notice := 0.0; var sway := 0.0; var sink := 5.4; var drift := Vector3.ZERO; var dead_air := false

	func setup(w_: Skirmish, e_: Enemies.Foe, K_: Dictionary) -> void:
		w = w_; e = e_; K = K_; rig = e.el; rig.led = true; R.seed = w.rng.randi(); mag = K.mag; nades = K.nades; reach = K.range; at = w.player.pos; look_t = R.randf() * 0.2; bt = R.randf_range(1.0, 5.0); sway = R.randf() * TAU
		if Phys.land != null: rig.ground = func(x: float, z: float) -> float: return Covers.foot(Vector2(x, z), e.pos.y) if e != null else 0.0
	func over() -> void: w = null; e = null; rig = null; foe = null; sq = null
	func eye() -> Vector3: return e.pos + Vector3(0, lerpf(EYE, EYE_LOW, rig.low) * e.scale, 0)
	func chest() -> Vector3: return e.pos + Vector3(0, lerpf(1.3, 0.8, rig.low) * e.scale, 0)
	func p2() -> Vector2: return Vector2(e.pos.x, e.pos.z)
	func off() -> float: return Vector2(at.x - e.pos.x, at.z - e.pos.z).length()
	func go(s: String) -> void: st = s; t = 0.0
	func chance(q: float) -> bool: return R.randf() < q
	func sieging() -> bool: return not us and sq != null and (sq.mode == "siege" or late > 0.0)
	## he stays at p and fights from there (the gun in its nest, the sniper on his balcony)
	func hold_at(p: Vector2) -> void: fixed = p; e.pos.x = p.x; e.pos.z = p.y; post = e.pos
	## the gun that stands at p has nobody at it: he runs for it, and is its gunner from then on (_there)
	var gun_at := Vector2.INF
	func take_gun(p: Vector2) -> void:
		order = ""; gun_at = p; _leave()
		if to_spot >= 0: w.covers.taken.erase(to_spot); to_spot = -1
		_ask(p, "gun")
	func going() -> bool: return (then == "gun" and (asked or st == "run")) or (w.co != null and w.co.runs(self))
	## the commander: smoke round him, and off he goes behind it, to p; and near the end, straight at you
	func smoke_off(p: Vector2) -> void:
		w.smoke(e.pos)
		if w.co != null and not w.co.mine(self): return
		_leave(); order = ""; asked = false; var c := w.ways.near(p.x, p.y, 5); if c.x >= 0: _ask(Vector2(FieldWays._m(c.x), FieldWays._m(c.y)), "open")
	func furious() -> void:
		mad = true; e.speed *= 1.25
		if w.co == null or w.co.mine(self): _leave(); go("open")

	func step(dt: float) -> void:
		t += dt; pin = maxf(0.0, pin - dt); held -= dt; var p0 := e.pos
		if late > 0.0: late -= dt; if e.dist < 13.0 or pin > 0.0: late = 0.0
		if wake_t >= 0.0: wake_t -= dt; if wake_t < 0.0: _awake()
		if e.vel.length_squared() > 0.02 and st != "hang": w.en._ground_move(e, e.vel.x, e.vel.z, dt); e.vel *= exp(-dt * 6.0)
		elif e.vy != 0.0 and st != "hang": w.en._ground_move(e, 0.0, 0.0, dt)
		match st:
			"guard": _guard(dt)
			"hang": _hang(dt)
			"land": if t > 0.9: go("open"); rouse(0.0)
			_:
				_look(dt); _heed(dt)
				match st:
					"open": _open(dt)
					"run": _run(dt)
					"low": _low(dt)
					"up": _up(dt)
					"throw": _throw(dt)
					"lay": _lay(dt)
					"down": _down_(dt)
		if st != "hang" and st != "work_" and not fixed.is_finite():      # (nor does one leave the gun he mans)
			_round(w.player.pos, KEEP, dt)
			if w.co != null: w.co.clear_of(self, dt)
		vel = vel.lerp((e.pos - p0) / maxf(dt, 0.001), 1.0 - exp(-dt * 8.0)); tell()

	## what his body is told, and where it can be hit
	func tell() -> void:
		var on := st in ["up", "open"]; rig.aims = on and (sees or lost < 4.0 or st == "up") and wait <= 0.0; rig.knee = st == "land" or st == "down" or (st == "low" and how == Covers.OVER) or (st == "open" and sees and off() > 9.0 and t > 0.3); rig.act = "hang" if st == "hang" else "lay" if st == "lay" else ""
		rig.mark = at + Vector3(0, 1.3, 0) if e.alert and st != "run" and st != "hang" else Vector3.INF
		e.eye_h = lerpf(EYE, EYE_LOW, rig.low); e.H = lerpf(1.8, 1.25, rig.low) * e.scale
		if rig.tick < 2 or not e.g.visible or e.parts.is_empty(): return      # (your own two cannot be hit by you)
		var P := rig.P; var G := rig.G; var q: Array = e.parts; q[0].o = P[TrooperArt.HEAD] + G[TrooperArt.HEAD] * Vector3(0, 0.085, 0.02); q[1].o = P[TrooperArt.CHEST] + G[TrooperArt.CHEST] * Vector3(0, 0.10, 0.02); q[2].o = P[TrooperArt.HIPS] + G[TrooperArt.HIPS] * Vector3(0, 0.04, 0.0); q[3].o = (P[TrooperArt.SHL] + P[TrooperArt.SHR]) * 0.5

	# ---- standing guard ----
	func _guard(dt: float) -> void:
		if e.dist > 130.0: return
		if beat.size() > 1:
			bt -= dt
			if bt <= 0.0:
				var to := beat[bi] - p2(); var d := to.length()
				if d < 0.25: bi = (bi + 1) % beat.size(); bt = R.randf_range(1.5, 4.0)
				else: _walk(to / d * 1.3, dt); _turn(atan2(to.x, to.y), 4.0, dt)
		else:
			bt -= dt; if bt <= 0.0: bt = R.randf_range(2.5, 6.0); e.idle_yaw = post_yaw + R.randf_range(-0.7, 0.7)
			_turn(e.idle_yaw if e.has_idle_yaw else post_yaw, 1.4, dt); e.has_idle_yaw = true
		_notice(dt)
	## whether he sees you from there
	func _notice(dt: float) -> void:
		look_t -= dt; if look_t > 0.0 or w.blind or e.dist > (26.0 if sq.deaf else 60.0) or w.en.unseen() or (w.co != null and w.co.off()): return
		look_t = 0.2; var p := w.eye_of(w.player); var me := eye(); var d2 := me.distance_to(p); var a := absf(wrapf(atan2(p.x - me.x, p.z - me.z) - e.yaw, -PI, PI)); var ok := d2 < 50.0 and (a < 1.05 or d2 < 6.5) and Phys.line_of_sight(me, p) and not w.smoked(me, p)
		notice = clampf(notice + (0.2 * (1.9 - d2 / 40.0) * (1.0 if w.hard else 0.75) if ok else -0.12), 0.0, 1.0)
		if notice >= 0.5: sq.wake(w.player.pos, 0.12); wake_t = minf(wake_t, 0.05); e.seen_t = 0.45; e.seen0 = 0.45; w.bark(self, "적이다!" if chance(0.6) else "저기 있다!", 1.4, true)
	## he has noticed, or been told: in s
	func rouse(s: float) -> void: if st in ["guard", "open"] and wake_t < 0.0 and not (e.alert and st == "open"): wake_t = s
	func _awake() -> void:
		wake_t = -1.0; if st != "guard" and e.alert: return
		if not us and w.en.first_met.is_valid() and (sq == null or sq.mode == "fight"): w.en.first_met.call(e)
		e.alert = true; e.state = "engage"; if sieging(): at = sq.siege; lost = 0.0
		elif sq != null: at = sq.mark; lost = sq.lost
		react = _ready(); go("open"); seek_t = 0.0
	func _ready() -> float: return R.randf_range(0.22, 0.50) * (1.0 if w.hard else 1.4)

	# ---- seeing ----
	func _look(dt: float) -> void:
		if foe is Man and ((foe as Man).e == null or not (foe as Man).e.alive): foe = null; sees = false; look_t = 0.0
		look_t -= dt; lost += dt; seen = seen + dt if sees else 0.0
		if look_t <= 0.0:
			look_t = R.randf_range(0.18, 0.30) * (1.0 if e.dist < 60.0 else 1.6); var best = _whom(); sees = best != null
			if sees and foe != best: foe = best; seen = 0.0
		if sees:
			at = Skirmish.feet(foe); lost = 0.0
			if not us and foe is Player: sq.saw(at)
		elif sieging(): at = sq.siege; lost = 0.5
		elif sq != null and not us and sq.lost < lost: at = sq.mark; lost = sq.lost
	func _whom():
		var me := eye(); var best = null; var b := INF
		if not us:
			if late > 0.0: return null
			var p := w.eye_of(w.player); var d := me.distance_to(p)
			if d < reach and not w.blind and not w.en.unseen() and w.player.hp > 0.0 and Phys.line_of_sight(me, p) and not w.smoked(me, p):
				if sq.mode != "siege" or d < 14.0 or absf(wrapf(atan2(p.x - me.x, p.z - me.z) - e.yaw, -PI, PI)) < 0.9: best = w.player; b = d - (8.0 if foe == w.player else 0.0); if sq.mode != "fight": sq.wake(w.player.pos, 0.15); w.bark(self, "뒤다!" if chance(0.5) else "저기 있다!", 1.4, true)
			if w.ours != null and sq.mode == "fight":
				for m in w.ours.men:
					if m.st == "down": continue
					var q := m.eye(); var d2 := me.distance_to(q) * 1.5; if d2 < minf(b, reach) and Phys.line_of_sight(me, q) and not w.smoked(me, q): best = m; b = d2
			return best
		var near: Array = []      # (yours: the nearest few of theirs that are up)
		for m: Man in w.men.values(): if m.e.alert or m.st == "hang" or w.player.pos.distance_squared_to(m.e.pos) < 400.0: var d := me.distance_squared_to(m.e.pos); if d < reach * reach: near.push_back([d - (64.0 if m == foe else 0.0), m])
		near.sort_custom(func(a: Array, c: Array) -> bool: return a[0] < c[0])
		for k in mini(4, near.size()): var m: Man = near[k][1]; if Phys.line_of_sight(me, m.eye()) and not w.smoked(me, m.eye()): return m      # (his head over the sandbags is enough, as yours is for them)
		return null
	## what drives him out of where he is: a grenade by him
	func _heed(_dt: float) -> void:
		if us or st == "run" or w.ticks % 9 != no % 9 or K.has("still"): return
		var g := w.danger(e.pos); if not g.is_finite(): return
		var d := Vector2(e.pos.x - g.x, e.pos.z - g.z); if d.length() < 0.2: d = Vector2.from_angle(R.randf() * TAU)
		for k in 5:
			var q := p2() + d.normalized().rotated([0.0, 0.7, -0.7, 1.4, -1.4][k]) * 7.0; var c := w.ways.near(q.x, q.y, 2)
			if c.x >= 0 and w.ways.clear(p2(), Vector2(FieldWays._m(c.x), FieldWays._m(c.y))): _leave(); way = PackedVector2Array([Vector2(FieldWays._m(c.x), FieldWays._m(c.y))]); wi = 0; then = "open"; pace = 1.15; go("run"); w.bark(self, "수류탄!", 1.2, true); return
	func pinned() -> void:
		if pin <= 0.0 and st == "up" and chance(0.6): _hide()
		pin = PIN; if st == "guard" and not (sq.deaf and e.dist > 40.0): sq.wake(w.player.pos, 0.1)
	func struck(_dir: Vector3) -> void:
		pin = PIN; if st == "guard": sq.wake(w.player.pos, 0.05); wake_t = minf(maxf(wake_t, 0.0), 0.1)
		elif st == "up" and chance(0.75): _hide()

	# ---- walking ----
	func _turn(yaw: float, rate: float, dt: float) -> void: w.en._turn_toward(e, yaw, rate, dt)
	func _face(dt: float, rate := 9.0) -> void: _turn(atan2(at.x - e.pos.x, at.z - e.pos.z), rate, dt)
	func _walk(v: Vector2, dt: float) -> bool: return w.en._ground_move(e, v.x, v.y, dt)
	## nobody runs through q (you; and one of your two, the other): he goes round it, on the side he is on already, and gives way to you
	## as you come at him. Your own two ran through your eyes, and you saw them from within
	const KEEP := 1.05
	func _round(q: Vector3, keep: float, dt: float) -> void:
		if absf(q.y - e.pos.y) > 1.5: return
		var n := p2() - Vector2(q.x, q.z); var d := n.length(); if d >= keep: return
		n = n / d if d > 0.02 else Vector2(cos(e.yaw), -sin(e.yaw))
		var go := (way[wi] - p2()).normalized() * float(K.speed) if st in ["run", "aid"] and wi < way.size() else Vector2(vel.x, vel.z)
		var into := -go.dot(n); var by := go + n * into; if by.length_squared() < 0.09: by = n.orthogonal() * (1.0 if no % 2 == 0 else -1.0)
		_walk(n * minf((keep - d) / maxf(dt, 0.001), 9.0) + by.normalized() * clampf(into, 0.0, 4.0), dt)
	## a step or two to q, still facing whom he fights
	func _creep(q: Vector2, v: float, dt: float) -> bool:
		var to := q - p2(); var d := to.length(); if d < 0.06: return true
		_walk(to / d * minf(v, d / maxf(dt, 0.001)), dt); return d < 0.12
	func _leave() -> void: w.covers.leave(self); spot = -1; how = 0
	## a place to hide, and the way there: whether there was one to try. apart: another than he is in, at least so far off, from which
	## he can see whom he fights
	func seek(rad: float, want: float, lo: float, hi: float, sd := 0, apart := 0.0) -> bool:
		if fixed.is_finite(): return false
		if asked or w.picks <= 0: return false
		w.picks -= 1; var c := w.covers.best(self, e.pos, at, rad, want, lo, hi, R, sd, sq.within if sq != null else Callable(), not (sq != null and sq.mode == "siege"), apart)
		if c.is_empty() or c[0] == spot or ((apart > 0.0 or us) and not c[2]): return false
		to_spot = c[0]; to_how = c[1]; w.covers.take(to_spot, self); _ask(w.covers.at[to_spot], "low"); return true
	func _ask(q: Vector2, then_: String) -> void: asked = true; then = then_; w.ways.ask(e.pos, Vector3(q.x, Covers.foot(q, e.pos.y), q.y), _told)
	func _told(p: PackedVector2Array) -> void:
		asked = false; if w == null or shown: return
		var d := 0.0; var a := p2(); var s := 0.0
		for q in p: d += q.distance_to(a); a = q
		if not p.is_empty(): s = p[-1].distance_to(p2())
		if p.is_empty() or (to_spot >= 0 and d > s * 2.4 + 14.0):
			if to_spot >= 0: w.covers.taken.erase(to_spot); w.covers.shun(to_spot); to_spot = -1
			tries += 1; return
		if spot >= 0 and spot != to_spot: w.covers.taken.erase(spot)
		spot = -1; way = p; wi = 0; pace = 1.0; stuck = 0.0; was = e.pos; go("run")
	func _run(dt: float) -> void:
		if wi >= way.size(): _there(); return
		var to := way[wi] - p2(); var d := to.length()
		if d < (0.14 if wi == way.size() - 1 else 0.5) or (d < KEEP * 2.0 and way[wi].distance_to(Vector2(w.player.pos.x, w.player.pos.z)) < KEEP):      # (there; or you stand there)
			wi += 1
			if wi >= way.size(): _there()
		else:
			var v: float = K.speed * pace * (1.0 if pin <= 0.0 else 1.08); if wi == way.size() - 1: v = minf(v, 1.2 + d * 5.0)
			_walk(to / d * minf(v, d / maxf(dt, 0.001)), dt); _turn(atan2(to.x, to.y), 11.0, dt)
		stuck += dt
		if stuck > 0.7:
			if was.distance_squared_to(e.pos) < 0.16:   # (he gets no farther)
				tries += 1; way = PackedVector2Array(); go("open"); seek_t = 0.2
				if to_spot >= 0: w.covers.taken.erase(to_spot); w.covers.shun(to_spot); to_spot = -1
			was = e.pos; stuck = 0.0
	func _there() -> void:
		way = PackedVector2Array(); tries = 0; var th := then; then = ""
		if to_spot >= 0 and th == "low":
			spot = to_spot; how = to_how; to_spot = -1; hid = w.covers.at[spot]; out = w.covers.stand(spot, how, Vector2(at.x, at.z)); wait = R.randf_range(0.15, 0.7); bare_t = 0.0; go("low")
		elif th == "bound": go("open"); seek_t = R.randf_range(1.2, 2.0); shows = 1; left = 0; rest = 0.0; react = _ready() * 0.7
		elif th == "guard": go("guard")
		elif th == "lay": go("lay")
		elif th == "gun":
			if p2().distance_to(gun_at) > 1.5: go("open"); seek_t = 0.0; return      # (that was the way to somewhere he had asked for before)
			mans()
		else: go("open"); seek_t = 0.0
	## he is at the gun he ran for, and its gunner
	func mans() -> void:
		if not nest: K = Skirmish.KINDS.para_mg; mag = K.mag; reach = K.range; shows = 0; left = 0; rig.wear(rig.has.filter(func(n: String) -> bool: return not TrooperArt.GUNS.has(n)) + ["machine"]); rig.reload()
		nest = true; fixed = gun_at; go("open"); seek_t = 0.0
		if w.co != null: w.co.nested(self)

	# ---- behind something ----
	func _low(dt: float) -> void:
		_creep(hid, STEP_V, dt); _face(dt)
		if mag <= 0 and rig.mag_t < 0.0: rig.reload(); wait = maxf(wait, TrooperArt.MAG_T + 0.1); mag = K.mag
		if how != Covers.OVER or lost < 2.5:      # (does it still hide him from there?)
			if w.covers.good(spot, Vector2(at.x, at.z)) & how == 0: bare_t += dt
			else: bare_t = 0.0
		if bare_t > 0.45: bare_t = 0.0; _leave(); go("open"); seek_t = 0.0; return
		if order != "" and t > 0.25 and pin <= 0.4: if _obey(): return
		if idle > 1 and t > 0.25 and pin <= 0.0 and not asked and _shift(): return
		wait -= dt * (0.45 if pin > 0.0 else 1.0); if wait > 0.0 or asked: return
		if lost > 9.0 and not (sq != null and sq.mode == "siege"): wait = 0.6; return      # (nobody knows where you are: he waits)
		out = w.covers.stand(spot, how, Vector2(at.x, at.z)); shows = R.randi_range(K.show[0], K.show[1]); left = 0; rest = 0.0; react = _ready(); go("up")
	func _up(dt: float) -> void:
		if how != Covers.OVER: _creep(out, STEP_V, dt)
		if sees: idle = 0
		_face(dt); if not _fire(dt) and t > 0.8: idle += 1; var D: Array = w.did.get_or_add("up", [0, 0]); D[0] += 1; D[1] += 1 if idle > 1 else 0; _hide()
		elif t > 6.0: _hide()
	func _hide() -> void: wait = R.randf_range(0.7, 1.7) * (1.0 if w.hard else 1.25); w.tokens.erase(self); go("low")
	## out in the open: down on a knee and shooting, till he has found something to get behind
	func _open(dt: float) -> void:
		_face(dt); seek_t -= dt
		if fixed.is_finite() and not K.has("still"):      # (at his gun; driven from it by a grenade, he goes back)
			var d0 := fixed.distance_to(p2()); if d0 > 1.2:
				if not asked and seek_t <= 0.0: seek_t = 1.0; gun_at = fixed; _ask(fixed, "gun")
			elif d0 > 0.05: _creep(fixed, STEP_V, dt)
		if order != "" and not asked: if _obey(): return
		if seek_t <= 0.0 and not asked:
			seek_t = R.randf_range(0.5, 1.0); var d := off(); if seek(26.0, clampf(K.want, d - 14.0, d + 8.0), 5.0, maxf(48.0, d + 6.0)): return
			if tries > 3 and sq != null and not sq.within(e.pos.x, e.pos.z): tries = 0; _ask(sq.at + Vector2.from_angle(R.randf() * TAU) * 4.0, "open"); return
		if shows <= 0 and left == 0: shows = R.randi_range(K.show[0], K.show[1]); rest = R.randf_range(0.4, 0.9)
		if mag <= 0 and rig.mag_t < 0.0: rig.reload(); mag = K.mag; rest = TrooperArt.MAG_T
		_fire(dt)
	func _obey() -> bool:
		var o := order; var went := _go_as_told(o); var gone_ := went or asked; var D: Array = w.did.get_or_add(o, [0, 0]); D[0] += 1; D[1] += 1 if gone_ else 0
		if gone_:
			if say != "": w.bark(self, say)
		elif sq != null:      # (he cannot: another may try)
			held = 7.0; sq.think = minf(sq.think, 0.2)
			if o == "push": sq.push_t = minf(sq.push_t, 0.8)
			if o == "flank": sq.flank_t = minf(sq.flank_t, 0.8)
		say = ""; return went
	func _go_as_told(o: String) -> bool:
		var d := off(); order = ""
		match o:
			"push": return seek(24.0, clampf(d - 9.0, 8.0, 40.0), 6.0, maxf(8.0, d - 2.0), 0, 4.0) or _bound()
			"flank":      # (round to that side, else to the other: from one thing to hide behind to another, or over open ground)
				for sd: int in [side, -side]: if seek(34.0, clampf(d - 3.0, 9.0, 26.0), 6.5, 40.0, sd, 6.0): return true
				return _bound(side) or _bound(-side)
			"hunt":
				if seek(30.0, 7.0, 3.0, maxf(10.0, d - 3.0), 0, 3.0): return true
				if d > 5.0 and not asked: _ask(Vector2(at.x, at.z), "open"); return false
			"back":
				_leave(); var q := sq.at + Vector2.from_angle(R.randf() * TAU) * minf(sq.r * 0.4, 7.0); var c := w.ways.near(q.x, q.y, 4); if c.x >= 0 and not asked: _ask(Vector2(FieldWays._m(c.x), FieldWays._m(c.y)), "open")
				return false
			"nade": tossed = false; rig.toss(); go("throw"); w.bark(self, "수류탄 투척!", 1.2, true); return true
		return false
	## he has stood up twice and seen nobody from there, though they know where you are: somewhere he can see you from
	func _shift() -> bool:
		if sq == null or sq.mode != "fight" or sq.lost > 8.0 or not sq.may_run(): return false
		idle = 0; var d := off(); return seek(30.0, clampf(d - 4.0, 8.0, K.want + 8.0), 5.0, maxf(20.0, d + 4.0), 0, 3.0) or _bound()
	## nothing stands there to hide behind: a rush over open ground, and down on a knee to shoot; nearer to you, or round to a side
	func _bound(sd := 0) -> bool:
		var d := off(); if d < (15.0 if sd == 0 else 9.0) or asked or pin > 0.0 or fixed.is_finite() or K.has("blind") or not chance(0.7 if w.hard else 0.5): return false
		var to := (Vector2(at.x, at.z) - p2()) / d
		for k in 4:
			var q := p2() + to.rotated(([0.0, 0.5, -0.5, 0.9][k] if sd == 0 else -sd * [1.1, 0.8, 1.35, 0.6][k]) + R.randf_range(-0.2, 0.2)) * R.randf_range(7.0, 11.0); if not sq.within(q.x, q.y) or not w.ways.fits(q, 0.45): continue
			var y := Covers.foot(q, e.pos.y); if absf(y - e.pos.y) > 2.5 or not Phys.line_of_sight(Vector3(q.x, y + 1.1, q.y), at + Vector3(0, 1.25, 0)): continue
			to_spot = -1; _ask(q, "bound"); return true
		return false
	func _throw(dt: float) -> void:
		_face(dt, 12.0)
		if not tossed and t >= TrooperArt.TOSS_AT:
			tossed = true; nades -= 1; var a := rig.palm(); var b := at + Vector3(R.randf_range(-1.0, 1.0), 0.1, R.randf_range(-1.0, 1.0)); w.proj.egrenade(a, b, "nade")
			if w.co != null: w.co.nade(self, a, b)
		if t > TrooperArt.TOSS_T:
			if spot >= 0: _hide()
			else: go("open")

	# ---- shooting ----
	## his trigger: a burst, a breath, another; false once he has given what he came up for, or sees nothing to shoot at
	func _fire(dt: float) -> bool:
		if rig.up < 0.9 or rig.mag_t >= 0.0: return true
		gap -= dt
		if left > 0:
			if gap <= 0.0: _shot(); left -= 1; mag -= 1; gap += K.burst[2]; if mag <= 0: left = 0
			if left == 0: shows -= 1; rest = R.randf_range(K.rest[0], K.rest[1])
			return true
		rest -= dt; if shows <= 0 or mag <= 0: return false
		if rest > 0.0: return true
		if not sees and lost > float(K.get("blind", 1.6)) and not sieging(): return false
		if sees: react -= dt; if react > 0.0: return true
		if absf(wrapf(atan2(at.x - e.pos.x, at.z - e.pos.z) - e.yaw, -PI, PI)) > 0.35: return true
		left = R.randi_range(K.burst[0], K.burst[1]); gap = 0.0
		if w.co != null: w.co.burst(self)
		return true
	func _shot() -> void:
		var d := off(); var from := rig.muzzle(); var v := w.pace_of(foe) if foe != null and sees else Vector3.ZERO; var aim := at + Vector3(0, w.mid_of(foe) if foe != null else 1.2, 0) + v * (d / 150.0); var s := 0.30 + d * 0.021; shots += 1
		if us: _mine(from, aim, d); return
		if sieging(): aim = sq.siege + Vector3(R.randf_range(-6.0, 6.0), R.randf_range(-0.6, 1.4), R.randf_range(-0.5, 0.5)); s = 0.4
		elif sees and foe is Player:
			s = (s + (foe as Player).speed_xz * 0.07) * (1.9 - minf(1.0, seen * 0.55))
			if not w.token(self): s = maxf(s * 1.6, 2.3 + d * 0.04)
		else: s = 0.9 + d * 0.03
		if K.has("blind"): s *= 1.25
		if not Phys.line_of_sight(from, from + (aim - from).normalized() * 1.6): from = eye() + (aim - eye()).normalized() * 0.4      # (his barrel in the wall he stands behind)
		w.proj.bullet(from, aim, 90.0, float(K.dmg) * HARM[1 if w.hard else 0] * e.dmg_mul, s, "them"); rig.shot(); Snd.play(K.snd, 1.0, e.pos)
		if foe is Man and sees and not shown and chance(0.10): (foe as Man).mate_hurt(float(K.dmg))

	# ---- your two (Mates) ----
	func _mine(_from: Vector3, _aim: Vector3, _d: float) -> void: pass
	func mate_hurt(_dmg: float) -> void: pass
	func _lay(_dt: float) -> void: pass
	func _down_(_dt: float) -> void: pass

	# ---- under his parachute ----
	func hang() -> void: go("hang"); e.alert = true; e.angry = true; e.state = "move"
	func _hang(dt: float) -> void:
		sway += dt; e.pos += (drift + Vector3(sin(sway * 1.1) * 0.35, -sink, cos(sway * 0.9) * 0.3)) * dt; var g := Covers.foot(p2(), e.pos.y)
		if e.pos.y <= g:
			e.pos.y = g; e.vy = 0.0; e.angry = false; post = e.pos; go("land"); Snd.play("f2_land", 0.9, e.pos, true)
			if w.on_land.is_valid(): w.on_land.call(e.pos, e.yaw)
