class_name ToyYard
extends RefCounted
## Stage 5-2's place, the yard (1.88.0, B-81: the owner's guide, "야르 07 — 장난감 세계 신규 맵(마당 1단계) 제작 지시서", and
## "스테이지5-2야. 최고화질 3d 모델링과 최고화질 그래픽으로만들어."): a back garden at a toy's size, made the room's way
## (ToyRoom) and the kitchen's (ToyKitchen): what stands in the way, the gimmicks, the toy truck and the crates here, every
## piece drawn by YardArt where it stands. Five parts, as the guide lays them out:
##  north: the brick wall and the potting bench along it, its top at SHELF_Y (21): pots at its back, sacks, pot stacks, a
##    watering can and the hose reel underneath (dark: the march's hiding place, as under the bunk bed); a clothesline and a
##    hose from the wall down to the deck and the shed (the two ziplines);
##  west: the wooden deck at DECK_Y (10.5), open underneath (the second hiding place), its stairs down to the lawn, stacked
##    paving slabs up to the bench, a child's picnic table and its parasol, a cushion (a springier jump);
##  the middle: the stone terrace at STONE_Y (4) round the pool and its fountain (two bowls: you can stand in the lower), two
##    flights of steps up from the lawn, a bridge of floating treads from it up to the deck; a catapult on the lawn that
##    throws you onto the deck, toadstools to bounce on, the big upturned pot before the bench with one on top;
##  east: the tool shed (its lid at 10.5) with a cleated plank up its west side and another from its lid to the bench, the
##    raised vegetable bed (its soil at 4) with the climbing roses in it (their thorns hurt: tacks), a plant stand up to it,
##    stacked bricks from it to the shed;
##  south: the lawn, the house's back wall, the sandbox, and the toy dump truck going round its worn track (the room's train:
##    a platform that moves, and runs into you).
## Where these differ from the guide's numbers, so that you land where you mean to: the east hose ends over the shed's lid
## (50, 12.5, -10), not (50, 12.5, 14), over the vegetable bed; the way up the middle of the bench is a toadstool on the
## floor onto the big pot (its top at the deck's height) and one on the pot onto the bench (the guide's "선반 중간 발판"),
## not one on the terrace's stone; the cushion and the kneeling pad are as high as a step (you could not jump onto anything
## higher); the truck's sand, where you ride, is a jump up from the lawn.

const HALF := 70.0
const WALL_H := 46.0
const FLOOR_Y := 0.0
const STONE_Y := 4.0
const DECK_Y := 10.5
const SHELF_Y := 21.0
## the tactical map's names, where they are
const NAMES := [["담장 선반", 0.0, -58.0], ["원목 데크", -50.0, -6.0], ["중앙 분수", 0.0, -2.0], ["텃밭 창고", 50.0, -8.0], ["잔디 마당", 0.0, 48.0]]
## the toy truck's round (the room's TRAIN: its corners in the order it goes; it turns them on arcs TURN_R round, loop())
const TRAIN := [Vector3(-42, 0, 26), Vector3(42, 0, 26), Vector3(42, 0, 62), Vector3(-42, 0, 62)]
const TURN_R := 8.0
## the two lines you slide down: the clothesline from the wall over the bench to the deck, the hose from the wall to the shed's lid
const ZIP_WEST := [Vector3(-54, SHELF_Y + 2.0, -52), Vector3(-46, DECK_Y + 2.0, 10)]
const ZIP_EAST := [Vector3(38, SHELF_Y + 2.0, -52), Vector3(50, DECK_Y + 2.0, -10)]

# ---------- where the yard's pieces stand (YardArt draws them there) ----------
const BENCH := [-HALF, -HALF, HALF, -50.0]       # the potting bench: [minx, minz, maxx, maxz], its top SHELF_Y - 1 .. SHELF_Y
const BENCH_LEGS := [-67.0, -45.0, -23.0, 0.0, 23.0, 45.0, 67.0]
const DECK := [-HALF, -30.0, -30.0, 20.0]        # the deck: its boards DECK_Y - 0.5 .. DECK_Y, on posts
const DECK_POSTS_X := [-67.0, -55.0, -43.0, -31.0]
const DECK_POSTS_Z := [-28.0, -16.0, -4.0, 8.0, 18.0]
const DECK_STAIRS := [-70.0, -60.0, 20.0, 35.75]  # its stairs down to the lawn: x from, to, z from (the deck's edge), to (their foot): up
## against the fence, as the slabs are (nothing drawn between them and it)
const SLABS := [-70.0, -62.0, -30.0, -50.0]      # the paving slabs stacked up from the deck to the bench: x from, to, z from, to
const TABLE := [-66.0, -24.0, -54.0, -12.0]      # the picnic table on the deck (with its benches), its top TABLE_TOP
const TABLE_TOP := 18.5
const PARASOL := Vector3(-60.0, DECK_Y, -18.0)   # its parasol's foot (through the table's middle), its canopy PARASOL_R round at 28..31
const PARASOL_R := 8.0
const TERRACE_Y := STONE_Y
## the terrace's octagon: from (±8, -6) and (±11, -3) to (±11, 13) and (±8, 16) (stepped in half metres where it is cut)
const TERRACE := [8.0, -6.0, 11.0, 16.0]          # [half width at its ends, its north edge, half width at its middle, its south edge]
const POOL := [-5.0, 0.0, 5.0, 10.0]             # the pool inside its kerb, the kerb KERB_T thick, KERB_H over the terrace
const KERB_T := 0.6
const KERB_H := 0.9
const FOUNTAIN := Vector3(0.0, STONE_Y, 5.0)     # its column's foot
const BOWL := [4.5, 9.6, 10.5]                   # the lower bowl: its radius, its foot, where you stand in it
const BOWL_TOP := [2.4, 14.4, 15.0]              # the upper bowl: radius, foot, its lip
const BRIDGE := [-11.0, -30.0, -2.0, 6.0]        # the bridge from the terrace up to the deck: x from, to, z from, to (13 treads)
const BRIDGE_N := 13
const MID_POT := Vector3(0.0, 0.0, -43.0)        # the big pot upside down before the bench: its rim POT_RIM round at the foot,
const POT_RIM := 4.0                             # its base POT_TOP round at DECK_Y
const POT_TOP := 3.4
const SHED := [38.0, -30.0, 64.0, -2.0]          # the tool shed: its lid at DECK_Y
const RAMP := [32.0, 38.0, -4.0, -26.0]          # the cleated plank up its west side: x from, to, its foot's z, its top's z
const LADDER := [56.0, 62.0, -30.0, -50.0]       # the plank from its lid to the bench: x from, to, z from, to
const BED := [32.0, 6.0, 68.0, 22.0]             # the raised vegetable bed: its soil at STONE_Y, its frame BED_RIM over it
const BED_RIM := 0.4
const BED_T := 0.6
const ROSES := [Vector2(62, 10), Vector2(62, 18), Vector2(36, 10)]
const ROSE_R := 2.2
const STAND := [56.0, 60.0, 33.2, 22.0]          # the plant stand up to the bed: x from, to, its foot's z, its top's z (8 treads)
const STAND_N := 8
const BRICKS_AT := [40.0, 46.0, 6.0, -2.0]       # the bricks stacked as steps from the bed to the shed: x from, to, z from, to (13)
const BRICKS_N := 13
const SANDBOX := [-66.0, 42.0, -48.0, 62.0]      # the sandbox: its rim SAND_RIM high (0.6 thick), its sand SAND_Y
const SAND_RIM := 0.5
const SAND_Y := 0.3
const CUSHION := [-67.0, 2.0, -59.0, 10.0, DECK_Y + 0.5]   # [minx, minz, maxx, maxz, top]: beds
const KNEELER := [10.0, 32.0, 18.0, 38.0, 0.5]
## the toadstools you bounce on: [x, its foot's y, z, how fast up]: by the deck up onto it, on the terrace up into the fountain's
## bowl, before the bench up onto the upturned pot and from its top up onto the bench (23.5: from it standing still, then
## forward, you still come down on the bench; at 21.4 you fell short of its front)
const PADS := [[-26.0, 0.0, 12.0, 21.0], [7.5, STONE_Y, 11.5, 17.4], [-7.0, 0.0, -40.0, 21.0], [0.0, DECK_Y, -43.0, 23.5]]
const CAT_AT := Vector3(-16.0, 0.0, 16.0)        # the catapult on the lawn by the terrace, throwing west onto the deck
const CAT_VEL := Vector3(-15.0, 24.03, 0.0)      # (2 s up over the deck's edge at 14.6, down on it at (-46, 10.5, 16), past the
                                                 # clothesline's post; straight west, so its frame stands square: its boards' boxes
                                                 # are its boards)
