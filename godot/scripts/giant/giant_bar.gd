class_name GiantBar
extends RefCounted
## The giant of lightning's six healths on the screen (5-2, (다음 버전)), in the place of 5-3's bar and 5-1's (ToyHud: under the
## top group's clock, up behind it while a banner shows). A man cut out of paper, as he stands before you: each arm and each leg
## is its own bar, drained from the hand or the foot; at the elbow or the knee half of it is left, and what lies past that is
## gone, as it is on him. Beside the paper man his body's bar and his head's, the two that end the fight. Arms crossed on him,
## they are crossed on the paper too and the two bars say so; the part last hit is rimmed in gold and named, with what it has left.
## Never by colour alone: the shape, the words, the length. On a phone too low for all of it the two bars lie side by side and
## the paper man stands on them, beside the clock.

const K := preload("res://scripts/toykit.gd")
const TALL := 55.0                           # the plate's height in the top group's measure (240 x 44 on a phone)
const LOW := 30.0                            # ...and on a low phone, the paper man's own then over it (MAN_BOX)
const MAN_BOX := Rect2(70.0, 57.0, 44.0, 55.0)
const UP := 1.35                             # it goes up this much farther than theirs to be behind the top group (ToyHud.HIDE_UP)
const FIG := 47.0                            # the paper man's room at the plate's left end
const BAR_H := 15.0; const BARS := [19.5, 36.0]   # the two bars, from the plate's top: his body's, his head's
const SEEN := 1.6                            # so long the part last hit is named
const EMPTY := Color(0.22, 0.05, 0.07); const COAL := Color("6b625f"); const HOT := Color("ff9a3c"); const PLATE := Color(0.12, 0.09, 0.1, 0.86)
const TORSO := 4; const HEAD := 5
# the paper man, from the middle of his room and its top: the shoulder, the elbow, the hand (and with his arms crossed); the hip, the knee, the foot. His left is on your right
const ARM := [Vector2(9.3, 14.4), Vector2(13.3, 23.4), Vector2(15.1, 33.2)]; const CROSS := [Vector2(9.3, 14.4), Vector2(11.0, 24.3), Vector2(-5.8, 15.4)]
const LEG := [Vector2(4.1, 29.4), Vector2(5.4, 39.2), Vector2(6.0, 48.4)]
const ARM_W := 4.8; const LEG_W := 5.5; const HEAD_AT := Vector2(0, 7.6); const HEAD_R := 4.4
const BODY := [Vector2(-8.5, 13.2), Vector2(8.5, 13.2), Vector2(6.4, 21.2), Vector2(5.7, 29.8), Vector2(-5.7, 29.8), Vector2(-6.4, 21.2)]

var on := false; var dead := false; var _new := true
var hp: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]; var ghost: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]; var hold: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]; var from: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
var lost: Array = [false, false, false, false]; var spent: Array = [false, false, false, false]
var guard := 0.0; var held := false; var bare := false; var open := false   # his arms crossed how far, and up; his head not behind them (one forearm); he cannot raise them for now
var part := -1; var part_t := 99.0

func reset() -> void:
	on = false; dead = false; _new = true; guard = 0.0; held = false; bare = false; open = false; part = -1; part_t = 99.0
	for i in 6: hp[i] = 1.0; ghost[i] = 1.0; hold[i] = 0.0; from[i] = 1.0
	lost = [false, false, false, false]; spent = [false, false, false, false]

## each frame, how he is (GiantBoss.bar_ctx)
func tick(c: Dictionary, dt: float) -> void:
	on = c.has("hp")
	if c.has("dead") and not dead: dead = true; held = false; open = false; guard = 0.0; var i: int = c.dead; hp[i] = 0.0; hold[i] = ToyHud.GHOST_HOLD
	if on:
		for i in 6:
			var h: float = c.hp[i]
			if _new: hp[i] = h; ghost[i] = h; hold[i] = 0.0
			if h < hp[i] - 0.0001: hold[i] = ToyHud.GHOST_HOLD
			hp[i] = h; ghost[i] = maxf(ghost[i], h)
		_new = false; lost = c.lost.duplicate(); spent = c.spent.duplicate(); guard = c.guard; held = c.held; bare = c.bare; open = c.open; part = c.part; part_t = c.part_t
	for i in 6:
		if hold[i] > 0.0: hold[i] = maxf(0.0, hold[i] - dt); from[i] = ghost[i]
		elif ghost[i] > hp[i]: ghost[i] = maxf(hp[i], ghost[i] - maxf(from[i] - hp[i], 0.01) / ToyHud.GHOST_DRAIN * dt)

## the line over the two bars: his name; while a part of him is being shot at, that part and how much it has left
func says() -> String:
	if part >= 0 and part_t < SEEN and not dead: return "%s %d%%" % [GiantBoss.NAMES[part], ceili(hp[part] * 100.0)] + (" · 팔로 막는 중" if held and part <= 1 else "")
	return str(ToyFoes.TOYS.giant.name)
