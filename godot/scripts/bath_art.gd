class_name BathArt
extends RoomArt
## Stage 5-2's bathroom (5-3 until the yard went, 1.92.0) as it looks (1.89.0, B-83: the owner's guide, and "스테이지5-3 욕실이야. 최고화질 3d 모델링과 최고화질
## 그래픽으로만들어."), made the room's way and the kitchen's (RoomArt, RoomKit) with the bathroom's own pieces and
## pictures (BathTex): a family bathroom seen by a toy, about a sixteenth of a real one (a real wall tile's 15 cm is 2.5 m here):
##  round it: the porcelain floor tiles, the walls tiled in sea green up to a band of glass mosaic (to the ceiling's height in
##    the shower) and painted over it, the crown under the ceiling, the round ceiling light, its downlights and the extractor's
##    grille, the frosted window over the bath; the door (shut: its lever handle, the lock's thumb-turn, a bathrobe on its hook);
##  north: the oak double vanity on its chrome legs, its marble top, two vessel basins (the west one hot: it steams), their
##    taps, tooth mugs and toothbrushes, a soap dish, the toothpaste, a toothbrush, bottles; under it a bucket, toilet rolls,
##    cleaners, a plunger, towels; the glass shelf on its posts and the mirror over it with its light, jars, perfume, a plant;
##    the folded towels stacked up to the shelf; the tiled ledge east of it, its stairs, candles, salts, a snake plant; the
##    bath's spout on its face, its water pouring; the clothesline's cassette;
##  west: the linen cupboard and its doors, the towel rail on its tiled side and its towels, rolled towels and a wicker basket
##    on it; the shower (its mosaic tray and drain, its glass screen, the mixer, the rain head over it, a niche of bottles), the
##    tiled bench and its niches, bottles, a loofah; the bamboo caddy;
##  the middle: the drain, the upturned basin, the soap bars stacked up to it, the soap pump, the bath stool, a toy sailing
##    boat, a rubber duck, a loofah, a hairbrush on its back, the scales, a slick of soap;
##  east: the bath, full of bubble bath (its suds, its steam), its rims and panels, its marble deck, the tiled podium up its
##    west side, the sponges, bottles, salts and candles, the clothesline's hook;
##  south: the toilet on its tiled wall, its flush plate and roll, the brush, the washing machine, the towel ladder up to it,
##    the laundry basket, the pedal bin, a pair of bath slippers, the bath mat;
##  what moves (made once, ToyBathroom puts them): the rubber duck boat, the drain's water, the soap pump's head.
## ToyBathroom lays what stands in the way and calls these to draw what stands there, every piece inside its collider (a top
## drawn a little proud, a foot sunk into it a hand's breadth at most). Made once and kept (RoomArt.use("bathroom"): the
## bathroom's own meshes, materials and light, RoomLight's bath_light.res).

## the glare rule (stage 5 is not to dazzle, the owner's since 1.34.1; aim.tscn measures it): a bathroom is white porcelain,
## enamel, paint and towels; none is whiter than a matte white paint is (its corners' colours capped at this luminance,
## RoomKit.cap), as in the kitchen
const WHITE_CAP := 0.78
const CAPPED := ["plastic", "metal", "paint", "cloth", "towel", "ceramic", "enamel", "satin", "glass", "chrome", "paper", "steel", "marble"]
## the parts of the bathroom drawn as one mesh a material (RoomArt.k), as the kitchen's: its small things (det)
## keep a mesh to a part, faded out a way off
const ONE := ["north", "west", "middle", "east", "south", "gimmicks"]

const PAINT_C := Color("c9c2b4")     # the walls over the tiles: a warm greige (about 0.55 in the light, as the room's beige)
const CEIL_C := Color("c6c0b3")
const TRIM_C := Color("e4ded2")      # the crown, the casings, the door: white paint (capped)
const WHITE := Color("f1eee6")       # porcelain, enamel, the washing machine, white plastic (capped)
const CHROME := Color("cfd6dd")
const OAK_C := Color("b98a5c")       # the vanity's drawers: oiled oak
const CUP_C := Color("8fa6b8")       # the linen cupboard: a dusty blue satin paint
const BAMBOO_C := Color("d6b072")
const WICKER_C := Color("b98d55")
const DUCK_C := Color("f6c623")      # the rubber ducks: yellow, their beaks orange
const BEAK_C := Color("f07a1a")
const INK_C := Color("1d1a17")
const GLASS_EDGE := Color("7fb3a8")  # glass seen edge on: green
const GLOW_C := Color("ddd8cc")      # the lights (the glare rule: about 0.85)
const SOAP_CS := [Color("f4b6c8"), Color("c9b6e4"), Color("b8e0c8"), Color("f2e2c0"), Color("f6c4a0"), Color("b6d4ee")]
const TOWEL_CS := [Color("e8a0a8"), Color("efe6d2"), Color("7fb4c9"), Color("9cc49a"), Color("e9c46a"), Color("c9b6e4")]
## the tiles: to DADO (seven rows of 2.5 m) and the mosaic's band over them to BAND, its pencil trim to PENCIL; in the shower up
## to SHOWER_TILE and its band
const DADO := 17.5
const BAND := 18.7
const PENCIL := 19.0
const SHOWER_TILE := 32.5
## the frosted window in the east wall, over the bath: z from, z to, y from, y to
const WIN_B := [-14.0, 10.0, 21.0, 39.0]
## the shower's niche in the west wall: z from, to, y from, to
const NICHE := [-22.0, -15.0, 9.0, 14.0]

# ---------------- small things everything is made of ----------------
## (each kit keeps the turn it was last asked for with, RoomArt.k: all of them back to none)
func _un() -> void:
	xf = Transform3D.IDENTITY
	for kit: RoomKit in kits.values():
		if not kit.ident: kit.set_xf(xf)
func beam(p0: Vector3, p1: Vector3, w: float, h: float, c: Color, m := "wood") -> void:
	super(p0, p1, w, h, c, m); _un()
static func _h(a: float, b := 0.0) -> float: return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)
## a rounded rectangle's outline (x, z) about c, hx by hz, its corners r round in n steps each, anticlockwise (x toward z)
static func _rr(c: Vector2, hx: float, hz: float, r: float, n := 5) -> PackedVector2Array:
	var out := PackedVector2Array(); r = clampf(r, 0.01, minf(hx, hz) * 0.98)
	var cs := [Vector2(hx - r, hz - r), Vector2(-hx + r, hz - r), Vector2(-hx + r, -hz + r), Vector2(hx - r, -hz + r)]
	for q in 4:
		var o: Vector2 = cs[q]
		for i in n + 1:
			var t := PI * 0.5 * (q + float(i) / n)
			out.push_back(c + o + Vector2(cos(t), sin(t)) * r)
	return out
## an egg's outline (x, z) about c: hx along x (its round end toward +x if 'front' is 1, -x if -1), hz across it, its other
## end squarer ('sq'), narrower toward its round end by 'taper', m points
static func _egg(c: Vector2, hx: float, hz: float, front := 1.0, sq := 0.3, m := 28, taper := 0.16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in m:
		var t := TAU * i / m; var u := cos(t); var v := sin(t)
		var f := u * front   # (1 at the round end, -1 at the square one)
		var ex := 2.0 / (2.0 + sq * maxf(-f, 0.0) * 4.0)   # (squarer toward the back)
		var x := signf(u) * pow(absf(u), ex) * hx; var z := signf(v) * pow(absf(v), ex) * hz * (1.0 - taper * maxf(f, 0.0))
		out.push_back(c + Vector2(x, z))
	return out
## a box turned: its middle at 'at', its x along bx_, its y along by_ (h: its half sizes along them and along their cross)
func _obox(m: String, at: Vector3, bx_: Vector3, by_: Vector3, h: Vector3, col: Color, det := false, bev := 0.0) -> void:
	var X := bx_.normalized(); var Y := (by_ - X * by_.dot(X)).normalized(); xf = Transform3D(Basis(X, Y, X.cross(Y)), at)
	k(m, det).box(-h, h, col, 0, bev); _un()
## a turned outline (r, y) along d from 'at' (a lathe laid any way)
func _olathe(m: String, at: Vector3, d: Vector3, prof: PackedVector2Array, col: Color, n := 12, det := false) -> void:
	xf = toward(d, at); k(m, det).lathe(Vector3.ZERO, prof, col, n); _un()
## the outline grown (d > 0) or shrunk about its middle by d (each point along its way out from the middle: for the round,
## near-convex outlines here)
static func _grow(poly: PackedVector2Array, d: float) -> PackedVector2Array:
	var c := Vector2.ZERO
	for p in poly: c += p
	c /= maxf(poly.size(), 1)
	var out := PackedVector2Array()
	var m := poly.size()
	for i in m:
		var a := poly[(i - 1 + m) % m]; var b := poly[(i + 1) % m]; var t := (b - a).normalized(); var n := Vector2(t.y, -t.x)
		if n.dot(poly[i] - c) < 0.0: n = -n
		out.push_back(poly[i] + n * d)
	return out
## loops of an outline as one sheet: each [outline, y], from the first to the last, closed round (its faces out from the
## middle, or toward 'look' if given: Vector3.ZERO for none)
static func _loops(kit: RoomKit, loops: Array, col, look := Vector3.ZERO) -> void:
	var rows := []
	for L: Array in loops:
		var poly: PackedVector2Array = L[0]; var y: float = L[1]; var row := PackedVector3Array()
		for p in poly: row.push_back(Vector3(p.x, y, p.y))
		row.push_back(row[0]); rows.push_back(row)
	kit.grid(rows, col)
## a slab of an outline from y0 to y1, its top edge rounded over 'bev' (a quarter round in q steps), its top (and its underside
## if 'under')
static func _slab(kit: RoomKit, poly: PackedVector2Array, y0: float, y1: float, col: Color, bev := 0.0, q := 2, under := false, top_c := Color(0, 0, 0, 0)) -> void:
	while bev > 0.005 and Geometry2D.triangulate_polygon(_grow(poly, -bev)).is_empty(): bev *= 0.7   # (a bevel wider than a corner's round turns the corner inside out, and its top would not be drawn at all: the shower bench's, the ledge's and the toilet wall's were not)
	var loops := [[poly, y0]]
	if bev > 0.0:
		loops.push_back([poly, y1 - bev])
		for i in range(1, q + 1):
			var t := PI * 0.5 * i / q; loops.push_back([_grow(poly, -bev * (1.0 - cos(t))), y1 - bev + bev * sin(t)])
	else: loops.push_back([poly, y1])
	_loops(kit, loops, col)
	var last: PackedVector2Array = (loops[loops.size() - 1] as Array)[0]
	flat_poly(kit, last, y1, col if top_c.a == 0.0 else top_c)
	if under: flat_poly(kit, poly, y0, col, false)
## a rounded rectangular slab: _slab of _rr
static func _plate(kit: RoomKit, c: Vector3, hx: float, hz: float, r: float, y0: float, y1: float, col: Color, bev := 0.0, under := false, top_c := Color(0, 0, 0, 0)) -> void:
	_slab(kit, _rr(Vector2(c.x, c.z), hx, hz, r), y0, y1, col, bev, 2, under, top_c)
## a rectangle on a plane: at x (axis 0, its face toward +x if s > 0) or at z (axis 2), a0..a1 along the other way across,
## y0..y1; its picture in metres (u along it, v down), as tiles are laid
static func _rect(kit: RoomKit, axis: int, at: float, a0: float, a1: float, y0: float, y1: float, s: float, col: Color, top_c := Color(0, 0, 0, 0)) -> void:
	if a1 - a0 < 0.001 or y1 - y0 < 0.001: return
	var ct := col if top_c.a == 0.0 else top_c
	if axis == 0:
		quad4(kit, Vector3(at, y0, a0), Vector3(at, y0, a1), Vector3(at, y1, a1), Vector3(at, y1, a0), Vector3(s, 0, 0), col, col, ct, ct, Vector2(a0, -y0), Vector2(a1, -y0), Vector2(a1, -y1), Vector2(a0, -y1))
	else:
		quad4(kit, Vector3(a0, y0, at), Vector3(a1, y0, at), Vector3(a1, y1, at), Vector3(a0, y1, at), Vector3(0, 0, s), col, col, ct, ct, Vector2(a0, -y0), Vector2(a1, -y0), Vector2(a1, -y1), Vector2(a0, -y1))
## a flat rectangle facing up at y, its picture in metres as it lies
static func _top(kit: RoomKit, x0: float, z0: float, x1: float, z1: float, y: float, col: Color) -> void:
	kit.quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.UP, col, Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1))
## a ribbed rope of a path (the shower's hose: its rings a shade apart), r round
static func _ribbed(kit: RoomKit, path: PackedVector3Array, r: float, c0: Color, c1: Color, step := 0.3) -> void:
	var fine := PackedVector3Array()
	for i in path.size() - 1:
		var a := path[i]; var b := path[i + 1]; var n := maxi(int(ceil(a.distance_to(b) / step)), 1)
		for k in n: fine.push_back(a.lerp(b, float(k) / n))
	fine.push_back(path[path.size() - 1])
	var shape := PackedVector2Array()
	for i in 9: var t := TAU * i / 8.0; shape.push_back(Vector2(cos(t), sin(t)) * r)
	kit.sweep(fine, shape, func(row: int, _c: int) -> Color: return c0 if row % 2 == 0 else c1)
