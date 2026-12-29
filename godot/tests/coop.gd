extends "res://tests/bench.gd"
## 협동 (1.112.0, the owner's C-36) played: this is ONE of the copies of the game; tests/coop.sh starts two to four of them at once on
## this computer, joined as friends' computers are (Coop, over ENet), each played by the auto-player (tests/fight.gd's bot) with a
## save of its own. Not checks by itself: each copy writes down what it saw four times a second, and tests/coop_apart.py lays them side
## by side (how far apart the same enemy stands, who is dead on one copy and not on another, the money, the coins, the records).
##   -- --me=0 --n=3 --stage=1 --secs=30 --port=24707 --log=a.json        (seat 0 is the host)
##   --late=40 --lose=2   a bad line: ms on the way, of a hundred lost       --immortal   nobody is hurt
##   --do="5:1:die;7:1:coin;12:0:pause;20:2:leave"   at 5 s of the fight seat 1 falls, and so on (see _act)
##   --relay=ws://127.0.0.1:8787   not straight to each other but over the internet's relay (node server/test/coop.test.mjs --serve=8787)
##   --accounts=http://127.0.0.1:8790   the account server (server/src, as tests/coop_check.js runs it here): each of them signs up there (1.120.0)
##   --give=5000,2   what the host hands each of them in the 내무반 before the start, theirs to keep, and --back=1000,1 what each hands him after it: from
##   account to account, so with --accounts       --look   nobody plays: they stand there (--still=0,2: these do not)
##   --near=6   they go on to within so many metres of what they shoot at (26; a flamethrower needs it)
##   --fast=4   the fight four times as fast as the clock (only where a frame's work is small: 최종장1), the seconds then the fight's
##   --coins=9   each of them has so many of his own, and uses one two seconds after he falls (what he used is in the log: how hard it was)
##   --mode=hard   the host's game in 하드모드       --guns=1,2 --men=1   최종장1's Vulcans that are his, and the men for them
##   --race=dwarf   stage 6: the people the host has chosen (elf)
##   --draw=8,14,20 --shot=/tmp/p   pictures at those seconds (needs a window): /tmp/p-0-8.png
var log_ := {"track": [], "said": [], "acts": []}; var acts: Array = []; var me := 0; var n_ := 2; var t0 := 0; var due_shots: Array = []

func _ready() -> void:
	if "--parse" in OS.get_cmdline_user_args(): load("res://main.tscn"); get_tree().quit(); return   # (only whether every script can be read)
	OS.add_logger(watch); Store.ephemeral = true; Cloud.mute()
	o.merge({"me": "0", "n": "2", "port": str(CoopWire.PORT), "late": "0", "lose": "0", "log": "", "do": "", "give": "", "back": "", "shot": "", "gun": "rifle"}, true)
	for a: String in OS.get_cmdline_user_args():
		var i := a.find("="); o[a.substr(2, i - 2) if i > 0 else a.substr(2)] = a.substr(i + 1) if i > 0 else "1"
	me = int(o.me); n_ = int(o.n); if o.has("still") and str(me) in str(o.still).split(","): o.look = "1"
	Engine.max_fps = 60; CoopWire.relay = str(o.get("relay", ""))
	for x: String in str(o.do).split(";", false): var q := x.split(":"); if int(q[1]) == me: acts.push_back([float(q[0]), q[2], q[3] if q.size() > 3 else ""])
	if o.has("draw"): due_shots = Array(str(o.draw).split(",")).map(func(s: String) -> float: return float(s))
	main = load("res://main.tscn").instantiate(); add_child(main); await get_tree().process_frame
	Store.save = Store.save0(); var gs: PackedStringArray = str(o.gun).split(",")
	if me == 0:
		if o.has("mode") and str(o.mode) != Store.mode(): Store.set_mode(str(o.mode))
		if o.has("guns"): Store.save.flak = {"guns": Array(str(o.guns).split(",", false)).map(func(x: String) -> int: return int(x)), "men": int(o.get("men", "0"))}
		Store.save.owned = Array(gs); Store.save.loadout = [gs[0], "pistol", null, null, null, null, null]; Store.save.money = 100000; Store.save.items.vest = 10; Store.save.items.helmet = 1
		if gs.size() > 1: Store.save.loadout[1] = gs[1]
		if Store.realm(int(o.stage)) != "": Store.save.law = Law.blank(); Store.save.law.race = str(o.get("race", "elf"))
	else:   # (one of the others: his own guns, one of them his alone, the other as he has fitted and painted it, 1.119.0)
		Store.save.money = 777 + me; Store.save.owned = Array(gs) + ["sniper"]; Store.save.loadout = [gs[0], "pistol" if gs.size() < 2 else gs[1], null, "sniper", null, null, null]; Store.save.custom = {gs[0]: {"sight": "holo", "muzzle": "none", "under": "none", "paint": ["", "pink", "olive", "blue"][me]}}
	Store.fix_save()
	if o.has("coins"): Store.save.coin.d0 = Store.today() - maxi(0, int(o.coins) - Store.COIN_START); Store.save.coin.use = {"test": maxi(0, Store.COIN_START - int(o.coins))}
	Store.fix_save(); Store.settings.coopName = ["방장", "가나", "다라", "마바"][me]; Store.settings.hero = ["man", "woman", "man", "woman"][me]; Store.settings.dev = false; Store.settings.god = false
	if o.has("accounts"):
		for i in 3: await get_tree().process_frame   # (a request's time is counted in frames, and the first is as long as the whole loading was)
		Cloud.store_key = "coop_account"; Cloud.base = str(o.accounts); Cloud.rounds = 300; Cloud._forget(); var up: Dictionary = await Cloud.sign_up("copy_%s_%d" % [o.port, me], "pass word 1")
		if not bool(up.ok): print("%d: never met: no account: %s" % [me, up])
	log_.me = me; log_.id = Cloud.id; log_.before = {"money": Store.purse(), "coins": Store.coins(), "cleared": Store.save.cleared.duplicate(), "guns": [Store.save.owned.duplicate(), Store.save.loadout.duplicate()]}; log_.look = Custom.told()
	main.look_mode = "drag"; main.guns.look_mode = "drag"   # (no window to lock the mouse in)
	main.command("gfx " + str(o.level)); main.set_process(false); Coop.changed.connect(func(w: String) -> void: log_.said.push_back(w))
	if not await _meet(): print("%d: never met: %s '%s'" % [me, Coop.state, Coop.last_why]); _write(); get_tree().quit(1); return
	if not due_shots.is_empty(): RenderingServer.render_loop_enabled = false
	await _together(float(o.secs)); _write(); get_tree().quit()

func _step() -> void:
	main._process(clampf((Time.get_ticks_usec() - _t1) / 1e6, 0.001, 0.1)); _t1 = Time.get_ticks_usec(); await get_tree().process_frame
var _t1 := 0
func _until(ok: Callable, secs := 20.0) -> bool:
	var a := Time.get_ticks_msec(); _t1 = Time.get_ticks_usec()
	while not ok.call():
		if Time.get_ticks_msec() - a > secs * 1000.0: return false
		await _step()
	return true
func _all_in() -> bool: return Coop.count() == n_
## (after a stage) all of us who are left stand in the 내무반, as this copy sees it
func _at_home() -> bool: return main.co.camp != null and main.co.camp.crew.pals.size() == Coop.count() - 1
func _in_room() -> bool: return Coop.state == "room" and Store.away
func _off() -> bool: return Coop.crew != null and Coop.crew.live and main.state == "playing"
func _ready_all() -> bool: return Coop.all_ready()
func _skipping() -> bool:
	if main.state == "cutscene": main.cut.skip()
	return _off()

