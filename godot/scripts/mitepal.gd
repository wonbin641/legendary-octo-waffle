class_name MitePal
extends Node3D
## 응애 at your side (1.77.0, the owner's: "응애 살려주면 응애가 동료가되는거야. 응애체력은 1000"). Spared in 4-3 it comes to
## your side and is your friend from then on: Store.save.mite "spared", kept for each mode as the rest of the save; the
## latest answer in 4-3 is the one that holds (finished there another time, it is gone). It fights beside you in stages 1 to
## 4 (1, 1-1, 1-2, 2, 3, 3-1, 3-2, 4-1 and 4-2): not in 4-3, where 응애 is the boss again, nor in stages 5 and 6, which need
## nothing the earlier stages gave (Game.ST6_GEAR, the owner's, 1.30.0).
## 1.85.0 (the owner's: "응애는 지상으로 걸어다니고, 항상 주인공의 시야에 있을 필요가 없어. AI 는 자율, 협동 2가지로 하고 게임중에도
## 바꿀수 있게해. 그리고 응애는 레이저 포인트 라이플을 들고 쏘는거고, 명중률은 50% 이하로해. 지금보다 응애가 더 세지면 안돼.
## 명중률을 10%까지 낮춰도 돼."; till then it floated at the right of your view and threw stars that never missed):
## - It walks on the ground on its six little legs, three at a time as an insect does (MiteArt.mite's walking legs), at 0.45
##   of its size in 4-3; it runs when it has fallen behind (RUN, faster than you sprint), goes round what is in its way by
##   the enemies' own way to you (Phys.flow_dir) and is never in your way (NEAR_YOU). It need not be in your view: left
##   far behind (LOST), stuck (STUCK) or on another floor, it is back by you while you do not see it (_home).
## - What you have it do (AI), one of three, switched in a fight with T (a pad's D-pad left; the next of the three) or in the pause
##   menu, kept with the settings (Store.settings.palAi, "coop" the first; Game.pal_toggle):
##   협동 (coop): it keeps by you, a little behind you on your right (SIDE, BACK), and fights only those after you, the one
##     you hit last first (Enemies.struck);
##   자율 (free): it goes its own way within LEASH of you, hunting whoever it sees (one who has not noticed you too: its
##     shots wake him and those near him, as yours do), keeping RANGE from whom it fights and stepping aside now and then
##     (where it still sees him); out of its sight he is hunted a while (HUNT); with nobody to fight it scouts ahead of you;
##   수납 (stow; 1.121.0, the owner's: "응애 데리고 다닐때 아에 수납하고 혼자 싸울수 있게도 해줘. 자율,협동,수납 이렇게 메뉴에
##     놓으면 될꺼야"): put away in your pack, and you fight alone. From the moment it is chosen nothing of 응애 is in the fight: it
##     shoots nobody, nobody goes for it, no round or blast reaches it, and it is gone in a puff (POP). 자율 or 협동 chosen again it
##     is back before you, where you see it, with the health it had (put away it mends nothing). One that has fallen stays fallen
##     for the fight. A fight begins as the last was left: with it put away, it says so.
## - It holds 응애's laser pointer rifle (LaserArt, its own: no hands; its flash and its module's light as yours, its parts too small to see at its size left out) and fires
##   bursts of BURST green bolts, one each 0.09 s as the rifle does, then rests 0.9 to 1.3 s: 40 a bolt that hits. A bolt
##   hits HIT.x of the time at HIT_NEAR m and nearer, falling to HIT.y at its reach (SHOT.reach, 40 m); a miss goes by a
##   little to one side or over and burns where it strikes behind. So it does at most 61 a second to whom it fights (52 on
##   average, close by), and its stars did 89: never stronger than it was. What it fells is yours: it counts and pays as
##   yours (never as a shot to the head). Never through you: with you in its line it holds its fire (and steps aside).
## - Health 1000 (its bar ours, blue, over it once it is hurt). The enemies' rounds and blasts hurt it as they do you (your
##   own never do); the gunmen and the ship's robots now and then (LURE) shoot at it instead of you when it is the nearer
##   and they see it. Bites, blades and charges are for you alone.
## - At nought it cries, topples over and is gone in a puff for the rest of the fight; the next fight it is back, whole.
## - In 1-3's duel (1.107.0, the owner's: "응애도 지켜만 봄") it only looks on: its rifle put away, it follows the two of you
##   along the edge of the ring, out of your way, its face to the fight; it hops and throws up its arms at a parry or a deep
##   cut of yours and is afraid for you when you are hurt. It shoots nobody and nothing there is after it. Put away, it is not
##   there either; T only has it say how it is, the pause menu puts it away and takes it out.
## Its voice is 응애's own from 4-3 (mite_yay, mite_chitter, mite_cry, mite_poof), its shots the laser rifle's (shot_laser,
## laser_hit): nothing new.

