class_name Duel
extends RefCounted
## Stage 1-3 (1.107.0, the owner's, C-ㅁ-9: "1-3 에 보스 스테이지로 하고 양손 광선검은 1-2에서 빼고1-3보스로 넣어. 보스가 정정당당하게
## 검으로 싸우자고해서 1-1에서얻은 광선검을 한손에 들고 싸운다. 주인공은 광선검밖에 못씀. 응애도 지켜만 봄."): the man with two light-sabers
## and you with the one you got in 1-1, alone in a ring. No gun, nothing thrown, nobody else.
##
## You: the fire button cuts (three cuts, one after the other, the third the hardest; held it goes on), the aim button holds
## your blade up before you (a guard: a tenth of a blow gets through, and it wears your guard down), and pressed just before a
## blow lands it throws his blades aside (받아치기: he reels, wide open). Jump is a quick step the way you walk, or back.
## He: walks round you with his two blades ready to cross, and then does one of four things, each told in time and for as long
## as it takes to answer it: two cuts, the right blade and the left; both blades at once with a leap; a rush past you; from
## half his health a whirl. Yellow can be held off with your blade, red can not: step out of it. After all but the first he
## has to find his feet again, and a cut then goes deepest.
## A cut at him while he walks he catches on his crossed blades: nothing of it reaches him, and yours is thrown back (튕김):
## for a moment you can neither cut nor guard nor step (1.121.0, C-ㅁ-14: the owner would have a cut at him while he guards cost
## you a delay and him nothing; till then a third of it got through and nothing befell you). One you begin further off than WARD
## and carry in to him at a run he never catches (C-ㅁ-16, the owner's: "멀리서 휘두르기 시작해 뛰어들며 벤 칼은 … 막지 못하게 해").
##
## It is made with the stage (Game.begin) and takes over what Guns would do with your buttons (Guns.update) and what Enemies
## would do with him (Enemies.update). His body is Duelist, your hand and blade SaberHand, what shows on the ground DuelMarks,
## on the screen DuelHud.

# ---- you ----
const CUTS := [   # each cut: when it lands, when the next may begin, its end (s after it began), and how hard
	{"at": 0.17, "next": 0.37, "end": 0.54, "dmg": 90.0}, {"at": 0.16, "next": 0.37, "end": 0.54, "dmg": 90.0}, {"at": 0.23, "next": 0.52, "end": 0.70, "dmg": 150.0}]
const REACH := 2.65; const WIDE := 0.87               # (from your middle to his, m; how far to the side of where you look, rad)
const GUARD := {"full": 100.0, "light": 25.0, "heavy": 60.0, "back": 22.0, "wait": 0.8, "leak": 0.1, "wide": 1.35, "broken": 0.9, "easy": 0.6, "won": 25.0}   # (easy: how much of light it costs in 이지모드; won: what a parry gives back)
const PARRY := 0.22; const PARRY_EASY := 0.32; const PARRY_GAP := 0.35   # (how long before a blow the guard may have come up to throw it back; how long it has to have been down before that)
const STEP := {"v": 13.0, "t": 0.22, "safe": 0.28, "wait": 0.55}
const EASY := {"hurt": 0.5, "cut": 1.3}               # (이지모드: how much of a blow of his is left, how much harder yours lands)
const DEEP := 1.5                                     # (a cut while he is open)
const BOUNCE := 0.7; const BOUNCE_EASY := 0.45        # (튕김, 1.121.0: a cut caught on his crossed blades: for so long you do nothing)
const BOUNCE_LAST := 0.15                             # (he begins nothing of his own while more of it than this is left: no blow of his lands before you can answer it)
# ---- him ----
const MOVES := {
	"twin": {"tell": 0.55, "gap": 0.45, "reach": 2.9, "wide": 1.05, "in": 0.95, "dmg": 170.0, "rest": 0.8, "red": false},
	"cross": {"tell": 0.95, "reach": 3.0, "wide": 0.95, "in": 2.5, "dmg": 300.0, "rest": 1.05, "red": true},
	"rush": {"tell": 0.85, "dash": 0.40, "wide": 0.95, "past": 3.2, "dmg": 300.0, "rest": 1.15, "red": true},
	"whirl": {"tell": 1.25, "spin": 1.05, "reach": 3.4, "dmg": 230.0, "rest": 1.25, "red": true},
}
const NEAR := 1.45                                    # (he steps no nearer to you than this)
# (how he goes about it, named for his page in the enemy book, BossPages; 1.111.0, C-ㅂ-16. Of two numbers: till HALF of his health, and from then on)
const HALF := 0.5
const TEMPER := {"walk": [2.3, 2.7], "stand": [3.7, 3.3], "cool": [[1.0, 1.8], [0.55, 1.2]], "quick": [1.0, 0.92]}   # (how fast he walks, how far off he stands, how long till his next thing, how much of a warning and a rest is left)
const EASY_HIM := {"cool": [1.4, 2.2], "tell": 1.3, "rest": 1.15}   # (이지모드: how long till his next thing before HALF; how much longer a warning, a rest)
const RUN := {"from": 6.2, "speed": 5.4}              # (further off than this he runs to you)
const NEARS := [4.0, 5.6, 8.5]                        # (up to here cuts, the leap or a whirl; up to here the leap or a rush; up to here now and then a rush)
const FAR := {"from": 9.0, "secs": 3.0, "to": 13.0}   # (kept so far off for so long he rushes, once within the last)
const WARD := {"near": 1.0, "wide": 1.4}               # (he crosses his blades before a cut begun up to so much further off than it reaches (m), as far to the side of where he looks as this (rad); before one begun further off he does not, though you bring it in to him)
const TIRED_OF := {"cuts": 3, "easy": 5, "quick": 0.82}   # (each time he has caught so many cuts he answers with two of his, told in so much of their time)
const REEL := 1.4                                     # (thrown back: how long he stands open)
const SAYS := {"start": "총은 내려놔라. 정정당당하게, 검으로 싸우자!", "half": "제법이군… 이제부터 진심이다!", "end": "훌륭한… 승부였다…", "again": "일어나라. 아직 끝나지 않았다."}
const STOP_K := 0.06                                  # (how fast time goes as blades meet)

