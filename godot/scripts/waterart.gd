class_name WaterArt
extends RefCounted
## Stage 5's toy shotgun, the pump water gun (펌프 물총), as the owner's photographs show it (1.56.0): "PUMP BLASTER". Ahead,
## the orange nozzle (a lip round its face, the face hollowed round a raised boss with the jet's hole, eight slots down its
## cone), the lime collar with a slot in its side and, under it, the lime cap and the dark blue ring at the front of the pump
## tube; the dark blue sight on the barrel's top rail. The barrel is clear blue plastic, and what is in it shows: the dark
## grey valve with its green seal at the front, the hose back from it, the pale blue plunger (it goes back and forth as the
## pump is worked) and the white chamber; the clear track under it and the clear pump tube below that, on which the pump
## rides: orange with finger ribs and a slot and studs on its sides, its back lime. The clear blue receiver with the round
## studs and the ridges on its top, the "PUMP BLASTER" sticker on each side, the slots at its back; the orange carry
## handle over it (finger scallops under its bar); the white frame under it with its ridges, the wave sticker and the
## screws, the trigger guard and the orange trigger, the grip (a grey panel on each side, a grey backstrap) and its foot.
## Behind, the clear blue tank, round, with the water in it and the orange screw cap on its neck.
## The water in the tank (and in the bottle you fill it from) lies level whichever way the gun is turned: its shader cuts
## the water's body at a plane level in the world through the tank's middle, the plane raised as the tank fills; where
## the eye looks down through that plane into it, the far wall under it is drawn as the water's top. A shot (Squirts): the
## trigger is pulled and a jet of water leaves the nozzle, breaking up as it goes into a spray of nine streams (the shot's
## pellets), each to where its pellet struck; where they land, they splash and leave the place wet; the tank goes down a
## sixth. Then the pump is worked, back and forward again, and the plunger in the barrel with it. A reload: your left hand
## leaves the pump for the cap and unscrews it, keeps it in its curled fingers, comes up with a bottle of water and pours
## it in until the tank is full, puts the bottle away, screws the cap on again and works the pump once.
## Black fingerless gloves: your right hand round the grip, its first finger on the trigger; your left under the pump.
## Measured from the owner's side photograph (2752 x 1536, the gun's left side: its nozzle at x 122, the tank's back at
## x 2625, your hand's hold at x 2203, y 1040), 0.24 mm a pixel; its widths from the photographs from above, from the
## front and from behind. ArtKit's shapes in a shader of its own (the orange, the lime, the white, the grey panels, the
## dark blue, the screws, the stickers, the glove's leather, skin); the clear blue in a see-through one, the water in its
## own. The toy's own frame, as every toy's: x to the right, y up, the muzzle toward -z, your hand's hold at 0.

