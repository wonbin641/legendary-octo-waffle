extends Node
## 협동 (autoload Coop, 1.112.0): up to four together in one player's game. The owner's rules, C-35 and C-36 (CLAUDE.md, "협동의
## 법칙"), and where each is kept:
##   1  four at the most: MOST; the fifth is told the room is full
##   2  each stage may be cleared by any number of them: nothing is asked of who was there before
##   3  only the host's game is cleared, only the host is paid: the others play on a visiting copy of his save (Store.visit), which
##      is never written, and have their own back as they leave (Store.come_home). Pay: Game.on_kill, on the host's copy alone
##   4  everybody has his own guns, money, coins and body with him (Store.BAG; the guns the owner's C-40, 1.119.0: the host's until then);
##      between stages, in the 내무반, any of us hands any other money and coins, his to keep: the account's server moves them, and both
##      are signed in (give; the owner's C-41, 1.120.0). What is bought in another's game and not used there is his who bought it (C-38,
##      1.118.0; until then the host handed out shares, and what was left of them went back)
##   5  a cleared stage's record says who used how many coins, all of them, and the time (Game._keep_record -> Store.crew_put)
##   7  no friendly fire but a rocket's (Crew.went_off, Proj.gone_off)
##   8  2, 3 and 4 of us: 1.5, 2 and 2.5 times as many of them, and as much health (MORE; Crew.crowd, Enemies.spawn)
##   9  응애 and the giant's wife with the host alone: host_only()
##   10 nothing changes hands once a stage has begun (give), a coin raises whoever used it and nobody else
##   11 what a stage pays in all is what it pays one: Crew.pay
##
## How it is done. Every copy of the game plays the whole fight for itself, minds, looks and sounds, as it does alone; what has to
## be the same everywhere is told (Crew has the fight's side of it). Here is the rest: the room, its seats, what changes hands, and the
## packets. A packet: who from, who to (255: everybody), what it is, and what it says. Everybody is tied to the host alone, who
## passes on what is not for him. Three kinds are packed by hand and may be lost (where somebody is, where the foes he keeps are);
## all the rest is mail: Arrays, gathered up and sent together up to MAIL times a second, sure and in order
##
## A room is only for the computer's own game (offered): the web version and the phone app have none

const PROTO := 4            # two copies that say these things differently cannot play together (2: 1.118.0, 3: 1.119.0, 4: 1.120.0)
const MOST := 4
const MORE := [1.0, 1.0, 1.5, 2.0, 2.5]   # the owner's: so many times the enemies, and so many times their health, by how many of us
const MAIL_HZ := 30.0
const NAME_MAX := 10
enum { MAIL = 1, STATE, PLACES, PART }
## what a letter is about: its first word
enum { HELLO = 1, WELCOME, NO, ROOM, SAVE, READY, START, PURSE, COIN, BYE, KICK, SAY, LOADED, GO, OVER, HAND, WHOIS, IAM, GIFT, FIGHT = 32 }   # (from FIGHT on: Crew's)

signal changed(what: String)   # room, seats, save, over, say:..., hand:... (come from a friend), iam, gift:... (paid for by a friend)

var m = null                   # Main (its own _ready says so)
var wire: CoopWire = null
var finder: CoopWire.Finder = null
var state := ""                # "" no room; call: asking to come in; room; fight
var host := false
var me := 0                    # my seat: the host's is 0
var code := ""                 # the room's: six digits
var seats: Array = [null, null, null, null]   # who sits there: {name, hero, ready, money, coin (what he has with him), look (how his guns look: Custom.told), id (the wire's, the host knows), used}
var stage := 1                 # what the host has picked
var people := ""               # stage 6: the people the host's game is played as, which all of us are there ("": not chosen yet)
var raid := "normal"           # 6-A: how hard the host has set it (RaidLoot.DIFF)
var easy := true
var crew: Crew = null          # the fight, from the start of a stage to its result
var last_why := ""             # why the room is no more, said once on the screen
var _mail := {}                # who to -> [letters]
var _mail_t := 0.0; var _wait := 0.0; var _tell := false; var _tell_t := 0.0
var _hello := {}

