class_name GiantCage
extends RefCounted
## 거인이 제 부인을 가두어 둔 새장 ((다음 버전), the owner's: "부인을 약 보관소에 가두어논 것이었음"): a bird cage of brass, as big as he is, on the
## floor of his storage under its first lamp (GiantVault), locked with a padlock a man could hide behind. He keeps her like a bird: a perch
## hangs in it, a glass of water is clipped to its bars. What she lives with she has made out of his small things: a
## matchbox is her bed and its sleeve her bookcase, a desk of three sticks lies across two reels of thread, she sits on a thimble, and one of his
## birthday candles is her light, which draws the shadows of the bars over the floor all round.
## Drawn by the storage's own shader (HALL, that has the candle and the bars' shadows too). Its own measure: x and z from its middle,
## y from the floor; it is entered from -z (the way you come into the storage), so right in the picture is -x.

const AT := Vector3(0.0, 0.0, 24.0)    # its middle, in the storage
const R := 4.6; const FLOOR := 0.24    # its bars' ring, what she walks on
const EAVE := 8.6; const CROWN := 13.0 # the bars go straight up to here; where they all meet
const BARS := 100; const THICK := 0.036
const DOOR := [6, 16]                  # between which of its bars its door is (counted from the front toward -x)
const DOOR_H := 5.6
const DESK := Vector3(-2.95, FLOOR, 0.45); const DESK_H := 0.76
const STOOL := Vector3(-2.28, FLOOR, 0.50); const SEAT := 0.47
const FLAME := Vector3(-3.02, FLOOR + DESK_H + 0.63, -0.42)   # the candle's, on her desk
const LOCK := Vector3(0.0, 1.45, 0.0)  # how high the padlock's foot hangs (the rest by DOOR)

