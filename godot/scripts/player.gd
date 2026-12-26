class_name Player
extends RefCounted
## The player's body and view: ported from updatePlayer in src/08a_player.js (walking, sprinting, jumping, steps, landing).
## Riding, the jetpack, stuns and the gun's effect on speed join in later stages of the port.

var pos := Vector3(0, 0, 4)
var vel := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
const HEIGHT0 := 1.7   # a body of the full size: how high, where its eyes are, how wide (half)
const EYE0 := 1.62
const R0 := 0.36
## yours as it is now: those three times your size (작아지는 약, Potion: a tenth of them). Everything that meets your body asks these.
## size is each one's own: your giant turret's Stand keeps the full one, and is met with it (wear: HeroTower.lure)
static var HEIGHT := HEIGHT0
static var EYE := EYE0
static var R := R0
var size := 1.0
static func wear(k: float) -> void: HEIGHT = HEIGHT0 * k; EYE = EYE0 * k; R = R0 * k
func set_size(k: float) -> void: size = k; wear(k); eye = EYE
## how far under a line your feet hang as you slide down it
func hang() -> float: return 1.9 * size
var grounded := true
var speed_xz := 0.0
var sprinting := false
var sprint_blend := 0.0
var sprint_lock := 0.0
var step_phase := 0.0
var step_dist := 0.0
var recoil_pitch := 0.0
var shake := 0.0
var land_dip := 0.0
## 1.74.0 (the skill game-detail-bar, 1 and 9d): how the view answers what happens to you. shake is trauma, as before the
## biggest event's (maxf) and dying away; what it shakes is its square against SHAKE_FULL (a small knock all but nothing, a
## big one a real jolt), along smooth noise (not a new random number each frame), and about the view's own axis too (roll).
## The 화면 흔들림 setting scales it (shake_k: 0 none, 1 all). kick: a hit's push away from where it came from (the view
## rolls away from its side, dips from the front), on a spring that comes back with a small overshoot; fov_kick: the
## zoom punch of a blast near you or a great foe's fall, added to the angle of view (Guns). Both off with 움직임 줄이기
## (calm_k 0). Only the view, and never its direction: the shake and the kick move it a few centimetres and tip it about its
## own axis (roll), they never turn it, so the crosshair stays on where your shots go and where you aim (pitch, yaw) is
## never moved for you (CLAUDE.md: the skill only as far as it leaves aiming alone. Till 1.73.1 the shake turned the view a
## little at random, and the shots with it)
var shake_k := 1.0
var calm_k := 1.0
var kick := Vector3.ZERO; var kick_v := Vector3.ZERO
var fov_kick := 0.0; var fov_v := 0.0
const SHAKE_FULL := 0.3
const SHAKE_POS := Vector2(0.05, 0.05)   # the most it moves the view, at SHAKE_FULL (metres: up, aside)
const SHAKE_ROLL := 0.035   # the most it tips the view about its own axis, at SHAKE_FULL (radians)
const KICK_MAX := 0.05
const KICK_DIP := 1.2   # a blow from in front: the view dips (metres for each radian of the kick's nod)
## hit from a point: the view pushed away from it, harder the harder the blow (dmg)
func hit_kick(from: Vector3, dmg: float) -> void:
	var d := Vector3(from.x - pos.x, 0.0, from.z - pos.z)
	if d.length() < 0.05 or calm_k <= 0.0 or firm: return
	d = d.normalized(); var right := Vector3(cos(yaw), 0.0, -sin(yaw)); var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var k := clampf(0.35 + dmg / 40.0, 0.35, 1.0) * calm_k
	kick_v += Vector3(fwd.dot(d) * 0.3, 0.0, right.dot(d) * 0.8) * k
## an attack slipped (바람걸음: slip): a light lean out of its way, to one side and then to the other
var _lean_to := 1.0
func slip_lean() -> void:
	_lean_to = -_lean_to; kick_v.z += _lean_to * 0.42 * calm_k
## a zoom punch: the angle of view thrown out (k > 0, a blast) or in (k < 0, a great foe falling) and sprung back
func punch(k: float) -> void:
	fov_v += 55.0 * k * calm_k
## the view's shake, kick and punch moved on by dt: what they do to the view [moved up (m), moved aside (m), tipped about its
## own axis (radians)]: put on the picture after the step (feel_view)
func feel(dt: float, time: float, sh: float) -> Vector3:
	kick_v += (-180.0 * kick - 16.0 * kick_v) * dt; kick += kick_v * dt   # (a spring: about 0.6 of critical damping, a small overshoot)
	kick = kick.clamp(-Vector3.ONE * KICK_MAX, Vector3.ONE * KICK_MAX)
	fov_v += (-130.0 * fov_kick - 14.0 * fov_v) * dt; fov_kick = clampf(fov_kick + fov_v * dt, -6.0, 8.0)
	var v := Vector3(-absf(kick.x) * KICK_DIP + sway, 0.0, kick.z)
	var tr := clampf(sh / SHAKE_FULL, 0.0, 1.0); var a := tr * tr * shake_k
	if a <= 0.0: return v
	var n := Vector3(sin(time * 31.0) * 0.55 + sin(time * 17.3 + 1.3) * 0.45, sin(time * 27.1 + 2.1) * 0.6 + sin(time * 13.7 + 0.4) * 0.4, sin(time * 23.9 + 4.2) * 0.6 + sin(time * 11.1 + 3.3) * 0.4)
	return v + Vector3(n.x * SHAKE_POS.x, n.y * SHAKE_POS.y, n.z * SHAKE_ROLL) * a