func _ready() -> void: process_priority = -10; set_process(true)

## whether this copy of the game has 협동 at all: a computer's own
static func offered() -> bool: return not OS.has_feature("web") and not OS.has_feature("android") and not OS.has_feature("ios")
func on() -> bool: return state == "room" or state == "fight"
## one of the others, in the host's game
func guest() -> bool: return on() and not host
## what is only ever the host's (응애 at his side; the giant's wife): everybody's when alone
func host_only() -> bool: return not on() or host
func count() -> int: return seats.count(null) * -1 + MOST
func who(seat: int) -> String: return str(seats[seat].name) if seat >= 0 and seat < MOST and seats[seat] != null else ""
func mine() -> Dictionary: return seats[me] if seats[me] != null else {}

# ---------------- names ----------------
static func clean(s: String) -> String:
	var o := ""
	for c in s.strip_edges():
		if c.unicode_at(0) >= 32 and not c in ["\u200b", "\ufeff"]: o += c
	return o.substr(0, NAME_MAX)
func my_name() -> String:
	var n := clean(str(Store.settings.get("coopName", "")))
	return n if n != "" else "일병"
func my_hero() -> String: return str(Store.settings.get("hero", "man"))

# ---------------- a room opened, called up, left ----------------
func open_room(port := CoopWire.PORT) -> String:
	if state != "": return "이미 방에 있어요"
	var w := CoopWire.Both.new(); var bad := w.open(port)
	if bad != "": return bad
	_tie(w); host = true; me = 0; state = "room"; code = _digits(); w.number = _number
	seats = [_seat(my_name(), my_hero(), 1), null, null, null]; seats[0].ready = true; easy = Store.mode() == "easy"
	if m != null: stage = m.ui.sel
	finder = CoopWire.Finder.new(); finder.answer = _about
	if not finder.listen(): finder.shut(); finder = null   # (nobody finds the room by its code then; its address still works)
	changed.emit("room"); return ""

static func _digits() -> String: return "%06d" % (Crypto.new().generate_random_bytes(4).decode_u32(0) % 1000000)
func _number(another: bool) -> String:
	if another: code = _digits(); changed.emit("room")
	return code
## whether the room can be reached over the internet just now: call, live, none ("": it is no matter of ours)
func line() -> String: return (wire as CoopWire.Both).line if host and wire is CoopWire.Both else ""

static func _seat(n: String, h: String, id: int) -> Dictionary: return {"name": clean(n), "hero": h, "ready": false, "money": 0, "coin": 0, "look": {}, "id": id, "used": 0}

## what is said of the room to who looks for one on this network
func _about() -> Dictionary:
	if state != "room" or not host or not wire is CoopWire.Both or (wire as CoopWire.Both).near == null: return {}
	return {"port": (wire as CoopWire.Both).near.port, "code": code, "name": who(0), "n": count(), "stage": stage, "proto": PROTO}

## look for the rooms on this network (found: their code -> what they say)
func look() -> void:
	if state != "" or finder != null: return
	finder = CoopWire.Finder.new(); finder.look()
func rooms() -> Array: return finder.found.values().filter(func(a: Dictionary) -> bool: return int(a.get("proto", 0)) == PROTO) if finder != null and finder.looking() else []
func stop_looking() -> void:
	if finder != null and finder.looking(): finder.shut(); finder = null

## go to a room: its six digits, or an address (192.168.0.7, or with a port :24707)
func join(to: String) -> String:
	if state != "": return "이미 방에 있어요"
	to = to.strip_edges()
	if to.contains("."):
		var q := to.split(":"); return _call(q[0], int(q[1]) if q.size() > 1 and q[1].is_valid_int() else CoopWire.PORT)
	if not to.is_valid_int() or to.length() != 6: return "방 번호는 숫자 여섯 자리예요"
	if finder == null: look()
	state = "call"; _hello = {"code": to}; _wait = 5.0; changed.emit("room"); return ""
