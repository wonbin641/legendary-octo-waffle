class_name Whisper
extends Node3D
## 악마의 속삭임: 關係逆轉, the active skill that stage 6 finished as the demon leaves the 주인공 ((다음 버전), Law.REWARD.demon). The owner's,
## C-ㄷ-8, of which they are choosing between the ways, "밸런스때문에 고민중": "하나는 악마가 5초간 360도 구를만들어 자신을 감싸는 배리어를 만들고
## 자신에게 오는 모든 투사체들을 쏜 물체에게로 돌려주는거야. 두번째 방식은 스킬을 쓴 순간 전 맵에 있는 모든 투사체들이 다시 자신을 발사한 존재에게
## 돌아가서 데미지를 주는거임. 두 방식 각각 토글식으로 만들어봐"; and a third since C-ㄷ-10: "액티브의 두방식은 그대로 놔두고,하나더 추가해봐. 시간정지.
## 모든 적의 투사체를 멈춘다. 5초간. 그때 적이 발사해도 1m를 못가고 멈춤. 쿨타임은 30초". All three are here, one of them on at a time (way:
## Store.settings.whisper, "ball", "all" or "stop"; the settings, the pause menu, J in the fight):
## - "ball": for 5 s a ball of 2 m stands round you, whichever way you turn, and whatever flies at you goes back from it to whoever
##   shot it (sweep). What bursts is caught before its blast can reach you. A blow, a fire, a blast that went off elsewhere and
##   whatever else does not fly come through; your own shots go out through it as ever;
## - "all": the moment you say it everything that flies, anywhere on the map, stands still, and as the wave from you passes it goes
##   back to whoever sent it: theirs to them, your side's to your side, your own rocket to you (the owner's words: 모든, 전 맵). As often
##   as you like since C-ㄷ-12 ("방식2 적에게 되돌리는걸 쿨타임을 아에 없애"): it waits for nothing, not for the other two's time either;
## - "stop", 時間停止: for 5 s everything of theirs that flies, anywhere on the map, hangs where it is, and what they fire meanwhile comes
##   to rest within a metre of the muzzle (still). What hangs harms no one, burns no fuse, finds nobody; then it all goes on as it was
##   going. They themselves do not stop, nor does anything of yours or your side's.
## What goes back (turned) is out of the lists it flew in and is Whisper's: it finds its shooter wherever he has gone, through walls
## too, no slower than OUT, and does him what it would have done you (yours, as a shot of yours: Enemies.yours), a thing that
## bursts to those by him as well. If he has fallen meanwhile it goes to where he stood, and is gone.
## What flies (in the air: _gather): everything in Proj.list, the drone bees' arrows, 응애's spikes and stars (and its rifle's bolts
## meet the ball: ray), what 2-2's giant throws, the kitchen's and the living room's toys' shots, the rush's foam missiles, the
## freeze's soda cans. A sword, a flame, a jet of water, a charge do not. Each of these stays in its own list while time is stopped: where
## it would have moved it asks here first (halts, still).
## Held by Enemies (whisper): made by Game.begin, gone with the fight.

const OUT := 26.0            # none goes back slower than this (m/s)
const FASTER := 1.3          # ...and how much faster than it came
const HALT := 0.3            # ("all": they stand still this long at least, then till the wave has come)
const WAVE_V := 260.0        # how fast the wave goes (m/s)
const TURN_T := 0.28         # how long a shot takes to come right round to its shooter
const LONGEST := 7.0         # (one that has not found him by then is let go)
const MAX := 520
const AGAIN := 8.0           # ("all", said again this soon after the last: a quiet one, _say_all)
const TELL := 3.0            # ...and what those have turned is told together, once in so long
const SND := 0.055           # (a shotgun's balls are turned with one sound)
const VIOLET := [0.78, 0.45, 1.0]
const WAYS := {"ball": ["방식 1", "구체 배리어"], "all": ["방식 2", "전체 되돌리기"], "stop": ["방식 3", "시간정지"]}
const REST := 11.0           # (시간정지: how fast one just fired comes to rest: most of its way in a fifth of a second)
const CLEAR := 0.62          # ...and how near your body's middle line it may come to rest (m)

var game: Game; var en: Enemies; var you: Player; var fx: Fx; var art: WhisperArt
var on := false                     # the ball is up, or time stands still
var what := "ball"                  # which of the two (the way as it was used: another may be picked in the pause menu meanwhile)
var left := 0.0                     # how long yet
var cd := 0.0                       # then: how long till it is ready again ("ball" and "stop"; "all" has no such time)
var turned: Array = []              # what is on its way back
var n := 0                          # how many this use has turned
var since := 99.0                   # how long ago its letters were said (on the glass: Hud)
var used := 0; var total := 0; var dealt := 0.0; var fell := 0   # (for the checks and the bots: uses, shots turned, the health they took, whom they felled)
var hung: Array = []                # (시간정지) 응애's rifle's bolts, hanging where they were fired: [whose, where from, which way, where]
var _held: Array = []               # ...and all that hangs as this step left it: [where, which way it goes] (to be drawn)
var _up := 0.0; var _snd_t := 0.0; var _whole := 1.0
var _ago := 99.0; var _tell := 0.0; var _sum := 0   # ("all": how long since it was last said, till the news may tell of it again, how many they have not told of)

