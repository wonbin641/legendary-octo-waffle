class_name ToyKitchen
extends RefCounted
## Stage 5-1's place, the kitchen (1.87.0, B-80: the owner's guide, "야르 07 — 장난감 세계 신규 맵(주방 1단계) 제작 지시서",
## and "이대로 스테이지5-1 만들어. 최고화질 3d 모델링과 최고화질 그래픽으로."): a whole kitchen at a toy's size, made the
## room's way (ToyRoom): what stands in the way, the gimmicks, the robot vacuum and the crates here, every piece drawn by
## KitchenArt where it stands. Five parts, as the guide lays them out:
##  north: the counter along the wall with the gas hob (its burners hurt: tacks, up on the counter), the oven under it, a
##    shelf along the wall over it with the hood between its halves, the wall cabinets, cookbooks up to the shelf's east end;
##  west: the fridge with magnet steps up three of its sides (the floor, a child's step stool at 9.5, the counter's end by the
##    wall at 15, its top at 23), on it the cereal box and, stacked behind it from its east side, a variety pack's little boxes
##    as steps up onto its top at 32 (1.97.0, the owner's), the counter with the microwave, a spatula from the fridge's top to
##    the shelf;
##  the middle: the island, its butcher's block top at 15 on four legs, open underneath (dark: the march's hiding place, as
##    under the bunk bed), two sponges on it (a springier jump), a board and a baking sheet out to the counters either side;
##  east: the sink's counter, the sink full of dish water (SinkWater, 1.97.0: whoever falls in splashes), plates stacked in it
##    as steps out of it, a toy car track up to the counter's end;
##  south: the tiled floor, the dining table and its chairs, the bowl of cereal on it to climb by its sugar cubes (1.97.0: it
##    crunches underfoot), the toaster on the table that throws you onto the island, and the robot vacuum going round (the
##    room's train: a platform that moves, and runs into you).
## Where these differ from the guide's numbers, so that you land where you mean to: the west twine ends at z -53 (-52, the
## counter's very edge); the east one starts at (24, 25, -59), over the shelf's front (from -56 it hung 2 m out over the
## counter, out of reach), and ends at x 52 (50: the counter's edge).

const HALF := 70.0
const WALL_H := 46.0
const FLOOR_Y := 0.0
const CHAIR_Y := 5.5
const TABLE_Y := 9.5
const COUNTER_Y := 15.0
const UPPER_Y := 23.0
## the tactical map's names, where they are
const NAMES := [["가스레인지", 0.0, -58.0], ["냉장고", -52.0, -10.0], ["아일랜드", 0.0, -1.0], ["싱크대", 52.0, -10.0], ["식탁", 0.0, 44.0]]
## the robot vacuum's round (the room's TRAIN: its corners in the order it goes, each leg along x or z)
const TRAIN := [Vector3(-34, 0, 26), Vector3(34, 0, 26), Vector3(34, 0, 62), Vector3(-34, 0, 62)]
## the two twines you slide down: from the fridge's top to the stove's counter, from the shelf to the sink's counter
const ZIP_WEST := [Vector3(-48, UPPER_Y + 2.0, -18), Vector3(-16, COUNTER_Y + 2.0, -53)]
const ZIP_EAST := [Vector3(24, UPPER_Y + 2.0, -59), Vector3(52, COUNTER_Y + 2.0, -16)]

# ---------- where the kitchen's pieces stand (KitchenArt draws them there) ----------
const FRONT_N := -52.0                # the north counter's front (its stone top's edge)
const FRONT_W := -48.0                # the west counter's
const FRONT_E := 50.0                 # the east counter's
const DOOR_IN := 0.5                  # the cabinets' doors this far in under a counter's top
const KICK := Vector2(1.2, 1.3)       # the toe kick under them: its height, how far in
const TOP_T := 1.0                    # the counters' stone tops: this thick (14 to 15)
const FRIDGE := [-64.0, -36.0, -44.0, -14.0]   # [minx, minz, maxx, maxz], up to UPPER_Y
const STOOL := [-44.0, -41.0, -38.0, -34.0]    # the step stool in the fridge's corner, its top at TABLE_Y
const ISLAND := [-22.0, -16.0, 22.0, 14.0]     # its top ISLAND_SLAB..15; a leg 2 m square under each corner
const ISLAND_SLAB := 13.8
const TABLE := [-16.0, 30.0, 16.0, 46.0]       # its top TABLE_SLAB..9.5
const TABLE_SLAB := 8.7
const SINK := [55.0, -34.0, 66.0, -18.0]       # the sink's bowl, down to SINK_Y
const SINK_Y := 12.0
const STOVE := [-10.0, 10.0]                   # the hob's x on the north counter
const WIN := [-36.0, -16.0, 20.0, 38.0]        # the window in the east wall over the sink: z from, z to, y from, y to
const DOOR := [-8.0, 8.0, 30.0]                # the door in the south wall: x from, to, its head (drawn: shut)
const SHELF := [-46.0, 46.0, -58.0, 22.0]      # the shelf along the north wall: x from, to, its front (z), its underside (its top UPPER_Y)
const HOOD := [-13.0, 13.0, -62.0, 31.0]       # the hood: x from, to, its front (z: its ledge on out to the shelf's), its top (the chimney on up)
const UPPER := [30.0, 40.0, -62.0]             # the wall cabinets: underside, top, their front along the north wall (z)
const UPPER_W := -62.0                         # ...along the west wall (x)
const BURNERS := [Vector2(-5, -64), Vector2(5, -64), Vector2(-5, -58), Vector2(5, -58)]
const BURNER_R := 2.2
const SPONGES := [[-14.0, 2.0, -8.0, 6.0, 16.2], [8.0, -10.0, 14.0, -6.0, 16.2]]   # [minx, minz, maxx, maxz, top]: beds
const TOASTER := [-2.4, 34.6, 2.4, 37.4, 12.5]   # [minx, minz, maxx, maxz, top]
const TOAST_VEL := Vector3(0.0, 22.04, -16.8)    # its throw: up over the table's end, down on the island's top at (0, 15, -1), 2.2 s on
const TOAST_WAIT := 0.6                          # standing on it this long (its lever down), it pops
const CAT_AT := Vector3(-8.0, 0.0, -30.0)        # the catapult north of the island, throwing north onto the stove's counter
const CAT_VEL := Vector3(0.0, 26.3, -12.5)       # (2 s up and over the counter's front at 17.9, down at (-8, 15, -56), 3.6 m short of a burner)
const VAC_R := 3.0                               # the robot vacuum: its radius as drawn
const VAC_TOP := 0.9                             # ...its top, where you ride
const VAC_HALF := 2.4                            # ...what stands in the way: a square this far out from its middle
const VAC_SPEED := 5.0
const DOCK := [-42.0, 66.0, -34.0, 70.0, 3.0]    # its charging dock by the south wall [minx, minz, maxx, maxz, top]
const TRACK := [44.0, 50.0, -46.0, -11.0]        # the toy car track: x from, to (the east counter's front: its middle between), z at its foot, at its top end
const TRACK_W := 2.3                             # ...its strip this far either side of its middle (its rails on its edges)
const TRACK_FOOT := 0.21                         # ...its top this far over the line its steps climb (through their middles)
const BRICK_H := 0.6                             # the building bricks under it: a course this high
const CROCK_FULL := 0.45                         # the crock on the north counter: full to this far under its rim (where you stand on it)
## (1.97.0, C-5: the owner's "5-1 씨리얼위에 올라갈수 있게하기") the cereal box on the fridge, and the way up onto it: a variety
## pack's little boxes stacked behind it along the fridge's edge, their tops as steps from the twine's side west, the last
## level with its top (9 m up; till then nothing went higher than a jump there)
const CEREAL := [-62.0, -34.0, -55.0, -30.5, 32.0]   # [minx, minz, maxx, maxz, top]
const MINI := [-50.6, -35.95, 18, 0.6]           # the little boxes: x their foot is at, z of their outer side (the fridge's edge), how many steps, each this deep
## ...and the cereal bowl on the dining table: a heap of cereal to stand on, sugar cubes stacked beside it as steps up (its
## rim was 1.4 over the table, 5 cm more than you can jump)
const BOWL := Vector3(8.0, TABLE_Y, 41.0)
const BOWL_R := 2.2                              # ...its rim's radius,
const BOWL_H := 1.4                              # ...its height,
const BOWL_HEAP := 0.22                          # ...the heap's middle this much over the rim
const SUGAR := [4.78, 40.2, 0.53, 3, 2]         # the sugar cubes: x their foot is at, z from, a cube's width, how many abreast, how many steps (a cube high each)

