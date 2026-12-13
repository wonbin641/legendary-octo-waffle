class_name ShotgunArt
extends RefCounted
## The shotgun (S-12) as the reference pictures show it: a pump gun with a hooded front sight near its muzzle, the
## magazine tube under the barrel with its knurled cap, the barrel clamp and the sling band, the wide ribbed pump with its
## action bars, the receiver with its rail and the ghost-ring rear sight, the trigger guard, a ribbed pistol grip and the
## telescoping stock (its adapter, the tube, the cheek piece with its latch, the butt and its pad).
## Measured from the side view (2000 x 1116: the muzzle's tip at x 93, the butt at x 1915, the bore at y 449.5), at the
## length the game's shotgun has always had (the muzzle at -0.62 m, the butt at +0.40 m).
## Drawn in M4Art's make: its shader and materials (what each surface is made of, the customisation's paint on the
## receiver and, darker, on the furniture), its shapes, and its optics, grips and laser (set where this gun carries them).

const S := 1.02 / 1822.0
const BORE := 0.012
## the side view's pixels as the gun's own metres: x along the gun (z, + back toward you), y up
static func zp(px: float) -> float: return (px - 93.0) * S - 0.62
static func yp(py: float) -> float: return (449.5 - py) * S + BORE

const MAG_Y := (449.5 - 510.5) * S + BORE   # the magazine tube's middle (y 510.5 in the picture)
const MAG_R := 0.0129
const RECV_TOP := (449.5 - 412.0) * S + BORE   # the receiver's top (y 412)
const RAIL_TOP := (449.5 - 401.0) * S + BORE   # its rail's teeth (y 401)
const RECV_W := 0.021   # the receiver's half width (from the top view)
const SIGHT_Z := ((1004.0 + 1205.0) * 0.5 - 93.0) * S - 0.62   # an optic's middle: the middle of the rail
const UNDER_Z := -0.34   # where the grips and the laser go under the pump (ahead of your hand)
const PUMP_Y := (449.5 - 556.0) * S + BORE   # the pump's underside
const UNDER_TEETH := PUMP_Y - 0.0013 - 0.0058   # the short rail under the pump: its teeth
const PUMP_STROKE := 0.07   # how far the pump goes back after a shot
const C_BRASS := Color("b8803e")

## an outline side-on, as the side view's pixels [x, y], made a slab t thick across the gun at x
static func side_px(k: ArtKit, pts: Array, t: float, bevel := 0.002, steps := 2, x := 0.0) -> void:
	var zy: Array = []
	for q: Array in pts: zy.push_back(Vector2(zp(float(q[0])), yp(float(q[1]))))
	RaceArt.side(k, zy, t, bevel, steps, x)
## a round thing along the bore (or along y), its outline [radius, metres forward of z_back] from back to front
static func bore(k: ArtKit, z_back: float, prof: Array, n := 24, y := BORE, x := 0.0, a0 := 0.0, a1 := TAU, caps := true) -> void:
	M4Art.bore(k, z_back, prof, n, y, x, a0, a1, caps)

## each piece of the body: [name, role, maker]. role: "" always shown; "iron" only with the iron sights (the front sight's
## hood and post standing, the ghost ring up); "optic" only with an optic on (the front sight and the ghost ring folded
## down, out of the sight's way); "pump" always shown, and it slides with the pump's stroke
static func pieces() -> Array:
	return [["barrel", "", _barrel], ["fsight", "iron", _fsight], ["fsight_fold", "optic", _fsight_fold], ["mag", "", _mag], ["pump", "pump", _pump],
		["receiver", "", _receiver], ["rail", "", _rail], ["ghost", "iron", _ghost], ["ghost_down", "optic", _ghost_down], ["guard", "", _guard],
		["grip", "", _grip], ["stock", "", _stock]]

