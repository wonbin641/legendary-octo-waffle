class_name HeroTower
extends Node3D
## 거대 룬 포탑, the active skill that stage 6 finished as the dwarf leaves the 주인공 (1.102.0, the owner's, C-ㄷ-4: "드워프 보상은
## 액티브 스킬은 지금 드워프의 궁극기와 같아. 포탑을 건설하고, … 망치로 포탑을 때리면 포탑체력이 회복돼. … 이 포탑은 거대포탑이고 사람키의
## 3배이다"; Law.REWARD). It is the dwarf's ultimate of stage 6 (Races.ULT.dwarf, RealmKit._dome) in stages 1 to 5, with its
## numbers as they are there:
## - a gauge fills as you fight (Races.GAUGE: by the clock, by what your shots do, by whom you fell; nothing while the turret
##   stands), and full, X (a pad's right stick pressed, a button on a touch screen) sets the turret up before you: three
##   people tall, smaller only where there is no room for that (RuneTower.spot);
## - it stands 12 s. Every 0.6 s a missile at the nearest foe it can reach (28 each; whoever is inside its wall first), which
##   follows him, and climbs over the edge to one who stands higher (RuneTower.way); a wall of steam 6 m round it: whoever of theirs is inside is slower and scalded, what is shot from outside at
##   you inside does a fifth less, and your shield fills there;
## - its health, and what the wall's shield gives, is the dwarf's as big as you are to him (a dwarf has 225, you 1000: K), for
##   what these stages' enemies deal is made for your 1000;
## - they shoot at it and strike it as they do you: whatever flies at it stops at its pillar, blasts reach it, and now and
##   then one who sees it goes for it instead of you (lure). Broken, it falls apart;
## - your rune hammer (V before it: Guns.melee_start) gives it back 15 % of its health a stroke (Races.HAMMER).
## What it fells is yours: it counts and pays as yours, never as a shot to the head.
## Whoever goes for it does so with his own moves and at his own numbers: for his turn the enemies' code is given Stand in
## your place, which stands at the turret's side and passes every blow on to it (Enemies.update: lure, then back).
## Held by Enemies (turret), as 응애 is (pal): made by Game.begin, gone with the fight. The turret's body as the enemies meet it
## is Enemies.tower, while one stands.
## 협동 (1.114.0): a friend's stands on your copy too (of: whose; Crew.towers): seen, in the way, shooting and steaming as his
## does, its wall yours to stand behind; what it does to them, what they do to it and when it ends is his copy's to say.

const K := 1000.0 / 225.0           # how much more there is of you than of a dwarf (Player.MAX_HP, Races.LIST.dwarf.hp)
const DOWN := 60.0                  # a zombie lying down is as good as this much farther off: only when nobody is up
const AGAIN := Vector2(2.2, 3.6)    # how long one of them goes for it, or for you, before he thinks again (s: Folk._choose's)
const BITE := 20.0                  # a zombie's teeth on it (in stage 2 and at 2-1's wall, where there is no health, a bite has no number): with the whole village at it, it stands about as long as its time
const HIGH := 7.0                   # how high its wall reaches (RealmKit.lay's "h")

var game: Game; var en: Enemies; var you: Player; var fx: Fx
var gauge := 0.0
var body: RuneTower.Body = null     # while it stands
var hp := 0.0; var left := 0.0      # its health; how long it stands yet
var eye := RuneTower.Eye.new()      # whom it shoots at, and how its missiles get there
var shots: Array = []               # its missiles: {p, v, life, age, seek, to (where he was last), off (from its mouth), node; from, over, u: its curve}
var stand := Stand.new()
var built := 0; var fired := 0; var struck_n := 0; var mended := 0.0; var lost := 0.0   # (for the checks and the bots: turrets, missiles, those that hit, health given back and lost)
var rig: TurretArt.Rig; var bar: HpBar; var dome: UltArt.Area = null   # (its wall, and the line where it ends: the dwarf's own ultimate's, 1.107.0)
var _old: Array = []                # those folding away or lying broken, till they are gone
var _thin: Array = []               # their walls, thinning out
var _bolt_t := 0.0; var _steam_t := 0.0
var of := -1; var _told := 1.0      # 협동: whose it is, if a friend's; the health last told of yours

