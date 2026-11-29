class_name RocketArt
extends RefCounted
## The guided rocket launcher (R-12) as the reference pictures show it: a man-portable launcher of the Javelin's kind
## (laid out as the pictures have it): the long olive launch tube with its seams, the yellow band and the stepped rear
## section, a rubber bumper over each end, the sight unit clamped round the tube's front (its housing, the battery door,
## the mode dial, the white labels, the strapped-on day sight with its objective, eyepiece and rubber eyecup, its side
## dial), the bracket and the carry handle over the tube, the trigger housing under it with its switches, the trigger
## guard and the trigger, the pistol grip, the vertical fore grip and the angled grip at the front. The rocket's nose sits
## in the tube's mouth while one is loaded (GunModels' tip), and the next one slides into it as a reload ends.
## Measured from the side view (2752 x 1536: the front bumper's face at x 130, the rear one's at x 2612, the tube's axis
## at y 650), at the length the game's launcher has always had (its front at -0.72 m, its back at +0.24 m); widths from
## the top view. Drawn in M4Art's make: its shader and materials (the customisation's paint on the tube and the sight
## unit and, darker, on the grips and the trigger housing).

const S := 0.96 / 2480.0
const BORE := 0.02
## the side view's pixels as the launcher's own metres: x along it (z, + back toward you), y up
static func zp(px: float) -> float: return (px - 130.0) * S - 0.72
static func yp(py: float) -> float: return (650.0 - py) * S + BORE

const TUBE_R := 141.0 * S                     # the launch tube's round, and the stepped rear section's
const REAR_R := 150.0 * S
const MOUTH_R := 108.0 * S                    # its bore, open at the front
const SIGHT_Y := (650.0 - 403.0) * S + BORE   # the day sight's axis
const CLU_X0 := -0.0917; const CLU_X1 := 0.0676   # the sight unit's sides (it stands out further on your side)
const LOAD_SLIDE := 0.4                       # how far in front of the mouth the next rocket is before it slides in (clear of the bumper)
const GRIP := Vector3(0, (650.0 - 1000.0) * S + BORE, (1340.0 - 130.0) * S - 0.72)   # your right hand's place, on the pistol grip
const FORE := Vector3(0, (650.0 - 1080.0) * S + BORE, (760.0 - 130.0) * S - 0.72)    # your left hand's, on the fore grip
const PALM := Vector3(0, BORE - 0.004, -0.72 - 0.05)   # your left hand's, pushing the next rocket in by its nose (from the rocket's place)...
const HOLD := Vector3(0, BORE - MOUTH_R - 0.02, (216.0 - 130.0) * S - 0.72 + 0.12)   # ...and carrying it, under its body
const C_TUBE := Color("5d6249"); const C_CLU := Color("666956"); const C_CLU2 := Color("525446"); const C_SIGHT := Color("5d5e5b"); const C_BRONZE := Color("6a6660")
const C_CAP := Color("1f1f22"); const C_STRAP := Color("1a1a1c"); const C_YELLOW := Color("c9a531"); const C_BLACK := Color("1f2022"); const C_DOOR := Color("3e3f3e")
const C_GRIP := Color("2b2b2c"); const C_COLLAR := Color("625f58")

## an outline side-on, as the side view's pixels [x, y], made a slab t thick across the launcher at x
static func side_px(k: ArtKit, pts: Array, t: float, bevel := 0.002, steps := 2, x := 0.0) -> void:
	var zy: Array = []
	for q: Array in pts: zy.push_back(Vector2(zp(float(q[0])), yp(float(q[1]))))
	RaceArt.side(k, zy, t, bevel, steps, x)
## a round thing along the tube (or the sight), its outline [radius in pixels, x in pixels] from back to front
static func round_px(k: ArtKit, prof: Array, n := 32, y := BORE, a0 := 0.0, a1 := TAU, caps := false) -> void:
	var zb := zp(float(prof[0][1])); var p := PackedVector2Array()
	for q: Array in prof: p.push_back(Vector2(float(q[0]) * S, zb - zp(float(q[1]))))
	k.at(Vector3(0, y, zb), Vector3(-PI / 2.0, 0, 0)); k.lathe(p, n, a0, a1, true, caps); k.pop()
## a flat panel on a side face (sx: -1 the left, yours; 1 the right), w along the launcher and h up, rounded by r, standing d proud
static func panel(k: ArtKit, sx: float, x: float, y: float, z: float, w: float, h: float, r: float, d := 0.0008) -> void:
	k.toward(Vector3(sx * x, y, z), Vector3(-sx, 0, 0), Vector3.UP); k.extrude(ArtKit.rrect(w, h, minf(r, minf(w, h) * 0.49), 3), d, 0.0, 0); k.pop()
