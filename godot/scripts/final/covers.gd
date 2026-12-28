class_name Covers
extends RefCounted
## Where to hide in the base on foot (1.110.0; Store.ST_FIELD: nobody does now): some eighteen hundred spots tools/field/cover.py found from its walls beforehand
## (godot/art/field/covers.res). Each is a spot on the ground and, for each of sixteen ways round, whether from what is over there
## one is hidden on a knee and can stand up and shoot over (OVER), or is hidden standing and can step out to the left, or to the
## right, to shoot (LEFT, RIGHT). Whoever fights there (Trooper) takes one from here, and nobody else has it then.

const OVER := 1; const LEFT := 2; const RIGHT := 4
const STEP := 0.85          # how far one steps out to the side to shoot (tools/field/cover.py's own)
const CELL := 8.0
const TRIES := 9            # of how many he looks out before he takes one

var at: PackedVector2Array; var how: PackedInt32Array      # where each is; three masks each: over, left, right
var taken := {}                                            # a spot -> whose it is
var bad := {}                                              # a spot -> till when nobody tries it again (no way to it was found)
var clock := 0.0
var _cells := {}

func _init(path := "res://art/field/covers.res") -> void:
	var r: Resource = load(path); at = r.get_meta("at"); how = r.get_meta("how")
	for i in at.size():
		var k := _key(at[i].x, at[i].y)
		if not _cells.has(k): _cells[k] = PackedInt32Array()
		_cells[k].push_back(i)
## nobody in any of them
func fresh() -> void: taken.clear(); bad.clear(); clock = 0.0
static func _key(x: float, z: float) -> int: return (floori(x / CELL) + 512) * 1024 + floori(z / CELL) + 512
## which of the sixteen ways round this is
static func ring(d: Vector2) -> int: return posmod(roundi(atan2(d.x, d.y) / (TAU / 16.0)), 16)

## what spot i is good for against somebody at `foe`: OVER, LEFT, RIGHT put together (0: it hides nobody from there)
func good(i: int, foe: Vector2) -> int:
	var k := 1 << ring(foe - at[i]); var j := i * 3
	return (OVER if how[j] & k else 0) | (LEFT if how[j + 1] & k else 0) | (RIGHT if how[j + 2] & k else 0)
## where one stands to shoot from it, that way
func stand(i: int, way: int, foe: Vector2) -> Vector2:
	if way == OVER: return at[i]
	var d := Vector2.from_angle(TAU / 4.0 - ring(foe - at[i]) * TAU / 16.0); var left := Vector2(d.y, -d.x) * STEP; return at[i] + (left if way == LEFT else -left)

## the spots within r of p
func around(p: Vector2, r: float) -> PackedInt32Array:
	var out := PackedInt32Array(); var r2 := r * r
	for i in range(floori((p.x - r) / CELL), floori((p.x + r) / CELL) + 1):
		for j in range(floori((p.y - r) / CELL), floori((p.y + r) / CELL) + 1):
			var c = _cells.get((i + 512) * 1024 + j + 512); if c == null: continue
			for q: int in c: if at[q].distance_squared_to(p) <= r2: out.push_back(q)
	return out

func take(i: int, who) -> void: taken[i] = who
func leave(who) -> void:
	for i: int in taken.keys(): if taken[i] == who: taken.erase(i)
func shun(i: int, t := 12.0) -> void: bad[i] = clock + t
func tick(dt: float) -> void: clock += dt

## the best spot for `who` standing at p against somebody at foe: near him, about `want` m from the foe (never nearer than lo nor
## farther than hi), where he can see the foe from (looks: whether to insist on it). side: over to that side of the foe, 1 or -1.
## within: where he may go at all (x, z -> bool). apart: none nearer to where he stands than this (somebody told to move has not
## moved when he takes the one he is in). [spot, OVER / LEFT / RIGHT, whether he can see the foe from it], or [] when there is none
func best(who, p: Vector3, foe: Vector3, reach: float, want: float, lo: float, hi: float, rng: RandomNumberGenerator, side := 0, within := Callable(), looks := true, apart := 0.0) -> Array:
	var p2 := Vector2(p.x, p.z); var f2 := Vector2(foe.x, foe.z); var row: Array = []; var here := p2.distance_to(f2); var b0 := (p2 - f2).angle()
	for i in around(p2, reach):
		if (taken.has(i) and taken[i] != who) or (bad.has(i) and float(bad[i]) > clock): continue
		var q := at[i]; var df := q.distance_to(f2); if df < lo or df > hi: continue
		if apart > 0.0 and q.distance_to(p2) < apart: continue
		var g := good(i, f2); if g == 0: continue
		if within.is_valid() and not within.call(q.x, q.y): continue
		var d := q.distance_to(p2); var s := d * 0.55 + absf(df - want) * 0.8 + rng.randf() * 3.0
		var t := (q - p2).normalized().dot((f2 - p2).normalized()) * d      # (past the foe, or right by him, is no way to go)
		if d > 1.0 and t > here * 0.8: s += 25.0
		if side != 0: s -= clampf(wrapf((q - f2).angle() - b0, -PI, PI) * side, -0.6, 1.3) * 14.0
		for o in [[2.6, 5.0], [0.0, 0.0]]: if o[0] > 0.0 and _crowd(q, who, o[0]): s += o[1]
		if (g & OVER) == 0: s += 1.2
		row.push_back([s, i, g])
	row.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var hide: Array = []
	for k in mini(row.size(), TRIES):
		var i: int = row[k][1]; var g: int = row[k][2]
		for way: int in ([OVER, LEFT, RIGHT] if rng.randf() < 0.5 else [OVER, RIGHT, LEFT]):
			if g & way == 0: continue
			if not looks: return [i, way, false]
			if hide.is_empty(): hide = [i, way, false]
			var o := stand(i, way, f2); var y := foot(o, p.y); if Phys.line_of_sight(Vector3(o.x, y + 1.5, o.y), foe + Vector3(0, 1.25, 0)): return [i, way, true]
	return hide      # (from none of them does he see him: behind something all the same, and on from there)
func _crowd(q: Vector2, who, r: float) -> bool:
	for i: int in taken: if taken[i] != who and at[i].distance_squared_to(q) < r * r: return true
	return false
## how high one stands there (a floor of the base, or its ground; near: about where he is now)
static func foot(q: Vector2, near := 0.0) -> float:
	var g := Phys.floor_y(q.x, q.y); return Phys.ground_at(q.x, maxf(g, minf(near, g + 0.5)) + 0.5, q.y, 0.3)
