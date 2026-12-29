class_name CoopWire
extends RefCounted
## What carries 협동 (the owner's, C-36, 1.112.0) from one copy of the game to another: packets of bytes, some of which must arrive
## (sure: whole and in order) and some of which are worth something only at once (where somebody is). A star: the room's host in the
## middle, everybody else tied to him alone. Two of them, alike to Coop:
##   Near   straight from one computer to the other over the engine's own ENet (UDP): the same house, the same school, or a network
##          made one by a program. Rooms there are found by asking everybody at once (Finder)
##   Far    over the internet: both ends call the relay beside the account server (server/coop, a WebSocket each) and it passes on
##          what they say to each other. Nobody has to open anything on their router
## A host has Both, under one number: the friend on the sofa and the friend in another town come into the same room.
## Who the other end is, is a number: the host 1, the others whatever the wire gives them.

const PORT := 24707        # the host's own (the next few if it is taken)
const PORTS := 6
const MOST := 3            # besides the host (the owner's: four at the most)
static var relay := "wss://coop.yarr07.workers.dev"   # where Far calls ("": nowhere. The checks have one of their own on this computer, or none)

var come := Callable()     # (id): one more at the other end
var went := Callable()     # (id, why): ...and gone
var data := Callable()     # (id, bytes)
var fail := Callable()     # (why): no way there, or the way broken off
var up := 0; var down := 0; var packs := 0   # bytes and packets so far (the figures on the screen, the checks)
var late := 0.0; var lose := 0.0             # (the checks: everything this many ms late, this many of a hundred of the unsure lost)
var _box: Array = []; var _due := 0.0

func poll() -> void: pass
func send(_b: PackedByteArray, _to: int, _sure: bool) -> void: pass
## the same to several of them
func cast(b: PackedByteArray, ids: Array, sure: bool) -> void:
	for i: int in ids: send(b, i, sure)
func drop(_id: int) -> void: pass
func shut() -> void: pass
## how long a silence is borne before somebody counts as gone, in seconds (a stage being built keeps a slow computer busy for a while)
func patience(_sec: float) -> void: pass
func trip(_id: int) -> int: return 0         # there and back, ms
func live() -> bool: return false

## what has come in, handed on; held back first when the checks ask for a bad line
func _in(id: int, b: PackedByteArray, sure: bool) -> void:
	down += b.size()
	if late <= 0.0 and lose <= 0.0: data.call(id, b); return
	if not sure and randf() * 100.0 < lose: return
	var at := Time.get_ticks_msec() + late * randf_range(0.8, 1.3)
	if sure: at = maxf(at, _due); _due = at
	_box.push_back([at, id, b])
func _late() -> void:
	var now := Time.get_ticks_msec(); var i := 0
	while i < _box.size():
		if float(_box[i][0]) <= now: var q: Array = _box[i]; _box.remove_at(i); data.call(q[1], q[2])
		else: i += 1

