extends Node
## Stage 5-3's balance (1.90.0, 5-4's till 1.92.0; the owner's guide for the living room, 6.13 and 11.3: L-34 to L-36). Three bots play the
## living room in the real game, each on three seeds, every run in a game of its own (this scene again, with
## "-- --one=<bot> <seed>"; a few at once, as tests/fight.gd's pieces):
##   skilled   0.5° of wobble in the hands, 0.25 s to react, shoots the weak parts when they are open (a tumbler's base at its
##             swing, a jack's head out, a top's sticker only from above, a marionette's strings first, a nutcracker's head or
##             lever, a ballerina's key, a frog's sac), steps out of every warning before it strikes, jumps the matryoshka's shock;
##             spares its darts (1.110.0): aims down its sights at what is over 14 m off, and where darts glance off (SPARE: a top
##             at full spin, a jack's shut box, the matryoshka turning) waits for a better moment, or turns to another
##   average   1.5°, 0.45 s, the body's middle, steps out of rings only, side-steps while it fights (as the fight bot)
##   careless  4°, 0.7 s, the nearest body, never dodges
## They cannot fall: each frame's loss is counted and the health put back (the damage they would have taken, which no
## invincibility lets them count: Store.god() keeps every blow off before it is summed). No vest and no helmet, so the count
## is the toys' own. A blaster (AR-7: 510 darts) and the dart pistol, 1,092 more, which they turn to when the blaster is dry, as a
## person would. (Till 1.108.0 the pistol's never ran out: since 1.109.0, the owner's "권총탄예비탄1080개로 해", all there is is 1,602,
## and the skilled bot, shooting from the hip, a third of it past them, stood there with nothing left and three to five toys to go.
## It aims now, as anyone good at it would with so many darts and no more. What is asked of it has not changed.)
## All three walk as a person does, on the walking grid searched from where they stand: to the nearest toy on foot, and to
## where it shows from (one up on the piano's top shows from across the room, not from under its keys; _vantage); out of a
## corner the grid counts shut (the sofa's back and the side table, half a metre off both; behind the radiator, a metre from the
## wall and twenty long, out at its end: 1.110.0).
## The bounds (the guide's, 11.3), each with its reason: the skilled bot clears the room, all 100 with the matryoshka, within
## 900 s (the room can be finished, her five shells give way to a bot, so to a person; L-34); the average bot brings down 50
## within 300 s (an average player wakes her by the kills, before seven o'clock, 6.11; L-35); the careless one 20 within 300 s,
## and the skilled bot takes at most half the careless one's damage a minute, seed by seed (reading the beat pays; L-36).
## About 45 minutes of play in all (the skilled bot's up to 900 s a seed, the others' 300 s), three games at once: 3 minutes on
## four cores. Run with the large tests, and when the living room's toys change.
## Run: godot --headless --path godot res://tests/living_bots.tscn   (one: ... res://tests/living_bots.tscn -- --one="skilled 7020")

const BOTS := {
	"skilled":  {"aim_err_deg": 0.5, "react": 0.25, "weak_parts": true,  "dodge": "all",   "turn": 9.0, "strafe": false, "near": 6.0, "far": 20.0, "sights": 14.0},
	"average":  {"aim_err_deg": 1.5, "react": 0.45, "weak_parts": false, "dodge": "rings", "turn": 6.0, "strafe": true,  "near": 6.0, "far": 24.0, "sights": INF},
	"careless": {"aim_err_deg": 4.0, "react": 0.70, "weak_parts": false, "dodge": "none",  "turn": 4.0, "strafe": false, "near": 0.0, "far": 26.0, "sights": INF},
}
const SEEDS := [7020, 7021, 7022]   # the first three of fight 20's ten
const LIMITS := {
	"skilled":  {"seconds": 900.0},                   # all 100, the matryoshka with them
	"average":  {"seconds": 300.0, "kills_min": 50},
	"careless": {"seconds": 300.0, "kills_min": 20},
}
const DT := 1.0 / 30.0
const SIGHT := 60.0          # how far a bot looks for a toy to shoot
const WOBBLE_T := 0.35       # how often the hands' wobble is drawn again
const LOST_T := 12.0         # walking at one it never sees: tried again later, the next nearest first
## darts that do next to nothing: this many in a row that took less than this much of what they should, and the skilled bot holds
## its fire at that one so long (s; about a bar of the waltz), and counts it so much further off (m) than it is. A weak part open
## to it, and a string, are always worth a dart. And this many darts in a row that never reached the one they were for (the edge of the
## coffee table was in their way, once, and it stood there till it had none left): it leaves that one be so long (s), and goes on to
## another, or walks on till it sees it from elsewhere
const SPARE := {"hits": 3, "under": 0.25, "t": 1.5, "m": 10.0, "past": 15, "leave": 3.0}
var main
var fails := 0
var told := 0
var keys := {}
var rng := RandomNumberGenerator.new()   # the hands' wobble (each bot and seed its own)
var ledger = preload("res://tests/ledger.gd").new("bots")
var watch = preload("res://tests/watch.gd").new()