var game: Game; var en: Enemies; var pl: Player; var guns: Guns; var fx: Fx
var e: Enemies.Foe = null; var el: Duelist = null; var marks: DuelMarks = null
var rng := RandomNumberGenerator.new()
var live := false                 # the fight is on (not while he speaks to you first)
var clock := 0.0; var stop := 0.0 # (stop: blades have just met: both of you as good as still for so long)

# you
var cut := -1; var cut_t := 0.0; var landed := false; var want := 0.0; var combo := 0; var idle := 9.0   # (which cut, how long since it began, whether it has landed; a press waiting; the next one's number; since the last one ended)
var guard := false; var up_t := 9.0; var down_t := 9.0; var meter := 100.0; var rest_t := 9.0; var broken := 0.0; var fresh := false   # (up_t, down_t: how long your blade has been up, or down; fresh: it may still throw a blow back)
var step_t := 9.0; var ask_step := 0.0; var step_way := Vector3.ZERO
var jolt := 0.0; var caught_t := 9.0; var parry_t := 9.0; var draw := 0.0   # (jolt: a blow on your blade, dying away; how much of your blade is out)
var bounced := 0.0; var bounce_for := BOUNCE; var off := 0   # (튕김: what is left of it and how long it is in all (s); which of the three cuts was thrown back)
var up := false                   # (your saber is in your hand, and you may use it)
var _my := Vector2.INF; var _turning := 0.0; var _was_up := false
# him
var mode := "wait"; var t := 0.0; var move := ""; var mt := 0.0; var bi := 0; var blows: Array = []; var lead0 := 0.0; var gap := 9.0; var way := Vector2(0, 1)
var v := Vector2.ZERO; var vel := Vector2.ZERO; var push := Vector2.ZERO; var sharp := 7.0; var room := -1.0; var hit_n := 0; var hit_at := -9.0
var seen := false                 # (your cut began where he heeds it, wards(): not from behind him, nor while he was open or busy with his own, nor from further off than WARD)
var shove := 0.0                  # (his blades pushed out against yours for so long as they catch it)
var begun := 0; var cool := 1.0; var side := 1.0; var side_t := 0.0; var far_t := 0.0; var guard_t := 0.0; var blocks := 0; var open := false; var rest_for := 0.0; var angry := false; var last := ["", ""]; var lane := Vector3.ZERO; var long_ := 0.0; var gone_ := 0.0; var spun := 0.0; var spin_to := 0.0
var mark := {}                    # what he is about to do, for the ground and the screen: {shape, at, yaw, r, w, u (0..1 of its time gone), left (s), red, me (it would reach you)}
var blow := ""                     # (which of his blows struck you last: the line on the sheet when you have fallen, Ui.DUEL_TIP)
var tally := {"parry": 0, "guard": 0, "step": 0, "hurt": 0, "cuts": 0, "caught": 0}   # (for the checks, and the result's words)

func _init(g: Game) -> void:
	game = g; en = g.enemies; pl = g.player; guns = g.guns; fx = g.fx; e = g.boss; e.duel = self; el = e.el as Duelist; e.alert = true; e.state = "engage"; e.los = true
	rng.seed = randi(); marks = DuelMarks.new(); en.add_child(marks); el.out = 0.0; el.hold_as("calm"); guns.duel = self
func clear() -> void:
	guns.duel = null
	if marks != null and is_instance_valid(marks): marks.queue_free()
	marks = null; e = null; el = null

func easy() -> bool: return Store.mode() == "easy"
## how fast time goes for the two of you: as good as still for a moment as blades meet
func slowed() -> float: return STOP_K if stop > 0.0 else 1.0
func fwd() -> Vector3: return Vector3(sin(e.yaw), 0.0, cos(e.yaw))
## which way you look, on the ground (from behind: at what is under the crosshair)
func look() -> Vector3:
	var f := -guns.cam.global_basis.z if guns.cam != null else Vector3(-sin(pl.yaw), 0.0, -cos(pl.yaw)); f.y = 0.0; return f.normalized() if f.length_squared() > 1e-4 else Vector3(-sin(pl.yaw), 0.0, -cos(pl.yaw))
## how far to the side of where you look he is (rad)
func off_look() -> float: return absf(look().signed_angle_to(Vector3(-way.x, 0.0, -way.y), Vector3.UP))
func his_chest() -> Vector3: return e.pos + Vector3(0.0, 1.32 * e.scale, 0.0)
## where the two blades meet
func between() -> Vector3: return pl.pos + Vector3(0.0, 1.28, 0.0) - Vector3(way.x, 0.0, way.y) * minf(gap * 0.45, 0.95)

## the words are said: his blades are lit, if he has not lit them as he said them (DuelOpen), and yours; it begins
func begin() -> void:
	if live: return
	live = true; mode = "stalk"; t = 0.0; cool = 1.4; el.hold_as(""); light(); mine = true; Snd.play("duel_on", 0.6, Snd.listener)
	if not told: told = true; _says("start", 4.4)   # (the opening was passed by before he had said it, or there was none)
## he lights his two
func light() -> void:
	if not _lit: _lit = true; Snd.play("duel_on", 0.8, e.pos)