# ---------------- near: ENet ----------------
class Near:
	extends CoopWire
	var net := ENetMultiplayerPeer.new(); var host := false; var port := 0
	var _was := MultiplayerPeer.CONNECTION_DISCONNECTED; var _t0 := 0; var _shut := false; var _left: Array = []; var _bear := 20000

	## a room opened here: "" or why not
	func open(p := PORT) -> String:
		host = true
		for i in PORTS:
			if net.create_server(p + i, MOST + 2) == OK: port = p + i; _tie(); return ""   # (two more than may play: to be told so, not left waiting)
			net = ENetMultiplayerPeer.new()
		return "방을 열 자리가 없어요. 다른 프로그램이 같은 연결을 쓰고 있을 수 있어요"
	func call_up(to: String, p := PORT) -> String:
		_t0 = Time.get_ticks_msec(); port = p
		if net.create_client(to, p) != OK: return "그 주소로는 연결할 수 없어요"
		_was = MultiplayerPeer.CONNECTION_CONNECTING; _tie(); return ""
	func _tie() -> void:
		net.peer_connected.connect(func(id: int) -> void:
			var q := net.get_peer(id)
			if q != null:
				q.set_timeout(32, _bear * 5 / 9, _bear)   # (a line gone dead: known after eleven to twenty seconds in the room, seven to twelve in a fight)
				q.throttle_configure(5000, 32, 0)   # (1.115.0: ENet of itself lets the unsure ones go when the answers come later than they did a moment ago, all of them if it goes on: as when a fight begins and the frames grow long. Everybody stood still for a second or more. What we send is little: never)
			if host: come.call(id))
		net.peer_disconnected.connect(func(id: int) -> void:
			if not _shut: _left.push_back(id))   # (told once what they said last has been read: poll)
	func live() -> bool: return not _shut and net.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED
	func poll() -> void:
		if _shut: return
		net.poll(); var st := net.get_connection_status()
		if not host and st != _was:
			var had := _was; _was = st
			if st == MultiplayerPeer.CONNECTION_CONNECTED: come.call(1)
			elif st == MultiplayerPeer.CONNECTION_DISCONNECTED and had == MultiplayerPeer.CONNECTION_CONNECTING: shut(); fail.call("방에 연결하지 못했어요"); return
		if not host and st == MultiplayerPeer.CONNECTION_CONNECTING and Time.get_ticks_msec() - _t0 > 6000: shut(); fail.call("방에 연결하지 못했어요"); return
		while not _shut and net.get_available_packet_count() > 0:
			var sure := net.get_packet_mode() == MultiplayerPeer.TRANSFER_MODE_RELIABLE; var id := net.get_packet_peer(); _in(id, net.get_packet(), sure)
		if not _box.is_empty(): _late()
		while not _shut and not _left.is_empty():
			var id: int = _left.pop_front()
			if host: went.call(id, "연결이 끊겼습니다")
			elif fail.is_valid(): fail.call("방장과의 연결이 끊겼습니다")
	func send(b: PackedByteArray, to: int, sure: bool) -> void:
		if not live(): return
		net.set_target_peer(to); net.transfer_channel = 1 if sure else 2
		net.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if sure else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
		net.put_packet(b); up += b.size(); packs += 1
	func drop(id: int) -> void:
		if live() and host: net.disconnect_peer(id)
	func shut() -> void:
		if _shut: return
		if live(): net.poll()
		_shut = true; net.close()
		for s: Signal in [net.peer_connected, net.peer_disconnected]:
			for q in s.get_connections(): s.disconnect(q.callable)   # (they hold this one, and it them)
	func patience(sec: float) -> void:
		_bear = int(sec * 1000.0)
		if live():
			for q in net.host.get_peers(): q.set_timeout(32, _bear * 5 / 9, _bear)
	func trip(id: int) -> int:
		var q := net.get_peer(id) if live() else null
		return int(q.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)) if q != null else 0