## You as one who goes for the turret finds you: at its side nearest him, and what he does to you done to it
class Stand:
	extends Player
	var of: HeroTower
	func hurt(dmg: float, from: Vector3, _zone := "body", _sure := false) -> void: of.hurt(dmg, of.side(from), from)
	func slip(_from: Vector3) -> bool: return false
	func launch(_v: Vector3) -> void: pass
	func immune() -> bool: return true
	func resists(_what: String) -> bool: return true

static func U() -> Dictionary: return Races.ULT.dwarf
static func full() -> float: return Races.full("dwarf")   # 2000
static func most() -> float: return roundf(float(Races.ULT.dwarf.hp) * K)   # 2000
## whether you have it in this stage: won, and not in stage 6, where you are one of the peoples yourself
static func joins(g: Game) -> bool: return g.rm == null and g.stage != Store.ST_DUEL and g.world.airbase == null and g.world.field == null and Law.has_active("tower")   # (nor in 1-3's duel: nothing but the light-saber there, 1.107.0; nor in 최종장: two of your own airmen are with you there, 1.110.0)

static func make(g: Game) -> HeroTower:
	var t := HeroTower.new(); t.name = "HeroTower"; t.game = g; t.en = g.enemies; t.you = g.player; t.fx = g.fx; t.stand.of = t
	g.enemies.add_child(t); g.player.cover = t.cover
	return t

func up() -> bool: return body != null
func ready() -> bool: return body == null and gauge >= full()
func pct() -> int: return mini(100, floori(gauge / full() * 100.0 + 0.001))
func health() -> float: return hp / most()
## how much of its button's ring is lit: its gauge, or while it stands how much of its time is left
func share() -> float: return left / float(U().t) if up() else gauge / full()

# ---------------- the gauge ----------------
func _charge(pts: float) -> void:
	if body != null or game.ended: return
	var was := gauge; gauge = minf(full(), gauge + pts)
	if was < full() and gauge >= full():
		Snd.play("rm_ult_ready"); game.say_feed("거대 룬 포탑 준비 완료 · " + how().trim_suffix("으로").trim_suffix("로"))
## what your own shot (or your blade, your blast) did to one of them (Enemies.damage): no more than he had left
func dealt(dmg: float) -> void: _charge(dmg / K * float(Races.GAUGE.dmg))
## one of them fell (Game.on_kill)
func felled() -> void: _charge(float(Races.GAUGE.kill))
## how to set it up, for the lines that say so: Main's (the key, the pad's or the touch screen's button)
func how() -> String: return str(game.turret_how.call()) if game.turret_how.is_valid() else "X 키로"

# ---------------- setting it up ----------------
## asked for: set up where you look, if it may be now
func press() -> bool:
	if game.ended or you.hp <= 0.0 or you.out or you.held or you.chute or you.stun_t > 0.0 or you.toss_on or en.animals.m != null: return false
	if game.guns.post != null: game.say_hint("기관총을 놓고 세우세요", 1.2); return false   # (2-N, at one of its guns)
	if body != null: game.say_hint("거대 룬 포탑 · %d초 남음" % ceili(left), 1.0); return false
	if gauge < full(): game.say_hint("거대 룬 포탑 · 게이지 %d%%" % pct(), 1.0); Snd.play("empty", 0.5); return false
	_build(); return true

## the vacuum's round, the train's track: nothing is built on those
func _bad(p: Vector3) -> bool:
	var t = game.world.toy
	return t != null and p.y < 1.0 and float(t.track_d(p.x, p.z)) < 2.4

