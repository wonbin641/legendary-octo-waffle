extends "res://tests/fight.gd"
## Stage 5-2's balance ((다음 버전)): four bots fight the giant of lightning in the real game, by its own keys and mouse (the hands
## are tests/fight.gd's), each on three seeds, every fight in a game of its own (this scene again, with "-- --one=<bot> <seed>"):
##   skilled   one who has learnt him: 0.30 s to see what is told on the floor, then runs out of it; jumps four shocks of five; to a
##             sponge when the water comes. Shoots a leg, an arm, the arms while they are crossed, his head once it is open
##   average   0.55 s, walks out, jumps every other shock; shoots at his body and at nothing else, however often he stops it
##   careless  at his body too, from where it stands: it steps out of nothing, jumps nothing, stays in the water
##   listener  the careless one with the giant's wife in its ear (Guide): it knows of nothing itself, and does what she says 0.35 s
##             after she has begun: walks the way she names (or runs it, where she says so: it looks where it runs then, and shoots
##             nothing meanwhile) till it is out of what she meant, jumps, goes to her sponge, shoots at what she shows; told not to
##             stand it goes round him from then on, told that it is too near, farther off
## The skilled one has the one life a player has (1,000 health, a helmet and a whole vest; hurt, it breaks a crate) and when he has
## fallen it walks to his chest and opens it. The others cannot fall: what they lose is counted, and put back at once.
## An AR-7 and the dart pistol, as tests/fight.gd's bot has them. The bounds, each with its reason (what the bots do now in brackets):
##   the skilled one wins, chest and all, within 240 s on two seeds of three at least: he can be beaten by a person who reads him, and
##     it is a boss's fight, not a minute's (LEAST) nor a quarter of an hour's (2.0 to 2.2 minutes, on every seed)
##   the average one brings him down within 360 s on each seed: his crossed arms never make him safe, for they are used up by it (2.5 to
##     2.6 minutes), and a body shot at from the front has crossed them and cost him one at least
##   the careless one loses twice as much a minute as the skilled one at least, seed by seed, and more than a whole life in its first two
##     minutes: what he tells on the floor is worth the reading
##   the listener brings him down on each seed as the careless one does, and loses at most six tenths of what that one loses till then,
##     seed by seed; it has broken as many of his arms and legs at least, and needs at most half as long again: to do as she says is
##     worth it for one who can do nothing else (it loses 1,000 to 1,800 where the other loses 4,000 to 4,500, in 2.5 to 3.1 minutes
##     against 2.3 to 2.5; what still finds it is mostly the lightning that falls about it, on whose marks it may walk unseeing)
## About three minutes on four cores. Run with the large tests, and when what he does or what he can take changes.
## Run: godot --headless --path godot res://tests/giant_bots.tscn   (one: ... res://tests/giant_bots.tscn -- --one="skilled 1")

const BOTS := {
	"skilled":  {"plan": "learnt", "react": 0.30, "run": true,  "jump": 0.8, "wobble": 0.02, "lives": false, "secs": 240.0},
	"average":  {"plan": "body",   "react": 0.55, "run": false, "jump": 0.5, "wobble": 0.03, "lives": true,  "secs": 360.0},
	"careless": {"plan": "body",   "react": INF,  "run": false, "jump": 0.0, "wobble": 0.04, "lives": true,  "secs": 240.0, "stands": true},
	"listener": {"plan": "heard",  "react": INF,  "run": false, "jump": 0.0, "wobble": 0.04, "lives": true,  "secs": 240.0, "stands": true},
}
const SEEDS := [1, 2, 3]
const LEAST := 60.0
var R := RandomNumberGenerator.new()   # the hands' own (each bot and seed its own)
var pieces: Array = []

