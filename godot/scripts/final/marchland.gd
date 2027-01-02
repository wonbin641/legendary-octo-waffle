class_name MarchLand
## One of the seven stretches of the way north in 최종장3 ((다음 버전)): the shape of its land as tools/march/land.py made it, the road
## through it, and where each of its trees, bushes and rocks stands. Everything slow is done by load_up, which may run on a thread of its
## own while the stretch before is still being driven. Its own coordinates: x east, z south; the road runs from the south end to the north.
## What is drawn is drawn by the same sums (MarchArt.LAND_GLSL): wheels, feet and bullets meet the ground that is seen.
const DIR := "res://art/march/"
const N := 1024; const CELL := 2.5; const BOX := 1280.0          # the land near by: a height every 2.5 m, 1280 m each way
const M := 512; const WIDE := 20.0; const FAR := 5120.0          # and the mountains round it: one every 20 m, 5120 m each way
const SEAM := Vector2(1170.0, 1265.0)                            # between these, from the middle, the one goes over into the other
const G := 512; const TREE := 5.0                                 # what grows: a cell each 5 m
const BIN := 40.0; const BINS := 64                                # trees are kept by squares of 40 m
const REACH := 400.0                                               # so far from the road each tree is one of its own; further off they are woods
const BAND := 18.0                                                 # so far from its middle the road knows itself (road_at)
## what stands about: trees, then what is lower, then rocks (MarchArt.PLANTS has their shapes)
const KINDS := ["pine0", "pine1", "pine2", "fir0", "fir1", "leaf0", "leaf1", "bush", "sap", "firlet",
	"a0", "a1", "a2", "a3", "a4", "a5", "b0", "b1", "b2", "b3", "b4", "b5", "b6", "boulder", "face", "stump", "log"]
const TREES := 7; const LOW := 10        # KINDS below the first are trees, below the second plants
## of each stretch: below which number by chance a tree is a pine, then a fir (the rest have broad leaves); of the low plants how many of a
## hundred are bushes, young pines, young firs; rocks: how many of a hundred cells of 5 m by the road and on slopes have one, how big
const GROWS := {
	"pine": {"mix": [0.90, 0.96], "low": [45, 40, 15], "rocks": [0.05, 0.10, 0.62], "wood": [0.012, 0.010]},
	"river": {"mix": [0.50, 0.55], "low": [80, 12, 8], "rocks": [0.06, 0.14, 0.85], "wood": [0.004, 0.006]},
	"pass": {"mix": [0.62, 0.97], "low": [35, 45, 20], "rocks": [0.22, 0.34, 1.0], "wood": [0.004, 0.004]},
	"sand": {"mix": [0.0, 0.0], "low": [100, 0, 0], "rocks": [0.018, 0.16, 1.15], "wood": [0.0, 0.0]},
	"night": {"mix": [0.55, 0.92], "low": [45, 25, 30], "rocks": [0.06, 0.12, 0.8], "wood": [0.008, 0.010]},
	"mud": {"mix": [0.16, 0.30], "low": [88, 4, 8], "rocks": [0.03, 0.08, 0.7], "wood": [0.008, 0.016]},
	"snow": {"mix": [0.14, 0.99], "low": [6, 24, 70], "rocks": [0.09, 0.20, 1.0], "wood": [0.006, 0.006]},
}
## the road's own shape over the land, metres: how deep the ruts are, how high the bank at its edge, how deep the ditch beside it, and how
## uneven it and the land beside it are
const SHAPE := {"pine": [0.055, 0.05, 0.13, 0.05], "river": [0.05, 0.05, 0.0, 0.05], "pass": [0.045, 0.10, 0.10, 0.06], "sand": [0.075, 0.07, 0.0, 0.05],
	"night": [0.055, 0.05, 0.14, 0.05], "mud": [0.150, 0.10, 0.16, 0.06], "snow": [0.085, 0.22, 0.0, 0.05]}

var n := 0; var key := ""; var info := {}; var road := PackedVector3Array(); var total := 0.0; var wide := 2.7; var level := -1e9
var pics := {}                         # the pictures the shaders read (Image), by name: near far mask wide grow way
var bins: Array = []                   # of each square of 40 m: null, or {k: kind -> rows of twelve numbers, far: the same for the trees' far pictures, at: trunks (x, z, half width)}
var shape := PackedFloat32Array([0, 0, 0, 0])
var _h := PackedByteArray(); var _f := PackedByteArray(); var _way := PackedFloat32Array(); var _lo := 0.0; var _st := 0.0; var _flo := 0.0; var _fst := 0.0

