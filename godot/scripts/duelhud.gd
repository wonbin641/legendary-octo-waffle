class_name DuelHud
extends RefCounted
## Stage 1-3's own part of the screen (1.107.0, Duel), drawn where a gun's would be (Hud): round the middle a small mark for your blade,
## a ring round it while a cut would get to him, a shield over it instead while he would only catch it 1.121.0, and under it how much
## your guard has left while it is in use; under that, always in the one place, what is to be done now: 막기 or 피하기 as a blow of
## his is on its way, 빈틈 while he is open to yours (the deepest of your cuts), 베기 while he gets his breath after his two and can
## catch none either 1.121.0, 튕김 while your blade is thrown back from his and you can do nothing. Each has its icon, its word and a ring that runs out with the time there is for it, so none of it is told by its colour alone; his health
## along the top; and in the corner of a computer's screen what each button does. On a touch screen the three buttons
## (Main._touch_buttons) say it too: the one to press now has the same ring round it, and all three are dark while none of them does a thing.

const NIGHT := Hud.NIGHT; const INK := Hud.INK; const STEEL := Hud.STEEL; const SODIUM := Hud.SODIUM; const ALARM := Hud.ALARM; const VITAL := Hud.VITAL
const HIS := Color("8fc4ff")      # (his blades' own light: the shield while he would catch a cut)
const WORDS := {"cut": "베기", "guard": "막기", "step": "피하기"}
const DOES := [["cut", "세 번까지 이어 베기"], ["guard", "닿기 직전에 막으면 받아치기"], ["step", "빨간 신호는 이것으로"]]

var m; var ghost := 1.0; var ghost_t := 0.0; var was := 1.0; var pill := 0.0; var last := {}; var guard_k := 0.0; var seen := 0; var pop_t := 9.0; var of: Duel = null

## how a thing is done now, for the hints and the corner: a finger's button, a pad's or the mouse's
static func by(m_, act: String) -> String:
	if m_.look_mode == "touch": return str(WORDS[act]) + " 버튼"
	if m_.pad_on: return Pad.label({"cut": -2, "guard": -1, "step": JOY_BUTTON_A}[act], m_.pad_ps)
	return {"cut": "왼쪽 클릭", "guard": "오른쪽 클릭", "step": "Space 키"}[act]
## the three round buttons on a touch screen: [centre, radius, word]: the cut where the trigger is, the guard and the step where the aim and the jump are, bigger
static func buttons(s: Vector2, ins: Array) -> Dictionary:
	var at := func(right: float, bottom: float) -> Vector2: return Vector2(s.x - right - ins[2], s.y - bottom - ins[3])
	if s.y <= 340.0: return {"fire": [at.call(65, 143), 39.0, "베기"], "ads": [at.call(144, 190), 29.0, "막기"], "jump": [at.call(144, 112), 29.0, "피하기"]}
	return {"fire": [at.call(70, 162), 42.0, "베기"], "ads": [at.call(159, 211), 33.0, "막기"], "jump": [at.call(159, 126), 33.0, "피하기"]}
const ACT := {"fire": "cut", "ads": "guard", "jump": "step"}

## each frame of the fight (Hud.update)
func update(dt: float, d: Duel) -> void:
	if d != of: of = d; ghost = 1.0; was = 1.0; pill = 0.0; last = {}; guard_k = 0.0; seen = 0; pop_t = 9.0
	var f := life(d); ghost_t = 0.45 if f < was - 1e-4 else maxf(0.0, ghost_t - dt); was = f
	if ghost_t <= 0.0: ghost = maxf(f, ghost - dt * 0.35)
	var now := told(d)
	if not now.is_empty():
		if last.is_empty() or str(now.act) != str(last.act): pop_t = 0.0
		last = now
	pill = move_toward(pill, 0.0 if now.is_empty() else 1.0, dt / (0.14 if now.is_empty() else 0.08))
	if now.is_empty() and pill <= 0.0: last = {}
	guard_k = move_toward(guard_k, 1.0 if d.guard or d.meter < float(Duel.GUARD.full) - 0.5 or d.broken > 0.0 else 0.0, dt / 0.15); pop_t += dt
	if int(d.tally.guard) > seen and m != null: m.hudd.hurt_t = minf(m.hudd.hurt_t, 0.2)   # (what gets past your guard is a tenth of the blow: a breath of red, not a wound's)
	seen = int(d.tally.guard)
