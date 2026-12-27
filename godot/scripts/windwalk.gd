class_name WindWalk
extends Node3D
## 바람걸음, the active skill that stage 6 finished as the elf leaves the 주인공 (1.107.0, the owner's, C-ㄷ-6: "엘프 패시브 스킬을 액티브로
## 바꾸고 지속시간20초에 지속시간지난이후로 쿨타임 3분. 투명,이속30프로 증가,회피율 50프로,발,총기 소리0이 됨. 그렇지만 몸에 맞는 피격판정은
## 그대로임. 즉 적은 자신을 인식 못하지만 허공에 쏘다가 내가 맞을수 있음"; Law.REWARD.elf). In stages 1 to 5, for 20 s:
## - nobody of theirs makes you out. Whoever had not noticed you never does; whoever was after you shoots and strikes at where he
##   last knew of you, goes there, and tries one place after another round about (lose);
## - your body is where it is all the same: what they throw at the empty air harms you if you stand in its way (reached), and
##   their rounds, blasts, fires and traps never asked who can be seen;
## - you are 30 % faster and half of what comes at you is slipped (Player.swift, Player.dodge); your feet and your guns make no
##   sound at all (Snd.quiet), so no shot of yours is heard, but one that strikes tells them roughly where it came from (felt), and a
##   blast is heard where it goes off (heard);
## - done, it is ready again three minutes later. Its time waits while you lie fallen and a coin's ten seconds count.
## How: for his turn the enemies' code is given a Ghost in your place, which stands where he thinks you are (Enemies.update: lose,
## then back; for the minds a toy squad or a flock has in common: mask, then unmask), as it is given HeroTower.Stand for one who
## goes for the giant turret. Whatever a turn does to the ghost comes to you only if it reaches your body.
## Held by Enemies (wind): made by Game.begin, gone with the fight.

const FAR := 400.0                  # one who never knew of you: he finds you this far away
const STAY := Vector2(1.6, 3.4)     # how long he keeps at one place before he tries the next (s)
const ROUND := Vector2(2.0, 8.0)    # how far round where he last knew of you he tries (m): nearer at first, farther as time goes by
const WIDER := 0.09                 # (how much of that is added each second)
const FELT := Vector2(2.0, 4.5)     # a shot of yours that struck one of them: how far off you they take it to have come from (m)
const FELT_EVERY := 0.8             # (worked out afresh no oftener than this, s)
const FRESH := 1.6                  # how long the place where they last knew of you is worth a burst, to those who have others to fight (s)
const REACH := 1.2                  # a blow under way finds you this far before him (m, past his own size)

var game: Game; var en: Enemies; var you: Player; var fx: Fx
var on := false
var left := 0.0                     # while it is on: how long yet
var cd := 0.0                       # then: how long till it is ready again
var known := Vector3.ZERO; var since := 0.0   # where they last knew of you, and how long ago that was
var ghost := Ghost.new()
var struck := false                 # (what he threw at the ghost met you, in this turn)
var used := 0; var met := 0         # (for the checks and the bots: how often it was used, how many blows met you under it)
var _felt_t := 0.0; var _all_t := 0.0; var _all_at := Vector3.ZERO

## You as one who cannot see you takes you to stand: what reaches your body there is done to you, what does not is nothing
class Ghost:
	extends Player
	var of: WindWalk
	func slip(from: Vector3) -> bool: return of.you.slip(from) if of.reached(from) else true
	func hurt(dmg: float, from: Vector3, zone := "body", sure := false) -> void:
		if not sure and not of.reached(from): return
		of.struck = true; of.met += 1; of.you.hurt(dmg, from, zone, sure)
	func launch(v: Vector3) -> void:
		if of.struck: of.you.launch(v)
	func immune() -> bool: return of.you.immune()
	func resists(what: String) -> bool: return of.you.resists(what)

static func K() -> Dictionary: return Law.REWARD.elf.active
## whether you have it in this stage: won, and not in stage 6, where you are one of the peoples yourself
static func joins(g: Game) -> bool: return g.rm == null and g.stage != Store.ST_DUEL and Law.has_active("wind")   # (nor in 1-3's duel: "주인공은 광선검밖에 못씀", 1.107.0)
static func make(g: Game) -> WindWalk:
	var w := WindWalk.new(); w.name = "WindWalk"; w.game = g; w.en = g.enemies; w.you = g.player; w.fx = g.fx; w.ghost.of = w
	g.enemies.add_child(w); return w

