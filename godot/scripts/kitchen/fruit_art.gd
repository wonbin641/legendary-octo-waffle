class_name FruitArt
extends RefCounted
## The kitchen's velcro fruit (1.101.0): 28 toy fruit and vegetables, no two alike, each in two halves cut down the middle
## (x = 0), a cross face with an eye and half a mouth on each. A half's cut face is painted as the real one is (an apple's
## core, an orange's segments, a watermelon's seeds, an avocado's stone) with the round of velcro in its middle, hooks on
## the right half and loops on the left: so any right half goes with any left one. Round ones stand on their y, long ones
## lie along x. Every half is made about the middle of its cut (cy: how high that is off the floor)

## name; long: lies along x; cy; ex, ey, er: its eye out from the cut, up from its middle, its size; lid: how cross (0..1);
## my, mw, mouth: its mouth's height, its half's width, its kind; juice: what flies when it is cut; r: how wide about, for its feet
const LOOKS := [
	{"id": "apple", "name": "사과", "cy": 0.53, "ex": 0.2, "ey": 0.08, "er": 0.135, "lid": 0.5, "my": -0.17, "mw": 0.2, "mouth": "smile", "juice": "f6e9b8"},
	{"id": "pear", "name": "배", "cy": 0.63, "ex": 0.17, "ey": -0.02, "er": 0.12, "lid": 0.35, "my": -0.26, "mw": 0.13, "mouth": "o", "juice": "f4f0c8"},
	{"id": "orange", "name": "오렌지", "cy": 0.56, "ex": 0.2, "ey": 0.1, "er": 0.14, "lid": 0.6, "my": -0.18, "mw": 0.22, "mouth": "teeth", "juice": "ffae3a"},
	{"id": "lemon", "name": "레몬", "long": true, "cy": 0.46, "ex": 0.17, "ey": 0.12, "er": 0.12, "lid": 0.72, "my": -0.14, "mw": 0.15, "mouth": "zig", "juice": "fff27a"},
	{"id": "strawberry", "name": "딸기", "cy": 0.62, "ex": 0.18, "ey": 0.14, "er": 0.12, "lid": 0.45, "my": -0.1, "mw": 0.15, "mouth": "smile", "juice": "ff5a6e"},
	{"id": "watermelon", "name": "수박", "cy": 0.58, "ex": 0.22, "ey": 0.1, "er": 0.15, "lid": 0.55, "my": -0.18, "mw": 0.26, "mouth": "open", "juice": "ff4a55"},
	{"id": "kiwi", "name": "키위", "cy": 0.54, "ex": 0.16, "ey": 0.1, "er": 0.125, "lid": 0.3, "my": -0.15, "mw": 0.12, "mouth": "frown", "juice": "a7d84a"},
	{"id": "peach", "name": "복숭아", "cy": 0.52, "ex": 0.19, "ey": 0.06, "er": 0.13, "lid": 0.4, "my": -0.18, "mw": 0.13, "mouth": "smile", "juice": "ffd7a0", "cheek": "ff8e8e"},
	{"id": "banana", "name": "바나나", "long": true, "cy": 0.3, "ex": 0.17, "ey": 0.07, "er": 0.11, "lid": 0.55, "my": -0.12, "mw": 0.2, "mouth": "smile", "juice": "fff2c0"},
	{"id": "pineapple", "name": "파인애플", "cy": 0.62, "ex": 0.19, "ey": 0.1, "er": 0.13, "lid": 0.65, "my": -0.17, "mw": 0.2, "mouth": "teeth", "juice": "ffe05a"},
	{"id": "grape", "name": "포도", "cy": 0.6, "ex": 0.17, "ey": 0.16, "er": 0.12, "lid": 0.3, "my": -0.08, "mw": 0.1, "mouth": "o", "juice": "8a4fc0"},
	{"id": "tomato", "name": "토마토", "cy": 0.45, "ex": 0.21, "ey": 0.07, "er": 0.135, "lid": 0.7, "my": -0.16, "mw": 0.22, "mouth": "frown", "juice": "ff5038"},
	{"id": "carrot", "name": "당근", "long": true, "cy": 0.4, "ex": 0.15, "ey": 0.1, "er": 0.11, "lid": 0.6, "my": -0.11, "mw": 0.14, "mouth": "zig", "juice": "ff9a3a"},
	{"id": "cucumber", "name": "오이", "long": true, "cy": 0.32, "ex": 0.15, "ey": 0.08, "er": 0.105, "lid": 0.3, "my": -0.1, "mw": 0.12, "mouth": "smile", "juice": "cfeaa8"},
	{"id": "eggplant", "name": "가지", "long": true, "cy": 0.44, "ex": 0.16, "ey": 0.09, "er": 0.12, "lid": 0.75, "my": -0.12, "mw": 0.16, "mouth": "frown", "juice": "e9e0b8"},
	{"id": "corn", "name": "옥수수", "long": true, "cy": 0.38, "ex": 0.16, "ey": 0.09, "er": 0.115, "lid": 0.4, "my": -0.12, "mw": 0.17, "mouth": "teeth", "juice": "ffe46a"},
	{"id": "onion", "name": "양파", "cy": 0.48, "ex": 0.19, "ey": 0.0, "er": 0.13, "lid": 0.5, "my": -0.21, "mw": 0.14, "mouth": "o", "juice": "f7f3e6"},
	{"id": "potato", "name": "감자", "cy": 0.46, "ex": 0.2, "ey": 0.08, "er": 0.12, "lid": 0.55, "my": -0.15, "mw": 0.2, "mouth": "smile", "juice": "f3dc92"},
	{"id": "sweetpotato", "name": "고구마", "long": true, "cy": 0.41, "ex": 0.16, "ey": 0.1, "er": 0.115, "lid": 0.5, "my": -0.12, "mw": 0.18, "mouth": "open", "juice": "ffd35a"},
	{"id": "daikon", "name": "무", "long": true, "cy": 0.4, "ex": 0.16, "ey": 0.1, "er": 0.115, "lid": 0.25, "my": -0.11, "mw": 0.11, "mouth": "o", "juice": "f8faf2"},
	{"id": "mushroom", "name": "버섯", "cy": 0.6, "ex": 0.12, "ey": -0.2, "er": 0.085, "lid": 0.35, "my": -0.38, "mw": 0.09, "mouth": "smile", "juice": "efe4d0"},
	{"id": "paprika", "name": "파프리카", "cy": 0.56, "ex": 0.19, "ey": 0.06, "er": 0.13, "lid": 0.6, "my": -0.19, "mw": 0.19, "mouth": "zig", "juice": "ffc62a"},
	{"id": "chili", "name": "고추", "long": true, "cy": 0.24, "ex": 0.12, "ey": 0.06, "er": 0.095, "lid": 0.85, "my": -0.09, "mw": 0.13, "mouth": "teeth", "juice": "ff3a2a"},
	{"id": "kabocha", "name": "단호박", "cy": 0.42, "ex": 0.22, "ey": 0.06, "er": 0.135, "lid": 0.6, "my": -0.15, "mw": 0.24, "mouth": "zig", "juice": "ffb02e"},
	{"id": "avocado", "name": "아보카도", "cy": 0.58, "ex": 0.17, "ey": -0.04, "er": 0.12, "lid": 0.4, "my": -0.27, "mw": 0.13, "mouth": "smile", "juice": "dbe88a"},
	{"id": "chamoe", "name": "참외", "cy": 0.58, "ex": 0.17, "ey": 0.1, "er": 0.125, "lid": 0.45, "my": -0.16, "mw": 0.16, "mouth": "open", "juice": "fffbe8"},
	{"id": "persimmon", "name": "감", "cy": 0.42, "ex": 0.21, "ey": 0.05, "er": 0.13, "lid": 0.35, "my": -0.16, "mw": 0.16, "mouth": "smile", "juice": "ff9a2e"},
	{"id": "garlic", "name": "마늘", "cy": 0.44, "ex": 0.17, "ey": -0.02, "er": 0.12, "lid": 0.7, "my": -0.2, "mw": 0.13, "mouth": "frown", "juice": "fbf6e6"},
]
const N := 28
const GAP := 0.012                # each half's cut face this far off the middle: the seam shows

