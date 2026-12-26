class_name Potion
extends Node3D
## 작아지는 약 and 돌아오는 약 ((다음 버전), the owner's, C-ㄹ-11): what the 주인공 brings out of the giant's medicine store, which
## opens in the bathroom's wall once 5-2 is cleared (GiantSecret shows it). Yours from then on, as many as you like, wherever
## the 주인공 fights: stages 1 to 5, stage 5's team modes too; not in stage 6, where you are one of the peoples yourself. Nothing
## of it is written into the save: having cleared 5-2 is having it (in each of the three modes on its own, as Law's rewards).
## - Y (a pad's D-pad, a button on a touch screen: Main.press_by, potion_pad): at your full size the blue flask, which makes you a tenth of your height;
##   small, the gold bottle, which brings you back.
## - a change takes T seconds from the bottle in your hand to your gun back up; your body changes in GROW of them, as many
##   times smaller in each moment as in the one before it. Until it is over you can walk and jump, not run, shoot, load, change
##   guns, jab, throw or take an antidote. Being hit does not stop it.
## - what changes is the body that is hit, and nothing else (Player.size: how high and how wide it is, where its eyes are): your
##   health stays the number it was, and so do your speed, your jump, what you get onto (Player._walk), what your guns do and how
##   far. The enemies see and aim at what is there of you.
## - growing needs room (Player.room). Where there is none it is refused, and grown into a ceiling it waits for you to come out
##   from under it: SHUT seconds, then it lets you be small again.
## Fallen in the middle of it, it is done if it was DONE seconds along, else as if it had never been drunk (settle).

const TINY := 0.1                  # how big the blue one leaves you
const T := 5.0                     # a change, all of it
const GROW := Vector2(2.4, 4.6)    # ...the body's part of it, from and to
const DONE := 3.5
const SHUT := 1.5
const LAG := 0.45                  # how far the camera behind you is after your shrinking, or ahead of your growing (s): you are seen to change (View3)
const WAIT := 0.5                  # asked for in the middle of a jab or a throw: as soon as the hand is free, for so long
## what is heard, and when (tools/make_potion_sounds.py): the cork, three mouthfuls, the empty bottle put down, the change itself
const HEARD := [[0.36, "pot_pop", 0.55], [0.94, "pot_gulp", 0.6], [1.24, "pot_gulp", 0.55], [1.54, "pot_gulp", 0.5], [2.12, "pot_set", 0.55], [2.4, "", 0.8]]

var game: Game; var you: Player; var guns: Guns
var on := false                    # drinking, or changing
var t := 0.0                       # ...how far through it
var to_small := true               # the blue one or the gold one
var back := false                  # no room: going back to small
var stuck := 0.0                   # how long there has been no room
var drunk := 0; var turned := 0    # (for the checks: bottles begun, changes gone through)
var _want := 0.0; var _beat := 0

## the store found (in this mode)
static func has() -> bool: return Store.save.has("cleared") and (Store.save.cleared as Array).has(Store.ST_TOY_BATH)
## ...and you the 주인공 in this stage
static func joins(g: Game) -> bool: return g.rm == null and g.stage != Store.ST_DUEL and has()   # (nor in 1-3's duel: nothing but the light-saber there)
static func make(g: Game) -> Potion:
	var p := Potion.new(); p.name = "Potion"; p.game = g; p.you = g.player; p.guns = g.guns
	g.enemies.add_child(p); return p

func small() -> bool: return you.size < 1.0
## what is going on, for the screen's status line
func said() -> String:
	if back: return "다시 작아지는 중"
	if t < GROW.x: return "작아지는 약을 마시는 중" if to_small else "돌아오는 약을 마시는 중"
	return ("몸이 작아지는 중" if t < GROW.y else "키가 10분의 1이 되었습니다") if to_small else ("몸이 돌아오는 중" if t < GROW.y else "원래 키로 돌아왔습니다")

