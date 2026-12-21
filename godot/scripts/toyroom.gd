class_name ToyRoom
extends RefCounted
## Stage 5: a child's bedroom seen at toy size. You are about 5 cm tall, so the bed is a plateau, the desk a cliff and the
## bookshelf a mountain. West: the desk. East: the bunk bed. Between them a bridge of building blocks. South: the carpet and
## the toy bins. North: the bookshelf and the wardrobe, the highest ground. Round the desk and the bed, the toy train.
## Heights: floor 0, mattress 6, desk 9, bookshelf 20, wardrobe 24, upper bunk 28 (the top of the room: the tape measure runs
## from it down to the wardrobe).

const HALF := 70.0
const BED_Y := 6.0
## the furniture's names on the tactical map, as the owner drew them: [name, x, z] at the middle of each piece seen from above
## (the bookshelf and the wardrobe along the north wall, the desk to the west, the bunk bed to the east)
const NAMES := [["책장", -34.0, -63.0], ["옷장", 28.0, -62.0], ["책상", -42.0, -4.0], ["2층침대", 36.0, 0.0]]
const BED := [10.0, -30.0, 62.0, 30.0, 4.0]   # under the bed: [minx, minz, maxx, maxz] and below this height (the frame is at 4.4)
static func under_bed(p: Vector3) -> bool: return rug_on and p.x > BED[0] and p.x < BED[2] and p.z > BED[1] and p.z < BED[3] and p.y < BED[4]
## whether the map built last is this room (1.87.0: 5-1's kitchen, ToyKitchen, sets it false: no rug there, no bunk bed, and
## what lies about lies on its tiles; 5-2's yard, ToyYard, as well, 1.88.0, 5-3's bathroom, ToyBathroom, 1.89.0, and 5-4's living
## room, ToyLiving, 1.90.0; the room's
## build sets it again)
static var rug_on := true
## a place to hide on the map built last, for the march's quiet verse (Main.music_for): under the bunk bed here, under the
## kitchen's island there, under the yard's deck or its potting bench (1.88.0), under the bathroom's vanity (1.89.0), under the
## living room's media console or its coffee table (1.90.0)
static func hiding(p: Vector3) -> bool:
	if rug_on: return under_bed(p)
	match RoomArt.map:
		"yard": return ToyYard.under_cover(p)
		"bathroom": return ToyBathroom.under_cover(p)
		"living": return ToyLiving.under_cover(p)
	return ToyKitchen.under_island(p)
## how high the rug's top lies over the floor at a place (it is drawn, not stood on: feet sink into its pile; what is left
## lying about lies on top of it)
const RUG := [-46.0, 34.0, 46.0, 66.0]   # its edge [minx, minz, maxx, maxz]: 0.08 thick; three metres in (two at the ends), 0.1
static func rug(x: float, z: float) -> float:
	if not rug_on: return 0.0
	if x <= RUG[0] or x >= RUG[2] or z <= RUG[1] or z >= RUG[3]: return 0.0
	return 0.1 if (x > RUG[0] + 3.0 and x < RUG[2] - 3.0 and z > RUG[1] + 2.0 and z < RUG[3] - 2.0) else 0.08
## the rug's two boxes ([minx, miny, minz, maxx, maxy, maxz]): all of it 0.08 thick, its middle 0.1 (as _south draws it)
static func rug_boxes() -> Array:
	return [[RUG[0], 0.0, RUG[1], RUG[2], 0.08, RUG[3]], [RUG[0] + 3.0, 0.08, RUG[1] + 2.0, RUG[2] - 3.0, 0.1, RUG[3] - 2.0]]
## a ray from o along d (a unit vector), as far as max_t, into the rug: where it meets it first, the top of its pile or the
## side of its edge, left in Phys's rh_t and rh_n as Phys.raycast_static leaves its own (rh_box: none); false if it meets
## none of it on its way (nor if it starts inside the pile). The rug stops no shot, but what a toy's dart or tack is left in
## or lies on there is on its pile's top as you see it, not hidden in it on the floor under it (1.63.1)
static func rug_ray(o: Vector3, d: Vector3, max_t: float) -> bool:
	if not rug_on: return false
	var best := max_t; var bn := Vector3.ZERO
	for b: Array in rug_boxes():
		var t0 := -INF; var t1 := best; var nn := Vector3.ZERO; var ok := true
		for ax in 3:
			var lo: float = b[ax]; var hi: float = b[ax + 3]
			if absf(d[ax]) < 1e-9:
				if o[ax] < lo or o[ax] > hi: ok = false; break
				continue
			var ta: float = (lo - o[ax]) / d[ax]; var tb: float = (hi - o[ax]) / d[ax]; var s := -1.0
			if ta > tb: var q := ta; ta = tb; tb = q; s = 1.0
			if ta > t0: t0 = ta; nn = Vector3.ZERO; nn[ax] = s
			if tb < t1: t1 = tb
			if t0 > t1: ok = false; break
		if ok and t0 >= -1e-6 and t0 < best and nn != Vector3.ZERO: best = maxf(t0, 0.0); bn = nn   # (one that starts inside it: t0 behind, none)
	if bn == Vector3.ZERO: return false
	Phys.rh_t = best; Phys.rh_n = bn; Phys.rh_box = null
	return true
## Phys.raycast_static, and the rug as well (rug_ray): what a toy's dart or tack falls on there lies on its pile's top
static func raycast(o: Vector3, d: Vector3, max_t: float) -> bool:
	var hit := Phys.raycast_static(o, d, max_t)
	return rug_ray(o, d, Phys.rh_t) or hit   # (the rug, if it is nearer than what Phys met: its own left in Phys)
## p lifted onto the rug's top if it is down in its pile (a dart or a tack dropping off an enemy's foot, sunk in it)
static func out_of_rug(p: Vector3) -> Vector3:
	var h := rug(p.x, p.z)
	if p.y < h and p.y > -0.05: p.y = h
	return p
const DESK_Y := 9.0
const BUNK_Y := 28.0
const SHELF_Y := 20.0
const WARD_Y := 24.0
## the stairs from the mattress up to the upper bunk: so many steps, each this deep (each rise under the half metre you step up)
const STAIRS := 46
const STAIR_RUN := 0.8
## the tape measure's two ends: its case on the upper bunk (you touch it there), its hook on the wardrobe's top
const TAPE := [Vector3(40.2, BUNK_Y + 2.4, -29.7), Vector3(28.0, WARD_Y + 2.2, -63.0)]
## the toy train's track, its corners in the order the train runs (as the owner drew it on the map, 1.49.0; it went round
## the carpet before): east along the carpet's north edge, north up the east wall past the bunk bed's headboard, west along
## the floor between the wardrobe and the bookshelf on one side and the bed and the desk on the other, south down the west
## wall past the desk. A team mode may bend it round its own things (ToyMode.train_loop)
const TRAIN := [Vector3(-66.0, 0, 36.5), Vector3(66.0, 0, 36.5), Vector3(66.0, 0, -50.0), Vector3(-66.0, 0, -50.0)]