func ready() -> bool: return not on and cd <= 0.0
## what its button and its chip say of it: ready, how long it has yet, how long till it is there again
func says() -> String: return "준비" if ready() else ("%d초" % ceili(left) if on else clock(cd))
## how much of its button's ring is lit: while it is on how much of its time is left, then how far it has come back
func share() -> float: return left / float(K().t) if on else 1.0 - cd / float(K().cd)
## "2:41", "38초": how long till it is ready, in words short enough for a button
static func clock(t: float) -> String: var s := ceili(t); return "%d:%02d" % [s / 60, s % 60] if s >= 60 else "%d초" % s
## how to use it, for the lines that say so: Main's (the key, the pad's or the touch screen's button)
func how() -> String: return str(game.skill_how.call("wind")) if game.skill_how.is_valid() else "Q 키"

# ---------------- using it ----------------
func press() -> bool:
	if game.ended or you.hp <= 0.0 or you.out or you.held or you.chute or you.stun_t > 0.0 or you.toss_on: return false
	if on: game.say_hint("바람걸음 · %d초 남음" % ceili(left), 1.0); return false
	if cd > 0.0: game.say_hint("바람걸음 · %s 뒤에 다시 쓸 수 있습니다" % clock(cd), 1.0); Snd.play("empty", 0.5); return false
	_begin(); return true

func _begin() -> void:
	on = true; left = float(K().t); used += 1; known = _me(); since = 0.0; _felt_t = 0.0; _all_t = 0.0
	you.swift = float(K().speed); you.dodge = float(K().dodge); Snd.quiet = true
	for e in en.list: e.gone_at = known; e.gone_t = randf_range(STAY.x, STAY.y) * 0.6; e.seen_t = 0.0; e.tower_t = minf(e.tower_t, 0.3)   # (at first they go on at where you just were)
	Snd.play("ww_on", 1.0); _gust(1.0); game.say_feed("바람걸음 · %d초 동안 적이 알아보지 못합니다" % roundi(left))

func _end() -> void:
	on = false; left = 0.0; cd = float(K().cd); you.swift = 1.0; you.dodge = 0.0; Snd.quiet = false; back()
	for e in en.list: e.los_t = 0.0; e.los = false; e.gaze = Vector3.INF   # (they look again at once)
	if you.hp > 0.0 and not game.ended: Snd.play("ww_off", 1.0); _gust(-1.0); game.say_feed("바람걸음이 끝났습니다 · 3분 뒤에 다시 쓸 수 있습니다")

## the fight is over with, or another begins (Enemies.clear)
func leave() -> void:
	if on: on = false; you.swift = 1.0; you.dodge = 0.0; Snd.quiet = false; for e in en.list: e.gaze = Vector3.INF
	back()

func update(dt: float) -> void:
	if game.ended and game.result != "clear": return   # (fallen, a coin's ten seconds counting: its time waits with you)
	since += dt; _felt_t -= dt
	if on:
		you.swift = float(K().speed); you.dodge = float(K().dodge); left -= dt   # (each turn: back at your base in a team mode, you are made afresh)
		if left <= 0.0 or game.ended: _end()
	elif cd > 0.0:
		cd = maxf(0.0, cd - dt)
		if cd <= 0.0 and not game.ended: Snd.play("ww_ready", 0.8); game.say_feed("바람걸음 준비 완료 · " + how())

## the wind that closes over you, and lets you go: pale leaves of light round and up (or out and down)
func _gust(way: float) -> void:
	if fx == null: return
	var c := _me()
	for i in 26:
		var a := TAU * i / 26.0 * 2.0; var h := i / 26.0 * Player.HEIGHT; var out := Vector3(cos(a), 0.0, sin(a)); var r := 0.55 if way > 0.0 else 0.25
		var v := Vector3(-sin(a), 0.25, cos(a)) * 3.4 - out * 0.8 if way > 0.0 else out * 2.6 + Vector3(0, -0.4, 0)
		fx.glow(c + out * r + Vector3(0, h, 0), v, 0.55, 0.16, 0.02, Color(0.45, 0.95, 0.82, 0.75), 0.0, 2.2)

