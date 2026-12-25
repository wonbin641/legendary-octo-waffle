class_name WarSubs
extends RefCounted
## The captions of a film of stage 8's war ((다음 버전), the owner's pick: "자막과 날짜 · 개전 3일째, 평양 외곽 같은 영화 자막"), shown when the desk is
## put away (WarUi.framed), so they are in the film file too:
##   the card   low on the left, a letter at a time: the day of the war and the place the camera is at, as the picture cuts to another place
##   the line   low in the middle: what has just happened (War.tale)
## A day of the war is DAY of its seconds: the counter-attack comes in its second month or so, the end in its third.

const DAY := 8.0; const TYPE := 16.0             # (letters a second)
const HOLD := 4.6; const GAP := 11.0             # a card is up so long; the next one, no sooner
const LINE := 4.8

var war: War; var on := true
var day := ""; var place := ""; var card := 99.0; var line := ""; var line_t := 99.0
var _seen := 0; var _cuts := -1; var _said := ""; var _still := 0.0; var _at := ""; var _gap := 99.0

static func day_of(t: float) -> int: return 1 + int(t / DAY)
static func day_word(t: float) -> String: return "개전 %d일째" % day_of(t)
## a war begins, or a film: nothing up, what was told before is over; all: but what has just been told is still to come
func reset(w: War, all := true) -> void: war = w; card = 99.0; line_t = 99.0; line = ""; _cuts = -1; _said = ""; _gap = 99.0; _still = 0.0; _at = ""; _seen = 0 if all else w.tale.size()
## where the picture is: by what it looks at, or that it looks at all of it from high up
static func where(wc: WarCam) -> String:
	if wc.p.y - maxf(0.0, wc.focus.y) > 42.0: return "한반도 상공"
	var q := Korea.place(Vector2(wc.focus.x, wc.focus.z))
	if not wc.S.is_empty() and wc.mode != "free" and wc.mode != "track" and str(wc.S.kind) in ["chase", "beside"]: var a: WarAir.Craft = wc.S.ref; q = Korea.place(Vector2(a.p.x, a.p.z)); return (q.get_slice(" ", 0) if not q.ends_with("앞바다") else q) + " 상공"
	return q
## dt: real seconds
func step(dt: float, wc: WarCam) -> void:
	card += dt; line_t += dt; _gap += dt
	if _seen > war.tale.size(): _seen = 0
	while _seen < war.tale.size(): line = str(war.tale[_seen][1]); line_t = 0.0; _seen += 1
	var now := where(wc); if now == _at: _still += dt
	else: _at = now; _still = 0.0
	var cut := wc.cuts != _cuts and not wc.mode in ["free", "track"]; if not cut and _still < 1.2: return   # (a camera that flies: once it has come to a place)
	if cut and now != place and card < HOLD - 0.3: card = HOLD - 0.3; _gap = maxf(_gap, GAP - 2.0)   # (the picture has gone elsewhere: the last place's card with it, and the new one soon)
	if now == _said or _gap < GAP: return
	if cut and _still < 0.25: return
	_cuts = wc.cuts; _said = now; _gap = 0.0; card = 0.0; day = day_word(war.time); place = now
static func fade(t: float, hold: float) -> float: return clampf(minf(t / 0.25, (hold - t) / 0.7), 0.0, 1.0)
## drawn on `ci` within the picture `r`
func draw(ci: Control, ui: Ui, r: Rect2) -> void:
	if not on: return
	var u := clampf(r.size.y / 620.0, 0.72, 2.4); var x := r.position.x + maxf(18.0, r.size.x * 0.05)
	if card < HOLD:
		var a := fade(card, HOLD); var n := int(card * TYPE); var y := r.end.y - 92.0 * u; ci.draw_rect(Rect2(x - 12.0 * u, y - 24.0 * u, 3.0 * u, 62.0 * u), Color(Ui.SODIUM, a))
		_text(ci, ui.f_bold, day.left(n), Vector2(x, y - 6.0 * u), roundi(17.0 * u), Color(Ui.INK, a * 0.92)); _text(ci, ui.f_title, place.left(maxi(0, n - day.length())), Vector2(x, y + 30.0 * u), roundi(32.0 * u), Color(Ui.INK, a))
	if line_t < LINE and line != "":
		var fs := roundi(21.0 * u); var w := ui.f_bold.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; if w > r.size.x * 0.92: fs = maxi(11, int(fs * r.size.x * 0.92 / w)); w = ui.f_bold.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_text(ci, ui.f_bold, line, Vector2(r.position.x + (r.size.x - w) * 0.5, r.end.y - 20.0 * u), fs, Color(Ui.INK, fade(line_t, LINE)))
func _text(ci: Control, f: Font, t: String, at: Vector2, fs: int, col: Color) -> void:
	if t == "": return
	ci.draw_string_outline(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(4, fs / 5), Color(0.0, 0.0, 0.0, 0.7 * col.a)); ci.draw_string(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