const WOOD := GiantVault.WOOD; const BRASS := GiantVault.BRASS; const LIT := GiantVault.LIT
static func _c(c: String, k: float) -> Color: var q := Color(c); return Color(q.r, q.g, q.b, k)
static func _p(a: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for q: Array in a: o.push_back(Vector2(q[0], q[1]))
	return o
## a place on the ring of bars (which one: a whole number is a bar's middle)
static func on(i: float, r := R, y := 0.0) -> Vector3: var a := TAU * i / BARS; return Vector3(-sin(a) * r, y, -cos(a) * r)
## which way is out there, and along the ring (to the right as seen from outside)
static func frame_at(i: float) -> Basis: var a := TAU * i / BARS; var out_ := Vector3(-sin(a), 0, -cos(a)); return Basis(Vector3.UP.cross(out_), Vector3.UP, out_)
## the line of a bar in the plane of up and out: straight, then over in a quarter of an ellipse
static func dome(u: float) -> Vector2: var a := u * PI * 0.5; return Vector2(cos(a) * R, EAVE + sin(a) * (CROWN - EAVE))

## all of it that is brass: the tray, the bars, the rings about them, the crown and what it would hang by, the door and its lock
static func brass(phone := false) -> ArrayMesh:
	var k := RoomKit.new(); var b := _c("d9a441", BRASS); var n := 5 if phone else 7; var dn := 5 if phone else 9
	for i in BARS:
		var path := PackedVector3Array(); var ends := 0.60 if i % 2 == 1 else (0.86 if i % 4 == 2 else 0.955); path.push_back(on(i, R, FLOOR)); path.push_back(on(i, R, EAVE - 0.02))
		for j in range(1, dn + 1): var q := dome(ends * j / dn); path.push_back(on(i, q.x, q.y))
		k.tube(path, THICK, b, n, false, frame_at(i).z)
	for q: Array in [[R, 0.62, 0.075], [R, 3.1, 0.06], [R, 5.75, 0.06], [R, 7.55, 0.075], [R, EAVE, 0.085], [dome(0.60).x, dome(0.60).y, 0.07], [dome(0.86).x, dome(0.86).y, 0.06]]: _hoop(k, q[0], q[1], q[2], b, phone)
	for i in 25:   # (scrolls of wire between the two upper rings)
		for s: float in [-1.0, 1.0]: _scroll(k, i * 4.0 + 2.0, s, b, 4 if phone else 5)
	k.lathe(Vector3.ZERO, _p([[0.02, CROWN - 0.55], [0.55, CROWN - 0.50], [0.78, CROWN - 0.28], [0.72, CROWN - 0.05], [0.40, CROWN + 0.10], [0.24, CROWN + 0.34], [0.36, CROWN + 0.52], [0.30, CROWN + 0.74], [0.12, CROWN + 0.86], [0.02, CROWN + 0.88]]), b, 14 if phone else 24)
	var ring := PackedVector3Array(); for i in 29: var a := TAU * i / 28.0; ring.push_back(Vector3(sin(a) * 0.62, CROWN + 1.44 - cos(a) * 0.62, 0))
	k.tube(ring, 0.085, b, 8, false, Vector3.BACK)
	k.lathe(Vector3.ZERO, _p([[R - 0.24, FLOOR], [R - 0.20, FLOOR + 0.05], [R + 0.13, FLOOR + 0.05], [R + 0.22, FLOOR + 0.02], [R + 0.30, FLOOR - 0.09], [R + 0.27, 0.05], [R + 0.36, 0.0]]), b, 48 if phone else 96)
	# the door: a frame before the bars, arched at its top, on two hinges; the hasp on its other side
	var w := 0.085; var o0 := R + 0.10; var fr := PackedVector3Array([on(DOOR[0], o0, FLOOR + 0.16), on(DOOR[0], o0, DOOR_H - 0.9)])
	for j in range(1, 12): var u := j / 12.0; fr.push_back(on(lerpf(DOOR[0], DOOR[1], 0.5 - 0.5 * cos(u * PI)), o0, DOOR_H - 0.9 + 0.9 * sin(u * PI)))
	fr.push_back(on(DOOR[1], o0, DOOR_H - 0.9)); fr.push_back(on(DOOR[1], o0, FLOOR + 0.16)); k.tube(fr, w, b, 9, true, frame_at((DOOR[0] + DOOR[1]) * 0.5).z)
	for y: float in [FLOOR + 0.16, 2.7]:
		var row := PackedVector3Array(); for j in 9: row.push_back(on(lerpf(DOOR[0], DOOR[1], j / 8.0), o0, y))
		k.tube(row, w * 0.86, b, 8)
	for y: float in [1.15, 4.05]:
		k.set_xf(Transform3D(frame_at(DOOR[1] + 0.35), on(DOOR[1] + 0.35, o0 + 0.03, y))); k.cyl(Vector3(0, -0.36, 0.05), 0.12, 0.12, 0.72, b, 12, true, true); k.ball(Vector3(0, 0.40, 0.05), Vector3(0.10, 0.10, 0.10), b, 10, 6); k.ball(Vector3(0, -0.40, 0.05), Vector3(0.10, 0.10, 0.10), b, 10, 6); k.box(Vector3(-0.62, -0.20, -0.06), Vector3(0.62, 0.20, 0.05), b, 0, 0.04)
	_lock(k, b); k.set_xf(Transform3D.IDENTITY)
	# the perch in it
	for s: float in [-1.0, 1.0]: k.tube(PackedVector3Array([Vector3(s * 0.55, dome(0.80).y, 0.9), Vector3(s * 1.05, 6.75, 0.9)]), 0.035, b, 6, false, Vector3.BACK); k.ball(Vector3(s * 1.32, 6.72, 0.9), Vector3(0.17, 0.17, 0.17), b, 12, 8)
	# what the glass of water is held by, and its little trough inside the bars
	var g := frame_at(88.5); k.set_xf(Transform3D(g, on(88.5, R, 0.0)))
	for y: float in [2.35, 3.75]: k.tube(PackedVector3Array(GiantVault._ring(Vector3(0, y, 0.52), 0.40, false)), 0.035, b, 5); k.tube(PackedVector3Array([Vector3(0, y, 0.12), Vector3(0, y, 0.02)]), 0.04, b, 5)
	k.lathe(Vector3(0, 1.72, 0.52), _p([[0.02, -0.10], [0.30, -0.06], [0.43, 0.10], [0.45, 0.42], [0.40, 0.46]]), b, 20); k.box(Vector3(-0.30, 1.62, -0.62), Vector3(0.30, 1.74, 0.30), b, 2, 0.04)
	for q: Array in [[-0.33, -0.27, -0.66, 0.34], [0.27, 0.33, -0.66, 0.34]]: k.box(Vector3(q[0], 1.62, q[2]), Vector3(q[1], 2.0, q[3]), b, 2, 0.02)
	k.box(Vector3(-0.33, 1.62, -0.70), Vector3(0.33, 2.0, -0.64), b, 0, 0.02); return k.mesh()
static func _hoop(k: RoomKit, r: float, y: float, t: float, b: Color, phone: bool) -> void:
	var m := 48 if phone else 80; var path := PackedVector3Array()
	for i in m + 1: path.push_back(on(i * float(BARS) / m, r, y))
	k.tube(path, t, b, 6 if phone else 8)
static func _scroll(k: RoomKit, i: float, s: float, b: Color, n: int) -> void:
	var path := PackedVector3Array()
	for j in 19:   # (up from the lower ring, over and in upon itself)
		var u := j / 18.0; var a := -PI * 0.5 + u * PI * 2.35; var r := 0.245 * (1.0 - 0.66 * u); path.push_back(on(i - s * (0.05 + (0.245 + cos(a) * r) / (TAU * R / BARS)), R + 0.02, 8.02 + 0.13 + sin(a) * r + (1.0 - u) * -0.10))
	k.tube(path, 0.026, b, n)
## the lock, and what it hangs in: bigger than whoever comes for her
static func _lock(k: RoomKit, b: Color) -> void:
	var i := float(DOOR[0]) - 0.9; var X := Transform3D(frame_at(i), on(i, R + 0.12, 0.0)); k.set_xf(X); var y := LOCK.y; var dk := _c("2a1c10", WOOD); var st := _c("b9b4a8", BRASS)
	k.box(Vector3(-0.58, y + 2.38, -0.05), Vector3(0.30, y + 2.86, 0.06), b, 0, 0.05); k.tube(PackedVector3Array([Vector3(-0.17, y + 2.62, 0.05), Vector3(-0.17, y + 2.62, 0.34), Vector3(0.17, y + 2.62, 0.34), Vector3(0.17, y + 2.62, 0.05)]), 0.07, b, 8)   # (the hasp over the door's own bar, and the eye it goes on)
	var sh := PackedVector3Array(); for j in 17: var a := PI * j / 16.0; sh.push_back(Vector3(cos(a) * 0.40, y + 1.98 + sin(a) * 0.52, 0.34))
	sh.insert(0, Vector3(0.40, y + 1.30, 0.34)); sh.push_back(Vector3(-0.40, y + 1.30, 0.34)); k.tube(sh, 0.105, st, 12, false, Vector3.BACK)
	# its body: a shield of brass, its edges rounded; a plate on it with the keyhole
	var pts := PackedVector2Array(); for j in 41: var a := -TAU * j / 40.0 - PI * 0.5; var ca := cos(a); var sa := sin(a); var e := 0.52 if sa < 0.0 else 0.30; pts.push_back(Vector2(signf(ca) * pow(absf(ca), 0.62 if sa < 0.0 else 0.36) * 0.76, signf(sa) * pow(absf(sa), e + 0.12) * 0.74))
	var rows := []
	for q: Array in [[0.02, 0.10], [0.06, 0.045], [0.13, 0.012], [0.20, 0.0], [0.42, 0.0], [0.49, 0.012], [0.555, 0.045], [0.60, 0.10], [0.625, 0.17]]:
		var row := PackedVector3Array(); for j in pts.size(): var u := pts[j] * (1.0 - float(q[1])); row.push_back(Vector3(u.x, y + 0.74 + u.y, 0.04 + float(q[0])))
		rows.push_back(row)
	k.grid(rows, b); var face: PackedVector3Array = rows[-1]; var mid := Vector3(0, y + 0.74, 0.69)
	for j in face.size() - 1: k.tri(mid, face[j], face[j + 1], Vector3(0, 0, 1), b, Vector2(0, 0), Vector2(face[j].x, face[j].y), Vector2(face[j + 1].x, face[j + 1].y))
	k.set_xf(X * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, y + 0.76, 0.0))); k.lathe(Vector3(0, 0.62, 0), _p([[0.36, 0.0], [0.36, 0.07], [0.30, 0.09], [0.02, 0.09]]), b, 28); k.set_xf(X)
	k.set_xf(X * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, y + 0.84, 0.0))); k.disc(Vector3(0, 0.725, 0), 0.105, dk, 16); k.set_xf(X); k.quad(Vector3(-0.045, y + 0.84, 0.725), Vector3(0.045, y + 0.84, 0.725), Vector3(0.085, y + 0.55, 0.725), Vector3(-0.085, y + 0.55, 0.725), Vector3.BACK, dk)
	for q: Array in [[-0.50, 1.20], [0.50, 1.20], [-0.46, 0.32], [0.46, 0.32]]: k.ball(Vector3(q[0], y + float(q[1]), 0.665), Vector3(0.055, 0.055, 0.040), b, 12, 6)