## a screw's or a rivet's head on a side face (sx), r round
static func head(k: ArtKit, sx: float, x: float, py: float, px: float, r: float, h := 0.0012) -> void:
	k.at(Vector3(sx * x, yp(py), zp(px)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(r, r * 0.78, h, 12); k.pop()

## each piece of the body: [name, role, maker] (all always shown: the launcher has no parts to change)
static func pieces() -> Array:
	return [["caps", "", _caps], ["tube", "", _tube], ["clu", "", _clu], ["sight", "", _sight], ["straps", "", _straps], ["handle", "", _handle],
		["lower", "", _lower], ["grip", "", _grip], ["fgrip", "", _fgrip], ["agrip", "", _agrip]]

## the rubber bumpers over both ends (as the picture's: short and fat, the front one rounded right over at its face, the back
## one stepped in behind its shoulder), the mouth dark inside
static func _caps(k: ArtKit) -> void:
	k.paint(C_CAP, 0.0, 0.9, M4Art.RUBBER)
	round_px(k, [[150.0, 306.0], [180.0, 305.5], [205.0, 302.0], [222.0, 296.0], [229.5, 288.0], [232.0, 276.0], [232.5, 250.0], [231.0, 228.0], [226.0, 205.0], [216.0, 182.0],
		[200.0, 163.0], [180.0, 149.0], [158.0, 140.0], [138.0, 136.0], [125.0, 135.0], [MOUTH_R / S + 4.0, 135.0], [MOUTH_R / S, 138.0]], 44)
	round_px(k, [[MOUTH_R / S, 2609.0], [MOUTH_R / S + 4.0, 2612.0], [150.0, 2612.0], [172.0, 2609.0], [188.0, 2601.0], [199.0, 2589.0], [204.0, 2575.0], [205.0, 2560.0],
		[212.0, 2552.0], [224.0, 2546.0], [231.0, 2538.0], [233.0, 2525.0], [233.5, 2420.0], [231.0, 2400.0], [225.0, 2388.0], [210.0, 2381.0], [150.0, 2380.0]], 44)
	k.paint(M4Art.C_DARK, 0.1, 0.92, M4Art.PLAIN)   # the mouths, dark a way in
	round_px(k, [[MOUTH_R / S - 1.0, 139.0], [MOUTH_R / S - 1.0, 330.0]], 30)
	round_px(k, [[MOUTH_R / S - 1.0, 2370.0], [MOUTH_R / S - 1.0, 2608.0]], 30)
	k.at(Vector3(0, BORE, zp(330.0)), Vector3(-PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(MOUTH_R, 0.0), Vector2(0.0, 0.0)]), 30, 0.0, TAU, false, false); k.pop()
	k.at(Vector3(0, BORE, zp(2370.0)), Vector3(-PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(MOUTH_R, 0.0)]), 30, 0.0, TAU, false, false); k.pop()

## the launch tube (as the picture's): olive, its seams, the stepped rear section with its lug, the yellow band, the white
## words along it
static func _tube(k: ArtKit) -> void:
	k.paint(C_TUBE, 0.12, 0.58, M4Art.ALU, 1)
	round_px(k, [[143.0, 2446.0], [150.0, 2444.0], [150.0, 2300.0], [148.0, 2270.0], [143.0, 2244.0], [141.0, 2236.0], [141.0, 2106.0], [138.0, 2104.0], [138.0, 2100.0],
		[141.0, 2098.0], [141.0, 2052.0], [143.5, 2050.0], [143.5, 2045.0], [141.0, 2043.0], [141.0, 432.0]], 40)
	k.paint(C_COLLAR, 0.3, 0.55, M4Art.STEEL)   # its collar at the front, out of the unit, and the ring at the bumper
	round_px(k, [[141.0, 432.0], [150.0, 430.0], [150.0, 336.0]], 40)
	k.paint(Color("4a4a49"), 0.4, 0.5, M4Art.STEEL)
	round_px(k, [[150.0, 336.0], [157.0, 333.0], [157.0, 304.0], [150.0, 301.0]], 40)
	k.paint(C_YELLOW, 0.0, 0.55, M4Art.PLAIN)
	round_px(k, [[141.6, 1940.0], [141.6, 1890.0]], 40)
	k.paint(Color("6a6e5a"), 0.2, 0.5, M4Art.ALU, 1)
	k.rbox(Vector3(0.0036, (660.0 - 638.0) * S, zp(2444.0) - zp(2300.0)), Vector3(-(REAR_R + 0.0012), yp(649.0), (zp(2300.0) + zp(2444.0)) * 0.5), 0.0012, 1)   # the lug on your side
	k.paint(M4Art.C_MARK, 0.0, 0.6, M4Art.MARK)   # the words along its top, on the right of it (as the top view's)
	for row in 4:
		var a := deg_to_rad(48.0 - row * 7.0)
		var p := Vector3(cos(a) * (TUBE_R + 0.0002), BORE + sin(a) * (TUBE_R + 0.0002), 0); var nrm := Vector3(cos(a), sin(a), 0)
		for i in (34 if row < 2 else 24):
			if (i * 7 + row * 3) % 9 == 4: continue
			k.toward(p + Vector3(0, 0, zp(1600.0) + i * 0.0031 + row * 0.002), -nrm, Vector3(0, 0, -1)); k.rbox(Vector3(0.0012, 0.0021, 0.0003), Vector3.ZERO, 0.0001, 1); k.pop()