const S := 0.00024
static func zp(px: float) -> float: return (px - 2203.0) * S
static func yp(py: float) -> float: return (1040.0 - py) * S
## the side view's pixels [x, y] as the toy's own [z, y]
static func _px(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([zp(float(q[0])), yp(float(q[1]))])
	return out
## ...a point of it (at x)
static func p3(px: float, py: float, x := 0.0) -> Vector3: return Vector3(x, yp(py), zp(px))

const LENGTH := 0.60                    # from the nozzle's face to the tank's back
const BORE_Y := 0.1020                  # the barrel's axis (y 615), its radius (114 px)
const BARREL_R := 0.0274
const MUZZLE_Z := -0.4994               # the nozzle's face (x 122)
const EXIT := Vector3(0.0, BORE_Y, -0.503)   # just out of it
const SHOT_OUT := 0.85
## where the jet is seen to leave from, the toy at xf in the world and the eye at eye: along the line from the eye to the
## nozzle, SHOT_OUT from the eye (the toy in your hands is drawn in a lens of its own: there it is at the nozzle)
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * EXIT; return eye + (at - eye).normalized() * SHOT_OUT

const NOSE_Y := 0.0528                  # the lime cap and the dark blue ring at the pump tube's front: their axis (y 820)
const LOW_Y := 0.0456                   # the pump tube (y 850), its radius
const LOW_R := 0.0089
const TRACK_Y := 0.0674                 # the clear track under the barrel (y 759), its radius
const TRACK_R := 0.0074
const PUMP_HW := 0.035                  # the pump's half width (from above: it stands out either side of the barrel)
const TRAVEL := 0.058                   # ...how far it is drawn back (to just short of the receiver's front)
const RECV_HW := 0.036                  # the receiver's half width, the frame's, the guard's, the carry handle's
const FRAME_HW := 0.0155
const GUARD_HW := 0.0125
const HANDLE_HW := 0.0065
const TANK_Y := 0.1062                  # the tank's axis (y 597.5), its radius (193.5 px), its front and back
const TANK_R := 0.04644
const TANK_Z := Vector2(-0.07272, 0.10128)
const WALL := 0.0016                    # its wall (the water is inside it)
const NECK := Vector3(0.0, 0.1529, 0.03996)  # the neck on its top (x 2369.5, y 403), its radius; the cap on it (90 px, 83 px high)
const NECK_R := 0.0180
const CAP_R := 0.0216
const CAP_H := 0.0199
const CAP_AT := Vector3(0.0, 0.15696, 0.03996)  # ...the cap's foot (y 386): it turns about this, up off the neck
const TRIGGER_AT := Vector3(0.0, 0.03240, -0.06312)   # the trigger's pivot (x 1940, y 905); pulled back this far
const TRIGGER_PULL := -0.30
const INDEX_AT := Vector3(0.0262, 0.0040, -0.0360)    # your right first finger's knuckle (it follows the trigger)
const MAG := 6                          # the shots it holds (Weapons shotgun), a shot's seconds, a reload's
const RATE := 0.8
const RELOAD := 2.3
const LOW := 0.12                       # how full the tank is empty (a little left in its foot), and full
const FULL := 0.86

# ---------------- the photograph's outlines ----------------
## the receiver side-on: its front slanted down from the hood the carry handle stands on, its top, the raised mount at its
## back, its back against the tank
const RECV_PX := [[1345, 745], [1203, 468], [1200, 457], [1204, 446], [1214, 436], [1228, 431], [1338, 431], [1350, 438], [1358, 445], [1742, 445], [1752, 438],
	[1778, 404], [1790, 396], [1884, 396], [1894, 401], [1898, 412], [1898, 745]]
## the white frame: under the receiver and on under the tank, the grip (its back, its foot, its front) and over the trigger
const FRAME_PX := [[1345, 745], [1898, 745], [1906, 766], [1922, 781], [2240, 782], [2266, 787], [2283, 802], [2291, 826], [2284, 852], [2287, 875], [2296, 930], [2310, 1010], [2322, 1080],
	[2333, 1150], [2342, 1210], [2352, 1250], [2357, 1272], [2352, 1293], [2330, 1308], [2280, 1328], [2220, 1344], [2160, 1355], [2130, 1356], [2116, 1347],
	[2112, 1328], [2112, 1300], [2106, 1270], [2094, 1230], [2079, 1190], [2062, 1150], [2045, 1110], [2031, 1072], [2020, 1050], [2011, 1030], [2008, 1005],
	[2008, 905], [1748, 905], [1724, 945], [1462, 945], [1446, 937], [1427, 902], [1400, 852], [1373, 802], [1352, 760]]
## ...the trigger guard's bar (its ends into the frame and the grip)
const GUARD_PX := [[1706, 940], [1736, 900], [1752, 900], [1790, 1010], [1803, 1024], [2012, 1024], [2030, 1044], [2026, 1053], [1790, 1053], [1771, 1044], [1760, 1030]]
## the grip's grey panel on each side, its grey backstrap
const PANEL_PX := [[2028, 1052], [2060, 1048], [2100, 1050], [2130, 1058], [2165, 1080], [2190, 1115], [2205, 1160], [2213, 1210], [2210, 1260], [2200, 1290],
	[2175, 1302], [2140, 1305], [2127, 1300], [2120, 1260], [2105, 1210], [2088, 1160], [2070, 1120], [2050, 1085], [2035, 1065]]
const STRAP_PX := [[2118, 875], [2150, 868], [2230, 868], [2226, 880], [2210, 900], [2198, 930], [2197, 965], [2205, 1000], [2225, 1040], [2255, 1085], [2290, 1135],
	[2318, 1170], [2332, 1190], [2322, 1198], [2300, 1180], [2265, 1140], [2225, 1095], [2185, 1060], [2150, 1040], [2125, 1015], [2114, 980], [2112, 940], [2113, 900]]
## the trigger (its face hollowed for your finger)
const TRIGGER_PX := [[1918, 900], [1915, 925], [1921, 945], [1923, 965], [1918, 985], [1912, 1004], [1912, 1015], [1928, 1020], [1972, 1012], [1990, 1000], [1995, 977],
	[1990, 950], [1976, 924], [1966, 900]]
## the pump: its orange front (finger ribs down to its foot), its lime back
const PUMP_PX := [[522, 950], [522, 805], [527, 782], [540, 762], [558, 750], [580, 744], [985, 744], [985, 800], [968, 818], [950, 840], [948, 956], [930, 947], [905, 941],
	[870, 937], [810, 935], [775, 933], [710, 929], [680, 929], [628, 931], [600, 934], [596, 962], [535, 964]]
const PUMP_REAR_PX := [[948, 840], [968, 818], [985, 800], [985, 744], [1060, 744], [1080, 749], [1092, 762], [1096, 780], [1096, 958], [1088, 976], [1068, 984], [962, 984],
	[950, 975]]
const RIBS_PX := [[600, 625], [679, 707], [775, 807], [871, 900]]   # ...the ribs' fronts and backs (from y 826 down)
## the front sight on the rail
const SIGHT_PX := [[425, 476], [453, 449], [530, 449], [553, 476]]
## the sticker on each side of the receiver, the wave sticker on each side of the frame
const STICKER_PX := [[1404, 540], [1760, 540], [1766, 548], [1766, 664], [1758, 671], [1446, 671], [1436, 664]]
const WAVE_PX := [[1575, 753], [1832, 753], [1860, 792], [1958, 795], [1984, 818], [1962, 852], [1608, 852]]
## ...its waves, each cut to it: the light, the mid and the deep blue (each a line along its top; under it, to the sticker's
## foot), the foam between them, the big wave curling over about its middle
const WAVE_LAYERS := [
	["4cc0ea", [[1560, 803], [1600, 798], [1640, 790], [1690, 796], [1722, 786], [1742, 768], [1762, 755], [1786, 751], [1806, 757], [1818, 772], [1812, 790], [1830, 806], [1870, 816], [1920, 811], [1960, 815], [2000, 818]]],
	["1f86d6", [[1560, 818], [1600, 812], [1645, 806], [1700, 815], [1735, 806], [1760, 794], [1776, 794], [1790, 808], [1820, 822], [1870, 830], [1925, 826], [2000, 832]]],
	["1546b8", [[1560, 832], [1600, 828], [1660, 826], [1720, 836], [1780, 832], [1840, 842], [1905, 843], [2000, 846]]]]
const WAVE_FOAM := [[[1592, 809], [1640, 800], [1690, 806], [1722, 797], [1745, 781]], [[1612, 823], [1660, 816], [1706, 823]], [[1836, 813], [1880, 823], [1930, 819], [1966, 823]]]
const WAVE_CURL := Vector2(1792.0, 781.0)
## the screws: [x, y, how far out their face is]
const SCREWS := [[1240, 470, 0.0330], [1822, 425, 0.0330], [1400, 755, FRAME_HW], [1875, 757, FRAME_HW], [1479, 903, FRAME_HW], [1730, 903, FRAME_HW]]

## the shader's patterns (the glove's and the skin's as CapArt's: its fingers and forearms, and NerfArt's hand, are built here too)
const PLAIN := 0; const ORANGE := 1; const LIME := 2; const WHITE := 3; const GREY := 4; const DBLUE := 5; const STIPPLE := 6; const GLOVE := 7; const SKIN := 8
const STEEL := 9; const DARK := 10; const PRINT := 11; const VALVE := 12
const C_ORANGE := Color("f2601d"); const C_ORANGE_D := Color("c9440c"); const C_LIME := Color("b7e021"); const C_LIME_D := Color("8db51a"); const C_WHITE := Color("e9ebee")
const C_GREY := Color("5b6168"); const C_DBLUE := Color("1d47c4"); const C_NAVY := Color("12236e"); const C_STEEL := Color("aeb3b8"); const C_DARK := Color("0d0f14")
const C_VALVE := Color("3b3f45"); const C_SEAL := Color("2f9a52"); const C_PLUNGER := Color("8fc6ee"); const C_CHAMBER := Color("eef2f5"); const C_HOSE := Color("2b3036")
const C_WAVE := Color("2aa8e0"); const C_FOAM := Color("f4f8fb"); const C_YELLOW := Color("ffc928")
## the receiver's sticker: its rim, its face, its waves, its words (yellow over orange, a dark blue edge)
const C_STK_RIM := Color("1572bb"); const C_STK := Color("36a8de"); const C_STK_LIME := Color("cde34c"); const C_STK_SKY := Color("93d6f4")
const C_WORD_TOP := Color("ffe23a"); const C_WORD_FOOT := Color("ff9a1c"); const C_WORD_EDGE := Color("10226a")
## the clear blue's make on each piece (its tint, how much of it): the barrel's tubes, the receiver's (deeper), the tank's
const T_TUBE := Color(0.0, 0.50, 0.95, 0.60); const T_RECV := Color(0.05, 0.44, 0.88, 0.40); const T_TANK := Color(0.06, 0.58, 0.92, 0.40)

# ---------------- the shapes ----------------
## an outline side-on (the photograph's pixels) made a slab across the toy, hw either side of x, its edges rounded by bevel
## (ArtKit.extrude insets the outline by its bevel for its faces: where that crosses itself, the face cannot be cut into
## triangles and comes out a fan, filling what is hollow. So a bevel is made a little less, or the outline's corners rounded
## to it first (an opening: in by it, out again), or at last the bevel is made less till it does)
static func _slab(k: ArtKit, pts: Array, hw: float, bevel := 0.0015, x := 0.0, steps := 2) -> void:
	var zy := PackedVector2Array()
	for q: Array in pts: zy.push_back(Vector2(zp(float(q[0])), yp(float(q[1]))))
	var b := bevel; var ok := _faces(zy, b)
	for f: float in [0.85, 0.7, 0.55]:
		if not ok and _faces(zy, bevel * f): b = bevel * f; ok = true
	var whole := absf(ArtKit._area(zy))
	while not ok and b > 0.0003:
		var op := _opened(zy, b)   # (only if it rounds corners: not if it takes away a thin bar)
		if absf(ArtKit._area(op)) > whole * 0.985 and _faces(op, b): zy = op; ok = true
		else: b *= 0.8; ok = _faces(zy, b)
	RaceArt.side(k, Array(zy), hw * 2.0, b, steps, x)
## whether an outline ([z, y]) inset by b as ArtKit.extrude does (RaceArt.side turns it to [-z, y]) can be cut into triangles
static func _faces(zy: PackedVector2Array, b: float) -> bool:
	var P := PackedVector2Array()
	for v in zy: P.push_back(Vector2(-v.x, v.y))
	if ArtKit._area(P) < 0.0: P.reverse()
	var M := P.size(); var inner := PackedVector2Array()
	for j in M:
		var a := P[(j - 1 + M) % M]; var c0 := P[j]; var c := P[(j + 1) % M]
		var e1 := (c0 - a).normalized(); var e2 := (c - c0).normalized()
		var o1 := Vector2(e1.y, -e1.x); var o := o1 + Vector2(e2.y, -e2.x)
		if o.length_squared() < 1e-8: o = o1
		o = o.normalized(); inner.push_back(c0 - o / maxf(0.35, o.dot(o1)) * b)
	var ai := ArtKit._area(inner)   # (turned inside out where it is thinner than twice b: no good, though it may cut)
	return ai > 0.0 and ai < ArtKit._area(P) and Geometry2D.triangulate_polygon(inner).size() >= 3
## ...the outline's corners rounded at least as much as r, what is thinner than twice r gone (in pixels, for the arcs' fineness)
static func _opened(zy: PackedVector2Array, r: float) -> PackedVector2Array:
	var px := PackedVector2Array()
	for v in zy: px.push_back(v / S)
	var a := Geometry2D.offset_polygon(px, -r / S * 1.05, Geometry2D.JOIN_ROUND)
	if a.is_empty(): return zy
	var c := Geometry2D.offset_polygon(_biggest(a), r / S * 1.05, Geometry2D.JOIN_ROUND)
	if c.is_empty(): return zy
	var out := PackedVector2Array()
	for v in _biggest(c): out.push_back(v * S)
	return out
## an outline of the photograph's pixels drawn in by d all round (its corners rounded)
static func _inset_px(pts: Array, d: float) -> Array:
	var px := PackedVector2Array()
	for q: Array in pts: px.push_back(Vector2(float(q[0]), float(q[1])))
	var out: Array = []
	for v in _biggest(Geometry2D.offset_polygon(px, -d, Geometry2D.JOIN_ROUND)): out.push_back([v.x, v.y])
	return out
static func _biggest(polys: Array) -> PackedVector2Array:
	var best := PackedVector2Array(); var ba := -1.0
	for p: PackedVector2Array in polys:
		var ar := absf(ArtKit._area(p))
		if ar > ba: ba = ar; best = p
	return best
## a round piece about the barrel's axis (or another, at y): its outline as [radius, x] in the photograph's pixels, from its
## back to its front
static func _turn(k: ArtKit, prof: Array, y := BORE_Y, n := 32, caps := true) -> void:
	var zb := zp(float(prof[0][1])); var p: Array = []
	for q: Array in prof: p.push_back([float(q[0]) * S, zb - zp(float(q[1]))])
	M4Art.bore(k, zb, p, n, y, 0.0, 0.0, TAU, caps)
## a cross-headed screw in its round seat on a face whose way out is d
static func _screw(k: ArtKit, p: Vector3, d: Vector3, r := 0.0029) -> void:
	k.paint(C_WHITE.darkened(0.25), 0.0, 0.6, WHITE); BottleArt._along(k, p - d * 0.0004, d)
	k.lathe(PackedVector2Array([Vector2(r * 1.55, 0.0), Vector2(r * 1.55, 0.0003), Vector2(r * 1.2, 0.00045)]), 18); BottleArt._done(k)   # (its seat)
	k.paint(C_STEEL, 0.85, 0.28, STEEL); BottleArt._along(k, p - d * 0.0002, d)
	k.lathe(PackedVector2Array([Vector2(r, 0.0), Vector2(r, 0.0004), Vector2(r * 0.88, 0.001), Vector2(r * 0.55, 0.0013), Vector2(0.0, 0.0014)]), 18); BottleArt._done(k)
	k.paint(C_DARK, 0.0, 0.9, DARK); k.toward(p + d * 0.0011, d)
	k.rbox(Vector3(r * 1.25, r * 0.30, 0.0005), Vector3.ZERO, 0.0001, 1); k.rbox(Vector3(r * 0.30, r * 1.25, 0.0005), Vector3.ZERO, 0.0001, 1); k.pop()
## a flat rounded thing on the side of a part (sx: which side, x its face): a stud, a hole, a dot
static func _stud(k: ArtKit, px: float, py: float, x: float, r: float, h: float) -> void:
	for sx: float in [-1.0, 1.0]: k.dome(p3(px, py, sx * x), Vector3(sx, 0.0, 0.0), r, h, 16)
## a wavy line drawn on a side (the stickers' waves): through the pixels pts at x (each side's own), w wide
static func _wave(k: ArtKit, pts: Array, x: float, w: float) -> void:
	var cs: Array = []
	for q: Array in pts: cs.push_back(Vector2(float(q[0]), float(q[1])))
	for sx: float in [-1.0, 1.0]:
		var path: Array = []
		for i in cs.size() - 1:
			for j in 4: var a: Vector2 = cs[i]; var b: Vector2 = cs[i + 1]; path.push_back(a.lerp(b, j / 4.0))
		path.push_back(cs[cs.size() - 1])
		var sm := ArtKit.spline(path.map(func(v: Vector2) -> Vector3: return Vector3(sx * x, yp(v.y), zp(v.x))), 2)
		for i in sm.size() - 1: k.strip_line(sm[i], sm[i + 1], w, Vector3(sx, 0.0, 0.0))

## the nozzle: a lip round its face, the face hollowed round a raised boss with the jet's hole, its cone with eight slots
static func nozzle(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE)
	_turn(k, [[96, 323], [107.5, 319], [107.5, 292], [106, 287], [84.5, 158], [83, 155.5], [72.5, 153], [71, 150], [71, 133], [69.5, 127.5], [66.5, 123.6], [62.5, 122],
		[53, 122], [50, 123.5], [49, 126.5], [28, 127], [26, 125.5], [25.2, 121], [24, 118.6], [21.5, 117.8], [8.5, 117.8], [6.8, 118.8], [6.2, 121], [6.2, 134], [0.0, 134]], BORE_Y, 40)
	k.paint(C_ORANGE_D, 0.0, 0.55, ORANGE, 1)
	var dr := (104.5 - 92.3) * S; var dz := (278.0 - 205.0) * S
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0; var rad := Vector3(cos(a), sin(a), 0.0)
		var t := Vector3(rad.x * dr, rad.y * dr, dz).normalized(); var n := (rad - t * rad.dot(t)).normalized()
		var c := Vector3(0.0, BORE_Y, zp(241.5)) + rad * (98.4 * S)
		k.toward(c, -n, t); k.rbox(Vector3(10.0 * S, 74.0 * S, 0.0011), Vector3.ZERO, 0.0011, 2); k.pop()

## the lime collar (a slot in each side), the plate down from it to the lime cap on the pump tube's front; the dark blue ring
## behind that cap (a slot in its side)
static func collar(k: ArtKit) -> void:
	k.paint(C_LIME, 0.0, 0.32, LIME)
	_turn(k, [[110, 420], [142, 420], [146.5, 418.5], [149.5, 415], [150.5, 410], [150.5, 332], [149.5, 327], [146.5, 323.5], [142, 322], [110, 322], [110, 420]], BORE_Y, 56, false)
	var lob := Vector2(0.0, NOSE_Y); var r := 62.0 * S; var top := yp(700.0); var poly := PackedVector2Array([Vector2(r, top)])
	for j in 17: var a := PI * float(j) / 16.0; poly.push_back(lob + Vector2(cos(a), -sin(a)) * r)
	poly.push_back(Vector2(-r, top))
	k.at(Vector3(0.0, 0.0, zp(337.0))); k.extrude(poly, 30.0 * S, 0.0024, 2); k.pop()
	_turn(k, [[59, 331], [60, 327], [60, 300], [58.5, 291], [54, 284], [46, 279.5], [34, 277.5], [0.0, 277.0]], NOSE_Y, 32)
	k.paint(C_LIME_D, 0.0, 0.55, LIME, 1)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0012, 15.0 * S, 62.0 * S), Vector3(sx * 150.3 * S, yp(612.0), zp(364.0)), 0.0006, 2)
	k.paint(C_DBLUE, 0.0, 0.3, DBLUE)
	_turn(k, [[0, 477], [46, 477], [50, 474], [50, 467.5], [58, 467], [64, 466], [67, 463], [68, 459], [68, 360], [67, 356], [64, 353], [58, 352], [0, 352]], NOSE_Y, 40)
	k.paint(C_NAVY, 0.0, 0.5, DBLUE, 1)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0012, 20.0 * S, 82.0 * S), Vector3(sx * 67.8 * S, yp(811.0), zp(398.5)), 0.0007, 2)

## the dark blue rail along the barrel's top, its clips, the sight on it
static func rail(k: ArtKit) -> void:
	k.paint(C_DBLUE, 0.0, 0.3, DBLUE)
	_slab(k, SIGHT_PX, 0.0052, 0.0013)
	k.rbox(Vector3(0.0120, yp(473.0) - yp(503.0), zp(1250.0) - zp(422.0)), Vector3(0.0, (yp(473.0) + yp(503.0)) * 0.5, (zp(422.0) + zp(1250.0)) * 0.5), 0.0016, 2)
	for x: float in [612.0, 765.0, 920.0, 1075.0]:
		k.rbox(Vector3(0.0150, yp(470.0) - yp(507.0), 18.0 * S), Vector3(0.0, (yp(470.0) + yp(507.0)) * 0.5, zp(x)), 0.0009, 1)

## the clear tubes: the barrel, the track under it, the pump tube under that (their ends hidden in the collar, the ring and
## the receiver)
static func tubes(k: ArtKit) -> void:
	k.paint(Color(T_TUBE, 1.0), 0.0, 0.1, PLAIN, 0, T_TUBE.a)
	_turn(k, [[110, 1400], [114, 1397], [114, 425], [110, 418]], BORE_Y, 56, false)
	_turn(k, [[29, 1362], [31, 1359], [31, 425], [29, 421]], TRACK_Y, 22, false)
	_turn(k, [[35, 1432], [37, 1429], [37, 472], [35, 467]], LOW_Y, 24, false)