## the tray's floor: all there was in it the day he put her there
static func ground() -> ArrayMesh: var k := RoomKit.new(); k.disc(Vector3(0, FLOOR, 0), R - 0.1, _c("a98f6a", WOOD), 64); return k.mesh()
## its key: out of the lock toward whoever turns it (+z), its bit in there at z 0
static func key() -> ArrayMesh:
	var k := RoomKit.new(); var b := _c("d9a441", BRASS); k.tube(PackedVector3Array([Vector3(0, 0, -0.42), Vector3(0, 0, 0.92)]), 0.062, b, 10, true, Vector3.UP)
	for z: float in [0.10, 0.82]: k.tube(PackedVector3Array([Vector3(0, 0, z - 0.035), Vector3(0, 0, z + 0.035)]), 0.095, b, 12, true, Vector3.UP)
	var ring := PackedVector3Array(); for i in 25: var a := TAU * i / 24.0; ring.push_back(Vector3(sin(a) * 0.30, 0, 1.24 - cos(a) * 0.34))
	k.tube(ring, 0.066, b, 8, false, Vector3.UP); k.box(Vector3(-0.026, -0.27, -0.40), Vector3(0.026, 0.0, -0.18), b, 2, 0.01); k.box(Vector3(-0.026, -0.22, -0.32), Vector3(0.026, 0.0, -0.10), b, 2, 0.01); return k.mesh()