func _call(ip: String, port: int) -> String:
	stop_looking(); var w := CoopWire.Near.new(); var bad := w.call_up(ip, port)
	if bad != "": state = ""; changed.emit("room"); return bad
	_tie(w); host = false; state = "call"; _wait = 8.0; changed.emit("room"); return ""
## nobody on this network says that number: over the internet, then
func _call_far(to: String) -> void:
	stop_looking(); var w := CoopWire.Far.new(); var bad := w.call_up(to, false)
	if bad != "": state = ""; last_why = bad; changed.emit("over"); return
	_tie(w); host = false; _wait = 14.0

func _tie(w: CoopWire) -> void:
	wire = w; w.come = _came; w.went = _went; w.data = _data; w.fail = _broke; _mail.clear()

## out of the room, of one's own will or not (why: said on the screen; "": nothing to say)
func leave(why := "", closing := false) -> void:
	if state == "": return
	var was := state
	if on():
		if host: _post(255, [BYE, why if why != "" else "방장이 방을 닫았습니다"])
		else: _post(0, [BYE, ""])
		_flush()
	if finder != null: finder.shut(); finder = null
	_hang_up(closing); state = ""; last_why = why; _mail.clear(); _hello = {}; _said = []; accounts.clear()
	if closing: return   # (the game itself is ending: what each has is written, and the others know)
	var c := crew; crew = null
	if c != null: c.end()
	seats = [null, null, null, null]; host = false; me = 0; code = ""
	if m != null and (was == "fight" or m.co.camp != null): m.co.over()   # (out of the stage first: what it gave goes with the copy it was given to)
	Store.come_home()
	if m != null: m.apply_settings()
	Cloud.refresh.call_deferred()   # (what the account has newer waited for this; and what a friend handed over, should his word of it have been lost: 1.120.0)
	changed.emit("over")

func _broke(why: String) -> void:
	if state == "call": state = ""; _drop_wire(); last_why = why; changed.emit("over"); return
	leave(why)
func _drop_wire() -> void: _hang_up(); _mail.clear(); _hello = {}
## the line let go of a moment after the goodbye: closed at once, ENet throws away what the other end has not read yet
var _old: Array = []
func _hang_up(at_once := false) -> void:
	if wire == null: return
	var w := wire; wire = null; var deaf := func(_a = null, _b = null) -> void: pass
	w.come = deaf; w.went = deaf; w.data = deaf; w.fail = deaf
	if not at_once: _old.push_back([w, 0.3]); return
	for i in 4:
		if w.live(): w.poll(); OS.delay_msec(15)
	w.shut()

# ---------------- those at the other ends ----------------
func _came(_id: int) -> void:
	if host: return   # (he says who he is first: HELLO)
	_letter_to_host([HELLO, PROTO, _version(), my_name(), my_hero()])
static func _version() -> String: return str(ProjectSettings.get_setting("application/config/version", ""))
func _letter_to_host(l: Array) -> void: wire.send(_wrap(255, 0, MAIL, var_to_bytes([l])), 1, true)
func _went(id: int, _why: String) -> void:
	var s := _seat_of(id)
	if s > 0: _gone(s, "연결이 끊겼습니다")
func _seat_of(id: int) -> int:
	for i in MOST:
		if seats[i] != null and int(seats[i].id) == id: return i
	return -1

## one of them has left (the host's copy), with what is theirs; the rest hear of it
func _gone(s: int, why: String) -> void:
	var n := who(s); seats[s] = null; accounts.erase(s)
	if crew != null: crew.lost(s)
	_show_room(); _notice("%s 나갔습니다%s" % [Races.josa(n, "이가"), (" · " + why) if why != "" else ""])
func _notice(t: String) -> void:
	changed.emit("say:" + t)
	if crew != null: crew.say(t)

