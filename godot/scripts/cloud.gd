extends Node
## The account: sign in with an id and your progress is kept on the game's server too (server/ at the top of the
## repository: Cloudflare Workers and a D1 database), so a phone, a computer and a browser go on from the same place.
## Nobody has to sign in: without it the game saves on the device as it always has.
##
## The password never leaves the device. What goes to the server is a key stretched from it here (PBKDF2-HMAC-SHA256,
## the id as salt, 100,000 rounds: slow on purpose, so a stolen database is slow to guess against), a few milliseconds
## of it each frame. The server knows a signed-in device by a token, kept with the id in the game's own storage.
##
## Which progress stays is never decided behind the player's back when both sides have some: the account's save has a
## number (rev) that goes up with each write, a device sends the number it last saw with its own save, and when another
## device has written in between and this one has changes too, the player is asked (ask). A device with no progress of
## its own takes the account's; an account with none takes the device's.
##
## The account's progress is the account's, not the device's (1.85.0, the owner's: "스테이지가 클리어된 계정으로 로그인을 하고,
## 로그아웃을 했을때 스테이지가 깬 상태로 남아있는 버그를 수정해"): the moment it takes the device's place, or the device's own
## goes up to it, what the device held as a guest is kept aside (guest), and signing out (or the server's ending the sign-in)
## brings that back. What the account had here and the server not yet (no connection) is kept aside under its id (left), and
## goes on from there when it signs in here again.

const BASE := "https://accounts.yarr07.workers.dev"   # the server (server/ at the top of the repository); "" would mean none: then the game shows no account at all
## the pages the server answers from a browser (server/wrangler.toml, ORIGINS): the web game anywhere else (the claude.ai
## artifact, a copy on another site) shows no account, rather than one whose every request the browser would refuse
const WEB_PAGES := ["https://wonbin641.github.io"]
const ROUNDS := 100000    # the key's stretching (the server's kdf 1)
const ID_MIN := 3; const ID_MAX := 16; const PW_MIN := 8; const PW_MAX := 64
const RETRY := 15.0; const RETRY_MAX := 300.0   # the server not reached: again in 15 s, then twice as long each time, 5 minutes at most
const PATIENCE := 16.0    # how long an answer is waited for: two addresses that lead nowhere (4 s each, project.godot) and still time for the third (12 until 1.119.0)

## "sign": signed in or out. "sync": a save has gone up, or could not. "ask": a choice to make. "applied": the account's
## progress is now this device's. "guest": signed out, the device starts again as a new player's (1.85.1; 1.85.0: the guest's own back). "busy":
## working (the key, a request): progress has how far. "came": coins or money have come that this device had not seen: by an order, from a friend (came)
signal changed(what: String)

var base := BASE
var rounds := ROUNDS
var store_key := "account"     # where the device keeps who is signed in (Store's storage)
var transport := Callable()    # (the checks: stands in for the network) func(method, path, body, token) -> {status, json}
var idle := Callable()         # is the game at rest in the menu? (main) Only then is the account's progress put in place of the device's
var id := ""; var token := ""; var rev := 0; var dirty := false; var at := 0
var ask := {}                  # a choice to make: the account's save {data, rev, updated}, against this device's
var incoming := {}             # the account's newer save, waiting for the menu
var busy := false; var progress := 0.0
var offline := false           # the last try did not reach the server
var lost := false              # signed out by the server (the password was set again somewhere, or 180 days away): sign in again
var own := false               # since signing in, the device's save is still its own (the guest's): nothing of the account's has
                               # taken its place, nor has it gone up (only while the player is asked which progress)
var _due := {}                 # signed out by the server under a stage in play: a new player's progress in the menu (_go_guest)
var left_behind := false       # signed out by an earlier version with progress on the device: the player is asked once (clean_up)
var came := {}                 # what has just come that way: the order's name -> [money and not coins, how many] (1.118.0: a friend's gift, or paid for elsewhere; 1.120.0: a hand-over's name, or "got" and "wgot": handed over by friends)
var _wait := 0.0; var _fails := 0; var _applying := false; var _talking := false
var _miss := 0                 # what the last request failed of (_unheard)
var _asks := 0; var _told := 0  # the requests that bring the ledger (what was bought, what changed hands), numbered as they go; the latest whose answer is in (_coin_merge)
func _asked() -> int: _asks += 1; return _asks

func enabled() -> bool: return base != ""
func signed_in() -> bool: return token != ""
func asking() -> bool: return not ask.is_empty()

func _ready() -> void:
	if OS.has_feature("web"):
		var o := str(JavaScriptBridge.eval("(function(){try{return window.YARR07_API||''}catch(e){return ''}})()"))
		var re := RegEx.new(); re.compile("^http://(127\\.0\\.0\\.1|localhost):[0-9]{2,5}$")
		if re.search(o) != null: base = o   # (the browser checks: a server on this very machine, and nowhere else)
		elif not WEB_PAGES.has(str(JavaScriptBridge.eval("(function(){try{return location.origin||''}catch(e){return ''}})()"))): base = ""
	var d = Store._read(store_key)
	if d is Dictionary and str(d.get("token", "")) != "":
		id = str(d.get("id", "")); token = str(d.token); rev = int(d.get("rev", 0)); dirty = bool(d.get("dirty", false)); at = int(d.get("at", 0)); own = bool(d.get("own", false))
	elif d is Dictionary and d.get("due") is Dictionary: _due = d.due   # (the game was shut under a stage after the server signed it out)
	Store.saved.connect(_on_saved)
	if enabled() and signed_in(): refresh.call_deferred()
	elif enabled() and d is Dictionary and not bool(d.get("clean", false)) and _due.is_empty():   # (signed out before 1.85.1)
		if fresh(Store.stored()): _keep()   # (nothing of anyone's on the device: nothing to ask)
		else: left_behind = true

## (the checks) nothing goes to a server in this run, whoever is signed in on this machine; what the device keeps of the
## sign-in is not touched
func mute() -> void:
	base = ""; transport = Callable(); id = ""; token = ""; rev = 0; dirty = false; at = 0; ask = {}; incoming = {}; offline = false; lost = false; own = false; _due = {}; left_behind = false

func _keep() -> void:
	var out := {"clean": true}   # (signed out since 1.85.1, or asked once since: nothing of an account's left on the device as its own, clean_up)
	if not _due.is_empty(): out["due"] = _due
	Store._write(store_key, {"id": id, "token": token, "rev": rev, "dirty": dirty, "at": at, "own": own} if signed_in() else out)

