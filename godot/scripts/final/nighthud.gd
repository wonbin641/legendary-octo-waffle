class_name NightHud
extends FinalHud
## 최종장2's screen ((다음 버전)): 최종장1's, and what the night needs besides. In the box the time till the 비호 are there and the parts of
## the night, the runway in place of the base. Under it a strip of the bearings that turns with you: on it stands what the command post
## has told of, by its kind's own shape and how many, till that fades; fainter, as waves, where an engine is heard of something that is
## not to be seen (for who cannot hear it). What is said on the radio, and by whom, at the foot of the view. The flares you have left.
## Brackets, arrows and the radar show only what light falls on (NightRaid.seen).

const SPAN := 150.0                    # how many degrees of the round the strip shows
const STRIP := 34.0                    # how high it is
const HEARD := [420.0, 1000.0]         # so far an engine is heard: a drone's, a big one's (m)
const TURN_SAY := 5.0                  # how long the side of the view says which way the newest are (s)
const JET := Color("ff8fd0")           # the jets' colour (the others': FinalHud.COL)

static func tint(kind: String) -> Color: return JET if kind == "jet" else col(kind)
static func clock(t: float) -> String: var n := ceili(maxf(0.0, t)); return "%d:%02d" % [n / 60, n % 60]
## where the strip is: under the guns' row, as wide as the box; on a phone right under the box (the guns are in it: _posts), so that
## nothing hangs down to where you aim
static func strip_rect(box: Rect2, touch := false) -> Rect2: return Rect2(box.position.x, box.end.y + (4.0 if touch else 30.0), box.size.x, STRIP)
## the room for what is said on the radio, at the foot: between the buttons on a phone, between your health and the belt on a computer
static func radio_room(s: Vector2, ins: Array, touch: bool) -> Vector3:      # (left, right, its foot)
	if touch: return Vector3(92.0 + float(ins[0]), s.x - (262.0 if s.y <= 340.0 else 286.0) - float(ins[2]), s.y - 26.0 - float(ins[3]))
	var w := minf(330.0, s.x * 0.27); return Vector3(w, s.x - w, s.y - 22.0)

# ---------------- the box ----------------
var _touch := false
func _lower() -> float: return STRIP + 4.0 - (26.0 if _touch else 0.0)
func _head(H: Hud, ci, r: Rect2, raid: AirRaid, g: Game, touch: bool) -> void:
	var n: NightRaid = raid; var m = H.m; var x := r.position.x + 10.0; var y := r.position.y + 5.0; var w := r.size.x - 20.0; var left := n.left(); var here := n.over or left <= 0.0
	var rw := H._t(ci, m.f_mono, "격추 %d / %d" % [g.kills, g.goal], r.end.x - 10.0, y + 2.0, 13 if not touch else 12, Hud.INK, "right", false)
	if here: H._t(ci, m.f_bold, "비호 도착", x, y + 1.0, 14, Hud.VITAL, "left", false); return
	var soon := left < 60.0; var k := Hud.VITAL if soon else Hud.SODIUM; if left < 10.0 and not H.calm(): k = k.lerp(Color.WHITE, 0.5 + 0.5 * sin(m.time * 12.0))
	var tight := w < 230.0; var used := H._t(ci, m.f_mono, "비호까지" if not tight else "비호", x, y + 4.0, 11, Hud.STEEL, "left", false) + 6.0; used += H._t(ci, m.f_mono, clock(left), x + used, y - 1.0, 18, k, "left", false)
	var nm := str(NightRaid.PARTS[clampi(n.part, 0, NightRaid.PARTS.size() - 1)].name); var room := w - used - rw - 20.0
	if room > H._w(m.f_bold, nm, 12): H._t(ci, m.f_bold, nm, x + used + 10.0 + room * 0.5, y + 3.0, 12, Hud.INK, "center", false)
