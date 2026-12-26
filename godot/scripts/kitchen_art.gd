class_name KitchenArt
extends RoomArt
## Stage 5-1's kitchen as it looks (1.87.0, B-80: the owner's guide, and "최고화질 3d 모델링과 최고화질 그래픽으로"), made the
## room's way (RoomArt, RoomKit) with the kitchen's own pieces and pictures (KitchenTex):
##  the room: a floor of glazed tiles, cream walls, white tiles behind the counters, a window over the sink with a red
##    gingham café curtain, a panelled door, the room's mouldings;
##  the counters: teal shaker cabinets with brass knobs and pulls under white marble, a dishwasher, the gas hob (cast iron
##    grates, brass burners) over the oven, a steel hood between two oak shelves on iron brackets, cream wall cabinets;
##  on them: a stand mixer, a kettle, a crock of spoons, a knife block, a cookie jar, spice jars, cookbooks, the microwave, a
##    bread box, the faucet, the dish rack, the washing-up liquid, the paper towels;
##  the fridge: a rounded mint one with chrome handles, magnets up three of its sides, a child's step stool, a cereal box and
##    a jar on it, a spatula from it to the shelf;
##  the island: butcher's block on teal turned legs, sponges, a board and a tomato, a serving board and a baking sheet out to
##    the counters on stacks of tins, an enamel lamp over it;
##  the sink with its plates stacked as steps, an orange toy car track up to the counter;
##  the table under a red gingham cloth, white chairs, the chrome toaster and toast, breakfast laid on it;
##  what moves (made once, ToyKitchen puts them): the robot vacuum, its brush and light, the toaster's lever and toast, the
##    burners' flames.
## ToyKitchen lays what stands in the way and calls these to draw what stands there: every piece inside its collider (where a
## top is drawn a little proud, a foot sinks into it a hand's breadth at most). Made once and kept, as the room's
## (RoomArt.use("kitchen"): the kitchen's own meshes, materials and light).

## the glare rule (stage 5 is not to dazzle, the owner's since 1.34.1; aim.tscn measures the room): a kitchen is white paint,
## white marble and pale tiles, and in the room's light they came out near white, a tenth to a half of the screen. No paint,
## enamel or plastic here is whiter than a matte white paint is (its corners' colours capped at this luminance, RoomKit.cap);
## the tiles, the marble, the white tiles and the gingham are painted so (KitchenTex)
const WHITE_CAP := 0.8
const CAPPED := ["plastic", "metal", "brass", "powder", "steel", "cloth", "fur", "paper", "paint", "satin", "enamel", "glass", "chrome", "ceramic"]
## the parts of the kitchen drawn as one mesh a material (RoomArt.k): its counters, the island, the table and the gimmicks
## stand in one open kitchen, seen all at once from most places, so a mesh for each part and material (91 in all) drew
## each again and again: the web's renderer at its lowest step, 405 draw calls looking over it (the room 301). Its small
## things (det: knobs, bolts, the labels, faded out a way off) keep a mesh to a part, so they fade by where they stand
const ONE := ["curtain", "door", "splash", "north", "west", "island", "east", "south", "gimmicks"]
const CAB := Color("5f8a8b")        # the base cabinets: a muted teal, satin paint
const CAB_DK := Color("2f4546")     # ...behind and between their doors
const CAB_UP := Color("e6e1cf")     # the wall cabinets: a soft cream
const KNOB := Color("cfa047")       # brass
const WALL_K := Color("dcd3be")     # the walls: a warm cream (the room's beige came out near white in the light: the glare rule)
const CEIL_K := Color("d0c9bb")
const TRIM_K := Color("f4f0e6")
const MINT := Color("8cc8b2")       # the fridge (the glare rule: 9fd6c2, its top in the sun came out near white)
const OAK_C := Color("d9a066")      # the island's butcher's block
const HONEY_T := Color("cf9152")    # the table
const STEEL_C := Color("c3c8ce")    # stainless
const IRON := Color("2a2a2d")       # cast iron
const CHROME_C := Color("e6e9ed")
const WHITE_P := Color("f1ede4")    # white paint: the chairs, the door
## the magnets' colours, one after another up the fridge
const MAG := [Color("e63946"), Color("f4c430"), Color("2f80ed"), Color("2fbf71"), Color("ff8c1a"), Color("9b5de5"), Color("ff5fa2"), Color("1fb5c4")]
## what is in each jar (ToyKitchen numbers them): paprika, turmeric, herbs, cinnamon, salt, pepper, chilli; the two the
## twines are tied to hold pasta and rice
const SPICE := [Color("b8432f"), Color("d9a520"), Color("6b8e4e"), Color("8b5a2b"), Color("f0ede6"), Color("3b3632"), Color("c0392b"), Color("e8d29a"), Color("efe6cf")]
## the moving parts' places (ToyKitchen puts them so)
const LEVER_UP := 11.9              # the toaster's lever: its height up, and pressed down
const LEVER_DOWN := 10.2
const SLOT_Z := 0.62                # its two slots: this far either side of its middle (z)
const TOAST_IN := 2.75              # a slice's foot this far under its top while it toasts
const FLAME_Y := 0.36               # the flames' ring: this far over the counter
const VAC_BRUSH_AT := Vector3(-1.95, 0.06, 1.95)   # the vacuum's side brush, under its front left

# ---------------- a run along a wall ----------------
## a counter's (or a cabinet's) own frame: along x from 0 to L, its front at z = 0, its back at z = -D; [the transform to the
## room, L, D] for a run from (x0, z0) to (x1, z1) whose front looks 'front'
static func _run(x0: float, z0: float, x1: float, z1: float, front: String) -> Array:
	match front:
		"+z": return [Transform3D(Basis.IDENTITY, Vector3(x0, 0, z1)), x1 - x0, z1 - z0]
		"+x": return [Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(x1, 0, z1)), z1 - z0, x1 - x0]
		"-x": return [Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(x0, 0, z0)), z1 - z0, x1 - x0]
	return [Transform3D(Basis(Vector3.UP, PI), Vector3(x1, 0, z0)), x1 - x0, z1 - z0]
## a place along it in the room (x for a run along x, z for one along z) as its own x
static func _along(w: float, x0: float, z0: float, x1: float, z1: float, front: String) -> float:
	match front:
		"+z": return w - x0
		"+x": return z1 - w
		"-x": return w - z0
	return x1 - w
## which of its ends an end named in the room is: 0 its start (x 0), 1 its end (x L)
static func _end_at(e: String, front: String) -> int:
	match front:
		"+z": return 0 if e == "-x" else 1
		"+x": return 0 if e == "+z" else 1
		"-x": return 0 if e == "-z" else 1
	return 0 if e == "+x" else 1

## a round knob on a face (in the frame now in use; d: the way the face looks)
func _knob(p: Vector3, d: Vector3, r: float, c := KNOB, m := "brass") -> void:
	var was := xf; xf = was * toward(d, p)
	k(m, true).lathe(Vector3.ZERO, PackedVector2Array([Vector2(r * 0.45, 0.0), Vector2(r * 0.35, r * 0.5), Vector2(r * 0.9, r * 0.75), Vector2(r, r * 1.05), Vector2(r * 0.8, r * 1.3), Vector2(0.0, r * 1.38)]), c, 12)
	xf = was
## a flat round in any plane (n: the way it looks), in the frame now in use
func _disc(m: String, c: Vector3, r: float, n: Vector3, col: Color, sides := 16, det := true) -> void:
	var was := xf; xf = was * toward(n, c); k(m, det).disc(Vector3.ZERO, r, col, sides); xf = was
## a bar pull across a drawer: two posts and the bar between them, standing out along +z (in the frame now in use)
func _pull(m: float, y: float, z: float, hw: float) -> void:
	var kb := k("brass", true)
	kb.tube(PackedVector3Array([Vector3(m - hw, y, z + 0.42), Vector3(m + hw, y, z + 0.42)]), 0.1, KNOB, 8, true)
	for s in [-1.0, 1.0]: kb.tube(PackedVector3Array([Vector3(m + s * (hw - 0.18), y, z), Vector3(m + s * (hw - 0.18), y, z + 0.42)]), 0.075, KNOB, 6)

# ---------------- the room's shell ----------------
## (its shell: RoomArt.shell is the room's) the kitchen round you: the tiled floor, the ceiling, the walls with their mouldings, the window over the sink, the door,
## the tiles behind the counters
func kitchen_shell() -> void:
	_kfloor(); _kceiling(); _kwalls(); _kwindow(); _kdoor(); _splash(); region = "room"

func _kfloor() -> void:
	if not keep: return
	region = "floor"; var n := 14; var rows := []; var uvs := []
	for j in n + 1:   # (rows along x, one for each z: its face looks up)
		var row := PackedVector3Array(); var ur := PackedVector2Array()
		for i in n + 1:
			var x := -HALF + 2.0 * HALF * i / n; var z := -HALF + 2.0 * HALF * j / n
			row.push_back(Vector3(x, 0.0, z)); ur.push_back(Vector2(x, z))
		rows.push_back(row); uvs.push_back(ur)
	k("tile").grid(rows, func(r: int, c: int) -> Color:   # (a shade apart here and there: the tiles' picture repeats each 10 m)
		var h := fposmod(sin(r * 12.9898 + c * 78.233) * 43758.5453, 1.0)
		return Color(1, 1, 1).darkened(0.07 * h), uvs)

func _kceiling() -> void:
	if not keep: return
	region = "ceil"; var rows := []; var n := 8
	for i in n + 1:   # (rows along z, one for each x: its face looks down)
		var row := PackedVector3Array()
		for j in n + 1: row.push_back(Vector3(-HALF + 2.0 * HALF * i / n, TOP, -HALF + 2.0 * HALF * j / n))
		rows.push_back(row)
	k("ceil").grid(rows, func(r: int, c: int) -> Color:
		var e := minf(minf(r, n - r), minf(c, n - c)) / (n / 2.0)
		return CEIL_K.darkened(0.12 * (1.0 - e)))

## the walls round the window and the door, the crown under the ceiling, the skirting where no counter stands
func _kwalls() -> void:
	if not keep: return
	region = "walls"; var W: Array = ToyKitchen.WIN; var D: Array = ToyKitchen.DOOR
	_kface(CORNERS[0], CORNERS[1], 0.0, TOP); _kface(CORNERS[3], CORNERS[0], 0.0, TOP)
	var wa := Vector3(HALF, 0, W[0]); var wb := Vector3(HALF, 0, W[1])
	_kface(CORNERS[1], wa, 0.0, TOP); _kface(wb, CORNERS[2], 0.0, TOP); _kface(wa, wb, 0.0, W[2]); _kface(wa, wb, W[3], TOP)
	var da := Vector3(D[1], 0, HALF); var db := Vector3(D[0], 0, HALF)
	_kface(CORNERS[2], da, 0.0, TOP); _kface(db, CORNERS[3], 0.0, TOP); _kface(da, db, D[2], TOP)
	_trim(CROWN, [0, 1, 2, 3])
	var dx := float(D[1]) + 1.32
	_skirt([Vector3(HALF, 0, 24.0), CORNERS[2], Vector3(dx, 0, HALF)]); _skirt([Vector3(-dx, 0, HALF), CORNERS[3], Vector3(-HALF, 0, 24.0)])
## a wall's face from a to b (along the wall), y0 to y1, looking into the room: a little darker toward the floor
func _kface(a: Vector3, b: Vector3, y0: float, y1: float) -> void:
	var hs := [y0]
	for h in [5.0, 18.0]:
		if h > y0 + 0.01 and h < y1 - 0.01: hs.push_back(h)
	hs.push_back(y1)
	var rows := []
	for p: Vector3 in [a, b]:
		var row := PackedVector3Array()
		for h: float in hs: row.push_back(Vector3(p.x, h, p.z))
		rows.push_back(row)
	k("paint").grid(rows, func(_r: int, c: int) -> Color: return WALL_K.darkened(0.08 * (1.0 - smoothstep(0.0, 18.0, float(hs[c])))))
## the skirting along these points of the walls: mitred where it turns, cut square and capped at its two ends
func _skirt(pts: Array) -> void:
	var kt := k("paint"); var rows := []; var m := pts.size(); var offs := []
	for i in m:
		var p: Vector3 = pts[i]; var d0 := Vector3.ZERO; var d1 := Vector3.ZERO
		if i > 0: d0 = (p - (pts[i - 1] as Vector3)).normalized()
		if i < m - 1: d1 = ((pts[i + 1] as Vector3) - p).normalized()
		if i == 0: d0 = d1
		if i == m - 1: d1 = d0
		var s0 := d0.cross(Vector3.UP); var s1 := d1.cross(Vector3.UP); var mv := (s0 + s1) / (1.0 + s0.dot(s1))
		var row := PackedVector3Array()
		for q: Vector2 in BASE: row.push_back(p + mv * q.x + Vector3.UP * q.y)
		rows.push_back(row); offs.push_back(mv)
	kt.grid(rows, TRIM_K)
	var poly := PackedVector2Array(BASE); poly.push_back(Vector2.ZERO)
	var tri_i := Geometry2D.triangulate_polygon(poly)
	for e in [0, m - 1]:
		var p: Vector3 = pts[e]; var s: Vector3 = offs[e]
		var dn: Vector3 = ((pts[0] as Vector3) - (pts[1] as Vector3)).normalized() if e == 0 else ((pts[m - 1] as Vector3) - (pts[m - 2] as Vector3)).normalized()
		for t in range(0, tri_i.size(), 3):
			var q0 := poly[tri_i[t]]; var q1 := poly[tri_i[t + 1]]; var q2 := poly[tri_i[t + 2]]
			kt.tri(p + s * q0.x + Vector3.UP * q0.y, p + s * q1.x + Vector3.UP * q1.y, p + s * q2.x + Vector3.UP * q2.y, dn, TRIM_K)