## the courses of bricks under the track, as they stand in the way and are drawn: [y from, y to, z from (where the track's
## underside comes down to its top), x to (against the counter: its toe kick, its doors, under its top its stone's edge)],
## each on to the track's top end
static func track_bricks() -> Array:
	var z0: float = TRACK[2]; var z1: float = TRACK[3]; var slope := COUNTER_Y / (z1 - z0); var out := []
	for cc in int(COUNTER_Y / BRICK_H):
		var y1 := (cc + 1) * BRICK_H; var zs := z0 + (y1 - (TRACK_FOOT - 0.12)) / slope
		if zs >= z1 - 0.3: break
		var xe: float = TRACK[1] + (KICK.y if y1 <= KICK.x + 0.001 else (DOOR_IN if y1 <= COUNTER_Y - TOP_T else 0.0))
		out.push_back([cc * BRICK_H, y1, zs, xe])
	return out

## under the island's top, in its dark: the march's quiet verse there (ToyRoom.hiding), as under the bunk bed
static func under_island(p: Vector3) -> bool:
	return p.x > ISLAND[0] and p.x < ISLAND[2] and p.z > ISLAND[1] and p.z < ISLAND[3] and p.y < ISLAND_SLAB - 0.8

## the paper map's plan (ToyHud.plan_image): [what, minx, minz, maxx, maxz, colour], each hatched in crayon over the last
const PLAN := [
	["counter", -70.0, -70.0, 70.0, -52.0, "c3c9cf"], ["counter", -70.0, -14.0, -48.0, 24.0, "c3c9cf"], ["counter", 50.0, -52.0, 70.0, 24.0, "c3c9cf"],
	["counter", -70.0, -52.0, -62.0, -14.0, "c3c9cf"], ["stove", -10.0, -70.0, 10.0, -52.0, "3a3f47"], ["sink", 55.0, -34.0, 66.0, -18.0, "7fb2d6"],
	["fridge", -64.0, -36.0, -44.0, -14.0, "8fcfb8"], ["magnets", -44.0, -41.0, -38.0, -12.0, "f4d35e"], ["magnets", -62.0, -41.0, -44.0, -36.0, "f4d35e"],
	["island", -22.0, -16.0, 22.0, 14.0, "d9a066"], ["board", -48.0, 1.0, -22.0, 7.0, "e2b47a"], ["sheet", 22.0, -5.0, 50.0, 1.0, "aab2ba"],
	["track", 44.0, -46.0, 50.0, -11.0, "ff8a1f"], ["table", -16.0, 30.0, 16.0, 46.0, "e63946"], ["cloth", -27.0, 30.0, -16.0, 40.0, "e63946"],
	["chair", 17.0, 35.0, 23.0, 41.0, "b07a43"], ["chair", -10.0, 47.0, -4.0, 52.0, "b07a43"], ["chair", 4.0, 47.0, 10.0, 52.0, "b07a43"],
	["dock", -42.0, 66.0, -34.0, 70.0, "3a3f47"],
]

var world: World
var G: Node3D
var parts: Array = []            # a team mode's boxes to merge into one mesh: [sx, sy, sz, x, y, z, colour]
var pads: Array = []             # springs: {x, z, y, r, vy} (none here)
var catapults: Array = []        # {x, z, y, vel, and CatArt.rig's}
var ziplines: Array = []         # {a, b, speed}
var tacks: Array = []            # the hob's burners: {x, z, r, y} (up on the counter: you are on one at its height, not on the floor)
var beds: Array = []             # the sponges: [minx, minz, maxx, maxz, y]
var pillows: Array = []          # (ToyRoom's pillows: none here)
var train: Dictionary = {}       # the robot vacuum, as the room's train: {loop, t, speed, cars: [{n, b, off, pos, engine, yaw, brush, led}]}
var riding = null                # the twine you are sliding down: {line, t}
var tm = null                    # the team mode played here (ToyMatch), or null for the sweep (1.87.0: the sweep alone)
var train_hold := false          # (a team mode's: the vacuum keeps still)
var art: KitchenArt
var toaster := {}                # {t: how long you have stood on it, armed, down: its lever's way down 0..1, pop: the toast's 1..0, lever, toast}
var flames: Array = []           # the burners' flames, flickering (MeshInstance3D)
var water: SinkWater             # the sink's dish water (1.97.0)
const HOPS := 14                 # the loose rings of cereal: each [its mesh, how fast it goes, the axis it turns about, how fast it turns, how long it has been up (under 0: not), how long it lies on the table yet]
var hops: Array = []
var _hop_i := 0
var _aloft := 0.0                # (how fast you were falling: the cereal crunches as you land on it)
var _tack_t := 0.0
var _time := 0.0
var _hum_t := 0.0

func _skip(what: String) -> bool: return tm != null and tm.mode.skips(what)