var world: World
var G: Node3D
var parts: Array = []            # boxes to merge into one mesh: [sx, sy, sz, x, y, z, colour]
var pads: Array = []             # springs: {x, z, y, r, vy}
var catapults: Array = []        # {x, z, y (how high it throws you from), vel: Vector3, and CatArt.rig's: its frame B, its parts, its throw}
var ziplines: Array = []         # {a: Vector3, b: Vector3, speed}
var tacks: Array = []            # thumbtack patches: {x, z, r}
var beds: Array = []             # mattress areas: [minx, minz, maxx, maxz, y] (a little more spring in your jump)
var pillows: Array = []          # (1.73.1) the pillows, soft under you: {b: its collider, top: its top when full, D: how far it gives,
                                 # depth, v: how far and how fast it has given now, at: the dent's middle (x, z), mi, mat, on}
var _prng := RandomNumberGenerator.new()   # (their sound's take and pitch: nothing drawn from the game's own random numbers)
var _vy := 0.0                   # (how fast you were going up or down, the frame before: how hard you land on a pillow)
var train: Dictionary = {}
var riding = null                # the zipline you are on: {line, t}
var _tack_t := 0.0
var tm = null                    # the team mode being played here (ToyMatch), or null for the sweep
var train_hold := false          # (bedtime: the toy train keeps still while the room's owner looks in)

## a part of the room the team mode builds its own way, or leaves out to make room for its own things
func _skip(what: String) -> bool: return tm != null and tm.mode.skips(what)

