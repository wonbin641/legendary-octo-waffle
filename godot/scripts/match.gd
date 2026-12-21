class_name ToyMatch
extends RefCounted
## Stage 5's team modes, the part they share: two sides of toys. Ours are the player and a squad of blue plastic soldiers;
## theirs are the room's own toys (green and tan soldiers, action figures, brick figures). Whoever falls comes back at his
## side's base a little later, the player too. The toys find their way round the room by a graph of waypoints (the floor,
## the dark crawl space under the bed, the desk, the block bridge, the mattress and the stairs between them), pick the
## nearest enemy they can see, and shoot at him; the mode (ModeRush, ModeEscort, ModeFreeze) says where each should be going.
## Since 1.46.0 each side has two wind-up robots too (ours blue, theirs red): they drive on their treads on the floor only (the
## floor's own ways of the graph), ram an enemy close in front of them, and fight over their treads as the room's own do
## (their blaster, their two missiles, their silver bomb: ToyFoes.team_act); toys of their side near one shoot faster.

const MODES := ["sweep", "rush", "escort", "freeze"]
const NAMES := {"sweep": "소탕 작전", "rush": "AA 배터리 쟁탈전", "escort": "장난감 기차 호위전", "freeze": "취침 시간 술래잡기"}
const SHORT := {"sweep": "소탕", "rush": "배터리 쟁탈전", "escort": "기차 호위전", "freeze": "취침 시간 술래잡기"}
const SIGHT := 42.0          # how far a toy picks out an enemy (a sniper 95 m)
const KILL_PAY := 0.5        # a toy you shoot pays half what it pays in the sweep (they keep coming back)
const BACK := {"us": 11.0, "them": 9.0}   # seconds before someone who fell is back at his base
const PLAYER_BACK := 5.0
const ALLY_HP := 130.0
# how each kind shoots: [burst from, burst to, gap, pause from, pause to, bullet speed, damage, spread, spread a metre, pellets, range, sound]
const GUNS := {
	"ally": [3, 4, 0.12, 1.3, 2.0, 80.0, 9.0, 0.34, 0.027, 1, 45.0, "toy_shot_smg"],
	"trooper": [3, 4, 0.12, 1.4, 2.2, 80.0, 10.0, 0.35, 0.028, 1, 45.0, "toy_shot_smg"],
	"sniper": [1, 1, 0.1, 3.4, 4.6, 140.0, 30.0, 0.2, 0.005, 1, 100.0, "toy_shot_sniper"],
	"smg": [6, 9, 0.08, 1.2, 1.9, 80.0, 6.0, 0.55, 0.03, 1, 34.0, "toy_shot_smg"],
	"shotgun": [1, 1, 0.1, 1.6, 2.2, 70.0, 6.0, 0.9, 0.05, 6, 14.0, "toy_shot_shotgun"],
	"brick": [2, 3, 0.16, 1.2, 2.0, 75.0, 9.0, 0.4, 0.03, 1, 40.0, "toy_shot_pistol"],
	"blaster": [3, 4, 0.13, 1.5, 2.3, ToyFoes.BOLT_V, ToyFoes.BOLT_DMG, 0.3, 0.025, 1, ToyFoes.GUN_R, "toy_blaster"],   # (a wind-up robot's: as the sweep's)
}
# the wind-up robots of the team modes (1.46.0)
const BOTS := 2              # a side's robots
const BOT_SIGHT := 34.0      # how far one picks out an enemy
const RAM_R := 12.0          # an enemy on its own level this near and in sight: it drives at him to ram him
const BOT_CRUISE := 6.0      # how fast it goes on its way (metres a second; flat out at someone, ToyFoes.RC_TOP)
const BOT_REACH := 2.2       # how near a waypoint on its way it must come before it makes for the next (it turns wide)
const BOT_BODY := 0.8        # the room it wants either side of its way to cut straight on (its half-width, and a little)

# the room's waypoints, shared by every mode: [x, y, z]. f = floor, u = under the bed, d = the desk, b = the bridge, m = the mattress
const NODES := {
	"c_s": Vector3(-6, 0, 10), "c_n": Vector3(-6, 0, -10), "u_c": Vector3(-11, 0, 0),
	"m_s": Vector3(-10, 0, 30), "m_n": Vector3(-10, 0, -30), "z_s": Vector3(0, 0, 46), "z_n": Vector3(0, 0, -46),
	"bs_s": Vector3(-19, 0, 24), "bl_s": Vector3(-2, 0, 20), "e_s": Vector3(6, 0, 13), "e_n": Vector3(6, 0, -13),
	"ub_s": Vector3(14, 0, 12), "ub_n": Vector3(14, 0, -12), "ub_se": Vector3(14, 0, 27), "ub_ne": Vector3(16, 0, -27),
	"x_s": Vector3(14, 0, 34), "x_n": Vector3(16, 0, -36), "sd_n": Vector3(12, 0, -38),
	"w_s": Vector3(-32, 0, 38), "w_n": Vector3(-30, 0, -44), "e_far_s": Vector3(34, 0, 42), "e_far_n": Vector3(34, 0, -44),
	"k_s": Vector3(-10, 0, 34.5),   # (1.72.0: behind the catapult by the carpet; its frame stands in the way now, where its board was stepped over)
	"br": Vector3(-14, 9, 0), "br_w": Vector3(-21, 9, 0), "br_e": Vector3(1, 7.5, 0), "br_sj": Vector3(-8, 9, 3), "br_nj": Vector3(-8, 9, -3),
	"dk_e": Vector3(-26, 9, 0), "dk_s1": Vector3(-33, 9, 3), "dk_s2": Vector3(-39.6, 9, 17.5), "st_s": Vector3(-39.6, 8.93, 22.0),
	"dk_n1": Vector3(-33, 9, -4), "dk_n15": Vector3(-40, 9, -14), "dk_w": Vector3(-46, 9, -14),
	"bd_w": Vector3(13, 6, 0), "bd_s": Vector3(13, 6, 20), "bd_n": Vector3(14, 6, -27), "stool": Vector3(13, 6, -32.5),
}
# [a, b, one way, kind]: kinds pick the way a toy prefers (under the bed, up high, or the middle)
const EDGES := [
	["c_s", "u_c", false, "mid"], ["c_n", "u_c", false, "mid"], ["c_s", "m_s", false, "mid"], ["c_n", "m_n", false, "mid"],
	["m_s", "z_s", false, "mid"], ["m_n", "z_n", false, "mid"], ["m_s", "bs_s", false, ""], ["c_s", "bl_s", false, "mid"], ["bl_s", "z_s", false, "mid"],
	["c_s", "e_s", false, ""], ["c_n", "e_n", false, ""], ["e_s", "ub_s", false, "bed"], ["e_n", "ub_n", false, "bed"], ["ub_s", "ub_n", false, "bed"],
	["ub_s", "ub_se", false, "bed"], ["ub_n", "ub_ne", false, "bed"], ["ub_se", "x_s", false, "bed"], ["ub_ne", "x_n", false, "bed"],
	["x_s", "z_s", false, ""], ["x_n", "z_n", false, ""], ["sd_n", "z_n", false, ""], ["x_n", "sd_n", false, ""],
	["m_s", "k_s", false, ""], ["k_s", "w_s", false, ""], ["m_n", "w_n", false, ""], ["w_n", "z_n", false, ""],
	["x_s", "e_far_s", false, ""], ["e_far_s", "z_s", false, ""], ["x_n", "e_far_n", false, ""], ["e_far_n", "z_n", false, ""],
	["br", "br_w", false, "high"], ["br_w", "dk_e", false, "high"], ["dk_e", "dk_s1", false, "high"], ["dk_s1", "dk_s2", false, "high"], ["dk_s2", "st_s", false, "high"],
	["st_s", "bs_s", false, "high"], ["dk_e", "dk_n1", false, "high"], ["dk_n1", "dk_n15", false, "high"], ["dk_n15", "dk_w", false, "high"],
	["br", "br_e", false, "high"], ["br_e", "bd_w", false, "high"], ["bd_w", "bd_s", false, "high"], ["bd_s", "bl_s", false, "high"], ["bd_w", "bd_n", false, "high"], ["bd_n", "stool", false, "high"],
	["stool", "sd_n", true, "high"], ["br", "br_sj", false, "high"], ["br", "br_nj", false, "high"], ["br_sj", "c_s", true, "mid"], ["br_nj", "c_n", true, "mid"],
]