## what a bar says at its right end: 0 his body's, 1 his head's
func sign_of(i: int) -> String: return "빈틈" if open else ("막힘" if held and not (i == 1 and bare) else "")
## what it shows, so it is drawn again only when that changes
func sig(L: Dictionary) -> Array:
	var o := [roundi(guard * 12.0), held, bare, open, says(), str(lost), str(spent), part if part_t < SEEN else -1, dead, float(L.top_k), float(L.giant_w), L.giant_low]
	for i in 6: o.push_back(roundi(hp[i] * 300.0)); o.push_back(roundi(ghost[i] * 300.0)); o.push_back(roundi(hold[i] * 30.0))
	return o

## where the two bars lie on a plate `bw` across, in the top group's measure: one over the other, or on a low phone side by side
static func room(i: int, bw: float, low := false) -> Rect2:
	if low: var w := (bw - 18.0) / 2.0; return Rect2(-bw / 2.0 + 7.0 + (w + 4.0) * i, ToyHud.BOSS_Y + 7.5, w, BAR_H)
	return Rect2(-bw / 2.0 + FIG, ToyHud.BOSS_Y + BARS[i], bw - FIG - 8.0, BAR_H)
## the middle of the paper man's room, at its top
static func man_at(bw: float, low := false) -> Vector2: return Vector2(MAN_BOX.get_center().x, MAN_BOX.position.y + 1.0) if low else Vector2(-bw / 2.0 + FIG / 2.0 + 0.5, ToyHud.BOSS_Y + 1.5)

func _lost_col(i: int, fk: float, a: float) -> Color: return Color(ToyHud.GILT.lerp(Color.WHITE, clampf(hold[i] / ToyHud.GHOST_HOLD, 0.0, 1.0) * fk), 0.95 * a)
## the stretch of a limb from f0 to f1 of its health, round at its root (0), its joint (a half) and its end (1)
static func _along(ci, P: Array, f0: float, f1: float, col: Color, w: float) -> void:
	for s in 2:
		var u := clampf(f0 * 2.0 - s, 0.0, 1.0); var v := clampf(f1 * 2.0 - s, 0.0, 1.0)
		if v > u: ci.draw_line((P[s] as Vector2).lerp(P[s + 1], u), (P[s] as Vector2).lerp(P[s + 1], v), col, w, true)
	for k in 3: if f0 <= k * 0.5 and f1 >= k * 0.5 - 0.001 and f1 > f0: ci.draw_circle(P[k], w * 0.5, col, true, -1.0, true)
func _limb(ci, i: int, at: Vector2, fk: float, a: float) -> void:
	var P := []; var x := 1.0 if i % 2 == 0 else -1.0
	for k in 3: var q: Vector2 = (LEG[k] if i >= 2 else (ARM[k] as Vector2).lerp(CROSS[k], guard)); P.push_back(at + Vector2(q.x * x, q.y))
	var w := LEG_W if i >= 2 else ARM_W; var far := clampf(ghost[i], 0.5, 1.0) if lost[i] else 1.0   # (what has just gone flashes and drains away to the joint; then nothing is there)
	if i == part and part_t < SEEN: _along(ci, P, 0.0, far, Color(ToyHud.GILT, a), w + 4.6)
	_along(ci, P, 0.0, far, Color(K.INK, a), w + 2.0); _along(ci, P, 0.0, far, Color(COAL if spent[i] else EMPTY, a), w)
	if not spent[i]: _along(ci, P, 0.0, hp[i], Color(ToyHud.CRIMSON, a), w)
	if ghost[i] > hp[i] + 0.002: _along(ci, P, hp[i], ghost[i], _lost_col(i, fk, a), w)
	if lost[i] and ghost[i] <= 0.505: ci.draw_circle(P[1], w * 0.5 - 0.5, Color(HOT if not spent[i] else COAL, a), true, -1.0, true)   # (the end of it still glows)