## the window in the east wall over the sink: its reveal, the garden beyond its glass, its sashes and glazing bars, the casing,
## sill and apron (the room's); a café rod across its middle with two red gingham curtains on it, a ruffled valance at its top
func _kwindow() -> void:
	if not keep: return
	region = "walls"; var W: Array = ToyKitchen.WIN
	var z0: float = W[0]; var z1: float = W[1]; var y0: float = W[2]; var y1: float = W[3]; var X := HALF; var D := 0.9
	var kp := k("paint")
	kp.quad(Vector3(X, y0, z0), Vector3(X + D, y0, z0), Vector3(X + D, y0, z1), Vector3(X, y0, z1), Vector3.UP, TRIM_K)
	kp.quad(Vector3(X, y1, z0), Vector3(X + D, y1, z0), Vector3(X + D, y1, z1), Vector3(X, y1, z1), Vector3.DOWN, TRIM_K)
	kp.quad(Vector3(X, y0, z0), Vector3(X + D, y0, z0), Vector3(X + D, y1, z0), Vector3(X, y1, z0), Vector3.BACK, TRIM_K)
	kp.quad(Vector3(X, y0, z1), Vector3(X + D, y0, z1), Vector3(X + D, y1, z1), Vector3(X, y1, z1), Vector3.FORWARD, TRIM_K)
	region = "view"
	k("view").quad(Vector3(X + D, y0, z0), Vector3(X + D, y0, z1), Vector3(X + D, y1, z1), Vector3(X + D, y1, z0), Vector3.LEFT, Color(1, 1, 1), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	region = "walls"; kp = k("paint")
	var fx0 := X + 0.35; var fx1 := X + 0.75; var zm := (z0 + z1) / 2.0; var ym := (y0 + y1) / 2.0
	for b in [[z0, z0 + 1.0, y0, y1], [z1 - 1.0, z1, y0, y1], [zm - 0.5, zm + 0.5, y0, y1], [z0, z1, y1 - 1.0, y1], [z0, z1, y0, y0 + 1.2], [z0, z1, ym - 0.6, ym + 0.6]]:
		kp.box(Vector3(fx0, b[2], b[0]), Vector3(fx1, b[3], b[1]), TRIM_K, 0, 0.06)
	for zz in [(z0 + zm) / 2.0, (zm + z1) / 2.0]: kp.box(Vector3(fx0 + 0.1, y0, zz - 0.15), Vector3(fx1 - 0.05, y1, zz + 0.15), TRIM_K, 0, 0.04)
	for yy in [(y0 + ym) / 2.0, (ym + y1) / 2.0]: kp.box(Vector3(fx0 + 0.1, yy - 0.15, z0), Vector3(fx1 - 0.05, yy + 0.15, z1), TRIM_K, 0, 0.04)
	kp.box(Vector3(X - 0.3, y0, z0 - 1.5), Vector3(X, y1 + 1.5, z0), TRIM_K, 0, 0.08); kp.box(Vector3(X - 0.3, y0, z1), Vector3(X, y1 + 1.5, z1 + 1.5), TRIM_K, 0, 0.08)
	kp.box(Vector3(X - 0.3, y1, z0 - 1.5), Vector3(X, y1 + 1.5, z1 + 1.5), TRIM_K, 0, 0.08); kp.box(Vector3(X - 0.45, y1 + 1.5, z0 - 1.8), Vector3(X, y1 + 1.8, z1 + 1.8), TRIM_K, 0, 0.06)
	kp.box(Vector3(X - 1.3, y0 - 0.7, z0 - 2.0), Vector3(X + D, y0, z1 + 2.0), TRIM_K, 0, 0.1)
	kp.box(Vector3(X - 0.3, y0 - 2.4, z0 - 1.2), Vector3(X, y0 - 0.7, z1 + 1.2), TRIM_K, 0, 0.06)
	# the café rod in the reveal, its two curtains, the valance
	var rx := X + 0.18; var ry := ym + 0.4; var km := k("brass", true)
	km.tube(PackedVector3Array([Vector3(rx, ry, z0 + 0.05), Vector3(rx, ry, z1 - 0.05)]), 0.11, KNOB, 8)
	for zz in [z0 + 0.2, z1 - 0.2]: km.ball(Vector3(rx, ry, zz), Vector3(0.2, 0.2, 0.2), KNOB, 8, 5)
	region = "curtain"
	_cafe(z0 + 0.25, zm - 0.35, rx + 0.08, ry - 0.15, y0 + 0.35, 0.0)
	_cafe(zm + 0.35, z1 - 0.25, rx + 0.08, ry - 0.15, y0 + 0.35, 1.7)
	var rows := []; var n := 48
	for j in 7:   # the valance: gathered under the window's head, its hem in scallops
		var row := PackedVector3Array()
		for i in n + 1:
			var f := float(i) / n; var hem := y1 - 3.3 + 0.55 * (1.0 - absf(sin(f * PI * 4.0)))
			row.push_back(Vector3(X + 0.12 + 0.1 * sin(f * TAU * 9.0) * (0.4 + 0.6 * j / 6.0), lerpf(y1 - 0.1, hem, j / 6.0), lerpf(z0 + 0.05, z1 - 0.05, f)))
		rows.push_back(row)
	k("gingham_red").grid(rows, Color.WHITE, [], true)
	region = "walls"
## a café curtain hung at x from 'top' down to 'foot', za to zb, in soft folds, gathered at its rod
func _cafe(za: float, zb: float, x: float, top: float, foot: float, ph: float) -> void:
	var rows := []; var n := 22; var m := 8; var zc := (za + zb) / 2.0; var hw := (zb - za) / 2.0
	for j in m + 1:
		var v := float(j) / m; var y := lerpf(top, foot, v); var row := PackedVector3Array(); var spread := lerpf(0.82, 1.0, v)
		for i in n + 1:
			var f := float(i) / n
			row.push_back(Vector3(x + 0.08 * sin(f * TAU * 3.5 + ph) * (0.5 + 0.5 * v), y, zc + (f * 2.0 - 1.0) * hw * spread))
		rows.push_back(row)
	k("gingham_red").grid(rows, Color.WHITE, [], true)

## the door in the south wall, shut: four raised panels in its stiles and rails, white; the casing round it, the blocks at
## its feet, its brass knob on a round plate and the keyhole under it
func _kdoor() -> void:
	if not keep: return
	region = "door"; var D: Array = ToyKitchen.DOOR; var x0: float = D[0]; var x1: float = D[1]; var h: float = D[2]; var Z := HALF
	var ks := k("satin"); var c := WHITE_P
	ks.quad(Vector3(x0, 0, Z), Vector3(x0, 0, Z + 0.6), Vector3(x0, h, Z + 0.6), Vector3(x0, h, Z), Vector3.RIGHT, c.darkened(0.08))
	ks.quad(Vector3(x1, 0, Z), Vector3(x1, h, Z), Vector3(x1, h, Z + 0.6), Vector3(x1, 0, Z + 0.6), Vector3.LEFT, c.darkened(0.08))
	ks.quad(Vector3(x0, h, Z), Vector3(x0, h, Z + 0.6), Vector3(x1, h, Z + 0.6), Vector3(x1, h, Z), Vector3.DOWN, c.darkened(0.12))
	var zf := Z + 0.12; var sw := 1.55; var xm := (x0 + x1) / 2.0
	ks.box(Vector3(x0, 0.05, zf + 0.15), Vector3(x1, h, Z + 0.6), c.darkened(0.04), 0, 0.0, Vector2.ZERO, 16)
	for s in [[x0, x0 + sw], [x1 - sw, x1]]: ks.box(Vector3(s[0], 0.05, zf), Vector3(s[1], h, zf + 0.15), c, 1, 0.07)
	for s in [[2.6, 13.6], [15.6, h - sw]]: ks.box(Vector3(xm - 0.7, s[0], zf), Vector3(xm + 0.7, s[1], zf + 0.15), c, 1, 0.07)   # (the middle one between the rails: over them the two flickered in one another)
	for r in [[0.05, 2.6], [13.6, 15.6], [h - sw, h]]: ks.box(Vector3(x0 + sw, r[0], zf), Vector3(x1 - sw, r[1], zf + 0.15), c, 0, 0.07)
	for p in [[x0 + sw, xm - 0.7, 2.6, 13.6], [xm + 0.7, x1 - sw, 2.6, 13.6], [x0 + sw, xm - 0.7, 15.6, h - sw], [xm + 0.7, x1 - sw, 15.6, h - sw]]:
		ks.box(Vector3(p[0] + 0.4, p[2] + 0.4, zf + 0.06), Vector3(p[1] - 0.4, p[3] - 0.4, zf + 0.16), c.lightened(0.03), 0, 0.24)
	var kt := k("paint")
	kt.box(Vector3(x0 - 1.2, 0, Z - 0.3), Vector3(x0, h + 1.2, Z), TRIM_K, 1, 0.08); kt.box(Vector3(x1, 0, Z - 0.3), Vector3(x1 + 1.2, h + 1.2, Z), TRIM_K, 1, 0.08)
	kt.box(Vector3(x0 - 1.2, h, Z - 0.3), Vector3(x1 + 1.2, h + 1.2, Z), TRIM_K, 0, 0.08); kt.box(Vector3(x0 - 1.45, h + 1.2, Z - 0.42), Vector3(x1 + 1.45, h + 1.55, Z), TRIM_K, 0, 0.06)
	for s in [[x0 - 1.32, x0], [x1, x1 + 1.32]]: kt.box(Vector3(s[0], 0, Z - 0.4), Vector3(s[1], 2.7, Z), TRIM_K, 1, 0.06)
	var kp := Vector3(x1 - 2.1, 14.6, zf)
	_disc("brass", kp + Vector3(0, 0, -0.02), 0.75, Vector3.FORWARD, KNOB, 20)
	knob(kp, Vector3.FORWARD, 0.55, KNOB, "brass")
	_disc("paint", kp + Vector3(0, -1.6, -0.02), 0.16, Vector3.FORWARD, Color("2a2622"), 10)

## the white tiles behind the counters, from the stone up to the wall cabinets (under the window, up to its sill)
func _splash() -> void:
	if not keep: return
	region = "splash"; var ks := k("subway"); var y0 := ToyKitchen.COUNTER_Y; var y1: float = ToyKitchen.UPPER[0]; var e := 0.04
	var W: Array = ToyKitchen.WIN; var sill := float(W[2]) - 0.7
	_tiles(ks, Vector3(-HALF, 0, -HALF + e), Vector3(HALF, 0, -HALF + e), y0, y1)
	_tiles(ks, Vector3(-HALF + e, 0, 24.0), Vector3(-HALF + e, 0, -HALF), y0, y1)
	_tiles(ks, Vector3(HALF - e, 0, -HALF), Vector3(HALF - e, 0, W[0]), y0, y1)
	_tiles(ks, Vector3(HALF - e, 0, W[0]), Vector3(HALF - e, 0, W[1]), y0, sill)
	_tiles(ks, Vector3(HALF - e, 0, W[1]), Vector3(HALF - e, 0, 24.0), y0, y1)
	# a rounded edge tile along the top where it shows (the east wall, between the cabinets and the window), and down the end
	# of each run
	for s in [[-62.0, float(W[0])], [float(W[1]), -12.0]]: ks.box(Vector3(HALF - 0.2, y1 - 0.25, s[0]), Vector3(HALF, y1, s[1]), Color(1, 1, 1), 0, 0.08)
	ks.box(Vector3(HALF - 0.2, y0, 23.8), Vector3(HALF, y1, 24.0), Color(1, 1, 1), 0, 0.08); ks.box(Vector3(-HALF, y0, 23.8), Vector3(-HALF + 0.2, y1, 24.0), Color(1, 1, 1), 0, 0.08)
## a stretch of the wall's tiles from a to b (seen from the room, a on the left), y0 to y1
func _tiles(kt: RoomKit, a: Vector3, b: Vector3, y0: float, y1: float) -> void:
	var L := a.distance_to(b); var n := (b - a).normalized().cross(Vector3.UP)
	kt.quad(a + Vector3(0, y0, 0), b + Vector3(0, y0, 0), b + Vector3(0, y1, 0), a + Vector3(0, y1, 0), n, Color(1, 1, 1), Vector2(0, -y0), Vector2(L, -y0), Vector2(L, -y1), Vector2(0, -y1))

# ---------------- the counters ----------------
## a counter as ToyKitchen._counter lays it, its front looking 'front': its marble top, the teal carcass behind its doors, the
## dark toe kick, shaker doors with a drawer over each along its front from f0 to f1 (where nothing stands against it: places
## in the room), a finished panel at each end named in 'ends'; 'special': [from, to, kind] along its front: "oven" (left for
## the hob to draw) or "dishwasher"
func counter(x0: float, z0: float, x1: float, z1: float, front: String, f0 := -INF, f1 := INF, ends: Array = [], special: Array = [], tuck := "") -> void:
	if not live() or front == "": return
	var R := _run(x0, z0, x1, z1, front); var L: float = R[1]; var D: float = R[2]; xf = R[0]
	var Y := ToyKitchen.COUNTER_Y; var TT := ToyKitchen.TOP_T; var DI := ToyKitchen.DOOR_IN; var KK: Vector2 = ToyKitchen.KICK
	var st := false; var en := false
	for e: String in ends:
		if _end_at(e, front) == 0: st = true
		else: en = true
	var tk := -1 if tuck == "" else _end_at(tuck, front)   # (its end tucked under the top of the counter it meets: on to meet that one's front)
	bx("marble", Vector3(0, Y - TT, -D), Vector3(L, Y, 0), Color(1, 1, 1), 0, 0.12)
	var kc := k("satin")
	kc.box(Vector3(-DI if tk == 0 else 0.0, KK.x, -D + 0.3), Vector3(L + DI if tk == 1 else L, Y - TT, -DI - 0.3), CAB_DK, 0, 0.0, Vector2.ZERO, 1 | 2 | 4 | 8 | 32)
	kc.box(Vector3(-KK.y if tk == 0 else 0.0, 0, -D + 0.3), Vector3(L + KK.y if tk == 1 else L, KK.x, -KK.y), Color("273334"), 0, 0.0, Vector2.ZERO, 1 | 2 | 4 | 8 | 32)
	if tk >= 0:   # (a filler there, flush with its doors, as in an inside corner)
		var fx := -DI if tk == 0 else L
		kc.box(Vector3(fx, KK.x, -D + 0.2), Vector3(fx + DI, Y - TT, -DI), CAB, 1, 0.04)
	for e in [[st, 0.0], [en, L - 0.6]]:
		if e[0]: kc.box(Vector3(e[1], 0, -D + 0.2), Vector3(float(e[1]) + 0.6, Y - TT, -DI), CAB, 1, 0.08)
	var fa := _along(f0, x0, z0, x1, z1, front); var fb := _along(f1, x0, z0, x1, z1, front)
	var a := clampf(minf(fa, fb), 0.0, L); var b := clampf(maxf(fa, fb), 0.0, L)
	if st: a = maxf(a, 0.6)
	if en: b = minf(b, L - 0.6)
	var cuts: Array = []
	for s: Array in special:
		var sa := _along(s[0], x0, z0, x1, z1, front); var sb := _along(s[1], x0, z0, x1, z1, front)
		cuts.push_back([minf(sa, sb), maxf(sa, sb), s[2]])
	cuts.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	var at := a
	for c: Array in cuts:
		if c[0] > at + 0.5: _fronts(at, minf(c[0], b))
		at = maxf(at, c[1])
		if c[2] == "dishwasher": _dishwasher(c[0], c[1])
	if b > at + 0.5: _fronts(at, b)
	xf = Transform3D.IDENTITY
## a counter's fronts from u0 to u1 (its own x): a drawer over a door in each part about 7.5 m wide
func _fronts(u0: float, u1: float) -> void:
	var w := u1 - u0; var n := maxi(roundi(w / 7.5), 1); var zf := -ToyKitchen.DOOR_IN; var zb := zf - 0.3
	for i in n:
		var a := u0 + w * i / n + 0.07; var b := u0 + w * (i + 1) / n - 0.07
		k("satin").box(Vector3(a, 11.45, zb), Vector3(b, 13.82, zf), CAB, 0, 0.09)
		_pull((a + b) / 2.0, 12.64, zf, minf(1.1, (b - a) * 0.2))
		_door(a, b, 1.35, 11.25, zb, zf, i % 2 == 1, 10.0)
## a shaker door from a to b (its own x), y0 to y1, standing from zb out to zf: its stiles and rails round a panel set back,
## its knob at 'ky' on the side away from its hinges
func _door(a: float, b: float, y0: float, y1: float, zb: float, zf: float, knob_left: bool, ky: float, c := CAB) -> void:
	var kc := k("satin"); var f := minf(0.72, (b - a) * 0.16)
	kc.box(Vector3(a, y0, zb), Vector3(a + f, y1, zf), c, 1, 0.05); kc.box(Vector3(b - f, y0, zb), Vector3(b, y1, zf), c, 1, 0.05)
	kc.box(Vector3(a + f, y0, zb), Vector3(b - f, y0 + f, zf), c, 0, 0.05); kc.box(Vector3(a + f, y1 - f, zb), Vector3(b - f, y1, zf), c, 0, 0.05)
	kc.box(Vector3(a + f, y0 + f, zb), Vector3(b - f, y1 - f, zf - 0.14), c.darkened(0.04), 1, 0.03)
	_knob(Vector3(a + 0.72 if knob_left else b - 0.72, ky, zf), Vector3.BACK, 0.32)
## the dishwasher in a counter's front from a to b: steel, its dark control strip and lights, a long chrome handle
func _dishwasher(a: float, b: float) -> void:
	var zf := -ToyKitchen.DOOR_IN; var zb := zf - 0.3
	k("steel").box(Vector3(a + 0.07, 1.35, zb), Vector3(b - 0.07, 12.05, zf), STEEL_C, 0, 0.08)
	k("glass").box(Vector3(a + 0.07, 12.2, zb), Vector3(b - 0.07, 13.82, zf), Color("1b1d21"), 0, 0.06)
	var kg := k("glow", true)
	for i in 3:
		var x := b - 1.0 - i * 0.6
		kg.quad(Vector3(x - 0.12, 12.9, zf + 0.01), Vector3(x + 0.12, 12.9, zf + 0.01), Vector3(x + 0.12, 13.14, zf + 0.01), Vector3(x - 0.12, 13.14, zf + 0.01), Vector3.BACK, Color("5ff0c8") if i == 0 else Color("2a6b5e"))
	var kc := k("chrome")
	kc.tube(PackedVector3Array([Vector3(a + 0.9, 11.15, zf + 0.55), Vector3(b - 0.9, 11.15, zf + 0.55)]), 0.13, CHROME_C, 10, true)
	for x in [a + 1.25, b - 1.25]: kc.tube(PackedVector3Array([Vector3(x, 11.15, zf), Vector3(x, 11.15, zf + 0.55)]), 0.1, CHROME_C, 8)

## the east run's top round the sink's hole (its strip along the front is a counter of its own), the panel at its south end
func east_top(_x0: float, z0: float, x1: float, z1: float, K: Array) -> void:
	if not live(): return
	var Y := ToyKitchen.COUNTER_Y; var y0 := Y - ToyKitchen.TOP_T
	for r in [[K[0], z0, x1, K[1]], [K[0], K[3], x1, z1], [K[2], K[1], x1, K[3]]]:
		bx("marble", Vector3(r[0], y0, r[1]), Vector3(r[2], Y, r[3]), Color(1, 1, 1), 0, 0.12)
	k("satin").box(Vector3(K[0], 0, z1 - 0.6), Vector3(x1, y0, z1), CAB, 0, 0.08)

## the gas hob on the north counter, the stone round it: black enamel with a steel edge, four burners (a dark well, a brass
## crown, a black cap), two cast iron grates; and the oven under it in the counter's front: its control strip with four knobs
## and a clock, its door of steel round a dark window with a towel-bar handle, the drawer under it
func hob(_x0: float, _x1: float, _z0: float, _z1: float, burners: Array, _br: float) -> void:
	if not live(): return
	var Y := ToyKitchen.COUNTER_Y; var ke := k("enamel"); var km := k("metal"); var ks := k("steel")
	var hx := 8.6; var hz0 := -68.2; var hz1 := -53.6
	ke.box(Vector3(-hx, Y, hz0), Vector3(hx, Y + 0.08, hz1), Color("16171a"), 0, 0.04, Vector2.ZERO, 8)
	for r in [[-hx - 0.25, hz0 - 0.25, hx + 0.25, hz0], [-hx - 0.25, hz1, hx + 0.25, hz1 + 0.25], [-hx - 0.25, hz0, -hx, hz1], [hx, hz0, hx + 0.25, hz1]]:
		ks.box(Vector3(r[0], Y, r[1]), Vector3(r[2], Y + 0.1, r[3]), STEEL_C, 0, 0.03, Vector2.ZERO, 8)
	for b: Vector2 in burners:
		var c := Vector3(b.x, Y + 0.08, b.y)
		km.disc(c + Vector3(0, 0.005, 0), 1.8, Color("393b40"), 28)
		k("brass").lathe(c, PackedVector2Array([Vector2(1.48, 0.0), Vector2(1.48, 0.17), Vector2(1.4, 0.27), Vector2(1.12, 0.3)]), Color("b8893c"), 28)
		ke.lathe(c + Vector3(0, 0.27, 0), PackedVector2Array([Vector2(1.24, 0.0), Vector2(1.22, 0.07), Vector2(1.02, 0.15), Vector2(0.6, 0.2), Vector2(0.0, 0.21)]), Color("121214"), 28)
	for side in [-1.0, 1.0]:
		var gx0: float = -8.35 if side < 0.0 else 1.05; var gx1: float = -1.05 if side < 0.0 else 8.35; var y0 := Y + 0.08; var y1 := Y + 0.42
		var bars := [[gx0, hz0 + 0.25, gx1, hz0 + 0.6], [gx0, hz1 - 0.6, gx1, hz1 - 0.25], [gx0, hz0 + 0.25, gx0 + 0.35, hz1 - 0.25], [gx1 - 0.35, hz0 + 0.25, gx1, hz1 - 0.25], [gx0, -61.18, gx1, -60.82]]
		for b: Vector2 in burners:
			if signf(b.x) != side: continue
			var q := 1.55; var zn := hz0 + 0.6 if b.y < -61.0 else -60.82; var zs := -61.18 if b.y < -61.0 else hz1 - 0.6
			bars.append_array([[b.x + q, b.y - 0.17, gx1 - 0.35, b.y + 0.17], [gx0 + 0.35, b.y - 0.17, b.x - q, b.y + 0.17], [b.x - 0.17, zn, b.x + 0.17, b.y - q], [b.x - 0.17, b.y + q, b.x + 0.17, zs]])
		for r: Array in bars: km.box(Vector3(r[0], y0, r[1]), Vector3(r[2], y1, r[3]), IRON, 0, 0.06)
	# the oven, in the counter's front
	var zf := ToyKitchen.FRONT_N - ToyKitchen.DOOR_IN; var zb := zf - 0.3
	var ox := 9.93   # (its sides: as a door's beside it, 0.07 in from the cut in the counter's front)
	ks.box(Vector3(-ox, 11.45, zb), Vector3(ox, 13.82, zf), Color("b7bcc2"), 0, 0.06)
	for x in [-7.6, -4.7, 4.7, 7.6]: _oven_knob(Vector3(x, 12.63, zf))
	k("glass").box(Vector3(-2.4, 12.05, zb), Vector3(2.4, 13.2, zf + 0.03), Color("0f1113"), 0, 0.05)
	var kg := k("glow", true); var dc := Color("6fe3d8")
	for d in [[-1.75, -1.05], [-0.85, -0.15], [0.35, 1.05], [1.25, 1.95]]:   # the clock's four digits (bars of light) and its colon
		for yy in [12.3, 12.62, 12.94]: kg.quad(Vector3(d[0], yy - 0.05, zf + 0.035), Vector3(d[1], yy - 0.05, zf + 0.035), Vector3(d[1], yy + 0.05, zf + 0.035), Vector3(d[0], yy + 0.05, zf + 0.035), Vector3.BACK, dc)
	for yy in [12.45, 12.8]: kg.quad(Vector3(0.05, yy - 0.06, zf + 0.035), Vector3(0.17, yy - 0.06, zf + 0.035), Vector3(0.17, yy + 0.06, zf + 0.035), Vector3(0.05, yy + 0.06, zf + 0.035), Vector3.BACK, dc)
	ks.box(Vector3(-ox, 2.7, zb), Vector3(ox, 11.25, zf), Color("c0c5cb"), 0, 0.08)
	k("glass").box(Vector3(-7.3, 4.3, zb), Vector3(7.3, 9.35, zf + 0.05), Color("1b1e22"), 0, 0.14)
	var kc := k("chrome")
	kc.tube(PackedVector3Array([Vector3(-7.9, 10.3, zf + 0.85), Vector3(7.9, 10.3, zf + 0.85)]), 0.17, CHROME_C, 12, true)
	for x in [-7.1, 7.1]: kc.tube(PackedVector3Array([Vector3(x, 10.3, zf), Vector3(x, 10.3, zf + 0.85)]), 0.13, CHROME_C, 8)
	ks.box(Vector3(-ox, 1.35, zb), Vector3(ox, 2.55, zf), Color("aeb3b9"), 0, 0.05)
	kc.box(Vector3(-2.0, 1.75, zf), Vector3(2.0, 2.05, zf + 0.3), CHROME_C, 0, 0.08)
## one of the oven's knobs: a chrome skirt, a black knob, the white line that shows where it points
func _oven_knob(p: Vector3) -> void:
	xf = toward(Vector3.BACK, p)
	k("chrome", true).cyl(Vector3.ZERO, 0.62, 0.6, 0.08, CHROME_C, 20)
	k("plastic", true).lathe(Vector3(0, 0.08, 0), PackedVector2Array([Vector2(0.46, 0.0), Vector2(0.46, 0.38), Vector2(0.4, 0.48), Vector2(0.0, 0.5)]), Color("1c1c1f"), 18)
	k("paint", true).box(Vector3(-0.045, 0.575, 0.05), Vector3(0.045, 0.6, 0.38), Color("e8e4da"))
	xf = Transform3D.IDENTITY

## a shelf along the north wall (oak, its edges eased), on black iron brackets clear of what stands under it
func shelf(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float) -> void:
	if not live(): return
	wood(Vector3(x0, y0, z0), Vector3(x1, y1, z1), Color("c98f55"), 0, 0.14)
	var xs: Array = [x0 + 1.7, -37.0, x1 - 1.6] if x1 < 0.0 else [x0 + 2.5, 26.0, 35.0, x1 - 1.7]
	var km := k("metal"); var c := Color("26272a"); var w := 0.16
	for x: float in xs:
		km.box(Vector3(x - w, y0 - 5.0, z0), Vector3(x + w, y0, z0 + 0.3), c, 1, 0.05)
		km.box(Vector3(x - w, y0 - 0.3, z0), Vector3(x + w, y0, z1 - 1.0), c, 2, 0.05)
		var path := PackedVector3Array()
		for i in 9:
			var t := float(i) / 8.0
			path.push_back(Vector3(x, lerpf(y0 - 4.6, y0 - 0.3, sin(t * PI * 0.5)), lerpf(z0 + 0.3, z1 - 3.4, 1.0 - cos(t * PI * 0.5))))
		km.tube(path, 0.12, c, 6)
		for yy in [y0 - 1.2, y0 - 4.0]: _disc("metal", Vector3(x, yy, z0 + 0.31), 0.09, Vector3.BACK, Color("6d6f74"), 8)

## the hood over the hob: its steel ledge (a walk at the shelf's height) with its buttons and two lights under it, its
## canopy (a band, then sloping in to the chimney), its filter, the chimney up to the ceiling
func hood(x0: float, x1: float, z0: float, zf: float, zs: float, yu: float, yt: float, yh: float) -> void:
	if not live(): return
	var ks := k("steel"); var c := STEEL_C
	ks.box(Vector3(x0, yu, zf), Vector3(x1, yt, zs), c, 0, 0.12)
	for i in 5: _disc("chrome", Vector3(-3.0 + i * 1.5, (yu + yt) / 2.0, zs + 0.01), 0.22, Vector3.BACK, Color("2a2c30") if i != 2 else CHROME_C, 12)
	var kg := k("glow")
	for x in [-6.0, 6.0]: kg.disc(Vector3(x, yu - 0.01, (zf + zs) / 2.0), 0.85, Color("fff1d2"), 20, 0.0, false)
	var b := 1.4
	ks.box(Vector3(x0, yt, z0), Vector3(x1, yt + b, zf), c, 0, 0.1, Vector2.ZERO, 32)
	var cx := 5.0; var cz := -64.0; var yb := yt + b
	ks.quad(Vector3(x0, yb, zf), Vector3(x1, yb, zf), Vector3(cx, yh, cz), Vector3(-cx, yh, cz), Vector3(0, 0.29, 0.957), c)
	ks.quad(Vector3(x0, yb, z0), Vector3(x0, yb, zf), Vector3(-cx, yh, cz), Vector3(-cx, yh, z0), Vector3(-0.636, 0.771, 0), c.darkened(0.04))
	ks.quad(Vector3(x1, yb, zf), Vector3(x1, yb, z0), Vector3(cx, yh, z0), Vector3(cx, yh, cz), Vector3(0.636, 0.771, 0), c.darkened(0.04))
	ks.box(Vector3(-cx, yh, z0), Vector3(cx, TOP, cz), c, 1, 0.08, Vector2.ZERO, 4 | 32)
	ks.box(Vector3(-cx - 0.1, 38.2, z0), Vector3(cx + 0.1, 38.5, cz + 0.1), c.darkened(0.08), 0, 0.03, Vector2.ZERO, 32)
	var km := k("metal")
	km.quad(Vector3(x0 + 0.8, yt - 0.01, z0 + 0.8), Vector3(x1 - 0.8, yt - 0.01, z0 + 0.8), Vector3(x1 - 0.8, yt - 0.01, zf - 0.6), Vector3(x0 + 0.8, yt - 0.01, zf - 0.6), Vector3.DOWN, Color("6a6e74"))
	for i in 12:
		var x := lerpf(x0 + 1.2, x1 - 1.2, i / 11.0)
		km.box(Vector3(x - 0.08, yt - 0.06, z0 + 0.8), Vector3(x + 0.08, yt - 0.01, zf - 0.6), Color("4d5157"))

## a row of wall cabinets (cream, shaker doors with their knobs low), their cornice, a light under the front of the north ones;
## a finished panel at each end named in 'ends'
func wall_cabinets(x0: float, z0: float, x1: float, z1: float, front: String, ends: Array = []) -> void:
	if not live(): return
	var R := _run(x0, z0, x1, z1, front); var L: float = R[1]; var D: float = R[2]; xf = R[0]
	var y0: float = ToyKitchen.UPPER[0]; var y1: float = ToyKitchen.UPPER[1]; var c := CAB_UP; var kc := k("satin")
	var st := false; var en := false
	for e: String in ends:
		if _end_at(e, front) == 0: st = true
		else: en = true
	kc.box(Vector3(0, y0 + 0.3, -D), Vector3(L, y1 - 1.3, -0.3), c.darkened(0.35), 0, 0.0, Vector2.ZERO, 1 | 2 | 4 | 8 | 32)
	kc.box(Vector3(0, y0, -D), Vector3(L, y0 + 0.3, 0.0), c, 0, 0.05, Vector2.ZERO, 32)
	kc.box(Vector3(0, y1 - 1.3, -D), Vector3(L, y1 - 1.0, 0.0), c, 0, 0.05, Vector2.ZERO, 32)
	var crown := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.08, 0.06), Vector2(0.12, 0.22), Vector2(0.3, 0.4), Vector2(0.52, 0.7), Vector2(0.62, 0.86), Vector2(0.66, 1.0)])
	var rows := []
	for x in [0.0 if not st else -0.66, L if not en else L + 0.66]:
		var row := PackedVector3Array()
		for q: Vector2 in crown: row.push_back(Vector3(x, y1 - 1.0 + q.y, q.x))
		rows.push_back(row)
	kc.grid(rows, c)
	kc.box(Vector3(0.0 if not st else -0.66, y1 - 0.02, -D), Vector3(L if not en else L + 0.66, y1, 0.66), c, 0, 0.0, Vector2.ZERO, 8 | 32)
	for e in [[st, 0.0], [en, L - 0.4]]:
		if e[0]: kc.box(Vector3(e[1], y0, -D), Vector3(float(e[1]) + 0.4, y1 - 1.0, 0.0), c, 1, 0.06)
	var a := 0.4 if st else 0.0; var b := L - (0.4 if en else 0.0); var w := b - a; var n := maxi(roundi(w / 7.5), 1)
	for i in n:
		var u0 := a + w * i / n + 0.07; var u1 := a + w * (i + 1) / n - 0.07
		_door(u0, u1, y0 + 0.35, y1 - 1.35, -0.3, 0.0, i % 2 == 1, y0 + 1.3, c)
	if front == "+z" and absf(z0 + HALF) < 0.1:
		k("glow").quad(Vector3(0.6, y0 - 0.005, -1.25), Vector3(L - 0.6, y0 - 0.005, -1.25), Vector3(L - 0.6, y0 - 0.005, -0.95), Vector3(0.6, y0 - 0.005, -0.95), Vector3.DOWN, Color("fff0cf"))
	xf = Transform3D.IDENTITY