func _bar(H: Hud, ci, r: Rect2, raid: AirRaid, _word := "") -> void:
	if not _touch: super._bar(H, ci, r, raid, "활주로"); return
	var w := 4.0 * GUN_CELL + 10.0; super._bar(H, ci, Rect2(r.position, Vector2(r.size.x - w, r.size.y)), raid, "활주로"); _posts(H, ci, Vector2(r.end.x - w, r.position.y + 27.0), raid.seat)
const GUN_CELL := 21.0                 # how wide one of the four guns is in a phone's box
## a phone's: the four guns as they stand, each its number and how much is on its belt (or how far the next is in); yours in the colour
## of what is yours, one that has been struck in red
func _posts(H: Hud, ci, p: Vector2, seat: Flak) -> void:
	var own: Array = seat.ab.posts.filter(func(q: Mount) -> bool: return q.owned); own.sort_custom(func(a: Mount, b: Mount) -> bool: return a.at.x < b.at.x)
	for i in own.size():
		var q: Mount = own[i]; var x := p.x + i * GUN_CELL; var wait := q.reload_t > 0.0; var k := clampf(1.0 - q.reload_t / Flak.RELOAD if wait else float(q.belt) / Flak.BELT, 0.0, 1.0); var c := Hud.ALARM if q.out > 0.0 or q.hot else Hud.SODIUM if seat.on and q == seat.gun else Hud.INK
		H._t(ci, H.m.f_bold, str(q.n), x, p.y - 1.0, 12, c if not wait else Hud.STEEL, "left", false); ci.draw_rect(Rect2(x + 10.0, p.y + 1.0, 5.0, 12.0), Color(Hud.INK, 0.18)); ci.draw_rect(Rect2(x + 10.0, p.y + 13.0 - 12.0 * k, 5.0, 12.0 * k), Color(Hud.STEEL, 0.8) if wait else Hud.ALARM if q.belt <= LOW else c)
## the night's seven parts, each as wide as it is long, filled as far as it has come
func _cells(H: Hud, ci, r: Rect2, raid: AirRaid) -> void:
	var n: NightRaid = raid; var x := r.position.x + 10.0; var w := r.size.x - 20.0; var P := NightRaid.PARTS; var k := (w - 3.0 * (P.size() - 1)) / NightRaid.LAST
	for i in P.size():
		var a: float = P[i].at; var b: float = P[i + 1].at if i + 1 < P.size() else NightRaid.LAST; var q := Rect2(x + a * k + 3.0 * i, r.end.y - 9.0, (b - a) * k, 3.0); ci.draw_rect(q, Color(Hud.INK, 0.18))
		var f := clampf((n.wt - a) / (b - a), 0.0, 1.0); if f > 0.0: ci.draw_rect(Rect2(q.position, Vector2(q.size.x * f, 3.0)), Hud.SODIUM)

# ---------------- the strip of bearings ----------------
func _guns(H: Hud, ci, box: Rect2, seat: Flak, m) -> float:
	if not _touch: super._guns(H, ci, box, seat, m)
	var r := strip_rect(box, _touch); _strip(H, ci, r, seat.ab.raid, m); return r.end.y + 4.0