func _build() -> void:
	gauge = 0.0; built += 1; hp = most(); left = float(U().t); _bolt_t = float(U().every); _steam_t = 0.5; eye = RuneTower.Eye.new()
	var P := you.pos; var from := Vector3(P.x, Phys.ground_at(P.x, P.y + 0.05, P.z, Player.R), P.z)   # (in the air: on the ground under you)
	var sp := RuneTower.spot(from, Player.R, Vector3(-sin(you.yaw), 0, -cos(you.yaw)), _bad)
	_raise(sp.at, float(sp.k), float(sp.yaw), bool(sp.solid)); en.tower = body; _told = 1.0
	you.shake = maxf(you.shake, 0.2); en.noise(body.pos, 25.0)
	game.say_feed("거대 룬 포탑을 세웠습니다 · %d초" % roundi(left))
	if en.crew != null and en.crew.live: en.crew.post([Crew.TOWER, "up", body.pos, body.k, float(sp.yaw), bool(sp.solid)])
func _raise(at: Vector3, k: float, yaw: float, solid: bool) -> void:
	body = RuneTower.Body.new(); body.pos = at; body.k = k; body.strike = hurt
	if solid:   # (whoever stands there is moved out to its side: nobody walks through it)
		body.box = RuneTower.stand(body.pos, body.k, {"tower": body})
		you.pos = RuneTower.out_of(you.pos, Player.R, Player.HEIGHT, body.box)
		for e in en.list:
			if e.alive and not e.fly and not e.ridden and not e.giant: e.pos = RuneTower.out_of(e.pos, e.R, e.H, body.box)
	if is_instance_valid(rig_root()): _retire(true)
	rig = TurretArt.make("us", body.k, fx); add_child(rig.root); rig.place(body.pos, yaw)
	bar = HpBar.new(HpBar.OURS); bar.base = 1.7; bar.top_level = true; add_child(bar); bar.global_position = body.pos + Vector3(0, body.top() + 0.4, 0)
	UltArt.plain = en.gfx <= 0; dome = UltArt.Area.new("dome", false, float(U().r), HIGH, UltArt.flat(float(U().reach), TurretArt.EYE * body.k - 1.0)); add_child(dome); dome.step(body.pos, 1.0, left, 0.0)
	Snd.play("rm_ult_dwarf", 1.0, body.pos); Snd.play("tw_build", 0.9, body.pos)

## a friend's, as his copy tells it: set up, so much of its health left, over with
func told(l: Array) -> void:
	match str(l[0]):
		"up":
			if body != null: _end(false)
			hp = most(); left = float(U().t); _bolt_t = float(U().every); _steam_t = 0.5; eye = RuneTower.Eye.new()
			_raise(l[1], clampf(float(l[2]), 0.2, 1.5), float(l[3]), bool(l[4])); game.say_feed("%s 거대 룬 포탑을 세웠습니다" % Races.josa(en.crew.name_of(of), "이가"))
		"hp":
			if body != null: hp = most() * clampf(float(l[1]), 0.001, 1.0)
		"end":
			if body != null: _end(bool(l[1]))

func rig_root() -> Node3D: return rig.root if rig != null else null

## its time is up, or they broke it
func _end(broken: bool) -> void:
	body.up = false; RuneTower.gone(body.box); body.box = null
	if of < 0:
		en.tower = null
		for e in en.list: e.at_tower = false; e.tower_t = 0.0
		if en.crew != null and en.crew.live: en.crew.post([Crew.TOWER, "end", broken])
	Snd.play("tw_fall" if broken else "tw_fold", 0.8, body.pos)
	if broken:
		if you.pos.distance_to(body.pos) < 16.0: you.shake = maxf(you.shake, 0.4)
		game.say_feed(("" if of < 0 else en.crew.name_of(of) + "의 ") + "거대 룬 포탑이 부서졌습니다")
	body = null; eye.lose()
	_retire(not broken)