static func K() -> Dictionary: return Law.REWARD.demon.active
static func joins(g: Game) -> bool: return g.rm == null and Law.has_active("whisper")
static func make(g: Game) -> Whisper:
	var w := Whisper.new(); w.name = "Whisper"; w.game = g; w.en = g.enemies; w.you = g.player; w.fx = g.fx
	g.enemies.add_child(w); w.art = WhisperArt.new(); w.add_child(w.art); return w

## which of the three it is now, one of them taken, and the next one's turn (J: not while one is at work)
static func way() -> String: var w := str(Store.settings.get("whisper", "ball")); return w if WAYS.has(w) else "ball"
static func pick(w: String) -> void: Store.settings.whisper = w if WAYS.has(w) else "ball"; Store.persist_settings()
static func way_line(w := "") -> String: var q: Array = WAYS[w if w != "" else way()]; return "%s · %s" % [q[0], q[1]]
## a way in words (the settings, the pause menu)
static func note(w := "") -> String:
	match w if w != "" else way():
		"all": return "방식 2: 쓰는 순간 전 맵에 떠 있는 투사체가 모두 쏜 이에게 돌아가 피해를 줍니다 (내가 쏜 것과 아군이 쏜 것도) · 쿨타임 없음"
		"stop": return "방식 3: %d초 동안 적의 투사체가 모두 그 자리에 멈추고, 그동안 쏜 것도 1 m를 못 가고 멈춥니다. 끝나면 다시 날아갑니다 · 쿨타임 %d초" % [roundi(float(K().stop_t)), roundi(float(K().stop_cd))]
	return "방식 1: %d초 동안 구체가 온몸을 감싸고, 날아오는 투사체를 쏜 적에게 돌려보냅니다 · 쿨타임 %d초" % [roundi(float(K().t)), roundi(float(K().cd))]
func other() -> bool:
	if on: game.say_hint("악마의 속삭임 · 끝난 뒤에 바꿀 수 있습니다", 1.0); return false
	var ws := WAYS.keys(); pick(ws[(ws.find(way()) + 1) % ws.size()]); Snd.play("wh_beat", 0.6); game.say_feed("악마의 속삭임 " + way_line()); return true

## the ball is up; time stands still (for theirs)
func balled() -> bool: return on and what == "ball"
func halts() -> bool: return on and what == "stop"
## how it is called while it is at work, and the four letters that say it
func called() -> String: return "시간정지" if halts() else "악마의 속삭임"
func letters() -> String: return WhisperArt.STILL if what == "stop" else WhisperArt.LETTERS

func ready() -> bool: return not on and (cd <= 0.0 or way() == "all")
func says() -> String: return "준비" if ready() else ("%d초" % ceili(left) if on else WindWalk.clock(cd))
func share() -> float: return left / float(K().stop_t if what == "stop" else K().t) if on else (1.0 if ready() else 1.0 - cd / maxf(_whole, 0.01))
func how() -> String: return str(game.skill_how.call("whisper")) if game.skill_how.is_valid() else "Q 키로"

# ---------------- using it ----------------
func press() -> bool:
	if game.ended or you.hp <= 0.0 or you.out or you.held or you.stun_t > 0.0 or you.toss_on or (you.chute and not (en.wings != null and en.wings.drop)): return false
	if on: game.say_hint("%s · %d초 남음" % [called(), ceili(left)], 1.0); return false
	if not ready(): game.say_hint("악마의 속삭임 · %s 뒤에 다시 쓸 수 있습니다" % WindWalk.clock(cd), 1.0); Snd.play("empty", 0.5); return false
	if way() == "all" and not _flies():   # (nothing to say it to; pressed on and on in a fight it only clicks: the words would stand there all the while)
		if _ago > 1.5: game.say_hint("지금 날아다니는 투사체가 없습니다", 1.2)
		Snd.play("empty", 0.5 if _ago > 1.5 else 0.25); return false
	n = 0; used += 1; what = way()
	if what == "all": _say_all(); return true
	since = 0.0; you.punch(0.3); Snd.buzz(160)
	if what == "stop": _say_stop()
	else: on = true; left = float(K().t); _up = 0.0; Snd.play("wh_ball", 1.0); game.say_feed("악마의 속삭임: 關係逆轉 · %d초 동안 돌려보냅니다" % roundi(left))
	return true

## 방식 2, as often as it is pressed: all that flies as it is said, and not what is on its way back already. The four letters, the wave's whole
## light, the shake and the long sound are the first one's; pressed again within AGAIN they would only be in your way, and the light would
## flash at you: a faint wave and a short sound, and the news tell of those together (update)
func _say_all() -> void:
	var first := _ago > AGAIN; _ago = 0.0; n = _gather(true, 0.0); art.wave_from(_mid(), 1.0 if first else 0.35)
	if not first: _sum += n; Snd.play("wh_turn", 0.8); Snd.buzz(30); return
	since = 0.0; you.punch(0.3); Snd.buzz(160); Snd.play("wh_all", 1.0); you.shake = maxf(you.shake, 0.35); _sum = 0; _tell = TELL
	game.say_feed("악마의 속삭임: 關係逆轉 · %d개를 돌려보냅니다" % n)

