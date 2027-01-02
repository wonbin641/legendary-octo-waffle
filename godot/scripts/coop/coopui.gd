class_name CoopUi
extends RefCounted
## 협동's own screens (1.112.0), hung on the menus (Ui) by a few lines there:
##   door   the 메인메뉴's 협동 with no room yet: a name, 방 만들기, a room's number and 들어가기, the rooms on this network
##   room   the 내무반 between two stages: who is there and ready, and the money and coins each has with him, his own; any of us hands any
##          other of his (C-38, 1.118.0), over the account's server (C-41, 1.120.0). The host picks the stage and sends everybody off; the others get ready. The shops, the
##          layout and one's own hero are open meanwhile. After a stage it lies over the barracks themselves, all of us in them (CoopCamp)
##   and what the other screens say of it: the 메인메뉴's line, the sheet under a menu in the fight, the result and the records
## In the fight itself: CoopHud

const W := 880.0; const DOOR_H := 600.0
const STEPS := [1000, 10000, 100000]; const COIN_STEPS := [1, 5, 10]      # so many won, so many coins more at one press
const COLORS := [Color("8fd3ff"), Color("a5e887"), Color("e8a8ff"), Color("ffe28a")]   # one of us each, by his place (his name stands by it everywhere)
## how far the room's number reaches just now (Coop.line)
const LINES := {"live": "다른 곳에 있는 친구도, 같은 네트워크에 있는 친구도 이 번호로 들어올 수 있어요", "call": "인터넷에 연결하는 중이에요 · 같은 네트워크에 있는 친구는 지금도 들어올 수 있어요",
	"none": "인터넷 서버에 연결하지 못했어요 · 지금은 같은 네트워크에 있는 친구만 들어올 수 있어요", "": "같은 네트워크에 있는 친구가 이 번호로 들어올 수 있어요"}
const RULES := ["방장의 게임을 함께 깹니다. 깬 기록과 깨서 번 돈은 방장의 게임에만 남고, 함께한 사람의 진행은 그대로입니다",
	"적의 수와 체력이 함께 늘어납니다 · 2명 1.5배 · 3명 2배 · 4명 2.5배 · 깨서 얻는 돈은 혼자 깰 때와 같습니다",
	"아군끼리는 다치지 않습니다. 로켓런처의 폭발만 아군도 다칩니다", "코인은 쓴 사람만 일으킵니다. 총과 돈과 코인과 주인공은 저마다 자기 것으로 하고, 스테이지 사이에는 내무반에서 돈과 코인을 서로 건넬 수 있습니다(둘 다 로그인해야 합니다)"]

var ui: Ui
var root: Control = null; var body: VBoxContainer; var foot: Container; var code: Label; var title: Label
var net: Label = null; var name_in: LineEdit = null; var code_in: LineEdit = null; var list: VBoxContainer = null; var go: Button = null
var to := -1; var to_name := ""; var g_won := 0; var g_coin := 0   # whom something is being handed to (his seat; -1: nobody), and how much so far
var may := {}                  # what may go to him today (Cloud.give_room); {}: not known yet
var _seen := ""; var _was := ""; var _clock: Timer = null

func _init(u: Ui) -> void: ui = u

func build() -> void:
	var s := ui.sheet("coop", "협동 · 분대 네 명까지", "협동", W); root = s[0]; body = s[1]; foot = s[2]; title = root.get_meta("title"); code = root.get_meta("code"); (s[3] as Control).visible = false
	root.visibility_changed.connect(func() -> void:
		if root.visible: Coop.look()
		elif Coop.state == "": Coop.stop_looking())
	_clock = Timer.new(); _clock.wait_time = 0.5; _clock.ignore_time_scale = true; root.add_child(_clock); _clock.timeout.connect(_beat); _clock.autostart = true
	Coop.changed.connect(heard)

func open() -> void:
	if ui.cur == "" and camp() != null and Coop.m.state == "playing": camp().open()   # (from the 내무반: it stands still under it)
	elif ui.cur != "coop": ui.open_sub("coop")
	else: render()
static func camp() -> CoopCamp: return Coop.m.co.camp if Coop.m != null else null

