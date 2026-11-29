class_name GlArt
extends RefCounted
## The six-shot grenade launcher (G-40) as the reference pictures show it: a revolving 40 mm launcher, the barrel with the
## ladder sight's bracket on its top (two holes through it, the folding front sight's hood at its front), the strap back to
## the frame, the frame's front plate with its screws and the cylinder's latch, the top strap over the cylinder with its rail
## for an optic, the folding rear sight's ring on its block, the receiver behind the cylinder with the hammer's spur, the
## trigger guard and the trigger, the raked pistol grip with its panel, the fore grip on its clamp under the barrel; the
## cylinder itself (six chambers, six flutes, its front ratchet and its back ring) turns a chamber on after each shot and
## swings out to the left on its crane to be loaded, as the first picture shows, the rounds' brass in the chambers still loaded.
## Measured from the side view (2752 x 1536: the muzzle at x 318, the barrel's axis at y 675), the muzzle where the game's
## has always been (-0.40 m) and the cylinder's middle where its old one was (-0.03 m); widths from the top view. The two
## pictures disagree on the cylinder's size: the side view's is kept. Drawn in M4Art's make: its shader and materials (the
## customisation's paint on the frame, the barrel and the cylinder and, darker, on the grips).

const S := 0.37 / 1402.0
const BORE := 0.03
## the side view's pixels as the launcher's own metres: x along it (z, + back toward you), y up
static func zp(px: float) -> float: return (px - 318.0) * S - 0.4
static func yp(py: float) -> float: return (675.0 - py) * S + BORE

const BARREL_R := 116.0 * S                   # the barrel's round and its 40 mm bore
const BORE_R := 76.0 * S
const CYL_Y := (675.0 - 745.0) * S + BORE      # the cylinder's axis (under the barrel's, as in the picture)
const CYL_R := 262.0 * S
const CH_R := 74.0 * S                         # each chamber (a 40 mm round), and their circle round the axis
const CH_RC := 166.0 * S
const CYL_Z0 := (1462.0 - 318.0) * S - 0.4     # the cylinder's front face and its back one
const CYL_Z1 := (1958.0 - 318.0) * S - 0.4
const PIVOT_Y := (675.0 - 940.0) * S + BORE    # the crane's hinge, under the cylinder's front
const SWING := 1.6                             # how far the cylinder swings out on its crane (radians) to be loaded
const STRAP_TOP := (675.0 - 378.0) * S + BORE  # the top strap over the cylinder, and its rail's teeth
const RAIL_TOP := STRAP_TOP + 0.0058
const SIGHT_Z := (1720.0 - 318.0) * S - 0.4    # an optic's middle on that rail
const UNDER_Z := (600.0 - 318.0) * S - 0.4     # the laser's place, on a short rail under the barrel's front
const UNDER_TEETH := BORE - BARREL_R - 0.0046 - 0.0058
const GRIP := Vector3(0, (675.0 - 900.0) * S + BORE, (2450.0 - 318.0) * S - 0.4)   # your right hand's place, on the pistol grip
const FORE := Vector3(0, (675.0 - 990.0) * S + BORE, (975.0 - 318.0) * S - 0.4)    # your left hand's, on the fore grip
const ROUND_LEN := 0.091                       # a 40 mm round from its base to its nose's tip
const C_BARREL := Color("2e2f32"); const C_FRAME := Color("3d3e40"); const C_CYL := Color("66686b"); const C_STEEL := Color("434548")
const C_GRIP := Color("29292b"); const C_BRASS := Color("b38d43"); const C_COPPER := Color("b0683c")

## an outline side-on, as the side view's pixels [x, y], made a slab t thick across the launcher at x
static func side_px(k: ArtKit, pts: Array, t: float, bevel := 0.002, steps := 2, x := 0.0) -> void:
	var zy: Array = []
	for q: Array in pts: zy.push_back(Vector2(zp(float(q[0])), yp(float(q[1]))))
	RaceArt.side(k, zy, t, bevel, steps, x)
## a round thing along the launcher, its outline [radius in pixels, x in pixels] from back to front, round the axis at y
static func round_px(k: ArtKit, prof: Array, n := 32, y := BORE, caps := false) -> void:
	var zb := zp(float(prof[0][1])); var p := PackedVector2Array()
	for q: Array in prof: p.push_back(Vector2(float(q[0]) * S, zb - zp(float(q[1]))))
	k.at(Vector3(0, y, zb), Vector3(-PI / 2.0, 0, 0)); k.lathe(p, n, 0.0, TAU, true, caps); k.pop()
