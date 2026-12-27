class_name WarCry
extends Node3D
## 전쟁의 포효, the active skill that stage 6 finished as the orc leaves the 주인공 (1.107.0, the owner's, C-ㄷ-6: "액티브스킬:전쟁의 포효.
## 크게 포효하여 모든 아군들이 사기를 얻는다. 30초간 슈퍼아머(경직,밀림없음.총기 반동없음.)공격속도50%증가.초당 체력 50 회복. 스테이지당
## 한번만쓸수있음"; Law.REWARD.orc). In stages 1 to 5, once in a fight (a coin gives back the health, not the cry), for 30 s:
## - nothing staggers you, throws you or carries you off (Player.firm; Enemies.update gives you your own way back after the
##   enemies' turn), and your guns do not kick: no jump of the view, no spread that grows, no shake (Guns). What strikes you still
##   hurts. Without gravity (4-3) a shot pushes you as ever: that is how you get about there;
## - you attack half as fast again (Player.haste): your shots, your blade, what you throw; not the reload;
## - 50 health a second come back to you, up to all of yours. Not in 2 and 2-1, which have no health;
## - and so it is for whoever fights on your side (friends): 응애 (MitePal), the animal under you, the blue toys of stage 5's team
##   modes (ToyMatch), and in 협동 every one of us (1.114.0: told, and each takes it on his own copy: hear). One who has
##   fallen is not raised.
## The cry is heard: whoever of theirs is near comes for you.
## Held by Enemies (cry): made by Game.begin, gone with the fight.

const HEARD := 40.0     # how far it is heard (m: a little less than a shot)
const COL := Color(1.0, 0.52, 0.2)   # embers

var game: Game; var en: Enemies; var you: Player; var fx: Fx
var on := false
var left := 0.0         # while it is on: how long yet
var spent := false      # cried in this fight already
var used := 0; var healed := 0.0   # (for the checks and the bots: how often, how much health it gave you)
var _ember_t := 0.0

static func K() -> Dictionary: return Law.REWARD.orc.active
## whether you have it in this stage: won, and not in stage 6, where you are one of the peoples yourself
static func joins(g: Game) -> bool: return g.rm == null and g.stage != Store.ST_DUEL and Law.has_active("cry")   # (nor in 1-3's duel: nothing but the light-saber there)
static func make(g: Game) -> WarCry:
	var c := WarCry.new(); c.name = "WarCry"; c.game = g; c.en = g.enemies; c.you = g.player; c.fx = g.fx
	g.enemies.add_child(c); return c

func ready() -> bool: return not on and not spent
## what its button says of it: ready, how long it has yet, used up
func says() -> String: return "준비" if ready() else ("%d초" % ceili(left) if on else "사용함")
## how much of its button's ring is lit: all of it till it is cried, then how much of its time is left
func share() -> float: return left / float(K().t) if on else (0.0 if spent else 1.0)
## how much faster your side attacks now
func rate() -> float: return float(K().rate) if on else 1.0
## ...one of the toys of a team mode: ours only
func rate_of(u: Enemies.Foe) -> float: return rate() if str(u.k.get("team", "them")) == "us" else 1.0
## how to use it, for the lines that say so: Main's (the key, the pad's or the touch screen's button)
func how() -> String: return str(game.skill_how.call("cry")) if game.skill_how.is_valid() else "B 키"

func press() -> bool:
	if game.ended or you.hp <= 0.0 or you.out or you.held or you.chute or you.stun_t > 0.0 or you.toss_on: return false
	if on: game.say_hint("전쟁의 포효 · %d초 남음" % ceili(left), 1.0); return false
	if spent: game.say_hint("전쟁의 포효는 스테이지마다 한 번만 쓸 수 있습니다", 1.2); Snd.play("empty", 0.5); return false
	_begin(); return true

func _begin() -> void:
	on = true; spent = true; used += 1; left = float(K().t); _ember_t = 0.0; _brace()
	Snd.play("wc_roar", 1.0); Snd.buzz(260); en.noise(_me(), HEARD)
	you.shake = maxf(you.shake, 0.5); you.punch(0.45); _burst(_me(), 40, 17.0, 1.0)
	for f in friends(): _burst(f.at, 14, 5.0, 0.6)
	if en.pal != null and en.pal.up: en.pal.cheer()
	game.say_feed("전쟁의 포효 · %d초 동안 모든 아군 사기 상승" % roundi(left))
	if en.crew != null and en.crew.live: en.crew.post([Crew.CRY])