static func look(i: int) -> Dictionary: return LOOKS[posmod(i, N)]
static func key(i: int, right: bool) -> String: return "kk_fruit_%s_%s" % [LOOKS[posmod(i, N)].id, "r" if right else "l"]
static func make(i: int, right: bool) -> Callable: return func(k: ArtKit) -> void: half(k, posmod(i, N), 1.0 if right else -1.0)

# ---------------- outlines ----------------
## the outlines of the round ones: (how wide, how high), from the bottom's middle to the top's
const ROUND := {
	"apple": [[0.0, -0.46], [0.17, -0.53], [0.37, -0.46], [0.54, -0.2], [0.6, 0.08], [0.55, 0.33], [0.37, 0.47], [0.17, 0.46], [0.0, 0.35]],
	"pear": [[0.0, -0.6], [0.2, -0.63], [0.42, -0.54], [0.54, -0.28], [0.49, 0.0], [0.34, 0.26], [0.26, 0.46], [0.15, 0.62], [0.0, 0.65]],
	"orange": [[0.0, -0.55], [0.22, -0.52], [0.43, -0.37], [0.56, -0.12], [0.57, 0.12], [0.44, 0.37], [0.22, 0.52], [0.06, 0.53], [0.0, 0.51]],
	"strawberry": [[0.0, -0.62], [0.12, -0.58], [0.31, -0.36], [0.46, -0.06], [0.54, 0.2], [0.46, 0.41], [0.24, 0.49], [0.0, 0.46]],
	"watermelon": [[0.0, -0.58], [0.24, -0.54], [0.47, -0.38], [0.61, -0.12], [0.61, 0.13], [0.47, 0.38], [0.24, 0.54], [0.0, 0.57]],
	"kiwi": [[0.0, -0.54], [0.17, -0.51], [0.36, -0.36], [0.47, -0.1], [0.46, 0.14], [0.34, 0.38], [0.15, 0.52], [0.0, 0.54]],
	"peach": [[0.0, -0.5], [0.2, -0.52], [0.43, -0.4], [0.57, -0.12], [0.55, 0.16], [0.4, 0.4], [0.18, 0.55], [0.0, 0.62]],
	"pineapple": [[0.0, -0.62], [0.26, -0.61], [0.43, -0.46], [0.51, -0.14], [0.5, 0.14], [0.4, 0.38], [0.22, 0.5], [0.0, 0.52]],
	"grape": [[0.0, -0.6], [0.14, -0.56], [0.28, -0.36], [0.42, -0.06], [0.5, 0.2], [0.42, 0.4], [0.2, 0.48], [0.0, 0.48]],
	"tomato": [[0.0, -0.42], [0.26, -0.45], [0.5, -0.32], [0.62, -0.04], [0.57, 0.23], [0.36, 0.37], [0.14, 0.36], [0.0, 0.29]],
	"onion": [[0.0, -0.45], [0.16, -0.48], [0.43, -0.38], [0.58, -0.12], [0.52, 0.15], [0.3, 0.35], [0.13, 0.49], [0.06, 0.64], [0.0, 0.68]],
	"potato": [[0.0, -0.45], [0.26, -0.44], [0.5, -0.28], [0.61, -0.02], [0.56, 0.22], [0.36, 0.4], [0.16, 0.47], [0.0, 0.48]],
	"paprika": [[0.0, -0.47], [0.2, -0.56], [0.42, -0.49], [0.5, -0.22], [0.55, 0.14], [0.5, 0.37], [0.3, 0.46], [0.12, 0.38], [0.0, 0.33]],
	"kabocha": [[0.0, -0.35], [0.28, -0.42], [0.57, -0.28], [0.66, 0.0], [0.59, 0.24], [0.33, 0.37], [0.13, 0.33], [0.0, 0.28]],
	"avocado": [[0.0, -0.58], [0.23, -0.57], [0.45, -0.42], [0.52, -0.16], [0.42, 0.13], [0.29, 0.38], [0.17, 0.56], [0.0, 0.61]],
	"chamoe": [[0.0, -0.58], [0.16, -0.55], [0.36, -0.38], [0.47, -0.1], [0.46, 0.14], [0.33, 0.4], [0.14, 0.56], [0.0, 0.58]],
	"persimmon": [[0.0, -0.4], [0.28, -0.42], [0.54, -0.29], [0.63, -0.02], [0.57, 0.22], [0.36, 0.35], [0.14, 0.36], [0.0, 0.34]],
	"garlic": [[0.0, -0.4], [0.2, -0.44], [0.46, -0.32], [0.55, -0.08], [0.44, 0.16], [0.21, 0.34], [0.1, 0.53], [0.06, 0.7], [0.0, 0.73]],
}
## the long ones': (how far out from the cut, how thick), its left half's (its stalk's end) and its right's
const LONG := {
	"lemon": [[[0.0, 0.46], [0.18, 0.44], [0.37, 0.34], [0.52, 0.2], [0.6, 0.13], [0.68, 0.0]], [[0.0, 0.46], [0.18, 0.44], [0.37, 0.34], [0.52, 0.2], [0.6, 0.13], [0.68, 0.0]]],
	"banana": [[[0.0, 0.27], [0.3, 0.265], [0.58, 0.22], [0.78, 0.13], [0.86, 0.07], [1.02, 0.065], [1.04, 0.0]], [[0.0, 0.27], [0.3, 0.265], [0.58, 0.22], [0.78, 0.13], [0.86, 0.065], [0.9, 0.0]]],
	"carrot": [[[0.0, 0.35], [0.3, 0.38], [0.56, 0.4], [0.7, 0.34], [0.78, 0.16], [0.76, 0.0]], [[0.0, 0.35], [0.4, 0.26], [0.76, 0.16], [1.0, 0.07], [1.1, 0.0]]],
	"cucumber": [[[0.0, 0.31], [0.4, 0.31], [0.68, 0.27], [0.84, 0.15], [0.88, 0.0]], [[0.0, 0.31], [0.4, 0.31], [0.68, 0.28], [0.86, 0.17], [0.91, 0.0]]],
	"eggplant": [[[0.0, 0.36], [0.28, 0.3], [0.52, 0.25], [0.68, 0.18], [0.72, 0.0]], [[0.0, 0.36], [0.26, 0.42], [0.52, 0.42], [0.74, 0.3], [0.84, 0.12], [0.86, 0.0]]],
	"corn": [[[0.0, 0.37], [0.3, 0.36], [0.56, 0.3], [0.72, 0.18], [0.76, 0.0]], [[0.0, 0.37], [0.3, 0.35], [0.58, 0.27], [0.8, 0.15], [0.9, 0.0]]],
	"sweetpotato": [[[0.0, 0.4], [0.26, 0.37], [0.52, 0.27], [0.74, 0.12], [0.88, 0.0]], [[0.0, 0.4], [0.24, 0.36], [0.5, 0.25], [0.72, 0.1], [0.92, 0.0]]],
	"daikon": [[[0.0, 0.37], [0.32, 0.39], [0.6, 0.37], [0.74, 0.24], [0.78, 0.0]], [[0.0, 0.37], [0.36, 0.35], [0.7, 0.22], [0.9, 0.09], [1.12, 0.0]]],
	"chili": [[[0.0, 0.22], [0.3, 0.23], [0.52, 0.2], [0.62, 0.12], [0.64, 0.0]], [[0.0, 0.22], [0.36, 0.18], [0.68, 0.1], [0.92, 0.035], [1.0, 0.0]]],
}
## how much a long one bows: its middle line at x out from the cut
static func _bow(id: String, x: float) -> float:
	match id:
		"banana": return 0.42 * x * x
		"chili": return 0.3 * x * x * (1.0 if x > 0.0 else 0.2)
		"cucumber": return 0.08 * x * x
		"sweetpotato": return -0.05 * x + 0.1 * x * x
	return 0.0

static func _curve(k: ArtKit, pts: Array, fine := 4) -> PackedVector2Array:
	var p: Array = []
	for q: Array in pts: p.push_back(Vector3(q[0], q[1], 0.0))
	var out := PackedVector2Array()
	for v in ArtKit.spline(p, maxi(1, roundi(fine * k.detail))): out.push_back(Vector2(maxf(v.x, 0.0), v.y))
	return out