func _retire(folds: bool) -> void:
	if folds: rig.fold()
	else: rig.ruin()
	_old.push_back(rig); rig = null
	if bar != null: bar.queue_free(); bar = null
	if dome != null: dome.close(); _thin.push_back(dome); dome = null

## the fight is over with, or another begins: all of it out of the world (Enemies.clear)
func leave() -> void:
	if body != null: body.up = false; RuneTower.gone(body.box); body = null
	shots.clear(); eye.lose()
	if of >= 0: return
	en.tower = null; you.cover = Callable()
	back()

# ---------------- each frame ----------------
func update(dt: float) -> void:
	_fly(dt)
	for i in range(_old.size() - 1, -1, -1):
		var r: TurretArt.Rig = _old[i]
		if not is_instance_valid(r.root): _old.remove_at(i); continue
		r.update(dt)
		if r.done: _old.remove_at(i)
	for i in range(_thin.size() - 1, -1, -1):
		var a: UltArt.Area = _thin[i]
		a.step(a.position, 1.0, 0.0, dt)
		if a.done: a.queue_free(); _thin.remove_at(i)
	if body == null and of < 0: _charge(float(Races.GAUGE.sec) * dt)
	if body == null: return
	left -= dt
	if hp <= 0.0 or left <= (0.0 if of < 0 else -1.0): _end(hp <= 0.0); return   # (a friend's: when his copy says so, or a second late)
	if of < 0 and en.crew != null and absf(health() - _told) > 0.004 and en.crew.beat % 30 == 0: _told = health(); en.crew.post([Crew.TOWER, "hp", _told])
	var at := body.pos + Vector3(0, TurretArt.EYE * body.k, 0)
	if inside(you.pos) and you.hp > 0.0: you.ward = minf(maxf(you.ward, you.ward_max()), you.ward + float(U().shield) * K * dt)
	_steam_t -= dt
	if _steam_t <= 0.0: _steam_t += 0.5; _scald(0.5)
	if eye.near != null and not fair(eye.near): eye.lose()
	eye.look(dt, at, body.pos.y, _those.bind(at), MitePal.aim_at)
	_bolt_t -= dt
	if _bolt_t <= 0.0:
		_bolt_t = float(U().every)
		if eye.near != null and not _hush(): _shoot(at)
	rig.state(health())
	if eye.near != null: rig.aim(eye.at(MitePal.aim_at(eye.near)))
	rig.update(dt)
	bar.visible = health() < 0.999; bar.set_frac(health())
	dome.step(body.pos, 1.0, left, dt); TurretArt.steam(fx, body.pos, float(U().r), dt)

## inside its wall of steam
func inside(p: Vector3) -> bool:
	return body != null and Vector2(p.x - body.pos.x, p.z - body.pos.z).length() <= float(U().r) and p.y > body.pos.y - 1.5 and p.y < body.pos.y + HIGH
## a blow on you: a fifth less when it comes from outside the wall while you are inside (Player.hurt)
func cover(dmg: float, from: Vector3) -> float: return dmg * float(U().cut) if hides(from) or (en.crew != null and en.crew.walled(from)) else dmg
func hides(from: Vector3) -> bool: return inside(you.pos) and not inside(from)

## whom it may shoot at and scald: one of theirs you could lock on to (alive, in sight's reach, not caged, not hidden), no
## calm beast (nor the one you ride), and in stage 5's team modes not your own side's toys
func fair(e: Enemies.Foe) -> bool:
	return en.lockable(e) and not e.sealed and not en.calm(e) and str(e.k.get("team", "them")) != "us"

## those of them within its reach, and how near each counts: whoever is inside its wall first
func _those(at: Vector3) -> Array:
	var of_: Array = []
	for e in en.list:
		if not fair(e): continue
		var d := MitePal.aim_at(e).distance_to(at); var within := inside(e.pos)
		if within or d < float(U().reach): of_.push_back([d - (100.0 if within else 0.0) + (DOWN if e.downed else 0.0), e])
	return of_

