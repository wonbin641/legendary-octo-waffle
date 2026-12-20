class_name YardArt
extends RoomArt
## Stage 5-2's yard as it looks (1.88.0, B-81: the owner's guide, and "스테이지5-2야. 최고화질 3d 모델링과 최고화질 그래픽으로
## 만들어"), made the room's way and the kitchen's (RoomArt, RoomKit) with the yard's own pieces and pictures (YardTex): a back
## garden seen by a toy, about a sixteenth of a real one (a real brick 21.5 cm long is 3.6 m here):
##  round it: the mown lawn in its stripes, a red brick wall to the north with its stone coping, its ivy and two hanging
##    baskets, close-board fences west and east on their posts, the house's back wall to the south (blue-grey lap siding,
##    white windows with flower boxes, French doors under a canopy, the eaves, gutter and downpipe, a slate roof and its
##    chimney), and past them trees, a neighbour's roof and a hedge under a summer sky with its clouds (sky());
##  north: the potting bench of weathered cedar along the wall, pots of geraniums, lavender, herbs, a fern, marigolds and
##    succulents on it, sacks, stacks of pots, a watering can and the hose reel under it;
##  west: the hardwood deck on its posts and beams, its stairs, the paving slabs stacked up to the bench, a child's picnic
##    table under a striped parasol, a seat cushion, a planter, the clothesline's post;
##  the middle: the sandstone terrace, its steps, the pool with its lilies, the two-tier fountain with its water falling (it
##    runs: flow()), the bridge of floating treads up to the deck, the big pot upside down;
##  east: the sage green tool shed and its two planks, the raised vegetable bed (lettuces, cabbages, carrots, tomatoes on
##    their canes, the climbing roses on their trellis), the plant stand, the stacked bricks;
##  south: the sandbox with its castle, bucket and spade, the kneeling pad, the sprinkler, the leaf pile, the shrubs, the
##    stepping stones, the worn track the toy dump truck goes round;
##  what moves (made once, ToyYard puts them): the truck and its wheels, the toadstools' caps.
## ToyYard lays what stands in the way and calls these to draw what stands there, every piece inside its collider (a top drawn
## a little proud, a foot sunk into it a hand's breadth at most). Made once and kept (RoomArt.use("yard"): the yard's own
## meshes, materials and light, RoomLight's yard_light.res).

## the glare rule (stage 5 is not to dazzle, the owner's since 1.34.1; aim.tscn measures it): the yard is in the sun, and its
## pale things (the stone, the house's paint, the trim, white plastic) would come out near white; none is whiter than a matte
## white paint is (its corners' colours capped at this luminance, RoomKit.cap), as in the kitchen
const WHITE_CAP := 0.8
const CAPPED := ["plastic", "metal", "paint", "cloth", "stone", "paver", "siding", "glass", "ceramic", "satin", "enamel", "sand"]
## the parts of the yard drawn as one mesh a material (RoomArt.k): all of it is seen at once from most places, so a mesh for
## each part and material drew each again and again (the kitchen's reason, 1.87.0). Its small things (det) keep a mesh to a
## part, faded out a way off
const ONE := ["north", "west", "middle", "east", "south", "gimmicks"]

const CEDAR := Color("a17552")      # the bench and the planks: weathered cedar
const CEDAR_DK := Color("7a5739")
const DECK_C := Color("b47f4f")     # the deck: oiled hardwood
const DECK_DK := Color("85583a")
const FENCE_C := Color("8f6d4f")    # the fences: stained boards
const PINE := Color("c79a63")       # the picnic table, the sandbox, the plant stand
const SHED_C := Color("7c9573")     # the shed: sage green paint
const CREAM := Color("ddd4bf")      # trim: cream paint
const HOUSE_C := Color("a5b3b8")    # the house: pale blue-grey siding
const SASH := Color("e8e2d4")       # its windows' and doors' white paint
const STONE_C := Color("e8dfcc")    # sandstone and cast stone (their pictures' colour, a little warmer)
const CONCRETE := Color("b3ada3")
const TERRA_C := Color("ffffff")    # terracotta (its picture's colour)
const LEAF := Color("4f7d37")
const LEAF_DK := Color("2f5524")
const LEAF_LT := Color("7aa84a")
const BARK_C := Color("6e5a48")
const SAND_C := Color("ffffff")
const HOSE_C := Color("2f8c3c")     # the garden hose
const ROPE_C := Color("e7dcc4")     # the clothesline
const TRUCK_C := Color("f2b822")    # the toy dump truck: yellow
const TRUCK_DK := Color("2a2b2e")
const TOAD := Color("d22f28")       # the toadstools: red, white spots
const SPOT := Color("f0e9d6")
## the shapes of a leaf (its stalk at 0, along y to 1 at its tip, across x) and of a petal
const IVY := [Vector2(0, 0), Vector2(-0.3, 0.12), Vector2(-0.5, 0.4), Vector2(-0.26, 0.5), Vector2(-0.2, 0.78), Vector2(0, 1.0), Vector2(0.2, 0.78), Vector2(0.26, 0.5), Vector2(0.5, 0.4), Vector2(0.3, 0.12)]
const OVAL := [Vector2(0, 0), Vector2(-0.2, 0.12), Vector2(-0.3, 0.4), Vector2(-0.24, 0.7), Vector2(0, 1.0), Vector2(0.24, 0.7), Vector2(0.3, 0.4), Vector2(0.2, 0.12)]
const ROUNDL := [Vector2(0, 0.08), Vector2(-0.25, 0.0), Vector2(-0.48, 0.2), Vector2(-0.52, 0.5), Vector2(-0.36, 0.82), Vector2(0, 0.96), Vector2(0.36, 0.82), Vector2(0.52, 0.5), Vector2(0.48, 0.2), Vector2(0.25, 0.0)]
const PETAL := [Vector2(0, 0), Vector2(-0.3, 0.3), Vector2(-0.34, 0.7), Vector2(-0.14, 0.96), Vector2(0.14, 0.96), Vector2(0.34, 0.7), Vector2(0.3, 0.3)]
const BLADE := [Vector2(0, 0), Vector2(-0.5, 0.1), Vector2(-0.3, 0.6), Vector2(0, 1.0), Vector2(0.3, 0.6), Vector2(0.5, 0.1)]

const WALL_TOP := 32.0              # the brick wall's top (its coping over it)
const FENCE_TOP := 28.0             # the fences' boards' top (their capping over it)
const EAVES := 46.0                 # the house: its eaves
const HOUSE_WIN := [[-60.0, -44.0], [-36.0, -20.0], [20.0, 36.0], [44.0, 60.0]]   # its windows: x from, to (their glass 14 to 35)
const BUTT := Vector3(-63.5, 0.0, 66.6)   # the water butt under the downpipe (ToyYard stands it in the way)
const BUTT_R := 2.4
const BUTT_H := 7.0

# ---------------- small things everything is made of ----------------
## (each kit keeps the turn it was last asked for with, RoomArt.k: all of them back to none, so that a kit kept in a variable
## draws where it should after a piece drawn turned, by beam() or by its own xf)
func _un() -> void:
	xf = Transform3D.IDENTITY
	for kit: RoomKit in kits.values():
		if not kit.ident: kit.set_xf(xf)
func beam(p0: Vector3, p1: Vector3, w: float, h: float, c: Color, m := "wood") -> void:
	super(p0, p1, w, h, c, m); _un()
## a number 0..1 from two, the same each time (each board, stone and leaf a shade of its own)
static func _h(a: float, b := 0.0) -> float: return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)
## a quad and a triangle with a colour at each corner (RoomKit's take one): n their normal
static func _q4(kit: RoomKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, ca: Color, cb: Color, cc: Color, cd: Color, ta := Vector2.ZERO, tb := Vector2.ZERO, tc := Vector2.ZERO, td := Vector2.ZERO) -> void:
	var o := kit._v(a, n, ca, ta); kit._v(b, n, cb, tb); kit._v(c, n, cc, tc); kit._v(d, n, cd, td)
	kit._tri(o, o + 1, o + 2); kit._tri(o, o + 2, o + 3)
static func _t3(kit: RoomKit, a: Vector3, b: Vector3, c: Vector3, n: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	var o := kit._v(a, n, ca, Vector2(a.x + a.y, a.z)); kit._v(b, n, cb, Vector2(b.x + b.y, b.z)); kit._v(c, n, cc, Vector2(c.x + c.y, c.z)); kit._tri(o, o + 1, o + 2)
## a flat outline (x, z) at height y, its face up (or down), its picture in metres as it lies
static func _flat(kit: RoomKit, poly: PackedVector2Array, y: float, col: Color, up := true) -> void:
	var ti := Geometry2D.triangulate_polygon(poly); var n := Vector3.UP if up else Vector3.DOWN
	for i in range(0, ti.size(), 3):
		var a := poly[ti[i]]; var b := poly[ti[i + 1]]; var c := poly[ti[i + 2]]
		kit.tri(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), n, col, a, b, c)
## a lumpy round mass (a bush, a tree's crown, a mound of leaves): an egg of radii r about c, its skin pushed in and out a
## little ('lump', sd: how), lighter on top and darker underneath ('under': its foot's share of the light it keeps from
## itself), its picture in metres
static func _blob(kit: RoomKit, c: Vector3, r: Vector3, col: Color, sd: float, n := 10, rings := 7, lump := 0.14, under := 0.55) -> void:
	var base := kit.vs.size()
	for j in rings + 1:
		var v := float(j) / rings; var ph := PI * v; var sp := sin(ph); var cp := cos(ph)
		for i in n + 1:
			var u := float(i) / n; var t := TAU * u
			var d := Vector3(cos(t) * sp, cp, sin(t) * sp)
			var bump := 1.0 + lump * sp * (sin(t * 3.0 + sd) * sin(ph * 2.0 + sd * 1.7) + 0.5 * sin(t * 5.0 - sd * 2.3) * cos(ph * 3.0 + sd))
			var nn := Vector3(d.x / r.x, d.y / r.y, d.z / r.z).normalized(); var s := lerpf(under, 1.0, 0.5 + 0.5 * d.y)
			kit._v(c + d * r * bump, nn, Color(col.r * s, col.g * s, col.b * s, col.a), Vector2(u * TAU * maxf(r.x, r.z), v * PI * r.y))
	for j in rings:
		for i in n:
			var a := base + j * (n + 1) + i; var b := a + 1; var cc := a + n + 1; var d2 := cc + 1
			if j != 0: kit._tri(a, cc, b)
			if j != rings - 1: kit._tri(b, cc, d2)
## a flat leaf or petal of 'shape' (an outline: its stalk at 0, along y to its tip, across x), s long, from 'at' along 'along',
## its face toward n, its edges raised by 'cup'; both its faces if 'two' (its back a little darker)
static func _leaf(kit: RoomKit, at: Vector3, along: Vector3, n: Vector3, s: float, col: Color, shape: Array, two := true, cup := 0.0, w := 1.0) -> void:
	var y := along.normalized(); var x := y.cross(n).normalized()
	if x.length_squared() < 0.5: x = y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.FORWARD).normalized()
	var nn := x.cross(y).normalized()
	if nn.dot(n) < 0.0: nn = -nn; x = -x
	var mid := at + y * s * 0.45; var c0 := col.darkened(0.14); var c1 := col.lightened(0.05); var m := shape.size()
	for i in m:
		var p0: Vector2 = shape[i]; var p1: Vector2 = shape[(i + 1) % m]
		var a := at + (x * p0.x * w + y * p0.y) * s + nn * cup * s * p0.x * p0.x * 4.0
		var b := at + (x * p1.x * w + y * p1.y) * s + nn * cup * s * p1.x * p1.x * 4.0
		_t3(kit, mid, a, b, nn, col, c0.lerp(c1, p0.y), c0.lerp(c1, p1.y))
		if two: _t3(kit, mid, b, a, -nn, col.darkened(0.12), c0.darkened(0.12).lerp(c1, p1.y * 0.6), c0.darkened(0.12).lerp(c1, p0.y * 0.6))
## a blade of grass from p, leaning out along d, h tall and w wide at its foot: two lengths of three sides (seen from every
## side), dark at its foot and light at its tip
static func _blade(kit: RoomKit, p: Vector3, d: Vector3, h: float, w: float, c0: Color, c1: Color) -> void:
	var side := d.cross(Vector3.UP); side = side.normalized() if side.length_squared() > 1e-4 else Vector3.RIGHT
	var fw := Vector3.UP.cross(side).normalized()
	var mid := p + Vector3.UP * h * 0.55 + d * h * 0.18; var tip := p + Vector3.UP * h * 0.9 + d * h * 0.55
	var B := [p + side * w * 0.5, p - side * w * 0.5, p + fw * w * 0.4]; var M := [mid + side * w * 0.3, mid - side * w * 0.3, mid + fw * w * 0.24]
	var cm := c0.lerp(c1, 0.55); var ax := (p + mid) * 0.5
	for k in 3:
		var a0: Vector3 = B[k]; var a1: Vector3 = B[(k + 1) % 3]; var m0: Vector3 = M[k]; var m1: Vector3 = M[(k + 1) % 3]
		var n := (a1 - a0).cross(m0 - a0); if n.dot((a0 + a1) * 0.5 - ax) < 0.0: n = -n
		n = (n.normalized() + Vector3.UP * 0.7).normalized()
		_q4(kit, a0, a1, m1, m0, n, c0, c0, cm, cm)
		_t3(kit, m0, m1, tip, n, cm, cm, c1)
## a tuft of grass at p (on whatever it stands on at p.y): 'count' blades r round, up to h tall, its greens a little each way
static func tuft(kit: RoomKit, p: Vector3, r: float, h: float, count: int, sd: float, dry := 0.0) -> void:
	for i in count:
		var a := TAU * _h(sd, i) ; var q := r * sqrt(_h(i, sd + 1.3)); var at := p + Vector3(cos(a) * q, 0.0, sin(a) * q)
		var lean := Vector3(cos(a), 0.0, sin(a)) * lerpf(0.2, 0.7, _h(i + 3.1, sd))
		var g := LEAF.lerp(LEAF_LT, _h(i, sd * 2.0)).lerp(Color("a79a54"), dry * _h(sd + i, 7.0))
		_blade(kit, at, lean, h * lerpf(0.55, 1.0, _h(i * 1.7, sd)), lerpf(0.1, 0.16, _h(i, sd + 9.0)), g.darkened(0.45), g.lightened(0.08))

# ---------------- round the yard ----------------
## the lawn, the brick wall to the north, the fences west and east, the house's back wall to the south, and what is seen
## over them (its shell: RoomArt.shell is the room's)
func yard_shell() -> void:
	if not live(): return
	_lawn(); _north_wall(); _fence(-HALF, 1.0); _fence(HALF, -1.0); _house(); _far(); region = "room"

## the lawn's colour at (x, z): mown in stripes 10 m wide (lighter and darker as the grass is laid one way and the other),
## drier patches, a little thinner by the walls and the house where it is in their shade and walked on
static func lawn_c(x: float, z: float) -> Color:
	var s := smoothstep(0.2, 0.8, 0.5 + 0.5 * sin((x + HALF) / 10.0 * PI))
	var v := lerpf(0.86, 1.0, s)
	var dry := clampf(0.5 * sin(x * 0.071 + z * 0.043 + 0.4) + 0.5 * sin(x * 0.023 - z * 0.061 + 1.7), 0.0, 1.0) * 0.4
	var edge := 1.0 - smoothstep(0.0, 6.0, minf(minf(HALF - absf(x), HALF - z), z + 50.0))
	var c := Color(v, v, v).lerp(Color(1.0, 0.95, 0.72) * v, dry).lerp(Color(0.86, 0.84, 0.7), edge * 0.5)
	return c
func _lawn() -> void:
	region = "floor"
	for r in [[-HALF, 20.0, HALF, HALF], [-30.0, -30.0, HALF, 20.0], [-HALF, -50.0, HALF, -30.0]]: _turf(r[0], r[1], r[2], r[3])
	# bare soil where the grass does not grow: under the bench, under the deck
	_bare(-HALF, -HALF, HALF, -50.0); _bare(-HALF, -30.0, -30.0, 20.0)
	# taller grass along the walls, round posts and stones
	var kt := k("leaf"); var sd := 0.0
	for i in 64:
		var z := -48.0 + 117.0 * _h(i, 1.0); sd += 1.0
		if z < -31.0 or z > 37.0: tuft(kt, Vector3(-HALF + 0.9 + 1.6 * _h(i, 2.0), 0.0, z), 1.1, lerpf(1.2, 2.4, _h(i, 3.0)), 9, sd, 0.3)   # (not under the deck, nor its stairs)
		if z < 5.0 or z > 23.0: tuft(kt, Vector3(HALF - 0.9 - 1.6 * _h(i, 4.0), 0.0, z), 1.1, lerpf(1.2, 2.4, _h(i, 5.0)), 9, sd + 0.5, 0.3)   # (nor in the vegetable bed's frame)
	for i in 40:
		var x := -66.0 + 132.0 * _h(i, 6.0)
		if absf(x) < 12.0 or x < -59.0: continue   # (by the door, swept; the water butt)
		tuft(kt, Vector3(x, 0.0, HALF - 1.2 - 1.2 * _h(i, 7.0)), 1.0, lerpf(1.0, 2.0, _h(i, 8.0)), 8, sd + i, 0.2)
func _turf(x0: float, z0: float, x1: float, z1: float) -> void:
	var st := 2.5; var nx := roundi((x1 - x0) / st); var nz := roundi((z1 - z0) / st); var rows := []; var uvs := []
	for j in nz + 1:
		var row := PackedVector3Array(); var ur := PackedVector2Array(); var z := z0 + (z1 - z0) * j / nz
		for i in nx + 1:
			var x := x0 + (x1 - x0) * i / nx; row.push_back(Vector3(x, 0.0, z)); ur.push_back(Vector2(x, z))
		rows.push_back(row); uvs.push_back(ur)
	k("grass").grid(rows, func(r: int, c: int) -> Color: return lawn_c(x0 + (x1 - x0) * c / nx, z0 + (z1 - z0) * r / nz), uvs)
## bare soil in the shade: darker toward the back, moss here and there
func _bare(x0: float, z0: float, x1: float, z1: float) -> void:
	var st := 5.0; var nx := roundi((x1 - x0) / st); var nz := roundi((z1 - z0) / st); var rows := []; var uvs := []
	for j in nz + 1:
		var row := PackedVector3Array(); var ur := PackedVector2Array(); var z := z0 + (z1 - z0) * j / nz
		for i in nx + 1:
			var x := x0 + (x1 - x0) * i / nx; row.push_back(Vector3(x, 0.0, z)); ur.push_back(Vector2(x, z))
		rows.push_back(row); uvs.push_back(ur)
	k("soil").grid(rows, func(r: int, c: int) -> Color:
		var x := x0 + (x1 - x0) * c / nx; var z := z0 + (z1 - z0) * r / nz; var m := clampf(sin(x * 0.19 + z * 0.13) * 0.8, 0.0, 1.0)
		return Color(0.92, 0.9, 0.86).lerp(Color(0.62, 0.78, 0.5), m * 0.45), uvs)

## the brick wall along the north: its face (damp toward its foot, streaked under its coping), a band of bricks proud of it,
## the stone coping, ivy, two hanging baskets on their brackets
func _north_wall() -> void:
	region = "walls"; var z := -HALF + 0.02
	var xs := []; for i in 15: xs.push_back(HALF - 140.0 * i / 14.0)   # (from east to west: its face looks south)
	var ys := [0.0, 0.8, 2.5, 6.0, 20.0, 27.0, 30.8]; var rows := []; var uvs := []
	for y: float in ys:
		var row := PackedVector3Array(); var ur := PackedVector2Array()
		for x: float in xs: row.push_back(Vector3(x, y, z)); ur.push_back(Vector2(x, -y))
		rows.push_back(row); uvs.push_back(ur)
	k("bricks").grid(rows, func(r: int, c: int) -> Color:
		var y: float = ys[r]; var x: float = xs[c]
		var v := (1.0 - 0.24 * (1.0 - smoothstep(0.0, 3.0, y))) * (1.0 - 0.1 * smoothstep(26.0, 30.8, y) * (0.5 + 0.5 * sin(x * 0.37))) * lerpf(0.92, 1.0, _h(x, y))
		return Color(v, v * 0.97, v * 0.95), uvs)
	var kb := k("bricks")
	kb.box(Vector3(-HALF, 30.8, z - 0.2), Vector3(HALF, 31.55, z + 0.2), Color(0.86, 0.8, 0.78), 0, 0.04, Vector2.ZERO, 1 | 2 | 32)
	kb.quad(Vector3(HALF, 31.55, z), Vector3(-HALF, 31.55, z), Vector3(-HALF, WALL_TOP, z), Vector3(HALF, WALL_TOP, z), Vector3.BACK, Color(0.95, 0.93, 0.9), Vector2(HALF, -31.55), Vector2(-HALF, -31.55), Vector2(-HALF, -WALL_TOP), Vector2(HALF, -WALL_TOP))
	var ks := k("stone"); var n := 25
	for i in n:   # the coping: stones along its top, their joints between them
		var x0 := -HALF - 0.5 + (2.0 * HALF + 1.0) * i / n + 0.04; var x1 := -HALF - 0.5 + (2.0 * HALF + 1.0) * (i + 1) / n - 0.04
		ks.box(Vector3(x0, WALL_TOP, z - 1.2), Vector3(x1, WALL_TOP + 1.15, z + 0.75), STONE_C.darkened(0.06 * _h(i, 3.0)), 0, 0.14)
	_ivy(-46.0, -24.0, 21.0, 31.0, 1.0); _ivy(41.0, 63.0, 21.0, 31.6, 2.0); _ivy(-8.0, 4.0, 24.0, 31.0, 3.0)
	_basket(Vector3(-17.0, 0.0, -HALF), 1.0); _basket(Vector3(14.0, 0.0, -HALF), 2.0)
## ivy up the wall from x0 to x1, y0 to y1: its leaves (the light new ones at its edges), its stems
func _ivy(x0: float, x1: float, y0: float, y1: float, sd: float) -> void:
	var kl := k("leaf"); var z := -HALF + 0.06; var w := x1 - x0; var h := y1 - y0; var cnt := int(w * h * 1.6)
	var greens := [Color("2c5527"), Color("355f2c"), Color("3f6b31"), Color("4a7838")]
	for i in cnt:
		var u := _h(i, sd); var v := _h(i + 0.5, sd * 1.3)
		var cx := x0 + w * u; var cy := y0 + h * v
		var dx := minf(u, 1.0 - u) * w; var dy := minf(v, 1.0 - v) * h
		if _h(i, sd + 4.0) > smoothstep(0.0, 3.5, minf(dx * 1.4, dy + 1.5)) + 0.25: continue   # (thinner toward its edges)
		var a := (_h(i, sd + 7.0) - 0.5) * 2.2; var along := Vector3(sin(a), cos(a), 0.0)
		var g: Color = greens[int(_h(i, sd + 2.0) * 4.0)]
		if smoothstep(0.0, 2.5, minf(dx, dy)) < 0.6 and _h(i, sd + 5.0) > 0.6: g = Color("6f9b45")
		_leaf(kl, Vector3(cx, cy, z + 0.12 * _h(i, sd + 6.0)), along, Vector3(_h(i, 3.0) - 0.5, 0.2, 1.6), lerpf(0.55, 0.95, _h(i, sd + 8.0)), g, IVY, false, 0.03)
	var kb := k("bark")
	for s in 5:   # its stems, wandering up
		var x := x0 + w * (s + 0.5) / 5.0; var path := PackedVector3Array()
		for j in 9: path.push_back(Vector3(x + 1.6 * sin(j * 1.3 + s + sd), y0 + h * j / 8.0 * 0.92, z + 0.05))
		kb.tube(path, 0.07, Color("5a4a3a"), 4)
