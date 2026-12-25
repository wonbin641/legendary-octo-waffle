class_name BatteryCard
extends VBoxContainer
## 최종장1's guns in 출동 준비 ((다음 버전), the owner's: "최종장1에서 돈 주고 발칸 몇대 옆에 살수있게해. … 군인 고용할수 있게해"): the five
## places of the ridge side by side as they stand there, which of them has a gun and which of those a man; under them what is to be bought
## and a line on what it is good for. What cannot be bought is said and shaken, as everywhere. Battery keeps the count and the prices.

var ui: Ui; var strip: Control; var gun_b: Button; var man_b: Button; var note: Label; var bag: Label
var _new := -1; var _pop := 0.0; var _no := ""

func _init(u: Ui) -> void:
	ui = u; add_theme_constant_override("separation", 8); size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var head := ui.hbox(); add_child(head); var t := ui.lbl("발칸 진지", ui.f_bold, 14, Ui.INK); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(t); bag = ui.lbl("", ui.f_mono, 12, Ui.STEEL); head.add_child(bag)
	strip = Control.new(); strip.custom_minimum_size = Vector2(0, 76); strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL; strip.draw.connect(_paint); add_child(strip)
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 8); add_child(row)
	gun_b = ui.btn("", "small", _buy.bind("gun")); man_b = ui.btn("", "small", _buy.bind("man"))
	for b: Button in [gun_b, man_b]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(b)
	note = ui.lbl("", ui.f_body, 13, Ui.INK, true); add_child(note)

## as things stand
func render() -> void:
	bag.text = "가방 " + Store.won(Store.save.money); var free := bool(Store.settings.dev)
	gun_b.text = "발칸 사기 · " + ("개발자 모드" if free else Store.won(Battery.GUN)); man_b.text = "군인 고용 · " + ("개발자 모드" if free else Store.won(Battery.MAN))
	for q: Array in [[gun_b, "gun"], [man_b, "man"]]: (q[0] as Button).modulate.a = 1.0 if Battery.why_not(q[1]) == "" else 0.62
	strip.custom_minimum_size.y = 76.0 if ui.size.y >= 360.0 or ui.size.y < 1.0 else 56.0      # (on the lowest phones the two buttons come above the fold)
	note.text = _no if _no != "" else say(); note.add_theme_color_override("font_color", Ui.ALARM if _no != "" else Ui.INK); strip.queue_redraw()
## the one line that fits what you have
static func say() -> String:
	var n := Battery.guns().size(); var idle := Battery.idle()
	if n == 0: return "새 탄띠를 거는 데 1분이 걸립니다 · 발칸을 더 사 두면 그동안 옆 발칸으로 옮겨 앉을 수 있습니다"
	if idle == n: return "군인이 없는 발칸 %d대는 혼자 서 있습니다 · 옮겨 앉거나 군인을 고용하세요" % idle
	if idle > 0: return "군인 %d명이 함께 쏩니다 · 군인이 없는 발칸 %d대는 혼자 서 있습니다" % [n - idle, idle]
	return "발칸 %d대에 군인이 모두 앉았습니다 · 자리를 바꾸고 싶으면 그 발칸에 앉으세요" % n