func _ready() -> void:
	OS.add_logger(watch); ledger = preload("res://tests/ledger.gd").new("bots"); var one := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--one="): one = a.substr(6)
		if a == "--relay": ledger.relay = true
	Store.ephemeral = true; Cloud.mute()
	if one == "": _all(); return
	main = load("res://main.tscn").instantiate(); add_child(main); main.set_process(false); main.set_physics_process(false)
	Store.save = Store.save0(); Store.save.owned = ["rifle"]; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]
	Store.save.items.helmet = 1; Store.save.items.vest = 10; Store.fix_save(); Store.settings.dev = false; Store.settings.god = false
	var w := one.split(" ")
	if w[0] == "listener": Store.save.cleared = [Store.ST_TOY_BATH]; Store.settings.guide = true   # (one who has found her, and has said yes to her)
	print("result " + JSON.stringify(_play(w[0], int(w[1])))); var v: Array = watch.verdicts(1)
	_harness("the bot \"%s\" heard no script error and no engine error that a check did not expect" % one, v[0][1], watch.said()); ledger.save(); get_tree().quit(1 if fails > 0 else 0)

# ---- every bot on every seed, a few games at once; then the bounds ----
func _pieces() -> Array: return pieces
func _worker() -> void:
	while true:
		_lock.lock(); var i := _next; _next += 1; _lock.unlock()
		if i >= pieces.size(): return
		var out := []; var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "res://tests/giant_bots.tscn", "--", "--one=" + str(pieces[i]), "--relay"], out, true)
		_lock.lock(); _out[pieces[i]] = [code, "\n".join(out)]; _lock.unlock()
func _all() -> void:
	for b: String in ["listener", "average", "careless", "skilled"]: for s: int in SEEDS: pieces.push_back("%s %d" % [b, s])   # (the longest first)
	var th: Array[Thread] = []; var res := {}
	for j in clampi(OS.get_processor_count() - 1, 1, 4): var t := Thread.new(); t.start(_worker); th.push_back(t)
	for t in th: t.wait_to_finish()
	for p: String in pieces:
		for line: String in str(_out[p][1]).split("\n"):
			if ledger.take(line): continue
			if line.begins_with("result "): res[p] = JSON.parse_string(line.substr(7)); print(p + ": " + line.substr(7))
			elif line.begins_with("FAIL "): print(line); fails += 1
		if not res.has(p) or int(_out[p][0]) != 0: _harness("the bot \"%s\" played to its end in its own game (exit %d)" % [p, int(_out[p][0])], false, str(_out[p][1]).right(800))
	var won := 0; var quick := false; var worn := true; var pays := true; var helps := true; var i1 := []; var i2 := []; var i3 := []; var i4 := []
	for s: int in SEEDS:
		var k: Dictionary = res.get("skilled %d" % s, {}); var a: Dictionary = res.get("average %d" % s, {}); var c: Dictionary = res.get("careless %d" % s, {}); var h: Dictionary = res.get("listener %d" % s, {})
		if k.get("cleared", false): won += 1; quick = quick or float(k.seconds) < LEAST
		worn = worn and bool(a.get("won", false)) and float(a.get("guards", 0)) > 0.0 and (a.get("lost", []) as Array).slice(0, 2).has(true)
		pays = pays and float(c.get("in_two", 0.0)) > 1000.0 and float(c.get("a_minute", 0.0)) >= 2.0 * float(k.get("a_minute", INF))
		var gone := func(d: Dictionary) -> int: return (d.get("lost", []) as Array).count(true)
		helps = helps and bool(h.get("won", false)) and bool(c.get("won", false)) and float(h.get("loss", INF)) <= 0.6 * float(c.get("loss", 0.0)) and gone.call(h) >= gone.call(c) and float(h.get("seconds", INF)) <= 1.5 * float(c.get("seconds", 0.0)); i4.push_back([s, "till he fell: listener %s in %s s, careless %s in %s s" % [h.get("loss"), h.get("seconds"), c.get("loss"), c.get("seconds")], "of his limbs: %d and %d" % [gone.call(h), gone.call(c)], h.get("heard")])
		i1.push_back([s, k.get("cleared"), k.get("seconds"), k.get("hp_left")]); i2.push_back([s, a.get("won"), a.get("seconds"), a.get("guards"), a.get("lost")]); i3.push_back([s, c.get("in_two"), "a minute: careless %s, skilled %s" % [c.get("a_minute"), k.get("a_minute")]])
	check("the giant of lightning's skilled bot (0.30 s to see a blow told, runs out of it, jumps four shocks of five; a leg, an arm, then his head) brings him down with the one life a player has, opens his chest and has the stage cleared within 240 s, not within a minute, on two seeds of three at least ((다음 버전))", won >= 2 and not quick, i1)
	check("the giant's average bot shoots at his body alone (0.55 s, walks out, jumps every other shock): he crosses his arms, loses one at least by it, and falls within 360 s on each of three seeds ((다음 버전))", worn, i2)
	check("the giant's careless bot (steps out of nothing, jumps nothing) loses more than a life in two minutes, and at least twice as much a minute as the skilled one, seed by seed: what he tells on the floor is worth the reading ((다음 버전))", pays, i3)
	check("the giant's wife in your ear is worth hearing (Guide): one who sees nothing coming and does as she says, 0.35 s after she has begun, brings him down for at most six tenths of what it costs the same one without her, with as many of his arms and legs broken at least and in half as long again at most, on each of three seeds ((다음 버전))", helps, i4)
	_harness("the run heard no script error and no engine error (its bots' games each heard their own)", watch.clean(), watch.said())
	ledger.save(); print("ALL OK" if fails == 0 else "%d FAILED" % fails); get_tree().quit(1 if fails > 0 else 0)