## what is in the barrel: the dark grey valve behind the nozzle with its green seal, the hose back from it to the white
## chamber at the barrel's back
static func works(k: ArtKit) -> void:
	k.paint(C_VALVE, 0.15, 0.4, VALVE)
	_turn(k, [[0, 593], [60, 593], [69, 590], [73.5, 585], [75, 578], [75, 474], [73, 466], [68, 460], [44, 458], [40, 452], [40, 444], [0, 444]], BORE_Y, 36)
	k.paint(C_SEAL, 0.0, 0.35, PLAIN)
	BottleArt._along(k, p3(598.0, 615.0), Vector3(0.0, 0.0, 1.0)); k.torus(40.0 * S, 7.5 * S, 28, 8); BottleArt._done(k)
	k.paint(C_HOSE, 0.0, 0.45, PLAIN)
	k.tube(ArtKit.spline([p3(604.0, 615.0), p3(760.0, 606.0), p3(960.0, 584.0), p3(1135.0, 560.0)], 5), 4.2 * S, 8, false)
	k.paint(C_CHAMBER, 0.0, 0.35, WHITE)
	_turn(k, [[0, 1400], [105, 1400], [105, 1127], [103, 1121], [98, 1118], [30, 1117], [0, 1117]], BORE_Y, 44)
## ...the pale blue plunger (it goes with the pump), its two grooves, its rod into the chamber
static func plunger(k: ArtKit) -> void:
	k.paint(C_PLUNGER, 0.0, 0.25, PLAIN)
	_turn(k, [[0, 911], [97, 911], [103.5, 907], [106, 899], [106, 777], [103.5, 769], [97, 765], [0, 765]], BORE_Y, 44)
	k.paint(C_PLUNGER.darkened(0.25), 0.0, 0.35, PLAIN)
	for x: float in [792.0, 884.0]:
		BottleArt._along(k, p3(x, 615.0), Vector3(0.0, 0.0, 1.0)); k.torus(106.0 * S, 3.0 * S, 40, 6); BottleArt._done(k)
	k.paint(C_STEEL, 0.6, 0.35, PLAIN); k.tube(PackedVector3Array([p3(905.0, 615.0), p3(1250.0, 615.0)]), 9.0 * S, 12, true)

## the pump: its orange front with the finger ribs and their stippled hollows, the slot and the two studs on its sides; its
## lime back with its own rib and stud
static func pump(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.34, STIPPLE); _slab(k, PUMP_PX, PUMP_HW, 0.0070, 0.0, 3)
	k.paint(C_LIME, 0.0, 0.34, STIPPLE, 1); _slab(k, PUMP_REAR_PX, PUMP_HW, 0.0070, 0.0, 3)
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE)
	for r: Array in RIBS_PX:
		var z0 := zp(float(r[0])); var z1 := zp(float(r[1])); var w := z1 - z0
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0034, yp(826.0) - yp(926.0), w), Vector3(sx * (PUMP_HW - 0.0007), (yp(826.0) + yp(926.0)) * 0.5, (z0 + z1) * 0.5), w * 0.48, 3)
	_stud(k, 593.0, 781.0, PUMP_HW - 0.0006, 20.0 * S, 0.0021); _stud(k, 946.0, 781.0, PUMP_HW - 0.0006, 20.0 * S, 0.0021)
	k.paint(C_ORANGE_D, 0.0, 0.55, ORANGE, 1)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0014, 25.0 * S, 239.0 * S), Vector3(sx * (PUMP_HW - 0.0003), yp(782.5), zp(769.5)), 0.0007, 2)
	k.paint(C_LIME, 0.0, 0.3, LIME)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0034, yp(815.0) - yp(940.0), 55.0 * S), Vector3(sx * (PUMP_HW - 0.0007), (yp(815.0) + yp(940.0)) * 0.5, zp(1017.0)), 0.0060, 3)
	_stud(k, 1040.0, 790.0, PUMP_HW - 0.0006, 22.0 * S, 0.0022)

## the receiver's clear body: the studs and ridges on it are clear too
const STUDS_PX := [[1600, 505, 21], [1695, 505, 21], [1780, 508, 19]]
static func receiver(k: ArtKit) -> void:
	k.paint(Color(T_RECV, 1.0), 0.0, 0.1, PLAIN, 0, T_RECV.a)
	_slab(k, RECV_PX, RECV_HW, 0.0090, 0.0, 4)
	for q: Array in STUDS_PX: _stud(k, float(q[0]), float(q[1]), RECV_HW - 0.0004, float(q[2]) * S, 0.0022)
	for x: float in [1392.0, 1447.0, 1502.0, 1560.0, 1620.0, 1680.0]: k.rbox(Vector3(0.0105, 0.0030, 24.0 * S), Vector3(0.0, yp(445.0) + 0.0010, zp(x)), 0.0009, 1)

## the sticker on each side: its rim, its face; the waves on it, the words over them
const STICKER_FACE_PX := [[1416, 549], [1751, 549], [1756, 554], [1756, 657], [1750, 662], [1453, 662], [1446, 656]]
const WORDS := [["PUMP", Vector2(1602.0, 587.0), Vector2(172.0, 36.0)], ["BLASTER", Vector2(1605.0, 634.0), Vector2(226.0, 33.0)]]
const WORDS_FONT := "res://fonts/blackhansans_BlackHanSans-Regular.ttf"
const WORDS_SLANT := 0.24          # how far the words lean (a pixel across for a pixel up)
const WORDS_EDGE := 4.0            # their dark blue edge round them (pixels)
## ...the receiver's waves: [their middle's height at its front (pixels), their colour]
const WAVES := [[600.0, 0], [612.0, 1], [624.0, 0], [636.0, 1], [648.0, 0]]
## ...what on the receiver is not clear: the sticker on each side, the slots and the holes, the dark blue rim round its back
## where the tank goes in
static func receiver_marks(k: ArtKit) -> void:
	var x0 := RECV_HW + 0.0001
	for sx: float in [-1.0, 1.0]:
		k.paint(C_STK_RIM, 0.0, 0.3, PRINT); _slab(k, STICKER_PX, 0.0006, 0.0003, sx * x0)
		k.paint(C_STK, 0.0, 0.3, PRINT); _slab(k, STICKER_FACE_PX, 0.0004, 0.0002, sx * (x0 + 0.0005))
		var xw := x0 + 0.0010
		for w: Array in WAVES:
			k.paint(C_STK_LIME if int(w[1]) == 0 else C_STK_SKY, 0.0, 0.3, PRINT, 1)
			_sine(k, float(w[0]), sx * xw, 5.0 * S)
		for wd: Array in WORDS: _words(k, String(wd[0]), wd[1] as Vector2, wd[2] as Vector2, sx, x0 + 0.0011, 0.0007)
	k.paint(Color("2b7ccc"), 0.0, 0.35, DBLUE)
	for y: float in [547.0, 592.0, 637.0]:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0012, 20.0 * S, 75.0 * S), Vector3(sx * (RECV_HW - 0.0002), yp(y), zp(1842.5)), 0.0007, 2)
	## the studs' dark blue rims, the holes under the sticker (a clear middle in a dark blue ring)
	k.paint(C_DBLUE.darkened(0.15), 0.0, 0.3, DBLUE)
	for sx: float in [-1.0, 1.0]:
		for q: Array in STUDS_PX: _ring(k, p3(float(q[0]), float(q[1]), sx * (RECV_HW - 0.0002)), sx, float(q[2]) * S, 0.0011)
		for px: float in [1410.0, 1780.0]: _ring(k, p3(px, 685.0, sx * (RECV_HW - 0.0001)), sx, 12.0 * S, 0.0010)
	k.paint(C_STK.darkened(0.1), 0.0, 0.2, DBLUE); _stud(k, 1410.0, 685.0, RECV_HW - 0.0001, 10.0 * S, 0.0005); _stud(k, 1780.0, 685.0, RECV_HW - 0.0001, 10.0 * S, 0.0005)
	k.paint(C_STK_RIM, 0.0, 0.3, DBLUE)
	var h := (745.0 - 396.0) * S; k.at(Vector3(0.0, yp(570.5), zp(1889.0))); k.extrude(ArtKit.rrect(RECV_HW * 2.0 + 0.0014, h + 0.0012, 0.0128, 4), 18.0 * S, 0.0009, 2); k.pop()
## a ring flat on a side at p (its side sx), r round, t thick
static func _ring(k: ArtKit, p: Vector3, sx: float, r: float, t: float) -> void:
	k.at(p, Vector3(0.0, 0.0, -sx * PI * 0.5)); k.torus(r, t * 0.5, 20, 6); k.pop()
## a wave on the sticker (both its sides' own way): a line up the sticker toward its back, rising and falling as it goes,
## from its front edge to its back, its middle at y0 at its front, w wide
static func _sine(k: ArtKit, y0: float, x: float, w: float) -> void:
	var sx := signf(x); var pts: Array = []
	var px := 1430.0
	while px <= 1748.0:
		var py := y0 - (px - 1430.0) * 0.13 + 6.5 * sin((px - 1430.0) / 96.0 * TAU + y0 * 0.11)
		var left := 1416.0 + (py - 549.0) * (1453.0 - 1416.0) / (662.0 - 549.0)
		if py > 553.0 and py < 658.0 and px > left + 5.0: pts.push_back(Vector3(x, yp(py), zp(px)))
		elif pts.size() > 1: _strip(k, pts, w, Vector3(sx, 0.0, 0.0)); pts = []
		else: pts = []
		px += 6.0
	if pts.size() > 1: _strip(k, pts, w, Vector3(sx, 0.0, 0.0))
## a band along points, w wide, flat on a face whose normal is n
static func _strip(k: ArtKit, pts: Array, w: float, n: Vector3) -> void:
	var rows: Array = []
	for i in pts.size():
		var a: Vector3 = pts[maxi(i - 1, 0)]; var b: Vector3 = pts[mini(i + 1, pts.size() - 1)]
		var s := (b - a).cross(n).normalized() * w * 0.5; var p: Vector3 = pts[i]
		rows.push_back(PackedVector3Array([p - s, p + s]))
	k.grid(rows, false, true, [], PackedFloat32Array(), false, n)