func check(name: String, ok: bool, info = "") -> void:
	print(("ok   " if ok else "FAIL ") + name + ((" " + str(info)) if str(info) != "" else ""))
	told += 1
	if not ok: fails += 1
	ledger.note(name, ok)
func _harness(name: String, ok: bool, info = "") -> void:
	print(("ok   " if ok else "FAIL ") + name + ((" " + str(info)) if str(info) != "" else ""))
	if not ok: fails += 1

func _ready() -> void:
	OS.add_logger(watch)
	var one := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--one="): one = a.substr(6)
		if a == "--relay": ledger.relay = true
	Store.ephemeral = true; Cloud.mute()
	if one == "": _all(); return
	main = load("res://main.tscn").instantiate(); add_child(main)
	Store.save = Store.save0(); Store.save.owned = ["rifle"]; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]
	Store.save.items.helmet = 0; Store.save.items.vest = 0; Store.fix_save()
	Store.settings.dev = false; Store.settings.god = false
	var w := one.split(" ")
	var r := _play(w[0], int(w[1]))
	print("result " + JSON.stringify(r))
	var v: Array = watch.verdicts(1)
	_harness("the bot \"%s\" heard no script error and no engine error that a check did not expect" % one, v[0][1], watch.said())
	ledger.save()
	get_tree().quit(1 if fails > 0 else 0)

# ---- every bot on every seed, three games at once; then the bounds ----
var _out := {}
var _next := 0
var _lock := Mutex.new()
var _pieces: Array = []
func _all() -> void:
	for b: String in BOTS: for s: int in SEEDS: _pieces.push_back("%s %d" % [b, s])
	var jobs := clampi(OS.get_processor_count() - 1, 1, 4); var th: Array[Thread] = []
	for j in jobs: var t := Thread.new(); t.start(_worker); th.push_back(t)
	for t: Thread in th: t.wait_to_finish()
	var res := {}
	for p: String in _pieces:
		var r: Array = _out[p]; var got := false
		for line: String in str(r[1]).split("\n"):
			if ledger.take(line): continue
			if line.begins_with("result "): res[p] = JSON.parse_string(line.substr(7)); got = true; print(p + ": " + line.substr(7))
			elif line.begins_with("FAIL "): print(line); fails += 1
		if not got or int(r[0]) != 0: _harness("the bot \"%s\" played to its end in its own game (exit %d)" % [p, int(r[0])], false, str(r[1]).right(800))
	var ok34 := true; var ok35 := true; var ok36 := true; var i34 := []; var i35 := []; var i36 := []
	for s: int in SEEDS:
		var sk: Dictionary = res.get("skilled %d" % s, {}); var av: Dictionary = res.get("average %d" % s, {}); var ca: Dictionary = res.get("careless %d" % s, {})
		ok34 = ok34 and bool(sk.get("cleared", false)) and bool(sk.get("mid_dead", false)) and float(sk.get("seconds", INF)) <= float(LIMITS.skilled.seconds)
		i34.push_back([s, sk.get("kills", -1), sk.get("seconds", -1), sk.get("mid_dead", false)])
		ok35 = ok35 and int(av.get("kills", -1)) >= int(LIMITS.average.kills_min)
		i35.push_back([s, av.get("kills", -1), av.get("dpm", -1)])
		ok36 = ok36 and int(ca.get("kills", -1)) >= int(LIMITS.careless.kills_min) and float(sk.get("dpm", INF)) <= 0.5 * float(ca.get("dpm", 0.0))
		i36.push_back([s, ca.get("kills", -1), "dpm skilled %s careless %s" % [str(sk.get("dpm", -1)), str(ca.get("dpm", -1))]])
	check("the living room's skilled bot (0.5 deg, 0.25 s, the weak parts, out of every warning) clears it, all 100 and the matryoshka with them, within 900 s on each of three seeds: it can be finished, and her five shells give way (L-34)", ok34, i34)
	check("the living room's average bot (1.5 deg, 0.45 s, the body's middle, out of rings) brings down 50 within 300 s on each of three seeds: an average player wakes the matryoshka by the kills before seven o'clock (L-35)", ok35, i35)
	check("the living room's careless bot (4 deg, 0.7 s, the nearest body, never dodging) brings down 20 within 300 s, and the skilled one takes at most half its damage a minute, seed by seed: reading the beat pays (L-36)", ok36, i36)
	_harness("the run heard no script error and no engine error (its bots' games each heard their own)", watch.clean(), watch.said())
	ledger.save()
	print("ALL OK" if fails == 0 else "%d FAILED" % fails)
	get_tree().quit(1 if fails > 0 else 0)

func _worker() -> void:
	var exe := OS.get_executable_path(); var dir := ProjectSettings.globalize_path("res://")
	while true:
		_lock.lock(); var i := _next; _next += 1; _lock.unlock()
		if i >= _pieces.size(): return
		var out := []; var code := OS.execute(exe, ["--headless", "--path", dir, "res://tests/living_bots.tscn", "--", "--one=" + str(_pieces[i]), "--relay"], out, true)
		_lock.lock(); _out[_pieces[i]] = [code, "\n".join(out)]; _lock.unlock()