const HP := 1000.0
const SCALE := 0.45                # its size (the bare mite in 4-3 is 1; it comes out of its saucer at 0.62)
const MID := 0.55                  # its body's middle over the model's foot, at scale 1 (MiteArt._fluff)
const FOOT := MID * SCALE          # ...its middle over the ground
const BODY := 0.6 * SCALE          # its body's radius, to what is shot or goes off at it (the fluff ball 0.64 x 0.5 at scale 1)
const BAR_UP := 0.84 * SCALE       # its health bar over its middle
const R := 0.26                    # how wide it is to the walls (m), and how tall (TALL)
const TALL := 0.5
const WALK := 5.4                  # its walk (m/s, your own) ...
const RUN := 9.0                   # ... and its run, once it is more than 5 m from where it is going (you sprint at 8.2)
const SIDE := 1.6                  # 협동: its place by you, this far to your right
const BACK := 1.3                  # ... and this far behind you
const NEAR := 0.8                  # near enough to where it is going: it stands there
const NEAR_YOU := 1.0              # never nearer you than this (m)
const LEASH := 22.0                # 자율: how far from you it goes
const RANGE := Vector2(8.0, 16.0)  # 자율: how far it keeps from whom it fights
const LOST := 30.0                 # farther from you than this ...
const STUCK := 3.0                 # ... or this many seconds against a wall, or 2 s on another floor: back by you, unseen
const STRIDE := 0.3                # a step (m): its legs go round once in two
const SHOT := {"dmg": 40.0, "every": 0.09, "reach": 40.0}
const BURST := 4
const REST := Vector2(0.9, 1.3)    # its rest between bursts (s)
const HIT := Vector2(0.45, 0.15)   # a bolt's chance to hit: at HIT_NEAR m and nearer, and at its reach (straight between)
const HIT_NEAR := 8.0
const HUNT := 4.0                  # 자율: how long it goes after whom it fights once he is out of its sight (s)
const LURE := 0.35                 # how often a gunman or a robot who sees it nearer than you shoots at it instead (each burst)
const LEAP := 0.62; const LEAP_T := 0.7   # 2-1's wall stands half a metre over its deck, over 응애's head: it hops this high to fire over it, and is this long in the air (1.102.0)
const MODES := {"free": "자율", "coop": "협동", "stow": "수납"}   # as they stand in the menu, left to right (the owner's order), and T goes round them
const MODE_SAY := {"free": "스스로 적을 찾아 싸웁니다", "coop": "곁에서 함께 싸웁니다", "stow": "넣어 두고 혼자 싸웁니다"}
const POP := 0.3                   # 수납: put away or taken out in this long, to look at (s); in the fight it is gone, or back, at once
const HELLO := 0.6; const DIP := -0.75   # ...taken out it stands and looks at you this long, its rifle held down (rad), before it goes to its work (s)
# how it holds its rifle (in its own frame at scale 1: its face to +z): the rifle's hold (its grip) and how big it is, its
# shoulders as it holds it, and the arm's length to its round hand (MiteArt._arm)
const GRIP := Vector3(0.1, 0.3, 0.42)
const RIFLE_K := 1.8               # (0.58 m at its size: about twice its round body)
const TOO_SMALL := ["glass", "trigger", "bolt", "spent", "case", "cases"]   # its rifle's parts too small to see at its size (a draw each)
const RIFLE_FAR := 25.0            # its rifle drawn out to this far from you (a few pixels past it; the first-person rifle's detail)
const SHOULDER_R := Vector3(0.44, 0.38, 0.3)
const SHOULDER_L := Vector3(-0.4, 0.34, 0.36)
const ARM := 0.33

var game: Game; var en: Enemies; var player: Player; var fx: Fx
var hp := HP
var up := true                     # here, in the fight (false: fallen, gone for the rest of it; or put away)
var stowed := false                # 수납: put away
var fell := false                  # fallen in this fight
var foot := Vector3.ZERO           # where it stands
var pos := Vector3.ZERO            # its middle (where shots and blasts are measured to)
var yaw := 0.0
var vel := Vector3.ZERO            # how it walks (m/s, along the ground)
var M: Dictionary                  # its model (MiteArt.mite)
var rifle: Node3D                  # its laser rifle (LaserArt)
var bar: HpBar
var target: Enemies.Foe = null
var roll: Callable = Callable()    # (the checks: a bolt's roll, 0 to 1; else randf)
var fired := 0; var landed := 0; var felled := 0; var homes := 0   # (for the checks: bolts, those that hit, who fell to one, and its hops back to you)
var _t := 0.0; var _look_t := 0.0; var _cd := 0.6; var _burst := 0; var _shot_t := 0.0; var _since := 9.0
var _cheer := 0.0; var _ouch := 0.0; var _ouch_snd := 0.0; var _hop := 0.0; var _kick := 0.0
var _fall := -1.0; var _said := false; var _won := false
var _ph := 0.0; var _amp := 0.0; var _stuck := 0.0; var _away := 0.0; var _side_t := 0.0; var _side := 0.0
var _roam := Vector3.INF; var _roam_t := 0.0; var _strafe := 0.0; var _strafe_t := 0.0; var _aim_ok := false; var _pitch := 0.0
var _leap := 0.0; var _pop := 0.0; var _hello := 0.0
var looks_on := false; var _seat := 0.0; var _told := {}; var _scare := 0.0; var _yay_t := 0.0   # (1-3: watching the duel from the ring's edge; which way from its middle it stands, what of the duel it has seen, how long it is afraid, since it last cheered aloud)
var _sees := false; var _lost_t := 0.0   # (whom it fights in its sight at its last look; 자율: how long he has been out of it)

## whether 응애 fights beside you in this stage: spared in 4-3 (the latest answer there), and stages 1 to 4 but 4-3
static func joins(stage_: int) -> bool:
	if str(Store.save.get("mite", "")) != "spared" or Store.ship(stage_) == "hall": return false
	var tag := str(Store.STAGE_TAG.get(stage_, ""))
	return tag != "" and int(tag.left(1)) >= 1 and int(tag.left(1)) <= 4

## what you have it do: "free" (자율), "coop" (협동) or "stow" (수납)
static func mode() -> String: var m := str(Store.settings.get("palAi", "coop")); return m if MODES.has(m) else "coop"