## the picture moved and tipped as feel said, once the step is done (Main.tick): up, aside across where you look, and about
## its own axis. Only what you see: all through the step the view stays where it was put, so the step's shots, sight and
## sounds go from where they always did (a fighter's muzzle in the realms is the view's place: Realm) and the shake and the
## kick change nothing of the fight
var feel_v := Vector3.ZERO; var _feel_due := false
func feel_view(cam: Camera3D) -> void:
	if not _feel_due or cam == null: return
	_feel_due = false
	cam.position += Vector3(cos(yaw) * feel_v.y, feel_v.x, -sin(yaw) * feel_v.y) * steady * size
	if steady >= 1.0: cam.rotation.z += feel_v.z   # (not through the elf's scope: the way it looks is kept finer than a rotation read back would leave it, _turn)

## the camera turned: as its rotation, or, through the elf's scope, worked out in full (FarScope.turned)
func _turn(cam: Camera3D, p: float, y: float, r: float) -> void:
	if steady < 1.0: cam.basis = FarScope.turned(p, y, r)
	else: cam.rotation = Vector3(p, y, r)
var jump_buf := 0.0

# what the input code sets each frame
var in_f := 0.0        # forward (+1) / back (-1)
var in_s := 0.0        # right (+1) / left (-1)
var in_run := false
var in_turn := 0.0     # arrow keys / Q E: +1 left, -1 right
var in_pitch := 0.0    # arrow up / down
var look_dx := 0.0     # mouse or finger movement since the last frame, in pixels
var look_dy := 0.0
var sens := 1.0
var move_mul := 1.0    # the weapon in hand (WEAPONS[..].moveMul)
var ads := 0.0         # 0 at the hip .. 1 aiming down the sights
var ads_slow := 1.0    # walking speed while aiming (0.6, or 0.4 through a scope)
var sens_mul := 1.0    # the mouse is slower while aiming
var steady := 1.0      # looking through the elf's scope the step's bob, a landing's dip and the view's shake as much smaller as it magnifies (1.101.0, FarScope)
var no_sprint := false # aiming, shooting or reloading: no running
var hp := 1000.0
const MAX_HP := 1000.0
var max_hp := MAX_HP    # (a realm battle: your people's health)
var eye := EYE0         # (and its height)
var realm := false      # in a realm battle: the fight there does its own sums; no jetpack, helmet or vest
var air_max := 0        # jumps you may take in the air (an elf: one)
var air_n := 0
var dash_t := 0.0       # carried by a dash this long yet, at dash_v (no steering, no falling)
var dash_v := Vector3.ZERO
var _dash_done := false  # the dash ended last frame: its speed is not carried on
var invuln := 0.0
var fear_t := 0.0; var fear_x := 0.0; var fear_z := 0.0   # a tiger's roar: your legs carry you away for a second
var toss_on := false     # thrown by a rhino: straight up and straight down, no steering
var toss_ceil := INF     # the lab's ceiling
var on_toss_land: Callable = Callable()
var rider = null         # Animals: the animal you may be sitting on
var stun_t := 0.0       # knocked out by a charge: no moving, the view swims
var no_hp := false      # the zombie village has no health at all: only bites and poison finish you, on a timer
var undead := false     # in one of the zombies' stages (Store.undead): 룬 갑주 is as good as not worn (ward_max, immune)
var since_hurt := 0.0
var on_hurt: Callable = Callable()
var realm_hurt: Callable = Callable()   # (stage 6 on your own: a blow of the stage's on you, for your fighter: ModeLone)
var on_step: Callable = Callable()
var on_print: Callable = Callable()   # (1.85.0) a foot comes down: twice to each step's sound (main lays stage 1's boot prints, BootPrints)
var on_sneeze: Callable = Callable()   # (1.101.0) pepper up your nose in 5-1's kitchen (KitchenHaze.sneeze; the HUD's "에취!")

var jump_mul := 1.0     # a mattress gives a little more
var slow_mul := 1.0     # thumbtacks underfoot
var grip := 1.0         # how your feet hold (5-1's ice, KitchenHaze: hardly at all; set each frame while you are on it)
var launched := false   # thrown by a catapult: no steering until you land
var since_zip := 9.0
var chute := false      # coming down under a parachute at the start
var out := false        # stage 5's team modes: down (or in the toy box) till you are back at your base: no moving, no shooting
var carry_mul := 1.0    # stage 5's battery in your arms: a little slower
var held := false       # stage 5's bedtime: in the owner's hand (it moves you; you can only look about)
var post = null         # (2-N, 1.107.0) GunPosts, while you are at one of its guns: it holds you there, and you look within its arc
var view_at := Vector3.ZERO; var view_off := Vector3.ZERO   # (where your eye was at it; and what is left of the way back up from it)
var say: Callable = Callable()       # a line for the feed (helmet broken, vest worn out, jetpack)
# the jetpack: double-tap jump to lift off; jump goes up, Ctrl or C down; 10 seconds, one use
## (4-3, 1.39.0, the owner's) the hall without gravity: you float (_float), moved only by your guns' kick, each shot pushing you
## back the other way (RECOIL_PUSH), and by kicking off what you touch (jump). (1.39.0 had a spacesuit's thrusters too, to pick on
## the briefing; the owner kept the kick alone, 1.40.0.) Gravity coming back (grav_k up to 1): a soft fall
var zero_g := false
var grav_k := 1.0
var touch_t := 9.0               # how long since you last touched something (floating), and its face's way out
var touch_n := Vector3.UP
const ZG := {"drag": 0.12, "top": 14.0, "kick": 5.0, "bounce": 0.3}
## how hard each gun's shot pushes you back without gravity (m/s; 응애's laser rifle, 1.54.0, a light kick as the submachine
## gun's: a burst of it is eleven shots a second)
const RECOIL_PUSH := {"pistol": 1.0, "shotgun": 4.2, "rifle": 0.55, "smg": 0.3, "sniper": 5.5, "gl": 3.2, "lmg": 0.42, "rocket": 7.5, "laser": 0.3}
## the line that says how you move, for the banners
static func zg_hint() -> String: return "총을 쏘면 반대쪽으로 밀려납니다 · 벽이나 바닥에 닿았을 때 점프로 박차기"
## (1.57.0, the owner's) the jetpack without gravity: it flies you every way at will, the way you look and back (W S, the stick),
## to either side (A D), straight up (jump) and down (Ctrl or C, the down button), Shift (a phone: ▲ twice, held) faster, and
## holds you where you are when you let go. The hall's air wants only puffs of it, so it burns no fuel there: it stays lit until
## the gravity comes back, then goes out (you come down softly, as without it); it sounds as hard as it pushes (loud as it speeds
## you up or stops you, soft once you go as you steer, softest held still: a phase of it is a minute and more). top: m/s; acc: how
## fast it gets you to the speed wanted
const JET_ZG := {"top": 7.5, "boost": 1.5, "acc": 2.6}
static func jet_zg_hint(touch: bool) -> String:
	return "보는 쪽으로 이동 · 점프 위로 · 내려가기 아래로" if touch else "WASD 보는 쪽으로 · Space 위로 · Ctrl(C) 아래로"