static func _barrel(k: ArtKit) -> void:   # tapering a little from the receiver to the muzzle, its crown rounded, the bore dark
	k.paint(M4Art.C_STEEL, 0.42, 0.4, M4Art.STEEL)
	var zb := zp(1012.0); var zf := zp(93.0); var L := zb - zf
	bore(k, zb, [[0.0137, 0.0], [0.0137, zb - zp(992.0)], [0.0129, zb - zp(975.0)], [0.0122, zb - zp(560.0)], [0.012, zb - zp(100.0)], [0.0113, L - 0.0006],
		[0.0076, L]], 30, BORE, 0.0, 0.0, TAU, false)
	k.paint(M4Art.C_DARK, 0.1, 0.9, M4Art.PLAIN); bore(k, zf + 0.0035, [[0.0076, 0.0], [0.0076, 0.0033]], 20)   # the bore, just inside

## the front sight's foot on the barrel and its band round it, the clamp's screw on the left (as seen from above)
static func _fs_base(k: ArtKit) -> void:
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)
	k.rbox(Vector3(0.0175, yp(419.0) - yp(434.0), zp(204.0) - zp(124.0)), Vector3(0, (yp(419.0) + yp(434.0)) * 0.5, (zp(124.0) + zp(204.0)) * 0.5), 0.0012, 1)
	bore(k, zp(196.0), [[0.0128, 0.0], [0.0128, zp(196.0) - zp(132.0)]], 26, BORE, 0.0, 0.0, TAU, false)
	k.at(Vector3(-0.0129, BORE + 0.002, zp(176.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0026, 0.0026, 0.004, 10); k.pop()
## the front sight (as the picture's): two ears either side of the post, each open in the middle, the post's bright tip on
## the sight line
static func _fsight(k: ArtKit) -> void:
	_fs_base(k)
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)
	for sx: float in [-1.0, 1.0]:   # each ear: its front leg, its top, its raked back
		var x := sx * 0.0072
		side_px(k, [[121.0, 427.0], [127.0, 393.0], [134.0, 384.0], [140.0, 384.0], [138.0, 394.0], [132.0, 427.0]], 0.0024, 0.0007, 1, x)
		side_px(k, [[134.0, 384.0], [168.0, 382.0], [174.0, 386.0], [170.0, 396.0], [138.0, 396.0]], 0.0024, 0.0007, 1, x)
		side_px(k, [[168.0, 382.0], [175.0, 386.0], [208.0, 426.0], [198.0, 428.0], [166.0, 394.0]], 0.0024, 0.0007, 1, x)
	k.rbox(Vector3(0.003, yp(392.0) - yp(424.0), 0.003), Vector3(0, (yp(392.0) + yp(424.0)) * 0.5, zp(157.0)), 0.0006, 1)   # the post
	k.paint(Color("ff5a3a"), 0.0, 0.3, M4Art.PLAIN); k.ball(Vector3(0, yp(392.5), zp(157.0)), Vector3(0.0017, 0.0017, 0.0017), 8, 5)
## with an optic on, the front sight lies folded: its ears flat back along the barrel, the post's dot at their end
static func _fsight_fold(k: ArtKit) -> void:
	_fs_base(k)
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0026, 0.0042, zp(212.0) - zp(150.0)), Vector3(sx * 0.0072, yp(419.0) + 0.0021, (zp(150.0) + zp(212.0)) * 0.5), 0.0008, 1)
	k.paint(Color("ff5a3a"), 0.0, 0.3, M4Art.PLAIN); k.ball(Vector3(0, yp(419.0) + 0.0016, zp(206.0)), Vector3(0.0013, 0.0009, 0.0013), 8, 4)

