class_name BaseMap
extends RefCounted
## 최종장1's map on the briefing (1.110.0): the air base from above in its own (u, v) reckoning (AirbaseArt.A), the sea at the
## top, the Vulcan's hill in the middle low down, the six buildings to hold, where the raid comes in from. North is not up:
## the sea lies to the north-east, so the arrow leans.

const KINDS := [["dart", "ff8a3a", "자폭 드론 · 고속 자폭 드론"], ["hexa", "ffd23a", "폭탄 투하 드론"], ["an2", "9be88f", "AN-2 · 낙하산병"], ["s9", "ff5260", "샛별-9 · 공대지 미사일"], ["s4", "c58bff", "샛별-4"]]
const MID := Vector2(6.0, -122.0); const HALF := 322.0      # what it shows: round this (u, v), this far each way
const SEA := Color("27485c"); const FOAM := Color("9fc3cf"); const SAND := Color("a99b78"); const ROAD := Color("777c80"); const LINE := Color("d8dcd6"); const ROOF := Color("9aa3a8"); const HOLD := Color("f2a33a"); const CREW := Color("8fd0ff")

static func draw(tac: TacMap, ci, r: Rect2) -> void:
	var o := r.position; var S := r.size.x; var k := S / (2.0 * HALF); var u := S / 600.0; var big := maxf(u, 1.0); var clip := r; var named := S >= 300.0      # (big: what is written, never smaller than eleven pixels; on a phone's small map nothing is: the list beside it says what each mark is)
	var at := func(a: float, b: float) -> Vector2: return Vector2(clampf(o.x + (a - MID.x + HALF) * k, clip.position.x, clip.end.x), clampf(o.y + (b - MID.y + HALF) * k, clip.position.y, clip.end.y))
	var box := func(a: float, b: float, hw: float, hd: float, col: Color) -> void:
		var p: Vector2 = at.call(a - hw, b - hd); var q: Vector2 = at.call(a + hw, b + hd); if q.x > p.x and q.y > p.y: ci.draw_rect(Rect2(p, q - p), col)
	var T: Dictionary = TacMap.THEME[Store.ST_FINAL]; ci.draw_rect(r, Color(str(T.bg)))
	# the sea, its foam, the beach
	var sea := PackedVector2Array([at.call(MID.x + HALF, MID.y - HALF), at.call(MID.x - HALF, MID.y - HALF)]); var edge := PackedVector2Array(); var strand := PackedVector2Array()
	for i in 41:
		var a := MID.x - HALF + 2.0 * HALF * i / 40.0; var s := AirbaseArt.shore(a); edge.push_back(at.call(a, s)); strand.push_back(at.call(a, s + 11.0))
	sea.append_array(edge); ci.draw_colored_polygon(sea, SEA); ci.draw_polyline(strand, SAND, 22.0 * k); ci.draw_polyline(edge, FOAM, maxf(1.0, 2.0 * u))
	# the runway with its middle line, the taxiway, the ways between, the apron
	box.call(0.0, AirbaseArt.RUN_V, 2000.0, AirbaseArt.RUN_W, ROAD); box.call(0.0, AirbaseArt.TAXI_V, 2000.0, 9.0, ROAD.darkened(0.08)); box.call(0.0, -92.0, 190.0, 27.0, ROAD.darkened(0.03))
	for l: float in AirbaseArt.LINKS: if absf(l - MID.x) < HALF: box.call(l, (AirbaseArt.RUN_V + AirbaseArt.TAXI_V) * 0.5, 8.0, 32.0, ROAD.darkened(0.08))
	for l: float in [-150.0, 0.0, 150.0]: box.call(l, -118.0, 8.0, 22.0, ROAD.darkened(0.08))
	var x := MID.x - HALF + 12.0
	while x < MID.x + HALF - 20.0: box.call(x + 11.0, AirbaseArt.RUN_V, 11.0, 0.8, LINE); x += 44.0
	for h: Array in Airbase.HANGARS: box.call(float(h[0]), float(h[1]), 24.0, 19.0, Color(str(T.block)))
	for j: Array in Airbase.JETS:
		var c: Vector2 = at.call(float(j[0]), -92.0); ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -8.0) * k, c + Vector2(6.0, 6.0) * k, c + Vector2(-6.0, 6.0) * k]), Color("aeb6ba"))
	# where they come from: over the sea, and the AN-2s along the field
	for q: Array in [[-62.0, -150.0], [0.0, 0.0], [62.0, 150.0]]:
		var tip: Vector2 = at.call(float(q[1]) * 0.86, -300.0); var tail: Vector2 = at.call(float(q[1]) * 1.25, -420.0); _arrow(ci, tail, tip, Color("ff5260"), 3.0 * u, 10.0 * u)
	_arrow(ci, at.call(-300.0, -180.0), at.call(-236.0, -180.0), Color("9be88f"), 2.4 * u, 8.0 * u); _arrow(ci, at.call(312.0, -180.0), at.call(248.0, -180.0), Color("9be88f"), 2.4 * u, 8.0 * u)
	# the six to hold, their names beside them
	for a: Dictionary in Airbase.ASSETS:
		var c: Vector2 = at.call(float(a.u), float(a.v)); var s := maxf(float(a.r) * 0.75 * k, 5.0 * u); ci.draw_rect(Rect2(c - Vector2(s, s), Vector2(s, s) * 2.0), ROOF); ci.draw_rect(Rect2(c - Vector2(s, s), Vector2(s, s) * 2.0), HOLD, false, maxf(1.5, 2.2 * u))
		if named: tac._tag(ci, str(a.n), c.x, c.y + s + 9.0 * big, big, HOLD)
	# the guns' ridge with its five places (yours; bought, or still covered up), the Singung on its ledge
	var g: Vector2 = at.call(0.0, 0.0); var ends: Array = [at.call(-AirbaseArt.RIDGE, 0.0), at.call(AirbaseArt.RIDGE, 0.0)]; _pill(ci, ends, AirbaseArt.FOOT_R * k, Color("5b6644")); _pill(ci, ends, AirbaseArt.TOP_R * 1.2 * k, Color("8a7c5c"))
	for i in range(1, AirbaseArt.PLACES.size()):
		var c: Vector2 = at.call(float(AirbaseArt.PLACES[i]), 0.0); var has: bool = Battery.guns().has(i); ci.draw_circle(c, 3.4 * u, Color(0, 0, 0, 0.45)); ci.draw_circle(c, 2.6 * u, TacMap.INKC if has else Color(TacMap.INKC, 0.35))
	ci.draw_colored_polygon(PackedVector2Array([g + Vector2(0, -9.0) * u, g + Vector2(7.0, 7.0) * u, g + Vector2(-7.0, 7.0) * u]), TacMap.ME); var n := AirbaseArt.uv(Vector3(float(AirbaseArt.NOOK[0]), 0, float(AirbaseArt.NOOK[1]))) * 1.6; var c1: Vector2 = at.call(n.x, n.y); ci.draw_circle(c1, maxf(2.5, 4.0 * u), CREW)
	if named: tac._tag(ci, "발칸포 · 내 자리", g.x, g.y + 18.0 * big, big, TacMap.ME); tac._tag(ci, "신궁", c1.x, c1.y - 12.0 * big, big, CREW)
	if named: tac._tag(ci, "활주로", at.call(-196.0, AirbaseArt.RUN_V).x, at.call(0.0, AirbaseArt.RUN_V).y, big, Color("dfe3dd")); tac._tag(ci, "동해", at.call(-230.0, 0.0).x, at.call(0.0, -425.0).y, big, Color("cfe4ea"))
	tac.pals(ci, func(x: float, z: float) -> Vector2: var q := AirbaseArt.uv(Vector3(x, 0, z)); return at.call(q.x, q.y), big)
	ci.draw_rect(r, Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.5), false, maxf(1.0, 1.2 * u))
	# north, and how long a hundred metres is
	var e := 9.0 * big; ci.draw_rect(Rect2(o.x + e, o.y + e, 30.0 * big, 34.0 * big), TacMap.CHIP); var m := o + Vector2(e + 15.0 * big, e + 21.0 * big); var up := Vector2(-0.707, -0.707); _arrow(ci, m - up * 8.0 * big, m + up * 9.0 * big, TacMap.INKC, 1.8 * big, 6.0 * big); tac._text(ci, tac.f_mono, "N", m.x + 7.0 * big, m.y - 12.0 * big, roundi(11.0 * big), TacMap.INKC)
	var w := 100.0 * k; ci.draw_rect(Rect2(r.end.x - e - w - 16.0 * big, r.end.y - e - 27.0 * big, w + 16.0 * big, 27.0 * big), TacMap.CHIP); ci.draw_rect(Rect2(r.end.x - e - 8.0 * big - w, r.end.y - e - 8.0 * big, w, 2.5 * big), TacMap.INKC); tac._text(ci, tac.f_mono, "100m", r.end.x - e - 8.0 * big, r.end.y - e - 17.0 * big, roundi(11.0 * big), TacMap.INKC, "right")

static func _pill(ci, ends: Array, r: float, col: Color) -> void: ci.draw_circle(ends[0], r, col); ci.draw_circle(ends[1], r, col); ci.draw_rect(Rect2(ends[0].x, ends[0].y - r, ends[1].x - ends[0].x, r * 2.0), col)
static func _arrow(ci, a: Vector2, b: Vector2, col: Color, w: float, head: float) -> void:
	var d := (b - a).normalized(); var n := d.orthogonal(); ci.draw_line(a, b - d * head * 0.8, col, w); ci.draw_colored_polygon(PackedVector2Array([b, b - d * head + n * head * 0.6, b - d * head - n * head * 0.6]), col)

static func legend() -> Array:
	var out := [["me", "발칸포 · 내 자리", TacMap.ME, ""], ["en", "옆 발칸 자리 넷 · 살 수 있음", TacMap.INKC, ""], ["en", "신궁 · 두 사람", CREW, ""], ["cg", "지켜야 할 건물 여섯", HOLD, ""], ["al", "화살표 · 적이 들어오는 쪽", Color("ff5260"), ""]]
	for q: Array in KINDS: out.push_back(["en", q[2], Color(str(q[1])), ""])
	return out