## a shot without gravity kicks you back the other way
func push(dir: Vector3, gun: String) -> void:
	if not zero_g or dir.length() < 0.01: return
	vel = (vel - dir.normalized() * float(RECOIL_PUSH.get(gun, 0.8))).limit_length(float(ZG.top))
var jet_on := false
var jet_t := 0.0
var jet_last_tap := -9.0
var in_up := false
var in_down := false

## (1.101.0, the owner's: "회피율50프로"; 1.107.0: only while 바람걸음 is on, "이속30프로 증가, 회피율 50프로") 바람걸음, the active skill
## that stage 6 finished as the elf leaves the 주인공 (Law.REWARD, WindWalk, which sets these two): faster on their feet (swift,
## update), and of what is thrown at them half is slipped (dodge): one throw of the coin to each attack (a round, a cut, a bite,
## a charge, a blast of theirs) as it lands, and a slipped one does nothing at all: no harm, none of what comes with it (a wound, a
## stun, a shove, a poison), the helmet and the vest unspent. Not for what is nobody's attack: a fall, what burns or lies
## underfoot, a trap stepped on, your own blasts (hurt's zones and its `sure`). Nothing is drawn from the game's random numbers
## unless it is on, so every other fight goes as it always has. true: slipped
var swift := 1.0; var dodge := 0.0
var on_slip: Callable = Callable()   # (from): seen and heard (Main)
func slip(from: Vector3) -> bool:
	if realm or invuln > 0.0 or hp <= 0.0 or Store.god(): return false
	if dodge <= 0.0 or randf() >= dodge: return false
	slip_lean()
	if on_slip.is_valid(): on_slip.call(from)
	return true

## (1.102.0, the owner's, C-ㄷ-4: "패시브는 5초간 안맞으면 방어막 200이 생성돼. 그리고 상태이상을 안당해. 기절, 화상, 출혈 등등") 룬 갑주,
## what stage 6 finished as the dwarf leaves the 주인공 (Law.REWARD). ward: a shield of 200 once nothing has struck them for five
## seconds; what strikes them (whatever would take their health, a fall and flames as well) is taken by it first, before the
## helmet and the vest, what it cannot hold goes on to them, and the five seconds start again with every blow, held or not. A
## slipped attack is no blow. A stage begins without it, five seconds before the first. immune: what takes hold of a body does
## not take hold of theirs: a stun, a fire, a bleeding wound, a fright, tacks and ice underfoot, a bubble, a light in the eyes,
## pepper up the nose. The blow itself still hurts. Neither for one of stage 6's peoples, nor in the zombies' stages (1.107.0,
## the owner's, C-ㅂ-12: "드워프도 감염과 중독을 막지 못해. 좀비스테이지에서는 패시브가 없는것과 똑같아"): there a bite infects them, a dash
## poisons and stuns them, and no shield comes, as if they had never finished as the dwarf
var ward := 0.0; var ward_t := 0.0   # what is left of it; how long since the last blow
var on_ward: Callable = Callable()   # (what: "up" it is there again, "hit" it held a blow, "gone" broken by one; from): seen and heard (Main)
func ward_max() -> float: return 0.0 if realm else Law.ward(undead)
func immune() -> bool: return not realm and Law.immune(undead)
## (1.107.0, the owner's, C-ㄷ-6: "슈퍼아머(경직,밀림없음.총기 반동없음.)공격속도50%증가") 전쟁의 포효, the orc's active skill, while it
## lasts (WarCry sets these two). firm: nothing staggers you, throws you or carries you off (FIRM; a shove: Enemies.update, which
## gives you your own way back), and your guns do not kick (Guns); what strikes you still hurts. haste: how much faster you attack
var firm := false; var haste := 1.0
const FIRM := ["기절", "공포", "거품", "경직"]
## something of theirs would take hold of you now (what: its name, for the word on the screen): true when it does not
var on_resist: Callable = Callable()   # (what): Main
func resists(what: String) -> bool:
	if not immune() and not (firm and FIRM.has(what)): return false
	if on_resist.is_valid(): on_resist.call(what)
	return true