# ---- the hands (as tests/fight.gd's: the walking keys through Input, the rest through the game's own input handler) ----
const WALK := [KEY_W, KEY_A, KEY_S, KEY_D]
func _key(code: Key, down: bool) -> void:
	if keys.get(code, false) == down: return
	keys[code] = down
	var e := InputEventKey.new(); e.physical_keycode = code; e.keycode = code; e.pressed = down
	if code in WALK: Input.parse_input_event(e); Input.flush_buffered_events()
	else: main._unhandled_input(e)
func _tap(code: Key) -> void:
	_key(code, true); _key(code, false)
func _mouse_move(dx: float, dy: float) -> void:
	var e := InputEventMouseMotion.new(); e.relative = Vector2(dx, dy); main._unhandled_input(e)
var _held := false
func _fire(on: bool) -> void:
	if on == _held: return
	_held = on
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; main._unhandled_input(e)
func _let_go() -> void:
	for k in keys.keys(): _key(k, false)
	_fire(false); _sights(false)
## the right button: down its sights, or up from them
var _sighted := false
func _sights(on: bool) -> void:
	if on == _sighted: return
	_sighted = on
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_RIGHT; e.pressed = on; main._unhandled_input(e)
## turns the view by up to `rate` radians a second, as a hand on a mouse
func _turn(pl, dyaw: float, dpitch: float, rate: float) -> void:
	var s: float = pl.sens * 0.0021 * pl.sens_mul; var lim := rate * DT
	_mouse_move(-clampf(dyaw, -lim, lim) / s, -clampf(dpitch, -lim, lim) / s)
## walks the way of a direction on the floor (x, z), whatever way the view faces
func _walk_dir(pl, d: Vector2) -> void:
	var fw := Vector2(-sin(pl.yaw), -cos(pl.yaw)); var rt := Vector2(cos(pl.yaw), -sin(pl.yaw))
	var f := d.dot(fw); var r := d.dot(rt)
	_key(KEY_W, f > 0.3); _key(KEY_S, f < -0.3); _key(KEY_D, r > 0.3); _key(KEY_A, r < -0.3)