## signed out by an earlier version, the device may hold an account's progress as its own (1.85.1, the owner's, asked again:
## "스테이지가 클리어된 계정으로 로그인을 하고, 로그아웃을 했을때 스테이지가 깬 상태로 남아있는 버그를 수정해"; 1.84.0 left it
## there as it signed out, and 1.85.0 brought back what the device had before signing in, which on such a device was that). The
## game cannot tell it from a guest's own, nor from what an account deleted left (the device keeps that), so the player is
## asked once, on the 메인메뉴 (Ui, the dialog old_out): clean_up. A device never signed in has no sign-in kept at all and is
## not asked; nor one signed out since 1.85.1 ("clean"), nor one with nothing of anyone's on it
func clean_up(start_over: bool) -> void:
	var was := left_behind; left_behind = false
	if not was or signed_in() or busy: return
	if start_over:   # (a new player's, as signing out does since 1.85.1; what it held kept aside on the device, account_before, as _apply keeps what an account's replaces)
		Store._write(store_key + "_before", Store.stored())
		_lay({}); changed.emit("guest")
	if Store._read(guest_key()) != null: Store._write(guest_key(), {})   # (what 1.85.0 kept there is not brought back)
	_keep()   # ("clean": not asked again)

## where 1.85.0 kept the guest's own progress while an account's was in its place (emptied as the account signs out, never
## brought back since 1.85.1), and what accounts left here unsent ({id: {rev, save}}): Store's storage, beside the sign-in
func guest_key() -> String: return store_key + "_guest"
func left_key() -> String: return store_key + "_left"

# ---------------- the key ----------------
## PBKDF2-HMAC-SHA256, one block (32 bytes), a part at a time
class Kdf:
	var ctx := HashingContext.new()
	var ipad := PackedByteArray(); var opad := PackedByteArray(); var u := PackedByteArray()
	var a0 := 0; var a1 := 0; var a2 := 0; var a3 := 0
	var left := 0
	func _init(password: PackedByteArray, salt: PackedByteArray, n: int) -> void:
		var k := password
		if k.size() > 64: ctx.start(HashingContext.HASH_SHA256); ctx.update(k); k = ctx.finish()
		k.resize(64); ipad.resize(64); opad.resize(64)
		for i in 64: ipad[i] = k[i] ^ 0x36; opad[i] = k[i] ^ 0x5c
		u = _mac(salt + PackedByteArray([0, 0, 0, 1])); _fold(); left = n - 1
	func _mac(msg: PackedByteArray) -> PackedByteArray:
		ctx.start(HashingContext.HASH_SHA256); ctx.update(ipad); ctx.update(msg); var inner := ctx.finish()
		ctx.start(HashingContext.HASH_SHA256); ctx.update(opad); ctx.update(inner); return ctx.finish()
	func _fold() -> void:
		a0 ^= u.decode_s64(0); a1 ^= u.decode_s64(8); a2 ^= u.decode_s64(16); a3 ^= u.decode_s64(24)
	func step(n: int) -> void:
		for i in mini(n, left): u = _mac(u); _fold()
		left -= mini(n, left)
	func out() -> PackedByteArray:
		var o := PackedByteArray(); o.resize(32); o.encode_s64(0, a0); o.encode_s64(8, a1); o.encode_s64(16, a2); o.encode_s64(24, a3)
		return o

static func clean_id(t: String) -> String:
	return t.strip_edges().to_lower()

static func id_error(i: String) -> String:
	var re := RegEx.new(); re.compile("^[a-z0-9_]{%d,%d}$" % [ID_MIN, ID_MAX])
	return "" if re.search(i) != null else "아이디는 영문 소문자, 숫자, 밑줄(_)로 %d~%d자입니다" % [ID_MIN, ID_MAX]

static func pw_error(p: String) -> String:
	if p.length() < PW_MIN: return "비밀번호는 %d자 이상입니다" % PW_MIN
	return "" if p.length() <= PW_MAX else "비밀번호는 %d자까지입니다" % PW_MAX

## the key the server knows a password by, all at once (the checks; the game works it out a part each frame: stretch)
static func key_of(the_id: String, password: String, n := ROUNDS) -> String:
	var k := Kdf.new(password.to_utf8_buffer(), ("yarr07:" + clean_id(the_id)).to_utf8_buffer(), n)
	k.step(k.left)
	return k.out().hex_encode()

## the same key, worked out without holding the game up: in a browser by the browser's own PBKDF2 (off the game's
## thread, a tenth of a second), elsewhere here, some 30 ms of it each frame
func stretch(the_id: String, password: String) -> String:
	var salt := "yarr07:" + clean_id(the_id)
	if OS.has_feature("web"):
		var k := await _stretch_web(password, salt)
		if k != "": return k
	var k2 := Kdf.new(password.to_utf8_buffer(), salt.to_utf8_buffer(), rounds)
	while k2.left > 0:
		var t0 := Time.get_ticks_msec()
		while k2.left > 0 and Time.get_ticks_msec() - t0 < 30: k2.step(400)
		progress = 1.0 - float(k2.left) / float(rounds); changed.emit("busy")
		if k2.left > 0: await get_tree().process_frame
	return k2.out().hex_encode()

## the browser's PBKDF2 (Web Crypto): "" when the page has none (then the game's own does it)
func _stretch_web(password: String, salt: String) -> String:
	var js := "(function(p,s,n){window.__yarrKey='';try{var e=new TextEncoder();crypto.subtle.importKey('raw',e.encode(p),'PBKDF2',false,['deriveBits'])" \
		+ ".then(function(k){return crypto.subtle.deriveBits({name:'PBKDF2',salt:e.encode(s),iterations:n,hash:'SHA-256'},k,256)})" \
		+ ".then(function(b){window.__yarrKey=Array.from(new Uint8Array(b)).map(function(x){return x.toString(16).padStart(2,'0')}).join('')})" \
		+ ".catch(function(){window.__yarrKey='none'})}catch(x){window.__yarrKey='none'}})(%s,%s,%d)"
	JavaScriptBridge.eval(js % [JSON.stringify(password), JSON.stringify(salt), rounds])
	for i in 600:
		var got := str(JavaScriptBridge.eval("(function(){var k=window.__yarrKey||'';if(k)window.__yarrKey='';return k})()"))
		if got.length() == 64: return got
		if got == "none": return ""
		await get_tree().process_frame
	return ""

