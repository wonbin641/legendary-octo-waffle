class_name NerfArt
extends RefCounted
## Stage 5's toy assault rifle, the foam-dart blaster (너프 블래스터), as the owner's photographs and film show it (1.52.0):
## blue bead-blasted plastic with a white stripe and orange parts. Ahead, the orange muzzle cap (a slot cut back from its
## mouth on each side), the barrel's orange inner tube seen through a toothed window under the white stripe, the lower body
## with its orange sling mount; on top, the front lug and the orange rod rising from it to the clamp, the orange charging
## handle on the middle block (its knob at its back), the orange vent with its holes, the rear body with its raised rail
## and the round-cornered end cap; under it the magazine well (rows of little holes) and the magazine of clear orange
## plastic, eight foam darts in it (blue, orange rubber tips) on a follower and its spring; the white frame with its
## trigger window and the orange trigger in it, the release lever under its front, the grip (an orange panel on each side,
## ridges down its back, the orange loop under it). Black fingerless gloves: your right hand round the grip, its first
## finger on the trigger; your left under the lower body.
## As the film shows it: each shot a dart out of the muzzle (Darts: it flies, strikes, bounces off and lies where it
## falls), the trigger held back while it fires, the darts in the magazine going down. A reload: your finger presses the
## release and the empty magazine drops out; your left hand lets go, brings the next one up from below and pushes it home,
## goes up to the knob on top and draws the charging handle back, lets it snap forward and goes back under the body.
## Measured from the owner's side photograph (2000 x 1342, the blaster side-on: its muzzle at x 295, your hand's hold at
## x 1560, y 745), 0.272 mm a pixel; its top and its underside from the other two. ArtKit's shapes in a shader of its own
## (the blue, the white, the orange, the vent's holes, the muzzle's slots, the grip's panels, foam, the darts' tips, the
## glove's leather, skin); the magazine's shell in a see-through one. The toy's own frame, as every toy's: x to the
## right, y up, the muzzle toward -z, your hand's hold at 0.

const S := 0.000272
static func zp(px: float) -> float: return (px - 1560.0) * S
static func yp(py: float) -> float: return (745.0 - py) * S
## the side view's pixels [x, y] as the toy's own [z, y]
static func _px(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([zp(float(q[0])), yp(float(q[1]))])
	return out
## ...a point of it (at x)
static func p3(px: float, py: float, x := 0.0) -> Vector3: return Vector3(x, yp(py), zp(px))

const BORE_Y := 0.0577                  # the barrel's axis over your hand's hold (y 533)
const MUZZLE_Z := -0.3441               # the muzzle cap's mouth (x 295)
const EXIT := Vector3(0.0, BORE_Y, -0.352)   # just out of it
const SHOT_OUT := 0.7
## where a dart is seen to set off from, the toy at xf in the world and the eye at eye: along the line from the eye to the
## muzzle, SHOT_OUT from the eye (the toy in your hands is drawn in a lens of its own: there it is at the muzzle)
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * EXIT; return eye + (at - eye).normalized() * SHOT_OUT
const W := 0.0225                       # the body's half width (the photograph from above), the rail's on its top, the end cap's
const RAIL_HW := 0.0098
const CAP_HW := 0.0185
const TRIGGER_AT := Vector3(0.0, 0.0283, -0.0435); const TRIGGER_PULL := -0.26   # the trigger's pivot (at its top); pulled back this far
const RELEASE_AT := Vector3(0.0, -0.0041, -0.0811); const RELEASE_PRESS := -0.5  # the release lever's pivot; pressed
const INDEX_AT := Vector3(0.0262, 0.0045, -0.0285)   # your right first finger's knuckle (it follows the trigger)
const KNOB := Vector3(0.0, 0.1080, -0.1934)          # the charging handle's knob (where your fingers take it)
const TRAVEL := 0.052                                # ...drawn back this far
const MAG_Z := Vector2(-0.1782, -0.0979)             # the magazine: its front and back, its foot and top, its half width
const MAG_Y := Vector2(-0.1020, 0.0340)
const MAG_HW := 0.0095
const MAG_C := Vector3(0.0, -0.034, -0.13805)        # ...its middle
const ROWS := 8; const ROW0 := 0.0245; const PITCH := 0.0158   # the darts in it: how many, the top one's height, one above the next
const DART_R := 0.0064; const DART_L := 0.072; const TIP_L := 0.011   # a dart: its radius, its length, its rubber tip's
const RELOAD := 2.0                     # a reload's seconds (Weapons rifle: the empty magazine's fall is timed by it)

# what each surface is (UV2.x in the mesh): the shader's patterns
const PLAIN := 0; const BLUE := 1; const WHITE := 2; const ORANGE := 3; const FOAM := 4; const TIP := 5; const DARK := 6; const GLOVE := 7
const SKIN := 8; const VENT := 9; const MUZZLE := 10; const PANEL := 11
const C_BLUE := Color("1c62b0"); const C_BLUE_D := Color("15508f"); const C_WHITE := Color("e3e5e9"); const C_ORANGE := Color("f76b1c")
const C_ORANGE_D := Color("cf4a0c"); const C_VENT := Color("f47a22"); const C_FOAM := Color("2f7fd3"); const C_TIP := Color("f86a26")
const C_DARK := Color("0f0e13"); const C_INSIDE := Color("1e2652"); const C_SCREW := Color("2c2d33"); const C_SPRING := Color("8b8f96")

# ---------------- the outlines (the side photograph's pixels) ----------------
const WHITE_PX := [[412, 484], [412, 441], [414.5, 435], [419, 431], [1240, 430], [1376, 582], [1302, 612], [1181, 492], [420, 492], [414.5, 490]]
const LOWER_PX := [[409, 697], [409, 583], [412.5, 575], [419, 572], [697, 572], [699, 489], [1179, 489], [1301, 612], [1222, 617], [1222, 722], [895, 722], [895, 700]]
const STRIP_PX := [[412, 697], [895, 697], [895, 722], [420, 723], [413, 718]]
const LUG_PX := [[425, 438], [443, 400], [449, 396], [503, 396], [509, 400], [522, 438]]
const MID_PX := [[612, 434], [645, 366], [652, 361], [905, 368], [912, 373], [958, 434]]
const CLAMP_PX := [[656, 364], [661, 350], [668, 345], [737, 345], [743, 350], [747, 364]]
const VENT_PX := [[912, 373], [918, 369], [1166, 369], [1172, 374], [1124, 457], [964, 457]]
const REAR_PX := [[1145, 432], [1171, 375], [1179, 371], [1594, 371], [1600, 377], [1600, 574], [1594, 580], [1376, 582], [1240, 431]]
const RAIL_PX := [[1222, 378], [1222, 352], [1228, 346], [1296, 346], [1300, 351], [1338, 351], [1342, 346], [1478, 346], [1482, 351], [1500, 351], [1504, 346], [1580, 346],
	[1597, 364], [1597, 378]]
const TEETH_PX := [[[438, 489], [562, 489], [550, 516], [450, 516]], [[593, 489], [682, 489], [670, 516], [605, 516]], [[438, 575], [562, 575], [550, 550], [450, 550]],
	[[593, 575], [682, 575], [670, 550], [605, 550]]]
const MOUNT_PX := [[410, 612], [414, 608], [457, 607], [501, 631], [501, 689], [497, 693], [414, 693], [410, 689]]
const WELL_PX := [[864, 724], [870, 720], [1247, 720], [1247, 800], [1240, 815], [1225, 823], [882, 823], [868, 815], [864, 805]]
const FRAME_PX := [[1222, 617], [1302, 607], [1500, 595], [1500, 636], [1338, 636], [1312, 642], [1295, 654], [1290, 668], [1310, 726], [1500, 727], [1500, 758],
	[1432, 761], [1300, 761], [1242, 775], [1226, 771], [1222, 762]]
const GRIP_TOP_PX := [[1478, 597], [1600, 583], [1688, 585], [1696, 590], [1698, 606], [1696, 618], [1688, 624], [1624, 626], [1608, 640], [1599, 662], [1597, 700],
	[1608, 738], [1622, 762], [1636, 788], [1448, 790], [1440, 775], [1437, 760], [1478, 757]]
## the grip below the frame, across it at each height: [y, its front, its back]
const GRIP_SEC := [[765, 1438, 1622], [790, 1445, 1638], [820, 1454, 1653], [850, 1462, 1669], [880, 1470, 1683], [910, 1480, 1686], [940, 1485, 1652],
	[970, 1488, 1618], [995, 1490, 1592], [1004, 1494, 1584]]
const PANEL_PX := [[1512, 683], [1561, 683], [1565, 726], [1588, 744], [1612, 790], [1638, 855], [1652, 895], [1600, 940], [1592, 937], [1578, 905], [1548, 855],
	[1520, 800], [1497, 754], [1453, 741], [1515, 726]]
const TRIGGER_PX := [[1365, 638], [1455, 638], [1464, 648], [1468, 680], [1465, 712], [1458, 727], [1372, 728], [1366, 718], [1374, 700], [1379, 683], [1376, 664], [1368, 650]]
const RELEASE_PX := [[1250, 758], [1291, 758], [1293, 772], [1272, 800], [1260, 806], [1250, 797]]
## the screws in their holes: [x, y, how far out the face is]
const SCREWS := [[475, 417, 0.0214], [670, 384, 0.0226], [854, 384, 0.0226], [1252, 362, 0.0099], [1557, 362, 0.0099], [464, 596, 0.0226], [523, 661, 0.0226],
	[442, 708, 0.0218], [876, 786, 0.0231], [1229, 805, 0.0231], [1650, 505, 0.0186], [1646, 608, 0.0156]]
## the little holes in the well's sides, row by row: [y, how far out, x...]
const WELL_HOLES := [[741, 0.0235, [947, 1159]], [759, 0.0231, [929, 965, 1000, 1036, 1071, 1106, 1142, 1177]], [778, 0.0231, [947, 982, 1018, 1054, 1089, 1124, 1159]]]
## the barrel's inner tube seen through the window: [its radius, at the pixel x]
const BARREL_PX := [[0.0060, 692], [0.0060, 684], [0.0066, 682], [0.0066, 666], [0.0055, 662], [0.0055, 616], [0.0080, 603], [0.0080, 557], [0.0055, 544],
	[0.0055, 440], [0.0094, 434], [0.0094, 405]]

# ---------------- the shapes ----------------
## an outline side-on (the photograph's pixels) made a slab across the toy, hw either side of the middle
static func _slab(k: ArtKit, pts: Array, hw: float, bevel := 0.0015, x := 0.0) -> void: BottleArt._side(k, _px(pts), hw * 2.0, bevel, x)
## a screw sunk in its round hole in a face whose way out is d: the dark of the hole, the screw's head down in it, its cross
static func _screw(k: ArtKit, p: Vector3, d: Vector3, r := 0.0026) -> void:
	k.paint(C_DARK, 0.0, 0.9, DARK); BottleArt._along(k, p - d * 0.0003, d); k.cyl(r, r, 0.0005, 16); BottleArt._done(k)
	k.paint(C_SCREW, 0.5, 0.45, PLAIN); k.dome(p + d * 0.0001, d, r * 0.56, r * 0.22, 10)
	k.paint(C_DARK, 0.0, 0.8, DARK)
	for up: Vector3 in [Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, 1.0) if absf(d.z) < 0.5 else Vector3(1.0, 0.0, 0.0)]:
		k.toward(p + d * (0.0001 + r * 0.2), d, up); k.rbox(Vector3(r * 0.9, r * 0.16, r * 0.22), Vector3.ZERO, 0.00005, 1); k.pop()