const DOOR := [-8.0, 8.0, 33.0]                  # the back door in the house's wall: x from, to, its head (drawn: shut)
const STOOP := [-10.0, 66.0, 10.0, 70.0, 0.5]    # the step before it [minx, minz, maxx, maxz, top]
## the truck (its front +z, its foot at 0): TRUCK_L either way along it, TRUCK_W either side; its cab from CAB_FROM on to its
## front, its top CAB_TOP; the tipper behind it, the sand in it SAND_TOP (where you ride: a jump up from the lawn)
const TRUCK_L := 3.6
const TRUCK_W := 2.0
const CAB_FROM := 1.2
const CAB_TOP := 2.6
const SAND_TOP := 1.0
const TRUCK_SPEED := 5.0
## for later (the guide's 3단계: kept clear now, drawn but doing nothing yet): the sprinkler on the lawn, the leaf pile you
## could hide in, the sandbox's sand slowing you
const SPRINKLER := Vector3(22.0, 0.0, 40.0)
const LEAF_PILE := Vector3(-20.0, 0.0, -40.0)

## under the deck or under the bench, in the shade: the march's quiet verse there (ToyRoom.hiding), as under the bunk bed
static func under_cover(p: Vector3) -> bool:
	if p.x > DECK[0] and p.x < DECK[2] and p.z > DECK[1] and p.z < DECK[3] and p.y < DECK_Y - 1.5: return true
	return p.z < BENCH[3] and p.y < SHELF_Y - 2.0

## the truck's round: TRAIN's corners turned on arcs TURN_R round (each 7 points), in the order it goes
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
	["lawn", -70.0, -50.0, 70.0, 70.0, "8cc56a"], ["bench", -70.0, -70.0, 70.0, -50.0, "b98a5a"], ["deck", -70.0, -30.0, -30.0, 20.0, "c99560"],
	["stairs", -70.0, 20.0, -60.0, 35.75, "a8784a"], ["slabs", -70.0, -50.0, -62.0, -30.0, "9aa0a6"], ["terrace", -11.0, -6.0, 11.0, 16.0, "c9c2b4"],
	["pool", -5.0, 0.0, 5.0, 10.0, "6fb3d9"], ["bridge", -30.0, -2.0, -11.0, 6.0, "b98a5a"], ["pot", -4.0, -47.0, 4.0, -39.0, "d07a4a"],
	["shed", 38.0, -30.0, 64.0, -2.0, "7d6a55"], ["ramp", 32.0, -26.0, 38.0, -4.0, "b98a5a"], ["plank", 56.0, -50.0, 62.0, -30.0, "b98a5a"],
	["bed", 32.0, 6.0, 68.0, 22.0, "7a5a3a"], ["bricks", 40.0, -2.0, 46.0, 6.0, "b5533c"], ["stand", 56.0, 22.0, 60.0, 33.2, "b98a5a"],
	["roses", 58.0, 8.0, 66.0, 20.0, "d23a4a"], ["sandbox", -66.0, 42.0, -48.0, 62.0, "e8d39a"], ["house", -70.0, 66.0, 70.0, 70.0, "cfc6b8"],
]

var world: World
var G: Node3D
var parts: Array = []            # a team mode's boxes to merge into one mesh: [sx, sy, sz, x, y, z, colour] (none here: the sweep alone)
var pads: Array = []             # the toadstools: {x, z, y, r, vy}
var catapults: Array = []        # {x, z, y, vel, and CatArt.rig's}
var ziplines: Array = []         # {a, b, speed}
var tacks: Array = []            # the roses' thorns: {x, z, r, y} (in the bed: you are in them at its soil's height)
var beds: Array = []             # the cushion and the kneeling pad: [minx, minz, maxx, maxz, y]
var pillows: Array = []          # (ToyRoom's pillows: none here)
var train: Dictionary = {}       # the truck, as the room's train: {loop, t, speed, cars: [{n, b, b2, off, pos, engine, yaw, wheels}]}
var riding = null                # the line you are sliding down: {line, t}
var tm = null                    # the team mode played here (ToyMatch), or null for the sweep (1.88.0: the sweep alone)
var train_hold := false          # (a team mode's: the truck keeps still)
var art: YardArt
var pad_caps: Array = []         # the toadstools' caps, squashing as you bounce (Node3D, by pads)
var _squash: Array = []
var _tack_t := 0.0
var _time := 0.0
var _hum_t := 0.0

func _skip(what: String) -> bool: return tm != null and tm.mode.skips(what)