# ---------------- the server ----------------
func _call(method: String, path: String, body = null, tok := "") -> Dictionary:
	if transport.is_valid(): return await transport.call(method, path, body, tok)
	var req := HTTPRequest.new(); req.timeout = PATIENCE; req.accept_gzip = false; add_child(req)
	if Trust.how() != null: req.set_tls_options(Trust.how())   # (the game's own list of authorities beside the computer's: 1.119.1)
	var head := PackedStringArray()
	if body != null: head.push_back("Content-Type: application/json")
	if tok != "": head.push_back("Authorization: Bearer " + tok)
	var how := HTTPClient.METHOD_GET if method == "GET" else (HTTPClient.METHOD_PUT if method == "PUT" else HTTPClient.METHOD_POST)
	var sent := req.request(base + path, head, how, JSON.stringify(body) if body != null else "")
	if sent != OK: req.queue_free(); return _unheard(-int(sent), method, path)
	var res: Array = await req.request_completed   # [result, code, headers, body]
	req.queue_free()
	if int(res[0]) != HTTPRequest.RESULT_SUCCESS: return _unheard(int(res[0]), method, path)
	_miss = 0
	var j = JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())
	return {"status": int(res[1]), "json": j if j is Dictionary else {}}

## no answer (n: the engine's own number for what went wrong, HTTPRequest.Result; below 0, the request could not even be made). It goes into the game's
## log (user://logs, once until it changes) and stands behind the words the player reads: every way a line can fail used to look the same (1.119.1)
func _unheard(n: int, method: String, path: String) -> Dictionary:
	if n != _miss: _miss = n; print("the account server was not reached: %d (%s %s)" % [n, method, path.get_slice("?", 0)])
	return {"status": 0, "json": {}, "why": n}
static func unheard(n: int) -> String:
	var tail := " (%d)" % n if n != 0 else ""
	match n:
		HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR: return "서버와 안전하게 연결하지 못했습니다. 기기의 날짜와 시각이 맞는지 확인하고 다시 해 주세요." + tail
		HTTPRequest.RESULT_TIMEOUT: return "서버가 제때 대답하지 않았습니다. 인터넷 연결을 확인하고 다시 해 주세요." + tail
	return "서버에 연결하지 못했습니다. 인터넷 연결을 확인하고 다시 해 주세요." + tail

## why it did not work, for the player
static func why(r: Dictionary, doing: String) -> String:
	var e := str((r.json as Dictionary).get("error", ""))
	match int(r.status):
		0: return unheard(int(r.get("why", 0)))
		409: return "이미 있는 아이디입니다. 다른 아이디를 써 주세요."
		401:
			if e == "auth": return "로그인이 끝났습니다. 다시 로그인해 주세요."
			return "아이디 또는 복구 코드가 맞지 않습니다" if doing == "recover" else ("비밀번호가 맞지 않습니다" if doing == "delete" else "아이디 또는 비밀번호가 맞지 않습니다")
		429:
			var m := maxi(1, ceili(float((r.json as Dictionary).get("wait", 60)) / 60.0))
			return "여러 번 틀렸거나 너무 자주 시도했습니다. 약 %d분 뒤에 다시 해 주세요." % m
		400: return "입력한 것을 다시 확인해 주세요"
	return "서버에 문제가 있습니다. 잠시 뒤에 다시 해 주세요."

func _busy(on: bool) -> void:
	busy = on; progress = 0.0; changed.emit("busy")

func _signed(i: String, tok: String) -> void:
	if not _due.is_empty(): _go_guest(_due)   # (signed out by the server under a stage, and in again before the menu was reached)
	if not signed_in():   # (signed in already, which the screens never offer: the device's save stays as it was)
		own = true; _guest_coins()   # (a guest's coins: nothing bought nor used of it goes into the account, 1.86.0)
	left_behind = false   # (signing in settles it: the account's progress or this device's, and signing out leaves a new player's)
	id = i; token = tok; rev = 0; dirty = false; at = 0; ask = {}; incoming = {}; offline = false; lost = false; _fails = 0; _wait = 0.0; _keep(); changed.emit("sign")

## the device's coin record as a guest's (Store.coin_own): nothing bought, nor used of what was bought (1.86.0). A guest never holds
## any (signing out lays a new player's, _lay), but a save edited by hand, or an account deleted here, could; so signing in from a
## guest's save and deleting the account make sure
func _guest_coins() -> void:
	var c := Store.coin_fix(Store.save.get("coin"), Store.today()); var o := Store.coin_own(c)
	if o == c: return
	_applying = true; Store.save.coin = o; Store.persist(); _applying = false
	changed.emit("coin")

## the device forgets who was signed in (by_server: it was the server that ended it, and the player is told to sign in again)
func _forget(by_server := false) -> void:
	id = ""; token = ""; rev = 0; dirty = false; at = 0; ask = {}; incoming = {}; offline = false; lost = by_server; own = false; _fails = 0; _wait = 0.0; _keep(); changed.emit("sign")

## how things stand as the device signs out: whether its save is still its own (it stays), and whether it holds what the
## account has not got (it is kept aside for the account)
func _leaving() -> Dictionary:
	return {"own": own, "left": not own and (dirty or asking()), "id": id, "rev": rev}

## the device's save stops being only its own (the account's takes its place, or it goes up to the account): from here, signing
## out leaves the device a new player's (1.85.1; 1.85.0 kept it aside as the guest's, to come back then)
func _guest_keep() -> void:
	own = false

## a save's progress in place of the device's (a new player's as an account signs out, what an account left here): the coins the device knows
## joined to its own (a coin used is used, whoever's progress; but the coins bought are the laid save's alone, 1.86.0), and the mode chosen later kept
func _lay(d: Dictionary) -> void:
	var day := Store.today(); var coin := Store.coin_merge(Store.coin_fix(Store.save.get("coin"), day), Store.coin_fix(d.get("coin"), day), true)   # (the coins bought, and those of them used, d's alone: an account's never go to a guest or to another account, 1.86.0)
	var mine := mode_of(Store.save); var theirs := mode_of(d)
	_applying = true
	Store.save = Store.save0(); Store.save.merge(d.duplicate(true), true); Store.fix_save(); Store.save.coin = coin
	if int(mine[1]) >= int(theirs[1]): Store.save.mode = mine[0]; Store.save.mode_t = mine[1]
	Store.align(); Store.persist()
	_applying = false

## signed out (st: _leaving, as it was): the account's progress leaves the device, which starts again as a new player's, nothing
## cleared (1.85.1, the owner's, asked again: "스테이지가 클리어된 계정으로 로그인을 하고, 로그아웃을 했을때 스테이지가 깬 상태로
## 남아있는 버그를 수정해"). 1.85.0 brought back what the device had before signing in; but a device signed out before 1.85.0
## still had the account's progress then (1.84.0 left it there), taken for the guest's own at the next sign-in, so the cleared
## stages came back. What the account had not got goes aside under its id. true: the progress on the device has changed
func _go_guest(st: Dictionary) -> bool:
	_due = {}
	if bool(st.get("own", false)): _guest_coins(); _keep(); return false   # (its save was still its own: it stays, but not the account's coins bought, come down as it signed in while the player was still asked which progress: 1.86.0)
	if bool(st.get("left", false)):
		var all = Store._read(left_key())
		if not (all is Dictionary): all = {}
		all[str(st.get("id", ""))] = {"rev": int(st.get("rev", 0)), "save": Store.stored()}
		Store._write(left_key(), all)
	_lay({})   # (the coins the device knows and the mode chosen stay: _lay)
	if Store._read(guest_key()) != null: Store._write(guest_key(), {})   # (what 1.85.0 kept there is not brought back)
	_keep(); changed.emit("guest")
	return true