## words raised on a side (the sticker's "PUMP" and "BLASTER"): a heavy font's letters (TextMesh), leaning, mid their middle
## and size how wide and how high (the photograph's pixels), on the side sx (read from that side) on a face x out from the
## middle, proud of it by depth; their face yellow over orange; round them their dark blue edge (the letters' outlines,
## the font's own, grown) and in their holes the sticker again
static func _words(k: ArtKit, text: String, mid: Vector2, size: Vector2, sx: float, x: float, depth: float) -> void:
	var font: Font = load(WORDS_FONT)
	var tm := TextMesh.new(); tm.font = font; tm.font_size = 64; tm.pixel_size = 1.0; tm.depth = depth; tm.curve_step = 2.0; tm.text = text
	var arr := tm.get_mesh_arrays()
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var I := PackedInt32Array(); if arr[Mesh.ARRAY_INDEX] != null: I = arr[Mesh.ARRAY_INDEX]
	if I.is_empty(): for i in V.size(): I.push_back(i)
	var lo := Vector2(1e9, 1e9); var hi := -lo
	for v in V: lo = lo.min(Vector2(v.x, v.y)); hi = hi.max(Vector2(v.x, v.y))
	var along := -sx
	var tw := func(q: Vector2) -> Vector2:   # the font's (y up) to the photograph's pixels, leaning
		var p := Vector2(mid.x + (q.x - (lo.x + hi.x) * 0.5) / (hi.x - lo.x) * size.x, mid.y - (q.y - (lo.y + hi.y) * 0.5) / (hi.y - lo.y) * size.y)
		p.x += WORDS_SLANT * (mid.y - p.y); return p
	var at := func(p: Vector2, out: float) -> Vector3: return Vector3(sx * (x + out), yp(p.y), zp(mid.x + (p.x - mid.x) * along))
	# the edge: each letter's outlines (the font's, y down) grown
	var ts := TextServerManager.get_primary_interface(); var sh := ts.create_shaped_text()
	ts.shaped_text_add_string(sh, text, font.get_rids(), 64)
	var outer: Array = []; var holes: Array = []; var pen := 0.0
	var clo := Vector2(1e9, 1e9); var chi := -clo
	for g: Dictionary in ts.shaped_text_get_glyphs(sh):
		var d: Dictionary = ts.font_get_glyph_contours(g["font_rid"], int(g["font_size"]), int(g["index"]))
		var polys := _contours(d, Vector2(pen, 0.0) + (g["offset"] as Vector2))
		pen += float(g["advance"])
		var big := 0.0
		for p: PackedVector2Array in polys: big = big if absf(ArtKit._area(p)) < absf(big) else ArtKit._area(p)
		for p: PackedVector2Array in polys:
			for v in p: clo = clo.min(v); chi = chi.max(v)
			if signf(ArtKit._area(p)) == signf(big): outer.push_back(p)
			else: holes.push_back(p)
	ts.free_rid(sh)
	# ...the outlines as the TextMesh's letters stand (it is y up, they are y down: each to the same box)
	var cw := func(q: Vector2) -> Vector2: return tw.call(Vector2(lo.x + (q.x - clo.x) / (chi.x - clo.x) * (hi.x - lo.x), hi.y - (q.y - clo.y) / (chi.y - clo.y) * (hi.y - lo.y)))
	k.paint(C_WORD_EDGE, 0.0, 0.3, PRINT)
	for p: PackedVector2Array in outer:
		var pp := PackedVector2Array(); for v in p: pp.push_back(cw.call(v))
		for g2: PackedVector2Array in Geometry2D.offset_polygon(pp, WORDS_EDGE, Geometry2D.JOIN_ROUND):
			if Geometry2D.is_polygon_clockwise(g2) != Geometry2D.is_polygon_clockwise(pp): continue
			_flat(k, g2, at, 0.0, sx)
	k.paint(C_STK, 0.0, 0.3, PRINT)
	for p: PackedVector2Array in holes:
		var pp := PackedVector2Array(); for v in p: pp.push_back(cw.call(v))
		for g2: PackedVector2Array in Geometry2D.offset_polygon(pp, -WORDS_EDGE * 0.6, Geometry2D.JOIN_ROUND):
			if absf(ArtKit._area(g2)) > 4.0: _flat(k, g2, at, 0.00005, sx)
	# the letters: their face and their sides (not their backs), yellow over orange
	k.paint(C_WORD_TOP, 0.0, 0.26, PRINT, 1)
	for t in range(0, I.size() - 2, 3):
		var ia := I[t]; var ib := I[t + 1]; var ic := I[t + 2]
		var nz := (N[ia].z + N[ib].z + N[ic].z) / 3.0
		if nz < -0.5: continue
		var tri: Array = []
		for i in [ia, ib, ic]:
			var p: Vector2 = tw.call(Vector2(V[i].x, V[i].y)); tri.push_back([at.call(p, depth * 0.5 + V[i].z), p.y])
		var n := Vector3(sx, 0.0, 0.0)
		if nz < 0.9:
			var e := ((tri[1][0] as Vector3) - (tri[0][0] as Vector3)).cross((tri[2][0] as Vector3) - (tri[0][0] as Vector3)).normalized()
			var nl := (N[ia] + N[ib] + N[ic]); var guess := Vector3(sx * nl.z, nl.y, along * nl.x)
			n = e if e.dot(guess) >= 0.0 else -e
		var ids: Array = []
		for q: Array in tri:
			var f := clampf((float(q[1]) - (mid.y - size.y * 0.5)) / size.y, 0.0, 1.0)
			k.col = C_WORD_TOP.lerp(C_WORD_FOOT, smoothstep(0.1, 0.9, f)); ids.push_back(k._v(q[0], n))
		k._tri(ids[0], ids[1], ids[2])
## a flat piece of a side: a polygon of the photograph's pixels, by at (its pixels and how far out to the toy's own)
static func _flat(k: ArtKit, poly: PackedVector2Array, at: Callable, out: float, sx: float) -> void:
	var t := Geometry2D.triangulate_polygon(poly)
	if t.size() < 3: return
	var n := Vector3(sx, 0.0, 0.0); var ids := PackedInt32Array()
	for v in poly: ids.push_back(k._v(at.call(v, out), n))
	for i in range(0, t.size(), 3): k._tri(ids[t[i]], ids[t[i + 1]], ids[t[i + 2]])
## a glyph's outlines (TextServer's: its points, y down, each curve's middle points off it) as polygons, moved by o
static func _contours(d: Dictionary, o: Vector2) -> Array:
	var pts: PackedVector3Array = d.get("points", PackedVector3Array()); var ends: PackedInt32Array = d.get("contours", PackedInt32Array())
	var out: Array = []; var start := 0
	for e in ends:
		var poly := PackedVector2Array()
		for j in range(start, e + 1):
			var q := pts[j]; var c := Vector2(q.x, q.y)
			if int(q.z) != 0: poly.push_back(c + o); continue
			var pv := pts[e if j == start else j - 1]; var nx := pts[start if j == e else j + 1]
			var p0 := Vector2(pv.x, pv.y) if int(pv.z) != 0 else (Vector2(pv.x, pv.y) + c) * 0.5
			var p2 := Vector2(nx.x, nx.y) if int(nx.z) != 0 else (Vector2(nx.x, nx.y) + c) * 0.5
			if int(pv.z) == 0: poly.push_back(p0 + o)
			var m := clampi(int((p2 - p0).length() / 2.0), 2, 8)
			for s in range(1, m): var u := float(s) / m; poly.push_back(p0.lerp(c, u).lerp(c.lerp(p2, u), u) + o)
		start = e + 1
		if poly.size() >= 3: out.push_back(poly)
	return out

## the orange carry handle over the receiver: its front leg on the hood, its bar (finger scallops under it), its back leg on
## the raised mount
static func handle_px() -> Array:
	var p: Array = [[1242, 431], [1247, 418], [1300, 330], [1312, 306], [1328, 288], [1350, 279], [1730, 279], [1752, 285], [1768, 298], [1790, 330], [1842, 398], [1842, 404],
		[1768, 404], [1752, 372], [1738, 345], [1722, 333]]
	for i in 33:
		var x := 1700.0 - 10.0 * i; p.push_back([x, 329.0 + 5.5 * cos(TAU * (x - 1384.0) / 105.0)])
	p.append_array([[1368, 336], [1356, 348], [1336, 404], [1334, 431]])
	return p
static func handle(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE); _slab(k, handle_px(), HANDLE_HW, 0.0028, 0.0, 2)

## the white frame (the grip with it), the guard's bar, the ridges on its front, the grip's grey panels, the wave sticker
static func frame(k: ArtKit) -> void:
	k.paint(C_WHITE, 0.0, 0.32, WHITE)
	_slab(k, FRAME_PX, FRAME_HW, 0.0062, 0.0, 4); _slab(k, GUARD_PX, GUARD_HW, 0.0032, 0.0, 3)
	for y: float in [806.0, 830.0, 854.0]:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0020, 10.0 * S, 120.0 * S), Vector3(sx * (FRAME_HW - 0.0002), yp(y), zp(1492.0)), 0.0009, 2)
	k.paint(C_GREY, 0.0, 0.7, GREY)
	for sx: float in [-1.0, 1.0]: _slab(k, PANEL_PX, 0.0021, 0.0018, sx * (FRAME_HW - 0.0006), 3); _slab(k, STRAP_PX, 0.0021, 0.0018, sx * (FRAME_HW - 0.0006), 3)
	for sx: float in [-1.0, 1.0]: _wave_sticker(k, sx, FRAME_HW + 0.0001)

## the frame's wave sticker on the side sx, its face x out: the sky, lime under a white top; the waves over it
static func _wave_sticker(k: ArtKit, sx: float, x: float) -> void:
	var at := func(p: Vector2, out: float) -> Vector3: return Vector3(sx * (x + out), yp(p.y), zp(p.x))
	var outline := PackedVector2Array()
	for q: Array in WAVE_PX: outline.push_back(Vector2(float(q[0]), float(q[1])))
	k.paint(C_STK_LIME, 0.0, 0.3, PRINT); _slab(k, WAVE_PX, 0.0003, 0.0001, sx * (x + 0.0002))
	for band: PackedVector2Array in Geometry2D.intersect_polygons(outline, PackedVector2Array([Vector2(1500, 740), Vector2(2050, 740), Vector2(2050, 776), Vector2(1500, 776)])):
		_flat_grad(k, band, at, 0.00055, sx, 753.0, 776.0, Color("f6f9e8"), C_STK_LIME)
	var out := 0.0006
	for ly: Array in WAVE_LAYERS:
		out += 0.00005; k.paint(Color(String(ly[0])), 0.0, 0.3, PRINT, 1)
		var poly := PackedVector2Array()
		for q: Array in ly[1]: poly.push_back(Vector2(float(q[0]), float(q[1])))
		poly.push_back(Vector2(2000, 900)); poly.push_back(Vector2(1560, 900))
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(outline, poly): _flat(k, piece, at, out, sx)
	out += 0.00005
	var curl_out: Array = []; var curl_in: Array = []
	for j in 25:
		var t := float(j) / 24.0; var a := -0.4 + t * TAU * 1.15; var r := 27.0 * (1.0 - 0.62 * t)
		var c := WAVE_CURL + Vector2(cos(a) * r * 1.05, -sin(a) * r)
		curl_out.push_back(at.call(c, out)); curl_in.push_back(at.call(WAVE_CURL + (c - WAVE_CURL) * 0.8, out + 0.00003))
	k.paint(Color("1f86d6"), 0.0, 0.3, PRINT, 1); _strip(k, curl_out, 9.0 * S, Vector3(sx, 0.0, 0.0))
	k.paint(C_FOAM, 0.0, 0.3, PRINT, 1); _strip(k, curl_in, 2.6 * S, Vector3(sx, 0.0, 0.0))
	for line: Array in WAVE_FOAM:
		var pts: Array = []
		for p3d in ArtKit.spline(line.map(func(q: Array) -> Vector3: return at.call(Vector2(float(q[0]), float(q[1])), out + 0.00003)), 4): pts.push_back(p3d)
		_strip(k, pts, 2.4 * S, Vector3(sx, 0.0, 0.0))
## a flat piece as _flat, its colour from c0 at the pixel row y0 to c1 at y1
static func _flat_grad(k: ArtKit, poly: PackedVector2Array, at: Callable, out: float, sx: float, y0: float, y1: float, c0: Color, c1: Color) -> void:
	var t := Geometry2D.triangulate_polygon(poly)
	if t.size() < 3: return
	var n := Vector3(sx, 0.0, 0.0); var ids := PackedInt32Array()
	for v in poly: k.col = c0.lerp(c1, clampf((v.y - y0) / (y1 - y0), 0.0, 1.0)); ids.push_back(k._v(at.call(v, out), n))
	for i in range(0, t.size(), 3): k._tri(ids[t[i]], ids[t[i + 1]], ids[t[i + 2]])

## the trigger (about its pivot): its face hollowed for your finger, the white dot on each side
static func trigger(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.3, ORANGE); k.push(Transform3D(Basis.IDENTITY, -TRIGGER_AT)); _slab(k, TRIGGER_PX, 0.0055, 0.0019)
	k.paint(Color("f6eee6"), 0.0, 0.4, PLAIN); _stud(k, 1958.0, 960.0, 0.0054, 0.0012, 0.0003)
	k.pop()

## the screws
static func screws(k: ArtKit) -> void:
	for q: Array in SCREWS:
		for sx: float in [-1.0, 1.0]: _screw(k, p3(float(q[0]), float(q[1]), sx * float(q[2])), Vector3(sx, 0.0, 0.0))

## the tank's outline (its radius along its length, from its back to its front, in metres; inset: so much inside it)
static func tank_prof(inset := 0.0) -> Array:
	var out: Array = []
	for i in 17:   # (its back: a squarish dome)
		var u := 1.0 - float(i) / 16.0; var r := 193.5 * pow(maxf(0.0, 1.0 - pow(u, 2.2)), 1.0 / 2.2)
		out.push_back([maxf(0.0, r * S - inset), (2430.0 + 195.0 * u) * S])
	for i in 13:   # (its front edge rounded into the flat face against the receiver)
		var f := PI * 0.5 * float(i) / 12.0
		out.push_back([maxf(0.0, (133.5 + 60.0 * cos(f)) * S - inset), (1960.0 - 60.0 * sin(f)) * S])
	out.push_back([0.0, 1900.0 * S])
	var z_back := zp(2625.0) - inset; var z_front := zp(1900.0) + inset
	for q: Array in out: q[1] = z_back - clampf(zp(float(q[1]) / S), z_front, z_back)
	out[0][1] = 0.0
	return out