# ---- one bot, one seed ----
var bot := {}; var b: GiantBoss; var pl: Player; var wob := Vector2.ZERO; var crate = null; var shot := Vector3.INF; var side := 1.0; var side_t := 0.0; var stuck := 0.0; var blind := 0.0; var jumped := {}
func _play(who: String, sd: int) -> Dictionary:
	bot = BOTS[who]; seed(7000 + sd); R.seed = sd * 31 + BOTS.keys().find(who); main.command("start 19"); main.game.flow_budget = -1; b = GiantBoss.me; b.rng.seed = sd * 77; pl = main.player
	var g: Game = main.game; var t := 0.0; var last := pl.pos; var two := 0.0; var lost := func() -> float: return b.stats.keys().filter(func(k: String) -> bool: return k.begins_with("hurt_")).reduce(func(a: float, k: String) -> float: return a + float(b.stats[k]), 0.0)
	while t < float(bot.secs) and b.e.alive and main.state == "playing":
		t += DT; _load(); _sight(); _feet(); stuck = stuck + DT if pl.pos.distance_to(last) < 0.04 and _walks() else 0.0; last = pl.pos; main.tick(DT)
		if str(bot.plan) == "heard": main.hudd.update(DT)   # (the game's own hints go by: her calm words wait for them)
		if t <= 120.0: two = lost.call()
		if bool(bot.lives): pl.hp = pl.max_hp
	var loss := 0.0; var by := {}; var did := {}
	for k: String in b.stats:
		if k.begins_with("hurt_"): loss += float(b.stats[k]); by[k.substr(5)] = roundi(b.stats[k])
		elif k.begins_with("did_"): did[k.substr(4)] = int(b.stats[k])
	var out := {"bot": who, "seed": sd, "won": not b.e.alive, "seconds": snappedf(t, 0.1), "hp_left": roundi(pl.hp), "loss": roundi(loss), "in_two": roundi(two), "a_minute": snappedf(loss / maxf(t, 1.0) * 60.0, 0.1), "guards": int(b.stats.get("guards", 0)),
		"lost": Array(b.lost), "his": b.hp.map(func(x: float) -> int: return roundi(x)), "shots": g.stats.shots, "hits": g.stats.hits, "by": by, "did": did}
	if str(bot.plan) == "heard": out["heard"] = Guide.me.told.size()
	if not b.e.alive and not bool(bot.lives): out["cleared"] = _chest(60.0)
	_let_go(); main.command("menu"); return out
func _walks() -> bool: return WALK.any(func(k: int) -> bool: return keys.get(k, false))
## the blaster while it has darts, the pistol, whose darts never run out, when it has none
func _load() -> void:
	if main.guns.cur == "pistol" and int(main.guns.wstate.rifle.reserve) > 0: _tap(KEY_1)
	if int(main.guns.st().mag) > 0: return
	if main.guns.cur != "pistol" and int(main.guns.st().get("reserve", 1)) == 0: _tap(KEY_2)
	else: _tap(KEY_R)

