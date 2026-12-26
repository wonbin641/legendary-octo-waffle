class_name BossBook
extends RefCounted
## The page behind a boss's card in the enemy book (다음 버전, C-ㅂ-15, the owner's: "도감에 보스칸에 … 밑에 자세히 보기를 누르면 네가
## 아까 설명한 보스의 패턴이 상세히 나오게해."): what changes as his health goes down, his phases side by side under the
## piece of his bar each of them is; every blow of his, from how far it comes, what it costs and the way out of it; and what else
## there is to know. Hung on the menus (Ui) by a few lines there, as LawUi is:
##   a card whose entry in Codex.foes() has "more" (a name `page` knows) ends in the button 자세히 보기, which opens his page over the book;
##   돌아가기 (or Esc, a pad's B, a phone's back) is back in the book where it was scrolled to.
## His numbers are read off the fight's own (Colossus' constants), so that the page cannot say one thing and he do another. Another
## boss's page is another name in `page`, with the same things in it.

const W := 1060.0          # the window at its widest: the book's
const NARROW := 600.0      # a screen narrower than this (a phone held upright) has a row's words over its numbers, not beside them
const BESIDE := 205.0      # a cell this wide or wider has its second words beside its first, a narrower one under them

var ui: Ui
var key := ""; var pg := {}                                  # whose page it is; what it says
var root: Control; var list: VBoxContainer; var sc: ScrollContainer
var table: Control; var heads: Control; var pin: PanelContainer; var beam: Control   # the phases' rows, the names over their columns, and those names again along the top once they have scrolled away
var narrow := false; var low := false; var beside := true; var lab := 0.0   # (how the screen it was drawn for is; lab: how wide the rows' own words are)
var drawn := Vector2.ZERO; var book_at := 0; var rows: Array[Control] = []

func _init(u: Ui) -> void: ui = u

# ---------------- what it says ----------------
## a boss's page: name, st (its stages), hp, lines (where each phase begins, of its health, and its end), phases (their names), lead,
## turns ([what, about it, [a phase's [number, about it], …]]), blows ([name, about it, from how far, about that, what it costs,
## about that, the way out]), notes ([what, words])
static func page(k: String) -> Dictionary:
	match k:
		"colossus": return _colossus()
	return {}
## [a, b] as "1.2~2.0", both to as many places as either needs
static func span(r: Array) -> String:
	var p := 0
	for x: float in r:
		while p < 3 and absf(x * pow(10.0, p) - roundf(x * pow(10.0, p))) > 1e-4: p += 1
	return "%.*f~%.*f" % [p, float(r[0]), p, float(r[1])]