## a smooth path through these points (Catmull-Rom), m steps between each two
static func _curve(pts: Array, m := 6) -> PackedVector3Array:
	var out := PackedVector3Array(); var n := pts.size()
	for i in n - 1:
		var p0: Vector3 = pts[maxi(i - 1, 0)]; var p1: Vector3 = pts[i]; var p2: Vector3 = pts[i + 1]; var p3: Vector3 = pts[mini(i + 2, n - 1)]
		for k in m:
			var t := float(k) / m; var t2 := t * t; var t3 := t2 * t
			out.push_back(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.push_back(pts[n - 1]); return out

# ---------------- the bathroom's shell ----------------
## the bathroom round you: the floor's tiles, the ceiling and its lights, the walls tiled and painted, the crown, the window
func bath_shell() -> void:
	_bfloor(); _bceiling(); _bwalls(); _bwindow()

func _bfloor() -> void:
	if not keep: return
	region = "floor"; var rows := []; var uvs := []; var n := 14
	for j in n + 1:   # (rows along z, each along x: its face looks up)
		var row := PackedVector3Array(); var ur := PackedVector2Array()
		for i in n + 1:
			var p := Vector3(-HALF + 2.0 * HALF * i / n, 0.0, -HALF + 2.0 * HALF * j / n); row.push_back(p); ur.push_back(Vector2(p.x, p.z))
		rows.push_back(row); uvs.push_back(ur)
	k("floor_tile").grid(rows, func(r: int, c: int) -> Color:
		var e := minf(minf(r, n - r), minf(c, n - c)) / 2.0   # (0 at the walls, 1 two cells in: the floor a little darker by them)
		return Color(1, 1, 1).darkened(0.1 * (1.0 - minf(e, 1.0))), uvs)

func _bceiling() -> void:
	if not keep: return
	region = "ceil"; var rows := []; var n := 8
	for i in n + 1:   # (rows along x, each along z: its face looks down)
		var row := PackedVector3Array()
		for j in n + 1: row.push_back(Vector3(-HALF + 2.0 * HALF * i / n, TOP, -HALF + 2.0 * HALF * j / n))
		rows.push_back(row)
	k("ceil").grid(rows, func(r: int, c: int) -> Color:
		var e := minf(minf(r, n - r), minf(c, n - c)) / (n / 2.0)
		return CEIL_C.darkened(0.14 * (1.0 - e)))
	# the round light in the middle: its frosted dome in a white rim; downlights over the vanity, the bath and the door; the
	# extractor's grille over the shower
	var kp := k("plastic"); var kg := k("glow"); var kc := k("chrome")
	var L := Vector3(0.0, TOP, -6.0)
	kg.lathe(L, PackedVector2Array([Vector2(0.0, -1.25), Vector2(2.4, -1.18), Vector2(4.2, -0.95), Vector2(5.3, -0.55), Vector2(5.6, -0.4)]), GLOW_C, 32)
	kp.lathe(L, PackedVector2Array([Vector2(5.6, -0.4), Vector2(6.1, -0.32), Vector2(6.2, -0.12), Vector2(6.2, 0.0)]), WHITE, 32)
	for d: Vector3 in [Vector3(-16.0, TOP, -52.0), Vector3(16.0, TOP, -52.0), Vector3(46.0, TOP, -4.0), Vector3(0.0, TOP, 50.0), Vector3(-52.0, TOP, 30.0)]:
		kc.lathe(d, PackedVector2Array([Vector2(0.95, -0.12), Vector2(1.5, -0.12), Vector2(1.55, -0.04), Vector2(1.55, 0.0)]), CHROME, 20)
		kg.disc(d + Vector3(0, -0.12, 0), 0.95, GLOW_C, 20, 0.0, false)
	var F := Vector3(-53.0, TOP, -4.0)
	kp.box(Vector3(F.x - 2.6, TOP - 0.3, F.z - 2.6), Vector3(F.x + 2.6, TOP, F.z + 2.6), WHITE, 0, 0.12)
	var kd := k("metal")
	for i in 7:   # (its slats: dark between them)
		var z := F.z - 1.8 + i * 0.6
		kd.box(Vector3(F.x - 1.9, TOP - 0.34, z - 0.12), Vector3(F.x + 1.9, TOP - 0.3, z + 0.12), Color("3a3d40"))

## the walls: tiled to the dado (to SHOWER_TILE in the shower), the mosaic's band over the tiles and their pencil trim, painted
## over them, the crown under the ceiling; holes for the window, the door and the shower's niche
func _bwalls() -> void:
	if not keep: return
	region = "walls"
	var D: Array = ToyBathroom.DOOR; var dx0: float = D[0]; var dx1: float = D[1]; var dh: float = D[2]
	var z0: float = WIN_B[0]; var z1: float = WIN_B[1]; var wy0: float = WIN_B[2]; var wy1: float = WIN_B[3]
	var sh: Array = ToyBathroom.SHOWER; var sz0: float = sh[1]; var sz1: float = sh[3]
	# north (z = -70, facing +z), u along x
	_tiled(2, -HALF, 1.0, [[-HALF, HALF, 0.0, DADO]]); _band(2, -HALF, 1.0, -HALF, HALF, DADO); _paint(2, -HALF, 1.0, -HALF, HALF, PENCIL, TOP)
	# east (x = 70, facing -x), the window over the tiles
	_tiled(0, HALF, -1.0, [[-HALF, HALF, 0.0, DADO]]); _band(0, HALF, -1.0, -HALF, HALF, DADO)
	_paint(0, HALF, -1.0, -HALF, z0, PENCIL, TOP); _paint(0, HALF, -1.0, z1, HALF, PENCIL, TOP)
	_paint(0, HALF, -1.0, z0, z1, PENCIL, wy0); _paint(0, HALF, -1.0, z0, z1, wy1, TOP)
	# south (z = 70, facing -z), the door's opening
	_tiled(2, HALF, -1.0, [[-HALF, dx0, 0.0, DADO], [dx1, HALF, 0.0, DADO]]); _band(2, HALF, -1.0, -HALF, dx0, DADO); _band(2, HALF, -1.0, dx1, HALF, DADO)
	_paint(2, HALF, -1.0, -HALF, dx0, PENCIL, TOP); _paint(2, HALF, -1.0, dx1, HALF, PENCIL, TOP); _paint(2, HALF, -1.0, dx0, dx1, dh, TOP)
	# west (x = -70, facing +x): the shower's stretch tiled higher, round its niche
	var n0: float = NICHE[0]; var n1: float = NICHE[1]; var ny0: float = NICHE[2]; var ny1: float = NICHE[3]
	_tiled(0, -HALF, 1.0, [[-HALF, sz0, 0.0, DADO], [sz1, HALF, 0.0, DADO], [sz0, sz1, 0.0, ny0], [sz0, sz1, ny1, SHOWER_TILE], [sz0, n0, ny0, ny1], [n1, sz1, ny0, ny1]])
	_band(0, -HALF, 1.0, -HALF, sz0, DADO); _band(0, -HALF, 1.0, sz1, HALF, DADO); _band(0, -HALF, 1.0, sz0, sz1, SHOWER_TILE)
	_paint(0, -HALF, 1.0, -HALF, sz0, PENCIL, TOP); _paint(0, -HALF, 1.0, sz1, HALF, PENCIL, TOP); _paint(0, -HALF, 1.0, sz0, sz1, SHOWER_TILE + PENCIL - DADO, TOP)
	var kc := k("ceramic")
	for z: float in [sz0, sz1]:   # (the higher tiles' edges: a pencil trim up them)
		kc.tube(PackedVector3Array([Vector3(-HALF, PENCIL - 0.1, z), Vector3(-HALF, SHOWER_TILE + PENCIL - DADO, z)]), 0.16, WHITE, 8)
	# the niche in it: its inside of mosaic, its sill
	var km := k("mosaic"); var dn := 1.2
	_rect(km, 0, -HALF - dn, n0, n1, ny0, ny1, 1.0, Color(0.86, 0.86, 0.86))
	km.quad(Vector3(-HALF - dn, ny0, n0), Vector3(-HALF, ny0, n0), Vector3(-HALF, ny0, n1), Vector3(-HALF - dn, ny0, n1), Vector3.UP, Color(1, 1, 1), Vector2(n0, -dn), Vector2(n0, 0), Vector2(n1, 0), Vector2(n1, -dn))
	km.quad(Vector3(-HALF - dn, ny1, n0), Vector3(-HALF, ny1, n0), Vector3(-HALF, ny1, n1), Vector3(-HALF - dn, ny1, n1), Vector3.DOWN, Color(0.7, 0.7, 0.7), Vector2(n0, -dn), Vector2(n0, 0), Vector2(n1, 0), Vector2(n1, -dn))
	for zz: float in [n0, n1]:
		var s := 1.0 if zz == n0 else -1.0
		km.quad(Vector3(-HALF - dn, ny0, zz), Vector3(-HALF, ny0, zz), Vector3(-HALF, ny1, zz), Vector3(-HALF - dn, ny1, zz), Vector3(0, 0, s), Color(0.8, 0.8, 0.8), Vector2(-dn, -ny0), Vector2(0, -ny0), Vector2(0, -ny1), Vector2(-dn, -ny1))
	# the crown under the ceiling (the room's moulding, white)
	_trim(CROWN, [0, 1, 2, 3])
## the glazed tiles on a wall: at 'at' along axis (0: x, 2: z), facing s, each [from, to (along the wall), y from, y to]
func _tiled(axis: int, at: float, s: float, rects: Array) -> void:
	var kt := k("wall_tile")
	for r: Array in rects:   # (a little darker toward the floor)
		var y0: float = r[2]; var y1: float = r[3]
		_rect(kt, axis, at, r[0], r[1], y0, y1, s, Color(1, 1, 1).darkened(0.1 * (1.0 - smoothstep(0.0, 9.0, y0))), Color(1, 1, 1).darkened(0.1 * (1.0 - smoothstep(0.0, 9.0, y1))))
## the mosaic's band over the tiles (from y to its top, BAND - DADO up) and the white pencil trim over it
func _band(axis: int, at: float, s: float, a0: float, a1: float, y: float) -> void:
	var h := BAND - DADO; var e := 0.06 * s
	_rect(k("mosaic"), axis, at + e, a0, a1, y, y + h, s, Color(1, 1, 1))
	var p0 := Vector3(at + e, y + h + 0.15, a0) if axis == 0 else Vector3(a0, y + h + 0.15, at + e)
	var p1 := Vector3(at + e, y + h + 0.15, a1) if axis == 0 else Vector3(a1, y + h + 0.15, at + e)
	k("ceramic").tube(PackedVector3Array([p0, p1]), 0.17, WHITE, 8)
## the wall's paint from y0 to y1 (a little darker toward the floor, as the room's)
func _paint(axis: int, at: float, s: float, a0: float, a1: float, y0: float, y1: float) -> void:
	if a1 - a0 < 0.001 or y1 - y0 < 0.001: return
	var hs := [y0]
	for h: float in [26.0, 36.0]:
		if h > y0 + 0.01 and h < y1 - 0.01: hs.push_back(h)
	hs.push_back(y1)
	var rows := []
	for a: float in ([a0, a1] if s * (1.0 if axis == 2 else -1.0) > 0.0 else [a1, a0]):   # (the grid's face looks the way its rows run across: toward s)
		var row := PackedVector3Array()
		for h: float in hs: row.push_back(Vector3(at, h, a) if axis == 0 else Vector3(a, h, at))
		rows.push_back(row)
	k("paint").grid(rows, func(_r: int, c: int) -> Color: return PAINT_C.darkened(0.08 * (1.0 - smoothstep(PENCIL, 40.0, float(hs[c])))))

## the frosted window in the east wall over the bath: its reveal, its reeded glass with the day behind it, its white frame
## (the top-hung opener over the fixed pane, its handle), its marble sill
func _bwindow() -> void:
	if not keep: return
	region = "walls"
	var z0: float = WIN_B[0]; var z1: float = WIN_B[1]; var y0: float = WIN_B[2]; var y1: float = WIN_B[3]; var X := HALF; var D := 1.4
	var kp := k("paint")
	kp.quad(Vector3(X, y1, z0), Vector3(X + D, y1, z0), Vector3(X + D, y1, z1), Vector3(X, y1, z1), Vector3.DOWN, TRIM_C)
	kp.quad(Vector3(X, y0, z0), Vector3(X + D, y0, z0), Vector3(X + D, y1, z0), Vector3(X, y1, z0), Vector3.BACK, TRIM_C)
	kp.quad(Vector3(X, y0, z1), Vector3(X + D, y0, z1), Vector3(X + D, y1, z1), Vector3(X, y1, z1), Vector3.FORWARD, TRIM_C)
	region = "view"
	k("frost").quad(Vector3(X + D, y0, z0), Vector3(X + D, y0, z1), Vector3(X + D, y1, z1), Vector3(X + D, y1, z0), Vector3.LEFT, Color(1, 1, 1), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	region = "walls"
	var kf := k("plastic"); var fx0 := X + D - 0.5; var fx1 := X + D - 0.05; var ym := y1 - 6.0; var zm := (z0 + z1) * 0.5
	for b: Array in [[z0, z0 + 0.9, y0, y1], [z1 - 0.9, z1, y0, y1], [z0, z1, y1 - 0.9, y1], [z0, z1, y0, y0 + 0.9], [z0, z1, ym - 0.45, ym + 0.45], [zm - 0.45, zm + 0.45, y0, ym]]:
		kf.box(Vector3(fx0, b[2], b[0]), Vector3(fx1, b[3], b[1]), WHITE, 0, 0.1)
	# the opener's sash over the pane (a little in from the frame) and its handle
	kf.box(Vector3(fx0 - 0.35, ym + 0.45, z0 + 0.9), Vector3(fx0, ym + 1.1, z1 - 0.9), WHITE, 0, 0.08)
	kf.box(Vector3(fx0 - 0.35, y1 - 1.5, z0 + 0.9), Vector3(fx0, y1 - 0.9, z1 - 0.9), WHITE, 0, 0.08)
	var kc := k("chrome")
	kc.box(Vector3(fx0 - 0.75, ym + 0.55, zm - 0.3), Vector3(fx0 - 0.35, ym + 0.95, zm + 0.3), CHROME, 0, 0.1)
	kc.box(Vector3(fx0 - 0.95, ym + 0.65, zm - 1.6), Vector3(fx0 - 0.7, ym + 0.85, zm + 0.2), CHROME, 0, 0.08)
	# the casing round it on the wall, the sill (marble) under it
	var e := 1.2
	for b: Array in [[z0 - e, z0, y0, y1 + e], [z1, z1 + e, y0, y1 + e], [z0 - e, z1 + e, y1, y1 + e]]:
		kp.box(Vector3(X - 0.3, b[2], b[0]), Vector3(X + 0.02, b[3], b[1]), TRIM_C, 0, 0.08)
	_plate(k("marble"), Vector3(X + (D - 1.2) * 0.5, 0.0, (z0 + z1) * 0.5), (D + 1.2) * 0.5, (z1 - z0) * 0.5 + 1.6, 0.3, y0 - 0.5, y0, Color(1, 1, 1), 0.15)
	kp.box(Vector3(X - 0.3, y0 - 2.2, z0 - 0.8), Vector3(X + 0.02, y0 - 0.5, z1 + 0.8), TRIM_C, 0, 0.06)

# ---------------- north: the vanity, what is on it and under it, the shelf, the mirror, the towels, the ledge ----------------
## the double vanity along the north wall, x0..x1 and z0..z1: its carcass of oak from 'foot' up to its marble top (top), three
## bays of two drawers each along its front with their chrome bar pulls, its marble upstand along the wall, its chrome legs
## along its front (open under it, in its shade)
func vanity(x0: float, z0: float, x1: float, z1: float, foot: float, top: float, legs: Array) -> void:
	if not live(): return
	var ko := k("oak"); var kc := k("chrome"); var front := z1 - 0.45; var yt := top - 0.9
	ko.box(Vector3(x0, foot, z0), Vector3(x1, yt, front), OAK_C.darkened(0.1), 0, 0.12)
	var bays := [[x0 + 0.3, -12.15], [-11.85, 11.85], [12.15, x1 - 0.3]]
	var rows := [[foot + 0.25, (foot + yt) * 0.5 - 0.1], [(foot + yt) * 0.5 + 0.1, yt - 0.2]]
	for bi in bays.size():
		for ri in rows.size():
			var b: Array = bays[bi]; var r: Array = rows[ri]; var xa: float = b[0]; var xb: float = b[1]; var ya: float = r[0]; var yb: float = r[1]
			var c := OAK_C.lerp(Color("a5764b") if _h(bi, ri) < 0.5 else Color("c99a6a"), _h(ri + 0.5, bi + 3.0) * 0.6)
			ko.box(Vector3(xa, ya, front), Vector3(xb, yb, front + 0.36), c, 0, 0.1, Vector2(_h(bi, ri) * 6.0, _h(ri, bi) * 2.0))
			_bar_pull(kc, Vector3((xa + xb) * 0.5, yb - 0.95, front + 0.36), minf((xb - xa) * 0.2, 3.6))
	var km := k("marble")
	_plate(km, Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5 - 0.02), (x1 - x0) * 0.5, (z1 - z0) * 0.5 - 0.02, 0.35, yt, top, Color(1, 1, 1), 0.25)
	km.box(Vector3(x0, top, z0), Vector3(x1, top + 1.1, z0 + 0.3), Color(0.95, 0.95, 0.95), 0, 0.08)
	for x: float in legs:
		kc.lathe(Vector3(x, 0.0, z1 - 1.0), PackedVector2Array([Vector2(0.48, 0.0), Vector2(0.48, 0.22), Vector2(0.36, 0.3), Vector2(0.4, 0.5), Vector2(0.4, foot - 0.32), Vector2(0.52, foot - 0.22), Vector2(0.52, foot), Vector2(0.0, foot)]), CHROME, 16)
## a chrome bar pull on a front facing +z, its middle at p, hl either way along x: the bar on its two posts
static func _bar_pull(kc: RoomKit, p: Vector3, hl: float) -> void:
	var o := 0.55
	kc.tube(PackedVector3Array([p + Vector3(-hl, 0, o), p + Vector3(hl, 0, o)]), 0.16, CHROME, 10, true)
	for s: float in [-1.0, 1.0]:
		kc.tube(PackedVector3Array([p + Vector3(s * (hl - 0.3), 0, 0.0), p + Vector3(s * (hl - 0.3), 0, o)]), 0.11, CHROME, 8)

## a vessel basin on the vanity at c: white porcelain, a square r either way with its corners rounded (1.89.0: so its rim's
## colliders, ToyBathroom._ring's, fit it as drawn; it was round), wider up to its rim (rim over its foot), its lip, its hollow
## down to its floor, its chrome drain; the hot one's water steaming
func vessel(c: Vector3, r: float, rim: float, floor_: float, hot: bool) -> void:
	if not live(): return
	var kc := k("ceramic"); var o := Vector2(c.x, c.z); var f := r / 4.0; var loops := []
	for q: Array in [[2.9, 0.5, 0.0], [3.5, 0.55, 0.12], [3.82, 0.6, 0.38], [3.95, 0.62, 0.62], [4.0, 0.65, rim - 0.06], [3.95, 0.62, rim], [3.78, 0.5, rim], [3.7, 0.45, rim - 0.08], [3.45, 0.42, rim * 0.62], [3.0, 0.38, floor_ + 0.12], [2.2, 0.3, floor_ + 0.02]]:   # [half its width, its corners' round, its height] from its foot out and up over its lip, then in and down its hollow
		loops.push_back([_rr(o, float(q[0]) * f, float(q[0]) * f, float(q[1]) * f), c.y + float(q[2])])
	_loops(kc, loops, WHITE)
	flat_poly(kc, _rr(o, 2.2 * f, 2.2 * f, 0.3 * f), c.y + floor_ + 0.02, WHITE)
	k("chrome", true).lathe(c + Vector3(0, floor_, 0), PackedVector2Array([Vector2(0.55, 0.0), Vector2(0.55, 0.04), Vector2(0.45, 0.08), Vector2(0.0, 0.09)]), CHROME, 16)
	if hot:
		var w := c.y + floor_ + 0.4   # (its water a little under its rim: you stand in it, BOWL_FLOOR)
		flat_poly(k("bathwater"), _rr(o, 3.56 * f, 3.56 * f, 0.43 * f), w, Color(0.8, 0.88, 0.88, 0.75))
		_steam_at(Vector3(c.x, w, c.z), r * 0.6, 5.0)
## steam rising off hot water at c: three sheets crossed, r either way, h high, faint at their foot and gone at their top (its
## picture rises: flow())
func _steam_at(c: Vector3, r: float, h: float) -> void:
	var ks := k("steam")
	for i in 3:
		var a := PI * i / 3.0 + 0.4; var d := Vector3(cos(a), 0, sin(a)) * r
		var rows := []; var uvs := []
		for j in 4:
			var y := h * j / 3.0; var sway := Vector3(sin(j * 1.7 + i) * 0.3 * j, y, cos(j * 1.3 + i) * 0.3 * j)
			rows.push_back(PackedVector3Array([c - d + sway, c + d + sway])); uvs.push_back(PackedVector2Array([Vector2(0, 1.0 - j / 3.0), Vector2(1, 1.0 - j / 3.0)]))
		ks.grid(rows, func(row: int, _c: int) -> Color: return Color(1, 1, 1, [0.0, 0.5, 0.32, 0.0][row]), uvs)

## a vessel basin's tall mixer on the vanity at 'at' (its foot), its spout over 'to': its chrome column, its arched spout and
## aerator, its lever on the side (a red dot on the hot one, blue on the cold); the hot one runs a thin stream into its basin
func tap(at: Vector3, to: Vector3, hot: bool) -> void:
	if not live(): return
	var kc := k("chrome"); var h := 4.6
	kc.lathe(at, PackedVector2Array([Vector2(0.72, 0.0), Vector2(0.72, 0.12), Vector2(0.5, 0.24), Vector2(0.44, 0.4), Vector2(0.4, h), Vector2(0.0, h)]), CHROME, 18)
	var top := at + Vector3(0, h - 0.25, 0); var tip := Vector3(to.x, at.y + h - 0.2, to.z)
	kc.tube(_curve([top, top + Vector3(0, 0.75, 0.3), top + Vector3(0, 1.1, 1.3), Vector3(to.x, at.y + h + 0.95, to.z - 1.2), Vector3(to.x, at.y + h + 0.45, to.z - 0.15), tip], 5), 0.3, CHROME, 12, true)
	k("metal", true).disc(tip + Vector3(0, -0.03, 0), 0.22, Color("4a4d52"), 10, 0.0, false)
	_olathe("chrome", at + Vector3(0.3, 3.3, 0), Vector3.RIGHT, PackedVector2Array([Vector2(0.34, 0.0), Vector2(0.34, 0.55), Vector2(0.28, 0.62), Vector2(0.0, 0.62)]), CHROME, 14)
	beam(at + Vector3(0.62, 3.45, 0.0), at + Vector3(0.62, 4.1, -1.15), 0.3, 0.14, CHROME, "chrome")
	_olathe("plastic", at + Vector3(0.92, 3.3, 0), Vector3.RIGHT, PackedVector2Array([Vector2(0.15, 0.0), Vector2(0.15, 0.02), Vector2(0.0, 0.03)]), Color("d8433a") if hot else Color("3f7fd0"), 10, true)
	if hot:
		var wy := at.y + ToyBathroom.BOWL_FLOOR + 0.4
		k("fall").tube(PackedVector3Array([tip + Vector3(0, -0.05, 0), Vector3(tip.x, wy + 0.02, tip.z)]), PackedFloat32Array([0.11, 0.08]), Color(1, 1, 1, 0.8), 8)
		k("suds").disc(Vector3(tip.x, wy + 0.02, tip.z), 0.6, Color(1, 1, 1, 0.9), 12)

## a tooth mug at 'at', r round, h high (i: which: sage or blue), its toothbrushes standing in it
func cup(at: Vector3, r: float, h: float, i: int) -> void:
	if not live(): return
	var c: Color = Color("9cc49a") if i % 2 == 0 else Color("7fb4c9")
	# (its hollow 0.55 deep, its floor that far under its rim: the mug's top in the way is where something is drawn, within
	# 0.6 of it, the room's rule; from the vanity you see no more of it, from the shelf its floor)
	var fl := h - 0.55
	k("ceramic").lathe(at, PackedVector2Array([Vector2(r * 0.84, 0.0), Vector2(r * 0.9, 0.08), Vector2(r, h - 0.1), Vector2(r - 0.04, h), Vector2(r - 0.16, h), Vector2(r - 0.2, h - 0.12), Vector2(r * 0.76, fl + 0.05), Vector2(0.0, fl)]), c, 22)
	var brushes := [[Vector3(-0.35, 0.3, 0.2), Vector3(-0.8, 0.0, 0.3), Color("e86a8a")], [Vector3(0.3, 0.3, -0.15), Vector3(0.75, 0.0, -0.35), Color("4aa3c8")]] if i % 2 == 0 else [[Vector3(0.0, 0.3, 0.1), Vector3(0.45, 0.0, 0.6), Color("f0b43c")]]
	for b: Array in brushes:
		var foot: Vector3 = at + (b[0] as Vector3); var lean: Vector3 = b[1]; var d := (Vector3.UP * (h + 1.6) + lean).normalized()
		var tip := foot + d * (h + 1.8); foot += d * ((fl - 0.3) / d.y)   # (from the hollow's floor, as they stood)
		_brush(foot, tip, b[2])
## a toothbrush standing from its foot to its head's tip, its bristles out to one side
func _brush(foot: Vector3, tip: Vector3, col: Color) -> void:
	var d := (tip - foot).normalized(); var L := foot.distance_to(tip)
	var side := d.cross(Vector3.UP); side = side.normalized() if side.length_squared() > 1e-4 else Vector3.RIGHT
	var fw := side.cross(d).normalized()
	k("plastic", true).tube(PackedVector3Array([foot, foot + d * L * 0.66, foot + d * L * 0.74 + fw * 0.05, tip]), PackedFloat32Array([0.12, 0.14, 0.07, 0.09]), col, 8, true)
	_obox("plastic", foot + d * L * 0.86 + fw * 0.07, d, fw, Vector3(L * 0.12, 0.05, 0.11), col, true, 0.03)
	_obox("cloth", foot + d * L * 0.86 + fw * 0.2, d, fw, Vector3(L * 0.11, 0.1, 0.1), Color("eef0ee"), true)

## the soap dish on the vanity at 'at': a white porcelain oval, its rim, ridges across its hollow, a bar of pink soap on them
func soap_dish(at: Vector3) -> void:
	if not live(): return
	var kc := k("ceramic")
	_slab(kc, _egg(Vector2(at.x, at.z), 2.1, 1.4, 1.0, 0.0, 28, 0.0), at.y, at.y + 0.42, WHITE, 0.12, 2, false, WHITE.darkened(0.08))
	for q in 5: kc.box(Vector3(at.x - 1.3 + q * 0.6, at.y + 0.42, at.z - 0.85), Vector3(at.x - 1.12 + q * 0.6, at.y + 0.48, at.z + 0.85), WHITE, 0, 0.03)
	k("satin").box(Vector3(at.x - 1.25, at.y + 0.47, at.z - 0.8), Vector3(at.x + 1.25, at.y + 0.75, at.z + 0.8), Color("f4b6c8"), 0, 0.12)

## the toothpaste lying on the vanity at 'at' along d: its tube (white, a red band by its cap, a blue stripe), flattened toward
## its crimped end, its shoulder and cap
func toothpaste(at: Vector3, d: Vector3) -> void:
	if not live(): return
	var u := d.normalized(); var side := Vector3.UP.cross(u).normalized(); var L := 3.7; var c0 := at - u * (L * 0.5 - 0.55)
	var rows := []; var n := 12; var m := 14
	for j in n + 1:
		var t := float(j) / n; var w := lerpf(0.34, 0.54, smoothstep(0.3, 1.0, t)); var hh := lerpf(0.34, 0.05, smoothstep(0.25, 1.0, t))
		var c := c0 + u * t * (L - 0.75) + Vector3(0, hh, 0); var row := PackedVector3Array()
		for q in m + 1:
			var a := -TAU * q / m; row.push_back(c + side * cos(a) * w + Vector3.UP * sin(a) * hh)
		rows.push_back(row)
	k("plastic").grid(rows, func(r: int, q: int) -> Color: return Color("d8433a") if r <= 2 else (Color("3f7fd0") if q in [3, 4] else WHITE))
	_obox("plastic", c0 + u * (L - 0.75) + u * 0.18 + Vector3(0, 0.05, 0), u, Vector3.UP, Vector3(0.18, 0.04, 0.56), WHITE)
	_olathe("plastic", c0 + Vector3(0, 0.34, 0), -u, PackedVector2Array([Vector2(0.34, 0.0), Vector2(0.2, 0.2), Vector2(0.24, 0.22), Vector2(0.26, 0.6), Vector2(0.0, 0.62)]), WHITE, 14)

## a bottle at 'at', r round and h high to its shoulder (its cap or pump over it): i says which (BOTTLES)
const BOTTLES := [   # [its kind, its colour, its cap's, its label's]
	["pump", "f2e6d0", "cfd6dd", "6f8fa6"], ["dropper", "b06a2a", "2a2a2a", "efe6d2"], ["screw", "4fb0a8", "f1eee6", "f1eee6"],
	["trigger", "3b7bd0", "f1eee6", "f1eee6"], ["screw", "f1eee6", "2f6fc0", "e0423a"], ["trigger", "e985a8", "f1eee6", "f1eee6"],
	["flip", "5aa66a", "f1eee6", "f1eee6"], ["flip", "9a7ac0", "f1eee6", "f1eee6"], ["pump", "f08a5d", "f1eee6", "f1eee6"],
	["flip", "f0a0b8", "f1eee6", "7fb4c9"], ["dropper", "7fb3a8", "c9a24a", "efe6d2"], ["jug", "2f6fc0", "f1eee6", "f2c94a"],
]
func bottle(at: Vector3, r: float, h: float, i: int) -> void:
	if not live(): return
	var B: Array = BOTTLES[i % BOTTLES.size()]; var kind: String = B[0]; var c := Color(B[1]); var cc := Color(B[2]); var cl := Color(B[3])
	var mb := "glass" if kind == "dropper" else "plastic"
	if kind == "jug":
		var kp := k("plastic")
		kp.box(Vector3(at.x - r * 0.88, at.y, at.z - r * 0.6), Vector3(at.x + r * 0.88, at.y + h, at.z + r * 0.6), c, 0, 0.45)
		k("paper").box(Vector3(at.x - r * 0.7, at.y + h * 0.25, at.z - r * 0.62), Vector3(at.x + r * 0.7, at.y + h * 0.7, at.z - r * 0.58), cl)
		kp.tube(_curve([at + Vector3(-r * 0.55, h - 0.05, 0), at + Vector3(-r * 0.45, h + 0.6, 0), at + Vector3(r * 0.1, h + 0.62, 0), at + Vector3(r * 0.2, h - 0.05, 0)], 4), 0.2, c, 8)
		kp.cyl(at + Vector3(r * 0.5, h - 0.1, 0), 0.48, 0.45, 0.62, cc, 14)
		return
	k(mb).lathe(at, PackedVector2Array([Vector2(r * 0.94, 0.0), Vector2(r, 0.16), Vector2(r, h * 0.72), Vector2(r * 0.9, h * 0.82), Vector2(r * 0.5, h * 0.93), Vector2(r * 0.34, h * 0.95), Vector2(r * 0.34, h), Vector2(0.0, h)]), c, 18)
	k("paper").lathe(at, PackedVector2Array([Vector2(r + 0.02, h * 0.22), Vector2(r + 0.02, h * 0.6)]), cl, 18)
	var kc := k("plastic"); var t := at + Vector3(0, h, 0)
	match kind:
		"pump":
			kc.cyl(t, r * 0.42, r * 0.4, 0.28, cc, 14); kc.cyl(t + Vector3(0, 0.28, 0), 0.12, 0.12, 0.32, cc, 8)
			kc.box(t + Vector3(-0.3, 0.6, -0.3), t + Vector3(0.3, 0.9, 0.3), cc, 0, 0.1); kc.box(t + Vector3(-0.1, 0.68, 0.3), t + Vector3(0.1, 0.84, 0.9), cc, 0, 0.04)
		"flip":
			kc.lathe(t, PackedVector2Array([Vector2(r * 0.62, 0.0), Vector2(r * 0.6, 0.55), Vector2(r * 0.5, 0.68), Vector2(0.0, 0.7)]), cc, 16)
			k("metal", true).box(t + Vector3(-r * 0.6, 0.38, -0.02), t + Vector3(r * 0.6, 0.42, 0.02), cc.darkened(0.3))
		"screw":
			kc.lathe(t, PackedVector2Array([Vector2(r * 0.55, 0.0), Vector2(r * 0.55, 0.5), Vector2(r * 0.48, 0.6), Vector2(0.0, 0.6)]), cc, 20, false)
		"dropper":
			kc.cyl(t, r * 0.42, r * 0.4, 0.32, cc, 14); kc.ball(t + Vector3(0, 0.6, 0), Vector3(0.26, 0.32, 0.26), cc, 10, 7)
		"trigger":
			kc.cyl(t, r * 0.46, r * 0.42, 0.25, cc, 14)
			kc.box(t + Vector3(-0.32, 0.22, -0.4), t + Vector3(0.32, 0.72, 0.5), cc, 0, 0.14)
			kc.box(t + Vector3(-0.2, 0.42, 0.5), t + Vector3(0.2, 0.66, 1.25), cc, 0, 0.08)
			kc.box(t + Vector3(-0.13, 0.0, 0.55), t + Vector3(0.13, 0.42, 0.75), cc.darkened(0.12), 0, 0.05)

## a folded flannel on the vanity, lo to hi: terry, its woven border
func flannel(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c: Color = TOWEL_CS[5]; var kt := k("towel")
	kt.cushion(lo, hi, c, 0.22, 0.4, 0.05, 6)
	kt.box(Vector3(lo.x + 0.2, hi.y - 0.07, hi.z - 1.0), Vector3(hi.x - 0.2, hi.y - 0.02, hi.z - 0.65), c.darkened(0.16))

## a toothbrush lying on its back on the vanity at 'at' along d (its handle back from it, its head forward), its bristles up
func toothbrush(at: Vector3, d: Vector3) -> void:
	if not live(): return
	var u := d.normalized(); var side := Vector3.UP.cross(u).normalized(); var col := Color("4fb0a8")
	k("plastic").tube(PackedVector3Array([at - u * 2.5 + Vector3(0, 0.13, 0), at - u * 0.6 + Vector3(0, 0.16, 0), at + u * 0.3 + Vector3(0, 0.1, 0), at + u * 1.65 + Vector3(0, 0.08, 0)]), PackedFloat32Array([0.13, 0.15, 0.08, 0.08]), col, 10, true)
	var hd := at + u * 1.05 + Vector3(0, 0.07, 0)
	_obox("plastic", hd, u, Vector3.UP, Vector3(0.62, 0.05, 0.2), col, false, 0.04)
	var kb := k("cloth", true)
	for q in 6:
		for s in 3:
			var p := hd + u * (-0.5 + q * 0.2) + side * (s - 1) * 0.12 + Vector3(0, 0.02, 0)
			kb.cyl(p, 0.055, 0.05, 0.11 + 0.02 * sin(q * 1.3 + s), Color("6fa8d8") if (q + s) % 3 == 0 else Color("eef0ee"), 6)

## the bucket under the vanity at 'at': blue plastic, its rolled rim, its handle laid down, a cloth over its edge
func bucket(at: Vector3, r0: float, r1: float, h: float) -> void:
	if not live(): return
	var kp := k("plastic"); var c := Color("8fc1d6")
	kp.lathe(at, PackedVector2Array([Vector2(r0 - 0.1, 0.0), Vector2(r0, 0.12), Vector2(r1 - 0.05, h - 0.3), Vector2(r1 + 0.12, h - 0.2), Vector2(r1 + 0.12, h - 0.02), Vector2(r1 - 0.02, h), Vector2(r1 - 0.14, h - 0.1), Vector2(r0 - 0.16, 0.25), Vector2(0.0, 0.22)]), c, 24)
	kp.tube(_curve([at + Vector3(-r1 - 0.05, h - 0.5, 0), at + Vector3(-r1 * 0.7, h - 0.3, -r1 * 0.9), at + Vector3(0, h - 0.25, -r1 - 0.6), at + Vector3(r1 * 0.7, h - 0.3, -r1 * 0.9), at + Vector3(r1 + 0.05, h - 0.5, 0)], 4), 0.1, Color("6f8ea0"), 6)
	var kt := k("towel"); var cl: Color = TOWEL_CS[4]
	var rows := []
	for j in 5:
		var t := float(j) / 4.0; var row := PackedVector3Array()
		for q in 7:
			var a := -0.9 + 1.8 * q / 6.0; var dir := Vector3(sin(a), 0, cos(a))
			var p: Vector3   # (inside the bucket over its rim, then down its outside)
			if t > 0.5: p = at + dir * (r1 + 0.18) + Vector3(0, h + 0.05 - (t - 0.5) * 2.0 * 1.8, 0)
			else: p = at + dir * lerpf(r1 - 1.2, r1 + 0.18, t * 2.0) + Vector3(0, h + 0.12 - 0.07 * t, 0)
			row.push_back(p)
		rows.push_back(row)
	kt.grid(rows, cl, [], true)

## a toilet roll standing at 'at' (white paper round its brown core)
func loo_roll(at: Vector3) -> void:
	if not live(): return
	k("paper").lathe(at, PackedVector2Array([Vector2(0.32, 0.0), Vector2(0.66, 0.0), Vector2(0.76, 0.04), Vector2(0.78, 0.12), Vector2(0.78, 1.48), Vector2(0.76, 1.56), Vector2(0.66, 1.6), Vector2(0.32, 1.6)]), WHITE.darkened(0.04), 20)
	k("paper", true).lathe(at, PackedVector2Array([Vector2(0.32, 1.6), Vector2(0.27, 1.6), Vector2(0.27, 0.1)]), Color("a77d52"), 14)
	k("metal", true).disc(at + Vector3(0, 0.12, 0), 0.27, Color("3a3430"), 12)

## a sink plunger under the vanity at 'at': its red rubber cup, its wooden handle up out of it
func plunger(at: Vector3) -> void:
	if not live(): return
	k("plastic").lathe(at, PackedVector2Array([Vector2(1.25, 0.0), Vector2(1.28, 0.12), Vector2(1.15, 0.55), Vector2(0.8, 1.05), Vector2(0.34, 1.32), Vector2(0.2, 1.4), Vector2(0.0, 1.4)]), Color("b8322c"), 22)
	k("wood").lathe(at + Vector3(0, 1.3, 0), PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 4.0), Vector2(0.12, 4.22), Vector2(0.0, 4.28)]), Color("c9a06a"), 10)

