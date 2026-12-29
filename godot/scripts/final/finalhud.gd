class_name FinalHud
extends RefCounted
## 최종장1's own screen (1.110.0), over the view from the Vulcan: where the crosshair is and where the gun itself points, the
## yellow mark to aim at, a bracket round everything in the air with how far off it is, arrows at the edge for what is about to
## strike from where you do not look, a round radar turned the way you look, the base and its waves in the box at the top, under it
## the guns you have (once there is more than one), your health, the belt and the heat of the barrels, the Singung. Hud calls sight() in
## place of a gun's crosshair and draw() in place of its own panels; on your feet you have both, and your own gun's crosshair and rounds from
## Hud. A shape of its own for each kind as well as a colour.

const COL := {"dart": Color("ff8a3a"), "cross": Color("ff8a3a"), "hexa": Color("ffd23a"), "an2": Color("9be88f"), "man": Color("9be88f"), "s9": Color("ff5260"), "msl": Color("ff3040"), "s4": Color("c58bff")}
const LEAD := Color("ffe14a"); const RADAR := 1350.0      # the mark's yellow; how far the radar sees
var _seen := 0.0; var guard_f := 1.0                       # the red behind the base's bar, catching up
const LOW := 150                                           # rounds left on the belt from which it shows red

static func col(kind: String) -> Color: return COL.get(kind, Color.WHITE)
static func far(d: float) -> String: return "%d" % (roundi(d / 10.0) * 10) if d < 1000.0 else "%.1fkm" % (d / 1000.0)
## the radar's place: the top right, where the map's button is on a phone
static func radar_at(s: Vector2, ins: Array, touch: bool) -> Vector3:
	var r := (46.0 if s.y < 400.0 else 52.0) if touch else 66.0
	return Vector3(s.x - (12.0 + float(ins[2]) if touch else 18.0) - r, (12.0 + float(ins[1]) if touch else 18.0) + r, r)
## ...and on your feet on a phone: small enough to stand over the button your own gun is loaded with
static func radar_now(s: Vector2, ins: Array, touch: bool, seated: bool) -> Vector3:
	var a := radar_at(s, ins, touch); if seated or not touch: return a
	var b: Array = preload("res://scripts/main.gd").touch_buttons_for(s, ins, false).reload; var r := clampf((float(b[0].y) - float(b[1]) - 4.0 - a.y + a.z) / 2.0, 24.0, a.z); return Vector3(a.x + a.z - r, a.y - a.z + r, r)
static func box_rect(s: Vector2, ins: Array, touch: bool) -> Rect2:
	var c := s.x / 2.0; var left := (Hud.vitals_rect(ins) as Rect2).end.x + 8.0 if touch else 24.0; var ra := radar_at(s, ins, touch); var half := minf(c - left, ra.x - ra.z - 10.0 - c); return Rect2(c - clampf(half, 90.0, 190.0), 12.0 + (float(ins[1]) if touch else 2.0), clampf(half, 90.0, 190.0) * 2.0, 58.0)

## a point of the world on the screen; INF behind you
static func _on(cam: Camera3D, p: Vector3) -> Vector2:
	if cam.is_position_behind(p): return Vector2.INF
	var q := cam.unproject_position(p); return q if q.is_finite() else Vector2.INF

# ---------------- over the view ----------------
## where the words by them must not lie: on the banner while it is up (and the night's word for where the newest come from: NightHud)
func _clear(H: Hud, s: Vector2, _c: Vector2, _touch: bool) -> Array[Rect2]:
	var r: Array[Rect2] = []; var b := H.banner_rect(s)
	if b.has_area(): r.push_back(b)
	return r
