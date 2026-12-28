class_name CoopHud
extends Control
## The others on the fight's screen (1.112.0): in 협동 alone, over the fight's own display (Hud).
##   the names  over each head in sight, his health under it, or how long he has left where he lies; past the edge of the view,
##              an arrow there with his name and how far
##   the list   at the top left: each one's health, his coins used, fallen, looking on, gone
##   the words  waiting for the rest at the start; whom you look on at, and what the keys do there
## Between two stages, in the 내무반 (CoopCamp, 1.118.0): the names, who is ready, and what there is to do there
## Nobody is told by his colour alone: his name stands by it

const FAR := 60.0                # past this a name grows no smaller
const ROW := 30.0; const LIST_W := 186.0

var m = null
var _put: Array[Rect2] = []      # where a name stands already in this picture
var _lift := {}                  # seat -> how far his is moved off the others' (eased: two side by side do not flicker)

func _init(m_) -> void:
	m = m_; name = "CoopHud"; mouse_filter = Control.MOUSE_FILTER_IGNORE; visible = false; draw.connect(_paint); set_anchors_preset(Control.PRESET_FULL_RECT)

func _process(_dt: float) -> void:
	var on: bool = m.state in ["playing", "paused"] if m.co.camp != null else Coop.crew != null and (m.game.rm == null or Coop.crew.own is CrewRealm) and m.state in ["playing", "down", "ask", "watch", "wait", "paused", "cont"]
	if on != visible: visible = on
	if on: queue_redraw()

func _paint() -> void:
	var c: Crew = Coop.crew
	if c == null:
		if m.co.camp != null: _home(m.co.camp)
		return
	var over: bool = m.state in ["paused", "cont"]   # (a sheet lies over the fight: the list alone, dimmer)
	if not over and m.state != "wait": _names(c)
	if m.state != "wait": _list(c, 0.6 if over else 1.0)
	if m.state == "wait": _wait(c)
	elif m.state == "watch": _watch(c)

func col(s: int) -> Color: return CoopUi.COLORS[clampi(s, 0, 3)]
func _t(font: Font, s: String, at: Vector2, fs: int, k: Color, align := "left") -> float: return m.hudd._t(self, font, s, at.x, at.y, fs, k, align)

## he lies there and may be up again yet (one who is down for good looks on, whatever his body does)
static func lies(f: Friend) -> bool: return f.down() and f.flags & Friend.OUT == 0
## in a word, how he is: "", on his feet
static func how(f: Friend) -> String:
	if not f.here: return "나감"
	if lies(f): return "쓰러짐 %d" % ceili(f.fell_t)
	if f.flags & Friend.OUT != 0: return "구경 중"
	return ""

func _names(c: Crew) -> void:
	var cam: Camera3D = m.cam if m.co.looking() else m.vcam; var room := Rect2(Vector2.ZERO, size).grow(-34.0).abs(); var seen_at: Vector3 = cam.global_position; var on: Friend = c.watched() if m.co.looking() else null
	_put.clear()
	for s: int in c.pals:
		var f: Friend = c.pals[s]
		if not f.here or not f.heard or f == on or f.flags & Friend.OUT != 0: continue
		var lies: bool = f.down(); var top := f.pos + Vector3(0, 0.9 if lies else f.tall - 0.64 * f.low, 0); var d := top.distance_to(seen_at); var p := Vector2.INF
		if not cam.is_position_behind(top): p = cam.unproject_position(top)
		if p.is_finite() and room.has_point(p): _plate(f, p, d, lies)
		else: _edge(f, cam, top, d, lies)

## a name (r is where it would stand) off those that stand there already, by whole steps: two or more of us in one place are read one
## over the other (1.116.0)
func _clear(s: int, r: Rect2, step: float) -> float:
	var y := 0.0
	for i in 3:
		if not _put.any(func(q: Rect2) -> bool: return q.intersects(Rect2(r.position + Vector2(0, y), r.size))): break
		y += step
	_put.push_back(Rect2(r.position + Vector2(0, y), r.size)); _lift[s] = lerpf(float(_lift.get(s, y)), y, 1.0 - exp(-14.0 * get_process_delta_time())); return _lift[s]

func _plate(f: Friend, p: Vector2, d: float, lies: bool) -> void:
	var k := clampf(1.15 - d / FAR * 0.4, 0.75, 1.0); var fs := maxi(12, roundi(15.0 * k)); var a := 1.0 if d < 45.0 else 0.8; var wide: float = maxf(52.0 * k, m.hudd._w(m.f_bold, f.name, fs)); var high := fs * 1.4 + (18.0 if lies else 9.0)
	p.y += _clear(f.seat, Rect2(p.x - wide * 0.5, p.y - high, wide, high + (13.0 if lies else -2.0)), -high - (14.0 if lies else 0.0)); var y := p.y - high
	_named(f.name, Vector2(p.x, y), fs, Color(col(f.seat), a))
	if lies: _fallen(f, Vector2(p.x, p.y - 2.0), a); return
	var w := 52.0 * k; var r := Rect2(p.x - w * 0.5, p.y - 7.0, w, 4.0); draw_rect(r.grow(1.0), Color(0, 0, 0, 0.55 * a)); draw_rect(Rect2(r.position, Vector2(w * f.hp, 4.0)), Color(Hud.bar_color(f.hp, m.time, 0.0), a))