## something of the room has changed (Coop.changed)
func heard(what: String) -> void:
	if ui == null or not is_instance_valid(ui): return
	if what.begins_with("say:"):
		if ui.cur != "" or ui.camping(): ui.notice(what.substr(4), 4.0)
		return
	if what.begins_with("hand:"): Snd.play("coin"); ui.notice(what.substr(5), 6.0)   # (a friend has handed me something)
	elif what.begins_with("gift:"): ui.gift_come(what.get_slice(":", 1).get_slice("|", 0), what.get_slice("|", 1)); return   # (...paid for something for me)
	elif what == "iam":
		if ui.cur == "coins": ui.render_coins()   # (which account a friend is signed in with: the gift's list)
		if to >= 0 and may.is_empty(): _ask_room()   # (...and what may be handed to him)
		if ui.cur == "coop": render()
		return
	if what == "over" and Coop.last_why != "": ui.notice(Coop.last_why, 6.0); Coop.last_why = ""
	if ui.cur == "coop": render()
	elif ui.cur == "menu": ui.refresh_menu()
	elif ui.cur in ["shop", "loadout"] and what in ["save", "over"]: ui.show_screen("menu" if what == "over" else ui.cur)

func render() -> void:
	if root == null: return
	var had := ui.get_viewport().gui_get_focus_owner() if ui.is_inside_tree() else null; var key := str(had.get_meta("k", "")) if had != null and root.is_ancestor_of(had) else ""
	var now := "room" if Coop.on() else "call" if Coop.state == "call" else "door"
	if now == "door" and _was == "door" and name_in != null: _signs(); _rooms(); return   # (somebody may be typing there)
	if now != _was: (body.get_parent() as ScrollContainer).scroll_vertical = 0
	else: ui._hold_scroll(body)
	_was = now; ui.clear(body); name_in = null; code_in = null; list = null; net = null
	var panel: Control = root.get_meta("panel")   # (a few lines: a smaller window in the middle)
	if now == "room": panel.remove_meta("tall")
	else: panel.set_meta("tall", DOOR_H)
	ui._size_panel(root)
	for c in foot.get_children():
		if c is Button: foot.remove_child(c); c.queue_free()
	match now:
		"room": _room()
		"call": body.add_child(ui.lbl("방을 찾는 중이에요…", ui.f_bold, 18, Ui.INK)); _foot([["그만두기", "ghost", func() -> void: Coop.leave(); render(), "stop"]])
		_: _door()
	if _show_it and now == "room": _in_sight()
	if key != "":
		for b in root.find_children("*", "Button", true, false):
			if str(b.get_meta("k", "")) == key and not (b as Button).disabled: ui._focus_box.call_deferred(b); break

func _foot(a: Array) -> void:
	for i in a.size():
		var b := ui.btn(str(a[i][0]), str(a[i][1]), a[i][2]); b.set_meta("k", a[i][3]); foot.add_child(b); foot.move_child(b, i)
		if i == 0: b.set_meta("first", true); go = b

func _beat() -> void:
	if root == null or not root.visible or ui.cur != "coop": return
	if _was == "door": _rooms()
	elif _was == "room" and net != null: net.text = LINES[Coop.line()]

# ---------------- no room yet ----------------
func _door() -> void:
	title.text = "협동 · 분대 네 명까지"; code.text = "협동"
	var top := ui.hbox(10); body.add_child(top); var nl := ui.lbl("내 이름", ui.f_bold, 14, Ui.STEEL); nl.custom_minimum_size.x = 76.0; nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; top.add_child(nl)
	name_in = _box("일병", Coop.NAME_MAX); name_in.text = Coop.clean(str(Store.settings.get("coopName", ""))); top.add_child(name_in)
	name_in.text_changed.connect(func(t: String) -> void: Store.settings.coopName = Coop.clean(t); Store.persist_settings())
	var row := ui.hbox(10); body.add_child(row); var cl := ui.lbl("방 번호", ui.f_bold, 14, Ui.STEEL); cl.custom_minimum_size.x = 76.0; cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(cl)
	code_in = _box("친구가 알려 준 여섯 자리", 40); row.add_child(code_in); code_in.text_submitted.connect(func(_t: String) -> void: _join(code_in.text))
	var b := ui.btn("들어가기", "ghost", func() -> void: _join(code_in.text)); b.custom_minimum_size.x = 110.0; b.set_meta("k", "join"); row.add_child(b)
	sign_row = ui.hbox(10); body.add_child(sign_row); var st := ui.lbl("로그인하고 들어가면 내무반에서 돈과 코인을 서로 건넬 수 있어요", ui.f_body, 13, Ui.STEEL, true); st.size_flags_horizontal = Control.SIZE_EXPAND_FILL; st.size_flags_vertical = Control.SIZE_SHRINK_CENTER; sign_row.add_child(st)
	var sb := ui.btn("로그인", "small", ui.open_account); sb.custom_minimum_size.x = 110.0; sb.set_meta("k", "sign"); sign_row.add_child(sb); _signs()
	list = ui.vbox(6); body.add_child(list); _seen = "?"; _rooms()
	var r := ui.vbox(4); body.add_child(r); r.add_child(ui.lbl("협동의 규칙", ui.f_bold, 14, Ui.INK))
	for t: String in RULES: r.add_child(ui.lbl("· " + t, ui.f_body, 13, Ui.STEEL, true))
	_foot([["방 만들기", "primary", _make, "make"], ["돌아가기", "ghost", ui.close_sub, "back"]])