func _strip(H: Hud, ci, r: Rect2, n: NightRaid, m) -> void:
	var view := rad_to_deg(-(m.player as Player).yaw); var k := r.size.x / SPAN; var cx := r.get_center().x; var y1 := r.position.y + 17.0; var tight := r.size.x < 230.0
	H._panel(ci, r, Color(Hud.NIGHT, 0.78)); ci.draw_line(Vector2(r.position.x + 1.0, y1), Vector2(r.end.x - 1.0, y1), Color(Hud.INK, 0.22), 1.0)
	for i in 24:      # (every fifteen degrees a tick, every forty-five its name)
		var d := wrapf(i * 15.0 - view, -180.0, 180.0); if absf(d) > SPAN * 0.5 - 1.0: continue
		var x := cx + d * k; var a := clampf((SPAN * 0.5 - absf(d)) / 14.0, 0.0, 1.0)
		if i % 3 == 0:
			var nm: String = NightRaid.ROUND_NAMES[i / 3]; var half := H._w(m.f_bold, nm, 12) * 0.5; if x - half > r.position.x + 2.0 and x + half < r.end.x - 2.0: H._t(ci, m.f_bold, nm, x, r.position.y + 1.0, 12, Color(Hud.SODIUM if i == 0 else Hud.INK, a), "center", false)
		else: ci.draw_line(Vector2(x, y1 - 5.0), Vector2(x, y1 - 1.0), Color(Hud.INK, 0.45 * a), 1.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(cx, r.position.y + 15.0), Vector2(cx - 4.0, r.position.y - 1.0 + 22.0), Vector2(cx + 4.0, r.position.y - 1.0 + 22.0)]), Color(Hud.INK, 0.9))      # (you)
	var row := y1 + 9.0
	if n.part == 5 and not n.over:      # (the radio is cut: nothing is told)
		var on: bool = H.calm() or sin(m.time * 5.0) > -0.3; if on: H._t(ci, m.f_bold, "무전 끊김", r.end.x - 6.0, y1 + 1.0, 11, Hud.ALARM, "right", false)
	for q: Array in heard(n): var x := cx + clampf(wrapf(q[0] - view, -180.0, 180.0), -SPAN * 0.5 + 5.0, SPAN * 0.5 - 5.0) * k; _waves(ci, Vector2(x, row), Color(Hud.INK, 0.25 + 0.5 * q[1]), m.time if not H.calm() else 0.0)
	for c: Dictionary in n.calls:
		var a := clampf(float(c.t) / 0.2, 0.0, 1.0) * clampf((NightRaid.TELL_T - float(c.t)) / NightRaid.TELL_OUT, 0.0, 1.0); var d := wrapf(float(c.deg) - view, -180.0, 180.0); var w := Color(tint(c.kind), a); var out := absf(d) > SPAN * 0.5 - 9.0; var x := cx + clampf(d, -SPAN * 0.5 + 9.0, SPAN * 0.5 - 9.0) * k; var fresh := float(c.t) < 2.4 and not H.calm()
		if fresh: ci.draw_rect(Rect2(x - 12.0, y1 + 1.0, 24.0, r.end.y - y1 - 2.0), Color(w, 0.22 + 0.22 * sin(m.time * 12.0)))
		if out: var s := signf(d); ci.draw_colored_polygon(PackedVector2Array([Vector2(x + s * 6.0, row), Vector2(x, row - 5.0), Vector2(x, row + 5.0)]), w); x -= s * 9.0
		glyph(ci, c.kind, Vector2(x, row), 5.5, w); if not tight and not out: H._t(ci, m.f_mono, "다수" if c.some else str(c.n), x + 8.0, y1 + 1.0, 11, w, "left", false)
## of what is there and not to be seen, the engines loud enough: [from where round, how loud 0..1]
static func heard(n: NightRaid) -> Array:
	var out := []; var e := n.seat.you()
	for f in n.list:
		if not f.live or f.kind == "msl" or n.seen(f): continue
		var far_: float = HEARD[1 if f.heavy else 0]; var p: Vector3 = f.at - e; var d := p.length(); if d < far_: out.push_back([rad_to_deg(atan2(p.x, -p.z)), 1.0 - d / far_])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1]); return out.slice(0, 5)
static func _waves(ci, p: Vector2, k: Color, t: float) -> void:
	for i in 2: var r := 3.5 + 3.5 * i + 1.0 * sin(t * 9.0 + i); ci.draw_arc(p, r, -0.9, 0.9, 8, k, 1.4); ci.draw_arc(p, r, PI - 0.9, PI + 0.9, 8, k, 1.4)
	ci.draw_circle(p, 1.4, k)