# ---- what it shoots at (his six parts: 0 and 1 his arms, 2 and 3 his legs, 4 his body, 5 his head) ----
func _want() -> Array:
	if str(bot.plan) == "body": return [4]
	if str(bot.plan) == "heard": return [4, 5] if aim == 4 else ([5, 4] if aim == 5 else [aim, 4, 5])
	var there := func(i: int) -> bool: return not b.lost[i]
	var arm: Array = ([0, 1] if b.hp[0] <= b.hp[1] else [1, 0]).filter(there); var leg: Array = ([2, 3] if b.hp[2] <= b.hp[3] else [3, 2]).filter(there)
	if b.bare_t > 0.5 or b.arms() == 0 or (not b.raised and b.mv.guard < 0.3 and b.mind.busy()): return [5, 4]   # (nothing before his face)
	return (arm if b.raised else leg + arm) + [5, 4]
func _sight() -> void:
	if str(bot.plan) == "heard" and way_run and way_t > 0.0: _fire(false); return   # (it looks where it runs)
	var eye: Vector3 = main.cam.global_position; shot = Vector3.INF; var r := 1.0
	if pl.hp >= 700.0 or (crate != null and crate.dead): crate = null
	if pl.hp < 550.0 and crate == null and b.mind.act.is_empty() and b.storm.waves.is_empty():   # (hurt, and he is between two blows: the nearest crate in sight)
		var bd := 34.0
		for c in main.world.crates: if not c.dead and c.y < 4.0: var d := Vector3(c.x, c.y + 0.6, c.z).distance_to(eye); if d < bd and Phys.line_of_sight(eye, Vector3(c.x, c.y + 1.3, c.z)): bd = d; crate = c
	if crate != null: shot = Vector3(crate.x, crate.y + 0.6, crate.z); r = 0.5
	else:
		for w: int in _want():
			for q: Dictionary in b.e.parts:
				if q.pool != w or q.off: continue
				var c: Vector3 = (q.o as Vector3) + b.e.pos; if q.has("o2"): c = c.lerp((q.o2 as Vector3) + b.e.pos, 0.5)
				if Phys.line_of_sight(eye, c - (c - eye).normalized() * (float(q.r) + 0.3)): shot = c; r = float(q.r); break
			if shot != Vector3.INF: break
	blind = 0.0 if shot != Vector3.INF else blind + DT
	if shot == Vector3.INF: _fire(false); return
	var to := shot - eye; wob = wob.lerp(Vector2(R.randfn(), R.randfn()) * float(bot.wobble), 0.08)
	var dy := wrapf(atan2(-to.x, -to.z) + wob.x * 4.0 - pl.yaw, -PI, PI); var dp := asin(clampf(to.y / maxf(to.length(), 0.001), -1.0, 1.0)) + wob.y * 4.0 - pl.pitch
	_turn(pl, dy, dp); var on := Vector2(dy, dp).length() < clampf(r / to.length() * 1.1, 0.01, 0.12)
	if on and not bool(main.guns.w().get("auto", false)): on = not _held   # (the pistol, a pull a dart)
	_fire(on)

# ---- where it goes ----
static func _free(p: Vector3) -> bool: return Phys.collide_at(p.x, p.y + 0.35, p.z, 0.36, 1.5) == null and absf(p.x) < 68.0 and p.z < 68.0 and p.z > -40.0
## the shortest way out of a mark on the floor, of sixteen
func _out_of(m: Dictionary, u: Vector3) -> Vector3:
	var best := Vector3.ZERO; var bs := INF
	for k in 16:
		var a := TAU * k / 16.0; var v := Vector3(sin(a), 0, cos(a)); var l := 0.5
		while l < 14.0 and GiantStorm.on_mark(m, u + v * l, 0.8): l += 0.5
		if not _free(u + v * minf(l, 2.0)) or not _free(u + v * l): l += 6.0
		if l < bs: bs = l; best = v
	return best