func _meet() -> bool:
	if me == 0:
		var bad := Coop.open_room(int(o.port))
		if bad != "": print("host: ", bad); return false
		if CoopWire.relay != "": Coop.code = "%06d" % int(o.port); Coop.finder.shut(); Coop.finder = null
	else:
		for k in 20:   # (the host's copy may be up later than this one)
			if Coop.state == "": Coop.join("127.0.0.1:" + str(o.port) if CoopWire.relay == "" else "%06d" % int(o.port))
			if await _until(_in_room, 1.5 if CoopWire.relay == "" else 4.0): break
			if Coop.state != "call": continue
	Coop.wire.late = float(o.late); Coop.wire.lose = float(o.lose)
	if me == 0:
		if not await _until(_all_in, 25.0): return false
		if str(o.give) != "":
			var g := str(o.give).split(",")
			for s in range(1, n_): if not await _hand(s, int(g[0]), int(g[1])): return false
		if not await _until(_ready_all, 10.0): return false
		log_.start = {"money": Store.purse(), "coins": Store.coins()}; var no := Coop.start(int(o.stage))
		if no != "": print("host: ", no); return false
	else:
		if not await _until(_in_room, 5.0): return false
		var g := str(o.give).split(","); await _until(func() -> bool: return str(o.give) == "" or (Store.purse() >= int(log_.before.money) + int(g[0]) and Store.coins() >= int(log_.before.coins) + int(g[1])), 5.0)
		log_.start = {"money": Store.purse(), "coins": Store.coins()}; Coop.set_ready(true)
	return await _until(_skipping, 40.0)
## (as the giving sheet does it: whose account he is, what may go there today, and over it goes)
func _hand(s: int, money: int, coin: int) -> bool:
	Coop.ask_account(s)
	if not await _until(func() -> bool: return Coop.accounts.has(s), 5.0): print("%d: never met: whose account seat %d is, he does not say" % [me, s]); return false
	var may: Dictionary = await Cloud.give_room(str(Coop.accounts[s])); var no: String = await Coop.give(s, money, coin, may) if bool(may.ok) else str(may.error)
	if no != "": print("%d: never met: nothing handed over to seat %d: %s" % [me, s, no])
	return no == ""

func _together(secs: float) -> void:
	var g = main.game; var pl = main.player; var en = main.enemies; var c: Crew = Coop.crew; t0 = Time.get_ticks_usec(); _t1 = t0; var ms := PackedFloat32Array(); var was := -1; var i := 0
	var path_t := 0.0; var path := Vector2.ZERO; var side := KEY_A; var side_t := 0.0; var last := Vector3.ZERO; var stuck := 0.0; var up0 := Coop.wire.up; var down0 := Coop.wire.down; var pk0 := Coop.wire.packs
	log_.me = Coop.me   # (the seat: they need not come in in the order of their numbers)
	if g.rm != null: g.rm.log_on = true
	var fast := float(o.get("fast", "1")); Engine.time_scale = fast; Engine.max_fps = roundi(60 * fast)
	log_.n = en.list.size(); log_.goal = g.goal; log_.hp = en.list.slice(0, 12).map(func(e) -> float: return e.max_hp); log_.pay = 0
	while (Time.get_ticks_usec() - t0) * fast < secs * 1e6 and Coop.crew == c:
		var now := Time.get_ticks_usec(); var dt := clampf((now - _t1) * fast / 1e6, 0.001, 0.1); _t1 = now; i += 1; var t := (now - t0) * fast / 1e6
		if o.has("fast") and g.ended: break
		while not acts.is_empty() and t >= float(acts[0][0]): var a: Array = acts.pop_front(); log_.acts.push_back([snappedf(t, 0.01), a[1]]); _act(str(a[1]), str(a[2]))
		if Coop.crew != c: break
		if o.has("immortal"): pl.invuln = 9.0; g.infected = false; g.poison_t = 0.0
		if o.has("immortal") and g.rm != null and g.rm.me != null and g.rm.me.alive: g.rm.me.inv = 9.0
		if o.has("coins") and main.state == "cont" and main.cont_age > 2.0: main.cont_use()
		if main.world.airbase != null: _man_gun(dt)
		elif main.world.field != null: _on_foot(dt)
		elif g.rm != null: g.rm.auto = not o.has("look")   # (stage 6: the realm's own auto-player)
		elif main.state == "playing" and not g.ended and not o.has("look"):
			var eye: Vector3 = main.cam.global_position; var e = _hunted(en, eye) if i % 6 == 0 or cur == null or not cur.alive else cur
			if int(main.guns.st().mag) == 0: _tap(KEY_R)
			if e != null:
				var to: Vector3 = _aim_at(e) - eye
				_turn(pl, wrapf(atan2(-to.x, -to.z) - pl.yaw, -PI, PI), asin(clampf(to.y / maxf(to.length(), 0.001), -1.0, 1.0)) - pl.pitch)
				_fire(true); _key(KEY_W, to.length() > float(o.get("near", "26")) and main.world.rampart == null); side_t -= dt
				if side_t <= 0.0: side_t = 1.4; _key(side, false); side = KEY_D if side == KEY_A else KEY_A; _key(side, true)
			else:
				_fire(false); _key(KEY_A, false); _key(KEY_D, false); path_t -= dt
				if path_t <= 0.0: path_t = 0.5; path = _path_to_nearest(en, pl)
				if path != Vector2.ZERO and main.world.rampart == null: _turn(pl, wrapf(atan2(-path.x, -path.y) - pl.yaw, -PI, PI), -pl.pitch); _key(KEY_W, true)
				else: _key(KEY_W, false)
			stuck = stuck + dt if (pl.pos as Vector3).distance_to(last) < 0.01 and keys.get(KEY_W, false) else 0.0
			if stuck > 0.6: stuck = 0.0; _tap(KEY_SPACE)
			last = Vector3(pl.pos)
		elif main.state == "cutscene": main.cut.skip()
		var a := Time.get_ticks_usec(); main._process(dt); ms.push_back((Time.get_ticks_usec() - a) / 1000.0)
		if not due_shots.is_empty() and t >= float(due_shots[0]): await _shot(int(due_shots.pop_front()))
		var q := int(Time.get_unix_time_from_system() * 4.0 * fast)
		if q != was and Coop.crew == c: was = q; _note_down(q, c)
		await get_tree().process_frame
	if g.rm != null: _notes(g.rm)
	_let_go(); var w := (Time.get_ticks_usec() - t0) * fast / 1e6; Engine.time_scale = 1.0; Engine.max_fps = 60
	log_.work = _spread(ms); log_.secs = snappedf(w, 0.1); log_.frames = ms.size(); log_.state = main.state; log_.result = g.result; log_.stats = g.stats.duplicate(); log_.conts = g.conts; log_.kills = g.kills; log_.crew = c.stats
	if Coop.wire != null: log_.up = snappedf((Coop.wire.up - up0) / w / 1024.0, 0.1); log_.down = snappedf((Coop.wire.down - down0) / w / 1024.0, 0.1); log_.packs = snappedf((Coop.wire.packs - pk0) / w, 0.1)
	if Coop.state == "fight" and str(o.get("stay", "")) == "": main.co.home(); await _until(_at_home, 6.0)
	log_.back = {"state": Coop.state, "home": [main.state, main.game.stage, main.ui.cur, main.co.camp.crew.pals.size() if main.co.camp != null else -1, Coop.count() - 1], "money": Store.purse(), "coins": Store.coins(), "seats": Coop.seats.duplicate(true)}
	if str(o.back) != "":   # (in the 내무반 after the stage: some of it to the host)
		var b := str(o.back).split(",")
		if Coop.guest(): log_.back.gave = await _hand(0, int(b[0]), int(b[1]))
		else: await _until(func() -> bool: return Store.coins_got() >= int(b[1]) * (n_ - 1), 6.0)
	await _until(func() -> bool: return false, 1.0 if me > 0 else 2.0)
	if Coop.state != "": Coop.leave()
	log_.after = {"money": Store.purse(), "coins": Store.coins(), "cleared": Store.save.cleared.duplicate(), "rec": Store.save.get("rec", {}), "crew": Store.save.get("crew", {}), "away": Store.away, "guns": [Store.save.owned.duplicate(), Store.save.loadout.duplicate()]}