## the sight unit clamped round the tube's front (as the picture's): its case, the part on your side lower down standing
## out and further forward, the flange under it with its screws, the battery door on your side, the mode dial, the label
## plate with its white words, its screws
const CLU_IN := 0.006   # (how far the case's upper part on your side stands in from the part under it)
static func _clu(k: ArtKit) -> void:
	k.paint(C_CLU, 0.1, 0.62, M4Art.ALU, 1)
	var x0 := CLU_X0 + CLU_IN
	side_px(k, [[430.0, 497.0], [441.0, 486.0], [980.0, 486.0], [991.0, 497.0], [991.0, 866.0], [982.0, 875.0], [441.0, 875.0], [430.0, 864.0]], CLU_X1 - x0, 0.007, 3, (x0 + CLU_X1) * 0.5)   # the case
	k.paint(Color("5f6251"), 0.1, 0.62, M4Art.ALU, 1)
	side_px(k, [[405.0, 634.0], [415.0, 620.0], [991.0, 620.0], [991.0, 866.0], [982.0, 875.0], [416.0, 875.0], [405.0, 864.0]], 0.05, 0.006, 3, CLU_X0 + 0.025)   # the part on your side, lower down
	k.paint(C_CLU2, 0.1, 0.65, M4Art.ALU, 1)
	side_px(k, [[470.0, 874.0], [990.0, 874.0], [990.0, 914.0], [979.0, 926.0], [482.0, 926.0], [470.0, 914.0]], 0.12, 0.005, 2, -0.012)   # the flange under it
	k.paint(C_DOOR, 0.25, 0.5, M4Art.ALU)   # the battery door on your side: its raised rim, the panel in it
	panel(k, -1.0, -CLU_X0, yp(736.0), zp(818.0), zp(970.0) - zp(665.0), (852.0 - 620.0) * S, 0.008, 0.0028)
	k.paint(Color("363736"), 0.25, 0.55, M4Art.ALU)
	panel(k, -1.0, -CLU_X0 + 0.0014, yp(736.0), zp(818.0), zp(958.0) - zp(678.0), (840.0 - 632.0) * S, 0.006, 0.0006)
	k.paint(Color("2b2c2d"), 0.2, 0.6, M4Art.PLAIN)   # the label plate over it
	panel(k, -1.0, -x0, yp(553.0), zp(800.0), (895.0 - 705.0) * S, (586.0 - 520.0) * S, 0.0015, 0.001)
	k.paint(C_BLACK, 0.2, 0.55, M4Art.ALU)   # the mode dial at the front, your side: its ring, the knob, the pointer
	k.at(Vector3(CLU_X0 - 0.0006, yp(725.0), zp(585.0)), Vector3(0, 0, PI / 2.0)); k.cyl(45.0 * S, 43.0 * S, 0.0034, 30); k.pop()
	k.paint(Color("343537"), 0.3, 0.5, M4Art.ALU)
	k.at(Vector3(CLU_X0 - 0.0036, yp(725.0), zp(585.0)), Vector3(0, 0, PI / 2.0)); k.cyl(28.0 * S, 26.0 * S, 0.004, 24); k.pop()
	k.paint(M4Art.C_STEEL, 0.5, 0.4, M4Art.STEEL)
	k.rbox(Vector3(0.003, 0.0032, 50.0 * S), Vector3(CLU_X0 - 0.0074, yp(725.0), zp(585.0)), 0.001, 1)
	k.paint(M4Art.C_MARK, 0.0, 0.6, M4Art.MARK)
	for i in 16:   # the dial's marks and words round its ring
		var a := TAU * i / 16.0
		k.rbox(Vector3(0.0004, 0.0026 if i % 4 == 0 else 0.0015, 0.0008), Vector3(CLU_X0 - 0.004, yp(725.0) + sin(a) * 37.0 * S, zp(585.0) + cos(a) * 37.0 * S), 0.0001, 1)
	for row in 5:   # the words on the label plate
		var w := 30 if row < 3 else 22
		for i in w:
			if (i * 5 + row) % 11 == 3: continue
			k.rbox(Vector3(0.0004, 0.0019, 0.0019), Vector3(x0 - 0.0012, yp(532.0 + row * 10.5), zp(717.0) + i * 0.0026), 0.0001, 1)
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)   # its screws: the case's, the flange's
	for q: Array in [[445.0, 505.0], [975.0, 505.0]]: head(k, -1.0, -x0, float(q[1]), float(q[0]), 0.0032)
	for q: Array in [[420.0, 645.0], [422.0, 858.0], [650.0, 858.0], [975.0, 858.0]]: head(k, -1.0, -CLU_X0, float(q[1]), float(q[0]), 0.0032)
	for q: Array in [[600.0, 900.0], [740.0, 900.0], [790.0, 900.0], [930.0, 900.0]]: head(k, -1.0, 0.072, float(q[1]), float(q[0]), 0.0028, 0.001)
	for q: Array in [[445.0, 505.0], [975.0, 505.0], [612.0, 860.0], [975.0, 860.0]]: head(k, 1.0, CLU_X1, float(q[1]), float(q[0]), 0.0032)