func _says(k: String, sec: float) -> void: said = SAYS[k]; said_t = 0.0; said_for = sec
var said := ""; var said_t := 9.0; var said_for := 0.0   # (what he says, under his health: DuelHud.rows)
var told := false; var _lit := false; var mine := false   # (his blades are lit, or about to be; and yours)

# =====================================================================================================================
# you
# =====================================================================================================================
## the fire button (or V): a cut as soon as the last one lets you
func press() -> void: want = 0.24

## a key pressed in the fight (Main.press_key): V cuts too; what the others would do is not done here, and it says so. true: the
## key was the duel's
func key(k: int, drag := false) -> bool:
	match k:
		KEY_V: press(); return true
		KEY_T: if en.pal != null: en.pal.watches(); return true
		KEY_E: if drag: return false   # (Q and E turn you where the mouse can not be held)
		KEY_Q, KEY_B, KEY_J, KEY_N:   # (what stage 6 leaves you to use, for whoever has it: not here either, 1.107.0)
			if (drag and k == KEY_Q) or not (Law.has_active("wind") or Law.has_active("cry") or Law.has_active("whisper")): return false
		KEY_R, KEY_F, KEY_G, KEY_X, KEY_Z, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9: pass
		_: return false
	refuse(); return true
## a gun, a thing thrown, a ride: none of it here
func refuse() -> void:
	if Time.get_ticks_msec() - _no < 1500: return
	_no = Time.get_ticks_msec(); Snd.play("ui_error"); game.say_hint("이 결투에서는 광선검만 쓸 수 있습니다", 1.6)
var _no := -9999

## before your own step (Main._tick): jump is a step aside; the view helped on to him where a finger or an easy game asks for it
func before(dt: float) -> void:
	step_t += dt; ask_step = maxf(0.0, ask_step - dt)
	if pl.jump_buf > 0.0: pl.jump_buf = 0.0; ask_step = 0.2
	if pl.hp <= 0.0 or not live: return
	if ask_step > 0.0 and step_t >= float(STEP.wait) and not stuck() and not (cut >= 0 and cut_t < float(CUTS[cut].at)): _step()
	_help(dt)

func _step() -> void:
	ask_step = 0.0; step_t = 0.0; cut = -1; want = 0.0; combo = 0
	var f := pl.in_f; var s := pl.in_s
	if absf(f) + absf(s) < 0.15: f = -1.0; s = 0.0
	var d := (Vector3(-sin(pl.yaw), 0.0, -cos(pl.yaw)) * f + Vector3(cos(pl.yaw), 0.0, -sin(pl.yaw)) * s).normalized()
	step_way = d; pl.dash_v = d * float(STEP.v); pl.dash_t = float(STEP.t); Snd.play("swoosh", 0.8, Snd.listener); Snd.buzz(12)
	if fx != null: fx.puff(pl.pos + Vector3(0, 0.08, 0), 3, 0.5, 0.35)
## whether you can do nothing just now: your guard broken, or your blade thrown back from his
func stuck() -> bool: return broken > 0.0 or bounced > 0.0
## whether nothing reaches you just now
func safe() -> bool: return step_t < float(STEP.safe) or pl.invuln > 0.0

## the view turned on to him, softly, unless you turn it yourself: with a finger, a pad or in 이지모드 all the while; with a mouse a little, as a cut begins
func _help(dt: float) -> void:
	var now := Vector2(pl.yaw, pl.pitch)
	if _my != Vector2.INF and now.distance_to(_my) > 0.0015: _turning = 0.22
	_turning = maxf(0.0, _turning - dt)
	var k := 0.0
	if e.alive and gap < 13.0:
		if soft: k = 0.0 if _turning > 0.0 else 1.0
		if cut >= 0 and cut_t < 0.16 and off_look() < 0.6: k = maxf(k, 0.8)
	if k > 0.0:
		var to := his_chest() - Vector3(0.0, 0.10, 0.0); var a := Vector2.INF
		if guns.aim_at.is_valid(): a = guns.aim_at.call(to)
		if a == Vector2.INF: var d := to - (pl.pos + Vector3(0.0, pl.eye, 0.0)); a = Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
		var dy := wrapf(a.x - pl.yaw, -PI, PI); var dp := a.y - pl.pitch; var by := 1.0 - exp(-dt * (7.0 if cut >= 0 else 4.5) * k)
		pl.yaw += clampf(dy * by, -3.4 * dt, 3.4 * dt); pl.pitch = clampf(pl.pitch + clampf(dp * by * 0.7, -1.6 * dt, 1.6 * dt), -1.5, 1.5)
	_my = Vector2(pl.yaw, pl.pitch)
var soft := false   # (Main: a touch screen, a pad in your hands, or 이지모드)