# ---- one bot, one seed ----
func _play(bot: String, sd: int) -> Dictionary:
	var B: Dictionary = BOTS[bot]
	seed(sd); rng.seed = sd * 31 + BOTS.keys().find(bot)
	_van.clear(); _side.clear(); _wait.clear(); _leave.clear()
	KsMatryoshka._shown = false   # (every run the session's first meeting with her: she wakes as she does the first time)
	main.command("start 20"); main.game.flow_budget = -1
	var pl = main.player; var g = main.game; var en = main.enemies
	var secs := float(LIMITS[bot].seconds)
	var dmg := 0.0; var blows := 0; var ticks := 0; var shots0: int = g.stats.shots; var hits0: int = g.stats.hits
	var cur = null; var on_t := 0.0; var aim_p := Vector3.ZERO; var aim_r := 0.3
	var wob := Vector2.ZERO; var wob_t := 0.0; var pick_t := 0.0
	var side := KEY_A; var side_t := 0.0; var stuck_t := 0.0; var last := Vector3(pl.pos)
	var path := Vector2.ZERO; var path_t := 0.0; var chase = null; var lost_t := 0.0; var skip := {}
	var wander := Vector2.ZERO; var wander_t := 0.0; var prog_t := 0.0; var prog_p := Vector3(pl.pos)
	var mid_t := -1.0; var click := false; var hurt_by := {}; var on_kind := {}
	var t_aim := 0.0; var t_fire := 0.0; var t_walk := 0.0; var t_dodge := 0.0; var tens: Array = []   # (where its time went; when each tenth kill came)
	var open_part := false; var felt = null; var landed := 0; var took := 0.0; var hits1: int = hits0; var held := 0   # (what its last darts did to the one it is on; how often it held its fire)
	var past := 0; var past_at = null; var shots1: int = shots0
	for i in int(secs / DT):
		if main.state == "cutscene":
			if main.cut.kind() == "card": main.cut.skip()
			_let_go(); main.tick(DT); continue
		if g.ended or main.state != "playing": break
		ticks += 1
		var eye: Vector3 = main.cam.global_position
		# the hands' wobble, drawn again now and then: where the sight sits off what the bot means to hit
		wob_t -= DT
		if wob_t <= 0.0:
			wob_t = WOBBLE_T; var a := rng.randf() * TAU; var m := deg_to_rad(float(B.aim_err_deg)) * sqrt(rng.randf())
			wob = Vector2(cos(a), sin(a)) * m
		# what to shoot: looked over a few times a second, the one it is on kept while it is in sight
		pick_t -= DT
		if pick_t <= 0.0 or cur == null or not cur.alive:
			pick_t = 0.2
			var got: Array = _pick(B, en, eye, cur)
			if got.is_empty(): cur = null
			else:
				if not is_same(got[0], cur): on_t = 0.0
				cur = got[0]; aim_p = got[1]; aim_r = got[2]; open_part = got[3]
		elif cur != null:
			var again: Array = _aim_point(B, en, cur, eye)
			if again.is_empty(): cur = null
			else: aim_p = again[0]; aim_r = again[1]; open_part = again[2]
		# the warnings: out of the way before they strike (the matryoshka's shock jumped)
		var esc := _escape(B, pl)
		if esc != Vector2.ZERO: t_dodge += DT
		if str(B.dodge) == "all" and _jump_now(pl): _tap(KEY_SPACE)
		var W: Dictionary = main.guns.w(); var st: Dictionary = main.guns.st()
		if int(st.mag) == 0:
			if float(st.reserve) > 0.0: _tap(KEY_R)
			elif main.guns.cur != "pistol": _tap(KEY_2)   # (the blaster dry: the dart pistol)
		if cur != null:
			on_t += DT; lost_t = 0.0
			var to: Vector3 = aim_p - eye; var dist := to.length()
			var want_yaw := atan2(-to.x, -to.z) + wob.x; var want_pitch := asin(clampf(to.y / maxf(dist, 0.001), -1.0, 1.0)) + wob.y
			var dy: float = wrapf(want_yaw - pl.yaw, -PI, PI); var dp: float = want_pitch - pl.pitch
			_turn(pl, dy, dp, float(B.turn))
			_sights(dist > float(B.sights) and int(st.mag) > 0 and esc == Vector2.ZERO)   # (up from them to get out of the way: aiming, you walk at 0.6)
			var lim := float(B.turn) * DT   # (what is still off once this frame's turn is made: the shot goes after it)
			var settled := Vector2(dy - clampf(dy, -lim, lim), dp - clampf(dp, -lim, lim)).length() < clampf(0.6 * aim_r / maxf(dist, 0.5), 0.004, 0.05)
			var go := settled and on_t >= float(B.react) and (open_part or not _waits(cur))
			if go and not bool(W.get("auto", false)): click = not click; _fire(click)   # (one at a time: a press, a let go)
			else: _fire(go)
			t_aim += DT; on_kind[str(cur.type)] = float(on_kind.get(str(cur.type), 0.0)) + DT
			if go: t_fire += DT
			if esc != Vector2.ZERO: _walk_dir(pl, esc)
			else:
				var flat := Vector2(to.x, to.z).length()
				_key(KEY_W, flat > float(B.far)); _key(KEY_S, flat < float(B.near))
				if bool(B.strafe):
					side_t -= DT
					if side_t <= 0.0: side_t = 1.4; _key(side, false); side = KEY_D if side == KEY_A else KEY_A
					_key(side, true)
				else: _key(KEY_A, false); _key(KEY_D, false)
		else:
			_fire(false); _sights(false)
			if esc != Vector2.ZERO: _walk_dir(pl, esc)
			else:
				t_walk += DT
				_key(KEY_S, false); _key(KEY_A, false); _key(KEY_D, false)
				path_t -= DT
				if path_t <= 0.0:
					path_t = 0.5; chase = _nearest(en, pl, skip); path = _path_to(chase, pl)
				lost_t += DT
				if chase != null and lost_t > LOST_T: skip[chase.sid] = WaltzClock.game_t + 25.0; lost_t = 0.0; path_t = 0.0   # (long on the way and none seen: another first)
				var way := wander if wander_t > 0.0 else path
				wander_t -= DT
				if way != Vector2.ZERO:
					var want := atan2(-way.x, -way.y); _turn(pl, wrapf(want - pl.yaw, -PI, PI), -pl.pitch, float(B.turn))
					_key(KEY_W, true)
				else: _key(KEY_W, false)
				# no headway in three seconds (the walking grid's way runs under a sofa a person cannot): a few steps some other way
				prog_t += DT
				if prog_t >= 3.0:
					if Vector2(pl.pos.x - prog_p.x, pl.pos.z - prog_p.z).length() < 1.5:
						var wa := rng.randf_range(-PI, PI); wander = Vector2(cos(wa), sin(wa)); wander_t = 1.5
					prog_t = 0.0; prog_p = Vector3(pl.pos)
		# stuck against something: a jump
		if (pl.pos as Vector3).distance_to(last) < 0.02 and (keys.get(KEY_W, false) or keys.get(KEY_S, false)): stuck_t += DT
		else: stuck_t = 0.0
		if stuck_t > 0.6: stuck_t = 0.0; _tap(KEY_SPACE)
		last = Vector3(pl.pos)
		var hp0: float = pl.hp
		if not is_same(felt, cur) or open_part: felt = cur; landed = 0; took = 0.0
		var its: float = float(felt.hp) if felt != null else 0.0
		main.tick(DT)
		if bool(B.weak_parts) and felt != null and not open_part:
			landed += int(g.stats.hits) - hits1; took += its - float(felt.hp)
			if landed >= int(SPARE.hits):
				if felt.alive and took < float(SPARE.under) * float(W.dmg) * landed: _wait[felt.sid] = WaltzClock.game_t + float(SPARE.t); held += 1
				landed = 0; took = 0.0
		if not is_same(past_at, cur) or int(g.stats.hits) > hits1: past_at = cur; past = 0
		elif cur != null: past += int(g.stats.shots) - shots1
		if bool(B.weak_parts) and past >= int(SPARE.past): _leave[cur.sid] = WaltzClock.game_t + float(SPARE.leave); past = 0; cur = null
		hits1 = int(g.stats.hits); shots1 = int(g.stats.shots)
		if pl.hp < hp0:
			dmg += hp0 - pl.hp; blows += 1
			var by := _nearest_kind(en, pl); hurt_by[by] = snappedf(float(hurt_by.get(by, 0.0)) + hp0 - pl.hp, 1.0)
		pl.hp = pl.max_hp   # (it cannot fall: the loss is counted, the health put back)
		if mid_t < 0.0 and _mid_down(en): mid_t = ticks * DT
		if int(g.kills) >= (tens.size() + 1) * 10: tens.push_back(snappedf(ticks * DT, 1.0))
	_let_go()
	var t := ticks * DT
	var r := {"bot": bot, "seed": sd, "kills": int(g.kills), "cleared": g.ended and g.result == "clear", "mid_dead": mid_t >= 0.0 or (g.ended and g.result == "clear"),
		"seconds": snappedf(t, 0.1), "mid_at": snappedf(mid_t, 0.1), "dmg": snappedf(dmg, 1.0), "blows": blows, "dpm": snappedf(dmg / maxf(t / 60.0, 0.001), 0.1),
		"shots": int(g.stats.shots) - shots0, "hits": int(g.stats.hits) - hits0, "held": held, "darts": _darts(), "left": _left(en),
		"aiming": snappedf(t_aim, 0.1), "firing": snappedf(t_fire, 0.1), "walking": snappedf(t_walk, 0.1), "dodging": snappedf(t_dodge, 0.1), "tens": tens, "hurt_by": hurt_by, "on_kind": _snapped(on_kind), "where": _where(en)}
	main.command("menu")
	return r