# ---------------- where the skin is ----------------
## how wide a round one is at height y, and how that changes with y
static func _r_at(id: String, y: float) -> Vector2:
	var P: Array = ROUND.get(id, ROUND.apple); var best := Vector2(0.05, 0.0)
	for i in P.size() - 1:
		var a: Array = P[i]; var b: Array = P[i + 1]; var y0: float = minf(a[1], b[1]); var y1: float = maxf(a[1], b[1])
		if y < y0 or y > y1 or y1 - y0 < 1e-5: continue
		var r := lerpf(a[0], b[0], (y - float(a[1])) / (float(b[1]) - float(a[1])))
		if r > best.x: best = Vector2(r, (float(b[0]) - float(a[0])) / (float(b[1]) - float(a[1])))
	return best
static func _t_at(id: String, x: float) -> Vector2:
	var P: Array = LONG[id][1 if x >= 0.0 else 0]; var u := absf(x)
	for i in P.size() - 1:
		var a: Array = P[i]; var b: Array = P[i + 1]
		if u >= float(a[0]) and u <= float(b[0]): return Vector2(lerpf(a[1], b[1], (u - float(a[0])) / maxf(float(b[0]) - float(a[0]), 1e-5)), (float(b[1]) - float(a[1])) / maxf(float(b[0]) - float(a[0]), 1e-5) * signf(x + 1e-6))
	return Vector2(0.05, 0.0)
## the point of its front skin over (x, y), and the way that faces
static func skin(i: int, x: float, y: float) -> Array:
	var L: Dictionary = LOOKS[i]; var id: String = L.id
	if L.get("long", false):
		var t := _t_at(id, x); var c := _bow(id, x); var v := clampf(y, -t.x * 0.95, t.x * 0.95); var z := sqrt(maxf(t.x * t.x - v * v, 0.0))
		return [Vector3(x, c + v, z), Vector3(-t.y, v / t.x, z / t.x).normalized()]
	if id == "mushroom":
		var r := 0.215; var z2 := sqrt(maxf(r * r - x * x, 0.0004)); return [Vector3(x, y, z2), Vector3(x / r, 0.0, z2 / r).normalized()]
	var q := _r_at(id, y); var xx := clampf(x, -q.x * 0.97, q.x * 0.97); var z3 := sqrt(maxf(q.x * q.x - xx * xx, 0.0))
	return [Vector3(xx, y, z3), Vector3(xx / q.x, -q.y, z3 / q.x).normalized()]

# ---------------- the shells ----------------
## a round one's half: its outline swept round half a turn. m(a, u) how much farther out at angle a, u of the way up
static func _shell(k: ArtKit, s: float, pr: PackedVector2Array, n := 14, m := Callable()) -> int:
	var from := k.vs.size(); var cnt := k.sides(n) + 1; var a0 := -PI / 2.0 if s > 0.0 else PI / 2.0; var P: Array = []; var last := pr.size() - 1
	for i in pr.size():
		var row := PackedVector3Array(); var u := float(i) / last
		for j in cnt:
			var a := a0 + PI * float(j) / (cnt - 1); var r := pr[i].x * (float(m.call(a, u)) if m.is_valid() else 1.0)
			row.push_back(Vector3(cos(a) * r, pr[i].y, sin(a) * r))
		P.push_back(row)
	var N2: Array = []
	for i in P.size():
		var row := PackedVector3Array(); var A: PackedVector3Array = P[maxi(i - 1, 0)]; var B: PackedVector3Array = P[mini(i + 1, last)]; var R: PackedVector3Array = P[i]
		for j in cnt:
			var a := a0 + PI * float(j) / (cnt - 1); var out := Vector3(cos(a), 0.0, sin(a))
			if pr[i].x < 0.001: row.push_back(Vector3(0.0, -1.0 if i == 0 else 1.0, 0.0)); continue
			var tu := R[mini(j + 1, cnt - 1)] - R[maxi(j - 1, 0)]; var tv := B[j] - A[j]; var nn := tv.cross(tu); var d := pr[mini(i + 1, last)] - pr[maxi(i - 1, 0)]
			var want := out * d.y - Vector3(0.0, d.x, 0.0)
			if nn.length_squared() < 1e-12: nn = want
			row.push_back(nn.normalized() if nn.dot(want) >= 0.0 else -nn.normalized())
		N2.push_back(row)
	k.grid(P, false, true, N2); return from
## a long one's half: rings about its middle line, out from the cut to its end
static func _log(k: ArtKit, s: float, id: String, n := 14, m := Callable(), fine := 4) -> int:
	var from := k.vs.size(); var pr := _curve(k, LONG[id][1 if s > 0.0 else 0], fine); var cnt := k.sides(n); var P: Array = []
	for i in pr.size():
		var x := s * pr[i].x; var c := _bow(id, x); var row := PackedVector3Array(); var u := float(i) / (pr.size() - 1)
		for j in cnt:
			var a := TAU * float(j) / cnt; var r := pr[i].y * (float(m.call(a, u)) if m.is_valid() else 1.0)
			row.push_back(Vector3(x, c + cos(a) * r, sin(a) * r))
		P.push_back(row)
	k.grid(P, true, true); return from
## colours laid over the corners made since `from`: f(p) the colour at p
static func _tint(k: ArtKit, from: int, f: Callable) -> void:
	for i in range(from, k.vs.size()):
		var c: Color = f.call(k.vs[i]); c.a = k.cs[i].a; k.cs[i] = c

# ---------------- the cut ----------------
## a flat shape on the cut face: a ring of (z, y), `lift` out of it
static func _flat(k: ArtKit, s: float, ring: PackedVector2Array, lift: float, col, rough := 0.7, simple := true) -> void:
	k.paint(col, 0.0, rough); var r := PackedVector3Array()
	for q in ring: r.push_back(Vector3(s * (GAP - lift), q.y, q.x))
	if simple: k.cap(r, Vector3(s * 50.0, 0.0, 0.0))
	else: k.cap(r, Vector3(s * 50.0, 0.0, 0.0), ring)
static func _ell(k: ArtKit, s: float, z: float, y: float, rz: float, ry: float, lift: float, col, rot := 0.0, n := 12, rough := 0.7) -> void:
	var ring := PackedVector2Array(); var m := maxi(5, roundi(n * maxf(k.detail, 0.5)))
	for i in m: var a := TAU * i / m; ring.push_back(Vector2(z, y) + Vector2(cos(a) * rz, sin(a) * ry).rotated(rot))
	_flat(k, s, ring, lift, col, rough)
## the cut's own outline, drawn in by `g` metres (and k times)
static func _outline(k: ArtKit, i: int, s: float, sc := 1.0) -> PackedVector2Array:
	var L: Dictionary = LOOKS[i]; var id: String = L.id; var out := PackedVector2Array()
	if L.get("long", false):
		var r: float = LONG[id][0][0][1]; var m := k.sides(16)
		for j in m: out.push_back(Vector2(cos(TAU * j / m), sin(TAU * j / m)) * r * sc)
		return out
	var pr := _curve(k, ROUND[id] if ROUND.has(id) else MUSH, 3)
	for q in pr: out.push_back(Vector2(q.x, q.y) * sc)
	for j in range(pr.size() - 2, 0, -1): out.push_back(Vector2(-pr[j].x, pr[j].y) * sc)
	return out
const MUSH := [[0.0, -0.6], [0.19, -0.6], [0.23, -0.5], [0.2, -0.2], [0.21, -0.03], [0.46, -0.06], [0.6, 0.06], [0.57, 0.26], [0.4, 0.46], [0.18, 0.57], [0.0, 0.59]]