## your blade, each frame in the place of Guns.update
func you(dt: float) -> void:
	up = pl.hp > 0.0 and not game.ended and live; var h := dt * slowed(); stop = maxf(0.0, stop - dt)
	want = maxf(0.0, want - dt); jolt *= exp(-dt * 9.0); caught_t += dt; parry_t += dt; broken = maxf(0.0, broken - h); bounced = maxf(0.0, bounced - h); draw = move_toward(draw, 1.0 if mine else 0.0, dt / 0.28)
	if guns.trigger_edge: guns.trigger_edge = false; press()
	if guns.trigger and want <= 0.0: want = 0.02
	# in 이지모드 it cuts by itself while he is in reach (as the guns fire by themselves there), not into a blow that is about to fall, nor
	# 1.121.0 into his crossed blades: it would only be thrown back
	if guns.auto_fire and up and want <= 0.0 and not guns.ads_held and gap < REACH - 0.15 and off_look() < 0.6 and not wards() and (mark.is_empty() or float(mark.left) > 0.5): want = 0.001   # (now, or not: he may have closed by the next frame)
	# the guard
	var g := up and guns.ads_held and not stuck() and step_t >= float(STEP.t) and not (cut >= 0 and cut_t < float(CUTS[cut].at) + 0.05)
	if g and not guard: fresh = down_t >= PARRY_GAP; up_t = 0.0; cut = -1; Snd.play("duel_up", 0.6, Snd.listener)
	if not g and guard: down_t = 0.0
	guard = g; up_t += h; down_t += h; rest_t += h
	if rest_t > float(GUARD.wait): meter = minf(float(GUARD.full), meter + float(GUARD.back) * (1.5 if easy() else 1.0) * (0.45 if guard else 1.0) * h)
	# the cuts
	if cut >= 0:
		cut_t += h; var C: Dictionary = CUTS[cut]
		if not landed and cut_t >= float(C.at): landed = true; _cut_lands(C)
		if cut_t >= float(C.end): cut = -1; idle = 0.0
	else: idle += h
	if idle > 0.45 and cut < 0: combo = 0
	if up and want > 0.0 and not guard and not stuck() and step_t >= float(STEP.t) * 0.8 and (cut < 0 or cut_t >= float(CUTS[cut].next)): _cut()
	# what your legs, your eyes and the camera take from it
	pl.move_mul = 0.45 if stuck() else 0.55 if guard else 0.7 if cut >= 0 and cut_t < 0.34 else 1.0
	pl.ads = 0.0; pl.ads_slow = 1.0; pl.sens_mul = 1.0; pl.no_sprint = guard or cut >= 0 or stuck(); guns.ads = 0.0; guns.trigger_edge = false
	if guns.cam: guns.cam.fov = guns.base_fov + pl.fov_kick

func _cut() -> void:
	cut = combo; combo = (combo + 1) % CUTS.size(); cut_t = 0.0; landed = false; want = 0.0; guns.shots += 1; tally.cuts += 1
	Snd.play("duel_swing", 0.5 if cut < 2 else 0.62, Snd.listener)
	if not e.alive: return
	if off_look() < 0.7 and gap > 1.75 and gap < REACH + 1.2:   # (a small step in to him)
		var d := -way; pl.vel.x += d.x * 5.2; pl.vel.z += d.y * 5.2
	seen = wards(); _sees_cut()

func _cut_lands(C: Dictionary) -> void:
	if not e.alive or gap > REACH + 0.25 or off_look() > WIDE: return
	if seen and (mode == "stalk" or mode == "talk"): _caught(); return   # (his crossed blades are in its way)
	var d := Vector3(-way.x, 0.0, -way.y); var at := his_chest() - d * 0.24 * e.scale + Vector3(0.0, [0.12, -0.05, 0.22][cut], 0.0); var dmg: float = float(C.dmg) * (float(EASY.cut) if easy() else 1.0)
	guns.hits += 1; en.cause = "saber"; en.yours = true
	var deep := open; var dead := en.damage(e, dmg * (DEEP if deep else 1.0), at, d, false); en.yours = false; stop = 0.075 if cut == 2 or deep else 0.045
	Snd.play("saber_hit", 1.0, e.pos); guns._say(guns.hitmark, [dead, deep]); pl.shake = maxf(pl.shake, 0.16 if cut == 2 else 0.11); Snd.buzz(30)
	if fx != null: fx.sparks(at, 16 if deep else 9, [1.0, 0.62, 0.35], 4.6); fx.glow(at, Vector3.ZERO, 0.12, 0.16, 0.42, Color(1.0, 0.45, 0.32, 0.85))
	if e != null and e.alive: el.sv[SaberArt.S_TURN] += [2.6, -2.6, 0.0][cut]; el.sv[SaberArt.S_BACK] -= [1.2, 1.2, 3.2][cut]
	if dead: _won()
	en.cause = ""
	if e != null and e.alive and not angry and e.hp <= e.max_hp * HALF and mode != "move": _talk()

## 튕김 1.121.0: his crossed blades catch your cut. Nothing of it reaches him: he stands as he stood and pushes it off; yours is
## thrown back the way it came, you with it half a step, and for a while you neither cut nor guard nor step. (No cross in the
## middle of the screen for it, nor a hit in the count of them: it was none.) What was pressed before is forgotten; what is
## pressed or held in the last of it is done as it ends
func _caught() -> void:
	tally.caught += 1; blocks += 1; off = cut; bounce_for = BOUNCE_EASY if easy() else BOUNCE; bounced = bounce_for; cut = -1; combo = 0; idle = 0.0; want = 0.0; jolt = 0.6; stop = 0.06
	_clash(between(), 1.0, "duel_thrown"); pl.shake = maxf(pl.shake, 0.15); pl.kick_v += Vector3(0.2, 0.0, [0.4, -0.4, 0.0][off]) * pl.calm_k; Snd.buzz(45); pl.vel.x += way.x * 3.2; pl.vel.z += way.y * 3.2
	guard_t = maxf(guard_t, bounced + 0.05); push -= way * 0.5; el.hold_as("shove"); shove = 0.17; el.sv[SaberArt.S_BACK] -= 0.6; el.flare = maxf(el.flare, 0.5)
	if not taught: taught = true; game.say_hint("막고 있을 때 베면 내 칼이 튕겨 납니다 · 공격이 끝난 틈에 베세요", 2.8)
var taught := false   # (said once in a duel, the first time)