# ---------- building helpers (as ToyRoom's) ----------
func box(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, color: String, kind := "concrete", solid := true) -> Phys.Box:
	parts.push_back([x1 - x0, y1 - y0, z1 - z0, (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, color])
	return Phys.add_collider(x0, y0, z0, x1, y1, z1, kind) if solid else null
func solid(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, kind := "concrete") -> Phys.Box:
	return Phys.add_collider(x0, y0, z0, x1, y1, z1, kind)
## a round thing's collider, as ToyRoom's cyl() makes it: its foot at 'at', r round, h high
func _round(at: Vector3, r: float, h: float, kind := "concrete") -> void: Phys.add_collider(at.x - r * 0.9, at.y, at.z - r * 0.9, at.x + r * 0.9, at.y + h, at.z + r * 0.9, kind)
## steps climbing along x or z (as ToyRoom._steps): n steps of 'rise', each 'run' deep and 'width' wide, from (x, y, z)
func _steps(x: float, y: float, z: float, dir: String, n: int, rise: float, run: float, width: float) -> void:
	for i in n:
		var top := y + (i + 1) * rise
		match dir:
			"+x": solid(x + i * run, y, z - width / 2, x + (i + 1) * run, top, z + width / 2)
			"-x": solid(x - (i + 1) * run, y, z - width / 2, x - i * run, top, z + width / 2)
			"+z": solid(x - width / 2, y, z + i * run, x + width / 2, top, z + (i + 1) * run)
			"-z": solid(x - width / 2, y, z - (i + 1) * run, x + width / 2, top, z - i * run)

## a counter from (x0, z0) to (x1, z1), the edges of its stone top, its front toward the room ("+z", "+x" or "-x"): the top
## (TOP_T thick), the cabinets under it DOOR_IN in, the toe kick KICK in, each standing in the way where it is drawn. Its doors
## drawn from f0 to f1 along its front (where nothing stands against it); 'ends': its ends seen ("-z", "+z", "-x", "+x").
## front "": a block with no front to be seen (against the wall and the others): its top drawn. 'special': [from, to, kind]
## along its front (places in the room), drawn other than as doors: "oven" (the hob draws it), "dishwasher". 'tuck': its end
## ("-z", ...) against the front of the counter it meets in an inside corner: its cabinets on DOOR_IN under that one's top and
## its toe kick KICK.y, to meet that one's (no slot between them)
func _counter(x0: float, z0: float, x1: float, z1: float, front: String, f0 := -INF, f1 := INF, ends: Array = [], special: Array = [], tuck := "") -> void:
	if front == "":
		solid(x0, 0.0, z0, x1, COUNTER_Y, z1); art.counter(x0, z0, x1, z1, front, f0, f1, ends); return
	solid(x0, COUNTER_Y - TOP_T, z0, x1, COUNTER_Y, z1)
	var b := [x0, z0, x1, z1]; var k := [x0, z0, x1, z1]
	match front:
		"+z": b[3] = z1 - DOOR_IN; k[3] = z1 - KICK.y
		"+x": b[2] = x1 - DOOR_IN; k[2] = x1 - KICK.y
		"-x": b[0] = x0 + DOOR_IN; k[0] = x0 + KICK.y
	match tuck:
		"-z": b[1] -= DOOR_IN; k[1] -= KICK.y
		"+z": b[3] += DOOR_IN; k[3] += KICK.y
		"-x": b[0] -= DOOR_IN; k[0] -= KICK.y
		"+x": b[2] += DOOR_IN; k[2] += KICK.y
	solid(b[0], KICK.x, b[1], b[2], COUNTER_Y - TOP_T, b[3]); solid(k[0], 0.0, k[1], k[2], KICK.x, k[3])
	art.counter(x0, z0, x1, z1, front, f0, f1, ends, special, tuck)

# ---------- the kitchen ----------
func build(w: World, group: Node3D) -> void:
	world = w; G = group; ToyRoom.rug_on = false; RoomArt.use("kitchen"); art = KitchenArt.new(); pillows.clear(); flames.clear()
	Phys.set_world_size(HALF); Phys.set_nav(150, 1.0)
	# the tiled floor, the walls (tiles over the counters, the window, the door), the ceiling (KitchenArt); the walls and the
	# skirting stand in the way, as the room's
	art.kitchen_shell()
	for wl in [[-HALF - 1.0, -HALF, -HALF, HALF], [HALF, -HALF, HALF + 1.0, HALF], [-HALF, -HALF - 1.0, HALF, -HALF], [-HALF, HALF, HALF, HALF + 1.0]]:
		solid(wl[0], 0, wl[1], wl[2], WALL_H, wl[3])
		var sk := [wl[0] - (0.0 if wl[2] - wl[0] > 5 else 0.3), 0.0, wl[1] - (0.3 if wl[2] - wl[0] > 5 else 0.0), wl[2] + (0.0 if wl[2] - wl[0] > 5 else 0.3), 2.2, wl[3] + (0.3 if wl[2] - wl[0] > 5 else 0.0)]
		Phys.add_trim(sk[0], sk[1], sk[2], sk[3], sk[4], sk[5])
	_north(); _west(); _island(); _east(); _south(); _train(); _gimmicks()
	if tm != null: tm.mode.build_room(self); tm.build_graph()   # (a team mode's own things, then the ways its toys walk)
	art.flush(G)
	if not parts.is_empty():   # (a team mode's boxy things in one mesh: the guide's one vertex-coloured material)
		var mi := MeshInstance3D.new(); mi.mesh = Gfx.merge_boxes(parts, true); var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.roughness = 0.72; mi.material_override = mat; G.add_child(mi)
	_crates()
	Phys.index_colliders(); Phys.build_nav()
	world.start = {"x": 0.0, "z": 58.0, "yaw": 0.0} if tm == null else tm.mode.start(); world.spawns.clear()

## north: the long counter under the wall, the gas hob in its middle and the oven under it, the shelf over it, the hood, the
## wall cabinets, what stands on the counter under the shelf, and the cookbooks up to the shelf's east end
func _north() -> void:
	art.region = "north"
	_counter(-HALF, -HALF, HALF, FRONT_N, "+z", -62.0, FRONT_E, [], [[STOVE[0], STOVE[1], "oven"]])   # (its front behind the counter's return at the west end and the east counter's end)
	art.hob(STOVE[0], STOVE[1], -HALF, FRONT_N, BURNERS, BURNER_R)
	for b: Vector2 in BURNERS: tacks.push_back({"x": b.x, "z": b.y, "r": BURNER_R, "y": COUNTER_Y})
	# the shelf in two halves, the hood's steel ledge between them (all one walk at 23 along the wall), the hood and its chimney
	solid(SHELF[0], SHELF[3], -HALF, HOOD[0], UPPER_Y, SHELF[2], "wood"); solid(HOOD[1], SHELF[3], -HALF, SHELF[1], UPPER_Y, SHELF[2], "wood")
	solid(HOOD[0], SHELF[3], HOOD[2], HOOD[1], UPPER_Y, SHELF[2], "metal")
	# the hood: its band, then its canopy narrowing up to the chimney in tiers as it is drawn (KitchenArt.hood: from the band's
	# top at UPPER_Y + 1.4 to (±5, HOOD[3], -64)), the chimney on up
	var hb := UPPER_Y + 1.4
	solid(HOOD[0], UPPER_Y, -HALF, HOOD[1], hb, HOOD[2], "metal")
	for i in 12:
		var t0 := i / 12.0; var hx := lerpf(HOOD[1], 5.0, t0); var fz := lerpf(HOOD[2], -64.0, t0)
		solid(-hx, lerpf(hb, HOOD[3], t0), -HALF, hx, lerpf(hb, HOOD[3], (i + 1) / 12.0), fz, "metal")
	solid(-5.0, HOOD[3], -HALF, 5.0, WALL_H, -64.0, "metal")
	art.shelf(SHELF[0], HOOD[0], -HALF, SHELF[2], SHELF[3], UPPER_Y); art.shelf(HOOD[1], SHELF[1], -HALF, SHELF[2], SHELF[3], UPPER_Y)
	art.hood(HOOD[0], HOOD[1], -HALF, HOOD[2], SHELF[2], SHELF[3], UPPER_Y, HOOD[3])
	# the wall cabinets either side of the hood
	solid(-HALF, UPPER[0], -HALF, -14.0, UPPER[1], UPPER[2], "wood"); solid(14.0, UPPER[0], -HALF, HALF, UPPER[1], UPPER[2], "wood")
	art.wall_cabinets(-HALF, -HALF, -14.0, UPPER[2], "+z", ["+x"]); art.wall_cabinets(14.0, -HALF, HALF, UPPER[2], "+z", ["-x"])
	# on the counter under the shelf (none taller than the shelf's underside): the stand mixer, the kettle, the utensils in their
	# crock, the knife block, the cookie jar; a strip along the counter's front kept clear to walk
	var C := COUNTER_Y
	# (the mixer as it is drawn: its base, the column at its back, the head over the bowl, the bowl)
	solid(-33.8, C, -67.8, -26.2, C + 0.8, -60.3, "metal"); solid(-31.7, C + 0.8, -67.7, -28.3, C + 3.2, -64.9, "metal")
	solid(-31.75, C + 3.2, -67.8, -28.25, C + 6.5, -60.3, "metal"); _round(Vector3(-30.0, C + 0.8, -62.65), 2.45, 2.3, "metal")
	art.mixer(Vector3(-34.0, C, -68.0), Vector3(-26.0, C + 6.5, -60.0))
	_round(Vector3(-20.0, C, -64.0), 3.0, 5.2); art.kettle(Vector3(-20.0, C, -64.0), 3.0)
	_round(Vector3(22.0, C, -66.0), 2.2, 4.4 - CROCK_FULL); art.crock(Vector3(22.0, C, -66.0), 2.2, 4.4)
	solid(28.0, C, -68.0, 32.5, C + 4.6, -63.0, "wood"); art.knife_block(Vector3(28.0, C, -68.0), Vector3(32.5, C + 4.6, -63.0))
	_round(Vector3(40.0, C, -63.0), 2.4, 5.2); art.cookie_jar(Vector3(40.0, C, -63.0), 2.4, 5.2)
	# cookbooks piled up as steps from the counter's east end to the shelf's
	var rise := (UPPER_Y - C) / 19.0
	_steps(65.0, C, -64.0, "-x", 19, rise, 1.0, 8.0); art.book_stairs(65.0, 46.0, C, -68.0, -60.0, 19, rise, 1.0, Vector3.BACK, 173)
	# up on the shelf: jars at its back (cover), and the jar the east twine is tied to
	for j in [[-40.0, 1.3, 3.4, 0], [-34.0, 1.1, 2.8, 1], [-24.0, 1.4, 3.8, 2], [-18.0, 1.0, 2.6, 3], [32.0, 1.3, 3.2, 4], [38.0, 1.1, 3.0, 5], [43.0, 1.2, 3.6, 6], [23.0, 1.2, 3.0, 7]]:
		var at := Vector3(j[0], UPPER_Y, -67.5 if j[3] != 7 else -61.6)
		_round(at, j[1], j[2]); art.jar(at, j[1], j[2], j[3])

## west: the fridge, the magnet steps up three of its sides and the step stool in its corner, the counter's end by the wall,
## the counter with the microwave and the bread box, the wall cabinets over it, the spatula from the fridge to the shelf
func _west() -> void:
	art.region = "west"
	var F := FRIDGE
	solid(F[0], 0.0, F[1], F[2], UPPER_Y, F[3], "metal"); art.fridge(F[0], F[1], F[2], F[3], UPPER_Y)
	# up its east side, from the floor by the counter north to the stool: magnets stuck to it, each a step out from it (the
	# higher ones with room under them)
	var ra := TABLE_Y / 22.0
	for i in 22:
		var top := ra * (i + 1); var lo := Vector3(F[2], top - 0.9 if top - 0.9 > 1.0 else 0.0, -13.0 - i); var hi := Vector3(F[2] + 5.0, top, -12.0 - i)   # (down to the floor where there would be under a metre under it)
		solid(lo.x, lo.y, lo.z, hi.x, hi.y, hi.z, "plastic"); art.magnet(lo, hi, i, Vector3.RIGHT)
	# the step stool in the corner, its top level with the last magnet
	var S := STOOL
	solid(S[0], TABLE_Y - 0.6, S[1], S[2], TABLE_Y, S[3], "plastic")
	for c in [[S[0] + 0.3, S[1] + 0.3], [S[2] - 1.3, S[1] + 0.3], [S[0] + 0.3, S[3] - 1.3], [S[2] - 1.3, S[3] - 1.3]]: solid(c[0], 0.0, c[1], c[0] + 1.0, TABLE_Y - 0.6, c[1] + 1.0, "plastic")
	art.stool(S[0], S[1], S[2], S[3], TABLE_Y)
	# along its north side, west from the stool to the counter's end by the wall
	var rb := (COUNTER_Y - TABLE_Y) / 13.0; var run := 18.0 / 13.0
	for i in 13:
		var top := TABLE_Y + rb * (i + 1); var lo := Vector3(F[2] - run * (i + 1), top - 0.9, -41.0); var hi := Vector3(F[2] - run * i, top, F[1])
		solid(lo.x, lo.y, lo.z, hi.x, hi.y, hi.z, "plastic"); art.magnet(lo, hi, 22 + i, Vector3.FORWARD)
	# the counter's end by the wall (its front toward the stool's corner), and the cupboard between the fridge and the wall
	_counter(-HALF, FRONT_N, -62.0, F[1], "+x", -INF, INF, [], [], "-z")
	_counter(-HALF, F[1], F[0], F[3], "")
	# up its west side, on that cupboard, south to its top, and a last step level with it
	var rc := (UPPER_Y - COUNTER_Y) / 19.0; var rn := 20.0 / 19.0
	for i in 19:
		var top := COUNTER_Y + rc * (i + 1); var lo := Vector3(-HALF, COUNTER_Y, F[1] + rn * i); var hi := Vector3(F[0], top, F[1] + rn * (i + 1))
		solid(lo.x, lo.y, lo.z, hi.x, hi.y, hi.z, "plastic"); art.magnet(lo, hi, 35 + i, Vector3.LEFT)
	solid(-HALF, COUNTER_Y, -16.0, F[0], UPPER_Y, F[3], "plastic"); art.magnet(Vector3(-HALF, COUNTER_Y, -16.0), Vector3(F[0], UPPER_Y, F[3]), 54, Vector3.LEFT)
	# on its top: a cereal box (cover), the little boxes behind it up onto it (MINI), and the jar the west twine is tied to
	var Q := CEREAL; var n: int = MINI[2]; var rm := (float(Q[4]) - UPPER_Y) / n
	solid(Q[0], UPPER_Y, Q[1], Q[2], Q[4], Q[3], "paper"); art.cereal_box(Vector3(Q[0], UPPER_Y, Q[1]), Vector3(Q[2], Q[4], Q[3]))
	for i in n:
		var x1: float = float(MINI[0]) - float(MINI[3]) * i
		solid(float(Q[0]) if i == n - 1 else x1 - float(MINI[3]), UPPER_Y, MINI[1], x1, UPPER_Y + rm * (i + 1), Q[1], "paper")
	art.mini_boxes(MINI[0], Q[0], MINI[1], Q[1], UPPER_Y, rm, n, MINI[3], Q[2])
	_round(Vector3(-49.6, UPPER_Y, -16.4), 1.2, 3.0); art.jar(Vector3(-49.6, UPPER_Y, -16.4), 1.2, 3.0, 8)
	# the counter by the west wall, the wall cabinets over it and over the counter's end
	_counter(-HALF, F[3], FRONT_W, 24.0, "+x", -INF, INF, ["+z"])
	solid(-HALF, UPPER[0], UPPER[2], UPPER_W, UPPER[1], 24.0, "wood"); art.wall_cabinets(-HALF, UPPER[2], UPPER_W, 24.0, "+x", ["+z"])
	solid(-68.0, COUNTER_Y, 4.0, -56.0, UPPER_Y, 20.0, "metal"); art.microwave(Vector3(-68.0, COUNTER_Y, 4.0), Vector3(-56.0, UPPER_Y, 20.0))
	solid(-68.0, COUNTER_Y, -12.0, -60.0, COUNTER_Y + 4.0, -4.0, "wood"); art.bread_box(Vector3(-68.0, COUNTER_Y, -12.0), Vector3(-60.0, COUNTER_Y + 4.0, -4.0))
	# the spatula laid from the fridge's top to the shelf: a bridge
	# (lying on them as it is drawn: its blade, its neck narrowing to the handle, the handle)
	var U := UPPER_Y; var bz := -51.0
	solid(-47.0, U, -59.5, -43.0, U + 0.12, bz, "plastic"); solid(-46.4, U, bz, -43.6, U + 0.12, bz + 2.4, "plastic"); solid(-46.0, U, bz + 2.4, -44.0, U + 0.3, F[1] + 1.5, "wood")
	art.spatula(Vector3(-47.0, U - 0.4, -59.5), Vector3(-43.0, U, F[1] + 1.5))

## the middle: the island, open underneath; the sponges and the cutting board on it, the board and the baking sheet out to the
## counters either side (on stacked tins), the lamp hanging over it
func _island() -> void:
	art.region = "island"
	var I := ISLAND
	solid(I[0], ISLAND_SLAB, I[1], I[2], COUNTER_Y, I[3], "wood")
	for c in [[I[0] + 1.0, I[1] + 1.0], [I[2] - 1.0, I[1] + 1.0], [I[0] + 1.0, I[3] - 1.0], [I[2] - 1.0, I[3] - 1.0]]:   # (its legs as drawn: turned, a block under its top)
		_round(Vector3(c[0], 0.0, c[1]), 0.8, 10.7, "wood"); solid(c[0] - 1.0, 10.7, c[1] - 1.0, c[0] + 1.0, ISLAND_SLAB, c[1] + 1.0, "wood")
	art.island(I[0], I[1], I[2], I[3], ISLAND_SLAB, COUNTER_Y)
	for s: Array in SPONGES:
		solid(s[0], COUNTER_Y, s[1], s[2], s[4], s[3], "cloth"); beds.push_back(s); art.sponge(Vector3(s[0], COUNTER_Y, s[1]), Vector3(s[2], s[4], s[3]))
	solid(-5.0, COUNTER_Y, -12.0, 5.0, COUNTER_Y + 0.4, -4.0, "wood"); art.cutting_board(Vector3(-5.0, COUNTER_Y, -12.0), Vector3(5.0, COUNTER_Y + 0.4, -4.0))
	solid(1.4, COUNTER_Y + 0.4, -9.4, 4.2, COUNTER_Y + 2.8, -6.6); art.tomato(Vector3(2.8, COUNTER_Y + 0.4, -8.0), 1.5)
	# the serving board out to the west counter, the baking sheet out to the east one: walked across, each on a stack of tins
	solid(FRONT_W, COUNTER_Y - 0.6, 1.0, I[0], COUNTER_Y, 7.0, "wood"); art.board(Vector3(FRONT_W, COUNTER_Y - 0.6, 1.0), Vector3(I[0], COUNTER_Y, 7.0))
	solid(I[2], COUNTER_Y - 0.12, -4.75, FRONT_E, COUNTER_Y, 0.75, "metal"); art.sheet_pan(Vector3(I[2], COUNTER_Y - 0.6, -5.0), Vector3(FRONT_E, COUNTER_Y, 1.0))   # (its bottom, up: its rims hang under it)
	_round(Vector3(-35.0, 0.0, 4.0), 2.0, COUNTER_Y - 0.6, "metal"); art.tins(Vector3(-35.0, 0.0, 4.0), 2.0, COUNTER_Y - 0.6, 5, 0)
	_round(Vector3(36.0, 0.0, -2.0), 2.0, COUNTER_Y - 0.12, "metal"); art.tins(Vector3(36.0, 0.0, -2.0), 2.0, COUNTER_Y - 0.12, 5, 1)
	art.pendant(Vector3(0.0, WALL_H, -1.0), 34.0)

## east: the counter by the east wall round the sink's bowl, plates stacked in the bowl as steps out of it, the faucet, the dish
## rack, the washing-up liquid and the paper towels; a toy car track up to the counter's end from the floor
func _east() -> void:
	art.region = "east"
	var K := SINK
	_counter(FRONT_E, FRONT_N, K[0], 24.0, "-x", -INF, INF, ["+z"], [[4.0, 12.0, "dishwasher"]], "-z")   # (its front strip: the rest of it behind, round the bowl)
	solid(K[0], 0.0, FRONT_N - DOOR_IN, HALF, COUNTER_Y, K[1]); solid(K[0], 0.0, K[3], HALF, COUNTER_Y, 24.0); solid(K[2], 0.0, K[1], HALF, COUNTER_Y, K[3]); solid(K[0], 0.0, K[1], K[2], SINK_Y, K[3], "metal")
	art.east_top(FRONT_E, FRONT_N, HALF, 24.0, K)
	art.sink(K[0], K[1], K[2], K[3], SINK_Y, COUNTER_Y)
	water = SinkWater.new(); water.build(G, K, COUNTER_Y)   # (1.97.0: dish water in it, nothing in the way)
	# plates stacked as steps up out of the bowl to its south side, each smaller (a plate's round, its collider as a round's)
	var rp := (COUNTER_Y - SINK_Y) / 7.0
	for j in 7:
		var r := 3.6 - 0.35 * j; var cz := float(K[3]) - r * 0.9; var top := SINK_Y + rp * (j + 1)
		solid(60.5 - r * 0.9, SINK_Y + rp * j, cz - r * 0.9, 60.5 + r * 0.9, top, K[3], "plastic"); art.plate(Vector3(60.5, SINK_Y + rp * j, cz), r, top)
	# the faucet: its round foot and its column up to where it arches over the bowl (the arch: over your head, standing on the counter)
	_round(Vector3(68.0, COUNTER_Y, -26.0), 1.45, 0.3, "metal"); _round(Vector3(68.0, COUNTER_Y, -26.0), 0.52, 7.0, "metal")
	art.faucet(Vector3(68.0, COUNTER_Y, -26.0), Vector3(60.5, COUNTER_Y, -26.0))
	solid(56.0, COUNTER_Y, -12.0, 67.0, COUNTER_Y + 4.0, 0.0, "metal"); art.dish_rack(Vector3(56.0, COUNTER_Y, -12.0), Vector3(67.0, COUNTER_Y + 4.0, 0.0))
	_round(Vector3(63.0, COUNTER_Y, -42.0), 2.2, 9.0, "plastic"); art.detergent(Vector3(63.0, COUNTER_Y, -42.0), 2.2, 9.0)
	_round(Vector3(66.0, COUNTER_Y, 18.0), 2.5, 10.4, "paper"); _round(Vector3(66.0, COUNTER_Y + 10.4, 18.0), 0.6, 1.05, "wood")   # (up to the roll's top, its dowel's knob over it)
	art.paper_towels(Vector3(66.0, COUNTER_Y, 18.0), 2.5, 11.0)
	# the toy car track up from the floor to the counter's end, by its front: its strip as steps (as wide as it is drawn, the
	# bricks and their slope bricks under it in them), the courses of bricks beside it toward the counter as they are drawn
	# (only there: a course's front a hair before a step's would stop you on the step under it, Phys.move_xz stepping onto
	# the first thing it meets)
	var z0: float = TRACK[2]; var tw: float = (TRACK[0] + TRACK[1]) / 2.0; var rt := COUNTER_Y / 35.0
	for i in 35: solid(tw - TRACK_W, 0.0, z0 + i, tw + TRACK_W, rt * (i + 1), z0 + i + 1, "plastic")
	for b: Array in track_bricks(): solid(tw + TRACK_W, b[0], b[2], b[3], b[1], TRACK[3], "plastic")
	art.track_ramp(TRACK[0], TRACK[1], TRACK[2], TRACK[3], COUNTER_Y)
	# the wall cabinets over the counter south of the window
	solid(62.0, UPPER[0], -12.0, HALF, UPPER[1], 24.0, "wood"); art.wall_cabinets(62.0, -12.0, HALF, 24.0, "-x", ["-z", "+z"])

## south: the dining table with its cloth pulled down at one end as a slope up onto it, three chairs, the toaster and a pile of
## toast up to it, what is laid on the table, the robot vacuum's dock
func _south() -> void:
	art.region = "south"
	var T := TABLE
	solid(T[0], TABLE_SLAB, T[1], T[2], TABLE_Y, T[3], "wood")
	for c in [[T[0] + 1.6, T[1] + 1.6], [T[2] - 1.6, T[1] + 1.6], [T[0] + 1.6, T[3] - 1.6], [T[2] - 1.6, T[3] - 1.6]]:   # (its legs as drawn: turned, a block under its top)
		_round(Vector3(c[0], 0.0, c[1]), 0.68, 6.9, "wood"); solid(c[0] - 0.95, 6.9, c[1] - 0.95, c[0] + 0.95, TABLE_SLAB, c[1] + 0.95, "wood")
	art.table(T[0], T[1], T[2], T[3], TABLE_SLAB, TABLE_Y)
	_steps(-27.0, 0.0, 35.0, "+x", 22, TABLE_Y / 22.0, (T[0] - 0.3 + 27.0) / 22.0, 10.0); art.tablecloth(-27.0, T[0], TABLE_Y, 30.0, 40.0, T)   # (to where the cloth goes over the table's edge)
	_chair(17.0, 35.0, 23.0, 41.0, "+x"); _chair(-10.0, 47.0, -4.0, 52.0, "+z"); _chair(4.0, 47.0, 10.0, 52.0, "+z")
	var Q := TOASTER
	solid(Q[0], TABLE_Y, Q[1], Q[2], Q[4], Q[3], "metal"); art.toaster(Vector3(Q[0], TABLE_Y, Q[1]), Vector3(Q[2], Q[4], Q[3]))
	_steps(0.0, TABLE_Y, 41.4, "-z", 7, (float(Q[4]) - TABLE_Y) / 7.0, 4.0 / 7.0, 4.0); art.toast_steps(-2.0, 2.0, 41.4, float(Q[3]), TABLE_Y, float(Q[4]), 7)
	var Y := TABLE_Y
	_round(Vector3(-9.0, Y, 38.0), 2.0, 0.9); _round(Vector3(-9.0, Y + 0.9, 38.0), 3.0, 1.6); art.fruit_bowl(Vector3(-9.0, Y, 38.0), 3.0, 2.5)   # (the bowls in two tiers, as they flare)
	solid(8.5, Y, 32.5, 11.5, Y + 5.5, 35.5, "paper"); art.milk(Vector3(8.5, Y, 32.5), Vector3(11.5, Y + 6.0, 35.5))   # (to its gable's middle: its fin over it)
	# the cereal bowl (1.97.0: to stand on): its foot, its body up to its rim as a round (three boxes), the heap in its middle;
	# the sugar cubes by its west side, a step and two
	_round(BOWL, 1.5, 0.5)
	for q in [[0.95, 2.05], [2.05, 0.95], [1.56, 1.56]]: solid(BOWL.x - q[0], Y + 0.5, BOWL.z - q[1], BOWL.x + q[0], Y + BOWL_H, BOWL.z + q[1])
	for q in [[0.6, 1.15], [1.15, 0.6]]: solid(BOWL.x - q[0], Y + BOWL_H, BOWL.z - q[1], BOWL.x + q[0], Y + BOWL_H + BOWL_HEAP, BOWL.z + q[1])
	art.cereal_bowl(BOWL, BOWL_R, BOWL_H, BOWL_HEAP)
	for i in HOPS:
		var lm := MeshInstance3D.new(); lm.mesh = KitchenArt.loose_loop(i % 3); lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lm.visible = false; G.add_child(lm)
		hops.push_back([lm, Vector3.ZERO, Vector3.UP, 0.0, -1.0, 0.0])
	var sw: float = SUGAR[2]; var sn: int = SUGAR[4]; var sh := BOWL_H / (sn + 1)
	for i in sn: solid(float(SUGAR[0]) + sw * i, Y, SUGAR[1], float(SUGAR[0]) + sw * (i + 1), Y + sh * (i + 1), float(SUGAR[1]) + sw * int(SUGAR[3]))
	art.sugar_cubes(SUGAR[0], SUGAR[1], Y, sw, sh, int(SUGAR[3]), sn)
	_round(Vector3(-4.0, Y, 43.0), 0.6, 2.2); _round(Vector3(-2.5, Y, 43.0), 0.6, 2.2); art.shaker(Vector3(-4.0, Y, 43.0), true); art.shaker(Vector3(-2.5, Y, 43.0), false)
	var D := DOCK
	solid(D[0], 0.0, D[1], D[2], D[4], D[3], "plastic"); art.dock(Vector3(D[0], 0.0, D[1]), Vector3(D[2], D[4], D[3]))

## a chair: its four legs, its seat (CHAIR_Y), its back on the side 'back' looks away from the table ("+x", "+z")
func _chair(x0: float, z0: float, x1: float, z1: float, back: String) -> void:
	var s := CHAIR_Y - 0.6
	solid(x0, s, z0, x1, CHAIR_Y, z1, "wood")
	for c in [[x0 + 0.2, z0 + 0.2], [x1 - 1.0, z0 + 0.2], [x0 + 0.2, z1 - 1.0], [x1 - 1.0, z1 - 1.0]]: solid(c[0], 0.0, c[1], c[0] + 0.8, s, c[1] + 0.8, "wood")
	if back == "+x": solid(x1 - 0.9, CHAIR_Y, z0, x1, 14.0, z1, "wood")
	else: solid(x0, CHAIR_Y, z1 - 0.9, x1, 14.0, z1, "wood")
	art.chair(x0, z0, x1, z1, s, CHAIR_Y, 14.0, back)

## the robot vacuum going round the floor south of the island (the room's train: one car)
func _train() -> void:
	var loop: Array = TRAIN if tm == null else tm.mode.train_loop(TRAIN)
	if _skip("train"): train = {"loop": loop, "t": 0.0, "speed": 0.0, "cars": []}; return
	train = {"loop": loop, "t": 0.0, "speed": VAC_SPEED, "cars": []}
	var n := Node3D.new(); G.add_child(n)
	var body := MeshInstance3D.new(); body.mesh = KitchenArt.vacuum(); n.add_child(body)
	var brush := MeshInstance3D.new(); brush.mesh = KitchenArt.vac_brush(); brush.position = KitchenArt.VAC_BRUSH_AT; n.add_child(brush)
	var led := MeshInstance3D.new(); led.mesh = KitchenArt.vac_led(); led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(led)
	for m: MeshInstance3D in [brush, led]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	train.cars.push_back({"n": n, "b": null, "off": 0.0, "pos": Vector3.ZERO, "engine": false, "yaw": 0.0, "brush": brush, "led": led})

## the catapult, the two twines, the toaster's lever and toast, the burners' flames
func _gimmicks() -> void:
	art.region = "gimmicks"
	_catapult(CAT_AT.x, CAT_AT.z, CAT_VEL)
	var tw := Color("eadfc6")   # (kitchen twine)
	# (each tied round the neck of a jar up top, and on past its low end to something there: the hob's grate, the dish rack)
	_zip(ZIP_WEST[0], ZIP_WEST[1]); art.twine(ZIP_WEST[0], ZIP_WEST[1], tw, Vector3(-49.6, UPPER_Y + 2.5, -16.4), 0.98, Vector3(-8.18, COUNTER_Y + 0.45, -61.4))
	_zip(ZIP_EAST[0], ZIP_EAST[1]); art.twine(ZIP_EAST[0], ZIP_EAST[1], tw, Vector3(23.0, UPPER_Y + 2.5, -61.6), 0.98, Vector3(56.3, COUNTER_Y + 0.62, -9.86))
	var Q := TOASTER
	var lever := MeshInstance3D.new(); lever.mesh = KitchenArt.toaster_lever(); lever.position = Vector3(Q[2], KitchenArt.LEVER_UP, (float(Q[1]) + float(Q[3])) / 2.0); G.add_child(lever)
	var toast: Array = []
	for s in [-1.0, 1.0]:
		var t := MeshInstance3D.new(); t.mesh = KitchenArt.toast(); t.position = Vector3((float(Q[0]) + float(Q[2])) / 2.0, float(Q[4]) - KitchenArt.TOAST_IN, (float(Q[1]) + float(Q[3])) / 2.0 + s * KitchenArt.SLOT_Z); G.add_child(t); toast.push_back(t)
	toaster = {"t": 0.0, "armed": true, "down": 0.0, "pop": 0.0, "lever": lever, "toast": toast}
	var fm := KitchenArt.flame_ring()
	for b: Vector2 in BURNERS:
		var f := MeshInstance3D.new(); f.mesh = fm; f.position = Vector3(b.x, COUNTER_Y + KitchenArt.FLAME_Y, b.y); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(f); flames.push_back(f)

## a catapult at (x, z), throwing along vel (the room's: CatArt, ToyRoom.in_catapult)
func _catapult(x: float, z: float, vel: Vector3) -> void:
	var B := Transform3D(Basis(Vector3.UP, atan2(vel.x, vel.z)), Vector3(x, 0, z))
	for b: AABB in CatArt.boxes():
		var w := B * b; solid(w.position.x, w.position.y, w.position.z, w.end.x, w.end.y, w.end.z, "wood")
	CatArt.frame(art, B)
	var c := CatArt.rig(G, B); c.merge({"x": x, "z": z, "y": 0.45, "vel": vel}); catapults.push_back(c)

func _zip(a: Vector3, b: Vector3) -> void:
	ziplines.push_back({"a": a, "b": b, "speed": 20.0})

func _loop_at(d: float) -> Array:   # a point d metres along the vacuum's round, and the heading there
	var loop: Array = train.loop; var n := loop.size(); var total := 0.0; var seg := []
	for i in n: var l: float = (loop[(i + 1) % n] - loop[i]).length(); seg.push_back(l); total += l
	d = fposmod(d, total)
	for i in n:
		if d <= seg[i]: var a: Vector3 = loop[i]; var b: Vector3 = loop[(i + 1) % n]; return [a.lerp(b, d / seg[i]), atan2(b.x - a.x, b.z - a.z)]
		d -= seg[i]
	return [loop[0], 0.0]

## how far a place on the floor is from the middle of the vacuum's round (INF where none goes round)
func track_d(x: float, z: float) -> float:
	if train.is_empty() or (train.cars as Array).is_empty(): return INF
	var loop: Array = train.loop; var n := loop.size(); var p := Vector2(x, z); var d := INF
	for i in n:
		var a: Vector3 = loop[i]; var b: Vector3 = loop[(i + 1) % n]
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))))
	return d