## what she lives with
static func home(_phone := false) -> ArrayMesh:
	var k := RoomKit.new(); var pine := _c("c79a64", WOOD); var card := _c("e2d3b4", WOOD); var F := FLOOR; var b := _c("d9a441", BRASS); var v := func(a: Array) -> PackedVector2Array: return _p(a)
	for q: Array in [[2.35, "7a2f2a"], [2.12, "e2d3b4"], [2.02, "2f6464"], [1.42, "e2d3b4"], [1.34, "c98a2e"], [0.78, "2f6464"], [0.34, "e2d3b4"]]: k.cyl(Vector3(0.1, F, -1.1), float(q[0]), float(q[0]) - 0.02, 0.022 + (2.4 - float(q[0])) * 0.004, _c(q[1], WOOD), 40)   # (a rug she has plaited)
	# her desk: three sticks across two reels of thread, a candle, an open book, a pen in its ink
	for q: Array in [[-0.78, "1f7a78"], [0.80, "a5302e"]]:
		var o := DESK + Vector3(0, 0, q[0]); k.lathe(o, v.call([[0.32, 0.0], [0.33, 0.03], [0.33, 0.085], [0.31, 0.10], [0.20, 0.11]]), pine, 24); k.lathe(o, v.call([[0.20, DESK_H - 0.16], [0.31, DESK_H - 0.15], [0.33, DESK_H - 0.135], [0.33, DESK_H - 0.08], [0.32, DESK_H - 0.05], [0.02, DESK_H - 0.05]]), pine, 24)
		var th := PackedVector2Array(); for j in 27: th.push_back(Vector2(0.272 + (0.012 if j % 2 == 0 else 0.0), 0.105 + (DESK_H - 0.265) * j / 26.0))
		k.lathe(o, th, _c(q[1], WOOD), 24)
	for j in 3: k.box(DESK + Vector3(-0.42 + j * 0.285, DESK_H - 0.05, -1.32 + 0.05 * (j % 2)), DESK + Vector3(-0.42 + j * 0.285 + 0.272, DESK_H, 1.36 - 0.04 * (j % 2)), pine, 2, 0.018, Vector2(j * 2.1, 0))
	var top := F + DESK_H; k.lathe(Vector3(FLAME.x, top, FLAME.z), v.call([[0.16, 0.0], [0.165, 0.02], [0.06, 0.045], [0.05, 0.10], [0.085, 0.13], [0.085, 0.16], [0.07, 0.165]]), b, 20); k.lathe(Vector3(FLAME.x, top + 0.10, FLAME.z), v.call([[0.064, 0.0], [0.064, 0.34], [0.052, 0.375], [0.030, 0.365], [0.01, 0.36]]), _c("f0e2c0", WOOD), 14)
	for j in 24: var a := j * 0.62; k.ball(Vector3(FLAME.x + cos(a) * 0.063, top + 0.13 + j * 0.0125, FLAME.z + sin(a) * 0.063), Vector3(0.016, 0.014, 0.016), _c("c2403a", WOOD), 5, 4)   # (the red that goes round it)
	k.lathe(Vector3(FLAME.x, top + 0.46, FLAME.z), v.call([[0.006, 0.0], [0.006, 0.05]]), _c("20160e", WOOD), 5); k.lathe(Vector3(FLAME.x, FLAME.y - 0.075, FLAME.z), v.call([[0.004, 0.0], [0.030, 0.035], [0.034, 0.065], [0.022, 0.115], [0.003, 0.175]]), _c("ffcf73", LIT), 12)
	for s: float in [-1.0, 1.0]:   # (the open book: two leaves, their writing)
		var x := DESK.x + 0.10; var z := DESK.z + 0.02 + s * 0.145; k.set_xf(Transform3D(Basis(Vector3.RIGHT, s * 0.10), Vector3(x, top + 0.022, z))); k.box(Vector3(-0.21, -0.018, -0.14), Vector3(0.21, 0.014, 0.14), _c("f1e8d2", WOOD), 0, 0.006)
		for j in 8: k.box(Vector3(-0.17 + j * 0.044, 0.0145, -0.10), Vector3(-0.158 + j * 0.044, 0.0155, 0.10 - 0.05 * float(j % 3 == 2)), _c("6a5a4c", WOOD), 2, 0.0, Vector2.ZERO, 8)
	k.set_xf(Transform3D.IDENTITY); k.box(Vector3(DESK.x - 0.13, top, DESK.z - 0.31), Vector3(DESK.x + 0.33, top + 0.012, DESK.z + 0.35), _c("5a2a22", WOOD), 0, 0.004)
	k.lathe(Vector3(DESK.x - 0.17, top, DESK.z + 0.48), v.call([[0.055, 0.0], [0.06, 0.05], [0.03, 0.075], [0.035, 0.09], [0.01, 0.09]]), _c("27384a", WOOD), 14); k.tube(PackedVector3Array([Vector3(DESK.x - 0.17, top + 0.06, DESK.z + 0.48), Vector3(DESK.x - 0.12, top + 0.26, DESK.z + 0.53), Vector3(DESK.x - 0.05, top + 0.40, DESK.z + 0.58)]), PackedFloat32Array([0.004, 0.006, 0.026]), _c("f3efe4", WOOD), 5)
	_books(k, Vector3(DESK.x - 0.05, top, DESK.z + 1.02), [["7a2f2a", 0.34, 0.26, 0.055, 0.1], ["2f4a6b", 0.32, 0.24, 0.045, -0.2], ["c98a2e", 0.27, 0.20, 0.035, 0.3]])
	# she sits on one of his thimbles
	k.lathe(STOOL, v.call([[0.262, 0.0], [0.268, 0.02], [0.262, 0.045], [0.245, 0.05], [0.215, SEAT - 0.05], [0.195, SEAT - 0.015], [0.165, SEAT], [0.02, SEAT]]), _c("c9c6bd", BRASS), 28)
	for r in 6:
		for j in 18: var a := TAU * (j + 0.5 * (r % 2)) / 18.0; var y := 0.10 + r * 0.055; var rr := lerpf(0.243, 0.215, y / (SEAT - 0.05)); k.ball(STOOL + Vector3(cos(a) * rr, y, sin(a) * rr), Vector3(0.014, 0.014, 0.014), _c("6d6a62", BRASS), 5, 3)
	# her bed is a matchbox; its sleeve stands behind it for a bookcase, the strip to strike them on down its side
	k.set_xf(Transform3D(Basis(Vector3.UP, -0.72), Vector3(2.15, F, 1.75))); var L := 1.24; var W := 0.60; var h := 0.40; var t := 0.035
	k.box(Vector3(-L, 0, -W), Vector3(L, 0.05, W), card, 0, 0.0); for s: float in [-1.0, 1.0]: k.box(Vector3(-L, 0.0, s * W - t), Vector3(L, h, s * W + t), card, 0, 0.012); k.box(Vector3(s * L - t, 0.0, -W), Vector3(s * L + t, h + 0.0, W), card, 1, 0.012)
	k.cushion(Vector3(-L + 0.05, 0.12, -W + 0.05), Vector3(L - 0.05, 0.50, W - 0.05), _c("efe6d2", WOOD), 0.18, 0.45, 0.10, 8); k.cushion(Vector3(L - 0.62, 0.44, -W + 0.12), Vector3(L - 0.12, 0.66, W - 0.12), _c("f4eee0", WOOD), 0.4, 0.6, 0.3, 7)
	var cols := ["2f6464", "c98a2e", "7a2f2a", "e2d3b4", "42566e", "a55a3a"]
	for i in 5:
		for j in 4: k.box(Vector3(-L + 0.04 + i * 0.36, 0.475 + 0.012 * float((i + j) % 2), -W - 0.02 + j * 0.31), Vector3(-L + 0.04 + (i + 1) * 0.36, 0.515 + 0.012 * float((i + j) % 2), -W - 0.02 + (j + 1) * 0.31), _c(cols[(i * 5 + j * 2) % 6], WOOD), 0, 0.02)   # (a quilt of scraps)
	k.set_xf(Transform3D(Basis(Vector3.UP, 0.10), Vector3(0.15, F, 3.55))); var H := 2.55; var w2 := 0.66; var d := 0.24
	for s: float in [-1.0, 1.0]: k.box(Vector3(s * w2 - 0.03, 0, -d), Vector3(s * w2 + 0.03, H, d), _c("5b3a2c", WOOD) if s > 0.0 else card, 1, 0.0)
	k.box(Vector3(-w2, 0, d - 0.04), Vector3(w2, H, d), card, 1, 0.0); var bk := ["7a2f2a", "2f4a6b", "4a5a34", "6b4a2a", "553a5c", "1f6a68", "b9862f", "8c4030", "39424f"]; var r := RandomNumberGenerator.new(); r.seed = 9
	for q in 5:
		var y := 0.06 + q * 0.50; k.box(Vector3(-w2, y - 0.05, -d), Vector3(w2, y, d), pine, 0, 0.0); var x := -w2 + 0.05
		while x < w2 - 0.12 - 0.25 * float(q % 2):
			var bw := r.randf_range(0.035, 0.085); var bh := r.randf_range(0.27, 0.40); var bd := r.randf_range(0.02, 0.10); k.box(Vector3(x, y, -d + bd), Vector3(x + bw - 0.004, y + bh, d - 0.05), _c(bk[r.randi() % 9], WOOD), 1, 0.008); x += bw
			if r.randf() < 0.3: k.box(Vector3(x - bw, y + bh * 0.72, -d + bd - 0.003), Vector3(x - 0.004, y + bh * 0.80, -d + bd), b, 0, 0.0)
	k.set_xf(Transform3D.IDENTITY); _books(k, Vector3(1.30, F, 3.35), [["4a5a34", 0.40, 0.30, 0.08, 0.3], ["7a2f2a", 0.38, 0.29, 0.06, 0.1], ["553a5c", 0.36, 0.27, 0.07, -0.25], ["1f6a68", 0.33, 0.25, 0.05, 0.5]])
	k.box(Vector3(-1.28, 6.62, 0.80), Vector3(1.28, 6.82, 1.0), pine, 0, 0.07)   # (the perch itself)
	# a sprig of green in one of his bottle tops, by the bars
	k.lathe(Vector3(-1.05, F, 3.75), v.call([[0.30, 0.0], [0.34, 0.05], [0.36, 0.30], [0.33, 0.30], [0.31, 0.24], [0.02, 0.24]]), _c("8c2f2b", BRASS), 21, false)
	for i in 13:
		var a := i * 2.4; var hh := 0.55 + 0.42 * fposmod(i * 0.618, 1.0); var tip := Vector3(-1.05 + cos(a) * hh * 0.42, F + 0.24 + hh, 3.75 + sin(a) * hh * 0.30); var ro := Vector3(-1.05 + cos(a) * 0.05, F + 0.22, 3.75 + sin(a) * 0.05); k.tube(PackedVector3Array([ro, ro.lerp(tip, 0.5) + Vector3(0, 0.12, 0), tip]), 0.011, _c("4a6b35", WOOD), 4)
		for j in 3: var e := TAU * j / 3.0 + a; k.ball(tip + Vector3(cos(e) * 0.055, 0.0, sin(e) * 0.055), Vector3(0.062, 0.014, 0.062), _c("5f8a3f" if (i + j) % 3 else "7aa04c", WOOD), 7, 4)
	return k.mesh()