## ...and metres, each as short as it can be said: "3.8~11 m"
static func metres(r: Array) -> String: return "%s~%s m" % [Codex.num(r[0]), Codex.num(r[1])]
static func pct(x: float) -> String: return Codex.num(snappedf(x * 100.0, 0.1)) + "%"
static func _colossus() -> Dictionary:
	var C := Colossus; var n := func(x: float) -> String: return Codex.n(x)
	var three := func(f: Callable) -> Array: return range(3).map(f)
	var fists := [metres(C.FROM.slam), "건물 안에 있으면 %s m까지" % Codex.num(C.INDOORS)]
	return {"name": C.NAME, "st": ["2-2"], "hp": C.HP, "lines": C.LINES, "phases": ["", "굶주림", "광란"],
		"lead": "체력이 %s와 %s로 떨어질 때마다 한 단계씩 사나워집니다. 먹어서 회복해도 앞 단계로 돌아가지는 않습니다." % [pct(C.LINES[1]), pct(C.LINES[2])],
		"turns": [
			["걷기", "", three.call(func(i: int) -> Array: return ["%.1f m/s" % C.PACE[i], "멀면 %.1f · 아주 멀면 %.1f" % [C.PACE[i] * C.JOG, C.PACE[i] * C.JOG * C.HURRY]])],
			["때리는 빠르기", "", three.call(func(i: int) -> Array: return [Codex.num(C.FAST[i]) + "배", ""])],
			["공격 뒤 쉬는 시간", "", three.call(func(i: int) -> Array: return [span(C.REST[i]) + "초", "나를 맞힌 뒤 +%s초" % Codex.num(C.BREATH[i])])],
			["차·콘크리트 던지기", "", three.call(func(i: int) -> Array: return [span(C.THROW_EVERY[i]) + "초마다", "%s는 곧바로 돌진" % pct(C.RUSH[i])])],
			["제 몸의 좀비 셋 던지기", "", three.call(func(i: int) -> Array: return ["안 함", ""] if i < C.TEAR_FROM else [span(C.TEAR_EVERY[i]) + "초마다", "%s는 곧바로 돌진" % pct(C.RUSH[i])])],
			["돌진", "", three.call(func(i: int) -> Array: return [span(C.CHARGE_EVERY[i]) + "초마다", "%.1f m/s" % C.CHARGE_V[i]])],
			["둘째 주먹", "첫 주먹이 빗나가면", three.call(func(i: int) -> Array: return [pct(C.AGAIN) if i == 0 else "항상", ""])],
			["울부짖기", "", three.call(func(i: int) -> Array: return [Codex.num(C.ROAR_EVERY[i]) + "초마다", "좀비 %d마리를 부름" % C.CALLED[i]])],
			["좀비 먹기", "", three.call(func(i: int) -> Array: return [Codex.num(C.EAT_EVERY[i]) + "초마다", "체력 %s 아래" % pct(C.LINES[i] * C.EAT_UNDER)])],
			["먹어서 회복하는 한도", "", three.call(func(i: int) -> Array: return ["체력 %s까지" % pct(C.LINES[i]), ""])],
			["둘레의 좀비", "", three.call(func(i: int) -> Array: return ["%d마리" % C.FLOCK[i], ""])],
			["나를 쫓는 좀비", "", three.call(func(i: int) -> Array: return ["%d마리까지" % C.HUNTERS[i], span(C.HUNT_EVERY[i]) + "초에 하나씩"])]],
		"blows": [
			["두 주먹 내리치기", "", fists[0], fists[1], n.call(C.SLAM[0]), "땅의 물결 %s · %s m까지" % [n.call(C.WAVE.slam[1]), Codex.num(C.WAVE.slam[0])], "주먹이 올라가면 달아나고, 물결은 뛰어넘기"],
			["주먹", "", fists[0], fists[1], n.call(C.PUNCH[0]), "", "옆으로 피하기"],
			["밟기", "%s초마다" % Codex.num(C.STOMP_EVERY), "%s m 안" % Codex.num(C.FROM.stomp[1]), "", n.call(C.STOMP[0]), "땅의 물결 %s · %s m까지" % [n.call(C.WAVE.stomp[1]), Codex.num(C.WAVE.stomp[0])], "발밑에서 벗어나고, 물결은 뛰어넘기"],
			["팔 휘두르기", "", metres(C.FROM.sweep), "", n.call(C.SWEEP), "", "팔이 닿지 않게 물러서거나 발밑으로 들어가기"],
			["차·콘크리트 던지기", "", metres(C.FROM.throw), "", n.call(C.CAR[0]), "%s m 안에 떨어지면 최대 %s" % [Codex.num(C.CAR[2]), n.call(C.NEAR_CAR)], "붉은 원 밖으로 · 원이 멈추고 %s초 뒤에 떨어짐" % span([C.AIR[0] + C.LATE, C.AIR[1] + C.LATE])],
			["제 몸의 좀비 셋 던지기", "%d단계부터" % (C.TEAR_FROM + 1), metres(C.FROM.tear), "", "하나에 " + n.call(C.TORN), "", "옆으로 피하기 · 떨어진 좀비는 일어나 쫓아옴"],
			["돌진", "", metres(C.FROM.charge), "", n.call(C.CHARGE), "", "옆으로 피하기 · 벽에 부딪히면 비틀거림"],
			["울부짖기", "", "%s m까지" % Codex.num(C.ROAR_R), "", "1초에 최대 " + n.call(C.ROAR_DPS), "걸음이 %s로 느려짐" % pct(C.ROAR_SLOW), "벽이나 차 바로 뒤에 숨기"]],
		"notes": [
			["단계가 바뀔 때", "체력이 %s와 %s가 되는 순간 곧바로 울부짖습니다. 그때 모든 총의 예비탄이 %d분의 1 찹니다." % [pct(C.LINES[1]), pct(C.LINES[2]), roundi(1.0 / C.SUPPLY)]],
			["울부짖은 뒤", "내가 %s에 있고 길이 트여 있으면 언제나 돌진합니다." % metres(C.RUSH_FROM)],
			["먹을 때", "한 번에 %d마리까지 먹습니다. 산 좀비 하나에 체력 %s(죽은 좀비는 %s)과 잃은 머리 %d개를 되찾습니다. 먹는 동안 손이나 입에 %s을 맞히면 떨어뜨립니다." % [C.HANDFUL, n.call(C.SWALLOW[0] * C.HP), n.call(C.SWALLOW[1] * C.HP), C.REGROW, n.call(C.CHOKE)]],
			["몸의 머리 %d개" % ColossusArt.HEADS, "터뜨릴수록 울부짖기가 약해집니다. 다 터뜨리면 피해가 %s로 줄어듭니다." % pct(C.ROAR_LEAST)],
			["붉은 상처와 입", "피해 %s을 모으면 %d초쯤 무릎을 꿇습니다. 모은 피해는 1초에 %s씩 줄어들고, 꿇을 때마다 필요한 피해가 %s씩 늘어납니다." % [n.call(C.POISE), roundi(ColossusRig.LONG.stagger), n.call(C.POISE_OFF), pct(C.POISE_UP)]],
			["건물 안에 숨을 때", "거인은 들어오지 못하지만, 밖에서 주먹으로 천장을 뚫고 내리칩니다. 오래 숨어 있을 수는 없습니다."],
			["자고 있을 때", "%s m 안으로 다가가거나, 쏘거나, %s초가 지나면 일어납니다. 일어나는 동안에는 피해를 %s만 받습니다." % [Codex.num(C.WAKE[0]), Codex.num(C.WAKE[1]), pct(C.RISING)]]]}

