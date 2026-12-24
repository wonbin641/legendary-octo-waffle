class_name ToyBathroom
extends RefCounted
## Stage 5-2's place (5-3's till the yard went, 1.92.0), the bathroom (1.89.0, B-83: the owner's guide, "야르 07 — 장난감 세계 신규 맵(욕실 1단계) 제작 지시서", and
## "스테이지5-3 욕실이야. 최고화질 3d 모델링과 최고화질 그래픽으로만들어."): a family bathroom at a toy's size, made the room's
## way (ToyRoom) and the kitchen's (ToyKitchen): what stands in the way, the gimmicks, the rubber duck
## boat and the crates here, every piece drawn by BathArt where it stands. Five parts, as the guide lays them out:
##  north: the double vanity along the wall, its top at SINK_Y (14), open underneath (dark: the march's hiding place, as under
##    the bunk bed): two vessel basins on it (the west one full of hot water: it scalds, a tack), their taps, cups, a soap
##    dish, the toothpaste, a toothbrush (its bristles prick, a tack); the glass shelf under the mirror at UPPER_Y (22), up a
##    stack of folded towels from the vanity's west end; the tiled ledge east of it (14), its stairs up from the tub's rim;
##  west: the linen cupboard in the corner, its top at 22 with the towel rail along its edge, the shower behind its frosted
##    glass screen, the tiled shower bench south of it (14), a bamboo bath caddy from it across to the toilet's wall; the
##    shower hose taut from the cupboard down to the bench (a line you slide down);
##  the middle: the tiled floor, the drain in its middle (its water throws you up onto the upturned basin), the basin at
##    BASIN_Y (4.5) up a flight of soap bars, the soap pump beside it (its head throws you up onto the vanity), the catapult
##    throwing you onto the shower bench, a bath stool, a toy boat, a rubber duck, a loofah, a hairbrush (its bristles prick);
##  east: the bathtub, its rim at TUB_Y (8) and the bath full to it (you wade in it), a podium of steps up its west side, the
##    hot tap pouring into it (it scalds), sponges floating and on its deck (springier: beds), the rubber duck boat going
##    round in the water (the room's train: a platform that moves, and runs into you);
##  south: the door (shut) and the bath mat where you come down, the toilet on its tiled wall (its top at 14), the washing
##    machine (14) up a towel ladder, the laundry basket, slippers, the bin.
## The guide's second line runs from the shelf down over the vanity to the tub: a retractable clothesline from its cassette on
## the north wall to its hook on the east wall, over the tub.
## Where these differ from the guide's waypoints (Match.BATH_NODES), so that each stands where it is meant to and clear of
## what moves: the tub's on its west rim (29.5, 8, -4) and its north rim (46, 8, -32.5), not in the water the duck goes round
## in; the towel rail's (-48, 22, -27.5) a step in from the cupboard's edge.

const HALF := 70.0
const WALL_H := 46.0
const FLOOR_Y := 0.0
const BASIN_Y := 4.5
const TUB_Y := 8.0
const SINK_Y := 14.0
const UPPER_Y := 22.0
## the tactical map's names, where they are
const NAMES := [["거울 선반", 0.0, -58.0], ["샤워 부스", -50.0, -8.0], ["배수구 타일", 0.0, 2.0], ["욕조", 46.0, -4.0], ["변기·세탁기", 0.0, 48.0]]
## the rubber duck boat's round in the bath (the room's TRAIN: its corners in the order it goes; it turns them on arcs
## TURN_R round, loop())
const TRAIN := [Vector3(34, TUB_Y, -26), Vector3(60, TUB_Y, -26), Vector3(60, TUB_Y, 18), Vector3(34, TUB_Y, 18)]
const TURN_R := 6.0
## the two lines you slide down: the shower hose from the cupboard's top down to the shower bench; the clothesline from over
## the glass shelf down over the vanity to the tub
const ZIP_WEST := [Vector3(-48, UPPER_Y + 2.0, -28), Vector3(-48, SINK_Y + 2.0, 16)]
const ZIP_NORTH := [Vector3(-22, UPPER_Y + 2.0, -56), Vector3(36, SINK_Y + 2.0, -32)]

# ---------- where the bathroom's pieces stand (BathArt draws them there) ----------
const VANITY := [-36.0, -70.0, 36.0, -38.0]      # the vanity: [minx, minz, maxx, maxz], its top SINK_Y - 1 .. SINK_Y, its drawers
const VANITY_FOOT := 6.0                         # down to here, open under them (its legs along its front, VANITY_LEGS)
const VANITY_LEGS := [-34.6, -12.0, 12.0, 34.6]
const BOWLS := [Vector3(-14.0, SINK_Y, -50.0), Vector3(14.0, SINK_Y, -50.0)]   # the two vessel basins on it (the west one hot)
const BOWL_R := 4.0
const BOWL_RIM := 0.85                           # their rims this far over the vanity's top; where you stand in one, BOWL_FLOOR
const BOWL_FLOOR := 0.25
const SHELF := [-36.0, -70.0, 30.0, -55.0]       # the glass shelf under the mirror, its slab UPPER_Y - 0.5 .. UPPER_Y
const SHELF_POSTS := [-28.0, 0.0, 28.0]          # its posts down to the vanity along its front (at z SHELF[3] - 0.9)
const MIRROR := [-32.0, 26.0, 23.5, 43.0]        # the mirror on the north wall: x from, to, y from, to
const TOWELS := [-36.0, -30.0, -39.0, -55.0]     # the folded towels stacked from the vanity up to the shelf: x from, to, z from
const TOWELS_N := 16                             # (their foot), to (their top)
const LEDGE := [36.0, -70.0, 70.0, -34.0]        # the tiled ledge east of the vanity, its top SINK_Y
const LEDGE_STAIRS := [40.0, 46.0, -34.0, -46.0] # the stairs cut in it from the tub's north rim up to it: x from, to, z from, to (12)
const SPOUT := Vector3(52.0, 12.4, -34.0)        # the bath's hot tap on the ledge's face: its water falls into the tub at SPLASH
const SPLASH := Vector3(52.0, 7.6, -30.2)
const CUPBOARD := [-70.0, -70.0, -36.0, -26.0]   # the linen cupboard in the corner, its top UPPER_Y
const SHOWER := [-70.0, -26.0, -36.0, 6.0]       # the shower: its tray SHOWER_TRAY high, its glass screen along its east side from
const SHOWER_TRAY := 0.3                         # its north end to SCREEN_TO, SCREEN_TOP high
const SCREEN_TO := -8.0
const SCREEN_TOP := 20.0
const BENCH := [-70.0, 6.0, -40.0, 26.0]         # the tiled shower bench south of it, its top SINK_Y
const CADDY := [-40.0, 20.0, -22.0, 26.0]        # the bamboo bath caddy from it to the toilet's wall, its top SINK_Y
const DRAIN := Vector3(0.0, 0.0, 2.0)            # the drain in the middle of the floor: its grate DRAIN_TOP high (a step)
const DRAIN_TOP := 0.3
const DRAIN_VEL := Vector3(0.0, 16.0, -12.0)     # (its water: up over the basin's edge, down on its top at about (0, 4.5, -14.3))
const BASIN := Vector3(0.0, 0.0, -16.0)          # the washing-up basin upside down: BASIN_R0 round on the floor, BASIN_R1 at its top
const BASIN_R0 := 5.8                            # (its foot, now) at BASIN_Y
const BASIN_R1 := 5.4
const SOAPS := [-20.6, -4.86, -19.0, -13.0]      # the soap bars stacked as steps up to its top from the west: x from (their foot),
const SOAPS_N := 9                               # to (its edge), z from, to
const PUMP := Vector3(0.0, 0.0, -23.4)           # the soap pump north of it: its bottle PUMP_R round, its shoulder at BASIN_Y, its head
const PUMP_R := 2.0                              # PUMP_TOP (a step up from the basin)
const PUMP_TOP := 4.95
const PUMP_VEL := Vector3(0.0, 20.0, -13.0)      # (its head: up over the vanity's front, down on its top at about (0, 14, -42.2))
const CAT_AT := Vector3(-24.0, 0.0, 12.0)        # the catapult on the floor, throwing west onto the shower bench
const CAT_VEL := Vector3(-15.0, 24.03, 0.0)      # (1.68 s: over the bench's edge at 15.3, down on it at about (-49, 14, 12))
const TUB := [28.0, -34.0, 70.0, 26.0]           # the bathtub: its rim TUB_Y round the water, TUB_IN (its deck along the east wall)
const TUB_IN := [31.0, -31.0, 63.0, 23.0]
const TUB_FLOOR := 7.6                           # where you stand in it: the bath is full, its water at WATER_Y
const WATER_Y := 7.95
const PODIUM := [12.0, 28.0, -6.0, 2.0]          # the tiled steps up its west side: x from (their foot), to, z from, to (16)
const RAFT := [42.0, -8.0, 52.0, 2.0, TUB_FLOOR + 0.45]   # the sponges: one floating in the bath, one on its deck [minx, minz, maxx,
const DECK_SPONGE := [64.0, 4.0, 69.0, 14.0, TUB_Y + 0.45] # maxz, top] (beds: a step up, and a springier jump)
const DOOR := [-9.0, 9.0, 32.0]                  # the door in the south wall: x from, to, its head (drawn: shut)
const MAT := [-8.0, 60.0, 8.0, 68.0]             # the bath mat before it
const WC_WALL := [-22.0, 20.0, -14.0, 46.0]      # the toilet's tiled wall (its cistern in it), its top SINK_Y
const WC := [-14.0, 28.5, -3.5, 37.5]            # the toilet hung on it: its lid WC_TOP, open under it to WC_FOOT
const WC_TOP := 7.6
const WC_FOOT := 3.2
const WC_FIT := [   # its colliders as BathArt.toilet draws it, a slice at a time: [from, to (out from its wall), from, to (up from
	# WC_FOOT), half its width] (its egg rounding at its back and to its front, narrowing down to its foot; 1.89.0: four boxes
	# stood out by its corners and its front, as much as 0.8 past it, where you stood on air by it)
	[0.0, 1.0, 1.3, 4.4, 2.75], [1.0, 3.0, 1.3, 4.4, 3.8], [3.0, 6.5, 1.3, 4.4, 4.25], [6.5, 8.25, 1.3, 4.4, 3.6], [8.25, 9.1, 1.3, 4.4, 2.67],
	[9.1, 9.8, 1.3, 4.4, 1.9], [9.8, 10.3, 2.3, 4.4, 1.4], [0.0, 1.0, 0.0, 0.35, 1.9], [1.0, 5.0, 0.0, 0.35, 2.5], [5.0, 6.5, 0.0, 0.35, 2.1],
	[0.0, 1.0, 0.35, 1.3, 2.4], [1.0, 3.0, 0.35, 1.3, 3.2], [3.0, 6.0, 0.35, 1.3, 3.4], [6.0, 7.5, 0.35, 1.3, 2.75], [7.5, 8.5, 0.35, 1.3, 2.2]]