## each kind's own shape, seen from the front or from above
static func glyph(ci, kind: String, p: Vector2, r: float, k: Color) -> void:
	match kind:
		"an2": ci.draw_line(p + Vector2(-r * 1.25, -r * 0.55), p + Vector2(r * 1.25, -r * 0.55), k, 2.0); ci.draw_line(p + Vector2(-r * 0.95, r * 0.45), p + Vector2(r * 0.95, r * 0.45), k, 2.0); ci.draw_circle(p, r * 0.42, k)
		"jet": ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * 1.2), p + Vector2(r * 0.95, r * 0.8), p + Vector2(0, r * 0.35), p + Vector2(-r * 0.95, r * 0.8)]), k)
		"s9": ci.draw_line(p + Vector2(-r * 1.4, 0), p + Vector2(r * 1.4, 0), k, 2.0); ci.draw_line(p + Vector2(0, -r * 0.9), p + Vector2(0, r * 0.9), k, 2.4); ci.draw_line(p + Vector2(-r * 0.5, r * 0.9), p + Vector2(r * 0.5, r * 0.9), k, 1.6)
		"hexa":
			var pts := PackedVector2Array(); for i in 7: var a := i * PI / 3.0; pts.push_back(p + Vector2(cos(a), sin(a)) * r * 0.95)
			ci.draw_polyline(pts, k, 1.7); ci.draw_circle(p, r * 0.3, k)
		"cross": ci.draw_line(p + Vector2(-r, -r) * 0.8, p + Vector2(r, r) * 0.8, k, 2.0); ci.draw_line(p + Vector2(-r, r) * 0.8, p + Vector2(r, -r) * 0.8, k, 2.0)
		_: ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 1.05, r * 0.75), p + Vector2(-r * 1.05, r * 0.75)]), k)

# ---------------- over the view ----------------
## ...and at the side of it which way to turn for the newest of what has been told, while they are not before you
func sight(H: Hud, ci, s: Vector2, c: Vector2, touch: bool) -> void:
	super.sight(H, ci, s, c, touch); var m = H.m; var n: NightRaid = m.world.airbase.raid; var side := _turn(H, s, touch); if side == 0.0: return
	var q: Dictionary = n.calls[-1]; var p := _turn_at(s, c, side, touch); var a := clampf(float(q.t) / 0.2, 0.0, 1.0) * clampf((TURN_SAY - float(q.t)) / 0.6, 0.0, 1.0); var k := Color(tint(q.kind), a)
	for i in 3: var x := p.x + side * (i * 9.0 + (4.0 * sin(m.time * 7.0) if not H.calm() else 0.0)); var pts := PackedVector2Array([Vector2(x, p.y - 9.0), Vector2(x + side * 7.0, p.y), Vector2(x, p.y + 9.0)]); ci.draw_polyline(pts, Color(0, 0, 0, 0.45 * a), 5.0); ci.draw_polyline(pts, Color(k, a * (0.45 + 0.27 * i)), 2.6)
	H._t(ci, m.f_bold, NightRaid.named(q.deg), p.x + side * 10.0, p.y + 14.0, 14 if touch else 16, k, "center")
## the side the newest told of are beyond (-1 the left one, 1 the right), while it is said; 0: they are before you, or it has been said
func _turn(H: Hud, s: Vector2, touch: bool) -> float:
	var m = H.m; var n: NightRaid = m.world.airbase.raid; if n.calls.is_empty() or float(n.calls[-1].t) > TURN_SAY: return 0.0
	var d := wrapf(float(n.calls[-1].deg) - rad_to_deg(-(m.player as Player).yaw), -180.0, 180.0); var half := rad_to_deg(atan(tan(deg_to_rad(m.cam.fov) * 0.5) * s.x / s.y)); return 0.0 if absf(d) < half * 0.8 else signf(d)
static func _turn_at(s: Vector2, c: Vector2, side: float, touch: bool) -> Vector2: return Vector2(c.x + side * s.x * (0.20 if touch else 0.24), c.y)
func _clear(H: Hud, s: Vector2, c: Vector2, touch: bool) -> Array[Rect2]:
	var r := super._clear(H, s, c, touch); var side := _turn(H, s, touch); if side == 0.0: return r
	var p := _turn_at(s, c, side, touch); r.push_back(Rect2(p.x + side * 10.0 - 34.0, p.y - 12.0, 68.0, 46.0)); return r