## 시간정지: from this moment (and all that is in the air already stands at once, however fast)
func _say_stop() -> void:
	on = true; left = float(K().stop_t); _up = 0.0; hung.clear(); var L := theirs(); var D := float(K().stop_d)
	for q: Array in L: q[0]["stop"] = D
	n = L.size(); total += n; Snd.play("wh_stop", 1.0); you.shake = maxf(you.shake, 0.3); art.wave_from(_mid())
	game.say_feed("악마의 속삭임: 時間停止 · %d초 동안 적의 투사체가 멈춥니다" % roundi(left) + (" (%d개)" % n if n > 0 else ""))

func _rest(t: float) -> void: cd = t; _whole = t
func _end() -> void:
	var still_ := what == "stop"; on = false; left = 0.0; _rest(float(K().stop_cd if still_ else K().cd)); var alive := you.hp > 0.0 and not game.ended
	if still_:
		_held.clear(); var B := hung; hung = []
		if alive: Snd.play("wh_go", 1.0); game.say_feed("시간정지 끝 · 멈췄던 투사체가 다시 날아갑니다")
		var M := en.robots.mite
		if M != null and not game.ended:
			for b: Array in B:
				if (b[0] as Enemies.Foe).alive: M.go(b[0], b[3], b[2])
		return
	if alive: Snd.play("wh_end", 0.9); game.say_feed("악마의 속삭임 끝 · %d개를 돌려보냈습니다" % n)

## the fight is over with, or another begins (Enemies.clear)
func leave() -> void:
	on = false; hung.clear(); _held.clear()
	for q: Dictionary in turned: _drop(q)
	turned.clear()

func update(dt: float) -> void:
	_snd_t -= dt; var won: bool = game.ended and game.result == "clear"
	if not (game.ended and not won):   # (fallen, a coin's ten seconds counting: its time waits with you)
		since += dt; _ago += dt; _tell -= dt
		if _sum > 0 and _tell <= 0.0 and not game.ended: game.say_feed("악마의 속삭임: 關係逆轉 · %d개를 더 돌려보냈습니다" % _sum); _sum = 0; _tell = TELL
		if on:
			var was := left; left -= dt
			if left <= 0.0 or game.ended or you.hp <= 0.0: _end()
			elif (ceilf(left) < ceilf(was) if what == "stop" else floorf(left) < floorf(was)) and left > 0.3: Snd.play("wh_tick" if what == "stop" else "wh_beat", 0.55 if what == "stop" else 0.45)
		elif cd > 0.0:
			cd = maxf(0.0, cd - dt)
			if cd <= 0.0 and not game.ended and way() != "all": Snd.play("wh_ready", 0.8); game.say_feed("악마의 속삭임 준비 완료 · " + how())
	_fly(dt); _show(dt)

## the middle of you: the ball's
func _mid() -> Vector3: return you.pos + Vector3(0.0, Player.HEIGHT * 0.5, 0.0)

func _show(dt: float) -> void:
	_up = move_toward(_up, 1.0 if balled() else 0.0, dt / (0.22 if on else 0.3)); var k := 0.0; var up_ := balled()
	if up_ or _up > 0.0:
		k = 1.0 if up_ else _up
		if up_ and left < 1.6 and not bool(Store.settings.get("flashLess", false)): k *= 0.62 + 0.38 * cos((1.6 - left) * TAU * 2.0)   # (about to go: it beats)
	var eye: Vector3 = en.cam.global_position if en.cam != null else _mid()
	art.place(_mid(), float(K().r) * (1.0 if up_ else 1.0 + 0.25 * (1.0 - _up)), _up if up_ else 1.0, k, eye, dt); art.step(dt, bool(Store.settings.get("flashLess", false)))
	var L: Array = []
	for q: Dictionary in turned: L.push_back([q.tail, q.p, q.w if float(q.wait) <= 0.0 else float(q.w) * 1.7, 1.0])
	for b: Array in hung: _held.push_back([b[3], (b[2] as Vector3) * 90.0])
	var dim := WhisperArt.many(_held.size())
	for h: Array in _held:   # (behind each that hangs, the streak it was stopped in)
		var v: Vector3 = h[1]; var l := v.length()
		if l > 1.0: L.push_back([(h[0] as Vector3) - v * (minf(l * 0.035, 1.1) / l), h[0], 0.05, 0.75 * dim])
	art.streaks(L); art.hang(_held, share() if halts() else 0.0); _held.clear()

# ---------------- what flies ----------------
## whose a thing of Proj's is: "them", "us" (your side's toys), "you", "" (it does not fly)
static func side_of(p: Dictionary) -> String:
	match str(p.kind):
		"bullet", "egren", "pod": return str(p.get("team", "them"))
		"grenade", "rocket", "flask": return "you"
	return ""