## his body on the paper filled from the hips up, from f0 to f
static func _body_level(ci, at: Vector2, f0: float, f: float, col: Color) -> void:
	var top: float = BODY[0].y; var low: float = BODY[3].y; var waist := (low - BODY[2].y) / (low - top); var ks := [f0]
	if f0 < waist and f > waist: ks.push_back(waist)
	ks.push_back(f); var wide := func(k: float) -> float: return lerpf(BODY[3].x, BODY[2].x, k / waist) if k < waist else lerpf(BODY[2].x, BODY[1].x, (k - waist) / (1.0 - waist))
	for i in ks.size() - 1:
		if ks[i + 1] - ks[i] < 0.004: continue
		var a := Vector2(wide.call(ks[i]), lerpf(low, top, ks[i])); var b := Vector2(wide.call(ks[i + 1]), lerpf(low, top, ks[i + 1]))
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-b.x, b.y), at + b, at + a, at + Vector2(-a.x, a.y)]), col)
## the paper man: his legs, his body and his head by how much they have left, his arms over them
func _man(ci, at: Vector2, fk: float, a: float) -> void:
	for i in [2, 3]: _limb(ci, i, at, fk, a)
	var hit := part if part_t < SEEN else -1; var rim := PackedVector2Array(); var body := PackedVector2Array(); var edge := Color(ToyHud.GILT if hit == TORSO else K.INK, a)
	for q: Vector2 in BODY: body.push_back(at + q); rim.push_back(at + q + (q - Vector2(0, 21.5)).normalized() * (2.8 if hit == TORSO else 1.1))
	ci.draw_colored_polygon(rim, edge); rim.push_back(rim[0]); ci.draw_polyline(rim, edge, 1.0, true); ci.draw_colored_polygon(body, Color(EMPTY, a)); _body_level(ci, at, 0.0, hp[TORSO], Color(ToyHud.CRIMSON, a))
	if ghost[TORSO] > hp[TORSO] + 0.002: _body_level(ci, at, hp[TORSO], ghost[TORSO], _lost_col(TORSO, fk, a))
	var c := at + HEAD_AT; ci.draw_circle(c, HEAD_R + (2.8 if hit == HEAD else 1.1), Color(ToyHud.GILT if hit == HEAD else K.INK, a), true, -1.0, true)
	ci.draw_circle(c, HEAD_R, Color(EMPTY.lerp(ToyHud.CRIMSON, hp[HEAD]) if ghost[HEAD] <= hp[HEAD] + 0.002 else _lost_col(HEAD, fk, 1.0).lerp(ToyHud.CRIMSON, 0.4), a), true, -1.0, true)
	for i in [0, 1]: _limb(ci, i, at, fk, a)
func _bar(ci, i: int, r: Rect2, fs: int, fk: float, a: float) -> void:
	var w := r.size.x; var n := TORSO + i; var s := sign_of(i); var hit := n == part and part_t < SEEN
	K.solid(ci, r.grow(1.5), Color(ToyHud.GILT if hit else Color.WHITE, (1.0 if hit else 0.55) * a)); K.solid(ci, r, Color(EMPTY, a)); K.solid(ci, Rect2(r.position, Vector2(w * hp[n], r.size.y)), Color(ToyHud.CRIMSON, a))
	if ghost[n] > hp[n] + 0.0005: K.solid(ci, Rect2(r.position.x + w * hp[n], r.position.y, w * (ghost[n] - hp[n]), r.size.y), _lost_col(n, fk, a))
	K.solid(ci, Rect2(r.position, Vector2(w * hp[n], r.size.y * 0.3)), Color(1, 1, 1, 0.16 * a))
	if s == "막힘":   # (his arms before it: struck through, slanting both ways)
		var x := r.position.x + 5.0; var y0 := r.position.y + 1.5; var y1 := r.end.y - 1.5
		while x < r.end.x - 9.0: K.line(ci, Vector2(x, y1), Vector2(x + 9.0, y0), Color(1, 1, 1, 0.17 * a), 1.6); K.line(ci, Vector2(x, y0), Vector2(x + 9.0, y1), Color(1, 1, 1, 0.17 * a), 1.6); x += 13.0
	var y := r.get_center().y - fs * 0.62; K.text(ci, GiantBoss.NAMES[n], r.position.x + 5.0, y, fs, Color(1, 1, 1, a), "left", 3, Color(K.INK, a))
	if s != "": K.text(ci, s, r.end.x - 5.0, y, fs, Color(Color("ffec9a") if s == "빈틈" else Color.WHITE, a), "right", 3, Color(K.INK, a))

func draw(ci, L: Dictionary, fk := 1.0, a := 1.0) -> void:
	var bw := float(L.giant_w); var low: bool = L.giant_low; var y0 := ToyHud.BOSS_Y; var fs := ToyHud.boss_fs(float(L.top_k)); var white := Color(1, 1, 1, 0.92 * a); var dark := Color(PLATE, PLATE.a * a)
	K.rbox(ci, Rect2(-bw / 2.0 + 2.0, y0 + 2.0, bw - 4.0, (LOW if low else TALL) - 4.0), dark, 8.0, white, 2.0, true)
	if low: K.rbox(ci, MAN_BOX.grow(-2.0), dark, 8.0, white, 2.0, true)
	_man(ci, man_at(bw, low), fk, a)
	for i in 2: _bar(ci, i, room(i, bw, low), fs, fk, a)
	if not low: var r := room(0, bw); K.text(ci, ToyHud.cut_to(says(), fs, r.size.x), r.position.x + 1.0, y0 + 11.0 - fs * 0.62, fs, Color(1, 1, 1, a), "left", 3, Color(K.INK, a))
