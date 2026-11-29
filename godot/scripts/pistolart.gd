class_name PistolArt
extends RefCounted
## The pistol (P9, the one you start with) as the reference pictures show it: a big-bore pistol of the Desert Eagle's kind:
## the fixed barrel's heavy block (full width at its front, under its front sight; behind it narrower over its top, with
## the long flat down each side below), the rail of teeth along its top, its round end going into the slide; the slide
## with its slanted grooves, its lower back half, the rear sight, the safety on each side and the port on its right; the
## frame's dust cover, the takedown knob, the slide stop and the pins, the trigger guard and the trigger, the exposed
## hammer, the beavertail over your hand, the raked grip with its black panels and the magazine's base. After each shot the
## slide comes back and the empty case flies out to the right; as you reload (the first picture) the magazine drops out,
## your left hand brings the next and pushes it in, then pulls the slide back and lets it go.
## Measured from the side view (2752 x 1536: the muzzle's face at x 268, the bore at y 332), the muzzle where the game's has
## always been (-0.16 m) and the slide's back where the old slide's was (+0.05 m); widths from the top view. Drawn in M4Art's
## make: its shader and materials (the customisation's paint on the slide, the barrel and the frame and, darker, on the grip).

const S := 0.21 / 2117.0
const BORE := 0.012
const BY := 332.0                              # the bore's row in the side view
## the side view's pixels as the pistol's own metres: x along it (z, + back toward you), y up
static func zp(px: float) -> float: return (px - 268.0) * S - 0.16
static func yp(py: float) -> float: return (BY - py) * S + BORE

const BORE_R := 64.0 * S                       # its .50 bore
const BARREL_R := 110.0 * S                    # the round barrel behind the block, into the slide
## half widths (the top view's): the barrel's block, its narrower top, the rail, the slide, the frame
const BLOCK_X := 0.0144; const TOP_X := 0.0111; const RAIL_X := 0.0072; const SLIDE_X := 0.0144; const FRAME_X := 0.0128
const RAIL_TOP := (BY - 225.0) * S + BORE      # the teeth of the rail along the barrel's top
const SIGHT_Z := (870.0 - 268.0) * S - 0.16    # an optic's middle on it
const UNDER_Z := (900.0 - 268.0) * S - 0.16    # the laser's place, on a short rail under the dust cover...
const UNDER_FACE := (BY - 590.0) * S + BORE    # ...whose bottom is here
const UNDER_TEETH := UNDER_FACE - 0.0058
const GRIP := Vector3(0, (BY - 980.0) * S + BORE, (2110.0 - 268.0) * S - 0.16)    # your right hand's place, on the grip...
const SUPPORT := Vector3(0, (BY - 1080.0) * S + BORE, (1890.0 - 268.0) * S - 0.16)   # ...and your left hand's, under it
const OPTIC_SCALE := 0.65                       # the customisation's optics, on its rail, at this much of a rifle's
const SLIDE_BACK := 0.026                       # how far the slide comes back
const PORT := Vector3(SLIDE_X, (BY - 290.0) * S + BORE, (1830.0 - 268.0) * S - 0.16)   # the empty case's place in the port (right)
const MAG_AXIS := Vector3(0, -0.986, 0.166)     # the way the magazine slides out of the grip (down it, back as the grip is raked)
const MAG_HOLD := Vector3(0, (BY - 1394.0) * S + BORE - 0.021, (2076.0 - 268.0) * S - 0.16)   # your left hand's place on a magazine it holds (under its base plate)
const RACK := Vector3(0, (BY - 262.0) * S + BORE, (2230.0 - 268.0) * S - 0.16)   # ...and over the slide's back, to pull it
const C_SLIDE := Color("56585b"); const C_BARREL := Color("5e6063"); const C_FLAT := Color("6c6e72"); const C_FRAME := Color("46474a")
const C_STEEL := Color("3b3c3f"); const C_GRIPP := Color("1d1d1f"); const C_BRASS := Color("b89346")

