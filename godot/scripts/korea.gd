class_name Korea
extends RefCounted
## Stage 8's land ((다음 버전), the owner's): the whole Korean peninsula as a relief map, some 400 m from Jeju to the Tumen, on which
## the war is played out (War). The land goes up in steps of 0.3 m like the layers of such a map; the sea and the rivers are
## shallow pools (the world's floor, y 0). The places are set down by hand, not a survey's: south of the military demarcation
## line the browser's stage 8's, north of it as an atlas has them, near enough.
## x east, z south, a cell a square metre. LEVEL says how many steps up each cell stands (0: water). Two cells that touch, by a
## side or a corner, are never more than one step apart, so everything drives up any slope there is.
## What it looks like is KoreaArt's (koreaart.gd); what is fought on it is War's (war.gd).

const X0 := -160.0; const Z0 := -336.0           # the map's north-west corner
const NX := 320; const NZ := 480                 # cells each way
const STEP := 0.3
const LON0 := 128.28; const LAT0 := 35.9; const KX := 35.6; const KZ := 44.4   # metres to a degree
const PEAK := 5.4 / 1950.0          # how high a metre of the real mountains stands
const START := Vector2(127.9, 33.5) # where the player's own body is left meanwhile: the sea east of Jeju
const FENCE_H := 1.1

## the demarcation line, west to east; the coast from its east end round to its west; what lies north; the line at sea; the rivers
## (all [longitude, latitude]); the ranges: how wide (m), then [longitude, latitude, height]
const BORDER := [[126.68, 37.78],[126.68, 37.86],[126.69, 37.95],[126.80, 37.98],[126.95, 38.10],[127.10, 38.22],[127.12, 38.29],[127.30, 38.33],[127.60, 38.33],[127.85, 38.32],[128.05, 38.31],[128.20, 38.36],[128.30, 38.47],[128.33, 38.58],
	[128.36, 38.615]]
const COAST := [[128.36, 38.615],[128.42, 38.53],[128.46, 38.45],[128.53, 38.32],[128.60, 38.21],[128.70, 38.10],[128.76, 38.00],[128.83, 37.89],[128.95, 37.79],[129.03, 37.70],[129.14, 37.52],[129.19, 37.44],[129.30, 37.30],[129.35, 37.18],
	[129.42, 37.00],[129.42, 36.85],[129.46, 36.68],[129.42, 36.50],[129.44, 36.36],[129.39, 36.22],[129.39, 36.10],[129.38, 36.03],[129.43, 35.99],[129.50, 36.02],[129.57, 36.08],[129.56, 35.98],[129.53, 35.87],[129.50, 35.75],
	[129.47, 35.63],[129.44, 35.50],[129.37, 35.40],[129.35, 35.33],[129.28, 35.25],[129.22, 35.18],[129.16, 35.155],[129.09, 35.09],[129.03, 35.06],[128.97, 35.05],[128.93, 35.09],[128.83, 35.09],[128.75, 35.08],[128.65, 35.11],
	[128.58, 35.19],[128.57, 35.10],[128.50, 35.05],[128.42, 35.04],[128.45, 34.95],[128.43, 34.83],[128.35, 34.87],[128.30, 34.93],[128.15, 34.92],[128.06, 34.97],[127.95, 34.95],[127.85, 34.95],[127.77, 34.95],[127.72, 34.90],
	[127.77, 34.82],[127.78, 34.74],[127.68, 34.71],[127.62, 34.65],[127.60, 34.75],[127.57, 34.82],[127.48, 34.87],[127.42, 34.80],[127.38, 34.73],[127.50, 34.62],[127.47, 34.53],[127.35, 34.47],[127.20, 34.46],[127.13, 34.54],
	[127.18, 34.62],[127.25, 34.70],[127.20, 34.75],[127.05, 34.66],[126.93, 34.56],[126.92, 34.45],[126.82, 34.42],[126.77, 34.55],[126.72, 34.45],[126.60, 34.35],[126.52, 34.30],[126.47, 34.38],[126.50, 34.50],[126.40, 34.55],
	[126.28, 34.60],[126.30, 34.72],[126.38, 34.78],[126.40, 34.85],[126.30, 34.90],[126.28, 35.02],[126.38, 35.05],[126.35, 35.15],[126.32, 35.23],[126.40, 35.33],[126.45, 35.43],[126.50, 35.52],[126.62, 35.55],[126.47, 35.63],
	[126.55, 35.72],[126.68, 35.77],[126.62, 35.85],[126.58, 35.95],[126.70, 35.99],[126.65, 36.02],[126.50, 36.13],[126.53, 36.28],[126.50, 36.36],[126.42, 36.42],[126.36, 36.42],[126.32, 36.55],[126.22, 36.62],[126.14, 36.70],
	[126.13, 36.80],[126.25, 36.88],[126.30, 36.97],[126.40, 37.00],[126.50, 37.02],[126.62, 37.00],[126.75, 36.96],[126.83, 36.95],[126.82, 37.03],[126.75, 37.08],[126.68, 37.16],[126.72, 37.25],[126.60, 37.30],[126.65, 37.38],
	[126.62, 37.47],[126.60, 37.58],[126.55, 37.67],[126.58, 37.75],[126.68, 37.78]]
