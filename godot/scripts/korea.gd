class_name Korea
extends RefCounted
## Stage 8's land ((다음 버전), the owner's: "대한민국 전도"): the map of Korea south of the military demarcation line as a relief
## map one can walk over, some 190 m from Jeju to the fence. The land goes up in steps of 0.3 m like the layers of such a map; the
## sea and the rivers are shallow pools (the world's floor, y 0), so every island can be waded to. The places are the browser's
## stage 8's, set down by hand, not a survey's.
## x east, z south, a cell a square metre. LEVEL says how many steps up each cell stands (0: water). Two cells that touch, by a
## side or a corner, are never more than one step apart, so everybody walks up any slope there is.
## What it looks like is KoreaArt's (koreaart.gd).

const HALF := 144.0
const N := 288                      # cells each way
const STEP := 0.3
const LON0 := 128.28; const LAT0 := 35.9; const KX := 35.6; const KZ := 44.4   # metres to a degree
const PEAK := 5.4 / 1950.0          # how high a metre of the real mountains stands
const START := Vector2(127.9, 33.5) # where you are set down: in the sea east of Jeju, the whole land before you
const FENCE_H := 2.3
const AIR := 60.0                   # ...and how high nobody gets over it
const CLEAR := 28.0                 # nobody stands nearer to where you start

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
const NORTH := [[126.68, 37.78],[126.62, 37.82],[126.30, 37.83],[126.00, 37.78],[125.65, 37.76],[125.45, 37.86],[125.20, 38.02],[125.00, 38.14],[124.95, 38.25],[125.10, 38.60],[125.20, 39.30],[127.60, 39.30],[127.90, 39.05],[128.25, 38.80],
	[128.36, 38.615]]
const WESTLINE := [[124.00, 38.09],[124.84, 38.07],[125.00, 37.98],[125.12, 37.80],[125.45, 37.67],[126.10, 37.735],[126.45, 37.795],[126.68, 37.78]]
const EASTLINE := [[128.36, 38.615],[128.60, 38.66],[132.60, 38.66]]
const RIVERS := [[[128.68, 37.25],[128.37, 37.18],[128.00, 36.99],[127.75, 37.20],[127.63, 37.30],[127.50, 37.48],[127.32, 37.53],[127.10, 37.525],[126.95, 37.515],[126.80, 37.60],[126.68, 37.72],[126.50, 37.79]],[[127.80, 38.10],[127.70, 37.90],
	[127.53, 37.75],[127.32, 37.53]],[[128.93, 36.93],[128.90, 36.70],[128.73, 36.55],[128.30, 36.55],[128.25, 36.40],[128.38, 36.13],[128.42, 35.85],[128.38, 35.60],[128.45, 35.40],[128.75, 35.38],[128.95, 35.28],[128.95, 35.00]],
	[[127.50, 35.80],[127.60, 36.00],[127.60, 36.25],[127.45, 36.43],[127.28, 36.50],[127.12, 36.46],[126.92, 36.28],[127.00, 36.12],[126.66, 35.99]],[[126.95, 35.30],[126.82, 35.12],[126.72, 35.02],[126.55, 34.88],[126.36, 34.79]],
	[[127.25, 35.60],[127.15, 35.45],[127.35, 35.30],[127.48, 35.20],[127.62, 35.17],[127.75, 35.00],[127.76, 34.90]],]