## the tank (clear blue, round), its neck (its mouth NECK_TOP), the threads on it
static func tank(k: ArtKit) -> void:
	k.paint(Color(T_TANK, 1.0), 0.0, 0.1, PLAIN, 0, T_TANK.a)
	M4Art.bore(k, TANK_Z.y, tank_prof(), 64, TANK_Y)
	var h0 := NECK.y - 0.006; var hh := NECK_TOP - h0
	BottleArt._along(k, Vector3(0.0, h0, NECK.z), Vector3.UP)
	k.lathe(PackedVector2Array([Vector2(NECK_R, 0.0), Vector2(NECK_R, hh), Vector2(NECK_R - 0.0016, hh), Vector2(NECK_R - 0.0016, 0.0)]), 32)
	BottleArt._done(k)
	for j in 2: BottleArt._along(k, Vector3(0.0, NECK_TOP - 0.0032 - 0.0030 * j, NECK.z), Vector3.UP); k.torus(NECK_R, 0.0007, 32, 5); BottleArt._done(k)
## the water in it: the tank's inside (its shader cuts it level)
static func water_body(k: ArtKit) -> void:
	k.paint(Color(0.12, 0.42, 0.85), 0.0, 0.1, PLAIN)
	M4Art.bore(k, TANK_Z.y - WALL, tank_prof(WALL), 64, TANK_Y)
## the orange screw cap (about its foot on the neck): ridged round, its skirt, its top
static func cap(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.32, ORANGE)
	k.lathe(PackedVector2Array([Vector2(0.0, CAP_H - 0.0025), Vector2(NECK_R - 0.0004, CAP_H - 0.0025), Vector2(NECK_R - 0.0004, 0.0), Vector2(CAP_R + 0.0004, 0.0),
		Vector2(CAP_R + 0.0007, 0.0006), Vector2(CAP_R + 0.0007, 0.0024), Vector2(CAP_R, 0.0030), Vector2(CAP_R, CAP_H - 0.0034), Vector2(CAP_R - 0.0010, CAP_H - 0.0012),
		Vector2(CAP_R - 0.0030, CAP_H), Vector2(0.0042, CAP_H), Vector2(0.0040, CAP_H + 0.0004), Vector2(0.0, CAP_H + 0.0004)]), 40)
	for i in 22:
		var a := TAU * i / 22.0; var d := Vector3(cos(a), 0.0, sin(a))
		k.toward(d * (CAP_R + 0.0003) + Vector3(0.0, 0.0030 + (CAP_H - 0.0068) * 0.5, 0.0), d, Vector3.UP); k.rbox(Vector3(0.0016, CAP_H - 0.0068, 0.0011), Vector3.ZERO, 0.0005, 1); k.pop()

# ---------------- your hands ----------------
## your right hand is the blaster's (NerfArt.right_hand), shaped in its grip's own frame: the grip's middle where it is held, its
## lean back; this grip is deeper from front to back, so what is round its front and its back is moved out by so much
const G_O := Vector3(0.0, -0.030, 0.0)
const G_LEAN := 0.25
const G_DEEP := 0.0068
static func _g(v: Vector3) -> Vector3:
	var z := v.z + clampf(v.z / 0.024, -1.0, 1.0) * G_DEEP
	return G_O + Vector3(v.x, 0.0, 0.0) + Vector3(0.0, cos(G_LEAN), -sin(G_LEAN)) * v.y + Vector3(0.0, sin(G_LEAN), cos(G_LEAN)) * z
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
	CapArt._finger(k, [Vector3(-0.0205, 0.008, 0.014), Vector3(-0.0258, 0.020, -0.004), Vector3(-0.0266, 0.031, -0.026), Vector3(-0.0254, 0.039, -0.047)],
		[0.0125, 0.0115, 0.0108, 0.0098], 0.30, Vector3(0.050, 0.020, -0.030))
	CapArt._arm(k, [Vector3(0.010, -0.058, 0.052), Vector3(0.019, -0.086, 0.090), Vector3(0.026, -0.106, 0.121)], [Vector3(0.026, -0.105, 0.120), Vector3(0.032, -0.119, 0.143)],
		[Vector3(0.032, -0.121, 0.146), Vector3(0.044, -0.180, 0.248), Vector3(0.055, -0.238, 0.340)], Vector3(1.0, 0.2, 0.0).normalized())
## ...its first finger (from its knuckle: its node turns it as the trigger comes back), forward along the frame's right, in
## over the guard's bar and round the trigger's face
static func right_index(k: ArtKit) -> void:
	var pts: Array = []
	for p: Vector3 in [Vector3(0.0262, 0.0040, -0.0360), Vector3(0.0236, 0.0098, -0.0525), Vector3(0.0142, 0.0158, -0.0668), Vector3(0.0022, 0.0180, -0.0768),
			Vector3(-0.0098, 0.0170, -0.0742), Vector3(-0.0160, 0.0152, -0.0678)]: pts.push_back(p - INDEX_AT)
	CapArt._finger(k, pts, [0.0098, 0.0095, 0.0091, 0.0088, 0.0085, 0.0080], 0.45, Vector3(0.0, 0.016, -0.055) - INDEX_AT)

## your left hand under the pump (the blaster's, NerfArt._cup): the palm under it, the four fingers up its right side in the
## hollows between the ribs, the thumb along its left; the forearm down to your elbow (its node goes with the pump)
static func left_cup(k: ArtKit) -> void: NerfArt._cup(k, PUMP_HW, yp(933.0), zp(752.0), 0.030)

## ...over the cap, to turn it (in the cap's own frame: its foot's middle at 0, up its axis): the palm over it, the four
## fingers down round its far side to its skirt (the first finger on the right), the thumb round its near right, as made;
## the whole hand turned claw_a about the cap's axis, so that its wrist is toward your elbow (ARM_VIEW: your forearm from
## the wrist on, the glove's cuff and your sleeve, is its own, lforearm)
const CLAW_W0 := Vector3(-0.014, CAP_H + 0.020, 0.064)   # its wrist, as made
static func claw_a() -> float:
	var d := arm_seen(); return atan2(d.x, d.z) - atan2(CLAW_W0.x, CLAW_W0.z)
## ...its wrist (as it is turned)
static func claw_w0() -> Vector3: return Basis(Vector3.UP, claw_a()) * CLAW_W0
static func left_claw(k: ArtKit) -> void:
	var top := CAP_H; var rt := CAP_R + 0.0095; var a := claw_a()
	k.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	CapArt._band(k, [[Vector3(0.002, top + 0.026, 0.000), 0.022, 0.080], [Vector3(-0.002, top + 0.029, 0.022), 0.026, 0.086], [Vector3(-0.008, top + 0.027, 0.044), 0.028, 0.076],
		[Vector3(-0.014, top + 0.020, 0.062), 0.028, 0.050]], Vector3(1.0, 0.0, 0.25).normalized(), 2.6, Vector2(0.8, 0.0))
	for q: Array in [[0.024, -0.95, 1.0], [0.008, -1.30, 1.03], [-0.008, -1.70, 0.98], [-0.022, -2.10, 0.86]]:
		var xk: float = q[0]; var an: float = q[1]; var sc: float = q[2]; var tip := Vector3(cos(an) * rt, 0.009, sin(an) * rt)
		var pts: Array = [Vector3(xk, top + 0.029, -0.004), Vector3(xk * 0.95, top + 0.031, -0.020 * sc), Vector3(lerpf(xk, tip.x, 0.6), top + 0.019, lerpf(-0.026, tip.z, 0.5) - 0.006), tip]
		var w := minf(sc, 1.0)
		CapArt._finger(k, pts, [0.0100 * w, 0.0096 * w, 0.0091 * w, 0.0085 * w], 0.42, Vector3(0.0, top * 0.5, 0.0))
	CapArt._finger(k, [Vector3(0.024, top + 0.016, 0.040), Vector3(0.036, top + 0.006, 0.030), Vector3(0.034, 0.016, 0.022), Vector3(0.027, 0.009, 0.016)],
		[0.0130, 0.0122, 0.0114, 0.0102], 0.34, Vector3(0.0, top * 0.5, 0.0))
	k.pop()

## your left wrist and the glove's cuff with its strap, from w0 down d (CapArt._arm's, without the sleeve)
const SLEEVE_IN := 0.085   # where your sleeve starts, from the wrist (inside the cuff, which ends at 0.092)
static func _cuff(k: ArtKit, w0: Vector3, d: Vector3, strap: Vector3, r := 0.028) -> void:
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	BottleArt._limb(k, [w0 - d * 0.014, w0 + d * 0.034, w0 + d * 0.068], r * 0.94, r, 18); BottleArt._limb(k, [w0 + d * 0.067, w0 + d * 0.092], r * 1.12, r * 1.13, 18)
	var mid := w0 + d * 0.0795; var st := (strap - d * strap.dot(d)).normalized()
	k.paint(CapArt.C_GLOVE.lightened(0.06), 0.0, 0.7, GLOVE); BottleArt._along(k, mid, d); k.cyl(r * 1.16, r * 1.16, 0.011, 20); BottleArt._done(k)
	k.toward(mid + st * (r * 1.14), st, d); k.rbox(Vector3(0.022, 0.013, 0.0032), Vector3.ZERO, 0.0012, 2); k.pop()   # (its velcro tab)

## your left forearm while your hand is on the cap or the bottle (lforearm): from your wrist (at 0) along its -z, the glove's
## cuff with its strap (its tab up, +y) and your sleeve on to ARM_LEN past it. Each frame (pose) it is put at the wrist of
## the hand on the cap or the bottle and turned to ARM_VIEW, its way as you see it (down to your left and back toward you,
## to your elbow), whichever way your hand turns: your wrist bends (and as your hand turns the cap your forearm swings
## round a little with it, SWING of its turn)
const ARM_VIEW := Vector3(-0.45, -0.72, 0.52)
const ARM_LEN := 0.30
const SWING := 0.2
## ...its way in the gun's own frame, held up to be filled
static func arm_seen() -> Vector3: return _seen(ARM_VIEW.normalized())
static func left_forearm(k: ArtKit) -> void:
	var r := 0.028
	_cuff(k, Vector3.ZERO, Vector3.FORWARD, Vector3.UP, r)
	k.paint(CapArt.C_SLEEVE, 0.0, 0.95, PLAIN)
	k.tube(PackedVector3Array([Vector3(0.0, 0.0, -SLEEVE_IN), Vector3(0.0, 0.0, -SLEEVE_IN - ARM_LEN * 0.5), Vector3(0.0, 0.0, -SLEEVE_IN - ARM_LEN)]), [r * 1.3, r * 1.38, r * 1.45], 18, true)

## ...round the bottle (in the bottle's own frame: its foot's middle at 0, up its axis to its mouth; its +x is down as it
## pours, its +z toward you: see pour_xf), WRAP_Y up it, from under it: the palm under it, the four fingers round its far
## side and over its top (the first finger nearest its foot), the thumb up round its near side; your wrist under it, near
## you, so your forearm goes down from it and does not hide the bottle (made as the hand from its left, the palm on its
## left and the first finger nearest its mouth, turned half round about its +z: WRAP_TURN)
const BOT_R := 0.028                 # the bottle (a small one, 350 ml): its radius, its height, its mouth's radius
const BOT_H := 0.160
const BOT_MOUTH := 0.0125
const WRAP_Y := 0.070
const WRAP_TURN := Transform3D(Basis(Vector3(-1.0, 0.0, 0.0), Vector3(0.0, -1.0, 0.0), Vector3(0.0, 0.0, 1.0)), Vector3(0.0, 2.0 * WRAP_Y, 0.0))
## ...its wrist
static func wrap_w0() -> Vector3: return WRAP_TURN * _ring_pt(3.92, -0.010, BOT_R + 0.026)
static func _ring_pt(a: float, y: float, r: float) -> Vector3: return Vector3(cos(a) * r, WRAP_Y + y, -sin(a) * r)   # (a: round from its right toward its far side)
static func left_wrap(k: ArtKit) -> void:
	var rr := BOT_R + 0.0100
	k.push(WRAP_TURN)
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	CapArt._band(k, [[_ring_pt(2.50, 0.0, BOT_R + 0.013), 0.022, 0.082], [_ring_pt(3.00, -0.002, BOT_R + 0.0125), 0.026, 0.088], [_ring_pt(3.50, -0.004, BOT_R + 0.015), 0.028, 0.080],
		[_ring_pt(3.92, -0.008, BOT_R + 0.023), 0.028, 0.052]], Vector3.UP, 2.6, Vector2(0.8, 0.0))
	for q: Array in [[0.027, 1.0], [0.009, 1.04], [-0.009, 0.98], [-0.026, 0.84]]:
		var y: float = q[0]; var s: float = q[1]; var pts: Array = []; var rs: Array = []
		for a: float in [2.45, 2.02, 1.60, 1.18, 0.80]: pts.push_back(_ring_pt(lerpf(2.45, a, s), y, rr + (0.0015 if a > 2.3 else 0.0)))
		for r: float in [0.0100, 0.0097, 0.0094, 0.0090, 0.0085]: rs.push_back(r * minf(s, 1.0))
		CapArt._finger(k, pts, rs, 0.42, Vector3(0.0, WRAP_Y + y, 0.0))
	CapArt._finger(k, [_ring_pt(3.80, 0.016, BOT_R + 0.019), _ring_pt(4.25, 0.026, BOT_R + 0.0135), _ring_pt(4.70, 0.032, BOT_R + 0.0115), _ring_pt(5.10, 0.036, BOT_R + 0.0105)],
		[0.0130, 0.0122, 0.0114, 0.0102], 0.34, Vector3(0.0, WRAP_Y + 0.03, 0.0))
	k.pop()