const WASHER := [46.0, 59.0, 56.0, 69.0]         # the washing machine, its top SINK_Y
const LADDER := [26.0, 46.0, 61.0, 67.0]         # the towel ladder leaning on its west side: x from (its foot), to (its top), z from,
const LADDER_N := 28                             # to (28 rungs)
const BASKET := Vector3(-58.0, 0.0, 56.0)        # the laundry basket
const BASKET_R := 5.0
const BASKET_H := 9.0
const STOOL := [10.0, 12.0, 16.0, 18.0, 4.8]     # the bath stool: [minx, minz, maxx, maxz, its seat's top]
const HAIRBRUSH := Vector3(-30.0, 0.0, -2.0)     # the hairbrush on the floor (its bristles: a tack)
const TOOTHBRUSH := Vector3(7.0, SINK_Y, -45.5)  # the toothbrush on the vanity (its bristles: a tack)
const BRISTLES := 0.3                            # their tips this high over what they lie on
## the duck boat (its front +z, its waterline about 0 at TUB_Y): DUCK_L either way along it, DUCK_W either side; its head from
## HEAD_FROM on to its front, HEAD_TOP high; its back, where you ride, DUCK_TOP (the guide's: the train's top TUB_Y + 0.7)
const DUCK_L := 3.4
const DUCK_W := 2.2
const HEAD_FROM := 1.0
const DUCK_TOP := TUB_Y + 0.7
const HEAD_TOP := TUB_Y + 3.0
const DUCK_SPEED := 3.5
## for later (the guide's 3단계: kept clear now, drawn but doing nothing yet): the shower's stream (its rain head over it,
## BathArt.shower), the soap slick by the tub (a sheen of suds on the tiles, BathArt.slick: you would slide on it, as on
## the bedtime's soda), the steam off the bath (BathArt.steam: it would hide what is past it)
const STREAM := Vector3(-54.0, 0.0, -12.0)
const SLICK := Vector3(18.0, 0.0, 10.0)
const STEAM := Vector3(48.0, TUB_Y, 8.0)

## under the vanity, in its shade: the march's quiet verse there (ToyRoom.hiding), as under the bunk bed
static func under_cover(p: Vector3) -> bool:
	return p.x > VANITY[0] and p.x < VANITY[2] and p.z > VANITY[1] and p.z < VANITY[3] and p.y < VANITY_FOOT - 1.5

## the duck's round: TRAIN's corners turned on arcs TURN_R round (each 7 points), in the order it goes
static func loop() -> Array:
	var out := []; var n := TRAIN.size()
	for i in n:
		var c: Vector3 = TRAIN[i]; var a: Vector3 = TRAIN[(i - 1 + n) % n]; var b: Vector3 = TRAIN[(i + 1) % n]
		var din := (c - a).normalized(); var dout := (b - c).normalized(); var mid := c - din * TURN_R + dout * TURN_R
		for k in 7:
			var t := PI * 0.5 * k / 6.0
			out.push_back(mid + (-dout * cos(t) + din * sin(t)) * TURN_R)
	return out

## the paper map's plan (ToyHud.plan_image): [what, minx, minz, maxx, maxz, colour], each hatched in crayon over the last
const PLAN := [
	["floor", -70.0, -70.0, 70.0, 70.0, "c9d3d6"], ["vanity", -36.0, -70.0, 36.0, -38.0, "e9e2d2"], ["shelf", -36.0, -70.0, 30.0, -55.0, "a9d6d0"],
	["towels", -36.0, -55.0, -30.0, -39.0, "e8a0a8"], ["ledge", 36.0, -70.0, 70.0, -34.0, "9cc7c9"], ["cupboard", -70.0, -70.0, -36.0, -26.0, "8fa6b8"],
	["shower", -70.0, -26.0, -36.0, 6.0, "b8dbe6"], ["bench", -70.0, 6.0, -40.0, 26.0, "9cc7c9"], ["caddy", -40.0, 20.0, -22.0, 26.0, "c9a66b"],
	["basin", -5.4, -21.4, 5.4, -10.6, "f08a5d"], ["soaps", -20.6, -19.0, -4.9, -13.0, "f4b6c8"], ["tub", 28.0, -34.0, 70.0, 26.0, "eef0ee"],
	["water", 31.0, -31.0, 63.0, 23.0, "7cc4e0"], ["podium", 12.0, -6.0, 28.0, 2.0, "9cc7c9"], ["toilet", -22.0, 20.0, -14.0, 46.0, "9cc7c9"],
	["bowl", -14.0, 28.5, -3.5, 37.5, "f2f2ee"], ["washer", 46.0, 59.0, 56.0, 69.0, "f2f2ee"], ["ladder", 26.0, 61.0, 46.0, 67.0, "c9a66b"],
	["basket", -63.0, 51.0, -53.0, 61.0, "c9a66b"], ["mat", -8.0, 60.0, 8.0, 68.0, "6fa8c9"],
]