## signing in where the account left something here unsent as it signed out: that is this device's progress again (what it had
## till then kept aside as account_before, as _apply does), at the rev it was on, to go up if nobody has written since (_settle)
func _pick_up() -> void:
	var all = Store._read(left_key())
	if not (all is Dictionary) or not (all.get(id) is Dictionary): return
	var l: Dictionary = all[id]; all.erase(id); Store._write(left_key(), all)
	if not (l.get("save") is Dictionary): return
	Store._write(store_key + "_before", Store.stored())
	_guest_keep(); _lay(l.save)
	rev = int(l.get("rev", 0)); dirty = true; _keep(); changed.emit("applied")

## a new account: {ok, error} or {ok, recovery}. This device's progress goes up to it
func sign_up(new_id: String, password: String) -> Dictionary:
	var i := clean_id(new_id); var e := id_error(i)
	if e == "": e = pw_error(password)
	if e != "" or busy: return {"ok": false, "error": e}
	_busy(true)
	var r := await _call("POST", "/register", {"id": i, "key": await stretch(i, password), "kdf": 1})
	if int(r.status) != 201 or str(r.json.get("token", "")) == "": _busy(false); return {"ok": false, "error": why(r, "up")}
	_signed(i, str(r.json.get("token", ""))); _drop_left(i); await _settle(null); _busy(false)
	return {"ok": true, "recovery": str(r.json.get("recovery", ""))}

func sign_in(the_id: String, password: String) -> Dictionary:
	var i := clean_id(the_id); var e := id_error(i)
	if e == "" and password == "": e = "비밀번호를 넣어 주세요"
	if e != "" or busy: return {"ok": false, "error": e}
	_busy(true)
	var r := await _call("POST", "/login", {"id": i, "key": await stretch(i, password)})
	if int(r.status) != 200 or str(r.json.get("token", "")) == "": _busy(false); return {"ok": false, "error": why(r, "in")}
	_signed(i, str(r.json.get("token", ""))); _pick_up(); await _settle(r.json.get("save")); _busy(false)
	return {"ok": true}

## the password forgotten: the recovery code sets a new one (and is itself replaced: the answer has the new code)
func recover(the_id: String, code: String, password: String) -> Dictionary:
	var i := clean_id(the_id); var e := id_error(i)
	if e == "" and code.strip_edges() == "": e = "복구 코드를 넣어 주세요"
	if e == "": e = pw_error(password)
	if e != "" or busy: return {"ok": false, "error": e}
	_busy(true)
	var r := await _call("POST", "/recover", {"id": i, "recovery": code, "key": await stretch(i, password), "kdf": 1})
	if int(r.status) != 200 or str(r.json.get("token", "")) == "": _busy(false); return {"ok": false, "error": why(r, "recover")}
	_signed(i, str(r.json.get("token", ""))); _pick_up(); await _settle(r.json.get("save")); _busy(false)
	return {"ok": true, "recovery": str(r.json.get("recovery", ""))}

## this device forgets the account: its progress stays on the account, and the device starts again as a new player's (1.85.1;
## 1.85.0 brought back the device's own from before signing in; until then the account's stayed). true: the progress on the
## device has changed
func sign_out() -> bool:
	if not signed_in() or busy: return false
	_busy(true)
	if dirty and ask.is_empty(): await _push()   # (what is not up yet goes up first, if the server answers)
	if not signed_in(): _busy(false); return true   # (the server had already ended it: _lose)
	var tok := token; var st := _leaving()
	_forget(); var back := _go_guest(st)
	await _call("POST", "/logout", null, tok)     # (the device has forgotten either way)
	_busy(false)
	return back

## what an account left here unsent, dropped (the account deleted; a new one under its id)
func _drop_left(the_id: String) -> void:
	var all = Store._read(left_key())
	if all is Dictionary and all.has(the_id): all.erase(the_id); Store._write(left_key(), all)

## the account and all it holds, gone from the server: needs the password again. The device keeps its own progress
func delete_account(password: String) -> Dictionary:
	if not signed_in() or busy: return {"ok": false, "error": ""}
	if password == "": return {"ok": false, "error": "비밀번호를 넣어 주세요"}
	_busy(true)
	var r := await _call("POST", "/delete", {"key": await stretch(id, password)}, token)
	if int(r.status) == 401 and str(r.json.get("error", "")) == "auth": _lose(); _busy(false); return {"ok": false, "error": why(r, "delete")}
	if int(r.status) != 200: _busy(false); return {"ok": false, "error": why(r, "delete")}
	var was := id; _forget(); _drop_left(was); Store._write(guest_key(), {}); _guest_coins(); _busy(false)   # (the account is gone: its progress here is the device's own now, but not the coins it bought: 1.86.0)
	return {"ok": true}

# ---------------- which progress ----------------
## a save's progress as the game holds it once loaded, as text: two saves are the same progress when these are the same. Each
## mode's (1.70.0: Store.by_mode), whichever is at the top; the mode chosen is not progress (_mode_merge)
func shape(d: Dictionary) -> String:
	return JSON.stringify(Store.by_mode(d))
func same(a: Dictionary, b: Dictionary) -> bool: return shape(a) == shape(b)
func fresh(a: Dictionary) -> bool: return shape(a) == shape(Store.save0())

## a save for the choice, mode by mode (1.70.0: each has its own progress): [the mode's name, its line], its line the bag, the
## stages cleared and the guns owned
func summary(d: Dictionary) -> Array:
	var bm := Store.by_mode(d); var out := []
	for m in Store.MODES: out.push_back([Store.MODE_NAME[m], line_of(bm[m])])
	return out
static func line_of(p: Dictionary) -> String:
	var cl = p.get("cleared", []); var ow = p.get("owned", [])
	return "가방 %s · 클리어 %d / %d · 가진 총 %d자루" % [Store.won(int(p.get("money", 0))), (cl as Array).size() if cl is Array else 0, Store.clearable().size(), ((ow as Array).size() if ow is Array else 0) + 1]

## a moment on the server's clock, as this device's day and time
static func when(unix: int) -> String:
	if unix <= 0: return ""
	var d := Time.get_datetime_dict_from_unix_time(unix + int(Time.get_time_zone_from_system().bias) * 60)
	return "%d월 %d일 %02d:%02d" % [d.month, d.day, d.hour, d.minute]