## a blow of his at you: what comes of it ("miss", "parry", "guard", "hit")
func _at_you(dmg: float, red: bool) -> String:
	if pl.hp <= 0.0 or game.ended: return "miss"
	if safe(): tally.step += 1; return "miss"
	if pl.slip(e.pos): return "miss"
	var faced := off_look() < float(GUARD.wide); dmg *= e.dmg_mul * (float(EASY.hurt) if easy() else 1.0)
	if guard and faced and not red:
		if fresh and up_t <= (PARRY_EASY if easy() else PARRY): _parried(); return "parry"
		tally.guard += 1; fresh = false; caught_t = 0.0; jolt = 1.0; rest_t = 0.0; meter -= float(GUARD.light) * (float(GUARD.easy) if easy() else 1.0); stop = 0.05
		_clash(between(), 0.9); pl.shake = maxf(pl.shake, 0.2); Snd.buzz(35); pl.vel.x += way.x * 4.0; pl.vel.z += way.y * 4.0
		if meter <= 0.0: meter = 0.0; _broken()
		else: pl.hurt(dmg * float(GUARD.leak), e.pos, "guard", true)   # (no vest is worn out by it)
		return "guard"
	if guard and faced: meter = maxf(0.0, meter - float(GUARD.heavy)); rest_t = 0.0; jolt = 1.0; _broken()   # (what can not be held off goes through it)
	tally.hurt += 1; blow = "broken" if broken > 0.0 else move; pl.hurt(dmg, e.pos, "body", true); Snd.play("saber_hit", 1.0, e.pos); pl.vel.x += way.x * 6.0; pl.vel.z += way.y * 6.0
	if fx != null: fx.sparks(between(), 10, [0.55, 0.75, 1.0], 4.0)
	return "hit"

func _broken() -> void:
	broken = float(GUARD.broken); guard = false; down_t = 0.0; cut = -1; Snd.play("duel_break", 0.8, Snd.listener); game.say_hint("막기가 무너졌습니다", 1.2)

## thrown back: both his blades fly wide and he reels
func _parried() -> void:
	tally.parry += 1; fresh = false; parry_t = 0.0; jolt = 0.5; meter = minf(float(GUARD.full), meter + float(GUARD.won)); stop = 0.11; want = 0.0
	_clash(between(), 1.5, "duel_parry"); pl.shake = maxf(pl.shake, 0.24); pl.punch(-0.5); Snd.buzz(60); _reel(REEL)

## blades meet: a burst of white sparks and light, the crackle of it
func _clash(at: Vector3, k: float, snd := "duel_clash") -> void:
	Snd.play(snd, minf(0.95, 0.45 + 0.35 * k), at); marks.flash(at, k)
	if fx == null: return
	fx.sparks(at, roundi(14.0 * k) + 4, [1.0, 0.93, 0.86], 5.5 + 2.0 * k); fx.sparks(at, roundi(6.0 * k), [0.5, 0.7, 1.0], 4.0); fx.glow(at, Vector3.ZERO, 0.08 + 0.05 * k, 0.16 + 0.10 * k, 0.42 + 0.26 * k, Color(1.0, 0.95, 0.92, 0.9))

# =====================================================================================================================
# him
# =====================================================================================================================
## whether a cut of yours begun now would be caught: he walks round you with both blades free and has you before him, or has leapt
## back to speak, and you are near (WARD). In the middle of a thing of his, getting his breath after it or reeling he can not
func wards() -> bool: return _heeds() and gap <= REACH + float(WARD.near)
func _heeds() -> bool: return e != null and e.alive and pl.hp > 0.0 and (mode == "talk" or (mode == "stalk" and fwd().angle_to(Vector3(way.x, 0.0, way.y)) <= float(WARD.wide)))
## a cut of yours is on its way, and he had an eye on it as it began: on his feet he brings his blades up before him and holds them there
## till it has come. One begun behind him, while he was open or busy with his own, or further off than WARD, he does not catch, though he
## be round, or done with it, or you be right before him by the time it lands
func _sees_cut() -> void:
	if seen and mode == "stalk" and guard_t <= 0.0: guard_t = 0.6; el.hold_as("cross")

## his whole mind, each frame (Enemies.update): he is moved and turned here alone
func tick(dt: float) -> void:
	if e == null: return
	said_t += dt
	if marks != null: marks.step(dt, self)
	if not e.alive: mark = {}; return
	if not live: begin()   # (the fight's first moment: his words, if he said any, are over)
	var h := dt * slowed(); el.flow = slowed(); clock += h; t += h; mark = {}
	var to := Vector2(pl.pos.x - e.pos.x, pl.pos.z - e.pos.z); gap = to.length(); way = to / maxf(gap, 0.001); e.dist = gap
	el.out = move_toward(el.out, 1.0 if _lit else 0.0, dt / 0.34); el.flare = move_toward(el.flare, 0.0, dt * 1.2); el.yell = move_toward(el.yell, 0.0, dt * 1.4)
	shove = maxf(0.0, shove - h)
	if shove <= 0.0 and el.stance == "shove": el.hold_as("cross")
	if e.hold_t > 0.0:   # (a coin's burst, Enemies.coin_push: he stands off till it is over)
		e.hold_t = maxf(0.0, e.hold_t - dt); v = Vector2.ZERO
	else:
		match mode:
			"stalk": _stalk(h)
			"move": mt += h; call("_" + move, h)
			"rest": _rest(h)
			"reel": _reeling(h)
			"talk": _talking(h)
			_: v = Vector2.ZERO; _turn(2.0, h)
	_go(h)
	e.g.position = e.pos; e.g.rotation.y = e.yaw
	e.bar.visible = false   # (his health is along the top of the screen: DuelHud)