## whether anything of theirs is in the air (that "all" would turn: not the rush's fist on its way home, nor a missile still in its pod, nor what is nobody's)
func _flies() -> bool:
	for p: Dictionary in en.proj.list:
		if side_of(p) == "them": return true
	var rb := en.robots
	if rb.bees != null and rb.bees.arrows.any(func(a: Dictionary) -> bool: return not bool(a.stuck)): return true
	if rb.mite != null and not (rb.mite.spikes.is_empty() and rb.mite.stars.is_empty()): return true
	var C := en.colossus
	if C != null and (C.fly.any(func(f: Dictionary) -> bool: return not bool(f.hit)) or C.herd.any(func(d: Colossus.Dead) -> bool: return d.st == Colossus.FLY and not d.hit)): return true
	if (KitchenShots.list + LivingShots.list).any(func(s: Dictionary) -> bool: return s.from != null): return true
	return game.tm != null and game.tm.key in ["rush", "freeze"] and game.tm.mode.flying.any(func(q: Dictionary) -> bool: return str(q.team) == "them" and float(q.get("t", 0.0)) >= 0.0 and (str(q.get("kind", "")) != "fist" or not bool(q.back) and str(q.what) == "robot"))

## whether what is at p, going at v, is coming at the ball round c within this step (how far its blast reaches: r; 0: none)
func _comes(p: Vector3, v: Vector3, r: float, c: Vector3, dt: float) -> bool:
	var reach := maxf(float(K().r), r); var d := p - c
	if d.length_squared() > pow(reach + 14.0, 2.0): return false   # (far off: the cheap answer first, for the hundreds of stars)
	var w := v - you.vel; var at := d.dot(w)
	if d.length() < reach: return at < 0.0 or r > 0.0
	if at >= 0.0: return false
	return (d + w * minf(-at / maxf(w.length_squared(), 0.01), dt * 1.25)).length() < reach

## once before anything of theirs moves in a step and once before Proj's does (Enemies.update, Proj.update): what is about to come
## into the ball is turned there, so that nothing goes through it between two frames
func sweep(dt: float) -> void:
	if balled(): _gather(false, dt)

# ---------------- 時間停止 ----------------
## all of theirs that flies now: [it, as its own list has it, where it is, which way it goes]
func theirs() -> Array:
	var L := []; var rb := en.robots; var C := en.colossus
	for p: Dictionary in en.proj.list:
		if side_of(p) == "them": L.push_back([p, p.pos, p.vel])
	if rb.bees != null:
		for a: Dictionary in rb.bees.arrows:
			if not bool(a.stuck): L.push_back([a, a.p, a.v])
	if rb.mite != null:
		for q: Dictionary in rb.mite.spikes + rb.mite.stars: L.push_back([q, q.p, q.v])
	if C != null:
		for f: Dictionary in C.fly:
			if not bool(f.hit) and is_instance_valid(f.node): L.push_back([f, (f.node as Node3D).global_position, f.v])
		for d: Colossus.Dead in C.herd:
			if d.st == Colossus.FLY and not d.hit: L.push_back([d, d.e.pos, d.v])
	for q: Dictionary in KitchenShots.list + LivingShots.list: L.push_back([q, q.p, q.v])
	if game.tm != null and game.tm.key in ["rush", "freeze"]:
		for m: Dictionary in game.tm.mode.flying:
			if str(m.team) == "them" and float(m.get("t", 0.0)) >= 0.0 and str(m.get("what", "")) != "gate": L.push_back([m, (m.node as Node3D).position, m.get("vel", Vector3.ZERO)])
	return L
## one of theirs that is at p and would go on at v in this step, while time stands still: where it is then. What was in the air as it was
## said does not stir; what is fired meanwhile runs out within stop_d of where it was fired, or before a wall or you. Whoever calls it does
## nothing else with it: it grows no older, falls no faster, touches no one. (it: a dictionary, or one of the giant's dead: `stop`, how far it has gone since)
func still(q, p: Vector3, v: Vector3, dt: float) -> Vector3:
	var D := float(K().stop_d); var was = q.get("stop"); var gone := float(was) if was != null else 0.0
	if was == null: n += 1; total += 1
	if gone < D - 0.004:
		var l := v.length(); var d := v / l if l > 0.01 else Vector3.ZERO; var go := minf(l * dt, (D - gone) * (1.0 - exp(-dt * REST)))
		if go > 0.0 and Phys.raycast_static(p, d, go + 0.15) and Phys.rh_t > 0.0: go = clampf(Phys.rh_t - 0.15, 0.0, go); gone = D   # (0: still within whoever shot it, a robot's pod)
		var to := p + d * go; var on_you := Vector3(you.pos.x, clampf(to.y, you.pos.y + 0.1, you.pos.y + Player.HEIGHT), you.pos.z)
		if to.distance_to(on_you) < CLEAR and to.distance_to(on_you) < p.distance_to(on_you): gone = D
		else: p = to; gone += go
	q["stop"] = gone
	if _held.size() < MAX: _held.push_back([p, v])
	return p