## whether it holds its fire at this one just now (SPARE), and which ones it leaves be
var _leave := {}
var _wait := {}
func _waits(e) -> bool: return WaltzClock.game_t < float(_wait.get(e.sid, -1.0))
## how many darts are left in both guns
func _darts() -> int:
	var n := 0
	for id: String in ["rifle", "pistol"]: n += int(main.guns.wstate[id].mag) + int(main.guns.wstate[id].reserve)
	return n

## the matryoshka broken for good (her last shell down)
func _mid_down(en) -> bool:
	for e in en.list:
		if str(e.type) == "matryoshka" and e.alive: return false
	return _met_her
var _met_her := false

func _snapped(d: Dictionary) -> Dictionary:
	var o := {}
	for k in d: o[k] = snappedf(float(d[k]), 0.1)
	return o

## whose blow it most likely was: the kind of the toy nearest the bot when it came (within 20 m; "far" past that: a bubble,
## a petal from across the room)
func _nearest_kind(en, pl) -> String:
	var k := "far"; var bd := 20.0
	for e in en.list:
		if not e.alive: continue
		var d: float = (e.pos as Vector3).distance_to(pl.pos)
		if d < bd: bd = d; k = str(e.type)
	return k

## what is left at the end: each kind and how many
func _left(en) -> Dictionary:
	var d := {}
	for e in en.list:
		if e.alive: d[str(e.type)] = int(d.get(str(e.type), 0)) + 1
	return d

## where those left stand at the end (the first dozen)
func _where(en) -> Array:
	var out: Array = []
	for e in en.list:
		if e.alive and out.size() < 12: out.push_back([str(e.type), int(roundf(e.pos.x)), int(roundf(e.pos.y)), int(roundf(e.pos.z))])
	return out

## the toy to shoot and where: [foe, point, its radius, whether that is a weak part or a string], or [] with none in sight
func _pick(B: Dictionary, en, eye: Vector3, cur) -> Array:
	var best: Array = []; var bs := INF
	if cur != null and cur.alive and not bool(B.weak_parts):   # (the one it is on, while it is in sight: as a person keeps to it)
		var still: Array = _aim_point(B, en, cur, eye)
		if not still.is_empty(): return [cur, still[0], still[1], still[2]]
	for e in en.list:
		if not e.alive or e.ridden or e.tamed or e.caged: continue
		if str(e.type) == "matryoshka": _met_her = true
		if WaltzClock.game_t < float(_leave.get(e.sid, -1.0)): continue
		var d := eye.distance_to(e.pos)
		if d > SIGHT: continue
		var ap: Array = _aim_point(B, en, e, eye)
		if ap.is_empty(): continue
		var sc := d
		if str(B.dodge) == "rings": sc += float(e.hp) / 60.0   # (the average one as the fight bot: a tough one left till the smaller are down)
		if bool(B.weak_parts):
			if bool(ap[2]): sc -= 12.0                       # (an open weak part, a string: that one first)
			if str(e.k.get("verb", "")) != "": sc -= 6.0      # (one winding up a blow: before it lands)
			if not bool(ap[2]) and _waits(e): sc += float(SPARE.m)   # (its darts glanced off this one a moment ago: another first)
		if is_same(e, cur): sc -= 8.0                         # (stays on the one it is on, unless another pays far better)
		if sc < bs: bs = sc; best = [e, ap[0], ap[1], ap[2]]
	return best

