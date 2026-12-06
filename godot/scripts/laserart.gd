class_name LaserArt
extends RefCounted
## Stage 5's toy sniper rifle, the laser pointer rifle (레이저 포인터 라이플), as the owner's photograph and film show it (1.53.0):
## an AR-style rifle with a green laser pointer built onto it. Ahead, the brass muzzle (a lens in its face, a glass sleeve
## between two brass rods behind it, its body and a narrower ring at its back) on the black barrel; the black handguard,
## eight-sided, three rows of slots through its faces on each side (you see through them), a rail along its top and a short
## copper one under its front; on its left the copper heatsink (a block, then square fins round a round core) and behind it
## the laser module (its black head, ribbed, a brass band with a green light in it, a black tail, a knurled brass ring),
## strapped on with cable ties; a little switch box on the rail, red and black wires from it and from the module's back
## down to a silver bracket on the receiver. The black upper receiver with its rail and charging handle; the black lower
## (the magazine well, its raised panel, the bolt catch) and the raw aluminium one behind it (brushed: its pins, the
## selector, the trigger guard and the curved trigger); the stippled black grip; the buffer tube, its castle nut, the end
## plate and its knurled sling knob; the black stock (its window, its slots, the lever, the rubber pad). On top the black
## scope on two rings and their risers (its turrets, its windage knob, the knob for the reticle's light). Under it, as the
## film shows, the short black magazine with a brass round on top and a strip of green light down its left side. Olive
## gloves: your right hand round the grip, its first finger on the trigger; your left under the handguard.
## As the film shows it: each shot a bolt of green light (Fx.laser_bolt) out of a green and white burst at the muzzle, green
## and gold sparks, a pale puff, a brass case thrown out to the right; the lights on the module flare and fill again for
## the next shot. A reload: the empty magazine drops out; your left hand brings the next one up from below, pushes it home
## and taps it, the bolt catch snaps, and your hand goes back under the handguard. The pointer's beam stays on.
## Measured from the owner's photograph (2528 x 1696, the rifle's left side: its muzzle at x 156, your hand's hold at x 1640,
## y 1000), 0.32 mm a pixel (the rail's slots every 10 mm). ArtKit's shapes in a shader of its own (anodised aluminium,
## raw brushed aluminium, brass, copper, polymer, glass, rubber, wire, the lights, knurling, the glove, the sleeve); the
## glass sleeve in a see-through one. The toy's own frame, as every toy's: x to the right, y up, the muzzle toward -z, your
## hand's hold at 0.