var game   # Game
var world: World
var en: Enemies
var toys: ToyFoes
var player: Player
var guns: Guns
var proj: Proj
var fx: Fx
var room   # the place it is played in: ToyRoom (or, later, ToyKitchen: 1.87.0)
var map_id := MAP_ROOM   # which place of the toys' world (1.87.0): its ways (graph_of)
var mode: ToyMode
var key := ""

var allies: Array = []         # our blue soldiers (not in the enemy list: nothing of yours hits them)
var queue: Array = []          # who comes back, and when: {team, type, opts, t}
var down_t := 0.0              # you are down: back at the base in this long
var down_why := ""
var clock := 0.0
var score := {"us": 0, "them": 0}
var nodes := {}
var adj := {}
var adj_floor := {}            # the floor's own ways (both ends on the floor, room for its body): the robots' (they cannot climb)
var _bursts: Array = []        # our robots fallen this turn: their batteries burst at the end of it (update)
var lost_t := -1.0             # the match is over: the result in this long
var _ally_gun: StandardMaterial3D
var _plan_t := 0.0

static func create(k: String, mid := MAP_ROOM) -> ToyMatch:
	var mt := ToyMatch.new(); mt.key = k; mt.map_id = mid
	match k:
		"rush": mt.mode = ModeRush.new()
		"escort": mt.mode = ModeEscort.new()
		_: mt.mode = ModeFreeze.new()
	mt.mode.m = mt; mt.mode.key = k
	return mt

## the mode the toy room is set to play (sweep: the hundred toys of the room on their own)
static func picked() -> String:
	var k := str(Store.settings.get("toyMode", "sweep"))
	return k if MODES.has(k) else "sweep"

## (1.87.0) the team modes are the room's own, built round its things (the rush's forts, the escort's track, bedtime's door):
## a stage offers them only where they were made for it. The kitchen (5-1) has the sweep alone until it has modes of its own
static func offered(stage: int) -> bool: return stage == Store.ST_TOY