## bedtime (stage 5's team mode), while the room's owner looks in: it holds its fire, as everybody does
func _hush() -> bool: return game.tm != null and game.tm.mode is ModeFreeze and (game.tm.mode as ModeFreeze).phase == "look"

func _shoot(at: Vector3) -> void:
	var e: Enemies.Foe = eye.near; var to := MitePal.aim_at(e); var v := (eye.at(to) - at).normalized() * RuneTower.SPEED; var n := TurretArt.shell(); n.top_level = true; add_child(n); n.scale = Vector3.ONE * body.k
	var s := {"p": at, "v": v, "life": RuneTower.LIFE, "age": 0.0, "seek": e, "to": to, "off": rig.fire() - at, "k": body.k, "node": n}; s.merge(eye.leaves(at)); shots.push_back(s)
	fired += 1; Snd.play("tw_shot", 0.7, at); _show(shots[-1])

func _show(s: Dictionary) -> void:
	var n: MeshInstance3D = s.node; var v: Vector3 = s.v; var seen: Vector3 = s.p + (s.off as Vector3) * maxf(0.0, 1.0 - float(s.age) / 0.3)
	n.global_position = seen
	if absf(v.normalized().y) < 0.99: n.look_at(seen + v, Vector3.UP); n.scale = Vector3.ONE * float(s.k)
	TurretArt.trail(fx, seen, v)