## signed out: that it can't be done once in a room
var sign_row: Control = null
func _signs() -> void: sign_row.visible = Cloud.enabled() and not Cloud.signed_in()

func _box(hint: String, most: int) -> LineEdit:
	var e := LineEdit.new(); e.custom_minimum_size = Vector2(0, 46); e.placeholder_text = hint; e.max_length = most; e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.add_theme_font_override("font", ui.f_bold); e.add_theme_font_size_override("font_size", 16)
	e.add_theme_stylebox_override("normal", ui._box(Color(Ui.INK, 0.05), Color(Ui.STEEL, 0.45), 1, 12)); e.add_theme_stylebox_override("focus", ui._box(Color(Ui.INK, 0.05), Ui.SODIUM, 2, 12)); return e

func _make() -> void:
	var at := first_stage(); var bad := Coop.open_room()
	if bad != "": ui.notice(bad); return
	Coop.pick(at); render()
func _join(to: String) -> void:
	var bad := Coop.join(to.replace(" ", ""))
	if bad != "": ui.notice(bad); return
	render()

## the rooms found on this network
func _rooms() -> void:
	if list == null: return
	var L := Coop.rooms(); L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a.code) < str(b.code))
	var sig := str(L.map(func(a: Dictionary) -> Array: return [a.code, a.name, a.n, a.stage]))
	if sig == _seen: return
	_seen = sig; ui.clear(list); list.add_child(ui.lbl("같은 네트워크의 방", ui.f_bold, 14, Ui.INK))
	if L.is_empty(): list.add_child(ui.lbl("같은 공유기에 있는 친구가 방을 만들면 여기에 나와요. 다른 곳에 있는 친구의 방은 번호로 들어가요", ui.f_body, 13, Ui.STEEL, true)); return
	for a: Dictionary in L:
		var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", ui._box(Color(Ui.INK, 0.04), Ui.LINE, 1, 8)); list.add_child(p); var h := ui.hbox(12); p.add_child(h)
		var t := ui.lbl("%s의 방" % Coop.clean(str(a.name)), ui.f_bold, 15, Ui.INK); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t.clip_text = true; h.add_child(t)
		for w: Array in [[_stage_name(int(a.get("stage", 1))), Ui.STEEL], ["%d/%d명" % [int(a.get("n", 1)), Coop.MOST], Ui.INK]]:
			var l := ui.lbl(str(w[0]), ui.f_body, 13, w[1]); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(l)
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; var b := ui.btn("들어가기", "small", _join.bind(str(a.code))); b.set_meta("k", "room" + str(a.code)); b.disabled = int(a.get("n", 1)) >= Coop.MOST; h.add_child(b)

# ---------------- the room ----------------
static func _stage_name(s: int) -> String: return "스테이지 %s · %s" % [Store.STAGE_TAG[s], Game.STAGES[s].name] if Game.STAGES.has(s) else ""
## the stages the host can take us to: open to him, and made for it
static func stages() -> Array: return Store.STAGE_ORDER.filter(func(s: int) -> bool: return Store.stage_open(s) and Crew.plays(s))
func first_stage() -> int:
	var L := stages()
	return ui.sel if L.has(ui.sel) else int(L[-1]) if not L.is_empty() else 1