static func _books(k: RoomKit, at: Vector3, B: Array) -> void:
	var y := 0.0
	for q: Array in B: k.set_xf(Transform3D(Basis(Vector3.UP, q[4]), at + Vector3(0, y, 0))); var h: float = q[3]; k.box(Vector3(-q[1] * 0.5, 0, -q[2] * 0.5), Vector3(q[1] * 0.5, h, q[2] * 0.5), _c(q[0], WOOD), 0, 0.006); k.box(Vector3(-q[1] * 0.5 + 0.01, 0.007, -q[2] * 0.5 - 0.001), Vector3(q[1] * 0.5 + 0.002, h - 0.007, q[2] * 0.5 - 0.02), _c("eee3ca", WOOD), 0, 0.0); y += h
	k.set_xf(Transform3D.IDENTITY)
## the glass her water is in
static func glass() -> ArrayMesh:
	var k := RoomKit.new(); k.set_xf(Transform3D(frame_at(88.5), on(88.5, R, 0.0))); k.lathe(Vector3(0, 1.80, 0.52), _p([[0.26, 0.0], [0.34, 0.12], [0.36, 0.30], [0.36, 2.55], [0.33, 2.78], [0.20, 2.94], [0.01, 2.99]]), Color(1, 1, 1, 1), 24); return k.mesh()