func _feet() -> void:
	var u := pl.pos; var S := b.storm; var off := Vector3(u.x - b.e.pos.x, 0, u.z - b.e.pos.z); var d0 := off.length(); off /= maxf(d0, 0.01); var see := float(bot.react); var run := false
	side_t -= DT
	if side_t <= 0.0: side_t = R.randf_range(1.0, 2.6); side = -side
	var walk := Vector3(off.z, 0, -off.x) * (0.0 if bot.has("stands") else side) + off * (1.0 if d0 < 20.0 else -1.0 if d0 > 30.0 else 0.0)   # (round him, 20 to 30 m off)
	if str(bot.plan) == "heard":
		_hear()
		if way_t <= 0.0 and way_t > -2.0 and way != Vector3.ZERO and S.marks.any(func(m: Dictionary) -> bool: return m.on and m.has("her") and GiantStorm.on_mark(m, u, 0.4)): way_t = DT   # (told to get out of it, it goes on till it is)
		if stuck > 0.4: turns = -turns; strafe = -strafe; stuck = 0.0
		var on := Vector3(cos(pl.yaw), 0, -sin(pl.yaw)) * strafe if strafe_t > 0.0 else (Vector3(off.z, 0, -off.x) * turns + off * (1.0 if far and d0 < 20.0 else 0.0) if turns != 0.0 else (walk if blind > 3.0 else Vector3.ZERO))
		_go(way if way_t > 0.0 else on, way_run and way_t > 0.0); return
	if blind > 1.5: walk = -off   # (nothing of him in sight, from under something: out to where he is)
	for m: Dictionary in S.marks:
		if m.on and m.t >= see and absf(u.y - (m.at as Vector3).y) < 3.5 and GiantStorm.on_mark(m, u, 0.9): walk = _out_of(m, u); run = bool(bot.run); break
	if S.flooded() and S.water > see + 0.3 and (S.live or S.water < S.dry_t + 0.2):
		var to := Vector3.INF
		for p: Vector3 in b.dry.pos: if to == Vector3.INF or Vector2(p.x - u.x, p.z - u.z).length() < Vector2(to.x - u.x, to.z - u.z).length(): to = p
		walk = Vector3(to.x - u.x, 0, to.z - u.z); run = bool(bot.run) and walk.length() > 3.0
		if walk.length() < 0.8: walk = Vector3.ZERO
	elif crate != null and Vector2(shot.x - u.x, shot.z - u.z).length() > 6.0: walk = shot - u
	for l in main.loot.list: if pl.hp < 900.0 and str(l.get("kind", "")) == "hp" and Vector2(l.g.position.x - u.x, l.g.position.z - u.z).length() < 16.0 and S.marks.is_empty() and not S.flooded(): walk = Vector3(l.g.position.x - u.x, 0, l.g.position.z - u.z)
	_go(walk, run)
	for w: Dictionary in S.waves:   # (a shock along the floor: over it, or not in time)
		var d := Vector2(u.x - w.at.x, u.z - w.at.z).length() - float(w.r)
		if not jumped.has(w) and d > 0.0 and d < float(w.v) * 0.24 + 1.0 and float(w.r) + d < float(w.to) + 1.0 and pl.grounded:
			jumped[w] = true
			if R.randf() < float(bot.jump): _tap(KEY_SPACE)
## ---- one who sees nothing coming, and has the giant's wife in its ear (Guide): 0.35 s after she has begun it does as she says
const HEARD := 0.35
var aim := 4; var way := Vector3.ZERO; var way_t := 0.0; var way_run := false; var _done := -1
var strafe := 0.0; var strafe_t := 0.0; var turns := 0.0; var far := false   # on to that side for a while; round him, which way; and farther off
func _hear() -> void:
	way_t -= DT; strafe_t -= DT; var G := Guide.me
	if G == null or G.now.is_empty() or float(G.now.t) < HEARD or _done == G.told.size(): return
	_done = G.told.size(); var n: Dictionary = G.now; var k := str(n.key); var a := Vector3(-sin(pl.yaw), 0, -cos(pl.yaw)); var r := Vector3(cos(pl.yaw), 0, -sin(pl.yaw))
	match k:
		"dodge":
			var to := {"left": -r, "right": r, "back": -a, "ahead": a}; var w = GuideRules.WAY.find_key(n.text); if w == null: w = GuideRules.RUN.find_key(n.text)
			way = to.get(w, -a); way_t = 1.5; way_run = str(n.text).contains("달리")
		"jump": _tap(KEY_SPACE)
		"sponge": way = (n.at as Vector3) - pl.pos; way_t = 4.0; way_run = false
		"rain":   # (on to that side for as long as it lasts, its eyes on him; or running, where she knows no side)
			strafe = -1.0 if str(n.text).begins_with("왼쪽") else (1.0 if str(n.text).begins_with("오른쪽") else 0.0); strafe_t = 4.0 if strafe != 0.0 else 0.0
			if strafe == 0.0: way = r; way_t = 3.5; way_run = true
			elif turns != 0.0: turns = strafe   # (and round him that way afterwards)
		"round", "far", "flop":
			far = far or k == "far"
			if turns == 0.0: turns = 1.0 if R.randf() < 0.5 else -1.0
		"out": way = Vector3(b.e.pos.x - pl.pos.x, 0, b.e.pos.z - pl.pos.z); way_t = 2.0; way_run = true
		"guard": aim = 5 if b.arms() == 1 else (0 if b.hp[0] <= b.hp[1] else 1)
		"leg": aim = 2 if b.hp[2] <= b.hp[3] else 3
		"open", "face", "bare", "kneel": aim = 5
		_: if k.begins_with("almost") or k.begins_with("next"): aim = int(k.right(1))