# ---------- building helpers (as ToyKitchen's) ----------
func solid(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, kind := "concrete") -> Phys.Box:
	return Phys.add_collider(x0, y0, z0, x1, y1, z1, kind)
## a round thing's collider, as ToyRoom's cyl() makes it: its foot at 'at', r round, h high
func _round(at: Vector3, r: float, h: float, kind := "concrete") -> void: Phys.add_collider(at.x - r * 0.9, at.y, at.z - r * 0.9, at.x + r * 0.9, at.y + h, at.z + r * 0.9, kind)
## a round thing's collider in tiers as it narrows or widens (a pot, a bucket, a sand castle): rings [Vector2(y over its foot,
## radius), ...] from its foot up, each tier between two rings 0.9 of their mean radius round (as _round)
func _tiers(at: Vector3, rings: Array, kind := "concrete") -> void:
	for i in rings.size() - 1:
		var a: Vector2 = rings[i]; var b: Vector2 = rings[i + 1]; var r := 0.45 * (a.y + b.y)
		Phys.add_collider(at.x - r, at.y + a.x, at.z - r, at.x + r, at.y + b.x, at.z + r, kind)
## a rounded bush's collider in n tiers, as it swells and narrows: an egg R round and V up and down from its middle cy over its
## foot, from y0 to y1 over its foot (each tier 0.9 of its width at the tier's middle)
func _bush(at: Vector3, cy: float, R: float, V: float, y0: float, y1: float, n: int, kind := "concrete") -> void:
	for i in n:
		var a := lerpf(y0, y1, float(i) / n); var b := lerpf(y0, y1, float(i + 1) / n); var m := (a + b) / 2.0
		var r := 0.9 * R * sqrt(maxf(1.0 - pow((m - cy) / V, 2.0), 0.0))
		Phys.add_collider(at.x - r, at.y + a, at.z - r, at.x + r, at.y + b, at.z + r, kind)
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
## treads with nothing under them (a plank's cleats, a bridge's): n of 'rise' each 'run' deep along z (dir "-z" or "+z") from
## z0 at y0, x0 to x1, each 'thick' thick
func _treads(x0: float, x1: float, z0: float, dir: float, y0: float, n: int, rise: float, run: float, thick: float, kind := "wood") -> void:
	for i in n:
		var top := y0 + (i + 1) * rise; var za := z0 + dir * i * run; var zb := z0 + dir * (i + 1) * run
		solid(x0, top - thick, minf(za, zb), x1, top, maxf(za, zb), kind)

# ---------- the yard ----------
func build(w: World, group: Node3D) -> void:
	world = w; G = group; ToyRoom.rug_on = false; RoomArt.use("yard"); art = YardArt.new(); pillows.clear(); pad_caps.clear(); _squash.clear()
	Phys.set_world_size(HALF); Phys.set_nav(150, 1.0)
	# the lawn, the brick wall (north), the fences (west, east), the house's back wall (south), and what is seen over them (YardArt);
	# the walls stand in the way, as the room's; their footings a shot meets
	art.yard_shell()
	for wl in [[-HALF - 1.0, -HALF, -HALF, HALF], [HALF, -HALF, HALF + 1.0, HALF], [-HALF, -HALF - 1.0, HALF, -HALF], [-HALF, HALF, HALF, HALF + 1.0]]:
		solid(wl[0], 0, wl[1], wl[2], WALL_H, wl[3])
	solid(STOOP[0], 0.0, STOOP[1], STOOP[2], STOOP[4], STOOP[3])
	_north(); _west(); _middle(); _east(); _south(); _train(); _gimmicks()
	if tm != null: tm.mode.build_room(self); tm.build_graph()   # (a team mode's own things, then the ways its toys walk)
	art.flush(G)
	_crates()
	Phys.index_colliders(); Phys.build_nav()
	world.start = {"x": 0.0, "z": 58.0, "yaw": 0.0} if tm == null else tm.mode.start(); world.spawns.clear()

## north: the potting bench along the wall, what is stored under it, the pots along its back, the hose reel and the tap the
## clothesline and the hose are tied to
func _north() -> void:
	art.region = "north"
	var B := BENCH; var top := SHELF_Y
	solid(B[0], top - 1.0, B[1], B[2], top, B[3], "wood")
	for x: float in BENCH_LEGS:
		var x0 := clampf(x - 0.8, -HALF, HALF - 1.6); var x1 := x0 + 1.6
		solid(x0, 0.0, B[3] - 1.6, x1, top - 1.0, B[3], "wood"); solid(x0, 0.0, B[1], x1, top - 1.0, B[1] + 1.6, "wood")
	art.bench(B[0], B[1], B[2], B[3], top - 1.0, top, BENCH_LEGS)
	# under it: sacks of compost and bark, stacks of pots, a watering can, the hose reel, a bag of bulbs; room left to walk
	# between them along its front (behind the legs)
	for s in [[-63.0, -68.0, -55.0, -61.0, 4.6, 0], [-54.0, -68.5, -47.0, -62.0, 3.8, 1], [12.0, -68.0, 20.0, -61.5, 4.2, 2]]:
		solid(s[0], 0.0, s[1], s[2], s[4], s[3], "cloth"); art.sack(Vector3(s[0], 0.0, s[1]), Vector3(s[2], s[4], s[3]), s[5])
	for p in [[Vector3(-32.0, 0.0, -64.0), 2.2, 7], [Vector3(-27.0, 0.0, -61.0), 1.7, 4], [Vector3(31.0, 0.0, -63.0), 2.0, 6]]:
		_round(p[0], p[1], 0.62 * p[2] + 0.5); art.pot_stack(p[0], p[1], p[2])
	var can := Vector3(-8.0, 0.0, -62.0); _round(can - Vector3(0.6, 0.0, 0.0), 1.45, 3.15, "metal"); art.watering_can(can, 1.0, 0.0)   # (its drum: its handles and spout thin)
	var reel := Vector3(52.0, 0.0, -63.0); solid(reel.x - 1.45, 0.0, reel.z - 2.3, reel.x + 1.45, 5.7, reel.z + 2.3, "plastic"); art.hose_reel(reel, 3.0)   # (its discs, the hose on its drum)
	# on its top: pots of flowers and herbs along its back (cover), a few along its front, none on the way along its middle
	# (z -56) nor where the slabs, the plank and the toadstool bring you up, nor by the lines' ends
	var pots := [[-61.0, -65.0, 2.6, 4.2, "geranium"], [-41.0, -65.5, 3.0, 4.8, "lavender"], [-28.0, -66.0, 2.2, 3.6, "herbs"], [-14.0, -65.0, 2.8, 4.4, "fern"],
		[11.0, -65.5, 2.4, 3.8, "marigold"], [24.0, -66.0, 3.0, 5.0, "geranium"], [50.0, -65.0, 2.6, 4.2, "succulent"], [64.0, -65.5, 2.2, 3.6, "herbs"],
		[-33.0, -52.6, 1.4, 2.4, "succulent"], [18.0, -52.7, 1.5, 2.6, "marigold"]]
	for i in pots.size():
		var p: Array = pots[i]; var at := Vector3(p[0], top, p[1])
		_tiers(at, [Vector2(0.0, 0.74 * p[2]), Vector2(0.5 * p[3], 0.86 * p[2]), Vector2(p[3], p[2])]); art.pot(at, p[2], p[3], i, p[4])   # (narrower at its foot)
	art.line_hook(Vector3(-56.3, 26.05, -HALF)); art.tap(Vector3(32.86, 27.5, -HALF))