func _turn(rate: float, h: float) -> void: en._turn_toward(e, atan2(way.x, way.y), rate, h)
func _go(h: float) -> void:
	vel = vel.lerp(v, 1.0 - exp(-h * sharp)); var w := vel + push; push *= exp(-h * 6.5)
	if w.length_squared() < 1e-6: return
	var n := maxi(1, ceili(w.length() * h / 0.25))
	for i in n: en._ground_move(e, w.x, w.y, h / n)
	e.pos = DuelRing.kept(e.pos, 0.75)

func _rnd(a: float, b: float) -> float: return rng.randf_range(a, b)
func _calm(sec: float) -> void:
	mode = "stalk"; t = 0.0; move = ""; open = false; cool = sec; room = -1.0; e.ghost_t = 0.0; sharp = 7.0; el.glide = ""; el.hold_as("")

## walking round you, near enough to come in
func _stalk(h: float) -> void:
	cool -= h; side_t -= h; guard_t = maxf(0.0, guard_t - h); far_t = far_t + h if gap > float(FAR.from) else 0.0; sharp = 7.0
	if cut >= 0 and not landed: _sees_cut()
	if guard_t <= 0.0 and el.stance == "cross": el.hold_as("")
	var best: float = TEMPER.stand[int(angry)]; var runs := gap > float(RUN.from); el.aim = move_toward(el.aim, 0.0 if runs else 1.0, h * 5.0)
	if side_t <= 0.0 or DuelRing.kept(e.pos + Vector3(way.y, 0.0, -way.x) * side * 1.2, 1.2) != e.pos + Vector3(way.y, 0.0, -way.x) * side * 1.2 and side_t < 0.8: side = -side; side_t = _rnd(1.3, 2.9)
	var f := clampf((gap - best) * 1.3, -1.0, 1.0); var sp: float = RUN.speed if runs else TEMPER.walk[int(angry)]
	v = way * f * sp + Vector2(way.y, -way.x) * side * sp * 0.75 * (0.25 if runs else 1.0 - absf(f) * 0.5)
	if guard_t > 0.0: v *= 0.25
	_turn(6.0, h)
	if bounced > BOUNCE_LAST or pl.hp <= 0.0 or game.ended: return   # (your blade is thrown back: his next thing begins only as that ends, so that you can answer it as ever)
	if blocks >= int(TIRED_OF.easy if easy() else TIRED_OF.cuts) and bounced > 0.0: blocks = 0; _begin("twin", true); return
	if cool > 0.0 or (guard_t > 0.0 and bounced <= 0.0): return   # (a cut of yours is on its way to his blades)
	var nm := _choose()
	if nm != "": _begin(nm)

func _choose() -> String:
	var L: Array
	if begun < 2: return "twin" if gap <= float(NEARS[0]) else ""   # (the first two are what your blade can hold off: that is learnt first)
	if far_t > float(FAR.secs) and gap < float(FAR.to): return "rush"
	if gap <= float(NEARS[0]): L = [["twin", 5.0], ["cross", 3.0], ["whirl", 3.5 if angry else 0.0]]
	elif gap <= float(NEARS[1]): L = [["cross", 4.0], ["rush", 2.5]]
	elif gap <= float(NEARS[2]): L = [["rush", 4.0]] if rng.randf() < 0.03 else []
	else: L = []
	L = L.filter(func(q: Array) -> bool: return float(q[1]) > 0.0 and not (last[0] == q[0] and last[1] == q[0]))
	var sum := 0.0
	for q: Array in L: sum += float(q[1])
	var x := rng.randf() * sum
	for q: Array in L:
		x -= float(q[1])
		if x <= 0.0: return q[0]
	return ""

## how much longer a warning is than its number says
func slow() -> float: return (float(EASY_HIM.tell) if easy() else 1.0) * float(TEMPER.quick[int(angry)])

func _begin(nm: String, quick := false) -> void:
	var M: Dictionary = MOVES[nm]; begun += 1; last = [nm, last[0]]; mode = "move"; move = nm; t = 0.0; mt = 0.0; bi = 0; room = -1.0; open = false; hit_at = -9.0; hit_n = 0; guard_t = 0.0; blows = []; el.leave(); el.glide = ""; el.even = false
	var w: float = float(M.tell) * slow() * (float(TIRED_OF.quick) if quick else 1.0); lead0 = w
	match nm:
		"twin":
			var g2: float = float(M.gap) * (1.15 if easy() else 1.0); blows = [[w, 0, "kesa"], [w + g2, 1, "kesa"]]
			if angry and not quick: blows.push_back([w + g2 * 2.0 + 0.08, 0, "flatL"])
			el.hold_as("")
			for b: Array in blows: el.strike(b[1], b[0], b[2])
			Snd.play("duel_tell", 1.3, e.pos)
		"cross": blows = [[w, 2, "kesa"]]; el.hold_as(""); el.strike(2, w, "kesa"); Snd.play("duel_tell_red", 1.3, e.pos)
		"rush": el.hold_as("coil"); Snd.play("duel_tell_red", 1.3, e.pos)
		"whirl": el.hold_as("wind"); Snd.play("duel_tell_red", 1.3, e.pos)

func _fan(M: Dictionary, on: float, left: float, total: float) -> void:
	var o := e.pos + fwd() * on; var d := Vector2(pl.pos.x - o.x, pl.pos.z - o.z); var a := absf(wrapf(atan2(d.x, d.y) - e.yaw, -PI, PI))
	mark = {"shape": "fan", "at": o, "yaw": e.yaw, "r": float(M.reach), "w": float(M.wide), "u": clampf(1.0 - left / maxf(total, 0.01), 0.0, 1.0), "left": maxf(left, 0.0), "red": bool(M.red), "me": d.length() < float(M.reach) + 0.15 and (a < float(M.wide) + 0.1 or d.length() < 0.8)}