## how wide a big one's bar is
static func _wide(r: float) -> float: return maxf(52.0, r * 1.7)
func sight(H: Hud, ci, s: Vector2, c: Vector2, touch: bool) -> void:
	var m = H.m; var raid: AirRaid = m.world.airbase.raid; var seat: Flak = raid.seat; var cam: Camera3D = m.vcam if m.vcam != null else m.cam; var pl: Player = m.player; var t: float = m.time; var e := seat.you(); var room := Rect2(Vector2.ZERO, s).grow(-6.0); var fs := 11 if touch else 12; var f: Font = m.f_mono
	var z := seat.zoom; var pop: Array = []; var said := 0
	if z > 0.02: _lens(ci, s, c, z)
	# what is in the air: nearest last, so that it lies on top
	var list: Array = raid.list.filter(func(o: AirRaid.Flyer) -> bool: return o.live and raid.seen(o)); list.sort_custom(func(a: AirRaid.Flyer, b: AirRaid.Flyer) -> bool: return a.at.distance_squared_to(e) > b.at.distance_squared_to(e)); var n := list.size()
	var full := s.y * 0.5 / tan(deg_to_rad(cam.fov) * 0.5); var wide := func(o: AirRaid.Flyer, d: float) -> float: return maxf(9.0 if not o.heavy else 16.0, full * o.r * raid.grow(o.at) * 1.25 / d)
	# whose words there is room for, the big ones' names before the small ones' metres, the nearest first: where two would lie on one another a name goes some lines higher and its bar with it, and metres go unsaid ((다음 버전))
	var words := {}; var taken := _clear(H, s, c, touch); var turns := range(n - 1, -1, -1); turns = turns.filter(func(i: int) -> bool: return list[i].heavy) + turns.filter(func(i: int) -> bool: return not list[i].heavy)
	for i: int in turns:
		var o: AirRaid.Flyer = list[i]; var d := o.at.distance_to(e); var p := _on(cam, o.at); if p == Vector2.INF or not room.has_point(p) or not (o.heavy or (o.kind != "man" and (i >= n - 7 or o.kind == "msl" or o.state in ["dive", "set"]))): continue
		var r: float = wide.call(o, d); var word := (str(o.K.name) + " " if o.heavy else "") + far(d); var b := Rect2(p.x, p.y - r - 13.0 - fs if o.heavy else p.y + r + 4.0, 0.0, fs + (10.0 if o.heavy else 0.0)); var w := ((m.f_bold if o.heavy else f) as Font).get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs if o.heavy else 11).x; w = maxf(w, _wide(r)) if o.heavy else w; b.position.x -= w * 0.5; b.size.x = w
		for up in (6 if o.heavy else 1):
			var at := Rect2(b.position - Vector2(0.0, up * (fs + 2.0)), b.size)
			if not taken.any(func(q: Rect2) -> bool: return q.intersects(at)): taken.push_back(at); words[o] = [word, up * (fs + 2.0)]; break
	for i in n:
		var o: AirRaid.Flyer = list[i]; var d := o.at.distance_to(e); var p := _on(cam, o.at); var k := col(o.kind); var harm := o.kind == "msl" or o.state in ["dive", "set"]; var near := i >= n - 7
		if p == Vector2.INF or not room.has_point(p):
			if harm or (near and d < 900.0) or o.heavy: pop.push_back([o, d, harm])
			continue
		var r: float = wide.call(o, d); var a := 0.95 if near or o.heavy or harm else 0.55; var w := 2.0 if harm or o == seat.lead_on else 1.4
		if harm and o.kind != "man": k = COL.msl; a = 0.65 + 0.35 * sin(t * 14.0)
		match o.kind:
			"msl": _diamond(ci, p, r + 3.0, Color(k, a), w + 0.6)
			"man": var tri := p + Vector2(0, -r - 4.0); ci.draw_colored_polygon(PackedVector2Array([tri, tri + Vector2(-5, -8), tri + Vector2(5, -8)]), Color(k, a))
			_: _corners(ci, p, r, Color(k, a), w)
		if o.heavy:
			var bw := _wide(r); var bar := Rect2(p.x - bw / 2.0, p.y - r - 9.0 - (float(words[o][1]) if words.has(o) else 0.0), bw, 4.0)
			if words.has(o) or not taken.any(func(q: Rect2) -> bool: return q.intersects(bar)): ci.draw_rect(bar.grow(1.0), Color(0, 0, 0, 0.55)); ci.draw_rect(Rect2(bar.position, Vector2(bw * clampf(o.hp / o.top, 0.0, 1.0), 4.0)), k)
			if words.has(o): H._t(ci, m.f_bold, words[o][0], p.x, bar.position.y - fs - 5.0, fs, Color(k, 0.95), "center")
		elif words.has(o) and said < 8: said += 1; H._t(ci, f, words[o][0], p.x, p.y + r + 3.0, 11, Color(k, a), "center")
	_edges(H, ci, s, c, pop, pl, touch, t)
	if not seat.on: return
	# the yellow mark and the thread to whose it is; the gun's own mark, gone over the crosshair when it has caught up with you
	if seat.lead_on != null and seat.lead_on.live:
		var p := _on(cam, seat.lead); var q := _on(cam, seat.lead_on.at)
		if p != Vector2.INF:
			var k := LEAD if not seat.on_it else Hud.VITAL; if q != Vector2.INF and p.distance_to(q) > 14.0: ci.draw_line(q, p, Color(LEAD, 0.35), 1.2)
			_diamond(ci, p, 8.0 + (2.0 * sin(t * 10.0) if seat.on_it else 0.0), Color(0, 0, 0, 0.5), 4.5); _diamond(ci, p, 8.0 + (2.0 * sin(t * 10.0) if seat.on_it else 0.0), k, 2.2)
	var g := _on(cam, e + seat.way() * 600.0)
	if g != Vector2.INF:
		var hot := Hud.ALARM if seat.hot else (Hud.VITAL if seat.on_it else Hud.INK); var r := 15.0 + 5.0 * seat.spun
		for i in 4: var a := i * PI / 2.0 + PI / 4.0; ci.draw_arc(g, r, a - 0.42, a + 0.42, 8, Color(0, 0, 0, 0.45), 4.0); ci.draw_arc(g, r, a - 0.42, a + 0.42, 8, Color(hot, 0.95), 2.0)
	ci.draw_circle(c, 2.6, Color(0, 0, 0, 0.55)); ci.draw_circle(c, 1.7, Color.WHITE)
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: ci.draw_line(c + d * 6.0, c + d * 11.0, Color(0, 0, 0, 0.45), 3.4); ci.draw_line(c + d * 6.0, c + d * 11.0, Color(1, 1, 1, 0.9), 1.6)
	if seat.reload_t > 0.0:
		ci.draw_rect(Rect2(c.x - 60, c.y + 44, 120, 4), Color(Hud.INK, 0.15)); ci.draw_rect(Rect2(c.x - 60, c.y + 44, 120.0 * (1.0 - seat.reload_t / Flak.RELOAD), 4), Hud.SODIUM)
		if touch: H._t(ci, f, "탄띠 %d초" % ceili(seat.reload_t), c.x, c.y + 54, 12, Hud.SODIUM, "center")