const S := 0.00032
static func zp(px: float) -> float: return (px - 1640.0) * S
static func yp(py: float) -> float: return (1000.0 - py) * S
## the photograph's pixels [x, y] as the toy's own [z, y]
static func _px(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([zp(float(q[0])), yp(float(q[1]))])
	return out
## ...a point of it (at x)
static func p3(px: float, py: float, x := 0.0) -> Vector3: return Vector3(x, yp(py), zp(px))

const BORE_Y := 0.06288                 # the barrel's axis (y 803.5)
const MUZZLE_Z := -0.47488              # the muzzle's face (x 156)
const EXIT := Vector3(0.0, BORE_Y, -0.481)   # just out of it
const SHOT_OUT := 0.7
## where the shot is seen to set off from, the toy at xf in the world and the eye at eye: along the line from the eye to the
## muzzle, SHOT_OUT from the eye (the toy in your hands is drawn in a lens of its own: there it is at the muzzle)
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * EXIT; return eye + (at - eye).normalized() * SHOT_OUT
const LX := -0.0375; const LY := 0.06336     # the laser module's axis (on the handguard's left, y 802)
const BEAM_AT := Vector3(LX, LY, -0.3413)    # where the pointer's beam leaves the heatsink's front (x 577)
## ...where its beam is seen to set off from (as shot_from)
static func beam_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * BEAM_AT; return eye + (at - eye).normalized() * SHOT_OUT
const SC_Y := 0.13632                   # the scope's axis (y 574)
const EYE_Z := 0.0272                   # its eyepiece (x 1725)
## where the rifle is when the scope is up to your eye (before the scope's own view takes over): the eyepiece just in front
## of it
const ADS := Vector3(0.0, -SC_Y, -EYE_Z - 0.075)
const HG_Y := 0.06848                   # the handguard's middle (y 786)
const HG_T := 0.0026                    # its wall
const HG_Z := Vector3(-0.3744, -0.37184, -0.17856)   # its front (x 470), where its faces begin (x 478), its back (x 1082)
const TRIGGER_AT := Vector3(0.0, 0.02336, -0.03776); const TRIGGER_PULL := -0.22   # the trigger's pivot (x 1522, y 927); pulled back this far
const BOLT_AT := Vector3(-0.0161, 0.0416, -0.0710)   # the bolt catch's pivot (its pin); pressed in
const INDEX_AT := Vector3(0.0240, -0.0195, -0.0060)  # your right first finger's knuckle (it follows the trigger)
const MAG_Z := Vector2(-0.15104, -0.09120)           # the magazine: its front and back (x 1168, 1355), its foot and top (y 1185, 870), its half width
const MAG_Y := Vector2(-0.0592, 0.0416)
const MAG_HW := 0.0110
const MAG_C := Vector3(0.0, -0.0088, -0.12112)       # ...its middle
const RELOAD := 2.6                     # a reload's seconds (Weapons laser: the empty magazine's fall is timed by it)
const LENGTH := 0.72                    # how long it is held (the plain shapes' measure: Main's flash and look)
const FLASH_T := 0.07                   # how long a shot's burst lasts at the muzzle
const EJECT := Vector3(0.0138, 0.0730, -0.0420)      # where the case comes out (the port on the right)
const CASE_T := 0.9                     # how long a thrown case is seen
const CASES := 12                       # how many may be seen in the air at once (a burst, 1.54.0: one every 0.09 s)
const LIGHT_COL := Color(0.35, 1.0, 0.5)             # the shot's light on the room

# what each surface is (UV2.x in the mesh): the shader's patterns (UV2.y: which part, for knurling)
const PLAIN := 0; const ANOD := 1; const ALU := 2; const BRASS := 3; const COPPER := 4; const POLY := 5; const GRIP := 6; const GLASS := 7
const RUBBER := 8; const WIRE := 9; const LED := 10; const KNURL := 11; const DARK := 12; const GLOVE := 13; const CAMO := 14; const GLOW := 15; const STEEL := 16
const C_ANOD := Color("1c1d20"); const C_SCOPE := Color("17181b"); const C_POLY := Color("19191b"); const C_ALU := Color("dcdee1"); const C_BRASS := Color("d0aa6a")
const C_COPPER := Color("c68a72"); const C_STEEL := Color("2b2c2f"); const C_BRONZE := Color("3b342b"); const C_RUBBER := Color("121214"); const C_RED := Color("c91d1b")
const C_WIRE := Color("121315"); const C_DARK := Color("060607"); const C_GREEN := Color("39ff73"); const C_GLOVE := Color("4f503d"); const C_PAD := Color("35362b")
const C_SLEEVE := Color("5e635b"); const C_FROST := Color("dfe6ee")

# ---------------- the outlines (the photograph's pixels) ----------------
const UPPER_PX := [[1082, 705], [1735, 705], [1737, 742], [1728, 768], [1714, 798], [1696, 824], [1676, 843], [1660, 851], [1446, 852], [1446, 822], [1150, 818],
	[1100, 815], [1082, 808]]
const CH_PX := [[1640, 712], [1700, 712], [1745, 716], [1748, 724], [1745, 734], [1700, 738], [1640, 738]]
const LOWER_PX := [[1140, 822], [1446, 822], [1446, 950], [1420, 954], [1404, 966], [1400, 985], [1400, 1046], [1406, 1074], [1160, 1026], [1150, 1012], [1146, 990],
	[1143, 940], [1140, 880]]
const PANEL_PX := [[1312, 842], [1376, 842], [1376, 1058], [1312, 1046]]
const BOLT_PX := [[1407, 812], [1412, 806], [1432, 806], [1438, 812], [1438, 834], [1432, 840], [1430, 880], [1426, 898], [1416, 898], [1412, 880], [1412, 840], [1407, 834]]
const SILVER_PX := [[1446, 852], [1660, 851], [1680, 846], [1700, 837], [1712, 826], [1718, 815], [1724, 797], [1725, 779], [1723, 764], [1716, 745], [1724, 740],
	[1748, 740], [1757, 746], [1757, 900], [1740, 898], [1722, 902], [1705, 911], [1693, 922], [1687, 930], [1673, 960], [1601, 962], [1580, 970], [1446, 970]]
const GUARD_F_PX := [[1446, 950], [1446, 964], [1435, 967], [1419, 977], [1413, 985], [1408, 997], [1406, 1008], [1406, 1019], [1411, 1038], [1427, 1063], [1439, 1066],
	[1471, 1073], [1488, 1076], [1488, 1089], [1440, 1083], [1408, 1075], [1400, 1046], [1400, 980], [1402, 968], [1410, 958], [1433, 950]]
const GUARD_R_PX := [[1488, 1076], [1500, 1069], [1513, 1062], [1532, 1043], [1537, 1036], [1542, 1024], [1544, 1014], [1544, 1003], [1539, 985], [1528, 971],
	[1516, 963], [1516, 955], [1582, 955], [1580, 1068], [1570, 1070], [1551, 1072], [1538, 1076], [1518, 1085], [1488, 1089]]
const TRIGGER_PX := [[1478, 962], [1481, 968], [1491, 987], [1494, 1003], [1492, 1023], [1487, 1037], [1482, 1047], [1483, 1050], [1489, 1051], [1494, 1049], [1501, 1039],
	[1512, 1016], [1515, 1002], [1515, 982], [1513, 970], [1513, 962]]
const SELECTOR_PX := [[1605, 902], [1668, 900], [1674, 906], [1670, 916], [1605, 918]]
const BRACKET_PX := [[1079, 882], [1088, 845], [1097, 844], [1101, 851], [1123, 853], [1131, 845], [1138, 846], [1138, 886], [1158, 905], [1166, 917], [1207, 915],
	[1212, 910], [1217, 887], [1256, 886], [1278, 887], [1279, 920], [1263, 923], [1260, 927], [1258, 979], [1269, 984], [1271, 986], [1270, 996], [1245, 998],
	[1176, 998], [1174, 944], [1167, 934], [1144, 927], [1110, 910], [1093, 904], [1080, 901]]
## the grip below the receiver, across it at each height: [y, its front, its back]
const GRIP_SEC := [[955, 1583, 1712], [975, 1581, 1714], [990, 1580, 1712], [1005, 1580, 1713], [1020, 1580, 1719], [1035, 1580, 1729], [1050, 1580, 1740],
	[1065, 1580, 1751], [1080, 1589, 1760], [1095, 1598, 1770], [1110, 1602, 1778], [1125, 1599, 1786], [1140, 1600, 1795], [1155, 1623, 1802], [1170, 1630, 1809],
	[1185, 1637, 1817], [1200, 1644, 1824], [1215, 1650, 1830], [1230, 1657, 1834], [1245, 1662, 1815], [1260, 1664, 1784], [1275, 1658, 1750], [1288, 1662, 1716]]
const STOCK_PX := [[1865, 749], [1873, 745], [1967, 744], [2003, 743], [2077, 744], [2313, 743], [2324, 741], [2336, 741], [2347, 744], [2367, 748], [2376, 759],
	[2382, 773], [2385, 788], [2387, 813], [2376, 884], [2364, 981], [2359, 1050], [2358, 1092], [2356, 1127], [2354, 1139], [2347, 1152], [2340, 1157], [2304, 1163],
	[2271, 1161], [2256, 1156], [2251, 1152], [2240, 1132], [2217, 1113], [2100, 1030], [2037, 984], [2023, 976], [2016, 969], [1942, 915], [1936, 913], [1924, 912],
	[1881, 912], [1875, 910], [1868, 902], [1862, 883], [1862, 754]]
const WINDOW_PX := [[2073, 897], [2075, 896], [2080, 896], [2148, 913], [2179, 922], [2193, 924], [2199, 922], [2207, 914], [2209, 910], [2209, 903], [2206, 900],
	[2166, 881], [2168, 880], [2204, 880], [2214, 887], [2224, 897], [2226, 905], [2234, 919], [2245, 928], [2263, 933], [2267, 940], [2267, 954], [2260, 1050],
	[2259, 1057], [2254, 1065], [2249, 1068], [2247, 1067], [2080, 936], [2074, 930], [2071, 922], [2070, 904]]
const ARMSLOT_PX := [[2126, 1002], [2129, 1001], [2189, 1047], [2196, 1054], [2196, 1060], [2193, 1061], [2131, 1014], [2125, 1008]]
const REARSLOT_PX := [[2297, 934], [2298, 933], [2299, 935], [2299, 939], [2293, 997], [2292, 1018], [2291, 1021], [2290, 1021], [2290, 1013]]
const LEVER_PX := [[2060, 878], [2166, 878], [2206, 898], [2209, 910], [2199, 922], [2179, 922], [2148, 913], [2080, 896], [2060, 896]]
## the scope's outline round its axis: [x, its radius] (pixels), from its front back to the eyepiece
const SCOPE_PROF := [[1097, 46], [1099, 55], [1103, 60], [1110, 62], [1172, 62], [1233, 48.5], [1530, 48.5], [1540, 58], [1548, 63.5], [1648, 64], [1652, 61], [1668, 59],
	[1676, 61], [1680, 63.5], [1700, 64], [1712, 59], [1720, 50], [1724, 42], [1725, 38]]
const MOUNT_PX := [[1236, 600], [1320, 600], [1320, 668], [1322, 689], [1236, 689]]
## the handguard's outline across (mm from its middle, y 786): its top, the bevel and the side above the laser, the side, the
## bevel under it, its foot, and the right the same way back up
const HG_OCT := [Vector2(10.5, 26.6), Vector2(-10.5, 26.6), Vector2(-20.0, 16.0), Vector2(-23.0, 6.5), Vector2(-23.0, -15.5), Vector2(-12.0, -26.6),
	Vector2(12.0, -26.6), Vector2(23.0, -15.5), Vector2(23.0, 6.5), Vector2(20.0, 16.0)]
const ROW_A := [[527, 685], [722, 877], [914, 1068]]
const ROW_B := [[520, 630], [668, 740], [776, 880], [920, 1024]]
## the rows of slots through its faces: [the face's corners (HG_OCT; the first the one they are measured from), how far
## across the face the slots run (0 that corner, 1 the other), the pixel x each slot runs between]
const HG_ROWS := [[1, 2, Vector2(0.336, 0.849), ROW_A], [0, 9, Vector2(0.336, 0.849), ROW_A], [2, 3, Vector2(0.337, 0.674), ROW_B], [9, 8, Vector2(0.337, 0.674), ROW_B],
	[4, 5, Vector2(0.103, 0.477), ROW_B], [7, 6, Vector2(0.103, 0.477), ROW_B]]

# ---------------- plates with holes ----------------
## the photograph's pixels as points
static func _pv(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Array in pts: out.push_back(Vector2(float(q[0]), float(q[1])))
	return out
## ...as the side plane's own (RaceArt.side's: -z across, y up)
static func _locv(p: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in p: out.push_back(Vector2(-zp(q.x), yp(q.y)))
	return out
static func _ccw(p: PackedVector2Array) -> PackedVector2Array: return ArtKit._reversed(p) if ArtKit._area(p) < 0.0 else p
static func _scaled(p: PackedVector2Array, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in p: out.push_back(q * s)
	return out
## an outline's corner ways out (as ArtKit.extrude works them out: half-way between its two sides, long enough that a move
## along it keeps the sides parallel); the outline counter-clockwise
static func _corners(P: PackedVector2Array) -> PackedVector2Array:
	var M := P.size(); var n2 := PackedVector2Array()
	for j in M:
		var a := P[(j - 1 + M) % M]; var b := P[j]; var c := P[(j + 1) % M]
		var e1 := (b - a).normalized(); var e2 := (c - b).normalized()
		var o1 := Vector2(e1.y, -e1.x); var o2 := Vector2(e2.y, -e2.x); var o := o1 + o2
		if o.length_squared() < 1e-8: o = o1
		o = o.normalized(); n2.push_back(o / maxf(0.35, o.dot(o1)))
	return n2
## a hole's wall through a plate (hz half its depth; the hole's outline counter-clockwise, hn its corners' ways out of it,
## into the plate), its edges rounded into the faces by bevel
static func _hole_wall(k: ArtKit, H: PackedVector2Array, hn: PackedVector2Array, hz: float, bevel: float, steps: int) -> void:
	var st := maxi(1, steps) if bevel > 0.0 else 0
	var phis: Array[float] = []
	if st == 0: phis = [0.0]
	else:
		for i in st + 1: phis.push_back(PI * 0.5 * float(i) / st)
	var order: Array = []
	for i in range(phis.size() - 1, -1, -1): order.push_back([-1.0, phis[i]])
	for i in phis.size(): order.push_back([1.0, phis[i]])
	var rings: Array = []; var N: Array = []
	for o: Array in order:
		var sgn: float = o[0]; var phi: float = o[1]
		var grow := bevel * (1.0 - cos(phi)); var z := sgn * (hz - bevel + bevel * sin(phi))
		var ring := PackedVector3Array(); var nr := PackedVector3Array()
		for j in H.size():
			var q := H[j] + hn[j] * grow; ring.push_back(Vector3(q.x, q.y, z))
			var on := hn[j].normalized(); nr.push_back(Vector3(-on.x * cos(phi), -on.y * cos(phi), sgn * sin(phi)).normalized())
		rings.push_back(ring); N.push_back(nr)
	k.grid(rings, true, true, N)
## the two halves of an outline either side of the line x = cx
static func _halves(p: PackedVector2Array, cx: float) -> Array:
	var big := 1e6; var out: Array = []
	out.append_array(Geometry2D.intersect_polygons(p, PackedVector2Array([Vector2(-big, -big), Vector2(cx, -big), Vector2(cx, big), Vector2(-big, big)])))
	out.append_array(Geometry2D.intersect_polygons(p, PackedVector2Array([Vector2(cx, -big), Vector2(big, -big), Vector2(big, big), Vector2(cx, big)])))
	return out
## a flat plate in its own frame (x across, y up, its faces toward +-z, depth thick): its outline and the holes through it
## (each inside it), the outline's edges rounded by bevel, the holes' by hbevel. Its faces are cut by a line down through
## each hole into pieces that have none, for Godot to cut into triangles: they meet edge to edge, so the face shows no seam
static func _plate(k: ArtKit, outer: PackedVector2Array, holes: Array, depth: float, bevel := 0.0, hbevel := 0.0, steps := 2) -> void:
	var P := _ccw(outer); var hz := depth * 0.5
	k.extrude(P, depth, bevel, steps, false, false)
	var n2 := _corners(P); var face := PackedVector2Array()
	for j in P.size(): face.push_back((P[j] - n2[j] * bevel) * 1000.0)   # (cut in millimetres: Godot's cutting rounds to its own grid)
	var opened: Array = []
	for h0: PackedVector2Array in holes:
		var H := _ccw(h0); var hn := _corners(H)
		_hole_wall(k, H, hn, hz, hbevel, steps)
		var o := PackedVector2Array()
		for j in H.size(): o.push_back((H[j] + hn[j] * hbevel) * 1000.0)
		opened.push_back(o)
	var pieces: Array = [face]
	for o: PackedVector2Array in opened:
		var cx := 0.0
		for q in o: cx += q.x
		cx /= float(o.size())
		var nxt: Array = []
		for pc: PackedVector2Array in pieces:
			var lo := INF; var hi := -INF
			for q in pc: lo = minf(lo, q.x); hi = maxf(hi, q.x)
			if cx <= lo or cx >= hi: nxt.push_back(pc); continue
			for half: PackedVector2Array in _halves(pc, cx): nxt.append_array(Geometry2D.clip_polygons(half, o))
		pieces = nxt
	for pc0: PackedVector2Array in pieces:
		var pc := _scaled(pc0, 0.001)
		var tri := Geometry2D.triangulate_polygon(pc)
		if tri.is_empty():   # (Godot could not: a fan from its first corner)
			for i in range(1, pc.size() - 1): tri.append_array(PackedInt32Array([0, i, i + 1]))
		for side: float in [-1.0, 1.0]:
			var o := k.vs.size()
			for q in pc: k._v(Vector3(q.x, q.y, side * hz), Vector3(0.0, 0.0, side))
			for i in range(0, tri.size(), 3): k._tri(o + tri[i], o + tri[i + 1], o + tri[i + 2])
## a plate side-on (its outline and holes in the photograph's pixels), hw either side of x
static func _side_plate(k: ArtKit, outer: PackedVector2Array, holes: Array, hw: float, bevel := 0.0, hbevel := 0.0, x := 0.0) -> void:
	k.at(Vector3(x, 0.0, 0.0), Vector3(0.0, PI / 2.0, 0.0))
	var hl: Array = []
	for h: PackedVector2Array in holes: hl.push_back(_locv(h))
	_plate(k, _locv(outer), hl, hw * 2.0, bevel, hbevel); k.pop()
## an outline side-on (the photograph's pixels) made a slab across the toy, hw either side of the middle (at x)
static func _slab(k: ArtKit, pts: Array, hw: float, bevel := 0.0015, x := 0.0) -> void: BottleArt._side(k, _px(pts), hw * 2.0, bevel, x)
## a slot with round ends along x from x0 to x1, its middle line at y, r half its width (an outline, counter-clockwise)
static func _stadium(x0: float, x1: float, y: float, r: float, n := 8) -> PackedVector2Array:
	var out := PackedVector2Array(); var a := minf(x0, x1) + r; var b := maxf(x0, x1) - r
	for i in n + 1: var t := -PI * 0.5 + PI * float(i) / n; out.push_back(Vector2(b + cos(t) * r, y + sin(t) * r))
	for i in n + 1: var t := PI * 0.5 + PI * float(i) / n; out.push_back(Vector2(a + cos(t) * r, y + sin(t) * r))
	return out
## ...a round hole
static func _round(c: Vector2, r: float, n := 16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n: var t := TAU * float(i) / n; out.push_back(c + Vector2(cos(t), sin(t)) * r)
	return out

# ---------------- small parts ----------------
## a cap screw sunk in a face whose way out is d: the dark of its hole, its round head, the hex socket in it
static func _cap_screw(k: ArtKit, p: Vector3, d: Vector3, r := 0.0040, col := C_STEEL) -> void:
	k.paint(C_DARK, 0.0, 0.9, DARK); BottleArt._along(k, p - d * 0.0004, d); k.cyl(r * 1.18, r * 1.18, 0.0005, 18); BottleArt._done(k)
	k.paint(col, 1.0, 0.35, STEEL); BottleArt._along(k, p - d * 0.0002, d); k.cyl(r, r * 0.92, 0.0012, 18); BottleArt._done(k)
	k.dome(p + d * 0.0010, d, r * 0.92, r * 0.25, 12)
	k.paint(C_DARK, 0.0, 0.9, DARK); BottleArt._along(k, p + d * 0.0013, d); k.cyl(r * 0.42, r * 0.42, 0.0004, 6, true, false); BottleArt._done(k)
## a pin's round end in a face (its way out d), standing proud of it a little
static func _pin(k: ArtKit, p: Vector3, d: Vector3, r: float, col: Color, pat := STEEL) -> void:
	k.paint(col, 1.0 if pat == STEEL or pat == ALU else 0.0, 0.35, pat); BottleArt._along(k, p - d * 0.0004, d); k.cyl(r, r, 0.0008, 18); BottleArt._done(k)
	k.dome(p + d * 0.0004, d, r, r * 0.18, 10)
## a knob with ridges round it: about the axis d from p, r its radius, h long, n ridges deep deep; its end flat with a
## chamfer round it
static func _ridged(k: ArtKit, p: Vector3, d: Vector3, r: float, h: float, n := 30, deep := 0.0005) -> void:
	var shape := PackedVector2Array()
	for i in n * 2: var a := TAU * float(i) / (n * 2); shape.push_back(Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r - deep))
	var dn := d.normalized(); var up := Vector3.UP if absf(dn.y) < 0.9 else Vector3.RIGHT
	k.sweep(PackedVector3Array([p, p + dn * (h - 0.0006)]), shape, Vector2.ONE, up, false, true)
	BottleArt._along(k, p + dn * (h - 0.0006), dn); k.cyl(r - deep, r - deep - 0.0006, 0.0006, 32); BottleArt._done(k)
## a rail's teeth along z from z0 to z1 (pitch apart, each long), standing h up from y (down if down), hw half their width,
## their tops chamfered
static func _teeth(k: ArtKit, z0: float, z1: float, y: float, h: float, hw: float, pitch: float, long: float, down := false) -> void:
	var s := -1.0 if down else 1.0; var c := minf(0.0012, h * 0.4)
	var prof := PackedVector2Array([Vector2(-hw, y), Vector2(hw, y), Vector2(hw, y + s * (h - c)), Vector2(hw - c, y + s * h), Vector2(-hw + c, y + s * h),
		Vector2(-hw, y + s * (h - c))])
	var n := int(floor((z1 - z0 - long) / pitch)) + 1; var start := (z0 + z1) * 0.5 - (n - 1) * pitch * 0.5
	for i in n: k.at(Vector3(0.0, 0.0, start + i * pitch)); k.extrude(prof, long, 0.0004, 1); k.pop()

# ---------------- the shapes ----------------
## the muzzle: brass, turned; its front ring (a groove round it) with a lens in its face; a glass sleeve behind it between
## two brass rods (a frosted light and the dark of the bore seen in it); a narrower ring, the body, its back stepped down
## onto the barrel
static func muzzle(k: ArtKit) -> void:
	k.paint(C_BRASS, 1.0, 0.24, BRASS)
	var b := zp(413.0); var d := func(px: float) -> float: return (413.0 - px) * S
	M4Art.bore(k, b, [[0.0106, 0.0], [0.0136, 0.0], [0.0141, 0.0005], [0.0141, d.call(376.0)], [0.0176, d.call(367.0)], [0.0176, d.call(281.0)], [0.0173, d.call(280.0)],
		[0.0173, d.call(278.5)], [0.0176, d.call(277.5)], [0.0176, d.call(272.0) - 0.0005], [0.0170, d.call(272.0)], [0.0160, d.call(272.0)], [0.0160, d.call(243.0) - 0.0004],
		[0.0154, d.call(243.0)], [0.0092, d.call(243.0)]], 48, BORE_Y)
	var f := zp(205.0); var e := func(px: float) -> float: return (205.0 - px) * S
	M4Art.bore(k, f, [[0.0092, 0.0], [0.0156, 0.0], [0.0161, 0.0005], [0.0161, e.call(192.0)], [0.0155, e.call(191.0)], [0.0155, e.call(189.0)], [0.0161, e.call(188.0)],
		[0.0161, e.call(157.0) - 0.0004], [0.0152, e.call(155.0)], [0.0136, e.call(155.0)], [0.0128, e.call(158.0)]], 48, BORE_Y)
	for sy: float in [-1.0, 1.0]:   # (the rods)
		k.tube(PackedVector3Array([Vector3(0.0, BORE_Y + sy * 0.0128, zp(245.0)), Vector3(0.0, BORE_Y + sy * 0.0128, zp(203.0))]), 0.0010, 12, true)
	# the lens in its face: frosted, rings in it
	k.paint(C_FROST, 0.0, 0.3, GLASS, 1)
	M4Art.bore(k, zp(158.0), [[0.0128, 0.0], [0.0095, 0.0005], [0.0, 0.0008]], 40, BORE_Y)
	# in the sleeve: the frosted light at its front, the bore's dark at its back
	k.paint(C_FROST, 0.0, 0.55, PLAIN); M4Art.bore(k, zp(234.0), [[0.0104, 0.0], [0.0104, (234.0 - 205.0) * S]], 32, BORE_Y)
	k.paint(C_DARK, 0.0, 0.6, DARK); M4Art.bore(k, zp(244.0), [[0.0104, 0.0], [0.0104, (244.0 - 233.5) * S]], 32, BORE_Y)
## the barrel: black steel, from the receiver into the muzzle
static func barrel(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.6, 0.45, ANOD); M4Art.bore(k, zp(1090.0), [[0.0110, 0.0], [0.0110, (1090.0 - 405.0) * S]], 32, BORE_Y)
## a face of the handguard (its corners a and b, in mm from its middle): a plate HG_T thick in from its outline, its slots
## through it (tr: how far across the face they run, rows: the pixel x each runs between)
static func _hg_face(k: ArtKit, a: Vector2, b: Vector2, tr: Vector2, rows: Array) -> void:
	var A := a * 0.001; var B := b * 0.001; var L := A.distance_to(B); var e := (B - A) / L
	var n := _out(a, b); var O := (A + B) * 0.5 - n * (HG_T * 0.5)
	k.push(Transform3D(Basis(Vector3(0.0, 0.0, 1.0), Vector3(e.x, e.y, 0.0), Vector3(n.x, n.y, 0.0)), Vector3(O.x, HG_Y + O.y, 0.0)))
	var outer := PackedVector2Array([Vector2(HG_Z.y, -L * 0.5), Vector2(HG_Z.z, -L * 0.5), Vector2(HG_Z.z, L * 0.5), Vector2(HG_Z.y, L * 0.5)])
	var holes: Array = []
	if not rows.is_empty():
		var vc := ((tr.x + tr.y) * 0.5 - 0.5) * L; var r := (tr.y - tr.x) * L * 0.5
		for q: Array in rows: holes.push_back(_stadium(zp(float(q[0])), zp(float(q[1])), vc, r))
	_plate(k, outer, holes, HG_T, 0.0, 0.00035, 1)
	k.pop()
## the way out of the handguard's face from a to b (mm from its middle)
static func _out(a: Vector2, b: Vector2) -> Vector2:
	var e := (b - a).normalized(); var n := Vector2(e.y, -e.x)
	return -n if n.dot(a + b) < 0.0 else n
## the handguard: black anodised, its faces and the slots through them, filled inside where two faces meet; its front (a
## chamfer round it) and its back; the rail along its top; the boss on its left with its screw; the copper rail under
## its front
static func handguard(k: ArtKit) -> void:
	k.paint(C_ANOD, 0.35, 0.42, ANOD)
	for q: Array in HG_ROWS: _hg_face(k, HG_OCT[q[0]], HG_OCT[q[1]], q[2], q[3])
	for q: Array in [[0, 1], [3, 4], [5, 6], [8, 7]]: _hg_face(k, HG_OCT[q[0]], HG_OCT[q[1]], Vector2.ZERO, [])
	var m := HG_OCT.size(); var nrm: Array = []   # (face i: corners i and i + 1)
	for i in m: nrm.push_back(_out(HG_OCT[i], HG_OCT[(i + 1) % m]))
	for i in m:   # (inside, where two faces meet)
		var p: Vector2 = HG_OCT[i] * 0.001; var na: Vector2 = nrm[(i - 1 + m) % m]; var nb: Vector2 = nrm[i]
		var a := p - na * HG_T; var c := p - nb * HG_T; var nn := -(na + nb).normalized()
		k.quad(Vector3(a.x, HG_Y + a.y, HG_Z.y), Vector3(c.x, HG_Y + c.y, HG_Z.y), Vector3(c.x, HG_Y + c.y, HG_Z.z), Vector3(a.x, HG_Y + a.y, HG_Z.z), Vector3(nn.x, nn.y, 0.0))
	var ring := func(d: float, z: float) -> PackedVector3Array:   # (its outline d in from its faces, at z)
		var out := PackedVector3Array()
		for i in m:
			var p: Vector2 = HG_OCT[i] * 0.001; var na: Vector2 = nrm[(i - 1 + m) % m]; var nb: Vector2 = nrm[i]
			var q := p - (na + nb) / (1.0 + na.dot(nb)) * d; out.push_back(Vector3(q.x, HG_Y + q.y, z))
		return out
	var o0: PackedVector3Array = ring.call(0.0, HG_Z.y); var o1: PackedVector3Array = ring.call(0.0016, HG_Z.x); var i1: PackedVector3Array = ring.call(HG_T, HG_Z.x)
	var i0: PackedVector3Array = ring.call(HG_T, HG_Z.y); var bo: PackedVector3Array = ring.call(0.0, HG_Z.z); var bi: PackedVector3Array = ring.call(HG_T, HG_Z.z)
	for i in m:
		var j := (i + 1) % m; var n: Vector2 = nrm[i]
		k.quad(o0[i], o0[j], o1[j], o1[i], Vector3(n.x * (HG_Z.y - HG_Z.x), n.y * (HG_Z.y - HG_Z.x), -0.0016).normalized())
		k.quad(o1[i], o1[j], i1[j], i1[i], Vector3(0.0, 0.0, -1.0)); k.quad(i1[i], i1[j], i0[j], i0[i], Vector3(-n.x, -n.y, 0.0))
		k.quad(bo[i], bo[j], bi[j], bi[i], Vector3(0.0, 0.0, 1.0))
	_teeth(k, zp(486.0), zp(1078.0), HG_Y + 0.0266, 0.0029, 0.0104, 0.010, 0.0074)
	# the boss on its left (chamfered), its cap screw
	k.paint(C_ANOD, 0.35, 0.42, ANOD); k.rbox(Vector3(0.0036, (835.0 - 766.0) * S, (577.0 - 492.0) * S), Vector3(-0.0230 - 0.0010, yp(800.5), zp(534.5)), 0.0012, 1)
	_cap_screw(k, p3(526.0, 800.0, -0.0248), Vector3.LEFT, 0.0042, C_ANOD)
	# the copper rail under its front: its body, its teeth down, its front end cut back
	k.paint(C_COPPER, 1.0, 0.45, COPPER)
	k.rbox(Vector3(0.0210, yp(869.0) - yp(891.0), zp(726.0) - zp(476.0)), Vector3(0.0, (yp(869.0) + yp(891.0)) * 0.5, (zp(476.0) + zp(726.0)) * 0.5), 0.0010, 1)
	_teeth(k, zp(480.0), zp(724.0), yp(890.5), 0.0036, 0.0106, 0.0080, 0.0054, true)
## the heatsink in front of the laser (copper, bead-blasted): a round core, a square block at its front, square fins along
## it (their corners cut), a plate at its back; the beam's window in its front
static func heatsink(k: ArtKit) -> void:
	k.paint(C_COPPER, 1.0, 0.42, COPPER)
	M4Art.bore(k, zp(805.0), [[0.0095, 0.0], [0.0095, (805.0 - 577.0) * S]], 28, LY, LX)
	var h := 0.0122; var c := 0.0030
	var sq := PackedVector2Array([Vector2(h - c, -h), Vector2(h, -h + c), Vector2(h, h - c), Vector2(h - c, h), Vector2(-h + c, h), Vector2(-h, h - c), Vector2(-h, -h + c), Vector2(-h + c, -h)])
	var plates: Array = [[577.0, 600.0]]
	for i in 9: plates.push_back([607.0 + 21.4 * i, 618.0 + 21.4 * i])
	plates.push_back([794.0, 805.0])
	for q: Array in plates:
		k.at(Vector3(LX, LY, (zp(float(q[0])) + zp(float(q[1]))) * 0.5)); k.extrude(sq, (float(q[1]) - float(q[0])) * S, 0.0005, 1); k.pop()
	k.paint(C_DARK, 0.0, 0.8, DARK); M4Art.bore(k, zp(577.0) + 0.0003, [[0.0048, 0.0], [0.0048, 0.0004]], 24, LY, LX)
	k.paint(C_GREEN, 0.0, 0.2, LED, 0, 1.0); M4Art.bore(k, zp(577.0) - 0.0001, [[0.0030, 0.0], [0.0022, 0.0003], [0.0, 0.0005]], 20, LY, LX)
## the laser module behind the heatsink, round its axis: its black head (the lens in its face, green glints), ribbed, the
## brass band with the green light in its left side, the black tail, the knurled brass ring, the brass ring at its back and
## the boot the wires come out of
static func laser(k: ArtKit) -> void:
	var d := func(back: float, px: float) -> float: return (back - px) * S
	k.paint(C_RUBBER, 0.0, 0.7, RUBBER); M4Art.bore(k, zp(1176.0), [[0.0, 0.0], [0.0060, 0.0], [0.0085, 0.0012], [0.0090, d.call(1176.0, 1166.0)]], 24, LY, LX)
	k.paint(C_BRASS, 1.0, 0.22, BRASS)
	M4Art.bore(k, zp(1166.0), [[0.0090, 0.0], [0.0128, 0.0], [0.0134, 0.0006], [0.0134, d.call(1166.0, 1153.0)], [0.0128, d.call(1166.0, 1152.0)]], 40, LY, LX)
	k.paint(C_BRASS, 1.0, 0.3, KNURL, 0)
	M4Art.bore(k, zp(1152.0), [[0.0128, 0.0], [0.0141, 0.0006], [0.0141, d.call(1152.0, 1113.0)], [0.0134, d.call(1152.0, 1112.0)]], 48, LY, LX)
	k.paint(C_ANOD, 0.35, 0.4, ANOD)
	M4Art.bore(k, zp(1112.0), [[0.0124, 0.0], [0.0129, 0.0004], [0.0129, d.call(1112.0, 996.0)], [0.0124, d.call(1112.0, 995.0)]], 40, LY, LX)
	k.paint(C_BRASS, 1.0, 0.22, BRASS)
	M4Art.bore(k, zp(995.0), [[0.0134, 0.0], [0.0145, 0.0005], [0.0145, d.call(995.0, 931.0)], [0.0136, d.call(995.0, 930.0)]], 48, LY, LX)
	k.paint(C_ANOD, 0.35, 0.4, ANOD)
	var prof: Array = [[0.0125, 0.0]]
	for i in 8:   # (the ribs: eight grooves)
		var g0 := 1.5 + i * 9.3; prof.append_array([[0.0136, (g0 + 0.6) * S], [0.0136, (g0 + 5.2) * S], [0.0125, (g0 + 5.8) * S], [0.0125, (g0 + 9.3) * S]])
	prof.append_array([[0.0136, d.call(930.0, 855.0)], [0.0136, d.call(930.0, 812.0)], [0.0130, d.call(930.0, 807.5)], [0.0116, d.call(930.0, 805.0)], [0.0090, d.call(930.0, 805.0)]])
	M4Art.bore(k, zp(930.0), prof, 40, LY, LX)
	k.paint(C_GREEN, 0.0, 0.1, LED, 0, 0.5); M4Art.bore(k, zp(805.0) - 0.0001, [[0.0090, 0.0], [0.0060, 0.0005], [0.0, 0.0008]], 28, LY, LX)
	# the light in the brass band: its dark bezel, the green lens proud of it
	var led := Vector3(LX - 0.0145, LY, zp(964.0))
	k.paint(C_DARK, 0.2, 0.5, DARK); BottleArt._along(k, led + Vector3(0.0007, 0.0, 0.0), Vector3.LEFT); k.cyl(0.0035, 0.0033, 0.0009, 24); BottleArt._done(k)
	k.paint(C_GREEN, 0.0, 0.1, LED, 0, 1.0); k.dome(led + Vector3(-0.0001, 0.0, 0.0), Vector3.LEFT, 0.0024, 0.0012, 16)
## a cable tie round the laser and the handguard at zc (pixel x), w wide; tilt: how far forward (pixels) it is drawn
## where it goes round the handguard (the film's front one is pulled forward through the handguard's slots)
static func _tie(k: ArtKit, zc: float, w: float, tilt := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 48: var t := TAU * float(i) / 48.0; pts.push_back(Vector2(LX, LY) + Vector2(cos(t), sin(t)) * 0.0137)
	var m := HG_OCT.size()
	for i in m:   # (the handguard's corners, the tie's thickness out from them)
		var p: Vector2 = HG_OCT[i] * 0.001; var na := _out(HG_OCT[(i - 1 + m) % m], HG_OCT[i]); var nb := _out(HG_OCT[i], HG_OCT[(i + 1) % m])
		var q := p + (na + nb) / (1.0 + na.dot(nb)) * 0.0007; pts.push_back(Vector2(q.x, HG_Y + q.y))
	var hull := Geometry2D.convex_hull(pts)
	if hull.size() > 1 and hull[0].is_equal_approx(hull[hull.size() - 1]): hull.remove_at(hull.size() - 1)
	var path := PackedVector3Array()
	for p in hull: path.push_back(Vector3(p.x, p.y, zp(zc - tilt * smoothstep(-0.028, -0.012, p.x))))
	k.sweep(path, ArtKit.rrect(0.0012, w, 0.0005, 1), Vector2.ONE, Vector3(0.0, 0.0, 1.0), true, false, true, 0.0, PackedFloat32Array(), true)
## the cable ties that hold the laser on: two round it and the handguard (the front one pulled forward round the handguard),
## their heads on the laser's top
static func ties(k: ArtKit) -> void:
	k.paint(C_POLY, 0.0, 0.5, POLY)
	_tie(k, 1001.0, 0.0066, 46.0); _tie(k, 1077.0, 0.0062)
	for q: Vector3 in [Vector3(997.0, 744.5, -0.0300), Vector3(1072.0, 741.0, -0.0292)]:   # (the heads)
		k.toward(p3(q.x, q.y, q.z), Vector3(0.0, 0.0, -1.0), Vector3(0.45, 1.0, 0.0)); k.rbox(Vector3(0.0058, 0.0052, 0.0072), Vector3.ZERO, 0.0010, 1); k.pop()
## the switch box on the rail (its button, its clamp), the silver tape from it down to the laser
static func switch(k: ArtKit) -> void:
	k.paint(C_POLY, 0.0, 0.45, POLY)
	k.rbox(Vector3(0.0180, (692.0 - 665.0) * S, (1063.0 - 986.0) * S), Vector3(0.0, yp(678.5), zp(1024.5)), 0.0020, 2)
	k.rbox(Vector3(0.0230, 0.0034, 0.0200), Vector3(0.0, yp(694.0) + 0.0003, zp(1024.5)), 0.0008, 1)
	k.paint(C_RUBBER, 0.0, 0.75, RUBBER); k.rbox(Vector3(0.0090, 0.0034, (1038.0 - 1007.0) * S), Vector3(0.0, yp(662.0), zp(1022.5)), 0.0016, 2)
	k.paint(Color("c3c6ca"), 0.45, 0.48, ALU)
	var path := PackedVector3Array([Vector3(-0.0093, 0.1010, 0.0), Vector3(-0.0120, 0.0975, 0.0), Vector3(-0.0152, 0.0925, 0.0), Vector3(-0.0196, 0.0860, 0.0),
		Vector3(-0.0236, 0.0802, 0.0), Vector3(-0.0266, 0.0770, 0.0)])
	for i in path.size(): path[i].z = zp(1068.5)
	k.sweep(ArtKit.spline(Array(path), 3), ArtKit.rrect(0.0006, (1084.0 - 1053.0) * S, 0.0002, 1), Vector2.ONE, Vector3(0.0, 0.0, 1.0), true, true)
## a wire along points (pixel x, pixel y, x), r thick
static func _wire(k: ArtKit, pts: Array, r := 0.0011) -> PackedVector3Array:
	var ps: Array = []
	for q: Array in pts: ps.push_back(p3(float(q[0]), float(q[1]), float(q[2])))
	var path := ArtKit.spline(ps, 6); k.tube(path, r, 10, true)
	return path
## the wires: a red and black pair twisted from the switch box down the receiver to the laser's back, a red one from the box
## to the laser's front, a red and a black one from the laser's back down to the bracket
static func wires(k: ArtKit) -> void:
	var w1: Array = []
	for q: Array in [[1062, 686, -0.0085], [1100, 703, -0.0142], [1150, 722, -0.0141], [1190, 730, -0.0141], [1218, 748, -0.0146], [1222, 778, -0.0162], [1205, 798, -0.0240],
			[1172, 801, -0.0330]]:
		w1.push_back(p3(float(q[0]), float(q[1]), float(q[2])))
	var path := ArtKit.spline(w1, 8); var a := PackedVector3Array(); var b := PackedVector3Array()
	for i in path.size():
		var t := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized(); var s := t.cross(Vector3.RIGHT)
		if s.length() < 0.2: s = t.cross(Vector3.UP)
		s = s.normalized().rotated(t, i * 0.45) * 0.00105
		a.push_back(path[i] + s); b.push_back(path[i] - s)
	k.paint(C_RED, 0.0, 0.3, WIRE); k.tube(a, 0.0010, 10, true)
	k.paint(C_WIRE, 0.0, 0.3, WIRE); k.tube(b, 0.0010, 10, true)
	k.paint(C_RED, 0.0, 0.3, WIRE)
	_wire(k, [[988, 688, -0.0085], [976, 710, -0.0150], [980, 735, -0.0215], [992, 754, -0.0290], [1012, 753, -0.0318], [1045, 752, -0.0322], [1075, 747, -0.0300],
		[1110, 738, -0.0230], [1150, 731, -0.0165]])
	_wire(k, [[1170, 806, -0.0355], [1210, 808, -0.0300], [1250, 820, -0.0215], [1265, 845, -0.0175], [1267, 880, -0.0160], [1266, 930, -0.0160], [1265, 990, -0.0160]])
	k.paint(C_WIRE, 0.0, 0.3, WIRE)
	_wire(k, [[1170, 812, -0.0362], [1205, 814, -0.0310], [1240, 830, -0.0230], [1255, 855, -0.0182], [1258, 900, -0.0160], [1258, 940, -0.0160]])
	k.paint(C_POLY, 0.0, 0.5, POLY); k.rbox(Vector3(0.0034, 0.0040, 0.0060), p3(1170.0, 742.0, -0.0150), 0.0008, 1)   # (a little tie on the pair)
## the upper receiver: black, the rail on its top (slots across it, plain at its back), a raised pad on its left, the port
## on its right; the charging handle at its back, its latch on the left
static func upper(k: ArtKit) -> void:
	k.paint(C_ANOD, 0.35, 0.40, ANOD)
	_slab(k, UPPER_PX, 0.0125, 0.0022)
	var top := yp(705.0)
	k.rbox(Vector3(0.0212, 0.0016, zp(1700.0) - zp(1086.0)), Vector3(0.0, top + 0.0008, (zp(1086.0) + zp(1700.0)) * 0.5), 0.0004, 1)
	_teeth(k, zp(1086.0), zp(1600.0), top + 0.0015, 0.0020, 0.0105, 0.010, 0.0060)
	k.rbox(Vector3(0.0210, 0.0020, zp(1700.0) - zp(1602.0)), Vector3(0.0, top + 0.0024, (zp(1602.0) + zp(1700.0)) * 0.5), 0.0006, 1)
	k.rbox(Vector3(0.0012, (774.0 - 733.0) * S, (1311.0 - 1230.0) * S), Vector3(-0.0128, yp(753.5), zp(1270.5)), 0.0005, 1)
	k.paint(C_DARK, 0.0, 0.85, DARK); k.rbox(Vector3(0.0008, 0.0118, 0.0420), Vector3(0.0127, yp(768.0), zp(1515.0)), 0.0004, 1)
	k.paint(C_ANOD, 0.35, 0.40, ANOD); _slab(k, CH_PX, 0.0172, 0.0018)
	k.rbox(Vector3(0.0034, 0.0052, 0.0150), Vector3(-0.0186, yp(726.0), zp(1688.0)), 0.0012, 2)
## the lower receiver at the front: black, the magazine well (the dark of its mouth), its raised panel, the bar across it,
## a silver screw at its front
static func lower(k: ArtKit) -> void:
	k.paint(C_ANOD, 0.35, 0.40, ANOD)
	_slab(k, LOWER_PX, 0.0145, 0.0020); _slab(k, PANEL_PX, 0.0153, 0.0008)
	k.rbox(Vector3(0.0310, (930.0 - 907.0) * S, (1432.0 - 1323.0) * S), Vector3(0.0, yp(918.5), zp(1377.5)), 0.0009, 1)
	_cap_screw(k, p3(1175.0, 876.0, -0.0145), Vector3.LEFT, 0.0030, C_ALU)
	var y0 := func(px: float) -> float: return yp(1026.0 + (px - 1160.0) / 246.0 * 48.0) - 0.0002   # (the well's slanting foot)
	var nn := Vector3(0.0, -246.0, 48.0).normalized()
	k.paint(C_DARK, 0.0, 0.9, DARK)
	k.quad(Vector3(-0.0118, y0.call(1166.0), zp(1166.0)), Vector3(0.0118, y0.call(1166.0), zp(1166.0)), Vector3(0.0118, y0.call(1357.0), zp(1357.0)),
		Vector3(-0.0118, y0.call(1357.0), zp(1357.0)), nn)
## the bolt catch on the lower's left (about its pin): its ridged paddle up top
static func bolt_catch(k: ArtKit) -> void:
	k.push(Transform3D(Basis.IDENTITY, -BOLT_AT))
	k.paint(C_ANOD, 0.35, 0.45, ANOD); _slab(k, BOLT_PX, 0.0017, 0.0007, -0.0162)
	for i in 5: k.rbox(Vector3(0.0009, 0.0008, 0.0080), p3(1422.5, 812.0 + 6.0 * i, -0.0183), 0.0003, 1)
	k.pop()
## the lower receiver behind: raw aluminium, brushed; the tower at its back wider; its pins, the selector's bumps, the
## selector, its mark; the trigger guard
static func silver(k: ArtKit) -> void:
	k.paint(C_ALU, 1.0, 0.30, ALU)
	var out := _pv(SILVER_PX)
	for q: Array in [[Rect2(1400, 700, 312, 400), 0.0125, 0.0020], [Rect2(1712, 700, 100, 400), 0.0160, 0.0034]]:
		var r: Rect2 = q[0]
		for pc: PackedVector2Array in Geometry2D.intersect_polygons(out, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])):
			_side_plate(k, pc, [], q[1], q[2])
	_slab(k, GUARD_F_PX, 0.0065, 0.0016); _slab(k, GUARD_R_PX, 0.0065, 0.0016)
	for sx: float in [-1.0, 1.0]:
		var d := Vector3(sx, 0.0, 0.0)
		_pin(k, p3(1675.0, 870.0, sx * 0.0125), d, 0.0032, C_STEEL); _pin(k, p3(1459.0, 902.0, sx * 0.0125), d, 0.0018, C_STEEL); _pin(k, p3(1522.0, 927.0, sx * 0.0125), d, 0.0018, C_STEEL)
	for q: Vector2 in [Vector2(1567, 898), Vector2(1652, 893)]:
		k.paint(C_ALU.lightened(0.1), 1.0, 0.15, ALU); k.dome(p3(q.x, q.y, -0.0125), Vector3.LEFT, 0.0028, 0.0016, 14)
	k.paint(C_DARK, 0.0, 0.8, DARK)
	for q: Array in [[1599, 873, 1613, 874], [1599, 883, 1613, 884], [1599, 873, 1600, 884], [1612, 873, 1613, 884]]:
		k.rbox(Vector3(0.0003, (float(q[3]) - float(q[1])) * S + 0.0003, (float(q[2]) - float(q[0])) * S + 0.0003), p3((float(q[0]) + float(q[2])) * 0.5, (float(q[1]) + float(q[3])) * 0.5, -0.0126), 0.0, 0)
	k.paint(C_ANOD, 0.3, 0.45, ANOD)
	BottleArt._along(k, p3(1605.0, 909.0, -0.0125), Vector3.LEFT); k.cyl(0.0056, 0.0054, 0.0016, 24); BottleArt._done(k)
	_slab(k, SELECTOR_PX, 0.0011, 0.0006, -0.0150)
	for i in 4: k.rbox(Vector3(0.0006, 0.0040, 0.0010), p3(1630.0 + 9.0 * i, 909.0, -0.0162), 0.0002, 1)
## the trigger (about its pivot): polished aluminium, curved
static func trigger(k: ArtKit) -> void:
	k.paint(C_ALU.lightened(0.05), 1.0, 0.2, ALU); k.push(Transform3D(Basis.IDENTITY, -TRIGGER_AT)); _slab(k, TRIGGER_PX, 0.0042, 0.0012); k.pop()
## the silver bracket on the lower's left (a sheet, a hole and a slot through it, its three screws)
static func bracket(k: ArtKit) -> void:
	k.paint(C_ALU, 1.0, 0.42, ALU)
	var slot := _pv([[1259, 918], [1271, 918], [1271, 974], [1259, 974]])
	var sl := PackedVector2Array()
	for i in 9: var t := PI + PI * float(i) / 8.0; sl.push_back(Vector2(1265.0 + cos(t) * 6.0, 918.0 + sin(t) * 6.0))
	for i in 9: var t := PI * float(i) / 8.0; sl.push_back(Vector2(1265.0 + cos(t) * 6.0, 974.0 + sin(t) * 6.0))
	slot = sl
	_side_plate(k, _pv(BRACKET_PX), [_round(Vector2(1211, 951), 10.0), slot], 0.0008, 0.0004, 0.0003, -0.0180)
	for q: Vector2 in [Vector2(1111, 880), Vector2(1232, 903), Vector2(1234, 980)]: _cap_screw(k, p3(q.x, q.y, -0.0188), Vector3.LEFT, 0.0036, C_ALU)
## the grip: black polymer, round-cornered across, its back leaning back (GRIP_SEC), its foot rounded; stippled on its sides
static func grip(k: ArtKit) -> void:
	k.paint(C_POLY, 0.0, 0.6, GRIP)
	var secs: Array = []
	for q: Array in GRIP_SEC:
		var f := zp(float(q[1])); var b := zp(float(q[2])); var a := lerpf(0.0150, 0.0142, clampf((float(q[0]) - 975.0) / 313.0, 0.0, 1.0))
		secs.push_back([Vector3(0.0, yp(float(q[0])), (f + b) * 0.5), Vector3(a, 0.0, 0.0), Vector3(0.0, 0.0, (b - f) * 0.5), 3.0])
	CapArt._loft(k, secs, 32, Vector2(0.0, 0.3))
## the buffer tube (raw aluminium, threaded where the nut is), its castle nut, the end plate behind the receiver and the
## knurled sling knob on its left
static func buffer(k: ArtKit) -> void:
	var by := yp(800.0)
	k.paint(C_ALU, 1.0, 0.26, ALU)
	var prof: Array = [[0.0140, 0.0], [0.01485, 0.0006], [0.01485, (1880.0 - 1825.0) * S]]
	for i in 6: var z0 := (1880.0 - 1825.0) * S + i * 0.0011; prof.append_array([[0.0142, z0 + 0.0004], [0.01485, z0 + 0.0008], [0.01485, z0 + 0.0011]])
	M4Art.bore(k, zp(1880.0), prof, 40, by)
	k.paint(C_BRONZE, 0.8, 0.45, STEEL)
	M4Art.bore(k, zp(1808.0), [[0.0148, 0.0], [0.0192, 0.0], [0.0200, 0.0008], [0.0200, (1808.0 - 1757.0) * S - 0.0008], [0.0192, (1808.0 - 1757.0) * S], [0.0148, (1808.0 - 1757.0) * S]], 40, by)
	k.paint(C_DARK, 0.0, 0.85, DARK)
	for i in 4:
		var a := PI * 0.25 + i * PI * 0.5; var d := Vector3(cos(a), sin(a), 0.0)
		k.toward(Vector3(0.0, by, zp(1806.0)) + d * 0.0192, Vector3(0.0, 0.0, 1.0), d); k.rbox(Vector3(0.0050, 0.0022, 0.0034), Vector3.ZERO, 0.0003, 1); k.pop()
	k.paint(C_ANOD, 0.3, 0.45, ANOD)
	k.rbox(Vector3(0.0330, (904.0 - 736.0) * S, (1792.0 - 1766.0) * S), Vector3(0.0, yp(820.0), zp(1779.0)), 0.0030, 2)
	k.paint(C_STEEL, 1.0, 0.4, STEEL); _ridged(k, Vector3(-0.0160, yp(878.0), zp(1806.0)), Vector3.LEFT, 0.0128, 0.0150, 36, 0.0006)
	k.paint(C_DARK, 0.0, 0.8, DARK); BottleArt._along(k, Vector3(-0.0312, yp(878.0), zp(1806.0)), Vector3.LEFT); k.cyl(0.0040, 0.0040, 0.0004, 16); BottleArt._done(k)
## the stock: black polymer; its top round the buffer tube, the strut down to its back, the back upright and the rubber pad,
## each its own width; the window through it, the slots in the strut and the back; the lever in the window; the sling
## slots, the strip and the sling hole in its top
static func stock(k: ArtKit) -> void:
	var out := _pv(STOCK_PX); var win := _pv(WINDOW_PX)
	k.paint(C_POLY, 0.0, 0.58, POLY)
	for q: Array in [[Rect2(1850, 700, 490, 150), 0.0220, 0.0070, []], [Rect2(1850, 850, 412, 62), 0.0170, 0.0040, []], [Rect2(2262, 850, 78, 62), 0.0200, 0.0050, []],
			[Rect2(1850, 912, 210, 300), 0.0155, 0.0040, []], [Rect2(2060, 912, 202, 300), 0.0110, 0.0034, [ARMSLOT_PX]], [Rect2(2262, 912, 78, 300), 0.0190, 0.0050, [REARSLOT_PX]]]:
		var r: Rect2 = q[0]; var holes: Array = []
		for h: Array in q[3]: holes.push_back(_pv(h))
		for pc: PackedVector2Array in Geometry2D.intersect_polygons(out, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])):
			for cut: PackedVector2Array in Geometry2D.clip_polygons(pc, win): _side_plate(k, cut, holes, q[1], q[2], 0.0010)
	k.paint(C_RUBBER, 0.0, 0.85, RUBBER)
	for pc: PackedVector2Array in Geometry2D.intersect_polygons(out, PackedVector2Array([Vector2(2340, 700), Vector2(2420, 700), Vector2(2420, 1200), Vector2(2340, 1200)])):
		_side_plate(k, pc, [], 0.0205, 0.0060)
	k.paint(C_POLY, 0.0, 0.5, POLY); _slab(k, LEVER_PX, 0.0075, 0.0018)
	for sx: float in [-1.0, 1.0]:
		k.paint(C_DARK, 0.0, 0.9, DARK)
		for q: Vector2 in [Vector2(1965, 2043), Vector2(2215, 2293)]:
			k.at(Vector3(sx * 0.0221, yp(830.5), zp((q.x + q.y) * 0.5)), Vector3(0.0, PI / 2.0, 0.0)); k.extrude(ArtKit.rrect((q.y - q.x) * S, 17.0 * S, 8.0 * S, 3), 0.0004, 0.0, 0); k.pop()
		BottleArt._along(k, p3(2271.0, 900.0, sx * 0.0219), Vector3(sx, 0.0, 0.0)); k.cyl(0.0034, 0.0034, 0.0004, 16); BottleArt._done(k)
		k.paint(C_POLY, 0.0, 0.5, POLY); k.rbox(Vector3(0.0008, (834.0 - 825.0) * S, (2200.0 - 2062.0) * S), Vector3(sx * 0.0221, yp(829.5), zp(2131.0)), 0.0003, 1)
## the scope: satin black; its objective bell, the tube, the eyepiece and its rubber; the saddle, the turret on top, the
## windage knob on the left (its coin slot), the knob for the reticle's light (its marks); the lenses
static func scope(k: ArtKit) -> void:
	k.paint(C_SCOPE, 0.25, 0.36, ANOD)
	var prof: Array = [[36.0 * S, (1725.0 - 1721.0) * S]]
	for i in range(SCOPE_PROF.size() - 1, -1, -1): var q: Array = SCOPE_PROF[i]; prof.push_back([float(q[1]) * S, (1725.0 - float(q[0])) * S])
	prof.push_back([44.0 * S, (1725.0 - 1099.0) * S]); prof.push_back([44.0 * S, (1725.0 - 1108.0) * S])
	M4Art.bore(k, zp(1725.0), prof, 56, SC_Y, 0.0, 0.0, TAU, false)
	k.paint(C_RUBBER, 0.0, 0.8, RUBBER)
	for i in 4: M4Art.bore(k, zp(1716.0 - 4.5 * i), [[59.0 * S - i * 0.0009, 0.0], [61.0 * S - i * 0.0009, 0.0006], [61.0 * S - i * 0.0009, 0.0010], [59.0 * S - i * 0.0009, 0.0014]], 48, SC_Y)
	k.paint(Color("0b0d12"), 0.0, 0.05, GLASS, 0)
	M4Art.bore(k, zp(1108.0), [[0.0, -0.0009], [30.0 * S, -0.0005], [44.0 * S, 0.0]], 40, SC_Y)
	M4Art.bore(k, zp(1721.0) + 0.0009, [[0.0, 0.0], [26.0 * S, 0.0005], [36.0 * S, 0.0009]], 40, SC_Y)
	# the saddle, the turrets
	k.paint(C_SCOPE, 0.25, 0.36, ANOD); k.rbox(Vector3(0.0340, 0.0336, (1424.0 - 1336.0) * S), Vector3(0.0, SC_Y, zp(1380.0)), 0.0085, 3)
	BottleArt._along(k, Vector3(0.0, yp(521.0), zp(1379.0)), Vector3.UP); k.cyl(0.0115, 0.0115, (521.0 - 499.0) * S, 36); BottleArt._done(k)
	_ridged(k, Vector3(0.0, yp(499.0), zp(1379.0)), Vector3.UP, 0.0134, (499.0 - 467.0) * S, 40, 0.0006)
	BottleArt._along(k, Vector3(-0.0168, yp(572.0), zp(1402.0)), Vector3.LEFT); k.cyl(0.0120, 0.0120, 0.0075, 36); BottleArt._done(k)
	_ridged(k, Vector3(-0.0240, yp(572.0), zp(1402.0)), Vector3.LEFT, 0.0147, 0.0098, 44, 0.0006)
	k.paint(C_SCOPE, 0.25, 0.3, ANOD); BottleArt._along(k, Vector3(-0.0336, yp(572.0), zp(1402.0)), Vector3.LEFT); k.cyl(0.0128, 0.0124, 0.0008, 36); BottleArt._done(k)
	k.paint(C_DARK, 0.0, 0.8, DARK); k.toward(Vector3(-0.0345, yp(572.0), zp(1402.0)), Vector3.LEFT, Vector3(0.0, 0.77, 0.64)); k.rbox(Vector3(0.0016, 0.0170, 0.0008), Vector3.ZERO, 0.0003, 1); k.pop()
	k.paint(C_SCOPE, 0.25, 0.36, ANOD)
	BottleArt._along(k, Vector3(0.0, yp(512.0), zp(1595.0)), Vector3.UP); k.cyl(0.0148, 0.0148, (512.0 - 488.0) * S, 40); BottleArt._done(k)
	_ridged(k, Vector3(0.0, yp(488.0), zp(1595.0)), Vector3.UP, 0.0149, (488.0 - 455.0) * S, 40, 0.0006)
	k.paint(Color("d8d8d0"), 0.0, 0.5, PLAIN)
	for i in 5:
		var a := PI + (i - 2) * 0.42; var d := Vector3(cos(a), 0.0, sin(a))
		k.toward(Vector3(0.0, yp(500.0), zp(1595.0)) + d * 0.0149, d, Vector3.UP); k.rbox(Vector3(0.0016, 0.0028 if i % 2 == 0 else 0.0016, 0.0003), Vector3.ZERO, 0.0, 0); k.pop()
## a scope ring and its riser (cx: its middle's pixel x): the ring round the tube, its ears (split, their screws), the riser
## down to the rail (a window cut in it), its clamp on the rail and the knurled knob that tightens it
static func _ring(k: ArtKit, cx: float) -> void:
	var L := 72.0 * S; var r := 56.0 * S; var z0 := zp(cx + 36.0)
	k.paint(C_SCOPE, 0.3, 0.38, ANOD)
	M4Art.bore(k, z0, [[48.5 * S, 0.0], [r - 0.0006, 0.0], [r, 0.0006], [r, L - 0.0006], [r - 0.0006, L], [48.5 * S, L]], 48, SC_Y)
	k.rbox(Vector3(0.0430, (600.0 - 530.0) * S, L * 0.94), Vector3(0.0, yp(565.0), zp(cx)), 0.0030, 2)
	var mount: Array = []
	for q: Array in MOUNT_PX: mount.push_back([float(q[0]) + cx - 1278.0, q[1]])
	_slab(k, mount, 0.0115, 0.0015)
	k.rbox(Vector3(0.0262, (707.0 - 686.0) * S, (1320.0 - 1236.0) * S), Vector3(0.0, yp(696.5), zp(cx)), 0.0014, 1)
	k.paint(C_DARK, 0.0, 0.85, DARK)
	k.rbox(Vector3(0.0434, 0.0006, L * 0.9), Vector3(0.0, yp(572.0), zp(cx)), 0.0, 0)
	k.rbox(Vector3(0.0234, (684.0 - 626.0) * S, (1264.0 - 1240.0) * S), Vector3(0.0, yp(655.0), zp(cx - 26.0)), 0.0008, 1)
	for dx: float in [-3.0, 30.0]: _cap_screw(k, p3(cx + dx, 545.0, -0.0215), Vector3.LEFT, 0.0026, C_STEEL)
	k.paint(C_STEEL, 1.0, 0.45, STEEL); _ridged(k, p3(cx + 16.0, 697.0, -0.0131), Vector3.LEFT, 0.0064, 0.0064, 18, 0.0005)
	k.paint(C_DARK, 0.0, 0.8, DARK); BottleArt._along(k, p3(cx + 16.0, 697.0, -0.0196), Vector3.LEFT); k.cyl(0.0022, 0.0022, 0.0004, 6, true, false); BottleArt._done(k)
## the whole rifle that does not move
static func body(k: ArtKit) -> void:
	muzzle(k); barrel(k); handguard(k); heatsink(k); laser(k); ties(k); switch(k); wires(k)
	upper(k); lower(k); silver(k); bracket(k); grip(k); buffer(k); stock(k); scope(k)
	_ring(k, 1283.0); _ring(k, 1483.0)

## the magazine (as the film's): black polymer, its floor plate and the ribs above it, a strip of green light down its left
## (lit: how bright it is made), the brass round on its top
static func magazine(k: ArtKit, lit: float) -> void:
	k.paint(C_POLY, 0.0, 0.5, POLY)
	k.rbox(Vector3(MAG_HW * 2.0, MAG_Y.y - MAG_Y.x - 0.004, MAG_Z.y - MAG_Z.x), Vector3(0.0, (MAG_Y.x + 0.004 + MAG_Y.y) * 0.5, MAG_C.z), 0.0022, 2)
	k.rbox(Vector3(MAG_HW * 2.0 + 0.0026, 0.0048, MAG_Z.y - MAG_Z.x + 0.0034), Vector3(0.0, MAG_Y.x + 0.0024, MAG_C.z), 0.0016, 2)
	for i in 3: k.rbox(Vector3(MAG_HW * 2.0 + 0.0012, 0.0018, 0.036), Vector3(0.0, MAG_Y.x + 0.0110 + i * 0.0050, MAG_C.z - 0.010), 0.0007, 1)
	k.paint(C_DARK, 0.0, 0.6, DARK); k.rbox(Vector3(0.0010, 0.0460, 0.0056), Vector3(-MAG_HW - 0.0001, MAG_Y.x + 0.031, MAG_C.z + 0.010), 0.0004, 1)
	k.paint(C_GREEN, 0.0, 0.2, GLOW, 0, lit); k.rbox(Vector3(0.0012, 0.0440, 0.0030), Vector3(-MAG_HW - 0.0003, MAG_Y.x + 0.031, MAG_C.z + 0.010), 0.0005, 1)
	k.paint(C_BRASS, 1.0, 0.22, BRASS)
	var ry := MAG_Y.y - 0.0040
	M4Art.bore(k, MAG_Z.y - 0.003, [[0.0, 0.0], [0.0041, 0.0], [0.0047, 0.0006], [0.0047, 0.0013], [0.0042, 0.0016], [0.0047, 0.0022], [0.0048, 0.034], [0.0031, 0.038], [0.0030, 0.042]], 16, ry)
	k.paint(C_COPPER, 1.0, 0.3, BRASS); M4Art.bore(k, MAG_Z.y - 0.003 - 0.042, [[0.0029, 0.0], [0.0028, 0.006], [0.0018, 0.012], [0.0, 0.0155]], 16, ry)
## a brass case thrown out after a shot (along z, its middle at 0): its rim and groove, its body, its shoulder and neck, the
## dark of its mouth
static func case_mesh(k: ArtKit) -> void:
	k.paint(C_BRASS, 1.0, 0.2, BRASS)
	M4Art.bore(k, 0.0225, [[0.0, 0.0], [0.0041, 0.0], [0.0047, 0.0006], [0.0047, 0.0013], [0.0042, 0.0016], [0.0047, 0.0022], [0.0048, 0.034], [0.0031, 0.038], [0.0030, 0.045],
		[0.0025, 0.045]], 14, 0.0)
	k.paint(C_DARK, 0.0, 0.8, DARK); M4Art.bore(k, -0.0226, [[0.0025, 0.0], [0.0, 0.0001]], 12, 0.0)

# ---------------- your hands ----------------
## a gloved finger through its joints (from its knuckle to its tip, rs their radii): a little wider than deep, its tip
## rounded; the padded strip on the back of its first joint (darker: the side away from c, the middle it curls round)
static func _finger(k: ArtKit, pts: Array, rs: Array, c: Vector3, n := 14) -> void:
	var path := ArtKit.spline(pts, 5); var m := path.size(); var secs: Array = []
	for i in m:
		var u := float(i) / 5.0; var j0 := mini(int(u), pts.size() - 2); var f := u - float(j0)
		var r := lerpf(float(rs[j0]), float(rs[j0 + 1]), f)
		var t := (path[mini(i + 1, m - 1)] - path[maxi(i - 1, 0)]).normalized()
		var o := path[i] - c; o = (o - t * o.dot(t)).normalized(); var sd := t.cross(o).normalized()
		secs.push_back([path[i], sd * (r * 1.06), o * (r * 0.96), 2.2])
	k.paint(C_GLOVE, 0.0, 0.85, GLOVE); CapArt._loft(k, secs, n, Vector2(0.6, 0.9))
	var a := 1; var b := mini(5, m - 1); var s: Array = secs[(a + b) / 2]; var o2: Vector3 = (s[2] as Vector3).normalized(); var r2 := (s[2] as Vector3).length()
	k.paint(C_PAD, 0.0, 0.75, GLOVE)
	k.toward((path[a] + path[b]) * 0.5 + o2 * (r2 * 0.80), (path[b] - path[a]).normalized(), o2)
	k.rbox(Vector3(r2 * 1.5, r2 * 0.5, path[a].distance_to(path[b]) * 0.85), Vector3.ZERO, r2 * 0.22, 2); k.pop()
## a forearm: the glove's wrist, its cuff and the strap round it, your sleeve (camouflage) on toward your elbow
static func _arm(k: ArtKit, wrist: Array, cuff: Array, sleeve: Array, strap: Vector3, r := 0.028) -> void:
	k.paint(C_GLOVE, 0.0, 0.85, GLOVE)
	BottleArt._limb(k, wrist, r * 0.94, r, 18); BottleArt._limb(k, cuff, r * 1.10, r * 1.12, 18)
	var a: Vector3 = cuff[0]; var b: Vector3 = cuff[cuff.size() - 1]; var mid := (a + b) * 0.5; var ax := (b - a).normalized()
	k.paint(C_PAD, 0.0, 0.8, GLOVE); BottleArt._along(k, mid, ax); k.cyl(r * 1.15, r * 1.15, 0.014, 20); BottleArt._done(k)
	k.toward(mid + strap * (r * 1.15), strap, ax); k.rbox(Vector3(0.026, 0.017, 0.004), Vector3.ZERO, 0.0016, 2); k.pop()
	k.paint(C_SLEEVE, 0.0, 0.95, CAMO); BottleArt._limb(k, sleeve, r * 1.35, r * 1.5, 18)
const G_O := Vector3(0.0, -0.0288, 0.0131)   # the grip's middle where your hand holds it, its lean back: your right hand is shaped in its own
const G_LEAN := 0.34                         # frame (the grip upright, its front toward -z) and leant with it
static func _g(v: Vector3) -> Vector3:
	return G_O + Vector3(v.x, 0.0, 0.0) + Vector3(0.0, cos(G_LEAN), -sin(G_LEAN)) * v.y + Vector3(0.0, sin(G_LEAN), cos(G_LEAN)) * (v.z * 0.94)
## your right hand round the grip: its palm round the grip's right side and its back, the hard guard over its knuckles,
## three fingers round its front and back along its left (under the trigger guard); its thumb along the receiver's left,
## its forearm (the first finger is its own)
static func right_hand(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.85, GLOVE)
	var band: Array = []
	for q: Array in [[Vector3(0.0262, -0.006, -0.012), 0.020, 0.074], [Vector3(0.0275, -0.005, 0.004), 0.024, 0.082], [Vector3(0.0255, -0.004, 0.020), 0.026, 0.088],
			[Vector3(0.0170, -0.002, 0.0335), 0.028, 0.092], [Vector3(0.0020, 0.000, 0.0395), 0.028, 0.090], [Vector3(-0.0120, 0.006, 0.0340), 0.026, 0.072],
			[Vector3(-0.0205, 0.012, 0.0200), 0.022, 0.050]]:
		band.push_back([_g(q[0]), q[1], q[2]])
	CapArt._band(k, band, Vector3(0.0, cos(G_LEAN), -sin(G_LEAN)))
	k.paint(C_PAD, 0.0, 0.6, GLOVE)   # (the knuckle guard on its back, to the right)
	k.toward(_g(Vector3(0.0395, -0.022, -0.004)), Vector3(0.0, cos(G_LEAN), -sin(G_LEAN)), Vector3(1.0, 0.0, 0.0)); k.rbox(Vector3(0.030, 0.006, 0.050), Vector3.ZERO, 0.0028, 2); k.pop()
	for q: Array in [[-0.0095, 1.0], [-0.0285, 0.96], [-0.0465, 0.86]]:
		var y: float = q[0]; var s: float = q[1]; var pts: Array = []; var rs: Array = []
		for p: Vector3 in [Vector3(0.0255, y, -0.010), Vector3(0.0225, y, -0.026), Vector3(0.0060, y, -0.0372), Vector3(-0.0110, y, -0.0345), Vector3(-0.0230, y, -0.0215),
				Vector3(-0.0250, y, -0.0040)]: pts.push_back(_g(p))
		for r: float in [0.0100, 0.0097, 0.0094, 0.0091, 0.0088, 0.0082]: rs.push_back(r * s)
		if s < 0.9: pts.pop_back(); rs.pop_back()
		_finger(k, pts, rs, _g(Vector3(0.0, y, -0.006)))
	_finger(k, [Vector3(-0.0215, 0.0020, 0.0160), Vector3(-0.0262, 0.0100, -0.0040), Vector3(-0.0270, 0.0160, -0.0280), Vector3(-0.0260, 0.0190, -0.0500)],
		[0.0130, 0.0120, 0.0112, 0.0102], Vector3(0.050, 0.010, -0.030))
	_arm(k, [Vector3(0.012, -0.062, 0.058), Vector3(0.021, -0.090, 0.096), Vector3(0.028, -0.110, 0.127)], [Vector3(0.028, -0.109, 0.126), Vector3(0.034, -0.123, 0.149)],
		[Vector3(0.034, -0.125, 0.152), Vector3(0.046, -0.184, 0.254), Vector3(0.057, -0.242, 0.346)], Vector3(1.0, 0.2, 0.0).normalized())
## ...its first finger (from its knuckle: its node turns it as the trigger comes back), forward along the grip's right and
## round the trigger's face
static func right_index(k: ArtKit) -> void:
	var pts: Array = []
	for p: Vector3 in [INDEX_AT, Vector3(0.0215, -0.0130, -0.0300), Vector3(0.0130, -0.0062, -0.0480), Vector3(0.0025, -0.0032, -0.0562), Vector3(-0.0068, -0.0030, -0.0540),
			Vector3(-0.0108, -0.0026, -0.0488)]: pts.push_back(p - INDEX_AT)
	_finger(k, pts, [0.0094, 0.0092, 0.0088, 0.0085, 0.0082, 0.0076], Vector3(0.0, -0.004, -0.044) - INDEX_AT)

const ELBOW := Vector3(-0.30, -0.44, 0.04)   # your left elbow: low on the left
## your left hand cupping something from below (a box hw either side of the middle, its foot at bot, cz along it): the palm
## under it, the four fingers up its right side, the thumb along its left (low: thumb_y below its middle's way); the wrist,
## the cuff and the sleeve down to the left toward your elbow
static func _cup(k: ArtKit, hw: float, bot: float, cz: float, reach: float, thumb_y := 0.0) -> void:
	k.paint(C_GLOVE, 0.0, 0.85, GLOVE)
	CapArt._band(k, [[Vector3(-hw - 0.010, bot - 0.004, cz + 0.008), 0.024, 0.078], [Vector3(-hw + 0.006, bot - 0.012, cz + 0.002), 0.024, 0.084],
		[Vector3(hw - 0.006, bot - 0.012, cz - 0.002), 0.022, 0.084], [Vector3(hw + 0.008, bot - 0.006, cz - 0.004), 0.020, 0.080]], Vector3(0.0, 0.0, 1.0), 2.6, Vector2(0.8, 0.5))
	k.paint(C_PAD, 0.0, 0.6, GLOVE); k.rbox(Vector3(0.044, 0.006, 0.030), Vector3(-hw - 0.004, bot - 0.023, cz + 0.006), 0.0026, 2)   # (the guard on its back, under)
	for q: Array in [[-0.029, 1.0], [-0.010, 1.04], [0.009, 0.98], [0.026, 0.86]]:
		var zf: float = cz + float(q[0]); var s: float = q[1]; var rs: Array = []
		var pts: Array = [Vector3(hw + 0.008, bot - 0.006, zf), Vector3(hw + 0.0115, bot + 0.008, zf), Vector3(hw + 0.011, bot + 0.022 * s, zf), Vector3(hw + 0.0085, bot + reach * s, zf),
			Vector3(hw + 0.002, bot + reach * s + 0.009, zf)]
		for r: float in [0.0098, 0.0095, 0.0092, 0.0088, 0.0083]: rs.push_back(r * minf(s, 1.0))
		_finger(k, pts, rs, Vector3(0.0, bot + reach * 0.5, zf))
	var ty := thumb_y
	_finger(k, [Vector3(-hw - 0.008, bot - 0.002 + ty * 0.3, cz - 0.012), Vector3(-hw - 0.0105, bot + 0.012 + ty, cz - 0.026), Vector3(-hw - 0.0095, bot + 0.020 + ty, cz - 0.046),
		Vector3(-hw - 0.008, bot + 0.024 + ty, cz - 0.064)], [0.0130, 0.0120, 0.0112, 0.0100], Vector3(0.0, bot + 0.010 + ty, cz - 0.030))
	var w0 := Vector3(-hw - 0.016, bot - 0.010, cz + 0.020); var d := (ELBOW - w0).normalized()
	_arm(k, [w0, w0 + d * 0.035, w0 + d * 0.07], [w0 + d * 0.068, w0 + d * 0.09], [w0 + d * 0.092, w0 + d * 0.2, w0 + d * 0.31], Vector3(-1.0, 0.2, 0.0).normalized())
## ...under the handguard (its thumb tucked under the laser)
static func left_guard(k: ArtKit) -> void: _cup(k, 0.0230, HG_Y - 0.0266, zp(880.0), 0.030, -0.026)
## ...under the next magazine (as it sits home: the hand goes with it)
static func left_hold(k: ArtKit) -> void: _cup(k, MAG_HW, MAG_Y.x, MAG_C.z, 0.036)

# ---------------- the materials ----------------
## the rifle's make: black anodised aluminium (a fine grain, a satin sheen, its edges catching the light), raw aluminium
## brushed along its length, brass (turned: rings round it), copper (bead-blasted), black polymer (the grip's sides
## stippled), glass (dark, its coating's tint in its reflections; the muzzle's lens frosted, rings in it), rubber, a wire's
## glossy skin, the green lights (as charged: charge, power), knurling (a diamond pattern round the laser's ring), the dark of
## holes, the glove's woven nylon, the sleeve's camouflage, the magazine's strip of light (level), steel; lit by the place's own
## light with a soft studio in its reflections; a shot's green flash on it (fire), strongest toward its muzzle. In your hands:
## it marks its pixels as the rest of the gun's (MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
uniform float charge = 1.0;
uniform float power = 1.0;
uniform float fire = 0.0;
uniform float level = 1.0;
varying vec3 opos; varying vec3 onrm; varying vec3 ovd;
%s
const vec3 S_TOP = vec3(0.86, 0.84, 0.8); const vec3 S_MID = vec3(0.34, 0.31, 0.28); const vec3 S_BOT = vec3(0.06, 0.055, 0.05);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
float panel(vec3 d, vec3 P, float w, float soft) {
	float dist = length(P); vec3 n = P / dist; float c = dot(d, n);
	if (c <= 0.0) return 0.0;
	vec3 z = -n; vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), z)); vec3 y = cross(z, x); vec3 h = d * (dist / c) - P; float e = soft * dist;
	return (1.0 - smoothstep(w * 0.5 - e, w * 0.5 + e, abs(dot(h, x)))) * (1.0 - smoothstep(w * 0.2 - e, w * 0.2 + e, abs(dot(h, y))));
}
vec3 studio(vec3 d, float r) {
	float soft = 0.02 + r * 0.35; vec3 c = sky(d);
	c = mix(c, vec3(1.25), panel(d, vec3(5.0, 6.0, 2.0), 6.0, soft));
	c = mix(c, vec3(1.1, 0.95, 0.75), panel(d, vec3(-6.0, 4.0, -3.0), 4.0, soft));
	c = mix(c, vec3(1.15), panel(d, vec3(0.0, 8.0, -6.0), 8.0, soft));
	c = mix(c, vec3(0.62, 0.78, 1.0), panel(d, vec3(3.0, -2.0, 7.0), 5.0, soft));
	return c;
}
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec4 tri(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
void vertex() {
	opos = VERTEX; onrm = NORMAL;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ovd = transpose(mat3(MODEL_MATRIX)) * (wp - INV_VIEW_MATRIX[3].xyz);
}
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5); int grp = int(UV2.y + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec4 nz = tri(opos * 16.0, onrm); vec4 fz = tri(opos * vec3(70.0, 70.0, 22.0), onrm);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	vec3 glow = vec3(0.0); vec3 f0x = vec3(-1.0);
	if (pat == 1) {   // black anodised aluminium: a fine grain, a satin sheen, its edges catching the light
		float st = tri(opos * 420.0, onrm).r;
		base *= 0.9 + 0.16 * nz.b + (st - 0.5) * 0.18 * near_k;
		rough = clamp(rough + (st - 0.5) * 0.16 + (nz.r - 0.5) * 0.1, 0.18, 0.9);
		base = mix(base, base * 2.6 + vec3(0.025), edge * 0.6);
	} else if (pat == 2) {   // raw aluminium, brushed along its length
		float br = texture(noise_tex, vec2(opos.z * 2.5, (opos.y + opos.x * 0.7) * 240.0)).r;
		float br2 = texture(noise_tex, vec2(opos.z * 9.0 + 0.3, (opos.y - opos.x * 0.7) * 900.0)).g;
		base *= 0.84 + 0.22 * br + 0.1 * (br2 - 0.5) * near_k + 0.05 * (nz.g - 0.5);
		rough = clamp(rough + (br - 0.5) * 0.22 + (br2 - 0.5) * 0.12, 0.1, 0.75);
		base = mix(base, min(base * 1.12, vec3(1.0)), edge * 0.5);
	} else if (pat == 3) {   // brass: turned (fine rings round it), polished, a little worn
		float rg = texture(noise_tex, vec2(opos.z * 160.0, 0.37 + opos.y * 0.5)).r;
		base *= 0.88 + 0.16 * rg + 0.08 * (nz.g - 0.5);
		rough = clamp(rough + (rg - 0.5) * 0.12 + (nz.r - 0.5) * 0.1, 0.08, 0.6);
	} else if (pat == 4) {   // copper, bead-blasted
		float st = tri(opos * 520.0, onrm).r; float sp = tri(opos * 1100.0 + 0.5, onrm).g;
		base *= (0.88 + 0.18 * nz.b) * (1.0 + (st - 0.5) * 0.32 * near_k);
		rough = clamp(rough + (st - 0.5) * 0.25 + (sp - 0.5) * 0.12, 0.25, 0.9);
		base = mix(base, base * 1.35, edge * 0.6);
	} else if (pat == 5 || pat == 6) {   // black polymer; the grip's sides stippled
		float st = tri(opos * 300.0, onrm).r;
		base *= 0.9 + 0.14 * nz.g + (st - 0.5) * 0.12 * near_k;
		if (pat == 6) {
			float sk = smoothstep(0.45, 0.75, abs(onrm.x)); float dp = tri(opos * 950.0, onrm).r;
			base *= 1.0 + (dp - 0.5) * 0.6 * sk * near_k; rough = mix(rough, 0.82 + (dp - 0.5) * 0.25, sk);
		}
		base = mix(base, base * 1.9 + vec3(0.012), edge * 0.5);
	} else if (pat == 7) {   // glass: dark, its coating's tint (the muzzle's lens frosted, rings in it)
		if (grp == 1) {
			float rr = length(opos.xy - vec2(0.0, 0.06288));
			base *= 0.82 + 0.18 * step(0.5, fract(rr * 1100.0)) + 0.08 * fz.b; rough = 0.25;
		} else { rough = 0.04; metal = 0.0; f0x = vec3(0.05, 0.035, 0.08) + vec3(0.02, 0.09, 0.04) * smoothstep(0.3, 0.9, nz.r); }
	} else if (pat == 8) {   // rubber: matte
		base *= 0.9 + 0.16 * fz.g; rough = clamp(rough + (fz.r - 0.5) * 0.2, 0.55, 1.0);
	} else if (pat == 9) {   // a wire's glossy skin
		base *= 0.94 + 0.1 * nz.b;
	} else if (pat == 10) {   // a green light / the laser's lens, as charged (extra: how much of it is lit)
		float on = power * (0.15 + 1.35 * charge) * (0.4 + 0.6 * extra);
		glow += vec3(0.12, 1.0, 0.3) * on; base = mix(base, vec3(0.05, 0.4, 0.12), 0.6);
	} else if (pat == 11) {   // knurled: a fine diamond pattern round the laser's ring
		float a = atan(opos.y - 0.06336, opos.x + 0.0375);
		float u = fract(a * 60.0 / 6.2831853 + opos.z * 600.0); float v = fract(a * 60.0 / 6.2831853 - opos.z * 600.0);
		float dmd = min(abs(u - 0.5), abs(v - 0.5)) * 2.0;
		base *= 0.55 + 0.6 * smoothstep(0.1, 0.6, dmd); rough = clamp(rough + (0.5 - dmd) * 0.3, 0.15, 0.7);
	} else if (pat == 12) {   // the dark of a hole
		rough = 0.9;
	} else if (pat == 13) {   // the glove: woven nylon
		float wv = tri(opos * vec3(1100.0), onrm).r; float wv2 = tri(opos * vec3(380.0) + 0.3, onrm).g;
		base *= 0.86 + 0.2 * nz.b + (wv - 0.5) * 0.22 * near_k + (wv2 - 0.5) * 0.1;
		rough = clamp(rough + (wv - 0.5) * 0.15, 0.55, 1.0);
		base = mix(base, base * 1.5, edge * 0.4);
	} else if (pat == 14) {   // the sleeve: camouflage
		float c1 = tri(opos * 7.0, onrm).r; float c2 = tri(opos * 11.0 + 0.4, onrm).g; float c3 = tri(opos * 17.0 + 0.7, onrm).b;
		vec3 a = lin(vec3(0.40, 0.43, 0.38)); vec3 b = lin(vec3(0.24, 0.27, 0.24)); vec3 c = lin(vec3(0.56, 0.58, 0.52)); vec3 d = lin(vec3(0.33, 0.36, 0.29));
		vec3 cm = mix(a, b, smoothstep(0.53, 0.56, c1)); cm = mix(cm, c, smoothstep(0.60, 0.63, c2)); cm = mix(cm, d, smoothstep(0.62, 0.65, c3));
		float wv = tri(opos * 800.0, onrm).r; base = cm * (0.9 + 0.2 * wv * near_k); rough = 0.93;
	} else if (pat == 15) {   // the magazine's strip of light
		glow += vec3(0.15, 1.0, 0.35) * extra * (0.12 + 1.5 * level); base = mix(base, vec3(0.05, 0.45, 0.15), 0.6 * extra);
	} else if (pat == 16) {   // steel: bead-blasted, a little dark
		base *= 0.88 + 0.18 * fz.b; rough = clamp(rough + (fz.r - 0.5) * 0.15, 0.2, 0.7);
	}
	// a shot's green flash on it: strongest toward the muzzle, on what faces it
	if (fire > 0.0) {
		float near_muz = smoothstep(-0.05, -0.42, opos.z);
		float face = clamp(-onrm.z * 0.6 + 0.4, 0.0, 1.0);
		glow += vec3(0.22, 1.0, 0.42) * fire * (0.05 + 0.45 * near_muz * face) * (0.25 + base * 2.5);
	}
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough;
	vec3 n = NORMAL; vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = f0x.r >= 0.0 ? f0x : max(mix(vec3(0.04), base, metal), vec3(0.06));
	vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) + glow);
}
"""
static var _sh: Shader = null
static func mat() -> ShaderMaterial:
	if _sh == null: _sh = Shader.new(); _sh.code = SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND, Gfx.ALBEDO_GLSL]
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.9)
	return m

## the glass of the muzzle's sleeve: clear, the room's light in it at its edges
const GLASS_SH := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
%s
const vec3 S_TOP = vec3(0.80, 0.80, 0.78); const vec3 S_MID = vec3(0.30, 0.29, 0.28); const vec3 S_BOT = vec3(0.05, 0.05, 0.05);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float nv = abs(dot(n, VIEW)); float fr = 0.04 + 0.96 * pow(1.0 - nv, 4.0); vec3 r = reflect(-VIEW, n);
	vec3 s = sky(r) + vec3(1.6) * smoothstep(0.86, 0.97, dot(r, normalize(vec3(0.45, 0.75, 0.3)))) + vec3(0.9) * smoothstep(0.92, 0.99, dot(r, normalize(vec3(-0.5, 0.6, -0.4))));
	float rim = 1.0 - smoothstep(0.08, 0.4, nv);
	vec3 c = mix(vec3(0.75, 0.85, 0.95) * 0.1, s, fr) + vec3(0.8, 0.9, 1.0) * rim * 0.3;
	ALBEDO = albedo_of(c); ALPHA = clamp(0.1 + fr * 0.55 + rim * 0.3, 0.0, 1.0);
}
"""
static var _glass_sh: Shader = null
static func glass_mat() -> ShaderMaterial:
	if _glass_sh == null: _glass_sh = Shader.new(); _glass_sh.code = GLASS_SH % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _glass_sh
	return m