## ...the North's, from the line's west end round by the west coast, the Yalu, Paektu, the Tumen and the east coast to its east end
const NORTH := [[126.68, 37.78],[126.50, 37.83],[126.20, 37.85],[126.00, 37.83],[125.80, 37.94],[125.70, 38.00],[125.58, 37.84],[125.45, 37.74],[125.28, 37.74],[125.12, 37.88],[125.02, 38.02],[124.68, 38.12],[124.90, 38.28],[125.02, 38.55],[125.15, 38.66],
	[125.38, 38.71],[125.22, 38.84],[125.15, 39.02],[125.33, 39.30],[125.38, 39.52],[125.20, 39.60],[124.92, 39.61],[124.70, 39.72],[124.50, 39.80],[124.37, 39.93],
	[124.40, 40.10],[124.62, 40.28],[124.90, 40.46],[125.05, 40.55],[125.40, 40.66],[125.70, 40.86],[125.95, 40.90],[126.10, 41.04],[126.30, 41.16],[126.52, 41.36],[126.66, 41.66],[126.90, 41.79],[127.08, 41.62],[127.28, 41.49],[127.62, 41.42],[128.05, 41.39],[128.20, 41.41],[128.30, 41.58],[128.12, 41.78],[128.04, 42.02],
	[128.30, 42.03],[128.62, 42.03],[128.95, 42.06],[129.22, 42.24],[129.50, 42.40],[129.76, 42.47],[129.82, 42.72],[129.96, 42.98],[130.12, 42.98],[130.26, 42.89],[130.36, 42.68],[130.56, 42.54],[130.66, 42.41],[130.70, 42.29],
	[130.52, 42.27],[130.40, 42.29],[130.30, 42.19],[130.12, 42.12],[129.98, 41.97],[129.84, 41.79],[129.70, 41.68],[129.76, 41.48],[129.72, 41.28],[129.70, 41.00],[129.73, 40.84],[129.45, 40.80],[129.24, 40.66],[129.05, 40.48],[128.85, 40.33],[128.58, 40.18],[128.30, 40.04],
	[128.00, 39.99],[127.85, 39.88],[127.62, 39.80],[127.53, 39.68],[127.50, 39.50],[127.38, 39.32],[127.48, 39.19],[127.62, 39.19],[127.80, 39.10],[127.96, 38.97],[128.15, 38.81],[128.26, 38.73],[128.36, 38.615]]
## what lies beyond the two border rivers, to the edges of the world
const ABROAD := [[130.70, 42.29],[130.92, 42.36],[131.30, 42.66],[132.00, 43.10],[133.40, 42.85],[133.40, 43.80],[123.00, 43.80],[123.00, 39.66],[123.60, 39.72],[124.10, 39.85],[124.37, 39.93]]
const WESTLINE := [[123.50, 38.09],[124.84, 38.07],[125.00, 37.98],[125.12, 37.80],[125.45, 37.67],[126.10, 37.735],[126.45, 37.795],[126.68, 37.78]]
const EASTLINE := [[128.36, 38.615],[128.60, 38.66],[133.20, 38.66]]
const RIVERS := [[[128.68, 37.25],[128.37, 37.18],[128.00, 36.99],[127.75, 37.20],[127.63, 37.30],[127.50, 37.48],[127.32, 37.53],[127.10, 37.525],[126.95, 37.515],[126.80, 37.60],[126.68, 37.72],[126.50, 37.79]],[[127.80, 38.10],[127.70, 37.90],
	[127.53, 37.75],[127.32, 37.53]],[[128.93, 36.93],[128.90, 36.70],[128.73, 36.55],[128.30, 36.55],[128.25, 36.40],[128.38, 36.13],[128.42, 35.85],[128.38, 35.60],[128.45, 35.40],[128.75, 35.38],[128.95, 35.28],[128.95, 35.00]],
	[[127.50, 35.80],[127.60, 36.00],[127.60, 36.25],[127.45, 36.43],[127.28, 36.50],[127.12, 36.46],[126.92, 36.28],[127.00, 36.12],[126.66, 35.99]],[[126.95, 35.30],[126.82, 35.12],[126.72, 35.02],[126.55, 34.88],[126.36, 34.79]],
	[[127.25, 35.60],[127.15, 35.45],[127.35, 35.30],[127.48, 35.20],[127.62, 35.17],[127.75, 35.00],[127.76, 34.90]],
	[[128.30, 41.58],[128.20, 41.41],[128.05, 41.39],[127.62, 41.42],[127.28, 41.49],[127.08, 41.62],[126.90, 41.79],[126.66, 41.66],[126.52, 41.36],[126.30, 41.16],[126.10, 41.04],[125.95, 40.90],[125.70, 40.86],[125.40, 40.66],[125.05, 40.55],[124.90, 40.46],[124.62, 40.28],[124.40, 40.10],[124.37, 39.90]],
	[[128.62, 42.03],[128.95, 42.06],[129.22, 42.24],[129.50, 42.40],[129.76, 42.47],[129.82, 42.72],[129.96, 42.98],[130.12, 42.98],[130.26, 42.89],[130.36, 42.68],[130.56, 42.54],[130.66, 42.41],[130.72, 42.26]],
	[[126.55, 39.85],[126.25, 39.55],[126.00, 39.25],[125.84, 39.08],[125.68, 38.98],[125.62, 38.84],[125.45, 38.72],[125.10, 38.70]],[[126.45, 40.24],[126.05, 39.95],[125.68, 39.70],[125.40, 39.57],[125.20, 39.55]],[[126.55, 38.42],[126.44, 38.10],[126.35, 37.90],[126.32, 37.76]]]