## a slot with round ends sunk in a side face (x: the face, out its way), its middle at the pixel (px, py): h tall, w long, turned a
static func _slot(k: ArtKit, x: float, px: float, py: float, h: float, w: float, a := 0.0) -> void:
	k.at(Vector3(x, yp(py), zp(px)), Vector3(0.0, PI / 2.0, 0.0)); k.at(Vector3.ZERO, Vector3(0.0, 0.0, a))
	k.extrude(ArtKit.rrect(w, h, minf(w, h) * 0.49, 3), 0.0012, 0.0002, 1); k.pop(); k.pop()

## the body: the white stripe, the blue body and its parts, the vent, the rail and the end cap, the muzzle cap and the
## barrel's tube in its window, the sling mount, the magazine well, the white frame and the grip, its panels, ridges and
## loop, the screws
static func body(k: ArtKit) -> void:
	k.paint(C_WHITE, 0.0, 0.32, WHITE); _slab(k, WHITE_PX, W - 0.0010, 0.0015)
	k.paint(C_BLUE, 0.0, 0.55, BLUE)
	_slab(k, LOWER_PX, W, 0.0016); _slab(k, LUG_PX, W - 0.0012, 0.0024); _slab(k, [[508, 428], [618, 428], [613, 454], [519, 454]], W - 0.0006, 0.0012)
	_slab(k, MID_PX, W, 0.0035); _slab(k, [[668, 431], [690, 402], [858, 402], [885, 431]], W + 0.0004, 0.0012); _slab(k, CLAMP_PX, 0.0090, 0.0018)
	_slab(k, REAR_PX, W, 0.0035)
	_slab(k, [[1240, 431], [1330, 403], [1597, 403], [1597, 500], [1303, 500]], W + 0.0004, 0.0012)   # (the rear body's raised panels)
	_slab(k, [[1482, 418], [1582, 418], [1582, 458], [1482, 458]], W + 0.0008, 0.0012); _slab(k, [[1476, 478], [1582, 478], [1582, 486], [1476, 486]], W + 0.0006, 0.0008)
	_slab(k, [[1507, 542], [1585, 542], [1585, 565], [1507, 565]], W + 0.0005, 0.0010)
	_slab(k, [[668, 572], [870, 572], [895, 600], [895, 636], [700, 636], [668, 600]], W + 0.0004, 0.0012)   # (the lower body's: a plate, a rib, a step down)
	_slab(k, [[504, 588], [664, 588], [668, 596], [664, 603], [504, 603]], W + 0.0003, 0.0008)
	_slab(k, [[504, 603], [512, 603], [604, 645], [682, 645], [682, 653], [600, 653], [504, 610]], W + 0.0003, 0.0008)
	for t: Array in TEETH_PX: _slab(k, t, W - 0.0014, 0.0010)   # the window's teeth
	k.paint(C_BLUE_D, 0.0, 0.55, BLUE); _slab(k, RAIL_PX, RAIL_HW, 0.0016)   # the rail on top (darker), its pads along its top edges, the end cap
	for q: Vector2 in [Vector2(1228, 1296), Vector2(1342, 1478), Vector2(1504, 1580)]:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0034, 0.0014, (q.y - q.x) * S), Vector3(sx * (RAIL_HW - 0.0032), yp(346) + 0.0005, zp((q.x + q.y) * 0.5)), 0.0005, 1)
	k.rbox(Vector3(CAP_HW * 2.0, 0.0367, 0.0295), Vector3(0.0, 0.0756, 0.0250), 0.0080, 3)
	k.paint(C_BLUE_D, 0.0, 0.62, BLUE); _slab(k, STRIP_PX, W - 0.0008, 0.0012)   # (the darker strip along the lower body's foot)
	# the window's inside: dark, the barrel's tube in front of it
	k.paint(C_INSIDE, 0.0, 0.85, BLUE); _slab(k, [[412, 489], [692, 489], [692, 575], [412, 575]], 0.0012, 0.0004)
	# the magazine well: its sides, its front lip and its back, the dark up inside it and its sides in to the magazine;
	# its panel, its bar, its slot, its holes
	k.paint(C_BLUE, 0.0, 0.55, BLUE)
	for sx: float in [-1.0, 1.0]: BottleArt._side(k, _px(WELL_PX), 0.003, 0.001, sx * (W - 0.0010))
	k.rbox(Vector3(W * 2.0 + 0.001, yp(720) - yp(818), (895.0 - 864.0) * S), Vector3(0.0, (yp(720) + yp(818)) * 0.5, zp(879.5)), 0.0016, 2)
	k.rbox(Vector3(W * 2.0 + 0.001, yp(720) - yp(812), (1247.0 - 1226.0) * S), Vector3(0.0, (yp(720) + yp(812)) * 0.5, zp(1236.5)), 0.0016, 2)
	_slab(k, [[957, 640], [972, 624], [1182, 624], [1182, 742], [957, 742]], W + 0.0009, 0.0012); _slab(k, [[914, 789], [1192, 789], [1192, 799], [914, 799]], W + 0.0009, 0.0008)
	k.paint(C_BLUE_D, 0.0, 0.7, BLUE)
	var lin_w := W - 0.0025 - (MAG_HW + 0.0012)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(lin_w, yp(722) - yp(810), (1226.0 - 895.0) * S), Vector3(sx * (MAG_HW + 0.0012 + lin_w * 0.5), (yp(722) + yp(810)) * 0.5, zp(1060.5)), 0.0010, 1)
	k.rbox(Vector3((MAG_HW + 0.0012) * 2.0, yp(722) - yp(810), zp(1226) - MAG_Z.y - 0.0012), Vector3(0.0, (yp(722) + yp(810)) * 0.5, (zp(1226) + MAG_Z.y + 0.0012) * 0.5), 0.0008, 1)
	k.paint(C_DARK, 0.0, 0.9, DARK); k.rbox(Vector3(W * 2.0 - 0.005, 0.002, (1226.0 - 895.0) * S), Vector3(0.0, yp(722) + 0.001, zp(1060.5)), 0.0003, 1)
	for sx: float in [-1.0, 1.0]:
		_slot(k, sx * (W + 0.0001), 923, 692, 0.0082, 0.0042)   # (the well's slot, the end cap's)
		_slot(k, sx * (CAP_HW - 0.0004), 1648, 465, 0.0110, 0.0064)
		for row: Array in WELL_HOLES:
			for hx: int in row[2]:
				BottleArt._along(k, p3(float(hx), float(row[0]), sx * (float(row[1]) - 0.0002)), Vector3(sx, 0.0, 0.0)); k.cyl(0.0017, 0.0017, 0.0004, 12); BottleArt._done(k)
	# the vent: orange, the ribs across its top (its holes are the shader's)
	k.paint(C_VENT, 0.0, 0.3, VENT); _slab(k, VENT_PX, W + 0.0002, 0.0030)
	for i in 7: k.rbox(Vector3(0.030, 0.0016, 0.0026), Vector3(0.0, yp(369) + 0.0005, zp(965.0 + 30.0 * i)), 0.0006, 1)
	# the orange rod rising from the front lug to the clamp; the sling mount
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE)
	k.tube(ArtKit.spline([p3(505, 431), p3(540, 414), p3(590, 390), p3(630, 371), p3(652, 361), p3(668, 357)], 5), 0.0042, 14, true)
	_slab(k, MOUNT_PX, W + 0.0007, 0.0012)
	for sx: float in [-1.0, 1.0]: k.paint(C_DARK, 0.0, 0.9, DARK); _slot(k, sx * (W + 0.0003), 454, 650, 0.0092, 0.0050, 0.25)
	# the muzzle cap (its slots and its bore's dark are the shader's), the barrel's inner tube behind it in the window: thin,
	# a bulge in the middle of it, a ring at its back, thick where it goes into the cap
	k.paint(C_ORANGE, 0.0, 0.3, MUZZLE)
	M4Art.bore(k, -0.3112, [[0.0158, 0.0], [0.0160, 0.0062], [0.0167, 0.0065], [0.0171, 0.0075], [0.0171, 0.0305], [0.0168, 0.0318], [0.0160, 0.0327], [0.0150, 0.0329],
		[0.0105, 0.0329], [0.0092, 0.0325], [0.0074, 0.0323], [0.0068, 0.0315], [0.0068, 0.0120]], 32, BORE_Y)
	k.paint(C_ORANGE_D, 0.0, 0.35, ORANGE)
	var prof: Array = []
	for q: Array in BARREL_PX: prof.push_back([float(q[0]), (692.0 - float(q[1])) * S])
	M4Art.bore(k, zp(692), prof, 22, BORE_Y)
	# the frame and the grip: white; the pins in the frame's front
	k.paint(C_WHITE, 0.0, 0.3, WHITE)
	_slab(k, FRAME_PX, 0.0142, 0.0025); _slab(k, GRIP_TOP_PX, 0.0155, 0.0030); grip(k)
	for q: Vector2 in [Vector2(1248, 638), Vector2(1257, 730)]:
		for sx: float in [-1.0, 1.0]:
			k.paint(C_WHITE, 0.0, 0.3, WHITE); BottleArt._along(k, p3(q.x, q.y, sx * 0.0138), Vector3(sx, 0.0, 0.0)); k.cyl(0.0046, 0.0043, 0.0016, 18); BottleArt._done(k)
			k.paint(Color("b9bcc2"), 0.0, 0.5, WHITE); k.toward(p3(q.x, q.y, sx * 0.01545), Vector3(sx, 0.0, 0.0), Vector3(0.0, 1.0, 0.4)); k.rbox(Vector3(0.0062, 0.0009, 0.0006), Vector3.ZERO, 0.0001, 1); k.pop()
	# the grip's ridges down its back
	var r0 := p3(1611, 744); var r1 := p3(1681, 874); var e := (r1 - r0).normalized(); var n := Vector3(0.0, -e.z, e.y)
	if n.z < 0.0: n = -n
	k.paint(C_WHITE, 0.0, 0.32, WHITE)
	for i in 10:
		var at := r0.lerp(r1, (i + 0.5) / 10.0) + n * 0.0004
		k.toward(at, n, e); k.rbox(Vector3(0.019, 0.0021, 0.0034), Vector3.ZERO, 0.0008, 2); k.pop()
	# the orange: the grip's panels, the trigger's lock knob, the loop under the grip
	k.paint(C_ORANGE, 0.0, 0.5, PANEL); _slab(k, PANEL_PX, 0.0168, 0.0012)
	k.paint(Color("d85710"), 0.0, 0.5, PANEL)
	for dz: float in [-0.0015, 0.0015]: k.rbox(Vector3(0.0342, 0.0060, 0.0009), Vector3(0.0, yp(704), zp(1537) + dz), 0.0002, 1)   # (the marks on its top tab)
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE); k.rbox(Vector3(0.0105, 0.0128, 0.0105), Vector3(0.0, yp(784), zp(1426)), 0.0046, 3)
	k.tube(ArtKit.spline([p3(1686, 896), p3(1684, 925), p3(1668, 955), p3(1650, 975), p3(1628, 982), p3(1600, 983), p3(1585, 992)], 5), 0.0022, 12, true)
	# the screws
	for q: Array in SCREWS:
		for sx: float in [-1.0, 1.0]: _screw(k, p3(float(q[0]), float(q[1]), sx * float(q[2])), Vector3(sx, 0.0, 0.0))
	for q: Vector3 in [Vector3(1486, 840, 0.0), Vector3(1664, 864, 0.0), Vector3(1563, 993, 0.0)]:   # (the grip's, on its round)
		for sx: float in [-1.0, 1.0]:
			var gs := _grip_side(q.x, q.y, sx); _screw(k, gs[0], gs[1], 0.0024)