var world: World
var G: Node3D
var parts: Array = []            # a team mode's boxes to merge into one mesh (none here: the sweep alone)
var pads: Array = []             # the drain's water and the soap pump's head: {x, z, y, r, vel, kind}
var catapults: Array = []        # {x, z, y, vel, and CatArt.rig's}
var ziplines: Array = []         # {a, b, speed}
var tacks: Array = []            # the hot water and the bristles: {x, z, r, y, kind}
var beds: Array = []             # the sponges: [minx, minz, maxx, maxz, y]
var pillows: Array = []          # (ToyRoom's pillows: none here)
var train: Dictionary = {}       # the duck, as the room's train: {loop, t, speed, cars: [{n, body, b, b2, off, pos, engine, yaw, wheels}]}
var riding = null                # the line you are sliding down: {line, t}
var tm = null                    # the team mode played here (ToyMatch), or null for the sweep (1.89.0: the sweep alone)
var train_hold := false          # (a team mode's: the duck keeps still)
var art: BathArt
var pad_heads: Array = []        # the pump's head and the drain's water, moving as they throw you (Node3D, by pads)
var _press: Array = []
var _tack_t := 0.0
var _time := 0.0
var _hum_t := 0.0

func _skip(what: String) -> bool: return tm != null and tm.mode.skips(what)

# ---------- building helpers (as ToyKitchen's) ----------
func solid(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, kind := "concrete") -> Phys.Box:
	return Phys.add_collider(x0, y0, z0, x1, y1, z1, kind)
## a round thing's collider, as ToyRoom's cyl() makes it: its foot at 'at', r round, h high
func _round(at: Vector3, r: float, h: float, kind := "concrete") -> void: Phys.add_collider(at.x - r * 0.9, at.y, at.z - r * 0.9, at.x + r * 0.9, at.y + h, at.z + r * 0.9, kind)
## a round thing's collider in tiers as it narrows or widens: rings [Vector2(y over its foot, radius), ...] from its foot up,
## each tier between two rings 0.9 of their mean radius round (as _round)
func _tiers(at: Vector3, rings: Array, kind := "concrete") -> void:
	for i in rings.size() - 1:
		var a: Vector2 = rings[i]; var b: Vector2 = rings[i + 1]; var r := 0.45 * (a.y + b.y)
		Phys.add_collider(at.x - r, at.y + a.x, at.z - r, at.x + r, at.y + b.x, at.z + r, kind)
## steps climbing along x or z (as ToyRoom._steps): n steps of 'rise', each 'run' deep and 'width' wide, from (x, y, z), each
## solid down to y
func _steps(x: float, y: float, z: float, dir: String, n: int, rise: float, run: float, width: float, kind := "concrete") -> void:
	for i in n:
		var top := y + (i + 1) * rise
		match dir:
			"+x": solid(x + i * run, y, z - width / 2, x + (i + 1) * run, top, z + width / 2, kind)
			"-x": solid(x - (i + 1) * run, y, z - width / 2, x - i * run, top, z + width / 2, kind)
			"+z": solid(x - width / 2, y, z + i * run, x + width / 2, top, z + (i + 1) * run, kind)
			"-z": solid(x - width / 2, y, z - (i + 1) * run, x + width / 2, top, z - i * run, kind)
## a basin's walls on the vanity (BathArt.vessel: a square with its corners rounded, wider up to its rim): four boxes round its
## hollow, t thick, their outer faces 0.95 of its half width out, from y0 (its floor in it) to y1 (its rim); their corners
## inside its rim as drawn (1.89.0: the bowl was round, its four boxes square past it at its corners and into its hollow)
func _ring(c: Vector3, r: float, t: float, y0: float, y1: float, kind := "concrete") -> void:
	var e := r * 0.95; var a := r * 0.94
	solid(c.x - a, y0, c.z - e, c.x + a, y1, c.z - e + t, kind); solid(c.x - a, y0, c.z + e - t, c.x + a, y1, c.z + e, kind)
	solid(c.x - e, y0, c.z - e + t, c.x - e + t, y1, c.z + e - t, kind); solid(c.x + e - t, y0, c.z - e + t, c.x + e, y1, c.z + e - t, kind)
## a bottle's collider as BathArt.bottle draws it (1.89.0): its body 0.9 of its radius round up to its shoulder, then its neck
## and cap narrower up to the cap's top (a pump's head and a trigger's nozzle, small, over it, left out); a jug its box
func _bottle(at: Vector3, r: float, h: float, i: int) -> void:
	var kind: String = BathArt.BOTTLES[i % BathArt.BOTTLES.size()][0]
	if kind == "jug": solid(at.x - r * 0.84, at.y, at.z - r * 0.56, at.x + r * 0.84, at.y + h, at.z + r * 0.56, "plastic")
	else:
		var cap: float = {"pump": 0.28, "flip": 0.7, "screw": 0.6, "dropper": 0.32, "trigger": 0.72}[kind]
		var cr: float = {"pump": 0.42, "flip": 0.62, "screw": 0.55, "dropper": 0.42, "trigger": 0.46}[kind]
		var s := r * 0.9; var n := r * maxf(cr, 0.5) * 0.9
		solid(at.x - s, at.y, at.z - s, at.x + s, at.y + h * 0.86, at.z + s, "plastic")
		solid(at.x - n, at.y + h * 0.86, at.z - n, at.x + n, at.y + h + cap, at.z + n, "plastic")
	art.bottle(at, r, h, i)

# ---------- the bathroom ----------
func build(w: World, group: Node3D) -> void:
	world = w; G = group; ToyRoom.rug_on = false; RoomArt.use("bathroom"); art = BathArt.new(); pillows.clear(); pad_heads.clear(); _press.clear()
	Phys.set_world_size(HALF); Phys.set_nav(150, 1.0)
	# the tiled floor, the walls (tiled up to the dado, painted over it), the ceiling and its lights, the frosted window over the
	# tub, the door (BathArt); the walls stand in the way, as the room's
	art.bath_shell()
	for wl in [[-HALF - 1.0, -HALF, -HALF, HALF], [HALF, -HALF, HALF + 1.0, HALF], [-HALF, -HALF - 1.0, HALF, -HALF], [-HALF, HALF, HALF, HALF + 1.0]]:
		solid(wl[0], 0, wl[1], wl[2], WALL_H, wl[3])
	_north(); _west(); _middle(); _east(); _south(); _train(); _gimmicks()
	if tm != null: tm.mode.build_room(self); tm.build_graph()   # (a team mode's own things, then the ways its toys walk)
	art.flush(G)
	_crates()
	Phys.index_colliders(); Phys.build_nav()
	world.start = {"x": 0.0, "z": 58.0, "yaw": 0.0} if tm == null else tm.mode.start(); world.spawns.clear()

