extends Node
## 협동's screens to look at (1.112.0): the door, the room as the host and as a guest see it, what the menus say while a room is
## open, a fight with three made-up friends in it, its result and its records, the 내무반 between two stages with them in it (camp, 1.118.0)
## and the coin shop as it stands open to somebody in a friend's room (shop, 1.118.0: the game's money, a gift for one of them, the history;
## the checks' stand-in for the account server sells), and the giving sheet as it can stand (give, 1.120.0: something for a friend, on its way,
## nothing left for today, one of the two not signed in); no other copy of the game is needed (the seats are filled in by hand). Pictures and what Ui.audit finds at each size:
##   xvfb-run -a -s "-screen 0 1400x900x24" godot --path godot --rendering-driver opengl3 res://tests/coop_show.tscn -- --out=/tmp/p [--only=door,room,give,fight,camp,shop] [--sizes=1280x720]
var main: Node3D; var out := "/tmp/coop"; var only := PackedStringArray(); var sizes := ["1280x720", "915x412", "1920x1080"]; var bad := 0

func _ready() -> void:
	Store.ephemeral = true; Cloud.mute()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--only="): only = a.substr(7).split(",")
		elif a.begins_with("--sizes="): sizes = Array(a.substr(8).split(","))
	main = load("res://main.tscn").instantiate(); add_child(main); await _wait(4)
	Store.save = Store.save0(); Store.save.money = 184500; Store.save.owned = ["rifle"]; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]; Store.save.cleared = [1, 6]; Store.fix_save(); Store.settings.coopName = "봉준서"
	main.command("gfx low")
	if _is("door"): await _door()
	if _is("room"): await _room()
	if _is("give"): await _give()
	if _is("camp"): await _camp()
	if _is("shop"): await _shop()
	if _is("fight"): await _fight()
	print("COOP SHOW: %s" % ("ok" if bad == 0 else "%d wrong" % bad)); get_tree().quit(1 if bad else 0)

func _is(w: String) -> bool: return only.is_empty() or only.has(w)
func _wait(k: int) -> void:
	for i in k: await get_tree().process_frame
func _all(key: String) -> void:
	for s: String in sizes:
		var p := s.split("x"); get_window().size = Vector2i(int(p[0]), int(p[1])); await _wait(3); main.ui.layout(); main.ui.settle_motion(); await _wait(4)
		for l in main.ui.audit(): bad += 1; print("  %s %s: %s" % [key, s, str(l)])
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s-%s-%s.png" % [out, key, s])

func _door() -> void:
	main.to_menu(); await _wait(3); main.ui.coop.open(); await _wait(2); await _all("door")
	Coop.finder.found = {"a": {"code": "482913", "name": "김일병", "n": 2, "stage": 6, "proto": Coop.PROTO, "port": 24707, "t": Time.get_ticks_msec()}, "b": {"code": "771204", "name": "박상병네내무반", "n": 4, "stage": 2, "proto": Coop.PROTO, "port": 24707, "t": Time.get_ticks_msec()}} if Coop.finder != null else {}
	main.ui.coop._seen = "?"; main.ui.coop._rooms(); await _wait(2); await _all("door2")

func _seats(k: int, host: bool) -> void:
	Coop.state = "room"; Coop.host = host; Coop.me = 0 if host else 1; Coop.code = "482913"; Coop.stage = 6
	for i in 4:
		Coop.seats[i] = null if i >= k else {"name": ["봉준서", "김일병", "박상병네내무반", "이병장"][i], "hero": "man", "ready": i != 2, "money": [0, 15000, 0, 1230000][i], "coin": [0, 2, 0, 1][i], "look": [{}, {"rifle": ["holo", "sup", "vgrip", "gold"]}, {"smg": ["x2", "none", "none", "pink"]}, {"sniper": ["far", "none", "none", "blue"]}][i], "id": 100 + i, "used": 0}