## just signed in: the account's progress against this device's
func _settle(remote) -> void:
	if not (remote is Dictionary) or not (remote.get("data") is Dictionary): _guest_keep(); dirty = true; await _push(); return   # nothing kept there yet: this device's goes up
	_mode_merge(remote.data); _coin_merge(remote.data)
	if same(remote.data, Store.stored()): _in_step(remote); return
	if fresh(Store.stored()): _apply(remote); return   # a device with no progress of its own takes the account's
	if not own and rev > 0 and int(remote.get("rev", 0)) == rev: dirty = true; await _push(); return   # what the account left here (_pick_up), nobody having written since: it goes up
	ask = remote; changed.emit("ask")

func _in_step(remote: Dictionary, n := 0) -> void:   # (n: the number of the request the account's save came with, _asked)
	_guest_keep()   # (the device's progress and the account's are one from here)
	rev = int(remote.get("rev", 0)); at = int(remote.get("updated", 0)); offline = false; _fails = 0
	dirty = _mode_merge(remote.get("data", {}))   # (the same progress: only this device's mode, chosen later, has to go up)
	dirty = _coin_merge(remote.get("data", {}), n, true) or dirty   # (...or coins of this device's the account has not seen, 1.80.0)
	if dirty: _wait = 0.0
	_keep(); changed.emit("sync"); _even_up()

## the mode chosen on the 초기화면 (Store.wanted) is not progress: between this device and the account the one chosen later wins,
## and nobody is asked. The account's, if later, comes down here; true when this device's is the later (it has to go up)
static func mode_of(d: Dictionary) -> Array:
	var t = d.get("mode_t", 0)
	return [str(d.get("mode", "")), int(t) if (t is float or t is int) else 0]
func _mode_merge(remote_data) -> bool:
	if not (remote_data is Dictionary): return false
	var o := Store.own(); var mine := mode_of(o); var theirs := mode_of(remote_data)   # (o: in a friend's game your own save, not the copy of his: 1.118.0, here and below)
	if int(theirs[1]) > int(mine[1]) and Store.MODES.has(theirs[0]):
		_applying = true; o.mode = theirs[0]; o.mode_t = theirs[1]; _line_up(); Store.persist(); _applying = false
		changed.emit("mode"); return false
	return int(mine[1]) > int(theirs[1])
## the coins (1.80.0, Store.coin_merge): the account's and this device's records joined whichever progress is kept, nobody asked,
## at rest or in a stage (a coin used on another device is used here too). true when the account lacks some of this device's
## (they have to go up)
## The coins bought come with the account's record, the server's word (1.86.0), and since 1.120.0 what friends handed each other (Store.LEDGER):
## asked, the number of the request it came in answer to (_asked); an answer overtaken on its way by a later one's leaves them as the later said.
## settled: the account's progress and the one here are the same, or are to be, and so is how much of the money handed over is off it (Store.done_as)
func _coin_merge(remote_data, asked := 0, settled := false) -> bool:
	if not (remote_data is Dictionary): return false
	var day := Store.today(); var o := Store.own(); var theirs := Store.coin_fix(remote_data.get("coin"), day); var mine := Store.coin_fix(o.get("coin"), day)
	if asked > 0:
		if asked < _told: theirs = Store.led_as(theirs, mine)
		else: _told = asked
	var both := Store.coin_merge(mine, theirs)
	if own or settled: both = Store.done_as(both, theirs)   # (a guest's progress has paid for nothing the account handed over, nor owes it: the account's own did)
	if both != mine:
		_applying = true; o.coin = both; Store.persist(); _applying = false
		changed.emit("coin")
		if not own: _newly(mine, both)   # (just signing in: what the account has had all along is no news)
	return both != theirs
## the orders whose coins or money this device had not seen yet: bought on another device or after the game was shut, or by a friend
## for this player (선물하기, 1.118.0); and what friends handed over (1.120.0) that nobody has told of yet: in a room it is said as it comes (Coop)
func _newly(was: Dictionary, now: Dictionary) -> void:
	came = {}; var here := Coop.on()
	for k in Store.PAID:
		if Store._sum(now.get(k)) <= Store._sum(was.get(k)): continue   # (an old one only listed by its name again)
		for n: String in now[k]:
			if n != "_" and not (was.get(k, {}) as Dictionary).has(n) and not (here and n.begins_with(GIVE)): came[n] = [Store.MONEY.has(k), int(now[k][n])]
	for k in ["got", "wgot"]:
		var more := Store._sum(now.get(k)) - Store._sum(was.get(k))
		if more > 0 and not here: came[k] = [k == "wgot", more]
	if not came.is_empty(): changed.emit("came")
## the money this account has handed over comes off the progress here (Store.settle), once it is settled whose progress that is
func _even_up() -> void:
	if own or asking() or not incoming.is_empty(): return
	if Store.settle(): changed.emit("coin")
## a record's part that is the server's, out of an answer that carries it ({got, buy, ..., gave}), joined to this device's record
func _ledger(m: Dictionary, asked: int) -> void:
	var c := Store.coin_rec(); var some := false
	for k: String in Store.LEDGER + ["gave"]:
		if not (m.get(k) is Dictionary): continue   # (null, or not there: the server could not read them just then)
		some = true
		if k == "gave":   # (the free ones: under GAVE among those used)
			(c.use as Dictionary).erase(Store.GAVE)
			if m.gave.has(Store.GAVE): c.use[Store.GAVE] = m.gave[Store.GAVE]
		elif (m[k] as Dictionary).is_empty(): c.erase(k)
		else: c[k] = m[k]
	if some: _coin_merge({"coin": c}, asked)
	_even_up()
## the progress of the mode to play to the top of the save (Store.align, 1.70.0), when the game is at rest: under a stage in play
## it goes on in the mode it began in, and the move waits for the 메인메뉴 (main.to_menu)
func _line_up() -> bool:
	if idle.is_valid() and not idle.call(): return false
	return Store.align()

## the account's progress in place of this device's (which is kept aside, as account_before in the game's storage)
func _apply(remote: Dictionary) -> void:
	_guest_keep()
	var mine := mode_of(Store.save); var my_coin := Store.coin_fix(Store.save.get("coin"), Store.today())
	_applying = true
	Store._write(store_key + "_before", Store.stored())
	Store.save = Store.save0(); Store.save.merge((remote.data as Dictionary).duplicate(true), true); Store.fix_save()
	var coin := Store.led_as(Store.done_as(Store.coin_merge(my_coin, Store.save.coin), Store.save.coin), my_coin); var coin_up: bool = Store.coin_mine(coin, Store.today()) != Store.coin_mine((remote.data as Dictionary).get("coin"), Store.today())
	Store.save.coin = coin   # (the coins are the player's whichever progress is taken: this device's used ones stay used, 1.80.0. The server's part is here already, and may be newer than this save, which the player was asked of)
	var keep: bool = int(mine[1]) > int(Store.save.mode_t)   # (this device's mode was chosen later than the account's: it stays, and goes up)
	if keep: Store.save.mode = mine[0]; Store.save.mode_t = mine[1]
	keep = keep or coin_up
	_line_up(); Store.persist()   # (the mode to play's progress at the top: 1.70.0)
	_applying = false
	rev = int(remote.get("rev", 0)); at = int(remote.get("updated", 0)); dirty = keep; incoming = {}; ask = {}; offline = false; _fails = 0
	if keep: _wait = 0.0
	_keep(); changed.emit("applied"); _even_up()