const RANGES := [[6.2, [[128.30, 38.52, 900], [128.42, 38.30, 1300], [128.46, 38.12, 1708], [128.50, 37.95, 1200], [128.55, 37.79, 1563], [128.75, 37.66, 1200], [128.93, 37.45, 1350], [128.95, 37.25, 1400], [128.92, 37.10, 1567], [128.75, 37.03, 1236], [128.48, 36.96, 1439], [128.25, 36.88, 1000], [128.10, 36.88, 1097], [127.97, 36.75, 900], [127.87, 36.54, 1058], [128.00, 36.25, 800], [127.90, 36.05, 1100], [127.75, 35.86, 1614], [127.65, 35.65, 1200], [127.58, 35.45, 1150], [127.73, 35.34, 1915], [127.53, 35.30, 1507]]],
	[5, [[129.00, 37.05, 1100], [129.15, 36.80, 1000], [129.20, 36.40, 800], [129.10, 36.10, 900], [129.00, 35.65, 1240], [129.05, 35.40, 900], [129.05, 35.25, 650]]],
	[5, [[127.90, 38.22, 1000], [127.52, 38.00, 1468], [127.25, 37.92, 900], [127.00, 37.67, 836]]],
	[5, [[128.45, 37.75, 1300], [128.20, 37.75, 1150], [128.05, 37.37, 1288], [128.00, 37.10, 700], [127.40, 36.78, 520], [126.95, 36.45, 620]]],
	[4.6, [[127.72, 35.80, 1000], [127.25, 35.70, 760], [126.88, 35.48, 763], [126.62, 35.38, 450]]],[4, [[127.55, 35.15, 800], [127.30, 34.99, 884], [127.00, 34.85, 600]]],
	[3.6, [[128.10, 35.82, 1430], [128.14, 35.80, 1430]]], [4, [[128.62, 36.02, 1000], [128.75, 36.02, 1193]]], [3, [[127.18, 36.34, 845], [127.23, 36.35, 845]]],
	[3.2, [[127.00, 35.13, 1187], [127.02, 35.12, 1187]]], [2.6, [[126.70, 34.77, 809], [126.72, 34.76, 809]]], [2.8, [[127.10, 35.73, 793], [127.11, 35.72, 793]]], [2.6, [[126.96, 37.44, 632], [126.98, 37.44, 632]]],
	[3.4, [[128.52, 35.69, 1084], [128.55, 35.55, 800]]], [2, [[126.985, 37.552, 300], [126.99, 37.552, 300]]], [7, [[126.45, 33.36, 1500], [126.533, 33.362, 1950], [126.62, 33.37, 1400]]],]
## the islands: longitude, latitude, half as wide and half as long as they are (m), their turn, how high (Jeju's: Hallasan, in RANGES)
const ISLES := [[126.55, 33.38, 18.0, 10.5, -0.12, 0], [128.63, 34.88, 4.2, 5.4, 0.3, 560], [127.92, 34.81, 3.8, 4.2, 0, 700], [126.24, 34.46, 4.2, 3.8, 0.4, 480], [126.70, 34.33, 2.8, 2.5, 0, 600], [126.45, 37.70, 3.0, 3.9, 0, 460], [126.50, 37.49, 2.9, 2.2, 0.2, 170],
	[130.87, 37.50, 6.0, 5.4, 0, 984], [131.82, 37.25, 2.8, 2.6, 0, 420], [131.95, 37.21, 2.5, 2.4, 0, 340], [124.70, 37.95, 4.6, 3.8, 0.2, 200], [126.05, 34.85, 2.5, 2.6, 0, 250], [125.43, 34.68, 2.6, 2.5, 0, 370]]
## the towns: name, longitude, latitude, how many buildings, the tallest of them (m)
const CITIES := [["서울", 127.02, 37.565, 13, 7.0], ["인천", 126.72, 37.44, 4, 4.6], ["수원", 127.04, 37.22, 4, 4.0], ["춘천", 127.80, 37.88, 3, 3.0], ["속초", 128.50, 38.20, 2, 2.6], ["강릉", 128.82, 37.72, 3, 3.0], ["원주", 127.93, 37.34, 3, 3.0], ["충주", 127.93, 36.90, 2, 2.6], ["천안", 127.14, 36.84, 3, 3.4], ["청주", 127.53, 36.68, 4, 3.4], ["세종", 127.22, 36.60, 3, 3.4], ["대전", 127.38, 36.32, 5, 4.6],
	["군산", 126.78, 35.90, 2, 2.6], ["전주", 127.13, 35.83, 4, 3.0], ["광주", 126.87, 35.17, 6, 4.6], ["목포", 126.46, 34.82, 2, 2.8], ["순천", 127.46, 35.00, 2, 2.6], ["여수", 127.68, 34.79, 2, 2.8], ["진주", 128.10, 35.18, 3, 3.0], ["통영", 128.36, 34.96, 1, 2.2], ["창원", 128.62, 35.25, 4, 3.8], ["부산", 129.05, 35.18, 8, 6.6], ["울산", 129.32, 35.54, 4, 4.2], ["경주", 129.18, 35.83, 2, 1.8], ["포항", 129.32, 36.05, 3, 3.0], ["대구", 128.59, 35.87, 7, 5.4], ["안동", 128.72, 36.62, 2, 2.4],
	["제주", 126.53, 33.53, 2, 2.8], ["서귀포", 126.56, 33.22, 1, 2.2], ["울릉도", 130.89, 37.49, 1, 1.8], ["독도", 131.84, 37.245, 0, 0.0], ["백령도", 124.70, 37.95, 1, 1.8]]