func _data(id: int, b: PackedByteArray) -> void:
	if b.size() < 4: return
	var from := b[0]; var to := b[1]; var kind := b[2]
	if host:
		var s := _seat_of(id)
		if s < 0:   # (nobody's yet: only who they are is heard)
			if kind == MAIL: _strange(id, bytes_to_var(b.slice(3)))
			return
		from = s; b[0] = s
		if to != 0: _pass(b, id, to, kind == MAIL)
		if to != 0 and to != 255: return
	match kind:
		MAIL:
			var l = bytes_to_var(b.slice(3))
			if l is Array:
				for x in l:
					if x is Array and not (x as Array).is_empty(): _read(from, x)
					if wire == null: return   # (it was goodbye)
		STATE:
			if crew != null: crew.heard(from, b)
			elif m != null and m.co.camp != null: m.co.camp.heard(from, b)   # (in the 내무반)
		PLACES:
			if crew != null: crew.places(from, b)
		PART:
			if crew != null and crew.live and crew.own != null: crew.own.bytes(from, b)
## what is not for the host alone goes on to whom it is for
func _pass(b: PackedByteArray, from_id: int, to: int, sure: bool) -> void:
	wire.cast(b, _ids(to, from_id), sure)
## (the host's: those at the other ends a packet is for)
func _ids(to: int, but := 0) -> Array: return range(1, MOST).filter(func(i: int) -> bool: return seats[i] != null and int(seats[i].id) != but and (to == 255 or to == i)).map(func(i: int) -> int: return int(seats[i].id))

static func _wrap(from: int, to: int, kind: int, b: PackedByteArray) -> PackedByteArray: var h := PackedByteArray([from, to, kind]); h.append_array(b); return h
## a packet that may be lost, to everybody else
func toss(kind: int, b: PackedByteArray) -> void:
	if wire == null or count() < 2: return
	var p := _wrap(me, 255, kind, b)
	if host: wire.cast(p, _ids(255), false)
	else: wire.send(p, 1, false)
## a letter to one of them, or to everybody else (255)
func post(l: Array, to := 255) -> void: _post(to, l)
func _post(to: int, l: Array) -> void:
	if not _mail.has(to): _mail[to] = []
	_mail[to].push_back(l)
func _flush() -> void:
	_mail_t = 0.0
	if _mail.is_empty() or wire == null: return
	for to: int in _mail:
		var p := _wrap(me, to, MAIL, var_to_bytes(_mail[to]))
		if host: wire.cast(p, _ids(to), true)
		else: wire.send(p, 1, true)
	_mail.clear()

## somebody new at the host's door
func _strange(id: int, l) -> void:
	if not (l is Array) or l.is_empty() or not (l[0] is Array) or l[0].size() < 5 or l[0][0] != HELLO: return
	var h: Array = l[0]; var no := ""
	if int(h[1]) != PROTO or str(h[2]) != _version(): no = "게임의 버전이 달라요 · 방장은 %s, 나는 %s예요 · 둘 다 새 버전으로 맞춰 주세요" % [_version(), str(h[2]).left(12)]   # (each copy fights the whole fight: it has to be the same one)
	elif state == "fight": no = "지금 싸우는 중이에요. 스테이지가 끝난 뒤에 들어올 수 있어요"
	elif not seats.has(null): no = "빈자리가 없는 방이에요 · 한 방에 네 명까지예요"
	if no != "": wire.send(_wrap(0, 255, MAIL, var_to_bytes([[NO, no]])), id, true); return
	var s := seats.find(null); var n := clean(str(h[3])); if n == "": n = "일병"
	var names := seats.filter(func(x) -> bool: return x != null).map(func(x) -> String: return x.name); var base := n; var k := 2
	while names.has(n): n = base.substr(0, NAME_MAX - 2) + " %d" % k; k += 1   # (two of one name: told apart)
	seats[s] = _seat(n, "woman" if str(h[4]) == "woman" else "man", id)
	_post(s, [WELCOME, s, code]); _post(s, [SAVE, Store.for_guests()]); _show_room(); _flush(); _notice("%s 들어왔습니다" % Races.josa(n, "이가"))

## the room as it stands, to everybody
func _show_room() -> void: _tell = true
func _say_room() -> void:
	_tell = false; _tell_t = 0.0
	if not host: return
	_post(255, [ROOM, {"stage": stage, "people": Law.race(), "raid": RaidLoot.picked(), "easy": easy, "fight": state == "fight", "seats": seats.map(func(x): return null if x == null else {"name": x.name, "hero": x.hero, "ready": x.ready, "money": x.money, "coin": x.coin, "look": x.look, "used": x.used})}])
	changed.emit("seats")

