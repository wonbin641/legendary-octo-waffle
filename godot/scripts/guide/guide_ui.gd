class_name GuideUi
extends Control
## What you see of the giant's wife as she speaks in your ear (Guide): low in the middle a small dark plate, her face in a ring of brass,
## her name and her line, clear of the battery, the tray and a touch screen's buttons; and round what she means a ring of brass with how
## far off it is, or toward the edge an arrow, when it lies out of your sight. Main makes it with the HUD, in it and out of sight with it.

const BRASS := Color("e2b65c"); const PALE := Color("fff6e2"); const HOT := Color("ffc266"); const DARK := Color("0f1d24")
const NAME := "거인의 부인"
const SYLLABLE := 0.115             # how long her mouth takes for one (s)
const FADE := Vector2(0.14, 0.30)   # in, out (s)
const ROOM := 240.0                 # it lies where there is so much room from side to side at the least: lower down than that, over what leaves it less
static var _tex: Texture2D = null
static var me: GuideUi = null
static var over := false            # an urgent one of hers (or a story's, Guide.tell) lies where that line stands (a small touch screen, in stage 5's rooms): it steps aside so long, and goes on after her (Hud)

var m                               # Main: its game, its camera, its safe edges
var line := {}                      # what is on the plate (Guide.now; and it a moment longer, going out)
var a := 0.0; var t := 0.0
var plate: Control; var ring: Control
var _sig := []; var _rows := []; var _at := Rect2(); var _hint := []

static func make(main) -> GuideUi:
	var u := GuideUi.new(); u.name = "GuideUi"; u.m = main; me = u; u.set_anchors_preset(Control.PRESET_FULL_RECT); u.mouse_filter = Control.MOUSE_FILTER_IGNORE; main.hud.add_child(u)
	u.ring = u._part(u._draw_ring); u.plate = u._part(u._draw_plate); return u
func _part(paint: Callable) -> Control:
	var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.visible = false; c.draw.connect(paint); add_child(c); return c

# ---------------- her face ----------------
## her portrait, round, r across the half of it: mood 0 calm, 1 urgent; look 0 her lips shut, 1 a little open, 2 open, 3 her eyes shut
static func face(ci: CanvasItem, c: Vector2, r: float, mood := 0, look := 0, k := 1.0) -> void:
	if _tex == null: _tex = load("res://art/wife/guide_face.webp")
	ci.draw_circle(c, r + 2.4, Color(0, 0, 0, 0.45 * k), true, -1.0, true); ci.draw_circle(c, r + 1.6, Color(HOT if mood == 1 else BRASS, k), true, -1.0, true); ci.draw_circle(c, r, Color("24424a") * Color(1, 1, 1, k), true, -1.0, true)
	var P := PackedVector2Array(); var U := PackedVector2Array()
	for i in 32: var w := TAU * i / 32.0; var d := Vector2(cos(w), sin(w)); P.push_back(c + d * (r - 0.3)); U.push_back(Vector2((look + 0.5 + d.x * 0.485) / 4.0, (mood + 0.5 + d.y * 0.485) / 2.0))
	ci.draw_colored_polygon(P, Color(1, 1, 1, k), U, _tex)
## how her mouth stands t seconds into a line: a syllable at a time, wide for ㅏ ㅐ ㅓ ㅔ and theirs
static func mouth(text: String, at: float) -> int:
	var i := int(at / SYLLABLE); if at < 0.0 or i >= text.length(): return 0
	var u := text.unicode_at(i); if u < 0xAC00 or u > 0xD7A3: return 0
	@warning_ignore("integer_division") return 2 if ((u - 0xAC00) % 588) / 28 in [0, 1, 2, 3, 4, 5, 9, 10, 14, 15] else 1

# ---------------- where the plate lies ----------------
## on a screen of this size: [the plate, its line in one or two rows, the size of its letters]. avoid: what else lies low there now. It lies
## as low as it can, in the middle, or as near to it as what lies to its left and its right lets it
static func lay(s: Vector2, text: String, font: Font, avoid: Array, low := INF) -> Array:
	var D := clampf(s.y * 0.082, 40.0, 62.0); var h := D + 10.0; var y := minf(minf(s.y * 0.885, low), s.y - 12.0) - h; var fs := clampi(int(s.y * 0.0245), 14, 20); var x0 := 12.0; var x1 := s.x - 12.0; var mid := s.x * 0.5; var best := [y, x0, x1, -1.0]
	while y > s.y * 0.40:
		x0 = 12.0; x1 = s.x - 12.0; var up := INF; var l := -INF; var r := -INF
		for q: Rect2 in avoid:
			if q.size.x <= 0.0 or q.position.y > y + h + 4.0 or q.end.y < y - 4.0: continue
			if q.position.x < mid + 20.0 and q.end.x > mid - 20.0: up = minf(up, q.position.y)   # (right in the middle)
			elif q.get_center().x < mid:
				if q.end.x + 8.0 > x0: x0 = q.end.x + 8.0; l = q.position.y
			elif q.position.x - 8.0 < x1: x1 = q.position.x - 8.0; r = q.position.y
		if up == INF and x1 - x0 > float(best[3]): best = [y, x0, x1, x1 - x0]
		if up == INF and x1 - x0 >= ROOM: break
		y = (up if up < INF else maxf(l, r)) - 6.0 - h
	y = best[0]; x0 = best[1]; x1 = best[2]; var room := x1 - x0 - D - 34.0; var rows: Array = [text]
	while true:
		rows = [text] if _w(font, text, fs) <= room else _halves(text, font, fs); var over := rows.any(func(r: String) -> bool: return _w(font, r, fs) > room)
		if not over or fs <= 12: break
		fs -= 1
	var w := 0.0; for r: String in rows: w = maxf(w, _w(font, r, fs))
	w = minf(maxf(w, 96.0) + D + 34.0, s.x - 16.0); var cx := clampf(mid, x0 + w * 0.5, maxf(x0, x1 - w * 0.5)); cx = clampf(cx, w * 0.5 + 8.0, s.x - w * 0.5 - 8.0); return [Rect2(cx - w * 0.5, y, w, h), rows, fs]
