class_name Choice
extends Control
## A choice put to you ((다음 버전), the owner's: the last chapter is to end in more than one way, by what you choose): a question
## and its two to four answers, low in the middle of the screen, what it is about still in sight over them. Any stage asks with
##   main.ask_choice({"title": "…", "text": "…", "of": ["…", "…"], "advice": 1, "why": "…", "key": "…"}, func(i: int) -> void: …)
## where i is the answer taken, counted from 0. An answer is a line, or [a line, a smaller one under it]. The fight holds still for as
## long as it is asked (a film goes on behind it: main's state "choice"). "advice" is the answer the giant's wife would give, and "why"
## what she says to it: only who lets her guide them sees either (Guide.on). `made` keeps what was answered to each "key" until the
## game is closed; what is to last longer the stage writes down itself. A mouse, a finger, 1 to 4, the arrows and Enter, a pad's
## D-pad and A; Esc answers nothing.

const LOW := 480.0                 # (a screen no higher than this, a phone's: all of it a little closer)
const GUARD := 0.6                 # (s: a press meant for what was on before, a film skipped or a shot, answers nothing)
const BRASS := Color("e2b65c"); const PALE := Color("f6e3b4")
static var made := {}

var ui: Ui
var q := {}; var done := Callable()
var age := 0.0
var panel: PanelContainer; var bs: Array[Button] = []
var _at := Vector2.ZERO

static func make(u: Ui) -> Choice:
	var c := Choice.new(); c.name = "Choice"; c.ui = u; c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.visible = false; u.get_parent().add_child(c); return c

func on() -> bool: return visible
func open(what: Dictionary, then: Callable) -> void:
	shut(); q = what; done = then; age = 0.0; bs.clear(); visible = true
	panel = PanelContainer.new(); panel.add_theme_stylebox_override("panel", _plate()); panel.mouse_filter = Control.MOUSE_FILTER_STOP; add_child(panel); var v := ui.vbox(9 if size.y > LOW else 6); panel.add_child(v)
	var t := ui.lbl(str(q.get("title", "")), ui.f_title, 27 if size.y > LOW else 21, Ui.INK, true); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	if str(q.get("text", "")) != "": var s := ui.lbl(str(q.text), ui.f_body, 14, Color(PALE, 0.92), true); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(s)
	var told: bool = q.has("advice") and Guide.on()
	if told and str(q.get("why", "")) != "": v.add_child(_hers(str(q.why)))
	var of: Array = q.get("of", []); var row := GridContainer.new(); row.name = "Answers"; for gap: String in ["h_separation", "v_separation"]: row.add_theme_constant_override(gap, 12 if size.y > LOW else 9)
	v.add_child(row)
	for i in of.size(): row.add_child(_answer(i, of[i], told and int(q.advice) == i))
	modulate.a = 0.0; layout(); layout.call_deferred(); Snd.play("guide_ask", 0.8, null, true)
	if not bs.is_empty() and (not ui.is_touch or ui.pad or ui.key_mode): ui._focus_box.call_deferred(bs[0])
## a way out of it with no answer given (the menu, from the middle of it)
func shut() -> void:
	visible = false; done = Callable(); q = {}; bs.clear()
	if panel != null: remove_child(panel); panel.queue_free(); panel = null

func take(i: int) -> void:
	if not visible or age < GUARD or i < 0 or i >= bs.size(): return
	var then := done
	if str(q.get("key", "")) != "": made[str(q.key)] = i
	shut()
	if then.is_valid(): then.call(i)
func key(code: int) -> void: take(maxi([KEY_1, KEY_2, KEY_3, KEY_4].find(code), [KEY_KP_1, KEY_KP_2, KEY_KP_3, KEY_KP_4].find(code)))

func _process(dt: float) -> void:
	if not visible: return
	age += dt; modulate.a = 1.0 if ui.calm else clampf(age / 0.22, 0.0, 1.0)
	if size != _at: layout()