## its cut face: the skin's edge, the flesh, what is inside it, and the velcro
static func _cut(k: ArtKit, i: int, s: float, rim: String, flesh: String) -> void:
	var id: String = LOOKS[i].id; var odd := id in ["mushroom", "onion", "garlic"]
	_flat(k, s, _outline(k, i, s, 1.0), 0.0, rim, 0.5, not odd); _flat(k, s, _outline(k, i, s, 0.9), 0.004, flesh, 0.75, not odd)
	if k.detail > 0.4: _inside(k, id, s)
	# the velcro: a round of it, the right half's hooks, the left half's loops
	k.push(Transform3D(Basis(Vector3.BACK, s * PI / 2.0), Vector3(s * GAP, 0.0, 0.0)))   # (its y out of the cut)
	k.paint("e9e6dc" if s < 0.0 else "d9dcdf", 0.0, 0.95).cyl(0.15, 0.145, 0.03, 14)
	if k.detail > 0.8:
		for j in 12:
			var a := 2.399 * j; var r := 0.036 * sqrt(float(j) + 0.4); k.paint("ffffff" if s < 0.0 else "aeb4ba", 0.0, 0.9)
			if s < 0.0: k.ball(Vector3(cos(a) * r, 0.034, sin(a) * r), Vector3(0.024, 0.014, 0.024), 6, 3)
			else: k.at(Vector3(cos(a) * r, 0.03, sin(a) * r)); k.cyl(0.008, 0.013, 0.018, 5); k.pop()
	k.pop()

## what each has inside, drawn on its cut
static func _inside(k: ArtKit, id: String, s: float) -> void:
	match id:
		"apple", "pear":
			var y := -0.02 if id == "apple" else -0.2
			for z: float in [-1.0, 1.0]:
				_ell(k, s, z * 0.1, y, 0.12, 0.2, 0.007, "efe0a4", z * -0.35); _ell(k, s, z * 0.17, y - 0.02, 0.035, 0.07, 0.012, "4a2a18", z * -0.3, 8, 0.35)
			_ell(k, s, 0.0, 0.3, 0.018, 0.12, 0.01, "9a7a3c", 0.0, 6)
		"orange", "lemon":
			var L := id == "lemon"; var R := 0.4 if L else 0.47; var n := 9
			_ell(k, s, 0.0, 0.0, R + 0.03, R + 0.03, 0.007, "fff6dc", 0.0, 18)
			for j in n:
				var a0 := TAU * (j + 0.07) / n; var a1 := TAU * (j + 0.93) / n; var w := PackedVector2Array([Vector2(cos((a0 + a1) / 2.0), sin((a0 + a1) / 2.0)) * 0.07])
				for q in 4: var a := lerpf(a0, a1, q / 3.0); w.push_back(Vector2(cos(a), sin(a)) * R * (0.95 if q in [0, 3] else 1.0))
				_flat(k, s, w, 0.011, "ffe04a" if L else "ff9d2a", 0.35)
		"watermelon":
			_flat(k, s, _outline(k, 5, s, 0.86), 0.007, "ff4655", 0.5)
			for j in 14:
				var a := TAU * j / 14.0; var r := 0.31 if j % 2 == 0 else 0.4; _ell(k, s, cos(a) * r, sin(a) * r * 0.92, 0.022, 0.04, 0.012, "231a18", a + PI / 2.0, 7, 0.3)
		"strawberry": _flat(k, s, _outline(k, 4, s, 0.62), 0.007, "ffc9cf", 0.6); _flat(k, s, _outline(k, 4, s, 0.34), 0.011, "fff3f0", 0.6)
		"kiwi":
			_ell(k, s, 0.0, 0.0, 0.3, 0.36, 0.007, "8cc63a", 0.0, 16); _ell(k, s, 0.0, 0.0, 0.17, 0.24, 0.01, "f3f2cf", 0.0, 14)
			for j in 20: var a := TAU * j / 20.0; _ell(k, s, cos(a) * 0.25, sin(a) * 0.31, 0.012, 0.026, 0.013, "1f1a17", a + PI / 2.0, 6, 0.3)
		"peach", "avocado":
			var y := -0.03 if id == "peach" else -0.17; var r := 0.2 if id == "peach" else 0.24
			if id == "peach": _ell(k, s, 0.0, y, 0.29, 0.31, 0.007, "ff9d7a", 0.0, 16)
			if s > 0.0:   # (the stone stays in the right half; the left has its hollow)
				k.paint("7a4526" if id == "avocado" else "a5673a", 0.0, 0.35 if id == "avocado" else 0.8, ArtKit.WOOD); k.ball(Vector3(GAP, y, 0.0), Vector3(0.1, r * 1.1, r), 14, 8)
			else: _ell(k, s, 0.0, y, r, r * 1.1, 0.01, "c79a5a" if id == "peach" else "b7a84a", 0.0, 16)
		"banana":
			_ell(k, s, 0.0, 0.0, 0.19, 0.19, 0.007, "fff8dc", 0.0, 14)
			for j in 6: var a := TAU * j / 6.0; _ell(k, s, cos(a) * 0.17, sin(a) * 0.17, 0.012, 0.012, 0.011, "6b4a24", 0.0, 5)
		"pineapple":
			_ell(k, s, 0.0, -0.06, 0.1, 0.42, 0.007, "ffef9a", 0.0, 12)
			for j in 9: var a := TAU * j / 9.0; _ell(k, s, cos(a) * 0.28, -0.06 + sin(a) * 0.34, 0.02, 0.075, 0.009, "f2b92c", a + PI / 2.0, 7)
		"grape":
			for j in 9:
				var row := 0 if j < 4 else (1 if j < 7 else 2); var z := [-0.33, -0.11, 0.11, 0.33, -0.21, 0.0, 0.21, -0.09, 0.1][j] as float; var y := [0.22, 0.22, 0.22, 0.22, -0.02, -0.02, -0.02, -0.26, -0.26][j] as float
				_ell(k, s, z, y, 0.115, 0.115, 0.008 + 0.001 * row, "c7a0e0", 0.0, 10, 0.3)
		"tomato":
			for j in 5:
				var a := TAU * (j + 0.5) / 5.0; _ell(k, s, cos(a) * 0.32, -0.02 + sin(a) * 0.22, 0.13, 0.1, 0.008, "ffb25a", a, 10, 0.25)
				for q in 3: _ell(k, s, cos(a + (q - 1) * 0.16) * 0.34, -0.02 + sin(a + (q - 1) * 0.16) * 0.23, 0.014, 0.022, 0.012, "ffe9a8", a, 5)
		"carrot", "daikon":
			var c := id == "carrot"; _ell(k, s, 0.0, 0.0, 0.2, 0.2, 0.007, "ffb04a" if c else "eef3e4", 0.0, 14); _ell(k, s, 0.0, 0.0, 0.185, 0.185, 0.01, "ffc877" if c else "fdfefa", 0.0, 14)
		"cucumber":
			_ell(k, s, 0.0, 0.0, 0.21, 0.21, 0.007, "e6f2c4", 0.0, 14)
			for j in 9: var a := TAU * j / 9.0; _ell(k, s, cos(a) * 0.185, sin(a) * 0.185, 0.014, 0.034, 0.011, "c3d48a", a + PI / 2.0, 6)
		"eggplant":
			for j in 16: var a := 2.399 * j; var r := 0.072 * sqrt(j + 3.0); _ell(k, s, cos(a) * r, sin(a) * r, 0.012, 0.018, 0.008, "b99b5a", a, 5)
		"corn":
			_ell(k, s, 0.0, 0.0, 0.2, 0.2, 0.007, "f4efd6", 0.0, 14)
			for j in 14: var a := TAU * j / 14.0; _ell(k, s, cos(a) * 0.28, sin(a) * 0.28, 0.05, 0.075, 0.009, "ffd23a", a - PI / 2.0, 8)
		"onion":
			for j in 4: var c := 0.76 - 0.17 * j; _flat(k, s, _outline(k, 16, s, c), 0.006 + 0.004 * j, "e3d6b0" if j % 2 == 0 else "fdfaf0", 0.5, false)
		"sweetpotato", "potato": _ell(k, s, 0.0, 0.0, 0.24, 0.2, 0.007, "ffe39a" if id == "sweetpotato" else "fbeec0", 0.0, 14)
		"mushroom":
			for z: float in [-1.0, 1.0]: _ell(k, s, z * 0.36, 0.02, 0.17, 0.05, 0.008, "a98a6a", z * -0.12, 10)
		"paprika", "chili":
			var p := id == "paprika"
			if p:
				_ell(k, s, 0.0, 0.0, 0.37, 0.38, 0.007, "e59a12", 0.0, 16)
				for z: float in [-1.0, 1.0]: _ell(k, s, z * 0.2, -0.05, 0.03, 0.3, 0.01, "ffe79a", 0.0, 8)
			else: _ell(k, s, 0.0, 0.0, 0.14, 0.14, 0.007, "c61c14", 0.0, 12)
			for j in 9: var a := 2.399 * j; var r := (0.045 if p else 0.03) * sqrt(j + 1.0); _ell(k, s, cos(a) * r, (0.2 if p else 0.0) + sin(a) * r, 0.026 if p else 0.018, 0.02 if p else 0.014, 0.012, "fff1c4", a, 6)
		"kabocha":
			_ell(k, s, 0.0, -0.02, 0.34, 0.2, 0.007, "f08a1c", 0.0, 14)
			for j in 8: var a := TAU * j / 8.0; _ell(k, s, cos(a) * 0.23, -0.02 + sin(a) * 0.12, 0.03, 0.055, 0.011, "fff0c8", a + PI / 2.0, 7)
		"chamoe":
			_ell(k, s, 0.0, 0.0, 0.17, 0.38, 0.007, "fff1b8", 0.0, 14)
			for j in 12: var a := TAU * j / 12.0; _ell(k, s, cos(a) * 0.1, sin(a) * 0.28, 0.018, 0.034, 0.011, "e8c86a", a, 6)
		"persimmon":
			for j in 8: var a := TAU * j / 8.0; _ell(k, s, cos(a) * 0.24, -0.02 + sin(a) * 0.17, 0.12, 0.028, 0.008, "ffc46a", a, 8)
		"garlic":
			for z: float in [-1.0, 1.0]: _ell(k, s, z * 0.24, -0.1, 0.17, 0.26, 0.007, "f0e2b4", z * -0.3, 12); _ell(k, s, z * 0.24, -0.1, 0.14, 0.23, 0.01, "fffbe9", z * -0.3, 12)