# ---------------- the bottle you fill it from ----------------
## its outline (radius, up its axis): its foot, its body with two grooves, its shoulder, the neck with its ring and threads,
## its mouth (open: its cap is off)
const BOT_PROF := [[0.0, 0.0], [0.016, 0.0], [0.0225, 0.0012], [0.0265, 0.0042], [0.0280, 0.0090], [0.0280, 0.0380], [0.0268, 0.0400], [0.0280, 0.0420],
	[0.0280, 0.0980], [0.0268, 0.1000], [0.0280, 0.1020], [0.0280, 0.1080], [0.0270, 0.1170], [0.0238, 0.1265], [0.0190, 0.1340], [0.0145, 0.1395], [0.0128, 0.1430],
	[0.0128, 0.1450], [0.0168, 0.1458], [0.0168, 0.1478], [0.0130, 0.1486], [0.0130, 0.1600]]
static func _bot_prof(inset := 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Array in BOT_PROF: p.push_back(Vector2(maxf(0.0, float(q[0]) - inset), float(q[1])))
	return p
## its clear shell (the lip of its mouth rolled over into its inside)
static func bottle(k: ArtKit) -> void:
	k.paint(Color(0.80, 0.90, 0.98), 0.0, 0.1, PLAIN, 0, 0.10)
	var p := _bot_prof(); p.append_array(PackedVector2Array([Vector2(BOT_MOUTH - 0.0006, BOT_H + 0.0004), Vector2(BOT_MOUTH - 0.0012, BOT_H), Vector2(BOT_MOUTH - 0.0012, BOT_H - 0.010)]))
	k.lathe(p, 40)
## ...the label round its middle (blue, a white wave across it) and the threads on its neck
static func bottle_label(k: ArtKit) -> void:
	k.paint(Color("2b7fd0"), 0.0, 0.35, PRINT)
	k.lathe(PackedVector2Array([Vector2(BOT_R + 0.0003, 0.046), Vector2(BOT_R + 0.0003, 0.094)]), 40)
	k.paint(C_FOAM, 0.0, 0.35, PRINT, 1)
	var path: Array = []
	for i in 41: var a := TAU * i / 40.0; path.push_back(Vector3(cos(a) * (BOT_R + 0.0006), 0.070 + 0.006 * sin(a * 3.0), sin(a) * (BOT_R + 0.0006)))
	for i in 40:
		var a := path[i] as Vector3; var b := path[i + 1] as Vector3; var n := Vector3(a.x + b.x, 0.0, a.z + b.z).normalized()
		k.strip_line(a, b, 0.0055, n)
	k.paint(Color(0.80, 0.90, 0.98), 0.0, 0.2, PLAIN)
	for j in 3:
		BottleArt._along(k, Vector3(0.0, 0.1505 + 0.0028 * j, 0.0), Vector3.UP); k.torus(0.0131, 0.00055, 32, 4); BottleArt._done(k)
## ...the water in it (its shader cuts it level)
static func bottle_water(k: ArtKit) -> void:
	k.paint(Color(0.12, 0.42, 0.85), 0.0, 0.1, PLAIN)
	var p := _bot_prof(0.0009); p[0] = Vector2(0.0, 0.0010); p[p.size() - 1] = Vector2(0.0, BOT_H - 0.004)
	p.insert(p.size() - 1, Vector2(BOT_MOUTH - 0.0012, BOT_H - 0.004))
	k.lathe(p, 40)
## the water poured from its mouth into the tank's neck: a short stream (a round one along -z, a unit long: stretched to fit)
static func stream(k: ArtKit) -> void:
	k.paint(Color(0.6, 0.8, 1.0), 0.0, 0.1, PLAIN)
	var path := PackedVector3Array(); var rr: Array = []
	for i in 9: var u := float(i) / 8.0; path.push_back(Vector3(0.0, 0.0, -u)); rr.push_back(lerpf(0.0060, 0.0036, sqrt(u)))
	k.tube(path, rr, 12, true)

# ---------------- the materials ----------------
## the toy's make: moulded plastic (orange, lime, white, dark blue: glossy, the light coming through the bright ones a little
## at their edges; group 1: a slot or a recess, duller), the grip's grey panels (a soft rubbery stipple), the pump's stippled
## grip (its own colour), the screws' steel, the glove's leather, skin (a nail: extra), the dark of a screw's cross, the
## stickers' print, the valve's dark grey; lit by the place's own light with a soft studio in its reflections. In your hands:
## it marks its pixels as the rest of the gun's (MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
varying vec3 opos; varying vec3 onrm;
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
}
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5); int grp = int(UV2.y + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec3 on = normalize(onrm);
	vec4 nz = tri(opos * 16.0, on); vec4 fz = tri(opos * 70.0, on); vec4 sz = tri(opos * 190.0, on);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	float nv0 = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 glow = vec3(0.0);
	if (pat >= 1 && pat <= 3 || pat == 5) {   // moulded plastic: glossy, faint swirls of the mould; the bright ones lit through at their edges
		base *= 0.95 + 0.07 * nz.b;
		if (pat != 5) glow += base * (0.035 + 0.10 * pow(1.0 - nv0, 3.0));
		base = mix(base, min(base * 1.18, vec3(1.0)), edge * 0.45);
		rough = clamp(rough + (fz.g - 0.5) * 0.08, 0.12, 0.9);
		if (grp == 1) { base *= 0.86; rough = max(rough, 0.55); }
	} else if (pat == 4) {   // the grip's grey panels: soft, a rubbery stipple
		float st = sz.r * near_k + 0.5 * (1.0 - near_k);
		base *= 0.84 + 0.30 * st; rough = clamp(0.72 + (st - 0.5) * 0.3, 0.5, 0.95);
	} else if (pat == 6) {   // the pump's stippled grip (its own colour)
		float st = sz.g * near_k + 0.5 * (1.0 - near_k);
		base *= 0.88 + 0.20 * st; rough = clamp(0.48 + (st - 0.5) * 0.35, 0.3, 0.8);
		glow += base * (0.03 + 0.08 * pow(1.0 - nv0, 3.0));
	} else if (pat == 7) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 8) {   // skin (a nail: extra)
		base *= 0.92 + 0.14 * nz.b + 0.06 * fz.g * near_k;
		base = mix(base, base * vec3(1.08, 0.9, 0.88), smoothstep(0.55, 0.8, nz.r) * 0.45);
		if (extra > 0.5) { rough = 0.26; base *= 1.04; }
	} else if (pat == 9) {   // steel: a screw's head
		base *= 0.9 + 0.14 * nz.b;
		rough = clamp(rough + (fz.g - 0.5) * 0.2, 0.15, 0.7);
	} else if (pat == 10) {   // the dark of a screw's cross, a hole
		rough = 0.9;
	} else if (pat == 11) {   // the stickers' print: a fine dot of its ink, a glossy film over it
		base *= 0.96 + 0.06 * sz.b * near_k;
		rough = 0.28;
	} else if (pat == 12) {   // the valve's dark grey plastic
		base *= 0.9 + 0.12 * nz.b; rough = clamp(rough + (fz.r - 0.5) * 0.1, 0.25, 0.7);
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

## the clear blue plastic (the barrel and its tubes, the receiver, the tank, the bottle): its tint in each corner's colour, how
## much of it in its glow (COLOR.a); what is in it seen through it, the room's light in it at its edges and caught along
## them through its thickness, its faint mould lines
const CLEAR := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 opos;
%s
const vec3 S_TOP = vec3(0.74, 0.71, 0.66); const vec3 S_MID = vec3(0.27, 0.25, 0.23); const vec3 S_BOT = vec3(0.05, 0.045, 0.04);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() { opos = VERTEX; }
void fragment() {
	vec3 tint = lin(COLOR.rgb); float k = COLOR.a;
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float nv = abs(dot(n, VIEW));
	float fr = 0.02 + 0.42 * pow(1.0 - nv, 5.0);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz;
	vec3 s = sky(r) + vec3(1.6) * smoothstep(0.86, 0.97, dot(r, normalize(vec3(0.45, 0.75, 0.3)))) + vec3(0.9) * smoothstep(0.92, 0.99, dot(r, normalize(vec3(-0.5, 0.6, -0.4))));
	float sc = texture(noise_tex, vec2(opos.z * 40.0, (opos.x + opos.y) * 3.0)).r;
	float rim = 1.0 - smoothstep(0.08, 0.35, nv);
	vec3 c = mix(tint * 0.56, s, fr) + tint * rim * 0.5;
	float a = k * (FRONT_FACING ? 0.30 : 0.62) + fr * 0.45 + rim * 0.25 * (0.4 + k) + smoothstep(0.8, 0.95, sc) * 0.04;
	ALBEDO = albedo_of(c); ALPHA = clamp(a, 0.0, 1.0);
}
"""
## ...and first what is behind it, seen through it, takes its colour: a pass that multiplies it (the clear blue a filter),
## deeper where the eye looks through more of the plastic (at a slant)
const FILTER := """
shader_type spatial;
render_mode blend_mul, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void fragment() {
	vec3 tint = lin(COLOR.rgb); float k = COLOR.a;
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL; float nv = abs(dot(n, VIEW));
	float th = clamp(k * (FRONT_FACING ? 0.45 : 1.7) * (1.0 + 0.8 * (1.0 - smoothstep(0.05, 0.55, nv))), 0.0, 0.97);   // (the near wall: what is in it shows near its own colour)
	ALBEDO = albedo_of(mix(vec3(1.0), clamp(tint * 1.1, vec3(0.0), vec3(1.0)), th));
}
"""
static var _clear_sh: Shader = null
static var _filter_sh: Shader = null
## the clear blue's material: the filter, then (its next pass) the clear's own light and colour over it
static func clear_mat() -> ShaderMaterial:
	if _clear_sh == null: _clear_sh = Shader.new(); _clear_sh.code = CLEAR % Gfx.ALBEDO_GLSL
	if _filter_sh == null: _filter_sh = Shader.new(); _filter_sh.code = FILTER % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _clear_sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	m.render_priority = Gfx.PRIO_HAND   # (World._after_ao gives the hand's first passes this; a next pass is not reached)
	var f := ShaderMaterial.new(); f.shader = _filter_sh; f.next_pass = m
	return f

## water in a vessel (the tank, the bottle): the inside of the vessel's wall, drawn only under a plane level in the world
## (its normal: the world's up as the vessel's own frame has it; MODEL_MATRIX has the gun's lens in it, which scales the
## picture across more than along, so the up is carried through it as a plane's normal is). The plane stands so high
## (fill: 0 empty, 1 full) of the vessel's height that way up: its outline's reach along that way (a cylinder round axis
## through center, rad round, half_len either way, rounded at its +axis end over dome_len). slosh tips it along the axis,
## stir ruffles it. Where the near wall is under it, that is the water seen through the wall: deeper blue the deeper, the
## light playing in it, a bright line where its top meets the wall. Where the near wall is over it and the far wall under
## it, the eye looks down through the plane into the water: there the far wall is drawn as the water's top (the room's light
## off it). It writes its depth, so the clear parts behind it are not drawn over it
const WATER := """
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 center; uniform vec3 axis = vec3(0.0, 0.0, 1.0);
uniform float rad = 0.045; uniform float half_len = 0.085; uniform float dome_len = 0.0; uniform float dome_p = 2.2;
uniform float fill = 0.5; uniform float slosh = 0.0; uniform float stir = 0.0;
varying vec3 opos; varying vec3 up_o; varying vec3 eye_o;
%s
const vec3 S_TOP = vec3(0.74, 0.71, 0.66); const vec3 S_MID = vec3(0.27, 0.25, 0.23); const vec3 S_BOT = vec3(0.05, 0.045, 0.04);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
float inside(vec3 x) {   // > 0: x is in the vessel
	vec3 r = x - center; float al = dot(r, axis); float rr = length(r - axis * al);
	float lim = rad; float u = (al - (half_len - dome_len)) / max(dome_len, 1e-5);
	if (dome_len > 0.0 && u > 0.0) lim = rad * pow(max(0.0, 1.0 - pow(min(u, 1.0), dome_p)), 1.0 / dome_p);
	return min(lim - rr, half_len - abs(al));
}
void vertex() {
	opos = VERTEX;
	up_o = (vec4(0.0, 1.0, 0.0, 0.0) * MODEL_MATRIX).xyz;
	eye_o = (inverse(MODEL_MATRIX) * vec4(INV_VIEW_MATRIX[3].xyz, 1.0)).xyz;
}
void fragment() {
	vec3 n = normalize(normalize(up_o) + axis * slosh);
	float ca = dot(n, axis);
	float h = rad * sqrt(max(0.0, 1.0 - ca * ca)) + half_len * abs(ca);
	float lv = dot(opos - center, n);
	float wave = stir * 0.0011 * (sin(dot(opos, vec3(310.0, 0.0, 170.0)) + TIME * 13.0) + sin(dot(opos, vec3(-120.0, 0.0, 260.0)) - TIME * 9.0));
	float d = (2.0 * fill - 1.0) * h + wave;
	if (fill <= 0.001 || lv > d) discard;
	vec3 deep = vec3(0.010, 0.11, 0.32); vec3 shallow = vec3(0.04, 0.33, 0.68);
	if (FRONT_FACING) {   // the water seen through the wall
		float depth = clamp((d - lv) / max(1.6 * h, 1e-4), 0.0, 1.0);
		vec3 c = mix(shallow, deep, depth);
		float caus = texture(noise_tex, opos.xz * 7.0 + opos.yy * 3.0 + vec2(TIME * 0.06, 0.0)).r * texture(noise_tex, opos.zy * 6.0 - vec2(0.0, TIME * 0.05) + 0.4).g;
		c += vec3(0.30, 0.55, 0.75) * smoothstep(0.30, 0.55, caus) * 0.30 * (1.0 - depth);
		float men = 1.0 - smoothstep(0.0, 0.0018, d - lv);   // (its top along the wall)
		c = mix(c, vec3(0.72, 0.88, 1.0), men * 0.75);
		float nv = abs(dot(NORMAL, VIEW));
		ALBEDO = albedo_of(c); ALPHA = clamp(0.55 + 0.2 * depth + men * 0.3 + (1.0 - nv) * 0.1, 0.0, 0.95);
	} else {   // the far wall: drawn only where the eye looks down into the water through its top
		vec3 ray = opos - eye_o; float den = dot(ray, n);
		if (abs(den) < 1e-7) discard;
		float t = (d - dot(eye_o - center, n)) / den;
		vec3 X = eye_o + ray * t;
		if (t <= 0.0 || t >= 1.0 || inside(X) < 0.0) discard;
		vec3 nw = vec3(0.0, 1.0, 0.0);
		vec2 q = X.xz * 260.0; float rip = stir + 0.15;
		nw.xz += rip * 0.05 * vec2(sin(q.x + TIME * 7.0) + sin(q.y * 0.7 - TIME * 5.0), cos(q.y + TIME * 6.0) + cos(q.x * 0.8 + TIME * 4.0));
		vec3 vw = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
		nw = normalize(nw); float nv = clamp(dot(nw, vw), 0.0, 1.0);
		float fr = 0.03 + 0.97 * pow(1.0 - nv, 5.0);
		vec3 r = reflect(-vw, nw);
		vec3 s = sky(r) + vec3(1.4) * smoothstep(0.90, 0.98, dot(r, normalize(vec3(0.45, 0.75, 0.3))));
		vec3 c = mix(mix(shallow, deep, 0.35), s, clamp(fr + 0.08, 0.0, 1.0));
		ALBEDO = albedo_of(c); ALPHA = 0.82;
	}
}
"""
static var _water_sh: Shader = null
## ...the water's material for a vessel (its uniforms as above)
static func water_mat(center: Vector3, axis: Vector3, rad: float, half_len: float, dome_len := 0.0, dome_p := 2.2) -> ShaderMaterial:
	if _water_sh == null: _water_sh = Shader.new(); _water_sh.code = WATER % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _water_sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	m.set_shader_parameter("center", center); m.set_shader_parameter("axis", axis.normalized()); m.set_shader_parameter("rad", rad); m.set_shader_parameter("half_len", half_len)
	m.set_shader_parameter("dome_len", dome_len); m.set_shader_parameter("dome_p", dome_p)
	return m
## the stream poured from the bottle: clear water running down it, brighter where it turns from you
const STREAM := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 opos;
%s
void vertex() { opos = VERTEX; }
void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL; float nv = abs(dot(n, VIEW));
	float a = atan(opos.y, opos.x);
	float st = texture(noise_tex, vec2(a * 0.32, opos.z * 1.2 + TIME * 2.6)).r;
	vec3 c = mix(vec3(0.22, 0.50, 0.88), vec3(0.86, 0.95, 1.0), clamp(smoothstep(0.45, 0.8, st) * 0.7 + pow(1.0 - nv, 2.0) * 0.6, 0.0, 1.0));
	ALBEDO = albedo_of(c); ALPHA = clamp(0.30 + 0.45 * pow(1.0 - nv, 1.5) + 0.25 * st, 0.0, 0.9);
}
"""
static var _stream_sh: Shader = null
static func stream_mat() -> ShaderMaterial:
	if _stream_sh == null: _stream_sh = Shader.new(); _stream_sh.code = STREAM % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _stream_sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return m

# ---------------- the water gun in your hands ----------------
const TANK_C := Vector3(0.0, TANK_Y, (TANK_Z.x + TANK_Z.y) * 0.5)   # the tank's middle, the bottle's (their water's shader cuts it about there)
const BOT_C := Vector3(0.0, 0.080, 0.0)
## the receiver's works seen dim through its clear sides: a core a little inside it, the light through the blue plastic,
## deeper blue round its edges (more plastic to see through there), lighter in its middle; the wall inside it behind the hood
static func receiver_core(k: ArtKit) -> void:
	k.paint(Color("1d68bd"), 0.0, 0.45, DBLUE); _slab(k, _inset_px(RECV_PX, 9.0), RECV_HW - 0.0024, 0.0075, 0.0, 3)
	k.paint(Color("4a9fd8"), 0.0, 0.40, DBLUE); _slab(k, _inset_px(RECV_PX, 26.0), RECV_HW - 0.0016, 0.0020, 0.0, 2)
	k.paint(Color("2a7cc6"), 0.0, 0.40, DBLUE)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0010, 225.0 * S, 20.0 * S), Vector3(sx * (RECV_HW - 0.0011), yp(602.0), zp(1362.0)), 0.0004, 1)
	k.paint(Color("2f86cf"), 0.0, 0.35, DBLUE)
	for q: Array in STUDS_PX: _stud(k, float(q[0]), float(q[1]), RECV_HW - 0.0010, float(q[2]) * S * 0.8, 0.0019)
