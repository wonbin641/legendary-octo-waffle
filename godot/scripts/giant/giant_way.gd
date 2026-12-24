class_name GiantWay
extends RefCounted
## Where in the bathroom the giant of lightning can put his feet, and how he gets from one place to another ((다음 버전), GiantBoss).
## He steps over whatever is no higher than his shin; what is higher (the tub, the vanity, the washing machine) he goes round. A place
## is where he stands as GiantMoves has it: the same for both feet, each foot's own to the side of it and before it.

const CS := 4.0; const X0 := -66.0; const Z0 := -38.0; const NX := 33; const NZ := 27   # (the floor in squares of 4 m: which of them he can be over)
const OVER := 5.2                             # as high as he steps over
const UNDER := 0.8                            # as high as he treads on (the sponges, the grate, the scales)
const FORE := 8.0                             # on one knee: how far before it the foot is
static var short: Array = [false, false]      # which of his legs end at the knee (left, right): a knee takes up less of the floor
var open := PackedByteArray(); var flow := PackedInt32Array(); var _to := -1

func _init() -> void:
	open.resize(NX * NZ); flow.resize(NX * NZ)
	for j in NZ:
		for i in NX: open[j * NX + i] = 1 if Phys.ground_at(X0 + i * CS, 46.0, Z0 + j * CS, 2.6) <= OVER else 0
static func cell(p: Vector3) -> int: return clampi(roundi((p.z - Z0) / CS), 0, NZ - 1) * NX + clampi(roundi((p.x - X0) / CS), 0, NX - 1)
static func at(c: int) -> Vector3: return Vector3(X0 + (c % NX) * CS, 0, Z0 + (c / NX) * CS)

## the middle of a foot (or of a knee he stands on) that stands at a place
static func mid(s: int, p: Vector3, yaw: float) -> Vector3: return p + Basis(Vector3.UP, yaw) * Vector3(3.8 if s == 0 else -3.8, 0, 0.6 if short[s] else 2.5)
## the place for a foot whose middle is to come down there
static func under(s: int, m: Vector3, yaw: float) -> Vector3: return m - Basis(Vector3.UP, yaw) * Vector3(3.8 if s == 0 else -3.8, 0, 0.6 if short[s] else 2.5)
## can he put this foot there: nothing under it higher than he treads on
static func foot_ok(s: int, p: Vector3, yaw: float) -> bool:
	var m := mid(s, p, yaw); var f := Vector3(sin(yaw), 0, cos(yaw)) * (1.0 if short[s] else 2.4)
	return absf(m.x) < 66.0 and m.z < 66.0 and m.z > -37.0 and Phys.ground_at(m.x + f.x, 46.0, m.z + f.z, 1.7) <= UNDER and Phys.ground_at(m.x - f.x, 46.0, m.z - f.z, 1.7) <= UNDER
## where each foot goes for him to stand at a place (on one knee the foot he has left is well before it), and where he stands by them
static func feet(p: Vector3, yaw: float) -> Array[Vector3]:
	var f := Vector3(sin(yaw), 0, cos(yaw)) * FORE; return [p + f if short[1] and not short[0] else p, p + f if short[0] and not short[1] else p]
static func middle(S: Array) -> Vector3: return S[0][0] if short[0] and not short[1] else S[1][0] if short[1] and not short[0] else ((S[0][0] as Vector3) + (S[1][0] as Vector3)) * 0.5
## the open floor nearest to a place, for what you are to walk up to (his chest): nothing on it, over it or close about it
static func floor_near(at: Vector3) -> Vector3:
	for i in 420:   # (round and round, farther out as it goes: 20 m at the last)
		var a := i * 2.39996; var r := sqrt(float(i)); var x := clampf(at.x + sin(a) * r, -64.0, 64.0); var z := clampf(at.z + cos(a) * r, -36.0, 64.0)
		if Phys.ground_at(x, 44.0, z, 1.5) < 0.3 and Phys.collide_at(x, 0.35, z, 1.2, 2.0) == null: return Vector3(x, 0, z)
	return at