## wooden toy boxes with health potions in them, as in every other stage: on the floor, on the table, on the counters and the
## island, up on the shelf and the fridge's top; never on a way up or down (steps, the catapult, the twines' ends, the bridges),
## nor on a burner, the vacuum's round or where you come down
const CRATES := 24
func _crates() -> void:
	var R := World.Rng.new(171); var placed: Array = []
	# [up to this share of the draws, y, its places [minx, maxx, minz, maxz] ...]
	var levels := [[0.42, FLOOR_Y, [[-62.0, 62.0, -48.0, 64.0]]], [0.54, TABLE_Y, [[-14.5, 14.5, 31.5, 44.5]]],
		[0.88, COUNTER_Y, [[-66.0, 66.0, -68.0, -53.0], [-68.0, -49.0, -12.0, 22.0], [51.0, 68.0, -50.0, 22.0], [-20.0, 20.0, -14.0, 12.0]]],
		[1.0, UPPER_Y, [[-44.0, 44.0, -68.0, -59.0], [-62.0, -46.0, -34.0, -16.0]]]]
	var keep_off := func(x: float, z: float, y: float) -> bool:
		var near := func(px: float, pz: float, r: float) -> bool: return Vector2(x - px, z - pz).length() < r
		if y == FLOOR_Y:
			if near.call(CAT_AT.x, CAT_AT.z, 6.0) or near.call(47.0, -46.0, 4.0) or near.call(-27.0, 35.0, 4.5) or near.call(-41.5, -12.0, 4.0): return true   # the catapult, the foot of the track, the cloth and the magnets
			if (x > -45.0 and x < -36.0 and z > -43.0 and z < -32.0) or (x > -64.0 and x < -38.0 and z > -43.0 and z < -36.0): return true   # the stool, under the magnets
			return track_d(x, z) < 3.2 or near.call(0.0, 58.0, 9.0) or (x > -44.0 and x < -32.0 and z > 63.0)   # the vacuum's round, where you come down, its dock
		elif y == TABLE_Y: return (absf(x) < 3.5 and z > 33.0) or (x < -11.0 and z < 41.0)   # the toaster and its toast, the cloth's top
		elif y == COUNTER_Y:
			for t: Dictionary in tacks:
				if near.call(t.x, t.z, 4.2): return true
			if near.call(-16.0, -53.0, 3.5) or near.call(52.0, -16.0, 3.5) or near.call(CAT_AT.x, -55.5, 4.0) or near.call(0.0, -1.0, 4.0): return true   # the twines' ends, the catapult's landing, the toaster's
			if near.call(66.0, -64.0, 4.0) or near.call(52.0, -11.0, 4.0) or near.call(-60.0, -38.5, 4.0) or near.call(-67.0, -37.5, 3.5): return true   # the steps' feet and tops
			return (x < -22.0 and z > 0.0 and z < 8.0) or (x > 22.0 and z > -6.0 and z < 2.0) or (x > -44.0 and x < -36.0 and z > -60.0 and z < -52.0)   # the board and the sheet, under the spatula
		else: return near.call(ZIP_WEST[0].x, ZIP_WEST[0].z, 4.0) or near.call(ZIP_EAST[0].x, ZIP_EAST[0].z, 4.0) or near.call(-45.0, -37.0, 3.5) or near.call(-45.0, -57.0, 3.5) or near.call(46.0, -64.0, 4.0) or near.call(-63.0, -16.0, 3.5) or near.call(float(MINI[0]) + 1.0, float(MINI[1]) + 1.0, 2.5)
		return false
	world._place_crates(G, CRATES, func() -> Array:
			var k := R.next(); var L: Array = levels[3]
			for l in levels:
				if k < l[0]: L = l; break
			var rs: Array = L[2]; var rr: Array = rs[mini(int(R.next() * rs.size()), rs.size() - 1)]
			var x := R.rng(rr[0], rr[1]); var z := R.rng(rr[2], rr[3]); return [x, z, L[1]],
		func(x: float, z: float, y: float) -> bool:
			var g0 := Phys.ground_at(x, y + 1.0, z, 0.05)
			if absf(g0 - y) > 0.01 or absf(Phys.ground_at(x, y + 1.0, z, 0.75) - g0) > 0.01: return false   # flat under the whole box
			if Phys.collide_at(x, y + 0.05, z, 0.7, 1.25) != null or Phys.ceil_at(x, y, z, 0.6, 1.2) < y + 1.3 or keep_off.call(x, z, y): return false
			if tm != null and tm.keep_off(x, z, y): return false
			for p: Vector3 in placed:
				if p.distance_to(Vector3(x, y, z)) < 4.0: return false
			placed.push_back(Vector3(x, y, z)); return true, true)