const RANGES := [[6.2, [[128.30, 38.52, 900], [128.42, 38.30, 1300], [128.46, 38.12, 1708], [128.50, 37.95, 1200], [128.55, 37.79, 1563], [128.75, 37.66, 1200], [128.93, 37.45, 1350], [128.95, 37.25, 1400], [128.92, 37.10, 1567], [128.75, 37.03, 1236], [128.48, 36.96, 1439], [128.25, 36.88, 1000], [128.10, 36.88, 1097], [127.97, 36.75, 900], [127.87, 36.54, 1058], [128.00, 36.25, 800], [127.90, 36.05, 1100], [127.75, 35.86, 1614], [127.65, 35.65, 1200], [127.58, 35.45, 1150], [127.73, 35.34, 1915], [127.53, 35.30, 1507]]],
	[5, [[129.00, 37.05, 1100], [129.15, 36.80, 1000], [129.20, 36.40, 800], [129.10, 36.10, 900], [129.00, 35.65, 1240], [129.05, 35.40, 900], [129.05, 35.25, 650]]],
	[5, [[127.90, 38.22, 1000], [127.52, 38.00, 1468], [127.25, 37.92, 900], [127.00, 37.67, 836]]],
	[5, [[128.45, 37.75, 1300], [128.20, 37.75, 1150], [128.05, 37.37, 1288], [128.00, 37.10, 700], [127.40, 36.78, 520], [126.95, 36.45, 620]]],
	[4.6, [[127.72, 35.80, 1000], [127.25, 35.70, 760], [126.88, 35.48, 763], [126.62, 35.38, 450]]],[4, [[127.55, 35.15, 800], [127.30, 34.99, 884], [127.00, 34.85, 600]]],
	[3.6, [[128.10, 35.82, 1430], [128.14, 35.80, 1430]]], [4, [[128.62, 36.02, 1000], [128.75, 36.02, 1193]]], [3, [[127.18, 36.34, 845], [127.23, 36.35, 845]]],
	[3.2, [[127.00, 35.13, 1187], [127.02, 35.12, 1187]]], [2.6, [[126.70, 34.77, 809], [126.72, 34.76, 809]]], [2.8, [[127.10, 35.73, 793], [127.11, 35.72, 793]]], [2.6, [[126.96, 37.44, 632], [126.98, 37.44, 632]]],
	[3.4, [[128.52, 35.69, 1084], [128.55, 35.55, 800]]], [2, [[126.985, 37.552, 300], [126.99, 37.552, 300]]], [7, [[126.45, 33.36, 1500], [126.533, 33.362, 1950], [126.62, 33.37, 1400]]],
	[7, [[128.06, 42.00, 2744], [128.12, 41.86, 2500], [128.30, 41.72, 2000]]], [5.5, [[128.12, 41.90, 2500], [128.50, 41.60, 2000], [128.85, 41.20, 1900], [128.95, 40.88, 1200]]],
	[6, [[130.00, 42.32, 900], [129.60, 41.98, 1400], [129.20, 41.70, 2540], [128.90, 41.35, 2100], [128.55, 40.85, 1700], [128.10, 40.55, 1800], [127.75, 40.45, 1700]]], [8, [[127.20, 41.00, 1600], [127.60, 40.80, 1900], [128.00, 41.08, 1700]]],
	[6, [[126.90, 41.25, 1700], [126.95, 40.75, 2000], [126.90, 40.35, 2180], [126.78, 39.92, 1700], [126.84, 39.45, 1400], [127.00, 39.10, 1200], [127.20, 38.90, 1200], [127.70, 38.76, 1300], [128.10, 38.65, 1638]]],
	[5, [[126.50, 40.62, 1600], [126.00, 40.50, 1500], [125.50, 40.35, 1000], [125.10, 40.25, 800]]], [4.6, [[126.65, 40.10, 1700], [126.33, 40.03, 1909], [125.95, 40.10, 900], [125.55, 39.86, 500]]],
	[4.6, [[126.90, 39.00, 1000], [126.50, 38.85, 1100], [126.10, 38.62, 700], [125.70, 38.36, 600], [125.25, 38.46, 954]]], [4, [[126.75, 38.52, 800], [126.35, 38.30, 800], [125.90, 38.20, 700]]]]
## the islands: longitude, latitude, half as wide and half as long as they are (m), their turn, how high (Jeju's: Hallasan, in RANGES)
const ISLES := [[126.55, 33.38, 18.0, 10.5, -0.12, 0], [128.63, 34.88, 4.2, 5.4, 0.3, 560], [127.92, 34.81, 3.8, 4.2, 0, 700], [126.24, 34.46, 4.2, 3.8, 0.4, 480], [126.70, 34.33, 2.8, 2.5, 0, 600], [126.45, 37.70, 3.0, 3.9, 0, 460], [126.50, 37.49, 2.9, 2.2, 0.2, 170],
	[130.87, 37.50, 6.0, 5.4, 0, 984], [131.82, 37.25, 2.8, 2.6, 0, 420], [131.95, 37.21, 2.5, 2.4, 0, 340], [124.70, 37.95, 4.6, 3.8, 0.2, 200], [126.05, 34.85, 2.5, 2.6, 0, 250], [125.43, 34.68, 2.6, 2.5, 0, 370]]
## the towns: name, longitude, latitude, how many buildings, the tallest of them (m)
const CITIES := [["서울", 127.02, 37.565, 13, 7.0], ["인천", 126.72, 37.44, 4, 4.6], ["수원", 127.04, 37.22, 4, 4.0], ["춘천", 127.80, 37.88, 3, 3.0], ["속초", 128.50, 38.20, 2, 2.6], ["강릉", 128.82, 37.72, 3, 3.0], ["원주", 127.93, 37.34, 3, 3.0], ["충주", 127.93, 36.90, 2, 2.6], ["천안", 127.14, 36.84, 3, 3.4], ["청주", 127.53, 36.68, 4, 3.4], ["세종", 127.22, 36.60, 3, 3.4], ["대전", 127.38, 36.32, 5, 4.6],
	["군산", 126.78, 35.90, 2, 2.6], ["전주", 127.13, 35.83, 4, 3.0], ["광주", 126.87, 35.17, 6, 4.6], ["목포", 126.46, 34.82, 2, 2.8], ["순천", 127.46, 35.00, 2, 2.6], ["여수", 127.68, 34.79, 2, 2.8], ["진주", 128.10, 35.18, 3, 3.0], ["통영", 128.36, 34.96, 1, 2.2], ["창원", 128.62, 35.25, 4, 3.8], ["부산", 129.05, 35.18, 8, 6.6], ["울산", 129.32, 35.54, 4, 4.2], ["경주", 129.18, 35.83, 2, 1.8], ["포항", 129.32, 36.05, 3, 3.0], ["대구", 128.59, 35.87, 7, 5.4], ["안동", 128.72, 36.62, 2, 2.4],
	["제주", 126.53, 33.53, 2, 2.8], ["서귀포", 126.56, 33.22, 1, 2.2], ["울릉도", 130.89, 37.49, 1, 1.8], ["독도", 131.84, 37.245, 0, 0.0], ["백령도", 124.70, 37.95, 1, 1.8]]