## the day sight on the unit's top (as the picture's): its grey body, the black objective with its knurled ring, the eyepiece
## with its ring and the rubber eyecup, the dial on your side, the button on top; its lenses
const SIGHT_W := 0.054
static func _sight(k: ArtKit) -> void:
	k.paint(C_SIGHT, 0.2, 0.5, M4Art.ALU)
	side_px(k, [[600.0, 340.0], [607.0, 332.0], [940.0, 330.0], [950.0, 338.0], [950.0, 470.0], [944.0, 477.0], [607.0, 477.0], [600.0, 470.0]], SIGHT_W, 0.008, 3)   # the body
	k.paint(Color("4a4b49"), 0.2, 0.55, M4Art.ALU)
	side_px(k, [[640.0, 472.0], [960.0, 472.0], [960.0, 490.0], [640.0, 490.0]], SIGHT_W - 0.008, 0.003, 2)   # its foot on the unit
	k.paint(C_BLACK, 0.2, 0.5, M4Art.ALU)
	round_px(k, [[50.0, 602.0], [58.0, 592.0], [58.0, 588.0], [62.0, 585.0], [62.0, 540.0], [58.0, 537.0], [60.0, 530.0], [60.0, 452.0], [62.0, 449.0], [62.0, 446.0], [56.0, 444.0],
		[50.0, 444.0]], 34, SIGHT_Y)   # the objective
	round_px(k, [[44.0, 1042.0], [40.0, 1040.0], [40.0, 1012.0], [45.0, 1010.0], [45.0, 986.0], [40.0, 984.0], [40.0, 948.0]], 30, SIGHT_Y)   # the eyepiece
	k.paint(M4Art.C_RUBBER, 0.0, 0.9, M4Art.RUBBER)   # the eyecup, folded rubber flaring back
	round_px(k, [[50.0, 1126.0], [65.0, 1123.0], [65.0, 1112.0], [55.0, 1100.0], [60.0, 1088.0], [52.0, 1074.0], [57.0, 1062.0], [48.0, 1050.0], [44.0, 1040.0]], 30, SIGHT_Y)
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)
	for ring: Array in [[62.0, 585.0, 540.0], [45.0, 1010.0, 986.0]]:   # the knurling on the objective's ring and the eyepiece's
		var r := float(ring[0]) * S; var n := 34
		for i in n:
			var a := TAU * i / n
			k.rbox(Vector3(0.0008, 0.0008, (float(ring[1]) - float(ring[2])) * S * 0.86), Vector3(cos(a) * r, SIGHT_Y + sin(a) * r, (zp(float(ring[1])) + zp(float(ring[2]))) * 0.5), 0.0002, 1)
	k.paint(M4Art.C_LENS, 0.6, 0.08, M4Art.PLAIN)   # its lenses: the objective's, the eyepiece's down in the cup
	k.at(Vector3(0, SIGHT_Y, zp(446.0)), Vector3(-PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(52.0 * S, 0.0), Vector2(0.0, 0.0)]), 30, 0.0, TAU, false, false); k.pop()
	k.at(Vector3(0, SIGHT_Y, zp(1104.0)), Vector3(-PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(40.0 * S, 0.0)]), 26, 0.0, TAU, false, false); k.pop()
	var sx := -SIGHT_W * 0.5
	k.paint(C_BLACK, 0.2, 0.5, M4Art.ALU)   # the dial on your side, its marks; the button on top
	k.at(Vector3(sx, yp(430.0), zp(680.0)), Vector3(0, 0, PI / 2.0)); k.cyl(36.0 * S, 34.0 * S, 0.0036, 26); k.pop()
	k.paint(Color("3a3b3c"), 0.3, 0.5, M4Art.ALU)
	k.at(Vector3(sx - 0.0036, yp(430.0), zp(680.0)), Vector3(0, 0, PI / 2.0)); k.cyl(18.0 * S, 16.0 * S, 0.004, 18); k.pop()
	k.paint(C_SIGHT, 0.2, 0.5, M4Art.ALU)
	k.at(Vector3(0, yp(331.0), zp(720.0))); k.cyl(0.0062, 0.0058, 0.004, 18); k.pop()
	k.paint(M4Art.C_MARK, 0.0, 0.6, M4Art.MARK)
	for i in 12:
		var a := TAU * i / 12.0
		k.rbox(Vector3(0.0004, 0.0016 if i % 3 == 0 else 0.001, 0.0007), Vector3(sx - 0.0037, yp(430.0) + sin(a) * 30.0 * S, zp(680.0) + cos(a) * 30.0 * S), 0.0001, 1)