## in the 내무반: a name over each head and whether he is ready; the same at the top left, with whoever is still on his way; and at the foot
## what E or the room's key does just now
func _home(h: CoopCamp) -> void:
	var over: bool = m.state == "paused"; var cam: Camera3D = m.vcam; _put.clear()
	if not over:
		var ban: Rect2 = m.hudd.banner_rect(size)   # (no name across the words that greet you)
		for s: int in h.crew.pals:
			var f: Friend = h.crew.pals[s]; var top := f.pos + Vector3(0, f.tall - 0.12, 0)
			if cam.is_position_behind(top): continue
			var p := cam.unproject_position(top); var fs := clampi(roundi(17.0 - 0.25 * top.distance_to(cam.global_position)), 13, 16); var w: float = m.hudd._w(m.f_bold, f.name, fs)
			p.y += _clear(s, Rect2(p.x - w * 0.5, p.y - fs * 1.4, w, fs * 1.4), -fs * 1.5)
			if not ban.intersects(Rect2(p.x - w * 0.5, p.y - fs * 1.4, w, fs * 1.4)): _named(f.name, Vector2(p.x, p.y - fs * 1.4), fs, col(s))
	var y := 16.0 if m.look_mode != "touch" else Hud.vitals_rect(m.safe_in).end.y + 54.0; var a := 0.6 if over else 1.0
	for s in Coop.MOST:
		if s == Coop.me or Coop.seats[s] == null: continue
		var r := Rect2(16.0, y, LIST_W, ROW - 6.0); var say := h.how(s); var set_ := say in ["준비 완료", "방장"]; draw_rect(r, Color(Ui.NIGHT, 0.62 * a)); draw_rect(Rect2(r.position, Vector2(3.0, r.size.y)), Color(col(s), a)); var w: float = m.hudd._w(m.f_bold, say, 11) + 8.0
		_t(m.f_bold, say, Vector2(r.end.x - 7.0, y + 4.0), 11, Color(Ui.VITAL if say == "준비 완료" else Ui.STEEL, a), "right"); _t(m.f_bold, _cut(Coop.who(s), LIST_W - 20.0 - w, 13), Vector2(26.0, y + 2.0), 13, Color(Ui.INK if set_ or h.crew.pals.has(s) else Ui.STEEL, a)); y += ROW - 2.0
	if over: return
	if h.near >= 0: _plank(size.y - 82.0, "%s에게 건네기" % Coop.who(h.near), "%s 돈과 코인을 건넬 수 있습니다" % h.key("give"), col(h.near)); return
	var ready := bool(Coop.mine().get("ready", false)); var all := Coop.count() > 1 and Coop.all_ready()
	_plank(size.y - 82.0, ("모두 준비했습니다 · 출동할 수 있습니다" if all else "출동 준비") if Coop.host else ("준비 완료 · 방장이 출동하면 시작합니다" if ready else "출동 준비"), "%s 스테이지 · 상점 · 무기 편성 · 건네기" % h.key("room"), Ui.VITAL if all or (ready and not Coop.host) else Ui.SODIUM)
## a name over the fight: dark about it at any size, for white floors and snow (Hud's own words have that from 16 on)
func _named(s: String, at: Vector2, fs: int, k: Color) -> void:
	var f: Font = m.f_bold; var o := Vector2(at.x - m.hudd._w(f, s, fs) * 0.5, at.y + f.get_ascent(fs)); draw_string_outline(f, o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(Ui.NIGHT, 0.85 * k.a)); draw_string(f, o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, k)
## how long he has left, a ring that runs out about the figure
func _fallen(f: Friend, p: Vector2, a: float) -> void:
	var u := clampf(f.fell_t / 10.0, 0.0, 1.0); var r := 13.0; draw_circle(p, r + 2.0, Color(Ui.NIGHT, 0.75 * a)); draw_arc(p, r, 0.0, TAU, 32, Color(Ui.INK, 0.2 * a), 3.0)
	draw_arc(p, r, -PI * 0.5, -PI * 0.5 + TAU * u, 32, Color(Ui.ALARM, a), 3.0, true); _t(m.f_bold, str(ceili(f.fell_t)), p - Vector2(0, 9.5), 14, Color(Ui.INK, a), "center")