func _read(from: int, l: Array) -> void:
	var w := int(l[0])
	if w >= FIGHT:
		if crew != null: crew.letter(from, l)
		return
	match w:
		WELCOME:
			if host or from != 0 or state != "call": return
			me = int(l[1]); code = str(l[2]); state = "room"; last_why = ""; changed.emit("room")
		NO:
			if state == "call": state = ""; _drop_wire(); last_why = str(l[1]); changed.emit("over")
		SAVE:
			if not host and l[1] is Dictionary: Store.visit(l[1]); changed.emit("save")
		ROOM:
			if host or from != 0 or not (l[1] is Dictionary): return
			var d: Dictionary = l[1]; stage = int(d.stage); easy = bool(d.easy); people = str(d.people) if Races.ORDER.has(str(d.get("people", ""))) else ""; raid = str(d.raid) if RaidLoot.DIFF.has(str(d.get("raid", ""))) else "normal"
			for i in MOST:
				seats[i] = d.seats[i]
				if seats[i] is Dictionary: seats[i].look = Custom.heard(seats[i].get("look"))
				else: accounts.erase(i)
			changed.emit("seats")
		READY:
			if host and seats[from] != null: seats[from].ready = bool(l[1]); _show_room()
		PURSE:   # (what one of them has with him now, whose body, and how his guns look)
			if host and seats[from] != null: _has(from, l.slice(1))
		COIN:
			if host and seats[from] != null: _coin_used(from)
		HAND: _handed(from, str(l[1]))
		WHOIS: _post(from, [IAM, Cloud.id if Cloud.signed_in() else ""]); _flush()
		IAM: accounts[from] = str(l[1]).left(40); changed.emit("iam")
		GIFT: changed.emit("gift:%s|%s" % [str(l[1]).left(40), who(from)])
		START:
			if not host and from == 0 and l[1] is Dictionary: _begin(l[1])
		LOADED:
			if crew != null: crew.loaded(from, int(l[1]))
		GO:
			if crew != null and from == 0: crew.go()
		OVER:
			if crew != null and from == 0: crew.over(str(l[1]), l[2])
		KICK:
			if not host and from == 0: leave("방장이 내보냈습니다")
		BYE:
			if host: _gone(from, "")
			else: leave(str(l[1]))
		SAY: changed.emit("say:" + str(l[1]))

# ---------------- what changes hands (the owner's C-38, and his 10th) ----------------
## Everybody has his own with him: what that is, the others are told as it changes (_look: five times a second at the most; the money
## not in a fight, where nothing hangs on it and the host's grows with every kill)
var _said: Array = []; var _said_t := 0.0
func _look(dt: float) -> void:
	_said_t += dt
	if _said_t < 0.2: return
	_said_t = 0.0; var same := state != "room" and not _said.is_empty()   # (nor do the guns' parts and paint change in a fight)
	var now := [int(_said[0]) if same else Store.purse(), Store.coins(), my_hero(), _said[3] if same else Custom.told()]
	if now == _said: return
	_said = now
	if host: _has(0, now)
	else: _post(0, [PURSE] + now)
func _has(s: int, a: Array) -> void:
	seats[s].money = maxi(0, int(a[0])); seats[s].coin = maxi(0, int(a[1])); seats[s].hero = "woman" if str(a[2]) == "woman" else "man"; seats[s].look = Custom.heard(a[3] if a.size() > 3 else null); _show_room()

