class_name CoopWire
extends RefCounted
## What carries 협동 (the owner's, C-36, (다음 버전)) from one copy of the game to another: packets of bytes, some of which must arrive
## (sure: whole and in order) and some of which are worth something only at once (where somebody is). A star: the room's host in the
## middle, everybody else tied to him alone. Two of them, alike to Coop:
##   Near   straight from one computer to the other over the engine's own ENet (UDP): the same house, the same school, or a network
##          made one by a program. Rooms there are found by asking everybody at once (Finder)
##   Far    over the internet: both ends call the relay beside the account server (server/coop, a WebSocket each) and it passes on
##          what they say to each other. Nobody has to open anything on their router
## Who the other end is, is a number: the host 1, the others whatever the wire gives them.

const PORT := 24707        # the host's own (the next few if it is taken)
const PORTS := 6
const MOST := 3            # besides the host (the owner's: four at the most)

var come := Callable()     # (id): one more at the other end
var went := Callable()     # (id, why): ...and gone
var data := Callable()     # (id, bytes)
var fail := Callable()     # (why): no way there, or the way broken off
var up := 0; var down := 0; var packs := 0   # bytes and packets so far (the figures on the screen, the checks)
var late := 0.0; var lose := 0.0             # (the checks: everything this many ms late, this many of a hundred of the unsure lost)
var _box: Array = []; var _due := 0.0

func poll() -> void: pass
func send(_b: PackedByteArray, _to: int, _sure: bool) -> void: pass
func drop(_id: int) -> void: pass
func shut() -> void: pass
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
	var _was := MultiplayerPeer.CONNECTION_DISCONNECTED; var _t0 := 0; var _shut := false; var _left: Array = []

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
			if q != null: q.set_timeout(32, 5000, 9000)   # (a line gone dead: known after five to nine seconds)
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
	func trip(id: int) -> int:
		var q := net.get_peer(id) if live() else null
		return int(q.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)) if q != null else 0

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