## a hanging basket on its bracket: the bracket on the wall, its chains, the wire basket lined with moss, trailing petunias
## and ivy over its edge (high over the bench: none goes near it)
func _basket(at: Vector3, sd: float) -> void:
	var km := k("metal"); var iron := Color("2b2b2d"); var top := 30.0; var c := Vector3(at.x, 26.6, -HALF + 3.6)
	km.box(Vector3(at.x - 0.2, top - 1.6, -HALF), Vector3(at.x + 0.2, top + 0.4, -HALF + 0.2), iron, 0, 0.05)
	km.tube(PackedVector3Array([Vector3(at.x, top, -HALF + 0.1), Vector3(at.x, top, c.z + 0.2)]), 0.13, iron, 6)
	km.tube(PackedVector3Array([Vector3(at.x, top - 1.5, -HALF + 0.1), Vector3(at.x, top - 0.2, c.z - 1.0)]), 0.1, iron, 6)
	for i in 3:
		var a := TAU * i / 3.0 + 0.3; var e := c + Vector3(cos(a) * 1.9, 0.5, sin(a) * 1.9)
		km.tube(PackedVector3Array([Vector3(at.x, top - 0.1, c.z), e]), 0.04, Color("6d6a64"), 4)
	k("cloth").lathe(c + Vector3(0, -1.2, 0), PackedVector2Array([Vector2(0.0, -0.05), Vector2(0.9, 0.05), Vector2(1.6, 0.6), Vector2(1.95, 1.4), Vector2(2.0, 1.75)]), Color("5f5a3a"), 16)
	for j in 4: km.lathe(c + Vector3(0, -1.2 + j * 0.45, 0), PackedVector2Array([Vector2(1.0 + j * 0.3, 0.0), Vector2(1.02 + j * 0.3, 0.06)]), Color("3a3836"), 16)
	k("soil").disc(c + Vector3(0, 0.45, 0), 1.9, Color(0.9, 0.9, 0.9), 14)
	var kl := k("leaf"); var cols := [Color("8e3fa8"), Color("c2459a"), Color("f2f0ea")]
	for i in 22:   # trailing stems over its edge, petunias along them
		var a := TAU * i / 22.0 + _h(i, sd) * 0.3; var d := Vector3(cos(a), 0.0, sin(a))
		var p := c + d * 1.6 + Vector3(0, 0.4, 0); var drop := lerpf(1.0, 3.8, _h(i, sd + 1.0))
		var path := PackedVector3Array([p, p + d * 0.8 + Vector3(0, 0.1, 0), p + d * 1.1 + Vector3(0, -drop * 0.5, 0), p + d * 1.2 + Vector3(0, -drop, 0)])
		kl.tube(path, 0.05, LEAF_DK, 3)
		for j in 4:
			var q := path[mini(j, 3)].lerp(path[mini(j + 1, 3)], 0.5)
			_leaf(kl, q, d + Vector3(0, -0.4, 0), Vector3(0, 1, 0) + d * 0.3, 0.45, LEAF, OVAL, true, 0.02)
		var fc: Color = cols[i % 3]
		for j in 2:
			var f := path[1 + j] + Vector3(0, 0.1, 0)
			for pp in 5: _leaf(kl, f, Vector3(cos(TAU * pp / 5.0 + i), 0.35, sin(TAU * pp / 5.0 + i)), Vector3.UP + d * 0.5, 0.42, fc, PETAL, true, 0.04)
			kl.ball(f + Vector3(0, 0.08, 0), Vector3(0.1, 0.08, 0.1), Color("f0d04a"), 5, 3)
	_blob(kl, c + Vector3(0, 0.9, 0), Vector3(1.8, 0.9, 1.8), LEAF, sd, 10, 6, 0.2)
	for i in 14:
		var a := TAU * _h(i, sd + 3.0); var q := c + Vector3(cos(a) * 1.4 * _h(i, 2.0), 1.4 + 0.4 * _h(i, 5.0), sin(a) * 1.4 * _h(i, 2.0))
		for pp in 5: _leaf(kl, q, Vector3(cos(TAU * pp / 5.0 + a), 0.3, sin(TAU * pp / 5.0 + a)), Vector3.UP, 0.42, cols[(i + 1) % 3], PETAL, true, 0.04)

## a fence along x (s: the way its face looks, +1 the west fence's): close boards between posts, a concrete gravel board at
## their foot, a capping rail over them and a batten under it
func _fence(x: float, s: float) -> void:
	region = "walls"
	var kw := k("wood"); var n := 93; var bw := 2.0 * HALF / n; var t := 0.28
	var back := (2 if s > 0.0 else 1) | 8
	for i in n:
		var z0 := -HALF + i * bw + 0.04; var z1 := -HALF + (i + 1) * bw - 0.04; var hh := _h(i, s)
		var c := FENCE_C.darkened(0.1 * hh) if _h(i, s * 3.1) < 0.55 else FENCE_C.lightened(0.06 * hh)
		kw.box(Vector3(minf(x, x + s * t), 1.4, z0), Vector3(maxf(x, x + s * t), FENCE_TOP, z1), c, 1, 0.0, Vector2(hh * 8.0, 0.0), back)
	var X := x + s * t
	k("stone").box(Vector3(minf(x, x + s * 0.36), 0.0, -HALF), Vector3(maxf(x, x + s * 0.36), 1.45, HALF), CONCRETE, 2, 0.05, Vector2.ZERO, back)
	kw.box(Vector3(minf(X, X + s * 0.22), FENCE_TOP - 1.4, -HALF), Vector3(maxf(X, X + s * 0.22), FENCE_TOP - 0.9, HALF), FENCE_C.darkened(0.12), 2, 0.05)
	kw.box(Vector3(minf(x, x + s * 0.62), FENCE_TOP, -HALF), Vector3(maxf(x, x + s * 0.62), FENCE_TOP + 0.36, HALF), FENCE_C.darkened(0.05), 2, 0.08)
	for i in 9:   # its posts, proud of the boards, with their caps
		var pz := -HALF + 140.0 * (i + 0.5) / 9.0
		kw.box(Vector3(minf(x, x + s * 0.95), 0.0, pz - 0.6), Vector3(maxf(x, x + s * 0.95), FENCE_TOP + 0.8, pz + 0.6), FENCE_C.darkened(0.18), 1, 0.1)
		kw.cyl(Vector3(x + s * 0.47, FENCE_TOP + 0.8, pz), 0.95, 0.0, 0.7, FENCE_C.darkened(0.2), 4, false, false, false, PI / 4.0, PI / 4.0 + TAU)

## the house's back wall along the south: a brick plinth, lap siding, four windows with their flower boxes, the French doors
## under their canopy and a lantern by them, the eaves, the gutter, the downpipe into the water butt, the slate roof and its
## chimney
func _house() -> void:
	region = "walls"; var Z := HALF - 0.02; var D: Array = ToyYard.DOOR
	var kb := k("bricks"); var dx0: float = float(D[0]) - 1.3; var dx1: float = float(D[1]) + 1.3
	for s in [[-HALF - 2.0, dx0], [dx1, HALF + 2.0]]: kb.box(Vector3(s[0], 0.0, Z - 0.32), Vector3(s[1], 2.4, Z), Color(0.74, 0.7, 0.68), 0, 0.04, Vector2.ZERO, 8 | 16)
	# the lap siding: boards 2 m, each its foot proud of the one under it, cut round the windows and the door
	var cuts := [[dx0, dx1, 0.0, 34.4]]
	for w: Array in HOUSE_WIN: cuts.push_back([float(w[0]) - 1.1, float(w[1]) + 1.1, 12.4, 36.4])
	var ks := k("siding"); var y := 2.4
	while y < EAVES - 0.01:
		var y1 := minf(y + 2.0, EAVES); var spans := [[-HALF - 2.0, HALF + 2.0]]
		for c: Array in cuts:
			if c[2] < y1 - 0.01 and c[3] > y + 0.01:
				var nx := []
				for sp: Array in spans:
					if c[1] <= sp[0] or c[0] >= sp[1]: nx.push_back(sp); continue
					if c[0] > sp[0]: nx.push_back([sp[0], c[0]])
					if c[1] < sp[1]: nx.push_back([c[1], sp[1]])
				spans = nx
		for sp: Array in spans:
			var a: float = sp[0]; var b: float = sp[1]; var col := HOUSE_C.darkened(0.03 * _h(y))
			var n := Vector3(0.0, 0.1, -1.0).normalized()
			ks.quad(Vector3(a, y, Z - 0.22), Vector3(b, y, Z - 0.22), Vector3(b, y1, Z - 0.02), Vector3(a, y1, Z - 0.02), n, col, Vector2(a, 46.4 - y), Vector2(b, 46.4 - y), Vector2(b, 46.4 - y1), Vector2(a, 46.4 - y1))
			ks.quad(Vector3(a, y, Z - 0.22), Vector3(b, y, Z - 0.22), Vector3(b, y, Z), Vector3(a, y, Z), Vector3.DOWN, col.darkened(0.3))
		y = y1
	for w: Array in HOUSE_WIN: _house_window(w[0], w[1])
	_doors(D[0], D[1], D[2])
	# the eaves: the soffit, the fascia, the gutter along it, the downpipe down into the water butt
	var kp := k("paint")
	kp.box(Vector3(-HALF - 2.0, EAVES, Z - 3.4), Vector3(HALF + 2.0, EAVES + 0.25, Z), CREAM, 0, 0.0, Vector2.ZERO, 4)
	kp.box(Vector3(-HALF - 2.0, EAVES - 0.4, Z - 3.6), Vector3(HALF + 2.0, EAVES + 1.9, Z - 3.35), CREAM.darkened(0.04), 0, 0.05)
	var kg := k("plastic"); var gz := Z - 4.05; var gy := EAVES + 0.45
	var gp := PackedVector2Array()
	for i in 9: var a := PI * i / 8.0; gp.push_back(Vector2(-cos(a) * 0.5, -sin(a) * 0.5))
	kg.sweep(PackedVector3Array([Vector3(-HALF - 2.0, gy, gz), Vector3(HALF + 2.0, gy, gz)]), gp, Color("4a4d52"), Vector3.UP)
	kg.box(Vector3(-HALF - 2.0, gy - 0.05, gz - 0.55), Vector3(HALF + 2.0, gy + 0.05, gz + 0.55), Color("3d4045"), 0, 0.0, Vector2.ZERO, 4 | 8)
	var px := BUTT.x - 0.4; var pipe := PackedVector3Array([Vector3(px, gy - 0.3, gz), Vector3(px, gy - 1.6, gz), Vector3(px, gy - 3.0, Z - 0.5), Vector3(px, BUTT_H + 1.2, Z - 0.5), Vector3(px, BUTT_H + 0.4, BUTT.z + 0.6)])
	kg.tube(pipe, 0.34, Color("4a4d52"), 10)
	for yy in [12.0, 22.0, 32.0, 40.0]: kg.box(Vector3(px - 0.45, yy, Z - 0.9), Vector3(px + 0.45, yy + 0.35, Z), Color("3d4045"), 0, 0.04)
	water_butt(BUTT, BUTT_R, BUTT_H)
	_roof()

## a window in the house's wall, x0 to x1 (its glass 14 to 35): the reveal round it, the sash's frame and glazing bars, the glass
## (the room dim behind it, its curtains drawn back, the sky's light in its top), the casing round it, its sill, a flower box
## under it
func _house_window(x0: float, x1: float) -> void:
	var Z := HALF; var lo := 13.05; var hi := 35.8; var kp := k("satin"); var D := 0.9
	kp.box(Vector3(x0 - 0.05, lo, Z - 0.02), Vector3(x0, hi, Z + D), SASH.darkened(0.12)); kp.box(Vector3(x1, lo, Z - 0.02), Vector3(x1 + 0.05, hi, Z + D), SASH.darkened(0.12))
	kp.box(Vector3(x0, hi, Z - 0.02), Vector3(x1, hi + 0.05, Z + D), SASH.darkened(0.16))
	# the glass: dark, the curtains drawn back to either side, the sky's light along its top (along +x: it looks north)
	var kg := k("glass"); var gz := Z + 0.72; var cols := 8; var rows := []
	for j in 3:
		var yy: float = [lo, (lo + hi) * 0.5, hi][j]; var row := PackedVector3Array()
		for i in cols + 1: row.push_back(Vector3(x0 + (x1 - x0) * i / cols, yy, gz))
		rows.push_back(row)
	kg.grid(rows, func(r: int, c: int) -> Color:
		var e := absf(float(c) / cols - 0.5) * 2.0; var cur := smoothstep(0.62, 0.9, e)
		var base := Color("1f2a31").lerp(Color("4b6271"), [0.0, 0.25, 0.85][r])
		return base.lerp(Color("b9ab8c"), cur * 0.55))
	# the sash: its stiles and rails, the meeting rail and the middle stile, glazing bars in each quarter
	var fz0 := gz - 0.3; var fz1 := gz + 0.06; var st := 0.62; var xm := (x0 + x1) / 2.0; var ym := (lo + hi) / 2.0
	for b in [[x0, x0 + st], [x1 - st, x1], [xm - 0.3, xm + 0.3]]: kp.box(Vector3(b[0], lo, fz0), Vector3(b[1], hi, fz1), SASH, 1, 0.05)
	for b in [[lo, lo + 0.95], [hi - 0.75, hi], [ym - 0.3, ym + 0.3]]: kp.box(Vector3(x0, b[0], fz0), Vector3(x1, b[1], fz1), SASH, 0, 0.05)
	for qy in [(lo + 0.95 + ym - 0.3) / 2.0, (ym + 0.3 + hi - 0.75) / 2.0]:
		for qx in [(x0 + st + xm - 0.3) / 2.0, (xm + 0.3 + x1 - st) / 2.0]:
			var hy := (ym - 0.3 - lo - 0.95) / 2.0; var hx := (xm - 0.3 - x0 - st) / 2.0
			kp.box(Vector3(qx - 0.12, qy - hy, fz0 + 0.1), Vector3(qx + 0.12, qy + hy, gz + 0.02), SASH, 1, 0.03)
			kp.box(Vector3(qx - hx, qy - 0.12, fz0 + 0.1), Vector3(qx + hx, qy + 0.12, gz + 0.02), SASH, 0, 0.03)
	# the casing round it on the wall, its drip cap, the sill under it
	var kc := k("paint")
	kc.box(Vector3(x0 - 1.1, lo - 0.05, Z - 0.3), Vector3(x0, hi + 0.6, Z), CREAM, 1, 0.06); kc.box(Vector3(x1, lo - 0.05, Z - 0.3), Vector3(x1 + 1.1, hi + 0.6, Z), CREAM, 1, 0.06)
	kc.box(Vector3(x0 - 1.1, hi, Z - 0.3), Vector3(x1 + 1.1, hi + 0.6, Z), CREAM, 0, 0.06); kc.box(Vector3(x0 - 1.4, hi + 0.6, Z - 0.5), Vector3(x1 + 1.4, hi + 0.9, Z), CREAM, 0, 0.05)
	kc.box(Vector3(x0 - 1.4, 12.4, Z - 1.2), Vector3(x1 + 1.4, lo, Z + D), CREAM.darkened(0.03), 0, 0.12)
	_flower_box(x0 - 0.6, x1 + 0.6, 12.4, _h(x0))
## a flower box under a sill, x0 to x1, its top at 'top': painted boards on two brackets, geraniums and trailing ivy in it
func _flower_box(x0: float, x1: float, top: float, sd: float) -> void:
	var Z := HALF; var kp := k("paint"); var c := SHED_C.darkened(0.12); var z0 := Z - 2.6; var y0 := top - 2.8
	kp.box(Vector3(x0, y0, z0), Vector3(x1, top - 0.25, Z - 0.3), c, 0, 0.1)
	for xx in [x0 + 1.5, x1 - 1.5]: kp.box(Vector3(xx - 0.25, y0 - 1.6, Z - 1.6), Vector3(xx + 0.25, y0, Z), Color("2b2b2d"), 0, 0.05)
	k("soil").box(Vector3(x0 + 0.25, top - 0.55, z0 + 0.25), Vector3(x1 - 0.25, top - 0.4, Z - 0.55), Color(0.85, 0.85, 0.85))
	var kl := k("leaf"); var n := int((x1 - x0) / 2.2)
	for i in n:
		var p := Vector3(lerpf(x0 + 1.2, x1 - 1.2, (i + 0.5) / n), top - 0.4, Z - 1.5)
		_blob(kl, p + Vector3(0, 0.6, 0), Vector3(1.2, 0.75, 0.9), LEAF.darkened(0.05), sd + i, 9, 5, 0.25)
		for j in 3:   # (geranium heads over the leaves)
			var hc := p + Vector3((j - 1) * 0.7, 1.6 + 0.3 * _h(i, j), (_h(j, i) - 0.5) * 0.6)
			kl.tube(PackedVector3Array([p + Vector3((j - 1) * 0.3, 0.6, 0), hc]), 0.05, LEAF_DK, 3)
			for q in 7: kl.ball(hc + Vector3(cos(q * 2.4) * 0.28, 0.1 * sin(q * 1.7), sin(q * 2.4) * 0.28), Vector3(0.2, 0.16, 0.2), Color("d8323a") if (i + j) % 3 else Color("e86a8a"), 6, 4)
		if i % 2 == 0:   # (ivy trailing over its front)
			var path := PackedVector3Array([p + Vector3(0.4, 0.2, -1.1), p + Vector3(0.6, -0.4, -1.5), p + Vector3(0.5, -2.2, -1.5), p + Vector3(0.7, -3.6, -1.4)])
			kl.tube(path, 0.04, LEAF_DK, 3)
			for j in 4: _leaf(kl, path[1].lerp(path[3], j / 3.0), Vector3(0.3, -1, -0.2), Vector3(0, 0, -1), 0.55, LEAF_DK.lightened(0.1), IVY, true, 0.02)

## the French doors, x0 to x1, up to 'head': two glazed doors in their frame, the threshold, the casing round them, their
## handles; a canopy over them on two brackets, a lantern beside them
func _doors(x0: float, x1: float, head: float) -> void:
	var Z := HALF; var kp := k("satin"); var y0: float = ToyYard.STOOP[4]; var xm := (x0 + x1) / 2.0
	kp.box(Vector3(x0 - 0.05, y0, Z - 0.02), Vector3(x0, head, Z + 1.0), SASH.darkened(0.1)); kp.box(Vector3(x1, y0, Z - 0.02), Vector3(x1 + 0.05, head, Z + 1.0), SASH.darkened(0.1))
	kp.box(Vector3(x0, head - 0.05, Z - 0.02), Vector3(x1, head, Z + 1.0), SASH.darkened(0.14))
	k("stone").box(Vector3(x0 - 0.4, y0, Z - 0.6), Vector3(x1 + 0.4, y0 + 0.3, Z + 1.0), STONE_C.darkened(0.08), 0, 0.08)
	var gz := Z + 0.6; var kg := k("glass")
	for leaf in [[x0, xm], [xm, x1]]:
		var a: float = leaf[0]; var b: float = leaf[1]; var st := 0.9
		kp.box(Vector3(a, y0 + 0.3, gz - 0.3), Vector3(a + st, head, gz + 0.1), SASH, 1, 0.06); kp.box(Vector3(b - st, y0 + 0.3, gz - 0.3), Vector3(b, head, gz + 0.1), SASH, 1, 0.06)
		kp.box(Vector3(a + st, head - st, gz - 0.3), Vector3(b - st, head, gz + 0.1), SASH, 0, 0.06)
		kp.box(Vector3(a + st, y0 + 0.3, gz - 0.3), Vector3(b - st, y0 + 5.5, gz + 0.1), SASH, 0, 0.06)
		kp.box(Vector3(a + st + 0.5, y0 + 1.0, gz - 0.42), Vector3(b - st - 0.5, y0 + 4.8, gz - 0.3), SASH.darkened(0.04), 0, 0.12)
		var gy0 := y0 + 5.5; var gy1 := head - st; var rows := []
		for yy in [gy0, (gy0 + gy1) * 0.5, gy1]: rows.push_back(PackedVector3Array([Vector3(a + st, yy, gz), Vector3(b - st, yy, gz)]))   # (along +x: its face looks north)
		kg.grid(rows, func(r: int, _c: int) -> Color: return Color("1d272e").lerp(Color("4b6271"), [0.0, 0.25, 0.85][r]))
		for j in range(1, 4):
			var yy := lerpf(gy0, gy1, j / 4.0); kp.box(Vector3(a + st, yy - 0.12, gz - 0.2), Vector3(b - st, yy + 0.12, gz + 0.02), SASH, 0, 0.03)
		kp.box(Vector3((a + b) / 2.0 - 0.12, gy0, gz - 0.2), Vector3((a + b) / 2.0 + 0.12, gy1, gz + 0.02), SASH, 1, 0.03)
	for s in [-1.0, 1.0]:   # their handles, either side of where they meet
		var hp := Vector3(xm + s * 1.4, 16.5, gz - 0.35)
		k("brass").box(hp + Vector3(-0.2, -0.7, -0.08), hp + Vector3(0.2, 0.7, 0.0), RoomArt.BRASS, 0, 0.05)
		k("brass").tube(PackedVector3Array([hp + Vector3(0, 0.3, -0.05), hp + Vector3(0, 0.3, -0.45), hp + Vector3(-s * 1.1, 0.3, -0.45)]), 0.12, RoomArt.BRASS, 6, true)
	var kc := k("paint")
	kc.box(Vector3(x0 - 1.3, 0.0, Z - 0.3), Vector3(x0, head + 1.4, Z), CREAM, 1, 0.06); kc.box(Vector3(x1, 0.0, Z - 0.3), Vector3(x1 + 1.3, head + 1.4, Z), CREAM, 1, 0.06)
	kc.box(Vector3(x0 - 1.3, head, Z - 0.3), Vector3(x1 + 1.3, head + 1.4, Z), CREAM, 0, 0.06)
	# the canopy: a little roof of felt on two timber brackets
	var cy := head + 2.0; var cz := Z - 5.2; var tilt := 1.4
	var kf := k("felt"); var a0 := Vector3(x0 - 3.0, cy + tilt, Z); var a1 := Vector3(x1 + 3.0, cy + tilt, Z); var b0 := Vector3(x0 - 3.0, cy, cz); var b1 := Vector3(x1 + 3.0, cy, cz)
	var up := (a1 - a0).cross(b0 - a0).normalized(); if up.y < 0.0: up = -up
	kf.quad(a0, a1, b1, b0, up, Color(0.8, 0.8, 0.82), Vector2(a0.x, 0), Vector2(a1.x, 0), Vector2(b1.x, 5.4), Vector2(b0.x, 5.4))
	var kw := k("wood")
	kw.box(Vector3(x0 - 3.2, cy - 0.6, cz - 0.2), Vector3(x1 + 3.2, cy + 0.05, cz + 0.2), CREAM, 0, 0.05)
	kw.quad(Vector3(x0 - 3.0, cy - 0.02, cz), Vector3(x1 + 3.0, cy - 0.02, cz), Vector3(x1 + 3.0, cy + tilt - 0.02, Z), Vector3(x0 - 3.0, cy + tilt - 0.02, Z), -up, CREAM.darkened(0.12))
	for xx in [x0 - 2.0, x1 + 2.0]:
		kw.box(Vector3(xx - 0.3, cy - 5.0, Z - 0.6), Vector3(xx + 0.3, cy, Z), CREAM, 1, 0.06)
		kw.tube(PackedVector3Array([Vector3(xx, cy - 4.4, Z - 0.4), Vector3(xx, cy - 0.3, cz + 0.6)]), 0.28, CREAM, 6)
	# the lantern beside them
	var lp := Vector3(x1 + 3.6, 24.0, Z); var km := k("metal"); var iron := Color("26272a")
	km.box(lp + Vector3(-0.6, -0.8, -0.2), lp + Vector3(0.6, 0.8, 0.0), iron, 0, 0.05)
	km.tube(PackedVector3Array([lp + Vector3(0, 0.3, -0.1), lp + Vector3(0, 0.3, -1.2)]), 0.12, iron, 6)
	var lc := lp + Vector3(0, -0.6, -1.6)
	km.cyl(lc + Vector3(0, 2.2, 0), 0.9, 0.2, 0.7, iron, 4, true, false, false, PI / 4.0, PI / 4.0 + TAU)
	k("glass").cyl(lc, 0.62, 0.72, 2.2, Color("d9d0b0"), 4, false, false, false, PI / 4.0, PI / 4.0 + TAU)
	km.cyl(lc + Vector3(0, -0.3, 0), 0.5, 0.7, 0.3, iron, 4, true, true, false, PI / 4.0, PI / 4.0 + TAU)
	for q in 4:
		var a := PI / 4.0 + TAU * q / 4.0; km.box(lc + Vector3(cos(a) * 0.7 - 0.06, 0.0, sin(a) * 0.7 - 0.06), lc + Vector3(cos(a) * 0.7 + 0.06, 2.2, sin(a) * 0.7 + 0.06), iron)

## the water butt under the downpipe: a green barrel with its hoops, its lid, the tap at its foot
func water_butt(at: Vector3, r: float, h: float) -> void:
	var kp := k("plastic"); var c := Color("3d5e3a")
	var prof := PackedVector2Array([Vector2(r * 0.86, 0.0), Vector2(r * 0.92, 0.3)])
	for i in 7:
		var y := 0.6 + (h - 1.2) * i / 6.0; prof.push_back(Vector2(r * (0.95 + 0.03 * sin(PI * i / 6.0)), y)); prof.push_back(Vector2(r * (0.99 + 0.03 * sin(PI * i / 6.0)), y + 0.15)); prof.push_back(Vector2(r * (0.95 + 0.03 * sin(PI * i / 6.0)), y + 0.3))
	prof.push_back(Vector2(r * 0.96, h - 0.2)); prof.push_back(Vector2(r * 0.9, h))
	kp.lathe(at, prof, c, 24)
	kp.lathe(at + Vector3(0, h, 0), PackedVector2Array([Vector2(r * 0.98, -0.1), Vector2(r, 0.1), Vector2(r * 0.7, 0.3), Vector2(0.0, 0.36)]), c.darkened(0.15), 24)
	var tp := at + Vector3(0.0, 1.4, -r * 0.92)
	kp.cyl(tp + Vector3(0, -0.1, 0), 0.25, 0.25, 0.4, Color("2a2b2d"), 8)
	k("brass").tube(PackedVector3Array([tp, tp + Vector3(0, 0, -0.7), tp + Vector3(0, -0.4, -0.8)]), 0.16, RoomArt.BRASS, 6, true)