static func stand_ok(p: Vector3, yaw: float) -> bool: var q := feet(p, yaw); return foot_ok(0, q[0], yaw) and foot_ok(1, q[1], yaw)
## the place nearest to one where this foot (2: both) can stand, no farther off than `most`; or INF
static func near(s: int, p: Vector3, yaw: float, most: float) -> Vector3:
	var r := 0.0
	while r <= most:
		var n := 1 if r == 0.0 else 8 if r < 3.0 else 12
		for i in n:
			var a := yaw + TAU * (i * 0.5 if i % 2 == 0 else -(i + 1) * 0.5) / n; var q := p + Vector3(sin(a), 0, cos(a)) * r
			if (stand_ok(q, yaw) if s == 2 else foot_ok(s, q, yaw)): return q
		r += 1.5
	return Vector3.INF
## nothing between two places that he could not step over, w to either side
func clear(a: Vector3, b: Vector3, w := 0.0) -> bool:
	var d := b - a; d.y = 0.0; var l := d.length(); var n := maxi(ceili(l / 2.0), 1); var side := Vector3(d.z, 0, -d.x) / maxf(l, 0.01) * w
	for i in n + 1:
		var q := a + d * (float(i) / n)
		for k in ([0.0] if w == 0.0 else [-1.0, 0.0, 1.0]):
			var c := cell(q + side * k)
			if open[c] == 0 or (q + side * k).z < Z0 - 2.0: return false
	return true
## which way he sets out from a to get to b: straight there, or round what stands between (the floor's squares counted out from b)
func toward(a: Vector3, b: Vector3) -> Vector3:
	var d := b - a; d.y = 0.0
	if d.length() < 0.5: return Vector3.ZERO
	if clear(a, b): return d.normalized()
	var g := cell(b)
	if g != _to: _spread(g)
	var c := cell(a); var best := at(c)
	for i in 6:   # (as far along it as he sees straight ahead)
		var n := _down(c)
		if n < 0: break
		c = n
		if i == 0 or clear(a, at(c)): best = at(c)
		else: break
	d = best - a; d.y = 0.0; return d.normalized() if d.length() > 0.5 else (b - a).normalized()
func _down(c: int) -> int:
	var best := -1; var low := flow[c] if flow[c] >= 0 else 9999; var i := c % NX; var j := c / NX
	for q: Array in [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1]]:
		var x: int = i + q[0]; var y: int = j + q[1]
		if x < 0 or y < 0 or x >= NX or y >= NZ: continue
		if q[0] != 0 and q[1] != 0 and (open[j * NX + x] == 0 or open[y * NX + i] == 0): continue
		var f := flow[y * NX + x]
		if f >= 0 and f < low: low = f; best = y * NX + x
	return best
func _spread(g: int) -> void:
	_to = g; flow.fill(-1); flow[g] = 0; var q := PackedInt32Array([g]); var h := 0
	while h < q.size():
		var c := q[h]; h += 1; var i := c % NX; var j := c / NX
		for n: Array in [[i + 1, j], [i - 1, j], [i, j + 1], [i, j - 1]]:
			if n[0] < 0 or n[1] < 0 or n[0] >= NX or n[1] >= NZ: continue
			var k: int = int(n[1]) * NX + int(n[0])
			if open[k] == 1 and flow[k] < 0: flow[k] = flow[c] + 1; q.push_back(k)
## can he get from a to b at all
func joined(a: Vector3, b: Vector3) -> bool:
	var g := cell(b)
	if open[g] == 0: return false
	if g != _to: _spread(g)
	return flow[cell(a)] >= 0
## where he would like to stand to have you before him: about `want` metres off, the nearest such place to where he is
func post(from: Vector3, you: Vector3, want: float) -> Vector3:
	var best := Vector3.INF; var low := INF; var a0 := atan2(from.x - you.x, from.z - you.z); var g := cell(from); _spread(g); var y := Vector3(you.x, 0, you.z)
	for r: float in [want, want * 1.25, want * 0.8, want * 1.6, want * 2.2, want * 3.0]:
		for i in 16:
			var a := a0 + TAU * i / 16.0; var q := y + Vector3(sin(a), 0, cos(a)) * r; var c := cell(q)
			if absf(q.x) > 64.0 or q.z > 64.0 or q.z < -36.0 or open[c] == 0 or flow[c] < 0: continue
			var cost := flow[c] * CS + absf(r - want) * 3.0
			if cost < low and near(2, q, a + PI, 0.0) != Vector3.INF: low = cost; best = q
		if best != Vector3.INF: break
	return best