# ---------------- the radar, the radio, the flares ----------------
## what has been told of: about there, as rings that close as it comes
func _radar(H: Hud, ci, c: Vector2, r: float, seat: Flak, raid: AirRaid, pl: Player, t: float) -> void:
	super._radar(H, ci, c, r, seat, raid, pl, t); var n: NightRaid = raid
	for q: Dictionary in n.calls:
		var p := n.bearing(q.deg) * maxf(160.0, float(q.dist) - float(q.v) * float(q.t)); var o := Vector2(p.x, p.z).rotated(pl.yaw) * r / RADAR; if o.length() > r - 7.0: o = o.normalized() * (r - 7.0)
		var a := clampf((NightRaid.TELL_T - float(q.t)) / NightRaid.TELL_OUT, 0.0, 1.0); var w := 5.0 if H.calm() else 5.0 + 3.0 * (1.0 - fposmod(t * 1.2, 1.0)); ci.draw_arc(c + o, w, 0, TAU, 20, Color(tint(q.kind), 0.9 * a), 1.5)
func draw(H: Hud, ci, s: Vector2, c: Vector2, touch: bool, kin: float) -> void: _touch = touch; super.draw(H, ci, s, c, touch, kin); if kin >= 1.0: _radio(H, ci, s, touch)
func _radio(H: Hud, ci, s: Vector2, touch: bool) -> void:
	var m = H.m; var n: NightRaid = m.world.airbase.raid; var q: Dictionary = n.radio; if q.is_empty(): return
	var t: float = q.t; var long: float = q.long; var a := clampf(t / 0.12, 0.0, 1.0) * clampf((long + 1.4 - t) / 0.35, 0.0, 1.0); var room := radio_room(s, m.safe_in, touch); var fs := 13 if touch else 16; var who := str(q.who); var ww := H._w(m.f_bold, who, fs) + 34.0; var wide := room.y - room.x - 24.0; var rows := broken(m.f_body, str(q.text), fs, wide - ww); var tw := 0.0
	for l: String in rows: tw = maxf(tw, H._w(m.f_body, l, fs))
	var lh := fs + 6.0; var w := ww + tw + 22.0; var h := lh * rows.size() + 10.0; var r := Rect2((room.x + room.y - w) * 0.5, room.z - h, w, h); if not touch: r.position.x = clampf(s.x * 0.5 - w * 0.5, room.x, room.y - w)
	var jam: bool = q.jam and not H.calm(); if jam: r.position.x += 2.0 * sin(t * 61.0)
	H._panel(ci, r, Color(Hud.NIGHT, 0.80 * a), Color(Hud.ALARM if q.jam else Hud.LINE, (0.7 if q.jam else Hud.LINE.a) * a)); var x := r.position.x + 10.0; var mid := r.position.y + 5.0 + lh * 0.5
	for i in 4: var v := (0.25 + 0.75 * absf(sin(t * (9.0 + 3.7 * i) + i * 1.9))) if t < long and not H.calm() else 0.3; ci.draw_rect(Rect2(x + i * 4.0, mid - 6.0 * v, 2.4, 12.0 * v), Color(Hud.VITAL if not q.jam else Hud.ALARM, a))
	H._t(ci, m.f_bold, who, x + 20.0, r.position.y + 5.0, fs, Color(Hud.SODIUM, a), "left", false)
	for i in rows.size(): H._t(ci, m.f_body, rows[i], r.position.x + ww + 2.0, r.position.y + 5.0 + lh * i, fs, Color(Hud.INK, a * (1.0 if not jam or sin(t * 43.0 + i) > -0.6 else 0.35)), "left", false)