## the roof over the eaves: rows of slates rising south, each row's foot lying on the one under it, the ridge, and the chimney
## stack with its pots
func _roof() -> void:
	var Z := HALF - 3.6; var y0 := EAVES + 1.8; var ang := deg_to_rad(36.0); var step := 1.5; var L := 2.3; var t := 0.2
	var b0 := t * L / step; var dl := atan(b0 / L)   # (how high a row's foot stands off the roof, and its tilt)
	var up := Vector3(0.0, cos(ang), -sin(ang)); var along := Vector3(0.0, sin(ang), cos(ang)); var rows := 34
	for i in rows:
		var o := Vector3(0.0, y0, Z) + along * (i * step) + up * b0
		xf = Transform3D(Basis(Vector3.RIGHT, -(ang - dl)), o)
		var c := Color("5a5e66").darkened(0.12 * _h(i, 2.0)).lerp(Color("6e6a5c"), 0.25 * _h(i, 5.0))
		k("stone").box(Vector3(-HALF - 3.0, 0.0, 0.0), Vector3(HALF + 3.0, t, L), c, 0, 0.05, Vector2(_h(i) * 6.0, 0.0), 32 | 8)
	_un()
	var top := Vector3(0.0, y0, Z) + along * (rows * step)
	k("stone").tube(PackedVector3Array([top + Vector3(-HALF - 3.0, 0.35, 0.0), top + Vector3(HALF + 3.0, 0.35, 0.0)]), 0.75, Color("4e5259"), 8)
	var cx := 34.0; var cz := HALF + 24.0; var ry := y0 + (cz - Z) * tan(ang)
	var kb := k("bricks")
	kb.box(Vector3(cx - 4.0, ry - 8.0, cz - 4.0), Vector3(cx + 4.0, ry + 14.0, cz + 4.0), Color(0.82, 0.76, 0.72), 1, 0.05)
	k("stone").box(Vector3(cx - 4.6, ry + 14.0, cz - 4.6), Vector3(cx + 4.6, ry + 15.2, cz + 4.6), STONE_C.darkened(0.15), 0, 0.12)
	for px in [cx - 1.9, cx + 1.9]: k("terracotta").lathe(Vector3(px, ry + 15.2, cz), PackedVector2Array([Vector2(1.2, 0.0), Vector2(1.0, 0.5), Vector2(0.95, 3.2), Vector2(1.15, 3.6), Vector2(0.8, 3.7)]), Color(0.9, 0.82, 0.78), 12)

# ---------------- past the walls ----------------
## trees over the wall and the fences, a neighbour's roof over the west fence, a hedge over the east one: the "far_"
## materials (no light of the yard's: RoomArt.mat), lighter and bluer the further they stand, casting no shadow (region "far")
const FAR_TREES := [
	# [x, z, its trunk's height, its crown's radius, its green, how it is made]
	[-140.0, -118.0, 30.0, 30.0, 0, 1.0], [-80.0, -135.0, 34.0, 34.0, 1, 2.0], [-26.0, -112.0, 26.0, 24.0, 2, 3.0], [24.0, -128.0, 30.0, 30.0, 0, 4.0],
	[78.0, -110.0, 28.0, 26.0, 1, 5.0], [140.0, -132.0, 34.0, 34.0, 2, 6.0], [-170.0, -40.0, 30.0, 30.0, 1, 7.0], [-150.0, 60.0, 26.0, 26.0, 0, 8.0],
	[130.0, -40.0, 32.0, 30.0, 0, 9.0], [150.0, 40.0, 28.0, 28.0, 2, 10.0], [120.0, 110.0, 26.0, 26.0, 1, 11.0], [-110.0, 120.0, 28.0, 26.0, 2, 12.0],
]
const FAR_GREENS := [Color("4c7838"), Color("3e6a33"), Color("5b8441")]
const HAZE := Color("a9bccd")
func _far() -> void:
	region = "far"
	for t: Array in FAR_TREES: _tree(Vector3(t[0], 0.0, t[1]), t[2], t[3], FAR_GREENS[t[4]], t[5])
	_neighbour(); _hedge()
## a tree past the walls: its trunk and boughs (bark), its crown of lumps of leaves
func _tree(at: Vector3, trunk: float, r: float, g: Color, sd: float) -> void:
	var far := clampf((Vector2(at.x, at.z).length() - 90.0) / 100.0, 0.0, 1.0)
	var col := g.lerp(HAZE, 0.18 + 0.22 * far); var bark := BARK_C.lerp(HAZE, 0.2 + 0.2 * far)
	var kb := k("far_bark")
	kb.lathe(at, PackedVector2Array([Vector2(3.4, -2.0), Vector2(2.6, 1.5), Vector2(2.0, 6.0), Vector2(1.6, trunk), Vector2(0.6, trunk + 10.0)]), bark, 10)
	for b in 4:
		var a := sd * 1.7 + TAU * b / 4.0; var d := Vector3(cos(a), 0.0, sin(a))
		kb.tube(PackedVector3Array([at + Vector3(0, trunk * 0.7, 0), at + d * r * 0.3 + Vector3(0, trunk + r * 0.2, 0), at + d * r * 0.55 + Vector3(0, trunk + r * 0.55, 0)]), PackedFloat32Array([1.2, 0.8, 0.35]), bark, 6)
	var kf := k("far_foliage"); var cc := at + Vector3(0, trunk + r * 0.62, 0)
	for i in 11:
		var a := TAU * _h(i, sd); var q := sqrt(_h(i + 2.0, sd)); var off := Vector3(cos(a) * r * 0.6 * q, (_h(i, sd + 3.0) - 0.35) * r * 0.7, sin(a) * r * 0.6 * q)
		var rr := r * lerpf(0.38, 0.55, _h(i, sd + 5.0))
		_blob(kf, cc + off, Vector3(rr, rr * 0.85, rr), col.darkened(0.08 * _h(i, sd + 6.0)), sd + i, 10, 7, 0.16, 0.5)
## the neighbour's house over the west fence: its cream walls, its roof of red tiles, the ridge, a chimney
func _neighbour() -> void:
	var x0 := -175.0; var x1 := -118.0; var z0 := -36.0; var z1 := 36.0; var wy := 44.0; var ry := 80.0; var xm := (x0 + x1) / 2.0
	var wall := Color("cfc3aa").lerp(HAZE, 0.3); var tile := Color("a0563e").lerp(HAZE, 0.25)
	var kp := k("far_paint")
	kp.box(Vector3(x0, 0.0, z0), Vector3(x1, wy, z1), wall, 0, 0.0, Vector2.ZERO, 8)
	for s in [-1.0, 1.0]:   # its gable ends
		var z := z0 if s < 0.0 else z1
		kp.tri(Vector3(x0, wy, z), Vector3(x1, wy, z), Vector3(xm, ry, z), Vector3(0, 0, s), wall)
	var kt := k("far_terracotta")
	for e in [[x1 + 2.0, xm], [x0 - 2.0, xm]]:
		var a := Vector3(e[0], wy - 1.4, z0 - 2.0); var b := Vector3(e[0], wy - 1.4, z1 + 2.0); var c := Vector3(e[1], ry + 0.6, z1 + 2.0); var d := Vector3(e[1], ry + 0.6, z0 - 2.0)
		var n := (b - a).cross(d - a).normalized(); if n.y < 0.0: n = -n
		var rows := 22
		for i in rows:   # (rows of tiles, each a little proud of the one over it)
			var f0 := float(i) / rows; var f1 := float(i + 1) / rows
			var p0 := a.lerp(d, f0); var p1 := b.lerp(c, f0); var p2 := b.lerp(c, f1); var p3 := a.lerp(d, f1)
			var tc := tile.darkened(0.1 * _h(i, e[0]))
			kt.quad(p0 + n * 0.3, p1 + n * 0.3, p2, p3, n, tc, Vector2(p0.z, 0), Vector2(p1.z, 0), Vector2(p2.z, 2.4), Vector2(p3.z, 2.4))
			kt.quad(p0, p1, p1 + n * 0.3, p0 + n * 0.3, (a - d).normalized(), tc.darkened(0.3))
	kt.tube(PackedVector3Array([Vector3(xm, ry + 0.6, z0 - 2.0), Vector3(xm, ry + 0.6, z1 + 2.0)]), 1.0, tile.darkened(0.1), 8)
	k("far_bricks").box(Vector3(xm + 6.0, ry - 10.0, z1 - 16.0), Vector3(xm + 12.0, ry + 12.0, z1 - 10.0), Color(0.85, 0.8, 0.78).lerp(HAZE, 0.25), 1)
## the hedge over the east fence: dark conifers clipped into a wall, lumps of it along its top and face
func _hedge() -> void:
	var kf := k("far_foliage"); var g := Color("355a33").lerp(HAZE, 0.15)
	for i in 30:
		var z := -95.0 + 190.0 * i / 29.0; var h := 44.0 + 6.0 * sin(i * 0.9) + 3.0 * _h(i, 2.0)
		_blob(kf, Vector3(92.0 + 4.0 * _h(i, 1.0), h * 0.5, z), Vector3(9.0, h * 0.5 + 2.0, 6.5), g.darkened(0.06 * _h(i, 3.0)), i * 1.3, 10, 7, 0.1, 0.6)

# ---------------- the sky and the water ----------------
## the yard's sky (over the dome, World): a summer blue, paler down to its haze, round the sun a glow, fair-weather clouds
## drifting slowly (a few octaves of value noise on a plane over the yard), the hills far off where it meets the ground. Its
## brightest (the clouds' tops) is kept under what the glare rule allows (aim.tscn: the room's 0.92 is near white)
const SKY := """shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, shadows_disabled;
#else
render_mode unshaded, fog_disabled, cull_front, shadows_disabled;
#endif
uniform vec3 zenith = vec3(0.13, 0.27, 0.56);
uniform vec3 horizon = vec3(0.42, 0.53, 0.66);
uniform vec3 sun_dir = vec3(0.39, 0.89, 0.24);
uniform vec3 sun_glow = vec3(0.22, 0.19, 0.13);
uniform vec3 cloud_lit = vec3(0.62, 0.62, 0.6);
uniform vec3 cloud_shade = vec3(0.36, 0.41, 0.5);
uniform vec3 hills = vec3(0.24, 0.31, 0.32);
varying vec3 dir;
//ALBEDO
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float a = 0.5; float s = 0.0;
	for (int i = 0; i < 5; i++) { s += a * vnoise(p); p = p * 2.03 + vec2(17.1, 9.2); a *= 0.5; }
	return s;
}
void vertex() { dir = VERTEX; }
void fragment() {
	vec3 d = normalize(dir);
	float h = d.y;
	vec3 c = mix(horizon, zenith, pow(smoothstep(-0.02, 0.8, h), 0.75));
	float s = max(dot(d, normalize(sun_dir)), 0.0);
	c += sun_glow * (pow(s, 5.0) * 0.6 + pow(s, 40.0) * 0.6);
	if (h > 0.0) {
		vec2 uv = d.xz / (h + 0.1) * 0.85 + vec2(TIME * 0.004, TIME * 0.0015);
		float n = fbm(uv);
		float cov = smoothstep(0.5, 0.74, n) * smoothstep(0.02, 0.22, h);
		float lit = clamp(smoothstep(0.3, 0.85, fbm(uv * 1.9 + vec2(4.1, 1.7))) + (s - 0.6) * 0.5, 0.0, 1.0);
		c = mix(c, mix(cloud_shade, cloud_lit, lit), cov * 0.9);
	}
	vec2 ring = normalize(d.xz + vec2(1e-5));
	float ridge = 0.015 + 0.03 * fbm(ring * 2.2 + vec2(1.3)) + 0.012 * fbm(ring * 13.0 + vec2(7.1));
	c = mix(c, hills, (1.0 - smoothstep(ridge - 0.004, ridge, h)) * 0.85);
	ALBEDO = albedo_of(c);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALPHA = 1.0;
#endif
}
"""
static var _sky: ShaderMaterial
static func sky() -> ShaderMaterial:
	if _sky != null: return _sky
	var sh := Shader.new(); sh.code = SKY.replace("//ALBEDO", Gfx.ALBEDO_GLSL)
	_sky = ShaderMaterial.new(); _sky.shader = sh; _sky.render_priority = Gfx.PRIO_SKY
	var off: Array = World.STAGE_STYLE[Store.ST_TOY_YARD].sunOff
	_sky.set_shader_parameter("sun_dir", Vector3(off[0], off[1], off[2]).normalized())
	return _sky
## the water's light runs: the pool's and the bowls' ripples drift, the falls run down (each frame, ToyYard.update)
static func flow(t: float) -> void:
	(mat("water") as StandardMaterial3D).uv1_offset = Vector3(t * 0.021, t * 0.013, 0.0)
	(mat("fall") as StandardMaterial3D).uv1_offset = Vector3(0.0, -t * 0.9, 0.0)

# ---------------- north: the potting bench ----------------
## the potting bench along the wall, x0..x1 and z0..z1: its top of cedar boards (in three lengths, butted over the legs) on
## bearers, its apron along the front, its legs before and behind, braced up under the top (none low down: the way under it
## is kept clear, as its colliders keep it)
func bench(x0: float, z0: float, x1: float, z1: float, slab_y: float, top: float, legs: Array) -> void:
	if not live(): return
	var kw := k("wood"); var nb := 8; var bw := (z1 - z0) / nb; var cuts := [x0, -23.0, 23.0, x1]
	for j in 3:
		for i in nb:
			var za := z0 + i * bw + 0.07; var zb := z0 + (i + 1) * bw - 0.07; var hh := _h(i, j + 1.0)
			var c := CEDAR.darkened(0.1 * hh).lerp(CEDAR_DK, 0.18 * _h(j + 2.0, i))
			kw.box(Vector3(float(cuts[j]) + 0.03, slab_y + 0.35, za), Vector3(float(cuts[j + 1]) - 0.03, top, zb), c, 0, 0.1, Vector2(hh * 9.0, hh * 3.0))
	for x: float in legs:   # (a bearer across over each pair of legs)
		var xa := clampf(x - 0.8, x0, x1 - 1.6)
		kw.box(Vector3(xa + 0.1, slab_y - 0.9, z0 + 0.05), Vector3(xa + 1.5, slab_y + 0.35, z1 - 0.05), CEDAR_DK, 2, 0.08)
		for zz in [z1 - 1.6, z0]:   # its legs
			kw.box(Vector3(xa + 0.05, 0.0, zz + 0.05), Vector3(xa + 1.55, slab_y + 0.35, zz + 1.55), CEDAR_DK.lerp(CEDAR, 0.3 * _h(x, zz)), 1, 0.12)
		for sx in [-1.0, 1.0]:   # braces from the front legs up to the apron
			var lx: float = xa + 0.8 + sx * 0.75; var ex: float = lx + sx * 3.6
			if ex < x0 + 0.5 or ex > x1 - 0.5: continue
			beam(Vector3(lx, slab_y - 4.6, z1 - 0.8), Vector3(ex, slab_y - 1.1, z1 - 0.8), 0.5, 0.8, CEDAR_DK)
	kw.box(Vector3(x0, slab_y - 1.6, z1 - 0.7), Vector3(x1, slab_y + 0.35, z1), CEDAR.darkened(0.12), 0, 0.1)
	kw.box(Vector3(x0, slab_y - 1.6, z0), Vector3(x1, slab_y + 0.35, z0 + 0.6), CEDAR_DK.darkened(0.1), 0, 0.06, Vector2.ZERO, 32)
	# under it, against the wall: shade and old soil spilt on the ground
	region = "floor"
	for i in 14:
		var c := Vector3(x0 + (x1 - x0) * (i + 0.5) / 14.0 + (_h(i, 4.0) - 0.5) * 6.0, 0.02, z0 + 2.0 + 9.0 * _h(i, 5.0))
		var poly := PackedVector2Array()
		for q in 9: var a := TAU * q / 9.0; var rr := lerpf(1.2, 2.6, _h(i * 9.0 + q, 6.0)); poly.push_back(Vector2(c.x + cos(a) * rr, c.z + sin(a) * rr * 0.7))
		_flat(k("soil"), poly, 0.03 + 0.002 * i, Color(0.62, 0.6, 0.56))
	region = "north"

## a sack lying under the bench, lo..hi: plump, its corners pinched, its print on its front (what is in it); i: which
const SACKS := [[Color("38452c"), Color("d8c07a"), Color("6f8f3a"), "plastic"], [Color("6e4c31"), Color("e2d2aa"), Color("b4582e"), "plastic"], [Color("b39a6c"), Color("efe3c6"), Color("a8433b"), "cloth"]]
func sack(lo: Vector3, hi: Vector3, i: int) -> void:
	if not live(): return
	var s: Array = SACKS[i % SACKS.size()]; var body: Color = s[0]; var label: Color = s[1]; var mark: Color = s[2]
	var c := (lo + hi) * 0.5; var h := (hi - lo) * 0.5
	_puff(k(s[3]), lo, hi, func(p: Vector3) -> Color:
		var u := (p.x - c.x) / h.x; var w := (p.z - c.z) / h.z; var v := (p.y - lo.y) / (hi.y - lo.y)
		if w > 0.35 and absf(u) < 0.5 and v > 0.22 and v < 0.86:
			if absf(u) < 0.16 and v > 0.4 and v < 0.72: return mark
			return label
		if absf(u) > 0.86: return body.darkened(0.18)   # (its sealed ends, crimped)
		return body, 0.42, 0.55, 0.3, 12)
## a cushion's shape (RoomKit.cushion) with a colour at each corner from where it is (colf: a place -> a colour)
static func _puff(kit: RoomKit, lo: Vector3, hi: Vector3, colf: Callable, edge := 0.3, top := 0.6, pinch := 0.25, n := 8) -> void:
	var c := (lo + hi) * 0.5; var h := (hi - lo) * 0.5; var segs := n * 4; var rows := []; var cols := []
	for j in n + 1:
		var ph := PI * (1.0 - float(j) / n); var sp := sin(ph); var cp := cos(ph)
		var ry := signf(cp) * pow(absf(cp), top); var rr := pow(sp, top); var row := PackedVector3Array(); var cr := []
		for i in segs + 1:
			var t := TAU * i / segs; var ct := cos(t); var st := sin(t)
			var x := signf(ct) * pow(absf(ct), edge) * rr; var z := signf(st) * pow(absf(st), edge) * rr
			var p := Vector3(c.x + x * h.x, maxf(c.y + ry * (1.0 - pinch * x * x * z * z) * h.y, lo.y), c.z + z * h.z)
			row.push_back(p); cr.push_back(colf.call(p))
		rows.push_back(row); cols.push_back(cr)
	var uvs := []
	for j in n + 1:
		var ur := PackedVector2Array()
		for i in segs + 1: var p: Vector3 = (rows[j] as PackedVector3Array)[i]; ur.push_back(Vector2(p.x, p.z + (p.y - lo.y) * 0.6))
		uvs.push_back(ur)
	kit.grid(rows, func(r: int, q: int) -> Color: return cols[r][q], uvs)

## a terracotta pot's walls from 'at' (r round at its rim, h tall): its foot narrower, its rim a band; open: its inside and its
## floor seen (the top one of a stack, an empty one)
static func _pot_shell(kit: RoomKit, at: Vector3, r: float, h: float, open: bool, col: Color) -> void:
	var band := minf(0.38, h * 0.3)
	kit.lathe(at, PackedVector2Array([Vector2(0.7 * r, 0.0), Vector2(0.74 * r, 0.05), Vector2(0.92 * r, h - band), Vector2(r, h - band + 0.02), Vector2(r, h), Vector2(0.92 * r, h)]), col, 22)
	if open:
		kit.lathe(at, PackedVector2Array([Vector2(0.9 * r, h), Vector2(0.86 * r, h - band), Vector2(0.66 * r, 0.16)]), col.darkened(0.35), 22)
		kit.disc(at + Vector3(0, 0.16, 0), 0.66 * r, col.darkened(0.45), 16, 0.12 * r)
## a stack of n pots nested one in the next (the first on the ground; each 0.62 over the one under it, 1.12 tall)
func pot_stack(at: Vector3, r: float, n: int) -> void:
	if not live(): return
	var kt := k("terracotta")
	for i in n: _pot_shell(kt, at + Vector3(0, 0.62 * i, 0), r * (1.0 - 0.015 * i), 1.12, i == n - 1, TERRA_C.darkened(0.06 * _h(i, at.x)))

## the galvanised watering can (its spout toward +x, its foot at 'at'): its drum, the rolled rim of its top, its handles over
## and behind, the spout and its rose
func watering_can(at: Vector3, s: float, yaw: float) -> void:
	if not live(): return
	xf = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), at)
	var km := k("metal"); var zinc := Color("a3aba8"); var bx0 := -0.6
	km.lathe(Vector3(bx0, 0, 0), PackedVector2Array([Vector2(1.3, 0.0), Vector2(1.45, 0.12), Vector2(1.45, 2.7), Vector2(1.38, 2.95), Vector2(1.0, 3.15)]), zinc, 24)
	km.lathe(Vector3(bx0, 0, 0), PackedVector2Array([Vector2(1.46, 0.55), Vector2(1.5, 0.62), Vector2(1.46, 0.69)]), zinc.darkened(0.12), 24)
	km.lathe(Vector3(bx0, 0, 0), PackedVector2Array([Vector2(1.46, 2.1), Vector2(1.5, 2.17), Vector2(1.46, 2.24)]), zinc.darkened(0.12), 24)
	km.disc(Vector3(bx0, 3.15, 0), 1.0, zinc.darkened(0.1), 18, 0.55)
	km.lathe(Vector3(bx0, 3.05, 0), PackedVector2Array([Vector2(0.55, 0.1), Vector2(0.6, 0.3), Vector2(0.62, 0.35)]), zinc, 16)
	km.disc(Vector3(bx0, 3.12, 0), 0.55, Color("2c2f30"), 14)
	km.tube(PackedVector3Array([Vector3(bx0 - 1.2, 2.9, 0), Vector3(bx0 - 0.8, 4.2, 0), Vector3(bx0 + 0.3, 4.3, 0), Vector3(bx0 + 0.9, 3.05, 0)]), 0.11, zinc, 8)
	km.tube(PackedVector3Array([Vector3(bx0 - 1.42, 2.4, 0), Vector3(bx0 - 2.4, 2.2, 0), Vector3(bx0 - 2.5, 1.2, 0), Vector3(bx0 - 1.42, 0.7, 0)]), 0.1, zinc, 8)
	km.tube(PackedVector3Array([Vector3(bx0 + 1.3, 0.6, 0), Vector3(1.4, 1.6, 0), Vector3(2.0, 3.4, 0)]), PackedFloat32Array([0.32, 0.24, 0.17]), zinc, 10)
	var rose := Vector3(2.05, 3.55, 0); xf = xf * Transform3D(RoomArt.toward(Vector3(0.45, 1.0, 0.0), rose).basis, rose)
	k("brass").lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.14, -0.2), Vector2(0.18, 0.0), Vector2(0.42, 0.22), Vector2(0.44, 0.3)]), RoomArt.BRASS, 14)
	k("brass").disc(Vector3(0, 0.3, 0), 0.44, RoomArt.BRASS.darkened(0.25), 14)
	_un()

## the hose reel under the bench (its axle along x, r round): its green frame, the drum's two discs, the hose wound on it, the
## crank, the hose's end on the ground
func hose_reel(at: Vector3, r: float) -> void:
	if not live(): return
	var kp := k("plastic"); var frame := Color("3d7a3a"); var cy := 3.4; var hub := at + Vector3(0, cy, 0)
	for sx in [-1.55, 1.55]:
		for sz in [-1.0, 1.0]: kp.tube(PackedVector3Array([at + Vector3(sx, 0.15, sz * 3.2), hub + Vector3(sx, 0, 0)]), 0.17, frame, 8)
		kp.tube(PackedVector3Array([at + Vector3(sx, 0.15, -3.3), at + Vector3(sx, 0.15, 3.3)]), 0.18, frame, 8)
	kp.tube(PackedVector3Array([hub + Vector3(-1.7, 0, 0), hub + Vector3(1.7, 0, 0)]), 0.2, Color("2d2f30"), 10)
	xf = Transform3D(Basis(Vector3.BACK, -PI / 2.0), hub)   # (local y along x)
	for sy in [-1.4, 1.2]: k("plastic").cyl(Vector3(0, sy, 0), r, r, 0.2, Color("e2b42a"), 28, true, true)
	k("plastic").cyl(Vector3(0, -1.2, 0), 1.0, 1.0, 2.4, Color("c99a20"), 18, false)
	_un()
	var kh := k("plastic")
	for layer in 3:   # (the hose wound on: rings, layer on layer)
		var rr := 1.25 + layer * 0.42
		for q in 6:
			var x := -1.0 + q * 0.4 + (0.2 if layer % 2 else 0.0)
			if x > 1.05: continue
			var ring := PackedVector3Array()
			for t in 21: var a := TAU * t / 20.0; ring.push_back(hub + Vector3(x, cos(a) * rr, sin(a) * rr))
			kh.tube(ring, 0.21, HOSE_C.darkened(0.06 * ((q + layer) % 3)), 7)
	kp.tube(PackedVector3Array([hub + Vector3(1.75, 0, 0), hub + Vector3(1.95, 0, 0), hub + Vector3(1.95, 1.3, 0.4)]), 0.12, Color("2d2f30"), 6)
	kp.cyl(hub + Vector3(1.95, 1.2, 0.4), 0.2, 0.2, 0.8, Color("e2b42a"), 8)
	var e := at + Vector3(0.3, 0.2, r + 0.2)
	kh.tube(PackedVector3Array([hub + Vector3(0.3, -1.9, 1.0), at + Vector3(0.3, 0.6, 2.6), e, e + Vector3(2.0, 0.0, 1.2), e + Vector3(3.6, 0.0, 0.6)]), 0.21, HOSE_C, 7)