# ---------------- far: over the internet ----------------
## A WebSocket to the relay; what is said on it stands at the head of server/coop/src/index.js. All that is to be said in a while
## goes in one message, HZ times a second at the most (the relay's account counts messages, not bytes). It all arrives, and in
## order: such a line has no other way. While it is slow, what was worth something only at once is left out
class Far:
	extends CoopWire
	const HZ := 15.0
	const CALL_MS := 14000   # how long the relay may take to answer (two addresses that lead nowhere, 4 s each, and then the third: 1.119.1; 9 s until then)
	const WHY := {4001: "방장과의 연결이 끊겼습니다", 4003: "빈자리가 없는 방이에요 · 한 방에 네 명까지예요", 4004: "그 번호의 방을 찾지 못했어요", 4005: "방장이 내보냈습니다"}
	var ws := WebSocketPeer.new(); var host := false; var me := 0; var off := 0   # off: the relay's word for why it closed the line (4009: somebody has that number)
	var _say := PackedByteArray(); var _said := 0; var _t0 := 0; var _ask := 0; var _trip := 0; var _shut := false; var _bear := 23000
	var _ids := {}         # who is at the other end: their number -> when they were last heard

	func call_up(code: String, as_host: bool) -> String:
		host = as_host; _t0 = Time.get_ticks_msec(); ws.inbound_buffer_size = 1 << 18; ws.outbound_buffer_size = 1 << 18
		if relay == "" or ws.connect_to_url("%s/r/%s?as=%s" % [relay, code, "host" if host else "guest"], Trust.how() if relay.begins_with("wss:") else null) != OK: return "인터넷 서버에 연결하지 못했어요"   # (Trust: the game's own list of authorities beside the computer's, 1.119.1)
		return ""
	func live() -> bool: return not _shut and me > 0 and ws.get_ready_state() == WebSocketPeer.STATE_OPEN
	func poll() -> void:
		if _shut: return
		ws.poll(); var now := Time.get_ticks_msec()
		while not _shut and ws.get_available_packet_count() > 0:
			var b := ws.get_packet()
			if ws.was_string_packet(): _trip = now - _ask; continue
			if b.size() < 2: continue
			match b[0]:
				1:
					_ids[b[1]] = now; var i := 2
					while i + 4 <= b.size():
						var to := i + 4 + b.decode_u16(i + 2)
						if to > b.size(): break
						if to > i + 4: _in(b[1], b.slice(i + 4, to), true)
						i = to
				2: _ids[b[1]] = now; come.call(int(b[1]))
				3: _ids.erase(b[1]); went.call(int(b[1]), "연결이 끊겼습니다")
				4:
					me = b[1]; _said = now; _ask = now
					if not host: _ids[1] = now; come.call(1)
				5: off = 4000 + b[1]
		if not _box.is_empty(): _late()
		if _shut: return
		var st := ws.get_ready_state()
		if st == WebSocketPeer.STATE_CLOSED or off > 0: _end(off if off > 0 else ws.get_close_code()); return
		if me == 0:
			if now - _t0 > CALL_MS: _end(0)
			return
		for id: int in _ids.keys():
			if now - int(_ids[id]) < _bear: continue
			if not host: _end(4001); return
			drop(id); _ids.erase(id); went.call(id, "연결이 끊겼습니다")
		if now - _ask > 5000: _ask = now; ws.send_text("p")   # (asked of the relay itself, which answers in its sleep)
		if _say.is_empty() and now - _said > 3000: _part(255 if host else 1, 0, PackedByteArray())   # (still here)
		if not _say.is_empty() and now - _said >= 1000.0 / HZ: _flush()
	func _end(c: int) -> void:
		var was := me; _shut = true; off = c; ws.close()
		if host:
			for id: int in _ids.keys(): went.call(id, "연결이 끊겼습니다")
		_ids.clear(); fail.call(WHY.get(c, "인터넷 연결이 끊겼습니다" if was > 0 else "인터넷 서버에 연결하지 못했어요"))
	func _part(to: int, but: int, b: PackedByteArray) -> void:
		var h := PackedByteArray([to, but, 0, 0]); h.encode_u16(2, b.size()); _say.append_array(h); _say.append_array(b)
		if _say.size() > 60000: _flush()
	func _flush() -> void:
		if _say.is_empty() or ws.get_ready_state() != WebSocketPeer.STATE_OPEN: return
		ws.send(_say, WebSocketPeer.WRITE_MODE_BINARY); up += _say.size(); packs += 1; _say = PackedByteArray(); _said = Time.get_ticks_msec()
	func _put(b: PackedByteArray, to: int, but: int, sure: bool) -> void:
		if not live() or b.size() > 65000 or (not sure and ws.get_current_outbound_buffered_amount() > 40000): return
		_part(to, but, b)
	func send(b: PackedByteArray, to: int, sure: bool) -> void: _put(b, to, 0, sure)
	## to all of them, or all but one: said once, the relay says it to each
	func cast(b: PackedByteArray, ids: Array, sure: bool) -> void:
		var rest := _ids.keys().filter(func(i: int) -> bool: return not ids.has(i))
		if host and ids.size() > 1 and rest.size() < 2: _put(b, 255, 0 if rest.is_empty() else int(rest[0]), sure)
		else: super(b, ids, sure)
	func drop(id: int) -> void:
		if host and live(): _part(250, id, PackedByteArray()); _flush()
	func shut() -> void:
		if _shut: return
		_flush(); _shut = true; ws.close()
	func patience(sec: float) -> void: _bear = int(sec * 1000.0) + 3000
	func trip(_id: int) -> int: return _trip