## 응애 made for a fight (Game.begin), at `at` (its middle) or at its place by you
static func make(g: Game, at = null) -> MitePal:
	var p := MitePal.new(); p.name = "MitePal"; p.game = g; p.en = g.enemies; p.player = g.player; p.fx = g.fx
	g.enemies.add_child(p)
	p.M = MiteArt.mite(p, SCALE, true); (p.M.g as Node3D).position = Vector3(0, -FOOT, 0)
	for n in (p.M.g as Node3D).find_children("*", "GeometryInstance3D", true, false): (n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(p.M.body as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON   # (its round body alone casts one: it stands on the ground)
	p.rifle = LaserArt.build(); (p.M.g as Node3D).add_child(p.rifle)
	for nm: String in ["rhand", "rindex", "lhand"] + TOO_SMALL: (p.rifle.get_node(nm) as Node3D).visible = false
	for n in p.rifle.find_children("*", "GeometryInstance3D", true, false):
		var gi := n as GeometryInstance3D; gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; gi.visibility_range_end = RIFLE_FAR; gi.visibility_range_end_margin = 2.0
	var mid: Vector3 = at if at is Vector3 else spot(null, g.player)
	p.foot = Vector3(mid.x, Phys.ground_at(mid.x, mid.y, mid.z, R), mid.z)
	p.pos = p.foot + Vector3(0, FOOT, 0); p.position = p.pos; p.yaw = g.player.yaw + PI; p.rotation.y = p.yaw
	p.bar = HpBar.new(HpBar.OURS); p.bar.base = 0.55; p.bar.top_level = true; p.add_child(p.bar); p.bar.visible = false
	p._hold(); p._pose_rifle()
	if g.stage == Store.ST_DUEL: p._look_on()
	if mode() == "stow": p._stow(false)
	return p

## its place by you (협동's): to your right and a little behind you, on the ground (its middle), in short of a wall between
static func spot(_cam: Camera3D, P: Player) -> Vector3:
	var f := Vector3(-sin(P.yaw), 0, -cos(P.yaw)); var r := Vector3(-f.z, 0, f.x)
	var want := P.pos + r * SIDE - f * BACK
	var from := P.pos + Vector3(0, 0.5, 0); var d := want - P.pos; var l := d.length()
	if l > 0.01 and Phys.raycast_static(from, d / l, l + R): want = P.pos + d / l * maxf(0.0, Phys.rh_t - R - 0.05)
	return Vector3(want.x, Phys.ground_at(want.x, P.pos.y + 0.5, want.z, R) + FOOT, want.z)

## the middle of an enemy's body, where it aims
static func aim_at(e: Enemies.Foe) -> Vector3:
	if e.big != null: return e.big.mark()
	return Vector3(e.pos.x, e.pos.y + (0.0 if e.fly else e.H * 0.55), e.pos.z)

## a bolt's chance to hit someone d m off: HIT.x at HIT_NEAR and nearer, down to HIT.y at its reach (never over 50 %)
static func hit_chance(d: float) -> float:
	return lerpf(HIT.x, HIT.y, clampf((d - HIT_NEAR) / (float(SHOT.reach) - HIT_NEAR), 0.0, 1.0))

## whom it may fight: there to be seen and not out of it (down, caged, sealed, a calm or tamed beast, your mount; stage 5's toys
## and stage 6's peoples are never in a fight it is in); 협동 only one after you, 자율 anyone
func fair(e: Enemies.Foe) -> bool:
	if looks_on: return false   # (1-3: nobody, it only watches)
	if not (e.alive and e.g != null and e.g.visible and not e.downed and not e.ridden and not e.caged and not e.sealed and not e.toy and not e.folk and not en.calm(e)): return false
	return mode() == "free" or e.alert or e.angry or e.fury

func update(dt: float) -> void:
	_t += dt; _ouch = maxf(0.0, _ouch - dt); _ouch_snd = maxf(0.0, _ouch_snd - dt); _cheer = maxf(0.0, _cheer - dt); _hop = maxf(0.0, _hop - dt)
	_kick = maxf(0.0, _kick - dt * 9.0); _since += dt; _pop = maxf(0.0, _pop - dt); _hello = maxf(0.0, _hello - dt)
	if stowed and not fell: _pack(); return
	if not up: _down(dt); _pose_rifle(); return
	if not _said:
		_said = true; game.say_feed(start_line())
	_look_t -= dt
	if _look_t <= 0.0: _look_t = 0.25; target = _pick()
	if target != null and not fair(target): target = null
	_lost_t = _lost_t + dt if target != null and not _sees else 0.0
	if looks_on: _watching(dt)
	_walk(dt)
	_face(dt)
	_shoot(dt)
	if game.ended and not _won and game.result == "clear": _won = true; _hop = 0.35; _cheer = 2.0; Snd.play("mite_yay", 0.8, pos)   # (won: a hop for joy)
	_pose_rifle()
	_animate(dt)
	if bar.visible: bar.global_position = pos + Vector3(0, BAR_UP, 0)

## what it says as the fight starts: its health and its mind, and how to change it (Game.pal_how: the key or button, or the
## pause menu on a touch screen); put away, that it is
func start_line() -> String:
	var how := str(game.pal_how.call()) if game.pal_how.is_valid() else ""
	if stowed: return "응애는 수납 중입니다 · 혼자 싸웁니다" + (" · " + (how if not looks_on else MENU) + " 꺼냄" if how != "" else "")
	if looks_on: return "응애는 지켜만 봅니다"
	return "응애가 함께 싸웁니다 · 체력 " + Store.won(roundi(HP)).trim_suffix("원") + " · AI " + MODES[mode()] + (" · " + how + " 바꿈" if how != "" else "")

## what it is to do changed (Game.pal_toggle): it is put away, or taken out, or of another mind and looks again for whom to fight,
## with a chirp; and it says so
func mode_changed() -> void:
	var m := mode(); var out := stowed and m != "stow"
	if looks_on and not out and m != "stow": watches(); return
	target = null; _look_t = 0.0; _burst = 0; _roam = Vector3.INF; _stuck = 0.0
	if m == "stow": _stow()
	elif out: _out()
	elif up: Snd.play("mite_chitter", 0.7, pos); _hop = 0.35
	var say: String = MODE_SAY[m]
	if m != "stow" and fell: say = "쓰러져서 다음 싸움부터 함께합니다"
	elif m != "stow" and looks_on: say = "이 결투는 지켜만 봅니다"
	game.say_feed("응애 AI: " + MODES[m] + " · " + say)

# ---- 수납: put away, and taken out ----
const MENU := "일시정지 메뉴에서"
## put away: nothing of it is in the fight from now on (up); to look at (seen_), it hops, smaller and smaller (_pack)
func _stow(seen_ := true) -> void:
	stowed = true
	if fell: return
	up = false; bar.visible = false; visible = seen_; _pop = POP if seen_ else 0.0
	if seen_: Snd.play("mite_poof", 0.6, pos)
## ...and is gone in a little puff; then nothing at all, till it is taken out
func _pack() -> void:
	if not _said: _said = true; game.say_feed(start_line())
	if not visible: return
	var u := 1.0 - _pop / POP; var g: Node3D = M.g
	g.scale = Vector3.ONE * SCALE * maxf(TINY, 1.0 - u * u); g.position = Vector3(0, -FOOT + 0.3 * u, 0)
	if _pop > 0.0: return
	visible = false
	if fx: fx.sparks(pos + Vector3(0, 0.2, 0), 14, [1.0, 0.85, 0.95], 2.5); fx.puff(pos + Vector3(0, 0.1, 0), 2, 0.85, 0.35)
## taken out: before you, where you see it (1-3: at the ring's edge, clear of you both), its face to you, glad, with the health it
## had. One that has fallen stays fallen
func _out() -> void:
	stowed = false
	if fell: return
	if looks_on: _told = {}; _seat = _free_seat(); foot = _edge(_seat); vel = Vector3.ZERO
	else: _home(true); _hello = HELLO
	pos = foot + Vector3(0, FOOT, 0); position = pos; yaw = atan2(player.pos.x - pos.x, player.pos.z - pos.z); rotation.y = yaw
	up = true; visible = true; _pop = POP; _hop = 0.35; _cheer = 1.0; _cd = HELLO; _amp = 0.0; _pitch = DIP if _hello > 0.0 else 0.0; (M.g as Node3D).scale = Vector3.ONE * SCALE * TINY
	bar.set_frac(hp / HP); bar.visible = hp < HP; bar.global_position = pos + Vector3(0, BAR_UP, 0)
	if fx: fx.sparks(pos, 14, [1.0, 0.85, 0.95], 2.5); fx.puff(pos, 2, 0.85, 0.35)
	Snd.play("mite_yay", 0.7, pos)
const TINY := 0.05
## how big it is as it comes out, over its own size (u: 0 to 1): from next to nothing, a little too big, to its own
static func _grown(u: float) -> float: var v := u - 1.0; return maxf(TINY, 1.0 + 2.7 * v * v * v + 1.7 * v * v)

# ---- 1-3's duel: it looks on (1.107.0, the owner's: "응애도 지켜만 봄") ----
const EDGE := 10.7                 # how far from the ring's middle it keeps (the ring itself is DuelRing.ROUND)
const CLEAR := 3.4                 # nearer than this nobody who fights should come to it (m)
## its rifle away, its place at the ring's edge, to your left as it begins and well in sight
func _look_on() -> void:
	looks_on = true; rifle.visible = false; _seat = deg_to_rad(247.0); foot = _edge(_seat); pos = foot + Vector3(0, FOOT, 0); position = pos; yaw = atan2(-foot.x, -foot.z); rotation.y = yaw; _stuck = 0.0
static func _edge(a: float) -> Vector3: return DuelRing.kept(Vector3(sin(a), 0.0, cos(a)) * EDGE, 0.9)
## the first place along the edge, from the one it had, that is clear of the two who fight
func _free_seat() -> float:
	var b := game.duel.e if game.duel != null else null
	for i in 24:
		var a := _seat + PI / 12.0 * i; var q := _edge(a)
		if player.pos.distance_to(q) >= CLEAR + 1.4 and (b == null or not b.alive or b.pos.distance_to(q) >= CLEAR + 1.4): return wrapf(a, -PI, PI)
	return _seat
## asked to fight (T, or the pause menu): it says that it only watches; put away, that it is
func watches() -> void:
	if stowed: game.say_feed("응애는 수납 중입니다 · " + MENU + " 꺼냄"); return
	game.say_feed("응애는 지켜만 봅니다 · 둘만의 결투라 끼어들지 않습니다")
	if up: Snd.play("mite_chitter", 0.7, pos); _hop = 0.35
## where it looks: between the two of you
func _fight_at() -> Vector3:
	var b := game.duel.e if game.duel != null else null
	return player.pos if b == null else (player.pos + b.pos) * 0.5
## its place at the edge as the fight moves (it goes when one of you comes near it, or stands before the other), and what it makes of it
func _watching(dt: float) -> void:
	var d := game.duel; _scare = maxf(0.0, _scare - dt); _yay_t += dt
	if d == null: return
	var b := d.e; var mid := _fight_at(); var at := _edge(_seat); var near := player.pos.distance_to(at)
	if b != null and b.alive: near = minf(near, b.pos.distance_to(at))
	if near < CLEAR:   # (along the edge, away from the two of you: the first place clear of both)
		var way := 1.0 if wrapf(_seat - atan2(mid.x, mid.z), -PI, PI) >= 0.0 else -1.0
		for i in 12:
			var a := _seat + way * 0.26 * (i + 1); var q := _edge(a); var n := player.pos.distance_to(q)
			if b != null and b.alive: n = minf(n, b.pos.distance_to(q))
			if n >= CLEAR + 1.4: _seat = wrapf(a, -PI, PI); break
	var T: Dictionary = d.tally
	if not _told.is_empty():
		if int(T.parry) > int(_told.parry): _cheers(1.3)
		elif int(T.hurt) > int(_told.hurt) and player.hp > 0.0: _scare = 1.4; _hop = 0.0; if _yay_t > 1.5: _yay_t = 0.0; Snd.play("mite_chitter", 0.45, pos)
	_told = T.duplicate()
	if b != null and not b.alive and _yay_t < 90.0: _cheers(6.0); _yay_t = 100.0
func _cheers(sec: float) -> void:
	_cheer = sec; _hop = 0.35
	if _yay_t > 3.0: _yay_t = 0.0; Snd.play("mite_yay", 0.6, pos)

## the nearest it may fight within its reach and in its sight (the one it fights kept while it still can; 협동: the one you hit
## last, when it may and sees him)
func _pick() -> Enemies.Foe:
	var R2: float = SHOT.reach; var free := mode() == "free"; var eye := pos + Vector3(0, LEAP if _short() else 0.0, 0)
	var yours: Enemies.Foe = null if free else en.struck
	if yours != null and fair(yours) and eye.distance_to(aim_at(yours)) < R2 and Phys.line_of_sight(eye, aim_at(yours)): return _saw(yours)
	if target != null and fair(target) and eye.distance_to(aim_at(target)) < R2 and Phys.line_of_sight(eye, aim_at(target)): return _saw(target)
	var near: Array = []
	for e in en.list:
		if not fair(e): continue
		var d := eye.distance_to(aim_at(e))
		if d < R2: near.push_back([d, e])
	near.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for i in mini(6, near.size()):   # (the nearest six looked at: a wall in the way of each costs a look along the way)
		if Phys.line_of_sight(eye, aim_at(near[i][1])): return _saw(near[i][1])
	_sees = false
	if free and target != null and fair(target) and _lost_t < HUNT: return target   # (자율: out of its sight now, it goes after him a while)
	return null

## up on 2-1's deck, behind the top of its wall (1.102.0)
func _short() -> bool: return en.horde != null and foot.y > Rampart.DECK - 0.2 and foot.y < Rampart.TOP - 0.1 and foot.z < Rampart.DECK_Z
## whom it fights, in its sight now
func _saw(e: Enemies.Foe) -> Enemies.Foe:
	if e != target: _lost_t = 0.0
	_sees = true; return e

# ---- walking ----
## where it is going now (on the ground): 협동 its place by you (and a step aside when you are in its line); 자율 a spot RANGE
## from whom it fights (stepping aside now and then), or one ahead of you it scouts; never past LEASH of you
func _goal(dt: float) -> Vector3:
	if looks_on: return _edge(_seat)
	var P := player.pos; var f := Vector3(-sin(player.yaw), 0, -cos(player.yaw)); var r := Vector3(-f.z, 0, f.x)
	if mode() != "free":
		var g := P + r * SIDE - f * BACK
		if _side_t > 0.0: g += r * _side
		return g
	var g2: Vector3
	if target != null:
		var tp: Vector3 = target.pos; var away := Vector2(foot.x - tp.x, foot.z - tp.z); var l := away.length()
		var dv := away / maxf(l, 0.01); var want := clampf(l, RANGE.x, RANGE.y) if _sees else minf(l, RANGE.x)   # (out of its sight: nearer him)
		_strafe_t -= dt
		if _strafe_t <= 0.0:   # (a step aside now and then, only where it would still see him)
			_strafe_t = randf_range(1.6, 2.6); _strafe = randf_range(-3.0, 3.0)
			var to := Vector2(tp.x, tp.z) + dv * want + Vector2(-dv.y, dv.x) * _strafe
			if not Phys.line_of_sight(Vector3(to.x, foot.y + FOOT + (LEAP if _short() else 0.0), to.y), aim_at(target)): _strafe = 0.0
		var side := Vector2(-dv.y, dv.x) * (_strafe if _sees else 0.0); var at := Vector2(tp.x, tp.z) + dv * want + side
		g2 = Vector3(at.x, foot.y, at.y)
	else:
		_roam_t -= dt
		if not _roam.is_finite() or _roam_t <= 0.0 or Vector2(_roam.x - foot.x, _roam.z - foot.z).length() < NEAR * 2.0:
			_roam_t = randf_range(3.0, 5.0); _roam = P + f * randf_range(6.0, 14.0) + r * randf_range(-6.0, 6.0)
		g2 = _roam
	var off := Vector2(g2.x - P.x, g2.z - P.z)
	if off.length() > LEASH: off = off.normalized() * LEASH; g2 = Vector3(P.x + off.x, g2.y, P.z + off.y)
	return g2

func _walk(dt: float) -> void:
	var P := player.pos; var goal := _goal(dt); _leap = maxf(0.0, _leap - dt)
	if _short(): goal.z = Rampart.THICK + R + 0.04 if target != null and target.mob != null else maxf(goal.z, Rampart.THICK + R + 0.04)   # (up to the wall, when whom it fights is out there)
	var to := Vector2(goal.x - foot.x, goal.z - foot.z); var d := to.length()
	var sp := 0.0 if d < NEAR or _hello > 0.0 else lerpf(WALK, RUN, clampf((d - 5.0) / 5.0, 0.0, 1.0))
	if _burst > 0: sp *= 0.5   # (it slows as it fires)
	var dir := to / maxf(d, 0.001)
	if sp > 0.0 and _stuck > 0.4:   # (a wall in its way: round it, the way the enemies come to you, when it is going your way)
		var fd := Phys.flow_dir(foot.x, foot.z)
		if fd != Vector2.ZERO and fd.dot(Vector2(P.x - foot.x, P.z - foot.z)) > 0.0: dir = fd
	var you := Vector2(foot.x - P.x, foot.z - P.z); var yl := you.length()   # (never into you: pushed aside, round you)
	var push := Vector2.ZERO
	if yl < NEAR_YOU: push = (you / maxf(yl, 0.001) if yl > 0.01 else Vector2(cos(_t), sin(_t))) * (NEAR_YOU - yl) * 6.0
	var want := Vector2(dir.x * sp, dir.y * sp) + push
	vel = vel.lerp(Vector3(want.x, 0, want.y), 1.0 - exp(-12.0 * dt))
	var was := foot
	var res := Phys.move_xz(foot, vel.x * dt, vel.z * dt, R, TALL, 0.45); foot = res[0]
	var gy := Phys.ground_at(foot.x, foot.y, foot.z, R)
	foot.y = gy if foot.y <= gy + 0.02 else maxf(gy, foot.y - 9.0 * dt)   # (down a step it drops, quickly)
	var moved := Vector2(foot.x - was.x, foot.z - was.z).length()
	_stuck = _stuck + dt if (bool(res[1]) and sp > 0.0 and moved < sp * dt * 0.5) else maxf(0.0, _stuck - dt * 2.0)
	_away = _away + dt if absf(foot.y - P.y) > 2.2 else 0.0
	_ph += moved / STRIDE * PI; _amp = lerpf(_amp, clampf(moved / maxf(dt, 0.001) / WALK, 0.0, 1.0), 1.0 - exp(-10.0 * dt))
	_side_t = maxf(0.0, _side_t - dt)
	if not looks_on and (Vector2(foot.x - P.x, foot.z - P.z).length() > LOST or _stuck > STUCK or _away > 2.0) and not seen(): _home()
	pos = foot + Vector3(0, FOOT, 0); position = pos

## whether you can see it now (in your view, nothing in between)
func seen() -> bool:
	var cam: Camera3D = en.seer()
	if cam == null or not cam.is_inside_tree(): return false
	return cam.is_position_in_frustum(pos) and Phys.line_of_sight(cam.global_position, pos)

## back by you, where you do not see it (behind you first): a free spot on your floor, in your sight of the way. ahead: taken out
## (_out), before you, where you do: to your left, clear of the weapon in your hands (3인칭: to your right, clear of the hero), and
## where it could have walked from you (_way: you see through a cage's bars)
func _home(ahead := false) -> void:
	var P := player.pos; var f := Vector3(-sin(player.yaw), 0, -cos(player.yaw)); var r := Vector3(-f.z, 0, f.x)
	P.y = Phys.ground_at(P.x, P.y, P.z, Player.R)   # (in a jump, or flying: the floor under you)
	var eye := P + Vector3(0, 1.0, 0); var best := Vector3.INF; var l := -1.1 if en.seer() == en.cam else 1.1
	for w: Vector2 in ([Vector2(l, 3.2), Vector2(-l, 3.2), Vector2(0.0, 3.4), Vector2(l * 1.4, 2.0), Vector2(l * -1.4, 2.0)] if ahead else []) + [Vector2(0.6, -2.2), Vector2(-0.6, -2.2), Vector2(1.8, -1.6), Vector2(-1.8, -1.6), Vector2(2.2, 0.0), Vector2(-2.2, 0.0), Vector2(0.0, -1.2)]:
		var at := P + r * w.x + f * w.y
		var gy := Phys.ground_at(at.x, P.y + 0.5, at.z, R)
		if absf(gy - P.y) > 0.6 or Phys.collide_at(at.x, gy + 0.05, at.z, R, TALL) != null: continue
		var c := Vector3(at.x, gy + FOOT, at.z)
		if not Phys.line_of_sight(eye, c) or (ahead and not _way(P, at).is_finite()): continue
		best = Vector3(at.x, gy, at.z)
		if ahead or en.cam == null or not en.cam.is_inside_tree() or not en.seer().is_position_in_frustum(c): break   # (out of your view: there)
	if not best.is_finite(): best = _close(P, f if ahead else -f)
	foot = best; vel = Vector3.ZERO; _stuck = 0.0; _away = 0.0; _roam = Vector3.INF; homes += 0 if ahead else 1

## none of those is free (you behind cover with your back to a wall, or on a crate): close by you, the way nearest to d with room for
## it, else where you stand; never in a wall
static func _close(P: Vector3, d: Vector3) -> Vector3:
	for i in 12:
		var at := _way(P, P + d.rotated(Vector3.UP, PI / 6.0 * ((i + 1) / 2) * (1.0 if i % 2 == 0 else -1.0)) * 0.8)
		if at.is_finite() and P.y - at.y < 3.0: return at
	return P

## where its legs end, straight from a to b, up what they step onto and down what they drop from; INF: something is in their way
static func _way(a: Vector3, b: Vector3) -> Vector3:
	var p := a; var n := ceili(Vector2(b.x - a.x, b.z - a.z).length() / 0.3)   # (steps shorter than it is wide: over nothing thin)
	for i in n:
		var got := Phys.move_xz(p, (b.x - a.x) / n, (b.z - a.z) / n, R, TALL, 0.45); p = got[0]; p.y = Phys.ground_at(p.x, p.y + 0.5, p.z, R)
		if got[1]: return Vector3.INF
	return p

# ---- aiming and shooting ----
## it faces whom it fights (else the way it walks, else your way); its rifle rises or dips to him
func _face(dt: float) -> void:
	var wy := yaw
	if _hello > 0.0: wy = atan2(player.pos.x - pos.x, player.pos.z - pos.z); _pitch = DIP   # (just taken out)
	elif target != null:
		var c := aim_at(target); wy = atan2(c.x - pos.x, c.z - pos.z)
		var hd := Vector2(c.x - pos.x, c.z - pos.z).length(); _pitch = lerpf(_pitch, clampf(atan2(c.y - (pos.y - 0.05), hd), -0.9, 0.9), 1.0 - exp(-12.0 * dt))
	else:
		_pitch = lerpf(_pitch, 0.0, 1.0 - exp(-6.0 * dt))
		if looks_on: var w := _fight_at(); wy = atan2(w.x - pos.x, w.z - pos.z)   # (its face to the duel, wherever its legs go)
		elif Vector2(vel.x, vel.z).length() > 0.6: wy = atan2(vel.x, vel.z)
		else: wy = player.yaw + PI
	yaw = lerp_angle(yaw, wy, 1.0 - exp(-10.0 * dt)); rotation.y = yaw
	_aim_ok = target != null and _hello <= 0.0 and absf(angle_difference(yaw, wy)) < 0.25

## a burst when it has someone to fight in front of it and its rest is over; a bolt each SHOT.every through it; never with you
## in its line (it steps aside then: 협동 further to your right or left)
func _shoot(dt: float) -> void:
	if en.cry != null: dt *= en.cry.rate()   # (your cry of war: half as fast again, WarCry, 1.107.0)
	_cd -= dt
	if game.ended: _burst = 0; return
	if _burst > 0:
		_shot_t -= dt
		if _shot_t > 0.0: return
		if target == null or not fair(target) or not _sees or not clear(muzzle(), aim_at(target)): _burst = 0; _cd = 0.3; return
		_fire(target); _burst -= 1; _shot_t += float(SHOT.every)   # (the rest carried: one each 0.09 s, whatever the frame rate)
		if _burst == 0: _cd = randf_range(REST.x, REST.y); _shot_t = 0.0
		return
	if target == null or not _sees or not _aim_ok or _cd > 0.0: return
	if not clear(muzzle(), aim_at(target)):
		if _side_t <= 0.0: _side_t = 1.2; _side = 1.6 if randf() < 0.5 else -3.4   # (you in its way: a step aside)
		return
	if _leap <= 0.0 and _short() and not Phys.line_of_sight(pos, aim_at(target)): _leap = LEAP_T; _cd = LEAP_T * 0.28; return   # (up it hops, and fires at the top of it)
	_burst = BURST; _shot_t = 0.0; _shoot(0.0)

## where its bolts leave the rifle (just out of its muzzle)
func muzzle() -> Vector3: return rifle.global_transform * LaserArt.EXIT

## whether a bolt from a to b keeps clear of you (by 0.6 m)
func clear(a: Vector3, b: Vector3) -> bool:
	var ab := b - a; var l2 := maxf(ab.length_squared(), 1e-6)
	for h: float in [0.4, 1.0, 1.5]:
		var p := player.pos + Vector3(0, h, 0); var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		if (a + ab * t).distance_to(p) < 0.6: return false
	return true

## one bolt at e: it hits by its chance (hit_chance: the harm as yours, never a head's), else it goes by him and burns where it
## strikes behind; a wall come between since its last look takes it
func _fire(e: Enemies.Foe) -> void:
	var mz := muzzle(); var c := aim_at(e); var d := mz.distance_to(c); var dir := (c - mz) / maxf(d, 0.001)
	fired += 1; _since = 0.0; _kick = 1.0
	Snd.play("shot_laser", 0.45, mz)
	if Phys.raycast_static(mz, dir, maxf(0.0, d - 0.05)):   # (a wall come between since its last look: the bolt burns that)
		var wend := mz + dir * Phys.rh_t
		if fx: fx.burn(wend, Phys.rh_n, true, true); fx.laser_bolt(mz, wend)
		return
	var rr: float = float(roll.call()) if roll.is_valid() else randf()
	if rr < hit_chance(d):
		var at := c + Vector3(randf_range(-0.12, 0.12), randf_range(-0.15, 0.15), randf_range(-0.12, 0.12)) * e.scale
		landed += 1
		if fx: fx.laser_bolt(mz, at); fx.burn(at, -dir, false, true)
		Snd.play("laser_hit", 0.5, at)
		if en.calm(e) or e.toy or e.folk or e.caged: return   # (a calm beast, one behind bars: no harm done)
		if en.damage(e, float(SHOT.dmg), at, dir, false):
			felled += 1; _cheer = 0.9; _hop = 0.35
			if felled % 3 == 1: Snd.play("mite_yay", 0.5, pos)
		return
	# a miss: by him, to one side or over his head, out of his body, on to what it strikes
	var side := dir.cross(Vector3.UP); side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	var upv := side.cross(dir).normalized(); var a := randf_range(-PI * 0.15, PI * 1.15)   # (to a side or over: never into the ground at his feet)
	var off := (side * cos(a) + upv * absf(sin(a))) * (maxf(e.R, 0.3) * e.scale + randf_range(0.35, 1.0))
	var md := ((c + off) - mz).normalized(); var end := mz + md * 60.0
	if Phys.raycast_static(mz, md, 60.0):
		end = mz + md * Phys.rh_t
		if fx: fx.burn(end, Phys.rh_n, true, true)
	if fx: fx.laser_bolt(mz, end)

# ---- its look ----
## how it holds its rifle: its shoulders down at its front, its right hand on the grip, its left under the magazine
func _hold() -> void:
	var rx := rifle.transform
	var grip: Vector3 = rx * (LaserArt.G_O + Vector3(0, -0.005, 0)); var under: Vector3 = rx * (LaserArt.MAG_C + Vector3(0, -0.02, 0))
	_reach(M.arms[1], SHOULDER_R, grip); _reach(M.arms[0], SHOULDER_L, under)

## an arm from its shoulder to a point (in the model's frame): the arm along +x to its hand (ARM long), drawn out to reach
## (at most `most` times as long)
static func _reach(arm: Node3D, at: Vector3, to: Vector3, most := 1.8) -> void:
	var d := to - at; var l := maxf(d.length(), 0.05); var x := d / l
	var y0 := Vector3.UP if absf(x.y) < 0.95 else Vector3.FORWARD
	var z := x.cross(y0).normalized(); var y := z.cross(x)
	arm.transform = Transform3D(Basis(x * clampf(l / ARM, 0.8, most), y, z), at)

## its rifle where it holds it, risen or dipped to whom it fights, kicked back a little by each bolt; its flash and the light on
## its module (LaserArt.pose; its trigger, glass and cases too small to see at its size, not drawn)
func _pose_rifle() -> void:
	var kb := Vector3(0, 0.01, -0.06) * _kick
	rifle.transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, _pitch - 0.08 * _kick) * RIFLE_K, GRIP + kb)
	LaserArt.pose(rifle, -1.0, 30.0, 30.0, _since)
	for nm: String in TOO_SMALL: (rifle.get_node(nm) as Node3D).visible = false