# ---------------- on the north counter ----------------
## a stand mixer (red enamel): its rounded base, the column at its back, the head lying over its steel bowl, the beater, a
## chrome band round its head
func mixer(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c := Color("c8413a"); var ke := k("enamel"); var mx := (lo.x + hi.x) / 2.0
	ke.cushion(Vector3(lo.x + 0.2, lo.y, lo.z + 0.2), Vector3(hi.x - 0.2, lo.y + 0.8, hi.z - 0.3), c, 0.35, 0.5, 0.0, 8)
	ke.cushion(Vector3(mx - 1.7, lo.y + 0.5, lo.z + 0.3), Vector3(mx + 1.7, hi.y - 1.6, lo.z + 3.1), c, 0.4, 0.4, 0.0, 8)
	ke.cushion(Vector3(mx - 1.75, hi.y - 3.3, lo.z + 0.2), Vector3(mx + 1.75, hi.y, hi.z - 0.3), c, 0.45, 0.55, 0.0, 10)
	var bc := Vector3(mx, lo.y + 0.8, hi.z - 2.65); var kc := k("chrome")
	kc.lathe(bc, PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.3, 0.05), Vector2(2.0, 0.6), Vector2(2.3, 1.5), Vector2(2.35, 2.25), Vector2(2.45, 2.32), Vector2(2.3, 2.3), Vector2(2.2, 1.5), Vector2(1.9, 0.7), Vector2(0.0, 0.15)]), CHROME_C, 28)
	kc.tube(PackedVector3Array([Vector3(mx, hi.y - 3.3, bc.z), Vector3(mx, bc.y + 1.2, bc.z)]), 0.16, CHROME_C, 8)
	kc.ball(Vector3(mx, bc.y + 0.95, bc.z), Vector3(0.9, 0.55, 0.25), CHROME_C, 12, 6)
	kc.box(Vector3(mx - 1.78, hi.y - 2.2, hi.z - 0.75), Vector3(mx + 1.78, hi.y - 0.9, hi.z - 0.55), CHROME_C, 0, 0.1)
	k("plastic", true).box(Vector3(mx + 1.6, lo.y + 3.4, lo.z + 1.0), Vector3(mx + 1.95, lo.y + 3.7, lo.z + 2.2), Color("e6e2da"), 0, 0.08)
## a stovetop kettle: cream enamel, its lid and knob, its spout curving up toward the room, its black handle over its top
func kettle(at: Vector3, r: float) -> void:
	if not live(): return
	var c := Color("efe3c6"); var ke := k("enamel")
	ke.lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.88, 0.0), Vector2(r, 0.25), Vector2(r * 0.99, 1.2), Vector2(r * 0.87, 2.3), Vector2(r * 0.63, 3.3), Vector2(r * 0.5, 3.6)]), c, 32)
	ke.lathe(at + Vector3(0, 3.6, 0), PackedVector2Array([Vector2(r * 0.52, 0.0), Vector2(r * 0.46, 0.35), Vector2(r * 0.22, 0.6), Vector2(0.0, 0.65)]), c, 28)
	k("plastic").ball(at + Vector3(0, 4.35, 0), Vector3(0.45, 0.35, 0.45), Color("1c1c1e"), 12, 6)
	var sp := PackedVector3Array(); var sr := PackedFloat32Array()
	for i in 7:
		var t := float(i) / 6.0
		sp.push_back(at + Vector3(0, 1.0 + 2.7 * t, r * (0.75 + 0.75 * sin(t * PI * 0.5)))); sr.push_back(lerpf(0.55, 0.22, t))
	ke.tube(sp, sr, c, 10)
	var hp := PackedVector3Array()
	for i in 11:
		var a := PI * i / 10.0
		hp.push_back(at + Vector3(-r * 0.5 * cos(a), 3.5 + 1.85 * sin(a), 0.0))
	k("plastic").tube(hp, 0.22, Color("1c1c1e"), 8)
## a stoneware crock of cooking things: a wooden spoon, a whisk, a ladle, a spatula, leaning out of it (all under the shelf)
func crock(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	k("ceramic").lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.9, 0.0), Vector2(r, 0.3), Vector2(r * 0.96, h * 0.9), Vector2(r * 1.02, h), Vector2(r * 0.88, h), Vector2(r * 0.84, h * 0.3)]), Color("6c8ba3"), 28)
	k("wood").disc(at + Vector3(0, h - ToyKitchen.CROCK_FULL, 0), r * 0.86, Color("4a3424"), 24)   # (full of them: its collider's top)
	var top := 21.5
	var kw := k("wood"); var tip := at + Vector3(-1.1, 0, 0.5); tip.y = top - 0.9
	kw.tube(PackedVector3Array([at + Vector3(-0.3, 0.5, 0.15), tip]), 0.16, Color("c7965e"), 8)
	k("wood").ball(tip + Vector3(-0.15, 0.55, 0.05), Vector3(0.42, 0.62, 0.22), Color("c7965e"), 10, 6)
	var wt := at + Vector3(0.9, 0, -0.3); wt.y = top - 2.4; var kc := k("chrome")
	kc.tube(PackedVector3Array([at + Vector3(0.2, 0.5, -0.1), wt]), 0.15, CHROME_C, 8)
	for i in 6:
		var a := PI * i / 6.0; var path := PackedVector3Array()
		for j in 9:
			var t := PI * j / 8.0
			path.push_back(wt + Vector3(cos(a) * 0.55 * sin(t), 1.15 - 1.15 * cos(t), sin(a) * 0.55 * sin(t)))
		kc.tube(path, 0.035, CHROME_C, 4)
	var lt := at + Vector3(0.3, 0, 1.0); lt.y = top - 1.2
	kc.tube(PackedVector3Array([at + Vector3(0.1, 0.5, 0.3), lt]), 0.12, CHROME_C, 8)
	kc.lathe(lt + Vector3(0, -0.2, 0.25), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.45, 0.08), Vector2(0.7, 0.35), Vector2(0.75, 0.6)]), CHROME_C, 14)
	var st := at + Vector3(-0.4, 0, -1.0); st.y = top - 1.6
	k("plastic").tube(PackedVector3Array([at + Vector3(-0.1, 0.5, -0.3), st]), 0.15, Color("2b2b2e"), 6)
	k("plastic").box(st + Vector3(-0.55, 0.0, -0.08), st + Vector3(0.55, 1.4, 0.08), Color("2b2b2e"), 0, 0.12)