# ---------------- the way in and out ----------------
func build() -> void:
	var s := ui.sheet("boss", "도감 · 보스 패턴", "CODEX", W); root = s[0]; list = s[1]; sc = list.get_parent(); sc.follow_focus = true   # (a row given the focus by the arrows or a pad: scrolled into sight)
	var b := ui.btn("돌아가기", "primary", ui.close_sub); b.set_meta("first", true); s[2].add_child(b); s[2].move_child(b, 0)
	var over := ui.hbox(0); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; over.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; sc.get_parent().add_child(over)
	pin = PanelContainer.new(); pin.mouse_filter = Control.MOUSE_FILTER_IGNORE; pin.size_flags_horizontal = Control.SIZE_EXPAND_FILL; pin.visible = false; over.add_child(pin)
	var sb := StyleBoxFlat.new(); sb.bg_color = Ui.NIGHT; sb.content_margin_left = Ui.SHEET_ROOM.x; sb.content_margin_right = 0; sb.content_margin_top = Ui.SHEET_ROOM.y; pin.add_theme_stylebox_override("panel", sb)
	beam = Control.new(); beam.mouse_filter = Control.MOUSE_FILTER_IGNORE; over.add_child(beam)   # (as wide as the scroll bar and the room beside it: that is not covered)
	sc.get_v_scroll_bar().value_changed.connect(func(_v: float) -> void: _pinned())
## the button a card ends in
func opener(k: String) -> Button:
	var b := ui.btn("자세히 보기  ›", "ghost", open.bind(k)); b.set_meta("cx", "more " + k); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for st in ["normal", "hover", "pressed"]: (b.get_theme_stylebox(st) as StyleBoxFlat).border_color = Color(Ui.SODIUM, 0.6 if st == "normal" else 1.0)
	return b
func open(k: String) -> void:
	if page(k).is_empty() or root == null: return
	key = k; book_at = (ui.cx_list.get_parent() as ScrollContainer).scroll_vertical if ui.cx_list != null else 0; ui.open_sub("boss")
## the book on the screen again after a page of it: as far down as it was, and with keys or a pad on the button that opened the page
func back_in_book(was: String) -> void:
	if was != "boss" or key == "" or ui.cx_list == null or not ui.is_inside_tree(): return
	var book := ui.cx_list.get_parent() as ScrollContainer; var at := book_at; var k := key
	var put := func() -> void:
		if not is_instance_valid(book) or ui.cur != "codex": return
		ui._codex_focus("more " + k); book.scroll_vertical = at
	put.call_deferred(); ui.get_tree().process_frame.connect(put, CONNECT_ONE_SHOT)   # (the cards are laid out in the frame after: Ui._hold_scroll)

