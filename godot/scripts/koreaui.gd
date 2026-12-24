class_name KoreaUi
extends RefCounted
## Stage 8's screen ((다음 버전), the owner's): the roster of the two hundred who lead the war's units (Soldiers), a hundred a side,
## hung on the menus (Ui) by a few lines there. The names on the left, and of the one picked who they are and their story on the
## right (on a screen held upright under them). Only the picked one's story is ever drawn. It opens from
##   the main menu     beside stage 8's name (menu_row)
##   the briefing      over the map's legend (brief_row)
##   the pause         under the war's line (pause_row)
##   the war           T, a pad's D-pad left (Main.open_roster): on whoever leads the unit in the middle of the picture, the war
##                     paused under it, and closing it goes back to the war
## In a war the names of those whose unit is gone are grey.

const KEY := "roster"
const W := 1040.0        # the window at its widest
const CELL := 74.0       # a name's least width
const STEP := 60         # how far a press of the arrows moves the story

var ui: Ui
var at := 0                     # the soldier shown (their place in Soldiers.of(side))
var side := 0                   # whose: 0 the South's, 1 the North's
var root: Control; var cols: BoxContainer; var list: ScrollContainer; var names: GridContainer; var btns: Array[Button] = []
var side_b: Button; var pane: PanelContainer; var page: ScrollContainer; var card: VBoxContainer
var menu_b: Button; var brief_box: VBoxContainer; var brief_l: Label
var _lit := -1                  # the name drawn as picked
var _gone := {}                 # who is out of the fight as the screen opened, by name

func _init(u: Ui) -> void: ui = u

# ---------------- the screen ----------------
func build() -> void:
	var s := ui.sheet(KEY, "한반도 전쟁 · 지휘관 명부", "스테이지 8", W); root = s[0]; var body: VBoxContainer = s[1]
	(body.get_parent() as ScrollContainer).vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; body.size_flags_vertical = Control.SIZE_EXPAND_FILL   # (the names and the story each scroll on their own, the window does not)
	cols = BoxContainer.new(); cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cols.size_flags_vertical = Control.SIZE_EXPAND_FILL; cols.add_theme_constant_override("separation", 12); body.add_child(cols)
	list = _scroller(); list.follow_focus = true; cols.add_child(list)
	names = GridContainer.new(); names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in ["h_separation", "v_separation"]: names.add_theme_constant_override(k, 6)
	var room := MarginContainer.new(); room.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # (a name lifts under the mouse with its edge whole, as Ui.SHEET_ROOM)
	for k in ["left", "right", "top", "bottom"]: room.add_theme_constant_override("margin_" + k, 3)
	list.add_child(room); room.add_child(names)
	pane = PanelContainer.new(); pane.add_theme_stylebox_override("panel", ui._box(Color(Ui.INK, 0.04), Ui.LINE, 1, 12)); pane.size_flags_horizontal = Control.SIZE_EXPAND_FILL; pane.size_flags_vertical = Control.SIZE_EXPAND_FILL; cols.add_child(pane)
	page = _scroller(); pane.add_child(page); card = ui.vbox(8); page.add_child(card)
	# (the arrows, or a pad: the story takes the focus and they scroll it; at either end they go on to the next thing)
	pane.focus_mode = Control.FOCUS_ALL; pane.gui_input.connect(_page_key)
	pane.focus_entered.connect(pane.queue_redraw); pane.focus_exited.connect(pane.queue_redraw)
	pane.draw.connect(func() -> void: if pane.has_focus() and ui.title_keyed: pane.draw_rect(Rect2(Vector2.ZERO, pane.size).grow(-1.0), Ui.SODIUM, false, 2.0))
	var shut := ui.btn("닫기", "ghost", close); var prev := ui.btn("이전", "ghost", step.bind(-1)); var next := ui.btn("다음", "ghost", step.bind(1))
	side_b = ui.btn("북한군 보기", "ghost", other)
	for i in 4: s[2].add_child([shut, side_b, prev, next][i]); s[2].move_child([shut, side_b, prev, next][i], i)
	(s[3] as Control).visible = false

func _scroller() -> ScrollContainer:
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = int(Ui.TOUCH_SLOP)
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; return sc

## up, on a soldier (-1: the one looked at last)
func open(i := -1) -> void:
	if i >= 0: at = i
	ui.open_sub(KEY)

func render() -> void:
	if root == null: return
	var all := Soldiers.of(side); at = clampi(at, 0, all.size() - 1); side_b.text = "국군 보기" if side else "북한군 보기"
	for i in btns.size(): btns[i].text = str(all[i].name)
	if btns.is_empty():
		for i in all.size():
			var b := ui.btn(str(all[i].name), "ghost", pick.bind(i)); b.custom_minimum_size = Vector2(CELL, 44); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.set_meta("soldier", i); names.add_child(b); btns.push_back(b); ui._seg_look(b, false)
	_gone = _out(); _lit = -1
	(root.get_meta("code") as Label).text = "%s · 남은 부대 %d / %d" % [War.SIDE[side], all.size() - _gone.size(), all.size()] if _fighting() else War.SIDE[side] + " 100명"
	for i in btns.size(): _look(i)
	_show(); layout(); _to_name()

## the other side's hundred
func other() -> void: side = 1 - side; at = 0; render()
func pick(i: int) -> void:
	if i == at and _lit == i: return
	at = i; _show()
## the one before or after, round the end
func step(by: int) -> void:
	at = posmod(at + by, btns.size()); _show(); _to_name()

## a name as it stands: picked, or grey for one who is out
func _look(i: int) -> void:
	var b := btns[i]; var on := i == at; ui._seg_look(b, on)
	for st in ["normal", "hover", "pressed"]: var sb := b.get_theme_stylebox(st); sb.content_margin_left = 4; sb.content_margin_right = 4
	if on: b.set_meta("first", true)   # (the focus the screen gives as it opens)
	else:
		b.remove_meta("first")
		if _gone.has(b.text): for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(c, Ui.STEEL)