# ---------------- asked for ----------------
## why not now: a line for the screen, "-" without a word, "" if it may be
func why() -> String:
	if on or game.ended or you.hp <= 0.0 or you.out or you.held or you.toss_on or you.stun_t > 0.0 or game.inject_on: return "-"
	if you.chute: return "땅에 내려선 뒤에 마실 수 있습니다"
	if you.rider != null and you.rider.m != null: return "동물을 타고서는 마실 수 없습니다 · 내려서 마시세요"
	if game.world.toy != null and game.world.toy.riding != null: return "줄을 타는 중에는 마실 수 없습니다"
	if you.post != null: return "총을 놓은 뒤에 마실 수 있습니다"   # (2-N's guns, which stay where they are)
	if you.carry_mul < 1.0: return "배터리를 들고서는 마실 수 없습니다"
	if small() and you.room(1.0) == Vector3.INF: return "여기는 좁아서 커질 수 없습니다 · 넓은 곳으로 나가세요"
	return ""
## the hand in the middle of something short
func _full() -> bool: return guns.melee_on or guns.throws.busy() or guns.fuse_t > 0.0 or guns.switch_t > 0.0 or guns.busy > 0.0

func press() -> bool:
	_want = 0.0; var w := why()
	if w != "":
		if w != "-": game.say_hint(w, 1.6); Snd.play("empty", 0.5)
		return false
	if _full(): _want = WAIT; return false
	on = true; t = 0.0; back = false; stuck = 0.0; _beat = 0; to_small = not small(); drunk += 1
	guns.trigger = false; guns.ads_held = false; guns.reload_t = 0.0; _hold()
	return true

# ---------------- the change ----------------
## how big it has made you t seconds along
func size_at(at: float) -> float:
	var u := clampf((at - GROW.x) / (GROW.y - GROW.x), 0.0, 1.0); u = u * u * (3.0 - 2.0 * u)
	if u <= 0.0 or u >= 1.0: return TINY if (u >= 1.0) == to_small else 1.0
	return pow(TINY, u if to_small else 1.0 - u)
## how big the camera behind you takes you for
func seen() -> float: return you.size if not on else size_at(t - LAG if to_small else t + LAG)
## how far along the body's change is (0..1)
func way() -> float: return clampf((t - GROW.x) / (GROW.y - GROW.x), 0.0, 1.0)

## your hands are taken for as long as it lasts, and nobody runs drinking
func _hold() -> void:
	guns.busy = maxf(0.05, T - t); you.sprint_lock = maxf(you.sprint_lock, 0.05)

func update(dt: float) -> void:
	if _want > 0.0:
		_want -= dt
		if not _full(): press()
	if not on: return
	if you.out or you.held or you.hp <= 0.0: settle(); return
	if back:   # (no room up there: small again, twice as fast)
		t = maxf(GROW.x, t - dt * 2.0); you.set_size(size_at(t)); _hold()
		if t <= GROW.x: _over()
		return
	var to := t + dt; var k := size_at(to)
	if k > you.size:
		var at := you.room(k)
		if at == Vector3.INF:
			stuck += dt; _hold()
			if stuck > SHUT: back = true; Snd.hush("pot_grow"); game.say_hint("공간이 좁아 다시 작아집니다 · 넓은 곳에서 마시세요", 2.4); Snd.play("empty", 0.6)
			elif int(stuck * 2.0) != int((stuck - dt) * 2.0) or stuck <= dt: game.say_hint("공간이 좁아 커지지 못하고 있습니다 · 넓은 곳으로 나가세요", 0.8)
			return
		you.pos = at; stuck = maxf(0.0, stuck - dt)
	t = to; you.set_size(k); _hold()
	while _beat < HEARD.size() and t >= float(HEARD[_beat][0]):
		var h: Array = HEARD[_beat]; _beat += 1; var p := {"pot_pop": 1.0, "pot_gulp": 1.0 - 0.05 * _beat, "pot_set": 1.0}.get(h[1], 1.0) as float
		if h[1] == "": Snd.toy("pot_shrink" if to_small else "pot_grow", h[2])
		else: Snd.toy(h[1], h[2], null, p * (1.0 if to_small else 1.32))   # (the gold bottle: a small one)
	if t >= T: turned += 1; _over()

func _over() -> void: on = false; back = false; t = 0.0; guns.busy = 0.0

## fallen (or taken by the big hand) in the middle of it: one size or the other, at once
func settle() -> void:
	_want = 0.0
	if not on: return
	var k := TINY if (to_small == (t >= DONE)) or back else 1.0
	if k > you.size:
		var at := you.room(k)
		if at == Vector3.INF: k = TINY
		else: you.pos = at
	you.set_size(k); _over()

## the fight is over with, or another begins
func leave() -> void:
	if on: _over()
	_want = 0.0; you.set_size(1.0)