## a pot on the bench (its foot at 'at', r round, h tall; i: which, for its colour) and what grows in it
func pot(at: Vector3, r: float, h: float, i: int, plant: String) -> void:
	if not live(): return
	var glazed := i % 4 == 2
	var col := Color("2f5f7f").lerp(Color("3f7a6a"), _h(i, 2.0)) if glazed else TERRA_C.darkened(0.08 * _h(i, 3.0))
	var kit := k("ceramic") if glazed else k("terracotta")
	kit.lathe(at, PackedVector2Array([Vector2(0.72 * r, 0.0), Vector2(0.76 * r, 0.07), Vector2(0.93 * r, h - 0.55), Vector2(r, h - 0.52), Vector2(r, h), Vector2(0.9 * r, h)]), col, 24)
	kit.lathe(at, PackedVector2Array([Vector2(0.9 * r, h), Vector2(0.88 * r, h - 0.3)]), col.darkened(0.3), 24)
	k("terracotta").disc(at + Vector3(0, 0.04, 0), 0.86 * r, TERRA_C.darkened(0.2), 20)   # (its saucer)
	k("terracotta").lathe(at, PackedVector2Array([Vector2(0.86 * r, 0.0), Vector2(0.88 * r, 0.16)]), TERRA_C.darkened(0.15), 20)
	var soil := at + Vector3(0, h - 0.3, 0)
	k("soil").disc(soil, 0.88 * r, Color(0.8, 0.78, 0.74), 18)
	match plant:
		"geranium": _geranium(soil, r, i)
		"lavender": _lavender(soil, r, i)
		"herbs": _herbs(soil, r, i)
		"fern": _fern(soil, r, i)
		"marigold": _marigold(soil, r, i)
		_: _succulent(soil, r, i)
## a geranium: a mound of round scalloped leaves (a dark zone in each), stalks with heads of red florets over it
func _geranium(c: Vector3, r: float, sd: int) -> void:
	var kl := k("leaf")
	_blob(kl, c + Vector3(0, r * 0.5, 0), Vector3(r * 0.85, r * 0.55, r * 0.85), LEAF.darkened(0.25), sd, 10, 6, 0.2)
	for q in 26:
		var a := TAU * _h(q, sd) ; var up := 0.3 + 0.6 * _h(q, sd + 1.0); var d := Vector3(cos(a), up, sin(a)).normalized()
		var p := c + Vector3(cos(a) * r * 0.55 * _h(q, sd + 2.0), r * (0.35 + 0.6 * up), sin(a) * r * 0.55 * _h(q, sd + 2.0))
		_leaf(kl, p, d + Vector3(0, 0.4, 0), Vector3(0, 1, 0) + d * 0.3, r * lerpf(0.42, 0.6, _h(q, sd + 3.0)), LEAF.lerp(LEAF_LT, 0.3 * _h(q, sd + 4.0)), ROUNDL, true, 0.06)
	var flower := Color("d6283a") if sd % 2 == 0 else Color("e45d86")
	for f in 5:
		var a := TAU * f / 5.0 + sd; var top := c + Vector3(cos(a) * r * 0.45, r * 1.5 + 0.5 * _h(f, sd), sin(a) * r * 0.45)
		kl.tube(PackedVector3Array([c + Vector3(cos(a) * r * 0.2, r * 0.4, sin(a) * r * 0.2), top]), 0.06, LEAF_DK, 4)
		for q in 11:
			var b := TAU * q / 11.0 + f; var rr := 0.34 * sqrt(_h(q, f + sd))
			kl.ball(top + Vector3(cos(b) * rr, 0.12 * _h(f, q), sin(b) * rr), Vector3(0.17, 0.12, 0.17), flower.lightened(0.12 * _h(q, f)), 6, 4)
## lavender: grey-green stems in a dome, each with its purple spike
func _lavender(c: Vector3, r: float, sd: int) -> void:
	var kl := k("leaf"); var stem := Color("7d927a"); var spike := Color("7b5aa6")
	_blob(kl, c + Vector3(0, r * 0.35, 0), Vector3(r * 0.8, r * 0.4, r * 0.8), Color("70876e"), sd, 9, 5, 0.25)
	for q in 34:
		var a := TAU * _h(q, sd); var out := 0.15 + 0.55 * _h(q, sd + 1.0); var hh := r * lerpf(1.4, 2.0, _h(q, sd + 2.0))
		var foot := c + Vector3(cos(a) * r * 0.3 * out, r * 0.3, sin(a) * r * 0.3 * out); var tip := c + Vector3(cos(a) * r * out * 1.1, hh, sin(a) * r * out * 1.1)
		kl.tube(PackedVector3Array([foot, foot.lerp(tip, 0.6) + Vector3(0, 0.1, 0), tip]), 0.035, stem, 3)
		var d := (tip - foot).normalized()
		for j in 4: kl.ball(tip - d * (0.12 + j * 0.24), Vector3(0.1, 0.16, 0.1), spike.lightened(0.08 * j), 5, 3)
## a pot of herbs: a bushy mound of small bright leaves, chives in a clump at one side
func _herbs(c: Vector3, r: float, sd: int) -> void:
	var kl := k("leaf")
	_blob(kl, c + Vector3(r * 0.15, r * 0.45, 0), Vector3(r * 0.7, r * 0.5, r * 0.7), Color("4f8a34"), sd, 10, 6, 0.22)
	for q in 40:
		var a := TAU * _h(q, sd); var up := _h(q, sd + 1.0); var d := Vector3(cos(a), up, sin(a)).normalized()
		var p := c + Vector3(r * 0.15, r * 0.45, 0) + Vector3(cos(a) * r * 0.62, r * 0.45 * (up - 0.2), sin(a) * r * 0.62)
		_leaf(kl, p, d + Vector3(0, 0.3, 0), d + Vector3(0, 1, 0), r * 0.24, Color("5d9a3c").lerp(LEAF_LT, 0.4 * _h(q, sd + 2.0)), OVAL, true, 0.08)
	tuft(kl, c + Vector3(-r * 0.5, 0, -r * 0.2), r * 0.18, r * 1.3, 12, sd + 0.3)
## a fern: fronds arching out, leaflets in pairs along them, smaller toward the tip
func _fern(c: Vector3, r: float, sd: int) -> void:
	var kl := k("leaf"); var g := Color("4f8a3a")
	for f in 11:
		var a := TAU * f / 11.0 + _h(f, sd) * 0.4; var d := Vector3(cos(a), 0.0, sin(a)); var L := r * lerpf(1.3, 1.8, _h(f, sd + 1.0))
		var path := PackedVector3Array()
		for j in 7:
			var t := j / 6.0; path.push_back(c + d * (L * t) + Vector3(0, L * 0.9 * sin(t * 2.4) * (1.0 - t * 0.4) + 0.1, 0))
		kl.tube(path, 0.04, g.darkened(0.2), 3)
		var side := d.cross(Vector3.UP)
		for j in range(1, 13):
			var t := j / 13.0; var k0 := int(t * 6.0); var p := path[k0].lerp(path[mini(k0 + 1, 6)], t * 6.0 - k0)
			var s := r * 0.38 * (1.0 - t * 0.75)
			for sg in [-1.0, 1.0]: _leaf(kl, p, side * sg + d * 0.5 + Vector3(0, 0.1, 0), Vector3.UP, s, g.lerp(LEAF_LT, 0.35 * t), BLADE, true, 0.05, 0.6)
## marigolds: a dark leafy mound, orange pompoms over it
func _marigold(c: Vector3, r: float, sd: int) -> void:
	var kl := k("leaf")
	_blob(kl, c + Vector3(0, r * 0.45, 0), Vector3(r * 0.85, r * 0.5, r * 0.85), Color("3a6a2c"), sd, 10, 6, 0.24)
	for f in 8:
		var a := TAU * f / 8.0 + _h(f, sd); var q := r * 0.5 * sqrt(_h(f, sd + 1.0)); var top := c + Vector3(cos(a) * q, r * 0.95 + 0.2 * _h(f, sd + 2.0), sin(a) * q)
		var col := Color("f08a1c") if f % 3 else Color("f2c12a")
		kl.ball(top, Vector3(0.42, 0.3, 0.42), col, 10, 6)
		for p in 10: _leaf(kl, top + Vector3(0, -0.05, 0), Vector3(cos(TAU * p / 10.0), 0.15, sin(TAU * p / 10.0)), Vector3.UP, 0.36, col.darkened(0.1), PETAL, true, 0.05)
## succulents: three rosettes of thick pointed leaves, blue-green, their tips blushed
func _succulent(c: Vector3, r: float, sd: int) -> void:
	var kl := k("leaf")
	for ro in 3:
		var a := TAU * ro / 3.0 + sd; var rc := c + Vector3(cos(a) * r * 0.38, 0.05, sin(a) * r * 0.38); var s := r * lerpf(0.32, 0.45, _h(ro, sd))
		for ring in 3:
			var n := 7 - ring; var lift := 0.25 + ring * 0.3
			for q in n:
				var b := TAU * q / n + ring * 0.4; var d := Vector3(cos(b), lift, sin(b)).normalized()
				var col := Color("8fb3a6").lerp(Color("c98e9a"), 0.25 if ring == 0 else 0.0)
				kl.ball(rc + d * s * (0.55 - ring * 0.12) + Vector3(0, 0.1 + ring * 0.08, 0), Vector3(0.22, 0.12, 0.22) * s * (1.5 - ring * 0.25) + Vector3(0.08, 0.0, 0.08), col.darkened(0.05 * ring), 7, 4)

## the hook on the wall the clothesline is tied to: its plate, the hook, a pulley's wheel
func line_hook(at: Vector3) -> void:
	if not live(): return
	var km := k("metal"); var iron := Color("37383a")
	km.box(at + Vector3(-0.6, -0.8, 0.0), at + Vector3(0.6, 0.8, 0.18), iron, 0, 0.05)
	km.tube(PackedVector3Array([at + Vector3(0, 0.2, 0.1), at + Vector3(0, 0.2, 0.55), at + Vector3(0, -0.15, 0.7), at + Vector3(0, -0.35, 0.5)]), 0.08, iron, 6)
	for q in 4: k("metal").ball(at + Vector3(cos(TAU * q / 4.0 + 0.8) * 0.42, sin(TAU * q / 4.0 + 0.8) * 0.6, 0.2), Vector3(0.07, 0.07, 0.05), Color("8b8d8f"), 6, 3)
## the outside tap on the wall: its pipe down the wall, its brass body and handle, the hose's connector on its spout
func tap(at: Vector3) -> void:
	if not live(): return
	var kb := k("brass"); var b := RoomArt.BRASS
	k("metal").tube(PackedVector3Array([Vector3(at.x, 21.0, at.z + 0.25), at + Vector3(0, -0.4, 0.25)]), 0.14, Color("b07a55"), 8)
	kb.box(at + Vector3(-0.45, -0.45, 0.0), at + Vector3(0.45, 0.45, 0.12), b.darkened(0.2), 0, 0.04)
	kb.tube(PackedVector3Array([at + Vector3(0, 0, 0.1), at + Vector3(0, 0, 0.75)]), 0.22, b, 10, true)
	kb.tube(PackedVector3Array([at + Vector3(0, 0.0, 0.7), at + Vector3(0, -0.55, 0.85)]), 0.17, b, 10, true)
	kb.cyl(at + Vector3(0, 0.15, 0.45), 0.08, 0.08, 0.45, b, 8)
	kb.tube(PackedVector3Array([at + Vector3(-0.55, 0.62, 0.45), at + Vector3(0.55, 0.62, 0.45)]), 0.1, Color("b8312c"), 8, true)
	k("plastic").cyl(at + Vector3(0, -0.95, 0.85), 0.26, 0.26, 0.45, Color("e2b42a"), 10, false, true)

# ---------------- west: the deck ----------------
## the hardwood deck x0..x1, z0..z1 at y: its boards along x (their joints staggered), the joists and beams under them, the
## posts on their footings, knee braces, the fascia round its open edges (not where the stairs, the slabs and the bridge meet it)
func deck(x0: float, z0: float, x1: float, z1: float, y: float, px: Array, pz: Array) -> void:
	if not live(): return
	var kw := k("wood"); var n := 31; var bw := (z1 - z0) / n
	for i in n:
		var za := z0 + i * bw + 0.07; var zb := z0 + (i + 1) * bw - 0.07; var cut: float = [-50.0, -44.0, -56.0][i % 3]
		for seg in [[x0, cut], [cut, x1]]:
			var hh := _h(i, seg[0]); var c := DECK_C.darkened(0.12 * hh).lerp(DECK_DK, 0.2 * _h(seg[0], i))
			kw.box(Vector3(float(seg[0]) + 0.04, y - 0.5, za), Vector3(float(seg[1]) - 0.04, y, zb), c, 0, 0.08, Vector2(hh * 11.0, hh * 4.0))
	for x in range(int(x0) + 2, int(x1), 4):   # joists along z, every 4 m
		kw.box(Vector3(x - 0.25, y - 1.7, z0 + 0.1), Vector3(x + 0.25, y - 0.5, z1 - 0.1), DECK_DK.darkened(0.15), 2, 0.06)
	for z: float in pz:   # beams along x over each row of posts, the posts on their footings, their knee braces
		kw.box(Vector3(x0 + 0.1, y - 2.9, z - 0.6), Vector3(x1 - 0.2, y - 1.7, z + 0.6), DECK_DK.darkened(0.1), 0, 0.08)
		for x: float in px:
			kw.box(Vector3(x - 0.68, 0.0, z - 0.68), Vector3(x + 0.68, y - 2.9, z + 0.68), DECK_DK.lerp(BARK_C, 0.3), 1, 0.12)
			k("stone").box(Vector3(x - 1.1, -0.1, z - 1.1), Vector3(x + 1.1, 0.35, z + 1.1), CONCRETE.darkened(0.1), 0, 0.1)
			for sx in [-1.0, 1.0]:
				if x + sx * 3.0 > x1 or x + sx * 3.0 < x0: continue
				beam(Vector3(x + sx * 0.5, y - 5.6, z), Vector3(x + sx * 2.6, y - 3.0, z), 0.5, 0.6, DECK_DK.darkened(0.12))
	var f := DECK_C.darkened(0.15)
	kw.box(Vector3(x1, y - 1.7, z0), Vector3(x1 + 0.32, y, -2.4), f, 2, 0.06); kw.box(Vector3(x1, y - 1.7, 6.4), Vector3(x1 + 0.32, y, z1 + 0.32), f, 2, 0.06)
	kw.box(Vector3(ToyYard.DECK_STAIRS[1], y - 1.7, z1), Vector3(x1 + 0.32, y, z1 + 0.32), f, 0, 0.06)
	kw.box(Vector3(ToyYard.SLABS[1], y - 1.7, z0 - 0.32), Vector3(x1 + 0.32, y, z0), f, 0, 0.06)

## the stairs south from the deck to the lawn, x0..x1 from z0 (the deck's edge) to z1 (their foot): boxed in, risers and all,
## the treads with their nosings, a stringer along each side
func deck_stairs(x0: float, x1: float, z0: float, z1: float, n: int, top: float) -> void:
	if not live(): return
	var kw := k("wood"); var rise := top / n; var run := (z1 - z0) / n
	for i in n:
		var t := (i + 1) * rise; var zf := z1 - i * run; var zb := z1 - (i + 1) * run; var c := DECK_C.darkened(0.08 * _h(i, 7.0))
		kw.box(Vector3(x0 + 0.02, t - 0.36, zb), Vector3(x1 - 0.02, t, zf + 0.1), c, 0, 0.07, Vector2(_h(i) * 9.0, 0.0))
		kw.box(Vector3(x0 + 0.02, t - rise - 0.02, zf - 0.1), Vector3(x1 - 0.02, t - 0.36, zf), c.darkened(0.12), 0, 0.03)
	var prof := PackedVector2Array([Vector2(z1, 0.0)])
	for i in n: prof.push_back(Vector2(z1 - i * run, (i + 1) * rise)); prof.push_back(Vector2(z1 - (i + 1) * run, (i + 1) * rise))
	prof.push_back(Vector2(z0, 0.0))
	for side in [[x0, -1.0], [x1, 1.0]]: _side(kw, side[0], side[1], prof, DECK_DK)
	for side in [[x0 + 0.15, -1.0], [x1 - 0.15, 1.0]]:   # (a stringer along each side, over the panel)
		beam(Vector3(side[0], rise * 0.5 + 0.2, z1 - 0.2), Vector3(side[0], top + 0.2, z0 + 0.4), 0.34, 1.0, DECK_C.darkened(0.2))
	kw.box(Vector3(x0, 0.0, z0), Vector3(x1, top - 0.5, z0 + 0.1), DECK_DK.darkened(0.2), 0, 0.06)   # (its back, under the deck's edge)
## a side panel up against a flight (its outline: (z, y) points) at x, facing s (±x), its picture along z and up
static func _side(kit: RoomKit, x: float, s: float, prof: PackedVector2Array, col: Color) -> void:
	var ti := Geometry2D.triangulate_polygon(prof); var n := Vector3(s, 0, 0)
	for i in range(0, ti.size(), 3):
		var a := prof[ti[i]]; var b := prof[ti[i + 1]]; var c := prof[ti[i + 2]]
		kit.tri(Vector3(x, a.y, a.x), Vector3(x, b.y, b.x), Vector3(x, c.y, c.x), n, col, Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y))

## the paving slabs stacked from the deck's north edge up to the bench (x0..x1; from z0 at the deck to z1 at the bench), on a
## pier of bricks as high as the deck: each layer a slab, or two, from its step back to the bench, a little askew
func slab_stairs(x0: float, x1: float, z0: float, z1: float, m: int, y: float, rise: float) -> void:
	if not live(): return
	var run := (z0 - z1) / m
	k("bricks").box(Vector3(x0 + 0.2, 0.0, z1), Vector3(x1 - 0.2, y, z0), Color(0.86, 0.8, 0.77), 1, 0.04, Vector2.ZERO, 8)
	var ks := k("stone"); var kp := k("paver")
	for i in m:
		var lo := y + i * rise; var front := z0 - i * run; var dx := _h(i, 3.0) * 0.25   # (askew away from the fence only)
		var cut := front - 10.0 if front - z1 > 11.0 else z1
		var pieces := [[front, cut], [cut, z1]] if cut > z1 + 0.1 else [[front, z1]]
		for pc in pieces:
			var a: float = pc[0]; var b: float = pc[1]
			var kit := kp if i % 3 == 1 else ks
			var col := STONE_C.darkened(0.1 * _h(i, a)) if i % 3 == 1 else Color("c2bcb0").darkened(0.12 * _h(i, a))
			kit.box(Vector3(x0 + dx, lo + 0.02, b + 0.03), Vector3(x1 + dx, lo + rise, a - 0.03), col, 0, 0.08, Vector2(_h(i) * 7.0, 0.0))