func _room() -> void:
	var c := Coop.code; title.text = "내무반 · %s의 방" % Coop.who(0); code.text = "%d/%d명" % [Coop.count(), Coop.MOST]
	if to >= 0 and (Coop.who(to) != to_name or to == Coop.me): to = -1   # (he has gone)
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 14); h.add_theme_constant_override("v_separation", 6); body.add_child(h)
	h.add_child(ui.lbl("방 번호", ui.f_bold, 14, Ui.STEEL)); h.add_child(ui.lbl(c.substr(0, 3) + " " + c.substr(3), ui.f_title, 32, Ui.INK)); var cp := ui.btn("번호 복사", "small", func() -> void: DisplayServer.clipboard_set(c); ui.notice("방 번호를 복사했어요", 2.5)); cp.set_meta("k", "copy"); h.add_child(cp)
	for l in h.get_children(): (l as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if Coop.host: net = ui.lbl(LINES[Coop.line()], ui.f_body, 13, Ui.STEEL, true); body.add_child(net)
	_stage_row()
	for i in Coop.MOST:
		body.add_child(_seat(i))
		if i == to: body.add_child(_giving())
	body.add_child(ui.lbl("총과 돈과 코인은 저마다 자기 것입니다. 쓰지 않은 돈과 코인은 자기 게임에 그대로 남습니다 · 출동한 뒤에는 서로 건넬 수 없습니다", ui.f_body, 12, Ui.STEEL, true))
	var more: Array = [["상점", "ghost", func() -> void: ui.shop_ctx = Coop.stage; ui.open_sub("shop"), "shop"]] if not Store.is_toy(Coop.stage) else []
	more += [["무기 편성", "ghost", func() -> void: ui.open_sub("loadout"), "loadout"], ["코인 상점", "ghost", ui.open_coins, "coins"]]
	var out: Array = [["방 닫기" if Coop.host else "방 나가기", "ghost", func() -> void: Coop.leave(); render(), "leave"]] + ([["돌아가기", "ghost", ui.close_sub, "back"]] if camp() != null else [["내무반으로", "ghost", func() -> void: Coop.m.co.to_camp(), "camp"], ["메인메뉴", "ghost", ui.close_sub, "back"]])
	if Coop.host: _foot([["출동", "primary", _off, "go"]] + more + out); _shade(go, _why_not() != "")
	else: _foot([["준비 취소" if bool(Coop.mine().get("ready", false)) else "준비", "ghost" if bool(Coop.mine().get("ready", false)) else "primary", func() -> void: Coop.set_ready(not bool(Coop.mine().get("ready", false))); render(), "ready"]] + more + out)
func _shade(b: Button, off: bool) -> void: b.modulate.a = 0.5 if off else 1.0

## what keeps us from going yet: "", nothing
func _why_not() -> String:
	if Coop.count() < 2: return "친구가 들어오면 출동할 수 있어요 · 방 번호를 알려 주세요"
	if not Coop.all_ready():
		var l: Array = Coop.seats.filter(func(x) -> bool: return x != null and not bool(x.ready)).map(func(x) -> String: return x.name)
		return "%s 아직 준비하지 않았어요" % Races.josa(", ".join(l), "이가")
	return ""
func _off() -> void:
	var no := _why_not()
	if no == "" and ui.law_ui.asks(Coop.stage, _off): return   # (stage 6: the host chooses his people first, as alone)
	if no == "": no = Coop.start(Coop.stage)
	if no != "": ui.shake(go); ui.notice(no, 4.0)

func _stage_row() -> void:
	var st := Coop.stage; var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", ui._box(Color(Ui.INK, 0.04), Ui.LINE, 1, 10)); body.add_child(p); var h := ui.hbox(10); p.add_child(h)
	if Coop.host:
		var L := stages(); var i := L.find(st); var turn := func(d: int) -> void: Coop.pick(int(L[posmod(maxi(i, 0) + d, L.size())])); render()
		for d in [-1, 1]:
			var b := ui.btn("◀" if d < 0 else "▶", "small", turn.bind(d)); b.custom_minimum_size.x = 48.0; b.set_meta("k", "stage%d" % d); b.disabled = L.size() < 2; h.add_child(b)
	var v := ui.vbox(2); h.add_child(v)
	if Coop.host: h.move_child(v, 1)
	v.add_child(ui.lbl(_stage_name(st), ui.f_title, 22, Ui.INK, true)); v.add_child(ui.lbl(growth(st, Coop.count()), ui.f_body, 13, Ui.STEEL, true))
	if Store.realm(st) != "": v.add_child(ui.lbl(_people_line(st, Law.race() if Coop.host else Coop.people), ui.f_body, 13, Ui.STEEL, true))
	if st != Store.ST_ROAD: return
	var k := RaidLoot.picked() if Coop.host else Coop.raid; v.add_child(ui.lbl(raid_line(k, Coop.count()), ui.f_body, 13, Ui.STEEL, true))
	if not Coop.host: return
	var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 8); f.add_theme_constant_override("v_separation", 6); v.add_child(f)
	for q: String in RaidLoot.DIFF_ORDER:   # (each opens once the one before it is won)
		var i := RaidLoot.DIFF_ORDER.find(q); var open := RaidLoot.diff_open(q); var b := ui.btn(str(RaidLoot.DIFF[q].name) + ("" if open else " · %s 승리 후" % str(RaidLoot.DIFF[RaidLoot.DIFF_ORDER[i - 1]].name)), "small", func() -> void: Coop.pick_raid(q); render())
		ui._seg_look(b, q == k); b.disabled = not open; b.custom_minimum_size.x = 64.0; b.set_meta("k", "raid_" + q); f.add_child(b)

