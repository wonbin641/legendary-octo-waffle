class_name FieldLand
extends RefCounted
## How high the ground of the base on foot is (1.110.0; Store.ST_FIELD): the ridge the guns stand on and the bombs' craters; everywhere else it is
## flat, and 0. The same reckoning as tools/field/ground.py's, which the ground is drawn from, so that feet stand on what is
## seen. Phys asks it (Phys.land): how high a place is (y), and where a shot or a look meets the ground (ray).
const HILL := 15.0; const TOP_R := 8.5; const FOOT_R := 42.0; const RIDGE := 21.0
const CELL := 8.0; const N := 48; const O := 192.0        # (a coarse net over the place: which bits of it are not flat, so that the flat ones cost nothing)
var craters: Array = []       # [x, z, r]
var on := PackedByteArray()
var near: Array = []          # of each cell of the net the craters that reach into it
var boxes: Array[AABB] = []   # what a ray has to be followed through step by step: the ridge, each crater
var n := Vector3.UP           # the ground's way up where the last ray met it

func _init(list: Array) -> void:
	on.resize(N * N); near.resize(N * N); craters = list
	for i in N * N: near[i] = PackedInt32Array()
	for j in N:
		for i in N:
			var x := absf((i + 0.5) * CELL - O); var z := absf((j + 0.5) * CELL - O)
			if x < RIDGE + FOOT_R + CELL and z < FOOT_R + CELL: on[j * N + i] = 1
	boxes.push_back(AABB(Vector3(-RIDGE - FOOT_R, -0.5, -FOOT_R), Vector3(2.0 * (RIDGE + FOOT_R), HILL + 0.6, 2.0 * FOOT_R)))
	for c in list.size():
		var q: Array = list[c]; var r := float(q[2]) * 1.75; boxes.push_back(AABB(Vector3(q[0] - r, -0.3 * q[2], q[1] - r), Vector3(2.0 * r, 0.42 * q[2], 2.0 * r)))
		for j in range(_c(q[1] - r), _c(q[1] + r) + 1):
			for i in range(_c(q[0] - r), _c(q[0] + r) + 1):
				var k := j * N + i; on[k] |= 2; var a: PackedInt32Array = near[k]; a.push_back(c); near[k] = a
static func _c(v: float) -> int: return clampi(int((v + O) / CELL), 0, N - 1)

func y(x: float, z: float) -> float:
	var k := _c(z) * N + _c(x); var f := on[k]
	if f == 0: return 0.0
	var h := 0.0
	if f & 1:
		var e := maxf(0.0, absf(x) - RIDGE); var r := sqrt(e * e + z * z)
		if r < FOOT_R:
			var t := clampf((r - TOP_R) / (FOOT_R - TOP_R), 0.0, 1.0); h = HILL * (1.0 - (0.45 * t + 0.55 * t * t * (3.0 - 2.0 * t)))
			var u := x + 11.0; var v := z + 10.6; var d := u * u + v * v
			if d < 20.25: h = lerpf(h, 13.1, smoothstep(4.5, 3.4, sqrt(d)))       # (the Singung's ledge)
	if f & 2:
		for c in near[k]:
			var q: Array = craters[c]; var R: float = q[2]; var u: float = x - q[0]; var v: float = z - q[1]; var d := sqrt(u * u + v * v) / R
			if d < 1.0: var w := 1.0 - d * d; h += R * (0.10 * smoothstep(0.5, 1.0, d) - 0.27 * w * w)
			elif d < 1.75: var w := 1.0 - (d - 1.0) / 0.75; h += 0.10 * R * w * w
	return h
func up(x: float, z: float, e := 0.12) -> Vector3: return Vector3(y(x - e, z) - y(x + e, z), 2.0 * e, y(x, z - e) - y(x, z + e)).normalized()

## how far along (o, d) the ground is met, or INF: the flat of it by itself, the ridge and the craters followed step by step
func ray(o: Vector3, d: Vector3, far: float) -> float:
	var best := INF; n = Vector3.UP
	if d.y < -1e-6:
		var t := -o.y / d.y
		if t >= 0.0 and t < far and absf(y(o.x + d.x * t, o.z + d.z * t)) < 1e-4: best = t
	var lim := minf(far, best)
	for b in boxes:
		var t0 := 0.0; var t1 := lim
		for a in 3:
			var lo := b.position[a]; var hi := lo + b.size[a]
			if absf(d[a]) < 1e-9:
				if o[a] < lo or o[a] > hi: t1 = -1.0; break
			else:
				var p := (lo - o[a]) / d[a]; var q := (hi - o[a]) / d[a]; t0 = maxf(t0, minf(p, q)); t1 = minf(t1, maxf(p, q))
		if t0 > t1: continue
		var t := t0; var was := t0
		while true:
			var g := o.y + d.y * t - y(o.x + d.x * t, o.z + d.z * t)
			if g <= 0.0:
				var l := was; var r := t
				for i in 9:
					var m := (l + r) * 0.5
					if o.y + d.y * m - y(o.x + d.x * m, o.z + d.z * m) > 0.0: l = m
					else: r = m
				if r < lim: lim = r; best = r; n = up(o.x + d.x * r, o.z + d.z * r)
				break
			if t >= t1: break
			was = t; t = minf(t1, t + clampf(g * 0.8, 0.12, 4.0))
	return best