# ---------------- the room's ways ----------------
## (1.87.0, the owner's guide) the places of the toys' world a match can be played in, and each one's ways: [waypoints, ways]
const MAP_ROOM := "room"
const MAP_KITCHEN := "kitchen"
const MAP_YARD := "yard"
const MAP_BATHROOM := "bathroom"
const MAP_LIVING := "living"   # (1.90.0: 5-4's living room; no team mode there, but its graph is the nutcrackers' march: LivingFoes)
## the kitchen's waypoints (ToyKitchen): the floor south of the dining table and round it, under the island and north of it;
## the dining table, the island's top, the west counter by the fridge, the sink's counter and the stove's; the fridge's top, and
## the shelf over the stove (the hood's ledge) and its east end
const KITCHEN_NODES := {
	"south_mid": Vector3(0, 0, 58), "south_west": Vector3(-34, 0, 44), "south_east": Vector3(34, 0, 44), "island_under": Vector3(0, 0, 0), "north_floor": Vector3(0, 0, -34),
	"dining_table": Vector3(0, 9.5, 43), "island_top": Vector3(0, 15, -1), "fridge_mid": Vector3(-52, 15, 6), "sink_top": Vector3(52, 15, -4), "stove_counter": Vector3(0, 15, -54),
	"fridge_top": Vector3(-54, 23, -22), "upper_hood": Vector3(0, 23, -60), "upper_east": Vector3(34, 23, -60),
}
## its ways ([from, to, one way, kind], as EDGES): on the floor; the toaster on the table throwing you onto the island, the
## catapult north of it onto the stove's counter, the spatula from the fridge's top to the shelf, the east twine from the shelf's
## end down to the sink's counter and the west one from the fridge to the stove's (one way each); the bread board and the baking
## sheet from the island to the counters; the shelf along the north wall; down off the fridge onto the west counter
const KITCHEN_EDGES := [
	["south_mid", "south_west"], ["south_mid", "south_east"], ["south_mid", "island_under"], ["island_under", "north_floor"],
	["dining_table", "island_top", true, "high"], ["north_floor", "stove_counter", true, "high"], ["fridge_top", "upper_hood", true, "high"], ["upper_east", "sink_top", true, "high"],
	["fridge_top", "stove_counter", true, "high"], ["fridge_top", "fridge_mid", true, "high"],
	["island_top", "fridge_mid", false, "high"], ["island_top", "sink_top", false, "high"], ["upper_hood", "upper_east", false, "high"],
]
## (1.88.0, the owner's guide for 5-2) the yard's waypoints (ToyYard), the guide's twelve where it put them: the lawn south of the
## truck's round and the two corners of it, the lawn south of the fountain's terrace and north of it; the terrace's paving by the
## pool; the wooden deck (west), the tool shed's lid (east) and the raised vegetable bed beside it; the potting bench along the
## north wall, at its west end, its middle and its east end
const YARD_NODES := {
	"south_mid": Vector3(0, 0, 58), "south_west": Vector3(-36, 0, 44), "south_east": Vector3(36, 0, 44), "center_low": Vector3(0, 0, 18), "north_floor": Vector3(0, 0, -34),
	"fountain_mid": Vector3(0, 4, -2), "west_deck": Vector3(-48, 10.5, -6), "east_shed": Vector3(48, 10.5, -6), "east_garden": Vector3(46, 4, 16),
	"north_shelf_w": Vector3(-44, 21, -56), "north_shelf_c": Vector3(0, 21, -56), "north_shelf_e": Vector3(44, 21, -56),
}
## its ways ([from, to, one way, kind]): on the lawn round the terrace (the floor's: a robot's); the guide's three one way, the
## clothesline from the bench's west end down to the deck and the garden hose from its east end to the shed ("zip"), the
## catapult on the lawn south-west of the terrace onto the deck (the guide's trowel, drawn as the room's catapult: "fly"), and one
## more, the toadstools and the upturned pot north of it up to the bench's middle ("fly"); up and down both ways, the deck's
## stairs, the bridge of floating treads from the terrace to the deck, the terrace's steps, the plant stand onto the vegetable
## bed, the stacked bricks from it to the shed's lid, the paving slabs stacked from the deck to the bench and the plank from the
## shed's lid to it; along the bench
const YARD_EDGES := [
	["south_mid", "south_west"], ["south_mid", "south_east"], ["south_mid", "center_low"], ["south_west", "north_floor"], ["south_east", "north_floor"],
	["north_shelf_w", "west_deck", true, "zip"], ["north_shelf_e", "east_shed", true, "zip"], ["center_low", "west_deck", true, "fly"], ["north_floor", "north_shelf_c", true, "fly"],
	["south_west", "west_deck", false, "high"], ["fountain_mid", "west_deck", false, "high"], ["center_low", "fountain_mid", false, "high"], ["south_east", "east_garden", false, "high"],
	["east_garden", "east_shed", false, "high"], ["west_deck", "north_shelf_w", false, "high"], ["east_shed", "north_shelf_e", false, "high"],
	["north_shelf_w", "north_shelf_c", false, "high"], ["north_shelf_c", "north_shelf_e", false, "high"],
]
## (1.89.0, the owner's guide for 5-3) the bathroom's waypoints (ToyBathroom), the guide's twelve: the floor south of the toilet's
## wall and its two corners, the floor by the drain, the upturned basin; the shower's bench and the linen cupboard's top over
## the shower; the bath's west rim and its north rim; the top of the toilet's wall, the vanity and the glass shelf under the
## mirror. Three stand where the guide's would be in the air or in the water: the cupboard's top at z -27.5 (the guide's -26 is
## its edge), the bath's west rim at x 29.5 (the guide's 34 is in the bath) and its north rim at z -32.5 (the guide's -24); and
## the drain's on its grate, a step up from the floor (DRAIN_TOP)
const BATH_NODES := {
	"south_mid": Vector3(0, 0, 58), "south_west": Vector3(-36, 0, 44), "south_east": Vector3(36, 0, 44), "center_drain": Vector3(0, 0.3, 2), "basin_step": Vector3(0, 4.5, -16),
	"shower_mid": Vector3(-48, 14, 12), "shower_top": Vector3(-48, 22, -27.5), "tub_rim": Vector3(29.5, 8, -4), "tub_north": Vector3(46, 8, -32.5),
	"toilet_top": Vector3(-18, 14, 42), "sink_mid": Vector3(0, 14, -44), "mirror_top": Vector3(0, 22, -58),
}
## its ways ([from, to, one way, kind]): on the floor (a robot's, straight and clear 0.8 m either side); one way, the guide's
## three (the shower's hose from the cupboard's top down to the bench and the clothesline from the mirror's shelf down over the
## bath: "zip"; the soap pump from the basin up onto the vanity: "fly") and the drain's water up onto the basin, the catapult by
## the drain onto the bench ("fly"), down off the basin and off the toilet's wall; up and down both ways, the towel stairs from
## the vanity to the shelf, along the shelf onto the cupboard, along the bath's rim, the ledge's stairs from its north rim up to
## the vanity's level, the tiled steps from the floor to its west rim, the bamboo caddy from the bench to the toilet's wall
const BATH_EDGES := [
	["south_mid", "south_west"], ["south_mid", "south_east"], ["south_mid", "center_drain"],
	["center_drain", "basin_step", true, "fly"], ["basin_step", "center_drain", true, "high"], ["basin_step", "sink_mid", true, "fly"],
	["shower_top", "shower_mid", true, "zip"], ["mirror_top", "tub_rim", true, "zip"], ["toilet_top", "south_west", true, "high"], ["center_drain", "shower_mid", true, "fly"],
	["sink_mid", "mirror_top", false, "high"], ["mirror_top", "shower_top", false, "high"], ["tub_rim", "tub_north", false, "high"], ["tub_north", "sink_mid", false, "high"],
	["south_east", "tub_rim", false, "high"], ["shower_mid", "toilet_top", false, "high"],
]
## (1.90.0, the owner's guide for 5-4) the living room's waypoints (ToyLiving): no team mode is offered there (offered() stays
## stage 9's), but the nutcracker squads march along its floor ways (KsNutcracker), and a team mode would find it ready: the
## floor's 14 (the south by where you come down, the hall's arch, the piano's and the gramophone's feet, both ends of the sofa,
## the rug's middle and its north, the window's floor, the toy basket, the console's floor, the clock's foot, the hearth, the
## south shelf's foot) and up on things (the coffee table, the sofa's seat, the mantel, the two sills, the north shelf's crown,
## the console's top). Five stand off the guide's own places, where the room as built has something in the way (the test's L-11):
## the piano's foot (the guide's (38, 0, 44) inside the song books' stair, which runs from z 39 up to the bench: by the bench's
## west end, every way from it clear of the stair, the bench's legs and the piano's), the south shelf's foot (south to the bench's
## line, its way to the piano's foot under the bench between its legs), the sofa's west end (the guide's (-38, 0, 20) behind the
## chaise, its way to the rug's middle through the chaise and its cushions' stair: north of them, by the rug's west edge), the
## hearth (the guide's (50, 0.8, 0) on the floor before it: up on its slate, west of the bellows) and the window seat (its
## cushion's top, 15)
const LIVING_NODES := {
	"south_mid": Vector3(0, 0, 58), "hall": Vector3(-32, 0, 60), "piano_foot": Vector3(28, 0, 51), "gramo_foot": Vector3(-48, 0, 54),
	"sofa_west": Vector3(-36, 0, -10), "sofa_east": Vector3(34, 0, 22), "rug_mid": Vector3(-2, 0.25, 0), "rug_north": Vector3(-2, 0.25, -36),
	"window_floor": Vector3(-56, 0, -14), "basket": Vector3(-40, 0, -56), "console_floor": Vector3(0, 0, -56), "clock_foot": Vector3(46, 0, -50),
	"hearth": Vector3(54.6, 0.8, -4), "shelf_s_foot": Vector3(54, 0, 51),
	"coffee_top": Vector3(-4, 7, -17), "sofa_seat": Vector3(-2, 7, 32), "mantel": Vector3(60.5, 19.2, 0), "sill_a": Vector3(-68, 14.4, -30),
	"sill_b": Vector3(-68, 15.0, 18), "shelf_n_top": Vector3(67, 32, -44), "console_top": Vector3(0, 8, -66),
}
## its ways ([from, to, one way, kind]): the floor's (straight and clear a robot's body either side), up onto the tops of things
## ("high", both ways), the pads and the catapult up one way ("fly"), the fairy lights down one way ("zip")
const LIVING_EDGES := [
	["south_mid", "hall"], ["south_mid", "piano_foot"], ["hall", "gramo_foot"], ["gramo_foot", "sofa_west"], ["piano_foot", "sofa_east"],
	["piano_foot", "shelf_s_foot"], ["shelf_s_foot", "hearth"], ["sofa_west", "rug_mid"], ["sofa_east", "rug_mid"], ["sofa_west", "window_floor"],
	["rug_mid", "rug_north"], ["rug_mid", "hearth"], ["rug_north", "console_floor"], ["rug_north", "basket"], ["window_floor", "basket"],
	["console_floor", "clock_foot"], ["clock_foot", "hearth"],
	["rug_mid", "coffee_top", false, "high"], ["sofa_west", "sofa_seat", false, "high"], ["console_floor", "console_top", false, "high"],
	["hearth", "mantel", true, "fly"], ["window_floor", "sill_b", true, "fly"], ["rug_north", "sill_a", true, "fly"],
	["clock_foot", "shelf_n_top", false, "high"], ["shelf_n_top", "coffee_top", true, "zip"],
]
static func graph_of(mid: String) -> Array:
	match mid:
		MAP_KITCHEN: return [KITCHEN_NODES, KITCHEN_EDGES]
		MAP_YARD: return [YARD_NODES, YARD_EDGES]
		MAP_BATHROOM: return [BATH_NODES, BATH_EDGES]
		MAP_LIVING: return [LIVING_NODES, LIVING_EDGES]
	return [NODES, EDGES]

