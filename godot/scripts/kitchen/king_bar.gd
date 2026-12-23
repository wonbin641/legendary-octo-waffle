class_name KingBar
extends RefCounted
## The pressure cooker king's bar (5-1, 1.101.0), in the place and the measure of 5-3's (ToyHud: under the top group's clock, up
## behind it while a banner shows). His health in crimson in a gold rim, the chunk just lost white, then drained; at its left end the
## gauge on his belly, the same dial, its hand where his is; from half way his name gives way to what to do about it, and a
## line of water fills along the bottom as you cool him; the lid up, the time it stays up drains there instead. Never by
## colour alone: the hand, the words, the drop at the water's end

const K := preload("res://scripts/toykit.gd")
const DIAL_R := 18.0
const LEFT := 40.0                # the health starts this far in from the bar's left end (the dial's room)
const HAND := 2.3                 # the hand's turn each way (CookerArt.HAND: his own gauge's)
const MARKS := 13                 # the dial's coloured marks, green to half way, yellow, red
const GREEN := Color("35a853"); const YELLOW := Color("f2c230"); const RED := Color("d92b2b"); const WATER := Color("3fa9f5")
const SAY := {"hot": "물총으로 식히세요", "open": "뚜껑 속을 쏘세요 · 2배", "blow": "김이 터집니다 · 숨으세요"}

var on := false                   # he is up and fighting
var hp := 1.0; var ghost := 1.0; var hold := 0.0; var from := 1.0   # his health, and the chunk just lost (as ToyHud's boss_*)
var p := 0.0                      # his gauge, its hand a little behind
var hot := false; var cool := 0.0; var open := 0.0; var blow := false; var dead := false
var t := 0.0
var _new := true

func reset() -> void: on = false; hp = 1.0; ghost = 1.0; hold = 0.0; from = 1.0; p = 0.0; hot = false; cool = 0.0; open = 0.0; blow = false; dead = false; _new = true

## each frame, what he is at (KkCooker.boss_ctx)
func tick(c: Dictionary, dt: float) -> void:
	t += dt; on = c.has("hp")
	if c.has("dead") and not dead: dead = true; hp = 0.0; hot = false; blow = false; open = 0.0; hold = ToyHud.GHOST_HOLD
	if on:
		var h := float(c.hp)
		if _new: _new = false; hp = h; ghost = h; hold = 0.0; p = float(c.p)
		if h < hp - 0.0001: hold = ToyHud.GHOST_HOLD
		hp = h; ghost = maxf(ghost, h); hot = bool(c.hot); cool = float(c.cool); open = float(c.open); blow = bool(c.blow); p = lerpf(p, float(c.p), 1.0 - exp(-dt * 9.0))
	if hold > 0.0: hold = maxf(0.0, hold - dt); from = ghost
	elif ghost > hp: ghost = maxf(hp, ghost - maxf(from - hp, 0.01) / ToyHud.GHOST_DRAIN * dt)

## what it says: his name, or what to do now
func says() -> String: return str(SAY.blow) if blow else (str(SAY.open) if open > 0.0 else (str(SAY.hot) if hot else str(ToyFoes.TOYS.cooker.name)))
## the hand trembling once he rattles (not with 움직임 줄이기), -1 to 1
func shake(calm: bool) -> float: return sin(t * 43.0) if (hot or blow) and not calm else 0.0
## what it shows, so it is drawn again only when that changes
func sig(L: Dictionary, calm: bool) -> Array:
	return [roundi(hp * 400.0), roundi(ghost * 400.0), roundi(hold * 30.0), roundi(p * 200.0), hot, roundi(cool * 60.0), roundi(open * 200.0), blow, roundi(shake(calm) * 3.0), float(L.top_k), float(L.boss_w)]