var vault: GiantVault; var nodes: Array[Node3D] = []; var turner: MeshInstance3D; var halo: MeshInstance3D; var clock := 0.0
## put into the storage (behind a phone's small screen: less of it round)
func make(v: GiantVault, phone := false) -> void:
	vault = v; var hall: ShaderMaterial = v.mats[0]
	for q: Array in [["Cage", brass(phone), hall], ["CageHome", home(phone), hall], ["CageGlass", glass(), PotionArt.glass_mat()], ["CageFloor", ground(), hall]]:
		var mi := v._put(q[0], q[1], q[2]); mi.position = AT; nodes.push_back(mi)
	nodes[2].layers = 1 << (Gfx.MAIN_ONLY - 1); var qm := QuadMesh.new(); qm.size = Vector2(2, 2); var hm := v._mat("halo", GiantVault.HALO); hm.set_shader_parameter("tint", Vector3(0.52, 0.27, 0.09)); hm.render_priority = 7
	halo = v._put("CageHalo", qm, hm); halo.position = AT + FLAME; halo.scale = Vector3.ONE * 1.5; halo.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2)); halo.layers = 1 << (Gfx.MAIN_ONLY - 1); nodes.push_back(halo)
	turner = v._put("CageKey", key(), hall); turner.visible = false; hall.set_shader_parameter("cage", Vector4(AT.x, AT.z, R, BARS)); frame(0.0)