## the glass sleeve
static func glass(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 0.1, PLAIN); M4Art.bore(k, zp(244.0), [[0.0112, 0.0], [0.0112, (244.0 - 204.0) * S]], 40, BORE_Y, 0.0, 0.0, TAU, false)

# ---------------- the rifle in your hands ----------------
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(); g.set_meta("mat", art)
	var mm := mat(); var sm := mat(); sm.set_shader_parameter("level", 0.0); g.set_meta("mag_mat", mm); g.set_meta("spent_mat", sm)
	BottleArt._mi(g, "lr_body", body, art, "body"); BottleArt._mi(g, "lr_glass", glass, glass_mat(), "glass")
	BottleArt._mi(g, "lr_trigger", trigger, art, "trigger").position = TRIGGER_AT; BottleArt._mi(g, "lr_bolt", bolt_catch, art, "bolt").position = BOLT_AT
	BottleArt._mi(g, "lr_mag", func(k: ArtKit) -> void: magazine(k, 1.0), mm, "mag")
	var sp := BottleArt._mi(g, "lr_mag", func(k: ArtKit) -> void: magazine(k, 1.0), sm, "spent"); sp.visible = false; sp.set_meta("no_clear", true)
	var cs := BottleArt._mi(g, "lr_case", case_mesh, art, "case"); cs.visible = false; cs.set_meta("no_clear", true)
	# (the cases of the shots before it, still in the air through a burst: all drawn at once)
	var cm := MultiMesh.new(); cm.transform_format = MultiMesh.TRANSFORM_3D; cm.mesh = cs.mesh; cm.instance_count = CASES - 1; cm.visible_instance_count = 0
	var cmi := MultiMeshInstance3D.new(); cmi.name = "cases"; cmi.multimesh = cm; cmi.material_override = art; cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cmi.set_meta("no_clear", true); cmi.custom_aabb = AABB(Vector3(-0.5, -2.0, -0.5), Vector3(2.5, 3.0, 2.0)); g.add_child(cmi)
	BottleArt._mi(g, "lr_rhand", right_hand, art, "rhand"); BottleArt._mi(g, "lr_rindex", right_index, art, "rindex").position = INDEX_AT
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	BottleArt._mi(H, "lr_lguard", left_guard, art, "guard"); BottleArt._mi(H, "lr_lhold", left_hold, art, "hold").set_meta("no_clear", true)
	var spk := MeshInstance3D.new(); spk.name = "sparks"; spk.mesh = ArrayMesh.new(); spk.material_override = BottleArt._spark_mat(); spk.visible = false; spk.set_meta("no_clear", true)
	spk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; spk.custom_aabb = AABB(Vector3(-4, -4, -6), Vector3(8, 8, 8)); g.add_child(spk)
	BottleArt._flash(g, "star0", MuzzleFlash._star_tex(6)); BottleArt._flash(g, "star1", MuzzleFlash._star_tex(8)); BottleArt._flash(g, "core", MuzzleFlash._core_tex())
	BottleArt._flash(g, "halo", MuzzleFlash._core_tex()); BottleArt._flash(g, "tongue", MuzzleFlash._tongue_tex(1), false, MuzzleFlash._cone_mesh())
	BottleArt._flash(g, "disc", MuzzleFlash._star_tex(12), false); BottleArt._flash(g, "aperture", MuzzleFlash._core_tex()); _haze(g)
	pose(g, -1.0, 5.0, 5.0, 9.0)
	return g

