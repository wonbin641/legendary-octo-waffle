class_name CoastMap
extends RefCounted
## 최종장2's map on the briefing ((다음 버전)): the bluff by the sea from above, in the game's own metres, the sea at the top, the four
## Vulcans twelve metres apart, the Singung's block behind them, the road the 비호 are to come by. Round it the directions as the
## command post calls them, for that is how the night is fought: heard, turned to, lit up, shot at. North is not up: straight out to
## sea is north-east (NightRaid.ROUND_NAMES). The lines of the land: tools/coast/map.py, off the land itself.

const KINDS := [["dart", "ff8a3a", "자폭 드론 · 고속 자폭 드론"], ["hexa", "ffd23a", "폭탄 투하 드론"], ["an2", "9be88f", "AN-2 (안둘기)"], ["jet", "ff8fd0", "전투기"], ["s9", "ff5260", "샛별-9 · 공대지 미사일"]]
const MID := Vector2(4.0, -40.0); const HALF := 126.0      # what it shows: round this (x, z), this far each way
const ROUND := 103.0                                        # how far out from the guns the directions stand
const LAND := [136, -101, 134, -100, 128, -94, 120, -92, 112, -77, 108, -74, 102, -72, 93, -60, 83, -54, 76, -46, 72, -44, 50, -43, 15, -46, -33, -44, -77, -38, -128, -28, -128, 90, 136, 90]
const DUNE := [136, -96, 129, -90, 122, -89, 110, -71, 104, -70, 93, -56, 83, -51, 78, -42, 68, -32, 57, -28, 44, -27, 39, -30, 16, -31, -5, -28, -22, -31, -34, -28, -58, -16, -76, -14, -106, -6, -128, -3, -128, 90, 136, 90, 136, -54, 132, -52, 118, -34, 102, -28, 114, -40, 136, -72]
const SLOPE := [116, -54, 113, -55, 108, -60, 103, -62, 98, -54, 87, -48, 84, -42, 72, -30, 63, -26, 57, -22, 49, -23, 41, -18, 24, -20, 14, -20, 0, -18, -7, -18, -13, -20, -26, -19, -36, -15, -44, -6, -64, 2, -87, 6, -102, 6, -114, 11, -118, 12, -120, 14, -114, 13, -106, 18, -110, 24, -118, 22, -118, 26, -114, 31, -110, 30, -102, 34, -92, 36, -90, 39, -88, 46, -83, 50, -79, 60, -68, 70, -54, 76, -34, 81, -14, 84, 29, 82, 50, 78, 73, 66, 79, 59, 84, 50, 84, 38, 70, 24, 60, 18, 51, 16, 49, 14, 50, 12, 54, 6, 62, 4, 70, -2, 76, -5, 86, -20, 94, -24, 94, -30, 104, -38, 110, -46, 113, -48]
const TOP := [61, -5, 58, -6, 55, -2, 50, -3, 48, -5, 48, -8, 52, -12, 56, -12, 56, -13, 47, -14, 43, -12, 38, -12, 34, -14, -6, -12, -16, -14, -26, -12, -32, -8, -36, 2, -35, 23, -31, 30, -22, 30, -16, 34, 30, 34, 35, 30, 40, 23, 40, 16, 38, 12, 38, 8, 40, 3, 42, 1, 48, 3, 51, 0, 60, 0, 61, -2]
const ROAD := [-129, 43, -92, 41, -57, 41, -22, 40, 13, 41, 45, 41, 75, 42, 106, 44, 141, 48]
const WIRE := [[-3.6, 27, -27, 27, -27, -6.6, -12, -7.6, 0, -8, 12, -7.6, 23, -7.6, 31, -6.6, 31, 27, 3.6, 27]]      # (the bounds: places.py FENCE, FRONT)
const SEA := Color("16303d"); const FOAM := Color("86a7ae"); const SAND := Color("8d8365"); const GRASS := Color("38452f"); const SIDE := Color("4b5038"); const FLAT := Color("6e694c"); const TAR := Color("5d6166"); const PINE := Color("22301f")
const GUNS := [[-17.9, 1.5], [-6.0, 0.0], [6.0, 0.0], [17.9, 1.5]]      # (as the plan of the coast has them)
const HOLD := Color("f2a33a"); const CREW := Color("8fd0ff"); const FOE := Color("ff5260"); const RELIEF := Color("c9b6ff")