static func _mag(k: ArtKit) -> void:   # the magazine tube under the barrel: its knurled cap, the barrel clamp, the sling band and its loop
	k.paint(M4Art.C_STEEL, 0.42, 0.42, M4Art.STEEL)
	var y := MAG_Y
	bore(k, zp(1004.0), [[MAG_R, 0.0], [MAG_R, zp(1004.0) - zp(150.0)]], 26, y, 0.0, 0.0, TAU, false)
	var zc := zp(152.0)   # the cap: its knurled ring, the step and the round nose
	bore(k, zc, [[0.0138, 0.0], [0.0138, zc - zp(126.0)], [0.0128, zc - zp(122.0)], [0.0068, zc - zp(121.0)], [0.0062, zc - zp(112.0)], [0.004, zc - zp(108.0)],
		[0.0, zc - zp(107.0)]], 26, y)
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)
	for i in 24:   # the knurling's grooves
		var a := TAU * i / 24.0
		k.rbox(Vector3(0.0012, 0.0012, zp(150.0) - zp(128.0)), Vector3(cos(a) * 0.0138, y + sin(a) * 0.0138, (zp(128.0) + zp(150.0)) * 0.5), 0.0003, 1)
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)
	var zk := zp(194.0); var lk := zk - zp(156.0)   # the barrel clamp: its band, the web up to the barrel, its half ring under the barrel
	bore(k, zk, [[0.0136, 0.0], [0.0143, 0.0015], [0.0143, lk - 0.0015], [0.0136, lk]], 26, y)
	k.rbox(Vector3(0.0105, BORE - y - 0.004, zp(190.0) - zp(160.0)), Vector3(0, (BORE + y) * 0.5, (zp(160.0) + zp(190.0)) * 0.5), 0.0015, 1)
	bore(k, zp(190.0), [[0.0127, 0.0], [0.0127, zp(190.0) - zp(160.0)]], 24, BORE, 0.0, PI * 1.05, TAU - PI * 0.05, false)
	k.at(Vector3(0.0143, (BORE + y) * 0.5, (zp(160.0) + zp(190.0)) * 0.5), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0028, 0.0028, 0.0036, 10); k.pop()   # its screw
	var zs := zp(494.0); var ls := zs - zp(452.0)   # the sling band ahead of the pump, and its loop
	bore(k, zs, [[0.0135, 0.0], [0.0143, 0.0012], [0.0143, ls - 0.0012], [0.0135, ls]], 26, y)
	var loop := PackedVector3Array()
	for q: Array in [[458.0, 532.0], [458.0, 553.0], [488.0, 553.0], [488.0, 532.0]]: loop.push_back(Vector3(-0.002, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(loop, ArtKit.circle(8, 0.0013), Vector2.ONE, Vector3.RIGHT)

## the pump (as the picture's): wide round the magazine tube, its middle ribbed round the sides and the bottom, its ends
## smooth; the action bars from its back on into the receiver. It slides back and home after each shot (GunModels.pump)
static func _pump(k: ArtKit) -> void:
	var hw := 0.032; var yt := yp(459.0); var yb := PUMP_Y
	k.paint(M4Art.C_POLY, 0.0, 0.72, M4Art.POLY, 2)
	side_px(k, [[494.0, 476.0], [500.0, 466.0], [514.0, 461.0], [572.0, 459.0], [830.0, 459.0], [840.0, 465.0], [841.0, 542.0], [830.0, 551.0], [790.0, 556.0],
		[572.0, 556.0], [514.0, 553.0], [500.0, 547.0], [494.0, 536.0]], hw * 2.0, 0.012, 3)
	for sx: float in [-1.0, 1.0]:   # the finger stop's curved ridge round its back, both sides
		var ridge := PackedVector3Array()
		for q: Array in [[770.0, 553.0], [774.0, 538.0], [783.0, 520.0], [797.0, 503.0], [809.0, 486.0], [815.0, 466.0]]: ridge.push_back(Vector3(sx * (hw - 0.0004), yp(float(q[1])), zp(float(q[0]))))
		k.sweep(ArtKit.spline(Array(ridge), 4), ArtKit.rrect(0.0042, 0.0026, 0.001, 2), Vector2.ONE, Vector3.RIGHT)
	# the ribs, sixteen, standing proud round its sides and its bottom
	k.paint(M4Art.C_POLY2, 0.0, 0.78, M4Art.POLY, 2)
	var R := 0.0128; var cx := hw - 0.012; var cyb := yb + 0.012; var cyt := yt - 0.006
	for i in 16:
		var z := zp(574.0 + i * 13.0)
		var rib := PackedVector3Array([Vector3(hw + 0.0008, cyt, z)])
		for j in 7:   # down the right side, round the bottom right corner, across, round the left, up the left side
			var a := -PI * 0.5 * j / 6.0
			rib.push_back(Vector3(cx + cos(a) * R, cyb + sin(a) * R, z))
		for j in 7:
			var a := -PI * 0.5 - PI * 0.5 * j / 6.0
			rib.push_back(Vector3(-cx + cos(a) * R, cyb + sin(a) * R, z))
		rib.push_back(Vector3(-hw - 0.0008, cyt, z))
		k.sweep(rib, ArtKit.rrect(0.0017, 0.0036, 0.0007, 2), Vector2.ONE, Vector3.BACK)
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)   # the action bars
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0026, 0.0058, zp(1060.0) - zp(836.0)), Vector3(sx * 0.0128, yp(483.0), (zp(836.0) + zp(1060.0)) * 0.5), 0.0006, 1)