## stage 6: whose people we all are there (1.115.0: the host's, one game being one people's), and what health each of us has for the one life
static func _people_line(st: int, r: String) -> String:
	if not Races.ORDER.has(r): return "종족은 방장이 출동할 때 고릅니다 · 모두 그 종족으로 싸웁니다"
	if st == Store.ST_ROAD: return "모두 방장의 종족인 %s 싸웁니다 · 다른 세 종족의 동료도 함께 갑니다" % Races.josa(str(Races.R[r].name), "으로")
	if st == Store.ST_PLAIN: return "모두 방장의 종족인 %s 싸웁니다 · 우리 건물이 서 있는 동안은 쓰러져도 %d초 뒤 다시 일어납니다" % [Races.josa(str(Races.R[r].name), "으로"), int(ModePlain.BACK)]
	return "모두 방장의 종족인 %s 싸웁니다 · 저마다 체력 %s · %s" % [Races.josa(str(Races.R[r].name), "으로"), ModeLone._n(ModeLone.HP[r]), ModeLone.fall_line(st == Store.ST_ALTAR)]

## 6-A: how hard it is set, and the comebacks we have between us
static func raid_line(k: String, n: int) -> String:
	var D: Dictionary = RaidLoot.DIFF[k]; var r := roundi(int(D.revives) * float(Coop.MORE[clampi(n, 1, Coop.MOST)])); var l := PackedStringArray(["난이도 " + str(D.name)])
	if float(D.hp) > 1.0: l.push_back("보스 체력 +%d%%, 공격 +%d%%, 패턴 %d%% 빠름" % [roundi((float(D.hp) - 1.0) * 100.0), roundi((float(D.dmg) - 1.0) * 100.0), roundi((float(D.speed) - 1.0) * 100.0)])
	l.push_back("분대가 함께 쓰는 부활 %d회" % r if r > 0 else "부활 없음"); return " · ".join(l)

## how the stage grows with us, in a line
static func growth(st: int, n: int) -> String:
	if n < 2: return "혼자일 때와 같습니다 · 친구가 들어오면 적의 수와 체력이 늘어납니다"
	var k: float = Coop.MORE[clampi(n, 1, Coop.MOST)]; var g: Dictionary = Game.STAGES.get(st, {}); var had := int(g.get("goal", 0)); var x := _times(k)
	if st == Store.ST_PLAIN: return "%d명이 함께 · 소환되는 적의 수 %s · 적과 건물의 체력 %s" % [n, x, x]   # (its own "종족" is no word for how many)
	return "%d명이 함께 · %s %s · 체력 %s" % [n, str(g.get("label", "적")), "%d%s → %d%s" % [had, g.unit, roundi(had * k), g.unit] if had > 1 else "수 " + x, x]
static func _times(k: float) -> String: return ("%d배" % int(k)) if is_equal_approx(k, roundf(k)) else "%.1f배" % k

