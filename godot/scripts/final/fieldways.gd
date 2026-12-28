class_name FieldWays
extends RefCounted
## The ways through the base on foot (1.110.0; Store.ST_FIELD: nobody walks them now): Phys's grid of what is open, searched by the engine's own A*, one way at a time as somebody
## asks for it (a search of the whole grid as the yard's, Phys.update_flow, would be 30 ms of every third of a second here); the
## way found is pulled straight wherever the ground between is open, so that nobody walks along the squares.

const A_FRAME := 2          # how many are looked for in a frame

const WIDE := 0.40          # how far off a wall one's middle keeps when walking past it, and just before a spot that lies against one
const TIGHT := 0.345
const ROOM := 1.6           # farther from everything than this is all the same

var g := AStarGrid2D.new(); var n := 0; var shut := PackedByteArray(); var room := PackedFloat32Array(); var asked: Array = []; var us := 0; var most := 0; var count := 0      # (us, most, count: what they cost, for the tests)

func _init() -> void:
	n = Phys.nav_n; shut = Phys.nav_blocked.duplicate(); Phys.update_flow(Field.START.x, Field.START.y)      # (what cannot be walked to from where you begin is as good as shut: a search for a way into it would go through the whole grid first)
	var far := Phys.nav_dist
	for j in n:
		var row := (j + 1) * (n + 2) + 1; var o := j * n
		for i in n: if far[row + i] < 0: shut[o + i] = 1
	g.region = Rect2i(0, 0, n, n); g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; g.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE; g.jumping_enabled = true; g.update()
	_measure()
	var b := shut
	for j in n:   # (whole runs of shut squares at a time)
		var i := 0; var row := j * n
		while i < n:
			if b[row + i] == 0: i += 1; continue
			var a := i
			while i < n and b[row + i] != 0: i += 1
			g.fill_solid_region(Rect2i(a, j, i - a, 1), true)
## how much room there is round the middle of each square: the gap to the nearest thing one walks round, up to ROOM (as Phys
## measures it, for a body that is a square seen from above)
func _measure() -> void:
	room.resize(n * n); room.fill(ROOM); var cs := Phys.nav_cs; var o := Phys.nav_off; var land := Phys.land
	for b: Phys.Box in Phys.colliders:
		if b.door or b.step: continue
		var gy := land.y((b.minx + b.maxx) * 0.5, (b.minz + b.maxz) * 0.5) if land != null else 0.0
		if b.miny >= gy + 1.7 or b.maxy < gy + 0.46: continue
		for i in range(maxi(0, floori((b.minx - ROOM + o) / cs)), mini(n - 1, floori((b.maxx + ROOM + o) / cs)) + 1):
			var x := (i + 0.5) * cs - o; var ex := maxf(maxf(b.minx - x, x - b.maxx), 0.0)
			for j in range(maxi(0, floori((b.minz - ROOM + o) / cs)), mini(n - 1, floori((b.maxz + ROOM + o) / cs)) + 1):
				var z := (j + 0.5) * cs - o; var d := maxf(ex, maxf(maxf(b.minz - z, z - b.maxz), 0.0))
				if d < room[j * n + i]: room[j * n + i] = d
## whether somebody can stand at q, r m off everything: by the squares, and where they leave it open by what is really there
func fits(q: Vector2, r: float) -> bool:
	var i := _c(q.x); var j := _c(q.y); if i < 0 or j < 0 or i >= n or j >= n: return false
	if room[j * n + i] - maxf(absf(q.x - _m(i)), absf(q.y - _m(j))) >= r: return shut[j * n + i] == 0 or room[j * n + i] < 0.66
	return Phys.collide_at(q.x, Phys.floor_y(q.x, q.y) + 0.47, q.y, r, 1.0) == null
static func _c(v: float) -> int: return Phys.nav_i(v)
static func _m(i: int) -> float: return (i + 0.5) * Phys.nav_cs - Phys.nav_off
func open(i: int, j: int) -> bool: return i >= 0 and j >= 0 and i < n and j < n and shut[j * n + i] == 0
## the open square nearest to x, z (somebody pressed to a wall stands in a shut one), or -1, -1
func near(x: float, z: float, r := 3) -> Vector2i:
	var i := _c(x); var j := _c(z); if open(i, j): return Vector2i(i, j)
	var best := Vector2i(-1, -1); var b := 1e9
	for a in range(-r, r + 1):
		for c in range(-r, r + 1):
			if not open(i + a, j + c): continue
			var d := Vector2(_m(i + a) - x, _m(j + c) - z).length_squared()
			if d < b: b = d; best = Vector2i(i + a, j + c)
	return best

## the open place nearest to p that one can get to
func open_at(p: Vector2) -> Vector2:
	var c := near(p.x, p.y, 0); if c.x >= 0: return p
	for r: int in [2, 5, 12]: c = near(p.x, p.y, r); if c.x >= 0: return Vector2(_m(c.x), _m(c.y))
	return p

## the way from a to b: the points to walk to one after the other, b the last; empty when there is none
func find(a: Vector3, b: Vector3) -> PackedVector2Array:
	var t0 := Time.get_ticks_usec(); var out := PackedVector2Array(); var e := Vector2(b.x, b.z); var s := Vector2(a.x, a.z)
	if clear(s, e): out.push_back(e); return out
	var p := near(a.x, a.z); var q := near(b.x, b.z)
	if p.x >= 0 and q.x >= 0:
		var ids := g.get_id_path(p, q); var pts := PackedVector2Array([s])
		for k in ids.size(): pts.push_back(Vector2(_m(ids[k].x), _m(ids[k].y)))
		if ids.size() > 0: pts.push_back(e); out = _pull(pts)
	var d := Time.get_ticks_usec() - t0; us += d; most = maxi(most, d); count += 1; return out
func _pull(p: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array(); var i := 0; var n_ := p.size()
	while i < n_ - 1:
		var j := i + 1; var step := 1
		while j + step < n_ and clear(p[i], p[j + step]): j += step; step *= 2      # (farther and farther on, then back to the last that is seen)
		while step > 1:
			step /= 2
			if j + step < n_ and clear(p[i], p[j + step]): j += step
		out.push_back(p[j]); i = j
	return out
## whether one can walk straight from a to b (the last step to either end may be along a wall)
func clear(a: Vector2, b: Vector2) -> bool:
	var d := b - a; var l := d.length(); if l < 0.05: return true
	var u := d / l; var k := maxi(1, ceili(l / 0.45)); var h := l / k
	for i in range(1, k + 1):
		var s := h * i; if not fits(a + u * s, TIGHT if s < 0.8 or l - s < 0.8 else WIDE): return false
	return true

## asked for: told (found: Callable with the way) in one of the next frames
func ask(a: Vector3, b: Vector3, found: Callable) -> void: asked.push_back([a, b, found])
func step() -> void:
	for k in A_FRAME:
		if asked.is_empty(): return
		var q: Array = asked.pop_front(); if (q[2] as Callable).is_valid(): (q[2] as Callable).call(find(q[0], q[1]))
