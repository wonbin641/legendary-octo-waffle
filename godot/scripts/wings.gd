class_name Wings
extends Node3D
## 악마의 날개, the passive that stage 6 finished as the demon leaves the 주인공 ((다음 버전), the owner's, C-ㄷ-8: "악마는 패시브 스킬은 상시
## 날아다니는거야. 끌 수도 있고"; Law.REWARD.demon; the name is ours). In stages 1 to 5 you fly, all the time: how is Player's (wings,
## _wing_want; without gravity _float); here is when. They are out from the stage's first moment, till you switch them off and
## from when you switch them on again (press); how you left the switch it stays, for the stages after too (Store.settings.wings).
## Folded meanwhile, by themselves: up on a beast, in the big hand or a giant bubble, thrown straight up by a horn, fallen.
## Into stage 5's rooms you come gliding down on them where a parachute would let the others down (drop), as slowly; a press of
## jump or 내려가기, or the floor near, and you fly.
## Beating (beat) they are heard softly, once a beat, move the picture by a hair (Player.sway) and are seen on the hero's back
## (Hero.wear_wings, WingArt).
## Held by Enemies (wings): made by Game.begin, gone with the fight.

const FLOOR := 2.4        # the glide down ends this far over what is under you (m)
const GRAV := 20.0        # fallen, you drop (m/s2)
const BEAT := {"still": 1.15, "rise": 2.1, "glide": 0.85, "sink": 0.6}   # beats a second
const HEARD := {"still": 0.2, "rise": 0.42}   # how loud one is

var game: Game; var en: Enemies; var you: Player; var fx: Fx
var on := true            # switched on
var left := 0.0           # (a skill with no time to run out: Hud)
var drop := false         # coming down into stage 5's room on them
var beat := 0.0           # how many beats so far (its part: where in one)
var open := 0.0           # how far they are spread, 0 folded .. 1
var used := 0             # (for the checks: how often the switch was pressed)
var _told := false        # how to fly was said, as the stage began

static func K() -> Dictionary: return Law.REWARD.demon.passive
## whether you have them in this stage: yours, and not in stage 6, where you are one of the peoples yourself
static func joins(g: Game) -> bool: return g.rm == null and Law.has_passive("wings")
static func make(g: Game) -> Wings:
	var w := Wings.new(); w.name = "Wings"; w.game = g; w.en = g.enemies; w.you = g.player; w.fx = g.fx
	w.on = bool(Store.settings.get("wings", true)); w.drop = w.on and g.world.toy != null and g.player.chute
	g.enemies.add_child(w); return w

func ready() -> bool: return true
func says() -> String: return "켜짐" if on else "꺼짐"
func share() -> float: return 1.0 if on else 0.0
## how to switch them, for the lines that say so: Main's (the key, the pad's or the touch screen's button)
func how() -> String: return str(game.skill_how.call("wings")) if game.skill_how.is_valid() else "B 키로"
## how you fly, in words
func keys() -> String:
	if Snd.touch: return "점프 위로 · 내려가기 아래로"
	return "%s 위로 · %s 누르고 있기 아래로" % (["×", "○"] if Pad.is_ps(Snd.pad) else ["A", "B"]) if Snd.pad >= 0 else "Space 위로 · C 아래로"

func press() -> bool:
	if game.ended or you.hp <= 0.0 or you.out: return false
	on = not on; used += 1; Store.settings.wings = on; Store.persist_settings()
	if on:
		if you.jet_on: you.jet_end()
		you.chute = false; drop = false; Snd.play("dw_open", 0.8); game.say_feed("악마의 날개 켜짐 · " + keys())
	else: drop = false; Snd.play("dw_fold", 0.8); game.say_feed("악마의 날개 꺼짐 · %s 다시 켜기" % how())
	_out(); return true

## whether nothing keeps them folded now
func can() -> bool: return you.hp > 0.0 and not you.out and not you.held and not you.toss_on and not you.chute and en.animals.m == null
func _out() -> void: you.wings = on and can()

## the fight is over with, or another begins (Enemies.clear)
func leave() -> void: you.wings = false; you.perch = false; you.sway = 0.0

## fallen in the air, or on the way up (Main._fallen_step: the fight holds still, this does not): down you go, as anything does
func falls(dt: float) -> void:
	you.wings = false; you.perch = false; you.sway = 0.0; open = move_toward(open, 0.0, dt / 0.6)
	if you.zero_g or you.held or you.chute and game.world.toy == null: return
	var g := Phys.ground_at(you.pos.x, you.pos.y, you.pos.z, Player.R)
	if you.pos.y <= g + 0.001: return
	you.vel.y = maxf(minf(you.vel.y, 0.0) - GRAV * dt, -30.0); you.pos.y = maxf(g, you.pos.y + you.vel.y * dt)
	if you.pos.y <= g: you.vel.y = 0.0; Snd.play("land", 0.7)

func update(dt: float) -> void:
	if not _told: _told = true; game.say_feed("악마의 날개 켜짐 · " + keys() if on else "악마의 날개 꺼짐 · %s 다시 켜기" % how())
	if you.chute and on:
		var h := you.pos.y - Phys.ground_at(you.pos.x, you.pos.y, you.pos.z, Player.R)
		if not drop or h < FLOOR or you.in_up or you.in_down: you.chute = false; drop = false   # (without gravity's hall letting you down again, 4-3: no need of that on wings)
	_out()
	if game.ended and game.result == "clear" and you.wings: you.home = true   # (won: down to the ground, where the way out finds you)
	var flies := you.wings and (you.zero_g or not you.grounded)
	open = move_toward(open, 1.0 if flies or drop else 0.0, dt / 0.35)
	if not flies: you.sway = lerpf(you.sway, 0.0, 1.0 - exp(-dt * 8.0)); return
	var go := Vector2(you.vel.x, you.vel.z).length(); var up := clampf(you.vel.y / 5.0, -1.0, 1.0); var was := beat
	var rate := lerpf(float(BEAT.still), float(BEAT.glide), clampf(go / 8.0, 0.0, 1.0)); rate = lerpf(rate, float(BEAT.rise), up) if up > 0.0 else lerpf(rate, float(BEAT.sink), -up)
	beat += dt * rate; you.sway = sin(beat * TAU) * 0.02 * you.calm_k * (1.0 - 0.5 * clampf(go / 8.0, 0.0, 1.0))
	if floorf(beat) > floorf(was): Snd.toy("dw_flap", lerpf(float(HEARD.still), float(HEARD.rise), maxf(0.0, up)), null, 1.0 + 0.05 * sin(floorf(beat) * 2.4))