## a screw's or a rivet's head on a side face (sx: -1 the left, yours; 1 the right), r round
static func head(k: ArtKit, sx: float, x: float, py: float, px: float, r: float, h := 0.0012) -> void:
	k.at(Vector3(sx * x, yp(py), zp(px)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(r, r * 0.8, h, 12); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.6, M4Art.PLAIN)   # (its slot)
	k.rbox(Vector3(0.0004, r * 1.5, r * 0.3), Vector3(sx * (x + h + 0.0001), yp(py), zp(px)), 0.0001, 1)
## a flat panel on a side face (sx), w along the launcher and h up, rounded by r, standing d proud
static func panel(k: ArtKit, sx: float, x: float, y: float, z: float, w: float, h: float, r: float, d := 0.0008) -> void:
	k.toward(Vector3(sx * x, y, z), Vector3(-sx, 0, 0), Vector3.UP); k.extrude(ArtKit.rrect(w, h, minf(r, minf(w, h) * 0.49), 3), d, 0.0, 0); k.pop()
## a chamber's middle on the cylinder's faces, chamber j (from the right, round the axis), before the cylinder turns or swings
static func chamber(j: int) -> Vector2:
	var a := TAU * j / 6.0; return Vector2(cos(a) * CH_RC, CYL_Y + sin(a) * CH_RC)

## each piece of the body: [name, role, maker]. "iron": the sights up (shown with the iron sights), "optic": folded (with an
## optic on the rail); "cyl": the cylinder (turns after each shot, swings out to be loaded), "crane": its arm (swings only),
## "round": a loaded round's brass in a chamber
static func pieces() -> Array:
	var list := [["barrel", "", _barrel], ["base", "", _base], ["fsight", "iron", _fsight_up], ["fsight_fold", "optic", _fsight_down], ["frame", "", _frame],
		["rsight", "iron", _rsight_up], ["rsight_fold", "optic", _rsight_down], ["guard", "", _guard], ["grip", "", _grip], ["fgrip", "", _fgrip],
		["cyl", "cyl", _cylinder], ["crane", "crane", _crane]]
	for j in 6: list.push_back(["rd%d" % j, "round", func(k: ArtKit) -> void: round_base(k, j)])
	return list

## the barrel (as the picture's): its muzzle's face round the 40 mm bore, dark a way in, the collar where the strap's clamp
## holds it, the ring at its back
static func _barrel(k: ArtKit) -> void:
	k.paint(C_BARREL, 0.5, 0.45, M4Art.STEEL, 1)
	round_px(k, [[108.0, 1462.0], [118.0, 1458.0], [118.0, 1402.0], [113.0, 1398.0], [113.0, 1372.0], [116.0, 1368.0], [116.0, 1222.0], [122.0, 1218.0], [122.0, 1162.0],
		[116.0, 1158.0], [116.0, 334.0], [113.0, 323.0], [105.0, 318.0], [BORE_R / S + 5.0, 318.0], [BORE_R / S, 322.0]], 44)
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)
	round_px(k, [[BORE_R / S - 0.5, 322.0], [BORE_R / S - 0.5, 700.0]], 32)
	k.at(Vector3(0, BORE, zp(700.0)), Vector3(-PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(BORE_R, 0.0), Vector2(0.0, 0.0)]), 32, 0.0, TAU, false, false); k.pop()
	k.paint(Color("26272a"), 0.5, 0.5, M4Art.STEEL, 1)   # the groove round it behind the collar
	round_px(k, [[116.6, 1300.0], [116.6, 1292.0]], 44)