## what your giant turret's wall of steam takes off a blow from outside it while you are inside (HeroTower.cover, 1.102.0): (how much, from where) -> what is left
var cover: Callable = Callable()
## time going by without a blow: there again, whole, once it has been long enough (each frame, whatever carries you)
func _ward_step(dt: float) -> void:
	ward_t += dt
	var full := ward_max()
	if full <= 0.0: ward = 0.0; return
	if ward >= full or ward_t < Law.ward_t() or hp <= 0.0 or out: return
	ward = full
	if on_ward.is_valid(): on_ward.call("up", pos)
## a blow meets it: what is left of the blow for you
func _ward_take(dmg: float, from: Vector3) -> float:
	ward_t = 0.0
	if ward <= 0.0: return dmg
	var took := minf(ward, dmg); ward -= took
	if not firm: shake = maxf(shake, 0.05 + took * 0.002)
	if ward < 0.5: ward = 0.0
	if on_ward.is_valid(): on_ward.call("hit" if ward > 0.0 else "gone", from)
	return dmg - took

## dmg from a point; zone: 'head' (shots to the head, overhead blows), 'body' (everything else that hits you), 'fire' (flames),
## 'fall'. sure: not to be slipped (its caller has thrown for it already, or it is no attack: slip)
func hurt(dmg: float, from: Vector3, zone := "body", sure := false) -> void:
	if Store.god(): return   # invincibility: developer mode's, or (1.51.0) in a stage or mode won before
	if realm:   # (Realm.hurt does its own sums; on your own: what the stage's elves or demons do to you goes to your fighter)
		if realm_hurt.is_valid() and invuln <= 0.0 and hp > 0.0: realm_hurt.call(dmg, from, zone)
		return
	if invuln > 0.0 or hp <= 0.0: return
	if not sure and zone != "fire" and zone != "fall" and slip(from): return
	if no_hp:
		shake = maxf(shake, 0.2)
		if on_hurt.is_valid(): on_hurt.call(20.0, from)
		return
	if cover.is_valid(): dmg = float(cover.call(dmg, from))
	dmg = _ward_take(dmg, from)   # (룬 갑주's shield, outermost)
	if dmg <= 0.0: return
	var items: Dictionary = Store.save.items
	# a motorcycle helmet takes one blow to the head for you, then it is gone
	if zone == "head" and int(items.helmet) > 0:
		items.helmet = 0; Store.persist(); shake = maxf(shake, 0.3); Snd.play("ping", 1.0, Snd.listener); Snd.buzz(60)
		if say.is_valid(): say.call("오토바이 헬멧이 머리 공격을 막았습니다 · 헬멧이 부서졌습니다")
		if on_hurt.is_valid(): on_hurt.call(8.0, from)
		return
	# a vest takes half of a hit to the body, ten times
	if zone == "body" and int(items.vest) > 0:
		dmg *= 0.5; items.vest = int(items.vest) - 1; Store.persist(); Snd.play("metal", 1.0, Snd.listener)   # (at the camera, as there: through the panner)
		if int(items.vest) == 0 and say.is_valid(): say.call("방탄조끼가 다 닳았습니다")
	dmg = maxf(1.0, roundf(dmg)); hp = maxf(0.0, hp - dmg); since_hurt = 0.0
	if not firm: shake = maxf(shake, 0.1 + dmg * 0.008)
	if on_hurt.is_valid(): on_hurt.call(dmg, from)

## thrown through the air: the given velocity, and no steering until you come down
func launch(v: Vector3) -> void:
	vel = v; grounded = false; launched = true; jump_buf = 0.0

## a press of jump at time now (seconds): the second within 0.35 s lights the jetpack, if you have one. (With the demon's wings out the
## first two presses are theirs, and only two more light it, 1.107.0; without gravity it is as it was)
func jet_tap(now: float) -> void:
	if wings and not zero_g and air_n < 1: jet_last_tap = -9.0; return
	var dbl := now - jet_last_tap < 0.35; jet_last_tap = now
	# not on an animal or thrown (as there), nor down or held in stage 5: it would burn its one go for nothing. (4-3's hall without
	# gravity refused it too until 1.57.0; now it flies you there every way at will, JET_ZG)
	if not dbl or jet_on or int(Store.save.items.jet) == 0 or stun_t > 0.0 or (rider != null and rider.m != null) or toss_on or out or held or realm: return
	jet_on = true; jet_t = 10.0; Store.save.items.jet = 0; Store.persist(); Snd.jet(0.8); jet_last_tap = -9.0
	if zero_g:
		if say.is_valid(): say.call("제트백팩 · 무중력 비행 · " + jet_zg_hint(Snd.touch))
		return
	vel.y = maxf(vel.y, 3.0); grounded = false
	if say.is_valid(): say.call("제트백팩 · 점프 위로 · 내려가기 아래로")

