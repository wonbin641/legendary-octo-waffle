extends Node
## The game's own account code (scripts/cloud.gd) against the real account server: server/src/index.js running in
## Cloudflare's runtime on this machine, started by server/test/game.test.mjs, which then runs this. Real requests over
## HTTP, the real key (100,000 rounds), the real answers.
## Run: (in server/) GODOT=/path/to/godot node test/game.test.mjs

var fails := 0
## the ledger of test runs (tests/ledger.gd): each check told, so the ones that have earned the final test can be found
var ledger = preload("res://tests/ledger.gd").new("cloud")
func check(name: String, ok: bool, info = "") -> void:
	print(("ok   " if ok else "FAIL ") + name + ((" " + str(info)) if str(info) != "" else ""))
	if not ok: fails += 1
	ledger.note(name, ok)

## until it is so, or two hundred frames... (a request takes a few)
func _until(cond: Callable, secs := 10.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while not cond.call():
		if Time.get_ticks_msec() - t0 > secs * 1000.0: return false
		await get_tree().process_frame
	return true

func _ready() -> void:
	var url := OS.get_environment("YARR07_ACCOUNTS"); var re := RegEx.new(); re.compile("^http://127\\.0\\.0\\.1:[0-9]{2,5}$")
	if re.search(url) == null: print("FAIL needs the address of a server on this machine in YARR07_ACCOUNTS: run server/test/game.test.mjs"); get_tree().quit(1); return
	Store.ephemeral = true   # (nothing the checks write reaches this machine's own save and settings)
	var C = Cloud; var K = load("res://scripts/cloud.gd")
	var keep_save: Dictionary = Store.save.duplicate(true); var keep_af = Store.settings.get("autoFire", false)
	Store.settings.autoFire = false; Store.easy_only = false   # (a computer that has never chosen a mode: its progress is 하드모드's, Store.wanted)
	C.mute(); C.store_key = "account_check"; C.base = url; C.rounds = K.ROUNDS; C._forget()
	var progress := func(money: int, cleared: Array) -> void:
		Store.save = Store.save0(); Store.save.money = money; Store.save.cleared = cleared.duplicate(); Store.fix_save(); Store.persist()
	var code_re := RegEx.new(); code_re.compile("^([2-9A-HJ-NP-Z]{4}-){3}[2-9A-HJ-NP-Z]{4}$")
	# another device of the same account, at the level of the requests: signs in for itself and writes a save
	var other := func(pw: String, money: int) -> int:
		var li: Dictionary = await C._call("POST", "/login", {"id": "e2e_kid", "key": K.key_of("e2e_kid", pw)})
		var d: Dictionary = Store.save0(); d.money = money; d.cleared = [1, 2]
		var pu: Dictionary = await C._call("PUT", "/save", {"data": d, "base": int(li.json.save.rev)}, str(li.json.token))
		return int(pu.json.get("rev", -1))

	progress.call(5000, [1])
	var t0 := Time.get_ticks_msec(); var up: Dictionary = await C.sign_up("E2E_Kid", "real pass 1"); var t_up := Time.get_ticks_msec() - t0
	check("signing up with the real server: a recovery code of its kind, this device's progress up as rev 1",
		up.ok and code_re.search(str(up.get("recovery", ""))) != null and C.signed_in() and C.id == "e2e_kid" and C.rev == 1 and not C.dirty and C.at > 1700000000, [up.ok, C.id, C.rev, "%d ms" % t_up])
	Store.save.money = 7000; Store.save.cleared = [1, 6]; Store.persist()
	var went: bool = await _until(func() -> bool: return not C.dirty and C.rev == 2)
	check("a save on the device goes up by itself (after its moment's wait)", went and not C.offline, [C.rev, C.dirty, C.offline])
	await C.sign_out()
	check("signing out (1.85.1, the owner's, asked again): the account's progress leaves the device, which starts again as a new player's, nothing cleared (1.85.0 brought back the guest's own from before signing up)",
		not C.signed_in() and int(Store.save.money) == 0 and (Store.save.cleared as Array).is_empty(), [Store.save.money, Store.save.cleared])
	progress.call(0, [])
	var in1: Dictionary = await C.sign_in("e2e_kid", "real pass 1")
	check("signing in on a device with no progress: the account's comes down as it went up", in1.ok and int(Store.save.money) == 7000 and Store.save.cleared == [1, 6] and C.rev == 2 and not C.asking(), [in1, Store.save.money, Store.save.cleared, C.rev])
	var bad: Dictionary = await C.sign_in("e2e_kid", "real pass 1")   # (already signed in: the game's screens do not offer it; the server answers all the same)
	await C.sign_out()
	var wrong: Dictionary = await C.sign_in("e2e_kid", "not the pass"); var taken: Dictionary = await C.sign_up("e2e_kid", "another pass 2")
	check("a wrong password and a taken id are refused by the server, in the game's words", bad.ok and not wrong.ok and str(wrong.error).contains("맞지 않습니다") and not taken.ok and str(taken.error).contains("이미 있는") and not C.signed_in(), [wrong, taken])
	await C.sign_in("e2e_kid", "real pass 1")
	var their_rev: int = await other.call("real pass 1", 900)
	await C.refresh()
	check("another device has saved: looked at, its newer progress comes down here", their_rev == 3 and int(Store.save.money) == 900 and Store.save.cleared == [1, 2] and C.rev == 3 and not C.asking(), [their_rev, Store.save.money, C.rev])
	their_rev = await other.call("real pass 1", 1200)
	Store.save.money = 950; Store.persist()
	var asked: bool = await _until(func() -> bool: return C.asking())
	check("both have saved since: the server refuses this device's save, and the player is asked", asked and their_rev == 4 and int(C.ask.data.money) == 1200 and int(Store.save.money) == 950, [asked, their_rev])
	await C.choose("device")
	var gs: Dictionary = await C._call("GET", "/save", null, C.token)
	check("the answer 'this device's' goes over the account's, as rev 5", not C.asking() and C.rev == 5 and not C.dirty and int(gs.json.save.rev) == 5 and int(gs.json.save.data.money) == 950, [C.rev, gs.status])
	var old_token: String = C.token
	var rc_bad: Dictionary = await C.recover("e2e_kid", "ZZZZ-ZZZZ-ZZZZ-ZZZZ", "brand new pass"); var rc: Dictionary = await C.recover("e2e_kid", str(up.recovery).to_lower(), "brand new pass")
	var old_tok: Dictionary = await C._call("GET", "/save", null, old_token); var old_pw: Dictionary = await C._call("POST", "/login", {"id": "e2e_kid", "key": K.key_of("e2e_kid", "real pass 1")})
	check("the recovery code sets a new password: a new code, the old sign-in and the old password dead, the progress as it was",
		not rc_bad.ok and str(rc_bad.error).contains("복구 코드") and rc.ok and code_re.search(str(rc.recovery)) != null and rc.recovery != up.recovery and int(old_tok.status) == 401 and int(old_pw.status) == 401 and C.signed_in() and C.rev == 5 and not C.asking(),
		[rc_bad, rc.ok, old_tok.status, old_pw.status, C.rev])
	# 이지모드·하드모드 (1.68.0, the owner's): the mode chosen goes up with the save, as the later choice and not as progress; a device
	# signing in whose own choice is older takes the account's, and nobody is asked about it. Each mode its own progress (1.70.0,
	# the owner's): what was played until then is 하드모드's, and 이지모드 starts from nothing; both go up and come down together
	Store.set_mode("easy"); var m_t := int(Store.save.mode_t); var m_fresh: bool = int(Store.save.money) == 0 and int(Store.by_mode(Store.save).hard.money) == 950
	var m_went: bool = await _until(func() -> bool: return not C.dirty and C.rev == 6)
	var m_gs: Dictionary = await C._call("GET", "/save", null, C.token); var m_up = m_gs.json.get("save", {}).get("data", {}) if m_gs.json.get("save") is Dictionary else {}
	await C.sign_out(); Store.save.mode = "hard"; Store.save.mode_t = m_t - 60; Store.persist()   # (this device's own choice, a minute older)
	var m_in: Dictionary = await C.sign_in("e2e_kid", "brand new pass"); var m_bm: Dictionary = Store.by_mode(Store.save)
	check("이지모드 (1.68.0): the mode chosen goes up with the save (rev 6), and comes down to a device whose own choice is older; nobody is asked, the progress as it was (1.70.0: 이지모드's its own, from nothing; 하드모드's kept, up on the account too)",
		m_fresh and m_went and m_up is Dictionary and str(m_up.get("mode", "")) == "easy" and int(m_up.get("mode_t", 0)) == m_t and int(Store.by_mode(m_up).hard.money) == 950 and m_in.ok and Store.mode() == "easy" and int(Store.save.mode_t) == m_t
		and not C.asking() and C.rev == 6 and int(m_bm.easy.money) == 0 and int(m_bm.hard.money) == 950,
		[m_fresh, m_went, m_up.get("mode", "") if m_up is Dictionary else null, m_in.ok, Store.save.mode, C.rev, C.asking(), m_bm.easy.money, m_bm.hard.money])
	# what friends hand each other in the 내무반 (1.120.0, the owner's C-41: "건네기를 계정 서버가 맡게 고쳐"): off the one's account and onto the
	# other's, by the server; and a save changed by hand is no money to hand over
	Store.save.money = 5000; Store.persist(); await _until(func() -> bool: return not C.dirty)
	var pk: String = K.key_of("e2e_pal", "pal's pass 1"); var pr: Dictionary = await C._call("POST", "/register", {"id": "e2e_pal", "key": pk}); var ptok := str(pr.json.get("token", "")); var had: int = Store.coins(); var g_id: String = C.new_give()
	var hand := func() -> Array: return [Store.purse(), Store.coins() - had, Store.won_got(), Store.coins_got()]
	var room: Dictionary = await C.give_room("E2E_Pal"); var gave: Dictionary = await C.give(C.new_give(), "e2e_pal", Store.parts(3000, 2, room)); var g1: Array = hand.call()
	var on_: Dictionary = await C._call("POST", "/give", {"id": g_id, "to": "e2e_kid", "wgot": 1000, "got": 1, "used": {}, "d0": 0}, ptok); var came: Dictionary = await C.give_state(g_id); var g2: Array = hand.call(); var L: Dictionary = await C.gives()
	check("1.120.0: money and coins go from one account to another over the real server, once and whole: off the giver's at once, on the friend's with the answer; what may still go that day, and the list of what changed hands",
		room.ok and [room.won, room.coin, room.won_his, room.coin_his] == [1000000, 5, false, false] and gave.ok and [gave.from, gave.to, gave.won, gave.coin] == ["e2e_kid", "e2e_pal", 3000, 2] and g1 == [2000, -2, 0, 0] and int(on_.status) == 200
		and came.ok and [came.from, came.won, came.coin] == ["e2e_pal", 1000, 1] and g2 == [3000, -1, 1000, 1] and L.ok and L.gives.map(func(q: Dictionary) -> Array: return [q.way, q.who, q.won, q.coin]) == [["from", "e2e_pal", 1000, 1], ["to", "e2e_pal", 3000, 2]], [room, gave, g1, on_.status, came, g2, L])
	Store.save.coin["got"] = {"ace": 9999}; Store.save.coin["wgot"] = {"ace": 9000000}; Store.save.coin["cash"] = {"y7" + "0".repeat(24): 5000000}; Store.persist(); var forged := [Store.coins_got(), Store.won_got(), Store.cash()]; var f_went: bool = await _until(func() -> bool: return not C.dirty)
	var f_now := [Store.coins_got(), Store.won_got(), Store.cash()]; var f_no: Dictionary = await C.give(C.new_give(), "e2e_pal", {"got": 2, "wgot": 2000}); var f_cash: Dictionary = await C.give(C.new_give(), "e2e_pal", {"cash": 1})
	check("1.120.0: money and coins written into the save by hand are gone once the server has seen it, and none of them can be handed over (the owner's C-40: \"이문제는 심각한 문제야\")",
		forged == [9999, 9000000, 5000000] and f_went and f_now == [1, 1000, 0] and not f_no.ok and int(f_no.status) == 409 and str(f_no.error).contains("남아 있지 않습니다") and not f_cash.ok and int(f_cash.status) == 409 and hand.call() == [3000, -1, 1000, 1], [forged, f_went, f_now, f_no, f_cash, hand.call()])
	await C._call("POST", "/delete", {"key": pk}, ptok)
	var del_bad: Dictionary = await C.delete_account("real pass 1"); var del: Dictionary = await C.delete_account("brand new pass")
	var after: Dictionary = await C.sign_in("e2e_kid", "brand new pass")
	check("deleting the account with the password: gone from the server, the device's own progress kept", not del_bad.ok and del.ok and not after.ok and not C.signed_in() and int(Store.by_mode(Store.save).hard.money) == 950, [del_bad, del, after])
	C.base = "http://127.0.0.1:9"   # (nothing listens there)
	var t1 := Time.get_ticks_msec(); var none: Dictionary = await C.sign_in("e2e_kid", "brand new pass"); var t_none := Time.get_ticks_msec() - t1
	check("no server to reach: the game says so (and soon), and nobody is signed in", not none.ok and str(none.error).contains("서버에 연결하지 못했습니다") and not C.signed_in() and t_none < 15000, [none, "%d ms" % t_none])
	C._forget()
	for f in ["account_check", "account_check_before", "account_check_guest", "account_check_left"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://%s.json" % f))
	C.store_key = "account"; C.mute()
	Store.save = keep_save; Store.settings.autoFire = keep_af; Store.fix_save(); Store.persist()
	ledger.save(); print("ALL OK" if fails == 0 else "%d FAILED" % fails)
	get_tree().quit(1 if fails else 0)