func _lose() -> void:
	var st := _leaving(); _forget(true)
	if idle.is_valid() and not idle.call():   # (under a stage in play: a new player's progress in the menu, and what the stage adds goes aside with the account's)
		st.left = not st.own; _due = st; _keep(); return
	_go_guest(st)

func _missed() -> void:
	offline = true; _fails += 1; _wait = minf(RETRY_MAX, RETRY * pow(2.0, _fails - 1)); changed.emit("sync")

## this device's progress up to the account: written there only if nobody else has written since this device last looked
## (or, forced, after the player chose this device's)
func _push(force := false) -> void:   # (in a friend's game too, your own save as it stands: Store.stored, 1.118.0. What the account may have newer waits till you are out of it: refresh, _take)
	_talking = true
	var data: Dictionary = Store.stored().duplicate(true); var tok := token; var n := _asked()
	var r := await _call("PUT", "/save", {"data": data, "base": rev, "force": force}, tok)
	_talking = false
	if token != tok: return   # (signed out, or in as someone else, while it was on its way)
	match int(r.status):
		200:
			rev = int(r.json.get("rev", rev)); at = int(r.json.get("updated", at)); offline = false; _fails = 0
			if r.json.get("coin") is Dictionary: _coin_merge({"coin": r.json.coin}, n)   # (the coin record as kept: the coins bought as the server says, 1.86.0)
			if force: ask = {}
			_even_up()
			dirty = not same(data, Store.stored()) or mode_of(data) != mode_of(Store.own()) or Store.coin_mine(data.get("coin"), Store.today()) != Store.coin_mine(Store.own().get("coin"), Store.today())   # (the game may have saved again meanwhile, a mode been chosen or a coin used: that goes up next. The coins bought are the server's: not this device's to send)
			_keep(); changed.emit("sync")
		409:
			var remote = r.json.get("save")
			if remote is Dictionary and remote.get("data") is Dictionary:
				_mode_merge(remote.data); _coin_merge(remote.data, n)
				if same(remote.data, data): _in_step(remote, n)
				else: offline = false; ask = remote; changed.emit("ask")
			else: _missed()
		401: _lose()
		_: _missed()

## what the account holds now (at the start, and when the player asks): newer than this device's, it comes down
func refresh() -> void:
	if Store.away or not enabled() or not signed_in() or _talking: return
	_talking = true; var tok := token; var n := _asked()
	var r := await _call("GET", "/save", null, tok)
	_talking = false
	if token != tok: return
	if int(r.status) == 401: _lose(); return
	if int(r.status) != 200: _missed(); return
	offline = false; _fails = 0
	var remote = r.json.get("save")
	if not (remote is Dictionary) or not (remote.get("data") is Dictionary): dirty = true; _wait = 0.0; _keep(); return   # nothing there: this device's goes up
	if int(remote.get("rev", 0)) == rev: _coin_merge(remote.data, n); changed.emit("sync"); _even_up(); return   # nobody else has written (what this device still has to send goes up by itself); coins bought meanwhile come in all the same (1.86.0)
	_mode_merge(remote.data); _coin_merge(remote.data, n)
	if same(remote.data, Store.stored()): _in_step(remote, n); return
	if dirty: ask = remote; changed.emit("ask")
	else: incoming = remote; _take()

## the account's newer progress comes down when the game is at rest in the menu (never under a stage in play)
func _take() -> void:
	if incoming.is_empty() or Store.away: return
	if dirty and not same(incoming.data, Store.stored()): ask = incoming; incoming = {}; changed.emit("ask"); return
	if not idle.is_valid() or idle.call(): _apply(incoming)

## the player's answer to ask: "device" (this device's progress goes over the account's) or "account" (the other way)
func choose(which: String) -> void:
	if ask.is_empty() or busy: return
	if which == "account": _apply(ask); return
	_mode_merge(ask.get("data"))   # (this device's progress goes up, with the mode chosen later and both one's coins: joined as the question came, _settle, _push, refresh)
	_guest_keep(); _busy(true); dirty = true; await _push(true); _busy(false)

## send now what is waiting, and see what the account has (the account screen's button)
func sync_now() -> void:
	if Store.away or not signed_in() or busy or asking(): return
	_busy(true)
	await refresh()
	if signed_in() and dirty and ask.is_empty() and incoming.is_empty(): await _push()
	_busy(false)

func _on_saved() -> void:
	if not enabled() or not signed_in() or _applying: return
	dirty = true; _keep()
	if _fails == 0: _wait = 2.0   # a moment, so a run of saves goes up as one

func _process(dt: float) -> void:
	if not _due.is_empty() and not signed_in() and not busy and (not idle.is_valid() or idle.call()): _go_guest(_due); return
	if not enabled() or not signed_in() or busy or _talking: return
	if not incoming.is_empty(): _take(); return
	if not dirty or not ask.is_empty(): return
	_wait -= dt
	if _wait <= 0.0: _wait = 5.0; _push()

# ---------------- the coin shop (1.86.0) ----------------
## The owner's: "과금상점 만들어. 코인하나는 원화 500원이고 3개에1달러야.1개,3개,10개,30개,100개 이렇게 팔아." Coins are paid for on
## the server's page (/pay: Toss Payments' window, in the device's browser), never in the game; the game makes an order (its own
## id, so that the page opens in the same press, as a browser lets a page open only then), and waits for it to be paid. The
## coins bought are the account's: they come with its coin record (Store.PAID), here as the order is looked at, and with every save.
## Since 1.118.0 (the owner's C-38) the game's money too, and for somebody else (선물하기): his account's then, his game told by the
## server's word with his next save, or at once if he is in the room (Coop.tell_gift)
## {ok, open, test, why, packs, cash}: what the shop sells and whether this player may buy (why "" open, "soon" not yet, "sign" sign in)
func shop_info() -> Dictionary:
	if not enabled(): return {"ok": false, "status": 0}
	var r := await _call("GET", "/shop", null, token)
	if int(r.status) != 200 or not (r.json.get("packs") is Array): return {"ok": false, "status": int(r.status)}
	return {"ok": true, "open": bool(r.json.get("open", false)) and signed_in(), "test": bool(r.json.get("test", false)), "why": str(r.json.get("why", "")), "packs": r.json.packs, "cash": r.json.cash if r.json.get("cash") is Array else []}