static func named(k: int) -> String: return "%sland%d.res" % [DIR, k]

func load_up(k: int) -> void:
	n = k; var r: Resource = ResourceLoader.load(named(k), "", ResourceLoader.CACHE_MODE_IGNORE); info = r.get_meta("info"); key = info.key
	road = info.road; total = float(road.size() - 1) * 2.0; wide = float(info.wide); level = float(info.level) if info.level != null else -1e9
	_lo = float(info.low); _st = float(info.step); _flo = float(info.flow); _fst = float(info.fstep); shape = PackedFloat32Array(SHAPE[key])
	for q: Array in [["h", "near"], ["far", "far"], ["mask", "mask"], ["wide", "wide"], ["grow", "grow"]]:
		var im := Image.new(); im.load_webp_from_buffer(r.get_meta(q[0])); im.convert(Image.FORMAT_RGBA8 if q[1] in ["mask", "wide"] else Image.FORMAT_RGB8); pics[q[1]] = im
	_h = (pics.near as Image).get_data(); _f = (pics.far as Image).get_data(); _ways(); _sow()

# ---------------- the height of the land ----------------
func _bil(d: PackedByteArray, n_: int, fx: float, fz: float) -> float:
	var i := clampi(int(floor(fx)), 0, n_ - 2); var j := clampi(int(floor(fz)), 0, n_ - 2); var a := clampf(fx - i, 0.0, 1.0); var b := clampf(fz - j, 0.0, 1.0); var o := (j * n_ + i) * 3; var p := o + n_ * 3
	return (float(d[o] * 256 + d[o + 1]) * (1.0 - a) + float(d[o + 3] * 256 + d[o + 4]) * a) * (1.0 - b) + (float(d[p] * 256 + d[p + 1]) * (1.0 - a) + float(d[p + 3] * 256 + d[p + 4]) * a) * b
## the land alone, without the road's ruts and the small unevenness
func land(x: float, z: float) -> float:
	var k := smoothstep(SEAM.x, SEAM.y, maxf(absf(x), absf(z))); var h := 0.0
	if k < 1.0: h = _lo + _st * _bil(_h, N, (x + BOX) / CELL - 0.5, (z + BOX) / CELL - 0.5)
	if k > 0.0: h = lerpf(h, _flo + _fst * _bil(_f, M, (x + FAR) / WIDE - 0.5, (z + FAR) / WIDE - 0.5), k)
	return h
## what the road adds to it, u to the right of its middle and s along it
func ruts(u: float, s: float) -> float:
	var a := absf(u); var r := (a - 0.915) / 0.27; var b := (a - wide - 0.1) / 0.42; var d := (a - wide - 1.15) / 0.50; var w := 0.5 + 0.28 * sin(s * 0.211) + 0.22 * sin(s * 0.083 + 1.0)
	return -shape[0] * (0.55 + 0.9 * w) * exp(-r * r) + shape[1] * exp(-b * b) - shape[2] * exp(-d * d)
func uneven(x: float, z: float) -> float: return shape[3] * (sin(x * 1.31 + 1.7 * sin(z * 0.47)) * sin(z * 1.13 + 1.3 * sin(x * 0.61)) + 0.6 * sin(x * 0.37 + z * 0.29))
## the ground one stands on
func ground(x: float, z: float) -> float:
	var h := land(x, z); var w := road_at(x, z); var on := 1.0 - smoothstep(wide - 0.3, wide + 1.2, absf(w.x))
	if absf(w.x) < 8.0: h += ruts(w.x, w.y)
	return h + uneven(x, z) * (1.0 - 0.72 * on)
func normal(x: float, z: float, e := 0.6) -> Vector3: return Vector3(ground(x - e, z) - ground(x + e, z), 2.0 * e, ground(x, z - e) - ground(x, z + e)).normalized()

# ---------------- the road ----------------
## its middle `s` metres from the south end (beyond the ends: straight on), and which way it goes there
func at(s: float) -> Vector3:
	var f := clampf(s * 0.5, 0.0, road.size() - 1.001); var i := int(f); var p := road[i].lerp(road[i + 1], f - i)
	if s < 0.0: return p + (road[0] - road[1]) * (-s * 0.5)
	if s > total: var e := road.size() - 1; return p + (road[e] - road[e - 1]) * ((s - total) * 0.5)
	return p
func way(s: float) -> Vector3:
	var d := at(s + 3.0) - at(s - 3.0); return d.normalized()