## an outline side-on, as the side view's pixels [x, y], made a slab t thick across the pistol at x
static func side_px(k: ArtKit, pts: Array, t: float, bevel := 0.0012, steps := 2, x := 0.0) -> void:
	var zy: Array = []
	for q: Array in pts: zy.push_back(Vector2(zp(float(q[0])), yp(float(q[1]))))
	RaceArt.side(k, zy, t, bevel, steps, x)
## a round thing along the pistol, its outline [radius in metres, distance forward] from z_back, round the bore unless said
static func bore(k: ArtKit, z_back: float, prof: Array, n := 24, y := BORE, x := 0.0, a0 := 0.0, a1 := TAU, caps := true) -> void:
	M4Art.bore(k, z_back, prof, n, y, x, a0, a1, caps)
## a pin's or a screw's head on a side face (sx: -1 the left, yours; 1 the right), r round
static func head(k: ArtKit, sx: float, x: float, py: float, px: float, r: float, h := 0.0008, slot := false) -> void:
	k.at(Vector3(sx * x, yp(py), zp(px)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(r, r * 0.86, h, 14); k.pop()
	if slot: k.paint(M4Art.C_DARK, 0.2, 0.6, M4Art.PLAIN); k.rbox(Vector3(0.0003, r * 1.6, r * 0.28), Vector3(sx * (x + h + 0.00005), yp(py), zp(px)), 0.0001, 1)
## a slanted groove cut in a side face (sx), from a to b in the picture's pixels, w wide
static func groove(k: ArtKit, sx: float, x: float, a: Vector2, b: Vector2, w: float) -> void:
	var pa := Vector3(sx * x, yp(a.y), zp(a.x)); var pb := Vector3(sx * x, yp(b.y), zp(b.x))
	k.at((pa + pb) * 0.5, Vector3(atan2(-(pb.y - pa.y), pb.z - pa.z), 0, 0)); k.rbox(Vector3(0.0006, w, pa.distance_to(pb)), Vector3.ZERO, 0.0002, 1); k.pop()

## each piece of the body: [name, role, maker]. "slide": what comes back with the slide after a shot (and as you rack it),
## "mag": the magazine (out and in as you reload)
static func pieces() -> Array:
	return [["barrel", "", _barrel], ["rail", "", _rail], ["fsight", "", _fsight], ["slide", "slide", _slide], ["rsight", "slide", _rsight], ["safety", "slide", _safety],
		["frame", "", _frame], ["tail", "", _tail], ["hammer", "", _hammer], ["guard", "", _guard], ["trigger", "", _trigger], ["grip", "", _grip], ["mag", "mag", mag]]

## the fixed barrel (as the picture's): its block, full width at its front under the front sight (its face's lower edge
## cut back), narrower over its top behind (its back end rounded off where the round barrel shows), the long flat down each
## side below; the .50 bore in its face, dark a way in; its round end going into the slide (under the slide's taller front
## half: it shows as the slide comes back)
static func _barrel(k: ArtKit) -> void:
	k.paint(C_BARREL, 0.6, 0.38, M4Art.STEEL, 1)
	side_px(k, [[268.0, 372.0], [1666.0, 372.0], [1666.0, 550.0], [335.0, 550.0], [300.0, 440.0], [268.0, 380.0]], BLOCK_X * 2.0, 0.0016, 2)   # its lower part, full width...
	side_px(k, [[268.0, 222.0], [274.0, 220.0], [445.0, 220.0], [478.0, 228.0], [505.0, 244.0], [522.0, 247.0], [522.0, 374.0], [268.0, 374.0]], BLOCK_X * 2.0, 0.0016, 2)   # ...its front over it...
	side_px(k, [[520.0, 247.0], [1250.0, 247.0], [1330.0, 255.0], [1360.0, 270.0], [1375.0, 310.0], [1380.0, 350.0], [1372.0, 374.0], [520.0, 374.0]], TOP_X * 2.0, 0.0018, 2)   # ...and behind, narrower
	k.paint(C_FLAT, 0.65, 0.32, M4Art.STEEL, 1)   # the long flat down each side, brushed
	for sx: float in [-1.0, 1.0]: side_px(k, [[522.0, 378.0], [1666.0, 378.0], [1666.0, 546.0], [522.0, 546.0]], 0.0016, 0.0004, 1, sx * (BLOCK_X - 0.0004))
	k.paint(C_SLIDE, 0.6, 0.36, M4Art.STEEL, 1)
	bore(k, zp(1950.0), [[BARREL_R, 0.0], [BARREL_R, zp(1950.0) - zp(1340.0)]], 36, BORE, 0.0, 0.0, TAU, false)   # (inside the slide's taller front half)
	k.paint(Color("4c4e51"), 0.6, 0.4, M4Art.STEEL, 1)   # (the line round it at its root)
	bore(k, zp(1424.0), [[BARREL_R + 0.0002, 0.0], [BARREL_R + 0.0002, 0.0006]], 36, BORE, 0.0, 0.0, TAU, false)
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)   # the bore
	bore(k, zp(268.0) - 0.0002, [[BORE_R, 0.0], [0.0, 0.0]], 24, BORE, 0.0, 0.0, TAU, false)

## the rail along the barrel's top (as the picture's): its spine and nine teeth
static func _rail(k: ArtKit) -> void:
	k.paint(C_BARREL, 0.6, 0.38, M4Art.STEEL, 1)
	side_px(k, [[500.0, 240.0], [1240.0, 240.0], [1240.0, 248.0], [500.0, 248.0]], RAIL_X * 2.0, 0.0004, 1)
	for i in 9:
		var c := 553.0 + 80.0 * i
		k.rbox(Vector3(RAIL_X * 2.0, 17.0 * S, 34.0 * S), Vector3(0, yp(233.5), zp(c)), 0.0005, 1)

## the front sight on the block's front (as the picture's): its dovetailed base and its blade, rounded at its front, sloped
## down behind
static func _fsight(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
	side_px(k, [[312.0, 221.0], [392.0, 221.0], [392.0, 212.0], [312.0, 212.0]], 0.011, 0.0004, 1)
	side_px(k, [[316.0, 214.0], [320.0, 196.0], [332.0, 172.0], [350.0, 165.0], [366.0, 168.0], [420.0, 210.0], [422.0, 214.0]], 0.0033, 0.0007, 1)

## the slide (as the picture's): its front over the barrel, its back half lower, its slanted back; the slanted grooves (six
## ahead, five under the safety, the back half's edge between them), the port on its right
static func _slide(k: ArtKit) -> void:
	k.paint(C_SLIDE, 0.6, 0.36, M4Art.STEEL, 1)
	side_px(k, [[1662.0, 222.0], [1670.0, 211.0], [1684.0, 208.0], [1956.0, 208.0], [1968.0, 238.0], [2250.0, 238.0], [2285.0, 270.0], [2325.0, 320.0], [2350.0, 362.0],
		[2366.0, 450.0], [2380.0, 553.0], [1662.0, 553.0]], SLIDE_X * 2.0, 0.003, 3)
	k.paint(Color("3e3f42"), 0.55, 0.45, M4Art.STEEL, 1)
	for sx: float in [-1.0, 1.0]:
		for i in 6: groove(k, sx, SLIDE_X, Vector2(1706.0 + 46.0 * i, 330.0), Vector2(1756.0 + 46.0 * i, 551.0), 16.0 * S)
		for i in 5: groove(k, sx, SLIDE_X, Vector2(2055.0 + 46.5 * i, 435.0), Vector2(2085.0 + 46.5 * i, 551.0), 16.0 * S)
		groove(k, sx, SLIDE_X, Vector2(1971.0, 272.0), Vector2(2040.0, 551.0), 6.0 * S)   # (from below the slide's rounded top edge)
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)   # the port on its right
	k.rbox(Vector3(0.0008, (330.0 - 250.0) * S, (1950.0 - 1700.0) * S), Vector3(SLIDE_X + 0.0002, yp(290.0), zp(1825.0)), 0.0004, 1)

## the rear sight on the slide's back (as the picture's): its two ears either side of the notch, ramped at their fronts
static func _rsight(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
	var ear := [[2108.0, 240.0], [2112.0, 224.0], [2184.0, 170.0], [2196.0, 166.0], [2236.0, 166.0], [2242.0, 174.0], [2242.0, 240.0]]
	for sx: float in [-1.0, 1.0]: side_px(k, ear, 0.006, 0.0008, 1, sx * 0.0075)
	side_px(k, [[2108.0, 240.0], [2114.0, 214.0], [2238.0, 214.0], [2242.0, 240.0]], 0.0156, 0.0006, 1)   # (the notch's floor between them)

## the safety on each side of the slide (as the picture's): its lever's plate round the pivot, the ribbed thumb piece, the
## screw; on your side the red dot that shows it is off
static func _safety(k: ArtKit) -> void:
	for sx: float in [-1.0, 1.0]:
		k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
		side_px(k, [[2030.0, 300.0], [2060.0, 282.0], [2225.0, 282.0], [2255.0, 300.0], [2265.0, 340.0], [2250.0, 380.0], [2215.0, 400.0], [2110.0, 420.0], [2060.0, 405.0], [2030.0, 360.0]],
			0.0016, 0.0005, 1, sx * (SLIDE_X + 0.0006))
		k.paint(Color("2c2d30"), 0.45, 0.5, M4Art.STEEL)   # (its thumb piece darker, ribbed across)
		side_px(k, [[2018.0, 330.0], [2028.0, 302.0], [2052.0, 290.0], [2080.0, 292.0], [2100.0, 312.0], [2106.0, 345.0], [2098.0, 382.0], [2086.0, 392.0], [2050.0, 372.0]],
			0.0022, 0.0006, 1, sx * (SLIDE_X + 0.0019))
		k.paint(Color("4a4b4f"), 0.5, 0.42, M4Art.STEEL)
		for i in 7: groove(k, sx, SLIDE_X + 0.003, Vector2(2026.0 + i * 3.0, 304.0 + 11.0 * i), Vector2(2094.0 - i * 1.5, 302.0 + 11.0 * i), 3.0 * S)
		k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
		head(k, sx, SLIDE_X + 0.0013, 340.0, 2205.0, 30.0 * S, 0.0009, true)
	k.paint(Color("c62a1c"), 0.1, 0.5, M4Art.PLAIN)
	k.at(Vector3(-(SLIDE_X + 0.0014), yp(405.0), zp(2108.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0007, 0.0007, 0.0003, 10); k.pop()

## the frame (as the picture's): the dust cover under the barrel and the frame over the trigger guard; the grip's frame with
## the beavertail over your hand and the grip's base; the takedown knob, the slide stop with its knob, the pins
static func _frame(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.5, 0.45, M4Art.STEEL, 1)
	side_px(k, [[395.0, 553.0], [1850.0, 553.0], [1850.0, 880.0], [1790.0, 885.0], [1790.0, 650.0], [1455.0, 650.0], [1420.0, 640.0], [1330.0, 610.0], [1250.0, 594.0],
		[412.0, 590.0], [396.0, 578.0]], FRAME_X * 2.0, 0.0012, 2)
	side_px(k, [[1840.0, 553.0], [2380.0, 553.0], [2404.0, 556.0], [2414.0, 590.0], [2410.0, 620.0], [2370.0, 645.0], [2320.0, 680.0], [2282.0, 730.0], [2258.0, 800.0], [2262.0, 900.0], [2290.0, 990.0], [2340.0, 1070.0],
		[2378.0, 1150.0], [2395.0, 1240.0], [2396.0, 1300.0], [2390.0, 1358.0], [1950.0, 1360.0], [1940.0, 1300.0], [1922.0, 1240.0], [1895.0, 1100.0], [1868.0, 950.0],
		[1852.0, 800.0], [1840.0, 660.0]], FRAME_X * 2.0, 0.0009, 2)
	k.paint(Color("2c2d30"), 0.4, 0.55, M4Art.STEEL, 1)   # the takedown knob's recess and its head
	for sx: float in [-1.0, 1.0]:
		k.at(Vector3(sx * FRAME_X, yp(578.0), zp(1445.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(40.0 * S, 38.0 * S, 0.0005, 22); k.pop()
	k.paint(C_STEEL, 0.55, 0.4, M4Art.STEEL)
	for sx: float in [-1.0, 1.0]:
		k.at(Vector3(sx * (FRAME_X + 0.0003), yp(578.0), zp(1445.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(30.0 * S, 26.0 * S, 0.0009, 20); k.pop()
		head(k, sx, FRAME_X, 662.0, 1445.0, 27.0 * S, 0.0011); k.paint(C_STEEL, 0.55, 0.4, M4Art.STEEL)
		head(k, sx, FRAME_X, 835.0, 1820.0, 27.0 * S, 0.0011); k.paint(C_STEEL, 0.55, 0.4, M4Art.STEEL)
	side_px(k, [[1714.0, 594.0], [1960.0, 594.0], [1972.0, 568.0], [2050.0, 566.0], [2058.0, 580.0], [2054.0, 628.0], [1762.0, 630.0], [1722.0, 626.0]], 0.0018, 0.0005, 1, -(FRAME_X + 0.0007))   # the slide stop
	k.at(Vector3(-(FRAME_X + 0.0014), yp(610.0), zp(1740.0)), Vector3(0, 0, PI / 2.0)); k.cyl(25.0 * S, 22.0 * S, 0.0018, 16); k.pop()

## the beavertail over your hand (as the pictures'): out from the frame's back, narrowing and thinning to its rounded end
static func _tail(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.5, 0.45, M4Art.STEEL, 1)
	var mid := [[2372.0, 586.0], [2420.0, 586.0], [2470.0, 590.0], [2516.0, 598.0], [2550.0, 605.0], [2568.0, 610.0], [2575.0, 611.0]]
	var tall := [66.0, 58.0, 46.0, 34.0, 25.0, 17.0, 11.0]; var wide := [0.0236, 0.0222, 0.0204, 0.0182, 0.0152, 0.0112, 0.006]
	var path := PackedVector3Array(); var sc: Array = []
	for i in mid.size():
		path.push_back(Vector3(0, yp(float(mid[i][1])), zp(float(mid[i][0])))); sc.push_back(Vector2(float(tall[i]) / 66.0, float(wide[i]) / 0.0236))
	k.sweep(path, ArtKit.rrect(66.0 * S, 0.0236, 0.0026, 3), sc, Vector3.RIGHT)

## the hammer (as the picture's): cocked back behind the slide, its spur ribbed
static func _hammer(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.55, 0.4, M4Art.STEEL)
	side_px(k, [[2338.0, 330.0], [2332.0, 314.0], [2350.0, 303.0], [2400.0, 304.0], [2440.0, 306.0], [2456.0, 316.0], [2452.0, 330.0], [2432.0, 343.0], [2412.0, 362.0],
		[2400.0, 400.0], [2396.0, 450.0], [2370.0, 450.0], [2366.0, 380.0]], 0.0066, 0.0012, 1)
	k.paint(Color("2a2b2e"), 0.45, 0.5, M4Art.STEEL)
	for i in 5: k.rbox(Vector3(0.0068, 0.0012, 0.0011), Vector3(0, yp(302.0), zp(2404.0 + i * 10.0)), 0.0003, 1)   # (the serrations along its top)

## the trigger guard (as the picture's): straight down at its front, rounded under, flat back to the grip
static func _guard(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.5, 0.45, M4Art.STEEL, 1)
	var g := PackedVector3Array()
	for q: Array in [[1437.0, 640.0], [1437.0, 780.0], [1442.0, 838.0], [1460.0, 864.0], [1500.0, 872.0], [1650.0, 873.0], [1798.0, 873.0]]:
		g.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(g), 4), ArtKit.rrect(30.0 * S, 0.012, 0.0013, 2), Vector2.ONE, Vector3.RIGHT)

## the trigger (as the picture's): a blade curving forward to its tip
static func _trigger(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.55, 0.4, M4Art.STEEL)
	var tr := PackedVector3Array()
	for q: Array in [[1712.0, 650.0], [1734.0, 705.0], [1742.0, 760.0], [1730.0, 808.0], [1694.0, 836.0], [1670.0, 842.0]]: tr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	var tp := ArtKit.spline(Array(tr), 4); var ts: Array = []
	for i in tp.size(): var f := float(i) / (tp.size() - 1); ts.push_back(Vector2(lerpf(1.0, 0.34, f * f), lerpf(1.0, 0.8, f)))
	k.sweep(tp, ArtKit.rrect(44.0 * S, 0.0058, 0.0012, 2), ts, Vector3.RIGHT)

## the grip's black panels on both sides (as the picture's): smooth at their edges, the frame's metal showing round them,
## their middles finely textured
static func _grip(k: ArtKit) -> void:
	for sx: float in [-1.0, 1.0]:
		k.paint(C_GRIPP, 0.0, 0.62, M4Art.POLY, 2)
		side_px(k, [[1856.0, 664.0], [2085.0, 664.0], [2085.0, 580.0], [2210.0, 580.0], [2230.0, 650.0], [2246.0, 800.0], [2252.0, 900.0], [2280.0, 990.0], [2330.0, 1070.0],
			[2366.0, 1150.0], [2382.0, 1240.0], [2384.0, 1296.0], [1950.0, 1296.0], [1932.0, 1240.0], [1906.0, 1100.0], [1880.0, 950.0], [1864.0, 800.0]], 0.0036, 0.0012, 2, sx * (FRAME_X + 0.0016))
		k.paint(Color("26262a"), 0.0, 0.85, M4Art.STIPPLE, 2)
		side_px(k, [[1888.0, 716.0], [2110.0, 712.0], [2196.0, 760.0], [2240.0, 860.0], [2256.0, 940.0], [2306.0, 1030.0], [2336.0, 1140.0], [2342.0, 1236.0], [2328.0, 1264.0],
			[1992.0, 1264.0], [1928.0, 1100.0], [1894.0, 900.0]], 0.0008, 0.0003, 1, sx * (FRAME_X + 0.0035))

## the magazine (as the picture's): its base plate under the grip and its body up inside it (seen as it comes out), the top
## round's brass at its lips. (The next one, in your left hand as you reload, is the same)
static func mag(k: ArtKit) -> void:
	k.paint(Color("2a2b2e"), 0.4, 0.5, M4Art.STEEL)
	side_px(k, [[1856.0, 1360.0], [2290.0, 1360.0], [2296.0, 1372.0], [2290.0, 1394.0], [1862.0, 1394.0], [1852.0, 1378.0]], 0.026, 0.0016, 2)   # its base plate
	k.paint(Color("3c3e42"), 0.55, 0.4, M4Art.STEEL)
	side_px(k, [[1890.0, 672.0], [2196.0, 672.0], [2290.0, 1358.0], [1976.0, 1358.0]], 0.0172, 0.0012, 1)   # its body
	k.paint(C_BRASS, 0.85, 0.3, M4Art.PLAIN)
	bore(k, zp(2160.0), [[0.0062, 0.0], [0.0062, (2160.0 - 1930.0) * S], [0.0055, (2160.0 - 1910.0) * S]], 16, yp(684.0))   # the top round

## the empty case thrown out of the port after each shot, in its own frame: its base at the origin, its mouth toward -z
static func casing(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.85, 0.3, M4Art.PLAIN)
	M4Art.bore(k, 0.0, [[0.0, 0.0], [0.0068, 0.0], [0.0068, 0.0012], [0.0062, 0.0016], [0.0064, 0.0034], [0.0064, 0.033]], 16, 0.0)
	k.paint(Color("d8c08a"), 0.8, 0.35, M4Art.PLAIN); M4Art.bore(k, 0.0004, [[0.0022, 0.0], [0.0, 0.0]], 10, 0.0, 0.0, 0.0, TAU, false)

## the laser's short rail under the dust cover (it comes with the laser)
static func under_rail(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU)
	k.at(Vector3(0, UNDER_FACE, 0), Vector3(0, 0, PI)); M4Art.rail(k, UNDER_Z - 0.026, UNDER_Z + 0.026); k.pop()

# the muzzle parts, from the bore in the barrel's face: each ends where the game puts its flash
static func sup(k: ArtKit) -> void:   # the suppressor: a fat can, ending at -0.24
	var zb := zp(268.0) + 0.002; var L := zb - (-0.24)
	bore(k, zb, [[BORE_R + 0.0006, 0.0], [0.0172, 0.006], [0.018, 0.012], [0.018, L - 0.008], [0.0174, L - 0.003], [0.0122, L], [0.0058, L]], 32)
static func sup_rings(k: ArtKit) -> void:   # its knurled bands
	var zb := zp(268.0) + 0.002
	for d: float in [0.014, 0.02, 0.064, 0.07]: bore(k, zb - d, [[0.0183, 0.0], [0.0183, 0.003]], 32, BORE, 0.0, 0.0, TAU, false)
static func comp(k: ArtKit) -> void:   # the brake: a block as big as the barrel's face, its bore through it, ending at -0.20
	var z0 := zp(268.0); var z1 := -0.20; var top := yp(220.0); var bot := yp(548.0)
	k.rbox(Vector3(BLOCK_X * 2.0 + 0.0008, top - bot, z0 - z1), Vector3(0, (top + bot) * 0.5, (z0 + z1) * 0.5), 0.0026, 2)
static func comp_ports(k: ArtKit) -> void:   # its ports: three on each side and three on its top
	var z0 := zp(268.0)
	for i in 3:
		var zc := z0 - 0.009 - i * 0.0105
		k.rbox(Vector3(0.008, 0.0008, 0.0062), Vector3(0, yp(220.0) + 0.0002, zc), 0.0003, 1)
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0008, 0.0105, 0.0062), Vector3(sx * (BLOCK_X + 0.0006), BORE, zc), 0.0003, 1)
static func hider3(k: ArtKit) -> void:   # the three-prong flash hider, ending at -0.21
	var zb := zp(268.0) + 0.002; var L := zb - (-0.21)
	bore(k, zb, [[BORE_R + 0.0006, 0.0], [0.0108, 0.003], [0.0108, 0.018]], 24)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		var pz0 := zb - 0.017; var pz1 := zb - L
		k.toward(Vector3(cos(a) * 0.0088, BORE + sin(a) * 0.0088, (pz0 + pz1) * 0.5), Vector3(0, 0, -1), Vector3(cos(a), sin(a), 0))
		k.rbox(Vector3(0.0052, 0.0034, pz0 - pz1), Vector3.ZERO, 0.0009, 1); k.pop()

## the slide's travel s seconds after a shot (0 home, 1 all the way back): back in 0.035 s, home again by 0.11 s
static func blowback(s: float) -> float: return smoothstep(0.0, 0.035, s) * (1.0 - smoothstep(0.045, 0.11, s))