# ---------------- how it looks ----------------
func _plate() -> StyleBoxFlat:
	var b := ui._box(Color(0.045, 0.062, 0.098, 0.90), Color(BRASS, 0.75), 1, 18); b.set_corner_radius_all(14); b.border_width_top = 2; b.shadow_color = Color(0, 0, 0, 0.45); b.shadow_size = 14; b.corner_detail = 6; return b
func _answer(i: int, a: Variant, hers: bool) -> Button:
	var line := str(a[0]) if a is Array else str(a); var less := str(a[1]) if a is Array and a.size() > 1 else ""; var keys: bool = not ui.is_touch and not ui.pad
	var b := ui.btn(line + ("  [%d]" % (i + 1) if keys else ""), "ghost"); b.custom_minimum_size = Vector2(0, (54.0 if less == "" else 66.0) - (0.0 if size.y > LOW else 8.0)); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", 18); b.set_meta("answer", i); b.pressed.connect(func() -> void: take(i))
	for st: String in ["normal", "hover", "pressed"]:
		var sb := (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat; sb.set_corner_radius_all(9); sb.bg_color = Color(0.10, 0.13, 0.19, 0.92) if st == "normal" else Color(0.20, 0.19, 0.17, 0.97); sb.border_color = Color(BRASS, (0.95 if hers else 0.45) if st == "normal" else 1.0); sb.set_border_width_all(2 if hers or st != "normal" else 1); sb.content_margin_bottom = 8.0 if less == "" else 26.0; b.add_theme_stylebox_override(st, sb)
	var fo := (b.get_theme_stylebox("focus") as StyleBoxFlat).duplicate() as StyleBoxFlat; fo.set_corner_radius_all(11); fo.border_color = PALE; b.add_theme_stylebox_override("focus", fo)
	if less != "" or hers:
		b.draw.connect(func() -> void:
			var w := b.size.x
			if less != "": b.draw_string(ui.f_body, Vector2(8, b.size.y - 12), less, HORIZONTAL_ALIGNMENT_CENTER, w - 16, 12, Color(Ui.STEEL, 0.95))
			if hers:   # (a little brass tab on its upper edge: hers)
				var s := "부인의 추천"; var tw := ui.f_bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 16.0; var r := Rect2(w - tw - 10.0, -9.0, tw, 18.0); var sb := StyleBoxFlat.new(); sb.bg_color = BRASS; sb.set_corner_radius_all(9); b.draw_style_box(sb, r); b.draw_string(ui.f_bold, r.position + Vector2(8, 13), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("241703")))
	bs.push_back(b); return b
## what she says to it: her face in its ring, and the line
func _hers(why: String) -> Control:
	var h := ui.hbox(10); h.alignment = BoxContainer.ALIGNMENT_CENTER; var f := Control.new(); f.custom_minimum_size = Vector2(46, 46); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; f.draw.connect(func() -> void: GuideUi.face(f, Vector2(23, 23), 21.0)); h.add_child(f)
	var l := ui.lbl(why, ui.f_bold, 15, PALE, true); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(l); return h

func layout() -> void:
	if panel == null: return
	_at = size; var w := minf(660.0 if size.y > LOW else 720.0, size.x - 24.0); var row := panel.find_child("Answers", true, false) as GridContainer
	if row != null:   # (all beside one another where each has the room for its words, else two and two, else one under another)
		var need := 0.0; var n := bs.size(); row.columns = 1
		for b in bs: need = maxf(need, ui.f_bold.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 44.0)
		for c: int in [n, 2]: if c <= n and need * c + 12.0 * (c - 1) <= w - 36.0: row.columns = maxi(c, 1); break
	panel.size = Vector2(w, 0); panel.reset_size(); var h := panel.get_combined_minimum_size().y; panel.size = Vector2(w, h); panel.position = Vector2((size.x - w) * 0.5, size.y - h - maxf(12.0, size.y * 0.045))