# ---------------- where they think you are ----------------
## (up on a beast: where it stands, for the wind closes over it too)
func _me() -> Vector3: return en.animals.m.pos if en.animals.m != null else you.pos

## a shot of yours struck e: he and those by him have an idea where it came from, no more
func felt(e: Enemies.Foe) -> void:
	if not on: return
	if _felt_t <= 0.0:
		_felt_t = FELT_EVERY; var a := randf() * TAU; var r := randf_range(FELT.x, FELT.y)
		known = _place(_me() + Vector3(cos(a), 0.0, sin(a)) * r); since = 0.0; _all_t = 0.0
	e.gone_at = known; e.gone_t = randf_range(STAY.x, STAY.y)
## a blast at `at`: whoever hears it looks there
func heard(at: Vector3) -> void:
	if on: known = _place(at); since = 0.0; _all_t = 0.0

## a place one could stand at near p, on the same floor (or in the air, where you were: without gravity, or with the jetpack)
func _place(p: Vector3) -> Vector3:
	var h := Phys.HALF - 1.0; p.x = clampf(p.x, -h, h); p.z = clampf(p.z, -h, h)
	var y := Phys.ground_at(p.x, p.y + 0.6, p.z, Player.R)
	if not you.zero_g and p.y - y < 2.5: p.y = y
	return p
## the next place one of them tries, so long after they last knew of you there (협동: or of a friend, Crew.tries)
func _guess() -> Vector3: return guess(known, since)
func guess(at: Vector3, ago: float) -> Vector3:
	var top := lerpf(ROUND.x, ROUND.y, clampf(ago * WIDER, 0.0, 1.0))
	for i in 4:
		var a := randf() * TAU; var r := randf_range(0.0, top); var p := _place(at + Vector3(cos(a) * r, 0.0, sin(a) * r))
		if absf(p.y - at.y) < 3.0 and Phys.collide_at(p.x, p.y + 0.5, p.z, Player.R, Player.HEIGHT - 0.5) == null: return p
	return at

## whether e had known of you, and is after you
static func _after(e: Enemies.Foe) -> bool: return e.alert or e.angry or e.fury

## your body right before him (or he on it): what he is in the middle of strikes it there
func _within(e: Enemies.Foe) -> bool:
	var me := _me(); var d := Vector2(me.x - e.pos.x, me.z - e.pos.z); var l := d.length()
	var r: float = maxf(e.R, float(e.foot.z1) if not e.foot.is_empty() else 0.0) + Player.R
	if l > r + REACH or me.y > e.pos.y + e.H + 0.4 or me.y + Player.HEIGHT < e.pos.y - 0.6: return false
	return l < r + 0.15 or (d.x * sin(e.yaw) + d.y * cos(e.yaw)) / l >= 0.6
## in the middle of a blow or a charge: it carries on as it began, whoever stands in its way
static func _blow(e: Enemies.Foe) -> bool:
	if e.swing_t > 0.0 or e.airborne: return true
	if e.kong: return str(e.k.get("mode", "")) in ["punch", "charge"]
	if e.animal: return not (e.bs in HeroTower.AT_EASE) or e.state == "charge" or e.windup > 0.0
	if e.toy: return str(e.k.get("verb", "")) != "" or bool(e.k.get("air", false)) or (e.k.get("v") is float and absf(e.k.v) > 5.0)   # (a car at speed)
	if e.robot: return (e.type == "mine" and e.bs == "run") or str(e.k.get("mode", "")) in ["go", "dash"]
	return e.state in ["lunge", "dash", "charge"]

## his turn: he does not see you. The ghost is put where he takes you to be, and given to the enemies' code till back(). False: he
## has to do with you all the same (응애 begging before you; the beasts at the watchtower, which is what they are after)
func lose(e: Enemies.Foe, dt: float) -> bool:
	if _knows(e): return false
	if _blow(e) and _within(e): _stand(_me(), true); return true
	if not _after(e): _stand(e.pos + Vector3(0.0, 0.0, FAR), false); return true
	tries(e, dt); _stand(e.gone_at, false); return true