func show(on_: bool) -> void:
	for n in nodes: n.visible = on_
	turner.visible = false
	if not on_: vault.mats[0].set_shader_parameter("candle", Vector4.ZERO)
## as it was the day he locked her into it: nothing of hers in it yet, and the key in its lock (turned so far; pull: drawn out)
func bare(turn := 0.0, pull := 0.0) -> void:
	for i in [1, 2, 4]: nodes[i].visible = false
	nodes[0].visible = true; nodes[3].visible = true; turner.visible = true; vault.mats[0].set_shader_parameter("candle", Vector4.ZERO); turner.transform = keyhole(pull) * Transform3D(Basis(Vector3.BACK, -turn), Vector3.ZERO)
## where the key is, in the storage: its shaft out of the lock (+z), its bow's flat side up
static func keyhole(pull := 0.0) -> Transform3D: var i := float(DOOR[0]) - 0.9; var X := Transform3D(frame_at(i), AT + on(i, R + 0.12, 0.0)); return X * Transform3D(Basis(), Vector3(0, LOCK.y + 0.82, 0.62 + pull))
## its candle burns: never quite still
func frame(dt: float) -> void:
	clock += dt
	if nodes.is_empty() or not nodes[1].visible: return
	var f := flicker(clock); var w := AT + FLAME + Vector3(sin(clock * 2.3) * 0.006, 0, sin(clock * 1.7 + 1.0) * 0.006); vault.mats[0].set_shader_parameter("candle", Vector4(w.x, w.y, w.z, 3.0 * f)); halo.scale = Vector3.ONE * (1.4 + 0.12 * f)
static func flicker(c: float) -> float: return 1.0 + 0.055 * sin(c * 9.1) * sin(c * 3.7) + 0.035 * sin(c * 17.3 + 1.0)