# ---------------- a half ----------------
static func half(k: ArtKit, i: int, s: float) -> void:
	var L: Dictionary = LOOKS[i]; var id: String = L.id
	k.at(Vector3(s * GAP, 0.0, 0.0)); _body(k, id, s); k.pop()
	_cut(k, i, s, RIM[id][0], RIM[id][1])
	_face(k, i, s)
const RIM := {"apple": ["d9372e", "fbf0c8"], "pear": ["c9c04a", "fbf7dc"], "orange": ["f58a1f", "fff3d6"], "lemon": ["f7d51d", "fffbe0"], "strawberry": ["e02b3c", "ff8a94"], "watermelon": ["2f7d3b", "f2f7e0"], "kiwi": ["7d5a35", "a5d64a"],
	"peach": ["ffa08a", "ffe3b0"], "banana": ["f6cf2f", "fff0b4"], "pineapple": ["d08a26", "ffe066"], "grape": ["5b2a8a", "8d5cb8"], "tomato": ["e2321f", "ff6a4a"], "carrot": ["f07a1c", "ff9a3c"], "cucumber": ["3c7d34", "d8ecb0"], "eggplant": ["4b2467", "f1e8c4"],
	"corn": ["f2b91e", "ffe58a"], "onion": ["c98a3a", "f8f2de"], "potato": ["b98a4e", "f6e2a2"], "sweetpotato": ["a03a5a", "ffd262"], "daikon": ["f1f3ea", "fbfcf6"], "mushroom": ["a9744a", "f5ecdc"], "paprika": ["ffb81c", "ffd35a"], "chili": ["d41f1a", "f2523a"],
	"kabocha": ["2f5a34", "ffae2c"], "avocado": ["33492a", "e3ea8e"], "chamoe": ["f7cf1f", "fffdf0"], "persimmon": ["f5821c", "ffab4a"], "garlic": ["efe6da", "fbf6e2"]}

static func _pr(k: ArtKit, id: String, fine := 3) -> PackedVector2Array: return _curve(k, ROUND[id], fine)