func _room() -> void:
	for a: Array in [["host", 4, true, 6], ["host1", 1, true, 6], ["guest", 3, false, 6], ["wood", 3, true, 10], ["caldera", 4, false, 16], ["plain", 4, true, 11], ["road", 4, true, 13], ["road1", 3, false, 13]]:
		_seats(a[1], a[2]); Coop.stage = a[3]; Coop.people = "orc" if a[3] in [13, 16] and not a[2] else ""; Coop.raid = "nightmare"; Store.save.law = {"race": "dwarf", "done": []} if a[3] in [11, 13] else Law.blank(); main.ui.coop.open(); main.ui.coop.render(); await _wait(2); await _all(str(a[0]))
	main.ui.close_sub(); main.ui.refresh_menu(); await _wait(2); await _all("menu"); Coop.state = ""; Coop.seats = [null, null, null, null]

## (nothing of it leaves this copy: Cloud.transport is the stand-in's)
func _signed() -> RefCounted:
	var srv = load("res://tests/run.gd").Accounts.new(); srv.shop = "live"; srv.clock_t = int(Time.get_unix_time_from_system()); Cloud.store_key = "coop_show"; Cloud.base = "http://check"; Cloud.rounds = 300; Cloud.transport = srv.handle; Cloud._forget()
	for f in ["kim_ilbyeong", "lee_byeongjang"]: srv.users[f] = {"key": "k", "code": "c", "save": null}
	await Cloud.sign_up("bong_junseo", "pass word 1"); return srv
## the giving sheet, to the second of us: signed out; whose account he is not said yet; he is not signed in; ready; so much picked; on its way, and
## the server not answering; nothing left for today
func _give() -> void:
	_seats(4, true); Coop.stage = 6; var c: CoopUi = main.ui.coop; c.open(); c.give_to(1); c.render(); await _wait(2); await _all("giveout")
	var srv = await _signed(); c.give_to(1); c.render(); await _wait(2); await _all("giveask"); Coop._read(1, [Coop.IAM, ""]); await _wait(2); await _all("giveno")
	c.give_to(1); Coop._read(1, [Coop.IAM, "kim_ilbyeong"]); await _wait(4); await _all("give"); c.g_won = 130000; c.g_coin = 3; c.render(); await _wait(2); await _all("givesum")
	Coop.giving = {"seat": 1, "name": "김일병", "money": 130000, "coin": 3, "at": Time.get_ticks_msec(), "lost": false}; c.render(); await _wait(2); await _all("givewait"); Coop.giving.lost = true; c.render(); await _wait(2); await _all("givelost"); Coop.giving = {}
	Store.save.money = 1184500; srv._give("POST", "/give", srv._j({"id": Cloud.new_give(), "to": "lee_byeongjang", "won": 1000000, "free": 5, "used": {}, "d0": 0}), "bong_junseo"); c.give_to(1); Coop._read(1, [Coop.IAM, "kim_ilbyeong"]); await _wait(4); await _all("givenone")
	c.to = -1; main.ui.close_sub(); Coop.state = ""; Coop.seats = [null, null, null, null]; Cloud._forget(); Cloud.mute(); Store.save = Store.save0(); Store.save.money = 184500; Store.save.owned = ["rifle"]; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]; Store.save.cleared = [1, 6]; Store.fix_save()

## the 내무반 between two stages: one friend right before you, one further up the aisle, one still at his result
func _there(s: int, at: Vector3, yaw: float) -> void:
	var b := PackedByteArray(); b.resize(3 + Friend.SIZE); Friend.put_at(b, 3, at); b.encode_s16(9, roundi(yaw * 10000.0)); b.encode_u16(15, Friend.GROUND | Friend.NONE); b.encode_u8(19, 255); b.encode_u8(3 + CoopCamp.HOME, 1); main.co.camp.heard(s, b)