static func _corners(ci, p: Vector2, r: float, k: Color, w: float) -> void:
	var l := maxf(4.0, r * 0.45); var dark := Color(0, 0, 0, 0.4 * k.a)
	for q: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var o := p + q * r; var pts := PackedVector2Array([o - Vector2(q.x * l, 0), o, o - Vector2(0, q.y * l)]); ci.draw_polyline(pts, dark, w + 2.0); ci.draw_polyline(pts, k, w)
static func _diamond(ci, p: Vector2, r: float, k: Color, w: float) -> void: ci.draw_polyline(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0), p + Vector2(0, -r)]), k, w)

## through the gun's sight: a thin ring, its scale, the corners darkened
func _lens(ci, s: Vector2, c: Vector2, z: float) -> void:
	var r := minf(s.x, s.y) * 0.44; var k := z * z; var ring := Color(0.02, 0.03, 0.05, 0.55 * k); var wide := s.length() * 0.5
	ci.draw_arc(c, (r + wide) * 0.5 + 6.0, 0, TAU, 96, ring, wide - r); ci.draw_arc(c, r, 0, TAU, 96, Color(Hud.INK, 0.55 * k), 1.5)
	for i in 24: var a := i * TAU / 24.0; var d := Vector2(cos(a), sin(a)); ci.draw_line(c + d * r, c + d * (r - (14.0 if i % 6 == 0 else 7.0)), Color(Hud.INK, 0.6 * k), 1.2)

## what you do not see: an arrow at the edge of the view towards it, red and beating if it is about to strike
func _edges(H: Hud, ci, s: Vector2, c: Vector2, pop: Array, pl: Player, touch: bool, t: float) -> void:
	pop.sort_custom(func(a: Array, b: Array) -> bool: return (0.0 if a[2] else 2000.0) + float(a[1]) < (0.0 if b[2] else 2000.0) + float(b[1])); var R := Vector2(s.x * (0.27 if touch else 0.31), s.y * 0.33); var b := Basis(Vector3.UP, pl.yaw) * Basis(Vector3.RIGHT, pl.pitch)
	for i in mini(6, pop.size()):
		var o: AirRaid.Flyer = pop[i][0]; var l := b.inverse() * (o.at - m_eye(pl)); var d := Vector2(l.x, -l.y); if l.z > 0.0: d.y += absf(l.x) * 0.15 if absf(d.x) > 1.0 else 0.0
		d = d.normalized() if d.length() > 0.01 else Vector2(0, 1); var p := c + Vector2(d.x * R.x, d.y * R.y); var harm: bool = pop[i][2]; var k := Color(COL.msl if harm else col(o.kind), (0.7 + 0.3 * sin(t * 12.0)) if harm else 0.85); var sz := 13.0 if harm else 9.0; var w := d.orthogonal()
		var tri := PackedVector2Array([p + d * sz, p - d * sz * 0.5 + w * sz * 0.75, p - d * sz * 0.5 - w * sz * 0.75]); ci.draw_colored_polygon(PackedVector2Array([tri[0] + d * 3.0, tri[1] + w * 3.0 - d * 2.0, tri[2] - w * 3.0 - d * 2.0]), Color(0, 0, 0, 0.45)); ci.draw_colored_polygon(tri, k)
		if harm: H._t(ci, H.m.f_mono, far(float(pop[i][1])), p.x - d.x * 20.0, p.y - d.y * 18.0 - 6.0, 11, k, "center")
static func m_eye(pl: Player) -> Vector3: return pl.pos + Vector3(0, Player.EYE, 0)