## what is to be done now: {act, word, col, u (0 to 1 of its time gone), left (s), red, me (it is for you)}, or {}
static func told(d: Duel) -> Dictionary:
	if d.e == null or not d.e.alive or d.pl.hp <= 0.0: return {}
	var now := func(word: String) -> Dictionary: return {"act": "cut", "word": word, "col": VITAL, "u": clampf(d.t / maxf(d.rest_for, 0.01), 0.0, 1.0), "left": maxf(0.0, d.rest_for - d.t), "red": false, "me": true}
	var k := d.mark
	if d.open: return now.call("받아치기!" if d.mode == "reel" else "빈틈!")
	if (k.is_empty() or float(k.left) <= 0.0) and d.bounced > 0.0: return {"act": "off", "word": "튕김!", "col": STEEL, "u": clampf(1.0 - d.bounced / d.bounce_for, 0.0, 1.0), "left": d.bounced, "red": false, "me": true}
	if k.is_empty() or float(k.left) <= 0.0: return now.call(str(WORDS.cut) + "!") if d.mode == "rest" else {}
	var act := "step" if bool(k.red) else "guard"; return {"act": act, "word": WORDS[act], "col": Tele.DANGER if bool(k.red) else Tele.NOTICE, "u": k.u, "left": k.left, "red": k.red, "me": k.me}
static func life(d: Duel) -> float: return clampf(d.e.hp / maxf(1.0, d.e.max_hp), 0.0, 1.0) if d.e != null else 0.0

# ---- the marks for the three things ----
static func icon(ci, act: String, c: Vector2, r: float, col: Color, w := 2.0) -> void:
	match act:
		"guard":   # a shield
			var P := PackedVector2Array([Vector2(0, -1.0), Vector2(0.82, -0.72), Vector2(0.80, 0.10), Vector2(0.50, 0.66), Vector2(0, 1.0), Vector2(-0.50, 0.66), Vector2(-0.80, 0.10), Vector2(-0.82, -0.72), Vector2(0, -1.0)])
			for i in P.size(): P[i] = c + P[i] * r
			ci.draw_colored_polygon(P.slice(0, 8), Color(col, col.a * 0.28)); ci.draw_polyline(P, col, w, true)
		"step":   # out of the way, to either side
			for sx: float in [-1.0, 1.0]: ci.draw_polyline(PackedVector2Array([c + Vector2(sx * 0.38, -0.62) * r, c + Vector2(sx * 1.0, 0.0) * r, c + Vector2(sx * 0.38, 0.62) * r]), col, w, true)
			ci.draw_line(c + Vector2(-0.62, 0.0) * r, c + Vector2(0.62, 0.0) * r, col, w, true)
		"cut":   # a blade on its hilt
			ci.draw_line(c + Vector2(-0.22, 0.22) * r, c + Vector2(0.95, -0.95) * r, col, w * 1.7, true); ci.draw_line(c + Vector2(-0.68, 0.10) * r, c + Vector2(-0.10, 0.68) * r, col, w * 1.1, true); ci.draw_line(c + Vector2(-0.98, 0.98) * r, c + Vector2(-0.45, 0.45) * r, Color(col, col.a * 0.75), w * 1.9, true)

		"off":   # the same blade with a stroke through it: no cut now
			icon(ci, "cut", c, r, Color(col, col.a * 0.85), w); ci.draw_line(c + Vector2(-0.92, -0.80) * r, c + Vector2(0.92, 0.80) * r, Color(NIGHT, col.a), w * 3.0, true); ci.draw_line(c + Vector2(-0.88, -0.76) * r, c + Vector2(0.88, 0.76) * r, Color(ALARM.lerp(Color.WHITE, 0.25), col.a), w * 1.3, true)