## that way over the floor by the four keys, whatever way it looks; running, it looks where it runs
func _go(v: Vector3, run: bool) -> void:
	v.y = 0.0
	if v.length() > 0.1 and pl.grounded and not _free(pl.pos + v.normalized() * 1.2):   # (something in the way: round it, or over it)
		if stuck > 0.3: v = v.rotated(Vector3.UP, 1.2 * side)
		if stuck > 0.8: _tap(KEY_SPACE)
	if run and v.length() > 0.1: _fire(false); _turn(pl, wrapf(atan2(-v.x, -v.z) - pl.yaw, -PI, PI), 0.0)
	var n := v.normalized() if v.length() > 0.1 else Vector3.ZERO; var f := n.dot(Vector3(-sin(pl.yaw), 0, -cos(pl.yaw))); var r := n.dot(Vector3(cos(pl.yaw), 0, -sin(pl.yaw)))
	_key(KEY_W, f > 0.38); _key(KEY_S, f < -0.38); _key(KEY_D, r > 0.38); _key(KEY_A, r < -0.38); _key(KEY_SHIFT, run and f > 0.38)
func _key(code: Key, down: bool) -> void:
	if code != KEY_SHIFT: super(code, down); return
	if keys.get(code, false) == down: return
	keys[code] = down; var e := InputEventKey.new(); e.physical_keycode = code; e.keycode = code; e.pressed = down; Input.parse_input_event(e); Input.flush_buffered_events()
## he has fallen: along the walking grid to his chest, and so out of the stage
func _chest(secs: float) -> bool:
	var g: Game = main.game; _fire(false); var last := pl.pos; var card := []
	for i in int(secs / DT):
		if g.ended or main.state != "playing": break
		var way := Vector3.ZERO
		if main.reward.on() and card.is_empty(): main.hudd.update(DT); card = [main.card_ui.get_index() > main.hud.get_index(), main.hudd.toy.nodes.size(), main.hudd.toy.nodes.values().all(func(n: Control) -> bool: return main.hud.is_ancestor_of(n))]   # (the new gun's card: over the clock and the boards, which are pieces of the HUD of their own)
		if not main.loot.chests.is_empty():
			var c: Dictionary = main.loot.chests[0]; var at := Vector3(c.x, 0, c.z); Phys.update_flow(at.x, at.z); var f := Phys.flow_dir(pl.pos.x, pl.pos.z); way = at - pl.pos if f == Vector2.ZERO or at.distance_to(pl.pos) < 3.0 else Vector3(f.x, 0, f.y); Phys.update_flow(pl.pos.x, pl.pos.z)
		_go(way, true); stuck = stuck + DT if pl.pos.distance_to(last) < 0.04 and _walks() else 0.0; last = pl.pos; main.tick(DT)
	if card.size() < 3 or not card[0] or int(card[1]) < 6 or not card[2]: print("the new gun's card does not lie over the HUD's pieces: ", card); return false
	return g.ended and g.result == "clear"