## a knife block of oak, its front leaning back, five black handles in its slots
func knife_block(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	xf = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(hi.x, lo.y, 0.0))
	var h := hi.y - lo.y; var lean := 1.6
	k("wood").extrude(PackedVector2Array([Vector2(lo.z, 0.0), Vector2(hi.z, 0.0), Vector2(hi.z - lean, h), Vector2(lo.z, h)]), hi.x - lo.x, Color("b77c45"))
	xf = Transform3D.IDENTITY
	for i in 5:
		var x := lo.x + 0.6 + i * (hi.x - lo.x - 1.2) / 4.0; var z := lerpf(lo.z + 0.6, hi.z - lean - 0.3, 0.55)
		var p0 := Vector3(x, hi.y, z); var p1 := p0 + Vector3(0, 1.75, 0.45)
		k("paint", true).box(Vector3(x - 0.08, hi.y - 0.01, z - 0.3), Vector3(x + 0.08, hi.y + 0.01, z + 0.3), Color("3b2414"))
		beam(p0, p0 + Vector3(0, 0.3, 0.08), 0.3, 0.55, STEEL_C, "steel")
		beam(p0 + Vector3(0, 0.3, 0.08), p1, 0.32, 0.6, Color("1d1d1f"), "plastic")
## a cookie jar: cream stoneware with a brown band, its lid and knob
func cookie_jar(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	var c := Color("ebdfc6"); var kc := k("ceramic")
	kc.lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.85, 0.0), Vector2(r, 0.5), Vector2(r, h * 0.72), Vector2(r * 0.84, h * 0.8)]), c, 28)
	kc.cyl(at + Vector3(0, h * 0.3, 0), r + 0.02, r + 0.02, 0.7, Color("8c5a3c"), 28, false)
	kc.lathe(at + Vector3(0, h * 0.8, 0), PackedVector2Array([Vector2(r * 0.88, 0.0), Vector2(r * 0.92, 0.1), Vector2(r * 0.72, 0.45), Vector2(r * 0.3, 0.6), Vector2(0.0, 0.62)]), c, 28)
	kc.ball(at + Vector3(0, h * 0.8 + 0.85, 0), Vector3(0.4, 0.35, 0.4), Color("8c5a3c"), 12, 6)
## a glass jar of something (ToyKitchen numbers them): its contents' colour, a paper label toward the room, its lid
func jar(at: Vector3, r: float, h: float, i: int) -> void:
	if not live(): return
	var c: Color = SPICE[i % SPICE.size()]
	k("ceramic").lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.92, 0.0), Vector2(r, 0.12), Vector2(r, h * 0.78), Vector2(r * 0.8, h * 0.84), Vector2(r * 0.66, h * 0.86)]), c, 20)
	k("paper").cyl(at + Vector3(0, h * 0.25, 0), r + 0.015, r + 0.015, h * 0.34, Color("f3ead6"), 20, false, false, true, PI * 0.15, PI * 0.85)
	k("metal").cyl(at + Vector3(0, h * 0.86, 0), r * 0.7, r * 0.7, h * 0.14, Color("c9a25a") if i % 2 == 0 else Color("2b2b2e"), 20)