func _show() -> void:
	if btns.is_empty(): return
	at = clampi(at, 0, btns.size() - 1)
	if _lit >= 0 and _lit != at: _look(_lit)
	_lit = at; _look(at)
	var who: Dictionary = Soldiers.of(side)[at]; var low := ui.size.y < 520.0; ui.clear(card); page.scroll_vertical = 0
	var head := ui._flow(); head.alignment = FlowContainer.ALIGNMENT_BEGIN; head.add_theme_constant_override("h_separation", 10); card.add_child(head)
	head.add_child(ui.lbl(str(who.name), ui.f_title, 24 if low else 32, Ui.INK))
	var job := ui.lbl("%s · %s" % [who.rank, who.job], ui.f_bold, 14, Ui.INK); job.size_flags_vertical = Control.SIZE_SHRINK_CENTER; head.add_child(job)
	if _gone.has(str(who.name)): var out := ui.lbl("부대 전멸", ui.f_bold, 14, Ui.ALARM); out.size_flags_vertical = Control.SIZE_SHRINK_CENTER; head.add_child(out)
	card.add_child(ui.lbl("%s · %s · %d세 · 고향 %s%s" % [War.SIDE[side], "여" if who.sex == "f" else "남", who.age, who.city, " · " + str(who.mbti) if who.has("mbti") else ""], ui.f_body, 13, Ui.STEEL, true))
	card.add_child(ui.lbl(str(who.story), ui.f_body, 14 if low else 16, Ui.INK, true))

## the picked name scrolled into sight, once the list has its size
func _to_name() -> void:
	if not ui.is_inside_tree(): return
	ui.get_tree().process_frame.connect(func() -> void:
		if is_instance_valid(list) and list.is_visible_in_tree() and at < btns.size(): list.ensure_control_visible(btns[at]), CONNECT_ONE_SHOT)

func _page_key(e: InputEvent) -> void:
	var by := int(e.is_action_pressed("ui_down", true)) - int(e.is_action_pressed("ui_up", true))
	if by == 0: return
	var was := page.scroll_vertical; page.scroll_vertical += by * STEP
	if page.scroll_vertical != was: pane.accept_event()

## names beside the story; on a screen held upright over it
func layout() -> void:
	if cols == null: return
	var s := ui.size; var hole := 2.0 * maxf(float(ui.safe[0]), float(ui.safe[2])); var w := minf(W, s.x - 16.0 - hole); (root.get_meta("panel") as Control).set_meta("max_w", w)   # (clear of a camera hole on either side)
	var two := s.x >= 640.0; cols.vertical = not two; var n := (4 if s.x >= 1000.0 else 3) if two else maxi(3, int((w - 50.0) / (CELL + 6.0)))
	names.columns = n; list.custom_minimum_size.x = n * (CELL + 6.0) + 16.0 if two else 0.0
	list.size_flags_horizontal = Control.SIZE_FILL if two else Control.SIZE_EXPAND_FILL; list.size_flags_stretch_ratio = 1.0 if two else 0.7
	ui._size_panel(root)

## shut: back to the screen it was opened from, or from the fight itself back to the fight
func close() -> void:
	if from_fight(): ui.do_resume.call()
	else: ui.close_sub()
func from_fight() -> bool: return ui.cur == KEY and ui.back_stack.is_empty() and _fighting()

# ---------------- the fight ----------------
func war() -> War: return ui.game.world.korea.war if ui.in_stage and ui.game != null and ui.game.world.korea != null else null
func _fighting() -> bool: return war() != null
## the names of those whose unit is gone
func _out() -> Dictionary:
	var out := {}; var men := Soldiers.of(side)
	if _fighting(): for u in war().units: if not u.alive and u.side == side and u.who < men.size(): out[men[u.who].name] = true
	return out

# ---------------- where the other screens open it ----------------
## the main menu: a button beside the stage's name, there with stage 8 picked (menu_show)
func menu_row(name_: Label) -> void:
	var v := name_.get_parent(); var i := name_.get_index(); var h := ui.hbox(8); v.add_child(h); v.move_child(h, i); name_.reparent(h, false); name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_b = ui.btn("지휘관 명부", "small", open); menu_b.visible = false; h.add_child(menu_b)
func menu_show(stage: int) -> void: menu_b.visible = stage == Store.ST_KOREA

## the briefing: the button, and how to look somebody up in the fight
func brief_row(into: Container) -> void:
	brief_box = ui.vbox(6); into.add_child(brief_box)
	var b := ui.btn("지휘관 명부 · 200명의 이야기", "ghost", open); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; brief_box.add_child(b)
	brief_l = ui.lbl("", ui.f_body, 12, Ui.STEEL, true); brief_box.add_child(brief_l)
func brief_show(stage: int) -> void: brief_box.visible = stage == Store.ST_KOREA; brief_l.text = how()
func how() -> String:
	if ui.is_touch: return "부대마다 이름이 있는 지휘관이 이끕니다 · 싸우는 중에는 메뉴에서 볼 수 있습니다"
	return "부대마다 이름이 있는 지휘관이 이끕니다 · 싸우는 중에 %s 누르면 화면 가운데 부대의 지휘관이 나옵니다" % (Pad.label(JOY_BUTTON_DPAD_LEFT, ui.pad_ps) + "을" if ui.pad else "T 키를")

func pause_row(into: Container) -> void:
	if not _fighting(): return
	var b := ui.btn("지휘관 명부", "ghost", open); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; b.set_meta("roster", true); into.add_child(b)