## west: the deck on its posts, its stairs down to the lawn, the slabs stacked up to the bench, the picnic table, its parasol,
## the cushion
func _west() -> void:
	art.region = "west"
	var D := DECK
	solid(D[0], DECK_Y - 0.5, D[1], D[2], DECK_Y, D[3], "wood")
	for x: float in DECK_POSTS_X:
		for z: float in DECK_POSTS_Z: solid(x - 0.7, 0.0, z - 0.7, x + 0.7, DECK_Y - 2.9, z + 0.7, "wood")
	for z: float in DECK_POSTS_Z: solid(D[0] + 0.1, DECK_Y - 2.9, z - 0.6, D[2] - 0.2, DECK_Y - 1.7, z + 0.6, "wood")   # (the beams over them)
	art.deck(D[0], D[1], D[2], D[3], DECK_Y, DECK_POSTS_X, DECK_POSTS_Z)
	# its stairs south to the lawn (boxed in, risers and all)
	var S := DECK_STAIRS; var n := 21
	_steps((S[0] + S[1]) / 2.0, 0.0, S[3], "-z", n, DECK_Y / n, (S[3] - S[2]) / n, S[1] - S[0], "wood")
	art.deck_stairs(S[0], S[1], S[2], S[3], n, DECK_Y)
	# the slabs stacked from its north edge up to the bench, on a pier of bricks as high as the deck
	var L := SLABS; var m := 21; var run: float = (L[2] - L[3]) / m; var rise := (SHELF_Y - DECK_Y) / m
	for i in m: solid(L[0], 0.0, L[2] - (i + 1) * run, L[1], DECK_Y + (i + 1) * rise, L[2] - i * run)
	art.slab_stairs(L[0], L[1], L[2], L[3], m, DECK_Y, rise)
	# the picnic table: its top and its benches on two A-frames (their legs as posts: room to go under the table between them)
	var T := TABLE; var tz: float = (T[1] + T[3]) / 2.0
	solid(T[0], TABLE_TOP - 0.7, tz - 3.0, T[2], TABLE_TOP, tz + 3.0, "wood")
	for sz in [-1.0, 1.0]:
		var z0: float = tz + sz * 3.6; var z1: float = tz + sz * 6.0
		solid(T[0], 14.6, minf(z0, z1), T[2], 15.2, maxf(z0, z1), "wood")
	for fx in [T[0] + 1.0, T[2] - 1.0]:
		for sz in [-1.0, 1.0]:   # (each leg slants in from the deck to the top's bearer: seven short boxes up along it)
			for j in 7:
				var ya := lerpf(DECK_Y, TABLE_TOP - 0.7, j / 7.0); var yb := lerpf(DECK_Y, TABLE_TOP - 0.7, (j + 1) / 7.0)
				var za: float = tz + sz * lerpf(5.2, 1.8, j / 7.0); var zb: float = tz + sz * lerpf(5.2, 1.8, (j + 1) / 7.0)
				solid(fx - 0.45, ya, minf(za, zb) - 0.25, fx + 0.45, yb, maxf(za, zb) + 0.25, "wood")
	art.picnic_table(T[0], T[1], T[2], T[3], TABLE_TOP)
	var P := PARASOL; _round(P, 0.35, 31.7 - DECK_Y, "metal")   # (its pole up to its finial; its canopy, out of reach overhead, stands in no one's way)
	art.parasol(P, PARASOL_R, 28.0, 31.2)
	var C := CUSHION
	solid(C[0], DECK_Y, C[1], C[2], C[4], C[3], "cloth"); beds.push_back(C); art.cushion_bed(Vector3(C[0], DECK_Y, C[1]), Vector3(C[2], C[4], C[3]))
	# the post the clothesline is tied down to, on the deck past where it lets you go
	_round(Vector3(-45.42, DECK_Y, 14.5), 0.4, 1.5, "wood"); art.line_post(Vector3(-45.42, DECK_Y, 14.5), 1.5)
	art.planter(Vector3(-36.0, DECK_Y, -25.0), 2.4, 3.4); _round(Vector3(-36.0, DECK_Y, -25.0), 2.4, 3.4)