# ---------------- drawn ----------------
## words that are not broken in the middle where a line ends (Korean may be, between any two syllables: "떨어뜨립니 / 다."): a
## joiner, neither seen nor wide, between the letters of each; and none is left without what belongs to it, a number without its
## unit, a line begun with the dot that parts two things
const JOIN := "\u2060"
static func whole(t: String) -> String:
	var o := ""
	for i in t.length():
		o += t[i]
		if i + 1 < t.length() and t[i + 1] != " " and (t[i] != " " or t[i + 1] == "·" or (i > 0 and t[i - 1].is_valid_int() and t[i + 1] == "m")): o += JOIN
	return o
func _say(t: String, font: Font, size: int, color := Color("d9dee8")) -> Label: return ui.lbl(whole(t), font, size, color, true)

func render() -> void:
	var at := sc.scroll_vertical if drawn != Vector2.ZERO and not ui._opening else 0
	pg = page(key); ui.clear(list); ui.clear(pin); rows.clear(); drawn = ui.size
	if pg.is_empty(): return
	_clear_of_hole(root); var w := (root.get_meta("panel") as Control).size.x - 32.0 - 10.0; narrow = ui.size.x < NARROW; low = ui.size.y < 520.0
	lab = 0.0 if narrow else (188.0 if w > 940.0 else 148.0); beside = (w - lab - 20.0 - 3.0 * 12.0) / 3.0 >= BESIDE
	list.add_theme_constant_override("separation", 6 if low else 10)
	_top(); _turns(); _blows(); _notes(); var end := Control.new(); end.mouse_filter = Control.MOUSE_FILTER_IGNORE; list.add_child(end)
	sc.scroll_vertical = at
	if at > 0 and ui.is_inside_tree(): ui.get_tree().process_frame.connect(func() -> void: if is_instance_valid(sc): sc.scroll_vertical = at, CONNECT_ONE_SHOT)
	_pinned.call_deferred()
## its window and the book's: as much narrower than a phone's screen as keeps their buttons clear of its camera hole
func _clear_of_hole(r: Control) -> void:
	(r.get_meta("panel") as Control).set_meta("max_w", minf(W, ui.size.x - 2.0 * maxf(8.0, maxf(ui.safe[0], ui.safe[2]) - 16.0))); ui._size_panel(r)
## the window sized or the screen turned while it is up: drawn again for it
func layout() -> void:
	if root != null: _clear_of_hole(root); _clear_of_hole(ui.screens.codex)
	if root != null and ui.cur == "boss" and drawn != ui.size: render()

func _top() -> void:
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 10); h.add_theme_constant_override("v_separation", 2); list.add_child(h)
	var tag := func(t: String, fg: Color, bg: Color, edge: Color) -> void:
		var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", ui._box(bg, edge, 1, 2)); p.add_child(ui.lbl(t, ui.f_mono, 11, fg)); p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(p)
	h.add_child(ui.lbl(str(pg.name), ui.f_title, 22 if low else 30, Ui.INK)); tag.call("보스", Color.WHITE, Ui.ALARM, Ui.ALARM)
	for s in pg.st: tag.call(str(s), Ui.INK, Color(0, 0, 0, 0), Ui.LINE)
	var hp := ui.lbl("체력 " + Codex.n(float(pg.hp)), ui.f_bold, 15 if low else 17, Ui.INK); hp.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(hp)
	list.add_child(_say(str(pg.lead), ui.f_body, 13))
func _title(t: String, about := "") -> void:
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 10); list.add_child(h)
	h.add_child(ui.lbl(t, ui.f_bold, 16 if low else 18, Ui.INK))
	if about != "": var a := ui.lbl(about, ui.f_body, 12, Ui.STEEL); a.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(a)

