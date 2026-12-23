class_name LivingArt
extends RoomArt
## Stage 5-3's living room (5-4 until the yard went, 1.92.0) as it looks (1.90.0, B-85: the owner's guide "장난감 세계 거실(스테이지 5-4) 제작 지시서" and "이대로
## 스테이지5-4 만들어. 최고화질 3d 모델링과 최고화질 그래픽으로."), made the room's way, the kitchen's and the
## bathroom's (RoomArt, RoomKit) with the living room's own pieces and pictures (LivingTex): a family living room at dusk seen by
## a toy, about a sixteenth of a real one (a real centimetre 0.16 m):
##  round it: the oak parquet in herringbone, the walls' teal panelling to the dado rail and the cream plaster over it with its
##    faint gold damask, the picture rail, the crown under the ceiling and the skirting along the floor; the ceiling, its two
##    beams, its rose and the brass chandelier; the two west windows (their reveals, their frames of two panes by three, their
##    glass) and their wine velvet curtains on brass rods; the arch to the hall in the south wall, the hall past it (dim, the
##    stairs' foot, three photographs, the bathroom's door ajar at its end: stage 5-2's tiles' light), the baby gate across it;
##  north: the walnut media console on its tapered legs, what is on it (the soundbar, books, the walnut bowl and the shells by
##    it, a vase of dried grasses) and under it (a game console, its pads, boxed games, DVDs), the television on the wall, the
##    tower speakers, the LP crates stepped up to it, the toy basket in the corner, two paintings from the picture rail;
##  east: the grandfather clock, the two built-in bookshelves and their books (three hundred and more; the north one's flights
##    of books from board to board), the fireplace between them: its fieldstone chimney breast, its marble surround and walnut
##    mantel, its slate hearth and firebox, its fender, its logs, the candlesticks, photographs, the mirror over it, the fire
##    irons and the log basket;
##  west: the windows' deep sill and its cacti over the iron radiator, the window seat and its cushion, the monstera, the
##    mustard armchair and its throw, the side table and its lamp, the arc lamp, the gramophone, the floor vent;
##  the middle: the round wool rug, the coffee table on its turned legs, the tea set, a jigsaw half done, tulips in a jug, the
##    knitted pouf up its picture books, the spinning tops' stadium, the terracotta velvet sofa and its chaise, its blanket and
##    its cushions, the console table behind it;
##  south: the upright piano in black lacquer (its keys moving: LivingArt.white_key and black_key, ToyLiving._moving), its
##    candle sconces, its music desk with the waltz on it, its pedals; the metronome, the roses, the bench and its song books;
##  what moves (made once, ToyLiving puts them): the airship, its propeller, its pennant, the vent's ribbons, the bellows, the
##    piano's keys, the record, the clock's pendulum and hands.
## ToyLiving lays what stands in the way and calls these to draw what stands there, every piece inside its collider (a top drawn
## a little proud, a foot sunk into it a hand's breadth at most). Made once and kept (RoomArt.use("living"): the living room's
## own meshes, materials and light, RoomLight's living_light.res).

## the glare rule (stage 5 is not to dazzle, the owner's since 1.34.1; aim.tscn measures it): the low sun comes in flat and
## hits the walls square, so the cream plaster, the white trim, the ivory, the shades, the paper and the porcelain are capped
## lower than the bathroom's (0.78): no corner's colour lighter than this
const WHITE_CAP := 0.74
const CAPPED := ["plaster", "ivory", "shade", "paper", "glass_l", "ceramic", "paint", "marble", "cloth", "plastic", "sheet"]
## the parts drawn as one mesh a material (RoomArt.k), as the other rooms'; the walls stay their own (their shadows both ways:
## the sun is outside them) and so do the floor, the ceiling and the view out
const ONE := ["north", "east", "south", "west", "middle", "gimmicks"]

# the palette (the guide's §2.3)
const OAK_C := Color("a56b3c")
const WALNUT_C := Color("5a3722")
const CREAM_C := Color("e8d8bc")
const TEAL_C := Color("2e5753")
const BRASS_C := Color("c8a050")
const TERRACOTTA_C := Color("a4503a")
const MUSTARD_C := Color("c9972f")
const WINE_C := Color("6b2335")
const SLATE_C := Color("3b3f44")
const IVORY_C := Color("f1e9da")
const INDIGO_C := Color("26355e")
const RUST_C := Color("8c2f2a")
const GOLD_WARN := Color("e9c46a")
const TRIM_C := Color("e9dfcb")      # the painted trim: the crown, the picture rail, the casings, the window frames (capped)
const LACQUER_C := Color("0c0b0b")   # the piano: black lacquer
const IRON_C := Color("4a443d")
const GILT_C := Color("d9b45a")
const LEAF_C := Color("3e6b3a")
const PAGES_C := Color("e6dcc2")
const CLOTH_CS := [Color("6b2335"), Color("2b3f6b"), Color("2f5a3c"), Color("8a5a2b"), Color("a4503a"), Color("3c5f6e"), Color("5b3a5e"), Color("9a7b3a"), Color("7a2a22"), Color("24464a")]

# heights and places shared with ToyLiving and LivingFx
const SKIRT_H := 1.6                 # the skirting
const DADO_Y := 14.4                 # the dado rail's top: teal panels under it, plaster over it
const PANEL_D := 0.14                # the panelling's frame stands this far off the wall (its panels' fields 0.24)
const RAIL_Y := 37.0                 # the picture rail
const CROWN_FOOT := 42.4             # the crown's foot (RoomArt.CROWN, to the ceiling)
const ARCH_SPRING := 30.0            # the arch to the hall: its sides to here, its curve up to ToyLiving.ARCH[2]
const HALL := [-50.0, 70.0, -16.0, 92.0]   # the hall past the arch: x from, z from, x to, z to
const PROP_AT := Vector3(0.0, -0.55, -3.75)   # the airship's propeller (its node's place on the ship)
const FLAG_AT := Vector3(0.0, 6.75, -5.7)     # its pennant's pole, on its top fin's top edge
const PEND_PIVOT := 20.4             # the clock's pendulum hangs from here (y), its hands turn about DIAL_Y
const DIAL_Y := 25.6
const DIAL := [55.2, 60.8, 22.8, 31.2]   # its dial: x from, to, y from, to (the arch's top at y to)
const DIAL_Z := -0.24                # (the dial's face this far behind the clock's front, ToyLiving.CLOCK; its hands just before it)
const TV_SCREEN := [-9.2, 9.2, 15.8, 25.8, -69.15]   # the television's picture: x from, to, y from, to, z (LivingFx draws it)
const CHANDELIER_AT := Vector3(0.0, 46.0, -8.0)
const ROD_X := -67.0                 # the curtain rods (the marionettes' rails along them: ToyLiving.rails)
const BULB_Y := 39.9                 # the chandelier's candle bulbs

var bulbs := PackedVector3Array()    # the fairy lights' bulbs (the two strings and the garland): LivingFx draws and lights them
var flames := PackedVector3Array()   # the candles' flames (the candlesticks', the sconces'): LivingFx flickers them
var glows := []                      # [place, colour, size] of what glows (the lamps' shades, the chandelier's bulbs): LivingFx's halos

# ---------------- small things everything is made of ----------------
## (each kit keeps the turn it was last asked for with, RoomArt.k: all of them back to none, as BathArt's)
func _un() -> void:
	xf = Transform3D.IDENTITY
	for kit: RoomKit in kits.values():
		if not kit.ident: kit.set_xf(xf)
func beam(p0: Vector3, p1: Vector3, w: float, h: float, c: Color, m := "wood") -> void:
	super(p0, p1, w, h, c, m); _un()
static func _h(a: float, b := 0.0) -> float: return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)
## the round things' segments by their radius (the guide's quality floor: 16, 24, 32, 48)
static func segs(r: float) -> int: return 16 if r < 0.5 else (24 if r < 2.0 else (32 if r < 6.0 else 48))
static func _rr(c: Vector2, hx: float, hz: float, r: float, n := 5) -> PackedVector2Array: return BathArt._rr(c, hx, hz, r, n)
static func _curve(pts: Array, m := 6) -> PackedVector3Array: return BathArt._curve(pts, m)
static func _rect(kit: RoomKit, axis: int, at: float, a0: float, a1: float, y0: float, y1: float, s: float, col: Color, top_c := Color(0, 0, 0, 0)) -> void:
	BathArt._rect(kit, axis, at, a0, a1, y0, y1, s, col, top_c)
static func _plate(kit: RoomKit, c: Vector3, hx: float, hz: float, r: float, y0: float, y1: float, col: Color, bev := 0.0, under := false, top_c := Color(0, 0, 0, 0)) -> void:
	BathArt._plate(kit, c, hx, hz, r, y0, y1, col, bev, under, top_c)
## a box turned: its middle at 'at', its x along bx_, its y along by_ (h: its half sizes along them and their cross)
func _obox(m: String, at: Vector3, bx_: Vector3, by_: Vector3, h: Vector3, col: Color, det := false, bev := 0.0) -> void:
	var X := bx_.normalized(); var Y := (by_ - X * by_.dot(X)).normalized(); xf = Transform3D(Basis(X, Y, X.cross(Y)), at)
	k(m, det).box(-h, h, col, 0, bev); _un()
## a turned outline (r, y) along d from 'at' (a lathe laid any way)
func _olathe(m: String, at: Vector3, d: Vector3, prof: PackedVector2Array, col: Color, n := 12, det := false) -> void:
	xf = toward(d, at); k(m, det).lathe(Vector3.ZERO, prof, col, n); _un()
## a rod (a tube along a smooth path through these points), r round
func _rod(m: String, pts: Array, r: float, col: Color, n := 10, det := false, caps := true) -> void:
	k(m, det).tube(_curve(pts, 6) if pts.size() > 2 else PackedVector3Array(pts), r, col, n, caps)
## a molding's section (Vector2(out from the wall, up)) run along a wall: from a to b (on the wall's plane, y 0), its face out
## along 'out'; ea, eb: at a corner, the other wall's 'out' (its ends mitred to meet it)
func _molding(m: String, a: Vector3, b: Vector3, out: Vector3, shape: Array, col: Color, y0 := 0.0, ea := Vector3.ZERO, eb := Vector3.ZERO) -> void:
	var ra := PackedVector3Array(); var rb := PackedVector3Array()
	for q: Vector2 in shape: ra.push_back(a + (out + ea) * q.x + Vector3.UP * (y0 + q.y)); rb.push_back(b + (out + eb) * q.x + Vector3.UP * (y0 + q.y))
	var along := b - a; var o2 := out.cross(Vector3.UP)
	k(m).grid([ra, rb] if o2.dot(along) < 0.0 else [rb, ra], col)
## a flat outline (x, z) at y, its face up or down (RoomArt.flat_poly)
static func _flat(kit: RoomKit, poly: PackedVector2Array, y: float, col: Color, up := true) -> void: flat_poly(kit, poly, y, col, up)
## a vertical quad from a to b (on the floor's plane), y0 to y1, facing n, its picture in metres along it and up
static func _wall_q(kit: RoomKit, a: Vector3, b: Vector3, y0: float, y1: float, n: Vector3, c0: Color, c1 := Color(0, 0, 0, 0)) -> void:
	var u := (b - a).length(); var ct := c0 if c1.a == 0.0 else c1
	var da := Vector2(a.x, a.z).dot(Vector2(b.x - a.x, b.z - a.z).normalized())
	quad4(kit, Vector3(a.x, y0, a.z), Vector3(b.x, y0, b.z), Vector3(b.x, y1, b.z), Vector3(a.x, y1, a.z), n, c0, c0, ct, ct, Vector2(da, -y0), Vector2(da + u, -y0), Vector2(da + u, -y1), Vector2(da, -y1))

# ---------------- the walls round the room: what runs along each, where ----------------
## each wall: [its start, its end, its face (into the room)]; 0 north, 1 east, 2 south, 3 west
const WALLS := [[Vector3(-70, 0, -70), Vector3(70, 0, -70), Vector3(0, 0, 1)], [Vector3(70, 0, -70), Vector3(70, 0, 70), Vector3(-1, 0, 0)],
	[Vector3(70, 0, 70), Vector3(-70, 0, 70), Vector3(0, 0, -1)], [Vector3(-70, 0, 70), Vector3(-70, 0, -70), Vector3(1, 0, 0)]]
## the stretches along each wall (as its start to its end, in metres from its start) where the skirting, the panelling and the
## dado rail run: not behind the bookshelves and the chimney breast, nor through the arch
const RUNS := [[[0.0, 140.0]], [[0.0, 12.0], [42.0, 48.0], [92.0, 98.0], [128.0, 140.0]], [[0.0, 90.0], [116.0, 140.0]], [[0.0, 140.0]]]

# ---------------- the living room's shell ----------------
## the room round you: the parquet, the ceiling and its beams and chandelier, the walls (panelled, railed, plastered, crowned),
## the windows and their curtains, the arch and the hall past it
func living_shell() -> void:
	ceil_shadow = true   # (the sun 12.6 degrees up: through a ceiling casting none it lit the east wall over the bookcases)
	_lfloor(); _lceiling(); _lwalls(); _lwindows(); _lhall()

func _lfloor() -> void:
	if not keep: return
	region = "floor"; var rows := []; var uvs := []; var n := 14; var s := sqrt(0.5)
	for j in n + 1:   # (rows along z, each along x: its face looks up; its picture turned 45 degrees, as herringbone is laid)
		var row := PackedVector3Array(); var ur := PackedVector2Array()
		for i in n + 1:
			var p := Vector3(-HALF + 2.0 * HALF * i / n, 0.0, -HALF + 2.0 * HALF * j / n); row.push_back(p); ur.push_back(Vector2(p.x + p.z, p.z - p.x) * s)
		rows.push_back(row); uvs.push_back(ur)
	k("parquet").grid(rows, func(r: int, c: int) -> Color:
		var e := minf(minf(r, n - r), minf(c, n - c)) / 2.0   # (a little darker by the walls)
		return Color(1, 1, 1).darkened(0.12 * (1.0 - minf(e, 1.0))), uvs)

func _lceiling() -> void:
	if not keep: return
	region = "ceil"; var rows := []; var n := 10; var cc := IVORY_C.darkened(0.08)
	for i in n + 1:   # (rows along x, each along z: its face looks down)
		var row := PackedVector3Array()
		for j in n + 1: row.push_back(Vector3(-HALF + 2.0 * HALF * i / n, TOP, -HALF + 2.0 * HALF * j / n))
		rows.push_back(row)
	k("plaster").grid(rows, func(r: int, c: int) -> Color:
		var e := minf(minf(r, n - r), minf(c, n - c)) / (n / 2.0)
		return cc.darkened(0.16 * (1.0 - e)))
	# the two beams across it (their undersides ToyLiving.BEAM_Y: the marionettes' bars run under them), their brackets
	region = "walls"; var kw := k("walnut"); var bc := OAK_C.darkened(0.32)
	for x: float in [-22.0, 26.0]:
		kw.box(Vector3(x - 1.1, ToyLiving.BEAM_Y, -HALF), Vector3(x + 1.1, TOP, HALF), bc, 2, 0.12, Vector2(x, 0.0), 4)
		for z: float in [-HALF + 0.01, HALF - 0.01]:
			var s := 1.0 if z < 0.0 else -1.0
			kw.box(Vector3(x - 0.9, ToyLiving.BEAM_Y - 1.6, z - (0.0 if s > 0.0 else 1.8)), Vector3(x + 0.9, ToyLiving.BEAM_Y, z + (1.8 if s > 0.0 else 0.0)), bc.darkened(0.08), 1, 0.1)
		for z: float in [-40.0, -5.0, 30.0]:   # (an iron strap round it here and there)
			k("iron").box(Vector3(x - 1.16, ToyLiving.BEAM_Y - 0.05, z - 0.25), Vector3(x + 1.16, TOP, z + 0.25), IRON_C, 0, 0.03)
		# the marionettes' track under it (ToyLiving.rails: their rings ride it), on a thin web up to the beam, a ball at each end
		var ty := ToyLiving.BEAM_RAIL_Y
		_rod("brass", [Vector3(x, ty, -41.0), Vector3(x, ty, 31.0)], ToyLiving.RAIL_R, BRASS_C, 10)
		k("brass").box(Vector3(x - 0.015, ty, -41.0), Vector3(x + 0.015, ToyLiving.BEAM_Y, 31.0), BRASS_C.darkened(0.15), 0, 0.0)
		for z: float in [-41.0, 31.0]: k("brass").ball(Vector3(x, ty, z), Vector3.ONE * 0.16, BRASS_C, 10, 6)
	# the crown and the picture rail along the walls
	_trim(CROWN, [0, 1, 2, 3])
	region = "middle"; _chandelier()

## the brass chandelier over the rug: its plaster rose on the ceiling, its chain, its turned stem, six S-scrolled arms each with a
## candle and its flame-shaped bulb, six crystal drops hung from each arm, a finial under it
func _chandelier() -> void:
	var C := CHANDELIER_AT; var kb := k("brass"); var kp := k("plaster")
	kp.lathe(Vector3(C.x, TOP, C.z), PackedVector2Array([Vector2(3.6, 0.0), Vector2(3.5, -0.18), Vector2(3.0, -0.3), Vector2(2.4, -0.32), Vector2(2.2, -0.45), Vector2(1.4, -0.5), Vector2(1.2, -0.62), Vector2(0.0, -0.7)]), IVORY_C.darkened(0.06), 32)
	for i in 16:   # (the rose's leaves round it)
		var a := TAU * i / 16.0; var p := Vector3(C.x + cos(a) * 2.8, TOP - 0.34, C.z + sin(a) * 2.8)
		kp.ball(p, Vector3(0.5, 0.12, 0.5), IVORY_C.darkened(0.1), 6, 3)
	var y := TOP - 0.7
	var link := _curve([Vector3(0, 0.2, 0), Vector3(0.12, 0.15, 0), Vector3(0.14, 0.0, 0), Vector3(0.12, -0.15, 0), Vector3(0, -0.2, 0), Vector3(-0.12, -0.15, 0), Vector3(-0.14, 0.0, 0), Vector3(-0.12, 0.15, 0), Vector3(0, 0.2, 0)], 2)
	for i in 12:   # (the chain: links turned each to the next)
		xf = Transform3D(Basis(Vector3.UP, PI * 0.5 * (i % 2)), Vector3(C.x, y - i * 0.4 - 0.2, C.z))
		k("brass").tube(link, 0.045, BRASS_C, 4)
	_un()
	var top := y - 12 * 0.4   # (40.5: the stem from here down)
	kb.lathe(Vector3(C.x, top - 2.6, C.z), PackedVector2Array([Vector2(0.0, -0.9), Vector2(0.18, -0.85), Vector2(0.3, -0.6), Vector2(0.22, -0.35), Vector2(0.55, -0.2), Vector2(0.62, 0.0), Vector2(0.45, 0.25),
		Vector2(0.3, 0.6), Vector2(0.42, 0.9), Vector2(0.25, 1.2), Vector2(0.22, 1.8), Vector2(0.38, 2.0), Vector2(0.2, 2.3), Vector2(0.14, 2.6)]), BRASS_C, 20)
	var kg := k("glow"); var kc := k("glass"); var ki := k("ivory")
	for i in 6:
		var a := TAU * i / 6.0 + PI / 6.0; var d := Vector3(cos(a), 0.0, sin(a))
		var o := Vector3(C.x, top - 2.4, C.z)
		var arm := [o + d * 0.4, o + d * 1.6 + Vector3(0, -0.5, 0), o + d * 3.2 + Vector3(0, -0.4, 0), o + d * 4.4 + Vector3(0, 0.3, 0), o + d * 4.9 + Vector3(0, 1.0, 0)]
		var ac := _curve(arm, 6)
		kb.tube(ac, 0.13, BRASS_C, 8, true)
		kb.tube(_curve([o + d * 1.2 + Vector3(0, -0.45, 0), o + d * 0.9 + Vector3(0, -1.0, 0), o + d * 0.4 + Vector3(0, -0.9, 0)], 4), 0.07, BRASS_C, 8, true)   # (its scroll under)
		var cup := o + d * 4.9 + Vector3(0, 1.0, 0)
		kb.lathe(cup, PackedVector2Array([Vector2(0.0, -0.15), Vector2(0.35, -0.08), Vector2(0.62, 0.05), Vector2(0.66, 0.12), Vector2(0.24, 0.12)]), BRASS_C, 16)
		ki.lathe(cup + Vector3(0, 0.1, 0), PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.2, 1.05), Vector2(0.0, 1.1)]), IVORY_C, 10)
		var b := cup + Vector3(0, 1.45, 0)
		kg.lathe(b, PackedVector2Array([Vector2(0.0, -0.3), Vector2(0.16, -0.22), Vector2(0.21, 0.0), Vector2(0.14, 0.22), Vector2(0.05, 0.42), Vector2(0.0, 0.5)]), Color(0.96, 0.84, 0.6), 12)
		glows.push_back([b, Color("ffd59a"), 1.2])
		for q in 6:   # (its crystal drops: hung along the arm, each on a short pin)
			var t := 0.25 + 0.13 * q; var p: Vector3 = ac[int(t * (ac.size() - 1))] + Vector3(0, -0.32, 0)
			kb.tube(PackedVector3Array([p + Vector3(0, 0.3, 0), p + Vector3(0, 0.06, 0)]), 0.02, BRASS_C, 4)
			kc.lathe(p + Vector3(0, -0.5, 0), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.12, 0.2), Vector2(0.17, 0.38), Vector2(0.09, 0.5), Vector2(0.0, 0.56)]), Color("dfe6ea"), 6, false)
	kb.lathe(Vector3(C.x, top - 3.9, C.z), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.2, 0.2), Vector2(0.12, 0.5), Vector2(0.26, 0.7), Vector2(0.14, 1.0)]), BRASS_C, 16)
	# the marionettes' hoop round it (ToyLiving.rails: their rings ride it), on six spokes from a collar on the stem, between
	# the arms
	var hc := ToyLiving.CHANDELIER; var hr := ToyLiving.CHANDELIER_R; var hoop := PackedVector3Array()
	for i in 73: var a := TAU * i / 72.0; hoop.push_back(hc + Vector3(cos(a), 0.0, sin(a)) * hr)
	kb.tube(hoop, ToyLiving.RAIL_R, BRASS_C, 8)
	var col := Vector3(C.x, top - 0.25, C.z)
	kb.lathe(col, PackedVector2Array([Vector2(0.0, -0.18), Vector2(0.3, -0.16), Vector2(0.36, 0.0), Vector2(0.3, 0.16), Vector2(0.0, 0.18)]), BRASS_C, 16)
	for i in 6:
		var a := TAU * i / 6.0; var d := Vector3(cos(a), 0.0, sin(a))
		kb.tube(_curve([col + d * 0.3, hc + d * 4.5 + Vector3(0, 0.9, 0), hc + d * (hr - 0.06) + Vector3(0, 0.04, 0)], 4), 0.05, BRASS_C, 6, true)
		kb.ball(hc + d * (hr - 0.06), Vector3.ONE * 0.11, BRASS_C, 8, 5)

## the walls: the skirting, the teal panelling to the dado and its rail, the plaster over it (holes for the windows and the
## arch), the picture rail
func _lwalls() -> void:
	if not keep: return
	region = "walls"
	const SKIRT := [Vector2(0.3, 0.0), Vector2(0.3, 1.05), Vector2(0.27, 1.15), Vector2(0.23, 1.28), Vector2(0.21, 1.4), Vector2(0.18, 1.48), Vector2(0.17, SKIRT_H), Vector2(PANEL_D, SKIRT_H)]
	const DADO := [Vector2(PANEL_D, -0.9), Vector2(0.2, -0.85), Vector2(0.24, -0.7), Vector2(0.32, -0.55), Vector2(0.42, -0.35), Vector2(0.44, -0.12), Vector2(0.36, -0.02), Vector2(0.0, 0.0)]
	const PIC := [Vector2(0.0, -0.4), Vector2(0.16, -0.36), Vector2(0.24, -0.18), Vector2(0.26, 0.0), Vector2(0.18, 0.12), Vector2(0.0, 0.16)]
	var tc := TEAL_C.darkened(0.12)
	for wi in 4:
		var W: Array = WALLS[wi]; var a: Vector3 = W[0]; var b: Vector3 = W[1]; var out: Vector3 = W[2]; var d := (b - a).normalized()
		var L := (b - a).length(); var o0: Vector3 = WALLS[(wi + 3) % 4][2]; var o1: Vector3 = WALLS[(wi + 1) % 4][2]
		for run: Array in RUNS[wi]:
			var p0 := a + d * float(run[0]); var p1 := a + d * float(run[1])
			var ea := o0 if float(run[0]) < 0.01 else Vector3.ZERO; var eb := o1 if float(run[1]) > L - 0.01 else Vector3.ZERO
			_molding("wainscot", p0, p1, out, SKIRT, tc, 0.0, ea, eb)
			_molding("wainscot", p0, p1, out, DADO, TEAL_C.lightened(0.04), DADO_Y, ea, eb)
			_panels(p0, p1, out)
		_molding("paint", a, b, out, PIC, TRIM_C, RAIL_Y, o0, o1)
	# the plaster over the dado, round the windows and over the arch
	var kp := k("plaster")
	for wi in 4:
		var W: Array = WALLS[wi]; var a: Vector3 = W[0]; var b: Vector3 = W[1]; var out: Vector3 = W[2]
		var holes := []   # (along the wall from its start: [from, to, y from, y to])
		if wi == 3:
			for A: Array in [ToyLiving.WINDOW_A, ToyLiving.WINDOW_B]: holes.push_back([70.0 - float(A[3]), 70.0 - float(A[1]), DADO_Y, ToyLiving.GLASS_TOP])
		elif wi == 2: holes.push_back([70.0 - float(ToyLiving.ARCH[1]), 70.0 - float(ToyLiving.ARCH[0]), 0.0, float(ToyLiving.ARCH[2])])
		_plaster(kp, a, b, out, holes)
## the plaster of a wall from the dado to the crown's foot, round its holes (each [along from, along to, y from, y to])
func _plaster(kp: RoomKit, a: Vector3, b: Vector3, out: Vector3, holes: Array) -> void:
	var d := (b - a).normalized(); var L := (b - a).length(); var cuts := [0.0, L]
	for h: Array in holes: cuts.push_back(h[0]); cuts.push_back(h[1])
	cuts.sort()
	for i in cuts.size() - 1:
		var u0: float = cuts[i]; var u1: float = cuts[i + 1]
		if u1 - u0 < 0.01: continue
		var spans := [[DADO_Y, CROWN_FOOT]]   # (over a hole: what is over it, and under it down to the dado)
		for h: Array in holes:
			if u0 >= float(h[0]) - 0.01 and u1 <= float(h[1]) + 0.01:
				spans = [[float(h[3]), CROWN_FOOT]]
				if float(h[2]) > DADO_Y + 0.01: spans.push_back([DADO_Y, float(h[2])])
		for sp: Array in spans:
			var y0: float = sp[0]; var y1: float = sp[1]
			var p0 := a + d * u0; var p1 := a + d * u1
			var hs := [y0]
			for hh: float in [24.0, 34.0]:
				if hh > y0 + 0.01 and hh < y1 - 0.01: hs.push_back(hh)
			hs.push_back(y1)
			for j in hs.size() - 1:
				var ya: float = hs[j]; var yb: float = hs[j + 1]
				var ca := CREAM_C.darkened(0.1 * (1.0 - smoothstep(DADO_Y, 40.0, ya))); var cb := CREAM_C.darkened(0.1 * (1.0 - smoothstep(DADO_Y, 40.0, yb)))
				_wall_q(kp, p0, p1, ya, yb, out, ca, cb)
## the panelling's raised panels between a and b (a frame round them, each panel's field raised over its bevels), about 8 m each
func _panels(a: Vector3, b: Vector3, out: Vector3) -> void:
	var kw := k("wainscot"); var d := (b - a).normalized(); var L := (b - a).length(); var n := maxi(int(round(L / 8.5)), 1)
	var st := 0.9; var y0 := SKIRT_H; var y1 := DADO_Y - 0.9; var r0 := y0 + 0.9; var r1 := y1 - 0.9
	var f := out * PANEL_D; var fc := TEAL_C; var fd := TEAL_C.darkened(0.1)
	_wall_q(kw, a + f, b + f, y0, r0, out, fd, fc); _wall_q(kw, a + f, b + f, r1, y1, out, fc)
	var pw := (L - st * (n + 1)) / n
	for i in n + 1:
		var u := i * (pw + st); _wall_q(kw, a + d * u + f, a + d * (u + st) + f, r0, r1, out, fc)
	for i in n:   # (the panel: its four bevels from the frame up to its field, the field)
		var u0 := st + i * (pw + st); var u1 := u0 + pw; var bv := 0.5
		var A0 := a + d * u0 + f; var A1 := a + d * u1 + f; var B0 := a + d * (u0 + bv) + out * 0.24; var B1 := a + d * (u1 - bv) + out * 0.24
		var lit := fc.lightened(0.06); var dk := fc.darkened(0.12)
		quad4(kw, Vector3(A0.x, r0, A0.z), Vector3(A1.x, r0, A1.z), Vector3(B1.x, r0 + bv, B1.z), Vector3(B0.x, r0 + bv, B0.z), (out + Vector3.DOWN * 0.0 + Vector3.UP * 0.8).normalized(), lit, lit, lit, lit)
		quad4(kw, Vector3(B0.x, r1 - bv, B0.z), Vector3(B1.x, r1 - bv, B1.z), Vector3(A1.x, r1, A1.z), Vector3(A0.x, r1, A0.z), (out + Vector3.DOWN * 0.8).normalized(), dk, dk, dk, dk)
		quad4(kw, Vector3(A0.x, r0, A0.z), Vector3(B0.x, r0 + bv, B0.z), Vector3(B0.x, r1 - bv, B0.z), Vector3(A0.x, r1, A0.z), (out + d * 0.8).normalized(), fc, fc, fc, fc)
		quad4(kw, Vector3(B1.x, r0 + bv, B1.z), Vector3(A1.x, r0, A1.z), Vector3(A1.x, r1, A1.z), Vector3(B1.x, r1 - bv, B1.z), (out - d * 0.8).normalized(), dk, dk, dk, dk)
		_wall_q(kw, B0, B1, r0 + bv, r1 - bv, out, fd, fc.lightened(0.03))

## the two windows in the west wall: their reveals, their frames and glazing bars (two panes across, three up: the sun's pattern
## on the floor is theirs), their glass; their casings; the curtains on their brass rods
func _lwindows() -> void:
	if not keep: return
	region = "walls"
	var kp := k("paint"); var kq := k("plaster"); var X := -HALF; var D := 1.4; var y0 := DADO_Y; var y1 := ToyLiving.GLASS_TOP
	for A: Array in [ToyLiving.WINDOW_A, ToyLiving.WINDOW_B]:
		var z0: float = A[1]; var z1: float = A[3]
		# the reveal (the wall's depth round the glass) and its head
		_wall_q(kq, Vector3(X - D, 0, z0), Vector3(X, 0, z0), y0, y1, Vector3(0, 0, 1), CREAM_C.darkened(0.15))
		_wall_q(kq, Vector3(X, 0, z1), Vector3(X - D, 0, z1), y0, y1, Vector3(0, 0, -1), CREAM_C.darkened(0.15))
		kq.quad(Vector3(X - D, y1, z0), Vector3(X, y1, z0), Vector3(X, y1, z1), Vector3(X - D, y1, z1), Vector3.DOWN, CREAM_C.darkened(0.22))
		kp.quad(Vector3(X - D, y0, z0), Vector3(X, y0, z0), Vector3(X, y0, z1), Vector3(X - D, y0, z1), Vector3.UP, TRIM_C.darkened(0.06))
		# the frame: its outer members, the glazing bars (one up the middle, two across), their sashes' meeting rail
		var fx0 := X - D + 0.15; var fx1 := X - D + 0.75; var zm := (z0 + z1) * 0.5; var h3 := (y1 - y0) / 3.0
		for b: Array in [[z0, z0 + 0.8, y0, y1], [z1 - 0.8, z1, y0, y1], [z0, z1, y1 - 0.8, y1], [z0, z1, y0, y0 + 0.9]]:
			kp.box(Vector3(fx0, b[2], b[0]), Vector3(fx1, b[3], b[1]), TRIM_C, 0, 0.12)
		kp.box(Vector3(fx0 + 0.08, y0, zm - 0.22), Vector3(fx1 - 0.05, y1, zm + 0.22), TRIM_C, 0, 0.08)
		for j in [1, 2]:
			var yy: float = y0 + h3 * j; kp.box(Vector3(fx0 + 0.08, yy - 0.2, z0), Vector3(fx1 - 0.05, yy + 0.2, z1), TRIM_C, 0, 0.08)
		kp.box(Vector3(fx0 - 0.05, y0 + h3 * 2.0 - 0.35, z0 + 0.8), Vector3(fx1 + 0.1, y0 + h3 * 2.0 + 0.35, z1 - 0.8), TRIM_C.darkened(0.04), 0, 0.1)
		# the glass (see-through: the dusk behind it is LivingFx's sky card), a catch on the meeting rail
		k("glass_l").quad(Vector3(fx0 + 0.3, y0, z0), Vector3(fx0 + 0.3, y0, z1), Vector3(fx0 + 0.3, y1, z1), Vector3(fx0 + 0.3, y1, z0), Vector3.RIGHT, Color(0.78, 0.84, 0.9, 0.1))
		k("brass").box(Vector3(fx1 + 0.05, y0 + h3 * 2.0 + 0.3, zm - 0.6), Vector3(fx1 + 0.35, y0 + h3 * 2.0 + 0.5, zm + 0.6), BRASS_C, 0, 0.06)
		# the casing round it on the wall, its head tucked under the picture rail, a cap over it
		var e := 1.3; var eh := 0.65
		for bb: Array in [[z0 - e, z0, y0, y1 + eh], [z1, z1 + e, y0, y1 + eh], [z0 - e, z1 + e, y1, y1 + eh]]:
			kp.box(Vector3(X - 0.02, bb[2], bb[0]), Vector3(X + 0.28, bb[3], bb[1]), TRIM_C, 0, 0.1)
		kp.box(Vector3(X - 0.02, y1 + eh - 0.22, z0 - e - 0.25), Vector3(X + 0.38, y1 + eh, z1 + e + 0.25), TRIM_C.lightened(0.03), 0, 0.08)
		# the curtains: a brass rod on its brackets (the marionettes ride it: ToyLiving.rails), its rings, its ball finials; two
		# wine velvet curtains drawn back to the sides, tied back with gold rope, pooled on the floor
		var rz0 := z0 - 4.0; var rz1 := z1 + 4.0; var rx := ROD_X; var ry := ToyLiving.ROD_Y
		_rod("brass", [Vector3(rx, ry, rz0), Vector3(rx, ry, rz1)], 0.26, BRASS_C, 16)
		for z: float in [rz0 + 0.6, rz1 - 0.6]:
			k("brass").box(Vector3(X, ry - 0.2, z - 0.15), Vector3(rx, ry + 0.15, z + 0.15), BRASS_C.darkened(0.1), 0, 0.05)
			_olathe("brass", Vector3(X + 0.01, ry, z), Vector3.RIGHT, PackedVector2Array([Vector2(0.5, 0.0), Vector2(0.5, 0.12), Vector2(0.18, 0.2), Vector2(0.0, 0.22)]), BRASS_C, 16)
		for z: float in [rz0 - 0.5, rz1 + 0.5]:
			k("brass").ball(Vector3(rx, ry, z), Vector3(0.55, 0.55, 0.55), BRASS_C, 16, 10)
		_lcurtain(rz0 + 0.3, z0 + 0.6, z0 - 0.15, rx, ry, 0.0)
		_lcurtain(rz1 - 0.3, z1 - 0.6, z1 + 0.15, rx, ry, 1.0)
## a velvet curtain from its rod at y ry, along it from za (by the bracket) to zb (gathered toward the window's edge), drawn back:
## its folds from its rings, narrowed at its tie-back, flaring to the floor and pooled there (never past 'limit' under its
## tie-back: the sill and the seat are there)
func _lcurtain(za: float, zb: float, limit: float, x: float, ry: float, ph: float) -> void:
	var kv := k("drape"); var folds := 8; var m := folds * 2; var rows := []   # (velvet whose fall breathes: RoomArt.DRAPE_SWAY)
	var ys := [ry - 0.3, ry - 3.0, ry - 8.0, ry - 14.0, 21.5, 20.0, 18.4, 14.0, 9.0, 4.0, 1.2, 0.35, 0.05]
	var side := signf(zb - za); var w_top := absf(zb - za); var w_most := absf(limit - za)
	for y: float in ys:
		var t := 1.0 - clampf((y - 20.0) / (ry - 20.0), 0.0, 1.0)   # (0 at the rod, 1 at the tie-back)
		var w: float
		if y >= 20.0: w = lerpf(w_top, 1.5, pow(t, 1.6))
		else: w = minf(lerpf(1.5, 3.4, clampf((20.0 - y) / 19.0, 0.0, 1.0)) + (0.6 if y < 0.6 else 0.0), w_most)
		var depth := lerpf(0.5, 0.22, clampf(t * 1.2, 0.0, 1.0)) if y >= 20.0 else lerpf(0.26, 0.55, clampf((20.0 - y) / 19.0, 0.0, 1.0))
		var row := PackedVector3Array()
		for i in m + 1:
			var u := float(i) / m; var z := za + side * u * w
			var fx := depth * cos(u * folds * TAU + ph * 2.3) * (0.4 + 0.6 * sin(u * PI))   # (cos: its columns on the folds' crests and troughs; a sine had the first curtain flat)
			var pool := 1.4 * (1.0 - y / 0.6) if y < 0.6 else 0.0
			row.push_back(Vector3(x + fx + pool, y, z))
		rows.push_back(row)
	kv.grid(rows, func(r: int, c: int) -> Color:
		var u := float(c) / m; var lit := 0.5 + 0.5 * cos(u * folds * TAU + ph * 2.3 + 1.2)
		return WINE_C.darkened(0.18 * (1.0 - lit) + 0.06 * float(r) / ys.size()), [], true)
	for i in 9: _torus("brass", Vector3(x, ry, za + side * (0.2 + i * (w_top - 0.4) / 8.0)), Vector3(0, 0, 1), 0.42, 0.06, BRASS_C, 10)   # (its rings on the rod)
	# its tie-back: a gold rope round its waist to a hook on the wall, a tassel from it
	var tz := za + side * 0.75
	_rod("cloth", [Vector3(-HALF + 0.1, 20.0, tz - side * 0.8), Vector3(x + 0.5, 20.1, tz - side * 0.85), Vector3(x + 0.6, 19.9, tz + side * 0.85), Vector3(-HALF + 0.1, 19.8, tz + side * 0.9)], 0.12, GILT_C, 8)
	_olathe("brass", Vector3(-HALF + 0.01, 19.9, tz), Vector3.RIGHT, PackedVector2Array([Vector2(0.35, 0.0), Vector2(0.35, 0.1), Vector2(0.12, 0.25), Vector2(0.0, 0.3)]), BRASS_C, 12)
	k("cloth").lathe(Vector3(x + 0.55, 17.4, tz + side * 0.95), PackedVector2Array([Vector2(0.0, 2.0), Vector2(0.18, 1.85), Vector2(0.14, 1.5), Vector2(0.32, 1.2), Vector2(0.48, 0.2), Vector2(0.3, 0.0), Vector2(0.0, 0.0)]), GILT_C.darkened(0.1), 12)
## a ring (a torus) at c, its axis along 'ax', R round, its tube r thick
func _torus(m: String, c: Vector3, ax: Vector3, R: float, r: float, col: Color, n := 12, sides := 4) -> void:
	var path := PackedVector3Array(); var t0 := toward(ax, c)
	for i in n + 1: var a := TAU * i / n; path.push_back(t0 * Vector3(cos(a) * R, 0.0, sin(a) * R))
	k(m).tube(path, r, col, sides)

## the hall past the arch (dim: out of the evening's light), its floor, its walls and ceiling, the foot of the stairs, three
## photographs on its wall, and at its end the bathroom's door ajar, the tiles' light from it on the floor (stage 5-2)
func _lhall() -> void:
	if not keep: return
	region = "far"; var H := HALL; var x0: float = H[0]; var z0: float = H[1]; var x1: float = H[2]; var z1: float = H[3]
	var dim := 0.42; var kf := k("far_parquet"); var kp := k("far_plaster"); var kw := k("far_wainscot")
	var rows := []; var uvs := []
	for j in 5:
		var row := PackedVector3Array(); var ur := PackedVector2Array()
		for i in 5:
			var p := Vector3(lerpf(x0, x1, i / 4.0), 0.0, lerpf(z0, z1, j / 4.0)); row.push_back(p); ur.push_back(Vector2(p.x + p.z, p.z - p.x) * sqrt(0.5))
		rows.push_back(row); uvs.push_back(ur)
	kf.grid(rows, Color(dim, dim * 0.98, dim * 0.95), uvs)
	for s: Array in [[x0, 1.0], [x1, -1.0]]:
		var x: float = s[0]; var n := Vector3(s[1], 0, 0)
		_wall_q(kp, Vector3(x, 0, z1 if s[1] > 0.0 else z0), Vector3(x, 0, z0 if s[1] > 0.0 else z1), DADO_Y, TOP, n, CREAM_C.darkened(0.62), CREAM_C.darkened(0.7))
		_wall_q(kw, Vector3(x, 0, z1 if s[1] > 0.0 else z0), Vector3(x, 0, z0 if s[1] > 0.0 else z1), 0.0, DADO_Y, n, TEAL_C.darkened(0.55))
	_wall_q(kp, Vector3(x0, 0, z1), Vector3(-37.0, 0, z1), 0.0, TOP, Vector3(0, 0, -1), CREAM_C.darkened(0.66))
	_wall_q(kp, Vector3(-27.0, 0, z1), Vector3(x1, 0, z1), 0.0, TOP, Vector3(0, 0, -1), CREAM_C.darkened(0.66))
	_wall_q(kp, Vector3(-37.0, 0, z1), Vector3(-27.0, 0, z1), 24.0, TOP, Vector3(0, 0, -1), CREAM_C.darkened(0.66))
	kp.quad(Vector3(x0, TOP, z0), Vector3(x1, TOP, z0), Vector3(x1, TOP, z1), Vector3(x0, TOP, z1), Vector3.DOWN, CREAM_C.darkened(0.72))
	# the bathroom's door ajar at its end: its doorway's light (the bathroom's tiles, sea green), the door swung in, its handle
	k("glow").quad(Vector3(-37.0, 0.0, z1 + 0.5), Vector3(-27.0, 0.0, z1 + 0.5), Vector3(-27.0, 24.0, z1 + 0.5), Vector3(-37.0, 24.0, z1 + 0.5), Vector3(0, 0, -1), Color("4f7f7a"))
	k("glow").quad(Vector3(-36.0, 0.02, z1 - 7.0), Vector3(-31.0, 0.02, z1 - 7.0), Vector3(-30.0, 0.02, z1), Vector3(-36.0, 0.02, z1), Vector3.UP, Color(0.2, 0.33, 0.32))
	var door := Transform3D(Basis(Vector3.UP, -0.9), Vector3(-37.0, 0.0, z1))
	xf = door; k("far_paint").box(Vector3(0.0, 0.0, -0.3), Vector3(9.6, 23.6, 0.0), TRIM_C.darkened(0.45), 0, 0.08); k("far_brass").ball(Vector3(8.6, 11.5, -0.55), Vector3(0.3, 0.3, 0.3), BRASS_C.darkened(0.4), 10, 6); _un()
	# the stairs' foot by its east wall, going up south; its newel and its banister
	var kt := k("far_walnut")
	for i in 8:
		var zz := z0 + 10.0 + i * 1.5; var y := (i + 1) * 1.1
		kt.box(Vector3(-25.0, 0.0, zz), Vector3(x1, y, zz + 1.5), WALNUT_C.darkened(0.45), 0, 0.08)
	kt.box(Vector3(-25.8, 0.0, z0 + 9.2), Vector3(-24.6, 9.0, z0 + 10.4), WALNUT_C.darkened(0.4), 1, 0.12)
	kt.tube(PackedVector3Array([Vector3(-25.2, 9.0, z0 + 9.8), Vector3(-25.2, 15.0, z1 - 1.0)]), 0.3, WALNUT_C.darkened(0.42), 10)
	for i in 7: kt.box(Vector3(-25.35, (i + 1) * 1.1, z0 + 10.6 + i * 1.5), Vector3(-25.05, 9.0 + (i + 1) * 0.75, z0 + 10.9 + i * 1.5), TRIM_C.darkened(0.55), 1)
	# three photographs on its west wall
	for i in 3:
		var zc := z0 + 6.0 + i * 5.0; var yc := 20.0 + (1.5 if i == 1 else 0.0)
		k("far_walnut").box(Vector3(x0, yc - 2.0, zc - 1.6), Vector3(x0 + 0.25, yc + 2.0, zc + 1.6), WALNUT_C.darkened(0.3), 0, 0.06)
		k("far_paint").quad(Vector3(x0 + 0.27, yc - 1.6, zc - 1.2), Vector3(x0 + 0.27, yc - 1.6, zc + 1.2), Vector3(x0 + 0.27, yc + 1.6, zc + 1.2), Vector3(x0 + 0.27, yc + 1.6, zc - 1.2), Vector3.RIGHT, Color(0.34, 0.3, 0.25))

## the arch to the hall: its sides to ARCH_SPRING and its curve up to its top (the wall over the curve's corners), its reveal,
## the casing round it on the room's side; the baby gate across it (the wall's collider behind it keeps you in)
func hall_arch(x0: float, x1: float, top: float, gate_h: float) -> void:
	if not live(): return
	region = "walls"
	var kq := k("plaster"); var kp := k("paint"); var Z := HALF; var D := 1.5; var n := 16; var xm := (x0 + x1) * 0.5; var hw := (x1 - x0) * 0.5
	var arc := []   # (the curve from its west spring to its east one)
	for i in n + 1:
		var t := PI * (1.0 - float(i) / n); arc.push_back(Vector2(xm + cos(t) * hw, ARCH_SPRING + sin(t) * (top - ARCH_SPRING)))
	for i in n:   # (the wall's plaster over the curve, either face; the curve's soffit)
		var a: Vector2 = arc[i]; var b: Vector2 = arc[i + 1]
		quad4(kq, Vector3(a.x, a.y, Z), Vector3(b.x, b.y, Z), Vector3(b.x, top, Z), Vector3(a.x, top, Z), Vector3(0, 0, -1), CREAM_C.darkened(0.1), CREAM_C.darkened(0.1), CREAM_C.darkened(0.08), CREAM_C.darkened(0.08))
		quad4(kq, Vector3(a.x, a.y, Z), Vector3(b.x, b.y, Z), Vector3(b.x, b.y, Z + D), Vector3(a.x, a.y, Z + D), Vector3(0, -1, 0), CREAM_C.darkened(0.3), CREAM_C.darkened(0.3), CREAM_C.darkened(0.4), CREAM_C.darkened(0.4))
	for x: float in [x0, x1]:   # (its jambs' reveals)
		var s := 1.0 if x == x0 else -1.0
		_wall_q(kq, Vector3(x, 0, Z + (D if s > 0.0 else 0.0)), Vector3(x, 0, Z + (0.0 if s > 0.0 else D)), 0.0, ARCH_SPRING, Vector3(s, 0, 0), CREAM_C.darkened(0.3), CREAM_C.darkened(0.25))
	# the casing: a flat architrave with a bead, up each side and round the curve; plinth blocks at its feet; a keystone
	var shape := PackedVector2Array([Vector2(0.62, 0.0), Vector2(0.62, 0.18), Vector2(0.4, 0.26), Vector2(-0.3, 0.26), Vector2(-0.6, 0.18), Vector2(-0.6, 0.0)])
	var path := PackedVector3Array([Vector3(x0 - 0.62, 2.2, Z - 0.01)])
	for a: Vector2 in arc: path.push_back(Vector3(xm + (a.x - xm) * (1.0 + 0.62 / hw), ARCH_SPRING + (a.y - ARCH_SPRING) * (1.0 + 0.62 / (top - ARCH_SPRING)), Z - 0.01))
	path.push_back(Vector3(x1 + 0.62, 2.2, Z - 0.01))
	kp.sweep(path, shape, TRIM_C, Vector3(0, 0, -1))
	for x: float in [x0, x1]:
		var s := -1.0 if x == x0 else 1.0
		kp.box(Vector3(minf(x, x + s * 1.5), 0.0, Z - 0.4), Vector3(maxf(x, x + s * 1.5), 2.2, Z), TRIM_C.darkened(0.05), 0, 0.12)
	kp.box(Vector3(xm - 0.9, top - 0.6, Z - 0.45), Vector3(xm + 0.9, top + 1.4, Z), TRIM_C.lightened(0.02), 0, 0.15)
	# the baby gate: its two posts pressed between the jambs, its rails, its bars, its latch
	region = "south"; var kg := k("paint"); var gz := Z - 0.7; var gc := TRIM_C.darkened(0.02)
	for x: float in [x0 + 0.45, x1 - 0.45]:
		kg.box(Vector3(x - 0.45, 0.0, gz - 0.45), Vector3(x + 0.45, gate_h + 0.6, gz + 0.45), gc, 1, 0.15)
		for y: float in [1.8, gate_h - 1.4]:
			_olathe("plastic", Vector3(x, y, gz), Vector3(-1.0 if x < xm else 1.0, 0, 0), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.35, 0.0), Vector2(0.35, 0.5), Vector2(0.6, 0.55), Vector2(0.6, 0.75), Vector2(0.0, 0.78)]), Color("d8d2c6"), 16)
	for y: float in [0.6, gate_h - 0.4]: kg.box(Vector3(x0 + 0.9, y - 0.35, gz - 0.25), Vector3(x1 - 0.9, y + 0.35, gz + 0.25), gc, 0, 0.12)
	var bars := int((x1 - x0 - 1.8) / 1.1)
	for i in bars:
		var x := x0 + 0.9 + (i + 0.5) * (x1 - x0 - 1.8) / bars
		kg.lathe(Vector3(x, 0.95, gz), PackedVector2Array([Vector2(0.16, 0.0), Vector2(0.16, gate_h - 1.7)]), gc.darkened(0.03), 12)
	k("plastic").box(Vector3(xm - 0.5, gate_h - 1.2, gz - 0.45), Vector3(xm + 0.5, gate_h + 0.1, gz + 0.45), Color("b9c3c9"), 0, 0.12)

# ---------------- small makings used all round ----------------
## a book lying flat from lo to hi: its two boards (a little over its pages), its pages' block, its rounded spine on 'side'
## (0 -x, 1 +x, 2 -z, 3 +z) with two gilt bands
func _book_flat(lo: Vector3, hi: Vector3, col: Color, side: int) -> void:
	var t := minf(0.07, (hi.y - lo.y) * 0.16); var e := 0.07; var kc := k("cloth"); var kp := k("paper")
	kc.box(lo, Vector3(hi.x, lo.y + t, hi.z), col, 0, 0.02); kc.box(Vector3(lo.x, hi.y - t, lo.z), hi, col, 0, 0.02)
	var pl := lo + Vector3(e, t, e); var ph := hi - Vector3(e, t, e)
	match side:
		0: pl.x = lo.x + 0.12
		1: ph.x = hi.x - 0.12
		2: pl.z = lo.z + 0.12
		_: ph.z = hi.z - 0.12
	kp.box(pl, ph, PAGES_C, 0, 0.0)
	var sl := lo; var sh := hi
	match side:
		0: sh.x = lo.x + 0.14
		1: sl.x = hi.x - 0.14
		2: sh.z = lo.z + 0.14
		_: sl.z = hi.z - 0.14
	kc.box(sl, sh, col.darkened(0.06), 0, minf(0.06, (hi.y - lo.y) * 0.3))
	var along := 2 if side < 2 else 0
	for f: float in [0.18, 0.82]:   # (gilt bands across its spine)
		var bl := sl - Vector3(0.01, 0.0, 0.01); var bh := sh + Vector3(0.01, 0.0, 0.01); var a: float = lerpf(lo[along], hi[along], f)
		bl[along] = a - 0.05; bh[along] = a + 0.05; bl.y = lo.y + t * 0.6; bh.y = hi.y - t * 0.6
		k("brass", true).box(bl, bh, GILT_C, 0, 0.0)
## a driver of a speaker set in a baffle facing 'd' at c: its frame ring, its rubber surround, its paper cone, its dust cap
func _driver(c: Vector3, d: Vector3, r: float) -> void:
	_olathe("metal", c, d, PackedVector2Array([Vector2(r * 1.06, 0.0), Vector2(r * 1.06, 0.06), Vector2(r * 0.94, 0.08), Vector2(r * 0.92, 0.04)]), Color("2a2a2c"), segs(r))
	_olathe("plastic", c, d, PackedVector2Array([Vector2(r * 0.92, 0.04), Vector2(r * 0.9, 0.12), Vector2(r * 0.84, 0.16), Vector2(r * 0.78, 0.12), Vector2(r * 0.76, 0.05)]), Color("1a1a1b"), segs(r))
	_olathe("paper", c, d, PackedVector2Array([Vector2(r * 0.76, 0.05), Vector2(r * 0.6, -0.12), Vector2(r * 0.4, -0.3), Vector2(r * 0.26, -0.4)]), Color("2c2a28"), segs(r))
	_olathe("plastic", c, d, PackedVector2Array([Vector2(r * 0.26, -0.4), Vector2(r * 0.22, -0.3), Vector2(r * 0.14, -0.24), Vector2(0.0, -0.22)]), Color("3a3836"), segs(r * 0.3))

# ---------------- north: the media console, the television, the speakers ----------------
## the walnut media console on four tapered legs: its top a little proud of it, four fronts (cane-webbed doors at its ends,
## drawers with long brass pulls between), the shadow lines between them; its back to the wall
func console(x0: float, z0: float, x1: float, z1: float, foot: float, top: float, legs: Array) -> void:
	if not live(): return
	var kw := k("walnut"); var wc := WALNUT_C; var fz := z1 - 0.16
	kw.box(Vector3(x0 + 0.1, foot, z0 + 0.1), Vector3(x1 - 0.1, top - 0.34, fz), wc.darkened(0.1), 0, 0.08)
	kw.box(Vector3(x0 - 0.1, top - 0.36, z0 + 0.05), Vector3(x1 + 0.1, top, z1 + 0.12), wc.lightened(0.03), 0, 0.12, Vector2(3.0, 0.0))
	kw.box(Vector3(x0 + 0.1, foot - 0.12, z0 + 0.3), Vector3(x1 - 0.1, foot, z1 - 0.2), wc.darkened(0.2), 0, 0.04)   # (its bottom's lip)
	var n := 4; var w := (x1 - x0 - 0.5) / n; var y0 := foot + 0.22; var y1 := top - 0.5
	for i in n:
		var a := x0 + 0.25 + i * w + 0.07; var b := a + w - 0.14
		if i == 0 or i == n - 1:   # (a door: its walnut frame round cane webbing, a turned brass knob)
			for f: Array in [[a, a + 0.7, y0, y1], [b - 0.7, b, y0, y1], [a, b, y0, y0 + 0.7], [a, b, y1 - 0.7, y1]]:
				kw.box(Vector3(f[0], f[2], fz - 0.02), Vector3(f[1], f[3], z1 + 0.02), wc.lightened(0.05), 1 if f[1] - f[0] < 1.0 else 0, 0.06)
			k("wicker").quad(Vector3(a + 0.7, y0 + 0.7, fz + 0.06), Vector3(b - 0.7, y0 + 0.7, fz + 0.06), Vector3(b - 0.7, y1 - 0.7, fz + 0.06), Vector3(a + 0.7, y1 - 0.7, fz + 0.06), Vector3(0, 0, 1), Color("c8a46a"),
				Vector2(a, y0) * 0.9, Vector2(b, y0) * 0.9, Vector2(b, y1) * 0.9, Vector2(a, y1) * 0.9)
			var kx := (b - 0.45) if i == 0 else (a + 0.45)
			_olathe("brass", Vector3(kx, (y0 + y1) * 0.5, z1 + 0.02), Vector3(0, 0, 1), PackedVector2Array([Vector2(0.22, 0.0), Vector2(0.12, 0.12), Vector2(0.1, 0.3), Vector2(0.26, 0.42), Vector2(0.24, 0.52), Vector2(0.0, 0.56)]), BRASS_C, 16)
		else:   # (two drawers: their fronts' grain one with the other, a long brass pull each)
			var ym := y0 + (y1 - y0) * 0.42
			for dr: Array in [[y0, ym - 0.07], [ym + 0.07, y1]]:
				kw.box(Vector3(a, dr[0], fz - 0.02), Vector3(b, dr[1], z1 + 0.04), wc.lightened(0.07), 0, 0.07, Vector2(a * 0.3, 0.0))
				var py: float = float(dr[1]) - 0.42
				k("brass").box(Vector3(a + w * 0.25, py - 0.07, z1 + 0.04), Vector3(b - w * 0.25, py + 0.07, z1 + 0.3), BRASS_C, 0, 0.05)
				for px: float in [a + w * 0.25 + 0.1, b - w * 0.25 - 0.1]: k("brass").box(Vector3(px - 0.08, py - 0.07, z1), Vector3(px + 0.08, py + 0.07, z1 + 0.3), BRASS_C.darkened(0.08), 0, 0.02)
	for x: float in legs:   # (its legs: tapered, a brass shoe each)
		for z: float in [-69.2, -63.8]:
			var at := Vector3(x, 0.0, z)
			kw.lathe(at + Vector3(0, 0.55, 0), PackedVector2Array([Vector2(0.26, 0.0), Vector2(0.3, 0.8), Vector2(0.38, 2.0), Vector2(0.44, foot - 0.6), Vector2(0.44, foot - 0.55), Vector2(0.0, foot - 0.5)]), wc, 16)
			k("brass").lathe(at, PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.27, 0.05), Vector2(0.28, 0.55), Vector2(0.0, 0.56)]), BRASS_C, 16)
## the television on the wall over the console: its slim panel, its bezel round the picture (LivingFx draws the picture, a hair in
## front), its aluminium edge, its standby light, its back and the bracket it hangs on
func tv(x0: float, x1: float, y0: float, y1: float) -> void:
	if not live(): return
	var z0: float = ToyLiving.TV[1]; var z1: float = ToyLiving.TV[3]; var kp := k("plastic")
	kp.box(Vector3(x0 + 2.0, y0 + 1.6, z0 + 0.05), Vector3(x1 - 2.0, y1 - 1.6, z0 + 0.4), Color("1d1d1f"), 0, 0.15)
	k("metal").box(Vector3(x0, y0, z0 + 0.4), Vector3(x1, y1, z1 - 0.06), Color("8e9196"), 0, 0.05)
	kp.box(Vector3(x0 + 0.05, y0 + 0.05, z1 - 0.1), Vector3(x1 - 0.05, y1 - 0.05, z1), Color("0e0e10"), 0, 0.03)
	var S: Array = TV_SCREEN
	kp.quad(Vector3(S[0], S[2], z1 + 0.01), Vector3(S[1], S[2], z1 + 0.01), Vector3(S[1], S[3], z1 + 0.01), Vector3(S[0], S[3], z1 + 0.01), Vector3(0, 0, 1), Color("050608"))
	k("glow").disc(Vector3(0.0, y0 + 0.26, z1 + 0.02), 0.05, Color(0.9, 0.35, 0.25), 8, 0.0, true)
	k("metal").box(Vector3(-1.2, y0 + 0.08, z1 - 0.02), Vector3(1.2, y0 + 0.36, z1 + 0.01), Color("5a5c60"), 0, 0.02)
## a tower speaker: its walnut cabinet on a black plinth and four spikes, its black baffle, its drivers (two woofers, the
## midrange, the dome tweeter), its port
func speaker(x0: float, z0: float, x1: float, z1: float, h: float) -> void:
	if not live(): return
	var kw := k("walnut"); var cx := (x0 + x1) * 0.5
	k("plastic").box(Vector3(x0 + 0.1, 0.25, z0 + 0.1), Vector3(x1 - 0.1, 0.75, z1 - 0.1), Color("1b1b1c"), 0, 0.08)
	for p: Vector2 in [Vector2(x0 + 0.5, z0 + 0.5), Vector2(x1 - 0.5, z0 + 0.5), Vector2(x0 + 0.5, z1 - 0.5), Vector2(x1 - 0.5, z1 - 0.5)]:
		k("brass").lathe(Vector3(p.x, 0.0, p.y), PackedVector2Array([Vector2(0.32, 0.0), Vector2(0.32, 0.06), Vector2(0.06, 0.08), Vector2(0.14, 0.25), Vector2(0.0, 0.26)]), BRASS_C.darkened(0.1), 12)
	kw.box(Vector3(x0 + 0.15, 0.75, z0 + 0.15), Vector3(x1 - 0.15, h, z1 - 0.2), WALNUT_C, 1, 0.3, Vector2(cx, 0.0))
	var bz := z1 - 0.2
	k("satin").box(Vector3(x0 + 0.45, 1.0, bz - 0.05), Vector3(x1 - 0.45, h - 0.3, bz + 0.08), Color("151516"), 0, 0.12)
	var f := Vector3(0, 0, 1); var dz := bz + 0.08
	for d: Array in [[4.3, 2.0], [8.7, 2.0], [12.3, 1.25]]: _driver(Vector3(cx, d[0], dz), f, d[1])
	_olathe("metal", Vector3(cx, 14.7, dz), f, PackedVector2Array([Vector2(0.75, 0.0), Vector2(0.7, 0.06), Vector2(0.5, 0.04), Vector2(0.48, 0.0)]), Color("2a2a2c"), 24)
	_olathe("metal", Vector3(cx, 14.7, dz), f, PackedVector2Array([Vector2(0.48, 0.0), Vector2(0.4, 0.14), Vector2(0.22, 0.24), Vector2(0.0, 0.28)]), Color("8e8a80"), 24)
	_olathe("plastic", Vector3(cx, 1.9, dz), f, PackedVector2Array([Vector2(0.75, 0.04), Vector2(0.6, 0.0), Vector2(0.5, -0.3), Vector2(0.48, -0.6)]), Color("101011"), 20)
## the soundbar under the television: its knit cloth round it, its top's buttons, its little display
func soundbar(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	k("cloth").box(lo + Vector3(0.05, 0.0, 0.05), hi - Vector3(0.05, 0.05, 0.05), Color("3b3c40"), 0, 0.36)
	k("plastic").box(Vector3(lo.x + 0.3, hi.y - 0.12, lo.z + 0.25), Vector3(hi.x - 0.3, hi.y, hi.z - 0.25), Color("26272a"), 0, 0.05)
	for i in 4: k("plastic", true).disc(Vector3(-1.2 + i * 0.8, hi.y + 0.005, (lo.z + hi.z) * 0.5), 0.14, Color("4a4b50"), 10)
	k("glow").quad(Vector3(hi.x - 2.2, lo.y + 0.35, hi.z - 0.03), Vector3(hi.x - 1.2, lo.y + 0.35, hi.z - 0.03), Vector3(hi.x - 1.2, lo.y + 0.5, hi.z - 0.03), Vector3(hi.x - 2.2, lo.y + 0.5, hi.z - 0.03), Vector3(0, 0, 1), Color(0.45, 0.7, 0.75))
## n hardbacks lying one on another from lo to hi, each a little off square, their spines toward the room
func lv_books(lo: Vector3, hi: Vector3, n: int, seed_: int) -> void:
	if not live(): return
	var th := (hi.y - lo.y) / n; var y := lo.y; var W := hi.x - lo.x; var D := hi.z - lo.z
	for i in n:
		var w := W * (0.84 + 0.16 * _h(seed_, i)); var d := D * (0.84 + 0.16 * _h(seed_ + 1, i))
		var cx := lo.x + w * 0.5 + (W - w) * _h(seed_ + 2, i); var cz := lo.z + d * 0.5 + (D - d) * _h(seed_ + 3, i)
		var t := th * (0.9 + 0.1 * _h(seed_ + 4, i))
		_book_flat(Vector3(cx - w * 0.5, y, cz - d * 0.5), Vector3(cx + w * 0.5, y + t, cz + d * 0.5), CLOTH_CS[(seed_ + i * 3) % CLOTH_CS.size()], 3 if i % 3 != 1 else 1)
		y += th
## the turned walnut bowl on the console, walnuts in it
func walnut_bowl(at: Vector3, r: float) -> void:
	if not live(): return
	k("walnut").lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.38, 0.0), Vector2(r * 0.42, 0.04), Vector2(r * 0.41, 0.1), Vector2(r * 0.55, 0.16), Vector2(r * 0.78, 0.32),
		Vector2(r * 0.93, 0.5), Vector2(r, 0.67), Vector2(r * 0.985, 0.72), Vector2(r * 0.95, 0.71), Vector2(r * 0.88, 0.56), Vector2(r * 0.7, 0.37), Vector2(r * 0.45, 0.23), Vector2(0.0, 0.18)]), WALNUT_C.lightened(0.1), segs(r))
	for i in 8:
		var a := TAU * _h(i, 41.0); var d := r * 0.55 * sqrt(_h(i, 42.0)); var p := at + Vector3(cos(a) * d, 0.2 + 0.28 * _h(i, 43.0) + (0.2 - d * 0.08), sin(a) * d)
		_walnut(p, 0.3)
## a walnut in its shell (its seam, its wrinkles)
func _walnut(c: Vector3, r: float) -> void:
	k("cork").ball(c, Vector3(r, r * 0.92, r * 1.1), Color("b48a5a"), 12, 8)
	k("cork").tube(PackedVector3Array([c + Vector3(0, r * 0.92, -r * 1.0), c + Vector3(0, r * 0.98, 0), c + Vector3(0, r * 0.92, r * 1.0)]), 0.04, Color("9a7248"), 5)
## the walnut shells scattered by the bowl (half shells, open up and down; bits of kernel): they prick
func shells(at: Vector3) -> void:
	if not live(): return
	for i in 12:
		var a := TAU * _h(i, 51.0); var d := 1.3 * sqrt(_h(i, 52.0)); var p := at + Vector3(cos(a) * d, 0.0, sin(a) * d); var r := 0.26 + 0.06 * _h(i, 53.0)
		var up := _h(i, 54.0) > 0.45
		var dir := Vector3(0.3 * (_h(i, 55.0) - 0.5), 1.0 if up else -1.0, 0.3 * (_h(i, 56.0) - 0.5)).normalized()
		var base := p + Vector3(0, (0.02 if up else r * 0.8), 0)
		_olathe("cork", base, dir, PackedVector2Array([Vector2(0.0, -r * 0.7), Vector2(r * 0.6, -r * 0.6), Vector2(r * 0.95, -r * 0.25), Vector2(r, 0.0), Vector2(r * 0.85, 0.02), Vector2(r * 0.8, -r * 0.22), Vector2(r * 0.5, -r * 0.5), Vector2(0.0, -r * 0.56)]), Color("ad8352"), 10)
		if i % 3 == 0: k("cork").ball(p + Vector3(0.35, 0.09, 0.2), Vector3(0.12, 0.09, 0.1), Color("c9a878"), 6, 4)
## a stoneware vase of dried pampas on the console (its body inside its collider's tiers)
## the grass vase's outline (radius, height) up its side and back down into its mouth
static func vase_prof(r: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.84, 0.0), Vector2(0.9, 0.08), Vector2(1.12, 0.7), Vector2(r * 0.98, 1.7), Vector2(r * 0.96, 2.5), Vector2(1.02, 3.15),
		Vector2(0.64, 3.68), Vector2(0.56, 4.0), Vector2(0.62, h - 0.04), Vector2(0.58, h), Vector2(0.48, h - 0.1), Vector2(0.4, 3.6)])
func vase(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	k("ceramic").lathe(at, vase_prof(r, h), Color("b59a78"), segs(r))
	k("soil").disc(at + Vector3(0, 3.66, 0), 0.42, Color(0.16, 0.12, 0.09), 16)   # (its throat, dark, the grasses' stems down into it)
	for i in 9:   # (its grasses: stems curving out, a plume at each one's top)
		var a := TAU * i / 9.0 + 0.3 * _h(i, 61.0); var lean := 0.6 + 1.8 * _h(i, 62.0); var tall := 5.0 + 3.0 * _h(i, 63.0)
		var d := Vector3(cos(a), 0, sin(a)); var b := at + Vector3(0, h - 0.6, 0)
		var pts := [b, b + d * lean * 0.3 + Vector3(0, tall * 0.5, 0), b + d * lean + Vector3(0, tall, 0)]
		_rod("cloth", pts, 0.045, Color("b49a70"), 5, false, false)
		var tip: Vector3 = pts[2]; var ax := (tip - (pts[1] as Vector3)).normalized()
		xf = toward(ax, tip); k("fur").ball(Vector3(0, 0.9, 0), Vector3(0.36, 1.25, 0.36), Color("c9b48c").darkened(0.08 * _h(i, 64.0)), 8, 6); _un()
## under the console in its shade (the hiding place's back: none of it in the way): the game console, its two pads on their
## cables, a pile of boxed games, a row of DVDs
func under_console(x0: float, z0: float, x1: float, z1: float, foot: float) -> void:
	if not live(): return
	var kp := k("plastic")
	kp.box(Vector3(-7.0, 0.0, -69.6), Vector3(-1.4, 0.95, -67.2), Color("d9d6cf"), 0, 0.12)
	kp.box(Vector3(-7.02, 0.42, -69.6), Vector3(-1.38, 0.52, -67.18), Color("1c1c1e"), 0, 0.0)
	k("glow").quad(Vector3(-2.2, 0.6, -67.17), Vector3(-1.7, 0.6, -67.17), Vector3(-1.7, 0.66, -67.17), Vector3(-2.2, 0.66, -67.17), Vector3(0, 0, 1), Color(0.35, 0.6, 0.95))
	for i in 2:   # (its pads: a body, two grips, two sticks, four buttons, a cable back to it)
		var c := Vector3(-6.0 + i * 3.6, 0.22, -65.6 + i * 0.5); var yaw := 0.35 - i * 0.6; var col: Color = [Color("2a2b2e"), Color("b8322a")][i]
		xf = Transform3D(Basis(Vector3.UP, yaw), c)
		k("plastic").ball(Vector3(0, 0, 0), Vector3(0.75, 0.2, 0.45), col, 14, 6)
		for s: float in [-1.0, 1.0]: k("plastic").ball(Vector3(s * 0.62, -0.02, 0.28), Vector3(0.24, 0.18, 0.36), col, 10, 6)
		for s: float in [-1.0, 1.0]: k("plastic", true).cyl(Vector3(s * 0.28, 0.12, 0.1), 0.09, 0.11, 0.12, Color("1a1a1c"), 10)
		for b in 4: k("plastic", true).cyl(Vector3(0.5 + 0.1 * cos(b * PI * 0.5), 0.14, -0.1 + 0.1 * sin(b * PI * 0.5)), 0.045, 0.045, 0.04, [Color("3aa04a"), Color("c0322a"), Color("2a6ac0"), Color("e2b63a")][b], 8)
		_un()
		_rod("plastic", [c + Basis(Vector3.UP, yaw) * Vector3(0, 0, -0.45), c + Vector3(0.4, -0.18, -1.2), Vector3(-4.0 + i * 0.6, 0.06, -67.0), Vector3(-4.0 + i * 0.6, 0.3, -67.25)], 0.04, Color("1a1a1c"), 5)
	var y := 0.0
	for i in 6:   # (boxed games, a pile)
		var t := 0.18; var o := 0.12 * (_h(i, 71.0) - 0.5)
		kp.box(Vector3(2.2 + o, y, -69.5 + o), Vector3(5.0 + o, y + t, -66.2 + o), [Color("1f3f8f"), Color("b8322a"), Color("2a2b2e"), Color("3c8d4e"), Color("e2b63a"), Color("f1e9da")][i], 0, 0.02)
		y += t
	for i in 26:   # (a row of DVDs, upright, their spines to the room)
		var x := 7.0 + i * 0.2; var hh := 2.45 + 0.1 * (i % 3)
		kp.box(Vector3(x, 0.0, -69.6), Vector3(x + 0.18, hh, -67.7), Color.from_hsv(_h(i, 72.0), 0.45 + 0.3 * _h(i, 73.0), 0.35 + 0.35 * _h(i, 74.0)), 0, 0.01)

## the record sleeves stacked up to the console from the south: level i (from the floor) from its step's edge back to the console,
## their edges each sleeve's colour (LivingTex.sleeves), each step's tread a cover
func lp_steps(x0: float, x1: float, zn: float, zs: float, n: int, top: float) -> void:
	if not live(): return
	var rise := top / n; var run := (zs - zn) / n; var ks := k("sleeves")
	for i in n:
		var za := zs - i * run; var y0 := i * rise; var y1 := y0 + rise
		var a := x0 + 0.04 + 0.08 * _h(i, 81.0); var b := x1 - 0.04 - 0.08 * _h(i, 82.0)
		ks.box(Vector3(a, y0, zn + 0.02), Vector3(b, y1, za), Color(1, 1, 1), 2, 0.0, Vector2(0.0, _h(i, 83.0) * 3.2), 4 | 8 | 32)
		var cv: Color = [Color("b8322a"), Color("e2b63a"), Color("1f3f8f"), Color("2a2624"), Color("e6dcc2"), Color("3c8d4e"), Color("5b3a5e"), Color("c96a4a")][i % 8]
		var t0 := za - run
		k("paper").quad(Vector3(a, y1, t0), Vector3(b, y1, t0), Vector3(b, y1, za), Vector3(a, y1, za), Vector3.UP, cv)
		var stripe := cv.lightened(0.35) if cv.get_luminance() < 0.4 else cv.darkened(0.45)
		k("paper", true).quad(Vector3(a + (b - a) * 0.15, y1 + 0.004, t0 + run * 0.3), Vector3(a + (b - a) * (0.45 + 0.3 * _h(i, 84.0)), y1 + 0.004, t0 + run * 0.3), Vector3(a + (b - a) * (0.45 + 0.3 * _h(i, 84.0)), y1 + 0.004, t0 + run * 0.55), Vector3(a + (b - a) * 0.15, y1 + 0.004, t0 + run * 0.55), Vector3.UP, stripe)
## the wicker toy basket in the corner: its woven wall in and out, its braided rim, two rope handles; toys heaped in it (a teddy,
## blocks, a striped ball, a rocket leaning out)
func toy_basket(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	var kw := k("wicker"); var wc := Color("b48a52")
	kw.lathe(at, PackedVector2Array([Vector2(0.0, 0.05), Vector2(r * 0.86, 0.05), Vector2(r * 0.88, 0.0), Vector2(r * 0.9, 0.3), Vector2(r * 0.94, h * 0.45), Vector2(r * 0.985, h - 0.4), Vector2(r, h - 0.25)]), wc, 48)
	kw.lathe(at, PackedVector2Array([Vector2(r - 0.3, h - 0.2), Vector2(r * 0.94 - 0.3, h * 0.5), Vector2(r * 0.9 - 0.3, 1.2)]), wc.darkened(0.3), 48)
	for j in 2:   # (its rim: two plaits round it)
		var path := PackedVector3Array()
		for i in 97: var t := TAU * i / 96.0; var rr := r - 0.12 + 0.08 * sin(t * 24.0 + j * PI); path.push_back(at + Vector3(cos(t) * rr, h - 0.18 + 0.1 * cos(t * 24.0 + j * PI), sin(t) * rr))
		kw.tube(path, 0.2, wc.darkened(0.12 + 0.06 * j), 5)
	for s: float in [-1.0, 1.0]:   # (its handles: rope loops at its sides)
		var c := at + Vector3(s * (r - 0.1), h - 0.6, 0.0)
		_rod("rope", [c + Vector3(0, 0, -1.6), c + Vector3(s * 0.7, 0.2, -1.2), c + Vector3(s * 1.0, 0.3, 0.0), c + Vector3(s * 0.7, 0.2, 1.2), c + Vector3(0, 0, 1.6)], 0.18, Color("c9a878"), 8)
	k("cloth").disc(at + Vector3(0, h - 1.4, 0), r - 0.35, Color("3a2e26"), 32)   # (the heap's shade under the toys)
	block(at + Vector3(-3.5, h - 1.4, 1.2), at + Vector3(-1.1, h - 0.2, 3.6), RED)
	block(at + Vector3(1.0, h - 1.4, 2.0), at + Vector3(3.4, h - 0.6, 3.6), YELLOW)
	block(at + Vector3(2.4, h - 1.4, -1.0), at + Vector3(4.6, h - 0.3, 1.2), BLUE)
	block(at + Vector3(-1.0, h - 1.4, 3.2), at + Vector3(0.6, h - 0.8, 4.8), GREEN)
	toy_ball(at + Vector3(0.6, h - 0.35, -0.2), 1.25, 1, RED)
	teddy(at + Vector3(-2.6, h - 1.6, -2.4), PI * 0.2, 0.42)
	var rb := at + Vector3(3.2, h - 1.6, -3.2); var rd := Vector3(0.45, 1.0, -0.2).normalized()   # (the rocket, leaning out over the rim)
	_olathe("plastic", rb, rd, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(0.55, 0.3), Vector2(0.55, 2.4), Vector2(0.45, 3.0), Vector2(0.22, 3.5), Vector2(0.0, 3.7)]), Color("e6dcc2"), 16)
	_olathe("plastic", rb + rd * 2.6, rd, PackedVector2Array([Vector2(0.52, 0.0), Vector2(0.4, 0.5), Vector2(0.18, 0.95), Vector2(0.0, 1.1)]), RED, 16)
	for i in 3:
		var side := Basis(rd, TAU * i / 3.0) * rd.cross(Vector3.UP).normalized()
		_obox("plastic", rb + rd * 0.5 + side * 0.75, rd, side, Vector3(0.5, 0.42, 0.05), RED)
	k("glass").ball(rb + rd * 1.8 + rd.cross(Vector3.UP).normalized().cross(rd) * 0.5, Vector3(0.2, 0.2, 0.2), Color("8fbaff"), 10, 6)
## a painting hung on cords from the picture rail over the north wall: its gilt frame mitred round it, its canvas (one of
## LivingTex.pictures), its cords up to a brass hook on the rail
func painting(at: Vector3, w: float, h: float, i: int) -> void:
	if not live(): return
	var top := 33.5; var cx := at.x; var z := at.z; var out := Vector3(0, 0, 1)
	var c0 := Vector3(cx - w * 0.5, top - h, z); var c1 := Vector3(cx + w * 0.5, top - h, z); var c2 := Vector3(cx + w * 0.5, top, z); var c3 := Vector3(cx - w * 0.5, top, z)
	const GILT := [Vector2(0.0, 0.0), Vector2(0.0, 0.3), Vector2(0.12, 0.42), Vector2(0.3, 0.46), Vector2(0.42, 0.38), Vector2(0.52, 0.3), Vector2(0.62, 0.34), Vector2(0.72, 0.3), Vector2(0.84, 0.2), Vector2(0.9, 0.12), Vector2(1.0, 0.14), Vector2(1.04, 0.06)]
	_mitre_loop("brass", [c0, c1, c2, c3], out, GILT, GILT_C)
	var p: Rect2 = LivingTex.PICS[i]; var e := 1.02; var cz := z + 0.08
	k("canvas").quad(Vector3(c0.x + e, c0.y + e, cz), Vector3(c1.x - e, c1.y + e, cz), Vector3(c2.x - e, c2.y - e, cz), Vector3(c3.x + e, c3.y - e, cz), out, Color(0.92, 0.9, 0.86),
		Vector2(p.position.x, p.end.y), Vector2(p.end.x, p.end.y), Vector2(p.end.x, p.position.y), Vector2(p.position.x, p.position.y))
	k("walnut").box(Vector3(c0.x + 0.4, c0.y + 0.4, z), Vector3(c1.x - 0.4, c2.y - 0.4, z + 0.06), WALNUT_C.darkened(0.4), 0, 0.0)
	var hook := Vector3(cx, RAIL_Y - 0.1, z + 0.3)
	for s: float in [-1.0, 1.0]: _rod("rope", [Vector3(cx + s * (w * 0.5 - 1.2), top - 0.6, z + 0.2), hook], 0.04, Color("8a7a5a"), 4)
	_olathe("brass", hook + Vector3(0, -0.2, -0.1), Vector3.UP, PackedVector2Array([Vector2(0.12, 0.0), Vector2(0.12, 0.5), Vector2(0.2, 0.62), Vector2(0.0, 0.7)]), BRASS_C, 8)
## a section (Vector2(in from its outer edge, out from what it lies on)) run round a closed outline of corners (at least three, in
## one plane), its corners mitred: a frame, a ring of moulding round a panel
func _mitre_loop(m: String, cs: Array, out: Vector3, shape: Array, col: Color) -> void:
	var n := cs.size(); var ins := []
	for i in n:   # (each side's inward direction)
		var a: Vector3 = cs[i]; var b: Vector3 = cs[(i + 1) % n]; var t := (b - a).normalized(); var s := out.cross(t).normalized()
		var mid := (a + b) * 0.5; var cen := Vector3.ZERO
		for c: Vector3 in cs: cen += c / n
		if s.dot(cen - mid) < 0.0: s = -s
		ins.push_back(s)
	for i in n:
		var a: Vector3 = cs[i]; var b: Vector3 = cs[(i + 1) % n]; var s: Vector3 = ins[i]; var sp: Vector3 = ins[(i + n - 1) % n]; var sn: Vector3 = ins[(i + 1) % n]
		var ma := s + sp - s * s.dot(sp); var mb := s + sn - s * s.dot(sn)   # (at a square corner: both sides' inward ways)
		var ra := PackedVector3Array(); var rb := PackedVector3Array()
		for q: Vector2 in shape: ra.push_back(a + ma * q.x + out * q.y); rb.push_back(b + mb * q.x + out * q.y)
		var t := (b - a).normalized()
		k(m).grid([ra, rb] if t.cross(s).dot(out) > 0.0 else [rb, ra], col)

# ---------------- books ----------------
## a book standing on a shelf from (x0, y0, za) to (x1, y1, zb), its spine at x0 toward the room (LivingTex.spines' cell idx),
## its covers its spine's colour, its top its pages; leaning 'lean' (radians, about its foot's edge on the za side or zb's)
func _book_up(x0: float, x1: float, za: float, zb: float, y0: float, y1: float, idx: int, lean := 0.0) -> void:
	var col := LivingTex.spine_col(idx); var uvr := LivingTex.spine_uv(idx)
	if lean != 0.0: xf = Transform3D(Basis(Vector3.RIGHT, lean), Vector3(0, y0, zb if lean > 0.0 else za)) * Transform3D(Basis.IDENTITY, Vector3(0, -y0, -(zb if lean > 0.0 else za)))
	k("spines").quad(Vector3(x0, y0, za), Vector3(x0, y0, zb), Vector3(x0, y1, zb), Vector3(x0, y1, za), Vector3.LEFT, Color(1, 1, 1),
		Vector2(uvr.position.x, uvr.end.y), Vector2(uvr.end.x, uvr.end.y), Vector2(uvr.end.x, uvr.position.y), Vector2(uvr.position.x, uvr.position.y))
	var kc := k("cloth")
	kc.quad(Vector3(x0, y0, za), Vector3(x1, y0, za), Vector3(x1, y1, za), Vector3(x0, y1, za), Vector3.FORWARD, col.darkened(0.08))
	kc.quad(Vector3(x0, y0, zb), Vector3(x1, y0, zb), Vector3(x1, y1, zb), Vector3(x0, y1, zb), Vector3.BACK, col.darkened(0.08))
	k("paper").quad(Vector3(x0 + 0.03, y1, za + 0.02), Vector3(x1, y1, za + 0.02), Vector3(x1, y1, zb - 0.02), Vector3(x0 + 0.03, y1, zb - 0.02), Vector3.UP, PAGES_C.darkened(0.1 + 0.1 * _h(idx, 9.0)))
	if lean != 0.0: _un()
## a book lying on its side from (x0, y0, za) to (x1, y1, zb), its spine at x0 toward the room, its cover up
func _book_lying(x0: float, x1: float, za: float, zb: float, y0: float, y1: float, idx: int) -> void:
	var col := LivingTex.spine_col(idx); var uvr := LivingTex.spine_uv(idx)
	k("spines").quad(Vector3(x0, y0, za), Vector3(x0, y0, zb), Vector3(x0, y1, zb), Vector3(x0, y1, za), Vector3.LEFT, Color(1, 1, 1),
		Vector2(uvr.position.x, uvr.end.y), Vector2(uvr.position.x, uvr.position.y), Vector2(uvr.end.x, uvr.position.y), Vector2(uvr.end.x, uvr.end.y))
	k("cloth").quad(Vector3(x0, y1, za), Vector3(x1, y1, za), Vector3(x1, y1, zb), Vector3(x0, y1, zb), Vector3.UP, col)
	var kp := k("paper"); var pc := PAGES_C.darkened(0.12)
	kp.quad(Vector3(x0, y0, za), Vector3(x1, y0, za), Vector3(x1, y1, za), Vector3(x0, y1, za), Vector3.FORWARD, pc)
	kp.quad(Vector3(x0, y0, zb), Vector3(x1, y0, zb), Vector3(x1, y1, zb), Vector3(x0, y1, zb), Vector3.BACK, pc)
	kp.quad(Vector3(x1, y0, za), Vector3(x1, y0, zb), Vector3(x1, y1, zb), Vector3(x1, y1, za), Vector3.RIGHT, pc)
	k("cloth").quad(Vector3(x0, y1 - 0.02, za), Vector3(x1, y1 - 0.02, za), Vector3(x1, y1 - 0.02, za + 0.01), Vector3(x0, y1 - 0.02, za + 0.01), Vector3.FORWARD, col)

## the north bookshelf's flight fi up its lane: books lying flat, a level of them a step (level i from step i back to the
## flight's top), their spines to the walkway, their covers the treads, their pages the risers
func book_flight(l0: float, l1: float, zs: float, d: float, n: int, rise: float, run: float, y0: float, fi: int) -> void:
	if not live(): return
	var ze := zs + d * n * run
	for i in n:
		var za := zs + d * i * run; var y := y0 + i * rise; var left := absf(ze - za); var z := za; var b := 0
		while left > 0.01:
			var piece := minf(left, 2.6 + 1.4 * _h(fi * 31 + i, b))
			if left - piece < 0.9: piece = left
			var zb := z + d * piece
			_book_lying(l0 + 0.02 + 0.08 * _h(i + fi, b), l1 - 0.05 - 0.2 * _h(i, b + fi), minf(z, zb), maxf(z, zb), y - 0.003, y + rise - 0.001, fi * 97 + i * 7 + b * 3)
			z = zb; left -= piece; b += 1

## a built-in bookshelf: its two ends, its plinth, its boards (the north one's notched where its flights climb through them),
## its crown and cornice, its back; painted: the frame in the trim's cream, inside it teal; a brass rail along its top
func built_in(x0: float, z0: float, x1: float, z1: float, levels: Array, notches: Dictionary, lane: Array, side_t: float) -> void:
	if not live(): return
	var kp := k("paint"); var kt := k("wainscot"); var zi0 := z0 + side_t; var zi1 := z1 - side_t; var top: float = levels[levels.size() - 1]
	var tin := TEAL_C.darkened(0.1); var tback := TEAL_C.darkened(0.3)
	for e: Array in [[z0, zi0, -1.0], [zi1, z1, 1.0]]:   # (its ends: the cream face and outside, teal within)
		kp.box(Vector3(x0, 0.0, e[0]), Vector3(x1, top, e[1]), TRIM_C.darkened(0.04), 1, 0.08, Vector2.ZERO, 4)
		var zi: float = e[1] if e[2] < 0.0 else e[0]
		kt.quad(Vector3(x0 + 0.02, PLINTH_Y, zi - e[2] * 0.01), Vector3(x1, PLINTH_Y, zi - e[2] * 0.01), Vector3(x1, top - 0.6, zi - e[2] * 0.01), Vector3(x0 + 0.02, top - 0.6, zi - e[2] * 0.01), Vector3(0, 0, -e[2]), tin)
	kt.quad(Vector3(x1 - 0.02, PLINTH_Y, zi0), Vector3(x1 - 0.02, PLINTH_Y, zi1), Vector3(x1 - 0.02, top, zi1), Vector3(x1 - 0.02, top, zi0), Vector3.LEFT, tback)
	kp.box(Vector3(x0 + 0.15, 0.0, zi0), Vector3(x1, PLINTH_Y, zi1), TEAL_C.darkened(0.35), 0, 0.04, Vector2.ZERO, 1 | 16 | 32)
	kp.box(Vector3(x0, 0.0, zi0), Vector3(x0 + 0.3, 0.45, zi1), TRIM_C.darkened(0.06), 2, 0.08)   # (its base moulding)
	for bi in range(1, levels.size()):
		var y: float = levels[bi]; var th := 0.6 if bi == levels.size() - 1 else 0.4
		var parts := [[x0, lane[0], zi0, zi1], [lane[1], x1, zi0, zi1]]
		if notches.has(bi):
			var nz: Array = notches[bi]
			if float(nz[0]) > zi0: parts.push_back([lane[0], lane[1], zi0, nz[0]])
			if float(nz[1]) < zi1: parts.push_back([lane[0], lane[1], nz[1], zi1])
		else: parts.push_back([lane[0], lane[1], zi0, zi1])
		var bc := TEAL_C.lightened(0.04) if bi < levels.size() - 1 else TRIM_C.darkened(0.03)
		var crown := bi == levels.size() - 1   # (the crown's top and its front edge are the cornice's, below)
		for pt: Array in parts:   # (its top teal, its front cream)
			kt.box(Vector3(pt[0], y - th, pt[2]), Vector3(pt[1], y, pt[3]), bc, 2, 0.0, Vector2.ZERO, 1 | 2 | (4 if crown else 0))
		if notches.has(bi):   # (the notch's sides: the boards' cut edges along it, seen from the flight climbing through)
			var za := maxf(float(notches[bi][0]), zi0); var zb := minf(float(notches[bi][1]), zi1); var ec := bc.darkened(0.12)
			kt.quad(Vector3(lane[0], y - th, za), Vector3(lane[0], y - th, zb), Vector3(lane[0], y, zb), Vector3(lane[0], y, za), Vector3.RIGHT, ec)
			kt.quad(Vector3(lane[1], y - th, za), Vector3(lane[1], y - th, zb), Vector3(lane[1], y, zb), Vector3(lane[1], y, za), Vector3.LEFT, ec)
		if not crown: kp.box(Vector3(x0, y - th, zi0), Vector3(x0 + 0.16, y, zi1), TRIM_C, 2, 0.05)
	# the cornice over its front and its outer ends, its top the crown's; its plinth's kick in shadow. Its underside only where
	# it stands out past the boards, its top open over the flight that climbs through the crown (1.97.0: it was drawn whole
	# across the opening, a lid over the way up from below and a floor that let you fall from above)
	var hole: Array = notches.get(levels.size() - 1, []); var be := 0.12
	for c: Array in [[0.35, top - 0.3, top], [0.18, top - 0.7, top - 0.3]]:
		var xf0: float = x0 - float(c[0]); var za := z0 - float(c[0]); var zb := z1 + float(c[0]); var yu: float = c[1]
		kp.box(Vector3(xf0, yu, za), Vector3(x1, c[2], zb), TRIM_C, 2, be, Vector2.ZERO, 4 | 8)
		for q: Array in [[xf0 + be, x0 + 0.16, za + be, zb - be], [x0 + 0.16, x1 - be, za + be, zi0], [x0 + 0.16, x1 - be, zi1, zb - be]]: _level(kp, q, yu, false, TRIM_C)
		if c[2] < top: continue
		var xe := x1; var tops := [[xf0 + be, xe, za + be, zb - be]]   # (to the wall: over the cut edge along it)
		if not hole.is_empty():
			tops = [[xf0 + be, lane[0], za + be, zb - be], [lane[1], xe, za + be, zb - be], [lane[0], lane[1], za + be, hole[0]], [lane[0], lane[1], hole[1], zb - be]]
		for q: Array in tops: _level(kp, q, top, true, TRIM_C)
	_rod("brass", [Vector3(x0 - 0.45, top - 1.4, zi0 + 0.8), Vector3(x0 - 0.45, top - 1.4, zi1 - 0.8)], 0.09, BRASS_C, 10)
	for z: float in [zi0 + 0.8, (zi0 + zi1) * 0.5, zi1 - 0.8]:
		k("brass").box(Vector3(x0 - 0.5, top - 1.5, z - 0.08), Vector3(x0, top - 1.3, z + 0.08), BRASS_C.darkened(0.1), 0, 0.03)
const PLINTH_Y := 0.5                # (ToyLiving.PLINTH: the bookshelves' plinths)
## a level face at y, facing up or down: q its [x from, x to, z from, z to], its picture along z
static func _level(kit: RoomKit, q: Array, y: float, up: bool, col: Color) -> void:
	kit.quad(Vector3(q[0], y, q[2]), Vector3(q[1], y, q[2]), Vector3(q[1], y, q[3]), Vector3(q[0], y, q[3]), Vector3.UP if up else Vector3.DOWN, col,
		Vector2(q[2], q[0]), Vector2(q[2], q[1]), Vector2(q[3], q[1]), Vector2(q[3], q[0]))

## the books in one compartment of a bookshelf (its floor y0, 'room' high to the board over it): a row along its back, and in
## each free stretch of its lane a row in front of it: upright, some leaning, a few lying in little piles; three hundred and
## more in the two shelves
func shelf_books(x_lane: float, x1: float, zi0: float, zi1: float, y0: float, room: float, free: Array, seed_: int) -> void:
	if not live(): return
	_book_row(ToyLiving.LANE[1] + 0.05, x1 - 0.05, zi0 + 0.05, zi1 - 0.05, y0, room * 0.78, seed_ * 13 + 5)
	for i in free.size():
		var fr: Array = free[i]; _book_row(x_lane + 0.02, ToyLiving.LANE[1] - 0.05, float(fr[0]) + 0.05, float(fr[1]) - 0.05, y0, room * 0.7, seed_ * 13 + 7 + i * 3)
## a row of books from za to zb between x0 (their spines) and x1, none taller than h
func _book_row(x0: float, x1: float, za: float, zb: float, y0: float, h: float, sd: int) -> void:
	var z := za; var j := 0; var depth := x1 - x0
	while z < zb - 0.2:
		var r := _h(sd, j); var idx := sd * 7 + j * 5
		if r < 0.07 and zb - z > 3.6:   # (a little pile lying flat)
			var ln := minf(2.6 + 0.8 * _h(sd, j + 50), depth * 1.3); var n := 2 + int(_h(sd, j + 51) * 3.0); var yy := y0
			for q in n:
				var t := 0.32 + 0.2 * _h(idx, q); if yy + t > y0 + h: break
				var dz := 0.15 * _h(idx, q + 9)
				_book_lying(x0 + 0.05 * _h(idx, q + 3), x1 - 0.1 * _h(idx, q + 4), z + dz, z + dz + minf(ln, zb - z - 0.2), yy, yy + t, idx + q)
				yy += t
			z += minf(ln, zb - z - 0.2) + 0.3
		elif r < 0.1:   # (a gap, a brass bookend)
			k("brass").box(Vector3(x0 + 0.2, y0, z + 0.05), Vector3(x1 - 0.2, y0 + h * 0.45, z + 0.12), BRASS_C.darkened(0.1), 0, 0.02)
			k("brass").box(Vector3(x0 + 0.2, y0, z + 0.05), Vector3(x1 - 0.2, y0 + 0.05, z + 0.9), BRASS_C.darkened(0.1), 0, 0.01)
			z += 0.2
		else:
			var t := 0.22 + 0.36 * _h(sd, j + 100) * _h(sd, j + 200) + 0.12 * _h(sd, j + 300)
			if z + t > zb: break
			var hh := h * (0.86 + 0.14 * _h(sd, j + 400))   # (near the board over them, as books are shelved by height)
			var lean := 0.0
			if _h(sd, j + 500) < 0.05 and z + t + 1.0 < zb: lean = 0.16 + 0.1 * _h(sd, j + 600)
			_book_up(x0 + 0.06 * _h(sd, j + 700), x1 - 0.12 * _h(sd, j + 800), z, z + t, y0, y0 + hh * cos(lean), idx, lean)
			z += t + (hh * sin(lean) if lean > 0.0 else 0.006)
		j += 1

# ---------------- east: the grandfather clock ----------------
## the face (toward +z, at z) of the board x0..x1 by y0..y1 round an opening: its sides ox0, ox1 from oy0 up to oy1, a round
## arch over them (its radius half their gap); the opening's reveal 'depth' back from the face. Its picture in metres, up it
## (a walnut board's grain upright)
func _arch_board(kt: RoomKit, x0: float, x1: float, y0: float, y1: float, ox0: float, ox1: float, oy0: float, oy1: float, z: float, depth: float, col: Color, n := 18) -> void:
	var zb := z - depth; var rc := col.darkened(0.14)
	_fq(kt, Vector2(x0, y0), Vector2(ox0, y0), Vector2(ox0, y1), Vector2(x0, y1), z, col)
	_fq(kt, Vector2(ox1, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(ox1, y1), z, col)
	if oy0 > y0 + 0.001: _fq(kt, Vector2(ox0, y0), Vector2(ox1, y0), Vector2(ox1, oy0), Vector2(ox0, oy0), z, col)
	var r := (ox1 - ox0) * 0.5; var cx := (ox0 + ox1) * 0.5; var h := y1 - oy1; var ac := atan2(h, r)
	var angs := [ac, PI - ac]
	for i in n + 1: angs.push_back(PI * i / n)
	angs.sort()
	var s := 0.0
	for i in angs.size() - 1:
		var a0: float = angs[i]; var a1: float = angs[i + 1]
		if a1 - a0 < 1e-4: continue
		var p0 := Vector2(cx + r * cos(a0), oy1 + r * sin(a0)); var p1 := Vector2(cx + r * cos(a1), oy1 + r * sin(a1))
		_fq(kt, p0, _arch_edge(a0, cx, oy1, r, h), _arch_edge(a1, cx, oy1, r, h), p1, z, col)
		var am := (a0 + a1) * 0.5; var l := r * (a1 - a0)
		kt.quad(Vector3(p0.x, p0.y, z), Vector3(p1.x, p1.y, z), Vector3(p1.x, p1.y, zb), Vector3(p0.x, p0.y, zb), Vector3(-cos(am), -sin(am), 0.0), rc,
			Vector2(s, 0.0), Vector2(s + l, 0.0), Vector2(s + l, depth), Vector2(s, depth))
		s += l
	kt.quad(Vector3(ox0, oy0, z), Vector3(ox0, oy1, z), Vector3(ox0, oy1, zb), Vector3(ox0, oy0, zb), Vector3.RIGHT, rc, Vector2(oy0, 0), Vector2(oy1, 0), Vector2(oy1, depth), Vector2(oy0, depth))
	kt.quad(Vector3(ox1, oy0, z), Vector3(ox1, oy1, z), Vector3(ox1, oy1, zb), Vector3(ox1, oy0, zb), Vector3.LEFT, rc, Vector2(oy0, 0), Vector2(oy1, 0), Vector2(oy1, depth), Vector2(oy0, depth))
	if oy0 > y0 + 0.001: kt.quad(Vector3(ox0, oy0, z), Vector3(ox1, oy0, z), Vector3(ox1, oy0, zb), Vector3(ox0, oy0, zb), Vector3.UP, rc, Vector2(ox0, 0), Vector2(ox1, 0), Vector2(ox1, depth), Vector2(ox0, depth))
## where the ray from an arch's middle at angle a meets the box round it (r out to each side, h up)
static func _arch_edge(a: float, cx: float, cy: float, r: float, h: float) -> Vector2:
	var d := Vector2(cos(a), sin(a)); var t := 1e9
	if absf(d.x) > 1e-5: t = r / absf(d.x)
	if d.y > 1e-5: t = minf(t, h / d.y)
	return Vector2(cx, cy) + d * t
## a quad on the plane z facing +z, its picture up it (u along y)
static func _fq(kt: RoomKit, a: Vector2, b: Vector2, c: Vector2, d: Vector2, z: float, col: Color) -> void:
	kt.quad(Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(c.x, c.y, z), Vector3(d.x, d.y, z), Vector3.BACK, col, Vector2(a.y, a.x), Vector2(b.y, b.x), Vector2(c.y, c.x), Vector2(d.y, d.x))
## an arched opening's outline at z: from its foot's west corner up, over and down (and back along its foot if close)
static func _arch_path(ox0: float, ox1: float, oy0: float, oy1: float, z: float, n := 18, close := true) -> PackedVector3Array:
	var p := PackedVector3Array(); var r := (ox1 - ox0) * 0.5; var cx := (ox0 + ox1) * 0.5
	p.push_back(Vector3(ox0, oy0, z))
	for i in n + 1: var a := PI - PI * i / n; p.push_back(Vector3(cx + r * cos(a), oy1 + r * sin(a), z))
	p.push_back(Vector3(ox1, oy0, z))
	if close: p.push_back(Vector3(ox0, oy0, z))
	return p
## an arched opening filled (its glass, the dark behind), facing +z at z
static func _arch_fill(kt: RoomKit, ox0: float, ox1: float, oy0: float, oy1: float, z: float, col: Color, n := 18) -> void:
	var r := (ox1 - ox0) * 0.5; var cx := (ox0 + ox1) * 0.5
	_fq(kt, Vector2(ox0, oy0), Vector2(ox1, oy0), Vector2(ox1, oy1), Vector2(ox0, oy1), z, col)
	for i in n:
		var a0 := PI * i / n; var a1 := PI * (i + 1) / n
		kt.tri(Vector3(cx, oy1, z), Vector3(cx + r * cos(a0), oy1 + r * sin(a0), z), Vector3(cx + r * cos(a1), oy1 + r * sin(a1), z), Vector3.BACK, col)
## a column: its shaft turned in m, its base and capital brass, from 'at' up h, r round
func _column(m: String, at: Vector3, h: float, r: float, col: Color) -> void:
	var kb := k("brass")
	kb.lathe(at, PackedVector2Array([Vector2(r * 1.45, 0.0), Vector2(r * 1.45, 0.1), Vector2(r * 1.25, 0.16), Vector2(r * 1.3, 0.22), Vector2(r * 1.05, 0.3), Vector2(r, 0.34)]), BRASS_C.darkened(0.06), 16)
	k(m).cyl(at + Vector3(0, 0.34, 0), r, r * 0.92, h - 0.78, col, 16, false)
	kb.lathe(at + Vector3(0, h - 0.44, 0), PackedVector2Array([Vector2(r * 0.92, 0.0), Vector2(r * 1.1, 0.06), Vector2(r * 1.05, 0.12), Vector2(r * 1.3, 0.26), Vector2(r * 1.5, 0.36), Vector2(r * 1.5, 0.44)]), BRASS_C, 16)
	kb.disc(at + Vector3(0, h, 0), r * 1.5, BRASS_C, 16)
## a bracket foot's outline (along the case's side from its corner, up): its scroll toward its inner end
const FOOT := [Vector2(0.0, 0.0), Vector2(0.95, 0.0), Vector2(0.95, 0.1), Vector2(1.06, 0.24), Vector2(1.24, 0.42), Vector2(1.5, 0.56), Vector2(1.72, 0.62), Vector2(1.72, 0.72), Vector2(0.0, 0.72)]
## a bracket foot at a case's corner c: its piece along x (the way dx goes) and its piece along z (the way dz goes), t thick
func _bracket_foot(c: Vector3, dx: float, dz: float, col: Color, t := 0.32) -> void:
	var p1 := PackedVector2Array(FOOT); var p2 := PackedVector2Array()
	for q: Vector2 in p1: p2.push_back(Vector2(maxf(q.x, t), q.y))
	xf = Transform3D(Basis(Vector3(dx, 0, 0), Vector3.UP, Vector3(0, 0, -dz)), c + Vector3(0, 0, dz * t)); k("walnut").extrude(p1, t, col)
	xf = Transform3D(Basis(Vector3(0, 0, dz), Vector3.UP, Vector3(-dx, 0, 0)), c + Vector3(dx * t, 0, 0)); k("walnut").extrude(p2, t, col)
	_un()
const FINIAL := [Vector2(0.16, 0.0), Vector2(0.2, 0.05), Vector2(0.11, 0.14), Vector2(0.09, 0.24), Vector2(0.2, 0.32), Vector2(0.29, 0.44), Vector2(0.3, 0.55),
	Vector2(0.26, 0.66), Vector2(0.14, 0.74), Vector2(0.07, 0.8), Vector2(0.09, 0.88), Vector2(0.07, 0.96), Vector2(0.0, 1.08)]

## the grandfather clock (ToyLiving.CLOCK; it faces the room, +z): its plinth on bracket feet and its raised panel; its trunk,
## its quarter columns, its glazed arched door and the dark case behind it (the pendulum swings there: LivingArt.pendulum), its
## three brass weights on their cables over their pulleys, the beat plate behind the bob; the waist moulding; its hood: its
## columns, its arched door round the painted dial (LivingTex.dial: the moon's dial in the arch; the hands are their own
## meshes, LivingArt.hand), its glass, its side windows, its cornice and three brass finials (ToyLiving keeps you out of them)
func grandfather_clock(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var W := WALNUT_C; var cx := (x0 + x1) * 0.5; var dark := W.darkened(0.62); var B := BRASS_C
	# the plinth: its feet, its moulding over them, its raised panel, the lip round its top
	for f: Array in [[x0, z1, 1.0, -1.0], [x1, z1, -1.0, -1.0], [x0, z0, 1.0, 1.0], [x1, z0, -1.0, 1.0]]:
		_bracket_foot(Vector3(f[0], 0.0, f[1]), f[2], f[3], W)
	var kw := k("walnut")
	kw.box(Vector3(x0 + 0.35, 0.0, z0 + 0.35), Vector3(x1 - 0.35, 0.7, z1 - 0.35), dark, 1, 0.0, Vector2.ZERO, 4 | 8)
	kw.box(Vector3(x0 - 0.08, 0.62, z0 - 0.08), Vector3(x1 + 0.08, 0.84, z1 + 0.08), W.darkened(0.05), 0, 0.07)
	kw.box(Vector3(x0, 0.84, z0), Vector3(x1, 2.25, z1), W, 1, 0.03, Vector2.ZERO, 4 | 8)
	kw.box(Vector3(x0 + 0.85, 1.05, z1 - 0.02), Vector3(x1 - 0.85, 2.0, z1 + 0.08), W.lightened(0.06), 1, 0.07, Vector2(2.1, 0.4), 32)
	kw.box(Vector3(x0 - 0.06, 2.25, z0 - 0.06), Vector3(x1 + 0.06, 2.4, z1 + 0.06), W.darkened(0.05), 0, 0.05)
	# the trunk: its case (its front round the door its own), the mouldings at its foot and its waist, its quarter columns
	var tx0 := x0 + 0.9; var tx1 := x1 - 0.9; var tz0 := z0 + 0.5; var tz1 := z1 - 0.4; var ty0 := 2.4; var ty1 := 21.6
	kw.box(Vector3(tx0, ty0, tz0), Vector3(tx1, ty1, tz1), W, 1, 0.0, Vector2(1.3, 0.2), 4 | 8 | 16)
	var dx0 := cx - 2.1; var dx1 := cx + 2.1; var dy0 := 3.6; var dy1 := 18.6
	_arch_board(kw, tx0, tx1, ty0, ty1, dx0, dx1, dy0, dy1, tz1, 0.2, W)
	kw.box(Vector3(tx0 - 0.3, ty0, tz0 - 0.3), Vector3(tx1 + 0.3, ty0 + 0.3, tz1 + 0.22), W.darkened(0.04), 0, 0.1)
	kw.box(Vector3(tx0 - 0.15, ty0 + 0.3, tz0 - 0.15), Vector3(tx1 + 0.15, ty0 + 0.45, tz1 + 0.1), W, 0, 0.05)
	kw.box(Vector3(tx0 - 0.25, ty1 - 0.35, tz0 - 0.25), Vector3(tx1 + 0.25, ty1, tz1 + 0.22), W.darkened(0.04), 0, 0.1)
	kw.box(Vector3(tx0 - 0.12, ty1 - 0.5, tz0 - 0.12), Vector3(tx1 + 0.12, ty1 - 0.35, tz1 + 0.1), W, 0, 0.05)
	for qx: float in [tx0 + 0.12, tx1 - 0.12]: _column("walnut", Vector3(qx, ty0 + 0.45, tz1 + 0.02), ty1 - ty0 - 0.95, 0.2, W.lightened(0.04))
	k("walnut").tube(_arch_path(dx0, dx1, dy0, dy1, tz1 + 0.03), 0.1, W.lightened(0.1), 8)
	_arch_fill(k("glass_l"), dx0, dx1, dy0, dy1, tz1 - 0.1, Color(0.82, 0.88, 0.92, 0.16))
	k("brass").box(Vector3(dx1 + 0.28, 10.5, tz1 - 0.02), Vector3(dx1 + 0.5, 11.3, tz1 + 0.08), B, 0, 0.04)   # (its keyhole's escutcheon)
	# inside it: the back, the sides, its floor and top, dark
	var iz := tz1 - 0.2; var ib := tz0 + 0.4; var ix0 := tx0 + 0.32; var ix1 := tx1 - 0.32; var iy0 := ty0 + 0.6; var iy1 := ty1 - 0.4
	var kd := k("walnut")
	_fq(kd, Vector2(ix0, iy0), Vector2(ix1, iy0), Vector2(ix1, iy1), Vector2(ix0, iy1), ib, dark)
	kd.quad(Vector3(ix0, iy0, ib), Vector3(ix0, iy1, ib), Vector3(ix0, iy1, iz), Vector3(ix0, iy0, iz), Vector3.RIGHT, dark.darkened(0.15), Vector2(iy0, ib), Vector2(iy1, ib), Vector2(iy1, iz), Vector2(iy0, iz))
	kd.quad(Vector3(ix1, iy0, ib), Vector3(ix1, iy1, ib), Vector3(ix1, iy1, iz), Vector3(ix1, iy0, iz), Vector3.LEFT, dark.darkened(0.15), Vector2(iy0, ib), Vector2(iy1, ib), Vector2(iy1, iz), Vector2(iy0, iz))
	kd.quad(Vector3(ix0, iy0, ib), Vector3(ix1, iy0, ib), Vector3(ix1, iy0, iz), Vector3(ix0, iy0, iz), Vector3.UP, dark.darkened(0.25), Vector2(ix0, ib), Vector2(ix1, ib), Vector2(ix1, iz), Vector2(ix0, iz))
	kd.quad(Vector3(ix0, iy1, ib), Vector3(ix1, iy1, ib), Vector3(ix1, iy1, iz), Vector3(ix0, iy1, iz), Vector3.DOWN, dark.darkened(0.3), Vector2(ix0, ib), Vector2(ix1, ib), Vector2(ix1, iz), Vector2(ix0, iz))
	# the weights, their pulleys and hooks, the cables up to the movement
	var kb := k("brass"); var wz := z0 + 2.8
	for wx: float in [cx - 1.6, cx, cx + 1.6]:
		kb.lathe(Vector3(wx, 11.9, wz), PackedVector2Array([Vector2(0.0, -0.12), Vector2(0.4, -0.1), Vector2(0.54, 0.0), Vector2(0.55, 0.15), Vector2(0.55, 2.25), Vector2(0.52, 2.38), Vector2(0.3, 2.46), Vector2(0.12, 2.5), Vector2(0.0, 2.52)]), B, 24)
		for ry: float in [12.3, 13.95]: kb.lathe(Vector3(wx, ry, wz), PackedVector2Array([Vector2(0.55, 0.0), Vector2(0.585, 0.04), Vector2(0.585, 0.1), Vector2(0.55, 0.14)]), B.lightened(0.1), 24)
		kb.cyl(Vector3(wx, 14.42, wz), 0.05, 0.05, 0.38, B.darkened(0.2), 8)
		_olathe("brass", Vector3(wx, 15.1, wz - 0.06), Vector3(0, 0, 1), PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.33, 0.04), Vector2(0.3, 0.12), Vector2(0.06, 0.12), Vector2(0.0, 0.14)]), B.darkened(0.12), 16)
		for sx: float in [-1.0, 1.0]: k("brass").tube(PackedVector3Array([Vector3(wx + sx * 0.31, 15.1, wz), Vector3(wx + sx * 0.31, iy1, wz)]), 0.03, B.lightened(0.08), 6)
	# the beat plate on the case's back, under the bob's swing
	var pv := Vector2(cx, PEND_PIVOT); kb = k("brass")
	for i in 16:
		var t0 := -0.22 + 0.44 * i / 16.0; var t1 := -0.22 + 0.44 * (i + 1) / 16.0
		_fq(kb, pv + Vector2(sin(t0), -cos(t0)) * 11.4, pv + Vector2(sin(t1), -cos(t1)) * 11.4, pv + Vector2(sin(t1), -cos(t1)) * 11.85, pv + Vector2(sin(t0), -cos(t0)) * 11.85, ib + 0.02, B.darkened(0.15))
	var kl := k("lacquer", true)
	for i in 9:
		var t := -0.16 + 0.04 * i; var a := pv + Vector2(sin(t), -cos(t)) * 11.42; var b := pv + Vector2(sin(t), -cos(t)) * (11.72 if i % 4 == 0 else 11.6)
		var sd := Vector2(cos(t), sin(t)) * 0.02
		_fq(kl, a - sd, a + sd, b + sd, b - sd, ib + 0.03, LACQUER_C)
	# the hood: its case, its arched door round the dial, the dial, its glass, its columns, its side windows, its cornice
	var hx0 := x0 + 0.4; var hx1 := x1 - 0.4; var hy0 := ty1; var hy1 := top - 0.6; var D := DIAL; var spring: float = float(D[3]) - (float(D[1]) - float(D[0])) * 0.5
	kw = k("walnut")
	kw.box(Vector3(hx0, hy0, z0), Vector3(hx1, hy1, z1), W, 1, 0.0, Vector2(0.4, 0.9), 4 | 16)
	_arch_board(kw, hx0, hx1, hy0, hy1, D[0], D[1], D[2], spring, z1, -DIAL_Z, W)
	var dz := z1 + DIAL_Z
	k("dial").quad(Vector3(D[0], D[2], dz), Vector3(D[1], D[2], dz), Vector3(D[1], D[3], dz), Vector3(D[0], D[3], dz), Vector3.BACK, Color(0.88, 0.88, 0.88), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	k("brass").tube(_arch_path(D[0], D[1], D[2], spring, z1 + 0.02), 0.1, GILT_C, 8)
	_arch_fill(k("glass_l"), D[0], D[1], D[2], spring, dz + 0.16, Color(0.85, 0.9, 0.95, 0.12))
	for qx: float in [hx0 + 0.35, hx1 - 0.35]: _column("walnut", Vector3(qx, hy0 + 0.25, z1 + 0.06), hy1 - hy0 - 0.35, 0.24, W.lightened(0.04))
	for s: float in [-1.0, 1.0]:
		xf = Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(hx1 if s > 0.0 else hx0, 0.0, 0.0))
		var ua := -s * (z0 + 1.7); var ub := -s * (z1 - 1.7); var u0 := minf(ua, ub); var u1 := maxf(ua, ub)
		_arch_fill(k("lacquer"), u0, u1, 23.6, 27.6, 0.01, LACQUER_C.lightened(0.04))
		_arch_fill(k("glass_l"), u0, u1, 23.6, 27.6, 0.03, Color(0.85, 0.9, 0.95, 0.1))
		k("walnut").tube(_arch_path(u0, u1, 23.6, 27.6, 0.04), 0.08, W.lightened(0.1), 8)
	_un()
	kw = k("walnut")
	kw.box(Vector3(hx0 - 0.2, hy1, z0 - 0.1), Vector3(hx1 + 0.2, hy1 + 0.22, z1 + 0.2), W.darkened(0.06), 0, 0.06)
	kw.box(Vector3(hx0 - 0.42, hy1 + 0.22, z0 - 0.2), Vector3(hx1 + 0.42, top, z1 + 0.42), W, 0, 0.08)
	for fx: float in [hx0 + 0.3, cx, hx1 - 0.3]:
		kw.box(Vector3(fx - 0.28, top, z1 - 0.5), Vector3(fx + 0.28, top + 0.2, z1 + 0.06), W, 0, 0.04, Vector2.ZERO, 8)
		k("brass").lathe(Vector3(fx, top + 0.2, z1 - 0.22), PackedVector2Array(FINIAL), B, 16)

# ---------------- east: the fireplace ----------------
## a moulding's section (Vector2(out, up): round its face from its foot at the wall to its top back at the wall) run straight
## from a to b; its picture's u along it (the grain along a shelf's or a rail's length, which _molding runs round it)
func _run(m: String, a: Vector3, b: Vector3, out: Vector3, shape: Array, col: Color, y0 := 0.0, ea := Vector3.ZERO, eb := Vector3.ZERO) -> void:
	if (b - a).dot(out.cross(Vector3.UP)) < 0.0:
		var t := a; a = b; b = t; var te := ea; ea = eb; eb = te
	var rows := []
	for q: Vector2 in shape:
		rows.push_back(PackedVector3Array([a + (out + ea) * q.x + Vector3.UP * (y0 + q.y), b + (out + eb) * q.x + Vector3.UP * (y0 + q.y)]))
	k(m).grid(rows, col)
## a section's end (the same Vector2(out, up) outline, closed back along the wall) at 'at', facing n
func _lcap(m: String, at: Vector3, out: Vector3, n: Vector3, shape: Array, col: Color, y0 := 0.0) -> void:
	var poly := PackedVector2Array(shape); var ti := Geometry2D.triangulate_polygon(poly); var kt := k(m)
	for i in range(0, ti.size(), 3):
		var q0 := poly[ti[i]]; var q1 := poly[ti[i + 1]]; var q2 := poly[ti[i + 2]]
		kt.tri(at + out * q0.x + Vector3.UP * (y0 + q0.y), at + out * q1.x + Vector3.UP * (y0 + q1.y), at + out * q2.x + Vector3.UP * (y0 + q2.y), n, col, q0, q1, q2)

const STONE_CS := ["9a8f80", "a39684", "8c8274", "b0a48f", "7f776d", "a8957a", "938a7f", "6f6a64", "b5a58c", "9c8b74", "8a7a68", "a69c8e"]
## fieldstone laid up a wall's face: the face from a along d (l0 to l1 along it), y0 to y1, facing n; its mortar, its stones
## in rough courses (each its own size and colour, a hand proud of the mortar at most); 'holes' ([along from, to, y from, to])
## left bare where what hangs covers them
func _fieldstone(a: Vector3, d: Vector3, n: Vector3, l0: float, l1: float, y0: float, y1: float, seed_: int, holes := []) -> void:
	var kt := k("stone")
	_wall_q(kt, a + d * l0, a + d * l1, y0, y1, n, Color("9a9285"))
	var y := y0 + 0.04; var row := 0
	while y < y1 - 0.4:
		var ch := 1.5 + 0.9 * _h(seed_ + row, 1.0)
		if y + ch > y1 - 0.5: ch = y1 - y - 0.04
		var l := l0 - 1.2 * _h(seed_ + row, 2.0); var j := 0
		while l < l1 - 0.3:
			var cw := 1.7 + 1.9 * _h(seed_ * 7 + row, j)
			var la := maxf(l, l0); var lb := minf(l + cw, l1)
			if lb - la > 0.55:
				var bare := false
				for hh: Array in holes:
					if lb > float(hh[0]) + 0.6 and la < float(hh[1]) - 0.6 and y + ch > float(hh[2]) + 0.6 and y < float(hh[3]) - 0.6: bare = true
				if not bare:
					var g := 0.1 + 0.06 * _h(row, j + 3.0)
					var sw := (lb - la) * 0.5 - g; var sh := ch * 0.5 - g * (0.8 + 0.4 * _h(row + 5, j))
					var proud := 0.15 + 0.1 * _h(row + j, seed_); var rd := 0.55
					var cut := sqrt(1.0 - pow((rd - proud) / rd, 2.0))
					var c := a + d * ((la + lb) * 0.5 + 0.15 * (_h(row, j + 7.0) - 0.5)) + Vector3.UP * (y + ch * 0.5 + 0.12 * (_h(row, j + 9.0) - 0.5)) + n * (proud - rd)
					var r := (d.abs() * sw + Vector3.UP * sh) / cut + n.abs() * rd
					var col := Color(STONE_CS[int(_h(seed_ + row * 13, j * 3.0) * STONE_CS.size()) % STONE_CS.size()])
					_stone(kt, c, r, d, n, col.darkened(0.12 * _h(row, j + 11.0)).lightened(0.05 * _h(j, row + 13.0)))
			l += cw; j += 1
		y += ch; row += 1

## a fieldstone's face: the half of the ellipsoid (r: its half sizes along the wall d, up and out n, as Vector3s summed) that
## stands out of the wall, 5 by 4 (its back, sunk in the wall's mortar, is never seen)
func _stone(kt: RoomKit, c: Vector3, r: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	var e := n.cross(Vector3.UP)   # (along the wall, so that up across it and e along it face out along n: RoomKit.grid's normals)
	var rd := absf(r.dot(d.abs())); var ru := r.y; var rn := absf(r.dot(n.abs())); var rows := []
	for iv in 5:
		var v := -PI * 0.5 + PI * iv / 4.0; var row := PackedVector3Array()
		for iu in 6:
			var u := -PI * 0.5 + PI * iu / 5.0
			row.push_back(c + e * (rd * sin(u) * cos(v)) + Vector3.UP * (ru * sin(v)) + n * (rn * cos(u) * cos(v)))
		rows.push_back(row)
	kt.grid(rows, col)
## the mantel shelf's section (out from the breast's face, up from its foot): its underside, its ogee, its fillet, its top
const SHELF := [Vector2(1.0, 0.0), Vector2(3.6, 0.0), Vector2(3.75, 0.08), Vector2(3.85, 0.22), Vector2(4.1, 0.4), Vector2(4.45, 0.55), Vector2(4.75, 0.62),
	Vector2(4.75, 0.72), Vector2(5.0, 0.78), Vector2(5.0, 1.12), Vector2(4.92, 1.2), Vector2(0.0, 1.2)]
const FIREBACK := [Vector2(-6.4, 0.0), Vector2(6.4, 0.0), Vector2(6.4, 6.6), Vector2(5.7, 7.4), Vector2(4.2, 8.0), Vector2(2.2, 8.35), Vector2(0.0, 8.5),
	Vector2(-2.2, 8.35), Vector2(-4.2, 8.0), Vector2(-5.7, 7.4), Vector2(-6.4, 6.6)]
## the chimney breast (Ch: x from, z from, x to, z to; to the ceiling) round the firebox F ([z from, to, y from, to, its back
## x]): its fieldstone (its front over the mantel and beside it, both its sides; bare behind the mirror), the crown wrapped round
## it; the marble surround (its pilasters P on their plinths, their capitals, the slips, the frieze and its tablet), the walnut
## mantel shelf M (its ogee front); the firebox's sooty bricks, its iron fireback (a sun on it), its floor of ash; the slate
## hearth H in three slabs
func fireplace(Ch: Array, F: Array, H: Array, M: Array, P: Array) -> void:
	if not live(): return
	var fx: float = Ch[0]; var cz0: float = Ch[1]; var cx1: float = Ch[2]; var cz1: float = Ch[3]
	var oz0: float = F[0]; var oz1: float = F[1]; var oy0: float = F[2]; var oy1: float = F[3]; var bx: float = F[4]
	var my := ToyLiving.MANTEL_Y; var my0 := my - 1.2
	# the fieldstone: the front over the mantel (bare behind the mirror), beside it under the mantel's ends, the two sides
	var front := Vector3(fx, 0, cz0); var L := cz1 - cz0
	_fieldstone(front, Vector3(0, 0, 1), Vector3(-1, 0, 0), 0.0, L, my, CROWN_FOOT, 31, [[L * 0.5 - 6.3, L * 0.5 + 6.3, 22.8, 37.2]])
	_fieldstone(front, Vector3(0, 0, 1), Vector3(-1, 0, 0), 0.0, float(M[1]) - cz0 - 0.3, 0.0, my, 37)
	_fieldstone(front, Vector3(0, 0, 1), Vector3(-1, 0, 0), float(M[3]) - cz0 + 0.3, L, 0.0, my, 41)
	_fieldstone(Vector3(fx, 0, cz0), Vector3(1, 0, 0), Vector3(0, 0, -1), 0.0, cx1 - fx, 0.0, CROWN_FOOT, 43)
	_fieldstone(Vector3(fx, 0, cz1), Vector3(1, 0, 0), Vector3(0, 0, 1), 0.0, cx1 - fx, 0.0, CROWN_FOOT, 47)
	# the crown round it (the room's crown runs on behind it, inside)
	_molding("paint", Vector3(cx1, 0, cz0), Vector3(fx, 0, cz0), Vector3(0, 0, -1), CROWN, TRIM_C, 0.0, Vector3(-1, 0, 0), Vector3(-1, 0, 0))
	_molding("paint", Vector3(fx, 0, cz0), Vector3(fx, 0, cz1), Vector3(-1, 0, 0), CROWN, TRIM_C, 0.0, Vector3(0, 0, -1), Vector3(0, 0, 1))
	_molding("paint", Vector3(fx, 0, cz1), Vector3(cx1, 0, cz1), Vector3(0, 0, 1), CROWN, TRIM_C, 0.0, Vector3(-1, 0, 0), Vector3(-1, 0, 0))
	# the marble surround: the slips between the pilasters and the opening, the pilasters, the frieze over the opening
	var km := k("marble"); var MC := Color("e2dacd"); var MV := Color("cdc3b3")
	var pz0: float = P[0][3]; var pz1: float = P[1][1]
	for zz: Array in [[pz0, oz0, oz0 - 0.35, oz0], [oz1, pz1, oz1, oz1 + 0.35]]:   # (each slip, and the marble edge round the opening on it)
		var za: float = zz[0]; var zb: float = zz[1]
		km.quad(Vector3(fx - 0.02, 0.0, za), Vector3(fx - 0.02, 0.0, zb), Vector3(fx - 0.02, oy1, zb), Vector3(fx - 0.02, oy1, za), Vector3.LEFT, MV, Vector2(za, 0.0), Vector2(zb, 0.0), Vector2(zb, oy1), Vector2(za, oy1))
		km.box(Vector3(fx - 0.22, 0.0, zz[2]), Vector3(fx, oy1, zz[3]), MC, 1, 0.05)
	for p: Array in P:
		var px0: float = p[0]; var qz0: float = p[1]; var qz1: float = p[3]
		km.box(Vector3(px0 - 0.15, 0.0, qz0 - 0.12), Vector3(fx, 1.5, qz1 + 0.12), MC.darkened(0.05), 1, 0.08, Vector2(qz0, 0.0))
		km.box(Vector3(px0 - 0.05, 1.5, qz0 - 0.04), Vector3(fx, 1.7, qz1 + 0.04), MC, 1, 0.04)
		km.box(Vector3(px0, 1.7, qz0), Vector3(fx, my0 - 1.5, qz1), MC, 1, 0.04, Vector2(qz0 * 0.7, 3.0), 8)
		km.box(Vector3(px0 - 0.06, 2.6, qz0 + 0.5), Vector3(px0 + 0.02, my0 - 2.6, qz1 - 0.5), MV.lightened(0.05), 1, 0.03)
		for f in 3:   # (its flutes: three dark grooves down the raised panel)
			var fz := qz0 + 1.1 + (qz1 - qz0 - 2.2) * f / 2.0
			k("marble", true).box(Vector3(px0 - 0.075, 3.1, fz - 0.09), Vector3(px0 - 0.06, my0 - 3.1, fz + 0.09), MV.darkened(0.25))
		km.box(Vector3(px0 - 0.1, my0 - 1.5, qz0 - 0.08), Vector3(fx, my0 - 1.2, qz1 + 0.08), MC.darkened(0.03), 1, 0.06)
		km.box(Vector3(px0 - 0.2, my0 - 1.2, qz0 - 0.12), Vector3(fx, my0, qz1 + 0.12), MC, 1, 0.08)
	km.box(Vector3(60.6, oy1, pz0), Vector3(fx, my0, pz1), MC, 2, 0.04)
	km.box(Vector3(60.45, oy1, pz0), Vector3(60.62, oy1 + 0.28, pz1), MC.darkened(0.04), 2, 0.06)
	km.box(Vector3(60.46, oy1 + 0.9, -4.2), Vector3(60.62, my0 - 0.9, 4.2), MV.lightened(0.06), 2, 0.06)
	_olathe("marble", Vector3(60.46, (oy1 + my0) * 0.5, 0.0), Vector3(-1, 0, 0), PackedVector2Array([Vector2(1.2, 0.0), Vector2(1.18, 0.08), Vector2(0.9, 0.14), Vector2(0.5, 0.18), Vector2(0.0, 0.2)]), MC.lightened(0.04), 24)
	# the walnut mantel shelf
	_run("walnut", Vector3(63.0, 0, float(M[1]) - 0.3), Vector3(63.0, 0, float(M[3]) + 0.3), Vector3(-1, 0, 0), SHELF, WALNUT_C, my0)
	for e: Array in [[float(M[1]) - 0.3, Vector3(0, 0, -1)], [float(M[3]) + 0.3, Vector3(0, 0, 1)]]:
		_lcap("walnut", Vector3(63.0, 0, e[0]), Vector3(-1, 0, 0), e[1], SHELF, WALNUT_C.darkened(0.08), my0)
	# the firebox: its back, its sides and its top, the soot heavier up them and toward the back; its floor of ash
	var kb := k("bricks"); var soot := Color("3a302b"); var brick := Color("8a5f4a")
	quad4(kb, Vector3(bx, oy0, oz0), Vector3(bx, oy0, oz1), Vector3(bx, oy1, oz1), Vector3(bx, oy1, oz0), Vector3.LEFT, brick.darkened(0.15), brick.darkened(0.15), soot, soot,
		Vector2(oz0, -oy0), Vector2(oz1, -oy0), Vector2(oz1, -oy1), Vector2(oz0, -oy1))
	for s: Array in [[oz0, Vector3(0, 0, 1)], [oz1, Vector3(0, 0, -1)]]:
		var zz: float = s[0]
		quad4(kb, Vector3(fx, oy0, zz), Vector3(bx, oy0, zz), Vector3(bx, oy1, zz), Vector3(fx, oy1, zz), s[1], brick, brick.darkened(0.15), soot, soot.lightened(0.08),
			Vector2(fx, -oy0), Vector2(bx, -oy0), Vector2(bx, -oy1), Vector2(fx, -oy1))
	quad4(kb, Vector3(fx, oy1, oz0), Vector3(bx, oy1, oz0), Vector3(bx, oy1, oz1), Vector3(fx, oy1, oz1), Vector3.DOWN, soot, soot, soot, soot, Vector2(oz0, fx), Vector2(oz0, bx), Vector2(oz1, bx), Vector2(oz1, fx))
	var ks := k("stone")
	ks.quad(Vector3(fx, oy0 + 0.01, oz0), Vector3(bx, oy0 + 0.01, oz0), Vector3(bx, oy0 + 0.01, oz1), Vector3(fx, oy0 + 0.01, oz1), Vector3.UP, Color("3a3532"))
	for i in 16:   # (the ash: soft grey drifts on it)
		var at := Vector3(lerpf(fx + 0.6, bx - 0.6, _h(i, 1.0)), oy0 + 0.02, lerpf(oz0 + 0.8, oz1 - 0.8, _h(i, 2.0)))
		ks.disc(at, 0.5 + 0.9 * _h(i, 3.0), Color("7a7570").darkened(0.3 * _h(i, 4.0)), 12)
	# the fireback: a cast iron plate, its raised border, a sun in its middle
	xf = Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(bx, oy0, 0.0)); k("iron").extrude(PackedVector2Array(FIREBACK), 0.15, IRON_C.darkened(0.35))
	var inner := PackedVector2Array()
	for q: Vector2 in FIREBACK: inner.push_back(Vector2(q.x * 0.82, 0.5 + q.y * 0.82))
	xf = Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(bx - 0.15, oy0, 0.0)); k("iron").extrude(inner, 0.05, IRON_C.darkened(0.28), true, false)
	_un()
	var sun := Vector3(bx - 0.2, oy0 + 4.4, 0.0)
	_olathe("iron", sun, Vector3(-1, 0, 0), PackedVector2Array([Vector2(1.1, 0.0), Vector2(1.05, 0.08), Vector2(0.7, 0.16), Vector2(0.0, 0.2)]), IRON_C.darkened(0.2), 24)
	for i in 12:
		var a := TAU * i / 12.0; var d := Vector3(0, sin(a), cos(a))
		_obox("iron", sun + d * 1.9 + Vector3(-0.04, 0, 0), Vector3(-1, 0, 0), d, Vector3(0.05, 0.6, 0.12 if i % 2 == 0 else 0.07), IRON_C.darkened(0.24))
	# the slate hearth: three slabs, their joints
	var hx0: float = H[0]; var hz0: float = H[1]; var hx1: float = H[2]; var hz1: float = H[3]; var hy := ToyLiving.HEARTH_Y
	var cuts := [hz0, -4.65, 4.65, hz1]; var kh := k("slate")
	for i in 3:
		kh.box(Vector3(hx0, 0.0, float(cuts[i]) + 0.04), Vector3(hx1, hy, float(cuts[i + 1]) - 0.04), SLATE_C.lightened(0.04 * i), 0, 0.06, Vector2(3.1 * i, 1.7 * i))
	for i in [1, 2]: kh.box(Vector3(hx0 + 0.06, 0.0, float(cuts[i]) - 0.05), Vector3(hx1, hy - 0.05, float(cuts[i]) + 0.05), SLATE_C.darkened(0.5))

# ---------------- east: before the fire and on the mantel ----------------
## the fire's screen on the hearth (ToyLiving.FENDER: x from, z from, x to, z to; from y up to top): low, so you can step over
## it (the guide's: 0.8); its brass frame and posts, its fine iron mesh (dark, the fire seen through it)
func fender(x0: float, z0: float, x1: float, z1: float, y: float, top: float) -> void:
	if not live(): return
	var xm := (x0 + x1) * 0.5; var kb := k("brass"); var B := BRASS_C
	kb.box(Vector3(x0 - 0.08, y, z0), Vector3(x1 + 0.08, y + 0.16, z1), B.darkened(0.1), 2, 0.04)
	kb.tube(PackedVector3Array([Vector3(xm, top - 0.07, z0), Vector3(xm, top - 0.07, z1)]), 0.07, B, 10, true)
	kb.tube(PackedVector3Array([Vector3(xm, y + 0.2, z0), Vector3(xm, y + 0.2, z1)]), 0.04, B.darkened(0.08), 8)
	for z: float in [z0, z1]:
		kb.cyl(Vector3(xm, y, z), 0.1, 0.08, top - y, B, 12, false)
		kb.ball(Vector3(xm, top + 0.04, z), Vector3(0.13, 0.13, 0.13), B, 12, 6)
	for z: float in [z0 + 0.6, z1 - 0.6]:
		kb.box(Vector3(xm - 0.42, y, z - 0.08), Vector3(xm + 0.42, y + 0.07, z + 0.08), B.darkened(0.12), 0, 0.03)
	var kg := k("glass_l"); var mc := Color(0.07, 0.06, 0.05, 0.42)
	for n: Vector3 in [Vector3.LEFT, Vector3.RIGHT]:
		kg.quad(Vector3(xm, y + 0.2, z0 + 0.09), Vector3(xm, y + 0.2, z1 - 0.09), Vector3(xm, top - 0.12, z1 - 0.09), Vector3(xm, top - 0.12, z0 + 0.09), n, mc)
	var kw := k("iron", true); var nb := int((z1 - z0) / 0.28)
	for i in nb:
		var z := z0 + (i + 0.5) * (z1 - z0) / nb
		kw.box(Vector3(xm - 0.012, y + 0.2, z - 0.012), Vector3(xm + 0.012, top - 0.1, z + 0.012), IRON_C.darkened(0.35), 0, 0.0, Vector2.ZERO, 4 | 8)
	for yy: float in [y + 0.38, (y + top) * 0.5, top - 0.24]:
		kw.box(Vector3(xm - 0.012, yy - 0.012, z0), Vector3(xm + 0.012, yy + 0.012, z1), IRON_C.darkened(0.35), 0, 0.0, Vector2.ZERO, 16 | 32)

## a log from a to b, r round: its bark (24 round, the guide's), its two ends' grain inside a charred ring; 'burning': the
## cracks along its underside glow (the "ember" material, LivingFx breathes it with the fire)
func _log(a: Vector3, b: Vector3, r: float, seed_: int, burning := false) -> void:
	var d := b - a; var L := d.length(); var dn := d / L
	var prof := PackedVector2Array()
	for i in 7: prof.push_back(Vector2(r * (0.93 + 0.12 * _h(seed_, i)), L * i / 6.0))
	_olathe("bark", a, dn, prof, Color("3c3026") if burning else Color("6a5644"), 24)
	xf = toward(dn, a)
	k("endgrain").disc(Vector3.ZERO, r * 0.88, Color("8a6a48").darkened(0.35 if burning else 0.0), 24, 0.0, false)
	k("bark").disc(Vector3.ZERO, prof[0].x, Color("1c1612") if burning else Color("4a3a2c"), 24, r * 0.88, false)
	xf = toward(dn, b)
	k("endgrain").disc(Vector3.ZERO, r * 0.88, Color("8a6a48").darkened(0.35 if burning else 0.0), 24, 0.0, true)
	k("bark").disc(Vector3.ZERO, prof[6].x, Color("1c1612") if burning else Color("4a3a2c"), 24, r * 0.88, true)
	_un()
	if not burning: return
	var side := dn.cross(Vector3.UP).normalized(); var down := side.cross(dn).normalized() * -1.0
	if down.y > 0.0: down = -down
	var ke := k("ember")
	for c in 4:   # (each crack: a thin glowing line along its underside, a little proud of the bark)
		var t0 := 0.08 + 0.22 * c + 0.05 * _h(seed_, c + 20.0); var t1 := t0 + 0.14 + 0.08 * _h(seed_, c + 30.0)
		var ang := (-0.7 + 1.4 * _h(seed_, c + 40.0)); var n := (down * cos(ang) + side * sin(ang)).normalized()
		var w := n.cross(dn).normalized() * 0.05
		var p0 := a + d * t0 + n * r * 1.0; var p1 := a + d * t1 + n * r * 1.0
		ke.quad(p0 - w, p1 - w, p1 + w, p0 + w, n, Color("ff7a2a").lerp(Color("ffb050"), _h(seed_, c + 50.0)))

## the fire's logs (FIRE: the hearth's middle inside the firebox): two iron firedogs (their bars, their scrolled feet, a brass
## ball on each post), three split logs burning, the bed of coals and ash under them; the flames, the sparks and the light are
## LivingFx's
func logs(at: Vector3) -> void:
	if not live(): return
	var y0 := at.y; var ki := k("iron"); var IC := IRON_C.darkened(0.4)
	for s: float in [-1.0, 1.0]:
		var z := at.z + s * 3.6
		ki.box(Vector3(at.x - 2.6, y0 + 1.0, z - 0.14), Vector3(at.x + 2.2, y0 + 1.28, z + 0.14), IC, 0, 0.04)
		ki.box(Vector3(at.x + 1.9, y0, z - 0.3), Vector3(at.x + 2.2, y0 + 1.0, z + 0.3), IC, 0, 0.03)
		ki.box(Vector3(at.x - 2.95, y0, z - 0.45), Vector3(at.x - 2.35, y0 + 0.22, z + 0.45), IC, 0, 0.06)
		ki.cyl(Vector3(at.x - 2.65, y0 + 0.22, z), 0.15, 0.11, 2.4, IC, 12)
		k("brass").ball(Vector3(at.x - 2.65, y0 + 2.86, z), Vector3(0.3, 0.3, 0.3), BRASS_C, 16, 10)
	_log(Vector3(at.x - 1.0, y0 + 2.03, at.z - 5.1), Vector3(at.x - 0.85, y0 + 2.03, at.z + 4.5), 0.75, 1, true)
	_log(Vector3(at.x + 1.05, y0 + 1.98, at.z - 4.4), Vector3(at.x + 0.9, y0 + 1.98, at.z + 5.0), 0.7, 2, true)
	_log(Vector3(at.x - 0.7, y0 + 3.2, at.z - 3.0), Vector3(at.x + 0.35, y0 + 3.0, at.z + 3.6), 0.55, 3, true)
	var ke := k("ember"); var ks := k("stone")
	for i in 46:   # (the coals glowing under them, the grey ash round them)
		var p := at + Vector3(-2.2 + 4.4 * _h(i, 1.0), 0.12, -3.6 + 7.2 * _h(i, 2.0)); var r := 0.18 + 0.2 * _h(i, 3.0)
		if i % 3 == 2: ks.ball(p, Vector3(r * 1.3, r * 0.5, r * 1.1), Color("8a8580").darkened(0.3 * _h(i, 4.0)), 8, 4)
		else: ke.ball(p, Vector3(r, r * 0.7, r * 1.1), Color("c8321a").lerp(Color("ff9a3a"), _h(i, 5.0)), 8, 5)

## a brass candlestick on the mantel, CANDLE_S of the size it was drawn at (ToyLiving's collider round it: 0.6 * CANDLE_S round,
## 4.6 * CANDLE_S high): its foot, its knopped stem, its drip pan, an ivory candle with a run of wax down it, its wick; its
## flame's place kept for LivingFx. (1.90.0: at 0.85 and at the mantel's back, clear of the airship over its front: L-12)
const CANDLE_S := 0.85
# ---------------- the turned things' outlines (radius, height up them): drawn from these, ToyLiving's colliders stood round them ----------------
const CANDLE_PROF := [Vector2(0.6, 0.0), Vector2(0.6, 0.06), Vector2(0.54, 0.12), Vector2(0.36, 0.2), Vector2(0.2, 0.3), Vector2(0.14, 0.4),
	Vector2(0.12, 0.8), Vector2(0.2, 0.9), Vector2(0.22, 1.0), Vector2(0.14, 1.1), Vector2(0.1, 1.8), Vector2(0.12, 2.3), Vector2(0.18, 2.4), Vector2(0.12, 2.5),
	Vector2(0.1, 3.0), Vector2(0.16, 3.2), Vector2(0.42, 3.35), Vector2(0.44, 3.42), Vector2(0.28, 3.44), Vector2(0.24, 3.6), Vector2(0.0, 3.62)]
const TEA_BODY := [Vector2(0.0, 0.0), Vector2(0.62, 0.0), Vector2(0.68, 0.05), Vector2(0.66, 0.12), Vector2(0.8, 0.24), Vector2(0.98, 0.46), Vector2(1.1, 0.72)]
const TEA_BAND := [Vector2(1.1, 0.72), Vector2(1.16, 0.92), Vector2(1.16, 1.1)]
const TEA_SHOULDER := [Vector2(1.16, 1.1), Vector2(1.1, 1.3), Vector2(0.96, 1.5), Vector2(0.78, 1.64), Vector2(0.7, 1.68), Vector2(0.66, 1.66)]
const TEA_LID := [Vector2(0.72, 0.0), Vector2(0.74, 0.04), Vector2(0.66, 0.12), Vector2(0.48, 0.24), Vector2(0.26, 0.3), Vector2(0.16, 0.32)]
const TEA_KNOB := [Vector2(0.14, 0.0), Vector2(0.1, 0.08), Vector2(0.18, 0.18), Vector2(0.2, 0.3), Vector2(0.14, 0.4), Vector2(0.0, 0.44)]
const CUP_SAUCER := [Vector2(0.0, 0.0), Vector2(0.48, 0.0), Vector2(0.52, 0.05), Vector2(0.48, 0.09), Vector2(0.74, 0.13), Vector2(1.02, 0.2), Vector2(1.08, 0.24),
	Vector2(1.04, 0.27), Vector2(0.92, 0.24), Vector2(0.6, 0.17), Vector2(0.0, 0.16)]
const CUP_BODY := [Vector2(0.0, 0.0), Vector2(0.3, 0.0), Vector2(0.33, 0.06), Vector2(0.3, 0.12), Vector2(0.44, 0.2), Vector2(0.6, 0.42), Vector2(0.68, 0.62)]
const CUP_BAND := [Vector2(0.68, 0.62), Vector2(0.71, 0.74), Vector2(0.72, 0.8)]
const CUP_RIM := [Vector2(0.72, 0.8), Vector2(0.74, 0.92), Vector2(0.76, 0.98), Vector2(0.72, 0.99), Vector2(0.69, 0.93), Vector2(0.64, 0.7),
	Vector2(0.54, 0.44), Vector2(0.36, 0.26), Vector2(0.0, 0.22)]
const SUGAR_BODY := [Vector2(0.0, 0.0), Vector2(0.42, 0.0), Vector2(0.46, 0.05), Vector2(0.42, 0.1), Vector2(0.62, 0.24), Vector2(0.74, 0.44)]
const SUGAR_BAND := [Vector2(0.74, 0.44), Vector2(0.78, 0.58), Vector2(0.78, 0.68)]
const SUGAR_TOP := [Vector2(0.78, 0.68), Vector2(0.74, 0.82), Vector2(0.68, 0.86)]
const SUGAR_LID := [Vector2(0.72, 0.0), Vector2(0.73, 0.04), Vector2(0.6, 0.12), Vector2(0.34, 0.2), Vector2(0.16, 0.22),
	Vector2(0.12, 0.26), Vector2(0.18, 0.34), Vector2(0.16, 0.42), Vector2(0.0, 0.46)]
const ROSES_VASE := [Vector2(0.0, 0.0), Vector2(0.62, 0.0), Vector2(0.66, 0.08), Vector2(0.58, 0.16), Vector2(0.46, 0.28), Vector2(0.42, 0.42),
	Vector2(0.56, 0.7), Vector2(0.78, 1.1), Vector2(0.9, 1.6), Vector2(0.88, 2.0), Vector2(0.76, 2.4), Vector2(0.56, 2.72), Vector2(0.5, 2.86), Vector2(0.58, 2.96),
	Vector2(0.62, 3.02), Vector2(0.56, 3.04), Vector2(0.46, 2.92), Vector2(0.42, 2.7), Vector2(0.0, 2.6)]
const LAMP_BASE := [Vector2(0.0, 0.0), Vector2(0.78, 0.0), Vector2(0.84, 0.08), Vector2(0.8, 0.22), Vector2(0.98, 0.6), Vector2(1.08, 1.2), Vector2(1.1, 1.8),
	Vector2(1.04, 2.5), Vector2(0.9, 3.0), Vector2(0.6, 3.3), Vector2(0.48, 3.42), Vector2(0.0, 3.46)]
const LAMP_NECK := [Vector2(0.0, 0.0), Vector2(0.52, 0.0), Vector2(0.55, 0.08), Vector2(0.4, 0.2), Vector2(0.3, 0.3), Vector2(0.3, 0.75),
	Vector2(0.4, 0.85), Vector2(0.34, 1.0), Vector2(0.12, 1.06), Vector2(0.12, 1.6), Vector2(0.0, 1.62)]
const FRUIT_BOWL := [Vector2(0.0, 0.0), Vector2(0.62, 0.0), Vector2(0.66, 0.06), Vector2(0.5, 0.16), Vector2(0.3, 0.34), Vector2(0.28, 0.5),
	Vector2(0.5, 0.62), Vector2(0.95, 0.78), Vector2(1.3, 1.02), Vector2(1.46, 1.26), Vector2(1.5, 1.34), Vector2(1.44, 1.36), Vector2(1.36, 1.24), Vector2(1.18, 1.0),
	Vector2(0.8, 0.82), Vector2(0.0, 0.74)]
const JUG := [Vector2(0.0, 0.0), Vector2(0.56, 0.0), Vector2(0.66, 0.08), Vector2(0.78, 0.5), Vector2(0.8, 0.9), Vector2(0.7, 1.4), Vector2(0.48, 1.86),
	Vector2(0.42, 2.12), Vector2(0.5, 2.34), Vector2(0.56, 2.42), Vector2(0.52, 2.43), Vector2(0.45, 2.34), Vector2(0.36, 2.12), Vector2(0.42, 1.86), Vector2(0.64, 1.4),
	Vector2(0.73, 0.9), Vector2(0.71, 0.5), Vector2(0.6, 0.14), Vector2(0.0, 0.12)]
const TOOLS_FOOT := [Vector2(0.9, 0.0), Vector2(0.9, 0.08), Vector2(0.78, 0.16), Vector2(0.5, 0.3), Vector2(0.24, 0.38), Vector2(0.14, 0.42)]
const TOOLS_TOP := [Vector2(0.09, 0.0), Vector2(0.18, 0.08), Vector2(0.22, 0.2), Vector2(0.16, 0.32), Vector2(0.06, 0.4), Vector2(0.1, 0.5), Vector2(0.0, 0.62)]
const ARM_POST := [Vector2(0.0, 0.0), Vector2(0.9, 0.0), Vector2(0.9, 0.12), Vector2(0.55, 0.25), Vector2(0.42, 0.4), Vector2(0.42, 1.2), Vector2(0.55, 1.3), Vector2(0.55, 1.6), Vector2(0.0, 1.62)]
## a turned thing's outline as ToyLiving stands its colliders round it (_turned): [PackedVector2Array of (radius, height), ...],
## each lifted to where it is drawn on the thing, scaled as drawn
static func outline(what: String, s := 1.0) -> Array:
	var out: Array = []
	var add := func(pts: Array, y: float, k_: float) -> void:
		var p := PackedVector2Array()
		for q: Vector2 in pts: p.push_back(Vector2(q.x * k_, (q.y + y) * k_))
		out.push_back(p)
	match what:
		"candle":
			add.call(CANDLE_PROF, 0.0, CANDLE_S); add.call([Vector2(0.2, 3.6), Vector2(0.19, 4.6)], 0.0, CANDLE_S)
		"teapot":
			add.call(TEA_BODY, 0.0, 1.0); add.call(TEA_BAND, 0.0, 1.0); add.call(TEA_SHOULDER, 0.0, 1.0); add.call(TEA_LID, 1.62, 1.0); add.call(TEA_KNOB, 1.92, 1.0)
		"cup":
			add.call(CUP_SAUCER, 0.0, 1.0); add.call(CUP_BODY, 0.16, 1.0); add.call(CUP_BAND, 0.16, 1.0); add.call(CUP_RIM, 0.16, 1.0)
		"sugar":
			add.call(SUGAR_BODY, 0.0, 1.0); add.call(SUGAR_BAND, 0.0, 1.0); add.call(SUGAR_TOP, 0.0, 1.0); add.call(SUGAR_LID, 0.84, 1.0)
		"roses": add.call(ROSES_VASE, 0.0, 1.0)
		"lamp":
			add.call(LAMP_BASE, 0.0, s); add.call(LAMP_NECK, 3.38, s)
		"fruit": add.call(FRUIT_BOWL, 0.0, 1.0)
		"jug": add.call(JUG, 0.0, 1.0)
		"tools":
			add.call(TOOLS_FOOT, 0.0, 1.0); add.call([Vector2(0.11, 0.4), Vector2(0.09, 6.6)], 0.0, 1.0); add.call(TOOLS_TOP, 6.6, 1.0)
		"arm_post": add.call(ARM_POST, 0.0, 1.0)
		"vase": add.call(Array(vase_prof(1.3, 4.2)), 0.0, 1.0)
	return out

func candlestick(at: Vector3) -> void:
	if not live(): return
	var s := CANDLE_S
	var prof := PackedVector2Array(CANDLE_PROF)
	for i in prof.size(): prof[i] = prof[i] * s
	k("brass").lathe(at, prof, BRASS_C, 24)
	var ki := k("ivory")
	ki.cyl(at + Vector3(0, 3.6 * s, 0), 0.2 * s, 0.19 * s, 1.0 * s, IVORY_C, 16)
	for j in 3:   # (the wax run down its side)
		var a := 1.3 + 0.9 * j; var d := Vector3(cos(a), 0, sin(a))
		ki.ball(at + d * 0.19 * s + Vector3(0, (4.45 - 0.22 * j - 0.15 * _h(j, at.z)) * s, 0), Vector3(0.06, 0.2 + 0.1 * _h(j, 3.0), 0.06) * s, IVORY_C.darkened(0.04), 8, 5)
	k("lacquer").cyl(at + Vector3(0, 4.6 * s, 0), 0.016, 0.01, 0.14 * s, LACQUER_C, 4)
	flames.push_back(at + Vector3(0, 4.88 * s, 0))

## a photograph in its frame standing on its strut (LivingTex.PICS[2 + i]): on the mantel (0..2, facing the room: -x), on the
## console table (3, facing the piano: +z), on the piano (4, facing the room: -z); each frame its own
const PHOTO := [[2.8, 3.0, Vector3(-1, 0, 0), "chrome"], [2.4, 2.9, Vector3(-1, 0, 0), "brass"], [2.2, 2.6, Vector3(-1, 0, 0), "lacquer"],
	[1.6, 2.2, Vector3(0, 0, 1), "walnut"], [3.0, 2.5, Vector3(0, 0, -1), "brass"]]
const PHOTO_TILT := 0.1    # (how far back they lean, radians)
const PHOTO_BACK := 0.06   # (their backing boards' depth behind the frames' faces)
## photograph i's collider (ToyLiving), its foot's middle at 'at' (as photo()): its frame as it leans back, from the back of its
## backing board at its top to the face of its frame's moulding at its foot (not its strut); [lo, hi]
static func photo_box(at: Vector3, i: int) -> Array:
	var w: float = PHOTO[i][0]; var h: float = PHOTO[i][1]; var f: Vector3 = PHOTO[i][2]; var side := Vector3.UP.cross(f).normalized()
	var p0 := at + f * (0.5 - h * sin(PHOTO_TILT) - PHOTO_BACK - 0.006) + side * (w * 0.5)
	var p1 := at + f * 0.62 - side * (w * 0.5) + Vector3.UP * (h * cos(PHOTO_TILT) + 0.02)
	return [Vector3(minf(p0.x, p1.x), minf(p0.y, p1.y), minf(p0.z, p1.z)), Vector3(maxf(p0.x, p1.x), maxf(p0.y, p1.y), maxf(p0.z, p1.z))]
const PHOTO_FRAME := [Vector2(0.0, 0.0), Vector2(0.0, 0.1), Vector2(0.05, 0.16), Vector2(0.14, 0.18), Vector2(0.24, 0.15), Vector2(0.3, 0.1), Vector2(0.34, 0.05)]
func photo(at: Vector3, i: int) -> void:
	if not live(): return
	var w: float = PHOTO[i][0]; var h: float = PHOTO[i][1]; var f: Vector3 = PHOTO[i][2]; var fm: String = PHOTO[i][3]
	var side := Vector3.UP.cross(f).normalized(); var tilt := PHOTO_TILT
	var up := Vector3.UP * cos(tilt) - f * sin(tilt); var out := f * cos(tilt) + Vector3.UP * sin(tilt)
	var foot := at + f * 0.5
	var c0 := foot - side * (w * 0.5); var c1 := foot + side * (w * 0.5); var c2 := c1 + up * h; var c3 := c0 + up * h
	var col: Color = {"chrome": Color("c9ccd1"), "brass": BRASS_C, "lacquer": LACQUER_C.lightened(0.05), "walnut": WALNUT_C}[fm]
	_mitre_loop(fm, [c0, c1, c2, c3], out, PHOTO_FRAME, col)
	var p: Rect2 = LivingTex.PICS[2 + i]; var e := 0.32; var o := out * 0.04
	k("canvas").quad(c0 + side * e + up * e + o, c1 - side * e + up * e + o, c2 - side * e - up * e + o, c3 + side * e - up * e + o, out, Color(0.9, 0.9, 0.9),
		Vector2(p.position.x, p.end.y), Vector2(p.end.x, p.end.y), Vector2(p.end.x, p.position.y), Vector2(p.position.x, p.position.y))
	# its backing board, PHOTO_BACK deep behind the frame's face, a little in from its edge; the strut from it to the shelf
	_obox("walnut", (c0 + c2) * 0.5 - out * (PHOTO_BACK * 0.5 + 0.003), side, up, Vector3(w * 0.5 - 0.03, h * 0.5 - 0.03, PHOTO_BACK * 0.5 - 0.003), WALNUT_C.darkened(0.45))
	var sa := foot + up * (h * 0.55) - out * (PHOTO_BACK + 0.02); var sb := foot - f * 1.0
	_obox("walnut", (sa + sb) * 0.5, side, sb - sa, Vector3(0.16, (sb - sa).length() * 0.5, 0.03), WALNUT_C.darkened(0.4))

## a gilt frame's section (in from its outer edge, out from the wall): the paintings' and the mirror's
const GILT_F := [Vector2(0.0, 0.0), Vector2(0.0, 0.3), Vector2(0.12, 0.42), Vector2(0.3, 0.46), Vector2(0.42, 0.38), Vector2(0.52, 0.3), Vector2(0.62, 0.34),
	Vector2(0.72, 0.3), Vector2(0.84, 0.2), Vector2(0.9, 0.12), Vector2(1.0, 0.14), Vector2(1.04, 0.06)]
const CREST := [Vector2(-3.6, 0.0), Vector2(3.6, 0.0), Vector2(3.2, 0.35), Vector2(2.4, 0.55), Vector2(1.8, 0.95), Vector2(1.2, 1.1), Vector2(0.7, 1.55),
	Vector2(0.0, 1.85), Vector2(-0.7, 1.55), Vector2(-1.2, 1.1), Vector2(-1.8, 0.95), Vector2(-2.4, 0.55), Vector2(-3.2, 0.35)]
## the mirror over the mantel (at: on the breast's face, its foot's middle; w along the breast, h up): its gilt frame standing a
## hand off the stone, the crest over it, its glass (the living room's own "mirror": the room dim and warm in it)
func mirror_over(at: Vector3, w: float, h: float) -> void:
	if not live(): return
	var x := at.x - 0.3; var out := Vector3(-1, 0, 0)
	var c0 := Vector3(x, at.y, at.z - w * 0.5); var c1 := Vector3(x, at.y, at.z + w * 0.5); var c2 := Vector3(x, at.y + h, at.z + w * 0.5); var c3 := Vector3(x, at.y + h, at.z - w * 0.5)
	_mitre_loop("brass", [c0, c1, c2, c3], out, GILT_F, GILT_C)
	var e := 1.0
	k("mirror").quad(Vector3(x - 0.08, at.y + e, c0.z + e), Vector3(x - 0.08, at.y + e, c1.z - e), Vector3(x - 0.08, at.y + h - e, c1.z - e), Vector3(x - 0.08, at.y + h - e, c0.z + e), out, Color(1, 1, 1),
		Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	k("walnut").box(Vector3(x, at.y + 0.3, c0.z + 0.3), Vector3(at.x - 0.02, at.y + h - 0.3, c1.z - 0.3), WALNUT_C.darkened(0.5), 0, 0.0, Vector2.ZERO, 2)   # (its back, off the stone)
	xf = Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(x + 0.1, at.y + h - 0.25, at.z))
	k("brass").extrude(PackedVector2Array(CREST), 0.3, GILT_C)
	_un()
	_olathe("brass", Vector3(x - 0.2, at.y + h + 1.05, at.z), Vector3(-1, 0, 0), PackedVector2Array([Vector2(0.5, 0.0), Vector2(0.48, 0.08), Vector2(0.3, 0.16), Vector2(0.0, 0.2)]), GILT_C.lightened(0.06), 16)

## the fire irons on their brass stand by the hearth (ToyLiving's colliders: its foot 0.9 round, its post): the poker, the
## brush, the shovel and the tongs hanging from its four hooks, their brass handles
func fire_tools(at: Vector3) -> void:
	if not live(): return
	var kb := k("brass"); var B := BRASS_C
	kb.lathe(at, PackedVector2Array(TOOLS_FOOT), B.darkened(0.06), 24)
	kb.cyl(at + Vector3(0, 0.4, 0), 0.11, 0.09, 6.2, B, 12, false)
	kb.lathe(at + Vector3(0, 6.6, 0), PackedVector2Array(TOOLS_TOP), B, 16)
	for i in 4:
		var a := TAU * i / 4.0 + 0.4; var d := Vector3(cos(a), 0, sin(a))
		k("brass").tube(PackedVector3Array([at + Vector3(0, 6.5, 0), at + d * 0.5 + Vector3(0, 6.5, 0), at + d * 0.6 + Vector3(0, 6.68, 0)]), 0.04, B, 6, true)
		_tool(i, at + d * 0.5 + Vector3(0, 6.42, 0), d, at.y)
## one of the fire irons hanging from 'hang' (its handle's ring there), the way d out from its stand
func _tool(i: int, hang: Vector3, d: Vector3, floor_y: float) -> void:
	var B := BRASS_C; var I := IRON_C.darkened(0.3); var side := d.cross(Vector3.UP).normalized()
	_torus("brass", hang, side, 0.14, 0.03, B, 12)
	k("brass").lathe(hang - Vector3(0, 1.05, 0), PackedVector2Array([Vector2(0.06, 0.0), Vector2(0.1, 0.06), Vector2(0.09, 0.3), Vector2(0.12, 0.6), Vector2(0.1, 0.85), Vector2(0.06, 0.92)]), B, 12)
	var foot: float = floor_y + float([0.7, 1.45, 1.25, 0.55][i])
	var ki := k("iron"); ki.cyl(Vector3(hang.x, foot, hang.z), 0.05, 0.05, hang.y - 1.05 - foot, I, 8, false)
	var at := Vector3(hang.x, foot, hang.z)
	match i:
		0:   # the poker: its point, its spur
			ki.cyl(at - Vector3(0, 0.45, 0), 0.0, 0.05, 0.45, I, 8, false)
			k("iron").tube(PackedVector3Array([at + Vector3(0, 0.15, 0), at + Vector3(0, 0.05, 0) + d * 0.22, at - Vector3(0, 0.12, 0) + d * 0.3]), 0.035, I, 6, true)
		1:   # the brush: its bristles round its foot
			k("rope").cyl(at - Vector3(0, 1.1, 0), 0.26, 0.2, 1.1, Color("3a2a1c"), 12)
			k("brass").cyl(at - Vector3(0, 0.12, 0), 0.22, 0.22, 0.14, B, 12)
		2:   # the shovel: its scoop, its lips
			var p := at - Vector3(0, 0.9, 0) - d * 0.05
			_obox("iron", p, side, Vector3.UP, Vector3(0.38, 0.5, 0.025), I)
			for s: float in [-1.0, 1.0]: _obox("iron", p + side * s * 0.38 + d * 0.08, d, Vector3.UP, Vector3(0.09, 0.5, 0.02), I)
		3:   # the tongs: two arms, their claws
			for s: float in [-1.0, 1.0]:
				k("iron").tube(PackedVector3Array([at + Vector3(0, 0.1, 0), at + side * s * 0.12 - Vector3(0, 0.15, 0), at + side * s * 0.1 - Vector3(0, 0.3, 0)]), 0.04, I, 6, true)
				k("iron").box(at + side * s * 0.1 - Vector3(0.09, 0.32, 0.09), at + side * s * 0.1 + Vector3(0.09, -0.2, 0.09), I, 0, 0.03)

## the log basket by the hearth (ToyLiving's collider: 2.4 round at its foot to 2.8 at its rim, 3.6 high; the logs in it): its
## wicker, its plaited rim and foot, its rope handles, split logs standing in it
func log_basket(at: Vector3) -> void:
	if not live(): return
	var kw := k("wicker"); var WC := Color("b08a5a")
	kw.lathe(at, PackedVector2Array([Vector2(2.3, 0.0), Vector2(2.45, 0.3), Vector2(2.6, 1.6), Vector2(2.72, 3.3), Vector2(2.78, 3.56)]), WC, 32)
	kw.lathe(at, PackedVector2Array([Vector2(2.6, 3.56), Vector2(2.56, 3.3), Vector2(2.42, 1.6), Vector2(2.28, 0.45)]), WC.darkened(0.3), 32)
	kw.disc(at + Vector3(0, 0.45, 0), 2.28, WC.darkened(0.45), 32)
	for ring: Array in [[2.7, 3.6, 0.15], [2.4, 0.16, 0.12]]:
		var path := PackedVector3Array(); var rr: float = ring[0]
		for i in 49: var a := TAU * i / 48.0; path.push_back(at + Vector3(cos(a) * rr, ring[1], sin(a) * rr))
		k("wicker").tube(path, ring[2], WC.darkened(0.1), 8)
	for s: float in [-1.0, 1.0]:
		_rod("rope", [at + Vector3(s * 2.72, 3.1, -0.65), at + Vector3(s * 3.05, 3.75, -0.35), at + Vector3(s * 3.1, 3.9, 0.3), at + Vector3(s * 2.72, 3.1, 0.65)], 0.09, Color("c9b48a"), 8)
	for i in 6:
		var a := TAU * i / 5.0 + 0.3; var rr := 1.15 if i < 5 else 0.0
		var p := at + Vector3(cos(a) * rr, 0.5, sin(a) * rr); var q := p + Vector3(cos(a) * 0.35 * rr, 3.95 + 0.25 * _h(i, 2.0), sin(a) * 0.35 * rr)
		_log(p, q, 0.48 + 0.12 * _h(i, 1.0), 10 + i)

# ---------------- west: the windows' sill and seat, the radiator, the cacti, the monstera, the armchair, the lamps, the gramophone ----------------
## (a list of Vector2 scaled, as a PackedVector2Array)
static func _sc(pts: Array, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in pts: out.push_back(q * s)
	return out
## (an outline turned to run anticlockwise, y up: its area positive)
static func _ccw(p: PackedVector2Array) -> PackedVector2Array:
	var a := 0.0
	for i in p.size(): a += p[i].x * p[(i + 1) % p.size()].y - p[(i + 1) % p.size()].x * p[i].y
	if a >= 0.0: return p
	var r := PackedVector2Array()
	for i in range(p.size() - 1, -1, -1): r.push_back(p[i])
	return r
## a spine (a thin blade seen from either side) from p along d, l long
static func _spine(kt: RoomKit, p: Vector3, d: Vector3, l: float, w: float, col: Color) -> void:
	var sd := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized() * w; var n := d.cross(sd).normalized()
	kt.tri(p - sd, p + sd, p + d * l, n, col); kt.tri(p - sd, p + sd, p + d * l, -n, col)

## the first window's deep sill (its slab ToyLiving's, y - 0.8 .. y, its horns 1.45 past the reveal either side under the
## casing's legs): a painted board with a rounded nose drawn a hair proud, its apron on the wall under it with a bead, three
## scrolled brackets with their volutes
const SILL_BRACKET := [Vector2(0.0, -2.2), Vector2(0.32, -2.2), Vector2(0.46, -2.02), Vector2(0.62, -1.72), Vector2(0.92, -1.36), Vector2(1.36, -1.04),
	Vector2(1.86, -0.8), Vector2(2.22, -0.56), Vector2(2.38, -0.3), Vector2(2.42, 0.0), Vector2(0.0, 0.0)]
func window_sill(x0: float, z0: float, x1: float, z1: float, y: float) -> void:
	if not live(): return
	var kp := k("paint"); var za := z0 - 1.45; var zb := z1 + 1.45; var r := 0.4; var top := y + 0.02
	kp.box(Vector3(x0, top - 0.8, za), Vector3(x1 - r, top, zb), TRIM_C, 2, 0.0, Vector2.ZERO, 1)
	kp.tube(PackedVector3Array([Vector3(x1 - r, top - r, za), Vector3(x1 - r, top - r, zb)]), r, TRIM_C, 16, true)
	kp.box(Vector3(x0, top - 2.0, z0 - 0.9), Vector3(x0 + 0.28, top - 0.8, z1 + 0.9), TRIM_C.darkened(0.05), 0, 0.08)
	kp.tube(PackedVector3Array([Vector3(x0 + 0.3, top - 1.88, z0 - 0.9), Vector3(x0 + 0.3, top - 1.88, z1 + 0.9)]), 0.06, TRIM_C.darkened(0.08), 8, true)
	for zc: float in [z0 + 2.6, (z0 + z1) * 0.5, z1 - 2.6]:
		xf = Transform3D(Basis.IDENTITY, Vector3(x0, top - 0.8, zc - 0.22))
		k("paint").extrude(PackedVector2Array(SILL_BRACKET), 0.44, TRIM_C.darkened(0.04))
		_un()
		_olathe("paint", Vector3(x0 + 0.42, top - 2.65, zc - 0.26), Vector3(0, 0, 1), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.3, 0.0), Vector2(0.3, 0.52), Vector2(0.0, 0.52)]), TRIM_C.darkened(0.07), 16)

## the cast-iron radiator under the first window (its box ToyLiving's: hot): sections of three columns each, joined at their
## hubs top and bottom, sage paint; its feet, its brackets to the wall, its valve on its pipe up out of the floor (a brass
## body, a black wheel), its bleed screw
func radiator(x0: float, z0: float, x1: float, z1: float, y0: float, y1: float) -> void:
	if not live(): return
	var kr := k("satin"); var sc := Color("8c9283"); var n := 32; var pitch := (z1 - z0) / n; var xm := (x0 + x1) * 0.5
	for i in n:
		var zc := z0 + (i + 0.5) * pitch; var hz := pitch * 0.5 - 0.04; var c := sc.darkened(0.03 * float(i % 3))
		kr.box(Vector3(x0 + 0.3, y1 - 0.72, zc - hz), Vector3(x1 - 0.3, y1, zc + hz), c, 0, 0.16)
		kr.box(Vector3(x0 + 0.3, y0, zc - hz), Vector3(x1 - 0.3, y0 + 0.72, zc + hz), c.darkened(0.08), 0, 0.16)
		for cx: float in [x0 + 0.7, xm, x1 - 0.7]: kr.cyl(Vector3(cx, y0 + 0.6, zc), 0.21, 0.21, y1 - y0 - 1.2, c, 10, false)
	for x: float in [x0 + 0.6, x1 - 0.6]:
		for z: float in [z0 + 1.25, z1 - 1.25]:
			kr.cyl(Vector3(x, 0.1, z), 0.2, 0.25, y0 - 0.05, sc.darkened(0.15), 12, false)
			kr.cyl(Vector3(x, 0.0, z), 0.32, 0.3, 0.12, sc.darkened(0.22), 12, true)
	for z: float in [z0 + 5.0, z1 - 5.0]: k("iron").box(Vector3(-HALF, y1 - 1.1, z - 0.14), Vector3(x0 + 0.4, y1 - 0.86, z + 0.14), IRON_C, 0, 0.04)
	var vz := z1 + 0.55
	_rod("satin", [Vector3(xm, -0.2, vz), Vector3(xm, y0 + 0.05, vz), Vector3(xm, y0 + 0.36, vz - 0.3), Vector3(xm, y0 + 0.36, z1 - 0.4)], 0.13, sc.darkened(0.1), 10)
	k("brass").lathe(Vector3(xm, 0.3, vz), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.2, 0.0), Vector2(0.25, 0.1), Vector2(0.25, 0.52), Vector2(0.2, 0.62), Vector2(0.0, 0.63)]), BRASS_C, 16)
	_olathe("brass", Vector3(xm + 0.22, 0.6, vz), Vector3.RIGHT, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.06, 0.0), Vector2(0.06, 0.32), Vector2(0.0, 0.33)]), BRASS_C, 10)
	var wc := Vector3(xm + 0.5, 0.6, vz)
	_torus("plastic", wc, Vector3.RIGHT, 0.24, 0.05, Color("1c1a18"), 16)
	for q in 4:
		var a := TAU * q / 4.0 + 0.4; _rod("plastic", [wc, wc + Vector3(0, cos(a), sin(a)) * 0.22], 0.03, Color("1c1a18"), 6)
	_olathe("brass", Vector3(xm, y1 - 0.36, z0 + 0.04), Vector3(0, 0, -1), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.1, 0.0), Vector2(0.1, 0.12), Vector2(0.06, 0.15), Vector2(0.06, 0.24), Vector2(0.0, 0.25)]), BRASS_C, 10)

## a pot turned round 'at' (r0 at its foot, r1 under its rolled rim, h high) and the soil in it: the soil's height back
func _pot(at: Vector3, m: String, col: Color, r0: float, r1: float, h: float, n := 20) -> float:
	var s := h - maxf(0.18 * h, 0.2)
	k(m).lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r0 - 0.06, 0.0), Vector2(r0, 0.06), Vector2(r1 - 0.05, h * 0.88 - 0.1), Vector2(r1 + 0.03, h * 0.9 - 0.08),
		Vector2(r1 + 0.04, h - 0.02), Vector2(r1 - 0.02, h), Vector2(r1 - 0.1, h), Vector2(r1 - 0.13, s)]), col, n)
	k("soil").disc(at + Vector3(0, s, 0), r1 - 0.13, Color(0.42, 0.33, 0.25), n)
	return s
## a cactus's ribbed limb along a path (its radius at each point; 0 closes it), its ribs standing out 'deep' of it; its areoles
## along its ribs' crests (every other point, each rib in turn) with three spines each, c their colour
func _limb(path: PackedVector3Array, radii: Array, ribs: int, deep: float, col: Color, up: Vector3, spine_l: float, spine_c: Color) -> void:
	var n := ribs * 4; var fr := RoomKit.frames(path, up); var rows := []; var m := path.size()
	for q in m:
		var F: Array = fr[q]; var rr: float = radii[q]; var row := PackedVector3Array()
		for j in n:
			var a := TAU * j / n; var r2 := rr * (1.0 + deep * cos(ribs * a))
			row.push_back(path[q] + (F[1] as Vector3) * cos(a) * r2 + (F[2] as Vector3) * sin(a) * r2)
		rows.push_back(row)
	k("leaf").grid(rows, func(r: int, c: int) -> Color:
		var rib := 0.5 + 0.5 * cos(ribs * TAU * c / n)
		return col.darkened(0.26 * (1.0 - rib) + 0.12 * (1.0 - float(r) / (m - 1))).lightened(0.05 * rib), [], false, true)
	if spine_l <= 0.0: return
	var ka := k("cloth", true); var ks := k("paper", true)
	for q in range(1, m - 1):
		var F: Array = fr[q]; var rr: float = radii[q]
		if rr < 0.05: continue
		for kk in ribs:
			if (q + kk) % 2 != 0: continue
			var a := TAU * kk / ribs; var o := ((F[1] as Vector3) * cos(a) + (F[2] as Vector3) * sin(a)).normalized()
			var p := path[q] + o * (rr * (1.0 + deep) + 0.015)
			ka.ball(p, Vector3(0.035, 0.035, 0.035), Color("eee4cc"), 4, 2)
			for s in 3:
				var t := (F[0] as Vector3) * (s - 1) * 0.55 + o.cross(F[0] as Vector3) * (0.3 * _h(q * 7 + kk, s) - 0.15)
				_spine(ks, p, (o + t).normalized(), spine_l * (0.7 + 0.5 * _h(kk, q + s)), 0.012, spine_c)

## a cactus in its pot on the sill (its collider ToyLiving's tiers, 0.75 round at its foot to 0.95 at 1.6): 0 a columnar one with
## two arms, 1 a golden barrel with its woolly crown and flowers, 2 a prickly pear's pads one on another with their buds
func cactus(at: Vector3, i: int) -> void:
	if not live(): return
	var pots := [["terracotta", Color("b8643f")], ["ceramic", Color("2e5f5a")], ["ceramic", Color("d2c6b0")]]
	var pc: Array = pots[i]; var sy := _pot(at, pc[0], pc[1], 0.75, 0.95, 1.6)
	var c := at + Vector3(0, sy - 0.04, 0)
	for g in 16:   # (its top dressing of pale grit)
		var a := _h(g, i) * TAU; var d := 0.22 + 0.56 * _h(g + 3, i)
		k("stone").ball(c + Vector3(cos(a) * d, 0.05, sin(a) * d), Vector3(0.07, 0.05, 0.07) * (0.8 + 0.5 * _h(g, 9.0)), Color("cfc6b4").darkened(0.15 * _h(g, 5.0)), 5, 3)
	match i:
		0:
			var p := PackedVector3Array(); var rs := []
			for q in 11: p.push_back(c + Vector3(0, q * 0.42, 0)); rs.push_back(0.42 - 0.02 * float(q) / 10.0)
			for e: Vector2 in [Vector2(4.45, 0.34), Vector2(4.58, 0.22), Vector2(4.64, 0.0)]: p.push_back(c + Vector3(0, e.x, 0)); rs.push_back(e.y)
			_limb(p, rs, 10, 0.09, Color("4f7d45"), Vector3(1, 0, 0), 0.24, Color("efe3c4"))
			for arm: Array in [[2.0, 1.0, 0.9, 1.3], [2.7, -1.0, 0.75, 0.9]]:
				var y0: float = arm[0]; var s: float = arm[1]; var out: float = arm[2]; var rise: float = arm[3]
				var ap := PackedVector3Array([c + Vector3(0, y0, s * 0.1), c + Vector3(0, y0 + 0.05, s * 0.45), c + Vector3(0, y0 + 0.22, s * out * 0.85), c + Vector3(0, y0 + 0.55, s * out),
					c + Vector3(0, y0 + 0.55 + rise * 0.5, s * out), c + Vector3(0, y0 + 0.55 + rise, s * out), c + Vector3(0, y0 + 0.72 + rise, s * out), c + Vector3(0, y0 + 0.8 + rise, s * out)])
				_limb(ap, [0.25, 0.26, 0.26, 0.25, 0.25, 0.24, 0.17, 0.0], 8, 0.09, Color("57864a"), Vector3(1, 0, 0), 0.2, Color("efe3c4"))
		1:
			var p := PackedVector3Array(); var rs := []
			for e: Vector2 in [Vector2(0.0, 0.5), Vector2(0.12, 0.66), Vector2(0.35, 0.76), Vector2(0.6, 0.78), Vector2(0.85, 0.72), Vector2(1.05, 0.58), Vector2(1.2, 0.36), Vector2(1.28, 0.14), Vector2(1.3, 0.0)]:
				p.push_back(c + Vector3(0, e.x, 0)); rs.push_back(e.y)
			_limb(p, rs, 16, 0.07, Color("4b7a3c"), Vector3(1, 0, 0), 0.3, Color("e8c25a"))
			k("cloth").ball(c + Vector3(0, 1.26, 0), Vector3(0.3, 0.1, 0.3), Color("d9c48c"), 12, 5)
			for f in 3:
				var a := TAU * f / 3.0 + 0.4; var fp := c + Vector3(cos(a) * 0.2, 1.3, sin(a) * 0.2)
				k("cloth").lathe(fp, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.06, 0.02), Vector2(0.14, 0.12), Vector2(0.17, 0.2), Vector2(0.08, 0.16), Vector2(0.0, 0.14)]), Color("e8c33c"), 10)
		2:
			var B0 := Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)); var c1 := c + Vector3(0, 0.62, 0)
			var pads := [[c1, B0, 0.46, 0.66, 0.11, Color("5a8a3c")]]
			for pp: Array in [[Vector2(-0.2, 0.52), 0.5, 0.36, 0.5], [Vector2(0.22, 0.5), -0.55, 0.32, 0.46]]:
				var o: Vector2 = pp[0]; var B := Basis(Vector3(1, 0, 0), float(pp[1])) * B0; var foot: Vector3 = c1 + B0 * Vector3(o.x, o.y, 0.0)
				pads.push_back([foot + B * Vector3(0, float(pp[3]) * 0.9, 0), B, pp[2], pp[3], 0.1, Color("62914a")])
			var P2: Array = pads[1]; var B2: Basis = P2[1]; var B4 := Basis(Vector3(1, 0, 0), 0.3) * B2
			pads.push_back([(P2[0] as Vector3) + B2 * Vector3(0.05, float(P2[3]) * 0.92, 0) + B4 * Vector3(0, 0.22, 0), B4, 0.15, 0.24, 0.07, Color("86a84e")])
			for pd: Array in pads:
				var w: float = pd[2]; var h: float = pd[3]; var t: float = pd[4]
				xf = Transform3D(pd[1], pd[0]); k("leaf").ball(Vector3.ZERO, Vector3(w, h, t), pd[5], 18, 10); var ka := k("cloth", true)
				for yy in range(-4, 5):
					for xx in range(-3, 4):
						var lx := (xx + (0.5 if yy % 2 != 0 else 0.0)) * w * 0.3; var ly := yy * h * 0.21
						var e := (lx / w) * (lx / w) + (ly / h) * (ly / h)
						if e > 0.78: continue
						var lz := t * sqrt(1.0 - e) + 0.005
						for sd: float in [-1.0, 1.0]: ka.ball(Vector3(lx, ly, sd * lz), Vector3(0.03, 0.03, 0.02), Color("e6d9b8"), 4, 2)
				_un()
			for f in 3:
				var fp: Vector3 = (P2[0] as Vector3) + B2 * Vector3((f - 1) * 0.2, float(P2[3]) * 0.94, 0.0)
				k("cloth").ball(fp + Vector3(0, 0.08, 0), Vector3(0.08, 0.12, 0.08), Color("b8405a"), 10, 6)

## the second window's seat (its box ToyLiving's to y, its cushion's to 'top'): built in under the window and panelled as the walls
## are (teal, raised panels) on its front and its ends, its corner stiles, its plinth, a frieze under its oak lid with its rounded
## nose; its indigo velvet cushion, piped, buttoned along its length
func window_seat(x0: float, z0: float, x1: float, z1: float, y: float, top: float) -> void:
	if not live(): return
	var fx := x1 - 0.45; var kw := k("wainscot"); var lid := y - 0.6; var tc := TEAL_C.darkened(0.12)
	_panels(Vector3(fx, 0, z1), Vector3(fx, 0, z0), Vector3(1, 0, 0))
	for e: Vector2 in [Vector2(z0 + 0.3, -1.0), Vector2(z1 - 0.3, 1.0)]: _panels(Vector3(x0 + 0.3, 0, e.x), Vector3(fx, 0, e.x), Vector3(0, 0, e.y))
	kw = k("wainscot")
	kw.box(Vector3(fx, 0.0, z0), Vector3(x1 - 0.05, SKIRT_H, z1), tc, 0, 0.1)
	for e: Vector2 in [Vector2(z0, z0 + 0.32), Vector2(z1 - 0.32, z1)]: kw.box(Vector3(x0 + 0.3, 0.0, e.x), Vector3(fx, SKIRT_H, e.y), tc, 0, 0.06)
	for e: Vector2 in [Vector2(z0, z0 + 0.5), Vector2(z1 - 0.5, z1)]: kw.box(Vector3(fx, SKIRT_H, e.x), Vector3(x1 - 0.12, lid, e.y), TEAL_C, 0, 0.08)
	kw.box(Vector3(fx, DADO_Y - 0.9, z0 + 0.5), Vector3(x1 - 0.1, lid, z1 - 0.5), TEAL_C.lightened(0.04), 0, 0.06)
	var ko := k("walnut")
	ko.box(Vector3(x0, lid, z0), Vector3(x1 - 0.31, y + 0.02, z1), OAK_C, 2, 0.0, Vector2.ZERO, 1)
	ko.tube(PackedVector3Array([Vector3(x1 - 0.31, lid + 0.31, z0), Vector3(x1 - 0.31, lid + 0.31, z1)]), 0.31, OAK_C.darkened(0.04), 16, true)
	var lo := Vector3(x0 + 0.4, y, z0 + 2.0); var hi := Vector3(x1, top, z1 - 2.0); var kv := k("velvet")
	kv.cushion(lo, hi, INDIGO_C, 0.16, 0.32, 0.08, 12)
	var e2 := 0.1; var py := top - 0.16
	kv.tube(PackedVector3Array([Vector3(lo.x + e2, py, lo.z + e2), Vector3(hi.x - e2, py, lo.z + e2), Vector3(hi.x - e2, py, hi.z - e2), Vector3(lo.x + e2, py, hi.z - e2), Vector3(lo.x + e2, py, lo.z + e2)]), 0.07, INDIGO_C.darkened(0.25), 6)
	for q in 8:
		for row: float in [0.32, 0.68]:
			kv.ball(Vector3(lerpf(lo.x, hi.x, row), top - 0.05, lerpf(lo.z, hi.z, (q + 0.5) / 8.0)), Vector3(0.12, 0.05, 0.12), INDIGO_C.darkened(0.35), 8, 4)

## the monstera in its pot by the windows (the pot ToyLiving's tiers): its glazed pot, its soil, its moss pole; its stems up out of
## the soil and leaning out round it, each to a leaf split as a grown one's is (its lobes between its splits, each with its vein,
## its heart at its foot); two young leaves still rolled; aerial roots down into the pot
func monstera(at: Vector3, r: float, pot_h: float) -> void:
	if not live(): return
	var sy := _pot(at, "ceramic", Color("a65a3a"), r * 0.78, r, pot_h, 28); var c := at + Vector3(0, sy, 0)
	k("bark").cyl(c + Vector3(0.3, -0.2, 0.2), 0.34, 0.3, 10.5, Color("6b5138"), 12, true)
	for g in 26:   # (moss and bark chips on its soil)
		var a := _h(g, 2.0) * TAU; var d := 0.6 + (r - 1.0) * _h(g + 1, 2.0)
		k("bark").ball(c + Vector3(cos(a) * d, 0.04, sin(a) * d), Vector3(0.28, 0.07, 0.2) * (0.7 + 0.6 * _h(g, 4.0)), Color("6a4b33").darkened(0.2 * _h(g, 3.0)), 6, 3)
	var golden := 2.39996
	for i in 11:
		var a := i * golden + 0.6; var d := Vector3(cos(a), 0.0, sin(a)); var f := float(i) / 10.0
		var base := c + d * (0.3 + 0.35 * _h(i, 1.0))
		var reach := lerpf(4.4, 2.6, f) + 0.8 * _h(i, 2.0); var hy := at.y + lerpf(9.0, 14.6, f) + 0.8 * _h(i, 3.0)
		var joint := Vector3(c.x, hy, c.z) + d * reach
		var fd := (d + Vector3(0, -0.28 - 0.25 * (1.0 - f) + 0.2 * _h(i, 5.0), 0)).normalized()
		_rod("frond", [base, base + Vector3(0, 2.6, 0) + d * 0.4, joint - fd * 1.0 + Vector3(0, 0.9, 0), joint], 0.12, Color("4d7a3a"), 5)
		var sd := fd.cross(Vector3.UP).normalized(); var nd := sd.cross(fd).normalized()
		_leaf(joint, fd, sd, nd, lerpf(5.2, 4.0, f) + 0.6 * _h(i, 7.0), 6, LEAF_C.darkened(0.12 * _h(i, 8.0)))
		if i % 4 == 1:   # (an aerial root down from its stem into the pot)
			var rp := base.lerp(joint, 0.45) + Vector3(0, -0.3, 0)
			_rod("bark", [rp, rp + Vector3(0, -1.4, 0) + d * 0.4, Vector3(rp.x, sy + at.y + 0.05, rp.z) + d * 0.2], 0.06, Color("7a5a3a"), 6)
	for q in 2:
		var a := q * 2.8 + 1.1; var dd := Vector3(cos(a) * 0.35, 1.0, sin(a) * 0.35).normalized(); var p := c + Vector3(cos(a) * 0.5, 7.2 + q * 1.6, sin(a) * 0.5)
		_rod("frond", [c + Vector3(cos(a) * 0.4, 0.0, sin(a) * 0.4), p - dd * 2.0, p], 0.1, Color("5d8a45"), 8)
		_olathe("frond", p, dd, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.13, 0.3), Vector2(0.17, 1.0), Vector2(0.11, 1.7), Vector2(0.0, 2.1)]), Color("8db55a"), 10)
## a monstera's leaf from its joint at p along fd (its face up nd, its side sd), L long: K lobes a side between its splits (whole
## near its midrib, the splits opening toward its edge; the lobes near its foot swept back round its heart, those near its tip
## forward), each lobe's vein lighter down its middle; its midrib; both its faces
func _leaf(p: Vector3, fd: Vector3, sd: Vector3, nd: Vector3, L: float, K: int, col: Color) -> void:
	var kl := k("frond"); var W := L * 0.42
	var pos := func(t: float, q: float, side: float) -> Vector3:
		var dd: float = q * W * pow(sin(PI * clampf(0.1 + 0.9 * t, 0.0, 1.0)), 0.55); var along := t * L
		return p + fd * along + sd * side * dd + nd * (0.12 * dd - 0.05 * along * along / L + 0.06 * sin(along * 1.7 + side))
	for side: float in [-1.0, 1.0]:
		for kk in K:
			var t0 := 0.03 + 0.92 * kk / K; var t1 := 0.03 + 0.92 * (kk + 1) / K; var sw := lerpf(-0.14, 0.16, float(kk) / (K - 1))
			var rows := []
			for q: float in [0.0, 0.3, 0.55, 0.78, 1.0]:
				var g := 0.024 * smoothstep(0.3, 1.0, q); var ta := t0 + sw * q + (g if kk > 0 else 0.0); var tb := t1 + sw * q - (g if kk < K - 1 else 0.0)
				rows.push_back(PackedVector3Array([pos.call(ta, q, side), pos.call((ta + tb) * 0.5, q, side), pos.call(tb, q, side)]))
			kl.grid(rows, func(r: int, cc: int) -> Color: return col.lightened(0.16 if cc == 1 else 0.0).darkened(0.1 * float(r) / 4.0), [], true)
	var mid := []
	for q in 6: mid.push_back((pos.call(q / 5.0 * 0.96, 0.0, 1.0) as Vector3) + nd * 0.03)
	_rod("frond", mid, 0.06, col.lightened(0.25), 6)

## the mustard velvet armchair (its boxes ToyLiving's): its back's section run across it (rounded over its top) and its face
## tufted (each button sunk in its dimple), its rolled arms (their scrolled fronts proud and piped), its seat's base and its plump
## cushion, piped; a welt round its foot; its tapered walnut legs in brass cups
const ARM := [Vector2(0.3, 0.0), Vector2(2.5, 0.0), Vector2(2.5, 6.4), Vector2(2.45, 8.9), Vector2(2.25, 9.45), Vector2(1.8, 9.7), Vector2(1.2, 9.7),
	Vector2(0.6, 9.5), Vector2(0.15, 9.05), Vector2(0.0, 8.4), Vector2(0.05, 7.8), Vector2(0.3, 7.45), Vector2(0.42, 7.2), Vector2(0.32, 6.2)]
func armchair(x0: float, z0: float, x1: float, z1: float, legs: float, seat: float, arm: float, back: float) -> void:
	if not live(): return
	var col := MUSTARD_C; var ax := x0 + 2.5; var kv := k("velvet"); var y0 := legs + 0.05
	var arm_s := PackedVector2Array()   # (its section, y from its foot: the arm's top at 'arm')
	for q: Vector2 in ARM: arm_s.push_back(Vector2(q.x, q.y * (arm - y0) / 9.7))
	for s: Array in [[z0, Vector3(0, 0, 1)], [z1, Vector3(0, 0, -1)]]:
		var z: float = s[0]; var o: Vector3 = s[1]; var closed := Array(arm_s); closed.push_back(arm_s[0])
		_run("velvet", Vector3(ax - 0.1, 0, z), Vector3(x1 - 0.16, 0, z), o, closed, col, y0)
		_lcap("velvet", Vector3(x1 - 0.16, 0, z), o, Vector3(1, 0, 0), Array(arm_s), col.darkened(0.06), y0)
		var ins: Array = Geometry2D.offset_polygon(arm_s, -0.16)
		if ins.is_empty(): continue
		var inset := _ccw(ins[0]); var ic := Array(inset); ic.push_back(inset[0])
		_run("velvet", Vector3(x1 - 0.17, 0, z), Vector3(x1 - 0.04, 0, z), o, ic, col.lightened(0.03), y0)
		_lcap("velvet", Vector3(x1 - 0.04, 0, z), o, Vector3(1, 0, 0), Array(inset), col.lightened(0.04), y0)
		var pipe := PackedVector3Array()
		for q: Vector2 in ic: pipe.push_back(Vector3(x1 - 0.04, y0 + q.y, z + o.z * q.x))
		kv.tube(pipe, 0.055, col.darkened(0.2), 6)
	# its back: its section run across it but for its face, the face a grid tufted
	var fy0 := seat + 0.2; var fy1 := back - 0.8
	var shape := [Vector2(1.75, fy1), Vector2(1.4, back - 0.25), Vector2(0.9, back), Vector2(0.4, back - 0.1), Vector2(0.08, back - 0.5), Vector2(0.0, back - 1.2),
		Vector2(0.0, y0), Vector2(2.5, y0), Vector2(2.5, seat - 1.0), Vector2(2.3, fy0)]
	_run("velvet", Vector3(x0, 0, z0), Vector3(x0, 0, z1), Vector3(1, 0, 0), shape, col.darkened(0.04))
	for e: Array in [[z0, -1.0], [z1, 1.0]]: _lcap("velvet", Vector3(x0, 0, e[0]), Vector3(1, 0, 0), Vector3(0, 0, e[1]), shape, col.darkened(0.08))
	var zc := (z0 + z1) * 0.5; var buttons := []
	for row in 3:
		var by := lerpf(fy0, fy1, 0.22 + 0.28 * row); var nb := 5 if row % 2 == 0 else 4
		for j in nb: buttons.push_back(Vector2(by, zc + (j - (nb - 1) * 0.5) * 2.4))
	var face := func(y: float, z: float) -> float:
		var t := clampf((y - fy0) / (fy1 - fy0), 0.0, 1.0); var fz := smoothstep(z0, z0 + 1.5, z) * smoothstep(z1, z1 - 1.5, z)
		var dim := 0.0
		for b: Vector2 in buttons: dim += 0.2 * exp(-((y - b.x) * (y - b.x) + (z - b.y) * (z - b.y)) / 0.35)
		return 2.3 - 0.55 * t + 0.28 * sin(PI * t) * fz - dim * fz
	var rows := []; var NY := 18; var NZ := 44
	for j in NY + 1:
		var y := lerpf(fy0, fy1, float(j) / NY); var row := PackedVector3Array()
		for q in NZ + 1: var z := lerpf(z0, z1, float(q) / NZ); row.push_back(Vector3(x0 + face.call(y, z), y, z))
		rows.push_back(row)
	kv.grid(rows, func(r: int, q: int) -> Color:
		var y := lerpf(fy0, fy1, float(r) / NY); var z := lerpf(z0, z1, float(q) / NZ); var dim := 0.0
		for b: Vector2 in buttons: dim += exp(-((y - b.x) * (y - b.x) + (z - b.y) * (z - b.y)) / 0.35)
		return col.darkened(0.28 * minf(dim, 1.0)))
	for b: Vector2 in buttons: kv.ball(Vector3(x0 + face.call(b.x, b.y) + 0.02, b.x, b.y), Vector3(0.08, 0.15, 0.15), col.darkened(0.38), 8, 5)
	# its seat
	kv.box(Vector3(ax - 0.1, y0, z0 + 2.4), Vector3(x1 - 0.08, seat - 1.5, z1 - 2.4), col.darkened(0.08), 0, 0.2)
	var lo := Vector3(ax + 0.05, seat - 1.6, z0 + 2.52); var hi := Vector3(x1 - 0.02, seat + 0.05, z1 - 2.52)
	kv.cushion(lo, hi, col, 0.18, 0.4, 0.12, 12)
	var e := 0.14; var py := seat - 0.3
	kv.tube(PackedVector3Array([Vector3(lo.x + e, py, lo.z + e), Vector3(hi.x - e, py, lo.z + e), Vector3(hi.x - e, py, hi.z - e), Vector3(lo.x + e, py, hi.z - e), Vector3(lo.x + e, py, lo.z + e)]), 0.07, col.darkened(0.2), 6)
	kv.tube(PackedVector3Array([Vector3(x0 + 0.06, y0 + 0.1, z0 + 0.32), Vector3(x1 - 0.12, y0 + 0.1, z0 + 0.32), Vector3(x1 - 0.12, y0 + 0.1, z1 - 0.32), Vector3(x0 + 0.06, y0 + 0.1, z1 - 0.32), Vector3(x0 + 0.06, y0 + 0.1, z0 + 0.32)]), 0.1, col.darkened(0.22), 6)
	for p: Vector2 in [Vector2(x0 + 1.0, z0 + 1.0), Vector2(x1 - 1.0, z0 + 1.0), Vector2(x0 + 1.0, z1 - 1.0), Vector2(x1 - 1.0, z1 - 1.0)]:
		k("walnut").cyl(Vector3(p.x, 0.18, p.y), 0.3, 0.42, legs - 0.1, WALNUT_C, 16, false)
		k("brass").cyl(Vector3(p.x, 0.0, p.y), 0.31, 0.31, 0.2, BRASS_C, 16, true)

## the knitted throw folded up the armchair's back (ToyLiving's steps under it: n of them from x0 back to x1, y0 to y1, 5 wide
## about z): its folds over each step, soft at their noses, its edges drooping over their sides; over the back's top and down
## behind it, its fringe
func throw_folds(x0: float, x1: float, z: float, n: int, y0: float, y1: float) -> void:
	if not live(): return
	var run := (x0 - x1) / n; var rise := (y1 - y0) / n; var hw := 2.5; var prof := []
	prof.push_back(Vector2(x0 + 0.45, y0 + 0.02))
	for i in n:
		var xa := x0 - i * run; var yt := y0 + (i + 1) * rise
		prof.push_back(Vector2(xa + 0.05, yt - 0.16)); prof.push_back(Vector2(xa - 0.07, yt + 0.04)); prof.push_back(Vector2(xa - run + 0.07, yt + 0.05))
	for q: Vector2 in [Vector2(x1 - 0.6, y1 + 0.08), Vector2(x1 - 1.5, y1 + 0.1), Vector2(x1 - 2.2, y1 - 0.15), Vector2(x1 - 2.52, y1 - 0.8), Vector2(x1 - 2.56, y1 - 2.4), Vector2(x1 - 2.55, y1 - 4.2)]:
		prof.push_back(q)
	var rows := []; var NZ := 10
	for pi in prof.size():
		var q: Vector2 = prof[pi]; var row := PackedVector3Array()
		for j in NZ + 1:
			var u := float(j) / NZ; var zz := z - hw - 0.05 + u * (2.0 * hw + 0.1); var edge := pow(absf(u - 0.5) * 2.0, 6.0)
			row.push_back(Vector3(q.x, q.y - 0.3 * edge + 0.03 * sin(pi * 1.3 + u * 9.0), zz))
		row = _fold_sides(row, q.x >= x1 - 0.02, y0)
		rows.push_back(row)
	var tc := Color("c4b496")
	k("knit").grid(rows, func(r: int, c: int) -> Color: return tc.darkened(0.08 * float(r % 3 == 0) + 0.06 * absf(float(clampi(c - 1, 0, NZ)) / NZ - 0.5) + (0.1 if c == 0 or c == NZ + 2 else 0.0)), [], true)
	var last: Vector2 = prof[prof.size() - 1]
	for j in 12:   # (its fringe)
		var zz := z - hw + 0.2 + j * (2.0 * hw - 0.4) / 11.0
		k("knit").tube(PackedVector3Array([Vector3(last.x, last.y + 0.05, zz), Vector3(last.x - 0.04, last.y - 0.7, zz + 0.04)]), 0.05, tc.darkened(0.1), 5)

## the magazines stacked up to the armchair's seat (ToyLiving's steps under them: n from x0 toward x1, 'top' high, 4 wide about z):
## each step a stack (its pages' edges and its covers' colours: "mags"), its top two lying a little askew in their glossy covers
func magazine_steps(x0: float, x1: float, z: float, n: int, top: float, first := 0.0) -> void:
	if not live(): return
	var rise := top / n; var km := k("mags")
	var edge := PackedFloat32Array([x0])   # (each pile's east edge, then the last's west: the first 'first' deep if given, the rest even)
	var xr := x0 - first; var nr := n - 1 if first > 0.0 else n
	if first > 0.0: edge.push_back(xr)
	for i in range(1, nr + 1): edge.push_back(xr - i * (xr - x1) / nr)
	for i in n:
		var xa := edge[i + 1]; var xb := edge[i]; var run := xb - xa; var yt := (i + 1) * rise
		km.box(Vector3(xa, 0.0, z - 1.95), Vector3(xb - 0.03, yt - 0.2, z + 1.95), Color(0.92, 0.92, 0.92), 2, 0.0, Vector2(0.0, _h(i, 4.0) * 3.2))
		for j in 2:
			var c: Color = CLOTH_CS[(i * 2 + j) % CLOTH_CS.size()]; var tw := (_h(i, j) - 0.5) * 0.06; var dz := (_h(i + 7, j) - 0.5) * 0.12
			_obox("plastic", Vector3((xa + xb) * 0.5 + 0.02, yt - 0.15 + j * 0.1, z + dz), Vector3(cos(tw), 0, sin(tw)), Vector3.UP, Vector3(run * 0.5 + 0.03, 0.05, 1.98), c.lightened(0.12))
			_obox("paper", Vector3(xb + 0.035, yt - 0.15 + j * 0.1, z + dz), Vector3(cos(tw), 0, sin(tw)), Vector3.UP, Vector3(0.005, 0.04, 1.9), PAGES_C.darkened(0.08))

## a cushion lying where ToyLiving's pillow is (its own mesh: ToyLiving bends its top under you, RoomArt.dent_mat, drawn by its
## corners' colours alone): plump velvet, its seam piped round its middle, a button sunk in its top
const CUSHION_CS := [Color("2e5753"), Color("c9972f"), Color("8c2f2a"), Color("26355e"), Color("a4503a")]
func cushion(lo: Vector3, hi: Vector3, i: int) -> void:
	if not live(): return
	var col: Color = CUSHION_CS[i % CUSHION_CS.size()]; var kv := k("velvet")
	kv.cushion(lo, hi, col, 0.3, 0.55, 0.3, 8)
	var c := (lo + hi) * 0.5; var h := (hi - lo) * 0.5; var ring := PackedVector3Array()
	for j in 33:
		var t := TAU * j / 32.0; var ct := cos(t); var st := sin(t)
		ring.push_back(Vector3(c.x + signf(ct) * pow(absf(ct), 0.3) * h.x * 0.99, c.y, c.z + signf(st) * pow(absf(st), 0.3) * h.z * 0.99))
	kv.tube(ring, 0.07, col.darkened(0.2), 5)
	kv.ball(Vector3(c.x, hi.y - 0.2, c.z), Vector3(0.18, 0.08, 0.18), col.darkened(0.35), 8, 4)

## the side table by the armchair (its box ToyLiving's, 'top' high): walnut, its top's edge eased, its apron and its drawer with
## its brass knob toward the room, its four tapered legs, a shelf low between them with two books on it
func side_table(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var kw := k("walnut"); var c := WALNUT_C
	kw.box(Vector3(x0, top - 0.45, z0), Vector3(x1, top + 0.02, z1), c, 2, 0.14)
	kw.box(Vector3(x0 + 0.4, top - 1.9, z0 + 0.4), Vector3(x1 - 0.4, top - 0.45, z1 - 0.4), c.darkened(0.08), 0, 0.06)
	kw.box(Vector3(x1 - 0.44, top - 1.75, z0 + 0.8), Vector3(x1 - 0.32, top - 0.6, z1 - 0.8), c.lightened(0.05), 2, 0.05)
	_olathe("brass", Vector3(x1 - 0.32, top - 1.17, (z0 + z1) * 0.5), Vector3.RIGHT, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.08, 0.0), Vector2(0.06, 0.15), Vector2(0.16, 0.25), Vector2(0.15, 0.36), Vector2(0.0, 0.4)]), BRASS_C, 14)
	for p: Vector2 in [Vector2(x0 + 0.55, z0 + 0.55), Vector2(x1 - 0.55, z0 + 0.55), Vector2(x0 + 0.55, z1 - 0.55), Vector2(x1 - 0.55, z1 - 0.55)]:
		kw.cyl(Vector3(p.x, 0.0, p.y), 0.22, 0.36, top - 1.9, c.darkened(0.05), 12, false)
	kw.box(Vector3(x0 + 0.5, 1.6, z0 + 0.5), Vector3(x1 - 0.5, 1.85, z1 - 0.5), c, 2, 0.06)
	_book_flat(Vector3(x0 + 1.0, 1.85, z0 + 1.2), Vector3(x1 - 1.4, 2.25, z1 - 1.5), CLOTH_CS[1], 1)
	_book_flat(Vector3(x0 + 1.3, 2.25, z0 + 1.6), Vector3(x1 - 1.6, 2.55, z1 - 1.8), CLOTH_CS[4], 1)

## a table lamp at 'at' (s its size; ToyLiving's tiers round its body, its shade over them in nobody's way): a ginger jar in a teal
## glaze, its brass collar and neck, its harp, its linen drum shade lit from inside (its bulb's glow), its finial
func table_lamp(at: Vector3, s := 1.0) -> void:
	if not live(): return
	k("ceramic").lathe(at, _sc(LAMP_BASE, s), Color("2f6f6a"), 32)
	k("brass").lathe(at + Vector3(0, 3.38 * s, 0), _sc(LAMP_NECK, s), BRASS_C, 16)
	var sy := at.y + 4.6 * s; var h := 2.8 * s; var rb := 2.4 * s; var rt := 2.1 * s
	var ksh := k("shade")
	ksh.lathe(Vector3(at.x, sy, at.z), PackedVector2Array([Vector2(rb, 0.0), Vector2(rt, h)]), Color("d9b98a"), 32, true)
	ksh.lathe(Vector3(at.x, sy, at.z), PackedVector2Array([Vector2(rt - 0.03, h), Vector2(rb - 0.03, 0.0)]), Color("f0cf98"), 32, true)
	for q: float in [0.0, h]: _torus("brass", Vector3(at.x, sy + q, at.z), Vector3.UP, rb + (rt - rb) * q / h + 0.01, 0.035, BRASS_C, 32)
	var kb := k("brass"); var hy := at.y + 4.95 * s
	for sx: float in [-1.0, 1.0]: kb.tube(_curve([at + Vector3(sx * 0.12, 4.9 * s, 0), at + Vector3(sx * 0.9, 5.9 * s, 0), at + Vector3(sx * 0.6, 7.2 * s, 0), at + Vector3(0, 7.5 * s, 0)], 6), 0.04, BRASS_C, 6)
	k("glow").lathe(Vector3(at.x, hy, at.z), _sc([Vector2(0.0, 0.0), Vector2(0.3, 0.15), Vector2(0.42, 0.6), Vector2(0.3, 1.0), Vector2(0.0, 1.1)], s), Color(0.96, 0.84, 0.6), 12)
	kb.lathe(at + Vector3(0, 7.45 * s, 0), _sc([Vector2(0.0, 0.0), Vector2(0.16, 0.05), Vector2(0.2, 0.2), Vector2(0.12, 0.4), Vector2(0.0, 0.48)], s), BRASS_C, 12)
	glows.push_back([at + Vector3(0, 5.8 * s, 0), Color("ffcf8a"), 2.6 * s])

## the arc lamp: its foot a round of white marble (ToyLiving's step), its post of brushed steel up out of it, its arc high over
## the armchair down to its brass dome (lit under it: its bulb's glow), its cable along the floor to the wall
func arc_lamp(foot: Vector3, shade: Vector3) -> void:
	if not live(): return
	k("marble").lathe(foot, PackedVector2Array([Vector2(0.0, 0.0), Vector2(2.42, 0.0), Vector2(2.5, 0.08), Vector2(2.5, 1.0), Vector2(2.38, 1.16), Vector2(2.2, 1.2), Vector2(0.0, 1.2)]), Color("ddd7ce"), 48)
	var ks := k("chrome"); var top := foot + Vector3(0, 15.2, 0)
	ks.cyl(foot + Vector3(0, 1.2, 0), 0.32, 0.28, 14.0, Color("b3b7bb"), 16, false)
	ks.lathe(foot + Vector3(0, 1.2, 0), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.62, 0.0), Vector2(0.56, 0.15), Vector2(0.36, 0.3), Vector2(0.32, 0.34)]), Color("a2a6aa"), 16)
	var hd := Vector3(shade.x - foot.x, 0, shade.z - foot.z); var L := hd.length(); var d := hd / L
	var arc := _curve([top + Vector3(0, -0.6, 0), top + Vector3(0, 6.0, 0) + d * 0.8, top + Vector3(0, 13.3, 0) + d * L * 0.3, top + Vector3(0, 16.6, 0) + d * L * 0.65,
		top + Vector3(0, 16.4, 0) + d * L * 0.92, Vector3(shade.x, shade.y + 2.3, shade.z)], 8)
	ks.tube(arc, 0.17, Color("c0c4c8"), 10, true)
	var sh := Vector3(shade.x, shade.y - 0.6, shade.z)
	k("brass").lathe(sh, PackedVector2Array([Vector2(2.3, 0.0), Vector2(2.32, 0.08), Vector2(2.1, 0.7), Vector2(1.6, 1.5), Vector2(0.9, 2.2), Vector2(0.45, 2.5), Vector2(0.3, 2.95), Vector2(0.0, 3.0)]), BRASS_C, 48)
	k("shade").lathe(sh, PackedVector2Array([Vector2(0.0, 2.45), Vector2(0.4, 2.4), Vector2(0.85, 2.1), Vector2(1.55, 1.42), Vector2(2.05, 0.68), Vector2(2.26, 0.04)]), Color("efd4a0"), 48)
	k("glow").ball(Vector3(shade.x, shade.y + 0.5, shade.z), Vector3(0.55, 0.55, 0.55), Color(0.98, 0.88, 0.68), 12, 8)
	glows.push_back([Vector3(shade.x, shade.y + 0.3, shade.z), Color("ffd08a"), 4.0])
	_rod("plastic", [foot + Vector3(-d.x * 2.45, 0.08, -d.z * 2.45), foot + Vector3(-4.0, 0.06, 1.0), Vector3(-HALF + 0.5, 0.06, foot.z + 1.6)], 0.07, Color("2a2724"), 6)

## the gramophone (its cabinet's box ToyLiving's, 'top' high): a walnut cabinet on four bun feet, its two doors (raised panels,
## brass knobs) and its fretwork grille over them toward the room, its moulded top; its turntable (a brass-rimmed platter in red
## felt: the record on it ToyLiving's, turning), its tonearm and its soundbox on their post, its brass horn rising out of the
## tonearm's elbow at the back corner and flaring over the turntable toward the room; its crank in its side
func gramophone(x0: float, z0: float, x1: float, z1: float, top: float, tt: Vector3, tr: float) -> void:
	if not live(): return
	var kw := k("walnut"); var c := WALNUT_C.lightened(0.06); var fx := x1 - 0.2; var zm := (z0 + z1) * 0.5
	kw.box(Vector3(x0 + 0.2, 1.2, z0 + 0.2), Vector3(fx, top - 0.6, z1 - 0.2), c, 1, 0.1)
	kw.box(Vector3(x0, top - 0.62, z0), Vector3(x1, top + 0.02, z1), c.darkened(0.06), 2, 0.22)
	kw.box(Vector3(x0 + 0.1, 1.2, z0 + 0.1), Vector3(x1 - 0.1, 1.7, z1 - 0.1), c.darkened(0.1), 2, 0.12)
	for p: Vector2 in [Vector2(x0 + 0.9, z0 + 0.9), Vector2(x1 - 0.9, z0 + 0.9), Vector2(x0 + 0.9, z1 - 0.9), Vector2(x1 - 0.9, z1 - 0.9)]:
		kw.lathe(Vector3(p.x, 0.0, p.y), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(0.68, 0.3), Vector2(0.62, 0.72), Vector2(0.45, 0.95), Vector2(0.56, 1.1), Vector2(0.56, 1.22), Vector2(0.0, 1.22)]), c.darkened(0.12), 20)
	for dz: Array in [[z0 + 0.6, zm - 0.1], [zm + 0.1, z1 - 0.6]]:   # (its doors)
		var a: float = dz[0]; var b: float = dz[1]
		kw.box(Vector3(fx, 2.0, a), Vector3(fx + 0.14, 7.6, b), c, 1, 0.06)
		kw.box(Vector3(fx + 0.14, 2.6, a + 0.6), Vector3(fx + 0.2, 7.0, b - 0.6), c.lightened(0.05), 1, 0.12)
		_olathe("brass", Vector3(fx + 0.14, 4.8, (b - 0.5) if a < zm else (a + 0.5)), Vector3.RIGHT, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.1, 0.0), Vector2(0.07, 0.12), Vector2(0.17, 0.2), Vector2(0.16, 0.3), Vector2(0.0, 0.34)]), BRASS_C, 12)
	var kf := k("cloth"); kf.quad(Vector3(fx + 0.02, 8.0, z0 + 1.0), Vector3(fx + 0.02, 8.0, z1 - 1.0), Vector3(fx + 0.02, 11.6, z1 - 1.0), Vector3(fx + 0.02, 11.6, z0 + 1.0), Vector3.RIGHT, Color("4a2a22"))
	kw.box(Vector3(fx, 7.6, z0 + 0.6), Vector3(fx + 0.16, 8.0, z1 - 0.6), c, 2, 0.05); kw.box(Vector3(fx, 11.6, z0 + 0.6), Vector3(fx + 0.16, 12.0, z1 - 0.6), c, 2, 0.05)
	for e: Vector2 in [Vector2(z0 + 0.6, z0 + 1.0), Vector2(z1 - 1.0, z1 - 0.6)]: kw.box(Vector3(fx, 8.0, e.x), Vector3(fx + 0.16, 11.6, e.y), c, 1, 0.05)
	for i in 9:   # (its fretwork: bars arched over its grille's cloth)
		var z := z0 + 1.0 + (i + 1) * (z1 - z0 - 2.0) / 10.0
		kw.box(Vector3(fx + 0.02, 8.0, z - 0.12), Vector3(fx + 0.14, 10.9, z + 0.12), c.darkened(0.04), 1, 0.04)
	for i in 10:
		var za := z0 + 1.0 + i * (z1 - z0 - 2.0) / 10.0; var zb := za + (z1 - z0 - 2.0) / 10.0; var arch := PackedVector3Array()
		for q in 7: var t := PI * q / 6.0; arch.push_back(Vector3(fx + 0.1, 10.9 + sin(t) * 0.45, (za + zb) * 0.5 - cos(t) * (zb - za) * 0.5))
		kw.tube(arch, 0.07, c.darkened(0.04), 5)
	# the turntable: its platter (its brass rim, its felt), its spindle; the record over it is ToyLiving's
	k("brass").cyl(Vector3(tt.x, top, tt.z), tr + 0.08, tr + 0.08, tt.y - top - 0.05, BRASS_C.darkened(0.08), 48, false)
	k("felt").disc(Vector3(tt.x, tt.y - 0.04, tt.z), tr + 0.05, Color("7a1f22"), 48)
	k("brass").lathe(Vector3(tt.x, tt.y - 0.05, tt.z), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.08, 0.0), Vector2(0.08, 0.5), Vector2(0.05, 0.6), Vector2(0.0, 0.62)]), BRASS_C.lightened(0.1), 10)
	# the tonearm's post at the back corner, the arm over the record to its soundbox, its needle on the record
	var post := Vector3(-64.0, top, 56.3); var kb := k("brass")
	kb.lathe(post, PackedVector2Array(ARM_POST), BRASS_C, 20)
	var sb := Vector3(tt.x + 1.5, tt.y + 0.75, tt.z + 2.2)
	kb.tube(_curve([post + Vector3(0, 1.35, 0), post + Vector3(0.8, 1.38, -0.5), sb + Vector3(-0.9, 0.05, 1.0), sb + Vector3(-0.25, 0.0, 0.3)], 6), 0.17, BRASS_C, 10)
	var sd := (sb - Vector3(post.x, sb.y, post.z)).normalized()
	_olathe("brass", sb - sd * 0.12, sd, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.55, 0.0), Vector2(0.62, 0.05), Vector2(0.62, 0.2), Vector2(0.55, 0.25), Vector2(0.0, 0.26)]), BRASS_C.lightened(0.05), 24)
	_olathe("plastic", sb + sd * 0.14, sd, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.46, 0.0), Vector2(0.0, 0.01)]), Color("3a3430"), 24)
	kb.tube(PackedVector3Array([sb + Vector3(0, -0.55, 0), Vector3(sb.x, tt.y + 0.06, sb.z)]), 0.025, Color("d8d2c4"), 4)
	# the horn: out of the post's top, up and flaring over the turntable toward the room; its petals' seams, its rolled rim
	var hp := PackedVector3Array([post + Vector3(0, 1.5, 0), post + Vector3(-0.3, 3.6, 0.2), post + Vector3(0.2, 6.2, -0.5), post + Vector3(1.8, 8.8, -1.9), post + Vector3(4.2, 10.7, -3.7), post + Vector3(6.8, 11.8, -5.5)])
	var hr := [0.36, 0.44, 0.62, 0.98, 1.75, 3.3]
	var path := _curve(Array(hp), 5); var radii := []
	for q in path.size(): var t := float(q) / (path.size() - 1); radii.push_back(lerpf(0.36, 0.5, t) * exp(pow(t, 2.2) * log(3.3 / 0.5)) if t > 0.0 else 0.36)
	var fr := RoomKit.frames(path, Vector3(1, 0, 1).normalized()); var rows := []; var N := 48
	for q in path.size():
		var F: Array = fr[q]; var rr: float = radii[q]; var row := PackedVector3Array()
		for j in N + 1:
			var a := TAU * j / N; var pr := rr * (1.0 + 0.035 * absf(cos(4.0 * a)))
			row.push_back(path[q] + (F[1] as Vector3) * cos(a) * pr + (F[2] as Vector3) * sin(a) * pr)
		rows.push_back(row)
	k("brass").grid(rows, func(r: int, j: int) -> Color:
		var seam := pow(absf(cos(4.0 * TAU * j / N)), 12.0)
		return BRASS_C.darkened(0.08 * seam + 0.1 * (1.0 - float(r) / (path.size() - 1))), [], true)
	var F2: Array = fr[path.size() - 1]; var mouth := path[path.size() - 1]; var mr: float = radii[path.size() - 1]
	var rim := PackedVector3Array()
	for j in N + 1: var a := TAU * j / N; rim.push_back(mouth + ((F2[1] as Vector3) * cos(a) + (F2[2] as Vector3) * sin(a)) * (mr * 1.035 + 0.06))
	k("brass").tube(rim, 0.13, BRASS_C.lightened(0.06), 8)
	# its crank, out of the cabinet's south side
	var ck := Vector3(-58.0, 7.2, z1 - 0.2)
	_olathe("brass", ck, Vector3(0, 0, 1), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.45, 0.0), Vector2(0.45, 0.08), Vector2(0.12, 0.12), Vector2(0.1, 0.8), Vector2(0.0, 0.82)]), BRASS_C, 16)
	k("brass").tube(_curve([ck + Vector3(0, 0, 0.75), ck + Vector3(0.0, -0.8, 0.8), ck + Vector3(0.0, -1.5, 0.95)], 4), 0.08, BRASS_C, 8, true)
	_olathe("walnut", ck + Vector3(0, -1.5, 0.95), Vector3(0, 0, 1), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.16, 0.0), Vector2(0.2, 0.25), Vector2(0.16, 0.6), Vector2(0.0, 0.62)]), WALNUT_C, 12)

## the floor vent (its grille's box ToyLiving's, 0.12 high): a cast-iron register, its frame with its corner screws, its louvres
## over the duct's dark (the ribbons tied to it: LivingArt.vent_flaps, moving)
func vent(at: Vector3) -> void:
	if not live(): return
	var ki := k("iron"); var hx := 2.0; var hz := 1.3; var c := IRON_C.darkened(0.12); var b := 0.35
	ki.quad(at + Vector3(-hx + b, 0.01, -hz + b), at + Vector3(hx - b, 0.01, -hz + b), at + Vector3(hx - b, 0.01, hz - b), at + Vector3(-hx + b, 0.01, hz - b), Vector3.UP, Color(0.05, 0.045, 0.04))
	for e: Array in [[-hx, -hz, hx, -hz + b], [-hx, hz - b, hx, hz], [-hx, -hz + b, -hx + b, hz - b], [hx - b, -hz + b, hx, hz - b]]:
		ki.box(at + Vector3(e[0], 0.0, e[1]), at + Vector3(e[2], 0.12, e[3]), c, 0, 0.04)
	for i in 9:
		var x := -hx + b + (i + 0.5) * (2.0 * (hx - b)) / 9.0
		_obox("iron", at + Vector3(x, 0.06, 0.0), Vector3(cos(0.5), sin(0.5), 0.0), Vector3(0, 0, 1), Vector3(0.09, hz - b, 0.025), c.lightened(0.06))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]: k("brass").cyl(at + Vector3(sx * (hx - 0.18), 0.12, sz * (hz - 0.18)), 0.07, 0.07, 0.02, BRASS_C.darkened(0.3), 8, true)

# ---------------- the middle: the rug, the coffee table and what is on it, the pouf, the stadium ----------------
## the round wool rug (ToyLiving's strips under it, 'top' high): its picture LivingTex.rug_round over it once (its middle at the
## rug's), its pile ("wool": the play rug's tufts over its picture), its edge rolled over and bound in wine wool, its fringe of
## wool tassels lying out on the parquet all round it (about 0.6 long)
func round_rug(c: Vector3, R: float, top: float) -> void:
	if not live(): return
	var rb := R - 0.22; var NA := 144; var rows := []; var uvs := []
	for j in 7:
		var r := rb * float(j) / 6.0; var row := PackedVector3Array(); var ur := PackedVector2Array()
		for i in NA + 1:
			var a := -TAU * i / NA; var p := Vector3(c.x + cos(a) * r, top, c.z + sin(a) * r)
			row.push_back(p); ur.push_back(Vector2((p.x - c.x) / (2.0 * R) + 0.5, (p.z - c.z) / (2.0 * R) + 0.5))
		rows.push_back(row); uvs.push_back(ur)
	k("wool").grid(rows, Color(0.93, 0.93, 0.93), uvs)
	k("knit").lathe(Vector3(c.x, 0.0, c.z), PackedVector2Array([Vector2(rb + 0.1, 0.0), Vector2(R - 0.02, 0.03), Vector2(R + 0.02, 0.1), Vector2(R + 0.03, 0.16),
		Vector2(R, 0.22), Vector2(R - 0.08, top + 0.02), Vector2(rb + 0.04, top + 0.035), Vector2(rb - 0.12, top + 0.004)]), WINE_C.darkened(0.1), NA)
	var kf := k("cloth", true); var fc := Color("dccdae")
	for i in 640:
		var a := TAU * (i + 0.35 * _h(i, 3.0)) / 640.0; var d := Vector3(cos(a), 0.0, sin(a)); var s := Vector3(-d.z, 0.0, d.x)
		var L := 0.5 + 0.16 * _h(i, 5.0); var bend := (_h(i, 7.0) - 0.5) * 0.18; var w := 0.045; var col := fc.darkened(0.08 * _h(i, 9.0))
		var p0 := Vector3(c.x, 0.035, c.z) + d * (R - 0.04); var p1 := Vector3(c.x, 0.018, c.z) + d * (R + L * 0.5) + s * (bend * 0.4)
		var p2 := Vector3(c.x, 0.012, c.z) + d * (R + L) + s * bend
		kf.quad(p0 - s * w, p0 + s * w, p1 + s * w, p1 - s * w, Vector3.UP, col)
		kf.quad(p1 - s * w, p1 + s * w, p2 + s * (w * 1.35), p2 - s * (w * 1.35), Vector3.UP, col.lightened(0.04))

## the coffee table on the rug (its top ToyLiving's, a board 'top' - 1 .. 'top'; its legs ToyLiving's rounds): its top one walnut
## board (its grain running on along it), its edge eased round; its apron set back under it, a drawer in each long side with a
## brass knob; its four legs turned (a bun foot, a ring, a long vase, a ring, a collar) up to square blocks under the apron's ends
const LEG := [Vector2(0.0, 0.0), Vector2(0.46, 0.0), Vector2(0.58, 0.1), Vector2(0.62, 0.28), Vector2(0.56, 0.46), Vector2(0.38, 0.6), Vector2(0.3, 0.7),
	Vector2(0.4, 0.8), Vector2(0.46, 0.92), Vector2(0.38, 1.04), Vector2(0.3, 1.16), Vector2(0.36, 1.5), Vector2(0.5, 2.1), Vector2(0.58, 2.6), Vector2(0.56, 2.95),
	Vector2(0.46, 3.4), Vector2(0.34, 3.9), Vector2(0.27, 4.3), Vector2(0.36, 4.42), Vector2(0.45, 4.55), Vector2(0.36, 4.68), Vector2(0.29, 4.8), Vector2(0.33, 5.1),
	Vector2(0.48, 5.4), Vector2(0.54, 5.6), Vector2(0.54, 5.75)]
func coffee_table(x0: float, z0: float, x1: float, z1: float, top: float, rug_top: float) -> void:
	if not live(): return
	var kw := k("walnut"); var wc := WALNUT_C.lightened(0.08); var cx := (x0 + x1) * 0.5; var cz := (z0 + z1) * 0.5
	_plate(kw, Vector3(cx, 0.0, cz), (x1 - x0) * 0.5, (z1 - z0) * 0.5, 0.45, top - 0.55, top + 0.02, wc, 0.13, true)
	var ay0 := top - 1.0; var ay1 := top - 0.55; var e := 1.0
	kw.box(Vector3(x0 + e, ay0, z0 + e), Vector3(x1 - e, ay1, z1 - e), wc.darkened(0.12), 0, 0.05)
	for s: Array in [[z0 + e, -1.0], [z1 - e, 1.0]]:   # (a drawer in each long side, a brass knob)
		var fz: float = s[0]; var sg: float = s[1]
		kw.box(Vector3(cx - 3.2, ay0 + 0.06, fz - 0.04), Vector3(cx + 3.2, ay1 - 0.04, fz + 0.04), wc.lightened(0.05), 0, 0.03, Vector2(cx * 0.37, 0.0))
		_olathe("brass", Vector3(cx, (ay0 + ay1) * 0.5, fz + sg * 0.04), Vector3(0, 0, sg), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.07, 0.0), Vector2(0.05, 0.1),
			Vector2(0.15, 0.2), Vector2(0.14, 0.3), Vector2(0.0, 0.33)]), BRASS_C, 14)
	var L := ay0 - rug_top; var prof := PackedVector2Array()
	for q: Vector2 in LEG: prof.push_back(Vector2(q.x, q.y * L / 5.75))
	for p: Vector2 in [Vector2(x0 + 1.2, z0 + 1.2), Vector2(x1 - 1.2, z0 + 1.2), Vector2(x0 + 1.2, z1 - 1.2), Vector2(x1 - 1.2, z1 - 1.2)]:
		kw.lathe(Vector3(p.x, rug_top, p.y), prof, wc.darkened(0.04), 14)
		kw.box(Vector3(p.x - 0.55, ay0 - 0.02, p.y - 0.55), Vector3(p.x + 0.55, ay1, p.y + 0.55), wc.darkened(0.06), 2, 0.04)

## the tea set on the coffee table (ToyLiving's tiers round the pot, the cups and the sugar bowl): white porcelain, a cobalt band
## and gold lines; the pot (its foot, its belly, its lid and knob, its spout toward the cups, its handle), two cups on their
## saucers (tea in them, a spoon on each saucer), the sugar bowl (its lid, its ears) and a cube of sugar by it
const CUPS := [Vector3(-8.2, 0.0, -13.6), Vector3(-7.2, 0.0, -18.6)]
const SUGAR := Vector3(-14.0, 0.0, -14.2)
func tea_set(at: Vector3) -> void:
	if not live(): return
	var kc := k("ceramic"); var wh := Color("f1ece3"); var cob := Color("2b4a8a"); var gold := GILT_C
	kc.lathe(at, PackedVector2Array(TEA_BODY), wh, 32)
	kc.lathe(at, PackedVector2Array(TEA_BAND), cob, 32)
	kc.lathe(at, PackedVector2Array(TEA_SHOULDER), wh, 32)
	for g: Vector2 in [Vector2(0.72, 1.105), Vector2(1.1, 1.165)]: _torus("brass", at + Vector3(0, g.x, 0), Vector3.UP, g.y, 0.022, gold, 32)
	var ly := at.y + 1.62
	kc.lathe(Vector3(at.x, ly, at.z), PackedVector2Array(TEA_LID), wh, 32)
	kc.lathe(Vector3(at.x, ly + 0.3, at.z), PackedVector2Array(TEA_KNOB), wh, 16)
	_torus("brass", Vector3(at.x, ly + 0.05, at.z), Vector3.UP, 0.72, 0.018, gold, 32)
	var d := Vector3(1.0, 0.0, 0.18).normalized(); var up := Vector3.UP
	var spout := _curve([at + d * 0.8 + up * 0.45, at + d * 1.28 + up * 0.72, at + d * 1.6 + up * 1.16, at + d * 1.84 + up * 1.6, at + d * 1.98 + up * 1.72], 5)
	var rr := PackedFloat32Array()
	for i in spout.size(): rr.push_back(lerpf(0.3, 0.11, float(i) / (spout.size() - 1)))
	kc.tube(spout, rr, wh, 14, true)
	kc.tube(_curve([at - d * 1.0 + up * 1.36, at - d * 1.55 + up * 1.44, at - d * 1.9 + up * 1.1, at - d * 1.76 + up * 0.68, at - d * 1.34 + up * 0.44, at - d * 0.96 + up * 0.5], 5), 0.1, wh, 10, true)
	for i in 2:
		var cp: Vector3 = CUPS[i] + Vector3(0.0, at.y, 0.0); var hd := Vector3(cos(0.6 + i * 2.2), 0.0, sin(0.6 + i * 2.2))
		kc.lathe(cp, PackedVector2Array(CUP_SAUCER), wh, 32)   # (its saucer)
		_torus("brass", cp + Vector3(0, 0.255, 0), Vector3.UP, 1.062, 0.014, gold, 32)
		var cy := cp + Vector3(0, 0.16, 0)
		kc.lathe(cy, PackedVector2Array(CUP_BODY), wh, 32)
		kc.lathe(cy, PackedVector2Array(CUP_BAND), cob, 32)
		kc.lathe(cy, PackedVector2Array(CUP_RIM), wh, 32)
		_torus("brass", cy + Vector3(0, 0.982, 0), Vector3.UP, 0.742, 0.012, gold, 32)
		k("glass").disc(cy + Vector3(0, 0.74, 0), 0.655, Color("6e3814"), 32)
		kc.tube(_curve([cy + hd * 0.66 + up * 0.78, cy + hd * 1.0 + up * 0.82, cy + hd * 1.14 + up * 0.56, cy + hd * 0.94 + up * 0.34, cy + hd * 0.56 + up * 0.36], 5), 0.07, wh, 8, true)
		var sd := Vector3(cos(-0.9 + i * 2.6), 0.0, sin(-0.9 + i * 2.6)); var sp := cp + sd * 0.8 + up * 0.25; var ss := Vector3(-sd.z, 0.0, sd.x)
		k("chrome").tube(PackedVector3Array([sp - ss * 0.5, sp + ss * 0.3]), 0.032, Color("c9ccd1"), 6, true)
		k("chrome").ball(sp + ss * 0.48, Vector3(0.15, 0.04, 0.12), Color("c9ccd1"), 10, 4)
	var sb: Vector3 = SUGAR + Vector3(0.0, at.y, 0.0)
	kc.lathe(sb, PackedVector2Array(SUGAR_BODY), wh, 32)
	kc.lathe(sb, PackedVector2Array(SUGAR_BAND), cob, 32)
	kc.lathe(sb, PackedVector2Array(SUGAR_TOP), wh, 32)
	kc.lathe(sb + Vector3(0, 0.84, 0), PackedVector2Array(SUGAR_LID), wh, 24)
	for e: float in [-1.0, 1.0]:
		kc.tube(_curve([sb + Vector3(e * 0.7, 0.72, 0.0), sb + Vector3(e * 0.98, 0.76, 0.0), sb + Vector3(e * 1.0, 0.56, 0.0), sb + Vector3(e * 0.74, 0.46, 0.0)], 4), 0.06, wh, 8, true)
	k("paper").box(sb + Vector3(0.95, 0.0, 0.7), sb + Vector3(1.23, 0.28, 0.98), Color("e8e3d6"), 0, 0.03)

## the jigsaw half done on the coffee table (flat on it: no collider), the seaside at dusk (the painting's: LivingTex.PICS[0]) on
## its pieces: its edge and a corner's worth put together, the rest of its pieces about it (some face down), the box's lid with
## the picture on it
const JIG := 0.55
const KNOB := [Vector2(0.34, 0.0), Vector2(0.4, 0.04), Vector2(0.4, 0.1), Vector2(0.35, 0.17), Vector2(0.34, 0.24), Vector2(0.38, 0.3), Vector2(0.44, 0.33),
	Vector2(0.5, 0.34), Vector2(0.56, 0.33), Vector2(0.62, 0.3), Vector2(0.66, 0.24), Vector2(0.65, 0.17), Vector2(0.6, 0.1), Vector2(0.6, 0.04), Vector2(0.66, 0.0)]
func puzzle(at: Vector3) -> void:
	if not live(): return
	var NX := 8; var NZ := 6; var W := NX * JIG; var H := NZ * JIG; var X0 := at.x - W * 0.5 + 0.5; var Z0 := at.z - H * 0.5 - 0.8
	var pic: Rect2 = LivingTex.PICS[0]; var y := at.y + 0.004
	var lc := Vector2(at.x + 2.4, at.z + 2.6); var la := 0.22; var hx := 1.5; var hz := 1.1
	var free := func(p: Vector2) -> bool:   # (a loose piece's place: on the table, off the whole and off the lid)
		if p.x < -0.6 or p.x > 5.6 or p.y < -21.6 or p.y > -12.5: return false
		if p.x > X0 - 0.45 and p.x < X0 + W + 0.45 and p.y > Z0 - 0.45 and p.y < Z0 + H + 0.45: return false
		var q := (p - lc).rotated(-la)
		return absf(q.x) > hx + 0.45 or absf(q.y) > hz + 0.45
	for j in NZ:
		for i in NX:
			var home := Vector2(X0 + (i + 0.5) * JIG, Z0 + (j + 0.5) * JIG)
			if i == 0 or j == 0 or i == NX - 1 or j == NZ - 1 or i + j < 6 - int(_h(i, j + 50) * 2.0):
				_jig(i, j, NX, NZ, X0, Z0, W, H, y, pic, home, 0.0, false)
			elif _h(i, j + 70) < 0.62:
				for tries in 8:
					var a := TAU * _h(i * 9 + tries, j + 80); var dd := 2.6 + 2.4 * _h(i + tries, j + 90)
					var p := Vector2(at.x + 0.9, at.z - 0.6) + Vector2(cos(a) * dd, sin(a) * dd * 0.8)
					if free.call(p):
						_jig(i, j, NX, NZ, X0, Z0, W, H, y, pic, p, TAU * _h(i, j + 100), _h(i, j + 110) < 0.22); break
	# the box's lid, the right way up beside it: the picture on it, its sides board
	xf = Transform3D(Basis(Vector3(cos(la), 0.0, sin(la)), Vector3.UP, Vector3(-sin(la), 0.0, cos(la))), Vector3(lc.x, at.y, lc.y))
	k("paper").box(Vector3(-hx, 0.0, -hz), Vector3(hx, 0.32, hz), Color("2c4f6e"), 0, 0.03)
	k("canvas").quad(Vector3(-hx + 0.08, 0.324, -hz + 0.08), Vector3(hx - 0.08, 0.324, -hz + 0.08), Vector3(hx - 0.08, 0.324, hz - 0.08), Vector3(-hx + 0.08, 0.324, hz - 0.08),
		Vector3.UP, Color(0.9, 0.9, 0.9), pic.position, Vector2(pic.end.x, pic.position.y), pic.end, Vector2(pic.position.x, pic.end.y))
	_un()
## a jigsaw piece (i, j of NX by NZ; its picture where it goes in the whole, X0, Z0 its corner, W by H) lying at p (x, z) turned
## 'rot', face down if 'down': its knobs and holes its neighbours' (one hash an edge), its picture on its face, its sides board
func _jig(i: int, j: int, NX: int, NZ: int, X0: float, Z0: float, W: float, H: float, y: float, pic: Rect2, p: Vector2, rot: float, down: bool) -> void:
	var tv := func(a: int, b: int) -> float: return 1.0 if _h(a * 7 + 3, b * 13 + 1) < 0.5 else -1.0   # (the edge over row b)
	var th := func(a: int, b: int) -> float: return 1.0 if _h(a * 7 + 5, b * 13 + 2) < 0.5 else -1.0   # (the edge right of column a)
	var tabs := [0.0 if j == 0 else -float(tv.call(i, j - 1)), 0.0 if i == NX - 1 else float(th.call(i, j)),
		0.0 if j == NZ - 1 else float(tv.call(i, j)), 0.0 if i == 0 else -float(th.call(i - 1, j))]
	var cs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]; var poly := PackedVector2Array()
	for e in 4:
		var A: Vector2 = cs[e]; var B: Vector2 = cs[(e + 1) % 4]; var d := B - A; var o := Vector2(d.y, -d.x); var tb: float = tabs[e]
		poly.push_back(A)
		if tb != 0.0:
			for q: Vector2 in KNOB: poly.push_back(A + d * q.x + o * (q.y * tb))
	var pts := PackedVector2Array(); var uv := PackedVector2Array()
	for q: Vector2 in poly:
		var l := (q - Vector2(0.5, 0.5)) * JIG; pts.push_back(p + l.rotated(rot))
		var hp := Vector2(X0 + (i + q.x) * JIG, Z0 + (j + q.y) * JIG)
		uv.push_back(pic.position + Vector2((hp.x - X0) / W, (hp.y - Z0) / H) * pic.size)
	var ti := Geometry2D.triangulate_polygon(pts); var th_ := 0.06
	var kf := k("canvas") if not down else k("paper"); var fc := Color(0.9, 0.9, 0.9) if not down else Color("8d8170")
	for t in range(0, ti.size(), 3):
		var a := pts[ti[t]]; var b := pts[ti[t + 1]]; var c := pts[ti[t + 2]]
		kf.tri(Vector3(a.x, y + th_, a.y), Vector3(b.x, y + th_, b.y), Vector3(c.x, y + th_, c.y), Vector3.UP, fc, uv[ti[t]], uv[ti[t + 1]], uv[ti[t + 2]])
	var m := pts.size(); var area := 0.0
	for q in m: area += pts[q].x * pts[(q + 1) % m].y - pts[(q + 1) % m].x * pts[q].y
	var ks := k("paper", true)
	for q in m:
		var a := pts[q]; var b := pts[(q + 1) % m]; var d := b - a
		if d.length_squared() < 1e-8: continue
		var nn := Vector3(d.y, 0.0, -d.x).normalized() * (1.0 if area > 0.0 else -1.0)
		ks.quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + th_, b.y), Vector3(a.x, y + th_, a.y), nn, Color("b9aa8f"))

## five tulips in a glass vase on the coffee table (ToyLiving's tiers round the vase; the flowers over it, nobody's way): the vase
## clear, the water in it and the stems through it, five stems up out of its neck and leaning out, a leaf from each, each flower
## six petals in a cup (three outside, three in), pointed at their tips
const TULIP_CS := [Color("d1343c"), Color("e7829f"), Color("efbf34"), Color("e8743b"), Color("7b3f8f")]
func tulips(at: Vector3) -> void:
	if not live(): return
	var kg := k("clear")
	kg.lathe(at, PackedVector2Array(JUG), Color(0.82, 0.92, 0.9, 0.22), 32)
	kg.lathe(at + Vector3(0, 0.13, 0), PackedVector2Array([Vector2(0.58, 0.02), Vector2(0.7, 0.4), Vector2(0.72, 0.78), Vector2(0.66, 1.2), Vector2(0.0, 1.2)]), Color(0.7, 0.85, 0.82, 0.18), 32)
	for f in 5:
		var a := TAU * f / 5.0 + 0.4; var dir := Vector3(cos(a), 0.0, sin(a)); var reach := 1.1 + 0.5 * _h(f, 21.0); var hgt := 4.2 + 1.3 * _h(f, 22.0)
		var head := at + dir * reach + Vector3(0, hgt, 0)
		var stem := _curve([at + dir * 0.12 + Vector3(0, 0.16, 0), at + dir * 0.16 + Vector3(0, 1.6, 0), at + dir * 0.24 + Vector3(0, 2.4, 0), at + dir * (reach * 0.55) + Vector3(0, hgt * 0.74, 0), head], 5)
		k("leaf").tube(stem, 0.065, Color("5c8448"), 8)
		var ax := (head - stem[stem.size() - 3]).normalized()
		_tulip(head - ax * 0.05, ax, TULIP_CS[f], 0.95 + 0.12 * _h(f, 23.0), a)
		# its leaf: from the neck out and down over the rim, two-sided
		var lb := at + dir * 0.3 + Vector3(0, 2.3, 0); var side := Vector3(-dir.z, 0.0, dir.x); var rows := []
		for r in 7:
			var t := float(r) / 6.0; var w := 0.3 * sin(PI * minf(t * 1.15, 1.0)) * (1.0 - 0.6 * t)
			var c := lb + dir * (t * 1.9) + Vector3(0, 1.4 * t - 1.9 * t * t, 0) + side * (0.25 * sin(t * 2.0 + f))
			rows.push_back(PackedVector3Array([c - side * w + Vector3(0, w * 0.3, 0), c, c + side * w + Vector3(0, w * 0.3, 0)]))
		k("leaf").grid(rows, Color("628c55"), [], true)
## a tulip's flower at 'base' facing 'ax', s its size: three petals outside and three between them inside, each a cup's sixth
## narrowing to its point, its foot a little lighter
func _tulip(base: Vector3, ax: Vector3, col: Color, s: float, spin: float) -> void:
	var side := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized(); var oth := ax.cross(side); var kt := k("satin")
	for pi_ in 6:
		var inner := pi_ >= 3; var ph := spin + TAU * pi_ / 3.0 + (PI / 3.0 if inner else 0.0); var sc := s * (0.86 if inner else 1.0); var rows := []
		for r in 7:
			var t := float(r) / 6.0; var rad := sc * (0.1 + 0.34 * sin(t * PI * 0.62)); var hy := sc * 1.05 * t
			var hw := 0.62 * pow(maxf(1.0 - pow(t, 2.5), 0.0), 0.6); var row := PackedVector3Array()
			for q in 5:
				var cq := -1.0 + q * 0.5; var an := ph + hw * cq; var curl := 1.0 - 0.07 * cq * cq * t
				row.push_back(base + ax * hy + (side * cos(an) + oth * sin(an)) * (rad * curl))
			rows.push_back(row)
		kt.grid(rows, func(r: int, _q: int) -> Color: return col.lerp(Color("f4d35a"), 0.35 * pow(1.0 - float(r) / 6.0, 2.0)).darkened(0.08 if inner else 0.0), [], true)

## the knitted pouf (ToyLiving's round, a bed: it throws you as a mattress does), up its picture books from the south: chunky cable
## knit in deep teal round a soft drum, its top's knit drawn in to a button in its middle, its cables running up its side
func pouf(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	var kn := k("knit"); var col := Color("2f6a64")
	var prof := PackedVector2Array([Vector2(0.0, 0.0), Vector2(r - 0.5, 0.0), Vector2(r - 0.12, 0.12), Vector2(r + 0.02, 0.5), Vector2(r + 0.08, 1.4), Vector2(r + 0.1, h * 0.5),
		Vector2(r + 0.06, h - 1.4), Vector2(r - 0.06, h - 0.6), Vector2(r - 0.4, h - 0.15), Vector2(r - 1.0, h + 0.03), Vector2(r * 0.5, h + 0.09), Vector2(0.6, h + 0.06), Vector2(0.0, h - 0.06)])
	kn.lathe(at, prof, col, 40)
	for q in 16:
		var a0 := TAU * q / 16.0; var path := PackedVector3Array()
		for s in 15:
			var yy := lerpf(0.6, h - 1.0, float(s) / 14.0); var rr := r + 0.1 - 0.05 * absf(yy - h * 0.5) / (h * 0.5) + 0.12
			var a := a0 + 0.05 * sin(yy * 2.4 + q)
			path.push_back(at + Vector3(cos(a) * rr, yy, sin(a) * rr))
		kn.tube(path, 0.2, col.lightened(0.05), 6, true)
	kn.ball(at + Vector3(0, h - 0.04, 0), Vector3(0.38, 0.16, 0.38), col.darkened(0.25), 12, 6)

## the picture books stacked up to the pouf from the south (ToyLiving's steps under them: n from zs back to zn, 'top' high, x0 to
## x1): each step a picture book lying on the one under it (thick boards, bright printed covers, a title band where it shows),
## each running back under the steps over it to zn or on under the pouf (4 long at least), the long ones two books end to end
const PB_CS := [Color("c8372d"), Color("2f5fa3"), Color("3c8d4e"), Color("e27b2a"), Color("e2b63a"), Color("2b8c8a"), Color("7a4fa0"), Color("b8323f"),
	Color("4a78c2"), Color("d4573a"), Color("6aa84f"), Color("e89a3c"), Color("8e5bb0")]
func picture_steps(x0: float, x1: float, zn: float, zs: float, n: int, top: float) -> void:
	if not live(): return
	var run := (zs - zn) / n; var rise := top / n
	for b in n:
		var s := zs - b * run; var north := minf(s - 4.0, zn); var L := s - north; var parts := int(ceilf(L / 5.2)); var y0 := b * rise
		for q in parts:
			var za := s - L * (q + 1) / parts; var zb := s - L * q / parts
			var inset := 0.06 + 0.12 * _h(b, q + 3); var sh := (_h(b, q + 5) - 0.5) * 0.14; var col: Color = PB_CS[(b * 2 + q * 5) % PB_CS.size()]
			_book_flat(Vector3(x0 + inset + sh, y0 - 0.003, za + 0.02), Vector3(x1 - inset + sh, y0 + rise - 0.001, zb - 0.02), col, 3 if (b + q) % 2 == 0 else 2)
			if q == 0:   # (its title band across its cover, where the next one up leaves it showing)
				var band: Color = PB_CS[(b * 2 + 7) % PB_CS.size()].lightened(0.35); var yb := y0 + rise + 0.002
				k("cloth").quad(Vector3(x0 + inset + sh + 0.5, yb, zb - 0.62), Vector3(x1 - inset + sh - 0.5, yb, zb - 0.62),
					Vector3(x1 - inset + sh - 0.5, yb, zb - 0.3), Vector3(x0 + inset + sh + 0.5, yb, zb - 0.3), Vector3.UP, band)

## the battle tops' stadium (ToyLiving's dish r - 0.6 round, 'floor_y' high; its lip a ring of steps 'rim' high): a shallow bowl of
## blue plastic, its floor dished to its middle (rings printed on it, a star in its middle), its lip rolled round in yellow, its
## outside ribbed
func stadium(c: Vector3, r: float, floor_y: float, rim: float) -> void:
	if not live(): return
	var kp := k("plastic"); var blue := Color("2f6fb3"); var yel := Color("f2c230")
	kp.lathe(c, PackedVector2Array([Vector2(r + 0.02, 0.0), Vector2(r + 0.06, 0.06), Vector2(r + 0.04, rim * 0.6), Vector2(r - 0.05, rim + 0.04), Vector2(r - 0.3, rim + 0.08),
		Vector2(r - 0.62, rim + 0.04), Vector2(r - 0.8, rim - 0.06), Vector2(r - 0.9, floor_y + 0.06)]), yel, 64)
	var rings := [[r - 0.9, floor_y + 0.06, blue], [r - 1.6, floor_y + 0.02, blue.lightened(0.16)], [r - 2.1, floor_y - 0.01, blue], [2.4, floor_y - 0.05, Color("dfe6ee")],
		[1.9, floor_y - 0.06, blue], [0.9, floor_y - 0.08, Color("d8453a")], [0.0, floor_y - 0.09, Color("d8453a")]]
	for i in rings.size() - 1:
		var a: Array = rings[i]; var b: Array = rings[i + 1]
		kp.lathe(c, PackedVector2Array([Vector2(float(a[0]), float(a[1])), Vector2(float(b[0]), float(b[1]))]), a[2], 64)
	var star := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + TAU * i / 10.0; var rs := 0.8 if i % 2 == 0 else 0.34; star.push_back(Vector2(c.x + cos(a) * rs, c.z + sin(a) * rs))
	_flat(kp, star, c.y + floor_y - 0.085, Color("f6e9c8"))
	for i in 32:   # (its ribs outside)
		var a := TAU * (i + 0.5) / 32.0; var o := Vector3(cos(a), 0.0, sin(a))
		_obox("plastic", c + o * (r + 0.07) + Vector3(0, rim * 0.34, 0), o, Vector3.UP, Vector3(0.05, rim * 0.3, 0.09), yel.darkened(0.08))

# ---------------- the middle: the sofa and its chaise, the floor cushions, its blanket, the console table behind it ----------------
## a cushion as RoomKit.cushion's (lo .. hi, 'edge' its squareness, 'top_e' its round over its top), its top sagging 'sag' at its
## middle (sat in)
func _sag(kt: RoomKit, lo: Vector3, hi: Vector3, col: Color, sag: float, edge := 0.22, top_e := 0.42, pinch := 0.16, n := 12) -> void:
	var c := (lo + hi) * 0.5; var h := (hi - lo) * 0.5; var sn := n * 4; var rows := []; var uvs := []
	for j in n + 1:
		var ph := PI * (1.0 - float(j) / n); var sp := maxf(sin(ph), 0.0); var cp := cos(ph)
		var ry := signf(cp) * pow(absf(cp), top_e); var rr := pow(sp, top_e); var row := PackedVector3Array(); var ur := PackedVector2Array()
		for i in sn + 1:
			var t := TAU * i / sn; var ct := cos(t); var st := sin(t)
			var x := signf(ct) * pow(absf(ct), edge) * rr; var z := signf(st) * pow(absf(st), edge) * rr
			var y := ry * (1.0 - pinch * x * x * z * z) * h.y - sag * maxf(ry, 0.0) * (1.0 - x * x) * (1.0 - z * z)
			var p := Vector3(c.x + x * h.x, maxf(c.y + y, lo.y), c.z + z * h.z)
			row.push_back(p); ur.push_back(Vector2(p.x, p.z + (p.y - lo.y) * 0.6))
		rows.push_back(row); uvs.push_back(ur)
	kt.grid(rows, col, uvs)
## the piping round a cushion's seam (its middle height; its outline RoomKit.cushion's for 'edge')
func _seam(kt: RoomKit, lo: Vector3, hi: Vector3, col: Color, edge: float, r := 0.08, segs := 40, sides := 5) -> void:
	var c := (lo + hi) * 0.5; var h := (hi - lo) * 0.5; var ring := PackedVector3Array()
	for j in segs + 1:
		var t := TAU * j / segs; var ct := cos(t); var st := sin(t)
		ring.push_back(Vector3(c.x + signf(ct) * pow(absf(ct), edge) * h.x * 0.995, c.y, c.z + signf(st) * pow(absf(st), edge) * h.z * 0.995))
	kt.tube(ring, r, col, sides)
## a cushion's face tufted (the sofa's back): a sheet over w (aw, its half width) by h (ah, its half height) about c, standing out
## along t (its full thickness at its middle, none at its seam round its edge, square but for its rounded border), its buttons
## (in -1 .. 1 of w and h) sunk 'dent' of it in, a velvet button in each, its seam piped (aw x ah must point back against t)
func _tufted(kt: RoomKit, c: Vector3, aw: Vector3, ah: Vector3, t: Vector3, col: Color, buttons: Array, dent: float, NU := 24, NV := 16) -> void:
	var wl := aw.length(); var hl := ah.length(); var rows := []; var dims := []
	var F := func(s: float) -> float: return pow(maxf(1.0 - pow(absf(s), 6.0), 0.0), 0.3)
	for j in NV + 1:
		var v := sin(PI * 0.5 * (2.0 * j / NV - 1.0)); var row := PackedVector3Array(); var dr := []
		for i in NU + 1:
			var u := sin(PI * 0.5 * (2.0 * i / NU - 1.0)); var f: float = float(F.call(u)) * float(F.call(v)); var dim := 0.0
			for b: Vector2 in buttons:
				var dx := (u - b.x) * wl; var dy := (v - b.y) * hl; dim += exp(-(dx * dx + dy * dy) / 0.55)
			dim = minf(dim, 1.0); row.push_back(c + aw * u + ah * v + t * (f * (1.0 - dent * dim))); dr.push_back(dim)
		rows.push_back(row); dims.push_back(dr)
	kt.grid(rows, func(r: int, q: int) -> Color: return col.darkened(0.24 * float(dims[r][q])))
	var tn := t.normalized(); var br := Vector3(0.19, 0.19, 0.19) - tn.abs() * 0.1
	for b: Vector2 in buttons:
		var f: float = float(F.call(b.x)) * float(F.call(b.y))
		kt.ball(c + aw * b.x + ah * b.y + t * (f * (1.0 - dent)) + tn * 0.03, br, col.darkened(0.42), 6, 4)
	var ring := PackedVector3Array()
	for j in 65:
		var a := TAU * j / 64.0; var ca := cos(a); var sa := sin(a)
		var u := signf(ca) * pow(absf(ca), 0.12); var v := signf(sa) * pow(absf(sa), 0.12)
		ring.push_back(c + aw * u + ah * v + t * (float(F.call(u)) * float(F.call(v))))
	kt.tube(ring, 0.075, col.darkened(0.2), 5)

## the terracotta velvet sofa and its chaise (ToyLiving's boxes: its seat x0 + 4 .. x1 - 4 by z0 .. back_z on legs 'legs' high up to
## 'seat', its back along its south side (back_z .. z1) up to 'back', its arms at its two ends up to 'arm'; the chaise Ch up to
## 'seat'): its base, its three seat cushions and the chaise's long one sagging a little in their middles (sat in), its back's three
## cushions tufted (six buttons each sunk in, eighteen), its back's frame rolled over at its top, its rolled arms and their
## scrolled fronts, piping along its seams and round its foot, its six walnut legs in brass shoes
func sofa(x0: float, z0: float, x1: float, z1: float, back_z: float, Ch: Array, legs: float, seat: float, arm: float, back: float) -> void:
	if not live(): return
	var col := TERRACOTTA_C; var kv := k("velvet"); var y0 := legs + 0.05; var aw := 4.0; var sy := seat - 1.6
	var cx0: float = Ch[0]; var cz0: float = Ch[1]; var cx1: float = Ch[2]; var cz1: float = Ch[3]
	kv.box(Vector3(x0 + aw - 0.1, y0, z0 + 0.06), Vector3(x1 - aw + 0.1, sy + 0.05, back_z + 0.6), col.darkened(0.1), 0, 0.22)
	kv.box(Vector3(cx0 + 0.06, y0, cz0 + 0.06), Vector3(cx1 - 0.06, sy + 0.05, cz1 + 0.6), col.darkened(0.1), 0, 0.22)
	var cuts := [x0 + aw, lerpf(x0 + aw, x1 - aw, 1.0 / 3.0), lerpf(x0 + aw, x1 - aw, 2.0 / 3.0), x1 - aw]
	for i in 3:   # (its seat's three cushions, its back's three over them)
		var xa: float = cuts[i]; var xb: float = cuts[i + 1]
		var lo := Vector3(xa + 0.05, sy, z0 + 0.04); var hi := Vector3(xb - 0.05, seat + 0.1, back_z + 0.3)
		_sag(kv, lo, hi, col, 0.12, 0.2, 0.42, 0.16, 10); _seam(kv, lo, hi, col.darkened(0.22), 0.2)
		var hw := (xb - xa) * 0.5 - 0.08; var yb := seat - 0.05; var yt := back - 0.3; var bts := []
		for row in 2:
			for q in 3: bts.push_back(Vector2(-0.56 + q * 0.56, -0.2 + row * 0.5))
		_tufted(kv, Vector3((xa + xb) * 0.5, (yb + yt) * 0.5, back_z + 0.68), Vector3(hw, 0, 0), Vector3(0, (yt - yb) * 0.5, 0), Vector3(0, 0, -1.05), col.lightened(0.02), bts, 0.3)
	var lo_c := Vector3(cx0 + 0.05, sy, cz0 + 0.05); var hi_c := Vector3(cx1 - 0.05, seat + 0.1, cz1 + 0.2)
	_sag(kv, lo_c, hi_c, col, 0.12, 0.18, 0.42, 0.14, 12); _seam(kv, lo_c, hi_c, col.darkened(0.22), 0.18)
	# its back's frame, rolled over at its top, from end to end
	var bd := z1 - back_z - 0.7; var bh := back - y0
	var bs := [Vector2(0.0, 0.0), Vector2(bd, 0.0), Vector2(bd, bh - 1.5), Vector2(bd - 0.15, bh - 0.6), Vector2(bd - 0.6, bh - 0.1), Vector2(bd - 1.3, bh + 0.02),
		Vector2(1.0, bh + 0.02), Vector2(0.4, bh - 0.15), Vector2(0.06, bh - 0.6), Vector2(0.0, bh - 1.4)]
	var bc := bs.duplicate(); bc.push_back(bs[0])
	_run("velvet", Vector3(x0, 0, z1), Vector3(x1, 0, z1), Vector3(0, 0, -1), bc, col.darkened(0.03), y0)
	_lcap("velvet", Vector3(x0, 0, z1), Vector3(0, 0, -1), Vector3(-1, 0, 0), bs, col.darkened(0.08), y0)
	_lcap("velvet", Vector3(x1, 0, z1), Vector3(0, 0, -1), Vector3(1, 0, 0), bs, col.darkened(0.08), y0)
	# its arms (the armchair's section, wider), their scrolled fronts toward the room, piped
	var arm_s := PackedVector2Array()
	for q: Vector2 in ARM: arm_s.push_back(Vector2(q.x, q.y * (arm - y0) / 9.7))
	var closed := Array(arm_s); closed.push_back(arm_s[0])
	for s: Array in [[x0, Vector3(aw / 2.5, 0, 0)], [x1, Vector3(-aw / 2.5, 0, 0)]]:
		var ax_: float = s[0]; var o: Vector3 = s[1]; var fz := z0 + 0.16
		_run("velvet", Vector3(ax_, 0, fz), Vector3(ax_, 0, z1 - 0.3), o, closed, col, y0)
		_lcap("velvet", Vector3(ax_, 0, fz), o, Vector3(0, 0, -1), Array(arm_s), col.darkened(0.06), y0)
		var ins: Array = Geometry2D.offset_polygon(arm_s, -0.16)
		if ins.is_empty(): continue
		var inset := _ccw(ins[0]); var ic := Array(inset); ic.push_back(inset[0])
		_run("velvet", Vector3(ax_, 0, fz - 0.13), Vector3(ax_, 0, fz), o, ic, col.lightened(0.03), y0)
		_lcap("velvet", Vector3(ax_, 0, fz - 0.13), o, Vector3(0, 0, -1), Array(inset), col.lightened(0.04), y0)
		var pipe := PackedVector3Array()
		for q: Vector2 in ic: pipe.push_back(Vector3(ax_ + o.x * q.x, y0 + q.y, fz - 0.13))
		kv.tube(pipe, 0.055, col.darkened(0.2), 6)
	# the welt round its foot, its six legs
	# (the welt follows its foot: the chaise, the seat's front, the arms' faces (their scrolls overhang them), the back)
	var fy := y0 + 0.1; var e := 0.06; var af := aw / 2.5 * 0.3 + 0.02; var zf := z1 - bd
	kv.tube(PackedVector3Array([Vector3(cx0 + e, fy, cz0 + e), Vector3(cx1 - e, fy, cz0 + e), Vector3(cx1 - e, fy, z0 + e), Vector3(x1 - af, fy, z0 + e),
		Vector3(x1 - af, fy, zf), Vector3(x1 - e, fy, zf), Vector3(x1 - e, fy, z1 - e), Vector3(x0 + e, fy, z1 - e), Vector3(x0 + e, fy, zf), Vector3(x0 + af, fy, zf),
		Vector3(x0 + af, fy, z0 + e), Vector3(cx0 + e, fy, z0 + e), Vector3(cx0 + e, fy, cz0 + e)]), 0.1, col.darkened(0.22), 6)
	for p: Vector2 in [Vector2(x0 + 1.0, z1 - 1.0), Vector2((x0 + x1) * 0.5, z1 - 1.0), Vector2(x1 - 1.0, z1 - 1.0), Vector2(x1 - 1.0, z0 + 1.0), Vector2(cx0 + 1.0, cz0 + 1.0), Vector2(cx1 - 1.0, cz0 + 1.0)]:
		k("walnut").cyl(Vector3(p.x, 0.16, p.y), 0.3, 0.42, legs - 0.11, WALNUT_C, 16, false)
		k("brass").cyl(Vector3(p.x, 0.0, p.y), 0.31, 0.31, 0.18, BRASS_C, 16, true)

## a folded throw's sides: its row across it (its first and last point its edges) given a point under each edge on 'floor_y'
## (the folds stacked on what they lie on, seen from the side), or none (a point on each edge again) where it hangs free
func _fold_sides(row: PackedVector3Array, stacked: bool, floor_y: float) -> PackedVector3Array:
	var a := row[0]; var b := row[row.size() - 1]
	if stacked: a.y = floor_y + 0.004; b.y = floor_y + 0.004
	var out := PackedVector3Array([a]); out.append_array(row); out.push_back(b); return out

## the floor cushions heaped up to the chaise from the rug (ToyLiving's steps under them: n from z0 to z1, 'top' high, 6 wide
## about x): each step a velvet floor cushion on the one under it, each running on under the ones over it (and a little under the
## chaise), their colours the room's
const FC_CS := [Color("2e5753"), Color("c9972f"), Color("8c2f2a"), Color("26355e"), Color("a4503a"), Color("5b3a5e"), Color("3c5f6e")]
func floor_cushions(x: float, z0: float, z1: float, n: int, top: float) -> void:
	if not live(): return
	var run := (z1 - z0) / n; var rise := top / n; var kv := k("velvet")
	for b in n:
		var za := z0 + b * run; var zb := clampf(za + 6.2, z1 + 0.4, z1 + 1.0); var y0 := b * rise
		var sx := (_h(b, 11.0) - 0.5) * 0.3; var col: Color = FC_CS[b % FC_CS.size()]
		var lo := Vector3(x - 3.1 + sx, y0 - 0.02, za + 0.02); var hi := Vector3(x + 3.1 + sx, y0 + rise + 0.03, zb)
		kv.cushion(lo, hi, col, 0.16, 0.5, 0.15, 6)
		_seam(kv, lo, hi, col.darkened(0.25), 0.16, 0.05, 24, 4)

## the knitted blanket folded up the sofa's back (ToyLiving's steps under it: n from z0 to z1, y0 to y1, 6 wide about x): its folds
## over each step soft at their noses, its edges drooping over their sides, over the back's top and hanging down behind it, its
## fringe
func blanket_folds(x: float, z0: float, z1: float, n: int, y0: float, y1: float) -> void:
	if not live(): return
	var run := (z1 - z0) / n; var rise := (y1 - y0) / n; var hw := 3.0; var prof := []
	prof.push_back(Vector2(z0 - 0.5, y0 + 0.03))
	for i in n:
		var za := z0 + i * run; var yt := y0 + (i + 1) * rise
		prof.push_back(Vector2(za - 0.05, yt - 0.16)); prof.push_back(Vector2(za + 0.07, yt + 0.04)); prof.push_back(Vector2(za + run - 0.07, yt + 0.05))
	for q: Vector2 in [Vector2(z1 + 0.6, y1 + 0.12), Vector2(z1 + 1.6, y1 + 0.14), Vector2(z1 + 2.7, y1 + 0.12), Vector2(z1 + 3.5, y1 - 0.04), Vector2(z1 + 4.0, y1 - 0.6),
		Vector2(z1 + 4.14, y1 - 2.0), Vector2(z1 + 4.13, y1 - 3.8), Vector2(z1 + 4.12, y1 - 5.0)]:
		prof.push_back(q)
	var rows := []; var NX := 12
	for pi_ in prof.size():
		var q: Vector2 = prof[pi_]; var row := PackedVector3Array()
		for j in NX + 1:
			var u := float(j) / NX; var xx := x - hw - 0.05 + u * (2.0 * hw + 0.1); var edge := pow(absf(u - 0.5) * 2.0, 6.0)
			row.push_back(Vector3(xx, q.y - 0.32 * edge + 0.03 * sin(pi_ * 1.3 + u * 9.0), q.x))
		row = _fold_sides(row, q.x <= z1 + 0.02, y0)
		rows.push_back(row)
	var bc := Color("c99a3c")
	k("knit").grid(rows, func(r: int, c: int) -> Color: return bc.darkened(0.08 * float(r % 3 == 0) + 0.06 * absf(float(clampi(c - 1, 0, NX)) / NX - 0.5) + (0.1 if c == 0 or c == NX + 2 else 0.0)), [], true)
	var last: Vector2 = prof[prof.size() - 1]
	for j in 14:
		var xx := x - hw + 0.2 + j * (2.0 * hw - 0.4) / 13.0
		k("knit").tube(PackedVector3Array([Vector3(xx, last.y + 0.05, last.x), Vector3(xx + 0.04, last.y - 0.75, last.x + 0.04)]), 0.05, bc.darkened(0.1), 5)

## the console table behind the sofa (ToyLiving's top, 'top' - 1 .. 'top', and its four legs' rounds): walnut, its top's edge eased,
## its apron with three drawers toward the south (brass bail pulls), its four legs square and tapered, in brass shoes
func console_table(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var kw := k("walnut"); var wc := WALNUT_C.lightened(0.04); var cx := (x0 + x1) * 0.5; var cz := (z0 + z1) * 0.5
	_plate(kw, Vector3(cx, 0.0, cz), (x1 - x0) * 0.5, (z1 - z0) * 0.5, 0.2, top - 0.45, top + 0.02, wc, 0.1, true)
	var ay0 := top - 1.0; var ay1 := top - 0.45; var kb := k("brass")
	kw.box(Vector3(x0 + 0.35, ay0, z0 + 0.35), Vector3(x1 - 0.35, ay1, z1 - 0.35), wc.darkened(0.1), 0, 0.04)
	var nd := 3; var dw := (x1 - x0 - 3.0) / nd; var fz := z1 - 0.35; var py := (ay0 + ay1) * 0.5
	for i in nd:
		var a := x0 + 1.5 + i * dw + 0.12; var b := a + dw - 0.24; var m := (a + b) * 0.5
		kw.box(Vector3(a, ay0 + 0.07, fz - 0.03), Vector3(b, ay1 - 0.05, fz + 0.05), wc.lightened(0.06), 0, 0.025, Vector2(a * 0.31, 0.0))
		kb.tube(_curve([Vector3(m - 0.9, py + 0.06, fz + 0.07), Vector3(m - 0.8, py - 0.12, fz + 0.15), Vector3(m, py - 0.2, fz + 0.19), Vector3(m + 0.8, py - 0.12, fz + 0.15),
			Vector3(m + 0.9, py + 0.06, fz + 0.07)], 4), 0.032, BRASS_C, 6)
		for sg: float in [-1.0, 1.0]:
			_olathe("brass", Vector3(m + sg * 0.9, py + 0.06, fz + 0.05), Vector3(0, 0, 1), PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.11, 0.05), Vector2(0.06, 0.08), Vector2(0.0, 0.1)]), BRASS_C, 10)
	for p: Vector2 in [Vector2(x0 + 0.8, z0 + 0.8), Vector2(x1 - 0.8, z0 + 0.8), Vector2(x0 + 0.8, z1 - 0.8), Vector2(x1 - 0.8, z1 - 0.8)]:
		kw.lathe(Vector3(p.x, 0.22, p.y), PackedVector2Array([Vector2(0.28, 0.0), Vector2(0.52, ay0 - 0.2)]), wc.darkened(0.05), 4, false, PI * 0.25, PI * 0.25 + TAU)
		kb.lathe(Vector3(p.x, 0.0, p.y), PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.3, 0.24), Vector2(0.27, 0.26)]), BRASS_C, 4, false, PI * 0.25, PI * 0.25 + TAU)

## the fruit bowl on the console table (ToyLiving's tiers round it): a footed bowl of green-glazed stoneware, apples (a red and a
## green), two oranges, a pear, grapes hanging over its rim, a banana over the top
func fruit_bowl(at: Vector3) -> void:
	if not live(): return
	k("ceramic").lathe(at, PackedVector2Array(FRUIT_BOWL), Color("5f7f5a"), 32)
	var c := at + Vector3(0, 0.74, 0); var ks := k("satin")
	var APPLE := [Vector2(0.0, 0.1), Vector2(0.3, 0.02), Vector2(0.6, 0.08), Vector2(0.85, 0.3), Vector2(0.98, 0.62), Vector2(0.98, 0.95), Vector2(0.88, 1.25),
		Vector2(0.66, 1.45), Vector2(0.38, 1.5), Vector2(0.16, 1.44), Vector2(0.0, 1.36)]
	for ap: Array in [[Vector3(-0.55, 0.02, 0.35), 0.52, Color("b8312a")], [Vector3(0.5, 0.04, 0.45), 0.5, Color("8fb04a")]]:
		var r: float = ap[1]; var base: Vector3 = c + (ap[0] as Vector3); var prof := PackedVector2Array()
		for q: Vector2 in APPLE: prof.push_back(q * r)
		ks.lathe(base, prof, ap[2], 24)
		k("bark").tube(PackedVector3Array([base + Vector3(0, r * 1.3, 0), base + Vector3(0.04, r * 1.62, 0.02)]), 0.035, Color("5a3d22"), 5)
	var ko := k("sponge")
	ko.ball(c + Vector3(0.15, 0.5, -0.6), Vector3(0.5, 0.47, 0.5), Color("e8822a"), 16, 10)
	ko.ball(c + Vector3(-0.2, 1.2, -0.05), Vector3(0.47, 0.45, 0.47), Color("ec8a2c"), 16, 10)
	var pear := PackedVector2Array()
	for q: Vector2 in [Vector2(0.0, 0.05), Vector2(0.35, 0.0), Vector2(0.62, 0.12), Vector2(0.72, 0.38), Vector2(0.66, 0.64), Vector2(0.48, 0.88), Vector2(0.36, 1.1),
		Vector2(0.3, 1.3), Vector2(0.18, 1.42), Vector2(0.0, 1.45)]: pear.push_back(q * 0.85)
	_olathe("satin", c + Vector3(0.8, 0.1, -0.3), Vector3(0.22, 1.0, -0.1), pear, Color("bcb04a"), 20)
	var kg := k("glass")   # (the grapes: a bunch hanging out over the rim)
	var g0 := c + Vector3(-1.2, 0.62, -0.55)
	for i in 22:
		var t := float(i) / 21.0; var a := TAU * _h(i, 31.0); var rad := 0.34 * (1.0 - t) + 0.06
		kg.ball(g0 + Vector3(-0.35 * t + cos(a) * rad, -1.0 * t, sin(a) * rad * 0.8), Vector3(0.15, 0.17, 0.15), Color("4a2347").lightened(0.1 * _h(i, 32.0)), 7, 4)
	k("bark").tube(_curve([g0 + Vector3(0.5, 0.2, 0.1), g0 + Vector3(0.1, 0.2, 0.0), g0 + Vector3(-0.2, -0.3, 0.0)], 4), 0.04, Color("6a5233"), 5)
	var ban := _curve([c + Vector3(-0.95, 1.0, 0.75), c + Vector3(-0.3, 1.35, 0.55), c + Vector3(0.4, 1.38, 0.3), c + Vector3(0.95, 1.18, -0.05)], 4)
	var br := PackedFloat32Array()
	for i in ban.size(): br.push_back(0.07 + 0.15 * sin(PI * float(i) / (ban.size() - 1)))
	ks.tube(ban, br, Color("e8c84a"), 6, true)

# ---------------- south: the piano, its bench, its books ----------------
## a gilt line round a panel's face (its corners in order), a hair proud of it
func _gilt(cs: Array, r := 0.028) -> void:
	var loop := PackedVector3Array()
	for q: Vector3 in cs: loop.push_back(q)
	loop.push_back(cs[0]); k("brass").tube(loop, r, GILT_C, 5)
## a candle standing at 'at' (h tall, r round): its wax a little melted round its wick, a run of wax down its side, its wick (its
## flame: LivingFx, from flames)
func _candle(at: Vector3, h: float, r: float) -> void:
	var ki := k("ivory")
	ki.lathe(at, PackedVector2Array([Vector2(r, 0.0), Vector2(r, h - 0.1), Vector2(r * 0.96, h - 0.03), Vector2(r * 0.8, h), Vector2(r * 0.45, h - 0.05),
		Vector2(0.03, h - 0.08), Vector2(0.0, h - 0.08)]), IVORY_C, 16)
	var a := 0.7 + _h(at.x, at.z) * 4.0; var d := Vector3(cos(a), 0.0, sin(a))
	ki.ball(at + d * r * 0.98 + Vector3(0.0, h - 0.32, 0.0), Vector3(0.05, 0.24, 0.05), IVORY_C.darkened(0.04), 8, 5)
	k("lacquer").tube(_curve([at + Vector3(0.0, h - 0.09, 0.0), at + Vector3(0.012, h + 0.02, 0.0), at + Vector3(0.03, h + 0.1, 0.01)], 3), 0.014, LACQUER_C, 4)
	flames.push_back(at + Vector3(0.03, h + 0.3, 0.01))

## the upright piano (ToyLiving.PIANO; its keys over KEYS at keys_y, their meshes white_key and black_key; its top 'top'): black
## lacquer and gilt lines. Its plinth; its sides a hand proud of its kneeboard's raised panel; its three brass pedals out of their
## slot in the brass plate; its front legs turned on their toe blocks under the keybed's ends; the keybed and its key slip with a
## gilt line, the red felt along the keys' front; its cheeks, their fronts scrolled; behind the keys the nameboard and the maker's
## gilt mark on it; over them the upper door's two raised panels framed in gilt, the music desk on its ledge with the waltz on it
## open at its first two pages, their paper bowed (LivingTex.sheet_music: its own first eight bars), the two brass candle sconces
## swung out (their flames: LivingFx); its top's moulded edge and its lid. Its back is against the wall
func piano(x0: float, z0: float, x1: float, z1: float, Kk: Array, keys_y: float, top: float) -> void:
	if not live(): return
	var L := LACQUER_C; var kl := k("lacquer"); var kx0: float = Kk[0]; var kz0: float = Kk[1]; var kx1: float = Kk[2]; var kz1: float = Kk[3]
	var zl := 62.0; var bed0 := 9.2; var bed1 := keys_y - 1.2; var cx := (x0 + x1) * 0.5
	# the plinth, the lower sides, the kneeboard and its raised panel in its gilt frame
	kl.box(Vector3(x0, 0.0, zl - 0.25), Vector3(x1, 0.55, z1), L, 0, 0.06, Vector2.ZERO, 16)
	for s: Array in [[x0, x0 + 1.0], [x1 - 1.0, x1]]:
		kl.box(Vector3(s[0], 0.55, zl - 0.12), Vector3(s[1], bed0, z1), L, 1, 0.05, Vector2.ZERO, 16)
		kl.box(Vector3(s[0], bed0, 62.9), Vector3(s[1], 12.4, z1), L, 1, 0.03, Vector2.ZERO, 16)
		kl.box(Vector3(s[0], 12.4, z0 - 0.02), Vector3(s[1], top - 0.55, z1), L, 1, 0.05, Vector2.ZERO, 16)
	kl.box(Vector3(x0 + 1.0, 0.55, zl), Vector3(x1 - 1.0, bed0, z1), L.lightened(0.02), 1, 0.0, Vector2.ZERO, 1 | 2 | 16)
	var px0 := x0 + 2.6; var px1 := x1 - 2.6; var py0 := 2.3; var py1 := 8.1
	kl.box(Vector3(px0, py0, zl - 0.1), Vector3(px1, py1, zl), L.lightened(0.05), 1, 0.08, Vector2(1.7, 0.0), 16)
	var gz := zl - 0.03
	_gilt([Vector3(px0 - 0.3, py0 - 0.3, gz), Vector3(px1 + 0.3, py0 - 0.3, gz), Vector3(px1 + 0.3, py1 + 0.3, gz), Vector3(px0 - 0.3, py1 + 0.3, gz)])
	# the pedals: the brass plate, their slot, the three of them
	k("brass").box(Vector3(cx - 3.0, 0.62, zl - 0.06), Vector3(cx + 3.0, 1.62, zl), BRASS_C.darkened(0.12), 0, 0.03, Vector2.ZERO, 16)
	kl.quad(Vector3(cx - 2.4, 0.78, zl - 0.065), Vector3(cx + 2.4, 0.78, zl - 0.065), Vector3(cx + 2.4, 1.42, zl - 0.065), Vector3(cx - 2.4, 1.42, zl - 0.065), Vector3.FORWARD, Color(0.012, 0.011, 0.01))
	var ped := PackedVector2Array([Vector2(-0.12, 0.0), Vector2(0.12, 0.0), Vector2(0.12, 0.6), Vector2(0.2, 0.95), Vector2(0.29, 1.3), Vector2(0.28, 1.5),
		Vector2(0.22, 1.66), Vector2(0.12, 1.74), Vector2(0.0, 1.76), Vector2(-0.12, 1.74), Vector2(-0.22, 1.66), Vector2(-0.28, 1.5), Vector2(-0.29, 1.3),
		Vector2(-0.2, 0.95), Vector2(-0.12, 0.6)])
	for i in 3:
		var tilt := -0.08; xf = Transform3D(Basis(Vector3.RIGHT, Vector3(0, sin(-tilt), -cos(tilt)), Vector3(0, cos(tilt), sin(-tilt))), Vector3(cx + (i - 1) * 1.6, 0.92, zl - 0.05))
		k("brass").extrude(ped, 0.13, BRASS_C.lightened(0.06)); _un()
	# the front legs: their toe blocks, their turned columns, a gilt ring at each neck
	for lx: float in [x0 + 1.0, x1 - 1.0]:
		kl.box(Vector3(lx - 0.85, 0.0, 55.75), Vector3(lx + 0.85, 0.45, 57.5), L, 0, 0.1)
		kl.lathe(Vector3(lx, 0.45, 56.6), PackedVector2Array([Vector2(0.74, 0.0), Vector2(0.74, 0.3), Vector2(0.62, 0.42), Vector2(0.68, 0.56), Vector2(0.58, 0.7),
			Vector2(0.46, 0.9), Vector2(0.44, 2.4), Vector2(0.5, 4.2), Vector2(0.48, 6.0), Vector2(0.42, 7.3), Vector2(0.55, 7.45), Vector2(0.55, 7.62), Vector2(0.44, 7.72),
			Vector2(0.48, 7.9), Vector2(0.7, 8.3), Vector2(0.82, 8.5), Vector2(0.82, bed0 - 0.45)]), L, 24)
		_torus("brass", Vector3(lx, 0.45 + 7.535, 56.6), Vector3.UP, 0.555, 0.035, GILT_C, 24)
	# the keybed and its key slip, its gilt line; the red felt along the keys' front
	kl.box(Vector3(kx0, bed0, kz0), Vector3(kx1, bed1, 63.0), L, 0, 0.04)
	k("brass").box(Vector3(kx0 + 0.3, bed0 + 0.5, kz0 - 0.02), Vector3(kx1 - 0.3, bed0 + 0.56, kz0 + 0.01), GILT_C, 0, 0.0, Vector2.ZERO, 8 | 16)
	k("felt").box(Vector3(kx0, bed1, kz0 + 0.12), Vector3(kx1, bed1 + 0.05, kz0 + 0.5), Color("8c2f2a"), 0, 0.0, Vector2.ZERO, 8)
	# the cheeks: their outline (from 63 forward to 55.6, its front scrolled), run across; a gilt line round each outer face
	var ch := [Vector2(0.0, bed0), Vector2(7.15, bed0), Vector2(7.35, bed0 + 0.15), Vector2(7.4, bed0 + 0.4), Vector2(7.4, 11.3), Vector2(7.3, 11.75),
		Vector2(7.05, 12.1), Vector2(6.7, 12.32), Vector2(6.3, 12.4), Vector2(0.0, 12.4)]
	var chc := ch.duplicate(); chc.push_back(ch[0])
	var ins: Array = Geometry2D.offset_polygon(PackedVector2Array(ch), -0.32)
	for s: Array in [[x0, kx0, -1.0], [kx1, x1, 1.0]]:
		var a: float = s[0]; var b: float = s[1]; var o: float = s[2]; var face := a if o < 0.0 else b; var inner := b if o < 0.0 else a
		_run("lacquer", Vector3(a, 0, 63.0), Vector3(b, 0, 63.0), Vector3(0, 0, -1), chc, L)
		_lcap("lacquer", Vector3(face, 0, 63.0), Vector3(0, 0, -1), Vector3(o, 0, 0), ch, L.lightened(0.02))
		_lcap("lacquer", Vector3(inner, 0, 63.0), Vector3(0, 0, -1), Vector3(-o, 0, 0), ch, L.lightened(0.02))
		if not ins.is_empty():
			var loop := PackedVector3Array()
			for q: Vector2 in _ccw(ins[0]): loop.push_back(Vector3(face + o * 0.012, q.y, 63.0 - q.x))
			loop.push_back(loop[0]); k("brass").tube(loop, 0.026, GILT_C, 5)
	# the nameboard (the fallboard folded back) and the maker's gilt mark on it
	kl.box(Vector3(kx0, bed1 + 0.25, kz1), Vector3(kx1, 12.6, kz1 + 0.9), L.lightened(0.03), 0, 0.12)
	for g: Array in [[-1.5, -0.55], [-0.42, 0.62], [0.74, 1.5]]:
		k("brass").box(Vector3(cx + g[0], 11.9, kz1 - 0.025), Vector3(cx + g[1], 12.02, kz1 + 0.01), GILT_C, 0, 0.0, Vector2.ZERO, 16)
	k("brass").box(Vector3(cx - 0.9, 11.72, kz1 - 0.02), Vector3(cx + 0.9, 11.75, kz1 + 0.01), GILT_C.darkened(0.1), 0, 0.0, Vector2.ZERO, 16)
	# the upper door: its two raised panels framed in gilt, the music desk between them
	var fz := z0 + 0.15
	kl.box(Vector3(x0 + 1.0, 12.4, fz), Vector3(x1 - 1.0, top - 0.55, z1), L.lightened(0.02), 1, 0.0, Vector2(0.8, 0.0), 1 | 2 | 16)
	for s: Array in [[x0 + 1.9, cx - 6.0], [cx + 6.0, x1 - 1.9]]:
		var a: float = s[0]; var b: float = s[1]
		kl.box(Vector3(a, 13.4, fz - 0.12), Vector3(b, 17.9, fz), L.lightened(0.05), 1, 0.1, Vector2(a * 0.3, 0.0), 16)
		_gilt([Vector3(a - 0.28, 13.12, fz - 0.02), Vector3(b + 0.28, 13.12, fz - 0.02), Vector3(b + 0.28, 18.18, fz - 0.02), Vector3(a - 0.28, 18.18, fz - 0.02)])
	kl.box(Vector3(cx - 5.2, 12.95, z0 - 0.75), Vector3(cx + 5.2, 13.2, fz), L, 0, 0.05)
	kl.box(Vector3(cx - 5.2, 13.2, z0 - 0.75), Vector3(cx + 5.2, 13.42, z0 - 0.64), L, 0, 0.03)
	var up := Vector3(0.0, 4.1, 0.6).normalized(); var dc := Vector3(cx, 15.25, z0 - 0.3); var dn := Vector3.RIGHT.cross(up)   # (its face's way out: -dn)
	_obox("lacquer", dc, Vector3.RIGHT, up, Vector3(5.1, 2.05, 0.06), L.lightened(0.03))
	var gf := dc - dn * 0.075
	_gilt([gf + Vector3(-4.8, 0, 0) - up * 1.78, gf + Vector3(4.8, 0, 0) - up * 1.78, gf + Vector3(4.8, 0, 0) + up * 1.78, gf + Vector3(-4.8, 0, 0) + up * 1.78], 0.022)
	# the waltz open on it: two pages, each bowed a little from the book's spine
	var ks := k("sheet"); var pw := 3.7; var ph := pw * 512.0 / 384.0; var pb := dc - dn * 0.1 - up * 1.98
	for side: float in [-1.0, 1.0]:
		var rows := []; var uvs := []; var NU := 8; var NV := 4
		for j in NV + 1:
			var v := float(j) / NV; var row := PackedVector3Array(); var ur := PackedVector2Array()
			for i in NU + 1:
				var u := float(i) / NU; var along := 0.08 + u * pw; var bow := 0.16 * sin(PI * minf(u * 1.4, 1.0)) * (1.0 - 0.3 * v)
				row.push_back(pb + Vector3.RIGHT * side * along - dn * bow + up * (v * ph))
				ur.push_back(Vector2(u if side > 0.0 else 1.0 - u, 1.0 - v))
			rows.push_back(row); uvs.push_back(ur)
		if side < 0.0:   # (its rows' points run from the spine out to the left: turned round so its face looks out)
			for j in rows.size():
				var rr: PackedVector3Array = rows[j]; rr.reverse(); rows[j] = rr; var uu: PackedVector2Array = uvs[j]; uu.reverse(); uvs[j] = uu
		ks.grid(rows, Color(1, 1, 1), uvs)
	# the candle sconces, swung out from the panels by its ends
	for s: Array in [[x0 + 3.0, -1.0], [x1 - 3.0, 1.0]]:
		var sx: float = s[0]; var o: float = s[1]
		_olathe("brass", Vector3(sx, 15.6, fz - 0.02), Vector3(0, 0, -1), PackedVector2Array([Vector2(0.42, 0.0), Vector2(0.45, 0.04), Vector2(0.4, 0.1), Vector2(0.24, 0.16),
			Vector2(0.14, 0.24), Vector2(0.1, 0.36), Vector2(0.0, 0.4)]), BRASS_C, 16)
		var tip := Vector3(sx + o * 0.55, 15.95, z0 - 1.6)
		k("brass").tube(_curve([Vector3(sx, 15.6, fz - 0.3), Vector3(sx, 15.42, z0 - 0.55), Vector3(sx + o * 0.28, 15.34, z0 - 1.1), Vector3(sx + o * 0.5, 15.55, z0 - 1.48),
			tip], 5), 0.07, BRASS_C, 8)
		k("brass").lathe(tip, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.18, 0.02), Vector2(0.44, 0.1), Vector2(0.48, 0.16), Vector2(0.42, 0.15), Vector2(0.2, 0.12),
			Vector2(0.18, 0.12), Vector2(0.17, 0.42), Vector2(0.2, 0.46), Vector2(0.15, 0.48), Vector2(0.0, 0.48)]), BRASS_C.lightened(0.05), 20)
		_candle(tip + Vector3(0, 0.46, 0), 1.45, 0.14)
	# its top: the cove under the lid, the lid
	kl.box(Vector3(x0 - 0.12, top - 0.6, z0 - 0.15), Vector3(x1 + 0.12, top - 0.3, z1), L.lightened(0.03), 0, 0.09, Vector2.ZERO, 16)
	kl.box(Vector3(x0 - 0.25, top - 0.32, z0 - 0.3), Vector3(x1 + 0.25, top, z1), L, 0, 0.1, Vector2.ZERO, 16)

## a key of the piano, white (its node's place: its front's top middle; it runs back along +z 'depth'): ivory over a dark body, its
## front a hair rounded; the gap between it and the next 0.02 each side
static func white_key(ww: float, depth: float) -> ArrayMesh: return _part("wkey|%.3f|%.2f" % [ww, depth], &"_white_key", [ww, depth])
func _white_key(ww: float, depth: float) -> void:
	var kv := k("ivory"); var hw := ww * 0.5 - 0.02
	kv.box(Vector3(-hw, -0.42, 0.0), Vector3(hw, 0.0, depth), IVORY_C, 2, 0.035)
	kv.box(Vector3(-hw + 0.01, -1.0, 0.25), Vector3(hw - 0.01, -0.42, depth), IVORY_C.darkened(0.5), 2, 0.0, Vector2.ZERO, 4)
## a black key (its node's place: between two white keys, at their tops' level, their front): ebony, its top narrower than its
## foot, standing proud of the whites, set back from their fronts
static func black_key(ww: float, depth: float) -> ArrayMesh: return _part("bkey|%.3f|%.2f" % [ww, depth], &"_black_key", [ww, depth])
func _black_key(ww: float, depth: float) -> void:
	var kb := k("lacquer"); var w0 := ww * 0.29; var w1 := ww * 0.22; var za := depth * 0.36; var zb := depth; var y0 := -0.5; var y1 := 0.3
	var pts := [Vector3(-w0, y0, za), Vector3(w0, y0, za), Vector3(w0, y0, zb), Vector3(-w0, y0, zb), Vector3(-w1, y1, za + 0.12), Vector3(w1, y1, za + 0.12),
		Vector3(w1, y1, zb), Vector3(-w1, y1, zb)]
	var faces := [[4, 5, 6, 7, Vector3.UP], [0, 1, 5, 4, Vector3(0, 0.35, -1)], [1, 2, 6, 5, Vector3(1, 0.1, 0)], [3, 0, 4, 7, Vector3(-1, 0.1, 0)]]
	for f: Array in faces:
		var a: Vector3 = pts[f[0]]; var b: Vector3 = pts[f[1]]; var c: Vector3 = pts[f[2]]; var d: Vector3 = pts[f[3]]
		kb.quad(a, b, c, d, (f[4] as Vector3).normalized(), Color(0.06, 0.055, 0.05))
	kb.box(Vector3(-w1 + 0.01, y1 - 0.01, za + 0.14), Vector3(w1 - 0.01, y1 + 0.005, zb - 0.1), Color(0.1, 0.09, 0.085), 2, 0.0, Vector2.ZERO, 8)

## the metronome on the piano (ToyLiving's box round it; it faces the room, -z): a walnut pyramid on its plinth, the slot in its
## front with the scale in it and the pendulum's steel rod and its brass weight before it, its winding key on its side, its cap
const METRO_FOOT := Vector3(1.18, 0.28, 0.98)                 # (its foot: half its width, its height, half its depth)
const METRO_Y := Vector2(0.28, 3.3)                            # (its body from, to)
const METRO_B := [Vector2(1.08, 0.88), Vector2(0.3, 0.25)]     # (its body's half width and depth at its foot, at its top)
## the metronome's collider (ToyLiving): its foot, its body as three boxes (each as wide as the body halfway up it), its cap and
## finial; each [lo, hi]
static func metronome_boxes(at: Vector3) -> Array:
	var out: Array = [[at - Vector3(METRO_FOOT.x, 0.0, METRO_FOOT.z), at + METRO_FOOT]]
	for i in 3:
		var t := (i + 0.5) / 3.0; var hw: Vector2 = (METRO_B[0] as Vector2).lerp(METRO_B[1], t)
		var ya := lerpf(METRO_Y.x, METRO_Y.y, i / 3.0); var yb := lerpf(METRO_Y.x, METRO_Y.y, (i + 1) / 3.0)
		out.push_back([at + Vector3(-hw.x, ya, -hw.y), at + Vector3(hw.x, yb, hw.y)])
	var b1: Vector2 = METRO_B[1]
	out.push_back([at + Vector3(-b1.x - 0.04, METRO_Y.y, -b1.y - 0.04), at + Vector3(b1.x + 0.04, METRO_Y.y + 0.28, b1.y + 0.04)])
	return out
func metronome(at: Vector3) -> void:
	if not live(): return
	var W := WALNUT_C; var kw := k("walnut"); var y0 := METRO_Y.x; var y1 := METRO_Y.y; var b0: Vector2 = METRO_B[0]; var b1: Vector2 = METRO_B[1]
	kw.box(at + Vector3(-METRO_FOOT.x, 0.0, -METRO_FOOT.z), at + METRO_FOOT, W.darkened(0.08), 0, 0.06)
	var cn := func(y: float, sx: float, sz: float) -> Vector3:
		var t := (y - y0) / (y1 - y0); return at + Vector3(sx * lerpf(b0.x, b1.x, t), y, sz * lerpf(b0.y, b1.y, t))
	var sides := [[Vector2(-1, -1), Vector2(1, -1)], [Vector2(1, -1), Vector2(1, 1)], [Vector2(1, 1), Vector2(-1, 1)], [Vector2(-1, 1), Vector2(-1, -1)]]
	for s: Array in sides:
		var p: Vector2 = s[0]; var q: Vector2 = s[1]
		var a: Vector3 = cn.call(y0, p.x, p.y); var b: Vector3 = cn.call(y0, q.x, q.y); var c: Vector3 = cn.call(y1, q.x, q.y); var d: Vector3 = cn.call(y1, p.x, p.y)
		var n := (b - a).cross(d - a).normalized()
		if n.dot(Vector3((p.x + q.x) * 0.5, 0, (p.y + q.y) * 0.5)) < 0.0: n = -n
		kw.quad(a, b, c, d, n, W, Vector2(a.x + a.z, a.y), Vector2(b.x + b.z, b.y), Vector2(c.x + c.z, c.y), Vector2(d.x + d.z, d.y))
	kw.box(at + Vector3(-b1.x - 0.04, y1, -b1.y - 0.04), at + Vector3(b1.x + 0.04, y1 + 0.14, b1.y + 0.04), W.darkened(0.05), 0, 0.05)
	_olathe("brass", at + Vector3(0, y1 + 0.14, 0), Vector3.UP, PackedVector2Array([Vector2(0.16, 0.0), Vector2(0.12, 0.06), Vector2(0.06, 0.12), Vector2(0.0, 0.14)]), BRASS_C, 12)
	# its front: the slot (dark), the scale (ivory, its ticks), the rod and its weight
	var f0: Vector3 = cn.call(y0, -1.0, -1.0); var f1: Vector3 = cn.call(y0, 1.0, -1.0); var f2: Vector3 = cn.call(y1, -1.0, -1.0)
	var fn := (f1 - f0).cross(f2 - f0).normalized()
	if fn.z > 0.0: fn = -fn
	var on := func(y: float, x: float, off: float) -> Vector3:
		var t := (y - y0) / (y1 - y0); return at + Vector3(x, y, -lerpf(b0.y, b1.y, t)) + fn * off
	kw.quad(on.call(0.75, -0.5, 0.008), on.call(0.75, 0.5, 0.008), on.call(3.0, 0.17, 0.008), on.call(3.0, -0.17, 0.008), fn, W.darkened(0.62))
	k("ivory").quad(on.call(1.1, -0.11, 0.016), on.call(1.1, 0.11, 0.016), on.call(2.92, 0.07, 0.016), on.call(2.92, -0.07, 0.016), fn, IVORY_C.darkened(0.06))
	for i in 14:
		var y := 1.2 + 0.125 * i; var w := 0.07 if i % 3 == 0 else 0.04
		k("lacquer", true).quad(on.call(y, -w, 0.02), on.call(y, w, 0.02), on.call(y + 0.025, w, 0.02), on.call(y + 0.025, -w, 0.02), fn, LACQUER_C)
	var pv: Vector3 = on.call(0.85, 0.0, 0.08); var tilt := 0.17; var rd := Vector3(sin(tilt), cos(tilt), 0.0)
	k("steel").tube(PackedVector3Array([pv, pv + rd * 2.55]), 0.03, Color("b8bcc0"), 6, true)
	_obox("brass", pv + rd * 1.85 + fn * 0.02, rd.cross(fn).normalized(), rd, Vector3(0.17, 0.14, 0.07), BRASS_C, false, 0.03)
	# its winding key, on its right
	var kp: Vector3 = cn.call(1.25, 1.0, 0.0) + Vector3(0.02, 0, 0)
	k("brass").cyl(kp, 0.05, 0.05, 0.0, BRASS_C, 8)
	_olathe("brass", kp, Vector3.RIGHT, PackedVector2Array([Vector2(0.06, 0.0), Vector2(0.06, 0.22), Vector2(0.0, 0.24)]), BRASS_C, 8)
	_obox("brass", kp + Vector3(0.28, 0, 0), Vector3(0, 0, 1), Vector3.UP, Vector3(0.24, 0.12, 0.025), BRASS_C.lightened(0.05), false, 0.03)

## a rose's head at c (its axis ax, s its size, open_ from a bud to full): its petals in three rings (the inner ones close round its
## heart, the outer ones open and their edges turned back), darker at their feet; its sepals under it, its hip
func _rose(c: Vector3, ax: Vector3, s: float, col: Color, open_: float) -> void:
	var up := ax.normalized(); var x := (Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).cross(up).normalized(); var z := x.cross(up)
	var kp := k("satin")
	var RINGS := [[5, 0.06, 0.07, 0.12, 0.4, 0.0], [5, 0.12, 0.2, 0.05, 0.42, 0.9], [6, 0.18, 0.38, 0.0, 0.36, 1.9]]
	for ri in 3:
		var R: Array = RINGS[ri]; var n: int = R[0]; var w := TAU / n * (1.35 if ri < 2 else 1.25)
		for pi_ in n:
			var ph: float = float(R[5]) + TAU * pi_ / n + _h(pi_, c.x) * 0.3; var rows := []
			for j in 5:
				var v := float(j) / 4.0; var row := PackedVector3Array()
				for i in 6:
					var u := float(i) / 5.0 * 2.0 - 1.0; var a := ph + u * w * 0.5
					var r: float = s * (float(R[1]) + float(R[2]) * pow(v, 1.5) * open_ + (0.12 * pow(v, 3.0) * open_ if ri == 2 else 0.0)) * (1.0 - 0.06 * u * u)
					var y: float = s * (float(R[3]) + float(R[4]) * v * (1.0 - 0.25 * open_ * float(ri == 2) * v))
					row.push_back(c + up * y + (x * cos(a) + z * sin(a)) * r)
				rows.push_back(row)
			var dark := 0.28 - 0.08 * ri
			kp.grid(rows, func(r: int, _q: int) -> Color: return col.darkened(dark * (1.0 - float(r) / 4.0)), [], true)
	var kl := k("leaf")
	kl.ball(c + up * s * 0.02, Vector3(0.16, 0.12, 0.16) * s, Color("4d6b3a"), 10, 6)
	for i in 5:
		var a := TAU * i / 5.0 + 0.3; var d := x * cos(a) + z * sin(a)
		kl.tube(_curve([c + up * s * 0.02 + d * s * 0.1, c - up * s * 0.04 + d * s * 0.3, c - up * s * 0.2 + d * s * 0.42], 3), PackedFloat32Array([0.05 * s, 0.04 * s, 0.015 * s, 0.015 * s, 0.01 * s, 0.006 * s, 0.004 * s]), Color("56783f"), 5)
## a leaf of a rose's (three leaflets on a stalk) from p along fd, its face toward nd
func _rose_leaf(p: Vector3, fd: Vector3, nd: Vector3, L: float) -> void:
	var f := fd.normalized(); var sd := nd.cross(f).normalized(); var kl := k("leaf"); var lc := Color("3f6b34")
	for q: Array in [[0.55, 0.0, 0.7], [0.32, 1.0, 0.55], [0.32, -1.0, 0.55]]:
		var at := p + f * L * float(q[0]); var d := (f + sd * float(q[1]) * 0.9).normalized(); var l: float = L * float(q[2]); var side := d.cross(nd).normalized()
		var rows := []
		for j in 6:
			var t := float(j) / 5.0; var w := l * 0.32 * sin(PI * pow(t, 0.8)); var row := PackedVector3Array()
			for i in 3:
				var u := float(i) - 1.0; row.push_back(at + d * l * t + side * u * w + nd * (absf(u) * 0.12 * w - 0.06 * l * t * t))
			rows.push_back(row)
		kl.grid(rows, lc.lightened(0.05 * float(q[1])), [], true)
	kl.tube(PackedVector3Array([p, p + f * L * 0.6]), 0.025, Color("4d6b3a"), 4)

## the roses on the piano (ToyLiving's tiers round the vase): a cream porcelain urn, its gilt bands, seven red roses (one a bud) on
## their stems and their leaves
func roses(at: Vector3) -> void:
	if not live(): return
	var kc := k("ceramic"); var cc := Color("e8dfcd")
	kc.lathe(at, PackedVector2Array(ROSES_VASE), cc, 32)
	for b: Array in [[0.12, 0.6], [2.86, 0.5], [1.6, 0.9]]:
		_torus("brass", at + Vector3(0, b[0], 0), Vector3.UP, float(b[1]) + 0.012, 0.022, GILT_C, 32)
	var heads := [[Vector3(0.0, 6.3, 0.2), 1.0, 1.0], [Vector3(1.1, 5.7, -0.3), 0.95, 0.9], [Vector3(-1.05, 5.8, 0.15), 0.95, 0.95], [Vector3(0.55, 5.2, 1.05), 0.9, 0.85],
		[Vector3(-0.6, 5.1, -0.95), 0.9, 1.0], [Vector3(-1.5, 4.6, 0.9), 0.85, 0.8], [Vector3(1.6, 4.9, 0.7), 0.6, 0.15]]
	var rc := Color("9e1a2a")
	for i in heads.size():
		var hp: Vector3 = at + (heads[i][0] as Vector3); var s: float = heads[i][1]; var op: float = heads[i][2]
		var base := at + Vector3((heads[i][0] as Vector3).x * 0.12, 2.7, (heads[i][0] as Vector3).z * 0.12)
		var mid := base.lerp(hp, 0.55) + Vector3(0, 0.2, 0); var ax := (hp - mid).normalized()
		k("leaf").tube(_curve([base, mid, hp - ax * 0.2 * s], 5), 0.055, Color("4f6e3b"), 6)
		_rose(hp - ax * 0.15 * s, ax, s, rc.lightened(0.06 * _h(i, 9.0)), op)
		var lp := base.lerp(mid, 0.75); var out := Vector3(hp.x - at.x, 0, hp.z - at.z).normalized()
		if i < 6: _rose_leaf(lp, (out + Vector3(0, 0.5, 0)).normalized(), (Vector3.UP - out * 0.4).normalized(), 1.1)

## the piano's bench (ToyLiving's top, its four legs' rounds): black lacquer, its seat padded in wine velvet with a row of brass
## nails round its foot, the box for music under it and its moulded lip, its four turned legs in brass ferrules
func bench(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var L := LACQUER_C; var kl := k("lacquer"); var ys := top - 1.6
	kl.box(Vector3(x0 + 0.1, ys, z0 + 0.1), Vector3(x1 - 0.1, top - 0.62, z1 - 0.1), L.lightened(0.02), 0, 0.06)
	kl.box(Vector3(x0, top - 0.72, z0), Vector3(x1, top - 0.56, z1), L, 0, 0.07)
	var lo := Vector3(x0 + 0.06, top - 0.58, z0 + 0.06); var hi := Vector3(x1 - 0.06, top + 0.06, z1 - 0.06)
	k("velvet").cushion(lo, hi, WINE_C, 0.1, 0.32, 0.05, 10)
	var kb := k("brass", true); var ny := top - 0.5
	for e: Array in [[Vector3(lo.x, ny, lo.z), Vector3(hi.x, ny, lo.z)], [Vector3(hi.x, ny, lo.z), Vector3(hi.x, ny, hi.z)], [Vector3(hi.x, ny, hi.z), Vector3(lo.x, ny, hi.z)], [Vector3(lo.x, ny, hi.z), Vector3(lo.x, ny, lo.z)]]:
		var a: Vector3 = e[0]; var b: Vector3 = e[1]; var n := int(a.distance_to(b) / 0.42); var o := (b - a).cross(Vector3.UP).normalized()
		for i in n: kb.ball(a.lerp(b, (i + 0.5) / n) + o * 0.02, Vector3(0.07, 0.07, 0.07), BRASS_C, 5, 3)
	for p: Vector2 in [Vector2(x0 + 0.8, z0 + 0.8), Vector2(x1 - 0.8, z0 + 0.8), Vector2(x0 + 0.8, z1 - 0.8), Vector2(x1 - 0.8, z1 - 0.8)]:
		kl.lathe(Vector3(p.x, 0.22, p.y), PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.28, 0.2), Vector2(0.22, 0.6), Vector2(0.2, 1.0), Vector2(0.23, 2.6),
			Vector2(0.3, 4.4), Vector2(0.34, 5.1), Vector2(0.38, 5.4), Vector2(0.38, ys - 0.22)]), L, 16)
		k("brass").lathe(Vector3(p.x, 0.0, p.y), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.22, 0.0), Vector2(0.26, 0.06), Vector2(0.26, 0.2), Vector2(0.24, 0.24)]), BRASS_C, 16)

## the song books stacked up to the bench (ToyLiving's steps under them: n from z0 toward z1, 'top' high, x0 .. x1): each step a
## book or two lying flat, each running on under the ones over it to z1, its spine or its pages toward the room, a title band
## across its cover where it shows
const SB_CS := [Color("e6dcc2"), Color("2b4a7a"), Color("2f5a3c"), Color("d9b44a"), Color("8c2f2a"), Color("1d1a17"), Color("6b2335"), Color("4a5a6a"), Color("c9b48a")]
func song_steps(x0: float, x1: float, z0: float, z1: float, n: int, top: float) -> void:
	if not live(): return
	var run := (z1 - z0) / n; var rise := top / n
	for b in n:
		var s := z0 + b * run; var Lz := z1 - s; var parts := int(ceilf(Lz / 5.2)); var y0 := b * rise; var two := _h(b, 41.0) < 0.45
		for q in parts:
			var za := s + Lz * q / parts; var zb := s + Lz * (q + 1) / parts
			var inset := 0.06 + 0.1 * _h(b, q + 13); var sh := (_h(b, q + 15) - 0.5) * 0.14; var col: Color = SB_CS[(b * 3 + q * 5) % SB_CS.size()]
			var side := 2 if (b + q) % 2 == 0 else 3
			if two and q == 0:
				var ym := y0 + rise * 0.5
				_book_flat(Vector3(x0 + inset + sh, y0 - 0.003, za + 0.02), Vector3(x1 - inset + sh, ym, zb - 0.02), col, side)
				_book_flat(Vector3(x0 + inset - sh, ym - 0.003, za + 0.07), Vector3(x1 - inset - sh, y0 + rise - 0.001, zb - 0.02), SB_CS[(b * 3 + 7) % SB_CS.size()], 5 - side)
			else:   # (each a little into the one under it: no slit of light between them)
				_book_flat(Vector3(x0 + inset + sh, y0 - 0.003, za + 0.02), Vector3(x1 - inset + sh, y0 + rise - 0.001, zb - 0.02), col, side)
			if q == 0:
				var band: Color = SB_CS[(b * 3 + 4) % SB_CS.size()].lightened(0.3); var yb := y0 + rise + 0.002
				k("cloth").quad(Vector3(x0 + inset + 0.6, yb, za + 0.12), Vector3(x1 - inset - 0.6, yb, za + 0.12), Vector3(x1 - inset - 0.6, yb, za + 0.4),
					Vector3(x0 + inset + 0.6, yb, za + 0.4), Vector3.UP, band)

## the sheet music stacked up from the bench toward the keys (ToyLiving's steps under it: n of 'run' from z0, y0 to y1, x0 .. x1,
## the last carried on to z1): each step a stack of loose sheets, a little askew one on another, running on under the ones over
## it; on each the sheet on top printed with the waltz (LivingTex.sheet_music), its edge over the step's nose a little. None of
## them runs out past the stack's end (1.97.0: the top ones hung 3 m over the gap to the keys, a way across to look at, with
## nothing under it)
func sheet_steps(x0: float, x1: float, z0: float, z1: float, n: int, run: float, y0: float, y1: float) -> void:
	if not live(): return
	var rise := (y1 - y0) / n; var kp := k("paper"); var ks := k("sheet")
	for b in n:
		var s := z0 + b * run; var ya := y0 + b * rise
		for j in 3:   # (three piles of sheets in the stack, each a little off the others)
			var dx := (_h(b, j + 21) - 0.5) * 0.16; var dz := _h(b, j + 23) * 0.06; var c := PAGES_C.lightened(0.04 * _h(b, j + 25)).darkened(0.03 * j)
			kp.box(Vector3(x0 + 0.12 + dx, ya + rise * j / 3.0 - 0.003, s + dz), Vector3(x1 - 0.12 + dx, ya + rise * (j + 1) / 3.0 - 0.001, z1 - 0.02), c, 0, 0.0, Vector2.ZERO)
		var tw := (_h(b, 27.0) - 0.5) * 0.06; var cxs := (x0 + x1) * 0.5 + (_h(b, 29.0) - 0.5) * 0.2; var hw := (x1 - x0) * 0.5 - 0.02; var yt := ya + rise + 0.004
		var dirx := Vector3(cos(tw), 0, sin(tw)); var dirz := Vector3(-sin(tw), 0, cos(tw)); var o := Vector3(cxs, yt, s - 0.1)
		var deep := minf(3.6, (z1 - 0.03 - o.z - absf(sin(tw)) * hw) / cos(tw)); var v0 := 0.1 + 0.08 * b; var v1 := lerpf(v0, 0.82 + 0.02 * b, deep / 3.6)
		ks.quad(o - dirx * hw, o + dirx * hw, o + dirx * hw + dirz * deep, o - dirx * hw + dirz * deep, Vector3.UP, Color(1, 1, 1),
			Vector2(0.04, v0), Vector2(0.96, v0), Vector2(0.96, v1), Vector2(0.04, v1))

## the big song book laid across from the sheet music's stack onto the piano's keys (1.97.0, ToyLiving.SONGBOOK: lo .. hi, the
## way over the gap): bound in blue cloth, whole from above and from below; read going south, so its spine is at its east side:
## darker cloth on its spine and its cover's corners, two gilt lines round the cover, a gilt treble clef and its title's lines
## on it, its pages' edges, a gilt line round its back too, its ribbon hanging out of its pages over the gap
const BRIDGE_C := Color("2a5876")
const CLEF := [Vector2(-0.35, -0.15), Vector2(0.05, 0.62), Vector2(0.72, 0.45), Vector2(0.98, -0.25), Vector2(0.45, -1.0), Vector2(-0.45, -1.0), Vector2(-1.1, -0.2),
	Vector2(-0.85, 0.95), Vector2(0.0, 2.0), Vector2(0.62, 3.0), Vector2(0.66, 4.0), Vector2(0.3, 4.5), Vector2(-0.08, 3.8), Vector2(0.0, 2.6), Vector2(0.28, 0.5),
	Vector2(0.5, -1.2), Vector2(0.55, -2.2), Vector2(0.2, -2.85), Vector2(-0.35, -2.7), Vector2(-0.42, -2.3)]   # (x right, y up, its G line at 0)
func bridge_book(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	_book_flat(lo, hi, BRIDGE_C, 1)
	var kc := k("cloth"); var kb := k("brass"); var kp := k("paper"); var dark := BRIDGE_C.darkened(0.32); var top := hi.y; var t := 0.056
	kc.box(Vector3(hi.x - 0.62, top - 0.01, lo.z - 0.006), Vector3(hi.x + 0.006, top + 0.006, hi.z + 0.006), dark, 0, 0.0)   # (its spine's cloth onto the cover)
	for z: float in [lo.z, hi.z]:   # (the cover's two free corners)
		var iz := 0.62 if z == lo.z else -0.62; var oz := -0.006 if z == lo.z else 0.006
		RoomArt.flat_poly(kc, PackedVector2Array([Vector2(lo.x - 0.006, z + oz), Vector2(lo.x + 0.62, z + oz), Vector2(lo.x - 0.006, z + iz)]), top + 0.005, dark)
	for e: Array in [[0.2, 0.018], [0.32, 0.01]]:
		var d: float = e[0]; var x1 := hi.x - 0.62
		_gilt([Vector3(lo.x + d, top, lo.z + d), Vector3(x1 - d + 0.1, top, lo.z + d), Vector3(x1 - d + 0.1, top, hi.z - d), Vector3(lo.x + d, top, hi.z - d)], e[1])
	_gilt([Vector3(lo.x + 0.25, lo.y, lo.z + 0.25), Vector3(hi.x - 0.25, lo.y, lo.z + 0.25), Vector3(hi.x - 0.25, lo.y, hi.z - 0.25), Vector3(lo.x + 0.25, lo.y, hi.z - 0.25)], 0.018)
	# the clef: its stroke thin in its curl, full down its stem, laid half into the cloth (right on the cover is west, up is south)
	var at := Vector3(hi.x - 1.72, top, (lo.z + hi.z) * 0.5 - 0.24); var sc := 0.34; var path := PackedVector3Array(); var rr := PackedFloat32Array(); var n := CLEF.size()
	for i in n - 1:
		for q in 5:
			var u := q / 5.0; var c: Vector2 = (CLEF[i] as Vector2).cubic_interpolate(CLEF[i + 1], CLEF[maxi(i - 1, 0)], CLEF[mini(i + 2, n - 1)], u); var f := (i + u) / float(n - 1)
			path.push_back(at + Vector3(-c.x * sc, 0.0, c.y * sc)); rr.push_back(lerpf(0.022, 0.05, sin(f * PI)))
	kb.tube(path, rr, GILT_C, 6, true)
	kb.ball(at + Vector3(0.42 * sc, 0.0, -2.42 * sc), Vector3(0.09, 0.04, 0.09), GILT_C, 10, 5)
	for l: Array in [[0.72, 0.085, 1.35], [0.38, 0.05, 1.05], [-0.62, 0.025, 1.35], [-0.72, 0.025, 1.35]]:   # (the title's lines, no words, as on the sheets)
		var cz: float = (lo.z + hi.z) * 0.5 + float(l[0]); var cx := lo.x + 1.28
		kb.box(Vector3(cx - float(l[2]) * 0.5, top - 0.004, cz - float(l[1])), Vector3(cx + float(l[2]) * 0.5, top + 0.008, cz + float(l[1])), GILT_C, 0, 0.0)
	for q in 4:   # (its pages' edges)
		var y := lerpf(lo.y + t, hi.y - t, (q + 0.7 + 0.4 * _h(q, 61.0)) / 4.6); var pc := PAGES_C.darkened(0.2)
		kp.box(Vector3(lo.x + 0.066, y - 0.004, lo.z + 0.066), Vector3(hi.x - 0.15, y + 0.004, hi.z - 0.066), pc, 0, 0.0)
	# its ribbon: out from between its pages at the side, over the edge and down
	var rz := 55.0; var ym := (lo.y + hi.y) * 0.5; var rows := []
	for q: Array in [[0.3, 0.0, 0.0], [0.0, 0.0, 0.0], [-0.09, -0.05, 0.01], [-0.12, -0.22, 0.03], [-0.1, -0.6, 0.02], [-0.13, -1.0, -0.03], [-0.1, -1.42, -0.01]]:
		rows.push_back(PackedVector3Array([Vector3(lo.x + float(q[0]), ym + float(q[1]), rz - 0.09 + float(q[2])), Vector3(lo.x + float(q[0]), ym + float(q[1]), rz + 0.09 + float(q[2]))]))
	k("satin").grid(rows, Color("a8322d"), [], true)

# ---------------- the gimmicks: the lights you ride, the garland on the mantel, the cranes in the window ----------------
const WIRE_C := Color("2c4228")     # the fairy lights' wire and their sockets: dark green
const PENCIL_C := Color("e3b23c")
const PINE_C := Color("2f5a34")
## a string of fairy lights you slide down (ToyLiving.ZIPS: from a down to b): taut, as you ride it (you hang 1.9 under it, your
## eyes 0.28 under it: so it does not sag, and its bulbs stand up off it, leaning this way and that), its two green wires
## twisted round each other, n bulbs clipped on it in their green sockets (LivingFx draws and lights the bulbs, from bulbs), a
## pencil stood up in a lump of blue putty a little past each end, the string knotted round its top
func fairy_string(a: Vector3, b: Vector3, n: int) -> void:
	if not live(): return
	var L := a.distance_to(b); var d := (b - a) / L; var side := d.cross(Vector3.UP).normalized(); var up := side.cross(d).normalized()
	var a2 := a - d * 0.75; var b2 := b + d * 0.75; var L2 := L + 1.5
	k("plastic").tube(PackedVector3Array([a2, b2]), 0.045, WIRE_C, 5)   # (its two wires twisted as one cord: at a bulb's size apart, no more is seen)
	for i in n:
		var t := (i + 0.5) / n; var p := a.lerp(b, t); var lean := (0.45 if i % 2 == 0 else -0.45) + (_h(i, a.z) - 0.5) * 0.3
		var bu := (up * cos(lean) + side * sin(lean)).normalized()
		xf = toward(bu, p + bu * 0.02); k("plastic", true).cyl(Vector3.ZERO, 0.075, 0.09, 0.17, WIRE_C.lightened(0.06), 8, true); _un()
		bulbs.push_back(p + bu * 0.36)
	_pencil(a2, a.y - 2.0); _pencil(b2, b.y - 2.0)
## a pencil stood up from foot_y (sunk in a lump of blue putty) to 'top', its brass ferrule and its eraser over it; the string
## knotted round it there
func _pencil(top: Vector3, foot_y: float) -> void:
	var foot := Vector3(top.x, foot_y, top.z); var h := top.y - foot_y + 0.1; var kp := k("plastic")
	kp.lathe(foot - Vector3(0, 0.1, 0), PackedVector2Array([Vector2(0.065, 0.0), Vector2(0.065, h)]), PENCIL_C, 6, false)
	k("brass").lathe(top, PackedVector2Array([Vector2(0.068, 0.0), Vector2(0.073, 0.03), Vector2(0.068, 0.06), Vector2(0.073, 0.1), Vector2(0.068, 0.13),
		Vector2(0.073, 0.17), Vector2(0.068, 0.2)]), BRASS_C.lightened(0.1), 12)
	kp.lathe(top + Vector3(0, 0.2, 0), PackedVector2Array([Vector2(0.064, 0.0), Vector2(0.064, 0.18), Vector2(0.055, 0.22), Vector2(0.0, 0.235)]), Color("e8909a"), 12)
	_torus("plastic", top - Vector3(0, 0.03, 0), Vector3.UP, 0.088, 0.028, WIRE_C, 10)
	kp.ball(foot + Vector3(0, 0.05, 0), Vector3(0.3, 0.15, 0.27), Color("5b8fd6"), 10, 5)

## the pine garland along the mantel's front (a and b: its ends, a little under the shelf's top at its front): five swags tied
## up under the shelf's edge with wine velvet bows, a tail hanging at each end; its needles a rope of points twisted along it
## (darker in its heart), pine cones and sprigs of red berries in it, its fairy lights tucked in all along it (bulbs, 112)
func garland(a: Vector3, b: Vector3) -> void:
	if not live(): return
	var out := Vector3(-1, 0, 0); var N := 5; var ties: Array[Vector3] = []
	for i in N + 1: ties.push_back(a.lerp(b, float(i) / N) + Vector3(-0.5, -0.15, 0))
	var path := PackedVector3Array(); var drop := 2.6; var sag := 1.05
	for q in 12: var t := 1.0 - q / 12.0; path.push_back(ties[0] + Vector3(0, -drop * t, 0) + out * 0.12 * t)
	for i in N:
		for q in 24: var t := q / 24.0; path.push_back(ties[i].lerp(ties[i + 1], t) + Vector3(0, -sag * sin(PI * t), 0) + out * 0.3 * sin(PI * t))
	for q in 13: var t := q / 12.0; path.push_back(ties[N] + Vector3(0, -drop * t, 0) + out * 0.12 * t)
	# its needles: a rope of points twisted along it, their tips lighter than its heart
	var fr := RoomKit.frames(path, out); var rows := []; var S := 12; var acc := 0.0; var cum := PackedFloat32Array()
	for q in path.size():
		if q > 0: acc += path[q].distance_to(path[q - 1])
		cum.push_back(acc)
		var F: Array = fr[q]; var tw := acc / 0.55 * TAU; var row := PackedVector3Array()
		for j in S:
			var ang := tw + TAU * j / S; var rr := (0.34 + 0.1 * _h(q, j)) if j % 2 == 0 else 0.13
			row.push_back(path[q] + ((F[1] as Vector3) * cos(ang) + (F[2] as Vector3) * sin(ang)) * rr)
		rows.push_back(row)
	k("leaf").grid(rows, func(_r: int, c: int) -> Color: return PINE_C.lightened(0.14) if c % 2 == 0 else PINE_C.darkened(0.5), [], false, true)
	# its bows at its ties; pine cones and berries along its swags
	for i in N + 1: _bow(ties[i] + out * 0.32 + Vector3(0, 0.05, 0), out, WINE_C)
	var cone := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.1, 0.05), Vector2(0.17, 0.13), Vector2(0.14, 0.18), Vector2(0.19, 0.26), Vector2(0.15, 0.31),
		Vector2(0.17, 0.38), Vector2(0.11, 0.44), Vector2(0.11, 0.48), Vector2(0.05, 0.55), Vector2(0.0, 0.57)])
	var kb := k("plastic", true)
	for i in N:
		for t: float in [0.36, 0.64]:
			var p := ties[i].lerp(ties[i + 1], t) + Vector3(0, -sag * sin(PI * t), 0) + out * 0.3 * sin(PI * t)
			_olathe("wood", p + out * 0.22 + Vector3(0, -0.12, 0), (Vector3.DOWN + out * 0.35).normalized(), cone, Color("6b4a2a"), 10)
		var pm := ties[i].lerp(ties[i + 1], 0.5) + Vector3(0, -sag, 0) + out * 0.3
		for q in 5:
			var a2 := TAU * q / 5.0 + i; kb.ball(pm + out * 0.32 + Vector3(0, 0.1 * sin(a2), 0.12 * cos(a2)), Vector3(0.075, 0.075, 0.075), Color("b3262e"), 8, 5)
	# its fairy lights, tucked in toward the room
	var total := acc; var q0 := 0
	for i in 112:
		var s := (i + 0.5) / 112.0 * total
		while q0 < cum.size() - 2 and cum[q0 + 1] < s: q0 += 1
		var f := clampf((s - cum[q0]) / maxf(cum[q0 + 1] - cum[q0], 1e-4), 0.0, 1.0); var p := path[q0].lerp(path[q0 + 1], f)
		bulbs.push_back(p + (out + Vector3(0, 0.55 * sin(i * 2.39), 0)).normalized() * 0.27)
## a velvet bow at 'at', its face toward 'out': its two loops, its knot, its two tails hanging
func _bow(at: Vector3, out: Vector3, col: Color) -> void:
	var kv := k("velvet"); var side := out.cross(Vector3.UP).normalized()
	var shape := PackedVector2Array([Vector2(-0.025, -0.15), Vector2(0.025, -0.15), Vector2(0.025, 0.15), Vector2(-0.025, 0.15)])
	for sd: float in [-1.0, 1.0]:
		var loop := PackedVector3Array()
		for q in 17:
			var t := PI + TAU * q / 16.0
			loop.push_back(at + side * sd * (0.3 + 0.3 * cos(t)) + Vector3(0, 0.07 + 0.17 * sin(t) * sd, 0) + out * 0.04 * (1.0 + cos(t)))
		kv.sweep(loop, shape, col, out, true)
		kv.sweep(_curve([at, at + side * sd * 0.12 + Vector3(0, -0.3, 0) + out * 0.03, at + side * sd * 0.26 + Vector3(0, -0.75, 0), at + side * sd * 0.3 + Vector3(0, -0.95, 0)], 4),
			shape, col.darkened(0.08), out, true)
	kv.ball(at + out * 0.05, Vector3(0.12, 0.14, 0.1), col.lightened(0.04), 10, 6)

const CRANE_CS := [Color("9fd3f0"), Color("f6b3c8"), Color("e7c35a"), Color("f4f1e8"), Color("b9a7e0"), Color("f29b8f"), Color("a8d8b9")]
## the thousand paper cranes in the first window (ToyLiving.FLIGHT's "garland": the flocks wake among them): nine strands from
## brass hooks under the casing's head, before the glass (clear of rod A: the marionettes ride it), each a run of folded cranes
## threaded one under another, shading from colour to colour down it, a gold tassel at its foot
func crane_strands() -> void:
	if not live(): return
	var A := ToyLiving.WINDOW_A; var x := -69.25; var top := ToyLiving.GLASS_TOP + 0.4; var kp := k("paper", true)   # (near only: the guide's 10.3 second step)
	for j in 9:
		var z := lerpf(float(A[1]) + 4.0, float(A[3]) - 4.0, j / 8.0) + (_h(j, 3.0) - 0.5) * 0.5
		var n := 17 + int(_h(j, 5.0) * 4.0); var bot := top - 0.62 - 0.72 * (n - 1) - 0.5
		k("rope", true).tube(PackedVector3Array([Vector3(x, top, z), Vector3(x, bot, z)]), 0.012, Color("efe6d2"), 3)
		k("brass", true).tube(_curve([Vector3(-69.62, top + 0.05, z), Vector3(-69.4, top + 0.12, z), Vector3(x, top + 0.06, z), Vector3(x, top - 0.02, z)], 3), 0.025, BRASS_C, 4)
		for i in n:
			var c: Color = CRANE_CS[(j + (i >> 2)) % CRANE_CS.size()]
			_crane(kp, Vector3(x, top - 0.62 - 0.72 * i, z), _h(i, j * 7.0 + 1.0) * TAU, 0.56 * (0.9 + 0.2 * _h(i, j + 0.5)), c)
		var tb := Vector3(x, bot, z)
		k("brass", true).ball(tb, Vector3(0.09, 0.11, 0.09), GILT_C, 8, 5)
		for q in 7:
			var a := TAU * q / 7.0; k("rope", true).tube(PackedVector3Array([tb, tb + Vector3(cos(a) * 0.08, -0.55, sin(a) * 0.08)]), 0.018, GILT_C, 3)
## a folded paper crane at c (the thread through its back), turned yaw, s its wingspan: its body's two halves, its neck and its
## tail standing up, its head bent down, its wings spread a little up, each with its fold down it (both their sides)
func _crane(kp: RoomKit, c: Vector3, yaw: float, s: float, col: Color) -> void:
	var B := Basis(Vector3.UP, yaw)
	var P := func(x: float, y: float, z: float) -> Vector3: return c + B * (Vector3(x, y, z) * s)
	var BF: Vector3 = P.call(0.0, 0.0, 0.13); var BB: Vector3 = P.call(0.0, 0.0, -0.13); var K: Vector3 = P.call(0.0, -0.17, 0.0)
	var SR: Vector3 = P.call(0.07, -0.05, 0.0); var SL: Vector3 = P.call(-0.07, -0.05, 0.0)
	var N: Vector3 = P.call(0.0, 0.38, 0.4); var H: Vector3 = P.call(0.0, 0.31, 0.5); var Nb: Vector3 = P.call(0.0, -0.07, 0.07); var Hb: Vector3 = P.call(0.0, 0.33, 0.43)
	var T: Vector3 = P.call(0.0, 0.38, -0.44); var Tb: Vector3 = P.call(0.0, -0.07, -0.07)
	var WR: Vector3 = P.call(0.5, 0.1, -0.05); var WL: Vector3 = P.call(-0.5, 0.1, -0.05); var RR: Vector3 = P.call(0.03, 0.04, 0.0); var RL: Vector3 = P.call(-0.03, 0.04, 0.0)
	var faces := [[BF, SR, K, 0.0], [K, SR, BB, 0.06], [BF, K, SL, 0.08], [K, BB, SL, 0.12], [BF, Nb, N, 0.03], [N, H, Hb, 0.1],
		[BB, T, Tb, 0.05], [BF, WR, RR, 0.0], [RR, WR, BB, 0.05], [BF, RL, WL, 0.02], [RL, BB, WL, 0.07]]
	for f: Array in faces:
		var a: Vector3 = f[0]; var b: Vector3 = f[1]; var d: Vector3 = f[2]; var nn := (b - a).cross(d - a).normalized(); var cc := col.darkened(float(f[3]))
		kp.tri(a, b, d, nn, cc); kp.tri(a, b, d, -nn, cc)

# ---------------- the moving parts (each its own mesh, made once; ToyLiving puts them and moves them) ----------------
static var _meshes := {}
## a moving part's mesh (a surface a material), drawn once by 'draw' (a LivingArt method, given args) and kept: its own frame
## (the materials the living room's, so made while it is in use), as BathArt's
static func _part(key: String, draw: StringName, args := []) -> ArrayMesh:
	if _meshes.has(key): return _meshes[key]
	var A := LivingArt.new(); A.keep = true; A.region = "part"; A.callv(draw, args)
	var m := ArrayMesh.new()
	for kk: String in A.kits:
		var kit: RoomKit = A.kits[kk]
		if kit.is_empty(): continue
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = kit.vs; arr[Mesh.ARRAY_NORMAL] = kit.ns; arr[Mesh.ARRAY_COLOR] = kit.cs; arr[Mesh.ARRAY_TEX_UV] = kit.uv; arr[Mesh.ARRAY_INDEX] = kit.idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(m.get_surface_count() - 1, mat(kk.substr(kk.find("|") + 1)))
	_meshes[key] = m; return m
static func airship() -> ArrayMesh: return _part("airship", &"_airship")
static func propeller() -> ArrayMesh: return _part("prop", &"_propeller")
static func pennant() -> ArrayMesh: return _part("pennant", &"_pennant")
static func vent_flaps() -> ArrayMesh: return _part("vent", &"_vent_flaps")
static func bellows() -> ArrayMesh: return _part("bellows", &"_bellows")
static func record(r: float) -> ArrayMesh: return _part("record|%.2f" % r, &"_record", [r])
static func pendulum() -> ArrayMesh: return _part("pendulum", &"_pendulum")
static func hand(h: String) -> ArrayMesh: return _part("hand|" + h, &"_hand", [h])

const ENV_EC := 4.5                  # the envelope's axis over the deck (ToyLiving.ENVELOPE_Y - DECK_Y)
const ENV_CREAM := Color("eadfc6")
## the envelope's radius at z along it (its nose +6, its tail -6): full along its middle, its nose round, its tail drawn out
static func env_r(z: float) -> float:
	var t := clampf(z / 6.0, -1.0, 1.0)
	if t >= 0.0: return 2.3 * pow(maxf(1.0 - pow(t, 3.2), 0.0), 1.0 / 3.2)
	return 2.3 * pow(maxf(1.0 - pow(-t, 2.6), 0.0), 1.0 / 2.6)
## the toy airship (ToyLiving's train; its node's place: its deck's middle at the deck's height, its bow +z): its gondola a
## walnut boat (its deck of oak boards 6 x 2.4, a brass rail each side, open at its ends, its portholes, its rubbing strakes,
## the brass badge on each end, its motor at its stern), the cords up from it to the envelope's load bands; the envelope (cream
## gores and narrow wine ones by turns, its brass nose cap, the finial at its tail), its four fins in their walnut frames, the
## catwalk along its top on its saddles (RIDGE_Y: 8 x 1.4); its propeller and its pennant are their own (they move)
func _airship() -> void:
	var EC := ENV_EC; var kw := k("walnut"); var ko := k("wood"); var kb := k("brass")
	# the gondola's hull: its sections from its deck's edge round under its keel, its keel rising toward its ends; its ends
	var rows := []; var NZ := 16; var NS := 14
	for i in NZ + 1:
		var z := -3.0 + 6.0 * i / NZ; var e := absf(z) / 3.0; var bk := 1.4 * (1.0 - 0.3 * pow(e, 3.0)); var row := PackedVector3Array()
		for j in NS + 1:
			var ph := PI * j / NS; var c := cos(ph)
			row.push_back(Vector3(1.2 * signf(c) * pow(absf(c), 0.55), -bk * pow(sin(ph), 0.7), z))
		rows.push_back(row)
	kw.grid(rows, func(_r: int, c: int) -> Color: return WALNUT_C.lightened(0.05) if absf(c - 7.0) > 4.5 else WALNUT_C.darkened(0.04))
	for e: Array in [[0, -1.0], [NZ, 1.0]]:
		var row: PackedVector3Array = rows[e[0]]; var cc := Vector3(0, row[7].y * 0.45, row[0].z); var nz := Vector3(0, 0, e[1])
		for j in NS: kw.tri(cc, row[j], row[j + 1], nz, WALNUT_C.darkened(0.08))
		kw.tri(cc, row[NS], row[0], nz, WALNUT_C.darkened(0.08))
		var bz: float = row[0].z + float(e[1]) * 0.02
		_olathe("brass", Vector3(0, -0.62, bz), nz, PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.3, 0.03), Vector2(0.24, 0.06), Vector2(0.0, 0.07)]), BRASS_C, 20)
	# its deck: oak boards along it
	for i in 8:
		var x0 := -1.2 + i * 0.3 + 0.01
		ko.box(Vector3(x0, -0.09, -3.0), Vector3(x0 + 0.28, 0.0, 3.0), OAK_C.lightened(0.06 * _h(i, 2.0) - 0.02), 2, 0.02, Vector2(i * 1.7, 0.0), 8)
	# its rubbing strakes; its rails (open at its ends: you step over them), their posts and the cords' eyes
	for sx: float in [-1.0, 1.0]:
		kb.tube(PackedVector3Array([Vector3(sx * 1.215, -0.06, -2.95), Vector3(sx * 1.215, -0.06, 2.95)]), 0.05, BRASS_C.darkened(0.05), 6, true)
		kb.tube(PackedVector3Array([Vector3(sx * 1.19, -0.55, -2.9), Vector3(sx * 1.19, -0.55, 2.9)]), 0.035, WALNUT_C.darkened(0.2), 5, true)
		kb.tube(PackedVector3Array([Vector3(sx * 1.12, 0.45, -2.85), Vector3(sx * 1.12, 0.45, 2.85)]), 0.045, BRASS_C, 8, true)
		for q in 7:
			var z := -2.8 + q * (5.6 / 6.0)
			kb.cyl(Vector3(sx * 1.12, 0.0, z), 0.035, 0.035, 0.45, BRASS_C.darkened(0.08), 6, false)
			kb.ball(Vector3(sx * 1.12, 0.45, z), Vector3(0.06, 0.06, 0.06), BRASS_C.lightened(0.08), 8, 5)
		for z: float in [-1.8, 0.0, 1.8]:   # (its portholes)
			_olathe("brass", Vector3(sx * 1.15, -0.66, z), Vector3(sx, -0.12, 0).normalized(), PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.21, 0.03), Vector2(0.15, 0.05), Vector2(0.13, 0.04)]), BRASS_C, 16)
			_olathe("glass", Vector3(sx * 1.15, -0.66, z), Vector3(sx, -0.12, 0).normalized(), PackedVector2Array([Vector2(0.14, 0.0), Vector2(0.0, 0.035)]), Color("2a3440"), 16)
	# its motor at its stern, under the deck: its housing, its cooling rings, its shaft out to the propeller (PROP_AT)
	_olathe("brass", Vector3(0, PROP_AT.y, -2.95), Vector3(0, 0, -1), PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.34, 0.06), Vector2(0.34, 0.42), Vector2(0.28, 0.56),
		Vector2(0.14, 0.66), Vector2(0.06, 0.7), Vector2(0.0, 0.71)]), BRASS_C.darkened(0.06), 20)
	for q in 4: _torus("brass", Vector3(0, PROP_AT.y, -3.05 - q * 0.1), Vector3(0, 0, 1), 0.355, 0.022, BRASS_C.lightened(0.08), 20)
	k("steel").tube(PackedVector3Array([Vector3(0, PROP_AT.y, -3.6), Vector3(0, PROP_AT.y, PROP_AT.z + 0.02)]), 0.035, Color("9aa0a6"), 6)
	# the envelope: its gores (cream, a narrow wine one between each two), its rows closer toward its ends
	var NE := 30; var GO := 10; var segs_ := [3, 2]; var zs := PackedFloat32Array()
	for i in NE + 1: zs.push_back(lerpf(5.8, -5.85, (1.0 - cos(PI * i / NE)) * 0.5))
	var a0 := PI * 0.5 - TAU / 5.0 * 0.75 * 0.5   # (a cream gore along its top, under the catwalk)
	for g in GO:
		var nseg: int = segs_[g % 2]; var span := TAU / (GO * 0.5) * (0.75 if g % 2 == 0 else 0.25); var grows := []
		for i in NE + 1:
			var z := zs[i]; var r := env_r(z); var row := PackedVector3Array()
			for j in nseg + 1:
				var a := a0 + span * j / nseg; row.push_back(Vector3(r * cos(a), EC + r * sin(a), z))
			grows.push_back(row)
		k("cloth").grid(grows, ENV_CREAM if g % 2 == 0 else WINE_C.lightened(0.06))
		a0 += span
	# its nose cap and its tail's finial
	_olathe("brass", Vector3(0, EC, 5.72), Vector3(0, 0, 1), PackedVector2Array([Vector2(env_r(5.72) + 0.03, 0.0), Vector2(env_r(5.72) - 0.05, 0.1), Vector2(0.95, 0.2), Vector2(0.62, 0.28),
		Vector2(0.3, 0.32), Vector2(0.0, 0.33)]), BRASS_C, 32)
	_torus("brass", Vector3(0, EC, 5.72), Vector3(0, 0, 1), env_r(5.72) + 0.03, 0.04, BRASS_C.lightened(0.08), 32)
	_olathe("brass", Vector3(0, EC, -5.8), Vector3(0, 0, -1), PackedVector2Array([Vector2(env_r(-5.8) + 0.03, 0.0), Vector2(0.55, 0.18), Vector2(0.25, 0.4), Vector2(0.1, 0.55),
		Vector2(0.12, 0.62), Vector2(0.0, 0.7)]), BRASS_C, 24)
	# its load bands along its flanks, the cords down from them to the rails
	var ab := -0.62
	for sx: float in [-1.0, 1.0]:
		var band := PackedVector3Array()
		for q in 17:
			var z := -4.2 + 8.4 * q / 16.0; var r := env_r(z) + 0.03; band.push_back(Vector3(sx * r * cos(ab), EC + r * sin(ab), z))
		k("rope").tube(band, 0.05, Color("cbb892"), 5)
		for z: float in [-2.8, -0.93, 0.93, 2.8]:
			var r2 := env_r(z * 1.3) + 0.03; var top := Vector3(sx * r2 * cos(ab), EC + r2 * sin(ab), z * 1.3)
			k("rope", true).tube(PackedVector3Array([Vector3(sx * 1.12, 0.45, z), top]), 0.022, Color("d8c9a6"), 4)
	# its fins: the top one, the bottom one, one each side; their skins wine in walnut frames
	for th: float in [PI * 0.5, -PI * 0.5, 0.0, PI]:
		var rad := Vector3(cos(th), sin(th), 0.0); var Z := Vector3(0, 0, 1); var nrm := Z.cross(rad)
		var poly := PackedVector2Array([Vector2(-4.3, env_r(-4.3) - 0.06), Vector2(-5.1, 2.25), Vector2(-6.25, 2.25), Vector2(-6.25, 0.3), Vector2(-5.95, env_r(-5.95) * 0.8)])
		for z: float in [-5.6, -5.2, -4.8]: poly.push_back(Vector2(z, env_r(z) - 0.06))
		xf = Transform3D(Basis(Z, rad, nrm), Vector3(0, EC, 0) - nrm * 0.04); k("cloth").extrude(_ccw(poly), 0.08, WINE_C.darkened(0.05)); _un()
		var at := func(z: float, s: float) -> Vector3: return Vector3(0, EC, z) + rad * s
		k("walnut").tube(PackedVector3Array([at.call(-4.3, env_r(-4.3)), at.call(-5.1, 2.27), at.call(-6.27, 2.27), at.call(-6.27, 0.28)]), 0.06, WALNUT_C.lightened(0.05), 6, true)
		for z: float in [-5.1, -5.7]: k("walnut").tube(PackedVector3Array([at.call(z, env_r(z)), at.call(z, 2.24)]), 0.035, WALNUT_C, 5)
	# its catwalk along its top: its slats across, its two stringers, its saddles down onto the envelope
	for i in 20:
		var z0 := -4.0 + i * 0.4 + 0.04
		ko.box(Vector3(-0.7, 6.7, z0), Vector3(0.7, 6.8, z0 + 0.32), OAK_C.lightened(0.05 * _h(i, 7.0)), 0, 0.02, Vector2(0.0, i * 0.9))
	for sx: float in [-0.52, 0.52]:
		ko.box(Vector3(sx - 0.06, 6.56, -4.0), Vector3(sx + 0.06, 6.7, 4.0), WALNUT_C, 2, 0.02)
		for z: float in [-3.4, -1.15, 1.15, 3.4]:
			var r := env_r(z); var ys := EC + sqrt(maxf(r * r - sx * sx, 0.0)) - 0.08
			kw.box(Vector3(sx - 0.08, ys, z - 0.18), Vector3(sx + 0.08, 6.56, z + 0.18), WALNUT_C.darkened(0.05), 1, 0.02)

## its propeller (its node's place: its hub, PROP_AT; it turns round z): three paper blades, cream with a wine tip, each
## pitched more at its root than its tip; its brass spinner pointing aft
func _propeller() -> void:
	var kp := k("paper")
	for bi in 3:
		var al := TAU * bi / 3.0 + 0.3; var R := Vector3(cos(al), sin(al), 0); var T := Vector3(-sin(al), cos(al), 0); var rows := []
		for q in 8:
			var r := lerpf(0.12, 0.85, q / 7.0); var w := (0.1 + 0.13 * sin(PI * minf(q / 6.0, 1.0))) * (0.55 if q == 7 else 1.0); var be := lerpf(0.62, 0.22, q / 7.0)
			var row := PackedVector3Array()
			for c in 3: var u := (c - 1.0) * w; row.push_back(R * r + (T * cos(be) + Vector3(0, 0, 1) * sin(be)) * u)
			rows.push_back(row)
		kp.grid(rows, func(r: int, _c: int) -> Color: return WINE_C.lightened(0.1) if r >= 6 else ENV_CREAM, [], true)
	_olathe("brass", Vector3(0, 0, 0.02), Vector3(0, 0, -1), PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.06), Vector2(0.13, 0.16), Vector2(0.07, 0.25), Vector2(0.0, 0.29)]), BRASS_C.lightened(0.06), 16)
	_olathe("brass", Vector3(0, 0, 0.0), Vector3(0, 0, 1), PackedVector2Array([Vector2(0.15, 0.0), Vector2(0.15, 0.06), Vector2(0.0, 0.07)]), BRASS_C, 16)

## its pennant (its node's place: its pole's foot on the top fin, FLAG_AT; it turns round y): a brass pole and its ball, a
## mustard swallowtail streaming aft from it, a wine stripe down its middle
func _pennant() -> void:
	k("brass").tube(PackedVector3Array([Vector3.ZERO, Vector3(0, 1.0, 0)]), 0.025, BRASS_C, 6)
	k("brass").ball(Vector3(0, 1.03, 0), Vector3(0.06, 0.06, 0.06), BRASS_C.lightened(0.1), 10, 6)
	var rows := []
	for q in 9:
		var t := q / 8.0; var z := -0.03 - 1.1 * t; var hh := 0.17 * (1.0 - 0.45 * t); var row := PackedVector3Array()
		for c in 3:
			var v := (c - 1.0); var y := 0.79 + v * hh + (0.06 * v * smoothstep(0.75, 1.0, t) if c != 1 else 0.0)
			var zc := z + (0.18 * (t - 0.8) / 0.2 if c == 1 and t > 0.8 else 0.0)   # (its tail cut in a V)
			row.push_back(Vector3(0.06 * sin(t * 6.0) * t, y, zc))
		rows.push_back(row)
	k("satin").grid(rows, func(_r: int, c: int) -> Color: return WINE_C if c == 1 else MUSTARD_C, [], true)

## the floor vent's ribbons (their node's place: the grille's top, ToyLiving.VENT; it rocks them round x as the warm air
## blows): six satin ribbons tied to its louvres, streaming up and rippling
func _vent_flaps() -> void:
	var cs := [TEAL_C, MUSTARD_C, WINE_C, ENV_CREAM, TERRACOTTA_C, INDIGO_C]; var ks := k("satin")
	for i in 6:
		var bx := -1.4 + i * 0.56; var bz := (_h(i, 4.0) - 0.5) * 1.1; var L := 1.6 + 0.7 * _h(i, 6.0); var rows := []
		for q in 11:
			var t := q / 10.0; var y := 0.02 + L * t; var cx := bx + 0.18 * sin(t * 5.0 + i) * t; var cz := bz + 0.3 * sin(t * 3.4 + i * 1.7) * t
			var tw := 0.6 * sin(t * 4.0 + i * 2.1); var hw := 0.08 * (1.0 - 0.3 * t)
			rows.push_back(PackedVector3Array([Vector3(cx - cos(tw) * hw, y, cz - sin(tw) * hw), Vector3(cx + cos(tw) * hw, y, cz + sin(tw) * hw)]))
		ks.grid(rows, cs[i], [], true)
		k("satin", true).ball(Vector3(bx, 0.03, bz), Vector3(0.09, 0.05, 0.07), (cs[i] as Color).darkened(0.15), 8, 4)   # (its knot)

## the bellows on the hearth (their node's place: their foot, ToyLiving.BELLOWS; pressed, they squash down, scale.y; within
## the collider's 2.8 x 0.45 x 2.4): two walnut boards (a handle at their back), the pleated leather between them, brass tacks
## round it, a brass rosette on the top board, the nozzle block and the brass nozzle toward the fire (+x)
func _bellows() -> void:
	var half := [Vector2(0.95, 0.22), Vector2(0.75, 0.42), Vector2(0.45, 0.68), Vector2(0.1, 0.92), Vector2(-0.3, 1.04), Vector2(-0.64, 1.0), Vector2(-0.9, 0.82),
		Vector2(-1.04, 0.52), Vector2(-1.08, 0.2)]
	var lower := PackedVector2Array(); var upper := PackedVector2Array()
	for q in range(half.size() - 1, -1, -1): lower.push_back(Vector2(half[q].x, -half[q].y))
	for q: Vector2 in half: upper.push_back(q)
	var board := PackedVector2Array([Vector2(-1.38, 0.14), Vector2(-1.38, -0.14)]) + lower + upper
	for y: float in [0.06, 0.45]:
		xf = Transform3D(Basis(Vector3.RIGHT, Vector3(0, 0, 1), Vector3(0, -1, 0)), Vector3(0, y, 0)); k("walnut").extrude(board, 0.06, WALNUT_C.lightened(0.04)); _un()
	# the leather: round its outline from its back to its nozzle and back, pleated outward twice, a little inside the boards
	var loop := lower + upper; var rows := []; var ys := [0.06, 0.14, 0.225, 0.31, 0.39]; var bulge := [0.0, 0.1, 0.0, 0.1, 0.0]
	var n := loop.size(); var kt := k("brass", true)
	for q in range(n, -1, -1):   # (round it the other way: its faces outward)
		var i := q % n; var p := loop[i]; var pa := loop[(i - 1 + n) % n]; var pb := loop[(i + 1) % n]
		var tg := (pb - pa).normalized(); var o := Vector2(tg.y, -tg.x)   # (outward: the outline runs anticlockwise)
		var row := PackedVector3Array()
		for c in 5:
			var e: float = bulge[c] - 0.07; row.push_back(Vector3(p.x + o.x * e, ys[c], p.y + o.y * e))
		rows.push_back(row)
		if q > 0:   # (its tacks round the boards' edges)
			for y: float in [0.085, 0.365]: kt.ball(Vector3(p.x - o.x * 0.05, y, p.y - o.y * 0.05), Vector3(0.035, 0.03, 0.035), BRASS_C, 6, 3)
	k("satin").grid(rows, func(_r: int, c: int) -> Color: return Color("6b4a2f").darkened(0.25 if c % 2 == 0 else 0.0))
	k("brass").disc(Vector3(-0.2, 0.452, 0), 0.24, BRASS_C, 16)
	_torus("brass", Vector3(-0.2, 0.455, 0), Vector3.UP, 0.26, 0.022, BRASS_C.lightened(0.08), 16)
	# the nozzle block and the nozzle
	k("walnut").box(Vector3(0.7, 0.06, -0.2), Vector3(0.95, 0.39, 0.2), WALNUT_C.darkened(0.08), 0, 0.02)
	_olathe("brass", Vector3(0.9, 0.225, 0), Vector3.RIGHT, PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.08), Vector2(0.13, 0.14), Vector2(0.1, 0.3),
		Vector2(0.075, 0.44), Vector2(0.06, 0.47), Vector2(0.0, 0.47)]), BRASS_C, 16)

## the record on the gramophone (its node's place: its top's middle, ToyLiving.TURNTABLE; it turns round y): its face
## (LivingTex.record: its grooves, its label) and its edge
func _record(r: float) -> void:
	var kr := k("record"); var n := 64
	for i in n:
		var a0 := TAU * i / n; var a1 := TAU * (i + 1) / n
		var p1 := Vector3(cos(a0) * r, 0, sin(a0) * r); var p2 := Vector3(cos(a1) * r, 0, sin(a1) * r)
		kr.tri(Vector3.ZERO, p1, p2, Vector3.UP, Color(1, 1, 1), Vector2(0.5, 0.5), Vector2(0.5 + cos(a0) * 0.5, 0.5 + sin(a0) * 0.5), Vector2(0.5 + cos(a1) * 0.5, 0.5 + sin(a1) * 0.5))
	k("lacquer").cyl(Vector3(0, -0.05, 0), r, r, 0.05, Color("161515"), n, false)

## the clock's pendulum (its node's place: its pivot, PEND_PIVOT; it swings round z; it stays within 0.35 before and behind it):
## its suspension spring, its crutch block, its brass rod, the lyre round it (its two scrolled arms, its strings), its bob (a
## polished brass lens, a ring turned on its face) and its rating nut
func _pendulum() -> void:
	var kb := k("brass")
	k("steel").box(Vector3(-0.05, -0.45, -0.01), Vector3(0.05, 0.0, 0.01), Color("aab0b6"))
	kb.box(Vector3(-0.12, -0.62, -0.06), Vector3(0.12, -0.45, 0.06), BRASS_C.darkened(0.1), 0, 0.03)
	kb.box(Vector3(-0.065, -9.0, -0.025), Vector3(0.065, -0.62, 0.025), BRASS_C, 1, 0.015)
	for sx: float in [-1.0, 1.0]:
		kb.tube(_curve([Vector3(sx * 0.06, -1.55, 0), Vector3(sx * 0.5, -2.5, 0), Vector3(sx * 0.8, -3.8, 0), Vector3(sx * 0.62, -5.1, 0), Vector3(sx * 0.3, -6.0, 0),
			Vector3(sx * 0.06, -6.6, 0)], 6), 0.06, BRASS_C.lightened(0.04), 8)
		_torus("brass", Vector3(sx * 0.42, -2.12, 0), Vector3(0, 0, 1), 0.13, 0.04, BRASS_C.lightened(0.04), 14)
		kb.tube(PackedVector3Array([Vector3(sx * 0.3, -2.4, 0), Vector3(sx * 0.3, -6.0, 0)]), 0.018, BRASS_C.lightened(0.15), 5)
	for d: Vector3 in [Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		_olathe("brass", Vector3(0, -9.9, 0), d, PackedVector2Array([Vector2(1.1, 0.0), Vector2(1.08, 0.04), Vector2(0.95, 0.08), Vector2(0.7, 0.11), Vector2(0.35, 0.125), Vector2(0.0, 0.13)]), BRASS_C, 48)
	_torus("brass", Vector3(0, -9.9, 0.1), Vector3(0, 0, 1), 0.8, 0.025, BRASS_C.lightened(0.12), 40)
	kb.cyl(Vector3(0, -11.25, 0), 0.1, 0.1, 0.26, BRASS_C.darkened(0.1), 6, true, true, false)

## a hand of the clock's (its node's place: the dial's middle; it turns round z, pointing up at 0): blued steel, its boss round
## the arbor and a brass collet on it; the hour hand's spade, the minute hand's lance, the second hand's counterpoise
func _hand(h: String) -> void:
	var L := 1.6; var tail := 0.35; var w := 0.05; var rb := 0.16; var tip := []
	if h == "minute": L = 2.35; tail = 0.45; w = 0.04; rb = 0.12
	elif h == "second": L = 2.3; tail = 0.6; w = 0.022; rb = 0.08
	if h == "hour": tip = [Vector2(0.045, 0.9), Vector2(0.12, 0.96), Vector2(0.24, 1.1), Vector2(0.25, 1.22), Vector2(0.18, 1.3), Vector2(0.08, 1.33), Vector2(0.04, 1.4), Vector2(0.025, 1.5)]
	elif h == "minute": tip = [Vector2(0.032, 1.9), Vector2(0.08, 2.0), Vector2(0.05, 2.12)]
	else: tip = [Vector2(0.012, 2.0)]
	var right := PackedVector2Array([Vector2(w * 1.3, -tail), Vector2(w * 1.1, -rb - 0.02)])
	for q in 7: var a := lerpf(-1.25, 1.25, q / 6.0); right.push_back(Vector2(rb * cos(a), rb * sin(a)))
	right.push_back(Vector2(w, rb + 0.1))
	for p: Vector2 in tip: right.push_back(p)
	var poly := PackedVector2Array(right); poly.push_back(Vector2(0.0, L))
	for q in range(right.size() - 1, -1, -1): poly.push_back(Vector2(-right[q].x, right[q].y))
	k("steel").extrude(poly, 0.02, Color("1e2c4e"))
	if h == "second":
		xf = Transform3D(Basis.IDENTITY, Vector3(0, -0.45, 0)); k("steel").extrude(_circle(0.11, 16), 0.02, Color("1e2c4e")); _un()
	_olathe("brass", Vector3(0, 0, 0.02), Vector3(0, 0, 1), PackedVector2Array([Vector2(rb * 0.62, 0.0), Vector2(rb * 0.62, 0.02), Vector2(rb * 0.36, 0.045), Vector2(0.0, 0.05)]), BRASS_C.lightened(0.05), 12)
static func _circle(r: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n: var a := TAU * i / n; out.push_back(Vector2(cos(a), sin(a)) * r)
	return out