## a moment of its look: its legs stepping (three and three), its body bobbing and swaying as it walks, a hop when it fells
## someone or its mind changes, a squash when it is hit, its face for how it is
func _animate(_dt: float) -> void:
	var g: Node3D = M.g
	for i in 6:
		var s := -1.0 if i < 3 else 1.0; var grp := ((i % 3) + (0 if s > 0.0 else 1)) % 2
		var ph := _ph + grp * PI; var leg: Node3D = M.legs[i]
		leg.rotation = Vector3(0, -s * 0.5 * _amp * sin(ph), s * 0.45 * _amp * maxf(0.0, cos(ph)))
	var hop := sin(PI * (1.0 - _hop / 0.35)) * 0.1 if _hop > 0.0 else 0.0
	var lk := 1.0 - _leap / LEAP_T; hop += LEAP * 4.0 * lk * (1.0 - lk)
	g.position = Vector3(0, -FOOT + absf(sin(_ph)) * 0.02 * _amp + hop, -0.025 * _kick)
	var sq := 1.0 - 0.18 * (_ouch / 0.25); g.scale = Vector3(SCALE / sqrt(sq), SCALE * sq, SCALE / sqrt(sq)) * (_grown(1.0 - _pop / POP) if _pop > 0.0 else 1.0)
	var mood := "happy" if (target == null or game.ended or _cheer > 0.0) else "angry"
	if (hp < HP * 0.3 or _scare > 0.0) and _cheer <= 0.0: mood = "beg"   # (its health low, or 1-3's blade through you: tears, its mouth wavering)
	if str(M.get("mood", "")) != mood: MiteArt.face(M, mood)
	if looks_on and _cheer > 0.0 and _hop <= 0.0: _hop = 0.35   # (up and down as long as it is glad)
	MiteArt.move(M, _t, "" if not looks_on else "cheer" if _cheer > 0.0 else "beg" if _scare > 0.0 else "")
	g.rotation = Vector3(0.12 * _amp, 0, sin(_ph) * 0.06 * _amp + (0.04 * sin(_t * 31.0) if mood == "beg" else 0.0))   # (it leans into its walk)
	if not looks_on: _hold()