## (1.107.0, the owner's; first, C-ㄷ-8, "상시 날아다니는거야. 끌 수도 있고"; then C-ㄷ-10: "악마의 나는 방식을 변경해. 패시브 스킬이고 점프하면 기존보다 몇배의
## 높이로 점프한다.한4~5m정도. 그리고 이단점프가 가능하다. 이단점프하면 10m는 올라가겠지. 높은곳에서 떨어져도 자동으로 날개가 펴져서 서서히 내려온다")
## 악마의 날개, what stage 6 finished as the demon leaves the 주인공 (Law.REWARD; Wings says when they are out). One beat of them carries
## a jump WING.leap metres up, where a jump on foot is 1.15; one more in the air, WING.again on top of it whenever it is struck on the way up
## (what the first had still to give is not lost: a quick double press goes as high as one timed at the top), and from where you are once you
## are past the top (a little further than the first: ten metres in all a fifth of a second late as well). Falling from more than WING.open
## over what is under you they spread by themselves (glide) and let you down at WING.fall, steered nearly as well as on your feet, till you stand;
## 내려가기 held shuts them and you drop. Without gravity (4-3, _float) a kick off something is as much harder, and one beat in the
## middle of the air sends you the way you look
var wings := false; var glide := false; var home := false   # (they are out; spread under you now, holding your fall; the stage is won: down with you)
var leaps := 0           # how many beats of theirs have thrown you up so far (Wings makes each heard and seen)
var sway := 0.0          # ...and a beat lifts the picture by a hair (feel)
const WING := {"leap": 5.0, "again": 5.5, "fall": 2.5, "open": 2.0, "steer": 7.0, "brake": 7.0, "kick": 2.1}
## one beat: h metres up from here, and what you are still rising with besides, whatever the frame rate (the half step is what the fall's own sum
## takes off in this one)
func _leap(h: float, dt: float) -> void:
	var half := 9.5 * dt * grav_k; var up := maxf(0.0, vel.y - half); vel.y = sqrt(38.0 * h * jump_mul * jump_mul + up * up) + half; glide = false; leaps += 1
## whether they hold your fall now
func _spreads(stunned: bool) -> bool:
	if grounded or vel.y > 0.0 or (in_down and not in_up and not stunned): return false
	var h := pos.y - Phys.ground_at(pos.x, pos.y, pos.z, R)
	return h < float(WING.open) + 1.0 if home else glide or h > float(WING.open)

func jet_end(msg := "") -> void:
	if not jet_on: return
	jet_on = false; Snd.jet(0.0)
	if msg != "" and say.is_valid(): say.call(msg)

func reset(x: float, z: float, yaw_: float) -> void:
	pos = Vector3(x, 0, z); vel = Vector3.ZERO; yaw = yaw_; pitch = 0.0; grounded = true
	jump_buf = 0.0; sprint_lock = 0.0; shake = 0.0; land_dip = 0.0; recoil_pitch = 0.0; look_dx = 0.0; look_dy = 0.0; kick = Vector3.ZERO; kick_v = Vector3.ZERO; fov_kick = 0.0; fov_v = 0.0; feel_v = Vector3.ZERO; _feel_due = false
	jump_mul = 1.0; slow_mul = 1.0; grip = 1.0; launched = false; chute = false; since_zip = 9.0
	hp = max_hp; ward = 0.0; ward_t = 0.0; air_n = 0; dash_t = 0.0; _dash_done = false; invuln = 0.0; stun_t = 0.0; fear_t = 0.0; toss_on = false; ads = 0.0; jet_on = false; jet_t = 0.0; jet_last_tap = -9.0; Snd.jet(0.0)
	swift = 1.0; dodge = 0.0; firm = false; haste = 1.0; wings = false; glide = false; home = false; sway = 0.0
	out = false; carry_mul = 1.0; held = false; zero_g = false; grav_k = 1.0; touch_t = 9.0; post = null; view_off = Vector3.ZERO
	step_phase = 0.0; step_dist = 0.0; sprint_blend = 0.0   # (the stride starts afresh: the first step's sound comes as far in as on a first start)