func build_graph() -> void:
	var gr := graph_of(map_id)
	nodes = (gr[0] as Dictionary).duplicate(); nodes.merge(mode.extra_nodes(), true); adj = {}
	for n in mode.cut_nodes(): nodes.erase(n)
	for n in nodes: adj[n] = []
	var cut: Array = mode.cut_edges().map(func(c): return str(c[0]) + "|" + str(c[1]))
	for e: Array in (gr[1] as Array) + mode.extra_edges():
		var a: String = e[0]; var b: String = e[1]
		if not nodes.has(a) or not nodes.has(b) or cut.has(a + "|" + b) or cut.has(b + "|" + a): continue
		var d: float = (nodes[a] as Vector3).distance_to(nodes[b]); var kind: String = e[3] if e.size() > 3 else ""
		(adj[a] as Array).push_back([b, d, kind])
		if not (e.size() > 2 and e[2]): (adj[b] as Array).push_back([a, d, kind])
	adj_floor = {}   # (only the ways wide enough for a robot; a waypoint left with none is not one of its)
	for n in nodes:
		if (nodes[n] as Vector3).y >= 0.5: continue
		var ways: Array = (adj[n] as Array).filter(func(ed): return (nodes[ed[0]] as Vector3).y < 0.5 and clear_for(nodes[n], nodes[ed[0]], BOT_BODY))
		if not ways.is_empty(): adj_floor[n] = ways

## no crate on a way the toys walk, nor where anyone comes back
func keep_off(x: float, z: float, y: float) -> bool:
	if mode.keep_off(x, z, y): return true
	for a in adj:
		var pa: Vector3 = nodes[a]
		for ed: Array in adj[a]:
			var pb: Vector3 = nodes[ed[0]]
			if absf(y - pa.y) > 2.0 and absf(y - pb.y) > 2.0: continue
			if _seg_d(Vector2(x, z), Vector2(pa.x, pa.z), Vector2(pb.x, pb.z)) < 2.6: return true
	return false

static func _seg_d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a; var l2 := ab.length_squared()
	var t := 0.0 if l2 < 0.0001 else clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)

## the waypoint nearest a place that can be walked to straight from it (on the same level, nothing in the way); floor_only:
## one of the floor's (a robot's)
func nearest_node(p: Vector3, floor_only := false) -> String:
	var any := ""; var ad := INF; var near: Array = []
	for n in (adj_floor if floor_only else nodes):
		var q: Vector3 = nodes[n]; var d := p.distance_to(q) + absf(p.y - q.y) * 4.0
		if d < ad: ad = d; any = n
		if absf(p.y - q.y) <= 1.7 and d <= 40.0: near.push_back([d, n])
	near.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for c: Array in near:
		var q: Vector3 = nodes[c[1]]
		if Phys.line_of_sight(p + Vector3(0, 1.0, 0), q + Vector3(0, 1.0, 0)): return c[1]
	return any

## a straight walk with nothing in the way, on one level
func walkable(a: Vector3, b: Vector3) -> bool:
	if absf(a.y - b.y) > 1.0: return false
	return Phys.line_of_sight(a + Vector3(0, 0.9, 0), b + Vector3(0, 0.9, 0)) and Phys.line_of_sight(a + Vector3(0, 0.35, 0), b + Vector3(0, 0.35, 0))

## a straight drive with room for a body this wide on either side of the way (a robot's: it does not slip past a post as a
## soldier does)
func clear_for(a: Vector3, b: Vector3, r: float) -> bool:
	if not walkable(a, b): return false
	var d := Vector2(b.x - a.x, b.z - a.z)
	if d.length() < 0.01: return true
	var sd := Vector2(-d.y, d.x).normalized() * r; var o := Vector3(sd.x, 0.0, sd.y)
	return walkable(a + o, b + o) and walkable(a - o, b - o)

## the way from one place to another: the waypoints, then the place. bias makes some kinds of way dearer or cheaper
## ({"bed": 0.5} likes the crawl space under the bed); {"@node": metres} puts a price on passing a waypoint (someone waits there).
## floor_only: by the floor's own ways (a robot's, and no corner cut where its body would not get by)
func route(from: Vector3, to: Vector3, bias := {}, floor_only := false) -> Array:
	var straight := func(a: Vector3, b: Vector3) -> bool: return clear_for(a, b, BOT_BODY) if floor_only else walkable(a, b)
	if from.distance_to(to) < 26.0 and straight.call(from, to): return [to]
	var s := nearest_node(from, floor_only); var g := nearest_node(to, floor_only)
	if s == "" or g == "" or s == g: return [to]
	var A: Dictionary = adj_floor if floor_only else adj
	var dist := {s: 0.0}; var prev := {}; var open: Array = [s]; var done := {}
	while not open.is_empty():
		var bi := 0
		for i in open.size():
			if float(dist[open[i]]) < float(dist[open[bi]]): bi = i
		var c: String = open[bi]; open.remove_at(bi)
		if done.has(c): continue
		done[c] = true
		if c == g: break
		for ed: Array in A.get(c, []):
			var nb: String = ed[0]; var w: float = float(ed[1]) * float(bias.get(ed[2], 1.0)) + float(bias.get("@" + nb, 0.0))
			var nd: float = float(dist[c]) + w
			if not dist.has(nb) or nd < float(dist[nb]): dist[nb] = nd; prev[nb] = c; open.push_back(nb)
	if not dist.has(g): return [to]
	var path: Array = [to]; var c2 := g
	while c2 != s: path.push_front(nodes[c2]); c2 = prev[c2]
	path.push_front(nodes[s])
	# no walking back to a waypoint behind you: straight on to the next one when nothing is in the way
	for i in 2:
		if path.size() >= 2 and straight.call(from, path[1]): path.pop_front()
	return path

# ---------------- the toys ----------------
## a toy for either side, at a place: put on the list it belongs on (ours are kept apart from the enemies' list)
## (a wind-up robot, "rc": its own colour of its side's, tint 0 or 1; it drives, rams and fires its blaster)
func add_unit(team: String, type: String, at: Vector3, opts := {}) -> Enemies.Foe:
	var bot := type == "rc"
	var o := {"role": "sniper" if str(opts.get("gun", "")) == "sniper" else "trooper", "tint": 2 if team == "us" else int(opts.get("tint", 0)), "yaw": float(opts.get("yaw", 0.0 if team == "them" else PI)), "y": at.y}
	o.merge(opts, true)
	o.side = team   # (it wears its side's colour: theirs reds, ours blues)
	if team == "us" and not bot: o.tint = 2
	var e := en.spawn(type, at.x, at.z, o)
	e.k.team = team; e.k.job = str(opts.get("job", "bot" if bot else "push")); e.k.base_job = e.k.job; e.k.gun = str(opts.get("gun", "blaster" if bot else ("ally" if team == "us" else "trooper")))
	e.k.path = []; e.k.pi = 0; e.k.gat = null; e.k.near = 1.0; e.k.think_t = randf() * 0.3; e.k.tgt = null; e.k.hurry = false; e.k.bias = {}
	e.k.stuck_t = 0.0; e.k.sx = e.pos.x; e.k.sz = e.pos.z; e.k.dodge = 0.0; e.k.dodge_dir = Vector2.ZERO; e.k.repath_t = 0.0; e.k.carrying = null
	e.k.sight = 95.0 if e.k.gun == "sniper" else (BOT_SIGHT if bot else SIGHT); e.k.spawn_opts = opts.duplicate(); e.k.type0 = type; e.k.post = at
	e.alert = true; e.awake = true; e.react = 0.4; e.pos.y = at.y; e.g.position = e.pos
	if team == "us":
		en.list.erase(e); allies.push_back(e); e.hp = ALLY_HP; e.max_hp = ALLY_HP
		if not bot: e.speed = 3.6 * randf_range(0.95, 1.05)   # (a robot goes as its kind does)
		e.bar.set_color(HpBar.OURS)
	mode.on_respawn(e, team)
	return e