## your cry of war (1.107.0, WarCry): it takes heart, and while that lasts its health comes back
func cheer() -> void:
	_cheer = 2.0; _hop = 0.35; Snd.play("mite_yay", 0.8, pos)
func mend(h: float) -> void:
	if not up or hp >= HP: return
	hp = minf(HP, hp + h); bar.visible = hp < HP; bar.set_frac(hp / HP)

# ---- what hurts it ----
## an enemy's round through its body (Proj), or what a blast leaves of its harm here
func hurt(dmg: float, _from: Vector3) -> void:
	if looks_on: return
	if not up or dmg <= 0.0 or game.ended: return
	hp = maxf(0.0, hp - dmg); bar.visible = true; bar.set_frac(hp / HP); bar.global_position = pos + Vector3(0, BAR_UP, 0); _ouch = 0.25
	if fx: fx.sparks(pos, 4, [0.95, 0.75, 0.5], 2.0)
	if _ouch_snd <= 0.0: _ouch_snd = 0.6; Snd.play("mite_chitter", 0.6, pos)
	if hp <= 0.0: _fell()

## whether something at p is in its body (an enemy's round on its way)
func takes(p: Vector3) -> bool: return up and p.distance_to(pos) < BODY

## a blast from the enemies' side at c: all of dmg within `full` m, less out to `radius` (down to `keep` of it there), nothing
## through a wall (each blast as it hurts you: Proj.blast, the mines' and the rockets' in Robots)
func blast(c: Vector3, radius: float, dmg: float, full := 0.0, keep := 0.0) -> void:
	if not up: return
	var d := c.distance_to(pos)
	if d >= radius or not Phys.line_of_sight(c, pos): return
	hurt(dmg if d <= full else dmg * (1.0 - (d - full) / maxf(0.001, radius - full) * (1.0 - keep)), c)