func _knows(e: Enemies.Foe) -> bool: return e.k.has("art3") or (e.animal and game.world.safari != null and game.world.safari.on)
## time going by for one who is after you: after a while at one place he tries the next
func tries(e: Enemies.Foe, dt: float) -> void:
	e.gone_t -= dt
	if e.gone_t <= 0.0: e.gone_t = randf_range(STAY.x, STAY.y); e.gone_at = _guess()
## where one takes you to be whose own code looks for you (Enemies.sought: 2-2's giant and the dead round him)
func sought(e: Enemies.Foe) -> Vector3: return e.gone_at if _after(e) else e.pos + Vector3(0.0, 0.0, FAR)
## where his eyes go meanwhile, and his gun (Foe.eyes): to that place, if he is after you, else straight ahead. INF: to you
func looks(e: Enemies.Foe) -> Vector3:
	if _knows(e): return Vector3.INF
	var hunts: bool = _after(e) and e.mob == null and (e.herd == null or not e.herd.wild or e.herd.st == Colossus.HUNT)   # (the horde outside 2-1's wall only wants in, and most of the dead about 2-2's giant are his)
	if hunts: return (_me() if _blow(e) and _within(e) else e.gone_at) + Vector3(0.0, Player.EYE, 0.0)
	return e.pos + Vector3(sin(e.yaw) * 20.0, 1.7, cos(e.yaw) * 20.0)

func _stand(at: Vector3, here: bool) -> void:
	var g := ghost; struck = false
	g.pos = at; g.vel = Vector3.ZERO; g.yaw = you.yaw; g.pitch = you.pitch; g.hp = you.hp; g.max_hp = you.max_hp; g.invuln = you.invuln; g.no_hp = you.no_hp; g.out = you.out
	g.held = here and you.held; g.toss_on = here and you.toss_on; g.zero_g = you.zero_g; g.grounded = you.grounded if here else true; g.shake = 0.0; g.speed_xz = 0.0; g.fear_t = 0.0; g.stun_t = 0.0
	en.as_you(g)
## ...and over: you are yourself again to the rest, with what the blow that met you did to your feet
func back() -> void:
	if en.player != ghost: return
	en.as_you(you)
	if struck:
		you.vel += ghost.vel
		if ghost.vel.y > 0.0 and not ghost.grounded: you.grounded = false
		you.shake = maxf(you.shake, ghost.shake)
	struck = false

## the minds several of them have together (a squad's, a flock's, the kitchen's letters'): the ghost for all of them, till back()
func mask(dt: float) -> void:
	if not on: return
	_all_t -= dt
	if _all_t <= 0.0: _all_t = randf_range(STAY.x, STAY.y); _all_at = _guess()
	_stand(_all_at, false)
## (...and each of them as it comes to it: one in the middle of a blow at your very body strikes that)
func turn(e: Enemies.Foe) -> void:
	if on: var hits := _blow(e) and _within(e); _stand(_me() if hits else _all_at, hits)
## just vanished, or just given away by a shot that struck: they still shoot at the place (the team modes: ToyMatch.after)
func fresh() -> bool: return since < FRESH

# ---------------- what meets your body ----------------
## whether what comes from `from` at the ghost meets you: you stand on its way (or just behind), or within the sweep of a blow
func reached(from: Vector3) -> bool:
	var me := _me(); var g := ghost.pos
	if g.distance_squared_to(me) < 0.01: return true
	var a := Vector2(g.x - from.x, g.z - from.z); var b := Vector2(me.x - from.x, me.z - from.z); var la := a.length(); var lb := b.length()
	var u := clampf(b.dot(a) / maxf(la * la, 0.01), 0.0, 1.0 + 0.6 / maxf(la, 0.6))
	if (b - a * u).length() < 0.8 and absf(me.y - lerpf(minf(from.y, g.y + 1.2), g.y, minf(u, 1.0))) < 1.7: return true
	return lb < minf(la, 4.5) + 0.5 and absf(me.y - from.y) < 2.2 and (lb < 1.0 or b.dot(a) / maxf(la * lb, 0.01) > 0.8)

## a bite, a horn, a stun that lands on you by the game's own rules (Game.bitten, poison, stun; Animals.toss, hit, strike): whether
## it goes wide, you standing elsewhere. Else it is you yourself he has to do with, for the rest of his turn
func wide(e: Enemies.Foe) -> bool:
	if not on or en.player != ghost: return false
	if not _within(e): return true
	back(); met += 1; return false