static func _w(font: Font, r: String, fs: int) -> float: return font.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
static func _halves(text: String, font: Font, fs: int) -> Array:   # (broken at the space that leaves its two rows most alike, after a sentence rather)
	var best := [text]; var least := INF
	for i in text.length(): if text[i] == " ": var l := maxf(_w(font, text.substr(0, i), fs), _w(font, text.substr(i + 1), fs)) * (0.82 if text[i - 1] in ".!" else 1.0); if l < least: least = l; best = [text.substr(0, i), text.substr(i + 1)]
	return best
## what lies low on the screen now: the battery, the tray, what you carry, a touch screen's arrows, buttons and pills
func _avoid() -> Array:
	var touch: bool = m.look_mode == "touch"; var out: Array = m.hudd.heat_avoid(size, touch)
	if touch: out.push_back(m._touch_rects().pad)
	if touch: for b: Array in m._touch_buttons().values(): out.push_back(Rect2((b[0] as Vector2) - Vector2.ONE * float(b[1]), Vector2.ONE * float(b[1]) * 2.0))
	return out

## does a line of the game's own stand on the screen? Her calm ones wait till it is gone (Guide._pick)
static func reads() -> bool: return me != null and is_instance_valid(me) and me.m.hudd.hint_t > 0.0
## where the game's own line stands on a touch screen in stage 5's rooms (ToyHud.line)
func _said() -> Rect2:
	var sig := [m.hudd.hint_text, size, m.v3.up_now]
	if _hint.is_empty() or _hint[0] != sig:
		var b := Rect2()
		for r: Array in ToyHud.line_rows(m.hudd.hint_text, size, m.v3.up_now, m._touch_rects().pad, m._touch_buttons()):
			var w := ToyKit.width(r[0], ToyHud.LINE_FS); var q := Rect2(float(r[1]) - w * 0.5, r[2], w, ToyHud.LINE_ROW); b = q if b.size.x <= 0.0 else b.merge(q)
		_hint = [sig, b]
	return _hint[1]

# ---------------- once a frame ----------------
func _process(dt: float) -> void:
	over = false
	var g := Guide.me; var n: Dictionary = g.now if g != null and Guide.on() else {}
	if not n.is_empty(): line = n; t = float(n.t); a = minf(a + dt / FADE.x, 1.0) if not Ui.calm else 1.0
	else: a = maxf(a - dt / FADE.y, 0.0); t += dt
	if a <= 0.0: line = {}
	plate.visible = not line.is_empty(); ring.visible = plate.visible and not n.is_empty() and _mark() != Vector3.INF
	if ring.visible: ring.queue_redraw()
	if not plate.visible: _sig = []; return
	var sig := [line.text, size, snappedf(a, 0.1), look(), m.look_mode]
	if _sig.is_empty() or _sig[0] != sig[0] or _sig[1] != sig[1]:
		var l := lay(size, str(line.text), m.f_bold, _avoid(), Hud.heat_rect(size, m.look_mode == "touch").position.y - 30.0); _at = l[0]; _rows = l[1]; _fs = l[2]
	if m.hudd.hint_t > 0.0 and m.look_mode == "touch" and Store.is_toy(m.game.stage) and _at.grow(3.0).intersects(_said()):
		if line.urgent or float(line.prio) >= Guide.TOLD: over = true
		else:   # (and she is quiet at once)
			if not n.is_empty(): g.unsay()
			line = {}; a = 0.0; _sig = []; plate.visible = false; ring.visible = false; return
	if sig == _sig: return
	_sig = sig; plate.queue_redraw()
var _fs := 16
func look() -> int: return 3 if fmod(t + 1.7, 3.4) < 0.12 else mouth(str(line.text), t - 0.12)