## towels folded and stacked from lo to hi (as many as its height allows), each a colour, each a little askew
func towel_pile(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var kt := k("towel"); var n := maxi(int(round((hi.y - lo.y) / 0.8)), 2); var t := (hi.y - lo.y) / n
	for i in n:
		var c: Color = TOWEL_CS[int(_h(lo.x + i, lo.z) * TOWEL_CS.size()) % TOWEL_CS.size()]
		var e := Vector3(0.15 * _h(i, lo.x), 0.0, 0.15 * _h(lo.z, i))
		var a := Vector3(lo.x, lo.y + i * t, lo.z) + e; var b := Vector3(hi.x, lo.y + (i + 1) * t, hi.z) - Vector3(0.3 - e.x, 0.0, 0.3 - e.z)
		kt.cushion(a, b, c, 0.3, 0.5, 0.06, 6)
		kt.box(Vector3(a.x + 0.25, b.y - t * 0.45, b.z - 0.04), Vector3(b.x - 0.25, b.y - t * 0.3, b.z + 0.03), c.darkened(0.18))

## the glass shelf under the mirror, x0..x1 and z0..z1, its top at y: its slab of clear glass (green at its edges), the chrome
## clamps that hold it to the wall, its posts down to the vanity along its front and their collars
func glass_shelf(x0: float, z0: float, x1: float, z1: float, y: float, posts: Array) -> void:
	if not live(): return
	var t := 0.5; var kg := k("clear"); var c := Color(0.86, 0.96, 0.93, 0.26)
	kg.quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.UP, c)
	kg.quad(Vector3(x0, y - t, z0), Vector3(x1, y - t, z0), Vector3(x1, y - t, z1), Vector3(x0, y - t, z1), Vector3.DOWN, c)
	var ke := k("glass")
	ke.quad(Vector3(x0, y - t, z1), Vector3(x1, y - t, z1), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.BACK, GLASS_EDGE)
	ke.quad(Vector3(x1, y - t, z0), Vector3(x1, y - t, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3.RIGHT, GLASS_EDGE)
	ke.quad(Vector3(x0, y - t, z0), Vector3(x0, y - t, z1), Vector3(x0, y, z1), Vector3(x0, y, z0), Vector3.LEFT, GLASS_EDGE)
	var kc := k("chrome")
	for x: float in [x0 + 10.0, (x0 + x1) * 0.5, x1 - 10.0]:
		kc.box(Vector3(x - 0.9, y - t - 0.35, z0), Vector3(x + 0.9, y + 0.12, z0 + 1.6), CHROME, 0, 0.1)
	for x: float in posts:
		var p := Vector3(x, ToyBathroom.SINK_Y, z1 - 0.9)
		kc.lathe(p, PackedVector2Array([Vector2(0.62, 0.0), Vector2(0.62, 0.12), Vector2(0.35, 0.22), Vector2(0.35, y - t - 0.4 - p.y), Vector2(0.55, y - t - 0.3 - p.y), Vector2(0.55, y + 0.04 - p.y), Vector2(0.0, y + 0.04 - p.y)]), CHROME, 16)

## the mirror on the north wall, x0..x1 and y0..y1: its glass (the bathroom in it, out of focus: no mirror is drawn twice), its
## slim frame, the light over it
func mirror(x0: float, x1: float, y0: float, y1: float) -> void:
	if not live(): return
	var z := -HALF + 0.35
	k("mirror").quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), Vector3.BACK, Color(1, 1, 1), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	var kc := k("chrome"); var f := 0.45
	for b: Array in [[x0 - f, x1 + f, y0 - f, y0], [x0 - f, x1 + f, y1, y1 + f], [x0 - f, x0, y0, y1], [x1, x1 + f, y0, y1]]:
		kc.box(Vector3(b[0], b[2], -HALF), Vector3(b[1], b[3], z + 0.12), Color("aeb5bc"), 0, 0.1)
	var ly := y1 + 1.6
	kc.box(Vector3(x0 + 8.0, ly - 0.45, -HALF), Vector3(x1 - 8.0, ly + 0.45, -HALF + 1.3), CHROME, 0, 0.2)
	k("glow").quad(Vector3(x0 + 8.4, ly - 0.47, -HALF + 0.2), Vector3(x1 - 8.4, ly - 0.47, -HALF + 0.2), Vector3(x1 - 8.4, ly - 0.47, -HALF + 1.15), Vector3(x0 + 8.4, ly - 0.47, -HALF + 1.15), Vector3.DOWN, GLOW_C)