# ---------- each frame ----------
## what the kitchen does each frame: the vacuum goes round, the burners' flames flicker, the catapult and the toaster throw you,
## the twines carry you, the sponges spring and the burners burn
func update(dt: float, p: Player) -> void:
	_time += dt
	for c in catapults: CatArt.animate(c, dt)
	for i in flames.size():
		var f: MeshInstance3D = flames[i]
		f.scale = Vector3(1.0, 1.0 + 0.14 * sin(_time * 23.0 + i * 1.7) + 0.07 * sin(_time * 41.0 + i * 2.9), 1.0); f.rotation.y = _time * 0.6 + i
	_vacuum(dt, p)
	_toast_parts(dt)
	water.update(dt, p)
	if p.grounded and _aloft > 2.5 and on_cereal(p.pos): _crunch(p.pos, 1.0, 8)
	_hopping(dt)
	_aloft = 0.0 if p.grounded else -p.vel.y
	if riding != null:
		var L: Dictionary = riding.line; var len_: float = (L.b - L.a).length(); riding.t += L.speed * dt / len_
		var q: Vector3 = (L.a as Vector3).lerp(L.b, minf(riding.t, 1.0)); p.pos = q - Vector3(0, p.hang(), 0); p.vel = Vector3.ZERO; p.grounded = false
		if riding.t >= 1.0: p.vel = (L.b - L.a).normalized() * 6.0; riding = null
		return
	for L in ziplines:
		if Vector3(p.pos.x, p.pos.y + 1.0, p.pos.z).distance_to(L.a) < 2.2 and p.since_zip > 1.0: riding = {"line": L, "t": 0.0}; p.since_zip = 0.0; return
	p.since_zip += dt
	if p.grounded:
		for c in catapults:
			if ToyRoom.in_catapult(c, p.pos):
				var l: Vector3 = (c.inv as Transform3D) * p.pos
				p.pos = (c.B as Transform3D) * Vector3(0.0, maxf(l.y, float(c.y)), clampf(l.z, -0.9, 1.2)); p.launch(c.vel); Snd.play("swing"); CatArt.fire(c)
	_toaster(dt, p)
	p.jump_mul = 1.0
	for b in beds:
		if absf(p.pos.y - b[4]) < 0.3 and p.pos.x > b[0] and p.pos.x < b[2] and p.pos.z > b[1] and p.pos.z < b[3]: p.jump_mul = 1.18
	# the burners: up on the counter, standing in one's flame slows you and burns
	p.slow_mul = 1.0; _tack_t -= dt
	for t in tacks:
		if absf(p.pos.y - float(t.get("y", 0.0))) < 0.4 and Vector2(p.pos.x - t.x, p.pos.z - t.z).length() < t.r:
			if p.immune(): continue   # (룬 갑주, 1.102.0: a flame neither slows nor burns you)
			p.slow_mul = 0.55
			if _tack_t <= 0.0: _tack_t = 0.5; p.hurt(20.0, Vector3(t.x, float(t.get("y", 0.0)), t.z), "fire")