## the middle: the terrace round the pool and its fountain, its steps up from the lawn, the bridge up to the deck, the big
## pot before the bench
func _middle() -> void:
	art.region = "middle"
	var hw: float = TERRACE[0]; var n0: float = TERRACE[1]; var hm: float = TERRACE[2]; var s0: float = TERRACE[3]
	var cut := hm - hw
	for k in int(cut / 0.5) + 1:   # (its cut corners in half-metre steps)
		var h := hw + 0.5 * k; solid(-h, 0.0, n0 + 0.5 * k, h, TERRACE_Y, s0 - 0.5 * k)
	art.terrace(hw, n0, hm, s0, TERRACE_Y)
	# two flights of steps up its south side, the lawn between them
	for sx in [-5.5, 5.5]: _steps(sx, 0.0, s0 + 4.0, "-z", 8, TERRACE_Y / 8.0, 0.5, 5.0)
	art.stone_steps(-8.0, -3.0, s0, s0 + 4.0, 8, TERRACE_Y); art.stone_steps(3.0, 8.0, s0, s0 + 4.0, 8, TERRACE_Y)
	# the pool's kerb, the fountain's column and its two bowls (you can stand in the lower, its water round your feet)
	var P := POOL; var t := KERB_T; var y := TERRACE_Y; var kh := y + KERB_H
	solid(P[0] - t, y, P[1] - t, P[2] + t, kh, P[1]); solid(P[0] - t, y, P[3], P[2] + t, kh, P[3] + t)
	solid(P[0] - t, y, P[1], P[0], kh, P[3]); solid(P[2], y, P[1], P[2] + t, kh, P[3])
	var F := FOUNTAIN
	_round(F, 1.2, BOWL[1] - F.y); var br: float = BOWL[0] * 0.9
	solid(F.x - br, BOWL[1], F.z - br, F.x + br, BOWL[2], F.z + br)
	_round(Vector3(F.x, BOWL[2], F.z), 0.6, BOWL_TOP[1] - BOWL[2]); var tr: float = BOWL_TOP[0] * 0.9
	solid(F.x - tr, BOWL_TOP[1], F.z - tr, F.x + tr, BOWL_TOP[2], F.z + tr)
	_round(Vector3(F.x, BOWL_TOP[2], F.z), 0.5, 2.5)   # (its finial: the jet over it is water)
	art.pool(P[0], P[1], P[2], P[3], y, KERB_T, KERB_H); art.fountain(F, BOWL, BOWL_TOP)
	# the bridge: floating treads on two stringers, from the terrace's west edge up to the deck's east edge; its posts outside them
	var R := BRIDGE; var run: float = (R[0] - R[1]) / BRIDGE_N; var rise := (DECK_Y - TERRACE_Y) / BRIDGE_N
	for i in BRIDGE_N:
		var top := TERRACE_Y + (i + 1) * rise
		solid(R[0] - (i + 1) * run, top - 0.6, R[2], R[0] - i * run, top, R[3], "wood")
	for px in [-22.0, -29.5]:
		var under: float = TERRACE_Y + rise * (R[0] - px) / run - 1.3
		for pz in [R[2] + 0.5, R[3] - 0.5]: solid(px - 0.35, 0.0, pz - 0.35, px + 0.35, under - 0.5, pz + 0.35, "wood")
	art.bridge(R[0], R[1], R[2], R[3], BRIDGE_N, TERRACE_Y, DECK_Y)
	# the big pot upside down before the bench (its rim wider at its foot, as it stands)
	var M := MID_POT
	solid(M.x - POT_RIM * 0.86, 0.0, M.z - POT_RIM * 0.86, M.x + POT_RIM * 0.86, DECK_Y * 0.5, M.z + POT_RIM * 0.86)
	solid(M.x - POT_TOP * 0.9, DECK_Y * 0.5, M.z - POT_TOP * 0.9, M.x + POT_TOP * 0.9, DECK_Y, M.z + POT_TOP * 0.9)
	art.big_pot(M, POT_RIM, POT_TOP, DECK_Y)

## east: the tool shed, the plank up its side and the one from its lid to the bench, the vegetable bed and its roses, the plant
## stand up to it, the bricks from it to the shed
func _east() -> void:
	art.region = "east"
	var S := SHED
	solid(S[0], 0.0, S[1], S[2], DECK_Y, S[3], "wood")
	art.shed(S[0], S[1], S[2], S[3], DECK_Y)
	# the cleated plank up its west side: its cleats as treads (nothing under its high end), the board drawn through them
	var R := RAMP; var n := 21
	_treads(R[0], R[1], R[2], -1.0, 0.0, n, DECK_Y / n, (R[2] - R[3]) / n, 0.6)
	art.cleat_plank(R[0], R[1], R[2], R[3], 0.0, DECK_Y, n)
	var L := LADDER
	_treads(L[0], L[1], L[2], -1.0, DECK_Y, n, (SHELF_Y - DECK_Y) / n, (L[2] - L[3]) / n, 0.6)
	art.cleat_plank(L[0], L[1], L[2], L[3], DECK_Y, SHELF_Y, n)
	# on its lid: a seed tray and a trowel at its back (the hose comes down on its middle)
	solid(58.0, DECK_Y, -27.5, 63.0, DECK_Y + 0.9, -21.0, "plastic"); art.seed_tray(Vector3(58.0, DECK_Y, -27.5), Vector3(63.0, DECK_Y + 0.9, -21.0))
	art.trowel(Vector3(42.0, DECK_Y, -27.0), Vector3(1, 0, 0.2))
	# the raised bed: its soil, its frame of boards a little over it (a step), the vegetables in rows (the tomatoes' canes in the
	# way), the roses in it
	var B := BED; var bt := BED_T; var rim := STONE_Y + BED_RIM
	solid(B[0] + bt, 0.0, B[1] + bt, B[2] - bt, STONE_Y, B[3] - bt)
	solid(B[0], 0.0, B[1], B[2], rim, B[1] + bt, "wood"); solid(B[0], 0.0, B[3] - bt, B[2], rim, B[3], "wood")
	solid(B[0], 0.0, B[1] + bt, B[0] + bt, rim, B[3] - bt, "wood"); solid(B[2] - bt, 0.0, B[1] + bt, B[2], rim, B[3] - bt, "wood")
	art.veg_bed(B[0], B[1], B[2], B[3], STONE_Y, rim, BED_T)
	for c in [Vector3(52.0, STONE_Y, 10.0), Vector3(52.0, STONE_Y, 18.0)]: _round(c, 0.24, 9.0, "wood")   # (the cane: its leaves give)
	art.tomatoes([Vector3(52.0, STONE_Y, 10.0), Vector3(52.0, STONE_Y, 18.0)], 9.0)
	for r: Vector2 in ROSES: tacks.push_back({"x": r.x, "z": r.y, "r": ROSE_R, "y": STONE_Y})
	art.roses(ROSES, ROSE_R, STONE_Y)
	# the plant stand: eight treads up from the lawn to the bed's south side, a little pot at the east end of each
	var T := STAND; var sr: float = (T[2] - T[3]) / STAND_N
	_treads(T[0], T[1], T[2], -1.0, 0.0, STAND_N, STONE_Y / STAND_N, sr, 0.45)
	for i in STAND_N: _round(Vector3(T[1] - 0.75, STONE_Y / STAND_N * (i + 1), T[2] - (i + 0.5) * sr), 0.55, 1.1)
	art.plant_stand(T[0], T[1], T[2], T[3], STAND_N, STONE_Y)
	# the bricks stacked as steps from the bed's north side up to the shed's lid
	var K := BRICKS_AT; var kr: float = (K[2] - K[3]) / BRICKS_N
	for i in BRICKS_N: solid(K[0], 0.0, K[2] - (i + 1) * kr, K[1], STONE_Y + (i + 1) * (DECK_Y - STONE_Y) / BRICKS_N, K[2] - i * kr)
	art.brick_steps(K[0], K[1], K[2], K[3], BRICKS_N, STONE_Y, DECK_Y)