static func _body(k: ArtKit, id: String, s: float) -> void:
	var fine := k.detail > 0.8
	match id:
		"apple":
			k.paint("e03a30", 0.0, 0.28); var f := _shell(k, s, _pr(k, id))
			_tint(k, f, func(p: Vector3) -> Color: return Color("d62f2c").lerp(Color("ffb63c"), clampf((p.y - 0.28) * 2.2 - absf(p.x) * 0.5, 0.0, 0.75)))
			if s > 0.0: _stem(k, Vector3(0.02, 0.36, 0.0), Vector3(0.09, 0.3, 0.02), 0.032)
			else: _leaf(k, Vector3(-0.02, 0.44, 0.0), Vector3(-0.36, 0.2, 0.06), 0.13, "4fae3c")
		"pear":
			k.paint("d6cc4c", 0.0, 0.35); var f := _shell(k, s, _pr(k, id))
			_tint(k, f, func(p: Vector3) -> Color: return Color("cfc94a").lerp(Color("e9a94a"), clampf(0.55 * sin(p.x * 3.0 + 0.6) - p.y * 0.5, 0.0, 0.55)))
			if s > 0.0: _stem(k, Vector3(0.01, 0.62, 0.0), Vector3(0.08, 0.26, 0.0), 0.03)
			else: _leaf(k, Vector3(-0.02, 0.68, 0.0), Vector3(-0.3, 0.16, 0.04), 0.11, "6db43f")
			if fine: _dots(k, 1, s, 14, "a58d2e", 0.012)
		"orange":
			k.paint("ff9320", 0.0, 0.5); _shell(k, s, _pr(k, id), 14, (func(a: float, u: float) -> float: return 1.0 + 0.006 * sin(a * 21.0 + u * 40.0)) if fine else Callable())
			if fine: _dots(k, 2, s, 16, "e2720c", 0.011)
			if s > 0.0: k.paint("4f8f3a", 0.0, 0.6); k.at(Vector3(0.0, 0.5, 0.0)); k.cyl(0.06, 0.04, 0.05, 6); k.pop()
			else: _leaf(k, Vector3(-0.02, 0.5, 0.0), Vector3(-0.4, 0.12, -0.05), 0.15, "3f9a3f")
		"lemon": k.paint("ffe028", 0.0, 0.42); _log(k, s, id, 14, (func(a: float, u: float) -> float: return 1.0 + 0.008 * sin(a * 13.0 + u * 30.0)) if fine else Callable())
		"strawberry":
			k.paint("ea2f42", 0.0, 0.3); _shell(k, s, _pr(k, id)); _seeds(k, 4, s, 15 if fine else 8, "ffe48a")
			for j in 5: var a := (-PI / 2.0 if s > 0.0 else PI / 2.0) + PI * (j + 0.5) / 5.0; _leaf(k, Vector3(cos(a) * 0.05, 0.47, sin(a) * 0.05), Vector3(cos(a) * 0.4, -0.02, sin(a) * 0.4), 0.09, "3fa045", 0.1)
			if s > 0.0: _stem(k, Vector3(0.0, 0.47, 0.0), Vector3(0.05, 0.2, 0.0), 0.028, "5fae4a")
		"watermelon":
			k.paint("3f9a48", 0.0, 0.35); var f := _shell(k, s, _pr(k, id, 4), 26)
			_tint(k, f, func(p: Vector3) -> Color:
				var a := atan2(p.z, p.x); var w := sin(a * 11.0 + sin(p.y * 13.0 + a * 3.0) * 0.55); return Color("1c5a2a") if w > 0.18 else Color("59b152"))
			if s > 0.0: _stem(k, Vector3(0.0, 0.56, 0.0), Vector3(0.14, 0.12, 0.0), 0.03, "7a9a4a")
		"kiwi":
			k.paint("8a6238", 0.0, 0.95, ArtKit.CLOTH); _shell(k, s, _pr(k, id))
			if fine: _dots(k, 6, s, 20, "6b4a28", 0.013)
			if s > 0.0: k.paint("5a3d22", 0.0, 0.9); k.ball(Vector3(0.0, 0.53, 0.0), Vector3(0.07, 0.03, 0.07), 7, 3)
		"peach":
			k.paint("ffb59a", 0.0, 0.75); var f := _shell(k, s, _pr(k, id))
			_tint(k, f, func(p: Vector3) -> Color: return Color("ffd1a4").lerp(Color("ff6f78"), clampf(0.35 + p.y * 0.8 + absf(p.x) * 0.7, 0.0, 0.95)))
			if s > 0.0: _leaf(k, Vector3(0.02, 0.6, 0.0), Vector3(0.42, 0.06, 0.05), 0.13, "57ab3f")
			else: _stem(k, Vector3(-0.01, 0.58, 0.0), Vector3(-0.04, 0.14, 0.0), 0.035)
		"banana":
			k.paint("ffd935", 0.0, 0.45); var f := _log(k, s, id, 10, func(a: float, _u: float) -> float: return 1.0 + 0.05 * cos(a * 5.0))
			_tint(k, f, func(p: Vector3) -> Color:
				var x := absf(p.x); return Color("5a3f22") if x > (0.93 if p.x < 0.0 else 0.82) else (Color("c8c23a").lerp(Color("ffd935"), clampf((0.93 - x) * 6.0, 0.0, 1.0)) if x > 0.74 else Color("ffd935")))
			if fine: for j in 5: var q := skin(8, s * (0.24 + 0.1 * j), -0.06 + 0.05 * sin(j * 2.3)); KkBase.mark(k, q[0], q[1], 0.024, 0.014, "a9772c", 0.6, 0.006)
		"pineapple":
			k.paint("e6a02c", 0.0, 0.6)
			var f := _shell(k, s, _pr(k, id, 5 if fine else 3), 24 if fine else 14, (func(a: float, u: float) -> float: return 0.97 + 0.055 * absf(sin(a * 5.0 + u * 11.0)) * absf(sin(a * 5.0 - u * 11.0))) if fine else Callable())
			_tint(k, f, func(p: Vector3) -> Color:
				var a := atan2(p.z, p.x); var u := (p.y + 0.62) / 1.14; var w := absf(sin(a * 5.0 + u * 11.0)) * absf(sin(a * 5.0 - u * 11.0)); return Color("a8641a").lerp(Color("f6b93a"), clampf(w * 1.7, 0.0, 1.0)))
			for r in 3:
				for j in 4 - (r % 2):
					var a := (-PI / 2.0 if s > 0.0 else PI / 2.0) + PI * (j + 0.5) / (4 - r % 2); var o := 0.42 - 0.13 * r
					_leaf(k, Vector3(cos(a) * 0.1, 0.48 + 0.05 * r, sin(a) * 0.1), Vector3(cos(a) * o, 0.34 + 0.16 * r, sin(a) * o), 0.075, ["3f8f3e", "56a84a", "74c058"][r], 0.12)
		"grape":
			var R := 0.17; var rows := [[0.3, 0.33, 5], [0.09, 0.3, 5], [-0.12, 0.22, 4], [-0.32, 0.12, 3], [-0.46, 0.0, 1]]
			for r: Array in rows:
				for j in int(r[2]):
					var a := (-PI / 2.0 if s > 0.0 else PI / 2.0) + PI * ((j + 0.5) / float(r[2])); var p := Vector3(cos(a) * float(r[1]) + s * 0.03, r[0], sin(a) * float(r[1])); p.x = s * maxf(absf(p.x), 0.1)
					k.paint(["6a35a0", "5a2b8e", "7d45b4"][(j + int(absf(r[0] * 10.0))) % 3], 0.0, 0.22); k.ball(p, Vector3.ONE * R, 11 if fine else 9, 7 if fine else 5)
			if s > 0.0: _stem(k, Vector3(0.02, 0.42, 0.0), Vector3(0.05, 0.26, 0.0), 0.032, "7d6a34")
			else: _leaf(k, Vector3(-0.02, 0.5, 0.0), Vector3(-0.44, 0.1, 0.1), 0.2, "55a545")
		"tomato":
			k.paint("e8351f", 0.0, 0.22); _shell(k, s, _pr(k, id), 18, func(a: float, u: float) -> float: return 1.0 - 0.055 * (1.0 - absf(cos(a * 3.0))) * sin(u * PI))
			for j in 3: var a := (-PI / 2.0 if s > 0.0 else PI / 2.0) + PI * (j + 0.5) / 3.0; _leaf(k, Vector3(cos(a) * 0.03, 0.36, sin(a) * 0.03), Vector3(cos(a) * 0.34, 0.03, sin(a) * 0.34), 0.07, "3b8f3c", 0.1)
			if s > 0.0: _stem(k, Vector3(0.0, 0.32, 0.0), Vector3(0.05, 0.22, 0.02), 0.03, "4e8a3a")
		"carrot":
			k.paint("ff8a26", 0.0, 0.5); _log(k, s, id, 14, func(a: float, u: float) -> float: return 1.0 - 0.03 * maxf(0.0, sin(u * 34.0 + 2.0 * sin(a))))
			if s < 0.0:
				for j in 7:
					var a := TAU * j / 7.0; var d := Vector3(-0.42 - 0.12 * (j % 3), cos(a) * 0.2 + 0.1, sin(a) * 0.22); _leaf(k, Vector3(-0.74, cos(a) * 0.06, sin(a) * 0.06), d, 0.07, ["3d9a3a", "5bb548"][j % 2], 0.05)
		"cucumber":
			k.paint("3f8a38", 0.0, 0.4); var f := _log(k, s, id)
			_tint(k, f, func(p: Vector3) -> Color: return Color("2f6f2f").lerp(Color("7fb85a"), clampf(sin(atan2(p.z, p.y) * 8.0) * 0.5 + 0.1 + absf(p.x) * 0.35, 0.0, 1.0)))
			for j in 16 if fine else 7: var a := 2.399 * j; var x := s * (0.12 + 0.68 * float(j) / (16.0 if fine else 7.0)); var t := _t_at(id, x); k.paint("a9cf7a", 0.0, 0.5); k.ball(Vector3(x, _bow(id, x) + cos(a) * t.x, sin(a) * t.x), Vector3(0.026, 0.026, 0.026), 6, 4)
			if s < 0.0: k.paint("8aa04a", 0.0, 0.7); k.at(Vector3(-0.86, 0.06, 0.0), Vector3(0, 0, PI / 2.0)); k.cyl(0.05, 0.035, 0.12, 6); k.pop()
		"eggplant":
			k.paint("4e2670", 0.0, 0.16); _log(k, s, id)
			if s < 0.0:
				for j in 5: var a := TAU * j / 5.0; _leaf(k, Vector3(-0.68, cos(a) * 0.12, sin(a) * 0.12), Vector3(0.34, cos(a) * 0.17, sin(a) * 0.17), 0.12, "58903e", 0.05)
				k.paint("6a9a44", 0.0, 0.6); k.at(Vector3(-0.66, 0.0, 0.0), Vector3(0, 0, PI / 2.0)); k.cyl(0.17, 0.12, 0.08, 9); k.at(Vector3(0.0, 0.06, 0.0)); k.cyl(0.055, 0.045, 0.2, 7); k.pop(); k.pop()
		"corn":
			k.paint("ffcf2e", 0.0, 0.32); var kern := func(a: float, u: float) -> float: return 0.93 + 0.1 * sqrt(absf(sin(a * 8.0)) * absf(sin(u * PI * (7.0 if s > 0.0 else 6.0))))
			var f := _log(k, s, id, 32 if fine else 16, kern if fine else Callable(), 6 if fine else 4)
			_tint(k, f, func(p: Vector3) -> Color: return Color("ffd53a") if int(floor((p.x + 9.0) * 9.0) + floor(atan2(p.z, p.y) * 5.0)) % 3 != 0 else Color("ffe67a"))
			if s < 0.0:
				for j in 5: var a := TAU * j / 5.0 + 0.3; _leaf(k, Vector3(-0.78, cos(a) * 0.08, sin(a) * 0.08), Vector3(0.62, cos(a) * 0.36, sin(a) * 0.36), 0.17, ["7cbf55", "98cf6c"][j % 2], -0.12)
				k.paint("8db860", 0.0, 0.7); k.at(Vector3(-0.72, 0.0, 0.0), Vector3(0, 0, PI / 2.0)); k.cyl(0.1, 0.07, 0.2, 8); k.pop()
			else:
				for j in 5: var a := TAU * j / 5.0; KkBase.limb(k, [Vector3(0.84, 0.0, 0.0), Vector3(0.98, cos(a) * 0.06, sin(a) * 0.06), Vector3(1.08, cos(a) * 0.14 - 0.05, sin(a) * 0.14)], [0.016, 0.014, 0.006], 2, 4)
		"onion":
			k.paint("d79a46", 0.0, 0.3); var f := _shell(k, s, _pr(k, id), 20)
			_tint(k, f, func(p: Vector3) -> Color: return Color("cf8a3a").lerp(Color("efc47c"), 0.5 + 0.5 * sin(atan2(p.z, p.x) * 14.0)))
			if s > 0.0: for j in 5: var a := -PI / 2.0 + PI * (j + 0.5) / 5.0; KkBase.limb(k, [Vector3(cos(a) * 0.05, -0.45, sin(a) * 0.05), Vector3(cos(a) * 0.12, -0.49, sin(a) * 0.12)], [0.014, 0.005], 1, 4)
		"potato":
			k.paint("c99a5c", 0.0, 0.8); _shell(k, s, _pr(k, id), 14, func(a: float, u: float) -> float: return 1.0 + 0.06 * sin(a * 2.0 + 1.0 + u * 4.0) * sin(u * PI))
			for j in 6: var q := skin(17, s * (0.2 + 0.06 * j), [0.3, -0.05, 0.22, -0.28, 0.05, -0.18][j]); KkBase.mark(k, q[0], q[1], 0.036, 0.02, "8f6a3a", 0.9, 0.008)
		"sweetpotato":
			k.paint("a93e60", 0.0, 0.75); _log(k, s, id, 13, func(a: float, u: float) -> float: return 1.0 + 0.05 * sin(a * 2.0 + u * 7.0))
			for j in 5: var q := skin(18, s * (0.3 + 0.1 * j), 0.1 * sin(j * 2.1)); KkBase.mark(k, q[0], q[1], 0.045, 0.01, "7d2743", 0.9, 0.006)
		"daikon":
			k.paint("f6f7ef", 0.0, 0.42); var f := _log(k, s, id)
			_tint(k, f, func(p: Vector3) -> Color: return Color("f8f9f2").lerp(Color("a9d06a"), clampf((-p.x - 0.3) * 2.6, 0.0, 1.0)))
			if s < 0.0:
				for j in 6: var a := TAU * j / 6.0; _leaf(k, Vector3(-0.74, cos(a) * 0.07, sin(a) * 0.07), Vector3(-0.5, cos(a) * 0.24 + 0.16, sin(a) * 0.24), 0.1, ["3f9a3f", "5fb64c"][j % 2], 0.08)
		"mushroom":
			k.paint("f3e9d8", 0.0, 0.7); _shell(k, s, _curve(k, [[0.0, -0.6], [0.17, -0.6], [0.23, -0.52], [0.2, -0.22], [0.21, 0.0], [0.3, 0.02]], 3))
			k.paint("d9c4a4", 0.0, 0.8); _shell(k, s, _curve(k, [[0.2, 0.0], [0.42, -0.04], [0.56, 0.0]], 2), 18, func(a: float, _u: float) -> float: return 1.0 + 0.02 * sin(a * 24.0))
			k.paint("b0703c", 0.0, 0.45); _shell(k, s, _curve(k, [[0.54, -0.03], [0.62, 0.04], [0.6, 0.22], [0.44, 0.45], [0.2, 0.57], [0.0, 0.59]], 3))
			for q: Array in [[0.2, 0.42, 0.075], [0.42, 0.24, 0.06], [0.12, 0.2, 0.05], [0.5, 0.06, 0.045]]:
				var z := sqrt(maxf(0.0, 0.36 - float(q[0]) * float(q[0]) - pow(float(q[1]) - 0.0, 2.0) * 0.95)); var p := Vector3(s * float(q[0]), q[1], z); KkBase.mark(k, p, Vector3(p.x, p.y * 0.9 + 0.05, p.z).normalized(), q[2], q[2], "f6e6cc", 0.6, 0.014)
		"paprika":
			k.paint("ffb81c", 0.0, 0.18); _shell(k, s, _pr(k, id), 20, func(a: float, u: float) -> float: return 1.0 - 0.13 * (1.0 - absf(cos(a * 2.0))) * (0.4 + 0.6 * sin(u * PI)))
			if s > 0.0: _stem(k, Vector3(0.0, 0.34, 0.0), Vector3(0.08, 0.32, 0.0), 0.055, "4e9a3e")
			else: k.paint("4e9a3e", 0.0, 0.6); k.ball(Vector3(-0.06, 0.38, 0.0), Vector3(0.12, 0.05, 0.15), 9, 4)
		"chili":
			k.paint("e0251c", 0.0, 0.14); _log(k, s, id, 12)
			if s < 0.0:
				k.paint("4f9a3c", 0.0, 0.5); k.at(Vector3(-0.56, 0.02, 0.0), Vector3(0, 0, PI / 2.0)); k.cyl(0.2, 0.09, 0.12, 9); k.pop()
				KkBase.limb(k, [Vector3(-0.64, 0.02, 0.0), Vector3(-0.82, 0.06, 0.0), Vector3(-0.96, 0.18, 0.0)], [0.05, 0.036, 0.042], 3, 6)
		"kabocha":
			k.paint("2f6238", 0.0, 0.5); var f := _shell(k, s, _pr(k, id), 26, func(a: float, u: float) -> float: return 1.0 - 0.1 * (1.0 - absf(cos(a * 5.0))) * sin(u * PI))
			_tint(k, f, func(p: Vector3) -> Color: return Color("264f2e").lerp(Color("8fb56a"), clampf(pow(1.0 - absf(cos(atan2(p.z, p.x) * 5.0)), 3.0) * 1.2, 0.0, 0.85)))
			if s > 0.0: _stem(k, Vector3(0.0, 0.3, 0.0), Vector3(0.06, 0.2, 0.03), 0.07, "a58f5a")
		"avocado":
			k.paint("3d5a30", 0.0, 0.6); _shell(k, s, _pr(k, id), 15, (func(a: float, u: float) -> float: return 1.0 + 0.018 * sin(a * 11.0) * sin(u * 26.0)) if fine else Callable())
			if s > 0.0: k.paint("7a6238", 0.0, 0.8); k.ball(Vector3(0.02, 0.61, 0.0), Vector3(0.05, 0.03, 0.05), 6, 3)
		"chamoe":
			k.paint("ffd21f", 0.0, 0.3); var f := _shell(k, s, _pr(k, id), 30, func(a: float, u: float) -> float: return 1.0 - 0.04 * pow(absf(sin(a * 5.0)), 8.0) * sin(u * PI))
			_tint(k, f, func(p: Vector3) -> Color: return Color("ffd21f").lerp(Color("fffbea"), clampf((absf(sin(atan2(p.z, p.x) * 5.0)) - 0.86) * 9.0, 0.0, 1.0)))
			if s > 0.0: _stem(k, Vector3(0.0, 0.56, 0.0), Vector3(0.03, 0.12, 0.0), 0.035, "a9a04a")
		"persimmon":
			k.paint("ff8b22", 0.0, 0.2); _shell(k, s, _pr(k, id), 16, func(a: float, u: float) -> float: return 1.0 - 0.05 * (1.0 - absf(cos(a * 2.0 + PI / 4.0))) * sin(u * PI))
			for j in 2: var a := (-PI / 2.0 if s > 0.0 else PI / 2.0) + PI * (j + 0.5) / 2.0; _leaf(k, Vector3(cos(a) * 0.02, 0.37, sin(a) * 0.02), Vector3(cos(a) * 0.4, 0.05, sin(a) * 0.4), 0.2, "7d8f4a", 0.04)
			if s > 0.0: k.paint("6a5a34", 0.0, 0.8); k.at(Vector3(0.0, 0.36, 0.0)); k.cyl(0.05, 0.04, 0.09, 6); k.pop()
		"garlic":
			k.paint("f7f0e6", 0.0, 0.4); var f := _shell(k, s, _pr(k, id), 22, func(a: float, u: float) -> float: return 1.0 - 0.12 * (1.0 - absf(cos(a * 3.0))) * sin(minf(u * 1.5, 1.0) * PI))
			_tint(k, f, func(p: Vector3) -> Color: return Color("fbf6ee").lerp(Color("c9a3bf"), clampf(pow(1.0 - absf(cos(atan2(p.z, p.x) * 3.0)), 2.0) * 0.7 + maxf(0.0, p.y - 0.4) * 0.5, 0.0, 0.8)))