## a bolt of light out of 응애's rifle, which would be there the moment it is fired (Mite._bolt): it stands before the muzzle, and goes on from there (Mite.go)
func hang(e: Enemies.Foe, from: Vector3, d: Vector3) -> void:
	var far := float(K().stop_d); n += 1; total += 1
	if Phys.raycast_static(from, d, far + 0.1): far = maxf(0.0, Phys.rh_t - 0.1)
	hung.push_back([e, from, d, from + d * far])

## each thing that flies (all: anywhere, whoever's; else what comes at the ball, theirs only) taken out of where it flew and sent back.
## How many
func _gather(all: bool, dt: float) -> int:
	var c := _mid(); var was := total; var rb := en.robots
	var L: Array = en.proj.list
	for i in range(L.size() - 1, -1, -1):
		var p: Dictionary = L[i]; var side := side_of(p); var r := 0.0
		if side == "" or not (all or side == "them"): continue
		if p.kind != "bullet": r = float(p.radius) if p.has("radius") else 5.5
		if not all and (p.has("past") or not _comes(p.pos, p.vel, r, c, dt)): continue
		var q := {"p": p.pos, "v": p.vel, "n": en.proj.take(p), "by": p.get("by"), "src": p.src, "side": side, "r": r, "dmg": float(p.get("dmg", 120.0 if p.get("mode", "") == "gl" else 100.0)), "boom": "", "nose": 1.0}
		if p.kind == "pod": q.nose = -1.0; q.boom = "toy"
		elif p.kind == "egren": q.nose = 0.0; q.boom = "toy" if p.mode == "toy" else "big"
		elif side == "you": q.own = p; q.nose = 1.0 if p.kind == "rocket" else 0.0
		_send(q, all, c)
	if rb.bees != null:
		var B := rb.bees.arrows
		for i in range(B.size() - 1, -1, -1):
			var a: Dictionary = B[i]
			if bool(a.stuck) or not (all or (not a.has("past") and _comes(a.p, a.v, 0.0, c, dt))): continue
			B.remove_at(i); _send({"p": a.p, "v": a.v, "n": _mesh(BeeArt.arrow_mesh(), BeeArt.art()), "back": 0.55, "by": a.get("by"), "src": a.get("src", a.p), "side": "them", "dmg": float(a.dmg), "nose": 1.0}, all, c)
	if rb.mite != null:
		var M := rb.mite; var boss: Enemies.Foe = null
		for e in en.list:
			if e.type == "mite" and e.alive: boss = e; break
		for i in range(M.spikes.size() - 1, -1, -1):
			var s: Dictionary = M.spikes[i]
			if not (all or _comes(s.p, s.v, float(Mite.SPIKE.blast), c, dt)): continue
			M.spikes.remove_at(i); _send({"p": s.p, "v": s.v, "n": _mesh(MiteArt.spike_mesh(), MiteArt.robot_mat()), "back": 1.6, "up": true, "by": boss, "src": s.p, "side": "them", "dmg": float(Mite.SPIKE.dmg), "r": float(Mite.SPIKE.blast), "boom": "small", "nose": 1.0, "w": 0.34}, all, c)
		for i in range(M.stars.size() - 1, -1, -1):
			var t: Dictionary = M.stars[i]
			if not (all or (not t.has("past") and _comes(t.p, t.v, 0.0, c, dt))): continue
			M.stars.remove_at(i); _send({"p": t.p, "v": t.v, "n": null, "by": boss, "src": t.p, "side": "them", "dmg": float(Mite.STAR.dmg), "w": 0.4}, all, c)
	var C := en.colossus
	if C != null:
		for i in range(C.fly.size() - 1, -1, -1):
			var f: Dictionary = C.fly[i]
			if bool(f.hit) or not is_instance_valid(f.node): continue
			var at: Vector3 = (f.node as Node3D).global_position; var R := float(Colossus.CAR[2])
			if not (all or _comes(at, f.v, R, c, dt)): continue
			C.fly.remove_at(i); en.animals.unwarn(); _send({"p": at, "v": f.v, "n": f.node, "by": C.e, "src": at, "side": "them", "dmg": float(Colossus.CAR[0]), "r": 0.0, "nose": 0.0, "spin": f.w, "car": f, "w": 1.1}, all, c)
		for d: Colossus.Dead in C.herd:
			if d.st == Colossus.FLY and not d.hit and not d.back and (all or _comes(d.e.pos + Vector3(0, 0.9, 0), d.v, 0.0, c, dt)): d.back = true; d.hit = true; d.t = 0.0; _count(d.e.pos + Vector3(0, 0.9, 0), c, all)   # (one of the dead he threw: he flies back as he is, Colossus._air)
	for S: Array in [KitchenShots.list, LivingShots.list]:
		var kit := is_same(S, KitchenShots.list)
		for i in range(S.size() - 1, -1, -1):
			var s: Dictionary = S[i]
			if s.from == null: continue   # (nobody's: what a broken toy let go of, the frog's bubbles that are only to be seen)
			if not all and (s.has("past") or (s.get("hit") is bool and bool(s.hit)) or bool(s.get("back", false)) or not _comes(s.p, s.v, 0.0, c, dt)): continue
			S.remove_at(i)
			if s.has("str"): LivingShots._give("string", s.str)   # (a cork's string snaps)
			_send({"p": s.p, "v": s.v, "n": s.n, "give": [kit, str(s.key)], "by": s.from, "src": s.p, "side": "them", "dmg": (float(s.dmg) + (float(KkCooker.RICE.near) if str(s.k) == "rice" else 0.0)) * float(s.get("mul", (s.from as Enemies.Foe).dmg_mul)), "nose": 0.0 if str(s.k) in ["ball", "bubble", "flower", "rice"] else 1.0, "spin": Vector3(5, 9, 0) if str(s.k) in ["ball", "flower", "rice"] else Vector3.ZERO, "fire": str(s.k) == "fireball"}, all, c)
	if game.tm != null and game.tm.key in ["rush", "freeze"]:
		var F: Array = game.tm.mode.flying; var rush: bool = game.tm.key == "rush"
		for i in range(F.size() - 1, -1, -1):
			var m: Dictionary = F[i]; var at: Vector3 = (m.node as Node3D).position
			if rush and str(m.kind) == "fist":
				if all and not bool(m.back) and str(m.what) == "robot": m.back = true; m.t = 0.0; m.to = at; m.home = true; _count(at, c, all)   # (a rocket fist comes home as it always does, but as a blow: ModeRush._shots)
				continue
			if rush and float(m.t) < 0.0: continue
			var v: Vector3 = m.vel if not rush else ((m.to as Vector3) - (m.from as Vector3)) / float(m.dur) + Vector3(0.0, cos(clampf(float(m.t) / float(m.dur), 0.0, 1.0) * PI) * PI * float(m.h) / float(m.dur), 0.0); var r: float = float(ModeRush.MISSILE.r) if rush else ModeFreeze.PUDDLE_R
			if not (all or (str(m.team) == "them" and _comes(at, v, r, c, dt))): continue
			F.remove_at(i); _send({"p": at, "v": v, "n": m.node, "by": m.get("by"), "robot": str(m.team) if rush else "", "src": at, "side": str(m.team), "dmg": 0.0, "r": 0.0, "nose": 0.0, "spin": Vector3(12, 0, 0), "mode": m, "w": 0.5 if rush else 0.2}, all, c)
	return total - was