## two cuts, or three: a step in with each
func _twin(h: float) -> void: _cutting(h, 4.6, 0.20)
## both blades at once out of a leap
func _cross(h: float) -> void: _cutting(h, 3.6, 0.24)
func _cutting(h: float, rate: float, in_t: float) -> void:
	var M: Dictionary = MOVES[move]; var b: Array = blows[bi]; var left: float = float(b[0]) - mt; var from: float = 0.0 if bi == 0 else float(blows[bi - 1][0])
	if left > 0.13: _turn(rate, h)
	el.flare = maxf(el.flare, 0.55 * smoothstep(0.0, 0.4, mt))
	if left < in_t:
		if room < 0.0: room = clampf(gap - NEAR, 0.0, float(M["in"])); v = Vector2(sin(e.yaw), cos(e.yaw)) * room / in_t; sharp = 60.0; Snd.play("saber_swing", 1.0, e.pos); el.glide = "dash" if move == "cross" and room > 1.2 else ""
	else: v = way * clampf((gap - 2.6) * 0.8, -0.5, 1.2); sharp = 8.0
	_fan(M, clampf(gap - NEAR, 0.0, float(M["in"])) if room < 0.0 else maxf(0.0, room * left / in_t), left, float(b[0]) - from)
	if left > 0.0: return
	el.glide = "land" if el.glide == "dash" else ""; room = -1.0; v = Vector2.ZERO; sharp = 18.0
	if bool(mark.me): _landed(_at_you(float(M.dmg), bool(M.red)))
	if mode != "move": return   # (thrown back)
	bi += 1
	if move == "cross": _ground_hit(e.pos + fwd() * 1.5)
	if bi >= blows.size(): _to_rest(float(M.rest), move == "cross")

func _landed(_what: String) -> void: pass

## how much of its way a rush has made, u of its time gone (0..1): off the mark in a tenth of a second, not at once, then slower
## and slower to a stop; and the other way round, when it is so far
const OFF := 0.24; const EASE := 1.8; const ROOM := OFF * 0.5 + (1.0 - OFF) / EASE
static func gone_by(u: float) -> float: return u * u / (2.0 * OFF * ROOM) if u < OFF else (OFF * 0.5 + (1.0 - OFF) / EASE * (1.0 - pow(maxf(0.0, 1.0 - u) / (1.0 - OFF), EASE))) / ROOM
static func when_gone(s: float) -> float: return sqrt(2.0 * OFF * ROOM * s) if s * ROOM < OFF * 0.5 else 1.0 - (1.0 - OFF) * pow(maxf(0.0, 1.0 - (s * ROOM - OFF * 0.5) * EASE / (1.0 - OFF)), 1.0 / EASE)
## a rush past you, both blades out behind him and brought together as he goes by
func _rush(h: float) -> void:
	var M: Dictionary = MOVES.rush; var tell := lead0; var T: float = M.dash
	if mt < tell:
		if mt < tell - 0.2: _turn(4.0, h)
		var f := fwd(); var end := DuelRing.kept(e.pos + f * clampf(gap + float(M.past), 6.0, 10.0), 1.1); long_ = maxf(2.0, (end - e.pos).dot(f)); lane = e.pos; gone_ = 0.0
		v = Vector2(f.x, f.z) * -0.35; sharp = 6.0; el.flare = maxf(el.flare, 0.9 * smoothstep(0.0, 0.6, mt / tell))
		var d := pl.pos - e.pos; mark = {"shape": "lane", "at": e.pos, "yaw": e.yaw, "r": long_ + 0.6, "w": float(M.wide), "u": mt / tell, "left": tell - mt, "red": true, "me": absf(d.dot(Vector3(f.z, 0.0, -f.x))) < float(M.wide) + 0.3 and d.dot(f) > -0.4 and d.dot(f) < long_ + 0.8}
		return
	var u := clampf((mt - tell) / T, 0.0, 1.0); var s := long_ * gone_by(u); var f := fwd()
	if el.glide != "dash" and u < 0.75:
		el.glide = "dash"; el.even = true; el.hold_as("dash"); e.ghost_t = 1.0; Snd.play("duel_dash", 0.8, e.pos); var on := clampf((gap - 0.7) / long_, 0.05, 0.9); el.strike(2, maxf(0.06, T * when_gone(on)), "flatL")
	var was := e.pos; var by := s - gone_; gone_ = s; v = Vector2.ZERO; vel = Vector2.ZERO; push = Vector2.ZERO; var n := maxi(1, ceili(by / 0.25))
	for i in n: en._ground_move(e, f.x * by / (h * n) if h > 0.0 else 0.0, f.z * by / (h * n) if h > 0.0 else 0.0, h)
	e.pos = DuelRing.kept(e.pos, 0.75)
	if fx != null and rng.randf() < h * 60.0: fx.puff(e.pos + Vector3(0.0, 0.1, 0.0), 1, 0.45, 0.5)
	if hit_n == 0:
		var p := Geometry3D.get_closest_point_to_segment(pl.pos, was, e.pos)
		if Vector2(p.x - pl.pos.x, p.z - pl.pos.z).length() < float(M.wide) + 0.12: hit_n = 1; _at_you(float(M.dmg), true)
	if u >= 0.75 and el.glide == "dash": el.glide = "slide"; el.hold_as("")
	if u >= 1.0: e.ghost_t = 0.0; _to_rest(float(M.rest), true)