## the burst's haze: a soft green laid over what is behind the muzzle (so the burst shows green on the toy room's bright walls
## too), drawn before the light added onto it
static func _haze(g: Node3D) -> void:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = MuzzleFlash._core_tex()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true
	var mi := MeshInstance3D.new(); mi.name = "haze"; mi.mesh = MuzzleFlash._quad(0.5); mi.material_override = Gfx.see_through(m); mi.sorting_offset = -0.05
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_meta("no_clear", true); mi.visible = false; g.add_child(mi)

## 0 before a, 1 after b, eased between
static func _k(f: float, a: float, b: float) -> float: return BottleArt._ease((f - a) / (b - a))
const R_PRESS := Vector2(0.0, 0.05)    # your first finger to the magazine release, pressing it
const R_DROP := 0.05                   # (the sounds: the magazine out, the next one home, the bolt catch)
const R_LET := Vector2(0.06, 0.17)     # your left hand off the handguard and down, for the next magazine
const R_RISE := Vector2(0.26, 0.44)    # up with it from below to the well's mouth
const R_IN := Vector2(0.44, 0.52)      # pushed home
const R_HOME := 0.52
const R_TAP := Vector2(0.58, 0.64)     # tapped up again
const R_BOLT := 0.70                   # the bolt catch snaps: the lights fill again
const R_OFF := Vector2(0.74, 0.80)     # your hand off it, down and out to the left
const R_RETURN := Vector2(0.84, 0.96)  # back under the handguard
const RELOAD_SND := [[R_DROP, "laser_mag_out"], [R_HOME - 0.01, "laser_mag_in"], [R_BOLT, "laser_bolt"]]   # (its reload's sounds as it goes: Guns)
const FALL_G := 6.0                    # the empty magazine's fall (metres a second each second: slower than a stone's, to be seen go)
const MAG_LOW := Vector3(-0.08, -0.24, 0.06); const MAG_TILT := Vector3(0.35, 0.25, 0.5)   # where the next magazine comes from (out of sight), how it is turned
const MAG_PRE := Vector3(0.0, -0.050, 0.0)   # at the well's mouth, its top just in
const FG := Vector3(0.0, 0.040, -0.243)      # your left hand's hold under the handguard (it turns about there as it lets go)
const AWAY := Vector3(-0.07, -0.22, 0.10); const AWAY_ROT := Vector3(0.5, 0.4, 0.6)   # ...where it goes, and how it turns
## the next magazine as a reload goes (from its place home in the well)
static func mag_xf(f: float) -> Transform3D:
	if f < 0.0 or f >= R_TAP.y: return Transform3D.IDENTITY
	if f < R_IN.x:
		var u := _k(f, R_RISE.x, R_RISE.y); var b := Basis.from_euler(MAG_TILT * (1.0 - u))
		var at := MAG_LOW.lerp(MAG_PRE, u) + Vector3(0.0, 0.0, -0.03 * sin(u * PI))
		return Transform3D(b, at + MAG_C - b * MAG_C)
	if f < R_TAP.x: return Transform3D(Basis.IDENTITY, MAG_PRE * (1.0 - _k(f, R_IN.x, R_IN.y)))
	return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.003 * sin(clampf((f - R_TAP.x) / (R_TAP.y - R_TAP.x), 0.0, 1.0) * PI), 0.0))