## the two black straps holding the sight to the unit (as the picture's: one raked, one upright), round both, their buckles
static func _straps(k: ArtKit) -> void:
	k.paint(C_STRAP, 0.0, 0.85, M4Art.RUBBER)
	var w := SIGHT_W * 0.5 + 0.0009; var x0 := CLU_X0 + CLU_IN - 0.0009
	for st: Array in [[640.0, 580.0], [880.0, 902.0]]:   # (its x at the sight's top and at the unit's foot)
		var path := PackedVector3Array()
		var at := func(x: float, py: float) -> Vector3: return Vector3(x, yp(py), zp(lerpf(float(st[0]), float(st[1]), (py - 330.0) / (875.0 - 330.0))))
		for q: Array in [[-w, 329.0], [w, 329.0], [w, 478.0], [CLU_X1 + 0.0009, 487.0], [CLU_X1 + 0.0009, 875.0], [CLU_X0 - 0.0009, 875.0], [CLU_X0 - 0.0009, 622.0],
				[x0, 618.0], [x0, 487.0], [-w, 478.0]]:
			path.push_back(at.call(float(q[0]), float(q[1])))
		k.sweep(path, ArtKit.rrect(0.0016, 32.0 * S, 0.0005, 1), Vector2.ONE, Vector3.BACK, false, false, true, 0.0, PackedFloat32Array(), true)
	k.paint(Color("6c6d6e"), 0.55, 0.38, M4Art.STEEL)   # the buckles on your side: a loop of steel round each strap
	for q: Array in [[612.0, 562.0], [885.0, 552.0]]:
		var c := Vector3(x0 - 0.0016, yp(float(q[1])), zp(float(q[0])))
		k.rbox(Vector3(0.0014, 7.0 * S, 44.0 * S), c + Vector3(0, 19.0 * S, 0), 0.0005, 1); k.rbox(Vector3(0.0014, 7.0 * S, 44.0 * S), c - Vector3(0, 19.0 * S, 0), 0.0005, 1)
		k.rbox(Vector3(0.0014, 45.0 * S, 7.0 * S), c + Vector3(0, 0, 19.0 * S), 0.0005, 1); k.rbox(Vector3(0.0014, 45.0 * S, 7.0 * S), c - Vector3(0, 0, 19.0 * S), 0.0005, 1)