## 최종장1: at the Vulcan, with tests/raid_bot.gd's hand (--skill=0..1; --stay: in the seat while its belt is changed as well): whom, by how near they
## are to doing harm (each of us sees it a little differently, so that all do not go for the same one); the crosshair after the mark; off to
## a loaded gun with nobody at it while his own has none
var _gt = null; var _gr := 0.0; var _gn := 0.0; var _goff := Vector2.ZERO; var _gwas := Vector2.ZERO; var _gon = null; var _grate := Vector2.ZERO; var _gto: Mount = null; var _gway: Array = []; var GR := RandomNumberGenerator.new()
func _man_gun(dt: float) -> void:
	var raid: AirRaid = main.world.airbase.raid; var seat := raid.seat; var pl: Player = main.player; var skill := float(o.get("skill", "0.7"))
	if main.state != "playing" or main.game.ended or o.has("look"): _fire(false); _key(KEY_W, false); return
	_gr -= dt; _gn -= dt
	if _gt == null or not _gt.live or _gr <= 0.0:
		_gr = 0.9; var best = null; var b := 1e9
		for f in raid.list:
			if not f.live or (_hunt != "" and f.kind != _hunt): continue
			var d: float = f.at.distance_to(pl.pos); if d > ((1900.0 if f.heavy else 1500.0) if seat.on else 240.0): continue
			var s: float = d * (0.45 if f.kind == "msl" else 0.6 if f.state == "dive" else 1.6 if f.heavy else 1.4 if f.kind == "man" else 1.0) * (0.75 if f == _gt else 1.0) * (0.75 + 0.5 * fposmod(sin(f.id * 12.9898 + Coop.me * 78.233) * 43758.5, 1.0))
			if s < b: b = s; best = f
		if best != _gt:
			_goff = Vector2(GR.randf_range(-1, 1), GR.randf_range(-1, 1)) * lerpf(0.16, 0.05, skill); _gt = best
			if best != null: _gn = lerpf(1.1, 0.2, skill) * (1.0 if Flak.dir(pl.yaw, pl.pitch).angle_to((best.at - seat.you()).normalized()) > 0.7 else 0.4)
	_goff *= exp(-dt * lerpf(1.6, 4.0, skill)); var fire := false
	if seat.on and seat.reload_t <= 0.0 and raid.lull() > 0.0 and seat.belt < 560: seat.want_reload(); seat.want_reload()
	if _to_vulcan(seat, raid, pl, dt): _fire(false); return
	if _gt != null and _gn <= 0.0:
		var there: Vector3 = seat.lead if seat.lead_on == _gt else _gt.at; var d := (there - seat.you()).normalized(); var at := Vector2(atan2(-d.x, -d.z), asin(clampf(d.y, -1, 1)))
		_grate = _grate.lerp(Vector2(wrapf(at.x - _gwas.x, -PI, PI), at.y - _gwas.y) / dt, 0.2) if _gon == _gt else Vector2.ZERO
		_gwas = at; _gon = _gt; var hand := 1.0 - pow(1.0 - lerpf(0.12, 0.3, skill), dt * 30.0); var ahead := _grate.limit_length(1.2) * ((1.0 - hand) / hand * dt) * minf(1.0, skill + 0.15); var sp := lerpf(1.6, 4.2, skill) * dt
		pl.yaw += clampf(wrapf(at.x + _goff.x + ahead.x - pl.yaw, -PI, PI) * hand, -sp, sp); pl.pitch += clampf((at.y + _goff.y + ahead.y - pl.pitch) * hand, -sp, sp)
		fire = seat.lead_on != null and seat.near() < lerpf(0.05, 0.03, skill) and seat.heat < 0.9 and _gt.at.distance_to(pl.pos) < 1300.0 if seat.on else Flak.dir(pl.yaw, pl.pitch).angle_to(d) < 0.05
		if (_gt.heavy or raid.pointed() != null) and raid.can_call(): raid.call_crew()
	_fire(fire)
func _to_vulcan(seat: Flak, raid: AirRaid, pl: Player, dt: float) -> bool:
	if o.has("stay"): return false
	var free: Mount = null; var near := 1e9
	for m: Mount in seat.ab.posts:
		if not m.owned or m.man != null or m.by >= 0 or m.reload_t > 0.0 or m.belt < 150 or (seat.on and m == seat.gun): continue
		var d := absf(m.at.x - pl.pos.x); if d < near: near = d; free = m
	if seat.on:
		if seat.reload_t > 1.5 and free != null: seat.press(); _gto = null
		return false
	if free == null: _gto = null; _key(KEY_W, false); return false
	if free != _gto: _gto = free; _gway = Airbase.path(pl.pos, _gto.at + Vector3(0, 0, Flak.BACK))
	while not _gway.is_empty() and Vector2(_gway[0].x - pl.pos.x, _gway[0].z - pl.pos.z).length() < 0.5: _gway.pop_front()
	if _gway.is_empty():
		_key(KEY_W, false)
		if seat.here() == _gto: seat.press()
		return false
	var h: Vector3 = _gway[0] - pl.pos; var off := wrapf(atan2(-h.x, -h.z) - pl.yaw, -PI, PI); pl.yaw += clampf(off, -5.0 * dt, 5.0 * dt); pl.pitch = move_toward(pl.pitch, 0.0, 2.0 * dt); _key(KEY_W, absf(off) < 0.5); return true