## the ladder sight's bracket on the barrel's top (as the picture's): its lower plate, the raised plate with its two holes and
## sloped ends, its screws; the strap from it back to the frame and the clamp round the barrel's collar
static func _base(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	side_px(k, [[362.0, 500.0], [960.0, 500.0], [962.0, 560.0], [364.0, 560.0]], 0.034, 0.0025, 2)
	side_px(k, [[372.0, 499.0], [420.0, 499.0], [470.0, 432.0], [850.0, 432.0], [962.0, 499.0]], 0.03, 0.003, 2)
	side_px(k, [[958.0, 502.0], [1404.0, 502.0], [1404.0, 548.0], [958.0, 548.0]], 0.02, 0.002, 1)   # the strap
	side_px(k, [[1166.0, 500.0], [1214.0, 500.0], [1214.0, 562.0], [1166.0, 562.0]], 0.03, 0.002, 1)   # the clamp's lug...
	round_px(k, [[124.0, 1214.0], [126.0, 1210.0], [126.0, 1170.0], [124.0, 1166.0]], 44)   # ...and its band
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)   # the holes through the raised plate
	for sx: float in [-1.0, 1.0]:
		for hx: float in [580.0, 760.0]:
			k.at(Vector3(sx * 0.0151, yp(478.0), zp(hx)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(27.0 * S, 27.0 * S, 0.0006, 24); k.pop()
	k.paint(Color("4a4b4e"), 0.5, 0.45, M4Art.STEEL)   # the holes' bevelled rims
	for sx: float in [-1.0, 1.0]:
		for hx: float in [580.0, 760.0]:
			k.at(Vector3(sx * 0.0151, yp(478.0), zp(hx)), Vector3(0, 0, PI / 2.0)); k.torus(28.5 * S, 0.0008, 24, 4); k.pop()
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
	for sx: float in [-1.0, 1.0]:
		for q: Array in [[510.0, 452.0, 9.0], [665.0, 452.0, 9.0], [478.0, 522.0, 14.0], [930.0, 522.0, 14.0], [1190.0, 518.0, 9.0]]:
			head(k, sx, 0.0151 if float(q[1]) < 490.0 else 0.0171, float(q[1]), float(q[0]), float(q[2]) * S); k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)

## the front sight (as the picture's): a hood like a loop over a post with its cross-bar, on a hinge at the bracket's front;
## up for the iron sights, folded back flat on the bracket under an optic
static func _fsight(k: ArtKit, up: bool) -> void:
	k.at(Vector3(0, yp(432.0) - (0.0 if up else 0.005), zp(508.0)), Vector3(0.0 if up else PI / 2.0 - 0.06, 0, 0))   # (its hinge under its middle: folded, half its foot sinks into the bracket)
	var at := func(px: float, py: float) -> Vector3: return Vector3(0, (432.0 - py) * S, (px - 508.0) * S)
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	var loop := PackedVector3Array()
	for q: Array in [[471.0, 432.0], [471.0, 350.0], [474.0, 326.0], [486.0, 312.0], [508.0, 307.0], [530.0, 311.0], [542.0, 324.0], [546.0, 348.0], [546.0, 432.0]]:
		loop.push_back(at.call(float(q[0]), float(q[1])))
	k.sweep(ArtKit.spline(Array(loop), 3), ArtKit.rrect(15.0 * S, 0.0085, 0.0012, 1), Vector2.ONE, Vector3.RIGHT)
	k.rbox(Vector3(0.0085, 16.0 * S, 84.0 * S), at.call(508.0, 424.0), 0.001, 1)   # its foot on the hinge
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)   # the post and its cross-bar
	k.rbox(Vector3(0.0032, 40.0 * S, 8.0 * S), at.call(512.0, 412.0), 0.0006, 1)
	k.rbox(Vector3(0.0032, 7.0 * S, 36.0 * S), at.call(512.0, 390.0), 0.0006, 1)
	k.at(Vector3(0.0053, 0, 0), Vector3(0, 0, PI / 2.0)); k.cyl(0.0022, 0.0022, 0.0106, 10); k.pop()   # the hinge pin
	k.pop()
static func _fsight_up(k: ArtKit) -> void: _fsight(k, true)
static func _fsight_down(k: ArtKit) -> void: _fsight(k, false)

