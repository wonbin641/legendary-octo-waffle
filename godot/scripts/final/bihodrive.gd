class_name BihoDrive
extends RefCounted
## One of 최종장2's 비호 on its way ((다음 버전)): along a line by the road and up the side of the bluff (Rescue.WAYS). Where it is goes by
## the clock alone, so that every copy of 협동 has it at the same place. Its hull lies as its twelve wheels find the ground, each of
## them on its own arm; each track is laid as far as it has gone; and it nods as it brakes and rocks as it fires.

const STEP := 0.5                           # the line is kept so finely (m)
const FAST := 12.5                          # as fast as it goes (m/s): 45 km/h on a dark road
const BEND := 2.4                           # how much a bend may push it sideways (m/s²)
const GO := 1.7; const BRAKE := 2.3         # how fast it gets under way and comes to a stop (m/s²)
const CLIMB := 4.6                          # as fast as it goes up the steepest (m/s)
const IN := 0.17; const OUT := 0.10         # how far a wheel comes up into the hull, and how far it hangs (m)
const NOD := 0.013; const NOD_F := 1.15; const NOD_D := 0.30      # how much it leans for 1 m/s² (a slope), how often a second it rocks, how soon that is over
const NEAR := 0.07                          # how soon the hull follows the ground (s): what its springs even out

var rig: BihoArt.Rig; var lay: Callable     # lay(x, z): how high the ground is
var line := PackedVector2Array()            # where it goes, every STEP metres (x, z)
var way := PackedVector2Array()             # which way it looks there
var bend := PackedFloat32Array()            # how far it has turned by there, to its left (radians)
var when := PackedFloat32Array(); var speed := PackedFloat32Array()      # how long it takes till there from the start (s), how fast it is there
var far := 0.0; var v := 0.0; var there := false; var on := false        # how far it is (m), how fast; whether it has arrived; whether it has set out
var _z := PackedFloat32Array(); var _tx := 1.3; var _hull := Vector3.INF; var _lean := Vector2.ZERO; var _rock := Vector2.ZERO; var _still := 0.0; var _was := -1.0

func _init(r: BihoArt.Rig, points: Array, ground: Callable) -> void:
	rig = r; lay = ground; var m := rig.mi.mesh; _tx = m.get_meta("tx"); var a: PackedFloat32Array = m.get_meta("axes")
	for i in 6: _z.push_back(a[(BihoArt.WHEEL + i) * 6 + 2])
	_draw(points); _pace()