## where on a toy the bot aims, its radius there, and whether that is a weak part (or a string) open to it now: [] when none
## of it is in sight. The skilled bot looks for the part that pays (the weak ones, a marionette's strings first; a top's sticker
## only from above, as it counts only so), the shot's first part along its line being that one; the others the body's middle
func _aim_point(B: Dictionary, en, e, eye: Vector3) -> Array:
	if bool(B.weak_parts):
		var best: Array = []; var bm := -1.0
		for p: Dictionary in (e.down_parts if e.downed else e.parts):
			if p.get("off", false): continue
			var id := str(p.id); var string := id.begins_with("s_")
			if not (bool(p.weak) or string): continue
			var c: Vector3 = en.part_centre(e, p)
			if p.has("o2"): c = c.lerp(en.part_end(e, p), 0.3 if string else 0.5)   # (a string: low on it, near the doll, in sight)
			var d := (c - eye).normalized()
			if id == "sticker" and d.y > -0.5: continue
			var m := float(p.mult) + (10.0 if string else 0.0)
			if m <= bm: continue
			if _first_part(en, e, eye, d).get("id", "") != id or not Phys.line_of_sight(eye, c): continue
			bm = m; best = [c, float(p.r) * float(e.scale), true]
		if not best.is_empty(): return best
	var mid := _aim_at(e)
	if Phys.line_of_sight(eye, mid): return [mid, maxf(float(e.R) * 0.6, 0.3), false]
	var top := Vector3(e.pos.x, e.pos.y + float(e.H) * 0.9, e.pos.z)
	if Phys.line_of_sight(eye, top): return [top, 0.3, false]
	return []

## the first of a toy's parts a ray meets (Enemies.raycast's sums, for that toy alone, leaving what it last met alone)
func _first_part(en, e, o: Vector3, d: Vector3) -> Dictionary:
	var best := INF; var bp := {}
	for p: Dictionary in (e.down_parts if e.downed else e.parts):
		if p.get("off", false): continue
		var pr: float = float(p.r) * float(e.scale); var t := -1.0
		if p.has("o2"): t = Enemies.ray_capsule(o, d, en.part_centre(e, p), en.part_end(e, p), pr)
		else:
			var oc: Vector3 = o - en.part_centre(e, p); var b := oc.dot(d); var cc := oc.length_squared() - pr * pr; var disc := b * b - cc
			if disc < 0.0: continue
			t = -b - sqrt(disc)
			if t < 0.0: t = -b + sqrt(disc)
		if t > 0.0 and t < best: best = t; bp = p
	return bp

## where a person aims: the middle of the body (its "body" part where it has one: a marionette's hangs 1.6 m over its feet,
## where it stands on its strings; else 0.6 of its height up, the middle itself for one that flies)
func _aim_at(e) -> Vector3:
	for p: Dictionary in (e.down_parts if e.downed else e.parts):
		if str(p.id) == "body" and not p.get("off", false): return main.enemies.part_centre(e, p)
	if e.fly: return Vector3(e.pos)
	return Vector3(e.pos.x, e.pos.y + float(e.H) * 0.6, e.pos.z)