## the frame (as the picture's): its front plate before the cylinder with its screws and the cylinder's latch and hinge,
## the top strap over the cylinder with its rail and its block for the rear sight, the receiver behind the cylinder (the
## shield at its back face, the hammer's spur, the screws, the seam), and the same screws on its right
static func _frame(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	side_px(k, [[1250.0, 501.0], [1392.0, 425.0], [1410.0, 400.0], [1462.0, 400.0], [1462.0, 562.0], [1250.0, 562.0]], 0.03, 0.004, 2)   # the frame's front over the barrel...
	side_px(k, [[1396.0, 470.0], [1462.0, 470.0], [1462.0, 1064.0], [1446.0, 1098.0], [1414.0, 1104.0], [1398.0, 1090.0]], 0.058, 0.005, 3)   # ...and its plate before the cylinder (the barrel's back end in it)
	side_px(k, [[1404.0, 378.0], [1925.0, 378.0], [1931.0, 360.0], [2080.0, 360.0], [2086.0, 410.0], [2150.0, 410.0], [2152.0, 458.0], [1404.0, 458.0]], 0.03, 0.004, 2)   # the top strap
	k.paint(M4Art.C_ALU2, 0.3, 0.5, M4Art.STEEL, 1)
	k.at(Vector3(0, STRAP_TOP, 0)); M4Art.rail(k, zp(1590.0), zp(1850.0)); k.pop()
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	side_px(k, [[1966.0, 458.0], [2160.0, 458.0], [2185.0, 478.0], [2230.0, 510.0], [2290.0, 538.0], [2335.0, 562.0], [2366.0, 600.0], [2380.0, 642.0], [2380.0, 700.0],
		[2345.0, 758.0], [2300.0, 782.0], [2012.0, 782.0], [2012.0, 998.0], [1995.0, 1010.0], [1966.0, 1000.0]], 0.05, 0.006, 3)   # the receiver and its shield
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)   # the hammer's spur, raked back, its tip ribbed
	side_px(k, [[2150.0, 470.0], [2172.0, 458.0], [2200.0, 470.0], [2232.0, 466.0], [2262.0, 454.0], [2282.0, 452.0], [2290.0, 462.0], [2278.0, 478.0],
		[2240.0, 492.0], [2196.0, 500.0], [2160.0, 498.0]], 0.01, 0.0018, 2)   # (its spur, curling up at its tip)
	for i in 5: k.rbox(Vector3(0.0104, 0.0016, 0.0013), Vector3(0, yp(452.0) + 0.0002 + 0.00025 * i, zp(2246.0 + i * 9.0)), 0.0003, 1)
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)   # the seam down the receiver's side
	for sx: float in [-1.0, 1.0]:
		var a := Vector3(sx * 0.0251, yp(670.0), zp(2040.0)); var b := Vector3(sx * 0.0251, yp(620.0), zp(2290.0))
		k.at((a + b) * 0.5, Vector3(atan2(-(b.y - a.y), b.z - a.z), 0, 0)); k.rbox(Vector3(0.0003, 0.0007, a.distance_to(b)), Vector3.ZERO, 0.0001, 1); k.pop()
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)   # the screws: the front plate's, the receiver's, the rear sight block's
	for sx: float in [-1.0, 1.0]:
		for q: Array in [[1438.0, 435.0, 15.0], [1437.0, 515.0, 15.0], [1430.0, 955.0, 15.0]]: head(k, sx, 0.029, float(q[1]), float(q[0]), float(q[2]) * S); k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
		for q: Array in [[2225.0, 710.0, 19.0], [2210.0, 752.0, 9.0], [2030.0, 755.0, 9.0]]: head(k, sx, 0.025, float(q[1]), float(q[0]), float(q[2]) * S); k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
		head(k, sx, 0.015, 385.0, 2077.0, 10.0 * S); k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
	side_px(k, [[1394.0, 812.0], [1420.0, 812.0], [1424.0, 852.0], [1396.0, 852.0]], 0.012, 0.0015, 1, -0.031)   # the cylinder's latch on your side
	for py: float in [655.0, 715.0]:   # the crane's knuckles on your side of the front plate
		k.at(Vector3(-0.029, yp(py), zp(1424.0)), Vector3(0, 0, PI / 2.0)); k.cyl(19.0 * S, 17.0 * S, 0.004, 18); k.pop()
	k.at(Vector3(0, PIVOT_Y, zp(1400.0)), Vector3(PI / 2.0, 0, 0)); k.cyl(0.0085, 0.0085, zp(1462.0) - zp(1400.0) - 0.004, 18); k.pop()   # the crane's hinge