## standing on the heap of cereal in the bowl on the table
static func on_cereal(q: Vector3) -> bool:
	return Vector2(q.x - BOWL.x, q.z - BOWL.z).length() < BOWL_R and q.y > BOWL.y + BOWL_H - 0.05 and q.y < BOWL.y + BOWL_H + BOWL_HEAP + 0.1
## a step (main.step_sound, 1.97.0): in the sink's water and on the cereal it sounds of them; false: the floor's own
func step(p: Player) -> bool:
	if water.step(p): return true
	if not on_cereal(p.pos): return false
	_crunch(p.pos, 0.62, 3); return true
## the cereal giving under you: n rings of it hop up round your feet (gain: how hard), and as many crumbs
func _crunch(q: Vector3, gain: float, n: int) -> void:
	LivingFx.sfx("toy_crunch", gain, q)
	var R := LivingFoes.fx_rng
	for i in n:
		var L: Array = hops[_hop_i]; _hop_i = (_hop_i + 1) % hops.size(); var a := R.randf() * TAU; var out := R.randf_range(0.5, 1.9) * gain; var lm: MeshInstance3D = L[0]
		lm.transform = Transform3D(Basis(Vector3(R.randf_range(-1, 1), 0.2, R.randf_range(-1, 1)).normalized(), R.randf_range(0.0, 1.0)), q + Vector3(cos(a), 0.0, sin(a)) * R.randf_range(0.3, 0.6)); lm.visible = true
		L[1] = Vector3(cos(a) * out, R.randf_range(2.3, 4.6) * (0.5 + 0.5 * gain), sin(a) * out); L[2] = Vector3(R.randf_range(-1, 1), R.randf_range(-0.4, 0.4), R.randf_range(-1, 1)).normalized(); L[3] = R.randf_range(5.0, 13.0); L[4] = 0.0; L[5] = 0.0
	if world.fx == null: return
	for i in n: world.fx._bit(q + Vector3(R.randf_range(-0.3, 0.3), 0.04, R.randf_range(-0.3, 0.3)), Color("d98a2e").lerp(Color("f2c14a"), R.randf()), R.randf_range(0.35, 0.6), Vector3(R.randf_range(-1.6, 1.6), R.randf_range(1.6, 3.4), R.randf_range(-1.6, 1.6)), R.randf_range(0.035, 0.06), 0.02, 9.0, false)