# ---------------- the panels ----------------
func draw(H: Hud, ci, s: Vector2, c: Vector2, touch: bool, kin: float) -> void:
	var m = H.m; var raid: AirRaid = m.world.airbase.raid; var seat: Flak = raid.seat; var pl: Player = m.player; var g: Game = m.game; var ins: Array = m.safe_in; var pct := clampf(pl.hp / pl.max_hp, 0.0, 1.0) * 100.0
	if kin < 1.0: ci.draw_set_transform(Vector2(0.0, -(1.0 - kin) * 90.0))
	var br := box_rect(s, ins, touch); _box(H, ci, br, raid, g, touch); H.top_y = _guns(H, ci, br, seat, m); H.wall_x = INF
	var ra := radar_now(s, ins, touch, seat.on); _radar(H, ci, Vector2(ra.x, ra.y), ra.z, seat, raid, pl, m.time)
	if touch:
		H._feed(ci, s, touch, m.f_body, m.f_mono, H._vitals_touch(ci, g, pl, pct), s.y * 0.62, s.x * 0.5 - 60.0)
		if kin < 1.0: ci.draw_set_transform(Vector2.ZERO)
		if seat.on: _heat(H, ci, Rect2(c.x - 80.0, s.y - 16.0 - float(ins[3]), 160.0, 6.0), seat, m.time)
		return
	H._feed(ci, s, touch, m.f_body, m.f_mono, ra.y + ra.z + 12.0)
	if kin < 1.0: ci.draw_set_transform(Vector2(0.0, (1.0 - kin) * 110.0))
	_crew(H, ci, s.x - 16.0, s.y - 140.0, raid, m)
	if not seat.on: if kin < 1.0: ci.draw_set_transform(Vector2.ZERO)
	if not seat.on: return
	# your health, bottom left
	var vw := minf(280.0, s.x * 0.42); var by := s.y - 26.0; var y0 := by - 40.0; var hw := H._t(ci, m.f_mono, str(ceili(pl.hp)), 16.0, y0, 34, Hud.INK); H._t(ci, m.f_mono, "체력", 16.0 + hw + 10.0, y0 + 18.0, 10, Hud.STEEL)
	ci.draw_rect(Rect2(16, by, vw, 8), Color(Hud.INK, 0.12)); ci.draw_rect(Rect2(16, by, vw * H.ghost, 8), Color(1, 82 / 255.0, 96 / 255.0, 0.55)); ci.draw_rect(Rect2(16, by, vw * pct / 100.0, 8), Hud.bar_color(pct / 100.0, m.time, H.heal_t)); ci.draw_rect(Rect2(16, by, vw, 8), Hud.LINE, false, 1.0)
	# the belt (or how long till the next is in) and the heat, bottom right
	var ax := s.x - 16.0; var ay := s.y - 18.0; var low := seat.belt <= LOW; var wait := seat.reload_t > 0.0; var tell: bool = raid.worn() and (raid.lull() > 0.0 or seat.asked("belt")); var key := "R" if not m.pad_on else Pad.label(JOY_BUTTON_X, m.ui.pad_ps).trim_suffix(" 버튼")
	var rw := H._t(ci, m.f_mono, "뒤에 새 탄띠" if wait else ("/ %d" % Flak.BELT if not tell else (key + " 한 번 더" if seat.asked("belt") else key + " 두 번 · 탄띠 갈기")), ax, ay - 20.0, 13, Hud.STEEL if not tell else Hud.VITAL, "right"); H._t(ci, m.f_mono, "%d초" % ceili(seat.reload_t) if wait else str(seat.belt), ax - rw - 8.0, ay - 40.0, 40, Hud.STEEL if wait else (Hud.ALARM if low else Hud.INK), "right"); H._t(ci, m.f_title, "%d번 발칸" % seat.gun.n + (" · 과열" if seat.hot else (" · 탄띠 교체 중" if wait else "")), ax, ay - 68.0, 18, Hud.ALARM if seat.hot else Hud.SODIUM, "right")
	_heat(H, ci, Rect2(ax - 190.0, ay - 76.0, 190.0, 5.0), seat, m.time)
	if kin < 1.0: ci.draw_set_transform(Vector2.ZERO)

## the wave, how many are down, the base's bar
func _box(H: Hud, ci, r: Rect2, raid: AirRaid, g: Game, touch: bool) -> float:
	var m = H.m; H._panel(ci, r, Color(Hud.NIGHT, 0.88) if touch else Hud.PANEL, Hud.LINE.lerp(Hud.ALARM, raid.alarm)); _head(H, ci, r, raid, g, touch); _bar(H, ci, r, raid); _cells(H, ci, r, raid)
	var under := r.end.y + 6.0 + (26.0 if raid.seat.owned() > 1 else 0.0) + _lower()
	for q: Array in pops_at(H.pops): H._t(ci, m.f_mono, q[0], r.end.x - 4.0, under + q[1], 13, Color(Hud.SODIUM, q[2]), "right")
	return r.end.y + 4.0