## south: the house's back step, the sandbox, the kneeling pad, the sprinkler and the leaf pile (for later), the shrubs
func _south() -> void:
	art.region = "south"
	var Q := SANDBOX; var t := 0.6
	solid(Q[0], 0.0, Q[1], Q[2], SAND_RIM, Q[1] + t, "wood"); solid(Q[0], 0.0, Q[3] - t, Q[2], SAND_RIM, Q[3], "wood")
	solid(Q[0], 0.0, Q[1] + t, Q[0] + t, SAND_RIM, Q[3] - t, "wood"); solid(Q[2] - t, 0.0, Q[1] + t, Q[2], SAND_RIM, Q[3] - t, "wood")
	solid(Q[0] + t, 0.0, Q[1] + t, Q[2] - t, SAND_Y, Q[3] - t, "dirt")
	art.sandbox(Q[0], Q[1], Q[2], Q[3], SAND_RIM, SAND_Y)
	_tiers(Vector3(-58.5, SAND_Y, 51.5), [Vector2(0.0, 1.33), Vector2(1.7, 1.53), Vector2(3.4, 1.76)], "plastic"); art.bucket(Vector3(-58.5, SAND_Y, 51.5), 2.0, 3.4)
	_tiers(Vector3(-53.0, SAND_Y, 56.0), [Vector2(0.0, 1.72), Vector2(0.6, 1.62), Vector2(1.85, 1.3)], "dirt"); art.castle(Vector3(-53.0, SAND_Y, 56.0), 2.0, 2.2)
	art.spade(Vector3(-62.0, SAND_Y, 57.0), Vector3(0.6, 0.0, -1.0))
	var KN := KNEELER
	solid(KN[0], 0.0, KN[1], KN[2], KN[4], KN[3], "cloth"); beds.push_back(KN); art.kneeler(Vector3(KN[0], 0.0, KN[1]), Vector3(KN[2], KN[4], KN[3]))
	var Sp := SPRINKLER   # (its base a step, its motor box in the way; its bar thin; it does nothing yet)
	solid(Sp.x - 1.9, 0.0, Sp.z - 0.55, Sp.x + 1.9, 0.32, Sp.z + 0.55, "plastic"); solid(Sp.x + 1.05, 0.32, Sp.z - 0.45, Sp.x + 1.75, 0.9, Sp.z + 0.45, "plastic")
	art.sprinkler(SPRINKLER); art.leaf_pile(LEAF_PILE)
	art.stoop(STOOP[0], STOOP[1], STOOP[2], STOOP[3], STOOP[4])
	_round(YardArt.BUTT, YardArt.BUTT_R, YardArt.BUTT_H, "plastic")   # (the water butt under the downpipe: drawn with the house, YardArt.water_butt)
	for s in [[Vector3(63.0, 0.0, 60.0), 5.5, 0.72, 1.0, 0.8], [Vector3(-52.0, 0.0, -40.0), 4.0, 0.82, 1.0, 0.8], [Vector3(64.0, 0.0, 30.0), 4.2, 0.8, 0.92, 0.82]]:
		var r: float = s[1]; var cy: float = s[2] * r   # (each an egg R round and V high from its middle: YardArt.shrub's)
		_bush(s[0], cy, s[3] * r, s[4] * r, 0.0, cy + 0.8 * s[4] * r, 4); art.shrub(s[0], r)
	art.stepping_stones([Vector2(0, 54), Vector2(1.2, 49.5), Vector2(-0.8, 45.0), Vector2(0.9, 40.5), Vector2(-0.6, 36.0), Vector2(0.7, 31.5), Vector2(-0.4, 21.0)])

## the toy dump truck going round its track on the lawn (the room's train: one car)
func _train() -> void:
	var lp: Array = loop() if tm == null else tm.mode.train_loop(loop())
	art.ruts(lp)
	if _skip("train"): train = {"loop": lp, "t": 0.0, "speed": 0.0, "cars": []}; return
	train = {"loop": lp, "t": 0.0, "speed": TRUCK_SPEED, "cars": []}
	var n := Node3D.new(); G.add_child(n)
	var body := MeshInstance3D.new(); body.mesh = YardArt.truck(); n.add_child(body)
	var wheels: Array = []
	for w: Vector3 in YardArt.TRUCK_WHEELS:
		var wm := MeshInstance3D.new(); wm.mesh = YardArt.truck_wheel(); wm.position = w; n.add_child(wm); wheels.push_back(wm)
	train.cars.push_back({"n": n, "b": null, "b2": null, "off": 0.0, "pos": Vector3.ZERO, "engine": false, "yaw": 0.0, "wheels": wheels})

## the catapult, the two lines, the toadstools
func _gimmicks() -> void:
	art.region = "gimmicks"
	_catapult(CAT_AT.x, CAT_AT.z, CAT_VEL)
	# the clothesline: from its hook on the wall, over the bench, down to its post on the deck; the hose: from the wall's tap
	# (its reel's) down onto the shed's lid
	_zip(ZIP_WEST[0], ZIP_WEST[1]); art.clothesline(Vector3(-56.3, 26.05, -HALF + 0.3), ZIP_WEST[0], ZIP_WEST[1], Vector3(-45.42, DECK_Y + 1.24, 14.5))
	_zip(ZIP_EAST[0], ZIP_EAST[1]); art.hose_line(Vector3(32.86, 27.5, -HALF + 0.4), ZIP_EAST[0], ZIP_EAST[1], Vector3(52.1, DECK_Y + 0.2, -3.0))
	for p: Array in PADS:
		var x: float = p[0]; var y: float = p[1]; var z: float = p[2]
		solid(x - 1.7, y + 0.12, z - 1.7, x + 1.7, y + 0.45, z + 1.7, "plastic")   # (its cap: from its rim up)
		pads.push_back({"x": x, "z": z, "y": y + 0.45, "r": 1.9, "vy": p[3]})
		art.toadstool_stem(x, z, y)
		var cap := MeshInstance3D.new(); cap.mesh = YardArt.toadstool_cap(); cap.position = Vector3(x, y, z); G.add_child(cap); pad_caps.push_back(cap); _squash.push_back(0.0)

## a catapult at (x, z), throwing along vel (the room's: CatArt, ToyRoom.in_catapult)
func _catapult(x: float, z: float, vel: Vector3) -> void:
	var B := Transform3D(Basis(Vector3.UP, atan2(vel.x, vel.z)), Vector3(x, 0, z))
	for b: AABB in CatArt.boxes():
		var w := B * b; solid(w.position.x, w.position.y, w.position.z, w.end.x, w.end.y, w.end.z, "wood")
	CatArt.frame(art, B)
	var c := CatArt.rig(G, B); c.merge({"x": x, "z": z, "y": 0.45, "vel": vel}); catapults.push_back(c)