## 최종장2: on his feet, with tests/ground_bot.gd's hand in short (--skill): whom he sees, the nearest first (each of us sees it a little
## differently); behind something when he is hit, up for a burst and down for a breath; else to where something is to be done, or to
## rounds and health when he is short of them, and at it with his hands
var _fm: Skirmish.Man = null; var _fway := PackedVector2Array(); var _fi := 0; var _fgoal := Vector3.INF; var _fhp := 0.0; var _fhit := -9.0; var _fhide := -1; var _foff := Vector2.ZERO; var _fheld := 0.0; var _fat := Vector3.ZERO
var _fs := {"see": 0.0, "note": 0.0, "way": 0.0, "cover": 0.0, "up": 0.0, "down": 0.0, "burst": 0.0, "side": 0.0, "go": 2.4, "wait": 0.0}
func _on_foot(dt: float) -> void:
	var f: Assault = main.world.field.fight; var sk := f.sk; var pl: Player = main.player; var g: Game = main.game; var guns: Guns = main.guns; var skill := float(o.get("skill", "0.7")); main.joy = Vector2.ZERO; main.pad_sprint = false
	if main.state != "playing" or g.ended or o.has("look") or sk == null: _fire(false); return
	for k: String in ["see", "note", "way", "cover", "side"]: _fs[k] = float(_fs[k]) - dt
	var eye := pl.pos + Vector3(0, pl.eye, 0); var n := 0
	if _fm != null and (_fm.e == null or not _fm.e.alive): _fm = null
	if _fs.see <= 0.0:
		_fs.see = 0.35; var best: Skirmish.Man = null; var b := INF
		for m: Skirmish.Man in sk.men.values():
			var c := m.chest(); var d := c.distance_to(eye)
			if d > (75.0 if m.st != "hang" else 95.0): continue
			var a := absf(wrapf(atan2(-(c.x - eye.x), -(c.z - eye.z)) - pl.yaw, -PI, PI))
			if (a > 1.1 and m != _fm and d > 12.0 and not (m.e.alert and m.shots > 0)) or not (Phys.line_of_sight(eye, c) or Phys.line_of_sight(eye, m.eye())) or sk.smoked(eye, c): continue
			n += 1; var s := d * (0.7 if m == _fm else 1.0) * (0.8 if m.st == "up" or m.st == "open" else 1.0) * (0.75 + 0.5 * fposmod(sin(m.e.nid * 12.9898 + Coop.me * 78.233) * 43758.5, 1.0))
			if s < b: b = s; best = m
		if best != null and best != _fm: _fs.note = lerpf(0.8, 0.18, skill); _foff = Vector2(GR.randf_range(-1, 1), GR.randf_range(-1, 1)) * lerpf(0.10, 0.03, skill)
		_fm = best
	var see: bool = _fm != null and (Phys.line_of_sight(eye, _fm.chest()) or Phys.line_of_sight(eye, _fm.eye())); var fire := false; var st := guns.st()
	if _fm != null:
		var d := (_fm.chest() if Phys.line_of_sight(eye, _fm.chest()) else _fm.eye()) - eye; var far := maxf(d.length(), 0.1); _foff *= exp(-dt * lerpf(1.2, 3.4, skill)); var sp := lerpf(2.2, 6.0, skill) * dt; var hand := 1.0 - pow(1.0 - lerpf(0.14, 0.34, skill), dt * 30.0)
		pl.yaw += clampf(wrapf(atan2(-d.x, -d.z) + _foff.x - pl.yaw, -PI, PI) * hand, -sp, sp); pl.pitch += clampf((asin(clampf(d.y / far, -1, 1)) + _foff.y - pl.pitch) * hand, -sp, sp)
		fire = _fs.note <= 0.0 and see and absf(wrapf(atan2(-d.x, -d.z) - pl.yaw, -PI, PI)) + absf(asin(clampf(d.y / far, -1, 1)) - pl.pitch) < maxf(0.35 / far, 0.012) * lerpf(1.8, 1.1, skill)
	var lost := _fhp - pl.hp; _fhp = pl.hp; var now := float(g.stats.time)
	if lost > 0.0: _fhit = now
	var pressed := now - _fhit < 1.6; var dry := float(st.mag) + float(st.reserve) <= 0.0; var weak := pl.hp < pl.max_hp * 0.4 and f.mates.with_you() and f.mates.aid_cd < 12.0
	if f.use != "" and not f.work and (not see or dry): f.press()
	if f.work: pass
	elif (_fm != null or pressed or (weak and _fs.wait < 14.0)) and not dry:
		_fs.wait = float(_fs.wait) + dt if weak and _fm == null else (0.0 if not weak else _fs.wait)
		if (pressed or weak or n >= 3) and _fs.cover <= 0.0:
			_fs.cover = 5.0; var at := _fm.e.pos if _fm != null else pl.pos + Vector3(-sin(pl.yaw), 0, -cos(pl.yaw)) * 20.0; var q := sk.covers.best(self, pl.pos, at, 14.0, clampf(pl.pos.distance_to(at), 10.0, 45.0), 4.0, 70.0, GR)
			if not q.is_empty(): var w: Vector2 = sk.covers.at[q[0]]; _fway = sk.ways.find(pl.pos, Vector3(w.x, 0, w.y)); _fi = 0; _fhide = q[0]
		if _fhide >= 0 and _fi < _fway.size(): _steps(pl, true, _fm == null or not see, dt)
		elif _fhide >= 0:
			if pl.duck:
				_fs.down = float(_fs.down) - dt
				if _fs.down <= 0.0 and not (weak and _fs.wait < 14.0): main.duck(); _fs.up = GR.randf_range(1.6, 3.2)
			elif _fm != null and see:
				_fs.up = float(_fs.up) - dt
				if _fs.up <= 0.0 or (lost > 0.0 and GR.randf() < skill): main.duck(); _fs.down = GR.randf_range(0.8, 1.8)
			elif weak: main.duck(); _fs.down = 4.0
		elif see:
			if _fs.side <= 0.0: _fs.side = GR.randf_range(0.5, 1.2); side_ = [-1.0, 0.0, 1.0][GR.randi() % 3]
			main.joy = Vector2(side_, 0)
		if _fhide < 0 and see and _fm.off() > 40.0 and not pressed:
			_fs.go = float(_fs.go) - dt
			if _fs.go < -1.6: _fs.go = 2.4
			elif _fs.go < 0.0:
				if _fi >= _fway.size(): _fway = sk.ways.find(pl.pos, _fm.e.pos); _fi = 0
				_steps(pl, false, false, dt)
		elif _fhide >= 0 and _fm == null and not weak and not pressed: _fhide = -1
	else:
		_fs.cover = 0.0; _fs.wait = 0.0; _fhide = -1
		if pl.duck: main.duck()
		var to := f.spot(); var low: bool = is_finite(float(st.reserve)) and float(st.reserve) < minf(45.0, float(Custom.weapon(guns.cur).reserve) * 0.25)
		if low or pl.hp < pl.max_hp * 0.75:
			var b := INF
			for L: Dictionary in g.loot.list: var lp: Vector3 = L.g.position; var ld := lp.distance_to(pl.pos); if (L.kind == "hp" and pl.hp < pl.max_hp * 0.9 or L.kind == "ammo" and low) and ld < minf(b, 30.0): b = ld; to = lp
			if low: for i in Assault.AMMO.size(): var ad: float = Assault.AMMO[i].distance_to(pl.pos); if f.full[i] and ad < minf(b, 90.0): b = ad; to = Assault.AMMO[i]
		if f.at == 2 and f.lull > 0 and not low:
			var b := INF
			for m: Skirmish.Man in sk.men.values(): var ld := m.e.pos.distance_to(pl.pos); if m.st != "hang" and Vector2(m.e.pos.x - 146.0, m.e.pos.z - 26.0).length() < Assault.RING and ld < b: b = ld; to = m.e.pos
		var box = g.loot.pending()
		if box != null: to = Vector3(box.x, 0.0, box.z)
		if _goes_to.is_finite(): to = _goes_to
		if _fs.way <= 0.0 or _fi >= _fway.size() or _fgoal.distance_to(to) > 3.0: _fgoal = to; _fs.way = 3.0; _fway = sk.ways.find(pl.pos, to); _fi = 0
		_steps(pl, dry, true, dt)
	if int(st.mag) < 9 and (_fm == null or not see) and guns.reload_t <= 0.0: guns.want_reload()
	_fs.burst = float(_fs.burst) + dt if fire or _fs.burst < 0.0 else float(_fs.burst) - minf(_fs.burst, dt)
	if _fs.burst > lerpf(0.7, 0.45, skill): _fs.burst = -lerpf(0.35, 0.18, skill)
	if main.joy != Vector2.ZERO and _fm != null and _fm.off() > 9.0: fire = false
	_fire(fire and _fs.burst > 0.0 and _hunt != "none"); guns.ads_held = _fm != null and see and _fm.off() > 9.0