## what stands on the shelves at 'at', r round and h high: a jar of cotton balls, perfume, a plant, bath salts, a candle
func shelf_thing(at: Vector3, r: float, h: float, kind: String) -> void:
	if not live(): return
	match kind:
		"jar":
			k("clear").lathe(at, PackedVector2Array([Vector2(r * 0.95, 0.0), Vector2(r, 0.1), Vector2(r, h * 0.82), Vector2(r * 0.82, h * 0.86)]), Color(0.86, 0.96, 0.94, 0.3), 20)
			k("glass").disc(at + Vector3(0, 0.05, 0), r * 0.95, GLASS_EDGE.lightened(0.2), 20)
			var kb := k("cloth")
			for q in 6:
				var a := q * 2.3; var f := r * 0.45 * float(q % 3) / 2.0; var p := at + Vector3(cos(a) * f, 0.45 + 0.55 * floorf(q / 3.0) + 0.12 * _h(q, at.x), sin(a) * f)
				blob(kb, p, Vector3(0.48, 0.42, 0.48), WHITE.darkened(0.03), q + at.x, 8, 6, 0.18, 0.75)
			k("chrome").lathe(at + Vector3(0, h * 0.84, 0), PackedVector2Array([Vector2(r * 0.86, 0.0), Vector2(r * 0.88, h * 0.1), Vector2(r * 0.6, h * 0.16), Vector2(0.0, h * 0.16)]), CHROME, 20)
		"perfume":
			k("glass").lathe(at, PackedVector2Array([Vector2(r * 0.9, 0.0), Vector2(r, 0.15), Vector2(r, h * 0.55), Vector2(r * 0.85, h * 0.62), Vector2(r * 0.3, h * 0.66), Vector2(0.0, h * 0.66)]), Color("e7a6b6"), 8, false)
			k("brass").lathe(at + Vector3(0, h * 0.66, 0), PackedVector2Array([Vector2(r * 0.28, 0.0), Vector2(r * 0.28, h * 0.06), Vector2(r * 0.6, h * 0.1), Vector2(r * 0.64, h * 0.3), Vector2(r * 0.4, h * 0.34), Vector2(0.0, h * 0.34)]), Color("c9a24a"), 8, false)
		"plant":
			var ph := minf(h * 0.42, 3.2)
			k("ceramic").lathe(at, PackedVector2Array([Vector2(r * 0.72, 0.0), Vector2(r * 0.8, 0.1), Vector2(r, ph - 0.15), Vector2(r * 1.02, ph), Vector2(r * 0.9, ph), Vector2(r * 0.88, ph - 0.25), Vector2(0.0, ph - 0.3)]), Color("e9e4da") if h < 6.0 else Color("4f5d63"), 22)
			k("soil").disc(at + Vector3(0, ph - 0.28, 0), r * 0.88, Color(0.8, 0.8, 0.8), 18)
			var kl := k("leaf")
			if h >= 6.0:   # (a snake plant: upright swords, yellow at their edges)
				for q in 11:
					var a := q * 2.39996; var f := 0.35 + 0.55 * _h(q, at.x); var base := at + Vector3(cos(a) * r * 0.35 * f, ph - 0.3, sin(a) * r * 0.35 * f)
					var lean := Vector3(cos(a) * 0.18, 1.0, sin(a) * 0.18).normalized(); var L := (h - ph) * (0.6 + 0.4 * _h(at.z, q))
					leaf_of(kl, base, lean, Vector3(-sin(a), 0, cos(a)), L, Color("3f7a3a").lerp(Color("5c8f3e"), _h(q, 2.0)), LEAF_BLADE, true, 0.05, 0.55)
			else:   # (a little fern: fronds arching out)
				for q in 9:
					var a := q * 2.39996; var dir := Vector3(cos(a), 0.0, sin(a))
					leaf_of(kl, at + Vector3(0, ph - 0.3, 0) + dir * 0.2, (dir * 0.8 + Vector3.UP * (0.8 + 0.4 * _h(q, at.x))).normalized(), Vector3.UP, (h - ph) * 1.05, Color("4f8d3a").lerp(Color("7aa84a"), _h(q, 1.0)), LEAF_OVAL, true, 0.08, 0.45)
		"salts":
			k("clear").lathe(at, PackedVector2Array([Vector2(r * 0.95, 0.0), Vector2(r, 0.1), Vector2(r, h * 0.8), Vector2(r * 0.7, h * 0.88)]), Color(0.86, 0.96, 0.94, 0.3), 20)
			blob(k("satin"), at + Vector3(0, h * 0.36, 0), Vector3(r * 0.92, h * 0.36, r * 0.92), Color("f2a7c0"), at.x, 14, 6, 0.08, 0.85)
			k("cork").lathe(at + Vector3(0, h * 0.8, 0), PackedVector2Array([Vector2(r * 0.66, 0.0), Vector2(r * 0.74, h * 0.2), Vector2(0.0, h * 0.2)]), Color("c79a63"), 16)
		"candle":
			var wax := Color("efe3c6"); var ks := k("satin")
			if r >= 1.0:
				k("clear").lathe(at, PackedVector2Array([Vector2(r * 0.95, 0.0), Vector2(r, 0.08), Vector2(r, h)]), Color(0.86, 0.96, 0.94, 0.28), 18)
				ks.lathe(at, PackedVector2Array([Vector2(r * 0.88, 0.0), Vector2(r * 0.88, h * 0.62), Vector2(r * 0.4, h * 0.6), Vector2(0.0, h * 0.58)]), wax, 18)
			else:
				ks.lathe(at, PackedVector2Array([Vector2(r, 0.0), Vector2(r, h * 0.9), Vector2(r * 0.7, h * 0.94), Vector2(0.0, h * 0.9)]), wax, 16)
			var top := at + Vector3(0, h * (0.6 if r >= 1.0 else 0.92), 0)
			k("metal", true).cyl(top, 0.04, 0.04, 0.3, INK_C, 5)
			k("glow", true).ball(top + Vector3(0, 0.5, 0), Vector3(0.12, 0.26, 0.12), Color("f2b84e"), 8, 6)

## the folded towels stacked up from the vanity at its west end to the shelf: n layers, each a towel folded long, each a
## step shorter than the one under it (their front edges the stairs: ToyBathroom's steps), x0..x1, from z_foot back to
## z_top, y0 up to y1; each its colour, a woven border along its front
func towel_stairs(x0: float, x1: float, z_foot: float, z_top: float, n: int, y0: float, y1: float) -> void:
	if not live(): return
	var kt := k("towel"); var rise := (y1 - y0) / n; var run := (z_foot - z_top) / n
	var order := [1, 0, 2, 1, 3, 0, 2, 4, 1, 5, 2, 0, 3, 1, 2, 4]
	for j in n:
		var c: Color = TOWEL_CS[int(order[j % order.size()])]; var e := 0.12 * _h(j, 3.0)
		var lo := Vector3(x0 + 0.08 + e, y0 + j * rise, z_top); var hi := Vector3(x1 - 0.08 - 0.1 * _h(j, 5.0), y0 + (j + 1) * rise + 0.02, z_foot - j * run)
		kt.cushion(lo, hi, c, 0.32, 0.45, 0.04, 6)
		kt.box(Vector3(lo.x + 0.3, hi.y - 0.12, hi.z - 0.8), Vector3(hi.x - 0.3, hi.y - 0.05, hi.z - 0.55), c.darkened(0.16))

## the tiled ledge east of the vanity, x0..x1 and z0..z1, its top at 'top': tiled faces, its marble top, the stairs cut in it
## from the tub's rim (LS: x from, to, z from (the rim), to; n steps), mosaic treads with marble noses
func ledge(x0: float, z0: float, x1: float, z1: float, top: float, LS: Array, n: int) -> void:
	if not live(): return
	var kt := k("wall_tile"); var km := k("marble"); var ty: float = ToyBathroom.TUB_Y
	var sx0: float = LS[0]; var sx1: float = LS[1]; var sz0: float = LS[2]; var sz1: float = LS[3]
	_rect(kt, 2, z1, x0, sx0, ty, top - 0.4, 1.0, Color(0.95, 0.95, 0.95)); _rect(kt, 2, z1, sx1, x1, ty, top - 0.4, 1.0, Color(0.95, 0.95, 0.95))
	_rect(kt, 0, x0, z1 - 4.0, z1, 0.0, top - 0.4, -1.0, Color(0.88, 0.88, 0.88), Color(0.95, 0.95, 0.95)); _rect(kt, 0, x0, z0, z1 - 4.0, 0.0, ToyBathroom.VANITY_FOOT, -1.0, Color(0.82, 0.82, 0.82))
	for b: Array in [[x0, z0, x1, sz1], [x0, sz1, sx0, z1], [sx1, sz1, x1, z1]]:
		_plate(km, Vector3((b[0] + b[2]) * 0.5, 0.0, (b[1] + b[3]) * 0.5), (b[2] - b[0]) * 0.5, (b[3] - b[1]) * 0.5, 0.05, top - 0.4, top, Color(1, 1, 1), 0.15)
	var rise := (top - ty) / n; var run := (sz0 - sz1) / n; var kq := k("mosaic")
	for i in n:
		var za := sz0 - (i + 1) * run; var zb := sz0 - i * run; var y := ty + (i + 1) * rise
		_rect(kt, 2, zb, sx0, sx1, y - rise, y - 0.12, 1.0, Color(0.92, 0.92, 0.92))
		_top(kq, sx0, za, sx1, zb - 0.25, y, Color(1, 1, 1))
		km.box(Vector3(sx0, y - 0.14, zb - 0.28), Vector3(sx1, y, zb + 0.04), Color(1, 1, 1), 0, 0.06)
		_rect(kt, 0, sx0, za, zb, y, top, 1.0, Color(0.9, 0.9, 0.9)); _rect(kt, 0, sx1, za, zb, y, top, -1.0, Color(0.9, 0.9, 0.9))

## the bath's spout on the ledge's face (its foot SPOUT, the face looking +z) and its two cross-head taps; its water pouring
## down into the bath at 'splash', foaming where it lands
func bath_tap(spout: Vector3, splash: Vector3) -> void:
	if not live(): return
	var kc := k("chrome"); var z := spout.z
	_olathe("chrome", spout, Vector3.BACK, PackedVector2Array([Vector2(0.95, 0.0), Vector2(0.95, 0.12), Vector2(0.55, 0.3), Vector2(0.0, 0.32)]), CHROME, 18)
	var tip := Vector3(spout.x, spout.y - 0.25, z + 2.2)
	kc.tube(_curve([spout + Vector3(0, 0, 0.2), spout + Vector3(0, 0.05, 1.3), spout + Vector3(0, -0.05, 2.0), tip], 4), PackedFloat32Array([0.42, 0.42, 0.38, 0.36, 0.36, 0.36, 0.36, 0.36, 0.36, 0.36, 0.36, 0.36, 0.36]), CHROME, 12, true)
	for s: float in [-3.4, 3.4]:
		var h := spout + Vector3(s, 0.2, 0)
		_olathe("chrome", h, Vector3.BACK, PackedVector2Array([Vector2(0.7, 0.0), Vector2(0.7, 0.12), Vector2(0.35, 0.22), Vector2(0.3, 0.7), Vector2(0.0, 0.72)]), CHROME, 16)
		for a in 4:
			var d := Vector3(cos(a * PI * 0.5 + 0.785), sin(a * PI * 0.5 + 0.785), 0)
			kc.tube(PackedVector3Array([h + Vector3(0, 0, 0.75), h + Vector3(0, 0, 0.75) + d * 0.85]), PackedFloat32Array([0.16, 0.12]), CHROME, 8, true)
		_olathe("plastic", h + Vector3(0, 0, 0.9), Vector3.BACK, PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.02), Vector2(0.0, 0.03)]), Color("d8433a") if s > 0.0 else Color("3f7fd0"), 10, true)
	var pts := []
	for q in 9:
		var t := float(q) / 8.0
		pts.push_back(Vector3(tip.x, lerpf(tip.y - 0.15, splash.y + 0.4, t * t), lerpf(tip.z, splash.z, t)))
	k("fall").tube(_curve(pts, 2), PackedFloat32Array([0.3, 0.3, 0.29, 0.28, 0.27, 0.26, 0.26, 0.25, 0.25, 0.25, 0.25, 0.25, 0.25, 0.26, 0.28, 0.3, 0.34]), Color(1, 1, 1, 0.85), 10)
	var w: float = ToyBathroom.WATER_Y + 0.03
	k("suds").disc(Vector3(splash.x, w, splash.z), 2.2, Color(1, 1, 1, 1), 18)
	k("fall").lathe(Vector3(splash.x, w - 0.05, splash.z), PackedVector2Array([Vector2(0.7, 0.0), Vector2(0.9, 0.3), Vector2(1.2, 0.42)]), Color(1, 1, 1, 0.6), 14)

## the retractable clothesline's cassette on the north wall at 'at' (where its line starts, on the wall): white plastic, its
## knob on its west end, the hole in its front the line comes out of (where the line passes its face: ToyBathroom's line)
func cassette(at: Vector3) -> void:
	if not live(): return
	var kp := k("plastic"); var z := at.z
	kp.box(Vector3(at.x - 2.8, at.y - 1.5, z), Vector3(at.x + 1.9, at.y + 1.5, z + 1.2), WHITE, 0, 0.35)
	kp.box(Vector3(at.x - 2.5, at.y - 1.2, z + 1.2), Vector3(at.x + 1.6, at.y - 0.9, z + 1.26), Color("c9d3d6"), 0, 0.02)
	_olathe("plastic", Vector3(at.x - 2.8, at.y + 0.3, z + 0.6), Vector3.LEFT, PackedVector2Array([Vector2(0.6, 0.0), Vector2(0.6, 0.45), Vector2(0.5, 0.55), Vector2(0.0, 0.55)]), Color("c9d3d6"), 14)
	_olathe("metal", Vector3(at.x + 1.46, at.y - 0.2, z + 1.2), Vector3.BACK, PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.24, 0.03), Vector2(0.0, 0.04)]), Color("3a3d40"), 10, true)