## 협동 (1.114.0): a friend's cry, over there: for you as for him, from now on; your own is not spent by it, and waits till this one is over
func hear(at: Vector3, who: String) -> void:
	on = true; left = float(K().t); _ember_t = 0.0; _brace(); Snd.play("wc_roar", 1.0, at); _burst(at, 40, 17.0, 1.0)
	if not you.out and you.hp > 0.0: _burst(_me(), 14, 5.0, 0.6)
	game.say_feed("%s의 전쟁의 포효 · %d초 동안 모든 아군 사기 상승" % [who, roundi(left)])

func _end() -> void:
	on = false; left = 0.0; _loose()
	if you.hp > 0.0 and not game.ended: Snd.play("wc_end", 0.8); game.say_feed("전쟁의 포효가 끝났습니다")

func _brace() -> void: you.firm = true; you.haste = float(K().rate)
func _loose() -> void: you.firm = false; you.haste = 1.0

## the fight is over with, or another begins (Enemies.clear)
func leave() -> void:
	on = false; _loose()

func update(dt: float) -> void:
	if not on or (game.ended and game.result != "clear"): return   # (fallen, a coin's ten seconds counting: its time waits with you)
	left -= dt
	if left <= 0.0 or game.ended: _end(); return
	_brace()   # (each turn: back at your base in a team mode, you are made afresh)
	var h := float(K().heal) * dt
	if you.hp > 0.0 and not you.no_hp and not you.out: var got := minf(h, you.max_hp - you.hp); you.hp += got; healed += got
	for f in friends(): (f.heal as Callable).call(h)
	_ember_t -= dt
	if _ember_t <= 0.0 and fx != null:
		_ember_t += 0.09
		if not you.out: _ember(_me(), 0.55)
		for f in friends():
			if randf() < 0.5 and (f.at as Vector3).distance_to(you.pos) < 40.0: _ember(f.at, float(f.r) + 0.1)

func _me() -> Vector3: return en.animals.m.pos if en.animals.m != null else you.pos

## whoever fights on your side now, you left out: [{at (its feet), r, heal (so much health back)}]
func friends() -> Array:
	var out: Array = []
	if en.pal != null and en.pal.up: out.push_back({"at": en.pal.foot, "r": 0.35, "heal": en.pal.mend})
	var m = en.animals.m
	if m != null and m.alive: out.push_back({"at": m.pos, "r": m.R, "heal": func(h: float) -> void: m.hp = minf(m.max_hp, m.hp + h)})
	if game.tm != null:
		for a: Enemies.Foe in game.tm.allies:
			if a.alive and not bool(a.k.get("gone", false)): out.push_back({"at": a.pos, "r": a.R, "heal": func(h: float) -> void: a.hp = minf(a.max_hp, a.hp + h)})
	if en.crew != null:
		for f: Friend in en.crew.pals.values():
			if f.up(): out.push_back({"at": f.pos, "r": 0.35, "heal": func(_h: float) -> void: pass})   # (협동: seen in him here; his health is his own copy's)
	return out

## the cry itself, seen: a ring of embers and dust thrown out along the ground, sparks up
func _burst(at: Vector3, n: int, v: float, k: float) -> void:
	if fx == null: return
	for i in n:
		var a := TAU * i / n; var d := Vector3(cos(a), 0.0, sin(a))
		fx.glow(at + d * 0.5 + Vector3(0.0, 0.18, 0.0), d * v + Vector3(0.0, 0.25, 0.0), 0.75, 0.42 * k, 0.1 * k, Color(COL.r, COL.g, COL.b, 0.8), 0.0, 1.7)
		if i % 4 == 0: fx.glow(at + d * 0.45, d * 0.6 + Vector3(0.0, randf_range(2.2, 3.8), 0.0), 0.8, 0.14 * k, 0.02, Color(1.0, 0.78, 0.35, 0.9), 1.5, 0.8)
	fx.puff(at + Vector3(0.0, 0.15, 0.0), roundi(8 * k), 0.45, 0.8 * k)
## ...and its fire in whoever took heart, while it lasts: an ember rising beside him
func _ember(at: Vector3, r: float) -> void:
	var a := randf() * TAU
	fx.glow(at + Vector3(cos(a) * r, randf_range(0.05, 0.9), sin(a) * r), Vector3(0.0, randf_range(0.8, 1.5), 0.0), 0.7, 0.07, 0.015, Color(COL.r, COL.g, COL.b, 0.85), 0.0, 0.4)