## a gunman or a robot about to fire a burst: at it instead of you? Now and then (roll under LURE), when it is the nearer of
## the two to him and he sees it
func lure(e: Enemies.Foe, roll_ := -1.0) -> bool:
	var gone := en.unseen()   # (바람걸음: whoever sees 응애 shoots at it, for he does not see you, 1.107.0)
	if looks_on or not up or game.ended or ((roll_ if roll_ >= 0.0 else randf()) >= LURE and not gone): return false
	var from := Vector3(e.pos.x, e.pos.y + (0.0 if e.fly else e.H * 0.8), e.pos.z)
	if not gone and from.distance_to(pos) >= from.distance_to(player.pos + Vector3(0, 1.2, 0)): return false
	return Phys.line_of_sight(from, pos)

# ---- fallen ----
func _fell() -> void:
	up = false; fell = true; _fall = 0.0; target = null; _burst = 0; bar.visible = false; MiteArt.face(M, "cry")
	Snd.play("mite_cry", 0.8, pos)
	game.say_feed("응애가 쓰러졌습니다 · 다음 싸움에서 다시 함께합니다")

## crying, it topples over and is gone in a puff of sparkles
func _down(dt: float) -> void:
	if _fall < 0.0: return
	_fall += dt
	var g: Node3D = M.g; g.rotation = Vector3(0, 0, -minf(1.4, _fall * 4.0)); g.position = Vector3(0, -FOOT + 0.1 * minf(1.0, _fall * 4.0), 0)
	MiteArt.move(M, _t, "")
	if _fall >= 1.1:
		_fall = -1.0; visible = false
		if fx: fx.sparks(pos, 30, [1.0, 0.85, 0.95], 4.0); fx.puff(pos, 3, 0.8, 0.6)
		Snd.play("mite_poof", 0.9, pos)

## spared just now in 4-3 (Mite's "join"): here at your side, cheering (수납 chosen before then too: it is put away from the next
## fight on)
func joined() -> void:
	if stowed: stowed = false; up = true; visible = true
	_cheer = 2.0; _hop = 0.35; _said = true; MiteArt.face(M, "happy"); Snd.play("mite_yay", 1.0, pos)