## the ring of its time: what is left of it, and at the end of a blow that can be held off the moment in which a guard throws it back
static func ring(ci, c: Vector2, r: float, L: Dictionary, a: float, easy: bool, w := 3.0) -> void:
	var col: Color = L.col; var u := clampf(float(L.u), 0.0, 1.0); var top := -PI / 2.0; ci.draw_arc(c, r, 0.0, TAU, 40, Color(NIGHT, 0.75 * a), w + 2.0, true); ci.draw_arc(c, r, 0.0, TAU, 40, Color(INK, 0.16 * a), w, true)
	if str(L.act) == "guard":
		var k := clampf((Duel.PARRY_EASY if easy else Duel.PARRY) * (1.0 - u) / maxf(float(L.left), 0.001), 0.0, 1.0) if float(L.left) > 0.001 else 0.0
		if k > 0.0: ci.draw_arc(c, r, top, top + TAU * k, 24, Color(VITAL, 0.9 * a), w + 1.0, true)
	if u < 1.0: ci.draw_arc(c, r, top, top + TAU * (1.0 - u), 40, Color(col, a), w, true)
	var q := c + Vector2(cos(top + TAU * (1.0 - u)), sin(top + TAU * (1.0 - u))) * r; ci.draw_circle(q, w * 0.85 + 0.6, Color(1, 1, 1, a))

## (a big screen has it bigger: it is read from the corner of the eye)
static func big(s: Vector2, touch: bool) -> float: return 1.0 if touch else clampf(s.y / 720.0, 1.0, 1.6)
## where the word stands, under the middle (never on a touch screen's buttons or arrows)
static func pill_rect(s: Vector2, touch: bool, w := 130.0) -> Rect2:
	var h := 42.0 if touch else 46.0 * big(s, touch); var y := s.y * 0.5 + maxf(78.0 if touch else 84.0, s.y * 0.165); return Rect2(s.x * 0.5 - w * 0.5, y, w, h)

## over the view, round the middle of the screen
func view(h: Hud, ci, s: Vector2, c: Vector2, touch: bool) -> void:
	var d: Duel = m.game.duel; var pl: Player = m.player
	if d == null or pl.hp <= 0.0: return
	var ink := Color(str(Store.settings.crossColor)); var calm: bool = h.calm(); var K := big(s, touch)
	# your blade's mark: a point and two short strokes; a ring once he is near enough to be cut, and while he would catch it a shield instead
	if d.up:
		var near := d.e != null and d.e.alive and d.gap < Duel.REACH + 0.1 and d.off_look() < Duel.WIDE; ink.a = 0.9
		for w: Array in [[4.0, Color(NIGHT, 0.55)], [2.0, ink]]:
			for sx: float in [-1.0, 1.0]: ci.draw_line(c + Vector2(sx * 9.0, 0.0) * K, c + Vector2(sx * 15.0, 0.0) * K, w[1], w[0])
			ci.draw_circle(c, float(w[0]) * 0.75, w[1])
		if near and d.wards(): icon(ci, "guard", c - Vector2(0.0, 30.0) * K, 10.5 * K, Color(NIGHT, 0.6), 4.0 * K); icon(ci, "guard", c - Vector2(0.0, 30.0) * K, 9.0 * K, HIS, 2.0 * K)
		elif near: ci.draw_arc(c, 21.0 * K, 0.0, TAU, 40, Color(NIGHT, 0.4), 3.5, true); ci.draw_arc(c, 21.0 * K, 0.0, TAU, 40, Color(ink, 0.6), 1.5, true)
	# what your guard has left: a bow under it
	if guard_k > 0.01:
		var f := clampf(d.meter / float(Duel.GUARD.full), 0.0, 1.0); var br := d.broken > 0.0; var col := ALARM if br or f <= 0.26 else SODIUM if f <= 0.51 else VITAL; var a0 := deg_to_rad(142.0); var a1 := deg_to_rad(38.0); var r := 34.0 * K
		if br and not calm: col = col.lerp(Color.WHITE, 0.35 + 0.35 * sin(m.time * 24.0))
		ci.draw_arc(c, r, a0, a1, 28, Color(NIGHT, 0.7 * guard_k), 7.0, true); ci.draw_arc(c, r, a0, a1, 28, Color(INK, 0.18 * guard_k), 4.0, true)
		if f > 0.0: ci.draw_arc(c, r, (a0 + a1) * 0.5 + (a0 - a1) * 0.5 * f, (a0 + a1) * 0.5 - (a0 - a1) * 0.5 * f, 28, Color(col, guard_k), 4.0, true)
	if pill > 0.01 and not last.is_empty(): _word(h, ci, s, touch, d)