## a stalk from p along d
static func _stem(k: ArtKit, p: Vector3, d: Vector3, r: float, col := "7a5230") -> void:
	k.paint(col, 0.0, 0.75); KkBase.limb(k, [p, p + d * 0.5 + Vector3(-d.x * 0.25, 0.0, 0.0), p + d], [r * 1.15, r * 0.8, r * 1.1], 2, 6)
## a leaf from p out to p + d, w across at its widest, its middle lifted by `arch`
static func _leaf(k: ArtKit, p: Vector3, d: Vector3, w: float, col: String, arch := 0.06) -> void:
	var side := d.cross(Vector3.UP); side = side.normalized() if side.length() > 0.001 else Vector3.RIGHT; var up := side.cross(d).normalized(); var n := maxi(3, roundi(5 * k.detail)); var rows: Array = []; var under: Array = []
	for i in n + 1:
		var u := float(i) / n; var c := p + d * u + up * arch * sin(u * PI); var ww := w * sin(PI * pow(u, 0.75)) * 0.5 + 0.004
		rows.push_back(PackedVector3Array([c - side * ww, c + up * 0.015, c + side * ww])); under.push_back(PackedVector3Array([c - side * ww, c - up * 0.012, c + side * ww]))
	k.paint(col, 0.0, 0.5); k.grid(rows, false, true, [], PackedFloat32Array(), false, up); k.paint(Color(col).darkened(0.18), 0.0, 0.6); k.grid(under, false, true, [], PackedFloat32Array(), false, -up)