func _zip(a: Vector3, b: Vector3) -> void:
	ziplines.push_back({"a": a, "b": b, "speed": 20.0})

func _loop_at(d: float) -> Array:   # a point d metres along the truck's round, and the heading there
	var lp: Array = train.loop; var n := lp.size(); var total := 0.0; var seg := []
	for i in n: var l: float = (lp[(i + 1) % n] - lp[i]).length(); seg.push_back(l); total += l
	d = fposmod(d, total)
	for i in n:
		if d <= seg[i]: var a: Vector3 = lp[i]; var b: Vector3 = lp[(i + 1) % n]; return [a.lerp(b, d / maxf(seg[i], 0.0001)), atan2(b.x - a.x, b.z - a.z)]
		d -= seg[i]
	return [lp[0], 0.0]

## how far a place on the lawn is from the middle of the truck's track (INF where none goes round)
func track_d(x: float, z: float) -> float:
	if train.is_empty() or (train.cars as Array).is_empty(): return INF
	var lp: Array = train.loop; var n := lp.size(); var p := Vector2(x, z); var d := INF
	for i in n:
		var a: Vector3 = lp[i]; var b: Vector3 = lp[(i + 1) % n]
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))))
	return d

## wooden toy boxes with health potions in them, as in every other stage: on the lawn, the terrace, the bed, the deck, the
## shed's lid and the bench; never on a way up or down (steps, the catapult, the lines' ends, the toadstools, the bridge), nor
## on the roses, the truck's track or where you come down
const CRATES := 24
func _crates() -> void:
	var R := World.Rng.new(181); var placed: Array = []
	# [up to this share of the draws, y, its places [minx, maxx, minz, maxz] ...]
	var levels := [[0.46, FLOOR_Y, [[-62.0, 62.0, -46.0, 64.0]]], [0.6, STONE_Y, [[-9.0, 9.0, -5.0, 15.0], [34.0, 66.0, 8.0, 20.0]]],
		[0.84, DECK_Y, [[-68.0, -32.0, -28.0, 18.0], [40.0, 62.0, -28.0, -4.0]]], [1.0, SHELF_Y, [[-66.0, 66.0, -68.0, -51.0]]]]
	var keep_off := func(x: float, z: float, y: float) -> bool:
		var near := func(px: float, pz: float, r: float) -> bool: return Vector2(x - px, z - pz).length() < r
		for p: Array in PADS:
			if absf(y - float(p[1])) < 0.5 and near.call(p[0], p[2], 4.0): return true
		if y == FLOOR_Y:
			if near.call(CAT_AT.x, CAT_AT.z, 6.0) or near.call(0.0, 18.0, 4.0) or near.call(0.0, -34.0, 3.0) or near.call(SPRINKLER.x, SPRINKLER.z, 3.0) or near.call(LEAF_PILE.x, LEAF_PILE.z, 4.0): return true   # the catapult, the waypoints, what is kept for later
			if x < -56.0 and z > 18.0 and z < 38.0: return true   # the deck stairs' foot
			if x > 54.0 and x < 62.0 and z > 30.0 and z < 37.0: return true   # the plant stand's
			if x > 30.0 and x < 40.0 and z > -6.0 and z < 0.0: return true   # the plank's
			if x > -32.0 and x < -9.0 and z > -4.0 and z < 8.0: return true   # under the bridge's low end
			return track_d(x, z) < 4.6 or near.call(0.0, 58.0, 9.0) or (x > -68.0 and x < -46.0 and z > 40.0 and z < 64.0)   # the truck's track, where you come down, the sandbox
		elif y == STONE_Y:
			for t: Dictionary in tacks:
				if near.call(t.x, t.z, 4.4): return true
			if near.call(0.0, -2.0, 3.0) or near.call(46.0, 16.0, 4.0) or near.call(-11.0, 2.0, 3.0) or near.call(58.0, 21.0, 3.0) or near.call(43.0, 7.0, 3.0): return true   # the waypoints, the bridge's foot, the stand's top, the bricks' foot
			return (absf(x) < 6.2 and z > -1.2 and z < 11.2) or (absf(x) < 8.5 and z > 13.0)   # the pool, the steps' tops
		elif y == DECK_Y:
			if near.call(ZIP_WEST[1].x, ZIP_WEST[1].z, 5.0) or near.call(ZIP_EAST[1].x, ZIP_EAST[1].z, 5.0) or near.call(-47.0, 16.0, 5.0): return true   # the lines' ends, the catapult's landing
			if near.call(-48.0, -6.0, 3.0) or near.call(48.0, -6.0, 3.0) or near.call(-31.0, 2.0, 3.5) or near.call(-65.0, 19.0, 4.0) or near.call(-66.0, -29.0, 4.0): return true   # the waypoints, the bridge's top, the stairs' tops
			if near.call(35.0, -25.0, 3.0) or near.call(59.0, -29.0, 3.0) or near.call(43.0, -1.0, 3.0): return true   # the planks' and the bricks' tops
			return x < -52.0 and z > -26.0 and z < -10.0   # the picnic table
		else:
			if near.call(ZIP_WEST[0].x, ZIP_WEST[0].z, 4.5) or near.call(ZIP_EAST[0].x, ZIP_EAST[0].z, 4.5) or near.call(-66.0, -51.0, 4.0) or near.call(59.0, -51.0, 4.0) or near.call(0.0, -52.0, 5.0): return true
			return absf(z + 56.0) < 2.2 and (absf(x + 44.0) < 3.0 or absf(x) < 3.0 or absf(x - 44.0) < 3.0)   # the waypoints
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
## what the yard does each frame: the truck goes round, the fountain's water runs, the catapult throws you, the lines carry
## you, the toadstools and the cushions spring, the roses' thorns prick
func update(dt: float, p: Player) -> void:
	_time += dt
	for c in catapults: CatArt.animate(c, dt)
	YardArt.flow(_time)
	_truck(dt, p)
	for i in pad_caps.size():   # (a toadstool's cap squashes as it throws you, and wobbles back)
		_squash[i] = maxf(float(_squash[i]) - dt * 2.2, 0.0); var s := float(_squash[i])
		var k := 1.0 - 0.32 * s * cos((1.0 - s) * 14.0)
		(pad_caps[i] as Node3D).scale = Vector3(1.0 + (1.0 - k) * 0.5, k, 1.0 + (1.0 - k) * 0.5)
	if riding != null:
		var L: Dictionary = riding.line; var len_: float = (L.b - L.a).length(); riding.t += L.speed * dt / len_
		var q: Vector3 = (L.a as Vector3).lerp(L.b, minf(riding.t, 1.0)); p.pos = q - Vector3(0, 1.9, 0); p.vel = Vector3.ZERO; p.grounded = false
		if riding.t >= 1.0: p.vel = (L.b - L.a).normalized() * 6.0; riding = null
		return
	for L in ziplines:
		if Vector3(p.pos.x, p.pos.y + 1.0, p.pos.z).distance_to(L.a) < 2.2 and p.since_zip > 1.0: riding = {"line": L, "t": 0.0}; p.since_zip = 0.0; return
	p.since_zip += dt
	if p.grounded:
		for i in pads.size():
			var s: Dictionary = pads[i]
			if absf(p.pos.y - s.y) < 0.2 and Vector2(p.pos.x - s.x, p.pos.z - s.z).length() < s.r:
				p.vel.y = s.vy; p.grounded = false; Snd.play("pump"); Snd.toy("toy_boing", 0.7, Vector3(s.x, s.y, s.z), 0.9); _squash[i] = 1.0
		for c in catapults:
			if ToyRoom.in_catapult(c, p.pos):
				var l: Vector3 = (c.inv as Transform3D) * p.pos
				p.pos = (c.B as Transform3D) * Vector3(0.0, maxf(l.y, float(c.y)), clampf(l.z, -0.9, 1.2)); p.launch(c.vel); Snd.play("swing"); CatArt.fire(c)
	p.jump_mul = 1.0
	for b in beds:
		if absf(p.pos.y - b[4]) < 0.3 and p.pos.x > b[0] and p.pos.x < b[2] and p.pos.z > b[1] and p.pos.z < b[3]: p.jump_mul = 1.18
	# the roses: in the bed, standing in their thorns slows you and pricks
	p.slow_mul = 1.0; _tack_t -= dt
	for t in tacks:
		if absf(p.pos.y - float(t.get("y", 0.0))) < 0.4 and Vector2(p.pos.x - t.x, p.pos.z - t.z).length() < t.r:
			p.slow_mul = 0.55
			if _tack_t <= 0.0: _tack_t = 0.5; p.hurt(20.0, Vector3(t.x, float(t.get("y", 0.0)), t.z), "fire"); Snd.toy("toy_tack", 0.8, Vector3(t.x, float(t.get("y", 0.0)), t.z), 1.1)