func units(team: String) -> Array:
	if team == "us": return allies.filter(func(a): return a.alive and not bool(a.k.get("gone", false)))
	return en.list.filter(func(e): return e.alive and e.k.has("team") and not bool(e.k.get("gone", false)))

func player_in() -> bool: return player.out == false and down_t <= 0.0 and not bool(game.ended)

## who or what a toy can be after: the player or a toy, alive and in play
func alive(t) -> bool:
	if t == null: return false
	if t is Player: return player_in()
	return t.alive and not bool(t.k.get("gone", false))

func feet(t) -> Vector3: return player.pos if t is Player else t.pos
func eye_of(t) -> Vector3: return player.pos + Vector3(0, Player.EYE, 0) if t is Player else t.pos + Vector3(0, t.eye_h * t.scale, 0)
func vel_of(t) -> Vector3: return player.vel if t is Player else t.vel

## the nearest enemy in sight (one carrying something the mode cares about counts as 10 m nearer)
func _target(u: Enemies.Foe):
	var team: String = u.k.team; var eye := u.pos + Vector3(0, u.eye_h * u.scale, 0); var sight: float = u.k.sight
	var cands: Array = []
	if team == "them":
		if player_in(): cands.push_back([u.pos.distance_to(player.pos) - (10.0 if carrying(player) else 0.0), player])
		for a in allies:
			if a.alive and not bool(a.k.get("gone", false)): cands.push_back([u.pos.distance_to(a.pos) - (10.0 if a.k.carrying != null else 0.0), a])
	else:
		for e in en.list:
			if e.alive and e.k.has("team") and not bool(e.k.get("gone", false)): cands.push_back([u.pos.distance_to(e.pos) - (10.0 if e.k.carrying != null else 0.0), e])
	cands = cands.filter(func(c): return float(c[0]) < sight)
	cands.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for i in mini(3, cands.size()):
		if Phys.line_of_sight(eye, eye_of(cands[i][1])) and not Throws.smoked(eye, eye_of(cands[i][1])): return cands[i][1]   # (not through a chalk cloud: Throws, 1.61.0)
	return null

## the player counts as carrying when the mode gives him something to carry
func carrying(t) -> bool:
	if t is Player: return mode.has_method("player_carrying") and mode.player_carrying()
	return t.k.carrying != null

func _set_goal(u: Enemies.Foe, g: Dictionary) -> void:
	var k := u.k
	if g.is_empty(): k.path = []; k.gat = null; return
	var at: Vector3 = g.at; k.near = float(g.get("near", 1.2)); k.hurry = bool(g.get("hurry", false))
	var b: Dictionary = g.get("bias", {}); k.repath_t = float(k.repath_t) - 0.35
	var old = k.gat
	if old == null or (old as Vector3).distance_to(at) > 6.0 or bool(k.get("repath", false)) or float(k.repath_t) <= 0.0 or (k.path as Array).is_empty() or b != k.bias:
		k.gat = at; k.bias = b; k.path = route(u.pos, at, b, k.has("bot")); k.pi = 0; k.repath = false; k.repath_t = 6.0
	elif (old as Vector3).distance_to(at) > 0.3:   # it has moved a little (the train, someone you follow): the last leg goes to where it is now
		k.gat = at; (k.path as Array)[(k.path as Array).size() - 1] = at

## the way to walk now along the path; zero when there (or nowhere to go)
func _steer(u: Enemies.Foe) -> Vector2:
	var k := u.k; var path: Array = k.path
	for guard in 3:
		if path.is_empty() or int(k.pi) >= path.size(): return Vector2.ZERO
		var p: Vector3 = path[k.pi]; var last := int(k.pi) >= path.size() - 1
		var d := Vector2(p.x - u.pos.x, p.z - u.pos.z)
		var reach: float = float(k.near) if last else (BOT_REACH if k.has("bot") else 0.9)
		if d.length() < reach and (last or absf(p.y - u.pos.y) < 1.6):
			if last: return Vector2.ZERO
			k.pi = int(k.pi) + 1; continue
		return d.normalized()
	return Vector2.ZERO

func _move(u: Enemies.Foe, vx: float, vz: float, dt: float) -> bool:
	if str(u.k.get("team", "")) == "them": var sl := Throws.slow_at(u.pos); vx *= sl; vz *= sl   # (theirs wade through a soda can's syrup: Throws, 1.61.0)
	var res := Phys.move_xz(u.pos, vx * dt, vz * dt, u.R, u.H, 0.5); u.pos = res[0]
	var gy := Phys.ground_at(u.pos.x, u.pos.y, u.pos.z, u.R)
	if u.pos.y > gy + 0.001: u.vy -= 19.0 * dt; u.pos.y = maxf(gy, u.pos.y + u.vy * dt)
	else: u.pos.y = gy; u.vy = 0.0
	u.pos.x = clampf(u.pos.x, -Phys.HALF + u.R, Phys.HALF - u.R); u.pos.z = clampf(u.pos.z, -Phys.HALF + u.R, Phys.HALF - u.R)
	return res[1]