## what does not move and is not clear
static func body(k: ArtKit) -> void:
	nozzle(k); collar(k); rail(k); works(k); receiver_core(k); receiver_marks(k); handle(k); frame(k); screws(k)
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(); var clear := clear_mat(); g.set_meta("mat", art)
	BottleArt._mi(g, "wg_body", body, art, "body")
	BottleArt._mi(g, "wg_tubes", tubes, clear, "tubes"); BottleArt._mi(g, "wg_recv", receiver, clear, "receiver")
	var wm := water_mat(TANK_C, Vector3(0.0, 0.0, 1.0), TANK_R - WALL, (TANK_Z.y - TANK_Z.x) * 0.5 - WALL, 195.0 * S, 2.2); g.set_meta("water", wm)
	BottleArt._mi(g, "wg_water", water_body, wm, "water")
	BottleArt._mi(g, "wg_tank", tank, clear, "tank").sorting_offset = 0.02   # (drawn over its water)
	var P := Node3D.new(); P.name = "pump"; g.add_child(P); BottleArt._mi(P, "wg_pump", pump, art, "grip")
	BottleArt._mi(g, "wg_plunger", plunger, art, "plunger")
	BottleArt._mi(g, "wg_trigger", trigger, art, "trigger").position = TRIGGER_AT
	BottleArt._mi(g, "wg_cap", cap, art, "cap").position = CAP_AT
	BottleArt._mi(g, "wg_rhand", right_hand, art, "rhand"); BottleArt._mi(g, "wg_rindex", right_index, art, "rindex").position = INDEX_AT
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	BottleArt._mi(H, "wg_lcup", left_cup, art, "cup")
	BottleArt._mi(H, "wg_lclaw", left_claw, art, "claw").set_meta("no_clear", true); BottleArt._mi(H, "wg_lwrap", left_wrap, art, "wrap").set_meta("no_clear", true)
	BottleArt._mi(g, "wg_lforearm", left_forearm, art, "lforearm").set_meta("no_clear", true)
	var B := Node3D.new(); B.name = "bottle"; g.add_child(B); B.visible = false
	var bm := water_mat(BOT_C, Vector3.UP, BOT_R - 0.0009, 0.078, 0.046, 1.6); B.set_meta("water", bm)
	BottleArt._mi(B, "wg_bwater", bottle_water, bm, "water").set_meta("no_clear", true)
	var bs := BottleArt._mi(B, "wg_bottle", bottle, clear, "shell"); bs.set_meta("no_clear", true); bs.sorting_offset = 0.02
	BottleArt._mi(B, "wg_blabel", bottle_label, art, "label").set_meta("no_clear", true)
	var st := BottleArt._mi(g, "wg_stream", stream, stream_mat(), "pour"); st.visible = false; st.set_meta("no_clear", true); st.sorting_offset = 0.04
	pose(g, -1.0, float(MAG), float(MAG), 9.0)
	return g

## 0 before a, 1 after b, eased between
static func _k(f: float, a: float, b: float) -> float: return BottleArt._ease((f - a) / (b - a))
## how full the tank is (of its height) with mag shots of max_mag left in it
static func level(mag: float, max_mag: float) -> float: return lerpf(LOW, FULL, clampf(mag / maxf(max_mag, 1.0), 0.0, 1.0))
## after a shot (s seconds since it), while it has water left: the pump drawn back (S_BACK) and pushed home (S_HOME): how far
## back it is; their sounds (Toys.SHOT_SND)
const S_BACK := Vector2(0.22, 0.38)
const S_HOME := Vector2(0.42, 0.58)
static func pump_after(s: float) -> float: return TRAVEL * (_k(s, S_BACK.x, S_BACK.y) - _k(s, S_HOME.x, S_HOME.y))
const SHOT_SND := [[S_BACK.x, "toy_wpump_back"], [S_HOME.x, "toy_wpump_home"]]
# a reload (of RELOAD): the gun brought up before you and turned, its tank toward you (hold: over R_IN, back over R_OUT); your
# left hand off the pump (R_LET) and over the cap (R_CLAW); two strokes unscrew it (R_UNSCREW), it is lifted off (R_LIFT) and
# taken away out of sight (R_DROP); up with the bottle (R_BRING), poured (R_POUR: the tank fills), taken away (R_TAKE); up with
# the cap (R_CAP), let down onto the neck (R_SEAT), two strokes screw it home (R_SCREW); your hand off it (R_LEAVE) and back
# under the pump (R_BACK); the pump worked once (R_PUMP: back, home)
const R_IN := Vector2(0.0, 0.10)
const R_OUT := Vector2(0.86, 0.96)
const R_LET := Vector2(0.01, 0.05)
const R_CLAW := Vector2(0.05, 0.10)
const R_UNSCREW := Vector2(0.10, 0.24)
const R_LIFT := Vector2(0.24, 0.27)
const R_DROP := Vector2(0.27, 0.32)
const R_BRING := Vector2(0.32, 0.40)
const R_POUR := Vector2(0.40, 0.62)
const R_TAKE := Vector2(0.62, 0.69)
const R_CAP := Vector2(0.69, 0.74)
const R_SEAT := Vector2(0.74, 0.76)
const R_SCREW := Vector2(0.76, 0.85)
const R_LEAVE := Vector2(0.85, 0.87)
const R_BACK := Vector2(0.87, 0.90)
const R_PUMP := Vector2(0.90, 0.99)
## its sounds as it goes (Toys.RELOAD_SND): the cap unscrewed, the water poured in, the cap screwed home, the pump worked
const RELOAD_SND := [[R_UNSCREW.x, "toy_wcap_off"], [R_POUR.x + 0.01, "toy_wpour"], [R_SCREW.x, "toy_wcap_on"], [R_PUMP.x, "toy_wpump_back"], [(R_PUMP.x + R_PUMP.y) * 0.5, "toy_wpump_home"]]
const TURN := 1.22                 # a stroke of your hand on the cap (70 degrees); the cap's rise up its thread over two
const RISE := 0.0032
const LIFT := 0.028                # ...lifted off the neck this far, and taken away
const NECK_TOP := 0.1566           # the neck's mouth
const HOLD_POS := Vector3(-0.12, 0.05, -0.06)   # held up to be filled: where from its place at your hip, and how turned
const HOLD_ROT := Vector3(0.15, 0.90, 0.45)
const AWAY := Vector3(-0.24, -0.30, 0.12)       # where your left hand goes out of sight (as you see it: from what it held), how it turns
const AWAY_ROT := Vector3(0.6, 0.0, 0.7)
const TILT := Vector2(1.72, 2.08)               # the bottle tipped as it pours (from upright, its mouth toward your right): at first, at last
const MOUTH_UP := 0.016                         # its mouth over the neck's
const BOT_FULL := 0.86                          # how full the bottle is before it is poured, after

