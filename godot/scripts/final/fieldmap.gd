class_name FieldMap
extends RefCounted
## 최종장2's map (1.110.0), on the briefing and opened in the fight: the base photographed straight from above in the game itself
## (tools/field/map.py; the sea is up, so is north), on it the five goals by their numbers and the way from one to the next, where you
## are, your two airmen, and of theirs those who have seen you or whom your two have seen: nobody who lies in wait is given away.

const PIC := "res://art/field/map.webp"
const HALF := 172.0                                                           # m from the middle to each side of what is shown (tools/field/map.py)
const GO := Color("ffd23a"); const DONE := Color("5ed6b0"); const FOE := Color("ff5260"); const PAL := Color("8fd0ff"); const AMMO := Color("e9e2cc")
const KINDS := [["para", "ff5260", "적 · 나를 봤거나 전우가 본 적만"]]
const NAMED := [["비상 활주로", -118.0, -154.0], ["생활관", 10.0, 126.0], ["급수탑", 44.0, 156.0], ["유류고", -150.0, 20.0], ["발칸 진지", 0.0, 0.0]]
static var _pic: Texture2D = null

static func pic() -> Texture2D:
	if _pic == null and ResourceLoader.exists(PIC): _pic = ImageTexture.create_from_image(load(PIC))
	return _pic
static func forget() -> void: _pic = null