## one toy's turn: what to be after, where to go, walking there, shooting what it sees
func unit(u: Enemies.Foe, dt: float) -> void:
	var k := u.k
	if bool(k.get("gone", false)): return
	if k.has("bot"): _bot_unit(u, dt); return
	var held := mode.hold(u)
	k.think_t = float(k.think_t) - dt
	if float(k.think_t) <= 0.0:
		k.think_t = randf_range(0.3, 0.42)
		k.tgt = null if held else _target(u)
		_set_goal(u, mode.goal(u))
	var tg = k.tgt
	if tg != null and not alive(tg): tg = null; k.tgt = null
	var shoot: bool = tg != null and not held and k.carrying == null
	var want := Vector2.ZERO if held else _steer(u)
	if float(k.dodge) > 0.0: k.dodge = float(k.dodge) - dt; want = k.dodge_dir
	var sp: float = u.speed * (0.85 if k.carrying != null else 1.0)
	if shoot and not bool(k.hurry):   # in a fight: slower, sidestepping
		u.strafe_t -= dt
		if u.strafe_t <= 0.0: u.strafe *= -1.0; u.strafe_t = randf_range(0.9, 2.2)
		var to := Vector2(feet(tg).x - u.pos.x, feet(tg).z - u.pos.z).normalized()
		want = (want * 0.6 + Vector2(-to.y, to.x) * u.strafe * 0.5); sp *= 0.5
	var slip: Vector2 = k.get("slip", Vector2.ZERO)
	var mv := want * sp + slip
	var before := u.pos
	var blocked := _move(u, mv.x + u.vel.x, mv.y + u.vel.z, dt); u.vel *= exp(-dt * 6.0)
	k.moved = before.distance_to(u.pos) / maxf(dt, 0.0001)
	# stuck against something: a step aside, then a new way
	k.stuck_t = float(k.stuck_t) + dt
	if float(k.stuck_t) > 1.4:
		if want.length() > 0.1 and Vector2(u.pos.x - float(k.sx), u.pos.z - float(k.sz)).length() < 0.5:
			var side := Vector2(-want.y, want.x) * (1.0 if randf() < 0.5 else -1.0); k.dodge = 0.7; k.dodge_dir = (side + want * -0.3).normalized(); k.repath = true; k.think_t = 0.7
		k.stuck_t = 0.0; k.sx = u.pos.x; k.sz = u.pos.z
	if blocked and float(k.dodge) <= 0.0 and want.length() > 0.1: u.strafe *= -1.0
	# facing: the enemy it fights, else the way it walks, else where the mode wants it to look
	if shoot: var tp := feet(tg); en._turn_toward(u, atan2(tp.x - u.pos.x, tp.z - u.pos.z), 7.0, dt)
	elif mv.length() > 0.3: en._turn_toward(u, atan2(mv.x, mv.y), 7.0, dt)
	elif k.has("look"): var lk: Vector3 = k.look; en._turn_toward(u, atan2(lk.x - u.pos.x, lk.z - u.pos.z), 3.0, dt)
	if shoot:
		u.react -= dt
		var d := u.pos.distance_to(feet(tg))
		if u.react <= 0.0 and d < float(GUNS[k.gun][10]): _burst(u, tg, dt)
	else:
		u.react = maxf(u.react, 0.35); u.burst = 0
		var st = null if held else mode.spare_target(u)   # nothing to fight: the mode's things to shoot (traps on the track)
		if st != null:
			en._turn_toward(u, atan2((st as Vector3).x - u.pos.x, (st as Vector3).z - u.pos.z), 7.0, dt)
			u.fire_t -= dt
			if u.fire_t <= 0.0: u.fire_t = randf_range(0.5, 0.8); _shot_at(u, st, GUNS[k.gun])
	if not held or float(k.get("slip_t", 0.0)) > 0.0: toys._walk(u, minf(sp, (mv.length())), dt, shoot, aim_at(tg) if shoot else null)
	if k.carrying != null and not k.has("rig") and not k.has("fig") and not k.has("blk"): u.arm_l.rotation = Vector3(-2.7, 0, 0.25); u.arm_r.rotation = Vector3(-2.7, 0, -0.25)   # held up over its head (a soldier's, an action figure's and a brick figure's own poses have it: ToyArt.carry, FigureArt.carry, BrickArt.carry)

func _burst(u: Enemies.Foe, t, dt: float) -> void:
	var G: Array = GUNS[u.k.gun]
	u.fire_t -= dt * share(u)
	if u.burst > 0:
		u.burst_t -= dt
		if u.burst_t <= 0.0: u.burst -= 1; u.burst_t = G[2]; _shot(u, t, G)
	elif u.fire_t <= 0.0: u.burst = randi_range(G[0], G[1]); u.burst_t = 0.0; u.fire_t = randf_range(G[3], G[4])

## how much faster a toy shoots: a wind-up robot of its own side close by shares its battery (ToyFoes.SHARE_R, SHARE_MUL;
## looked up twice a second). A robot itself shoots as it does
func share(u: Enemies.Foe) -> float:
	if u.type == "rc": return 1.0
	if float(u.k.get("share_at", -1.0)) > clock: return float(u.k.get("share", 1.0))
	u.k.share_at = clock + 0.5; u.k.share = 1.0
	for o in (allies if str(u.k.team) == "us" else en.list):
		if o.type == "rc" and o.alive and o.k.has("team") and not bool(o.k.get("gone", false)) and o.pos.distance_to(u.pos) < ToyFoes.SHARE_R: u.k.share = ToyFoes.SHARE_MUL; break
	return float(u.k.share)

## where a toy aims at whom it fights (the middle of a toy, your chest)
func aim_at(t) -> Vector3:
	var tp := feet(t); return Vector3(tp.x, tp.y + (1.25 if t is Player else 1.0 * t.scale), tp.z)

func _shot(u: Enemies.Foe, t, G: Array) -> void:
	var mz := en.muzzle_of(u); var tp := feet(t); var d := mz.distance_to(tp); var lead: Vector3 = vel_of(t) * d / (float(G[5]) * 1.3)
	var aim := aim_at(t) + Vector3(lead.x, 0.0, lead.z)
	for i in int(G[9]): proj.bullet(mz, aim, G[5], float(G[6]) * u.dmg_mul, float(G[7]) + d * float(G[8]), u.k.team, str(u.k.gun))
	Snd.play(G[11], 1.0, mz); u.k.reveal = 1.5; mode.on_shot(u)
	if u.type == "soldier" or u.type == "rc": toys.flash(mz)   # (a plastic soldier's green flash, and a robot's)
	if u.k.has("fig"): toys.fig_shot(u)   # (an action figure's water gun pumped again)

func _shot_at(u: Enemies.Foe, at: Vector3, G: Array) -> void:
	var mz := en.muzzle_of(u)
	proj.bullet(mz, at, G[5], float(G[6]) * u.dmg_mul, 0.08, u.k.team, "blaster" if u.type == "rc" else "")
	Snd.play(G[11], 1.0, mz); mode.on_shot(u)
	if u.type == "soldier" or u.type == "rc": toys.flash(mz)

# ---------------- the wind-up robots (1.46.0) ----------------
## a wind-up robot of either side: on its treads to where the mode sends it (on the floor only: it cannot climb), and an
## enemy close in front of it on its own level, it drives at him flat out to ram him; over its treads it fights as the room's
## own do (ToyFoes.team_act: its blaster, its missiles, its bomb). Held still (bedtime) it stands: only a slippery floor
## moves it. How fast it goes is its kind's (pace: a toy told to stand, speed 0, stands)
func _bot_unit(u: Enemies.Foe, dt: float) -> void:
	var k := u.k
	var held := mode.hold(u)
	k.think_t = float(k.think_t) - dt
	if float(k.think_t) <= 0.0:
		k.think_t = randf_range(0.3, 0.42)
		k.tgt = null if held else _target(u)
		_set_goal(u, mode.goal(u))
	var tg = k.tgt
	if tg != null and not alive(tg): tg = null; k.tgt = null
	var slip: Vector2 = k.get("slip", Vector2.ZERO)
	var before := u.pos
	if held:
		k.v = 0.0; k.back_t = 0.0; u.vel = Vector3.ZERO
		en._ground_move(u, slip.x, slip.y, dt); k.moved = before.distance_to(u.pos) / maxf(dt, 0.0001)
		toys.team_act(u, dt, null, null, true); return
	var pace := clampf(u.speed / float(u.T.speed), 0.0, 1.2)
	var want_yaw := u.yaw; var top := 0.0; var tp := feet(tg) if tg != null else u.pos
	if tg != null and absf(tp.y - u.pos.y) < 1.2 and Vector2(tp.x - u.pos.x, tp.z - u.pos.z).length() < RAM_R and Phys.line_of_sight(u.pos + Vector3(0, 0.6, 0), tp + Vector3(0, 0.6, 0)) and not Throws.smoked(u.pos + Vector3(0, 0.6, 0), tp + Vector3(0, 0.6, 0)):
		# at him: straight on, flat out once it points his way
		want_yaw = atan2(tp.x - u.pos.x, tp.z - u.pos.z); var err := absf(wrapf(want_yaw - u.yaw, -PI, PI))
		top = ToyFoes.RC_TOP if err < 0.5 else (4.0 if err < 1.2 else 1.0)
	else:
		var st := _steer(u)
		if st != Vector2.ZERO:   # on its way: slower while it turns, and as it comes in to where it is going
			want_yaw = atan2(st.x, st.y); var err := absf(wrapf(want_yaw - u.yaw, -PI, PI))
			top = BOT_CRUISE if err < 0.5 else (2.0 if err < 1.2 else 0.6)
			var path: Array = k.path; var end: Vector3 = path[path.size() - 1]
			top = minf(top, maxf(1.5, Vector2(end.x - u.pos.x, end.z - u.pos.z).length() * 0.8))
		elif tg != null:   # there, and someone to fight round the back: it turns on its treads where its waist does not reach
			var face := wrapf(atan2(tp.x - u.pos.x, tp.z - u.pos.z) - u.yaw, -PI, PI)
			if absf(face) > ToyFoes.WAIST_MAX - 0.3: want_yaw = u.yaw + face
		elif k.has("look"):
			var lk: Vector3 = k.look; want_yaw = atan2(lk.x - u.pos.x, lk.z - u.pos.z)
	toys.team_drive(u, dt, want_yaw, top * pace, slip)
	k.moved = before.distance_to(u.pos) / maxf(dt, 0.0001)
	_ram(u, tg)
	var spare = mode.spare_target(u) if tg == null else null   # nothing to fight: the mode's things to shoot (a fortress, a trap)
	toys.team_act(u, dt, tg, spare)