var side_ := 0.0; var _goes_to := Vector3.INF
func _steps(pl: Player, run: bool, look: bool, dt: float) -> void:
	_fheld += dt
	if _fheld >= 0.7:
		if pl.pos.distance_to(_fat) <= 0.25: _fi = _fway.size()
		_fheld = 0.0; _fat = pl.pos
	while _fi < _fway.size() and Vector2(_fway[_fi].x - pl.pos.x, _fway[_fi].y - pl.pos.z).length() < (0.45 if _fi < _fway.size() - 1 else 0.25): _fi += 1
	if _fi >= _fway.size(): return
	var h := _fway[_fi] - Vector2(pl.pos.x, pl.pos.z); var want := atan2(-h.x, -h.y)
	if look: pl.yaw += clampf(wrapf(want - pl.yaw, -PI, PI), -6.0 * dt, 6.0 * dt); pl.pitch = move_toward(pl.pitch, 0.0, 1.8 * dt)
	var a := wrapf(want - pl.yaw, -PI, PI); main.joy = Vector2(-sin(a), -cos(a)); main.pad_sprint = run and absf(a) < 0.4

## what is shot at: the nearest to be seen, or of the kind it is told to go for alone (the act "hunt"; "hunt:none" holds its fire)
var _hunt := ""
func _hunted(en, eye: Vector3):
	if _hunt == "": return _target(en, eye)
	cur = null; var bd := INF
	for e in en.list:
		if not e.alive or e.type != _hunt: continue
		var d := eye.distance_to(_aim_at(e))
		if d < bd and d < 60.0 and Phys.line_of_sight(eye, _aim_at(e)): bd = d; cur = e
	return cur