static func draw(tac: TacMap, ci, r: Rect2) -> void:
	var o := r.position; var S := r.size.x; var k := S / (2.0 * HALF); var u := S / 600.0; var big := maxf(u, 1.0); var named := S >= 300.0
	var at := func(x: float, z: float) -> Vector2: return o + Vector2(clampf((x + HALF) * k, 4.0, S - 4.0), clampf((z + HALF) * k, 4.0, S - 4.0))
	var p := pic(); ci.draw_rect(r, Color(str(TacMap.THEME[Store.ST_FINAL2].bg)))
	if p != null: ci.draw_texture_rect(p, r, false, Color(0.82, 0.84, 0.86))
	var fight: Assault = tac.game.world.field.fight if tac.game != null and tac.game.world != null and tac.game.world.field != null else null; var live: bool = fight != null and tac.game.deployed; var now: int = fight.at if live else Assault.from
	# the way from goal to goal, a dashed line: what is behind you faint
	var way: Array = [Vector2(Field.START.x, Field.START.y)] + Assault.GOALS.map(func(g: Dictionary) -> Vector2: return Vector2(g.at.x, g.at.z))
	for i in way.size() - 1:
		var a: Vector2 = at.call(way[i].x, way[i].y); var b: Vector2 = at.call(way[i + 1].x, way[i + 1].y); var d := (b - a).normalized(); var L := a.distance_to(b); var x := 14.0 * big
		while x < L - 14.0 * big: ci.draw_line(a + d * x, a + d * minf(x + 6.0 * big, L - 12.0 * big), Color(GO, 0.85 if i >= now else 0.3), 1.8 * big); x += 11.0 * big
	if named:
		for q: Array in NAMED: var c: Vector2 = at.call(q[1], q[2]); tac._tag(ci, q[0], c.x, c.y, big * 0.92, Color("dfe3dd"))
	for i in Assault.AMMO.size(): if not live or fight.full[i]: var c: Vector2 = at.call(Assault.AMMO[i].x, Assault.AMMO[i].z); var e := Vector2(4.0, 3.0) * big; ci.draw_rect(Rect2(c - e - Vector2.ONE, e * 2.0 + Vector2.ONE * 2.0), Color(0, 0, 0, 0.6)); ci.draw_rect(Rect2(c - e, e * 2.0), AMMO); ci.draw_line(c - Vector2(0, e.y), c + Vector2(0, e.y), Color("4a4636"), 1.2 * big)
	for i in Assault.GOALS.size():
		var g: Dictionary = Assault.GOALS[i]; var c: Vector2 = at.call(g.at.x, g.at.z); var here := i == now; var over := i < now; var rr := (11.0 if here else 9.0) * big; var col := DONE if over else (GO if here else Color("f3efe2"))
		AssaultHud._lozenge(ci, c, rr + 2.0, Color(0, 0, 0, 0.7)); AssaultHud._lozenge(ci, c, rr, col)
		if over: ci.draw_polyline(PackedVector2Array([c + Vector2(-4, 0) * big, c + Vector2(-1, 3) * big, c + Vector2(4, -3) * big]), Hud.NIGHT, 2.0 * big)
		else: tac._text(ci, tac.f_mono, str(i + 1), c.x, c.y, roundi(12.0 * big), Hud.NIGHT)
		if named: tac._tag(ci, str(g.name), c.x, c.y + rr + 9.0 * big, big, col)
	if live and fight.sk != null:
		for q: Dictionary in fight.planes: var c: Vector2 = at.call(q.at.x, q.at.z); var d := Vector2(q.d.x, q.d.z); ci.draw_line(c - d * 7.0 * big, c + d * 7.0 * big, FOE, 3.0 * big); ci.draw_line(c - d.orthogonal() * 9.0 * big, c + d.orthogonal() * 9.0 * big, FOE, 3.0 * big)
		for m: Skirmish.Man in fight.sk.men.values():
			if not (m.e.alert or fight.mates.marked.has(m.e)): continue
			var c: Vector2 = at.call(m.e.pos.x, m.e.pos.z); var br := (6.0 if m.e.boss else 3.6) * big; ci.draw_circle(c, br + 1.2 * big, Color(0, 0, 0, 0.65)); ci.draw_circle(c, br, FOE)
			if m.e.boss: ci.draw_arc(c, br - 1.0, 0, TAU, 20, Color.WHITE, 1.6 * big)
		for m in fight.mates.men: var c: Vector2 = at.call(m.e.pos.x, m.e.pos.z); ci.draw_circle(c, 4.8 * big, Color(0, 0, 0, 0.65)); ci.draw_circle(c, 3.6 * big, PAL)
	tac.pals(ci, at, big)
	# you, and the way you look
	var me := Vector2(Field.START.x, Field.START.y) if not live else Vector2(tac.game.player.pos.x, tac.game.player.pos.z); var yaw: float = Field.START_YAW if not live else tac.game.player.yaw
	if not live and Assault.from > 0: var s0: Array = Assault.STARTS[Assault.from]; me = Vector2(s0[0], s0[1]); yaw = s0[2]
	var c0: Vector2 = at.call(me.x, me.y); var f := Vector2(-sin(yaw), -cos(yaw)); var n := f.orthogonal(); var fan := PackedVector2Array([c0])
	for i in 9: var a := deg_to_rad(-32.0 + 8.0 * i); fan.push_back(c0 + f.rotated(a) * 34.0 * big)
	ci.draw_colored_polygon(fan, Color(TacMap.ME, 0.22)); var tri := PackedVector2Array([c0 + f * 10.0 * big, c0 - f * 6.0 * big + n * 6.5 * big, c0 - f * 3.0 * big, c0 - f * 6.0 * big - n * 6.5 * big]); ci.draw_colored_polygon(tri, TacMap.ME); tri.push_back(tri[0]); ci.draw_polyline(tri, Color("0d1220"), 1.6 * big)
	ci.draw_rect(r, Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.5), false, maxf(1.0, 1.2 * u))
	# north, and how long fifty metres are
	var e := 9.0 * big; ci.draw_rect(Rect2(o.x + e, o.y + e, 30.0 * big, 34.0 * big), TacMap.CHIP); var m0 := o + Vector2(e + 12.0 * big, e + 17.0 * big); BaseMap._arrow(ci, m0 + Vector2(0, 11.0) * big, m0 - Vector2(0, 11.0) * big, TacMap.INKC, 1.8 * big, 6.0 * big); tac._text(ci, tac.f_mono, "N", m0.x + 10.0 * big, m0.y, roundi(11.0 * big), TacMap.INKC)
	var w := 50.0 * k; var foot := o.y + e + 27.0 * big; ci.draw_rect(Rect2(r.end.x - e - w - 16.0 * big, o.y + e, w + 16.0 * big, 27.0 * big), TacMap.CHIP); ci.draw_rect(Rect2(r.end.x - e - 8.0 * big - w, foot - 8.0 * big, w, 2.5 * big), TacMap.INKC); tac._text(ci, tac.f_mono, "50m", r.end.x - e - 8.0 * big, foot - 17.0 * big, roundi(11.0 * big), TacMap.INKC, "right")      # (up there: at the foot it lay over the second goal on a small phone)

static func legend() -> Array:
	return [["me", "나 · 바라보는 방향", TacMap.ME, ""], ["lz", "목표 · 1번부터 차례로", GO, "1"], ["lz", "이미 되찾은 곳", DONE, ""], ["en", "의무병 · 통신병", PAL, ""], ["en", str(KINDS[0][2]), FOE, ""], ["bo", "강하 대대장", FOE, ""], ["cr", "탄약 상자 · 탄약을 채움", AMMO, ""], ["al", "점선 · 다음 목표로 가는 차례", GO, ""]]