func _buy(what: String) -> void:
	_no = Battery.why_not(what); if _no != "": ui.shake(gun_b if what == "gun" else man_b); render(); return
	var had: Array = Battery.guns().duplicate(); if Battery.buy(what) == "": return
	_new = Battery.guns().size() - 1 if what == "gun" and Battery.guns().size() > had.size() else Battery.men() - 1      # (the cell that changes: by the order bought in, a man goes to the first gun that has none)
	if ui.game != null and ui.game.world != null and ui.game.world.airbase != null: ui.game.world.airbase.raid.seat.bought()
	render(); ui.br_map.queue_redraw()
	if ui.calm or not is_inside_tree(): _pop = 0.0; return
	_pop = 1.0; create_tween().tween_method(func(v: float) -> void: _pop = v; strip.queue_redraw(), 1.0, 0.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

## the places from left to right, as they stand on the ridge
static func order() -> Array:
	var o: Array = range(AirbaseArt.PLACES.size()); o.sort_custom(func(a: int, b: int) -> bool: return AirbaseArt.PLACES[a] < AirbaseArt.PLACES[b]); return o
## which of the guns bought have a man: as Flak.reset puts them there, place by place
static func manned() -> Array:
	var o: Array = Battery.guns().duplicate(); o.sort(); return o.slice(0, Battery.men())
func _paint() -> void:
	var o := order(); var n := o.size(); var gap := 6.0; var w := (strip.size.x - gap * (n - 1)) / n; var h := strip.size.y; var own := Battery.guns(); var men := manned(); var fresh: int = -1
	if _pop > 0.0 and _new >= 0: fresh = int(own[_new]) if _new < own.size() else -1
	for k in n:
		var i: int = o[k]; var r := Rect2(k * (w + gap), 0, w, h); var mine := i == 0; var has: bool = mine or own.has(i); var man: bool = men.has(i); var up := _pop if i == fresh else 0.0
		strip.draw_rect(r, Color(Ui.NIGHT, 0.75).lerp(Ui.SODIUM, up * 0.45)); strip.draw_rect(r, Color(Ui.INK, 0.55) if has else Ui.LINE, false, 1.0)
		var c := r.get_center() + Vector2(0, -6); var s := minf(minf(1.0, w / 74.0), h / 76.0) * (1.0 + 0.25 * sin(up * PI))
		if has: gun(strip, c, s, Ui.INK if mine or man else Ui.STEEL)
		else: hump(strip, c, s, Color(Ui.STEEL, 0.5))
		strip.draw_string(ui.f_bold, r.position + Vector2(6, 15), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Ui.INK if has else Ui.STEEL)
		if man: FinalHud.little_man(strip, Vector2(r.end.x - 13.0, r.position.y + 5.0))
		var tx := "내 자리" if mine else ("군인" if man else ("노는 중" if has else "빈자리")); strip.draw_string(ui.f_body, Vector2(r.position.x, r.end.y - 7.0), tx, HORIZONTAL_ALIGNMENT_CENTER, w, 12 if w >= 56.0 else 11, Ui.INK if mine or man else Ui.STEEL)
## a Vulcan from the side in a few strokes; and one under its tarpaulin
static func gun(ci: CanvasItem, c: Vector2, s: float, k: Color) -> void:
	var p := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	ci.draw_line(p.call(-15, 15), p.call(13, 15), k, 2.5 * s); ci.draw_line(p.call(-9, 15), p.call(-3, 4), k, 2.5 * s); ci.draw_line(p.call(7, 15), p.call(0, 4), k, 2.5 * s); ci.draw_circle(p.call(-8, 1), 6.0 * s, k)
	ci.draw_line(p.call(-5, 2), p.call(22, -14), k, 5.0 * s); ci.draw_line(p.call(6, -8.5), p.call(9, -2), Color(Ui.NIGHT, 0.7), 1.4 * s); ci.draw_line(p.call(15, -13.5), p.call(18, -7.5), Color(Ui.NIGHT, 0.7), 1.4 * s)
static func hump(ci: CanvasItem, c: Vector2, s: float, k: Color) -> void:
	var pts := PackedVector2Array(); for q: Vector2 in [Vector2(-20, 15), Vector2(-15, 4), Vector2(-8, -4), Vector2(-1, -7), Vector2(9, -4), Vector2(16, 3), Vector2(20, 15)]: pts.push_back(c + q * s)
	ci.draw_colored_polygon(pts, Color(k, k.a * 0.45)); ci.draw_polyline(pts, k, 1.4 * s); ci.draw_line(c + Vector2(-20, 15) * s, c + Vector2(20, 15) * s, k, 1.4 * s); ci.draw_line(c + Vector2(-1, -7) * s, c + Vector2(-4, 14) * s, Color(k, k.a * 0.7), 1.0 * s); ci.draw_line(c + Vector2(8, -4) * s, c + Vector2(10, 14) * s, Color(k, k.a * 0.7), 1.0 * s)