## past the edge of the view: an arrow at it, his name and how far
func _edge(f: Friend, cam: Camera3D, top: Vector3, d: float, lies: bool) -> void:
	var q := cam.global_transform.affine_inverse() * top; var v := Vector2(q.x, -q.y)
	if q.z > 0.0: v.y = maxf(v.y, 0.0) + q.z * 0.6   # (behind you: down the screen)
	if v.length() < 0.001: v = Vector2(0, 1)
	var half := size * 0.5 - Vector2(46.0, 92.0); var t := minf(half.x / maxf(0.001, absf(v.x)), half.y / maxf(0.001, absf(v.y))); var p := size * 0.5 + v * t; var u := v.normalized()
	var beat := 1.0 if not lies or m.hudd.calm() else 0.7 + 0.3 * sin(m.time * 8.0); var k: Color = Ui.ALARM if lies else col(f.seat); var n := Vector2(-u.y, u.x)
	draw_colored_polygon(PackedVector2Array([p + u * 13.0, p + n * 8.0, p - n * 8.0]), Color(0, 0, 0, 0.5)); draw_colored_polygon(PackedVector2Array([p + u * 11.0, p + n * 6.0 + u, p - n * 6.0 + u]), Color(k, beat))
	var l := ("%s · %s" % [f.name, how(f)]) if lies else "%s %dm" % [f.name, roundi(d)]; var w: float = m.hudd._w(m.f_bold, l, 12); var x := clampf(p.x - u.x * 10.0, w * 0.5 + 8.0, size.x - w * 0.5 - 8.0)
	var y := p.y - 26.0 if u.y > -0.4 else p.y + 10.0
	_named(l, Vector2(x, y + _clear(f.seat, Rect2(x - w * 0.5, y, w, 15.0), -16.0 if u.y > -0.4 else 16.0)), 12, k)

## everybody, at the top left (a touch screen has your health there: under it)
func _list(c: Crew, a: float) -> void:
	var y := 16.0
	if m.look_mode == "touch": y = Hud.vitals_rect(m.safe_in).end.y + 54.0
	var x := 16.0
	for s: int in c.pals:
		var f: Friend = c.pals[s]; var h := how(f); var r := Rect2(x, y, LIST_W, ROW - 4.0); var k := col(s); var off := h != "" and not lies(f)
		draw_rect(r, Color(Ui.NIGHT, 0.62 * a)); draw_rect(Rect2(x, y, 3.0, r.size.y), Color(k, a * (0.4 if off else 1.0)))
		var used := ("코인 %d" % f.coins) if f.coins > 0 else ""
		if c.own is CrewRealm: used = c.own.row(s) + (" · " + used if used != "" else "")   # (the warriors he has left)
		var right: String = h if h != "" else used; var w := 0.0
		if right != "": w = m.hudd._w(m.f_bold, right, 11) + 8.0; _t(m.f_bold, right, Vector2(r.end.x - 7.0, y + 4.0), 11, Color(Ui.ALARM if lies(f) else Ui.STEEL, a), "right")
		var nm := _cut(f.name, LIST_W - 20.0 - w, 13); _t(m.f_bold, nm, Vector2(x + 10.0, y + 2.0), 13, Color(Ui.STEEL if off else Ui.INK, a))
		var b := Rect2(x + 10.0, y + r.size.y - 6.0, LIST_W - 18.0, 3.0); draw_rect(b, Color(Ui.INK, 0.14 * a))
		if h == "": draw_rect(Rect2(b.position, Vector2(b.size.x * f.hp, 3.0)), Color(Hud.bar_color(f.hp, m.time, 0.0), a))
		elif lies(f): draw_rect(Rect2(b.position, Vector2(b.size.x * clampf(f.fell_t / 10.0, 0.0, 1.0), 3.0)), Color(Ui.ALARM, a))
		y += ROW
func _cut(s: String, w: float, fs: int) -> String:
	if m.hudd._w(m.f_bold, s, fs) <= w: return s
	while s.length() > 1 and m.hudd._w(m.f_bold, s + "…", fs) > w: s = s.left(-1)
	return s + "…"

func _plank(y: float, big: String, small: String, k: Color) -> void:
	var w: float = maxf(m.hudd._w(m.f_bold, big, 20), m.hudd._w(m.f_body, small, 13)) + 44.0; w = minf(w, size.x - 24.0); var h := 62.0 if small != "" else 38.0; var r := Rect2(size.x * 0.5 - w * 0.5, y, w, h)
	draw_rect(r, Color(Ui.NIGHT, 0.78)); draw_rect(r, Ui.LINE, false, 1.0); draw_rect(Rect2(r.position, Vector2(3.0, h)), k)
	_t(m.f_bold, big, Vector2(size.x * 0.5, y + 7.0), 20, Ui.INK, "center")
	if small != "": _t(m.f_body, small, Vector2(size.x * 0.5, y + 37.0), 13, Ui.STEEL, "center")

func _wait(c: Crew) -> void: _plank(size.y * 0.64, c.waits(), "모두 자리에 서면 함께 시작합니다", Ui.SODIUM)
func _watch(c: Crew) -> void:
	var f: Friend = c.watched()
	if f == null: return
	var more: bool = c.pals.values().filter(func(p: Friend) -> bool: return p.up()).size() > 1
	_plank(size.y - 82.0, "%s의 뒤에서 보는 중" % f.name, ("화면을 누르면 다음 사람" if m.look_mode == "touch" else "Space · 클릭 다음 사람") if more else "이 스테이지가 끝날 때까지 지켜봅니다", col(f.seat))
