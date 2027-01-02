class_name FieldMap
extends RefCounted
## The map of the base to be walked (1.110.0; Store.ST_FIELD): the base photographed straight from above in the game itself
## (tools/field/map.py; the sea is up, so is north), on it where you are and which way you look.

const PIC := "res://art/field/map.webp"
const HALF := 172.0                                                           # m from the middle to each side of what is shown (tools/field/map.py)
const NAMED := [["비상 활주로", -118.0, -154.0], ["생활관", 10.0, 126.0], ["급수탑", 44.0, 156.0], ["유류고", -150.0, 20.0], ["발칸 진지", 0.0, 0.0]]
static var _pic: Texture2D = null

static func pic() -> Texture2D:
	if _pic == null and ResourceLoader.exists(PIC): _pic = ImageTexture.create_from_image(load(PIC))
	return _pic
static func forget() -> void: _pic = null

static func draw(tac: TacMap, ci, r: Rect2) -> void:
	var o := r.position; var S := r.size.x; var k := S / (2.0 * HALF); var u := S / 600.0; var big := maxf(u, 1.0); var named := S >= 300.0
	var at := func(x: float, z: float) -> Vector2: return o + Vector2(clampf((x + HALF) * k, 4.0, S - 4.0), clampf((z + HALF) * k, 4.0, S - 4.0))
	var p := pic(); ci.draw_rect(r, Color(str(TacMap.THEME[Store.ST_FIELD].bg)))
	if p != null: ci.draw_texture_rect(p, r, false, Color(0.82, 0.84, 0.86))
	var live: bool = tac.game != null and tac.game.world != null and tac.game.world.field != null and tac.game.deployed
	if named:
		for q: Array in NAMED: var c: Vector2 = at.call(q[1], q[2]); tac._tag(ci, q[0], c.x, c.y, big * 0.92, Color("dfe3dd"))
	tac.pals(ci, at, big)
	# you, and the way you look
	var me := Vector2(Field.START.x, Field.START.y) if not live else Vector2(tac.game.player.pos.x, tac.game.player.pos.z); var yaw: float = Field.START_YAW if not live else tac.game.player.yaw
	var c0: Vector2 = at.call(me.x, me.y); var f := Vector2(-sin(yaw), -cos(yaw)); var n := f.orthogonal(); var fan := PackedVector2Array([c0])
	for i in 9: var a := deg_to_rad(-32.0 + 8.0 * i); fan.push_back(c0 + f.rotated(a) * 34.0 * big)
	ci.draw_colored_polygon(fan, Color(TacMap.ME, 0.22)); var tri := PackedVector2Array([c0 + f * 10.0 * big, c0 - f * 6.0 * big + n * 6.5 * big, c0 - f * 3.0 * big, c0 - f * 6.0 * big - n * 6.5 * big]); ci.draw_colored_polygon(tri, TacMap.ME); tri.push_back(tri[0]); ci.draw_polyline(tri, Color("0d1220"), 1.6 * big)
	ci.draw_rect(r, Color(236 / 255.0, 230 / 255.0, 216 / 255.0, 0.5), false, maxf(1.0, 1.2 * u))
	# north, and how long fifty metres are
	var e := 9.0 * big; ci.draw_rect(Rect2(o.x + e, o.y + e, 30.0 * big, 34.0 * big), TacMap.CHIP); var m0 := o + Vector2(e + 12.0 * big, e + 17.0 * big); BaseMap._arrow(ci, m0 + Vector2(0, 11.0) * big, m0 - Vector2(0, 11.0) * big, TacMap.INKC, 1.8 * big, 6.0 * big); tac._text(ci, tac.f_mono, "N", m0.x + 10.0 * big, m0.y, roundi(11.0 * big), TacMap.INKC)
	var w := 50.0 * k; var foot := o.y + e + 27.0 * big; ci.draw_rect(Rect2(r.end.x - e - w - 16.0 * big, o.y + e, w + 16.0 * big, 27.0 * big), TacMap.CHIP); ci.draw_rect(Rect2(r.end.x - e - 8.0 * big - w, foot - 8.0 * big, w, 2.5 * big), TacMap.INKC); tac._text(ci, tac.f_mono, "50m", r.end.x - e - 8.0 * big, foot - 17.0 * big, roundi(11.0 * big), TacMap.INKC, "right")      # (up there: at the foot it lay over the second goal on a small phone)

static func legend() -> Array:
	return [["me", "나 · 바라보는 방향", TacMap.ME, ""]]