## the rear sight (as the picture's): a ring on a post over the strap's block; up for the iron sights, folded back flat
## under an optic
static func _rsight(k: ArtKit, up: bool) -> void:
	k.at(Vector3(0, yp(360.0), zp(2075.0)), Vector3(0.0 if up else PI / 2.0 - 0.05, 0, 0))
	var at := func(px: float, py: float) -> Vector3: return Vector3(0, (360.0 - py) * S, (px - 2075.0) * S)
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	k.rbox(Vector3(0.008, 52.0 * S, 30.0 * S), at.call(2075.0, 332.0), 0.0012, 1)   # the post
	k.at(at.call(2073.0, 285.0), Vector3(0, 0, PI / 2.0)); k.torus(17.5 * S, 5.0 * S, 22, 6); k.pop()   # the ring
	k.rbox(Vector3(0.009, 12.0 * S, 40.0 * S), at.call(2075.0, 354.0), 0.001, 1)   # its foot on the hinge
	k.pop()
static func _rsight_up(k: ArtKit) -> void: _rsight(k, true)
static func _rsight_down(k: ArtKit) -> void: _rsight(k, false)

## the trigger guard and the trigger (as the picture's)
static func _guard(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	var g := PackedVector3Array()
	for q: Array in [[2026.0, 776.0], [2030.0, 850.0], [2060.0, 914.0], [2120.0, 940.0], [2200.0, 940.0], [2255.0, 916.0], [2284.0, 862.0], [2294.0, 796.0]]: g.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(g), 4), ArtKit.rrect(24.0 * S, 0.016, 0.0016, 2), Vector2.ONE, Vector3.RIGHT)
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
	var tr := PackedVector3Array()
	for q: Array in [[2166.0, 782.0], [2184.0, 828.0], [2190.0, 868.0], [2178.0, 902.0], [2158.0, 916.0]]: tr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	var tp := ArtKit.spline(Array(tr), 4); var ts: Array = []
	for i in tp.size(): var f := float(i) / (tp.size() - 1); ts.push_back(Vector2(lerpf(1.0, 0.5, f * f), lerpf(1.0, 0.8, f)))
	k.sweep(tp, ArtKit.rrect(26.0 * S, 0.007, 0.0018, 2), ts, Vector3.RIGHT)

## the pistol grip (as the picture's): raked back under the receiver, its stippled panel down each side
static func _grip(k: ArtKit) -> void:
	k.paint(C_GRIP, 0.0, 0.72, M4Art.POLY, 2)
	side_px(k, [[2290.0, 790.0], [2340.0, 760.0], [2378.0, 700.0], [2400.0, 652.0], [2460.0, 640.0], [2490.0, 650.0], [2510.0, 700.0], [2522.0, 760.0], [2542.0, 850.0],
		[2576.0, 960.0], [2610.0, 1060.0], [2634.0, 1108.0], [2624.0, 1138.0], [2590.0, 1150.0], [2440.0, 1156.0], [2420.0, 1142.0], [2380.0, 1050.0], [2340.0, 960.0], [2312.0, 880.0]], 0.036, 0.0085, 3)
	k.paint(Color("202022"), 0.0, 0.85, M4Art.STIPPLE, 2)
	for sx: float in [-1.0, 1.0]:
		side_px(k, [[2392.0, 882.0], [2442.0, 862.0], [2520.0, 872.0], [2556.0, 958.0], [2594.0, 1072.0], [2586.0, 1122.0], [2452.0, 1130.0], [2404.0, 1040.0]], 0.0016, 0.0005, 1, sx * 0.0172)

## the fore grip under the barrel (as the picture's): its rail clamp and screw, the clamp's arms narrowing down to the grip,
## the grip with a ring at its top and a screw through it
static func _fgrip(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	side_px(k, [[845.0, 788.0], [1130.0, 788.0], [1130.0, 830.0], [845.0, 830.0]], 0.03, 0.002, 1)   # the clamp on the barrel
	side_px(k, [[900.0, 826.0], [1060.0, 826.0], [1036.0, 868.0], [1022.0, 902.0], [930.0, 902.0], [916.0, 868.0]], 0.026, 0.003, 2)
	k.paint(C_GRIP, 0.0, 0.72, M4Art.POLY, 2)
	side_px(k, [[930.0, 898.0], [1020.0, 898.0], [1023.0, 1060.0], [1012.0, 1084.0], [940.0, 1084.0], [928.0, 1060.0]], 0.03, 0.008, 3)
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	side_px(k, [[926.0, 904.0], [1026.0, 904.0], [1026.0, 922.0], [926.0, 922.0]], 0.032, 0.002, 1)   # its ring
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
	for sx: float in [-1.0, 1.0]:
		head(k, sx, 0.015, 812.0, 980.0, 14.0 * S); k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
		head(k, sx, 0.0152, 962.0, 976.0, 11.0 * S); k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)