## the bracket and the carry handle over the tube (as the picture's): two bands round it, a frame each side with a window,
## their rivets, the handle's black frame on top
static func _handle(k: ArtKit) -> void:
	k.paint(C_BRONZE, 0.45, 0.45, M4Art.STEEL)
	for b: Array in [[1022.0, 995.0], [1340.0, 1308.0]]: round_px(k, [[TUBE_R / S + 2.0, float(b[0])], [TUBE_R / S + 7.0, float(b[0]) - 2.0], [TUBE_R / S + 7.0, float(b[1]) + 2.0], [TUBE_R / S + 2.0, float(b[1])]], 40)
	var fx := 0.0585
	for sx: float in [-1.0, 1.0]:   # the frame each side, round its window
		for bar: Array in [[[995.0, 482.0], [1385.0, 482.0], [1385.0, 513.0], [995.0, 513.0]], [[995.0, 640.0], [1385.0, 640.0], [1385.0, 665.0], [995.0, 665.0]],
				[[995.0, 482.0], [1050.0, 482.0], [1050.0, 665.0], [995.0, 665.0]], [[1290.0, 482.0], [1385.0, 482.0], [1385.0, 665.0], [1290.0, 665.0]]]:
			side_px(k, bar, 0.003, 0.0009, 1, sx * fx)
		k.paint(M4Art.C_STEEL, 0.5, 0.4, M4Art.STEEL)
		for q: Array in [[1020.0, 575.0], [1020.0, 625.0], [1312.0, 572.0], [1312.0, 625.0]]: k.dome(Vector3(sx * (fx + 0.0015), yp(float(q[1])), zp(float(q[0]))), Vector3(sx, 0, 0), 0.0028)
		k.paint(C_BRONZE, 0.45, 0.45, M4Art.STEEL)
	side_px(k, [[1342.0, 640.0], [1395.0, 640.0], [1395.0, 755.0], [1342.0, 755.0]], 0.003, 0.0009, 1, -0.0622)   # the plate down your side behind it, its rivets
	k.paint(M4Art.C_STEEL, 0.5, 0.4, M4Art.STEEL)
	for py: float in [675.0, 735.0]: k.dome(Vector3(-0.0637, yp(py), zp(1370.0)), Vector3(-1, 0, 0), 0.0028)
	k.paint(Color("232324"), 0.1, 0.6, M4Art.POLY, 2)   # the handle: its two rails over the tube, the ends, the posts down to the bands
	var hy := yp(466.0); var z0 := zp(1003.0); var z1 := zp(1334.0)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0062, (475.0 - 458.0) * S, z1 - z0), Vector3(sx * 0.0185, hy, (z0 + z1) * 0.5), 0.0016, 2)
	for z: float in [z0, z1]:
		k.rbox(Vector3(0.043, (475.0 - 458.0) * S, 0.009), Vector3(0, hy, z), 0.0016, 2)
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.006, hy - (BORE + TUBE_R) + 0.004, 0.009), Vector3(sx * 0.0185, (hy + BORE + TUBE_R) * 0.5, z), 0.0014, 1)

## under the tube (as the picture's): the dark box along its lower side, the trigger housing with its switches on your side,
## the trigger guard and the trigger
static func _lower(k: ArtKit) -> void:
	k.paint(Color("2e2e29"), 0.1, 0.6, M4Art.POLY, 2)
	k.rbox(Vector3(0.072, (792.0 - 665.0) * S, zp(1345.0) - zp(950.0)), Vector3(-0.0245, yp(728.5), (zp(950.0) + zp(1345.0)) * 0.5), 0.006, 3)   # the box along its side, the slot in it
	k.paint(M4Art.C_DARK, 0.1, 0.7, M4Art.POLY, 2)
	panel(k, -1.0, 0.0605, yp(728.0), zp(1170.0), (1340.0 - 1000.0) * S, (775.0 - 682.0) * S, 0.004, 0.0008)
	k.paint(Color("38383a"), 0.1, 0.62, M4Art.POLY, 2)
	side_px(k, [[980.0, 792.0], [1700.0, 792.0], [1704.0, 798.0], [1704.0, 836.0], [1698.0, 842.0], [1445.0, 842.0], [1428.0, 882.0], [986.0, 882.0], [980.0, 876.0]], 0.034, 0.004, 2)   # the trigger housing
	k.paint(M4Art.C_STEEL, 0.4, 0.42, M4Art.STEEL)   # its switches and screws on your side
	k.rbox(Vector3(0.003, 0.004, (1232.0 - 1208.0) * S), Vector3(-0.0185, yp(815.0), zp(1220.0)), 0.001, 1)
	head(k, -1.0, 0.017, 828.0, 1260.0, 0.0046, 0.002)
	k.rbox(Vector3(0.003, 0.0042, (1312.0 - 1270.0) * S), Vector3(-0.0186, yp(826.0), zp(1291.0)), 0.0012, 1)
	for q: Array in [[1010.0, 822.0], [1010.0, 860.0], [1690.0, 822.0], [1100.0, 808.0]]: head(k, -1.0, 0.017, float(q[1]), float(q[0]), 0.0026, 0.0008)
	k.paint(M4Art.C_POLY, 0.1, 0.62, M4Art.POLY, 2)
	var g := PackedVector3Array()
	for q: Array in [[1040.0, 878.0], [1038.0, 925.0], [1050.0, 952.0], [1080.0, 961.0], [1180.0, 961.0], [1205.0, 946.0], [1216.0, 905.0], [1218.0, 878.0]]: g.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(g), 4), ArtKit.rrect(0.0056, 0.0138, 0.002, 2), Vector2.ONE, Vector3.RIGHT)
	k.paint(M4Art.C_STEEL, 0.45, 0.4, M4Art.STEEL)
	var tr := PackedVector3Array()
	for q: Array in [[1162.0, 880.0], [1166.0, 905.0], [1160.0, 928.0], [1146.0, 946.0]]: tr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	var tp := ArtKit.spline(Array(tr), 4); var ts: Array = []
	for i in tp.size(): var f := float(i) / (tp.size() - 1); ts.push_back(Vector2(lerpf(1.0, 0.45, f * f), lerpf(1.0, 0.85, f)))
	k.sweep(tp, ArtKit.rrect(0.005, 0.0052, 0.0016, 2), ts, Vector3.RIGHT)

