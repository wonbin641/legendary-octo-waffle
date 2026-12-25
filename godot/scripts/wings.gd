class_name Wings
extends Node3D
## 악마의 날개, the passive that stage 6 finished as the demon leaves the 주인공 (1.107.0, the owner's; Law.REWARD.demon; the name is
## ours). In stages 1 to 5 a jump goes five metres up and one more in the air to ten, and a fall from high is let down slowly by itself
## (C-ㄷ-10; before that, C-ㄷ-8, you flew all the time). How is Player's (wings, _leap, _spreads; without gravity _float); here is when, and
## how they are heard and seen. They are yours from the stage's first moment, till you switch them off and from when you switch them on again
## (press; "끌 수도 있고"); how you left the switch it stays, for the stages after too (Store.settings.wings).
## They do nothing meanwhile: up on a beast, in the big hand or a giant bubble, thrown straight up by a horn, fallen.
## Into stage 5's rooms you come down on them where a parachute would let the others down (drop), as fast; a press of jump or 내려가기, or
## the floor near, ends that.
## On your feet they are folded on the back; a leap throws them open and down in one great beat, with a ring of dust off the ground; a
## fall they hold fills them with a clap, and there they are held still, but for a soft beat now and then. The hero wears them
## (Hero.wear_wings, WingArt).
## Held by Enemies (wings): made by Game.begin, gone with the fight.

const FLOOR := 2.4        # the way down into stage 5's room ends this far over what is under you (m)
const GRAV := 20.0        # fallen, you drop (m/s2)
const BEAT := {"down": 2.7, "up": 1.25, "glide": 0.55, "float": 0.9}   # beats a second: the leap's own stroke, its way back up, held spread, without gravity
const SHUT := 0.34        # how far they stay open as you drop through the air with them shut

var game: Game; var en: Enemies; var you: Player; var fx: Fx
var on := true            # switched on
var left := 0.0           # (a skill with no time to run out: Hud)
var drop := false         # coming down into stage 5's room on them
var beat := 0.0           # how many beats so far (its part: where in one)
var open := 0.0           # how far they are spread, 0 folded .. 1
var calm := 0.0           # how still they are held, 0 beating .. 1 spread and still
var near := 0.0           # how far their ends come round into your own eyes' view (View3.ends): as they throw you up, and while they hold a fall
var used := 0             # (for the checks: how often the switch was pressed)
var _told := false        # what they do was said, as the stage began
var _leapt := 0; var _stroke := false; var _held := false; var _on_foot := true   # (the leap last seen to; its stroke is under way; they hold a fall; you stood, a moment ago)

static func K() -> Dictionary: return Law.REWARD.demon.passive
## whether you have them in this stage: yours, and not in stage 6, where you are one of the peoples yourself
static func joins(g: Game) -> bool: return g.rm == null and g.stage != Store.ST_DUEL and Law.has_passive("wings")   # (nor in 1-3's duel: jump is a quick step aside there)
static func make(g: Game) -> Wings:
	var w := Wings.new(); w.name = "Wings"; w.game = g; w.en = g.enemies; w.you = g.player; w.fx = g.fx
	w.on = bool(Store.settings.get("wings", true)); w.drop = w.on and g.world.toy != null and g.player.chute; w._leapt = g.player.leaps
	if g.fx != null: g.fx.dust_ready()
	g.enemies.add_child(w); w._out(); return w   # (from the first step on: a jump pressed in it is theirs)

func ready() -> bool: return true
func says() -> String: return "켜짐" if on else "꺼짐"
func share() -> float: return 1.0 if on else 0.0
## how to switch them, for the lines that say so: Main's (the key, the pad's or the touch screen's button)
func how() -> String: return str(game.skill_how.call("wings")) if game.skill_how.is_valid() else "B 키로"
## what they do for you, in words
static func high() -> String: return "점프 %d m · 공중에서 한 번 더 %d m" % [roundi(float(Player.WING.leap)), floori(float(Player.WING.leap) + float(Player.WING.again))]
func keys() -> String: return high() + " · %s 빨리 내려가기" % ("내려가기" if Snd.touch else ("○" if Pad.is_ps(Snd.pad) else "B") if Snd.pad >= 0 else "C")

func press() -> bool:
	if game.ended or you.hp <= 0.0 or you.out: return false
	on = not on; used += 1; Store.settings.wings = on; Store.persist_settings(); drop = on and you.chute and game.world.toy != null
	if on: Snd.play("dw_open", 0.8); game.say_feed("악마의 날개 켜짐 · " + keys())
	else: Snd.play("dw_fold", 0.8); game.say_feed("악마의 날개 꺼짐 · %s 다시 켜기" % how())
	_out(); return true

## the beat that throws you up is under way
func beats() -> bool: return _stroke
## whether nothing keeps them folded now
func can() -> bool: return you.hp > 0.0 and not you.out and not you.held and not you.toss_on and not you.chute and en.animals.m == null
func _out() -> void:
	you.wings = on and can()
	if not you.wings: you.glide = false