func _act(what: String, more: String) -> void:
	var pl = main.player; var g = main.game
	match what:
		"die": pl.invuln = 0.0; pl.hp = 0.0
		"coin": main.cont_age = 9.0; main.cont_use()
		"giveup": main.cont_age = 9.0; main.cont_give_up()
		"pause": main.pause_game()
		"resume": main.resume_game()
		"leave": Coop.leave()
		"quit": main.ui.do_quit.call()
		"crash": OS.kill(OS.get_process_id())
		"next": main.co.next()
		"to": var f: Friend = Coop.crew.pals.values()[0]; pl.pos = f.pos + Vector3(1.0, 0.1, 0.0)
		"gaze":   # (so many metres from a friend, at an angle from his back, and look at him; 0: only look)
			var f: Friend = Coop.crew.pals.values()[0]; var w := str(more).split_floats(","); var d := w[0] if str(more) != "" else 4.0; var r := f.yaw + (w[1] if w.size() > 1 else 2.5); var q := f.pos + Vector3(sin(r), 0.0, cos(r)) * d
			if d > 0.0 and Phys.collide_at(q.x, f.pos.y + 0.1, q.z, Player.R, 1.7) == null: pl.pos = Vector3(q.x, pl.pos.y if absf(pl.pos.y - f.pos.y) > 1.5 else f.pos.y + 0.05, q.z)
			var to: Vector3 = f.eye() - Vector3(0, 0.4, 0) - pl.pos - Vector3(0, pl.eye, 0); pl.yaw = atan2(-to.x, -to.z); pl.pitch = asin(clampf(to.y / maxf(to.length(), 0.001), -1.0, 1.0))
		"rocket":   # (one of yours beside a friend)
			var f: Friend = Coop.crew.pals.values()[0]; var from: Vector3 = f.pos + Vector3(0, 1.4, 3.0); main.proj.rocket(from, Vector3(0, -0.4, -1).normalized(), Weapons.LIST["rocket"], null)
		"boom": var f: Friend = Coop.crew.pals.values()[0]; main.proj.grenade(f.pos + Vector3(0, 1.4, 3.0), Vector3(0, -0.4, -1).normalized(), Weapons.LIST["gl"])   # (one of the launcher's shells beside a friend: it hurts nobody of yours)
		"chest":   # (walk up to the boss's chest)
			for ch: Dictionary in main.loot.chests: if not ch.open: pl.pos = Vector3(ch.x, ch.y + 0.05, ch.z) + Vector3(0.8, 0, 0.8)
		"win":
			for e in main.enemies.list.duplicate(): if e.alive and e.whom == Coop.me or Coop.host: main.enemies.damage(e, 1e6, e.pos, Vector3.FORWARD, false)
		"view3": main.toggle_view()
		"map": if main.state == "playing": main.open_map("play")
		"shut": main.close_map()
		"slay":   # (all there are, whoever's: for good; those a stage ends with come last)
			if main.world.airbase != null:   # (최종장1: all there is in the sky)
				for f in main.world.airbase.raid.list.duplicate(): if f.live: main.world.airbase.raid.hit(f, 1e5, f.at)
				return
			main.enemies.sure = true; var them: Array = main.enemies.list.duplicate(); them.sort_custom(func(a, b) -> bool: return int(a.boss or bool(a.T.get("mid", false))) < int(b.boss or bool(b.T.get("mid", false))))
			for e in them: if e.alive: main.enemies.damage(e, 1e5, e.pos, Vector3.FORWARD, false)
			main.enemies.sure = false
		"ride": _ride(more)   # (put beside the nearest of a kind, and up on it)
		"off": main.enemies.animals.ride_off(false)
		"tower": _up_tower()
		"stampede": main.world.safari.t = Safari.T_STAMPEDE - 1.0
		"towerhp": main.world.safari.hp = float(more)
		"open":   # (a cage by its number, or all of them)
			for i in main.world.lab.cages.size(): if (str(more) == "all" or i == int(more)) and not main.world.lab.cages[i].open: main.world.lab.open(main.world.lab.cages[i])
		"hurt":   # (the boss, so much of him)
			for e in main.enemies.list.duplicate():
				if e.boss and e.alive: main.enemies.damage(e, float(more), main.enemies.colossus.mark() if main.enemies.colossus != null else e.pos + Vector3(0, e.H * 0.6, 0), Vector3.FORWARD, false)
		"giant": main.enemies.colossus._begin(more)   # (one of his blows, by the host's)
		"door":   # (up against the door that is to be gone in at)
			for D: Dictionary in main.world.ship.doors:
				if D.part == main.world.ship.part or (main.world.ship.part == "corr" and D.room == "bridge"): var q: Vector2 = Ship.door_mid(D) - Ship.door_in(D) * 0.9; pl.pos = Vector3(q.x, 0.05, q.y); pl.vel = Vector3.ZERO
		"queen", "mite":   # (one of her ways, or its, by whoever keeps it)
			for e in main.enemies.list:
				if not e.alive or not e.type in ["gdrone", "mite"] or not Coop.crew.keeps(e): continue
				if what == "queen": main.enemies.robots._bees().call("_" + more, e)
				elif more in ["babies", "spikes", "stomp"]: main.enemies.robots._mite()._start(e, more, 3)
				else: main.enemies.robots._mite()._strike_at(e, more)
		"answer": main._answer(more == "spare")
		"hold": main.guns.switch_slot(main.guns.slots.find(more))   # (a gun of those at hand: stage 5's toys are)
		"hunt": _hunt = more; cur = null
		"wake":   # (all of a kind have noticed you)
			for e in main.enemies.list: if e.alive and e.type == more: main.enemies.alarm(e)
		"under":   # (on the floor under the nearest of a kind: the cranes on the garland, the marionettes)
			var w := str(more).split(","); var best: Enemies.Foe = null; var bd := INF; var far := float(w[1]) if w.size() > 1 else 3.0
			for e in main.enemies.list: if e.alive and e.type == w[0] and e.pos.distance_to(pl.pos) < bd: bd = e.pos.distance_to(pl.pos); best = e
			for r: float in [far, far + 2.0, far + 4.0]:
				for k in 16:
					if best == null: return
					var q := best.pos + Vector3(sin(k * TAU / 16.0), 0.0, cos(k * TAU / 16.0)) * r; q.y = Phys.ground_at(q.x, best.pos.y - 1.0, q.z, Player.R)
					if absf(q.x) < Phys.HALF - 1.0 and absf(q.z) < Phys.HALF - 1.0 and Phys.collide_at(q.x, q.y + 0.05, q.z, Player.R, 1.7) == null and Phys.line_of_sight(q + Vector3(0, 1.6, 0), best.pos + Vector3(0, 0.3, 0)): pl.pos = q + Vector3(0, 0.05, 0); pl.vel = Vector3.ZERO; return
		"by":   # (beside the nearest of a kind, on what it stands on; "by:hangul,6": so many metres from it)
			var w := str(more).split(","); var best: Enemies.Foe = null; var bd := INF; var far := float(w[1]) if w.size() > 1 else 3.0
			for e in main.enemies.list: if e.alive and e.type == w[0] and e.pos.distance_to(pl.pos) < bd: bd = e.pos.distance_to(pl.pos); best = e
			var to := best.pos if best != null else Vector3.INF
			if g.rm != null and g.rm.co is CrewHosted:   # (6-A's demons by their kind, 6-2's called by their people)
				for f: Realm.Fighter in g.rm.foes_of(g.rm.me):
					if (Fiends.kind_of(f) if Fiends.is_mon(f) else f.race) == w[0] and f.pos.distance_to(pl.pos) < bd: bd = f.pos.distance_to(pl.pos); to = f.pos
			if to == Vector3.INF: return
			for k in 16:
				var q := to + Vector3(sin(k * TAU / 16.0), 0.0, cos(k * TAU / 16.0)) * far; q.y = Phys.ground_at(q.x, to.y + 0.6, q.z, Player.R)
				if Phys.collide_at(q.x, q.y + 0.05, q.z, Player.R, 1.7) == null and absf(q.y - to.y) < 2.5: pl.pos = q + Vector3(0, 0.05, 0); pl.vel = Vector3.ZERO; break
		"ult": main.game.rm.me.gauge = float(Races.GAUGE.max); main.game.rm.me.ult_t = 0.0; main.game.rm.kit.ult(main.game.rm.me)   # (stage 6: your people's great move, now)
		"skill": main.game.rm.me.skill_n = 1; main.game.rm.me.skill_gap = 0.0; main.game.rm.kit.skill(main.game.rm.me, Vector3(-sin(pl.yaw), 0.0, -cos(pl.yaw)))
		"bomb": main.game.rm.me.bombs = 1; main.game.rm.me.bomb_t = 0.0; main.game.rm.me.bomb_i = 0; main.game.rm.me.bomb_kinds = [more if more != "" else "oil"]; main.game.rm.kit.bomb(main.game.rm.me)
		"parry": main.game.rm.me.parry_cd = 0.0; main.game.rm.kit.parry(main.game.rm.me)
		"fallen": main.game.rm.me.inv = 0.0; pl.invuln = 0.0; main.game.rm.hurt(main.game.rm.me, 1e5, "physical", null, {})   # (your warrior; the next steps in, if there is one)
		"men": (main.game.rm.mode as ModeLone).lives = int(more)
		"sec":   # (6-A: to the checkpoint of a section, the three with you on the host's copy; "sec:4,8": and so many metres on)
			var w := str(more).split_floats(","); var rm: Realm = g.rm; var md: ModeRaid = rm.mode; var k := int(w[0]); md.cp = maxi(md.cp, k)
			for x: Realm.Fighter in rm.co.mine():
				var q := (DemonRoad.CHECK[k] as Vector3) + Vector3((w[1] if w.size() > 1 else 0.0) + (0.0 if x.me else -1.5), 0.0, (rm.co.no_of(x) - 3.0) * 1.1); q.y = Phys.ground_at(q.x, DemonRoad.CHECK[k].y + 1.5, q.z, 0.3) + 0.03; x.pos = q; x.vel = Vector3.ZERO; rm.astray(x)
				if x.me: pl.pos = q; pl.vel = Vector3.ZERO
		"clear":   # (...by the host's: every demon of a section down)
			for x: Realm.Fighter in g.rm.all.duplicate(): if x.alive and Fiends.is_mon(x) and int(x.brain.sec) == int(more): x.inv = 0.0; g.rm.slay(x, null, {"src": "test"})
		"lord":   # (...of Karnok or Baal: "karnok,hp,0.4", or a clock of his mind's set: "baal,sun_t,0")
			var w := str(more).split(","); var x: Realm.Fighter = g.rm.mode.karnok if w[0] == "karnok" else g.rm.mode.baal
			if w[1] == "hp": x.hp = x.max_hp * float(w[2]); x.shield = 0.0
			else: x.brain[w[1]] = float(w[2])
		"revives": g.rm.mode.revives = int(more)
		"hall":   # (6-2, the host's: what is left of a landmark, a share: "hall:orc,0.4"; "hall:mine,0"; "hall:theirs,0")
			var mp: ModePlain = g.rm.mode; var q := more.split(",")
			for r: String in mp.halls:
				if r != q[0] and not (q[0] == "mine" and r == mp.mine) and not (q[0] == "theirs" and r != mp.mine): continue
				var th: Dictionary = mp.halls[r]; th.hp = float(th.max) * float(q[1])
				if float(th.hp) <= 0.0 and mp.standing(r) == false and not bool(mp.plain.halls[r].fallen): (th.dead as Callable).call(g.rm.me)
		"foes":   # (6-2, the host's: every one of theirs on the field down)
			for f: Realm.Fighter in g.rm.foes_of(g.rm.me): g.rm.slay(f, g.rm.me, {"src": "test"})
		"well": pl.pos = Vector3(ElfWood.WELL.x, ElfWood.WELL.y + 0.1, ElfWood.WELL.z); pl.vel = Vector3.ZERO
		"tide": main.world.altar.rise()
		"wave":   # (2-N: the next one now; 최종장1, by the host's: that one from its beginning; "last" there: nothing more comes)
			if main.world.airbase == null: (main.world.rampart.horde as Endless).call_now(); return
			var r: AirRaid = main.world.airbase.raid; r.wave = int(more); r.wt = -0.5; r._next = 0; r._queue.clear(); r.rest = 0.0; r.co.say(["wave", r.wave])
		"last": var r: AirRaid = main.world.airbase.raid; r._next = r.plan[r.wave].list.size(); r._queue.clear()
		"guard": main.world.airbase.raid.guard = float(more)   # (...what the base still holds with; the seat's E, its T, its F)
		"seat": main.world.airbase.raid.seat.press()
		"belt": main.world.airbase.raid.seat.gun.load_up()
		"crew": main.world.airbase.raid.call_crew()
		"burst": main.world.rampart.gates.fling(int(more))
		"breach":   # (the wall of 2-1 and 2-N; 최종장1's base, by the host's)
			if main.world.airbase == null: (Coop.crew.own as CrewHeap).breach()
			else: var r: AirRaid = main.world.airbase.raid; r.guard = 0.01; r._cost(1.0, main.player.pos + Vector3(0, 0, -40), 0.0)
		"done": main.world.field.fight._done()   # (최종장2, by the host's: this goal is done with; the clock of the magazines; to a goal, or a charge, the plate, the flag)
		"clock": main.world.field.fight.clock = float(more)
		"goal": var s0: Array = Assault.STARTS[int(more)]; pl.pos = Vector3(s0[0], Phys.ground_at(s0[0], 4.0, s0[1], Player.R) + 0.05, s0[1]); pl.vel = Vector3.ZERO
		"at":   # (beside something of the field's: "mates", "nest", "pole", "charge0" …, "radar", "ammo1")
			var f: Assault = main.world.field.fight; var w := str(more); var i := int(w.right(1)); var q: Vector3 = Assault.NEST if w == "nest" else Assault.POLE if w == "pole" else f.charges[i].at if w.begins_with("charge") else Assault.AMMO[i] if w.begins_with("ammo") else Vector3(f.mates.spots[0].x, 0, f.mates.spots[0].y) if w == "mates" else Assault.GOALS[2].at
			for r: float in [1.2, 1.6, 2.0]:
				for k in 16:
					var p := q + Vector3(sin(k * TAU / 16.0), 0.0, cos(k * TAU / 16.0)) * r; p.y = Phys.ground_at(p.x, q.y + 0.6, p.z, Player.R)
					if Phys.collide_at(p.x, p.y + 0.05, p.z, Player.R, 1.7) == null and absf(p.y - q.y) < 1.6: pl.pos = p + Vector3(0, 0.05, 0); pl.vel = Vector3.ZERO; _goes_to = pl.pos; return
		"free": _goes_to = Vector3.INF
		"use": main.world.field.fight.press()
		"post":   # (to one of 2-N's fixed guns, and hold of it; the same again lets go)
			var gp: GunPosts = main.world.rampart.posts
			if gp.on == null: var q = gp.list[int(more)]; pl.pos = q.spot(q.yaw0); pl.vel = Vector3.ZERO; pl.grounded = true
			gp.press()