var _side := {}
## the way out of the warnings that will strike soon (a ring, a line, a cone), on the floor: ZERO when none has it in reach.
## The skilled bot reads them all from their first beat, and gets out of the way of a top on its dash (1.110.0); the average one rings
## only, and later
func _escape(B: Dictionary, pl) -> Vector2:
	var how := str(B.dodge)
	if how == "none" or LivingFx.cur == null: return Vector2.ZERO
	var lead := 0.75 if how == "all" else 0.45
	var P := Vector2(pl.pos.x, pl.pos.z); var best := Vector2.ZERO; var soon := INF
	for w: Dictionary in LivingFx.cur._tels:
		var kind := str(w.kind)
		if kind == "glint" or (how == "rings" and kind != "ring"): continue
		var left := float(w.strike) - WaltzClock.game_t
		if left > lead or left < -0.2: continue
		var at: Vector3 = w.at; var A := Vector2(at.x, at.z); var r := float(w.r) + 0.9; var away := Vector2.ZERO
		if kind == "ring":
			if P.distance_to(A) < r: away = (P - A).normalized() if P.distance_to(A) > 0.05 else Vector2(1.0, 0.0)
		else:
			var to: Vector3 = w.to; var T := Vector2(to.x, to.z); var ax := T - A
			if ax.length() < 0.05: continue
			var u := ax.normalized(); var v := P - A; var along := v.dot(u); var n := Vector2(-u.y, u.x); var off := v.dot(n)
			var inside := false
			if kind == "line": inside = along > -1.0 and along < ax.length() + 1.0 and absf(off) < float(w.r) * 0.5 + 1.0
			else: inside = v.length() < r and absf(atan2(off, along)) < 0.87 + 0.2
			if inside:   # (to the side it first chose: a line still aimed at it, till its last beat, has it at the middle again)
				if not _side.has(w.id): _side[w.id] = 1.0 if off >= 0.0 else -1.0
				away = n * float(_side[w.id])
		if away != Vector2.ZERO and left < soon: soon = left; best = away
	if how == "all":   # (and out of the way of a top on its dash as it comes: it bends, and glances off things, past the line it drew)
		for e in main.enemies.list:
			if str(e.type) != "spintop" or not e.alive or str(e.k.get("verb", "")) != "rush" or not LivingFoes.due(e) or bool(e.k.hit_done): continue
			var u := Vector2(e.k.rdir.x, e.k.rdir.z); var v := P - Vector2(e.pos.x, e.pos.z); var n := Vector2(-u.y, u.x); var off := v.dot(n); var left := v.dot(u) / KsSpintop.DASH
			if left > -0.1 and left < 0.7 and absf(off) < float(e.R) + 0.9 and left < soon: soon = left; best = n * (1.0 if off >= 0.0 else -1.0)
	return best

## the matryoshka's shock running out along the floor about to reach the bot, or a big ring striking now it stands in: a jump
func _jump_now(pl) -> bool:
	if not pl.grounded: return false
	for s: Dictionary in KsMatryoshka._shocks:
		var at: Vector3 = s.at; var d := Vector2(pl.pos.x - at.x, pl.pos.z - at.z).length()
		var gap := d - float(s.r)
		if gap > 0.0 and gap < float(KsMatryoshka.SLAM.speed) * 0.12 + float(KsMatryoshka.SLAM.band) * 0.5 + Player.R: return true
	if LivingFx.cur != null:
		for w: Dictionary in LivingFx.cur._tels:
			if str(w.kind) != "ring" or float(w.r) < 5.0: continue
			var left := float(w.strike) - WaltzClock.game_t; var at: Vector3 = w.at
			if left < 0.08 and left > -0.05 and Vector2(pl.pos.x - at.x, pl.pos.z - at.z).length() < float(w.r) + 0.9: return true
	return false

## the nearest toy left on foot (those given up on for now aside, till their time is out): the walking grid searched from where
## the bot stands, each toy as far as its steps to the open floor by it. Those up where no floor within 3 m is reached (the
## sofa's seat, the piano's top) wait till none is left below, as a person leaves them for later; then the nearest of them
func _nearest(en, pl, skip: Dictionary):
	Phys.update_flow(pl.pos.x, pl.pos.z)
	var best = null; var bd := INF; var up = null; var ud := INF; var any = null; var ad := INF
	for e in en.list:
		if not e.alive or e.ridden or e.tamed or e.caged: continue
		var d: float = Vector2(e.pos.x - pl.pos.x, e.pos.z - pl.pos.z).length()
		if d < ad: ad = d; any = e
		if WaltzClock.game_t < float(skip.get(e.sid, -1.0)): continue
		var w := _walk_len(e.pos)
		if w < bd: bd = w; best = e
		elif w == INF and d < ud: ud = d; up = e
	return best if best != null else (up if up != null else any)


## the field just searched at a cell: its steps from where the search began (-1 none reach it, -2 blocked)
func _field(i: int, j: int) -> int:
	return int(Phys.nav_dist[(j + 1) * Phys._np + i + 1])

## the way on foot to a point: the field's steps to the open floor within 3 m of it, and on from there; INF when none is reached
func _walk_len(p: Vector3) -> float:
	var i0 := Phys.nav_i(p.x); var j0 := Phys.nav_i(p.z); var best := INF
	for j in range(maxi(j0 - 3, 0), mini(j0 + 3, Phys.nav_n - 1) + 1):
		for i in range(maxi(i0 - 3, 0), mini(i0 + 3, Phys.nav_n - 1) + 1):
			var f := _field(i, j)
			if f < 0: continue
			var cx := (i + 0.5) * Phys.nav_cs - Phys.nav_off; var cz := (j + 0.5) * Phys.nav_cs - Phys.nav_off
			best = minf(best, float(f) * Phys.nav_cs + Vector2(cx - p.x, cz - p.z).length())
	return best