func _camp() -> void:
	await _signed(); _seats(4, true); Coop.m = main; Coop.seats[1].hero = "woman"; Coop.seats[0].money = 184500; var t0 := Time.get_ticks_msec(); main.co.to_camp(); print("  into the 내무반: %d ms" % (Time.get_ticks_msec() - t0)); var pl: Player = main.player; var at := pl.pos; var fw := Vector3(0, 0, -1)
	var hold := func(near: float) -> void:   # (near: how far up the aisle the first of them stands)
		if main.co.camp != null: _there(1, at + fw * near + Vector3(-0.5, 0, 0), PI); _there(2, at + fw * 6.5 + Vector3(1.2, 0, 0), 2.6)
	var shot := func(key: String, k: int, near: float) -> void:
		for s: String in sizes:
			var p := s.split("x"); get_window().size = Vector2i(int(p[0]), int(p[1]))
			for i in k: hold.call(near); await _wait(1)
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s-%s-%s.png" % [out, key, s])
	await shot.call("camp", 12, 1.9); main.hudd.banner_t = 0.0; await _wait(30); await shot.call("campnear", 12, 1.9)
	await _wait(10); await shot.call("campfar", 40, 5.0)
	for i in 40: hold.call(1.9); await _wait(1)
	main.press_key(KEY_E); await _wait(1); Coop._read(1, [Coop.IAM, "kim_ilbyeong"]); await _wait(4); main.ui.coop.g_won = 30000; main.ui.coop.g_coin = 2; main.ui.coop.render(); await _wait(6); await _all("camphand"); main.press_key(KEY_ESCAPE); await _wait(4); main.pause_game(); await _wait(6); await _all("camppause"); main.resume_game(); await _wait(4)
	main.toggle_view(); main.hudd.hint_t = 0.0
	for i in 40: hold.call(1.9); await _wait(1)
	await shot.call("camp3", 12, 1.9); main.toggle_view(); Coop.leave(); Cloud._forget(); Cloud.mute(); await _wait(4)
## (nothing of it leaves this copy: Cloud.transport is the stand-in's)
func _shop() -> void:
	var srv = load("res://tests/run.gd").Accounts.new(); srv.shop = "live"; srv.clock_t = int(Time.get_unix_time_from_system()); var u: Ui = main.ui; u.opener = func(_url: String) -> void: pass
	Cloud.store_key = "coop_show"; Cloud.base = "http://check"; Cloud.transport = srv.handle; Cloud._forget(); Store.settings.shopCur = "KRW"; Store.fix_save(); await Cloud.sign_up("kim_ilbyeong", "pass word 1"); await Cloud.sign_out(); Store.fix_save(); await Cloud.sign_up("bong_junseo", "pass word 1")
	var paid := func(o: String, n: int, kind: String, to := "") -> void: await Cloud.order(o, n, "KRW", kind, to); srv.pay(o, int(Time.get_unix_time_from_system()) - 60); await Cloud.order_state(o)
	await paid.call("y7" + "1".repeat(24), 150000, "cash"); await paid.call("y7" + "2".repeat(24), 10, "coin"); await paid.call("y7" + "3".repeat(24), 50000, "cash", "kim_ilbyeong")
	srv.users["lee_byeongjang"] = {"key": "k", "code": "c", "save": null}; var g_ := Cloud.new_give(); srv._give("POST", "/give", srv._j({"id": g_, "to": "bong_junseo", "won": 12000, "free": 2, "used": {}, "d0": 0}), "lee_byeongjang"); await Cloud.give_state(g_)
	await Cloud.give(Cloud.new_give(), "kim_ilbyeong", Store.parts(2000, 1, await Cloud.give_room("kim_ilbyeong")))
	_seats(4, false); Coop.accounts = {0: "kim_ilbyeong", 2: "", 3: "lee_byeongjang"}; Coop.seats[0].name = "김일병"; Coop.seats[1].name = "봉준서"
	u.open_coins(); await _wait(8); await _all("shopcoin"); u.cs_kind = "cash"; u.render_coins(); await _wait(4); await _all("shopwon")
	u.cs_gift = true; u.cs_to = {"id": "kim_ilbyeong", "name": "김일병", "seat": 0}; u.render_coins(); await _wait(4); await _all("shopgift")
	await u._coins_buy(Ui.CASH_PACKS[1]); await _wait(4); await _all("shopwait"); u._coins_stop(""); u.open_coinlog(); await _wait(6); await _all("shoplog"); u.cl_tab = "all"; u.render_coinlog(); await _wait(4); await _all("shoplogall")
	u.close_sub(); Coop.state = ""; Coop.seats = [null, null, null, null]; Cloud._forget(); Cloud.mute()