static func _grip(k: ArtKit) -> void:   # the pistol grip (as the picture's): raked back, its finger rest, stippled down its sides
	k.paint(C_GRIP, 0.0, 0.72, M4Art.POLY, 2)
	side_px(k, [[1230.0, 872.0], [1408.0, 856.0], [1440.0, 852.0], [1433.0, 878.0], [1402.0, 900.0], [1395.0, 990.0], [1408.0, 1080.0], [1412.0, 1130.0], [1395.0, 1150.0],
		[1300.0, 1152.0], [1288.0, 1132.0], [1272.0, 1052.0], [1262.0, 1010.0], [1252.0, 962.0], [1234.0, 905.0]], 0.031, 0.0068, 3)
	k.paint(M4Art.C_POLY2, 0.0, 0.82, M4Art.STIPPLE, 2)
	for sx: float in [-1.0, 1.0]: side_px(k, [[1280.0, 920.0], [1380.0, 912.0], [1376.0, 1000.0], [1386.0, 1100.0], [1318.0, 1118.0], [1300.0, 1040.0]], 0.0014, 0.0005, 1, sx * 0.0148)

static func _fgrip(k: ArtKit) -> void:   # the vertical fore grip under the sight unit (as the picture's): its mount, the grip flaring at its foot, the long recess down each side
	k.paint(M4Art.C_POLY2, 0.0, 0.7, M4Art.POLY, 2)
	side_px(k, [[668.0, 922.0], [852.0, 922.0], [852.0, 938.0], [668.0, 938.0]], 0.036, 0.004, 2)
	k.paint(C_GRIP, 0.0, 0.72, M4Art.POLY, 2)
	side_px(k, [[700.0, 934.0], [822.0, 934.0], [826.0, 1150.0], [836.0, 1186.0], [829.0, 1207.0], [808.0, 1214.0], [712.0, 1214.0], [691.0, 1207.0], [684.0, 1186.0], [694.0, 1150.0]], 0.032, 0.0095, 3)
	k.paint(Color("1c1c1d"), 0.0, 0.8, M4Art.RUBBER, 2)
	for sx: float in [-1.0, 1.0]: panel(k, sx, 0.0157, yp(1090.0), zp(770.0), (790.0 - 750.0) * S, (1190.0 - 990.0) * S, 0.0075, 0.0009)

