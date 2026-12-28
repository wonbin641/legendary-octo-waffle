class_name CoopCamp
extends RefCounted
## 협동 between two stages: the party in the 내무반 (the owner's C-38: "스테이지가 끝나면 내무반인데 내무반에서 팀원과 팀장끼리 자유롭게
## 코인과 돈을 교환할 수 있다"; 1.118.0). A stage's result read, every copy builds stage 8-2's barracks (Barracks) for itself, and its
## player walks about in it, the others beside him where their own copies say they are (Friend, by the fight's own packets with HOME
## on them). The room is what it was, open (Coop.state "room"), and nothing in here is a fight: no crew of the game's (Coop.crew and
## Enemies.crew stay null: all of it goes as in 8-2 alone), no pay, no record, nothing that is lost on the way out.
## What there is to do is done on the room's sheet (CoopUi): Tab, or E before a friend, for what he is to be handed
## (CoopPlay.to_camp, strike: in and out)

const HOME := 26                 # the byte of a Friend's packet that says he is in here, and not in a fight
const REACH := 2.2               # m: whoever is so near is the one E hands something to
const GONE := 2.5                # s without a word of him: he is not in here (any more)
const STILL := 0.5               # s between two words of one who stands still: the relay's free hours are not used up by a party that only talks

var m = null
var crew := Crew.new()           # what a Friend asks of one, no more: nobody's
var near := -1                   # the seat of the friend you stand by (-1: none)
var _t := 0.0; var _said := PackedByteArray(); var _moved := 0.0; var _told := -9.0   # when to look again; what was last said of me (but for its number), when that last changed, and when I last said any

func _init(m_) -> void:
	m = m_; crew.m = m; crew.en = m.enemies; crew.game = m.game; crew.you = m.player; crew.me = Coop.me; crew.host = Coop.host; crew.live = true
func end() -> void:
	for f: Friend in crew.pals.values(): f.clear()
	crew.pals.clear(); crew.m = null; m = null; near = -1

## you come in by the door, a step aside of where the others do
func stand() -> void: crew.beside(); m.player.vel = Vector3.ZERO
func welcome() -> void: m.banner("내무반", "%s 출동 준비와 상점 · 친구 앞에서 %s 돈과 코인 건네기" % [key("room"), key("give")], 5.0)
## a key by the name it has just now (a pad's button, the button on a touch screen)
func key(what: String) -> String:
	if m.look_mode == "touch": return "지도 버튼으로" if what == "room" else "아래 버튼으로"
	if m.pad_on: return m.press_by("map" if what == "room" else "ride")
	return "Tab 키로" if what == "room" else "E 키로"

# ---------------- each frame (Main._process, whatever its state) ----------------
func step(dt: float) -> void:
	crew.clock += dt; crew.beat = (crew.beat + 1) & 0x7fffffff
	for s: int in crew.pals.keys():
		var f: Friend = crew.pals[s]; var x = Coop.seats[s]
		if x == null or str(x.name) != f.name or f.age > GONE: f.clear(); crew.pals.erase(s); continue
		if f.kind != str(x.hero): f.clear(); f.kind = str(x.hero); f.stand.crew = crew; f.make(crew)   # (the other of the two heroes chosen meanwhile)
		f.follow(dt); f.draw(dt, crew)
	_t -= dt
	if _t <= 0.0:
		_t = 1.0 / Friend.HZ; var b := Friend.pack(crew); b.encode_u8(HOME, 1); var now := b.slice(0, 22)
		if now != _said: _said = now; _moved = crew.clock
		if crew.clock - _moved < 0.25 or crew.clock - _told >= STILL: _told = crew.clock; Coop.toss(Coop.STATE, b)   # (a little on after the last step of it: one of these may be lost)
	near = _near()
func heard(from: int, b: PackedByteArray) -> void:
	if not at_home(b) or from == Coop.me or from < 0 or from >= Coop.MOST or Coop.seats[from] == null: return   # (one still at his result, or in the stage behind it: not yet in here)
	if not crew.pals.has(from):
		var f := Friend.new(); f.seat = from; f.name = Coop.who(from); f.kind = str(Coop.seats[from].hero); f.stand.crew = crew; crew.pals[from] = f; f.make(crew)
	crew.pals[from].take(b, 3, crew)
static func at_home(b: PackedByteArray) -> bool: return b.size() > 3 + HOME and b[3 + HOME] == 1

# ---------------- what there is to do ----------------
func _near() -> int:
	var best := -1; var d := REACH; var man: Barracks.Man = m.world.barracks.near if m.world.barracks != null else null
	if man != null: d = minf(d, Vector2(man.h.at.x - m.player.pos.x, man.h.at.z - m.player.pos.z).length())   # (nearer than any of those who live here: he is talked to else)
	for s: int in crew.pals:
		var q: Vector3 = crew.pals[s].pos - m.player.pos; var r := Vector2(q.x, q.z).length()
		if r < d: d = r; best = s
	return best
## E, a pad's, the button on the screen: what the friend you stand by is to be handed. false: nobody is there
func press() -> bool:
	if near < 0: return false
	open(near); return true
## the room's sheet over it (seat: open at what he is to be handed); closed, you walk on
func open(seat := -1) -> void:
	if m.state == "paused" and m.ui.cur == "pause": m.ui.open_sub("coop"); return
	if m.state != "playing": return
	m.guns.trigger = false; m.co.under = "playing"; m._set_state("paused"); m.ui.back_stack.clear(); m.ui.coop.to = -1
	if seat >= 0: m.ui.coop.give_to(seat)
	m.ui.coop.open(); Snd.play("ui_press")

## how he is, in a word, for the list on the screen
func how(s: int) -> String:
	if Coop.seats[s] == null: return ""
	return "오는 중" if not crew.pals.has(s) else "방장" if s == 0 else "준비 완료" if bool(Coop.seats[s].ready) else "준비 중"