## the fight is over with, or another begins (Enemies.clear)
func leave() -> void: you.wings = false; you.glide = false; you.home = false; you.sway = 0.0

## fallen in the air, or on the way up (Main._fallen_step: the fight holds still, this does not): down you go, as anything does
func falls(dt: float) -> void:
	you.wings = false; you.glide = false; you.sway = 0.0; near = 0.0; open = move_toward(open, 0.0, dt / 0.6)
	if you.zero_g or you.held or you.chute and game.world.toy == null: return
	var g := Phys.ground_at(you.pos.x, you.pos.y, you.pos.z, Player.R)
	if you.pos.y <= g + 0.001: return
	you.vel.y = maxf(minf(you.vel.y, 0.0) - GRAV * dt, -30.0); you.pos.y = maxf(g, you.pos.y + you.vel.y * dt)
	if you.pos.y <= g: you.vel.y = 0.0; Snd.play("land", 0.7)

func update(dt: float) -> void:
	if not _told:
		_told = true; game.say_feed("악마의 날개 켜짐 · " + keys() if on else "악마의 날개 꺼짐 · %s 다시 켜기" % how())
		if on and int(Store.save.items.jet) > 0: game.say_feed("제트백팩 · 이단 점프까지 쓴 뒤에 점프를 두 번 더 누르면 켜짐")
	if you.chute and on:
		var h := you.pos.y - Phys.ground_at(you.pos.x, you.pos.y, you.pos.z, Player.R)
		if not drop or h < FLOOR or you.in_up or you.in_down: you.chute = false; drop = false   # (without gravity's hall letting you down again, 4-3: they do that)
	_out()
	if game.ended and game.result == "clear" and you.wings: you.home = true   # (won: down to the ground, where the way out finds you)
	if you.leaps != _leapt: _leapt = you.leaps; _great_beat()
	if you.glide and not _held and not _stroke: Snd.toy("dw_open", 0.3, null, 1.12)
	_held = you.glide; _on_foot = you.grounded
	var air := you.wings and (you.zero_g or not you.grounded); var still := you.glide or drop; var was := beat
	var to := 1.0 if still or _stroke or (air and (you.zero_g or you.vel.y > 0.0)) else SHUT if air else 0.0
	open = move_toward(open, to, dt / (0.09 if _stroke else 0.22 if to > open else 0.35)); calm = move_toward(calm, 1.0 if still and not _stroke else 0.0, dt / 0.3)
	near = move_toward(near, 1.0 if still or _stroke or (air and not you.zero_g and you.vel.y > 0.0) else 0.0, dt / 0.16)
	if not air and not drop and not _stroke: you.sway = lerpf(you.sway, 0.0, 1.0 - exp(-dt * 8.0)); return
	beat += dt * (float(BEAT.down) if _stroke else float(BEAT.glide) if still else float(BEAT.float) if you.zero_g else float(BEAT.up))
	if _stroke and beat >= floorf(was) + 0.5: _stroke = false   # (they are down: the way back up is slower)
	you.sway = (sin(beat * TAU) * 0.014 if still or you.zero_g else 0.0) * you.calm_k
	if floorf(beat) > floorf(was) and (still or you.zero_g): Snd.toy("dw_flap", 0.16, null, 0.92 + 0.05 * sin(floorf(beat) * 2.4))

## the beat that throws you up: from the top of it down at once, the skin's clap in it; off the ground a ring of dust, in the air a breath of it
func _great_beat() -> void:
	beat = floorf(beat) + 1.0; _stroke = true; near = 1.0; var again := not _on_foot; Snd.toy("dw_leap", 0.62, null, 1.1 if again else 1.0); you.punch(0.16)
	if fx == null or you.zero_g: return
	var lab := not (game.stage in [1, 2, 3, 5, 6, 7, 8, 21, 22, 23]); var g := Phys.ground_at(you.pos.x, you.pos.y, you.pos.z, Player.R); var n := 7 if again else 12
	for i in n:
		var a := (i + 0.5 * fmod(beat, 2.0)) / n * TAU; var d := Vector3(cos(a), 0.0, sin(a)); var at := Vector3(you.pos.x, (you.pos.y - 0.2) if again else g + 0.06, you.pos.z) + d * 0.35; var k := 0.86 + 0.14 * sin(i * 2.4)
		var c := Color(0.74 * k, 0.74 * k, 0.76 * k, 0.1) if again or lab else Color(0.8 * k, 0.7 * k, 0.56 * k, 0.26)
		fx.dust(at, d * (2.2 if again else 3.4) + Vector3(0.0, -2.6 if again else 0.5, 0.0), 0.45 if again else 0.8, 0.16, 0.8 if again else 1.15, c, a * 3.0)