static func _receiver(k: ArtKit) -> void:   # the receiver: its body rounded along the top, the collar the barrel goes into, pins, ports, the bolt's handle
	k.paint(M4Art.C_ALU, 0.19, 0.48, M4Art.ALU, 1)
	side_px(k, [[1000.0, 418.0], [1006.0, 412.0], [1300.0, 412.0], [1336.0, 420.0], [1374.0, 441.0], [1364.0, 524.0], [1004.0, 524.0], [1000.0, 518.0]], RECV_W * 2.0, 0.0055, 3)
	bore(k, zp(1036.0), [[0.0152, 0.0], [0.0158, 0.002], [0.0158, zp(1036.0) - zp(1004.0)]], 28, BORE, 0.0, 0.0, TAU, false)
	side_px(k, [[1004.0, 520.0], [1062.0, 520.0], [1060.0, 532.0], [1050.0, 536.0], [1012.0, 536.0], [1004.0, 530.0]], RECV_W * 2.0 - 0.003, 0.003, 2)
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU, 1)
	for sx: float in [-1.0, 1.0]:   # the line of its upper chamfer, the trigger group's two pins
		k.rbox(Vector3(0.0006, 0.0006, zp(1300.0) - zp(1012.0)), Vector3(sx * (RECV_W + 0.0001), yp(428.0), (zp(1012.0) + zp(1300.0)) * 0.5), 0.0002, 1)
		for pin: Array in [[1230.0, 507.0], [1340.0, 508.0]]:
			k.at(Vector3(sx * (RECV_W + 0.0002), yp(float(pin[1])), zp(float(pin[0]))), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0029, 0.0029, 0.0012, 14); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)   # the ejection port on the right, the loading port under it
	k.rbox(Vector3(0.001, yp(432.0) - yp(482.0), zp(1205.0) - zp(1070.0)), Vector3(RECV_W + 0.0002, (yp(432.0) + yp(482.0)) * 0.5, (zp(1070.0) + zp(1205.0)) * 0.5), 0.0006, 1)
	k.rbox(Vector3(0.024, 0.001, zp(1205.0) - zp(1040.0)), Vector3(0, yp(524.0) - 0.0003, (zp(1040.0) + zp(1205.0)) * 0.5), 0.0006, 1)
	k.paint(M4Art.C_STEEL, 0.42, 0.42, M4Art.STEEL)   # the bolt in the port, its handle out to the right
	k.rbox(Vector3(0.0012, yp(440.0) - yp(474.0), zp(1150.0) - zp(1080.0)), Vector3(RECV_W + 0.0004, (yp(440.0) + yp(474.0)) * 0.5, (zp(1080.0) + zp(1150.0)) * 0.5), 0.0004, 1)
	k.at(Vector3(RECV_W + 0.007, yp(457.0), zp(1115.0)), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0034, 0.0034, 0.014, 12); k.pop()
	k.ball(Vector3(RECV_W + 0.0145, yp(457.0), zp(1115.0)), Vector3(0.0048, 0.0048, 0.0048), 12, 8)

static func _rail(k: ArtKit) -> void:   # the rail along the receiver's top
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU, 1)
	k.at(Vector3(0, RECV_TOP, 0)); M4Art.rail(k, zp(1004.0), zp(1205.0), RAIL_TOP - 0.0042 - RECV_TOP); k.pop()

## the ghost-ring rear sight (as the picture's): its base behind the rail, two rounded ears, the brass ring between them
## on the sight line (GunModels.MUZZLE's 0.044), the windage drum on the left ear
static func _ghost_base(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU, 1)
	k.rbox(Vector3(0.024, yp(404.0) - RECV_TOP + 0.001, zp(1300.0) - zp(1206.0)), Vector3(0, (yp(404.0) + RECV_TOP - 0.001) * 0.5, (zp(1206.0) + zp(1300.0)) * 0.5), 0.0014, 2)