## the empty magazine let go (from its place home in the well): it falls as you see it, keeping the way it was going as it
## was let go (the rifle rolling over in your hand flings it to the left), tumbling forward, whatever the rifle does
## meanwhile (tip, which main adds to its place, is taken back off the fall)
static func spent_xf(f: float) -> Transform3D:
	var t := maxf(0.0, (f - R_DROP) * RELOAD)
	var t0 := tip(R_DROP); var tn := tip(f)
	var r0 := Basis.from_euler(Vector3(t0.x, 0.0, t0.y)); var r := Basis.from_euler(Vector3(tn.x, 0.0, tn.y)); var ri := r.inverse()
	var tumble := Basis(Vector3(1.0, 0.0, 0.25).normalized(), -2.2 * t * t)
	var b := ri * tumble * r0
	var at := ri * (mag_seen(R_DROP) + fling() * t + Vector3(0.0, -0.5 * FALL_G * t * t, -0.03 * t) - Vector3(tn.w, tn.z, 0.0))
	return Transform3D(b, at - b * MAG_C)
## where the magazine's middle is as you see it at f, home in the well (the rifle's turn in your hand put on: tip)
static func mag_seen(f: float) -> Vector3:
	var tn := tip(f); return Basis.from_euler(Vector3(tn.x, 0.0, tn.y)) * MAG_C + Vector3(tn.w, tn.z, 0.0)