# ---------------- west: the linen cupboard and what is on it, the shower, its bench, the bamboo caddy ----------------
## the shower's bar mixer on the cupboard's south face (its middle; the hose leaves from its outlet on top, MIXER + 1 up)
const MIXER := Vector3(-48.0, 11.0, -25.25)
## the linen cupboard in the north-west corner, x0..x1 and z0..z1, up to 'top': its east face dusty blue satin, its doors (two
## tall ones south of the vanity, two short ones over it), their knobs, its plinth; its south face the shower's back, tiled to
## its top, a ceramic pencil along its top; its top board's edge
func cupboard(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var ks := k("satin"); var vz: float = ToyBathroom.VANITY[3]; var vy: float = ToyBathroom.SINK_Y
	_rect(ks, 0, x1, z0, z1, 0.0, top, 1.0, CUP_C.darkened(0.12), CUP_C)
	ks.box(Vector3(x1, 0.0, vz), Vector3(x1 + 0.2, 0.8, z1 - 0.3), CUP_C.darkened(0.35))   # (its plinth, under its doors)
	var zm := (vz + z1) * 0.5; var zu := (z0 + vz) * 0.5
	_shaker(ks, x1, vz + 0.2, zm - 0.08, 0.8, top - 0.75, 1, 0.48)
	_shaker(ks, x1, zm + 0.08, z1 - 0.2, 0.8, top - 0.75, -1, 0.48)
	_shaker(ks, x1, z0 + 0.4, zu - 0.08, vy + 1.6, top - 0.75, -1, 0.2)   # (the short ones' knobs at their outer edges: clear of the towels
	_shaker(ks, x1, zu + 0.08, vz - 0.4, vy + 1.6, top - 0.75, 1, 0.2)    # stacked up beside them, ToyBathroom.TOWELS)
	ks.box(Vector3(x1 - 0.01, top - 0.45, z0), Vector3(x1 + 0.12, top, z1), CUP_C.lightened(0.06), 0, 0.05)   # (its top board's edge)
	_top(ks, x0, z0, x1, z1, top, CUP_C.lightened(0.04))
	var tray: float = ToyBathroom.SHOWER_TRAY
	_rect(k("wall_tile"), 2, z1, x0, x1, tray, top - 0.35, 1.0, Color(0.86, 0.86, 0.86), Color(0.97, 0.97, 0.97))
	k("ceramic").tube(PackedVector3Array([Vector3(x0, top - 0.2, z1 + 0.12), Vector3(x1, top - 0.2, z1 + 0.12)]), 0.17, Color("8fb8b0"), 8)
## a shaker door on a face at x looking +x: its slab za..zb by ya..yb, its frame round its sunk panel, its ceramic knob by its
## opening edge ('hinge' 1: its hinges at za, -1 at zb), 'kh' of its height up
func _shaker(kit: RoomKit, x: float, za: float, zb: float, ya: float, yb: float, hinge: int, kh: float, col := CUP_C) -> void:
	var w := minf(1.1, (zb - za) * 0.18)
	kit.box(Vector3(x, ya, za), Vector3(x + 0.22, yb, zb), col.darkened(0.06), 0, 0.05)
	for b: Array in [[za, za + w, ya, yb], [zb - w, zb, ya, yb], [za + w, zb - w, ya, ya + w], [za + w, zb - w, yb - w, yb]]:
		kit.box(Vector3(x + 0.22, b[2], b[0]), Vector3(x + 0.38, b[3], b[1]), col, 0, 0.05)
	var kz := zb - w * 0.5 if hinge > 0 else za + w * 0.5
	_olathe("ceramic", Vector3(x + 0.38, lerpf(ya, yb, kh), kz), Vector3.RIGHT, PackedVector2Array([Vector2(0.22, 0.0), Vector2(0.14, 0.2), Vector2(0.36, 0.5), Vector2(0.36, 0.62), Vector2(0.2, 0.72), Vector2(0.0, 0.74)]), WHITE, 14)

## the chrome towel rail along the cupboard's south face from a to b (its ends on brackets, just under its top), towels hung
## over it down the shower's back: a blue bath towel and a pink hand towel (clear of the hose at x -48)
func towel_rail(a: Vector3, b: Vector3) -> void:
	if not live(): return
	var kc := k("chrome"); var y := a.y - 1.3; var z := a.z + 0.8
	kc.tube(PackedVector3Array([Vector3(a.x, y, z), Vector3(b.x, y, z)]), 0.2, CHROME, 12, true)
	for x: float in [a.x + 0.7, b.x - 0.7]:
		kc.tube(PackedVector3Array([Vector3(x, y, a.z), Vector3(x, y, z)]), 0.15, CHROME, 10)
		_olathe("chrome", Vector3(x, y, a.z), Vector3.BACK, PackedVector2Array([Vector2(0.45, 0.0), Vector2(0.45, 0.1), Vector2(0.2, 0.2), Vector2(0.0, 0.22)]), CHROME, 14)
	_drape(Vector3(-64.0, y, z), Vector3(-55.5, y, z), 0.2, 8.5, TOWEL_CS[2])
	_drape(Vector3(-45.0, y, z), Vector3(-40.6, y, z), 0.2, 5.2, TOWEL_CS[0])
## a towel hung over a bar along x from a to b (the bar r round): down its front (+z) 'hang', less behind it, soft folds down
## it, a woven band near its front hem; both its faces
func _drape(a: Vector3, b: Vector3, r: float, hang: float, col: Color) -> void:
	var t := r + 0.1; var P := []   # (its way round the bar, from its back hem over to its front hem: [y, z, how far it hangs free])
	P.push_back([-hang * 0.7, -t - 0.08, 1.0]); P.push_back([-hang * 0.35, -t - 0.04, 0.6])
	for i in 7:
		var q := PI * (1.0 - i / 6.0); P.push_back([sin(q) * t, cos(q) * t, 0.0])
	P.push_back([-hang * 0.3, t + 0.1, 0.5]); P.push_back([-hang * 0.65, t + 0.18, 0.85]); P.push_back([-hang, t + 0.1, 1.0])
	var rows := []; var n := 9
	for e: Array in P:
		var row := PackedVector3Array(); var f: float = e[2]
		for i in n + 1:
			var x := lerpf(a.x, b.x, float(i) / n)
			row.push_back(Vector3(x, a.y + float(e[0]), a.z + float(e[1]) + f * 0.16 * sin(x * 1.9 + a.x)))
		rows.push_back(row)
	var last := P.size() - 1
	k("towel").grid(rows, func(row: int, _c: int) -> Color: return col.darkened(0.16) if row == last - 1 else col, [], true)

## a bath towel rolled up, lying along z on the cupboard at 'at' (its foot): its roll, the turns of it at each end, a woven
## band near each end, its colour by i
func rolled_towel(at: Vector3, i: int) -> void:
	if not live(): return
	var c: Color = TOWEL_CS[(i * 2 + 1) % TOWEL_CS.size()]; var r := 1.3; var L := 6.4
	var prof := PackedVector2Array([Vector2(0.0, 0.05)])
	for q in 5: prof.push_back(Vector2(0.26 * (q + 1), 0.07 * float(q % 2)))
	prof.push_back(Vector2(r, 0.3)); prof.push_back(Vector2(r, L - 0.3))
	for q in 5: prof.push_back(Vector2(r - 0.26 * q - 0.04, L - 0.07 * float(q % 2)))
	prof.push_back(Vector2(0.0, L - 0.05))
	var at0 := Vector3(at.x, at.y + r, at.z - L * 0.5)
	_olathe("towel", at0, Vector3.BACK, prof, c, 18)
	for y0: float in [0.7, L - 1.2]:
		_olathe("towel", at0, Vector3.BACK, PackedVector2Array([Vector2(r + 0.03, y0), Vector2(r + 0.03, y0 + 0.5)]), c.darkened(0.15), 18)

## a wicker basket of flannels on the cupboard, lo..hi: its woven sides (out and in), its rim, its hand holes, the flannels
func basket_box(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var kw := k("wicker"); var c := WICKER_C; var t := 0.3; var y1 := hi.y - 0.35; var cd := c.darkened(0.18)
	_rect(kw, 0, hi.x, lo.z, hi.z, lo.y, y1, 1.0, cd, c); _rect(kw, 0, lo.x, lo.z, hi.z, lo.y, y1, -1.0, cd, c)
	_rect(kw, 2, hi.z, lo.x, hi.x, lo.y, y1, 1.0, cd, c); _rect(kw, 2, lo.z, lo.x, hi.x, lo.y, y1, -1.0, cd, c)
	var ci := c.darkened(0.35)
	_rect(kw, 0, hi.x - t, lo.z + t, hi.z - t, y1 - 1.4, y1, -1.0, ci); _rect(kw, 0, lo.x + t, lo.z + t, hi.z - t, y1 - 1.4, y1, 1.0, ci)
	_rect(kw, 2, hi.z - t, lo.x + t, hi.x - t, y1 - 1.4, y1, -1.0, ci); _rect(kw, 2, lo.z + t, lo.x + t, hi.x - t, y1 - 1.4, y1, 1.0, ci)
	var rim := PackedVector3Array()
	for p: Vector2 in [Vector2(lo.x + t * 0.5, lo.z + t * 0.5), Vector2(hi.x - t * 0.5, lo.z + t * 0.5), Vector2(hi.x - t * 0.5, hi.z - t * 0.5), Vector2(lo.x + t * 0.5, hi.z - t * 0.5), Vector2(lo.x + t * 0.5, lo.z + t * 0.5)]:
		rim.push_back(Vector3(p.x, y1 + 0.17, p.y))
	_ribbed(kw, rim, 0.2, c.lightened(0.05), c.darkened(0.1), 0.25)
	var kd := k("metal")
	for s: float in [-1.0, 1.0]:
		var x := hi.x + 0.01 if s > 0.0 else lo.x - 0.03; var zc := (lo.z + hi.z) * 0.5
		kd.box(Vector3(x, y1 - 1.1, zc - 1.1), Vector3(x + 0.02, y1 - 0.55, zc + 1.1), Color("3a2c1e"))
	var kt := k("towel")
	for q in 3:
		var za := lo.z + t + q * (hi.z - lo.z - 2.0 * t) / 3.0; var zb := za + (hi.z - lo.z - 2.0 * t) / 3.0 - 0.1
		kt.cushion(Vector3(lo.x + t + 0.1, y1 - 1.3, za + 0.05), Vector3(hi.x - t - 0.1, hi.y - 0.08 - 0.12 * q, zb), TOWEL_CS[(q * 2) % TOWEL_CS.size()], 0.4, 0.5, 0.1, 6)

## the walk-in shower, x0..x1 and z0..z1: its mosaic tray and its drain, the glass screen along its east side from z0 to
## 'screen_to' (up to 'screen_top'; its edges green, its wall channel), the rain head over its stream (doing nothing yet),
## the bar mixer on the cupboard's face, the shampoo in the niche
func shower(x0: float, z0: float, x1: float, z1: float, tray: float, screen_to: float, screen_top: float) -> void:
	if not live(): return
	var kq := k("mosaic")
	_top(kq, x0, z0, x1, z1, tray, Color(0.92, 0.92, 0.92))
	_rect(kq, 0, x1, z0, z1, 0.0, tray, 1.0, Color(0.8, 0.8, 0.8))
	_rect(kq, 2, z1, ToyBathroom.BENCH[2], x1, 0.0, tray, 1.0, Color(0.8, 0.8, 0.8))
	var dc := Vector3(ToyBathroom.STREAM.x, tray + 0.01, ToyBathroom.STREAM.z)
	k("chrome").disc(dc, 1.5, CHROME, 24, 1.15)
	var kd := k("metal", true)
	kd.disc(dc, 1.15, Color("4a4f55"), 20)
	for q in 5: k("chrome", true).box(Vector3(dc.x - 1.0 + q * 0.5 - 0.1, dc.y, dc.z - 1.0), Vector3(dc.x - 1.0 + q * 0.5 + 0.1, dc.y + 0.04, dc.z + 1.0), CHROME)
	# the glass screen
	var xs := x1 - 0.17
	var ks := k("screen")
	ks.quad(Vector3(xs, tray, z0), Vector3(xs, tray, screen_to), Vector3(xs, screen_top, screen_to), Vector3(xs, screen_top, z0), Vector3.RIGHT, Color(1, 1, 1), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	var xb := x1 - 0.27   # (and its inner face, clear: the glass is as thick as what stands in the way there)
	k("clear").quad(Vector3(xb, tray, screen_to), Vector3(xb, tray, z0), Vector3(xb, screen_top, z0), Vector3(xb, screen_top, screen_to), Vector3.LEFT, Color(0.9, 0.97, 1.0, 0.06))
	var kg := k("glass")
	kg.box(Vector3(x1 - 0.35, tray, screen_to - 0.1), Vector3(x1, screen_top, screen_to), GLASS_EDGE)
	kg.box(Vector3(x1 - 0.35, screen_top - 0.1, z0), Vector3(x1, screen_top, screen_to), GLASS_EDGE)
	var kc := k("chrome")
	kc.box(Vector3(x1 - 0.6, tray, z0), Vector3(x1 + 0.25, screen_top + 0.2, z0 + 0.45), CHROME, 0, 0.06)
	kc.box(Vector3(x1 - 0.55, tray, z0 + 0.45), Vector3(x1 + 0.2, tray + 0.25, screen_to), CHROME, 0, 0.04)
	# the rain head on its arm out of the west wall, over the stream
	var hc := Vector3(ToyBathroom.STREAM.x, 29.6, ToyBathroom.STREAM.z); var ay := 31.0
	_olathe("chrome", Vector3(-HALF, ay, hc.z), Vector3.RIGHT, PackedVector2Array([Vector2(0.75, 0.0), Vector2(0.75, 0.1), Vector2(0.35, 0.25), Vector2(0.0, 0.27)]), CHROME, 16)
	kc.tube(_curve([Vector3(-HALF, ay, hc.z), Vector3(hc.x - 1.5, ay, hc.z), Vector3(hc.x - 0.3, ay - 0.15, hc.z), Vector3(hc.x, ay - 0.6, hc.z), Vector3(hc.x, hc.y + 0.4, hc.z)], 3), 0.26, CHROME, 12)
	kc.lathe(hc, PackedVector2Array([Vector2(0.0, 0.0), Vector2(2.45, 0.0), Vector2(2.6, 0.1), Vector2(2.6, 0.28), Vector2(2.35, 0.38), Vector2(0.55, 0.48), Vector2(0.3, 0.62), Vector2(0.0, 0.64)]), CHROME, 32)
	var kn := k("metal", true)
	for ring: Array in [[0.7, 6], [1.3, 11], [1.9, 16]]:
		for q in int(ring[1]):
			var a := TAU * q / float(ring[1]) + float(ring[0]); var rr: float = ring[0]
			kn.disc(hc + Vector3(cos(a) * rr, -0.01, sin(a) * rr), 0.09, Color("2c3035"), 6, 0.0, false)
	# the bar mixer on the cupboard's face, its outlet up to the hose
	var m := MIXER
	kc.tube(PackedVector3Array([m + Vector3(-3.6, 0, 0), m + Vector3(3.6, 0, 0)]), 0.45, CHROME, 16)
	for x: float in [-2.8, 2.8]:
		kc.tube(PackedVector3Array([Vector3(m.x + x, m.y, ToyBathroom.CUPBOARD[3]), Vector3(m.x + x, m.y, m.z)]), 0.3, CHROME, 12)
		_olathe("chrome", Vector3(m.x + x, m.y, ToyBathroom.CUPBOARD[3]), Vector3.BACK, PackedVector2Array([Vector2(0.65, 0.0), Vector2(0.65, 0.1), Vector2(0.3, 0.22), Vector2(0.0, 0.24)]), CHROME, 14)
	for s: float in [-1.0, 1.0]:
		var knob := PackedVector2Array([Vector2(0.5, 0.0), Vector2(0.62, 0.1)])
		for q in 5: knob.push_back(Vector2(0.66 if q % 2 == 0 else 0.6, 0.25 + q * 0.17))
		knob.push_back(Vector2(0.58, 1.05)); knob.push_back(Vector2(0.0, 1.08))
		_olathe("chrome", m + Vector3(3.6 * s, 0, 0), Vector3(s, 0, 0), knob, CHROME, 16)
		_olathe("plastic", m + Vector3(3.6 * s + 1.08 * s, 0, 0), Vector3(s, 0, 0), PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.2, 0.02), Vector2(0.0, 0.03)]), Color("d8433a") if s < 0.0 else Color("3f7fd0"), 10, true)
	kc.lathe(m + Vector3(0, 0.3, 0), PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.3, 0.45), Vector2(0.38, 0.5), Vector2(0.38, 0.7), Vector2(0.0, 0.72)]), CHROME, 12)
	# the shampoo and the conditioner in the niche
	bottle(Vector3(-HALF + 0.6, NICHE[2], NICHE[0] + 1.6), 0.55, 3.0, 6)
	bottle(Vector3(-HALF + 0.6, NICHE[2], NICHE[0] + 4.6), 0.5, 2.7, 8)

## the tiled bench south of the shower, x0..x1 and z0..z1, up to 'top': its tiled sides (two niches in its east face lined in
## mosaic, a rolled flannel and a soap in them), its marble top
func bench(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var kt := k("wall_tile"); var kq := k("mosaic"); var tray: float = ToyBathroom.SHOWER_TRAY
	var lo := Color(0.86, 0.86, 0.86); var hi := Color(0.97, 0.97, 0.97); var t1 := top - 0.4
	var ny0 := 4.0; var ny1 := 9.0; var D := 1.2; var zs := [z0, 9.0, 13.0, 15.0, 19.0, z1]
	var cy := func(y: float) -> Color: return lo.lerp(hi, y / t1)
	_rect(kt, 0, x1, z0, z1, 0.0, ny0, 1.0, lo, cy.call(ny0)); _rect(kt, 0, x1, z0, z1, ny1, t1, 1.0, cy.call(ny1), hi)
	for q in [0, 2, 4]: _rect(kt, 0, x1, zs[q], zs[q + 1], ny0, ny1, 1.0, cy.call(ny0), cy.call(ny1))
	for q in [1, 3]:
		var za: float = zs[q]; var zb: float = zs[q + 1]; var cn := Color(0.82, 0.82, 0.82)
		_rect(kq, 0, x1 - D, za, zb, ny0, ny1, 1.0, cn.darkened(0.1), cn)
		kq.quad(Vector3(x1 - D, ny0, za), Vector3(x1, ny0, za), Vector3(x1, ny0, zb), Vector3(x1 - D, ny0, zb), Vector3.UP, cn, Vector2(x1 - D, za), Vector2(x1, za), Vector2(x1, zb), Vector2(x1 - D, zb))
		kq.quad(Vector3(x1 - D, ny1, za), Vector3(x1, ny1, za), Vector3(x1, ny1, zb), Vector3(x1 - D, ny1, zb), Vector3.DOWN, cn.darkened(0.15), Vector2(x1 - D, za), Vector2(x1, za), Vector2(x1, zb), Vector2(x1 - D, zb))
		_rect(kq, 2, za, x1 - D, x1, ny0, ny1, 1.0, cn.darkened(0.08)); _rect(kq, 2, zb, x1 - D, x1, ny0, ny1, -1.0, cn.darkened(0.08))
	_rect(kt, 2, z0, x0, x1, tray, t1, -1.0, lo, hi); _rect(kt, 2, z1, x0, x1, 0.0, t1, 1.0, lo, hi)
	_plate(k("marble"), Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5), (x1 - x0) * 0.5, (z1 - z0) * 0.5, 0.1, t1, top, Color(1, 1, 1), 0.15)
	_olathe("towel", Vector3(x1 - 0.6, ny0 + 0.72, 9.5), Vector3.BACK, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.4, 0.04), Vector2(0.7, 0.0), Vector2(0.7, 3.0), Vector2(0.4, 2.96), Vector2(0.0, 3.0)]), TOWEL_CS[3], 14)
	k("satin").box(Vector3(x1 - 1.05, ny0, 15.9), Vector3(x1 - 0.2, ny0 + 0.55, 18.1), SOAP_CS[1], 0, 0.15)

## a loofah (a bath sponge of netting) at 'at' (its foot), r round: lumpy, pink or lilac, its cord loop
func loofah(at: Vector3, r: float) -> void:
	if not live(): return
	var c := Color("f29bb7") if _h(at.x, at.z) < 0.5 else Color("c7a3e3"); var ry := r * 0.82
	blob(k("sponge"), at + Vector3(0, ry, 0), Vector3(r, ry, r * 0.92), c, at.x + at.z, 16, 11, 0.22, 0.8)
	var top := at + Vector3(0, ry * 2.0 - 0.2, 0); var loop := []
	for q in 7:
		var a := PI * q / 6.0; loop.push_back(top + Vector3(cos(a) * 0.55, sin(a) * 0.8, 0.1 * sin(a * 2.0)))
	k("rope").tube(_curve(loop, 2), 0.07, Color("efe6d2"), 6)