# ---------- building helpers ----------
## a box given by its corners; it is drawn and (unless told otherwise) stands in the way (a team mode's own things: the
## room's are drawn by RoomArt, 1.67.0)
func box(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, color: String, kind := "concrete", solid := true) -> Phys.Box:
	parts.push_back([x1 - x0, y1 - y0, z1 - z0, (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, color])
	return Phys.add_collider(x0, y0, z0, x1, y1, z1, kind) if solid else null
## what stands in the way only: RoomArt draws what is there (1.67.0; each where and in the order box() put it before)
func solid(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, kind := "concrete") -> Phys.Box:
	return Phys.add_collider(x0, y0, z0, x1, y1, z1, kind)
## a round thing's collider as cyl() makes it, and a ball's as ball() does
func _cyl_solid(at: Vector3, r: float, h: float) -> void: Phys.add_collider(at.x - r * 0.9, at.y - h / 2, at.z - r * 0.9, at.x + r * 0.9, at.y + h / 2, at.z + r * 0.9, "concrete")
func _ball_solid(at: Vector3, r: float) -> void: Phys.add_collider(at.x - r * 0.75, at.y - r, at.z - r * 0.75, at.x + r * 0.75, at.y + r * 0.8, at.z + r * 0.75, "concrete")

## steps climbing along x or z: n steps of 'rise', each 'run' deep and 'width' wide, starting at (x, y, z); dir is "+x", "-x", "+z" or "-z"
func stairs(x: float, y: float, z: float, dir: String, n: int, rise: float, run: float, width: float, color: String, color2 := "") -> void:
	for i in n:
		var c := color2 if (color2 != "" and i % 2 == 1) else color; var top := y + (i + 1) * rise
		match dir:
			"+x": box(x + i * run, y, z - width / 2, x + (i + 1) * run, top, z + width / 2, c)
			"-x": box(x - (i + 1) * run, y, z - width / 2, x - i * run, top, z + width / 2, c)
			"+z": box(x - width / 2, y, z + i * run, x + width / 2, top, z + (i + 1) * run, c)
			"-z": box(x - width / 2, y, z - (i + 1) * run, x + width / 2, top, z - i * run, c)
## the same steps, standing in the way only
func _steps(x: float, y: float, z: float, dir: String, n: int, rise: float, run: float, width: float) -> void:
	for i in n:
		var top := y + (i + 1) * rise
		match dir:
			"+x": solid(x + i * run, y, z - width / 2, x + (i + 1) * run, top, z + width / 2)
			"-x": solid(x - (i + 1) * run, y, z - width / 2, x - i * run, top, z + width / 2)
			"+z": solid(x - width / 2, y, z + i * run, x + width / 2, top, z + (i + 1) * run)
			"-z": solid(x - width / 2, y, z - (i + 1) * run, x + width / 2, top, z - i * run)
## stacked books as steps along x ("+x" or "-x"; the steps as stairs() makes them): drawn as books, spines toward 'spine'.
## mine: a team mode's own (drawn each time, as the rest of its things)
func book_stairs(x: float, y: float, z: float, dir: String, n: int, rise: float, run: float, width: float, sd: int, spine := Vector3.BACK, mine := false) -> void:
	_steps(x, y, z, dir, n, rise, run, width)
	var v := art.vol; art.vol = mine or v
	art.book_stairs(x, x + (n * run if dir == "+x" else -n * run), y, z - width / 2, z + width / 2, n, rise, run, spine, sd)
	art.vol = v

func round_thing(mesh: Mesh, at: Vector3, color: String, rough := 0.6, metal := 0.0, alpha := 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = mesh; var mat := Gfx.std(Color(color), rough, metal)
	if alpha < 1.0: mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mat.albedo_color.a = alpha
	m.material_override = mat; m.position = at; G.add_child(m)
	return m

func cyl(at: Vector3, r: float, h: float, color: String, solid := true, top_r := -1.0) -> MeshInstance3D:
	var c := CylinderMesh.new(); c.bottom_radius = r; c.top_radius = r if top_r < 0.0 else top_r; c.height = h; c.radial_segments = 20
	if solid: _cyl_solid(at, r, h)
	return round_thing(c, at, color)

func ball(at: Vector3, r: float, color: String, solid := true) -> MeshInstance3D:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2
	if solid: _ball_solid(at, r)
	return round_thing(s, at, color, 0.35)

# ---------- the room ----------
var art: RoomArt                 # the room as it looks (1.67.0)
func build(w: World, group: Node3D) -> void:
	world = w; G = group; rug_on = true; RoomArt.use("room"); art = RoomArt.new(); pillows.clear(); _prng.seed = 1731
	Phys.set_world_size(HALF); Phys.set_nav(150, 1.0)
	# the plank floor, the walls with their mouldings, the ceiling, the window (RoomArt); the walls and the skirting stand in the way
	var south := not _skip("south_wall")   # (bedtime: the wall with the room's door in it is the team mode's)
	art.shell(south)
	for wl in [[-HALF - 1.0, -HALF, -HALF, HALF], [HALF, -HALF, HALF + 1.0, HALF], [-HALF, -HALF - 1.0, HALF, -HALF], [-HALF, HALF, HALF, HALF + 1.0]]:
		if wl[1] == HALF and not south: continue
		solid(wl[0], 0, wl[1], wl[2], 46.0, wl[3])
		var sk := [wl[0] - (0.0 if wl[2] - wl[0] > 5 else 0.3), 0.0, wl[1] - (0.3 if wl[2] - wl[0] > 5 else 0.0), wl[2] + (0.0 if wl[2] - wl[0] > 5 else 0.3), 2.2, wl[3] + (0.3 if wl[2] - wl[0] > 5 else 0.0)]
		Phys.add_trim(sk[0], sk[1], sk[2], sk[3], sk[4], sk[5])   # (the skirting: shots meet its face, nothing walks into it, 1.63.0)
	_bed(); _desk(); _bridge(); _south(); _train(); _north()
	if tm != null: tm.mode.build_room(self); tm.build_graph()   # the team mode's own things, then the ways the toys walk
	art.flush(G)
	for i in pillows.size():   # (each pillow its own mesh, drawn with the dent in it)
		var pw: Dictionary = pillows[i]; var mi: MeshInstance3D = art.drawn.get("pillow%d|cloth" % i)
		if mi == null: continue
		pw.mi = mi; pw.mat = RoomArt.dent_mat(pw.base, pw.top); mi.material_override = pw.mat
	if not parts.is_empty():   # (the team mode's boxy things in one mesh)
		var mi := MeshInstance3D.new(); mi.mesh = Gfx.merge_boxes(parts, true); var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.roughness = 0.75; mi.material_override = mat; G.add_child(mi)
	_crates()
	Phys.index_colliders(); Phys.build_nav()
	world.start = {"x": 0.0, "z": 56.0, "yaw": 0.0} if tm == null else tm.mode.start(); world.spawns.clear()

## wooden toy boxes with health potions in them, as in every other stage: on the floor, in the blanket's trenches, on the desk and the
## upper bunk; never on a way up (stairs, ladder, springs, catapults, the ends of the bridge and the tapes), the train's track or the tacks
const CRATES := 24
func _crates() -> void:
	var R := World.Rng.new(77); var placed: Array = []
	var levels := [[0.5, -62.0, 62.0, -62.0, 62.0, 0.0], [0.7, 12.0, 47.0, -28.0, 28.0, BED_Y], [0.85, -60.0, -24.0, -26.0, 18.0, DESK_Y], [1.0, 12.0, 58.0, -28.0, 28.0, BUNK_Y]]
	var keep_off := func(x: float, z: float, y: float) -> bool:
		var near := func(px: float, pz: float, r: float) -> bool: return Vector2(x - px, z - pz).length() < r
		if y == 0.0:
			if (x > -2.0 and x < 11.5 and z > 14.0 and z < 26.0) or (x > -41.5 and x < -20.5 and z > 18.5 and z < 29.5): return true   # the blanket and the books, up
			if near.call(6.0, -22.0, 3.5) or near.call(6.0, 10.0, 3.5) or near.call(-14.0, 30.0, 4.5) or near.call(52.0, 41.0, 4.5) or near.call(-4.0, 46.0, 6.5) or near.call(30.0, 43.0, 5.0): return true
			if track_d(x, z) < 2.6 or near.call(0.0, 56.0, 10.0): return true   # the train's track, and where you come down
		elif y == BED_Y: return (x < 19.0 and absf(z) < 6.0) or near.call(30.0, 0.0, 3.0)
		elif y == DESK_Y: return (x > -30.0 and absf(z) < 6.0) or (x > -38.0 and x < -30.0 and z > -28.0 and z < -20.0) or (x > -42.0 and z > 16.0) or near.call(-30.0, -6.0, 4.0)
		else: return near.call(TAPE[0].x, TAPE[0].z + 1.0, 4.0) or near.call(46.0, 18.0, 4.0) or (x > 16.0 and x < 26.0 and z > 23.0)   # where the tape starts, where the catapult puts you down, the stairs' top
		return false
	world._place_crates(G, CRATES, func() -> Array:
			var k := R.next(); var L: Array = levels[3]
			for l in levels:
				if k < l[0]: L = l; break
			var x := R.rng(L[1], L[2]); var z := R.rng(L[3], L[4]); return [x, z, L[5]],
		func(x: float, z: float, y: float) -> bool:
			var g0 := Phys.ground_at(x, y + 1.0, z, 0.05)
			if absf(g0 - y) > 0.01 or absf(Phys.ground_at(x, y + 1.0, z, 0.75) - g0) > 0.01: return false   # flat under the whole box
			if Phys.collide_at(x, y + 0.05, z, 0.7, 1.25) != null or Phys.ceil_at(x, y, z, 0.6, 1.2) < y + 1.3 or keep_off.call(x, z, y): return false
			if tm != null and tm.keep_off(x, z, y): return false   # (a team mode: not on the toys' ways, nor at a base)
			for p: Vector3 in placed:
				if p.distance_to(Vector3(x, y, z)) < 4.0: return false
			placed.push_back(Vector3(x, y, z)); return true, true)

## east: the bunk bed. the lower mattress is the main battlefield; under it, a dark crawl space. (as it looks, 1.67.0: a
## castle bunk bed of honey wood, bricks on its posts and rails, a tower, a telescope, fairy lights and a spiral slide)
func _bed() -> void:
	var x0 := 10.0; var x1 := 62.0; var z0 := -30.0; var z1 := 30.0
	art.region = "bed"
	for p in [[x0, z0], [x1 - 2.4, z0], [x0, z1 - 2.4], [x1 - 2.4, z1 - 2.4]]: solid(p[0], 0, p[1], p[0] + 2.4, BUNK_Y + 2.0, p[1] + 2.4, "wood"); art.post(p[0], p[1], BUNK_Y + 2.0)   # the four posts, floor to top
	solid(x0, 4.4, z0, x1, 5.2, z1, "wood"); solid(x0 + 0.6, 5.2, z0 + 0.6, x1 - 0.6, BED_Y, z1 - 0.6, "bed")   # frame and mattress (walk under it: 4.4 m clear)
	art.frame(x0, x1, z0, z1, 4.0, 5.4, 4.4); art.mattress(Vector3(x0 + 0.6, 5.2, z0 + 0.6), Vector3(x1 - 0.6, BED_Y, z1 - 0.6))
	beds.push_back([x0, z0, x1, z1, BED_Y])
	solid(x1, 0, z0, x1 + 1.6, BUNK_Y + 2.0, z1, "wood"); art.headboard(x1, x1 + 1.6, z0, z1, BUNK_Y + 2.0)   # the headboard, against the east wall
	# pillows and the teddy bear at the head of the bed: bunkers
	_pillow(Vector3(49.0, BED_Y, -26.0), Vector3(59.0, BED_Y + 2.6, -8.0)); _pillow(Vector3(49.0, BED_Y, 8.0), Vector3(59.0, BED_Y + 2.6, 26.0))   # (1.73.0: both white, as the owner's picture; 1.73.1: soft)
	solid(51.5, BED_Y, -4.5, 58.5, BED_Y + 5.0, 4.5, "bed")   # (the teddy plump, on a folded blanket: as wide as what stands in the way)
	art.roll(Vector3(51.5, BED_Y, -4.5), Vector3(58.5, BED_Y + 1.4, 4.5), ROLL.lightened(0.08)); art.teddy(Vector3(55.0, BED_Y + 1.2, 0.0), -PI / 2.0, 1.0, 1.2)
	# a crumpled knitted blanket: long folds with trenches between them, gaps to cross through
	art.knit_sheet(x0 + 0.6, 47.0, z0 + 0.6, z1 - 0.6, BED_Y, BLANKET)
	var folds := [[16.0, -24.0, 2.0, 20.0], [22.0, -6.0, 2.2, 22.0], [28.0, -26.0, 1.9, 16.0], [28.0, -4.0, 1.9, 12.0], [34.0, 6.0, 2.3, 20.0], [40.0, -22.0, 2.0, 24.0], [40.0, 10.0, 2.0, 14.0], [16.0, 6.0, 1.8, 18.0]]
	for i in folds.size():
		var f: Array = folds[i]; solid(f[0], BED_Y, f[1], f[0] + 2.6, BED_Y + f[2], f[1] + f[3], "bed")
		art.roll(Vector3(f[0], BED_Y, f[1]), Vector3(f[0] + 2.6, BED_Y + f[2] + 0.15, f[1] + f[3]), ROLL.darkened(0.05 * (i % 3)))
	# the blanket hangs over the west edge down to the floor: the way up from the carpet
	_steps(x0 - 14 * 0.75, 0, 20.0, "+x", 14, BED_Y / 14.0, 0.75, 9.0); art.drape(x0 - 14 * 0.75, x0, BED_Y, 20.0 - 4.5, 20.0 + 4.5, BLANKET)   # lowest step out on the floor, the top one against the bed
	# the upper bunk: its slab, a rail to hide behind, and the ladder up from the mattress
	solid(x0, BUNK_Y - 1.0, z0, x1, BUNK_Y - 0.4, z1, "wood"); solid(x0 + 0.6, BUNK_Y - 0.4, z0 + 0.6, x1 - 0.6, BUNK_Y, z1 - 0.6, "bed"); beds.push_back([x0, z0, x1, z1, BUNK_Y])
	art.frame(x0, x1, z0, z1, BUNK_Y - 1.4, BUNK_Y - 0.2, BUNK_Y - 1.0); art.mattress(Vector3(x0 + 0.6, BUNK_Y - 0.4, z0 + 0.6), Vector3(x1 - 0.6, BUNK_Y, z1 - 0.6))
	for r in [[x0, z0, x1, z0 + 0.6], [x0, z1 - 0.6, 18.4, z1], [23.0, z1 - 0.6, x1, z1], [x0, z0, x0 + 0.6, -6.0], [x0, 6.0, x0 + 0.6, z1]]:
		solid(r[0], BUNK_Y, r[1], r[2], BUNK_Y + 1.3, r[3], "wood"); art.bunk_rail(Vector3(r[0], BUNK_Y, r[1]), Vector3(r[2], BUNK_Y + 1.3, r[3]), Vector2(55.2, 58.8) if r[1] > 0.0 and r[0] > 20.0 else Vector2.ZERO)   # (the slide starts at a gap in its bricks)
	# the stairs up: outside the frame on the south side, from the bedside shelf along nearly the whole bed to a landing by its
	# west end, where the rail is open. open planks on two side boards (not a wall: you still see in under them)
	var n := STAIRS; var rise := (BUNK_Y - BED_Y) / n; var sx := x1 - 3.0; var sz := z1 + 1.7
	for i in n: var top := BED_Y + (i + 1) * rise; solid(sx - (i + 1) * STAIR_RUN, top - 0.5, sz - 1.7, sx - i * STAIR_RUN, top, sz + 1.7, "wood"); art.tread(Vector3(sx - (i + 1) * STAIR_RUN, top - 0.5, sz - 1.7), Vector3(sx - i * STAIR_RUN, top, sz + 1.7), i)
	var lx := sx - n * STAIR_RUN   # the landing, level with the upper bunk, and a post at its end to stop you walking off
	solid(lx - 3.2, BUNK_Y - 0.6, sz - 1.7, lx, BUNK_Y, sz + 1.7, "wood"); solid(lx - 3.8, BUNK_Y - 0.6, sz - 1.7, lx - 3.2, BUNK_Y + 1.3, sz + 1.7, "wood")
	art.tread(Vector3(lx - 3.2, BUNK_Y - 0.6, sz - 1.7), Vector3(lx, BUNK_Y, sz + 1.7), 0); art.wood(Vector3(lx - 3.8, BUNK_Y - 0.6, sz - 1.7), Vector3(lx - 3.2, BUNK_Y + 1.3, sz + 1.7), RoomArt.HONEY_DK, 1)
	for e in [-1.0, 1.0]: art.beam(Vector3(sx + 0.3, BED_Y - 0.35, sz + e * 1.55), Vector3(lx, BUNK_Y - 0.95, sz + e * 1.55), 0.3, 0.8, RoomArt.HONEY_DK)
	art.handrail(Vector3(sx - 0.4, BED_Y + rise + 1.1, sz + 1.5), Vector3(lx + 0.4, BUNK_Y + 1.1, sz + 1.5), 9)
	_pillow(Vector3(48.0, BUNK_Y, -24.0), Vector3(58.0, BUNK_Y + 2.4, -10.0)); solid(20.0, BUNK_Y, 4.0, 22.6, BUNK_Y + 1.8, 22.0, "bed"); solid(34.0, BUNK_Y, -22.0, 36.6, BUNK_Y + 1.8, -2.0, "bed")
	art.roll(Vector3(20.0, BUNK_Y, 4.0), Vector3(22.6, BUNK_Y + 1.9, 22.0), ROLL_UP); art.roll(Vector3(34.0, BUNK_Y, -22.0), Vector3(36.6, BUNK_Y + 1.9, -2.0), ROLL_UP)
	# springs: by the bed's west corners on the floor (up to the mattress and the desk), and on the mattress (up to the upper bunk)
	_spring(6.0, -22.0, 0.0, 21.0); _spring(6.0, 10.0, 0.0, 21.0)
	solid(6.0, 0, -35.0, 14.0, BED_Y, -30.0, "wood"); art.book_pile(Vector3(6.0, 0, -35.0), Vector3(14.0, BED_Y, -30.0), 7, 11, [Vector3.BACK, Vector3.LEFT, Vector3.FORWARD]); _spring(9.0, -32.5, BED_Y, 32.0)   # a pile of books at the bed's corner, level with the mattress, with the spring for the upper bunk
	solid(58.0, 4.4, z1, x1, BED_Y, z1 + 3.4, "wood"); art.wood(Vector3(58.0, 4.4, z1), Vector3(x1, BED_Y, z1 + 3.4), RoomArt.HONEY, 0)   # a bedside shelf: the foot of the stairs
	# under the bed: socks, a slipper, lost balls. dark and close
	art.vol = true
	for s in [[18.0, -20.0, 7.0, 2.6, "e85d75"], [30.0, 4.0, 2.6, 8.0, "f2f2f2"], [44.0, -12.0, 8.0, 2.4, "5fbf8f"], [24.0, 18.0, 6.0, 2.4, "f2c14e"], [50.0, 14.0, 2.6, 7.0, "9b7fd1"], [38.0, -24.0, 2.4, 6.0, "f2f2f2"]]:
		if _skip("sock_%d_%d" % [int(s[0]), int(s[1])]): continue   # (the train's tunnel)
		solid(s[0], 0, s[1], s[0] + s[2], 1.7, s[1] + s[3], "bed"); art.sock(Vector3(s[0], 0, s[1]), Vector3(s[0] + s[2], 1.7, s[1] + s[3]), Color(s[4]))
	art.vol = false
	solid(34.0, 0, 16.0, 46.0, 1.2, 21.0, "bed"); solid(34.0, 1.2, 16.0, 40.0, 3.2, 21.0, "bed"); art.slipper(Vector3(34.0, 0, 16.0), Vector3(46.0, 1.2, 21.0), Vector3(40.0, 3.2, 21.0))   # a slipper
	for q in [[Vector3(22.0, 1.6, -4.0), 1.6, 1, "e63946"], [Vector3(52.0, 1.3, -22.0), 1.3, 2, "ffd166"], [Vector3(46.0, 2.0, 2.0), 2.0, 0, "f08a24"]]: _ball_solid(q[0], q[1]); art.toy_ball(q[0], q[1], q[2], Color(q[3]))
	# (1.67.0) the castle's tower at the upper bunk's head, a telescope by its stairs' top, fairy lights along its rails, and a
	# spiral slide from its south-east corner down to the floor (only its pole stands in the way yet)
	solid(52.6, BUNK_Y, -29.4, 59.4, BUNK_Y + 12.0, -24.2, "wood"); art.tower(Vector3(52.6, BUNK_Y, -29.4), Vector3(59.4, BUNK_Y + 12.0, -24.2))
	solid(14.3, BUNK_Y, 23.3, 15.7, BUNK_Y + 3.4, 24.7, "metal"); art.telescope(Vector3(15.0, BUNK_Y, 24.0), 2.6, Vector3(-1.0, 0.3, 0.55))
	var hooks: Array = []
	for i in 9: hooks.push_back(Vector3(lerpf(x0 + 1.2, x1 - 1.2, i / 8.0), BUNK_Y + 0.45, z1 + 0.35))
	art.lights(hooks); hooks = []
	for i in 9: hooks.push_back(Vector3(x0 - 0.35, BUNK_Y + 0.45, lerpf(z0 + 1.2, z1 - 1.2, i / 8.0)))
	art.lights(hooks)
	solid(60.6, 0, 46.4, 61.8, 23.9, 47.6, "wood"); art.slide()   # (the pole up to its brick cap)
## a pillow lying from lo to hi: where it stands in the way, and RoomArt's white pillow in a mesh of its own (the dent you
## press into it drawn in it: update)
const PILLOW_GIVE := 0.42        # (1.73.1, the owner: the ground sinks where you stand on a pillow: how much of its height gives under you)
func _pillow(lo: Vector3, hi: Vector3) -> void:
	var b := solid(lo.x, lo.y, lo.z, hi.x, hi.y, hi.z, "bed")
	var reg := art.region; art.region = "pillow%d" % pillows.size(); art.pillow(lo, hi); art.region = reg
	pillows.push_back({"b": b, "top": hi.y, "base": lo.y + (hi.y - lo.y) * 0.17, "D": (hi.y - lo.y) * PILLOW_GIVE, "depth": 0.0, "v": 0.0,
		"extra": 0.0, "at": Vector2((lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5), "mi": null, "mat": null, "on": false})
const BLANKET := Color("86b4e8")
## the blanket's rolled folds and the upper bunk's two bolsters: plain blue cloth (1.73.1, the owner: "the blue check, just paint it blue";
## they were the knitted blanket's light blues (86b4e8, a3c4e6), its stitches reading as a blue check)
const ROLL := Color("3f73c4")
const ROLL_UP := Color("4a82d6")

## west: the study desk. high ground with a long view over the bed
func _desk() -> void:
	var x0 := -62.0; var x1 := -22.0; var z0 := -28.0; var z1 := 20.0
	art.region = "desk"
	solid(x0, DESK_Y - 1.0, z0, x1, DESK_Y, z1, "wood")
	solid(x0, 0, z0, x0 + 18.0, DESK_Y - 1.0, z0 + 16.0, "wood")   # the drawer unit
	for p in [[x1 - 2.0, z0], [x1 - 2.0, z1 - 2.0], [x0, z1 - 2.0]]: solid(p[0], 0, p[1], p[0] + 2.0, DESK_Y - 1.0, p[1] + 2.0, "wood")
	art.desk(x0, x1, z0, z1, DESK_Y - 1.0, DESK_Y)
	art.wall_board(-16.0, -2.0, 16.0, 26.0); art.wall_drawing(5.0, 20.5, 6.0, 7.6)   # (1.81.0: on the wall over it, drawn only)
	# the pencil holder and its pencils: a round tower to shoot from behind
	_cyl_solid(Vector3(-50.0, DESK_Y + 4.0, 10.0), 3.4, 8.0)
	art.pencil_cup(Vector3(-50.0, DESK_Y, 10.0), 3.4, 8.0, [[-51.2, 9.0, "f4d35e", 0.12], [-49.0, 11.2, "e63946", -0.1], [-50.4, 11.4, "3d7dca", 0.05], [-48.8, 8.8, "5fbf8f", -0.14]], DESK_Y + 9.5)
	# the desk lamp (1.73.0, LampArt: the owner's terracotta architect lamp): a heavy base, and its lower arm, lying over to
	# the bookcase's top and resting on its front edge, is the climb to the bookshelf (its treads: you walk up its two bars)
	for b: AABB in LampArt.boxes(): solid(b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z, "metal")
	# (1.73.1, the owner's) and its upper arm: walk on and you go down the lower arm under it; jump where they fork and you land
	# on the web between its bars, and walk up it between its links to the shade
	for b: AABB in LampArt.deck(): solid(b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z, "metal")
	LampArt.place(G)
	# and at the arm's end on the bookshelf (1.6 m over it) three books stacked as steps, down to the shelf and back up
	art.region = "north"
	for b: Array in LampArt.landing():
		var lo: Vector3 = b[0]; var hi: Vector3 = b[1]; solid(lo.x, lo.y, lo.z, hi.x, hi.y, hi.z); art.book(lo, hi, b[2], b[3])
	art.region = "desk"
	# stacked school books: steps up from the floor to the desk on the south side, and cover on top
	book_stairs(-22.0, 0, z1 + 4.0, "-x", 19, 0.47, 0.95, 8.0, 21)   # along the desk's south edge, rising westward; step off north onto the desk
	solid(-46.0, DESK_Y, -8.0, -38.0, DESK_Y + 1.1, 0.0); solid(-45.4, DESK_Y + 1.1, -7.2, -38.8, DESK_Y + 2.1, -0.6); solid(-44.6, DESK_Y + 2.1, -6.4, -39.6, DESK_Y + 3.0, -1.4)
	art.book(Vector3(-46.0, DESK_Y, -8.0), Vector3(-38.0, DESK_Y + 1.1, 0.0), Color("2f5fa3"), Vector3.RIGHT); art.book(Vector3(-45.4, DESK_Y + 1.1, -7.2), Vector3(-38.8, DESK_Y + 2.1, -0.6), Color("c8372d"), Vector3.BACK)
	art.book(Vector3(-44.6, DESK_Y + 2.1, -6.4), Vector3(-39.6, DESK_Y + 3.0, -1.4), Color("e2b63a"), Vector3.RIGHT)
	solid(-30.0, DESK_Y, 6.0, -24.0, DESK_Y + 2.4, 16.0); solid(-60.0, DESK_Y, -4.0, -56.0, DESK_Y + 6.0, 6.0)   # a box of crayons, an eraser block
	art.crayons(Vector3(-30.0, DESK_Y, 6.0), Vector3(-24.0, DESK_Y + 2.4, 16.0)); art.eraser(Vector3(-60.0, DESK_Y, -4.0), Vector3(-56.0, DESK_Y + 6.0, 6.0))
	# the globe
	_cyl_solid(Vector3(-56.0, DESK_Y + 0.4, -20.0), 2.2, 0.8); _ball_solid(Vector3(-56.0, DESK_Y + 5.4, -20.0), 3.2)
	art.globe(Vector3(-56.0, DESK_Y, -20.0), 2.2, 0.8, Vector3(-56.0, DESK_Y + 5.4, -20.0), 3.2)
	art.notebook(Vector3(-42.0, DESK_Y, 4.0), Vector3(-32.0, DESK_Y + 0.15, 11.0), 0.12)   # (1.67.0: an open notebook, only drawn)

## the middle: a bridge of planks on pillars of building bricks from the desk to the bed, where the two sides meet head on
func _bridge() -> void:
	art.region = "bridge"
	for i in 8: solid(-22.0 + i * 2.0, DESK_Y - 0.8, -4.0, -20.0 + i * 2.0, DESK_Y, 4.0); art.plank(Vector3(-22.0 + i * 2.0, DESK_Y - 0.8, -4.0), Vector3(-20.0 + i * 2.0, DESK_Y, 4.0), i)   # the level deck, 16 m
	for i in 8:   # eight planks down to the mattress
		var lo := Vector3(-6.0 + i * 2.0, DESK_Y - 0.8 - (i + 1) * 0.375, -4.0); var hi := Vector3(-4.0 + i * 2.0, DESK_Y - (i + 1) * 0.375, 4.0)
		solid(lo.x, lo.y, lo.z, hi.x, hi.y, hi.z); art.plank(lo, hi, i + 8)
	for px in [-16.0, -6.0, 4.0]:   # towers of bricks under it
		var h := DESK_Y - 0.8 if px < -5.0 else BED_Y - 1.2
		var y := 0.0
		while y < h - 0.01: var top := minf(y + 1.6, h); solid(px - 1.6, y, -3.0, px + 1.6, top, 3.0); y = top
		art.pillar(px, 1.6, -3.0, 3.0, h, px > 0.0)
	for c in [[-18.0, -4.0], [-12.0, 3.0], [-4.0, -4.0], [2.0, 3.0]]:   # blocks to duck behind
		var cx: float = c[0]; var cz: float = c[1]
		var y0 := DESK_Y - (0.0 if cx < -6.0 else (cx + 6.0) / 2.0 * 0.375 + 0.375); var y1 := DESK_Y + 1.5 - (0.0 if cx < -6.0 else (cx + 6.0) / 2.0 * 0.375)
		solid(cx, y0, cz, cx + 2.0, y1, cz + 1.0); art.cover_block(Vector3(cx, y0, cz), Vector3(cx + 2.0, y1, cz + 1.0), RoomArt.BRICKS[int(absf(cx)) % 4])

## south: the carpet and the toy bins. open ground and the long way round
func _south() -> void:
	art.region = "south"; art.rug(RUG)   # (drawn only: rug, rug_ray)
	for b in [[-52.0, "2f6fd0"], [42.0, "d8342c"]]:   # two toy bins, one by each side's start
		solid(b[0], 0, 46.0, b[0] + 10.0, 7.0, 47.0); solid(b[0], 0, 57.0, b[0] + 10.0, 7.0, 58.0); solid(b[0], 0, 47.0, b[0] + 1.0, 7.0, 57.0); solid(b[0] + 9.0, 0, 47.0, b[0] + 10.0, 7.0, 57.0)
		solid(b[0] + 1.0, 0, 47.0, b[0] + 9.0, 4.4, 57.0, "bed")
		art.bin(b[0], 46.0, 58.0, 7.0, 1.0, Color(b[1]), 4.4)
	var cols := ["e63946", "f4d35e", "3d7dca", "5fbf8f", "f77f00", "9b7fd1"]
	var blocks := [[-24.0, 40.0, 4.0, 2.0, 2.0], [-18.0, 50.0, 2.0, 2.0, 4.0], [-8.0, 58.0, 4.0, 3.2, 2.0], [8.0, 40.0, 2.0, 2.0, 2.0], [14.0, 52.0, 6.0, 2.0, 2.0], [24.0, 44.0, 2.0, 4.0, 2.0], [-30.0, 60.0, 2.0, 2.0, 2.0], [30.0, 60.0, 4.0, 2.0, 2.0]]
	art.vol = true
	for i in blocks.size():
		var b: Array = blocks[i]
		if not _skip("block_%d_%d" % [int(b[0]), int(b[1])]): solid(b[0], 0, b[1], b[0] + b[2], b[3], b[1] + b[4]); art.block(Vector3(b[0], 0, b[1]), Vector3(b[0] + b[2], b[3], b[1] + b[4]), Color(cols[i % 6]))
	art.vol = false
	for q in [[Vector3(-12.0, 2.4, 44.0), 2.4, 0, "f08a24"], [Vector3(20.0, 1.5, 60.0), 1.5, 2, "5fbf8f"], [Vector3(-36.0, 1.2, 42.0), 1.2, 2, "9b7fd1"]]: _ball_solid(q[0], q[1]); art.toy_ball(q[0], q[1], q[2], Color(q[3]))
	_catapult(-14.0, 30.0, Vector3(-5.6, 34.0, -32.2))   # to the top of the bookshelf
	_catapult(52.0, 41.0, Vector3(-2.1, 36.75, -8.06))    # from the south-east corner up onto the upper bunk
	if not _skip("tacks_mid"): tacks.push_back({"x": -4.0, "z": 46.0, "r": 5.0})
	if not _skip("tacks_east"): tacks.push_back({"x": 30.0, "z": 43.0, "r": 3.5})
	art.vol = true
	for t in tacks:
		for i in 14:
			var a := i * 2.4; var rr: float = t.r * sqrt((i + 0.5) / 14.0); var p := Vector3(t.x + cos(a) * rr, 0.0, t.z + sin(a) * rr)
			art.tack(p + Vector3(0, ToyRoom.rug(p.x, p.z), 0), Color(["e63946", "f4d35e", "3d7dca"][i % 3]))
	art.vol = false

## the toy train: a loop of wooden track round the desk and the bunk bed (TRAIN), an engine and two flat wagons you can ride
func _train() -> void:
	var loop: Array = TRAIN if tm == null else tm.mode.train_loop(TRAIN)
	if _skip("train"): train = {"loop": loop, "t": 0.0, "speed": 0.0, "cars": []}; return   # (the escort: its own train on its own track)
	art.region = "train"; art.vol = true; art.track(loop); art.vol = false
	train = {"loop": loop, "t": 0.0, "speed": 9.0, "cars": []}
	for i in 3:
		var n := Node3D.new(); G.add_child(n)
		var m := MeshInstance3D.new(); m.mesh = RoomArt.car(i); n.add_child(m)
		train.cars.push_back({"n": n, "b": null, "off": i * 6.0, "pos": Vector3.ZERO, "engine": i == 0})

## north: the bookshelf and the wardrobe. the top of the room, hard to reach, a long way to see
func _north() -> void:
	art.region = "north"
	solid(-62.0, 0, -HALF, -6.0, SHELF_Y, -56.0, "wood"); art.bookcase(-62.0, -6.0, -HALF, -56.0, SHELF_Y, [4.0, 8.0, 12.0, 16.0])
	for b in [[-58.0, 3.2, 6.0], [-48.0, 2.4, 9.0], [-22.0, 3.6, 5.0], [-14.0, 2.0, 4.0]]:   # books lying on top: cover
		solid(b[0], SHELF_Y, -66.0, b[0] + b[2], SHELF_Y + b[1], -60.0); art.book_pile(Vector3(b[0], SHELF_Y, -66.0), Vector3(b[0] + b[2], SHELF_Y + b[1], -60.0), maxi(roundi(b[1] / 0.8), 2), int(absf(b[0])), [Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT])
	solid(6.0, 0, -HALF, 50.0, WARD_Y, -54.0, "wood"); art.wardrobe(6.0, 50.0, -HALF, -54.0, WARD_Y)
	solid(12.0, WARD_Y, -66.0, 22.0, WARD_Y + 3.0, -58.0); solid(34.0, WARD_Y, -64.0, 44.0, WARD_Y + 2.0, -58.0)   # a shoe box, a folded jumper
	art.shoe_box(Vector3(12.0, WARD_Y, -66.0), Vector3(22.0, WARD_Y + 3.0, -58.0)); art.jumper(Vector3(34.0, WARD_Y, -64.0), Vector3(44.0, WARD_Y + 2.0, -58.0), Color("8f6fc4"))
	# a ruler laid from the bookshelf to the wardrobe, and a few steps of books up to the wardrobe's top
	solid(-8.0, SHELF_Y - 0.4, -63.0, 6.0, SHELF_Y, -60.0, "wood"); art.ruler(Vector3(-8.0, SHELF_Y - 0.4, -63.0), Vector3(6.0, SHELF_Y, -60.0), Color("ffe066"))
	book_stairs(-3.0, SHELF_Y, -61.5, "+x", 9, (WARD_Y - SHELF_Y) / 9.0, 1.0, 3.0, 41)
	# the tape measure: its case on the upper bunk by the north rail, the tape pulled out across the room down to a block on the
	# wardrobe's top, hooked over it. a zipline: the upper bunk is the higher end now
	solid(40.8, BUNK_Y, -29.4, 43.6, BUNK_Y + 2.8, -27.2); art.tape_case(Vector3(40.8, BUNK_Y, -29.4), Vector3(43.6, BUNK_Y + 2.8, -27.2))
	solid(26.6, WARD_Y, -65.0, 29.4, WARD_Y + 2.2, -63.4); art.brick(Vector3(26.6, WARD_Y, -65.0), Vector3(29.4, WARD_Y + 2.2, -63.4), RoomArt.BLUE, 0.8, true)
	_zip(TAPE[0], TAPE[1]); art.tape(TAPE[0], TAPE[1])   # down onto the wardrobe
	var la := Vector3(-20.0, SHELF_Y + 1.8, -55.4); var lb := Vector3(-30.0, DESK_Y + 2.0, -6.0)
	_zip(la, lb); art.lace(la, lb, Color("f4f1ea"))   # a shoelace from the bookshelf down to the desk
	# (1.67.0, only drawn) a toy sniper on its bipod at the wardrobe's front edge, binoculars by it
	art.sniper(Vector3(47.0, WARD_Y, -55.2), Vector3(47.0, WARD_Y, -62.6)); art.binoculars(Vector3(23.5, WARD_Y, -57.0), 0.6)

# ---------- gimmicks ----------
func _spring(x: float, z: float, y: float, vy: float) -> void:
	art.spring(x, z, y)
	Phys.add_collider(x - 1.7, y, z - 1.7, x + 1.7, y + 0.45, z + 1.7, "metal")
	pads.push_back({"x": x, "z": z, "y": y + 0.45, "r": 1.9, "vy": vy})

## a catapult at (x, z), throwing along vel (1.72.0: the wooden toy catapult on four wheels of the owner's pictures, CatArt;
## what stands in the way is its frame at your feet, piece by piece (rails, wheels, the winch's drum, the dowel), each
## piece's box turned with it; you step in over the dowel across its front, between its rails, and it throws you. Its arm
## swings up and the winch draws it back: CatArt.animate)
func _catapult(x: float, z: float, vel: Vector3) -> void:
	var B := Transform3D(Basis(Vector3.UP, atan2(vel.x, vel.z)), Vector3(x, 0, z))
	for b: AABB in CatArt.boxes():
		var w := B * b; solid(w.position.x, w.position.y, w.position.z, w.end.x, w.end.y, w.end.z, "wood")
	CatArt.frame(art, B)
	var c := CatArt.rig(G, B); c.merge({"x": x, "z": z, "y": 0.45, "vel": vel}); catapults.push_back(c)
## standing between a catapult's rails, at its foot (not on the dowel or a rail): where it throws you from. (Before 1.72.0 you
## stood on its board, 0.45 m up, within c.r of its middle)
static func in_catapult(c: Dictionary, p: Vector3) -> bool:
	var l: Vector3 = (c.inv as Transform3D) * p
	return p.y < 0.55 and absf(l.x) < CatArt.RX.x and absf(l.z) < 1.6

func _zip(a: Vector3, b: Vector3) -> void:
	ziplines.push_back({"a": a, "b": b, "speed": 20.0})

func _loop_at(d: float) -> Array:   # a point d metres along the train's loop, and the heading there
	var loop: Array = train.loop; var n := loop.size(); var total := 0.0; var seg := []
	for i in n: var l: float = (loop[(i + 1) % n] - loop[i]).length(); seg.push_back(l); total += l
	d = fposmod(d, total)
	for i in n:
		if d <= seg[i]: var a: Vector3 = loop[i]; var b: Vector3 = loop[(i + 1) % n]; return [a.lerp(b, d / seg[i]), atan2(b.x - a.x, b.z - a.z)]
		d -= seg[i]
	return [loop[0], 0.0]

## how far a place on the floor is from the middle of the train's track (INF where no train runs: the escort's is its own)
func track_d(x: float, z: float) -> float:
	if train.is_empty() or (train.cars as Array).is_empty(): return INF
	var loop: Array = train.loop; var n := loop.size(); var p := Vector2(x, z); var d := INF
	for i in n:
		var a: Vector3 = loop[i]; var b: Vector3 = loop[(i + 1) % n]
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))))
	return d