# ---------------- both: a host's ----------------
## The network's own line and the relay's side by side. Who comes by the relay has a number beyond any that ENet gives (BY). Without
## the internet the room is the network's alone, and the relay is called again every now and then (not in a fight: hold)
class Both:
	extends CoopWire
	const BY := 1 << 40
	var near: Near = null; var far: Far = null
	var number := Callable()   # (another) -> the room's six digits; another: somebody else has those
	var line := ""             # the internet's side of it: "" none, call, live, none (not to be had just now)
	var hold := false
	var _next := 0; var _bear := 20.0

	func open(port: int) -> String:
		near = Near.new(); var bad := near.open(port)
		if bad != "": near = null
		else:
			near.come = func(id: int) -> void: come.call(id)
			near.went = func(id: int, why: String) -> void: went.call(id, why)
			near.data = func(id: int, b: PackedByteArray) -> void: data.call(id, b)
		if relay != "": line = "call"; return ""
		return bad
	func _dial(another := false) -> void:
		_next = Time.get_ticks_msec() + 20000; line = "call"; var f := Far.new(); far = f; f.patience(_bear)
		f.come = func(id: int) -> void: come.call(id + BY)
		f.went = func(id: int, why: String) -> void: went.call(id + BY, why)
		f.data = func(id: int, b: PackedByteArray) -> void: data.call(id + BY, b)
		f.fail = func(_why: String) -> void: _lost(f)
		if f.call_up(str(number.call(another)), true) != "": _lost(f)
	func _lost(f: Far) -> void:
		if far != f: return
		var taken := f.off == 4009; _loose(f); far = null; line = "none"
		if taken: _dial(true)
	static func _loose(w: CoopWire) -> void: w.come = Callable(); w.went = Callable(); w.data = Callable(); w.fail = Callable()
	func poll() -> void:
		if near != null: near.late = late; near.lose = lose; near.poll()
		if far != null:
			far.late = late; far.poll()
			if far != null and far.live(): line = "live"
		elif line != "" and not hold and Time.get_ticks_msec() > _next: _dial()
		var a := [near, far].filter(func(w) -> bool: return w != null)
		up = _sum(a, "up"); down = _sum(a, "down"); packs = _sum(a, "packs")
	static func _sum(a: Array, what: String) -> int: return a.reduce(func(n: int, w) -> int: return n + int(w.get(what)), 0)
	func live() -> bool: return (near != null and near.live()) or (far != null and far.live())
	func send(b: PackedByteArray, to: int, sure: bool) -> void:
		if to < BY:
			if near != null: near.send(b, to, sure)
		elif far != null: far.send(b, to - BY, sure)
	func cast(b: PackedByteArray, ids: Array, sure: bool) -> void:
		for i: int in ids:
			if i < BY and near != null: near.send(b, i, sure)
		var by := ids.filter(func(i: int) -> bool: return i >= BY).map(func(i: int) -> int: return i - BY)
		if not by.is_empty() and far != null: far.cast(b, by, sure)
	func drop(id: int) -> void:
		if id < BY:
			if near != null: near.drop(id)
		elif far != null: far.drop(id - BY)
	func patience(sec: float) -> void:
		_bear = sec
		for w in [near, far]:
			if w != null: w.patience(sec)
	func trip(id: int) -> int:
		var w: CoopWire = near if id < BY else far
		return w.trip(id if id < BY else id - BY) if w != null else 0
	func shut() -> void:
		for w in [near, far]:
			if w != null: w.shut(); _loose(w)
		near = null; far = null; line = ""; number = Callable()

# ---------------- rooms on the same network ----------------
## The host listens (answer: what is said of the room), and whoever looks for rooms asks all of the network at once and takes down
## who answers. Asked on four ports, for as many rooms on one computer
class Finder:
	extends RefCounted
	const AT := 24720
	const MANY := 4
	const ASK := "YARR07?"
	var _in := PacketPeerUDP.new(); var _out: PacketPeerUDP = null; var _t := 0.0
	var answer := Callable()   # () -> Dictionary
	var found := {}            # "address:port" -> what it said, with "t" (when, ms)
	func listen() -> bool:
		for i in MANY:
			if _in.bind(AT + i) == OK: return true
		return false
	func look() -> void: _out = PacketPeerUDP.new(); _out.set_broadcast_enabled(true); _out.bind(0); _t = 0.0; found.clear()
	func looking() -> bool: return _out != null
	func rest() -> void:
		if _out != null: _out.close(); _out = null
		found.clear()
	func shut() -> void: rest(); _in.close(); answer = Callable()
	func poll(dt: float) -> void:
		while _in.is_bound() and _in.get_available_packet_count() > 0:
			var b := _in.get_packet(); var ip := _in.get_packet_ip(); var p := _in.get_packet_port()
			if b.size() > 64 or not b.get_string_from_utf8().begins_with(ASK) or not answer.is_valid(): continue
			var a: Dictionary = answer.call()
			if not a.is_empty(): _in.set_dest_address(ip, p); _in.put_packet(var_to_bytes(a))
		if _out == null: return
		_t -= dt
		if _t <= 0.0:
			_t = 1.0
			for to: String in _all():
				for i in MANY: _out.set_dest_address(to, AT + i); _out.put_packet(ASK.to_utf8_buffer())
			var now := Time.get_ticks_msec()
			for k: String in found.keys():
				if now - int(found[k].t) > 3500: found.erase(k)
		while _out.get_available_packet_count() > 0:
			var b := _out.get_packet(); var ip := _out.get_packet_ip()
			if b.size() > 600: continue
			var a = bytes_to_var(b)
			if not (a is Dictionary) or not (a.get("port") is int) or not (a.get("code") is String): continue
			a.t = Time.get_ticks_msec(); a.ip = ip; found[str(a.code)] = a   # (by its code: one that answers on two of this computer's networks is one room)
	## everybody: the whole of it, and each network this computer is on
	static func _all() -> Array:
		var out: Array = ["127.0.0.1", "255.255.255.255"]
		for a: String in IP.get_local_addresses():
			var q := a.split(".")
			if q.size() == 4 and q[0] != "127" and q[0] != "169": out.push_back("%s.%s.%s.255" % [q[0], q[1], q[2]])
		return out