## the rings that hopped up: turning over in the air, back down into the heap; one that clears the bowl's rim lies on the table
## a few seconds
func _hopping(dt: float) -> void:
	for L: Array in hops:
		if float(L[4]) < 0.0: continue
		var lm: MeshInstance3D = L[0]
		if float(L[5]) > 0.0:
			L[5] = float(L[5]) - dt
			if float(L[5]) <= 0.0: L[4] = -1.0; lm.visible = false
			elif float(L[5]) < 0.3: lm.scale = Vector3.ONE * maxf(float(L[5]) / 0.3, 0.02)
			continue
		L[4] = float(L[4]) + dt; var v: Vector3 = L[1]; v.y -= 14.0 * dt; L[1] = v; lm.position += v * dt; lm.basis = Basis(L[2] as Vector3, float(L[3]) * dt) * lm.basis
		if v.y > 0.0: continue
		var q := lm.position; var d := Vector2(q.x - BOWL.x, q.z - BOWL.z).length()
		if d < BOWL_R * 0.96:
			if q.y < BOWL.y + BOWL_H + BOWL_HEAP * (1.0 - d / BOWL_R) - 0.2: L[4] = -1.0; lm.visible = false   # (in among the others)
		elif q.y < BOWL.y + 0.085: lm.transform = Transform3D(Basis(Vector3.UP, d * 9.0), Vector3(q.x, BOWL.y + 0.075, q.z)); L[5] = 5.0