static func _ghost(k: ArtKit) -> void:
	_ghost_base(k)
	for sx: float in [-1.0, 1.0]:
		side_px(k, [[1244.0, 405.0], [1250.0, 386.0], [1260.0, 375.0], [1272.0, 371.0], [1286.0, 374.0], [1296.0, 384.0], [1301.0, 405.0]], 0.0028, 0.0009, 2, sx * 0.0086)
	var ry := 0.044; var rz := zp(1272.0)
	k.paint(M4Art.C_STEEL, 0.42, 0.45, M4Art.STEEL)
	k.rbox(Vector3(0.004, ry - yp(404.0) - 0.004, 0.004), Vector3(0, (ry - 0.004 + yp(404.0)) * 0.5, rz), 0.0008, 1)   # the ring's stem
	k.paint(C_BRASS, 0.85, 0.32, M4Art.PLAIN)
	k.at(Vector3(0, ry, rz), Vector3(PI / 2.0, 0, 0)); k.torus(0.0042, 0.0013, 20, 6); k.pop()
	k.paint(M4Art.C_STEEL, 0.42, 0.45, M4Art.STEEL)
	k.at(Vector3(-0.0102, yp(392.0), rz), Vector3(0, 0, PI / 2.0)); k.cyl(0.0052, 0.0052, 0.0016, 18); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN); k.rbox(Vector3(0.0006, 0.0012, 0.0066), Vector3(-0.0111, yp(392.0), rz), 0.0002, 1)
## with an optic on, the rear sight folds down: its ears flat on its base, the ring down between them
static func _ghost_down(k: ArtKit) -> void:
	_ghost_base(k)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0028, 0.0034, zp(1298.0) - zp(1246.0)), Vector3(sx * 0.0086, yp(404.0) + 0.0017, (zp(1246.0) + zp(1298.0)) * 0.5), 0.0009, 1)

static func _guard(k: ArtKit) -> void:   # the trigger guard bent round under the receiver, the trigger, the cross-bolt safety at its front
	k.paint(M4Art.C_POLY, 0.0, 0.7, M4Art.POLY, 2)
	var g := PackedVector3Array()
	for q: Array in [[1196.0, 522.0], [1198.0, 540.0], [1214.0, 566.0], [1246.0, 587.0], [1300.0, 592.0], [1330.0, 584.0], [1346.0, 563.0], [1350.0, 540.0], [1350.0, 522.0]]:
		g.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(g), 4), ArtKit.rrect(0.0062, 0.0125, 0.0022, 2), Vector2.ONE, Vector3.RIGHT)
	k.paint(M4Art.C_STEEL, 0.42, 0.42, M4Art.STEEL)
	var tr := PackedVector3Array()
	for q: Array in [[1334.0, 524.0], [1338.0, 548.0], [1334.0, 568.0], [1322.0, 584.0]]: tr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(tr), 4), ArtKit.rrect(0.0038, 0.0058, 0.0013, 2), Vector2.ONE, Vector3.RIGHT)
	k.at(Vector3(0, yp(545.0), zp(1222.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0034, 0.0034, 0.0172, 14); k.pop()

static func _grip(k: ArtKit) -> void:   # the pistol grip (as the picture's): raked back, its foot flared at the front, ribbed across its sides
	k.paint(M4Art.C_POLY, 0.0, 0.72, M4Art.POLY, 2)
	side_px(k, [[1350.0, 520.0], [1466.0, 520.0], [1466.0, 560.0], [1476.0, 612.0], [1486.0, 660.0], [1493.0, 700.0], [1488.0, 710.0], [1398.0, 738.0], [1382.0, 736.0],
		[1378.0, 722.0], [1374.0, 690.0], [1364.0, 645.0], [1356.0, 600.0], [1350.0, 560.0]], 0.0285, 0.0062, 3)
	k.paint(M4Art.C_POLY2, 0.0, 0.8, M4Art.POLY, 2)
	for i in 10:   # the ribs across its sides
		var py := 606.0 + i * 9.6
		var xf := 1356.0 + (py - 600.0) * 0.2 + 12.0; var xr := 1476.0 + (py - 612.0) * 0.193 - 12.0
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0016, 0.0026, zp(xr) - zp(xf)), Vector3(sx * 0.0143, yp(py), (zp(xf) + zp(xr)) * 0.5), 0.0007, 1)