## the child's picnic table on the deck (x0..x1, z0..z1; its top at 'top'): its boards and its benches on two A-frames, the
## bearers under them
func picnic_table(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var kw := k("wood"); var tz := (z0 + z1) / 2.0; var y := ToyYard.DECK_Y
	for i in 5:   # its top
		var za := tz - 3.0 + i * 1.2 + 0.05; var zb := za + 1.1; var c := PINE.darkened(0.08 * _h(i, 1.0))
		kw.box(Vector3(x0, top - 0.7, za), Vector3(x1, top, zb), c, 0, 0.1, Vector2(_h(i) * 8.0, 0.0))
	kw.box(Vector3(x0 + 0.05, top - 0.68, tz - 2.9), Vector3(x1 - 0.05, top - 0.1, tz + 2.9), PINE.darkened(0.4), 0, 0.06)   # (the cleats under its boards, seen between them)
	for sz in [-1.0, 1.0]:   # its benches
		for j in 2:
			var za: float = tz + sz * (3.6 + j * 1.2) + 0.05 * sz; var zb: float = za + sz * 1.1
			kw.box(Vector3(x0, 14.6, minf(za, zb)), Vector3(x1, 15.2, maxf(za, zb)), PINE.darkened(0.06 * _h(j, sz)), 0, 0.1, Vector2(_h(j, sz) * 8.0, 0.0))
		kw.box(Vector3(x0 + 0.05, 14.62, tz + sz * 4.8 - 1.1), Vector3(x1 - 0.05, 15.1, tz + sz * 4.8 + 1.1), PINE.darkened(0.4), 0, 0.06)
	for fx in [x0 + 1.0, x1 - 1.0]:
		for sz in [-1.0, 1.0]: beam(Vector3(fx, y, tz + sz * 5.2), Vector3(fx, top - 0.7, tz + sz * 1.8), 0.9, 0.9, PINE.darkened(0.12))
		kw.box(Vector3(fx - 0.45, 14.0, tz - 6.2), Vector3(fx + 0.45, 14.6, tz + 6.2), PINE.darkened(0.15), 2, 0.08)
		kw.box(Vector3(fx - 0.45, top - 1.3, tz - 2.9), Vector3(fx + 0.45, top - 0.7, tz + 2.9), PINE.darkened(0.15), 2, 0.08)
	beam(Vector3(x0 + 1.0, 14.3, tz), Vector3((x0 + x1) / 2.0 - 0.5, top - 1.0, tz), 0.6, 0.7, PINE.darkened(0.18))
	beam(Vector3(x1 - 1.0, 14.3, tz), Vector3((x0 + x1) / 2.0 + 0.5, top - 1.0, tz), 0.6, 0.7, PINE.darkened(0.18))

## the parasol through the table (its foot at 'foot', r round): its pole, base and runner, eight ribs and their stretchers,
## the canopy in stripes, its valance, a finial on top
func parasol(foot: Vector3, r: float, y0: float, y1: float) -> void:
	if not live(): return
	var km := k("metal"); var pole := Color("cfd2cf"); var apex := Vector3(foot.x, y1, foot.z)
	k("plastic").cyl(foot, 1.6, 1.4, 0.35, Color("3a3c3e"), 16, true)
	km.cyl(foot, 0.3, 0.3, y1 + 0.5 - foot.y, pole, 10, true)
	var runner := Vector3(foot.x, y0 - 2.6, foot.z); km.cyl(runner - Vector3(0, 0.4, 0), 0.45, 0.45, 0.8, pole.darkened(0.1), 10, true, true)
	var kc := k("cloth"); var stripes := [Color("e8e0cc"), Color("2e7d8a")]
	var ends := []
	for q in 8: var a := TAU * q / 8.0 + PI / 8.0; ends.push_back(Vector3(foot.x + cos(a) * r, y0, foot.z + sin(a) * r))
	for q in 8:
		var e0: Vector3 = ends[q]; var e1: Vector3 = ends[(q + 1) % 8]; var rows := []
		for t in 5:
			var f := t / 4.0; var p0 := apex.lerp(e0, f); var p1 := apex.lerp(e1, f)
			rows.push_back(PackedVector3Array([p0, (p0 + p1) * 0.5 - Vector3(0, 0.28 * f * (1.2 - f), 0), p1]))
		kc.grid(rows, stripes[q % 2], [], true)
		var vm := (e0 + e1) * 0.5 - Vector3(0, 0.1, 0)
		kc.grid([PackedVector3Array([e0, vm, e1]), PackedVector3Array([e0 - Vector3(0, 0.9, 0), vm - Vector3(0, 1.15, 0), e1 - Vector3(0, 0.9, 0)])], stripes[(q + 1) % 2], [], true)
		km.tube(PackedVector3Array([apex - Vector3(0, 0.25, 0), e0 - Vector3(0, 0.12, 0)]), 0.07, pole, 5)
		km.tube(PackedVector3Array([runner, apex.lerp(e0, 0.55) - Vector3(0, 0.16, 0)]), 0.06, pole, 5)
	km.ball(apex + Vector3(0, 0.5, 0), Vector3(0.35, 0.45, 0.35), pole, 10, 6)

## the seat cushion on the deck, lo..hi: piped, its buttons
func cushion_bed(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c := Color("c8553d"); var kc := k("cloth")
	kc.cushion(lo, hi, c, 0.28, 0.45, 0.2, 10)
	var e := 0.35; var y := hi.y - 0.18
	kc.tube(PackedVector3Array([Vector3(lo.x + e, y, lo.z + e), Vector3(hi.x - e, y, lo.z + e), Vector3(hi.x - e, y, hi.z - e), Vector3(lo.x + e, y, hi.z - e), Vector3(lo.x + e, y, lo.z + e)]), 0.09, c.darkened(0.25), 6)
	for bx in [0.33, 0.67]:
		for bz in [0.33, 0.67]: kc.ball(Vector3(lerpf(lo.x, hi.x, bx), hi.y - 0.04, lerpf(lo.z, hi.z, bz)), Vector3(0.22, 0.08, 0.22), c.darkened(0.3), 8, 4)
## the post on the deck the clothesline is tied to, and its cleat
func line_post(at: Vector3, h: float) -> void:
	if not live(): return
	k("wood").cyl(at, 0.42, 0.38, h, DECK_DK, 10, true)
	k("metal").box(at + Vector3(-0.12, h - 0.55, -0.55), at + Vector3(0.12, h - 0.35, 0.55), Color("3a3b3d"), 2, 0.05)
	k("metal").box(at + Vector3(-0.1, h - 0.75, -0.12), at + Vector3(0.1, h - 0.35, 0.12), Color("3a3b3d"))
## a glazed planter on the deck, ornamental grass in it
func planter(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	var col := Color("365c7a")
	k("ceramic").lathe(at, PackedVector2Array([Vector2(0.62 * r, 0.0), Vector2(0.8 * r, 0.25), Vector2(r, h * 0.55), Vector2(0.94 * r, h - 0.3), Vector2(0.96 * r, h), Vector2(0.86 * r, h)]), col, 24)
	k("ceramic").lathe(at, PackedVector2Array([Vector2(0.86 * r, h), Vector2(0.84 * r, h - 0.3)]), col.darkened(0.4), 24)
	k("soil").disc(at + Vector3(0, h - 0.3, 0), 0.85 * r, Color(0.8, 0.78, 0.74), 18)
	var kl := k("leaf")
	for q in 46:
		var a := TAU * _h(q, 3.0); var lean := Vector3(cos(a), 0.0, sin(a)) * lerpf(0.25, 0.9, _h(q, 4.0)); var g := Color("8a9b4c").lerp(Color("c2b06a"), 0.5 * _h(q, 5.0))
		_blade(kl, at + Vector3(cos(a) * r * 0.4 * _h(q, 6.0), h - 0.3, sin(a) * r * 0.4 * _h(q, 6.0)), lean, lerpf(3.0, 5.2, _h(q, 7.0)), 0.16, g.darkened(0.35), g)

# ---------------- the middle: the terrace, the pool, the fountain ----------------
## the terrace's octagon (its ends hw from the middle at n0 and s0, its middle hm, the corners cut at 45°) at y: sandstone
## paving round the pool, a coping of stone round its edge, its sides of coursed stone on a darker plinth
func terrace(hw: float, n0: float, hm: float, s0: float, y: float) -> void:
	if not live(): return
	var cut := hm - hw
	var oct := PackedVector2Array([Vector2(-hw, n0), Vector2(hw, n0), Vector2(hm, n0 + cut), Vector2(hm, s0 - cut), Vector2(hw, s0), Vector2(-hw, s0), Vector2(-hm, s0 - cut), Vector2(-hm, n0 + cut)])
	var P: Array = ToyYard.POOL; var t: float = ToyYard.KERB_T
	var kp := k("paver")
	for b in [[-99.0, n0 - 1.0, 99.0, float(P[1]) - t], [-99.0, float(P[3]) + t, 99.0, s0 + 1.0], [-99.0, float(P[1]) - t, float(P[0]) - t, float(P[3]) + t], [float(P[2]) + t, float(P[1]) - t, 99.0, float(P[3]) + t]]:
		var rect := PackedVector2Array([Vector2(b[0], b[1]), Vector2(b[2], b[1]), Vector2(b[2], b[3]), Vector2(b[0], b[3])])
		for poly: PackedVector2Array in Geometry2D.intersect_polygons(oct, rect): _flat(kp, poly, y - 0.04, Color(1, 1, 1))
	var ks := k("stone"); var m := oct.size()
	for i in m:
		var a := oct[i]; var b := oct[(i + 1) % m]; var d := (b - a); var L := d.length(); var dn := d / L
		var out := Vector3(dn.y, 0.0, -dn.x)
		var A := Vector3(a.x, 0.0, a.y); var B := Vector3(b.x, 0.0, b.y)
		ks.quad(A, B, B + Vector3(0, y - 0.42, 0), A + Vector3(0, y - 0.42, 0), out, Color(0.96, 0.92, 0.84), Vector2(0.0, 0.0), Vector2(L, 0.0), Vector2(L, y), Vector2(0.0, y))
		ks.quad(A + out * 0.1, B + out * 0.1, B + out * 0.1 + Vector3(0, 0.55, 0), A + out * 0.1 + Vector3(0, 0.55, 0), out, Color(0.7, 0.68, 0.62), Vector2(0.0, 0.0), Vector2(L, 0.0), Vector2(L, 0.55), Vector2(0.0, 0.55))
		xf = Transform3D(Basis(Vector3.UP, atan2(-dn.y, dn.x)), (A + B) * 0.5)   # (local x along the edge, local z inward)
		var lift := 0.015 if i % 2 else 0.0   # (the corners, where two copings overlap: one a hair over the other)
		k("stone").box(Vector3(-L / 2.0 - 0.42, y - 0.45 + lift, -0.3), Vector3(L / 2.0 + 0.42, y + lift, 0.9), STONE_C.darkened(0.04 * _h(i, 3.0)), 0, 0.12)
		_un()
## a flight of stone steps up to the terrace (x0..x1; from z1 at the lawn to z0 at the terrace): each step a slab with its
## nosing, a cheek wall of stone either side (inside the flight's width, a little over its treads)
func stone_steps(x0: float, x1: float, z0: float, z1: float, n: int, top: float) -> void:
	if not live(): return
	var ks := k("stone"); var rise := top / n; var run := (z1 - z0) / n; var cw := 0.3
	for i in n:
		var t := (i + 1) * rise; var zf := z1 - i * run; var zb := maxf(z1 - (i + 1) * run, z0 + 0.3)   # (the top one clear of the terrace's coping)
		ks.box(Vector3(x0 + cw, t - rise, zb), Vector3(x1 - cw, t, zf + 0.14), STONE_C.darkened(0.07 * _h(i, x0)), 0, 0.1, Vector2(_h(i, 2.0) * 4.0, 0.0))
	var prof := PackedVector2Array([Vector2(z1 + 0.14, 0.0)])
	for i in n: prof.push_back(Vector2(z1 - i * run + 0.14, (i + 1) * rise + 0.15)); prof.push_back(Vector2(z1 - (i + 1) * run + 0.14, (i + 1) * rise + 0.15))
	prof.push_back(Vector2(z0, top + 0.15)); prof.push_back(Vector2(z0, 0.0))
	var cc := Color(0.9, 0.86, 0.78)
	_cheek(ks, x0, x0 + cw, prof, cc); _cheek(ks, x1 - cw, x1, prof, cc)
## a wall of stone xa..xb across, its outline prof ((z, y) points, its foot on the ground) seen from the side: both its faces,
## and its top and its ends round its outline
static func _cheek(kit: RoomKit, xa: float, xb: float, prof: PackedVector2Array, col: Color) -> void:
	_side(kit, xa, -1.0, prof, col); _side(kit, xb, 1.0, prof, col)
	var m := prof.size(); var area := 0.0
	for i in m: area += prof[i].x * prof[(i + 1) % m].y - prof[(i + 1) % m].x * prof[i].y
	var c := col.darkened(0.05)
	for i in m:
		var a := prof[i]; var b := prof[(i + 1) % m]; var d := b - a
		if a.y < 0.001 and b.y < 0.001: continue   # (its foot)
		var nn := Vector3(0.0, -d.x, d.y) if area > 0.0 else Vector3(0.0, d.x, -d.y)
		kit.quad(Vector3(xa, a.y, a.x), Vector3(xb, a.y, a.x), Vector3(xb, b.y, b.x), Vector3(xa, b.y, b.x), nn.normalized(), c, Vector2(xa, a.x + a.y), Vector2(xb, a.x + a.y), Vector2(xb, b.x + b.y), Vector2(xa, b.x + b.y))

## the pool on the terrace (x0..x1, z0..z1, its floor at y): its kerb of stone with a rounded coping, its tiled floor, the
## water over it (its light runs, flow()), lily pads and their flowers in its corners, a few fish
func pool(x0: float, z0: float, x1: float, z1: float, y: float, t: float, h: float) -> void:
	if not live(): return
	var ks := k("stone"); var kh := y + h; var c := STONE_C.darkened(0.05)
	ks.box(Vector3(x0 - t, y - 0.05, z0 - t), Vector3(x1 + t, kh, z0), c, 0, 0.16)
	ks.box(Vector3(x0 - t, y - 0.05, z1), Vector3(x1 + t, kh, z1 + t), c, 0, 0.16)
	ks.box(Vector3(x0 - t, y - 0.05, z0), Vector3(x0, kh, z1), c, 2, 0.16)
	ks.box(Vector3(x1, y - 0.05, z0), Vector3(x1 + t, kh, z1), c, 2, 0.16)
	k("stone").quad(Vector3(x0, y + 0.01, z0), Vector3(x1, y + 0.01, z0), Vector3(x1, y + 0.01, z1), Vector3(x0, y + 0.01, z1), Vector3.UP, Color("5b7c82"), Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1))
	var wy := y + 0.55
	k("water").quad(Vector3(x0, wy, z0), Vector3(x1, wy, z0), Vector3(x1, wy, z1), Vector3(x0, wy, z1), Vector3.UP, Color(0.34, 0.56, 0.6, 0.55), Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1))
	var kl := k("leaf")
	for q in 4:
		var cx := x0 + 0.95 if q % 2 == 0 else x1 - 0.95; var cz := z0 + 0.95 if q < 2 else z1 - 0.95; var r := 0.62 + 0.1 * _h(q, 3.0); var a0 := TAU * _h(q, 4.0)
		kl.disc(Vector3(cx, wy + 0.02, cz), r, Color("4d7f33").lerp(Color("6f9a3a"), _h(q, 5.0)), 16, 0.0, true, a0 + 0.35, a0 + TAU)
		if q == 1 or q == 2:
			var f := Vector3(cx + 0.15, wy + 0.06, cz - 0.1)
			for p in 8: _leaf(kl, f, Vector3(cos(TAU * p / 8.0), 0.5, sin(TAU * p / 8.0)), Vector3.UP, 0.34, Color("f2d6e0"), PETAL, true, 0.18)
			kl.ball(f + Vector3(0, 0.08, 0), Vector3(0.1, 0.08, 0.1), Color("f0c43a"), 6, 3)
	for q in 3:   # (fish, under the water)
		var fc := Vector3(lerpf(x0 + 1.0, x1 - 1.0, [0.15, 0.8, 0.5][q]), y + 0.28, lerpf(z0, z1, [0.08, 0.12, 0.93][q]))
		var d := Vector3(cos(q * 2.1 + 0.4), 0.0, sin(q * 2.1 + 0.4))
		xf = Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), fc)
		k("plastic").ball(Vector3.ZERO, Vector3(0.42, 0.13, 0.15), Color("e8743a") if q != 1 else Color("f0ece0"), 10, 5)
		k("plastic").tri(Vector3(-0.38, 0.0, 0.0), Vector3(-0.7, 0.12, 0.16), Vector3(-0.7, -0.1, -0.16), Vector3.UP, Color("e8743a"))
		_un()

## the two-tier fountain in the pool (its column's foot at F): a baluster up to the lower bowl (you can stand in it, its water
## round your feet), another up to the upper bowl, a finial with its jet; the water falling over each bowl's lip in streams
func fountain(F: Vector3, bowl: Array, top: Array) -> void:
	if not live(): return
	var ks := k("stone"); var c := STONE_C.darkened(0.04); var O := Vector3(F.x, 0.0, F.z)
	var R: float = bowl[0]; var by: float = bowl[1]; var bt: float = bowl[2]; var r2: float = top[0]; var ty: float = top[1]; var tt: float = top[2]
	ks.lathe(F, PackedVector2Array([Vector2(1.65, 0.0), Vector2(1.65, 0.42), Vector2(1.4, 0.55), Vector2(1.32, 0.75), Vector2(1.06, 0.95), Vector2(0.95, 1.6), Vector2(1.2, 2.6), Vector2(1.22, 3.1), Vector2(0.9, 4.0), Vector2(0.78, 4.7), Vector2(0.95, by - F.y - 0.65), Vector2(1.5, by - F.y - 0.25), Vector2(1.7, by - F.y)]), c, 28)
	ks.lathe(O, PackedVector2Array([Vector2(1.6, by - 0.05), Vector2(2.6, by + 0.06), Vector2(3.7, by + 0.36), Vector2(4.3, by + 0.72), Vector2(R + 0.08, by + 1.1), Vector2(R + 0.1, bt + 0.5), Vector2(R - 0.05, bt + 0.62), Vector2(R - 0.3, bt + 0.6), Vector2(R - 0.36, bt + 0.3), Vector2(R - 1.0, bt), Vector2(0.0, bt - 0.02)]), c, 40)
	ks.lathe(Vector3(F.x, bt, F.z), PackedVector2Array([Vector2(0.95, 0.0), Vector2(0.95, 0.25), Vector2(0.62, 0.45), Vector2(0.55, 1.0), Vector2(0.74, 1.8), Vector2(0.7, 2.3), Vector2(0.48, 2.9), Vector2(0.55, ty - bt - 0.4), Vector2(0.85, ty - bt)]), c, 20)
	ks.lathe(O, PackedVector2Array([Vector2(0.8, ty - 0.05), Vector2(1.5, ty + 0.12), Vector2(2.15, ty + 0.42), Vector2(r2 + 0.04, tt + 0.08), Vector2(r2 + 0.06, tt + 0.3), Vector2(r2 - 0.1, tt + 0.38), Vector2(r2 - 0.22, tt + 0.2), Vector2(r2 - 0.8, tt - 0.02), Vector2(0.0, tt - 0.05)]), c, 32)
	ks.lathe(Vector3(F.x, tt, F.z), PackedVector2Array([Vector2(0.52, 0.0), Vector2(0.56, 0.35), Vector2(0.36, 0.75), Vector2(0.5, 1.25), Vector2(0.44, 1.85), Vector2(0.18, 2.25), Vector2(0.07, 2.45), Vector2(0.0, 2.5)]), c, 16)
	# the water: in the bowls, falling over their lips, the jet's umbrella over the finial, foam where it lands
	var kw := k("water"); var wc := Color(0.38, 0.6, 0.64, 0.6)
	kw.disc(Vector3(F.x, bt + 0.12, F.z), R - 0.38, wc, 32); kw.disc(Vector3(F.x, tt + 0.06, F.z), r2 - 0.25, wc, 24)
	kw.disc(Vector3(F.x, F.y + 0.57, F.z), R + 0.75, Color(0.86, 0.93, 0.95, 0.32), 40, R - 0.05)
	kw.disc(Vector3(F.x, bt + 0.14, F.z), r2 + 0.5, Color(0.86, 0.93, 0.95, 0.3), 28, r2 - 0.05)
	# (over each lip in streams with clear water between them, not a sheet all round: a sheet reads as a glass jar; the jet
	# out of the finial in thin streams arcing down into the upper bowl)
	var kf := k("fall")
	_falls(kf, O, [Vector2(r2 + 0.08, tt + 0.34), Vector2(r2 + 0.14, tt - 0.3), Vector2(r2 + 0.22, tt - 1.4), Vector2(r2 + 0.28, (tt + bt) * 0.5 - 0.6), Vector2(r2 + 0.32, bt + 0.12)], 96, 24, 1.0)
	_falls(kf, O, [Vector2(R + 0.12, bt + 0.58), Vector2(R + 0.18, bt - 0.3), Vector2(R + 0.24, bt - 2.2), Vector2(R + 0.29, (bt + F.y) * 0.5 - 1.0), Vector2(R + 0.32, F.y + 0.55)], 160, 40, 2.0)
	var y0 := tt + 2.5; var land := tt + 0.08
	kf.tube(PackedVector3Array([Vector3(F.x, y0 - 0.1, F.z), Vector3(F.x, y0 + 0.3, F.z), Vector3(F.x, y0 + 0.55, F.z)]), PackedFloat32Array([0.08, 0.06, 0.03]), Color(0.86, 0.93, 0.96, 0.55), 6)
	for q in 16:
		var a := TAU * (q + 0.4 * _h(q, 7.0)) / 16.0; var d := Vector3(cos(a), 0.0, sin(a)); var reach := lerpf(r2 - 0.8, r2 - 0.45, _h(q, 8.0))
		var rise := 1.3 + 0.3 * _h(q, 9.0); var fall := rise + (y0 + 0.3 - land)   # (y(f) = rise f - fall f f: up a little, then down into the bowl)
		var path := PackedVector3Array(); var rs := PackedFloat32Array()
		for j in 9:
			var f := j / 8.0; path.push_back(Vector3(F.x, y0 + 0.3, F.z) + d * (reach * f) + Vector3(0.0, rise * f - fall * f * f, 0.0)); rs.push_back(lerpf(0.035, 0.075, f))
		kf.tube(path, rs, Color(0.86, 0.93, 0.96, 0.42), 5)

## the water falling over a bowl's lip all round O, down 'prof' ([radius, height] from the lip to where it lands), n round:
## 'streams' streams of it, each a little fuller or thinner than the next, with all but clear water between them; clear as it
## leaves the lip and whiter low down where it breaks up; its picture runs down it (flow: the "fall" material's)
func _falls(kf: RoomKit, O: Vector3, prof: Array, n: int, streams: int, sd: float) -> void:
	var m := prof.size(); var rows := []; var uvs := []; var down := 0.0
	for j in m:
		var p: Vector2 = prof[j]
		if j > 0: down += p.distance_to(prof[j - 1])
		var row := PackedVector3Array(); var ur := PackedVector2Array()
		for i in n + 1:
			var a := TAU * (1.0 - float(i) / n)   # (round the way that turns its faces out)
			row.push_back(O + Vector3(p.x * cos(a), p.y, p.x * sin(a))); ur.push_back(Vector2(p.x * TAU * float(i) / n, down))
		rows.push_back(row); uvs.push_back(ur)
	kf.grid(rows, func(r: int, c: int) -> Color:
		var f := float(r) / (m - 1); var u := float(c % n) / n * streams
		var w := pow(0.5 + 0.5 * cos(TAU * u), 2.0) * lerpf(0.55, 1.0, _h(floorf(u + 0.5), sd))   # (1 in a stream's middle)
		var a := lerpf(0.03, lerpf(0.34, 0.62, f), w) + 0.1 * f * f
		var col := Color(0.78, 0.88, 0.92).lerp(Color(0.94, 0.97, 0.98), f * (0.35 + 0.5 * w))
		return Color(col.r, col.g, col.b, a), uvs)

## the bridge of floating treads from the terrace (x0) up to the deck (x1), z0..z1: the treads on steel brackets, the two
## stringers outside them on their posts
func bridge(x0: float, x1: float, z0: float, z1: float, n: int, y0: float, y1: float) -> void:
	if not live(): return
	var kw := k("wood"); var run := (x0 - x1) / n; var rise := (y1 - y0) / n
	for i in n:
		var t := y0 + (i + 1) * rise; var xa := x0 - (i + 1) * run; var xb := x0 - i * run
		kw.box(Vector3(xa + 0.05, t - 0.6, z0), Vector3(xb - 0.05, t, z1), DECK_C.darkened(0.08 * _h(i, 3.0)), 2, 0.08, Vector2(_h(i) * 9.0, 0.0))
	for zc in [z0 + 0.5, z1 - 0.5]:   # (a stringer under each edge of the treads, each tread on it)
		var ya := y0 + rise * 0.1 / run; var yb := y1 - rise * 0.1 / run
		beam(Vector3(x0 - 0.1, ya - 1.2, zc), Vector3(x1 + 0.1, yb - 1.2, zc), 0.7, 1.2, DECK_DK)
		for px in [-22.0, -29.5]:
			var under: float = y0 + rise * (x0 - px) / run - 1.8
			kw.box(Vector3(px - 0.35, 0.0, zc - 0.35), Vector3(px + 0.35, under, zc + 0.35), DECK_DK.darkened(0.1), 1, 0.08)
			k("stone").box(Vector3(px - 0.7, -0.1, zc - 0.7), Vector3(px + 0.7, 0.3, zc + 0.7), CONCRETE.darkened(0.08), 0, 0.08)

## the big terracotta pot upside down before the bench (its rim on the ground at 'at'): the rim's band, its sides narrowing
## up to its base at h with the drainage hole (a toadstool grows there), moss round its foot
func big_pot(at: Vector3, rim: float, top: float, h: float) -> void:
	if not live(): return
	var kt := k("terracotta"); var c := TERRA_C.darkened(0.03); var rb := rim - 0.05; var rt := top - 0.4
	kt.lathe(at, PackedVector2Array([Vector2(rb - 0.05, 0.0), Vector2(rb, 0.1), Vector2(rb, 1.45), Vector2(rb - 0.13, 1.6), Vector2(rb - 0.33, 1.62), Vector2(rb - 0.5, 3.5), Vector2(rt + 0.22, 7.5), Vector2(rt + 0.08, h - 0.12), Vector2(rt, h)]), c, 36)
	kt.disc(at + Vector3(0, h, 0), rt, c.darkened(0.05), 36, 0.55)
	kt.lathe(at + Vector3(0, h - 0.5, 0), PackedVector2Array([Vector2(0.55, 0.5), Vector2(0.55, 0.0)]), c.darkened(0.45), 12)
	kt.disc(at + Vector3(0, h - 0.5, 0), 0.55, Color(0.18, 0.12, 0.1), 12)
	var kl := k("leaf")
	for q in 9:
		var a := TAU * q / 9.0 + 0.3; var p := at + Vector3(cos(a) * (rb + 0.3), 0.05, sin(a) * (rb + 0.3))
		_blob(kl, p, Vector3(lerpf(0.6, 1.3, _h(q, 2.0)), 0.22, lerpf(0.5, 0.9, _h(q, 3.0))), Color("5a7a32").lerp(Color("7c8a3a"), _h(q, 4.0)), q, 8, 4, 0.25)

# ---------------- east: the shed, the bed, the roses ----------------
## the tool shed x0..x1, z0..z1, its lid at y: sage green shiplap on a dark body, cream corner boards, a lid of roofing felt
## over a cream fascia; two ledged and braced doors on its south face with strap hinges and a padlock, a window on its north
func shed(x0: float, z0: float, x1: float, z1: float, y: float) -> void:
	if not live(): return
	var kw := k("wood"); var dark := Color("2b3029")
	kw.box(Vector3(x0 + 0.02, 0.0, z0 + 0.02), Vector3(x1 - 0.02, y - 0.3, z1 - 0.02), dark, 0, 0.0, Vector2.ZERO, 4 | 8)
	var nb := 10; var bh := (y - 0.3) / nb
	for i in nb:
		var ya := i * bh + 0.07; var yb := (i + 1) * bh; var c := SHED_C.darkened(0.05 * _h(i, 2.0)); var o := Vector2(_h(i) * 9.0, 0.0)
		kw.box(Vector3(x0, ya, z0 - 0.2), Vector3(x1, yb, z0), c, 0, 0.04, o, 16)
		kw.box(Vector3(x0, ya, z1), Vector3(48.0, yb, z1 + 0.2), c, 0, 0.04, o, 32); kw.box(Vector3(62.0, ya, z1), Vector3(x1, yb, z1 + 0.2), c, 0, 0.04, o, 32)
		kw.box(Vector3(x0 - 0.2, ya, z0), Vector3(x0, yb, z1), c, 2, 0.04, o, 1); kw.box(Vector3(x1, ya, z0), Vector3(x1 + 0.2, yb, z1), c, 2, 0.04, o, 2)
	var kp := k("paint")
	for cx in [x0, x1]:
		for cz in [z0, z1]:
			var sx := -1.0 if cx == x0 else 1.0; var sz := -1.0 if cz == z0 else 1.0
			kp.box(Vector3(minf(cx, cx + sx * 0.32), 0.0, minf(cz, cz + sz * 0.9)), Vector3(maxf(cx, cx + sx * 0.32), y - 0.3, maxf(cz, cz + sz * 0.9)), CREAM, 1, 0.05)
			kp.box(Vector3(minf(cx, cx + sx * 0.9), 0.0, minf(cz, cz + sz * 0.32)), Vector3(maxf(cx, cx + sx * 0.9), y - 0.3, maxf(cz, cz + sz * 0.32)), CREAM, 1, 0.05)
	# the lid: felt over boards, a cream fascia round its edge
	var e := 0.45
	k("felt").box(Vector3(x0 - e, y - 0.3, z0 - e), Vector3(x1 + e, y, z1 + e), Color(0.95, 0.95, 0.95), 0, 0.04)
	kp.box(Vector3(x0 - e - 0.05, y - 0.85, z0 - e - 0.05), Vector3(x1 + e + 0.05, y - 0.3, z0 - e + 0.25), CREAM.darkened(0.05), 0, 0.04)
	kp.box(Vector3(x0 - e - 0.05, y - 0.85, z1 + e - 0.25), Vector3(x1 + e + 0.05, y - 0.3, z1 + e + 0.05), CREAM.darkened(0.05), 0, 0.04)
	kp.box(Vector3(x0 - e - 0.05, y - 0.85, z0 - e), Vector3(x0 - e + 0.25, y - 0.3, z1 + e), CREAM.darkened(0.05), 2, 0.04)
	kp.box(Vector3(x1 + e - 0.25, y - 0.85, z0 - e), Vector3(x1 + e + 0.05, y - 0.3, z1 + e), CREAM.darkened(0.05), 2, 0.04)
	_shed_doors(48.0, 62.0, z1, 9.2)
	_shed_window(44.0, 52.0, z0, 4.6, 8.4)