## round and round with both blades out
func _whirl(h: float) -> void:
	var M: Dictionary = MOVES.whirl; var tell := lead0; var T: float = M.spin; var r: float = M.reach
	if mt < tell:
		if mt < tell - 0.25: _turn(3.0, h)
		v = way * clampf((gap - 2.0) * 0.8, 0.0, 1.4) * (1.0 if mt < tell - 0.35 else 0.0); sharp = 6.0; el.flare = maxf(el.flare, 0.9 * smoothstep(0.0, 0.7, mt / tell)); spun = e.yaw; spin_to = TAU * 2.0 + wrapf(atan2(way.x, way.y) - e.yaw, 0.0, TAU)
		mark = {"shape": "ring", "at": e.pos, "yaw": 0.0, "r": r, "w": 0.0, "u": mt / tell, "left": tell - mt, "red": true, "me": gap < r + 0.2}
		return
	if el.glide != "spin": el.glide = "spin"; el.hold_as("whirl"); Snd.play("duel_whirl", 0.9, e.pos)
	var u := clampf((mt - tell) / T, 0.0, 1.0); var x := u * u / (u + 0.06) * 1.06; e.yaw = spun + spin_to * (1.5 * x - 0.5 * x * x * x); v = Vector2.ZERO; sharp = 14.0
	mark = {"shape": "ring", "at": e.pos, "yaw": 0.0, "r": r, "w": 0.0, "u": 1.0, "left": 0.0, "red": true, "me": gap < r + 0.2}
	if u > 0.04 and u < 0.92 and gap < r + 0.1 and mt - hit_at > 0.5 and not safe() and hit_n < 2: hit_at = mt; hit_n += 1; _at_you(float(M.dmg), true)
	if u >= 1.0: e.yaw = wrapf(e.yaw, -PI, PI); el.glide = ""; _to_rest(float(M.rest), true)

func _ground_hit(at: Vector3) -> void:
	Snd.play("duel_slam", 0.7, at); pl.shake = maxf(pl.shake, clampf(0.22 - gap * 0.02, 0.05, 0.2))
	if fx != null: fx.sparks(at + Vector3(0, 0.12, 0), 14, [0.6, 0.8, 1.0], 4.5); fx.puff(at, 3, 0.55, 0.5)

func _to_rest(sec: float, open_: bool) -> void:
	mode = "rest"; t = 0.0; rest_for = sec * (float(EASY_HIM.rest) if easy() else 1.0) * float(TEMPER.quick[int(angry)]); open = open_; v = Vector2.ZERO; sharp = 18.0 if el.glide == "land" else 9.0; el.even = false; _slid = el.glide != ""
var _slid := false   # (he comes to a stop on his feet as they are, and only then steps up out of it)
func _rest(h: float) -> void:
	v = Vector2.ZERO
	if _slid and t > 0.12 and (t > 0.45 or el.vel.length() < 0.7): _slid = false; el.glide = ""
	if open and t > 0.16 and not el.cut[0].on and not el.cut[1].on: el.hold_as("tired")
	if move != "rush" or t > rest_for * 0.55: _turn(3.2, h)
	if t >= rest_for: _after()
func _after() -> void:
	if not angry and e.hp <= e.max_hp * HALF: _talk(); return
	var C: Array = EASY_HIM.cool if easy() and not angry else TEMPER.cool[int(angry)]; _calm(_rnd(C[0], C[1]))

func _reel(sec: float) -> void:
	mode = "reel"; t = 0.0; rest_for = sec; open = true; room = -1.0; el.leave(); el.glide = ""; el.hold_as("open"); push = -way * 4.2; v = Vector2.ZERO; sharp = 12.0; e.ghost_t = 0.0; el.ouch = 0.7; el.sv[SaberArt.S_BACK] -= 3.0; el.sv[SaberArt.S_KNEES] += 0.8
func _reeling(h: float) -> void:
	v = Vector2.ZERO
	if t > 0.5: el.hold_as("tired")
	if t > rest_for * 0.6: _turn(2.5, h)
	if t >= rest_for: _after()

## at half his health: a leap back, his blades thrown wide, a word; from then on he is quicker and whirls
func _talk() -> void:
	mode = "talk"; t = 0.0; angry = true; open = false; room = -1.0; el.leave(); el.hold_as("cross"); el.glide = "back"; push = -way * 11.0; v = Vector2.ZERO; e.ghost_t = 0.0; guard_t = 9.0
	_says("half", 2.6)
func _talking(h: float) -> void:
	v = Vector2.ZERO; _turn(5.0, h)
	if t > 0.42 and el.glide != "": el.glide = ""; el.hold_as("flare"); el.flare = 1.4; el.yell = 1.0; Snd.play("duel_on", 0.8, e.pos); pl.shake = maxf(pl.shake, 0.12); marks.flash(e.pos + Vector3(0, 1.3, 0), 1.2, true)
	if t < 1.3: el.yell = maxf(el.yell, 0.8)
	if t >= 1.55: guard_t = 0.0; _calm(0.35)

## his chest: to his side, as you see him, and within the ring
func chest_spot() -> Vector3:
	var a := e.pos + Vector3(way.y, 0.0, -way.x) * 2.3; var b := e.pos - Vector3(way.y, 0.0, -way.x) * 2.3; var p := DuelRing.kept(a if a.length() < b.length() else b, 1.2)
	return Vector3(p.x, e.pos.y, p.z)

func _won() -> void:
	mark = {}; stop = 0.22; el.flow = 1.0; el.leave(); pl.punch(-1.0)
	_says("end", 3.4)

## up again with a coin (Game.revive): he has stood back and lets you find your feet
func again() -> void:
	cut = -1; guard = false; meter = float(GUARD.full); broken = 0.0; bounced = 0.0; want = 0.0; ask_step = 0.0; stop = 0.0; step_t = 9.0; _my = Vector2.INF
	if e == null or not e.alive: return
	el.leave(); el.glide = ""; e.hold_t = 0.0; e.ghost_t = 0.0; _calm(2.0); push = -way * 9.0; blocks = 0
	_says("again", 2.4)