# ---------------- the fridge and its corner ----------------
## the fridge: a rounded retro one in mint enamel on a dark plinth, its front (east) a freezer door over the fridge door,
## chrome handles at their south edges, a chrome badge, hinges at the north edge
func fridge(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	k("paint").box(Vector3(x0 + 0.8, 0.0, z0 + 0.8), Vector3(x1 - 0.8, 1.3, z1 - 0.8), Color("2a2c2f"), 0, 0.05, Vector2.ZERO, 8)
	k("enamel").cushion(Vector3(x0, 0.9, z0), Vector3(x1, top, z1), MINT, 0.16, 0.18, 0.0, 12)
	var X := x1 + 0.02; var kd := k("paint")
	kd.box(Vector3(x1 - 0.05, 15.55, z0 + 1.2), Vector3(X, 15.85, z1 - 1.2), MINT.darkened(0.5))
	var kc := k("chrome")
	for hy in [[6.5, 14.2], [16.9, 21.6]]:
		var zz := z1 - 1.6
		kc.tube(PackedVector3Array([Vector3(X + 0.75, hy[0], zz), Vector3(X + 0.75, hy[1], zz)]), 0.22, CHROME_C, 12, true)
		for y in [float(hy[0]) + 0.4, float(hy[1]) - 0.4]: kc.tube(PackedVector3Array([Vector3(X - 0.1, y, zz), Vector3(X + 0.75, y, zz)]), 0.16, CHROME_C, 8)
	kc.box(Vector3(X - 0.04, 21.1, -27.6), Vector3(X + 0.08, 21.75, -22.4), CHROME_C, 0, 0.12)
	for hy in [2.6, 15.2, 16.2, 22.0]: kc.box(Vector3(X - 0.1, hy - 0.4, z0 + 0.5), Vector3(X + 0.2, hy + 0.4, z0 + 1.3), CHROME_C, 0, 0.08)
	k("metal").box(Vector3(X - 0.05, 1.0, z0 + 3.0), Vector3(X + 0.04, 1.9, z1 - 3.0), Color("3a3c40"), 0, 0.04)
## a magnet stuck to the fridge as a step: a chunky glossy rounded block, its colour one after another
func magnet(lo: Vector3, hi: Vector3, i: int, _facing: Vector3) -> void:
	if not live(): return
	k("plastic").cushion(lo, hi, MAG[i % MAG.size()], 0.28, 0.32, 0.0, 6)
## a child's plastic step stool: its top with ribs to grip and a hand hole, four splayed legs with rubber feet
func stool(x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	if not live(): return
	var kp := k("plastic"); var c := Color("49a6e9")
	kp.cushion(Vector3(x0, top - 0.6, z0), Vector3(x1, top, z1), c, 0.2, 0.3, 0.0, 6)
	for j in 6: kp.box(Vector3(x0 + 0.7, top - 0.04, z0 + 1.0 + j * 0.85), Vector3(x1 - 0.7, top + 0.04, z0 + 1.32 + j * 0.85), c.lightened(0.12), 0, 0.03)
	k("paint", true).box(Vector3((x0 + x1) / 2.0 - 1.1, top - 0.02, z1 - 1.05), Vector3((x0 + x1) / 2.0 + 1.1, top + 0.01, z1 - 0.55), Color("1d4f72"))
	for cc in [[x0 + 0.3, z0 + 0.3], [x1 - 1.3, z0 + 0.3], [x0 + 0.3, z1 - 1.3], [x1 - 1.3, z1 - 1.3]]:
		kp.box(Vector3(cc[0], 0.25, cc[1]), Vector3(float(cc[0]) + 1.0, top - 0.6, float(cc[1]) + 1.0), c.darkened(0.06), 1, 0.16)
		k("paint").box(Vector3(float(cc[0]) - 0.05, 0.0, float(cc[1]) - 0.05), Vector3(float(cc[0]) + 1.05, 0.25, float(cc[1]) + 1.05), Color("26282b"), 0, 0.06)
## a cereal box: yellow card, a red panel on its front and side with a bowl of rings on it, its name in a band; (1.97.0, now
## that you stand on it) its top's flaps shut, the tab in its slit, its name on them; what is in it in lines down its other
## side; a maze on its back, by the way up
func cereal_box(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var kp := k("paper"); var e := 0.012
	kp.box(lo, hi, Color("eab52e"), 0, 0.05)
	var fz := hi.z + e; var red := Color("d63a2f")
	kp.quad(Vector3(lo.x + 0.35, lo.y + 0.4, fz), Vector3(hi.x - 0.35, lo.y + 0.4, fz), Vector3(hi.x - 0.35, hi.y - 2.5, fz), Vector3(lo.x + 0.35, hi.y - 2.5, fz), Vector3.BACK, red)
	kp.quad(Vector3(lo.x + 0.6, hi.y - 2.25, fz), Vector3(hi.x - 0.6, hi.y - 2.25, fz), Vector3(hi.x - 0.6, hi.y - 0.55, fz), Vector3(lo.x + 0.6, hi.y - 0.55, fz), Vector3.BACK, Color("fff6e0"))
	var cx := (lo.x + hi.x) / 2.0
	for i in 5: kp.quad(Vector3(lo.x + 1.0 + i * 1.05, hi.y - 1.95, fz + e), Vector3(lo.x + 1.75 + i * 1.05, hi.y - 1.95, fz + e), Vector3(lo.x + 1.75 + i * 1.05, hi.y - 0.85, fz + e), Vector3(lo.x + 1.0 + i * 1.05, hi.y - 0.85, fz + e), Vector3.BACK, MAG[i])
	_disc("paper", Vector3(cx, lo.y + 2.3, fz + e), 2.1, Vector3.BACK, Color("2f6db5"), 24, false)
	_disc("paper", Vector3(cx, lo.y + 2.3, fz + 2.0 * e), 1.75, Vector3.BACK, Color("f6f1e4"), 24, false)
	for i in 7: _disc("paper", Vector3(cx - 1.2 + (i % 4) * 0.8, lo.y + 2.6 + (i / 4) * 0.55, fz + 3.0 * e), 0.3, Vector3.BACK, Color("f08a24") if i % 2 == 0 else Color("f4c430"), 12, false)
	var sx := hi.x + e; kp = k("paper")   # (_disc left the kit in the last disc's frame)
	kp.quad(Vector3(sx, lo.y + 0.4, hi.z - 0.3), Vector3(sx, lo.y + 0.4, lo.z + 0.3), Vector3(sx, hi.y - 0.5, lo.z + 0.3), Vector3(sx, hi.y - 0.5, hi.z - 0.3), Vector3.RIGHT, red)
	# its top: the back flap under, the front one over it, its tab in the slit; its name again on it
	var zf := lo.z + (hi.z - lo.z) * 0.42; var y := hi.y + 0.03; var card := Color("f0c04a"); var cream := Color("fff6e0"); var ink := Color("2b2f45")
	kp.box(Vector3(lo.x + 0.07, hi.y - 0.02, zf), Vector3(hi.x - 0.07, y, hi.z - 0.05), card, 0, 0.012)
	kp.box(Vector3(cx - 0.95, hi.y - 0.02, zf - 0.5), Vector3(cx + 0.95, y, zf + 0.01), card, 0, 0.012)
	var kd := k("paper", true)
	kd.quad(Vector3(cx - 1.25, hi.y + 0.004, zf - 0.6), Vector3(cx + 1.25, hi.y + 0.004, zf - 0.6), Vector3(cx + 1.25, hi.y + 0.004, zf - 0.5), Vector3(cx - 1.25, hi.y + 0.004, zf - 0.5), Vector3.UP, Color("6b4a10"))
	kd.quad(Vector3(cx - 2.6, y + 0.004, zf + 0.45), Vector3(cx + 2.6, y + 0.004, zf + 0.45), Vector3(cx + 2.6, y + 0.004, hi.z - 0.45), Vector3(cx - 2.6, y + 0.004, hi.z - 0.45), Vector3.UP, cream)
	for i in 5: kd.quad(Vector3(cx - 2.25 + i * 0.95, y + 0.008, zf + 0.65), Vector3(cx - 1.55 + i * 0.95, y + 0.008, zf + 0.65), Vector3(cx - 1.55 + i * 0.95, y + 0.008, hi.z - 0.65), Vector3(cx - 2.25 + i * 0.95, y + 0.008, hi.z - 0.65), Vector3.UP, MAG[i])
	# what is in it, down its west side
	var wx := lo.x - e
	kd.quad(Vector3(wx, lo.y + 0.5, lo.z + 0.35), Vector3(wx, lo.y + 0.5, hi.z - 0.35), Vector3(wx, hi.y - 0.6, hi.z - 0.35), Vector3(wx, hi.y - 0.6, lo.z + 0.35), Vector3.LEFT, cream)
	for i in 15:
		var ly := hi.y - 1.0 - i * 0.5; var lw: float = (hi.z - lo.z - 1.1) * float([1.0, 0.72, 0.9, 0.55, 0.8][i % 5]); var th := 0.16 if i == 0 or i == 8 else 0.07
		kd.quad(Vector3(wx - e, ly - th, lo.z + 0.55), Vector3(wx - e, ly - th, lo.z + 0.55 + lw), Vector3(wx - e, ly + th, lo.z + 0.55 + lw), Vector3(wx - e, ly + th, lo.z + 0.55), Vector3.LEFT, ink)
	# the maze on its back, over the little boxes' last steps: a way through it from the ring to the bowl
	_maze(Vector3(hi.x - 0.45, hi.y - 0.4, lo.z - e), 10, 4, 0.32, cream, ink)
## a maze printed on a face looking -z, 'at' its corner up at +x, nx by ny squares of s: a ring at its way in, a bowl at its
## way out (the same one each time)
func _maze(at: Vector3, nx: int, ny: int, s: float, paper: Color, ink: Color) -> void:
	var kd := k("paper", true); var R := RandomNumberGenerator.new(); R.seed = 97; var e := 0.012; var t := 0.028
	var q := func(xa: float, ya: float, xb: float, yb: float, d: float, c: Color) -> void:   # (from its corner: x along to -x, y down)
		kd.quad(Vector3(at.x - xa, at.y - ya, at.z - d), Vector3(at.x - xb, at.y - ya, at.z - d), Vector3(at.x - xb, at.y - yb, at.z - d), Vector3(at.x - xa, at.y - yb, at.z - d), Vector3.FORWARD, c)
	q.call(-0.12, -0.12, nx * s + 0.12, ny * s + 0.12, 0.0, paper)
	var seen := {Vector2i(0, 0): true}; var way: Array[Vector2i] = [Vector2i(0, 0)]; var open := {}
	while not way.is_empty():
		var c: Vector2i = way.back(); var to: Array[Vector2i] = []
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var g := c + d
			if g.x >= 0 and g.y >= 0 and g.x < nx and g.y < ny and not seen.has(g): to.push_back(g)
		if to.is_empty(): way.pop_back(); continue
		var g2 := to[R.randi() % to.size()]; seen[g2] = true; way.push_back(g2)
		open[[mini(c.x, g2.x), mini(c.y, g2.y), c.x != g2.x]] = true
	for i in nx:
		for j in ny:
			if i < nx - 1 and not open.has([i, j, true]): q.call((i + 1) * s - t, j * s - t, (i + 1) * s + t, (j + 1) * s + t, e, ink)
			if j < ny - 1 and not open.has([i, j, false]): q.call(i * s - t, (j + 1) * s - t, (i + 1) * s + t, (j + 1) * s + t, e, ink)
	q.call(-t, -t, nx * s + t, t, e, ink); q.call(-t, ny * s - t, nx * s + t, ny * s + t, e, ink)
	q.call(-t, s, t, ny * s, e, ink); q.call(nx * s - t, 0.0, nx * s + t, (ny - 1) * s, e, ink)
	_disc("paper", at + Vector3(-s * 0.5, -s * 0.5, -2.0 * e), s * 0.3, Vector3.FORWARD, Color("f08a24"), 12); _disc("paper", at + Vector3(-s * 0.5, -s * 0.5, -3.0 * e), s * 0.12, Vector3.FORWARD, paper, 8)
	_disc("paper", at + Vector3(-(nx - 0.5) * s, -(ny - 0.5) * s, -2.0 * e), s * 0.32, Vector3.FORWARD, Color("2f6db5"), 12); _disc("paper", at + Vector3(-(nx - 0.5) * s, -(ny - 0.5) * s, -3.0 * e), s * 0.22, Vector3.FORWARD, Color("f4c430"), 10)
## the little cereal boxes of a variety pack, stacked behind the big one as steps up onto it (1.97.0): n courses 'rise' high,
## each 'run' further west than the one under it at its foot (x0) and all of them to xw, between z0 (the fridge's edge) and z1
## (the big one's back, from xb west: nothing drawn against it). Each box its own colour, a band with its name round it
const PACK := [Color("d63a2f"), Color("2f6db5"), Color("f08a24"), Color("3f9d57"), Color("8a56b8"), Color("e3b02c"), Color("dd5f8c"), Color("2a9c9a")]
func mini_boxes(x0: float, xw: float, z0: float, z1: float, y0: float, rise: float, n: int, run: float, xb: float) -> void:
	if not live(): return
	var R := RandomNumberGenerator.new(); R.seed = 517; var cream := Color("fff1d6"); var e := 0.012; var under: Array = []
	for j in n:
		var hx := x0 - run * j; var y := y0 + rise * j; var first := true; var row: Array = []; var was := -1
		while hx > xw + 0.01:
			var lx := maxf(hx - R.randf_range(2.1, 3.3), xw)
			if lx - xw < 1.0: lx = xw
			var i := R.randi() % PACK.size(); var tries := 0   # (its colour: not its neighbour's, nor those it lies on)
			while tries < 12 and (i == was or under.any(func(u: Array) -> bool: return u[2] == i and u[0] < hx and u[1] > lx)): i = (i + 3) % PACK.size(); tries += 1
			was = i; row.push_back([lx, hx, i]); var c: Color = PACK[i]
			var a := Vector3(lx + 0.01, y - (0.12 if j == 0 else 0.0), z0 + R.randf_range(0.0, 0.05)); var b := Vector3(hx - 0.01, y + rise, z1 - R.randf_range(0.01, 0.05))
			if first: b.x = hx
			k("paper").box(a, b, c, 0, 0.035, Vector2.ZERO, 8 | (0 if first else 5) | (2 if lx > xw + 0.01 else 0) | (16 if hx <= xb + 0.01 else 0))
			var kd := k("paper", true); var m := y + rise * 0.5; var bw := rise * 0.27
			for sd in [-1.0, 1.0]:   # its name in a band along its sides, a ring at its end
				if sd > 0.0 and lx < xb - 0.5: continue
				var z: float = (a.z - e) if sd < 0.0 else (b.z + e); var nn := Vector3(0, 0, sd)
				kd.quad(Vector3(a.x + 0.16, m - bw, z), Vector3(b.x - 0.62, m - bw, z), Vector3(b.x - 0.62, m + bw, z), Vector3(a.x + 0.16, m + bw, z), nn, cream)
				var x := a.x + 0.3
				while x < b.x - 0.95:
					var w := R.randf_range(0.14, 0.26); kd.quad(Vector3(x, m - bw * 0.55, z + sd * e), Vector3(x + w, m - bw * 0.55, z + sd * e), Vector3(x + w, m + bw * 0.55, z + sd * e), Vector3(x, m + bw * 0.55, z + sd * e), nn, c.darkened(0.25)); x += w + 0.08
				_disc("paper", Vector3(b.x - 0.34, m, z), rise * 0.33, nn, cream, 12); _disc("paper", Vector3(b.x - 0.34, m, z + sd * e), rise * 0.14, nn, c, 8); kd = k("paper", true)
			if first:   # its end toward you: the flap's edge, a ring on it; its front print on the step
				kd.quad(Vector3(b.x + e, y + 0.09, a.z + 0.12), Vector3(b.x + e, y + 0.09, b.z - 0.12), Vector3(b.x + e, y + rise - 0.09, b.z - 0.12), Vector3(b.x + e, y + rise - 0.09, a.z + 0.12), Vector3.RIGHT, c.darkened(0.16))
				_disc("paper", Vector3(b.x + 2.0 * e, m, (a.z + b.z) / 2.0), rise * 0.3, Vector3.RIGHT, cream, 12); _disc("paper", Vector3(b.x + 3.0 * e, m, (a.z + b.z) / 2.0), rise * 0.13, Vector3.RIGHT, c, 8)
				kd = k("paper", true); var ty := y + rise + 0.006
				kd.quad(Vector3(b.x - run + 0.14, ty, a.z + 0.2), Vector3(b.x - 0.12, ty, a.z + 0.2), Vector3(b.x - 0.12, ty, b.z - 0.2), Vector3(b.x - run + 0.14, ty, b.z - 0.2), Vector3.UP, cream)
				for g in 5:
					var gz := a.z + 0.34 + g * 0.26; kd.quad(Vector3(b.x - run + 0.2, ty + 0.004, gz), Vector3(b.x - 0.18, ty + 0.004, gz), Vector3(b.x - 0.18, ty + 0.004, gz + 0.18), Vector3(b.x - run + 0.2, ty + 0.004, gz + 0.18), Vector3.UP, PACK[(i + 1 + g) % PACK.size()])
			first = false; hx = lx
		under = row
## the spatula laid from the fridge's top to the shelf: its blade (black nylon, slotted) on the shelf's end, its oak handle,
## riveted, on the fridge
func spatula(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var y0 := hi.y; var kp := k("plastic"); var blk := Color("232326"); var bz := lo.z + 8.5
	kp.box(Vector3(lo.x, y0, lo.z), Vector3(hi.x, y0 + 0.12, bz), blk, 0, 0.06)
	for i in 5:
		var x := lo.x + 0.55 + i * 0.72
		k("paint", true).box(Vector3(x, y0 + 0.121, lo.z + 1.0), Vector3(x + 0.34, y0 + 0.125, bz - 1.4), Color("0b0b0c"))
	xf = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, y0 + 0.12, 0))   # (its neck: a flat taper, x and z laid flat)
	k("plastic").extrude(PackedVector2Array([Vector2(lo.x, bz), Vector2(hi.x, bz), Vector2((lo.x + hi.x) / 2.0 + 0.8, bz + 2.4), Vector2((lo.x + hi.x) / 2.0 - 0.8, bz + 2.4)]), 0.12, blk)
	xf = Transform3D.IDENTITY
	var mx := (lo.x + hi.x) / 2.0
	k("wood").box(Vector3(mx - 1.0, y0, bz + 2.4), Vector3(mx + 1.0, y0 + 0.3, hi.z), Color("c08a52"), 2, 0.12)
	for zz in [bz + 3.2, bz + 4.4]: _disc("brass", Vector3(mx, y0 + 0.31, zz), 0.18, Vector3.UP, KNOB, 10)
	_disc("paint", Vector3(mx, y0 + 0.31, hi.z - 1.0), 0.3, Vector3.UP, Color("3b2414"), 12)
## a microwave on the counter, its front looking east: cream, a dark window in its door, a handle, a panel of buttons with
## its display lit
func microwave(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c := Color("ece8df"); var X := hi.x; var zd := lerpf(lo.z, hi.z, 0.72)
	k("enamel").cushion(Vector3(lo.x, lo.y + 0.3, lo.z), hi, c, 0.1, 0.12, 0.0, 8)
	for cc in [[lo.x + 1.0, lo.z + 1.0], [X - 1.0, lo.z + 1.0], [lo.x + 1.0, hi.z - 1.0], [X - 1.0, hi.z - 1.0]]: k("paint").cyl(Vector3(cc[0], lo.y, cc[1]), 0.4, 0.4, 0.32, Color("222"), 10)
	k("satin").box(Vector3(X - 0.1, lo.y + 0.9, lo.z + 0.6), Vector3(X + 0.08, hi.y - 0.7, zd - 0.2), Color("dcd8cf"), 0, 0.1)
	k("glass").box(Vector3(X - 0.05, lo.y + 1.8, lo.z + 1.6), Vector3(X + 0.12, hi.y - 1.6, zd - 1.3), Color("15171a"), 0, 0.12)
	k("chrome").box(Vector3(X + 0.08, lo.y + 2.0, zd - 0.85), Vector3(X + 0.42, hi.y - 2.0, zd - 0.5), CHROME_C, 0, 0.12)
	k("glass").box(Vector3(X - 0.05, hi.y - 2.2, zd + 0.3), Vector3(X + 0.06, hi.y - 1.0, hi.z - 0.6), Color("0f1012"), 0, 0.05)
	var kg := k("glow", true)
	for i in 4:
		var z := zd + 0.75 + i * 0.7
		kg.quad(Vector3(X + 0.065, hi.y - 1.85, z), Vector3(X + 0.065, hi.y - 1.85, z + 0.45), Vector3(X + 0.065, hi.y - 1.35, z + 0.45), Vector3(X + 0.065, hi.y - 1.35, z), Vector3.RIGHT, Color("7cf29a"))
	var kp := k("plastic", true)
	for r in 3:
		for q in 3: kp.box(Vector3(X - 0.02, hi.y - 3.2 - r * 0.85, zd + 0.6 + q * 1.05), Vector3(X + 0.12, hi.y - 2.65 - r * 0.85, zd + 1.3 + q * 1.05), Color("f7f5ef"), 0, 0.06)
	_knob(Vector3(X, lo.y + 1.6, (zd + hi.z) / 2.0), Vector3.RIGHT, 0.5, Color("d8d4ca"), "plastic")
## a bread box of oak with a roll-top front (its slats), a brass knob
func bread_box(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c := Color("c08a52"); var kw := k("wood"); var r := 1.9; var X := hi.x
	kw.box(lo, Vector3(X - r, hi.y, hi.z), c, 2, 0.1)
	kw.box(Vector3(X - r, lo.y, lo.z), Vector3(X, hi.y - r, hi.z), c, 2, 0.1)
	xf = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(X - r, hi.y - r, lo.z + 0.15))
	k("wood").cyl(Vector3.ZERO, r, r, hi.z - lo.z - 0.3, c.darkened(0.08), 16, false, false, true, -PI / 2.0, 0.0)
	xf = Transform3D.IDENTITY
	for i in 5:
		var a := PI / 2.0 * (i + 1) / 6.0
		k("paint", true).box(Vector3(X - r + cos(a) * (r + 0.005) - 0.03, hi.y - r + sin(a) * (r + 0.005) - 0.03, lo.z + 0.2), Vector3(X - r + cos(a) * (r + 0.005) + 0.03, hi.y - r + sin(a) * (r + 0.005) + 0.03, hi.z - 0.2), Color("6b4526"))
	_knob(Vector3(X, hi.y - r - 0.4, (lo.z + hi.z) / 2.0), Vector3.RIGHT, 0.35)

# ---------------- the island ----------------
## the island: a top of butcher's block (strips of oak along it, each a shade apart, end grain at its ends), an apron with
## drawers under it, teal turned legs at its corners (open underneath)
func island(x0: float, z0: float, x1: float, z1: float, slab: float, top: float) -> void:
	if not live(): return
	var n := 20; var w := (z1 - z0) / n; var R := RandomNumberGenerator.new(); R.seed = 919
	for j in n:
		var c := OAK_C.lerp(Color("b97a42") if R.randf() < 0.5 else Color("e8b87c"), R.randf_range(0.05, 0.45))
		k("wood").box(Vector3(x0, slab, z0 + j * w), Vector3(x1, top, z0 + (j + 1) * w), c, 0, 0.05, Vector2(R.randf() * 8.0, R.randf() * 2.0))
		for x in [x0 - 0.01, x1 + 0.01]:
			var nx := -1.0 if x < 0.0 else 1.0
			k("endgrain").quad(Vector3(x, slab + 0.05, z0 + j * w + 0.05), Vector3(x, slab + 0.05, z0 + (j + 1) * w - 0.05), Vector3(x, top - 0.05, z0 + (j + 1) * w - 0.05), Vector3(x, top - 0.05, z0 + j * w + 0.05), Vector3(nx, 0, 0), c.darkened(0.1), Vector2(z0 + j * w, slab), Vector2(z0 + (j + 1) * w, slab), Vector2(z0 + (j + 1) * w, top), Vector2(z0 + j * w, top))
	var ks := k("satin"); var ay := slab - 1.6
	ks.box(Vector3(x0 + 2.0, ay, z0 + 0.3), Vector3(x1 - 2.0, slab, z0 + 0.8), CAB, 0, 0.06); ks.box(Vector3(x0 + 2.0, ay, z1 - 0.8), Vector3(x1 - 2.0, slab, z1 - 0.3), CAB, 0, 0.06)
	ks.box(Vector3(x0 + 0.3, ay, z0 + 2.0), Vector3(x0 + 0.8, slab, z1 - 2.0), CAB, 0, 0.06); ks.box(Vector3(x1 - 0.8, ay, z0 + 2.0), Vector3(x1 - 0.3, slab, z1 - 2.0), CAB, 0, 0.06)
	for side in [[z0 + 0.3, -1.0], [z1 - 0.3, 1.0]]:
		for i in 3:
			var a := lerpf(x0 + 2.4, x1 - 2.4, i / 3.0) + 0.1; var b := lerpf(x0 + 2.4, x1 - 2.4, (i + 1) / 3.0) - 0.1; var z: float = side[0]; var s: float = side[1]
			ks.box(Vector3(a, ay + 0.15, minf(z, z + s * 0.15)), Vector3(b, slab - 0.15, maxf(z, z + s * 0.15)), CAB.lightened(0.04), 0, 0.06)
			_knob(Vector3((a + b) / 2.0, ay + 0.8, z + s * 0.15), Vector3(0, 0, s), 0.3)
	var prof := PackedVector2Array([Vector2(0.9, 0.0), Vector2(0.9, 0.35), Vector2(0.72, 0.6), Vector2(0.95, 1.6), Vector2(0.85, 2.6), Vector2(0.55, 3.4), Vector2(0.6, 7.0), Vector2(0.75, 9.6), Vector2(0.88, 10.1), Vector2(0.62, 10.5), Vector2(0.62, 10.7)])
	for cc in [[x0 + 1.0, z0 + 1.0], [x1 - 1.0, z0 + 1.0], [x0 + 1.0, z1 - 1.0], [x1 - 1.0, z1 - 1.0]]:
		ks.lathe(Vector3(cc[0], 0.0, cc[1]), prof, CAB, 20)
		ks.box(Vector3(float(cc[0]) - 1.0, 10.7, float(cc[1]) - 1.0), Vector3(float(cc[0]) + 1.0, slab, float(cc[1]) + 1.0), CAB, 1, 0.1)
## a kitchen sponge: yellow, a green scouring layer on it
func sponge(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	k("sponge").cushion(lo, Vector3(hi.x, lo.y + 0.82, hi.z), Color("f2d04b"), 0.18, 0.25, 0.0, 6)
	k("sponge").cushion(Vector3(lo.x + 0.05, lo.y + 0.7, lo.z + 0.05), Vector3(hi.x - 0.05, hi.y, hi.z - 0.05), Color("2b6e38"), 0.15, 0.2, 0.0, 6)   # (a scouring pad's dark green: brighter, it read as a lawn)
## a cutting board (light oak, a groove round it and a hole to hang it by)
func cutting_board(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	k("wood").box(lo, hi, Color("e2b47a"), 0, 0.14)
	var kp := k("paint", true); var y := hi.y + 0.005; var g := Color("a77a46"); var i := 0.55
	for r in [[lo.x + i, lo.z + i, hi.x - i, lo.z + i + 0.12], [lo.x + i, hi.z - i - 0.12, hi.x - i, hi.z - i], [lo.x + i, lo.z + i, lo.x + i + 0.12, hi.z - i], [hi.x - i - 0.12, lo.z + i, hi.x - i, hi.z - i]]:
		kp.box(Vector3(r[0], y - 0.004, r[1]), Vector3(r[2], y, r[3]), g)
	_disc("paint", Vector3(hi.x - 0.25, y, (lo.z + hi.z) / 2.0), 0.3, Vector3.UP, Color("5a3d22"), 12)
## a tomato: red and glossy, a green star of leaves on top and its stem
func tomato(at: Vector3, r: float) -> void:
	if not live(): return
	var c := at + Vector3(0, r * 0.82, 0)
	k("plastic").ball(c, Vector3(r, r * 0.82, r), Color("d8322a"), 18, 12)
	var top := c + Vector3(0, r * 0.8, 0); var kg := k("paint")
	for i in 5:
		var a := TAU * i / 5.0; var d := Vector3(cos(a), 0, sin(a))
		kg.tube(PackedVector3Array([top + Vector3(0, 0.03, 0), top + d * 0.45 + Vector3(0, 0.05, 0), top + d * 0.75 + Vector3(0, -0.06, 0)]), PackedFloat32Array([0.12, 0.09, 0.02]), Color("4c8a3a"), 5)
	kg.tube(PackedVector3Array([top, top + Vector3(0.05, 0.35, 0.02)]), 0.07, Color("5d7a32"), 5)
## a long oak serving board laid from a counter to the island
func board(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	k("wood").box(lo, hi, Color("c4884e"), 0, 0.12)
## a baking sheet laid upside down from the island to a counter (its flat bottom up, its rolled rim down)
func sheet_pan(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var ks := k("steel"); var c := Color("cfd4d9")
	ks.box(Vector3(lo.x, hi.y - 0.12, lo.z + 0.25), Vector3(hi.x, hi.y, hi.z - 0.25), c, 0, 0.04)
	for s in [[lo.z, lo.z + 0.25, -1.0], [hi.z - 0.25, hi.z, 1.0]]:
		ks.quad(Vector3(lo.x, hi.y - 0.06, s[0] if s[2] > 0.0 else s[1]), Vector3(hi.x, hi.y - 0.06, s[0] if s[2] > 0.0 else s[1]), Vector3(hi.x, lo.y + 0.15, s[1] if s[2] > 0.0 else s[0]), Vector3(lo.x, lo.y + 0.15, s[1] if s[2] > 0.0 else s[0]), Vector3(0, 0.3, s[2]), c.darkened(0.06))
		var z: float = s[1] if s[2] > 0.0 else s[0]
		ks.tube(PackedVector3Array([Vector3(lo.x, lo.y + 0.12, z), Vector3(hi.x, lo.y + 0.12, z)]), 0.12, c, 8)
## a stack of tins (n of them, 0: tomatoes, 1: coffee), each a ribbed tin with its label, holding a board up
func tins(at: Vector3, r: float, h: float, n: int, kind: int) -> void:
	if not live(): return
	var hh := h / n; var rr := r * 0.95; var ks := k("steel"); var kp := k("paper")
	for i in n:
		var y := at.y + i * hh; var c := at + Vector3(0, y - at.y, 0)
		ks.lathe(c, PackedVector2Array([Vector2(rr - 0.1, 0.0), Vector2(rr, 0.08), Vector2(rr, 0.22), Vector2(rr - 0.06, 0.3), Vector2(rr, 0.38), Vector2(rr, hh - 0.38), Vector2(rr - 0.06, hh - 0.3), Vector2(rr, hh - 0.22), Vector2(rr + 0.04, hh - 0.08), Vector2(rr - 0.1, hh)]), STEEL_C, 24)
		ks.disc(c + Vector3(0, hh, 0), rr - 0.1, STEEL_C.darkened(0.08), 24)
		var lc := Color("c8302a") if kind == 0 else Color("2d4f8a"); var bc := Color("3f8a3c") if kind == 0 else Color("e9dcc0")
		kp.cyl(c + Vector3(0, 0.42, 0), rr + 0.015, rr + 0.015, hh - 0.84, lc, 24, false)
		kp.cyl(c + Vector3(0, 0.42 + (hh - 0.84) * 0.62, 0), rr + 0.025, rr + 0.025, (hh - 0.84) * 0.18, bc, 24, false)
## an enamel dome lamp hanging over the island on its cord: dark green outside, white inside, its bulb lit
func pendant(at: Vector3, y: float) -> void:
	if not live(): return
	var c := Vector3(at.x, y, at.z); var ke := k("enamel")
	k("paint").cyl(Vector3(at.x, at.y - 0.3, at.z), 1.1, 1.0, 0.3, Color("efeae2"), 20)
	k("paint").tube(PackedVector3Array([Vector3(at.x, at.y - 0.3, at.z), Vector3(at.x, y + 4.4, at.z)]), 0.09, Color("26262a"), 6)
	ke.lathe(c, PackedVector2Array([Vector2(4.5, 0.0), Vector2(4.45, 0.22), Vector2(4.05, 0.9), Vector2(3.35, 1.8), Vector2(2.45, 2.7), Vector2(1.55, 3.4), Vector2(0.9, 3.82), Vector2(0.75, 4.4)]), Color("2f5d50"), 40)
	ke.lathe(c, PackedVector2Array([Vector2(0.7, 3.8), Vector2(1.4, 3.35), Vector2(2.3, 2.65), Vector2(3.2, 1.75), Vector2(3.9, 0.85), Vector2(4.32, 0.12), Vector2(4.4, 0.0)]), Color("f2efe8"), 40)
	k("brass").lathe(c + Vector3(0, 4.3, 0), PackedVector2Array([Vector2(0.8, 0.0), Vector2(0.8, 0.5), Vector2(0.35, 0.8), Vector2(0.0, 0.85)]), KNOB, 16)
	k("glow").ball(c + Vector3(0, 2.6, 0), Vector3(0.85, 1.05, 0.85), Color("fff3d6"), 14, 8)

# ---------------- the sink's counter ----------------
## the sink's bowl: steel walls from its floor up into the stone, a rolled rim over the stone round its hole, its strainer
func sink(x0: float, z0: float, x1: float, z1: float, fy: float, ty: float) -> void:
	if not live(): return
	var ks := k("steel"); var c := Color("c7ccd2"); var e := 0.03; var y1 := ty - 0.02
	ks.quad(Vector3(x0 + e, fy, z0), Vector3(x0 + e, fy, z1), Vector3(x0 + e, y1, z1), Vector3(x0 + e, y1, z0), Vector3.RIGHT, c.darkened(0.05))
	ks.quad(Vector3(x1 - e, fy, z1), Vector3(x1 - e, fy, z0), Vector3(x1 - e, y1, z0), Vector3(x1 - e, y1, z1), Vector3.LEFT, c.darkened(0.12))
	ks.quad(Vector3(x1, fy, z0 + e), Vector3(x0, fy, z0 + e), Vector3(x0, y1, z0 + e), Vector3(x1, y1, z0 + e), Vector3.BACK, c.darkened(0.08))
	ks.quad(Vector3(x0, fy, z1 - e), Vector3(x1, fy, z1 - e), Vector3(x1, y1, z1 - e), Vector3(x0, y1, z1 - e), Vector3.FORWARD, c)
	ks.quad(Vector3(x0, fy + 0.002, z0), Vector3(x1, fy + 0.002, z0), Vector3(x1, fy + 0.002, z1), Vector3(x0, fy + 0.002, z1), Vector3.UP, c.darkened(0.02))
	var w := 0.35
	for r in [[x0 - w, z0 - w, x1 + w, z0 + e], [x0 - w, z1 - e, x1 + w, z1 + w], [x0 - w, z0, x0 + e, z1], [x1 - e, z0, x1 + w, z1]]:
		ks.box(Vector3(r[0], ty, r[1]), Vector3(r[2], ty + 0.06, r[3]), c, 0, 0.025, Vector2.ZERO, 8)
	var d := Vector3((x0 + x1) / 2.0, fy + 0.004, (z0 + z1) / 2.0)
	ks.lathe(d, PackedVector2Array([Vector2(1.2, 0.02), Vector2(1.05, 0.0), Vector2(0.3, -0.06), Vector2(0.0, -0.06)]), Color("aeb4bb"), 24)
	for ring in [[0.35, 6], [0.65, 10], [0.9, 14]]:   # (its holes, on the strainer's dish as it slopes in)
		var rr := float(ring[0]); var hy := -0.06 + maxf(rr - 0.3, 0.0) / 0.75 * 0.06 + 0.006
		for i in int(ring[1]):
			var a := TAU * i / float(ring[1])
			k("paint", true).disc(d + Vector3(cos(a) * rr, hy, sin(a) * rr), 0.06, Color("202226"), 6)
## a plate stacked in the bowl as a step, at 'at' (the middle of its foot), as big as its collider (r: its half size over
## 0.9), up to 'top': a square stoneware plate (they stack square: each step as it stands in the way), a glazed line round
## its rim, its well a little darker
const PLATES := [Color("f6f3ec"), Color("cfe0ef"), Color("efe4cf"), Color("cfdcc6")]
func plate(at: Vector3, r: float, top: float) -> void:
	if not live(): return
	var s := r * 0.9; var i := int(round((3.6 - r) / 0.35)); var c: Color = PLATES[i % PLATES.size()]
	k("ceramic").cushion(Vector3(at.x - s, at.y - 0.02, at.z - s), Vector3(at.x + s, top, at.z + s), c, 0.14, 0.2, 0.0, 8)
	var y := top + 0.004; var w := s * 0.62
	k("ceramic").quad(Vector3(at.x - w, y, at.z - w), Vector3(at.x + w, y, at.z - w), Vector3(at.x + w, y, at.z + w), Vector3(at.x - w, y, at.z + w), Vector3.UP, c.darkened(0.05))
	var kd := k("paint", true); var b := s * 0.8; var t := 0.1; var lc := Color("3e6fb0") if i % 2 == 0 else Color("c7a34c"); y += 0.003
	for q in [[-b, -b, b, -b + t], [-b, b - t, b, b], [-b, -b + t, -b + t, b - t], [b - t, -b + t, b, b - t]]:
		kd.quad(Vector3(at.x + q[0], y, at.z + q[1]), Vector3(at.x + q[2], y, at.z + q[1]), Vector3(at.x + q[2], y, at.z + q[3]), Vector3(at.x + q[0], y, at.z + q[3]), Vector3.UP, lc)
## the gooseneck faucet: its chrome plate, its column, the arch over to the spout above the bowl, its lever
func faucet(base: Vector3, over: Vector3) -> void:
	if not live(): return
	var kc := k("chrome"); var c := CHROME_C
	kc.cyl(base, 1.45, 1.3, 0.3, c, 24)
	var sx := over.x + 1.0; var R := (base.x - sx) / 2.0; var cx := (base.x + sx) / 2.0; var top := 22.0
	var path := PackedVector3Array([base + Vector3(0, 0.3, 0)]); var rad := PackedFloat32Array([0.58])
	path.push_back(Vector3(base.x, top, base.z)); rad.push_back(0.46)
	for i in range(1, 15):
		var a := PI * i / 14.0
		path.push_back(Vector3(cx + R * cos(a), top + R * sin(a), base.z)); rad.push_back(0.42)
	path.push_back(Vector3(sx - 0.04, top - 0.9, base.z)); rad.push_back(0.44)
	kc.tube(path, rad, c, 14)
	kc.cyl(Vector3(sx - 0.04, top - 1.15, base.z), 0.48, 0.48, 0.25, c, 14, false, true)
	kc.tube(PackedVector3Array([Vector3(base.x, 18.3, base.z - 0.4), Vector3(base.x + 0.3, 19.6, base.z - 2.0)]), PackedFloat32Array([0.26, 0.16]), c, 10)
	kc.ball(Vector3(base.x + 0.3, 19.6, base.z - 2.0), Vector3(0.24, 0.24, 0.24), c, 10, 6)
## a dish drainer on its drip tray: a basket of white plastic, its sides pressed with rows of slots and a rolled rim (as it
## stands in the way), round plates standing in its rack, two mugs upside down, a cup of cutlery
func dish_rack(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var kp := k("plastic"); var w := Color("eef1f3"); var y0 := lo.y + 0.55; var t := 0.24; var e := 0.08
	kp.box(lo, Vector3(hi.x, lo.y + 0.35, hi.z), Color("cdd8e0"), 0, 0.1)
	var b0 := lo.y + 0.35; var ba := Vector3(lo.x + e, b0, lo.z + e); var bc := Vector3(hi.x - e, hi.y - 0.12, hi.z - e)
	kp.box(ba, Vector3(bc.x, b0 + 0.2, bc.z), w, 0, 0.05)
	for r in [[ba.x, ba.z, bc.x, ba.z + t], [ba.x, bc.z - t, bc.x, bc.z], [ba.x, ba.z + t, ba.x + t, bc.z - t], [bc.x - t, ba.z + t, bc.x, bc.z - t]]:
		kp.box(Vector3(r[0], b0, r[1]), Vector3(r[2], bc.y, r[3]), w, 0, 0.06)
	for r in [[ba.x, ba.z, bc.x, ba.z + t], [ba.x, bc.z - t, bc.x, bc.z], [ba.x, ba.z, ba.x + t, bc.z], [bc.x - t, ba.z, bc.x, bc.z]]:   # (its rim, rolled over)
		kp.box(Vector3(float(r[0]) - 0.05, bc.y - 0.05, float(r[1]) - 0.05), Vector3(float(r[2]) + 0.05, hi.y, float(r[3]) + 0.05), w.darkened(0.02), 0, 0.06)
	# the slots pressed into its sides, outside and in (two rows of upright slots)
	var kd := k("paint", true); var sc := Color("b9c4cc")
	for side in [[ba.z - 0.004, -1.0], [bc.z + 0.004, 1.0], [ba.z + t + 0.004, 1.0], [bc.z - t - 0.004, -1.0]]:
		var z: float = side[0]; var n := Vector3(0, 0, side[1])
		var xa: float = ba.x + (0.5 if absf(z - ba.z) < 0.1 or absf(z - bc.z) < 0.1 else t + 0.4)
		var xb: float = bc.x - (0.5 if absf(z - ba.z) < 0.1 or absf(z - bc.z) < 0.1 else t + 0.4)
		var nn := int((xb - xa) / 0.62)
		for i in nn:
			var x := xa + (xb - xa) * (i + 0.5) / nn
			for ys in [[b0 + 0.55, b0 + 1.6], [b0 + 2.0, bc.y - 0.45]]: kd.quad(Vector3(x - 0.13, ys[0], z), Vector3(x + 0.13, ys[0], z), Vector3(x + 0.13, ys[1], z), Vector3(x - 0.13, ys[1], z), n, sc)
	for side in [[ba.x - 0.004, -1.0], [bc.x + 0.004, 1.0], [ba.x + t + 0.004, 1.0], [bc.x - t - 0.004, -1.0]]:
		var x: float = side[0]; var n := Vector3(side[1], 0, 0)
		var za: float = ba.z + t + 0.4; var zb: float = bc.z - t - 0.4; var nn := int((zb - za) / 0.62)
		for i in nn:
			var z := za + (zb - za) * (i + 0.5) / nn
			for ys in [[b0 + 0.55, b0 + 1.6], [b0 + 2.0, bc.y - 0.45]]: kd.quad(Vector3(x, ys[0], z + 0.13), Vector3(x, ys[0], z - 0.13), Vector3(x, ys[1], z - 0.13), Vector3(x, ys[1], z + 0.13), n, sc)
	# the plates standing in its rack (the middle one in its middle), the cutlery cup, the mugs
	var px := (lo.x + hi.x) / 2.0 - 1.65; var pz := (lo.z + hi.z) / 2.0
	for j in 5:
		var pc := Vector3(px, y0 + 2.0, pz - 0.2 + (j - 2) * 1.8)
		xf = Transform3D(Basis(Vector3.RIGHT, PI / 2.0 + 0.12), pc)
		k("ceramic").lathe(Vector3(0, -0.16, 0), PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.9, 0.06), Vector2(2.0, 0.3), Vector2(1.9, 0.32), Vector2(0.0, 0.18)]), PLATES[j % PLATES.size()], 28)
		xf = Transform3D.IDENTITY
	var cc := Vector3(hi.x - 2.0, b0 + 0.2, pz); var kc := k("chrome")
	kp.lathe(cc, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.85, 0.0), Vector2(0.95, 3.2), Vector2(0.88, 3.2), Vector2(0.8, 0.3), Vector2(0.0, 0.3)]), Color("9fc3d8"), 20)
	for q in 6:
		var an := TAU * q / 6.0; var p0 := cc + Vector3(cos(an) * 0.4, 0.4, sin(an) * 0.4); var p1 := p0 + Vector3(cos(an) * 0.35, 3.9, sin(an) * 0.35)
		kc.tube(PackedVector3Array([p0, p1]), 0.07, CHROME_C, 5)
		kc.ball(p1, Vector3(0.22, 0.32, 0.12), CHROME_C, 8, 4)
	for m in [[hi.x - 2.2, lo.z + 2.2], [hi.x - 2.2, hi.z - 2.2]]:
		var mc := Vector3(m[0], b0 + 0.2, m[1])
		k("ceramic").lathe(mc, PackedVector2Array([Vector2(0.0, 1.9), Vector2(0.95, 1.9), Vector2(1.0, 1.75), Vector2(1.05, 0.1), Vector2(1.0, 0.0), Vector2(0.86, 0.0), Vector2(0.9, 1.7), Vector2(0.0, 1.72)]), Color("d9643a") if m[1] < -6.0 else Color("3e6fb0"), 22)
		var hp := PackedVector3Array()
		for q in 9: var a := PI * q / 8.0; hp.push_back(mc + Vector3(-1.0 - 0.6 * sin(a), 0.4 + 1.0 * (1.0 - cos(a)) * 0.55, 0.0))
		k("ceramic").tube(hp, 0.14, Color("d9643a") if m[1] < -6.0 else Color("3e6fb0"), 6)
## a bottle of washing-up liquid: glossy green, its label with a lemon on it, a white flip cap
func detergent(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	k("plastic").lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.9, 0.0), Vector2(r * 0.95, 0.3), Vector2(r * 0.92, h * 0.68), Vector2(r * 0.7, h * 0.82), Vector2(r * 0.34, h * 0.9), Vector2(r * 0.3, h * 0.92)]), Color("3fae5a"), 28)
	k("paper").cyl(at + Vector3(0, h * 0.2, 0), r * 0.935, r * 0.935, h * 0.36, Color("f3efe2"), 28, false, false, true, PI * 0.2, PI * 0.8)
	_disc("paper", at + Vector3(0, h * 0.38, r * 0.95), 0.75, Vector3.BACK, Color("f2d43b"), 14, false)
	k("plastic").lathe(at + Vector3(0, h * 0.92, 0), PackedVector2Array([Vector2(r * 0.34, 0.0), Vector2(r * 0.34, 0.45), Vector2(r * 0.2, 0.7), Vector2(0.0, 0.72)]), Color("f4f4f2"), 18)