## the six notches of the flutes cut round the cylinder's middle, between its chambers (as the picture's: deep and round)
static func _fluted(R: float, rn: float, land := 10, notch := 9) -> PackedVector2Array:
	var p := PackedVector2Array(); var d := asin(rn / R); var e := atan2(R * (1.0 - cos(d)), rn)
	for i in 6:
		var a0 := deg_to_rad(30.0 + 60.0 * i); var c := Vector2(cos(a0), sin(a0)) * R
		var s0 := a0 - PI * 0.5 - e
		for m in notch + 1: var s := s0 - (PI + 2.0 * e) * float(m) / notch; p.push_back(c + Vector2(cos(s), sin(s)) * rn)
		var b0 := a0 + d; var b1 := a0 + deg_to_rad(60.0) - d
		for m in range(1, land): var b := lerpf(b0, b1, float(m) / land); p.push_back(Vector2(cos(b), sin(b)) * R)
	return p

## the cylinder (as the picture's, its six chambers bored through): the ratchet ring at its front, the plain band, the
## fluted middle, the band and the lipped ring at its back; its faces, the chambers dark in them, the axis pin's star
static func _cylinder(k: ArtKit) -> void:
	k.paint(C_CYL, 0.6, 0.36, M4Art.STEEL, 1)
	round_px(k, [[0.0, 1958.0], [256.0, 1958.0], [260.0, 1955.0], [260.0, 1928.0], [266.0, 1925.0], [266.0, 1908.0], [262.0, 1905.0], [262.0, 1898.0]], 48, CYL_Y)   # the back ring and face
	round_px(k, [[262.0, 1560.0], [262.0, 1490.0], [252.0, 1487.0], [252.0, 1466.0], [246.0, 1462.0], [0.0, 1462.0]], 48, CYL_Y)   # the front band, the ratchet, the face
	k.at(Vector3(0, CYL_Y, (zp(1552.0) + zp(1926.0)) * 0.5)); k.extrude(_fluted(CYL_R, 30.0 * S), zp(1926.0) - zp(1552.0), 0.0015, 2); k.pop()   # the fluted middle
	k.paint(Color("3a3c3f"), 0.55, 0.4, M4Art.STEEL, 1)   # the ratchet's teeth round the front
	for i in 24:
		var a := TAU * i / 24.0
		k.at(Vector3(cos(a) * 253.0 * S, CYL_Y + sin(a) * 253.0 * S, zp(1476.0)), Vector3(0, 0, a)); k.rbox(Vector3(0.0018, 0.0042, 0.005), Vector3.ZERO, 0.0004, 1); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.85, M4Art.PLAIN)   # the chambers in both faces
	for j in 6:
		var c := chamber(j)
		k.at(Vector3(c.x, c.y, CYL_Z1 + 0.0002), Vector3(PI / 2.0, 0, 0)); k.cyl(CH_R, CH_R, 0.0004, 28, true); k.pop()
		k.at(Vector3(c.x, c.y, CYL_Z0 - 0.0002), Vector3(-PI / 2.0, 0, 0)); k.cyl(CH_R, CH_R, 0.0004, 28, true); k.pop()
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)   # the axis pin and its star at the back
	k.at(Vector3(0, CYL_Y, CYL_Z1), Vector3(PI / 2.0, 0, 0)); k.cyl(0.0095, 0.009, 0.0016, 18); k.pop()
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		k.at(Vector3(cos(a) * 0.0082, CYL_Y + sin(a) * 0.0082, CYL_Z1 + 0.0012), Vector3(0, 0, a)); k.rbox(Vector3(0.006, 0.003, 0.0012), Vector3.ZERO, 0.0004, 1); k.pop()