## the shed's doors x0..x1 on its south face (z), up to 'top': boards on ledges and braces, the strap hinges, the hasp and padlock
func _shed_doors(x0: float, x1: float, z: float, top: float) -> void:
	var kw := k("wood"); var kp := k("paint"); var xm := (x0 + x1) / 2.0; var c := SHED_C.lightened(0.04)
	kp.box(Vector3(x0 - 0.7, 0.0, z), Vector3(x0, top + 0.7, z + 0.42), CREAM, 1, 0.05); kp.box(Vector3(x1, 0.0, z), Vector3(x1 + 0.7, top + 0.7, z + 0.42), CREAM, 1, 0.05)
	kp.box(Vector3(x0 - 0.7, top, z), Vector3(x1 + 0.7, top + 0.7, z + 0.42), CREAM, 0, 0.05)
	kw.box(Vector3(x0, 0.0, z), Vector3(x1, top, z + 0.12), Color("1f231e"))
	for leaf in [[x0, xm - 0.04], [xm + 0.04, x1]]:
		var a: float = leaf[0]; var b: float = leaf[1]; var nbd := 7; var w := (b - a) / nbd
		for j in nbd: kw.box(Vector3(a + j * w + 0.03, 0.15, z + 0.12), Vector3(a + (j + 1) * w - 0.03, top - 0.08, z + 0.34), c.darkened(0.05 * _h(j, a)), 1, 0.05, Vector2(_h(j, a) * 6.0, 0.0))
		for ly in [1.3, top - 1.6]: kw.box(Vector3(a + 0.3, ly, z + 0.34), Vector3(b - 0.3, ly + 0.9, z + 0.56), c.darkened(0.1), 0, 0.06)
		var s := 1.0 if a < xm else -1.0
		var p0 := Vector3(a + 0.6 if s > 0.0 else b - 0.6, 2.25, z + 0.45); var p1 := Vector3(b - 0.6 if s > 0.0 else a + 0.6, top - 1.65, z + 0.45)
		var d := p1 - p0; var L := d.length()
		xf = Transform3D(Basis(Vector3.BACK, atan2(d.y, d.x)), (p0 + p1) * 0.5)
		k("wood").box(Vector3(-L / 2.0, -0.4, -0.1), Vector3(L / 2.0, 0.4, 0.1), c.darkened(0.1), 0, 0.05)
		_un()
		var hx := a if s > 0.0 else b
		for hy in [1.75, top - 1.15]:   # strap hinges on its outer edge
			k("metal").box(Vector3(minf(hx, hx + s * 3.2), hy - 0.22, z + 0.56), Vector3(maxf(hx, hx + s * 3.2), hy + 0.22, z + 0.64), Color("232425"), 0, 0.04)
			k("metal").cyl(Vector3(hx, hy - 0.4, z + 0.55), 0.14, 0.14, 0.8, Color("232425"), 6)
	k("metal").box(Vector3(xm - 1.2, 5.0, z + 0.34), Vector3(xm + 0.2, 5.5, z + 0.42), Color("2b2c2e"), 0, 0.03)
	k("brass").box(Vector3(xm - 0.5, 3.9, z + 0.42), Vector3(xm + 0.5, 4.8, z + 0.72), RoomArt.BRASS, 0, 0.08)
	k("metal").tube(PackedVector3Array([Vector3(xm - 0.3, 4.8, z + 0.57), Vector3(xm - 0.3, 5.25, z + 0.57), Vector3(xm + 0.3, 5.25, z + 0.57), Vector3(xm + 0.3, 4.8, z + 0.57)]), 0.07, Color("c8cacc"), 6)
## the shed's window x0..x1 on its north face (z), y0..y1: its cream frame and bars, the dark glass, its sill
func _shed_window(x0: float, x1: float, z: float, y0: float, y1: float) -> void:
	var kp := k("paint"); var xm := (x0 + x1) / 2.0; var ym := (y0 + y1) / 2.0
	k("glass").quad(Vector3(x1, y0, z - 0.22), Vector3(x0, y0, z - 0.22), Vector3(x0, y1, z - 0.22), Vector3(x1, y1, z - 0.22), Vector3.FORWARD, Color("26323a"))
	for b in [[x0 - 0.5, x0], [x1, x1 + 0.5], [xm - 0.15, xm + 0.15]]: kp.box(Vector3(b[0], y0 - 0.5, z - 0.5), Vector3(b[1], y1 + 0.5, z - 0.2), CREAM, 1, 0.05)
	for b in [[y0 - 0.5, y0], [y1, y1 + 0.5], [ym - 0.15, ym + 0.15]]: kp.box(Vector3(x0, b[0], z - 0.5), Vector3(x1, b[1], z - 0.2), CREAM, 0, 0.05)
	kp.box(Vector3(x0 - 0.8, y0 - 0.85, z - 0.9), Vector3(x1 + 0.8, y0 - 0.5, z - 0.2), CREAM.darkened(0.05), 0, 0.06)

## a plank with cleats across it (x0..x1; from z_foot, y_foot up to z_top, y_top): three boards side by side along it, a cleat
## at the front of each of the n treads its colliders are (their tops the treads' tops), its foot on a stop, steel brackets
## where it lies along the shed's wall
func cleat_plank(x0: float, x1: float, z_foot: float, z_top: float, y_foot: float, y_top: float, n: int) -> void:
	if not live(): return
	var d := Vector3(0.0, y_top - y_foot, z_top - z_foot); var L := d.length(); var dz := d / L
	var w := x1 - x0; var run := (z_foot - z_top) / n; var rise := (y_top - y_foot) / n
	xf = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, -dz.z, dz.y), dz), Vector3((x0 + x1) / 2.0, y_foot, z_foot))
	for j in 3:
		var a := -w / 2.0 + j * w / 3.0 + 0.05; var b := a + w / 3.0 - 0.1
		k("wood").box(Vector3(a, -0.3, -0.35), Vector3(b, 0.25, L + 0.35), CEDAR.darkened(0.08 * _h(j, z_foot)), 2, 0.08, Vector2(_h(j) * 9.0, 0.0))
	_un()
	var kw := k("wood")
	for i in n:
		var zf := z_foot - i * run; var t := y_foot + (i + 1) * rise
		kw.box(Vector3(x0 + 0.25, t - 0.45, zf - 0.5), Vector3(x1 - 0.25, t, zf - 0.02), CEDAR_DK.darkened(0.05 * _h(i, z_top)), 0, 0.07)
	if y_foot < 0.1: kw.box(Vector3(x0 - 0.2, 0.0, z_foot), Vector3(x1 + 0.2, 0.4, z_foot + 0.7), CEDAR_DK, 0, 0.08)
	if absf(x1 - float(ToyYard.SHED[0])) < 0.1:
		for f in [0.35, 0.6, 0.85]:
			var p := Vector3(x1, y_foot + (y_top - y_foot) * f, z_foot + (z_top - z_foot) * f)
			k("metal").box(p + Vector3(-0.5, -0.5, -0.3), p + Vector3(0.05, 0.05, 0.3), Color("2b2c2e"), 0, 0.03)

## the seed tray on the shed's lid, lo..hi: black plastic cells, soil in each, a seedling in each
func seed_tray(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var kp := k("plastic"); var blk := Color("222325")
	kp.box(lo, Vector3(hi.x, lo.y + 0.12, hi.z), blk)
	for e in [[lo.x, lo.x + 0.1, lo.z, hi.z], [hi.x - 0.1, hi.x, lo.z, hi.z], [lo.x, hi.x, lo.z, lo.z + 0.1], [lo.x, hi.x, hi.z - 0.1, hi.z]]: kp.box(Vector3(e[0], lo.y, e[2]), Vector3(e[1], hi.y, e[3]), blk, 0, 0.03)
	var nx := 4; var nz := 6; var cw := (hi.x - lo.x - 0.2) / nx; var cd := (hi.z - lo.z - 0.2) / nz
	for i in range(1, nx): kp.box(Vector3(lo.x + 0.1 + i * cw - 0.04, lo.y, lo.z + 0.1), Vector3(lo.x + 0.1 + i * cw + 0.04, hi.y - 0.05, hi.z - 0.1), blk)
	for j in range(1, nz): kp.box(Vector3(lo.x + 0.1, lo.y, lo.z + 0.1 + j * cd - 0.04), Vector3(hi.x - 0.1, hi.y - 0.05, lo.z + 0.1 + j * cd + 0.04), blk)
	k("soil").quad(Vector3(lo.x + 0.1, hi.y - 0.2, lo.z + 0.1), Vector3(hi.x - 0.1, hi.y - 0.2, lo.z + 0.1), Vector3(hi.x - 0.1, hi.y - 0.2, hi.z - 0.1), Vector3(lo.x + 0.1, hi.y - 0.2, hi.z - 0.1), Vector3.UP, Color(0.72, 0.7, 0.66), Vector2(lo.x, lo.z), Vector2(hi.x, lo.z), Vector2(hi.x, hi.z), Vector2(lo.x, hi.z))
	var kl := k("leaf", true)
	for i in nx:
		for j in nz:
			var c := Vector3(lo.x + 0.1 + (i + 0.5) * cw, hi.y - 0.2, lo.z + 0.1 + (j + 0.5) * cd); var hgt := lerpf(0.35, 0.7, _h(i, j))
			kl.tube(PackedVector3Array([c, c + Vector3(0.03, hgt, 0.02)]), 0.03, Color("9cc46a"), 3)
			var a := TAU * _h(j, i)
			for sg in [-1.0, 1.0]: _leaf(kl, c + Vector3(0.03, hgt, 0.02), Vector3(cos(a) * sg, 0.35, sin(a) * sg), Vector3.UP, 0.32, Color("8fc45a"), OVAL, true, 0.1)
## a trowel lying at 'at', its blade toward dir: the steel blade, its shank, the wooden handle and its ferrule
func trowel(at: Vector3, dir: Vector3) -> void:
	if not live(): return
	xf = Transform3D(Basis(Vector3.UP, atan2(-dir.z, dir.x)), at)
	var ks := k("steel"); var st := Color("b9bec0")
	var blade := PackedVector2Array([Vector2(0.0, -0.46), Vector2(1.1, -0.42), Vector2(1.8, 0.0), Vector2(1.1, 0.42), Vector2(0.0, 0.46)])
	for i in blade.size():
		var a := blade[i]; var b := blade[(i + 1) % blade.size()]
		ks.tri(Vector3(0.7, 0.12, 0.0), Vector3(a.x, 0.06 + 0.1 * a.y * a.y, a.y), Vector3(b.x, 0.06 + 0.1 * b.y * b.y, b.y), Vector3.UP, st)
	ks.tube(PackedVector3Array([Vector3(0.1, 0.1, 0.0), Vector3(-0.25, 0.28, 0.0), Vector3(-0.55, 0.3, 0.0)]), 0.06, st.darkened(0.2), 6)
	k("brass").tube(PackedVector3Array([Vector3(-0.5, 0.3, 0.0), Vector3(-0.75, 0.3, 0.0)]), 0.19, RoomArt.BRASS, 10, true)
	k("wood").tube(PackedVector3Array([Vector3(-0.75, 0.3, 0.0), Vector3(-1.4, 0.3, 0.0), Vector3(-2.1, 0.3, 0.0)]), PackedFloat32Array([0.19, 0.23, 0.2]), Color("8a4f2a"), 12, true)
	_un()

## the raised vegetable bed x0..x1, z0..z1 (its soil at y, its frame up to rim, t thick): weathered sleepers three high, posts
## at its corners, the soil in drills, lettuces, cabbages and carrots in rows (clear of the roses, the tomatoes and the ways in)
func veg_bed(x0: float, z0: float, x1: float, z1: float, y: float, rim: float, t: float) -> void:
	if not live(): return
	var kw := k("wood"); var col := Color("8c7d6a")
	for j in 3:
		var ya := rim * j / 3.0; var yb := rim * (j + 1) / 3.0 - 0.05; var c := col.darkened(0.1 * _h(j, 1.0)); var o := Vector2(_h(j) * 7.0, 0.0)
		kw.box(Vector3(x0, ya, z0), Vector3(x1, yb, z0 + t), c, 0, 0.12, o); kw.box(Vector3(x0, ya, z1 - t), Vector3(x1, yb, z1), c, 0, 0.12, o)
		kw.box(Vector3(x0, ya, z0 + t), Vector3(x0 + t, yb, z1 - t), c, 2, 0.12, o); kw.box(Vector3(x1 - t, ya, z0 + t), Vector3(x1, yb, z1 - t), c, 2, 0.12, o)
	for cx in [x0 - 0.1, x1 - 0.8]:
		for cz in [z0 - 0.1, z1 - 0.8]: kw.box(Vector3(cx, 0.0, cz), Vector3(cx + 0.9, rim + 0.3, cz + 0.9), col.darkened(0.2), 1, 0.12)
	# its soil, raked into drills along x
	var rows := []; var uvs := []; var sx := x0 + t; var sz := z0 + t; var ex := x1 - t; var ez := z1 - t; var nxs := 36; var nzs := 15
	for j in nzs + 1:
		var row := PackedVector3Array(); var ur := PackedVector2Array(); var z := sz + (ez - sz) * j / nzs
		for i in nxs + 1:
			var x := sx + (ex - sx) * i / nxs; row.push_back(Vector3(x, y - 0.05 + 0.06 * sin(z * 1.6) + 0.03 * sin(x * 0.9 + z), z)); ur.push_back(Vector2(x, z))
		rows.push_back(row); uvs.push_back(ur)
	k("soil").grid(rows, func(_r: int, _c: int) -> Color: return Color(0.66, 0.6, 0.55), uvs)
	for p in [[39.0, 13.0], [42.5, 13.5], [46.0, 13.0], [39.5, 17.0], [43.0, 17.5], [46.5, 17.0], [48.5, 8.6], [56.0, 15.5]]: _lettuce(Vector3(p[0], y, p[1]), 1.25, p[0] + p[1], int(p[0]) % 3 == 0)
	for p in [[36.8, 17.0], [57.0, 9.0], [57.5, 12.6]]: _cabbage(Vector3(p[0], y, p[1]), 1.6, p[0] * p[1])
	for i in 9: _carrots(Vector3(36.0 + i * 1.55, y, 20.4), i + 0.5)
	for i in 5: _carrots(Vector3(48.0 + i * 1.5, y, 21.0 - 0.4 * (i % 2)), i + 3.5)
## a lettuce: its heart, rings of frilled leaves round it (red-tipped, sometimes)
func _lettuce(c: Vector3, r: float, sd: float, red: bool) -> void:
	var kl := k("leaf"); var g := Color("7fb452"); var tip := Color("9a3a48") if red else Color("96c660")   # (a shade under a pale lettuce's: in the sun one at your feet came out near white)
	kl.ball(c + Vector3(0, r * 0.35, 0), Vector3(r * 0.38, r * 0.34, r * 0.38), g.lightened(0.05), 10, 6)
	for ring in 3:
		var n := 6 + ring * 2; var lift := 1.2 - ring * 0.35; var s := r * (0.62 + ring * 0.22)
		for q in n:
			var a := TAU * q / n + ring * 0.5 + _h(q, sd) * 0.4; var d := Vector3(cos(a), lift, sin(a)).normalized()
			_leaf(kl, c + Vector3(cos(a) * 0.15, 0.08, sin(a) * 0.15), d, Vector3(0, 1, 0) - d * 0.3, s, g.lerp(tip, 0.3 + 0.2 * ring) if red else g.darkened(0.08 * ring), ROUNDL, true, 0.16, 1.15)
## a cabbage: its blue-green head, its big outer leaves cupped round it
func _cabbage(c: Vector3, r: float, sd: float) -> void:
	var kl := k("leaf"); var g := Color("7fa48a")
	kl.ball(c + Vector3(0, r * 0.5, 0), Vector3(r * 0.52, r * 0.48, r * 0.52), g.lightened(0.12), 12, 8)
	for q in 9:
		var a := TAU * q / 9.0 + _h(q, sd) * 0.3; var d := Vector3(cos(a), 0.55 + 0.3 * _h(q, sd + 1.0), sin(a)).normalized()
		_leaf(kl, c + Vector3(cos(a) * 0.25, 0.1, sin(a) * 0.25), d, Vector3(0, 1, 0) - d * 0.5, r * lerpf(0.95, 1.2, _h(q, sd + 2.0)), g.darkened(0.08 * _h(q, sd)), ROUNDL, true, 0.2, 1.1)
## carrots: their feathery tops, the orange shoulder of each at the soil
func _carrots(c: Vector3, sd: float) -> void:
	var kl := k("leaf")
	k("plastic").cyl(c - Vector3(0, 0.05, 0), 0.2, 0.15, 0.14, Color("e2711d"), 8, true)
	for q in 9:
		var a := TAU * _h(q, sd); var lean := Vector3(cos(a), 0.0, sin(a)) * lerpf(0.15, 0.5, _h(q, sd + 1.0)); var hh := lerpf(1.6, 2.6, _h(q, sd + 2.0))
		var tip := c + lean * hh + Vector3(0, hh, 0)
		kl.tube(PackedVector3Array([c + Vector3(0, 0.08, 0), tip]), 0.03, Color("4f8a34"), 3)
		for j in 3:
			var p := c.lerp(tip, 0.45 + j * 0.2) + Vector3(0, 0.08, 0); var side := lean.cross(Vector3.UP).normalized() if lean.length() > 0.01 else Vector3.RIGHT
			for sg in [-1.0, 1.0]: _leaf(kl, p, side * sg + Vector3(0, 0.6, 0), Vector3.UP, 0.42, Color("5a9a3a").lightened(0.05 * j), BLADE, true, 0.0, 0.9)

## tomatoes on their canes (each at 'p' on the soil, the cane h tall): the cane, the stem tied up it, its leaves, trusses of
## fruit red and green
func tomatoes(arr: Array, h: float) -> void:
	if not live(): return
	for p: Vector3 in arr:
		var sd := p.x * 0.7 + p.z; var kl := k("leaf")
		k("wood").cyl(p - Vector3(0, 0.3, 0), 0.22, 0.17, h + 0.3, Color("c9b27a"), 8, true)
		for j in 5: k("wood").cyl(p + Vector3(0, 1.0 + j * 1.8, 0), 0.25, 0.25, 0.12, Color("b39a62"), 8, false)
		var path := PackedVector3Array()
		for j in 13: var t := j / 12.0; var a := t * TAU * 1.3 + sd; path.push_back(p + Vector3(cos(a) * 0.38, t * (h - 0.7), sin(a) * 0.38))
		kl.tube(path, 0.11, Color("4f7a34"), 5)
		for j in 3: k("rope").tube(PackedVector3Array([path[3 + j * 3] + Vector3(-0.35, 0, -0.35), path[3 + j * 3] + Vector3(0.35, 0, -0.35), path[3 + j * 3] + Vector3(0.35, 0, 0.35)]), 0.05, ROPE_C, 4)
		for j in 11:
			var base := path[1 + j]; var a := TAU * _h(j, sd); var d := Vector3(cos(a), 0.12, sin(a)); var side := d.cross(Vector3.UP).normalized()
			var stalk := PackedVector3Array([base, base + d * 1.0 + Vector3(0, 0.25, 0), base + d * 2.0 - Vector3(0, 0.2, 0)])
			kl.tube(stalk, 0.04, Color("4f7a34"), 3)
			for q in 5:
				var f := (q + 1) / 5.5; var sp := stalk[0].lerp(stalk[1], minf(f * 2.0, 1.0)).lerp(stalk[2], maxf(f * 2.0 - 1.0, 0.0))
				_leaf(kl, sp, side * (1.0 if q % 2 else -1.0) + d * 0.4 + Vector3(0, -0.15, 0), Vector3.UP, 0.62 - q * 0.05, Color("4d8a36").darkened(0.08 * _h(q, j)), OVAL, true, 0.08)
			_leaf(kl, stalk[2], d, Vector3.UP, 0.6, Color("4d8a36"), OVAL, true, 0.08)
		for tr in 4:
			var a := TAU * _h(tr, sd + 2.0); var at := path[2 + tr * 2] + Vector3(cos(a) * 0.75, -0.35, sin(a) * 0.75)
			for q in 5:
				var fc := at + Vector3(cos(q * 1.3) * 0.38, -0.25 * (q % 3), sin(q * 1.3) * 0.38); var ripe := _h(q, tr + sd)
				var col := Color("8cbf4a").lerp(Color("e8502a"), 1.0 if ripe > 0.45 else ripe * 1.2).lerp(Color("cc2a1e"), 0.6 if ripe > 0.75 else 0.0)
				kl.ball(fc, Vector3(0.36, 0.31, 0.36), col, 10, 7)
				for s in 5: _leaf(kl, fc + Vector3(0, 0.27, 0), Vector3(cos(TAU * s / 5.0), 0.2, sin(TAU * s / 5.0)), Vector3.UP, 0.22, Color("4f7a34"), BLADE, true)

## the roses in the bed (each at its place, r round): thorny canes, their leaves, their blooms; the two by the fence climbing a
## fan trellis
func roses(arr: Array, r: float, y: float) -> void:
	if not live(): return
	for idx in arr.size():
		var q: Vector2 = arr[idx]; var c := Vector3(q.x, y, q.y); var climb := q.x > 60.0; var sd := q.x * 0.3 + q.y
		var kl := k("leaf"); var cane := Color("4c6a2e"); var bloom := Color("b81c34") if idx == 2 else Color("e47a98")
		if climb: _trellis(Vector3(65.2, y, q.y), sd)
		for j in 7:
			var a := TAU * j / 7.0 + sd; var d := Vector3(cos(a), 0.0, sin(a)); var path := PackedVector3Array()
			var tall := lerpf(10.0, 15.0, _h(j, sd)) if climb else lerpf(4.6, 6.8, _h(j, sd))
			for k2 in 6:
				var t := k2 / 5.0; var p := c + d * r * 0.25 * t + Vector3(0, tall * t, 0)
				if climb: p = p.lerp(Vector3(65.0, y + tall * t, q.y + d.z * 4.5 * t), t * 0.8)
				else: p += d * r * 0.75 * t * t
				path.push_back(p)
			kl.tube(path, PackedFloat32Array([0.13, 0.11, 0.09, 0.075, 0.06, 0.045]), cane, 5)
			for th in 9:   # its thorns
				var f := 0.08 + th * 0.1; var k0 := int(f * 5.0); var p := path[k0].lerp(path[mini(k0 + 1, 5)], f * 5.0 - k0)
				var b := TAU * _h(th, sd + j); var o := Vector3(cos(b), 0.0, sin(b)) * 0.1
				_t3(kl, p + o + Vector3(0, 0.08, 0), p + o - Vector3(0, 0.08, 0), p + o * 3.0 + Vector3(0, 0.05, 0), o.normalized(), Color("7a5a3a"), Color("7a5a3a"), Color("c8b48a"))
			for lf in 6:   # its leaves: five leaflets on a stalk
				var f := 0.3 + lf * 0.12; var k0 := int(f * 5.0); var p := path[mini(k0, 5)].lerp(path[mini(k0 + 1, 5)], f * 5.0 - k0)
				var b := TAU * _h(lf, sd + j * 3.0); var dd := Vector3(cos(b), 0.2, sin(b)); var side := dd.cross(Vector3.UP).normalized()
				for q2 in 5:
					var off := dd * (0.25 + 0.22 * (q2 / 2)) + side * (0.0 if q2 == 0 else (0.18 if q2 % 2 else -0.18))
					_leaf(kl, p + off, dd + side * (0.0 if q2 == 0 else (0.6 if q2 % 2 else -0.6)), Vector3.UP, 0.42, Color("2f5a2a").lerp(Color("4a7a36"), _h(q2, lf + j)), OVAL, true, 0.06)
			_rose(path[5] + Vector3(0, 0.15, 0), 0.6 if climb else 0.75, bloom.lightened(0.08 * _h(j, sd)), sd + j)
			if j % 2 == 0: _rose(path[3] + d * 0.4, 0.55, bloom, sd + j + 9.0)
## a rose in bloom at 'at', s big: its petals in rings round its bud, cupped, the outer ones opening out
func _rose(at: Vector3, s: float, col: Color, sd: float) -> void:
	var kl := k("leaf")
	kl.ball(at + Vector3(0, s * 0.15, 0), Vector3(s * 0.22, s * 0.28, s * 0.22), col.darkened(0.2), 8, 5)
	for ring in 3:
		var n := 5 + ring; var open := 0.9 - ring * 0.28
		for q in n:
			var a := TAU * q / n + ring * 0.6 + sd; var d := Vector3(cos(a), open, sin(a)).normalized()
			_leaf(kl, at + Vector3(cos(a) * 0.05, 0.0, sin(a) * 0.05), d, Vector3(0, 1, 0) - d * 0.6, s * (0.45 + ring * 0.12), col.darkened(0.12 * (2 - ring)), PETAL, true, 0.22)
	for q in 5: _leaf(kl, at - Vector3(0, 0.05, 0), Vector3(cos(TAU * q / 5.0 + sd), -0.4, sin(TAU * q / 5.0 + sd)), Vector3.UP, s * 0.4, Color("3a6a2a"), BLADE, true)
## a fan trellis of laths against the fence, its foot in the bed at 'foot'
func _trellis(foot: Vector3, sd: float) -> void:
	var c := Color("b9a487")
	for j in 7:
		var f := (j - 3) / 3.0; var top := foot + Vector3(0, 17.0 - absf(f) * 2.0, f * 5.5)
		beam(foot + Vector3(0, 0.2, f * 0.4), top, 0.18, 0.4, c.darkened(0.05 * _h(j, sd)))
	for hy in [6.0, 10.5, 14.5]:
		var w: float = 0.4 + 5.1 * hy / 17.0
		beam(foot + Vector3(0.12, hy, -w), foot + Vector3(0.12, hy, w), 0.15, 0.35, c.darkened(0.08))

## the plant stand from the lawn up to the bed (x0..x1; from z_foot up to z_top, n treads): slatted treads on two leaning
## frames, a little pot at the east end of each with a pansy or a seedling in it
func plant_stand(x0: float, x1: float, z_foot: float, z_top: float, n: int, top: float) -> void:
	if not live(): return
	var kw := k("wood"); var run := (z_foot - z_top) / n; var rise := top / n
	for i in n:
		var t := (i + 1) * rise; var za := z_foot - (i + 1) * run; var zb := z_foot - i * run
		for s in 3:
			var sa := za + 0.04 + s * (run - 0.08) / 3.0
			kw.box(Vector3(x0 + 0.05, t - 0.45, sa), Vector3(x1 - 0.05, t, sa + (run - 0.08) / 3.0 - 0.1), PINE.darkened(0.08 * _h(i, s)), 0, 0.05)
		var pc := Vector3(x1 - 0.75, t, (za + zb) / 2.0)
		_pot_shell(k("terracotta"), pc, 0.55, 1.1, false, TERRA_C.darkened(0.06 * _h(i, 5.0)))
		k("soil").disc(pc + Vector3(0, 0.96, 0), 0.5, Color(0.75, 0.72, 0.68), 10)
		var kl := k("leaf", true); var fc: Color = [Color("6a3fa0"), Color("f2c230"), Color("e8e4f0"), Color("c43a6a")][i % 4]
		for q in 5: _leaf(kl, pc + Vector3(0, 1.0, 0), Vector3(cos(TAU * q / 5.0 + i), 0.5, sin(TAU * q / 5.0 + i)), Vector3.UP, 0.34, Color("4f8a34"), OVAL, true, 0.05)
		if i % 3 != 2:
			for q in 5: _leaf(kl, pc + Vector3(0, 1.28, 0), Vector3(cos(TAU * q / 5.0), 0.25, sin(TAU * q / 5.0)), Vector3(0, 1, -0.4), 0.3, fc, ROUNDL, true, 0.04)
			kl.ball(pc + Vector3(0, 1.3, 0), Vector3(0.07, 0.05, 0.07), Color("f0d040"), 5, 3)
	for sx in [x0 + 0.15, x1 - 0.15]: beam(Vector3(sx, 0.0, z_foot + 0.2), Vector3(sx, top + 0.45, z_top - 0.1), 0.3, 0.6, PINE.darkened(0.2))

## the bricks stacked as steps from the bed's north side (z0) up to the shed (z1), x0..x1: layer on layer of brick pavers,
## each layer laid the other way to the one under it, each brick a shade of its own
func brick_steps(x0: float, x1: float, z0: float, z1: float, n: int, y: float, top: float) -> void:
	if not live(): return
	var kt := k("terracotta"); var kr := (z0 - z1) / n; var rise := (top - y) / n; var layers := roundi(top / rise)
	var reds := [Color("bf8a7c"), Color("c99886"), Color("b27f72"), Color("d0a08c"), Color("b88576")]   # (over terracotta's own orange: brick reds and browns, a shade under a pot's: in the sun the pots' tint made them an orange no brick is)
	for j in layers:
		var ya := j * rise; var yb := ya + rise
		var i0 := maxi(0, ceili((yb - y) / rise - 1.0 - 0.001)); var front := z0 - i0 * kr
		var along_z := j % 2 == 0
		var bl := 3.6; var bw := 2.0
		if along_z:
			for col in 3:
				var xa := x0 + col * bw; var zs := z1 - (bl * 0.5 if col % 2 else 0.0)
				while zs < front - 0.01:
					var za := maxf(zs, z1); var zb := minf(zs + bl, front)
					if zb - za > 0.2: kt.box(Vector3(xa + 0.03, ya + 0.02, za + 0.03), Vector3(xa + bw - 0.03, yb, zb - 0.03), reds[(col + j * 3 + int(zs)) % 5], 0, 0.06)
					zs += bl
		else:
			var zs := z1
			var row := 0
			while zs < front - 0.01:
				var za := zs; var zb := minf(zs + 1.75, front); var xs := x0 - (bl * 0.5 if row % 2 else 0.0)
				while xs < x1 - 0.01:
					var xa := maxf(xs, x0); var xb := minf(xs + bl, x1)
					if xb - xa > 0.2 and zb - za > 0.2: kt.box(Vector3(xa + 0.03, ya + 0.02, za + 0.03), Vector3(xb - 0.03, yb, zb - 0.03), reds[(row + j * 2 + int(xs)) % 5], 0, 0.06)
					xs += bl
				zs += 1.75; row += 1

# ---------------- south: the sandbox, the lawn's things, the house's step ----------------
const MAPLE := [Vector2(0, 0.05), Vector2(-0.12, 0.12), Vector2(-0.38, 0.1), Vector2(-0.3, 0.25), Vector2(-0.5, 0.42), Vector2(-0.32, 0.48), Vector2(-0.36, 0.66), Vector2(-0.16, 0.6), Vector2(0, 0.98), Vector2(0.16, 0.6), Vector2(0.36, 0.66), Vector2(0.32, 0.48), Vector2(0.5, 0.42), Vector2(0.3, 0.25), Vector2(0.38, 0.1), Vector2(0.12, 0.12)]
## the sand's rise over its level at (x, z): ripples where hands raked it, a heap, a hollow dug and its sand round it (none
## where the castle and the bucket stand)
static func _sand_h(x: float, z: float) -> float:
	var h := 0.03 * sin(x * 1.7 + z * 0.4) * sin(z * 1.3 - x * 0.2)
	h += 0.14 * exp(-Vector2(x + 62.5, z - 46.0).length_squared() / 5.0)
	var d := Vector2(x + 51.0, z - 47.0).length()
	return h - 0.16 * exp(-d * d / 1.6) + 0.08 * exp(-pow(d - 1.9, 2.0) / 0.4)
## the sandbox x0..x1, z0..z1: its frame of pine boards (rim high, 0.6 thick) with a seat across each corner, the sand in it at
## y, a little of it spilt on the lawn
func sandbox(x0: float, z0: float, x1: float, z1: float, rim: float, y: float) -> void:
	if not live(): return
	var kw := k("wood"); var t := 0.6
	for e in [[x0, z0, x1, z0 + t, 0], [x0, z1 - t, x1, z1, 0], [x0, z0 + t, x0 + t, z1 - t, 2], [x1 - t, z0 + t, x1, z1 - t, 2]]:
		kw.box(Vector3(e[0], 0.0, e[1]), Vector3(e[2], rim, e[3]), PINE.darkened(0.08 + 0.1 * _h(e[0], e[1])), e[4], 0.08, Vector2(_h(e[1], e[0]) * 7.0, 0.0))
	for cx in [x0, x1]:
		for cz in [z0, z1]:
			var sx := 1.0 if cx == x0 else -1.0; var sz := 1.0 if cz == z0 else -1.0; var L := 2.8; var hy := rim + 0.14
			var a := Vector3(cx, hy, cz); var b := Vector3(cx + sx * L, hy, cz); var c := Vector3(cx, hy, cz + sz * L); var col := PINE.darkened(0.03)
			kw.tri(a, b, c, Vector3.UP, col, Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z))
			kw.quad(b, c, c - Vector3(0, 0.14, 0), b - Vector3(0, 0.14, 0), Vector3(sx, 0, sz).normalized(), col.darkened(0.15), Vector2(0, b.y), Vector2(L * 1.41, b.y), Vector2(L * 1.41, rim), Vector2(0, rim))
			kw.quad(a, b, b - Vector3(0, 0.14, 0), a - Vector3(0, 0.14, 0), Vector3(0, 0, -sz), col.darkened(0.1))
			kw.quad(a, c, c - Vector3(0, 0.14, 0), a - Vector3(0, 0.14, 0), Vector3(-sx, 0, 0), col.darkened(0.1))
	var sx0 := x0 + t; var sz0 := z0 + t; var ex := x1 - t; var ez := z1 - t; var nx := 26; var nz := 28; var rows := []; var uvs := []
	for j in nz + 1:
		var row := PackedVector3Array(); var ur := PackedVector2Array(); var z := lerpf(sz0, ez, float(j) / nz)
		for i in nx + 1:
			var x := lerpf(sx0, ex, float(i) / nx); row.push_back(Vector3(x, y + _sand_h(x, z), z)); ur.push_back(Vector2(x, z))
		rows.push_back(row); uvs.push_back(ur)
	k("sand").grid(rows, func(r: int, c: int) -> Color:
		var x := lerpf(sx0, ex, float(c) / nx); var z := lerpf(sz0, ez, float(r) / nz)
		var damp := clampf(1.0 - Vector2(x + 51.0, z - 47.0).length() / 2.6, 0.0, 1.0)
		return SAND_C.darkened(0.05 * _h(c, r)).lerp(Color(0.78, 0.72, 0.64), damp * 0.7), uvs)
	var was := region; region = "floor"
	for i in 6:   # (spilt over its edge onto the lawn)
		var c := Vector3(lerpf(x0 + 2.0, x1 - 2.0, _h(i, 1.0)), 0.015, z1 + 0.4 + 1.2 * _h(i, 2.0)) if i < 4 else Vector3(x1 + 0.4 + 1.0 * _h(i, 3.0), 0.015, lerpf(z0 + 2.0, z1 - 2.0, _h(i, 4.0)))
		var poly := PackedVector2Array()
		for q in 9: var a := TAU * q / 9.0; var rr := lerpf(0.4, 1.1, _h(i * 9.0 + q, 5.0)); poly.push_back(Vector2(c.x + cos(a) * rr, c.z + sin(a) * rr * 0.6))
		_flat(k("sand"), poly, c.y + 0.002 * i, Color(0.95, 0.92, 0.86))
	region = was