## north: the vanity and what stands on it, what is kept under it, the glass shelf and the mirror over it, the folded towels up
## to the shelf, the tiled ledge east of it and its stairs, the bath's hot tap
func _north() -> void:
	art.region = "north"
	var V := VANITY; var top := SINK_Y
	solid(V[0], VANITY_FOOT, V[1], V[2], top, V[3], "wood")   # (its drawers and its top: open under them)
	for x: float in VANITY_LEGS: _round(Vector3(x, 0.0, V[3] - 1.0), 0.55, VANITY_FOOT, "metal")
	art.vanity(V[0], V[1], V[2], V[3], VANITY_FOOT, top, VANITY_LEGS)
	# the two basins on it: round walls about their hollow (you can jump in: the west one is full of hot water), their taps
	# behind them
	for i in BOWLS.size():
		var c: Vector3 = BOWLS[i]
		_ring(c, BOWL_R, 0.6, top + BOWL_FLOOR, top + BOWL_RIM, "ceramic"); var fb := BOWL_R * 0.82; solid(c.x - fb, top, c.z - fb, c.x + fb, top + BOWL_FLOOR, c.z + fb, "ceramic")   # (its foot under its floor, as wide as drawn)
		art.vessel(c, BOWL_R, BOWL_RIM, BOWL_FLOOR, i == 0)
		var tap := Vector3(c.x, top, c.z - 6.4); _round(tap, 0.6, 5.6, "metal"); art.tap(tap, c + Vector3(0.0, 0.0, -1.2), i == 0)
	tacks.push_back({"x": BOWLS[0].x, "z": BOWLS[0].z, "r": BOWL_R * 0.82, "y": SINK_Y + BOWL_FLOOR, "kind": "hot"})
	# on its top: tooth mugs, a soap dish, the toothpaste, a bottle or two, a folded flannel; never on the way along its middle,
	# nor where the pump throws you (x -3..3, z -38..-46), nor by the towels and the shelf's posts
	var cups := [[Vector3(-22.0, top, -60.5), 1.3, 3.2, 0], [Vector3(22.5, top, -61.0), 1.3, 3.2, 1]]
	for cp in cups: _round(cp[0], cp[1], cp[2], "ceramic"); art.cup(cp[0], cp[1], cp[2], cp[3])
	var dish := Vector3(-5.5, top, -60.0); solid(dish.x - 1.95, top, dish.z - 1.25, dish.x + 1.95, top + 0.45, dish.z + 1.25, "ceramic"); art.soap_dish(dish)
	solid(dish.x - 1.2, top + 0.45, dish.z - 0.75, dish.x + 1.2, top + 0.75, dish.z + 0.75, "plastic")
	var tp := Vector3(18.5, top, -58.5); art.toothpaste(tp, Vector3.RIGHT)   # (along x, so its boxes fit it: its round end by its cap, its flattened end)
	solid(tp.x - 1.85, top, tp.z - 0.4, tp.x + 0.2, top + 0.62, tp.z + 0.4, "plastic"); solid(tp.x + 0.2, top, tp.z - 0.5, tp.x + 1.1, top + 0.32, tp.z + 0.5, "plastic")
	solid(tp.x + 1.1, top, tp.z - 0.56, tp.x + 2.0, top + 0.12, tp.z + 0.56, "plastic")
	var bt := [[Vector3(28.0, top, -63.0), 1.5, 5.6, 0], [Vector3(31.5, top, -62.0), 1.2, 4.4, 1], [Vector3(-27.0, top, -64.5), 1.4, 5.0, 2]]
	for b in bt: _bottle(b[0], b[1], b[2], b[3])
	art.flannel(Vector3(24.0, top, -44.5), Vector3(29.0, top + 0.55, -40.5)); solid(24.0, top, -44.5, 29.0, top + 0.55, -40.5, "cloth")
	art.toothbrush(TOOTHBRUSH, Vector3.RIGHT); solid(TOOTHBRUSH.x - 2.6, top, TOOTHBRUSH.z - 0.2, TOOTHBRUSH.x + 1.7, top + 0.22, TOOTHBRUSH.z + 0.2, "plastic")
	tacks.push_back({"x": TOOTHBRUSH.x + 1.05, "z": TOOTHBRUSH.z, "r": 1.25, "y": top + 0.22, "kind": "bristle"})
	# under it, in its shade: a bucket and its cloth, spare toilet rolls, cleaning bottles, a plunger, a stack of towels
	var B0 := Vector3(-24.0, 0.0, -60.0); _tiers(B0, [Vector2(0.0, 2.3), Vector2(3.6, 2.7)], "plastic"); art.bucket(B0, 2.3, 2.7, 3.6)
	for rp: Vector3 in [Vector3(-10.0, 0.0, -64.0), Vector3(-7.6, 0.0, -66.0), Vector3(-8.8, 1.6, -65.0)]: _round(rp, 0.8, 1.6, "cloth"); art.loo_roll(rp)
	for cb in [[Vector3(8.0, 0.0, -63.0), 1.1, 3.8, 3], [Vector3(10.6, 0.0, -64.5), 0.9, 3.2, 4], [Vector3(26.0, 0.0, -62.0), 1.0, 3.6, 5]]: _bottle(cb[0], cb[1], cb[2], cb[3])
	var pl := Vector3(17.0, 0.0, -60.0); art.plunger(pl)   # (its rubber cup, its dome, its handle up out of it)
	solid(pl.x - 1.12, 0.0, pl.z - 1.12, pl.x + 1.12, 0.55, pl.z + 1.12, "plastic"); solid(pl.x - 0.8, 0.55, pl.z - 0.8, pl.x + 0.8, 1.1, pl.z + 0.8, "plastic")
	solid(pl.x - 0.15, 1.1, pl.z - 0.15, pl.x + 0.15, 5.5, pl.z + 0.15, "wood")
	solid(-32.0, 0.0, -66.0, -27.0, 2.4, -60.0, "cloth"); art.towel_pile(Vector3(-32.0, 0.0, -66.0), Vector3(-27.0, 2.4, -60.0))
	# the glass shelf under the mirror: its slab on brackets in the wall and three posts down to the vanity along its front
	var S := SHELF
	solid(S[0], UPPER_Y - 0.5, S[1], S[2], UPPER_Y, S[3], "glass")
	for x: float in SHELF_POSTS: _round(Vector3(x, top, S[3] - 0.9), 0.35, UPPER_Y - 0.5 - top, "metal")
	art.glass_shelf(S[0], S[1], S[2], S[3], UPPER_Y, SHELF_POSTS)
	art.mirror(MIRROR[0], MIRROR[1], MIRROR[2], MIRROR[3])
	# on the shelf: jars, a vase, perfume, a plant (cover for whoever is up there), along its back; clear along its front
	var jars := [[Vector3(-20.0, UPPER_Y, -66.0), 1.6, 3.6, "jar"], [Vector3(-8.0, UPPER_Y, -66.5), 1.2, 4.8, "perfume"], [Vector3(6.0, UPPER_Y, -65.5), 2.0, 4.2, "plant"], [Vector3(18.0, UPPER_Y, -66.5), 1.3, 3.0, "jar"]]
	for j in jars:   # (the fern: its pot in the way, its fronds not; the perfume: its bottle, then its cap narrower)
		if j[3] == "perfume": _round(j[0], j[1], j[2] * 0.62, "glass"); _round(j[0] + Vector3(0.0, j[2] * 0.62, 0.0), j[1] * 0.66, j[2] * 0.38, "metal")
		else: _round(j[0], j[1], minf(j[2] * 0.42, 3.2) if j[3] == "plant" else j[2], "ceramic" if j[3] == "plant" else "glass")
		art.shelf_thing(j[0], j[1], j[2], j[3])
	# the folded towels stacked up from the vanity's west end to the shelf (16 steps, each a towel or two higher)
	var T := TOWELS; var tn := TOWELS_N
	_steps((T[0] + T[1]) / 2.0, top, T[2], "-z", tn, (UPPER_Y - top) / tn, (T[2] - T[3]) / tn, T[1] - T[0], "cloth")
	art.towel_stairs(T[0], T[1], T[2], T[3], tn, top, UPPER_Y)
	# the tiled ledge east of it: solid round the stairs cut in it from the tub's north rim
	var L := LEDGE; var LS := LEDGE_STAIRS
	solid(L[0], 0.0, L[1], L[2], top, LS[3]); solid(L[0], 0.0, LS[3], LS[0], top, L[3]); solid(LS[1], 0.0, LS[3], L[2], top, L[3])
	solid(LS[0], 0.0, LS[3], LS[1], TUB_Y, LS[2])
	var ln := 12
	_steps((LS[0] + LS[1]) / 2.0, TUB_Y, LS[2], "-z", ln, (top - TUB_Y) / ln, (LS[2] - LS[3]) / ln, LS[1] - LS[0])
	art.ledge(L[0], L[1], L[2], L[3], top, LS, ln)
	# on it: candles, a bath salts jar, a plant in the corner, a stack of towels by the wall (clear by the stairs' top)
	var lt := [[Vector3(62.0, top, -64.0), 2.6, 7.0, "plant"], [Vector3(54.0, top, -66.0), 1.5, 3.4, "salts"], [Vector3(66.0, top, -44.0), 1.2, 2.2, "candle"], [Vector3(66.5, top, -48.5), 0.9, 1.6, "candle"]]
	for j in lt: _round(j[0], j[1], minf(j[2] * 0.42, 3.2) if j[3] == "plant" else j[2], "ceramic"); art.shelf_thing(j[0], j[1], j[2], j[3])   # (the snake plant: its pot in the way, its leaves not)
	solid(38.5, top, -68.0, 45.5, top + 2.6, -62.0, "cloth"); art.towel_pile(Vector3(38.5, top, -68.0), Vector3(45.5, top + 2.6, -62.0))
	# the bath's hot tap on the ledge's face over the tub: its water falls into the bath (it scalds where it falls)
	art.bath_tap(SPOUT, SPLASH)
	tacks.push_back({"x": SPLASH.x, "z": SPLASH.z, "r": 1.9, "y": TUB_FLOOR, "kind": "hot"})
	art.cassette(Vector3(-55.83, 28.67, -HALF))

