class_name BossBook
extends RefCounted
## The page behind a boss's card in the enemy book (1.111.0, C-ㅂ-15, the owner's: "도감에 보스칸에 … 밑에 자세히 보기를 누르면 네가
## 아까 설명한 보스의 패턴이 상세히 나오게해."; for every boss since C-ㅂ-16: "다른 보스들도 자세히 보기 만들어"): what changes as his
## health goes down, his phases side by side under the piece of his bar each of them is; every blow of his, from how far it comes,
## what it costs and the way out of it, those of one phase alone under its name; and what else there is to know. What a page has is
## drawn, whatever it has not is left out. Hung on the menus (Ui) by a few lines there, as LawUi is:
##   a card whose entry in Codex.foes() has "more" (a name BossPages.page knows) ends in the button 자세히 보기, which opens his page over the book;
##   돌아가기 (or Esc, a pad's B, a phone's back) is back in the book where it was scrolled to.
## What is written on the pages, and how one is put together: BossPages.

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

# ---------------- how its numbers are written ----------------
## [a, b] as "1.2~2.0", both to as many places as either needs
static func span(r: Array) -> String:
	var p := 0
	for x: float in r:
		while p < 3 and absf(x * pow(10.0, p) - roundf(x * pow(10.0, p))) > 1e-4: p += 1
	return "%.*f~%.*f" % [p, float(r[0]), p, float(r[1])]
## ...and metres, each as short as it can be said: "3.8~11 m"
static func metres(r: Array) -> String: return "%s~%s m" % [Codex.num(r[0]), Codex.num(r[1])]
static func pct(x: float) -> String: return Codex.num(snappedf(x * 100.0, 0.1)) + "%"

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
	if BossPages.page(k).is_empty() or root == null: return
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
	pg = BossPages.page(key); ui.clear(list); ui.clear(pin); pin.visible = false; table = null; heads = null; rows.clear(); drawn = ui.size
	if pg.is_empty(): return
	_clear_of_hole(root); var w := (root.get_meta("panel") as Control).size.x - 32.0 - 10.0; narrow = ui.size.x < NARROW; low = ui.size.y < 520.0
	lab = 0.0 if narrow else (188.0 if w > 940.0 else 148.0); var n := maxi(1, (pg.get("phases", []) as Array).size()); beside = (w - lab - 20.0 - n * 12.0) / n >= BESIDE
	list.add_theme_constant_override("separation", 6 if low else 10)
	_top()
	if pg.has("turns"): _turns()
	_blows(); _notes(); var end := Control.new(); end.mouse_filter = Control.MOUSE_FILTER_IGNORE; list.add_child(end)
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
	h.add_child(ui.lbl(str(pg.name), ui.f_title, 22 if low else 30, Ui.INK)); var mid := int(pg.boss) == 2; tag.call("중간보스" if mid else "보스", Ui.NIGHT if mid else Color.WHITE, Ui.SODIUM if mid else Ui.ALARM, Ui.SODIUM if mid else Ui.ALARM)   # (as on the card)
	for s in pg.st: tag.call(str(s), Ui.INK, Color(0, 0, 0, 0), Ui.LINE)
	var hp := ui.lbl("체력 " + (str(pg.hp) if pg.hp is String else Codex.n(float(pg.hp))), ui.f_bold, 15 if low else 17, Ui.INK); hp.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(hp)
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
## his bar as it is in a phase: what is left of it under this phase dim, this phase's piece bright, what is gone dark, a notch where
## the next begins (the bar over the fight has the same)
func _bar(i: int) -> Control:
	var L: Array = pg.lines; var hi: float = L[i]; var lo: float = L[i + 1]; var bar := Control.new(); bar.custom_minimum_size.y = 8.0; bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func() -> void:
		var s := bar.size; bar.draw_rect(Rect2(Vector2.ZERO, s), Color(Ui.NIGHT, 0.9)); bar.draw_rect(Rect2(0.0, 0.0, s.x * lo, s.y), Color(Ui.ALARM, 0.3)); bar.draw_rect(Rect2(s.x * lo, 0.0, s.x * (hi - lo), s.y), Ui.ALARM)
		for k in range(1, L.size() - 1): bar.draw_rect(Rect2(s.x * float(L[k]) - 1.0, 0.0, 2.0, s.y), Ui.NIGHT)
		bar.draw_rect(Rect2(Vector2.ZERO, s), Color(Ui.ALARM, 0.55), false, 1.0))
	return bar
## a phase's name, with its number before it (but where the page has no word for them: by its name alone)
func _names(i: int, size: int) -> HFlowContainer:
	var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 8); f.add_theme_constant_override("v_separation", 0); var word := str(pg.get("word", "단계"))
	for nm: String in [("%d" % (i + 1)) + word if word != "" else "", str(pg.phases[i])]: if nm != "": f.add_child(ui.lbl(nm, ui.f_title, size, Ui.INK))
	return f
## ...and which piece of his health it is
func _much(i: int, short: bool) -> Label:
	var l := ui.lbl(("" if short else "체력 ") + "%d~%d%%" % [roundi(float(pg.lines[i]) * 100.0), roundi(float(pg.lines[i + 1]) * 100.0)], ui.f_bold, 12, Color("ffb3a8")); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; return l