## the grip under the frame: round-cornered across, as wide as the frame, its back leaning back (GRIP_SEC), its foot rounded
static func grip(k: ArtKit) -> void:
	var secs: Array = []
	for q: Array in GRIP_SEC:
		var f := zp(float(q[1])); var b := zp(float(q[2])); var a := lerpf(0.0158, 0.0150, (float(q[0]) - 765.0) / 240.0)
		secs.push_back([Vector3(0.0, yp(float(q[0])), (f + b) * 0.5), Vector3(a, 0.0, 0.0), Vector3(0.0, 0.0, (b - f) * 0.5), 3.2])
	CapArt._loft(k, secs, 28, Vector2(0.0, 0.25))
## a point on the grip's side (sx: which) at the pixel (px, py), and its way out there
static func _grip_side(px: float, py: float, sx: float) -> Array:
	var i := 0
	while i < GRIP_SEC.size() - 2 and float(GRIP_SEC[i + 1][0]) < py: i += 1
	var qa: Array = GRIP_SEC[i]; var qb: Array = GRIP_SEC[i + 1]; var t := clampf((py - float(qa[0])) / (float(qb[0]) - float(qa[0])), 0.0, 1.0)
	var f := lerpf(float(qa[1]), float(qb[1]), t); var b := lerpf(float(qa[2]), float(qb[2]), t)
	var hb := (b - f) * 0.5 * S; var u := clampf(absf(zp(px) - zp((f + b) * 0.5)) / hb, 0.0, 0.97); var a := 0.0155
	var x := a * pow(1.0 - pow(u, 3.2), 1.0 / 3.2); var sz := signf(zp(px) - zp((f + b) * 0.5))
	var nrm := Vector3(sx * pow(x / a, 2.2) / a, 0.0, sz * pow(u, 2.2) / hb).normalized()
	return [Vector3(sx * x, yp(py), zp(px)), nrm]