func _word(h: Hud, ci, s: Vector2, touch: bool, d: Duel) -> void:
	var L := last; var act: String = L.act; var col: Color = L.col; var a := pill * (1.0 if bool(L.me) else 0.55); var K := big(s, touch); var key := "" if touch or act == "off" else by(m, act); var fs := roundi((22.0 if touch else 24.0) * K); var ks := roundi(12.0 * K)
	var tw := h._w(m.f_title, str(L.word), fs); var kw := h._w(m.f_bold, key, ks) if key != "" else 0.0; var r := pill_rect(s, touch, (46.0 if touch else 50.0 * K) + maxf(tw, kw) + 18.0 * K); r.position.x += float(m.v3.k) * minf(60.0, s.x * 0.05)
	var pop := 0.0 if h.calm() else 0.16 * maxf(0.0, 1.0 - pop_t / 0.14); r = Rect2(r.get_center() - r.size * 0.5 * (0.9 + 0.1 * pill + pop), r.size * (0.9 + 0.1 * pill + pop)); var beat := 0.0 if h.calm() or act in ["cut", "off"] else clampf(1.0 - float(L.left) / 0.3, 0.0, 1.0)
	var box := StyleBoxFlat.new(); box.bg_color = Color(NIGHT, 0.86 * a); box.border_color = Color(col.lerp(Color.WHITE, 0.45 * beat), a); box.set_border_width_all(roundi((2.0 + beat) * K)); box.set_corner_radius_all(int(r.size.y * 0.5)); box.anti_aliasing = true; ci.draw_style_box(box, r)
	if bool(L.red):   # (striped as its mark on the ground is)
		for i in 3: var x := r.end.x - (20.0 - i * 5.0) * K - r.size.y * 0.12; ci.draw_line(Vector2(x + 4.0 * K, r.position.y + 9.0 * K), Vector2(x - 4.0 * K, r.end.y - 9.0 * K), Color(col, 0.55 * a), 2.0 * K, true)
	var ic := Vector2(r.position.x + r.size.y * 0.5, r.get_center().y); ring(ci, ic, r.size.y * 0.5 - 6.0 * K, L, a, d.easy(), 3.0 * K); icon(ci, act, ic, (7.5 if touch else 8.5) * K, Color(1, 1, 1, a), 2.0 * K)
	var tx := r.position.x + r.size.y + 3.0 * K
	if key == "": h._t(ci, m.f_title, str(L.word), tx, r.get_center().y - fs * 0.62, fs, Color(1, 1, 1, a), "left", false)
	else: h._t(ci, m.f_title, str(L.word), tx, r.position.y + 3.0 * K, fs, Color(1, 1, 1, a), "left", false); h._t(ci, m.f_bold, key, tx, r.end.y - 18.0 * K, ks, Color(col.lerp(INK, 0.4), a), "left", false)