func _draw_plate() -> void:
	if line.is_empty(): return
	var hot: bool = line.urgent; var q := _at; q.position.y += (1.0 - a) * 8.0; var D := q.size.y - 10.0; var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.035, 0.050, 0.075, 0.74 * a); sb.set_corner_radius_all(int(q.size.y * 0.5)); sb.corner_detail = 12; sb.set_border_width_all(2 if hot else 1); sb.border_color = Color(HOT if hot else BRASS, (0.95 if hot else 0.55) * a); sb.anti_aliasing = true
	plate.draw_style_box(sb, q); face(plate, q.position + Vector2(5.0 + D * 0.5, 5.0 + D * 0.5), D * 0.5 - 2.0, 1 if hot else 0, look(), a)
	var x := q.position.x + D + 16.0; var nf := clampi(int(_fs * 0.68), 10, 13); var gap := _fs * 1.22; var tall := nf + 3.0 + gap * _rows.size(); var y := q.position.y + (q.size.y - tall) * 0.5
	if _rows.size() > 1 and q.size.y < tall + 4.0: y = q.position.y + (q.size.y - gap * _rows.size()) * 0.5   # (a low screen's two rows: her name left out)
	else: plate.draw_string(m.f_bold, Vector2(x, y + nf * 0.86), NAME, HORIZONTAL_ALIGNMENT_LEFT, -1, nf, Color(BRASS, a)); y += nf + 3.0
	for i in _rows.size():
		var p := Vector2(x, y + gap * i + _fs * 0.92); plate.draw_string_outline(m.f_bold, p, _rows[i], HORIZONTAL_ALIGNMENT_LEFT, -1, _fs, 4, Color(0, 0, 0, 0.55 * a)); plate.draw_string(m.f_bold, p, _rows[i], HORIZONTAL_ALIGNMENT_LEFT, -1, _fs, Color(PALE, a))

# ---------------- what she means ----------------
func _mark() -> Vector3:
	if line.is_empty(): return Vector3.INF
	var f = line.foe; if f != null: var e: Enemies.Foe = f; return e.pos + Vector3(0, minf(e.H * e.scale * 0.55, 3.0), 0) if e.alive else Vector3.INF
	var at = line.at; if at is Callable: at = (at as Callable).call()
	return at if at is Vector3 else Vector3.INF
func _draw_ring() -> void:
	var at := _mark(); var cam: Camera3D = m.vcam; if at == Vector3.INF or cam == null: return
	var d := at.distance_to(m.player.pos); var v := cam.global_transform.affine_inverse() * at; var c := size * 0.5; var text := "%d m" % roundi(d); var beat := 0.0 if Ui.calm else 0.5 + 0.5 * sin(t * 7.0); var k := clampf(a, 0.0, 1.0)
	var p := cam.unproject_position(at) if v.z < -0.1 else Vector2.INF
	if p.is_finite() and Rect2(Vector2.ZERO, size).grow(-40.0).has_point(p):
		var r := clampf(260.0 / maxf(d, 4.0), 13.0, 26.0) + beat * 3.0
		ring.draw_arc(p, r, 0.0, TAU, 36, Color(0, 0, 0, 0.5 * k), 5.0, true); ring.draw_arc(p, r, 0.0, TAU, 36, Color(BRASS, k), 2.4, true); ring.draw_circle(p, 2.6, Color(PALE, k), true, -1.0, true)
		for i in 4: var u := Vector2.from_angle(PI * 0.25 + PI * 0.5 * i); ring.draw_line(p + u * (r + 3.0), p + u * (r + 9.0), Color(BRASS, k), 2.4, true)
		_words(text, p + (Vector2(0, r + 20.0) if not _at.grow(4.0).has_point(p + Vector2(0, r + 16.0)) else Vector2(0, -r - 9.0)), k)   # (over it, where her plate lies under it)
	else:
		var w := atan2(v.x, -v.z); var o := Vector2(sin(w), -cos(w)); var wide := size.x * 0.155 if m.look_mode == "touch" else minf(size.x * 0.30, 300.0)   # (a touch screen's buttons begin there)
		var q := c + Vector2(o.x * wide, o.y * size.y * 0.27) + o * beat * 4.0; var s := o.orthogonal(); var z := 1.0 if m.look_mode == "touch" else 1.35
		if _at.grow(17.0 * z).has_point(q): q.y = _at.position.y - 17.0 * z   # (a low screen: just over her plate, not under it)
		var tri := PackedVector2Array([q + o * 15.0 * z, q - o * 6.0 * z + s * 12.0 * z, q - o * 1.0 * z, q - o * 6.0 * z - s * 12.0 * z])
		ring.draw_colored_polygon(PackedVector2Array([tri[0] + Vector2(1.5, 2), tri[1] + Vector2(1.5, 2), tri[2] + Vector2(1.5, 2), tri[3] + Vector2(1.5, 2)]), Color(0, 0, 0, 0.5 * k)); ring.draw_colored_polygon(tri, Color(BRASS, k)); _words(text, q - o * 24.0 * z + Vector2(0, 5), k)
func _words(text: String, at: Vector2, k: float) -> void:
	var w := _w(m.f_bold, text, 13); var p := at - Vector2(w * 0.5, 0); ring.draw_string_outline(m.f_bold, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.6 * k)); ring.draw_string(m.f_bold, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(PALE, k))