func update(dt: float, cam: Camera3D, time: float) -> void:
	if stun_t > 0.0:
		stun_t = maxf(0.0, stun_t - dt)
		if stun_t == 0.0 and say.is_valid(): say.call("정신이 들었습니다")
	var stunned := stun_t > 0.0
	var s := sens * 0.0021 * sens_mul * (0.12 if stunned else 1.0)
	yaw += in_turn * 2.4 * dt - look_dx * s
	pitch -= look_dy * s
	look_dx = 0.0; look_dy = 0.0
	pitch = clampf(pitch + in_pitch * 1.6 * dt, -1.5, 1.5)
	if post != null: post.hold(self, dt, cam, time); return
	if held:   # carried by the hand: whatever holds you puts you where you are; you look about
		vel = Vector3.ZERO; grounded = false; speed_xz = 0.0; sprinting = false; glide = false; _ward_step(dt)
		if cam != null: cam.position = Vector3(pos.x, pos.y + EYE, pos.z); cam.rotation = Vector3(pitch, yaw, 0.0)
		return
	if zero_g: _float(dt, cam, time); return
	recoil_pitch *= exp(-dt * 9)
	var f := in_f; var sd := in_s
	if stunned or out: f = 0.0; sd = 0.0; jump_buf = 0.0
	fear_t = maxf(0.0, fear_t - dt)
	if rider != null and rider.m != null and rider.ride_update(dt, f, sd, in_run, stunned):
		# on an animal's back: it carries you where you steer it; you look and shoot freely
		vel = Vector3.ZERO; grounded = true; speed_xz = sqrt(rider.rvx * rider.rvx + rider.rvz * rider.rvz) * 0.35; sprinting = false; jump_buf = 0.0
		sprint_blend = lerpf(sprint_blend, 0.0, 1.0 - exp(-dt * 8)); land_dip *= exp(-dt * 8); invuln = maxf(0.0, invuln - dt); since_hurt += dt; _ward_step(dt)
		var rs := shake; shake *= exp(-dt * 7)
		if cam != null:
			var sw0 := clampf(stun_t, 0.0, 1.0) if stunned else 0.0
			randf_range(-1, 1); randf_range(-1, 1)   # (the shake's two numbers, drawn each frame until 1.74.0: still drawn, the fights' random numbers as they were)
			feel_v = feel(dt, time, rs); _feel_due = true
			cam.position = rider.ride_cam(dt); _turn(cam, pitch + recoil_pitch * 0.5 - 0.12 * sw0, yaw, sin(time * 3.1) * 0.09 * sw0)
		return
	if toss_on: f = 0.0; sd = 0.0; jump_buf = 0.0
	var m := sqrt(f * f + sd * sd)
	if m > 1.0: f /= m; sd /= m
	sprint_lock = maxf(0.0, sprint_lock - dt)
	sprinting = in_run and f > 0.3 and sprint_lock <= 0.0 and not no_sprint
	var speed := (8.2 if sprinting else 5.4) * move_mul * ads_slow * slow_mul * carry_mul * swift   # (swift: 바람걸음's)
	var sy := sin(yaw); var cy := cos(yaw)
	var tx := (-sy * f + cy * sd) * speed; var tz := (-cy * f - sy * sd) * speed
	if fear_t > 0.0 and not stunned and not toss_on: tx = fear_x * 8.2; tz = fear_z * 8.2; jump_buf = 0.0
	var winged := wings and not jet_on and not toss_on and dash_t <= 0.0
	if winged and vel.y <= 0.0: launched = false   # (thrown through the air by a catapult or a giant: they have you at the top of it)
	var acc := 1.0 - exp(-dt * (11.0 if (grounded or fear_t > 0.0) else float(WING.steer) if winged else 2.2) * grip)
	if not launched: vel.x += (tx - vel.x) * acc; vel.z += (tz - vel.z) * acc
	if toss_on: vel.x = 0.0; vel.z = 0.0
	var dash_k := -1.0   # a dash: its own speed for what is left of it (the last frame only a part)
	if _dash_done: _dash_done = false; vel.x = 0.0; vel.z = 0.0
	if dash_t > 0.0:
		dash_k = minf(1.0, dash_t / maxf(dt, 0.0001)); dash_t -= dt; vel.x = dash_v.x * dash_k; vel.z = dash_v.z * dash_k; jump_buf = 0.0; _dash_done = dash_t <= 0.0
	jump_buf -= dt
	if jet_on:
		# flying: no gravity; hold jump to rise, Ctrl or C to sink, nothing to hover. it sputters out after 10 seconds
		jet_t -= dt; glide = false
		var want := 0.0 if stunned else 5.0 if (in_up and not in_down) else (-5.0 if (in_down and not in_up) else 0.0)
		Snd.jet(0.45 + (0.4 if in_up else 0.0), dt)   # (hovering, or pushing up)
		vel.y += (want - vel.y) * (1.0 - exp(-dt * 6.0)); jump_buf = 0.0
		if pos.y > 30.0 and vel.y > 0.0: vel.y = 0.0
		if jet_t <= 0.0: jet_end("제트백팩 연료가 다 떨어졌습니다")
	else:
		if winged and jump_buf > 0.0 and (grounded or (air_n < 1 and not launched and not stunned and not out)):   # (on 악마의 날개: five metres up, and in the air once more)
			if grounded: _leap(float(WING.leap), dt)
			else: _leap(float(WING.again), dt); air_n += 1
			grounded = false; jump_buf = 0.0
		if jump_buf > 0.0 and grounded: vel.y = 6.6 * jump_mul; grounded = false; jump_buf = 0.0
		elif jump_buf > 0.0 and air_n < air_max and not launched and not toss_on and not stunned and not out: vel.y = 6.6 * jump_mul; air_n += 1; jump_buf = 0.0   # (an elf's second jump)
		glide = winged and _spreads(stunned)
		if not glide: vel.y -= 19.0 * dt * grav_k   # (4-3: the gravity coming back softly after the hall floated)
		elif vel.y < -float(WING.fall): vel.y += (-float(WING.fall) - vel.y) * (1.0 - exp(-dt * float(WING.brake)))   # (spread in the middle of a drop: they brake it)
		else: vel.y = maxf(-float(WING.fall), vel.y - 19.0 * dt * grav_k)
		if dash_k >= 0.0: vel.y = dash_v.y * dash_k
		if chute and vel.y < -7.0: vel.y = -7.0   # the parachute holds the fall
	var face := _walk(vel.x * dt, vel.z * dt, 0.5 if (grounded or glide) else 0.2, dt)
	pos.x = clampf(pos.x, -Phys.HALF + R, Phys.HALF - R); pos.z = clampf(pos.z, -Phys.HALF + R, Phys.HALF - R)
	var gy := Phys.ground_at(pos.x, pos.y, pos.z, R)
	if face: gy = maxf(gy, pos.y); vel.y = 0.0   # (small, on your way up what you step onto: it holds you)
	pos.y += vel.y * dt
	if vel.y > 0.0:
		var c := Phys.ceil_at(pos.x, pos.y - vel.y * dt, pos.z, R, HEIGHT)
		if pos.y + HEIGHT > c: pos.y = c - HEIGHT; vel.y = 0.0
	if toss_on and pos.y + HEIGHT > toss_ceil - 0.15:
		pos.y = toss_ceil - 0.15 - HEIGHT
		if vel.y > 0.0: vel.y = 0.0
	if pos.y <= gy:
		if toss_on and vel.y <= 0.0 and on_toss_land.is_valid(): pos.y = gy; on_toss_land.call()
		if not grounded and vel.y < -5.0: land_dip = clampf(-vel.y * 0.012, 0.0, 0.12)
		if jet_on and jet_t < 9.6 and vel.y <= 0.05: jet_end("제트백팩 착지")   # sinking onto the ground ends the flight
		pos.y = gy; vel.y = 0.0; grounded = true; launched = false; chute = false; glide = false; air_n = 0
	elif pos.y > gy + 0.05: grounded = false
	speed_xz = sqrt(vel.x * vel.x + vel.z * vel.z)
	if grounded and speed_xz > 0.5:
		var gap := 2.6 if sprinting else 2.1; var was := step_dist
		step_phase += speed_xz * dt * 1.7; step_dist += speed_xz * dt
		if was < gap * 0.5 and step_dist >= gap * 0.5 and on_print.is_valid(): on_print.call()   # (1.85.0) the other foot's print, halfway between the sounds
		if step_dist > gap:
			step_dist = 0.0
			if on_step.is_valid(): on_step.call()
			if on_print.is_valid(): on_print.call()   # (and this foot's, with its sound: BootPrints)
	sprint_blend = lerpf(sprint_blend, 1.0 if sprinting else 0.0, 1.0 - exp(-dt * 8))
	land_dip *= exp(-dt * 8)
	invuln = maxf(0.0, invuln - dt); since_hurt += dt; _ward_step(dt)
	if cam == null: return
	var bob := absf(sin(step_phase)) * 0.045 * clampf(speed_xz / 6.0, 0.0, 1.3) * (1.0 - ads * 0.7) if grounded else 0.0
	var sh := shake; shake *= exp(-dt * 7)
	cam.position = Vector3(pos.x, _under(pos.y + (0.45 * size if out else eye) - (bob + land_dip) * steady * size), pos.z)   # (down: the view lies on the floor)
	if view_off != Vector3.ZERO:   # (up from a gun you were at, 2-N)
		cam.position += view_off; view_off *= exp(-dt * 9.0)
		if view_off.length_squared() < 1e-6: view_off = Vector3.ZERO
	var sw := clampf(stun_t, 0.0, 1.0) if stunned else 0.0   # knocked out: the view sags and swims
	randf_range(-1, 1); randf_range(-1, 1)   # (the shake's two numbers, drawn each frame until 1.74.0: still drawn, the fights' random numbers as they were)
	feel_v = feel(dt, time, sh); _feel_due = true
	_turn(cam, pitch + recoil_pitch * 0.5 + sin(time * 2.3) * 0.07 * sw - 0.12 * sw, yaw + sin(time * 1.7) * 0.05 * sw,
		sin(step_phase * 0.5) * 0.004 * clampf(speed_xz / 6.0, 0.0, 1.0) + sin(time * 3.1) * 0.09 * sw)