## west: the linen cupboard and the towel rail on it, the shower and its glass, the tiled bench, the bath caddy across to the
## toilet's wall
func _west() -> void:
	art.region = "west"
	var C := CUPBOARD
	solid(C[0], 0.0, C[1], C[2], UPPER_Y, C[3], "wood")
	art.cupboard(C[0], C[1], C[2], C[3], UPPER_Y)
	# on it: the towel rail along its south edge (towels hung over it, down the shower's back), rolled towels and a basket of
	# flannels along its back (cover), the post the shower hose runs over
	art.towel_rail(Vector3(C[0] + 4.0, UPPER_Y, C[3]), Vector3(C[2] - 3.0, UPPER_Y, C[3]))
	for r in [[Vector3(-65.1, UPPER_Y, -66.6), 0], [Vector3(-62.5, UPPER_Y, -66.6), 1], [Vector3(-63.8, UPPER_Y + 2.25, -66.6), 2], [Vector3(-44.0, UPPER_Y, -66.6), 3]]:   # (two side by side, the third in the groove on them: 1.89.0)
		solid(r[0].x - 1.25, r[0].y, r[0].z - 3.25, r[0].x + 1.25, r[0].y + 2.6, r[0].z + 3.25, "cloth"); art.rolled_towel(r[0], r[1])
	solid(-57.0, UPPER_Y, -68.0, -50.0, UPPER_Y + 3.4, -62.0, "wood"); art.basket_box(Vector3(-57.0, UPPER_Y, -68.0), Vector3(-50.0, UPPER_Y + 3.4, -62.0))
	_round(Vector3(-48.0, UPPER_Y, -29.6), 0.3, 2.3, "metal")
	# the shower: its tray, its drain, the glass screen along its east side (in the way, as glass is), its mixer and riser, the
	# shampoo in a niche
	var Sh := SHOWER
	solid(Sh[0], 0.0, Sh[1], Sh[2], SHOWER_TRAY, Sh[3], "ceramic")
	solid(Sh[2] - 0.35, SHOWER_TRAY, Sh[1], Sh[2], SCREEN_TOP, SCREEN_TO, "glass")
	art.shower(Sh[0], Sh[1], Sh[2], Sh[3], SHOWER_TRAY, SCREEN_TO, SCREEN_TOP)
	# the tiled bench south of it: niches in its face, bottles, a loofah and a little duck on top (cover)
	var B := BENCH
	solid(B[0], 0.0, B[1], B[2], SINK_Y, B[3])
	art.bench(B[0], B[1], B[2], B[3], SINK_Y)
	for b in [[Vector3(-66.5, SINK_Y, 22.5), 1.5, 5.2, 6], [Vector3(-63.0, SINK_Y, 23.0), 1.3, 4.2, 7], [Vector3(-66.0, SINK_Y, 9.5), 1.4, 4.6, 8]]:
		_bottle(b[0], b[1], b[2], b[3])
	_round(Vector3(-56.0, SINK_Y, 22.5), 1.6, 2.6, "cloth"); art.loofah(Vector3(-56.0, SINK_Y, 22.5), 1.6)
	# the bamboo caddy from it across to the toilet's wall (a bridge: its slats, a soap and a candle on it at its far end)
	var K := CADDY
	solid(K[0], SINK_Y - 0.6, K[1], K[2], SINK_Y, K[3], "wood")
	art.caddy(K[0], K[1], K[2], K[3], SINK_Y)

## the middle: the drain, the upturned basin and the soap bars up to it, the soap pump, the stool, the toy boat, the duck, the
## loofah, the hairbrush
func _middle() -> void:
	art.region = "middle"
	# the basin upside down (its sides lean in a little), its top BASIN_Y; its top's collider a little long north, to the pump's
	# shoulder (no gap between them to fall in)
	var Bs := BASIN; var b0 := BASIN_R0 * 0.9; var b1 := BASIN_R1 * 0.9
	solid(Bs.x - b0, 0.0, Bs.z - b0, Bs.x + b0, BASIN_Y - 0.6, Bs.z + b0, "plastic")
	solid(Bs.x - b1, BASIN_Y - 0.6, PUMP.z + PUMP_R * 0.9, Bs.x + b1, BASIN_Y, Bs.z + b1, "plastic")
	art.basin(Bs, BASIN_R0, BASIN_R1, BASIN_Y)
	# the soap bars stacked as steps from the floor up to its west edge
	var Sp := SOAPS; var run: float = (Sp[1] - Sp[0]) / SOAPS_N
	for i in SOAPS_N: solid(Sp[0] + i * run, 0.0, Sp[2], Sp[0] + (i + 1) * run, BASIN_Y / SOAPS_N * (i + 1), Sp[3], "plastic")
	art.soap_steps(Sp[0], Sp[1], Sp[2], Sp[3], SOAPS_N, BASIN_Y)
	# the soap pump beside it: its bottle up to the basin's height, its head (a step up from it) throws you
	var P := PUMP; var pr := PUMP_R * 0.9
	solid(P.x - pr, 0.0, P.z - pr, P.x + pr, BASIN_Y, P.z + pr, "plastic")
	art.pump_bottle(P, PUMP_R, BASIN_Y)
	# the bath stool (open under its seat), a toy sailing boat, a rubber duck, a loofah, a hairbrush (its bristles prick), the
	# bathroom scales by the soap bars
	var St := STOOL
	for lx in [St[0] + 0.5, St[2] - 0.5]:
		for lz in [St[1] + 0.5, St[3] - 0.5]: solid(lx - 0.45, 0.0, lz - 0.45, lx + 0.45, St[4] - 0.5, lz + 0.45, "plastic")
	solid(St[0], St[4] - 0.5, St[1], St[2], St[4], St[3], "plastic"); art.stool(St[0], St[1], St[2], St[3], St[4])
	var bt := Vector3(-11.2, 0.0, 25.6); solid(bt.x - 1.4, 0.0, bt.z - 3.6, bt.x + 1.4, 1.6, bt.z + 1.8, "wood"); solid(bt.x - 0.85, 0.0, bt.z + 1.8, bt.x + 0.85, 1.6, bt.z + 3.6, "wood"); _round(bt + Vector3(0.0, 1.6, 0.4), 0.18, 6.4, "wood"); art.boat(bt)
	var dk := Vector3(22.0, 0.0, 30.0); var dyaw := -2.4; _tiers(dk, [Vector2(0.0, 2.0), Vector2(1.6, 2.3), Vector2(2.6, 1.3)], "plastic"); art.little_duck(dk, 2.4, dyaw)
	var hd := dk + Vector3(sin(dyaw), 0.0, cos(dyaw)) * 0.75; solid(hd.x - 1.08, 2.6, hd.z - 1.08, hd.x + 1.08, 4.6, hd.z + 1.08, "plastic")   # (its head, forward of its middle as it faces)
	_round(Vector3(-14.0, 0.0, -6.0), 1.8, 3.0, "cloth"); art.loofah(Vector3(-14.0, 0.0, -6.0), 1.8)
	var H := HAIRBRUSH
	solid(H.x - 2.2, 0.0, H.z - 1.3, H.x + 2.2, BRISTLES, H.z + 1.3, "plastic"); solid(H.x + 2.2, 0.0, H.z - 0.3, H.x + 6.2, 0.42, H.z + 0.3, "plastic")
	art.hairbrush(H)
	tacks.push_back({"x": H.x, "z": H.z, "r": 1.9, "y": BRISTLES, "kind": "bristle"})
	solid(-29.0, 0.0, -20.0, -23.0, 0.4, -12.0, "plastic"); art.scales(Vector3(-29.0, 0.0, -20.0), Vector3(-23.0, 0.4, -12.0))
	art.drain(DRAIN, DRAIN_TOP)
	art.slick(SLICK)