func _mesh(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = mesh; m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); return m

func _count(at: Vector3, c: Vector3, all: bool) -> void:
	total += 1; n += 1
	if all: return
	art.ripple(c, at)
	if _snd_t <= 0.0: _snd_t = SND; Snd.play("wh_turn", 0.8, at); you.shake = maxf(you.shake, 0.06)
	if fx != null:
		var out := (at - c).normalized()
		for i in 3: fx.glow(c + out * float(K().r), (out + Vector3(randf_range(-0.8, 0.8), randf_range(-0.8, 0.8), randf_range(-0.8, 0.8))) * 3.2, 0.32, 0.16, 0.02, Color(0.8, 0.5, 1.0, 0.8), 0.0, 2.0)

## one of them sent back: q as it was taken: p, v, n (what is seen of it, or null), by (whose: a Foe, or null), src (where it came
## from), side, dmg, r (its blast's reach) and boom (what that looks like), nose (which way its mesh looks along its flight: 0 it does
## not); own (a rocket or a grenade of yours, as Proj had it), car, mode (what the giant or a team mode does with it as it lands)
func _send(q: Dictionary, all: bool, c: Vector3) -> void:
	if turned.size() >= MAX: _drop(q); return
	var v: Vector3 = q.v; var speed := v.length(); var way_ := v / speed if speed > 0.01 else Vector3.UP
	q.merge({"r": 0.0, "boom": "", "nose": 0.0, "w": 0.13 if float(q.get("r", 0.0)) <= 0.0 else 0.24, "spin": Vector3.ZERO, "back": 0.0})
	q.sp = maxf(speed * FASTER, OUT); q.t = 0.0; q.tail = q.p; q.at = q.src; q.wait = 0.0; q.hang = q.p
	if str(q.side) == "you": q.to = you
	else:
		var by = q.by if q.by is Enemies.Foe else (null if str(q.get("robot", "")) != "" else _whose(q.src, str(q.side))); q.to = by
		if by != null and _stands(by): q.at = _heart(by, q.p)
	if all: q.wait = HALT + (q.p as Vector3).distance_to(c) / WAVE_V; q.v = -way_
	else:   # (off the ball, as light off a mirror, and then round to him)
		var out := ((q.p as Vector3) - c).normalized() if (q.p as Vector3).distance_to(c) > 0.05 else -way_
		if out.dot(way_) > 0.0: out = -way_
		q.v = way_.bounce(out)
	turned.push_back(q); _count(q.p, c, all)