## the bamboo caddy across from the bench to the toilet's wall, x0..x1 and z0..z1, its slats' tops at 'top': its poles (their
## ends cut, hollow), the two under them, a soap and a tea light at its far end
func caddy(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var kb := k("bamboo"); var r := 0.3; var y := top - r
	for q in 8:
		var z := lerpf(z0 + 0.4, z1 - 0.4, q / 7.0); var c := BAMBOO_C.darkened(0.08 * _h(q, 2.0))
		_pole(kb, Vector3(x0 - 0.5, y, z), Vector3(x1 + 0.5, y, z), r, c, 9)
		for e: Array in [[Vector3(x0 - 0.5, y, z), Vector3.LEFT], [Vector3(x1 + 0.5, y, z), Vector3.RIGHT]]:
			_olathe("bamboo", e[0], e[1], PackedVector2Array([Vector2(r, 0.0), Vector2(r * 0.7, 0.0), Vector2(r * 0.7, -0.35)]), c.darkened(0.3), 9)
	for x: float in [x0 + 1.4, x1 - 1.4]:
		_pole(kb, Vector3(x, y - 0.52, z0 + 0.1), Vector3(x, y - 0.52, z1 - 0.1), 0.24, BAMBOO_C.darkened(0.15), 8)
	k("satin").box(Vector3(x1 - 5.2, top, z0 + 1.6), Vector3(x1 - 3.4, top + 0.55, z0 + 2.8), SOAP_CS[3], 0, 0.15)
	var tl := Vector3(x1 - 2.0, top, z1 - 1.6)
	k("metal").lathe(tl, PackedVector2Array([Vector2(0.6, 0.0), Vector2(0.62, 0.4), Vector2(0.56, 0.4), Vector2(0.56, 0.3)]), CHROME, 14)
	k("satin").disc(tl + Vector3(0, 0.3, 0), 0.56, Color("efe3c6"), 14)
	k("metal", true).cyl(tl + Vector3(0, 0.3, 0), 0.03, 0.03, 0.22, INK_C, 5)
	k("glow", true).ball(tl + Vector3(0, 0.75, 0), Vector3(0.1, 0.24, 0.1), Color("f2b84e"), 8, 6)
## a pole of bamboo (or anything with its grain along it) from a to b, r round, n sides: its picture's u along it (its nodes)
static func _pole(kit: RoomKit, a: Vector3, b: Vector3, r: float, col: Color, n := 8) -> void:
	var D := (b - a).normalized(); var up := Vector3.UP if absf(D.y) < 0.9 else Vector3.RIGHT
	var side := up.cross(D).normalized(); up = D.cross(side).normalized()
	var rows := []
	for j in n + 1:
		var t := TAU * j / n; var o := (side * cos(t) + up * sin(t)) * r
		rows.push_back(PackedVector3Array([a + o, b + o]))
	kit.grid(rows, col)

# ---------------- the middle: the basin and its soap steps, the pump, the stool, the toys on the floor, the drain ----------------
## an outline scaled about 'o' (sx along x, sz along z)
static func _sc(poly: PackedVector2Array, o: Vector2, sx: float, sz := -1.0) -> PackedVector2Array:
	if sz < 0.0: sz = sx
	var out := PackedVector2Array()
	for p in poly: out.push_back(o + Vector2((p.x - o.x) * sx, (p.y - o.y) * sz))
	return out
## two outlines of as many points mixed, t of the way from a to b
static func _mix(a: PackedVector2Array, b: PackedVector2Array, t: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in a.size(): out.push_back(a[i].lerp(b[i], t))
	return out

## the washing-up basin upside down at c (its foot), r0 round at its foot and r1 at its top (a rounded square: its colliders
## square), its top at h: coral plastic, its rolled rim on the floor, its sides, the ring moulded in its top
func basin(c: Vector3, r0: float, r1: float, h: float) -> void:
	if not live(): return
	var o := Vector2(c.x, c.z); var col := Color("ee8a7c"); var kp := k("plastic")
	var L := [[_rr(o, r0 + 0.5, r0 + 0.5, 2.6), 0.0], [_rr(o, r0 + 0.58, r0 + 0.58, 2.65), 0.14], [_rr(o, r0 + 0.46, r0 + 0.46, 2.55), 0.32],
		[_rr(o, r0 + 0.06, r0 + 0.06, 2.4), 0.4], [_rr(o, r0, r0, 2.4), 0.62], [_rr(o, r1, r1, 2.1), h - 0.36], [_rr(o, r1 - 0.12, r1 - 0.12, 2.0), h - 0.08],
		[_rr(o, r1 - 0.36, r1 - 0.36, 1.8), h], [_rr(o, r1 - 1.0, r1 - 1.0, 1.4), h], [_rr(o, r1 - 1.1, r1 - 1.1, 1.35), h - 0.1],
		[_rr(o, r1 - 1.6, r1 - 1.6, 1.1), h - 0.1], [_rr(o, r1 - 1.7, r1 - 1.7, 1.05), h]]
	_loops(kp, L, func(r: int, _c: int) -> Color: return col.darkened(0.12) if r <= 3 else (col.darkened(0.05) if r >= 9 and r <= 10 else col))
	flat_poly(kp, (L[L.size() - 1] as Array)[0], h, col)

## the soap bars stacked as steps from the floor up to the basin, x0..x1 and z0..z1, n steps up to 'top': two bars a layer
## in each step's column, pastel, a little askew, a stamped oval on each step's top bars
func soap_steps(x0: float, x1: float, z0: float, z1: float, n: int, top: float) -> void:
	if not live(): return
	var ks := k("satin"); var run := (x1 - x0) / n; var rise := top / n; var zm := (z0 + z1) * 0.5
	for i in n:
		for j in i + 1:
			for q in 2:
				var c: Color = SOAP_CS[(i + j * 2 + q * 3) % SOAP_CS.size()]
				var e := Vector3(0.07 * (_h(i, j + q) - 0.5), 0.0, 0.07 * (_h(j + q, i) - 0.5))
				var lo := Vector3(x0 + i * run + 0.04, j * rise, (z0 if q == 0 else zm) + 0.04) + e
				var hi := Vector3(x0 + (i + 1) * run - 0.04, (j + 1) * rise - 0.01, (zm if q == 0 else z1) - 0.04) + e
				ks.box(lo, hi, c, 0, 0.16)
				if j == i:
					var oc := Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5)
					flat_poly(ks, _rr(oc, (hi.x - lo.x) * 0.36, (hi.z - lo.z) * 0.34, 0.5), hi.y + 0.01, c.darkened(0.12))
					flat_poly(ks, _rr(oc, (hi.x - lo.x) * 0.3, (hi.z - lo.z) * 0.28, 0.4), hi.y + 0.02, c.lightened(0.04))

## the soap pump's bottle at c (its foot), r round, its shoulder at h: pink, its label, the collar its head's stem slides in
## (its head moves: pump_head)
func pump_bottle(c: Vector3, r: float, h: float) -> void:
	if not live(): return
	k("plastic").lathe(c, PackedVector2Array([Vector2(r * 0.95, 0.0), Vector2(r, 0.2), Vector2(r, h - 0.7), Vector2(r * 0.93, h - 0.3), Vector2(r * 0.7, h - 0.05), Vector2(r * 0.6, h), Vector2(0.0, h)]), Color("f3b4c0"), 28)
	k("paper").lathe(c, PackedVector2Array([Vector2(r + 0.02, 1.0), Vector2(r + 0.02, h - 1.3)]), Color("f1eee6"), 28)
	k("plastic").lathe(c + Vector3(0, h - 0.04, 0), PackedVector2Array([Vector2(0.8, 0.0), Vector2(0.8, 0.1), Vector2(0.0, 0.1)]), WHITE, 16)
	k("paper", true).lathe(c, PackedVector2Array([Vector2(r + 0.03, h * 0.45), Vector2(r + 0.03, h * 0.55)]), Color("e0607a"), 28)

## the bath stool, x0..x1 and z0..z1, its seat's top at 'top': pale pink plastic, its slotted seat, its four legs (open under)
func stool(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var kp := k("plastic"); var c := Color("f2c6cf"); var cx := (x0 + x1) * 0.5; var cz := (z0 + z1) * 0.5
	_plate(kp, Vector3(cx, 0.0, cz), (x1 - x0) * 0.5, (z1 - z0) * 0.5, 1.0, top - 0.5, top, c, 0.2, true)
	var kd := k("metal", true)
	for q in 4: kd.box(Vector3(cx - 1.7, top + 0.002, cz - 1.25 + q * 0.8 - 0.12), Vector3(cx + 1.7, top + 0.012, cz - 1.25 + q * 0.8 + 0.12), c.darkened(0.35))
	for lx: float in [x0 + 0.5, x1 - 0.5]:
		for lz: float in [z0 + 0.5, z1 - 0.5]:
			kp.box(Vector3(lx - 0.45, 0.0, lz - 0.45), Vector3(lx + 0.45, top - 0.45, lz + 0.45), c.darkened(0.06), 0, 0.2)

## the toy sailing boat on the floor at 'at': its hull (red under its blue stripe, white over it) along z, its bow +z, its
## deck and cabin, its mast (at+z 0.4), boom and two sails, its flag and stays
func boat(at: Vector3) -> void:
	if not live(): return
	var o := Vector2(at.x, at.z); var hull := PackedVector2Array(); var m := 14
	for i in m + 1:   # (its starboard side from its stern to its bow, then its port side back)
		var s := float(i) / m; hull.push_back(o + Vector2(_beam_at(s) * 1.4, -3.6 + 7.2 * s))
	for i in range(m - 1, -1, -1):
		var s := float(i) / m; hull.push_back(o + Vector2(-_beam_at(s) * 1.4, -3.6 + 7.2 * s))
	var kp := k("plastic")
	_loops(kp, [[_sc(hull, o, 0.5, 0.92), 0.05], [_sc(hull, o, 0.85, 0.97), 0.42], [_sc(hull, o, 1.0, 1.0), 0.85]], Color("d8433a"))
	_loops(kp, [[_sc(hull, o, 1.0, 1.0), 0.85], [_sc(hull, o, 1.0, 1.0), 1.0]], Color("2f6fc0"))
	_loops(kp, [[_sc(hull, o, 1.0, 1.0), 1.0], [_sc(hull, o, 1.02, 1.01), 1.6], [_sc(hull, o, 0.92, 0.95), 1.6], [_sc(hull, o, 0.92, 0.95), 1.48]], WHITE)
	flat_poly(kp, _sc(hull, o, 0.5, 0.92), 0.05, Color("b8322c"), false)
	flat_poly(k("wood"), _sc(hull, o, 0.92, 0.95), 1.48, Color("c9a06a"))
	kp.box(Vector3(at.x - 0.8, 1.48, at.z - 2.5), Vector3(at.x + 0.8, 2.3, at.z - 0.7), WHITE, 0, 0.15)
	var kd := k("metal", true)
	for s: float in [-1.0, 1.0]:
		for q in 2: kd.box(Vector3(at.x + s * 0.8 - 0.01, 1.8, at.z - 2.2 + q * 0.8), Vector3(at.x + s * 0.8 + 0.01, 2.1, at.z - 1.75 + q * 0.8), Color("2f6fc0"))
	var mb := Vector3(at.x, 1.6, at.z + 0.4)
	k("wood").lathe(mb, PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.17, 6.2), Vector2(0.1, 6.4), Vector2(0.0, 6.42)]), Color("c9a06a"), 10)
	beam(mb + Vector3(0, 0.75, -0.15), Vector3(at.x, 2.3, at.z - 3.1), 0.16, 0.16, Color("b88a55"), "wood")
	_sail(mb + Vector3(0, 0.9, -0.2), mb + Vector3(0, 6.0, -0.2), Vector3(at.x, 2.45, at.z - 3.0), 0.35, Color("efe6d2"), Color("d8433a"))
	_sail(mb + Vector3(0, 5.5, 0.25), Vector3(at.x, 1.75, at.z + 3.3), mb + Vector3(0, 1.1, 0.3), 0.3, Color("efe6d2"), Color("2f6fc0"))
	var kf := k("cloth")
	kf.tri(mb + Vector3(0, 6.42, 0), mb + Vector3(0, 5.85, 0), mb + Vector3(0, 6.15, -1.1), Vector3.RIGHT, Color("e9c46a"))
	kf.tri(mb + Vector3(0, 6.42, 0), mb + Vector3(0, 6.15, -1.1), mb + Vector3(0, 5.85, 0), Vector3.LEFT, Color("e9c46a"))
	var kr := k("rope", true)
	kr.tube(PackedVector3Array([mb + Vector3(0, 6.3, 0), Vector3(at.x, 1.7, at.z - 3.4)]), 0.03, Color("efe6d2"), 4)
## the toy boat's beam along its length (0: its stern, 1: its bow), 0..1
static func _beam_at(s: float) -> float:
	var bow := clampf((s - 0.4) / 0.6, 0.0, 1.0)
	return (0.86 + 0.14 * minf(s * 4.0, 1.0)) * sqrt(maxf(1.0 - pow(bow, 2.2), 0.0))
## a sail of cloth from its luff (a to b) to its clew c, its belly 'bel' full, a band of 'band' along its foot; both its faces
func _sail(a: Vector3, b: Vector3, c: Vector3, bel: float, col: Color, band: Color) -> void:
	var rows := []; var n := 5; var m := 6
	var nn := (b - a).cross(c - a).normalized()
	for j in n + 1:
		var v := float(j) / n; var row := PackedVector3Array()
		for i in m + 1:
			var u := float(i) / m; var p := a.lerp(b, u).lerp(c, v)
			row.push_back(p + nn * bel * sin(PI * v) * sin(PI * u) * (1.0 - v * 0.5))
		rows.push_back(row)
	k("cloth").grid(rows, func(r: int, q: int) -> Color: return band if q == 0 and r < n else col, [], true)

## a rubber duck on the floor at 'at', s about half as long as it is (2.4: the room's), turned 'yaw': its body, its tail up,
## its head, its orange beak, its eyes, its wings
func little_duck(at: Vector3, s: float, yaw: float) -> void:
	if not live(): return
	var f := s / 2.4; xf = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(f, f, f)), at)
	var kp := k("plastic")
	kp.ball(Vector3(0, 1.3, 0), Vector3(2.05, 1.3, 2.45), DUCK_C, 20, 12)
	kp.ball(Vector3(0, 1.95, -1.95), Vector3(0.95, 0.72, 0.85), DUCK_C, 14, 8)
	kp.ball(Vector3(0, 2.6, 0.5), Vector3(1.05, 0.7, 1.0), DUCK_C, 16, 8)
	kp.ball(Vector3(0, 3.45, 0.75), Vector3(1.2, 1.15, 1.18), DUCK_C, 20, 12)
	kp.ball(Vector3(0, 3.3, 2.05), Vector3(0.62, 0.22, 0.7), BEAK_C, 14, 8)
	kp.ball(Vector3(0, 3.1, 1.95), Vector3(0.5, 0.15, 0.55), BEAK_C.darkened(0.1), 12, 6)
	for sd: float in [-1.0, 1.0]:
		kp.ball(Vector3(1.75 * sd, 1.55, -0.3), Vector3(0.38, 0.62, 1.25), DUCK_C.darkened(0.06), 12, 8)
		k("plastic", true).ball(Vector3(0.55 * sd, 3.82, 1.68), Vector3(0.17, 0.2, 0.12), INK_C, 10, 6)
		k("glow", true).ball(Vector3(0.6 * sd, 3.9, 1.79), Vector3(0.05, 0.05, 0.03), Color(0.85, 0.85, 0.85), 6, 4)
	_un()

## the hairbrush lying on its back on the floor at 'at': its oak paddle, the black cushion in it, its bristles up (they prick:
## ToyBathroom's tack), its handle along +x
func hairbrush(at: Vector3) -> void:
	if not live(): return
	_plate(k("oak"), at, 2.2, 1.3, 1.1, 0.0, 0.2, OAK_C, 0.08)
	_plate(k("plastic"), at, 1.9, 1.05, 0.9, 0.2, 0.27, Color("2a2622"), 0.04)
	var kb := k("plastic", true)
	for i in 7:
		for j in 4:
			var p := at + Vector3(-1.5 + i * 0.5 + (0.25 if j % 2 == 1 else 0.0) - 0.12, 0.27, -0.75 + j * 0.5)
			if absf(p.x - at.x) > 1.65: continue
			kb.cyl(p, 0.045, 0.04, 0.26, Color("1d1a17"), 5, false)
			kb.ball(p + Vector3(0, 0.29, 0), Vector3(0.06, 0.05, 0.06), Color("3a3633"), 6, 4)
	xf = Transform3D(Basis(Vector3(0, 0.62, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)), at + Vector3(1.9, 0.23, 0))
	k("oak").lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.34, 0.05), Vector2(0.28, 0.9), Vector2(0.27, 2.4), Vector2(0.34, 3.6), Vector2(0.36, 4.0), Vector2(0.28, 4.25), Vector2(0.0, 4.3)]), OAK_C.darkened(0.05), 14)
	_un()

## the bathroom scales on the floor, lo..hi: their white base, their dark glass top, its two footprints, the read-out lit
func scales(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c := (lo + hi) * 0.5; var hx := (hi.x - lo.x) * 0.5; var hz := (hi.z - lo.z) * 0.5
	_plate(k("plastic"), Vector3(c.x, 0.0, c.z), hx, hz, 0.8, 0.06, hi.y - 0.12, WHITE, 0.08)
	_plate(k("glass"), Vector3(c.x, 0.0, c.z), hx - 0.18, hz - 0.18, 0.7, hi.y - 0.12, hi.y, Color("3a4248"), 0.05)
	for sd: float in [-1.0, 1.0]:
		flat_poly(k("glass", true), _rr(Vector2(c.x + 1.05 * sd, c.z + 0.5), 0.62, 1.55, 0.58), hi.y + 0.01, Color("56616a"))
	k("glow").quad(Vector3(c.x - 0.9, hi.y + 0.012, lo.z + 0.6), Vector3(c.x + 0.9, hi.y + 0.012, lo.z + 0.6), Vector3(c.x + 0.9, hi.y + 0.012, lo.z + 1.3), Vector3(c.x - 0.9, hi.y + 0.012, lo.z + 1.3), Vector3.UP, Color("7fbfae"))
	for q in 4:
		var p := Vector3(c.x + (hx - 0.6) * (1.0 if q % 2 == 0 else -1.0), 0.0, c.z + (hz - 0.6) * (1.0 if q < 2 else -1.0))
		k("metal").cyl(p, 0.4, 0.4, 0.06, Color("3a3d40"), 10)

## the floor's drain at c, its grate's top at 'top' (a step): the mosaic round it, its chrome grate and slots (its water leaps
## up out of it: jet)
func drain(c: Vector3, top: float) -> void:
	if not live(): return
	_top(k("mosaic"), c.x - 3.4, c.z - 3.4, c.x + 3.4, c.z + 3.4, 0.012, Color(0.9, 0.9, 0.9))
	_plate(k("chrome"), Vector3(c.x, 0.0, c.z), 1.7, 1.7, 0.3, 0.0, top, CHROME, 0.08)
	var kd := k("metal", true)
	for q in 6:
		var z := c.z - 1.15 + q * 0.46
		if absf(z - c.z) < 0.5: continue
		kd.box(Vector3(c.x - 1.15, top + 0.002, z - 0.1), Vector3(c.x + 1.15, top + 0.01, z + 0.1), Color("2c3035"))
	k("chrome").disc(Vector3(c.x, top + 0.012, c.z), 0.95, CHROME.darkened(0.1), 20, 0.7)
	kd.disc(Vector3(c.x, top + 0.01, c.z), 0.7, Color("2c3035"), 20)

## the soap slick on the tiles at 'at' (for later: you would slide on it): a sheen of suds, a few bubbles on it
func slick(at: Vector3) -> void:
	if not live(): return
	var poly := PackedVector2Array(); var m := 28
	for i in m:
		var t := TAU * i / m; var rr := 3.6 * (1.0 + 0.22 * sin(3.0 * t + 0.7) + 0.12 * sin(5.0 * t + 2.1))
		poly.push_back(Vector2(at.x + cos(t) * rr * 1.3, at.z + sin(t) * rr))
	flat_poly(k("suds"), poly, 0.02, Color(1, 1, 1, 0.7))
	var kc := k("clear", true)
	for q in 6:
		var a := q * 2.4; var rr := 0.18 + 0.2 * _h(q, at.x); var d := 1.0 + 2.2 * _h(at.z, q)
		kc.ball(Vector3(at.x + cos(a) * d * 1.3, 0.02 + rr * 0.8, at.z + sin(a) * d), Vector3(rr, rr * 0.8, rr), Color(0.9, 0.97, 1.0, 0.35), 10, 6)

# ---------------- east: the bathtub, the bath in it, the podium, the sponges, the line's hook ----------------
## the bathtub, x0..x1 and z0..z1 (its east side against the wall, its north against the ledge), its rim's top at 'top' round
## its hollow I (x0, z0, x1, z1): white enamel panels on its plinth, its rolled rim and wide deck, the hollow under the bath;
## the bath milky turquoise at 'water' (one light material, its light running: flow), bubbles round its edge and drifts of
## them, the duck goes round in it
func tub(x0: float, z0: float, x1: float, z1: float, I: Array, top: float, floor_: float, water: float) -> void:
	if not live(): return
	var O := _rr(Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5), (x1 - x0) * 0.5, (z1 - z0) * 0.5, 0.6, 5)
	var In := _rr(Vector2((float(I[0]) + float(I[2])) * 0.5, (float(I[1]) + float(I[3])) * 0.5), (float(I[2]) - float(I[0])) * 0.5, (float(I[3]) - float(I[1])) * 0.5, 2.5, 5)
	var ke := k("enamel"); var w := WHITE; var lo := w.darkened(0.12)
	_loops(k("metal"), [[_grow(O, -0.25), 0.0], [_grow(O, -0.25), 0.42], [O, 0.42]], Color("8a8d90"))   # (its plinth, set back)
	_loops(ke, [[O, 0.42], [O, top - 0.7], [_mix(O, In, 0.05), top - 0.3], [_mix(O, In, 0.14), top - 0.06], [_mix(O, In, 0.24), top],
		[_mix(O, In, 0.8), top], [_mix(O, In, 0.9), top - 0.08], [_mix(O, In, 0.97), top - 0.36], [In, top - 0.7], [_grow(In, -0.5), floor_ - 1.2],
		[_grow(In, -1.2), floor_ - 1.9]], func(r: int, _c: int) -> Color: return [lo, w, w, w, w, w, w, w, w.darkened(0.05), w.darkened(0.15), w.darkened(0.2)][r])
	flat_poly(ke, _grow(In, -1.2), floor_ - 1.9, w.darkened(0.2))
	# the bath: one sheet out to where its level meets the enamel (between the rim's loops at 0.8 and 0.9, top and top - 0.08:
	# its edge the waterline, a hair into the enamel), the bubbles round its edge, drifts of them
	var wl := _mix(O, In, 0.8 + 0.1 * (top - water) / 0.08 - 0.008)
	flat_poly(k("bathwater"), wl, water, Color(1, 1, 1, 0.93))
	var kb := k("suds")
	_loops(kb, [[wl, water + 0.02], [_grow(In, -1.3), water + 0.02]], func(r: int, _c: int) -> Color: return Color(1, 1, 1, 0.92 if r == 0 else 0.0))
	for d: Array in [[Vector2(46.0, -24.0), 6.5, 4.0, 1.0], [Vector2(37.0, 15.0), 4.5, 3.2, 2.0], [Vector2(58.0, 10.0), 3.2, 2.2, 3.0]]:
		var c: Vector2 = d[0]; var rx: float = d[1]; var rz: float = d[2]; var sd: float = d[3]; var poly := PackedVector2Array()
		for i in 26:
			var t := TAU * i / 26.0; var rr := 1.0 + 0.2 * sin(3.0 * t + sd) + 0.1 * sin(7.0 * t + sd * 2.0)
			poly.push_back(c + Vector2(cos(t) * rx, sin(t) * rz) * rr)
		flat_poly(kb, poly, water + 0.03, Color(1, 1, 1, 0.95))
		var kc := k("clear", true)
		for q in 5:
			var a := q * 2.39 + sd; var rr := 0.25 + 0.3 * _h(q, sd); var p := c + Vector2(cos(a) * rx * 0.5, sin(a) * rz * 0.5)
			kc.ball(Vector3(p.x, water + 0.03 + rr * 0.7, p.y), Vector3(rr, rr * 0.85, rr), Color(0.92, 0.98, 1.0, 0.3), 10, 6)