## the line through the points, smooth, a place every STEP metres
func _draw(q: Array) -> void:
	var p := PackedVector2Array(); for e: Array in q: p.push_back(Vector2(e[0], e[1]))
	var fine := PackedVector2Array(); var n := p.size()
	for i in n - 1:
		var a := p[i - 1] if i > 0 else p[0] * 2.0 - p[1]; var d := p[i + 2] if i + 2 < n else p[n - 1] * 2.0 - p[n - 2]; var k := maxi(2, ceili(p[i].distance_to(p[i + 1]) / 0.2))
		for j in k: fine.push_back(p[i].cubic_interpolate(p[i + 1], a, d, float(j) / k))
	fine.push_back(p[n - 1])
	for pass_ in 60: for i in range(1 + pass_ % 2, fine.size() - 1, 2): fine[i] = fine[i] * 0.5 + (fine[i - 1] + fine[i + 1]) * 0.25      # (no corner in it)
	var gone := 0.0; var due := 0.0; line.push_back(fine[0])
	for i in range(1, fine.size()):
		var l := fine[i].distance_to(fine[i - 1])
		while gone + l >= due + STEP: due += STEP; line.push_back(fine[i - 1].lerp(fine[i], (due - gone) / l))
		gone += l
	n = line.size(); var turned := 0.0
	for i in n:
		var d := (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized(); if i > 0: turned -= way[i - 1].angle_to(d)
		way.push_back(d); bend.push_back(turned)
## how fast it is where, and so when: slower in a bend and up a bank, and stopped at the end
func _pace() -> void:
	var n := line.size(); speed.resize(n); when.resize(n); var h := PackedFloat32Array(); for p in line: h.push_back(lay.call(p.x, p.y))
	for i in n:
		var a := maxi(0, i - 2); var b := mini(n - 1, i + 2); var k := absf(bend[b] - bend[a]) / maxf(STEP, (b - a) * STEP); a = maxi(0, i - 6); b = mini(n - 1, i + 6); var up := absf(h[b] - h[a]) / maxf(STEP, (b - a) * STEP)
		speed[i] = minf(minf(FAST, sqrt(BEND / maxf(k, 1e-4))), lerpf(FAST, CLIMB, smoothstep(0.06, 0.38, up)))
	speed[n - 1] = 0.0
	for i in range(n - 2, -1, -1): speed[i] = minf(speed[i], sqrt(speed[i + 1] * speed[i + 1] + 2.0 * BRAKE * STEP))
	for i in range(1, n): speed[i] = minf(speed[i], sqrt(speed[i - 1] * speed[i - 1] + 2.0 * GO * STEP)); when[i] = when[i - 1] + 2.0 * STEP / maxf(0.05, speed[i] + speed[i - 1])
func long() -> float: return when[when.size() - 1]

## how far it is at a time: `left` s before it is there (0 and less: there)
func gone(left: float) -> float:
	var t := long() - left; if t <= 0.0: return 0.0
	if left <= 0.0: return (line.size() - 1) * STEP
	var i := clampi(when.bsearch(t, false) - 1, 0, when.size() - 2); var u := t - when[i]; var a := (speed[i + 1] * speed[i + 1] - speed[i] * speed[i]) / (2.0 * STEP)
	return minf(i * STEP + speed[i] * u + 0.5 * a * u * u, (i + 1) * STEP)

## the hull as it lies there: [its middle on the ground, how it leans along itself and across (slopes: up to the front, up to its left)], and its wheels
func lie(s: float, lean := Vector2.ZERO) -> Transform3D:
	var k := clampf(s / STEP, 0.0, line.size() - 1.0); var i := mini(int(k), line.size() - 2); var p := line[i].lerp(line[i + 1], k - i); var d := way[i].lerp(way[i + 1], k - i).normalized(); var l := Vector2(d.y, -d.x)
	var g := PackedFloat32Array(); var mid := 0.0; var zm := 0.0; var zz := 0.0; var zg := 0.0; var side := 0.0
	for e in 12: var q := p + l * (_tx if e < 6 else -_tx) + d * _z[e % 6]; var y: float = lay.call(q.x, q.y); g.push_back(y); mid += y / 12.0; zm += _z[e % 6] / 12.0; side += (y if e < 6 else -y) / 6.0
	for e in 12: var z := _z[e % 6] - zm; zz += z * z; zg += z * (g[e] - mid)
	var a := Vector2(zg / zz, side / (2.0 * _tx)) + lean; var y0 := mid - a.x * zm; var most := 0.0
	for e in 12: g[e] -= y0 + a.x * _z[e % 6] + a.y * (_tx if e < 6 else -_tx); most = maxf(most, g[e])
	most = maxf(0.0, most - IN); for e in 12: g[e] = clampf(g[e] - most, -OUT, IN)      # (over a ridge the wheels can come up only so far: it is lifted)
	rig.sag = g; var f := Vector3(d.x, a.x, d.y).normalized(); var u := f.cross(Vector3(l.x, a.y, l.y)).normalized()
	return Transform3D(Basis(u.cross(f), u, f), Vector3(p.x, y0 + most, p.y))

## where it is with `left` s to go till it is there; dt: how long since it was last asked (0: put there, still)
func step(left: float, dt: float) -> void:
	var s := gone(left); on = left < long(); there = left <= 0.0; var w := v; v = (s - _was) / dt if dt > 0.0 and _was >= 0.0 else 0.0; var a := clampf((v - w) / dt, -4.0, 4.0) if dt > 0.0 and _was >= 0.0 else 0.0; var moved := s != _was; _was = s; far = s
	# it leans back as it gets going and nods as it stops, on its springs; so it does with a shot (rock())
	var k := TAU * NOD_F; var h := minf(dt, 0.05); var to := Vector2(a * NOD, 0.0); _rock += ((to - _lean) * k * k - _rock * 2.0 * NOD_D * k) * h; _lean += _rock * h
	_still = 0.0 if moved or _lean.length() + _rock.length() * 0.2 > 2e-4 else _still + dt
	if _still > 0.5 and dt > 0.0: return
	var x := lie(s, _lean); var e := 1.0 - exp(-dt / NEAR) if dt > 0.0 else 1.0; var root := rig.root
	if e >= 1.0 or _hull == Vector3.INF: root.transform = x; _hull = x.origin
	else: var b := root.quaternion.slerp(x.basis.get_rotation_quaternion(), e); _hull = Vector3(x.origin.x, lerpf(_hull.y, x.origin.y, e), x.origin.z); root.transform = Transform3D(Basis(b), _hull)
	var i := clampi(int(s / STEP), 0, bend.size() - 2); var turned := lerpf(bend[i], bend[i + 1], s / STEP - i); rig.roll = Vector2(s - turned * _tx, s + turned * _tx)
## a push as it fires: which way the shot goes, as the hull has it (x its left, z ahead)
func rock(d: Vector3, k: float) -> void: _rock += Vector2(d.z, d.x) * k