## whoever of that side stands nearest to where it came from (a shot that does not say whose it was)
func _whose(src: Vector3, side: String):
	var best = null; var bd := 6.0
	for e in (game.tm.allies if side == "us" and game.tm != null else en.list):
		if not e.alive or e.ridden: continue
		var d: float = (en.proj.rocket_centre(e) as Vector3).distance_to(src) - e.R
		if d < bd: bd = d; best = e
	return best

func _stands(to) -> bool: return to is Player and to.hp > 0.0 or to is Enemies.Foe and to.alive and not bool(to.k.get("gone", false))
## where it makes for: his middle (2-2's giant: the nearest of his flesh)
func _heart(to, p: Vector3) -> Vector3:
	if to is Player: return _mid()
	return to.big.near(p)[1] if to.big != null else en.proj.rocket_centre(to)
func _girth(to) -> float: return 0.25 if to is Player else (0.1 if to.big != null else maxf(0.12, to.R * 0.7))

# ---------------- on their way back ----------------
func _fly(dt: float) -> void:
	if turned.is_empty(): return
	var hits := {}   # (what reaches one of them in this step, all together: a volley is one blow, one sound)
	for i in range(turned.size() - 1, -1, -1):
		var q: Dictionary = turned[i]
		if q.n != null and not is_instance_valid(q.n): turned.remove_at(i); continue
		if float(q.wait) > 0.0:   # (held where it is, trembling)
			q.wait = float(q.wait) - dt; q.p = (q.hang as Vector3) + Vector3(sin(since * 90.0 + i), cos(since * 77.0 + i * 2.0), sin(since * 83.0 + i * 3.0)) * 0.03; q.tail = (q.hang as Vector3) + (q.v as Vector3) * 1.7; _pose(q, dt, -(q.v as Vector3)); continue
		q.t = float(q.t) + dt; var to = q.to; var live: bool = to != null and _stands(to)
		if live: q.at = _heart(to, q.p)
		elif str(q.get("robot", "")) != "" and game.tm != null and game.tm.key == "rush": q.at = (game.tm.mode.robots[q.robot].pos as Vector3) + Vector3(0.0, 6.0, 0.0)   # (the rush's big robot: his breast)
		var d: Vector3 = (q.at as Vector3) - (q.p as Vector3); var l := d.length(); var sp := float(q.sp)
		if l <= sp * dt + (_girth(to) if live else 0.1) or float(q.t) > LONGEST:
			if l > 0.01: q.v = d / l
			q.p = q.at if l <= sp * dt + 1.0 else q.p; turned.remove_at(i); _lands(q, to if live else null, hits); continue
		var u := clampf(float(q.t) / TURN_T, 0.0, 1.0); var w: Vector3 = d / l
		if u < 1.0: var a: Vector3 = q.v; w = (a.lerp(w, 1.0 - exp(-dt * (4.0 + 40.0 * u)))); w = w.normalized() if w.length() > 0.05 else a.cross(Vector3.UP).normalized()
		q.v = w; q.p = (q.p as Vector3) + w * sp * dt; q.tail = (q.tail as Vector3).lerp(q.p, 1.0 - exp(-dt * 11.0)); _pose(q, dt, w)
	for e in hits: _pay(e, float(hits[e][0]), hits[e][1], hits[e][2])

func _pose(q: Dictionary, dt: float, d: Vector3) -> void:
	if q.n == null: return
	var m: Node3D = q.n; m.visible = true; var p: Vector3 = (q.p as Vector3) - d * float(q.back); var s: Vector3 = q.spin
	if q.has("up"): m.transform = Transform3D(MiteArt._up_to(d), p); return
	m.global_position = p
	if s.length() > 0.01: m.global_basis = Basis(s.normalized(), s.length() * dt) * m.global_basis
	elif float(q.nose) != 0.0:
		var k := m.scale; m.global_basis = Basis.looking_at(d * float(q.nose) * (-1.0 if q.has("give") or float(q.back) > 0.0 else 1.0), Vector3.UP if absf(d.y) < 0.98 else Vector3.RIGHT).scaled_local(k)

## there: e whom it finds (null: he is gone, it goes out where he stood)
func _lands(q: Dictionary, e, hits: Dictionary) -> void:
	var p: Vector3 = q.p; var d: Vector3 = q.v
	if q.has("own"): _home(q); return
	if q.has("mode"): _mode(q, e); return
	if q.has("car"):   # (the car, or the piece of road, into the giant himself; it falls down by him)
		var f: Dictionary = q.car
		if e != null: _pay(e, float(q.dmg), p, d, true)
		var C := en.colossus
		if C != null: Snd.play("cl_car", 1.0, p, true); C._dust_round(p, 2.0, 8); f.v = -d * 3.0 + Vector3(0, 2.0, 0); f.hit = true; f.t = 0.0; C.fly.push_back(f)
		else: _drop(q)
		return
	if float(q.r) > 0.0: _burst(q, e); _drop(q); return
	_drop(q)
	if e == null:
		if fx != null: fx.glow(p, Vector3.ZERO, 0.2, 0.3, 0.05, Color(0.8, 0.5, 1.0, 0.6))
		return
	if str(q.side) == "us": _hurt_ours(e, float(q.dmg), p, d); return
	if fx != null and hits.size() < 24: fx.glow(p, Vector3.ZERO, 0.16, 0.7, 0.15, Color(0.82, 0.55, 1.0, 0.8))
	if bool(q.get("fire", false)) and fx != null: fx.sparks(p, 6, [1.0, 0.6, 0.2], 3.5)
	if hits.has(e): hits[e][0] = float(hits[e][0]) + float(q.dmg)
	else: hits[e] = [float(q.dmg), p, d]