## specks painted about a round one's skin, front and back
static func _dots(k: ArtKit, i: int, s: float, n: int, col: String, r: float) -> void:
	for j in n:
		var y := lerpf(-0.42, 0.42, fmod(j * 0.618, 1.0)) * float(LOOKS[i].cy) * 1.6; var q := _r_at(LOOKS[i].id, y); var a := (-PI / 2.0 if s > 0.0 else PI / 2.0) + PI * (0.08 + 0.84 * fmod(j * 0.381 + 0.13, 1.0))
		var nn := Vector3(cos(a), -q.y, sin(a)).normalized(); KkBase.mark(k, Vector3(cos(a) * q.x, y, sin(a) * q.x), nn, r, r, col, 0.7, 0.004)
static func _seeds(k: ArtKit, i: int, s: float, n: int, col: String) -> void:
	for j in n:
		var y := lerpf(-0.44, 0.34, (j + 0.5) / n); var q := _r_at(LOOKS[i].id, y); var a := (-PI / 2.0 if s > 0.0 else PI / 2.0) + PI * (0.1 + 0.8 * fmod(j * 0.618, 1.0))
		k.paint(col, 0.0, 0.4); k.ball(Vector3(cos(a) * q.x, y, sin(a) * q.x), Vector3(0.018, 0.03, 0.018), 5, 3)

# ---------------- its face ----------------
## a shape laid on its front skin: a fan of (x, y) round its middle, drawn out by `lift`
static func _patch(k: ArtKit, i: int, poly: PackedVector2Array, lift: float, col, rough := 0.5) -> void:
	k.paint(col, 0.0, rough); var m := Vector2.ZERO
	for q in poly: m += q
	m /= poly.size(); var c := skin(i, m.x, m.y); var ci := k._v((c[0] as Vector3) + (c[1] as Vector3) * lift, c[1]); var a: Array[int] = []; var b: Array[int] = []
	for q in poly:
		var h := skin(i, lerpf(m.x, q.x, 0.55), lerpf(m.y, q.y, 0.55)); a.push_back(k._v((h[0] as Vector3) + (h[1] as Vector3) * lift, h[1]))
		var e := skin(i, q.x, q.y); b.push_back(k._v((e[0] as Vector3) + (e[1] as Vector3) * lift * 0.6, e[1]))
	for j in poly.size():
		var j1 := (j + 1) % poly.size(); k._tri(ci, a[j], a[j1]); k._tri(a[j], b[j], b[j1]); k._tri(a[j], b[j1], a[j1])
static func _face(k: ArtKit, i: int, s: float) -> void:
	var L: Dictionary = LOOKS[i]; var er: float = L.er; var q := skin(i, s * float(L.ex), L.ey)
	KkBase.toon_eye(k, (q[0] as Vector3) - (q[1] as Vector3) * er * 0.05, q[1], er, Vector2(-s * 0.16, -0.05), L.lid, Color(RIM[L.id][0]).darkened(0.22), s)
	if L.has("cheek") and k.detail > 0.4: var c := skin(i, s * (float(L.ex) + 0.13), float(L.ey) - 0.16); KkBase.mark(k, c[0], c[1], 0.06, 0.045, L.cheek, 0.8, 0.008)
	var w: float = L.mw; var y: float = L.my; var ink := "2a1614"; var pts: Array = []
	match str(L.mouth):
		"smile", "frown", "teeth":
			var up := -0.07 if L.mouth == "frown" else 0.075
			if L.mouth == "teeth":   # (a gritted row between two lines)
				_patch(k, i, PackedVector2Array([Vector2(s * 0.004, y + 0.045), Vector2(s * w * 0.5, y + 0.06), Vector2(s * w, y + 0.085), Vector2(s * w * 0.96, y + 0.0), Vector2(s * w * 0.5, y - 0.05), Vector2(s * 0.004, y - 0.06)]), 0.012, "fffaf0", 0.25)
				for j in 3: _line(k, i, [Vector2(s * w * (0.03 + 0.3 * j), y + 0.055), Vector2(s * w * (0.03 + 0.3 * j), y - 0.05)], 0.009, ink)
				_line(k, i, [Vector2(0.0, y + 0.045), Vector2(s * w * 0.5, y + 0.06), Vector2(s * w, y + 0.085)], 0.014, ink); _line(k, i, [Vector2(0.0, y - 0.06), Vector2(s * w * 0.5, y - 0.05), Vector2(s * w, y + 0.0)], 0.014, ink)
			else:
				for j in 5: var t := j / 4.0; pts.push_back(Vector2(s * w * t, y + up * t * t))
				_line(k, i, pts, 0.019, ink)
		"zig":
			for j in 5: pts.push_back(Vector2(s * w * j / 4.0, y + (0.03 if j % 2 == 1 else -0.03)))
			_line(k, i, pts, 0.017, ink)
		"o":
			var ring := PackedVector2Array()
			for j in 8: var a := -PI / 2.0 + PI * j / 7.0; ring.push_back(Vector2(s * cos(a) * w * 0.55, y + sin(a) * 0.085))
			_patch(k, i, ring, 0.01, ink, 0.4)
		"open":
			var ring := PackedVector2Array([Vector2(0.0, y + 0.03), Vector2(s * w * 0.6, y + 0.05), Vector2(s * w, y + 0.08)])
			for j in 5: var t := (j + 1) / 5.0; ring.push_back(Vector2(s * w * (1.0 - t), y + 0.08 - 0.2 * sin(t * PI / 2.0)))
			_patch(k, i, ring, 0.01, "5a1518", 0.5); _patch(k, i, PackedVector2Array([Vector2(0.0, y + 0.03), Vector2(s * w * 0.6, y + 0.05), Vector2(s * w * 0.9, y + 0.07), Vector2(s * w * 0.6, y + 0.0), Vector2(0.0, y - 0.015)]), 0.016, "fffaf0", 0.25)
			_patch(k, i, PackedVector2Array([Vector2(0.0, y - 0.06), Vector2(s * w * 0.35, y - 0.05), Vector2(s * w * 0.42, y - 0.085), Vector2(0.0, y - 0.112)]), 0.016, "ff7a80", 0.5)
static func _line(k: ArtKit, i: int, pts: Array, r: float, col: String) -> void:
	var path := PackedVector3Array()
	for p: Vector2 in pts: var q := skin(i, p.x, p.y); path.push_back((q[0] as Vector3) + (q[1] as Vector3) * r * 0.35)
	k.paint(col, 0.0, 0.5).tube(path, r, 5)