## a place beside it: u metres to the right
func beside(s: float, u: float) -> Vector3:
	var p := at(s); var d := way(s); var r := Vector3(-d.z, 0.0, d.x).normalized(); return Vector3(p.x + r.x * u, 0.0, p.z + r.z * u)
## where a place lies by it: metres to the right of its middle, metres along (1000 away from it)
func road_at(x: float, z: float) -> Vector2:
	var fx := (x + BOX) / CELL - 0.5; var fz := (z + BOX) / CELL - 0.5; var i := int(floor(fx)); var j := int(floor(fz))
	if i < 0 or j < 0 or i > N - 2 or j > N - 2: return Vector2(1000, 0)
	var o := (j * N + i) * 2; var p := o + N * 2
	if _way[o] > 900.0 or _way[o + 2] > 900.0 or _way[p] > 900.0 or _way[p + 2] > 900.0: return Vector2(1000, 0)
	var a := fx - i; var b := fz - j
	return Vector2(lerpf(lerpf(_way[o], _way[o + 2], a), lerpf(_way[p], _way[p + 2], a), b), lerpf(lerpf(_way[o + 1], _way[o + 3], a), lerpf(_way[p + 1], _way[p + 3], a), b))
## the same for the shaders: a picture of these two numbers, one every 2.5 m
func _ways() -> void:
	_way.resize(N * N * 2); _way.fill(1000.0); var steps := int(BAND / 1.25)
	for i in road.size() - 1:
		var a := road[i]; var d := road[i + 1] - a; d.y = 0.0; var l := d.length(); d /= l; var rx := -d.z; var rz := d.x
		for h in 2:
			var ox := a.x + d.x * (0.5 + h) ; var oz := a.z + d.z * (0.5 + h)
			for q in range(-steps, steps + 1):
				var ci := int(floor((ox + rx * q * 1.25 + BOX) / CELL)); var cj := int(floor((oz + rz * q * 1.25 + BOX) / CELL))
				if ci < 0 or cj < 0 or ci >= N or cj >= N: continue
				var o := (cj * N + ci) * 2; var px := (ci + 0.5) * CELL - BOX - a.x; var pz := (cj + 0.5) * CELL - BOX - a.z; var t := px * d.x + pz * d.z; var u := px * rx + pz * rz
				if _way[o] < 900.0 and absf(_way[o]) <= absf(u) + 0.01: continue
				_way[o] = u; _way[o + 1] = i * 2.0 + t
	pics["way"] = Image.create_from_data(N, N, false, Image.FORMAT_RGF, _way.to_byte_array())

# ---------------- what grows, and the rocks ----------------
## a number by chance for a cell (land.py's `scramble`, the same to the bit: the shadows of the trees are in its picture already)
static func chance(i: int, j: int, s: int) -> int:
	var h := (i * 73856093 ^ j * 19349663 ^ s * 83492791) & 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF; h = ((h ^ (h >> 15)) * 2654435761) & 0xFFFFFFFF; return h ^ (h >> 16)
## a kind of tree by what the land wants there (0..1: pines first, then firs, then broad leaves) and by chance
func _tree(want: float, c: int) -> int:
	var mix: Array = GROWS[key].mix; var w := want + ((c & 255) / 255.0 - 0.5) * 0.30; c >>= 8
	if w < float(mix[0]): return c % 3
	return 3 + c % 2 if w < float(mix[1]) else 5 + c % 2