const TINY := ["울릉도", "독도", "백령도"]
const PEAKS := [["한라산 1,947m", 126.533, 33.362], ["지리산 1,915m", 127.73, 35.337], ["설악산 1,708m", 128.44, 38.12], ["태백산 1,567m", 128.92, 37.10], ["덕유산 1,614m", 127.75, 35.86]]

static var LEVEL := PackedByteArray()   # (worked out once: the same every time)
static var NORTH_OF := PackedByteArray()   # 1: beyond the line, land and sea
static var RIVER := PackedByteArray()   # 1: a river's water
static var FENCE := PackedByteArray()   # 1: the line's own cells

var world: World; var G: Node3D
var R: World.Rng
var props: Array = []               # what stands on the land: [x, z, how far to keep from it]
var buildings: Array = []           # [x, z, y of its foot, wide, tall, deep]
var terrain_n := 0                  # (how many boxes the land is)

static func px(lon: float) -> float: return (lon - LON0) * KX
static func pz(lat: float) -> float: return (LAT0 - lat) * KZ
static func at(lon: float, lat: float) -> Vector2: return Vector2(px(lon), pz(lat))
static func line(l: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for p: Array in l: o.push_back(at(p[0], p[1]))
	return o
static func ci(v: float) -> int: return clampi(floori(v + HALF), 0, N - 1)
static func level(x: float, z: float) -> int: return LEVEL[ci(z) * N + ci(x)]
static func top(x: float, z: float) -> float: return level(x, z) * STEP
static func city(name: String) -> Array:
	for c: Array in CITIES: if c[0] == name: return c
	return CITIES[0]

# ---------------- the lie of the land ----------------
## the cells whose middles are inside a closed line get v
static func _fill(a: PackedByteArray, poly: PackedVector2Array, v: int) -> void:
	for j in N:
		var z := j + 0.5 - HALF; var xs: Array[float] = []; var q := poly[poly.size() - 1]
		for p in poly:
			if (p.y > z) != (q.y > z): xs.push_back((q.x - p.x) * (z - p.y) / (q.y - p.y) + p.x)
			q = p
		xs.sort()
		for k in range(0, xs.size() - 1, 2):
			for i in range(maxi(0, ceili(xs[k] + HALF - 0.5)), mini(N - 1, floori(xs[k + 1] + HALF - 0.5)) + 1): a[j * N + i] = v

## what `f` makes of every cell within r of the piece a-b: f(cell, how far off squared, how far along 0..1)
static func _along(a: Vector2, b: Vector2, r: float, f: Callable) -> void:
	var d := b - a; var l2 := maxf(d.length_squared(), 1e-6)
	for j in range(ci(minf(a.y, b.y) - r), ci(maxf(a.y, b.y) + r) + 1):
		for i in range(ci(minf(a.x, b.x) - r), ci(maxf(a.x, b.x) + r) + 1):
			var p := Vector2(i + 0.5 - HALF, j + 0.5 - HALF); var t := clampf((p - a).dot(d) / l2, 0.0, 1.0); var q := (a + d * t).distance_squared_to(p)
			if q < r * r: f.call(j * N + i, q, t)

static func survey() -> void:
	if not LEVEL.is_empty(): return
	var land := PackedByteArray(); land.resize(N * N); var high := PackedFloat32Array(); high.resize(N * N)
	var river := PackedByteArray(); river.resize(N * N); var fence := PackedByteArray(); fence.resize(N * N)
	var border := line(BORDER); var coast := line(COAST); var north := line(NORTH)
	var np := north.duplicate(); var back := border.slice(1, -1); back.reverse(); np.append_array(back); _fill(land, np, 2)
	var sp := border.duplicate(); sp.append_array(coast.slice(1, -1)); _fill(land, sp, 1)
	for q: Array in ISLES:
		var c := at(q[0], q[1]); var cs := cos(float(q[4])); var sn := sin(float(q[4])); var m := maxf(q[2], q[3])
		for j in range(ci(c.y - m), ci(c.y + m) + 1):
			for i in range(ci(c.x - m), ci(c.x + m) + 1):
				var d := Vector2(i + 0.5 - HALF, j + 0.5 - HALF) - c; var r2 := Vector2((d.x * cs + d.y * sn) / float(q[2]), (-d.x * sn + d.y * cs) / float(q[3])).length_squared()
				if r2 < 1.0: land[j * N + i] = 1; high[j * N + i] = float(q[5]) * (1.0 - r2)
	# the ranges
	for g: Array in RANGES:
		var w: float = float(g[0]) * 0.86; var pts: Array = g[1]
		for s in range(1, pts.size()):
			var h0: float = pts[s - 1][2]; var h1: float = pts[s][2]
			_along(at(pts[s - 1][0], pts[s - 1][1]), at(pts[s][0], pts[s][1]), w * 2.6, func(c: int, d2: float, t: float) -> void:
				var q := d2 / (w * w); high[c] = maxf(high[c], lerpf(h0, h1, t) * (0.74 * exp(-q) + 0.26 * exp(-q / 5.0))))
	# each cell's level: the mountains, broken up by noise, and low hills between them
	var nz := FastNoiseLite.new(); nz.seed = 8; nz.noise_type = FastNoiseLite.TYPE_SIMPLEX; nz.frequency = 0.11; nz.fractal_octaves = 2
	var lv := PackedByteArray(); lv.resize(N * N)
	for c in N * N:
		if land[c] == 0: continue
		var n := nz.get_noise_2d(c % N, c / N)
		lv[c] = 1 + clampi(int((high[c] * PEAK * (0.95 + 0.4 * n) + maxf(0.0, n - 0.12) * 1.1) / STEP), 0, 40)
	# the towns stand on flat ground; the rivers run to the sea
	for q: Array in CITIES:
		var c := at(q[1], q[2]); var r := 2.5 + 1.9 * sqrt(float(q[3]))
		for j in range(ci(c.y - r), ci(c.y + r) + 1):
			for i in range(ci(c.x - r), ci(c.x + r) + 1):
				if Vector2(i + 0.5 - HALF, j + 0.5 - HALF).distance_to(c) < r: lv[j * N + i] = mini(lv[j * N + i], 1)
	for q: Array in RIVERS:
		var pts := line(q)
		for s in range(1, pts.size()):
			_along(pts[s - 1], pts[s], 0.95, func(c: int, _d: float, _t: float) -> void:
				if lv[c] > 0: lv[c] = 0; river[c] = 1)
	# no two cells that touch more than a step apart: there and back over the grid
	for j in N:
		for i in N:
			var c := j * N + i; var m: int = lv[c]
			if m < 2: continue
			if i == 0 or j == 0 or i == N - 1: lv[c] = 1; continue
			lv[c] = mini(m, 1 + mini(mini(lv[c - 1], lv[c - N]), mini(lv[c - N - 1], lv[c - N + 1])))
	for j in range(N - 1, -1, -1):
		for i in range(N - 1, -1, -1):
			var c := j * N + i; var m: int = lv[c]
			if m < 2: continue
			if i == N - 1 or j == N - 1 or i == 0: lv[c] = 1; continue
			lv[c] = mini(m, 1 + mini(mini(lv[c + 1], lv[c + N]), mini(lv[c + N + 1], lv[c + N - 1])))
	# the line, a chain of cells that touch by their sides, from edge to edge; and all that lies north of it
	var was := Vector2i(-1, -1); var l := border_line()
	for s in range(1, l.size()):
		var n := ceili(l[s].distance_to(l[s - 1]) / 0.2)
		for k in n + 1:
			var p := l[s - 1].lerp(l[s], float(k) / n)
			if absf(p.x) >= HALF: continue
			var c := Vector2i(ci(p.x), ci(p.y))
			if was.x >= 0 and c.x != was.x and c.y != was.y: fence[was.y * N + c.x] = 1
			fence[c.y * N + c.x] = 1; was = c
	var no := PackedByteArray(); no.resize(N * N); var todo: Array[int] = [0]; no[0] = 1
	while not todo.is_empty():
		var c: int = todo.pop_back(); var i := c % N; var j := c / N
		for q: Array in [[i > 0, c - 1], [i < N - 1, c + 1], [j > 0, c - N], [j < N - 1, c + N]]:
			if q[0] and no[q[1]] == 0 and fence[q[1]] == 0: no[q[1]] = 1; todo.push_back(q[1])
	LEVEL = lv; NORTH_OF = no; RIVER = river; FENCE = fence

## the whole line, out over both seas
static func border_line() -> PackedVector2Array:
	var l := line(WESTLINE); l.append_array(line(BORDER).slice(1)); l.append_array(line(EASTLINE).slice(1)); return l

# ---------------- what is built ----------------
func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R = World.Rng.new(int(S.seed)); survey()
	Phys.set_world_size(HALF); Phys.set_nav(N + 4, 1.0)
	_land(); _fence()
	var s := at(START.x, START.y); w.start = {"x": s.x, "z": s.y, "yaw": 0.0}; w.spawns.clear()
	KoreaArt.land(G); KoreaArt.sea(G)
	KoreaArt.landmarks(self); _towns(); KoreaArt.town(self); KoreaArt.fence(self); KoreaArt.names(self)
	_crates(int(S.crates)); KoreaArt.woods(self)
	Phys.index_colliders(); Phys.nav_mask = walkable; Phys.build_nav()

## the land's boxes: each step a layer, cut into as few pieces as go along its rows. Stood on, never in the way of the paths (step)
func _land() -> void:
	var up := 0
	for v in LEVEL: up = maxi(up, v)
	for k in range(1, up + 1):
		var done := PackedByteArray(); done.resize(N * N)
		for j in N:
			for i in N:
				var c := j * N + i
				if LEVEL[c] < k or done[c] != 0: continue
				var i1 := i
				while i1 < N - 1 and LEVEL[j * N + i1 + 1] >= k and done[j * N + i1 + 1] == 0: i1 += 1
				var j1 := j; var ok := true
				while ok and j1 < N - 1:
					for q in range(i, i1 + 1):
						if LEVEL[(j1 + 1) * N + q] < k or done[(j1 + 1) * N + q] != 0: ok = false; break
					if ok: j1 += 1
				for b in range(j, j1 + 1):
					for a in range(i, i1 + 1): done[b * N + a] = 1
				Phys.add_collider(i - HALF, (k - 1) * STEP - (1.0 if k == 1 else 0.0), j - HALF, i1 + 1 - HALF, k * STEP, j1 + 1 - HALF, "concrete").step = true; terrain_n += 1

## the line: nobody over it, shots and eyes through it
func _fence() -> void:
	for j in N:
		var i := 0
		while i < N:
			if FENCE[j * N + i] == 0: i += 1; continue
			var i0 := i
			while i < N and FENCE[j * N + i] != 0: i += 1
			var b := Phys.add_collider(i0 - HALF, -1.0, j - HALF, i - HALF, AIR, j + 1 - HALF, "metal"); b.grate = true; b.step = true; b.air = true

## in everybody's way, from the floor up (a thing on a hill too: the paths go round what starts below 1.6 m)
func solid(x0: float, z0: float, x1: float, z1: float, y1: float, kind := "concrete", keep := 1.5) -> void:
	Phys.add_collider(x0, 0.0, z0, x1, y1, z1, kind); props.push_back([(x0 + x1) * 0.5, (z0 + z1) * 0.5, maxf(x1 - x0, z1 - z0) * 0.5 + keep])
func clear_of(x: float, z: float, r: float) -> bool:
	return props.all(func(p: Array) -> bool: return Vector2(p[0] - x, p[1] - z).length() > float(p[2]) + r)
## are the cells within r of a place all as high, on land and this side of the line? their level, or 0
static func flat(x: float, z: float, r: float) -> int:
	var l := level(x, z)
	for j in range(ci(z - r), ci(z + r) + 1):
		for i in range(ci(x - r), ci(x + r) + 1): if LEVEL[j * N + i] != l or NORTH_OF[j * N + i] != 0 or FENCE[j * N + i] != 0: return 0
	return l

## the towns: blocks at the corners of a net of 5 m, the tallest in the middle
func _towns() -> void:
	for q: Array in CITIES:
		var c := at(q[1], q[2]).round(); var net := []
		for a in range(-4, 5):
			for b in range(-4, 5): net.push_back([Vector2(a, b) * 5.0, Vector2(a, b).length() + R.next() * 0.8])
		net.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
		var n := 0
		for e: Array in net:
			if n >= int(q[3]): break
			var p: Vector2 = c + e[0]; var l := flat(p.x, p.y, 1.4)
			if l == 0 or not clear_of(p.x, p.y, 1.4): continue
			var w := R.rng(1.5, 2.0); var d := R.rng(1.5, 2.0); var h := maxf(1.5, float(q[4]) * (1.0 - float(e[1]) / 7.0) * R.rng(0.6, 1.0)); var y := l * STEP
			buildings.push_back([p.x, p.y, y, w, h, d]); solid(p.x - w * 0.5, p.y - d * 0.5, p.x + w * 0.5, p.y + d * 0.5, y + h); n += 1

func _crates(count: int) -> void:
	world._place_crates(G, count, func() -> Array: var x := floorf(R.rng(-70, 50)) + 0.5; var z := floorf(R.rng(-105, 125)) + 0.5; return [x, z, top(x, z)],
		func(x: float, z: float, _y: float) -> bool:
			if flat(x, z, 1.0) == 0 or not clear_of(x, z, 1.8): return false
			props.push_back([x, z, 1.6]); return true, true)
	for c: Dictionary in world.crates: c.b.miny = 0.0   # (one on a hill is gone round as well)

## where they find their way to you: this side of the line
func walkable(x: float, z: float) -> bool:
	if absf(x) >= HALF or absf(z) >= HALF: return false
	var c := ci(z) * N + ci(x); return NORTH_OF[c] == 0 and FENCE[c] == 0

# ---------------- where the soldiers stand ----------------
## a place for each of the hundred (Soldiers.all's order) in or round their home town: [{x, z, y}], the boss's the first
func spots(SR: World.Rng) -> Array:
	var out := []; var s: Dictionary = world.start
	for who: Dictionary in Soldiers.all():
		var q := city(str(who.city)); var c := at(q[1], q[2]); var tiny: bool = q[0] in TINY; var rad := 1.0 if out.is_empty() else 0.6
		for k in 900:
			var a := SR.rng(0, TAU); var d := (0.3 if tiny else 2.5) + SR.next() * (5.0 if tiny else 9.0 + k * 0.03); var x := c.x + cos(a) * d; var z := c.y + sin(a) * d
			if absf(x) > HALF - 4 or absf(z) > HALF - 4 or level(x, z) == 0 or Phys.nav_blocked[Phys.nav_i(z) * Phys.nav_n + Phys.nav_i(x)] != 0: continue
			var y := top(x, z)
			if Vector2(x - float(s.x), z - float(s.z)).length() < CLEAR or Phys.collide_at(x, y, z, rad, 2.4) != null or Phys.ground_at(x, y, z, 0.3) < y - 0.01: continue
			if out.any(func(p: Dictionary) -> bool: return Vector2(p.x - x, p.z - z).length() < 1.8): continue
			out.push_back({"x": x, "z": z, "y": y}); break
	return out

func populate(put: Callable, SR: World.Rng, boss: Dictionary) -> void:
	var at_ := spots(SR)
	for i in at_.size():
		var who := Soldiers.all()[i]; var o := {"who": who, "name": str(who.name) + " " + str(who.rank)}
		if i == 0: o.merge(boss, true); o.boss = true
		put.call(boss.type, at_[i], o)