## ...and the North's
const NORTH_CITIES := [["평양", 125.72, 39.06, 13, 6.6], ["남포", 125.46, 38.84, 3, 3.2], ["개성", 126.56, 37.99, 3, 2.6], ["해주", 125.72, 38.09, 3, 2.6], ["사리원", 125.76, 38.50, 3, 2.8], ["평강", 127.30, 38.46, 2, 2.2], ["원산", 127.36, 39.13, 4, 3.4], ["함흥", 127.55, 39.92, 5, 4.2], ["신포", 128.17, 40.08, 2, 2.2], ["신의주", 124.52, 40.05, 4, 3.2],
	["안주", 125.72, 39.60, 2, 2.4], ["구성", 125.24, 39.98, 2, 2.4], ["희천", 126.27, 40.18, 2, 2.4], ["강계", 126.59, 40.97, 3, 2.8], ["만포", 126.36, 41.09, 1, 2.2], ["혜산", 128.14, 41.31, 2, 2.4], ["김책", 129.14, 40.71, 2, 2.6], ["청진", 129.70, 41.81, 5, 3.8], ["나진", 130.26, 42.26, 2, 2.6], ["회령", 129.74, 42.36, 1, 2.2]]
const TINY := ["울릉도", "독도", "백령도"]
const PEAKS := [["한라산 1,947m", 126.533, 33.362], ["지리산 1,915m", 127.73, 35.337], ["설악산 1,708m", 128.44, 38.12], ["태백산 1,567m", 128.92, 37.10], ["덕유산 1,614m", 127.75, 35.86], ["백두산 2,744m", 128.06, 42.0], ["금강산 1,638m", 128.06, 38.67], ["묘향산 1,909m", 126.36, 40.02], ["관모봉 2,540m", 129.18, 41.70]]

static var LEVEL := PackedByteArray()   # (worked out once: the same every time)
static var NORTH_OF := PackedByteArray()   # 1: beyond the line, land and sea
static var AWAY := PackedByteArray()   # 1: beyond the Yalu and the Tumen
static var RIVER := PackedByteArray()   # 1: a river's water
static var FENCE := PackedByteArray()   # 1: the line's own cells
static var roads: AStarGrid2D = null   # how an army gets about: cells 2 m square (ROAD)
const ROAD := 2.0
static var lanes: AStarGrid2D = null   # how a ship does: cells 4 m square, all of one sea (LANE)
const LANE := 4.0

var world: World; var G: Node3D
var R: World.Rng
var props: Array = []               # what stands on the land: [x, z, how far to keep from it]
var buildings: Array = []           # [x, z, y of its foot, wide, tall, deep, the town's place in towns()]
var marks: Array = []               # the landmarks: {name, node, at, r, h, topple} (KoreaArt.landmarks)

var flags: Array = []               # {node, at, w (how wide), was, north (whose it was and is)} (KoreaArt.hoist)
var fence: MultiMeshInstance3D = null; var fence_at := PackedVector2Array()   # the line's fence, a piece at a time (what drives through takes it down)
var war: War = null                # the war on it (muster)
var tags_on := true; var _tag_k := 1.0
var name_tags: Array = []           # the towns' and the peaks' names