## money and coins of mine to a friend, his to keep: between stages alone (in the 내무반), never once one has begun; any of us to any other.
## The account's server moves it (1.120.0, the owner's C-41: "건네기를 계정 서버가 맡게 고쳐"): off my account and onto his (accounts) at once, or not
## at all; of what the game gives for nothing so much a day may go (may: Cloud.give_room). "": it is his; else why it is not. Not
## answered, the server is asked every ask_every s till it is known whether it went (owed), out of the room for a minute more
var ask_every := 5.0
var giving := {}   # the one on its way: {seat, name, money, coin, at (asked for: ms), lost (not answered so far)}
func give(s: int, money: int, coin: int, may: Dictionary) -> String:
	var no := "지금은 건넬 수 없어요"; var to := str(accounts.get(s, "")); var n := who(s)
	if owed(): return "앞에 건넨 것을 확인하는 중이에요"
	if state != "room" or s == me or n == "" or to == "" or not Cloud.signed_in() or Cloud.asking() or (not host and not Store.away): return no
	var p := Store.parts(maxi(0, money), maxi(0, coin), may)
	if p.is_empty(): return no
	var id := Cloud.new_give(); giving = {"seat": s, "name": n, "money": money, "coin": coin, "at": Time.get_ticks_msec(), "lost": false}; changed.emit("seats")
	var r := await Cloud.give(id, to, p); var out := 0
	while not bool(r.ok) and int(r.status) == 0 and out < 12:
		if not giving.lost: giving.lost = true; changed.emit("seats")
		await get_tree().create_timer(ask_every, true, false, true).timeout
		r = await Cloud.give_state(id)
		if int(r.status if r.has("status") else 200) == 404: r.error = "건네지 못했습니다. 인터넷 연결을 확인하고 다시 해 주세요."
		if not on(): out += 1
	Store.held = {}; giving = {}; _said_t = 1.0
	if bool(r.ok) and on() and who(s) == n: _post(s, [HAND, id]); _flush()
	changed.emit("seats"); return "" if bool(r.ok) else str(r.get("error", no))
func owed() -> bool: return not giving.is_empty()
## a friend says that he has handed me something: which it was and no more, for a letter can say anything; what it was the server says.
## Not answered, it is asked again a few times; after that it comes with the account's next look (Cloud.refresh). Each is told of once
var _hands := {}
func _handed(from: int, id: String) -> void:
	if not id.begins_with(Cloud.GIVE) or id.length() != 26 or _hands.has(id) or _hands.size() >= 1000: return
	_hands[id] = true; var n := who(from)
	for i in 5:
		var r := await Cloud.give_state(id)
		if bool(r.ok) and str(r.to) == Cloud.id and on(): changed.emit("hand:" + said(n, int(r.won), int(r.coin)))
		if bool(r.ok) or int(r.status) != 0: return
		await get_tree().create_timer(2.0, true, false, true).timeout
## so much, in words; and what a friend has handed over
static func sum(money: int, coin: int) -> String: return " · ".join(PackedStringArray((["돈 " + Store.won(money)] if money > 0 else []) + (["코인 %d개" % coin] if coin > 0 else [])))
static func said(from: String, money: int, coin: int) -> String: return "%s %s 건넸습니다" % [Races.josa(from, "이가"), Races.josa(sum(money, coin), "을를")]

## one of them used a coin of his own (the host's copy: who used how many goes with the clear); and I one of mine, as a guest (Store.use_coin)
func _coin_used(s: int) -> void:
	seats[s].used += 1; _show_room()
	if crew != null: crew.coin(s)
func spend_coin(st: int) -> void: _post(0, [COIN, st]); _flush()

## a friend's account, to pay for something for him (his game says it when asked: accounts, seat -> his id, "" not signed in); and once
## it is paid for, his game is told which order it is, to look at it (Ui._gift_come)
var accounts := {}
func ask_account(s: int) -> void:
	accounts.erase(s)
	if on() and s != me and seats[s] != null: _post(s, [WHOIS]); _flush()
func tell_gift(s: int, o: String) -> void:
	if on() and s != me and s >= 0 and s < MOST and seats[s] != null: _post(s, [GIFT, o]); _flush()

# ---------------- ready, and off ----------------
func set_ready(v: bool) -> void:
	if state != "room" or host: return
	mine().ready = v; _post(0, [READY, v]); changed.emit("seats")