## a fight with three friends who are only drawn: one beside you, one lying there, one behind you
func _fight() -> void:
	_seats(4, true); Coop.stage = 1
	Coop._begin({"stage": 1, "seed": 7, "seats": [0, 1, 2, 3], "set": Store.for_stage(1)}); var c: Crew = Coop.crew
	for k in 200:
		await _wait(1)
		if main.state == "cutscene": main.cut.skip()
		if main.state == "wait": break
	for k in 240:   # (till what the stage has to show is drawn once, and this copy says that it is there: the bodies are made then)
		if main.co.told: break
		await _wait(1)
	await _wait(4); await _all("wait"); c.go(); await _wait(6); main.hudd.banner_t = 0.0; main.hudd.banner_a = 0.0
	var pl: Player = main.player; pl.invuln = 1e6; pl.yaw = 0.0; pl.pitch = 0.0; var fw := Vector3(0, 0, -1); var put := func(s: int, at: Vector3, fl: int, gun: String) -> void:
		var f: Friend = c.pals[s]; f.pos = at; f.to = at; f.to_v = Vector3.ZERO; f.heard = true; f.age = 0.0; f.flags = fl; f.gun = gun; f.to_yaw = 0.4 * s; f.yaw = f.to_yaw
	put.call(1, pl.pos + fw * 6.0 + Vector3(-1.6, 0, 0), Friend.GROUND, "rifle"); put.call(2, pl.pos + fw * 7.5 + Vector3(1.8, 0, 0), Friend.GROUND | Friend.DOWN, "smg"); put.call(3, pl.pos - fw * 9.0 + Vector3(4.0, 0, 0), Friend.GROUND, "sniper")
	c.pals[1].hp = 0.72; c.pals[2].hp = 0.0; c.pals[3].hp = 0.3; c.pals[1].coins = 1
	var hold := func() -> void:
		for s in [1, 2, 3]: c.pals[s].age = 0.0
		c.pals[2].fell_t = 6.4
	for s: String in sizes:
		var p := s.split("x"); get_window().size = Vector2i(int(p[0]), int(p[1]))
		for k in 10: hold.call(); pl.yaw = 0.0; await _wait(1)
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s-fight-%s.png" % [out, s])
		# (all three of them in one place, before you and then behind you: each name is read, 1.116.0)
		for z: float in [-7.0, 7.0]:
			for w in 40:
				hold.call(); for q in [1, 2, 3]: put.call(q, pl.pos + Vector3(0.2 * q, 0, z), Friend.GROUND | (Friend.DOWN if q == 2 else 0), "rifle")
				await _wait(1)
			var N: Array[Rect2] = (main.find_child("CoopHud", true, false) as CoopHud)._put; var over := 0
			for a in N.size():
				for b in range(a + 1, N.size()): over += int(N[a].intersects(N[b]))
			if N.size() != 3 or over > 0: bad += 1; print("  fight %s: names upon each other %s" % [s, N])
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s-fight%s-%s.png" % [out, "" if z == 0.0 else ("near" if z < 0.0 else "back"), s])
		put.call(1, pl.pos + fw * 6.0 + Vector3(-1.6, 0, 0), Friend.GROUND, "rifle"); put.call(2, pl.pos + fw * 7.5 + Vector3(1.8, 0, 0), Friend.GROUND | Friend.DOWN, "smg"); put.call(3, pl.pos - fw * 9.0 + Vector3(4.0, 0, 0), Friend.GROUND, "sniper")
	main.pause_game(); await _wait(6); await _all("pause"); main.resume_game(); await _wait(4)
	pl.invuln = 0.0; pl.hp = 0.0; await _wait(30); await _all("cont"); main.cont_age = 9.0; main.cont_give_up(); await _wait(8); hold.call(); await _wait(4); await _all("watch")
	c.used = {0: ["봉준서", 2], 1: ["김일병", 0], 2: ["박상병네내무반", 11], 3: ["이병장", 1]}; main.game.conts = 14; main.game.stats.time = 754.0; main.game.stats.shots = 900; main.game.stats.hits = 512; main.co.to_end(); main.game.won_with({"why": "clear", "used": 14}); await _wait(2)
	for k in 400:
		await _wait(1)
		if main.state == "cutscene": main.cut.skip()
		if main.ui.cur == "over": break
	await _wait(80); await _all("over"); main.ui.do_menu.call(); await _wait(6); await _all("back")
	Coop.leave(); await _wait(4); main.ui.sel = 1; main.ui.open_sub("records"); await _wait(4); await _all("records")