static func pts(L: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in L.size() / 2: out.push_back(Vector2(float(L[i * 2]), float(L[i * 2 + 1])))
	return out
## a shape of the map cut to its square, as it is drawn: (x, z) -> the screen
static func _cut(L: Array, at: Callable) -> Array:
	var box := PackedVector2Array([MID + Vector2(-HALF, -HALF), MID + Vector2(HALF, -HALF), MID + Vector2(HALF, HALF), MID + Vector2(-HALF, HALF)]); var out := []
	for p: PackedVector2Array in Geometry2D.intersect_polygons(pts(L), box):
		var q := PackedVector2Array()
		for v in p: q.push_back(at.call(v.x, v.y))
		out.push_back(q)
	return out
## a way off, as the command post says it (degrees round from straight out to sea, + to the right)
static func off(deg: float) -> Vector2: return Vector2(sin(deg_to_rad(deg)), -cos(deg_to_rad(deg)))

static func draw(tac: TacMap, ci, r: Rect2) -> void:
	var o := r.position; var S := r.size.x; var k := S / (2.0 * HALF); var u := S / 600.0; var big := maxf(u, 1.0); var named := S >= 300.0      # (as BaseMap: on a phone's small map nothing is written but the directions; the list beside it says what each mark is)
	var at := func(x: float, z: float) -> Vector2: return Vector2(clampf(o.x + (x - MID.x + HALF) * k, r.position.x, r.end.x), clampf(o.y + (z - MID.y + HALF) * k, r.position.y, r.end.y))
	ci.draw_rect(r, SEA)
	for q: Array in [[LAND, SAND], [DUNE, GRASS], [SLOPE, SIDE], [TOP, FLAT]]:
		for p: PackedVector2Array in _cut(q[0], at): ci.draw_colored_polygon(p, q[1])
	# the surf along the shore, two rows of it
	for s: Array in [[0.0, 1.0], [-5.0, 0.4]]:
		var edge := PackedVector2Array()
		for v in pts(LAND): if v.y < -20.0 and absf(v.x - MID.x) <= HALF + 12.0: edge.push_back(at.call(v.x, v.y + float(s[0])))
		ci.draw_polyline(edge, Color(FOAM, float(s[1])), maxf(1.0, 1.8 * u))
	# the road the 비호 come by, the pines about it
	var way := PackedVector2Array(); for v in pts(ROAD): way.push_back(at.call(v.x, v.y))
	var R := RandomNumberGenerator.new(); R.seed = 30
	for i in 120:
		var x := R.randf_range(MID.x - HALF + 3.0, MID.x + HALF - 3.0); var z := R.randf_range(50.0, MID.y + HALF - 3.0) if i % 3 else R.randf_range(22.0, 37.0)
		if i % 3 == 0 and absf(x - 2.0) < 44.0: continue
		ci.draw_circle(at.call(x, z), R.randf_range(1.8, 3.2) * k, PINE)
	ci.draw_polyline(way, TAR, 6.8 * k); ci.draw_polyline(way, Color("c9b45a", 0.5), maxf(1.0, 0.3 * k))
	# the dirt way up to the gate behind the battery, and where each of the four will stand (Rescue.WAYS)
	var dirt := PackedVector2Array(); for q: Array in Rescue.RAMP.slice(3, 11): dirt.push_back(at.call(q[0], q[1]))
	ci.draw_polyline(dirt, Color("7a6a4c"), 4.2 * k)
	for W: Array in Rescue.WAYS:
		var e: Array = W[-1]; var b: Array = W[-2]; var d := Vector2(e[0] - b[0], e[1] - b[1]).normalized() * 3.5; var e0: Vector2 = at.call(e[0] - d.x, e[1] - d.y); var e1: Vector2 = at.call(e[0] + d.x, e[1] + d.y)
		ci.draw_line(e0, e1, RELIEF, 3.6 * k); ci.draw_line(e0.lerp(e1, 0.5), e0.lerp(e1, 1.3), RELIEF, maxf(1.0, 0.9 * k))
	# the wire you do not get past
	for L: Array in WIRE:
		var w := PackedVector2Array(); for v in pts(L): w.push_back(at.call(v.x, v.y))
		ci.draw_polyline(w, Color(TacMap.INKC, 0.45), maxf(1.0, 1.1 * u))
	# the directions, as they are called: a mark at each, a tick between
	var c: Vector2 = at.call(0.0, 0.0)
	for i in 25:
		var deg := -90.0 + 7.5 * i; var d := off(deg); var far := ROUND * k; ci.draw_line(c + d * (far - (7.0 if i % 6 == 0 else 3.5) * k), c + d * far, Color(TacMap.INKC, 0.6 if i % 6 == 0 else 0.28), maxf(1.0, (1.6 if i % 6 == 0 else 1.0) * u))
	for i in 5:
		var deg := -90.0 + 45.0 * i; var p := c + off(deg) * (ROUND + 8.5) * k; var mid := deg == 0.0
		if named: tac._tag(ci, NightRaid.ROUND_NAMES[posmod(int(deg / 45.0), 8)], clampf(p.x, r.position.x + 22.0 * big, r.end.x - 22.0 * big), p.y, big, HOLD if mid else TacMap.INKC)
		else: tac._text(ci, tac.f_mono, NightRaid.ROUND_NAMES[posmod(int(deg / 45.0), 8)], clampf(p.x, r.position.x + 12.0, r.end.x - 12.0), p.y - 6.0, 11, HOLD if mid else TacMap.INKC)
	# where they come from: in over the sea
	for deg: float in [-68.0, -24.0, 22.0, 66.0]: BaseMap._arrow(ci, c + off(deg) * (ROUND + 24.0) * k if absf(deg) < 30.0 else c + off(deg) * (ROUND + 14.0) * k, c + off(deg) * (ROUND - 16.0) * k, FOE, 3.0 * u, 10.0 * u)
	# the four guns in their rings of sandbags, yours the brighter, and the Singung's block with its stair
	for i in Coast.ORDER.size():
		var g: Array = GUNS[i]; var p: Vector2 = at.call(float(g[0]), float(g[1])); var mine: bool = i == int(Coast.ORDER[0])
		ci.draw_circle(p, maxf(3.0, 5.0 * k), Color("3a3626")); ci.draw_arc(p, maxf(3.0, 4.6 * k), PI * 0.5 + 0.6, PI * 2.5 - 0.6, 22, Color("b4a47a"), maxf(1.5, 1.4 * k))
		if mine: ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -8.0) * u, p + Vector2(6.0, 6.0) * u, p + Vector2(-6.0, 6.0) * u]), TacMap.ME)
		else: ci.draw_circle(p, 3.2 * u, TacMap.INKC)
	var b: Vector2 = at.call(0.0, 20.0); var h := maxf(2.5 * k, 4.0 * u); ci.draw_rect(Rect2(b - Vector2(h, h), Vector2(h, h) * 2.0), Color("8f938c")); ci.draw_rect(Rect2(b - Vector2(h, h), Vector2(h, h) * 2.0), CREW, false, maxf(1.5, 2.0 * u))
	# what lies behind: the runway they are after
	var q0: Vector2 = at.call(2.0, 60.0); BaseMap._arrow(ci, q0, at.call(2.0, 80.0), HOLD, 3.0 * u, 10.0 * u)
	if named:
		var y: Vector2 = at.call(float(GUNS[int(Coast.ORDER[0])][0]), 0.0); tac._tag(ci, "발칸 넷 · 12 m 간격", c.x, c.y - 21.0 * big, big, TacMap.ME); tac._tag(ci, "신궁포대", b.x, b.y + h + 10.0 * big, big, CREW); tac._tag(ci, "내 자리", y.x, y.y + 19.0 * big, big, TacMap.ME)
		tac._tag(ci, "뒤로 %s km · 활주로" % Codex.num(snappedf(Coast.RUNWAY.y / 1000.0, 0.1)), q0.x, q0.y - 9.0 * big, big, HOLD); tac._tag(ci, "비호가 올 길", at.call(-78.0, 0.0).x, at.call(0.0, 41.0).y, big, RELIEF); tac._tag(ci, "동해", at.call(-84.0, 0.0).x, at.call(0.0, -132.0).y, big, Color("cfe4ea"))
		var win: Vector2 = at.call(98.0, -150.0); BaseMap._arrow(ci, win + Vector2(0, -7.0) * big, win + Vector2(0, 13.0) * big, Color("cfe4ea"), 1.8 * big, 7.0 * big); tac._tag(ci, "북동풍", win.x, win.y + 24.0 * big, big, Color("cfe4ea"))
	tac.pals(ci, func(x: float, z: float) -> Vector2: return at.call(x, z), big)
	ci.draw_rect(r, Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.5), false, maxf(1.0, 1.2 * u))
	# north, and how long fifty metres are
	var e := 9.0 * big; ci.draw_rect(Rect2(o.x + e, o.y + e, 30.0 * big, 34.0 * big), TacMap.CHIP); var m := o + Vector2(e + 15.0 * big, e + 21.0 * big); var up := Vector2(-0.707, -0.707); BaseMap._arrow(ci, m - up * 8.0 * big, m + up * 9.0 * big, TacMap.INKC, 1.8 * big, 6.0 * big); tac._text(ci, tac.f_mono, "N", m.x + 7.0 * big, m.y - 12.0 * big, roundi(11.0 * big), TacMap.INKC)
	var w := 50.0 * k; ci.draw_rect(Rect2(r.end.x - e - w - 16.0 * big, r.end.y - e - 27.0 * big, w + 16.0 * big, 27.0 * big), TacMap.CHIP); ci.draw_rect(Rect2(r.end.x - e - 8.0 * big - w, r.end.y - e - 8.0 * big, w, 2.5 * big), TacMap.INKC); tac._text(ci, tac.f_mono, "50m", r.end.x - e - 8.0 * big, r.end.y - e - 17.0 * big, roundi(11.0 * big), TacMap.INKC, "right")

static func legend() -> Array:
	var out := [["me", "발칸포 · 내 자리", TacMap.ME, ""], ["en", "발칸 셋 · 전우가 쏨", TacMap.INKC, ""], ["en", "신궁포대 · 두 사람", CREW, ""], ["dr", "비호 넷 · 5분 뒤 설 자리", RELIEF, ""], ["cg", "활주로 쪽 · 지켜야 할 곳", HOLD, ""], ["al", "화살표 · 적이 들어오는 쪽", FOE, ""]]
	for q: Array in KINDS: out.push_back(["en", q[2], Color(str(q[1])), ""])
	return out