## paper towels on their oak stand: its base, the roll (its core at its top), the dowel and its knob
func paper_towels(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	var kw := k("wood"); var c := Color("c8925a")
	kw.cyl(at, r * 1.05, r * 1.0, 0.35, c, 24)
	var prof := PackedVector2Array([Vector2(0.75, 0.35)])
	for i in 7: var y := lerpf(0.45, h - 0.7, i / 6.0); prof.push_back(Vector2(r * 0.92 - (0.06 if i % 2 == 1 else 0.0), y))
	prof.push_back(Vector2(0.75, h - 0.6))
	k("paper").lathe(at, prof, Color("f3f1ea"), 28)
	k("paper").disc(at + Vector3(0, h - 0.6, 0), 0.75, Color("b08250"), 16, 0.45)
	kw.cyl(at, 0.42, 0.42, h - 0.1, c, 12)
	kw.ball(at + Vector3(0, h - 0.05, 0), Vector3(0.6, 0.5, 0.6), c, 12, 6)
## the orange toy car track up from the floor to the counter's end (rising along z), its rails and joints, arrows on it, laid
## on a stepped stack of building bricks (the steps stand in the way there)
func track_ramp(x0: float, x1: float, z0: float, z1: float, top: float) -> void:
	if not live(): return
	var slope := top / (z1 - z0); var ang := atan(slope); var Ls := sqrt((z1 - z0) * (z1 - z0) + top * top); var mx := (x0 + x1) / 2.0
	var orange := Color("ff8a1f"); var hw := ToyKitchen.TRACK_W
	xf = Transform3D(Basis(Vector3.RIGHT, -ang), Vector3(mx, ToyKitchen.TRACK_FOOT, z0))
	var kp := k("plastic")   # (a kit takes the frame in use when k() hands it out: fetched again after each change of xf)
	kp.box(Vector3(-hw, -0.12, 0.0), Vector3(hw, 0.0, Ls), orange, 2, 0.04)
	for s in [-1.0, 1.0]: kp.box(Vector3(s * (hw - 0.15) - 0.15, 0.0, 0.0), Vector3(s * (hw - 0.15) + 0.15, 0.5, Ls), orange.darkened(0.06), 2, 0.06)
	var kd := k("plastic", true)
	for j in range(1, int(Ls / 8.0) + 1):
		var z := j * 8.0
		kd.box(Vector3(-1.0, -0.32, z - 0.4), Vector3(1.0, -0.12, z + 0.4), Color("2f80ed"), 0, 0.05)
		k("paint", true).box(Vector3(-2.0, 0.0, z - 0.04), Vector3(2.0, 0.012, z + 0.04), orange.darkened(0.35))
	for j in int(Ls / 4.0):
		var z := 2.0 + j * 4.0; var yl := Color("ffe066")
		k("paint", true).tri(Vector3(-0.8, 0.015, z - 0.5), Vector3(0.8, 0.015, z - 0.5), Vector3(0.0, 0.015, z + 0.6), Vector3.UP, yl)
	xf = Transform3D.IDENTITY
	var ki := k("plastic"); kd = k("plastic", true)
	ki.box(Vector3(mx - hw, 0.0, z0 - 3.0), Vector3(mx + hw, 0.12, z0 + 0.2), orange, 2, 0.04)
	# the bricks under it, course on course (ToyKitchen.track_bricks: each from where the track comes down to its top on to the
	# track's top end, as wide as the strip and on against the counter, the lowest under its toe kick); under the strip each
	# course's front a slope brick, its slope the strip's underside (the track lies on them); beside the strip, toward the
	# counter, their tops bare with their studs
	var B := ToyKitchen.track_bricks(); var bx0 := mx - hw; var bx1 := mx + hw
	var ul := func(z: float) -> float: return ToyKitchen.TRACK_FOOT - 0.12 + (z - z0) * slope
	for cc in range(-1, B.size()):
		var yb: float = 0.0 if cc < 0 else B[cc][1]; var za: float = z0 if cc < 0 else B[cc][2]; var zb: float = B[cc + 1][2] if cc + 1 < B.size() else z1
		if cc >= 0:
			var b: Array = B[cc]; var bc: Color = BRICKS[cc % BRICKS.size()]; var xe: float = b[3]
			k("plastic").box(Vector3(bx0, b[0], za), Vector3(xe, b[1], z1), bc, 0, 0.05)
			var nq := maxi(int((xe - bx1) / 0.9), 1 if xe - bx1 >= 0.6 else 0); var z := za + 0.5
			while z < zb - 0.3:
				for q in nq: k("plastic", true).cyl(Vector3(bx1 + (xe - bx1) * (q + 0.5) / nq, yb, z), 0.28, 0.28, 0.16, bc, 10)
				z += 1.0
		xf = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(bx1, 0.0, 0.0))   # (its slope brick: x along the track, its depth across)
		var poly := PackedVector2Array([Vector2(za, yb), Vector2(zb, yb), Vector2(zb, ul.call(zb))])
		if ul.call(za) - yb > 0.01: poly.push_back(Vector2(za, ul.call(za)))
		k("plastic").extrude(poly, bx1 - bx0, BRICKS[(cc + 1) % BRICKS.size()])
		xf = Transform3D.IDENTITY