## the least share (of 32) of the unsure packets the line of itself let through to anybody (CoopWire.Near: never to be less than all)
func _through() -> int:
	var w = Coop.wire; if w is CoopWire.Both: w = w.near
	if not (w is CoopWire.Near) or not w.live(): return 32
	return w.net.host.get_peers().reduce(func(n: int, q: ENetPacketPeer) -> int: return mini(n, int(q.get_statistic(ENetPacketPeer.PEER_PACKET_THROTTLE))), 32)
func _note_down(q: int, c: Crew) -> void:
	log_.through = mini(int(log_.get("through", 32)), _through())
	var f := {}; var sky: AirRaid = main.world.airbase.raid if main.world.airbase != null else null
	if sky != null:   # (what flies at 최종장1, by its number)
		for x in sky.list: if x.live: f[x.id] = [snappedf(x.at.x, 0.01), snappedf(x.at.z, 0.01), snappedf(x.hp, 0.1), x.you if x.at_you or x.kind == "an2" else -1, x.state, true, snappedf(x.at.distance_to(main.player.pos), 0.1), snappedf(x.at.y, 0.01), x.kind, "%d" % ab_no(x.goal)]
	var rm: Realm = main.game.rm
	if rm != null and rm.co is CrewHosted:   # (6-A's demons and its three companions, 6-2's called: by their numbers)
		for x: Realm.Fighter in rm.all:
			var no: int = rm.co.no_of(x); var mon := Fiends.is_mon(x)
			if no < 4 or not x.alive or (mon and not bool(x.brain.awake)): continue
			f[no] = [snappedf(x.pos.x, 0.01), snappedf(x.pos.z, 0.01), snappedf(x.hp + x.shield, 0.1), -1, str(x.brain.get("state", "")) if mon else x.team, true, snappedf(x.pos.distance_to(main.player.pos), 0.1), snappedf(x.pos.y, 0.01), Fiends.kind_of(x) if mon else x.race, str(x.brain.get("phase", "")) if mon else "%d|%.1f" % [x.atk, x.ult_t]]
	for e in main.enemies.list:
		if e.awake or e.hp < e.max_hp: f[e.nid] = [snappedf(e.pos.x, 0.01), snappedf(e.pos.z, 0.01), snappedf(e.hp, 0.1), e.whom, e.state if e.mob == null else "mob%d" % e.mob.st, e.alert, snappedf(e.dist, 0.1), snappedf(e.pos.y, 0.01), e.type, str(e.k.get("verb", ""))]
	var p := {}
	for s: int in c.pals: var x: Friend = c.pals[s]; p[s] = [snappedf(x.pos.x, 0.01), snappedf(x.pos.z, 0.01), snappedf(x.hp, 0.01), x.flags]
	log_.track.push_back({"q": q, "me": [snappedf(main.player.pos.x, 0.01), snappedf(main.player.pos.z, 0.01), snappedf(main.player.hp / main.player.max_hp, 0.01)], "st": main.state, "foes": f, "pals": p, "kills": main.game.kills, "goal": main.game.goal, "own": _own(), "left": main.enemies.list.filter(func(e) -> bool: return e.alive).size() if sky == null else f.size(), "money": Store.save.money, "time": snappedf(main.game.stats.time, 0.01)})
## stage 6: what the realm wrote down (Realm.note): the great moments in their order, and what has harmed whom here, by what
func _notes(rm: Realm) -> void:
	var L: Array = []; var H := {}; var no := func(id) -> int: return rm.co.no_of(rm.by_id(int(id))) if rm.co is CrewHosted else int(id)
	for x: Array in rm.log:
		if str(x[0]) in ["gimmick", "sealed", "boss", "core", "raid", "watch", "summon", "hall", "plain"]: L.push_back(x.map(func(q) -> String: return str(q)).slice(0, 2 if str(x[0]) == "hall" else 3))
		elif str(x[0]) == "down": L.push_back(["down", no.call(x[1]), no.call(x[2]), str(x[4])])
		elif str(x[0]) == "hurt":
			var v: Realm.Fighter = rm.by_id(int(x[1]))
			if v == null or v.brain.has("mon"): continue
			var k := "%s:%s" % ["me" if v.me else str(no.call(x[1])), str(x[5])]; var q: Array = H.get(k, [0, 0.0]); H[k] = [int(q[0]) + 1, snappedf(float(q[1]) + float(x[3]), 0.1)]
	log_.notes = L; log_.hurts = H
func _warrior(rm: Realm, f: Realm.Fighter) -> Array:
	var th: Dictionary = rm.co._tower_of(f)
	return [f.race, int(f.alive), snappedf(f.hp / maxf(f.max_hp + f.over, 1.0), 0.01), f.atk, f.bombs, snappedf(f.ult_t, 0.1), snappedf(float(th.hp), 0.1) if not th.is_empty() else 0.0, snappedf(f.shield, 1.0)]
func ab_no(goal) -> int:
	for i in main.world.airbase.assets.size(): if is_same(main.world.airbase.assets[i], goal): return i
	return -1