## a pillow this frame: given under you while you stand on it (a spring a little under its damping: it gives, a touch past,
## and settles), the harder you landed the deeper and faster at first, with a soft whump as you land on it; filling out
## again slowly once you are off it, no faster than a toy on it keeps its feet, and never up past yours over it
const GIVE_MOST := 1.35          # (at most, landing hard: this much of how far it gives under you standing)
func _give(pw: Dictionary, dt: float, p: Player) -> void:
	var b: Phys.Box = pw.b; var R := Player.R
	var over := p.pos.x + R > b.minx and p.pos.x - R < b.maxx and p.pos.z + R > b.minz and p.pos.z - R < b.maxz and p.pos.y >= b.miny
	var on := over and p.grounded and absf(p.pos.y - b.maxy) < 0.12
	var d0: float = pw.depth; var v: float = pw.v; var D: float = pw.D
	if on:
		if not pw.on:   # (landed on it: how fast you came down, the frame before)
			var fall := maxf(-_vy, 0.0)
			v = maxf(v, fall * 0.3); pw.extra = clampf((fall - 4.0) * 0.06, 0.0, 0.3) * D
			Snd.toy("toy_pillow" if _prng.randi() % 2 == 0 else "toy_pillow__1", clampf(0.5 + fall * 0.04, 0.5, 1.0), null, _prng.randf_range(0.94, 1.06))
		pw.at = Vector2(p.pos.x, p.pos.z)
		v += (130.0 * (D + float(pw.extra) - d0) - 14.1 * v) * dt
	else:
		v += (-12.0 * d0 - 7.0 * v) * dt
	pw.extra = float(pw.extra) * exp(-dt * 5.0)
	var free := d0 + v * dt; var d := clampf(free, 0.0, D * GIVE_MOST)
	if not on:
		d = maxf(d, d0 - 0.05)
		if over: d = maxf(d, float(pw.top) - p.pos.y)
		d = minf(d, D * GIVE_MOST)
	if d != free: v = (d - d0) / maxf(dt, 0.0001)
	pw.depth = d; pw.v = v; pw.on = on; b.maxy = float(pw.top) - d
	if on: p.pos.y -= d - d0
	if pw.mat != null: (pw.mat as ShaderMaterial).set_shader_parameter("sink", d); (pw.mat as ShaderMaterial).set_shader_parameter("at", pw.at)