## the names over the phases' columns, each with his bar as it is then. again: those along the top, without
func _heads(again: bool) -> PanelContainer:
	var p := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, 0); sb.border_color = Color(Ui.ALARM, 0.55); sb.border_width_bottom = 1
	sb.content_margin_left = 10; sb.content_margin_right = 10; sb.content_margin_top = 2 if again else 4; sb.content_margin_bottom = 3 if again else 6; p.add_theme_stylebox_override("panel", sb)
	var h := ui.hbox(12); p.add_child(h)
	if not narrow: var gap := Control.new(); h.add_child(_wide(gap, lab))
	for i in (pg.phases as Array).size():
		var v := ui.vbox(3); h.add_child(v)
		if not again: v.add_child(_bar(i))
		var f := _names(i, 14 if again else (15 if low or narrow else 19)); v.add_child(f); (v if narrow else f).add_child(_much(i, low or narrow or again))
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
		if not is_instance_valid(p) or not pin.visible or table == null or not table.is_ancestor_of(p): return
		var under := float(sc.scroll_vertical) + pin.size.y - (table.position.y + p.position.y)
		if under > 0.0: sc.scroll_vertical -= ceili(under)
	clear.call_deferred()

# ---- his blows ----
func _blows() -> void:
	var parts := (pg.blows as Array).any(func(b: Array) -> bool: return b.size() < 7); var word := str(pg.get("each", pg.get("word", "단계")))
	_title("공격과 피하는 법", "" if not pg.has("phases") else (word + "마다 다릅니다" if parts else "어느 %s에서나 같습니다" % word)); var t := ui.vbox(0); list.add_child(t)
	var from := 176.0 if lab > 180.0 else 146.0; var harm := 236.0 if lab > 180.0 else 150.0
	if not narrow:
		var p := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, 0); sb.border_color = Color(Ui.STEEL, 0.6); sb.border_width_bottom = 1; sb.content_margin_left = 10; sb.content_margin_right = 10; sb.content_margin_bottom = 3; p.add_theme_stylebox_override("panel", sb); t.add_child(p)
		var h := ui.hbox(12); p.add_child(h); h.add_child(_wide(ui.lbl("공격", ui.f_body, 12, Ui.STEEL), lab)); h.add_child(_wide(ui.lbl("거리", ui.f_body, 12, Ui.STEEL), from)); h.add_child(_wide(ui.lbl("피해", ui.f_body, 12, Ui.STEEL), harm)); h.add_child(ui.lbl("피하는 법", ui.f_body, 12, Ui.STEEL, true))
	var i := -1
	for b: Array in pg.blows:
		i += 1
		if b.size() < 7: i = -1; _part(t, b, from); continue
		var way := _say(str(b[6]), ui.f_body, 13); way.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if narrow:
			var v := ui.vbox(1); v.add_child(_pair(str(b[0]), str(b[1]), true)); var h := ui.hbox(12); v.add_child(h); h.add_child(_pair(_cost(str(b[4])), str(b[5]), false, 0.0, null, 13)); h.add_child(_pair(str(b[2]), str(b[3]), false, 0.0, ui.f_body, 13)); v.add_child(way); _row(t, i, v)
		else:
			var h := ui.hbox(12); h.add_child(_wide(_pair(str(b[0]), str(b[1]), false), lab)); h.add_child(_wide(_pair(str(b[2]), str(b[3]), false, 0.0, ui.f_body, 13), from)); h.add_child(_wide(_pair(str(b[4]), str(b[5]), false), harm)); h.add_child(way); _row(t, i, h)

## what it costs, where no heading over it says that it is what it costs: a number is of your health ("하나에 40"); what is none says it itself ("즉사", "2초 기절", "졸개 7마리")
static func _cost(s: String) -> String: return "피해 " + s if s.right(1).is_valid_int() else s

## the heading of those blows that one phase alone has: its name, its piece of his bar, how he goes about it
func _part(into: Control, b: Array, from: float) -> void:
	var k := int(b[0]); var p := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(Ui.ALARM, 0.09); sb.border_color = Color(Ui.ALARM, 0.55); sb.border_width_bottom = 1
	sb.content_margin_left = 10; sb.content_margin_right = 10; sb.content_margin_top = 4 if low else 6; sb.content_margin_bottom = 4 if low else 6; p.add_theme_stylebox_override("panel", sb)
	if k > 0: var gap := Control.new(); gap.custom_minimum_size.y = 6.0 if low else 10.0; gap.mouse_filter = Control.MOUSE_FILTER_IGNORE; into.add_child(gap)
	var names := _names(k, 15 if low or narrow else 17); var about := _say(str(b[1]), ui.f_body, 13); about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if narrow: var v := ui.vbox(3); names.add_child(_much(k, false)); v.add_child(names); v.add_child(_bar(k)); v.add_child(about); p.add_child(v)
	else: var h := ui.hbox(12); var v := ui.vbox(2); names.size_flags_vertical = Control.SIZE_SHRINK_CENTER; v.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(_wide(names, lab)); v.add_child(_bar(k)); v.add_child(_much(k, false)); h.add_child(_wide(v, from)); h.add_child(about); p.add_child(h)
	ui._rec_focus(p); into.add_child(p); rows.push_back(p)

# ---- what else ----
func _notes() -> void:
	_title("알아 둘 것"); var t := ui.vbox(0); list.add_child(t)
	for i in (pg.notes as Array).size():
		var q: Array = pg.notes[i]; var a := _say(str(q[0]), ui.f_bold, 13, Ui.INK); var b := _say(str(q[1]), ui.f_body, 13); var box: BoxContainer = ui.vbox(1) if narrow else ui.hbox(12)
		box.add_child(a if narrow else _wide(a, lab)); box.add_child(b); _row(t, i, box)