## a row of a table: every other one a shade lighter, a line under each; it takes the focus, so that arrows and a pad can go down the page
func _row(into: Control, i: int, what: Control) -> PanelContainer:
	var p := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(Ui.INK, 0.035 if i % 2 == 0 else 0.0); sb.border_color = Color(Ui.LINE, 0.2); sb.border_width_bottom = 1
	sb.content_margin_left = 10; sb.content_margin_right = 10; sb.content_margin_top = 3 if low else 5; sb.content_margin_bottom = 3 if low else 5
	p.add_theme_stylebox_override("panel", sb); p.add_child(what); ui._rec_focus(p); p.focus_entered.connect(_clear_of_pin.bind(p)); into.add_child(p); rows.push_back(p); return p
## words and, smaller and greyer, the words about them: beside them where there is room (each first so wide at least, so that the
## second stand in a line down the column), else under them
func _pair(a: String, b: String, side: bool, first := 0.0, font: Font = null, size := 14) -> Control:
	var box: BoxContainer = ui.hbox(8) if side and b != "" else ui.vbox(0); box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if narrow else Control.SIZE_SHRINK_CENTER
	var f := font if font != null else ui.f_bold; var l := ui.lbl(a, f, size, Ui.INK) if side and b != "" else _say(a, f, size, Ui.INK); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; box.add_child(l)
	if side and b != "": l.custom_minimum_size.x = first; l.size_flags_vertical = Control.SIZE_FILL
	if b != "": var s := _say(b, ui.f_body, 12, Ui.STEEL); s.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; box.add_child(s)
	return box
func _wide(c: Control, w: float) -> Control: c.custom_minimum_size.x = w; c.size_flags_horizontal = Control.SIZE_FILL; return c

# ---- what changes with his health ----
func _turns() -> void:
	_title("체력에 따라 바뀌는 것"); table = ui.vbox(0); list.add_child(table)
	heads = _heads(false); table.add_child(heads); var over := _heads(true); pin.add_child(over)
	for i in (pg.turns as Array).size():
		var t: Array = pg.turns[i]; var h := ui.hbox(12); var what: Control = h
		var words := _pair(str(t[0]), str(t[1]), narrow, 0.0, ui.f_body, 13)
		if narrow: what = ui.vbox(1); what.add_child(words); what.add_child(h)
		else: h.add_child(_wide(words, lab))
		for c: Array in t[2]: h.add_child(_pair(str(c[0]), str(c[1]).replace(" · ", "\n") if narrow else str(c[1]), beside, 88.0 if lab > 180.0 else 82.0))
		_row(table, i, what)
## the names over the phases' columns, each with his bar as it is then: what is left of it under this phase dim, this phase's piece
## bright, what is gone dark, a notch where the next begins (the bar over the fight has the same). again: those along the top, without
func _heads(again: bool) -> PanelContainer:
	var p := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, 0); sb.border_color = Color(Ui.ALARM, 0.55); sb.border_width_bottom = 1
	sb.content_margin_left = 10; sb.content_margin_right = 10; sb.content_margin_top = 2 if again else 4; sb.content_margin_bottom = 3 if again else 6; p.add_theme_stylebox_override("panel", sb)
	var h := ui.hbox(12); p.add_child(h)
	if not narrow: var gap := Control.new(); h.add_child(_wide(gap, lab))
	for i in (pg.phases as Array).size():
		var v := ui.vbox(3); h.add_child(v); var hi: float = pg.lines[i]; var lo: float = pg.lines[i + 1]
		if not again:
			var bar := Control.new(); bar.custom_minimum_size.y = 8.0; bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(bar); var L: Array = pg.lines
			bar.draw.connect(func() -> void:
				var s := bar.size; bar.draw_rect(Rect2(Vector2.ZERO, s), Color(Ui.NIGHT, 0.9)); bar.draw_rect(Rect2(0.0, 0.0, s.x * lo, s.y), Color(Ui.ALARM, 0.3)); bar.draw_rect(Rect2(s.x * lo, 0.0, s.x * (hi - lo), s.y), Ui.ALARM)
				for k in range(1, L.size() - 1): bar.draw_rect(Rect2(s.x * float(L[k]) - 1.0, 0.0, 2.0, s.y), Ui.NIGHT)
				bar.draw_rect(Rect2(Vector2.ZERO, s), Color(Ui.ALARM, 0.55), false, 1.0))
		var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 8); f.add_theme_constant_override("v_separation", 0); v.add_child(f)
		for nm: String in ["%d단계" % (i + 1), str(pg.phases[i])]: if nm != "": f.add_child(ui.lbl(nm, ui.f_title, 14 if again else (15 if low or narrow else 19), Ui.INK))
		var much := ui.lbl(("" if low or narrow or again else "체력 ") + "%d~%d%%" % [roundi(hi * 100.0), roundi(lo * 100.0)], ui.f_bold, 12, Color("ffb3a8")); much.size_flags_vertical = Control.SIZE_SHRINK_CENTER; (v if narrow else f).add_child(much)
	return p