## where on the floor to walk to see a toy: of the open cells the bot reaches on foot (the field just searched from it), the
## fewest steps away from which the eye (Player.EYE over the floor) sees its middle or its top, within VANTAGE_R of it: up on
## the piano's top a ballerina shows from 40 m back across the room, not from under the keys. Every other cell (a 2 m
## lattice), the nearest on foot first, at most 300 looked along; the floor nearest it when none shows it. Kept 3 s a toy
const VANTAGE_R := 45.0
var _van := {}
func _vantage(e) -> Vector2:
	var had = _van.get(e.sid)
	if had != null and WaltzClock.game_t < float(had[2]): return Vector2(float(had[0]), float(had[1]))
	var cand: Array[Vector3] = []
	for j in range(Phys.nav_i(e.pos.z - VANTAGE_R), Phys.nav_i(e.pos.z + VANTAGE_R) + 1, 2):
		for i in range(Phys.nav_i(e.pos.x - VANTAGE_R), Phys.nav_i(e.pos.x + VANTAGE_R) + 1, 2):
			var f := _field(i, j)
			if f < 0: continue
			var cx := (i + 0.5) * Phys.nav_cs - Phys.nav_off; var cz := (j + 0.5) * Phys.nav_cs - Phys.nav_off
			if Vector2(cx - e.pos.x, cz - e.pos.z).length() <= VANTAGE_R: cand.push_back(Vector3(cx, cz, float(f)))
	cand.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z < b.z)
	var mid := _aim_at(e); var top := Vector3(e.pos.x, e.pos.y + float(e.H) * 0.9, e.pos.z); var out := Vector2.INF
	for k in mini(cand.size(), 300):
		var c: Vector3 = cand[k]; var eye := Vector3(c.x, Player.EYE, c.y)
		if Phys.line_of_sight(eye, mid) or Phys.line_of_sight(eye, top): out = Vector2(c.x, c.y); break
	if out == Vector2.INF:
		var near: Array = _open_near(e.pos.x, e.pos.z, 3, false)
		out = Vector2(float(near[0]), float(near[1])) if not near.is_empty() else Vector2(e.pos.x, e.pos.z)
	_van[e.sid] = [out.x, out.y, WaltzClock.game_t + 3.0]
	return out

## the open cell of the walking grid nearest a point, within r cells: [x, z] of its middle, or [] (only cells the field just
## searched reaches, when `reached`)
func _open_near(x: float, z: float, r: int, reached: bool) -> Array:
	var i0 := Phys.nav_i(x); var j0 := Phys.nav_i(z); var best: Array = []; var bd := INF
	for j in range(maxi(j0 - r, 0), mini(j0 + r, Phys.nav_n - 1) + 1):
		for i in range(maxi(i0 - r, 0), mini(i0 + r, Phys.nav_n - 1) + 1):
			if Phys.nav_blocked[j * Phys.nav_n + i] != 0: continue
			if reached and _field(i, j) < 0: continue
			var cx := (i + 0.5) * Phys.nav_cs - Phys.nav_off; var cz := (j + 0.5) * Phys.nav_cs - Phys.nav_off
			var d := Vector2(cx - x, cz - z).length()
			if d < bd: bd = d; best = [cx, cz]
	return best

## the open cell with a way (_open_near's) nearest a point that shows from it at chest height, within r cells: the way out of a gap the
## grid counts shut all along (behind the radiator, whose foot is open for the eye but not for a person)
func _open_seen(p: Vector3, r: int) -> Array:
	var i0 := Phys.nav_i(p.x); var j0 := Phys.nav_i(p.z); var best: Array = []; var bd := INF
	for j in range(maxi(j0 - r, 0), mini(j0 + r, Phys.nav_n - 1) + 1):
		for i in range(maxi(i0 - r, 0), mini(i0 + r, Phys.nav_n - 1) + 1):
			if Phys.nav_blocked[j * Phys.nav_n + i] != 0 or _field(i, j) < 0: continue
			var cx := (i + 0.5) * Phys.nav_cs - Phys.nav_off; var cz := (j + 0.5) * Phys.nav_cs - Phys.nav_off; var d := Vector2(cx - p.x, cz - p.z).length()
			if d < bd and Phys.line_of_sight(Vector3(p.x, p.y + 1.4, p.z), Vector3(cx, p.y + 1.4, cz)): bd = d; best = [cx, cz]
	return best

## which way to walk to a toy: the walking grid's flow from where it shows (_vantage), read where the bot stands; stood where the grid counts shut (a corner as the sofa's back and the side table make, the grid
## keeping its half a metre off both), out to the nearest cell with a way; the grid put back to flow towards the player
## straight after, as the toys use it. Straight at it when there is no way at all
func _path_to(e, pl) -> Vector2:
	if e == null: return Vector2.ZERO
	var goal := _vantage(e)
	Phys.update_flow(goal.x, goal.y); var f: Vector2 = Phys.flow_dir(pl.pos.x, pl.pos.z)
	if f == Vector2.ZERO:
		var out: Array = _open_near(pl.pos.x, pl.pos.z, 2, true)
		if out.is_empty(): out = _open_seen(pl.pos, 14)
		if not out.is_empty(): f = Vector2(float(out[0]) - pl.pos.x, float(out[1]) - pl.pos.z).normalized()
	Phys.update_flow(pl.pos.x, pl.pos.z)
	if f == Vector2.ZERO: f = Vector2(e.pos.x - pl.pos.x, e.pos.z - pl.pos.z).normalized()
	return f