## his name and his health, under the box at the top: the line at the half of it is where he begins in earnest
static func bar_rect(s: Vector2, y: float, k := 1.0) -> Rect2: var w := clampf(s.x * 0.34, 236.0, 430.0 * k); return Rect2(s.x * 0.5 - w * 0.5, y + 20.0 * k, w, 10.0 * k)
func rows(h: Hud, ci, s: Vector2, y: float) -> float:
	var d: Duel = m.game.duel
	if d == null or d.e == null or (not d.e.alive and d.said_t >= d.said_for): return y   # (gone once he has said his last)
	var k := lerpf(1.0, big(s, m.look_mode == "touch"), 0.6); var r := bar_rect(s, y + 3.0, k); var f := life(d); var e := d.e; h._t(ci, m.f_title, str(e.name), r.position.x, y + 3.0, roundi(14.0 * k), Color("ffb3a8")); h._t(ci, m.f_mono, Store.won(maxi(0, ceili(e.hp))).trim_suffix("원"), r.end.x, y + 3.0 + 3.0 * k, roundi(12.0 * k), INK, "right")
	h.wall_x = minf(h.wall_x, r.position.x)   # (a touch screen's notices end short of it)
	ci.draw_rect(r.grow(2.0), Color(NIGHT, 0.75)); ci.draw_rect(r, Color(ALARM, 0.16))
	if ghost > f: ci.draw_rect(Rect2(r.position.x + r.size.x * f, r.position.y, r.size.x * (ghost - f), r.size.y), Color(1.0, 0.92, 0.86, 0.75))
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x * f, r.size.y)), ALARM); ci.draw_rect(r, Color(ALARM, 0.6), false, 1.0)
	var hx := r.position.x + r.size.x * 0.5; ci.draw_line(Vector2(hx, r.position.y - 2.0), Vector2(hx, r.end.y + 2.0), Color(INK, 0.8), 2.0)
	# what he says, under it
	if d.said_t < d.said_for and d.said != "":
		var a := clampf(d.said_t / 0.15, 0.0, 1.0) * clampf((d.said_for - d.said_t) / 0.3, 0.0, 1.0); var fs := roundi(15.0 * k); var w := h._w(m.f_bold, d.said, fs) + 24.0 * k; var b := Rect2(s.x * 0.5 - w * 0.5, r.end.y + 9.0 * k, w, 26.0 * k); h.wall_x = minf(h.wall_x, b.position.x)
		h._panel(ci, b, Color(NIGHT, 0.78 * a), Color(INK, 0.28 * a)); h._t(ci, m.f_bold, d.said, b.get_center().x, b.position.y + (b.size.y - fs * 1.3) * 0.5, fs, Color(INK, a), "center", false); return b.end.y + 6.0
	return r.end.y + 6.0

## the corner a gun has (not on a touch screen): the light-saber, and what each button does with it
func corner(h: Hud, ci, s: Vector2) -> void:
	var k := lerpf(1.0, big(s, false), 0.75); var row := 23.0 * k; var fk := roundi(11.0 * k); var fw := roundi(12.0 * k); var ax := s.x - 16.0; var y := s.y - 18.0 - 3.0 * row; var top := y - 28.0 * k
	h._t(ci, m.f_title, "광선검", ax, top, roundi(18.0 * k), SODIUM, "right"); h._t(ci, m.f_mono, "1-1에서 얻음", ax - h._w(m.f_title, "광선검", roundi(18.0 * k)) - 9.0 * k, top + 7.0 * k, fk, STEEL, "right")
	var kw := 0.0; var ww := 0.0
	for D: Array in DOES: kw = maxf(kw, h._w(m.f_bold, by(m, D[0]), fk) + 14.0 * k); ww = maxf(ww, h._w(m.f_body, "%s · %s" % [WORDS[D[0]], D[1]], fw))
	for D: Array in DOES:
		var x := ax - ww - 20.0 * k; h._panel(ci, Rect2(x - kw - 8.0 * k, y, ww + kw + 28.0 * k, 20.0 * k)); icon(ci, D[0], Vector2(x + 3.0 * k, y + 10.0 * k), 5.5 * k, INK, 1.5 * k); var b := Rect2(x - kw - 5.0 * k, y + 2.0 * k, kw - 4.0 * k, 16.0 * k)
		h._panel(ci, b, Color(INK, 0.14), Color(INK, 0.4)); h._t(ci, m.f_bold, by(m, D[0]), b.get_center().x, y + 2.0 * k, fk, INK, "center", false); h._t(ci, m.f_body, "%s · %s" % [WORDS[D[0]], D[1]], x + 16.0 * k, y + 2.0 * k, fw, INK, "left", false); y += row

## a touch button's face: its mark over its word, and, when it is the one to press now, the ring round it
func face(ci, k: String, c: Vector2, r: float, word: String, label: Callable) -> void:
	var act: String = ACT[k]; icon(ci, act, c + Vector2(0.0, -7.0), r * 0.30, INK, 2.0); label.call(c + Vector2(-r, r * 0.52), word, r * 2.0, 13 if k == "fire" else 12)
	if m.game.duel.stuck(): ci.draw_circle(c, r - 1.0, Color(NIGHT, 0.55))
	if pill > 0.01 and not last.is_empty() and bool(last.me) and act == str(last.act): ring(ci, c, r + 3.0, last, pill, m.game.duel.easy(), 4.0)