## what it does to one of theirs: his own shot's harm, as yours (the mark by your crosshair, the number, the pay)
func _pay(e: Enemies.Foe, dmg: float, at: Vector3, d: Vector3, blast := false) -> void:
	if not e.alive or dmg <= 0.0: return
	var had: float = maxf(0.0, e.hp); var was := [en.yours, en.blast, en.cause]; en.yours = true; en.blast = blast; en.cause = ""
	var down: bool = en.damage(e, dmg, at, d, false); en.yours = was[0]; en.blast = was[1]; en.cause = was[2]
	dealt += had - (0.0 if not e.alive else maxf(0.0, e.hp))
	if down: fell += 1
	if en.proj.hitmark.is_valid(): en.proj.hitmark.call(down, false)
func _hurt_ours(u: Enemies.Foe, dmg: float, at: Vector3, d: Vector3) -> void:
	if game.tm != null: game.tm.hurt_ally(u, dmg, at - d * 2.0, at)

## one that bursts: at him, and whoever of his side is by him
func _burst(q: Dictionary, e) -> void:
	var p: Vector3 = q.p; var r := float(q.r); var big: bool = q.boom == "big"; var ours: bool = str(q.side) == "us"
	if fx != null: fx.explode(p, big, VIOLET); fx.sparks(p, 10, [0.85, 0.6, 1.0], 4.0)
	Snd.play("boom" if big else ("toy_boom" if q.boom == "toy" else "boom_small"), 1.0, p); en.noise(p, 40.0); Music.blast(p)
	you.shake = maxf(you.shake, clampf(0.4 - p.distance_to(you.pos) * 0.02, 0.0, 0.4)); en.proj._crates_near(p, r)
	if ours:
		if game.tm != null: game.tm.blast_units(p, r, float(q.dmg), "them")
		return
	if e != null: _pay(e, float(q.dmg), p, q.v, true)
	var had := 0.0
	for o in en.list: had += maxf(0.0, o.hp) if o.alive else 0.0
	en.yours = e == null; en.splash(p, r, float(q.dmg), e); en.yours = false
	for o in en.list: had -= maxf(0.0, o.hp) if o.alive else 0.0
	dealt += maxf(0.0, had)
	if game.tm != null: game.tm.mode.blast(p, r, float(q.dmg), float(q.dmg), "you")

## a rocket or a grenade of your own, back at you: it goes off there as it would have at your feet
func _home(q: Dictionary) -> void:
	var p: Dictionary = q.own; p.pos = q.p; p.vel = (q.v as Vector3) * float(q.sp)
	if p.kind == "rocket": en.proj._rocket_hit(p, null)
	else: en.proj._explode(p)
	_drop(q)

## the rush's foam missile into the robot that fired it; the freeze's soda can bursts under whoever threw it
func _mode(q: Dictionary, e) -> void:
	var m: Dictionary = q.mode; var M = game.tm.mode if game.tm != null else null; var p: Vector3 = q.p; _drop(q)
	if M == null: return
	if game.tm.key == "rush":
		if fx != null: fx.explode(p, false, VIOLET)
		Snd.play("toy_boom", 1.0, p)
		if M.phase == "play": M.hurt(str(m.team), "robot", float(ModeRush.MISSILE.robot), p)
	else: M._burst(Vector3(p.x, Phys.ground_at(p.x, p.y + 0.5, p.z, 0.3), p.z))

func _drop(q: Dictionary) -> void:
	if q.get("n") == null or not is_instance_valid(q.n): return
	if q.has("give"):
		if q.give[0]: KitchenShots._give(q.give[1], q.n)
		else: LivingShots._give(q.give[1], q.n)
	else: (q.n as Node).queue_free()

## 응애's rifle: a bolt of light on its way to you meets the ball (Mite._bolt). Where on it, the bolt itself going back from there
func ray(e: Enemies.Foe, from: Vector3, to: Vector3, dmg: float) -> Vector3:
	var c := _mid(); var d := (to - from).normalized(); var r := float(K().r); var f := from - c; var b := f.dot(d); var h := b * b - (f.length_squared() - r * r)
	var p := from + d * maxf(0.0, -b - sqrt(maxf(0.0, h))); _send({"p": p, "v": d * 90.0, "n": null, "by": e, "src": from, "side": "them", "dmg": dmg, "w": 0.2}, false, c); return p