## ...and the way it is going as it is let go (metres a second, as you see it), which it keeps as it falls
static func fling() -> Vector3:
	return (mag_seen(R_DROP + 0.001) - mag_seen(R_DROP)) / (0.001 * RELOAD)
## your left hand letting go of the handguard (u 0: under it, 1: gone down out of the way), turning about its hold
static func _let_go(u: float) -> Transform3D:
	var b := Basis.from_euler(AWAY_ROT * u); return Transform3D(b, FG - b * FG + AWAY * u)
## your left hand as a reload goes (f): ["guard" or "hold", its place]
static func left_hand(f: float) -> Array:
	if f < R_LET.x or f >= R_RETURN.y: return ["guard", Transform3D.IDENTITY]
	if f < R_LET.y: return ["guard", _let_go(_k(f, R_LET.x, R_LET.y))]
	if f < R_RISE.x: return ["hold", mag_xf(R_RISE.x)]   # (out of sight below, with the next one)
	if f < R_OFF.x: return ["hold", mag_xf(f)]
	if f < R_OFF.y: var u := _k(f, R_OFF.x, R_OFF.y); return ["hold", Transform3D(Basis.from_euler(Vector3(0.0, 0.0, 0.5 * u)), Vector3(-0.06 * u, -0.12 * u, 0.0))]
	if f < R_RETURN.x: return ["guard", _let_go(1.0)]
	return ["guard", _let_go(1.0 - _k(f, R_RETURN.x, R_RETURN.y))]