## the charging handle: a flat orange bar on the middle block (on, hidden, under the clamp), a slot along its top, the knob
## at its back for your fingers
static func handle(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE)
	k.rbox(Vector3(0.0116, yp(350) - yp(367), zp(868) - zp(655)), Vector3(0.0, (yp(350) + yp(367)) * 0.5, (zp(655) + zp(868)) * 0.5), 0.0018, 2)
	k.rbox(Vector3(0.0144, yp(341) - yp(366), zp(868) - zp(828)), Vector3(0.0, (yp(341) + yp(366)) * 0.5, (zp(828) + zp(868)) * 0.5), 0.0034, 3)
	k.paint(C_ORANGE_D, 0.0, 0.5, ORANGE); k.rbox(Vector3(0.0050, 0.0010, zp(818) - zp(752)), Vector3(0.0, yp(350) + 0.0002, (zp(752) + zp(818)) * 0.5), 0.0004, 1)
	for i in 3: k.rbox(Vector3(0.0150, 0.0008, 0.0012), Vector3(0.0, yp(341) + 0.0002, zp(836.0 + 12.0 * i)), 0.0003, 1)   # (grooves across the knob)

## the trigger (about its pivot): its face hollowed for your finger, three little holes in its sides
static func trigger(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE); k.push(Transform3D(Basis.IDENTITY, -TRIGGER_AT)); _slab(k, TRIGGER_PX, 0.0060, 0.0016)
	for q: Vector2 in [Vector2(1405, 652), Vector2(1415, 682), Vector2(1406, 712)]:
		for sx: float in [-1.0, 1.0]:
			k.paint(Color("2a1206"), 0.0, 0.8, DARK); BottleArt._along(k, p3(q.x, q.y, sx * 0.0058), Vector3(sx, 0.0, 0.0)); k.cyl(0.0012, 0.0012, 0.0004, 10); BottleArt._done(k)
	k.pop()
## the release lever under the frame's front (about its pivot)
static func release(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE); k.push(Transform3D(Basis.IDENTITY, -RELEASE_AT)); _slab(k, RELEASE_PX, 0.0050, 0.0014); k.pop()

## a foam dart lying along the toy's z, the front of its tip at `front`: its orange rubber tip, the blue foam behind it, its
## back end hollow
static func dart(k: ArtKit, front: Vector3, n := 16) -> void:
	k.paint(C_TIP, 0.0, 0.55, TIP)
	M4Art.bore(k, front.z + TIP_L, [[DART_R * 0.97, 0.0], [DART_R * 0.985, TIP_L * 0.55], [DART_R * 0.90, TIP_L * 0.82], [DART_R * 0.62, TIP_L * 0.97], [0.0, TIP_L]], n, front.y, front.x)
	k.paint(C_FOAM, 0.0, 0.92, FOAM)
	M4Art.bore(k, front.z + DART_L, [[DART_R * 0.42, 0.005], [DART_R * 0.52, 0.0], [DART_R, 0.0], [DART_R, DART_L - TIP_L + 0.001]], n, front.y, front.x)
## the magazine's clear shell (see-through): its walls, its foot thicker with a lip round it, the feed lips at its top
static func shell(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 0.2, PLAIN)
	k.rbox(Vector3(MAG_HW * 2.0, MAG_Y.y - MAG_Y.x, MAG_Z.y - MAG_Z.x), MAG_C, 0.0022, 2)
	k.rbox(Vector3(MAG_HW * 2.0 + 0.0018, 0.0055, MAG_Z.y - MAG_Z.x + 0.0018), Vector3(0.0, MAG_Y.x + 0.0028, MAG_C.z), 0.0012, 2)
	for sx: float in [-1.0, 1.0]:
		k.rbox(Vector3(0.0034, 0.0026, 0.058), Vector3(sx * (MAG_HW - 0.0013), MAG_Y.y + 0.0008, MAG_C.z + 0.004), 0.0008, 1)
		for i in 6: k.rbox(Vector3(0.0012, 0.016, 0.0018), Vector3(sx * (MAG_HW + 0.0004), -0.031, zp(940.0 + 40.0 * i)), 0.0005, 1)   # (ribs down its sides)
## what is in it: n darts stacked from the top, the follower under them, its flat spring down to the foot
static func darts_in(k: ArtKit, n: int) -> void:
	for i in n: dart(k, Vector3(0.0, ROW0 - i * PITCH, MAG_Z.x + 0.0025), 14)
	var fy := ROW0 - (n - 1) * PITCH - DART_R - 0.0006 if n > 0 else MAG_Y.y - 0.0028   # (the follower's top)
	k.paint(C_ORANGE, 0.0, 0.35, ORANGE)
	k.rbox(Vector3(MAG_HW * 2.0 - 0.003, 0.0035, MAG_Z.y - MAG_Z.x - 0.0045), Vector3(0.0, fy - 0.00175, MAG_C.z), 0.0008, 1)
	var top := fy - 0.0035; var foot := MAG_Y.x + 0.0058; var path := PackedVector3Array()
	for j in 11: path.push_back(Vector3(0.0, lerpf(top, foot, j / 10.0), MAG_C.z + (0.031 if j % 2 == 0 else -0.031)))
	k.paint(C_SPRING, 0.7, 0.35, PLAIN); k.tube(path, 0.0007, 6, true)