## above the Singung's: your flares, one little rocket for each, the one that is being put in as far as it is in
func _crew(H: Hud, ci, ax: float, y: float, raid: AirRaid, m) -> void:
	super._crew(H, ci, ax, y, raid, m); var n: NightRaid = raid; var tx := ("T" if not m.pad_on else Pad.label(JOY_BUTTON_LEFT_SHOULDER, m.ui.pad_ps).trim_suffix(" 버튼")) + "  조명탄"; var w := H._w(m.f_bold, tx, 13) + 22.0 + 13.0 * NightRaid.TUBES; var r := Rect2(ax - w, y - 26.0, w, 22.0); var dark := n.part == 3 and n.tubes > 0 and not n.over
	H._panel(ci, r, Color(Hud.SODIUM, 0.20 + (0.12 * sin(m.time * 6.0) if not H.calm() else 0.0)) if dark else Hud.PANEL, Color(Hud.SODIUM, 0.8) if dark else Hud.LINE); H._t(ci, m.f_bold, tx, r.position.x + 10.0, r.position.y + 3.0, 13, Hud.INK if n.tubes > 0 else Hud.STEEL, "left", false)
	for i in NightRaid.TUBES: rocket(ci, Vector2(r.end.x - 13.0 * (NightRaid.TUBES - i) - 1.0, r.position.y + 11.0), 1.0 if i < n.tubes else (n.tube_t / NightRaid.TUBE_T if i == n.tubes else 0.0))
static func rocket(ci, p: Vector2, k: float) -> void:
	var pts := PackedVector2Array([p + Vector2(-3, 6), p + Vector2(-3, -3), p + Vector2(0, -7), p + Vector2(3, -3), p + Vector2(3, 6)]); ci.draw_colored_polygon(pts, Color(Hud.INK, 0.16)); if k > 0.0: ci.draw_rect(Rect2(p.x - 3.0, p.y + 6.0 - 9.0 * k, 6.0, 9.0 * k), Hud.SODIUM if k >= 1.0 else Color(Hud.SODIUM, 0.5))
	if k >= 1.0: ci.draw_colored_polygon(PackedVector2Array([pts[1], pts[2], pts[3]]), Hud.SODIUM)

# ---------------- a phone's buttons ----------------
static func _at(s: Vector2, ins: Array, right: float, bottom: float, d: float) -> Vector2: return Vector2(s.x - right - float(ins[2]) - d / 2.0, s.y - bottom - float(ins[3]) - d / 2.0)
func keys(s: Vector2, ins: Array) -> Dictionary: return night_buttons(s, ins)
func walk_keys(s: Vector2, ins: Array) -> Dictionary: return night_walk(s, ins)
static func night_buttons(s: Vector2, ins: Array) -> Dictionary: var b := buttons(s, ins); b["flare"] = [_at(s, ins, 40, 164, 50), 25.0, "조명탄"] if s.y <= 340.0 else [_at(s, ins, 46, 196, 54), 27.0, "조명탄"]; return b
static func night_walk(s: Vector2, ins: Array) -> Dictionary: var b := walk_buttons(s, ins); var c: Array = b.crew; b["flare"] = [(c[0] as Vector2) + Vector2(-float(c[1]) * 2.0 - 8.0, 0.0), c[1], "조명탄"]; return b
func face(m, k: String, c: Vector2, r: float, name: String) -> void:
	if k != "flare": super.face(m, k, c, r, name); return
	var n: NightRaid = m.world.airbase.raid; var ui: Control = m.touch_ui
	if n.tubes < NightRaid.TUBES: ui.draw_arc(c, r - 3.0, -PI / 2.0, -PI / 2.0 + TAU * n.tube_t / NightRaid.TUBE_T, 40, Hud.SODIUM, 3.0)
	elif n.part == 3 and not n.over: ui.draw_arc(c, r + 2.5, 0, TAU, 40, Color(Hud.SODIUM, 0.6 + 0.3 * sin(m.time * 6.0)), 2.0)
	m._two_line(c, r, "%d발" % n.tubes, name, Hud.INK if n.tubes > 0 else Hud.STEEL, 13)