## what the stage has of its own, as this copy has it
func _own() -> Array:
	var ab: Airbase = main.world.airbase
	if ab != null:
		var r := ab.raid
		return [r.wave, snappedf(r.wt, 0.1), snappedf(r.guard, 0.1), r.passed, r.sent, r.seat.on, r.seat.gun.i, ab.posts.map(func(m: Mount) -> Array: return [int(m.owned), m.by, m.man.no if m.man != null else -1, m.belt, snappedf(m.reload_t, 0.1), int(m.firing)]), ab.assets.map(func(a: Dictionary) -> int: return int(a.hp)), r.downed.duplicate()]
	if main.world.field != null:
		var F: Assault = main.world.field.fight; var B := {}
		for s in F.sk.squads: B[s.name] = [s.mode, s.men.size()]
		return [F.at, snappedf(F.clock, 0.1), snappedf(F.held, 0.1), F.lull, F.sk.men.size(), F.charges.map(func(x: Dictionary) -> float: return snappedf(x.k, 0.01)), snappedf(F.broke, 0.01), snappedf(F.flag_up, 0.01), F.phase, F.drops, F.mates.state, F.mates.men.map(func(m) -> Array: return [snappedf(m.e.pos.x, 0.1), snappedf(m.e.pos.z, 0.1), m.st]), B, F.planes.size(), F.sk.covers.taken.size(), F.sk.men.values().filter(func(m) -> bool: return m.nest).size()]
	var rm: Realm = main.game.rm
	if rm != null and rm.co != null and rm.me != null:   # (stage 6: each warrior as this copy has him, the warriors left, and what of the place is broken)
		var W := {Coop.me: _warrior(rm, rm.me)}; var A: Caldera = rm.altar
		for s: int in rm.co.them: W[s] = _warrior(rm, rm.co.them[s])
		if rm.co is CrewTower:   # (6-A: what is kept between us, and what is left of the lords' things)
			var md: ModeRaid = rm.mode; var th := {}
			for no: int in [4, 5, 6]: if rm.co.who.has(no): W[no] = _warrior(rm, rm.co.who[no])
			for x: Dictionary in rm.kit.things: if x.has("tag") and float(x.hp) > 0.0: th[x.tag] = snappedf(float(x.hp), 0.1)
			return [W, md.revives, [md.cp, md.deaths, md.cleared.keys(), md.parries, md.cores_first, md.phase, md.outcome, md.rank, md.core_taken], [md.left_in(1), md.left_in(2), md.left_in(3), md.left_in(4)], th, md.boss_up != null, snappedf(md.clock, 0.1), rm.me.back_t > 0.0]
		if rm.co is CrewPlain:   # (6-2: the four landmarks, and those they have called)
			var mp: ModePlain = rm.mode; var hs := {}
			for r: String in mp.halls: hs[r] = snappedf(float(mp.halls[r].hp), 0.1)
			return [W, hs, [mp.phase, mp.outcome, mp.halls_left(), mp.foes_left(), rm.co.who.size()], rm.me.shards, snappedf(mp.fight_clock, 0.1), rm.me.back_t > 0.0, rm.watched != null]
		return [W, (rm.mode as ModeLone).lives, [A.tide_on, A.braziers.map(func(b: Dictionary) -> int: return int(b.down)), A.caps.map(func(b: Dictionary) -> int: return int(float(b.t) > 0.0)), A.cacti.map(func(b: Dictionary) -> int: return int(float(b.t) > 0.0))] if A != null else [snappedf(rm.wood.mist, 0.1)]]
	var r: Rampart = main.world.rampart
	if r != null:
		var h: Horde = r.horde; var a := [h.wave, h.limit, h.inside(), h.given]
		if r.more: var l: Endless = h as Endless; a.append_array([l.n, l.resting, l.left(), r.gates.list.map(func(g) -> Array: return [g.open, int(g.hp)]), r.posts.list.map(func(p) -> int: return p.by), r.posts.on.i if r.posts.on != null else -1, r.posts.list.map(func(p) -> int: return int(p.st.mag)), main.game.antidotes])
		return a
	var C: Colossus = main.enemies.colossus
	if C != null and C.e != null:
		var st := {}
		for d in C.herd: st[d.st] = int(st.get(d.st, 0)) + 1
		return [C.mode, C.phase, C.rig.act, C.last_act, C.left, int(C.e.hp / 100.0), C.e.whom, C.eaten, C.falls, main.world.ruins.broken, st]
	var S: Ship = main.world.ship
	if S != null:
		var a: Array = [S.doors.map(func(D: Dictionary) -> String: return D.mode), S.zero_g, main.game.goal, main.enemies.list.filter(func(x) -> bool: return x.alive).size(), main.enemies.pal != null]; var ms := {}
		for e in main.enemies.list:
			if e.alive and e.type in ["gdrone", "mite"]: a.append_array([str(e.k.get("form", "")), str(e.k.get("mode", "")), int(e.hp), e.whom])
			elif e.alive and e.type == "patrol" and e.alert: ms[str(e.k.mode)] = int(ms.get(str(e.k.mode), 0)) + 1
			elif e.alive and e.type == "mine" and e.bs != "hidden": ms[e.bs] = int(ms.get(e.bs, 0)) + 1
		var M: Mite = main.enemies.robots.mite; a.append_array([ms, M.spikes.size() if M != null else 0, M.shot_down if M != null else 0, M.ending if M != null else ""]); return a
	var T = main.world.toy
	if T != null:
		var a: Array = [snappedf(T.train.t, 0.1) if not (T.train as Dictionary).is_empty() else 0.0, main.enemies.toys.bricks.size(), main.game.goal, main.game.kills]; var st := {}
		for e in main.enemies.list:
			if not e.alive: continue
			var w := ""
			match e.type:
				"mugsaucer": w = str(e.k.st)
				"panegg": w = "pan" if e.k.pan else "bare"
				"fruit": w = "whole" if KkFruit.whole(e) else "half"
				"icepenguin": w = str(e.k.mode)
				"cooker": a.append_array([str(e.k.mode), str(e.k.verb), snappedf(e.k.p, 0.1), int(e.hp), e.whom])
				"matryoshka": a.append_array([str(e.k.st), int(e.k.s), str(e.k.get("mv", "")), int(e.hp), e.whom])
				"ballerina": w = ("shut" if KsBallerina._shut(e) else "") + ("down" if float(e.k.wound_until) > 0.0 else "")
				"origami": w = str(e.k.cst)
				"marionette": w = str(e.k.mst)
			if w != "": st[e.type + " " + w] = int(st.get(e.type + " " + w, 0)) + 1
		if T is ToyKitchen: a.append_array([KkHangul.word.get("w", ""), KkHangul.word.get("phase", ""), KitchenHaze.clouds.size()])
		if T is ToyLiving: a.append_array([LivingFoes.flocks.map(func(f: Dictionary) -> String: return str(f.st)), LivingFoes.squads.map(func(q: Dictionary) -> String: return str(q.st))])
		a.push_back(st); return a
	var L: Lab = main.world.lab; var W: Safari = main.world.safari; var an: Animals = main.enemies.animals
	if L != null or W != null:
		var ang := 0; var rid: Array = []; var bs: Array = []; var tam := 0
		for e in main.enemies.list:
			if e.angry: ang += 1
			if e.ridden: rid.push_back(e.nid)
			if e.tamed: tam += 1
			if e.boss and e.alive: bs = [e.k.get("mode", ""), int(e.hp)]
		return [L.cages.filter(func(c: Dictionary) -> bool: return c.open).size() if L != null else -1, "stampede" if W != null and W.stampede else "", int(W.hp) if W != null else 0, main.game.kills, main.game.calm, main.game.goal, ang, rid, tam, bs, an.m.nid if an.m != null else 0]
	return []
func _ride(kind) -> void:
	var best: Enemies.Foe = null; var bd := INF; var an: Animals = main.enemies.animals
	for e in main.enemies.list:
		if e.type != str(kind) or not an.ride_ok(e): continue
		var d: float = e.pos.distance_to(main.player.pos)
		if d < bd: bd = d; best = e
	if best != null: main.player.pos = best.pos + Vector3(1.6, 0.0, 0.0); an.ride_on(best)
func _up_tower() -> void: main.player.pos = main.world.safari.outer.position + Vector3(0.7 * Coop.me - 0.7, Safari.TOWER.ph + 0.05, 0.3); main.player.vel = Vector3.ZERO
func _write() -> void:
	log_.errors = watch.lines.duplicate() if "lines" in watch else []
	if str(o.log) != "": var f := FileAccess.open(str(o.log), FileAccess.WRITE); f.store_string(JSON.stringify(log_)); f.close()
func _shot(t: int) -> void:
	RenderingServer.render_loop_enabled = true   # (drawn only for the picture: slow without a graphics card, and the others wait for nobody)
	for k in 3: main._process(0.016); await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s-%d-%d.png" % [o.shot, me, t]); RenderingServer.render_loop_enabled = false