# ---------------- your hands ----------------
const G_O := Vector3(0.0, -0.030, 0.0012)   # the grip's middle where your hand holds it, its lean back: your right hand is shaped in its own
const G_LEAN := 0.30                        # frame (the grip upright, its front toward -z) and leant with it
static func _g(v: Vector3) -> Vector3:
	return G_O + Vector3(v.x, 0.0, 0.0) + Vector3(0.0, cos(G_LEAN), -sin(G_LEAN)) * v.y + Vector3(0.0, sin(G_LEAN), cos(G_LEAN)) * v.z
## your right hand round the grip (gloved, the fingers bare from their middles): its palm round the grip's right side and its
## back, three fingers round its front and back along its left; its thumb along the frame's left, its forearm (the first
## finger is its own)
static func right_hand(k: ArtKit) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	var band: Array = []
	for q: Array in [[Vector3(0.0262, -0.004, -0.012), 0.020, 0.074], [Vector3(0.0275, -0.003, 0.004), 0.024, 0.082], [Vector3(0.0255, -0.002, 0.020), 0.026, 0.088],
			[Vector3(0.0170, 0.000, 0.0335), 0.028, 0.092], [Vector3(0.0020, 0.002, 0.0395), 0.028, 0.090], [Vector3(-0.0120, 0.008, 0.0340), 0.026, 0.072],
			[Vector3(-0.0205, 0.014, 0.0200), 0.022, 0.050]]:
		band.push_back([_g(q[0]), q[1], q[2]])
	CapArt._band(k, band, Vector3(0.0, cos(G_LEAN), -sin(G_LEAN)))
	for q: Array in [[0.0165, 1.0], [-0.0025, 0.96], [-0.0205, 0.86]]:
		var y: float = q[0]; var s: float = q[1]; var pts: Array = []; var rs: Array = []
		for p: Vector3 in [Vector3(0.0255, y, -0.010), Vector3(0.0225, y, -0.026), Vector3(0.0060, y, -0.0372), Vector3(-0.0110, y, -0.0345), Vector3(-0.0230, y, -0.0215),
				Vector3(-0.0250, y, -0.0040)]: pts.push_back(_g(p))
		for r: float in [0.0100, 0.0097, 0.0094, 0.0091, 0.0088, 0.0082]: rs.push_back(r * s)
		if s < 0.9: pts.pop_back(); rs.pop_back()   # (the little finger shorter)
		CapArt._finger(k, pts, rs, 0.44, _g(Vector3(0.0, y, -0.006)))
	CapArt._finger(k, [Vector3(-0.0205, 0.004, 0.012), Vector3(-0.0255, 0.0140, -0.006), Vector3(-0.0262, 0.0215, -0.030), Vector3(-0.0250, 0.0245, -0.052)],
		[0.0125, 0.0115, 0.0108, 0.0098], 0.30, Vector3(0.050, 0.010, -0.030))
	CapArt._arm(k, [Vector3(0.010, -0.058, 0.044), Vector3(0.019, -0.086, 0.082), Vector3(0.026, -0.106, 0.113)], [Vector3(0.026, -0.105, 0.112), Vector3(0.032, -0.119, 0.135)],
		[Vector3(0.032, -0.121, 0.138), Vector3(0.044, -0.180, 0.240), Vector3(0.055, -0.238, 0.332)], Vector3(1.0, 0.2, 0.0).normalized())
## ...its first finger (from its knuckle: its node turns it as the trigger comes back, and down onto the release), forward
## along the frame's right, in through the trigger window and round the trigger's face
static func right_index(k: ArtKit) -> void:
	var pts: Array = []
	for p: Vector3 in [Vector3(0.0262, 0.0045, -0.0285), Vector3(0.0235, 0.0095, -0.0465), Vector3(0.0135, 0.0150, -0.0590), Vector3(0.0010, 0.0170, -0.0612),
			Vector3(-0.0105, 0.0160, -0.0570), Vector3(-0.0165, 0.0140, -0.0505)]: pts.push_back(p - INDEX_AT)
	CapArt._finger(k, pts, [0.0098, 0.0095, 0.0091, 0.0088, 0.0085, 0.0080], 0.45, Vector3(0.0, 0.015, -0.046) - INDEX_AT)

const ELBOW := Vector3(-0.30, -0.44, 0.04)   # your left elbow: low on the left
## your left hand cupping something from below (a box hw either side of the middle, its foot at bot, cz along it): the palm
## under it, the four fingers up its right side (the first one foremost), the thumb along its left; the wrist, the cuff and
## the sleeve down to the left toward your elbow
static func _cup(k: ArtKit, hw: float, bot: float, cz: float, reach: float) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	CapArt._band(k, [[Vector3(-hw - 0.010, bot - 0.004, cz + 0.008), 0.024, 0.078], [Vector3(-hw + 0.006, bot - 0.012, cz + 0.002), 0.024, 0.084],
		[Vector3(hw - 0.006, bot - 0.012, cz - 0.002), 0.022, 0.084], [Vector3(hw + 0.008, bot - 0.006, cz - 0.004), 0.020, 0.080]], Vector3(0.0, 0.0, 1.0), 2.6, Vector2(0.8, 0.5))
	for q: Array in [[-0.029, 1.0], [-0.010, 1.04], [0.009, 0.98], [0.026, 0.86]]:
		var zf: float = cz + float(q[0]); var s: float = q[1]; var rs: Array = []
		var pts: Array = [Vector3(hw + 0.008, bot - 0.006, zf), Vector3(hw + 0.0115, bot + 0.008, zf), Vector3(hw + 0.011, bot + 0.022 * s, zf), Vector3(hw + 0.0085, bot + reach * s, zf),
			Vector3(hw + 0.002, bot + reach * s + 0.009, zf)]
		for r: float in [0.0098, 0.0095, 0.0092, 0.0088, 0.0083]: rs.push_back(r * minf(s, 1.0))
		CapArt._finger(k, pts, rs, 0.42, Vector3(0.0, bot + reach * 0.5, zf))
	CapArt._finger(k, [Vector3(-hw - 0.008, bot - 0.002, cz - 0.012), Vector3(-hw - 0.0105, bot + 0.012, cz - 0.026), Vector3(-hw - 0.0095, bot + 0.020, cz - 0.046),
		Vector3(-hw - 0.008, bot + 0.024, cz - 0.064)], [0.0130, 0.0120, 0.0112, 0.0100], 0.36, Vector3(0.0, bot + 0.010, cz - 0.030))
	var w0 := Vector3(-hw - 0.016, bot - 0.010, cz + 0.020); var d := (ELBOW - w0).normalized()
	CapArt._arm(k, [w0, w0 + d * 0.035, w0 + d * 0.07], [w0 + d * 0.068, w0 + d * 0.09], [w0 + d * 0.092, w0 + d * 0.2, w0 + d * 0.31], Vector3(-1.0, 0.2, 0.0).normalized())
## ...under the lower body (where it rests)
static func left_guard(k: ArtKit) -> void: _cup(k, W, yp(722), -0.255, 0.030)
## ...under the next magazine (as it sits home: the hand goes with it)
static func left_hold(k: ArtKit) -> void: _cup(k, MAG_HW, MAG_Y.x, MAG_C.z, 0.036)

