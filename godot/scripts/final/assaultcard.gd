class_name AssaultCard
extends VBoxContainer
## 최종장2's five goals in 출동 준비 ((다음 버전)): one after the other, those reached in a run before ticked; and where the next run begins: from the
## very start, or from the goal the last one had got to (Assault.blank: with the time and the coins it had taken, so that a record stays
## a record). What cannot be picked is said and shaken, as everywhere.

var ui: Ui; var row: HBoxContainer; var note: Label; var cells: Array[Button] = []; var _no := ""

func _init(u: Ui) -> void:
	ui = u; add_theme_constant_override("separation", 8); size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(ui.lbl("다섯 목표 · 시작할 곳", ui.f_bold, 14, Ui.INK)); row = ui.hbox(6); row.size_flags_horizontal = Control.SIZE_EXPAND_FILL; add_child(row)
	for i in Assault.GOALS.size():
		var b := ui._pack(Vector2(44, 58), _paint.bind(i), _pick.bind(i)); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.tooltip_text = str(Assault.GOALS[i].name) + " · " + str(Assault.GOALS[i].do); row.add_child(b); cells.push_back(b)
	note = ui.lbl("", ui.f_body, 13, Ui.INK, true); add_child(note)

static func may(i: int) -> bool: return i == 0 or i == int(Store.save.asl.at) or bool(Store.settings.dev)
func render() -> void:
	note.text = _no if _no != "" else say(); note.add_theme_color_override("font_color", Ui.ALARM if _no != "" else Ui.INK)
	for b in cells: b.queue_redraw()
static func say() -> String:
	var q: Dictionary = Store.save.asl; var k := Assault.from
	if int(q.at) == 0 and k == 0: return "목표를 하나 이룰 때마다 그때까지 번 돈은 내 것이 되고, 쓰러져도 그 목표부터 다시 시작할 수 있습니다"
	if k == 0: return "처음부터 다시 합니다 · 시간도 처음부터 재고, 이미 받은 목표의 돈은 다시 주지 않습니다"
	return "%s부터 이어서 합니다 · 지금까지 %s%s" % [Assault.GOALS[k].name, Store.fmt_time(float(q.time)), " · 코인 %d개" % int(q.coins) if int(q.coins) > 0 else ""]

func _pick(i: int) -> void:
	if not may(i): _no = "처음이나 마지막에 도착한 목표부터 시작할 수 있습니다"; ui.shake(cells[i]); render(); return
	_no = ""; if i != Assault.from: Assault.from = i; Snd.play("ui_tab"); ui.br_map.queue_redraw()
	render()

func _paint(b: Button, i: int) -> void:
	var r := Rect2(Vector2.ZERO, b.size); var got := i < int(Store.save.asl.at); var on := i == Assault.from; var can := may(i); var hot := can and (b.is_hovered() or b.has_focus())
	b.draw_rect(r, Color(Ui.NIGHT, 0.75).lerp(Ui.SODIUM, 0.16 if on else (0.07 if hot else 0.0))); b.draw_rect(r.grow(-1.0) if on else r, Ui.SODIUM if on else (Color(Ui.INK, 0.55) if can else Ui.LINE), false, 2.0 if on else 1.0)
	var c := Vector2(r.size.x / 2.0, 20.0); var col := Ui.VITAL if got and not on else (Ui.SODIUM if on else (Ui.INK if can else Ui.STEEL)); AssaultHud._lozenge(b, c, 11.0, col)
	if got and not on: b.draw_polyline(PackedVector2Array([c + Vector2(-4, 0), c + Vector2(-1, 3), c + Vector2(4, -3)]), Ui.NIGHT, 2.0)
	else: b.draw_string(ui.f_bold, Vector2(0, c.y + 4.5), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, Ui.NIGHT)
	b.draw_string(ui.f_body, Vector2(2, r.size.y - 9.0), ui._cut(str(Assault.GOALS[i].short), ui.f_body, 11, r.size.x - 4.0), HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 4.0, 11, Ui.INK if on or got else (Color(Ui.INK, 0.85) if can else Ui.STEEL))