## how much further down the money drops from (what else hangs under the box)
func _lower() -> float: return 0.0
## its first row: the wave, or how long till the next; how many are down
func _head(H: Hud, ci, r: Rect2, raid: AirRaid, g: Game, touch: bool) -> void:
	var m = H.m; var x := r.position.x + 10.0; var y := r.position.y + 6.0; var w := r.size.x - 20.0; var W: Dictionary = AirRaid.WAVES[mini(raid.wave, AirRaid.WAVES.size() - 1)]
	var right := "격추 %d / %d" % [g.kills, g.goal]; var rw := H._t(ci, m.f_mono, right, r.end.x - 10.0, y + 1.0, 13 if not touch else 12, Hud.INK, "right", false); var calm := raid.lull(); var whole := str(W.name) if calm <= 0.0 else "%d파까지 %d초" % [raid.wave + 2, ceili(calm)]; var name := whole; var fs := 13 if not touch else 12
	while name.length() > 3 and H._w(m.f_bold, name, fs) > w - rw - 10.0: name = name.left(-1)
	H._t(ci, m.f_bold, name if name == whole else name.strip_edges() + "…", x, y, fs, Hud.SODIUM if calm <= 0.0 else Hud.VITAL, "left", false)
## its second: what is to be held, and how much of it is left
func _bar(H: Hud, ci, r: Rect2, raid: AirRaid, word := "기지") -> void:
	var m = H.m; var al := raid.alarm; var x := r.position.x + 10.0; var w := r.size.x - 20.0
	var f := clampf(raid.guard / AirRaid.GUARD, 0.0, 1.0); var ly := r.position.y + 27.0; var lw := H._t(ci, m.f_mono, word, x, ly, 11, Hud.STEEL, "left", false); var num := str(ceili(raid.guard)); var nw := H._w(m.f_mono, num, 18); H._t(ci, m.f_mono, num, r.end.x - 10.0, ly - 4.0, 18, Hud.life_color(f).lerp(Color.WHITE, al * 0.5), "right", false)
	var bar := Rect2(x + lw + 8.0, ly + 3.0, w - lw - nw - 18.0, 9.0); var dt: float = clampf(m.time - _seen, 0.0, 0.1); _seen = m.time; guard_f = f if f > guard_f else move_toward(guard_f, f, 0.24 * dt); ci.draw_rect(bar, Color(Hud.INK, 0.14)); ci.draw_rect(Rect2(bar.position, Vector2(bar.size.x * guard_f, bar.size.y)), Color(Hud.ALARM, 0.55)); ci.draw_rect(Rect2(bar.position, Vector2(bar.size.x * f, bar.size.y)), Hud.life_color(f)); ci.draw_rect(bar, Hud.LINE, false, 1.0)
## its foot: the five waves as five cells
func _cells(H: Hud, ci, r: Rect2, raid: AirRaid) -> void:
	var x := r.position.x + 10.0; var w := r.size.x - 20.0; var n := AirRaid.WAVES.size(); var cw := (w - 4.0 * (n - 1)) / n
	for i in n: ci.draw_rect(Rect2(x + i * (cw + 4.0), r.end.y - 9.0, cw, 3.0), Hud.SODIUM if i < raid.wave else (Color(Hud.SODIUM, 0.35 + 0.35 * sin(H.m.time * 4.0) * (0.0 if H.calm() else 1.0) + 0.15) if i == raid.wave else Color(Hud.INK, 0.18)))
## the guns you have, once there is more than one, side by side as they stand on the ridge: its number, a little man if one is hired for
## it, the rounds on its belt or how long till the next is in, as figures and as a strip; the one you sit at framed. How far down they reach
static func chip_rects(box: Rect2, n: int) -> Array:
	var w := minf((box.size.x - 4.0 * (n - 1)) / n, 92.0); var x := box.get_center().x - (w * n + 4.0 * (n - 1)) / 2.0; var out: Array = []
	for i in n: out.push_back(Rect2(x + i * (w + 4.0), box.end.y + 4.0, w, 22.0))
	return out