## east: the bathtub, the bath in it, the podium up its west side, the sponges, what stands on its deck
func _east() -> void:
	art.region = "east"
	var T := TUB; var I := TUB_IN
	solid(I[0], 0.0, I[1], I[2], TUB_FLOOR, I[3])
	solid(T[0], 0.0, T[1], T[2], TUB_Y, I[1]); solid(T[0], 0.0, I[3], T[2], TUB_Y, T[3])
	solid(T[0], 0.0, I[1], I[0], TUB_Y, I[3]); solid(I[2], 0.0, I[1], T[2], TUB_Y, I[3])
	art.tub(T[0], T[1], T[2], T[3], I, TUB_Y, TUB_FLOOR, WATER_Y)
	# the podium of tiled steps up its west side
	var P := PODIUM; var n := 16
	_steps(P[0], 0.0, (P[2] + P[3]) / 2.0, "+x", n, TUB_Y / n, (P[1] - P[0]) / n, P[3] - P[2])
	art.podium(P[0], P[1], P[2], P[3], n, TUB_Y)
	# the sponges: one floating in the bath (inside the duck's round), one on its deck
	for s in [RAFT, DECK_SPONGE]:
		var y0: float = TUB_FLOOR if s == RAFT else TUB_Y
		solid(s[0], y0, s[1], s[2], s[4], s[3], "cloth"); beds.push_back(s); art.sponge(Vector3(s[0], y0, s[1]), Vector3(s[2], s[4], s[3]), s == RAFT)
	# on its deck: bottles, a jar of bath salts, candles, a folded towel, a little duck (clear where the line ends over it)
	var d := [[Vector3(66.5, TUB_Y, -28.0), 1.4, 5.0, 9], [Vector3(66.0, TUB_Y, -24.0), 1.2, 4.0, 10]]
	for b in d: _bottle(b[0], b[1], b[2], b[3])
	for j in [[Vector3(66.5, TUB_Y, 20.0), 1.0, 1.8, "candle"], [Vector3(66.0, TUB_Y, -4.0), 1.6, 3.4, "salts"]]: _round(j[0], j[1], j[2], "ceramic"); art.shelf_thing(j[0], j[1], j[2], j[3])
	solid(64.0, TUB_Y, -14.0, 69.0, TUB_Y + 1.2, -8.0, "cloth"); art.towel_pile(Vector3(64.0, TUB_Y, -14.0), Vector3(69.0, TUB_Y + 1.2, -8.0))
	art.cord_hook(Vector3(HALF, 11.31, -17.93))
	art.steam(STEAM)

## south: the toilet on its wall, the washing machine and the towel ladder up to it, the laundry basket, the bin, slippers,
## the bath mat, the shower's stream and the slick kept for later
func _south() -> void:
	art.region = "south"
	var W := WC_WALL
	solid(W[0], 0.0, W[1], W[2], SINK_Y, W[3])
	art.wc_wall(W[0], W[1], W[2], W[3], SINK_Y)
	var B := WC; var bz: float = (B[1] + B[3]) / 2.0   # (its bowl hung on the wall, open under it: its seat and lid over it)
	for f: Array in WC_FIT: solid(B[0] + float(f[0]), WC_FOOT + float(f[2]), bz - float(f[4]), B[0] + float(f[1]), WC_FOOT + float(f[3]), bz + float(f[4]), "ceramic")
	art.toilet(B[0], B[1], B[2], B[3], WC_FOOT, WC_TOP)
	var lb := Vector3(-8.0, 0.0, 44.0); _round(lb, 1.25, 3.4, "ceramic"); solid(lb.x - 0.28, 3.4, lb.z - 0.28, lb.x + 0.28, 5.6, lb.z + 0.28, "plastic"); art.loo_brush(lb)   # (its pot, its handle up out of it)
	# the washing machine against the south wall, the towel ladder leaning on its west side (its rungs as treads: nothing under
	# its high end), a basket of laundry
	var M := WASHER
	solid(M[0], 0.0, M[1], M[2], SINK_Y, M[3], "metal")
	art.washer(M[0], M[1], M[2], M[3], SINK_Y)
	var L := LADDER; var n := LADDER_N; var run: float = (L[1] - L[0]) / n
	for i in n:
		var t := (i + 1) * SINK_Y / n
		solid(L[0] + i * run, t - 0.45, L[2], L[0] + (i + 1) * run, t, L[3], "wood")
	art.towel_ladder(L[0], L[1], L[2], L[3], n, SINK_Y)
	_bottle(Vector3(52.0, SINK_Y, 64.0), 1.6, 3.8, 11)
	var Bk := BASKET; _tiers(Bk, [Vector2(0.0, BASKET_R * 0.88), Vector2(BASKET_H, BASKET_R)], "wood"); art.laundry(Bk, BASKET_R, BASKET_H)
	_tiers(Vector3(-28.0, 0.0, 61.0), [Vector2(0.0, 1.9), Vector2(5.2, 2.1)], "metal"); art.pedal_bin(Vector3(-28.0, 0.0, 61.0))
	var sl := Vector3(-16.0, 0.0, 63.0); art.slippers(sl)
	for sd: float in [-1.0, 1.0]:   # (each its sole and its strap over its toes: BathArt.slippers)
		var cx := sl.x + 1.75 * sd; solid(cx - 1.3, 0.0, sl.z - 2.65, cx + 1.3, 0.36, sl.z + 2.65, "cloth"); solid(cx - 1.2, 0.36, sl.z - 2.0, cx + 1.2, 0.82, sl.z - 0.5, "cloth")
	art.bath_mat(MAT[0], MAT[1], MAT[2], MAT[3])
	art.door(DOOR[0], DOOR[1], DOOR[2])

## the rubber duck boat going round in the bath (the room's train: one car)
func _train() -> void:
	var lp: Array = loop() if tm == null else tm.mode.train_loop(loop())
	if _skip("train"): train = {"loop": lp, "t": 0.0, "speed": 0.0, "cars": []}; return
	train = {"loop": lp, "t": 0.0, "speed": DUCK_SPEED, "cars": []}
	var n := Node3D.new(); G.add_child(n)
	var body := MeshInstance3D.new(); body.mesh = BathArt.duck(); n.add_child(body)
	train.cars.push_back({"n": n, "body": body, "b": null, "b2": null, "off": 0.0, "pos": Vector3.ZERO, "engine": false, "yaw": 0.0, "wheels": []})

## the catapult, the two lines, the drain's water and the soap pump's head
func _gimmicks() -> void:
	art.region = "gimmicks"
	_catapult(CAT_AT.x, CAT_AT.z, CAT_VEL)
	# the shower hose: from the mixer up over its post on the cupboard, taut down to the bench, its handset lying there; the
	# clothesline: from its cassette on the north wall over the shelf, the vanity and the tub to its hook on the east wall
	_zip(ZIP_WEST[0], ZIP_WEST[1]); art.hose(ZIP_WEST[0], ZIP_WEST[1])
	_zip(ZIP_NORTH[0], ZIP_NORTH[1]); art.clothesline(Vector3(-55.83, 28.67, -HALF + 0.6), Vector3(HALF - 0.4, 11.31, -17.93))
	# the drain's grate (a step) and the water under it; the pump's head (a step up from the basin)
	var D := DRAIN
	solid(D.x - 1.7, 0.0, D.z - 1.7, D.x + 1.7, DRAIN_TOP, D.z + 1.7, "metal")
	pads.push_back({"x": D.x, "z": D.z, "y": DRAIN_TOP, "r": 1.9, "vel": DRAIN_VEL, "kind": "drain"})
	var jet := MeshInstance3D.new(); jet.mesh = BathArt.jet(); jet.position = Vector3(D.x, DRAIN_TOP, D.z); jet.scale = Vector3(1.0, 0.05, 1.0); G.add_child(jet); pad_heads.push_back(jet); _press.push_back(0.0)
	var P := PUMP
	solid(P.x - 1.12, BASIN_Y, P.z - 1.12, P.x + 1.12, PUMP_TOP, P.z + 1.12, "plastic")
	pads.push_back({"x": P.x, "z": P.z, "y": PUMP_TOP, "r": 1.4, "vel": PUMP_VEL, "kind": "pump"})
	var head := MeshInstance3D.new(); head.mesh = BathArt.pump_head(); head.position = Vector3(P.x, BASIN_Y, P.z); G.add_child(head); pad_heads.push_back(head); _press.push_back(0.0)