## an order's new name: y7 and 12 random bytes in hex (the server's ORDER_RE)
static func new_order() -> String: return "y7" + Crypto.new().generate_random_bytes(12).hex_encode()
## where an order is paid: the server's page
func pay_url(o: String) -> String: return base + "/pay?o=" + o
## the order sent (n coins, or won with kind "cash"; cur "KRW" or "USD"; to: the account it is for, "" one's own): {ok, error}
func order(o: String, n: int, cur: String, kind := "coin", to := "") -> Dictionary:
	if not signed_in(): return {"ok": false, "error": "코인을 사려면 로그인해 주세요" if kind == "coin" else "게임 돈을 사려면 로그인해 주세요"}
	var tok := token; var b := {"o": o, "n": n, "cur": cur}
	if kind != "coin": b["kind"] = kind
	if to != "": b["to"] = to
	var r := await _call("POST", "/shop/order", b, tok)
	if int(r.status) == 201: return {"ok": true}
	if int(r.status) == 401 and token == tok: _lose(); return {"ok": false, "error": why(r, "in")}
	match int(r.status):
		403: return {"ok": false, "error": "시험 결제는 시험하는 사람끼리만 선물할 수 있습니다" if str(r.json.get("error", "")) == "test" else "지금은 코인을 팔지 않습니다" if kind == "coin" else "지금은 게임 돈을 팔지 않습니다"}
		404: return {"ok": false, "error": "그 아이디의 계정이 없습니다. 아이디를 다시 확인해 주세요."}
		429: return {"ok": false, "error": "주문을 너무 자주 했습니다. 약 %d분 뒤에 다시 해 주세요." % maxi(1, ceili(float(r.json.get("wait", 60)) / 60.0))}
		409, 400: return {"ok": false, "error": "주문을 만들지 못했습니다. 다시 눌러 주세요."}
	return {"ok": false, "error": why(r, "order")}
## how an order stands: {ok, state, n} (state: new, paying, paid, failed, refunded, expired, check), kind "cash" with it when it is for
## money, and to, whom it is for, when that is not oneself. The coins and the money bought, as the account has them, join this device's record
func order_state(o: String) -> Dictionary:
	if not signed_in(): return {"ok": false, "status": 401}
	var tok := token; var n := _asked()
	var r := await _call("GET", "/shop/order/" + o, null, tok)
	if token != tok: return {"ok": false, "status": 401}
	if int(r.status) == 401: _lose(); return {"ok": false, "status": 401}
	if int(r.status) != 200: return {"ok": false, "status": int(r.status)}
	_ledger(r.json, n)
	var out := {"ok": true, "state": str(r.json.get("state", "")), "n": int(r.json.get("n", 0))}
	if str(r.json.get("kind", "")) == "cash": out["kind"] = "cash"
	if str(r.json.get("to", "")) != "": out["to"] = str(r.json.to).left(ID_MAX)
	return out
## the coins bought, order by order, for the coin history (1.91.0, Ui.render_coinlog; the server's GET /shop/orders): {ok, orders},
## newest first, each {o, n (coins), kept (of them, still the account's), cur ("KRW" or "USD"), amount (as the server keeps it),
## test (bought in a test), state ("paid" or "refunded"), method (as Toss Payments named it), paid (when, seconds since 1970),
## back (when it was refunded, or -1)}; {ok: false, status} when they could not be had. Since 1.118.0 the money bought too (kind
## "cash", n in won), and the gifts: gift "to" one paid for here for somebody else, "from" one somebody paid for (who: his id, "" gone)
func orders() -> Dictionary:
	if not enabled(): return {"ok": false, "status": 0}
	if not signed_in(): return {"ok": false, "status": 401}
	var tok := token
	var r := await _call("GET", "/shop/orders?v=2", null, tok)
	if token != tok: return {"ok": false, "status": 401}
	if int(r.status) == 401: _lose(); return {"ok": false, "status": 401}
	if int(r.status) != 200 or not (r.json.get("orders") is Array): return {"ok": false, "status": int(r.status)}
	var out: Array = []
	for x in r.json.orders:
		if not (x is Dictionary) or not (x.get("o") is String) or not (x.get("n") is float or x.get("n") is int) or not (x.get("paid") is float or x.get("paid") is int): continue
		var n := int(x.n); var cur := str(x.get("cur", ""))
		if n <= 0 or not ["KRW", "USD"].has(cur) or not is_finite(float(x.paid)): continue
		var back = x.get("back")
		out.push_back({"o": str(x.o).left(40), "n": n, "kept": clampi(int(x.get("kept", n)) if (x.get("kept") is float or x.get("kept") is int) else n, 0, n), "cur": cur,
			"amount": str(x.get("amount", "")).left(16), "test": bool(x.get("test", false)), "state": "refunded" if str(x.get("state", "")) == "refunded" else "paid",
			"method": str(x.get("method", "")).left(24), "paid": int(x.paid), "back": int(back) if ((back is float or back is int) and is_finite(float(back))) else -1})
		if str(x.get("kind", "")) == "cash": out[-1]["kind"] = "cash"
		if str(x.get("gift", "")) in ["to", "from"]: out[-1]["gift"] = str(x.gift); out[-1]["who"] = str(x.get("who", "")).left(ID_MAX)
	return {"ok": true, "orders": out}

# ---------------- handing over (1.120.0) ----------------
## The owner's C-41: "건네기를 계정 서버가 맡게 고쳐." What friends hand each other in the 내무반 the server moves (server/src/give.js): off the
## one's account and onto the other's at once, or not at all. The giver's game asks for it here (give), the friend's asks what came
## (give_state); between themselves they say only which one it was (Coop: HAND)
const GIVE := "y791fe"    # a hand-over's name: this and 10 random bytes in hex (the server's GIVE_RE)
static func new_give() -> String: return GIVE + Crypto.new().generate_random_bytes(10).hex_encode()
static func _both(j: Dictionary) -> Dictionary:   # (what has a limit: as much as the one may still give today and the other still be given)
	var out := {}
	for k in ["won", "coin"]:
		var a := int((j.give as Dictionary).get(k, 0)) if j.get("give") is Dictionary else 0; var b := int((j.take as Dictionary).get(k, 0)) if j.get("take") is Dictionary else 0
		out[k] = mini(a, b); out[k + "_his"] = b < a   # (his, the friend's, is the less)
	return out