# ---------------- the materials ----------------
## the toy's make: the blue (bead-blasted: a fine stipple, its edges catching the light), the white (smooth, a little
## glossy), the orange (glossy, a little light coming through it at its edges; the vent's holes in its sides, the muzzle
## cap's slots and its bore's dark, the grip's panels stippled), foam (matte, its pores), the darts' rubber tips, the dark
## of the holes, the glove's leather, skin (a nail: extra); lit by the place's own light with a soft studio in its
## reflections. In your hands: it marks its pixels as the rest of the gun's (MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
varying vec3 opos; varying vec3 onrm; varying vec3 ovd;
%s
const vec3 S_TOP = vec3(0.86, 0.84, 0.8); const vec3 S_MID = vec3(0.34, 0.31, 0.28); const vec3 S_BOT = vec3(0.06, 0.055, 0.05);
const vec2 VH[7] = { vec2(-0.15586, 0.09602), vec2(-0.14634, 0.09602), vec2(-0.13600, 0.09602), vec2(-0.12539, 0.09602), vec2(-0.15096, 0.08949), vec2(-0.14090, 0.08949), vec2(-0.13056, 0.08949) };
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
// a round hole in a flat face: p across the face from its middle, vp how far the eye's ray goes across for each metre it goes
// in, rh its radius: how deep the ray is when it meets the hole's wall
float hole_depth(vec2 p, vec2 vp, float rh) {
	float a = max(dot(vp, vp), 1e-6); float b = dot(p, vp); float c = dot(p, p) - rh * rh;
	return (-b + sqrt(max(b * b - a * c, 0.0))) / a;
}
void vertex() {
	opos = VERTEX; onrm = NORMAL;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ovd = transpose(mat3(MODEL_MATRIX)) * (wp - INV_VIEW_MATRIX[3].xyz);   // (the eye's ray in the mesh's own frame: its rotation's transpose undoes it)
}
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec4 nz = tri(opos * 16.0, onrm); vec4 fz = tri(opos * vec3(70.0, 70.0, 22.0), onrm);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	vec3 glow = vec3(0.0);
	if (pat == 1) {   // the blue: bead-blasted, a fine stipple, its edges catching the light
		float st = tri(opos * 380.0, onrm).r; float sp = tri(opos * 900.0 + 0.5, onrm).g;
		base *= (0.94 + 0.12 * nz.b) * (1.0 + (st - 0.5) * 0.25 * near_k);
		rough = clamp(rough + (st - 0.5) * 0.2 + (sp - 0.5) * 0.1, 0.28, 0.95);
		base = mix(base, base * 1.45 + vec3(0.0, 0.01, 0.03), edge * 0.5);
	} else if (pat == 2) {   // the white: smooth, a little glossy
		base *= 0.96 + 0.06 * nz.g + 0.03 * fz.b * near_k;
		rough = clamp(rough + (fz.b - 0.5) * 0.08, 0.12, 0.9);
		base = mix(base, min(base * 1.06, vec3(1.0)), edge * 0.4);
	} else if (pat == 3 || pat == 9 || pat == 10 || pat == 11) {   // the orange: glossy, a little light coming through it at its edges
		base *= 0.96 + 0.08 * nz.b;
		if (pat == 11) {   // the grip's panels: stippled
			float st = tri(opos * 520.0, onrm).r; base *= 1.0 + (st - 0.5) * 0.3 * near_k; rough = clamp(rough + (st - 0.5) * 0.3, 0.2, 1.0);
		}
		glow += base * (0.05 + 0.12 * edge);
		if (pat == 9 && abs(onrm.x) > 0.6) {   // the vent: its holes in its sides
			vec3 vd = normalize(ovd); float cv = max(abs(dot(vd, onrm)), 0.12);
			float best = 1.0; vec2 q = vec2(0.0);
			for (int i = 0; i < 7; i++) { vec2 dq = opos.zy - VH[i]; float dd = length(dq); if (dd < best) { best = dd; q = dq; } }
			float rh = 0.0024; float ha = max(fwidth(best), 0.00005);
			float inside = 1.0 - smoothstep(rh - ha, rh + ha, best);
			float t = hole_depth(q, vec2(vd.z, vd.y) / cv, rh);
			base = mix(base, base * 0.5 * exp(-t / 0.003), inside); rough = mix(rough, 0.7, inside); glow *= 1.0 - inside;
			float rim = (1.0 - smoothstep(rh, rh + 0.0007, best)) * (1.0 - inside);
			base = mix(base, base * 1.25, rim * 0.5);
		}
		if (pat == 10) {   // the muzzle cap: the bore dark deeper in, a slot cut back from the mouth on each side
			float rr = length(opos.xy - vec2(0.0, 0.0577));
			float bore = 1.0 - smoothstep(0.0076, 0.0082, rr);
			float deep = clamp((opos.z + 0.3441) / 0.004, 0.0, 1.0);
			base = mix(base, base * mix(0.5, 0.03, deep), bore); glow *= 1.0 - bore; rough = mix(rough, 0.8, bore * deep);
			// (the slot: round at its back, open at the mouth; its upper wall in shadow, its lower one catching the light)
			vec2 sq = abs(vec2(opos.z + 0.3343, opos.y - 0.0563)) - vec2(0.0098 - 0.0024, 0.0);
			float sd = length(max(sq, 0.0)) + min(max(sq.x, sq.y), 0.0) - 0.0024; float sa = max(fwidth(sd), 0.00004);
			float side = smoothstep(0.6, 0.8, abs(onrm.x));
			float slot = (1.0 - smoothstep(-sa, sa, sd)) * side;
			float v = clamp((opos.y - 0.0539) / 0.0048, 0.0, 1.0);
			base = mix(base, base * mix(0.62, 0.07, smoothstep(0.15, 0.75, v)), slot); glow *= 1.0 - slot * 0.8; rough = mix(rough, 0.7, slot);
			base = mix(base, base * 1.25, (1.0 - smoothstep(0.0, 0.0005, abs(sd))) * side * step(opos.y, 0.0563) * 0.6);
		}
	} else if (pat == 4) {   // foam: matte, its pores
		float po = tri(opos * 1400.0, onrm).r;
		base *= (0.9 + 0.18 * nz.g) * (1.0 - smoothstep(0.62, 0.8, po) * 0.35 * near_k); rough = 0.95;
	} else if (pat == 5) {   // a dart's rubber tip
		base *= 0.92 + 0.1 * fz.b; rough = clamp(rough + (fz.r - 0.5) * 0.15, 0.3, 0.9);
	} else if (pat == 6) {   // the dark of a hole
		rough = 0.9;
	} else if (pat == 7) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 8) {   // skin (a nail: extra)
		base *= 0.92 + 0.14 * nz.b + 0.06 * fz.g * near_k;
		base = mix(base, base * vec3(1.08, 0.9, 0.88), smoothstep(0.55, 0.8, nz.r) * 0.45);
		if (extra > 0.5) { rough = 0.26; base *= 1.04; }
	}
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough;
	vec3 n = NORMAL; vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = max(mix(vec3(0.04), base, metal), vec3(0.06));
	vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) + glow);
}
"""
static var _sh: Shader = null
static func mat() -> ShaderMaterial:
	if _sh == null: _sh = Shader.new(); _sh.code = SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND, Gfx.ALBEDO_GLSL]
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.9)
	return m

## the magazine's shell: clear orange plastic (what is in it seen through it, tinted), the room's light in it at its edges
## and caught along them through its thickness, scuffed; its foot frosted
const CLEAR := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 opos; varying vec3 onrm;
%s
const vec3 S_TOP = vec3(0.74, 0.71, 0.66); const vec3 S_MID = vec3(0.27, 0.25, 0.23); const vec3 S_BOT = vec3(0.05, 0.045, 0.04);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
void vertex() { opos = VERTEX; onrm = NORMAL; }
void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float nv = abs(dot(n, VIEW));
	float fr = 0.04 + 0.96 * pow(1.0 - nv, 4.0);
	vec3 r = reflect(-VIEW, n);
	vec3 s = sky(r) + vec3(1.6) * smoothstep(0.86, 0.97, dot(r, normalize(vec3(0.45, 0.75, 0.3)))) + vec3(0.9) * smoothstep(0.92, 0.99, dot(r, normalize(vec3(-0.5, 0.6, -0.4))));
	vec3 tint = vec3(0.95, 0.36, 0.12);
	float sc = texture(noise_tex, vec2(opos.z * 40.0, (opos.x + opos.y) * 3.0)).r;
	float rim = 1.0 - smoothstep(0.08, 0.35, nv);
	float foot = 1.0 - smoothstep(-0.0962, -0.0955, opos.y);
	vec3 c = mix(tint * 0.26, s, fr) + tint * rim * 0.45 + tint * foot * 0.3;
	float a = 0.42 + fr * 0.45 + rim * 0.25 + foot * 0.3 + smoothstep(0.8, 0.95, sc) * 0.06;
	ALBEDO = albedo_of(c); ALPHA = clamp(a, 0.0, 1.0);
}
"""
static var _clear_sh: Shader = null
static func clear_mat() -> ShaderMaterial:
	if _clear_sh == null: _clear_sh = Shader.new(); _clear_sh.code = CLEAR % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _clear_sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return m