static func px(lon: float) -> float: return (lon - LON0) * KX
static func pz(lat: float) -> float: return (LAT0 - lat) * KZ
static func at(lon: float, lat: float) -> Vector2: return Vector2(px(lon), pz(lat))
static func line(l: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for p: Array in l: o.push_back(at(p[0], p[1]))
	return o
static func cx(x: float) -> int: return clampi(floori(x - X0), 0, NX - 1)
static func cz(z: float) -> int: return clampi(floori(z - Z0), 0, NZ - 1)
static func cell(x: float, z: float) -> int: return cz(z) * NX + cx(x)
static func mid(i: int, j: int) -> Vector2: return Vector2(i + 0.5 + X0, j + 0.5 + Z0)
static func level(x: float, z: float) -> int: return LEVEL[cell(x, z)]
static func top(x: float, z: float) -> float: return level(x, z) * STEP
static func inside(x: float, z: float) -> bool: return x > X0 and z > Z0 and x < X0 + NX and z < Z0 + NZ
## all the towns, the South's first
static var _towns_all: Array = []
static func towns() -> Array:
	if _towns_all.is_empty(): _towns_all = CITIES + NORTH_CITIES
	return _towns_all
static func city(name: String) -> Array:
	for c: Array in towns(): if c[0] == name: return c
	return CITIES[0]

# ---------------- the lie of the land ----------------
## the cells whose middles are inside a closed line get v
static func _fill(a: PackedByteArray, poly: PackedVector2Array, v: int) -> void:
	for j in NZ:
		var z := j + 0.5 + Z0; var xs: Array[float] = []; var q := poly[poly.size() - 1]
		for p in poly:
			if (p.y > z) != (q.y > z): xs.push_back((q.x - p.x) * (z - p.y) / (q.y - p.y) + p.x)
			q = p
		xs.sort()
		for k in range(0, xs.size() - 1, 2):
			for i in range(maxi(0, ceili(xs[k] - X0 - 0.5)), mini(NX - 1, floori(xs[k + 1] - X0 - 0.5)) + 1): a[j * NX + i] = v

## what `f` makes of every cell within r of the piece a-b: f(cell, how far off squared, how far along 0..1)
static func _along(a: Vector2, b: Vector2, r: float, f: Callable) -> void:
	var d := b - a; var l2 := maxf(d.length_squared(), 1e-6)
	for j in range(cz(minf(a.y, b.y) - r), cz(maxf(a.y, b.y) + r) + 1):
		for i in range(cx(minf(a.x, b.x) - r), cx(maxf(a.x, b.x) + r) + 1):
			var p := mid(i, j); var t := clampf((p - a).dot(d) / l2, 0.0, 1.0); var q := (a + d * t).distance_squared_to(p)
			if q < r * r: f.call(j * NX + i, q, t)

static func survey() -> void:
	if not LEVEL.is_empty(): return
	var n := NX * NZ
	var land := PackedByteArray(); land.resize(n); var high := PackedFloat32Array(); high.resize(n); var away := PackedByteArray(); away.resize(n)
	var river := PackedByteArray(); river.resize(n); var fence := PackedByteArray(); fence.resize(n)
	var border := line(BORDER); var coast := line(COAST); var north := line(NORTH); var beyond := line(ABROAD)
	var np := north.duplicate(); var back := border.slice(1, -1); back.reverse(); np.append_array(back); _fill(land, np, 1)
	var sp := border.duplicate(); sp.append_array(coast.slice(1, -1)); _fill(land, sp, 1)
	# (beyond the border rivers: from the Yalu's mouth up along the rivers to the Tumen's, and round by the edges of the world)
	var a0 := north.find(beyond[beyond.size() - 1]); var a1 := north.find(beyond[0]); var ap := north.slice(a0, a1); ap.append_array(beyond.slice(0, -1)); _fill(away, ap, 1)
	for c in n: if away[c] != 0: land[c] = 1
	for q: Array in ISLES:
		var c := at(q[0], q[1]); var cs := cos(float(q[4])); var sn := sin(float(q[4])); var m := maxf(q[2], q[3])
		for j in range(cz(c.y - m), cz(c.y + m) + 1):
			for i in range(cx(c.x - m), cx(c.x + m) + 1):
				var d := mid(i, j) - c; var r2 := Vector2((d.x * cs + d.y * sn) / float(q[2]), (-d.x * sn + d.y * cs) / float(q[3])).length_squared()
				if r2 < 1.0: land[j * NX + i] = 1; high[j * NX + i] = float(q[5]) * (1.0 - r2)
	# the ranges
	for g: Array in RANGES:
		var w: float = float(g[0]) * 0.86; var pts: Array = g[1]
		for s in range(1, pts.size()):
			var h0: float = pts[s - 1][2]; var h1: float = pts[s][2]
			_along(at(pts[s - 1][0], pts[s - 1][1]), at(pts[s][0], pts[s][1]), w * 2.6, func(c: int, d2: float, t: float) -> void:
				var q := d2 / (w * w); high[c] = maxf(high[c], lerpf(h0, h1, t) * (0.74 * exp(-q) + 0.26 * exp(-q / 5.0))))
	# each cell's level: the mountains, broken up by noise, and low hills between them
	var nz := FastNoiseLite.new(); nz.seed = 8; nz.noise_type = FastNoiseLite.TYPE_SIMPLEX; nz.frequency = 0.11; nz.fractal_octaves = 2
	var lv := PackedByteArray(); lv.resize(n)
	for c in n:
		if land[c] == 0: continue
		var v := nz.get_noise_2d(c % NX, c / NX)
		lv[c] = 1 + clampi(int((high[c] * PEAK * (0.95 + 0.4 * v) + maxf(0.0, v - 0.12) * 1.1) / STEP), 0, 40)
	# the towns stand on flat ground; the rivers run to the sea
	for q: Array in towns():
		var c := at(q[1], q[2]); var r := 2.5 + 1.9 * sqrt(float(q[3]))
		for j in range(cz(c.y - r), cz(c.y + r) + 1):
			for i in range(cx(c.x - r), cx(c.x + r) + 1):
				if mid(i, j).distance_to(c) < r: lv[j * NX + i] = mini(lv[j * NX + i], 1)
	for p in parade():
		for j in range(cz(p.y - 1.8), cz(p.y + 1.8) + 1):
			for i in range(cx(p.x - 1.8), cx(p.x + 1.8) + 1): if mid(i, j).distance_to(p) < 1.8: lv[j * NX + i] = mini(lv[j * NX + i], 1)
	for q: Array in RIVERS:
		var pts := line(q)
		for s in range(1, pts.size()):
			_along(pts[s - 1], pts[s], 0.95, func(c: int, _d: float, _t: float) -> void:
				if lv[c] > 0: lv[c] = 0; river[c] = 1)
	# no two cells that touch more than a step apart: there and back over the grid
	for j in NZ:
		for i in NX:
			var c := j * NX + i; var m: int = lv[c]
			if m < 2: continue
			if i == 0 or j == 0 or i == NX - 1: lv[c] = 1; continue
			lv[c] = mini(m, 1 + mini(mini(lv[c - 1], lv[c - NX]), mini(lv[c - NX - 1], lv[c - NX + 1])))
	for j in range(NZ - 1, -1, -1):
		for i in range(NX - 1, -1, -1):
			var c := j * NX + i; var m: int = lv[c]
			if m < 2: continue
			if i == NX - 1 or j == NZ - 1 or i == 0: lv[c] = 1; continue
			lv[c] = mini(m, 1 + mini(mini(lv[c + 1], lv[c + NX]), mini(lv[c + NX + 1], lv[c + NX - 1])))
	# the line, a chain of cells that touch by their sides, from edge to edge; and all that lies north of it
	var was := Vector2i(-1, -1); var l := border_line()
	for s in range(1, l.size()):
		var m := ceili(l[s].distance_to(l[s - 1]) / 0.2)
		for k in m + 1:
			var p := l[s - 1].lerp(l[s], float(k) / m)
			if p.x <= X0 or p.x >= X0 + NX: continue
			var c := Vector2i(cx(p.x), cz(p.y))
			if was.x >= 0 and c.x != was.x and c.y != was.y: fence[was.y * NX + c.x] = 1
			fence[c.y * NX + c.x] = 1; was = c
	var no := PackedByteArray(); no.resize(n); var todo: Array[int] = [0]; no[0] = 1
	while not todo.is_empty():
		var c: int = todo.pop_back(); var i := c % NX; var j := c / NX
		if i > 0 and no[c - 1] == 0 and fence[c - 1] == 0: no[c - 1] = 1; todo.push_back(c - 1)
		if i < NX - 1 and no[c + 1] == 0 and fence[c + 1] == 0: no[c + 1] = 1; todo.push_back(c + 1)
		if j > 0 and no[c - NX] == 0 and fence[c - NX] == 0: no[c - NX] = 1; todo.push_back(c - NX)
		if j < NZ - 1 and no[c + NX] == 0 and fence[c + NX] == 0: no[c + NX] = 1; todo.push_back(c + NX)
	LEVEL = lv; NORTH_OF = no; RIVER = river; FENCE = fence; AWAY = away
	_roads(); _lanes()

## the way Pyongyang's parade goes round, over and over: down the avenue before the flag, about the great hotel (WarWin); a place every 0.1 m
const PARADE := [Vector2(-91.4, -152.0), Vector2(-91.4, -140.2), Vector2(-99.5, -140.2), Vector2(-99.5, -152.0)]
static var _parade := PackedVector2Array()
static func parade() -> PackedVector2Array:
	if _parade.is_empty():
		const R0 := 1.4; var pts := PackedVector2Array()
		for i in 4:   # (each corner a quarter of a round)
			var c: Vector2 = PARADE[i]; var a := (PARADE[(i + 3) % 4] as Vector2 - c).normalized(); var b := (PARADE[(i + 1) % 4] as Vector2 - c).normalized(); var o := c + (a + b) * R0
			for k in 13: var q := PI * 0.5 * k / 12.0; pts.push_back(o - b * R0 * cos(q) - a * R0 * sin(q))
		pts.push_back(pts[0]); var left := 0.0
		for i in range(1, pts.size()):
			var l := pts[i].distance_to(pts[i - 1]); var d := left
			while d < l: _parade.push_back(pts[i - 1].lerp(pts[i], d / l)); d += 0.1
			left = d - l
	return _parade

## the whole line, out over both seas
static func border_line() -> PackedVector2Array:
	var l := line(WESTLINE); l.append_array(line(BORDER).slice(1)); l.append_array(line(EASTLINE).slice(1)); return l

## where an army can go: the land this side of the border rivers. A river is bridged slowly, a mountain climbed slowly
static func _roads() -> void:
	roads = AStarGrid2D.new(); roads.region = Rect2i(0, 0, NX / 2, NZ / 2); roads.cell_size = Vector2.ONE; roads.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; roads.update()
	for j in NZ / 2:
		for i in NX / 2:
			var wet := 0; var up := 0; var out := false
			for q: int in [0, 1, NX, NX + 1]:
				var c := j * 2 * NX + i * 2 + q
				if AWAY[c] != 0: out = true
				if LEVEL[c] == 0: wet += 1; if RIVER[c] == 0: out = out or wet > 1
				up += LEVEL[c]
			if out: roads.set_point_solid(Vector2i(i, j))
			else: roads.set_point_weight_scale(Vector2i(i, j), 1.0 + up * 0.07 + wet * 0.6)
## where a ship can go: the open sea, a metre and more off the land, every part of it to be reached from every other; slower close in
static func _lanes() -> void:
	const W := int(NX / LANE); const H := int(NZ / LANE); lanes = AStarGrid2D.new(); lanes.region = Rect2i(0, 0, W, H); lanes.cell_size = Vector2.ONE; lanes.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; lanes.update()
	var open := PackedByteArray(); open.resize(W * H); var bridge := at(129.32, 35.02)
	for j in H:
		for i in W:
			var dry := 0; var by := 0
			for b in range(j * 4 - 5, j * 4 + 9):
				for a in range(i * 4 - 5, i * 4 + 9):
					if a < 0 or b < 0 or a >= NX or b >= NZ: continue
					var c := b * NX + a; if LEVEL[c] == 0 and RIVER[c] == 0: continue
					by += 1; if a >= i * 4 - 1 and a <= i * 4 + 4 and b >= j * 4 - 1 and b <= j * 4 + 4: dry += 1
			var m := Vector2(X0 + (i + 0.5) * LANE, Z0 + (j + 0.5) * LANE); if absf(m.x - bridge.x) < 11.0 and absf(m.y - bridge.y) < 4.0: dry = 1   # (nor under the great bridge at Busan)
			open[j * W + i] = 0 if dry > 0 else 1; lanes.set_point_weight_scale(Vector2i(i, j), 1.0 + minf(2.0, by * 0.06))
	var todo: Array[int] = [(H - 1) * W]; open[todo[0]] = 2   # (from the map's south-west corner, all that hangs together)
	while not todo.is_empty():
		var c: int = todo.pop_back(); var i := c % W; var j := c / W
		for q: Vector2i in [Vector2i(i - 1, j), Vector2i(i + 1, j), Vector2i(i, j - 1), Vector2i(i, j + 1)]:
			if q.x >= 0 and q.y >= 0 and q.x < W and q.y < H and open[q.y * W + q.x] == 1: open[q.y * W + q.x] = 2; todo.push_back(q.y * W + q.x)
	for c in W * H: lanes.set_point_solid(Vector2i(c % W, c / W), open[c] != 2)
## which piece of land each cell of the roads is of (0: none an army can stand on): of two of one piece, there is a way from the one to the other
static var _parts := PackedInt32Array()
static func part(c: Vector2i) -> int:
	const W := NX / 2; const H := NZ / 2
	if _parts.is_empty():
		_parts.resize(W * H); var n := 0
		for c0 in W * H:
			if _parts[c0] != 0 or roads.is_point_solid(Vector2i(c0 % W, c0 / W)): continue
			n += 1; _parts[c0] = n; var todo: Array[int] = [c0]
			while not todo.is_empty():
				var a: int = todo.pop_back(); var i := a % W; var j := a / W
				for q: Vector2i in [Vector2i(i - 1, j), Vector2i(i + 1, j), Vector2i(i, j - 1), Vector2i(i, j + 1)]:
					if q.x >= 0 and q.y >= 0 and q.x < W and q.y < H and _parts[q.y * W + q.x] == 0 and not roads.is_point_solid(q): _parts[q.y * W + q.x] = n; todo.push_back(q.y * W + q.x)
	return _parts[c.y * W + c.x] if c.x >= 0 and c.y >= 0 and c.x < W and c.y < H else 0
## the nearest place to p on the piece of land `n`, within r metres (INF: none)
static func on_part(p: Vector2, n: int, r := 8.0) -> Vector2:
	var c := road_cell(p); var best := Vector2.INF; var bd := r; var k := ceili(r / ROAD)
	for a in range(-k, k + 1):
		for b in range(-k, k + 1):
			var q := c + Vector2i(a, b); if part(q) != n: continue
			var m := Vector2(X0 + (q.x + 0.5) * ROAD, Z0 + (q.y + 0.5) * ROAD); var d := m.distance_to(p); if d < bd: bd = d; best = m
	return best
static func lane_cell(p: Vector2) -> Vector2i: return Vector2i(clampi(int((p.x - X0) / LANE), 0, int(NX / LANE) - 1), clampi(int((p.y - Z0) / LANE), 0, int(NZ / LANE) - 1))
static func lane_mid(c: Vector2i) -> Vector2: return Vector2(X0 + (c.x + 0.5) * LANE, Z0 + (c.y + 0.5) * LANE)
static func afloat(p: Vector2) -> bool: return inside(p.x, p.y) and not lanes.is_point_solid(lane_cell(p))
## the nearest open water to p, within r cells of it (INF: none)
static func water(p: Vector2, r := 12) -> Vector2:
	var c := lane_cell(p); var best := Vector2.INF; var bd := INF
	for a in range(-r, r + 1):
		for b in range(-r, r + 1):
			var q := c + Vector2i(a, b); if not lanes.is_in_boundsv(q) or lanes.is_point_solid(q): continue
			var d := lane_mid(q).distance_squared_to(p); if d < bd: bd = d; best = lane_mid(q)
	return best
## the way from a to b over the sea; empty: there is none
static func sea_way(a: Vector2, b: Vector2) -> PackedVector2Array:
	var o := PackedVector2Array(); var p := water(a); var q := water(b); if not p.is_finite() or not q.is_finite(): return o
	for c in lanes.get_id_path(lane_cell(p), lane_cell(q)): o.push_back(lane_mid(c))
	return o
## where a landing at p comes in: {sea: the open water it starts from, shore: where it touches the land, dir: the way in}; {}: no sea by it. The
## nearest shore to p with water enough before it to run in over, from which an army gets on to p by land
static func beach(p: Vector2) -> Dictionary:
	var l := []; var c := lane_cell(p); const R := 11
	for a in range(-R, R + 1):
		for b in range(-R, R + 1):
			var q := c + Vector2i(a, b); if not lanes.is_in_boundsv(q) or lanes.is_point_solid(q): continue
			var s := lane_mid(q); var f := (p - s).normalized(); var run := 0.0
			while run < 26.0 and LEVEL[cell(s.x + f.x * run, s.y + f.y * run)] == 0: run += 0.5
			var e := s + f * run; if run < 6.0 or run >= 26.0 or run > s.distance_to(p) or e.distance_to(p) > 24.0 or AWAY[cell(e.x, e.y)] != 0: continue
			l.push_back([e.distance_to(p) + absf(run - 13.0) * 0.8, s, e, f])
	l.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for q: Array in l.slice(0, 24):
		var on := open_cell(q[2] + q[3] * 1.5); if on.x < 0: continue
		var by := Vector2(X0 + (on.x + 0.5) * ROAD, Z0 + (on.y + 0.5) * ROAD); if by.distance_to(q[2]) > 5.0: continue
		var w := way(by, p); if w.size() < 1 or w[-1].distance_to(p) > 6.0 or w.size() * ROAD > (q[2] as Vector2).distance_to(p) * 2.5 + 16.0: continue
		return {"sea": q[1], "shore": q[2], "dir": q[3], "part": part(on)}
	return {}

## what a place is called, for the film's captions (WarSubs): the town, its outskirts or which side of it, a mountain, the line, the sea before a town
static func place(p: Vector2) -> String:
	var t: Array = []; var d := INF
	for q: Array in towns(): var e := at(q[1], q[2]).distance_to(p) - 1.9 * sqrt(float(q[3])); if e < d: d = e; t = q
	var c := cell(p.x, p.y); var on := inside(p.x, p.y); var small := TINY.has(t[0])
	if not on or (LEVEL[c] == 0 and RIVER[c] == 0):
		if d < 20.0: return "%s 앞바다" % t[0]
		return "남해" if p.y > pz(34.4) and p.x < px(129.2) else ("서해" if p.x < px(127.0) else "동해")
	if AWAY[c] != 0: return "국경 너머"
	for q: Array in PEAKS: if at(q[1], q[2]).distance_to(p) < 7.0: return str(q[0]).get_slice(" ", 0)
	for a in range(-4, 5, 2): for b in range(-4, 5, 2): if FENCE[cell(p.x + a, p.y + b)] != 0 and d > 3.0: return "군사분계선"
	if d < 2.5: return str(t[0]) if small else "%s 시내" % t[0]
	if d < 12.0: return "%s 외곽" % t[0]
	var f := p - at(t[1], t[2]); return "%s %s" % [t[0], ("동쪽" if f.x > 0.0 else "서쪽") if absf(f.x) > absf(f.y) else ("남쪽" if f.y > 0.0 else "북쪽")]
static func road_cell(p: Vector2) -> Vector2i: return Vector2i(clampi(int((p.x - X0) / ROAD), 0, NX / 2 - 1), clampi(int((p.y - Z0) / ROAD), 0, NZ / 2 - 1))
## the nearest cell to p an army can stand on, within a few cells ((-1, -1): none)
static func open_cell(p: Vector2) -> Vector2i:
	var c := road_cell(p)
	for r in 6:
		var best := Vector2i(-1, -1); var bd := INF
		for a in range(-r, r + 1):
			for b in range(-r, r + 1):
				var q := c + Vector2i(a, b)
				if maxi(absi(a), absi(b)) != r or not roads.is_in_boundsv(q) or roads.is_point_solid(q): continue
				var d := Vector2(a, b).length(); if d < bd: bd = d; best = q
		if best.x >= 0: return best
	return Vector2i(-1, -1)
## the way from a to b (the middles of its cells, b itself last); empty: there is none
static func way(a: Vector2, b: Vector2) -> PackedVector2Array:
	var o := PackedVector2Array(); var p := open_cell(a); var q := open_cell(b)
	if p.x < 0 or q.x < 0: return o
	for c in roads.get_id_path(p, q): o.push_back(Vector2(X0 + (c.x + 0.5) * ROAD, Z0 + (c.y + 0.5) * ROAD))
	return o

# ---------------- what is built ----------------
func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R = World.Rng.new(int(S.seed)); survey()
	Phys.set_world_size(170.0); Phys.set_nav(174, 2.0)
	var s := at(START.x, START.y); w.start = {"x": s.x, "z": s.y, "yaw": 0.0}; w.spawns.clear()
	KoreaArt.land(G); KoreaArt.sea(G)
	KoreaArt.landmarks(self)
	for i in range(0, parade().size(), 12): var p := parade()[i]; props.push_back([p.x, p.y, 1.9 if p.x > -92.5 else (0.55 if p.y > -149.0 else 1.2)])   # (no house and no tree on the parade's way)
	KoreaArt.avenue(self); _towns(); KoreaArt.fence(self); KoreaArt.names(self); KoreaArt.woods(self)
	Phys.index_colliders(); Phys.build_nav()

## the names, as seen from y metres up: larger the higher, and from very high the great towns' alone
func tags_from(y: float) -> void:
	var k := clampf(y / 60.0, 1.0, 7.0); if absf(k - _tag_k) < 0.03 * _tag_k and (k > 1.0 or _tag_k == 1.0): return
	_tag_k = k
	for l: Label3D in name_tags: l.pixel_size = float(l.get_meta("tall")) / 72.0 * k; l.visible = _tag_seen(l)
func _tag_seen(l: Label3D) -> bool: return tags_on and (_tag_k < 3.0 or bool(l.get_meta("great")))
func show_tags(on: bool) -> void: tags_on = on; for l: Label3D in name_tags: l.visible = _tag_seen(l)

## the two armies stood on it, ready (Game, as the stage is set up)
func muster(plan := "all", s := 1) -> War:
	if war == null: war = War.new(); G.add_child(war); war.setup(world, plan, s)
	else: war.start(plan, s)
	return war

## nothing else is built there (nothing walks into it: the armies' ways go round by where they stand, not by boxes)
func solid(x0: float, z0: float, x1: float, z1: float, _y1: float, _kind := "concrete", keep := 1.5) -> void:
	props.push_back([(x0 + x1) * 0.5, (z0 + z1) * 0.5, maxf(x1 - x0, z1 - z0) * 0.5 + keep])
func clear_of(x: float, z: float, r: float) -> bool:
	return props.all(func(p: Array) -> bool: return Vector2(p[0] - x, p[1] - z).length() > float(p[2]) + r)
## are the cells within r of a place all as high, on the peninsula and off the line? their level, or 0
static func flat(x: float, z: float, r: float) -> int:
	var l := level(x, z)
	for j in range(cz(z - r), cz(z + r) + 1):
		for i in range(cx(x - r), cx(x + r) + 1): if LEVEL[j * NX + i] != l or AWAY[j * NX + i] != 0 or FENCE[j * NX + i] != 0: return 0
	return l

## the towns: blocks at the corners of a net of 3.4 m, the tallest in the middle (WarTown puts them up)
func _towns() -> void:
	var all := towns()
	for t in all.size():
		var q: Array = all[t]; var c := at(q[1], q[2]).round(); var net := []
		for a in range(-6, 7):
			for b in range(-6, 7): net.push_back([Vector2(a, b) * 3.4, Vector2(a, b).length() + R.next() * 0.8])
		net.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
		var n := 0; var most := int(q[3]) if int(q[3]) < 4 else int(q[3]) * 2
		for e: Array in net:
			if n >= most: break
			var p: Vector2 = c + e[0]; var l := flat(p.x, p.y, 1.1)
			if l == 0 or not clear_of(p.x, p.y, 1.1): continue
			var w := R.rng(1.5, 2.0); var d := R.rng(1.5, 2.0); var h := maxf(1.5, float(q[4]) * (1.0 - float(e[1]) / 9.0) * R.rng(0.6, 1.0)); var y := l * STEP
			buildings.push_back([p.x, p.y, y, w, h, d, t]); solid(p.x - w * 0.5, p.y - d * 0.5, p.x + w * 0.5, p.y + d * 0.5, y + h, "concrete", 0.5); n += 1