const TUBE_A := Vector2(1455.0, 500.0)   # the stock's tube, from its adapter down to the butt (the picture's)
const TUBE_B := Vector2(1856.0, 610.0)
static func _stock(k: ArtKit) -> void:   # the telescoping stock: its adapter with the round boss over the grip, the tube, the cheek piece, the butt
	k.paint(M4Art.C_POLY, 0.0, 0.7, M4Art.POLY, 2)
	var ad := [[1360.0, 446.0], [1376.0, 442.0], [1418.0, 458.0], [1452.0, 478.0], [1480.0, 494.0], [1484.0, 526.0]]
	for i in range(1, 8):   # its underside round the boss (the circle at x 1433, y 547)
		var a := PI * 0.12 + PI * 0.76 * i / 8.0
		ad.push_back([1433.0 + cos(a) * 40.0, 547.0 + sin(a) * 36.0])
	ad.push_back([1366.0, 530.0])
	side_px(k, ad, RECV_W * 2.0 - 0.002, 0.007, 3)
	k.paint(M4Art.C_POLY2, 0.0, 0.74, M4Art.POLY, 2)
	for sx: float in [-1.0, 1.0]:   # the boss's raised rim
		k.at(Vector3(sx * (RECV_W - 0.0011), yp(547.0), zp(1433.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.torus(0.0192, 0.0011, 28, 5); k.pop()
	k.paint(M4Art.C_POLY, 0.0, 0.66, M4Art.POLY, 2)
	k.sweep(PackedVector3Array([Vector3(0, yp(TUBE_A.y), zp(TUBE_A.x)), Vector3(0, yp(TUBE_B.y), zp(TUBE_B.x))]), ArtKit.circle(20, 0.0098), Vector2.ONE, Vector3.RIGHT)
	k.paint(M4Art.C_POLY, 0.0, 0.7, M4Art.POLY, 2)   # the cheek piece over the tube, its front pointed
	side_px(k, [[1524.0, 459.0], [1532.0, 451.0], [1842.0, 480.0], [1860.0, 486.0], [1860.0, 598.0], [1836.0, 600.0], [1700.0, 574.0], [1624.0, 545.0]], 0.044, 0.0065, 3)
	side_px(k, [[1836.0, 486.0], [1864.0, 486.0], [1864.0, 714.0], [1846.0, 714.0], [1810.0, 650.0], [1818.0, 614.0], [1836.0, 602.0]], 0.04, 0.005, 2)   # the butt's frame
	k.paint(M4Art.C_DARK, 0.2, 0.75, M4Art.PLAIN)   # the latch's window, the frame's slot, the brace's opening (both sides)
	for sx: float in [-1.0, 1.0]:
		for w: Array in [[1625.0, 510.0, 1690.0, 555.0, 0.0221], [1836.0, 520.0, 1848.0, 582.0, 0.0201], [1814.0, 636.0, 1834.0, 682.0, 0.0201]]:
			var z0 := zp(float(w[0])); var z1 := zp(float(w[2])); var y0 := yp(float(w[3])); var y1 := yp(float(w[1]))
			k.toward(Vector3(sx * float(w[4]), (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(-sx, 0, 0), Vector3.UP); k.extrude(ArtKit.rrect(z1 - z0, y1 - y0, minf(0.003, (z1 - z0) * 0.3), 3), 0.0006, 0.0, 0); k.pop()
	k.paint(M4Art.C_POLY2, 0.0, 0.74, M4Art.POLY, 2)   # the latch's button in its window
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.002, yp(522.0) - yp(546.0), zp(1678.0) - zp(1638.0)), Vector3(sx * 0.0222, (yp(522.0) + yp(546.0)) * 0.5, (zp(1638.0) + zp(1678.0)) * 0.5), 0.0008, 1)
	k.paint(M4Art.C_RUBBER, 0.0, 0.92, M4Art.RUBBER)   # the butt pad
	side_px(k, [[1860.0, 486.0], [1904.0, 489.0], [1914.0, 500.0], [1914.0, 700.0], [1905.0, 715.0], [1860.0, 715.0]], 0.044, 0.006, 2)

# ---------------- its parts (the customisation's) ----------------
## the muzzle parts, in the barrel's place: each ends where the game puts its flash (GunModels.MOUNT_GEO's 0.10 for the can)
## the empty shell thrown out of the port as the pump comes back (GunModels.cases, 1.74.0), in its own frame: its brass head
## at the origin (its rim, the primer in its middle), its mouth toward -z: the red hull, its crimp opened by the shot
static func shell(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.85, 0.3, M4Art.PLAIN)
	M4Art.bore(k, 0.0, [[0.0, 0.0], [0.0109, 0.0], [0.0109, 0.0013], [0.0103, 0.0017], [0.0103, 0.013], [0.0098, 0.0136]], 18, 0.0)
	k.paint(Color("b5262b"), 0.0, 0.55, M4Art.PLAIN)
	M4Art.bore(k, -0.012, [[0.0101, 0.0], [0.0101, 0.054], [0.0106, 0.057], [0.0096, 0.0575]], 18, 0.0, 0.0, 0.0, TAU, false)
	k.paint(Color("8a6a2e"), 0.8, 0.4, M4Art.PLAIN); M4Art.bore(k, 0.0004, [[0.0, 0.0], [0.0032, 0.0]], 12, 0.0, 0.0, 0.0, TAU, false)

static func sup(k: ArtKit) -> void:   # the suppressor: a fat can ending at -0.72
	var zb := zp(93.0) + 0.006; var L := zb - (-0.72)
	bore(k, zb, [[0.0124, 0.0], [0.0172, 0.006], [0.0178, 0.012], [0.0178, L - 0.008], [0.0172, L - 0.003], [0.0128, L], [0.0062, L]], 32)
static func sup_rings(k: ArtKit) -> void:   # its knurled bands
	var zb := zp(93.0) + 0.006
	for d: float in [0.014, 0.02, 0.09, 0.096]: bore(k, zb - d, [[0.0181, 0.0], [0.0181, 0.003]], 32, BORE, 0.0, 0.0, TAU, false)
static func comp(k: ArtKit) -> void:   # the muzzle brake: ports cut in its sides, ending at -0.66
	var zb := zp(93.0) + 0.004; var L := zb - (-0.66)
	bore(k, zb, [[0.0124, 0.0], [0.0142, 0.004], [0.0142, L - 0.004], [0.0128, L], [0.0074, L]], 28)
static func comp_ports(k: ArtKit) -> void:
	var zb := zp(93.0) + 0.004
	for i in 3:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.003, 0.0105, 0.0074), Vector3(sx * 0.0136, BORE, zb - 0.014 - i * 0.012), 0.0009, 1)
static func hider3(k: ArtKit) -> void:   # the three-prong flash hider, ending at -0.67
	var zb := zp(93.0) + 0.004; var L := zb - (-0.67)
	bore(k, zb, [[0.0122, 0.0], [0.0134, 0.003], [0.0134, 0.02]], 28)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		var pz0 := zb - 0.019; var pz1 := zb - L
		k.toward(Vector3(cos(a) * 0.0102, BORE + sin(a) * 0.0102, (pz0 + pz1) * 0.5), Vector3(0, 0, -1), Vector3(cos(a), sin(a), 0))
		k.extrude(PackedVector2Array([Vector2(-0.0042, -0.002), Vector2(0.0042, -0.002), Vector2(0.0028, 0.003), Vector2(-0.0028, 0.003)]), pz0 - pz1, 0.0006, 1)
		k.pop()
## the short rail the grips and the laser clamp onto, under the pump (it goes on with them)
static func under_rail(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU)
	k.rbox(Vector3(0.026, 0.004, 0.064), Vector3(0, PUMP_Y + 0.0006, UNDER_Z), 0.0012, 1)   # its plate, let into the pump's underside
	k.at(Vector3(0, PUMP_Y - 0.0013, 0), Vector3(0, 0, PI)); M4Art.rail(k, UNDER_Z - 0.03, UNDER_Z + 0.03); k.pop()