## the vacuum: a platform going round (on it, you go with it), turning smoothly at its corners, its brush spinning and its
## light blinking; it runs into you and pushes you along, as the room's train does; a soft whirr of its brushes near it
func _vacuum(dt: float, p: Player) -> void:
	if not train_hold: train.t += dt * train.speed
	for c in train.cars:
		var at: Array = _loop_at(train.t - c.off); var np: Vector3 = at[0]; var old: Vector3 = c.pos; var R := Player.R
		var on: bool = c.b != null and absf(p.pos.x - old.x) < VAC_HALF + R and absf(p.pos.z - old.z) < VAC_HALF + R and absf(p.pos.y - VAC_TOP) < 0.12 and p.grounded
		if c.b != null: Phys.remove_collider(c.b)
		c.b = Phys.add_collider(np.x - VAC_HALF, 0, np.z - VAC_HALF, np.x + VAC_HALF, VAC_TOP, np.z + VAC_HALF, "metal"); c.b.step = true   # (the flow field ignores it)
		if on and old != Vector3.ZERO: p.pos += np - old
		elif Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, R, Player.HEIGHT) == c.b:
			p.pos = Phys.move_xz(p.pos, (np.x - old.x) * 1.5, (np.z - old.z) * 1.5, R, Player.HEIGHT, 0.0)[0]
			if Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, R, Player.HEIGHT) == c.b: p.pos.y = VAC_TOP + 0.01
		c.pos = np
		if old == Vector3.ZERO: c.yaw = at[1]
		c.yaw = lerp_angle(float(c.yaw), float(at[1]), 1.0 - exp(-dt * 5.0))
		(c.n as Node3D).position = np; (c.n as Node3D).rotation.y = c.yaw
		(c.brush as Node3D).rotation.y = fmod(_time * 13.0, TAU)
		(c.led as Node3D).visible = fmod(_time, 1.4) < 1.0
	_hum_t -= dt
	if _hum_t <= 0.0 and not (train.cars as Array).is_empty():
		_hum_t = 2.6; var vp: Vector3 = train.cars[0].pos
		if vp.distance_to(p.pos) < 30.0 and not train_hold: Snd.toy("toy_sweep", 0.32, vp, 0.72)

## the toaster: stand on its slots and its lever goes down (a click); after TOAST_WAIT it rings, the toast pops and you are
## thrown up and over onto the island. Off it, it is ready again
func _toaster(dt: float, p: Player) -> void:
	var Q := TOASTER; var top := float(Q[4]); var e := 0.2
	var on := p.grounded and absf(p.pos.y - top) < 0.15 and p.pos.x > float(Q[0]) - e and p.pos.x < float(Q[2]) + e and p.pos.z > float(Q[1]) - e and p.pos.z < float(Q[3]) + e
	if not on: toaster.t = 0.0; toaster.armed = true; return
	if not toaster.armed: return
	var mid := Vector3((float(Q[0]) + float(Q[2])) / 2.0, top, (float(Q[1]) + float(Q[3])) / 2.0)
	if float(toaster.t) == 0.0: Snd.toy("toy_latch", 0.9, mid, 0.9)
	toaster.t = float(toaster.t) + dt
	if float(toaster.t) >= TOAST_WAIT:
		toaster.armed = false; toaster.pop = 1.0
		Snd.toy("ping", 1.0, mid, 1.15); Snd.toy("toy_pop", 1.0, mid, 0.9)
		p.pos = mid + Vector3(0, 0.01, 0); p.launch(TOAST_VEL)

## the toaster's lever (down while you stand on it, up again as it pops) and its toast (up out of the slots and down again)
func _toast_parts(dt: float) -> void:
	if toaster.is_empty(): return
	var want := 1.0 if (bool(toaster.armed) and float(toaster.t) > 0.0) else 0.0
	toaster.down = move_toward(float(toaster.down), want, dt * (8.0 if want > 0.5 else 14.0))
	(toaster.lever as Node3D).position.y = KitchenArt.LEVER_UP - (KitchenArt.LEVER_UP - KitchenArt.LEVER_DOWN) * float(toaster.down)
	toaster.pop = maxf(float(toaster.pop) - dt / 1.4, 0.0)
	var k := float(toaster.pop); var h := 0.0
	if k > 0.0: var s := 1.0 - k; h = (sin(minf(s / 0.35, 1.0) * PI * 0.5) if s < 0.35 else 1.0 - smoothstep(0.55, 1.0, s)) * 1.6
	for t: Node3D in toaster.toast: t.position.y = float(TOASTER[4]) - KitchenArt.TOAST_IN + h