## a robot at speed meets whom it drives at: a blow, the harder the faster it goes (as the sweep's at you), and a shove; then it
## backs off, facing him, and comes again
func _ram(u: Enemies.Foe, tg) -> bool:
	var k := u.k; var v := float(k.v)
	if tg == null or float(k.back_t) > 0.0 or v <= 5.0: return false
	var tp := feet(tg); var to := Vector2(tp.x - u.pos.x, tp.z - u.pos.z); var dist := to.length()
	var r: float = Player.R if tg is Player else float(tg.R)
	if dist > float(u.foot.z1) + r + 0.5 or absf(tp.y - u.pos.y) > 1.5: return false
	var hit := (10.0 + 15.0 * clampf(v / ToyFoes.RC_TOP, 0.0, 1.0)) * u.dmg_mul; var dir := to / maxf(dist, 0.001); var push := 4.0 + v * 0.5
	var at := tp + Vector3(0, 1.0, 0)
	if tg is Player:
		player.hurt(hit, u.pos, "body"); player.vel.x += dir.x * push; player.vel.z += dir.y * push
	elif str(tg.k.team) == "them":
		tg.k.by_ally = true; en.damage(tg, hit, at, Vector3(dir.x, 0.0, dir.y), false); tg.k.by_ally = false
		tg.vel.x += dir.x * push; tg.vel.z += dir.y * push
	else:
		tg.vel.x += dir.x * push; tg.vel.z += dir.y * push
		hurt_ally(tg, hit, u.pos, at)
	Snd.play("thud", 1.0, u.pos); Snd.play("metal", 1.0, u.pos)
	u.vel = Vector3.ZERO; toys._rc_back(u, atan2(to.x, to.y), 1.5); k.v = 0.0
	return true

## a blast of one side's (a robot's bomb or missile, a robot's battery bursting) hurts the other side's toys near it, by how
## near (from all of it on the spot to a quarter at its edge; nothing through a wall)
func blast_units(c: Vector3, radius: float, dmg: float, team: String) -> void:
	for u in units("them" if team == "us" else "us"):
		var body: Vector3 = u.pos + Vector3(0, 0.9 * u.scale, 0); var d := c.distance_to(body); var reach: float = radius + u.R
		if d >= reach or not Phys.line_of_sight(c + Vector3(0, 0.15, 0), u.pos + Vector3(0, 1.2 * u.scale, 0)): continue
		var hit := roundf(dmg * clampf(1.0 - d / reach, 0.25, 1.0)); var dir := Vector3(body.x - c.x, 0.0, body.z - c.z)
		dir = dir.normalized() if dir.length() > 0.01 else Vector3(0, 0, 1)
		if team == "us": u.k.by_ally = true; en.blast = true; en.damage(u, hit, body, dir, false); en.blast = false; u.k.by_ally = false
		else: hurt_ally(u, hit, c, body)

## someone of this side has his body (feet to head) within r of p (where a robot's missile goes off on whom it meets)
func body_near(p: Vector3, team: String, r: float) -> bool:
	for u in (allies if team == "us" else en.list):
		if not u.alive or bool(u.k.get("gone", false)) or not u.k.has("team"): continue
		if p.y < u.pos.y - r or p.y > u.pos.y + u.H + r or absf(p.x - u.pos.x) > r + u.R or absf(p.z - u.pos.z) > r + u.R: continue
		if Vector2(p.x - u.pos.x, p.z - u.pos.z).length() < r + u.R: return true
	return false

## where a toy and its health bar are drawn (the enemies' own loop does this for theirs)
func place(u: Enemies.Foe) -> void:
	if u.g.position != u.pos: u.g.position = u.pos
	if absf(u.g.rotation.y - u.yaw) > 0.00001: u.g.rotation.y = u.yaw
	if u.hp < u.max_hp and u.g.visible and not bool(u.k.get("gone", false)):
		u.bar.visible = true; u.bar.position = Vector3(u.pos.x, u.pos.y + u.H + 0.4 * u.scale, u.pos.z)
		u.bar.set_frac(u.hp / u.max_hp)
	else: u.bar.visible = false

# ---------------- hits ----------------
## the toys a bullet could meet this frame, near the way it goes: ours for theirs, theirs for ours
func bullet_cands(from: Vector3, to: Vector3, team: String) -> Array:
	var out: Array = []; var lo := Vector3(minf(from.x, to.x), minf(from.y, to.y), minf(from.z, to.z)) - Vector3(1.2, 2.2, 1.2); var hi := Vector3(maxf(from.x, to.x), maxf(from.y, to.y), maxf(from.z, to.z)) + Vector3(1.2, 0.5, 1.2)
	var pool: Array = allies if team == "them" else en.list
	for u in pool:
		if not u.alive or bool(u.k.get("gone", false)) or not u.k.has("team"): continue
		var p: Vector3 = u.pos
		if p.x < lo.x or p.x > hi.x or p.z < lo.z or p.z > hi.z or p.y < lo.y or p.y > hi.y: continue
		out.push_back(u)
	return out

func bullet_hits(u: Enemies.Foe, p: Vector3) -> bool:
	var r := u.R + 0.12
	if absf(p.x - u.pos.x) > r or absf(p.z - u.pos.z) > r: return false
	if Vector2(p.x - u.pos.x, p.z - u.pos.z).length() > r: return false
	return p.y > u.pos.y + 0.05 and p.y < u.pos.y + u.H + 0.1

## a bullet reached a toy: theirs is hurt as the player's shots hurt it (but pays nothing); ours loses health
func bullet_hit(u: Enemies.Foe, p: Vector3, dmg: float, vel: Vector3, src: Vector3) -> void:
	var weak := p.y > u.pos.y + u.H - 0.34
	if u.k.team == "them":
		u.k.by_ally = true; en.damage(u, dmg * (1.5 if weak else 1.0), p, vel.normalized(), weak); u.k.by_ally = false
	else: hurt_ally(u, dmg * (1.5 if weak else 1.0), src, p, weak)