## how far the gun is brought up and turned to be filled, f of the way through a reload (0: at your hip, 1: held up)
static func held(f: float) -> float: return _k(f, R_IN.x, R_IN.y) * (1.0 - _k(f, R_OUT.x, R_OUT.y)) if f >= 0.0 else 0.0
## a way as you see it (held up to be filled) in the gun's own frame
static func _seen(v: Vector3) -> Vector3: return Basis.from_euler(HOLD_ROT).inverse() * v
## your left hand going out of sight from at (u 0: at, 1: gone), what it holds with it
static func _away(at: Transform3D, u: float) -> Transform3D:
	var off := Transform3D(Basis.from_euler(AWAY_ROT) * at.basis, at.origin + _seen(AWAY))
	return at.interpolate_with(off, u)
## your hand on the cap (its frame: the cap's), turned so, up so far
static func _claw(turn: float, up: float) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn), CAP_AT + Vector3(0.0, up, 0.0))
## the cap's turn and your hand's about the neck (radians, anticlockwise from above: unscrewing), u of the way through two
## strokes (each: your hand turns it TURN, lets go and turns back for the next), and how far your hand is lifted off it
static func _strokes(u: float) -> Vector3:
	var i := mini(int(u * 2.0), 1); var t := clampf(u * 2.0 - i, 0.0, 1.0)
	var on := BottleArt._ease(t / 0.62); var back := BottleArt._ease((t - 0.62) / 0.38) if i == 0 else 0.0
	return Vector3(TURN * (i + on), TURN * (on - back - 0.5), 0.003 * sin(back * PI))
const CARRY := TURN * 1.5   # (the cap's turn from your hand's as it is carried)
## where the bottle is as it pours, tipped tl from upright (its mouth toward your right as you see it, its foot up to your left,
## the palm of your hand over it): its mouth over the neck
static func pour_xf(tl: float) -> Transform3D:
	var up := _seen(Vector3.UP); var rt := _seen(Vector3.RIGHT); var bk := _seen(Vector3.BACK)
	var b := Basis(bk, -tl) * Basis(rt, up, bk)
	return Transform3D(b, Vector3(0.0, NECK_TOP, NECK.z) + up * MOUTH_UP - b.y * BOT_H)
## the bottle as a reload goes (from out of sight, tipped, poured, taken away) and how full it is
static func bottle_at(f: float) -> Array:
	if f < R_POUR.x: return [_away(pour_xf(TILT.x - 0.45), 1.0 - _k(f, R_BRING.x, R_BRING.y)), BOT_FULL]
	var tl := TILT.x - 0.45 + 0.45 * _k(f, R_POUR.x, R_POUR.x + 0.03) + (TILT.y - TILT.x) * _k(f, R_POUR.x, R_POUR.y)
	if f < R_POUR.y: return [pour_xf(tl), lerpf(BOT_FULL, 0.05, _k(f, R_POUR.x + 0.01, R_POUR.y))]
	return [_away(pour_xf(TILT.y - 0.6 * _k(f, R_TAKE.x, R_TAKE.y)), _k(f, R_TAKE.x, R_TAKE.y)), 0.05]

## how it looks now: f how far a reload has got (-1: not reloading), mag the shots left of max_mag, s the seconds since the
## last shot (it goes on counting through a reload). Returns what it shows, for the checks: {level (how full the tank is, of
## its height), pump (drawn back, metres), trigger (its turn), cap (its turn about the neck), cap_up (how far it is up off its
## seat; -1: away from the neck), hand (your left: "cup", "claw" or "wrap"), bottle (seen), bottle_fill, pour (the stream seen)}
static func pose(g: Node3D, f: float, mag: float, max_mag: float, s: float) -> Dictionary:
	var rl := f >= 0.0
	var trig := TRIGGER_PULL * (1.0 - BottleArt._ease((s - 0.10) / 0.06)) if not rl and s < 0.3 else 0.0
	(g.get_node("trigger") as Node3D).rotation.x = trig
	(g.get_node("rindex") as Node3D).basis = Basis.from_euler(Vector3(0.0, -0.14 * trig, 0.0))
	var lv := level(mag, max_mag)
	if not rl and s < 0.15 and mag < max_mag: lv = lerpf(level(mag + 1.0, max_mag), lv, BottleArt._ease(s / 0.15))   # (down a sixth as the shot goes)
	var pu := clampf((f - R_PUMP.x) / (R_PUMP.y - R_PUMP.x), 0.0, 1.0) if rl else 0.0
	var pz := (TRAVEL * (_k(pu, 0.0, 0.5) - _k(pu, 0.5, 1.0)) if rl else (pump_after(s) if mag > 0.0 else 0.0))
	var pump_xf := Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, pz))
	var hand := "cup"; var HX := pump_xf; var cap_t := 0.0; var cap_up := 0.0; var CX := _claw(0.0, 0.0); var cap_seen := true
	var bott := false; var BX := Transform3D.IDENTITY; var bfill := BOT_FULL; var pour := false
	var sl := 0.0; var stir := 0.0; var sw := 0.0   # (sw: your hand's turn on the cap, from as made)
	if not rl:
		sl = 0.20 * exp(-s * 4.0) * sin(s * 15.0) + (0.10 * sin(clampf((s - S_BACK.x) / (S_HOME.y - S_BACK.x), 0.0, 1.0) * TAU) if mag > 0.0 else 0.0)
		stir = 0.8 * exp(-s * 3.0)
	else:
		lv = lerpf(lv, FULL, _k(f, R_POUR.x + 0.01, R_POUR.y))
		stir = 0.9 * _k(f, R_POUR.x, R_POUR.x + 0.03) * (1.0 - _k(f, R_POUR.y, R_POUR.y + 0.12)) + 0.3 * sin(pu * PI)
		sl = 0.08 * sin(pu * TAU)
		if f < R_LET.x: pass
		elif f < R_CLAW.x: HX = _away(pump_xf, _k(f, R_LET.x, R_LET.y))
		elif f < R_UNSCREW.x: hand = "claw"; sw = -TURN * 0.5; HX = _away(_claw(sw, 0.0), 1.0 - _k(f, R_CLAW.x, R_CLAW.y))
		elif f < R_UNSCREW.y:
			hand = "claw"; var st := _strokes((f - R_UNSCREW.x) / (R_UNSCREW.y - R_UNSCREW.x))
			cap_t = st.x; cap_up = RISE * st.x / (2.0 * TURN); sw = st.y; HX = _claw(sw, cap_up + st.z); CX = _claw(cap_t, cap_up)
		elif f < R_DROP.y:
			hand = "claw"; cap_t = 2.0 * TURN; cap_up = RISE + LIFT * _k(f, R_LIFT.x, R_LIFT.y); sw = TURN * 0.5
			HX = _away(_claw(sw, cap_up), _k(f, R_DROP.x, R_DROP.y)); CX = HX * Transform3D(Basis(Vector3.UP, CARRY), Vector3.ZERO)
			if f >= R_DROP.x: cap_up = -1.0   # (gone with your hand)
		elif f < R_CAP.x:
			hand = "wrap"; cap_seen = false; cap_up = -1.0; bott = true; var bt := bottle_at(f); BX = bt[0]; bfill = bt[1]; HX = BX
			pour = f > R_POUR.x + 0.012 and f < R_POUR.y - 0.006
		elif f < R_SCREW.x:
			hand = "claw"; cap_t = 2.0 * TURN; cap_up = RISE + LIFT * (1.0 - _k(f, R_SEAT.x, R_SEAT.y)); sw = TURN * 0.5
			HX = _away(_claw(sw, cap_up), 1.0 - _k(f, R_CAP.x, R_CAP.y)); CX = HX * Transform3D(Basis(Vector3.UP, CARRY), Vector3.ZERO)
			if f < R_SEAT.x: cap_up = -1.0
		elif f < R_LEAVE.x:
			hand = "claw"; var st2 := _strokes((f - R_SCREW.x) / (R_SCREW.y - R_SCREW.x))
			cap_t = 2.0 * TURN - st2.x; cap_up = RISE * cap_t / (2.0 * TURN); sw = -st2.y; HX = _claw(sw, cap_up + st2.z); CX = _claw(cap_t, cap_up)
		elif f < R_BACK.x: hand = "claw"; sw = -TURN * 0.5; HX = _away(_claw(sw, 0.0), _k(f, R_LEAVE.x, R_LEAVE.y))
		elif f < R_BACK.y: HX = _away(pump_xf, 1.0 - _k(f, R_BACK.x, R_BACK.y))
	(g.get_node("pump") as Node3D).position.z = pz; (g.get_node("plunger") as Node3D).position.z = pz * 0.8   # (the plunger in the barrel goes with it, less far)
	var C: Node3D = g.get_node("cap"); C.visible = cap_seen; C.transform = CX
	var H: Node3D = g.get_node("lhand"); H.transform = HX
	for nm: String in ["cup", "claw", "wrap"]: (H.get_node(nm) as Node3D).visible = hand == nm
	var FA: Node3D = g.get_node("lforearm"); FA.visible = hand != "cup"
	if hand != "cup": FA.transform = forearm_xf(HX * (claw_w0() if hand == "claw" else wrap_w0()), held(f), sw)
	var B: Node3D = g.get_node("bottle"); B.visible = bott
	if bott: B.transform = BX; var bm: ShaderMaterial = B.get_meta("water"); bm.set_shader_parameter("fill", bfill); bm.set_shader_parameter("stir", 0.6 if pour else 0.1)
	var PL: Node3D = g.get_node("pour"); PL.visible = pour
	if pour: RaceArt.stretch(PL, BX * Vector3(0.0, BOT_H - 0.002, 0.0), Vector3(0.0, NECK_TOP - 0.004, NECK.z))
	var wm: ShaderMaterial = g.get_meta("water"); wm.set_shader_parameter("fill", lv); wm.set_shader_parameter("slosh", sl); wm.set_shader_parameter("stir", stir)
	return {"level": lv, "pump": pz, "trigger": trig, "cap": cap_t, "cap_up": cap_up, "hand": hand, "bottle": bott, "bottle_fill": bfill if bott else 0.0, "pour": pour}

## your left forearm (lforearm) from the wrist at w (in the gun's frame), the gun held up m of the way, your hand turned sw on
## the cap: toward your elbow as you see it (ARM_VIEW), its strap's tab up
static func forearm_xf(w: Vector3, m: float, sw := 0.0) -> Transform3D:
	var inv := Basis.from_euler(HOLD_ROT * m).inverse()
	var d := Basis(Vector3.UP, SWING * sw) * (inv * ARM_VIEW.normalized())
	return Transform3D(Basis.looking_at(d, inv * Vector3.UP), w)

## how the gun is held as it is filled, from its place at your hip (main adds them: [where, how turned]): brought up before
## you and turned so its tank is toward you; a jolt as the cap comes off, as it goes home, as the pump is worked
static func hold(f: float) -> Array:
	if f < 0.0: return [Vector3.ZERO, Vector3.ZERO]
	var m := held(f)
	var j := sin(clampf((f - R_LIFT.x) / 0.05, 0.0, 1.0) * PI) - 0.6 * sin(clampf((f - R_SCREW.y + 0.03) / 0.05, 0.0, 1.0) * PI)
	var p := sin(clampf((f - R_PUMP.x) / (R_PUMP.y - R_PUMP.x), 0.0, 1.0) * TAU)
	return [HOLD_POS * m + Vector3(0.0, 0.003 * j, 0.004 * p), HOLD_ROT * m + Vector3(0.012 * j, 0.0, 0.0)]