# ---------------- the table ----------------
## the dining table: its honey top, an apron, turned legs (the cloth over it is tablecloth())
func table(x0: float, z0: float, x1: float, z1: float, slab: float, top: float) -> void:
	if not live(): return
	k("wood").box(Vector3(x0, slab, z0), Vector3(x1, top, z1), HONEY_T, 0, 0.18)
	# (a farmhouse table: its apron and turned legs painted white as the chairs are; a turned leg of grained wood read as
	# rings round it, the grain running round a lathe's shape)
	var kp := k("satin"); var c := WHITE_P.darkened(0.03); var ay := slab - 0.9
	kp.box(Vector3(x0 + 2.6, ay, z0 + 0.9), Vector3(x1 - 2.6, slab, z0 + 1.3), c, 0, 0.06); kp.box(Vector3(x0 + 2.6, ay, z1 - 1.3), Vector3(x1 - 2.6, slab, z1 - 0.9), c, 0, 0.06)
	kp.box(Vector3(x0 + 0.9, ay, z0 + 2.6), Vector3(x0 + 1.3, slab, z1 - 2.6), c, 2, 0.06); kp.box(Vector3(x1 - 1.3, ay, z0 + 2.6), Vector3(x1 - 0.9, slab, z1 - 2.6), c, 2, 0.06)
	var prof := PackedVector2Array([Vector2(0.7, 0.0), Vector2(0.62, 0.4), Vector2(0.5, 0.8), Vector2(0.55, 2.4), Vector2(0.82, 3.6), Vector2(0.55, 4.6), Vector2(0.65, 5.6), Vector2(0.88, 6.2), Vector2(0.8, 6.6), Vector2(0.8, 6.9)])
	for cc in [[x0 + 1.6, z0 + 1.6], [x1 - 1.6, z0 + 1.6], [x0 + 1.6, z1 - 1.6], [x1 - 1.6, z1 - 1.6]]:
		kp.lathe(Vector3(cc[0], 0.0, cc[1]), prof, WHITE_P, 18)
		kp.box(Vector3(float(cc[0]) - 0.95, 6.9, float(cc[1]) - 0.95), Vector3(float(cc[0]) + 0.95, slab, float(cc[1]) + 0.95), WHITE_P, 1, 0.1)
## the red gingham cloth over the table: its top, falling over three of its sides, its west end pulled down from z0 to z1 to
## the floor as a slope (the steps there) with its sides falling to the floor and hanging down under the table's edge behind
## it, falling over the rest of its west side
func tablecloth(x_foot: float, x_top: float, y_top: float, z0: float, z1: float, T: Array) -> void:
	if not live(): return
	var kg := k("gingham_red"); var o := 0.3; var yc := y_top + 0.03
	var tx0: float = T[0]; var tz0: float = T[1]; var tx1: float = T[2]; var tz1: float = T[3]
	var rows := []
	for j in 9:
		var z := lerpf(tz0 - o, tz1 + o, j / 8.0); var row := PackedVector3Array()
		for i in 17: row.push_back(Vector3(lerpf(tx0 - o, tx1 + o, i / 16.0), yc, z))
		rows.push_back(row)
	kg.grid(rows, Color.WHITE)
	_hang(Vector3(tx0 - o, yc, tz0 - o), Vector3(tx1 + o, yc, tz0 - o), Vector3.FORWARD, 2.5, 0.0)
	_hang(Vector3(tx1 + o, yc, tz1 + o), Vector3(tx0 - o, yc, tz1 + o), Vector3.BACK, 2.5, 1.1)
	_hang(Vector3(tx1 + o, yc, tz0 - o), Vector3(tx1 + o, yc, tz1 + o), Vector3.RIGHT, 2.5, 2.3)
	_hang(Vector3(tx0 - o, yc, z1), Vector3(tx0 - o, yc, tz1 + o), Vector3.LEFT, 2.5, 0.6)
	var slope := y_top / (x_top - x_foot); var dr := []
	# (its sides falling straight to the floor either side of the slope: the steps stand in the way in all of it)
	var zs: Array = [[z0 - o - 0.26, 1.0], [z0 - o - 0.13, 0.62]]
	for j in 13: zs.push_back([lerpf(z0 - o, z1, j / 12.0), 0.0])
	zs.append_array([[z1 + 0.13, 0.62], [z1 + 0.26, 1.0]])
	for zf: Array in zs:
		var z: float = zf[0]; var fall: float = zf[1]; var zc := clampf(z, z0, z1); var row := PackedVector3Array()
		for i in 29:
			var x := lerpf(x_foot - 2.6, x_top - o, i / 28.0); var y: float
			if x < x_foot:
				var t := (x - (x_foot - 2.6)) / 2.6; y = lerpf(0.06, 0.21, t) + 0.3 * sin(PI * t)
			else:
				y = slope * (x - x_foot) + 0.21 + 0.12 * sin((zc - z0) * 2.4) * smoothstep(x_foot, x_foot + 1.0, x) * (1.0 - smoothstep(x_top - 2.0, x_top - o, x))
				y = lerpf(y, yc, smoothstep(x_top - 1.6, x_top - o, x))
			row.push_back(Vector3(x, lerpf(y, minf(0.04, y), fall), z))
		dr.push_back(row)
	kg.grid(dr, Color.WHITE, [], true)
	# and behind the slope, under the table's edge, the cloth hanging straight down to the floor in folds (seen from under the
	# table: the inside of the slope is in the way)
	var ys := ToyKitchen.TABLE_SLAB - 0.02
	_hang(Vector3(x_top - 0.06, ys, z0 - o), Vector3(x_top - 0.06, ys, z1 + 0.26), Vector3.RIGHT, ys - 0.04, 1.7)
## a cloth hanging from the edge a to b, 'depth' down, swinging out along 'out' in soft folds
func _hang(a: Vector3, b: Vector3, out: Vector3, depth: float, ph: float) -> void:
	var L := a.distance_to(b); var n := maxi(int(L / 0.8), 4); var m := 5; var rows := []
	for j in m + 1:
		var v := float(j) / m; var row := PackedVector3Array()
		for i in n + 1:
			var f := float(i) / n; var p := a.lerp(b, f)
			row.push_back(p + out * (0.08 * sin(v * PI * 0.5) + (0.04 + 0.2 * v) * sin(f * L * 1.1 + ph)) + Vector3.DOWN * depth * v)
		rows.push_back(row)
	k("gingham_red").grid(rows, Color.WHITE, [], true)
## a white chair: its seat with a red gingham pad, turned legs, its ladder back on the side 'back' ("+x", "+z") (its legs
## stand in the way as drawn, ToyKitchen._chair)
func chair(x0: float, z0: float, x1: float, z1: float, s: float, seat: float, back_top: float, back: String) -> void:
	if not live(): return
	var kw := k("satin"); var c := WHITE_P
	kw.box(Vector3(x0, s, z0), Vector3(x1, seat, z1), c, 0, 0.14)
	var prof := PackedVector2Array([Vector2(0.34, 0.0), Vector2(0.3, 0.5), Vector2(0.38, 1.6), Vector2(0.26, 2.6), Vector2(0.32, 3.9), Vector2(0.4, s)])
	for cc in [[x0 + 0.6, z0 + 0.6], [x1 - 0.6, z0 + 0.6], [x0 + 0.6, z1 - 0.6], [x1 - 0.6, z1 - 0.6]]: kw.lathe(Vector3(cc[0], 0.0, cc[1]), prof, c, 14)
	k("gingham_red").cushion(Vector3(x0 + 0.35, seat, z0 + 0.35), Vector3(x1 - 0.35, seat + 0.32, z1 - 0.35), Color.WHITE, 0.25, 0.45, 0.12, 6)
	# its ladder back: two turned posts, three broad rails between them (the deepest at the top), as its back stands in the way
	var posts: Array; var rail := func(_y0: float, _y1: float) -> void: pass
	if back == "+x":
		posts = [[x1 - 0.45, z0 + 0.45], [x1 - 0.45, z1 - 0.45]]
		rail = func(y0: float, y1: float) -> void: kw.box(Vector3(x1 - 0.75, y0, z0 + 0.55), Vector3(x1 - 0.15, y1, z1 - 0.55), c, 2, 0.14)
	else:
		posts = [[x0 + 0.45, z1 - 0.45], [x1 - 0.45, z1 - 0.45]]
		rail = func(y0: float, y1: float) -> void: kw.box(Vector3(x0 + 0.55, y0, z1 - 0.75), Vector3(x1 - 0.55, y1, z1 - 0.15), c, 0, 0.14)
	for p in posts: kw.lathe(Vector3(p[0], seat, p[1]), PackedVector2Array([Vector2(0.36, 0.0), Vector2(0.3, 2.0), Vector2(0.34, back_top - seat - 0.6), Vector2(0.42, back_top - seat - 0.25), Vector2(0.0, back_top - seat)]), c, 12)
	for r in [[seat + 0.8, seat + 2.6], [seat + 3.4, seat + 5.4], [back_top - 2.2, back_top]]: rail.call(r[0], r[1])

# ---------------- on the table ----------------
## a chrome toaster on its black base: two slots in its top (dark, rimmed), the slot its lever runs in on its east end, the
## browning dial; its lever and toast move (toaster_lever(), toast())
func toaster(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var kc := k("chrome"); var mz := (lo.z + hi.z) / 2.0
	kc.cushion(Vector3(lo.x, lo.y + 0.25, lo.z), hi, CHROME_C, 0.25, 0.3, 0.0, 8)
	k("plastic").box(Vector3(lo.x + 0.15, lo.y, lo.z + 0.15), Vector3(hi.x - 0.15, lo.y + 0.32, hi.z - 0.15), Color("222326"), 0, 0.08)
	var kd := k("paint", true)
	for s: float in [-1.0, 1.0]:
		var zc := mz + s * SLOT_Z
		kd.box(Vector3(lo.x + 0.55, hi.y - 0.02, zc - 0.22), Vector3(hi.x - 0.55, hi.y + 0.012, zc + 0.22), Color("0d0d0e"))
		for r in [[lo.x + 0.42, zc - 0.34, hi.x - 0.42, zc - 0.22], [lo.x + 0.42, zc + 0.22, hi.x - 0.42, zc + 0.34], [lo.x + 0.42, zc - 0.22, lo.x + 0.55, zc + 0.22], [hi.x - 0.55, zc - 0.22, hi.x - 0.42, zc + 0.22]]:
			kc.box(Vector3(r[0], hi.y - 0.02, r[1]), Vector3(r[2], hi.y + 0.06, r[3]), CHROME_C, 0, 0.02)
	kd.box(Vector3(hi.x - 0.02, LEVER_DOWN - 0.35, mz - 0.12), Vector3(hi.x + 0.015, LEVER_UP + 0.25, mz + 0.12), Color("111113"))
	_knob(Vector3(hi.x, lo.y + 1.05, mz + 0.85), Vector3.RIGHT, 0.32, Color("1c1c1f"), "plastic")
## toast piled as steps up to the toaster (rising toward z_near): each slice a little shorter than the one under it, its
## crust darker round its toasted face
func toast_steps(x0: float, x1: float, z_far: float, z_near: float, y0: float, y1: float, n: int) -> void:
	if not live(): return
	var rise := (y1 - y0) / n; var run := (z_far - z_near) / n; var kb := k("bread")
	for j in n:   # (each slice a little into the ones over and under it: no gap between them to see through)
		var lo := Vector3(x0 + 0.04, y0 + j * rise - (0.03 if j > 0 else 0.0), z_near + 0.02); var hi := Vector3(x1 - 0.04, y0 + (j + 1) * rise + (0.03 if j < n - 1 else 0.0), z_far - j * run - 0.02)
		kb.cushion(lo, hi, Color("a8642c"), 0.2, 0.25, 0.0, 6)
		if hi.z - lo.z > 0.6: kb.quad(Vector3(lo.x + 0.28, hi.y + 0.004, lo.z + 0.28), Vector3(hi.x - 0.28, hi.y + 0.004, lo.z + 0.28), Vector3(hi.x - 0.28, hi.y + 0.004, hi.z - 0.28), Vector3(lo.x + 0.28, hi.y + 0.004, hi.z - 0.28), Vector3.UP, Color("dca85e"), Vector2(lo.x, lo.z), Vector2(hi.x, lo.z), Vector2(hi.x, hi.z), Vector2(lo.x, hi.z))
## a fruit bowl: cream with a blue band, apples, oranges and bananas in it
func fruit_bowl(at: Vector3, r: float, h: float) -> void:
	if not live(): return
	var kc := k("ceramic")
	kc.lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.45, 0.0), Vector2(r * 0.5, 0.25), Vector2(r * 0.85, h * 0.55), Vector2(r, h), Vector2(r * 0.93, h), Vector2(r * 0.78, h * 0.55), Vector2(r * 0.38, 0.4), Vector2(0.0, 0.38)]), Color("eae3d3"), 32)
	var rad := func(y: float) -> float: return r * (0.85 + 0.15 * clampf((y - h * 0.55) / (h * 0.45), 0.0, 1.0)) + 0.02
	kc.cyl(at + Vector3(0, h - 0.45, 0), rad.call(h - 0.45), rad.call(h - 0.12), 0.33, Color("3e6fb0"), 32, false)
	var kp := k("plastic"); var y := at.y + h - 0.25
	for f in [[-0.9, 0.6, 1.0, Color("c0262d")], [1.0, -0.4, 0.95, Color("8ab83d")], [0.25, 1.25, 1.05, Color("f0872a")], [-0.6, -1.15, 1.0, Color("f0872a")], [0.9, 0.85, 0.9, Color("c0262d")]]:
		var p := Vector3(at.x + float(f[0]), y + float(f[2]) * 0.3, at.z + float(f[1]))
		kp.ball(p, Vector3(f[2], float(f[2]) * 0.92, f[2]), f[3], 14, 9)
		if (f[3] as Color).r < 0.9 or (f[3] as Color).g < 0.4: k("paint").tube(PackedVector3Array([p + Vector3(0, float(f[2]) * 0.85, 0), p + Vector3(0.08, float(f[2]) * 1.2, 0.03)]), 0.07, Color("5b3a1e"), 5)
	var bp := PackedVector3Array(); var br := PackedFloat32Array()
	for i in 9:
		var t := float(i) / 8.0
		bp.push_back(at + Vector3(lerpf(-1.9, 1.9, t), h + 0.45 + 0.75 * sin(t * PI), -0.3 + 0.4 * t)); br.push_back(0.13 + 0.27 * sin(t * PI))
	k("plastic").tube(bp, br, Color("f2cd3c"), 10, true)
	k("paint").ball(bp[0], Vector3(0.15, 0.15, 0.15), Color("4a3220"), 6, 4)