# ---------------- the blaster in your hands ----------------
## a magazine: its shell, the darts in it (as many as `n`: made once for each count)
static func _magazine(g: Node3D, name: String, art: Material, clear: Material, n: int) -> Node3D:
	var M := Node3D.new(); M.name = name; g.add_child(M)
	BottleArt._mi(M, "nf_shell", shell, clear, "shell"); var ld := BottleArt._mi(M, "nf_load%d" % n, func(k: ArtKit) -> void: darts_in(k, n), art, "load"); ld.set_meta("n", n)
	return M
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(); var clear := clear_mat(); g.set_meta("mat", art)
	BottleArt._mi(g, "nf_body", body, art, "body"); BottleArt._mi(g, "nf_handle", handle, art, "slide")
	BottleArt._mi(g, "nf_trigger", trigger, art, "trigger").position = TRIGGER_AT; BottleArt._mi(g, "nf_release", release, art, "release").position = RELEASE_AT
	_magazine(g, "mag", art, clear, ROWS)
	var sp := _magazine(g, "spent", art, clear, 0); sp.visible = false
	for mi: Node in sp.get_children(): mi.set_meta("no_clear", true)
	BottleArt._mi(g, "nf_rhand", right_hand, art, "rhand"); BottleArt._mi(g, "nf_rindex", right_index, art, "rindex").position = INDEX_AT
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	BottleArt._mi(H, "nf_lguard", left_guard, art, "guard"); BottleArt._mi(H, "nf_lhold", left_hold, art, "hold").set_meta("no_clear", true)
	BottleArt._mi(H, "cg_lpinch", CapArt.left_pinch, art, "pinch").set_meta("no_clear", true)
	pose(g, -1.0, 30.0, 30.0, 9.0)
	return g

## how many darts the magazine shows for mag rounds of max_mag
static func shown(mag: float, max_mag: float) -> int: return clampi(ceili(mag / maxf(max_mag, 1.0) * ROWS - 0.001), 0, ROWS)
static func _load(M: Node3D, art: Material, n: int) -> void:
	var ld: MeshInstance3D = M.get_node("load")
	if int(ld.get_meta("n", -1)) != n: ld.mesh = M4Art.built("nf_load%d" % n, func(k: ArtKit) -> void: darts_in(k, n)); ld.set_meta("n", n)

## 0 before a, 1 after b, eased between
static func _k(f: float, a: float, b: float) -> float: return BottleArt._ease((f - a) / (b - a))
const R_PRESS := Vector2(0.0, 0.05)    # your finger down onto the release, and pressing it
const R_DROP := 0.05                   # (the sounds: the magazine out, the next one home, the handle back, the handle home)
const R_LET := Vector2(0.06, 0.18)     # your left hand off the body and down, for the next magazine
const R_RISE := Vector2(0.30, 0.46)    # up with it from below to the well's mouth
const R_IN := Vector2(0.46, 0.55)      # pushed home
const R_HOME := 0.55
const R_OFF := Vector2(0.56, 0.61)     # your hand off it, down and out to the left
const R_UP := Vector2(0.61, 0.69)      # up to the knob on top
const R_BACK := 0.70
const R_PULL := Vector2(0.70, 0.80)    # the handle drawn back (held there till 0.83)
const R_SNAP := 0.84
const R_LETGO := Vector2(0.83, 0.845)  # let go of: it snaps forward
const R_AWAY := Vector2(0.85, 0.90)    # your hand off the top, down and out to the left
const R_RETURN := Vector2(0.90, 0.97)  # back under the body
const FALL_G := 6.0                    # the empty magazine's fall (metres a second each second: slower than a stone's, to be seen go)
const MAG_LOW := Vector3(-0.09, -0.24, 0.07); const MAG_TILT := Vector3(0.35, 0.25, 0.55)   # where the next magazine comes from (out of sight), how it is turned
const MAG_PRE := Vector3(0.0, -0.056, 0.0)   # at the well's mouth, its top just in
const FG := Vector3(0.0, 0.006, -0.255)      # your left hand's hold under the body (it turns about there as it lets go)
const AWAY := Vector3(-0.07, -0.22, 0.10); const AWAY_ROT := Vector3(0.5, 0.4, 0.6)   # ...where it goes, and how it turns
## the next magazine as a reload goes (from its place home in the well)
static func mag_xf(f: float) -> Transform3D:
	if f < 0.0 or f >= R_IN.y: return Transform3D.IDENTITY
	if f < R_IN.x:
		var u := _k(f, R_RISE.x, R_RISE.y); var b := Basis.from_euler(MAG_TILT * (1.0 - u))
		var at := MAG_LOW.lerp(MAG_PRE, u) + Vector3(0.0, 0.0, -0.03 * sin(u * PI))
		return Transform3D(b, at + MAG_C - b * MAG_C)
	return Transform3D(Basis.IDENTITY, MAG_PRE * (1.0 - _k(f, R_IN.x, R_IN.y)))
## the empty magazine let go (from its place home in the well): it falls as you see it, keeping the way it was going as it
## was let go (the blaster rolling over and to the left in your hand flings it to the left, out from behind your fist), a
## little away from you, tumbling forward, whatever the blaster does meanwhile (tip, which main adds to its place, is
## taken back off the fall)
static func spent_xf(f: float) -> Transform3D:
	var t := maxf(0.0, (f - R_DROP) * RELOAD)
	var t0 := tip(R_DROP); var tn := tip(f)
	var r0 := Basis.from_euler(Vector3(t0.x, 0.0, t0.y)); var r := Basis.from_euler(Vector3(tn.x, 0.0, tn.y)); var ri := r.inverse()
	var tumble := Basis(Vector3(1.0, 0.0, 0.25).normalized(), -2.2 * t * t)
	var b := ri * tumble * r0
	var at := ri * (mag_seen(R_DROP) + fling() * t + Vector3(0.0, -0.5 * FALL_G * t * t, -0.03 * t) - Vector3(tn.w, tn.z, 0.0))
	return Transform3D(b, at - b * MAG_C)