func kick(s: int) -> void:
	if not host or s < 1 or seats[s] == null: return
	_post(s, [KICK]); _flush(); var id := int(seats[s].id); _gone(s, "방장이 내보냈습니다"); wire.drop.call_deferred(id)
func pick(st: int) -> void:
	if host and state == "room" and st != stage: stage = st; _show_room()
## 6-A's difficulty, the host's to set as he does alone (an open one)
func pick_raid(k: String) -> void:
	if host and state == "room" and RaidLoot.diff_open(k): Store.settings.raidDiff = k; Store.persist_settings(); _show_room()
## everybody ready (the host is, always)
func all_ready() -> bool: return seats.all(func(x) -> bool: return x == null or bool(x.ready))
## the host sends everybody off (Ui._deploy, in a room)
func start(st: int) -> String:
	if not host or state != "room": return "방장만 출동할 수 있어요"
	if not all_ready(): return "아직 준비하지 않은 사람이 있어요"
	if owed() and Time.get_ticks_msec() - int(giving.at) < 8000: return "건네는 중이에요 · 잠시 뒤에 출동할 수 있어요"   # (longer than that it is not waited for: what was handed over before the stage may be known in it)
	if not Crew.plays(st): return "이 스테이지는 아직 협동으로 할 수 없어요"
	if Store.realm(st) != "" and Law.race() == "": return "방장이 먼저 종족을 골라야 해요"
	stage = st; easy = Store.mode() == "easy"
	for i in MOST:
		if seats[i] != null: seats[i].used = 0
	var d := {"stage": st, "seed": randi() & 0x7fffffff, "seats": range(MOST).filter(func(i: int) -> bool: return seats[i] != null), "set": Store.for_stage(st), "save": Store.for_guests()}
	_post(255, [START, d]); _flush(); _begin(d); return ""
func _begin(d: Dictionary) -> void:
	state = "fight"; stage = int(d.stage); _hold(true)
	if not host:
		Store.visit(d.save); mine().ready = false
	Store.set_stage(d.set); crew = Crew.new(); crew.setup(m, d); _say_room.call_deferred(); m.co.begin(stage)
## a stage being built takes a slow computer a while, and nobody is gone for that; once all of us stand there, silence means more
## (CoopPlay.go). In the room too any of us may be building the 내무반 just now, each when he has read his result (ROOM_WAIT, 1.118.0)
const ROOM_WAIT := 20.0
func _hold(on_: bool) -> void:
	if wire != null: wire.patience(30.0 if on_ else ROOM_WAIT)
	if wire is CoopWire.Both: (wire as CoopWire.Both).hold = on_
## the stage is over and its result seen: back in the room
func back() -> void:
	if state != "fight": return
	var c := crew; crew = null; state = "room"; _hold(false)
	if c != null: c.end()
	if host:
		for i in range(1, MOST):
			if seats[i] != null: seats[i].ready = false
		_post(255, [SAVE, Store.for_guests()]); _say_room()
	changed.emit("room")

# ---------------- each frame ----------------
func _process(dt: float) -> void:
	if finder != null: finder.poll(dt)
	for i in range(_old.size() - 1, -1, -1):
		if _old[i][0].live(): _old[i][0].poll()
		_old[i][1] -= dt
		if _old[i][1] <= 0.0: _old[i][0].shut(); _old.remove_at(i)
	if state == "call":
		_wait -= dt
		if wire == null and _hello.has("code"):   # (its six digits: whoever says them on this network)
			var a = finder.found.get(_hello.code) if finder != null else null
			if a != null: _call(str(a.ip), int(a.port)); return
			if _wait < 3.6 and CoopWire.relay != "": _call_far(str(_hello.code)); return
		if _wait <= 0.0: state = ""; _drop_wire(); stop_looking(); last_why = "그 번호의 방을 찾지 못했어요"; changed.emit("over"); return
	if wire == null: return
	wire.poll()
	if wire == null: return
	if host or Store.away: _look(dt)
	_tell_t += dt
	if _tell and _tell_t > 0.1: _say_room()
	_mail_t += dt
	if _mail_t >= 1.0 / MAIL_HZ: _flush()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		if state != "": leave("", true)