func _seat(i: int) -> Control:
	var x = Coop.seats[i]; var p := PanelContainer.new(); var sb := ui._box(Color(Ui.INK, 0.05 if x != null else 0.02), Ui.LINE, 1, 0); p.add_theme_stylebox_override("panel", sb); p.set_meta("seat", i); p.custom_minimum_size.y = 52.0
	var h := ui.hbox(12); p.add_child(h); var bar := ColorRect.new(); bar.color = Color(COLORS[i], 0.9 if x != null else 0.25); bar.custom_minimum_size.x = 4.0; bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(bar)
	if x == null: var e := ui.lbl("빈자리", ui.f_body, 13, Color(Ui.STEEL, 0.8)); e.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(e); return p
	var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 12); f.add_theme_constant_override("v_separation", 4); f.size_flags_horizontal = Control.SIZE_EXPAND_FILL; f.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var m := MarginContainer.new(); m.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(m); m.add_child(f)
	for k: Array in [["top", 3], ["bottom", 3], ["right", 10]]: m.add_theme_constant_override("margin_" + str(k[0]), int(k[1]))
	var n := ui.lbl(str(x.name) + (" (나)" if i == Coop.me else ""), ui.f_bold, 16, Ui.INK); n.custom_minimum_size.x = 150.0; n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; n.clip_text = true; f.add_child(n)
	var s := ui.lbl("방장" if i == 0 else "준비 완료" if bool(x.ready) else "준비 중", ui.f_bold, 13, Ui.VITAL if i > 0 and bool(x.ready) else Ui.STEEL); s.custom_minimum_size.x = 64.0; f.add_child(s)
	var own := i == Coop.me   # (one's own as it stands this moment)
	for k: Array in [["돈", Store.won(Store.purse() if own else int(x.money)), 104.0], ["코인", "%d개" % (Store.coins() if own else int(x.coin)), 44.0]]:
		var q := ui.hbox(6); f.add_child(q); q.add_child(ui.lbl(str(k[0]), ui.f_body, 13, Ui.STEEL)); var v := ui.lbl(str(k[1]), ui.f_bold, 15, Ui.INK); v.custom_minimum_size.x = float(k[2]); v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; q.add_child(v)
	if own: var b := ui.btn("주인공", "small", func() -> void: ui.open_sub("hero")); b.set_meta("k", "hero"); b.custom_minimum_size.x = 76.0; f.add_child(b)
	else: var b := ui.btn("건네기", "small", _give_to.bind(i)); b.set_meta("k", "give%d" % i); b.custom_minimum_size.x = 76.0; ui._seg_look(b, i == to); f.add_child(b)
	if Coop.host and i > 0: var k := ui.btn("내보내기", "small", func() -> void: Coop.kick(i); render()); k.set_meta("k", "kick%d" % i); f.add_child(k)
	for l in f.get_children(): (l as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return p

## money and coins of mine to one of the others (C-38: "내무반에서 팀원과 팀장끼리 자유롭게 코인과 돈을 교환할 수 있다"): how much first, then
## handed over, his to keep. It goes from account to account (1.120.0): his game is asked which is his, then the server what may go there today
func _give_to(i: int) -> void: give_to(-1 if to == i else i); render()
func give_to(i: int) -> void: to = i; to_name = Coop.who(i); g_won = 0; g_coin = 0; _show_it = i >= 0; _ask()
func _ask() -> void:
	may = {}
	if to >= 0 and Cloud.signed_in(): Coop.accounts.erase(to); Coop.ask_account(to)   # (whose he is his own game says, each time: a seat may be another's by now)
var _asking := ""
func _ask_room() -> void:
	var s := to; var a := str(Coop.accounts.get(s, ""))
	if a == "" or a == Cloud.id or a == _asking: return
	_asking = a; var r := await Cloud.give_room(a); _asking = ""
	if to != s or str(Coop.accounts.get(s, "")) != a: return
	may = r; _show_it = true
	if ui.cur == "coop": render()
## what keeps me from handing him anything just now: [in words, whether to look again helps]; []: nothing does
func _bar() -> Array:
	if Coop.owed():
		var g := Coop.giving; var it := "%s에게 %s" % [str(g.name), Coop.sum(int(g.money), int(g.coin))]
		return ["%s 건네는 중이에요…" % it if not bool(g.lost) else "%s · 서버의 대답을 기다리는 중이에요. 건네졌는지 확인되면 알려 드려요" % it, false]
	if not Cloud.signed_in(): return ["돈과 코인은 계정에서 계정으로 건네요 · 방을 나가서 로그인하고 다시 들어오면 건넬 수 있어요", false]
	if Cloud.asking(): return ["이 기기와 계정의 진행 상황이 달라 먼저 골라야 해요 · 방을 나간 뒤 메인메뉴에서 고르면 건넬 수 있어요", false]
	if not Coop.accounts.has(to): return ["%s의 계정을 확인하는 중이에요…" % to_name, true]
	var a := str(Coop.accounts[to])
	if a == "": return ["%s 로그인하지 않아서 건넬 수 없어요 · 방을 나가서 로그인하고 다시 들어오면 건넬 수 있어요" % Races.josa(to_name, "이가"), true]
	if a == Cloud.id: return ["%s 나와 같은 계정으로 들어와 있어요 · 같은 계정끼리는 돈과 코인을 이미 함께 써요" % Races.josa(to_name, "은는"), false]
	if may.is_empty(): return ["오늘 건넬 수 있는 만큼을 확인하는 중이에요…", true]
	return [] if bool(may.ok) else [str(may.get("error", "")), true]
## what was not bought has a day's limit: how much of that is left today
static func room_line(d: Dictionary, name_: String) -> String:
	var his := bool(d.get("won_his", false)) or bool(d.get("coin_his", false)); var l := "오늘 더 건넬 수 있는 것 · 돈 %s · 코인 %d개" % [Store.won(int(d.won)), int(d.coin)]
	if his: l += " (%s 오늘 더 받을 수 있는 만큼)" % Races.josa(name_, "이가")
	if int(d.won) + int(d.coin) == 0: l = ("%s 오늘 받을 수 있는 만큼을 모두 받았어요" % Races.josa(name_, "이가") if his else "오늘 건넬 수 있는 만큼을 모두 건넸어요") + " · 한국 시각 자정에 다시 생겨요"
	return l + " · 결제해서 산 것은 한도가 없어요"
var _show_it := false   # what he is to be handed, just asked for: brought into sight, in a low window too
func _in_sight() -> void:
	_show_it = false
	for i in 3:   # (the window opens and its lines find their height within a frame or two)
		await ui.get_tree().process_frame
		for q: Control in body.find_children("*", "PanelContainer", true, false):
			if q.has_meta("giving") and not q.is_queued_for_deletion(): (body.get_parent() as ScrollContainer).ensure_control_visible(q)
func _giving() -> Control:
	var bar := _bar(); var most := Store.most(may) if bar.is_empty() else [0, 0]
	g_won = mini(g_won, most[0]) if bar.is_empty() else g_won; g_coin = mini(g_coin, most[1]) if bar.is_empty() else g_coin
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", ui._box(Color(Ui.SODIUM, 0.06), Color(Ui.SODIUM, 0.6), 1, 10)); p.set_meta("giving", to); var v := ui.vbox(8); p.add_child(v)
	v.add_child(ui.lbl("%s에게 건네기 · 건넨 것은 그 사람의 것이 되고, 되돌릴 수 없습니다" % to_name, ui.f_body, 13, Ui.INK, true))
	var said := ui.lbl(str(bar[0]) if not bar.is_empty() else room_line(may, to_name), ui.f_body, 13, Ui.INK if not bar.is_empty() else Ui.STEEL, true); said.set_meta("bar", not bar.is_empty()); v.add_child(said)
	if not bar.is_empty():
		var w := HFlowContainer.new(); w.add_theme_constant_override("h_separation", 8); w.add_theme_constant_override("v_separation", 6); v.add_child(w)
		if bool(bar[1]): var again := ui.btn("다시 확인", "small", func() -> void: _ask(); render()); again.set_meta("k", "again"); w.add_child(again)
		var shut := ui.btn("닫기", "small", _give_to.bind(to)); shut.set_meta("k", "stop"); w.add_child(shut)
		return p
	for money: bool in [true, false]:
		var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 6); f.add_theme_constant_override("v_separation", 6); v.add_child(f)
		var had: int = most[0] if money else most[1]; var now := g_won if money else g_coin; var key := "w" if money else "c"
		var l := ui.lbl("돈" if money else "코인", ui.f_bold, 14, Ui.STEEL); l.custom_minimum_size.x = 34.0; f.add_child(l)
		for n: int in STEPS if money else COIN_STEPS:
			var b := ui.btn("+" + (Store.won(n) if money else "%d개" % n), "small", _more.bind(money, n)); b.set_meta("k", "%s+%d" % [key, n]); b.disabled = now >= had; f.add_child(b)
		var all := ui.btn("전부", "small", _more.bind(money, had)); all.set_meta("k", key + "all"); all.disabled = now >= had; f.add_child(all)
		var s := ui.lbl(Store.won(now) if money else "%d개" % now, ui.f_title, 20, Ui.INK if now > 0 else Color(Ui.STEEL, 0.8)); s.custom_minimum_size.x = 120.0; s.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.set_meta("sum", key); f.add_child(s)
		for c in f.get_children(): (c as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 8); h.add_theme_constant_override("v_separation", 6); v.add_child(h); var none := g_won + g_coin == 0
	var b := ui.btn("건네기" if none else Coop.sum(g_won, g_coin) + " 건네기", "primary", _hand); b.add_theme_font_size_override("font_size", 17); b.disabled = none; b.set_meta("k", "hand"); h.add_child(b)
	if not none: var x := ui.btn("지우기", "small", func() -> void: g_won = 0; g_coin = 0; render()); x.set_meta("k", "clear"); h.add_child(x)
	var c := ui.btn("그만두기", "small", _give_to.bind(to)); c.set_meta("k", "stop"); h.add_child(c)
	return p