## a toy bucket on the sand (its foot at 'at', r round at its rim, h tall): blue plastic, ribbed, a rolled rim, its handle down
## against its side, wet sand in it
func bucket(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	var kp := k("plastic"); var col := Color("2f7fd0"); var rr := r * 0.9
	var wall := func(yy: float) -> float: return rr * (0.75 + 0.2 * clampf((yy - 0.08) / (h - 0.33), 0.0, 1.0))
	kp.lathe(at, PackedVector2Array([Vector2(rr * 0.72, 0.0), Vector2(rr * 0.75, 0.08), Vector2(rr * 0.95, h - 0.25), Vector2(rr, h - 0.22), Vector2(rr + 0.05, h - 0.12), Vector2(rr, h), Vector2(rr - 0.12, h)]), col, 30)
	kp.lathe(at, PackedVector2Array([Vector2(rr - 0.12, h), Vector2(rr * 0.94 - 0.12, h - 0.4)]), col.darkened(0.35), 30)
	for yy in [0.45, 0.75]: kp.lathe(at, PackedVector2Array([Vector2(wall.call(yy - 0.07), yy - 0.07), Vector2(wall.call(yy) + 0.06, yy), Vector2(wall.call(yy + 0.07), yy + 0.07)]), col.lightened(0.08), 30)
	k("sand").disc(at + Vector3(0, h - 0.4, 0), rr * 0.94 - 0.12, Color(0.78, 0.72, 0.64), 22)   # (full of sand, nearly to its rim)
	for s in [-1.0, 1.0]: kp.ball(at + Vector3(s * (wall.call(h - 0.45) + 0.04), h - 0.45, 0.0), Vector3(0.1, 0.2, 0.22), col.darkened(0.15), 8, 4)
	var path := PackedVector3Array()
	for q in 15:
		var a := PI * q / 14.0; var yy := h - 0.45 - sin(a) * 1.1; var w: float = wall.call(yy) + 0.1
		path.push_back(at + Vector3(cos(a) * w, yy, sin(a) * w))
	k("plastic").tube(path, 0.07, Color("e8d23a"), 6)
## a sand castle turned out of a bucket at 'at' (r round at its foot, h tall): its walls moulded in rings, battlements round its
## top, four turrets, a paper flag on a stick, sand crumbled round its foot
func castle(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	var c := Color(0.84, 0.78, 0.68); var rb := r * 0.86; var rt := r * 0.66; var hb := h * 0.74
	k("sand").lathe(at, PackedVector2Array([Vector2(rb + 0.1, 0.0), Vector2(rb, 0.07), Vector2(rb * 0.96, hb * 0.3), Vector2(rb * 0.98, hb * 0.34), Vector2(rb * 0.88, hb * 0.38), Vector2(rt * 1.04, hb * 0.66), Vector2(rt * 1.06, hb * 0.7), Vector2(rt * 0.98, hb * 0.73), Vector2(rt, hb), Vector2(rt * 0.94, hb + 0.02)]), c, 26)
	k("sand").disc(at + Vector3(0, hb + 0.02, 0), rt * 0.94, c.lightened(0.05), 22)
	for q in 10:   # its battlements
		var a := TAU * q / 10.0; xf = Transform3D(Basis(Vector3.UP, -a), at + Vector3(cos(a) * rt * 0.86, hb, sin(a) * rt * 0.86))
		k("sand").box(Vector3(-0.1, 0.0, -0.17), Vector3(0.1, 0.22, 0.17), c.darkened(0.03 * _h(q, 2.0)), 0, 0.03)
		_un()
	for q in 4:   # its turrets
		var a := TAU * q / 4.0 + PI / 4.0; var p := at + Vector3(cos(a) * rt * 0.42, hb, sin(a) * rt * 0.42)
		k("sand").lathe(p, PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.26, h - hb - 0.12), Vector2(0.3, h - hb - 0.08), Vector2(0.3, h - hb), Vector2(0.22, h - hb)]), c.darkened(0.04), 12)
		k("sand").disc(p + Vector3(0, h - hb, 0), 0.22, c.darkened(0.12), 10)
	var pole := at + Vector3(0, hb, 0)
	k("wood").cyl(pole, 0.04, 0.03, 1.5, Color("d8c39a"), 5)
	k("paper").tri(pole + Vector3(0.03, 1.48, 0.0), pole + Vector3(0.78, 1.27, 0.06), pole + Vector3(0.03, 1.05, 0.0), Vector3(0, 0, 1), Color("d8303a"))
	k("paper").tri(pole + Vector3(0.03, 1.48, 0.0), pole + Vector3(0.78, 1.27, 0.06), pole + Vector3(0.03, 1.05, 0.0), Vector3(0, 0, -1), Color("b8262e"))
	for q in 16:   # (crumbs of it round its foot)
		var a := TAU * _h(q, 3.0); var d := rb + 0.1 + 0.5 * _h(q, 4.0)
		k("sand").ball(at + Vector3(cos(a) * d, 0.02, sin(a) * d), Vector3(0.14, 0.08, 0.12) * lerpf(0.7, 1.4, _h(q, 5.0)), c.lightened(0.04), 6, 3)
## a toy spade lying on the sand at 'at', its blade toward dir: a red dished blade, its yellow shaft and grip
func spade(at: Vector3, dir: Vector3) -> void:
	if not live(): return
	var d := dir.normalized(); xf = Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), at + Vector3(0, 0.02, 0))   # (local x toward its blade)
	var kp := k("plastic"); var red := Color("d8352e"); var rows := []
	for j in 7:
		var x := lerpf(0.4, 2.7, j / 6.0); var hw := lerpf(0.55, 0.85, minf(j / 4.0, 1.0)) - (0.12 if j == 6 else 0.0); var row := PackedVector3Array()
		for i in 7: var f := lerpf(-1.0, 1.0, i / 6.0); row.push_back(Vector3(x, 0.1 + 0.2 * f * f + 0.06 * (j / 6.0), f * hw))
		rows.push_back(row)
	kp.grid(rows, red, [], true)
	kp.tube(PackedVector3Array([Vector3(0.0, 0.16, 0.0), Vector3(0.6, 0.14, 0.0)]), PackedFloat32Array([0.2, 0.12]), red.darkened(0.1), 8, true)
	kp.tube(PackedVector3Array([Vector3(0.1, 0.2, 0.0), Vector3(-2.4, 0.24, 0.0)]), 0.14, Color("f0c330"), 8, true)
	var grip := PackedVector3Array()
	for q in 11: var a := PI * q / 10.0; grip.push_back(Vector3(-2.4 - sin(a) * 0.9, 0.24, cos(a) * 0.45))
	kp.tube(grip, 0.13, Color("f0c330"), 8)
	_un()
## the kneeling pad on the lawn, lo..hi: green foam, a handle cut through its far end, its maker's mark moulded in its middle
func kneeler(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c := Color("4a9a5a"); var kp := k("plastic")
	kp.cushion(lo, hi, c, 0.22, 0.32, 0.08, 10)
	var hz := hi.z - 1.3; var cx := (lo.x + hi.x) / 2.0; var slot := PackedVector2Array(); var rim := PackedVector2Array()
	for q in 16:
		var a := TAU * q / 16.0; var e := Vector2(cos(a), sin(a))
		var sq := Vector2(signf(e.x) * sqrt(absf(e.x)), signf(e.y) * sqrt(absf(e.y)))   # (rounded, as a slot is cut)
		slot.push_back(Vector2(cx + sq.x * 1.4, hz + sq.y * 0.36)); rim.push_back(Vector2(cx + sq.x * 1.6, hz + sq.y * 0.54))
	_flat(kp, rim, hi.y + 0.005, c.darkened(0.2)); _flat(kp, slot, hi.y + 0.01, Color(0.07, 0.08, 0.07))
	var mark := PackedVector2Array()
	for q in 14: var a := TAU * q / 14.0; mark.push_back(Vector2(cx + cos(a) * 1.3, (lo.z + hi.z) / 2.0 - 0.4 + sin(a) * 0.55))
	_flat(kp, mark, hi.y + 0.005, c.lightened(0.12))
## the oscillating sprinkler on the lawn (for later: kept clear now): its base on its feet, its motor, the curved bar of jets
## across it; its hose along the lawn to a tap on the house's wall
func sprinkler(at: Vector3) -> void:
	if not live(): return
	var kp := k("plastic"); var y0 := Color("e8b52a"); var grey := Color("4a4d52")
	kp.box(at + Vector3(-1.9, 0.0, -0.55), at + Vector3(1.9, 0.32, 0.55), y0, 0, 0.12)
	for s in [-1.0, 1.0]: kp.box(at + Vector3(s * 1.9 - 0.25, 0.0, -0.75), at + Vector3(s * 1.9 + 0.25, 0.18, 0.75), grey, 0, 0.06)
	kp.box(at + Vector3(1.05, 0.32, -0.45), at + Vector3(1.75, 0.9, 0.45), y0.darkened(0.08), 0, 0.14)
	for s in [-1.0, 1.0]: kp.box(at + Vector3(s * 1.45 - 0.12, 0.3, -0.12), at + Vector3(s * 1.45 + 0.12, 0.78, 0.12), grey, 1, 0.03)
	var bar := PackedVector3Array()
	for q in 13: var f := q / 12.0; bar.push_back(at + Vector3(lerpf(-1.45, 1.45, f), 0.78 + 0.32 * sin(PI * f), 0.0))
	k("metal").tube(bar, 0.09, Color("c4c8cb"), 8, true)
	for q in range(1, 12):
		kp.cyl(bar[q] + Vector3(0, 0.06, 0), 0.035, 0.03, 0.12, Color("2a2b2d"), 5, true)
	# its hose: off its end, along the lawn to the tap on the house's brick plinth
	var tap := Vector3(at.x + 4.0, 1.6, HALF - 0.34)
	k("brass").tube(PackedVector3Array([tap, tap + Vector3(0, 0, -0.5), tap + Vector3(0, -0.4, -0.65)]), 0.14, RoomArt.BRASS, 8, true)
	k("brass").cyl(tap + Vector3(0, 0.12, -0.3), 0.05, 0.05, 0.3, RoomArt.BRASS, 6)
	k("plastic").tube(PackedVector3Array([tap + Vector3(0, -0.45, -0.66), tap + Vector3(0, -1.2, -0.8), Vector3(tap.x - 0.6, 0.2, tap.z - 2.2), Vector3(at.x + 3.0, 0.2, 60.0), Vector3(at.x - 1.0, 0.2, 52.0), Vector3(at.x - 2.6, 0.2, 44.0), Vector3(at.x - 2.6, 0.2, at.z + 1.2), at + Vector3(-2.15, 0.2, 0.0)]), 0.2, HOSE_C, 7)
	kp.tube(PackedVector3Array([at + Vector3(-2.4, 0.2, 0.0), at + Vector3(-1.85, 0.2, 0.0)]), 0.24, Color("e8b52a"), 8, true)
## a pile of fallen leaves raked up on the lawn (for later: kept clear now): brown, gold and rust, a few blown off round it
func leaf_pile(at: Vector3) -> void:
	if not live(): return
	var kl := k("leaf"); var cols := [Color("b5652a"), Color("d49a2c"), Color("8f3f22"), Color("c8822e"), Color("a87a3a"), Color("7a4a26")]
	var R := Vector3(4.2, 1.7, 3.4)
	_blob(kl, at + Vector3(0, 0.1, 0), R, Color("7a5230"), 3.0, 16, 8, 0.2, 0.6)
	for q in 190:
		var a := TAU * _h(q, 1.0); var rr := sqrt(_h(q, 2.0)) * 0.97; var e := rr * rr; var lo := sqrt(maxf(1.0 - e, 0.0))
		var p := at + Vector3(cos(a) * rr * R.x, 0.1 + R.y * lo + 0.04, sin(a) * rr * R.z)
		var nn := Vector3(cos(a) * rr / R.x, lo / R.y, sin(a) * rr / R.z).normalized(); var b := TAU * _h(q, 3.0)
		var along := Vector3(cos(b), 0.0, sin(b)) - nn * Vector3(cos(b), 0.0, sin(b)).dot(nn)
		_leaf(kl, p, along, nn, lerpf(0.75, 1.1, _h(q, 4.0)), cols[q % 6], MAPLE if q % 3 else OVAL, true, 0.12)
	var was := region; region = "floor"
	for q in 28:
		var a := TAU * _h(q, 6.0); var d := lerpf(4.6, 10.0, _h(q, 7.0)); var b := TAU * _h(q, 8.0)
		_leaf(k("leaf"), at + Vector3(cos(a) * d, 0.03, sin(a) * d * 0.8), Vector3(cos(b), 0.0, sin(b)), Vector3.UP, lerpf(0.7, 1.0, _h(q, 9.0)), cols[(q + 2) % 6], MAPLE if q % 2 else OVAL, true, 0.1)
	region = was
## the step before the back door (x0..x1, z0..z1, its top 'top'): a slab of stone on a brick plinth, a coir doormat on it
func stoop(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	k("stone").box(Vector3(x0, top - 0.32, z0), Vector3(x1, top, z1), STONE_C.darkened(0.08), 0, 0.1)
	k("bricks").box(Vector3(x0 + 0.15, 0.0, z0 + 0.15), Vector3(x1 - 0.15, top - 0.32, z1), Color(0.86, 0.8, 0.77), 0, 0.03, Vector2.ZERO, 8)
	var kc := k("cloth"); var m0 := Vector3(-5.6, top, z0 + 0.6); var m1 := Vector3(5.6, top + 0.08, z0 + 3.1)
	kc.box(m0, m1, Color("6e4a28"), 0, 0.03)
	kc.box(m0 + Vector3(0.4, 0.0, 0.4), m1 + Vector3(-0.4, 0.012, -0.4), Color("b88a4c"), 0, 0.0)

## a shrub on the lawn (its foot at 'at', r round): a hydrangea by the house, a box ball clipped round by the deck, a camellia
## in flower by the east fence
func shrub(at: Vector3, r: float) -> void:
	if not live(): return
	var sd := at.x * 0.37 + at.z
	if at.z > 50.0: _hydrangea(at, r, sd)
	elif at.z < 0.0: _box_ball(at, r, sd)
	else: _camellia(at, r, sd)
func _hydrangea(at: Vector3, r: float, sd: float) -> void:
	var kl := k("leaf")
	_blob(kl, at + Vector3(0, r * 0.72, 0), Vector3(r * 0.95, r * 0.74, r * 0.95), LEAF_DK, sd, 16, 9, 0.2)
	for q in 90:   # its big leaves, toothed ovals, on its outside
		var a := TAU * _h(q, sd); var up := lerpf(-0.2, 0.9, _h(q, sd + 1.0)); var d := Vector3(cos(a) * sqrt(1.0 - up * up), up, sin(a) * sqrt(1.0 - up * up))
		var p := at + Vector3(0, r * 0.72, 0) + d * Vector3(r * 0.9, r * 0.7, r * 0.9)
		if p.y < at.y + 0.3: continue
		_leaf(kl, p, d + Vector3(0, 0.2, 0), d, r * lerpf(0.26, 0.34, _h(q, sd + 2.0)), LEAF.lerp(LEAF_LT, 0.25 * _h(q, sd + 3.0)), OVAL, true, 0.08)
	for f in 15:   # its heads of florets, blue going to pink
		var a := TAU * f / 15.0 + _h(f, sd) * 0.5; var up := lerpf(0.15, 0.85, _h(f, sd + 4.0)); var d := Vector3(cos(a) * sqrt(1.0 - up * up), up, sin(a) * sqrt(1.0 - up * up))
		var hc := at + Vector3(0, r * 0.72, 0) + d * Vector3(r * 0.92, r * 0.74, r * 0.92); var hr := r * lerpf(0.17, 0.23, _h(f, sd + 5.0))
		var col := Color("7f9bd8").lerp(Color("d89ac2"), _h(f, sd + 6.0))
		_blob(kl, hc, Vector3(hr, hr * 0.8, hr), col.darkened(0.15), f + sd, 10, 6, 0.3, 0.7)
		for q in 22:
			var b := TAU * _h(q, f + 7.0); var u := lerpf(-0.1, 1.0, _h(q, f + 8.0)); var e := Vector3(cos(b) * sqrt(1.0 - u * u), u, sin(b) * sqrt(1.0 - u * u))
			var p := hc + e * Vector3(hr, hr * 0.8, hr); var side := e.cross(Vector3.UP if absf(e.y) < 0.9 else Vector3.RIGHT).normalized()
			for pt in 4:
				var g := side.rotated(e, PI * 0.5 * pt); _leaf(kl, p, g, e, hr * 0.32, col.lightened(0.08 * _h(q, pt)), ROUNDL, false, 0.1)
func _box_ball(at: Vector3, r: float, sd: float) -> void:
	var c := at + Vector3(0, r * 0.82, 0)
	_blob(k("foliage"), c, Vector3(r, r * 0.8, r), Color("6a9a42"), sd, 24, 14, 0.04, 0.6)
	var was := region; region = "floor"
	var ring := PackedVector2Array()
	for q in 14: var a := TAU * q / 14.0; ring.push_back(Vector2(at.x + cos(a) * r * 0.92, at.z + sin(a) * r * 0.92))
	_flat(k("soil"), ring, 0.02, Color(0.72, 0.68, 0.62))
	region = was
func _camellia(at: Vector3, r: float, sd: float) -> void:
	var kl := k("leaf")
	_blob(kl, at + Vector3(0, r * 0.8, 0), Vector3(r * 0.86, r * 0.8, r * 0.86), Color("2a4a22"), sd, 16, 9, 0.22)
	for q in 80:   # its glossy leaves
		var a := TAU * _h(q, sd); var up := lerpf(-0.15, 0.9, _h(q, sd + 1.0)); var d := Vector3(cos(a) * sqrt(1.0 - up * up), up, sin(a) * sqrt(1.0 - up * up))
		var p := at + Vector3(0, r * 0.8, 0) + d * Vector3(r * 0.84, r * 0.78, r * 0.84)
		if p.y < at.y + 0.3: continue
		_leaf(kl, p, d + Vector3(0, 0.15, 0), d, r * lerpf(0.2, 0.26, _h(q, sd + 2.0)), Color("2f5a2a").lerp(Color("467a36"), _h(q, sd + 3.0)), OVAL, true, 0.1)
	for f in 16:   # its flowers
		var a := TAU * f / 16.0 + _h(f, sd); var up := lerpf(0.0, 0.85, _h(f, sd + 4.0)); var d := Vector3(cos(a) * sqrt(1.0 - up * up), up, sin(a) * sqrt(1.0 - up * up))
		var p := at + Vector3(0, r * 0.8, 0) + d * Vector3(r * 0.88, r * 0.82, r * 0.88)
		var col := Color("e05a7a").lerp(Color("f4c0cc"), _h(f, sd + 5.0))
		for ring in 2:
			for q in 6:
				var b := TAU * q / 6.0 + ring * 0.5; var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
				var g := side.rotated(d, b) + d * (0.5 + ring * 0.6)
				_leaf(kl, p, g, d, r * (0.16 - ring * 0.04), col.darkened(0.08 * (1 - ring)), PETAL, true, 0.18)
		kl.ball(p + d * 0.12, Vector3(0.16, 0.16, 0.16), Color("f2cf3a"), 6, 4)

## stepping stones across the lawn from the back door (each at its place): flat, worn round, set in the grass, tufts round them
func stepping_stones(pts: Array) -> void:
	if not live(): return
	var was := region; region = "floor"
	var ks := k("stone"); var kl := k("leaf")
	for i in pts.size():
		var q: Vector2 = pts[i]; var poly := PackedVector2Array(); var a0 := (_h(i, 9.0) - 0.5) * 0.8
		for s in 16:
			var a := TAU * s / 16.0; var rr := lerpf(0.9, 1.06, _h(i * 16.0 + s, 3.0))
			poly.push_back(q + Vector2(cos(a) * 2.0 * rr, sin(a) * 1.55 * rr).rotated(a0))
		var col := STONE_C.darkened(0.1 + 0.08 * _h(i, 1.0))
		_flat(ks, poly, 0.06, col)
		for s in 16:
			var a := poly[s]; var b := poly[(s + 1) % 16]; var d := b - a
			ks.quad(Vector3(a.x, 0.0, a.y), Vector3(b.x, 0.0, b.y), Vector3(b.x, 0.06, b.y), Vector3(a.x, 0.06, a.y), Vector3(d.y, 0.0, -d.x).normalized(), col.darkened(0.2))
		for s in 5:
			var a := TAU * _h(i, s + 4.0); tuft(kl, Vector3(q.x + cos(a) * 2.25, 0.0, q.y + sin(a) * 1.8), 0.35, 0.7, 4, i * 7.0 + s, 0.2)
	region = was

## the worn track the truck goes round (its loop: ToyYard.loop): the grass trodden pale along it, two ruts of bare soil where
## its wheels run (TRUCK_WHEELS), tufts along their edges
func ruts(lp: Array) -> void:
	if not live(): return
	var was := region; region = "floor"
	var pts: Array[Vector3] = []; var n := lp.size()
	for i in n:   # (along it every 2.5 m or less)
		var a: Vector3 = lp[i]; var b: Vector3 = lp[(i + 1) % n]; var m := maxi(1, ceili(a.distance_to(b) / 2.5))
		for j in m: pts.push_back(a.lerp(b, float(j) / m))
	pts.push_back(pts[0])
	var offs := [-3.2, -2.4, -2.1, -1.72, -1.35, -0.8, 0.0, 0.8, 1.35, 1.72, 2.1, 2.4, 3.2]
	var rows := []; var cols := []; var uvs := []; var w := absf(float(TRUCK_WHEELS[0].x))
	var m := pts.size()
	for i in m:
		var t := (pts[mini(i + 1, m - 1)] - pts[maxi(i - 1, 0)]); if i == 0 or i == m - 1: t = pts[1] - pts[m - 2]
		t = t.normalized(); var s := Vector3(t.z, 0.0, -t.x)
		var row := PackedVector3Array(); var cr := []; var ur := PackedVector2Array()
		for o: float in offs:
			var p := pts[i] + s * o; row.push_back(Vector3(p.x, 0.02, p.z)); ur.push_back(Vector2(p.x, p.z))
			var worn := 1.0 - smoothstep(2.0, 3.2, absf(o)); var lc := lawn_c(p.x, p.z)
			cr.push_back(lc.lerp(Color(1.0, 0.96, 0.76) * lc.v, worn * 0.55))
		rows.push_back(row); cols.push_back(cr); uvs.push_back(ur)
	k("grass").grid(rows, func(r: int, c: int) -> Color: return cols[r][c], uvs)
	var along := PackedFloat32Array([0.0])   # (how far along it each point is: the ruts' picture runs along them)
	for i in range(1, m): along.push_back(along[i - 1] + pts[i].distance_to(pts[i - 1]))
	for sg in [-1.0, 1.0]:   # the ruts: packed earth and the tyres' tread pressed in it (YardTex.rut), their edges softer
		var rr := []; var ru := []
		for i in m:
			var t := (pts[mini(i + 1, m - 1)] - pts[maxi(i - 1, 0)]); if i == 0 or i == m - 1: t = pts[1] - pts[m - 2]
			t = t.normalized(); var s := Vector3(t.z, 0.0, -t.x); var row := PackedVector3Array(); var ur := PackedVector2Array()
			for q: float in [-0.42, -0.2, 0.0, 0.2, 0.42]:   # (across it the same way round for both: their faces up)
				var p: Vector3 = pts[i] + s * (sg * w + q); row.push_back(Vector3(p.x, 0.035, p.z)); ur.push_back(Vector2(0.5 + q / 0.84, along[i]))
			rr.push_back(row); ru.push_back(ur)
		k("rut").grid(rr, func(_r: int, c: int) -> Color: return Color(0.9, 0.9, 0.86) if c == 0 or c == 4 else Color(1.0, 1.0, 1.0), ru)
	var kl := k("leaf", true)
	for i in range(0, m - 1, 2):
		var t := (pts[mini(i + 1, m - 1)] - pts[maxi(i - 1, 0)]).normalized(); var s := Vector3(t.z, 0.0, -t.x)
		for o in [-w - 0.55, -w + 0.55, w - 0.55, w + 0.55]:
			if _h(i, o) < 0.45: continue
			tuft(kl, pts[i] + s * o, 0.25, 0.8, 4, i * 3.1 + o, 0.3)
	region = was

# ---------------- the gimmicks: the lines you slide down, the toadstools ----------------
## the clothesline from its hook on the wall to its post on the deck, taut (you slide down it from a to b): pegs on it by the
## wall and by the post, a cloth pegged out over the bench
func clothesline(anchor: Vector3, a: Vector3, b: Vector3, end: Vector3) -> void:
	if not live(): return
	k("rope").tube(PackedVector3Array([anchor, end]), 0.09, ROPE_C, 6)
	var pegs := [0.05, 0.085, 0.135, 0.17, 0.975]
	for f: float in pegs:
		var p := anchor.lerp(end, f); var c := Color("d7b88a").darkened(0.08 * _h(f * 10.0))
		for s in [-1.0, 1.0]: k("wood").box(p + Vector3(s * 0.04 - 0.07, -0.7, -0.13), p + Vector3(s * 0.04 + 0.07, 0.38, 0.13), c, 1, 0.03)
		k("metal").box(p + Vector3(-0.14, -0.2, -0.05), p + Vector3(0.14, -0.1, 0.05), Color("9a9c9e"), 0, 0.0)
	var c0 := anchor.lerp(end, 0.085); var c1 := anchor.lerp(end, 0.135); var rows := []
	for j in 6:
		var row := PackedVector3Array(); var drop := 1.45 * j / 5.0
		for i in 7: var f := i / 6.0; row.push_back(c0.lerp(c1, f) + Vector3(0.08 * sin(f * 9.0 + j), -0.15 - drop, 0.0))
		rows.push_back(row)
	k("gingham_red").grid(rows, Color(0.95, 0.95, 0.95), [], true)
## the garden hose from the wall's tap down to the shed's lid (you slide down it from a to b), lying on the lid past there,
## its spray gun at its end
func hose_line(anchor: Vector3, a: Vector3, b: Vector3, end: Vector3) -> void:
	if not live(): return
	var s0 := anchor + Vector3(0, -0.95, 0.45); var lie := ToyYard.DECK_Y + 0.3
	var tail := [end + Vector3(0.9, 0.0, 0.6), end + Vector3(2.4, 0.0, 0.4), end + Vector3(3.6, 0.0, -0.8), end + Vector3(4.0, 0.0, -2.4)]
	var path := PackedVector3Array([s0, s0 + Vector3(0, -0.6, 0.15), s0 + Vector3(0.6, -1.0, 1.6), a, b, Vector3(end.x, lie, end.z)])
	for p: Vector3 in tail: path.push_back(Vector3(p.x, lie, p.z))
	k("plastic").tube(path, 0.3, HOSE_C, 8)
	var g: Vector3 = path[path.size() - 1]; var gd := (g - path[path.size() - 2]).normalized()
	xf = Transform3D(Basis(Vector3.UP, atan2(-gd.z, gd.x)), g)   # (its spray gun: local x along it)
	k("plastic").tube(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(1.4, 0.05, 0.0)]), PackedFloat32Array([0.32, 0.26]), Color("2a2b2d"), 10, true)
	k("plastic").tube(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(-0.3, -0.05, 0.0), Vector3(-0.9, -0.15, 0.0)]), 0.27, Color("e8b52a"), 10, true)
	k("plastic").tube(PackedVector3Array([Vector3(0.9, 0.0, 0.0), Vector3(0.6, 0.0, 0.55), Vector3(0.2, 0.0, 0.62)]), 0.12, Color("e8b52a"), 6)
	k("brass").cyl(Vector3(1.4, 0.05, 0.0), 0.16, 0.12, 0.35, RoomArt.BRASS, 8, true)
	_un()