func _guns(H: Hud, ci, box: Rect2, seat: Flak, m) -> float:
	var own: Array = seat.ab.posts.filter(func(q: Mount) -> bool: return q.owned); if own.size() < 2: return box.end.y + 4.0
	own.sort_custom(func(a: Mount, b: Mount) -> bool: return a.at.x < b.at.x); var rs := chip_rects(box, own.size())
	for i in own.size():
		var q: Mount = own[i]; var r: Rect2 = rs[i]; var you := seat.on and q == seat.gun; var wait := q.reload_t > 0.0; var tight := r.size.x < 60.0; var x := r.position.x + (3.0 if tight else 7.0); var y := r.position.y + 2.0
		H._panel(ci, r, Color(Hud.NIGHT, 0.82), Hud.SODIUM if you else Hud.LINE); var k := 1.0 - q.reload_t / Flak.RELOAD if wait else float(q.belt) / Flak.BELT
		ci.draw_rect(Rect2(r.position.x + 1.0, r.end.y - 4.0, (r.size.x - 2.0) * clampf(k, 0.0, 1.0), 3.0), Color(Hud.STEEL, 0.75) if wait else (Hud.ALARM if q.belt <= LOW or q.hot else Color(Hud.INK, 0.85)))
		x += H._t(ci, m.f_bold, str(q.n), x, y, 12, Hud.INK if you or q.man != null else Hud.STEEL, "left", false) + (3.0 if tight else 5.0)
		if q.by >= 0: little_man(ci, Vector2(x, y + 2.0), CoopUi.COLORS[q.by & 3])      # (협동: a friend's at it)
		elif q.man != null: little_man(ci, Vector2(x, y + 2.0))
		H._t(ci, m.f_mono, "%d초" % ceili(q.reload_t) if wait else str(q.belt), r.end.x - (3.0 if tight else 7.0), y + 1.0, 11, Hud.STEEL if wait else Hud.INK, "right", false)
	return rs[0].end.y + 4.0
## a hired man, 7 across and 11 high
static func little_man(ci, p: Vector2, k: Color = Hud.VITAL) -> void: ci.draw_circle(p + Vector2(3.5, 3.0), 2.4, k); ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, 11.0), p + Vector2(0.8, 7.2), p + Vector2(3.5, 6.0), p + Vector2(6.2, 7.2), p + Vector2(7.0, 11.0)]), k)
## the money dropping out under the box: [text, how far down, how clear] of each. Two drones brought down within half a second: the
## later one's on top, the earlier at least a line under it (here they come quicker than anywhere else in the game)
static func pops_at(pops: Array) -> Array:
	var o := []; var y := -1e9
	for i in range(pops.size() - 1, -1, -1): var k: float = pops[i][1] / 1.2; y = maxf(24.0 * k, y + 15.0); o.push_back([pops[i][0], y, 1.0 - k])
	return o

func _heat(H: Hud, ci, r: Rect2, seat: Flak, t: float) -> void:
	if seat.heat < 0.02 and not seat.hot: return
	var k := clampf(seat.heat, 0.0, 1.0); var c := Hud.heat_color(k) if not seat.hot else Color(Hud.ALARM, 0.7 + 0.3 * sin(t * 12.0)); ci.draw_rect(r.grow(1.0), Color(0, 0, 0, 0.45)); ci.draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), c)
	if seat.hot: H._t(ci, H.m.f_bold, "과열", r.get_center().x, r.position.y - 17.0, 12, c, "center")

## the Singung's two: ready, what they are at, or how long till they are
static func crew_line(raid: AirRaid) -> Array:
	if raid.crew_on != null: return ["조준 중", Hud.LINE, 1.0]
	if raid.shot != null: return ["발사", Hud.INK, 1.0]
	if raid.crew_t > 0.0: return ["%d초" % ceili(raid.crew_t), Hud.STEEL, 1.0 - raid.crew_t / (AirRaid.CREW_T * (1.0 if raid.hard else 0.8))]
	return ["준비" if raid.pointed() == null else "발사 가능", Hud.VITAL if raid.pointed() != null else Hud.STEEL, 1.0]
func _crew(H: Hud, ci, ax: float, y: float, raid: AirRaid, m) -> void:
	var L := crew_line(raid); var tx := "F  신궁 · " + str(L[0]) if not m.pad_on else Pad.label(JOY_BUTTON_RIGHT_SHOULDER, m.ui.pad_ps).trim_suffix(" 버튼") + "  신궁 · " + str(L[0]); var w := H._w(m.f_bold, tx, 13) + 20.0; var on := str(L[0]) == "발사 가능"; var r := Rect2(ax - w, y, w, 22.0)
	H._panel(ci, r, Color(Hud.VITAL, 0.28 + 0.12 * sin(m.time * 6.0)) if on else Hud.PANEL, Color(Hud.VITAL, 0.8) if on else Hud.LINE); ci.draw_rect(Rect2(r.position.x, r.end.y - 2.0, w * float(L[2]), 2.0), L[1] if L[1] != Hud.LINE else Hud.SODIUM); H._t(ci, m.f_bold, tx, r.position.x + 10.0, r.position.y + 3.0, 13, Hud.INK if on or raid.crew_t <= 0.0 else Hud.STEEL, "left", false)