## those names along the top of the list while the phases' rows are under it and the names over them are not
func _pinned() -> void:
	if pin == null or table == null or not is_instance_valid(table): return
	var at := float(sc.scroll_vertical); var on := false   # (asked of the list: what is in a scroller moves a frame after it)
	if ui.cur == "boss" and heads.size.y > 0.0: on = table.position.y + heads.size.y < at + 8.0 and table.position.y + table.size.y > at + 60.0
	pin.visible = on; beam.custom_minimum_size.x = sc.get_v_scroll_bar().size.x + Ui.SHEET_ROOM.x
## a row the focus goes up to: not left under those names
func _clear_of_pin(p: Control) -> void:
	var clear := func() -> void:
		if not is_instance_valid(p) or not pin.visible or not table.is_ancestor_of(p): return
		var under := float(sc.scroll_vertical) + pin.size.y - (table.position.y + p.position.y)
		if under > 0.0: sc.scroll_vertical -= ceili(under)
	clear.call_deferred()

# ---- his blows ----
func _blows() -> void:
	_title("공격과 피하는 법", "어느 단계에서나 같습니다"); var t := ui.vbox(0); list.add_child(t)
	var from := 176.0 if lab > 180.0 else 146.0; var harm := 236.0 if lab > 180.0 else 150.0
	if not narrow:
		var p := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, 0); sb.border_color = Color(Ui.STEEL, 0.6); sb.border_width_bottom = 1; sb.content_margin_left = 10; sb.content_margin_right = 10; sb.content_margin_bottom = 3; p.add_theme_stylebox_override("panel", sb); t.add_child(p)
		var h := ui.hbox(12); p.add_child(h); h.add_child(_wide(ui.lbl("공격", ui.f_body, 12, Ui.STEEL), lab)); h.add_child(_wide(ui.lbl("거리", ui.f_body, 12, Ui.STEEL), from)); h.add_child(_wide(ui.lbl("피해", ui.f_body, 12, Ui.STEEL), harm)); h.add_child(ui.lbl("피하는 법", ui.f_body, 12, Ui.STEEL, true))
	for i in (pg.blows as Array).size():
		var b: Array = pg.blows[i]; var way := _say(str(b[6]), ui.f_body, 13); way.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if narrow:
			var v := ui.vbox(1); v.add_child(_pair(str(b[0]), str(b[1]), true)); var h := ui.hbox(12); v.add_child(h); h.add_child(_pair("피해 " + str(b[4]), str(b[5]), false, 0.0, null, 13)); h.add_child(_pair(str(b[2]), str(b[3]), false, 0.0, ui.f_body, 13)); v.add_child(way); _row(t, i, v)
		else:
			var h := ui.hbox(12); h.add_child(_wide(_pair(str(b[0]), str(b[1]), false), lab)); h.add_child(_wide(_pair(str(b[2]), str(b[3]), false, 0.0, ui.f_body, 13), from)); h.add_child(_wide(_pair(str(b[4]), str(b[5]), false), harm)); h.add_child(way); _row(t, i, h)

# ---- what else ----
func _notes() -> void:
	_title("알아 둘 것"); var t := ui.vbox(0); list.add_child(t)
	for i in (pg.notes as Array).size():
		var q: Array = pg.notes[i]; var a := _say(str(q[0]), ui.f_bold, 13, Ui.INK); var b := _say(str(q[1]), ui.f_body, 13); var box: BoxContainer = ui.vbox(1) if narrow else ui.hbox(12)
		box.add_child(a if narrow else _wide(a, lab)); box.add_child(b); _row(t, i, box)