## steam off the bath at 'at' (for later: it would hide what is past it): sheets crossed, faint at the water, fading out up high
func steam(at: Vector3) -> void:
	if not live(): return
	_steam_at(Vector3(at.x, ToyBathroom.WATER_Y, at.z), 4.5, 15.0)
	_steam_at(Vector3(at.x - 9.0, ToyBathroom.WATER_Y, at.z - 14.0), 3.5, 11.0)

## the podium of tiled steps up to the tub's rim, x0..x1 (up toward +x) and z0..z1, n steps up to 'top': sea-green tiled risers
## and sides, marble treads with rounded noses
func podium(x0: float, x1: float, z0: float, z1: float, n: int, top: float) -> void:
	if not live(): return
	var kt := k("wall_tile"); var km := k("marble"); var run := (x1 - x0) / n; var rise := top / n
	var lo := Color(0.86, 0.86, 0.86); var hi := Color(0.96, 0.96, 0.96)
	for i in n:
		var xa := x0 + i * run; var xb := xa + run; var y := (i + 1) * rise
		_rect(kt, 0, xa, z0, z1, y - rise, y - 0.12, -1.0, lo.lerp(hi, (y - rise) / top), lo.lerp(hi, y / top))
		_top(km, xa + 0.12, z0, xb, z1, y, Color(1, 1, 1))
		km.box(Vector3(xa - 0.04, y - 0.14, z0), Vector3(xa + 0.14, y, z1), Color(0.98, 0.98, 0.98), 0, 0.06)
		_rect(kt, 2, z0, xa, xb, 0.0, y, -1.0, lo, lo.lerp(hi, y / top)); _rect(kt, 2, z1, xa, xb, 0.0, y, 1.0, lo, lo.lerp(hi, y / top))

## a bath sponge, lo..hi: the raft floating in the bath (yellow; it rides a little into the water), or the pink one on the deck
func sponge(lo: Vector3, hi: Vector3, floating: bool) -> void:
	if not live(): return
	var c := Color("f3c64f") if floating else Color("f29bb0")
	var a := Vector3(lo.x, lo.y - (0.4 if floating else 0.0), lo.z)
	k("sponge").cushion(a, hi, c, 0.22, 0.35, 0.06, 8)
	if floating:
		var poly := _grow(_rr(Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5), (hi.x - lo.x) * 0.5, (hi.z - lo.z) * 0.5, 0.9), 0.6)
		flat_poly(k("suds"), poly, ToyBathroom.WATER_Y + 0.025, Color(1, 1, 1, 0.55))

## the clothesline's hook on the east wall at 'at': its round plate, its hook out of the wall, the line's loop over it
func cord_hook(at: Vector3) -> void:
	if not live(): return
	_olathe("chrome", at, Vector3.LEFT, PackedVector2Array([Vector2(0.9, 0.0), Vector2(0.9, 0.12), Vector2(0.45, 0.25), Vector2(0.0, 0.27)]), CHROME, 16)
	k("chrome").tube(_curve([at + Vector3(-0.2, 0, 0), at + Vector3(-0.55, -0.15, 0), at + Vector3(-0.8, -0.35, 0), at + Vector3(-0.95, -0.1, 0), at + Vector3(-0.9, 0.25, 0)], 3), 0.12, CHROME, 8, true)
	k("rope").tube(_curve([at + Vector3(-0.4, 0.0, 0.2), at + Vector3(-0.75, -0.22, 0.12), at + Vector3(-0.8, -0.22, -0.1), at + Vector3(-0.4, 0.0, -0.2)], 3), 0.08, Color("efe6d2"), 6)

# ---------------- south: the toilet and its wall, the washing machine, the towel ladder, the basket, the bin, the door ----------------
## the toilet's boxed-in wall, x0..x1 and z0..z1, up to 'top': tiled all round, its marble top, the chrome flush plate on its
## east face over the toilet (its two buttons), the toilet roll holder along from it (a roll on it, a sheet hanging)
func wc_wall(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var kt := k("wall_tile"); var lo := Color(0.86, 0.86, 0.86); var hi := Color(0.97, 0.97, 0.97); var t1 := top - 0.4
	_rect(kt, 0, x1, z0, z1, 0.0, t1, 1.0, lo, hi); _rect(kt, 0, x0, z0, z1, 0.0, t1, -1.0, lo, hi)
	_rect(kt, 2, z0, x0, x1, 0.0, t1, -1.0, lo, hi); _rect(kt, 2, z1, x0, x1, 0.0, t1, 1.0, lo, hi)
	_plate(k("marble"), Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5), (x1 - x0) * 0.5, (z1 - z0) * 0.5, 0.1, t1, top, Color(1, 1, 1), 0.15)
	var kc := k("chrome"); var fz := 33.0; var fy := 10.5
	kc.box(Vector3(x1, fy - 1.0, fz - 1.6), Vector3(x1 + 0.12, fy + 1.0, fz + 1.6), CHROME.darkened(0.08), 0, 0.08)
	kc.box(Vector3(x1 + 0.1, fy - 0.82, fz - 1.42), Vector3(x1 + 0.2, fy + 0.82, fz - 0.06), CHROME, 0, 0.05)
	kc.box(Vector3(x1 + 0.1, fy - 0.82, fz + 0.06), Vector3(x1 + 0.2, fy + 0.82, fz + 1.42), CHROME, 0, 0.05)
	var hy := 6.5; var hz := 41.0
	_olathe("chrome", Vector3(x1, hy, hz - 1.45), Vector3.RIGHT, PackedVector2Array([Vector2(0.45, 0.0), Vector2(0.45, 0.1), Vector2(0.2, 0.2), Vector2(0.18, 1.1), Vector2(0.0, 1.12)]), CHROME, 12)
	kc.tube(PackedVector3Array([Vector3(x1 + 1.0, hy, hz - 1.45), Vector3(x1 + 1.0, hy, hz + 1.3)]), 0.13, CHROME, 8, true)
	_olathe("paper", Vector3(x1 + 1.0, hy, hz - 1.15), Vector3.BACK, PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.72, 0.02), Vector2(0.78, 0.1), Vector2(0.78, 2.1), Vector2(0.72, 2.18), Vector2(0.3, 2.2)]), WHITE.darkened(0.04), 18)
	k("paper").quad(Vector3(x1 + 1.78, hy, hz - 1.05), Vector3(x1 + 1.78, hy, hz + 0.95), Vector3(x1 + 1.8, hy - 1.4, hz + 0.95), Vector3(x1 + 1.8, hy - 1.4, hz - 1.05), Vector3.RIGHT, WHITE.darkened(0.06))
	k("paper").quad(Vector3(x1 + 1.78, hy, hz + 0.95), Vector3(x1 + 1.78, hy, hz - 1.05), Vector3(x1 + 1.8, hy - 1.4, hz - 1.05), Vector3(x1 + 1.8, hy - 1.4, hz + 0.95), Vector3.LEFT, WHITE.darkened(0.12))

## the wall-hung toilet, x0..x1 (out from its wall at x0) and z0..z1: its white bowl (an egg, round toward the room, narrower
## below) from 'foot' up to its rim, its seat and its lid shut over it (its top at 'top'), its hinges
func toilet(x0: float, z0: float, x1: float, z1: float, foot: float, top: float) -> void:
	if not live(): return
	var c := Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5); var E := _egg(c, (x1 - x0) * 0.5, (z1 - z0) * 0.5, 1.0, 0.35, 32, 0.12)
	var o := Vector2(x0, c.y); var rim := top - 0.7; var kc := k("ceramic")
	_loops(kc, [[_sc(E, o, 0.6, 0.52), foot], [_sc(E, o, 0.78, 0.7), foot + 0.35], [_sc(E, o, 0.93, 0.88), foot + 1.3], [_sc(E, o, 1.0, 1.0), rim - 0.55], [_sc(E, o, 1.0, 1.0), rim]], func(r: int, _c: int) -> Color: return WHITE.darkened(0.14) if r == 0 else WHITE)
	flat_poly(kc, _sc(E, o, 0.6, 0.52), foot, WHITE.darkened(0.25), false)
	var kp := k("plastic")
	_slab(kp, _sc(E, o, 0.99, 0.98), rim, rim + 0.33, WHITE, 0.1, 2, true)
	_slab(kp, _sc(E, o, 0.97, 0.95), rim + 0.33, top, WHITE, 0.18)
	for s: float in [-1.0, 1.0]:
		_olathe("chrome", Vector3(x0 + 0.9, rim + 0.33, c.y + s * 1.9 - 0.55), Vector3.BACK, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.24, 0.02), Vector2(0.26, 1.08), Vector2(0.0, 1.1)]), CHROME, 10)

## the toilet brush in its holder at 'at': a white pot, the brush's handle up out of it
func loo_brush(at: Vector3) -> void:
	if not live(): return
	k("ceramic").lathe(at, PackedVector2Array([Vector2(1.1, 0.0), Vector2(1.25, 0.15), Vector2(1.25, 3.2), Vector2(1.12, 3.4), Vector2(0.98, 3.4), Vector2(0.96, 3.0)]), WHITE, 22)
	k("metal").disc(at + Vector3(0, 3.0, 0), 0.96, Color("3a3d40"), 18)
	k("plastic").lathe(at + Vector3(0, 3.0, 0), PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.2, 2.2), Vector2(0.32, 2.35), Vector2(0.32, 2.55), Vector2(0.0, 2.6)]), WHITE, 10)

## the washing machine, x0..x1 and z0..z1 (its front at z0, looking -z), up to 'top': its white body on its feet, its control
## panel (the soap drawer, the lit read-out, the dial), its round door (its ring, its chrome trim, its glass, the dark drum and
## the washing in it, its handle)
func washer(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	k("enamel").box(Vector3(x0, 0.55, z0), Vector3(x1, top, z1), WHITE, 0, 0.4)
	var kd := k("metal")
	kd.box(Vector3(x0 + 0.4, 0.0, z0 + 0.4), Vector3(x1 - 0.4, 0.55, z1 - 0.4), Color("3a3d40"))
	var kp := k("plastic")
	kp.box(Vector3(x0 + 0.25, top - 2.4, z0 - 0.06), Vector3(x1 - 0.25, top - 0.25, z0 + 0.2), Color("e2e0db"), 0, 0.12)
	kp.box(Vector3(x0 + 0.6, top - 2.05, z0 - 0.16), Vector3(x0 + 4.2, top - 0.6, z0), Color("ecebe6"), 0, 0.1)
	k("metal", true).box(Vector3(x0 + 1.3, top - 1.0, z0 - 0.18), Vector3(x0 + 3.5, top - 0.78, z0 - 0.15), Color("3a3d40"))
	k("glow").quad(Vector3(x0 + 5.0, top - 1.75, z0 - 0.07), Vector3(x0 + 7.0, top - 1.75, z0 - 0.07), Vector3(x0 + 7.0, top - 0.95, z0 - 0.07), Vector3(x0 + 5.0, top - 0.95, z0 - 0.07), Vector3.FORWARD, Color("8fcfc4"))
	var dial := Vector3(x1 - 1.6, top - 1.33, z0 - 0.06)
	_olathe("chrome", dial, Vector3.FORWARD, PackedVector2Array([Vector2(0.78, 0.0), Vector2(0.78, 0.25), Vector2(0.66, 0.38), Vector2(0.0, 0.4)]), CHROME, 24)
	k("metal", true).box(dial + Vector3(-0.06, 0.0, -0.42), dial + Vector3(0.06, 0.55, -0.4), Color("3a3d40"))
	var c := Vector3((x0 + x1) * 0.5, 6.6, z0)
	_olathe("metal", c, Vector3.FORWARD, PackedVector2Array([Vector2(2.6, 0.02), Vector2(0.0, 0.02)]), Color("2c3035"), 32)
	var cw: Array = [TOWEL_CS[0], TOWEL_CS[2], TOWEL_CS[4]]
	for q in 3:
		var a := q * 2.1 + 0.5
		blob(k("cloth"), c + Vector3(cos(a) * 1.1, sin(a) * 1.0 - 0.4, -0.3), Vector3(1.15, 0.85, 0.25), cw[q], q * 1.7, 10, 6, 0.25, 0.7)
	_olathe("plastic", c, Vector3.FORWARD, PackedVector2Array([Vector2(3.6, 0.0), Vector2(3.6, 0.22), Vector2(3.35, 0.45), Vector2(2.75, 0.52), Vector2(2.6, 0.42), Vector2(2.56, 0.2)]), Color("d9dad6"), 40)
	_olathe("chrome", c, Vector3.FORWARD, PackedVector2Array([Vector2(2.95, 0.5), Vector2(2.82, 0.58), Vector2(2.66, 0.52)]), CHROME, 40)
	_olathe("clear", c, Vector3.FORWARD, PackedVector2Array([Vector2(2.58, 0.3), Vector2(1.9, 0.62), Vector2(0.0, 0.74)]), Color(0.86, 0.95, 0.96, 0.3), 32)
	k("chrome").box(Vector3(c.x - 3.75, c.y - 1.0, z0 - 0.75), Vector3(c.x - 3.3, c.y + 1.0, z0 - 0.4), CHROME, 0, 0.12)

## the towel ladder leaning on the washing machine, x0 (its foot) .. x1 (its top) and z0..z1, n slats up to 'top' (ToyBathroom's
## treads): its two oak rails under them, its slats, a towel hung over its top four
func towel_ladder(x0: float, x1: float, z0: float, z1: float, n: int, top: float) -> void:
	if not live(): return
	var ko := k("oak"); var run := (x1 - x0) / n; var rise := top / n
	for z: float in [z0 + 0.45, z1 - 0.45]:
		beam(Vector3(x0 + 0.2, 0.0, z), Vector3(x1 - 0.2, top - 0.35, z), 0.5, 0.7, OAK_C.darkened(0.12), "oak")
	for i in n:
		var y := (i + 1) * rise
		ko.box(Vector3(x0 + i * run + 0.03, y - 0.45, z0 + 0.15), Vector3(x0 + (i + 1) * run - 0.03, y, z1 - 0.15), OAK_C.lerp(Color("c99a6a"), _h(i, 7.0) * 0.5), 2, 0.08)
	var xa := x0 + (n - 4) * run + 0.1; var xb := x1 - 0.2; var P := [[-2.2, -0.75], [-0.9, -0.62], [-0.15, -0.35], [0.06, 0.0], [0.06, z1 - z0], [-0.15, z1 - z0 + 0.35], [-0.9, z1 - z0 + 0.6], [-2.0, z1 - z0 + 0.72]]
	var rows := []
	for e: Array in P:
		var row := PackedVector3Array()
		for i in 7:
			var x := lerpf(xa, xb, i / 6.0); var y := (x - x0) / run * rise + rise + float(e[0])
			row.push_back(Vector3(x, y, z0 + float(e[1]) + (0.08 * sin(x * 2.3) if absf(float(e[0])) > 0.5 else 0.0)))
		rows.push_back(row)
	var tc: Color = TOWEL_CS[3]
	k("towel").grid(rows, func(r: int, _c: int) -> Color: return tc.darkened(0.15) if r == 1 or r == 6 else tc, [], true)

## the laundry basket at c (its foot), r round at its top, h high: woven wicker (out and in), its rolled rim, its hand holes,
## the washing heaped in it, a sleeve over its rim
func laundry(c: Vector3, r: float, h: float) -> void:
	if not live(): return
	k("wicker").lathe(c, PackedVector2Array([Vector2(r * 0.86, 0.0), Vector2(r * 0.88, 0.3), Vector2(r, h - 0.45), Vector2(r + 0.16, h - 0.25), Vector2(r + 0.16, h), Vector2(r - 0.2, h), Vector2(r - 0.26, h - 0.3), Vector2(r * 0.86 - 0.26, 1.0), Vector2(0.0, 0.9)]), WICKER_C, 40)
	for s: float in [-1.0, 1.0]:
		_odisc("metal", c + Vector3(s * (r + 0.02), h - 1.35, 0.0), Vector3(s, 0, 0), 1.0, 0.42, Color("3a2c1e"))
	var kc := k("cloth")
	var cs := [Color("7fb4c9"), Color("e8a0a8"), Color("efe6d2"), Color("9cc49a"), Color("c9b6e4"), Color("e9c46a")]
	for q in 6:
		var a := q * 2.39996; var d := (r - 1.6) * (0.25 + 0.6 * _h(q, 3.0)); var ry := 0.55 + 0.3 * _h(q, 5.0)   # (its top under h)
		blob(kc, c + Vector3(cos(a) * d, h - 0.95 - 0.3 * _h(q, 1.0), sin(a) * d), Vector3(1.6, ry, 1.3), cs[q], q * 1.3, 12, 7, 0.28, 0.7)
	kc.tube(_curve([c + Vector3(0.4, h - 0.6, r - 1.6), c + Vector3(0.5, h + 0.35, r - 0.35), c + Vector3(0.45, h + 0.1, r + 0.45), c + Vector3(0.35, h - 1.6, r + 0.5), c + Vector3(0.3, h - 3.0, r + 0.25)], 3), 0.42, Color("7fb4c9"), 10)
## an oval flat on a face looking d at 'at', a across (level) and b up, its colour
func _odisc(m: String, at: Vector3, d: Vector3, a: float, b: float, col: Color, det := false) -> void:
	var n := d.normalized(); var V := Vector3.UP if absf(n.y) < 0.9 else Vector3.BACK; var U := n.cross(V).normalized(); V = U.cross(n).normalized()
	xf = Transform3D(Basis(U * a, n, V * b), at)
	k(m, det).lathe(Vector3.ZERO, PackedVector2Array([Vector2(1.0, 0.0), Vector2(0.0, 0.002)]), col, 20); _un()

## the pedal bin at 'at': its black base, its brushed chrome body, its lid's dome and its hinge behind, its pedal before it
func pedal_bin(at: Vector3) -> void:
	if not live(): return
	var kp := k("plastic"); var dark := Color("2a2622")
	kp.lathe(at, PackedVector2Array([Vector2(1.95, 0.0), Vector2(2.02, 0.1), Vector2(2.02, 0.5), Vector2(1.9, 0.55)]), dark, 24)
	k("chrome").lathe(at, PackedVector2Array([Vector2(1.9, 0.55), Vector2(2.05, 4.55), Vector2(2.1, 4.62), Vector2(2.0, 4.66)]), CHROME.darkened(0.08), 28)
	k("metal").lathe(at, PackedVector2Array([Vector2(2.0, 4.66), Vector2(2.0, 4.7)]), dark, 28)
	k("chrome").lathe(at, PackedVector2Array([Vector2(2.0, 4.7), Vector2(2.1, 4.71), Vector2(2.08, 4.85), Vector2(1.7, 5.05), Vector2(0.9, 5.18), Vector2(0.0, 5.2)]), CHROME, 28)
	kp.box(Vector3(at.x - 0.6, 4.3, at.z + 1.85), Vector3(at.x + 0.6, 4.95, at.z + 2.3), dark, 0, 0.1)
	kp.box(Vector3(at.x - 0.75, 0.18, at.z - 2.6), Vector3(at.x + 0.75, 0.42, at.z - 1.8), dark, 0, 0.08)

## a pair of slippers by the door at 'at' (between them), their toes into the room (-z): pale blue soles shaped to the foot,
## a puffed strap over each, its holes
func slippers(at: Vector3) -> void:
	if not live(): return
	var col := Color("9fb7c8"); var kp := k("plastic")
	for sd: float in [-1.0, 1.0]:
		var c := Vector2(at.x + 1.75 * sd, at.z); var sole := _foot(c, 5.6, 2.9, sd)
		_slab(kp, sole, 0.0, 0.3, col.darkened(0.12), 0.1)
		_slab(kp, _grow(sole, -0.22), 0.3, 0.36, col.lightened(0.06), 0.03)
		kp.cushion(Vector3(c.x - 1.25, 0.3, c.y - 2.05), Vector3(c.x + 1.25, 0.82, c.y - 0.45), col, 0.3, 0.55, 0.0, 6)
		var kd := k("metal", true)
		for q in 3:
			for e in 2: kd.disc(Vector3(c.x - 0.5 + q * 0.5, 0.825, c.y - 1.55 + e * 0.6), 0.08, col.darkened(0.4), 6)
## a slipper's sole round c, L long (its toe -z) and W wide, its big toe's side toward the pair's middle (sd: which one),
## anticlockwise
static func _foot(c: Vector2, L: float, W: float, sd: float) -> PackedVector2Array:
	var out := PackedVector2Array(); var m := 30
	for i in m:
		var t := TAU * i / m; var u := signf(cos(t)) * pow(absf(cos(t)), 0.8); var v := signf(sin(t)) * pow(absf(sin(t)), 0.8)   # (u 1 at its toe, v across it: squarer than an ellipse)
		var wide := W * 0.5 * (0.72 + 0.28 * smoothstep(-0.7, 0.35, u))
		if v * sd < 0.0: wide *= 1.0 - 0.12 * exp(-pow((u + 0.05) / 0.35, 2.0))   # (its arch, inside)
		out.push_back(c + Vector2(v * wide - sd * 0.12 * W * maxf(u, 0.0) * maxf(u, 0.0), -u * L * 0.5))
	return out

## the bath mat before the door, x0..x1 and z0..z1: thick blue terry, a lighter panel in it
func bath_mat(x0: float, z0: float, x1: float, z1: float) -> void:
	if not live(): return
	var c := Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5); var col := Color("6fa8c9")
	_plate(k("towel"), c, (x1 - x0) * 0.5, (z1 - z0) * 0.5, 0.8, 0.0, 0.2, col, 0.12)
	_plate(k("towel"), c, (x1 - x0) * 0.5 - 1.0, (z1 - z0) * 0.5 - 1.0, 0.5, 0.2, 0.24, col.lightened(0.12), 0.04)