## the radar: up is where you look. The buildings (whole or fallen), what is in the air by its kind's mark, the big ones ringed
func _radar(H: Hud, ci, c: Vector2, r: float, seat: Flak, raid: AirRaid, pl: Player, t: float) -> void:
	ci.draw_circle(c, r, Color(0.03, 0.09, 0.09, 0.72)); ci.draw_arc(c, r, 0, TAU, 64, Color(Hud.VITAL, 0.55), 1.5); ci.draw_arc(c, r * 0.5, 0, TAU, 48, Color(Hud.VITAL, 0.18), 1.0)
	var k := r / RADAR; var a := pl.yaw; var place := func(p: Vector3) -> Vector2: var q := Vector2(p.x, p.z).rotated(a) * k; return c + (q if q.length() < r - 5.0 else q.normalized() * (r - 5.0))
	var half := deg_to_rad(clampf(float(H.m.cam.fov) * 1.6, 12.0, 100.0)) * 0.5; ci.draw_colored_polygon(PackedVector2Array([c, c + Vector2(-sin(half), -cos(half)) * r * 0.98, c + Vector2(0, -1) * r * 0.98, c + Vector2(sin(half), -cos(half)) * r * 0.98]), Color(Hud.VITAL, 0.10))
	var d := Vector2(0, -1).rotated(-wrapf(seat.yaw - a, -PI, PI)); ci.draw_line(c, c + d * r * 0.9, Color(Hud.INK, 0.4), 1.0)
	for q: Dictionary in seat.ab.assets: var p: Vector2 = place.call((q.at as Vector3) * 1.7); var hurt: bool = q.down; ci.draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Color(Hud.ALARM, 0.45) if hurt else Color(Hud.SODIUM, 0.9))
	for o: AirRaid.Flyer in raid.list:
		if not o.live or not raid.seen(o): continue
		var p: Vector2 = place.call(o.at); var w := col(o.kind)
		if o.kind == "msl" or o.state == "dive": w = Color(COL.msl, 0.6 + 0.4 * sin(t * 14.0)); ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -4), p + Vector2(4, 0), p + Vector2(0, 4), p + Vector2(-4, 0)]), w)
		elif o.heavy: ci.draw_circle(p, 3.2, w); ci.draw_arc(p, 5.6, 0, TAU, 16, w, 1.4)
		elif o.kind == "man": ci.draw_circle(p, 1.6, w)
		else: ci.draw_circle(p, 2.5, w)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(3.5, 4), c + Vector2(-3.5, 4)]), Hud.INK)

# ---------------- a phone's buttons ----------------
## (which of them there are here: NightHud has one more)
func keys(s: Vector2, ins: Array) -> Dictionary: return buttons(s, ins)
func walk_keys(s: Vector2, ins: Array) -> Dictionary: return walk_buttons(s, ins)
## in the seat: fire, the sight, a fresh belt and the Singung's two (Main.touch_buttons_for has the rest of the game's)
static func buttons(s: Vector2, ins: Array) -> Dictionary:
	var at := func(right: float, bottom: float, d: float) -> Vector2: return Vector2(s.x - right - ins[2] - d / 2.0, s.y - bottom - ins[3] - d / 2.0)
	var off := {"car": [Vector2(52.0 + ins[0], s.y - 84.0 - ins[3]), 30.0, "내리기"]}      # (under the other thumb, where the arrows are on your feet)
	if s.y <= 340.0: return {"fire": [at.call(26, 74, 84), 42.0, "사격"], "ads": [at.call(124, 118, 54), 27.0, "확대"], "reload": [at.call(124, 44, 54), 27.0, "탄띠"], "crew": [at.call(192, 76, 60), 30.0, "신궁"]}.merged(off)
	return {"fire": [at.call(30, 96, 92), 46.0, "사격"], "ads": [at.call(138, 146, 58), 29.0, "확대"], "reload": [at.call(138, 62, 58), 29.0, "탄띠"], "crew": [at.call(212, 96, 64), 32.0, "신궁"]}.merged(off)
## on your feet: the Singung's two, beside the buttons of your own gun (where a turret of yours has its own elsewhere)
static func walk_buttons(s: Vector2, ins: Array) -> Dictionary:
	var at := func(right: float, bottom: float, d: float) -> Vector2: return Vector2(s.x - right - ins[2] - d / 2.0, s.y - bottom - ins[3] - d / 2.0)
	return {"crew": [at.call(180, 160, 50), 25.0, "신궁"] if s.y <= 340.0 else [at.call(198, 170, 54), 27.0, "신궁"]}