func _more(money: bool, n: int) -> void:
	var most := Store.most(may)
	if money: g_won = mini(g_won + n, most[0])
	else: g_coin = mini(g_coin + n, most[1])
	Snd.play("ui_press"); render()
func _hand() -> void:
	var said := "%s에게 %s 건넸습니다" % [to_name, Races.josa(Coop.sum(g_won, g_coin), "을를")]; var s := to; Snd.play("ui_press")
	var no := await Coop.give(s, g_won, g_coin, may) if Coop.who(s) == to_name else "지금은 건넬 수 없어요"
	Snd.play("coin_in" if no == "" else "empty"); ui.notice(said if no == "" else no, 5.0)
	if to == s:   # (done: the sheet closed. Not done: what may go, asked afresh)
		if no == "": to = -1
		else: _ask()
	if ui.cur == "coop": render()

# ---------------- what the other screens say of it ----------------
## the 메인메뉴's top line
func badge() -> String: return "  ·  협동 방 %d/%d명" % [Coop.count(), Coop.MOST] if Coop.on() else ""
## a sortie, a coin bought, an account: not while a room is open (true: said so)
func shuts(what: String) -> bool:
	if not Coop.on(): return false
	match what:
		"go": open(); return true
		"account": ui.notice("협동 방에서는 계정을 바꿀 수 없어요 · 방을 나간 뒤에 열어 주세요"); return true
		"save": ui.notice("협동 방에서는 진행 상황을 불러오거나 초기화할 수 없어요 · 방을 나간 뒤에 해 주세요"); return true   # (1.119.0: it would be laid over the host's, or under him)
	return false