## the case thrown out s seconds after the shot (from the port on the right): out to the right, up and back, turning end over
## end, falling
static func case_xf(s: float) -> Transform3D:
	var t := maxf(0.0, s - 0.04)
	var at := EJECT + Vector3(1.4, 0.9, 0.55) * t + Vector3(0.0, -0.5 * 4.0 * t * t, 0.0)
	return Transform3D(Basis(Vector3(0.2, 1.0, 0.1).normalized(), 18.0 * t) * Basis(Vector3.UP, 0.3), at)
## how charged the lights are (0..1) and whether they have power, s seconds after the last shot, f how far a reload has got:
## dim at the shot, filling again for the next one; dark while the magazine is out, filling once the bolt catch snaps
static func charge_at(f: float, s: float) -> Vector2:
	var c := smoothstep(0.08, 0.72, s)
	if f < 0.0: return Vector2(c, 1.0)
	if f < R_DROP: return Vector2(c, 1.0)
	if f < R_HOME: return Vector2(0.0, 0.0)
	if f < R_BOLT: return Vector2(0.06, 1.0)
	return Vector2(0.06 + 0.94 * _k(f, R_BOLT, 0.95), 1.0)

## the sparks at a shot: [birth, life, start, velocity, gravity, drag, width, hot colour, cool colour] (made once, the same
## each shot): green ones fanning out of the muzzle, gold ones thrown wider and falling
static var _sparks: Array = []
static func shot_sparks() -> Array:
	if not _sparks.is_empty(): return _sparks
	var r := RandomNumberGenerator.new(); r.seed = 1530
	var rnd := func() -> Vector3:
		var v := Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)); return v.normalized() if v.length() > 0.05 else Vector3.UP
	for i in 44:
		var d: Vector3 = (Vector3.FORWARD + rnd.call() * 0.55).normalized()
		_sparks.push_back([r.randf_range(0.0, 0.03), r.randf_range(0.10, 0.32), EXIT + rnd.call() * 0.004, d * r.randf_range(2.5, 7.5), 2.5, 3.5, r.randf_range(0.0025, 0.0045),
			Color(0.5, 1.0, 0.6), Color(0.08, 0.85, 0.3)])
	for i in 30:
		var d: Vector3 = (Vector3(0.0, 0.25, -1.0) + rnd.call() * 0.9).normalized()
		_sparks.push_back([r.randf_range(0.0, 0.05), r.randf_range(0.25, 0.6), EXIT + rnd.call() * 0.006, d * r.randf_range(1.2, 3.5), 5.0, 1.8, r.randf_range(0.0020, 0.0035),
			Color(1.0, 0.85, 0.4), Color(1.0, 0.5, 0.08)])
	return _sparks