# ---- a small body (작아지는 약: Potion) ----
## what you step over without more ado, small; how fast you go up the face of what is higher (m/s)
const TOE := 0.06
const CLIMB := 9.0
## your legs' way (dx, dz), over what is no higher than step_h. Small you get onto all you would get onto at your full size, or
## half the stairs of the game would be walls to you; but up its face, a few hundredths of a second, not in one go three times
## your own height through the air. true: on that way up
func _walk(dx: float, dz: float, step_h: float, dt: float) -> bool:
	if size >= 1.0: pos = Phys.move_xz(pos, dx, dz, R, HEIGHT, step_h)[0]; return false
	var up := CLIMB * dt; var face := false
	for n in 4:
		var was := pos; var q := Phys.move_xz(pos, dx, dz, R, HEIGHT, minf(step_h, TOE)); pos = q[0]
		if not q[1] or vel.y > 0.0: break
		dx -= pos.x - was.x; dz -= pos.z - was.z
		var top := _lip(dx, dz, step_h)
		if top == INF: break
		var h := top + 0.001 - pos.y; face = true
		pos.y += minf(h, up); up -= h
		if up <= 0.0: break
	return face
## the top of what stops you that way, if your legs get you onto it and there is room for you up there (or INF)
func _lip(dx: float, dz: float, step_h: float) -> float:
	for axis in 2:
		var d := dx if axis == 0 else dz
		if absf(d) < 1e-5: continue
		var x := pos.x + (signf(d) * 0.012 if axis == 0 else 0.0); var z := pos.z + (signf(d) * 0.012 if axis == 1 else 0.0); var top := -INF
		for n in 4:   # (a sill before a step, a book on a book)
			var b := Phys.collide_at(x, pos.y if top == -INF else top + 0.002, z, R, HEIGHT)
			if b == null: break
			top = b.maxy if b.maxy - pos.y <= step_h else INF
			if top == INF: break
		if absf(top) != INF and Phys.ceil_at(pos.x, pos.y, pos.z, R, HEIGHT) >= top + HEIGHT: return top
	return INF