## the boxes the truck is, where it stands turned to 'yaw' at 'at': its tipper (its sand on top) and its cab, as the boxes
## round them along x and z
static func truck_boxes(at: Vector3, yaw: float) -> Array:
	var f := Vector3(sin(yaw), 0.0, cos(yaw)); var out := []
	for part in [[-TRUCK_L, CAB_FROM, SAND_TOP], [CAB_FROM, TRUCK_L, CAB_TOP]]:
		var mid := at + f * ((float(part[0]) + float(part[1])) / 2.0); var hl := (float(part[1]) - float(part[0])) / 2.0
		var hx := hl * absf(f.x) + TRUCK_W * absf(f.z); var hz := hl * absf(f.z) + TRUCK_W * absf(f.x)
		out.push_back([mid.x - hx, mid.z - hz, mid.x + hx, mid.z + hz, float(part[2])])
	return out

## the truck: a platform going round (in its tipper's sand, or on its cab, you go with it and turn as it turns), easing round
## its corners, its wheels turning; it runs into you and pushes you aside (or scoops you up into its tipper), as the room's
## train does; a rattle of its plastic wheels near it
func _truck(dt: float, p: Player) -> void:
	if train.is_empty(): return
	if not train_hold: train.t += dt * train.speed
	for c in train.cars:
		var at: Array = _loop_at(train.t - c.off); var np: Vector3 = at[0]; var old: Vector3 = c.pos; var R := Player.R
		if old == Vector3.ZERO: c.yaw = at[1]
		var oy := float(c.yaw); var ny := lerp_angle(oy, float(at[1]), 1.0 - exp(-dt * 5.0))
		var on := false
		for b in [c.b, c.b2]:
			if b == null: continue
			var bb: Phys.Box = b
			if p.grounded and absf(p.pos.y - bb.maxy) < 0.12 and p.pos.x > bb.minx - R and p.pos.x < bb.maxx + R and p.pos.z > bb.minz - R and p.pos.z < bb.maxz + R: on = true
		for b in [c.b, c.b2]:
			if b != null: Phys.remove_collider(b)
		var bx := truck_boxes(np, ny)
		c.b = Phys.add_collider(bx[0][0], 0.0, bx[0][1], bx[0][2], bx[0][4], bx[0][3], "plastic"); c.b.step = true   # (the flow field ignores them)
		c.b2 = Phys.add_collider(bx[1][0], 0.0, bx[1][1], bx[1][2], bx[1][4], bx[1][3], "plastic"); c.b2.step = true
		if on and old != Vector3.ZERO: p.pos = np + Basis(Vector3.UP, ny - oy) * (p.pos - old); p.pos.y = maxf(p.pos.y, 0.0)
		else:
			var hit := Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, R, Player.HEIGHT)
			if hit == c.b or hit == c.b2:
				p.pos = Phys.move_xz(p.pos, (np.x - old.x) * 1.5, (np.z - old.z) * 1.5, R, Player.HEIGHT, 0.0)[0]
				var still := Phys.collide_at(p.pos.x, p.pos.y, p.pos.z, R, Player.HEIGHT)
				if still == c.b: p.pos.y = SAND_TOP + 0.01
				elif still == c.b2:   # (the cab: aside, out of its way)
					var side := Vector3(cos(ny), 0.0, -sin(ny)); var s := signf(side.dot(p.pos - np)) if absf(side.dot(p.pos - np)) > 0.01 else 1.0
					p.pos = Phys.move_xz(p.pos, side.x * s * 1.2, side.z * s * 1.2, R, Player.HEIGHT, 0.0)[0]
		c.pos = np; c.yaw = ny
		(c.n as Node3D).position = np; (c.n as Node3D).rotation.y = ny
		var spin := (np - old).length() / YardArt.WHEEL_R if old != Vector3.ZERO else 0.0
		for wm: Node3D in c.wheels: wm.rotate_object_local(Vector3.RIGHT, spin)
	_hum_t -= dt
	if _hum_t <= 0.0 and not (train.cars as Array).is_empty():
		_hum_t = 2.2; var vp: Vector3 = train.cars[0].pos
		if vp.distance_to(p.pos) < 32.0 and not train_hold: Snd.toy("toy_rattle", 0.3, vp, 0.6)