## the crane: the arm from the hinge under the cylinder's front up to its axis, that the cylinder swings out on
static func _crane(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.45, 0.5, M4Art.STEEL, 1)
	var z := zp(1455.0); var h := CYL_Y - PIVOT_Y
	k.rbox(Vector3(0.016, h, 0.008), Vector3(0, (CYL_Y + PIVOT_Y) * 0.5, z), 0.002, 2)
	k.at(Vector3(0, CYL_Y, z - 0.004), Vector3(-PI / 2.0, 0, 0)); k.cyl(0.011, 0.011, 0.008, 18); k.pop()
	k.at(Vector3(0, PIVOT_Y, z - 0.004), Vector3(-PI / 2.0, 0, 0)); k.cyl(0.0095, 0.0095, 0.008, 18); k.pop()

## a loaded round's brass at the back of chamber j: its rim, the head and the primer (shown while that chamber is loaded)
static func round_base(k: ArtKit, j: int) -> void:
	var c := chamber(j)
	k.paint(C_BRASS, 0.85, 0.3, M4Art.PLAIN)
	k.at(Vector3(c.x, c.y, CYL_Z1 + 0.0004), Vector3(PI / 2.0, 0, 0)); k.cyl(CH_R - 0.0012, CH_R - 0.0014, 0.0007, 28); k.pop()
	k.paint(Color("8e6d32"), 0.8, 0.35, M4Art.PLAIN)
	k.at(Vector3(c.x, c.y, CYL_Z1 + 0.0011), Vector3(PI / 2.0, 0, 0)); k.torus(CH_R - 0.0062, 0.0006, 24, 4); k.pop()
	k.paint(Color("c9b27a"), 0.8, 0.3, M4Art.PLAIN)
	k.at(Vector3(c.x, c.y, CYL_Z1 + 0.0011), Vector3(PI / 2.0, 0, 0)); k.cyl(0.0042, 0.004, 0.0004, 14); k.pop()

## a whole 40 mm round, in its own frame: its base at the origin, its nose toward -z (the ones in your hand as you load)
static func hand_round(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.85, 0.3, M4Art.PLAIN)
	M4Art.bore(k, 0.0, [[0.0, 0.0], [0.0205, 0.0], [0.0207, 0.0008], [0.0207, 0.0022], [0.0193, 0.0026], [0.0193, 0.046]], 26, 0.0)
	k.paint(C_COPPER, 0.75, 0.32, M4Art.PLAIN)
	M4Art.bore(k, -0.046, [[0.0193, 0.0], [0.0192, 0.01], [0.0178, 0.024], [0.0142, 0.034], [0.0085, 0.041], [0.0, 0.045]], 26, 0.0)
	k.paint(Color("c9b27a"), 0.8, 0.3, M4Art.PLAIN)
	M4Art.bore(k, 0.0004, [[0.0045, 0.0], [0.0, 0.0]], 12, 0.0, 0.0, 0.0, TAU, false)   # (its primer, facing back)

## the laser's short rail under the barrel's front (it comes with the laser)
static func under_rail(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU)
	k.rbox(Vector3(0.024, 0.006, zp(690.0) - zp(520.0)), Vector3(0, BORE - BARREL_R - 0.0016, UNDER_Z), 0.0012, 1)
	k.at(Vector3(0, BORE - BARREL_R - 0.0046, 0), Vector3(0, 0, PI)); M4Art.rail(k, UNDER_Z - 0.022, UNDER_Z + 0.022); k.pop()

## the cylinder's place: its turn (in chambers, one on after each shot) about its own axis, then its swing out (0 home,
## 1 all the way, SWING radians) about the crane's hinge, out to your side
static func cyl_xf(turn: float, swing: float) -> Transform3D:
	var t := Transform3D(Basis(Vector3(0, 0, 1), -turn * TAU / 6.0), Vector3.ZERO); var c := Vector3(0, CYL_Y, 0); t.origin = c - t.basis * c
	var s := Transform3D(Basis(Vector3(0, 0, 1), swing * SWING), Vector3.ZERO); var p := Vector3(0, PIVOT_Y, 0); s.origin = p - s.basis * p
	return s * t
static func crane_xf(swing: float) -> Transform3D:
	var s := Transform3D(Basis(Vector3(0, 0, 1), swing * SWING), Vector3.ZERO); var p := Vector3(0, PIVOT_Y, 0); s.origin = p - s.basis * p
	return s