## a catapult at (x, z), throwing along vel (the room's: CatArt, ToyRoom.in_catapult)
func _catapult(x: float, z: float, vel: Vector3) -> void:
	var B := Transform3D(Basis(Vector3.UP, atan2(vel.x, vel.z)), Vector3(x, 0, z))
	for b: AABB in CatArt.boxes():
		var w := B * b; solid(w.position.x, w.position.y, w.position.z, w.end.x, w.end.y, w.end.z, "wood")
	CatArt.frame(art, B)
	var c := CatArt.rig(G, B); c.merge({"x": x, "z": z, "y": 0.45, "vel": vel}); catapults.push_back(c)

func _zip(a: Vector3, b: Vector3) -> void:
	ziplines.push_back({"a": a, "b": b, "speed": 20.0})

func _loop_at(d: float) -> Array:   # a point d metres along the duck's round, and the heading there
	var lp: Array = train.loop; var n := lp.size(); var total := 0.0; var seg := []
	for i in n: var l: float = (lp[(i + 1) % n] - lp[i]).length(); seg.push_back(l); total += l
	d = fposmod(d, total)
	for i in n:
		if d <= seg[i]: var a: Vector3 = lp[i]; var b: Vector3 = lp[(i + 1) % n]; return [a.lerp(b, d / maxf(seg[i], 0.0001)), atan2(b.x - a.x, b.z - a.z)]
		d -= seg[i]
	return [lp[0], 0.0]

## how far a place in the bath is from the middle of the duck's round (INF where none goes round)
func track_d(x: float, z: float) -> float:
	if train.is_empty() or (train.cars as Array).is_empty(): return INF
	var lp: Array = train.loop; var n := lp.size(); var p := Vector2(x, z); var d := INF
	for i in n:
		var a: Vector3 = lp[i]; var b: Vector3 = lp[(i + 1) % n]
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))))
	return d

## the three ways along the floor a robot of a team mode walks (the guide's: from where you come down to the floor's two
## corners and to the drain), as segments [a, b] on the floor: nothing stands within Match's BOT_BODY of them
const FLOOR_WAYS := [[Vector2(0, 58), Vector2(-36, 44)], [Vector2(0, 58), Vector2(36, 44)], [Vector2(0, 58), Vector2(0, 2)]]
static func off_ways(x: float, z: float, r: float) -> bool:
	for w: Array in FLOOR_WAYS:
		var p := Vector2(x, z)
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, w[0], w[1])) < r: return false
	return true

## wooden toy boxes with health potions in them, as in every other stage: on the floor, the tub's rim and deck, the vanity,
## the ledge, the shower bench, the toilet's wall, the washing machine, the glass shelf and the cupboard; never on a way up or
## down (steps, the catapult, the lines' ends, the drain, the pump), nor in the bath, on the tacks, on the floor's three ways or
## where you come down
const CRATES := 24
func _crates() -> void:
	var R := World.Rng.new(191); var placed: Array = []
	# [up to this share of the draws, y, its places [minx, maxx, minz, maxz] ...]
	var levels := [[0.44, FLOOR_Y, [[-62.0, 62.0, -34.0, 64.0]]], [0.54, TUB_Y, [[64.0, 69.0, -30.0, 22.0], [31.0, 62.0, 23.6, 25.4]]],
		[0.84, SINK_Y, [[-30.0, 34.0, -68.0, -40.0], [48.0, 68.0, -68.0, -48.0], [-68.0, -42.0, 8.0, 24.0], [-21.0, -15.0, 28.0, 44.0], [47.0, 55.0, 60.0, 68.0]]],
		[1.0, UPPER_Y, [[-30.0, 28.0, -68.0, -57.0], [-68.0, -38.0, -68.0, -29.0]]]]
	var keep_off := func(x: float, z: float, y: float) -> bool:
		var near := func(px: float, pz: float, r: float) -> bool: return Vector2(x - px, z - pz).length() < r
		for p: Dictionary in pads:
			if absf(y - float(p.y)) < 1.0 and near.call(p.x, p.z, 4.5): return true
		for t: Dictionary in tacks:
			if absf(y - float(t.y)) < 1.0 and near.call(t.x, t.z, float(t.r) + 2.6): return true
		if y == FLOOR_Y:
			if near.call(CAT_AT.x, CAT_AT.z, 6.0) or near.call(STREAM.x, STREAM.z, 4.0) or near.call(SLICK.x, SLICK.z, 4.0): return true   # the catapult, what is kept for later
			if x > SOAPS[0] - 3.0 and x < SOAPS[1] and z > SOAPS[2] - 2.0 and z < SOAPS[3] + 2.0: return true   # the soap bars' foot
			if x > PODIUM[0] - 4.0 and x < PODIUM[1] and z > PODIUM[2] - 2.0 and z < PODIUM[3] + 2.0: return true   # the podium's
			if x > LADDER[0] - 4.0 and x < LADDER[1] and z > LADDER[2] - 2.0 and z < LADDER[3] + 2.0: return true   # the ladder's
			if x > SHOWER[0] and x < SHOWER[2] and z > SHOWER[1] and z < SHOWER[3] + 2.0: return true   # the shower
			return not off_ways(x, z, 3.0) or near.call(0.0, 58.0, 9.0)   # the floor's three ways, where you come down
		elif y == TUB_Y:
			return near.call(29.5, -4.0, 3.0) or near.call(46.0, -32.5, 3.0) or (z < -31.0 and x > 38.0 and x < 48.0)   # the waypoints, the ledge stairs' foot
		elif y == SINK_Y:
			if near.call(ZIP_WEST[1].x, ZIP_WEST[1].z, 5.0) or near.call(-49.0, 12.0, 5.0) or near.call(0.0, -42.0, 5.0): return true   # the hose's end, where the catapult and the pump bring you
			if near.call(-48.0, 12.0, 3.0) or near.call(-18.0, 42.0, 3.0) or near.call(0.0, -44.0, 3.0): return true   # the waypoints
			if x > TOWELS[0] - 1.0 and x < TOWELS[1] + 2.5 and z > TOWELS[3] and z < TOWELS[2] + 3.0: return true   # the towels' foot
			if x > LEDGE_STAIRS[0] - 2.0 and x < LEDGE_STAIRS[1] + 2.0 and z > -50.0 and z < -40.0: return true   # the ledge stairs' top
			if x < -36.0 and z > 18.0: return true   # the caddy's end
			for b: Vector3 in BOWLS:
				if near.call(b.x, b.z, BOWL_R + 2.0): return true
			return false
		else:
			if near.call(ZIP_WEST[0].x, ZIP_WEST[0].z, 4.5) or near.call(ZIP_NORTH[0].x, ZIP_NORTH[0].z, 4.5) or near.call(-33.0, -56.0, 4.0): return true   # the lines' starts, the towels' top
			return near.call(0.0, -58.0, 3.0) or near.call(-48.0, -27.5, 3.0)   # the waypoints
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
## what the bathroom does each frame: the duck goes round, the water runs, the catapult throws you, the lines carry you, the
## drain's water and the pump throw you, the sponges spring, the hot water scalds and the bristles prick
func update(dt: float, p: Player) -> void:
	_time += dt
	for c in catapults: CatArt.animate(c, dt)
	BathArt.flow(_time)
	_duck(dt, p)
	for i in pad_heads.size():   # (the pump's head goes down as it throws you and springs back; the drain's water leaps up and falls)
		_press[i] = maxf(float(_press[i]) - dt * 1.6, 0.0); var s := float(_press[i]); var h: Node3D = pad_heads[i]
		if pads[i].kind == "pump": h.position.y = BASIN_Y - 0.22 * s * (1.0 if s > 0.75 else s / 0.75)   # (down to its bottle: BathArt.pump_head)
		else: h.scale = Vector3(1.0 + 0.25 * s, 0.05 + 0.12 * sin(_time * 7.0) * 0.1 + 6.0 * s * s, 1.0 + 0.25 * s)
	if riding != null:
		var L: Dictionary = riding.line; var len_: float = (L.b - L.a).length(); riding.t += L.speed * dt / len_
		var q: Vector3 = (L.a as Vector3).lerp(L.b, minf(riding.t, 1.0)); p.pos = q - Vector3(0, p.hang(), 0); p.vel = Vector3.ZERO; p.grounded = false
		if riding.t >= 1.0: p.vel = (L.b - L.a).normalized() * 6.0; riding = null
		return
	for L in ziplines:
		if Vector3(p.pos.x, p.pos.y + 1.0, p.pos.z).distance_to(L.a) < 2.2 and p.since_zip > 1.0: riding = {"line": L, "t": 0.0}; p.since_zip = 0.0; return
	p.since_zip += dt
	if p.grounded:
		for i in pads.size():
			var s: Dictionary = pads[i]
			if absf(p.pos.y - s.y) < 0.2 and Vector2(p.pos.x - s.x, p.pos.z - s.z).length() < s.r:
				var at := Vector3(s.x, s.y, s.z); p.pos.y = s.y; p.launch(s.vel); _press[i] = 1.0
				if s.kind == "pump": Snd.play("pump"); Snd.toy("toy_wpump_home", 0.8, at, 0.8)
				else: Snd.toy("toy_wpour", 0.9, at, 1.25); Snd.toy("toy_boing", 0.5, at, 0.7)
		for c in catapults:
			if ToyRoom.in_catapult(c, p.pos):
				var l: Vector3 = (c.inv as Transform3D) * p.pos
				p.pos = (c.B as Transform3D) * Vector3(0.0, maxf(l.y, float(c.y)), clampf(l.z, -0.9, 1.2)); p.launch(c.vel); Snd.play("swing"); CatArt.fire(c)
	p.jump_mul = 1.0
	for b in beds:
		if absf(p.pos.y - b[4]) < 0.3 and p.pos.x > b[0] and p.pos.x < b[2] and p.pos.z > b[1] and p.pos.z < b[3]: p.jump_mul = 1.18
	# the hot water and the bristles: standing in them slows you and hurts
	p.slow_mul = 1.0; _tack_t -= dt
	for t in tacks:
		if absf(p.pos.y - float(t.get("y", 0.0))) < 0.4 and Vector2(p.pos.x - t.x, p.pos.z - t.z).length() < t.r:
			if p.immune():   # (룬 갑주, 1.102.0: nothing underfoot slows you, and what is hot does not burn you; bristles still prick)
				if t.kind == "hot": continue
			else: p.slow_mul = 0.55
			if _tack_t <= 0.0:
				var at := Vector3(t.x, float(t.get("y", 0.0)), t.z); _tack_t = 0.5; p.hurt(20.0, at, "fire")
				if t.kind == "hot": Snd.toy("toy_can_hiss", 0.6, at, 0.75)
				else: Snd.toy("toy_tack", 0.8, at, 1.1)