## what may go to an account today: {ok, won, coin (of what one earned, was given or got free; what was bought has no limit), won_his,
## coin_his (true: he can be given no more), test (what was bought in a test may go)}, or {ok: false, status, error}
func give_room(to: String) -> Dictionary:
	if not signed_in(): return {"ok": false, "status": 401, "error": give_why({"status": 401, "json": {"error": "auth"}})}
	var tok := token; var r := await _call("GET", "/give?to=" + to.uri_encode(), null, tok)
	if token != tok: return {"ok": false, "status": 401, "error": give_why({"status": 401, "json": {"error": "auth"}})}
	if int(r.status) == 401: _lose()
	if int(r.status) != 200: return {"ok": false, "status": int(r.status), "error": give_why(r)}
	return {"ok": true, "test": bool(r.json.get("test", false))}.merged(_both(r.json))
## so much of each pocket (Store.parts) to an account, under a name of its own: {ok, from, to, won, coin (what went, of all pockets)}, or
## {ok: false, status, error}; with may, what may go still, where that was what was wrong. Not answered, it is asked again under the same name,
## which moves nothing twice; status 0: whether it was done is not known (give_state says). What is on its way is out of hand here
## (Store.held) until it is known: as the answer comes, the ledger says it
func give(name_: String, to: String, parts: Dictionary) -> Dictionary:
	if not signed_in(): return {"ok": false, "status": 401, "error": give_why({"status": 401, "json": {"error": "auth"}})}
	Store.held = parts.merged({"id": name_})
	var tok := token; var r := {"status": 0, "json": {}}; var n := 0
	for i in 3:
		n = _asked(); r = await _call("POST", "/give", {"id": name_, "to": to, "used": Store.used(), "d0": int(Store.coin_rec().d0)}.merged(parts), tok)
		if token != tok: Store.held = {}; return {"ok": false, "status": 401, "error": give_why({"status": 401, "json": {"error": "auth"}})}
		if int(r.status) != 0 and int(r.status) < 500: break
		if i < 2: await get_tree().create_timer(1.0, true, false, true).timeout
	return _given(r, n, name_)
## a hand-over by its name, as it was done: {ok, from, to, won, coin}; {ok: false, status 404}: there is none (of mine)
func give_state(name_: String) -> Dictionary:
	if not signed_in(): return {"ok": false, "status": 401}
	var tok := token; var n := _asked(); var r := await _call("GET", "/give/" + name_, null, tok)
	if token != tok: return {"ok": false, "status": 401}
	return _given(r, n, name_)
func _given(r: Dictionary, n: int, name_: String) -> Dictionary:
	var st := int(r.status)
	if st == 0 or st >= 500: return {"ok": false, "status": 0, "error": give_why(r)}
	if str(Store.held.get("id", "")) == name_: Store.held = {}
	if st == 401: _lose(); return {"ok": false, "status": 401, "error": give_why(r)}
	if r.json.get("coin") is Dictionary: _ledger(r.json.coin, n)
	if st != 200:
		var no := {"ok": false, "status": st, "error": give_why(r)}
		if r.json.get("give") is Dictionary: no["may"] = _both(r.json)
		return no
	var add := func(ks: Array) -> int: return ks.reduce(func(a: int, k: String) -> int: return a + int(r.json.get(k, 0)), 0)
	return {"ok": true, "from": str(r.json.get("from", "")), "to": str(r.json.get("to", "")), "won": add.call(Store.WON), "coin": add.call(Store.COIN)}
## what changed hands, for the coin history (Ui.render_coinlog, the server's GET /gives): {ok, gives, all}; gives, the newest hundred, each {way
## ("to": I handed it over, "from": it came), who (the account, "" gone), won, coin, test, at (when: milliseconds since 1970)}; all, the
## sums of all there are: {to: {won, coin}, from: {won, coin}}
func gives() -> Dictionary:
	if not signed_in(): return {"ok": false, "status": 401}
	var tok := token; var r := await _call("GET", "/gives", null, tok)
	if token != tok: return {"ok": false, "status": 401}
	if int(r.status) == 401: _lose(); return {"ok": false, "status": 401}
	if int(r.status) != 200 or not (r.json.get("gives") is Array) or not (r.json.get("all") is Dictionary): return {"ok": false, "status": int(r.status)}
	var num := func(v) -> int: return int(v) if (v is float or v is int) and is_finite(float(v)) and float(v) > 0.0 else 0
	var out := {"ok": true, "gives": [], "all": {}}
	for x in r.json.gives:
		if x is Dictionary and str(x.get("way", "")) in ["to", "from"] and num.call(x.get("at")) > 0:
			out.gives.push_back({"way": str(x.way), "who": str(x.get("who", "")).left(ID_MAX), "won": num.call(x.get("won")), "coin": num.call(x.get("coin")), "test": bool(x.get("test", false)), "at": num.call(x.at)})
	for w in ["to", "from"]:
		var a = r.json.all.get(w); out.all[w] = {"won": num.call(a.get("won")) if a is Dictionary else 0, "coin": num.call(a.get("coin")) if a is Dictionary else 0}
	return out
## why nothing went, for the player
static func give_why(r: Dictionary) -> String:
	match int(r.status):
		0: return unheard(int(r.get("why", 0)))
		401: return "로그인이 끝났습니다. 방을 나간 뒤 다시 로그인해 주세요."
		403: return "시험으로 산 것은 시험하는 사람에게만 건넬 수 있습니다"
		404: return "그 친구의 계정을 찾지 못했습니다"
		409: return str({"day": "오늘 건넬 수 있는 만큼을 넘었습니다", "full": "그 친구가 오늘 받을 수 있는 만큼을 넘었습니다", "short": "계정에 그만큼 남아 있지 않습니다"}.get(str((r.json as Dictionary).get("error", "")), "건네지 못했습니다. 다시 해 주세요."))
		429: return "너무 자주 건넸습니다. 약 %d분 뒤에 다시 해 주세요." % maxi(1, ceili(float((r.json as Dictionary).get("wait", 60)) / 60.0))
	return "건네지 못했습니다. 다시 해 주세요." if int(r.status) < 500 else "서버에 문제가 있습니다. 잠시 뒤에 다시 해 주세요."

## where things stand, in a line
func status_text() -> String:
	if not signed_in(): return "다시 로그인해 주세요 · 계정의 진행 상황은 계정에 그대로 있습니다" if lost else "게스트 · 진행 상황은 이 기기에만 저장됩니다"
	if asking(): return "이 기기와 계정의 진행 상황이 달라 골라야 합니다"
	if offline: return "서버에 연결하지 못했습니다 · 이 기기에는 저장되어 있고, 연결되면 계정에도 저장됩니다"
	if dirty: return "계정에 저장하는 중…"
	return "계정에 저장됨" + (" · " + when(at) if at > 0 else "")