## their faces: the belt as a ring round 사격, the Singung's wait as an arc
func face(m, k: String, c: Vector2, r: float, name: String) -> void:
	var raid: AirRaid = m.world.airbase.raid; var seat: Flak = raid.seat; var ui: Control = m.touch_ui
	match k:
		"fire":
			var low := seat.belt <= LOW; var full := Color(Hud.ALARM, 0.95) if low or seat.hot else Color(Hud.INK, 0.88); ui.draw_arc(c, r - 6.0, 0, TAU, 48, Color(Hud.INK, 0.2), 4.0); if seat.belt > 0: ui.draw_arc(c, r - 6.0, -PI / 2.0, -PI / 2.0 + TAU * float(seat.belt) / Flak.BELT, 48, full, 4.0)
			m._tlabel(c + Vector2(-r, 7), str(seat.belt), r * 2.0, 22, Hud.ALARM if low else Hud.INK); m._tlabel(c + Vector2(-r, 22), "과열" if seat.hot else name, r * 2.0, 11, Hud.ALARM if seat.hot else Hud.INK)
		"reload":
			if seat.reload_t > 0.0: ui.draw_arc(c, r - 3.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - seat.reload_t / Flak.RELOAD), 40, Hud.SODIUM, 3.0)
			elif seat.belt <= LOW or raid.lull() > 0.0 and raid.worn(): ui.draw_arc(c, r + 2.5, 0, TAU, 40, Color(Hud.SODIUM, 0.6 + 0.3 * sin(m.time * 6.0)), 2.0)
			m._two_line(c, r, "%d초" % ceili(seat.reload_t) if seat.reload_t > 0.0 else ("한 번 더" if seat.asked("belt") else "1분"), name, Hud.SODIUM if seat.asked("belt") else Hud.STEEL, 12)
		"crew":
			var L := crew_line(raid); var on := str(L[0]) == "발사 가능"; ui.draw_arc(c, r - 3.0, -PI / 2.0, -PI / 2.0 + TAU * float(L[2]), 40, Hud.VITAL if on else Hud.SODIUM, 3.0); if on: ui.draw_arc(c, r + 2.5, 0, TAU, 40, Color(Hud.VITAL, 0.6 + 0.3 * sin(m.time * 6.0)), 2.0)
			m._two_line(c, r, "발사" if on else str(L[0]), name, Hud.VITAL if on else Hud.INK, 13)
		_: m._tlabel(c + Vector2(-r, 4), name, r * 2.0, 11)

# ---------------- on a touch screen: between the arrows and the round buttons ----------------
const SAY := 15.0
static var _rows: Array = []      # (worked out once for a line: [what it was worked out for, its rows])
## what is said under the crosshair, in as many rows as it needs there
static func say(H: Hud, ci, s: Vector2, tx: String, x: float) -> void:
	var m = H.m; var pad: Rect2 = m._touch_rects().pad; var key := [tx, s, pad]
	if _rows.is_empty() or _rows[0] != key: _rows = [key, rows(H, tx, 12, s, pad, m._touch_buttons())]
	for i in _rows[1].size(): H._t(ci, m.f_mono, _rows[1][i], x, s.y / 2.0 + 58.0 + SAY * i, 12, Hud.SODIUM, "center")
static func rows(H: Hud, tx: String, fs: int, s: Vector2, pad: Rect2, buttons: Dictionary) -> Array:
	var c := s / 2.0; var y := c.y + 58.0; var out: Array = [tx]
	for n in range(1, 5):   # (the room beside n rows: enough if it takes no more than that)
		var foot := y + SAY * n; var left := 8.0; var right := s.x - 8.0
		if pad.position.y < foot and pad.end.y > y: left = maxf(left, pad.end.x + 8.0)
		for b: Array in buttons.values():
			var at: Vector2 = b[0]; var r := float(b[1])
			if at.y - r >= foot or at.y + r <= y: continue
			if at.x > c.x: right = minf(right, at.x - r - 8.0)
			else: left = maxf(left, at.x + r + 8.0)
		out = broken(H.m.f_mono, tx, fs, 2.0 * minf(c.x - left, right - c.x))
		if out.size() <= n: break
	return out
## a line in rows no wider than `room`: broken at its dots, and between the words of one part only if it must
static func broken(f: Font, tx: String, fs: int, room: float) -> Array:
	var out := [""]; var wide := func(q: String) -> bool: return f.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room
	for part: String in tx.split(" · "):
		var more: String = part if out[-1] == "" else str(out[-1]) + " · " + part
		if not wide.call(more):
			out[-1] = more; continue
		if out[-1] != "": out.push_back("")
		for w: String in part.split(" "):
			var on_: String = w if out[-1] == "" else str(out[-1]) + " " + w
			if out[-1] == "" or not wide.call(on_): out[-1] = on_
			else: out.push_back(w)
	return out
## the big title's size: no wider than what is free on both sides of the middle beside the plate of your health
static func title(H: Hud, s: Vector2, fs: float) -> float:
	var room := s.x - 2.0 * ((Hud.vitals_rect(H.m.safe_in) as Rect2).end.x + 8.0); var w := H._w(H.m.f_title, H.banner_big, int(fs)); return fs if w <= room else maxf(26.0, floorf(fs * room / w))