## how it looks now: f how far a reload has got (-1: not reloading), mag the rounds left of max_mag, s the seconds since the
## last shot (it goes on counting through a reload), ages the seconds since each of the last shots, newest first (Guns'
## shot_ages: the cases of a burst; none, only the last shot's). Returns what it shows, for the checks and for main (its
## light): {trigger (its turn), bolt (the catch pressed), mag (the next one, or the one in it, seen), spent (the empty one
## falling), hand (your left: "guard" or "hold"), case (the last shot's thrown case seen), cases (how many in the air),
## flash (the burst at the muzzle), sparks (in flight), charge and power (the lights), light and light_at (the light the
## shot throws: how bright, where)}
static func pose(g: Node3D, f: float, mag: float, max_mag: float, s: float, ages := PackedFloat32Array()) -> Dictionary:
	var art: ShaderMaterial = g.get_meta("mat")
	var trig := TRIGGER_PULL * (1.0 - BottleArt._ease((s - 0.10) / 0.10)) if f < 0.0 and s < 0.3 else 0.0
	(g.get_node("trigger") as Node3D).rotation.x = trig
	var press := _k(f, R_PRESS.x, R_PRESS.y) * (1.0 - _k(f, 0.07, 0.12)) if f >= 0.0 else 0.0   # (your first finger off the trigger, onto the release on the right)
	var I: Node3D = g.get_node("rindex"); I.basis = Basis.from_euler(Vector3(0.35 * press, -0.10 * trig / TRIGGER_PULL * 0.5 + 0.25 * press, 0.0)); I.position = INDEX_AT + Vector3(0.002 * press, 0.010 * press, 0.004 * press)
	var bolt := sin(clampf((f - R_BOLT + 0.03) / 0.07, 0.0, 1.0) * PI) if f >= 0.0 else 0.0
	var B: Node3D = g.get_node("bolt"); B.position = BOLT_AT + Vector3(0.0012 * bolt, 0.0, 0.0); B.rotation.x = -0.12 * bolt
	# the magazines: the one home in the well (the next, once it is brought), the empty one falling
	var M: Node3D = g.get_node("mag"); M.visible = f < R_DROP or f >= R_RISE.x; M.transform = mag_xf(f) if f >= R_RISE.x else Transform3D.IDENTITY
	var SP: Node3D = g.get_node("spent"); SP.visible = f >= R_DROP and f < 0.36
	if SP.visible: SP.transform = spent_xf(f)
	var lv := clampf(mag / maxf(max_mag, 1.0), 0.0, 1.0) if f < R_DROP else 1.0
	(g.get_meta("mag_mat") as ShaderMaterial).set_shader_parameter("level", lv)
	(g.get_meta("spent_mat") as ShaderMaterial).set_shader_parameter("level", 0.0)
	# your left hand
	var hd := left_hand(f) if f >= 0.0 else ["guard", Transform3D.IDENTITY]
	var H: Node3D = g.get_node("lhand"); H.transform = hd[1]
	for nm: String in ["guard", "hold"]: (H.get_node(nm) as Node3D).visible = hd[0] == nm
	# the lights
	var ch := charge_at(f, s)
	for m: ShaderMaterial in [art, g.get_meta("mag_mat"), g.get_meta("spent_mat")]: m.set_shader_parameter("charge", ch.x); m.set_shader_parameter("power", ch.y)
	# the case thrown out
	var C: Node3D = g.get_node("case"); C.visible = s >= 0.04 and s < CASE_T   # (on through a reload begun meanwhile: the last of a magazine, then the change)
	if C.visible: C.transform = case_xf(s)
	# ...and those of the shots before it, in the air still (a burst: one out every shot, each on its own way down)
	var mm: MultiMesh = (g.get_node("cases") as MultiMeshInstance3D).multimesh; var nc := 0; var case_at := PackedVector3Array()   # (where each is, for the checks: a headless run keeps no multimesh's transforms)
	for i in range(1, mini(ages.size(), CASES)):
		var ag: float = ages[i]
		if ag < 0.04 or ag >= CASE_T: continue
		var wob := Basis(Vector3.UP, 0.21 * i) * Basis(Vector3.RIGHT, 0.13 * (i % 3))   # (not all thrown alike)
		var cx := case_xf(ag); var cxf := Transform3D(wob * cx.basis, EJECT + wob * (cx.origin - EJECT)); mm.set_instance_transform(nc, cxf); case_at.push_back(cxf.origin); nc += 1
	mm.visible_instance_count = nc
	# the shot: a burst of green and white out of the muzzle (one of two stars, a shot each), its white middle, a halo, the
	# tongue along it, a ring flat across it; the sparks; its light on the rifle
	var firing := f < 0.0 and s < FLASH_T
	var k := 1.0 - clampf(s / FLASH_T, 0.0, 1.0); var used := float(int(max_mag - mag)); var v := int(used) % 2; var fl := 0.88 + 0.12 * sin(s * 300.0 + used * 2.3)
	BottleArt._show(g, "star0", firing and v == 0, EXIT + Vector3(0, 0, -0.03), 0.30 * k * fl, Color(0.45, 1.0, 0.55, 0.95))
	BottleArt._show(g, "star1", firing and v == 1, EXIT + Vector3(0, 0, -0.03), 0.28 * k * fl, Color(0.45, 1.0, 0.55, 0.95))
	BottleArt._show(g, "core", firing, EXIT + Vector3(0, 0, -0.02), 0.11 * sqrt(k), Color(0.95, 1.0, 0.95, 1.0))
	BottleArt._show(g, "halo", firing, EXIT + Vector3(0, 0, -0.04), 0.42 * k, Color(0.25, 1.0, 0.45, 0.45))
	BottleArt._show(g, "haze", firing, EXIT + Vector3(0, 0, -0.05), 0.36 * k, Color(0.15, 0.9, 0.35, 0.6 * k))
	var tg: MeshInstance3D = g.get_node("tongue"); tg.visible = firing
	if firing: tg.position = EXIT; tg.rotation.z = used * 1.1; tg.scale = Vector3(0.9, 0.9, 1.6 * fl) * k; Gfx.tint(tg.material_override, Color(0.55, 1.0, 0.6, 0.9))
	var dc: MeshInstance3D = g.get_node("disc"); dc.visible = firing and s < FLASH_T * 0.6
	if dc.visible: dc.position = EXIT + Vector3(0, 0, -0.012); dc.rotation.z = used * 0.7; dc.scale = Vector3.ONE * (0.10 + 0.5 * (1.0 - k)) ; Gfx.tint(dc.material_override, Color(0.6, 1.0, 0.7, 0.8 * k))
	BottleArt._show(g, "aperture", true, BEAM_AT + Vector3(0, 0, -0.002), 0.014 + 0.006 * ch.x, Color(0.3, 1.0, 0.45, 0.8))   # (the pointer: on always, as the film's)
	var nsp := BottleArt._draw_sparks(g.get_node("sparks"), s, f < 0.0 and s < 0.7, shot_sparks())
	art.set_shader_parameter("fire", k if firing else 0.0)
	var light := 2.4 * k * fl if firing else 0.0
	return {"trigger": trig, "bolt": bolt, "mag": M.visible, "spent": SP.visible, "hand": hd[0], "case": C.visible, "cases": nc + (1 if C.visible else 0), "case_at": case_at, "flash": firing, "sparks": nsp, "charge": ch.x,
		"power": ch.y, "level": lv, "light": light, "light_at": EXIT + Vector3(0.0, 0.01, -0.06)}

## how the rifle turns in your right hand as it reloads (main adds it to the gun's place): [its turn up, its roll, up,
## across]: rolled over to its right and its muzzle up while the magazine is changed (the well and your left hand in
## sight, as the film shows), a jolt as the magazine goes home, as it is tapped and as the bolt catch snaps
static func tip(f: float) -> Vector4:
	if f < 0.0: return Vector4.ZERO
	var m := _k(f, 0.0, 0.14) * (1.0 - _k(f, 0.74, 0.92))
	var home := sin(clampf((f - R_HOME + 0.01) / 0.05, 0.0, 1.0) * PI); var tap := sin(clampf((f - R_TAP.x) / 0.05, 0.0, 1.0) * PI)
	var snap := sin(clampf((f - R_BOLT) / 0.05, 0.0, 1.0) * PI)
	return Vector4(0.20 * m + 0.03 * snap, -0.32 * m, 0.035 * m + 0.008 * home + 0.005 * tap, -0.035 * m)

## the times of the ticks every step seconds from a (a not one) to b that fall after prev, up to s
static func _times(prev: float, s: float, a: float, b: float, step: float) -> PackedFloat32Array:
	var out := PackedFloat32Array(); var lo := maxf(prev, a); var hi := minf(s, b)
	if hi <= lo: return out
	for i in range(int(floor((lo - a) / step)) + 1, int(floor((hi - a) / step)) + 1): out.push_back(a + i * step)
	return out
## its smoke, let out into the gun's smoke (GunSmoke, in the lens's space: xf the toy's place in it) s seconds after the last
## shot: each shot a pale puff blown out of the muzzle and a thread rising off it; then threads of smoke curling up off the
## muzzle for 2 seconds. Only in their time
static func smoke(g: Node3D, s: float, _dt: float, sm: GunSmoke, xf: Transform3D) -> void:
	var prev: float = g.get_meta("smoke_s", 9.0)
	if s < prev: prev = -0.001   # a new shot
	elif s - prev > 0.2: prev = s
	g.set_meta("smoke_s", s)
	var r := RandomNumberGenerator.new(); r.seed = int(s * 1000.0) * 31 + 7
	var top := EXIT + Vector3(0.0, 0.012, 0.010)
	if prev < 0.0:
		g.set_meta("smoke_turn", r.randf() * TAU)
		sm.emit(xf * (EXIT + Vector3(0.0, 0.002, -0.015)), xf.basis * Vector3(r.randf_range(-0.08, 0.08), r.randf_range(0.10, 0.2), -r.randf_range(0.5, 0.9)), 0.9, 0.025, 0.2, 0.5, "", 0.5)
		sm.emit(xf * top, xf.basis * Vector3(r.randf_range(-0.03, 0.03), r.randf_range(0.14, 0.22), -0.04), 2.0, 0.018, 0.12, 0.5, "wisp", 1.0)
	if prev < 2.1:
		var t0: float = g.get_meta("smoke_turn", 0.0)
		for ti in _times(prev, s, 0.10, 2.0, 0.05):
			var kk := sqrt(1.0 - (ti - 0.10) / 1.9)
			sm.emit(xf * (top + Vector3(r.randf_range(-0.002, 0.002), 0.0, r.randf_range(-0.003, 0.003))), xf.basis * Vector3(0.0, 0.12, -0.015), 2.2, 0.016, 0.09, 0.6 * kk,
				"wisp", 0.9, fposmod(t0 + ti * 0.8, TAU))