## where your view may be at the highest: small, there may be a ceiling a finger's breadth over your eyes
func _under(y: float) -> float: return y if size >= 1.0 else minf(y, Phys.ceil_at(pos.x, pos.y, pos.z, R, HEIGHT) - 0.017)
## where your body would stand if it grew from what it is to k where it is: pushed off what is beside it as it widens, up onto
## what is low, never through anything (or Vector3.INF: no room for it here)
func room(k: float) -> Vector3:
	var n := maxi(1, ceili((k - size) * R0 / 0.03)); var p := pos; var low := HEIGHT
	for i in range(1, n + 1):
		var s := lerpf(size, k, float(i) / n); var r := R0 * s; var h := HEIGHT0 * s; var free := false
		for j in 6:
			var b := Phys.collide_at(p.x, p.y, p.z, r, h)
			if b == null: free = true; break
			var l := p.x + r - b.minx; var g := b.maxx - p.x + r; var u := p.z + r - b.minz; var o := b.maxz - p.z + r; var m := minf(minf(l, g), minf(u, o))
			if m <= 0.12:
				if m == l: p.x -= l + 0.001
				elif m == g: p.x += g + 0.001
				elif m == u: p.z -= u + 0.001
				else: p.z += o + 0.001
			elif b.maxy - p.y <= 0.5 and b.miny < p.y + low: p.y = b.maxy + 0.001
			else: break
		if not free: return Vector3.INF
		low = h
	return p if absf(p.x) <= Phys.HALF - R0 * k and absf(p.z) <= Phys.HALF - R0 * k else Vector3.INF

## floating (4-3 without gravity): moved only by your guns' kick (push) and by kicking off what you touch, drifting on, a little
## slowed by the hall's air; each way on its own, softly bouncing off what it meets. With the jetpack lit (1.57.0) it flies you
## instead, every way at will (JET_ZG); the guns still kick you, and it brings you back to the way you steer. With the demon's wings
## out (1.107.0) a kick is WING.kick times as hard, and once between two of them a beat in the middle of the air sends you the way you look
func _float(dt: float, cam: Camera3D, time: float) -> void:
	recoil_pitch *= exp(-dt * 9)
	var stunned := stun_t > 0.0
	var fwd := -Basis.from_euler(Vector3(pitch, yaw, 0.0), EULER_ORDER_YXZ).z
	glide = false
	if jet_on:   # where the stick (W A S D) and jump or down point, the way you look; nothing held: it holds you still
		var free := not stunned and not out
		var f := clampf(in_f, -1.0, 1.0) if free else 0.0; var sd := clampf(in_s, -1.0, 1.0) if free else 0.0
		var ud := (1.0 if (in_up and not in_down) else (-1.0 if (in_down and not in_up) else 0.0)) if free else 0.0
		var want := fwd * f + Vector3(cos(yaw), 0.0, -sin(yaw)) * sd + Vector3.UP * ud
		if want.length() > 1.0: want = want.normalized()
		var tgt := want * float(JET_ZG.top) * (float(JET_ZG.boost) if in_run and free else 1.0) * swift; var push := clampf((tgt - vel).length() / float(JET_ZG.top), 0.0, 1.0)
		vel += (tgt - vel) * (1.0 - exp(-dt * float(JET_ZG.acc)))
		Snd.jet(0.15 + 0.15 * want.length() + 0.55 * push, dt)   # (as hard as it pushes)
		jump_buf = 0.0   # (jump is up here, not a kick)
	else: vel *= exp(-dt * float(ZG.drag))
	if jump_buf > 0.0 and touch_t < 0.3 and not stunned and not out:   # kicking off what you touch, the way you look (or away from it)
		var d := fwd if fwd.dot(touch_n) > 0.15 else (touch_n + fwd * 0.5).normalized()
		vel = d * float(ZG.kick) * (float(WING.kick) if wings else 1.0) + vel * 0.2; jump_buf = 0.0; touch_t = 9.0; Snd.mine("zg_kick")
		if wings: leaps += 1
	elif jump_buf > 0.0 and wings and air_n < 1 and not stunned and not out: vel = fwd * float(ZG.kick) * float(WING.kick) + vel * 0.2; jump_buf = 0.0; air_n += 1; leaps += 1
	if touch_t <= 0.0: air_n = 0
	jump_buf -= dt; touch_t += dt
	var r1: Array = Phys.move_xz(pos, vel.x * dt, 0.0, R, HEIGHT, 0.0); pos = r1[0]
	if r1[1]: touch_n = Vector3(-signf(vel.x), 0, 0); vel.x *= -float(ZG.bounce); touch_t = 0.0
	var r2: Array = Phys.move_xz(pos, 0.0, vel.z * dt, R, HEIGHT, 0.0); pos = r2[0]
	if r2[1]: touch_n = Vector3(0, 0, -signf(vel.z)); vel.z *= -float(ZG.bounce); touch_t = 0.0
	var gy := Phys.ground_at(pos.x, pos.y, pos.z, R); var y0 := pos.y; pos.y += vel.y * dt
	if pos.y <= gy:
		pos.y = gy; touch_n = Vector3.UP; touch_t = 0.0
		if vel.y < 0.0: vel.y *= -float(ZG.bounce)
	var c := Phys.ceil_at(pos.x, y0, pos.z, R, HEIGHT)
	if pos.y + HEIGHT > c:
		pos.y = c - HEIGHT; touch_n = Vector3.DOWN; touch_t = 0.0
		if vel.y > 0.0: vel.y *= -float(ZG.bounce)
	grounded = false; launched = false; chute = false; speed_xz = sqrt(vel.x * vel.x + vel.z * vel.z); sprinting = false
	sprint_blend = lerpf(sprint_blend, 0.0, 1.0 - exp(-dt * 8)); land_dip *= exp(-dt * 8)
	invuln = maxf(0.0, invuln - dt); since_hurt += dt; _ward_step(dt)
	if cam == null: return
	var sh := shake; shake *= exp(-dt * 7)
	cam.position = Vector3(pos.x, _under(pos.y + eye), pos.z)
	randf_range(-1, 1); randf_range(-1, 1)   # (as update's)
	feel_v = feel(dt, time, sh); _feel_due = true
	_turn(cam, pitch + recoil_pitch * 0.5, yaw, sin(time * 0.7) * 0.012)