## where the magazine's middle is as you see it at f, home in the well (the blaster's turn in your hand put on: tip)
static func mag_seen(f: float) -> Vector3:
	var tn := tip(f); return Basis.from_euler(Vector3(tn.x, 0.0, tn.y)) * MAG_C + Vector3(tn.w, tn.z, 0.0)
## ...and the way it is going as it is let go (metres a second, as you see it), which it keeps as it falls
static func fling() -> Vector3:
	return (mag_seen(R_DROP + 0.001) - mag_seen(R_DROP)) / (0.001 * RELOAD)
## your left hand letting go of the body (u 0: under it, 1: gone down out of the way), turning about its hold
static func _let_go(u: float) -> Transform3D:
	var b := Basis.from_euler(AWAY_ROT * u); return Transform3D(b, FG - b * FG + AWAY * u)
## your left hand pinching the knob from behind (CapArt.left_pinch: its fingers along the top toward the muzzle, the thumb
## on the knob's left, the first finger on its right, the others curled down the right side; the forearm back toward you,
## down and to the left), the handle drawn back z
static func _pinch(z: float) -> Transform3D:
	var arm := Vector3(-0.55, -0.66, 0.52).normalized(); var th := Vector3(-1.0, 0.45, 0.0); th = (th - arm * th.dot(arm)).normalized()
	return Transform3D(Basis(th.cross(arm), th, arm), KNOB + Vector3(0.0, 0.003, z))
## ...on its way up from (or down to) the left, out of sight
static func _pinch_off(u: float) -> Transform3D:
	var at := _pinch(0.0); var off := Transform3D(Basis.from_euler(Vector3(0.4, 0.0, -0.7)) * at.basis, at.origin + Vector3(-0.12, -0.16, 0.08))
	return off.interpolate_with(at, u)
## your left hand as a reload goes (f): ["guard", "hold" or "pinch", its place]
static func left_hand(f: float, slide_z: float) -> Array:
	if f < R_LET.x or f >= R_RETURN.y: return ["guard", Transform3D.IDENTITY]
	if f < R_LET.y: return ["guard", _let_go(_k(f, R_LET.x, R_LET.y))]
	if f < R_RISE.x: return ["hold", mag_xf(R_RISE.x)]   # (out of sight below, with the next one)
	if f < R_HOME: return ["hold", mag_xf(f)]
	if f < R_OFF.y: var u := _k(f, R_OFF.x, R_OFF.y); return ["hold", Transform3D(Basis.from_euler(Vector3(0.0, 0.0, 0.5 * u)), Vector3(-0.06 * u, -0.10 * u, 0.0))]
	if f < R_UP.y: return ["pinch", _pinch_off(_k(f, R_UP.x, R_UP.y))]
	if f < R_LETGO.x: return ["pinch", _pinch(slide_z)]
	if f < R_AWAY.x: return ["pinch", _pinch(TRAVEL).translated(Vector3(-0.004, 0.006, 0.0) * _k(f, R_LETGO.x, R_LETGO.y))]
	if f < R_AWAY.y: return ["pinch", _pinch_off(1.0 - _k(f, R_AWAY.x, R_AWAY.y)).translated(Vector3(0.0, 0.0, TRAVEL))]
	return ["guard", _let_go(1.0 - _k(f, R_RETURN.x, R_RETURN.y))]
## the charging handle drawn back as a reload goes
static func slide_z(f: float) -> float:
	if f < 0.0: return 0.0
	return TRAVEL * _k(f, R_PULL.x, R_PULL.y) * (1.0 - clampf((f - R_LETGO.x) / (R_LETGO.y - R_LETGO.x), 0.0, 1.0))

## how it looks now: f how far a reload has got (-1: not reloading), mag the darts left of max_mag, s the seconds since the
## last shot (it goes on counting through a reload). Returns what it shows, for the checks: {trigger (its turn), release
## (the lever's), slide (the handle drawn back), shown (the darts seen in the magazine), mag (the next one, or the one in
## it, seen), spent (the empty one falling), hand (your left: "guard", "hold" or "pinch")}
static func pose(g: Node3D, f: float, mag: float, max_mag: float, s: float) -> Dictionary:
	var art: Material = g.get_meta("mat")
	var trig := TRIGGER_PULL * (1.0 - BottleArt._ease((s - 0.10) / 0.06)) if f < 0.0 and s < 0.3 else 0.0
	(g.get_node("trigger") as Node3D).rotation.x = trig
	var press := _k(f, R_PRESS.x + 0.01, R_PRESS.y) * (1.0 - _k(f, 0.07, 0.11)) if f >= 0.0 else 0.0
	(g.get_node("release") as Node3D).rotation.x = RELEASE_PRESS * press
	var down := _k(f, R_PRESS.x, R_PRESS.x + 0.03) * (1.0 - _k(f, 0.08, 0.13)) if f >= 0.0 else 0.0   # (your first finger off the trigger, onto the release)
	var I: Node3D = g.get_node("rindex"); I.basis = Basis.from_euler(Vector3(-0.42 * down, -0.14 * trig - 0.12 * down, 0.0)); I.position = INDEX_AT + Vector3(0.0, -0.004 * down, -0.012 * down)
	var sz := slide_z(f); (g.get_node("slide") as Node3D).position.z = sz
	# the magazines: the one home in the well (the next, once it is brought), the empty one falling
	var M: Node3D = g.get_node("mag"); var n := shown(mag, max_mag) if f < 0.0 else ROWS
	M.visible = f < R_DROP or f >= R_RISE.x; M.transform = mag_xf(f) if f >= R_RISE.x else Transform3D.IDENTITY
	_load(M, art, n if f < R_DROP else ROWS)
	var SP: Node3D = g.get_node("spent"); SP.visible = f >= R_DROP and f < 0.36
	if SP.visible: SP.transform = spent_xf(f); _load(SP, art, shown(mag, max_mag))
	# your left hand
	var hd := left_hand(f, sz) if f >= 0.0 else ["guard", Transform3D.IDENTITY]
	var H: Node3D = g.get_node("lhand"); H.transform = hd[1]
	for nm: String in ["guard", "hold", "pinch"]: (H.get_node(nm) as Node3D).visible = hd[0] == nm
	return {"trigger": trig, "release": press, "slide": sz, "shown": n, "mag": M.visible, "spent": SP.visible, "hand": hd[0]}

## how the blaster turns in your right hand as it reloads (main adds it to the gun's place): [its turn up, its roll, up,
## across]: rolled over to its right and its muzzle up a little while the magazine is changed (the well and your left hand
## in sight), its top toward you while the handle is drawn, a jolt as the magazine goes home and as the handle snaps
static func tip(f: float) -> Vector4:
	if f < 0.0: return Vector4.ZERO
	var m := _k(f, 0.0, 0.12) * (1.0 - _k(f, 0.56, 0.68)); var p := _k(f, 0.60, 0.70) * (1.0 - _k(f, 0.88, 0.98))
	var home := sin(clampf((f - R_HOME + 0.01) / 0.05, 0.0, 1.0) * PI); var snap := sin(clampf((f - R_SNAP) / 0.05, 0.0, 1.0) * PI)
	return Vector4(0.16 * m - 0.08 * p + 0.03 * snap, -0.30 * m + 0.12 * p, 0.03 * m + 0.035 * p + 0.008 * home, -0.03 * m - 0.02 * p)