## the door in the south wall, x0..x1 and up to h (shut): its painted jambs and head, its four-panelled leaf, its casing, its
## lever and the lock's turn, its hinges, a robe on its hook. The leaf with all that is on it is drawn by itself (region "door"),
## and so is the dark behind it ("doordark"): once the giant is beaten the film swings it open (GiantSecret, (다음 버전))
const DOOR_Z := HALF + 0.6           # the leaf's near face
func door(x0: float, x1: float, h: float) -> void:
	if not live(): return
	var kp := k("paint"); var D := 1.4; var lz := DOOR_Z; var here := region
	_rect(kp, 0, x0, HALF, HALF + D, 0.0, h, 1.0, TRIM_C.darkened(0.12)); _rect(kp, 0, x1, HALF, HALF + D, 0.0, h, -1.0, TRIM_C.darkened(0.12))
	kp.quad(Vector3(x0, h, HALF), Vector3(x1, h, HALF), Vector3(x1, h, HALF + D), Vector3(x0, h, HALF + D), Vector3.DOWN, TRIM_C.darkened(0.18))
	k("marble").box(Vector3(x0, 0.0, HALF - 0.3), Vector3(x1, 0.1, HALF + D), Color(1, 1, 1), 0, 0.03)   # (its threshold)
	for b: Array in [[x0 - 1.5, x0, 0.0, h + 1.5], [x1, x1 + 1.5, 0.0, h + 1.5], [x0, x1, h, h + 1.5]]:
		kp.box(Vector3(b[0], b[2], HALF - 0.25), Vector3(b[1], b[3], HALF), TRIM_C, 0, 0.08)
	region = "doordark"; k("metal").quad(Vector3(x0, 0.0, HALF + D), Vector3(x1, 0.0, HALF + D), Vector3(x1, h, HALF + D), Vector3(x0, h, HALF + D), Vector3.FORWARD, Color("2c2a27"))   # (behind it: dark)
	region = "door"; var ks := k("satin"); var L := TRIM_C.darkened(0.03)
	ks.box(Vector3(x0 + 0.1, 0.15, lz), Vector3(x1 - 0.1, h - 0.1, lz + 0.45), L.darkened(0.04), 0, 0.05)
	for b: Array in [[x0 + 0.1, x0 + 2.1, 0.15, h - 0.1], [x1 - 2.1, x1 - 0.1, 0.15, h - 0.1], [x0 + 2.1, x1 - 2.1, h - 2.1, h - 0.1], [x0 + 2.1, x1 - 2.1, 14.6, 16.6], [x0 + 2.1, x1 - 2.1, 0.15, 3.4], [-1.0, 1.0, 3.4, 14.6], [-1.0, 1.0, 16.6, h - 2.1]]:
		ks.box(Vector3(b[0], b[2], lz - 0.12), Vector3(b[1], b[3], lz), L, 0, 0.05)
	var kc := k("chrome"); var hx := x1 - 1.1
	for y: float in [15.5, 17.6]:
		_olathe("chrome", Vector3(hx, y, lz - 0.12), Vector3.FORWARD, PackedVector2Array([Vector2(0.5, 0.0), Vector2(0.5, 0.1), Vector2(0.3, 0.18), Vector2(0.2, 0.45), Vector2(0.0, 0.47)]), CHROME, 16)
	region = "lever"; beam(Vector3(hx + 0.2, 15.5, lz - 0.55), Vector3(hx - 2.2, 15.4, lz - 0.62), 0.28, 0.3, CHROME, "chrome"); region = "door"   # (by itself too: it is pressed down)
	kc.box(Vector3(hx - 0.07, 17.4, lz - 0.75), Vector3(hx + 0.07, 17.8, lz - 0.5), CHROME, 0, 0.03)
	for y: float in [4.0, 16.0, 28.0]:
		kc.cyl(Vector3(x0 + 0.12, y - 0.8, lz - 0.05), 0.2, 0.2, 1.6, CHROME.darkened(0.1), 10, true, true)
	# the robe on its hook
	var hk := Vector3(0.0, 28.0, lz - 0.12)
	_olathe("chrome", hk, Vector3.FORWARD, PackedVector2Array([Vector2(0.4, 0.0), Vector2(0.4, 0.1), Vector2(0.18, 0.2), Vector2(0.16, 0.7), Vector2(0.0, 0.72)]), CHROME, 12)
	var rc := Color("c9a6b5"); var rows := []; var n := 9
	for j in 13:
		var y := lerpf(28.2, 10.0, j / 12.0); var w := 0.6 + 3.0 * (1.0 - smoothstep(25.4, 28.2, y)) + 0.4 * (1.0 - smoothstep(10.0, 20.0, y)); var row := PackedVector3Array()
		for i in n + 1:
			var x := lerpf(-w, w, float(i) / n); var u := x / maxf(w, 0.01)
			var bulge := 0.12 + 0.6 * (1.0 - u * u) * (1.0 - smoothstep(25.0, 28.2, y)) + 0.12 * sin(x * 2.4 + y * 0.3) * (1.0 - smoothstep(20.0, 26.0, y))
			row.push_back(Vector3(x, y, lz - 0.2 - bulge))
		rows.push_back(row)
	k("towel").grid(rows, func(r: int, _c: int) -> Color: return rc.darkened(0.14) if r == 7 else rc, [], true)
	for s: float in [-1.0, 1.0]:
		k("towel").tube(_curve([Vector3(0.6 * s, 18.6, lz - 1.0), Vector3(0.9 * s, 17.4, lz - 0.95), Vector3(0.8 * s, 15.6, lz - 0.85), Vector3(1.0 * s, 14.0 + 0.6 * s, lz - 0.8)], 3), 0.2, rc.darkened(0.1), 8, true)
	region = here

# ---------------- the two lines ----------------
## the shower's hose: from the mixer's outlet up the cupboard's face (behind the towel rail), over its edge, round the post on
## its top and over it, taut from a down to b (the line you slide down), then onto the bench to its handset lying there:
## ribbed chrome; the post, the handset
func hose(a: Vector3, b: Vector3) -> void:
	if not live(): return
	var cz: float = ToyBathroom.CUPBOARD[3]; var top: float = ToyBathroom.UPPER_Y; var post := Vector3(a.x, top, -29.6); var m := MIXER + Vector3(0, 1.0, 0)
	k("chrome").lathe(post, PackedVector2Array([Vector2(0.45, 0.0), Vector2(0.45, 0.1), Vector2(0.26, 0.2), Vector2(0.26, 2.0), Vector2(0.4, 2.1), Vector2(0.42, 2.3), Vector2(0.3, 2.45), Vector2(0.0, 2.5)]), CHROME, 14)
	var up := _curve([m, m + Vector3(0, 1.5, -0.25), Vector3(m.x, 20.0, cz + 0.32), Vector3(m.x, top - 0.4, cz + 0.3), Vector3(m.x, top + 0.2, cz - 0.15), Vector3(m.x + 0.4, top + 0.2, cz - 1.6), Vector3(post.x + 0.5, top + 0.2, post.z - 0.3), Vector3(post.x + 0.05, top + 0.5, post.z - 0.6), Vector3(post.x, top + 2.0, post.z - 0.48), Vector3(post.x, top + 2.66, post.z), a + Vector3(0, 0.1, -0.6), a], 4)
	var hs := Vector3(b.x, 14.3, b.z + 4.0)   # (where its handset's handle starts, on the bench)
	var down := _curve([b, b + Vector3(0, -0.6, 1.4), Vector3(b.x, 14.5, b.z + 2.9), hs], 4)
	var path := PackedVector3Array(up); path.remove_at(path.size() - 1); path.append_array(down)
	_ribbed(k("chrome"), path, 0.17, CHROME, CHROME.darkened(0.28), 0.3)
	k("chrome").tube(PackedVector3Array([hs, hs + Vector3(0, 0.04, 1.2), hs + Vector3(0, 0.05, 2.2)]), PackedFloat32Array([0.26, 0.3, 0.34]), CHROME, 12, true)
	var hd := Vector3(b.x, 14.0, hs.z + 3.2)
	k("chrome").lathe(hd, PackedVector2Array([Vector2(0.7, 0.0), Vector2(1.1, 0.2), Vector2(1.15, 0.42), Vector2(0.98, 0.54), Vector2(0.0, 0.56)]), CHROME, 24)
	var kn := k("metal", true)
	for ring: Array in [[0.3, 5], [0.62, 10]]:
		for q in int(ring[1]):
			var t := TAU * q / float(ring[1]); var rr: float = ring[0]
			kn.disc(hd + Vector3(cos(t) * rr, 0.565, sin(t) * rr), 0.06, Color("2c3035"), 6)

## the retractable clothesline from its cassette (a) to its hook (b): a white cord, taut (the line you slide down), pegs on it
## near each end, a flannel pegged out by the cassette
func clothesline(a: Vector3, b: Vector3) -> void:
	if not live(): return
	k("rope").tube(PackedVector3Array([a, b]), 0.08, Color("efe6d2"), 6)
	var d := (b - a).normalized(); var cols := [Color("f29bb7"), Color("7fb4c9"), Color("e9c46a"), Color("9cc49a")]; var ts := [0.083, 0.112, 0.9, 0.95]
	for q in 4: _peg(a.lerp(b, float(ts[q])), d, cols[q])
	var side := d.cross(Vector3.UP).normalized(); var rows := []
	for j in 6:
		var row := PackedVector3Array(); var drop := 4.0 * j / 5.0
		for i in 7:
			var t := lerpf(0.081, 0.114, i / 6.0); var p := a.lerp(b, t)
			row.push_back(p + Vector3(0, -0.06 - drop, 0) + side * 0.12 * sin(i * 1.3 + j) * j / 5.0)
		rows.push_back(row)
	var fc: Color = TOWEL_CS[5]
	k("towel").grid(rows, func(r: int, _c: int) -> Color: return fc.darkened(0.15) if r == 4 else fc, [], true)
## a clothes peg clipped on the line at p (the line along d): its two plastic jaws below it, its spring
func _peg(p: Vector3, d: Vector3, col: Color) -> void:
	var side := d.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		_obox("plastic", p + Vector3(0, -0.28, 0) + side * 0.13 * s, d, Vector3.UP, Vector3(0.14, 0.62, 0.09), col)
	_olathe("metal", p + Vector3(0, -0.35, 0) - d * 0.1, d, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.2, 0.0), Vector2(0.2, 0.2), Vector2(0.0, 0.21)]), Color("aeb5bc"), 8, true)

# ---------------- the moving parts (each its own mesh, made once) ----------------
static var _meshes := {}
## a moving part's mesh (a surface a material), drawn once by 'draw' (a BathArt method) and kept: its own frame (the materials
## the bathroom's, so made while it is in use)
static func _part(key: String, draw: StringName) -> ArrayMesh:
	if _meshes.has(key): return _meshes[key]
	var A := BathArt.new(); A.keep = true; A.region = "part"; A.call(draw)
	var m := ArrayMesh.new()
	for kk: String in A.kits:
		var kit: RoomKit = A.kits[kk]
		if kit.is_empty(): continue
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = kit.vs; arr[Mesh.ARRAY_NORMAL] = kit.ns; arr[Mesh.ARRAY_COLOR] = kit.cs; arr[Mesh.ARRAY_TEX_UV] = kit.uv; arr[Mesh.ARRAY_INDEX] = kit.idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(m.get_surface_count() - 1, mat(kk.substr(kk.find("|") + 1)))
	_meshes[key] = m; return m
static func duck() -> ArrayMesh: return _part("duck", &"_duck_boat")
static func jet() -> ArrayMesh: return _part("jet", &"_jet")
static func pump_head() -> ArrayMesh: return _part("pump", &"_pump_head")

## the rubber duck boat (ToyBathroom's train: its origin at the rim's level, the water 0.05 under it; its front +z): its body
## a hull of rings (its back flat enough to stand on, DUCK_TOP), its tail up, its neck and head, its beak, its eyes, its wings
func _duck_boat() -> void:
	var S := [0.0, 0.06, 0.18, 0.35, 0.6, 0.78, 0.92, 1.0]
	var Wd := [0.25, 1.3, 1.95, 2.2, 2.2, 2.05, 1.6, 0.6]
	var Tp := [1.0, 0.95, 0.78, 0.7, 0.7, 0.7, 0.75, 0.6]
	var Bt := [0.3, -0.2, -0.7, -0.95, -1.0, -0.95, -0.7, -0.2]
	var kp := k("plastic"); var rows := []; var m := 28; var e2 := 2.0 / 2.6
	for j in S.size():
		var z := -3.4 + 6.3 * float(S[j]); var w: float = Wd[j]; var t: float = Tp[j]; var b: float = Bt[j]
		var yc := (t + b) * 0.5; var hh := (t - b) * 0.5; var row := PackedVector3Array()
		for i in m + 1:   # (round it the way that turns its faces out: down its +x side first)
			var th := -TAU * i / m; var cx := cos(th); var sy := sin(th)
			row.push_back(Vector3(signf(cx) * pow(absf(cx), e2) * w, yc + signf(sy) * pow(absf(sy), e2) * hh, z))
		rows.push_back(row)
	kp.grid(rows, func(r: int, _c: int) -> Color: return DUCK_C.darkened(0.04) if r == 0 else DUCK_C)
	for e: int in [0, S.size() - 1]:
		var row: PackedVector3Array = rows[e]; var cc := Vector3.ZERO
		for q in m: cc += row[q]
		cc /= m
		for q in m: kp.tri(cc, row[q], row[q + 1], Vector3(0, 0, -1.0 if e == 0 else 1.0), DUCK_C)
	kp.ball(Vector3(0, 0.95, -3.2), Vector3(0.3, 0.26, 0.3), DUCK_C, 10, 6)
	kp.ball(Vector3(0, 0.9, 1.75), Vector3(1.05, 0.75, 0.95), DUCK_C, 16, 8)
	kp.ball(Vector3(0, 1.85, 2.0), Vector3(1.15, 1.15, 1.1), DUCK_C, 22, 14)
	kp.ball(Vector3(0, 1.65, 2.95), Vector3(0.55, 0.2, 0.55), BEAK_C, 14, 8)
	kp.ball(Vector3(0, 1.47, 2.88), Vector3(0.45, 0.13, 0.45), BEAK_C.darkened(0.1), 12, 6)
	for sd: float in [-1.0, 1.0]:
		kp.ball(Vector3(1.95 * sd, 0.35, -0.6), Vector3(0.28, 0.42, 1.3), DUCK_C.darkened(0.07), 12, 8)
		kp.ball(Vector3(0.52 * sd, 2.15, 2.9), Vector3(0.17, 0.2, 0.13), INK_C, 10, 6)
		k("glow").ball(Vector3(0.57 * sd, 2.23, 3.0), Vector3(0.05, 0.05, 0.03), Color(0.85, 0.85, 0.85), 6, 4)

## the drain's water leaping up (1 high at its scale 1: ToyBathroom stretches it): a column of water, its top round, foam at
## its foot
func _jet() -> void:
	k("fall").lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.95, 0.0), Vector2(0.7, 0.25), Vector2(0.6, 0.6), Vector2(0.68, 0.85), Vector2(0.55, 0.96), Vector2(0.0, 1.0)]), Color(1, 1, 1, 0.85), 16)
	k("suds").disc(Vector3(0, 0.02, 0), 1.25, Color(1, 1, 1, 0.9), 18)

## the soap pump's head (its origin at its bottle's top, BASIN_Y; ToyBathroom presses it down 0.22 at most, just over the collar):
## its stem, its rounded square plate (its top 0.45 up, as its collider), its nozzle north
func _pump_head() -> void:
	var kp := k("plastic")
	kp.lathe(Vector3(0, -0.3, 0), PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.24, 0.62), Vector2(0.0, 0.62)]), WHITE.darkened(0.04), 12)
	_plate(kp, Vector3.ZERO, 1.2, 1.2, 0.5, 0.3, 0.45, WHITE, 0.08, true)
	_plate(kp, Vector3.ZERO, 1.0, 1.0, 0.45, 0.0, 0.3, WHITE.darkened(0.06), 0.05)   # (its collar under its plate, 1.89.0: down into the bottle as it throws you)
	kp.tube(_curve([Vector3(0, 0.38, -1.0), Vector3(0, 0.36, -1.7), Vector3(0, 0.25, -2.15), Vector3(0, 0.1, -2.3)], 3), 0.17, WHITE, 10, true)

## the bath's light running, its bubbles drifting, the water falling from the taps and up from the drain, the steam rising
## (ToyBathroom.update: its time)
static func flow(t: float) -> void:
	(mat("bathwater") as StandardMaterial3D).uv1_offset = Vector3(t * 0.011, t * 0.006, 0.0)
	(mat("suds") as StandardMaterial3D).uv1_offset = Vector3(t * 0.004, -t * 0.003, 0.0)
	(mat("fall") as StandardMaterial3D).uv1_offset = Vector3(0.0, -t * 0.9, 0.0)
	(mat("steam") as StandardMaterial3D).uv1_offset = Vector3(0.0, t * 0.06, 0.0)