func hurt_ally(a: Enemies.Foe, dmg: float, from: Vector3, at = null, weak := false) -> void:
	if not a.alive or bool(a.k.get("gone", false)): return
	a.hp -= dmg; a.flinch = 1.0
	if fx: fx.sparks(a.pos + Vector3(0, 1.1, 0), 3, [0.6, 0.75, 1.0], 2.5)
	var away := Vector3(a.pos.x - from.x, 0.0, a.pos.z - from.z)
	toys.brk.struck(a, at if at != null else a.pos + Vector3(0, 1.1, 0), away.normalized() if away.length() > 0.01 else Vector3(0, 0, 1), weak, dmg)   # (what the hit leaves on him)
	if a.hp <= 0.0: ally_down(a, "them", from)

## one of ours falls: he tips over where he stood, drops what he carried, and is back at the base later
func ally_down(a: Enemies.Foe, by: String, from := Vector3.ZERO) -> void:
	if not a.alive: return
	var seen: bool = a.g.visible
	a.alive = false; a.dead_t = 0.0; a.bar.visible = false; a.g.visible = true
	var dir := (a.pos - from).normalized() if from != Vector3.ZERO else Vector3(0, 0, 1)
	a.fall_dir = 1.0 if sin(a.yaw) * dir.x + cos(a.yaw) * dir.z > 0.0 else -1.0
	allies.erase(a); en.dying.push_back(a); Snd.play("thud", 1.0, a.pos)
	if a.type == "rc": _bursts.push_back(a)   # (a robot's battery bursts: at the end of the turn, update)
	toys.brk.fell(a, false, dir, seen)   # (a plastic soldier: he topples stiff on his base; a robot runs wild as its key unwinds)
	mode.on_ally_down(a, by)
	if by != "box": queue.push_back({"team": "us", "type": str(a.k.type0), "opts": a.k.spawn_opts, "t": BACK.us})
	if by == "them": score.them = int(score.them) + 1
	game.say_feed("아군 로봇이 쓰러졌습니다" if a.type == "rc" else "아군 병정이 쓰러졌습니다")

## one of theirs fell (to your shot or one of ours): the pay, the line in the feed, the point, and he comes back
func on_kill(e: Enemies.Foe, weak: bool) -> void:
	var by := "ally" if bool(e.k.get("by_ally", false)) else "player"
	if by == "player": game.kills += 1; game.stats.kills += 1
	if weak and by == "player": game.stats.heads += 1
	var pay := 0 if (game.replay or by != "player") else roundi(float(e.T.get("money", 1000)) * KILL_PAY * (1.5 if weak else 1.0)) * Store.PAY
	Store.save.money += pay; game.stats.earned += pay; Store.persist()
	Snd.play("kill")
	if pay > 0: Snd.play("coin"); game._say(game.on_pay, [pay])
	game._say(game.feed, [(str(e.T.name) + (" · 머리 명중" if weak else " 처치")) if by == "player" else "아군이 " + str(e.T.name) + " 처치", pay, weak])
	score.us = int(score.us) + 1
	mode.on_kill(e, by)
	queue.push_back({"team": "them", "type": str(e.k.type0), "opts": e.k.spawn_opts, "t": BACK.them})

## you fell: the mode takes what you had, and you are back at your base in a few seconds
func player_down(why := "dead", wait := PLAYER_BACK) -> void:
	if player.out: return
	player.out = true; player.hp = 0.0; player.vel = Vector3.ZERO; player.jet_end(); down_t = wait; down_why = why
	if room != null: room.riding = null
	guns.trigger = false; guns.ads_held = false; guns.reload_t = 0.0
	if why == "dead": score.them = int(score.them) + 1
	mode.on_player_down()
	if why == "dead": game.say_banner("쓰러졌습니다", "%d초 뒤 아군 기지에서 다시 출동합니다" % ceili(wait), 2.0); Snd.play("thud")

func _player_back() -> void:
	var p := mode.spawn_at("us", "player")
	player.reset(p.x, p.z, face_in(p)); player.pos.y = p.y; player.out = false; player.invuln = 2.0; down_t = 0.0
	guns.reset(game.layout()); guns.lock_to = ""
	mode.on_respawn(player, "us"); Snd.play("spawn")
	toys.brk.pack(player.pos, Vector3(-sin(player.yaw), 0.0, -cos(player.yaw)), "us", true); player.shake = maxf(player.shake, 0.25)   # (out of a new package)
	game.say_banner("다시 출동", "아군 기지", 1.4)

# ---------------- the match's turn ----------------
func update(dt: float) -> void:
	clock += dt
	if down_t > 0.0 and not bool(game.ended):
		down_t -= dt
		if down_t <= 0.0: _player_back()
	for i in range(queue.size() - 1, -1, -1):
		var q: Dictionary = queue[i]; q.t = float(q.t) - dt
		if float(q.t) > 0.0 or bool(game.ended): continue
		queue.remove_at(i)
		var at := mode.spawn_at(q.team, str(q.opts.get("job", q.type)))
		var back := add_unit(q.team, q.type, at, q.opts)
		if fx: fx.spark(at + Vector3(0, 1.0, 0))
		toys.brk.pack(back.pos, Vector3(sin(back.yaw), 0.0, cos(back.yaw)), q.team)   # (out of a new package)
	for a in allies.duplicate():
		if not a.alive: continue
		a.lod -= dt
		if a.lod <= 0.0:   # (ours are not on the enemies' list, which looks at its own: how far off each is, for how it is drawn)
			a.lod = 0.4; a.dist = Vector2(player.pos.x - a.pos.x, player.pos.z - a.pos.z).length(); toys.lod(a, en.phone, en.esh)
		unit(a, dt); place(a)
		if a.alive and not bool(a.k.get("gone", false)) and en.animals.m == null: en._keep_out(a)
	while not _bursts.is_empty(): toys.rc_burst(_bursts.pop_front())   # (ours that fell this turn: out here, not in the middle of the enemies' own turn)
	_part_allies()
	mode.update(dt)

## our soldiers do not stand inside one another
func _part_allies() -> void:
	for i in allies.size():
		var a: Enemies.Foe = allies[i]
		if not a.alive: continue
		for j in range(i + 1, allies.size()):
			var b: Enemies.Foe = allies[j]
			if not b.alive or absf(a.pos.y - b.pos.y) > 1.2: continue
			var d := Vector2(b.pos.x - a.pos.x, b.pos.z - a.pos.z); var l := d.length(); var r := a.R + b.R + 0.1
			if l < r and l > 0.001:
				var push := d / l * (r - l) * 0.5
				a.pos = Phys.move_xz(a.pos, -push.x, -push.y, a.R, a.H, 0.0)[0]; b.pos = Phys.move_xz(b.pos, push.x, push.y, b.R, b.H, 0.0)[0]

func clear() -> void:
	mode.cleanup()
	for a in allies:
		if is_instance_valid(a.g): a.g.queue_free()
		if is_instance_valid(a.bar): a.bar.queue_free()
	allies.clear(); queue.clear(); _bursts.clear()

## the way to face from a place to look at the middle of the room (your turn: 0 looks north, along -z)
static func face_in(p: Vector3) -> float:
	if Vector2(p.x, p.z).length() < 1.0: return 0.0
	return atan2(p.x, p.z)

## the line in the pause screen and the map's heading
func summary() -> String: return mode.pause_line()