func _sow() -> void:
	bins.resize(BINS * BINS); var g := (pics.grow as Image).get_data(); var seed_ := int(info.seed) * 100; var W: Dictionary = GROWS[key]; var low: Array = W.low; var rk: Array = W.rocks; var wd: Array = W.wood
	var near := PackedFloat32Array(); near.resize(BINS * BINS); near.fill(1e9)      # (how far each square is from the road)
	for i in range(0, road.size(), 8):
		var p := road[i]; var ci := int((p.x + BOX) / BIN); var cj := int((p.z + BOX) / BIN); var R := int(REACH / BIN) + 1
		for j in range(maxi(0, cj - R), mini(BINS, cj + R + 1)):
			for c in range(maxi(0, ci - R), mini(BINS, ci + R + 1)):
				var dx := (c + 0.5) * BIN - BOX - p.x; var dz := (j + 0.5) * BIN - BOX - p.z; var o := j * BINS + c; near[o] = minf(near[o], dx * dx + dz * dz)
	for b in BINS * BINS:
		if near[b] > REACH * REACH: continue
		var ks := {}; var far := PackedFloat32Array(); var at_ := PackedVector3Array(); var bx := (b % BINS) * 8; var bz := (b / BINS) * 8; var by_road := near[b] < 170.0 * 170.0
		for j in range(bz, bz + 8):
			for i in range(bx, bx + 8):
				var o := (j * G + i) * 3; var d := g[o] >> 3; var a := chance(j, i, seed_); var X := i * TREE - BOX; var Z := j * TREE - BOX
				if (a & 0xFFFF) * 31 < d * 65536:
					var q := chance(j, i, seed_ + 1); var x := X + ((q & 0xFFF) / 4096.0 * 0.8 + 0.1) * TREE; var z := Z + (((q >> 12) & 0xFFF) / 4096.0 * 0.8 + 0.1) * TREE
					var k := 0.78 + 0.5 * ((q >> 24) / 256.0); var t := _tree((g[o + 1] >> 4) / 15.0, a >> 16); var y := land(x, z) - 0.05
					_add(ks, t, x, y, z, k, (q & 0xFFFF) * 0.0000958738); at_.push_back(Vector3(x, z, 0.24 * k))
					far.append_array(PackedFloat32Array([k, t * 2 + ((q >> 5) & 1), 0, x, 0, k, 0, y, 0, 0, k, z]))
					continue
				var c := chance(j, i, seed_ + 2)
				if (g[o + 2] >> 4) * 65536 > (c & 0xFFFF) * 17:
					var q := chance(j, i, seed_ + 3); var x := X + (q & 0xFFF) / 4096.0 * TREE; var z := Z + ((q >> 12) & 0xFFF) / 4096.0 * TREE; var w := (c >> 16) % 100; var u := absf(road_at(x, z).x)
					if u > wide + 1.6: _add(ks, 7 if w < int(low[0]) else (8 if w < int(low[0]) + int(low[1]) else 9), x, land(x, z) - 0.06, z, 0.6 + 0.9 * ((q >> 24) / 256.0), (q & 0xFFFF) * 0.0000958738)
				if not by_road: continue
				var e := chance(j, i, seed_ + 4); var x2 := X + ((e >> 8) & 0xFF) / 256.0 * TREE; var z2 := Z + ((e >> 16) & 0xFF) / 256.0 * TREE; var u2 := absf(road_at(x2, z2).x)
				if u2 < wide + 0.9: continue
				var sl := absf(land(x2 + 2.5, z2) - land(x2 - 2.5, z2)) + absf(land(x2, z2 + 2.5) - land(x2, z2 - 2.5)); var odds := lerpf(float(rk[0]), float(rk[1]), smoothstep(0.8, 4.0, sl)) * (1.8 if u2 < wide + 5.0 else 1.0)
				var r := (e & 0xFF) / 256.0
				if level > -1e8 and land(x2, z2) < level + 0.8: odds *= 2.2
				if r < odds:
					var q := chance(j, i, seed_ + 5); var big := float(rk[2]) * (0.30 + 1.1 * pow((q & 0xFF) / 255.0, 2.2)) * (0.55 if u2 < wide + 3.0 else 1.0); var w := (q >> 8) & 0xFF
					var t := 10 + w % 13 if w < 232 else (23 if w < 247 else 24)
					if t == 24: big = maxf(big, 0.5) * (1.0 if sl > 2.5 else 0.6)
					if u2 > wide + (2.6 if t == 24 else 1.4) * big + 0.8: _add(ks, t, x2, land(x2, z2) - 0.16 * big, z2, big, ((q >> 16) & 0xFFFF) * 0.0000958738)
				elif r > 1.0 - float(wd[0]) - float(wd[1]) and u2 > wide + 4.0 and sl < 2.2: _add(ks, 25 if r > 1.0 - float(wd[0]) else 26, x2, land(x2, z2) - 0.05, z2, 0.8 + 0.4 * (((e >> 24) & 0xFF) / 256.0), (e >> 8 & 0xFFFF) * 0.0000958738)
		if ks.size() > 0: bins[b] = {"k": ks, "far": far, "at": at_}
func _add(ks: Dictionary, t: int, x: float, y: float, z: float, k: float, turn: float) -> void:
	var c := cos(turn) * k; var s := sin(turn) * k
	if not ks.has(t): ks[t] = PackedFloat32Array()
	ks[t].append_array(PackedFloat32Array([c, 0, s, x, 0, k, 0, y, -s, 0, c, z]))