## 작전 포기, asked
func quit_text() -> String:
	if Coop.host: return "지금 포기하면 모두의 작전이 끝나고 내무반으로 돌아갑니다. 이번 작전에서 번 돈은 잃습니다."
	return "지금 나가면 방에서 나갑니다. 남은 사람들은 계속 싸웁니다. 내 총과 돈과 코인은 내 게임에 그대로 있습니다."
## the result sheet: who used how many coins, and whose the money is
func result_line(clear: bool) -> String:
	var L: Array = Coop.crew.coins(); var all := 0; var l := PackedStringArray(); var kept: bool = Coop.host and clear and int(ui.game.stats.get("rank", -1)) >= 0   # (among the records under it: its row there says who)
	for a: Array in L: all += int(a[1]); l.push_back("%s %d개" % a)
	return ("" if kept else "코인 · " + " · ".join(l) + " · 모두 %d개" % all) + ("" if kept or not clear else "\n") + ("%s %s의 게임에 남습니다" % ["깬 기록과 번 돈, 보물상자에서 얻은 것은" if ui.game.stats.has("prize") or ui.game.stats.has("saber") else "깬 기록과 번 돈은", Coop.who(0)] if clear else "")
## a record's row, with who was in it under it: each one's coins
func names_under(row: PanelContainer, key: String, e: Dictionary) -> void:
	var L := Store.crew_of(key, e)
	if L.is_empty(): return
	var h := row.get_child(0); row.remove_child(h); var v := ui.vbox(0); row.add_child(v); v.add_child(h)
	var l := ui.lbl("함께 · " + " · ".join(PackedStringArray(L.map(func(a: Array) -> String: return "%s 코인 %d개" % a))), ui.f_body, 12, Ui.STEEL, true); v.add_child(l)