## a gable-top milk carton: white with a blue band, its gable and fin, a red cap
func milk(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var kp := k("paper"); var gb := hi.y - 1.1; var mz := (lo.z + hi.z) / 2.0; var w := Color("f6f5f1")
	kp.box(lo, Vector3(hi.x, gb, hi.z), w, 0, 0.04)
	kp.box(Vector3(lo.x - 0.01, lo.y + 1.4, lo.z - 0.01), Vector3(hi.x + 0.01, lo.y + 3.2, hi.z + 0.01), Color("2f6db5"), 0, 0.0, Vector2.ZERO, 4 | 8)
	var ry := hi.y - 0.35
	kp.quad(Vector3(lo.x, gb, lo.z), Vector3(hi.x, gb, lo.z), Vector3(hi.x, ry, mz), Vector3(lo.x, ry, mz), Vector3(0, 0.6, -0.8).normalized(), w.darkened(0.03))
	kp.quad(Vector3(hi.x, gb, hi.z), Vector3(lo.x, gb, hi.z), Vector3(lo.x, ry, mz), Vector3(hi.x, ry, mz), Vector3(0, 0.6, 0.8).normalized(), w)
	kp.tri(Vector3(lo.x, gb, lo.z), Vector3(lo.x, gb, hi.z), Vector3(lo.x, ry, mz), Vector3.LEFT, w.darkened(0.05))
	kp.tri(Vector3(hi.x, gb, hi.z), Vector3(hi.x, gb, lo.z), Vector3(hi.x, ry, mz), Vector3.RIGHT, w.darkened(0.05))
	kp.box(Vector3(lo.x, ry - 0.05, mz - 0.06), Vector3(hi.x, hi.y, mz + 0.06), w, 0, 0.02)
	k("plastic").cyl(Vector3((lo.x + hi.x) / 2.0, gb + 0.3, hi.z - 0.75), 0.36, 0.34, 0.32, Color("d63a2f"), 14)
## a ring of cereal at 'at', turned by b: R from its middle to its round, r that round's own; the faces under it left out
static func _loop_bit(kit: RoomKit, at: Vector3, b: Basis, R: float, r: float, col: Color, n := 10, m := 6) -> void:
	var o := kit.vs.size()
	for i in n:
		var a := TAU * i / n; var d := Vector3(cos(a), 0.0, sin(a))
		for j in m:
			var ph := -0.7 + (PI + 1.4) * j / (m - 1); var nn := d * cos(ph) + Vector3(0, sin(ph), 0)
			kit._v(at + b * (d * (R + r * cos(ph)) + Vector3(0, r * sin(ph), 0)), b * nn, col, Vector2(a * R, ph * r))
	for i in n:
		for j in m - 1:
			var p := o + i * m + j; var q := o + ((i + 1) % n) * m + j
			kit._tri(p, q, q + 1); kit._tri(p, q + 1, p + 1)
## a cereal bowl: blue outside, cream inside, milk up round its edge and a heap of cereal rings over it to stand on, 'heap' over
## its rim in its middle (1.97.0; till then a dozen floated on the milk); a spoon's handle over its rim
func cereal_bowl(at: Vector3, r: float, h: float, heap: float) -> void:
	if not live(): return
	var kc := k("ceramic")
	kc.lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.62, 0.0), Vector2(r * 0.66, 0.16), Vector2(r * 0.86, h * 0.45), Vector2(r * 0.97, h * 0.82), Vector2(r, h - 0.03), Vector2(r * 0.985, h)]), Color("4f7fbd"), 36)
	kc.lathe(at, PackedVector2Array([Vector2(r * 0.985, h), Vector2(r * 0.945, h), Vector2(r * 0.93, h - 0.04), Vector2(r * 0.88, h * 0.7)]), Color("f3efe6"), 36)
	kc.cyl(at + Vector3(0, h * 0.8, 0), r * 0.992, r * 1.004, h * 0.09, Color("f3efe6"), 36, false)   # (a cream line round it under its rim)
	kc.disc(at + Vector3(0, h * 0.87, 0), r * 0.93, Color("f6f3ea"), 30, r * 0.5)
	var y := func(d: float) -> float: return h + heap - 0.085 - (heap + 0.03) * (d / (r * 0.78)) * (d / (r * 0.78))   # (the heap's rings' middles, d from its own)
	var kb := k("bread"); var prof := PackedVector2Array()
	for i in 7: var d := r * 0.8 * (1.0 - i / 6.0); prof.push_back(Vector2(d, float(y.call(d)) - 0.1))
	kb.lathe(at, prof, Color("a85f1c"), 24)   # (what lies under them, in their shade)
	var R := RandomNumberGenerator.new(); R.seed = 33; var put: Array[Vector2] = []; var tones := [Color("f08a24"), Color("f4c430"), Color("e0702a"), Color("f2a23a")]
	for i in 900:
		var a := R.randf() * TAU; var d := sqrt(R.randf()) * r * 0.86; var p := Vector2(cos(a), sin(a)) * d
		var gap := 0.33 if d < r * 0.68 else 0.44   # (closer over the heap, the milk between them round its edge)
		if put.any(func(o: Vector2) -> bool: return o.distance_to(p) < gap): continue
		put.push_back(p); var tl := Vector3(R.randf_range(-1, 1), 0, R.randf_range(-1, 1)); var tilt := R.randf_range(0.05, 0.42) if d < r * 0.68 else R.randf_range(0.0, 0.14)
		_loop_bit(kb, at + Vector3(p.x, maxf(float(y.call(d)), h * 0.87 + 0.02) + R.randf_range(-0.02, 0.02), p.y), Basis(tl.normalized(), tilt), 0.185, 0.085, (tones[R.randi() % 4] as Color).darkened(R.randf_range(0.0, 0.1)))
	var kk := k("chrome")
	kk.tube(PackedVector3Array([at + Vector3(r * 0.5, h * 0.98, -0.15), at + Vector3(r * 0.96, h + 0.16, 0.05), at + Vector3(r * 1.6, h + 0.42, 0.35)]), PackedFloat32Array([0.09, 0.1, 0.15]), CHROME_C, 8, true)
## sugar cubes stacked as steps ('across' of them side by side along z from z0, each w wide and h high, n steps going up
## toward +x from x0): white, their corners worn, each a hair out of line with the next
func sugar_cubes(x0: float, z0: float, y: float, w: float, h: float, across: int, n: int) -> void:
	if not live(): return
	var ks := k("paper"); var R := RandomNumberGenerator.new(); R.seed = 61
	for i in n:
		for l in i + 1:
			for q in across:
				var o := Vector3(R.randf_range(0.0, 0.025), 0.0, R.randf_range(0.0, 0.025)); var c := Color("f4f0e6").darkened(R.randf_range(0.0, 0.05))
				ks.box(Vector3(x0 + w * i, y + h * l, z0 + w * q) + o, Vector3(x0 + w * (i + 1) - 0.02, y + h * (l + 1), z0 + w * (q + 1) - 0.02) + Vector3(0, 0, o.z * 0.5), c, 0, 0.055)
## a salt (white) or pepper (dark) shaker: its glass, its chrome cap with holes
func shaker(at: Vector3, salt: bool) -> void:
	if not live(): return
	k("ceramic").lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.6, 0.0), Vector2(0.6, 0.1), Vector2(0.52, 0.9), Vector2(0.56, 1.5), Vector2(0.5, 1.62)]), Color("f3f1ea") if salt else Color("494340"), 18)
	k("chrome").lathe(at + Vector3(0, 1.6, 0), PackedVector2Array([Vector2(0.52, 0.0), Vector2(0.55, 0.08), Vector2(0.5, 0.4), Vector2(0.28, 0.56), Vector2(0.0, 0.6)]), CHROME_C, 18)
	for i in (5 if salt else 3): k("paint", true).disc(at + Vector3(cos(TAU * i / 5.0) * 0.14, 2.205, sin(TAU * i / 5.0) * 0.14), 0.045, Color("202022"), 6)
## the robot vacuum's dock against the south wall: dark grey (black, it was a hole in the wall at 낮음), its sloped front with two contacts, a light
func dock(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	xf = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(hi.x, 0.0, 0.0))
	k("plastic").extrude(PackedVector2Array([Vector2(lo.z, 0.0), Vector2(hi.z, 0.0), Vector2(hi.z, hi.y), Vector2(hi.z - 1.6, hi.y), Vector2(lo.z + 0.25, 0.5), Vector2(lo.z, 0.35)]), hi.x - lo.x, Color("5a5e65"))
	xf = Transform3D.IDENTITY
	var mx := (lo.x + hi.x) / 2.0
	for s in [-1.0, 1.0]: k("chrome", true).box(Vector3(mx + s * 1.6 - 0.5, 0.36, lo.z + 0.2), Vector3(mx + s * 1.6 + 0.5, 0.42, lo.z + 0.9), CHROME_C, 0, 0.03)
	k("glow").quad(Vector3(mx - 0.8, hi.y + 0.01, hi.z - 1.35), Vector3(mx + 0.8, hi.y + 0.01, hi.z - 1.35), Vector3(mx + 0.8, hi.y + 0.01, hi.z - 1.15), Vector3(mx - 0.8, hi.y + 0.01, hi.z - 1.15), Vector3.UP, Color("39d5ff"))

## a twine stretched from a to b (the line you slide down), knotted round the neck of the jar at 'neck' (its middle at that
## height, r round) above a, and on past b down to where it is tied low (lo)
func twine(a: Vector3, b: Vector3, c: Color, neck: Vector3, r: float, lo: Vector3) -> void:
	if not live(): return
	var kr := k("rope")
	var ring := PackedVector3Array()
	for i in 17: var t := TAU * i / 16.0; ring.push_back(neck + Vector3(cos(t) * r, 0.04 * sin(t * 3.0), sin(t) * r))
	kr.tube(ring, 0.1, c, 5)
	var tie := neck + (Vector3(a.x, neck.y, a.z) - neck).normalized() * r
	for seg in [[tie, a, 4], [a, b, 20], [b, lo, 6]]:
		var p0: Vector3 = seg[0]; var p1: Vector3 = seg[1]; var m: int = seg[2]; var path := PackedVector3Array()
		var sag := 0.0 if p0 == a else 0.18
		for i in m + 1:
			var f := float(i) / m; path.push_back(p0.lerp(p1, f) + Vector3(0, -sag * sin(PI * f), 0))
		kr.tube(path, 0.1, c, 6)
	for p in [tie, lo]: kr.ball(p, Vector3(0.28, 0.24, 0.28), c.darkened(0.08), 8, 5)

# ---------------- what moves (made once, put by ToyKitchen) ----------------
static var _meshes := {}
## a moving part's mesh (a surface a material), drawn once by 'draw' (a KitchenArt method) and kept: its own frame (the
## materials the kitchen's, so made while it is in use)
static func _part(key: String, draw: StringName) -> ArrayMesh:
	if _meshes.has(key): return _meshes[key]
	var A := KitchenArt.new(); A.keep = true; A.region = "part"; A.call(draw)
	var m := ArrayMesh.new()
	for kk: String in A.kits:
		var kit: RoomKit = A.kits[kk]
		if kit.is_empty(): continue
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = kit.vs; arr[Mesh.ARRAY_NORMAL] = kit.ns; arr[Mesh.ARRAY_COLOR] = kit.cs; arr[Mesh.ARRAY_TEX_UV] = kit.uv; arr[Mesh.ARRAY_INDEX] = kit.idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(m.get_surface_count() - 1, mat(kk.substr(kk.find("|") + 1)))
	_meshes[key] = m; return m
## the robot vacuum (its front +z, its foot at 0, its top at ToyKitchen.VAC_TOP): a low drum, a glossy top with its button and
## a little turret at its back, a rubber bumper round its front half
static func vacuum() -> ArrayMesh: return _part("vac", &"_vac")
func _vac() -> void:
	var R := ToyKitchen.VAC_R; var H := ToyKitchen.VAC_TOP; var body := Color("34373c")
	k("plastic").lathe(Vector3.ZERO, PackedVector2Array([Vector2(R - 0.3, 0.06), Vector2(R - 0.05, 0.2), Vector2(R, 0.32), Vector2(R, H - 0.24), Vector2(R - 0.16, H - 0.05), Vector2(R - 0.4, H)]), body, 44)
	k("enamel").disc(Vector3(0, H, 0), R - 0.4, Color("1b1d20"), 44)
	k("chrome").disc(Vector3(0, H + 0.005, 0), R - 0.42, CHROME_C.darkened(0.3), 44, R - 0.62)
	k("chrome").cyl(Vector3(0, H, 0), 0.72, 0.7, 0.05, CHROME_C, 24)
	k("plastic").cyl(Vector3(0, H + 0.05, 0), 0.52, 0.5, 0.05, Color("2a2c30"), 24)
	k("plastic").cyl(Vector3(0, H, -1.75), 0.75, 0.7, 0.16, Color("2a2c30"), 20)
	k("paint").lathe(Vector3.ZERO, PackedVector2Array([Vector2(R + 0.02, 0.24), Vector2(R + 0.12, 0.36), Vector2(R + 0.12, H - 0.3), Vector2(R + 0.02, H - 0.2)]), Color("141516"), 28, true, PI * 0.08, PI * 0.92)
	k("paint").disc(Vector3(0, 0.05, 0), R - 0.3, Color("101012"), 32, 0.0, false)
## its side brush: a hub and three tufts of bristles reaching out from under its edge (it spins)
static func vac_brush() -> ArrayMesh: return _part("brush", &"_brush")
func _brush() -> void:
	k("plastic").cyl(Vector3.ZERO, 0.24, 0.22, 0.1, Color("e6e2da"), 12)
	for i in 3:
		var a := TAU * i / 3.0
		for j in 5:
			var b := a + (j - 2) * 0.06; var d := Vector3(cos(b), 0, sin(b))
			k("paint").tube(PackedVector3Array([d * 0.15 + Vector3(0, 0.05, 0), d * 0.7 + Vector3(0, 0.02, 0), d * 1.2 + Vector3(0, -0.03, 0)]), PackedFloat32Array([0.04, 0.03, 0.02]), Color("3a3d42") if j % 2 else Color("e9e6df"), 3)
## its light: a ring round its button (it blinks)
static func vac_led() -> ArrayMesh: return _part("led", &"_led")
func _led() -> void:
	k("glow").disc(Vector3(0, ToyKitchen.VAC_TOP + 0.06, 0), 0.68, Color("39d5ff"), 24, 0.54)
## the toaster's lever: its chrome stalk and black knob, out along +x from its root
static func toaster_lever() -> ArrayMesh: return _part("lever", &"_lever")
func _lever() -> void:
	k("chrome").box(Vector3(-0.1, -0.12, -0.15), Vector3(0.45, 0.12, 0.15), CHROME_C, 0, 0.05)
	k("plastic").cushion(Vector3(0.35, -0.3, -0.42), Vector3(1.05, 0.26, 0.42), Color("1a1a1c"), 0.3, 0.4, 0.0, 6)
## a slice of toast standing in a slot (thin along z, its foot at 0): toasted faces, its crust round them, its top in lobes
static func toast() -> ArrayMesh: return _part("toast", &"_toast")
func _toast() -> void:
	var w := 3.4; var h := 2.6; var t := 0.36; var out := PackedVector2Array(); var inn := PackedVector2Array()
	for p in [Vector2(-w / 2.0, 0.0), Vector2(w / 2.0, 0.0), Vector2(w / 2.0, h * 0.7)]: out.push_back(p)
	for i in range(1, 12):
		var a := PI * i / 12.0
		out.push_back(Vector2(cos(a) * w * 0.53, h * 0.7 + sin(a) * h * 0.3 * (1.0 + 0.12 * cos(a * 2.0))))
	out.push_back(Vector2(-w / 2.0, h * 0.7))
	var c := Vector2(0.0, h * 0.48)
	for p in out: inn.push_back(c + (p - c) * 0.84)
	xf = Transform3D(Basis.IDENTITY, Vector3(0, 0, -t / 2.0)); k("bread").extrude(out, t, Color("a8642c"))
	xf = Transform3D(Basis.IDENTITY, Vector3(0, 0, -t / 2.0 - 0.006)); k("bread").extrude(inn, t + 0.012, Color("dcab62"), true, true, false)
	xf = Transform3D.IDENTITY
## a loose ring of the cereal, one of three colours (its middle at 0): what hops up under your feet in the bowl (1.97.0)
static func loose_loop(i: int) -> ArrayMesh: return _part("loop%d" % i, [&"_loose0", &"_loose1", &"_loose2"][i])
func _loose0() -> void: _loose(Color("f08a24"))
func _loose1() -> void: _loose(Color("f4c430"))
func _loose2() -> void: _loose(Color("e0702a"))
func _loose(col: Color) -> void:   # (its under side too: the bowl's rings have none, nobody sees it there)
	for b: Basis in [Basis.IDENTITY, Basis(Vector3.RIGHT, PI)]: _loop_bit(k("bread"), Vector3.ZERO, b, 0.185, 0.085, col, 14, 7)
## a burner's ring of blue flame (its middle at 0): tongues leaning out round it, lit by adding light (a muzzle flame's
## material: no shader of its own)
static func flame_ring() -> ArrayMesh:
	if _meshes.has("flame"): return _meshes.flame
	var st := RoomKit.new(); var n := 18; var r := 1.3
	for i in n:
		var a := TAU * (i + 0.5) / n; var d := Vector3(cos(a), 0, sin(a)); var sd := Vector3(-sin(a), 0, cos(a))
		var w := 0.36; var h := 0.62; var base := d * r; var tip := d * (r + 0.3) + Vector3(0, h, 0)
		# (two crossed quads a tongue: one across the way it leans, one along it; the picture's tongue on each)
		st.quad(base - sd * w / 2.0, base + sd * w / 2.0, tip + sd * w / 2.0, tip - sd * w / 2.0, d, Color.WHITE, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
		st.quad(base - d * w * 0.45, base + d * w * 0.45, tip + d * w * 0.45, tip - d * w * 0.45, sd, Color.WHITE, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	var m := st.mesh()
	var fm := StandardMaterial3D.new(); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fm.albedo_texture = KitchenTex.flame()
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; fm.disable_fog = true; fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	fm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.surface_set_material(0, Gfx.see_through(fm))
	_meshes.flame = m; return m