static func _agrip(k: ArtKit) -> void:   # the angled grip at the unit's front (as the picture's): a round bar raked forward, its end rounded, its mount and switch
	k.paint(M4Art.C_POLY2, 0.0, 0.7, M4Art.POLY, 2)
	side_px(k, [[440.0, 868.0], [530.0, 868.0], [530.0, 900.0], [500.0, 958.0], [462.0, 952.0], [440.0, 915.0]], 0.032, 0.004, 2)
	k.paint(C_GRIP, 0.0, 0.72, M4Art.POLY, 2)
	var a := Vector3(0, yp(928.0), zp(470.0)); var b := Vector3(0, yp(1030.0), zp(330.0)); var r := 31.0 * S
	k.tube(PackedVector3Array([a, a.lerp(b, 0.5), b]), PackedFloat32Array([r * 1.06, r, r * 1.02]), 22, false, Vector3.RIGHT)
	k.ball(b, Vector3.ONE * r * 1.02, 22, 10)
	k.paint(Color("1c1c1d"), 0.0, 0.8, M4Art.RUBBER, 2)
	for i in 4:   # the rings moulded round it
		var c := a.lerp(b, 0.22 + i * 0.17); k.toward(c, b - a, Vector3.UP); k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)); k.torus(r * 1.02, 0.0012, 22, 4); k.pop(); k.pop()
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)
	side_px(k, [[494.0, 925.0], [512.0, 925.0], [524.0, 958.0], [506.0, 962.0]], 0.01, 0.0012, 1)

## the loaded rocket in the tube's mouth (GunModels' tip: shown while one is loaded, and the next one as it slides in): the
## seeker's dark dome and its ring, the olive body behind it (inside the tube once it is in) with its yellow band, the fins
## folded along it, the motor's nozzle at its back
const NOSE := 216.0   # (the side view's x of the loaded rocket's nose's base: its seeker a little inside the bumper's face)
static func tip(k: ArtKit) -> void:
	var zb := zp(NOSE); var r := MOUTH_R - 0.0015; var L := 0.34
	k.paint(Color("4b5240"), 0.15, 0.55, M4Art.ALU)
	k.at(Vector3(0, BORE, zb + L), Vector3(-PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.026, 0.0), Vector2(r - 0.002, 0.004), Vector2(r, 0.012), Vector2(r, L)]), 30, 0.0, TAU, true, false); k.pop()
	k.paint(C_YELLOW, 0.0, 0.55, M4Art.PLAIN)
	k.at(Vector3(0, BORE, zb + 0.052), Vector3(-PI / 2.0, 0, 0)); k.cyl(r + 0.0003, r + 0.0003, 0.012, 30, false); k.pop()
	k.paint(Color("6b4a2e"), 0.0, 0.6, M4Art.PLAIN)
	k.at(Vector3(0, BORE, zb + 0.07), Vector3(-PI / 2.0, 0, 0)); k.cyl(r + 0.0003, r + 0.0003, 0.006, 30, false); k.pop()
	k.paint(Color("3e4435"), 0.2, 0.5, M4Art.ALU)
	for i in 4:   # the fins, folded flat along it
		var a := PI * 0.25 + i * PI * 0.5
		k.toward(Vector3(cos(a) * (r + 0.001), BORE + sin(a) * (r + 0.001), zb + 0.2), Vector3(0, 0, -1), Vector3(cos(a), sin(a), 0)); k.rbox(Vector3(0.016, 0.002, 0.11), Vector3.ZERO, 0.0008, 1); k.pop()
	k.paint(M4Art.C_DARK, 0.3, 0.6, M4Art.PLAIN)
	k.at(Vector3(0, BORE, zb + L), Vector3(-PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0, -0.004), Vector2(0.026, 0.0)]), 20, 0.0, TAU, false, false); k.pop()
	k.paint(Color("3b3f35"), 0.25, 0.5, M4Art.ALU)
	k.at(Vector3(0, BORE, zb), Vector3(-PI / 2.0, 0, 0))
	k.lathe(PackedVector2Array([Vector2(MOUTH_R - 0.0012, 0.0), Vector2(MOUTH_R - 0.0012, 0.008), Vector2(MOUTH_R - 0.004, 0.0125), Vector2(0.03, 0.017)]), 30, 0.0, TAU, true, false); k.pop()
	k.paint(M4Art.C_LENS, 0.55, 0.12, M4Art.PLAIN)
	k.at(Vector3(0, BORE, zb - 0.017), Vector3(-PI / 2.0, 0, 0))
	k.lathe(PackedVector2Array([Vector2(0.03, 0.0), Vector2(0.027, 0.006), Vector2(0.018, 0.0105), Vector2(0.0, 0.0125)]), 30, 0.0, TAU, true, false); k.pop()
	k.paint(M4Art.C_STEEL, 0.5, 0.4, M4Art.STEEL)
	k.at(Vector3(0, BORE, zb - 0.0165), Vector3(-PI / 2.0, 0, 0)); k.torus(0.0302, 0.0012, 30, 5); k.pop()