## what the room does each frame: the train runs, springs and catapults throw you, the tape measure carries you, tacks hurt
func update(dt: float, p: Player) -> void:
	for c in catapults: CatArt.animate(c, dt)   # (a throw's arm swinging, the winch drawing it back: 1.72.0)
	# the train: each car is a moving platform; standing on one, you go with it
	if not train_hold: train.t += dt * train.speed
	for c in train.cars:
		var at: Array = _loop_at(train.t - c.off); var np: Vector3 = at[0]; var old: Vector3 = c.pos
		var top := 0.45 if not c.engine else 3.4; var hx := 1.4 if absf(sin(at[1])) < 0.5 else 2.5; var hz := 2.5 if absf(sin(at[1])) < 0.5 else 1.4
		var on: bool = c.b != null and absf(p.pos.x - old.x) < hx + Player.R and absf(p.pos.z - old.z) < hz + Player.R and absf(p.pos.y - top) < 0.12 and p.grounded
		if c.b != null: Phys.remove_collider(c.b)
		c.b = Phys.add_collider(np.x - hx, 0, np.z - hz, np.x + hx, top, np.z + hz, "metal"); c.b.step = true   # (the flow field ignores it)
		if on and old != Vector3.ZERO: p.pos += np - old
		elif Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, Player.R, Player.HEIGHT) == c.b:   # it runs into you: you are pushed along and it stings
			p.pos = Phys.move_xz(p.pos, (np.x - old.x) * 1.5, (np.z - old.z) * 1.5, Player.R, Player.HEIGHT, 0.0)[0]
			if Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, Player.R, Player.HEIGHT) == c.b: p.pos.y = top + 0.01
		c.pos = np; (c.n as Node3D).position = np; (c.n as Node3D).rotation.y = at[1]
	# (1.73.1) the pillows: stand on one and it gives under you, a soft bowl pressed into it round your feet and you going
	# down with it (carried, as on the train: still on your feet); step off and it fills out again
	for pw: Dictionary in pillows: _give(pw, dt, p)
	_vy = p.vel.y
	# the tape measure: touch its top end and you slide down it
	if riding != null:
		var L: Dictionary = riding.line; var len_: float = (L.b - L.a).length(); riding.t += L.speed * dt / len_
		var q: Vector3 = (L.a as Vector3).lerp(L.b, minf(riding.t, 1.0)); p.pos = q - Vector3(0, 1.9, 0); p.vel = Vector3.ZERO; p.grounded = false
		if riding.t >= 1.0: p.vel = (L.b - L.a).normalized() * 6.0; riding = null
		return
	for L in ziplines:
		if Vector3(p.pos.x, p.pos.y + 1.0, p.pos.z).distance_to(L.a) < 2.2 and p.since_zip > 1.0: riding = {"line": L, "t": 0.0}; p.since_zip = 0.0; return
	p.since_zip += dt
	if p.grounded:
		for s in pads:
			if absf(p.pos.y - s.y) < 0.2 and Vector2(p.pos.x - s.x, p.pos.z - s.z).length() < s.r: p.vel.y = s.vy; p.grounded = false; Snd.play("pump")
		for c in catapults:
			if in_catapult(c, p.pos):   # thrown from its middle, as high as its board was (1.72.0: clear of its frame all the way out)
				var l: Vector3 = (c.inv as Transform3D) * p.pos
				p.pos = (c.B as Transform3D) * Vector3(0.0, maxf(l.y, float(c.y)), clampf(l.z, -0.9, 1.2)); p.launch(c.vel); Snd.play("swing"); CatArt.fire(c)
	# a softer, springier jump on a mattress
	p.jump_mul = 1.0
	for b in beds:
		if absf(p.pos.y - b[4]) < 0.3 and p.pos.x > b[0] and p.pos.x < b[2] and p.pos.z > b[1] and p.pos.z < b[3]: p.jump_mul = 1.18
	# (1.73.1) and where the lamp's arms fork: a jump from there lands you on the upper arm's web (walk on: down the lower arm)
	if p.grounded and LampArt.at_fork(p.pos): p.jump_mul = LampArt.SPRING
	# thumbtacks: they slow you and prick
	p.slow_mul = 1.0; _tack_t -= dt
	for t in tacks:
		if p.pos.y < 0.3 and Vector2(p.pos.x - t.x, p.pos.z - t.z).length() < t.r:
			p.slow_mul = 0.55
			if _tack_t <= 0.0: _tack_t = 0.5; p.hurt(20.0, Vector3(t.x, 0, t.z), "fire")