## a toadstool's stem under its cap (the cap is its own mesh, ToyYard squashes it: toadstool_cap()): white, flaring at its
## foot; grass round it on the lawn, moss on stone and on the pot
func toadstool_stem(x: float, z: float, y: float) -> void:
	if not live(): return
	var at := Vector3(x, y, z)
	k("plastic").lathe(at, PackedVector2Array([Vector2(1.05, -0.04), Vector2(0.92, 0.04), Vector2(0.74, 0.1), Vector2(0.66, 0.22)]), SPOT, 22)
	if y == 0.0:
		var kl := k("leaf", true)
		for q in 9: var a := TAU * q / 9.0 + 0.2; tuft(kl, at + Vector3(cos(a) * 2.15, 0.0, sin(a) * 2.15), 0.3, lerpf(0.7, 1.1, _h(q, x)), 5, q + x, 0.1)
	else:
		for q in 7:
			var a := TAU * q / 7.0 + 0.4; _blob(k("leaf"), at + Vector3(cos(a) * 1.9, 0.0, sin(a) * 1.9), Vector3(0.45, 0.14, 0.35), Color("5a7a32").lerp(Color("7c8a3a"), _h(q, z)), q + z, 7, 4, 0.25)

# ---------------- what moves (made once, put by ToyYard) ----------------
const WHEEL_R := 0.75
const TRUCK_WHEELS := [Vector3(-1.72, 0.75, -2.4), Vector3(1.72, 0.75, -2.4), Vector3(-1.72, 0.75, 2.2), Vector3(1.72, 0.75, 2.2)]
static var _meshes := {}
## a moving part's mesh (a surface a material), drawn once by 'draw' (a YardArt method) and kept: its own frame (the materials
## the yard's, so made while it is in use), as KitchenArt's
static func _part(key: String, draw: StringName) -> ArrayMesh:
	if _meshes.has(key): return _meshes[key]
	var A := YardArt.new(); A.keep = true; A.region = "part"; A.call(draw)
	var m := ArrayMesh.new()
	for kk: String in A.kits:
		var kit: RoomKit = A.kits[kk]
		if kit.is_empty(): continue
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = kit.vs; arr[Mesh.ARRAY_NORMAL] = kit.ns; arr[Mesh.ARRAY_COLOR] = kit.cs; arr[Mesh.ARRAY_TEX_UV] = kit.uv; arr[Mesh.ARRAY_INDEX] = kit.idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(m.get_surface_count() - 1, mat(kk.substr(kk.find("|") + 1)))
	_meshes[key] = m; return m
static func truck() -> ArrayMesh: return _part("truck", &"_truck")
static func truck_wheel() -> ArrayMesh: return _part("wheel", &"_wheel")
static func toadstool_cap() -> ArrayMesh: return _part("cap", &"_toad_cap")

## the toy dump truck (its front +z, its foot at 0; its wheels are their own, TRUCK_WHEELS): a chunky yellow cab-over, its
## chassis low between its wheels, mudguards over them, the tipper behind the cab with its sand (ToyYard.SAND_TOP: you ride in
## it), the cab's windows, its lamps, grille and bumper, a beacon on its roof
func _truck() -> void:
	var kp := k("plastic"); var Y := TRUCK_C; var D := TRUCK_DK
	var W: float = ToyYard.TRUCK_W; var L: float = ToyYard.TRUCK_L; var cf: float = ToyYard.CAB_FROM; var ct: float = ToyYard.CAB_TOP; var st: float = ToyYard.SAND_TOP
	kp.box(Vector3(-1.3, 0.35, -L + 0.25), Vector3(1.3, 0.68, L - 0.3), D, 2, 0.1)   # (its chassis)
	for w: Vector3 in TRUCK_WHEELS:   # axles and mudguards
		var s := signf(w.x)
		kp.tube(PackedVector3Array([Vector3(s * 1.25, w.y, w.z), Vector3(s * 1.5, w.y, w.z)]), 0.16, D.lightened(0.1), 8, true)
		xf = Transform3D(Basis(Vector3.BACK, -PI / 2.0), w)   # (local y along x: the guard turned round the axle, over it)
		k("plastic").lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.9, -0.31), Vector2(1.0, -0.31), Vector2(1.0, 0.31), Vector2(0.9, 0.31), Vector2(0.9, -0.31)]), Y.darkened(0.06), 14, false, PI / 2.0, 3.0 * PI / 2.0)
		_un()
	# the tipper: its body under the sand, its sides, the tailgate, the headboard behind the cab, ribs down its sides
	var t0 := -L; var t1 := cf - 0.15; var tw := 1.42; var wt := 0.14; var top := st + 0.42
	kp.box(Vector3(-tw, 0.68, t0), Vector3(tw, st - 0.02, t1), Y.darkened(0.1), 2, 0.06)
	kp.box(Vector3(-tw, 0.68, t0), Vector3(-tw + wt, top, t1), Y, 2, 0.05); kp.box(Vector3(tw - wt, 0.68, t0), Vector3(tw, top, t1), Y, 2, 0.05)
	kp.box(Vector3(-tw, 0.68, t0), Vector3(tw, top + 0.06, t0 + wt), Y.darkened(0.04), 0, 0.05)
	kp.box(Vector3(-tw, 0.68, t1 - wt), Vector3(tw, top + 0.55, t1), Y, 0, 0.05)
	kp.box(Vector3(-tw + 0.1, top + 0.5, t1 - 0.5), Vector3(tw - 0.1, top + 0.6, t1 + 0.1), Y.darkened(0.06), 0, 0.04)
	for z in [-3.0, -1.9, -0.8, 0.3]:
		for sg in [-1.0, 1.0]: kp.box(Vector3(sg * tw - 0.07, 0.72, z - 0.09), Vector3(sg * tw + 0.07, top - 0.04, z + 0.09), Y.darkened(0.12), 1, 0.03)
	for sg in [-1.0, 1.0]:
		kp.tube(PackedVector3Array([Vector3(sg * (tw - 0.25), top + 0.1, t0 - 0.06), Vector3(sg * (tw - 0.6), top + 0.1, t0 - 0.06)]), 0.08, D, 6, true)   # (the tailgate's hinges)
		k("glass").box(Vector3(sg * 1.0 - 0.16, 0.85, t0 - 0.03), Vector3(sg * 1.0 + 0.16, 1.1, t0 + 0.02), Color("c8242a"), 0, 0.02)   # (its rear lamps)
	var rows := []   # (the sand in it, heaped a little: its top ToyYard's SAND_TOP)
	for j in 7:
		var z := lerpf(t0 + wt, t1 - wt, j / 6.0); var row := PackedVector3Array()
		for i in 7: var x := lerpf(-tw + wt, tw - wt, i / 6.0); row.push_back(Vector3(x, st + 0.1 * sin(PI * i / 6.0) * sin(PI * j / 6.0) + 0.03 * sin(x * 3.0 + z * 2.0), z))
		rows.push_back(row)
	k("sand").grid(rows, Color(0.92, 0.86, 0.76), [])
	# the cab over the front wheels: its lower part (grille and lamps), its body and roof, the windows, a bumper, mirrors, a
	# beacon on top, a stripe down each door
	var cz0 := cf; var cz1 := L - 0.05; var cb := 1.55
	kp.box(Vector3(-1.35, 0.68, cz0), Vector3(1.35, cb, cz1), D.lightened(0.06), 0, 0.08)
	kp.box(Vector3(-W + 0.05, cb, cz0), Vector3(W - 0.05, ct - 0.12, cz1), Y, 0, 0.2)
	kp.box(Vector3(-W + 0.2, ct - 0.16, cz0 + 0.15), Vector3(W - 0.2, ct, cz1 - 0.15), Y.darkened(0.05), 0, 0.1)
	var kg := k("glass"); var gc := Color("1e2a33"); var g0 := cb + 0.2; var g1 := ct - 0.25
	kg.quad(Vector3(-W + 0.35, g0, cz1 + 0.006), Vector3(W - 0.35, g0, cz1 + 0.006), Vector3(W - 0.42, g1, cz1 + 0.006), Vector3(-W + 0.42, g1, cz1 + 0.006), Vector3.BACK, gc)
	kg.quad(Vector3(-W + 0.45, g0, cz0 - 0.006), Vector3(W - 0.45, g0, cz0 - 0.006), Vector3(W - 0.5, g1, cz0 - 0.006), Vector3(-W + 0.5, g1, cz0 - 0.006), Vector3.FORWARD, gc)
	for sg in [-1.0, 1.0]:
		var x: float = sg * (W - 0.044)
		kg.quad(Vector3(x, g0, cz0 + 0.3), Vector3(x, g0, cz1 - 0.3), Vector3(x, g1, cz1 - 0.36), Vector3(x, g1, cz0 + 0.3), Vector3(sg, 0, 0), gc)
		kp.box(Vector3(sg * W - 0.03, cb + 0.04, cz0 + 0.35), Vector3(sg * W + 0.03, cb + 0.14, cz1 - 0.35), Color("d8352e"), 2, 0.0)
		kp.tube(PackedVector3Array([Vector3(sg * (W - 0.1), g1 - 0.1, cz1 - 0.15), Vector3(sg * (W + 0.25), g1 - 0.05, cz1 - 0.1)]), 0.05, D, 5)
		kp.box(Vector3(sg * (W + 0.25) - 0.08, g1 - 0.42, cz1 - 0.2), Vector3(sg * (W + 0.25) + 0.08, g1 + 0.05, cz1), D, 1, 0.04)
		var hl := Vector3(sg * 1.0, 1.18, cz1)
		kp.lathe(hl + Vector3(0, 0, -0.04), PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.3, 0.06), Vector2(0.24, 0.08)]), D, 12)
		k("glass").ball(hl + Vector3(0, 0, 0.02), Vector3(0.24, 0.24, 0.08), Color("f4f0d0"), 10, 5)
	for i in 4: kp.box(Vector3(-0.54 + i * 0.36 - 0.1, 0.92, cz1 - 0.01), Vector3(-0.54 + i * 0.36 + 0.1, 1.45, cz1 + 0.06), D.darkened(0.3), 1, 0.03)
	kp.box(Vector3(-W + 0.3, 0.35, cz1 - 0.25), Vector3(W - 0.3, 0.8, cz1 + 0.1), D, 0, 0.1)
	kp.cyl(Vector3(0, ct, (cz0 + cz1) / 2.0), 0.24, 0.24, 0.08, D, 10, true)
	k("glass").ball(Vector3(0, ct + 0.2, (cz0 + cz1) / 2.0), Vector3(0.2, 0.2, 0.2), Color("f08a1c"), 10, 6)
## a wheel of the truck (its axle along x, its middle at 0; the same both sides): a black tyre with chunky treads, a yellow hub
## and its bolts on both faces
func _wheel() -> void:
	var turn := Transform3D(Basis(Vector3.BACK, -PI / 2.0), Vector3.ZERO)   # (local y along x)
	xf = turn
	var R := WHEEL_R; var hw := 0.27; var tyre := Color("26272a")
	k("plastic").lathe(Vector3(0, -hw, 0), PackedVector2Array([Vector2(R * 0.62, 0.0), Vector2(R - 0.1, 0.0), Vector2(R - 0.04, 0.05), Vector2(R - 0.04, 2.0 * hw - 0.05), Vector2(R - 0.1, 2.0 * hw), Vector2(R * 0.62, 2.0 * hw)]), tyre, 28)
	for q in 14:   # its treads, staggered
		xf = turn * Transform3D(Basis(Vector3.UP, -TAU * q / 14.0), Vector3.ZERO)
		var o := 0.1 if q % 2 else 0.0
		k("plastic").box(Vector3(R - 0.07, -hw + 0.04 + o, -0.11), Vector3(R + 0.05, hw - 0.14 + o, 0.11), tyre.lightened(0.04), 0, 0.03)
	xf = turn
	for sg in [-1.0, 1.0]:
		var y: float = sg * hw
		k("plastic").disc(Vector3(0, y, 0), R * 0.62, Color("e8bb2c"), 20, 0.0, sg > 0.0)
		var cap := PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.28, 0.06), Vector2(0.18, 0.1), Vector2(0.0, 0.1)])
		if sg < 0.0:
			var flip := PackedVector2Array()
			for i in range(cap.size() - 1, -1, -1): flip.push_back(Vector2(cap[i].x, -cap[i].y))
			cap = flip
		k("plastic").lathe(Vector3(0, y, 0), cap, Color("f0c330"), 14)
		for q in 5:
			var a := TAU * q / 5.0; k("metal").cyl(Vector3(cos(a) * 0.38, y - (0.04 if sg < 0.0 else 0.0), sin(a) * 0.38), 0.045, 0.045, 0.04, Color("b8bcbf"), 6, true, true)
	_un()
## a toadstool's cap (its foot at 0, ToyYard squashes it as it throws you): a low red dome to 0.5 (you stand on it at 0.45),
## round cream spots on it, its gills under its rim
func _toad_cap() -> void:
	var kp := k("plastic")
	kp.lathe(Vector3.ZERO, PackedVector2Array([Vector2(1.9, 0.12), Vector2(1.93, 0.18), Vector2(1.86, 0.27), Vector2(1.7, 0.35), Vector2(1.4, 0.42), Vector2(1.0, 0.47), Vector2(0.5, 0.495), Vector2(0.0, 0.5)]), TOAD, 36)
	kp.lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.62, 0.2), Vector2(1.2, 0.15), Vector2(1.9, 0.12)]), SPOT.darkened(0.12), 36)
	for q in 36:   # its gills
		var a := TAU * (q + 0.5) / 36.0; var d := Vector3(cos(a), 0.0, sin(a))
		kp.tri(d * 0.66 + Vector3(0, 0.195, 0), d * 1.86 + Vector3(0, 0.125, 0), d * 1.2 + Vector3(0, 0.1, 0), d.cross(Vector3.UP), SPOT.darkened(0.25))
		kp.tri(d * 0.66 + Vector3(0, 0.195, 0), d * 1.86 + Vector3(0, 0.125, 0), d * 1.2 + Vector3(0, 0.1, 0), -d.cross(Vector3.UP), SPOT.darkened(0.25))
	var spots := [[0.0, 0.0, 0.32], [0.95, 0.3, 0.26], [0.9, 2.4, 0.22], [1.0, 4.3, 0.28], [1.45, 1.3, 0.18], [1.5, 3.4, 0.2], [1.5, 5.4, 0.17], [0.6, 3.6, 0.16]]
	for sp in spots:
		var rr: float = sp[0]; var a: float = sp[1]; var s: float = sp[2]
		var y := 0.5 - 0.38 * pow(rr / 1.9, 2.2); var sl := 0.38 * 2.2 * pow(rr / 1.9, 1.2) / 1.9
		var n := Vector3(cos(a) * sl, 1.0, sin(a) * sl).normalized(); var p := Vector3(cos(a) * rr, y, sin(a) * rr)
		xf = RoomArt.toward(n, p)
		k("plastic").ball(Vector3.ZERO, Vector3(s, 0.035, s), SPOT, 12, 3)
		_un()