## where his health lies on a bar `bw` across, in the top group's measure
static func room(bw: float) -> Rect2: return Rect2(-bw / 2.0 + LEFT, ToyHud.BOSS_Y + 6.0, bw - LEFT - 7.0, ToyHud.BOSS_H - 12.0)
static func dial_at(bw: float) -> Vector2: return Vector2(-bw / 2.0 + DIAL_R + 1.0, ToyHud.BOSS_Y + ToyHud.BOSS_H / 2.0)
## the hand's way at pressure f (0 straight down on the left, over the top, 1 on the right), as his gauge's
static func way(f: float) -> Vector2: var a := lerpf(-HAND, HAND, clampf(f, 0.0, 1.0)); return Vector2(sin(a), -cos(a))

func draw(ci, L: Dictionary, calm: bool, fk := 1.0, a := 1.0) -> void:
	var bw := float(L.boss_w); var tk := float(L.top_k); var y0 := ToyHud.BOSS_Y; var h := ToyHud.BOSS_H
	K.rbox(ci, Rect2(-bw / 2.0 + 2.0, y0 + 2.0, bw - 4.0, h - 4.0), Color(0.12, 0.09, 0.1, 0.86 * a), 6.0, Color(1, 1, 1, 0.92 * a), 2.0, true)
	var r := room(bw); var w := r.size.x; K.solid(ci, r.grow(1.5), Color(ToyHud.GILT, a)); K.solid(ci, r, Color(0.22, 0.05, 0.07, a))
	K.solid(ci, Rect2(r.position, Vector2(w * hp, r.size.y)), Color(ToyHud.CRIMSON, a))
	if ghost > hp + 0.0005: K.solid(ci, Rect2(r.position.x + w * hp, r.position.y, w * (ghost - hp), r.size.y), Color(ToyHud.GILT.lerp(Color.WHITE, clampf(hold / ToyHud.GHOST_HOLD, 0.0, 1.0) * fk), 0.9 * a))
	K.solid(ci, Rect2(r.position, Vector2(w * hp, r.size.y * 0.3)), Color(1, 1, 1, 0.16 * a))
	# the water gone into him, or how long his lid stays up: a line along the bottom, a drop at its end
	if hot or open > 0.0:
		var f := open if open > 0.0 else cool; var line := Rect2(r.position.x, r.end.y - 5.0, w, 5.0)
		K.solid(ci, line, Color(0.05, 0.06, 0.1, 0.8 * a)); K.solid(ci, Rect2(line.position, Vector2(w * f, 5.0)), Color(YELLOW if open > 0.0 else WATER, a))
		if open <= 0.0: var c := Vector2(line.position.x + clampf(w * f, 4.0, w - 4.0), line.position.y + 1.5); K.drop(ci, c, 15.0, Color(K.INK, a)); K.drop(ci, c, 11.5, Color(WATER.lightened(0.25), a))
	# his gauge
	var c0 := dial_at(bw); var s := shake(calm)
	K.disc(ci, c0, DIAL_R + 1.0, Color(K.INK, 0.9 * a)); K.disc(ci, c0, DIAL_R, Color(ToyHud.GILT, a)); K.disc(ci, c0, DIAL_R - 3.0, Color(0.98, 0.97, 0.93, a))
	for i in MARKS:
		var f := i / float(MARKS - 1); var d := way(f)
		K.line(ci, c0 + d * (DIAL_R - 7.5), c0 + d * (DIAL_R - 3.6), Color(GREEN if f < 0.5 else (YELLOW if f < 0.79 else RED), a), 3.6)
	var tip := way(p + 0.012 * s); K.line(ci, c0 - tip * 3.0, c0 + tip * (DIAL_R - 6.0), Color(RED.darkened(0.15), a), 2.4); K.disc(ci, c0, 3.0, Color(K.INK, a))
	var fs := ToyHud.boss_fs(tk); K.text(ci, ToyHud.cut_to(says(), fs, w - 8.0), r.get_center().x, y0 + h / 2.0 - fs * 0.62 - (2.0 if hot or open > 0.0 else 0.0), fs, Color(1, 1, 1, a), "center", 3, Color(K.INK, a))