func _fly(dt: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var s: Dictionary = shots[i]; var e: Enemies.Foe = s.seek; var p: Vector3 = s.p; var v: Vector3 = s.v
		s.life = float(s.life) - dt; s.age = float(s.age) + dt
		var far := INF
		if e.alive: s.to = MitePal.aim_at(e); var to: Vector3 = s.to - p; far = maxf(0.0, to.length() - minf(e.R, 1.2) * 0.7); v = to.normalized() * RuneTower.SPEED if to.length() > 0.01 else v
		if s.get("over") != null: v = RuneTower.bend(s, p, s.to, RuneTower.SPEED * dt) * RuneTower.SPEED   # (over the edge of what he stands on, to one higher up)
		s.v = v
		var d := v / RuneTower.SPEED; var l := RuneTower.SPEED * dt; var hit := far <= l
		if hit: l = far
		var wall := l > 0.001 and Phys.raycast_static(p, d, l)
		if wall: l = Phys.rh_t
		s.p = p + d * l
		if not wall and not hit and float(s.life) > 0.0: _show(s); continue
		shots.remove_at(i); (s.node as Node).queue_free()
		if wall or hit: TurretArt.burst(fx, s.p, float(s.k))
		if hit and not wall and fair(e): struck_n += 1; _wound(e, float(U().bolt), s.p, d, false, "turret")

func _wound(e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, quiet: bool, why: String) -> void:
	if of >= 0: return
	var was := en.cause; var y := en.yours; en.cause = why; en.yours = false
	en.damage(e, dmg, at, dir, false, quiet); en.cause = was; en.yours = y

## the steam on whoever of theirs is inside: `secs` of it (never on one lying down, whom one more hit would finish, nor on
## one that nothing but its weak spot hurts)
func _scald(secs: float) -> void:
	for e: Enemies.Foe in en.list.duplicate():
		if not fair(e) or e.downed or e.boss_guard or not inside(e.pos): continue
		var c := e.pos + Vector3(0, 0.0 if e.fly else e.H * 0.5, 0); var d := Vector3(e.pos.x - body.pos.x, 0, e.pos.z - body.pos.z)
		if fx != null: fx.glow(c, Vector3(0, 0.9, 0), 0.6, 0.4, 0.8, Color(0.9, 0.97, 1.0, 0.35))
		_wound(e, float(U().burn) * secs, c, d.normalized() if d.length() > 0.01 else Vector3.FORWARD, true, "steam")

# ---------------- what they do to it ----------------
func hurt(dmg: float, at: Vector3, _from: Vector3) -> void:
	if body == null or hp <= 0.0 or dmg <= 0.0 or of >= 0: return
	lost += minf(dmg, hp); hp = maxf(0.0, hp - dmg); rig.struck(at)
	if randf() < 0.35: Snd.play("metal", 0.5, at)
## where on its pillar someone strikes it from there
func side(from: Vector3) -> Vector3:
	var b := body if body != null else en.tower
	if b == null: return from
	var d := Vector2(from.x - b.pos.x, from.z - b.pos.z).normalized() * TurretArt.R * b.k
	return b.pos + Vector3(d.x, clampf(from.y - b.pos.y + 1.1, 0.4, b.top() * 0.7), d.y)

## a bite, a horn, a charge that lands on you by the game's own rules (Game.bitten, poison, stun, slam; Animals.toss): on the
## turret instead, when it is the turret he goes for. True: nothing of it is for you
func took(e: Enemies.Foe, dmg: float) -> bool:
	if e == null or not e.at_tower or body == null: return false
	hurt(dmg, side(e.pos), e.pos); return true

# ---------------- who goes for it ----------------
## whether e goes for it now rather than for you (thought over every two or three seconds, never in the middle of an attack;
## now and then while he sees you, always while the turret is all he sees). True: his turn is played with Stand in your
## place, till back()
func lure(e: Enemies.Foe, eye: Vector3, your_eye: Vector3, dt: float) -> bool:
	e.tower_t -= dt
	if e.tower_t <= 0.0 and not busy(e):
		e.tower_t = randf_range(AGAIN.x, AGAIN.y); var was := e.at_tower
		var gone := en.unseen()   # (바람걸음: the turret is all he can see, WindWalk)
		e.at_tower = _tempts(e) and body.lures(eye, 99.0 if gone else Vector2(you.pos.x - e.pos.x, you.pos.z - e.pos.z).length(), -1.0 if not gone and Phys.line_of_sight(eye, your_eye) else 0.0)
		if e.at_tower != was: e.los_t = 0.0; e.no_los = 0.0   # (he looks at once at what he now goes for)
	if not e.at_tower: return false
	# at its side on his way to its middle: whoever walks there stops before it, whoever shoots there meets its pillar
	# (a toy's leap comes down where you are: beside it, not in it)
	var c := body.pos; var d := Vector2(e.pos.x - c.x, e.pos.z - c.z); var h := TurretArt.HALF * body.k + (e.R + 0.05 if e.toy else 0.0); var m := maxf(absf(d.x), absf(d.y))
	if m > h: d *= h / m
	stand.pos = Vector3(c.x + d.x, c.y, c.z + d.y); stand.vel = Vector3.ZERO; stand.hp = Player.MAX_HP; stand.invuln = 0.0; stand.toss_on = false; stand.held = false; stand.grounded = true; stand.out = false; stand.shake = 0.0; stand.fear_t = 0.0; stand.stun_t = 0.0; stand.yaw = 0.0
	en.player = stand; en.animals.player = stand; en.robots.player = stand; en.toys.player = stand; Phys.flow_off = true
	return true
func back() -> void:
	en.player = you; en.animals.player = you; en.robots.player = you; en.toys.player = you; Phys.flow_off = false

## who never goes for it: the great ones (응애's machines, the giant gorilla, the 4-2 queen and her escort, 5-1's cooker, 5-3's matryoshka), beasts with
## something else to do (tamed, peaceful, at the watchtower, after the one you ride), whoever a team mode moves, and the frog
## whose bubble carries off whom it catches
func _tempts(e: Enemies.Foe) -> bool:
	if e.boss_guard or e.giant or e.kong or e.sealed or e.caged or e.tamed or e.hold_t > 0.0 or e.k.has("team") or e.k.has("swarm"): return false
	if e.animal and (en.animals.m != null or (game.world.safari != null and game.world.safari.on)): return false
	return not (e.type in ["zebra", "gdrone", "babymite", "bubblefrog", "cooker", "matryoshka"])
## in the middle of an attack: it ends as it began, on whom it was for
const AT_EASE := ["", "seek", "stalk", "chase", "wander", "graze"]
func busy(e: Enemies.Foe) -> bool:
	if e.swing_t > 0.0 or e.fuse > 0.0 or e.aim_t > 0.0 or e.burst > 0 or e.flame_on > 0.0 or e.airborne or e.windup > 0.0: return true
	if e.animal: return not (e.bs in AT_EASE) or e.state == "charge"
	if e.toy: return str(e.k.get("verb", "")) != "" or bool(e.k.get("air", false)) or float(e.k.get("throw_t", -1.0)) >= 0.0
	return e.state in ["lunge", "windup", "dash", "charge"]

## how one of them walks while it stands (Enemies._ground_move): slower inside the steam, and round its foot when it is in his
## way (not one who goes for it, nor one in the middle of a charge: that ends against it)
func way(e: Enemies.Foe, vx: float, vz: float) -> Vector2:
	var v := Vector2(vx, vz); var sp := v.length()
	if sp < 0.05 or body == null: return v
	if not e.boss_guard and inside(e.pos): v *= float(U().slow)
	if body.box != null and not e.fly and not e.giant: e.pos = RuneTower.out_of(e.pos, e.R, e.H, body.box)   # (one who came down in it: out to its side)
	if body.box == null or e.at_tower or e.hold_t > 0.0 or busy(e): return v
	return RuneTower.about(e.pos, v / v.length(), body.box, e.R + 0.08) * v.length()

## a flier's step in the steam (from: where it was): as much shorter as a walker's is slower
func drag(e: Enemies.Foe, from: Vector3) -> void:
	if e.boss_guard or not inside(e.pos): return
	e.pos.x = lerpf(from.x, e.pos.x, float(U().slow)); e.pos.z = lerpf(from.z, e.pos.z, float(U().slow))

# ---------------- the hammer ----------------
## whether your hammer would strike it from where you stand and look (RealmKit.mendable's rule: its nearest side within the
## hammer's reach, before you)
func within() -> bool:
	if body == null or hp <= 0.0 or you.hp <= 0.0 or you.out: return false
	var fw := Vector2(-sin(you.yaw), -cos(you.yaw)); var p := Vector2(you.pos.x, you.pos.z); var c := body.pos; var h := TurretArt.HALF * body.k
	var side_ := Vector2(clampf(p.x, c.x - h, c.x + h), clampf(p.y, c.z - h, c.z + h)); var mid := Vector2(c.x, c.z)
	if p.distance_to(side_) > float(Races.DAGGER.reach) or you.pos.y > c.y + body.top() or you.pos.y + Player.HEIGHT < c.y - 0.6: return false
	return fw.dot((mid - p).normalized()) >= 0.45 or (side_.distance_to(p) >= 0.05 and fw.dot((side_ - p).normalized()) >= 0.45)
## a stroke of it: a part of its whole health back. How much
func mend() -> float:
	if not within(): return 0.0
	var c := body.pos; var d := Vector2(you.pos.x - c.x, you.pos.z - c.z).normalized() * TurretArt.R * body.k; var at := Vector3(c.x + d.x, you.pos.y + Player.HEIGHT * 0.62, c.z + d.y)
	var got := minf(most() * float(Races.HAMMER.mend), most() - hp); hp += got; mended += got
	if got > 0.0: rig.mended()
	TurretArt.mend(fx, c, body.k, at, got); Snd.play("tw_mend", 0.95 if got > 0.0 else 0.6, at); you.shake = maxf(you.shake, 0.08)
	return got