## the boxes the duck is, where it floats turned to 'yaw' at 'at': its body (its back on top, where you ride) and its head, as
## the boxes round them along x and z: [minx, minz, maxx, maxz, top]
static func duck_boxes(at: Vector3, yaw: float) -> Array:
	var f := Vector3(sin(yaw), 0.0, cos(yaw)); var out := []
	for part in [[-DUCK_L, HEAD_FROM, DUCK_TOP], [HEAD_FROM, DUCK_L, HEAD_TOP]]:
		var mid := at + f * ((float(part[0]) + float(part[1])) / 2.0); var hl := (float(part[1]) - float(part[0])) / 2.0
		var w := DUCK_W if part[2] == DUCK_TOP else DUCK_W * 0.6
		var hx := hl * absf(f.x) + w * absf(f.z); var hz := hl * absf(f.z) + w * absf(f.x)
		out.push_back([mid.x - hx, mid.z - hz, mid.x + hx, mid.z + hz, float(part[2])])
	return out

## the duck: a platform going round (on its back you go with it and turn as it turns), easing round its corners, bobbing on
## the water; it runs into you and pushes you aside (or scoops you up onto its back), as the room's train does; a squeak now
## and then near it
func _duck(dt: float, p: Player) -> void:
	if train.is_empty(): return
	if not train_hold: train.t += dt * train.speed
	for c in train.cars:
		var at: Array = _loop_at(train.t - c.off); var np: Vector3 = at[0]; var old: Vector3 = c.pos; var R := Player.R
		if old == Vector3.ZERO: c.yaw = at[1]
		var oy := float(c.yaw); var ny := lerp_angle(oy, float(at[1]), 1.0 - exp(-dt * 4.0))
		var on := false
		for b in [c.b, c.b2]:
			if b == null: continue
			var bb: Phys.Box = b
			if p.grounded and absf(p.pos.y - bb.maxy) < 0.12 and p.pos.x > bb.minx - R and p.pos.x < bb.maxx + R and p.pos.z > bb.minz - R and p.pos.z < bb.maxz + R: on = true
		for b in [c.b, c.b2]:
			if b != null: Phys.remove_collider(b)
		var bx := duck_boxes(np, ny)
		c.b = Phys.add_collider(bx[0][0], TUB_Y, bx[0][1], bx[0][2], bx[0][4], bx[0][3], "plastic"); c.b.step = true   # (the flow field ignores them)
		c.b2 = Phys.add_collider(bx[1][0], TUB_Y, bx[1][1], bx[1][2], bx[1][4], bx[1][3], "plastic"); c.b2.step = true
		if on and old != Vector3.ZERO: p.pos = np + Basis(Vector3.UP, ny - oy) * (p.pos - old); p.pos.y = maxf(p.pos.y, TUB_FLOOR)
		else:
			var hit := Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, R, Player.HEIGHT)
			if hit == c.b or hit == c.b2:
				p.pos = Phys.move_xz(p.pos, (np.x - old.x) * 1.5, (np.z - old.z) * 1.5, R, Player.HEIGHT, 0.0)[0]
				var still := Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, R, Player.HEIGHT)
				if still == c.b: p.pos.y = DUCK_TOP + 0.01
				elif still == c.b2:   # (the head: aside, out of its way)
					var side := Vector3(cos(ny), 0.0, -sin(ny)); var s := signf(side.dot(p.pos - np)) if absf(side.dot(p.pos - np)) > 0.01 else 1.0
					p.pos = Phys.move_xz(p.pos, side.x * s * 1.2, side.z * s * 1.2, R, Player.HEIGHT, 0.0)[0]
		c.pos = np; c.yaw = ny
		var n3: Node3D = c.n; n3.position = Vector3(np.x, np.y + 0.06 * sin(_time * 1.9), np.z); n3.rotation = Vector3(0.025 * sin(_time * 1.3), ny, 0.03 * sin(_time * 1.7 + 0.6))
	_hum_t -= dt
	if _hum_t <= 0.0 and not (train.cars as Array).is_empty():
		_hum_t = 4.0; var vp: Vector3 = train.cars[0].pos
		if vp.distance_to(p.pos) < 30.0 and not train_hold: Snd.toy("toy_squeak", 0.35, vp, 0.55)
